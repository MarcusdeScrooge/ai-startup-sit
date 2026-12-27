local PART={start=true,market90=true,found89=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpiH100JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s#IggbQ^`P7un-M#4*Z~hJwNCc7o|nfKOEIWz4C5KRkxn1J1#preKd59M<mj0+kf^S{jaIGTNLjB!zPA-p|pK7Rj~$<Qc5Y4NKBN3RFsf3{VDw^WoK6c{{!*^2n6}cY$_WaI0TR(=Mtq$|NDz7@2y|=topXjxNRRRo>NYYJ6_sRO8fs#wM~cNdA0ucW;Z;ahQ|x#2j5tpM&lr#5ry|zJlAXO7G9772da|^4Gyvf$76k<txoRP2$*PCHwZxn5oD{iRb@Z~wnEe84JVDpbg3>@^#B=ECNL#nZ+n543vNys;Bw;fhpRXnVfG<=LQPNqFpPcH*IfQ8a_cU5b-dZ}V8{E+aaD$#@mww<8YEH$;y4eT%w-yNA{>ujr&9?^7+I$-I6+xzwM~=QGwgI`4`cQJl3X2I8hpLj+MhjJ*7(_`ZT@{C;e>gDG<&V5R^J^9nXo>fyWt1>TD2?tgJs<rM7UMevDW@eY3+Mm=oJtkgBIT6N`JO>+NTo>QUJmWEBFCUj8MI#WHx-O_12VTtKV$}C8!~UpT<0>CFt_ZK|=#ZwzV>CtrL1DTMIz2Xraom0=1~xgq0~-5qrYg5K|~00{<Jz3$1qLjQVQA@o}EX<Z>2q_N~O2cE>qWhAa~w(r?9^Wk}12>Hkc&$<!=Vje-}Xz$&5MQ?zvhjP)I2RE%r6*z(Nz!^`=@h)il(v&bLCxk$@$pmQ{60de;Eobd+!(fo5+91X-esyBZg4tlT}G1uNdcf?i7;M$VZr2H{L1Zf1k8a6WIk~=Rb#%GkmS;b5p)*^`rD`j$oHp9u0MoO{8=Va>Cxg)jNyf%DorSn60d;r3O4m@md(AXe=3=S|X70N}12M-MntV!e|Tflg|Y>~wmbAmzPtkZG03x&$5nG85#0uwgSf~pxnspiTmwZGc-+TW+Z)AB&{e|NeraoWV`prwEqs~WZ?Q<i-u;g~23NjMOO`w)T>K+fw42j_7W3QuVRTyViF5NOlw<4vp+APHllUrMQU%qG*c;By^HqXarL%wew+D|8E8WvD7A!B(v?m6}QGjPP^_R$G?UcY>$2@)Fxp`4l`M^_<x9rjGKeOcM}L#Y(@*5V5rK8&|FW=KAn${EMy5i0;R5RBCm0M%Yd35sXg)Em}#MZgR@DSO5cOfrJpiK;l_Z3nTS5oJy+2l;%;q`s$4Cl&DFhD$hR3qddYBPRg<=;Awdq4|rt>XumC8O)q^xgmyv4P4)v^u-_DGrN4MKo{-{y&xl9^lwG1IEoG{G{n@QjYa3!P7g*)ndGYxBH`;g-rL`Tujxrt**R?eg0?JT$9(n^sg9e4RCoQ~moDfXaA<e<`BxjBnB9TZW5{cyV$sdYnDaFUDpt{0zoM&@^t8akro-z790GK9pQoA{PaC(!vuSJ*ETsV!dJ5I#1_r~fWj|imkgdl`3wfAmrW0jl<_DQdOjK7$-Nj5qCN~_h1K`&^Pf9>UB<!TfSz`IIVZa$yBoxH5SY0_&3pMovrq#m#1IV~^c%UrieEf$NElV<WqoV;Va<4&tlT%jsdC71w#hSzVy4r=qSUcXYIShlZG({&g$zMMX#ypHL|zTeofD__n@y>E|sUc*gIYc0f4QmsL6GR?+FWRV1xBuFj@|H?^(^m;Cd7nF&efaGVo#qFoJbSk3o#HYxnqyWi_hPkSDO8qY-VV>q?oArhkQ}|LUw$e@OZB|VFVv|_*RxL)7v@$1izHB&8AzaDl9p2IK${ny$Y1-@V4;MX|7~jdI{8u*1{Jdd9gNDVUJDLNfD;A6|O8#J>Y)mLiTiRTSGg7BAe<cKn58}-_qiSR=DyeZ*XSyxxat<~hyaVlIGJIGi5nokRbety3AE>$DRYBOvB{&>Ti=4dv<WH45o&LzoN$-=?RK;bF^SBPDsv()pGqk?au?&OJy3F5((_OxLtr>*YAM<F4VHB11nSGF97xoV`DB?GyfFQ8Ad4sq#O=-ULh=&JvZ8{8i1%E9MQlsCN3JNfT+O}pE8SmAYrl5JC05dqj!+Z%%7*e*Na24^icW}<0>fh(3#_(pPj{>`z^^qY34`4DEoL#T{{;8DGk}SoR{ht_HdM(SH!_zZS_Sa3Lqno*`mJy$Ry)wGZPW5+woU1@&4g|(nJ;!I&h98#tfE_PqZ(dYymxo8}1D2>12o&M(-=yq~v`gc)`?bg)45@Q%I<Qkk2%@;KoXO4=AWgKukTn;?q|&9e79!I|eaTbvFu27Jo;nZ^tCSK=>eaqdRn84KC-v->uuzAv*<rlNZ?ikhb-5-`)M2_q{Tk*ndxJrZ<6N1<6X9N!y{p2TRC<9clkycw*?1N=iGFA?YV^jN*N#u&@f6w#g9uo4zK&4`nTn(Et3uj6%1Ii{#Y4!4gismsfoG(p)Y6XkIbM5Rji@L)3FsJ&M&8{eNAGxY?wqU-lexv~FH7%}%9mbmozbP%PfMuE>NqqN>~v7D0u;PsbpU>N9AZbo%FJZ~cv=*gw}FSQkhcll?~7$0FfLE_Pqs8yT3!$yo&nKN(;r-e8-r`w^UP)O4;S_??({Tp;e`XVko$znNjPEZMqW`TSg^ndG9bYP%WEx!6G#{VgerpxM4$ptz2G6RV0onh3nlqO2M`zvgYoc7dr;j%VlEY>N(-^MytMBUW5Wx(TGSuSW)2I74jI)yTQ(*d)wOPA&gk%9sk8@62ZwXy5+e#`67}yg;;1aq#e-0&s}DiqnowlPB}f4cKM$tk`ny7x2GW-m@*+uMN4bGWbb&6N$YUC@mT95fdVwuZx%6V#wlBXTDYjCnh`3xWF^{_Px5UzTm1^IlF~lqqL7YECU^MhbBj<o7On~63NGQsL$sokQmRd&ud1(?uV!ARZXA&f&lPnOBP}aaXNX>D&uA`uafr_qUfC3ss1D%vLp5{aVjz~yMrhXD=SyrFAq=K6+kGM|AbF!=w>G|_@pDvM8&QKrB8z*?drUE@34rGE8EWly}E`)#p6P~ehiA}CNj7Z1xjPw?9B^F0Qbop2y5~<3goHwEVzD%aSk3=G25K)bcWdHnwqYu|GgLoR$T?TbY?ns$Lf*G$ZFN<WHLZQxxx<!@zcqamWUFPU3Mmt~TjP?PeW7%83Fi%^V!_Y4+I1F5KC+l+&xpYW2o{pA2Fo>`f6<O;Jboq3-a}Ep_2x)WT0v2!p2TrKK1Qk%gf*3eJ29phv4$sERCldzK-a!myCTBW+UsHg-D2rM|q(|Mc;6N2HcPMXi36YV<JFcr>cWFHNL&S#&7~&bZK?OrC%1{Kubt0EgXmf!w$m=R|fG*C_lB1y|O&tdi=n|>LSoZLN<rJ!_m^GP^s3FF}FB=+)8f2u(BYlZNGDwR;x`T~(kb_em$(Iq0b3l%g>a^utYTI$rE#{7ibs~fWRQ*B}fwF*Ol>+J6BHK#q7OCfo?&@S9gxKX#b=09AeIu?xw0Ctr%x0?JYxHcfV8od@JZAoY%5=_$AH5TjeV_gG>B;T{ULRY3L>Yp~myZ$I^sWlMY(z#gZF4vRd(WiHE9A;5JffB+M#?_0%-MUdN4dhI3`XqA%ufHD(d_+F8^y>2O!HwHyc2_)k1Dp0^Rm#cs=p8(4vG$vK{TargMp`p@K!I$thA=B#_z2XT{vtoA{`Wj)Hao%Q3xrUP8ma6o}^F$6$CDTf^<nSru5QzKjze^TWOLPUnidY{HK(9Zng7!ZuC|y^JG<S;JGvq6Qmp%E78AJ>iA!akGEO15#0dfBLdT-3J6CT1wRUq3#9=04@#-+`L$(9%pfN`nbz8pyiLu@>6xX_`V?O)h@+j>(prmAC$)<fV+<m){rB3Cx~XZr+N~cW0IX;LA=ohzIi#nIKV?S`GJYjN1wu-&TRI}4LUXqMTczAEQZ|{Dit!tXCh^L|Lwgjwq5*hxXrOop4w`3O$ZIA2mmihdcd<_ICEY@YiBHtnX{B%HSNN%HOkn(uo26!Tu~m~cB}Y}Ua7h2Qb!zb2B*MX`VX4>-94d<jWupV@@>*+~<L#Xqhi&_i#{ap!<*3^#Etb@$#5|g<^j%u^8`g=x#!0c4aAgK0`Z|^*cq7?jol^EoY2}1;S_tJfZS}x{FQ(k-aHC9$bWFt*LMtgckK8KVB(?sx@5gGfP<)eh%1N<w!w?&hd9L@Xx}_tu5g3#T1>^1V*Z;4jKONT%1Y29D6f9}=__gJn7$&=H@7MA6*HX5N>yb+7uR*KQDiTx`4Ib5nW$kZ1>1}wS+EQ?3(kf+D{T<i$|4Ppd+H2)g-5MPYVdrA<jt=>mwNI=1Hhw0vNoDj-+}6INQ_?u8U#MXYXVUup*=&-wXhss}CTG9BFc0G>X`NQ9+03#_YZA_(C^<(XaZYCAwA-bPC!{k<++S&9ukRE`Tjf6iDh2j3qi!dO<_gh})FZCAPnz{~=x}j*noHHCRD+^Co)SYN+YeXSwm5ruTt@~BQnBIHuAE)DOY}%zsy=l#BW=3C={buuF7lnJjas}g3}%qT2UAg<03hswvC^*!m?2+4p9;Ht*Q3G^RgXlAi^HKlj^NXlwK3)3uBw6`2<{CW-_VKVt}7Kii>yvLR)aj;rbUjdGhBCRtduEuWnS@^MXnWa(=^dH$t6Ob6Kn{v3~Q<Bs9j)abB$XYJB?q06HF&aspTC$aS&eeK1@1XXw<iC(FhTu0}gbfgNBWb4nB0`jt(AZ@DRV|49Y1>*^%0u=`J1Rr%;kNI^e)55~T{LLD(c7d~6la9qYQoAfA_2bSO$24E}}j+;~5K;@o6h-Ny6ahs&d_KNvF&vY^*}h{*Upj=I201(+=|ENzx$9JKgdYrIzKu8O3~<kHL}-H0Szd1T~tr*oTIY--o&s%C{5Ql)mUs1o#LgS1w{2tYzr#f4?hD<6(Ho(uXfvzOf&HEs;ChP6Agw4xQ#jn@IeZ)#Z>VT7tJSVyYLzHh-2g(lrHp@11!BN)J%GFqvX8veu03Mhb0?cAuShzO?G#{8yj6<M9}a!1vSm+|7%N}wpS5-1}9S$QW2Yw*%CI+-kEHqK=34ya3@&RvFA_7hsx%f_f!EHR{IgElLXe9&r>;;I|Avh?*S6rzBIaRCOE2t&sl5;aCXMSofvR?|B(s*F>%rB(z^xE3kG6zZ;of(vOIP<JWDf3zBiu9jw!L7hmIvON{6DW>4JJmtdDw_=oZ;Li)IGqmi3fzaxNQdVMfSXA5^#;^U!kk&~7wW}$`lVUXTd5lInHh2^%m*|d;-?8EMebyW~b<LMjE_F$!pnJv-Ev-7HP%wp3Fd?hG!}4Ht{n1q!Pv_9(<CuyM27?IKWKG`S8m{XyY`};xn5v?(@-`tM-a#S~1*zev^p+~NqXB^c0+T=h7#fmDB=V3<AdnT_2Xuo=(nk+uv<M{$L@)?Zm_!C4gTR0Y5C9A?003u$0G-zc(HOwn2qPOHkOQQzHPk9Vc8uI6-$3(j8u0`oQv>0#L=5Z4Qk0$MS&dyg`|i9@bO-3K3zG&YH3hkJd;=QHdH8S#YswnR>O5`edWV0Jne9B}6JCHl`_U07LdY6#cAlnDVJHCYo>|jBFrPsuD~PU?f{1PEn9OU1?$c17fXCAF{KVxQHm_E!!kZq`Jvvtfk^}Uy`*r??WQ-JC@Okh)Ad7B4&$3P<Zo_XD^%#*@cF`IFlQ{0L!NrK+!7^3rXhG~L{G0W;zYwW<o_=VW@2d;W+|cqUm#=%vHM$yBq_sEyU^bT{6@_kgM}LBh#j9<P779_kEa)DSr_&IzS8-;{0i%67hl$op(9Xww5a{XcLy$-IRW-Ft7p`<QDF8XB>b?{5^F?sqS{SVI!Oc+P7Ci;=*CDnDw_6eWCR>0COGmsndR}NC*$gA)lI^9&i50U89gK@@0`XPSwy+7JWe9NrP^wulQ$t5-T<d|;I<+xGfJ$JRt@&ipUoRwp5@7g<5!#7%vQ+d;<p$cr{Oa2GNM&C(Vu+W1juQZQGmJgsK-J%$h>U~KI2gc71?Wu{Tv2*#N-vxs-qV5t8@h2}CZkI_57#Veb%Y6JePH<q;Wt(Ek&k5T;-j6OJarC!FHJ2#0RjnIkz6j)^8q5WXmsWL8xg*2m8QO1Sh9uz{xyddV*8Fk9ol_vaT$iZ!R#J!+6}7B`Bc~tGeCu&QwLX${yItFI2QLyF5HNpy10i$@bp?HyV=u(OCK>c?4Q$1^7un^AloL^eS)5TG5B`o2x!Q*RdWekcWq7W{vM5r4UD0qE0+d)P%+JRyUr+E&9e4*m5uF^nDLKxL`*?7`~wFG_+<iCt+0zO^|Lfo&HY~T420YCT42})tAXW_o?$H9(JRMV|5M&M@psSO9x&RAaA~yWCt$)MiDQ0jsyQ!qf$lXQ(vofqj%QiG$Q`+VOCU(%p)@Wb!HY{{spG}8^UM(YImr|Wh-7jk4m)=;1)i|(9ogo}_L}Z)^o}lAHzm_olZq0kNf?<=A_mLZt{)L};4%H^Ug$VvI2}xhL(Wm8K9ql`Ur;v@|FZI2M-YDLS3)@O_U+r~*7X<g2RkP5Ta>fyhzFZ#bBu<Gu~bVoCPpY#EsawNwbV-W=p>%7k~`~kZf~8DjoBSLtNkE2v8=rpn0z`-?$!=ud#L0NkG<>w`AttFR@W_7o}M-V$u{33;+2GFWdif^N79aki<LFc?_s8`Gm1{}i$n>(3g&X>rqP@FkWs1>ro7xK;1Fnxj0Fe?`mOZ{Si%KUATN`?9*3m|wBcxg5Qh(AX%DH^+#&ZK8#aKCQ^c|o*%906@gTMd3Hqe!iQO`8zNJ#pYt!5i_+cktd1V9mlBo?u6s1dU(Txp7U3xLXi?X`>-u#R_`5OF17tMi#kR#Mxm<5gvah02JKiP!(bQi}X&qxTxDHwfmq<<d9>SyIj8uRF}%PE5<MavGLCjs)&N?zC?Hy5Mk4=gMEI$RHv{bwKS9nl?O(45j|7gxh0L}PP=VCon9GsLuH1@6Wq-iikL$Q^Kr@9=*1(5Bl+O3@Uv!ewJ|pf({yM2(5@u@+MSA{Mt`bO0B2*P?-obI~#|ntPx`UZFh7imdH^<F>Dq`N7qzGJS82(TFae@P<I!A8}J`)i-|~I<?9>OFS3AZB7I5t289JW%wdm1z)j%g^+OTaDA7T6P)Al!sBY5;*0wq4Hfqj9d5dq<iy7(4bOs|o_=cxVOVB;bdfDQrBYDh%<1e}tXuku{#MG9neoToboXwI-Z3?7t`9#g(dzC^F-*sLeM;{IbWJI_%so^p#I9X44f{L4#*v~L2)0lR|HB!IJy(J=N))bMQ)3*tZ}!6NyisaJD!%qOHZ$qO+A%Ni8Ma)ob7H*lwIi%QC8xgnyl84(D_PLFIBxcH4&CIgCghH>l`S4w1xXmSDw%A7N$WRb!WIKJN%RJ_)N6|U%|n8br)Un4(ZsyT&^)}zs-~aUv3FQ{U5E{o8oi0l2-J976Pz?RB&J8+^|KLvx$86XPK4I`tRRCvX<-h|g%UbBy1M}FYrw~XGdf|9zBhNugz+FfAp+4i8geWCe<vb~17XE1zSWSZPL}fBfRuKO*3UGDp?P)a+8Ph<ZC6_x!;Dg`F1ZL$9o}^U06qwTAPlTT!)NE}DFN867ouwSsGrMRD!};gF7Uc$rVcz}sxecl6P$9CAS$&-*c*DpXSC$EfxNwL2(=$@rxg7dIw4-{qvDrJUrS-SfmbFIM}RRJX4>n0^8HXiwG$*w0fSKcCy{!IjMh})B9{_5=85Btp)xpc#(pR6K96{`g+MyVh<FtNQs_`{1p#)vfu9eJ4|+uRO%(BzM*Nb=;Cc%`u24wl;OrG28{;Gs6pZi2GhYXlp3t%%NRo*!G7m-rSs;3a(n^@O1zGtvPLkRC&vOMl1Uis*WL(W3r{FZP?ows#EL}|>H5o*SRf(>YRt6Q6x_jU>d*Y=pTccmyx;%hj_U~z<JFI&`EoTqP4lPDu(|DGgJCMifd_9q>j(21_wNGvRZ`Ia;x4c&IreeC>GiGtU;&)G;Y({&s8J34vFt}zYYTeTx^_?oah{y~T5Aw;p4zf|26OUwgOj=yhvx`kA<fi~83{Pe(<uSZb;nrH|WD$fJj>Kpbk6j{!yn#FVo!lqo4EUjRVYtB!g__tZR4;u;iAE)x$v$H(cm%tMAz1Onx2Vc-cjpW1hM<Vt4H(Sl6s5IC>sonE%m)D<w58Ufp0GPL8`7EVKL9uczKQcIY*D4~RFsiPOnp(Zp@NPz4aU`ul+_i>hA~7xCq<&PL9HBV!n4yOKpl1j<@LD_X`p?`M-kQnYHZtn%S8E2C^oV>WAc_BRXO~9Ltn{Lc~J!J?ILCC*L2H~<H3s&zh~BvGBU>VdaX}hr2%{t`Y+K?!jDm4o{$V|u>otIYmJ-da(;LBxOJ@9&CrWsI0N15sN9l;;a)Uv`4l6X{oK?zhHvgm=e#wn$uP!^F<y?CAGYwIDF4zHd;|#3oflqVF7S@gj<&Pkf*eTKQ-gw6m(qR>>RB#<y0a3<h;KcZ>|etlkd$*+$SguIoKsh4^&od1@ki#phC~uX`o}g+WiKtg19oAZlwpP<7yoOapF_DAEQqX<U@w+4$ij+M@9DW`*5%UY_LPa6lW77wg0uOO!NC1$-yaTW_z+PypQZ9xLeIF*g@E1|3OdJU%!^!5+vnLgfV$ABEv)i%;ZzgtBP7vV7!H{>rJ%(X8sk9+i1ZcKy1$f3XqGq*vw{_NGA1a{Le~1`3kiX0JS@eWn*cDwnHY~evO_wNVZ3HS+}Ig^HVdK6Z~9i3ybUMLc9Gh!u--=`oH9v;eP^#Dd5JKxud>w3`?hQD3AgY8<ErW%pv8K>aoEJTP4OGy<>1xW+>v}&?)xk7u5_qfDL<+BePY4ol1DI;@)LIAUA2fugt$0!R&yE0#<p4Po&YnxYHi6?80(tJG_ZrfFD4^#c8&kcDy&9AEI#HafJQlS)*;@T=HQB0h?$cn{4kBUE=0|BxScv%jQDP3;G}ds8J((GXxb-KlRM6M<1n{uK8**_GjLKeyUQvL(2YwrME}iT@j41Dq2D;^k`P#kre;f)^o1LWvP9cu@Fy!uK_rxG2-C6mJ{9`6TP_hQOItOLzmkM^+{U?u=6rUt!jS`8wH~ggO}ZP127KtrzAiVR|FMCc4m0hSfxZ@AHMJmZzlGDCj%%15RHlo{DjmCJ(g(h{VtN&d@?o2G&szv%Kj*&yk}vOI)Rs4FHg4?0a{qzEyZxJ;R(9*Bhv%}9NaGwX;e6Y6c)OR$m=P>0hGdX)N|>1X$W0c5hU>P!<A(JWYv%m>{e}R7iU*hd!P|(>un|tVjJ~7~HqRqb_WD6Gp<sghQR-JC(1`JR?e5=YHQonPFO1pqfnJG79+hK9sG1N^gY=<#T4lrSJxle0I4v1(35vkxXamJ_?29AtF<9b262jKV0rzcW{bZS16znCL%Mqu=9f%=GoGj<4d;w1J`!*!JH@h(#pK*HvO08Hfj%CVCm2sdfYkJ#$vAR7hI(Y-5f^Z}h4wTF!4tO=y;ffA%Kr~726fU2VIdwNpV)_zW-A!9Ld9D?%0FDL+5V3O~o52IuvXi*gBXLD}IS*p{Q~{F<F`S@-#sN~WA)~76LI@Za*D-uBH@V?S0^Q;<bTIno2{$YL1Fa$T<hpUGaDK#%KBw74%Rtm3l&41KncY(w9~VRhTpBJ}Jz&SHNMicA#ods)c$(gYj@kKmjhW1sPZ8?7j<gXl1*rXWbi5HEdTTjL>_aCZ{){+#JQ;=8aP`Gw_d&G$RMsyWsci}5%fg6bRtKHy?Zzk&rgGuSC0bTM>8skB+I~i|WEl^2iSb5U^D68`)B@yJx&(EKnj&EE?hD*hhou{w>yJQ!;fOCK(A__DrCpahQao)IFqCSK=NJE7<daM#=HF}_uwTrV@KNSs)-S%gPN>TiRb=FbbQ4rE`g2n>&&y2!2hF%CE<Z?eUtaza7u9X{q!i<o7mPX$lBA?k#^iG?f+dF8IaG-EdEbXZ)mk$V_J=?&0FKCC<ln7hWoA80$(@Stm?h|AD!Q4${8#K*gypRa7SvPC%rTF8MqY4p6z_cij-6R_A~%qCzz>$wpT-qMrbj8MyhRLydO!dKs|Sxis-Ch}y}XI%R5{>+!l@wOL})8=bt-i9^X1F!2AWVp^sVA2L8YoP2olx|qAmmG(7a7VV8=oN2YGrnf5}QR=sgAnqpu5&A}8s8zglFf3AO=Blcg5vhp~3m{mgK`88P*j=m3r_amuo5U~w^RjbV6xfH%+l_~LZUJoZRKnHE%#VSXP)25=M@ibampxpvf5Vzra`&aqvBVY`W#k!y$sfRxnQ6p9y@u!sizkK4+o3MA|+m<@djGG)t&_3aD2x6?H+BR9f6_Y;Ind@)aA{_q0lferkQ_ZmEVv)ni>6L`QXBfu#w0I!k|;t$`FTxJxGb_6EO1H+DRq|eo9dVq($WRMuhI}=@bJNq_gzxMW_p;jtFd}Z5gP?xuZ%#h}F9Ox&LkUD^;sZgf!1WB;U;v^6R&c>&fywIjFUKp`TFfK4J4EX(>f}@=Z(MLyOPw?aVlO94TvEra}zs5|6K&VYM=2NTg;ZAa$*U^rR%?u71RqRNFahkYuVsL93BtB^-H1@Zl?s^ZMqN-_0QsMrCl0RBDqklo`oQrZ4{?S-xJ=;$*bEBpPG2QX|7H2~{NiJXG8mZIQLCByrtQiN`L;-3Q;8NulW!LAlpQ<XL@$erJ&|+ln<!i;Pb#btQaa;Ej;5{i?!uesBJZxRa6<pVxP+RyF#sDM-^_7b}mm!G5l_5_<>sTh%@2+B9P_W2jz9UEog5o=SS`}d56>XzHW}WwU9&$TVJt#!nNyH*S9)Jr@2S%a<r@?tVG&+%Ge2&-y$pxq7m;xavokI&<{^m7ODiK1zu3BRUW3l}RV$`Z^G@6=T%RlPDsU=m?WtL^aQCB?sFq-L#23cc{%Keigms6~cmP9t!C(GES8q&EPuK%&a;k-&@^p!H!t?#kXvz2`R23!<3RX73i>=M$G0$DU;o*E9=^$PVJck#keI>h20O&T`fMzQugn}stR2s#2leCD4^XN%J`06}99OK!N?;7JvEWhkUN$q&NK>9_lcoJ0FJ(r~KGk=$yR+7`G4G~I#qHi%Mtitz6P2|8X;YN8z<z#P=k9#*Zb_`1SU)gb9O`Bno2=_AL(+RmyQ?hIwKm+R9;1+>T<M^-;b)Q=W?+Wg&@=he|XDGSG;F09u~mzWIg&JheHX6)iYaLjNFWTp)u5e~NEIW6D^$LO!E^vs4&R_5_q?@vt-u?4U}?pj1gX+DwCe|j>u&a%vD4cm4!1c@k2w7`ON$-D_WIFX;t+xjVCljBvHc{y%hag86a@bTDZQ)nJpXcmZf5OXruB*W&4l~I0BSQ$&pIdZiZf1`N|31z&dT&i_r9!<kg$#V<3r9f#FOyvn9-pgXWL#>4T4xjt(G}G}C^C|Ho<$VEilK}fh8*n$-#&eSRj}0vpgHkC}I|HVh0sV@-?wcjWULl}wofr;Fr^N*`(|L098uyZAeE`_jmAOsW)^-C0jjSFe>+!oh4VR83vHNyUzqpPDokPZk*~wWI%Vp~};S(2|%c(=0OqKymZpLoMt6^=(7240?&1hJca7Y%Qy=Aa7IPn3YUl;MfXL^py0TrZ=hfSyr*+|Q$oi_jH`_@&QDIK@PW4?V2WEsA@SNio!d$r@DI)v_MEd#c4YSyf21}G_zIN*lTOZ2ltNXT9Cr))W`P4GlmM<tVZrKkH1M_OwJo#JCBx$-0X1BL9+otE8g$qq$K)HIQ5L7VB?t+Z7-ovvE7-w7K~ls~>Y9bMddjG!^yQok`Bl4Pom3<UC-$DYA1T2(=(#5u-HN>Ncx(Y=&hf%6t)nK3s|%k032Y;J$iOqwdtPEP*TDmSJkCDqfxQ#^t8q~<Xp<afKR-dFd9+`6Y2O$3UW#Y9Bhf}6aA>Y%h=M}+1&gYf}4J3!ka1&xn$EVz?|&-N;|S_R}rMw`+!UdJ9)2`p?@=&-_0rtk}wOJ=cL!*j$u;`6rD=F2=&`W~APK-b`J<ohqh@YdIRuG75t6U0DHov9LgEtxY)<4$O*ZIx@^c$~DW0iI7i2H(6z8mAw>e0LR-fC7;~k<(hSd$nTqkL`ocIU71PQ=51v`KGJ(JldW@*T?o1L>yb0PfCnA#Y^5P`koznBEu7<U`u|i|FI>(8QfskV>^syh5|!|1=QnsHN4TWM-ggOB3A>12`YI+w@6%`*eo{Xi;@n1vYnI12^qoyDS@T#kLQYnmuKN~l^CB8WDkw73~}?cIoaRV%8L+5p_Zr+t~PFW_j)#gIKaSYd2&D9+2bRY^Z*ddM5tbZfuJ^io@pvj72L+FS_#<7W9w}$(j%DvHkVYhN6E&MSWz>DRq=)gY$?&ye>(>4(WupVsb2G+#+ATj1z{!Rn}vz{(m0rbJBEe9Afz=q{bln`9jQk$w%RyAGy>jNd<_2p)h#fuoM<u_+^qTL8BJ!399iub^d2wb5s;<s_(cEQM6?Tw#_H$-<b*`#dUdgvVq-NUk9&om%&_!(s+#Rjsfj0HZCzsk5ydR)JT5MC@><8tf*u<L2l$)cr)~B%VLIB)<lkd|G83P_4vlV*eng3d;04GmL>nbFXi+t?ys%`}?HZ>*!th){NG!f`F{T$+74SK*4UQiLJJnwjzM~n?suaS)GP23a5lHy^@JVq2+LBb8sW}CPj+|$wd=lq*vGly<$(MtHEx8MHLGn2IGhRr$t^b96p`dOo2$}QLmS-NseY&5d8)`V8uB%QyAF2P86xhDmgHCQTP~UfX1VAXA#6H~Amqv!;mgXW-5x<~Y<&x%rC2|79!cg#5qG^@D*L~pfL>jA0rmJ$2Tx(PwVSQh52QjizsU$$R4KO}MRB*SG|E?7@9Ry8i`P>{Uo_kBJU^2`=UfL9e!2_Q7La}2qG(p1`G59xvO44SEmTikJtS-K<6dqzUkcvLqjKK*E7r8uA&In06ZgSZr;_!P}O+aUr0M&9<TkzzhZbR-9so}Jo6lD8zPAcuqwa5zbRe`Dz!a{G@`Uhuq(dHo8vb?ubJm7H8X|khR_-f!O(TQ<Td<F-xWwK9G?9QY7<(J%T?kVrejWY9E+t605dCmFvw(1R;mppj#4R4jN!)tTBL;c%UA6$b9ukgB+g)g5ABp)ByCyA=UqBoC~>D}2$AxUYyubj;9wCjKkLsP%+bm<z;x$C}Bzlw+YOUkuEOaiOdFV_c=`dn!(+9It?r&A$B3?>#3kfOdmx!u4%y#5?2a5{FB?@m$H4f$Z;Ty%3H1bl!(rjX3lRvgY_zegIPftH%g0UH1A6}x9YZlysU?x0@S!?e(L2{yMe?xs|lA$an9AAq)9HH#~lw6|mH!BB0R`Sc2>Q2+qD&4c1xZ?1F+E!ub3aL4A}Wc7=hr&o5$jnq&d&gX}~+}q(u_=Ng_I!ogcLAl^*2celp9?A?*Md9%?u)02EkK(4Qp&UAT{ni_Nf{P#Zk^k+UZQkkVcT&X|`nsGE$rQ;T$VLTSmOuuV+6W#+T^+nGTDiOfeQ_Ioi(Iy>dbRWw_#fa;F;JyLC<J({L7HECfi_9<QzxE+)a!9FvrcGilunC(GwK{=gfH^6(TX!+S1rO3g=<cfS&UZkwT;c2+4>SM9r7CWMyTQWI{;bmzW=&ok~Xkz-l~!u-pco-G8kc37CF8MZLW$fo~L7>3H@XET*}3zaF3aEd0m`Z9S)s8<DcyxvzZ7JaH*se&FYF%YL$Xj84&){_bhG=9&^LD=HD!ChQ?poqfwa4G){+S0v3XuqeAh+HbZ}_S{cB@O)V0NjN!Tz9As>^v|P>n)iOEp*eX4-J?}!Qm^AN|5saXktK|jNctP1kBKQ^Q!6Js}dklSb0#gi6q#coK$AEL(YOpuHHIlC6xkDU&;|WCh{TFhC7lNpbl?|MhQQbg}HlVtE%}ITCU)}^^Na#Vq`MVU+PEjHTaj9@Vy#f4UDen>h_!bg`!ynXR0GiQ&dMAaZ8A$Y-XpGDf3}_q>7)&PqbwJy5ihRj@;xO7DP_h@o^q=#<tk|w*5r}p^zU}6v0;!Wgo5yDzmOoEMcri9aaz4&#!Mg-nnVW|OWguZmx`cvNe_NdNm~U8M1yJ2kg$Ji0pW<+?_-XcO^q>1bf%TJo`gyx3m4SOly<61QA!Pm0LWxFhX&b#2{yA3wsgTF3_$a)XOb)81gy%?d#S3MLQbi}eEHSIXGmiyd6`Q27v082(O+40T_6as3T*W3i)kK$aw|#KD>?>2~qVqs33bunqNq9dZD~YBh(Z&Um+^t*1R~WygHmONd*eMhR#%u~F{lc8%=6qTQlLpze#%>QAKUv^1Z0@yJ5CB5JgjfJ`%p~3}FdvJ#sD!JyFF1DzfgqZE!FV6<!Nd5Vfc{)pdGU~hAQuO7ms5oa`ELs9I}d&`Ce5a_VEWvpv?M*()Qr-B88J+s{$?J>q3BMpq~URbbi2`>1R~m9)R2M?obNCM1!)I)hiBZ=!yjyU9mv(C74PhhYI!^|!ld`ky)AAru#7qv=>za5yNs0nmd#n{<M&@_5tA5>R#@nZ48K@*0x}Cf&LtD>7w(+!35aj+9PH1s0Jy;$YyZP<P9rS$TjS&Mq3ng;30M6)ntpWG&A39rhRPRLF@Mz^$}oNM>dk38mb_glR#OPYKMT;Ens=Y2mT<Rp0B^o=AuEn*ricnj+nXTvv!Ti;G(=~;)bF2@CdqHk2Ct4hf6jZ;Jk}W#Z6->*JZqU=O5S*;AnWG6qoGryKKSW&;b5pAov9;ju9z>IzvTZ@4$73%aTa>WAEVx;w3{Oj7W@WsX@q6~sWf1fwX#qR!y|Neg1GHD90_h4)1kjU&)|V<mL9x!P1{%Ub9Io9QA0Rkwwa?tsP6~8Xo_?ITi-&WN*L{2q#DKca_aXoUTHEnwzdgQIO{!3S*$8z#{SybL0JU7t`9Tm;Bgwy#^wZ?>(~=Pr^P?7zL=8scCiy-8GK%hkmX0GdC7Izom3LPZ&M>?;MB0e+KPvQBvV`qm}bQ-R+W0I<$byur7nw1nJ2Z159C{>@O=MNp65IcFpWjwk1VGB^p-;b`3}V^jA=SVrv>osAI>%5Ay#a@zybwyzqYWFU#K{M#G=nL@2qc~E8Cs6IWKPZHApnzLtOyOTuZDQRhxJz7pyxrTftgC-S!ODJfs*F&d3CAwEQk5iCHt{5X^A63$uk14Ba37FgNgo9F38A*i!3Jl=9d9tXg#V#@S#jWs{9#Db(7b4Kkt(C*LX#+x_n)pW*L~mwK*-REw}a<M@k|u$mCuB1z`t;wWu`2IA|;P!JpBJ|}MTQhO(yCmE(S_i5Jhh#wPeTi2>1%`vt6$Nk7%=fkQorxADI3+X%r;wRxL!wbt`4}28JsgN)xw<zaNhpAA$<5)2R_MV9wpU&}N{}f+Ld&l4)0ATJ+b8RD9bf)NPr5B!x9;=TYig7N3#@#$#oP(j(E7kF-8~w3lgC$-L)L@U)VqP12NVasFtEgJuED{m_%oHk;y6X&PSnw_2zNi;vFeZz#%GTYIi#gB4=GHOBByNHZKnWq{ec?QNi<_jUNK?nDn3=zZU%c8B{96;89hJAj1{UGD9)BxNX+|Ec(etE$EjH~#PY}@&*OQyu2q}(CXc6So3|c(RVuvB5oFs8i*64QH9Te=57FHjP4NZg`!4LAYk*CxXcd^__$83D6&qDP>(3kpTW{1LwQm5r4`gUy^RWa@dc^enh@ho2Fcw%G0fH$t$)Q1Yut?^T>YT6BxsBXx{N8JLE8#yCnG&^{84Umh@DA(K?oU$VFfB<WfK2I`Ncc7S-TB68XIL)A<MA&lF3;+WQvNP-xta9AM*P4D2*WC1LXUVCa&GILEcOJBr(Jd(_!647rK({BQFUrzhS<Fxqn$Vs^&_-=T=#GB*-1)-XEw=QokawP^oQic_I3UQNLWcdQ6zpybsewDuExMcai;7ntorhTUcP2m=B#ib(@_^XTWPXldhI<v&sQaJl{5|ameKLM_6(Qi^K97ML%R;=#{^4{`nr8r+ig154SZ!)UAy{ei$e5TqVEl8fPj)Z&BHj&pJK~X4f2S@xG0+A8!I|w8<4k0P_LIIh`iGLmN~N@ALJEz$G3P<TxfqEE&yo4VVU6GVX#2ZqXMlDe^|=|U=2=B5++^#t44=hpu1mu3{kPb;Ov7KVHZVeW4R$RB^+ST$r9lK^BI(HKIE$N_^nt5RBamso83WJa{2T&Hkr3M8UoklTVGdL9$;-2OiNl!MqB&e~&0E8CQ9)!hP1<gV;41T9vHvvLxz;`BDBpT;5`c6lEN;s|V{$drT`_UknY#{(v3-z#mW;H_9VLeS`0Xe+TC)pgrY$h`zha)oLdR6KKj{KhPU6*ZW*6+m2(yrFGxM2!zjxl-xTA$u%j_pmAQz?&f)}bfeOA}0cFCt+jzE+o#^VsKM4%0x-kTzm*bPPd=p!7%v;N+n=qvW;y5h&8)q=vZrWFcya|=CiGhW<nOehjkDtq0a_<<Zd$5=t|u;GU711V6dG#+CE^&m8q<+#Plr#6N#U@Pxz1bu^6qmhjw@UR;*u~~Ga)aS!`$&YOc)2I8vAepJVj^KHhoz`U-?5642C8NM2^jQxaG)zp+&JHZ6l|05IN>xM3lB)~qCG77JUV52{73W#Ws9=3TBG_u4mw$^RXj1wg?~M4t^%yv0=MS<SE(F<zA7Eg2KN|0&AZn3a-{@W>{wEO(AC{ohq8Wh9w|s>Hjgos7fgP!DrO1Dstmsk|%QEX#@#3mnvcC;;9NT#7d%&c5Gf`;|t8Ha@LmN)GESC$T=&ee@IjYn8s5&-ns3(%3GnRds1`}$Z1`?>WNCS-OFoZ;(btvnnwOj`k7L`(4=-L|;%49i~tc+t}M)P|PSj?n&jYC+KYn&Oz6?t61H41#+f+1kl|AVn)h*%O2qPk<bQqis7`>q;TX4?}gY_R?vSAZXZXvySMYo$|At5`;ck(#nsH?=HqDeAgy(FfxU%#DOZu%P_?%(rL9Rv|wmV1e|Wp^|B)f<G8|3VnTLrv_7EGN27a@6Go2(qU-DLnr%9ckhV~Gmq83Wwb*?mfC(KE7T%xKnV;6@B<$qFdI^>)t@FDum18YwTZ4cA3~phCV4O@cK)GR0(q;hlTo*Za+0>|h6=6PQyW~7fvknx6{5%KvuIQr;zgY9?`Y*xv*}v7ZXO!iIV5z(77ISA))-A6Q8`&F*}*k%)h$6L0TJ9y0}pKXHX2}ke3bRQWTp2*>Z-?|xO#+8i!M2e`xATn;oatTs)CA3OY2jvsa<KrHAnhoKi1PzVx+uq6vaR97E}~e0m@b2fjDN%V?UY)G0M`%0Q4ILF(oX6*KrX&ZlK+xTMkEPBB;&``T@IPfU2jfc~f<AoM1*t{kw1XPQYGm?S1Bqx=RN!{$C+%4~{VYBaA7T+5pW;e`F=+$3lX9_9ul^K@C;i0oZv?f|L#$1MHnj+c(@-wq`8q2a3H?5vQC-!dGPQuF(XK&=Vz8qk`(ZKy-Gc3yyAzW=w;1&xnLO{MeZ0bVmi*5Q*rD+EHsDZn*KAy_c>UiPa^^Q#1LM679|v)83Em3&4;~;dn(u=63fLv%iQJCY66kjL@!97A#4nBqrQBr=-8LthJ{1)l^HNTYb8DUVCA+G5H7XjNM4%c*vV~hu+Uf0)#=-8hPAPDS~cJ3r`H7wny?j@7%6I58E10L1BQ5ous=H#>6jzSORc|sK2_zY|s7TgU<DwumHMf3DO}2RX(OM2Y$X{6i#g7Hf^#n<XZQRv&UaFvWsm%u*u5xHS9mxi?BHDL={ZTp7Gw1mmCdYmu!?l`m^e2O<v(WhF{gg0k0$$AGp~;U1Vq>=PB6ofi{}R(V|lt3h*G$iv@1?jn7bcefE&x*qNx<YL#AJd1hrAMKXY(>29FiETLWStnjrwTNcM8$5`UPZ|XNTf|d9!1^}}AhKZAOVExuHRP}<5OHRcKr)lz3;-kl|a~5I&y)W&C3QRV$FB_W`p*F9H?HW|sV0m)UHd^`qc<lj)2A@0$=91wj&*y#XlB6(LdcjK9gyPxJQxAV1=muT@ZwX6iF4Ee(gMf@i7~EuWJ3d5z%;zQILsv<Hn`qjA{n1w#Ex7H?dcj&*rVqvc%LJ#jp&>~5Xctw`gwOr^QcSeNfi9)`0ALx*B@Yr=6$*!Ct*))C7T^pl2XNiU<UkNIPZAamM4fyH$FwgV62_uaZwLW^vw8cC3si;7J~Fb0JeuH$sTnwmuM%H8F8m3^{Lql#$VTdN_^YqqyTq^U0Jz;QjUAU0m_1AikeEr`bv+X)1p@R7ju!ULf}MD6XO5ZiB~10*miTC}Ti|t8gvBc?G0s}%Z1}nabASLB<?f+9G^9GtpTnvS@aFfgBJs_OzKMKa)m`^c&lccU7t?wuoo!NyJhn^5Sk?a+!mK>FfC3K|n3KG`uP?jtpu@5BQ3V~bw=pYmjl2|$xFmMCAcZU+LKcA*iLJklKI~C<`8vf$WP1`r?H<eluu*Y$re;^jcX3Ta#(<vSIoe>Wkoc9;z<>lDjA(9&sYZTi4N|i9eD4QmNP^mft2;O`dxMV}*cYj?2_U6{<{#j0XG%?_TFIj3R0I)bH1Mg9wcV1dg|j~-H5Yr_sI3MV6l@xRM1)y{g=jf1L=%tv%xm{mA0x7$9=2N^1o_b_xnr6HBZf{%o?`5PbGE1jM!6}r56oE(jty-uJKjrd!fRoQAglVA5ETHdgw8e_Ar<BH+tvtZ74e-OA}vBivT@{<`hdYH6ZdU)jAZVDpaLNLP=0CM`iM+7k0J`=7@2S?tPR4>?G)F9#}TZD%6@{R0{s{wAde!NK|Ff#iV8;~(P4ZchVeBaEF@zXZRjjV%7)a;*>2GZhN-;RaNn5W_cz9=?CD|pS2RDEP0+$IFf~|>I4gYouy3*^x60W~loL|_J&Z?4kf(wXlpiS|VmWE0P;nWNm$~q|dj}aDGK(IvA<pqY=V}J1=2FAr5Us-CTSp&d&>q}F7jkZ#rh;4y4UmqD^9j?tbh>81>=(oEIBE}+PDcL#pPhCf`5jp$N(+~@?x<BVykNS!9IVnIDNYyxBcoM>drL)wiii;;RUmPOWh9U$rsLm9F7Syd5h?bYvl7HeS)QTQ<+qKRgEHhItkvxdQ2`p?FJd}MvVhDLvOY4D>of<w{Fgb`0z^vMry^P|3d(RRq)*^qUmm<(--MuZP7ck+Z<Fvh-+n3N8g&D?4-Hus7>Kpy(UrnI#WOyJ!cw?9t)?Phx=<CKUc_s(Vi0$!U$R5HptxgqJ5L9&u*|%JS{P!miwnZp1bfHxv-|_|W3byA&xmspA6u(G^DJgDw1W<q`pvtEF-WXLS+9m3&clgB<A?Q$AmGx-@IU^>P=uolHGbl<sf_c5W3;X~5y@u)3Vw!m9~D6p7b_MgYA7ofK<=mmjTNLr9{`|%@%C=tAaRp2`WLeNfw{wgQq4!H+wW()*;&xD=AX<sSpJ!sCV!v5##GR>!Sy!~@pkG(t(tlrff#>;2Nw_rEz4QKQe4Y#;s0cg3!Z)Yu-8g%pT&)jC*(e*crRf~ahk@viZRFy<~ZeAvj&v>nu@~nA|L~TRc;pt$M82}r^0s`j!NV=&N|6kU_`0|mnoUlT;()%e|aW;-3>6D&~+*tOKUcWNEKAxy#~i@zhkZv<x*r_+W~BA2tYd1@%EljU^}jwH2l<|#VSZ0K{7+3jazw#Z6OZFBF4#zOlU$r(g;X?m!g)KQ7cqa@MCJ38iog|i*NVOYT_d_1?I#NopICcSpAovrDm1JiCkpa@X-BL7qqTT>cd>I_ri@d5JL3adz{=l*q~k-+_^X@gqHa1ka7s{u|@NSc7n$1pEYuhg>ibR-W2%nu)~<VR7-xJ+<)~cq?nA09K9kEllNBy%oG>Ad1d_Ym|?Z$MDMjePOvPH9dY$*sn1pf#o(9j2tP?ATyg(G3PNz$<d&N^0iLwRao4TlPG%K{DVh#iSBS32yFr_=j};s1y^HQOAQ<ht!b8RZ*F=vI(}Rj|i-nNA80(4P897%Qoqa{<ooK|D)lnnicPjmYVy&mQU{O8pSTR7NJV4V8vaCE=>3uaaQZ9@2Cr=L8bp%4Wn_sQb3nTKJZ;A!7CVA2>haag}7p1zU%+V34K6jozUN%ql!Q0gF%P-3|{uxM(8_9HJQF*9pq-prA8@5;dz2`74?7%Xi7sO$z@>PkSb`@ejxPrC_((fMBqGz-=sCzk4I=o1ojxl_7%z9<*biG<Y$-t^put$goz=vdCQX=xULmUkQnR+pVYo$=Vuu}k`)y4#@?k1xd3D?wUk-$a}O>7`<?E7>A7sWoJ`@aik$dlQkxzV0fo9}3U#=|%O8^k*fe}MBOe5s?b2f_BMn3-_<O4FddhW)>^8&L@7&DVk#u|ZPntZ%fCR$Ga+x!|ZEPG=V%fV+r<`+VpTAh=tSH<~(fEa(TD0dMC}*i{(>*L!!)IijF90IUx^fr`PJ598}lU%bAf&}AR55S+Oe(9&IPxyC(=+Ilx^IfsoJ-<LYGDqn9uwW>js`z?19`D5&qC<(g`;wicT)|4a^55_LTWZxugT`^rBaR4W~V#12Usu0fXG}6sx8RPTr0oOW&zgs5t=5XQSCaT<Ayh-vBBItj>M~EhEvafwvm%2KTHPV!pJuU6Uqcf<|ovoB~zCTAj_;edCXKF83PLjL4Jl8V}+=x18Hnt{L9nD!I))<(3iplSXR?rcO-S2{A9mQ5Xo`*3}u9#0VYcqtPj0zYW=|4>u>AvXkWYyN#-JJRv?2izv*Z=e-dQdPwa{>EpG<7mY+v!FZly7z+4Mx@UMPnV^#-3zcyEG=YPr1`J_<csGfV&9K7q<rwC}sUVoiRE+Wzk{)()qy^#oMf^l#gNpz9ka$N&#L%7MCN1mzFo(DKk3?<95N<ePH17%Uu|^yzNIdR-QI0AeW3U4XbYjMHa<tsE{`+Ozftreh$M3FT`Nr2jL;Q=(~1vSP6Kbp6kTDip%Fb6CqQ3OIW=zKEDaisd?fR255c!fr|~<S|##|t~W0$p?j7rpEawKbtNpm11@{odK-*&Cr7>M^q|$2=>}DL!7|GrYfzXwUEZ!R+vrngrwJ#i%hrkm3k%o?t4osJnIIp*N?J(d?jP{Z^Z-zvhdI4;+O_Egc)=#jzTMHUfb-QwtRB4#iUvWfOX>_k6RM?A^@Bo=y1ohFs=$}c<ozQue3`YX(SY?RqsajY2DuK(x-HdTcEUVZT;}?vX_9v1V{5dPkScR<z`aN-C}e(T?WLjoLuU~9iGz&7S(lElTQafierNrd<vsl@2nQzqs^?tB1b%-0(XM==0#~uuo0%!Rxg=3=D1S*lol7{1mrv`>&Clj+X-{x7%r2-G+!|Egj0!fOLEOEK6i%ulp~PsZOt<6dyHZyBWPgi6Z_2!_ZiH{&87&10{Hb`>9OX#i)795~^Q2=BIR@e_Va_4Q>Y75q1a7CAX|%}0cpKB}5yxym8D_ToUKsG?J}v-bK6))Nei>tSMEuzx0L&`BWA=#x>u!Kiggq#(j<thAP&`_kyk!KAg92FB6pr7r%~ar6%Z~|g#=&_XyimBdI2+CC#RH)d2SkD>>_zgx9NbQ+1Qee*m&Fdd`s<AYDAjC&A#i5?N_g8K5inBM&><>c*lNShw=kjcHib%SZzPzvQZ+ZFV=Cg2qHRgCl*&z~w{IALfZ<&#;q+EpqqpiKCr0^KRh4LWQ=15b&U%8J5o5F8;Q&OO#j^DTVN=Z5m~u5~tn;!`zeR|S!7-=MOKyd~XjHXvjU5z8e?Ay5iK>mcO5gpbLf@XGr{s>CrLuw^&dU~{5!m7749?@jfANC?-uoA{>y6>qNPrm)XdI-HCZx`$%D5I5aZ@~JWv75a85}BXFSWWqI>w|urJwK|rH(DElFk9ah3d#&VvbkN*uc;w1Q3soO*cNU_X^#pt~7ObSUx1!&tAPhIeeW1_cMghRKLmw#epK16XZ-<=PI1zch~`c*^xP=TFzj1vFC&nr{HiWGw0?Q^#w;%KT(6az%efiA43Li#Oc1$iQxbi?>a#hZJH^@^JX&tP2|4$-BzSdFuD21CrO#-MORNuTCImA2h%#JkrNkO2V=Bm{RiKYQ6=Hb^9nv!bT%%@C>?o;vZ1n=lcU(hIbv}Tl>cY(wH_NOLdO5qE~R<ms6qMcnx65P9*XYd7+Dy{htG`S3Bkb}zbr%auu7#VMEftC>3iwEwzLM+YH1IL?>g1q5E~;YirK;?p*62;&L{dy^8_uU+85uy-rw^`^@+PMmFmCZm#R<O>9M23U=?7Z7KVSYJCL^w7@`Xfu-Uw5oOfN`9QxcxjoD2Ce{^_5Q>?XSX<1HE7exe&>Tc#RhTG$S@Cg4o#}i~F&8e4CL^#5|&4!Eyv7?0ooPYB*zMLOb);eG4Yxq4S{vZ;kymh2Y=ucbk$FeqUg>E0nV;cL~(D*cVBTf&m%^x<()nM{7ViH&rhAUYWhupMxET_nX+|?N%w_0`EjAi%A0XH~FYG<TA9GdRc;BLRuHZUmKw5v>?R9g>aGLr#8)CpI$eD_{2Pa>g%P_pn?R#v<cdD4-59Fu0FpStcHgF}p)=!)gB@AwGGE3LOSWG9;PT4Vc0oXd4(?bO9O-XK0PGJMuJGE(f=xd$Pt#{D{0T;CS8t=pqg^B?uz3YGd|nuYSY(`JA~te@o9l+U+8gl5d6=}*%lJuFZ?FomjNS<BHpg&a>34ZAc={9xaM`LnzxwT;wJk{fj)obV+eYvb2wW&UqrmW;pULnM?avzuT^UEWoB6neOA*0}V)2rIkgP;Ukwe6AkS5pGb_s?Jpxwt<q~#oqazObG?7<A!=GyR~%(9WA?vryv(0hFpt`e#KC#Uoc|7l5Qgi4KYVT-SNRAQ0W(vA&TJ*Rl90^c}ehZih4z$2;*Vg6Nl}Chf!R{hp+xWCXXGCv%?$7I3vPF-$M#6c5ViGp{0~A+%e+UHP|qKDGaZFmk{|&Pc$_Vh#opP3qC!32@q#(>l4p}GqW1y9l*38l^G>ba$Wi(uM59|dqTw$&fZmzKXz*gPI`diqzItgej~}&yR0x(n3_vs@0K1id&XCfkqIr_aIaAUm7GoyEsMaqzC^|1Eunryns+zYqzU8~w#VJV4sdkdDiQ@bjLiMy-vBdGQ-^kgaDArUH9cCa8Om&&?Ni>RroNMTz8fNf{W78Yf-=JLObIu@JQ|68A%ii37FkMRq#)Vrw#gU6dt=?5)+o@8>YB9xTA!5TSlF?vz-XM3<NbXaxC+|%JgVBrSg{}wu#>O#J|L+AI!_64;8jB0oHD^}aE_bbLDzLY&X-t2O~TnDy;zW7{*ySmlv<cS#FWyAS!GVKXjifG?5YU`iZeJ~b#U_1l+BV%9c~ZTz?2V!Sa0kb6F0vCT;i5$p@M7WJQ!UyfpAb19fa8p>vI|?FJ}uP(u*#z8Z&Zo6uO(3U{$`7FxK0=ziez@0I^(lc|QDwYQx}yG9i0?D^xv<@<#LLGJmu8+>iLDcI_au`744V+6Gow=HVZcd`Z4+fKqp|GxrA(o7N+7FEd{wk~vP)Jhf+PEK&Z5+nBZjN-qYwQZLB1mT?Z6v*|%o=f~%?VSL+hYPH2ofX_`@2Hcy-Bj>Q5e%bc_n>_f_2XZ+>dpY(Q2l9Cc+WYO>`Tix5=-&CAZVf3BDQ<O6c@+-fw`zMHRsRx4?w$u%?T=erjGWgRy^9KHRgqw{_vVr05OVdQ?=2t}r4$NC&2SEU=Yp?Z7(|%8O;?2pMGE$C4>%g!h>^Czznb!HyYG^8NDPR#VaoMHH};eR@@stXanx~hJtlU0_UfgkJQiWeUT#bS;Ajm?f)dCha~#H1dAdxrT<nKdF>7W3xe^tl9qf8!fS@5rWb>g^+cm<?ZnPy>0m`-YRxEcA@9gb86umt6zplG(v9;+?v-9e`K2~H=jfQALPQ^^*0;!VX1|Y#7FlyO2yKi$OVzsf`I%)0H;I#vFgAFrmOR37LwRFd-gik<tt5u=lsw^bds<bcGL@}a9pe7Wf3H>SD9SCY`&J_RJD}sX({YOGFq1FvuXxFHy(wMU5Ba7`fbE}m-b%W={i1;XC*>FOlF_dUnxqdfC4qb%Cx3831bk(_(hq`D#VSw(E&*nA@Py%WUsXp1cR26>t9c3>tEA3b*CN(z|<W$dP5PxF3Cb_dYDK|A_6prF=Dk||+&CV2kcmYG+e$glh9g}vW2rnkCJ2}$USY=Rh3~P4yli9*^!l0X^InAD=^b`AYP{hB(wB^^Q_wSe@M7axd>Ae)59<M@|T?|{W1H+JA6hPDZhCkF^)k~Mo;WI%y`UfnV_@JTR!>7N7Q*?kbq|q6Nzg5wS;VZ0YZx~Y@{cr5hP3<5vIEVxKrIgS(+}Al;GIGC;n5ihBOSrNr8nA)NzxrFQlYm{Y1>2r^G<4HM{}GGoI#KcYj@!0}v*lWEqxas>AUAso%78k=?0UGj@$%6hY;@=>9Dj#X^#wI6;ZIS@ZwY@oZyrTuB$mrP3b~|FZ!!tN<O0uaUudh77&@KRrzuDG@#~GM{JHlFuCYvIQ|TEJo+g~JQ9@ng065A$$2c8le6$infKM;+CY`mcA;w;4M$5IgD*WpbxSMD2_|ILLU7}pBVjrHpAbQ>LHW{UUSpu#ZUx6(90*S9QVN9|N2=9O#_Fu|d3_Cr}iA4!nJB3zqOm%kH?%uwC{||Mi*y?))?h%Q?<Gf`*ceZLA1=fFvsaSdR+m^YC;sF%=)|Oq!7muTV_<KBb$_Sg7<?d=Y<n{ZAu1VbEG1GyUqxozt*fb%xr)fr}>G$cYJ6Wwb$#uV07T|&ZunM)z$&ace?O%CJlgI*%VBsYJIyq{fApQWiMGzEwlfY)BZA3QLnd5J`RQ@~J<Kt{*d<59lU`=E6^mtITbRb%6sMX3Xc`^H6D}Yr9o0Jl?m%lP;rjVRRD}}ZMSHqD?e78v^PF^NjLtstKZ?45hp-9d<xyFlrd>AYHgze8^V40LhM#R)bI$}Zu0AOzWhlVDCXW<<LvvoBP&m|UpT{o8_$wy<Oxet?Fqvso|Q87LrpMU-~dZu2;suxzDxv2{UsR-(1QXtW)T7=bm9U$q`O&fB=2bsE4^f`5-ZIm3fkQMx<jowT-_o`gLp%a{YM$^UK06EXGPRSq2cc4ccsDP#=Ve7pM58Q^LipxhLD^zTk_KhYg;xO)}1%r(^(zmMEf$5I4&o*DVb7}ic=pTc5lGTjTMWtF7e8kg!vuKJ<HDpCBfM>PSj{|Z1)sV9e*7d`G{M)<!sJ@lbE)UET6%Q9cykIX18A0JBiw$Y4j|!_`{U$4+=V3E0^z$qj4P2_3djIVix*MZdtf`Tz4Vn^b{gywi=i&~C*E-9G2JkVUQvn!JlH>ThHuz};^cT-W&fVrlYz08M#8)xZr)}ZfdLQv2_q5VGB4<ffaeVT|(?u?fN8X74`tw_w(-q;~l^zCaJkO0o4UY=Eq!sJk|0iLUI&n{A??6$DF$<z`XjC_v!IzxKbddsM8-pQm8NN>*YqY6Twjp1c8d#J8nx?pc3Xg`g+Erx@%6qt5_uG+}hwC)+cGr_6VS!>!Fk>>wL4b^B``RJ+sjWVdy<`?N@Z@S)-E#B)*jse+`Ao{5LsvS~AW#y7bi4vOiT%mM(Fu7e>A8+vIeksk!!VxVnC!d#Y$fn|Vzw@UNvBmfFSSc<nx9$A7~8k(EV`(5L5=?GRrYhl(l;oN=Qb|}oTTxV-71C?RZnbs?tSJ~fU~S5>5SXHzzCu>wDyd_Vd0eoxRI>=34GHOSPZH*dr98}IwE(S+f=+fG-lt0%2P51GkQs&8jKtl8^$gmP!Mb?gIKgx?aeeQ-Z3aj)i8IaGf4~}auE(Us_Qo3|Jpf9D*^6(yZ8_v2W%inDW&$dR`j|iHSb2r$G;LPeA#T#-~#zEYPo%a6itaBVz2!kHeZONY^1mb(63mI9*|yZz#b`%Dzbo8)<h9?900XX&fPN$Dq{O}+VYl5e|WrM*6H{H8zY;VEx3?lbuhX?kDuW!heO^mK?@8b#5`0?3_>B?){IACP9nqWfY^FN))?cZ<sy%NjRUm=!k}z*vU5qa^oy*fD%yB>Yqj^abfj>dX43XN6+{x$om}OiuA~WIU6~29khFvSXnc3&(u_Aik1B@nIn;fr5xyYnen}?Sez5K;-!Il?*62_aC~medyhwiji9!2TO%Iqylkn%|bOX$)iF0$9S}j}42l^J2jQ8s+PJG?)kQ919`*5j-jI$U6(IHn|tM2V$GP|z`BL3w@skpwI*u}Ec<D$icIS|G^K!!&Bid@#9KPorJksS4+(A8idt_Z*2999I7;6#I7VwVIe#6HKtgcfQ~n`ZZ+l_~nh?febHKB#l)A%v+BCbXYx$N!K_39-i&8r;{5n=d+O3n2Gavf9b89}>+I%A0<u3hPafNc06Zh^Ua#^*Z6xtK%gt4z^@+cBi|2Sur+pGkGL7!m=U5MvV^bGeJ}&(F&fw$3+h)NDx-owQcz>&&<qwaJ>@>ykufM-G~AZ49%gyWt1amcl`4=dpT0Z|Nlzl0Y*UaMi9mZEHs;AV70248=`kBP{XG=$W<$s(rNJLVT0?86a@1HrN#*>l$F>}f{1}WumrVX=#?@Ioe6TvFhdPi&R9jUVYJ%KP@jy*kXsSc*b2eyEvi>)=sPpsC29A;GAHF)1WE}@3bA&7Jf6XT$-qCYzyiI5wmuE)nxLcHnBbh9tfThtI?8?}Z#7K1)*<!1x`sJ^ponob55?vm`cf?ZDG$@@(XLqX`mDol<4t;#9fPgFj-SszfrI%F&&PBH&|9T%z?%Ba){D52G%3vp^iYzkww#(?C(lm|nYNEbM0yL?(QMs<^_{;7>pE34G@G(KB3ZJ=<7Y75awK$ktL7RWNs#}Oi>qdGb~`})rQu~1rf3=N9Wg+n{Gdh^ewSGfYhLXT+pU>`racZo;h+@2PKF8nfJ{2r_}59gY26YY3YWLjCrRob){(?Ee-@hz%@@nuW(2#<p?wSV{BjowS32C%0jTKW>6J|Pkr#4pav{sfg}G=$qci8Ctbtga2^{7~l8f{RNAJXTXC#V<&t84Rmc206)47kA1*x81fU!=VcZ&189LVe_n;q~jg4)*-NQMyBV?-O029e(yC6=~2BA;ROmyS+0fMqZ>3o9E630CD%<kF6LE9%@Zq|O&a<#-oL;b!`Lz=P@hm<J;HNS%#^u2(m6f&h?@tpi@JdkJ;u7katFdgv%tQeHpeG{`Wj7Hn$Z)oRdB_=2FOV}R{Dq}#hFHx@Qo*-|WE|A05zfo6oTBm{0#9TSsj`9;AF1{J1$f*Ar5xKZG_#d|>X+l5s0h?+tHesZ2Q1Gj1UK%idc^j=dwhlviF!)bCseI6B+@UGYaGD1A4a(X^A^sJrQsl`llKam7+Fgw^*^>P-!R7B75FI!B<oJmEw)8L6f-+X&{5>N)X?4SA3MNgh}<QPt+S2JKCEH5~54F<viz1@-i6Qhl3BK4A7V8%Ta3UXkfrZ!7^reJARmx@y}F#EAwzGktaLL+U9*5RCJ5<b{!E3z~IIAqgvOq_YorDj`XCx7@iA=p*}g1QH8P1okosgs!3UYA|%+>`~V{8x%E<pDe8)k9{;kaGWuP~O*#;ni&(;eu3b&~dw{A>+|CxmFKga07KZ=kcaCt<Tj)CyvzZ#dvI3aDYRZ#;9u8e!nCi@3Dof8%!Z5gY4Ct0AmgH^h@%}Dt>_z+K|R2rF`61?Y|tMI^fw(9UW*MRcS6qe`bY%eqp_;0-GQ3&LVPcwrq8)f4D|j-0{t+!JXv%S$mhav(K0)Ig(Y1$yc$nPm(UBGs~fUq75YdC-NXb&A?HlYScv$%IcdkXG}Eb!ypPYP%9(Agsu_`-7{ZkGW9cQNE1B%9Edoq17WVub`f0<m();p?VGP~F5SSJvRmXG%dWoK{h|+!WV}b7r!IZ~SZ_HEbCYx~?Y2bVVzKF$nN{(x<I$2JQ&ee1Lf&q=_9J%74VRpu{_lCa3a+*_qru};HC>NsiW*IY_!f|+o$iT&rI-Gik(vR9X_2`NfJWq=pHuHtrf7K)b=L9%8o~KYTn{J_1`U7<P&R44K&}_6WHV6JR!RCK{+LW5^kefJpN@lzQlv8$pxGA;Ff&U2-bhbK`Ec^CP&tu2ssBCQ`TqoZP%2LM>qN_A96Qvw3zYzL)p{aY*zya!H??4lx%4MD4qw`qKaq;E8D$yHFYgrI0wRLhU+GdFavK4_o_D;UK4^VKfKaU>A2s%u4AX64@Plv-D6AYA-Q1y(;XYedz6|7_c8-1bI_5Q<<^1M4qGPP<4jl_5ky~7>FSnA7j8h4eaU$!Eqc}#aBB!g*X%Ylko>V>!95lYlrVOS@Ujmqjhs@u+r<K2v>=~<wGE3pO&FTGJq`DMXfwBc;v1AJkHb|_zMyFJCqbBRxsRqbogYO4n4jbgu8@CVM8gs_S5_<AQxqu64!}(aB9?5KFzerTqIFpH4d>0Umg1f=C6IEl@4-7wB^wob~IAs;Hu^bd+Z~|7CXYqnS^#`1sDsj>mej1&*U_K>3c!w-E^Wlsj0RC<|AUC_Wg9Ipv^D<MKu-4nBn|I@11o|@*97n36NI#zs<hU|1-sdT-UtOjdJ8eb}7lTKnfG!IxeI6@XvE+i?%;<7ug;*Nwu#qNtSA7G*u%tpkxVozDSuD_~U};lwH0mOZI6a|64?Jg8eE{SGRzHlY6r&%QB_P;g4|M2Z&&X`=o#%LpsOnTHz(}LumFG&p`=2UQ1c?Igr<#~E!j+)%gUZ1)#6TO#Y6nJu0w6)UxZxItc9HGb(49<V3nys|<6+b$8TERRAWH(Vp3WCK0Y~4U6S;PrsIaTS>~j;BltY)9CA1ssi!)ESjIDhxJet=dvLf8!3sCQ@K|Jb~Xz0P$YplF73Uf&j*pU~>WhZmCQ<SItqBXA`xxlDM>@mk(9xeI>^|5`Oav*btP4R(60;%Kk(G0EN@dy3lbev&{NNmpCx8d)3AP+niO{H~szP6^jRzV=iZB?DuGxDH*M=(OWo}kEe!`;*^K1eVc2QA-DGjWvR{2BM$Pn7OH5@)bytz_Bgy9U5hN7KJGHjJvtBofvCL{3vEk&it>Q*`+XGO2zdh)neF==`WSYP2HrPNCy1MZVEix1gjCmCfOsN+>X>>it>WvPJtGe+LyCTC)1kjGh|S2sInF(`?QWfKjcbZEu;3FKZi)A)+iK;F3+GCS1U>jb;Ly=`Vl;i3}<LiYRu6CkFvw!cWEqEuPsRqeVwpq|wllL346szlTkorFz?gn2@J%R?O_k@r4&8#DVg!;5$w51Sf{Sq<U2tvISW|R-bLVk^%>tLF-3@8oN+E@%^g@2%lmD_9E>5gEC{7od#J~0A{T;NH9h5*kyyny`T)!ThnNcUt1(|`URXs=8<|K<5z(L7N*?MkPeU{4cefib&uOJP|C*oT#10U0){sg8bs(<CPm{-vJg<9pC3NGxI=`N;6V0xYmvhfdtFR5x}Yw^wB)QU|3YXXQvF8Ti*d`EURh1*1iuO?b4f;<CfU)sF^e_!iKn|^#+I3ppgzK2f?OCk&?1Ewsc`AZt%s+8YV$3qSQKh+W2nCs#s%W}d#HrUSSsH6T2W~oGMkjDv00wx`IRpV&h6@;Ix6Ll!D61epCQ>7=BY4U0(06z*$f_A>Aa>r<5ffQPIl8?TG1!*s##rl`~K8`%DYB~SHOf-c{w-CvSAl&^>^y`1*jw*s!=Hjqf!w4lg%+sHBhnv^J+U@wJ@`xVtimHjQDIiOJ$DSKpTd=+)=tIvgtK40)Jzlvc7@KF0m~}3l|UzWbwpw&2LMhSYSn14VxsUQoZnC9p41OeEI%I?V;^2<b^nhp22S-A<($}<H^m#D}5y{>f$g-rSPu{5@g59!Ulp6Hp|N2=|FsnFuPGh#eT}1l$$it*7pO6EUQ8mF)v#&`7}DC^?V`K1Ycs05K{-CXq$R@RF?{3GonEn<w1-kAaViJY%jdToNBZQxhb>7+%AbD=)>F449|?H6C_+(RX73hEKC=rPC~}L^@(_WY&_}cfG$`U9&Bh*T69Qa&oage$6TKkG~SK%mc)RWQ2oTh>qKdlBD<HZU6il@xurZ_M*fhK!!qvS861k{2rD|UJr%5|;))`Wj%cm2pcxlDiFZiP_=I;i#PyV)Erwn^N0^s@(8F7moS^lR%V6jWOnGZf>!~zvc{zf>r#0^}=zGj&kKxOv3*icUWumJw=5*1v67}@SRH}dv12I?E+Q<n_WRR97)0I|BQrNo#9_O&6dX8%5gAmL?g&-}*GZPno=w$%hgy@|*o3KT0WJ~%y`&&v^uW-40y}w;4kGm-7;_d;)4x8XD^kAgL6F$!()>VdOiv-*ky$P!)DCIY9b_I*DuIvvRE5e1*nHUoaeVV@L8v01YI{YyV!;uccLpCZg;S>Xhcd}9%v3q;nE3~$14B9}Fty2!g+G{hvZ7$bFL~byCfsE=?v;Fe5SHZ}&AlWXh2ptNaYXaC=tn^EXLhyd_k~8J<#q(R+J+Q3b(#`-&KUEj^0mJRE0!r{q46*6-ft~ChmwlwHfAKF;DazDI1OjZp9DETX6E$*}n#FwgDtaP;o5=h!N2T7vjTp-~l!g@IB-ta=VnSMqGSk{Lr|%}*5u_}(9VlK&oda&g90gzXW{#wNtprkV<*w~%3L|S)w!B|0z=8WMKKTsT72A-)!0n-rlwdYy_C3nx?fnswT=`6G?Ro;z2+2XT45v;}zUfx=yP0UN6gJ7Oh5X}XSK(;_HV6=lit0rTzBDVaRjcUfH5D^omQSLYFWHZ*SH0Ja592aJBtN8G@XE`r!JEZF+Z%)*l*P42^8XK(?|nA_@u^x_QQD{bh;?&Xa^H0#3J;ZPq*S0OTpyw9^hDEzG4GDjvp&9&{(HTVu%E-Cg<z0HCC!%`k5$w-^0%qff%ehXQ-K$?z7`mmx&y?+ZaHo2RuzDw;I~pm2vvvZ1|zZqZe7I;VpVFzykcz;9npiTOf+zBCT-QzpQF>6h?`g`=s&!M_@_7i^Ow^jPUOa%Zz7<GUoOi>dQnT@5Y#l934DvnEiPl7uTJ?3w_gh}HIJ30Jc&#XoJ>bHLHom8CINcumh}y;sKAbvl6M-)99{|`8zsfQEemFEPMT1ZtwPAVn@W`+LJnH+Pryp3V>nG1Xklsz`6RjX%IQI#gi7n<2)`u7$fP_s07GM@s?cV`vciaDTnWcS-7Of>cvx_&#(O~mMOk3V`UL_?M-?{@!=8DJ^&f;>n+V-23I0Fi$kret9`&b(N)O<AT#(4h$DM3hPlLJe86u!&>}FoSR5xE#+zkHZrO41GkFwljFm~1=J;yED=ozjwW#ka6MmpOWZDpM07=@rNApdx{s@!?K*q$!Cl@Kx;FjN0|Gh5jWw~pF5GikH6s(s=%+%iF*=Icze+VOFlWcUM=%!+68=mc@P6#DWP*Y=x3Lch{Bh`Thi738=}IBUe>u5O<xp?gt?z0k4N-ND`pmXJ{rW#01?*Q`ZZW}CA|ZHBwLK145QOfr))A7v_*C^;@^pU{++QW~M7t36}xUP$5}^6~aWNt5a$YR4=|C3;o=SNG2st(c7}<nmDObAqeOMLC<RJA5->pa%oe&04__k7@ywR@;+dtr}vyM|{aS{tDTIG7<#aMXWRBAfGiw+;3ly8$kR`*pmr`WhNx(CC*)#tO_BdoB!YD(1GRly^zxgArRW+(2_fT$~~LecMCg@2F;qE9Ar3ao0mW`_C0A@%Wro*p0i=Q9W`Jv&V6=bREadvob>_`v;uD77c_#nHu9akISUrti|w&BSm6TH_o=zTX~l`vC`R=_9#_KG|JN+gRG)Sc+jWu>?`F|C$S^K8X5aqn6n_kz-T+pwA1R2w$)`}w<DL!guFYYGq)hdB=3t`tzkF8;#X2j=^mU)=NEpb2kpv4WE+M_eBV&P0YL9={uf*oOX1a5CZ$N5+(+?xOysjS=^CzfB09v4AbclCB5b@?9gu}L?6c|L8^!Kt#uY}h9siL`L&Sicx%bR=v{Iqsf1*ToO0<v-EI;#}z<;X>qQQH@=<f4hHklmI%)rQFuaD$VNy1zLKK-e2PtaTlgEeZ$a^a7DqiH-ee3%v^xO@OjY1$55RY*lROCZf&Dl{mWp5v<PpHI$sb&n?0Dp=ONJ%nk?HNB{x;2|cu1zz!-~8UDjgE{D8xpHG6rd&P{VEe29Iql{+Spzuj>iRuIPwtXYn7#@E$W<DM==gw=iL~g8|2ee!RM4CDyN*=6y4y@-A%R2Li;f%%CEg1#O?QR?dR9dD6#Hxr61$kQ!AB;hP8T9t*01ln2V8zQ#YDfW_yU9Abth&yDyq^%@3CRpJ(zX)IMZ{*||A#w}-t4T6JjQnw_k2f@+f6W<Igwu2dr}!L(LNqH|3KfY3pBu;7dtp)eXeZ-8j4FlFK^QU98AfOe4*Hi3D_i&`0D~h<fMf~k#3SxP^at%Hl<xzM-wskqYOPutu5AFes)kWdp-l_|LwKy*!=U5@~9sDr=uVIJkG5HBB+Hw&~DA8dPgq|LN&K4j1OHQGL_!6UMH&qbFq<FLT1%+36o8nssC9sqXcyERDVNN`^~VF3JHivh+#Fx8LBPJ$c}wXIaGt%%14-#Ef@)Jc$^9mr3l4RR4LU0{fc3#Qn6;>r=^F6B&a&wRpb^(AOSS?0Q(F}19;w<b*I{?Wq)YAjX&o{d?Ib8F;bLJqO0Ize#1}Z2aLDgRK>)pZst^B4sfKEwdx|{@kM1e%JXyHE9fODX+1N;E;K5kKlO*OBUYAz15lF%&i=H=K2wBZnsg+QD?*W;q|^ioDnA0qo6&)B{HHi-7M%b)Ri~2@tHV{k9Rs79+b11aEP7sfN=vpH0$4mE-3R*p4RB1+fJ+59j^^Yu82G^Ssl$cLE$_9k%6ko=I#TK7CE(epj*vhxB!$k_tKl-9HSW2rJ5(K<jGga&*6m!zov{o7b@EC%i>EywoR#B!F_qSk&983TrKUi*pQFv4K52wtn}h9QF0*WD@I=~e`DEEwnMCg#w*Ex9rL8bm_JQ9&x6n2ie9`oRo>n5mF*aE2({>VY;B^QPegkEG4GtoiR~z8cC!a)PpdBM&9p1MAHL$erC3zh=gca?<MtM33^1<!ukLnPqRJw(fOPqvJK3U3ONx6&s6!8yc&(sGpqUK<EQJ9?vDhdXOa9KBQS~g%=f|>#9`lh1gfg2+LmsSJyjQx+C7>bH-aV0tb!*SegkGqGq<(!t1){%P|Aq$Bm0^-O`tWrwgt%N%cWP@BoPcJFEz=AGhwc>IwB7ItRqQElV4L+6J`pwX1YbODR=W`K*zb&7V9v*!RW%wl%!y+~rHy7LsQKQbnN-CoI89RqsGGer*I)`_Zj8RT^4*ZUr-DxAro`yVDbxxDfEEh%iQVA9+cujlj^x^6N=of9kLd)ZIS~??#DdkYOroKAA(d0oIDyAPFq)J4y5KI>F8T_R17^(dk#=Uf)EwLrJUxJhK?h~`*aoL@6thGYl;(kPPpv7*XG~fEbh`A&HUgb?<JwQBl#xNFr)|o{u3VI6BDZu(!{1vP&A9c4)iT@{+U2GT;3%J1dV5UQv@TSm&8!c}DpdY(C4FXZOS^SN-C>O1Jl^1?M^AC(<H7JyYd_MpY1=Nbl8cRJ>|I)BBmMPFE>S?r><TIL<BS)0fgbyDUvGv4<-F+GB@x8hHF=yqdTf@u=OcbR@q)O4oBvHLU2NrjML3Q&;%5Sz^Pe#*7SAj~AGV)0>;pv;<s$lDai(=NcD^dpwZYLtfn*k6_br0`iPE@74KN{lYk<p;nEk0p4w89uI0Z@n*AWT$|4SB){fh=nfli+0GZlyx22GrHR{mrN$%MIEal;kZj5d&q8F87fXz)P)QEjLI?RQf!|7)^`L5u+TuI(RsUW7trej*u`L*ae~I4)9RYq{W%ExsIyUe54w|w>)gF8H_$&*;!>6^u(Hg{v=9fiF&h9+DYO(n9bP4O0%z&w@4Cr>zZM3Zc5&V+RBi$F50jUMV^({h?Jq_Vut{QFzB#sjK<OojFeeYOAv@-(YP?JJVvr4-)N?(A;#n-txLOzi!iTRf(9OEm<|ao_{RAJ=ymI`6|y?LF{(u^kq=sdv5acKRFQ&#Fqv2LyJN#m0p4G}K<vGSd9fuqYB_4hsM&>L1GBTXgOtW7p_AdFCUezbkD5IP0_jje0vjfC{QyI&9e_Bz$`K!hQwFaJ`GAIxmP#1PCO7I_%haY$AdZ%CHN4JrnuOx#xoq}j{k+%i9amgQAP!u`IY%`Y;lsADg=ShMfO}eux;0al`=aN4%+Q0Ee!rQ&-p@O%O0vY8=0~PS(s5W?LT$24qrUd3Vt<an4@G(5+E^oz|EvGA-skW)FK4s<8RcnChJzC6g~H#bXA8eMKIWzis|ioG5q6;(5MnQ8g=L{|a-VyAjSrVy94%s=>?1^CAgBu6Uj&ywh2pHXd#nY?TKzzW#8FgldoS|-I>exO;ADlv>f?uALW6is2V25CR~;ym!x3?gkgubmEiHIAuwxf}9SI^vk2!JpSpkkkX0fUc3(zr<gcO#~AuNh|%iyT-y<O}gE+<ypZFyNwnnhxtpT+{ACYhY4Ea(o}ys5UyfKBt<k)bf@xhhvsZNz8r)&nSK*M1GBkWFRcw`+<yWpag*JTn-nguG>w=_1fR_6Q>IA&`7E8FkxvgDhf2n==#9k{=4oX;o8mquinV)9>az%A&8EgmMJG+;uIE@~<fP)nU%v0W6t1ljF$EILV^C>h{mxb~eL~l0*ppF;vOf)mwOE$3%h{RMmaxw6cequtQy14quF=^f!j7qH+O?S~m)1gUxtHGQ`<1mpZmV7C@i7>B#v3Fc6oawy~+Puz$*jW^Bl5%Y5hLHxw}Ua)9jDxO3)PKb>;<*2>tJOLt{Mx;%B+M@Vy6fPHCmuCr-kEkKxNa4Qo4{B3D_<dH(s%Z4_d#6FF?m<FF7O8Ekt^<l*>sVmKF)*^->{(G_Kkl9^~k$H->wm!~Wqt<|0_)-dG@re8Yf8wn*rgPdsX6$dM{g9QzbA@s5Xr7d`*##8G#zRVQzaywh#^HEk?5-svf5Z|=-67DWHue3TKzn%<<%(qs2&qWQ^c)xxFLaft7&DSiUxJNk06pV@Iz#U5oi0SY*akWTdoV=f6OA)HBjN}nFJ6`L!t8MOnstd9XH`5<yxUnC2@ZC?tJe>5L#`P^EfN`%G&^WtKjCnO1VVT455q<j^8QBA><w>H++{))CfK^!)0)yU{G{TPrNPRX(X0KF*X>X#yGkZ>a}E|N-DQ)Iu$g8{ivpH$5ZYw{0~WOIJFn`XULB_s0)ayUq2Rgss?*_N>q_!R=0i2rWRvMdJ#3&5tNJH8Tdka^?Fiv8l;v*NB2emw|M`JgfaZiuIcEG?HQJgzP=BPFypOzw)5+gspbe!((8~mR7T&yE={#)@ju@p6A?^%W;!z?0wO?Zf6UuSag%&`3bw_OEYQq&(AU_aho~PInC78dQ$^SEC=ps{{X>+1Or-`xB1T{&BkcxIJh5KW$6C0LL`BaVRUm_61HOQbU_7Zl;naOuBO(OeyxW+Z~bwrPlH$e#F@ng#U%y<l>NPLz)h*;cGiJ6-8(hLzP%VUi~Y@{{b1l^{5DcqZi+-gn0&?=OVdhHz;(xblYpO)*H(^-iR3_>`73aJHJaAs*j&xs4a;|btX<mq31qw42qaaOEK_N-tYBaS)=iNzyg5+x8Az)yAL^^HR?RBWf?b05bJOx`;A|7F9=&{3mu=^46oi$t8k6=fH6K<I<;Z;VzlNSva0obkX+P7-{9pTJGAw_d5j&hh~10EI_lj(QR{Fx$i@%%&ZpLF>TyD3Cw?UL*Xdo0z0aKh~ML7o>|E6VaV~D=25FBUIRs`frbL9?m08v5B#7PUrBqkF!32xT1OMNaNm?_Mll;&skb&!!I*Imv5}T-zjA)S#UP5G06qb%ByyvESGbC$M!J3L{PGfMtb_P?=KlpEEl#vUl(1>5ZBk=5P*4AvHP1_6Zp&rE$DafV2=4ik~?tZl9uO-aj-<RGK)Cdg#h;MD7tI6$)wMB8|p!;z06DyY$r_l?uJ-+^n6K*xu}2%2URanLM|T777N4~wIQdg!1uim#>!ns6My;P!(!sO3rs%o9Ki`>OF}GZdL;K`=qFTQ(6yY`bw$=#FPt*)X*eS$!})L3weLEg+Hsr+=5GXI{;9ac&xcMdl+x4=M&k_OUY~y_MCIcBCqx~r1VzehJ`s7Xf-%9f_kGqjF*UK_>pb?fYaJTeJ*x`}n#V@zyct+S!KMyZNSrM5iL(gbw80=D@)YfN<Zf!#EX6d%@+C5vHGmn|f<6W1z_&g23D6N||4;9mB@GKrwamP18pI3JqB`^BA`QLrnHgi-98s(|=0yB31H?RA7=mncw#(ml5Z@UIf17iI7z=KYV#&>8faacAz8?FTLANFk=z7tZRHJjqk&wWOC)J%ZC{{;c<{f$2ak~83s2(q(jI7`pMmCm&nr8i(weDr5OoU8zigOT@6Ie}&!{^nISyR;J(B~93*0zKH3;0p8=z)2)ZJiwj$iJa+enyPMMB?PG80E$t;U<V*;-_Y&wl>$lItec+mBa%@5jD}UCfyO4*PR<VD1gaXV=-8KbI<{l%f}K#>hApT#;gXV3%yDw<=U=fyeHT11G}${eP^z2lvJYT`R<tF@$bqPyTHl&)WHr!CpEY;uQ-ChfAd?40g7k^Lg6n@Bx~*})?>9URLPGk2}xc}S2nT54#NL(F@_9z$<%1j1GZL-1wx^g@yBOChM&osh(f=ukZ49zGCTNfR5>}p-0rO9$NdMr3R1f|%5W=6WZ_US{ilT}V5F++^!rtB5lh5Ov2YvCR<u{eKu9(x<Hlx)0K%@crYVqjY>Rx*WaDeLlS{r9XooOj{d1e>P`v?D5(H|F2BtXwC3K}q`&H`kmk|4Eg5m3|(&Y$==$xQNkgbD5=BgVb+CXzNt2uFNy(eVxYeQV^5B2s+ZO@eG-OEDIcvcKp3aCTxA<d`b(dU{4kagx_nUlA?g=1v8<pzK#*Xstw@w5$4j!D9p^>#WZqcS(N`ALvA(g`UytC1+ri4{(1koYu!Gb(j81PR!~SSnbSczkeiL{&ImFEE&;w;l#Ff`W-St4AIZ)Ea&>=HT8w7D_6#B!X&((|Ya^aOQKVIDwXv2P<<F<!ioRblhzww)8Tz$D9Ehhtn_;ko+6aneo6=gBXujx1sk~dz6m(yZR<NOR1KoKbc<zTM9CY6vGiWlTEP#W>Ww)@W92p1=jA6i>!&^#V)a~Ib-%?t4dPN1k%v5fQxU@%eort#og$mJ0FCn%aZ%puJZWx_UIg+SJ(Ok<X)Ho9+*zSPIz>h4vDC6SvjSx<etx&U72@CzWf`tGJ&Z(tb?r|fuAXYBZyMfSvJp;?gy_V<iNn8TvjB{gIU=nsa^0w;X>iNB;rtMB?uZUWWH*}lZ&-JScy5oM>Lm#56f0F|ADVBK07`Kf?4eCLVaYd2%0|;9Eg-1Mc@28p7fz&%yypUKf;_&;OA70P4V9eKKq9LXu-Ib(1EooG8uA(T)*Ww5;K$xNO;XkKxdKOXyM<j+ZD$48wOocMjKZcm_Wd9?#}FI2{it<ef=qWeCFSk^1SuW8Bm$`qAB`6_B3dp_^6{6en=Hcd#gjn5E-1WMopru8yyo(<X%QeRx%}t$XX9~(}<G)@cBmC;B7kyRw1c!RUuz)G<~R})h+BvZQqteW0sGW6mc0KRiG^=sjxJC`OfPm^Evv-E*gLUx7h}N(>lvSdpOcX!M%0z#luUMYPC*F#0l(!4E}H$Z#_H`>Rc36T1^i#xZ3lPd$+MR8ejC6Kqg%za}CZp6y6uYK%VlME{8CtsI`_2D{~+rm}OfBMGV)0@YW&Y2JFE_Jr|wN$u9mcg^^oH^&wFVWRAo0pQI)am-n|n+=U<fcn~4HpAv<V6_Sv%+UTHyA^$k0chX$W7XGP*0w|R}_lcL_y00|OSkH7Exg-cD<9@#PnZGPXo9=z~=<AbyKLfe<?aID$3tHLA_(G}Hr0Grpx1GN*q<hm5E*B~7_{`CgLL*^|$526POv!pO4tt$WmNH6TpP%BuG(mK)N*HQ!@9OUPyp?hSTbo*)ZHmE3H?fnd&2zooK0U)hF97@Y7+5x%3Y^;}(iW9RQo{9Q3RSX4b=ei@*4fDO_+KTd;Ij!3_C$e@m97FBNp(1bX2$&~`s%nN33sq3YY(q~+*7-KHpx$cu|W^3pC4%06dtxJ&@FKs3w|ZVt$=F~UGgIQ<B%b<<hM=duh~#=j@!6^(^{L^bz?(-1CH|rfgkDuY34eOxDjjp4yl#DkQ_l`+HU)%k$Mf(C#4rBMAp}T_9V|RbOZZNK%r2g&XLqCR2MI!GpxBxV0J@o#ti98FQKgdmG03zNdj!jH##$acvxYn4eS;*NSH*(*id{B%b5*j^!6OQ6A4PxC_rEm6j;ZZWM)*rTFaLD%pVN{5R}7=4}!o-)gp%9NEsBO;iq2SDjN7NGswzTc5G}ut08*NFSX8ouj)+-?oG6GA!lU*T@e~kh)9UCdirzGT%&L(U0F$0Xf|(85`Xhl75#wXHRw2q5>2Bg)fTYmX^P+clITge0tIl0xMGvAm_~cTc+OX9FSg-#%RfB5tI*>f>VyrgHhZflAxS9me%|E7S7aY`A}xdr%CSUg<Lr7&uoszeY0_U|Ca(9&Rzr+~unQ4DaQ@mU>`N-xv!hEI85WjJd2@{i#Di?dI*^&zVP>GRT08;++smQEp{7(edD{h89b!UpI(RbXC5bh;&MH`itDlmu^;@wnz2pMh&;XYjeK=vqVGsrk>j0Zxm=FU2_y83FmA|O;;$Cc;%z5@5p-K43MpQa2RZ{vGe?5HIoZmPybKtZTjQO$S1;Q}c1(q7*b>?+zu@V309O-XBa_zKO;`)z)L4Usd`xMRy@%C7@W_x@5^|MuOWx@)_t-ka*p%`*L{f$yPFZ5+sck=!?lhOEf0|=vqcV(YzRwzHGy{LbICm6LN>0?T_@5j;BS#zG$>$F;*^RfN-7qg!N=?0&+5L0Ndk4C!~0|U>tm9JbxO?L=xxZ(NM1BwC^->>n?IU>XIiZAiM(^=)VS*gK>QdTTaBaIV2_E_&cMJM}N#fobAi*2`JOp3J?Z?e?WDdOj<vKzK9am5g@EPMlh<rXdNZIfH2j&E(aMLgwG^yidWO8ZuZ@FS5wfb~v1r<~A!znmV7IcvS3kuoi^=cUy(VbQm>`jm0Xm!tk*bhG$pb%~+NNyT+`amxF3yDlg2FTb^Vfnh0MH_NSktNe<cTFYv=E-6NZf+v0ZcTx?SBE?kVYDCjHr)_&-u@h75H@x<zl`?MB@>}(bYb91}{<(o^n{DdqaW-u|F;AzZU*YM$8?A5ceK@gGTH)%G%9m08$%+!sO+IB-dr>VpvD(^~_`aM^kxpXLcW&0!Iv-1ahZad~q`1PlP4`M=b+@baPi!rGS~Xm0ZyakUILaCG`dproMvO3o#|SHhfF3Y=WTe=yjgWE)L<Y**^v>HG#@GT@?3fla3#z*H`sNKUXfF~ZNQ~qVp=_%lfuj$kXOJc_Y7#oDSA47|E8umJpREWh)-1LPieyBiswperg^@@Rs60}sRgf65^s3O17|}>Z;MLvONG1`gMw%p3@k$F4af3G#ZDKCLx|)i8dp4C<9_f)0S!srGOvr;zU1A!>NANZ5;~0!rdA`BZDt6&XPUu%JW>RxFoDvKc7)Vwk3XC03C?WK$KM5zrCS_6yv^)sgF&ND3(c6#j{ar>?b&49%zHCx&6{M=tJmZuWBAkblIaDoa^tG<peY-sguPvv&($;uu#kKy#@hj{aAp26}36ZE&$3&uXC^y?5>z{D#caP3#Y1|~$HkUuC%ehg&uhl!9wK}d&E%i-OOewVQn%IBCTgFj*@_MzkW}H(FQmb7wi$4Nmim9~}Ufgijidl($S;Ri=@BDC$V4J9jZAKsWC^{&xC*@BE#Yg&Z-v<mKlmG!IEHLe)wpOaCpmG&dCtRqGzuH?nzV#8RMgZ-fQBo~ZyuGE=uFx;Ipcz00FH|l#RZFX-vTOV*vG;<mPGsnS?K~kWw=G6WWwcxWR;Sb|>{rG+Bb`^|8KDY53lwldo@`GoTCMhmFIRm&t&);}fD+!Ttv{s|X$Bj&KE>Xw6O6R}eR-cU(eO~cb(=qQFoL}nifOFWH4Kec2h%_RAQlmcgCdboBBq(95AftiEHTSE@xVc5iO)A6yT^*K{HnzYmi*B){j;Q2;zLo@s567CX0fE503hQPqRPJ*RRuc*w83Ka=u`9Gm4HRzkko|@5@)K%&jk{9l}5YSVd-ki(8~d}=3Nk20nV_%jtA&Jc>w6t7_uV=n1nJ$nMWmI1tnF#ALToi5523Sj2_7Aej%KaF2m>er)CMIx+5_kr$H~&_m(3-H{G7kd=;#WAfu?ge}V{lkOv80K}cwH#6{H%%dn0y2`55ctsMRbMRt?+Ed8v#N^On#7$CK;+TM5LPChNL1FJbM7YppPZ>(|G?GH+M;Z%!nvaqeX`&JcGmaz&Vrp!2`$8fFHaqvcVGi<zIKF=WOiYM`6Gu>Kt&|hv#kCQ;XSPEAiLXaKjP(Fs>WQr;z-h$MVBkIyD2)Kl>3M<#aI-xklQ6WVQ=SBti+DRxHuo3J9y|*hYc!;9XAnC?_rdkm~2Oh&nhf_EdQH_&Nnzep=Q*!@@;jK1z6P1`p3B{JcSXho^6t$GzyssbuwSNhN20-{m`aOCP?9SXetG7Qe^sndA#*!Y?fu~S}B{pcMBnn;riSxgq(~`4Jk+}swq2#?NPvNOp!v_^K(GSvyxY!>RK@{aIH&bYkf!oLxh#bG(Ytv5ICN(kH^`=^GkXcn`{FF7D*$zW-ojYDKBZPkf(mVH`<@r|ocHM6+V@T7xoV#fQVh#}vwi#!<sYf~#&F;ZP)}-DG&BglxyquB3uC$IHM0)9bvrevJH>+l47y9^wcU!iFTirTvj+{9WC5E<PU+BXKM7R-TJWd{QdTXY_9`rx<6DB@tT{TyLxL9;hd+m%0jv$6Ckz*`1@BkoJDD0>3v`3U!P@w|={F7Ed5QrRo2soSL!1XiYybjK9RFtFCpvrYX1iCEXp}ps1RBq8JC#Mpn3MZlTuo?bub*i5htC72CT%-&W{4!F8H1l$h^z*R~P?TPj)5fXM*pME@ne5^DvMi@V^>Kqd3eaLBIT4{Cq7YQ27pj%9T3xF$hUwIPzH9+8z;-)SjUt3^3kMcTY-|Z}<Jw(X4@}?pQr#tH*y{)hHi?7M508{v0*r`f^kYP@MDquTqES?r7>?VYd!{DZ_khT9H)6K^Rwp)r_kd>DY}drjJ9k1r8)^S@AqUo=l>v*-&}=U)G>{*0{NgsY9c-4jCvF(-r&SUUgCR)pCRi(ze-O6_$-Uv}X-Z826%;D@I#Vb#=6f7#v+R_(a>#&*T5z@58o<UoQY$tV3a5-@jP}XHfmdt!TMP$?9T5U_r%JVF&>&*0PrGocT1*fSAIJ!Qr4qn?w1OE_Ui&dR&Un+K=FE{UNX($@!vQP~_X)2qj8}@5iVg1HNbK3XFmwjgjNu~9hRm5r^2`lZ0zxOkoJRS_)npE~_zh^GF@hpbAu&W2%z}D3%D^Q>35SNKl0ng@LNP=NjHpSe&HKM1LJV8PD=GD%zk;<8JfNPC${(=m9~dGdxXSSOwq(`S1>+g??R1pGk?A>=7D;qU)PHpJt3$#l{TUseDSX*w8B5i6_T~^8W6tNU!%HH&dO(p*g>bkB^2Rg|NF~0pCvgKkhfq3_2I5TbCJP*Zc9wT2#-1wF+Ice0Ym6-p*UXsbj>^^KOI747IG)Cpe(@Z1y2|{wI7%+11VNE6bO`zh)?r3GBp&qmQ}}jDWQS)-06Y?Pr0GO?p;uWb><a;jlk$&>u}XC@DQixyWap~hZe`xoUZkA+1T{X)hHr`Lk~~)2IuD_Jn^1OYTx`%9%V7R1PD4I`no&_+Bif<OO|}cz&v`}TymM;w-B<e;J*nWr-{IlfMR|qy66C3o*%W~+6;$tI)76J;{xdRig@bImC1!b6y^ZEr^-x9f{$;&HXq7-4NgA%jXeuznfTy-o*FZN3NOahR#i(fPoVn;SQ<oL$sbt<WKn+fxWYOdwo5LQOLej;#pG$5QpDx&6-Wz(-s~{23%-ZduoT1S=Gi)jVR4Cn2gt;BHl}o~=^=e6wrM_u9t<6zgc;$uY4O7|syrOisq`n1BrXB`D1AII{MlNXIgT}myMelMENpBm=&K{a`@`9hZ#cab>0$ryIIa>4YmNbh42xBGVD@9L{fHahY+^(a2Q*6*g<K;%K((x9urx&gKp=wMK2$aF=;gG+gFBlAR=8HpWr}->f_=}`IU%Dyxi~fG*fTgnwa{A=E{fh}fSCB`kL+7*|RZ?zdm1DXCh5Mx%Y+BHipLB|vznMzF&?|Wfikn1Iqmo-82DPxM!eM_o*+kR=rri-sE{lznX+*eB_N_oQKjEahXc27G$R<&F$(^>0OVsZw+=CYy=mX4r2m^i_&^5c%Lr4F~LSli-$yl4*;Sl7FvbR;K=EG6p=#sBx;tx!c%7cUsW!6j(&PXC4t>w+S%RP5ubHh)5L7@6YOiHP>d$&s+P^8S-s2QcVI{iAHvokwx={OgFu_kB;K;@i514W_gzU`HO2U-5BoBfN_X@yhUqN|Lig)MGP{b22DNeuR+{6?FuYsv%k0!-L;!R*1D+S(!tFAd(ZS|`YXoRrV*_u$k2{~>>8ka?t&T|qmGCBFkQ4O2}Qibu&pMsbMN_+q&<)u~h-{<jertO{KSD4E!toES#`A&^Nn(Dr(3s6n`Ls!F@CU_gH_)%mNk;L@rnPR4dh-5GYa-G>XOIRa$00tQWobJc;PyL2wS@thPf8%DeP6E<@%w|U|avRL~f=w1Cp2l|_v78K%C!c13T!vm~`j5_6zx5E8fhl}1iG9%Kbj5uhBlqL~;Q`ve8A0v@ZcZ+lHBeK|~uc?R~mn}vH9u+EB#fj+W<woCci%?Vz@=du19Rb7Ub$C3;)BaxPy|6Uk0@;yl!7iGHw>R&sD>yr9@irZwm?T>y*I<dm_mGS6a}ujkBq}#pr7ps%OJ*6zcRJ?5f32kfkDdS)q%f+@t;;wVgjs>SLOOmEb8z(?V$Zk44hHJe9^u(8RvoyuEieJ)TrxceQ>Z3gITy63E^OW>n8T<}u*-k20=R>Oo;g89qT2xryI?q@iO^}^&yVcg$GGhdsRevr)+^8Km}6b#U$!+KGci~nOCohsN5E!d#?*s1ao>lU+9kD!Zk4@T*QClbkC+FR)WTJe%R`fU5)fIzI2(L=(!m1_J>mQLl#0ej2WgEkD&)p@4MA^@5rycqGWUMmT0-d~xip)gm8(`bQP>;W@S3rV4TpTRJY^)8<C7yz>+H`4eaY%<GU`EO5JlF#*eMLh{|BAs`a{CAR~_vhhW?&!12=hao~+mF1XeF+1eecsY$Yn%j28xD232_?ul&>27z|A%zY1p0jIDsQwN~7Wk>LbJ@znxzRO69N`O`gWivB4MHx91!yi0~|_pp($1y(_E+gs+D|8Xs@I`(kVYp9R48t&8k+Tcm(%sm!hy^D;IFHT0wM^P{OkO|Iq<q6BY(_{%!rjq9)MO&F?q3~v5_Ik;%3LAj4n-P{Jk|&mx$+*`#GnFFN`ictYzQ;1wvx~Di?p@ni@zS~(AFK|QnM%)4v7bh~Q0IIzNX(M;3rIhB_tNc0VkkMIm*$WrKau&OjX%uZspWNIK3}<lhvaQ604Wb{@`Hy%&NKgtty>t~$fkxSP2mz0D;*UUj75Td$@5tzj@hC?*Po5ZDrnF$N7q}0bc}JtFd$YjEu$b;n&X8&F)EU&a*@VF{tsc;Hs8L;=yl$}fr_;W;ITCZE;kt8Wi|v55ULxIG^aas=lyE$$6%tbqsupGB1DDqJ__m|cxN{vGY^*Kt8tTn367PFmHspm4)3Egcqv6SvXuR9X{nddkAmri@9A&$wfJr1Yc)(xG-kh$cVW13)BX`nf+jDI9*Vrr96@}il(H?9eszPFXa^gSm2ptD>P#8pFqZ~b0o`g2yMUz%SpY~=jo|hZsY<4WiY<MeHYEtPOMf8Cq^i0eQ6pPT9%h<}6nzF@dw^z3eRL`uhmH}gXs2al`4m7^Aa_t{l~lSv@g{WXXqJMS*`}~c@zBk6_=Q33L=3*36@*SQyCLo^6TpG!asH=f+vsfUn_i%FBFC+r0URWZ7ENjPpML)%Qc4nXhgBaZ?~EBDe+$GE#E=Tb4~l@d&>vkT5+538cTr8jaw;FFPIvtjLBakuZ-e?MOkV7XMm&hDns)xZu=m780vO`$KDi$U(DS5#3_<cEu^;kIrw#TV&!Q%$q{Fm(#9#x76)UxLqTg;gbH1W$cZ=g&4JC1?MG~uHuZ<O{a%CS|fzbPuh@I^=B=kS2)vt&vF$-G#dLrW4C;>Mt6An{{Fh`=Kb!9emN@8Zv%!KaLKQXapzld9!_6cs&u7Mihvot6!$IwwzLf08m_f~UQw_AB9L9~TVg&^h16rU({!4D1rq2AeQfnbDQYmUqV?a9pUN)6(!9>G}$y^Ws_zHLc(0BX0@;Ov>@#dhOrj^uTRXvgNlnN7DS9+hi9d5Of`Ftxg{`bTM^kRgw`vVD-4&Y`h)h{J~r9UG9UTh&Ox2uuv~l%<Dr&4g#zQ*S;)1=r!8wS#huIi!KVZ)k$`hQ7j)ZZwipM24U&7TPUpEa=b<4~$$lI7bZpWb&fTCCj1!V=RW&-76t*XvTd0c;^%q18}|>_)#kx$BJP<mRc_(>Nw}pX+-B35GB+5<Ak%Yr_JkK`~LiZ>17nE3sM_7PKx;UBx8R2KNZ~9Wa{^*3ezeB%de^`QF3J&#I&BdUEo3a7*Geq;{Q0Pl7q`HY`D^RPuBix>iQ<!Khcj|EBUvxM?%>2A61VCt1iz9{?h#srCUd<8XYlz<ihet4P0DiMfw9ig+ay-gebKuUcUZF7-vak<G~|JEozNF{}1wpW<)qbsK1^=SzH{v&jCn1wp(g+1ZM}3x*FN{iXOsfu*9TJ-Z>B#SeXTtq%xe@h2x-Y_bgVidv`wYjfHRPS(3~qc`_ZB+AMkjWn#%Zi^ii5VBPvMgAzpnBN_L85#uNA|7AuCoRzy3Ce4d%LWQCZa2K;SJrqCe^Pjeu76OJ+bugVIPUOWH9S4KW@rfoy{0>p>5cEkPrcSia93w(^<k!gnZ_uu=LM0NZchO<KGbLQBzoF-3=-B0)FJ4QLa)=#a+nm>i4O4I_nxPq~2kT`qgbuZ_nCJE378B}<iJ%tm2Tt4cocPXWp_xPZ`GH#KwMQW$J0^k)eMB;$676e{kS7}P=<}w^hZ-6#K}GR4)kro9!=hex2WEaUD=m~{IAp_uH0A!E&Z?$NB1gW9HXTIuM-I3~5$bX+Mnl`ZsfhH9_Lvz&rq(*<7oR*vQ{rGav4YpsQSXWvmT-Nwam$QxgK5TfE#x1r(z(hbwsOfC7xv>TO8FS%LaCzc3h66DQf7=zTS3(Iqde^ranVvZ^VL)A9V=2|atL(rN7NS06az(xl0Q-vy^U|-3j6W`!o_W_1pp!dV<wbBe7SPA{Y(JW>o5~vK4(+f4*{}dVAj}8V=sm*wI@$9;=!h6e+q}Qs<FgNYP{!T%%4mU8fM`Iu=W<5nQ{wzYXuG1Dh54CIoxD-7LEI0IkKVx;5fl%%vpO_K^@w)ukxYXQH;Y4*mxuj4TkhdydnMUe_(-nt2^BRv;4UY4sfdiBNl-|<LIJW1MUBInsTh_FHW{uMTD`iA_w-I2k=d+|3GgY*0IQXChk|)o}7Iu&86NDGg&e-mW9$nWCgw23<tc5zpgwP@SZW(wP@m2(U;%O0HYs*4m5Wz^97fhVN7*|2-e3d+%duV0N)FhY6YLOrGDw%mmbkNwr5JQFhX%%iqlfJJrT%4uOq4||8|tw_TI<n3x2-B&1+x@Lra~0p@s1IW1AqUiY8T@bkw?jL$=5T0AjNyYlf|Cs%05CLn^R+*L3udTQmYB6z3{)ay(r^6o7x-noNK`aRdUQu`2SpQse;0vcO*(JX^MMN!lo^!^;NzXkVRHxM&K?0xc||t2|ndlH&x-qdmrZ0yKl0pL5FmYX%rD!psXht!C?_on8~%gsW2&r3}A`Zv}4lmzGWaC{x8;faf-m=_$-YiWwF=a`{$aG@jx~l?d7PLKv7t4&=fP_KDlX%M^z%u;;o>*&A3+E*T9P{R{QgZ;TXfxJ_~nWREYWU?p=9?=;Q^d4*B84A7kgaLkw&L$MrAW@n(;lEPWFgqd3^xpHu&3wg%DoMOT;1gA28xsegKW#yZ$6x1LUdA;7155Bg7|L@UP?ph0{x1<r83Kx<n?-Rx+uk?-KQrbR}K`Ogtq)-jndmfo^j@0RqPRPfxVK3d|-Kfm$#pTPARP4H4rTQCc(WYHkAif#ulUUCYc4zfKAQ7yCK@Qm`&5GNHz}BihNfA20fFgYbp|&=0J*bN5nW18q!Gd?aUZM?L?rNj9;D6Y}6ZUYQK=vJRd+`?H@@^Ia!Y1rQ>SKk~57u*^t66xMQp3nJN2&phUqyqK1Rh~iRQw9z5x>V+XFan@Ik;@%$BEsRqUDCnS^OQ>9tblvSMp<d_K&nuhAD&RNbb>H0xe};prbi--)mq2zX?&?2^L%)i;kdgyaUd=IF+mK$MNVa@Q!Z!-a-!U5^3-)CX)s>!No=3bv>}B$<nfl`sO?CCj;2BQr}YG+J#_%T=8`aERTB5?CkIA3cVJN>PPzk5tNZ@<D_0;Uj!I#i-nPGLx39Y**VMrM8KpM8fxoJ{wiC=7R0!LBgM+F7uM#N(kxV*x)??O$zuIu$i|U1-uL2DyX%WiKx^Sr^N|MY5Y9q6<qx1+u1t9rePDC{2a2VbFLe?XT3vQJtqRT2g#+Qrcg_80gM%Q)KL=vg9(C}#6;h<D$tg=*WkMDC%-i`$D&`Q)b)1xZeT?4L6$8aiQK<m@yX2g+g3D>oSpJq_6q9*0@`1#%@*kQd5Y+Jf8s=s>T|mW}V&{6)Sjk4t1xYCDZiobQ)Mba=+jD`bARo)`BIZP;(W_gp>#n=GL{Zt78^oU9002vKsWn(s2QN2M`;v?Q)mVo;Q>+3UqG~NP?#e~tgc?iBVirpI;zXZbQquFr-#XBMLOU2g<iMfh6-x0$qFz&{Ee}iiXp(*gqfCjh2aPyy==hJZ%U6D+Y-8CCAn(o)^U3v(D2JRI>*xJ^!cjz1Em{&~qp(nz&Q7tw*LD=epod@sXai3s%5)Rtllh+#oCVSKGI|jY!Moxeub|oy`B!e0FHZMbZ9r<|^F!0!mh%QpQYHyDC)}3IrnBnXw%!d`Iyp<5H?{&d>IKI*lckWYX5|VClir+T1qwxQwihZ{_~X7IVj%8|wVx|#P<+}3-F@bdgV+y4b7`^GE7wNo&SC|4zDW?2=uW^4>rfIOnD43|$t_aY5|n6p>H{9Sf2pW?{z6QI%#1iCSMlBt!NBEbT1)&35$_>?+pv)LFV6@j;*zZcS%)@t*S^UrDvc)&lL#mi3KmSW<MK2V|L7jnAKyvlM!3}Vu+|V1(7|1q8?;3P@nAYcPw*3X`UOQ?4Rz5LTTGgKRgfKtQS)2OL&qE^{iqZBfHAJ?GzpCk^v!$WyRCcsW00JE4@)tl_6ljMwkEq8`QLhrI^`|;%OiIdq~M$ua~avAi>Lmpjcxz8oET`p)soIqP{l^OyNu;K6-c-r;J+_AS)P2`xp-jIf`#a;wSe^SsXrN4cOdftO!mKu=Ksm-Lu{mQzDlH;H>^cVYrjA~P-u2J>>Mx13c8{Y$}78D8%67jz^>+<(qyZ1P2JFVz<dLP>Xj)VcTUR{DjWZE^KgNE&vIow+KvonU|w@M<N@piDGbGA<An{p$^_6`eb?5-Y861o!*ej)a#gV<%T3Z7YQav1z8p@aIRNapopXR-4<5@*z~|1z5ji}k@ws3#UB?jw1<;}6rY<^`k(8kKlAyIMtS=zfu@C2R`j~&I3BCmsie%<bL)N&lhzpz4a<&p)5)sTaPCpcpSdVZUw<v19dr~*DOO*QiBkQL@&3E~oGz|;T-G-d;$w2BwbU*6m0)^MHgM(cxZ?U#{xw0!_;qx$5BvvI!3D72dLNUR~EPzetRsYyzFS=EuZR&H5o_)jk#KC*q6MNpovmGwA2`*p*+T`e2B){sDxkN%_olYmK;~ol{+1PqZ>?*Dprc!+o;e1XVq!O{LpH}|t!Nd6agx+$_VgWMXFWik1Ns&7usVveZix~f&)lJQ-u%Bg#<e?;p&WeQCvLw8}EKUkPN*0R&a=tM<@9;c<aJ)h}!I8XqisE8yu%ZLj5@TIRKJ=o-FpjX9_sASX#tWb_k$nDIb_ZpL@p9m|`EDxC-)5K&SCl`hhCN)jk&89=p7~s|?<?2*BnORK0c;|n05A{X0g(ZuhX6J+m?|KX+5ijytoQHRru5-9|D4_Le|BwDMN#D$UeeB#l1`QWy7$BaK*vBqlmL|ghXCuYVgfmaKYKNyN1|cxZ#Sob=v3VDn{mR~$Mh`cNH7y)7<XzPk^nP8keR@+G^$^G!n`RZrDiB3K=90i8Vvj6bg}H4C^l+t#2B>P^KjSXG&Cggfw{1re1Q~YO>E!QVTst)kr7!ek!QVYvL3u1yjn=p4(FJO$b>TS08Rg}${u@Plpv-=nPoe@LK4gphCv1rRnhSzXsQnfL=vgX!V6?0XWYf3G9K-<M@dc^v6V)#w$}<3DF-J}!(bBYSc>|XW(Q1oafbpfMpVtyX#)$DhoVVvI!tN-u%K8b0Llqt&SDdAT|>r?DYmctg&w7a5H)epVOKbJcO`V@htJRX#BAuTbhS<tUY<$FB=iK^urrqs`9vZTlDBaYJ?1d2-Q*ZQS=Q#3^JM`i(tb)`OQ!R!D>OOyfdkRJdQe+9s}Dkhr_z8l1s{ci%0r1pRC|oDr<B}Wo1YiT8J}xY`ZO-}I-ld#D(O=xzfMUV&UT*AeWQ#LzAV^=R0f+T7;ie{w{e9dzvpib7TNhMjvkfN`?#+^4Xrm42OkiqO@-z#N*<f$qY%$LtAEpn^l7`S%uN5A#&zbMQKTd##yWC?O{1QIDx&#8TiGg3$K$Z6Je@k1=S#Zs_o@5-cBL<)v%BQFU#l~3|JSME_@-&IS2?BhrO>79Ug=ZQ-T;E3vqv0kJe!FQ1%p?XUfY?y<D8VvSnGUtSwHr-bdT{PMlx?t8ip*aBMXyA$+8&}aR`v0L?n=g$iXy?@?d`Q0VR(R41CeuJA_Z6?oPJkthk@zyG^?r+fZJxzvvm)%)d~5-r31_1uS@480-aEJeB0akP!sdv(QlAaraRMI{7{uK(h`pGUk1c%P`VVX1?VrzWT>0`vG50_a1N|V4B=`@-nsC`z};Oq>us)6c1ZHol8K$PVuicJY^BP<P(vGDsi@YcrkTc-_P4FXnP7Z8X^D$AT`Ia*ku|Y^A0lj4nsFQprvvbuE_W~m!&LM=X(+lL!{9g3Y`2A3hF_+o-N;%Q4SpVN;b&hzC2f$$6H~Fwtud*Ua@2y<2%>9!P%7C6^vDHsjpz1=2gi_q-!wKOj=+7T936N$A@*N?<aG5to^ZSLk#U%jAvE^F~#Veq03E;r#a?1{WUA{@5^1G)A1I3-7-ukg7FCSdm3$%S>s-#ZNR~jS#D3b8RD;5d=nM;F-XXRBPyT|r#59qdX&%pC36Shv4#QP<_&z$K7{V%3LvmIomq54-)o7Qa)xCuJlvy}q~lE@&cBHw#o{1EvO+gT73UMw0ypdnp0?*<nowNW62j!#9$i4@EL+E0t~Ov7(4uU1f<)o#xA0Gyj5{|_Y}BVk9!W(lHI+e*2CI9|Ei9Vy3&;W|XRL9r=WNmm&p*X+b5afXEr2$H>UgmHo?)5a4a6nclzXRgyB|}bXB!fFXwqCI@!)3T*D|q&3Ngc?+Ta9PWu|Z&rUSc;MUB<=L@*Kus>cw^?=T>RqSUej;Z+!9=XqKQ8&l<%$fN)>JgqPV1(~U~6i#5a#rWvois>f9*7=4ncDj+dwh1LM29P~A7~V9*0%y%n#-x51p}?y(Hzr9IonmP{56l;o?VWCg8U%Npq*vABM^&GoTS>wKf@-t~$}_Wb`D-z!<n>X@p)7hQ0R;1OC4<!W*oim|JO38V)7rQY_#VtmwA$}IGylS+w&{(9K1LHzc0kQBKl>=B(kGebj$`CSG#m1wRd0G*q>;a;e3>o~Se*D$eDWnHW=%v;F!@T_<dBgkNn>J?!p6siKah~Gm}@pw@<D*6inMaAxN&w>V7Y`2baW%%wP?}oCX5A!1l=jm#j~=l$C8KoT2fg0%8g@QEcH@>-uQ=i6oT%-My(6SV!9^RtCL|gM=l=cTEdaq+s`g*&pM`4?WgN!PKL>{j5|`&sEz}Iugu!$_TBd1Zp_S=(;{Z%08ILDbS^p)rHtY!+i`ibDpkj+(lv8-etHi$ciPe5Xg{H7Ea_HopU7gJ4>j2IpgS5CO~M;(k_Ft9%1s8SwWw*l2E~DR!_rnyko%n%G`9YBuOwO*8$23cHV4>|{<Yb%Jm)iBR}I*lXi+aIX3G!;EojAxsw2#3g;@cNTe}FVLVYx@*%aPWae#dLv^#>>=rkuLYNvXqsD|#252<#-1uk>zXK8(@O{Vy|d46&zgax#QI6E~7(gzD-nexrXe4I4p?`cV)VFJiQ`c}yN#)4#$<b-tt=2~3vrrbk;JJ6v3Hcc;fb^BFtA=2(Bft?`~(Y_A}7FXswJbCpjm`@cukRBlcZw6Tq2qPUMSOM=XE`ddEMQWRzQDR!G;7lVzi*$!Toym|{fKORgR^`zKFeAOU0QOntLQXWU*)#yL_71=TPn{@)dGlv|@KMoVqznKwVu1@XYkf^98^yT*ABDvmK#k|uRUL0``>2;HzYaRdd?;z)70H@CVV`fJz7_G8!3>mR7=o_7huuGii=V4<NQe*7!P3^~)wpnqj`>MC#uE_1A6{PyJ~CkHd^ssiDT>eS-P%t7%xhUc%q+EhHDi9zmD6>Rhcd_zgsJv9#|<9ZKE2<f_Wj=k9C6xFd(SKKQu+ci>F6l}b*^_?myn2LJxzsB?jLLb0P@p=?AKzN1Cj^^FvjVSbkoCKsa3c7-X7fNLoHOsz;X`RMF;Q~Lx~e=Z!&+T2kNp0=QXJhp`5+%G$LU>nCewe5&j}U$p)GPL6^sGr<x|&A9bW_{KLJM3Jb$ob%=U9t?YX3riH|w*#jbtt}hC*X}MN`<;nZ`1qce_rlys%a33fpN>HDVJ(XDJp2)+MB4`#J@FtIT`$bs6Y`qvjF&JL$_W8nkU3l&dLLhL6I{7#QS}#tbivc;3tj-dc%zF83H=lFXpUho8Z<6L!1$^zS92q|_Q9QW-g#cJ^G{0<oACtMqz3`61e;B0q9i`~`M>c<>rWUGkDTnYRwi8+igXExSMTj`gxRw*Wu`&XcJryRKL3W3#F2!z;l}q2Kc&ga&(?Dt{hR)dbDF26fKQ?!@dM1=3#>op2MbuNC6t6ZcHHmqeq(L_Umy!@{Xp0<_4zVa;dRBPTMi#Ye8#(VXgCI9~<M*h@2Z&>!nKv(h(?0TPl6u7RwrkksI7|dudHwA*rS6v{Kt21srw&B@pRXDHyI*<!z>hM2AA5XtXk5kKY<@=xRY{j$i!I&w51nPA3*+D4S-s;*vxz;_3+ItaAK(4<zP1djvV3ot>oPR*s{o`udaltFIRSckDtHMed~tZ+vtrbcFB+i;1kt9|OjA611Sn8DVy?PN&dyy{CL{0Zt=SLl&bc6{X=QuugVr+S6u%g`$vcn)U+#|~543fg--QGFE)f2X3|Z5FkjeVJ?G~J=V=1%;{X%E_M@!{?;}@;M`zg>OFfSE@J~W~!DJ6BJ{eo=Uw&$w9=jCLem7Qh!%NS_n;Z@^ooY^ARI_s;SC^3At?ED=ApmZ-aJFaYIc$K8*-V)P0;z}Fo+y+eJUMI*yyFvYaYfhclw7Ba7W_t*amFKxt#I-K!5tP6J8rF=BK-r35^md~V_|HR#cIOPPJ~HbX+nbq2&i`}9)KeCsmG})7$CbEVkNSeZ1uDNFza_jZ-yqA*s-$Bg3#61p<qAydg`w{mL4O)T=t~|y%|g-f1wuz{GPuBAE(w+si<(6X0+B;mu(aNYqUW&1L~l^|UNVa}Jl{+AnrX`M-nvnv(~Fs2trwV<)Jj@n29dhsFeH39kdct~KjC|yM>;PeFfRzna74xLt~jTP6#f9l!<{A+5Wcuercq~0?;yss5O(2G$BEkAqA%A<1Lb8Ou~aS`hX;+0?FfriW?Asx0HJ`?4adpdl6D0yAf#i@ODpMM%+~T&5nh@^zPm}a#fZVZZ8%93%d6EiSp6dCjp{~tPw)s<2wbk;i}Zrj`_T|@DVTX)`$EW(sO|n^8d!H{n^~n~m<qh9Wl}?TO%EEjwr>Ad7BSp<6V|PMXa@con8k@<=?a;_vL)qkyX#`Fw3B{w#nk?l;GoemX88Y(h^q={od%Ux82J!PB%(byi;rTXIm6IQW<9|-IWmh$z-|c@l7@T#@S9j)pgxQ=_`hfuD0pyC22O6&Ke6RHNfK^suamugR*bU>{T1w|vl!t9pf^~LLzyKz%EwUcCXM0q-vx&LHZ*{*<GbCO%>i#Q2Cd|m_|Ai2aw3Z=(c*6&tp|AB`_3w1{BBOHwMl1+yQIVXY0x>m3G4pT^p16wF#r~fJRlH()+3s<=>wUB`}i%1EkOkln=DuPZS@VU6st>uC~q%`O;dJgya#o~LI)9n71OcKrnFSgLR^`$V>g0Y+RiC2qRJ0t#usqfgSj`V@`}#XFcZz{nV0(#VfD|ytfDQ{5<D0&@U@&M;B@+=jAeE&+2Cr+ghjD)C4Y{D)!(Y*qXdh(iZQISakRTxRwT!G;3U_3E~iEUB8CNwHOV~1Zj<Kvm&kG*zu8EPizZEoY<Mj)-3}f?;yfKDnvejkR0@vz+B-h(XO`uU^YM`8qrxE};;KabS8PrUrmriO0~LW-9!i4vubU3aBY;q)D2qJO;#UuD?dH^)G)0ro*>Hd}8UKag_WpfBjdh$i=q6l6IS&0%RZ_IO5MYwr+-54iafq7G0=f;@c5|WvRVAcV4pweN5rJk?QonnPAVPGDK?c2?jneCN;T}Pt&jqe~z~f~c&W&!!RRc|>)U}}@!oyw3Xf@%fnNU!15hIlf4(nciVx08~P~+1ldjKQX!|is%FjhRsv5|-vN(r3T%(-Mh&zNLMWri3gnRWf8l#g~`9Y=x#D)5->r0wj{nQF*hm5XZljtHI_ZdFuZso@Lb2c(9hy@mmlHsp)u1Z^l5H^s7Hhdvv|;v?i6rGFT(eQ$5lVU=o^GgmuckWyJgSqTwOUL4Yp1AU!TC+Eo-+ed~6?MWV|?ShR9gPHOA>ymWvdxevH`r)AGUIf>me-0SXEx5tZO6ZV3QX(l#xt&26O{cJ>o6nNAA4&JM_sS#Gc$R@gRq?6J*mT@-pk#Mwjz$}#%V2s)E*;~axq^ax%#Gt!`wp!<Sec840sR^+!fA#o+E%CQqDME1?KU_wuSOnQvS@XpM8g}rtVvAt(@^Eur3n?bq8*T*>CN&X2VIodG#uwvRkL;Z&tSY`C&(XHL)nYNS}PB_0PF^(<E)_sV{VKceohd!1t8vTTL)+_d&b)w`_{hOnW}8u|Ek2Y=l~~&%bWRU{;mfdcODC7zw5X+LfBsS*@S8a^})zIR4p(Hrfc2o;t!-7{G7MPDcXyB@2<T5xSIPjuQ^cAlUD0}&@FL1rJU6;nR{tmKxicn;wt_GhpVbp;SjSJK(x&L1-|U*<YB+z@3PRCWQc+9>NPJ2QXV|DN^P0_5ba{8&qR9^I&(dTX$o_f_B+iL*Aa!OX5RULQWmAl85X>1h9DYuMXJp9l|v3>sZPg|7_H|6#AG=M_{A9rxE1~%5DDs$Q~=C?NVMYKywGik5}JSnZV{0mHEXC~pgS8(Y6YeReneOj@S&il%4M<89T<=b@&2q%P6uo-0ouY$B0vypiaG#55dgql^U_oP`YTvC2%s8dgu?UU1MyZ^`rvPH1FS7+C9l=UE%7p6J~GLaQc9V&tB`t5HUIz=06g;n3<5F&8TM7b^Y!0XXZ`l9?|p#;@;ubRBrr=_axJOL>iNH#uH5dzpkMElpX+t@=kM;Nf+!G0=HXnM_RIN@Uu!Nt=ehcrAsIyKKn1}C73#yN4{flD47>QEnD&3HZ{3}p*>#uIJ3=x;pbAVP^MpEA#bYd=Vb{iX?v1Suze4w&Vf3lb2v|UMu1s@Xs{0m)`<$;jZ*Nt39WRtHoSah$&BTOcOy*stYx8sNJ9n@Da_V~|+>YXSLLdr@&UMke9%jYvUiTk6v+}>UTUYf`5j+`RzE|D<dtYY1dOB7ufs`~dit%u=O!ELSiamG7yWRch-w<DQpOv}ebm|Ckf7IskOqk#a`Q>50-#el|eCK=>E6q$$7?36ex|B1?7<Z?tZC$q9Z10=4`(|}j*CXAY396el9n3TFxl%3KxJ{k9r{d;&{Z4chVTerZ7xrtwa`9y^=l!mo^L%#hl(+KzEiJp}FR{&4aZ&Eanw8Pt{hxc?j{Ev6sQ;xxo{B5ed?-8@#jxivvEO^Y&E37R_32(HkvdFHv*MZnQ5y~DV&TD5K$<M;NNBJOtMGs*loI`mxA#_EJ2%|a@7B-A4(&*!3+`R()BzTBunE`(lW5yGl~r*<TB*dL1k*Qj-&s2~chlQC|8)1d&SeG_Ax-Deo4@xeR4rW;w=M6ROVj$Y@jKI*<aX@N=_A450V1+7X_%+4K5F8VQE+ro-?pjLQToeaE@7kbY&5Uk>(1MU&^PtDL!_*z@2HLE>W2=WyZ&GcQy+@YgaSgx^B%&*Ic)m8ALFvP+E1|rw!nBSp?=GI*vbAEtTe>Bq4}wfN8*YQ0p!n^_#qi4P4!Bw@u>@&$TU|bv|&zkAMBE08&4LxKELld^<AX>Bt&t+Bw!lOCE<B>&Tn4_hzQBA=PVYO5N6|<kl?W>yRN#WcTT#JsQBM}Ul&;>UnSMSI24-+#-%fLv21Xj)oREut%gt2O3MI^iPaj#TB`$O*-DFqsyHQUwY5x_>o2VBG=CYh9VK8U(lzrx`Sm`Cs9W;^Q5MAtIwrd6zt`RS&~*t0h7M9lh$(|eE3xpveMN>Za_R;kc}4|o6CLS@M->t`84HBTr`hp)+xm~)noE^OBU6QS%uc5~mrLpelYPB6-<><TpZz^Vuv+S}xHwq$q0qfx@;Pi*=dAvjuhE?c7^AEId&#fl7u9{YHCKc|b4|Sa>tWd6**&L-><+QjbUna;QyKQxVjk92#qr~3$JmPO)-iU!BN1&(Ky4%_%;t(<adBRSRbP6dJGv%2st4u*n(Vq@pR2EzNmXCf-S()w`TjNC@8c+05M8{Z$y@;xs!YS$Kp`PHS*MJ~V8j~9AVHiWMj%E`rwYS#;S_=B$zVi)N;6?x7Dz@oDFc{@po4~?W!VD;gp@(V(H=Y~vJF$_OAQ((s)7n4XaE8VDw7Zctc+qg*ksv;$}*L+<-i2OVR?959+t@A^SQ`26g(mjKsrPM08ywQ5&-35lTo<HG87&n5MYfcXwr&su+UO~c0qx%VR9(h$Urz61%OcrgrWkC9!el4ipWDm`Phej#Z_OWI^(N6pUdwObXNl$-o6S~)oEf_pReiLmzVGwkP!98bUYS^3w18)kBi42&ijKRf~oJjb$_k+m|atUMs2DB!|l*OVv9THdv^EkylQXi0j5E6{@Ca8^LMV2HJLZlp~!sy^DnFO#?4pXnaX6arWe0FUfo=O^{qDdMO|u>@oae)<aYh%ZmR5ys}zTGZCu?|$?G@P#=5*uleba^U2Qe6blrTsU6r_hnaStD#*-eDkB^UykB{o3`oRCywy=dMlYfD?_uH|*=Dm&T?%Qf8Z89v3gg_e!BrFv2bSm&jLr7)=>s5K-F8tyfFK~3hn9RMni|W3=>5$aRhR<m=beC59w9;x;GvGomb~Lg8;lb}-z-ZL3HMi%hd)P&@@qF5ajQ;ZALQ$K2`&4l+`d5Z+{@c4Z$smHUft_n&Lt)`)u4i8A)b*5IJ6$(CoTD(#=bGSc?w!POHI|!fa%n;y39Qqut|7bU<&e_lS+Hxd5>D4Wr*p^n-iZ6o-ujePcRBf$^?CQxn^zsWrn+8j{pI)X%}SH`sr$O7t|sm?I=}b)?q6NDI_7@Po{LYv_2IAj;=eO{x?Iio-_JyJtjU_}yes`yf2-LP-)ZW@XM9IwUu|4mb?0VvPd#7x9lqvoYz%5G4a-4;j|Y6$AmgF6t9+>2%11=wwhu~1rDc3H)RC4E5-5-W1q&=XQ=C$A+r;9EfVn)G1;dE++D;$cvO?E~gYjk;1q6_$uL&9K!NtSPvP76nGZErP)nG18zJy7`w4Cw=5z2-pLP4BFa7#f=gfbdj5cSC}uNDy|C@KWPBCI-0LLf>xgwb#uLuHsuCIz}W9?MBr-R4qML*v2PFtVDlx$YEUhlO9PMZ&SX@3J+UUFKuQ=C|ndB_eaSYyNxNFSp$}Xy(6M*VRhz=Bm2?w+`+cW_PNpr*|`Fg@of(tP-nH+DOFd1ko}o5D}+S2nHpD0i{BfEUSU3Dq)ByVQ7G%S(d4pI1I2NN*<I-X2tixvQBNpLd9y9sUkU9)=1^R%D8Aqa>`IDSxeF=dU~*6jZi8N5SszP5M6;#QDyW15dzUw1cL%7sA@GRJuslCVpJY1&4@<Hij~nujVf6c(NIwckqQ8%wJZ%&2Bn2;oH`&*9T6iP5F;8|NJWG~(om5gL@FaBY@MV$akLSR)(SX9jEEX#<bec0jbf-&k<Q2|Gywnt)1m+<Bn^p!5|JoLA+>tMBn#0;k>(}Ik^&hAjY0~*j0g+>Bm@K?2<x)QrCso92~k9iT3I)p3i4JAe@Iy!_Og_Vd!=s^3|<_E%>ao6imRBa>8F18zFC!!&AN$$h9R~qw6@140&+JXdbr+(;mnN*Z+|~Vti@J|nN_Q0H<-zZ0~YMCU%KW>!?9KqDI~;dZg{#4O%$-}>S#j>$c32M{&tuLSgALdsDwVwfCfDX36=-aS9<(&GdXZUvqI(%P}{06SO>2hjiKrlbQG;Us}K|FENNB)6CuX}$bE=mb7l@>rpHcrwYM!E2zW@c=uG~b8fg&BB|gqbbp><twP8rZ5V9QmBbWUy$jlHP==l=luGdfOK$LxGv;hG9{0%IB8fU|=N^8KTQUM0gTm-1(%*wE(9DSCh<=zuyF7nl?-FO5749FO6AnATh5)j^S#=4dcZf`JX$EBLlX&G4Fdt)Ug5Atm3M=a=jTq)*_mSerF7(F(YP#Pxn+AP5IpK@vudNLoFv(d&P;caj)(b$0h))$OUz-YoONX%#qEcriE@<^5l?IixU4?wypKy1fxRt}iW)CUl76$pBTp$cH&bH8r)z1ud7-9Ys*dnl8AiQ8--1KYZ>bB<r!oUSm3UPL<DACaLaF+U!+cIPChZnXPhwB43;2;6abWzG?m?K^?C^+AH&G6fmLa#UIsh&jGAL5|Qy37$Gmu~}oGr@>aM7T*~4O`^f%E+GAS>!)=W>LpYv=W))IO8PXpe*JP^ed|+QOL^-ZCQN$6411cK_wL1{F`8;%!?w1Uhpe@|^{V;792jq*Sk;W{R#ib8pM;fuV=yU>d$$TL^p9kKdn>kv{_jDvO6t=62P*7;@^<AjOGq?+8&c2{XVL!BSO}(d32AFhfmN|i9dN_u9rDZVy_fxY#ldDFKcj|^wMTB*9hiFdmr~`ia92{4j$^zJxE>m7i*)ipL9#wb_+R5VI3-LMQce8X4Cbs8KT9s9XkoN9CerjihgB!{v?#ocvkBQ5pJHUE!3(IS_F9slV3`=-iwD=XIz&aiMKGj*M><yW2RAmjRmhcc=Rx_%E<g65Le#hX>ONXOxA3nQZ-(fV%IY0DP4mD)xItu7K^`t%!QDam!yk%%C{-n?990N0yG~yPlak<404DS50a6SPw|xJO<=JcYnO~FfZvgy>XYhx*bh5k57pvtLfdlf`6$6NwoodV&gZsZiHCLffk4%~DE42&^QjYv?>gt&B-+EMQ9lhSv`d3a8e4gABhDs#UZ9}t1yhzP+S3TMdz*1guX9<W5Sw=00BCs39R#n2?7)S@m%ohc58&Vpoe+I~$%B+Gz-c)2FcZqB8ymQT~+#m0<c6}U<otI)EMTzCw!%F%xC`4EpcV&FZW_UJv#|)afT5C6-+v7gV+ZWUkb_aEZ7cQ9Sd4~TKJ)bqVw@wquck0W4f^02shpwwORrHT6jXGI&12||=NdSXBl34z@45Z->UxK)-drW~Dw>X?4mj{C-AZh~`1@^41BNNa7gX&waalhutft@SAJ8TDVI@C{EAGQ81?noj|ZMDZq_rbBzOssUeE2k5Sm+vWob>}{Y(vh8JJp1@MViw#w|5)GF-}DvcD-4vPlB}`Frd!|Ajnmr3oQiTk1{nAm<FFWpY?g-AJqQ}$ukH;jKx$=~`{jzl$0a_d6qD5GvaVMwGJLY~B0<f}0b$(gdl+AElAYt2v($$NG%5GUZVDE2w(=|`ne;5?*LkS{r)#VC8HU~A{=bdq#+tuHC~pfL`*(z?`|2#RF?y=zkw^yoCiI&IUy}^Fqrnj>sBumLBB>3*voXynYWg74frZR)-`(ymDbC$ivhb}NRk(@pRPfR|AZUG^BNAA6U<|+KX_+w6HyKvWCw2y*buBO4Ht7nT=}TkjWUY;vS`jO(KFQOFWCvaX@t+*S*R}|i!2`}CzywPA=Nm(m|7CK2U4$h~x35FJo`||}_B$!W7@98!K|jM6CV(PqYis8DeXtfA!1^~!0q{lml*YsZKW;E9f~rK@K>r(s;+QV&^&MQNcxG_lJ$qCzT?!yp|L0em{naHg^Lw<=Z8KPaX3`tFnhM<l92ZP_dR##6n_X`v5`rFyu1mQ^c?Gz=OTrgfN)IJ5*@H1OKxVFf-5g5#LSK(H6tGRHhzx|Mzye&iAGk5#lT{VhIi;CY=kIw<XV?ZqxnX6R^elG@(JT(XXbMRr-eN8jY%0v#73D;PpdP33j^jfh{{x?}9QPr7h%lzW2|1~5EAyY9jNQMk7netspEuB}K4-YL9!3R_8*qDc33ZIA05s`0XUWnix?3fz0Pss1EeSL>rVw9e48xbBw1i}gounUq(|MRcL+thbE9>fM?r4+{ClCdK0*ffppxKMySx4ufF^3<r;1OE4k49ss7O7<5*O-z!@WAF2-R9&HnD>=#FYyK<ffyb!{@I2s%hR?N*QFr98iu*zGssQu{!w7fG~PUl<6oi{8!pTd5XM*zrrrP}YI6WoJ2g&B<iMgM8#Jp%ScK6hbcN!=D6!<4totP1VW3w-2n~25gX|!HF^JG{hmr(FK#C}$#xP$(p-Yh3TBn+cKQp{$@K$J9Aqb4>rUX%bIOFA_G16HrF1f^y8TnwF7ZwnFy9KPxaQ0jYIFzeNNf-lnmnCDMc+B20BTjK`mbO;_;PV&TnPmzA(o<)8lDLU?gy>Yy=sx)m8rVd5xAp(!PPA$>+7(i61#C<fViz*f3_YNg=w0AM_d%<4bvKD2)N(PAKBLdon)z}{0sR@Ymas_UPp=-ITuhM4Ue67;LnMo9e(V?HiWM)+<{iWnb2E?<w08#m#LlgFaf`HaPR&<wlY|^?lEkDZ&>NMyD5p6<aZ<9Zw@`}dA6WT`(XSHZIB^$Bgws-|nn#^n!YT|P*lm)RS{r$o&L9@0sUV%$I#xSv>!%Qc8}Ph4!8NkRRy1`b(FTnmb_Ee}A3M2f37imwziNXPWk)@id|r}n@KhA-;G6_0sa$9BPOj6ioJcdQnsJ&FM$|zpGtZWl`mahbiuI+>;9X<2op%s?(<8-z3Sv=H<MU`udA`Kx!KvC{h=g>7HL?^PE@jGY&M4Y;M#>C`2a2Wp&0?1GoeF)zp}MSLe?$zDxA0x&&1(UmPV)n$IEZ2PcR{tB?-q0?s+px}8?p9j__JuKvwCD-<3QRiGX-d{l-lqu70vRpf+SW0q6ST)KoXP_9ugz73$d|gP8?N}?iuPOt&fVdxUZXzeul6w*%I7pK0+}h2!tD<<6^k{e#%KkaFxdDzY98&&_qR*qZBq;OL#33QA@<8vMi?5kd7@4f|UzSrRn)o5ucv=ahWvKNR$~`iTg5l1_wb3Vhe@IlwiCsZvXG7L92ppIk(-bKB!FUQ<eUd8M)S+7rohZDyQ440J7xSSQ5XxUXErvC=JA_c2>tc1fz3_pTM@A5k}<6rCaxLD@h!}8;S#}cSeij@i*RH(ID88Wm2v_1g-4cPvD;pwLKI7BiY571G)0&+#XTm{d#cZZ;uF@T3G#ybN~***3grizPo=@@4`<u(H!Ci7@eEt)C5c=2DMqYjJRtKE#?}!_*Rz}x3-+M*ZOXtG#RXex)kzC$vWcs*TQseaGV(3Ih>+hH)<ww3M}r1E-xz^V_h#?^bYqVz1wpER2?Mb+d*w9n9*{A4;D;kI1W(gC~F+h*nAi;P(6GPKjU_x%_HN*nHOyquhpAGfx+%@{o<uPsAC=;G#>`oW-TMm*<v2nDkNFOJd#2W3mr*xvbJMjTVg<bys*Tppn^GDdraZCf4A$V4;&JhR!})N0ca9Jg8sBM^wM^exZ)BykVt?*WuSuW{SUs+1UHTM<xXU#hQ00b4Y%eb)|N(Uc+;?C(_xYoj_`@Pa>|Q2_N4skwXq;|5ETHR&;AEv|Jmi-RkK!fHO*x6FChmAB^oX1m1I?rLRxH0C(2+j^N{skGWS@`rax{ONof0rYsQ64N;#g^vH-C+)rGr&o|=N_sji6|9dGCD#3I-c*>_aTNA3+skH~!lym911?gE;b57U~|ymE~2iY^Q_H?dH0Qk=akNVgH`I?elhn#hMm89&5D+m#r`MA;hfOqJDF#Kwj~V0{>$Z}nZOYFKxqrBz*!O^sgCaZYR8@N60l>ZdB#ns86A4nVr2QEC3rHQlTsd?i$5oy>@gDd`|2IHq}f^61J^kpC8p&TgX4A_AY7but2vjUKR>G!hplvI`+BlG6&X$~p4n63ZioJE#^)Sx7f4>X&sD(&r3k7w^isF#<i~fAA*ogopThHLqH*ur7uA3asW*c$WpsWFpGXs2P*jP*j)8Jlnf99KaxrU`@Y6!v+5daGs&7b84?glPOE2C;5msxzg)q2IB<%SKi<hv;69Y`+`t$+-P((T56*=cr)SEL}ra;rLIOR>x%dBnU=HsG3CaI5ZkA0M%jNjJ1Ti;ZDO9VHTRAz$?c1r@7ZwzYyY(AJQI!Z8T@AYB<ziL3h3xad7Oo&cDj47w+q=rHf|ZJkw7LmfsVRweo@2;AI)VRLSWtn6wHF(U&Wh4LVlnlQ7bur4$r6lEA?iKQWGUD79Y_`KDmGwbG$k$$R-l9>%qgFC)ES;CFmu{2`tNBN8(WjFPb;n*3bE_avPZ&qj1qI2^*q`JD44k;%*|%AubpMZz2nvinGusxX}&a%3BtSpO-mB3$C#%N5syPbZ6!%sL(C$qZLpHlpC7bjJu^-p9F-DmS^wq2N}_68z1tSy@4Cm2F&K$X_7GJ&zn0nCVDD?pN&D0MOv_gSfOD~#t##yTCSe=kT6j*&pGq@=q*)0Bh1w0;<t50`3wh9^G1SGUf3;)l%|MMR@IAOHuWu@xP*~lXHaO9fs*!Na4^cI25t*ZhU15H#cyWy<AnbquZISied!OGJ%iPm?s@9m@k@@SmR(Sg^@Ib_U%OoPh;_w<n^@op?Lhq1NSRTTnu!U`lpY@1d+%wc+_Hy>3&~ZeEOOR~H2wJD4Z2<kwCXZIrMCd!SCnHcI4duojR>^=6&P@AX>iG6DYF$!w5rx=Gom4H&_@{%dMcV*QON$4Y0noOgj@a<LrC+BnoI-cEg0)Do^1t^1#u=~pdLZN-Q9Y=Km4|^7?eKj)-LZ<DQnmQ_(XbzNY<40In^BmjK!by-^I)dCkVS?=l~mPdOf}?WlM23wkQ73z!ayq<b)5`Ar*uq_^z5sBnm@YvHhdLl4PuvI*_&k0HGQS%8^(An=C985@>Q@5sHx#$<N4`5{=>8)R$if$alk&7tPfK;GE3L2aXd4++gtee~^QaI$Qm4fU+~8t;Be{mF^5>xm(=wTlPaJNTqCjN7{9<Q3b@{ey)rAS-P?4@(~|!-i4hH<D^ilh((=dI0;FBZMYf@k#yHU?|U)3T9JU_i~14JWbX`4UB>ZE=(yDg1(~-<|L7TO&J%DI>J~K6Q3STQBh=^v_q058>iFYlWZRgfm{Nni`jN4@pXKN!ub?|3vDhKLg<3+JC86}fQr^X6#12)Gr6SxmQ)&BOQ-$TV;BI;e(Kk|Hxx0UOy&<^ug|&;ps^l`rxtqYkm@}E%Cn7j$x*L;ZN-wx@AVx-Tw|A+0>#-svw7NpTuh)_U;SirgI8(fh92H7#Q$>1HpS(0gy^6VQ;eme3Vs|JX*1nGX2Z7Kj3WF~^?}^|cx40qLLcReUSw7a&#NJz;?i4L`Dwt?qLlGT&l7SiK5tBGMT!$tmA<2@aI~lwWL3<XXC?cl*Lo-SI4;WdLCn0Zx%Qoy9Nt7|YI@8a-N^?N!_rU}Oq(ek?%*=4k@n@3v5zyLh6e-+LL_8H>)pvWLOtmGwixgJ!kHbkxtr2F*=D5owYc}DwANDgFt&36pSejJY#FE>id`JFi%+3-<b8bv{DDp(J1Svi7b=@G;MqS^Kg_p*Q4tD?8sR|{3ioYlS9YxWh!)_Xd{E}4jW^;xNsxy*zKQ=^vw6ZVPU&>5nF3mzu<WnoU-Cc)`0om_?f@~KtuL*_W#4{v@qggrK59gdeR#Jr2?qTW8VxwYq8Pwg;`6EF(mx&R@uBjBE+GiTV_mw!U0AB|ECFst|IqIsP*B#KUzjlmu@FPW2V#Y%dN4MKH($-*5iIo@Ea363E(tiHvboWs|luw7!6G{_#MWMp28iM~Di$z(!OfUm30KmN{=w5_M7-U^&zXI9fV=i$-jCA>>2EI~qT8a<=kVMm{kc#U$qME8&dUYeEI<i<51wDbnisGCVQr2T#6z2h*Q>SS56U(R%3Aot7(TN7Ya8y@<R%Q#j2b!j4QVXQC^E%AnkQ=FO?i|I?V{SH%t=fJPak-^VN6jS~(&c`mr4IP`z-_wp$+bKA`b?o~4?3cl@7)v{u5Dj1Y_a$x^%l;JG~ADlaIeDI_^oi9009gPy6p_wo5-LQS@at$-sYIPC4~WQ*cN-!?B5ppuTn76Ema1c^9j$-=JM@oV`#fsKIMgK-WvEIDI$d*V&X4nP;{LUo*vK4WnZ?7y}19uD~^BI;3yG+j9j*pGvDR!Pb-ist9#YIfNFA4OlaiJ$2_(owy@3xz$|Um9(s%(NyM0P7Ei;l3}J%evS7neHKSc8*h>KOFE3BUHVz^UW)tu=)ksZ_@@Et(L{+Z*T-H4BM6W<RbtjcbaH?ifMK2Ra{(dVans9u+MGPxM&$=x^FC>w<nJ=LC(CiL4g|?3D9z%$-M%H2phf$`C!f?9Zgquyrfs7QRflmemy?DxeCA>UrJ+?#s3lhs3t6ARLkIine$44VA1&q@HRp5-q4+dy3Kx9$N@nAssxaMX`p!0_1#m6)TsydFD{#_8#`pJ1(abV>Wx`oKU?~k9zf89oROw;C_^YsFzJ`btik=!R(?<(>G9F4``U{0yS>qXcW;*%oTUS$5;S$U<>3CQ>o!j5K#QW8_&$oj*Lb<1*$v*mUWslHGoAR<&Mb8XJ9I6(_yn{yTkhsJCFQij%R=pQvSY8NqdYxv@%cF!b^iTP<$b0Nky1oq+5xZ_(F$H5s5N#%1Q$w?1Sa`6sQ{E?yeYL~f!Pyr!3TF5@mMGiu@_Fy5vk|L}~)H}Do*w(1f`AMh7U<{C1ejia(8z4%!ojXe}y~Bz`bn2mrY&hE+C7VhxB~D|By)E#I(`gHk_xC@G_-+u9Wl4{ou;jOMs@`F!C+8riPaHk>N7c4d!T(N>dn_yhhEu{_%|m(M!uGLZ>VFEVQZWwz7AA&x)uanDV-3IP{cC%`$f2ba6^w18OP;4flJ3J!Gkjx`U<)+1qzUONmsY6Hj1hF98VcGR%`9)33X=$kB;MvPQr!Aylm%?&s7#)iRV8;SkEnNDWPJCFCI@YoH4oT5HQ!P&kn3&iLp%htLJ3Vg^`RG?IUMY`8fAq5?LB+bf>ztb^*;gVW_TOZLqyn9!BEz{HQ1yFGTW6%gfg+8X#HtQ`saBtX>&2m0;90DJx|pErN6Z3%X^>*s3e5BI224M%rPy<eDMNlg|)n{^X@&HACa$D3|h`C<Cu74=+L%*`l=zDKk%d*p3~bnn#KCh7I@<bI`6m^r2O&*<tOM0rFk2jQ^;Eo-O}VPmUD<a^0V-NM{p1MGz*Z7KMo2tD()c*A+%+f4}S^3-ux2&jvY^l(V?fK4ml&YyRjoo6!2PGfH9=nD-L4yDXE;W0CylG8g0;^yhzs&nEmFOKm&!S@!&Qf4hwl)d(m<pwy~3OCAPmBltvUC$*}(L|Id`EcEPf#?VmnfimH>wzCcesj2vYC=r(${^Ys)EjThp@aq_|!3=NuG4PEw|j<$}X<a)^}60=vS8{T5!n5?j0#n3xxnRC@}hE_H80y@MzHf!oI1PLm3Fx+vrvUH&x4vCN)$~WdWCMYE!<_shKfl5@#FpcpV1cd{Xp@Dj%P0#Bh+6ax^ZQupn{E7gY=Orc-u$+q|F>PxtJZjg<`OIqj%8%&vQ&cN(*v!d<cF4sW%hQ})AH|g7wu2<<{}sD%vyvW=F}W7wlCyFegAmRt9q?s407*aI1hTsq3NSshVF!q;XdP^t<cOx*5X^Gb+8qrWH!pJ`wQwuQvk|JHKY(8F5dS~E5CR&gF@k_amtEE%IG0e#0;7a(u*@8_J3E5177eMc04Gm@NZqJ>i^vuc=&P@|{>Tn+Y=CYB);4bOq}EA+JMpR^HEf$0?%R|Gq2{xX-)5!uFv%l_@RL9Gky(ao4!3sHHRkj3XNXW6$w8=X5GUwCKAUg3kD4M{XR5Cjy{lII1dF;Qq2<{_&=Lh&(~J8LDmkHyy1jZili7a4rMG%yw>=#p8k}~O10q=Bs1kG!G8ZQ}HF-5eDJ*d}-F(l*I+ffux#HcZ^RuAK)=bGvsS{_U#+DIA0?WB@Owwb84@+bnu0U268r8;YvueN)ehv}us;9+x;Tp&9dTv)Hg4SyaD8r@fHBcXDs_*X7g92*%R}}&rd&F=_&h$ZbPH&SEOzXRvRV`l8x^;M^WwkNz3Q1q-t=?9_j3hP(@NouL$vv?aeglWrHn8PRef=jve6>!+(tG(^(9{t(_eon>dNTq8me81kGje>ds|+2w{*~bRz(bdR>Q1A)z3pr18m*JuB!dWidf!wiW7as*UU}^$)cIgTD8i^<Nz_fP+E4GLfxn6(CjtJb50*=TAP0L8$ZK_j6Rn`K6`*o_Rahx*rEd7<|0QJ_Cl+Wv*hP@b9L2zOqxBqB_K}x<g%PntKXQV#Gj0LDsx-@NceXnLmR*RX+}3&JBq0c)E8+2;i@=+20Zy=mIH-H0ORMtT#0UwHCxA)1SQzJ)JAE|67#1m#a#--nc6G=B<U1ZTPymJb=gt*IQ-m!at)w)|0(;O(Z^?gE8r#bm@@fsO+Lfn_OZv)c>>pb}tjLL~(r_yzS*h|9LA?N{i>D0N3WF`adEu1-NW&HD7NI5hT52<Et|AKe0<j(<f#zycK$aJ^M?&+}I=<6B50wEa%xbG&HYU><p%s~X&m|E<VXpM+fT*EDIN?8Y#WUDE9CrO_@_CFQ_6?=6p0;@DonC-bDO|sy)0m^!?_-e~US;*NPGd`$qTMKgzI*v$OUoQmIE~Lh)I^B=xow8h_t5mPJfcJ(|5~hHxq4tgo{wl9-bWb)muSOXft)X0=nkD|lOYhy4UT~3dUlL+MzTNKfQVJML+7<IVySRYwIIPuA4%|_>l#bYcZ1jZ;4AD<*93mHo^LX8#3HxFDm|WHq0#+%=F^z80)N@btRr3^V2Sa^IGiBJHCgzPT?K&Ym~Jm!!$;5^HbNB=l)3n(V)R3aI{9SJJ|~djtaXq;8QU{+UgTt1t?`xoi(*P`;|eESRUhu_vvI|JE1MUh4Z-0SZ8S^qY|h#o<Q^Vh;9Yy&Cj_EGE9Q6A;KB0`t<sp7O;qt){d?b*eYB-M2y-VLdA`}1c}$>V^@A`*^ug9%%%EC8y)>qB0y-Rn=zky1FJV5`v*&e>i%)@9!y@3g;i0-eUzkKg4|F*1C%FGtJd0c962cllbJ)Uff-h#KH31E;A&___7j-fucy~Q{nq<Ks0p)}0KyK=!GE#?ZA9!~@r4CeE(W)B46G;`>QXK^GxP0wIx^dBtRBNLqOmU@;dGZxFKepkY`bHrfmU`t8^f-V`y0%?p@g@bRv?n@R>=siIH75unYRIat4LWv8T}&>l&Q3jIilr`7LjVH)05@!`^v-+Q<-j8?NqvD_5uPcbdJ*hx09r@j2MwU5umho`a3x>|0L}?{0CoU&01}j5LS6A2;<mjeJPMcbey#}g8W_GSnI1VP9|Kj<vbrHtUU|YVtvQ+UMK7YxRA+Yo4AFho%nP?pWe77R`8W3naQ9)u3~d}uPZ;$=4Kdb*fbl;<M8njhw2ine11fFxn8rm%P;LTDiHHVyZES>$q<uN*@&S_Q+hCBAHu>O)B0mPv9Tgh3WWk`j@#7}n@Ye2(uCLJc!Lxr~#oLn%ual~H{r(%D3ou|YRMVtS@Z;ZuSMl}3bUNRobeu9;f$hT-EY9>pxvQ&z+b69Xv@fC4uT|+wlu_~>PiE*h^=?Jp5hA~kT;jM6r|SwM>hc=t$sh$^G2Z0t@`kmGg|~3vboFCyd9Tc2qC>&qz{@{L;YT0W<Mx-aNO`*w&dVw^YNK(JjGHel+Z$d|>+o3zTEsw(Zz(u4TvSmSxu?Yy;i7WyUO4i;qk^=^B7cQasVW_XSL)g#u}cYYCT2k*Of@-@b{1jzBZDEO+bgfe(`M+#fYXt%8)`L9Rwq!$!l4)y{xAkg#pQyPDEEYr!0o@N14=0RNtnn4AD=+@_$JV2b<hX`!$OFK1&Y^#*rQgbUWgzff(hdU7YDNg`{5n=AcT4%Vt{yX$%~Bq#JzZ^t*+clv6Vr?1%|Pxb2_rF4&&kw7;Kr1<Tx+gN(a-hLQ4D=)4(D{WJClNv@omzzz__a5;`c?P{fF^Z}|A=z~%d_a+}7RcoS+H0rwe<zy!D1p(ViQ2!@Qc{MgX>;-Pv-vsfdtfkG-%DkAXFi|m^XEJ)MFS2#^x;cIJA0#lS+v-<Q_tGR`@n!X)UL~&e07RkRFn8GOuXKyoM@UlT$O8Oo}!{0<4>g^Ws-ID-1>350&h)jWg-H!eC)-1$GMq>Y&r!Pk|{h)ku)4r(3kz`aVJR0WMNLeig5v066OI-&UXbm(E{JWPwH5$Zo&ifXe3=GSbXh>}Q2GfTcQyFFgC0C>-pwcC92)`bR-e9T;?e|Nv3`DsypZ}OOi~x_Yk(l%SGV+A)E*l8Ms1p)0hnN(ddr_aR``f-ZrSQY(XRIWZKgGIX515z@)(*u!Nq7JcECkNm;Jqld0MhUCAtmZV4bX9<(y<^LrN}}<2A%+YWry*re4Dk|3VBVzOCX1LlU|(4(mnn(oKQ%6=A+H}R{UO^O1_|+D#i6H<o*I~*QcH#`5e8M#02a!!cOn~rUizuls_3U!4#8M6iEt|8FnZnbA#wXU)VAAO-Y9xlvr(QJQ>f`i8vSuyKf3#bcQz1GTd|UnQ7M@FvIFoNFqE!4BjCUl45EYwoC6#^V={sdk*ihEFjAmz|~ntNc8&xS7@A~W3j=p+gqB4qIy3Yh50NVBNem(H-z>^!lyj~2pCG^#4LTN%au(#5WfQif=JB?|AV^jc1436Y+%p+Y8oK7_bXp#EHM9YurfFcou%id5~R}YSQ)yf0`{TYF6dr}1&}_h8QieL@R`tt)vd98r|fb)MdKMJICQSjD+t3%z&Ec}Dcvh6V!+`igD~Is+ag|JPZ4`piI{>DM2sWMJVZgi<2lOyscPiEB(eX%$HD(>yVU<}%jN`z!d_Yl2ia6aL_twWW4xEa`~C{Lh(Y%G38FVm@y@j};;Hs|spSQF|JR|1R1iHQmRF7$7g!!dPyQPSVs&dsu6`?o!f!|*s(o|qMc=l6XTJ4^LXsC}boqgbaqu3{af9fhV;dAAQkM2qW&Pa?q_N(n*m}lWa=pSM{dzejt=z<Y?dbL;K;znHoPwL|9;%0=Ey9DW$h3x^buP_z)WTc6KN;`;077J{F+W)A4B)4Ai@-l?ag!|Tvdf*5!8cCi+gO>w*^(gx?Rh|3IeG9hTRw9p3dl%ZZ`z|Xm)^@ybS$EGIWw9N11lx#wx9AmPO<~N;YzAcwiV$us^&#%_5yOqk;dHz88N(@R8q2P*JnCDsGCxULZeKdLr>F7$Fg4iOu<r^*8PHs^Yba_IE2P~C;qt)ar@RLCz%BzjFzt$`z!C|$aD`p(DyjsqKvDNi{{H1HrEykPI=HzvwIr0|2eba=pzr%3F(q`Ot6%J!{hVKMUu6-l*9TmeFEyHgnEx<#n44mr;448`302kIe>MpASqgQJInC2W7;DF^aW0+H6wnX3~bZ`$q{)E5VQ-OM9!;9VOlWtJ5o=L0x<ucqyoZW#~^13KaC-Lb;8&dH~#Dik|SugPcbtP*-PR~jJN6pCTRqTRPR_dQZRCpJmHx&r@H_e;2;JXwh%VD$)gEk%|9|k2R28Kx0{6m5ayHQTvL`@A@ta+UHUSx0`C_gz^;8-VKnAIwy>L)_G%A_xi`v5yBiZc(1CZ0sjw}Ic|F8I<^KwDl$}}pPBR$qBt*QAz1SkCAnsEG1pmyuXGSwc>;)@R`DEy%i`{EM5gC?D-32oE3AP&usn}P381-b08ZOU4-4opP7}^WE+~q-5gbe4mx6a~33NgXxvknLmE580999km0_;M&D*Q#r1cff<wLJU29N<$Dat+^oJ(CsL@?%*LAM=_9j;T-!5B}Tg^0T^t(OZxebp=he{^C6;Y^qGntpC(&A#){v7Y3HxgX8$|;n?rM`4Osx@inE5t;<kAOS7z-Gt`<t1P3pXP6j5J7G&?9Vz<QQ8B#jZz4ucn*PuES|WmBq?@Mu&sZB{x#SIc@aWnXw{#sH_$*Q)5wc`hOA^kbs}(KcaA6q2~lE?jFWm|!7LO9_M&8Z-ZSh(C1gO>)#?v~bV|e>T1|0>5*nJ+k~B3aYeswNOT&TSH1`wZLZx5NJXspn%;iCxU*afGY)C-sqoZAQit&ex{>fXge6SkOKbSCUm9T0;(CXXXSl=$`>0o#tmjN^_Z2%fWdNsevhSaD?dEQ=?mX(h$wNH&yi=fZQBi}pL^Q=!j&2!uwiET+K@Lvd7PWmmeIn<3tvr7;JBuyd7wY0b5%Zbv+HH&f7};zz4R!K=vL(d3r$Ti(r@%$tUOT5jD3XMqj4<T?#G7AN(%$Tv`P#5!Xb=2+TvJgLsO?Tk^c_IX(3KPHL;|Y!)aUyb=T8)oCZ#4NU4_%3|ShGr$lH6k--L+#7-U-1Pc`sqz$<+2vMBkad|#$nXa<x?u1(ci-cAY7q<}F`VwD9tEZdgS!)>dt;%=U9Xjl*a2|t%FndXrHBY}_9l)=8%)!5{EIFOY{!WZc1}Sl(*08=k`A5OT$G4S}LKkDB3{*nz`3xzKo$JAYrdw88fjj@E<)gg&*I|{_on2G>ZIQMszIj=|u^R4epj5dKse6#1|FF{>ki1i3#d@c{y^#pYwmQr>E}CJ^^`)!$vCHUv^dJu`=~%m?GnQ4-jhZyI<AL#;RQpeOkkjM$wLZ`>bYdRwU!O@SR=qkt7(QT{S45Em7{m!BQ4t5B_c-?xyZShcmIoS|eL$j}n)3R2I_@LSJNd8O4G0k&zuT5kaK-aq7xL<mW`qx5b!iU7m0mr<Tedrm^&J11a$d2ZVIaXu?LrbbtZ=I3@4fZzHA7tz&YyBX=tS<LT=lE$#iz?DVJ40k<O&ryVdz5QXAoKjth|^+!8l9FzX8oU*2zOr<{(8Pzt9ISrJr_+LM3ZEs}mwuq{>t^_mM73ip5PZgfA#F1By-z!h{35DM6~YaT*IN<T}z8p-bC@<bs-c+rxBNb)K?=9LW+$O-xMUfgpT@#ljI6*+5e#2jS+%)i7$AKyc&<Rf~y)Xc?=Qw4_vvV6u#zn02yqNN0f^@bdJkSWB?@d!tH${P>L{lnXW5qS|Cmm8DM5&c?NIae$<_8t|<f=1qAAw10%{<cD0gT!v^IC{0KDV)^kkL{W?@P9<gLqBX5jic~yRc-K$g5*74jzBkXee9CDkV+ml7NgA8`uZJl-M5%oLi`XcyCe>EP2846PQwb$~PX7`Zg2mqap{-fnj(&ug!tI;B?=o{}t$Db7+n)BW0p~Qs(121G8l)_VyaOF<M*>6t{Y#1N(#f`0=Ia*xX4C}sG?+_5kQQwMBQMy`tnrwO!XvL$qbQ&{CfJbev(%|Tm2U1uwqUS-Q>C2MTV77Ijka)XJdc@L4{?n!vAZ^w>v?~NDB-x1>)z3Gq6WrfFwTz06M}9T225cw@lT6Fr9Cd4mD!<f|7>|Ld+xfdWbJw0Y!MN}VvVPBbEn&LRVA$M{bPe*LA<qsQ9bW*k@7oD1}5nOB}MMbP`ArY#QXi)E+l5WvRX0DwZH+ehHqa$%H#G!XmvRGCBQ=0e5jS%Hd=XJms=VcrNt%}F)f8PP@q&bA>58!FkPg_RVy%mS63S)a758_J0eCytp&=pz|`#29q|ha*p^+wk6y}#2w?kWWhsu`O$1Xfb`Kp0QcFbrg6^7@p1*t)I_sbobWsr-;p*K!0JvhLPB}3@PrCV*-}X*ykX-htR7fkH5VC|ao^UB^QNuq%2<nCbd>duEXi+*^)z2V%R0CaU1TOH(YvTi;?AnoO{f+t##(>QjgQSKuW<esI)`gD>>)6Lv{YD$-Q3R(u+yP`~<wB{?njS!!f(&eg04r<Y3%&ro0J{JjSpby&t{|eW<bqC^5I7`1t-W@!2S6#ZE`mK>XFQvr*)n<9Od`fK!{mWW#dv-!M0A26TSlpKpU`1Etm2Q*ULz(*%_=X7Ds19eLXb^DxR)S8f<)G`OLQIpaW(rx%evqpI3PcADN4PyObGAzX4nAq=N#tWWJHwl!r%^RWqEq@ka%B-2t1XJU9Y4p9-0GMR`O9OlMp6Fi^*C%fBB5qB8-q&9Ux*5BpYb-P)8sRfe$3?vP}hS$`6&}_AvJxsu9EXfuJ%hA-s1nRKz5{Sw$x&_It>&4^_~NLF}Htq~taUq-DcR5Hged5;`3QJz=((h{GmWh%QisAs)JlI0&PhKs?>JN<sy)W`dOHqaZ;k9-=elgadKJP;@U|sBGLI=RUhyLRcm)VryFip(>gOIlw2ySq_eDK@lvBo(U(V*FG#nh(k>H>Y-oD2myQHRT1K%zOlCNNZ$y}48YPqG&gsrVWYh8cVyZqg$uo(!vetvhUwr`Ce6SFOM5IMU&BbeBV((M$pH(12=QhnVX&-79vtq=`aZ^Lcpj2QS;rwuP!XI(A`jswW_Wt}_|f1yCh5iHv4=lyO>jJnbK#sQ3>zI`q#I2QCBf}N=kx({WwX8Lcwz%V{185FW^))0oS{PfhItsuT=66Fu_b~;M<#{{4i6t?wkLx9{x-oY-k6b><ctm0%T<=J1Q%ls4CgFF<r5s?$H4a*cX#DmHldDzq#5St0jk>&x_F)`|DoHN$#an~P7_9WePA0F>0cRw7y0Re`AbxYZ+y}r(0P-GFqF}fFI38DOhUzAkmD_NkYOZ8-JAr+XqaITTl$#XfeoI<h)`l1#k&b-sHPYfk8s6w2yEyW^Gsb*6m<+Sx5Sj3x&?6a1pq4mIfM#XsvQuIEzDcup}yC`Lf&D9cD?{uq?5x;VlYhjn^7jFi%^G$v(gNTOaYw(0nH%6EM~U$K+ZdGu?bnQ1hX;#j)t<RGdEnf>63y8K%gup6c35B9#&%m@nVy#63nDh(%fm94&CnE0HnG+KQhC|u-rM`VnLUohyaENIopms$(@F0apcSSC;x_8z^UpRf)`2nQ4(xrjX%jPG&{7Pp@l1$Lx#JuV1@gXx>NWu2ooFaW;@!&Oe}T&!cw-P@NG6+Cc~bxjn<mQDPi$=o6$Z&I!A7HVVUUo!b#QP7u)G6cMD?Y{0dBUyS5#%xZ$!&495Sh2SVLtFW#<l8qIGO?RcB!d&Zj&6DFfePRzAx)<>j=K72e`F@b%q2G3AW>B_F-$z;aQa6aQ19Rz$f*JZ0HY}jHgA5XAE{eV<1kj*fG?X&kz5}^Ss`d<U>Br#gl`cie5zhxKpj*YiBzBVid|7bXXDyN?c_VH%`I&@mFe`)`}sip`mc#qYp;TQT&GM|cHw)Q0=iBj)2%Y(^r#V@IWs+4hjzj1_T`C_7~AMJy^--3r~E+_g3*+l_Q<D}{U5VA$s;vl3gv#V<l%hu-<x<#*v>SDFHQErl&CNRt5o7-k?EFj$z5$btD;)wHIx7FF$;UJ2$EzynEA%n7+Qqi0-LJ#D#h^1pw{bY#gIKk#mZO<&8&G;mbf2^z7vv8yG4`Ymi#^@aWH{j<Y)>2#8D32-SaEZ%7{iytC;X}saI0LQZEbRpwCW`Q~9q1Ak1X=QYV{)|QxXo@MA8^<Y03thD$L~H$mlqaxY7Wujj)OAXQ>k=4JFz0#k|}8X*WX>PxNr-Yt*-d}BIy=2+yD`U|81dZODET(9%VbLA{N>2#7P&^zm_zQl%Tjpx3cgD6)ahC&!QepBTjE#<>2w|h|TgL64V$J7#06Pr}?eXU&9+~&cpnkFyeQ)D7@MzU7<{vjb91u=6KVHx+yEJHZq=oAvqq(M>gM(QOK92woe2jAHO8Ioedk|+v;Tq%arXq$E%_7Xb|{>J(N!@X@<1hwo^jm;i@W9r$MLUSHDyhC=k;XV4c0yPp*!~bc}zHdlZ8-2;y=7oqfj!kF<I&R3HL%ZxljzM;Hpk=lEbA5e^Bs=C!cgLJFSK6n!s{-NhE9LtP!kF%E9OZ{IiOUqSl$tA}NB(1;QhXLEBmd4Q93oy~v&wa=4)4%==!8V$fDJ<5EpfNu^xWz-pww&Q5XIf^RcW<(bEB#D?%swEfG)Rz_#@+A0+)l%bDki;Od=;s2H!kFM=c)XFFyZKoU4`0Aaqc43hnG&Hrr||)kDh2`Emt0=VlZjmso_zXCFLo0Pxfxz?19PnAz)O%>T5#fXEF$^OMByh<tQ29RwW4zkQqCWE4go#aX;Gx&)5aJjX~EJhvM<4)DnYP<_|0(FBw4OoRE1ih++P<vpy;yarjP{91-mCpTSwZg`QV?tbNTD93q}6*w)~BvQHMNHdvwCovOh{y63Jnii(T&-(oMofgb~d$xxk*WL<KT-64xYNLC9?`Myu63ktlXAz)YFKR~#Ilx0c)d_fWtF=!pY;{U1G%OC}^xnt>k$20fN)DWU+L4OmriL)EDcAhUwpg&ypdYg!>~1N$FvV{s^JUy0?l>>?<&shRTQI>yx77?AXDjJQ1*E3Rf%dRZBRax)A;>Zd|*HdfX$O^`OUy~Oc_$QW_(=Wzt*a4emr_zPf2DXSdi7F6*bOy+X^15p~_xSaoRsL;PY_##`3!Lg(HE0L+JwC+VqWZ&~sv?Vu4#e-%JTCc=RgUs1b!=WXM5?`0t-hzR4O@0+<%xPE(LoMrKx6^IG%M_lm2<pnU5;sHK9$34HkeRfFL~Y}EYvsBXJ5$M7IHmT$ofr^5oT0uMwkKj1uY}UEXZSNpmBQ%t>w@<pxNgL89Q31SKclr+K!+^oUCPd6Lz}?2Dd~XtFIW*dKZ<RZsppXBqZE{ZKaV|RYEOQ1l+mvTGReL;8ChbIZ}oFm8zlpm^4@|;ag<Tal#bS;S)^WNkMce(qzVl*;k|lMA&oc$0z#tjzy@7L*Enx0!7GyOs%i$;@41W=>Hh~f%>TxYfWaP49O?Ei55uu=_?<nE*C5h!ge{)RbI>#25w5{xpo!L!2HcEJJ8vqI@<i#uh4{>^k=1ufRkcWU^K}W5#5HK%;>`+%u~oJp2?yjvR8t7laol9B3!4ZNr5irq^p89n(fZJ&rmcf64B0~9;oGxnsO07^3xCPg#&dSYf=fvmMehrDjr&co3*T(8Lh|6sePgRh-pjrQMHRQW5bvKKM=THmuZf`_o*1V9OJ%;qmYMB%(~?*cPc+q*_^2$1_u2V+05g2%*p0ZvCdHt-&UZk)OBU61L`YrJyNXf%EQ^)v&SA;m-$d3s7+r=#>;ao*-7Xfg24*;<wqR$&IrbPo|Mqu(|134E7ioVEu<kONS}OG4?FxZ>)4uKqqT{CXWT=NCJQ;>fJdBPdauAwYYrEwhYd%zOPbN)+AnUqubh&YhhCRXPzJ-8CNb{+CxULbnj=jiMI=^^=jKD?Y-LqgkI_5yBg<ROou-lZ+H*qfp3_Tt;lVWKFI7snoMDFabUcq?9`#PPdmWRFWL@%37s-}Bj`*X{@C}z+Sk(1A%ukO5J`*VZJcpw~98r%}5c+Sr>N-qwwew&XP$=)0YbF{?;F0|JbXTo?k4Q6|NA~Vb05bUpl5MMY6uJ!`6vy7DdoD9sXx9xU5Toh*me~$Q!8O{D~?ocNpZcSn)IF>o@c4q=0q6lm7aGyU1Q@2XhXd&rH?(4v?N)t>$>sFWTT9qiCD+`NJjg=|}W>eMV1zF1H{-(w_Pm(GTES|}Xx>o<KLL^=h?x@L|&0r9ejfKTP8m{swuga%1LeZSqBz(X>1M4tlEM)BBP8VjdwuWuEDaF#Hkc#4Kn%J#WB1$48m29Jd{3gCn9GEqGgen-vCZD`u1A_-<6H{coa0crzUn#E3RBgw&XOfc@n5{Wb*c#MSQY^9sfQXle!1q@>gUy!Oa~Psz0gEd(0cEJL8$TDS)<3%SNq7Nl@3lgbxYZ#g#{+^NKx+jZrW=Crt)@?Q4r)h-*zturYZ&PrJE2}us^gmgNZBdEQ3?$DC_wr+M86Ljb^tB_XF6noc*W|*P>VG?-jaKv0q8R--!g>iT3wRHp%~?CLvM#D%4Uvc)f{^fg+}>mS&ieN5ixWm9v=Q%>_E1+Q%kCc*-jd#Y`yL)1>IT#K$tVuQ68Xdl;hgLnzQwlMR_&=DYi>m8-<tRghVC>tU~&`VIa0-0D@Tfb#&MdCyoPdUah1Sv~u9t%K1@Jf)cE4I~?wF(k5_VOpimX$F8Ds+kRXvS7BDr{&CDi6xC+<HKSr?lfVbl!+(-P%eo(m<`|B6S0BiDQT`}_&Q|^sh`x`@z!$wgWL+xUOcZJx-II0GW_qph=2;JDT3=E(UB}8`vAS1FwAb)s(g6uq<W1GoHo&*o$RhdOhPy?n1R3DI#;D_dIPNq-M}+R;IaUQuBYO%+IOUpQp>r1Nq{<#hBkk2MKAQG6<Izv=Q#Es!s-$_n1@XB<bzIdi#tDR6E-p)((OvQM5tftU6kXtn*Nu9t!T}`30IHxlNvuSn-JzH-t3~t9NU}nva+EapoN~9RJd7ps81G+uy4>P>|F3iiYegb0ZfY~)3Ibf%*ivyS29yp68%}+@lx!ASUW6QR{-D7zz=NuW0dH-?eW_{kYb>KWUfq29`YFXH%^3QLgyPBEF%KdC2OgKtC{=Ok<7U%uSK)kbHlM31Wqj%1)Q7)tFMu<5OdYY)h1bx#GqyWyT(HLP9-|z4edAw6<Z*%W#n_f$+KHx30M*>UDKa(2I$)5>1AenWh75#)krpBaPsCg26MqeW=BH#)LcGF1cBp<Ht{U1PO!p2*(CjZcNogD~NzwhysR1r~FgBBo+|gZ+MPY+KhR5QW)C2M`bJu}B37Ulgq#jbRJQ?1$Z8*HDalN$7-ceb`rFi{c@RWFUw6JWXoq{`lKDZ0d6ZSTbDX_bWyU@7g)EbO$=!AWkddEN+D^>d_TXk>lTb=<z+Z^6~mPv5$4@Ahhj><4@DMP5H-KTczI#I=k{`?D@<WdyK`Mz2tg+MZ&^-*8@n4(3ph-6OlJmiY6S$AKeSMnl9jpss|>F&CM2dj0GQ>b`Ol020Ma?Q)Piiwo1e@^N1l94aF!EGs|?QB7*-5*h-gyqboWVZmyKZw||a(%X7ZAyI^h8HbO;y!*Jak{O>_=uuD{bQ%U`BVnPr_{~Ob$pt2P!T;;NxNgF{CJKh+N007Fw-pQnv?E|=baDA`y<+@FdN1ltD=6%CB#DI5b{8vd*#(O*RNX<tB?{B9<{d}8JZTucJ-^3@54~pBly*W%C$xA@^E<GGG=rC4#_Bli5BOHTjwpSi82`T!OdIC$^-jPsMsi^S-g~J=9J{Kp&nky=h#!t_0Y$H<o#07@gV|H^N`BXGG#iCxX6X*0i_+nzl5$<k;_9fcOys%5*^Z_ike=$$;}?ci3O0_w!_8SWJtvip#0~`?ghkH0%{8VFht-?W@;O#7%b<!hW!*QTtWN@s!owY!=lB<>!rV5|J(gvM|mwT>2+3iA<UeZVmLxXdS&m7#NJ$axW5<-V~j<Zc>yQ`<pSmc67A>YV4}WI7wcSuk!4Bn3(y`_COxd8Nf*n4v{)$|V$jo{?0I4qHxTQMM4^Jo<R?PcMzU-+8*4LR(-(TOnTT@sSYTfEIzu9>Xb+6~lRYhAx%PRLYgwX#IBoP$+T&1C*~74G1F?-n<AT=gJA|q@KR-s8sp=6VvBVQLFfbL5sAw)(l&Ty~wU3#~8I&nV^ktz;$k@FTC@3PhHZYLjh(v+`5G!r5rINo%vlErH1A{4I8z^9#gMqD>fkQ;%a?%}u4KQFr=U;e;KkCWOSG{>-PBL@)!U<(6IPbl#fEpbwbjH8Rv;H3FVU!9CVU(^|5?QoZ{MGupI;3~@w@ZoXjkq?h(mFs;v^lx7`0Et^DFlRr1{>X}oYkhyihoK;t-RlWkWk>@QknnrUsj)BvRFO?2oIFvxG;T72Lu5~8s2DRWPdB_?oiG-=Pa!SfkK-Ob;W8a#4vqdn6{^DYec0!nfE6LS@CTdPNhFUI8Yqa??mO~{xb4EByHDRZVRR>`SMu6bR2&h8i*73Zg_?nsSy*d4z!^*d;|eV93UDTrjASz8i|k)frvD~wALHpFn|a{LxKkf_<rZDmje_c6SS?e89b(v0W`QbgT>S238)|v;dffx_$72QJUCFmph2PiFK%lu^@#xp3L@}(PFXQN0EBBNdFS+??|7I1;X&KS<VpRf0mnom=bZgP;5r?t@eq<+o7O^0(+e3_+X-PX$j<<TJHVmg;9AE4JdwtQfqiO$hQov(E&!v!KSe|%f>RGzAUM#-fCM5M7#)C9eGqYQQRLjwvLp%*+^d+;pX6mA*pSq|tv{g+qVZ%<{Hz@nMMM@u)zWEaCBcC<#S|hCSNi<g?++kEh+ri=M}DPJ12gD7NhHyzAZ~Ib=})WorMxsc9asBR&ad|NH#xiFn!~h;|Irz9bTF)?Ia`jLGSz<av?5m;ljB7}MpKFdfPl%)>466{U;z`rfI~zh!UG5rKsZPq<o`E5P=O0n;4netz2j&^DFa}D2`qquNaK1cdEbAkKIc~~pUP?PeENR_^S+w7cP`A$`x#D+(B4dPlbNYl9ILAml7T3ev7%&h`~H2358V{qNZota=#;2@`s%w+{F$n_?~QfJnbHsnMO(GerJURS_e?#X@m&kFV2>0NGWl!F6X{J<BrP+2F=Vu;b6axG)j#6uFV^a@-iD_cF^$xPiKUx9KHN7&cX4!d_QcjUnaCG(l}6X{;|@ogB&-%v7WimC`SDdN-`@%6yfijO#{HDt<Q@j&GsZiWG*m$$RrmSok2amMM3y|`2GTC9Q-;i7K(cdXT+nnXEpvY;Jmv}<YZJ9>%*KkEPuJ9&omk5Fe2P=X{5-#wX)FHBX!K57-y^sxjMcIuCR1{hghCIY7$zy?*&8S4yc(rUa)~&pkGcwJio{JbYL`djNDrrA!&Rh5=5Zl8kHgGsF1gnp87X@ja$=<$kK>Oy-M8sy&e8+JVSp;jN2y(BiQdy;xLV}(hv$gG(ikN-q9sM^;Zt;2dK}mOuo8xgETlC`DG4c882@<K=mpfY#=>8#6sF~rlZ`*C?Z&wPLDtwiX*b6oUvd>gS@>;vG1Nx7Qae%k9;!^6FFMl}tD0DJq*yd2b2Wt`A-hX!4hh7BOn-X&>8RvzLMM~b^<h7(bh;)<uhC|+kM}6arawh`Bczav%b|C7pO9taQ_v%XxV|XVco@1MqFj*Xd`TI)NU&Ybu03q@Oh!3Fji))fo1@l7ckWIZAC(haU~S@uev~T45z^r6*07=V+{g0}tID%p&IK>ZMadcHISll2)E;emWZwS3ux?Ku?zde5^RdG0T@-gKJmie7Wgt+7T|C#CM$@+2%T{L;8G=#3jH0o+X^Z@U4T3?(LxB-mNEPYQKc5&s*QF^wnN5aK*~euc*Fx5#sSK=<%2XU?S(eoeyLui8b}owMlHAK=mg4wARt9Pe)a|15<??VMCNxf^fmC+p2_g?7;sndeYJ9KV8DXZ71C>YuRsbK%D$1wA$6cTGW8GEt`E*zP=}c8BEz3MC6E(}SEDF3b)oWMfGS8z_4s)QcJS=KWN(KL_vZpamMan8zLCmr$t0`4q6qZF%J&LM9IkG4!OTyS#9OY$gX)s$TeKp=6?ZLsj2@WJF{{SplpGE2^R;o%@6__!)tMsa_Xq@@MK~HcnW1U$71oAvt<^j12O6rkuAdk#7hm_tpC0AXxf*|N=&jwU=rCQbLcW=(it6q-$>4j3RqPxe@HEX5E^u6km{3s=!(ceVnbblG8e(y<WC)fJo2?IZO@Ltzoqt#j|Pp~@~lqe{Ul=N|Nxp=fkOD~>l)7?#zSsy)h<Y04>yX5DxKAk@4b2H*M`D=DIIlVurIhNccQJN|InbN@*dUif3hb6owsZzh@<PhSNKRc<IxGo4F6&XemwQjbzQIcM5^fPUW(p$sEpkEtkv0U7f-hKV9E3TK55vqG`)S=|A^ys42)}!ZKI!}e%rtSG&lU~f7J9}VXOUKpg{T2IEqvT?{|BxPb4#!>8ri>7mRWfYvTHDE8uH0yzwb@PbIBX&`X@SgBbc(jdL%k6K0?kNuX0|s{9G_aY&T4GTTLR7)>5P<hD0OvYa9V{8Qm5X7ttCiuhNI0mAqKKeZKgQ2B<;hc+>!VQU87(@l);zf3$WHMC|IzyEPJh4{fUx`j#|o?OykC{u<q5}aMSnL)_uFc+_^ptOorw{!pd0Au#U2{+Q#YzKc6hxe7-5($M1BOvCjnwQV>ao($zOca4?;gK}()h()bZVK>1y8hV5b_y{K|^L4hn4Je|i?`lr(RQ^{;BCa+K?F7Wa$lEtAvowifmoQlRo^8^h#Wxo<OhlJA~(i=6?8t<dBi7Cty61i!Z(7e%1{p_t1{fUr4ePUOD<5q`&Uq=KQo$(HeDgQr{wZGC`=&yuT9(6S~n6Y=E%w3mo!+&EAHRo&=NFop*K6-Obd!1x_ohL9Lh{N$w8S_(j*G<q&Re2!~X){7pk%3Gm{AnVH@@&mZ@X~CgtT{>#hr^K?JoukjK7Bh?YUjM}5=2<=0D{AV1{S=%m%5$T(n%jr|8`Ee=i7QEemZr%_HlJ<?{p`~iYEiAQ*4X(kV3MLHbu~?vl!#~Q1h=@jFz%hF5Zkj#nz3!y!s^ym0<BtS#S%s=hq6`q*ym)*4)|dl4(;)X?ictV|TZ<wzY1Pq#k$4lZlI~xVQ<O%ztOWUNUVNxLQl=oTjDr0^_htmz&%Kf(R;@=M%Xj7P^A17URp{ag~_Hz7^joLK)OcrDW3SExy&OOFLmq>9t<zwe_ca8RpxD_c>KO*@-gLdS|5=&*@Mrog$S?*Wx)Vp0`d76I*IyPaiX$D`zI2+a}W;g)A2ui6UX<>x{cez%mLUZ1Vmx)(<79IJ9aKqa%W2!mq}r!V*PO-WxfcD<GKYR2e1QRv1JTma0O5kn*i{YpjyMTSu<zzmzD=(qyM(jpvgarCAlIElN|Y?lh%6$K(0ZoX7z|c59CnGACDPk|m0olOdSMdDC#wNcr=aqYI)5=_qnE$XT<YV06C=N=R^WCQq^zO{{EPOf)Q>#gaNqw$OMO7BHp`fl!zr5-&EuM3IFhXQuriQl{D^)ucxXKSZiL9=R`$g;W~SmGcF&(r6121h}ZKi!&QU7jgqhyUbcfmNjiYWr+S7jcqv@XL9r(jlsR&C~+v1Mni$uqg|9wwyY*SGQ))&i6pAClw8Jig&ZwaRaLFh8Ql*+a$P~HFl{kB1_p+xVHQwkftUs6?#%KmT3fiwS=R+U9*^hh>cYUVI?n1mOx1B!hvDI`LX13IaxGg}Rkr>gAD_(-&BHVh!(NtEk!Ly3Co<%W0mcYq=!j&sM0eWb!NEiGkkrHH6Me>c{~!;7f$<r{Xo<GKc@=278&rlkbh1K8uRvLOG+BX8@(T1ymY(dN&*$^08n<Vun#QOURZN{&6Cfc0!$1HiA`?$VBAGxAldOmzR0PWu%8;bQz$^(v(ivqK7!VK;0000G008)y0PAQH0JxD@%bVb>Uov!FGunkI4cybx6~C@_xTPBK1?wwU8q_1+@Ofb&PtzjcJceJ=(+V18L!1*<RJH8YOnc~oJG#ExGJ<@#l=WQKUs2jst)}`ZdD!HDS=+3v%H@LGk)L^>*CMVVqyafV5C2Tk#(QG+z?W0v49n#}9;kr>Xjr$`gXHsB?lay!uyG+JP73W2EVp^_!OK9uk3;=Woe15|gHTb0K2AS98OfW$Q>qf;$Ju9siq=CKXd$SzV+{MAPH@y`&~fHd9sA<4_#5|Xp^g&|Pbx0dqfyRZG_ad))CI(cD_3kO=99PGYcOpUYQ1tZ>ZWJ}E+`O0`WiI`J&o{10K_WKuA?1CPhL@?OsF#zNf;<Q)D=`=FH4jp^bs-#W(6N7{8|NlKLE0bBd_oZj*%n;9Uf<did@JCJXLxk2}xY$*};{^`EiS=9J5+9e@)Dd5^7F4BQ*GQD`lR>B-IiIB%ZXoF9g8mKFf5B27bEqj`6ATWMxQTviwG%Vpwz+NOA!%CXzQNJLM{<4mX+L)(EuU2<t_1+MrjF5!V2os}4?gNq}yKU<4=DW#rocWwM|{txI;7g@z7vl3tpf0rT|b2{WQHuvV)DOyYh$>O`xJwGNSvbwENFs0~Q-9j@63fZWmt9VD#9!rZ~suTdRezNYeR-RFW&eLn`59S1DuxYirqZcC7V@94F`$PPIKjgMtk;P;<ge6EE~=0|30U^^2;QFV_@j}pmx5vhI~{mCs9gEjH0E0|m+9g1ETQ@iQ`=bs5%Ps}pPQz?!&@>fCxeOprE%WKt*XIHHwn)15=gedEgf+8MMAGdq%)w9$_d)qJj0j{nr>rNXc!R@&2-$_G_FJ<-#?|HIy^R6H-fb+oG-e!rH2*$&IUO;EfZ0^)>4T2Ox3XfQDx+vN+aDEWBypw=9&d(&K3u;hnGcnF6t;B)`g%v=-<ae^yufwq51lg_|inz(Fy4>+x{5`yGxIgjtP;O44h^nEhOFruISwk3tgK-MU%tK~%gyUbho~kDRQrNpt5@2Q|IsJVy|0OB}hsppbC(erqe)r);jB1YDx?I|o%C)~HK!j1w4?vF$|Hj8f=FIMFBOk<Ys;G_gL$^M-oT1dVl;|bmZlYBjm|f|5)Ke;?r4*bEn2Al6CD~JT=8A^(_m1p}7kz0gNAS90aoQvr*;he_1i=a+a#ba~#t@2z>Z3aTu5cJRl&)R-d07pHy_>*5e*+TeiP7kNDS=+rZQiR`DqV%#Hr#zCN{G*}w3+PUw{q8DND-V^I7?5gw(tTL!EuN-h7Ie96H<Iip@fAoT|WFVwZV(5?xJcs+it7r>R&&TX}REWClkdK&iXqs`F77W`Yh`KAAm%7VT)!t=_aI~Dx~?U%qA(3jHia*kk{ufGg2{86mo;a;PeZ$;8Ziuz=HM>1#oWQyT@3+x!vrT3ofmFz75>H94w0<%10M=!2Fs3R&+Qv2JqDYF4wwr1)O>1yY6s|SYkJl-HMNc1|s6B6Aaj;_k2=mJ>^T^i1rcaR_3BlC)xLE@B6RZKw)L9ufdtB%;tY3&psXm05HN<mD)6yZC_8pUks00oL8w*tOmlyDu%m_tZlQA;mwUH=QchBpUA!XP6F$kiwNR$rjf&TAD$WRqQ#-Pv2*1i-+Iaa<q#h4w1zRh{#i=0!{vN1j4HL?mRsD*n!v<AcOv7qMrIfF+VpoVejacUusNC0!M>)6A++gmGY~VWTd`nl?jv$bDROfZCS0m%Ri|<(fG9TvJNxTrpu(|V*7w-&;HSYSMe<hBzIn3}OJ8Vt(60uXW&uf2rDPNiX*Qc0O%9aSltZFxM2#<cLxQ2G=7bGVOThhg4V5T9Z&y?}xnUFMX4-qq@Qif;H8U?QocMfTx5C89=)k?l(|alr)Iw>zHFpG8rW(Nmz({BD%g!0y6_e}qI%`orGLyg*T16i7Ll~Oz6-)n<T21E(2$+MyJAqRO+2;JP?pB9#Lo?g;rP@h05VEtfca39?vQGs|LPye`p$+iZ9o?Kfb(XBb=JAw!*sR_jYynqen^?J3sD1-!brCxnwu+jL4{WrTK(MXpoj5XT`wr^hsP%a=kw7;slxq+bc|4to*H&2S#GdEzk6mJmWFcslg62-x@C119k|m&6JMGtQ)-(#Ewq9X7RA{$g2Ww~*8&J1{QJ}%Oop9r?-zpCTdZOWgRcj9EV1FA;-Qu=ZhZdXz`g}J2y?t1b@9&=RG-DZF!LEH<1o^%cV`sx>1T(y$kHWg;2axyO3UML*cXX|um~v_1hvC&5D%-$Nvx8bo$ikCaE(I`LnEJa0mhJtTByzs55Qz>m0_(=$Sod69b1Gq@4{Dc(J7Dgy8eA%(kxaq8Z)@pptzuErn|kK*?0b0qki#!H(!Z&XAdj_v`iI*}%)>@5&@|(~{kRz7=yMXoCYs4co<`6zfJ2Ez#`D;t2|J`0|1c+9+^TywYS?K4=^mFV$I%V=be)fjaVEV(U_b#ojefS{DUdpy1g*epi8ecKZ>dfn+Tt4&#X_%M-|9Pw=Q4fp0hAX##<s;2OEFYC9^MT}5wiXfQ^KurkkCn2mkP~>%6`%a;#^3l#HTM8b6A<pFsjOC4?vF77M7JPY}xclTe!Qn+aTtgq19kb6#T%{RYb<Kzb)UQ$^orR)=CS3lkVRIgdX&y_I1}QR-~SsTjcSzuN8#(`CUq#iP73FJXt2)m)(iM3elSu?-NW<Ni#EOYUd~&woDh2Kc+_6O^0lU(8TNY!I%-IHwRgKOOhyNd|A(7h|38KhQ|%Xa`%{52W*yH6hw6P#sG{=9M)V|g<j-G#h{%toe>(J$s$_KD$%K6)?FY=MN*>=3`!I;RcpLtpm*{;B!UILSgRgu_ayGZ>G1<<J^d~7L~~K%IosEi4ufRa&#s&yXyeY4T2#7i+%-j-+KTUp!ro~_4Y|2ZXTqlH1lZU}c8UHXqKHW&%;#alft<qcpPy9<ZGPHyh-&A?7owFeA)~LnJ~D9RbY!AL=TA*4;=kblZ)7C@Y2MgqoPnS;IxN3SJ}pr@EdnA^kJWLv-JE#oY1=2RQAk)qP$jenxJ-<PQAa(4w&>p507)znCxN(hF}a6ZPjLAvMu%!S+giu&T0)(f5^#jPF(oCF5!<4}d?_>N-b;zW9I%s|4u&hy`$~h2UYD^1xHZHSo>|t8Y@Kv5Zzf7Ox~;0#cTFMKCo^)u#vQ|O?)b*7JNBEvs46|cG!552OKc_^*%sV{<py5#z^vp8Wh(8>=;`NC#^-#b7L((NPx`{j2ws)2KWeRLh|Y4G?)Po<b>4W@g9Gc?M5BnS;Awhl);LjBy^yu?YvgM;^@=wj2a7KiCJ+_j@dXvLiXb>74tQJSBX2RecB`5<p+~#o9<Z^{qxZ+oG-w;;=(Ndi3Hk~0n2x3|_@3)&16x2}5M#klTQSEorN~-$s)j29gxMb6IGT(^(gP2p?riKVI+!1J-bYG_m}o67KCAY!v`4U%XnuHT6S8vVu1DuxKH@addLwl}`!dkLql(^?UJmBaDIRIt^UdyRiPx@Mgz5%4LXUi(D%q%D7`d{Ue_E?fE6vC&VheTf`-+9Y)bZ;%^Blei;I1npMrD##0O0>iAbJJxnjm5LfzsMBq9`3sHCd7ro?+?4rIo%r=;VKxn=6W9*Lh_G!++nEJZpU1Y15c%a=7apFV|Vpi>qQD1v4T?4ICjVRpb}0QQKOk<If(AG?^S!u28;kpDCSc;lTJ#6B4U#Y~1IEZx}~~$LHg*T@#)6L?ze<#vSfmLcOfaE8}iI=l%Sq%M(>Kizh)WIlePJB222A2<8i+vU?NIzrLsTeurocj$?19=~PkPymbD41Z$3^XmJcnBLmA4CM2qq3WUi(SeG=N1ba`aJ5{Ovu(pkS!)vHvDlMk4NUG~D8e;j#)RugJCv+>SL&S&%UDZL$JK@-XCvVs^u{3sv60zvW$PfG~LRU*P<@J?GKlyI|KQ{i(hrfnTh>4gFC_le3#iZlVy^hCj%YyLprw<wgShP?GJv6k5H9OffL{b`x7fBa7PU#?%UHK+HRrWAyl91?D)H3?#Ry!b)$7;R<7R;O|eGAoRhbRYJF>2kIj&DQ2<L*$>dlI<2%N-0nv4LAc3dg~1Z@m;DZ=xXNtxm|xu$mZm3L|^x?{8Ovl^Lr)3u)4rI2FGm!I<TP73RE?Np%h{>wr}_XniBtN0R?pY+|^Tiz>n-g|d^eqMUuWjhOvZ41P$KoxVc}S*l+bL=7YZWUdav?5@wtKToUjQZm%3C838(rY1cFF&>q-lR_dr6XZz7ktOk(8!Z`wo5*xj>$p)xBZT={cZ|Y-O$tAzWn9cRDLh8V=1ziuaEJtCMrwNsfrIweZs(3!HpOB^PX~?9K0fsULMgoryS#=^PPFY{l;Fpa2<N`Nq{(@+!oAo?wAdpNjIhj)fse72XLJ<?T1Wh)7j07awGo<&u}`PK6sBF1-dy!MqK=gevD<TMdZN3(+#<FwPzcj5fs!vMM(N?DBZ|*e(sT>kHkjm&ecWnzsR_adfZT(UZt?`th8xFT&$KA5zK>Vv_a?1Vm7`Pzn$791&hMY+4hzN1ije+m;eLv`OZhG_{Wped(hXo?LOH#@g)!Mq0Dz?jeLK_t7d$#z6sHq6F7F^~e^Lu(27fr6mw~JoOtEZSWxJl(@O`#P=FGb*I?zM%jfd|II=$qz(Mb6=e5NB7=tKBUbkXqK!E~P-C*brjnwGJ_GCGj*)UyEVPXIw;eag>gA#sR2|6ar5!aqycz)=fc@@ub`rFthe3-NDckBY(;G=VN-B}f^J5q4z7MJ^CqhD$U0eE#m#a@d4C6I8a;tXNaS3fr?@4pYVz-!?E0aVR54Vfpm(qfPWo{MQv_XEj4on0*XU4d7`PU;_I7g`ZBeom~mikX_*!Rr{7g<Pz9D>v1P&vAu-zScME>OOsHtjFoqq**uV_Q&~E^!qhaUIN$4m`*brDmx7@~F{PvC-=V6IJ9&#Mh6k;03~-^xA#wC-n#8!NAwt4;{m{dKjQPs5dZJHvySfdR6a$S}qBG+3YCz~Q!Vl-Y&C}(A78w9^aDEub{l=_YG%uI1zcnD$1G^UKup)j{8M#i%kfus8zuTF;8`)K>e{$WTiADEUAx&R>?TtKN?c+7x*7FQX=4GolA-lp(VMCC9&hi<Mj1&e8^1OeckdODW;%&u(Y#`Db_fMDiD8hww-^TvfN1@NiVyBvfd?Nn>YewT$3tcUkT3Aoy-1`*i@u>!MTo{*-cVq=Knpycw{7%JeX(@?E7aaOJxwhYr!QM1xFcjkyi(IFxSD4*ae#S<NT}vvkECGqC?N{Yt*-@@^m+$U2Kl+i8;2`sdKnmh06ENlI1r=*4h8in+?^x~k<$Kdi>lSXRWh`-yEnKo1<C)ftk$GYz;71%&5Z_`JJ4bAP&GJz77wn`Ab*(r4EEy`v9}StVrCmM4h0ViG2!4=EJYHS$@p1ndT(~Zw3&>1P%Qvzt$509o#OfHTMjbgtTq@-G00IR5p0Hz>7FzHW3=0}yW&p4Yqh7IxM%XiN#T8L7N+T$`4IZA8rj+}8d(cb-42hN%olc5FO4Z$$bYT!#>C&8n2{ODRX}N3;@;~I7d!!PekdXDi4tz`Sm}LYAJ)$Gq`W%9&nz0;{vJkn-rIt51PgxAC*Wzgr>s5M6Hf!Xgo|9sZiunm7zvt3K#k&0IL-xr_Hof{?iT;%SuSA;aABFN8+V{wQ)Zc0)>^$CYUYHCS-gM#D?ZiesN;!3d;u8nqzZ*^3bK1~7f^BsOBE+tWpEX57%7JMAXp0{Sv7;ZA*J>l57tu~%pf7F{wEGuwrD@Pl&JC{aBLp{u^LF!Z&<<I2mRv1oCm0V6;MjAn0(Om$q9Hti-}#Gnj+KNgX^0RqOC2Yk4e%+y+B)X6V$6FQj!y6&d*YUvzTj$0mmj(hqn74AVf1N+;c^%e67KLXisAQKkvVIE_38Zt_OvU2^oQWvzfk9otSMOeN*srM4i_ELxngx)u!lWQA-~$Jw2BVGzUB56;Vig69T0gz&HKsjz?VhTxg;JG`-`ra-+ir_U0KO&HUWCtn3RRMjjk9((r|s!aPm?_<$-^SVw05k;;)~3(|)iLSnz9B;@1!xGHiZ`y`)SZFl7cM>%|r-ny&N-eS_re#wfg?x^}L?%IC)DjD)<u09^e!%)1^wp9O}V0&sS#XmsV$OQ=2t&RQxV4}IsXtoe${_H1@%p9?%kZ|hX&#yNJ5Np%Ggf&9iSc@G(jEP?#6?IHY+S`_Bj>}P?RCWU0$HdFbmX~iuwwJxx3?Y0Kh-7~jA_q(2!#uoJUXB0vUsC$_%nz^j>pnnKweJrG$n}P^y*c5=qs|UIM&utOv899l7*=C$L+5%Met)c=0xNlE|hM|IIm5lzjk0C6LNxq=)>UTEKn{b_{?GR4awlUcn;zdvnhVYANMXR(;0QV&Euy(LXkqhQ;tb2)%QJ^J-7FB>IbjPikws3{l)HIX4g+y@Bkkkx#Ie;L6__9w45DPIKY`Ms5qgBUbS5*86W?7i)i(rs?>3*UDT$M`A5GFfPihDMg1vGsTZOp()4tTZrh6D%vc~Ee0NUx@f+&bD<V|^--6~?h5Eg7`JDx1uA!l=I?!f(>g4&UP>uU|fBhV@UDwf+nJHoOaHKYRm89Y!|%#bo&xlYkeZQ1BZA>3vH<8Ffky09Kl{0p*3%gEvx-*HG*o0Ej-@Hi2x4v^8cOpi?VXB$h}ecKRsOfKEjnoB23es=L=FIYB;JvVQ~hkUQM;rJ@;Tg|f}M2o(%PJz$XB8AXaMI=OX_ky0{kKiVW5TFwc5inNxEG`znZoS3At`&K3Nr_6DCK)u@_a}$g%T@C!;I(b=Qk^5CdAFoA@q=E8;B}O}Ppza-2Q8`G;lFfq{70lhTc%M(0zRB7%jEb8?8gQDv6jB-MIeZGf2^B<k*|emzrjsy@&as8rTpi`nh9zB2TjgO^nSdNo6e|B@lJM@!e)HKmBddbBL<{kD7-MgXx$ketO6Wwzb%qUWrP2*vVI~MBKrqOk#E74xgN}hT@Q1>iHVO<i@wdu4k`TRDijTnnk9W;ug|iY>t0k=O^j8Xa=>a1avQ@NV=wQagDxnQu4CEcEz<{?e(_Vv_pmB!LikAn`cm-J*B=aNtn~0il{rjC#q@E90tQFpP<nUHatw2`CCx=Bz#5nrg7G8)iYt(XLq6c)$<jA5t$&XZT;WQE>z`cGPZ9Ro&WTu0n_GD0HsuX91HXUwS=N=cuwNGi%^2(`>M>`v<;9=M*V=J%JtaIlG{!NadJ1!2!D&qk2gXeFoBn>c(7eqUm#82`dK($Iddlsx4%cTX9fG@l9In&!3N2w5i&@0;Ngg-QLY)pTF;L=Z0;rDzg;uw$tXk;RS>oqlbTImA`LQ4}u=RweTaC*vrd@U!SmJAbkwP{SHq_%+^<y#!$Z#ElGeqR13599B01=2`q$K?*|4z4&%TF}hmIFul|%T|jS2Mf_!yokyO10t<g8_#^(q=VC798zci&~RaduamLr7a<LYlKPgIqC+b^Kls5keCUH00Nfya?)z3r0T9Pp5TbUucZw;X+x~?Q$lSEyFFCtKjNPk*_%r8zIRr-BHyeasVKHDzv{D1WkHTCG4_qx+8dMilRh2g(g||^Sb^-)521BX--+`S3DQ5Ht(rIZJ{tWSQrBTR>yJY_S?nT60-F|M(`A|oG%Ny=GA_&1MV$)U$u5}C+`?r;H{ZuZw+7Pm1YZogKfwP=cD`p_e)8Lk>4Af`Sdn^Ga{^nU=y*A|;0Jd=hZlVbB%&=Ab0v`l&oDRQ^TJVnu2CHwuJC=UAv^+4be_~O1*QwBPO@D;k-H2Q8>K#}(lFgrAztBbmX-JJY5;VgjTnhxVkynYg?!jBG4AD?_3CV87t4Q(L5X;8B@Nz?GRgt-1#nFVI0Kl-;9zQb1Rr`<ay?M=kJCv0~a-*j`i^K{r2dBxeFADfId`0(|0l8(v1{_Cuy5JA$PV3~C4!{_W;6IHSL0kPnXj#!Dy0MCl`fN)CggAmG?LntthUB;eU#=fB<28#2EX{$1A{pa!24l0?s^^huJ_y2W&#}xEhs&#=&y<_MWr~lxeE?KVI1yX(^eaxj1yGpezEIq9eQH+{d=s_i<1RX~ym~+|iXvk*Mshz^?W*%G!94o$Cik7PfUA#`<Go@wC&FE9BEL0x7B!AxV#2!s>zaD!@NeM?BZ`F^SY!qj<fP{@OqhF=JY#mNvyP{_1KU%$Q(dAOiYKW@$Fq_P7qJLM!3&>L`h37^=0yZBvMV%CJG~7V4Jn+s5w2NJb%CF0B0<RPvyWrNs3k}A%HT*;1LyOsyTO%FTvV4l`822)La;vEWmHf!>Imyc=1QPsnP7&!(c~=}eOWnm9GK)cX>S$f@`8*YtS%ziApjI}#50PL5}fO2$013uaad4>Npb(iu?4@mtIWNtT*cFRvQGf%w7;qjm7e)iHdB{B+EPGzQ7$NG-0Ig0>p!DSp+^3!yW&*PqK^%HKkEP8oF`w4KE0*7&lbap@uHtJC%~`G1oz$77T9nIh%AvWyVNwZ@Q71{4MQoWIw4G`Fk}vkF=L-Z$Ghk9xoA#(8SExh;Eh4Euz$CIsd#hJ-k10pcR+&F%CNWY1>Z+iX!}|ehdu3=VE2NwR$P7tpZNz#V+^QKQnmu4KQzz=a`ML|#b6VSxv|Ke6gCgf;&@0i3_hgpej9rY-<o|gjQN0y<()e~1))ueXpg+bLZ1mWH(yE6T@Hfh!QiE{6!F4_*i~3rO~xZP9=V06$sFwYJD2rYOuqI;jB(5zEca79DoK#2>6!6N>Z!Np({`yvU)mBaS8cYPsEeJz7nw;HA&etY6&-S1fgYy?sPloSA*s&T_Bft!y&<)_7UPcjiALk9uRC!wN(XNrqg6r^G$;J4KmVUx#P5CrKS*dl+i7gJV8`?2Z#8`3x!n#d{=kDs%U%z@=*U4#S4P4j&1dWk#&*R@GK?O&z#4jbbGX5F$<|w%Qoz^~M76}G&7b-PA<-gG^b)GB^M9bA;9hq)?JZE7?}!C+c~dCWb!>GP#WtJXvX2pw@GBHQ(Qc32zeL~gH35Tzq%plsx7Gm{*Kr$AlgT~Rv7fT%q7_>!+T14fnaz~bM$j6+pAK>U;f?CbJz$&#>`u&)kv8@4Y3owc5*&MpxH1=mR$tfIeI{25%d)jOe>5XMWD;eCCjyjs6w7cYupuDnuksP}Ewp^GU<c@!&_OxYaA_#gn3mAn;kL;7wlp8bZD<;ZSkIP}mLq*gD26RwYXuAn)--LTNPiUx)J|g?W2_oLzgDKIM1!_7Y;6KIJeTbS)$BmoC+PJZP@s$LYjamY{~?L?)0loF-Nkn6YKan8;~bolxdij;&7W#Rkf@tx3$0kOL*_KF3YW$La=86~l+P$rOLH?_#ET9AJrs55@0qhnWKiMQkH;iT$6CanJPjbZea;5jD#$3E6EF4u_Eow?<9!zkU&GqoW5U=QLDavOikD%a<R+_9a(JnWw7amuqVNOn@9Id^Pj^kB1d_9M#tV6wa`>AaLRi17mv)>Y`^W>+TyeMQ1HR#-S1DGKx1D{}ehdD{?ICCf7F+T9FdIezo{Yp5LAm1No6+SEt{G7W?+<zZevh$alblqmmjY+yp-bBVWF3~5t2uYLidnrR8Ha-fW{c@~yS~+Xd!3jlsqPOU0mTsm6C+KpaR0&}78u!wuMl7>z7dexIY2JCIDpu-hT<tPrOTL{Da`14Vpx#tE5)+E@Sbn_4Yc*m7(XG-O!bIQ*+Wetx~f*B_6p>Q8wq9l@=}g<uk^M05d_)IX<2=g5OQm@TR*DyY_FW2Q2HTGqL#&ny5uzC#uK=l^<kKzZiofLR&N)f+>IN3%L=Xo#3>92WFb6GC2et-9vt1gmQCiN3@P*=mPEs#WDN-1FNAwDr%HI@61FnuW#Ebq%>=&^<TJ<X=9Qk(mnU3;;U%J4{G>J?1Y)f1F7ZKHa?@$Or2$1Y{lj;shG>=z8nLmbL40ur*Z&F1yO9nqopHiF&*(Un=OF{s{=apDys@>TpV+sL^cnV~#6MS`y(N&Qv(y`Z4AF`JEmw&otLXFaIhfN%;j;Td-vu1z+)qa?8f8BHf@wyvo{Y^}Xal9+{kAQ{%hc;VZ~}XJ6(0|i#kd37L9RnWo(`##*z_EaR?Q7l(78lmH;vb<%cWgRFO+=NN$5{I;e{+JGqnrg5P4NZ8TVBcA4+XPly90(;Oz4|g-N=g#Eq#8ispaCE&O|Pa~3<7J(D@eE@fav6&&C8RICsnEod_;ASu3sIK_e9<%GxYH;XWDFKaX^oq-hLcNtWo?}3xWQtJgn0sso%{M4q(jvqsTTDa)`^-cjQi7iE}N*8gt1%*W4TK>}j3JShNq6J~NY0&LIa>)+g+&5|Y#e}-LN^gBM$MQ}dtsPwYXzB+lnMp2?yq=)`6&?Io630+|Z!%MCYL;uTazGyiKd`?|@d=K71c*7IiA|$uUX`Py{Q688vUE9dr|L_P-!52f_SgXYAQ0{y_hZG!X3~S0gdAdYDb%&xxd$`(hq_G2*CjNS<8OeaFP)qAIi~FRk|~Ng#PAT$Wg;VF!gfDV({8~4!GHD1AB9^rMIlJMNM3{15Gy&6eK60fyv_H~9tuzf%|xHVSIDY{lG^xtj#(x@y?ALeUB`i%Z<qA)tv2i2sKf%d-Wz&XAKR)$7p7A;K>XMj2;li@SXvuynDbbPj>28IX?0|;t@(P~`GBb<cl$A!E`!f3m*9y9c=#mpC$Pmfak)N(kxpr)n<u4|KwLvuzvd>v|GS{Sg4%1Zhn+}T&s{fWwGz#2atDleOfO>r{|}~X8Le@|(-#LQ%9y($?BlYuFqz;IHswfzDY7;7)SlXwXwYyj5c?rvse=IKC#d<7;5>I2l*5R=>kn>Hl0V1R&m{MlM7DWCCrQ1xv=X^$lz%QFi*^e^UmTM*QVkLKkkY&+$Q@|c<O930Tg7lK5g-&x`H&f?ep9kAv@g)AnhO}DR!iT5UPpRmbj78r^!WE-!5Cx7Y;n}uqLG>#cYYX*F8Rf~#Z;KI`rkr6u=dy-%9@J7xHiNd4xyM*Co7Q<KGWsc0(uW@M4i=o39xWg7J=?AbKMVE__~B?vpU6+;Zluh({oq&&5hhDR6>GSdwCC*ByQqh`@FPWgmopIyl9s;QZxc4?1q-=GtrefiWp7s(XB~T^7C0O`z?H!C&Nb7({JEY3;VlN)eo9y!BgILpUSRgplX409zi8(mV^F)B62Q}*YG_AhM1|SIjoXgFtY_{#@6KQ&q}^z$o{6UcAV5i*i1z7V3P6N$dMSVmNk{U+8E*TE>ouw@VVzSii8vG{ZH4X9;p;eo!&i%U)Zmaqe(_HJg7v8&qf}e$G{;L(q3eRFsE?*^VXrI(oE!6xL%hdgK#$*NM(gYUXRDRC&z`Gn9bU0`V|Kair7i=$A%@xFe8J=5AF%)oC3R>CmaUwM$K*_^r-WvB@97NlN5@A6v|hMUz{9v=ZH0-Y`M3PZ>e03LB~DwH_YdV@V%F~@`50}&pH<EJz$%lkass<8%vSDX~n1Z{k;v5ZVkwd^+ufd>djsjQ9QF{*_ZuAB=6%^KNz7<ZtD^7?F`KrL2bKrSLbZi{9a_9dpbbs@o3+%h&SZ-RPq&9DEN$C@UvN>#JuGJD(TUiX)!5c77pfnMdbDez7zcS@^_>GMCQENU0`O~v_3HRxI!pRMr9fG@2gy_$#Fn=r^7>mEWdtPHoc86b9X^)4bRfFM#d)5YAGam*Y_9Ms5Sgr<l--QKfc3R5H&n8Rz?$#L~-o$_JR;|X6Cb)Ab?URg${cAIg|2Dd_8td4^3nVJ;un)2~5hami6b3zLrAJ-{+ZU^AqB2X9<FwkkNhApWprZ-&*gJ3(BL2I2vitw&zU8Sy0$0k@if?2TZb`52tIgkgwu09ei+%ug;RDD8g<i7GpIAUu*jLt*v1Zh^Urq*I~%5NZ3>CUp1`5EaRzA(e8l0ly80YhnJr^!xoQzz#%m;y#w@U2$7&x@>pQgvxQpC#!Dh);FA6oU4!T4kxs3=Ue^Yj+f}X4h6~65ji<)*P&wIB#_KwD<v^5pD2%RVn~nM_TjD5nugHXngju>n3C>D&E^jv(GP-#*Rid-#D3C?WsdB6huoiIJ>?bN#=q*nCmtkZKmzIikR3`pM0Pe`1fvaLs_r%Q&_kDt9et5j7Ra*r8Z%s)4%|-#evg8(vIvs^%u7V5vobDm+qv_hq(@IKUDD~0;oP;!mHCJ~?rHnduCgh_&(7*-1xO^GJCluq#oa}&a0(3OuO_MiTfm}!J{zLG_erQo8PU{BOd441F<=2((KR3LVw#^@D!@v;LJI;NAhK2-Y)22=nSAx{=jzz}Dr_-s%SBMCV#XScJk)sZ9heoB7Xe|6lbXoiKDpBeBFwN)m{A(N*ij|6r?kQOQg#A@0!_)Ld<30c;8qS^68k|O79D)UH>Rw1<puo%IMVLoNu>a;ENBCY`L@kWtP7N}ePDWfcbDv5Av<XRH5I@|9HoqBm^O|EOZD?BvIRhKvpsq>YVqqzF@u9S|F*_ZokE*5%2iSPTELwAwQQy&Ls|Gi{Dx-(D*w5DS%!upbdpIP5m0HNVs3uB+mki))^v2J2=()-B^Qim_7c%4-CDxHLp&~)d6r%nhfb)>cnRZ@b$UoQXR4uaw7z756bkn&fB@-@41H`hoA>=3m+$gXe{w{b@=>uX>E&VG*_8q}Ng{V9n+5PV&FwZ+g#v~uL+pLCFw#_EDyhbf#{9Uk9fl^cKswX&~Su7%cpdTRl%$0JJbK52;+u@6|?kt|G@GOi7P!mELfEdnn=fgJH4rqkc4;uxmm3L-03Ms0*^LCP;KfI8Nj<44d7@E-n5sGp++ZfTm-T9k8<ctQc6?LFO83I9Nwv<2!jmAT<#y)-uV;p0hB(O{9Xl@y0`%DhN_?i@t?Zc5KrVLyYv0!?bB^?POirW$VTKbI<eji04yqa}BW%w)-4N?56=a`hbap}8C)PNhsB9-XMUV#61$zOdV9~-rCZ`s>pWl-Y>azLhV-&)s<bbixMFS?n9EIc7|DU(=RX}Hv$+pA9Q^%UlgT}=OOSBe3cnC+p(RzxS3spf0|a@bLbiDi<={Szc#Z6~d`<Jqmt27m~?$0tUA@^BjMw$5`^wdg}9zB8dA^eWhxP2zsx!T~HtN*6!T6UK&|`)ctDb0tk*82pP#hnl0Np?L>jAUo`uXw9j=d<wlVc=zd|{5A(iq<-`=Zkx6DLJvyQ<DV;z;p<K;8nCk1Os)sEfrhnv#b8e1Hsv!Q)01J*-B!m&o~+HZaWs!6gyv|2^w25fM=lliOBBoFd;<W-C_hWrm)@RO=T&l$piE1m0#wl-uS?hU(8c0Py)&o}HM36R3<m*F5<aPvCO5jkxn=ST&Z|LjY(etyF$pwqQiL`Y)b(ROH(8yN%Y<|9R9BhluTu5@T;lL#W@C-JL5vQLS^0UuT*4`EW9#;+kbAeQL)R3W%KZ7beY2B~A}m1@W&#i1w=w;xSL=##l+OM+KzK3wXLxz76Otm|vmZPmQCwN}WXxOPfiW6K2M!Co$YHK;Wpt9i)eKaQ@ZiOuaWCLe6^1_srdwGh3@<&s|92mYKxFZ!(;OXYv`Tbj2V2geQW{=p0Ohs!57thY;#AlB&PT$vMF*=jfW3u?>D-~8eOLM*WuGfp_BF?)j0R=^RY9_-yD{E<w`nqVu;&4}1rdoV@X6V(U<A%t;GFFd$PC>+cqc3qt*xiE^@N#QoG3<=H)*fn0DSR9_t?_Q(8k1)VDjFk(yP<EYtu}fqrKw6+k(fo*hVaS1}uY71PF1YcK)*Q!n%`ky1>^0hFS~O=};TMXWvQyeO#Y*yyItO&yup#d0VkbC=%){4OD}@V3K>)NEQ*@wv+tizXpNzF=kB-1R)Y08xkDE#k0g4d9x6%;S03`)x1aSi19bPNLnxns;@au`%$04q43btH8~nbD0X@z58F4(%uo?ycR)6R3&_T!UtKlc^}@#Ur|0=xIzgoa)6sLT>Xrj@B31Wi>3RkTr)I%3k1@tZ&GV>~#Wc+oWrQ@fi3@?Tk?F`j>i_s{PpKpH;@{LO5Po`?*!ZvYXw22PM@_-3UmQtO=bOic<h!YXykW29U=5o}0*g}}!Wl|<cb-ND(CqwWrV)|sN9GpM!^*Qr*5>Lmf5P&^=6xQOU=a^kN=w6bHf9WhQ*pU?Z7wh#h%C|S3{)kUShyHhfK*`A42)QKU;>{RK4k-XT>l^8-?=D++Ey~4FnT_38I)y%Lg}~X<x#G}O(+rYDMc@3P#YUWKre48n!*Tf9CIZH!Y8H|xStQ+C+TVLc8O2Y)hqoU*DVn-BHx2|IW8sS&W-8bEI~XeokNq#=bx|ifk<^B)$GjeE$YithJTPK8xy6R>-Nidb%42hrn9-RG}SO6k}p(~<*zZ!ZPqC*&j}OvTNuqLq*pQ5OO>Xn8GDzOj9Xi@$v5rJ&DR~nz+UrTn?M?frXnGtyv`bl;1l;Nznc9rK*iwN{OIGm=4B<xgA!GV#7xlNQW=Q*Bb819j;*&Sa!W?7xqxi*Apot)u>lpdF}*MY=m*jQ$UK#s-s^MW#ay5}k1Y<dbSe9Yl8%cWv!?FjIjbvsg-jPOf^=3tUDwIRLhBCX4eh~~n1tt19J(#BMlHZ>19|4+*Q;J49X+*75Rgfy+AwF-1IYGyqn%UI@Y<5lXNc7s1e9i8j$-e=v|}{_lRc9Z!ePSV+aVLrpw-gurvL~N1qJ}lY$<UiU<w^~HQVRWQh{SaXyuoIx5CSs0Z<4%8u9RHqrr?=ZAc*)Iy*u{r@G%a9V<?aIfAgLEud|_4+`Wd9tv1nTeB(A{m^ux|MlU=4dWUkHm=RQN2|FHiJs1&jY^0!+{w41aXWjHCJM+Rg8|GL5mIYFWoHnx@uDbNFY8h9jsK|i%Y5H^C42=CsT@ZV8>FK~&jWr0x|VmD&ThU#P@RZXq#ms*`dK8`boa21Gs6a=2}OdAsG9fP*UzanIMUBMVZTQdS&4AN@z$6Sg&D_?fc(yfU_T~G1>vGh6osh4BnP+90a0m8O6^n*8XegIBxg16_Q7kZRRlp&Y+JXbo`_b)QUjtgYOyz7@hWOA!anSU;PX0Q^a+T(O)|6HM028URa5a?D2+_1^{#hVZO3*tYvq7C1PH!7)lFk9KIwd)j@`EkI&tos77o7fcm_dm=%v;R&hT!}7q!i~2#K$E2z6{p@4e?V8hqaL?e+UQJFN&C^ejFnwG@_He*}&5W;h&WDPb4X_+Ydj;Nw;n#X?9()Yk;tPh6=21M{o$71rVv#WMU7HESaS0h?Y`MK)WH-qAj3I5if4npU&;TX^geoFZE?;y55xK1?B)pnkX5n;wbT?WlRkXv`fW@yF`3wYze=a)_5oERxbM{q#wiw3$i(O}IwsSbq(z0r-5x8W)A~r>Ahj_POz{IyDQ8fhvMAsTMAZ>BS9+L^L}*p(#8Dx{D}-C}5I645^0cO@YCnEVLqGU_<-3V3?gA*wJBPn%=<q;o=qMTt!jf<1>_fiE*sHLmaz6QVJtMH{b{gZjm)SjmzYWq4frA@xfzyl*n!$-MMgTVJV2OjfC1#c;)aMP_ynP)QxeInECJboY%t^fCW9---r;<bp2E&Cx-7vLkj|sn3pbOESkGyyYWSY>`lIEi3Ik<1tu=#i3ha!o~k>&k@&SG{old~v~(J)Th9?VCx)AQDN95K{mw^lo)+(g>N6b#kZD-&UsG-(i-#Dh%Q7f`jHk{SlR1T)0Bq_la!WsXyH6~&4<<6OC4Pp$enEsufGv0fS+hyCS*k?D)Eva72bfXzaP*Fj%i|!Y23;*p!L)3M61F@OVoDtJ(R&%@#;?I`2qJjLf-H`9*RHCi%mPG%W~gV=TZ4>29UF656JQ{o{}p|&?%NBTP?=SH0E!t?sa4yNmm!761!^!C$dwJ;AmRbt@jARJ`zRHU!0O4?)3n>y^`xyM0K<WRYicH;HBtmD_J*R+2paa^YGhfNo_lN<AddJ0hsx5dS|msgFGbmXdGCaFz^ZAdIHC~LlO$4t*1GIfyXz-gduP-xajlZ-HW(8faJpOF=GSL2MY*~ON`oF1tU|lZ*+db%UTx83H|no5W+vTTwpvK6@NV<G2aV2si&s_}-)(tm;br=s%bZ2AE07-b{3XCj44gpH1HRYhls2qx8Dpf@QJWXD8r8?=>^Z(-Ta~)&v=7=9NCY&z(bP@a2r$axAHEN%<cjsJBxppYC&-lEJ}8li*JMv*wuq_lMmrLj+rwq;XiEEU)f;G$L1jipzyy0!o12IZ8&HC766ux4zp6>#`^YACcQe$p7bw_b!`Zv5Bu{`&mW@)*+%ox1f4DkD1$H)Aq>|1y3kxwe*rFveDA;q1pOR=-ZIjxv>j@Z7Co0FZ|8+nD@)R2IeB3%~5gz+A@vRq-x<B9GgAKT*NtgdbX;yS&Y~LOSkA{nkC@e%AQO0z+^&oP+DG-@{*3ZZv!FHq+H4?uF#6aIK@11TOVt|+gV{@@#Kw^z`grbzRpPcPYny(&c7>8e5ojeb%6-a@LX8m1@Yg<|Wg;SnDva?|%d}~Y__hX%*iu<<j0iWt(B6y)Z*{kKHPLBFt0K}j>p6PT%RiO)_;8&*5O(gnX3YBkzw_9{fMkb16{!kSx+(NfvivsewGu*B!5h4zGhnm1b^WRBFmXoZ@{g$0DI}ZCzJPBP5<}}6ioYoh>K~SpPfa*Tkk#*1sY!)bIgH3$5P@%t2@$jRPsPB*Fyci%dNi>;Cj7Ea?cu+wlT5)9>>(=9+i6hq!^|dQMDqrkUh(uF7*67loFe+citBEN;FSQIJkSfnV8umquE-(31;}kNb=cYOtiot9^m?%kfi59PYo@L1i=gVz|j40!^0+Z3QgT|n`K!cX!FkVqbZA^2gXF1jFeMUM1fFL?!XJHIgW#UV!G)jiGvFMyIc0`rrGeW25C)ykNk5CbpN6McbfDr(Mw!=c}&u>;Mv(j4%=G!R?!h2Ph3FshT$q%)3cMP}c=zpu!BGPXITw&le#ut;Y!k^s2wK}#=Y|Na$d3n<Lp@wZ+r`2B`Mu9rB`XLC!&0t10zur3%AmG{P-Kt?K=tcMwh}X)a8U)(mwoLv7e*-qb#yA;_nw!E*Pr5M<;ZAztRAe;}nFCUy2rnGqXroVJPjx0=-9GP-?XSyfpU0+zHvw9rr=IZUv#&`tIa`(-arfPaO*bWCw8zzj2%s76t$g-cBOGdl#^HS3Z@VrjWSLCZI%LL7as6O(Pw?^8S#5$Ab;joV!pjKKn>`4gIzEdFBYY8SmV(C#A%Q@E_rsC8S-hMC1U0iRNnvrR(PA`_8m0|>UmNh~kCQ@)mguBj;!oe^$?WJ!AS4YCV#k+rz%T|1(Xdh;^PW8+c^^4$LH754B*1#CdBr61kmAFJTC!aMF#wr)6jMlznfd1#X}7Prih}<%l6~4vy#hpiurqbF8|5JCeP(NY<Ov6hHwZJKHlxXTIy&J#MWh17#8Z4}u!PbmqI~JrmHTzRtR^D_33KMX@6bM{?feR{uxFhZr}#UDGmSR#5B?RY=5yOZQl0Hc4G6uHH`rqT8Zi4QVby`KDgdzd!!*X|_ef5u6Fy1jCm(`EVKO~C8pdw(>(YG`uB5PbNz93&P@Yia8-?>xz8Qg;V4c%tr#B<UmAVdejk^`)=7@<9kBeM6X-5K!H}?hQMSe9k(>a}(r9!bz?`bxrGg#7PkMZ^==NE}-md=4JQx$kEnLdy~3{GGhD)&pjQm`z}27oh{9Du-=VtJ|=^zye^YVZ^C(^f`^O2yXl@H@iVtwDS0$UDE<8ghm-Ty?gZ5N=;&b;SYHAEYhro?j3z`Q*@yOh|_9$4ldGr4WylQEhVxn2`>w{Pq2({e4@54^afWtUG^QHm1@(M~z2|%SrSZi|oSKIvElD0{mSxIOofI3A`e;!CaHJ3*e@5uGM{*26P{qk`>H<^m2K`u>OMA+GMWD8=u7(4a+i=TJ3y8R=r(%X5YDs*CmaDuZuo0i&iIU6uB(wN_AvD0uZlVwrl}42cn|aIwy@1w)xjNj}LvowYldJVY7Ue&ms;A70A_`heI}NsFM_H0MW65uQ#@nfd~2L8P_#|WAvl~Bb$Oo3O8^6WIF@E#&fMw3vEP6G49|L;lmt($F3BfwycXy4}j?5FDcZ>ksCWWfyX2jUy87jQ{X4V&wk_GsS0FpEeJsPq0?BfX$dFb7k%dnaOcu->6?RfC$pIwW*-$A?9w~zF2bP5Vl;^~N;fD3z(H#WsgAm_jVxl=lp-Se!^5O!7Db((kYto12eDck1A?bV4sjeW9#AZi4jC0MU`!4K-aJJ~3b*dEn;L<IQAdLA*Wb`|s}Wn*?6^dn6WNmFbvx#a2ad59)q@e8>25q1F;_0EcJCccOb80xvBctjnEMIDkeXDrju*slRq^}M<UeQ;=}E|RH&a%!b6a{~^PCBNM3Ky!&q1evfg3%pDb53ek#^{_nT;qP4bY@lH7NU9k!B*@+&JAFzK{(_S6-hyRY=b|x83%j6tLAS5Tidt8XGdP_tl`e6_dQA9zE@x5qst{%o2>1RAEkN0zJ)QaadX&9eSgi2YHTYsDNY}bJ#hr9A`5Q){to`J<S!m2)4*9&tvS~c&j1G0D`oeiE@bFsXv4`rgpWrCWx`7<JAZwORc(pRDHG*YWzDumq;i&Nkc3WfS%Mg&2COyQFLoBa63mmjZ4Hf2P(z5vpMU><lxZB15IBwl(Q1t^>j$T46}f@Qo(}2qET4seVo~kM=}4}+;#GSF^jgDXL4PvI1I8U^E#B*lF~78pBQ<TQSut`Rn7I0Oe8Er4WXMylHnB?GDpI?0nel}%%%JP@@BF_Mu0rXVt`djsbHyOM*|mOHhHik+1J6Ga<-1ULYIdG=Fu75$mnWy-Efk=i70Q&TsTH2sMI_6Hqhu8>*RRNYfH{}Z)z$V>eND;-6(bZzaj=SPBNTHvG-uQG+;=yf}`6l$kzs-&mJr*=pdsuDPXyg)?6VA*r{%sUmUGl{$96}D63nom`jKgI~X+v-OI=&Og1qgYawj?zS(B^fRO8`La+iqX^~R!fR!k@jUXtU5RRf*Hj$J_pC&yrE35iRwSd=yGQ{?|V<atym1*qNm_kV485TJEEifWQ;V~`V1xFnqI4zFV$$rEX-LVQcgGZq-T$!P=WvNlP9#LQjJPxdz6&*2Xi4Hg(PgXGIeTjJ>xdYT^IX^EjtKn*M4jXVYdAiNsW=+V~9(Ejw23GDn*Xc~^Tz@Z>hSdS2Aq1a3(YuFEGoQqTKY!5p%5FIP^jU_L4kcUth&qdY+U7IY$0fQjMph~I6JAv5!z$YvsLG=t5f=ihJa*vV>J3t6(m^!-Nd`~EB&X_(X3?!_*U8xLwpcuq)lAFQG$wv6Lq?U&<bC8IDv^OP^{DDAM8eVAZxKcZ*9>?TH38?{7326>Md42&zo<rsotX%2Rw;tLc(7$~?4mConn~o!<O~wh;o=X!CFCT?O${7^RrH33oOV1>v_u+A95c(l4_ENLEkS*P%0o>mp@%Y$<pXc6sq=u;D!y%o#uYQz7Bn)7C*w^#E(-6*3~uu0E@h&HW=iKM172>fJ{-I`)lP8@92Tr0GhN}8@%Pdo?GNGuP4asZ4E;c=B4sy?Q_jc#uAD7c20`AC-Z_~oz%H~)RxYujKr6I`S(pvq3_24~B&W}pY+?&wuW-&SLcoupWyWAJY#3hbHCpypclA)2W&AtIrLKXk=+qGo#Px}_v>K{yw@fC&zyKRWMI$}h{S~Z8V4#a;K(-0TYg4e3Vr^5O)<+cB3R}TVHfds^fte<US8>=*P0t1va(+sIEK{p<20-=R>jEfA&dbCO)gPmobh6AC`7R{5gWx}KL8?S@2H&0tN#;h44jTc6kXX=TXHV>*b^QY-a;IR7<+~ll@@hSRN*8E#dfYQ!)D?gxGKf5q$HbK3c@I{32EX)KaNmO{-KdzLYjjh;LiTE{@yA5zvNZjyuwE&9pi|8iYe&DvS@ck8XB_j>|Ko%PSV*=lV0^Y)$<1rOnEX2`OunD1xrlm9n<XDstIzh_k=EfC)(gViv~!8R{mZoPF?F>REvcF1mF6xaf+}*-{?4Cu$QSxt&?t4q`uSWHfR|zi?umO`veufj;xa&Yw_1xYesXxo`?@Dcp>Tunyhe`(t}X^^skbzGzQ&8!HmaW8l#9?hlg1f?o&Tm%WIFh^q#js{3U{ijfIsRi^f*G%bVSO2c0O{(;&^4>qmjgla>j0hWex?KyObNhfz6k~9AerOsgEOe93`Aj^PU*s#zhl5cTbtufXtQWJbxjTN`)}$o(nB$o?K>t!@*s(GXeqKvpV^RMuC8ssE_cVsB45Y=BJgQ&t^rUId>}TYp{hnaWziv%Z$VX&&k{qA%dt30lLWZ@^I%$lUjSNgEnibr`=EmN{12-h(9gR>UdX%fAW2HP3as~b6Z4mO|mD7kw>x+k(kJvm)@q>MSq54da%G+{33ofi$-X&QM6D17VwHC;MC?=P}r&AzeNn`eVYawc5KzW3!5@GC1s=u=bpeY!+OML0&@U*0Ez&}&Dq;8vlCl8xB2_Jd*1x)tP`fPb3Xmk<aRIpy{F&F*SYuHSDtYFHFacFeB4FM|LisS)X7`or(?_A2?^SB=BcN4l4hdK6E)I2AKR~|1F^6U1qxYLCkF%yn#xd_Q3X*4E}2*L3*~_+Wuj)oG}IJ~wKNLAl5I50$1)v&h%g}mmu7+i`4BL{Fb@agP?^Tb1z)6DU_=5gq79Sx+pf*;8lSRz_c$GiBcs3Fvy-#8)&Jl7TZf#y&XxT&<I8>P&#t)H|B~Hbuj{tD%C7n9<T8;{Q~N0{H~(^HCoWFRQIY%8CNH}Ws1sEwl_E+=H8kE>4XIGpuEq*fRYEOnHVB|>6G{wP2O<zi<LQtbnrfgZqz)3uMQa@l5F;cbDkB2XD3TGyL?}PswVD07MW{j`?8bD5jqlYhspwF-opa~ch_K3%Pw}~TZ(lDOFnA1HW_>Cot_JfBFb>CYl;fdXxFuATym<%ZBv4*8xt%08v6}gdzgd=TvJGOU>j72VF8>HerPtVspI=vv#-d;tc447WA~)$NeErj9r)MT<Q87`ZaCtZnmEH_g$!&0$e)8c3sx(@l3cC$fpz8`9AYh-5=c+!JRbdUEtMV{Z&<Z&ubV@#ZRaT=)gjje|C=r5%cn2_<&Zw0*6ou+y>99}-R!4(%sIt^njwA(zbaFWa138jrL8O#IOwt1aiBJec5HW)gK}1GI0uhlw0uf1)q|gDagb!-}*fM4CE$UC#rNti9urxb&0Xydw=z(B<)pd{J4J%GQG!~7cSy7TRE3>}OKm;btcpqPyrg4%b8;8C~$c};YxxQIvv@@Q;AnwxGqz=mdGPsq-xXL)l4-q;1BqJ6Zw;P5lQkI$vTn9{Z`SXrFu5Wza$ucfXLC*849njyTxY_2B&SmmW+|OuQOkxrQ`CL_a=n6eq`P8xcRsP^hHJO8k_f5=E7r6|ooBGiuOg3)t<-*R^E*s0p7~5>|6InGH=*!zB!5~S1p)mmq7%Dg3Z2{Yxz@N^FS4n#z1*FRcP#WH20wIOORgGxqX6VQxHyS;Us>*iR#KokQfiB%U!Vp5)v;`d`^d=|k0VcbJAy_*or5VJCARd!_Jfvp0WRgYAr9BKNkok>Zn*=I@zyH&lir{xi(kLWDz}Bqd)+S=smYM{uhI&`za)6nkhI(Y~G@`*uy0RgX*A65?X{wajiFnv-3W>-uLHxlRI5=`SC@uD)`sT%0!NfVRv)s?YK=kv?+KSs-YIW<50O<7YEggpXKKTv741$SZj2%$NisKZ;i^6aN$>FOdoeJ7#8@?T9-mSl?6t}?rV!cpAFRQK{32%~{!Z=<quOw6V$W|?TVk7WGMg^SMR|;3-M-$f=Q?iI%wXoI-P(b*mW_kC?%GHq~VZRAsT51lqY{m6UQ<`}6=kPuz^kT|TPx$tyxZp#N4{^J7jsCa?iqus|VVvF^S7e)cg9Ktw5M<c_(0Lu4ff;xz8|PXLmG1CrdM1|g?rH>ojW|L9+~AF3Zs;;zngN0wPLJcd#)oP09K6@;00@rd%1jw#HQ{!<oSyG<PJqbiB#>u#tdK5H4G`B0QFl6gg7h*?xA`%P=YgQ~L^IF-HV%f`HO)bi>S>ZDFiyr^AOF_SB-AupmzAKnm->Hq8Kgd>`O-qZ1)u1ykW-gXQ}+TohzA!yn^XGx7T>fn_-vP8N6|ob7)EhKZCFMM3!)I#`g}1MgJPfOS1jG)XwTYD3-&J38iJrz^P^r%J1O<G=!?h0GJKYJu9X+-La~dD*XLoRO^c{9dy5RaotdaD{JFnAttIUjUn_Cb0zC(ZdC36a)szd6-gs&H#3}O)Y>J$wB#;rK+akxG?GkH2ffY@g66@rO7Y?ef-gS}?yRIa@J7J|q;>L_+@tks_XXiTu|5+)>Xd06n=828i+0vsQ*a7JF)c6!08hm`R#(NQe7j^97t*oOR@ut;72bZaf!rY_y?3|<KU7;pTMP+wq8-jo=<0g<J0HwT+42;CC*oVA_7G2}!3>r-boNEIIR`g+3H*CW*_PY(IP}aH~Go7mz*5hA~u<c~>D?u<pADyJ}#27<ZacmyI+1z!ou=^Q!^FepXtBDT@IlZ!2C(sBf_E!+XbzC$)2wY2EeeW;vra`+vHMkf)_=b4=4rN40!pk=gB3m8=U1g}{*li-rA^gAjJVhi=rpAXPAh@KCxg%ho=RCCuGLINw9=h|Xja;VO0kHFSGQcC64!1{cBg_WfXoEV8Yi8E*3Jg`SmNHi8en3T<vr*=+Oh27PA!q^B{M3P`WmLOE^E8jHEP{ggHlEoJKo!gDU0)4BAee6bl*YzFQv&DxsZpB(@V%Z*5y9uW=r7Vk^%vS$f8kdD;vMQ*A5l=AUqB?oUtq268yKrmE<=(mqNiWALW|5=?G2qwrg8iz{q<T<AS%(53;H*}ZQqR|IRm%9G~&<T8@|_Ni{OwZI>wt7X>z#yQ@;{Z?q@^p#_DM~1FF9dA0RQIdx*ed8yyuS2@>}DfqZ2vcOMPRoXJ8>iepK+FbeEh>z)L&?o8}Srb`~}gyw{hBaPBGlTFy6Jk8dcW*c1J&KHS{COo(0@?9c%nNH8s(v(@SSvTZ1H>Fzb(%3)<j3|7>owm_XACUtCgxLiTD&4rSo?VT&fFwy=m-YD)mEI^Q!zb7gj=9H<AUny~oe|lTh4WJ2;y9ZYb|}D8Eh1G9k5S&kM#LO$$hvD0L1zl+0dd^g<4HD(g%CvIiL%@0eh^N4W1>!nBR1jN;}8hC9kY=IOO^8@*M9+{d_gqPW}w6#;}ImOPpD+e$6=CZ&8fgMu>e3+qUEvCw_VJ0ypRu&aNa+TLD3kOoXaMZ36X(oR8a!Wl?bkX`kD+@8F94atL!Sr0iLbuE6p>WQ$5f)(z`q7Vf!>V)+ZBoStc8B<Jq^OLJCS*7pRDa4MV4xjq8Ro=YB41Zp{eaBnykQ&oc~1xbCT&ycu-CG6kasa*KjL&o!c-<Ig68#xaJ3M*%k7`*xuq!YV=q8!RytBE`ZZAi-yVkGlNyF(|%s?D8HvVntg*Dc-zGU3aV?RrF=I^PKL&k|<!&<Fne@ao`Kf%QR#V#v1KJt)#ypqp*{&!_Lv~n)2Y8+uZ+lGCO(%#hd{|E!qkt^Y>&33*1av)eP|V*~fdlfv0fP>PiO09S!0cxsX9)Zv0KFl-)Rxv%KUC@GNOeGldU9phwwS_6N?*X`HE)VzdTl!}r2Au6icG_1nY+Z`L-wlA(~-9Mouz;1iv7T}Z(rqyc1~0}9w>NHDO<Zqf!rDiNSWz~meD0|*Mx+y!L_?pbj8QV5dW-QAll&G^yT!TA3{|H1YT&IMxyuLGR}o5XTZQHWWJ$C+o9$<21u)UB#)iD!punTUpWJZAlNvDGfmSnp?Ph?k1Wm0QYo*2d>LTg1gv)Lg#R`V9-KIW%794GIhRO>LOMHKa^Sux28co^q?N^-)`Q8IxS))fU-HW;1JM)mtoVrnpr_FG+3slJwmPlamu{%&XmJ9e?+F+6AR5+ipJh8z>wDAqjzpN`(c2Dj_L)l4T=8br#a^^P~z%5hPCp#l({;l?e|Ih=Z3GEFT|_C9=>DPjqn-kXS%Ql7Pe<3dx5hq&h01SfY#%$ASeAJaL>T;}-xdgm63^DT+WUo(ly5gM@Se1oMy~ia4AL93dkSD4PrEc_8S}0CE}|1TLV9iU*SLz`!93n`4Iu2-?_qP5{85Of;ZqK#?jF6b({^VxobG1(HBfnW&^nh71mb@h|`d2QZvK5-z0Zf`k-7JPtY_)xyfe4Ix8(c7$px&@yyOxhE%o!ZYZSy`eUVQbj2uOqm%haP)NsoK6lU7%b=oW%@DVAb&SqaA9P@$%6@#(uF4_%!S286jd7Bf<}}wKoy({8KMj!QH7A_sk$Uc6;6f>86F;t#ep=N=i<V`B29oik|l_o4*@zVJO~Jo;Yk|?Hc`mN?15<Gqrt~V1oGhlk&v9E6p}zSgTWy3IC)S)nBqtbnL+n}7nw92lroueHu1}WsK`PF21CzeG8u&uW^yeM85n07%Ryi=5ai*Js8P_P*?2HW1I9u_2>{{2(*tcnN*ME;grr0PZ5}oeoRjLPpkV_f(x?;=GIF;8>Ub&^MkpaC7d9prHVZ@z?$9F#DQ!e18^@G%;GnSzz<`pHRMLS1#9<?<@JQ^qAQWk+#|jI&qz4O2BP$rn;*|08SSo%trD{FK4uar#EE|%Af(JP#8%~9R(?MfFl&Oj;rL=iKDi&xkh+L?oCrjxd6j2No2NpO|5J5;FCzP}pYqVTJB^mU9d9*^5hVk^6u_c1Yh9U@y6G2f3Lk7J!6mB1^KtxZ<Jb6}~9y}t6Fvya|MxTT18rXLF-kTlvai29j8b%g8U~U%;_gJC}h=v4`o?lc2O9jXyiby;%FdT3sz?L=~<%ECAv2>Ddk}?<~3>YYUjyhM8#^XE<gmiF-=#VZ09}`QYp-B=p$_a1K?+B%*GSPIG)JZ3KQ<dXXoXu%^9{w@=%jHRGkU4C(+9#8}4s}G&T_7+P3N#K;m@Hvh9xiC<P$A?=<V+@07)yY$RQO!9LwP6*ro)oSWGK&bxsavwJbBAQf`pX_napKe6jCQ9&MTf&c`6b@Do8vb&Pj^kjwOgFk&}@u!Xu*LW8@@R0_RC2muQ1YF$Oc43`ZrII3EunC!t3m508gOB@d727)(e=$R*m)p~(`_L@AXxu)shb$)P|Y=>Zw3crFsMSTvA;JRpw~tPK{{2?9<IkU&5ICQ*Y05#?|+Fz68^;7m|HFi2c*G%7j{pjbV4o>ZxF@ES_y%>yGEPz0nw1mbg`LBatN>Ouzv0(qMX5}C|n5F3{VE@|n3%7X(YKvCwD$ASPz0*nhJMmz#fn6R~}%pWIGHJZ{*Zt_mgkl9{$Um!x8J+XGtvVH(!qT1Ikv8%VC(dg$loRxKqmzmCJ;@KVpiL?KhmJ$;tC?ZbO0WY@8hzLz4)0rd3GvClG<a}cNDsfgK8H-TGPs0VY-x|K+!^VllmYBf(a_C7&815~gX}>bqxV$ggZ$d;xi-W^DtrG7CBw_|NpAvnSkVq>L3KSH^o4$rE2jW>)BT7gpZqgbTC)P?YVgUvb54a>GBvK`crk0oI>+9k%HZGppGb{6je3{tHwTb#>Ropsb?AqrK`^;|2SIcX)wp`81YBSrj8?#p7DmIrL?i;gzYfZK4wV&cHKCkW0P>);I*Jy2;d6>F+h`5JWw)`ILvWhpK$HQwgd@9E6>sqy5VfOF&KL4I;hpV=Cn78{zwAbFRudM8PO|QzShNx@(*7wi%vvchwFCU{m?Vam>)v8+G<m*;GXVxnbQCBn7UE9&l$GXMKOlCt(B?-w^Y(BQE(-%GuOAk^uMAb~jP279lwXgTB+`qCtw8g_^F1s4Um&|6USG8L%vTYkH9`g08I)A2#wu+l|wYjfD-Lu`y!uxKX;h`cc=Ux7k(F$9Ywam`aCa|8>vHno;ddP=}*~e$BW9ikedJDOl)$Vv^iP>kBx9#M@J0jXHm!7_lOW(g=9$I3i-k9~PTB&$ig?hY0L$fpGO}yz=ANN;}H*edhTFZ>cm}lLVdaU`%JUp89s&=N9rRDkQHW$BKeM786h_A*|yr!L+S)r{hE8ovr{jTfN*)#LXYuU}Vn~8nj#=65#9F_x$1oV9d_6A@EDctRRwZ-}5LO#9j^|Y?`y=6BlW@qN2ZfBmz&rG!|b4}5{xM{82teebfhChhatdiTf^|`oQc1+e*=4Rx3p(6gQx>IwNGxw^uSqG^WzusR?Th+fjtF7s_bs}G)roA<_@rP)wH$BcQPUYXFwJsK9$9vz`-gQ&&R+(kUWth5~%(k|xrrl}AXv&GVuo3r_-Dml-q^iH-KHajfF`{zgZeFeB9$MNZ9@m~(>vp#3bBh(is>FR_S8<kJaf5x_)>OOWA=cTx_Q;xkWm}e8c{?mbhBAGz&8kn=P~U}mje7UIQm$Wqi=X=B_Z>|aZ4EmMwR^D{@4bmuT$xv?>Cz1s8Le&khq-#Ubv5O*<6~ka>*g}|x6AmMUAKB#b-Jeb!>_S58}r`ro~34;_I8sKE!+BPEwlKpxQ>uk9d@4TF?Vs6RbL~X*-G=+?%MKx$f~J(Q^T{<<IX!}y}H_#YV|FqHSeoccJ)JShsHlHYC*cWs@zHKGPzhQdv94=d{u9L<ziAh#Q_QHg~g#NBsOJ-yw`Pl$XR-L)r*I3R4lc(9Wq~AZ!fRCsj0kohu6~8E=<<E+)dW{GWPxU>hA6<cW)j0RExK|cG33#Lg$zDOB+g@v{cs`?^r{lH8?nu!#GeiHkxZI)@~dd8x7fav#UkEs@`ex9;z9a@llU=PUF+eG^|T)<U?y-Lw+@LQai=FYu2@o%eGf8%to!-Th{&^YhK=!=2jxw=HivD{*d`ni#HR~j`0>v`+RlS@6+T&tKPgjvmV;^CZh4T5Bs*$AWg<YW>!^9<WoB*{;yI?t$Wcjxr-02tyxtW?J#S#I_-IEt%`cQn#k?(71s7WcQ5aatf+j|!acjJU-=9ro*lDd<&k%vc+799Wh3(SKmC=p8I`Y2Rqc7qnr6(Lc<r5wrgmI2Y-{{=RjZr%*v$6yxce<F(_*{a=Ce+0%xrjOSl>>&p><vz<_(h-GM26BO)d4TU3Zz>Tl}-_+MC|;Sliic{j&FAp62GiSG{|yv)tRVt+hP0^O<s*X)5DO#rpAj*E;PKf0oYL%9ncO#V7JTEiLPcXWJ&MrD$E7s(sySZPxp?-}>86OtZY^Wmg|sotiQ)ZfpNG^~~R6X`SwUvF@%-`!sKfPpn?#yyecq<=U$ot95Ix9lo~~aqrr+)l~HqvCq6!ZJcP9eOp(%d1KR7ZA|Sly~};&aeejJjxm!J(abC}%W99!B$YSyEH7)V7Sr<VOqp*-)lOY2zRWk5p=L4iVQ-iAYjqC`H8qdT_zIQ#dS%^>yosE@B^s|~s+l(DUMt_;;WaCpscPR6TGqAAw9`H{tJPh*zFS7jT;|kbM(xb}*{`wAem-6ytM={MmuqXe$J=CGt?N|e%{12HyRO}{?YUXjiGNky?%qldn@v?~tIw<|3-4N&*S@st%9OX?@?qn%{?y#P=b@=3GPWI`Q?>5CmZ)pYm5hwnUHf|>)|qp=xSM}te6AUPJ2UNeySDnaih0VvovYS1-^+H_Rfea0Y<sj^)GNg+%~xvnuXeWkQ{_5lzHx0&t+V#XmsohkdVFfVKWnvHa-LoFrmYrUi}~_y&#2#TB_8H}cd;}Lb#w9X%7vHj>iunx`?OZ?o5zP}w^zr?r`qZ=<7!?u?y=VGQq8)$Z4>K>yT^ZT;#R&+y#DU7p8oVq@eo<LT7S99ooKttyo;)boL9SxWw*4u;$>Rn(_XL4+%wz$Q@O61XN7x>_q*z$_GzNE+3~rJyS;~)ZC`v|VkX~kvl}hDS=Xv9mv310Z9`r}u9x1?_Ir)mg=fpynp~J|s&B(J-n%<yJVfriT;BJ!lclrrO$(E8+T-0;|JD^D2{F-KWJwZ<{D9C+#3Vf$4F(uEJ{}}Xg@j0?LIQ;&vvpR9a59(+`@m$9^O3BfO9?aqSyCF*K;j@&1;v5!@I2Hnw-5mg-7J~oJh4H?2yN;yzt{Z>#sX2Ha3afwLxY19q(=+bV0j*{d;~Ev5;@Pv$iqk^lHkEW65>Qy7^uS%qJc>SI8n6W0V1NgL>hH~1n2<^#^O*=p#*;*dLV&ZE-WlgQiV&V0wxos3MoRFM9v1~0x}H6gPDLTKn^8CB|}OZ5FS7dqQpQ3#%1G!QosVNyNGg<PO2P=RM9c0NEMoAf&u~+Ptu?)pbXC9K$vg}J(mnD=fsxL&^DdiKAO}fCXpthNO&F!3!#{hKru1GkQsC_kq6R*$vA^19x^y5NyDj}tL^N~clJ{#ng~ORQ<><PaDWG;=VBSj&~w%IN__o7fFjK%>O(1|3z`TZ4+npt0fR*+=ojRPz@roPUH+sGn2AkEf;2b)U{IoNX!DTHViCF=Ldj3%=92-n8o~mRsUgzTDHufnsfmb)s9n0|8jXfh4|1~8I2w&%DiWN8R^+5NH;FVLjUYG`M36Qd$eH0c5u9Jt0!UGY3>v7zl3h3?*WE5ef?H>8ij8}J<<~rI-sd}k0wNN{#8dc)G&6qX8F*6iEfxw?K8TG{k%PETn$jo~gceO-2CyBnkkvt>SeGy1Q64i(w>S$NKu|y;2#8cF=>lYd=fVPG*;I&<MY2d3L>$Tu&oClfBBYB8Ok@#V9LQNZh5{G`6tG+rh@imJQ&J%U#&W5W4yFKr4ll{TsL;_MBFSvnurV^CVX-`Dpp4AL10!SO0s%&bMgu3ap;1DTJS;kFNDxFLm~_lHfTRW~f*d5u$H>#b1Bs>qO9KuG2?<HmK$H@YJUocm+(H78lyrbLFd8(FkSu_bjt(6hIyRmsqof0)q(j0eDe2IGLkA@axwt5?u;`GYkdhSAA%$@00086Jkil3uR7Z&Aq@-ly@@RA<O{CFS4A4X+7Z(;5k%A0H!;|u2myAZ^Jjo-aP3n*|Fd6_nmZS+FfhK?rMS{v5qtS2_P)t}V(gP1PuSOf22t%U6BC)ANiVg_RFBeJ%C4+(k7!E`cg#;s!Y@FwD9*f9G<WNjJ6$T8jP?AMLvcTxz$Uu>%Qo0RLbPQbOyZ6fW8ESa#<kdFJ!04)HzciV(QdO(6`BE1ngSob<*y_&e7#Vp-JKuH<?HCae5=a-Elk`F1q=pXS!WIx0g|6V@0%8$4BN!+XE-(N@5kP=87b@RCAuARJsp6!AgI7}nUWjd+K?MYgHgB%+yK3tZ0S_oRfWUylL<MJ=rYJC&s5r^62JdbB3^&pS+dC#GD3&k%tR5s@s@hybK?0;hLc~M^3JfGF6p%2TC4tMNWC~cSR4yMMmfM6_oM`VY?&UTn``Njz7g=t+E-zLmavN_Rg!XP^&Q-)`DfHvre<*@mx7*gT<?&sjF5+5es_t$@O)gvAzTD0=>%*^Vmf=(G6Vtd2?`_xLJWN(qWz=8gt<Xf6*{;*-cI!>srkcvQeNMIGez)4?&&gGJ$XS=az3U6Fb}P-2FBS37P~<j^`;ON3?L*T-J>*rzR(qrJm9pg-)~`1ixtgza6LNog=HWGB;_-P^$ogk9c7N9}^`6>?%!s#Fo6OjZeU;2dw(Z<|8GcV+Wyg3|xfjXpI_8~s>t4BBeD2Q6`eEi1ld&#etIXfpGz+Ros8mzz*4hX_KmY(UqYxMx4+bLwfjm!>toR=EB1;g+&I7dYC=?OnVhV(4#ux+?7%)RJBO^cq01Bu?I!*jU#l&u#3GzHP>~NFm{YcG_*Qb1zq74g{EmGnQ<Rl^JiFhl`j7jw~;fz_2Q5@Fg*~E-?B*69|Dn!dP55Y3`d72xIsm*+X)vTnK6Yj-{MH|-?ZJd#?b!kbCpc*Abka|z8fdw&fTP%QM|FJ29J~ovW3#RNs!u(JOv0zCT7Q&Ja#D`}2=)C1CvKae@96uCfO$?}b`SUN^S0QLP<ASwms2?;9(a72)cF^VmiuAkebgsV);%2u0tNKiL7Vqa)O7l}7q`#W!2p99O48ho?-`B2%3KON9tP(qj1M~bTn9FQYS!N7mv~qA5X!Ft3=A8b}n(VVohm2}d&=BeY<957!uU6cRkon2n;w5PbK<eKLYtgbqTA0ycnA@~AQDR)`mj%fl?<Wp-p$f$3pD_0j-+};74Dl^t%C%!}>xZ#td@t<D8WGKOU3XVScH9P{y?cPvvlwhxnk=_V3Mn-+BuzE^Mh%QfvlKB3KB@SThYCN6pThU2K9|~n4(rEhf`P!E4kfAFYpQgW)?Cthj3;^H?~Z6`^@)C(=(IRQ&$-5Y27iS9Yozp%BDWf<MPc!8M4D>Vps##E;<!wC3tuW8WU|cYQ!=!3Myrb~;dIx01vN#Ns3GY3urs~a5Me@rE9t0Eue@s17<#;CygC&vZtNa@=20VJtJ{+y$>_BR(6hn7nHR=LSpfw-WI3}i4MZq4eF+s3p(NkwWl!w5uwxkvasF;DACx)WK(We`c=Dt6Sxa6?D$r6H?{)YqSj9g>gODWbxK85$-<(rQ6kjDG#N^SzB=I|N1$7Ki$7<}T)k8!eGCg>u<uVl5k)e;B$kml2u3wH?6h_Oy&g19{P*RcW=yiuQ+9MGDOx%AlfQQt4>I4;;LM$2HXuW7bEkvAbxHgDB!2F^ARM4hFr*U`{xG78q>q!cjbS9?Uh6Z28yk2742^j>sObO;~Z4QWfqm(V49+ct<ZYi*z&+&>GI)U11qSocZ!|~3B9jn`F%nLHWcx?&K85>Xn2^oh3%y-Tz{lv@*9-*_TbS5N9vX-x?Q8KA!LPOQgY+iTSer>J=cBp`&!mVhLjqa(V<qcKT;KQ~HX{6gu+Pu6p{0u>Rp1k2M%%aAf6`FXvEGkh+b!DkP+P>bKns7$G{Wv=GAHMtu48uI89|2KeLG_x|!q<`wh$O0j!2I+uUHDcsh0mJLG|7%rtDXbY8kPiM9rS1t?CJ`0ECKXh(~Pd7(>jm`j`qv+5@c`w=-0=85rHZZPOv{WyBn5m3Mvl-sN$uzgqo)W6`Zj**67DeaZdcSa+YX3^1)x?gi$pFOTt^q^9hJx67|zCWv7)=O3EoO281{1-v~>wR4tE!M<eSrf+hmoLy@sb?Qt`Q$LtEgaJIgf*PjPQ`p6@QB-miCVDYn?#VLfN7oRz4Ao&4^3;_Z3F)}jPUK9>VO_ctbdH<OEm_V&*)ZQ4u#Y-aUsm0b8U52BAz3$k0##)5J_-vvz5Ch%p{2VHLIw|cEhpXmtg{t=_p&6brO^5dJX}Pik%Wc4>>i`dX8(p5^MX^e#>cf16de0c8;S<YZvdK}pNcNo-kDwd9({OG=aX=>bHB;+y^loP?SqG3Ie#e;*^of+j^3vr;nu)jRUE@iCe?PdwX`L`<H6{b569GC?9dSBeU{Ry^CXMgEm6)TWqMuBQ3D+bcKu3pv#y&ftqHHvyn4Epj^(unTzjJ{^gT<L;EK<bBe=72pqaiv2<6wCci(1fJuJ7X(NNi+}-+Qojn`>|;=FeeaC3BPn6R4TAQBiV3C|oUY)?7=)YjQ&DMSnL#ZvCLd?3!kC48W)};7YgB+SXU{UFr(X3w4v8fjrqw@%H|DbB?ERM3_&DQy~?5Mf562pkgVm<H)ejElN!5OSYf=i?XN!f&;L6soc&|s=>zw@u~xWJ9W`c5H4v`K-G-dN26b7MIc1`GqEAGI3NMX9g=42FaYAYW8ww|-T3}5D!6Nx7ibC1dq}t@T>-OBx@bU+*zc6_9EmlP@Notxlx0!|^%)NOPVYzMI_5a!pV=agPXDR$B%+?AJySDF0TVj|YDO7BmC5`FZKJ8`t%*ma;3pj(%u7H7Ao~=IOnx35Cga4!PQoi;W)Y%>EO*80RE|ZVASM(qrif$G`p+NPl25Z=de#6?E<U6UIAC(qeXYwc820N|Y)O0D^SSmZIwDm=ckQ0b*i+iC*Hd+o>7sv%#<%1$-9<;j$T-w{uo<fTWH_xjrEfQsOz(9gdtoCc6`{lF_p!*M2a&u@w=g4Xe*3RPZE9g6Px2K${^diq4dfJZqn>hZG8b}$kFUCCx8_K3cpY3*rEs%-R=f2S2TomPz~2@PHCphQp|=qKRJF%qo$jK&u)ca)h{XJ6VGq~kFq|Ap0EJ>w@tP45^ZzqJI4SEjCj#`Sw5oayH3L{iH+4cbj+5-OHrm=EG&%?W+D_2Z1>Ee|yp_qHAWj!p=R#=)AS{_vM1>1Qa4QKj4Juk^+UCsWOWsV%PjgXCJX2UkY8rM9Sy90nUtEbs5WUA&wwkAZ4_aF473{!_XH}IZ0VqkrB{;~D!;xRYb~5A#%6ibCDC_{m+)}KilGc%WAhpQ$RTL5%967M^(ew)QxR)4BNSDjuo{2uTg`Dq)qS{Q=Pe}+AgBy{84UN14CYL4Q5zAR=kqWV}!QPw<gsO+Lfs-6Oaj?qqemxQK6FLUH*Bv4tZe~$$N{S<w7_6`5Y?9XlFLu?W13SX>n{BW&<(T?L)T}VkHn=XBXAFx6%zMnJR3aYsi*(NInf6{Sqf6#RINFy5Co;xYX_D*~LsA+YPSCvGWDSh5JW^=+yv2l(9uB@%#!KuFDk=4AV+;P(jD(Au{63PFNNRxzdQ@+iYHBushq9R$^JY#Wi3HOU=`v8dQ4vK`VMIh-N2S+?WOPkr+a-x)T?ewk!+=A54<UW6tQ3iVl1g-Vz#%BWI)EGhhiL?~_Q$0QH`{-$T-ff+=azB7B~S<{lA}TtbzGuE0!+~1L~vs0Gm-=kXd>i2)tN{OFiYue+j16eLuDW>2xW$}ed978v)}Hr3AfeIT)a->SScU5rW<W+cB2K2vj8MS`=h)EKo_<eM)y30XYIKfkQVAHV5nW+W3|@u3L~A~^FRu8!5c8l<V=9JF=K2Zv#5QGiM+n8sVk@y)mriZOD={{$UvgTY+^iJkc9;Y6r1;7R8j>O%$~{*MsK;zs{Ju<H5u=9bZW)+_7i{obegYaK?B2F2)Nff3hjClM0qNbMIz!^QGKTs67_-H0&p`ZZ$@T9wYVjz=`Tv=t^f^!zWgc@O9p!<DiED>OyQ(kC5kBuMHdp@Qaj#dc|cnVwF|zQXPT1(J9K-X?9I!!3w|Z(oL5%gys{kgE4$c`n~>$)>nGhnFtja;13wRFnb`xuYAzp?iYc$|GCJbU4YnGK(3nEhJ+veU?PBtpPIi~QfGrMukM7*J=bBtQK9(V@x<UvWdh#=c2h@Ww*IO|xOF{i$vmF+yiKNd+73A2;H~%zlxAxrX>hgPOq<@CJe^?TvD+dRh5yUj<T1Pj<W{aOB_vG+jp%muSfu@;7%fX1bCPg@+P8~^QOt|)EOV}EZSx8S+Wlk%#N6cf=!>GZ#Syu~hm_1U8dSvJ?-9`nurH!8fA^7yZa!r!|j)l{5YmVuh-}zEAz?Mq~t20&uJqDp$v)jBup;UtjRC+CB$c@Y%WMZ0IT-o<*(W9NiPUq7Y0F@Auw{|1Xbat&RI>}S?^Bi+L%@g>mJ>MZf!;BtTtu9t?xaikw)x4GE-~0@VXnWBbZMsvJdiPFXP9O{--iKxM7NBC4s-XD^rV>-=i-Pq?<iIkP64!`n-@f~_<J|?dcTd6dncH?nHPlVANbV>C)C-!eyG3zfAg-!)O#(+Y$@yJ57a%SK=KG@P^6I{o%OkIx*kw)Za5gU`Ucm;lY2MI>m5=Ke8ItvK+e0Mx0se9aNPb_6qKyu#2X|d9pK0lyo%+r#Mc|#Jb$i%wx{^Aium`^<dA#njakmdv&s82qhT05Bm3&p934*61t{6RKhuVQ{#0JorrsPnLkOFr}$2RMfeq|u7=aDn8NstdRrmsH@l4X>(E@%uX(i72*o$kPjhrB9GEBX9@&B1(-1~PdWJ{K_hGF1VFA@dZlbii|<BxL}pV4EjA={c9B11Jo*%Ew9=6tjPc2#yp%4?8SRM!Up4a51c&IQrt>R6<V0Dxw0BseNtAr{J`t`>Q|{MOQr{Hrldno6AW8i<9^#p}mpN;)`(-vLTe9ibcfd1S<Qd8#-ycqK*2w-<v>H4@|P4lP2hB;w=^71cTypi#YEYwdMS%BL$Y2+{b4g$ev4r*$+4~#L*?}3b$=HV=r-z;JF=w757iB%q#L<2^vO3ql(*mcZ>HcL5y^Id6e96tQ8{3g>KjAFW%#r0KZu)<_He87V$a!cGpmU@OpT^anQ(?QjJ@LGz#Un<G$2z*t^n(>9w-N!7=285DpD<Qq<ZRP~K;qKgJBK&E6~^m7#)w;{}j;?HIEY5SMX=66SlDIL`;LPgsBaJgn56sm}4uh;VJjEG@c4DO@s{!6y_^rr_4?+-z<ebqYwz^;!1e<Gj?|OO5@59lxh-naw`{NTvb-o(2IN07>1t7smLVxzkV5=A*9*Herr=k{1E}Zb_01j${D>FF`OVJKzAfs@e2lmkQH&sIj)wTx!(u<$ko{dYdY9#x(X9!Ao(xq?OqUKHeh?Z`2<E%-tBwLwIHuXceM1<toi}1;+acnneb-`ya-3jpfHM!-VSih&kd5_F7!D-=QciuoAL?vIRCf(zsim)r6B0AI*#p)tYWPY-sqQBy=rF8Cqn_et~5aNN~N#6CDttnP%Tf?71t!V&TFNX7j@yBl(d;%S@bRh%88~Qups^YWp6$#C+AZ1x%uhqK2HH!#xQ0vlc!8PjcQTcb7?G!&6KmcMIlB5Gfjvo*Lw$|6gcdTm#^Q(L_`BHg}(_C8yjvFMSR1=^7ESN5s3><t}(B_Eu~nK*PDegJdqe0qf@^9a)2Fjg!0%H9ou8%}Q6@q1x4peU;2@<P-^R<_5|CK|n|tE>9dcAqp~3oGL6)oLXUuQ;?hU;&AvSXKus~am4O@g*XOju&j3&TJ9|M8XrlK98l0zWOH%qkb?eF14>ku7o;~q*SPOedX!9#54S7dYU>dvkQH?*O*<!?Re_`B7q9inJ!(PEKe)Ob@u(<V@myo>+Y7)h^YvIC@HWe5TR+|6ZShg_Hq}a;Q$tDLhEZ;K`J&VEqUP%1ZCg=DjK+!nzu!FqOTZGbbt@U52ahK2cJdgc+e~T!k3QVZLR*VFM8(B54-9UvlGY2^17u<Db-x4q0OG>4G*F$C%pC(?^R<QslQdK%_PVJD$^`dgXi;5=xCPdvr6A>@{=oxA)`rUdBL5_DZ)%PXCjxbTiD+^72jElNW4K<hUw72b<7$`KFZqv^Z9j&!j!qz|s5F=hyV}=W6A4V}vRUue)QA_;7*JvHe_v$x<+12tPTT^2?2GmcObekySyQBS0&b{dUVUmWC}DxKohZ|sgl99c*k+8~qK(rz(8W0;g<5%~X=$tB)-J<Qgq=&iD|7f)fX?wLIdAW}@!Sbcv1rS=pXOW-y9Ch2Ok7j7sg4j9hW;VF1Q|<Np}ez_jL$tvcu{n7gp+0#O47|!%kLYDu5ZpwDpZSeZc}gW;<U34T`HI!ryH%>6xmz|x|Kem8Ok7{n<LxJ&Fa215YR=PLmB_*l&tYHbd2D1y8a}##OW-vwnv<<J~pGQAUxDM_hz4hFs&Z{ZE~g2CYL5`a@|B2=l~77*y{O|;x4KEC6z#>r=sf=hX_g>_ecE*?LL-z2}f9gG4m-R&IsPjP}7^{v510)vIo|tv0aXX<N48~%1vpx)w<B?vT0m$^z7CMnelshdm)h_g}9=bqpBz-gQaBsOHg(qv%5Ud97?ro$GQ{xzv4C<d&_awKQ+Rxol3)e$^|hc+{i<Fg~-Pv@g6?{g!fCRdbYI{3xk1YHXuP)0gUX6B@<qUg=Xt>MnUwSlsX-dHb~xZGc|QEjs#(wkJOyODm=i2>zZM(M%@3>3n9dxUV;f#fJ&nlo$KQpNS`Zx;ToV&V!<?TC7LsNdw`e>F71ng?J=(v?&<GhZyf;aFN=5BMtfrz$v`H?!Gf9_y2=?78U#7NmT$B8brr5^#&43SB|RS!38k^XwjFOf=I16lh!3n0lz)2OHhejq8vN|x_>wg?ozN?_oc?&s<c}>5iS{35l=v7R{w4k?1#4{Vx%VFR!^y_h4r-RJ-U5}<BsxL+a5Cz&rQpxLJM*Nbezn(xzYdi_`0knvva?z}jLbS%B=IUvA$n2LJzfYE-}8!dj_{H|d&4BQBY!AfnAk;w#F2zi#Jq5};(48<ub(rj-HyV&>qD;`vDDWnY%R`LLgBpP!<P)QrzB+&Frh3XCWnZ+g5#+>m64yW)a8+#^g>r$XT^E_g$)Oe47dnN147t7+wh8KIC#9@g83-M9}Z)EIONX|N6B(^zx@%CJ2-dT%*x~Vt2pL|PDGpmw%9JV*gG(0q!Y^HC{qxoySpA0-RDbaW-|nBCH;9?j6#ru)cbV+;o*;?F15F4#7Y|i5`<S7j-=Jq0V*rF^Upo{?$~U$q&$_9FeoaUUAOWEHCteI7rO61x%Hc9Pe>60ujfT~6yo=c45>rVU8dH%r9ur`hcx@ArpXXpl_QA2_(-|GK?%1eSeeQm>P#e;0Vx4G1%iUm9o;0il1JD#caYAyk|IZGT3OZXG2b#&Fr<7gz;J+O)T~h>ec)u!Ez^6|=y$r7W)94)u=JtcV{c|~#+yO}u^m!2H)7YK9JacU0c;@$2^bU?GmZBPC3(B%5;3`go8DKyw&YzzhwwewzGre!w(5~+J2th|s1%V;JR~fOUBQ6=9y9%3-#77mU-9;V*md3lPlDKkXuWq{T+50FslJN`$WiJ@k#~$!0I5~vFlN)OLga1I?7??(4tvlvEa35#p&l!(#L7eRWQ@Db1xRBx&HG4EB}Hn%Rwve;_PV##Key_qd#U@gg2?vKZ+RehS#utw3`?GwKpXI<bco;t(oq|TC2ui<D?1375<N?(H)HBR;S`r8;mLHaa?Yb(Zs%}K4e*RxTxO{EQ!N>#Afpg`sCXU-yf6trhjMvuVZ}{k?0=-lyC-lzly8Pfp9aB`*OW*gvoIAC*&pQGSM6X#G>7K|u~P?Ci~X=?h0m(DK7fq=fJi2f=gXm6`(@v_VXr7^9B*T9REAx4tvOuX-VKsFe9f6Y0abW-ciPzx>s6*N79HPq^Qn3V(#5_snzh230Eb2P9&pvk_3{GVU)+Jb>vI5Z1)C4S1<tMPDzE1yxRa(92efNGVPBlAvW_~<Rz&BUYc!j|322r^rpLf{K+z@=qzfWmC_sE=>Zkg{1I%11F|l|=k1lZ3Cu>%?y+}maD~~A_YXd$~-<F^tm|=V=&Uy6L|In8dVDNe;3vvd1_@WGi5z%3X3{i}$JA-COiQi%Qn?1<GYU;kRXWwHu-(~+In75D<>WdVdN5gnG4#@BDrv1qT!Eo?a28rt{bc|a0wqc<1>L3PA&vb)Fr5G;do3^k|^F69YKbp=yEab`UNzEVh3j&bIvSI!=YRB7)@Lc&C=X%f2+Cp>Hdp){7IxOEZrplIqg4&cc)vz3HcaM}QFzW~bDeceiow|n)BrgkG+oKAPr7*LvP-t-sj#^kcZw}*hnVosZ=`@=}N?-Waa!@R(hgU*QX&_ZZ-zFL%(4m5Tf6?g9oAwfBG78fNI8~woL-#PaC6t?CaVpz%j*OqAQxqyZw~x`p)YVMcBi=5cM~OQF+~I|P^Q(r*g{^EP5w9em94WA`{>y`vaoFw2N2OR_L~-Pzw)zLaD+YJJc%`wkAy;Rk2x;sBXd5v~)0;6_mN&sW(7#976X1-XP=HW|kv%<-5&a#52VK+cltM%DGjfh%IiEAMzJpi^)Xd-q_>}~{w|KZ{=XPKWF`x(Y!P?!C$DaTCNa^+C=8~}{UHErv*8-}VZX*N2{uuC%(rD_C1@aclEL@Ah)el)2*6C=TG}?X3v`?BgPSlwUo`XK9hhVKOiR1RKzmMN{!<CWa@}%egz7TM-MgUdaKC#PFI{?*AKZvSRZS)=@|H9I?As5f8aTEl>x0p>fEvaL-;}-<gri&$*W)x2|xEjK2kDu}^*Yx2JJVgLBo3+&bQ9C(!`NWRA#sRw=)unDD-8M~@`+w9;xOM!`a^k%fhj#Pa<|a1#9ct@{AgwJ?qAlj+DNv7kVV`*2d^?2@OAgJ1b~yF(Ml{9N=@ewbiVxqg?{3<dSY_IRvxi+iQU33dk82*ZXlut$yC`ypF$77(mw31D-Fc8xUdeD**+Zm~6av1?z8tV6VEM0H(|U)dAlTQYzYEu%{)!&uV0icYQi+?iv%;$KY`So4$i4J(tS{TT`3fWg+Kfm0dLktt<5XDA+*9jfsm{@>Ies4z38()oo|*sNUdi$|t;ZV)yiahDsRFq7g4QIYo?Y<?3GAY=-g-Uj5aEou?d|!~8mr<K7HDDAdL`S2Y*lu${t6+jWfT8)E&PwkrAj6j0z0zTmvJ7LgEzQJLDw38Qbkv8%f6jDkOm3&%cXpCGonyvvwl%LSKxRo>rK%gH!^$<ggO*Zq<B2ud@ahYC_mFRL?9Mh2zA@=wX(!yEvibuVF1qbAeTnuobq`@oMwhebU|{HhP+lJvdK2KM*ah)A+Zz2=0#9aBN01+t}BW)kPkSZZ}^IOF9211yFI7kmmfQUFj1pYd3nXMtuRwsiKeuwWh)7is)Sg@kEq1^2c>0vKvpgjI?HTqKKN6geSc(@e8zrJWBv{gx}AA9QRUWAs(aD~xYN72#ZgX$`D%muBh3e@YmiZrUsHB!L=0oeFjUtKF$@cp%%C%%Lijhf?sN6jq&^91s=K!o{R51G&-Kn!7Ttr?J`Y1hUnbAXt-KUGm}aNxAm}w%HbUQ@FCA{cTYc6HGY-XaVq^YGvTv|$mZVp>nMf@UL7Y*At}MP2V`Ld3fl)BK*E5hp%UrBtBrb~T3`yrhRG#6GA@MzwsYs9<69{7|=Hx-X+~`zmqf<rV=#+2PXbH^zAO3IDY@)J!!T>;Y=#f%!n-kW@;oE#1Qp&J(k=)|_AbSlEvXq#_#L!Ljy{>mNu9bX`@CrFh(i1i5TxD(N8@bgc3yE#=7*y&0uZ0Z(=NY32^lA{ohIGWPL=)C{6Pv>6Ye6Pr@Hm%LxZE-h^3<6i(z0QcV!4%$>vAhDCkA}GmMza!>4mr=&HysDa{RszkADQLh_iFQy<G*>Ek0jI_hJ?B9Hb;3fP^-ue^Z!g+xsGp8aa0>yHLp^F4E}6BqBWMwkSC^?FM_uQi~X!ho@4*{;fZMmITC~bq!h8#)$A#^O;Fk0DG$v!x-@na6??Eo3df_bz!Rrg6t<S?Ja&(n<+`hSaT&!A=pnPv66g>maV_UavLfe`Y$pzC*g-(I2uqytoh>SJL>Kx9+Bikx|OB31UPEw#FJnDVB>(Rz#JslXvDS!Zs2I!K%VCy_#oT5?z8S=o8e=dpNNVgn^M?#DZ?5HZTj5iFE-K;Cswy>N>YXoyKz^~<%pavqw>U1!q)(ccS8RZ##ZQkBpcJzYGD>+jV?S=%C4K-^fL{_=D;SYL}%5pz-oogZ;A?17NQH8w_9}<Z%s4C&3CPnogjbqKr^=>Cuh;O&f4&is)M*xrS@J%LtQpD>pU0eRLwdvC&42HM9_F=QrdKBd~+mAF>TnT@VV)XJ0`1@kkBh%lC~9WkL5DSG86ePh$B0L{fl>lpk)QpebCj^C11+cJx1VB_D29ZqSPEU;`-|0uxUccUMnk&dibn7Hb%f2K8R@c?Tyucuh5Zh$%T?<c$c{`);S^x$T6EC+h2cOK$&x<0jmkd2wGp4(0PN`T6zX63sG5%dSul~it7*xE|-Gg*?(qGem7JK3)#!*%Eed7#FBv8#3>M5=Z)I@Vn)9@hFKh3usyn%^`GPng8!gQ$v!Kp{Sm!&b?d5WjjsV>GKL&a7z7^T;48?(anZ=ozRO!cv6$ICn(vFeXQA|*l}RG)KR5@+j)bUbtZ6_HCLhv>p4dsuCg1o%3=fA>O?$ldKlvXz8lb${f&2GS5P_BHu)iA8O2}PYt3bo|0e9${4%&1Nu~6*3jY?A748m%;0(V=I<g#84f(j;@>wmgZ<_%}HHf1aj9S=dIqKQh{HM9@(gDG!i&kfzDh74AyMQbw{A}k-EvSvi`t57Qj;J&podcIit&kSElmWqzbWk@6QLTt*JdCRq0a9nQ)D2LmJf`2=gfeZ8X>!6MBDZJGatQS{CjyX^e_WXH(Ip}n4$2b2DIm69-CPv!ELpltqW5y4#*-WBhF(814wU5c-UDP5aF+o@>5l!9ETjr$rIhfTx@tJKCu{PRY5fb+YC(65HJNFU$C^p_gwz%5n3TA>}>$Qnkze{YR8ya{0-R}&umsIW1h%e@uVxlS2-f3;1xxnu~m!qnO^jB8M(ZqFOCZTYB_6h$zV9QlxUk@jy|2BSPSdvFEWWGN1@?$&}NDB-B%tm;s7yRRR_?-N8BXEx&#h<{3)dGVxpf#49wqTbt?uv_$+ai`9_`I?~s_`muNg+l2%!*6azG@xtBClX=*;Wna#ox|GjUE6T#VY%N!9XxywR8ieO|=?V{&tGkZ#JIg{MW-Hb79@PRC85z0u{&-h-0TefL?v3fwm~eo6hW-s|Mo{m=p|q?jW{;%O9d{qRYsIY$8}59e<+;);jK4ud!dSSYgYH;0N9KZ*5B#5>Qq8H5l%$;==Xg@O!97GtXhZEZ3}L%`p+3R4j@1RRuuLkk-p)9X2IXRpe^z$(@Jn`O`N!c?2Vbt%G-h_rcKAfC^XR!QGw<yBx8tEDSKl5wtc;lwoH(HAVezIvMRvWPORw%ZLxmpJ|<ag>47!xBFe>NOy*EHWC2sN}XbSmBPqASIt|)?ZS=aZhc|cpUIn}HBKYd9T%Y9pI7!@IL@=Qs&tiP7HHO=Y;Wf;fYLPF#n=|Bl&r_#fbyAHSyagCRI!DgdaofgwJMy7S}9bk^{=c{!z2`>AM(y)4V)d5-9q%3Y<s8n7C?gD(K2Zy)lcqIKWcWW1rWlB3`wP@lY<?6NnY5H2EV9(hL4;^31HH~X?z-dm5j7G@w4v)@2DgqWbkrx4v0uN--KCrsPQ!wc))JU87V_pM0a^?iC28r=+4c)K$p=BOf{Rrbx7|T&ZH%z1Ac*DYcj_anRf-EyIR+kwKE#?lZ^A9r$Ko&tSkVpX`p~YWMmeD+e1nKufyX;sd{E7Ujl@U0_rDUO9sZ<v;eYU{I6WFtwEaJy3Q|RkBk$mdx${H1IKI_;4Fv$h43drYqp_30`2R!Bmrc+)lN#|{huGAxw|tc-EItu_e{NUI|2V^(Q#$Ak{V8-v{AKrko1rY?8#uz&qZPEVrBO#6i|NEN$@CJ;0mLIou>PdQ49ctLspQBA2HxY-<B~e;W}6NnpB0$#-J<c_0qL%=--f03}e%@`_${b{1~r;X2F#it8lE60Ld`i`|5W~ldTDx5@1wcGEm}gs}D4vpznIS;PP4G)uXUwXuq5jxymTqGs`oH#F3Ncm~u>4Qt$|zO{(jgPD7UDE?j()ydoEIV$Uky#`u{(y`*bKOKIjJI?%#<u~%<-5jY$I&Z8rip5CzXSRz4kvGP6UovZ7u?|%X-0is8tEzO@IbTX}4wQjua4Yk0F&S8!|5=Rc9gq29R9EDdSu<uH(k!LT9eA=Oax>vA|M;VgyoiqMn7AE(tK?-W?tqzpD#wzEi*Bv8+7$ynoMhN`Quz?DCheR`CuZP7#;xq7^Cz17wS{6|amjXD3cU*wqQh%}k2p}k+*JL|!*Q6FTnC!&HqG6-gqLp8z_>FAXvgOK*yT+&G+dt7nndmrK?ZD`4yE2QV9hGTeaK1<!CV~<#WR>jHh*ev^J(iR6vV(O@QYA;>S%}Y*ZRIfjmcy6CIybsW*_og1Mdx5-e`-*0wV9lwlW9Uxt6z2jVru+Z83U5zYU}l3Dwp`gGFA486NO;0B63T(QwJrBcaFzGa%UxUb)ZDmP0!^JT1L~dDiIY1$wh=Dn2Zmo0k%+N4}dNRgFu9}nLahhVUIUb<c5VT>n-psWmOQUPlABDmDU&LepTt!7Y>^4BWeTDGrgb#dhZ}0#BgG{w&j=HveDc{f$Q#^BS{rF;6%&MjlfH}dfvcMM?>NyOb+Ic#iiKIkbOas5yC<Q<>;BG@<-D}{Kly1yeSFD62~Nu!VjH9ZhvPPy=#X$UX=v7Pm`e)@K9QKfP$LXg4iYh;a1FJQXi~X6BU5)vDV1O7TpL1@yFt!E{IJp5gtnf%`;V!s>KFt4wh2J|6}Dwsjn}Jc%Po7SH11~?D86bEoBm1tbe#Ou5pTJ$OwmX!-iekZ6b8JY6ahlxNG5t2m)~P){~p|E*xH8Zu_9RDGK}Bc%$Tjnyqxu=nJk|jrz96)3X3m7UarGf@AjA;qLTt7i(z*5`CBlV;R!B1iE8CU0IoIG|pzpmVyR`Em?HN$t8B41@FvMmAbKaAg!b*yQNkM{z~5SBS7iS?3_8Znr488IU9(pLTwiV2D@46(B{#14JY?$j#(_H)Thns+yb`~C-z}QCyTHb=)EK*#be}?hC!5E;NHwYpT#Sth~xwK*>*cy57)oqy0yZm2Fk1F0vWK%G&ce)XQ?t5rHbw-R?FNopstL;uJc9e_2^=>V()L#>pO>Xe3`Ukaq8S^9eHstTp9mXWUcUyNXwOZ0UDeh<ZLiQ^U^{F-^8=;c?>$Uc5u=kUeTSED^?yU0>$iN^0sB2IH5Zakl)4sc9Vr0iUoi9y8%0>Q<ld$#)<%`)F>jYjwWroJ*G4m%7uY(<)LMEwo`5j;H7`ce*KY?VXGcTv0)P(*90m3byH8Wc;&JE<(Gv#_z$xPpZgv4si@ml7&Kj2<~%M&J~LUYe5RVKtJHffq7Vph>ykA0J_u}TP0f~;R7Uo%5rDmO0{9CKQD8<VK1W9RQP6@H<5cHJhb!8mpjJ|U!Nnv|TYCsACK~rcA@f8hqc(YVDq`_N&FdjmR5B9MGHC)<+yUlr8$`PsPJ-Y?Pcd#&Rv5D=^qdynro&Pv-hTNnJgTD-sifeEoehAH4O52&S?ix!0Z?z2)%JY_8TjwwHcvmfp=PW}%USHkF?7{CVfh;j5oTo7xnv2wD-b#};5(_7&u4QmO|e<z*}#@n=Ib+un6>2%ZI;lrzOU>oww`2bE>wsXOuKR!Alz6%=8!cXQ2{h`EYT_u@j9G9%X6)w|3do}!J4LEOj93?eD`^xVWQV|gBN0bOf(h($BQ2_CxwoSy`mOlU>`V^myQ2Lgm<_#m$U}m;8<=#@=E4{E?R#hufM$h1JbIA&<06+xdoSumsYrLY|%ebm(zn3l{!~gFOTVB1mGNgq|0UN^dlgEyegELiRFpSR|8?arr)Jjl3b#3W?`qjDF@?d9(lZGcxBqx6B_&4t`7H3(njyUmQ2LSMpNp^t6`qWdt?26;74pF$URtd>SPq;bRA!0KI-0E71+wB&=d5!K9GB7ZMi!@Z8nPPLS_0+q7M7_eCmD!y1Ak6kWCG2Dy>K_A(MmI{IY+ZhIAm=%t6vRPFcglcK<ivBHJ?!gorc;kOL-;4lekc)<_UeMEN~{x(}SccKy#Qm-YadF*~3;@Q5?h_%`;#g=!1l-Xt{#T~gw)CmdDzUXBNqt@*!X;~4ryu%6&_j(X3OXQ*6Ro*3lki(-rhZdcCs1>=cSwpozDx)X9(V-oLuD66r3KDt%v(rX7b$lur7I|f5GdIXv4FN?K-A@^hMnBZpLzIa~yRhSuVkfuez3zoZrfZ0oZ5}`DNnjo=e$v=4_NvaIt`jBsx{+hilxIP+`q@><c4sF0?RclJv;J+@Qv|*u#^zv=q49L!idoWYM_Mc^)U65AKBPErX0&$z#QX{>CD8%Azq22kxm3o4nGFs+C=(c^qhH-g1fGy_@{Q&iNi?%Q_;_t@{3*8>=Z7>-|B<Zsx2w=Vo4J|*z5}C^j+x!=htRA?}M-_)ny*X5%7tsFoZu(p(CV+GLh@qEc?jdc4!aPZ{A=fpfA?9$*o&3hxYsvncR>{A9tm&{GjqInUT;3P_;1ce*>Ci^R|LKCFP|uPCAf~p$v>yO9_ix3>A5Hm1Dg{#ST%n02enPFYFWYK*iuge|*;g@vqns7}0u8RU3qUCNG)>ssOUUP!FTRb<C<N*#SI$ya_tf3t@pLq*)zG}U__dwliYZFh{dpNjNXYs<14o~VLz2kQLAE?4qUhnJK|Nb5#9a*{`&IZCRA?l|ueAW^)$&*e&9?H$z6OgfxIX+^9h|NmFi-^5pYQpX6*G2c^!PDP({Y7RQxucz#^RPf<OLv*{%-_po2MlP9}+o?e;K(0L_Z9pese;~ki>U^6hf+3DTgAM0;0{}fBg5c{~WIZS(24?VQjnjU)YGT`V(6qvvTytWmk>XO@dAv5y*Wp$NwLzywkS<&E?X&&Ca+*mRGHX&XX~blX9D$rd4&n8zgF5MZ}*(EB$W>WowSFJp;Vau|ji`OVa^Y?02OCc(Mo2MgYJx9c1r@5K&nINRm@ps3lOcXIm;_hQa^m3|BMY<Cy~5_^m))@(GxNTHW|mcBffBZ#CTanuw?A$o<qj1&0nsZDO=Stj*vA{J$PW$p{f1&G8YM$G>@1LhS<hQ8N;|{*|7uOif)x{|Vtwg|*md;Ml4#uFQA@kVGXP5G=W$u%>|Zr3@7IO2d!qf{(ubVv)C*Wud_l;hQReIJYj*jXqt61ulz393VX~*Z<?`5H;Nr|A#;RQ6<-Gkmr%y7&-oEbvLDj!A$O4;{RrN3kL__Urlct8hJazM#EEyHUO*W1F8x%yt+F;<-MgeRY?1#EN*FdAr<h2`mFx+@cZ+nI1HZZS9Q|7^Ss&v0^u2`iRQawl&iI?hK$|bpC1ZH><s<kej<NJD*#JQ=8Vl#f%;kiY<xI!%_od8#Z65njz3WIH6LwQBz`Y`wiy7aQgEmwuP0BP(EK`txzFpIrgr-mfo!b61<y3las}fCOyk)}!++IA{^4U4#=M#oFM-vs#vWABh1TZjLecqp2=7QoS%dxh`M(y(mgRWX=*60p`<t#g`^~j=3Z|_-qXlL(&q`mpx}SUsEN((P*^Ud$^d*vPhndZgI)ox|{;8pY)z-GJl?iZ}pPb(Hh=LO4RbuK$Mz!wpoFjuRz{<KpoB1SzfUdoPE)Gbo*K^Ige$y9;Quj_l-1EzPC%~#IoRm<&^4<|ckUX@~4*UZ}-xiuN!90bM<Bzk;eVi-E<KZ=)E`rIOiy@Rzx(|1RnQ8kif^)j|@6}i~HnM8|qU2Lhwe{7qEVl5B16)G_s7P-#F!aRS4m0*)Y0y@wnfyv@I-Xlj5#l}Vq`c#;w18V0N1>dY$&`lwrku6Dd#7RIL@EkZ*bcx@UAn2EIGB~z^->(fGI@YFHo}L9<y=CqvJA?}G*u-NuVdKED9g@HsDp>Y(zLvEh#M6=v9O<|JVAld_(<MaZDWD0LE(=_n7$K~H=>MZ%bwP@(6cLWa8q0{^O2UUla3Szudhd;i##ExZ_bD4ma+1mvGz4P?W|tTOjVw%m}z-9K%z*`%#}yvW_z=slphrR5Da~slRFE(T5JSo`KaR}&g=!P&@y<He!(`YVphhPWh_Q2Zg$xYf!GnEJNtNz7OmjCxV3Kx*TkP9WQDw+`D6mF(G31g0;-ea(LDycZL@ckJfws!NbbDzPnNJPF|(+r%w{$g(*?xQA=e?49aYU_OS~Idn7p(Qv>v@5J@)FU%z-!#Hu0cRG%h*H|CcGJr&6L^WMeR|kiY?Xll}|3#v)K*o{-suZQVLFud?Ci>BL43Ip<mV_PQE?Z%l%HbZq`&aYG#~V?S@gnvYKAp?p22iwB}E05kuDEnV{iV@%{h>F_0x#VE*~>AzfUu$-~yvi6v4gZ-e3n_q4rkNgNq@q)9MY<5X(ATHur8vQg6mQIbmS>StXFPO_igqoooHo{(8K&GXbg=zW@b`MZDA0qz+GwOP}Ne~X?`<@JOu)yhmLVb46%QAOdIfksmb@!|hWTyb@F}9o-wG*4i4cqe9PSJk3tcY(<Bp>!id?ky4gU18f-S;xQY^jVlQU&||WMfLO3chQ_@2>pxpBh|<Hthcv%*CEgs+nC&iGMHb1GgZdRWIf1={x*I`VAhT7^sB3EOlfhuDWGPDpj1t4V7;=?hlJ{trgm8m-b<Mxd2Uc?6_QRxH(SSxxPCb=HQWYeo-`nlwExZVHdZ}#8EL?Dd1u=X0@6;_RmyiF3|^FljB%0xwya;UpL;e;QV$e66-}uiAJ(K$=b%*r3C@PMRWEoR2NvRtF$2gavysS0mcO>374F)%CQN3LfgDgkY{4%>yw^73<b9~e0+q))3$$H64@+HEy>MppB8O>T(59|(qLUZ6}uL%sC4uGMci-DWVbq{-{%$=yD?EtZ88TU8@?&9r5MKHh$S2ZnIB}uCS?U+W)Y+-c-deV{U5I#qikhO(_CNUfOT<9VENwzM4aG`F2I63BLL-UFD<l*v(uu((0o@2vM~)>ATe;($wGDWNj@^>9F<NgGQ;m;127jD;(`0MAhij*k<S*{VMzKEXpmo!<VKB_EVrt9>rOC5_ty!b08j5n7A^_kN=21oAVk}l*g5olA`DC8yz62zqpL*<oUkr_{?$Wc&eU_)(vNaN%#CshF-5$vF+`b&F1NrwlP+7f7nXKmp$pzszLqw)mF!rSVNl{AM2T4xay@}=fL6h9N;nRea0?Nvr7SPQ+sXr|aPrKne0OmbFd9<4@CmI*saGk~zFH2sN<#0T8@JS3a^se4*&*$9m17oXO(1%50Am?5XcBga^>#w;lVYb5Ey~r9e|ZuVUKBT!#wK+KyD9pwP5+h>6oW6ebSR9f*PlBS`114223;A<F<ufA&x<`qeNp;;(gtm;Qgz#xPHY`fgU$6K4ehhZd51IIvc2Qo%d|~+aY(6`_t5!|z|G~sS=)SLk=D(pV~-N$8{!j9heJ&Bf3?y6ZYoyPjy*4(ZNNM{%F}v*QcFhmtGwKqktee9n0>Wr;4S!ip+!`l$a@w*i=ii9ed|nhcH@NLt2YL`5aM@X-eVNCFoo>O=TgpV=xSj_abG^w4G{*Yq989)d70+jge)iUTL+G<?u-`Av6Tv)Wv?FKJ{&pNtq8tN0OBhHLGosREUKN~g(~!zX#m?pSjwkY#Q7PDMG|P8v>4dHvZ}GIswyp$=eEIR6b-<7X|Mpa<ny9{I7ae!g;+#Lb~SNaRU1e`up@L#k>3Fa2G_(;{fXbM8~xZd1e$jrZgT)X_A@K1Umm+rSCmj|tl&Xu3dXI}FboRnYL~g>09>Et)_<Da^jOcj_L|k<orjDn_n5jj`Zu5yxc0qJC%oa_sP+o9v&yInr8eqb!`=!14*%UXC$LF#96(RDqNqdEwBG>pB=BgbuZQUFW+I;lX_Z}Mz%=6N_L@iK`-8PS)|X5B6Tuk)d|}7#6C7B3|DCc|O9Kgb+Y}>n=ojPf>GK|amB`f5AUpy{-5;q|X(B@~fO9^na*np_TfF~|c%YX#-e1PDpGI$hl%gaii}?bZP_|Y^fb&@C<C8ZosLo$TCJEcG)_BLIBl#IpTfytNq~2XaXF%WB=Yf^Fo?cGl@TukTW3cr4D+E|AV&(aHYA8n&pg#G?Gb`Dw+cy1LtKr4JNY_{jdkvxKNc~mX#m5wHeDC^=v3GpkTu1o94HU%`?gvNdfVhhswi5pfjb|W@d)(m{CMwom5w(KWm$3>3xY(+I?|zZ>Sif3%_2KI8y=ML0G|&DAlgc^W!_U_!Z{@GiE6t{$XfW9Ns|qT097g_%bKHZ=Kf*DigQ#JiJH%`b&j^Ju<lS!KPOP|bsOPbs0b+$&`}@&Xz)&|9VY#axx5RS&au@b(Y$D_Wt~sN|HlREMWKslx;FhH&5h;Q*=d;hOBr(cl=$vCL0?Gi7e&sH(ftMsOPb7cv8F1Y;NpJ#vP`@_3)4*ZsclYh~*SN`*pU`ds{Hmdqlj$%^BLSWb&>{M7+(ylXtgK|<6u<o#udkntW+yNi9iGoap_XYNvBO+U!8-HZ&}e$<&6Q3wA6XghZhT70M4<KwU|#`U1m^^ktDL&D3d1zrPD&Rq^A}&?+kZ(srf-VHk-(X^7D}K2KsvZ=B4*ylekmYPNx`F%pChFB>G!V`xc$^}!XCMTJJU&}2{y55O6xZDEV9HUyH`FWJipI10PWLE6#;vzW4@Th!1J_#8{o0-4R{U!EzAF(g8~}Fj9@K_ldA?@|LY_8Gv&CS{E$)q%T*JANmYEI{LD-8fC<joA5s3Yn!%jb=HARi%lDw&7C|;sX_NiS)>#BaopNfQ;%9#`!LCK<B^<BnXgnaC|0wMzov%-XKnscGhv}KnU4Sochj{$Y98Rxr5};8-C0hR#xg7C7;pd+I<F|(`1A)8$W#iAKzu&EPI+*HX!u|9(IkFj2Z6R#22dzSF90yRegu%Roz(NdXzCM8V-zTlRT@qA9IGvsT{=<b5oeuv}y$&8ppR=SyxpV)uxtb|GtVQwfOn~dTN<DKOjBK*YW(S52Z3OCg?Vz)dr*6p+xZ}gNt@uQjINa{W;eGdj%_nia#)s)sg3XH>Rs=+<D=%xc%tp(}<XPp*S3*ohoE-ZCCXjZ?_{PN!)Ei2AZuq_pB@uq6M`L4$u>VD^iERyiR?xIa3EA7>NZ|{}dUK3p2~NP-65q2R6?Fs&>oQ{aCN*fWB@>zoOa`%F$c2FA0cHcqqK_SMzNX>ZM2lio|1>C3ka~8k!cwdX_3G&Xlo=*4qd#?4dZwti4iG}kJeWU;g%$x1f~+{ZrZQ``!NYwbbOA!0i+##$ka@`1;Q&(gVrLF?yGhQUqeMECm>7sBnIwjSeS+y+i%w)8R}0!5#2st{JuIw4MlTMLzTu;!#(hcwUE19Ixv)e|;?wM)-WBg2pBNVhb`ZKviRmr=png{DJ#KT?K+u=yPkJXh)A0tewl>=WK$LN!p+WsUUXeLZkT?at9ngVEqfKn`wyP;z6kk95+=cD(7_~Y<nnBuwY;La0=OR0F^NZv8EhS@-1_KF2dZun)2k%8k%A;1&T(N}}RQl*d_f0*N^9e<&lxj%^(?1?kA!ZOMO@b}@0$Pe|w`T12;Q37M)fF%rtK1{?xQWq_MCHaybmxBIGFX7RuWbyd1;VoM4=TrdqBx~NFL%wfleKN3uBy?na*vmoQOQy@gT$E(ZJ)@s<eOnjmE!rqEsPI)xRE!-b~79(ol&aT^m;@7kG-V7+vSMHjT8T-)Z=<$-J1>Eaw~*m>h|O}wQzV!{<wn|A><`CqBtL%HU!l_pIivc5WLfb4ekYDKQ8k0ukrO1I81EnHKiqsH1Q!a;WVUNGbQSk0U_bSxb+-WU}-<`>8D=d3BrR$W=+mSsY8~Z11G(4Z?ZK?R=kL^QtD3}CQ^8%eFd6w`{Y59hoocJ74$$>3I>SoPyg|obz~@ZxUUXF%SJ2vn~&`Vi*6&Tnj|)WE92e#d|_;iHU)8|nblED-bqPpVU5b)9s+R`X>=HM9!PCG8gqj%ER#<uN1_FJb<tLk$tEra3DVgn4i0;BE;xRTxj_ehO7($_^So3FEh=Ktzdc|2nw0J<bqZMnjdNiTfU-a@tv6lb@u(T$s*UGse+QFtrBKo;ai@eKETaJP2kHb+#`JoyU`SRnla08GNUQ<z^pe*C`yZS2AF<B1Pv(Hqki%do_g~h?lsUJ@az-`xPdOI`s*O-Z(mmD1NfO;$_&JD@roz_cu9D&bbUuj5q=rvg{y{b{TqPu`VkX$=xhQMp#1S0|A-1`p02El98#9^R8;Lbd@$^C0OZiOu@<HspQoFJP9{2EvQD%~DJQp0R5ooX?RNj>Znp(~o-dy1B+MeVHNzpkk-ahaMjl}EBvYP~1j%C;<CoTGZXXQ#luGJ**A#8t?*-7p&V*N;VYR`f~h5gazG+U!$&vJN7y+KteW@>vq9DYl=iQK*@-EhwpRLPMvI~Chy2JbjWS$?EvTW{JRKdd3}8KTvUBFA>qF0W0a7@sg8e<zlJ*}$Nj^kC9NXITZ_s_D=ZB0Pw#$j5=S!qrCyJm-!#(U4cJ?V2IrZ-Zayk*9ESz2giF;nYY}7gVyWmYUwI8bnQTeb5RtsGylIZ5e0{v;sC5@viE0tchu1;>RQOewajLEI25LuwW+07nsXn2)mHN!>KAOrN!FiH7`p~x{?1D-oW6H_XW>8#-eI?5MozsAW(x_+2S1#Z}}e@S&8M<miHrAPwd7Cv2d^;N+=7q`i&9uu88Z&{{%HVE1tJ)Z7Ef248uZGVhKp#zlz+WsVy!L{wW}bkEz87#fA-k`QuSH=;vaao9iZiiQzV#(opszexa%}8%a%$ZFhF+P^1~iRN|uIk+crG&DK6BMuwY9W#Mn6A`$;Dtf~9NzTw-;zLY@;3Y$Ko;uU8TOTIJ~;s>anTH43Y!T&|X!8X7Q_ul{;ZQx)a+UEL<*qpAeD4j|f(sXE8v)I1w)Y1m18+!QKl>Y|CoS<k!l4+x%M6=|z!oS)OU3lqtzGinLWZcLj#1Tj@WomY$lKC);I%hx%dcx^1D&MBt{t;<EMFfRAKjn%$aO0sh+2;pcB(%ZVmdY4rqPvLP)Jalstow#k4_Q^&(w3DFeeCQgE&s<R+&U9I-k_>mhg^0#!k@zQJx$xNl%6nrQZq|VPn{GA9Y}E!NkhD7b<2G)#|VZZ?o?N_B_@P+KvD?e2&D`bsWiB4!tyyUNMd3gn9%8m9?Ts>&_e(k3~C}>@NO}52o&h=evBA<hG}0I(@h;zneI<O>z69=|2iObf#yr)<E<f&fFy!@XH7YZTynE-spfDMvC_cS#7yj_%&FkaL|vAEWXDYGcOk{l5fNHQh49#8J(f*+779aud*$C{>Um-IZJjEE#_`y04WU6aHtGL(q}BxQhjjQkHhI&2C1u|1j#MA5c>|o<&;lB(*F26l^O7=9tag9|weW_vpjkP=nW(<*Qy|FDA0#ZzNeqQ$H<5-KVWL}A80v~p!h8=hV$+tv;6+6(!?hZ8_&(?l0&^(u{G7te(uwoTxePNUH;9ZJrZb3gJk;!cUqvEs`Oa&eN{j`p3+Pn~kg9!I;PB@FC~?OTvmpSHFd%zO)lR~K(zbV8vIkUf(mtW-b$D*)mQozp-MlLuY;r1{U@X(M_R#vY3dsnBIHgjKHRB(K^DCgKli{#w-!S*1r5ovl)IN33JQoE#qOT|62?t%IXnYQ85hD8y6h}o(Rc0+zPSWhvc#0j(VCt8`@%y-nbkaOq<3?=(MELP!rK5X92r89#q{~@MwbNm`Ft-Hdmy~j}<0$Q^P6+ywPNFMqj&r#MU0_Mf;Nv!0j5%rBN+&K<koAN@UTRDCWS$au^r)pJmTI)2$a9unLj~&fl`f&}#zKpa0Ffbk=N8s@U4htjtfQ&!4JOvGIm}z$oLo4LY&)*B|ELJys^ZLpB50AvpEwN@9?chmJtk<KRfQ_DjttB!4=SzY!oRo0*SV;m3_Ocs;;{BUP4>XoN03<3qk}|EPPDE)cs57g&m+-L!y!<Ia%U#U(OdZl_r4-c3S0(Sb?7bs&Wo$z#{K?2AOH5_yDEk!MB~1VbG;#$$^WRaa`XUr>~x#5o>o1)6$->7v5_%PZ6viLR5PK!abPC>h4VKZt6t3eUO*svID4OBDFysEGRb6`P9y=$P3UH!d%7b;S^UkfyKt3ixhU-dV%jVC>YbR?O$Fvjroo1jrn-pdmjKvUJ2pw%A1a}Tmo;@Uu8c<Z%CJU<sK_l1JmBt(cU#j<B|bAMK{Lgh$!WIBY!nHWDKbpd-Ch{Fc>CAD$b&Gt3TLx)OYpEKDD*I?ZzElt6x2~x0-G<F8|Qj4C%eHU3byA}BH9h)qnhm2MQ$mf>_~$)3xUuc&iA~NmUmx7N|LI`1Pv7vVm~ml70v-I(**sP8=f-{%&Q@hqDmGCFoX7S%*n|N{A84<pYHAjz#L?;vd)>yv|vLuwvV%1=F(^iN-oVKmbjvLBbm^b2HinJLZx*MwacfZ1?ygCeE<us$P-txO$VS3E?b+|Qb(Y^Gyt@ry{>j@Vzm|99YfB$(+17iqKrz!bZLr1lS<TiiqpHh!7_z22Fa5y96*yNq19t-zXEIz55K#-@tU(U$Cpi_!JN@-8i3KYV@vY`P9H{IFPP>w^F*yuDe)Cq9Uz=}H7z~5+*~+oIhXP(lpb_{uKdbPT&<Pr6ezo~Oa-(@K^g#1&^*<|Tuq`VdL@O%)BK{%YdIWoGD9iM068CucE6brR6(2_)zD~G=BlEP2tryQ39&BG_ijb(!`k441K5V$=MtRrr*n>_Mr8{86<9>LG`-jdF6xqY8yL7#jK*vihw0b>%6Y91DKIR@?cIFA<BaMx&@n+{2E~-55V4nFTlS89{j`Xh`tCpT6HzNeV+OdIbjj<d{l)w3V4ezH|7D1@i~!pwCSm`?B$jQTuPpz1pdde+(PfB8!w4f2rz3(xT&ugVE}54M(Uo8X@i4vIZV$|e@`+%Y%S^PT0C)oMi7|Jov2F??&}vCG;g&prmztN;Et-yK!3jkwK#O!yj!u`W9c0#X3U2CKkD3nuO94kTFY;ot%f-S`CsBT7U_B&;UrCN7Uhmro+g8%uK-?GS%!FZscD^74wjGgrWEb7JH~zt_G{q`5u-tnjstwV)_iefk7<^xy(1I7NFXm)iF2QL9+TdPZOk_`>8-NVOo{h7jLXRjF&R0Z;e;3Pd`KfkC)eqyRL=bUQMAQW}M6dvKQRKV7J{1Eba8x<AM0|}oBj%voKL~58XuBJSXTN!2g-C%D7QBFXS!TM~f4j=_CJk#~&fR6bqBV|W#<28Ewr~u34>|T=$>3_gO8#NSv-jYW9Qa>Suh{V|D0QHnkzP0c8~&OpoePxumng$h*zdY<?W!S$Xjdyj=YVdCl_VnVJ}-&94HW^2)@;FJ8$T~LS|^oWkVpH9EflE;HtL~dC09`oDtxikCy1p`6gP-blbIR}4J{QoT)O&PEzk`MZRTzM*m2+pqsStd>G?jB9|K{C_dv3IVWJg-y(I!u%>((~^GAcQxhxh=y)Q~dm-+u&#8YZw&MXdyDRtsSRvyE$o82BU_D$FXb|L6uP}3?c$R3m>1<<a~(sFPnYd{uAGzBplG+?K+Pp1ct5y~We<8-vpqoj$=s&NFc=uZWBv3x18B^s8I2Lp<opbPgvk=qG^f2FLLMkdbFI5nY=9M5`>7&V79B#|_3Q@wS$3=rMo(BzCk@_G_vUw->e*<g%wGRsW_zm}=cd<Fi;UmL;ZvdM}T-ue{<2^C#t(WE%s4oD@hL35io3I#{X-C4WT@ht=qu$cm-j=wpC+K={@vZ3G$Bm+^g6j&n0(2ClsSEA=AfzU7piaafpBV)m$gb?kHC$NO_$w`VtMDuN{9wkp~FEHVgHNNCNqe_%mIkwfwhC2-uQzUfFR0nGc>F1K5JQFBmS=6H0)9xw1j*EHMTc+*QM&K5_q!e5?ojOiY>DvAz(B79xu#mWL{Ym?$M5NAuHz^sqAbP+i%|S{ovq#Gi?1(1BKGsI^5|DITpZ_hd2`>fQ!GXJIc{)G1D4$vA@Iv9v0@%^Xj*$!l)f@?3M2&u~;MHT~Iyw0e*_h`^g#<5o>1^y#;F5KxK&(UIADyxvOMcR@9m<3g>`_P47$E+F;6F#+#C1(7k@7+=m=)(4Mvg4)NX1RxG6e};>sf>42*j*dG`Im=ayMv9&T)mfU*1_o0lzr|6)|-^-A?_BU)0a<ny|W?57re3pdiK3L83yff3BV}?=yuu8=5VoIEaOoxLo)+gQA8o<i$r}dAIyJGroX!v>h%_Z^{0x9xjg<ZGs_05`H`L3mH?{BtSmkPbCSHI3y#jz3OGmRseoMhYk=dQp1=k^LEcqM<X+Q7Nj0qT`l1!vOh_rx6LdM@7k*<mq|>ImQlW!w6kQ~D^EQ3Ln7kd&3mW7@~6;mH<k&Rh4fg7hmfL-jA5;aPDOO5wji&gZ69RkB~_hvWkzrlM-JDj7z_uiz#E{vZETkSM3xVoY2+|S;7V_{9;jGaiABjNaXZ)ALenx<$pdBTdV#^iT))DKQ6ObHlA^@|`=v!}JE)X^9~y{;=uU>?5=7E5IR%f3)Ji+{DF#Nhd^N30yZ{|EdF#RSHFBqmJ}rKn)i|58;<)I`kYzTl-NjEDQ9>kl0Lse6Vc*zKvH52~TztW)se9k2UFV$lA^HLs1N-L|TG(yRiWKY45B}$spq8hCG!O$QNld!Yu03XIHt)oXm|;%%%alY$l9ebi)tGc81Z0qH5dj8hQ}dHS;q)toMKVwQ2W<qT9J+m#+i3(@jA~X4L;c1UlCTkeN9XD(|MvA4$SK7z(wO>ikz9*+#<ofy#fAb`d_u8!gtAs}Cva_=VC@J<wf}(JSbymJb9@EEHG6mEqd$=ii%#rpi4rD18s3y`vt4Il`8snvD|_I8QVu)^K=3?+2GccJ=xY-FA_k&jVV?un-BQ5?#Zp!y|NWbS)uU0yAW@6|_tXs<-k!^)@~}fMknRXwVtD51{Z$x3|60#CxLQTCxH3EI?;MIOt~F3wSv9JZm~QF=2fjGGBk-3PGKx5a;eA=)cma+VxalC;=@hNtM5_W3{~*k_9IxyH8nLY+;A<@GrC|Y)DT@xV6jt*c)^LpF$;h#i6yXP0dS`)Gtv`q?1jb*ws0ZSU*dZ5Z08h{WK8rB@O%5nm<3qEYc5gdOyG&FF#Q}}P*pXGVt3!?gFnBg2S^?Ni6-t8))WdfkUxy3jD&+{JKDzjt7r;S<LtVWEc&=;NL$XkT@CFPlfHhP=T&X6$D?sHO<4L^7BK{CUJq7>{U^2JyZ8eeg<Hl7JY|;t7t?Pg{M?rRO@rO=8I(R!4V+?#C)zGT~OElDr{Q4pcJm+nDCWHt*i4!U!vq1d?JVF?}J#wTr9K^P%4mr>F-2Jrr%7n)~8urO`dIFg+Aa`_%mY*F<X}AY5BGjKp26=-i<?nA50BR7^$;j(ENis}VoTGFGD4boa;Q;r(W#p&_j`Fpt2IVYaHgkke)x1{2O7hhevmKKXh*XG~3{MNmt|M-*g`{JbXWV4%z*mbZp7S0!gD|(opXhz@1CB}hE#~g5M%wlv-8c_BG$qCi?G+fucVrkOs5wWxrXd1dGx-;dYgC7oLlY#AB~Br80qHq(B=FKq;N$|`yZBPadsF@~_Hpe2Ka$OOl~Fj~30(#_!Y$Gj7TN|rFT{L@6tss7Z1vYKB1hnF6J)>$xkGA-iQ7~Xm`F$ym407Lw$ZW10H4~5xEr|=;>Rv<Cjrmvnbbf#ha-%!g`9RNZ8h4zhCgPZs-IHIg{`Iq{g_~s8xTBReZ+)9(-K%!JXeS)Gfv>dGU?#IStRx*qvZ)tqpX33)rphovr7@z3=WagQ1_%*wMsE=Es@#gH}o>mSN)R;VBbPoLIVfYa0#2kyv-AQC7T`W0XZuRW9~VFZS)?Y`d0h0IkWW$JtyAhQjvLt=t+evSnc&JmRdOh_1tBEn!FLS!jsJ#5EgjQ#;yhkG^7ZMR;W{vrVBt=hA!so90e_1vas|Top7nUwy%=N1vp8GE7~Tx<i;D%osSUi#<Ox4Osj28v?g_Z`ii-RfpQo9M{(_aR5M`CY5a?|`x)cKf25Mxz^?o5kQ%JbH~?jyd1C<<)SO{cFewp~_Smsr^@vC)%B1Xci>D{sq=Rcpi~AwByB1f#p_BB`o3h6cJb)L|3&jOrWIufH$6O0wmorX^Or&}I0%avI=SR}gLV>VK1AtvG^ypj++bZ}9g?|eu&20HTrHG!T2K|?4^mxNI1Uh18-i}pf25l@pkgC6!B-JDczXbLZU{mXlk@{TB3C*(4^WE#N$->L-4!T_H@{N38pai1?;so6gh~Z`GH%qIEBoMvW=fQK`&<XIP7fpCXnL|Nho1dy2Y~b}lDKZ~mV3YEdBYbAm&4LoVa3x-y2Au1{rVH#X5rnG5(nGu#olpXO3cmbtvdBU{l;Lr7ND3c%_Yf_C%`avK|7{b`Xuz3#R>Ka=v_uLMXkT~bKC4Uiwvl$$28JG!qQM*cIMyB}1h0j2!_3N+W<e%)EvuG1GAVZKo5x(t@yMNip{sCi^s@?}Q52*)q`0ObBt$<{DCC0zs#Hn=7`9nlMAvM<Lz_W0;349v2{8jy+IgpwFu1q`ce{<&*+KZuXEdW&$GxWx&@Q1^#}~%^a&OP}799mxy(5<<;b;V#=v`XLvqasI|6ue9vi2D8Bri6o7x)cT0a#_NFbA@aMyHA=<<!0-+2!uj_b75NfQ}_)I4w)Ya}n~Z%4ah4`R>EcUL+Nr(2lJ{y{U3`(BKfLdKxdG%A&DY?u8(=H-O$K_{aFaB?(8S7G72`r+`{5&f>k7IgybJMJTQ`XtpVoIynyv;RI{NNc*8OXIoFxjNTxep+aXc3pF{!qc`(i7KLe&Ft+eiZBk16Jha&D1rX7M(*8;TfdRZHi2QU6*U48D!+`9l+*is+bt_Z{f&2ySP^ep7NT5_`BzHC#)5OKLg>RK284y7nZ*6N?+q42(B@n9)n-WDoR@Mq|Fj@KNm9lM_{YS9AwNQp23!QKf)NBCeppVMve<fd#{Ap;)lx>8?K&tEJ1<JEi#uq^p!BAHWy`%6R)a^qI8N~Qd5tg1lD^BU$S>fM#Sao#I8ytAY<-vNhcN^L(&SduR#$c$kuhK(ey{1gCd{rI=N&pEf)IQt(Ki#q-(ur4u=^CBV@u0{|IRbqUsTewK*EXlnWvb%=>D(=iV27(w^4l-{bLhA`s%2=0ewr(-kd@g4^U$947rVR-RH-2#(GkF{TJw;*IOV>lNt}}yToZ{fRc6zjzZ6<)7WBHFX-tWnymNWLW0Q)0rKDpNMmCJUcxLgauYvBg(++AV+f3R7$Di}cDj^_f&P9Jf0B=Sit0hWk#?o!$G`Sm&9PysxumK3s54bCwQ^Y+7Ou$ox2^!br7|PFpqJ<uzA`qU0b<3Aiuh-w2s$~fMG#hGO*r>VfwQoOX&CgMZZvU_acMoee(Ji24WO#x@I+C!Y#YcG~kT3g9D<2d!(f@w~!ySVa8YN<=T)m$&IY+O}iCy986iWcXDg_xuxY{6tG8|I|fd7xwM(p%HegYw;pg;VCo7m5H;h09cW6%YN`lCTxAAJwR%d!8~I1nA)&P_N7;3MedkiO^xrr0TNX$8s$mPwo+8JFe2>2*X-&C%u|{kG%IqW%lU(ur>~O}Q#DfXh0*IL$GbmfVl41GoaRrASsYd(ohriKm4;bRC2a$Ye)o&lnKCigdpSNSLaigZh;+RQi2;D<XJ_;)!uLLXkBl2<$&9B)3DNz-_@evu9hA7b<Go89mV8W8m=xIM-j?^ZjNhXfEkFDnpY|QLtE3lg|BP4QTaZt7eRB4cyP+B}2nl5h+a`%%nK$3BQ{>Q8jL=Eaytcj4G0hUGcneLHm-p!jIBcm9l1Its$5JA!ztXNMCmE%3tcIWQ}vkZ33!Cd5bl>2?U!>R~kD=+yu^l0m!3?Z^j`1LszA}D+q{hD1o|HhQ8}P)_;1d9uNby_Zs}*z4rbob0=)*4p(01iL-EIx((=3Gwtp-YHu_RehfPmGF4wegS=`YH(yswu-yRaFt-mAnH3R<`X~_zlyMP>f$d_mB9eS5=m-*0ItdbGZo{5n`b#Vus)Z`!Be^k1jvEyQNiQ=M-pHhHAqT~pa#HevdLZe6WLbAbMq59k$jp?$!~oz5gCWqvS;fLD0UVFpMbPF{SYaLt>=<OubMM(?s8~>=)m!EC(O#e49}>ucu=pQ}ETGge@fc6nHlMA6=|V3}#?M}#miQ})1Zt_>-DT)78k(OZ9(R3}v(tU%{*#Z<eP^Lx!%uXMKSqe!=|zd{7;LwS>NSI1yaQ=h-fr(Ffjj>%6w0o1XU)xaG<3I#ITflgtq}ml3!~Na7R{*CTq+~fkhzMQ5sP?}Wh|dQw^5p7>#&KlYG!E~JAH}&YAY*G2zfQfBG8)Q%N6`XWemh4OGdSoiF<24H@8Q3;w0prwA%v>2UspIHKk?0+^%WRC&W`FEoPVg2?^?h5?uw5rOuR3bS>b;R<_t~*<BEF#!z+(vDDt!YY&1K8%N^Ayo+5!tNgKtX+!mt?5Wv|5}i9b`Q+6I!>rHCVmjioY&vo=)Wf!YhDWN*TC&mkgMLv+JxRiCJ24|l`5(E{9?j&;U<<myyF8>+&k%dlsu2eivY*ujx!_61m&W4+O%~PUd`7&}$=f$G(2U;k|9t(}6ufo(GL{|KCA0+0RKS2_bW4j{_kS^akT3wnx&5jA^80rUYKQ5?vz0@RR}}Q2s-oMabi1^A$qGua=xlv~Yl{3L!gt}`bHq@@fI~=sdGhXD`GLGN&AWpBr!IvnGxa!EdiYyU4{vtWuhOh9nV1tEF4E&dU=r2`OiCPtX0=M@M}PXrwu*JP^to?uH`Q~Lb2ftTv9{sN^-C^g?jAX4ONzCHSQ7sLz*dNq729z2RRDDc2(!UN)p+zq`N){*P)(b0uaT?R<=(ZR@*P}fvO1TEuR&sHdZkx1bdQ~cu;H{f2&KOjj2<b63DH)cf;P>nhbCe%LCn0)&(O)*QHFKzN7I?ZSbI?VhRPPf-CrJ*jsg8Nkpf}KI0m2DQKX4$Ds>lmEp&-4Wx+}}*b2j6h*|XO3DwZmdvAUe^$h%hzw0ISj8v>rW<9IJsn8TOGiUgQLs2!)L-Etk!X->Wt{n000Wl0H<Z~RDrkeMT1^Y}K9;VWLK^gmZ0GOb-<wr0RyOqV6aF@8k^GUC#+a)+V<Z$sqc<B<J42Gp|w7~$~tpY1@p#h{|s_vLc3wY;A4{@GfS=cqI6NElqz@A*|{UBjBK)S36tQOb1U;SdCE1AfvUJ-0FYgT_?&2?=B=Jv;u9}EZTTE(nfJwP$`9OVsRz9L;LS^b+aJ|KLgoWz)M8ZF_<T-ZZ?g_bm}Zq7nNsrV&l)9uLFptXGz7Fe6rzO{6^gF9Q$HZum(6^pTK5qr4^HPz}BP9az=Ct{6zgi#OzDz3Oo4d~aW2yc)(3Thzf3UXEob!hQ%OFCo|#EKCkp*<#MHwQV#@X-s*5xH`qD(Rj8)$bPwnf#+&Mcq837iW2??r7t)YgY=nY|?Vqt}5nX?Ke$#4zri)Fr1pg9;JWFK#8Kr)Tb2g`lxKPf*mAr76nf89bj<@WVepkhm*D57!}KBDwLaI55q|TQkG6s77RI5%%}yY1p!qouLmr)2oEx!O#eg;V95~cV-!JtEu^6M5n<i0)n*mJcFOB<vAl2cP)>s~5e`AEqi=o9j<IPZT${_ESxXQAMhB}uhQ!tcC*YjBf1QuXCP(3j<|>gN`6(WrJc~%KWuF4vZrzZI;Lyg>_UKP0{+`UvkcPtMH{ehn(_6gt?%y$&(xCm9QIC+>r-GVcrYGQfv+i^N!pH2iY4orvG_hTh4D4~74kI=WwGGcsjGMyktO{;|D{*qcwN~Ro3v8A4RlO6LZ)2Z>;mJiuB}8Kll-_)!AIan?G9xYHl|blX+_lN1GSm`DbF$z7IlTI<#Oh^uIx*>qWRUi1AS~6U!M4DQf$GJCg9&h%9&Qj+GVk$|I0}inBPQ5^&w;3t=JLvH_@5A53Qca3Y)iv2&vmhF5XoU&jIkhuYoIm*QV31;4Wh}NkvkIx{=D<br8RY=kpw?Tm+r780&No=a>i-;hGz9Xr@~h7u-{QvC%ZiHq(ualV{3^uqM3)++2#>H37Zd^5bc{pax&~es}g|>wP`*Wb6UcR$O|1(1w%WaM6)W<UwKQBmh4dGTNgp1XS3WIyZVJ5y&YOE(2u4E;}elu72kbmPq%@(!87r5>l_kQ<DF%kqnbeldD8#fyob&paL~QsQL1p1q(eDvjz>hK+(bvGg0!OI!j3cydV29sQ_4U)K~~3v0EQd0K(m_O>8cHGoqEH^8Pd#1P$znJ#B_*B2`4$YQiy2{>!)a`q(}Wc%J`95`_?fwug|m5L77kaJv*5gM%Os#$tt`tgfKL>+8u!um-554+wq$K_%Kkm?^bgXzSvWbsKiTBa0AGZ)a-UJ<E(ocJD$Y_4+lrFr7C099(bZ0W!}NgCmCdYVn>+hkw<Z&cb2fJLT>SND|5FmlhgQO<)LEMrJI`$7x-!3i9iw*+B|nRmZ(qWV7b-%V5W*lTW)yb9%i(dV0S2dfe3yr1ihQbvoBB<tP$fU5-7~*@Mm|s{^*b3%~PcR6weq*h5$7n*!bPKJ0inc*8Z2^wG%&oPF#icjtNfOx;T236gMO{&(V$~f$HT6yHpaj{N$YnIp<-A+ApeWg*0fqC_=vuTr5C$FI}#dl;g+8k8SPPkF6_T2%1k%QTwWM;(1mZ;xuIrUFS03^#GlVW7iS%4EcpXZ$nk-pQQ3wB60uL*cfr81{jA}+|vMj_dR{EYB2UvYOx}r+5G-m(-y_a1=w`bN{kBIGPT4xF7R26eE~{X3_4+<HOYg{W4vMDnjpQJ+I+)Ss|KXqA^Gk8_ESh+dE@=b*ys_1K;+=MF)pvPj0)GvCgD3nPN%#%q4wT>51>{jPeiI?9>{YoM{Ha(!-x}#+l3Rm^Se@Mmh$+bO>g3DyM~Ru(r{<u0yU`wcj`=vrJv-B+Y+M~X=Dwkfue<83J(q&g28n7ZjGj*ISV!+%!DbPG4r5SO^V_)FhNa6?JAZn!;B%Ouyz_0vpNO}bia6z6CrAj$D1*;s%dBbu&jGE(jmI+rFb$TULg>i7l?BV6wJ`z`kO!@Q@a%~Wvhq*k+7$3aDB-u@J?n7OSa64i}|EoLuE9d)~7-+cZl?zM1olVvpeUu6bSF;tw|kcFqYSt*nV_b)79w<pDW?AAD+0D?eew<EhMFeIpvS(m!|}_UKXhOH3y)3&o~Z3UQ2WXVR&N-R+ct@SP4xf;0v1O0<<_QjB;fkmeHQ|??A8aGYWkI75UwV@dA;}F!9WX323Od%ydP!+<MA)#!AYGDKgYJX`)7zTrs$jdl`wI-fI0*=l_x*VcNve8^vwkhMs$3TcUM9pLg+@hk`9uz!v4!a$VPRgrZFF_{H@N-YE+}&$E5(o8c4r6+ATsIaT8tH@E`OIo=>=8ps7+_Yx*6-VBz82Iy24VKiI?o|2;~BH}<4T$;p?;tU!-KD1@&hq8T|4w-1%pW1EMD_d%E${{fs5}gxj)u3wSREbvqGC(l>2LHRoz?ZC}f)5%kn9iAUEZueQw%EZfI92ES&`@`F#&Q<|ov?A@EW$NVhu%&wmrYo$h`s^!EHR9_b9L#Uej&UpPHs@wkM+5xIB$x@D#7YPvyh=yuy)=8#74Mgl1n&E=ufv!B>raJRhQIkN@~DVl+e}>m+kvVfL>vh_H+E!(lKMA29`Pp?*@Q=m(q~zLlu`1uU20aK|RXdRas4vwV!|D{>mZ>^rhgVq+Wc8toxJ_k0)gz-L80Bq*Q4SV*MN;L6zY7x1khm#ftBkRerdQa!V`|ysm*P?$!7l!ds9FS#eRBDL6n-r7_w1|0apjep^zlGQc~2U~sZS>@8Xirs;<+0|B(Lu)V7+;f%TYbNK^zPWJGDcHWc0+zVAiQ1qH6s#Hw=<nA>*#ViW7m(lNWRsI6c@G|h${jw$$Oo13drD|wZyeZ`M(7sQG{rC>pqP9b+0HI<-x{Jv729GFi!vxbsLQkF~I#RK!%`VjQBiZv$fa2}JjWL>^%hm5+wUmeiHIf4Ix_zhd{+I%The#P&08kaZCK!M!5EI0aoP$uNMf8MCdw?R}$+$3)zohP_G(fr@bg#{K(Pnm}?5nScru*2H&cn+V3P4wWws1V|JTBa(_y7)Oxo)vZGbQFt@J=tiWHl8JVST@6h%&Q_y@lnX^zn1|$0}IaaG?w-cM{SRhEp~Ta*38jaev9CgyU(*`W4ynfW$#^VS-7Bm8>`}d0V9=H}jSgs|L9C6Th@FfEBEbgWBT-46p`(_u$D07s=qZvH1}b92%279U)`jPDwzb2yBT2DyL~kMj%Os)Bykt01V(k2@;@O8hJqi6yXK%req7|A^<b!laVUOM?D<Q=Eh;<6=Uv$8eji0nPieFrARAx+FRaDZ~zFasxtu=1hE9L1iRn*?>+3#_m6SwKHj(1*Cm7umBO8RDBy$KI5Xi0Zp-d1MOW3q9YXi&%<P?2smu=b-#LH13!$p>wvhdoT|fWz^>z-QgG?2~kr|)MIaglG?sx33```atXNB%@+h2axceh;IU!8R8_O(CWgWX;(e#*4cPs_W+#kG6&*YK@xWdCd3*eHDH{LuNMbbGMdYCCVcyuH(I82v-0vCEf-S@%JPN?j=EY-0L!88YYAMWP(#9z$?A*}1uI-+~1V?p`;C%dYHPb7OZca=fAzHQ@W!;M2w^jKsyV_FX%N{LkGPvOesE-R%3`d&=&xDLa3L3?E$Hg`0_;s=m6m+F`#|*zb0i*LSlYTWSLK+9@N0z5Sp2Yul^s)^$W9QQU2EZmZfF@$~H6r|wr-M+qGAMo{ROI;IR{-b+r@T%fmh+Lk%p$BtF(%cM5IXIgEa=|wcrcRn7BJ7wLtZS!Vxm48?DA5%fqM6TT;hPAboHCM%f7e{`VwX$VKJqTx#!H)e#Y@facOIQ6p$lR_s8+X{sth%siJ5SfTn$GszH`gu0=5^ZIa{FRm3gPQ>P~APhR`-_I8@uMr&sEU%d!dGN4(<J3A3n&dtm}`tr|z1Y+R(7IWyz||r2Z6#FAml2^|(rQZVy|uZ%OeXrgZs4kXdeb$}3c5$K<kFu4pN>k@BO*1#$3Cov$miFNaKNm@o$6-B#z{=Dv;}Y+kpV<|{M!zUs>S{mKu!n|ssskD+Uh5FF&saCd#|m@-R${dN5L-iG^52n4M`vNgA3jsBSaE`Im_>0pcAL)`H7Y2mW9F1hWyySBaWoqOOKlW-9YKZc!SO?{RzD^lX{F05#cmps5``gcab&&aIqhRM=*aJ3sY_Fnpqwc*scE;#by0R|IrU;J{s@Q18xxm!A>uWD@DQE;R-ZnnL#ZBTGD<7IYHd%4G4<^7bj_AO-WJhMHza;+Q*n~P|s1szLO-PO$0pO-76c$XA~CWslz3JMc629BH{SBwj?JRON8i7h}xPj=$M;=q<HMxhv&hxH1@7+qL$!y-c=F<GH-;M%m(`d`~Hw`sGuf!wY}nml^fyZe3cEz^dstCb05=`QSVkDHYr?nEy5-a9tI<alDzzzvfMQ+l5=S>W13hfZDPRazx8aWS%)RynfH>jKTyyS$!nH`Leg`8D`^zbCAK-TL^kD=$|T{=bU!b?Y8AS>Ig^)`^RIt|`Cj>Vj=qm2FL%8WM5hw>j&?=BEoB8XDA<6+ZY~VP;<kg{=(@UMw~wHuA9+B*U^m?8cTWQ)<~l>2-IUkzo-tC@9h*7mzYqEu|P))=TAfmKvFTz44f~N+pVe<28zSTwH_}VrB#_R$vs;W@-{_6K$kW1j$fBDw)dyQcFwxgi;DciWm_mqNIQ&st}i3=M?HYUE9(mf@8BpCVe)Ti2`n`6)P}Hj1drQ0*B-Fv8t(WD~DU#XnkAVE(2xyk1=MUY<&;olabt>{(5s8eg8dBIx`BEhXRY@Xc%A=ny3ONdK@UCs6AS=pu3m-F7%H5wQkMTXZDBBZl5E=tQFGc+Pj{a9qfO(=Dc8+*>N{sP!O$zKspZ&hvSb3?$#P~c1SMZcMi;xrR+imX}JCR8<P9n!Lz*uod*WQX#>drJ3}Pk##VC^uB?QN0~Z<nK7kEcv1~Grlvoysi3}z#Fb0d0LBYb}K!Z_8IEW5Fm`VXgM?-;PW5Pg&C^DK0hJj8e^iF~Puj15ID6Yb-O=<4k<8E+I-G-Q5yLX;UCY5yHcJSXDzTqJy>SP$OQqjtEqLh#eN=24vSrV5A1$eB`r6Z+|#3dsv8ja>b0VsSZNEPQHSGH^m@_=MY$cY223j@O?mnG5zTx3kpU>0NnkEK+ujM&72M2Zp`Q&IF-%JWd3iTb8iGklr|b&}P+&L31}MlI;AG4ab77H`9H|3i%2!1k+@YYoe!5st3BL6{IDu9YMa4R}NoQD{ku=~&V#6%nO4QE_P41e>s=#Bv@~T$LojXyI@ikF7XjbD}D0%n-q{Rs{>cR*+Pwg9#1B02W+EY4}7sx5swsc3pum%Tq>VDbRY71t_AI(wH8nB|@{*MwP5?Z70X#$DB2kZKSHesxfi%w9yTjWon-+77#r>X6!9OqL#F@T3-R0K$5#gtTHU53<So39^6Ncgq&EpvO%aIe3HV4!UZEm3YbcQ;(U0$F;r{34fWa75i~2=A_)z(Qxz>76h$=+<#^zTbR)t>WT7^)Z7>hS#KeTO{hm2x%gp^Zor6o$^?TnFOnf@)t;bwr?48Y)*{)`*d=ce>Tu2$g;YZP!fYE?2fEfts4w{CXXs0V|&dK|#s?j=P1O^hdP<BL1qDY{?Cb!$g=u~Q1QZsc*|GD4{35!QGnz(V14+o!JC5enj>R37{sYLy1R!*zuS*QH`AF6=rUfqfEov5eEaN3wOsK=_W6|@44Rj@Xw)u0U((vD;jdSjF-m`no+(m;wEj!+P8m4aXr79_+d)QJriXh4yG!G@*5<A7Hs7-KA@j>Nm<R!x{`IWbXHEovnk7)&QO*qK6Y%u-GFj`$oYXBH{Y1N1<kwcH;-QMDKd6e+ddC6GxZ`ci12HfU|&ZKDI(c4Ia#1MVWlo|Q~z!oL_XV#HAHl@+TNJw;gls5QMLO&JH%%86>W6JE7f$+AdPW!dFSNO5r}WIkfd#ENK9pDUx{e3nzLAW+llb`dfC-UE}U2g`_=>4Mn^wIoDLf<(b!!eFp?s-~1I6R?|Cf16S(w?%MnXH8p4lXEOJZ-i2*0B3PDVh|u=KsFnt>B`iil9?UJcyT3VG8UA5>)X7&&MFKlLs1eFL<>b?U~oPc7805&ol%dtIJq7x7f9w6D=^OXa>Hh-xmCLAyV@2j^nKT;ZjhgQ{xd)8Zf>t}m*|)~ck|QT2P=^EIj4@feyqK7$;{g8806o|{d1=3b~oX2OZWCU=S<#oY+4Wq92gKF^5BHs6Kw`NU$RwJ_RZFA`D^FRa({K5HTX|qO`mNA(vGZe3UqN?Ii@bFV`=~JjS!i()kATgbc6DzL#0Wm=sb|D3NFQ658swo5LR$W61A%_YeC4i(!;S|zmH1D%e@CNs#c4V2kF5#tvF335<|Cxtm<a4!bsb>KD#u6an2$h8JF}RE~ns0lyj;Kuu00mka3ELODn09u|ktfvMm)oM3xjYRQ#l~{iu|yNer+gNwSA3dUUkq$77K(7a*c!t%rxIimXb?NX8FCwLlUGG7%n#yevStx6RHUn;6&{fU}YU`=pil%qs0n%jr7Ws%jNiBjqfzI5?t3fq$i+@O-F`fQSkzVg%%sG06gESUjE+Znnjwy==&XNR~_}0S;&&fCw}oBai@iJRa}>0YF%-$HiK!q9|%fovSVqFP2zo*p*BeWJb=g8y^ydSsV|nNt|ki9yB^CF`8T|F=I!JXtE#Esyv<+8-OxaU;wdQC4`2JjM@Vkt-OG8^RdLwWkYFjXspjfu({;Ml9*@#B5oj}CN*pUBCfTRBsoT8X(hF&@!p7`az$3_WpGU5k=QFw^=vt@mxC$Aupq=rLt^N3dV8tMr2=g;N{ZOn{-Imu)$LYq+>sfJ8ID~kr$tpr6{nWOz;UP5Ff6JyDB)lWEQb+FJ>LH3g-bce9Xa%uX}bF7d}-8Bb*-7xHP;sQ`|DNi)waDHBZmZ4894muv{9`dvwKaYGR7Dqlc)MjRFq?$2nPoP*z46Jk>TS$IVQE$8;Pvds#gI8C7(y6p5aq{sMWgM^r>1;8ac81*!nWbv>399Vx2NfuF}ar99dQ4Y^-4Qq@gsNPOdX)qV(YuP)K+tWD-iz#pwMCDwY(gz#botg@oqe9vhv2@%C*M0c-~-M16c><Up0e<`d;+v)MFufTkWSWC2FP14c>5;v;2pNfymo8tMpXJVam`8V?MOj>pOji{>#Qv05%&otT%{fZD42vFYJhqAF^=)}qJ4z`N=kiw$Z8UX?^WG%HG$CF9zqB*}U#k4<cA*}7&Gt0I?%`GLYpJfBQya%|c5V;gZpDXK-tWG55%F=hC~M<)uoezxi|;$@m^m1%Tnz=5StlCi@gEkHavEps(tdbVo1e*l6|0V>1_6*5jsf<RgW8Yzv{YU)jtYm}_G)FMR_IB~%P%Y@T`7RjQ(x-cw2#76|2yvUAhZt}>1#R3{F67jJzAyi@~TUHenQR=cWP!X=TTx(_J&EI}S{YO|*LqT!zxzI?67FkIkQ4VagI#YJ0h0bGygzKT5HCVbky`QM6X(mOroT~Vd&`i`$6_r|LRc!=P+^9>Mq=<}wFb1)Spk$kTtTjownm%J_5=(qs(h@5<X(HOxq6k_Mjl(u^6QN5&RaxxBDx?XC9#JSctvx{T5uv$2A(eP6or+k&$y`WH87>lOiOrIFxkMKO=rnNAOS441WXq_QY?enzRYD?FIT;&7gNXWQ5QH89Ef+!}ohg;UE|>4b+ub}}dX&6`KRq~U#(Ln4&5*Vw%?uG9b{A*lW~651<#M^KhEZ!{RP5TZcaM8oP#=3dRZz^!{!JXzLw$&l9KFDpi1A?|if9E34l*nq(pnS|(9|4HmVKE=!xN&kzKLp$bV5o+YzKxr(*&7GRc!+UViT358`YwqbVF(z%Ur37qHRSXX^LT^v#~H@%*bF6D`Z57BG&^85K*XOQJ`4&2M!pB6l=qR@p0D$3kbl`FbNoVbUJIF%Vgq`&;TNTF&PHUC59*>2$ZX}zg?!<sy2qn!J)xuP&{`IY*f%tG>;l=NgW45&ib70yM68V-><C<-LAIn|CZ3T@wRslS^sxi(|u5%+t%+;U7KH>d)QvPeAjjS(El6vGOu#~^VZK7sxEx|-<IJzf7a&O!{*TS-?urJ%WfZcJBQ!Dk74Tv+v9EC*L2&Vx0kNnGXJkW$ol`#{qpnY`kuRa>(^#~%ewpPtlJ)J?ws$!cgwsBl~q~!`@K7N<9>c!-_`wpu-Cn}x#z6jt~uzqvBT%a?>D#Y^S*P+4IhNwzx>#j{b?(EL)iYjZ~b{yRrht7AMD@tW#4bkpW_U%KM9Nq7N2Mm^?tLrryAvgu<O^Y?Y(u4QHNI5LW~O+wm6sU<W9`s{J**VcG~)NDi8(>JQbY@ngL8?R2(#v1)>Nku+k0MkUz#K7wBOE14>7#bYm0676r*Nu}mA{!!y?y0Ymcu0}dL1pn---WwL-pfFPPYRfh!*&Nb*R6C^MqK(P3+_*?UMfGAnZOgZ~$we}EVBrPCC2n3)52|zB$HvQ(D?VCox0M`%+^j8nb!@A5WPE4#$@_Hl;Dyc~;!?Rk99!xiu(blCwY$+kr;56dTb-7$tJ9Kn;s4}ld%R3ID1^HxrWxG~S)LJC!m0`sS%@rtskwgidW{>Rr!c?ysS!KXHtvo9|(ISO1=9=CTTc?5aU}AfBE|d#U9dqm5bF1=r;=rp?H^rgB<=V%Lz2RG_F14FRR1N1CH)XFq_I<jo_ag+S4=X4PUT#dWV<_{+{%_qf2pzxObqsases8Dqt~69CyS{qmMk<#LQr>;TYxk3#P$usjKIV4UQvRKCFUrKBnJRa~`l>>96@Y*Vc$+j3z=25v56E&lCszt#YV$kWOptPJ=AN$iCY48d${x9yzFS)pBf`AdNR)Gs!n&_DWRN#E-|1tls><9`e{7ZMHd_tl_*WUf*QbDTL7L8p6xod+j-B;oy$mj-G;F$c4i29B7PDTwl-qX`_%sqkIz_f-QdY1ulGKqxSyviXS?>Gh+H@t=q1xtJrf-=O;)(w|uT1pyqjb9kt(!ZfRJQ*kM_B+@DH95RM+i1}1%3miqqCO(Z@Oje?Dfl5_HZ(Rlm__T;QY9qLrmu)bJ5Avd_|!?9u7jXnX2n%=O;6vTPd@usHE0OQkwyQ001-qvp@hG9F&P9B8fnrhFKWs8#LkxQ;HA7)Ic#Dsell2h8ltlAQ%u37(fsJ0K_#E{OY}8awR2mE`e5Ma5ZWoO$Q#OqPbX}Q<@d|seD>ENT_FT0xQ+XRh)sPfuH90h`}(Sh>#JLWKp^SfSrvM_ggx|P9ELutxtjB4EIx*skeW;vA_y}J3MivZ*21O%2p(yV3m95(qfx|tqf1!W1jwPJ3O+IF+R~b0#EbjWt}nK3A@evh%D9Ax#_m>#fwsKJGO=k$Bd|A$kU|aSe1H&M}r9r@eIwar5xg-$34r`0My2C_WFkcMN{-kYohEbkytCYM{hD+sFsPMBQ)nWHm(=C>qGoXA+M;`U!fR>BsMU(^mqqL@TRAs_zt*tS4PXtT7-!p;PVLr1ym3i??EB34Tr2RUn|JhhAe&eu0qvpb3@LD2-9n60*jI2Qo)wbjaHq}5-9k3jS0nRX_s%<rVkU>S3*(&fn}^@49|90Du%9EYY7Ntz%p-uq%AT>91$gLLNXLHF^qVePuDahhzjaV{;p>-Eyh#_=lu;>FJs>R<xbap)<222acsgrbZ0;>h$X%53$HWW-;tc<-H`!jp&7RT#~&uyUvX(EX<o62*S1eJm$m*)buXO-dtu=fNrsjPU6Ve@1Q}NRB|iFo*6rWx3L2eE=<sgL8Y2t4ol#VL_I}k^Ous2XIlSrvDi<ivdD~o0uo2TWeZnn19pyc?{3bpJ2oZrwD%IG++@ClVDD>L_o|XYg_8f>L4dyUN*+hE|wt6~DjzDPQMyfsnLyU&%d{i0@&%tLX@@WQ4c`Lf!{;ki(fi~1}d8`cLEs!eLn{$}~MgJSimGF$T@pNKfDKBg1E<ClbdnAL@O!B;<H~^_;0b{XHcs0&61C_Tn{go1)iC)hyWhdo&O+|B?Uz66QO=bc3$u|F^sQ#M^DvcReLjrfcOdf0h%)#EGU||d8bIYTeA2wh<4Poe0+x3TbMGjbdE9=^Cjo5U7bb<tT8CzaAVo&GEWAVI;v(-_RpbdV8#jO3SwG-wYbl3xQ8e=gvy1K9eNv7xpx0%`49{c91x5S7XDnrXG0g%PF=?2d}m2<^Wb2X`}ex1m2L2ucLKr|_kIz%rf+~>PULB!}N^q>Q%)I#qJkrW$;g#-20>A>9AaAm&*znJWm{DrCU4#I^wiMM{*0tEiE8O5Gw#6*G3((Bh0e?XQkrk{u4!4sLiI-9)fT2CAH@EUb&<5O%19~S3bpyzn$5LH3wSxES{UNX8vKS<D*sN18%lJlkmke4E}`IN5TrGS+AJHOT<sD2m|8l%lS)Bi(RqQG@G2aQUkfnN;>!I9RCO-WIg9{}w?Q@8oUPCW$V$r*R30$cn-`wtZ;Z$85eKQ77zx$>bGsXzybXKJ`K=o$-h<01bNTQ`t7BYnj;Br5ovGOLcoUTEWAO4C3@7}N55h-RW0zYG5HLkt%TG<5Q2fo9Q#Lc72%h=#n~kYS#W>1TOwEeyTR@AQx$vhcfBlwvL^Vt<;FX4GnT3HgR4HY?D|z3_lIhvCEw!Oqh_Oz46>3iX6!H!zAHFu3w|8&I>M8ig^>ZD&hud)2&*qOcs;2+1i9JoTOnuDPaZ<^JNUL<>oT0IJOyj3FvLR7%r2r-r<=5Ns^FG(w9WZ<n&rU|9K~Anwn%$nxw6)r8nFlX3m`N>scF?UZyTSVOc@g#mM_QRo1ef^W6?HnGZw2Q1_o<)^i+N@=M&mj*|-Luy1XvC7(jl%GUA)Vq}k*+D088Es^>OSTMeq^!|rci!qqTMJ|?O<fk0vDI~!8<AE`xs>TIuxUk_bqPS%JHgjhZ0Bb5p(`%!01X>~9l_E2nnZEW#CZn%ngaG}UjN~U%1V-W&P1hTNsK|Tl24bc&&}aldY#avN*ENmGKdQew9G|`eic+wjH{j(87Ug5n#EvQNPHzQ5bJu+;V{nFBaWz|0_eFhfc|OtYD;c1&o>gYDN{Wx3W-*guRGni&67+TwvsG9hQE_nJljGV085A4-eaf}y4E9@m!0(CU!w6F(tH;RG_E{D*?%-YGPU(|29`+<UL?V>Ml+g>{q-30aa$&M*lNht5xqb%Cs4mzH}Pr>7c*8O3#xE+$lx!Qyt=jpfEW%c{CF=>aY2yG|FQ)iT-sq=$u}zdy&|C3b7Oa5Z&)453WS8tDd)?FFs0JMF>Zaqu;2AUOgQ^M2z@CnXy5!PVTh)9mnfs;QFa^vc{Xr7cAKBF@H@&`0n@9sEE>_KI`m#PG-q9#3P{x#E&0O4XX0*6>ftLOw*I>dC(KOobKNbO{}jT*o?*fa)HRMTW@ifL`BWm95i^w&YVolmQ{F{(4+M2}N^wnx<z;3iyg}f7qQss=VBpm*W%Vw`%)mez6}I#?g~-<g3XKG25;Xf(A7*@$#C%6ei}@-%5=q7e7EZ;7z!*jXzO)ShKz<w2XNYZZfo|qt6*`Nl#P2@L<_}9FbQtz$Qwf_9;5>cZ$v&VY5hzJZynXABnWsc$mk02|g0w4I<6nO$Z>Bhzg25`Xye_s!Wy}^jc*f#g6`*`O6gT3r{>4+AGdAAMJUx%-LbC_Bpiy?Z2`Y2l^-nV5o{{Zv#!vuWqx!W~E2)zL1l`e&;a;<N^2W0AuSb>8Z;#l?^B~SZMV2d|iB8wgk?2!(2rO73B8wG_qqVFsJsQKJAYKB47&XQPrwE|Viq*!t#89FJkE_vSA0P(-1Ylz&Zj$5#R_p!s5aN1(C4DAc1F0~6+=y7LV<Ul}1m=tAyEHq0a{Pj-Dty;X`_zpn?htOgfEZ<zP0`c@>+#4Jy#*}nvz6??<|iOh=<)v_NB+7eJ7spiCauDPZP24ioWh9&{S5;iEA`)j$MbX7=M6Ra4MjRm|J6-NFzK^tjHpQ|NPdK9V3-+*q@nriO-`TCFa8wHLEcnu>vV9~1MEe)*~8>!{(1!%wvB8U+Hc@2!Ce3cN-5SSG5Tc4#C;G17gM@037J1^Hw7BI21!}<yW2<(3|1!B-cX<v{neA6n*+5fDU{5+FgyXz0|;W{1M!T5O9*~x)hr9=C}tT1pqa^C0cIO;E>C#oB)CjA^jyrECrr0}F@%4PHG>Kf;(AeH<OS45>w|qn`M_&phOr^lU@sD>S9sr{dxR?tF2lK;`$20pgYkdfBFmd>KK3m@uwBz-+XAj}nk5o~RZDk@JDmRjv<7DI7_@8{Q+x@aFfUg@G=}2ggd*2U9i|!K>R}OtODr%(y-FLMA)r3Duy@zv6s$Pd*=d@73nL@?X{RVeN@hZ59-Y~pb<rUc<DBK8p3sAhdMXcN=rBn{09j-iVW2caGu2n1hGzpLP+^+}xg~3$)hg)ZOpQ%WGQI%y_-B@;8{u7Zx^4_=v}2XAEZ|$t<|+8jXUcwT64VZxOUJwJUGTtU!uORZqvFT=qQbS{WiqHK7(NNl+rMmU%s{cO8^BQRB;NEcW+8abkJ6z1akd!(9a6R&iJ4n=u|kf@8-F8m{FmtU*&O2fmdMl1xOAZfI(33^+mQ}C{3v2$TfPx4QwJ&jKK~bjBvPx<iW91fM;+#yulu<!lIC)xs*8?-=Aw&&YOFG16>`j&KTv+^Yd=Q>p3;kUhig@hsH=3L9YyMsSqrN9sLN>HfTsv7y_(&E#v3T`0tWF%(3^CIb)l#A^vD~ncj`=%A7=S50Bs5p*5eH>7byRGoiFOoalX9XGtBECEUU_<@D3-?wlO6+e)X`wFgKTbV}Rwc3ai|j^7s(enh#_F11S=Le;s02!ij8nV&L6-0Vz=rzs=Gr$N}Q;L%xQm^Akwpl%u3Dtw1^eE9p$O^VG0m0ncB&%}g|=_X&M$xEhk3w;u`r&z+bJp=kYFh+#PZL~OBiS#nF)+JzHB-9|Jw=Y?FD!eqTt9r<P_Q4;i$XyW2%tbi<K!psiB<A?bzx#1N%;}EG%|H4>?6zA6_!7@>UlcZJ6E-85IgCJ*!4bc)a3`wUgr5%U2c}|gmuG_s?XOe>puCK6&(GNUZLER35cEoJ8XP9Yjo>#)pQ~Np)fmnEUy<}mFG9(B(SzsJwY?#V{DGnx8@KWZobtdt<KrZOFfX>HnFW-sPYv>g`@%KRiMx!0E)~_gcv5qPeU8TO9Yut+f83}IaAB8WO<JPX^r}`1*v~h`+-}Q-kjL7e?!l00)x0Ymf*YD#=HKppVuc~sHW<JISRM?7kau+uivQS^~3I{p>hXDy>R9fjl)doqKc<Z6em23@WXRFB6Z`*eke-dmlvc~TD5SgaPCFE(;@V_C7S`0SI2}@i(z=2#KZ7@<Op{9F>=qBOkp+{N#j~?1x8@j+$fefQI0P%>C^q#Zeheq?47McLsx))XEJ>Wwp#E_iGii#GE^vybUNr?kBN1B0`<djASdCit#r#p>$JRhxQl@y|;s)gk|Z&Lr0^Zu(<=O|@MB!7g6<8edd(KwYm;8hG+-y2`%Km!tyBWeQ|_-Doz+0LI0+-yenB(Q-H<S35}!sC$=#{Ui)%Q^AB)U&rlV!3^<`QG0DNDYTR{dyuMf^(-+zg-Rp^WGxJ653t1hVddlDJ!W$l*VOMkX6V=)kXCrC7rDVN%IPOVL)~Qxh(_@P~&pOshw`!ct&i(2WgF6gC%Z^4WhXTovdB%yz1nPkG@3+sIay_oY2CF#XpY}@f0zgG~$1Ey8eplNDvrGb8W0q)b!C41mWzQbq9oU`D3_dVDPt+N9GT<^e^Iq{<NSloF9!5mlVY3HGTTgO|-6+bc9^z;e?!E?E)MF$N&PQs&=NQFa#1mqK#jT+9#dM+ic+=La2NjCyIFo2pM`|pKW8T_N`)`AWytcQ)$1Ru$Si?{I=rqwnNR8|5*b#4e~bvT33*QI|BunBRdD4*M)Zza{Uy{tON?V(!#d-+UAMZO1uRHnvDSGP*pE3mq}3&L9wJ%r@+o2@&St$^656s5syNx(7K@yU7s6Q*-9U(t?Y}X7`Jx35h!b00Xx!NPOP`taQ08flQ;3R6tX<BSRy+<$RjbD3IK142&q`59dCC51H9B74*6d4`vBsUub;Zz;W&uE0y+GWR?@g6sd^7dXU&RZsEU`RjP|%@+8NDNp#X%rgB+qlh>F<S^WqUyk@Yw+G;XQNd(W~kmI#1$ID}@SX~luJc!Ntl4H30$C(6lVDc}iBq)dCIo3V4iyU@JVCN9V|U>14r%<;7>+VCtY*q-I)iKOw{wCrgF3+kHOkaOBh-`CKb4f%tnXP`D}xBK!MCl&hHQ_!FM82&OM;j<-YyCph_rqz<$88jb1WjFgf++Z&8I`Uncie{F8Ds%Dp5nV2l%t?USMMw@SIZ1P$t>)r`<X0KhbIIJ4tl7Q8v$AG*W$LhF{uera0hfWs<xGId;nu23tc)S7f>68RJaN#uU2$3*Az3B>_UBMvz_G!6OmbJ?$-U!SbAj2PqK)JAklVrRM>A)F96!j=m-N#PMg5MMK$}GVXXm4Q?{m=($Os84ekD>@G*=|iv6#03*JHL4m^+vQVaB&pXGsa<3fn_EYag^Of^Y6h_Pan&t$h<G*E43g{1P&Xel*yxKPjupd7i<%j+SLUN=A83Vx%ez5u5E0WVvH0R5_I=(-{f3-!GFdHxnks5L_)S{Vhv7@@Jt&Zms|v(x_VB@+X<*MWCSBUYS%F$RNw{K;jSP5)iN6&G;uVcWxZ_ZVt3s_dVO<Z|_}pVbFlYj=JiZv)^cnl=84R5C&x_>-Wj6z!bX7H2S0{w)!Q=3;8s&DYW26SdR{j1VSe7K6y758NM6w^27_MX9^7?_invul)ZQGH;HT0xx?wJNOlNvH=KvvG8)O|M<ckf;_DCFn)_}^K%jMBQsYb5q_oir8rNLcmUn1l6vVl-Li)^7AQ<w|KcVI;!-Id<>n@Q9g!CcBA`tl0_4mqX*G37I2^@rDl4Mxz5LII{m5Iu*dJ4ut1BR-RB@WG}2@Rq#da6eNaQ&;6(|twll3eQEUthpVS?q<8#Qr#ac^1B}l~H*Y_$NI(516-d08$@mDz6UlKq<<h1FZ`51c#4p{@FgTUe4qQ%ni80Q`ufUylfWzcaz#P6^b|6*9G$}V?dYV9(RUT7l7$)$9q9OrS9=4^u1<9U+{ZLurS|iJ*OH^RLZ-sm+0Z={FLB{yGj|GlHsTxxh=lN0u*8870;j^J=Xqr7Sy(F^t0E-&wZB@X1+I~5Er9w0w8)_0F;>{EVa|y<mFU~Ka&>LJ<fYUunn*z4;(Gp!&M<axtY;~gTJJ%l?t<=l_Q8N@Gbsvq+zQpC8LG3;qD~VZVIyJFuS4{;-pgBC(c$O^b*fim`bkKPEQa_OwjMR6W2W~*#YDq@v27sBK?&WF15J~wsJ&CH%uHE=@xcwGQ>!#jF@sC_*y4}EU=xP_M_p!lhO8w7e_L!{JLmRc2i%YbJH9fw5~ID&Ns&at3K)rYA;W1in6<D!_)!nCqzLBvT$HfP(qqhb*Wq2yxLUmwJ2!$*L+cxOUn{Gx>q7xvrDYSp$U#Q!F^);NWM@6y9_oMBgT-AR)WLED`8HVTh%z$@0zzHQCp5}$DW%uRaK$pN+vdP$6MQ8Utxd+yQBYca^c_$@ny6`@i!7E{4)BSh@v^iORs>jjJ?6nndgLh8>fsL`i>+uBzD~p*g924hNUe~6<66=|I~NJr(!!JY~kQYxQjaT)YhG*uqW%H5pusBONk%=AMB1BFCOcyY@rZ%k<#6neM>0)nzjTK9w5XNB@oypv^h(BK#|!>P4(bbeU?~qVLidvndW^3*<oxn{mz(h=)vwt>P>4(n@gnasOTR(qQx>blHaSPZ+^7ie+%&N*AY%`zc~l`>`ZXhF4@N%EAY-w-i+~Y(7v!GMJJ^Mo*@}IFG0T&lD=!g4${x&NqHowFwg_dkQWB9g3sspvMses&Idt$No>N~<Mlg}Ud1_SDW7yJv-N`!ZiO%!P0JDM2oOG3oW0oNH=t+}toyAsU{_6}<R&$=g=*Sj5Fz}54+Dh#!(imJ9G8kH*CRb|r}q{rU8pRTP6)k@-Y!NM_%O|xq20<K=Z?s8-UPoqgi=C}W=d=r%Kv)|piBP*AS`Vgif>Ao(FE}KbI&Sp4_+L_urfdfNTpVrD=K9VzBJHcGRiIY2MU-15h%-uxk(sVGofoOEcm?2i}EZM4XR7$<1segT3{+#$DPiQMP`k*4>WM}dOT9xu>^sz5ZhFK;uhOgNv6-3H3o2P#AQC{Enk*wq+2f?_9vOlAg-9=rU}=DL<lFgdLofUKz^iv#ly0uVQU9(1_L2PHRXh`Ui0>+cQ-oOGwlhEV5-J|zs+<z2CZm6Y7$)DJ*^YEfvymeK53Vop5D?4v2{(04An|9Va@b_xRBHy>#{vj`EG4J<!9&ws7v@lDpbCIQpO^K(ebQCIW||;&LGJ=XX-OUz!1I-7+u3F4}l+8SvR@Y6qS(%%TS51TTv|pNtrpf8D1p$X!7$T;EgEhI}X-3{h)Kp12xV9S07F2%J0bUVh<>_ffY@Lu;#{MjOip~B3!YVPNXUC4i4oM@}ZsGErzM4M|0z~M~h}5A4~?W{c}wSc%^p&{XEOz&>D}^RG}EgXgOk16k}bQJ~ChQ>lgF3jYeQzbo&FJXN=fxNyi}EM%^g1xc-J^7bcu+`py}EY7B?JkdU47NA}*CzVil(c!@RHfV2%mB4Scim%m)-nUC)DsI<zL4>~EkdByuTg9%Z&fu4(6eZwRP!M?vua6^#Q3X^jbURFtAdX|20beiDv34~=Sf@ds>Tq73neCASq%KyNzf3|A5;k-8KwcOq>kJsj%^rNl+OZv6mqB(TZt2t~obMXs3hZ9IGb<u_NBa_XVGIjzvokUp;BY1kvulV)~2w`w0!!c7y>uh`48ZVkfK;0<_oIb-Vd4ZZo9Ep@2h<PhIcDpDXQ&5RW&X^kzG{?y2pcX{cdT^K*6u`Y^7r?_xQ5eeS3!OtZ<QE>wE4VmT^^3FFM(8j_ch2xAS1lgMrcV^ekjcm*!IjgIOluUShm|6{k&L%v!-!PvflsE~icNz?77Zd&U4y+*?v<JSEBHGCsTIJG1c)Lf)w1^5+9xR1mi>A%1RKWNoWHK11b0d7^%5g$7#211;<N4vg1tgVexg-S4AqY|1wC1P`UynK8N_JfPv^w7*gg!Lj3tQOz;ztP8x1APDp_`90^SPtGBY)Bc2#dQbi&^a94b$AldknKDgtE$H+iwdu7DwWEA3ZzVEXu_Vz_<uL8FEMwgyp0$o^YO&v(p}2f3@80Kg#>Yc1zGLx|qPPk_uL+tHl<6UPdp1cKlju+-F08)kKU7IS-4(AP6BB=up?i>om%@Qq&TZqW%xX|?pTz>qw90X{~2Jua6Rw{@zLYc*{bkYuTLGL^hk@;80}(&crUD4kz!n9j+$jd3~wkZJ9ADXu)83XB%2PXt(ek{@Sph<rB>JMyFgC_M972u{Qkvd`Z7g|*na=38e={MsyoUTYO?3OV>V)o*RZ@GcM~`FqBoxP6`}`j$i3DzVVo7-!Xrf}+jMyrB1OIP`OkQM_-M?<r(ZVu0Q>24tMmw^)oeEyi?s+>nmXDhNunb<7_d#$xhJgO2!v9~EN%f)GM!?Vc(iHDu&MnI;Bdf_Pqb^)AFUHDXZqwv1F+34)caXixQa(XWU7nBR@nGk^6K8*!2kr8~)8N>UUrc{SbdtHb+4aM2?bB_IGffk&^9ikl?)3Jq}PATdC0ILMbUR#8dQNA0-5ElZ~(7q-~KHbtH2h;JwT2fsE7b8bO85IlQtSbf<OV3Mi8Enx%INZ7ebIT!zw*M0+nnl@4|muQWgfo_FLtU>hUYfab1Ud1B`tAi$+?w(lQacFC8iWw&Mo?!wYAKf*;pMMT)cNi3GkJ=etfaJLh>d6Ub*$hA3ITleJ^i^jTE6xD~n(q-mSuYCjFA^GaLAG-OzSs@OF#j(<t>>PP4f!x`);PMn;tkF;Ke^I^A?q^4BmiFFk_o=OptT{!C8LB@u^Dd&J<a6}7J!b8T?0u{wW5Z?H9w5FbVY7Bh*&BldE`%oi@zEM`1xEtO>3C}xq^{;Dr6d@i+n8w*i(itC>6Zb5tDL1$g{s91Ez344sSdrm2jEH8gr6naT}IN+4bMi+PDQO#9;-1d|ps~P9nUVk=GP0mL?~UnhuV!b6F`~&baN6b=e7AoackbZZGl1PINho8blBZW8p3qhmJBkbLQc|A3izRn5#}QP`SFS#j4!(OQNY{m_zPVG#tCHRJ0WRLocqrjJLh17IheG+&y8IO2j!+oCER|?e&<F13K^4G0cHYWINaSdObt(fVKd8IMR;+TMzfqG1zsrAkV-&6ZSIU`a%gsgUcv?e-yp*Cqtg6LF6m}3tzO$JTUhND&c;({e&cVMD%3JimDvm(BEt3k7(Oju8{8dE>L{-?viy4ta}}A+#1os6h@gJ_3{J+mS{)Bkl3xK$xzwk2^jKQ`hX<L3v?2f^!(y6lZqFQaiC~0_rRvv!1_J4aVB9<-qSZAJutC#QW#O=WCT_D;ZkOK_&h@hLn0KXBF=bpas323bEw;P7?^ZL3&5R=-}q&-R&v%PUtIa*5|K|iVEvsy)Qk_Wc}MJy*{J610`c0a*H^q9a_7vFxJ037e^y6*p%(vTpIY)YdYJB5HI|JTK+lzNnMj9=IFtkhU}?)2+|0tpH8o*q6x>@Mnt^-GgIhls{D^(z*9zM%@Fh8c7MTN;#7Z=j7R$<)nR96HTPY6tMT>>Ko&nEL{Ti*V>PiNQz;(8c#@)fxgNJ?*5BH^lcmIOzdP8o%d&w!i+=jM!CcGe3qR8Z{eQQBvI%I#dC$XmDM$~S9X+fGbP<D;FIO^BJDi;)_4LW2_4&tnm&dSh4BN?)l5=PS7V+3+~2Fez(?fq*sEsv5}3?4Mmp*KL6l+;iW2V^|3kZ=cgNLE8M*)b52H0)lmd0mgZAv;p@W#T*-<m_5aDi7a<NFK6$B^HeHB{2}hJX3HI^BJ~xpfCXV6fBACP|>VBZnP~M*w<{JIqiYeqJGgK#Ve_|%wOK5MdFJP7t9EZ9^itcm54BaD?eg)?BBs1q)*;*9@w&OWQwCz2VV6+!j8A<mHwnw??bHW$5lQd>qqe1A5Pv{9ND~9m$HyNiu>#LT;4UI+VNJ@hXcR_6`~#8rtwCgvM+8ukXOP<HKvO06kx6hoxG~;i@Q#YH2YQldW0tqOkj4VThhrM4TljuWRMs*sa#Z%aM3+yihhgqrutKe3)fWrWsf1;5YzeCT!n6%M`F}@NbB&!W9`H4>a2-I-vVCa%PiC137k}e`cv3{6O?X64-+yTJ=|ky(ePYBi>2Zn3jUqiy@pi;@z@sH^?A4#IFD6vOjDxF5lF>W6veefelvo;6LJgQc3BiChGdqx2kr#OrPz!t>e8;d*hmkD3a{BwY%z%V9H`Ntqexb=1p^~dM3zN8WydNkAh3;0uL+mkPjF$Q`}x|`sm~`PVuzH<0a5`hQ#4c_C$QkA<nNB$WebR=a{R!T?k5(dvt*QX!&8|K)}UMQBK?ip!VU|nni43+gSm1d=gPux?FmY0MRyYRi`W$NsotQ))B$b73m^nB|85?9gNJ32D$IK1ljr75#Gs@bd~+C}cHT<uhEhmb6jij#I+ruUacOfagnSua-=e-b460p(Z^hVZ6jfs&hT^gMj4U#wsu%1Qb$7+OV;y^lfjeat*u2b86HNaJnFMfUh09VidU-iG6d(T+1r&HZ@KuCwRej;n;H>gdjfPoPgTk4aEwLDIKME6pD^7VVZ_k#UDToq7+|Im(hiP1jFszk`MreT@cgtQhkEk_aJGxszWkj=}qot(?t{oQB_W(^V5qGor0<EWn{~smO0<-u?MsTHJY!1L9gUyDp^bm}c6ku7u2Y@-PuWEljhID$FSL^RK5~9Fu!ZcVh?#d1rEE~_8khX++ZFgO~MXB%!%Kv~vA8Z~`6dmM%Nxo4J!X61>qv8p4$c%5`D}@8zRCU@g8grf&4NgWb1HV>$PFJIsrrJ*XBxs3HR2VfRT-<T4IG5HAGPB>0MF39j!N%|=aMV78_bhNowbTL(Rg;>Rue5-*+ks#tZkPJ&;XY4Z-I+!#XY=)f1S0%>k0b7>f*R6`w!lQun*0<bzDQHQp#y~fOK>oF;}{)4>EX^K60st-?$gm5w)`|Ml>9MNeWz$NGYR|w+pO&!YhvyeWbQ7uOs;KVoj@(e?YLNuty6PAEvLo`j{TgW?TJ>di-_;>NR(A1oRYC4w;u_1y!~OMIDxoYu|(?=o;eDp5WFpB&P9nL>$|W7r>lS%ckxAPtKj#wMmuBlIcYJpl_YvwifEnpaqUD;VMD_0PM6(&zraVjl^j19g2Y7{{xyb{)nfH=E}6bFaJU$hy~LsLG2E!+aLT<D1oV4Vn*p@h#-ZG9Hg5;FF8O0w_qX4GO-`z3@Os2a{~3gbo8Lw3E1jtYix2;{UFJ94v3o^20fpm@!yN0Z1}cts(g#t}+6J|_{2lcB9kn2iSkz)(6d?Qad7uXY<Cro|r2D}Xq0E?kF0B_vKbmB4NGokh>7kmv`H7XA1E-PPoL>@mUco~SA`lI-tYVCDyRNunE;HpLq^4HBV&zIs(|M^Ts0A57_w=iqe+H{4`bG)6h14m_zE{2$wsbv$x{>*z(gZjJGwdR>S}h#i1AevYj~!8i5G-;adauuOh}q}rr!B<o45*$ck+10i`=hJk?43b(PEdZm88p|uH@t^*pPEU-vJIgiAv+Z69E5|N-{r5LyA{g<A6JgbHuMsRnv(l|<H1dP&LdEY2&P&yMcWzb=gfZTIfJxG6@Jy9EmBBBhEl=_oyv$CDV|#ZiEs{fq)fhNPG*L)8Sqs>(vB-NZX}q4gQ>|wC8;7?ukuW>r}XrSRk*T5SXAZ1+7}^vl<-47uof@#kwD$Yo#TV5ha38#1+DgiECFIVz-yz*#9yTuG3lzsb&k_so=`^Gzbbrcecl*-tkgM&2Mo~V_VB9vhp<3i$6R~<z}?a6{^>rF!1h^L^n8n9Zy_hhqTb8;ZL0N@b?Ljh0?Q7fss7!BBADf(2`~pM3eT*gr9w7#g^Q+7i=^G28KAb`E714u3WmUjwdtddH@paRYEK#{mTqck$<#LYY&n8*Y*r^jMtAJ9`MgX(-Q*PvTM=?S2>OnJZy>IRVuyHSDb`PePA-6Sk70~AEXEkx#@GuOzac+F0z~<a6SnvhV6@U}-5MY&yGz^Y1-OZAtxwz9xkaKAN;wy=i~^?61w@oUhwpB808D~jff%dxWLj&gs}ZraMgVzaltf7ob5oKVc&45BGLiMLs0<cAb9d||?~(RWP6<&Y7M4nb<2A(E?q6|RWuVa|goNU|`E?0s!fnt<dPccJh*7|(#+_CL;LzYYPE}|$0d>SGj@=A!DeUpXD9=Bc@tmebM5mgoX>A$qI+bM_CFLuXMH&VhPL+(5HD|-dkOIvwpdPLtZ4H@o%({$0eHG4R{al_i4ga)jt^oJp2)o)}{=fM4+pY*Zh%+I7IcjE>W6QPl(f0cLD_^4izW(}OUQO};{#Gx(>IA}2+O2}8+(4CC9D`n-uJDr<2owrM@dWfC4N(rz>YcI;k*)LvzZ1^e!0Ao&IT_QR7$aLp_Q2+E&Mk{l@byO8=L)lxbc{uC&b9J{m|>Q401Q2Z!5P0jNh*WG`PQphuR@yBfk5i9j9Um&6<RknS4dW=CjEmS4uQBjPeo8T`+5sel=4Jf3L?JAFK8%7Uic8{>Q55|!?}R!-nYkfA^h4m>LL^#l6y1lTio&6fYWCCFc~sHegZj#h|lp5vB{Ok5X3vC4{6Y?*tLz7vvN>?!gnRmzdbZ?-mz(;t`0aY*~`-zV#9iPhvtmlbg<H50W_n{?SwWWc_38r6<p}Tw2KV(CyQz@%J*oCHd+uqbdVDkrF~$NKAK29G8dy^##vv{jPy0ucLKLBSvHnHQf8l9^;a_)2Fi1}-96+#MH+OCU<{Vj^L<#cFz&91Qi-S0FKSm#Gx6xjM}i}VDmk~zkLb)I6I#gWR%7VWxW$%}t%>H#WXnU><7?aQVuA$KfRi!iw2Zy+hMvWb_Vbz4z)Wc3zyVuGPpa%JC8bZAIKSXY)sgA2Di-i;I6*O`ZR9tuoN)lUup6OaW<QJmxHVXRYPR!43NQfmcBCT&CJ7sJ8A#*7rLEKIeGC-&(j)XE0mmbs!uWEs8@L;T3_zg{D@0rl0o%`FuT%F?<s-<Vd??ZxqJgiy{|MhB?dXO@Xr)S^n=i+w!}B$~$cA%<B8z)*2~sa5JbM828i^;B`LnVAZh{eWCxDL_^WKMI*1a_UA*nyII3CO}KU~FpDM*z5&_0b5l;WdQLvKd0Rk(?wSgJJxt%>H#7X{G#$#1NJ;OdUG=0B=OEg1H*#TY--k<vS>{HybwqC<lUzJohaK~ZILj$ka2o;GuU9MK`zkR(IzhK4;$430L=BaJTyRy7Go#R6dhUrZT}-`=fRtE(9EmVGZoc}H(&q2-WV?_PERTpSI^zbM|E%z{lmaeOb)`VpIQ(Sg6|S>Lsc;c%M{3NAWMJj+upqZU5HPS)HuJgj<ps>D`_tS*yI?aB5_1zSJt+Gc5l?5n{93q<s7U5gz{RKXW0St|@?8i#^Ri3}4kOqDxL3@{AzUJ}su%JW+|XK?+j7NMlDkZwxEVLV}BHrhIfoPs;{=2w65e3;GEHGhNmW<4*GF4P1(Wn_Io&iQOSxO{ZT1;#<49ZMqdSKAFg3B3g7m6m6?HOSeS5qtTmK*ddbX~Se-CN_6Hur-@J^kOLP=?76rJM$0sQtD|33b2PQRVgoatl#~&^g#J72Kr@#0Arx*Mjvc5WAI63i^JRjSj#&FD#Fa=B!fN(z>XOSv0@dFk@d9HLym0v!w0aE0%pGVDMa^hk7UDa)u}YHY^44PTi5Vd`h_YYR*1ld6FKkVE&N!FyPFGFSo(hYwLv?q`sEj4E-Va=*Q(Rap^#3Zw${gT7oJZ-?pV6@4*?Q~2&g5IEXWlqYp!K1eZpk7@GKOwVAorjAs$$}WjB3kS%B*KGA~Qa^yEo?DZGzP4fPW&`a@8Ht7H5_;M~ANi}}s1We|=TPxW1C^vcdO&*piYHuNM~*~!b#6qX5D%q0?$HJDz0<)qj>ps1@dasCVrV;{61KG1^DKHZ6&XmgqqVyH}duP*yWw{4~N>MzQ5<VMt6NoivRf)t8G{~{MwaSG(nqv{cOYfl+F$<Vj)qR7?xiq*#<TAllXIDTKibP#~cWsx2RL4)=eS-d-i{}<&Pr05}C8HgutkP)I#I`9@Di?kZt;l+Co(woGaHnQ9fM%szB!}70+bX~YOY^lD8^2A<~c#Ca}Xx3DYhs$_7@DZU57Rq?Dsv;2KN(A7#;CS6~Mt7wOE*(e+u-$C#d#2bqdu0~|Ou0m==c2pZH@1SLwTqTf+^iF6Fe5nU-9mxL;aeA|izFHFaLPhOWZ3X?3fj{Zbv;;guKM7fDju+J-tnMX*DYonX`2mA=T<m%K8b!zOvm+<tu0<l9oKuggk}s4uGQvvO=)n8CPw=Gn>{@cycIhYg7Z2m^emK}Y+AuMHo9i;zvL<UZg7T9jyH82K<)kp8Xa0}x7hD(ogm}yYF#}-781UNn)`3YB|`Cnw5q&p?Ml-mH`C_yBkctsII``OB*DU+gE8z!Wjl^KsdZNGf~QKbV51ZDxquW_G0v;5N<U{FLNw|NH4n)7VF1#!xp-o0^T$*YSUi^5paCNUiyy^<znFfibWJ+|$zrrV+cWK;Am;{?=}iHQFx)~er(qtfmvREIMb^gQ%TZMtgS&hAeJZ|pLN~TkgXdpu_%}pa(M_p!ESWzkDu!zEk1P5ZuyVLCw%vK>lgQ8!EGt}W;2$3Z_3+WyLjDJqYJ4vh5EhpYBq?Rv=J22282la9b+hS$16rbI)f&r8Xn}P;+i+|ETros&FMPysz)8T1SO`I>J4L|lEY;|E7Cpe?MHiB*{1Izzpz~|QP`I=Wo^7MW6>S*5&}fNXnYMJkBwFmJ0o>%FGDZ`|<2|>J%M+ODFnO&q+H4*TG||&nQ((0CZ4cGRT7M34cu8Pw#<?X9)AP64r2!Oou&iVT+^>C8JC@l0ecr%gxZ5gHiwHmn&Y<~+4KrPVy%C(1%8Z~G0IMH6enAy99eyVi=)?#@%X_`;4^Z3&Vc#&6lc@m2yrmvakq9=My%*fo#boMGBrwi-Ut|#KAE_Kv3yQbOQ74t6$Ueo;KqmULeNU}nyqdjCKnY4<o5i~ia$GeT8dUPy8nHyWvu#ut2XI&oNWi{-ho<WzZUq!-fgdndLWRmPB<WE?ev0@7E$;^M_BCD*xf(=+tP@&`2Ur0W4_6t5F~6qlFE`6`G-@KbP&}z^$ZgvFpB($(Rj{@(n+TC==&{pJDatrIEM*GzhtkYhtA1y-rZeJuQ#uL)B-s9<u#l2jD64A-G+T%c!|G?!cz2(K{bPBRa4^3TwGo`_z0)28C^&v>@&p@jU>U>eeRp`B4|9>tf%KAuOh{ppOE?D%Hz`(_3)q*N>XN_DcUF8FjO(09MmqFRQ25_Ya;+AkV{SByw3_PMX9Xc_#ves1ZFdo0ki^0413J+zqC;ZFL_zyB1LBWd`-^-KEC9bjixf6+14jvtGc?#H<}h9^mfAx%dY_t+;<<C#z8;bshTkkkN)Bt}B7t67u;!-%A%L92Td@W8PejY^*Vn;G4Ld4;yI7+Uu(5bLF%buBa3Q)tyZRc+&y83BI206895@;x0}I@LeO-0s)5_ME<_Jktv2^)9EP<pm{X3``oC6UHNoURyp5lmDXiB7)w-Nr&vt{sPK^JNwyc-WGz*HKO*WOPtvr+2(s3Sq)Zhty{%GT(U9(S1joZ}8c2QuGp=^p`QcHBRaogyA(9S~Z-LXzmJ{z;v;u4ZCyfJ~aqnGnN2;g?5XSDTbFgXvD)JH~IITc%?M+(Vzsl*1TwJXL5ooRUi73<_wiAKbL4>^n{VOF$2o)F-+O93aK8e>(dz>Lf3GMf~P2p>y;~cTQaQ)9vfSNU{dy3}1W*>(C4_b$P!$tD$|6A8mQnrH#}46Gaj&2?b59Pymm&tey0gLU>;M<`!*&@)f55H_?M5gcrEiv(+hv&;U5cf18h1<8;;%I)vzTQ8J7y^j+vZr+h52#tQMh+#nF)A>OUXvaa+WYy}GX@PNxxmGPi8e*#v3N?qIS@ht7jwwutl&1=FN@>y_!RRt}&PdrSqU7HdEj3x8;->CgRsQ1$kEn_h#l%eE)ivl-&HoX%)?o?j6+M?)VFR+PgE>ois74Qg@O>SZ1IR`2Sca6u`c5DJ1@FFaAF_+xjFeaIZUI@-&ab`_i%7U9tyH36jgDUCSW~L^qr=5bV=@~YIRlwdxrcUB87{@SMR}ABYmH_<T&6cFl;~Gk6i6j}Y3Rdq>s~Qso#xvgLih)|GV@nnC*YF&HWFlMskf#a#JYt5CMxUX%%Rg#&i99DAPqUdcuS^wK{v@=crEQ;Fnhm$D9RkD-)_8jGFG(MC4AXT;_C_!1dYSgXsiHMnp3G-{6^9a$3=F6T4VLP(6JX&h-aiMPKm6H3XKE5cP18hg-CcvTX)!{5Po(VO$rP=sU{a_Ru9c8Xr%SmOf2wG5MP3Zb+MaCQ?cpO&ZrN_RnM?aSM;M+erv}0N^|96a%a%3CDIJxG1?Ll}aP+LiCz6~-S$Scq6x=n_y5zE9rFXc8Ilwjv=_TG#t$v$#HFldt@6j=PW1RhLG#aL*O$hmu9sQc0iw!+*#ssZ7a>`I7saJv+3XPDbWyf6yg74xeZEdtVtu&rD%Lj$KT**wQlj7hyLV^f@-JL@O7@MSNQZ@eciiwJ1AD+_8dir!jt9*zq>r$N;EsalzcnhZP)(l5P(4tph2FKbBSx}SlMT5rj?FOMx^Yl!7dGvUVz+?9jpL6e=y!at71j0B)5US0#l_hB0<{foK$#!y3(=74ODWe9H4V>hrTA)qb@Y>ytK?FdBa~@DCwx?DI8vsG7qLz{N&?$yRI6z)i0^6i|tfQHml4XIj7yaW9M!W1Vh0l@E1&V9B4c`ym+lZgx1=a)}@L-J=0%F%J7WDE26)zk+2>Ds(?jJ`)e^jXAiG36SGHk%N-@tL?xiDU17oAOBQEUih-<f(QQ!<qbX>*ET2+`LAZ3-t2S*g?iyaaCW%@L;xi&0!5DCMcdFskFb7x%n`k6Dy2pN00HH0+E};v<(e4@F)#DV%H!p;S!0<wt$Miz-OV-zNFW?_a7zKKp|sY1oR-5w~=AjR>w{8G@P&jVO}t4$Uh{DSS`9(}dGpRqS_%Ey6gF55V-LWjn>Y$W|p0=Lr;1m}~c^zA9S{7KNcjZ-L@R973YHnW*nWF03}X4bi62OoNM1shc{ua_e6YOjf;RC`sItXj|Uk2;x<;m_5o67hK6!`x(vRnHvbADM7?BLjs)I<xjS1JYIsvH9BmM-pwuB<ChJj@6pRro~I$iJyD#MH6~4h-NEMxd#2mVCD2RtvkZJ?+SWgp3^o1F{CO6QEDx?&GW-X%G}N^`i32daI-c)mHN+F|xBCO2QfGho6&601k@5oyb&4|jTg1#e8@iZQe7z8Arg^@K;mf8Wk^_Z&rys<E2K6X`Pf1P$Z(b}T?NRq;fXt9!4=QRu{Y7v;ryw!)6`(a;F_ltV)B`WrS^rBBiWK3O=Oh*Zi|u}WBaR+oJZZy10|>>7cWz6z4m)~-o0M3&a2|rF&V)j??mD7SNTaoBPBYOGg72tV$~a!C?V9P}<O0vTOCkM>^c=l9M$EpvS0^AthNV_&5_%{EXn$eZCU2VZq3g0I0T7$C_*dQpRKT5L|M89i`~`!5CTuV0F2=AJEIy)yFPh_0Q$+!8lvsfg0np_@gH0WOK4ZhK%&nDHFEmBa)7F=UNA{^xXvUYr6(X|Xp$kE_53T_Y;;~A;#4UxPN4IuoB)#QG)Plk~@((C*8**U@WdCBv6s_!?53aEQtSwN~!O=7X8pRpcYUEMyi#Ql`Rc&Ky0o?{8o2<7pS#R~jixJc`_)H<`=Ks289MTlaY~lcD3o0(waF?VF(8G1mhOQ-;x+*d$Ht)@tH!E(TthO8m@CT5=K2v?QS>Y4SM(5E%_;fk}1ue#8ACs%{96JAan$DtKWn&1QM{iQuTHHI2yp^gl&wemUPDK}@xPGC{=`pQQ5_%<>8SU<lED{=I(~}24>;Pgdf1G&9qgY{rn?(HM0T7{<y+cbVOK1)irqtynCJq^FVuJ{Y4~@C`&l=$$VNX&QKjI)%o7lVF4~5S6!6Z9tV|n6BO)$`?Ax4dgQyvQ3=qyk_6X@67#6soT$0R+MJoN<YGm$DQAud&_iL67SiX|;{P>Zvq{JEjacbG#I{x(gkA8Cdu2P4v5t(u&lTw_5!ZKg45F9Sc&sVy{Of7e3H|0CU`F2?=WwVZR9y&t&AcgJ*pPx4)1pc@T11D=%}p}*H9fJzC3vDU1InsLBrw5yCaF8;zTBNQ!D)h0oZFh$Ac>Wf||iU|eHSMk*b)a}LBVp98;$GlY&gjPKrm^n(MgjWj>3ahZ^MRY<swxXm>#Q~703<rce<KAUyiXtFL9#Il=z-K5c-RH9nbVZvIMGA1lMO6=*NTlk%KQyL~wL^*M8xN)wI&#>$SaIi?Wf}mLdXtqi`NRZBkvFsw-UBnt#TeWy=V&9%CGh4IIy7?oSZ0p05a%uf2N#@*BJ&8nwpuGrlGu<Mp_yz0Qg(=U50lsDMHsG82gkao2EIRp4MSz7>!3t#{%6W;$MFT?f3Wa4*)!?rLsN7-K=>JJ?^I_aL50C|0cffvWIFHcy$f(qt8P-!v*BASF;xyuKRF1f4PDl~2;-8Kk!jYLRRJ_0nb-{|bilOuc5{?j&Y%h@zN;Vp!kD8Eg>=}=u?<mW<cBzym%mCcAiB-gI`Xv(1W{?IwHcX*2;o!QuEvK#8ANm%4*7S4i{fO?E9PE-6FKX`c&|#xsp7QeK8kiEv{Xw3X$knBgD}WMIQrt3w<xir(H*{(#z(P~+R@V2-9{<ts|7_0qF9zceaVl&Aq^1k9r{p}xW3H9n7({2ofZ5cnG7)W6<U(+gbI7p;%Sy~KysZnUmy&;J55U{Iq#>P;1ABv_)wxM<F@_}<&4ccGYfIXH_<l45TEE3+xl;QL7I+*F47pE<QL&s()pr}O;wdD{oHT~fJz=2c|(#zDIjo`Z|Ei=B{c;)8Hhr{X0teobJC~20+1&B1#oO@U^L^81LEhykkSq(TG*2^y`99)=&^Kc>fy_BtpqK9u&so1P&_F=ei6DYSBE4CZd|nJ`jHp02JK{{ItuGlz(Zr8c))DP3hLeqI$zrUW2k;MczjgD97;lD`@^)Sf7W2lY8Ru~&T`F)XF%tfQu3cv)QwP~6{t&Ox3t|7PUYS4o&KGL!1if9T%aG943hW_)Kk>XLT|c)Qi|AAjmR$N^$rDFqIweVnVjpLH5v#N42up#Q+t#<!4VjMW&DpEJ<bGwca!mb3V`U1a_y_Srt_G+%l&d9@QI0`SU(33l3@&!$GVB|0iJYcMTrleg1nvZJ5GQ)9eP*29qgLQ@%io#x1(s50iN%9>McGpqMHWO3-~(UqmPSsh-u5ga!nB2TIlh%L(ZI*Xbu)UiM!suDM7Vp-6ny%;P*DFs_xH4re~5QD?wtd@OO9ZBkz$V@9~)x_;rh%<w2z<jddif?}bi>vwi~?Nt;f+FBMIA5ME5wLTCYzDGVym$pp70{cswq1B)nhiSp}W0kvCbQQJYxo1%RlrpfjhV>Yir-L`?1hf?+cL8ML;2v%zm#15pkVVhuo*?gOPiO|JXftoHQ2g#=x*32~vJ<xLPR>POtK-?L6bnHn*33M@rl)g7fRy0{uN(6^A9Ht88sojWs&N2-&67_P?Alsx|s0HNFDi@?Tp>31|`z!8P#3mn)S=H|c(x5<td}w1X2{v*eD%63Z!zrfF_t#nCm|!Q(Fje9Mc;pFd|MrEHFM#~248I`U9>1QHW2Pp3Yg@4qXs4=;bQj~AI8FU_ykc2a#I_*|SBEKy0P-jrm;%-54$ZddYK50A%~44gap~m(#$XZ>ex%P1tCG;(;|itQR2_*#B|?5S?D@Z6PC;Wu0~#LUm6a6f)}%&9OFtrPs&-Y_gDCe@VfwS0PKE7Zu}whu9<N@cyB0QIT{wylZ~Wo=8!QyY!JgZki5x|#n+yHVmDFkSl<dBV^!=aCF-(+;^r{mjVqeddn?h~!99FJ1dph|!FXhIh=lID3$R7Vg*;2`UyWIzHO+hg$0~UWfux)~^peDg(ekn~6B6LR|UD@r&gtKP+LmMheeUqZZX#`+y`3E%N%&l@&{Ndkb`>g0Mk68JU|FHz%>h;Q8BcrFRjwK|3gIezmSS6*;A!xE0vY%Y%F-c+J4%l)SLn!;%Bz(U;Ict`y-j8QXkQyWm4JL}k0|KmQfIsM$)h;aDJt$?SIz98D_tV?(k1wgTe{Apiy|7L$sRlelhkLsQ&9rxE5t*8bvbqNPac(}*h{VS}8V{!~6$#c?054JlxKN4h%>B;3WuQ;W%!GgU+GBO9uyO<}DT7=8G=ue797k%naj-rqtE9uEGiwSZ4r*q=0ibD+YC+B-VNE6EcH$tF)29P?D0Q^~D1&3{ymx%X(QFqLnwmjjNpw`<vw><`IHlNUaV8ZL_ulW~YIiLy3bWt08P5<sn{XlI4_MN36~-;5JrLO9J<hM)%6P>FKD5tDdjA{meN?3^T7hOLw*9AHWK-R9$F;1pFf#h&$b8zIAoWW08yGJjf(S>gg}cK4p{Qw_9Kbz^Ay8;U^U}NkkBWBIW<@HHwFz@5-X+hIAc$?^$_H#|3UO=Yc#uW2;_W57slP`5<Q65a7EK((5DmE!-$b=Ik6dfenBbNoLK|)x8HF4Q0pU9W3n$Rt;d$LGy$FpV9xhq4^F`J`VDmB%(Bf!ZqRlA`q9@=ht1BMZ%VNNcQ3A&yB-V3}_GH6#E5oi&_L>rMn41W*iok6p?j9t@<4!7T(hc=$c8kKvC5=$lgHBr`U)Sg0CsreY0!OZ__p<0*Q2>*<XkoilO6YOx4O^|Xk@>rU#g+~Ke^6hW3hk4tBz7_DhBwCYu~X)#+<eGpqyzgfSMwJLu3Qr%EJ&Iul2uA$TW#2+qejW{<8yE6Vhxw->+1~uHC^J3dYm3{9bi)ETRkdabR8SdliX}GBqg(5-Uqr~%Q7xUIV@L=q#R+iUtYxoRC7391_O~M`>Eg(*oUHk#0X;x$QBw5ShAS7GU%$_V#m6Lv64XhcAV%sjTMJMH9K4i(?F!W8R*6F&??~O;KjwVgZ0!zH#vu#Dj2$axdfA{gExbi7R7gGxh-a2(lQ_NwKCpDSj1XO5SIc3OObnl9R-&Xe@?QWx5pf_RIwD){c2)}vlfIY8wA^dAR=RlifuY6QBg6EIJ8mtYD+W`HHCJlxW#kT-~>29W(N-8j)1<<<Y}u|rR2qc6<7DQv0sX_0EWN(_v}cV4Yj-nA!-+!$5>#A`nCrO1s<{cpBK6sVI=PLhKr?neU795T(g9iYQE3OKWZ59|814pn3)ohyeszSlF(~ch4yzye0kIw+n~gpsTBk0v2H%(sMiTPOILf!)4DyVVDT)g_EM5I!J$)TiMKG`NNKrF^V?`Lc3`{V@a?3~R3Je)<vT&|J^c143FeUD=g2k2^b+VbxPfiJAfn#O!#2c@kmfiYjX6#+y7#bXF<o#`H2DfFU||+R$m}XX4)-c0<{lj~n=O%(Df?xcO=6C!<H|3CjJ0|`)@=vH;4^!HDE!#e`4#r?gq|-ImMF>DXaJYN<+s>t+3W{~W|}R<;lnZOj=cy+<64K0=*cYebY%^APRj0$W8*{wOmAXWm{)-N?1vghT=V)>7S~=Z2dO+!QsiW5H<|+@-O%$K2x)AZ78=<OsXtb_Ynd_S*iJza(Bb}0OHy4Tr!Al@(vEHsBTE|*I;i4s<=a{?)2r(0ZUp#bvj!5q>LnyM)ROAq0LOYa3fcJ3z<di~q|?6ZR4z4A-&MR*%ND|>#-GWq=4K?=E!j86kSkXz8eMPb#ia6qky#+^jX;KAs5(D_3aGehg#n2&5gRmk3NoQOTP8j61^w#JnRdo{l+0Y{Y0*j;CH6yN#7pAZu<}GnkW=}ArOPnsl(LtQ5G%iCtD3kUKuWV-dGq1I9d1)-{Yu~<C2l`A9<%!nd3&jupgv|yZ18&Px(Ut0wG%58waO6FTseC;_%_k^e&67J3GuwI=Wj#*Joi!o(~Dm>Y(63H1=58P84BtRm4Rf_zcs~e{J1#CW^s1+$FGHHi8Q=^(O@*U_<RM)^Et?oSdfBIC(i<4uwLm@5WCmT*tYPTTm`F$!Jdu32+TkNw$P$rQqVvx%d=lYNT(9kRpe^X*7iskl+Fkt1vKsibhgu7sL<r$hGJq715ECs`dXabG-ham;o5-(9Ig#^;nDs-wc(qfVTg(#F0lECXI`hUul%4x_Uvp^%NozNDq1bhSD&UlPal6}m$(jk?$mOy%5AYQOP_c#K*3O?%bfypT^5)oYWGB`&pBX5Qt;=X)nfDY?Xt-Yx0S>a2lDa(iNR2*aWNoQm~b!HJ<RA*xmgFZ%C=t&(qkKNVk0mjDs*du+>g4Izw%m%d0A>_Oyy`I-`{Wq3o14}f8-aG7nMu%G3k1GbFj}#-z)Ozlx?L^7QElDy<ly3ngb*?x6SHSuDQ9?+;YalWWI4#u_J~+Wzoa}CqU)OzhP0VxO~G4k^W~vXF-8!WkxR1LHJ{Uks<g8CNE2WQUnL`VBDe`-&J}xDIDVE&q{$CZx-&?Yn;YeiS=>oB_d@7Zt%X=#VMn&fJ<Q|Z4YiPc*v=I{LDxYAHK8-Z^WsQs%qBk+2eE<8X$y0HA8t2C2t+%vT?u!a=ol3c`^CrqglEVnmIPKd1j`cawC80?lO0vbH5H3kug8c5=_kL@~CCb+-8%J7hH#j0}x@QZvcMp=sV!6`NW`e7ykmCW2fj(Ke!eq{Hc3qC5#>u9>mH&D(c_TUcXVmA-91m|4xs|<J)B4_{8>YyvuuCjlJK^E52=DNZCIn=jnB4{daw|J9IjjlzAV?q#sOa*LIMcr;5<=ZAYnHjalAa;0iq)fJ5Mfn>hL8AC#U5xn(9=lfQ&oBMKtDR&etRawZ<0`yOVGZL7H*D@)$TQf^Y4eJvyJSYP87R9H}gLpuU=kuAa$VNjrz!e@Rwo+pcF>i#-gtFX69o$~8Yp?G*CL9>AvKhkQ1n-n@5ew=6EEKb});c*k?@vCHozU(dLfW4kK56}o9%c?M3DAz)gfk7mRv~IHmJ{X3}=fH-0FTnO|xOf=Hj-WPvS*2lL(MA|D1gHCJ*`eo&KUJudVSJO0yq+=A-l_di_%QY7pKu!sUM}$+JB7g*aRli0Ly1K`^~H@<A{V_4V0gn@j?+;v%qGoDlyZ}dadY+9H8cYRKCu=3C<{9m?&DTwpMF29PC#$8D(pgK;&WEb>Zv3(Ga#d@cWAtWc)w!!q}LR*<B%wP^;1x%B@hP4xARFhhWj?bQPnCFe!Y-3yo;bUR=gwml?gVGu;~#J2%3ki_lpb&NWSWzb{Q}A&WGxyw91Pui_s+PyOBA@Qr_0~W+`J(x;Ee+51wDjLO|;Y>#UMfz7fA)aaS;J^G5i%iSm2zd8vs`eo#EOJp7mH7Fj{Ax~)v&32Xq}P_La2eAV4FS5;y^h6LqMo(B;g;%dXs+@rZ6<jr|#>%m8V-XuD9@%5MLPjQ^Ckb_N6d0;uAjUh1>^QIEW0$t1fT}wmKi~?6Gh{;W%xF|(gB5%|pZydv=x~IE67Y{#joK(DKCo@n}PxZ7F_<2}NnIcn)MhN0PKor0T6sJYCRg_58;mhyIt2#w0EWi^zw&RJ^heAAW;`vj7W+PR9dHJ93pFB!iC;M0-*sT+~f*-R$iQ0-t)_YU4VJ=tJLW;K+WVn-2JL#8n&GI|7T|#th{r;wama;O$e)gi(0x&LHlj{dULcZm0fGJpU+tY4_EkOpV#J)yzyx7XnV~VM^Mbx36IlqL6I;W!zb>p6>V>S7nGCR8iu^c$&Dyr)gW^9!>ZDTZ^@u>umhO`a#kw}qV^(bDDC!hfu1hC?A=OqZWYiIqj46553g=x6<y3~<97Jd-@iC1L9o8HV`OvrAb`jHhr;zctb6ueIN0AWMOhl~5n^l!UtrR(dt5`fp!K1WrE%!A>QHP}n{upx*ooeQjJ{zm6|j+AoSN|_9e5@a<(E1Ol)mbW|I203mh%^EL)Ha8$rta#Z9{3^KubNmFQG&^^od*f(_<;krRU)_f773K?(CLUI0%$Adm<r4q^MH9Nyc2+wv6@wl+m>~A0JDccR?fC??C*4yA;MTo}d0`|>Wv3@Um|OFmK;^^%k1yCM2Jdl8q(M><86%Sl+*$*2+@N~zOw@z1!OyWv;KZ^1Zw45L?t7?9dphLEU%PYv?}sBu%ImQSJCvYwIyv<QOohHHk6n@%XKai6p3#g*41f~WyMzsO8QL~em;F$i-Dtk|0mB0YA2qrJgd2c+H9NuXI@c$%p)?%0DRvw-^Q84~wV)R=CnsoNV<y7QL=7zz^Z;w6WkF_HhTAo@=KpS84Pb>GF;Qr?kYY_@*#_9)ktj5x2Ume5U5c6-A${U~;AC_}1UKf08xtv1(0-a00^JgU2~-1_;2&3n?vJ!x{7F=kdXHF1!N$fiV@R@|!9O6jNpk#;r+{kOUn4WH<NnZ4o-Dwc;Nk&5+_|ZAW+S4i<1kmNpkt}3X%(8+yE2<?ctfK~8ACB2kdHM=-FN+5Zc1Z3%i|OZNgG5HAvw+Tg=XUgD~d69r?}Mk=2lU^G2J2>(<m;Kf|E;RwGZ6qcvPBL(B6_w)wq-*2+f094CrklDv0sRg}u`~!S2OcI;z=FVrfP$lqfbi2*J&umCo-9x}=wrzylJhN(0ID`G}R8xPB0jFCP$S1Y17f8S;P$>i&G9MDkJP3-vW5xz!t8(pa-7z$NtU>8$;RHH2E@*2y3`Z=|bD!@7gl|9d5f3GTs5vI_fHBed}?REH=9swgib4q$``NBfq>XnvD3nZghx<Sp>fkOEL6WrdvP-p*0CJgODd$XTwEQBD=U0HWLT<U$o`G}-h8wu2;QpO&z>r%Vpzo-HEb#V*taZW8?;x}1l7VLgyJ0lY$M^|C8#cT~pU7oFi)O2>=w|4L9E5m4;fb;4%I<*=g36LxMu+irukrPh_!(~uO9ug9!=%mitsvc%Y)+lN8<pXv2`ut@>Q?0EyAIKJo>ZKzCbgHZ<WEDo<y&~_SW^zJE(>(`M9L=egXKfpyllRAMw^0~?T^!$~lZlQSz75Ib%R<_fw;c()smXD6~;m(a<Kuvt$y-iCg;ppzEgUT|(6aZ!ob7xCDf<;H}q?Hq`z8T&nJ4ifADPvABLM#kDmfdodrK-mXCLYEgx2;v#0&oc#-muF<c*IU=iR)8SIfj&yMZL<jKgM&AN<sSh^BbIqy;j8#mgF~MY_kX?6u~fPRTlH_MQyVj6=#;Op}n`xsfTa_V0?9B??u!R^DkqrsHSrTJP~X!TH4;#d%#Qm&6P+$q@2^V<Pl*a=d66O+RIgHQ6n<3>UXT$VDiO`!RJ?{KS?H%m)}-v^VF#*1X&#_gHDOiUADgPezmqvF;c|G0E)~1k*M0^**+ijWPXhZwCovr0;inT)YrZ=uD&$w#mI_sp+*Z}h4GY_9!t4XttFTGxB$uFFEv5L5~4(vH)hhLW=BXkvXWB4WE5#n$T0@-rRLu$@LO#|9D~qJt>IMITCi7`sk`mO<FtQGB=EH2EZaF|35*riI?eKJQpI>GYQGYomqNwU-X>wtdy1vktyq2}gUzV|8zn@dB@jT25>mKd!MA)RDD!b2PUoWmFswsUx)BZq^#1P=SU_PIQ^=oWkVf71O@NV*=Rw3<SjXHbWa7JmC-C)IhnX686E+-76<d@A2Pjjp_5fa$1xhWS)g(c>Neipf(719ClCy+T!3yXGzcX}cEuods{^wSjh}OAnP1k_j4gb^`)uwiqtYMVFPWh0-FNnT$@+d*VXx`3Hlp26QQ&NA(I17t1HPH?vUvCdkpjLRURR%xy#J(WMmax&dGe<iAgI;vwO<&gW1E<KeORCRKP|n=i9>9|wYX81wfhwku{R`4b;k20eE;A0YXe04Cv*@A<HkKvQ77dmtE{*}wO!H(=1i<gmsdrO@k%nE1Df|{o%+>hvNDxZ<GE7mFqMphjN+#RqIFOzrieZ(;^4Mx^<QT*8g5B_#33gu*g#}pN5*NdAAQrLXZ6cKka_Am>ke&Gz_{5-a5oVFaXR|LHll_+qDu&o;9|rNYv;ispe23YD$!{5l*+^c&HuL<29%gXngpwsZwKBV1tB~kVGET<Ks^uFKk%6J_2Wj(82#EA*M)0ekK#e_|qqe9TCD}s&H!8{(zrQMLWv)Hwi=|~sL0_e5<S{gF^yC|1^^7p=p$vQU_Ba+QHPMlBRG~@4D+(VIK3n19aW^}M;PxrEE^?0sOQ*gpld-H!k%C{IK-6%jTa9QWg7hweS4svEYRr_4*abVkTtcCUNd!70Xp82tetgtdj_l;WKSnBp>}m9h0D~uP<7n3A`gGg)Aqf~|oQBe7eP_Hm&E8<mHn7Bfp9C^jec@I!P8u!uK!pwF++aMtCW;veuKo@XUK_Hcg?IgW%RnWCvI^Ax(2Z>P=bMXf>As$;AU(q0AV{Z(xuvzyYKd3d!7!y-&6n2mJ}@!_hBqzLW=*RH^e?wsY7qi?*bWXUc!Ov#%FvoFsl<KIV^J0p!LXJYY7~M#YTU6kw^061t@pJ)wF%6A+Zu-WjyLxe(+OvfE-~SA&P#hgo$6SLoM8mFOljk>gXeRZzkDwH{N@X1aLa-BSU>w*aMDZ9Bej00_}Tg3D9>*TtsdYb;d+65%-;fd98kdG&v({QNxsM8LzIXv`2l(x1x8jE1!`WyTgJ>O+qHvcb&WfEanB`-POI(WKd?B2XT|+c3(Chy!5!Q%sPi}v;AVe}*Hckgg>kqzt4=3u^<K#z^-`P}mQLdwyfzZfaQ(|rUx9dm-d%S5XDWrmUH{a}SSA#moaktp*Yz2$TuMWe3zfODb**m_l9;|Tj)oCDPiOPngK#ES>vrW#7#EpI$O-O(CkMb!ya!rX4F@jkZHCC;00>qwJfH>tq)-96Ur)ubVeEU<OMo9OgJ1(;D0kEa0n^f&;6`r&v+X3EFS{H~%LR@Fpm*_x0}-bCh1TI^Z?U^(V1Lc#&1u82hw8#A@ht2l(RztbE`!O?b5;y{YS&sTk$a)eY<o*tp;zd4ZvO^k#H<f_$H+%dM(R?&=4CXz|NG%0yY72kbO45#CzO&oqy?E-T4SL^MD+f_hB3epNMoHVHr+mGn}udTwT)+2iRSsj`4q9NVPl-`7Vzs?HS(nZ<m@9kZ=>{C4|*4txis&`A|9(|7*{C3u2clon&{+frGhP93gGZrA@SBYdq*NFe|yTp<y&g!K{m(fz*tU^NHFsU91M?=X7OkUe~NJ|12ENKlcj;Qm&(nUg$_%q7xz9ljjMJK?hy?0E*=P0DIt-VOswdO@5j{=fClu6Vk0UkxI#ttQsMA-5P}takVt@86%Hl5cf3l`-&+)d6Bm5L83b1P3(HRq)RZl-#Zu{ngyz<JYsqO6x8U-??P3j^-&?%$GC>(JclPOLb%p7Ll%p=<#1`pF!eEeEL}+uu8yirnB{s5oPBQrBk>v*b<Q<&y)&Di(<NDr9p)v#u5jBaj*)K93-?7gW`S`EvOHo45nj}0)8+3iStG_2e;dCMp1T+~ohC%z`jOTGL%ElScrfc^1vEcdJv_#LlRiTsgPz}GQ8)7Ws={=l2)lUPjX+Jou8sIGophm<O{%o;oB8$c$w>pb4q7qR}jM|CXR#laF^g?>}C@NW9-`lD(+h;BH9iKr7zcZq#SF>}olOLJrro{%ZE3FT9eLp`Q3@o_9xULe%Ya-_+nF$IUbpc^RI-pkDPtR07I5<O|XhJEF>$xcAdAvNzBEQEw9YvzXV4rScd)lm3t3*y_O=h61bm~#l$Pu>EaLaM@InpQ_UT_iu3`<O~OL2f-SZng2T>hKUx6bs$inA!|zjPtcZf`6Ff;cIGGe*1?q?&P?p*Ok}w6!Yui<NvTOU}&Adx*uOctksxOEk+GU5kk+$#SNSd{*k-t~kr)nE&hFZMotKeWOF7IY?LUj|xW1uW4$1;bomAlLHOLjMtNGaM?4@@gYhU3R1ou852pk$1Dw(DUYuYNtuGS5VS>F7vQ!pBEVQ)aH0ie7Jrv{m&f~Y0BzQ^ImU^h5Y=^IV}k>P3y-oYjp&FkeYV80WDWI38z@KD;stg#z>paY>^D-@s#}4=B@VBC4*v)QepM+Xux%eI4SbbC!BLWs=|2ai;4-Ha4ueWTl4!sJI`ueAx;lw3QB{a?_)QAXq^hG>OqDZy^Oed$`v#_uc}m8urOefsinr+^;UN`I#S`t>Q>%M^wV^qLn<r3O@n(|6`$@agX}Gjkfrf;s-<4a{l#|ZhCwEwN%lCHEP9b+FaM&KeXP`U+e6dt2U=ye7mHCItvs!|HbPl1Ao-E%go7#c4hB)V>ag`4_EW6yDibm{&J{FPvV~=VD1X+OqnVaV~n7VN36GYR$0=2bB#&XM3k;F~^B#tb8@;Mt&bUrVk5LNe*FfKLaw2$Mz?iJQsoPD(pdkH>>U~*0@AGjW;P~Zn<lLH9DPJ$Kq3%e84%h4*i6#DHaj#uLk06<KL_=4sIWA$$Xbu(IGt_;S?udNd9Ij~!JqJ<Be1juP`#LX43-RbzNhT%S}WURWHXqN^jW5j!X2J7Fx5=_Tco1MF(ty0Z`8px5jA675G<pw`407T}YDv*12S9#dGV$IUF6zuYCQGap$Xk;2@-ysp$P=(P{71D1?ZZ@gdC?n$0uMGqX^vae+N;?hrG6&*UlAByV$7(+I2VU^3al%r3J~HEPRdeMviH6R9eD@w(f_M;!T+Mq@6UW}R{}LsB!kz75f+VzLhTj{AXf080R#CtuOAg5BJ0m#UyV9Xa1dr8SPK5CUWZrZKMwT={=&IXS8NXd4j>B7%=f}RtiFuujP-B$eQlYnRP&`<w2fn(d#OADCa(QV}+xNTzpNx}(b_@u5i(m6W8`%&<btKqv2W_`V_RplVe@m9^T8g@&<H%BgRU%4GiHh8e4iWqqgaj<T{f|3PVGd}OjusKj+I7a-H4WChQ<DR;_wvodl+sm;i%@$L%k84YOiHFA&NZNK?8}GY$@pV+%)@l{oCnw{5uzE2uV9{yNZ1f_CYDtj*8X>ZHffP0P{|;9v;F(6Ocz?tI6o!%htn`wE|a`1*bGyZU2~_=4Qj^NVCI7)x@xOTOVJ%<a?INp{T%FJ27U>oE8nawt0c$c+PF!*zgfdwWuk`m$cGWhm)4+LjdP(H##`U8dW0t^c2(5mrj|ML80o5bqiQjklFlTX>(xT&m5s~bIJg1I=W{vGP)D1Izd-xIx*I(WE&KVyURu~$j(l>gK$V<U^|^%x-?w8JYbp$E<!GqiQc6jz$zR#v3<0oB0P7lAMOC6wmdu0z1$kkjMD+lKy2hX_;6^Ot#U=9j$!|d!ID2Pck%jAcsRU;Huia~fp#O+L+vn-{zwmWX02=9<c||oVVVdUL;Lz5&u3T>XW&*6kL!YhE^V<#HEzWwdOMsv7-Bxh6E@1!-*>nlHgMZN_z{Q6EzdF<)X29iU^}QfLcyca{4_zVABdXq{Lo~>yDLF?5&V+1fe03BC#;A56Va~bl6f7WE#pd$N^7fx~Rh`F-wD9GNl_>n91Dxi{y;ZP?*mEyZ7$}<lFH5qWeNU3w<57*3)Fv`6&ou?Zi7+8x(S>a@zw@6~C^^9;vb%>_G%v6b`a7M{w-prNsZ`OO8v9i=|Jqu@=9lewA33*fu(|F=#?d4=u$~&)3}_N+{IZD0A?-~oMn)>>vKGQlI#DX$KsMAc8USI*Pyks13VEpzrwQnJwSDyypd=AJer<E1S8_1=qi@Sfh6*J91ptJ~bwrVOuFqLW@((ZhMZ_6dE#~u%P`#GX#%|^Ok@Cq;H%|7Z@Aa8;3CMNzYLKH*gk@Xzk{{<Sm|n>&hVj9;cHtBu9o1TadpltcyYY3K<U|<S#O)%!yw&*Z<~Fm^T{1fzWFr>-mXCwQ*Bo3HKU>{^@5FyZA}<F;Dlq_ZLUw{Cx?u9pB?cC`HdpSF#nJfsY9qAV?*Mk7SMjba2J2L_Zl4@flE}R8hX%D!Fr&?DU?UQZJ2Lk@#SlLw=boUg(}^QWJ5r~HHm-ybRFq|EY|?>?3yKLib*UX3=^f)HUEKuMOx%T&gBk%@P%=U8lk?vTfFbkEYyDM_5SRjyBJ+|J#QHMz0VcuW&ue>yE#!?x(<v{-jG<UXG(>D(3o=mK;y-C?yDd8XMT=;omQdA;CRr-nQOZ%x=SX}e*$v4l2;7%2;GPd>#_G3$Xt8VK_NKb{?*m?GhdDo|#B>}`r3s9Eu3pt_cv>a<`1X5Wcu^MwA4}l}w<0r|7=PHIXB*kW{^#NA2kE<~vb&tWw*8U=r5L>_DqylniyXr`Kp==mIr^l2@5XGXX)0sVSkO!QFkEl5=C%|Gw1OK>0qz;*Sy4NRJi;#%58zmu8672GyO|7(vPRPp=m<-$3Ht!3_+=9!ONRA^1AOzEZl-lTIAA>!l&du07VGn3+Nu4{A}^<R!vtw_R5N#VLr^0V6=ZMBYci^Z>0o`d@xmnRht~f6Tg}p2t_NAoLpaCVhn-fY00<z_qw-<3(Z*dK8hb1|T;0JALo;P36$%pw_+(O;rhsl1FWW&<APAZgMDzlWBDJKC<3RY}nBpoiVHI|Z$qb-CR7o6%M0GT4GqeOq>!&G1(c>?LK5KDo{K#<j*q*IBJ!PtmcFaHwCIB0ZkJYa*FCWtqRUSJUj-_D&%Ar>==)BA2M1~YS97{>FM1{8;!a-<1l-j7AFHT6>4MKZM^J7HZ$F@a!+;ij-@F3b?xD*TlE}N7~#4&97#^22Ox;T-Crd;}zMEspS+Trup4$!c%xVG9aHx(bk%`*|g2ZlmgHu->w>msJ?rg^4e$LjBo&`M2nV@1sJ2(}@|flUTedEM3Hd*}v~iJR1=fiDE%W0GuG;Bf4)$jHJfGYe0_%SU{e%dZ4#7q~1u#%)CoABkaRgzh*H97Kn*`gugG@|XZ(fD(b|R)`XL!kWx79KOfJ&QIjPMx#_BDZam1Fq%vfxN;P=f%3RSrD$q8Z_Fk_!V7ViIIwak#JJPQ1?4krcYGnQ58V;BSG<09@nXQLkBT<hh>KS&HozLjRVo{6M=THu!NRkd>Z(M}8EN#K<1G!IM}Vu6>iA0Dc7{TJm2|A{^!!>99Ps%mjc~{3g-)g7{d6-)7=%+18sVdmm|>D4mS6`I2Ml&&()rsqL|t2ao{2p#fl9;C0??3(x2654*^66nSl=e9@G?;#=@#&tZJCp6kKz@WHi(M+0pbHdl}+rw+-%CfF4NFsjMXGh3{hOrgW3S;nu`PJt$n<~f5O|NsUzYmODxVUzFHID7`H-I3*zF_-5Vor_LDxR-ILXR6MO2V&dfzL6($qXVj%J;tnjzvgBMwH9K|&lp-OaP3Be9g_ohdWS6=3}4>gCyQRFfE$O%NV)VVZ9q}23x`#Qh|9KAwJe2D$w%B~tqz%qn`A;F9U01lqIqZpoZGi}7*Qu<l45sCGM5!-@p)(GXwCqr(GN`%PbiCip?mEh$FmszxFkgy`7%-$>p5WMpsxR4)535BlDk`z&lV|>cNLt91xPS5YsOwrb4nqj>4dSs9UNI%!1Pv{*8x`!DDY}+6}mq279X)C4UT<}ku!j4%}wV=(5XdK=&Fm+PS?%VS#Ec>OJ&)#ENMk&%QGos819rKY<qya*guNG+=d5jU3QDk8`q!5l>mtN@WNlM5~PD&qHdzJDADz{LKxBPn>fL}YUlpZFE;o`wnT?yYTOp`a1jOzBy*2Mn40>D5iQX({;2{@*<1+H{M8C0a?iW~kx<#{5h@$6`%ae2q0io)fTDGW@3C*W97cD=&wHWH^r)=s@=(hX7+apmnYC|irw90I}Ix>OT#F-Q)8_TJrVl<7}-94g!vc^{t%b3OXmng$If4TS4@(x0<w95Q~*zlfOimP&)_fv#aJM4tl=!(tsU5aT;%{~!~~eTQ2oXL7kO%uLI?qF;iD_`Lvb0a%wy9r966y5++3I^z+tVAk+jra$NITNOKlbH^AvJDR=2>CH029t@3hUGc&lw09NL()dqPi~v6jkdZ13F4hN*f*V0dbNM*S8$FyvWMDTA%evsZy1#qHPMhax9r#W(9Q-JN=VXNFj318BZ)a@Y%)TmtJ4-u>7Q@>OBK%$q$PGJ*Ex+!Gauo=Sv$C%SW%ZtNe6w0LuBwZAQ90K23WjKNO&3PPJkPGz+0~Mbf_w+I2%~Gct;f>i2L`kGQ;MdF8kwQ=nnDe~#gE<~Z;VfKHjHEZ?yQ@p%-|pFJ{5ylmOIgYQI9l$d<9q&B9_(+DcNMdR2|ib-^UnuI_DoM^o>R1|L5LpW`~##l$Zc4!z4WCoeUHPrkzJSNtb*J7DKEs=jx39v|fo~2)04?j(w|bAmmCvp4N2?VG<lj?@=FrE)bhb0Ck(k4<wGFyFkU6*CuQ}fFo~~B!L0CKk?5mKOIUg$d{e*Kr>N%2k4``;bIK5RxE-*m4I;j_+nOd^I>izetsH9UO#9fH8GrFg2-_t!p>CD4t=@*?sQ8l1Q*s#1ml}fJs8+95$1}c{;8O{bQ?hzV;|nS){Fr{l+AVLvB4%JvUZ-WYY*OCpOws5ybH0Y!96ps=Iu1Vp#xtX?w_%vWQR-ZbOV3%hM4HQadaAGhWqMI@gW8V!|LS8!Yz*FF<Qe8%~J=j(_bE@bwSpqiY0;6Wk)r$-__Z`Aj5k?cORmbu4@{CebPc|yrJ+h1@}QW7cy>J$4(^cM_;x<E={a6$|T}xf`<3%Nglf4>eKh}OGN+pxdQDKN=o$AEf%&HJAA_Dn;z_iI_14?1Dx3?Y@)&aTSLWFCxeq_qnz))<aLY=<fP|sZLZC$6A6-5U_}lL#JJ98NzaH#tF1!Sa7&yk*BI+O&LI&++dsht%vMC-tk#!#U5UB6{0?JbIp8eZt?K~Q9Gj-vNUXQMzOHeU3bX0?pZ+;w3y(nTwKz}?W!eGDxEOkZi9A70V!Q1n9E1l?C_3m}oa+*cz5GdsQ`y2Yy(!VKDp>2C51nkR2zjMku)R(KPh!45EnbhtBAySB5BWPYU^Q3>1C_VGTkWo2Q0KDv9m5ix4uro}zrqUqO(~Hhx)&{%2K#js#V8%HAn>e`8#00YRQb@BlxaNLMNP?jMfnb5Cb}7DTcXUPLzc(32oFMi=C=OVSBPCa>x>vx$(Pa+9|(H|nPi|d60xsIab@*pjhBq`JSSVE&M8-k6(S8_WqPP{T51fnwI;WQ#9-KNbz+-AJnMs%dtYE;a2o|n^g`t>N;Cf0KW1Xrr}c{y3FYh2VVETW))lfueJ<+#MD(UAezk+Dum8J5`U*^hi#w5Na=!9uEh)#j<pkFpv3e;qU;R!q;EYeuff0zu^;3Hv;45A*ew7CCfQisDVgn^)(0%QP!QAUwqg9b<qh%xD^-#a$UMr9ar;wgOqFi->qgNH4Hu3`z(**Cv*~yem>ZMWmfx1vv;L5ICMBWvDJsWiAI?IfGLdCZFXBsx}GEJ$pVBe=%M|6Sgue>S8iqR?iuF8KHeW=m=ihDCWeMu<%!1y{5SD-=<3(}R&@MIqCgSb?jh65fJjAptvm55M(c$q=c0;`f7&Cu0q211N*B&#k1^KtQRvww#DfScPjq*M_oiH1P&O9N*=dMZunc)c&K)H&lB+R50Q^J&^~6Z(3+6@yQ|^)rln9&}M)%FtJVyq}H9crH~w?W4}JL=Re9aR3xE13*%OVCwm^j=2d)Zx2>{RkR8&t$n6#yEDRx4Exm21$D>&;AH(~!zD$ZfnrO3J|APK)f^3C5RS51unIZ~8D{E=^ZmsN>>S#;Sg;*E(Q=qVn{m-cJ|u}h_J=U;-RR%GX_MjJ_RjCpc~BbUt&r+@6-CbmC@_^<R5^>fP!F{&?SG6{Ot8uA7cmv%*4cGrgN0NK9ADPNG<3dbRD)fz+&F&B)0z&;PdF2QcyxSjjE!O+1bq4mKf!6b!A=39O3OBC9HXm|wR~$g>gbqd$@`^{i8+fc3_+aCT1nRJBb9iO0=T~X=xPp&<LIvfSRP=*0yvadnVYP_hWW3S^fggJz9+0x68Qm^=LIZzVqUN$OY{$R9Wti(7tZ0O`<{i&FvM^O)UeurGlR-)Ix@t#tDAZhR%$Tzv`rkqBka?)4C0K;)anD(iJ-L+95)ocfeE3Ll|39r`#>xf&_zX4ta3NQgoZ2RC2Swj7Xfhy@%1{U$~l%HNh`lq*1k5W^i;W=lubhNZoXc&V1c_tsuvi!nse2I`aYRu9ak$|07Ye=B^F9sXNCwgVO<s;AZiCC8v=NHh9<^eiCs8qW~X`B4IMB;27*%5#Ui3mFTyNMFhFpWef+>OE(+!Y$5BOTtF*g?EB0A5%MP(NJSwuX=)mY)?AL+}xbwCGsT|RIytt=&(OI0y3v3$I=#P1CQ738AlpyKaiA-P94P|J^;D;DOx8_kHjJj{Kg~3tD1H|^}pBo;wmuM?T1=w!mh7YkzLwMA=grI{Y=kfY_=CcTI+?Y~@@QTA=^esIACaDdIQ|C+g?QMVfz?cerpO8t{%WeM;Ew)wfsft&s7pUpyivwXay^OX%J7dZ1bdqfU4H7an1n#fWd?cZ)QI>8s8N$Pte7ka8^P1MdEl=jdbTl~SQ+o2+!_MY2*kgsp(&06nO!*Jg5TQZ{=SQWuVX;P6P$hmCVst~~W*QRik-)0E%sKIuSMcAW_O!j>nqn@JW@|=Ia39PZ>@*2;uVbuYgC>1ro6VsdEag$g0t5_my`jS^HV++60(0f&0G)>9U>H8T07k-4G%eS=f=WDyCV5NzE7q)v0O5t$_KWTL{R^6_{F;EW3_zPPO`fI})dipYl*W4(a51tGlUZ4f^^D9B;fiv|D%c%0a65r{qb;3Dxev(-lnry(OZRbDyycA8RAAW$=U!M0Z)O@`kpmzRbFbK(AVSy6Z$GZWpn+qJ@NR9nLFY3$*Cy#rl)jKmCxDClGec93$jW6E2k0E1up(JN*lh2I{awAsg^8-Kg|J2jNcdu48v*d@uRMp+0~RpaCz+}Mc3EdtP1FncAfUZ4yeyu=ImIOY_LbNuN;?GMg?ot<#$dQ60>Vh^H0A3U$VIgkG=I19x%_MxR5fbh{5@>pM1pGKg2g!4X>JmYtvO#~>1se;7AH+L1K~(0@efBzosNzj_(9grA=&e#SEzk40U7Z?P_7CQnlm>qK?1Cz!0{k9Ly&vkBa;*)`Gj4?2d~IE<QiX=dK9#zw*tbsR@8xxjUHuOW`P1&wGR4T=M%@-N55T1Yh*@MBy-*Oaf#SM#9uSd|H}Qf(EXGXpKr_uPpq6~8Cpr)3gMsco}xg$`gU7srCqR06M<-~WCNvt|Jc49OMGK_)1{(Pdx#x$#eYO<ao1czK%TG%3l@%=g-dv~Wk##sk)&4L9}^>0T1J_3$jwtv3WSi^kQ4BhT*7w>RpKt3hv~3GirX+bpsmbJv60nev6JQ-l8oaO&aIGzG~;)*493x<^sA~V+lGK-sANXV!@qea;@oaP{Z69%F5EV>jetKuyW}0JL@k|oqwp5_w1M|c6bcvJ6>vhQx~v0=J)|_t46U*M!eOgNUB8|7GEDAoL6!mA4L}K!A-{k+-+F}AM?r)_IuX-OiOf|#c%Lq&h82}V)@Vdogz4MV7y%KI>F0pi9u>GT4IEhEcjT*B<h!1A&;|e*i*x7mtpAMKID4jm<$9*%bTD|8OZD-MqF+5yc7WiN-*tu6XmwZVyfssFFeyP)gdJX+$kj&wq`6~#9s3-FVrVSa{dnd=&`c^hM^bT@m%%EdibpX)TGRD3MMt{i^!6-m6pU3?>^ZaYb>j<hsn^L-RlVv=c5Dprt0jn;yDMJ#$&BA7>2yN%9mztNFeQqyIM{!GWARL<C4^v<LYR{Pxuz-F{EH#BJYbdshRBS$PrT}izTlSu{AJB<Di8!5w0F|Udmmwo$04;3*g0t(TpGyF>-!necOQ+tqZG-H70IRMhI5;H?J20uo$B5sbOB_mth9_^E|Gaz;18iRn7IV4Tz=v_M$8+Fe-OBw%1@+*h`>9r)5B+L>ldqNkmIizB9Q_ppSj9OId#a$%e$?N1zr<$nJ0UJXcNOu3he(-%`WVDh`xYBw^j;-eu{<N>2PG4&ckZ1Pm6~EG~rn2hQ%U0hW}{DlrM9;x!-4ROa{2>3(z1N&DB~!0>r4zCQJv^j37jqhXW3R^pBVO``Qe!25%y-LOx6~qgq+QMpz~3S1k#jj)5$K_S6c#m8l_t+TF%sZF)YW#r5(|WS*^(CZ{_b)kHm&kdl=`Ts)Ihc@c(XmB9#UpH(&>ub!lJo~0U87r(MQD3<W*hN1@Xun91VI$~SW#pousOuqjNzMVtiUVLKZ;ACbPn*epVkiih8*c!|)<&g^6ELck75VZzgJ1uTk*uLG+Da_R|i_GPYQUDUGdF_-3ot_ACSk?Yk)(9U=-Eh?NF>@~Sv9oDNnz%@QRkhey3CN-{t208L^dTzK=j{yba?%r~izY*$U>&~Nh1Wf9{AF5Bxlp8L7g8=s9-_=~*ht?pWC|c9DBx{WTu5V?nzz20SEg1Jfd;~}0(0whE+#CouE>I|_oXY=j~IgHLBwY<McQ?n&guzz5amXDIBiV;=Q{2t9I(OGK@*Y(9S)p^-T8V2Aouz{PBxX({%F^u>quBqGqRoU8U%KODJny9F}@_JjoADs{6(Ggmc^jTurSDZQfvlF*I0=1V47CIewj;n7e?BerxfT+D$XyBjLt@A^x5MXi1oY$+$#)w2W2Bu=o2R)F0g1SR^l)~Sk2UmFrVmM=@<;9#RJDaV#Ub`1x%3-puK|d>$^lmiVv9Z71B1JB*==`lRy7?eYJ;4pI|AvdG%hP!FMQ`!soI4S?#2jM{-?Iq#fgSt!}9_V8k0El{0Y#^S~$h(*f?HIIYy+kZ4w@f~+HNj*BMogwhM!{(m7E#KTU7?sWZK&@f89Vj2=qGymUFB0SOUQwf{cU-7~vn=(tq<~4AB3t9gHn?WofM?S`y32n#|TQ+2z>R$d;-?;D$N(Ic;%*jW4K_}5m_=Viv>`h0#RJ2~EiXPJuqcF`ldhIfm>xKJ{ia)Y8_gi&o@1B4=UZmmoIYCbziyDi$ntL750%~cv&`7%_cr1t$anj4FaQz*EylC|J?4NbWQ~gDniGeLtjtq+0vdq0)`%-~04}^ED5r9ut-1ryc(7P-SlXepy$u=;=v|i$J%1;F>EW&<}B)mt3x>9`?xrd`el4AT7dn~@8B}CCa{px5Yu$2S99qHe`cpa=x8qo&dX-a#+MQ40zqfc>#HJqvsUyFy4Q#e{Gu`bY$S20LC!@)*CJc`;t2nK4*7PP>KB>`agtEKs{VsI9b5#CnDQy|^VcABNsK;FoK??x|vhU9Fx(HH@TQ4d9kEm>>yoHnp2+a>*iF7PO{1?#OtMfw;QzbrNwR3YIY0m*oyQl1-;xKJy$s3IE`nQoxvwS10mq+~X$Ovm7$zMOV&qM0)URKpH9wrOp=m+}7m5HH~Behvwso5edmllD+y2+qa^=%|IhAH;+w_)6aO@y-UvDmE*WYuni%-v+yY%KMkMn(#(5@}ti8wNa2P#qc;y#hI>XA}tPQDjB065tw49M!Mz&VkY)yo?RLvHidporo`nA*?mGdC1HWnaHIK&>>%mmE~of+<unOSybRTNxM#2|5H`}~uMRz!wCKOk&h*zcpu%TpEvPBp6F9V5d99g79>5u6r4*2ktj?&zkw<y>Q(Wp<JtERRI($A9V*tWy6G%dN6!<7rlclTrR#j)*p);-oA22+YCzptS^9{i+6)j+=R7QpW6!K+c;ogdZ-7!oy&`{noGK$PK<!xJg++&0MsdQ{VBsEclYqdd`L9$Qz#6JWHI(BRHNO-Pld4_7`!$l^&$L3w;PClp?$tunAF5FXtXvgbk!xCfOeY2@xgOi(yb1%JgV2>9a*l+Y0vq8HNt=flQ^Wp?XL|oJ}7Xx^802=}P_!Q%zz}VODH$mec=cFNWH-{Cc^s&r@e-rG(u}aVeYV7-71z8guhJkA)H)wtL6z5FlT>oj5*{IQ%d$qV_>R|wN2Oht&1YXAz&gnh!P!e^)J5S0+DPv&bL!dHOVJ|n1Kpx3YZ0h9CAktT%ce8Y^>CecZg47fMvYK|dD;68NGr#q&J#_8|n3n^PRBG~M@!%da#k4|lDq}C`EQ=iT&r`#VpJ#~zqb)t{rwEmgh&0ZqK8^1uB>ir(6_?mBEVT}W8SCxX*3SSdMT|or^ijjczLr!9&w)=rbQ$yYTy;ZKnc_&6&4SiHZmAm#iU#$!zhG2l-QoHv1nV*umIpmYt4sBalY6KnU0@Tr^yWf0QUI-OliKr4t`DiOOoCo=<Rpr*&CbOli4YZQN-)bs)cv5yIledy(gNFRDja$o78Z)IK6b8VVQ;u?NEP9k6sT;f5AJAsGLRmt8wPSroLpSiKJh*d^VX)ch=D}$v-)vN;F=rt3<U*ogY0>K2Q+B+!+(hZH;@nQO8h1$a2Gd0yN~6|nM%;=8Ix`u*rx{}s*Nke+14EvVRLRYJ(2KTvC}Q`Q%w^;bZrOfhH6rhyVMdrwj*2*wSELxhBUaip}NlU*@!Id5S>wbLt4u;NAYDMQhZ5ehULV!$MfuiRm2|WM6{z$;47bcLYV3!bJ~dKzqRi<`>EO@G=m%7MTS1uA&~SCvLqtFQ1eSdl+g4xwi6#mi}(lwg0MaS6$A`AMdi*E>52SY2dN(g+o6Y<qmtR~qX_#?zX`KpppskJr*o4wAP%MB`^X0oZGfSQqN7xXh#5i-@Fo?<AZ)rizBqjY1XiQZNREGZdowDgHOn7wejggZw4w@qwCt=(fo?~`vm&WGE5%5s=fxp9F&mcTlG^eAz+)YP!P!w(p=69u5Sq@6<4GQ#;wL#Om0|GnFFEeS`fXp#8%#Roh{*Aooi9t=`$e9f^0SsMJ1Noc>1t_=mR{J=W!Q!>{lB6Hj3hN+^xX)oVkqcnd}6YC8nRl2AR?|)x5y^d3A^Z3!V_~6tT$@60NfPf5P37V6RUtODpo{Eakg8E_)x>jNyrDgPcRc`mYURPf6%y0kt^v<7ZN~H*FP>1x@heoB=I(yf@#BjvUio98Six~d@GWxhSfL8po!vc4?~q>swlr>_mI<2R%2x1&&%YyJq(v$@D);`%r(OT36qfTK%@ESn@OJ_vgx|;5-LY?c~M0(f8T+;PC)#%;dC#U?iF(s6IO#C=6_G{y%F>Biyr|bPaghb!TVijexBKcUeb(VRi-uN2r81%gl;(1k^>)?8LibxgEZlT$4=cd()o|?xTkWLG11V?gVe7Jv3=}4(onguRe7h((Y;OhDyyC|q15#77%DzsKM*;w(*}~@V$z*fNGj!lJZVbt2b2FdE4n+Y(qV`UC+)&%AS~ggDy<kF90=7RCrsAyMDR^&FsX^J@9&iol$KoJo`k^kVreWRvTB9m(!s<y5!s*q4j_2=L8bu_i&~}<zAi+FN0$#T5S5C<zD3X4veS<WHoIqo*Ltz#$pyfooA<&;I?KPvN$}|gFnEN#i1r-44+JS}H%~8|@*S#YqUMby^d@|?yH*{leP{xttPI^g9?0IqAROCoW-CU?-t^NYoC!Bn|B7rxsgpv5tO!aL^XLS@{Y@OS?8MrZDK7AP+;HTGsK&k=%`lQY-VnkLIo{!o`;)>ks6HOo<#sKnWa$Gk*P?;SFVHF4JKj|+VdWA$lBxq05o`~KSCqGy_01Bn0=dYIUebtNTB?x?Emc<-4ChjhaMC5_@8!zM&&F;^IskT2^AV_XKxg=mn@=I&`?!5lq#lgmOn=qs#YaHmAqCjC8vl!Oj5Ty;X1xG!9NnguqJg!eSsqnnEDXDZYU9<+0zX+Bi}i+#5=C8yVV}UHfBwy}9a_q*d3W4h`+dM9YfE?H@Of~l`SBEnW-#pPuw29|z|&`rTwyodN|chuZ+^4@Oo<Ezg{E?Zk#CL0Jl}x6J<C!42s;%4RX}7{!)Is<0!+7fkd7DCnII=&;$cU^sCJjeNv};oDMvV#%v(B_DvCgK5;naX?{l9`HB^C7*j2(JYtlrV+C8RLF=GJETcocYFzp!yM2SyU6bc=V%G)I68lmwE2~|jGzyd<-K*i=uvXSwdnk^7Xs1eIt55f@R``AqZH2NjG+D^+1LWF6sMAkM35v7R0)foPE*}{#NKiPK0<8S%z(Fkd}Mq(_fNy;*8_5e<6Ij{+-Pa2YuWt`-Cnt$2L8)LYC;rKB1bnDn}8Hn(~Aic!`z+xmM?_Qx1(hnTy9?~XS=(Oj?FtrdEf!nMEtl+&VjT4`pUZWd;vIw6~zHY)MB15Bsfnk~s%8?KDOQ*pxdNOch`I0mtDRu%}Kzw>yfm*EjPbyGx5iY9suR`#@l%NXX$w5~}74~*bl)>7}qc2rfh#_Go=o#0(I^DT6x9w69fqmX~P>X{Nn2kXIC%;?et3352EoLAKMbhyiNkr0jI>dkmNN^nzo{^<5Um2-dx}UP`CYLjW+tw4AI@HU!6pFgSXGhl|fBP4rBR~G$^6NqTi};&hzfVvS*B=P@TOY#vj>4HY0scUEta&wOHl*vfSB%5zuM3tt5R;@Ul7^?v9f8BRX}pl>SW>|UxFRC#>*aJPPGA&rV`$z;1dM>3^u&I_S9TWy3jPIIhj_m?a1-dE5*i`q$_6KEmJdEXEebv-xwMF?@PryUasFaxX<pW`2fRh1CK^m7$A}LFuvA0=Fdc%;agk$Y*u{0)7VxweA9Jf%E%AFW`O+shr1dsotDT1IK6H^SWX0*U30F=iNY&vYCB~NQbdFB7L2e;Mn0g*w!!1)xtZCjTxGU#xy*uh(xpY0Q*MPti?L9%j7q&Ja#7`MIpcH>w!BuOHgvT#*P=MYKK5OkrNxeT&&DNic-;DsK-cTxHC4cLM2i7S$ArvD@LjWo)19iprQ3v>sE_aKl!7%6xJZzRi3yWISrFp9q+2d5!l{BMt)}drtWR|<zmXCXy+(~Vo{|@<#F-<NI&-&8f9wIC0Ef&Am>w09?=CGGK;l$SCr}!<0Jwkx##@6Bx@iBdP%DL3t^$<Qx36=Fa`PzVFu9Dhyxb~=dN8oSAf@J7EJ_dV|{WiFGha?b2uoDt78B&`H^!+GSAR1^<6ii(JF3d*zymeJei6u@6?>fsn{%U5kP)M%Uc9%XwtX~OI+7D)wt{ylklj@icL=gvs8unK{7}YUkrn$+cRuI+*3iHGCk;GGsWJiptu$JI-H=mBDOQISgWseCKYu?VO?*N?YWuxEAg0Hi3Q@$O!&8m7+7+@QTpFoKT1}<_C>?fi14BF6@-F7FGcxsa<IfR;nT~eC{(L~X&4=r0^lR&baJ^{{>CLs;!M7Q9@v^h(n9wYR7>SyG+?i+8$R+gLxw|SnQupug){UjU_RubyG<oL2@V-?1Mj?8z3j_-@{fdGuL1NSva#=!OS$x`#`pV{Y6g#&SmJ8TLerEL5CQNc{FQc5+AR@rx{<HaqN#i$&ARZNM$PW9_{1gzEsdLmj`KoCi4lLJM-U<5D%09FJ6?j)XKD!u;yqiwxaum0``QT`8$aavRV!PT}AL?8%X5fKq7`!A7%WIzWO0DvlhRg(oy1(pSlsjS}_<?e>$C%+PHJx}Ko7a=HgL<*T1PoH}wtqc#|LmV=XgTX+lGUDPGlnfol1Cb)Jf<l1<Pyz^&^wg&BevY>7Pnx|u>z5|ev=Ng&YA*SVFw#(BtrL}W<lK5vX``2{gt;Z4V6GB8(ZNyz^6+o|ts%v5sFqSB(#M99=%-_rxA)Ca-fXXqA4k&*dDr4M98X$O;*=L-F4fFD-ecxGf$^#mq5z0p{WOhG*)T#oaCcvSww8^#=T7d8Y!{N=y84;AcAu9u#m>^KUiMOKC^3E2#z<?YMmJ@zP+f^RcT-a4Ijv-;igI2lnr4+^w$UaXWf+y)6}WO$6ft0GOM7*rC?y(k+r^uUPAgE#EF&bG$~NM{iG4L0r`T67g{Y2**E{N!zD*o?2}c^~4<Dj$5ld4fNm%!{Y?J1bv#3cLO)ZJKqc-VIoK3j>O0B&|k#x~t`Y5hC7>;s(>ieS8tk*Obqj~e?y<g?|%;{kCI{u@rv*Gip|J&Klk8u~r78#$`bhE9@{)LW*%g}J0Y9DEmD+Z~9!$n1D9zP2$LL3qo6U`g-jiJ{1pua7$+?KbSzdL8{FPI!Km`ET@3>q+i5J@BtAUt>=i7+vU@PGm2!2$;sOb)0(0|pNkfIuRN1O^MH2hji;Xh3qnpuqysgJ=N=1`8k*00LwH18~6L0VHA|0fGPt3?e*;5HLjx9C%;=$;2RvL<~SA5pDt$Z~)=pK?4m)3`~#)lGVTj2>?U{VE_RVK_n3r7qgAmy035kpWS;Gd%G*wHWt>}tJ^X6q<vc}x2A&lhw8t0-^jo0y%CCaE9YksoqQnd*${_?@*n1ijHik2{-@e`Dr<{cB(op9(1<oObY5|tQ+55R<kX-6I`&gzJPqfl!I7_i*Skxf%$u|8M9ii=n^1?fyxuEOb&=jQKF1(Rt%ddJ*_!Si7)igs+k?0qU(vG8oc1|eku?^Gn;|YDd(T{C&Q~FK(tjJdB$3*p)cC8~wa?~|)8UDahk8!kI&;WRwk#T^sHP*a!3<Do(1F~s&b1PigJmBh?)oXEyvv%|uN;7Ac+PW8TYK9_G#6GXpM)w<oQ6s!k%&q}wJ4z_M>5vdwSC-t9kS~3buD$VYyQa-)#l!skwnTx*Hv-Z%T;htd}!aGG<3*AL`4tR*aV8jUNC#N{=~>6k`w<%6u$wa0T=Ke55*QaT1(xE-jAymCmRn@fyKc*mFN#Pi`urU>(V+eGdLA1!SK=K3D3q9_oGSLDIH{qw2_S<W6h1Jj_oz$7_s5JgYQI#-HT)H^|S@0Pk!=f!(nk;7l*=TpW7Gny7&~aar>pa8X4QUp-ZGiio~X#@^Z;Ng_p}VNxRrbqO0lKJpC9`9!}pKyFrfY>aeE1arBusm0(P9qS7QwhxN9^W_)Mg=XO8xsG1S>eN%a$3K!pH)@#T@<hgxgtbIO5+-_S>($q%9boN?_x_h5v-LR=Vcx7@fY<HlJz73~OhqC~=NJs+u;GvnD;V*=Q2ZC{|wE@8cqM(>iXMvuH3VbXU2eL>=R6xgJkrO^ZHZ$2PTnMq{#Q_1r9x9jfAOH~|C@=<L2~JcBj5~<txXh`J>`(&@q6HUWq6`%;8pb&Fe9H`9ahj7^;S{QYaR8OK%C!(^97F-)U~Y+yY$Z+Bw3o7DR$z(1?@w)eegc_KbuVQ3P~Gf_7wW))gNrn1Xi$QJpjoH@8Z<x>AP_*HvtQR_|NZq)2^!_-d<`17L2aw~8rX6$nAL<9!*MX6ZL`F-j>7|ed91ji7_U~pM5kRMa$ek{vn$o|vE7U3{5Gh{wTszTeg0FwzE&<|sJL)f%hjRb%oX9hI=mXXWCVWBupgh1fCw20kYpr4LPi1@WF+7MajZlgS2-82`}Z{QS*kg}ANxk3HvDKzKv6*@Eb77l%HxfzkyO0&g)GuIwIuSbwbWR$%dM!szRWg~-3+ianhx~*>c>%!<BuY;NQ!*judeR@O#DU)b*_8Jt5m}U7hA&Ki%s{UX?UR;om0!%yG}nbIrXv~Y5-?n8bt>;TQ_XAL*+LAf+FY$wals{;Lui`fTB4gE|Hy7$q?SzJUw5V8T0ncG+_YJU;zlkK?4muK)?bABo8!L5CK9eK!XVa832R=L?S?l9zY<`glq!yRGAVc5zp&K-pD#&zyKuTIW<Y+2h(Y1y1Az4{Z#Y1_j%^r$Lvj|(mtbn&;0Cli7UJ5*c^8M{BJEeD_p#b8Pq1Hqs@y=FloU^K;6Sfv7hs1c%6#xq4je3p1p5x_fs*bMPrsGm=J_0@4rS9DdK)sEgA~sd)umZX*s7&+?z*uoDMdN%g}5(85-3Q4cGHbvkqqHh)cVK<!#IDk2wq(p-pWJ(vB%&YfmDbe(G)9(O)9!bw9RiPOrZ!xgImy({t>m%IN<dEv|1ainTVagcEi?fD`~Ci69I>Tsv&-59<e6v+^{x&#clQ|9(TvZxOELcYh8W-MOjn*Spxvi`QyO*?Obo?~afqQw&bEFcznGnk3Uy#+t0{;=Z$4eZN08Je-#>BH>D#L>Jd!u;oOJrbwi7ElwNlq^+&BMcCi0po7DtYg_Jst^I#w^2=t)^V5$h^_2QcGveXp;FF>2>Y0gXVV^ZiU+7Upa&$Ec8;6X?vf*5Ar;TXK)5qP>iRZykrFetc*f@)79AQJXzmC59V=sDYQ<j>K`bRuj#efe6OXoC6tt}mVhIDH#&p+fjxAD};(CkTEeH>*f%3+31MyUG?PX>$$Cc`p@iuk^4z-Sqzc5mdf$JhI{+*p{grH8F@jJRit$y&F=sW2fOJG-Tq)Eo2Or6qEz#;rG;2RckQ*=9FIRsGf;e0WzW@27(iB{(QDzGG{)&k~<hWSOtsjw&)9GgoDN-B#*OEhFt!y_SdB*e;rmqZkp>U$F$9E`InWE_FAzh-5+Upg^Ina&zmj=va<@VxGmFYpBhfi;SZdZyR^e`P^pX_?z^K7v|BQUpG6;wB`OWrsB-C90fg!c_^gBGtqHz9U?Y71VIF~yp&lb9&nb-TmJH|M^1K!Bkk1u=X~4Oe*d<7PNnVYenZ2kot&D|;zeUiy~n9o8=JpR3a>+lhZ&s?j6b_rcedrM?IcA~+v4T0b>dRLFo);xHT8y4rfQbmiX&2stYkgvMM4bVj+mEmn=>hOlIpoywq;LU)#bLmyH@j?3kye7ms26HYk3;O)noisPwCW4C>J5-*6dSTnm=cTzZTIMKg!ZLHtMBWZ0SI-9R~{s_V!-B{@W^D-@i1-j{EJpj9Ii1XV+hTUa{<L%x3?Wq>Z$<%40<_`Zi8(j>)$e-W1Q`>FMmH@AmiW%msaIW~yZ-tS`)*@OZ0`TS5^ujoRZ%MZ}1v|CsB!n{bQ1%DuSG$;|7zPG<1q;=X+Zs_}7IaDMpqvRjueUoLEVN!^QsE{%HZsLO(bx&B!emW6B*I0!w@g$oJL+df0(+#cyKa%8c&`5<51MG5EvqBI>8h8IuQbMfeSplJ*xGD5LKbQtp(`<q=Lwkn14{L89%s`gQp!z!?6tWdwtpG^V^2nP@YKpKEVU_b(iM1Z&oZ-y#%k-`I`_I5RX_}t9R39d#e$w_KwjI#m1LB^m3Tu|#=dmadJBqY({*lzzFZr#`)s|{xR>n<jO0=;H}j-)2}2^A&H3cO2Yxf6s12}A|s9*>7&C=|`dgbE)hT&NEfJRDR3dWI?^<GC~!7)N75U5K6w_mG?jI_aW|YfYoVKpnF(oaR+%W_Ua{AjUQx)Oa>dLq*QwJlw_NKot`xmxm(3NPr%X1P?$&RM=G!z(ak2paq!K3bjjN(OAH6l**7H15z+Bcj3aJg@=JGM5qo1BPkUZ(PRSw1Qj5~7fxM0Y6G%y4RfLZF=DWoa4bqi1*F(s1+#%eg2E}rC?MlF2R$AWj|mA)NMfR*BGGv9P&k{}(;trqa^QhRu}29Ant(RgZ$D6tAq^X05XZx))+D);qzPFpBuXrY*~VHYPCU>=f=36WpgcvPoPwxR(1U>>N8)ipL7?Fza3BP5kh%uk<J5)n;Sx|l>L?KC!s8yLPNgE@SaeuK;5Z$OQi_>6P$(3T=7Pn9L<detK#)Da4saX}84A>KDx%{al?#;Sgd%_<SR588%mWPw4G6%YwsErL)MN=kxyQy{lCl%CBiYKSJL#{Z>c*0qsxkJ-5k>I1S2N^nEtS>LS^rm*y39KrmGP@@uB|9yG*NB7Y_=3CSU8qd^@!(ZW2l->{vS1wq{naSovz=nR+omOk-i!_+@Rr**{v6QF1Z(%W8!0%(#z$ftW|oRbgA2M8mQ(|+wLEAf6A2N#h3~^sR5XVyFoTM=)wR8O>F3oe){bw;wX~18%6xflImW)fA~E7x)<j!4sTwdI<BqV(JDGqaNxb!h1xYy=1^m1w|ljZn5_#XNqxe`x){s{bK?EIpNj`W;(;-N(Yu~U#p%FwsNjzrTO0c1`pVePEZ;vj|B=yi5p$i>u@RGDHgE+M=I*}zM$O$tR%Yb>d!>7;Dva??DAWqf37O#BO$lUY-FcujQo%*zaKNAw{8$7p0ck4w%Y(4wmwb|@?Fd(wg|Q&yKoSsz^NYY}EJ{&D{EPD(d9nV*%Z!=%a~-B_y-qwh*DqukPtyp7%n*Aj3J`?^5tc?5Ri$)oOjJ)!Onh$Q#>~2Gzh$(mA#EF~vy$Rkji}IIe1)7)m8>NRC%WrVo%{^(Nrj*dEm2u4ii0Z~W}gSh2?=LIhKEB(!=b}sZ9<C7Ko}GYrs3dpbZ|N}9UO+jHXJvL{N%Yy+x1b%y&OOM-^5(WVt%&l#f|7UuLGQ@zq*K*$dWa}O@YOEOGc82CCNvPMVIs6w)k93*~)%@<xl9@^c15pBTr_Am<n)-&D`=aukG4QhQ~V5^j`hzdCa0^or>)r<qAdMY+%eA&T<)+CzFw(kZBT~*XF3Z+VPn<V&%uC+;%se_Sep;3?`z<xQqv)u$1BD?jRO5nc6m$)>tD&KiSJET$<>#)c4J6(PA$Ih%>|h5Nx5jd7TO~mn8ouy0WQa7}P=W*i4|_-`i!L(!b}<cRgmRg1OC2kQF-ZLx`>RSpM(tXQMAN))q2|#6(-@Aac8E5^I`#zfUs=BmM2PJ0mV>ty`}|re(|Lf3PXDgRi;^R}t@$ktzMAa=ll(bAMA=yw~EjNAA2wPqy+&ZB<t(S;nFIbLZDG_P(iOhSXn<hk1EQZCnPFkSfTy!%%HA*f&pfI-JUOKal2_&itqr{aI`MOgsb?m1A(!aaDoxVJp@7P``-Re($}tU7KP)(zR*ZR<+zF)O`RFIj{f{0sU0lXljkG_i@MKG-tyyrNR_V&+ykV*ST2*+935h)IlKwUsIiluj%WUn2a@X&-or3wb1-JylCOEAW0gDAf7gN^zCi??b<FH?7pUWp`6R=UZM1RhJC+ukD8Rzg-W^E*en(vkP39rQQHo}0Rce?C@Km9f{TcWipFW&bdSn&N?A}8#e#7X9d0T%j{}DX`#ahnHlI@p0wtk}(S;fhiUd#ur*Xd|7-j+`)B`yX#u}7S6T29R21(pt(b4g2b)X>RSRRandN3^4sbJ7xDh?cl$!GwDLcs?^L;wP+!r^fTWyb@V$N_?&j*i2K<Z#I0DvIF*lYk=VcnUaCVeo-GJOG0#3@l)c(>WkvaFD^+gTjIuraIALDD3!33#j87f|%Kt#FK#HE&xC)G-RMy0K_p6#RAY2aZtE(1^*knv7w=1p#i}qs%!mhSMzk+7y98{LsaWPG$XkCh%BSXVuaao3!T*Ej3m06ti0~6fjT%YO3bJsIy+7>wXtlssgchV?=EeQkBvrgJr2|N&pwyDxLdpZN^EVJ24XAX1F6ugNDm4Xbv+grY`C1>?bR%GZ6>zo9uI0!HJ5*PnF0CgG&E&i+`Qb``o5?@jHQGO4gdimk|=KbpbVuKy1=xDB7mR;7!44UgJ{w#w-+wppn;EgfYMR%k#$e6ZxaC&SUa=5cY7>9MRNlOA_W8lRKX}Dl9h0xlWdbm+UvTjY>IG160u}$`{>G+pEbh=UNFp1EGCW$C0Fh~c4JGMGS2^n&CV7^<#z#uh(Kf`w)f7a{R|<X1r`<s`NG%9Qm;RMRq=99S;I%WT|-`*F(ZTl_Fyk3TY!Ni0%_2|^nixyjp!}?8KVE1k9e*1!^_Qiktd17SpS&j!d|zY%ruz)?MorAXOYQ1p5s2p%iOvcr*U(oRI_+%H?wwf#JbLZ%95+h6z>#!=1rdP-19gXFtFCHF({^s5gZVtAh7baY}NSM?O!TSmN|cSrY3JX_nXIf*JAF*5`=(A0CIbO8;qm4u{F`xvYnYWuJKX}O6ws7!@WeJTs1IFvk2V?Z9c(f*&>rq$_ZJzkt6AE+i|iLQ$>hDjVCpl4bJC+Ql*B28WamCH4ZfxVoLDZU5L_13g!H}v#l~cwfJ~j=Z?0#C;rjdrusC0Zg`53;iFV}Yj}-p(d}v8*l2Q{-&F5-jJT3XYr34;+M<+bGu~*Nmtt+#SS-%!OKmd2YuWhP>$45@n+vlKg&7ozMe_`u#;`G6M{VY5I}FM|SKX?y<V|&{Wsx~{oBT6mw&_^dZ&OKzxUk_ZB1S4kghlcQ^)VUMhbW3#wl=w>5=QEo(>M>t`upoLr|zb|o;pj#UEY?{tGKZW(9!(R&o8y}uB2_-{}74bgtcFam?WAc@7$Vkvs-Jle*4V*14JSOhz2BP5aegw7L_j>`+al7)x`D7R(*Y5`M+5ezaP7@ViT6eiXm%mED9kjE*EiaM(^#$jgB|-=iwF>3{577N`^|j)yHz1&sCaM$%2KZxz-hXW980M7G2a|n3;LqY&?zSHO1p-P><s@Y)9C3Q8r}wPCOqDx_~Zn95@o<;IPO*!A&_H59eeyHOYicCOc`_`r9gnjKvzY%kFs~S0O+t?)9*KoD3PZRckO36^#jJX+RU_s>#&wQ2)xG{X42-I>}aN^TJFoI?x1WEw10GJWOR_(x`1lwdD;$&5zUfaE)@le;-PzE{D+vwef{+9Cm@BaB=V=*8~SnTpD+jX>dWUUa?*9#l=O0BRQO-FMIWt;~qI6a6m}7*_z}jL1)mEpULS_YThgDY03yMe7Gfui>OEZ07<y$rUOjW<#J&r^08PdkcSCSA|4~E=DeQ3D2I=VjS2V+v8%XT(96S$W$1&22aD@XX32gv6EZA_tel=uiN{9H<6u$DaU?jDZh=~Wx!^hHq(}3>!qB8L8zPj&f|DQ%C~+a<qOinOXNnYyil$&94T}y+eOtYuzkRfjsFXE&veXp-fB*o)KmZ&X6HUb7a5NszBSBCf)L{u$Oi;wLASECaAt3|}H3S(T7yu9m000C4PCqI!$yRO_W0;_3PtCF^a#;`j2d702!buqQQp2f%83r{8Z%!du``Q5o<AY*GAfOr)YH6Hkw6BUHi1p0l`vS!fWC`eVVju-vS>o#AGnwnC7s9m#EP75vA_H<ovk<j1SIK^Jx;^P8U}EgJ_QpsRy`SsVUfq_GG-$TT`E<=ye#6R|Ke@!GDu95Gx?fsAzitcPO&qyY_t!-X%c3$E00lhQQCGuX8z$5_&nP;EiZBgf`iqE__p2WpY$p-CK2SEV<dz$w3;rtq`6swvBT1U9$brBO_}sj1ul}FvEFWqk^XFx@C|<`sB@eZseQV{tDfLEC##p3M5ru+StevwwDR^I1`QeFVQrP#>#%J|^kB#k&_dk>{Kp1~~_Dpu{sruBUJs?}lkQ=93;o!pU09$(Unnn5awHSmUk~;ePSEQop*JEf{;o*2Z%bQX-A&2{B+auPtpiJ5X-Nw=lR?ix>ass!p_l4cI|C24hw`~8$IBsvgmsipe*Fafb^{SpK+_l;wS4N`ZIETqBJCL^#;!1Ip)9z;<aI-tG%`Jdf1oh;#RaK()V7+$AaL%#VnUjZ5k_-iMcIxb4KHnWtrY)7|Av8S*gLP$4_5m>F1K9Qbq+NLJF-6<`FC9~arS(EAU{9RSA6jU5u#R4Q!J24;Q(sWtco8uwRxDE>lq*t7fnEgp8>g*(yHxdL+K@Iz@quuaA+$|lr{=B|ede#WGkH*YX&aj;w%tJ+l$&Mhejwo?9(~0f5fhu3pF&M{hK%q_BgRW59}dnbCxeA{At+!T1UG*I%f1Q(@k=f=opjDX=bERfI!an62fpJiy2ms)XAwvgYl})U6kSSUfPtSZrmFE&%Tt)bymagk#e_YpEqaTI-Lh|WXffP~&%71ES0RaWqnMNp(P8_Ojj9j~sEOOS)63wWG{p<{z+c^7Ii?Cpj3A~tRhiNGGK>vttUSoH?k1<_lPvQOQEr?W=9J}ZV@b6D;h1>F4|_M@m>DWB&25Ur6ekmZhAd}r^Wl08zNIU#J;S@)39o`BP7i+>oB^@|2!v*#pB`plJd<@b+KW>0FQ>LnJdB+c7qNo@*xrh?M}w4mPqbh#pEd6wZzeJID)DP9p5jf^SD~nowQZN-?7l$sg2r)*Q)XkPQ3biDb|?I7pUtrpn7jkqjgc6`%|K$i9^~a-A`c2?cFXT;pV$pPVMy9jp1bFHwXS>TUh!8Rk0;9S0<@l+yWJ>65r!@k$j}L8@*Q(m_K;1As7b=$GPI04d-^cpH+BuENYp0aoc6J8VMcxA>$H+Hmqhh$q&gGz4TPwQSJ`2SbsT!R)vj}zU$X8#;{#^zT#=S__<sDiqcV))O_BC&u(yuZqb2M&;D68Lh?cT*&kqf}+7yW%72Qdb&_AMl9<+;NEDzlj*2zM~VV_ktOj6`*IvH_*#Yrb{s|%RDL^x8nQJF0z?&&hcw~=?^TeliuLuj(zD>j({V#ARHH*yDw{`rI@p4v{2{S^GsbLa5U<VRvz7NMh#Hfsxe)+11S;{<qQf1hQ;f06=4#qbJu{2pONojYisR@=&2Bs>Ek6gYBU9HY|Vn+vA)#0Hfw^m$Fz!<p(OVft9pF;o{lV#y7F4L!n;fa&>9*uuJyV4P8P6{|aiwv}m_^Fn!yhQxoLLqYzCc|rASckCCbrgy)<sBN?h&i?}<hUs$#l<Z{jyA?xSf42$Sv~<?UnEK$!SESJ>n+Jc^8Y8D9MUxblIuhS@E;TT&2F|Bm6au^5hGt_n_t^HptW2-tzuYsXMzMchiT9Q(C9y*{6Tr80qp#0WG-GJrTT}+F+yq>73Xx=e2{eF@U)pd3+?SiOz39#|`<bgDgCAxj8G>i>NHiA^bXCyD#W+SY|EDtCkXs3MB&AH*d8X#zE0>u@T)Bb%iPzCwM!P_BF1v8J4ln)x+bz>0VCP2@g8?*Fuj<2XtH+6$?$X!MJ3+S&`QNICGCr)hXGd+Y&LkR01=+}jq~*T4v-4{-#2!UjxtjaQ&~t%}ay5BNUChtc`|!3Rm6m1GEMS5GWU`2|a9C9Tu{G;Ie4;=QZUus_&rp$m74aU<8f!xu>KSus(Z)+@e}>qY8^&ut)$-g;z}lj}ALP~#=AmzGDmaZ8veUxIT0N}QMj(@?=H(=KN*l$LUt2WZFn5f1IhIn-BNOkQJeZtdDnSp3KSW~6)B=PE@rmJYX?%5t-dHb&(c4;Kq&TR4)&t(Ds?z%*1IMZmOzx2(Msml=I558`<kJnK)EifUpLKE-|0){)a60X)jn;Ac=bxn$pY>qE+HSGwMMV>j6qKszS$ag9lJpN-8(((<QyefP=uUtG&Ksb#J%=Ov)z8<nXqQd1$y~vsGa{Pmt5GS6n1M{n2_unTu1H6k)ebaEpdFPP|6@^^|4`(bt$q`^tgo-JcnFXHgu4mD08wQAb7rkLc)i$4(Lt{yywD#iY3j{u3wGPt=WF62z+^f?_C<3FK684l4#Pv;4A#tM{>55kcZFf_G6S#$z<NU2ck&hl5XZ#NQ2u})aK9Ac+>3OJM7m&WvdxQK31Trl$(PRbjGnMOjEpfyEe+M>@s}wv(ft=vM^h`V3{tIb;+8Sh>OwOFLx_ZbV!1Rt7EuGD7TdaqSnRv<_$a$dchSVONW9Vlh+3a9l715rf;k67Z6qnvD%{}^S7Z^%#^FB^5!wKcW|;bw8qL?%KMYdGXA4bgciOcOoxpHCH99l;+qGCO@KgaNSmLR%VI#Bk0mJDP`>07qz9K_7V|3RKH>#&!K4YVro#?lI38)?9WOchbOF#{O+V2w9zhH#LL~}Qx91y%*z=F$%)YvFRnl3@4P6hj+r@KUI;wd09#%tA9G0)Q4eyxs3i|F|xEU8+{d(YPzfhDa}K|Lrs^jFdJFIJNZ#12&vq{CsdYXmG0pg$c_!ykSX`oi=fMS!JZr6jD3A~Nn+k{^&XvfF3H21E5b2AhWwXe#`s2!ohuC-jbJD*xu!G@t`O&-zUb^=%{N1<AoPX=koPikZ^nA)Qq0!~!QP<;l;K04!VtH>{-Y=l@<L*ueA}d8=O~+2q>S019<GAyvIi@u%CWIj+(->2ND!E25Z4<)RySD7EQ!Gl$Rfpb!q>$^H%ho#-x)`?a_q-@6aZ*0({C{_}yE`r2eXOeq=uvDBDTe-b3R$8gTO7e)n>o^w<1V|&pYW~rc-ZYcl@pFn{~E6c`CaQDqaSVBEn6q8H|N8ZVl4Z)43fL-}_n6Kq<mt?9`#k3&~ah>`co6}JC40{t233tq{ENI&!>v#1CsCbU!eJXv6NWu0{FVr4lfiiX_-%u;!x<O8_U_?+bd1DDEune2?Xd|bmTSlBftEcsJ<j3{yRJ}FzYdak}HQVyPr@jWBxbp#U`g%F+PHf}Vryck-I5R@>y}P=^EiB0{kQ;&$Ab=A24?gYR<^>~$)&w*FL{S=v*HW9XH(_$0l<$U_Too&5RCkEt6EO6^*qg*|IF-r`K6=RCK6%ty$3U=k*ZD^|V*D)iHL{98h+jc4DqdUKe_BIiR;Zd$c${21e?Nwnl(q)w%PQ+C&JLzMEKx+b%`Vf<bp?%ormI5vL#O_Yf(8OXBfsX0(JF)D9x@@9a#6$neX{|EhyWN-&WA`)oTV%9H-bk)Iz>o~;3ZLwN!8Kg`F|839&%b?Q52HSzeEd<^h3IbSxb9*`7MGEj;a+i-?R$;A6hp#lnvgrGfi^{lqX#U=#Z4-9(#NVLx69#0vtY=1kF6rF)JDZ<4n8Gt)#}2Lh$^oIi$-OS3inA78(dCSAn@tBZFCi&(*Q6m~%aW)mAz`3YmHh_rc}yNix+d!px?=JsW-L6qFw(s~(N>bu=+epyF#Ow3xC9O|TNI&!);z@bz-{XJo+vAgjUkddv++1{|g%k`9<d{0~?+gK}6OUai_tNPA52$p!DzV0MQbuZ?nEg~*S%p3oDI-aa^ht-eEU=V|svD6!fG0dAn1LSPkR47=t7pynC=&#h%PEz@Gl>{b$lf?cO~l)FE@i1-wYLp?k|@3z`|=(>*Cou*b(1&eD><Yj|T#gj?01gk<K>XQkm9^z<`-+dVZ#B6`c6txyISayY(_7Yf^W8_cqU^nJi2j^;@9|tK}f({f>;_svr5>(fo8m+xNz`YdUHbT37nFr@qj-D~7^sol*qGrd#MWKQmg#*tA2uYINo21k?cW0p)j^3A|7r0JdCJE%YdTO8CDQRc{rLf@`?&+Qh#bZl@p5lm+l~Ws=vR(HA;v8Y#UT3oOju_8~h4_x%*S8ZdBZarY7#rnou82*hfRYebRs3zT(!JK(YwY=5#$`<Dmtu76<2{(~QoNo1H0qd-Csl?!2mU>#5}COQWK)5KS5_t0opKbwNHlRj91i5ag}{L0=Wp*-hb&?eXIc^tD4ww)59!4#7a60q8-TXAzdR3ZH_f7^$Vr^J3|6+4*r!~mmXq$bR&*{1hyX12)l4Px6TMNU?Cs{L(}|;SxOOX%QeCs0Sx8b3a?ye{)Ni6>g)>FV+W{vU?nWX*w-gusBCTj#kxu9VlsLHqe50D(kwI1_vU?UGTe;1AwlC<#CWR>1U4FSP!OGeyqt;YY%MmLa7HdEhNjaWol`T-`3GFnLvAL(GeX~y)u*FH`&7V9W=d2JY+x<KW$4!EImv(Y|dWAm#Dm_Crzxi~sSLEFgV`G}l+)qqr*wpcD99|qA@Q}OYV&)NN5LLf_nF@xe1`w}<5w(_v{nRfqMayLB-OSh?vgW20Y0GFP(~%@I*zyKwW3J||fcrwPOb|l#J0PctK@|5&=E!9c%BBI>31wuaLj{>zs0R#~+zbe<sGyZvP`n4XF<1&Yr>3?q+WuT&I784XHVuoknv6zBg60v(M&IZqM;bWDrtV=lpJO;x5&83u^-Ekx-P*%;0%sM*ABzg07c(GTtAl7I3KE+CyjL8KtmP^u$3%v!nxT>wSyge?4xo`3lp3kKj+`Y(e&8T!HT}?SMG{iWvN-ceD$Y!j70EA3t;o8BKJgvAIs@$jx?|YJg~=1JXOx=)6)${G-cCyseC1#4w%Q$Ffy~GTFChdA{nbA1zSSH^HDC4KZu*%*xcbta{6nokfe6GPfgBSI4+KJ1r=gEiWr!09AaWBZlXUY>kZpGOfo^srN$@K?{e%ez^(t+5Zt4)%Wk%o~K3I}cMU?6Uiv^-1FYcdeP!Lki2leB)sKLu3rU|d~ApjKs@^IF`JtP2BVx?FnrX~06=rURyrGR`YX5%#J!h_0d0tT+inM5pOD>x(4gMA`Qim8|SU=?CQ@s4p8HE&Dabu@8epG_rn4|jg^BqroV2Nh~H^2!gcTmLNRnFe9kVI{fEXBHujJwr{L839XTxU~k34X}9iDdq4ZO<HSY@+59WxU^47j)?ZR2v|_O#W`fyn!%-Tz#o*5j+3k(QkRd(4IdCpM%h`LW^4b$@EyH(dkLr0_BGK5ew>(|o(LL1<)NOI8w%`<-F(>i_-HJC^#WD&&RclsZxvuEfzt@gn4|-(!$a#WcRLPBh*kTA@0EoM@hqF{4Z+qG1jbHSQF+A@=h;*M)ZnGnwgiB7*|aX0&KnjU5+(k``Z4c6QK)5TbmeC7e0DV>Z+du^l?w)wLA%Yo?@ZEPo}p&QT{`x2?uGExYCI?0M)UAvW{MEc`kQx>5?}4<k_rRdy*!P4Ej{Zv)Xt)J*1)D5Rq5^fB2{hz*dR5T``Kgj0(!8sNGgidOt$`9Gsv}<CLs5M+p&j2ocWUvja9K+p>b>9$EC%c1@Gs}@Lq^a<-=9VKw}QJ<X#5LWE=z_xUrCK^m3}Ie^^v#5Q1oc`o1q(yIokO(CrP+8mm{;Dr{sVeh$X9Nzxz-8Te{x)qw8m?zYU~*Mk~-wSf&^jpQ?}^L$6OJK4mJ2O?CcL<n7hjE`@WBkM?4Us#a38Z<)DQw7y<-8lC0U^~&gGw4GEa2NZzPt*_g`x^aZU^^r=>M!yj5kVRrL76pE42sF&a-!bV6V$*1sw4yB^$!9gYxUIh=7fk45$Hl)H-1h&n~?JE`?yC5;nsLmd`|aeI^G5-vpzt$Jc{U&Ss6j+@^*{PFzBm^YAYS>tm19Wa!d&Prhu?fNumHrb!2?4PgiKp!l}piNXg6N+h@Ac7~}>{J0)8y^xwXR^aKdq(0E+@jA-S?RJxt&B!qlyi3JE1%ZXZmsX!WD`jfn?0^5m6IKD^9e~9U3`)ko%i7+Nm3vaB|@!L#ohUN`r3N9(GtbmvQw1QK!Ofr-SKnoS197Z8)BD$zJ7-oyJW%6@3JIsjm$j5}iFjD&0AZMKSC6gJHDL!e4oDNID<s_<QbA4B4tB1Vu#T$P7IiJl!3x=owW2M?|$abX(5lmCF_<s_<$Y#+Y)}FG|iszoeCcSOp1M~|4O{La*Y5@=NMK(mw{;48DrAJ4K+9h>i+Hj1lI+G|#%LX;<=*-w6FKP&Kjp^H^UJP#eSXUKL7jBK~P2lAU#m{h%qJAn!qXb7$2BRwfs0$Igv7|~gKF@}Fnj4;~Q!IuHmXYRjZt2pq>3>Fq^h2rgONNGOV(#W0yPZ$B@uF1?ary+!8qVU32mQQRl>ebO2t*3{v_kXRpDeLoK70_H6(_8I6NUNx@1kb3;qr9q4jDn0)=+GH_NB1=jO<`QO&oD|nXOYwWklR$;ae>|mxB$4tQ-Ov_4lJVe-F?)8><tJxN!`;*?}5^EpYVy6BIkEQ2w?*UJ1bnU>djF=o0EIc>&iE12(te1nPcol@dDG_(|SR6Z?dwlNs?}KsUQZ==Z*rD5dOVEo;(q63h98Mey%3U7h$^FDlb%xiJhZxlxEhc*Zf<BP_bRnNhuiu34tIMq#)x7;I6wgiu=0&>^D_0%_u2O9=uP2WmG2(>Y-w))E{y(#l}eK-Lg|3T0e>Ri!RXt}stF0<2_}{lf`adm-3yR*`$3JemU2QS*d7eS@csPi!S{;MAj<V*0XxG}Q_#dEf~~L$l~b_BIPjBX3?o8C=yRYXrRPTUwJ87xY|<YwLaH$X>oTWAM4cBsj|fgfr2I4{mP!Y>;ZwZq9H}UOy2<Qdg^C0uktQnV}gcg>l9wLsFsW>#n;vob(-!^|H&Azku~E)j-o?%aLQpOX5xH8{ip9tiI?qRVR~iDGKP~AzeR1BrNS?sZy>cfK$T7Gc%u~a~J9f-dPt1nQ@A`yKgPJ7R>#w`Ot6)2{`SE0FE3zr4Sy_SP(7=HZ$7xgi^Q*?6^8}|AXY>ZhruIc!6#S7!nHyaGKT!?rYK~?$_orgGqLI1!L&7BTgNf8|9$)mHBul@VzJ+GRjvf`%a!-Zlnu+go~}+6uB`jClR-c`TA?j1q&;ayoKb+qKL%r24qh(`6q<OKbbWnedn7y<uSjx;eOxNO*drTu6>mGALuUYfgA^Bq=!>kWE83bVIutNJwl#}EQNzzNJy0z6h!I;!K3EQvy#<tq|QyuJntZ#;a_mNbWOOV!6p68Qp1=0@Q_r>5gKG9@S>>-KDN<{Oe(a;nBvK8>spll8^=}*qJm?Aysfk`NGm<6z*SKNB=On)E1(KhpHW{!#Pa&ZKf<sWxqBPT;jy@As5d-sf3*ve;f4>#aPoZ>a6?#U*T*@L3pxtA!ApOfGKKzX^zuMHLu-qPOIXr5B^}k{+h~?!j=JRkB~pd=MCqFhp&A0$dDxR8V7~^Z?}T86s}c5(ZjVBgTaNwp2a_osZT42&Ftnp>BVAV7LleZb=q-^pU?{X>&A1wg+#twZm0}9?Z524dq!AAa?;Ly-7*ED){$jX36{)J)=M(*7r-rjnP0U@s88aTfk4~xGPe12zr&s2BdL<hJTobhtcVh{%;71_3_4U}-5L_uJczQr5YD1lT*=!%5QXc}tZ2o+i!F*w2ASokxK|z~&U)jot`JV`}KPwjxoMLVPXWY$jfRd<x&n-+~C0cp;$YYT{TEX`b?u=2WB`q({v%ta(LX{McNkPl)rd?JgpwmOa)T|*CiKV(Wk&V|lo0Aotqs>I`Lxd8-@yH1fRE3(N#b<l1ew<2{C3V3hvzzN}Z25jy*JX~$?g%G_Une)MW6Rw3Vt^s<Ik7q_MXJV2pL1Sq&DOxJwenlRu*|d+4x|=JAM@6H7O{3Bjq*ti8DHCe)gshd^?lo!d;D2uaKv~)DN8zl`~8x@L~qrZw@pfF+~W5I8AL7E${bo7#sds}U%(q*H+v_5zNfzepGAwe8Y2$*f-q)tYH=^G`c0Mq05784O9u;sWT!nCAJ-1XToJky;q>vg3Byu-<a0<4>iFSgHUmasbZ*h}nSbDmATV=Lgw&e+#*EZw!FytLg-RQs{W3F_1kVN}k@D@fe_I|z1S6P~_HPluP`#1($9&*Es>U0R90aI**TA<@GKWM`ZLymY!>ARA@sj|4;7>dKBbDb|Z2HtGBH%yYW_JUcs3pM?=y>#qW*3d{<l+9T;l*>?9$_^iC?s#P@2RbJ>x@q`3hnGhNe%_HKZerU2VKRM={VI+RgDeiu(op?j`8Du({b<jntb20vaps(ccT*_|EgAQ*p1+mou+cMFLQOAMJ@%gZy<_HVs0nf*>(!cKDhhke*Ve-gW5^ztHAEB0i@d#UmhOv1Lq`rHX5urRKH<D0uno?<p)qbp8Jv9#H?VN2XND)S+bJ@tAjsK^l$ix3CZ=nRe0C~z(SkhgNavXWG#oiG_gX7MDYDHjXn_|q6L~oujZU^cnVxr)mHI2-T1U2wqM5dnLGuF1W)@D98cE_sRDolSOjx@;7Z`Xe+kFJ_$b{v2=!i#eaxPn3&ZJ`EmuGq6PvPI-9$3FBUh#}0-72q9P8SrSSL`O&E)MOsh?p|B~qiC?OJO6Xi^X-O)RZXV-`QL&Wpa9Fv%QlP7u2Kox#LZ);!P+UZFGs<T~-POy(-k?Zy{n4FVPIf$Xo>V~B{u47YC1L#K6u&bU9T|02YGZV73W0UI-#<pMi{RRVqmGv*Kwn}8b9hjFAlD<$~-URfZslLf%>>@jy&5^y3!lv15uZSkQM>NxM6<t@GZrM6fDcgjaSpam2E!k9>0$*Z%ygPk-Gj~}ht0+XM7TP?H;%h<}o0tg(I!dVkJ-<)UJ_tS4-D}WeaWEXe@g3B%;81eT~i@}WTfy1NF7DlnwOP%d89G#*dCf8f8zy|J8vG}2v&i>Yi<NhE&xt{AuJ}65H-mVX2A8+0G&HnuaLj%a8#H+KR%8!b`N6V(qB!&z9Ir$fS<bO=kbTn%`LU<|kgZmJTm<@wW;@f}Ii%}?HR($?daFX(9&LKE?cvBqJs;CQ`9uuIHG8d1s<L+pkU^aoa)Ju+6AhPm_8cjQN37Cl1iW=_h1_^HrHAJmII#_w)MF=b-w7xD;9py5qO`Mt*6f$0K)uthr?hs_7f<hcm<?9h*@kn?cO8?tzDi4LwunAU|r>IprObQy8LA6-BZCa0D&Mx-Jxrsvmo-49_bWnszx`KGVN;YY}Q$EgA&Y0{ei?N?;CThAcu5UMivinD^;2$k(e9fcZrN4dBbO7th?*VW{V80Cw<KH5~u$2aKzD>0*K%B~fqcoiUD~cHd)!nnXJt3Aee36T4qfbFp4@kYjG|OQ0ww{~9WgLXZRLT#gn4*BNul8^agq567BM90Z3vIM|y#Bw)oFeWHJBdOq0;sH2J>d0@)_~Db>UPE>HL+^y@(H&l4lheg2|fEH4+1_Wb-}aKi66QMVuD-ATRHQ6$2^)yNEX)kQiYLwSs<1|fDT+P4j$3xG4$L^o)KVxqc!drYnNcvuF~qGv#S<)8$dLDZ+wS{lT0otiu`fsy*nX;jjpE4Ti1&S#{6VF9*Ld<<5D+QP;h}r@<tRC_umf-RC}LIF!S!%!-@|adsu=#+7(x2y?!k7zX+zwVUzZC1g)z=@;p5T?w~eC8+^A;V5^97GF&#TkOo(_i@GNr(OoFHK?8Z`6ksbt4a?u%g4RyRhyJNdhoB@}Q4R&ssOYm2B`dZ6mD&H=!H~3bH=`tamL$?ncMuyRSm%fss6ts2%dG->5y~n^-1Y2sW}g4+Xx!yIngXlK|9-Aqg}B*q)k<FegITNa@n;Pqpb9USro?U+5H)o{N`qk55-AfBw3)%k4P=M`Kw-<(4}vXIdp`n1d0vEBE0`2jMyGNrj}%>V9=ti5b2E@vw)oeB!VSBYJwN}TK)k>OUPP1gQyQ{0=~&DS$6X97l&g*7wcCgqGx&s0nqMzThclE75T|V;n|QTotd45ea8W)!TW6!>sTRyy$0NejKykBhql67x^f)U?!HPlFkaw>Es^R|CfzApM1Gb%q#GCdFn#6Ylh|vI=wq9*=#7Jh`Bg4nQz8!+o8NS<xGKd#*f-7XfH(fu$kf`;s8xJu(kF}LCWhzttspDDdJwA5kweZ=1bxvHX1aPD3`}m9onP$Vpapv?2RFrG<6b@HjPtCfX*|RsRE(ZtXR7&@ju`67T=nVt+iC9tGWFm1#)nkLn|EN7aeY5{<1r+la5o%^_53^xyLjmbYGv`-_SyGi$*<(=QPuzi-As1v+750{TD_JwJg_Qn#PcjXN|A&Y;+pKB0E$Y}^le=n?YgAB1ew;QSDgv14jWYKLxL(Y-BUt)o`g{zWK<O)$!S<2KujX&sWs<G6fzpId^pDz_*=xhndT1yA%?Op2bV!+LL3{M}H-nlQk=n7DCjo1WG2d3x7DK1okrT40p|vtl%D_(t{$woZvjF!|UtCF@L1=gjh&Kz$Se=OngFb9i`Ubv(`nNR9JmQUKCnDbmJ6hv}v8^}D*o_M1zd|M|Ok_lRjM4`%Cv`X~`^My;e3!K=&?HojyTao1I3x_{;r7`TMy#uN$P45rIQx9l+WP+!wv>6>>`IF0`;SY)C{xklDs-esUTnhcNXeY}(i+k!dIOge{MvRXplJQ%<|4>$uiRtpyK1`lIOzen7-^@KXmTR0^un98P0b8L7!F0n0mxeWyLK8sQ<^pKE4luK+R?rxgeykaKOV;SDW~Kg2_4(0y0ZS(Z@17a16si;R~#2Nt*6F}-)&^|Y40*36qy_(w-5Ap=3fC6*SN0&EC$18)e~uag}4)5wk$}FM=pSf7#2bR(Lx;2AYKtM?-^>3+K;Fm^8jIYkfNhx`>LDoYrlK{;=_Zay2*vkm19gVodG$EJtqJR=0Ku&5IH6ULKSWi%&>m}lc0{X;+!6xJMFet)UJq?0||HqAUNCd5y5aZ%gC1!jIP8YX{};!TuR#1WkyPFkY>S)bof2PXVY*+lEEkq87xOnxlf2YxNnnD9UruN!b=i9LOz%-foh28+C%mmX7M8KI!6Mo3J9z%xI;IEXUy!6_$gLXg~aDk+|6f6`16IytMsCMT_SkUy_N+f3!z^ID=B3DL6;I)V_*AUUl9pN0X!`>9^qqIgHL2$_;3z<s~7rNaQUnkI{zlMZWO-$5oVbNY@s%!6NM5Z!tQN6OxCafOJ9VyT^LkW9Zs2saoCvX89s-`C|I_JqWj)_D)0Z#hy$2{R9;PnM&&`VKsu_`H3YnwWslrK5$jhC+X@p1KF#|0(})@XxmZk4F}_Ko3lg20Zv|MW8kU^cvBOzj_&_R(v9B)Dj>+r<=fdMN4f~}&v_RX;3+s`}3m8`w1D+phx8mZKtg%kb#u|9Z-KG`j55Kl7Lm3;R2lrFK;T**)#PF+@;2oRI8%ufDiA)nxzPo~w@EgZ&-s9Ngq_Z&O4V9)Lclo|6U|cmKTuaoHW61k-JTCR;(A<;)$1XRkSjJbg(W(DUBq8_~&gomnrzBO+2Zs1yGr_?rZ^oq&oEX8v#=Z7KAc!8gr=-IfqlL-1^OPTC2q!CZd@zaUJFm1YS2=XlsvUA9SmgFYcNIlZep?~Qzsj>=y0m9lcF%L`{kuwz+Z=?xQx`9}5b8Wfb~ciMTQwKPm@HO{#J2(LDRh-)P)u@!GB1VVMKd+t@jP&DjY%5(*ZOKuT?_pIu7iFkc*A1dBDNrt@cJn$ZI*>?HD4>ZDUGq6zR1O_BTfRfFw&N1k(Y{^t{tWVpdD)u*4k6_KUH0!SLU7PZOuO#5fGzvPbJ;~U=%ONEJlg+7I=|w1U0S2*&TMvyh0rjm5GsMs?HmK4(L2w6*Qq)ionGnnb7!{V>}n5>bvq$CMY_I!Er10K6Ek=wDM4lYWk7a6RRF;|D_JP$&(j~AyvLlNIyCrTIBZ=ZkUTC#Fow{h~@F%ExNSS6$I-17A2wv3GMFsPlokqQQ0zxTht=6prwyzIzA$Q)n&?kaiyg&&7dbWjhID@zyDE%)9>a{Tiw?pMHX}qqqmOW2PY_dt9%3~4y{QWV*K8m5Gc;kg7%_Ag`LNh)CDe*dlutm)IEtA$h?xp(%ifggT*m&h+gRHNCbEN*ex<V{;M<vzt8|-X?IJQmSp+UR`I-ePJ?siq5<*1BfVp|6ucoL&pM%Li2!1bAX)D6U&|>R<NIUvQcUpm4w;7~Y*x0U(2`w=;N*VLX>#53Z{T0pU#0sn0|v*%*cXAMB^_u_O$J3-TX>Yec$pwQ0kRf**G8z_!JbL+x&eu-;ENV7RvG*a>0J3XpCohg1<u%{-H$;DX?g_oyCVA6)PSanFgLZjJQWlW>Mz!G1$0KVaLeRLx{$O(^PnpB6!dgWnVsG(%>u9=m!K!t&kw%=b%hA4=W42yVIC{;Og;8OL+77|kYoLk132xr2GRk`oq|E>PsS7s^%$L_qOi&;VqS~GH^xe@CdSv1jNKS(IuR>vBsiCGYMWu%q{mQ17lzrFC%|FQU(`C?`D$s+FREa&mNBTB^J<NzcZToPiCHhIOV9Q`AJEY4`T`Xnx!Lq_h}i?f?7tS<MpGsy(-_lccm=GYA(%P5l<dth7vgZFU2b|Eu`-bqC(D<8K$~En?0#X%nBJ+aRF6i_3M{}bm=&@|k<^LE1E|I>DVnt3_DK(Kl@(4-Nl5#2T3>N@O=_Mo>my(Q+z{41C+<CaFm&pb+N@i|t^;2f4=4!KJ>idEAdhg#C53Lo(DNE=xK-?Lk2e)@P~X`$txx?a0M|V7^DOzDq~hDYou^2`XU^U&N+}!^#dLKbhX5&34oR9Qmnm(7hdusKx!7+3CBONVRPZds+I~4rm(yD@l|)Irx2+JpjSBdt{FY=Jy=m3l``AD&Cv~O@8|yzNa989EEzD&26{A*@T(qq0vV-$c*{C$Ya8jjdkYPf)X>3+lVj7em*kq&L29XlYpz?PF@KJ)kZ9TLcCm?oJB-Ri*N8)+E2c8NirUO!UqS0^Iai%-(T3-A!C1&=4oUKa^Vqt4zYD2=x)w%FyCiVQ%V2QiHWq1vpt*@C5H*mH^m8~j0cf$5-omo{lnt-ZUOyBUTLWRZb0rx3Wo}dv6v&DBYKF6((-Kc|BBDm-oOmyCSxrzhJB1js(#O9<fk>7-+KW9aq-Z&OSA+(qlNXI&~P(F#GN*U$)$z|Cm^u)uZdV&N<M4RS&y6qL&Gop$<MHG)f?;`Tb=Ywd+8}vD@0Xo&JY8qt})i5&HsHtH@V>vM@Kx9nd1{^wE<apF-W8{P$u*kt{cU0s6$`(?h00bm0z@23(y*$!Bm{cbTj<kJA=}Y%}w_y1g-&ZCD0+_>vhqX_%O-*IYZi}d|{SmE|hA}rR@XBhbIk7A6RJ*!&3TSi`^^68F`60y+9|i_v=Uu-kaC8-5wQi=Zp!=a4*XixTKkcKhN+vUfn!ZgoO`HA@M_qSUJd`7K=7hbY2qpCpttqw&WL&1T*afGx#+Ub`P@k%TUagG`({QIVi?ICBK{Lw16FN#C?4u>kK~dT%HYzuYa$ZuD!7fD+<P=4%sC>M`#WMP=Naa5Zv#a`jN>LOZS3X*Kpf!Dxc6mslJe-3?C;mWksOIIv+Xpu)PmlVetEu`<I(GsemfWH%7Cf3B2a3jshw$YuQ>Y)O*sd1Q`(85~D)KMHukw6fDDg9Z&f+OR*jErtHOYKn`;Kw|A;O%;D2(vxtDD%nRAsR_)Nvyf^FS2Rac-J)|KVZ9nWJspr%To1G2FD&e&~uT1t@~`4<08=g<`J6Fb$vL0?&*(Iu2_K171Y*{O(9pbe1j=$Gc!iwFIUn9Iv=`E(U}L2WQY*j=y{s;5AJBbf4Xo2$rSXMMD+nelI*Q)WWzyAbIa}`5YPq4VrUA5F7!dOoN5IueMeMXCg@@B$}5hwkR+UYYvmDAko>Sa|2$SKV1H!N}f-WZ|GNM=M8oN$VI?BX<jz_jLWsQgn|mYlQjY3EQ>>2&>0X3Ny-)kbPbgw=inTXGGlw09-IPMVEp5|Dh|Nt%qps^#Bs|~Zft3m>e8!ijF&~M=5nT-J}Gk{?$oqTXO9UUtb!NH{vgi<2Anv&OD}V~X$r-j<wOyg{p9Ea4)+jkL-&%M!VsG{LYWQQ{7fi{$n5b7dDo~We$NHmqVf7!71$p^;>k%dXV-Y0W4M%eC2k)W7gDIOR!mjqLH85t*w@V9|E+TXu0(VNOfBdmYA2bRkEec(e)4J%XkSCi13bg6w5pd%oN!X4s=?oysLQ^;3R=p#o4VvohmytTCYv;2AH`twi4j;@j%K%Fd+Oe`v^l*MkGtlD$JN^PdPxPYEd`}JH*eIrxb1lY+gK#!%!J-7abL*bC^_=!?z0kJgrI2CTP7t{vcT;R5f+u0HpO~=G@bT;(c#T%?Ef!lLd9`;$kjOKgUFYb>f#9>8p~s)#8b*>d895SzU<KZ1984M9T!f;{?$}P!g$_jI)iNyRx>0+QAQU7Dd6?QYp*GeC?{lDPq82QvX}S-Om|t5*Q_fzNQ9eK(Z<8eEK=MArJvUrjU*vk+Tu>C>LF;=jdZ@u%cZB{)~(x*QRmJB`Ch7rFsUa%A9b_4x*Vk*?+nk@l=r8ZYZh%=<^XmZ{~DBW0#dk=EfdN1AQiI;HN*T$<D?HX(Ww=r2u+IcXgo|@c33X9$5McBgq;~8yjyj;!}8YeW{hh^m^Q89Q5_m(TNUp%9UB^3l4hSFpxMs{n_!(n*+$(BxtMW7z<`mVvA_q7GdQSa<0~zPjhG+cQ|{nmqrSroKCLi^@(~}cv_LDo@JGT#-&>aPM$>2tZ<2?(2i>xVo}Y*!fpc+6$c~336M#=okOg3b!i)ctknloD_L%aRjz5-YD?;MYk8vfAmD6!VtCr+jcbw&EG|UP#3zsZ>uraWdx&#F`jP84p@T=1-n<_HFi$Az1B4b;ZaI=Jru1ZaOxXLmzkUd^ajk|4b6RBtktEVcr)|sdJdEo4|OVB25<n@V0d0>pz?n&=LINJ;f=gPGxa1jTwMCBJ2TvMV4vcR;&?SC1Ywhz051sp)|2O?^?05bIqY^|5$K6}=N;jbs)H2n@?ydfwd|LSxpgbqsS_;<b85TjW`zKoy&a5McKAf}UqYu=Q{GgbM6ygRGZt3&~UU)bu(KuFs}#;8%@NZP9^C&Iy6jeA<IYRgp6ryjs^o3X3^@mvE^&6AD*EZJ%4r{=JBmv0Xv;>dhikPRg8IVCC$c<D42z`|D4(l3vld+T?$D@wuxg8cH18J7aU)SM#O?epC3Ge2Xkw1w|8nYxD|zu?6j^~mCHH4r3HVn{WSKi+TXCdD+rHOjD*X8U72pn5c1m|zb7i#m#zCD}Xet90BE{2d2a{l1gXecoF}jpXUVw{SoKv(CMOYRxe~f2o?i@7~;7fuAm|&E2D<dSun(%tUkorC^it0wP>wH?Vh}PE4&e7;hSb<q=v&K^ZSRX8zKQXhG5N5?X$W9x<JJDPN{@vO%$Z%@!@bKen1;7*#1DwWregOSEmlO9H9WQa@{5yuH|>$<GVRiCTpI;+}_LO2*5i^R#XL=@p{Ko!{W|c!DA_2nSe4y(RIBbdLH;T?D;o<GCwGhGfQp|1$suxz0^6PY51QdlUXtiuH0>G>M=n2*--puefqWYk3!zO(uag4n`L5pB;Wf*={3L>6m<13(W%_w17gS9<BQFsL|c^Ys|neQ<|Ej6+?~F{Bj6tSwIX1#|Hhq2jGH`0;uQ{wiP6U;1u*22#{WrdS;Q83W+5Z9J1KCe}Me*lTd-r%k9zqMRjJrq>pq)1l5oMZFDuF-6Pji_@0&4N96}s%KNA3MSfVptiEa-o~GYGxk$lKXZIBfml_5Hv(yR~a((QR8z9z^Uj=3A{M9Vt6F{rH9$Lir^<_#)1_Z-PCwBb5B75qLpi^uR5@hiNl8psNUjkQfshLS;1h<6dCN}{Tsz?#UV$icXx~R80X2a|l!Xx)3!>RoaWwO?{j(J#cxM`Z8X{wgKMaoSt5VQ!uUB*AChy!wZp5KN~-p&cMnN0@&3KJQdpm55Bx%88<zS0Bh-(iugwJ9TN&$cVY>LXu9fAj|Q7&e%)R)4Vvp%rL41k3Ww%s|3!DUM-ITZQtaBgv&kPb_zAbM0m_-JsK3Z+;p|!$#S8?y|512t-)uPs%+<^7}S~Nwi5JyWzq-iB9AE6vntEC^oP349!h}F)=;JQfFMT`_ST>brw{qfKE8c>ZP0ri`L|!i9?Khg|RuZ6GiAdoVuZKtbGe?5J8Z$%Hddt8K+2Sy%kDT$Q%|(hULj7TExHrugDKisjGe%a%VC&H821{n)S$1O}UrE@Q7DU;Fc5az3!(NNUP1U>ILh4hbpLI5-t}$;n-gnAE}E?{?+zI#l0|S+}SLCTb~_|7oo?CpP?K|=-jB|p(yT#OS>>(ykC1Hx6EuQFmY{Qj)_oU>d1IDZi%>)xWKyX9uG(tdMUw1gQVBQ;OjCADP2KtfKtQB5hsn6-bcnbF*({h^3S3g2FO^5kOmH9E#GRLA1iiy77(=ozZ0}E0v`GWBiiLsj-#|yL|7Th$7L8W%8gaZaQly~uO<pT@%kmEMg1ef!HSNo4psmZQaNRLKWpDNLW?4in;rMS__K<*rB=cAA+2KP>YPi&sIFs=C+pSw?(4XmJ}0M<Ex|OIF?hIGvH?6t0MmYoDT(PwVI?>~?-v1G-dVJq2%DTrxM`-!4VMK?{_&B<8xEmWA(yg>8*<tOC7<^}HqG(96itPk<JxBh{ME$fR9NS2T9B#Kp|8SSoW!2pT;)M43zn*3xtTp`k_68gY0@WxAdV3r#nKeyz^^mY0Lq?38Ns})A+m-b%xy-ouN0cX+Wiod`yt#fIP2xbX#fqdS*J^(+An&biB0uGP{kS=jez<m&ZB{-T~=NI<zlY-p|-!;ZCIP=vUQnF4V!9nBM~IZ>3gb1tnsPjSDuOqXyW)InU4O}>R*bVV`Xf!3nW<m=`C#JP#(-4!cM5vl#m6*B%Nwm77rfJd!hr-VqK)Cd@{{)6h2&dKr83bBrm!$6N$@w(03<|8ljssp}7tIn)!XUyYvN;H1MJ8!yf)W$9aoBbwP{w;|IMnOz*S-Xdu539;&u}8=?H{!`O@3>@VNEmJI5&?Tx2iyG$oMqZe(g32ug*FT>k_L&V%NP&Vt|ib>pViVN~6VtBzI*=fpgCxTQ@lzFd!dA&pxg${-9j$WfF6@EUJ4{l7W19eR6e0hYz*c+Ps;Fdf>ID?StGU@e6xglf5G8p7|b`w1*lpJ|K?T@6U;f6G@$Q(<QfvzUx0Ab-jHxzm%!`RN-J?cqoYlAEt?gZ|Fi=)F8;6mV(0itylqJqHSX#>{%-pW;GDA%6aHdu|JYni6+o#ol^FF;ieLJMDc{6cAXUsvlhx3%lw!YGsSv)-+CVs%9wG|NYg&XI&LRXit?=4ig&8IFeY0C|r#m92DI1JKA@Yk{#=#eX=nkN!5N?}C>$`+Su)WEeTk$fz2re8nYhjZ)?S49#iYWm3oZgGgd#rid0C)0nrW8~hUp>kTE(lCj)0QB)ZA8C^cuMwj%@VKVNiPRrC^gHda(aJLe5<3b%&5Lt*ZrEV9LDDz%+F|n^$VOBxFzU-1J_)>KNQ^B`pY<(Y%r^fNZcuD~(IZ4^Ejqcp3xAt!ml^)Bwgt5nn5l~Vi2+l&q90FO`PT%#<bhMO?IU%GQWuA8iU55O*H8p64IW!i`e@A#>7dn6xLrJ2&1B5|=dr6X!q+uH0D~SN>8)`wN*X!7AFF!RRT=vg)m|X8t9HKqi5@=fLJ>A^p@1s0jfbpno@MxJoDdLR{t{3m))3B>ZR)X?vj!5}6Qum)1)%RBkvNp5R00#z2P?&Jh))OP|MF9_S<Ul}jZAUKN0chkX`y?PZ(KDA=MeZX++M&Su=-tfW#pXFQppUU(*14%gd3^?K+J}_L)5>p3PU2Y?*@<NC&(RlHvQ8C)Ce$IT7e;z0mJBKPOk$>T&k>aX3?&H;ewil+ye@!@v#Q~QAg_8it3&PHM@XwoM?jk_NYV#Uhz9|G&5Er-gVyW(SxOo>M0cY-AC@VN!m?AHxgRGiql<(%a#pVhPTilWe(}>fM_S;Pb?R9hYZynEC=B|<i^a=5ay!&vUVTN<E5Bmy{K!lT8Gj%Q`^5*`jA>e+2K@Yn=i8;I>(C5N!xF)=<7nP1G225dx7D?d=EEF{VLA^^AwRPqbiU!y&`*j)w_%L^XLC}YDpx8S{FjF-Wvw}sWs7YJM@YVZrJBH>e!}6p6PQ>`cK2I*H%aF7vW|WmXTx~FTL<6q^By9tXvFsl7}#qAbS^o+a`+2FnX9?w{7hsJrCG^&bnP58lz}>#?fN@pS0=E8@ED<HRr|m~!muX`9D_*^aR{a+hZT)v%cWy{h#U1SX6+hsxY8cYYvT$dzqE};e)}z?uSm_~5I~AX+)1!Lp6cVMzd<CYA>|>I21KzA0dg`**S_eu6HVVSVO^{oN*fq+#qa9g+Gb{U&0ds%<V33LgX}?xtMG4PeIgmCZy&a!XLO3tg)>$(N~L%!VH14~8PzYofzbPJVlI3$Q~b=KvLWWiwt}$)W}{g2S*vs*z>(8{w2XxBCZGx7ZSsj8!cyZ|q{DUB`COoU;L)E?Rr<g6M!cCZFpL{!bv~yA5EsxoA6O@~W}-O!g5mf8;UJCPSZ!t*O`95GfZ^m!!=^$4LcJhfo8p=OGSoQGO8f1)hTqxS^rx6ZB@nvYb32E@DX!mafJ+=`-TCCI$22BmpH^=|ypg{RvYqt>W)J39Zj_dP+m;)9Q=uW}MjHBv`kob(&W&0@5o!JCgYE&z$7m8qW@n#gCqJcGo)~0Mn>+E&!c(-Z38aG$Yiy7|8dn!Q1*o=0^44ID#cSQmHb6ig*9TXGmYC4stKtSUus|PH3->;uAzvVe>H$_fRRd`_f7QaG_FW*3ZNN|QuH-}3Zuo!SVkR0SCq2iD=PwkdzAwZxoTjjU0Cnyu^Xa_P62b^}p8D;sqeu#!shx1eXat49PfTqmw5hBPZrLd#l!oIDa4n01;!hdj4nm9*DjrYd29Xt)^xc5Je8HHVQ5gnF)wW-9Y*9dq5lTGyJiigBUkUoXuSgat_2Sd>#oGU!0iBk3Vba{}*QNqnp!mSkN~DUD@fN||eF*NMqxP0O--^&ig{W$B$t)erSy1eMIf#no`ks!mH2_!F0Vo7(ZXr9(kb#*1?t$jm8@JG{q)gSmr8s=~f+4Xg$>X$wj}3VZV+h3|s9S$J!hYSLVe3-rbBD=1xl!|R-%_3869h@5unn~EoY7U-GR->%JCU~~{Xzp-F?Kj8?^tqS2ckMRj*K9R{QfTeX3F@}<#`9(gMv!vV``Bcw?lVQfIcA9tR@>;baeHz^XVLuXAciB`}-bKq1!&Twk;bg62)OJd=O+nQlZlY$ZIDwEIWLUJMa(1|6=h;SffRVD7g>&IMo&@jlEh^z)1V`2?%ong|O&NLgB)mUs)B=nsF80J`@^iScw(Ds0rJ1FWViO$4Es;zM|B~fJ<IDcrT>+?>{g&DWfNHfV&FJRAIRM7uozj;gUnOG|bH6@_k4l&xA&S%a=HleaLRfl)!_`=W&kxhG1xzE!LiQb}r~O@YE~t7<F_4<X6VGWKu}z_aly=(<7o!K*yrvvgzlWc^JvyiQz+-1gyv4YXf4MyxcYY7y!R?I<&lafQ_t$^AL8JcVG#!6ik*D`G~MW?u5Iv#2~g%8rEvuLq?tn0gP|V>NkjCD7(J!GMPwLe(Sa3!xV_6LI7|666U?M=#WjujDicfle~#k$klWa(xJT*{|CVgR8+hZ5)N{Dn~=>{m}~#4HrQ|?%zPA;4#K>vP$GwyT5A_zNWgh8D1<ZfR*Ha&7k=U%qz^N{=)Y-}vwQlj&G!X-RuD(XI<-R-Et>ZGM<~ctg?~)v))y~0eg9LEn<VtV6EZxtrJfU2lL`K3tjF7VY+iaX?O=IH4{(H8;Ujv)CuVfP)j65pVNt=zH^^_qn3a5NrP2u4N@IW?NPsjX*H%~1E6zmQClpI9ukLa0oYIBG<*=5FO2K2iJ^Y8)+1dqNnW@RF87>J39hk#`<4lhw`;4>BqNaP1cm1n`%BsJFTd&NQ)f+$^l_$E}dXVOBH-=ZLJ4nGPsYc+CFe7~UoZ0nJ!7{~=a%+5MTTz9k*h`BtCCb0BhA*FF=U-i9^17nQn3~<GS_$Z)ZDK*T5(%1@aaZy;W$OR{1Q@_GHpZsRq=jeD+i`(vrs-#inlg6t<A)AMgx}SX;x@yu?q(hHA5w4T2&4GN_r9AT+~vjVe<n__T<YP0>Jla@lJ_DeUz8;1@>xof5c*V9zCkXtR2|rk=K;~-y(~@fdxOqj;4#4K@BOwacS~~F5d@s0bIqV~;m;~393ld@`<B(f5D&p5sBF_mDHjI`-AiB7=;^m}Ao|LCNSV53nR|7i@*AkJd})eAlmEw}aN;{=rhD?4XjjDrE>whdS@fZ@(QIAlA404RZhsTw+8%)N7~l^BeZqxNQdhs<PIHmnw5NinkZg7qYZkqp+Y;R0t+o?C)lwMj_%%?}t%6^eA06Po^_$zpL14T~SJH7@T-=7}EMc{&S)`=Um7D@jO6}z-CGhEm6fBgfxUIyEM(YMsDk<Z1jFQdlrges(3MBmF*$0=nCT<E4KoFYqgbAKaYT2Gd7po?rju-U8#p3$Kx3VCBP>ZP;g*%Z?hYleR!a;mVT2QjtIrUMpvsHT0DWxIvu{J6gQ(){j=fXeOIPPginjsD^7NWnHW7Af3=Hre4&7|@QTiC@B!G)w7c8q|8Ay0h;i!Z{b9&Emc(pwu2G@#p&LOwo8Ds9o;ahfJY<{F${{k57Eg)Bp4Bx=b2Bf!Kf{U14ifT)3y-d`Og*|pJAf>cQdc3XRq`JYhIfJeK~4}}^aE|Q6xQv?W_q%i*5p!2pQNxrxBv(E7sSM|!~#oNaKCta86%e8Y(jW?jR2}9+w#812>5owgt;s@GbqFECyXSXfWr^n1th@qQ3p3AxJ;5y+TUw)Q~vu5Mo5@*)Lm0x=YBXB9$NU4?}uB0R7FwMagR6YfOYzhm0)}8zv-6ZB1h(~o?6BR4N9R#x)*(m@w#^rl=uDZ=pmTQh6+zX;p0ALVgN|ri;)`BuA=#4tX!j)OjfTQqp^LJ^ao6unJG(moG^XX0P6eHYE<9Rp>QC-VPO!S$oi^T@?j%)?_pNsI?q5f<1ahtfi7{WnOO*mJI$qrGF2LnXhH-P%YQi(@3-}IM`LSfP=MF*g|9&q7MC)HLi_YQ|$y}lYLeu>&-W<VU+8o3XSe;{TWtZUS{4<Da;wl-A<mr}|JS0Anc*}$AXB0Q9oc?Low0$+sO?f^<w-a-T@NFai0+&o4&DMm#xSyZ;gG6+_zF#|y={;_4Aq*PhusSKKkNYYrPWacnGN2q>T<Y}y&_0BX`8~knOojYeQ+vLca7`)!U`eg&?t6N0q0j}+umbdQ)#m>`zWY|%v9f68$;*}!)G#<N98VxQRQ5z*r%#?W!!%Hgf0TJ9_SZi^ccSnKZ2Hw>nDo_y;-fFfsTup1d$8D5(F8%dCWpHqqgwp!J24(=N<o%5@nGl{Ly8>1JY}a7g@yi62v{8(R%USbHPIm|XJ+il3DNV+&{?hfGH$j{QneO1n0La5p*3@&Y@T%t&Ekm>LU+F?C)7xz%OHD%5Wn5Tv8en{|oJMB@CIDGrGGf{H$;!M2iV&#0yp3^~=YS2671&c`BB`kCBx5W~Q9~WAfY_|URd2$0nhM36Tvho491WIJ_OLCuxYMq5-6or|4&$8y?nX78NhH&l0JWOG_cNKgX*jv`E;^ghSPH`HKK>JlsvP7_7y{ArUIkZ!H)L{){T)K;aPDsMTj|xaGy=>WehjN9l)gAPm)I)D-Fu8(CKp4zdn*gsQdTRTn@rtUPFc^89t5U*>*8#I7{(;*&lk*Wk;e4$MPPQyUgvXeq1X*r5>%WjsNWL>xDoK7$K=t?sb|8EDy1ugl#9xh1X`g_`Rmvb3@-Zt1WORt8PJMg2`QiE)3FdR_N;Omiq)$6K`!xbr<=UBg&#$;=XOk!<nB?6Yl6tm>4NA6U&o7|1U(|r@$-qP4P+<(`v@<3G4etIyaEvmb&})<VLI1`!{rFlb5VK(CkE96g3tzxNw>W}W*dSIIyBG*z-z&Hnv5zq_%5FRrBrqch~5NlSG+!)5d;9E+A`8(XsUPz6hnX?w~K=w)GjObr6NJ(4h$kGJ;G8U*-;bklzs^(u+5dRjtp3UY1d*3@u^)oR|GwxPGx+E-0RSz2Kwzr+3a~=r}J;98oHE2;sT@rBr_JpT=6mcJFrlUR2T(HNO;KZ%K01AZl+OLxXmXJ?$#=XMJ*&22)#g?{ZZ_HYt_pn04k`Iai^OE`lY>hmjMQ49pKb-(?-VTDR7!MC|z3dzy+6=a-9&m_fxa204UjT18%kV*=`>>O2buO1Oc^v(A_Ve%2|v>81_-p*LCJbYd;oR;+#&pa~gD6KRPW;YONxXqOW*L_B683Dov%<$gQ5zS`vJ9DrY1Wl-lWcf)ME;SDG@l(Fw_|ubYC8Rv&Y&@T<Zb%lVqI&u{-M=nlQ1@(be$y{z>PV9RF;R{%cNAR0(Nz!fA(B&=IINQ{m6;<y2+t_T3iZ7}cGM<2Gkt#z+|nDos392cj;0lN7Bczq^;TS0#1NKhB-Z$;hucp(~rd1`U|IC)NhPeK#B(X8zaOJKE%tLN$IUDnU#NX@8#DK#R7fMT6hU$FXtKr!P1EFvfi@}prv1j)8rKwK^7N0;-jJAeLL3DEB+eu4}UQQ^N<Fk8CZdUXnKw6CUQHVvVOtrS4&KnC1c^ARItoPGFSZ~xd&hf#t&0=!Uh<J<g~yqO#+8gDAt-?NF+@gQ^DU2LPs^UcJ?3see&Wax<f@`GJnIDZ4M4^fm(XNOLm-ER!n<clWg?%g7%CD&itji;$JSQ5;W{faI{9)j^`%r_gZ1elEx`#-~SoSG0(lGw7O<01tVp3GHXxUZ~pKA__29<k>LqtiNsPn0|OSd{W6LCCViNE%RUL;@F<DV1wB$q03%6nILVF}ggE02?PM5(qSZAw--jLj@w55$iHE-ji@-M%!D3y3jMvXvJJ=y+o%XiZ2FiL?Iq3G!Y1}XqfhU)oO&1wnpS{dHIV%cw5e=@5J(-OIA%;y4J3g4K;mzy(4Wo3(v%U$wnhQ(Y2$hwWe@q1}^>gSVRRJ<x)Lu5IqzacH|r0@wn-MAir+I>&Beyqo<VH2XBT+B2gQEYRowqmN!)eK)<6gnnC<B6~=b7tcY3D1U$rC#!IO<HC=AQj%ec(Abu!!Sq|E{+d%Ol)8{q%k9oxY&P8&iLGhQ$9xCZtf-$G}^o?$^khH)YdA9H>F}THp3<aN4(#{H?;g>9KIkRnP6tazg1~gnfvpP5Z6v#VE*d~T73+p4_YAFVHp9S~Yr8DrvzcByZap)-DU|kv}3NUVo`;>tqROo8`m!-hvuquP?`bju*lfy_g-6v(Fa4JT=jG=BF3Mh@k)<!`a;w&sx(epUxTBP3?J{nLNab1RVtiAyoZO1=aS-ijCiN-Y1jWPI=K<Pmckz!Q|)=ggS0&nGIwuU|N8D<)!t2s^;aaDFq%Lwe*_JdyV8Enh2;)*Bhb7^jq33)p2>s-`?S&zg9r)*Lu6-rS;ZFIgnv0FUS-*L}gX$$Gx-%{!u_-9i`{N%~VBY;r|AcN18sf+<4dZD!j)XeGxOP!+>+H>wLX@ZzEN4}G?Q+XV?RKH`^rjR>+Cmit2vu-x!JL;>03YV+>*gbmi--3cIBSzuhx7##?L|_Ka7ZI#lZbh_QvpgUx@SUiKCYigy@xBui@khal%ftc`_3^3`9X$ckHXcw_NUXp_k8zp<cA8;n2AA&lVZxoh=gD59%daJgz?@gY%KHBZOAY5P5vGy<x0LbxVuGblIO`^WM4vR+2;r#!z&QDo)Xl?!N_|W2`j^^k)eq3@Z>hU=Z|Xo4!w^?>Zzt_Mi(VWsZ;n$0r+KLnRRm=Of>M?*?5$HV2slq9?vGAD22L*&&HAg_CO=nv@&mu_i1cA*Qe?!`G@SyoN+s<zxZnu)eUI9q$6RBQSW~8KtK8H`g-T+N1bkF=O0#`_=yPeXC}En$FsG32$^}$ZcsPCV&d4wbnU9;!k8AYx3h>^Hy{;<QNdc#uU~Ll<w1BzZ8Eqr`P<m}bqVyd@l+~bcFXwADZJ*ri7uKL~{s0Moik8A1@EjDz@uu@v5@1p%MLWHyez&W4mB|SIDML8;gDo(knh;G;7{o>iUe$$~_6+6Ij4x#%KEQNWS}FPSo8HkY=SD<AC}ihsV6X1%rev?`g<OZ7WJ~Vdsp-AJFhZ(P7JG31JX~68>E(k<hQM$^rrxKIsA^dgxlBmkDM>Mlgnfy^7QHomNLfdV4a=beTZ4!x@FouK<63_-K1&!jI<L%iP;JyYQ<Cu}tiy6R-Yl6oyUAVH|D_L)#L-vR;8f^6)tThD&5n(m*gy+$oc*<qm^dMWHc+P5fJMSqf%i@pg@6$Oz{Y3euFS9IrkWmJ;99JXnBnON_lhl0E*2^||H@mR%jLTRDMf(t%q<fFmsv}vGb0oOmN-v1oS7hDn2%XV7=~-qrqK><9gLIHcJFK0c!JBnU=WHmmlKT*9>NNze}l0=eQ0jpkC@`iHcS_?E<1;J5RUhfKFY9E0#&7XGwhH+iIVQ~p-X?r8Zjm>j<sS^kO7@Qem#P=#$LJtPKhk!z|2X~Tn*3^En{HK7Dtl0TuII>^OVX+!2yk1D2vP(lqaW0a%~B`2?Mp@o2zsrj*IQGlbO*cvY0WtIU@r|n9&uk>GYHJ7ynJ7D_9bg%Ootzr4t)S0ZT0IV+~MhJpErqym1Oh5xl-^1nTBQGF@d(qt_e<K7JL*^d1S6Fb5aYCVos!J<8m!eS-)%vTEHdcq7!ZL!*Tu0i!L$&Z3~cMryeg1<-+<OapUR`H_e}Ro?}4OK_*qfPD>|x4nI<oiAW<=u0=k8eH)T?4VS%<A;^+VI|XM%U0A(HHZ`V(S0Y4En1|6BUy1ov=UhNH*7?bfU3B&%Gz`SnPA-}t<<+7>0ft?p~#2>+6Q*AcM0Ig_ZIvN&LvC_L|jcmHEj9qwo1lqRlXKv&BfC;N~c$cya3oyhb97C+7!;AIRAL;<kAqiZv|_vC%SxQQPX6aCPXZI%y^`9=3HensQj!7$tHo76<|Oxg=nRrgV$wG{y9klh=!V#s#5j(^Q?lgz6KyCP5KIVv45aJ?7p;RpkFTuA)tow2_+PsdIA3CAJC1j%FDUJco%`)e?1q3g7oe8=}o>(X*|#lV{Dr**4Ur)1K^<lP-Al?&dq?GTA&Ju{6^V^Zm~FF$xNtLE4JX~fV3($^{1I&Ac8?uJ#tbbT#MJ+p;<eK%{AtbL)e4=-i}QZ^s@fJYlz%XcJhfWq1+fPuH@0-Z`KS8k8ouOp9fWM^m-ANTm5)b(w$RC37hlqWE07qc@7L4q5Qc+(lTv{Ony13KtBxdB(sw$l}q$QIC?{s(yakU?y?>P<AJweGNE>F1f$oUB?zEluj0^kN(U+A+3=+B$B&myK09kRkE{?3VFOHe-W)~+v+L!!SSnVA4ru#xnbt=)T(~Bdaa+%Ip59&)ET&TR^;5i|&j>AXnl#AZ=9+(P_E7+G4Xbxbl)xn4ANo_Pqa~!88M9!capzZUPhUS!ftw*l2_|fpvc7&Xb+I5nVl}O-OEdsm;Lwa~Y&`&$wNMBF=$iM36ei%@%@{)`9KKWoijDA~<<0d_F{mx@D3=`oG}l9ly-pQMc1l?x2Fc=pat*?;Ypo2RElSc%9!ucYyt}YRL=m2vqa9@osgPPB$J;_a(@M3ahiYu}gbiXdj++iHlM~;f3uy)J!0$`=wl-;VVP7R`-eb==&pR&!sJtogSD2z_CX5-mJv4Xhf?ku_ro{e2+?`z<sd%NUBidc(bHyH$7q9^O8gwNPwOYo*);V8bqNy(u#*0?^00(0ca6gA0q-6;EFcpuXmBn5{g6uu5CN=?bAR$_4czP5QUMFi@s2$Sgv%&a^ybI;qs@l$0`)x<N?@(X)Ts2s{O>H;qRB)L$3`%#ve--ze)~Lwh?%GclSC-TN*86XdRr+ZCXlJOl3$?PO$!d~_BrPVS=K%P!b+R0-xVCzY0L-l*nXBnOm@tBGILp?rUvPpO0`{@Ig3L;z2}_e&nkYc)ANq77asA8Ax9M@2^IkgnnD&;M49ShccHY3{2s6lW9drxYL-5imq|y?{0$(1doEo`kkcUtN#tPlI$Zx!SA)`VxFQC&2Mb0mZ=(!O73gfzKR^q4Yr_j|sYsO!NQaiEP0)#}SYYyM0YE4}}h%OGQDBvD+*pZ<wgY(pkLeGRc$%MyU5(l=?hbvL>xtIZ|Hr&pMkel{ze(!!tL6YpkaW#Z21-N=&ZD*^i(iOsUK?>{obRe(CY04=I&<CKbpdi>+kzqd)Zml}mSbvZLc_m97l3SWC#&~!Kx<^lf411V%?Ekk|O2yJ{7D`_3q-#?rzEO8&H$5Gf3QQzeh{0ldf5Efdwvu)$TM{NL#d05hm*83m1PAEh7C>iNI(H(2bVl;!gTY;NCCc%SNWsD?CDQ6Faagr5&EE?B^FU+y#pTg(n5}=P;c$(F&H8H8uh;3sAWqr<!vLb~F2=UO-&eA#sf}4e=Ra}aktC$0JkwjUuhB?lVdHGacC5-3;XLr=&Ib%`6~>VXw2O7W;mE<gR&5qU8aY%C4<p+u_(xWY76{arAzlA1Z}aiAQvpF;HCHS~U|7S9?O|lHx8N=W@+D(j6pWP)Bk6nJBBDH<E~WUOpp@C1$rR#=>e7C4Pcn=c%AX8Ac~2iiY*-k&aAuV><czGzwBjH{Q`xiDdtE@MVFAiUcZ3j6jzTAW&*xnZR%Q+`lQ}l_KR4?Ip2NwPG~6k-V;p3GIF4RNhiXVJZbWw$n9*Y|`L<7@({Oc}I~FR{&b;g47F-YUh=wa!4K<jh3a=o@D`t?&-$6ezgM0ZY%k<dqSgipU)tjRmo>&Cl`EjrP0}0${M1vkJ7~IrKv|t05?1|)S?!!z2$N?zp=4$yilI=>J)N;vl)WDkXuVs$r2HdDHbw=gSfj#%j5eM``AMYRPFkm_Nu<`(cUi3>dhSgF=7Z{m$m|nhUu9Nw}BaCm04na7UOwsWx(S>r4W;AVxsA~@!W&LR2bqk8OHtx`Yb92?goKdsL=Vb~4b3O&o^1N<Xz$cgD3T-*a$~T+BYRB>2s0vhZw?t$5Y`nj1MqXO*tnfWy2kb_}qi-&j_TbWU_F$J7r;A4Hya1q2r{d|-n$>7jTLO0el};Wbb~E~ObsUDmiDvI+L=H%>NsMGPrPdi6IHjQMDR%zt;SA=@ANf@4*YR<PsS_G<n=Ar}!D|-VjkUl9#a^{+qY=yqpIt-MHsc>w^xGf7c)`Q4$3Akmu4hZg9q>4>I^++6_QLcvM1}G6NHC*POfx%s5O%)jl%w8v>|nSz0P(+s=XnBW1sKj!SL2N`@4=z=d^zaue&-4POGI_=$Tey_{;XKR=nI7icW_Nltq{7aqP$5Mzz4`}96PWOG9_wT?+~VvTsz%$S$Yqc?!mMHz(I|G^RX`B%H!N!4;3r@07&l!&?Q6V(E#7~q|5eU08Tdp3YoJ%;X#b`=0{vYI3wKd{xEag1Kg<IW|uE}kB|PC(oBe3H$LHBPU`*s5PAQidYV(xJiw^dEh)@15;T^gr+iYtQU{CkfoL8^779=uJn?5Z(0%2~HjZ=VMQYv=L97I8H(q)2FUx@n5tbz)u(VIP)u)Of9<k|uCr2}8EA2GV4AqVrQT~07$tZ))_!5IcZ|+V`AQFsSlt&=i95*|a!zp1W+4mWr?G{5#1txSvQ=r`;VrP_$Y}xG!XmJqSRf)?EMPpdB%u*HQLc?9aaL-iL7FafXlXN8EVl1W-*+W&^uW;umtw+_CV*jDkMz9lNmW)mYQ3pwuULKW%;gdmS11H=`_quD$<L)5M#)V>JVo2}zU-Z%U2F?1|tKD=OvoAmM^#FrmKsp#FgrvG{Mq{CoSl3aqND4Z0Y@$=uEaI}UVRaRc5f$JrQ-`#I*(c2xzXyx&RXEx)W)!f$ui06^3=_R9rRlB6OwW108$g*Fy5~1JXzpE$X|w5+lIrEdX5i=i4F(^w)6!uy>hno9y@!?RLfv@DEvJC6f2`&ThZ&^oY!cn~-J!_<^3snyINt<GfS{Rv?7YrLu7)OCm9@3g9T(2A5Ni}2lxQk^8l*Xgl*25YkwCd_qbuvT$i^0oU7oRGBpzW)IQnU;cxVKEkIJW!QPO0uX-+a)zXeY%z#)Gl4(N8rp#n$q8>lLZ9LRbsb2Ucovw$QG#<C#UdpVuAcU4?MO3%Ro#s_)7{0Hdnt%CPR8C4)YH}-^Fh3UD^x|8R4+u;H=qG!ru)O`kSO8GiI>sFlUQj|=x*^M%<OXsTzBPRxp+$yB`q!>M@s{qO@cy0z0Gsj(_DRysE8D*910M-c)=*Jl!{mDOUEHlFUUDY>7%ovzhGC23V8kqUh3x)D_?TC?}V-8ISV#vY5St~lGz<_G=zy69WXh^<^S8G7n)l-C~nW5?RVa_Uk63#z`_R>;@j5IIQ!&z3H(LvKHWql3N+zoCadwjtu!j*#sES;1Rm~-CRcw|Ov&gINXK}lM~%M}oCfy0nGH$3#KZw^_WSTMwE71H*|-Rr2uV;thPpO(w+0j?uGue5m6`M>sx7A1FXNzB4MH~^=fnaQaau**o6-@9*F>{_=CNGl=U)%I!xbZ(KgM0+htM9*aTWs)6@=|d+4J)hL%gXL&as+K~ZseQN6rE@hjt1>X-LqIF8IllC(3)(Gy$uK68j_x7Nj%^@A2PBN*BD*JExAqwMrGx1GN^rFgRmj26pVzgzQ=o>Pr%`KAR{bI~q9Bb>(*h^ep$8MNimci|-|j4D4SS_r^8ltb$TrL}w$1xHs%i8LklE8Jp)E|RR;coO;|7Sq7eYN~6sqZ$L*M6bXE`6p)A9+!VKdiT$@MjQ#Jo=mJ8>Zk#6);{Ey-(}Zy&e1s=>WQ1C1igtt;YTO%zL^=G_#OPz-4>i>F*PM22F=5%%gl2uRAqooIRHkh!gz(tpgV*jLcXFd~<nk@TECAW5dn$i>3`WW)e%AcF_be+)+gjDAosYAm4q+j@UDNw>V@%REH!gYc~|RYez8VGbv4G9=S$8x(U#ygQtW7+ub9)EfL#D*uEZcQmf}FV70_Hl)2EAh`{gxv&$QzK8<Tyy(jPA|D=B*@d_SlX=s8Tw#T@xky+*IDZ47lQoa5E<OZo5s4pzm6<M={!tYep}`<{VIp%3oa((bU6_WhgzX}pKj2F(1+re1xY9k|07-sfCEch^Ct}LgJ=Q3@oi6~DVu2cyMiIx<|D82-K~*6B-nb0p62^)yO}{B^kQSql#6bbio{vZXJdn3iGeS|{p!7^(HTu#?@420IIhNC=Rq*qb`oF-JhJGcT24LQ~S%|Z|2pAbo{a+KG#(Y|`-6>$DN_{-3tAzeGk*i+20V62Z(SB-10hYLJacVJ6#xjj5rKfiAe`_+RN5Fe$TMrid35cWv!&D(r-#s3QWNkiDP+p$t6B0ZR5Mc%U9~L84{BccL7F3}ZAwEop^v5`vo~)gC7gX*59W0{P77k}Ah_9n>^*8C)<1Qd`$&~+99HTZs$U6fmfJ!QJ^U2G;O1$fvidaz;`^23KW^4bSX1D7~NpWIqk;gyu&2ESjG}{n8@)s!v{Q>9M>Hk%fqPbiNpmTiX5}@vgE<7ljtl*2)t0c}O8e=o%Ad%09IPEpiQsE8`8kSw+oO7s^%FgxQ%qnk*J;(YGB0Xaqv(&&#&V_-G%6?5;P=eV^lVWNam2<Gf@B$VuwqkZ#LoKg@7_fBAB+u&x+Rr@3(b;dx|7e(b|AsGJcMZ(E1hz^ksrx2mw*p|V^#r|n&76Ug+5;>pqw~?BIMi)9q1m+M0FH-H1FLBQW_5)f>X#j7RNE*u|DPH0kBPO(!@%;erAi33Q1tjfq(vGXkE={Fy=auL(IbNw@f#oy#xgNTB7I}c|I?TU3;#h9)JF6p9L>EVQbn><5MO?MI9JQBu6WBg;U%q3hkRG(hL&{7SPp%atlt_hH;nB#22N<y0=<lci84P=?d`}<M2_yh&TVEygu#QyXD&B#W`UCH1{4wD)3-XIN|WQja<W25>sQKxjpIYrU4=)Hd~h+T(;qdfai*99iN3EW3rFogv)FL&)J}Qt<jFI@w2poNc)=lAU987CBt*`iV9ZQF_K@0KP(*99fVf*B)*xaQ>&&$m#J8WFse%$^vnAN)oUM=W2@ceEj_wzgHJiuA!&FLTHY0iriVkQxtMj^R``AYr*M;v6hwS^2;AA(`e@KrSK6g%&fTu_K(VN9FIYjCPgE+l13CW^apEzLhM?!SV%R<KSnw&10X8O43oit>OWT6zyoF*|V+-V4bU2!1NE=b1$XgvvN#BPh!eK<>wq#D~?06DxAoFr*p0pG{5Cu^FHZ;D8(V}=EHwk-hN)R_s)8q{RVi}PH3@A^QaO)I4Syb3+_7u7-v&diRe3aOc{MPwoek|@;xSs%H2aXR{$Jq7dWKEmju$rh;;J@Bz&EAlt>-fsy^EPaOp)nrJbR1_VZhZ}3l;g?=L+vVHl3!jaTJA{M<jR>lc@D1rTj|@)^`7<l9KupHniRjn{x}?#b$Xygb-h9cE_xuE)roUX)DVPTs+htB@fFYz%`UiCdq_dd=3L32vki`Wlhhg>Lj#KLw&AAJq=!pmNsfv&ioh;53ZsFS`cC*bIB7+Lba!{dqcWgFkHTZEKth114c2z!%vv6cSj>PXatBWrW_iVapSS)0)Dfn0gJ&7AGHUpARq=$wsl6m`sj<&XCE%y9sWzncqMER*N0Qeh!-engWb*Kx)hWW&>7Lr0D7{RyKD$%ikSMD&#&YL)-zmB%!<$7S-Tpak<A*RIU9bdIoW8$G#U7ONWN_cMHBu_Grs0dC0Rq@^3NDY<vyXJw16~G%LN#YbOjT5M)guJT8t^4Y)tQ4mA4&$Cp;R4av-1I)0gmJSIEOEWYO_y|C@N`;~N0x<S;58ZTxv=yR$ONW~><8BdsWJTv8*WhEzDLzW+8@qIF(-j&bji6A3%a`yli+~|ut8{x|1$ZK9Py7fG!j<H8HX2&o&<eD|0kRZ;6v@Aohf9Q^j5D?Ipnqhj4Fh~O<UHo0KArJu_$6+P~2#lR(YlLWyKg9*;Lok>B}hu-=sUJz9)S|huH=sBP^*~d_}{X<z{+E`gP;`qEpcgTH``31UdNPKz+Qz76?M>9pj`iG(J@wf~z+ET^rD+$6=rEK}hy3RejUzs=5VjJpx*EmvU91pTzwXQqoX*amhL(3ivX3?Hgb#<0F$>Q&CMmPdE%E=pTH;=nlWj;5qqW-(3;|6!=NuNLIa1$jd0F^yLxo@`AwS+F9y?_Az~ZJB!lJW=_|0A~pQFpQ$ssf#^he-U9519f<6Q)P&A&XC9p$P$F~xU=uoJqt!mbLzd(C|IPuG(POZAI4?0Se@SL9eA)hMx&o{EeZ$I#%I%e1pH<^s#O&_tyxlKbbqYl5Dv?OGp-VUDFp2>Jo@-AsZo9Z<!(fYZF*s#t&kaj7OjYe)OtX6b-ryc8X|+_d6!E+gyZH5@EncrNMRxrU?GWwALNjbBb?{xCH&7^U>zRnVk|e`39D#v+LmmEblykEo4Znar$EE2Eat&b-QHQ9i83Wy%N2Jqwb;N5$<w}Zs7sA7J!-=5{tF%@n^;>;t`?f$>Vlf7*5E}YY%xJg)m`*6$)vaYVJP?h3r5)6fRg&4D{3D@6-D>LOMU)aNl9lO0@%aJq7~MvldO`Fa@(PJ;vj|?yw3$u(;U$Novzrt}Vcih9uja=cl@wnvlc2T9TW102eyIl=&o*hy8j^WJ2@8-an&bhY?b06KAOMX*-(Wu*ysVC3oP2200f@t{iT+xW1&8Kd6~UiHuJI48_Xhtd00)RD3^e%tNZvEmdyF?>T(bLYlnxjN?_BTUI+Y<r$aonxr)BvVZ5(6dX5e0b3DHC02J<c*qfrz<gIg_|6=T3I{(fJvhCP%?N-Zz4Hf(al%NrBLfPAx26SsqtE<G}ho7rVNYU0?pDvOx&(ldK8@V`kClNXUoR!0=hZSRHR$&48}kL7A<$akGsNcY7qJi*+CGfS-2M9u1A3iPEG(~Nj{p3;#Z3UCVf)S5;=oS<a=PorpYuL7-~fsriJLU;4YD^osBos1Kwn;gXA85lB*-@5DH`VsHBKVK+?IBrx74a85s$Z~HWFW#=0BHTauhTo)utOX{N^d9s8zN<zu13a+S_#a|uhksa5gchR$7L*~B$A^UKb=AQpfv+6yaOZVw$+6)l4PsL<g9_cJSd&8T1zN-b{monF{iX6c*Asu2A~I;<f|2*w&@<_cq7S1ThtRMwrNA(bdY7{cSPs%W3P+dU^wg7Lze4&&Xrfe4QGTPn?hIlk2{@ybQ9wH~S*?QpUtu-r5>$1#vkpCD)`SW`4w{G+jb)V>KV;6rhnGGHB*NR`gX!Z}o7L!|&5JCMI(L{QGHq6=)cnEyP-6RtPW}1BU>ryo{FxY>kS}D5out>7u&hE5o!l?k=;?1kuve=rZSQ`X>C0y<;#|2zWgc)9g9R#=1<S#p=Q|8Q>9N8|`q+@oZx)e?A^e44Syz4`<R53=x%+{RO{;HMeH7}QDj|b_N4Ps+*eCAavJfL{3u|%}ca*feIp~E!C~wUD@vnTak*jlJmT5kabgS&-dLnBPTR>wd*J%Ucy|d~<aJZZI;kq=+Bz91*sc18^-EnL}|Fzp++k?0UzuZ<>;|FxC`WAVNa{2be{tf9Mh+GXSkHQdCp+KZ{+t7?Al%cg0Pg8_<zJFgbFKIlvM+#uO5Y}S;cXlzcwH)-kr@Ym@x5Gq=aBi97c7$^zjrf9LR6ca{%>|WOf;{L^ygBz$T>FlzWGTmN0@6wVPfF0L0zlKP94xF-G^iZ6-YiI5M7^(A(DY#Hh$!NZ0zh8}QNB8==+p;mq=~hNjSuX$;-dlO__=B=vAgD(h+`soN(1U)>qijGY4ov&3eMQu2IDi59LWKxJBestN?N}oo%X}i1{_%3&5lPS9mWLte}Awg=qX7<Zwm-8_w7rWbK^?&Zf;qFQ6knaR*Lvw?%%!+)7Mhx@>M%qJ9l?cZ$*{}w6&PnJQPOG9uc4CF00Q2AYU(bq=4%rg9=XKJXA6SD%pK>FF&I><OHuKaYA}k$3dJV)v5m%lqYFInA*nD^z{3h7n@&sD(X}*!{EfZzbA4xVU(@liOG!A6GD*`t`dVZcwCh+#BnCwlnM?*EWq9jRaoHvT~n?u+OtXfYG);~?P$c54R#7Edi3lPI_SE-VmQVs#;`F(bjJYK@oji?c^S?<<KhGy&tg$W9&JEP_wO5G;KlRrV4;k=uMzdLW|IPDy+}m<J#+_${y0@{=H7o#--PG7!qvYBUq?${^{jOS?gir>_1huXr#J<4VRVIr3ErMjkJx$Rgjh-*HPV(>Tb~k$j}!>${e7M(zd(p@QP@K+Wg0HPV*)i@Y{;`RPM^4|!~32%`5Jo-z8l*@!AjUFnRZV^7de6qU-H!MC#y^~+F62^3zE@`cF~nq{jucA7!xRI>446#6-Uw}hgkoF=wzvt{%9*U`;#&oZg(_z{}MM9+?C7&0xmKc<KzN;`ZTT2=fa(Z6qAuG*Fr{1m#l5JX_+()2F`x|PH9H@?g@9zD&9yA4XHQ^eJE-xFcsi5$1wfhFZ>u~p=BG}T)fs2qq~weDNKcw?EJBY5P`?WY;6E|+m3r|-!i?<Z>57ICh=+(RBuN2YnJpsVQ(3k2VYULJWT#}FxAzl_rd1Z0!$3RVl?mkzc1xaDQK30X<dEN2pkG4=zQ|@74bGTP#&X8L$YM+(RZ4<RvrQ|5*|Yg@<@gnB|77bvi)3av}|wtYAf7Bpd9;(wKJLyxfV@#5C*2bA?*Jj21=G6(m<b2kGvzkexL!tvC?=Ze{9)IE|>wfPDLdF<l(k4oHh<nA3`+!5@|caOc7ko_N?(m;L4c&xF|+T?G~^nKx(r9si3Sz|N2=CykG{iRJDYmyW_GM5f$24cXOq<mbP8ZiyKVuXwGUk(wy<XzL{VjW=5QCTxfyjpUFnK=hCBw!+Gu_As7r~@PyR-RKQDMxkXYNriqVpCzL<-<q=cj&b(z_TV7kh2^vJ>+1Mg6!yu<40rC;wVGsSx*$Sv6nyV5gq00%&Ww9<JPAx4EX5XPc)jd(_f_Mc~pULCgX!}PpWTacfgESI7Qt!kmBujyqsTcuh*!+ir_USg9%-c1&(vvyeeh%wMm2Z0k0e63bjnM{vfrkz}kc&K%`nbb8v~3F8)uAbdG1v0!xEn8Y6iHy)KEB|57xS@n%M{1NAadR!T^0M2uOE&l^!6KY#2TZUsE%)GN|fPp5{OEVLp*<idk5n^1l1B5+!i&X3PounG$x4DXSG#Pb5Cuh3aA!$+reB5<`Cv#+evbBhZ8a&RY^^?4FyIBattZHd2z{+3DuYwgiL)@T1t-7qx3(hF5UHTH;dE}i0Tq9RNDrT1JYKK(8-uNbHiRc^;hhs9$fae+BK9<`LGU(J{#wTO?c4Kj<5%k<nI8u1mjG6j>0d57bkD$Np-E&VfA4Lp^gxgSyeDBRV`*k#oI4@5EU!AHLD_q7rRvCUDE$=t2$c&oDHN&F$>CHzl5B9+ep7LK*Wg{!VM+N)gxw?5-26%>$TqWfH`83a5Qs!y;?{hBEaVoLpy+PT@*Lpy||P;2d>;F&Tsh5LdMCaHzbH)EH!5@<QkdjFCqq`Fe3$Bs1^5t#6paNqa}&pN4R1WmQGLVY<%2L2WSF7(&tE$gWFVr*66LaSo6MBH3a&A)9<nC;(*S=v|kgWPECUxO9>EaOT!MhKV9jb1AE~ygS7_-lnP!Bkd$t*7S);ba~?MZMwcdLyl%>lTfzhyrAHWzkt_nWq>MvDf0T7dJ$d82FP@sRJ?s85)qWuT8W_mbu!EuIOu6OoSDS2n2F5aUVxVK=qYM|Fg6>W`IGUHa4|RL2(jf*yQa-H}3SNOzJ5AaFg_s^$g!&cXPiGARs`Shk8Hio?8^(7z<;Rdh7(w<t!{ZI`9OxvJ3b8XVU1QxaJs|siFP=^FKa0E&uE+nEF_i_6AarNn7aof5y`bpuKyFMQk2}ta-K(SxfX<&u+(AZM2|Go67{oe41{J`Pz;mlR73_yyXs8_u`63>D$7Z2Cb)YQ1`(|*2-rEQ$dk1s1mH4J^_sC-a?OSa&>EoVtRc&ZkiQiL>8ALD_)nAzUsYFEiapOj~79B#9L`R9p{L9zB^{f7ey6H%$%-otBNTQNAxaNnKJ~YBJ^d;%JsI}Hhyt^S_B~gTrU*GWt!klJ&xy4QvT4|+KgoNO7O}C+)L+K_`dAkB@#ae->VUXXWwj)6X@?-beccf|si&ch2eXa@P*$KhS3jB%q*BhikAZxQe&Cp+`xWog<-cB_FV&S?^brmlfcu)!a`9ZDMTSb39ffFPO2yR6;uA6FeXYi^yo_Wtd;G5Uzxy8=cv?-|}7{hv*k#SnLQ7S>20at*C@b+Eb?3U%QCE`!~Ouzb$BpgWilH~l<1B6>;+0?QALCyCg_PE*~NXwq466xUjk?#Gr=7j(0W&sCdEl8eNG@MRG@I;DS@YPN2#0yEjTa0Bes-(*3#Dj-=6isB(1zm-spsNEW2<X<b|0=%L3wC5JuPKZK$K-}>^Pn(nm4*5e<?^~e{@%I}m|5smP42ohv6^_N)NWli>~Ibd9apLwFz*HwU7iw~M%_7zs93Ybh#^SNJAG2;boIWXg;CxMNr3mt#&3nqBDtRQSA(V}HJC{iLq&{(DycqInL5xenQ3|y_9;-O@LKP};Zw-v2&x&_rHE(R_S!Z^hYZBCU9B}hM!ax<z5_V$=EPt8ChXAa7u7Eq#1ZThqKMJ3W44aKn?Y^MdoRcwYrL!O7+fZUaiQ?YT)S}cIR#M5=s@81!23N16i~g#W)5IsUKBnm(8qy0)&Xf~d<hpq)|A?{#`qYe%s&y<D9Q;k{sZnpi%5kIa=I*}l02L!b@40y6YEm|QLlm^)#mpJFu23DN)1k@1*#*4MWP3P<I+Z#Dp1pT&i62HZAuNNtPO32Te<`W+vZiGT|-)yUck;@GfCiL7$TG&@h}bYoQ2^wmY%@4@W*(<WOEqRxWU^e2pOsNGI8P=BpJ#cV1_qL^4Dk(BVe{@S}Nx{`{$E-vm2A22H=I|#|*(0ucSuc_o46A5Qce}oVFS9jbnt8nDH@^JT;?WZ65qs<HTGzCC!1tAbF6bU$3V*=C8-eBc(}0K*~y9H(r9RjphV*TQ0}(TI@iK#|!@T|KN)>^>9|kC@UTon1UT&`c}?&*=N$j#1}hadC~Xb1*mn>RLaC$*icLl5){!E$OUc6LWLR1hAoXZrKZ}^>Jewlot#+x2UtW8yJS+H7H#nr>5at4&1^EAG5Xnm8&L=%MU-O)nbx~55(5<8N5I%x=^+WbL3=yh!eZI>`QWmd;!jJ~uTB{o{<RO|JPeJ@!=xWoD-EK_4B84?448=SN;=9h7i6$2h24t-<4d$j#X^P0Omv!xi(q!4(eLZD$`1nNMr-J6+W-YZ%N2v@JWii{@=l0HCTICqMn<2;FJNrp1-OgBB^;ACnI@Gar%uc`BchSuK?`P@D66#uYt0o0x-+cBUII87&BGl)O937htRQrF&7o|?NgM*7#v$c4$j+?VqDx}Slzr8mH&$mfLKvk~uoBCk-2tUP@gCEtA7FRf;0Nt0F3anu1T7EgbLeOJ_qUOyvj~e)5@+VYSt;jvN}?CY&d-p!CFo%{)O@ERZLsrT2@`KBNl851z2<18@DmRa-J$s;>P#3Aw<8dOreo#k++4{>>UG5rP&yPSaNC<`-ce!$BQQ28|3B*FEk^hvc_X1fdi+b*pMua(?)Njyl3Tq7aG^EYUT0^Mm~N4*xPos5S{2smBSZkCY%g9Ryb~1Zu|_p}mLhCIY}NjCtGW;k>Iyj~m6~r1z+hSk_~Z@s5-MK}qM3lT{XkeH*$s*9EQrqpPp>gHircgA97$;-dbb|Vot1$rpRNjC8H?>p8jCTAIIgD^NXS~CVQnKT19uYxvYoAs3+eBLa;<c?3DM07@Kc|FMytw_6t$0g6j<Dl<wJ^~<})t+sH0xKgxNnVbwrsd><!>Y;{eUX0ai;;5vw^xIDm30oX};`EL6o7P-h32z7(R~1iXp+odO5Ud~j$Bsy1w$m~h?QHLv;4s=P3iX((pt{3Op=)s$Dl@RLK1NX4jxVxP82ARR}7rx@5092i`+<Z9$c1@iyqlwaWsVcnt_g_$9sEA|>?%U^rzZ+{Qv#X5>+rKI%OTrk*_0k^y-(WHV#K0`#?!tj(&7L%;0Gt}nwmRtxQ-s`0<?fa)}22cbD8tbQ|C#7>Bc|GqbDnnt3y5ZW9b=taIuyHbUr*y};56sEh^JEJZqQ)1sZK#tCe0{|3O|wM=d0!&!8@n!t@@%5!^3BGIyRj|86j5jBJA0S5(AtMQ9ls-ZyaIe-Kw(ATsbzTdAECl0V0Km}mytR!0R|t9Gqdu2>hCN0D}(W0)KZ{I|7Ho4JOM1ERDSl{oqB=1$zjm_46CmKBoj$;`AIMuqVLvt18A8`u$>_Vi+3!x3_>aw4KrNl79SS=LqL@TKIP9wFi*|PaFFK+LNd?uq_(@Hsd3R8ZZ<7Nka_?u66FRM8B~>~_H69~>MVMRR(xA%8OQ1$%TsJ!Z<hP?!-|5ox4KQFmr*$PRqEK{uy}Dsk>k2=anqLi^ax<!9Eflh4|DlonA<Y*NE}AvS7D|#N3!B#Mb}A_iVM18>*=A#fGr0X94T`Y86K}-Y8bRL5F00ieeWY$z=w!{*|!~2_ES{y6_L&=PKjJbWV5XoepqV53$Hz@*9H1fwtdF_hEy*M-Zh7j{X=@BR`p^H5Xs2)-)PWxn+2%LOd+h&b$rj^-~h2SiZM(IF-Y}4Z)phyjkHohAtql%DDdljFQbaVa!Li@u(bSBpuC|&y}2186?~wsEiVLfdKeRg4m_HC%+R%JF$U^-ElX93yZ|fRYrt=aD!9Ech6u3hg=M0`*2rnaO$~r*{cwuf1siFVXJq(BaubgW(xFF}DoB^mHlg>*K)YY=H=phXuv&^(OmU6tIH0}y$-|P^B{tjA+y_J$(7axx_krK=q)l}gkhPD$b`0EoFi&8!&f{GG5FRv7{W|%CXSi_CvJmfu3UO(rGC!P4RM0dU9Z2F0zl3e4Pg=A=ff`bkF$>hr;(Q$s86CjKYKEd(d&bKRlrc2iU_<mF^8IMM276meFd5;8am-{9Q?Y;sy_{puA&N-0I7rhY#4*f0xN`4?%gS+yrb1PJPjXc%)c0#3i-rwmO?UtkjgMHTYE1)<E*9zc+)diKqJHB4|C=_z?KKWDP`(jsxqnc?B1C?QH6Oz`MBM>XP`VKBaar$UDF&r)Xc?vmet>?#CR|<#h$Wzd%1YsC(*|E1(yg(j0HY>ct;g=ch`~+qYR>)<rR%0u?7c8GGZKC|pXjI21gMJH;x4>1oY{Cpm7!RRkeRlx&m-9U##h0NZ&?ZsJ1DgVRzZF@WDhm%ewP^E4dyXil+D*62PANAO{=08muAZ=gWl+0q2p9|QX74ehRpdIGnx~s@24s(OPECQrR?&6Kr%s>Em9E-z5X&OAdnrPJDk^3+NDhn8>vRcnt;@dV64HWjUl4a7`Kd^+FgZ3!mOmIwx_?JxlHPCI_4q}z}v%<m$r@a;>30O>0Ld*rDt|8A$7eMocqNioI9`>jCGz$Po$a2B;`zYcqjOVG6I*N71mP+znN)CNqF~_cR&*Bi8*6l8v&A%o{r-mCn4x*^~`RA`=&>_YEOVPw8oljTIJ+Fq+?nftthKxzY-yK-dqn@2LDmu`ln416=W`ZTAK4p^4j)iDhgKWQ_iJnuA|hZd!-=ya{_b!uS^EcUWif`E}3n@vzi@N0F1d6CheEbFgdCpYL~%8^3PLn_&K2D3-A#qbNQ;BK*C4Z8Uw@$XhTDr7mJfDfRY76h*J`ZDsm3G<1e}_Xt@f8H%k_Of)0EL1R~ZUo_mc)KB&+^?l+x|P5PeSQ^4`*e;03}k9s|f91ko~HvtZf;7D~eF9hC#^i%xp^n@0yk1Z@V16H~s-t-khB0sn-;J4%w?Ga`6)sKZObZh`ylo1!vDWI0HfZ*6}W*zI25|7xhqM-XF!h8TLph`UDQTXcS3}j>hhAJexIy3>p15S=3sp>x2@hA`~@<Eh%;=YU!DW2t4@cK!pW6k453yxdA3`e*fJX*YTo5vZ$^)!An(A@P*pnrD(#V$G4e-ZsWI&4oC6Ub}1faQW_Wy#k1<z(1gHI}SE3?_q_b|AY1Kf>!4!?r{WEt%|unKD>Zb68`aMxTj{9v$v)ewlTig?(G&_KxEOxcsQkCf0WHvc#W5DW4&(un3COE#>x?5^Wyjt+F1c!n=E;xC^Uasdkh8Qnd3NkIVdQ@6bRwF8b}B%b#ws_yX-rZ!of7PY<&MgUDw$6dn~~>={6Wd}c>g=`D>@$NAW}eCA?6aqV^LwcrQ}Ho8EX{QK!@2Hr)>NB&VyK40piO8g)S2z&dD9C5a%CE_&^Wl^G<3G>2wBe8*I>+B4|q7%s=DOX#hb5Eo_xU^0Rf!sXbqwe&f&d55orko)U8nJl21LLlQ_%Q7Knob-OgAf1k+K0r$G;|3fjaZYo$V62L{PDSX$^*+*yk^Fea2j=MWrGOA^nyob6j#XU!laTnLeCHkUh=Al)lykt4gu~`XR&BMDWn@{|C})ou|?W6h5ES;WIvS$Nwg*OqaBF^T$*=vamJ|5#4fRRP@agP*AY-*GgUKJg%xHY-RnWW&-M!=NRgL;|8#iKdFwF(JykVq!bT=BhJ!%shgSR8tB=r4YuLl>zBSU=jvE*2cW~5Z%$e0d1fXau!~+j4+&g^L%4|>3qA0-fx2e2il1QWZTLT)OC}Sr`bU8c34c%ww9YC2t$4*=AsEw4@<<wR?d55CU+g*6tQ~`$FZ_}4IqJZOpwpS+V+|1}orPPUb0)Ieh6osGRV8_crsz=cp4pBh3Eu;%BLU#-&@gSMgX$^8jKnX8AG|yFJ89dlcA4vd@P9IdjYp4~O;+$=}4+hS4>Z~p#hDmo;opO(ZBzaw{XF(2%(2sK0L;GiWQ-jw%TBH0XHy6Y61n1=Hj=o9f^n?J^T7npp7)a{I2)@c~fnR-sV*z;mXD0!gAh{|04$DmEXi^aT0`CCF<bSOoP=&~NSBo8Rt4oRe4np7k`+^J16C$n?2l0VBK>n^OmaVFwsXENig&Bf5a0JYSSshe8Yr+{65`BtzVb`Fnt!c`DI^=y`FwB`w17)iA+*ZefnvxmpP&Dl8?Zt&Igh=bFNfPd5FHnO`{Rh+sH89m1!3%+aoc%uKf<P#GbBsQ3LAq%442>q{0{^)R*O>s(Q+GH{!jvs}y?tUFo<N;;HQgOGx9ZtHj%jn9p9s_8Sol!NF}@9mmCw_XdxOkv8lq%KkB*dsOjj*4a!k&Jnv<4j`gidOJwGe&xdQjF!6X#$@k-)3p=v__I<Xy3x7FE)pV8iAuAUBcuBzRhyCtQT=fH4O_=*Nw7HuX!5lhaAQ?zgJ!Flo?uWSkk((}dW+vW{B`z&Yfowz%gcLs-7HacYDmpcR5;BuSy6~zr`+T@fY@qTdXiOp=5f^W--;YsXRUpg3V!Ccwv9O};!)(^=Mgz@T2_MR<N*5g;u;Y2#2Ez6L?HN#dEwv4M?9MK`Rx21t2qXtCy)bO<mead#H@&RsH62WCMNFf6BmT=ulV*~+u;l&0H8BN=?$Ic#j{H*VpoMlw)(2I1(%!t{3h(GJjOoRu*N2@5<ZoTb=e%n51Ld!RbYC4X+O;?E@L+(UC?yr#Jdw?<IG#+E`+91v~Fvuc|nh4wdaYpSDEiSHbzxvt|65CDL=7>DlQUkk<97Al1#hp8jAgFg}f#jl{n7~Cg9mZPQWK6ihDW^;+)cGM>kBR)`wL6-sw!{jT3(}=+mFeetZ1{85jMMu-R^#A@^ZGJnNW>;?R<>Xj>8>gYY$!~sRD`D59aB!>ON>988f|kv!0a&Eox1p)f_G4rs{WKiF&z6~!rCp93SjU-mp}uJ;Yf#!-ZMbQNzkSN_dk`lXbo?_=?+Z`99H8&sVIlVtPZyZT0n>tACgQiakpz3McDtc1fB5JJ}U&xwpPf9w=qjlQL`GV3mXotWM40}YR?|%gJu(?ilfX4-f}!Xc4Zo*Oc^Akbc)BM%OLg4O|GMZdQAF=nmx`WlZmK4;w$X9u8fD)*Om$A^bDxRWg^pJkHvdgp+vqo?fUEu25{->kKiKAM$SCqFq;v{BOOL3Pp{}Asf#*#rtnYHH^>#v+Rj|Z6BF#WaFkW7xTv2IcN%%z9syxuJvu-RNmp^8+j^@~W!zz@X<J=$B`H5TWGI!$!F`-2Ak$IzCdBOsfecE;<iTrJ?|_yTS`f3Vi{3S9kICc1)=(Pn$gbY|)_({AnUIQwBwjxqLavD%bf}U6(#O?#1N^Z_yMEst%IbFum04ABcyB7zS|m&1s$|JOBeW@WbDAb|3wqG>ZkB4kI8edXGBT~XKDPp4f$=5Q!G2ImJ@YP{^}cExC>1?WpS4Vz-I3|%zwDzx=c>;WyA(NdolU1Z&7<46HO-7-H-r~2btzl@`WP%ktIZr*zQV*;?7nRK5rJs2Tr@n?dgOp+(@dZ^Ftqfr9iuaw&s+rZo0QG4P08S0Gi9V;s-8(}7H5uN<SSqPsc<uInzhIZPDKTN{z<!ZkeDWw#^TC!`k}?1sgl653Xm=U#5f$2g%bl-Qkb2bMl<)EhbG-)M*Y9~z4(;k9Bax1Yo3sJXs@)?EeGpp+%{d=Ps}{R;qhqw>sYuO5SO;RN-50=9*h$~%t;FS1#T61r`M&@_pc$pVi-k$aps2YPt6T8YCZ7~m1woZDLX#W3b6(d#iCwz51_Ul$nG8*o8@kVpFwruvB-(eWi_k`{pZ6+;K~N1IAXW~ED2vWFw=;;vSBrX!$Kpf&&U-W1&&%uG?0+wgL8jMMFx#*{8H6K-n-Df&}s{(p(|l^nf6Me%S0UF<~*qOjkMA)lPInjyry)A72LHaF`;nTy|rZ8FA{OE$&TTbgZdsx7z9i-fmo&!rz7*$M(Xr%I#f9${twHI9kLqsGBEq|{Kj_s=Fg-At<E2J{LN9~`T5-qZ5pU@D>S!CXgZl#n>3omb_;UHfE$t+1d+eLLtA3Yd-(TjN)JN_3v=xJrfuk4(!36%<z%>0StB*kzYLIF0|Js+le`Y}5z%?hKXI?eRkIs4rj-@@lV53`v+<Xil!OrF_;l(nNM#M~C4I`1Qzykj$YWwOb_{G1QNje6V?@^_UQG!IkP$D!!^&a+aM^YDwmQHP0PIhyK10)6PK5OjHKeDoVbf4BEOIy_6G)|VIa8HT=@;-<dVV$cLz113xN#Lr(3<a*fMxTQJ)F?uSd@@X0N1Yhd5D6%yN+Yp5EKFN!G4W+`cp$P{L)lmD&Juq5G#gqFSuV2-e%dQPRc*kL6#{~yja9i>Vp6&gxmin%(&u_Gt8N;N2)x8o}?pW?+PCuZ1S#nT=Xw`NL~D^5f(urRw-kXLC(&pT~$Jx`a4POqlC5X$g8a<zry=xoi#Z?dwGD(c^)fM4ng^Ii8nmhGU|1JGr0dFfbB_XbGWF>Qo2o|!3cnjV$i0y*4sNDELX~jO>%SJi{5g*(%%R210F889Kp#YBq(R`63;je;kIbSg;MtRiw*$M=C8wy51lYlUO8O#Cb$hg7~=Ik9v?fFSlEQ{WF$6HGW{FX00v$+U8?Wxh7|V7#Ag&ybCVycNh=Ucs(nn!8I;XUIxeANXp3*F3;E$BB{O%E5%*r;cW!_ulyqpO)6+9_rl8GjWCKR_<akfgn4{?{>X+H$Xl8stciv2DWC6zUx!+3yaejQ|uLk#i=x;5R<`OHGS06ScZ5fko@h=Zdc8Q@bBIKYUwnl*PkB*oCfsm$c3`UD9SK4^CU}zDFvAJ6VWn?JpC;gMawRBTiEkdU<l=JjdMf!G7mgC$d8^D8V(pB&2%Od!$uP~>qw4?M>+?4u28@1827W$7@_u}MYosqlC;s7x;=0h{jKIRVp4-7j4>i^s<F~E$d<^h1Vc7ftMzH4uQ`kD`_M;8&BCc4%Eo{Q;BmJ~@+5}PUY_%RYiQ4}{61t84=!~&ZFw_z4DjPvVID9!})JEMSGz<l#Hr1U&)#mDF(y#wZ8a+sV=Z4Q?Ud@LigjP+v+laodcj>Wf_-fCQMg^b@n@{!(D>FNuQu^OR<jTc46h|RZd#pA})BAgStt1nX2E2@exa$v?<Ld-pV)N?z!yIbB@qY8t$M35vd>u*IzwSMZL2@EqJH`Z{H2BqO@qw%0P&%2$^u1lZ9UVHZ?_(!9Pk{sUiJXAbS19$8gF@yPQ%(ge_zplg60s!t>gqWk{I8J=@+0}eLD*sK6j0PtG=Q?*%K^=o!4;VxSbAh!F9D-L0Az1tPb<x|Ezz{T`-pmv#Sbm(SsLb;##cwMDTX3EW1j9Pyt1)U=Uvo*BhjrYv+eXh|3=KE3RPg>TW5&4MI<Sk^;eq0zPTX6CoczcZ5WEEOC+b0cZlPE>)#gTZQMn6oD2jp`P%S#2iwMLl!Vqv#alb<qr6l&GXEF>`tPKUG0zKHmUBKZBUmQ26YiyA%jYcA6!=La*e7V)-(uyfd;ZEo=)|V&=mf)@`h+2)}1$!`&<vAE0$6(k2ajyc*Wm3RkXn<%IGNUomrqrSJ+b(4Uu?erl^O&GP$=0VvqLDOvhzgj?dKmM5%eC~J<GSYHhr?a2gkekaCJY8xRaM21f?%UP1%0DA1$hJNhVzyCs$$=mQ|`Y}4iMxC7YH&2HuxLPt1lvVLiN@(2p=d2;kpm-a=Aba!;0Z;?OGG9#+W(DA_779&P8L_7?C$&*j%<$4FYjtjAzh-7=)&U5{ghRhd$VKF!yo&ItJzu5z!p+Oq_ydu`I^3WOA8!lDO2wW`a2avd<SiA7V88^XHer=kHuppY$-QEq5&u?%qjeQo!__n<@nsei)-Y<Nw2AovULpVaiP)$K<IPd>-^7nrm#lnW5p{>G6=fzW2U$`x0jOl$|LU1{3eH2;+kK+wzD)u{apiAc?AvIT1K^oCL=XTX@`%Hxd@?JvkFL?Iq=72>}wWgezfp3e)PoRbPrttg+iPPBUkvQmIg-@{IzyrjT2=u>%NS#*xfpZbX_l5uToYt}hJV`}50{d@_+93pRmxkR}x(io|_5_w@_+<u#t5;7x@IN6~0(94>-ssvJ{p(nnWg-G8+)Ut(@XNdmPR77C-V3ahb?m_}0}LJ^7FipVDNL?RLAS0vd`m@5i}G4~cwFmHEEGKS6++OWzHl6V;9VY4PQrjBPjoW)Tn&$&X$+|>?K6z~^|1x4yuV~@fl@C1|o9^_WnnczFY4y!82x|BqMVP|^YX<wTf?`6jsZeiQr7$TcU#OZ|vUeLN8IlDL};d9I!=;@d8;IQWhg22NV^ypNN?a@n4SBJ80hmoC9wIcWTqB}+F^`-y#oaDF)ofsdD*w2pM9rJ&E&o^gMT4`QKfGVkEpN32V_1GhH7xh2RWlbA)1TnWD>UH{TD5aOvpY#rPWFk!8Eoi<LXN{y&#~72`{#aWs)&;~IR}Ry`YE(E5vx}iv{h=?KZFV~G$rvU3-k4vrMup;ovqpXzF<B$#D0Hhu6dI1zC%t_+hYL+`{Ja%Y#ZSoLxXyh3E-|=nUF+S3b<x|T5tOg42wNm!Y|19N5QZPIr+Oj|TMM=-?%_PguLz~T>H3W>J&)(%5Hu3*b+3$>X=?A%v|7@dB2_$|42-DQqlnd@LgVMd#hEAu6rhj5q`OQ8y3bW&QcG{%7?Y4hclF4^;*%IpDZa*IjYeD0y|k)P9lJ*5XjmGIwbdqU7KR)S$Cg`3c1XR+JO^cBrckcKp-?Ck$CU%+FdxLI$|2GwXtp)tgO{NpzL%2y!?>;*#qM%U^6sr3Aga<J6Aoj>AP!<d^Wov40}-4%w#+<i!%8zQJNAqd!l#VS8wefyQ*NS!E><Zeg!cV&cqfgG&-!>_VIe{|10Vq9taHZxZaCYY=j?SuqlG`OOZi}|?;qd$#-(IPYn{}krT*|`rR?ynw}cd?Lba6T+sYEop8j$E{P?y#$~vcY2&ea~^gZMDn<K1U*<r_qP3NT2){k+@_#S;i{LA<>N_P7%XRIG<?CG`IZu<0_S_;BK>Az1YpNw#}l~hij-Bf;z(bgF!S6i)wa5{|*BV_1tHvQPov`QNPW1ZB$qjlQ$V^`=8TP3@7>#sr!tMoTvdvx|lDXr|3!lvLTX{8W4oRWUEU?}d_82?2$=R>E^*ZvbMPKD>qoRGlg;m;bO!w04P`kXg4UdWX^3m91V@-3|Kp@sILlgb$({D#%(r68tz`8v(w#hs`yix(I#FkW~QY+^Y;G?h!iK%e5m;em^}BBvz`yYQPB4Hw=D=sk8N6PZfW(348_IX71lG!a03r8BEkC~VR|G*1HvGdmL#8ckI-<|qY}b|>0&CzUm}uT^<IH{V<F>q;ER7GpA!BFB07$oeD!ob_H&T2)n)#;C9Mqp$l^cp-Q07Bf%O+okG*p!lBs*N2=#)G;P+N04>QnEHHjHLGyN@x$<)e_aOstaVPujX~`&2{ax3E0LU3wYC3PtK)Qu!jwsIT&J&7Rh<CiGQ?ptN%)rIxY5Dj+@~Gz#`!5BAu(mxM}DHSp|}z}U5RcRIk1M%ab~`Vr|t>U6ul{D91iJ==uyUD{+v;X%_l9#c`6~xX>46?7H5AG^T*TlR5)?tYkb~_zNt7m)?i-XtV1A<Z0B#aHuOb|zaTot?-1RNO?)T<0;wb`qIw=0#Sf4R6&wf2weW0hHb$pp%Qe#YydCJ&nJ{(cU0Ea-=Fa58JefGwWI}P6(~ffhN8kY701YVUsenBV#SL5r4nP0`gD7c~4;(abz<>dS1x%p<q!nhS0UDsBbZj|oA9^HN9+Y1Ft$#cjgP1`bn$T(lREAH+zLAU=GpEK$|4IA*aXzR)mp8s&(DxkAknZ4IZ2|e$=B(3BEQi5bFb7#rgNPt5K^}vl;Ytv>F6253>{e7%T({bFETa*EZ#k{+R$K#|Zm=K#zinkKx5B{y83t{**P(_Q(7)v@XmXIGPIRa`Zm{?++fcl|w=qd36HtBApQEcWraOjY548(1N3%(VTc0)y!@n^oa~=5dc;Ip!26zNA@G1>tzgL+!8jrc)G%^-zeVl<H6kl66Gd)-G;5qQzisUUcAg};~>~J_72nfR0{E^QAF&83!zVzxdJ{B$H`Z!j2C}VY=P}+CoJIIINYmowVo>^hX2gVVsBCoU$g3vzu6np`47nj@OlHOxzkjO+gb0_eI8NXQNe)$si#?xjqA5zGX(r00XP2JA6@J0LYaJsawQaRs*?;ZA(&(?;~e@YrZLVmRG5wL)P+t0%o8fM<~)0XGq_j}tK;iPW4yT+C>zMV8u_84ik)xADjX=%rg^?-M2o5pCl(h2FD?zX`J4Q#0VXr+9wJT3J(TgsmFBSR`@$BvLLh|s{n;dlr<Xi7(5A}AQJrIYmCNAn^qK)m-b8ZPcAP?$`J)h)aT7u^1={vWBGZ5N1+9|RC88U}bn!HpYbm^~^9I6!0=8V~@$;b4y77#|f-fMtM*!3E=N?!6L^dmSJQ2w+0uLFG|Bn79kJs5lI98${%nq2Y36G1=d0T-_9ES=j<Xfd}?2Zwv|;7_8D~X>eC%Wq(WU&qsE>Ja^7__>l*E_ztD4y?J<FtWQdY&})V4-WLI-38=)E>9rC800aOeqd)*49ukfO@_;xX2x64855yq|)5?#;NQAYJNJWGU%V1-a0YwA^1_l5G06@~!z~;ZAx?m+Di1pOLwrgQ^r5uQ7l9lPuQIvnDd-uMd-ltr_8u@<+IbE#Hb~$ok_UYOB@d`0e0hPvWf5OT&|1WQN@;})~XbNitEF6qGeDGNQ%zI#(tX}ffM_NyesR<$P^tws|vfS~_B`*%HT){l`&WQ)kCK8%<|KJf8sqSLj%5s<SG)7(v4;w&Ts>J5Jhw2Gs#QJ-}chvNM5h4N&QDJ2Kep+}b30y?|%_RgAR<yR41(tard&rNl?g4hZa2>FAn*xR3C2C-lX|R4-J_{#mV?h9e1{p{(B!s`Y`joAaSm#q2O)AKrOy|mL__m5;78}#unF1P#3Yl}2$;`rZFJw*5hilbj!BqzRQXspd?zi+$U?pwVz1UD);Y@?Q3xn!hoip^p2@oz9%&t2#b*|GYMx@Slb(z66pnM(pt6^^!__7y~i{!Q$z_Jp_%W@D0Azv;=x)0dd7lKpx4C4tQv7xGf&x76I%s%kbm+MJ2GmOFY`*-@{<T#dvnbbfuF&CUW!d~`I9JvN!88!?l=1~Zfz4!;CBYa4ety>g?vu6Hc7w}Uc8EiB=gKai3*vtfZtptC-3sn6}FojK`!nAHuF2WR7^j|__-jzp+igD?C>GmX-$BFqbQPhxP(g<$YdTMvC=x8fM(a%H0e+LjJ5;k)ZD^RtgJ~vuP1-pr<d^P>tkiko<wV0XVw&l`qgI)ru*6zdo39oR-W-_71BdSj6;<?%?)!u>00=MHAw|*yt2X#tV1pT)s*fMvYZS^?+F+bZS^ZSrK3O&QF`wF^fgRvt79H`smlslGp_1}RHWLmtpc@Wl^dTsz<GdNJ?yK?K#_dfE;XPkkQH>sKd&JC5u=W3nUE%vvDZAFbE_$@$a{?}BQKdgb(V3Z;jaW&{!pE+;;G0Tb%ix^Z|TOLLVvX!3A@fv?Vo~5Ey(mWF6M9*T>EEb!mDePO(N-iWRoQ^ZtI%He^1U<~!9NhRVL8rqJm(kKS98sz}hsI>GUujs7V={WJ%5mGQ(WE!JMWBwIxx_MfF+kkAb_#CM0I8;toKs@9w>+d+>UPAjrA2~CrU)yry?J)*8>7`Yiniokr2KN!IhQf4v=;DB>+GVdP(3i07lszl2y5mkDQ~ziNzoDVHJDLN{}Vnc1ZlR6D3Sz}c#V(#cDwT?(r)@jq;W`qXN?<4eRXT?V!nsNan6bie@$~|Ng`y2Bp?yWTwa@X-;kR-FFtk;L?HgVJrL_Zqcux23GmLP)tBT<r2;R4no?|`8eAWMYuF+wX=gB@H}&d2!FWNxkAlUZwnHTiuU<z?39C&ZGA*BnbLK=?ci23L-W}SU(F<5mRaO7^`+Zes$if}Ej^h$z)xpCrL_w0jjRDFQ<`58nG>F@-wD#Fk;1WfLDD;%v5&+tyi>Vlfr2Or4h@Kq6H-l-qzz|1@G=0p%aWEcGB%svb$m0t0h&NaB8+aSC1Fxbu6fM#GqPI`QJv>QCe17^Skdy}3!mx0RV+#Pcz&xvD4+V;NW9<}ptj^1Y8lv{ck39s0a#!s`_y#I%5JA!<ikv_&+&Kl6!tu;zK+oQQ(5;y?VCMg>V0~v6;MUX@&qI=ld_ZGP>XOEMA%<QE?PpNAj?QM)Y#AB7|K)y7>B-QwleIt!o)m~`n9@k1X(g8OdhSeWoyq+XP|m41LJDH62<U&5seX_AT;M2saKsesr-~$cIjpzE9DsWb7Y*!+F#|StzSUsp!1vN;IKDG;QhYlH*HZ@^LF|J(IxAt&RXQy=OTED)rO@6%Gb;C+g;Nq=!9{pE94q2G<fRELyf#BM5=G-_mlmPIaeMtC&Fs8)642h|XhdI5u<BZoI<M;#fHDB-Pbi7p|0ERMJ%U~G#1vzR5~+4)N#ej4f}vjAEVr?XhPu}tyh;BU8hn`Asw`%GO~~qU43*}y@~1~<L_Qx7tvL^|6cM9+o4<n-Qg_M6poop+1Z~-8`m{Z=a9b+4pw@g){>Pw?!lQrh&h;>v96Y*9-pP4?Q-R1=+G%3|*6?CXkP{^-i=_!_axdb0-{7ikt&qCdda@887y0se)J9#_VSZz#!VKv66kx+oTi}>&uV76`7Wn3P2cs6guwn+6xSX`&Sj(xuljlyuR)GSzc?YN?m9G(&ljwnZgv^fmLr@8LlIk3&v!P>jFT^=IY{Vu)h-5^U{8NG?BykByXZ=LD*ibWIh6DrzaTn85_K^LcT!L-j`TbmSmEWpF0+RTUJ(nYqIcor&FEkegKM6=U&VE#{>Etf4H=~$hauP69XxPWnchc<*o6!0*2P1&s8^B~)ty4bdPlA2?9wWG$O$h5oyIWT6uP5-r85R9-&Mhj;vlAh8S_={Lh^ffTr7OsaZE@gOL#L_d<jrxVwRIehXge(|`5aZsk@axaH51hwpN%VB;?CR8q9i(`iOaLVok~W?+)Hr7r?YHF@OrwH1W5p^wqsKb9RP7#bV#~5MYJoA31Dax!s6HJ*o0!HeNVV@;3%f(hzsjJQ<%cTly2Qp*FS&Twz-1P=B~$@5bO5Fqf*+B9;w-=vo^>ig>i}o_&G2WxRRju)<3@?A2Q4m2O|oO$2_W8D={_nAhBxYkzpaMj{L=gn_+0T6dmzUl-?T&h+F5}gHoaI?YapI4{l=ogzEsAbkz|_*p$6+0Gb_3g*#*0t+#SpWa<i7+e$HQ_}Y+J6OsQK=yIaJnYr%X*gMv3P2#ea1h~?%_#ThvmR1SJ*MnsXLWp!NGg!-&G^A>wbqTN<xT&#Vfbc1UScPL@bDp*z;As_Thyh(KtRv8c;nkLwyW=L}f%B98oV_ZRBn~t~w=*%c=w7pKG1QVR?I;<3AdR}c&dq8H)Yhp4r{VIX?bks{>68`%^YC`~CrMkCjA7bd1m+EDv~JIfd$x&bXKi&Bl~`8hTt<@|@SG+}>x^;bVPUFeqhLc9SB8^dK{j;U2}pYM1$U6EAzF0`3b!2cQuT5m4UD^>xSW=JA&M;F*CAD!B=lhx@R3HVla=Xfucx81**IsfJ63b)pJgQn-(%j8$A-fcpV@9T99usvjiir{^x~+8W!wobN!J4XplXC(tAto5mgFY^2#EFGR6u7G?h{GI8nz0HWzTIw?NR0E4CHVuZIxw6JkrfF#ViUt`ThFxcCv^-<4vmUx!_nC=6qn%9Gm7)ortO+kYz*~(}-k328F+j;0M|pgX@NC3d7=B%Mmy&x`uRS-Q)8c<W=Vsjq2{Mln0xq78x<UHvFE^@8<zSd5&ruoh3-#;S4PPG$5m%u(3o78!j=wH=OvAje^>Q5Ck{Bi>*e8PR;6><0~4Q{1S^hQkT5I?S#cyU;A*iJR#1_^Qx@&&3G35vAPe0iZhdLerWd?b*ch~ril3lJAO(LHHa6$$?h?EJu@QVaNA}{8M#hu2xIAxk1kE=aw(IgD-8jmP2fqSrK(Kf+s-ba){Y3wRgD1$Jk(M-p%PL(S3;PG1YZ%;*)J1%)}pOlx~p@Nu+1T?hy)mwlU0o2df634HI_P5^7pLgIYmx8*^eqmLiahtkPR-vjfpOl=(1opx`I$y*sh76SWt_?;Nao+DM*x;(faaxU%SRXrhCOc^6Uc}%s+zU;(10h!9cnCuxQGcjluS%L)R-KzIax7$|mt>I)XNZ?IFAlrMG!@YmDaYTm$gpMOJx&*Dk)zm$_&1%jk1t;h;~I{@$w5sZG^gzyVGnpp9T#(fxpw6gY8V=Z?&6FES}7h_Qcj6~OR4MdZnij<(085I)M7!T2R-tAu_=vXsz3FU@I~UxJ>XA>CJl8#p{(<<0Zl2Mf(7zknw*%Icoz_);t3%yMu(<$eWL2?5z;3_sx;*l^q@F$t~bYF}6w{fh!)x^2=X-!8lC9qbPf4bcq4-n3Ci=H$9G)?Q*P;VMK&E<TAR{oS*=I$a@HK$V<$yb?iYY*D~lF!8pmy58{|f|=@q>Yz!;)P({DtokB#pK8m`CndVo;fgS_txwjBeavD7OU=2k1cZpounx~yO;jb=Fvlyr%Tdkz@#I80A~?_x1Ow-Odk(9$4Bm+lG=xYfOxT?|d@AYhsKB~myX_Qd8%!D#g407-#q_5N@#K8Jbu=B`{nws6`0gh|A0gGM$hvvx?y-}Hhh;~giUcvtE_oxzOb8?(Snx~sOyoq+TFm9mQ1hrDCNWidRY*bUVK^b%c-s{LtvxCTgS=rHCNL%pVMmgw1#^_!s?uLwm0ht-pYDK#Yb}JGJ=FNzHFy0eR<PyA<ohk`n8ZJ>F)H1$O%nCdLB^lPTM!b{Rg#f9R2bNA+YR~xmXyuVW}{FL%&{=j^OU+H%N?8mb<_Y`Y#kmWbHRs#X)gexY;nXA;!r=`<-uQeg*4(lQZ5h6MO|PdTtpz_#4*9foH6v>c@g93n-)u@`)m&EChExQ5f;;kl@ir0Oun&v#<;4@k(8t^=p!Bi47JN?G=wu<juucUPdNBm$rCUb6ZEpK-(8a#@SP8fJbzS^tG-fwH|v!xTUfzypCk9{m`=~NzehM8JY1NfCo)U50v;Opp{15zKeu~(9TkLda=e-P{PRqqOpG3|Rxg0|iumYJmpE<(fgu|gzdxKx7t@9>#8cX^ig(w*is9y}atC=jUS!*9?;#%5n2N#jt}Ar}4dPZk{z@jxtL$AYzP|Y!!*pIeaa04ifD&w@g_qw$g>u9KGFb-;y5jUWKiM;*4&gc^4?mPUQfEDpEf=z<Ww$Eroday!xG-5nX{q`@dB9|WR!XTiLAOZ3MJUe9DBXOB-yvkMBOg7ERk_CAQdD&?kQj95zN<1YL-DmgW1zqG7AuiD7p)#MBw3CdL*Rl>GR}iWWXvVAe~fu<ejQ_On7ziB+p~x7CPa55sCDH+NRCC=nXT#%c|HenazW<NidTs$1~#j7m<?fbs|qt5?`MpbD66}3_@5MrdNJ{EA)0*m>1EPXF|cC(@?Xx=OL#gzr@)UMfLhcYL(h+Hx0?Z?of1Lwc-V0pWGhkxvS%+@)|glNT#(vd;S!Pa&HDEY>77u#(c+MF{V(Upp>04ol+NvH{|q3-pi9*Zx4{~I&OaCphp-e%1h|X<)u=NpJP^ZopawyJex07Qv~@b^Hs;OdBd8#348mcEQTL5;(Pl)PGqgFh1TXtq)fZNDhdU8$=<By}4wK=9W~AM0gd-9}3?>6N2Dv|IB5YoU4K$dLm4QeY>PCqs02OZuM@;7d*G(S_3#_4yA<#u>NiuYI4LU#R<b*mx73G8utXgSWY9E-Ph4|>h5ZM%aJ@=g#G!H}`6cE$Krm$*D&V`vt^O2c3L2RIP#Adpp0Do+l*x}Hb><UdSPN%jWd|rxadkExkU!BW3<r%^z{-hqYOZI6h!|4nooK>VmNMcU&nVEivRNnL?@xVf?8#m1&N9;;Re}ejYeK<|dd0bW+X8@TO6(pn}MAznR$ItB3T~$h@05c;^q7$Z@$>4NW4B3g;;xj#9l&KiDk1i7nXQ);NI9-n}&Y_p!)x*0+p<xITgwOIU#T6P;K;w&jn6_zHM4#NRVS$m3PNccvh%%hQ6vDB>LY(|kU_Uhm#hBJ3H4hsdB-jSou|%}%{$jEu@$TsRPa0^!<+-@+rkxz=rUi@kbR>ybKHri!#re@wDzgXHuBCo}sK***;f_0~IXTyCSA6H~Q^WErEO34nVxpS-LcwhK7QGt5XKHL(ZwA9-&@%ccbijOOGeP~s<X0W+AkaaKau2xV@N<?ZqmqNxg}6lo$46Q^APL&EY;X3i1BkE5F1*9$;L5fS71+AWBmB_ar%$b?XKM_{=5P^-1oV@MgJB$$xwRsW>xVBXHci5z%O_;}W<@_X-~Zmy0g@L2@pF@5j31Wddq$-;j37r25<r0Pd+~oWp4onJ-QNV?f-4syuYjtRaW9-Y4ogli0jD*0(5m#&cU6a&_Q0D)`4nV^uAc~H(4+DBY|z!H*3v1cA=o6*j2{fdW(|R)T(^?_+n<MpZP%GtTyUfXT5zb*2@Htu6hX8#u9{(7C}s>Hn4tD&iF{UN_#vu>xRWc(S3U+m$shrDL5;Q2nIjdD9oe-V6U<7KI=}_*kSK|WPsRNsj#ESVLh`l3*L=>CDHSPzltkwA#{{+bp)Sa}l0p{7c*-f+fKWdvjtrUFY{*(mWiPJDaTh_nXwm?DF*Nd68j+HW$;B2#-N~XHoyfG;jk?hA_c6Ctk<L>A0SdG@Sc1vxLPttrrh*V}*Be8CN3j5sVVTowqQ;qa|JVECl96-*O!uI;$QO*^wA>Q1am2GA-v^7Z?{NYi+B~BSR8_;o)ywjF?8ap)tyw!%lQdPqCN=P(ybwN+*67|T_}$|QjBK`Nx{R%&u4ktQNw+q@n$mxi^xwlEqo^Pp*W)`^X2|lEFGg#STbQTQY&GVr%3hf_uG!LtcWjx2l(^lgP?*NBH_IB*Bb415Ku0fwRx<*#wYpylYw;@F4yINh)&ZTd$S>Um9gN_^{6KoWR8*0ZFJP}Fyg0)&wgZCV9yiQLu%ICtVKA=l`!**9Lt%*C2%n8SZFG7xPcSFl4a+{JWHk0fOe`f)@LjV%-=MQfsF!C+=LrL3emk@ZkktcTd}>C0h8KO^Kh9iWr$1La<^Ju?i14x8N3MeHl$aSB4$I%$!Tw!x5l<;RiD~WG=-*Qf6eTCd&=91)o}ciZBq5RTcc7FdB3AmM$B^&q35KSD!0VCT`_O-<G-V(bOP12!Oi5rSYOdprzEU^vvr@Nc5@#4D7-?Bs^hl0TRgvW}E4L$9(m98~L6XP`->AA@aka+^jx4c2H>5wJbi;9;=#)w3>?V;U>^hXUNh9zAe}aIzny@rmP&pNAAc8ZjlMn2k8RSxg+%Hg!pw%$*9>HFjnGcK6w797fQx|BZ5CNf4uQ_SYIdYDuqo*{~vuF+zs!$u|kW>}ktaUScCIN0RAmlq5ZQ>R&(~P7v3cxwAPm>^K?jJgC$ho8W<L4sFG7Z(EtA3;l8^s(&E$NWpa-&k~k-Qhd>iGP0gec(DG%ZOD81<z2)X>34k4v^w5ic2vRk9CAP%{1k4Gzm7nF6_6Gneh=1?7{=L=Y}Oa*13rJN@#bE8M*GPT*!gbx2Mu0;yGqhy-hj6@5qLd*68pM^-Ess@aDFCBqd_Pi4@5+5<IW5+f9&@OqBO1E51pf0^K1Cv6lv;VKj^V>%&k%@VQB&rE-no`6tsGibuKzCK#MeaU}GxQFQxQ&!RKA+dGqa88FM<9cOi0#wzyN=9(Qrcc#T@A*6m(5Y~SN%M&U89emyjLYXU3=DhG4UM~899U1a@C})TP1lMRs+xb>R-lxS)grhaT7%`vKW+A5Acb6Q;91B9`I{Oj|I!R%rhrf+g|RDcrpwygB*_w3XKFjgmCU4}S(G}s6!0a3LlAWIFzK?I+WxJU=u!%J-%>*_Z2Eg87ojLXc<=^DsxE$OMjm0IKH|I?ouy`{Zi5kA+{?W|!0bk~^pPvnza}8)5_Xu%HpLxS1WIh^xkWV<+;d5<TYJf?#2oT=$E3N6i6Rh9))1T&?We=*8s2T$?fPSkUEV9}Du=tIp7*d@E@<B6Bd*0{E&<S)afpDIk`tl;=lk@6i;YSPNRmf7L*<93)p%;9#sonzSM|XT1ylfbOjaKE3R6xvjAOMm@o~Z72@h(CYUq*TVON4O!}BQhKcxs{xFlV%5C%R(V&ksWVh4&Sfw=hUEFBFkTY28I)y>s`6yg6fOkwNczJ(59^y2`q`zM`xO|a=Lf~!{?D<a|}n2M~DW~c=uFS4-5Nu11msQXj>ID{1&!my1|npR6I8n)@1GhIhwL=A{?i^6!H&;daWi(;|rmb-=$ppj%0ZVM`&x5a?g0>GNL`Ao4bn#VbnmKsiA>#I?eBw}W@H_r^enZ%Cr-RV1VTrY2Dx7}Kxk(`DW5q0QmLY-tK`-{glp$9vN*3B`dxl}b?C>@JxP?Mg!2tvvj{JWn43Mv2@C`+6DCb!pOl1Q?2Tevi4j7w*I%K1>m7n{*Qyw9>K5GW&)ui)J6gQB8UEfE!2Q6iF-(AAN<v(@JrEmFr^VIo^JSoDE{ECsB0+okM{hna<`ih`BJ&EKJ&vR(0kAXXnAAl%i<H<_Yh{sa|JYyn9A{UHT_<(@uLg2T#l$VpTAC!}60P(Sa<I|*vX3kJAPRObeOr|=jOVmc3e<_qrx%dG`i&#Z)u2w3P!tU7VP@s(*oho3orC=9_yIIoNrBYqifW-|ip6nY##G#Fb&TdUm*QLPbDRjgmg9)`mjg>8h*_?|JB`0WHydqfr*JyA+{V}bDuobe_*I}*)Nm1j61(5N2O0$@-;<Oj;B$clNwpV}wUD?`h|iYXtvQKnGYX-Sd~)W5i%@$di{G-U@jf_l7jWBq@NMxHYRfP;?$0)+V2e(NB5Q?}przwCRy4nv^3x;RQ}`R&db6+v6vmv{Hpk!Z=f7ZAR*`<bhi;LFlPF9rxnYUVaCSP3a((Yo4Q7gRc^wwEguVp>kX59=l_#ac6z>R0eayQzHXnfNJ4g8-TXdzzpq5${V~f198a3`cyt=k8B1PkR+UF6<D^x6(87cPJ+_#h)-7S!J>Lm`P2Ri3RMHnG)%jeX!CC??6o5W)!+4Z9l->Kw8?+;AGuV`D{t~frNg29Zd!7M`mx!X~p3)h)gC*32{U~XFE6mzJ+!y-!u!`BOhH6#Ma=@$jRi%*dmQQEed3LcO~3v@RFiJOYMKnxo#*22#cCyz|^EK&CRVw^HU`bJ-x6!j<`Qw2_u-^ddheN!Yn(7<bZoa@UsOp>)*fY#A<w53CQ`Sl#|&OX2>JUAbe>cE%HPXlnc;Vu;<J|1?sb|BC}4}`C_~Dn~7CaU~<fGS6spN+`3zd1sV+y1!@RxQTW@Xs~!7LXA%RPE5d>&E>D6*PBYtgaA7ta_S<zY40<m+EIwiUtDtNt^S!(%aJ6x9YDe)K#M^3FjfQ9gwOST1tgw`e`Ru#^;TC3LPr)&HAZ=9_A|`^-4*aW>d(@^}R#JlZyO#|^=8pw5$k=$meP&xf2F!_+K03Lns+nUIDoYUpq9GkSV*{fg;V2bpV3?)wF`NEuu_1h<Iq(>FBxC0q42xraqa($zkU8JIMKL(R=StN)Cs~qKy%fL2cni;<legBCKoj*q&$8^D0;j^2JTgeEOay^mY!%tZjth?G%*(*z(}Z@>lbxEVcf`8&xZ5j+%cY8$&$H51Eq`bWNc)yEIF(&kI<>8vD9ORnBGoc^Oo9t!<q}S_JoM2t9OZ}Irc?tfPd2x(0RY}MC)XKX`O+VGxS$)~N<>>J<}K)YCwlGr!#)p{5P(CvR0P(;xavIt^RkSTz!k)AR2s7X_j1Va!!N1!3K5qSb3^eRXKykiT5Wzr;)K<((WeJFaLwB1%M|ddsrgw1{qC9vw$LCrfE#NlvJ-W-$DzUq$keS2tFoFa(vpSoL>UBA4=ge~Ts=zK1t~!oQ7-6#&4BA8f`~$Vbn=b9^1=X+T~u3fLp1^WT!dVEL(I-+Md__P9Tmg5!D;oW!Ny61P9<?-`*Bw|9G9k7(6uKMo;}^A`rnr3*JXvv4FbTfWEgE&75R5;*SqV*<S{H944oy{DHw8@$G?{_WE+)S6rmzaL^R|qzi}vbYf8XFDAy;(z~J@5@N0nXfA9E;J|Jc1;96M?h1l&C_?0@jcDA{+KvN+lX-pQ(tCyvL-YX8hB1s9BW=Kb9PNX;C&6vD`r7S{Gs}F=E$0bvXNa0dJ=LKMXKbsay(XYGB#WXnE*E;Ce?(G^Qe!fl=AW<dv%oz4@>^JaAo;5e$q!KG7w`Lu`4V&gXj15UzY6B2a6?vlHa!3fJ`tjwZqaIp}48@^}$O6!#db)q~Ybbs1+<f9dLWKR1k<Z@`JW(^A>Qw&8spp|%Yyryk5pZ(FhAssck`-{}_(U_s!qwu9h$NkFW7BN5Jve*x!m*o4;HY{~%E6~BzTP9-g3(h(+QQ~afa>kQkW}_nhF|_DDdPc5^GeFqeOx^&g@h8c$X;2)uX~X_-g9v5<~7H(>lhu)!4m*!o~;Ql9Z6$z_x_tvXJT+@0@RUQ0fTRDXSUB#c9T^J=n#q)L2?>&Jf9vLe~MoPRTRjYn~!5AY913shft0{aKmT3PvhgNiTh|$zhR%=?e}L@MaM}&NI4~ftF5R%?Yc3vM=|zbv5RM#jMV(yYSfYJQ^%LcF}<dX?I31^it52iSw45uBsZrslI!&Zv*(;-c$6d}swq)-4+vU0fk=xClZa??vKrcpbZSUFYsmuKqE?4H%{7h4CK8nhhPYvU#f5_|u*i6r-9IH-F?{!AU@km(Z)P#eTqY@z{y@DQ<cM@vEq*>Ia2S+vju0^Z{H!KqMYeSl^Je1x=lP{O{Uk~<`-}TakMp4h_8o97u<B`pbS?`((4^SMX|r|8F!0u`d*qni{2L_viOm^|PBpVtL`srTo_8ht1pk~lh<3IYE02|h8N7x@21j9-t%Z+ZVT2m^j#{|5qM!ViVJeX{gYqH;5l;&c#j~ejW{+j{Atw&X4g2&W0^FEn0Jg_AxZa@Auq1-r-K9|mQ4M1E)Eb%3RN6Ujx^0P><YHKWt!yO2-|N%qhEboi{#$g_Xp+(|pj2sgKLv1IWNzeHcm*9|5yRu~nU}6RqKbYjgkD+N7f@8u4m6h_Y;yAK4Na~i5p{7lC70W)XGH@F4W8gO<{)2*%fMh9Y-un`b~;9AW7PC;&kv(S;QFK42h1fKERjT=;5USV&=Z5E^#(gqo)M#$tFOO|hKvy@NUt<rc;1M~v@$`OJh=_*1cCj44aLH@F$RO94jxW@NuZ&h5`;OYB2EEZ@t8r!lf6yBI8>_b5Nf5-pQsWm?f}|W2@T{TO0;H58uWYP2*x)AsESxD3-k~!^HkFR62^&`=tj(rdc1;ZXLK6IKM+*dUfyPoUnNuC&Hf-{3JrQVur1)?p>sud<o+YvA!0_uQa}oE=}ow0BYg^E7c8jKDIU|;H1n0#AOl)SGMQb0&Bg72I*jscZ!D0DppdQ|u_;A5l?^8Z0gkwZvOsSg^5y@KGiQK)4`l=lgr-<Dy6}x>iGi>?J`hjhVioGy!v&_XY{dX~?gNY}stoafYTu;HO0f@k@o0<zcAW#yA2%ll>jBO3DZmh*`>H{412sA795NV#7P&D|B3l+(i*d;ZD-^uldp&<wAe62MTqW?X?bEPo*=w|&^Ci+lh(-0fGKglpXNaOoSi--bISEnRN=cZz`A!IP)k9CNr!A_ORT+29b2a|wCKF!OUCJf`Y|JrQ1+>If$U;6CM$j$N_EWjWu+pwIF}1PC0s_U^aWs+Z#K~AHH`6S0JpoyjqrGF}<~J}jDn675^qo2?;(|}m%Xg;}AZ@@Yn5D~cGQUZ*`-GS+Eo6)l%Lp>p?BKi0$6jRWHW1$FX8kW)5++7e-QQCDx5A8=TmMZtrjH;9I=#A5U8q5XH|83zd=6>f|3!w(M9xR^kY!LR8PlNxm#8ZvIM)geLQ{s|6duJ%y0&JikMw~*ipsSpum${#HhBkKZuTM4Mr6Df*7EK8IKC|a%)&b?>@q6AoZ!KK*K3%*R{)R{6rd671Ew|mcm!7SE8g>^eRe9Xf5D84J(DqTkA_KMCh1M=-Z#!De)v#;uhM*zC(oP%BFaO!2*#ZlbRBn0HwmTDCEk+oqEWxV^5SnGYY}zFb`f&_dktTSa8q)#&LiCOtKr02ft;S}2N=m~sRS5zJ`WyVQf&UV10;k9)syeXvSy~|onu3N>6eT2)}5;siD#k!Lh^J+pcd690XX)}bPXlQum)vr_-ZH%!LQ6U9=NBafZB9?z9dhxH4h1$lA6!#SS`i{XbFP*=U*akWW_j{O)|^ZD+Fu1M*@jwBgz5BJ5DLTJdGp0_TK`a#>7vD-3$AZ`?WdLCAy<PfSZ-Ld|RYQ4;y{(=3_Kc44t|SNNBKrF$%<SqOfB{z*dHi3TByVTC<}DgH(vd$b!nn{fOAX3F=I?i>P`Iy#+SG4^4wCJd+N_M=$JO9<us%ijqzK9Sag_Z!DxK!>x-JysP5(s2Jb2e)!yCKZ|>ik2e5iUAG(WCff^H#PB~u_@sxbp)ehbv;bSKn5@2)zWyA5Pl_JVV{aT#PcXUYS10Ba+QO2Gq;^Xan@E|M7+wRIuM%=Ubfzapz*26n%!i;xkggvz0UfApIxy*$k_fJ|r6M>{YlpYX_>0f@pwZ7zB334Pt*&qihO*dw<4{yAQK7mb4ol*qs0btdnxOAJdT6zK^z3$+)W?gLaKsr9UgOkdl}{qcH{HsEWG<|7I&+Y<Y@F}@%<1jHAYr=B9`tTYM}$GgX^}>^XXy+C^VN6sZyzlyfW%*cHc~QA6r=w=_1Fu<C)Rpp7TaNzm(-?A&qoBALSAShY$uFDh0loS7}$coa@R7@fHpah*5air6aB(r=E#sy!F&uu=!^5)@d>O=m$$9ukn2a2<{iIDI0~2Qyry7_Qsoz@=LL<x{k@oc@k6b!4MDK*O9mx{3vHL3?{^gs9FNWg{RH!h0)Z%qi!p=1)QBJ_2bm7Q_J$0p{o3d^eCyhJOZU|db&iI2k#Oz2i>Z>s<qMv3s2v~)%%>kV2<BtbIcu^o5BqBA%3@62I|U(6x_7vtV@)VMR;k7w%l$m@N|Wd$P=&YW6;_O`-aMU$`y*TIN@g~sbH@340(JSTnVW<8Svz8ehLz?J-N!<IZvdsZDPaka?yq-dr|Z^XZ`P1wgU2d<@B%fOQ-!*u?NOWxxk#IivTXEeNG*Ff98TByr)-2=0q;JasX%d~RCc2Z3UR)DLQnyDX2WVq@FMCBd~*c5GYNO!j_I)PSPD)YMVo@n81cX>sMtk`2GTtz#Jh8-_e3c}0l6Y$eCX3hp#6rx({zM=755-I!pzpgc*SHz9PUxUOww!W-^@7T)H%_N^U<a#YRZBz=TlQ@x|htfHBBx{EJ;a}D<8<%8UvV<$d9OqT@r#c;Rq5M2_ph>q4putT2FRDdiq&mf#4XOnZ^p%@mMf910yo842vy{#t-h^eT~kWQ{q%0ceRoG-Au;Dq|uUS?Mzm)PDGbj5mo|E*M>0t`u*^%gN;vnL{#_=AG%iE2%-(+UMQR|I#J_Z=<5xmBc{U>mcQF#AMwb)Y8SQTERLVPHf5n--A{gUevd|Mz27SsL*Ur%J)0U}w6F)`CvZGLG5NiI&!`zI>SqHOZ4`=2z(a+2R1<83*X$6J+y#*IDyzJb_+p|wZT?MIT&7%d;G>);+mj~qVa2T0c^0XN-AtnSc8+(rA@C*DkM7G6ugKU8bgx_ipwUkLM=%FM)@`d4G?}~DSPsvz`dv((g3OXug;+*Fynf9i7w<lH32IbROPa#g*6Dt5wwO?udDUVXcK4!4$Zz~dXqS_5ksS+lRp5jYTTfNI?N{DY#lFoTf7I0o2!p?{0jM8n0EMq&6#I1xd!lClTGac{S(lbBXR95qJF7aISsTq{%8-Eyri^9*a?J7c&3L8h%9N|P?0GBOax{=+Kyp#R3%<gB&xvK`TIdW?X>=k&q&RT&>Gv@zlu%*C5xmtfw>Ga939j6S4GF%WiYRXCHaygK@K%LHV#&&yAmL%M`=5#z8;lvJ&1b<H;NX6`Z{zW=iF#FYGU!oc0qNWirtLaf*XmC<-`N-clP>Te)>^v!ObwaQh`4<^lb*C}ip>N@7pCn)6GM1EEZuh}dWUTD*NrZL-_a|21-Weuz@pmtt;Bu?&acQMfpFsjvGb1~4}}b}fYFmRd_Fi)S_oSp^LK`JE6oxY)Gxuz@LxahnW$u8Z7+cVDb`vG-WpH$4(r~#uWGPov24i~3?05P1kaXWu!Nu{oV|A1n;BG2L~~?(7<V6G?vPero|!ew{g`$dFDu4z+EN;meCjE~&#X9MRNd&COQPS%tLdF{AjFw#nCZbMbTR^c1$evyCn!+l_>O7wRV<R9FxkCTWMOj2u}K{S&M;FuWe57x0f<NTRNEzj7{@hk!r_qfiG;VcXASm}t}PczXxjOPnV_KoRSbrHFpkH9PdL<FtcH^E;Xo76p)JfR9hTh`ZVS(`BsnEXoK}$#ZR!{};r-8AAni69m|o2d!%{@HdjW1s#+jB+EF+kf3lZm*mV3vV7}hOTMI@?QMk^+m8|GL$;>k69zoS8D{Wvm&+<TrZy~{kkEbYGGL|>EETb}r-;Gaj}G@?--oL5!g+q<jS`tnv@!{6ORl?U%z)gQ;P-FrHn$#<-_&XhIFtnEsFWJ#7I(jbpjxV%dMw94{9;&1{jLFat%DgxRso>nY#P)RviRvOOo_^9BQL6IBTs&DpqMC9dFguP(*;rlFSF25W)oO3xq{q51tEDkzWHX2!^T`t4JV_3Bupx-+TPx#p4GA3eIa^un+U3uerG707Vw=V5&@9uJ%+A0M3=q}e#E9S9xoua@C#knRDP?0aO)Vso*s$DCt!u%@e=`9RKT@NzVK5uWXc>Ubp=xrXjlHc^REA%)gGP?hQQYb=^hs~)l(`FDHPo*uY!@slf-OqBY>MvI?iOIeaqMW2>*s6WI#UI+KZ2W_?d`CPT(UrE4o`AYy;Vtlac9&&ZTmp10eEJy>3shmS-|422O-65UprlHvQ?%EArN&Bwqg9F;UqSdYOVWT^@5_e?iSmP9U41~1$}Iu7tqBAV<qFfLZdjB{p>`z<oFtVZB;9h5;3W~RhjY;sD<BIIqz`OjmZ7;LcoPDsJ9lHTJ|kZnL1Ttp%R*Gf-q2{_0r?Ic|1_@=+t}epW(~<D|I0|oLR3}(;mPu#pB@LXIv1@JIjV#elVsE&W-!sKr6`?unxgo1*)UAJGQDW=ihHC$(V99&j9K7<x9qu2#x<8{z|}aW5nFt*Xu@fIKHz1@zO8=D1RzHituxqrX&--tXJ=j;kzt+mTJjWgGMj}|&$I{G!L8!nCglbMDnOEsPbicIs#0exA6C+b`+%UBfNUI6MhH^srvy)$WVT@-05>tln<}%$ue%Z4F09Qsv7{^Lm)l9kmEth^2rK)P#`MlFRkk3kJVN*FZMX<40Ahb6m>MFh?gP6w-6yD`XnHC7Vq*n_<(&;H`i7(vSXE>Qez)K;QSUcxH{`rv+}s5zu5e_xTf7^^ai+T|-ld>&t}G7ofYDHqAwyS|jN2c#rit<d+<k%#KrjJ7c2k2kV83Bwd5Z;n$g(;(Mcaqc&e79ARhQuEIO$!-N^Y!#_Cp9pfwPhPQu@~Prx7cBlbw6t?KI;@L~aJNE<gKC!O#JrtpSl3NzIEz+{m~J?rLr4<OOIrI;fIT>1K@4LDzP8{1>?}*EU&(-)Ql(@&*lwOgLVpzn-lc!On$?l1~J1kud|fq_EkQE>Upt%*Ip;lN6hrrcN%>p-hrAMdEuaxo0R8M*XisBawv@4Ma{7Bd|tTt~q5En)-%YPY}Z<hXW_25rdnd=PUI~HX(F|0i&i0{N{}*N)zbAVrGisZ;wOm@=MzbdFDSYkf{=llypGU53jishW{H@Y6gz8lfIX3N#z+I_Do27+FT6Y@-BW<(+#hLx^;ziUXeK^<1be=dKx;>t9|(C3j=~YeGfMHEk+?Ss+2_<oSjI_ojaM`?{@edBTcU=`he@}qzPnD4j=NEGO}bYTO(x94~wZ4-lW6ypn#Wt2wjkAOmz{??YN>gx$O{>(supt29QdSJmMcCNLr8fx!9cD{w<)<Kc3{174eW~=U;aqqpe;*krNhy2w!<xYq6DSYhJFcE>HrLg;`Jr3MCr}tB3_yO`FK6KI@9gf721R_>ZEnPI}uXvsjFC&||86CR`bli#_6-+V?>UisTgIAp_aH7&{5t;{{{2ikn*PL};|sV&ZkQDuS+MV#Gp*;4}w4a{kF-qEg7s(xzvgRrRHud3s$?RJ}6+X|E{q&W5nq&es$B)=qMd6j3o279!`t<yBaaO-33QOlEQ@G!{i3?I*U-vBo74ud;`ywlrF3Y35?KVBDH`I2u$DHSzu>eJp|ksk2Rb+|lr@4VS1)JcW#}yCAUREYjp~(!!9hI6i5kCn)mdeAXV7--#xzB?_Eq*7|Jz(6R3pUQ}#O;iET#J5eh$nww`L)p4AOK-sx#s<{ZD0K1o0K1f%wZSClL>U#vJm2(rauOEjJF)7mMsOXAO3RBV-7`VNeI*_zaGgs1xi)nQzk>wyA&yhPd$*2K$dlFgs++s&aFDP<;i-3viIIr_Q|BKEh{m{=QR8Z_`L7x&<Z6HUd*e!HAk(6yzG&$20sE8E^EMp^i=Wen*z9Vj+@>qm<+A9}W+2!i-m<XK*Hhi*sy641zwg5A}cgnf=G^$W5BX_LFM~*tj21R5G3g)ByW3wa@XOn>R2tV=_4wdPVk}wm&0STiP6r>Kd@u(t08It|6M&I7*#H>yY9}#VunJi03W0eMUI6y&K<Tzcoc47JA_Lyv4ZB2wI-R_U^i65WTfA~yu%|h8)?4o?J8>i8uuQSDU%;-Sqec+PG#{5K~;=Ky^EXEs9%ClHY*0gb*zWoiM%p)p{Hl07dfVhDry6lBP3&_HTbFiTw^P947)T{U%Qe;Y{6h`k4s8Jh6MBaRjk}ytYgcf2r9FFwa`_;{W=sB>iPf+2|LHAp^0o1)*qO3J8S#AtZ`z$K#AN7$%Aofk^;>M7@wikC8I@?G!W$BR{wn^)i#O7vP1T;(6;7XNelKlFKS<ccWrt~^h>R~@)9|iG!SguptSIC&4#jc;1?SY&O;-K^V#C+Ut`HFmUf8*YDdU!oo8nYHDDc@HtW_cqs8C=0O{U1j#(3Zj%PepArd4XVh=?CFKULHj_MSv7Pdf)~<)@(OtqLn`*1f-na&TK)kxGK3Y+6$ILJtVTo28JD^&i#_*ljJT6rO1kz7c7|NiNgy-H$Mae8o&~e7sHt4J26^n4!42WQ)6T41FBbw-jPXZ^`LxN7bC5OGH+E&vhvS1s@OT;1`zZPLG-acI-wolBr+?%SN|b))F5TPg@O;`@sY8jx9W#XDTW3N;l~W8iC}^kW^{|5_^+aAMK$`Aca!_NiBhBw=4nPx5!>3FSsj)!qIl1e`5Lm!RKdgA6T%%IQ_8-rBm=d0;Z9Y?I3oH+6GSB;vW;kOSqEp_AJyq?VWa4VQ8Qvq2OWx1w$k*qok9j3A9W4^W5EU%@C5o)-4P4m_R?0v+<iv2BUU^o(g$K)ezKh=E>q~c-x;E{L6dxkvo<sBV)#qWog>n@1$D=o)<mR`okHg$r7?xRizNoGtO1?Hl!aT?Qi9|5CE>A*754&w71&%$EaQ|rxYg&Un_ceMZ(o_HIW~?DnIv*9|6PpqnuzQRy^XK+xRd#9Wj~V~E{S24$z&?M8a0&du){DxKMlv&6e6SffH)P@4=YbzgA&ebQmSWY{&7CNRfZ!6oJHlFcFfgGm*3Ki%uR^2bv?uW1tqb*Es?ztd0*{%8=0iYSyDooac-B9i_}YTkLOXhdP#}w?H;FSt+)^U3hvxECrpk%!~YMJX<RY;WWK#Ekm?q@QXgo9>VA&IckipcN$MA@B{`D`!mVBmE^$Uv>6>PJoUgkZ5SpM#SRkEA)Vmp=235PXC|&pru{z`5q4MhwMWf2R`X@Es#|Iclw_)0`Pq-!7Wk~GA9~ze797YZ07j&6jxhp&=U|zOj`u$bcfpfUJ@lPf6IOz{52isqG_>$z$cVhkCN9ApdI)_dmznGvKl0vN+lp^~5B{f`lN(GjpPW*|&PoAjru?8ImmIqoc2ak4d;eD01&RJHWRyZ50nVGL;8LiV5{X00yyTu<U8}1Vdh6J6^?3y?ijr@3AArPAPotc4mr2*}VJT=PPvGqrFCCq(l=NJUJY|2rOqD%S4IJt);vgsuB?jlWI!Iwq-Kzc9@s0F+=MTv+?$8~GX1$3M8PzBWZd<Cw8l|TIX_QYN@(aar6ESS5M_)W|)PZ8J>DA6!e&`ev$)fY-jDcZpPkUeNs<W6grw<e519t(ed&Ma6<%>-K+T%MU~l`f=*jF@{L658|H9&OEQx9W(jjMb9{eN@`NB|=2z2`n~C%ih=uPD+6tIGA1X-4E5j=&(hB4Au>uYGtd70>(Tirz~q>#=EMjrN3kX4J&8n2@V=09F4C`CBh-hkqQsTlPKda4YvRV5_Jye89ya;<w&20p%qr-ERz>Lky3~=e;YObK~E~JaVF=YY7cai#RUk(t4UE#Gh+W(K)4r%0om^cd4=1LZZxXVLo7qoB3K(?c&r)En?5d>7vKvg;Xs_EoOfZw5S$%;r3634`{_gL8X_5p#92QR2!jFR@FBM~+u3(Rj*wv+Tr<Od4qx_yYTFRK@_g6qDY7wk&|;DN&u#DoK)-?{K{|;%W4Z;7Z1<w&=$m3G->P!pn%}y1(gJ?LMQ-y5xWV~td-&z=pUvCnQu8{;L?cX39eh&?uZehUN>eWVibeRxBAo}U9Idrag~SXu2x6c-zOgMBlZRcU_Kubm0NZSMZ6J(xwcbr?{BKG+tqkQN9injw#g|S1HDvBBs%RzrG>~-`VGAO52G*`RoBj=JKD?UjHxNMuFFMAuxADKY^Ax>Gs-g>;Gs|zs@_+&3bJF>Cxr$oXci;MKsJ}RJB1BhiD>JL6P-p-*&zk@TOvtBe>Xt~Q9HNB4WTB)aY=ah4d{6?$BasYtw%=z-#2M=;;AXV-!nV7a^4AkWDjtzug9LPAMjzr3#X|1oc7(R7%7K8)4ouyFGehq9HWtn|EM-fL+e3^Xv>Q-8SE72oTP4|~i+WAHp7M{wkP3pVULqAcpK`QZW*ghj5sqi#xZXivaClEGOaP!7K>1&ONyvjh(Nb1|ZU1!J1J1rcSOi%fc_>jb{mjbh*?dZFM{wOFlb;R-@$cYt*VL(2&{2lH_$aZ_a0j0>7|!;kjz?YDQgayStg>bE<#Z3TG_b^7gw~}1`(W5<F{IjdwwGJVX~vA60N9I%0fxJG(&w`6S6^-nVGs0{&Dyvc7EH>j02){7a)ZZHXei4A-fNEPb}`KBJASq=<Uj$$KeLNdOXj!*L?meqA&a$Za+|X*J=vn;ES#HefCK1$WKI1U0(}XWzK8lq1#69*5OY`d*3CG5a85n=y_@+qs)!Q<st7Dhr6IZby_-TRal37~gvDAb;b7IYf~TAvOBr&#-m~bgH@rnfL&us(t?DdcZeFpITmdM>8a_nDI5^u?nrPW}Exw0Jbhsj>&48ul1PcuQdi(VLH&egs1Qj~pKpkZUKjcIih76Y7#UV9XHI1FZ!O19R$%85W8G_>46fvmhNoL&u*{0Vlh;9m}-fv{ld6arTvSJNGx!zb@Y0W=V49`sdKjd(Z-#-}1U!X!aJG?tTz#T)jSs|ZdlQR^kgQ~LHp0+mi3c{)?f*5BKpKp!0Q!-y{SB2evLBpG7U}*ja{2I%7v4G3X;zD4A=#t^gM6#9NfYw@h_a!Y{5n%-|DmeI-RB<K|>GgjGvMQ;t2u}uA+4Pg~ONNFOml>9_xFilGos7?+mK7zI*utX%zJk&WY~tlA$(n7<h_$G))qGn&CUy;j42Oy6b%0`4F}V<&mj?WkzNFW&GpAqBaPxdK95Y%YkZ7fZYGNfbDm(S}fi@0c=(y!;tA$m4+3eWBC428o#_{G^+F)R7&2cFsO6_ogpJ`oQ6~2}G3od<pU7F2hJLogh!C};?St!N`p#Ce$^VF552aMk(eZMuCl*L-(&8=(Qm*$KjkB&?zon}J%6*%+c<CGR=m-|gvC}l$gIhYw!raG)C7)!l0*wQM~8Nl5(oqv<%N+0L*>~`(f&nXi?)UHBC^%hyBm}(FR_=H!;%C^_qjP^>`toA7GlV~HxBKezRI|h1B8+Y7alHJCR?=H<(%=C%fZ;!}p0q{kjQCif2=C)<Wc4r|~hV~5r#FPo86kUh`2{`J3(C#?jC&^%}SbHg;B_11w!@!m1f13FLYzCx_<}bTY9Ssw3J*FU><~e#r7okxSdilQszD2$YAO&o`o|UF>Q=>)+XVDaK;K2qj>X?J>FUJNY!2xWpCsW_kOkI0i%_NFWz3$x6d*b2z1wZ<uIG*09(YX?~xq6J+^|<!O%<m66t!0pV;2IMd4_q^8Q~y6KnIxLTaBFh;v6a2|@D0!!Ng{0aR;01cvUP-|M6c^4G-5$)v-B)l#jE^^T_=kR`{+lgC$q`HE7Sav*WV|TlX-giraEz+66B<t**IOIcOtF~H8{D;2F?`14)q=(^=z7fgRDYls&aN4FWHEa6D~I`v14pVFg=g=G>P5;W!Wp5e<FS5@)Jk5KAe#mI_w-r^?{#EM(G*zY~=RhxW|vtNLv-3n7oF=h@iEC?$=xs^7U5Q$9ZdYb@p@7C#BKuQ`i@Dj}Ha-fA07wE;|IkcKBPB&bAufACEJ2b8weBNScf+=(tW(b#n}N%^23bBnn<!_{BhAH0x{fC{i-&L1bqxsTbZ@;i)ce7&HpmKbpZ)LfLR2QPY?xpm*SBD3I%8_RCc1=mK?&T_Q;_C=EsSU8yBH|IaHk964-#2$D1-sdi-(fh;btP^X?CH=C+0h7(Xh@kyrb<~Jwuh%15$C@D5N;5_VXrmfhx%=JN(X`CN(-qQhkBsIO<b|x3#dRMPp%H{V!cd6gas{rn|`UAnRdgXjB9cl}}Yd=$CXJ_Sej8M%038aU*;9x1*G{2fO{-GmC5Rde^P?6x%I!LDAAWz)|pjogixGg}q{`=o}NDx3H_Ul;uugMRGJeH~=6=RIzOT{MJD<+EQdT}1CiA4{g<c^Tihdr3U@0NGqGguh-73-S{EL}3Z{C;%5X+JpNYNm({dt@TVgbcKS2dbs?BEqDtpw0)1Bl`Ra&P~f)B(1Pke3A<S1bPOEMC;nGaDVXZYSaVI#^cVNNJp~o(j;M7hA42^xq=d27SKfQ5?dpT0WW-CACWI(z01ISzSUR$P{{??ntvAxA_FhD===i$p3mPRXib&!-FgNS*cyarMH>x5CeZuuHlAvKA4H!2z)>>W*)T$;6Q4d@j;@{a-(1MuhstazzBNzA!O2E*IcSH>bJ%^-&tf>@0<n5Ll&I)aY*p(U@+YyDc<R-p8A;evxx}+0XN#b%en{gKZ@@*_K}#6|OPf^TZ}cb%*4jF<-Rs=!$i%iLpunI!&Nr-`@_|&)yB7n4=|XbPU9BWW^f};I(R2={{uj~d$h0+!DGU`C<MrWqEoFuxtXMh#e)6F}6QGIJU>lmX`ey5m1zJ`1@=}dCnzVx4HcL{Uu{fGFOBoWBX>H4vZfEy&AJ7d+0JnaReRSR%<p(TjdkTd?K8JghS$4ct*OT-S3qSm=9E=)rybKxbRQ|aU0|vwsSIuK>uDdw>I7(Gj;<^}TyioEx=RsmC#ka0jHG*|tr^!>le!b&w8eqTltNIhSqPAHBJ2}IGK*efFH&gL?EX8j#zp<HI(D3@CISCb;(z23H#bJXaI)@-EunJmK+@;fxa_O;E;JYn4)SWqn8Aj^A8YZdNHQv>s8fJ)BF^q`<x=M~L8rMIIRj%n>Q6+~d`Yu-PWi%&by%SLC_uFOrcvbRBJcsQ@FU8o!ae$tXFv7jy6UkRytkz)9(R}0!L#_Gc%8S`5d<A8uK&O-&CIM`U18Z2D%0Rqlnn>CR2B^)5cl7jEt_#r6{LJ|Rp%N>Uh3);X&KU;IFlNQ%LqOyQgnBe8%!&VmF+3_{wz6-3|9I2-8Zv+(TM>f6y2{@Ya49Y6SlFb7iUZ$Q^)1MP0-9`CH+pTjFp<qLs|fU=E$0^Yns72U-h1z~(-=fo?ePB2f=R5d5Gxg0Wbgj#uVKY>pq+uVVeiyb9No~+9&+4KTOqa;1mgedDflPCxUgVa3R2+hPP%Y%$YTgxGA!x=x7jCG>q)~`>K?)r%O7s=a+$<`Dg0<$wbL#h0~z+Tj5<~5c5-0vFb{rZEHZ>Y)17H^`cYjH&FOtfKQTg9=Y{0q(nFf2<PN6BE5zXsQCX`10oM!>`yX%r5157eU~|wsL40;DyS|y-ukZRPC>?*K`aBB+m8lD<0Nq?uQ^is$F&;GrFtY=m{VbNXm6=;zd}4)FUv*`7Sljpp%L#E=@0!w^-RZp*Aok7qf$NG6%O}ihHk(q<kFjHi0}_Vz60L5uC0u>lu5>sXbK=$4`jSka!!by83aE~7?eOE_sJ)-}MdlTI2x@>cJgJ^QlWaWWJ!!Rs?cSG_ljlok=Yw7A2HOdPQ=FRv=_V7JE@|bi?NT#`nMJYasN62f_*?^>XN-R6NCoU?93q$)ntN5XtkwKj0hr>)I5GDV*uW=Va)!t!1d2L+P(-4w@lTF`=u&fI@12loH@XfY;>Jk-980G0s`Ht?K7y|ShO#9$mnZ(bUfz5Q35)1bDv}7{up=T|bOpxAL;==}gH1el1hhr;$*Xvps=awLR2h8G!vUImfbdFjjDju%&2M9W^m9z2cFHe`RS+~!B{lwYYA;tQhQPsu_s6n&R?69a!iaV<>B$ekH;c}(&@dj;`V5IcPMsxjw024_vyB)*D6Q(1fBFXjb5mSEI$3pT0pdT&exYJe_M47x4ugPg_p#H!FRUoRb#nym_{OjZLS-(dKXS#@Tv*-ke-+Y7Rf|G*6_MwPW#!Q)^SI$LBt?_H$$E5rP=0{ewH`KdO#y)<l8-E;`s+2SH-F+~fb0)gg7T@S<TWI;S9_d8&8b!kiJ3T{<$nbti{i7i^}JH>oq@eaZG0gfKKc$w9jcJG<iW^BsHFFM@GF#y6;&tiZ}55FHmRt!>(n08S}|2=0kOtPWuyc&i2Koip2dzoFnjnGgo#^(7s>HSIq^*p;x|lZpy?ttlIlRlRD+k5^z|Tbqvw@VHyfkbmfpZ0!GR;!cb@A2YNNVSuI-dhMNGC4`%YV|w}$BydeFp4o>Z>>k3vIeGWngVK(2vU;R)IOYt#UZWz}y{ZNONdtgjASQ#krquueLc@*6fc*rXtwQ9JW`3H}{m5P}H25m2!JTV4xnSU*IH$aYag`x3|KI{+mzkS6f+qZNR#uZoNC&nxWUKw5<eO%s5bQ&Y@8Zd<A@jD4#{s+VFF6ymJRJy+1CGEQ5ji24vUn0dR)MP4e-{F{PB;Y$q<-9+={tn&>PUTB~uqQ-63)tOt;SC_0kN~|~`YBLni)6yQF_q<e7>r`yk7`%J$3RJEMu%3kkpA!-W<th5vCnCOgEwit%ECcSwxs59y^{WnVnOk}A$HHNw^IP@jzdVb$MQq_LsXcS9{{YT^?ms!kJGv+A484o!Cw0<H1C0*I0bwKK%Mk~9LfiNKYr`c)Ak`fdS>5TmE4H2AMQR||lYDFhWO(~cqAmv!>%)&N7J4L1Ig~6x3FFKFQ|A7@8Zrm@D3Y*+WVC@HT$q}C3=SY@e$XN03)&&v%}X-{cz=nX)&9*x1*^q_26>Dm=OHT3ljW0pagzYRpIQLmLqmBxm5!FdVK;T^PG8^XGihV*;?XH5=AHj!<e`+`l|f?8T$fudGm+FM03nMneJeZ<3J&?>?t$IkaVLOH!;yT4-GO3@X4ffo<0X<@v*>a%j`I@`pa!j<ur#&Fkk*XSsfn#Z?$0a)YJ3D~;2Cfw7^v((^w5gn3UXMd`oLQ>Fj}F>T}rTbAyo0z=EFHU`xY49s?hGt-e;X?U7@D1zX-g7#>4tIl+7nV8w4zB(Sh03hHzPO_*c&_dbHKk7;nkKyq>d(ZfZ~Y2uhJi01xzWo)0~d!FGA%jQX9NU(hphHoHa-Jn1r*6IFu32PgUj+uUu(p}0g93h9x;-U6DV=2T?IgPW>B>0_|rJ1F4=7pR~*U!pi2pl#5)D5;<*`-t!)?^r@hU`Te}vOV7csTlt)gW6MD3AE0{=V>VFsYE%L&50sKE>G;Fq*xN}R>ujOV!1SdL@NuyuqV$((k?(0&1}f_sjO^|BtHDK?&hb{A(;MD$UyyL_3bY}(ICS}q)&g#LZqg)dl=y1iYr&p>jyf7-knA0mBysrU`;G58j*7bCox@77iyrbbn|%j2W+j-W(=HUZwP!0rYQlf!Qhr&d>E+F9Bmqokt&pD;iFE)D8MLmo3Z3RO<Oh2ZLR+3?xJE-xM~DSasg@mXA;hAN~=8A(#iV_U>*nEYti&gS`txtMU%#9;`6vV2%d>9VyporesF?ny3w!6nOpoeL@LE(Ek@$$s!GvLNk6)nVaz_QY)N-_%UAa*(R7%F{ANlfwp8948m^G^l5~LN=e&Y7krU%ku^{va*kHI(ls{yjgRuE`Ask1gOT5$$sqD;t6fMt(s?{_jxTTqk0U1?*ZV~}uZ6PU8alN&B?F*WGn~X~xYH%+Gj@qYox)q>oax0I82vT47M{ed1TlVs`GhNT1{IBqG|6zT^Pv;19Ab{ooCUy^?Kp4pmkecrPpR?l8ldN&ha}{&vSR)%N{<YVXyLG;tGpr3lsp!l;Bb1W5G5Cx}H`2Y_gZR2RQ2{suh_xz83*z~%lWAjid1l%I{vt(;La!j}+KS`t;>j!g$84>>1rBK_ejK$Z*1nCQ3mQzhRyQ!5H<2I9y}v3%FNZeYrp9@cSmq^@{%RcjIc8pNc6XeIm9QN9iElg_c%o5a!r=Qsut!fB+Uq>rcUa~<FIeu{48gaR;vkuegF9b++_lDxr`t`fJe^Z?4<*mG2z&LfbLUSm7{tGyRnQ$$Q`Vq$T<lWY9w3mQD6MaKhQp%YbWt|I;~e4pCsl{BB4VZ^a#Wh(#J*xo0R%?_>HJkl@GM{p+W}Bjh*fk#`@mHdho0S>B2V>QtH3kgy6S?26@xd0INP3CYRZ82>liV}xCsEcG`U-DgqR1T*7reoCY4_jD0Xn_p%w*PX$GJe@C!`}G8Mon`JxPzZUHjT5l)STj;N)azJ)U4K5S*aLu2&eHb>;ckz@f2c*k?oVlYjOJ<5{*0s0rS7?s3gW#!M5Bi_~&T8LR7=M_HjeunavYfgKnDH6n<cvujfX7Xu(qXy{31$ipbk)&M1M*{mqLWnO*0nUr4F{z=Zqv$W0{}fFoVo}ZXZ#RcvKz61_GqG!gl6lF($@#(aQL=^?LiA%=Eti0s1&19tnh_C`2F|PO)c{GPj&Wl;7E5|y2#36j>SwW+xQTxWV+>$4BB~Y0B_aUPO?jk?3-Og{9Yj^S2$+U;><H}EPMKx*b7=>zog+SiXkI%EL?%yYL>OJ@v{)<@a-;Iw(ss_>D~BQ1X!|`%0r)EZ+C%vd$qA_}QA?rDgsxOssID|HfsXykxu<au>jQTx<exp$&!Q+h4eDk5`*=sPw)e>l)>#mgNI0G}&mjwJmv0~KPjJ1}rUTRWj7!2U3z{8kJQc*cjwxv8jh@Fm%+Kq>Y$<O1?X=}`DtD!dyF`yqISXJs0DfM`TG_ZUNbYkzki{xTdm;dciG{?X#Ot2(fZTb>jTtGnVlNdB`u7GcLZKj$Q1+ajSN!d3`DS{bBmomr2Jlr9hTTWmN=aWlWSF|i6u8-|$&`5z6J9GiyA)vPYZM+r+o)(Qhb~KsGEvc>CshhYor!=|*0)jF7XLA{Q;E3Z!NL)!m0r;yf*qYP6&*7KEr+SXNG93EtVXQBOBe8q%DGz`Lg>A}oaI{tYij#f@On*)#}Dq?FGAJtj|jHvpWj|5DD(Wg7C!Yi{mU7PovhOWg*WKG*|PvYiKsA|9w<&(4PYejFu^=LsRbRxfDTsha*egBJSY;`zzUj}?HUgfIC=<hByZ`#xK&ZhKKgKtfHwu_m`$!0Z^dH=MRrL2Lg}C79LQF9P6UNiAqj9kd34ifk-H%v2t5qFHjtemb1ON}!Qs|ZG}@rXbV3ihSajNc#C@MJRMhYc703&B0sz<vqM0Gabb!v>_44@_LDmf_l>>->5oR24*?!l$b$6scQ~u~Z9cSqyu=YH)2Qa9whP|#Kn}Mk+&Ghc>qbG=8)Vy#jHuO3^&x~uobp8Ot>GCW%HBb?|6Z^GnAz2G=Ta<8jto;WT=ei-J!yS0tlhiDtQW{+0!FEfVk1gcB5oV2%i4JJV41b~FpKTQXts+3ya>E?aZOI-Wfm><L{8IV>r7G>FYw<{xz~50cxO)o#wQ(mLR0ov#?M$%!-H{827YnJDU7^JFwdD^dc<kXeSXwO2=OeyU@J6yIl7UJ3Wa&=H0$u)@B|#0X&D+pPO{KsV4v|p)G@+i!(xU*tVeBtTZM*P2x{M{QZO*s{v!dNmhvtdPhd$r2!`Q+h5!T$&)7z;|>FM<dL-zsrdVJL<yd4%%LZ~nYc$9VGe}ko(O^fGUx0{q`2I?$!-vU~cpruw;aa@}Ac0SN^q0%ce7Hc#s5ZkJ<3QZ>5&0^l#Y%MJ7J2HsR62MC^2GQ4RI3iOU{OkOVPC<zi0r(qnQP<fys-b23-}t4J0e;-gRM%0B5xTZc$TOnh&B~rzMlP?FoY16WdsTrNpimJk=ihRp(%HTJnVW(g2P-r*d_`8{i^XRJ95U1p7jPe=Vi1$IgDi`Q>X_oqhGJX;=aj~N@{Q@#8EL<&k5L)}t9%CoWY`iLeT=3OCXAVKSQfO;UA2IIynsGvd|0Q+%IYHFEhc|={EuP*1Pn*RGx&X40*@@Lapv?ltWhHu(o_OtO<zk>OD7k+BTNZ6*%r3zn6BXDm~K*zjR^uPLv3<L$uaqVysZSf-GUim3^tVsvN$lEHVa*jMK#OmNx9~G%#+(++)q4}b&RK~x@5m&5jx6@t-eQFfvO&rWkgHtz`eF%1bP+X#V3^EAnGWXYd#krZ3(L$c}bY89|tE^L_@+<B8Ko()*)Q}2nP|4MAKx3wT7Fxatdsy^A=XceUYR;0=RM%k|?-RD}o`a@dAx)_>~!S={tEUkhJ}vyk!uet+iJ(j?9R+E>waa%ivY@?)4yE<3}R;p5Cx=f^i;{s^sfPABvYJx?^@Hc4V*F#|a@S!>309#;_a!1i=z7SZGGBP+oj9Y9f104ImeB-ZL(>W@Yju#*E-#l?q?5N~FSwLc6pS+*hjbuqps?T8-X-fo~hliA*UNG>a}ltH_4k*9-9IFO*!E0g|((`W`i_rd0Cr7qF}nXOtY#GC6gjrkC6K7;Mq2-GqPpC0qw-=L8?{j{S-|W~~4*xnZer_Dfr1*3&s8n5a`!gLDNV)Svkc(6m(K7l-{Ngk?k!_z{xL7WslZi#}!#ByW_o$?@33(+-W%XppzK4<(}CSKmyCl4it8qFA_?su8*6JzF-QEm9w^ZQPj>R1x*d%X~ynH7D32NF)V9xv@v{Izap)!=*oD3R>Li@ejkQ2K8b>xvuI@v>^H}XoNY>E#YAJCaV?L^j!p5$k`l2w7SWF`yx#{$jM2=XDjU^8I$!5i2APvBHx{KJn>C-P{EBbDKVtNrP4XrV{K@xGz-B8GBA2b<bttdG%bjRW*y_KGC-$Er)a2Vj2*=EGuLT8+!DJ817(Pgm;Jg!%ozXt`>>DW_uD^^7#pwtrRY!PdhCNcgV9!oGi45nwxtHP2i(FXn7=2xf-vD0bqxSDmSApNctPkI1iv&K$)Gm=rHY#E<brf2+mKR9>WHh*ivdN{o({g&8P)q5ZIlL@a;-XZIn>{BNKl_L{ZpXVVNe8m4wLwSLj7<r9y>;M?W&R09Z*akbAYF7kPYbZEau9%68q_iOCwEz;50h{VS}0HZUA+jRLQabn{Il3hv3(y=eRqfv`ivbPOzXXRy$zrx3^|i#gZGu>(!7NJM`p+9;%gdok8a$!JQ(sH1PaG-h?319(_qfVSJJ><M9%J(kFRXQDZoaFu{VT=m0)ispDY@)#MYj{lSF|Rlyc+y^z`;>_H?kh~o~eOpoPsN@DRwt@QzsC41yLC>fk+L`Gj$l}YldI09!Vsh(Q5dWL3f)cJ1)!G#k3Ip*{Rz0>;#>$W`HCu^(+FK`-GpU_b+F3vjy;BXWaiBP4?0Ig|5lrv96Uk=@;o}Z4kuSy=2vSOI3k8E)$9OC{mQllS6HqGt+*N$ClFw}vG6abZr+|^DyqujO{wdp7zawqC3ad9xV*pq8nUrr1#L|`1F(&6bo;e_lQ5N0k^EtE_>tq9$C+$YIYH^s(hXNc*5MOLr3VREyhbAX*Cx=Km$Nvx<v(}GW!=Pi+|_6F`Vd0;{Uw|8ths^<BSr1#J`7bUZE(TX{Bv`%Qh+f0cwpbe_p2=|r!xLL<*BACPQyO*fZw8bl44ego3QW4IWCTJc?C}6#wHf6QC_6@Acf_8x81f15}St?2}$W5M-86H%<xEfKj`VB!4{xgUW0?>~^uT{Bx1we>G3s9)1)JCV<%|WQE=c9rW8n)~b_OP%#eN~J!U&865234wx^iP1bL@>2V7BGJnjLwPF;IpSZx3LM5B*Y4HYaPy7o|B>zD)WQ7tHFaPrPxEKF;J4(#19ryeO<tvSrV!$UKphs)zkULWlRODwmN&31x~sC6Y>}?9B=pt5>`46#c>XSz$gNpBnnseXb8yljR{X1IZ(A0UGQhF9<czZ;O!^=5R}OUU<R7w>2#@$%SEqLeQWk36#|Vs>>DaN%k57WDZ87$VyODQj;>dY$$5$O4hjdxai<}dS?~DCOmO4{4$9?=-eqY3k&{R`tTvAwUDxr~D)J?`jWi;aEM>-!dbGtWAlD&u_7x?Phk43KsEIa>aGmhDS>+#7SaX&<BGb@V8Q&#&l%Qp(9iMH0kv>0z$ff^m4y!HYV6|~V3vZiw3#j915ajq#gie)j4`Qy7Q@vVnZn;YcKZs-r-t`cptPZk(U_;5PHC>@fi0*FpB@-7qDZASUZluhkvI2R!4;J*HRMi0IPP&xVSg}GfZ$T?7E+?nK7e(_7bOYLC<GBklc$?}>PO%3IH#L~2qD@vM@46bsn};$=n25v`DHEv@j<9_&4s&>W<nBfE%zzVP*P(=Nz$k}EDA|rF0grt(E55>CuZbll1I~yQY*n0&{d_)$?&sG+nDv>0UexD8vkDxCFs(;ghQdgn1_kgFAP1-Q624YZ%J>5&evBezz}}WaR9+L}gkp%3*tPw8;Ku=jrwydiOQ(_CJ4yRCv!fvF>++wyn1%%jj?4XFAr~2ToOE<OsrQGk4S-Q&Jbc~sO=p)eRA4w$B{jQBTkDnca}v_}$g<bQ3kr<nsB0I#L4`DH6-XRhRsTDn?R><O)SXO}XF`eVk<5yj%V7pC4o)y?4v9G-xAD@dhYx<gVDeUOQSU#1eAoe5X+$<D$IZA43<kOw4YdfPIE+p^yYKEBBD!JHp4KG=g@f1X<3)N2DIA0+akVV@=?6cIlGn~^2A19hFWA4P><uU~-wPXl;UN%!s#Ab>{D^;^FaRVI&^SJ0@&0VmEEjn)B^Rm^IJ_g%=w3KJ1YHwl6#pYkf$asYFMm#a&G+3SCujse@WNaZ2#ak4Q}mimz`$cmhO!6@v~rr6zT1JPSlVbo7uH2MiHhJ`mt3T=3trFwj+I%k{IG&rUp(Cn_n-PN^gkkk_xVHxA%qFX0YPK0JLzCSvtAn6C>27j!<kD>NOxb_s$!?#JeGV@zQHOO*JaHJIi*u0?tnasELu7+DS`awgL9(`nVt*pf4!%oIk2k@WcmqEzZtpibBJl`Qt%Ze+7KcMD|pk>vV9|#lRIg;1sED&^4h{yY?7@2V=bX5HBh8*l>Xbm3FZq6ThpMiS5_$Uzfz093j4;ZXY#KnMf<n>^Gi!%n%Uy^*g7q)g||5X2#f*_m`V3qNIik=JzBSE(WbY4Mie+Pb8-$GB^MK2p@T`|%+PX>LQ7&sdD3yCU<ADz*_*wP+PWuOjGPb8p%&zFflu&YtQjyJ_61Rkz~GkQLJ2YLSZME=18y|Uirr=N5}3X4oo4)_fhmXm!NO0BgJ};_NgiX1oIH}X!`?L~2uU!3aAQ+W_~f4KC6_KmM+0(H9K<Z%0X5wG1qTtA+HimjE6t=l)<HaXQ(*A)=vO3BF3<a_zdJ7lM!@~mTN5EE{s-5MNcr-q$>-+<Yazm=;s=L?Y@r=LT(yCOn=(ud!N6+Xymb0j#PX42bjbtQAm1VQ;@wi>b4|@gR+~)LOT@edF6|`CZ!-3HT^eL7GSQlIQ9+E4M;ho_QFd0$lsaAdKOjJPIJDM>osJi!t!3aaVbqRK@yCmeGTGqL>O|ZBz|!HJ2a5|EGj>yFh?qTCzzd~#`n_;S>4BkxBZ%b<&|(^xOaqBXZq@9~pT`MYX)pJSsyEka*HC{5vYYSi%CfBmvLF4%ZV-!f0MVy|9w%3@{Htql9=p<$@!?G$VI(uuI+q<@l&l{97dZ(U4xT!$CS&FNNfe*>2SJi`cJvES+lHvYudC#rQ%FY+J=(~icb!99BX|{<)@smLVAUtq3gH|Ht<$^~&*@p$kqk@$3V9$GJ-}3P8z>r)9RLL8KM_Ig6vqga=O9LVdZ!wY{3wtCr(|IYK!BhCVnW8Q$nNf)k#ETVMA;-k5Cn%wC>K8givef>mZaYorMB(#>v&!tWZSszvDVIze&{zYt(XwZ=?hh`stCKc{p?vA<2(PI`kmfV&c3zZv-R1Q`v0^UbF#GFlv+ADxJ_=mu_*tS*nVH%7pri3y|uRSThTKe(=Fl-m;3MM(6`F9W*uC6-b^mjVEUU(WfMhfUAI1`#TZ5sE6npdpEQac)dI2zG3Q_U*xzTJ71P=ER!psGt-akKzn(&U{--4r^$L*^!#jU^DO7%M(w$TjU-La8Z7%b=Q@=_~oIOkG71!TDC}O@_@v`pqPR<JK-a)#5x2-gDSaIJkbxUj8`IEAwJ`EcLY%D44Kn_p)=I{DoKw7cFHJi@PoVKi*m^+eEO>R_7n?#Cze$+a>={x7MzFWV&PN(#5=Y0D)UFpx3HZuW11aJf{fF}^b2Uq)SYQJlrmLPuOrD4N|*fHHI+y?|C5G4rLB$W_suY@CF+D4~R*QKolc1hH70B)v!F>!;%dvU|WgUaJZF0aY^RxcW7C8=}KL?rJN5)uMoQ>knu?PJ+a+K7seRyuDhAs}fBRGvtK1}6qwUU!hvz7}oeouX1`gRRRM<a=P?zz4}>QjJ!frlCYEUCCFH0Ry+8QV0~7aHo!HB(DphL<%aPL?h8GsX(w6j7yuUjy{o#6}Q6fPZ`Ya)Fr5tg2_k$&!fF~+{~qJr7~$P9Z6G(gq&0;(e{a^3X2CKai-2oDF^}G7a3Xb0X;wzw$Y27(zE1Rx(cDMq<YavE2NT3$_te=kF+V!PO6g@LCS3ENM4Fa^{uoKmtaeAEB1ORveuDi+DILXic3W(fnK@_rY`jHlEVBiC#$qk<yJy-&gV9lm!OT5x;Q`#c8wlDLwb0?c=CZB9vLVxYJzZv1#^NqqsC2LxKEc4K|ngYWkyntwJCl8mNm-&mu?9|{U5ha+cH|#gc+WnpvUxL9V=No8W9FoRNx#cQ<fT4BQ)o9>O>h^G51?Al|^XUGA9fJ!AzWcKb@y6j$|y|jR2rnur~RnogDj{c+#>`N@0}v!i>b&ggD~F0}DVBmWNISfgfOuca#l^s{@Hon;<|+uUG)JZ?VXAmd3HSv|!EEwRRdtj4KA16hMp;Ya%CFPNu^VAV5kNZ7dGfiR?pli@<1-aumN{##oBxrR5x0iWN!XX6lAo6op98f&?QU1}qX#0$Na#j{JlelfZ$91CdUrFA@eHnfoRaWmcUBMe6!<X7immzHhTStxj3T>g3C8Rw<*D&es`FhSra@`keA+mrwD8UMGDiKgOPU_I;82Fy<U*ZLiPCILMObnf;@sIolX7cFUnMqj@0j-?uos%p4hSy#`)RtF72pwDVf`5w;x{j;#MjSvGRXG8ay>EVrTFWJ0rl6E!Y40zm2R>Dc2argSKU-UX?wAu5YOU7xYGj8(HFrA$*q;%PD)E4xrL8!x-qrbA|$jCZPA7isEySz9q9>dqo(MHNQsk`=r2CP;~?XFUB<NprOl<NR)Ot~Jxg6nk#>uhU|jvvv8_{bQxAlzLv?0`4)XPY<0GPp=;;sYkWd&JXIL`MYXweQ%x8F|RoyuQwSKER|uY_Oci+Y8eRy!&p3&Otk2=_TImq@jFar#cYr<fJ4nb)0r#9m|u)bJP$}9ZHp(qmR5UZ^rYGT{fXtZ*kAYAGrzTONw@yDT1?K*tj2iKhCRS9>@TZhV7OF_nJ)kO)BH{6V<oF=d!E==iCa#2DNKyZ_Z7z|mR0Eo+J45VT6S}^zylD(1VRvr=fMX;fF&AfMf_5xJQh`mETll9gMN%JFDYoHP*AY?hT4onW=*Wvqa<~ad|bMTju`rQP*BDmkju~0jx(rK*Jwhd0RRD`PyiSpl#1lRa4;H8lO#;@1Ek`~(+f{V)KDo*G%%)|VusAXzyJUs000Qc?BweD8|YcJ>@<05%Q=1rmFs6fPlV>gp?Q+Rff1S~<eStVdDM>r^GW_XDfkr?yf8;Bke*?oHS^pegy3RqazT}A^W-nk-`P}D4H7t4h5Jq2oV*|OL-}0-K}<4fitfk5h)|%Wl}9T1v`3u<M>)+1Kl3K9iCO6kXgngLDOANOgc2r4b^(>1bfVOP)p@G6bJ)}#l(r&83#|q$Hvg?rG{qmR&xCTecoo=LHLn+q{z=S*JIUNAb(qtvBLixI&l>1ZH1+@0khg8@8FRe829mE|A>1G)WBt`^mx>(7^}tfdOCHgfOVJS;RE?lImCB^lswqByn0mY?3@z!QLlF0llbZX<%yJ4!?gdpH?ptSvd^Y(n&mij^5sCwV+_qija6zsjZ(>8beoJ;Am+#sXQ%Apm#vA7{rRFAX+Hl>2EC0`3I+p3(1sZJ448xu&z~1CQ-3}|XF{dhZUiu|4#>8Nill4(x!97cm`IToKYI4xNxWc`Ok19$DgJ*tLKhQ)OiJ%D{!m-k_9gM;zbm)WPoFYPI!|faUIq^OUHYR{|PfuR_X+R&`5C<J6;KOPKIaGg>c7rn75V!krV4motTGbeWToCnx3AerE_DxH{Pw1D&#=`MS@|e?jh#G2gicANqI(w#Q6IQ0l5n<vY@qhtVR{xt^kS!>K6xxWku>b3dH|T8H0a>7|+|+O<ZKS;huv0kd?gjTm)o3jXPUGpvPcc{C6wY9~Kf*zhVWu(=F>ZZ|Xjte}oRVy?-dvwD#4-{Yj1Uhf@@l9CIlT{Hw++43(-6__5Hs<ddRliMWX=e*YhpUd>|gSH+sU=Ge=b_b(uo<=e6FY@-of*3tOpA=Ze*b_mIf4}FJ-E+h6<IW3v_sFK6Z%|1Z_al>0lsJHVubl4OJk#-W{ugCAfEFZ{^-+#gQs3#-?2>a?Kzz1XJfi2`UI}+%Osn*j7V25jqf$apzOtmVnUGlVl}eNf9LGg3j<s@(cC!b<`7=QJvemr4`#}8iA*>OZI|CbqpxWsv;#3so>cnjbNxxrl>ev5sjcUS$Tx=*p0Qw0bG@y^35!48n@N9yO={EXnVm42PPZ94SUDG`f){}0&YoyUQH>D?|798^W4BCzPFiYZ<-_IJUsZ0aqNt;(oJcfh8XZ>mO;w^*%`56i<4t$eCrnQdL=K9I6NR~1Nz1HILMmH_2eMRKBAO<9L&XIV{hc?8K;JrMKt8t3b*DR>vI}L!1)hvc2gIX{>}S3ImDtw6(9eImB(_LH)JACtkEbSnBjsOP-Zftsj5G#26!s1^=O$KUHiqKikTPZajs`BR<_Mmi6HKIji04As&(L5?-q10Y#PPDEHf3w&e4i+D`M59Do`c|geeJ37g6$}>Krd@C~3{X6wHW+Al(*lBbDt5xNbzLSyYhBWtPL5IT)pCiPQ-iqzmYQZ7XlORNCxDCRXHL*~SbI$^Ya_(vsj@Wndcf5WXzln8d7a3TuC=t(@6zCNo9cC;oxTqTHE0r^{@DSvmgqm3wiJXNmeg{-}-77%mFV$qsWh47X>INjv1P|2F_!A}deRT7Jv=bx;=xLPTX%-Ae>d<6-T*TD>wpz8Od<OVuf@&4DiWIeOeAGSFKkL7|~!QWu?9v@flaw|MX5c2!B@F#2fBs~)Xo|C2CuNY2p;hX&xtTLQpR(DSjA@X7QA*aC(xEugl6--$^gDG3sU1ATcX7?GNcgQN%hvJ@MtW5uC>+rp*gW0jNM7sVsE;LNiGjej^$`%zHm)>0ArNw<oAL`6-`m|w(aSFydZr_-bz#Sg}mu#Lf7{<f+tOXpFL9kLI86;%$Z%lk}Q^g+jT2klx6C>4fD5k-yj7{uK6tSR^o1e*tDQQPaV8b!pTPW`Py7~PIZ?fTn8PqS46_G&6CYgJTPi@O%EIch_#L3|&gXE_AYpb}7UU)wAU^~N%MGwIL;HT+nt2;lhgmX{)CdRis{npI@wFocKx)=%m|e41ve&8vr>0f;lbj*T|Y3x!8&QkDxfEtPjwbWHpjYB+%t*Pytg!682gPoqg8`=_U=b7MPTcX1UJC?@~j-Yh`?_Hdg=VjRncHv!+5&<m`8`1*}_7<&CKxhn9)F=iG5tigE5V~8}l?O`1@US5?YuRrZB+CX<Lh<-dllh^us642s06}(Vy>~1liz%>Ok(%S|>2W}+70?dp;h)!wjJs>^95Yx-bt}14UT>UtuRt9#aX$3O`na*10t4b7*^RBW$bpUW9qdXWU(I$OBT)iZaPkVwezfXwlr?^w~ZM<-1ClB!!ILkO+Kou-^8epz<lg<xvw>*77q!VB@2(GZ~K|kz>Of^CkAi*&<I|gmM3Ox~6Qc$+jU}IPcHUC5|4YzO>K1oOSg)U1q?(^<Q-O#(|ku|$7&}bgBO2Ih!LbeGL=|j*Um9aTyk>##zO34)wPEW3RLe6SRvI9aIjoiN!>}2sddAWWNqQ?Wfa?G4a+N9j0FHTZ+rB8}V0PvYaQjtB%5KlM6s+a}{>i6Q{11k(efSd{@-*A?5)@~4*j8haJN}$^GYj_Ksod-nVnE=tVI&d$w@2s{84L)Z$9!eCdX=2lAaAG8bD!js!&pWuba$tjMHmMuQ93}%jkv2w%=M)>}<y(ey2u&v74k!tKrvID%!(87c&`vLl<(xj0ED!QKaR-SesPqnps)dKMVMk9C?2#*bDfQyS5%9DoF!K)Cc*9!Z&yoNl9cuw_h!rJj=PaE7c&n5dlS2)y<jX^Rj`a3Bkvo*vWY_?3HgS@fh-W)@tF_t=MGgZ5;i;Bd^P4IrZRF6dq}}5cTpkE^2t7++8-n%Z*l{xB+4rvVW2N$8L2+bNHJ)PUz3`6cNulUC1B+128~o={)2#eUgQ2GZQ1jGVVgV?qya_S{=hi&7l>~k^{ROGjW;1hBK*>IRu6bVW`h=ZcpIFe|y6)TYMcRY%)JMpC@Kse&9EAH;u)INwS;1;Fho}Y9*3xuPcsz|rQOpsfYScwsJIA`0N*Rg8o6e;*afXqX>_Z%-uY)_MoIux&G%li(plqAJ_bVkqy(i<LwZ<p=UeB!@ABuctqN4GAZkVPQ48J9*6%lZizEk&vV|Y()8~?^EBruN!{VO?}m_N3{*rPpsnp_;@?P{V=v0Sayli?*1Bp1*E3b@5yvjL$u8V$MqsLS)i%;rP^Tary=khz}JD|#JmMiU~k#wCl5OOI-x)zbM1x^XF}4z~T_^oBS(*y#h{9HTG=IIN!LG+K~wx<=pu?5!E>wd5S#ki*=qHGi;u;ncX53#l~$c3%NKy;F#+d@=>{L^ClG)~-(8yiT)v@qupB6cH1riCf7uP#bpOr-;ajm9iox%njs4j8p_EZT!B7_cqB)5V!J{3?>Plm&qAai<>4#Vy&^2N)lN?VTa&{RQe-sILqatO_u_lW<WR7GiL;TQaMpV_-2d!KsGDDtX_k2e{5#U;|B<NsTF+Ol~c6bBB;|>go(p5gvF!xm9uj0o*C*m=zWPuM{r_tEccUoLyfGJ`VD80qLK6D%~M0&w}#k?vKtGkV+fL$P;HKF%slc}0NaYr1QtRsH;I7Q3qr6p(7FIDHW9Z6cQAgjULm5k6Bb{H2t;jis-fo1ukSWqV+4>f7PB^MP$px^+&T!Yn~0QTkTZJ}gOrShd<p2TH*{vfbgFQ5puMULK}5kNxWgJ~eGQK+vOX~p^X6os*oCSUZH08jcMj|Lsvz@XW3q`I5$9$`-F&qE><Ya?T-p01?&Kqd_e*Hpv}sXEu`?nOjkp<}JzuAX353}YXE;Zykrge(uAce@#Y5YJ3<HIAfyT6TIu`x~8eFc-(&}8kz9148Z+MbJs(5B$(Be4J1*A%2!+c5*(&UQ#YX6Qtv3g=~zfp6~zu{HgqW%VmR%7wCiHe5hG!h9zV;Q#`TpdVPd}L`^@7N1ffCui}K6Usk(*;5Vf(4D|*z|MVuANZ&SIGkGj2z6)vIi1+%e3ZaAZ1RVo(H1PLK;VvfQ5)vZ`ABc7p)z+4kt9E4n2b%u%r@)?4vU!B%oxLKw%uBC3wyEG_)4#K76V+Xj#)HD!_mmlKmTs$$kJ&R(0M`7#|ImiGHhZNM%xtKf<RjkqR~IsUy(+H4RLX4^Go57}dKS3Up%x|2f?Kp7szSbTrU_j9}1KD|VcMJD#%pg!CQgpHcv|Lw~NgKwc}&5<D^D``+z9^qD}QfEXA?0J>2)qjj)?7*U(B`_#nj&ZCR^zza_~NTp!1)3rwRSAQLg{hQywI&g8Yg5)}J9_aatoarA-L1p`q!bfZjTs~wtkWK@nyNU)kyYr#AJQrQ5x<z5T!VO^s%+{c2)0C~aWuDI1hALYvgbYw{5Vs#|O!L1g=o2;Uz)|2KDLR}Yp=9ue^&~JZ*5$A^3R?mwMjdz<T1xkoLls=-oa%ll^e+L?7Z!_;#-vi>pnzS1BtjbDluhcQqEbnXMl@4IolH2_oV^Suco)CBPH2GR1#utnQo-k0*CvE(0`(i2M)YZq*~9U9`7SNO?)vMLCXSMtc_FMVhdbdXnT)vqUi#(VMEV)3l5ABXsI&$Fqa%eg6r6gq?EG^4LF67YbA??TY_k?~(jU#({kvy2;IGi3kTOUP86FT-POjE6Df!<sHM?td;AK%PS4}Ko?^slUh^!U8Po@%W!VbObZqK}4mG-d%=Mlh%MD43BGlej|^p6FJlX(>`g&t6@r3(30KGfy2u~UBwC|NR9T8Q=>Gg%>V07;2eP_{|tS+RK%jGuT<C8ZVbj~<zu=ToL5!!$0D;>9iWLde(2?7v;m4ebP@M~L(9oBZm>as^q5yB+t9_zebgoP&#5&FK-$>0!b(rShKHE3<#Uu1vuH?C0mEUC$Uzv{9$esrh?hcC|=+-P!&!r;e<RMT4N=p}_uM2+q+CD`Qtc_#VwU-2$9}2yd5KOST7g2H71#*iu=x$uSOolZB+aOKGvIGzM=ee^p!eSiw@6QUVKgy(r+0qOu%z4S4+D5VMTpth?FYWcuskfA?DKT82dg*&Zo<lyTT*Z^7?AV2e{wM&ly{W`wu_o2j|5^_WaK?^;)&KviYJ8EV)|z>mlv*RfhUg2g|mjnn^f0VlW|VGMae40O)f>I9sK(Mw<|D{lb2%c#R8>zYv3w%ZV38^XABK@KUB=f@x4S1nhpe|<qm8~V=S|7I$c@!_j<&zsg${gTLAP#&#_w1$mgpH6CUiQt&$OUXUvwyFX-HXjU0jv*c~YU=x43_66=uj{_pa9X&tWtk7VoJFEoi<vKAt=~*(sGCR<N`egwCIuxMlSjr7>M$MlDR{wDrBLPkQuzUJ<Q$Du9(d+*wwr?EcJBJQZv2Bm=Y3fvK`GoH%`eeQ?0`VthU1Miz}yR)I0}*OpORv6(R$mq86aFEB(p_~8#lvxh95c<>xqf!=CVWfuHdn*A^qyAlMeh~YMvnE&Bc>pkA~?PqYO7GAV!k~YvJ$ij53)rd{U8c2pAkDZwy$J<;-C+43looOOCR@#lVQ9D0S<e5G1E1@Ag`g_MJJFu(t|bL5>kPVvt2Kf;K>j{`Y2Fpv^|LNPpi~Py*isvfpR_`7ym+&%GPr_+7`)&;w=&irm6z1WgQ@vp1*+%d(Og;&FzD;qzBMaD|b$*QTsCI*PX`-jRP&XuW=hTc)3jwrT}T=d0BuO&Y)4`i5kG<|n3VGmm+y3@jqx@7hN1lWT6W&;p7{`UnDLdl2R}TZnL`qa~yapgE7=((Pg_aMe&Wk^M0_P`18xbpVNA$4%4yt}Whg*<O?qLxl+i0RxUQ>1XPLzZ4w7WXeG3URwj7g7>r~9&8tB7XbcPGfJGvm@Zf8MRWzWHMM*@-e#X2F^FEuPyWFGS<o>umFLPeVcwx3XRc4OMP7r1AZ!O|gnaq6TQzZhE2{cYp~A#B&Th5*=w~5)Dbx4yvFNF%-lqcTw%w}36`BN45Gn+doq!2>73dcRa@>%ub^?tCxWb&4a@{HZTiKRH&nPnijE~U?kn5&eHE`UQRU$-EE1>5M$qr!A;i7vPFDt3VBHL(@RmIHr1}^K?owPP7k}I#LhA>~hOw#3q!;S|YCkUQ+MONh496c-~=N4SzB8rXP=`7|$@$FE&6DPZ{A2cD}?wc&H8T4KWAbu%zAFQhh@cz5_kP&|)9rsC$WdWJVkF<_v$6}t_+aI*_w_qTE6c>L85l~m~{Bwk?Viyu3pM?QVsvwKIXJ{nC26oJ<Avc!k@+C9)SLz`v&)CV)Md_*)@O=l^vm-Co?6}vWdbCPnXQnXLurAl$3w?^fDycjcZ;>;X5tFRYTZ&^r=fnEqoqcxHrq!qT-$xh3usFa8+_FWZFdK0^<l9*n58oE?W@D61Q8}%F8zFyF|0}Ex4a5T5dSl=jm77RvD9wE{m2zbz&+7=GjYcV8zSaNv-wz$Y1*K;Cw{%IF8H=ok|77>u2D%Cmq4&(D&MYDv^bEE5gH(_dzUf6D$|eDME>o@}BkMe?4va@_uT&F{s4<fzMM5Cf1EN$6m~NbyO&gpkswtAOaNG$o;o(q{{zAJYr=aLnV2Sdmejhbkmp|+-T!MyyXq45roItb~BBJJP;bg#Au^MKV6-Zd8x+8B-#Rb&b2SG~BlbxPIYc2#E7F`LtQkEZ2L0l2Nh$Dg!3+Jqe+=v(3lx^imq_VuvKg0mD<g&d$=unNtu88A6CFjAWs2_47)AUYBG&CFJ=)@0FiL`UN@VKTh<O&?wK2WmfbZ((Y!Eq|5pphDNZpQG(o0@)=t)VJkiu_!*T&N07j@Kd&qQP@wC<vN`j88Y>+r6kCMuJ?S%!pfO<IqSwyN^nTJn<_fow<<s*XM`1dI*lr6{TtU^Wo$)hB!_jY*inB9O%OV3Aqc5YD$s-3J>&sOHij9n}!gTp#7e4?!qAhvow1EPQAMSricNis^JE4e$Qpl*6N4W9%^Iq&Uz0^GZsQe>%0~xN!YRH#{BS(hzn2kN1xTmS(ST*{Yv>u(~okLC+smI9mLfbS<UhVR(XAf>V?A4Tu1?qSR^e0Cp$(cm<>Zh!_(Nxz3L7z*|goQhiVgriB0DkraQn9r|~NL^M-v(oS_duxhDeaHZ`PPt5%Z~{j8A;>x`r>N@XtT{4L(zMeku?!`o1NeT3ZuOLhh=v%Qagd<}jc1nFyH!ezL#L=vvgHI|~iF1%HGeu1g27rNkY91mgX6~nf3xzKb%)9w1a_1)GgyQtfqbRE#7D1=*R(W)O~Imd|^_%p(p@<2L70pY1kF`S`NKE{j0ygaZ7+`@9XSW~at$9gRZ-+1M6lE)PkGryOwK*Tggka~}r#cOMXkAHyBVYOo)SG5d5m<~wJou~oFD2w7rA%MCd_~rBvL&31QK4879zp$=WtTvXd+V2&IkK7eNPH2QOB$yG_?vVJ#j8#rh1kNh(4TM=3k&i!}rjah+gn3mQ<3?)$#XcGovL+jVW@l4d9gH(X4-#3B>`q;Qp$Hs@?)EE(UV@-_ss?(_pPr6+zapXx>&8{WTVc>{B9s1Ad$Yv?Qh)nTrg*CWx29VIyGPKHDW?-SrGbzLoAj7aqzZUneAg+!RN|bFVT&5J$9NJQWy4L}l15S4$`S$xm;@QCjw_QmAiZZNnz8;maqb=iDE5;dO#0S?5f%)MJ%vuJvh$bdU{HT(fhU=o`~9+AqG_&+)ViM};?S<@;}S$TdK*FK`7q$>IBC+&3t0y(`5HEEBrfdokSB@Le(H$YWn5!~`Mh-{YeK*Xppbp~<ToqfteycZ_n%WeAvm{2?L<nv)z(6|QA|S9wF9^6JV(eAdpAzi=pv)zbvyb4X@qV8mB50B$AGnN(Ye%%`^T%|CBp(P-rj2Opfz+qgA>(7K{RuwWM_?}mh`Z5ETvl4)#dm|+q5TL_Z3`@Y=!ql+q>CCZ`mMkU&X#9D9X?z^2K4gMCK6VHzNr?jk*LOuZ@#_iI22g;e(-zFxw(*3IuR-C;&8>akSF=-Ij1dQ4<`hdzV)6GVF3GpM<K`;BbB6O1{;gNrYmbRdON*+>pcVRzG0XhjhSs`Vam8QrrK3Js5@~ef7cBxIqZg=q9V1_h~0k%lut*&>;@tz@%+##l1Eu7w&grhW{C5A&F&D{P)zFxlz8%6oJW~!WO0d1zC7KdxZ_gaEw;(2Sc%DH4ZU-lH}|k?3AM5)8RlOG!6^WQa7QPHIPV~7}J_JssQO4CdL6bh)}envINjl%O9CiH-e1IJ%T}^naw90GrbA%D}<lwC62oc524PAyFMm_v!qDWY2w72fP_aM@ThuWk%wX85@9@pxRkm~6ii(XQypLBgFAp7h=Uw=QPsOpBvEs67y7?6Y@iIlk-Oz<2Z<s8tyBk-HL|JN;4MwbHTdwz(UFJ#nQBd1>7Jw3FZ2C@qz~&#FtBYub+V8{Rc6o3-(slK2R^ZSo=J#LiCtx+ZwNA~ZR<Rf2&am(Zo7Bk3{kla<OcI#KLebKr3cdc*0!r2#{6ix5ABXHdlxDITqMN?=X4%Ce0f<40|KiFEfIo~HXP8qQXck^rgaXK>3GC*GAPJakVZ~cZ+-Qzbd0#VT0tPlCgh*FVU(n8#aA+M1g7zz6AZeVflwR4(I}OqctK5hme-~b8Frb$jgUU;0A#1!GxJlR8+Y6TQIjIA7qtLj<G!*LG(eYxc}Xg+v>(rS@1(PF19+xgXmJw$#aSF|$EXAggs3tR&`}u;dtnTcQlk{&yF19d!xvmU2AZig=A}E+p(+J8n!L1Qy6x)8*L{<qWgeW9a3bG}0%9J2wobDUECf#5&Nl@kgqbDs4q`(HvaJ4M+@>u!XzRrSluRpSpQYhl7Zh^}AV9Fj*rGM}5;qk%EKktCdB-&0u}UXQVAw>$Y|4`R6Rg?G-QHrea1cE)(^uNaO;ne$*0rrG0JQ8p>?$?v*JaeTg7^;G{VUGbGt=#ou8MKWJyL@4a;)$6(pK>(NCjs0wepB*z3Y~%T?Nb~0*dx93Z7DfD}mfQqOe`$jF?~w&K=j7H%%Fn$U1;JBPXz7s0V0(U#M3jk-)DmZG$C~K?l|Czugd*^v|3PbHEu(*?T9-Ol&WvJzzo(=w=mZU6Vb4q}F2|ri7I=tu@rIAZygX@iI7~u+@yWt+G5^;4pXi!5HIpe`u~J9zY$mXpG(+mIKR4sa9HCM^P#wiDKKGQ2^Foc?+U)A5LAT`YaS-S$?V3YqUftgScuQnS=>__s2i=1spI`s~d!H5k&4tzaIk|$Y<yLO-q~>?_T|nhAV>_v(NDTEBM3vyMkAZZ^P$3Be$}+QZwc#dtC4POB5I%wyrL4dNd!l)XJXTdLQ?~jcZ~szXU46^bE9--D5uY3#HP34SvI3)uk8AVBKdSdz4|m8-}VL(bchVB9yamYfX{nX+8YUufkl^2JvEjMXVda!h!ve!91!6j_sqL?>6vAweuA?aN0Fg3v6UFgwK5{a0nz<&x4Jhxk90UcoNhAP77a`O6*O%yj5%T2SLML9?zn2HqGw3CV64C=9Tgx%(>&>-gJgD3c%<h_L5y)-k=oNur2-R@67XE3JaIHASxSBt%2?w9AC4DC=&w7nbOhk)g=5~`2*K^%|~f`<?S4p&1F&wpy`Xp6u@szOYR;5-f$`gEM}B>RdCN@t}D0>j6!36__ZPnuseJB)|s$;^EaqOGu5$ATIn12LiU9HV8r!cyv#0dYNY3IxlW|x>i|2^fFS{B<cbpo?0)wr1S0&&IeACQ@h0h(hSj~)iJHw*maxsYN8vvL($4e82%~yO99i3kMOUoN6%fPxDeAbSAWYJYti<?tXV;d*Z+PA^aYmXvy%OaTfptQB+duZJjWoLM-ggm7>HYmZrOD6pLd@87n#D83ZqYun^;(&!&Q|Z+<eQI~d@9Qc8ch5|G->tIUL}4*mUo~p!BSjDriiNh`P0TBPjC3lNcr0+0O46bya|H2xlEy^Vi-)My7|+0sL-8Y=4yGksX|=Uy!r@204M%iUL_PJsuuZ8huk96;SAUV5u+@7iuETKdWsa538a8kULOet0%^T9|327INFg}g7VR4AL=tLHiNiRgL8((f9Q*p?aXWz%of@UbR+`e@8&x2ym_t3lR+kPaKQrXAo$hTZ0N$S+0&bUj&3@I^riDH<;;o`F<IJP5is&%|i!Sg3AC!_4rvi;S?1=@Cpk-i0zTLQle3<h;<+(u)mZ1dXP$QAX`33W@<rf~V0$c`c&T?26s#bq4YK08<0c}L1XJ+3eB}lgLnitprvOz6C65{jyV=qkd1e7bljp+}kn#I*TzE)&<2!!F%1jL;2t&Fk3JVex*+4ywIv`06)li>4C^&Hu~Swj^UaWi?qgBZA5LcR>rs{kECp}2Ru1~iuPPm^k~Oq(MRv2^5Rx3HzEY#kAWXnQlLfza0=rWC8KohSL?qj2Ubr3QIo$ED8;GeLQ*ZlGs@lb2&1LJg!<&qjR0Tt;BrF1+_@3@>x70ow{tqMFB!^#2FJr4&90#tr)f)$fzt!6b)0b=X$wH}U_RL<A@jab!TJs-=dhduZ;|57jr$F)I42|Lq>5e|n!pR#J?tg=y_d85~h1wKNPh#k>kyZvILtlG;@xYV~Yn1&4PQ;+s3$BOvyN>Wb{mHGr*Co&Ou9bk8#p%j7lmAFpCp&W33WT?#@(hLhL_q+WuYG*#NN1;ouxXrX%5mN2c&M=8_1BInL)Yt!K!HF1Ch_w`O9J!}gVCefgK2UFwsY)uZ2SztJ^I1Hj-4fokV%zwdQ;L=RFZkshuGFm<KRf1#+_IGQE0paW<5yyz4ZAchBdzuOn<T(>nH#l4T-^KDzh(7i0lDvDTN=0q-lh96KPa*5`Q|?R)TQX$isW(FF@>CiKpR)O@4T)ZvJysGnaGI=ws~NJatv!}s5{Ft31CI{7X6wt)6&QYAJ!e}4=}wWlz~baXDg;5ZzZ26^f?hViAHsypkH}zCMql-4tl2VM6oFfVbM#vqCe~?+p{{A{=*G}shI1+cD&v@Fb(_%hJ+sz(oM<FVEHWGH3!=mNf@FXKVxlx|DR-3W9f<&;$JHoObwsG$b3%9tY9f5TCT56<VUaYOb*Wkt%X5i2P39BwgB_UY!qU9%al4C9AP}O7@W35T{k`B&3EN-}X0nk3BUg%u5^%J3g4c}!$BLu8uIY3ki{rAo=~W`^Zr+<mR7s8ovWgkXiBO-8S077h|MvU_6*9Z?o+A8DFICv-^H&7-m*k>va3G47$5Y=7AJaA-w%kcpi9^VKYlo%<?v~}0-?i&!3vuBmnHKamaMZsN=V@*p;3;_!FnpfI!nNeRMf1}0xd!Z0IC{3s@tMi<1$b#u>P?Qsi(IJ?#&<p=fk<f@RRT-ht!3ja2AnQzF$9|Q0_?sVgC0y6tBv*_Oz$Uv0BH$ydEzN>l6lV`YgC%;0))Dc>HsGSDkw;#>DF?~>sco`k@>^kv|+fTaUA9m&7Ax7;}UZONAd4XdXjrbClXz%<(a5y#-!oEZp7~Z>`MY65qMn(60RflN7*Qjj2G*)p)s4tN2b!+-6Ye1OtP}4-Qgzc`lM^D;s=R~gw4B{8HF;D13eNYohSM*E46>v;1m#Bq6TIWPB}-EGcRDFi-p;kD_DJww|TDi3s&)Cm6co4;uC$qkXf3MX-5qWaDcnUOiY2EcKW-6uXAe+F<(x|sik+UBqz8tfl9)!e+{geEr=7xWXxxA1MDgU`t1-bOVE-yZ2(`KL9S+yt8vJH>ULBmB8&(iYDR>dS<`F}=v$+O0jh)k<C=vVwgOi4pDJoa{MV~*>RwveJ0rh$B9uex1d9jwIu~3(mI9Ol-2y0X2;_|>3+6y0kP+Q!Vs2@<7)#wBeHfN7*Ti+~E^83hRD`lm`+TA_HSBH?dv=sAM=ORc;{%$jJ)lf`M%O+}^L$rxYl<oMrZGQWb2_3Fos6ZVM2PxTbwG#?2`D$xX5;=YO&eR%IHOCBm;IOAEkVB}Qwtkq^vWm_ML~b~+4WpZW4|x%i$>|IlJDCJjhD+JAAN7PMZ$d5EUal9)Yz@8j&y!S-J<&AyR@)dl|Bp$yK7l#@A9aFNXh=6ThDh}NY5gEN$G>a4aL1Jn6`Jf6O@n6Y9}$R-lj`jHD&`Y%B9a;_jMg|T~f%g#=YYg3el$*b}S!II86&nuRK^oD^!}JyW;luP+l&-TIrFLugG1Y<QdU_lRjBt`}0@1CAH3U(yN7MJ-V|-7_X~3g!8(3(kNd@;$}~1n)QEH-(1p!@N3pW3X$}cDI|^hx0pK1_-9l0U>lnoH_Z}?N#**)Dt)<%3eQ)O`gY&jHagnAuAbC0V(vM!kCy`*k`LAV(Ke*%N+0)jf1t=h914wEqAp`sx;>w{VL%r)2ZVj*vr+6%#aydr#f>F%W2cdLTC1M0thOwtg?=Y?4w=+76^xL^iW{hH{d6+dwUVCkNzG~(m{9BME|qm3un;rp1>$_FhVt*l+NYYXrJdlQV4LY4a@XCJi&<%S(VjH&#IR-sM%Pe6?ZSCEV^mz)N`E|UT}+4iUg*^-3v0$)ees1t6eaRr=wAAmcQMZjg+h-#uT{-q<h?Z5aaPzj^=Ws^t?DiZYgxO1s0u&1E<PpAqZTzKZL_3GI-zkjJ=+OP2oyEgnW{^=q@+Eqavo88m}Ns@Zq$;6?mSWns7}|f)guVG%G(+!9S@Z*l^^;@)ZVviiwmFOPtZ;bZ8s*G;5+GdJg{Ceem*>T?#pSZr1E_P%8{1OG@_yo;F|GW`YMg|da*NSq*r_R{P_Ieob$TgM!udja#!nia$dg6VJcnH`0kIgr>RT{DX9de1*S~LIzMw=mtX%96eG1(KyF*<oNXt~P|Fc%ze`sC%X(X<|Dtq7%C=c*WrYu`o$_s4uM+yE!OQ2z6m2AOOq;PY+7pZ=MT$-)Yc1-I!0(Ie)B?d7rR3?gga}(U36YX}z13MkKln!(?TEVgD)~}GF68h}_wswb{eYrA`!251oqGR_O)t<%i3dVLwZs=Q-)mU=*h6Y$Fz87PzoI4?EL5r8<xUjz#@f@(_cm#oT(dMBSAVi>XV2};$V1UBRJ7?Y$?^3d>+vNKBO2a*uRWYe6DX5K;Gz+{YR_wms_a=uFM=?NvJvNESYv8noA#JyjokL~l6^gOqMJD}@~-ae?5ke1x_cI~BHPq`e&)ZwAPp?QfQSQ3WJ+v|coH<>xnv(ivJW2`)UY%5&VFJXrMV~4bYUD%mo+rzl_K#6zgzvn<NQ(CeBxSA1?b=O=aHmog3nTtaW?CApzijdy!01iWh=`ouJK*QDxFjkj_voWCx%{gPWhLoT`NZ79&v2_S#`cv)h5k}S;t`JlMep>!|seKJt@RSop#elLXwY%Ryqb_F`9cbsUOHd?Y4~zvk|<QOFXH{Z52yJ!y4GCm8@kYt5;Wf`HPsxGeHh^xyZMK_N|Mcm`b>z0surDADwbzN=kE9%7xbV&c($4*J>yl=ro*)ACP4ADy#WVEgN|{ljx-Inl{1+>m{MbI^&Er{$CbO_v+ET+4;2s6Fz5S`)Bgkj<*!IlK!ON309y)P4b@7-OJg#d~T+7)wgBEYX9{UL8Abe^}dMj(^#Xxj!AhWvCi%HK%&p6`y+9uklr1H%rm|QjFw1-V)~K}rT}=aWWoUi30{hdpSK!M0^>jm?0H;X<v*X_Kj&x)QNjfR(urFLl!Q4o1=Bl0!iZmk2GjJMiXVGqWQ5LXVrju<-K1Y!ekrary;h(EQzj^rHu30gcjGV@rA)-cq|?&}D{#x$i-XFHto;ngrWaYL)8R01f+@fw52?Fv_m#Sv#C4$C;~F56CJ9a}qy8|lhNP!^vksrQ_}&FEc%T~SQZBF%*0}rr#I=AxqmhfAScN1@_-UMVN)x=&o9U#`S+Ek8{_`l{`~4;9mu%?K;d8&GApi3%MQu>D|D%)*H<R2*BO}ttg_7b3@nG-w2A~G$5>bn?tP{Efq~K|>H0@d}4BCqo`mZj1q$4%evhH-xaR_!OWC9HF|E;y}?_|t)fmn1L2O1;?m$PO^BzjupCkhh~WRze^w{HDxzhKu$O;G+sY3*70e_E6I?k}ep+&DNIXPoiv2^4pl-(LVzclA+&;bUzZC!ld^%I5{+47JW?0VxZbvOz?$NOUps5YYew92W($00SVC0Q28LM38`okOda_7wZUzo*vr}Vu#j5v2$2~gFZpQ@?6gw5p{_P2OFpnDHDmGUC+&$^U)^92o6|3s53N(6u2OXu#-cA3}nX*9f+VDR|g}k07J$HMTHMIc)^1ZHs}~(Cm6wm9w-JR@Zc=BqIrb|2+mp>iSE<tQ$#eXJB*bEb4m(`Q45=xXz&Qf%06^jrcsNE#Y|E`*I=Qd;UdKai;%`jh(n?GtZ-pjJ!0Ycbbq|8zEvmAvOsiD!2a-ZzV!E6y}I{kbUCEof9D9%<>=@r0Wxn$NamviNXJJ*C_QBCkRznWbgcWLS=Hyf0oW@kVSk47&Io}6I4>n25~QB|l5sQSZjp)G!`8)I+^dWUCK&CSG`xNJ{P`MHzKR3qY&WI8$BFobX@z!a0mJEh@N0qYyNk*7NACqj*SOZ5B<7m55CV)44mpHVO&R<DqHf5&bC_cBVkU@N9iwMr(k37vBSJ!?4+w=s)@es^_oPk2tZ(=2h~S(Wv_Vi+Of^`7;53?o^8rPt+cae(5S&U-F<|VTKsLRq^o~6%mEn?9x1C17zh<=cXG5upfCVTEd31YR4u#Da*t{@S!MOpW-V;dyOM%JhUkC$9Dj4W(uz&t(>Yk>PdooQVgoqJC2`Xanq#~nOV9EqFL;kmvPPrz{BS4-D!U-=>GFY}`1^@uaAW4^+uJqq4R!HsGwGP=dW3tyTlL`}V3dYuGsx50T%+Jz@80*3Bt+7lkCT>&+Ffbs@_%0-o#Qu~LUjOkSoe@HcIhGAJe@ZsmlFf4oh0~FcQc5Vlghol5GOh1eSo*9Ews)(gd>X&Xrz0Bo-uvQmNVEerL+i$@Px|#{J71S;t}MGjZ8HCAii_<r_Pm*RZO}*mp(VRxr)7Dl?7AW1>!_>ugzjypy4f*$>}xWuKjJs4PnS~8pU)9K2=fTteM^UH+n60OX6&_bZOG@1Nq**Eg!5<VVx4gU3|ZqQWT%Mw*L6vvq#c<Nv&Og8ZLG}`KIgdHyPbPOO8J`8Y&GrUkKc6uZEmT$kH+{g*}d>Iom__%eEO}CvW6bJqEr1%x2fo}rsL+9L5-N(TK7%~UWXU@M#jv{REN*Cc~U42%11`AP$3`R7q)gXFJ1|JE7eO2qL5VAIcjO6ka%@1iKEL@9?&>VQ(=yaS8`Qa)awH2oS2sw$+b1n4up{2@Nam2!?=+=uQ{k>`HJNPAV`BS02~}55y<25U^p6$(m2!)ltBp7ijRZ{BbI<ripL-pLK(yiae#=xKmmh60?B))06T=NNPs{MK2(yB;0{Fq$l+LqE~O<7s(ekUX<i<=6}j(rH~Y97CX3W2N`S7y!n~7*U1cI6WX%|EN0lvnr%8Ov`*P7vrb&yiqXcS4{@2g-;MOx&%u}Zc8Ig83AlGDFy4;H-&A}0=MS#&1|0kCxJ9CTe48bs?-y$p!!OC%&Un)`!Na*DjG&F<OsR_wTsI<ldQWLPJx_D&uyqz(Oi0w)vwlw2|AX25n#MOmjMFLdJW8fe8@whZ$00sh#{6aW8DW%Rgv4Udc!xCwV(hu9oFWToVZ^yB1-l@B7@M*^%4wCn3vPEO_7EV!Pl&LW^ZL{liTXVD)#fHg{T-V*Ed^-u5B!IsT!S^q)-@peC>8O}H-%RwL1VrP7DiBbi;a|s=kfF!>3K{T`6T;)WxEJOwLsKXuu<Ykx(;;2?D<R3lFP$i~AC5$9f7Nc7Yi3bVTWgX<G*_qB)b>;2dWjziHcPf_gG{7Tj-r4Mv0Lf&!tS7{Be*L}*TA@b@jDi<DvH?dH*((zd=pfc(zHnho#Jb{^T5f&T!GUxNZD#?kOwltYIDFXKBZIaY;uLT=eMjJ_Be|g=YD!!<}#@@*>U2REP=Gl6#m8q^ZtgAx7HkeYd2uzpg(o3Coz#Fy-<-NG3EwWL!B$tr44Bk0DR@=7`s>&6*-?-9fOr|1=x1m0OBOvRv*D<4T$}oa|D4@_z^)@^p995BQ6Y8bIs31fLOTgpL9ZMF8(hw1eGPwvMgUAdjPkMC;Z?+F2Kq|2aaBJzeZye-*&C`_(q}NOL{-dJBn4j$>>or!nS0`-s{E1T0Q@0NBgxds2R=X!%hkjikj#vyLoN}|I2=>hT?t|LOlx%PI<WYcu~J7tuD3-r;IqSPJ)=_4sDoE>WE@}BtxR=N05~gX{SZ6$nlUgs~)zQ=4qHMP=>z+vz30Q`3gsGNpA~N`@3ud^R->(7w)xvcPI>TV2syRm&u-UK0(A$KyUoM?M{D-B`!uxcD)@N94@QGb-Eh2I=e7r0%fD=h-PRTM=spH*oka>l66D5k)OUJVHD&Wfoy(|mtFSAO_Y#}yw-2mA#kHdF-}$TlKsi-UthFg?Lat@15*;q8*WrTN$s$MLR_RVJVuAW;xvsb0<y6YYqA-J84d%2bIkKzT)aG%V0T2|`U*=_CY6q?FIz46Lzrz~0W7cpT&dj6j4}YP!(=@vs5_%3sQ70!n$&Yk2&Fa~!AB+@{xb81!hMTij*bRF0d_$g`Q8&U9ayYLI2T1K!?cl-JSXKHc49r`->Y5M@Y6R=`FLP=S38Rs7zWfG4J)co4-IQVK5KnFizLFxGZOlWA9wv`mfBJnlTEPiyMz!!#~r#JAflL)kLu1s41XEK?Hqx0lH+MPBufaJf-zna<?eJ!p92`fV93+yGQ4!eEnnVGZvA8nTs&ATP~R5nj}X{#%$JQF!W9;O2`Iit*ab66P!*AjHC4sYZ)oy$LsWK2C^$2#WgCZ*WD-NCk><iH9`DlfUWE|6zA?F<ldcER`Xxic#_D~Q4zFJbDh2drkAH<CL<-y~S)r6PsjizPA0sE#YCzUYHtp=1(yD6Vb7RWYw!|rt!E-R2rEv9653>h`cSW=mRdxWzijA;qxH&h)+sM$x1f;adcrI>JECsme=RC8}4FKLo=nJt_K|}cWQO=h}9N9(kZ1mrxlQ?7;ISBhU2=k~7K2D&EY9J?8SrI^l8?<|SDJ9U;^)%avM|--dNq|a6yXJ+EofM~CIJfR<b1-q<f?)s&Mv%h?y~lT`UB$rAu5+`8Of2ov=*Z2+GfVT2y`8LDj3j(-O=4*6Bf-(a#gTkfvC9w&nT`DBfr8zA@V&;~G%43fZMxd4YjX49=bVTjydf(NRV@d6xGM|z&vMwT!S<jcCfU3@@Fm9=`aYCUP!9OUt_5LKPEFD5nfDrMnD@+6G<l0g^W3*HT$!Z#V(7Wc@4_{$t!DN4y>DGG59ww-=Q`^Hk<6Gi%S*6T`7YwX*~j^mGnYY&+!0q3n6jC{NP7zyh&mFjBDKv~Ln=DzB4EU79bb3*TlkoNU#-P);rp<^wFKm-5r*gZ1dp*k27O)ncqJ*U<OaZY0$TnJKn%N=waLoLI+hUv1@k&UMW&tHoXjVi9uEpvpY}UEXwU<hHMBI}VD+*gXxb4&mB8!-miZRsJ#(NQn+tKPN&*^4D4(tMSXcVP>duQAT3?al(@$NG@vpi!tZA`P-+9ro$W+`<QHK-kDYr$Xry%&_r#`IZnuswn;r~ZMR#^{>p`6{*;Ypud#lgY3H^ouctx?-5ZjoWc_tlRtGW@vt-H`mBz!tdk<3vzx(A2y+RU0T!{CnsGb%4X}@%P`Fan{nvdyF~P>8xajUw#&u+B?TdC5bCL{iJ>dn!N@@O8%hN<1)--0P}-r(|7#UP0q(yY%d<YFL~u1b5n-{$+yhpUB_}FW&~W)zie(*ffhfLt%b1`b_p69`Ymc)!-|4uwgj2R^3Dt~sngrP%LBUu#S%`d7U~yV>XlsUr@oDN5jvQ9AI+;Ua)SgnvqJ0ij&wD8_dOs`HGmwecvH4G5eR0g3AFh2RTMsY>G=e$T9<k1uOZV_sRiOo|1dRA(Pt=^bkA58xZz5ogBNH6v^tELMhp}ia6;6Q7s~NXJTcLz$gC7%48}eQx;%sDie`3TyVvfWyuI^Bw?!3POsK0v$=*3V{sGxypBpqYwYIdOGj>A&?ouIG52&cSlBCf-Y9S!8Ce_b?L6a0)G=$T6eGP<Fo?I;NlA!Df;TSXkP@;^nW7?2ir*EnWlU8onX&jf*y45%6q&@jtt#+n#==H#lW`j(qZNw>1=&mYE4dh_KI{xpCKP|3JWL&B)FdcLgvW4FHV7{tlwjYAYW@;MI2Z+BI*Rm|EzLJl{%HM9PjfY8^HHzElnJ$S}IQ&dXjW83b1O-9Xm@Q5IFcYcCa*K)}oQA)_@hQK|c3s{i<r_KTkM_#92JIoEDuGS2K+l~e1agRCyoae!E}>ZC!FwY1u6!!?E?LW44B9e9N;6YkN+^Dp)G9SCoqglU`mG%{726I<G9p8;?;+=?<oES=2Z|V-H^OL)!%>O?TLR9Wh_P&!m4b0|vK?*S?(^^-d6XCVSWO??sBNevHrJx_#SRecyAIp?_8L9Ky2)X@ls307U+{l`#7Q}dFn3mfak3{6E?lN<0>AkCyWBRTx>ZH0Tkl+)vTAkWuwO9;FbM`h;R4E=9vsaUOkq}7BzEm*KBoT2yqb;oZF7RR@jl#~KAIEcznN7z_t?gISiPLoPvzR=@cnKN2QvaM(nQXiREw%-o?*N{6Vf<lgsZpcm}+Pw8c-y9Y8b!^G<btc;TRI-!QywEHq~1}La8+KJx}(yi&(K((foibtr+aEsN0_BHeKlHl>zR%j`TV;8v0-hx?x+qc@XG@VgR)FiLDF9Gur*TWXec)=XycwsN!V6060dvE)^;tB)tGmn5=5`tg>P~>xXzEo9&Uwq+~0=%Zdm^ksMpA1IG<s%)5DfPa#=_gZ*=mR$|6+qhvs)&gySH!}pfVILFRS516~@0o&_u!&C&Sm28$s&^fq#N2G2_16GVwkUUZeQ)D379PJ>Bjp_gZfgzs{!L`za+Z<-~FCnZYcI^B;yUc~{I$CISBT45gdNQGGq7qbYp$3=RS~PgP+fT8>vpuQ32Xn|W>(=a(<5f9Cyka>U6<<$}Z}e5O;azf*9Z}K5Pb)GnIRF3p>NLh$@Q*)`JwQ?Yc71!kOTh_52U8D2ceoq&O!-R}OWt0bp`KTaKzhTaJ$g&MN(w6c^tFjZ(!T;OdBfay@pFu?vPgStSdZyRvSd=jUMNplSG2ywmB>^^X_OpGE)I4n`f8`U+X=uf{0{3;@+ifiR|wRidQi}OQOI4F;|q2MF`e*JlMx)`Z#w9NT@Wpv!?iDy_p-EN=LMiA7mKq1zHwgb)k*z{-wddJD`2*@q>|0XXGu4Rri#>$m6#>RqdzGjhV-Y7Y6qEjne|$2cQ3TEA@q-33_vraV}ww<&)+fENYP4tuwzT?)^McGb;t3}2ZS!)mHuA{AF@`vVH{XPsp65;weU_+`}3Td`W~)VBd<DbX>ZNP#@V=#bQxQos*Od@%bbPaPtKyN6#qhcP_(wW%$@IMmtn6NFu->7e3H#N&<iKDyXYR#nd!L_{B{?B%`Jj4?$xxu(HBH4g0Vp_zB7aPsuJ2E&~Z|~t}TO%Oo%>RK^|0Q+pNM|EU9oboezgE@XM)TjdX5hL<OL9yj~g(M73MHR-=sM<+Zh`&i*0r?K9CM<Y1lkLP2RAcCwpyn*#r)ZOOFpfu`r#cG;M&v??+u^~L+FCR{>IiZB6wM2!n-0v4uoNZ3MovDIao;ZuT)psj{Rp|YAyo5uBJsrL?FyPGfif)C@|E{&Lh&DC3hcs|)Al&L6viN=qlckggGH0&i7*!p0rjPFN(FlSU1!DW3s14Gk6Bs$_9g&=FU(uupn=LV589@ab|f6DmKQ*Ix$&7xU!g3W{?>T$*3H(?P4Z5r|s?-SQ**gb^Gz-(p#{>5)jOEl(ooTRwG2z4n5qR&QawHiF<qjgKd9xU>=+h+p$nX5tDPJb|L?SUFW7N17?1;G2jn0mNk(APc|A0cvg*uV>#Rh+&uGaD!}f%R>-evQg#SWyY+jt`?o=-sat``rES*$jAd>h6(FsN)<n^T`~|2q!O;*c8HGQi9f?Rwf7<q>e#vkBQ%${b1wAyFFwrxN&c<PBcvZyDW`FiZ32Hyk&<e{11o+V+&bsGiheGiN#GLd-Og#iC3os6{-?ugp#zt6D(y>Z5iYyitxvAAu_BPw`%D>1LE1kOf#G^p(zY1nC)cX-$X%C*M8LA(sfnaoZNpli_yLjV;2G=RFAA3N)Z|LB38Ulb!2e!5azqx)=OS(uxM_CUjR}x1%2Ml<1$vb%0bG*JHQ=DAHcgoNvlWmW74irW-z<E7i3}0sF$@_*`|DWCf=~zGkL_CYkr;I&F<~I0a3PKd-2=_*WrjHCEM6sQHOXe^(ECLKmz~&eMap-&rN`}L+#bhsim!qu_SQ*L^3}14=m<dz8h2$%}c3nYb*7|*D^|d840rijpfT{+dtPF9RcZOr&ebho54xj$G?YAk?j`Gg>Dd+k+)?shzcJ@?jc?ix3?c7<=Vzv_1aI7K0bPrk$XZE?wVLpzUg^VVDOss@H{%wDuV7EC}fx-y>2bi0Y70wcC*qd!Dy}<5nKsfY&f+O)ecW?fpxZ8k^|0jrw0iI#$Xl7ADHqa>|4fmi5HjVh|7yxFpuKipwm2zP*Tq+_j8T`?ZWg3;4_9Ne{N6$&(ILRZBE<%UuNml2ys<uQ|+^Rrv4$l1vxC(Yu}bp;NXx7ht{?ySrvuqPjyIKOo}D0w$|j*5!A=7tkuK?s~1+;8E_lhc_ZdJkWlyauy+(`LCrXPx`UF}l|e3{+-sjU>MWdpVg1mn>g$FcFGAA(M0W(P&cs;rjWsy|g?)hxgD_G5XuIM8mXhxI&D+CofdvnvjM(DMba5ph83mTVC)0#5ZUORc`?)4Pr@aF(PNv`AsoN<2FwvbD3C3EF<N`^5T5x=`Toq9V{)dJx>T0>_pw*nv`Z4u0RZCn0z{6fW#N514j2h)kl1i6o)k$zAG}zc8vh+uqLEo}CaQ)3XDB|&!wTm&C7TF-ofFo`1Y~<jx`A5a(<wDQr7bS;mO8xN=(Z#O(5l`VUoklJEFyR_k=9hbC|DWPC{jd7ANlP%{N|o}*>$as%!O>ZJ7>fg|SB9tg77&dogKt3}EL?OixDf13>KRb2L-DqF4mWKU6-ni2KSe6*0gFB5rHKDi!Pm_Jv~3*dlQ;w2%VP23UdUNezGX52o02|KIT4<nJ3*9mXmP&<m-4j=Mzx<%0eC-{^JwW$0)PuxyKvNLC?1`f&#;#}`+K_PC)TLO!%ptc*V&<&aRA?*cS96sj869a;THD6^jyQzvu-r^o1~kStJr!I1;+^^(gd6rcCYxpl8%4M<g!IH9yql(L^lbfsK{Z`i$9G}|DR58_M~}8Fuhr!A4`m)8u=gX>qfqy99dCyY%)HvTZc)z>==Z=Y}F{NYf=cPhuPlek`5Q~PDaq8BYLptY(^6*0eJiNHnOo39WXbsJl2!*BU-S8Z`S~Yoo2sxH}!YepRK+us~um~<ft{`BHkwS^~TIa0QKkEyAE1YEoym>jFb|Q%NB8ecAm7zOd;%~%ZjJ;@gzQ021`X<OIno80YR8gj*F7~GK8$2#=RXlQPdFWlDM!bNS*J|IY*yb9I}XmfMTnH-1u1#;IbgHd?e?tIq%!%HAgp8Z_aIh2o7}|Txi;PaOVwxEK<%*yfS@4G&lqJ6ryD3>6CV;DA|5xDoSErRchlf4C|=BfD7!XzTp1D6w3rW=AGx)T!^B;mVfq|cf5!x1;c`SKAIh4Sv=-4zqh7DdAtr~r@D@LV2#1=n0q?j-NQLVdz6C6C>uK&3AJ!YO%FK3E3A1`U0{|WhDo_4%q;IrgH(*clj;!>To2)48k4EE(3S&=&eOsYwoXTy0)<}MOUo7h>u%E0qAnzaNMJnTJd!Azgul-v9Sgiq%xIHao>hHZke_W<klT%f6;S?814IB35{^ofhPO!=j19!>9xB}uo?H@r71Nb>6aEARrpo)@ZbdDsp08d8(&oAbf&FYFuzrW4^>zQ#n^GKzKGd_hpG-MxsmKNhti2^~Cf8%?RM3g|0uiCWR|g;TEx|T|pZPBlw|%gxt61Fp%>Cj|Oj=hAYp~C0($K{Ie??GF!z4W3!aeUTk+{&I5RkTwyoTeEjFq)cT`*nQ7B3=`<INg2<9LZtz4W0ya{NqEFuW>ayjB{~7_-6<Dx<vJjT1TG=EDb7%c~r;SiPhi)WK!Qz$Ct}J4sSCZBdxX4X4B<*tI~=kcfvzDN-4=O9mR?0jNQ$b~iW%8rf){LFqzZrWsVa=D6-5zWFKFq4W9s8Q?1n1&PE45Ljizek*Pe=Wr=Ijmejs30#!6l^N@8_4f*S|LyNyI;)MbK;d?ie*?6l?{*t3NXU@GR2pP?SAmH)^>^UMrT6>=-we@*Qqu?RZIPQEUtogZ+JJ9;W5DBI70xi&r80A^AV=!Jc&k1JV^JH>U2ypaSJ4S}3jwDaR<-JcT{(m-kC9pj{hLo7LIwGZ841BC!J-Li4oZEMCODGqasivB=oBG;H3?HzLabz9#*=b91E38Q@%9!V!Ws)S*njIf)M-woLip)soQ<=h$d+nLJwvYlCt^Skc1965t$WwsaE9vK!@St*rpq9$mTER4-Yz=P!z6@?)dqg|a#laWt!y2$4xjdo;KU|Jo+`1vqTcSu!so^?!!m$oz(-=5b4Q$(R@L%5bGo-N-8wt?k<#bars{*m)o&#Ut17bDaC}vSZOurh*m(g=n0`#a3c5>y<qK5=hvWSjS&0jTB84D&fOwRKcydfNajl!TG4sf2s8902@6~+YfDBNbo0At{Yb@1+6Y(K*Vd(AYxLyrtWn;^5)N4Xx{E77&l6`Vnqy0%+^0kDj9R0tiN$o?X>-gOvqyu(hbeED{ab~`qBgz3-a=l8eTAh)K)YtL%UWvz&L`3ThzJ~H387*F0GmZ9INe;HsG=C-G{jApG+#gh?jDmC7y8lQ(a8x^R`v5v=O_93-B#$RFisNr?ns^Kka?Cby62Q0=#hBRT?Qc{}%K%FggycLutR9U7z|YlCmJhb*?_j*E*Q~@HrrS@Gvf~t}9?B)xBCX!1;fHzu%^OYn%1F_qhsZt;3>#X?D~jf)k-9B}P>8e7sYMsF;^^zU@0Z!12;5dPQZe}Uu0d^+Mg7l~1drCH+{rXBpezG_8r=pJwQQL(dz4llYF7u;hJt3Bv?@%)s9;MI+pkCVHxAc(Sref<@6?3o+ru2bVpo=UG8^R5*lbF{{U5tM?R#WDWo9gq9fR4LX$ztT<BGwbXdc^V-?`yWdgG#ZK^mux!nc24JqZrLv%v0zepe>XoO)DxB5>BUsI+Bz6*CsaMiH++t-$iVo|4W#zT>&->RnPZfGVC`?k1s7awD}+7<P2Lm8X@3Nrv{<x+w9k+KpnG#{0VP7o7OXz5F~n7`HuEbheT*7(;bD-I0X#oUSJt83V=m-V_d>;?6&d^8q2k`<H?QVF~@4dUqN(({Rj)e1rvud?<*h{3C)7mOpa~I;Xp$Qa}XKpe=MI5ND*9D{rhqk~r-6q1w1XIu(+E->S$EsI71cpM|KBTxi)k=Bv0wD6<|Fvo+lFE)K%L&ttqIsjbz*mP@rMI_*Cs=LD1w6DxxWw6O(jYn$Gb)OEwq6#&>b&Q0Py0Z@6QP9#s)O+4{sU@6p2J=Iz+re|TR&#bItwuHY(?A*sY?<}mfc>4Fer{7LHVe)5EabF-e0UEGdF>t{(IfGmBZ&8X1vcQ~bA{%I7q#y07+~;(9t(|$YDm35g9fKUC$J}{Awfz!WT^P<~RCOr?ZY(S3MPX-BWAob%WJvF3p6%Nxj1|5a74ljW6;}cW!Lq+CtQKX?I<5uGWnjWm_C96yM;Pe)M?=dy5vmmPlVJGYjf-D0k9n0`K2O2sJ_*_JAQ3tZ8s#2GP=SyLB2}ewN8s`j=gE2UOK|c5*34a)en*~B%ANw{wIX4!QP7HARt-EBY8lqsiZf&@V+772LVKL%+i#C_09p|C_e8Ho011F64L97%*hU6&Br8wS$ho>4m2Ds`n&t<AKV!NLsUY7<bl`d}zoK#QqNWoXA^vo8ff%)HKa^Zed*9f;NIt)oU`hSv=<GgjuU>%}jEC#xo(#J~lqK48Cfxl-w*c23#(#wzArZL<7zJpuV8PeKLzJNjHN^TbN?us11%~w4vw%8>1yrq1MNK#iw8V#PcVbutS{#varQHnGdp$AekR1c1B@ZWLk##4ftay&pYNidNcZ6O(_B_k`9Z*rzBXTUyhe$>Y5SgfIWO;vA<Mp;_(d{i%+*#>?k+y@UIX8jYp^KU3;0S^}gVvVwbCcfGXOWu2Af1?+bu_L(M61P<@8ZUMIZ3Nripe_t2Zo6!du2*~2ULgcy_YdV>IK84we1OR6_K|Gce`!T7Q<~4&F$$07c)z5i1Qnz-`3b2!6sG$NF<~&P7)LT<fo4d7@S6+2|(9qjB@UD^{oe;28Tc82=qr#;;{3G-iDJiOlZ};>4|qC58Z%}A^%N}qT*yoBBkpX?lMyT`Ie)S4SBHGj*{$NN9m!<fi6KkZI~ubv*?V(nkLCE$)vDSmH!@)**_`xrz&Y1Qb$*OI?}fLHQ1?JLw~k<vJ2S<I$v%fFCqC_3IOIFJ~=)qi^Pf2Im>x^_o6H3Wr-EKtn|vg31D&j9<t>{PoRU#kp~8tRKvca)2cD>YC#+13T)}XSRVJ*Y1#T~7co=<m2U`M6XDfu(X#;vWP|^f?`yV=zDS|5&LQAl)WvQ&C{W4THEM^%YuSgY1B5xZHTXP(4hQ7GRiR>}gA3b1-1tmKrDJ-1K6kGTri1eu=i!7IVCBy!YR5}e46sU&fF%z~4{(-MEuqw=?Oh-H8t;lYXi}l&mHj^(02{#<Wolh7@(eof=R(KK)L>5+t8A(mt`>XBUC++<y;7>sh!A^S3^pO9SFWY?yvuv-W-Vt&HBaGCc@IwWHWeMEcEekAQEF`QBG7v%H*Dg8YGF^3-ttacP4I(V)^S(#%Ezv=eMHd%x_<_f(g)#L@RWj#5|8<!z|S&-CnJShV-otvRyhn=orn2KoIa?vpvHu_rAK<_%<k}(V)$@BAgg<A0@&}uYiB|}&tn1M+KXG}Dv+B9#8k+yA}@N{X_Cw+tF4clFlW`aPaW^Ip~O+4M_Lw1hi5QNav!pqq?XSwuL~00u2k}jxV;SGU=fonWFn&RYUP(KGCRn8X((-0mA3xHoC>jUFEm~u_pDR$F^NzlG(LH<65*B>KP-u<+_?2=r6JIEt(X&Z+^5L$jpWJSa04&fiP~keoWH)USqdpzEuHR`Ofm^2<_fKZOgmV<Ww=);bKqc`RB21<C)aRaFi_ADH?#pJ>+m0Ad7H?y2)EnXnB8awVYOnQNrDq(wJ~=HzC(uw<rFK4a;huiAiZ-{KFu?EPw-*>lCW@<;HwO`DarFSY1XWOxOd^Il<CVNXgX+gp+s{Eb}`8_Ob*il28uSQNZxtA)cHMluOBfj*_$N=te}ahfTx4!ptWk=iEy)7O!_b1q8Fl|vd%)-@*1Vi;ASu<Ovs)F!wwz`dn%m?qe0gl{;>6<-(<qG+%bg#S$_QKcHs%8XMFh+2dV-_>h&ISeeQSy2)UFz<vureFg32@kha?mi<mZg!8bsgvwiY6K;IBEez19se-rE7WgjthNZ5V(89!~<T5*KEM=k&|QcMR*0d5a?-S1-Tg=Ux8E@8*nD->~w8oA`1S`|hpl~oiTi~xHnL5I~Xb$&Q5l11kfvnp;BHUH_Ow9My<N<+K-OY$c&*9CBbL39hP{R(9F5^{gsU($>s|NH&>Nn6Xc=>G!s(m&x(7TYXk)jv@P0A0x%H;7IYREoGs6u!PHYx1uXR%RL)*bi!HyT*C753DUbTTR1bc|@6<jO+|>sf_Sg2oS<v_2fyD?Z(5Ev2vX!lwYJO_ma!Sq~wT~m6{q$`lDw7nCvAuIxJ5vtR4$gSXGq@tfwu4;lveCnTPvAz8=kg=$#@+W(3JG>bX{ykU(H7(a!R**4}d)s4KyY7?S-NE*}V>PelehT2yzo+EvatCSiJDasD?@`8_;^<^>+WH}~^V@Lo*mkJ{YVXjA$`5hj1~s!9R~svaM+yfgISH*A}Yj&irdhi9~^&b7Wr8;pTgAe8zQR%tLZ!XsTrVg2NvF`3UUTdl%CpcgE~&<D8_O2W0fzm3DB;D`{J_BXPHbo}qpi&?F6#<CIBcqF^}=IS<>(w7_>MAi?Iaq!=j>uz*$%AL_fX7r&m=mi|kM6onjkd$XBwcO}q{Q~rOWBXxEy<J%gW_-}-$^cZQbzr{wLeSq$KSGjA;$ixbq?=KZ&Q@oLJy1kd`5yM{=&8t{K+2xgHpsCQi7|vrO;VfpXQqIhy7&3S$e(WlD|Oo?X9dyeNe^m671EiDkD8i@9sp&fbk{TL(<97+5+$K(b`dmFO$_CaN-;$ckSjHyNA0po<&&k*Kv_FSocK_y#tmcPi)~A`0S`?3Cgg^dB`l^42~%V>G0)MplK%qC_OFwuN(1-`PrJOGz!;8AaE#X%J@n3F$GY&_5@aN8zV22Z7a-^~`eAfB*S4|gT$jMpB~!teB^JeL9<U5;L^aAsZr`$&!W2juKo)|<$+Xu`Y+&MW835Q9Q){s@gcebGw8F9O$<dTIBgESP_54~S5T+^BH(aT3_~JZ1iPm8SNy)&@m9JY1+$Y9)*VNBs<d>sM)(|X8*TzFpkjsKbl2G!6KWI#t92%EAuJdTW5o~$e*a`B7R_<{3hLb#03GjgKqP%jwb!5wyf*UdvrJWst<^j?K>$Ov6Bxvm=B>}9-Y3+q6xm^%ZWO}E?+{@1I>ESAG#W_khk#p+KT5NWL)UI2{2WUnmzRjAcWTR6BZpU#$;+g@*V*C1S;t7nw();O}0ylR(ue_6H%}i;a3vR6&<}6*btSRga*~8To1x0?An?<k!;FNQY18p3Z%)6|`z=UUQRG~V}7mX6C%Aq6$1UAwW<mSun`3fntixuuu9<2%i;G6@95xdhdEAiF?+Gc(T4Jy5jao~b-`cngDc>Sh6|382kLs^_7IF_OSv#c>i*Wyjj)dwdP#D!=+h4S@pM6ROQ6CI7on7p!_HNP|kt0ozBD|{V(uE6sEqw8+8IhFX{_eIpsFfLiuFfF;h8FRB6L!*O(5ZvatEYBHr4Ij_V<Q#dGpe^r8nH^RxJw0@%#VPB6@`dGDw}lNdQi@%_S=*Tf+0OCp<kL0YypZTYib*Eta>}B|e!)dJQH&zDHvI?)32yFQ0f1R@iU@@E8`rT6J_PDOj^&sTV3i80|4z1V7-&_;*qN3Vc0GCW1!>uJ#~G7suI}sLmC>XrJc0VL2Uua)5zxhgG&7f|ka|)J1-YtiXu^;{JDyeHskmAGe==n~N%}W*%i7PJ7=p78KlN*f{Cx>K6XH*$uHjY}tN`G*kk7g$*il<}l@?B{(p+e<;g`s^!1i$s?3@My#0Kl{1jS$n20fCRe?UuEB23%NMQ8&l-t4VCJyEARO$;J*v+#a=`@Rm#Veh7FPvD!}>pfB}MlVz3S#AzrV4u?*=BdoT6Ros+Qk9zC;bkgPISFQmVT_&A=Od)|zTI}zE(gI}E!M%CEJ-BHTg87OoM7F@jeC6phqBuEj8?jv=9;g>*f;#N4r)KuN@LZPxN_q_$K1vWKXtKZ2rXozXwsx(#ibUDesQ^B?T&d@2ZkcuYFnFSNlMCaPPRe~k7$Cz(>0g^{^#eJfsWk>K(<Gy7$2W^At0vcZ%?gDyv~HkFK~43Yy~FdbJG?Oe4o^>ZURfuTlS!<eWcr+No&vf_}5iM{n%;C>2kc+PN6ZKv=|}$J9~B%&zpH$RCvS^>H@}XH;$yUNW~E?=TvM|_csnEEC2f5LtHJcIv~KUbwT~b)}<H?SmNVyb==>7;Cej*r`^9R`{N}V=5<aGwp4h1;?UHE5oIbn?!_Y=an0XCnAGAaVR;6B$-V@BF@WApoes9xV=$xyUK+Q+{|ldn-BGB{0qsSx^TN^5O_7T4kmWg|+(00wmY|U+Lm80wzsHinHnR+y1LI2o6=2^_;iBq&N<~zC8X6#f91JZpFc7c-bjPNE&(QF4e+t!A5;Ex(14y>eU&Z_<j9N>%46BnEGhrSxmQ%Fec1aa%S}jd?JH;1`!ie>10sdmpn7eDD4OOCP($b2W%s+PI{SS;a!F;1aIystDAoba<eE*Sp#I1UeL`QjwscBcsOk9fY^rQVDTtdHz^gar=0Pe+byIVRl9uYv^f=m$+`{JGvNl_x`?6BB$lfoanAHwJWaCS&f2ID6&<WEyUour-U>jQ6MtA#pu+kn$!1y@l<1GeUCFZZkjf@-I_hL&_!ENSKU_}K#Su)SRywuEN@CxUfWmzRv;?*8zsAqmPo6^qxcd0s|DI+c!DVoFN^N-6L3;nMks{Ejx_sK$UWF=azbHTQCsSe_>i!7X<uvnbXMC>>|YjKu#obdK{-2b+T$5+-w8Tz_4XB8SO3h6(K(@FrNp@p)uDf3Ib~%~NbK(-o=O3eGgt|0`==kHrRO4kpO#4Jy1(3Q&UYefGXpe6mAyzo6aXPu(leABt`y?;XRsZOfS?36$J?ekLyklg;HqhSSL<v{JkT!T)sN;_dS>+`u<K-&x|Jbc;SyeYKL9E4Kzn@=5PXJTgr=?eZgQuQv1>5j9Ts>IMAe#;B-jUR#Q3X$V2sY&`j)YZci^Rz1P>=-nv)&Io<low_p@0MfWBBf<~xfy4z{#D!26h|EK%mYj{k^#p?8wz_B7V5CpXK{!e@oKd)u^DG#Hbj}kIFTkE0@?L}>UGyiw_84??UiB2?++d|4RK89T-Uu{)EAn1c9;+UUN+_$Syq4)bxs6nXjQzrA2KZm1*^k@t@5N6!9O0S6(3-V|P_f{~pyfJ28nfJ&r&+FO!?N(i#I{yj{&B>47F@^%wGuGSCKk`3>eD)^d7Vx1$zR+}k01C5%{(OXxtBp1qlAR88yV7Agz?LrksF2^Dy%`JqYS%~Z3ICwQUy&!?D}8&faq%sAq_N51%1Jrz{r9XZmm;Hw)C@yJV#+~C_XcIpx~w(=fN=S0|hDu`W?|s$tkcJkfTBU^bOllL&K!fC?W>?-plS!6H-}*fK?aUE)J-VKAn&EauPc8wn$_ph?v7he7tmG4#(Skye1B{lw?n<q1My9v@2@pr_rGb7pY8s7{@1$Z}`5m-Oar00>u`h#&q=eJ`O~be1{kYqzRH(v8?yG6rVZ^#zCtx@5_unWAj$lzv!DT3#jNI<j-?DTuc`Cm8ozZl9xJrsZhM`s*GUKf}&A8LR5^$z(zYVVsp*se4+z@JHp_%%3G_-GOu$vgWcQ<|M`f%3GBU*9{lSCYScnov5LLHIOHu>MgEZ+Uw;uRTjFZ|h+)>+9=La+_-P&-7xR@F+f%Zgf4TT9R0{HSZgBC>d4)4ONTfkON8v|0^4T~B9V>XB2quId`qBL;su`LCw6o>IxYzUqk_SxtgJ2A^2b$X6^QRV(-+8(o2zrfN4i>yu*-j&ZLs;X_7b~qA8*C;S#}6)AFPq(32}TgLDxJ1WZ+BnrowL!=Nm7#xRdp11=IO*6AO5IXLXyDXh_98n*%WU|GME_|Lm$jGO_AR0W_^JJ!eyMEx*m2>Y0V9@d}jbbz9lJ?CV_2SXkJu{mD;TgD0>wNy1V&r1haG(kXi^Ffdoa2xkm$^fsBeK^uzd;!5VL9g8VEGmth6guQdr_<)b&>XxkM*?})Zju~~OqZpfy2Jgk!`syDTvu~Sw}GAZSWUBY@HN)BHR4gtfId>e_!sz9JDm~12bPq>dqRN=Bi53RYA<^xNNOka_ZneHaT?ney|s##JGUQLj@jUgq8gU=@hE)TQQl#^6)=q1ZxyD&M2aLYH!>Qx4j0G$B_hU|Kt!fuVe)|ye@c9KLodmTh^^2NfUf)K@HoWQ}_c<c|jd@Lb&<k<%Ph+xoHR55`9y*dq>63|muonSu_l@(o4-Sk9RhZSZW??3oKCcwdF-M?*6g-n%24Ca^U7S8{dXw(_N#Vl%qYjP0_Sg=rG)_q<+TICaWPDp7rwBXhs$eIKy%MvFx3JfC26s$_Bzi7ep`Kx6wr>6?C7TF<ywttM_xjfv^{w%OET$F%<!C4zpu4zGrh+W|Xf$a^+f+tSj7Y@3=E!u?E#hAn;5X`noSrK3>947!GC46^#2#2B-2D2_Xb4&vDUy5WmnGzV$q4C-U=7zs*qzFGA<EW?JoD;+ESK1F3E+#^lJ$_y_scwW{GdIoyXD;hVfaOeElgg$4vOKrzRon%`^E^8Pd*@#q=NV-jls2eMKx#I^M&-~^#{_UdP~@#Xl#d;UkkwDO1U{+2ByCAncLbbgyy>ups8Q0}AOm6gs{L4{0E#xPQB4n`!B~&(8D7wv*IkzZPt`#-jQS?toB|q9NC>Lm^8q3onaem?mJ1VCEygDyIu%`$_H9ddnZ2}z(p;sGbIcsGF7a31x!RoU3d0gY?P*4~L?vc++)O4gjktF7mXUkq)9I9PLqoKGeq$`PdFflPL=<WRsHTohA;qLO!>6fnpG<AhLPE|vkZJV=7bq79CRdwNr%HvIW}*kHQu<cVWs#!<oUKfO!?&qQW<Z;^VWldgtyrZvvXG0a92{7Hd#EUDazk*W3&G`np(>RW+K3euID2WCU#3dw<yTIt|1GDNN%&c$(=t`gKBxLK(|bP{_b~lgPBcjD(FyzVRodzU`%K||R!SZl9*H<2`sPihqKd^vA<kGBpv3P`!5zu3fLxq7p{y%UmOwA>SD~*2^5$gC+A)Ed+_hzdPMA_-6F=!3P5s_yV0aJZjJRbtw+TuIg8MfKF{|4J>9pZy7wF@tC@zT@V$r1p5xT*A|GV!IpabDEt5H?pm|vk;D29H|2E6IilnPvwBmzdU_bmRZK5X@zD-ouvJNZYUgo-|-%A<V47tPG?GmE=t??f)*Noz12xCmua_d;k!ls}n|@8;5=7{#sYir_{XL0EmRp~dkr$J(4w%7PkT6E>oU;s8<VRe-R3w5E~RFX&MX`9zXfq<x~D%9R0Et1@%ReAiT~ttw`9L?5Hh(9qIVwJG@?4MB8?HzUCDAdW#9r1aEkn&Uy0^(Dt2w1g`?GKDv%#Sy-g!BmDiKZUQi$kbE9m<J8d<D70L!lIlN$$sBt!b9d~>h1ACLA0^YnRb(d3~pKQ7{OH=VW}J)W&j*ZOdRz8R;qdR(t~LX)K14w;Y>jIH39iK?roQY?4h`J>$Qiu=xyxUhwW2aw9Me2*Ni8fE*DF*%nYg2#isBmWSi}GM;<((kcV19+?-L3tiyohjliklsx4Z}TQX@X`hQStD<V>tb0M6udXR%q8sctNdA5m<X6lDt+}O4(COdpIz&J%S0Unkzxqz##NNQDDe_HiG;<Z9Y<@u=%TIeTNew0-@-p)WpKklb#7<m^)*mVa|4cmCmlmxmVim`Y+@&(qj9zGWhMqM87A`4kl*8bKu8XmeS1$wfFqDYFSR%8--zR^&^&?vgM+YJDHJ!%MOl)mjwY~p=V$*QCA%8o6e-Ux%*Ky_9fg)&jc{kIIUB0Sc?3*o^tgmEI#@Gs;OcR1#o0NwnZn=&zyxcz$#^mmPmB|TozTc$`U5aNo$5QT&RXt8fVmuW$6Fd&-$OG#4`htzD;6EK{GPas<p)~+g!y~_L(qs30I#Bwjy@IlF=Ip_eM_Ul#q8c@DFJT<ye>_@ThoZCABh+xu@u)RQX*8gazD_j+E<ypoEl51T1GdtXZI77<ax2Fst4H=^Fb-7-=zhbf`vPg!LEFl{C#OZ|JqN05nrHAh8UzRr#>oSuRKZ1!w?j#BZZ?bSlAJys`Ao`s>%*2y}oK_txL|N#DkP<9}-?gwkT$gMr^59`-nbg~f6%`-By$N2rBBPsomdCRKFcu4dK-EKfT741*gvNM3RTA{d+QA(_OojS^n7@B0OSYoP1{4CAuQv38$J2fIgs5^cgoN_PGL!p26C|=p_K$DU46)e<TsBf1U*ITtwlm1~%0auoL>hm4HYZ`K3({GbjO-7m-nXdzp5>3P)k_`R>L=4aBFZ1#W3&saL72`=2{h}W#ST{}1X|{S*+r#DvN@&du()lXvXoWy+_Jx=iQ?HsMabL~nC&w-&_am~#JY`9xDx5t6qrM^Xg{;9sh-5N{Dv)cg*G$9rfc-mW?FwvbSQN}mY5CxL2amEIi8T*RIB!nqGV)Bq}p78N@Ya3Ie`sJC58nbx;;11V+!J${-m90HCD3n7VK<CLOL)iFU5fv9m@j)1XF%Et{H;P+DpEJpLs(a!}&^>uwoRUg%gVk6eoJMkIQBQ6ll5!3FN;u{yRg>?X@IpZnNW;l7^NaE<SL;Rr*DUmhO`+WhxP`xm!<@7P0kI7K83Qk8Bu}>X)lbDZN&G?QDW$vraFU3!hoYOO7y+wB7u;k4s}8liCEYA~c~EGmofZSpS~fAy)igYcWs7zVc4t-XTQKh(S1+8Gth482cxWU1!KmC<k=tlY&ldS9H}@8ztQhcR|CkQ<3`5Nn*Vv4}4r-JTvt`9~T>Ha+7c%R;Tq5{bu7A2)sJT7#b3)DCAWBVPQF9yNtqmGpjADURu`~?cbI*LHME0W2BHPLEUAw@yG5coMHz-fRJ+;Et;KB3-eTu(DU*ZH|jMebIDh^9IYm17u(1N*6#z3j({b3%99bM&!&@3{(d^c(c-qaBMnCu?dla3wXGtIK`iwO#NmfkK^tnj9&NroGE~m)jm8qm!wW20;`hH=gD4;)Gkvnb`pO1FXqCa1XV@svQ;Bc!@bYy)H#`Y8PawP~wGuAt7kzKt-2HOwUb!_Eh$q2b5#@~R_f{S;?b$%OaV+BOHSd}~+Tcx48#smO;xtRfm)l9P85*;o=T6&0dd{Sy3eTYDvv0lgg8+&x%p}e%O6IGgU%@wRJ<4`Qgtf8D;WFC+s=Ge5X;yo3ym{FO%gIt~JWy&Eztm$pbsSb39Tit*rLz-=>>whl=_il=v&6MqGr767^kel|xW@H@7uNC6Ir5jw-%kRcx3jH?b{?fThTLN+)eie3`$UCBk#4C96(H5OlI+ylc9CdI60u6rBJ-3^Q;>>1J@9&W8kC4@T^t?FkZ5+2P{>(#!b4ZY)2f(BZ$8%)kT86ePzZh!42s>B-ON9kJ2rO;3GVr1IB%+mOde53D${Ci%|ypR4G*HEy7YPx68Moqk;&YEHtO>WBP|FN;_6d<1O3GaiS884Ay^wzG(G?kAWXBe*6QURnA+J9EfvOETPV|l-lb_7(1B!TRc$Qh3p$UV0KeBR)Sb<fx9cVr<iG<xQXxj3rHMEl?3>WP=QVmn8zNM(j@u^uzbZJgh<h+=7&*(x9g!_|vrAwnC+46%iR9fHu!gSmdIxrj`>!nCV17)@Cu%q1wN2Dz(7_!n0`4iO7G85o`c?>AN9EkOTEt8Ly%K+Ug#WzsRNGw4`M4gmoCX5lxgs%5xWxlG@kYmHplL-7VX!qxcR&F<AmbNpEmuD2!XDdIXcbgr#}04737Fk}DR2!WnHC5Lz&MC=tF+7ZBDfm-CA?$|=7jDvz-w6Gm3T76FQ0N_LsPS^Zg<k&n{R>w80bHtAzxiZdCWJi0g(z>a-N`ZZ0JnJ_--jnYC1RlHG`FbItUcoR&3r-9O@j9iZqV9DM3XY?t#HYq+y1}bgo=fz7l|;-g35;*+^xEQUtLYtgXD&wuC8Ql3&uLfqQN&9@C#HhVa}ig7ep{KxMts#`351G6FXOTR8+MBY4dk-vZNMh*7MXS|~_r8f&oW9a{paGu#+06LGA(03WUAx;8jwnqMUWh!jV&q4IH$8QgfFS%(pz><ql=2#~p|Z2L*uc!}!`Y_H_BYr*HY!8tY<$P@v3r96CM#BkPz<tuN);wst|`|C-|A#FZCSrq*^lOLD(?Sp>j7YzZ7aE^nXjF(x37@yNurjHAei@(Sey@NGqTv4jhnE*b*S&ftWvtZK**vLDw7`92n)#C3XUul5}FbrHBR*D)%Rm=bcKOQ7~_kov$C9U>Fk;wIMJ8FfRwjOJZK`?-yn&P>&Mlu@SI9`rlk-~>)-*6}`$m0l_+E58Ve=w{mAnOCxKruHxSkXaQDSmvv{6N;tcC=!E+n!Dco{m;Gg7ZvxiV><=)t+R8FHk+AmTCl}!R6!Ex~+8s7=|1HTHzO0&YiB(ad7DzKNmnX0Uq*d!!1X;3x=m#Jt=J(5dhsFHioF$=gPDMvQV|L(<mtw*|;{WE1-sC`V$PTg&+!Q;bk@)@x$dI+Z@2#UNV9xg$#?p6(;R|gaj0BX(z;!A=U79yeicd5d%L+o0|7of!UMIenD)+Sz(h%MRCXSH=OLJzDJ?lb^=nNTQ|Vw#FHX<7mHPqYV3%nwzQVPbwe_v#+WVMC83BwRuWl7;W81cutja(M{om1fSHHXCoz9c41v9O_tC_4!giexB)efb5;LYKS6_x~8Y&+y=&V4!E7$=418O$CI2et)TKsDj?pv^dX&P4EmSy`#S;;{W>5NA)nzJw0b8L=*cXI^zp_w193mi{DIZ;u-0R?r@SA70TV`%#uf=S!2kE2qg3ElqKT?oao&#28Hu7N|$LY7^NHWPpXQ`y1TKlK7<hU|SnO$6D<P=P{qlKqvq$Ih)74Ijf%<9tiUyOt&}q)5sMBJhx4zgL=o4J4!ZgFBtIj=neo*}61l28#=`WTiGvr2`YjGM08Fm0`#tZgv98pR+2{(mfn4NEI(A9f%dBxkcTB1;4CH2K=^S$ZVYoShkHc8P{2Gq2eqyq%AW+?tYgf{-#l{(@aWQkO%5Ano|eEeIewvRLj^vxF=}+nf7~j--O~0A2Y@@xa|Z#x0nlmYKFP=s^3f>F@xF7__D=D80TX}Umy@LgzKV+l%1?QkwD-eQjt;RH?K52&GBLtJafMk8kt}?YVxP2b`!cP$$vKHOgX>;L^<7#7toVQ&eNrx9CM#E&26s>c9i6G;@#(?Ra}kbaT6zqUxd>u2v#51>Ix@M<(kCzK&Zt~U>_?$C}$3^$F0JVDKig(WZ)<3H3#Z`)oaxVh2!y?3yNn^7lq~%kv;V1A@Vi~s;)qjEXF!3n2*PrWsCAY_q=?lg>;bGaC)aJ4~M8!#bk2jad5;7C-caRK}MX_+sDS7wr#4!qsyw0_(PY~B&dY~)-F6cE+CyWz-)NfoYB`nMjhb{^WwlJIVcwa^J6iZRTqF_*-$V@bXD1ISZ1wED-Fz@Oic<rl_gw{(0!YWky2Sf9YU2!92HOk<_I5JNw|$f{BhuE{!IVUw0qltNbPp5ivekoXM>{}y|Aq44t}=Aa9T<(h1%EHM(T7gt)rF61`A$)h4O7JM7ResEV!eQ&pArj535_cQfB7_5Tcj?2N6b?EwCd*i01Rw0|jvlSPIG)EKvSDA2ZIiGsN7+#syB$e&`LE<KIN-gh;3qlJ)KhPJaCIR=T|hZY@`YCarv>ab+AU5~Za@PJS=nNURtdilU1@ou56C<dDVruR44qU*CeJjv_9sdQBw-#;Wc7m8()mlOS8@wPOqV++y5?M_9a9MT3P@m;5pKgokk-0s<2iUafU{IwKdW$r`$oV?kM~yF@!hgXg}M!G^+#9MvlZb$CQXZaYdmt)nWo*MH|g1-frbXitv3o^iUr6khRfaO$}A<l}lulNPT98c;)Oc$p*y!w{YX@aLKO6abGs4wX`MFYnhfSYBAuf|`~8dXuH3&)UvaP(iJ0_pXZBHY!7lqdF#!e4y6E&>^^akweBseLb<;hW`3AW3uMS(+zX0fs<d)d`WR;aeZ!^4cT!#ws%)j+J-0B8rSyAURp}uk-RCcjlYEb^La#L`)k?rtoCGl?CQf{coIFR-DfS{4eBAAIdhDcx~Ff?W}TYINuSK7WuM%CAH+|!U%$S3D-+|w8k?)%Ux#D5g8<Wf0LTY+>~xmKq@u2N*!8oUa1M3#aQ>4@>@RC0Fond#XM7DX1L|S;o1^G)G3tDq?ULD!Rq&DiK-a@da;|$dgu5R#jCV~T?Bw$KWVQ|BM-8Ur9F!tB<fecX>u*YWMOC?PD(`ExyQD`Dg(h%ullUBy3hAai59+<1;pauI&t2hGGzG;c9DRxk;(lu-42sISY>jcq4A?8(OcoxLhbPW0mrQ^%(CSM43jHZ#7r=vYPNWwk8Y)b6Jkjx1qS3xqQHmXV4Wi~=pop4(g<-~|4Ca!SBE)d05fie?S_}g!xB5UNrHYx=RPsX2*7vB#Wn|#SjwTVna&xIdZYV#IU%?oG6k-vrL$!opka>9S-4?H5zTZgXUX`Fn+2B=_8V-RxB*>nGM4pw6PS?8|l9reHw+6?uDr|=4pyg4<MmPt>Gb<gL78UW>PaJ{u|4EmpmYyqx@XM&c&ZOEok@zNQKT`xep4_@{^UqHy)DG`~-rXwI0Cmupumr?Cx|k#(%ik^@O!6)i@=}b{n5qY4!j{q#q7aMU)XSUZSaN~{cRwkN>Pft{V~rBae^aJ>t{}!R8kr$26B$FCTY&lRDZhyiqYYf1kLvfPr?vNAM*?3Kcg1XUKgR*y1feX`&jzv7@~i1LmkRt(t#nj)a>y1@gg)Zm6POsu!ht@8i6wCZlkun*)q@QnWP-IWQgFSqD+BrhN;qh(-4{T8P&ouP9hrooO-?QvtC!oe1T<{oatFKZfTU>Iah4jmOeih?6#hP@Zg=*KNbzitq#-fvi-ku1ypyVL1FG=JfyaPFlUJuZU?GH<UWi<=hm@k27>GN9U3iX~B@8(rNA*cYkb`m@&JO+|fCyD_Bd={@r0pfzpN$GHL6)dvmI7l|yZ2U4t)r|(sb>8K1SXzvVaw<|=g20>;-yv-HKK=jECun}A3#9`-m{`H>flcMd)_l*LF|J{J%;(uvF$>S^@&M&9ee5rBACk&M7g~FGB$&TP1g6ZE(-T~7amhF!y5ztCVeKcTZL!udo8k#zZi1HI~<%}TjrfT`b-5r8X6ZmDS9Idqy>!tpcN4t)QQ^%{E|mFGD<~94#atM=LLP!>LIGBasnr+ZeV$=eIDo5Ee~SR?{3Rw!Z7pA1kO<P!io_XEKNFa?~CeRsC22mJAJR@ts`TS;n>D|i(rPJrA93vCIH4w+tL}jDS(da^qCrmVFekcAb`XrW)@~3KdBEk8ok1TGv}#!!xe9+c*d9h>P{$Z6*v21FLfvDCp@O0?%bt`4_67#p^Rlb`5mul(igg<sc(1oNTN^<!~0cYL<NMHdWT1_U}PgD=QcsrnN&c{7s)!o2AWIQ#8mynMG1^OTk`>V&aAEQVuA=gcQFGI8vlE^;s<A@d&_*wlW@l`x|!UXfKreMgmlT49vn5#qVS~x%D)?h3@(|g6k;Z-@e}fk+?QQ7TOoHTg?(r{aj~>{?D}V!%xL18-<i5RafU}POT+FqA(tW{xBLCIWgkPVT=ERw?BbKG0gtyhBen7fHD=y444^Loe;Vy|+G>~xTx8QuWxaFaq&N=eS&T=bchMKLJ`_n1<LFD4C5&SpfeaW&C9VfG0!QL#ya9o!1HEV*dy^4~uoQv0f6C&=+T))$Mq3F2sZr>qlC>3ccr5?|4SiAxo%|s5@DkCsZ|2>*ou&WY!NkkqeW^J+`M-h|;!(}&z}QmQz@-d|^@->E?+B%F!kD=u2uVbi0}&uJ5?Mz#A629=fBle9w`?3~ea%tp?HA?2DLMP)En^}ifM(zqY2q`0GV|@qDBVh9xi<22Y411ED5=lrx0?9!IUU{Xy4qd~a8BPol)ixDtaeQh&c&z|(70t{MSfBBj~iDXvGRqStgc+^Lu6LIJ0SW3t;K70?3BG~P?h?MLWB3C1iU`dP&*A%>)C(pd~AW{$BN6u7y@z-E(+lG>x?YcRUil}B5kVB#p++qM^+gJWW-^o5-F*6wv3piLoEC_fNWPosSLR7opCPFXRK@(9ybI<Yahe#P%54=t{?NX?SThsCe}K!JA<96QntOJ#xbh=Q<!Iv8EffI5fJTWt#KkW6D{F?L^~(o3+SQQXsytx?<BKTF68HdX$%!ISj==7ZzX<YiJ}aBvq2H0MFUwIUjectJ6P-vj#?{pxZL4kq-#|OQv^Evu6krIMGDA2?^qV-(oR_8aPOcA1)dyvQmcsfkW!yB+OX2dQy>{%p@qSvo2@69mpJz^yxY^`vaFW-o5;*a&MkJ77mT|j%U$LOS#leVnNI}9jpRzd*h}m0>S=WCf3fY9kOMLm?Mg~EKDu1+QWj5xmAxH(kx-A-b*PVVf28A1u=AFU@@5u{a;O#;F<UHHk(bbhZj}6!;RJ6Yh*7QbulT30@X6{CA=2C*<!lvgDNfr~!bU7E;(AErTn0WseYgM-so&mJ##8|GHRixm1!3SFsU)=WB5m8XNwAIKgk(n--LOZp$>xT-V>gh!Ql|8&<%-tZ0bcDh>2kB9uL1OSg?qrKTQ>s%IzS$vLlI!Dwr=uNVpJl>DT|%+ou9%ZnNpx=%G`?JX)cG!&SmYQvwCcpK45}KZxom*OoG5i4ockF<@3Tk|BkM8<f(#TxGa?$7)T8EhuvM!UGfC!NSngoPO{|bR1fu38U*iP3A@|}^{#(hy)OM@_*a>e<XNh^&-@Bv7i~#2SO68dnsPpI{ma_$m1_iH-H;WFaH&GP-=_kk@GV*j)=$?kF{$gg1<X`SH$2kde1ZVrxG@lRLS=Y+yes)ISa2&Dd|g@?epDBP>Q8K*`iX)Gg#|ZIN^moFS!xG~H7_~i?WNfm#{%dmXOR=~Cxw1PFQJ?2ECJQ72Zpe1n{J$_@BD%y9E3BtsGefNm|W&kSP))n%vh`$m5#Re^^Kgmf;j{Fo|Q73Qu$zR)BMi}akWBEM%!1qZU;9?=vBmv*zJF^V=fFbD{N0BAqmOX8#{-^{!==ySzG4K&m_VC9#~t`)p4Y3hXj@T(-B*n=VtH9@pRiMqt`q;o(d`pRR>%_{-|KUely~@HuDk6z7)5CzUoB|OBu!uNc!=D9BThMB>NBL+FBe{lTF*6Rq51P5>^VBJ#+PDWWNu+F)R;v3utdN+kQFd^Tn>z5M44u#{oFR3J23Y2Gv8j1M4~!A#z-1Y*RjF&FP3@XV+-LJJcG+M%=@155lc!DM2=ZX2^WO{1Kl+bacY|1dY>iFuxbqcZ86mMA2`V{UR9=!C(_i(M3wY6IH(N`UhB2Ru@&~g+Y1$d{=u|94YlkakKK8FI22#pr?4n5{xFiqhc5ah+;fq4R&UR(lw-4E<C5-x{iG+UA2?~K5gaM;8C-Cu{|3g$go_z6FWqXr`&vXV#6_s^oTHC+<F^Rz8i|N%IpI*);Dnw>?|~6>y+P&9xU{KpCXNh3ie|+q@uF_2qAwv-#=Z??+vbSILMX2+-;0E+A`N~@L4&nvcvT$B=I7o0ccq~ROZCIrX5*53M)~c-(8?Y1wdc}iqFaYha@mRtVQ2b>&NLQU=<bj<%!@(50~fIBlKSs+cW-t=v?9b4mjM{o6TkJLn){Z?ci<|HZ&G<Q=gq*EFK7gekl<mLp2gSlM|ZWQrhZE2nBLudg59Wh!|l@dDp$E!lSD9;c$V*tTUGPSUus&xl%hmH0CW~{KageO(1F;vh|*jZV!Z_cUZPBz=HS$N7csUz}XCTfF!D9XU!~AktOrBs;6l<3eG9JY0)%uozo0!eY%#qJdl=Xu0n*chTLqalkWO5=U5p$ceEs2$?*+AljzWo@WwbK7~1%>E5n69$fhsg=)diH(no~uT6j2ON{#CYEFt)Js9Fp%{_rxy24SMOU=x_!yq=9KuAvRZm8GlP5r+eoG7#Z0<!J-Y^{6RA4%F1!58k#Uvj%514mO5x1ReU}bZ)WF)!Loq-8ye-QC(Ug#i4}hG+~1Y2VEkmO)*?bh<l1qAajUFj^1z1Gv(|OG9Zw`VZ|uY9{~m*IoNmvy}liwCACngsjb1XaCIxOByYc`<cGj*Q?&3jW%Rl34)IJd2nGOy74~_EeB-xD|1h~<w`QGaXtzPfYI4VzBK#@!lyP8YOIW(*SDwR~Uy072VENIG;{n*~u^0>{q1mQP|F{r_8-qt@$~!mg0W2Vmb-b1tglJ7U#xq9%6fPxS_>`Z|w&)z|;W<{D1(pO1aiX~7&mW1Dbvf398>o_CIaUq+VLshgj`bjDusOD~4hL=V*CeG#0FabfC(aiSazt4c9e5h|4vsKyIy4!t#a0k3<zP~&oY-@2TRTl>VJ&zt64R3%fgecZs-gU!FF(i%4Ep}SXx`VE-^;1PLyh1UYd$L#lL{fQF9T}oj*0)`6~I7%fn6gghTpJ4$<?toR~j1y<+U{CZ)1W~r&`MJ4F%OJs0cy!Q345nZ^{inTMI?bhE2JA#PYM5DqAA}z(CnRyVWAbCffulc<M~d4zAKrN~!4Zy<fxU`;eg)a>*LW+~?F=J<5W?&=}AxuZA8cxsrU=-`|<|Pr-`LakZtA#pm#X3T2cwd*EcTPh+wf?BIJa0vkD%R^}{Po$O<6?aEf@JiXcRLxaIA7-Iom*3Q?VzQH-Bz5A<bBez3sEt}LRT@t<OUWEWIj~3~Y!s|SD5Hvdk9W+O!YBcx7W%`bz1f>F_ogflB`>(T)YG)PznA6dGDZnPP05wo64K0F?+3lnC^nMG>WJH%Ok<5{3n=XSg_;}bVHGLBwu45Iz;o|rB8OdqzSa_f$0ZaRm5d{;fN6<)FMWCZAX7cWI?I{{&Od_w}8z9u{Q=&eDzKcCHgjvgurD5GjBpM75zM>M+Fi4By;=UE?1dN0_Vr^29_<*K&Zos>7(|yHdm|y?%WE@406QsfO4DG(P_8uZ58*VQN8Z;vQI%Hu>tfE(Sf()}BB8TALMYDEBwuM%}QS^=%`X9R18masqV}Zl2Hr7}uN{(;xy?0zNy!DB6^`gw%`ftU(Y2~ipOOGYRCll{Dt3d>v5<)rt_QTW$Pxr6Wu#h_~H%-9prAvltK`*6R-|E+-{1I&nes1uQV!fb7gt;$ROG5<CsUeH%3wnvld}h=VYc}G^wFDy@!C7Ri8Pv>Otmsm#UA9zf;eigu1mgE^f<iXj_ab%y>eyY`MJ$t=7=B<;UVci`-vxMoxQ04gBZA8k>xJ9FHS_O?LQ3leDniP>oG4&)X`5JKPg$-SI%m7B3J9FrFKePveiI`51?TJ<3z?+_cEB?Z9Rk6C=Y~L~a%uqzEat}ol@-|xm_E*T!=)8D?zu_C8Ubu=6ph7OLfQrdt~nma0n1eN0WJ13*rnXIH234{u|n_bcXR5x=$Oc@glX~)my##N8mJX5pZOaQiO<su>p7<wy4Z<P)bbUXJRHArRz&%roxk%#OJ1{`SiG8XDUJ<lda**;B*Oxt7^web!ep(}&AghggI3z0GZocD21!lkm~|V~o57P0O}2~lN|9Abp$wX1Onl8Ijpn^M1vxP9$vVl>1?Tli>(`P5_o~6{y3<+s5Y0^zGE+ldaJR@IOOk=s8sbgiEzowN^c9p)ftD+=jvMPhaH&=;h2W)puuGk!QE~bczT~dTeKkR=i?eZfL`tgI%hXoT4BIv(hHMKU%7qhHyjJ%-#@wh{7;xCBR((!eU>)q%9Q92@Xz6X2)}koc`5w%vzpz<8OU9x43|YX1T?gs2W$iY?@91pH>vtM=mqm-Uc1P6lgvu3d*i0oR1X-B^Hh8cLA5>=HFO}@1KLx=$mpm*@YA|9(KNc1Vbt-!dh42Q(rp&vx9hzp+$l+=R!Cwc}(zL~v4YZ{qDhEI#8J++<r!A1Y0_dft!~n4QdVt}Sf+q764={!bV-u83i34wadG|t`-9LJVSx?+jdtHC(qA>kjZYBKeXh02qDKJ9aM_;@dr<pZxX2UvKd?zV0(YZ{Nq49U$r8J12grK4s6wl2!Dlrb*OIX)+9$V288<QC*;=h<$kA`Lq9@P~q4=QxM7(1!ybf0K{|A}^dB{0W0_)zK@8Y2j=Mfm(18%xQ_FJ7+v64P0Wh^N-Z{=hB4>A6Lvt({!8Hmm@KWUIAGCnEXHhkf*)u3d7JkgW^Dbz-_tmP{KxU1>V1^i$v$H;@HBFs*Wz&K|lVrMsLGSd%kcM+PZ)A$%2DQmjKqBuifU)m`OaUu#;0!P*c-oTx-LP*iYqHSVhA?X^mrVycKk>`LXw2->^#OD7hr@4jlEGuZEQzJAobOgSPAu~XNxatHMfANO>nMKN7Z5q8$*qvGGYykafcjBg&8e&`4+ROBe7sL2gBHLnF)Q47JTXRG)p3y_EDas|JzVKnT=TY+4nt7@k`C?<qGxNZ22sCaJGCuY|^;dL&9k7-6<ecT<WWEKlc3_n+A<6Q~L)Dl}Gtp*qcNpgVGaHEEz4l9>1X=VH5iRlB*Mu?$0)ziA=MPwAv?y*9}xJG*U<ZDC~hJI7=@`uo0BPj1>h%wO+{^Ilw-P5wwKQ++o4qfMLS&ZWA09GY++SiRHw?$Hk(W*sW&Qs3noy>L*FFSyq<W-+Q)++R{s)P~g2p%UKk@`{gW)08+rJGpc>A}EDVr3akDDQZgrSZr}UVqD!o@wDL`*sXPA8;VK*@N6SqMQykq+GSfaAx{gq6^@hIZ|+Tol#d<shoHkOf4GJXu;uR*{P1mtb*Np1rv1r=4T44B-n4M<whhs<gJ~uEWOWlwoC0_#W#ZOBDxnUFGFk`trl=niWi?4tQ+pkx$XHey95g7sF%~}#JnEop(dt@u*8D$OuLnUKTHt%JzW*TYh<YD!nMHXhwbAl%!EcAkD7J;UskxJ0F5O4qlHUB;~&8+r_mS4YA{jEcYUFqhjh6?w1wtG`kP@&&Ig-N4#qz@Wm}FsV)klrhak0g$Z}7nEWAL3yO}ghw4M7`?iSSv%nUmDnuLET$JT^SGWgh}ZalVb%}9z)>~+1O;Z8`{vtky%3wS}!h}n*W;bp@?SSY&R4(u)~9}fX8W%LAc^;BxUd#yjF%XW{(GHEBWs-gFu2&b9eH9Xq&jYngPfm7G8K0(=c74Si|5OyE=UU&Z*hy}l30v{)Iz+kfM#gQEnAD{u2m-2zbOFY0ocz6lmb9m1a#ArYc0#6nxSF1KWCUy|x`Hpp_6f#_5gDmeIN20rgBvymJihny9cB15DA3)EYP?N(t!qIDGDh~jkGP!@#TC>^!KH2{bIoRO6K==L@!Wor?sr#MNUH&Dy8mVmgtM4pLO55T2D|D9pes(ADdV1K{h{MS2;>5SB>nkj)4c?O$1u=vJDJQ`;KSQthBo9<fYMj(~mF(^YPm4;~13sZ8EcJT%A}VE02Y9c;%$*C#YR#eBiVfoCB0>GlG6Nd&6<|tf$qay^g-0PfuyG&RhD`}U;stzj3?%gv>AboY9YqK?-dCTlqn^P5f5ZZ00u87~r!%DCn{EQ+N=Fou;*rszBw>6#Xoteh!2*NgqL!e1c!qQf7xJX8AcLU?EO`+bForu_L=<t8km+O$)_p;t(a8a>KY&o}H;_MCwWAavsu>xGmPHtlM}kW(rrbr^#~X7MI7T?wLTcd5CD&WY#KP$IYoM%x^A%4ngpp(VmNtkB2t*Kb0w*Q*9K4r-mENWo)6gkr%-KkQbZ|eBN&YCpF>_OB%vq8NsN+*smi<;$!GK`kpU14^4=%J{p;Pw80e6U+A0CrDQhSMleU>`OJ0t=i3A9-d0l<l0{uF>+E@n-KG%*%PDMJ_4`N~`Yq0Uw}F<}Z}u&p}oQf{(J+ts=kJ{VpFK`MfwHfl5Nbk3-BYL=o`RB^I32ZJiczYk-xQvFlJ<k)s^D4#W%aOU0?H#pb?E&#B<BU;%I@-Q1=c2%{cj&kM(GE#6hb=xW^;2$jk?u6cclZ$S7eqTC1ao0v?u5ZrruoA<Oq@Yg@rR|tHFSUP0DChDVPBu7^cId@%9#2rfVMx_|jwNR0_~rOad3%2Jt-PL(v?magKC4G=AQb5dIVsKb3H4gUop(@7G~Ak>$gibzzg|)loI(WQz_kSiKnf9daTsv-8YBOF+__;0JcE&Qb(tHp1d~{Zm&mSJJTM2?LLyHPfgqWow#xC{jDYbIR#apI!`QGE1Rk6X(57qd!X8Hi`1878V}uZb9<~!K8yp4{D1xZ)%5VT8M+PIWL%hAoOm7}{Ef~nE6BKyk(8!Gis8s8wZCn}qC4Zt*nw*U_F>eV&Y-U{{U<=Dcz-As%umP(IiYy0V=QQN0f><_tln`r)L8L2DCaVdj$)9Yq2F6aY>X~8otU86gO)(?vU`Nf@G59K22<ehR6{FvbT^{V0xT?P<`UH@wzX^PXz|ve<DieD~+8v<ex8i*gm-|iX13&3d(%&6KqO#<5y^sJ@ZI9niTml0@=-Bb9#fv|2pTBsl7M4Jx!M|AIiGeKPx~;e3mDmm%nZ_h3PEq?5eP0|@Ftu`u(_D-vOEQGJvsF=s7T*(XpJU{+fg+{*?w?v+nxp5zI?xP<j7^=03CorB<E_@IIePi)leDYAIO;(~B$wD4Gw&!FBJ62E%Vm&f*@aJtoodxOu<^F9X}3Vq+??ArDhsE$2iUEd7!g$83HVkocmO_sD1@*0u>eyB!VFL2(FqbiE_E^5Kq>(V3^swZgK}v+!|q@G6axp_CD>ok0nJF;>oCkwA(Qf|m^}f8OY^9|;=cKoW+~`3&qGiEuk1JuwU}Ex=U)f1l1OW&i#>p?M6~E~rrHv8v~e6QklAm2PL)9-Z?9(36o<w0yzP9MIGJ!hIi>i(&R1ZUFGHiOw4vDIz%H7~6gcxj`l@Cs)UxvyUj^Wd<s&V65F9YxLqUqSZ>^Pm*~;eaG2C+)t5mj@wermNZ$9EBTdI;cNxcFd>uiC#)Vi+9Te?k8<uoP|T}*26^jWbd(+Vu)gZt@+Ux|s&UjEn@AgouUt&8|dDKz)`zOcPY_a)MnVNe7-gID5~r*k^bB<e8SrjLvryY)x}g*Pe#!h;z|s3J2V4YX-ssmv^U`ZSO={RGz1NR#H7&6PlT16~U=8Ek;nB98s?=g1woBJ64-!=DerFw`u{yyyJ;!HX;t@?ayyZ50~iQSI5LK@DM`2LoRb)C9xLsaMI9WTe#iJv(p8zys*_F+)qtRT?^b<X@HI>pQ4dNwh*h8C;}qB)!Dtc`GehhH70EbtVBL2l~z${{-PfkhZmwZiGMuR<tFgDT4<T?EGO~S<@C$F7d2J<;Hzd_HzLYGypyQ6J^#CX%o*s(&K}qsF_h!iVP!P!|HFl3U>D>ewf6d?*dl4Nh6MaPS!;#-rcrr(l?QEr&}}Ia~K95iQrwSW!}G5Kh{#{PA+y`N*m0Ov;*)pjj<Vq!YK9io3>4~UfMe%ft&gKIDIXI*F9sDqMVQYkh!qEzXj)`@`YQZS3ok26Jq%k6ut~r7u99jp^9$=JU~1zxF=yzqo-7#Q7F4vG}QEk8jkAsNRn%KeLM2!^dfS|QbK*7Wv1aICo@=&gg!N*F9eNb6nLqQ7qb2=TeaKmZnv*$_kjf$T#a7c*iZ^ozSVM;6x4sN+1Pni6Mz4#Y_vt{jS#dUxpT4>sxf+fLy~oZ9OVP_2?v2~`tPCi+dmqLFaKAY%zrR1rGr(I_gO^<h<5Ar!-pnMy0A2C=W{|a=Sel;!y7f(th!P=V?h<z0l-}VOBqF|!c<WOEh6b?6COfhO<c4>GtN6c!^lw+vNk4hN7e&cz~=zU=qus-I(&v>xx*Aoh_RUvu$9*ef8AI4N)Igj>Xo6wuX0H03%DP2hQHR8kJ$iD^sT7SZMGleSFJ^Ul_kQaM2E2Q@7I8xK=Q?UJgh;2HgRxcLyS^3SvvjII&G<$_1@Ob&m(Ujb8<#x#^LYu?ajl00Lh;A1&xDf{4%f`i~1>Xk|9J{R8hC4n~z1YOcpnup-#0x7x}CL6seUH(SMs!>PDVYH?@`4Sz|eRGr^{M8C+_24=Rp7EL2-5hsu%f{3O%0I2*n(+OXun`iT-|a#^_}L$mkvHheCF7*{YGZtZk;xn)ZCBLPbIF{MGddz9Dn7f7GwFH*Oi?Dz_rue#e#3(FU?IaKq&R03X61R~4T145|*H$eE1xEqR7wc(NN2`r!KiZ0c9UY7IuLO@Jv3|lO;JvwEkAuRCbf|-f^1>tz`3119$rNmA`zLlb5?{{+uXKUF%@Tzlgcr*^Kv`&?AxFh&dwdRZ5$vik}mPnAR{JprAl)&%<Q0`!{iso?#DBuoonWq|tQjMb;5o7PLAW5s_BhWNG?0&w}M3cKf71jJThfVl?kne1M!6xWK^`&_M2PP1ot3k-N(YUP?Te5>P^szTYo)7x}d_Al=->Xhj1)Zg)N>f)Z$5}yl>#NG8x}FRrmyt1<68usJpRzbqjg(V%sbK-pC5QmSfA*ZjPCV~v&JHUoyj#PzPh5l@pPD-^rV#cJ*q0Kwt9N{72#v7zgz~NNXg$BTKHnUhWX2w`4;$XwTuN{d`_m6F65Nc;qL4r5)Kdic4oYSwzC?hAUupWMaTfCDJv-*)RMD04V8HOgzoiGK&3AC<hz>M!O@N;~p9+C>436=flxx%h`%z`J%sLgjMmdpDiLOEH+&s$}KFW9j*kkP6l@&eUQ4!+uQmB$+zvxb)iK}dML{|2WwJx7DAA&_ML%?VkG-NXp4&A+K&WckYWYg7Li@36;G7veIvzc&eA=7mOL&nv(8NkSFE&iCXbR7E1Dj<+>n3%-FHC8v`vSc9v+Uzj~fL`zC1G|FDx)v@%QG`(Kf?;8nIDR|LH6bhnp&zK+PJm%z`n#b7y>?+AV#?=SC<NEwZ9Xnb+V{MS!_3jmSlkSGp6<$jR)@|8v`!@lN0jtY4@UITbb8|w(!3>%TBm7^B5a*RzbH5sb*h~jS#X{1^s)u|E3?H0(Yj7N6U>*r{n3WPwlM!Ur;86EStoH<+(Hj+Su7KF3cX<`Nu7HJQ_T@rr}X<RKc`e{e;*xehJr|kN}<*|=Y~;=)wo!~??%Q(HVZkKyw1vCD$c;wz%2<oN{o5z3fgwi%EquX_7#`Zmf0NyajnwHbD)MRC@gmnrn^>Kns_fB^((sH>(SZRsix7Fcnt`J>`hi!+V`u_YfBI%Ae~q|>v$|&*hXBcbJucf%6Eli0MDUjC?09A3A9Nj;nb;)aE#dW6BD65wbz_jy`BdJ4b=z2^y~@PD>?LcoTSF=p!I=-ll-^GOyq!&#Ty>m>)gI}MU3}hJXt{x87MR#46%mHnhOiL5J<%;87pV4uJ_3Pf>0j8#(nh??9!<Or3Yn*3CdEooeep#)>|a7NG(HAQ{WhfVOKD&WeORl<?j9Ugyahgv;l0J03S>PfZWcV#{iW|5FM|jisM;!uE^~&2xtYQHiyT`IQ_&k1rQJR`x5AsKefJ_=@|vsg7Ao3lq7N1Qm?Cgk8@rT=jdD>@)+F^I0!cyQC1he0HC0pfSI;WUPp~iE!I~NP>%PJu@iOkuduH2T`<cpGOIZikoa1Xu4C{W_6+oG2^UwH35Q1eBua-gi6mz2niY>Lw8%xHl61Ac^3Pk?yWr`eK!YtmyzO8bR`PQNY*Wi(StPmk$Xo%i69{B}`wJLLoS8qbWG^3_C$u%)q(C~f?k#HGrNlVavK0h3(T&Mc>&oL*-O#&^F+y^TM^<~F2s#SHq&PNd|FVvIZsR2gOChGhb1*-G%ZX1#(!SLUtD=GkCp<)$@I%0$MST^g*BmPVrL9|JyEOO{srGK^p$as{_0)xAaB(;sn*2>B{d7BcP}JPO_j;NIwXnck6_(S3H`DMq{o_;cGwYv<J<PZ$`>0=I66&$_y%Q6;E26~S)dnF~b3TlH`{U4btC6)54?u*7y0JGpY!NvX8mE;8<=H1io7(j;W}LQoU28?i10HQC%fZ`gS+&s~ZDV(c>p&{FnX(|c{3ksj>K<<+3pavnN0<^Vv=!a#xvr#4V)X8DJJDJ4USb799yUO=h%?VD5cvPH9~4d50nODR#MPnftl_Hfi(EVa6FK20{337cR6WQIHD}H|jn982LdP=_Md_7uuI2DDC?a&&`BK~7((Ca!v?z>Jk%*!*1C71Mvg}<5`#C6$CG&IKoLqQR_&MU5$)tzv^q3wI8ABT(ro|V&wC#aG5$$HQ6=lNv6TzkYrXgumZ4#EX^sSoEVrAW_nR!?@zx=^*J|YZ%@O<uCY)9E8Lva#N{3{>!f%M!U0auH3OoyWim3Qh4J9D2sEBS=M#|(@yU7aTzne2FUHdE3ynVZO&HSSG=5Ti-)lxdL1Y%5L&;hT*usWF{J(@a?=_Sr>U*uiCr91E(VU>K}y9kj<)DrZX)BANQtqcEu7C>~Bta1}__Ef$Upu&*CbSe^k!hQxBt(Q0|1*8BSj6r)y^f<24(*m^{T$mM_+Q&IwA>kiAQME-U5P?*HeBsy`>%TmtF4+jwPiGe0ba9odgph-a4Rzz`Ubdn8!d##q0-w0)cQn(5=nZ6f;XoVGX9@H(mVgv{b@!#(V$keZ;Z&m71bZ;7j7NGmfFr@;`uTPIDetYk#{o*NV3aX?}xps(Lj8NCRn!5sn-l#Se0LfoA<)9?|f@@5ho;(krD>i|6eWUCw^r}yUC;DqO54y0|SSdbQ>#!{>Wd$#-BNovru6fA13QfcXK=Mc183`2-wof{bVY>WX;6J^aSK$5_K2+dmImwcU5D_39PCdIhbMS{W20LV`+tiLAv-mr3V0qrDD5M;i1iLz?q2Bo@LK8E59eleKV_4*n`EW_^A;Y~u(=CL(fodqGT2S&VJWeF26Vx*d_8izP0@{aaz)ud($v)Y0`zx@FIPz@$tJ%&<WL=qQ1nQzMq_ZPIm0vvR5iXh3cqL>lDm%~*wTK3)gFde=t;NR{U{;*uIGvw5x&AN*FV);}4m$zHozklTL-)3J_F2X`<Xg^o#ZdLIy*->;HLxn6tt7nnwWmVB^>hvQu+v**B=vNB^Tg(?UZ7pGKqfR|_9dkF_EsvoI+N`RS*~8z6)4w;Bwfv^=3qlDPOICUJ#RUvt-JlcuIQ%lv%6{4+hMuHj`cl=+ov8y__$?y!R~fZ)mO7OnW65bxT06K&n)2eV1l7hM8E|GSYTd}>fe}<Mm;SL`w-nxpp-~Kgv#60Wz#UyqqrP?C*@|=0o~?$*k%@KsP_)3ZlVQu^9Z{tpzGlm^)KHW1?&kCiS?vg{r*du@6j{{d=u^c%*oV#hY_IQ$-&Buk-gDSxZChDx~V$PmaR38J<x+4ZMvp#$(f&lS|Pj!(~uvv6ZN}b7OS3I59%UJ83?AD5&9jGLn%%261F%h+(RBI-W8JyZ}w_TMeq#1H{lVdfwAQnj4sEZY+om(BEgDdip2ui+Zs~;fj)^0EL02+p`I-w)L(@iaeyfp5!faG%vztYR=T$TM?(AsKWD9d`9>z}((7dTtgKetJa5=k6@rww33OHzHc@g`aOZlLS&Xwh`TxRbQElUMXP{;`Ari7<ws6U=58&cf{(qQV$`26;B|d8MA7sn%%56H%y*|YvVrK4V{yrgS#;vaNh9>y#OYC+4SFKB_G;Xb{79iP&1b@{E{}3TYb*;piUA${EZZQA!97#E~OG1O&Sg4_6d18WEhENit^(q6H!N_qeWXe9gZufVE%d75=m;wFz@-7XGMA&Yj8gNzS=MPceI_d*lJS5*RP{w&#*UzB<SuANn(xe5s2B$E)Q*t_aU2<P!FQ75>`zFXmbezAoV_Tw%8SPkD33|mW1Tr#jfG(jp4}HA&)o4MV<Q<IBkn9wLKIPkDZ@^3$rz^kYN|X_Z3j!3=440e|tKjd~>R2gF{>7*zSg8y%LR=p$70XMr1VVMrz#c#Ulr&43y#^k}iW@YBs@g51`_!bIkjeM-i#Q#3W4#%)&t7J!`;IO<$3VCJRWT+?iILI5DO?_PX&U_QBQ%4#9Ze6YAs6jKmgKN+r2{Q>QsN6nPK+%-st{`T2X|bHhwFqj094G2hvj6nH0N_0`IicG*AQeu28Ojq!J2P$!_yEA4lCWGz}(4zYAr1y>o;N%#7b7gYy<)V5WKD>#1f@_;tH-^QRWKce;LY7rzx=;pY_f7I5*J~17^Mt*RGh~7U+6`>s2FO&D*pk`G=(~Auv<Ymaorlr|XgTvlyKx+=N8chF}Q4bT2KbnR-&|Is{&n0r}Y)^|$tXc9y10;<MXcwx#aZW0xp|MN|OJ_p0m$5W&T2_30Dlt+JB^ygk46n*YKCZ#{c}x6a&%vVY16sQS!pX_qSJ0^ZUpIAe%31uIP9?t~GM)%pzDvC7de2*ZV6G-^M2t<;b3Wd-H6N#8Wl!%as^fQffXE&tF8Uf%|52Pzo*dPfU9$yCX*o<*YSuzPSSn0iVZ*VH$;7R7=Omyl$gJX~P`b;5X^!55%iSu|>hVE9bngj@TjN0)w0VB>BA^P)^qFZX5o9Xo832SV)LYm@F@wITKqVp6l914nYRO3?Zw(Jc!N6TXclc4HC?BTMt$rX2Bym)?X&<TxGqsClfsWgem%?=uq~<?7G1=uFMJvnllK+)Vf9#f{w%Fe|ae&=<vs6O0rimmSv#)Z<wpHdxjod#QEM<cfD$(+LHbTeEREtp}k&cB3RPK-3KtGK{Je??os^m+Dk(D*>_0bT6$?f_+2d+Qd<umNsxaV7^#o+M%dzmTw*?R6B_f_Fq!bxe!fhp3^9psRcX9A+ZQn`X#XA$VRJuC~3N{W=Xy)N1Su58PE*`{~^;#i$RpLih0k_EHIZQ+XXIYm*D`2LKn9!O)oTB!HxLc1U!2D!)SMy!p$h*2cZb%k;0nUs2u#^6aIIhCYsTvQnoj<G`uEvFRJp1C#$`A=(bk&lC*@q+8)mLBh1I9X=7BhtG}aUIk^*O9jjCQd%IjR-dUeb<Y?zCz!~9?7?KfGH~G-V<Lsj^v4IJZ5AI=$Vfdh3A)GI^m-;uYjtXMjv!2m0#$$gw9&|_pU$&Kp#!Sf;y&)X(T)v9>7=j>yR?EwmOi+i0sc2p7sr$=r%bt2j4~;tXnc`i7pv|ps5R_d5JXL}-JP<zyJR0%|G|Z8-5w)sD2I}X%Uk@W!dvtmgGL@i&vtd0z&{i~H<Q8!9)c&F>j0Y*qRn8*#*ePLh0edO_4~@jfz7Q)dhZ?`eTyhHv637wf`P=GJ@P83ZSbvrEkdcYmX2#xz$b(JFpc}r$SVfPGEIMG2EsP?v@9(AZ%1;%gxVE$zUTnx3anyz-x~L1nR{iMtkCFg0l+f{qmAb`=?F0E1U$}QLm?g4}P@Dr!-49k$<s@p-!AQOej1D{OwwW|iH@!V}fX7F{#fV=GqJQNh93C4-GSzbJ8}_8u$f(o`^;TD*JfEY|+JXye&N?;8IHACm&hwqc3LK_cOl1N`7x+y>*vg;*4nz~qVFf?o#J6NJF$H9SmA4SaacAP^u1ZybDSV{WUJlkKzRF^Ng2(JA&xstI1zw7+K4RUA5Q`w4xVAsev0omF4(fbOAkHUh1zt~4TzrF?`>Gy#%rhFond8Gx@P~dx_(cuV`@r145R4C*?l;8lVxr(H$m*2~CgbTm1lSpVQ8fo$EDY1HuSa0`v29tjFfsy+$%yg1%@-j%4{Xwdw-w1LCLxOh={FIuSa3-P1tB@&{$vDBWdP`}!>xyta?6FoQ99rwIVg^X5(bhj;&w*lt?HKDz*hm8H%q-OYlEG4^xh?q|MO-G!W`4T=`Vu_{M8iTl+}Rcu%?-meA`6P;}_YPQ53)UtI)kAIz@p&aV9cS;%Z&65h->{P_Sw?h7)JC)XSDzbJX;h=?m@Q5#}}HRtK&DcP-BkXMpcKsbFdJz9(lvMDhe-%K(mnk;D>%*i9#1>N<3tBiRf&IStk$FDD47Hb}O=%#j0|O~Nz(%^P)0s8W6m_`9k?z^q-^XVuhw#I2((MhEBN7a&4w8(Er<Kn6Q~(2S&n0lic%0qg98zFK^_Kpb*s_<13S)s%riMKv$37oVnAQwpLOM6VSqQC=`AgvK~9>aAa?EtU_1$*4~$(H%RLh6f*U>UkS5*jaw*)Yu2e)elPd*gc{gO1RHF@Ta)<drU*2FI*LZAElp1!jg!aAi0qyofTX~%!>3s+?0xVV8rX;$I15Gz2VgZVrK&>x5OyWTelyYt|DUGT+tyR&>`lBMuNs0mtHv$aoc=-wTocJfk&h^yJrxqRHxJ?a<Pt0KvYQr)6|gCx)bYJqRH2`^f;@M12`yndeS8?$xRD(^(4s*gneNy=JCTp6tHR;k{H1YALXfaQ*$KM)1#417x?p^!1%2=7$Dph%=$Z|W62vCrV!QWn?P$+H|4iXc5LB~eM4}erK%eK)~Ec6&1mogq}zxXS3Y`+tJlEE6o0H&e-eR!{!-H_zD{UMNdA=STc%WM=p-I4-9rnwry6WEzJeN%`V|7_imAvFt6BA$2Q-Tg@m#_IFxjofYE0)y-{QB^WGw;jTP31`z@klS77~4J>~T)nYgVjAn7QAQgp6B#r#QTlF<LWy_`Pau9*0-V&L8Ulk~gY~$;$PHMaFcn07cIIUqH=A@;>4Q%$mgsnoL|;w^K8R|8xDTmC{0hlOX6O&U8-;Ed%=PalC3&O`IDYyA4q8V<*4{3XG1<z1Sq;Ry1X#b%ELoZ;AVIJa3F3aUUg`&rpsMmCJUOYxWNR?$!-`iRwdF;cj`6Al`baE^b(q$UaYSqVzEill(~`ZsU8wLwWq#M(;*i;<MXQr-RcE^T<8!szB5dD7xb>b-52EW-V(g8X}btp2kb>F~m`J94sVpoA6jN*%1+-aPo333hT&gFBPevdY{@U!6LcH$?_JG54QK>@7ZlrD^A-6(?SWVP6=T7KpnqfUwi@M%5a@Zvz!~417TzEf^h6&SX<(&a@xu(w2bJ3v|oaO_J<ni6dG!H@x(c-;=@WZTH_|On}uoKi>CxB6L9&s6H)ypyn<^@W1SblcF`IDMqY`ie_RrM`WV?KGe+bqfo|lI<r4!Pq-6t+6bM?mA5PEs5Ey*OMX9VIiFt+5FJdZplyWxhk|@zrx`*MIH@w*jfXZ*kd(_Y*Ev&&Xm`W7O;50tKRS~|=DSAqo!ijI;09$6Th~;UZI`CR#Fc218aY`zp>_)rwKFQjwkSnw=^hSXL=#cS(U*#1NEta^nOr%$Ictyy+1HXq@<D<n;MD1&m4v*g%yO>BG9W-wfYg>C|O%|OG6%ZI=RjeqIbjfltlt@~~SpYKfUcY3mKP4HFz@?R&&URP>4npLE1OpNYi3Eqh0O~W6;-0pg{5a0YKqPJ=PoC-HK8j<ON+ssk5G_sg@_$HZ_zL{y7r3;qXV7vEmD5HVf|oBuXpa=zN2E>R0;ca4j#bh{9iGY_5dlg=nTO4`z;MsgF!X7$jw%WSrtfryjkyMiuY6SJm<2Vq1u?K8DV#0TE*LLp+>^f-p;`tqT=U=zKu0r$z_BPGcO3<?+G^rgR7PF|crA+Q11XY2`Ts8A^Pw(6q9m6ngWkTH*bkjCSLt<$>FCFc2<7%XQv+K6YaEDSh<TC9<-PisF8qk1e5Qag9b-i>2i?Ub7#(QP)f-_Cf2k#9x9FQ?Blwmy#}O;6jGaf)3~soax&Xqt6j9~yOc%{qc$yM?qxxObfC+_>gIhQ%hq$$-#aX3VHb0|ny5J)xYERmzw-jh1l(*>pPwXV?pG99cq^2GX9~+~U2BVSTBV~@w1A40GmUHk)_GoDWk>1^<lw%ZJi92u$Fgy6pxtE0t%r$>axyd$Mbs4b~N%*ma$w$|R`~+{8A<YQGmSg_dU6HJ2XHH;7T%(-T-av+4yFmtu{6jQb1llfkivY~}8{zJc$6?RVu4dgOb1&mcy9Qd*RpZ_h$)=uWmV@Xzd#*`-J4w|F>MIHJd~C4*V}`fQMQ3E-1vR*|#^D8KXjhzsuqHB#uRuDCkLVXssy3lE1r~oQj^*w}&XbTk9Z+@mu5fQazGW}1A`r~VirDTZO$KXBkzS=e41=RzlPjD3Z!7<zu+sUN+Gm;VLpu>I*$JDNHHOQgfTekkZeuBb`8j%w6R`st1W%x7SIN@-H3Gqt@544^>DKnOcC$05qvvN50aDg1j6thUkgDn31<*%cG(z@VGnikq)pa<f-)=)s_f(XZNg+Y|e6{Oq>J2CmMSWC8ueBPZ<?xxn2o9^d!zD)jABP!dkGlWwi)Bn{ne9>_IN$WV{C?H!JzdW4QS8}1SorZu6N&szFhGL_Ox6NPdpJj>JvKA$C7sxnue;1=AcK#t*h7!+7Nu4Mu#28SK&=9fZc=jaFm;KS3B^z$4+@~Jt7jsFIpSAg;bYEDlGzks$TTX$$vw-9bbNPpG&l5LwaStZx@}Ff0eP5VeQ)vfQ5bMTo5%1f1JT*il}@119Mw^G;#X*R!ne*GwLIqmRgDURr}z8FI~JHG2>2N4EXNA_$Z&&O8wRULHjszQ2#1TA0Gu-ZU3Lc)pkgFm{AwwZNu}FhLAYYUMbWc4tDlzE;}nSpQX+^CwHGh(i0HJa(sGRQo*V+8gmBcm+=EsNV4$jp_frQwI3;_R_55(V?AjsJRw>YtWyJm@?nIWlejecwHobxm2C*JaZcC`>g@GYku~sgP2<;$fS<i)qE>~OBi+2&YG47Cq_t;V`D>6SKfeI?uNTqHlTgc-t1?2Zv&o-$k>7zQsKwVAC)w7)XxZL?MWlTGe$cHY%#dS|*eG_t-tXIlhq@EmNjjT4T*R37YYF1Cjmnzol%M$i$U|$h;`g^rs7ju!jg^&9ORZq^I0&~GD1e(cUwk6yA*r^%cMZUkELPuji?I673d6&HDk+E`$VA?+t$r-gm0*)xZPLXCX4LKyCI|w!6H;&wc(N9frT9IdsQLfpLzXp!SEiJ{3PXoD5{bW9YX)JV(mN7e)o`MyKp-1gXLZJBZ47Vz9aC$%{4VYk%5{g<EUM4$1)GV5usVn}}6F3AcX~29)_q#E%<M<x3EbJHfQ^969zei;afK@|t)4PmDMpGnyJX#K=w6{hjy4}5$D)NJfYf^`#=YuB4d|5L~keb1aN+^QpM7xN0fRKRjY_#j@p}<hMm0<CaunwTMMsD<zjCB5zj7sLfXW2c3NJ5>?@I&@<;JwNbZP?^Y>Kg$=&mOe6HjcD=@Hy#J54!{}C1%GG*XRrWf~<Uf&>^acsm!9h4K{3_agrieSJ<5V3KH^$H-`&8Ryes-3W~K%J}?Lj5Z|kPix96t{YOYps1Ou+*9uEgu?|FJlS;D3T0z1-^tb0;F3!c~gepO&sD}21I5Ljv=?qv5ds@P>Fir$p7&Co(LbaSLvJha0c@aGA^f?0a&wFc~)>bsg2IXglc5!8bFV3bjE7`HQoUjbKOc#A(g+Bs7KF)Mbpzv}z5C}<f?ZYCR<D^V1Uku8Gv6=kWF=$Xa8nfcSoqGwXu>gqJ!vgi1Dp-BkO<^6Up&M4A;g*AO5S6Jxa9<wmI*1ZNx?gD#A1i=Df*kc$?Bp&*072+CY{d9yf^be`_>T=10&UDrXxy9xL+twbGU5S5naC1+h-!8=vg$N9lB3#94zu$rei(|Uva%6H1x;Q{=JZjkpV@SFUcH|(*0ov%+a~0a@u$9(13|oq3S5Q&CM0t$Ad%Y?5a|s7+)XNKScUFCODCgNFCQl=)c&ZVDu_s~++4veiR3RqfDkZH5M}^j0A>ITA!bVa_>V|Vi*-wKW&HE`K<7Rq0NTT-Y41W!G1aW+)r9hsU(kE6m6h2z@gn@<B2*_gy`mSfAiguQm0lTqoWD4KJr8}Z;)W2u1^;oP#+;{Iuv!u?Gc7Oj9GY~FN>1LCR*+iSl)ZeRyMv^P`t+(++1B<AU<CsUvnYDp<A}WDAxRoaW|k>e&^>QSX025et+`cgiZ-Tc&7Vsz=G{@#D1~+<DVsi<&N-#JshC#P=(Z!)-J2PyY;!ceEpoj%3Kx8<ILUt-#x|J62J0>2&A$g-PSZ4H?8JK&YMQ9Tl>up;7Rqz>3?IxgeinXQJwKH32C7ztoZD96K0!oH=FySu^J348dg5>u8smG_1*2yQaRR7^G49+pIe){RLrGQ#VN=!yE+)hTmv-RVo>HI=5EOL8!X+W#!UUIs284sExs1uw1_=qNu|aNM6j~LGdA<w|9x;!JE~<~gUROGu%>2rCG$suVjf*6O`~egxeMxHdcSKK*jyJx@%ZU-4ty3&g-sxtRjSj|$=6nH#z`Rq8Hk-6(5=yOt53z9!GHm1Zt`n<H#)0h97h;!4AnNi6!VB^9tPz${KX)`9MAWB)|A*hIr%92aj^lzFYybauq(t<^h|0`E|8|;>FAIw1Vmk%GlI95e$vR#+CJ@7B1jLoO6AEA}nMz3dGlck-PC)ekIs%BcqH}qVjNV@&Je{=B+f0%i@>rs63@6~GuRSbEk)hD}5W%y3;lwHJ47_8;+681UDTR4Pe%1y!;$7+sa26?4v4kpkal?taRXL53;)ykTnO9r49Bixg@*bu={$?wRi1;^HsbLv$PVU?!u&-g#<hB-kufQ=3G>g^(`!855ox|$<YS;zUToWWFsx}MMZ`;CeI38e4k}EHo-gZK`|K+a73zMdT0qfr#A7G+ST%<eTUFFj$)UH=YM0d1n37Sj<&URz7Xyrdd!$Tkf^Vkq_^m&Lk1-W!vs(s=y{0=%t4f5f<S9Avo-<vAx(RJ+7qLtSqU?7Rq+?97yVfQ#okl5Ao4^g*HZt_G5rP#>vFbPN5m`V8rma>&?%WDX*q0(}lvF>yY4SX`eS<L`A`PlGSKcl}#V^)sC?8pd#>O4y=VR-lehrCfg#V1thD5xR>VW_nE6r;bWgU{@iRDj7OgfW8&Ayp+`nY-cyS6<n|SyjUA8%&FTGO?1?J*ydNQVh)rQ*SDe4(=Bm8N`w<ewiXYq@%}%wm||cQm}THbL7L~`LFV)+ak9on!rch@q+sH6}++m7G>yS-eY&8C4F{zOl`ek39Y`9W$$mWC19ulQP*8`u+!K)(eoTh9VRUVhP9y3CE64p{wLOr4V-K2Pl42^@az!QxJT63FV1Lx&=@FOx1_6K-HI>`LGOt;u;+$O=38`8(OHn^Vd;96T_*z*{i%W#7F{Y7>Kaxequ1aSQ59_i`DM-^PnyUZzBUSZJ^E5EJwO0nkV1gMkM#dxoAzWT*{elr-X)_#W6UtsS>7e}NXUAm3%>`fW!3M4$L;ox=RKhc-ZVzP@yR>n?iw<kkK@z!vhs+xd`g2im-O-dOD&0&Ytjo1{oQ|@t7WuCDpj<;4~Otl!USX0NA{C&aaGePDsyWeF_rk5U}TS-1dWkJ#j7(R;_zRzQ&kRQbvl#P1CdM%BvpCHG@K*d8=Ad7druGI;|@(U;a_zOhx92;d=7i+OC(3;xZk<qIn6bC_*unXy%Lm{jN6?a*TjxUnYOEUZV*f^?Y6p__|GZG!_k=g4v?BNd$=Z%w~<jFDl@lnjm5A@utQrgqnbEWNS>@FZnU0d2D+j1ELt^q1l~by8MMd$)ujqyrBpKp;fiUE#}c*YBEMq+R;PFyD#ZM4DXO<K;yFaZHayVG!A8(z&4HV~@zrd1Y<EGkwFL>)k%u}uegG<NZ>-p3{D)dx(gt-hoaVy0NNs4p@*56yr<nQYZq;@V&#&kYx*yAUn%Gu4!S+XQL=2_0IY)9`zQs|g$xt-Hb_wOj8(4?N5kgB@`(;x4w=^^j1gvOfumw~>0wcyy@DGV=!%*B}#-Z1a*Rc}bh!zJI!ZVQJu?B(dSBD!|PnysGg#d6Y3ndE}Y|()12XvrMDOGGymTv<MqYYaSNf`taMuOmvFXviykcN8{lInED8h0+UuPV%(vs+CG`R0x}I@X#$R<B49%GWX&ie9#+xz7C3p$un%LM5~=J_$8j2g7uw*V+Z<{K7`?M_idp`&?EBOsOu-y}I@?rbD?hEg`)XYbLZR5g+}AhO6^4NK3$gQcdem9uc=Sr(Lp(mPRfV=X&|4S6r2^wQtW6;&O*NtCvwxotdoleq!3m$c*4)nW3ERjONZ&Y;bHp92T;B<0$h6#1Gto1j3{wTb6R`z~kj7*llT86*}Un*(-(qE{)8`Ry+&vD|HIKfjqqB2_T!BB-}lSg4{#ztOM-fp5^_PNq_(hm0he*S}9&4ju7Rt5EDgx0_BmsarGXgr`EEf7V`%!w*qf+Jy<A5v=L(I{}m#jE?6<JLuhc}8jG{sTv;%p^8{}D9xre#)eJJ4I;FMMsB*!8lM(C}Fv}=-+G^8{N#qalSoC^>Or<%4%a|df(P1k|vlRL&6k)B7x7e72Ak7L9i)YVDJ|@xZJwHF9w9t||dE0zZ%{GHo?h$2MnIET3Yj^{ip6{e5NDyus(m=_ihMS@jytsp6RfE~D+i%T0s?iJpbHMOQ%Vk`PYOrR2eO=^DIHGNI;$j?fK-eu$+1Yl@v>W?mNn;)Rlz?N1RyTp&?_Pt7vE?`fTV&NNu}+XbVo0E1c5jkUprHP{<4mxv#bQeFGGa~&OZUKg+u5Vbf92cgpHp4=><TyZ{>Yn9K#8L=iNCsd#CDaScs*#9z%C(F)Q@YlrcS~K_&Lwu;OCUFg`X=5$S+X<4Ix|_n;)+wCtqw{ANltq9Z(#cFe6%_R8IpjXjogyq(l`7HE`>PF@`l77_aIJVFQ)k12g~nWf-8RF+6#9TX+*PuGakUKM_7|=y`)xVC;h@DUNr>9PZSZA8|qyal%~`o-$8@ugKa~N>AN6LAX{8RzW`8>>)WUE-4unNBWLX#j%4ed+H*G@wMoP{s~)7MbT1)KKE>gQw7*ez$D5sfK2R2@S^Sl{)Ii2)<7-ezc{QkMfPN9ltU1A!Ex`>t`ccd)VDMGiF99KOb#geCpQnPi<<>T1qyaQ2Um@235^8fT1f=;LQe{VKkl8lC&%qkggFOq(w_I8cU^<;Y|!MrJa_`Eg=}tpqI#00AaBZd`-=G{TD++AIFjkY)6VzJq8Tgxv5K#?7T6dM<`r9b@^X8`mNB3!o;R;~dni_#>V7AB+#Q`*r1Q=7phrNh0W#nMnUb0;jTqQLR&~LGLoE8vw#w3T;0CQPmM3<&o|-uIaRRRTvSN@A-<T-bS%;4k>n0^5AhbV9%P%&h>i4=4oJxmyzcY^w63Bi=NF8-V&jxxBNrF(c%|v8!a)MZ(fg%F)IZ8gd#r=ooO@>pb%xd*t$UYVa$}$5H4uP@)qTaQ0LADwYO?nE-0iFz&Dv{Z&Ae5&So=eq<RX%3L|E11e*X|n$sp#`jFo{#cU!@b#vl~)j_Gw;YemiCFE%`$asDzP8sciA-pIz^bnOPhHA0rF0vz$sn38L`A+D4dHi-;*_`utDjjy@cg6yk4sz95qQ+rpEYid+eY5y6*iC&_mWAZUT}LB;Dusi8F6@!R%Y$#Eg6K9hd8+83zK4gka5_&A887o*QMK5~dx@rB;d5#=Ap3%`JW0lzK>*oEy^dZmQD#S8m`{6f7Az%YRd1naj02Oh(>vx9zfmho<@HK9)}3~`Yd9aNcw{(M{nJ1`UU>6LG|(@IB?QWRv>S4m;(t!;rrE_+QIVo%vseBq|x8p$nMzD)}19i#t*BxWJ|`FkL+g&za7+l+ickL00;cSO_aFw7rf(;FB}r-c7(Zo4oC!=9ch-E}}4_3cZ0fu=zmRI9@yh^kPC`O}%DRMn{p=vOmr>emq-w2Sh#jd~2k#>OJwo@VI;txLV0Gj>H8F-8d0jvAL3hzL18HI8dT(nC7T0Lb<MJ<|mbb~Y3{Nb!i_n>soNWh@T=+a)R=`w~|SB=}oTUl_@3v@7@J8pw0Pt30Hyfj<9C9H{%H1yP1}8#|wfA=RGaiVx?!{z*cj!cn@T-xbg+x2J5cv3kVx%Oxa^EiS@74hI&Az(`xjQK-SdzximTB-P1MFjA7*k7zP>%?9Lc0O9p-z-<7~Sd&}~)yi0>LK$~ec?M@CUr1Bnn$PbAZu?b(KeZ0>Sitxo_kCbVIfpI;K)U~t`@m>O^%8tcK*V_8cN|1~(@rCZ7x9Om*4z4^`JYAqha0+Q$2r(^+VEBzt*YryA9wedTpZlx4_OTPtvN!<^oFGLnaVtMz-8*6Lx}zH5n|mr)y_QW6TlU3ws8q=4whnB`yhY<y`D`GOboxO@UMF8pOc6$jH>t&67L(aSbFt&7I}CwRykA(cfE2?z~Eb+@oe=YJVfMn>2P)S<|Gpv=^q84t`y`Nd9)><(N`pUDo9U$Fr<PPKk6Fgyq~vEwi}+;3IklfZ%e-%4SX!td`H?Gxv8crzINCg<N6`xgBsy+Aku-|@?-qQur)RMmzC65o(97+dI>Set-Uzb(0Y864`c+LT+oyVouBjM7x`}`PUq>r<xk7_w;(0UTwW98i*^tfjL}?rpYV{-N#t}o9eQrlFvr`h%4l;ODT+5KJ~Xwl+r=%5yphyG0&z8vT#+lFCsfMX0f#A_=Pd{`P@K0g%qZ0dz^3X4#~UNvaqvL);8hvOWM5JZXz1m&3by<_vBkgrE<#dTs5=rrmJ<YA{&Y9XWA`SHQ03-s7c1=C+Rd1Mk~*w>>~p&+c_OD@xa>2*4%h%34_*(pb*Wh1JdiS}7pp5u7gkKJcbV*&3DyuaVljoO+EdEBlm?6)eFc|;*c#Z0M_U?OvFq?#wsads%)>==(TRA1sYT>vWQ(X}&nG6T{~%JCHIu%fIYhsPB53vGS>E*wP>*0FN@yq=Q<38UyUAjSu+50Cc}#22O5LN4FKPjG1&C;^L*&#ARI0%thHlMmvXt`>%Cu=Hcp7;-KH-q|IVS;BNz328ViqE5Rm0{`l|slQ_K_Q6n$CV62bt_r2ULc{Ux=IR6<0HH>94^n8U0=(DdP42!3^sd%QP!)p$Te6FtoGsCI4s;32jfWmqL0<wtsr!!UH0fA0Z+(pR^bF7-hHAY|8hc;?t|jvz=&51E?v?e{UuqerCtWE|~KJqrn|kx1iUc!bVL8qj~s`PWot<2Ym{;INNOhMJr9_?xCxoVlv@5UHJRRlp%Lp7|BI0$8sm%F+?31C9=Gra<_zu3qjYjLl7*I<BesmBldunnWTji1tvx+q*ng{dTC_vn66ph>-rnS=79a|IoNlWL8|#e`klOI<#GliK0>pf3<aSM<P%Wi&-O{TnJI4?4Hv{F%f1$Dr~|4#Q8qvTONi6~JjXBCUG}%wF92BMy(embePO>vmI1HifGcd|!I7$}a?4|oz1wy|yOc7elv3oEJNu#A1?m5X*M|^U15yJw0}l@BQf`IT=k(epu3X}z$?}aXk%~+2He@1AM-8)yO!~9^4l?8Pc2#@jA|Y)9iBY3=Bm}178tN#Ye-bqtghy-}Z4wlT-blr|gCc0s|9XM|sw$W4r@FA$_gC8eDS8h1dJ~`4RqtIT0yPeUMM1=9_GZpjQY$GTVd=fNSh`?BJjH9G-z$8)#S~WSw-x+m7XR3SrGApusoSmJ;<0{vF^wEEJa)Z*Pijw9XV|9N&KqNHvvoTmM?OJ`OV~|*J>Oke6-2~B|LU{DcD4|e3DjhoxNj6iwJwN30cA&+_FOp>sT)i}2AF{Y25Jknh2BnEyMBIc*Pp+JzNOvuCrO|2n3165kNN(`jOU7_H}x~X%jzh&IQ5*m2E&CRn*j<DsKNy&Tjf2vY03<`VDwP1`HdiuY)W~m6at7B)**8UeERC3MWQZuK}4bax1iVeI$aCWR4ipZi=xparD9D~a5~~>B1Mzips9#B6**C%QAR3+Y1nO;Fl%628fhL&t>Jde{?SyJh&Y-=sc6$fYgweKuEr)gF>-z%U(J(+&jRAn%-58;=s>myA0O?bcu)i*%P=29Q3U-y>mOu~p-E9nccfJAJ<8V^e5qZOi&K#mkAsK0Yh&sRTA9zu%*6BlIS&(ct;TGy*fyB9c|;8-D;(Yk3?c=D1|ge+1`#1*gINEb#?OzJCMfkLGn=Sf24G<|ko@d5^M7u<O#dnLr}MJDK!u&nU8YOg_ueWxFd+$9(Rx*Xe5z4i<pXWFe{I+OcHs6)LA+cX&a~NP=XpKI&af_#jI=r0FzA6{BZkYP+Q7RF&bFah*Xw^Qdb%YK3=pztAAFDlwDC5yeQ`5=bqzj*+UmYBH(#d^E-TxOR)$&|QudDdleX90sr#<}bGzm1vuHU$fL4#*LmO0g=<2=@=64)i=uO|-xhwy=&f+Md7FXsR>udPFEZK3I4myC&SMT3f$2;<;eaQJ89SEa|M3|+-gfcQKoe^0X85d9ngh_yj8pj5@5Tl7F*G55;{*|Tf=Vje0GAbfXBv&_7K)ot1G~7aiCSuUDtT?jZq(-B$sJLbkX~n{UMK+7bL#_*vMJ6VyG9nv1<O2go^uUm@U;)gmly*8)1_~$!nhpys1UamZ1eUN58L<r!kpa6H9oU0}2oDq!Za}K022Pr6+nuO$=(a1Jysso*N&U*&t<smKiosL-s!EwR>*(?_wU3&XCAVDdw9Vhr>+E#Pw>?#ka+B*o2>aW2M3pq!uvLxrelvA!r)8_bppSLIeYYR8K+lj#NpdVXn?>wAlQHqsS)@!eko`U}QVbeA4ZZ<HgXPlsVqoI)iCHaI!=QjbFdGaM7BCVcVsQZj!=4BcAwWqGqsH`DPoK8YAs23|!=nt4cJyQ>5~C$X#86O)B2XoIk^#a*9B4(Gii)*1@<4>)b>x<c5gm_@R6Zg)E<dKnY~G91j>xJGN25@4P@12NnNjm-I<s5s%-g<#y58NbO|Rb{>(XykZinx-lY4pJW9+g4*7~H=htz|jcm1|O0)6KZ&@XG|k2C%1v2^VQ+?~G*n2U{yW^?WWH?7YxYGeDM){?8|_3Y`+^`{><rq6Qzo`mXWF@+#|IPG(@W-Lr_;C&SXFPgncUH99qT$?67ZAauG_ukDmzq&r!tEy<0Cwx|8uUlg^m=hx5om(mJY7i?c_?X6P4dd-up21zJk4#3!@(jf~rWp#=Nvqn^)%IX?sWRv2Rmgx{zav*fJHUmfDW+T*e70JG*BoS!-}9^A6gIXZk|zuDpLO+5$DYUP8e`|2fvr1}c~y-4b)UFkk?hUdHfykGbsF~|0dYhT2NZQPS@7UwdR$3JzBh<N&fp+(WwyMUPUp$)`_{`S{%U!!F_{U@wK6H^SJl&x6_)ifXjkJ))8RUiklny63VC4yCNlw9M9At1wPvpDp@!aT2KB!?>WIsArVAPOW0swqcKV=ALs8-ZgzTtQIBP49?eg}lYDELrqHs)XBFfrKa6q}Sfhe08!Nev~IFho-iRsnX+kB^0P3bdBINDDKqt)5TD=SBC3c)IDhyy`J5G<v2^SGRR&8;f@Ndlz_M-Q{z9pG8p4#57c#G88^HFGnt>Lu56gn`AcIR=*F*A&{zW1|Wuav+AaqO~fVjXr94XswqSj{+$uekmyWZR6=3Wj&7+jZ1T9X1&er8a#Mw2^(_l$ARAdtGOBkZkrioxf(X(=L%bsAF)CKAT+XQ+H%+IfwRePqu#biT*<F=I^YBI99rJKWpdqp@vNhB@7Mp>VrCATcJDLtm%W1Za@hkh#PR5QXnpjaswAs`qh@Anr+xcw9sjOBYtD1FFJZDi)G^3ZS+>XNp1O$FD=cT*06DCVCPTVe-MD7!?2itKp|UZG#!+{<|22cpokoj0@3?0Y4@f^vPr3FcljiE6GxLO3*W24&(y6<(AMZ*M$@J6X$!pF|vXhDON~+#XCUC-!n<ppz{x_Cz)$YsEgH!wIJ;|FM|2wUGli`aUlf+F>gOj24Kqye4Kw)iQOqPlS!h;789z>eJeFC8&2E+q`Ad3jXgC`+8z&MEc6Lf-QiY%76EDRgVf;0?7BqkP#3q$J&mT0joh~;95s{^5+F#+;Gg$WWdJ$2{%PTTggMu_U+L6T_9Kw<KDJRE49cuTJjUzfG?{2D7Fx~~co{zDd#LJg6FEF#APLOmY%!b&;PY_yYiU)RTvalFfzwI#QYrKOZB$ksn*Z}GARhYXUi>$?o9L>{YD9#eizOFL_hgd1q{tGBEBSd%yVmbl~@^nG~d64tS{U_nud4;hS(Yf80Mjn!>6>3-G!`ug`->U>^FUi#nV$)l#9Ow;qXz5OI-X=;;o?AfWL?!1&-!$8W+gt#wGc6AhQ5~nFau{_%KB8Ld)GLI5XpM;%(R_FZOT{10WzWOF#HD$cEcPo=ha=u~pZIqKpR<)ww1oe4mulKCGGzV7aGzA^&rra7P_tVHoE>ToJrtHm{8AzpS;r_ZR>&c&9&ut}-HD9mJL)W<aDYjjen!>wvwE{u_Iq37<)mieQg{)iR_nwp+GINmIazk&4ANlRv+uU1eyV{NTIZC!15M=LC_4!uH2OIQ$zU#G{vQtTd8IeO|Qhf>kN}GV&M+}|{wCwe(G;S~#WXRBF?fW!hjd)$N7bh%7TX-OJc5hF$Z0kO8{g!Im%j#|&<CeORXyG-tIh95Hz<P&~6Nq-2Ucds0@vR@n8YdH+*u6a?N{(IiEct7c-^(#w5!d(n(RB6q-Kq<a2p}snnRf*)gQ-{&Lm^%!EEWa<6?i&}R~0-LmkUJ%E)a-sC1SyV2|ylV^^mcxb|i3SnYdgPg8?U~0!@%HLF3^e-$F^SEU;+FPX5Nu^JqL)1V&`=z#=l9$Hj^<Q(<jHq6d&hmrJaWF#=DF2rAD*i7+v-p)nylA~M&LF=NIjsQ?gQ!Gi3Ft_c_>S`m!pi9B>;g7_NaV%8TUT~2&N)<ukJ(SWT7W)XR`<sOP^U6A5~ft=YxG%k;rF=J-zSPSy3h!vrLK;mUmVL3ciMl`Z|z=2#qsYC#P2oVzjj07wxK_2-`zySzy0RxFKg0(W@yOD`8SEP~^Sbzf@@Q4Z~padu&^GLuz1RD<rP@n;Efd)p!>cq;5AZ0F?%&Nq=G7$kZSe@wbOvH(_09mY}(YaWS4Ma3(Ftx@J!hr%b5C92?hl&6TmhrYUdDC;{hg4NbsFvVsX<Kikx%(|u?!k>XX6c${FIz{uyT97*IpM?h)l06mt+V@m%lxm5rS4}P=}Y{bnObRGt2)J1dwch>>yLGJS5$*8K_S=u)vxWVJE2-*_wU9{Bc(j~;@`K`F4Pmk9uKhK&W!(~3IK>ufpzyi-Yzjt+TNpN*6ywSa~2HHj~DWQWI{<cgv?bs`30Au#<`~VzpV^nk9XGpEa7ARe4+QE%j>GCXHj=Vq(Pz0hdN4imYa<W2Pz|&QmGLR?O!sf9OceZCGj@hWl8aF-Q=rnQ>Q2Gp|g530s0HM)m6P+V+TE-e&58khL(G+N+r)FJ?}DijCCXD`xp)-MoU3d7PD;nrWU)ZT0eUKtyIBkqL}&##m_58!=nZv+Ne2*Acq<RXrm~CR@DL297G;YH8r8A5VAo?br5wy98O1FtJ_9HIoFw5q9CHmGu<dsQp?_c{r%707q+&(N{-h(_xj&8e|4>qu1n;RDmhSc=c^VWYmIc)3q=W44z!_2G!BPEO%(Tg#a6w{xo`WC+|~CObk6yz)Bkt3tt053{W5DFKWE=f_x;zywPGE6|I8VLEI~zvWBWk5tvySl4P~F?C6nj0ZEJV*o4nC?>$-c#_)#@Y=him&rnkEb+56?X>oM;;dr&1r&}b#Cllk$=jj20hH+jq;Rdu<1ALqJ%jN+*WtYj8Ex}pJsBmv`402mUGjU)nzK%U5H6motoZ8bk=vTZ(d1plLfhV(x!0hGT~fo@m$0<88T$2{2b(~6Qv5AJ#JF{}U}nIy<K61vbHqp>F!Ks*6Yjw^rMhm4zNj;1`x?6#sOin`pFISTDdc6g_p=A4=ISJ$^{Yfm%}_}_!2DAtq$@6PKW2DVY$*Wd*VymmDq)&RJ^z=j?y)_|p9ud6fRR{Dp<)wTcB$gFBOIt`Oab}udxA993F2xoH@9eF#QekWOi_LmSwQM*+);XcS&@&pc~Z8f<++u9~OFH?mb5NWzvBf`v)rYXv$+|i)B28R2o`b+Yj-%Y4`%~vdeis4KU*>ZezZr}uD^I;yM`4PjE`ic2=?*B3|N73sl4zkKfB?1K683LiT^}dG#l|*pFVp2PcZRSgE73zmzyn$cn`{YD>;aQms4-TG?$?K2k>Z?Yuu>j^_4$?B9{S(LcRhZ{_%g<2>rpDIK;+PpfD30dBp_o`?#VDT!aRT?<VwCHE`(H)2WQ&Q4dW9PlW=Mwc$ujg|h$VvPCeNbX0iGQk6n0JT;{*$pQ$Icg=k{4jdl0=9TKh^1jLeqBsj_Re=CNDr3o-Tlq5Y&AWcS^(^PD@=4u2!3(<~g@Oi5%Q7a#r^YnpjKXO)^^zn$mm05=YdFt{<0?@~{V8$u$m$>SP;X4SaFVhT3gN-OSEV>EF$2(DJEB+({y2AlQ_SWTuZnMrg;T5I$&bR?qxDyftNJ&ad9C09Hdt&O$;@6L}qnXG?#v&RtJe$00A3dMu4#7)TUkwDJBm||C`-13}T$$8&1A+<VbizId2$K6xd0KkD!2^V~uU7slUzN3)#>?p5CPbeI))Dt{ciQ=QTy!K}vWZE`H#^UKyi;-aTo#oK?FFIhf>aT*MCwS4n=U6iYJ3H2A1yV8^yIP;6N^N||`LFT@67sQTK(j~9td!0IqCJIpTl+7__s`9HAavLpx!Y!eF+7faU;lx;Y&)|2VvnKccwtP{JnJkr&&bNA?;XA58$G>IwPvXJX+r)qQ4nST{rov0?_?Q!ZNA{*m7?c3z{(Af#TV`%T*GMfChZjKtq!Xeq-^E0SifSJ>n6UvLLHe==(R&jA@Vhjk^ow(YJHQ3Nn%E2JJ%ay+wq?bei30{lPx{mh1YZzZ=J@@>E}^rogxNwDd);~#VEp~L|isINAv$5UnrvMC%(u4HXl*`na{A?uY(j#_$)eE(CzM=Qa-5%JWPAxx3ev%d6oFTG0L-A);^uUu?n>=T3B}WPo5A}>=BW(ipIczwgm7D=wN)(9L528@CW@5a{*!`vD@&=^!NdfZdIil`npDfoC7!>C*TGsItoJfXG1|(o9<?hF;4S=;`Cc7@|JXjCGU>G^I&I0J3LM!*1|381NKL;j`gKr!8(ukfmt^@j>L%#?rNjYMvMk->HtE6{{?dURba(0JEr!3BLJq}_9o^d0puOm?X+a+hIq&@G<R;8o65n>MgEs&a<b-!T1-IWrSG4!8$QwC1O=X)V@&PPx(yTwYWi=SZ6uhlvQ={$lX-?i2Im=ZVjv#^{la?UX;?|wq>ITf)skpvhpWWRQ_FzPBI{UG*5e->MZfL5=wK|et{WE2WKTE-6JYGqQwL%zvZkfhkPLzQN5Jr(c+wvHf-;0+kGer=I*KMbmktN(P3O<XVosM4UDA@@5v@HlCYv@+3J(3M2bAu39?7e((yf_4r081+tupY~beJ<fg{(PJc)5bg-9zXZ-R&jGsGaxToPI(hu@=?2*)WPP9*YNQEcAuzhqo=-uzwQ#WeW&jmVYL)9rRcxxI#r-v$byHh%u1b5cZ*N4bryN?eMil+>g3F2-!5*x-%W=z>nU4K(Gl<-l@S1mUd%u4GHDTCqjMOgNnE!V5xO&ZW*L=$SjjoC;Z4sfj!;OkTfE&*tn2g2<8HpLghT1z}LP4>FD1fQylhKm6jv<4+OWRH`q9U;>9lADrd)b%OIVUzK`h7>{Rx>P^B;4B8i5YjO=@Lu;N$&IRONS{CRMCNPcEX-@M7@eki6Yi|YQ8z&`#R7)#x#4tpa}98!i-O_VRjWDaJ{cG6v|m7QNiI{0B$a=9Zp76m_d5S!Rc`uQ_NKXVV(l*XC*A^Qj`FDO~>7O&wsW%G23uB9TOs=eJ?Mz&#4n+}4}yCxbk@8dpL#&3e1xV3bp${$gRd@ICLQ5Zd%d4*;tsrA*@W`x0D=MuO~Z&Vpmv)v&oszTweis1PSW36vgRV)sR@EMZOa<Ig)RK2`ZrsTjA3@=4h(N&CQx<rr;pqd1C)I<6V8>#9_=bl8kN7f?5OvUY`&QZ@NT#5t`&CJZ?L{_LH1#iTREhmVqgq^FdPL|N#g?k^(ew?+ViT|`J=82J2B`!Z~mDm8=u}I_<=%|LMPap+^EJ(}fTS*fN2I%7pLn~%2l>2ZVVLA#))KPDZv7=gzEOkLzfPEEUdla~%HD(C4P%r2Ldw_3=C^EO4JobWI#~wyTUrIZy!Nc5ArByEA+)|i^eCEZOFkI?uNc@muTTRqK$FAsNyWY9P-RW|a3puJZa1KhWsX1gA=4Xq5p8(~7qin7`H8~kK+y}6aFt8;%Hk`YZ5M+awryPSn#aC83jc)~ZaqqYsRsCgqoXc^BL4^7Kf&ZO6c#YPVKOg+G>xDK4oo6PZ>`cI~WF5&#LT6`MIkEJ&Cc7(g)-Q4_bqeT#rJDhH!v<YAl;P$RuFY$XnM{#+g7W{M3{5rR8DTV;kNDlh*_+SI9J)VeLNbalRb_JRXs{D)s6sYQfkRprTd_<udF*q{|HR);mkxwaa&cE{yNLqYERjaeT0Yu1k@a;UfhFn`f*<i+L;oPHRjsOEvwoS~p2W<@BctI4k&peEb$+oybbjOjU=g9}WVi)kPh{k0m4Aaw77-8mw05l>C2o6eNFaZI`UQ8eKybYocw4biTpZ4D((bwl)$8GV%~16r=r|utjFgsNJ!4?vZFN@75R-VzIdLA<Mt7~`l`4RYp;*0jy|63(_L37;qC>L~h(>UCAS)8A#Ep7Je=f@@{3F<CwS^;uaC9zhZ{#(UrC)0xR~O%6GpJBr1gA;<!2KGUwAjGyKMpzgTnPhEu0(l;p}(QgGK+OLQ$5%)uX2r(I#&CU)CeQEMjYB1=RZ4{{nIk`T~(^K!IIlx1?Q?Ln4m((gU~6oq40TrzLE?>sZu}D3KvtO<)5@Q+imu9^rkJS)Ms$bo^K^xt_Ato3K*6U?6e=gzLe}{_$g<hTOG&%_EN2d*$m+{OHc_ifJj-TJV$@T<7RmUYlbbI&O+b2p>M`iq89x-fTBm4!yV)TzAn{X7xNFQ>swZAY{><>3V)xkk6!V`q3F%EE-6BK5({s_3B62D=yaj2cMHKXX14ge<jI$W!{am;?OzWlF5F?)paskJ%J7OdJpa*O<1ThoDzvUO0Gj3;kwgA?8VCV&kUOCDN~tDD=NRynczqad{x@hnyA!Iz*1)AZVZ^DT^ODDVUC0R8jc(tHonsV+V;oKQOZ=k4`ivPo?W`gWcdLyoh3cJ90^0UFx{YxVufxf-Ci`%2{^&ZrJ|NPSRqB`2+vt;ay;z$R_N&NG&=t};q0?9&VnTp<o>^d)#Ub7th-lq1=jt6;wGi7f1MxHc7|Jf$=7Zu=Q<M?tb`634#SAUIXS|vkRRUVD4GSyhcdgGnj&sF(<ZxxhT|`3kokR{1k*Fmf9;6${yV*}JALU7}&uziuG$8i9DCd0LwxQ{8F)l|H_F9-uJkBSY);NzuyrSbuJ@z4=?Q0Ky#z=U%ODWoHo6}G$6w2iafl^=}o!|rs0XSXtqR=8j3WIXhjSUqSv8TYjvhjB19`WfeNwD|G39YGe04+L<{4LQqn!JqN_2Z}#%*@6-_^iFeae{*r7t)i!^m}lu0|{xqK^Wqx@6bVOF;`_m&1kmH<;j4ehRV9rwG<q}r*M@xAZv0@bEUIXgso|oTx2w#U_ooB?UaJGd4H17a11XP(gK8kI-Whl7ti89DC1nIIc|h}cQ1R3d29TF50Y>ysA+VXqQg!5s3jH(pKxHYXWSTWYk{^QcNw&nHj|WjMRNq6fB+qI^yr#j;jn-NDlrb&&b3D+Uxiw`Y_jq}XvS2qp97%v!vD~~{V>n)+F@iYVtJyM03S^HsD!~w#c{`Q>qBOOZGY)4-O}#IZ4a~oil~l`L^j|jk*%R_!zPjoQpMl*q*p9!7a9HwJ1{pl^-wy)M);-5J<j%X@XfJ?+0UbwLc3zht9ujqpFXW?k{72>#Hgzt8i4xPyZZU3H+_R-Q-`CPU0`SqG<Du@>PB76GS6@0egsVY@zD2Q2J8VAWo9H(ChS1<mCsvOOXK`*b^=BEz9hVw;oexd<k78l2N*_eQrr;)!4Ram*A&X%o}TBmh}Y#n=3NqJ9k!f2kamO!Nl5c_%GLM=EI{PJ8x=Urd6DvL(AZ0s!K#I+Rn}?3<pOXOz`Q8<cs~pU8vD+Y=b!ZX(8;srHw?p2fkU6J6%3h^SzW~`ziM(iT2vU{Yha>-z1-1SAR3UGQ0f&Ph^R|ccT%@u_#|i*fC%H5-0Q_2P(XzbI*>e4VGC3-a!ogN(1)9vJ*_!%ezKYp;^B6wlQX!MB6>0TYf!{!W_DSz`&P7toIzgSq`oeoKVy<`VJ(KtILd~&pyZcuht9YUJJQqA&yfJbv9)Nb26BXT*t@z!Rv+xo6?{bOeFE(;8I8y)dT&o!ax)!4iSdX@M(hHb-+_{+<lgAofdmp!>^>W0Xq!T&|MLQrZpE1iI{J8=&Zsb>h~t^R(=SdrL)so)_0J_RB2Y`u9viO4_Xr7PEb`wFgO>)Tf|U?ZGAtDV7|~#a^1=P3jC99~a!#%?6!t?nkM9d$8(7-rl7S5fQ;JT!+fRgJnB)LoGbz<Q{RD)oS-Th+d|)6L{t-v8foThhsvUYS1iVL;_RUeQ<Bon3d{QXhwvbJqZg{NRpXs`EzxS!^fFecYAAJOUgE-zV`BCjh_3{c?wy6Ozn$s&>np!c<#;)yFZS=;SUq#0IMd!8lkLA`{q3p_pn>2?Z{zwsCb}sG@eS!!Mh_&;vL5_qPmzxF3BGMFy_a+(iuuSM^42LE0lUZ}j_MPO9oavYjgRdvv3{IlT;u>~;Htvh)?SMEF$9kv9<ZI{yKg%pv(IucU9h4-y7ZHSU?ug@iaHM&4zZP=8_*b1T8!3&<-G-O?|1=@Z9lLN|_#+N#MbKuSg~_3_GNlgGRa>9oPU*b`A{g}PZesnRHkbYwxpQvPuvBG1{nb_8UqJ#o8{AUq;;GJ&nP{ibL+|Nh9Gj)`DxvEf#f7fYI}Pnzn6Pq%g_;_4ST2#fCZB6Xfc`q3MX$?qE5fyWqCXeTczRbc61il>dkyGy=HWRW`I1hPSWWfMX#*k!_Vkur+k39roRxTF<ZSqJU&l~1&x$k*FzC`V(n@wQV#`L#p4$HiRxg81ts?I4#Bl&TmAH*ui9)7v3oY{`0m@3Jy+UUEfbfg|x?}NF(9<u;{mWnmw<FHw>=YNLh23`))D&+EyEg)~m}zggrDwuhpOluR8!r7q#KY5~5+sv+_~Fw+0fvKIDK?WzuAe<k2xCIS8t`k-03qRDond`B_x3H}c@4JXN;Y-xk=78mfQXeury<gJv(qLlE}V-}R_H|CUrb5Ev3>r27uYVCrv}I@cxNH0{0J;4+d6`7I1%uxZRL$Fz4!PDbY+BYK*J;>3SCaR7BM}TqsNgLTNAAsf;ng^<&ygDtgB1<Q|94j_{!3p9+tYly#VQ>X$^J*QmY|IOX(#>XEdOTOXW+gSYJD~wo~tnqkN^i-_T(Puk3GHhwQFf&4J?_2PYI43%0p{*II?Ta4}F}pPwd3)OQ*?&?3#SP;oLhNw)K;`l4QvP>BgLn3)?VLWNG@jzEfk_Hl1Y=A$bE=yF<l(wh(*WQ9aQ+EJ^`!z~BN9Mh)Q50Mm^DCm<>N{LFFD?pBgzQ44I%vvB6W2%v!3Vn$w|HY7tM}I#JHF1M8Z47ik48;&pWNTQJ9BA>8t66}kAF4f@P?0NZchE*u?VfZL){4rJgQ7lQNJKGB?Qu<%jS_3fCT=PJe{L1cy2v%rgt{E!T}k{8Tk}2<YyXZ^H;XlzeyqoC_2EGxgqYUC5WM0E7@K!Vnk$(YB<>zxHcT~SfmTm=NKmkp#clL^xIqgE-vOw=i;brV<PPJDvi}tneJZCVX@I6@fKFTFy=63+b~$U@pk9#Z^gR+ImS=+BHegH|bg@A4rh43YpyqTO8B73v!nlwW(B9dPaA?t2pIKqkVbj_ixYyk<q`>Gkev12UuFX3F-hHZH2n@nnkLoBlr~6#wRSsFrW3i7E|Kg^Asl7YBJDsA8!wYk6uTLMxFSBU76;~v~MQFKHeOjMuO&!27)ZMmT6WcG_sN9wN_7Z0t0&qgG5_#)kq+Nj*^hdzkakm@XBV%`6Ja`*9pX^P3m8%6=^sgM?fw?<+qaG2=W0_ly(B8{5U2fpI-yMY#2*e8x7VgS6YCAZHl-lNA^>Evbf*~Sq+*f{)iCP|b@>}%NUe1zXI1wFZ^uXFisg<55UEr~{z0J2mjpH7sueRGId1q2VTfEv1E<;3mTH6F^ijjSw_~vcc)5rR=Q8;mdp#|~tYMUllJ<SsL1!rLki+^U5Xu(PnqREUH-^bUoUaX(0aikoh%-+4+HiuPP&7jH2q0Z!J%<Geb@o{#!_LNT=y~?|5k{2X`Rh1scc5tl6X}`zHX&p_xhqJr1R(`fv+TO-rIq~nm!6wb0ZP91^PphV(!L+!?W1Y6Ci<kL4eL$L>h|nFeI0KuH&6T56Xa+lO@0BP>9pJ?%6pg>nIQ=f)^U*dmNOH2U1F$rq(EBgHOpqAn{<2J`h=3H^cq)9a8Ygm}HeoF`7<f=dNFUI|xbLizqFfexx#tBq$iQIZys^@Ln6=pL3L|JX7R7;HtqdMERMpj=Sr)>7-&#q^2^5u{-gead^RaH9_PXC$TH&{|;SoH;&2ViEd9&@@+b51ifrPqJL@^q1Mooanyn!sOiPsfrEac<-7o<MXO3$@+>q*+0*1rEs0F0$|I2rs4d45n&LuiK}AGim=vca|;x9b!3*y(P>L~}|Ndr(vJsB=f(c!#>NmlVg_PfaQLu?}jEU6#!HW}_gm9hj^#u|igdh2XXR#t}9}BXe(*Yy7cB?1F;p?voLy#h8McTgWVl&#5qF$y^9uucIWp8lHtqnH_sSo#+gMcFT0NR{qoS|5|Rxp@31e{Vd(GV~mg9v}jiq#c^vO7q*BVY)AkubCr}A^%&)Yg1goORJd!RDb?lHHvCC0Hoa)mN^7hIui*?DHZ#o^{9C5y?sG*o{dvBd%V+rRw4-(F*ZM0>SrsxTI3a(jxZ#3qOuMoWN6IZLh=1-p>PR3e5rrwtuqYNE^1dRL1p?9PBo56IkYibi->i-M!PM0h*uq)RP^oRpPNVxH7L&2jxqjT%ixKOYdty`6u)tN<bt6pYLap%1k^R(XGfo82oJBu+?pkX_%a{hOOa@!G6i+Vtmlo2A!7+zbQ_L;&p#-MHK7WAVw*uk+o&Za3&RZ*Gh$c=jWHoAjv+LntiWbH^`qp8wa^1kc#=B!x&d`2eg_#!FM^kfox%UF-x08Mbd1p)E&VuSUp$b1ohvuTQ2|={wo?mTG8Y#*(RV!B6R0>gm$;i7(La3$jdwcQM=IINR&$<TZah#XZwyQwD=DCC3y=f{!FP-Y`Pqz=|nqFl%xSg~R_{=a?2p<Px0l|M%(L{E3o)+#TeYGG`Y~8kd{lrvZH&kiD0s?pBkCZo;3smq|p7apH`P<rYkv=p1&`Hc~;j(7e0l=8jkxo29urmd?6{-R?n<P)nLM#@>=ScMYcmR^Cgu#X4Y%QoDXj0REzv|<!foN-i8?;g1;E!cAGMl?Hy-CFe!T|g(+1kUQ8kzk8ex3mFH;UB;%7@7S8g9K}o8fZOK+>qd`hB(uq<*Vt?T*!9pr4%?pv%)PaxUn!$+~YsVLlj{kC5K`d*nPgH`JmSY2<9CU6<?!cG0dr0}$<D!8ZK@S}}WX-ngZO3!J@N!oAYfZ)qW~W?8SLhYs@?StkI3VFr8Y{;}M~#%9`f`=sdFJorVb>-C^Lg)HL#I+>q~V^@TW@i^&^;fJ?d(N*)N;#$cC0A{`MpRp;;B*tG%&a6kHe1Ep>S$~XT!2a#T;ZrQV<0}`e^U}MD2<SeXy;KlE<!|1cf$b^50(JgSzO3;+%c!m|y)_L%_H4q-R25GBU*a>=50YK?BR_*ZTak)CFuVc{L0Z3&cx!O$*^3VY1Inc+Ijr^&de;v+dL{w5rVh*o>{P(8rx94spgQ#+5(WqMWaqx97IvNjX#GQs8j;5&X4rJCWtoXB`+%(ga!1yOH^G_&_(T^uaLc<fabVP19r912DQE+^<B6I3T16mfSG$o-SW%ongp!S*fge}kc2k#*ViQF$;>uwhEv$R!nGTo#3XO1`!q=Epmco8NrR42I<T4~C&F~=dqLq3u8&Ap*L2{TG!t0iq2+anBWrhVAB+bnHFdG>aMChB?J0oRk@{p*UHn3h@_Id7bAI>bmnpF622dGcVz#}X~>Y3Pi&o4?Ns~AVP6+YK)56}`Xa~tUIxleG_r+O!0SMGlJj;O8p)g3e-D(72`S1!lu#AwUMvkWa<HMhVO(2TjbfgGX{-}$*8?*~)_&Hj)Bu&Z&U#QB2X1~})17HO+U^Cv$_Lj2atqCifty*xg=;4jv?3t_R0Q?~34Px&J&JpV|7@vLbNZp4TpN|R!1sgCcLqZo#m8<E@IEY-)$f$31yi|3w<AUXlZ+gycFsr*)t?I7?^s9dhQ7xje(hKl_DgmHHmzwm#U8-55UWH^7ATY&;TNgUQB+sirSO432quDxtoiWdfBHbA)clCv)e%h<&~5xD^`E|ze!=EvWlSh|m&GQ{N#@~xT+wobF_+mmy2rF<+Bc7cS;86g}YR4quQE3;Vt;>4C4#aT=p^s&~x8p9;oo{CcZhFHtYLv^5E6c)N5fibBWU=?N#>-yr=<9#qS7Kw;+DvRv!$w^2~Cv)x)&S`xFaG$^HS@#(<_43xhh&sZGJbTA!KbkKVHx;gi7y6H@%uAeG#siNxufxaOuU=i{1t;6D(h}KVL1Yy!u&GX7tmlU@u6&UP74-31=ye2DFQLy*%Y>j)+dW{W2dNKIefilPoOSOl<Aa|};R1oG#v1?9k?c%yBwM5Dq}sFkqri#jxt$>q8~nF30Nr37%tsHU-Z5{=!5Eq9Cr1#M-GNg~3>A+|9HLpbN2XF#D<J-_#9%fQcmr%RT;YG-g;%;|NCC%xGmp_raZbi#=>qdt<T5Gq`>=x|^VqXw8IkSXUYe$0a#;Q?F#1guN~TeC%#+Jw+KUKKuIa_G%k<^U%wT4S2Y@59GKwdOf|-=!FmUWizqy=l&}h4<=zLm#uePp=1;(Jr83?6SDNUx&mf0tof7YHdtf%J>w5ud`OM<lR+_s*@XQk$x@cbni6ENO&U`zp5A$yCtr9iqbhQ-5zm*f<fB8>PkT*}m*(NM4T3%|GbTkmu1Usf-asHR4DcHI=ftYG&85BhM@6c{Isz$`1J6|<KaCsk-{DXo+hu?T)Bld^9F(s2?uefOw%weOl5!7|*pVOqOwY3MEe&S%MtBD08vq9?jy%muJ<oiY5?s7lnpcFLo&4-xUEME&guG<DQ;ytMmsoGm`rU4_LJ*An_>|B2^bngM8dq3zyoL^dYO)zkC%C4v*&AD;ddfHW|tfg}f?&++w^mkS|5ZCO88BZiyHY9+@uJK~QVqf-oud2AxTSzrpc_=O;K_JQ)@$p1{cLslDD5Fkka5#~}Ec|bjdC3U9zn(&Z}^RrPh*ncLs=vM#$r-XS7uy}>TCZ6IR-Wd{`)GI0y4&a}CN+J{Em`^A7jic2xky#vVY!ZDDa7P1VK3o1sM-+lx*a$r55JKuViqi<jcq5EM@FM(YhvMf9QH~6w2e>&n?nt7C*3_6I37e-cOlBt12oy@xcDe|P;<S)LLk;)aqA#2u+^rHWkljfhH-x{?uV2;jpyxc-z{VnO&ffKCQ@ICJiMhz~%4xP0SMbvAesLtaVb|O7Fe{EI{~b^PlE3FZkMe|!XuKd-XOOhX=xkLwRkVB_?${Di$F=Qcn12d^lRM^JkKPdT{5x6c%vDgnOQ)%~gr4sYO+i5Qz}uYfaCv0%%E*s!sna%l08gO3S1JxsGRNEMcIKz29KGee&xZN5XdA_s{$bp^f!t$(Mzu|)R;N>aEq;XEWmK}m1*8~2u;J!Z-I+qE9stf_M6$h>0ggW6-GrR0Eoa+7yX~iPlC*lf9MYo{0gkI=m>hIoS1?D2YtGkgQ8o)ZM6GNp5KPO8>m5T`Z7+QO&|hlmhwNZ%A5&mpW4t{``ME)*Vz@~)i*6B#J?CMTm|wpqXC_ey$%e9X6$pb~)8G~Kqz1cn!1iW|04!z$u|=F*uB*QJg5i`Abqtm-FEH8*x3hgl6U>d&#|agWOrTO*?o@Cl95Mi6K)iM1SEn6?*zzmTRq#pmh@P+bC8(yLl4fp5beMl(001!A-F%7|FfDr|D{Hd0ldETq{I)8y)S#Y3x1R`}e7{ITJ=>ACcp%)t?J0>RIlUq*_MI;faaIuUxi-+;DjKA7!YR_NXC9M<a_~LoU)owSOkNH+wlhwMn53A{Wvs>#QiCA46ko|nK|*`gM<vx&+cQ^c;r7si-b``8S=pf(UXmgHGfv>35_vX0he@Q*TBAHYcp9%Nxu`k7WIyC<Zl_UpzD<vB^%}-5Rwx0G_UCGf-zlH@sZ<||D-LYl(o8TAYmIzU<vmNE<>7iYc<>y$dI?kRMD`yHx@RhjnUOTP8nX$1&Ci~gZv?z_PUEz0xVn<jOQ)M~VLq`XW)CNUUU4{{C0ZjoRu^N0=*WHY`AsgZE=RqGB;x*#j$3s|^{Y0dv>cL)dtx0DCMHmi8Y$_%u+t22SRW#B5nNPGU6SDzV+Lug-iq8_Q94&!?`o;8TKO-052Rghc5?0-Uda5HRTB0ZAEkjR5O(O*=^+SyTp|X97F~P2uE+1KAqKQ+U%nzm0<B;pa`m9Y3U>FRZOp6ai^ROvq7TF}n^w*AC_cA%surdb-&;YEnwcm<ky>LA3E`lwcl5k~8C!IC<X5H*hAinQ_@<4Qbd2v-w0gGcfVIxp?0(}yG^D>&Yjx*ue|}{Ks5N8&XU9U4r@X8Uub3ai)~LY0ps!F;lakm_N~<z*#_^Ev9iSyX`2kWl{Dzz=Qu2wP^FvHuo<sY{>ClPgfFuSOK*oJEnLr{-Y0)8JC@D+^iLzg#pbTAAk}Wi4)&ENgz~)W!vM4a1lSQ69HkgQY6n4yLG9MzvgHe;AOg_~_-b9;HkF_j+vl9#=+Ge{Lsn71I_Y|?hpxf(jz$9&+7DZ}9mMb`0&`h}JhAgSDD{tb%!|~|}Lk-~}7wA?sumt)VIf;QPZ021u@K52l_;}3V^J*au7evq?hhj0?M|-a0YEe@&Q96(a%BD%s);C$aKpty4cS=>*cz`+b?uD=jIV8wraZY><tQHMk4&qtM3RlD3u!b&y-s+>c90KbSC;ycjQ=ZlhC<!D63;l>%D5{<V+S97?i3Nx&(#L10-cjrbsFp@G#<Tma<~Z%tDCFV^m&ESNx`i9M`=QqkEgf8<!>bH>`o1M^L$9pfOHPSi*bc+=%CE&<o}prA4czM$#6)-UrlJyGh|PF7s>I91?|K|fC5vp@ZB)#El4CZAG1hk0tRA!GXgRbuaZ`GR6@kEq|4ACEjJlK=H6EuTHWIm!<m;=t7aSO}pITEkY=bEn%7JTA7_Q~P$zY|siH4EuMZF107*MJ=aYLgPrJUE_Ug#b`yELpz90)My80B%=HRK*!6Hw5te270!IlcFp(tvIUP{=(LBBx-`1r?E`1O=UeijC;%N)IiJ1vP3vL40tqpj(uNi)!e}RoAV(l0^AmCj%KuYIZ+K%iX`XKlf4E?RZXG)%`(yT8ih8t=Kj;Bp)hHlDe5Gm~Y4<3Y$Ur9>5x^W5+gIQn1?kamHT482u0KaHdnRS1CS>+f=CW<vvJsKYMmAeg%D>KDZ!Wf6V7nVzs~Yn950T|33j&`~0}%Y$i0ZSv9l8dK9Oq!fcrx6O;s8bUtty?J%||x}lp0I5c}3IuD&nE#&fA?T@62KCssv68HrC(>?S_^CX%c(nPMEg^>ZC8y@QzzTTu(;gqgXST;-0a?N|-u<SBv>vy2G)e4mra=1m>0O0~kB)6zG;qrI%5Ach7eQzO#rq|!mKsYO&3A9pVg%wE~*+qur3rMoIh!Mlc5*0S(Yb%ei&@P*5f9=S{_@f8a&Ta$~+M=i(0>^Kd+t#^ccWIJ@)(C9F`CAulC+kZb6(O)R=dpHmW$`O=>L#F3CuHzzUZk2Dlw`Dd!PudXC0l&J^Xosc*$RsS%1<cv5O4TVIxm5Tpt%t$GFVmk6af9wI!Np+BtX7aLYx+zW}s5s{$hQn%CKw|hRdl{Yga=%Kxr8nrQd%GtsP?ADX=z<7`jPgP#yVHb$0qzP7<+sA<~fR<2Dz{$}7Jr6r_5ptxxc^5o%5pTK@cw>dn7;P~%F{ga1a%Ek=F78^vYf078-XEIVQ2A-RfXO|Q#=S-b;r+Wv@y0~ToEs^}~VW7jvBcR)O$;L0{PWR@6Xabm73Z6oh&3q{vbOA{ODwLSg5d1mE^G$$lrj7%hzAw06s8HDExivp)$%i5z9s|$NHvz9R3Rf(Nd2CRKg!R2!G*&@QJjZ0v>9#IqEtU+7e;X=mLmuT1U%J?%Mu9X5=H%Mc~U8Q6IPm))%WP4-h2=si%&6hAiM~{t1ZI1{E)S0PV!Z3hoI43ODglSlZ7c5gm;Q#Yu7H+WEx39FdQ&lKL{mD;+SCzg;=lql**`HQA?usQ&+UC0I*cYQEjH`;tYoxbISo0l=PQmyDdJ$ny1NXp=i2{{DGs&~~Q-OS;6vS|csg~Y^Ie6`Ta$-9(9O@E5Rn^>(HbEA%Z_T$)VKo!7)iMMfs!T*D#g5T7(bAclJ_#opXvt5y07`=_81JJnmS)}(StK_L&wuzZut!0ZtOogF$i2c-!$WWYlGE@Cre&(IZR)^6sV0{nf?(uK5tk)Y61d_bSLHt?c&PwT!GNHA7c8bIj<H_5Hkmu*K^*YLg0`<;7t?Z153;H#ATa#{AVfrWR2Ape9Z@t5@;8KqAlXD|CZs1AVRmZ~A;ppRAOlYMg*4RsR->mp6v>*Xl+sXP70$(Ufddgh7HhdWKo^PK*Tr(f5oG@T0!+142VuKijqk4fFK|j&pPY~D-gz-%x)}|vkrUUQ_LNMis*5cIxMgt){huwPx@VGrHoMoLi&0Ij%5I#nuY*Myfah(SlA`!KCS^^PR%E!$T1Og!a+F<)@~?Lx@dod}@+R@>Bo)7D1=yH;D3a<MS#)8(APCbCA;mCdJxvv;aQ=~_9>&^fW3D&Pd|zyjR?(sD8psS&4eqX2h_vP25L9zN3~A1>LbCAF6Z8V<6f$)Ds^8dnow5IGAC~r&hC{y5L1h$0s(%R4tpH{`0X>zl%iuN&Pd8>D0a|G7H=1Ya0bZmj?<r9WQ+k_`mmqOLD*jbGhnqSY<H{jZ*dY@QJ)~cJxI$FC1HES;2nMqwNStx830xVd>kth+GRRt!wwr$7a&pRR)V9I$2@4%{ru~<U()V>B5VYdg<6|(LP5|)s^5ETQLpD*pMwVBMPzwY7K%&tk3FZnTUmcROOeZUYc&a4}oFIsnp3(z3AuAnt>ORV4&q{XIx``U3=Thw^G}|0I5qYi9%+O5ppZ#0v4N4}17pirrQW435m2gowK%7&m9|rUe*IdhRkTpb!wVofJK0vy%qR74{ol6HjV^7DcAw>l}&ndP$k^`BwZq20T?Bi_gF0DwK^8P}yM#N{cl*UOL;sv8w;j-j}$R4Zq{+FE2k;q;X`F7=CeKT;=9MG7C>9G^{Tf@IFN*;ZgMABGi&A_gY4zy+AvYga9gb`}OzG(Tb3d4BVPadl5EzG5(^4W9vz?VTfdYc;{9Q(N%AnvFnHUos@!~ns|x-^ICXPA~RJ1(ZQs#FpbaMuTFUE)X$3cZI2BZD6g94LVoSFmC&6hYz&7LEzAj)0p>N%JO34GagtT2+&pVIc4PPspnH_CGG}21o88UgEdTTi&+7hVd<e<;Z_#{c4RVKS$ad{NjdQ!LGJLw3}F;o&o0v{?@vRSj`fe?~cYZcr-LpA_ikWZS?J<iqO+mjO_zxANj2-ZA$vxfI6#1ORcx0&JFV~uGfh0z)JMz9WHtxqx)89OlcKL-y`z)M%J9uxptr3NJDQ})It_EDPU&H+oBA4g#j1|MM<-u`}Z3-8)cT`j%}9JF?IOWiNuk12h|;hk;O;GSzcX#q66308*<A12Ew%{5?~2eIon97VYLZzUZacVJAY;b;CX}uA5YgC-U$`T($+4sqp%H8_)qXB0Wb@GMxiXpj20Jmy@Gc4HkRU6;I{K?b=q{=h65LG$t;E6*cvB?4Gd@iN(wJIFD)8YI`%?6#Hn^LQO(be`dmTTU)I_NMfGG<pXAv>fh<yp{7^X;3T;J<*5`y|Ni#s`Bw%h)R8ZTBwV^vUtH!#XRo-kEf5f37(mMj9P{dt#6a6tO^DffB|CbAfTTL{SNr(2`Qm$rNLzjXmBj!UG4P1toGp_Q885d64e-x5}nXo%X^Qx&cqz6<JfjXpS6IMP{R&Ksse<!`lK9){6DDy1m`yIn<c%9!-_+8ges${Dt@G#$`@Ks7zx14zFZ7f6dp`nm%S>h5hnBe!7K6c!sFQlwgw#G)qLOtBthShC=#eh5pwN|%_BIw88AEuNa<!N{P2G&Xhmxc?en&0+wYXlf3jH&jz|AnMl%Ez+FmEfhoM>RG*1wE10sck5?%<WAL@t(q^*-IBIz>w3J7S$w}=_|GxO|4B!%R+E}-FMkCv+qbp)98=M?-yco7l)>+jk=2(EUr2VbR95xXP*TGspn}09xyKpOhLei4>gi+SIpd=u0hS<$B;mY2*gfzo$C!hF6O}4dGPg_SfEFA**S;MHQ1h<E$9t~X0^bWgNjW<)uBx#m<I-W;W)4Sca`#sGYZ|tU7*Y+j|e3BZvZo}pArB8<yD%wwG!7u4nb*NN(F{|`luS8x?=lHC53;qdcTL~88<rsE2D_&jnZOJu;i;fKw8xfvjKLPmYum*4s1IBlOX1T_AX4s5{FE%gWGbh0WFUuhxc&qCX<!LweJy9W((&<Lh6LP9x@1{249k;^CIQHjm#o2mfTf76bOKjlz_=3A^=g>OLc(CG{d<&(;m7$$e!rW1p9W2HM|y2?mJ)DPW(JeQtQpO84*WqFuV&`v^bQnS@!D_11N9-h!5L2!7XGJP!>vUljz_SJ9^Us1)Ut@DfRSAGnk%19n~Z_NVxvr^kQ#UPeSrd)fpmL?n8SY8U^zgRIPlbL``$9yixh1va~_vRR58vOl^avvCs6KAopxZrcw=?$+5!Ss4Gou66%3NX5P4Me<J2nj%Toa)5tKhFO}|*hSWEfh`rK@?C`YnooD!OFGG)yF4kZij^WDpkJy&@)MuSCDWJ@n%GckWTf;a(&Un3EDK2%mf0f`#xxjp_ItgL9nAz_mA&H^cvArcG;p29YB38LGmT$=`jW+DFLNec#0mae@D7;}IF%H@;W?8hrve?9w4fk^Vuzm(P=Ex%e_T;$<L~Adi{`hCPgB+hsNuaH6z6^hbG<ayU-S(8JH>gV4JQz!STHtYmAuw)WB8vG$;p8xu*<ITB?|T!%Yerwd%k4!5)*-QSM8b?&9bVB@Y&g}@K$)3w5(*-zEo39aZ^ZT@Y%i+Uc4acUzNq9o69#kbJ5Kb+h<L$6bn5xJ?-Cseo!>c4^FDg{VohL&%RA6{5I`@_Iig=`5Wv$tNH+_7h;6&Tw4SYD06O>@4pQ}qA62rcXk;nxp;*#v(C&i`2lxyR8w=87Mk$yAGM%6212+ydRY^HEARWR_fP}P-ZVFT}C@{<zTq<vI&=9l5w7wM=j?C9++1!S;?<ug8Sr>;5=E8_l4CVvnDv(4DodVhow8wywS3P906L!NL-#}(j3bVd|;GGoqW3jV{>lwSNZ810ig~M}yPk`<<HsnNIXB0{$T87>43YN_aSSruR&ofvb_6=(?{Q?59*ff#}7t$S%81#atiX2M+43X4Eg8qEZD%SctH=>_yV910FDQ&>6%)A=b)#|yKt6%_9JfE$`{u^Lm)4hggj9m>D0)(fc#t4>wx79m$s2!nix9urM+h%bOxg@av5cbRQEqcH#s>YHqkQ&vNqNN3ydw|6Vceit@Jc{jZDSDK~q3ph)D1xJaSF<0#bmFmleHwOywjc>mt4_1ts@2{*N33rDGj=)EWu;mPPp;<oiw6G`<^t*#MI1Nfb24iM3G#JHCETP;Hf6+IS|A>9za`iAHYS>HIse)I)bp?-`SPxq1xaI3V3379w-^l-61X8X<l%CO#T5jfMF*s8%Ws_pw)2_*Owxca5aQ65q$sP(9~#eRx^1l9tm^52rR=iEC}Q?jL;|(XJ?e@Y=we`~02%PUINAVoIy%g(5bC8&n>#F<P+~dKt0ZJb53eF~g+SiQ3LSE|ey2o4bVs$4nw`+8=*S}NxTTbZ{WS_Y-T6o3Pe?~}Ea#;B2*O5a02P_Qy&!hcrUe8P&kzf5s6-Q#O|U#8)9}^^og+~MX56A6g}ZC*yjFUZmRN(YfeMAVlOr)w9Nqoev+<+*BX=O!Q_yD&OkQ;aK!K5Y>A59eVGP?kCGt)e2e4E;!@rm>`lbCv?HZrMeFtWcK)fwMLsT9~U_z@Zi)arbR4VExu8u8zAZCmjDX2w7_v6G-StRBhgYYto{{j~un`Zvurg7#&SrcM#t{voP-|S->KL#1mOH;Lp^Wc_iic2qulYA2ZSs<l`6&OojO5|)Y6^2-W2%2<y%WqTl!$ILrcvY{xh*ic165`s-+sdenTha*&!I2_#D_lVfeM=Z3Izo^!_Kjz!P5=chI&ZIK0*Cat<fW2Y4?K%O>#qkcmwTE+e}_ypvXxml--}_A&+0{<g)2@$8IxV#$H<}}ZC3b-Y#+)V4tH>Bxsj-1{PSLKey8Oh(l?rea;7pa`6GR@_kh-<GV68NoXG7>c~4<kzAgRshZ(tXn8axm=Wz$p4SedQ)lgHVT9~$ud59pU*!eK@ENr41a{sW+)q`m5EBvB>xPq>tp*Wt(@xjl)8JFpFz+@0<>ba}Rd=Ds?9*ojPV{ry3Yp*i%q?*(t`4d9fMaQ}VlP7^g=mt#Q0*ArRTS_EZg^j|9o<VaQ(cm3XOy29GQ`s_KyA4)2hP&{@GG!63CBBE&Dqc{`cQ1BaC>$7#NR*Y(@W~Em<5O__0atE5K3SUgotKBTZhOZeoq3zABF9Z~E&&X`3tq2mySy0cjP9mOpsdsIO7J7Iz*&`*mNJ9d9LmgRm7=POfN8h_>+g{;tQ`ydJDL0UDN^qa);W9`h1@lbcYqyHDOT%PD*I3ppcHIMc6C8Kevx8u?npp=sBR~$CZbFzqoplm$L{&vn)<T?2pMlt39(>wmC@<rXE)LcjaX8X<kF49tN8ZYL%kSDQ^N7%exu#%nP$A0Ll1kJqYPh^I=)b+SJLfE$zn#YwGM46QvnCc;FvSE&ZKpkQUfTyoUmn(-x{z!79OXMjB6~$#efUQAvh@D5-w;ym^Nodl}hG5ZWJUKc;7~_htM}3j+q#UKH~Umh-kKMh#t1`N8QC_61m4Z<*h1N9t4@O$vZSWBlXY478NUcC>i$@IM#|~r6AMgI15D5j^Rddj+XVu`J#{t9DN!Ol6kLDeFNZ93LCrC9(J+C&l)%c(A!M!Ri*1`P8LQcnGvJ+;W(Ax!9Rh^I*8iQdo8C`I*D(D?ivR75{YR2-z?hDgiPU_B7ohRJlQD<Fgtz8ng+r8E!$OS8|89_32-4jGkA0qe*U)oZWTQ!P@FYAzR<Yz*8w8m*|!2*aXpj}j@<^i!EWy99s1bl{^X=3nfPT^lT%@|3_HevK!$EL0FR}Tz#c*A7C0L}L35~w=(d0RYmGc&U*P2DLx+~v>OImXkpDi-e21F$T}0?t!H|_04iCHeun@kb{_y%MiuCAPDLi_eI*uMT%tco5+4@zp?+FOMiyvvV0q<QMh^A+G&jM_q#IN!+^LdA_)Cld<<#p=v=c>cXK@<&nMA`Ng?T9hx745~8tG~p-#r!YGwqu2dqb;$_*wAc*zMin%#&Iul<{<<>kcG?j7N|bS=U3q69}uocj^qItrb)*+2UrUxK4j*ylY0zJrQ5?q^csUVNMMb2OKJ$@Y6{Ug@1AX4>23(>i>MF&e2n<wy3>Rn3|Wc@pRgeyV6b2#dDk@$ztW^4f(Se+bO6)lsfsS%q$~>Yo+e`|s<}^*H6}N*$!MytP{D`?@*FH#OBh>2(Oav$D!=yWI`F3qFh%6?3~D6fshS1ZPi&Z7)HBg$XZ<B<ZJb}d=Lwxp#~QNyW?z1#Wjz2(+mgU6gr&$10Z}yCY$nXrt4^g+pgL)m1PP|rMGPhwLB0SdZe7QT46F3yA`$#zbC6U|a=MMozL_4b!bTlv2Bdm6_z@~9!anH8nf2t)%oqqM;dI%(I!m@TqfHrODni1Du&MYQly2A3y#>z;9Mk@(?<0_M^+c6?*A8karQug%A|5>Fw=_GE<mmrsB$#t?`h>k@G$B1@P$YHVX=u8^^fLuHBt&(Z4IY9X2tCxGM1Am5B2d8Kq&I*aEHJ7WA-&#UluO;#yno}#<uc{&(aUWx-GWT6I|rE_6NH}3B!SI=+3nus6Fm&Gp}&I)MvgW4C=npK70qcN01<51yig#wIL+9J3qY;P$}^*91C-$B!FK-&ZawBI7QZ-F?6=$wdZ8-)$<iMoZso6jx)BL8wymb%Tr1qVmr7fJWDj`|^wgD^pIc(@6)tSQgiEB|2pbij6aTy8S`03cUJigH<pV&BeRqW&w(!Z>!lkD{N2zJde&iEG8`4G{ROif*PlFBbZR3V5wcE|`NdbFv3`COPVev*lF<HIew9prSWYAmoXl8k+<=o9I$HV?}>iH>Zvx~^8WDpB<M)E8|Oh=d|STG(D)5Ycf)>08h4SFzi%~D)rE)DdCuzyBlNZu$t&yos(_Cu=6oh9HxGsw{Y$)Q@GZ*t_+ZzXgY7>gALx~Fbi7^=&uhi4y|-K?vs3Zl?(F38x3rzm_0#T!{M5M$e<LmuXBm41)d|J<2mZ;IK<#8w*&$^n?!PQhkmRw7Q_BT5<b@;b0Ji-bVG${mY)2Ir}|yc6^^*3+0+m5R>(qnG_ExB_^}bNj;`z?YmSD`vDEKgAW%^>f^|&NLU$RE?=L!8+F^)NvdFH{_?<t|oqij#4Gn(VB)Dw<MsfJ!6eEV49&zc+fw70zg;tsKK0aHlQSA_)jtQ)Ka7>D7gdp%EnEC#D^Bbp6|x`vnEY98oWQhN|-bbvSyKvHDC92QXWGw0Eg6oOb9up7RY`fLtDDe7$Vg%k6i*g!T#I1mJhs&GT2-r?V>Ip*+}&4Jang&qZpnK@?-i8!&~ixM8f@^Xb62pPO*F~{693A>gHJPK#|m35`vH@_la3pdoqjKu|^UEZ(54qQ&UmDms3|;F*DEZo%_>PCXW2E$+w6{2#=m;M@CYZvT{ynThJ^iylLV+xl(OqVCjsoM%8Pd=~{OFUdh#@RfXd8ufMtgulOxd%izu5vS?#?@U#K3NuPp-z|_8Gtcx>7rYl1A01tmLeM#2)0l0=BC%qS>!`tQt7R<(4e5h<5XqD$)4S^t8ueYffhs3dnb)QE1tg}=Q`4?aZ*3$xcoKo$kLb6%u0->~l5?KD@MsS3^>6;|4-1=r$j#_yU&xB)RwYd!yP;Czo{0x>M)IJa6%JHN7`m1Wq(m-b~c#;%Mj#m2JSS#71b5j%QwWsGSBd7w;8Qc`qR&0goXyyr5Xz_4fvV#hSp?SO-IgvKu-1d}88rQg9cY9l%UG|eA1+r7=WZk$PS4v>bB=G?~w`$6=kU~KxG?-f*2$Zr?XORSaYl<Lr?qwHaA~;{HR%FamaX>-ZNs{xT@*$JxAi(Wr6v+sL1F<m;!Qa^z<|&<}v#P@2OXM*n4?%4qfJU1CX}6dimfiT@PxWVT-Bw;exK{AnD*aNTYlsXeA`MNLZy&?TdDGm?!}&^y%--y;aw|JS0E!~OhesT}8;Wun*@O-ZxP625IA!YmFt%}FG}~F^hQEiIu4O*Bp$*HPl7*L&_ivFa?4VuJW@4Lq;9e1F;{z4-5ep~7G7_&IS{VV|gK4hRp5h4*a~Yp{p;J9vw#qQ|${hc<mkAio$%cwpO2>6n{`+BN{)HXu>0$B;KHA?P-G#h>c0xwS$nVT5<;ED1SB&H;NKBKr@iLZA^v(x^?h5P!H;z<C1c2Llju1J4Ma!Y%Um1*06)thNbeu;aaO_eFuOpy}XWsFUWH+48KXj$H09hdw#LrnIKD41vx~r2DtqSw;UVskBjgcHsrb%z7P4p^4tsjSbmRl*@=LpNJ-7>mEixdf7`GCd49lqj=HuH~KO#}r)!%aQmHR!xx+*-3J0H15X?JUiXB%qU~Z<u8~m1b(8;Czl88p?cTK#3BYL^)&3&N=hp903;+E|e8t4P`n!>awu6LtXt7jEHBH_*T=5SkWo?>&Dz4_9s;bO~h;UC*=kMpe8aB1-espibZrx>G=y>MhXu>M<BX<mDpn#V8@ssx-b6ub8GDYD8Muya!(YI0>I2TCoHLnDntQ~avxqertX8s$&t1FaNKX^6;h1Z&4o$CAjDUjaWxDyS1|^_T_#|C<dw`*@uk;n*y*s}=ECb6r_z~o!1JJc#5&|eH)H)<pOa_FzC*i0ho>Sv=N!-q14TV@8qNdP%EbDFH4l2Nhr`V-s&-DkKLwCd|B-qs>X(~L>?1je5(~>@>q8Mpw^zFlHU3|*c~oMaK)e%$u7<CK@v|go62C3P?Pp(*_0ZnidS6tTR&oPZqOt6{;@I7=7kUz>l?hP}EGAz(U>{klL;KRg<nOQudVh+^pJJU!F()+9duRL39={RlEIv`DeUg~4h&J=ztQZx=glZyr)H&Tg`5Dj%@iAxb+A5EcWqD9{!QhX9E|(3jvtn`&f(WfA$0x+^`qfM|15s1Fww+L0b=0Zh3Ze?_H;RWPX(qd6HUHaW$W}`GiBZZA0xA;buvINN#Vd~ECjCb`+b*bt%=`WUn3YArZ1a+`FCAhMsT@E~jRNztvw2-Ik8VykQ~P$G)Zv`K?%9;KK77RVN!dRn`eOq1)BSl6a8G@8m&fk)4TffyrW{EjU#-kaEIRN;PyZ&7N@Mp_uj{PVQYvpf@=Pyv?P*p_bM>3-s<cXa*h*=lBcRz6lk3dI@XWv*0vXuL@2hb0hqit7hT0njdc^Y+J=O08TbvLS>~UIvg+%O;0Vd~l>tRlo21i%FIbDcp!Q_&+!)>mKehfk#*cVl5yD)j2ZDGHG(rZDrEyn4eb~EK{j|@SZhRMfZC_#{7MRU0=cg*qaum?>Y94rlK*7}N&3Yy$z*g#G>Uqvq5Z2I^a3V|WuDV6j~z-b}Ei8Cwo%G}&;5oVjRByJBl1J&#M;bAV8&6X?-M~hUX=j1Y20YS*|&_dghBOmlr^)hZRSA3??iZY?_;rtd^>ogm_#{z5WgRV{12hDBnscR0A^U!cfs3pJB=_((AN+lY)Hmy?t0$IM2dIEizLNzAqRBSu)*!E9e36c!H&Jd`Y#%SkJn!|_v=o-l4dUvJPJiBZ@9VV6J+r#2Yieb8&O_%d#3cI365Q-H$OIupu_faJNd;C?^k2B2t&bE9EMcus0jKZ@<2;4c4y~d3tRuy+2KE`NKU~_KV%w##^x+)SgMSfGZ?&EOWJKNpf<&{5fV8<qi<tm^;K-DwQIttk*J)L#K&5C#p39QN@LKn7iF=QeW(J)k4Q1BuA+_lZ9oKk)9Z&S!*bfbd>vjqFvRssh5O|neb&je?r-4De&?%}vR1a(8gn{J<ZMegO1encGEeCR=+*#7IzbbCh&fP+se3z{ykR$9e5th$^Hk+hh^iz@(~?!5>qv#*JRJg`#|oQ2NB=Lm3Q*rhL3cqrzq2Q?LReZ=f<9o9E0z;f;VvnyO}X61T_?@1QJ8Js)|cKT+<(LhhBJP{7S-raQn6PCbsxZLatSh=S~%?{LE8S^PkehNixXlWH>`;$|M<tVB$VJ9O(C8XZU#3kV_bQcc>Wtkh<H>*3)<Lo1%gr$+PwpC%;8uP_sgwqCX!5CT-IopvoKtBNvGSY9AL2d~u{d(}=q}JI>RA@p-i{|8sa5a-;npR0U$*gM~ot=yj)QU4X_IuW4Z|``c_^FzBEIIrggh8H~0YkAAyNM?GZJVoiIDjJ$aM;@Cp9W;rbrzuU$)g%Zcg@?}@|%rMq)864|K5#&NiAF%NI6;#m2mFO&)9D-=|Mllb{{|RYtMG6?yuti-JmU9tyilOkIf!fFmk*8K?tC_{4}Z2Z~)+=`L?(eQjTBmaN>z^u;cSl<N_}}L=qA}i6fRsbOa38&03MObDE<9$$$Z!$D{T?-PHJ>*#4xl^e0;%_Nq;9p4B;TRgBP7ubXGwCW*~B81G{x9Og>Ivp4(mJE3kWGT2|E)&48?(Bjb<y#yNraEKKMg0hoL0*MZ&S?vHSR?T4Cd;Q9VP>W%8CFmtVBA1ylN2<I#igLJ*{ZTeGRmq%ci<+n^#kwZN9}wTpxcw+TJdcP33W=#^I~TR~ie!Ie5UGnC3>-X28KsnCy^|~{gGgzTzAgXE#Ht@(7iDBUC^l3EI!0e=g*6ckc?U}WHkFe-W;RhqN?Ohhb%<~G#TWp#-heIR<r>1NwSWhLi?tZ+v&|x5E-0<YK-O2sOG-aOjD@y7qRS5t7CA(j0HVe8PekF=jX2GL8i>bUGyw+pVG1>%c_(x>hxXs#4?cp*NC($A>)3JYezR%;pBt7EMq8nw{e8CJhXml-<6>P)3M9vHD$MR0{ZQ7O1VNB=wtPedo-1oFruUEaC<D=tMRY=|VyGrk)3c8vu(a-LSH(Jlu=hD-^Q&7#BfVp-<dftFLhD$2l;miMkR$umGd~>1+be~kM+dN=&b((3B6|odSqPN?A)r(ta*u%;&{Mj`7xDK5<q&Q|TO4qYQtmvAEw7XdPiu6%MMHw?0g0Dpev9f(Zv(`cKkBCGfRS@wF?Mws&?KEE^%v@u5(xRu`K4Q8*eKn-j1i{A0AH>Qc)V!8k#H~fOV^EkG|2*+EXp&Y|0@ElEsZ1GBlzI#mCAcV)E5zHK~K?_ODK_fMSZ3|6(%!kx+@a2^ty1a3O;G{aH?@Bi^Z{MSrfCes3VFW76_&pU8%2D_uq!@?AjE%DKm)<d5|vkDpjK|svpq$S6COE`f+V~_=~Z_^fVxb-c>;r`=p}M#JTA+9@iQz1;o9Z3VN5^_Z~J9C9ZO%0$0+5s=!l;xl#jxIZg|7z<UJ;?#Xp=60rH>f696R5)G){k!vOy`+7#Cf1AN%)+&qZ8#NQ;8NvA^OLu~x&P-^4k$PmabsVLpKVsB2XlN(!7$Xm$iLh4irv_(&Iv38#xt^e$=0E1^$l7M{v9+a?3KRDcwX&jXBkIdqMm)`%tW3iB;-ocElPSgq`H*4#&*EvSFYmq7tR)0u9A=#Rd|8T-CBHVPJAlo8Sf3S3^n+MOzCnU9=?X>Q!->o)=N{(eK^qL&*a*AI>i#va3PsdnN;y(&sxgz(V*q6<Am!(NhoF6pI6^wQDuQhurWS2+Z2|*Y9Yf2~`Te)=?-(-LL;mmN2;o4Chkq1(KflE&Re+FY6ok}*XCb!`##-1^t<$H-7_&MANnNV=R@AlNqh~xr=P>{T9$_IJI-;?IdQw(VP4%C-#Vk#Q=Nq-K>vLOnXEE$7`!V#cMOh_2d<}VMHG$M5B;c5)d|woZ*kY%@(1RDfH+pnHF~+_fk&t14NP5`&siLBj1^ari!stW_M#jR?o_m$SeN;-k*R)C)fe~D_W$N@;`RGilAO*$!2s52(Z1Ef_o8_+t$wt0pi&B{8Ia7wtLP4&!I(#b$K{?b9k0{0~4nh7{3sec$!M>;(ppftnmqWS`%LI9pG-5IJ(zVb?6O_Oo^_9M(`iy{ST5O<QJ6VSM3S%peE_%8{fb-o8kz&5(4>r0IIgU%OdL^j{d>o-W9r^PApuzt3fpL$YLlp(3uX}5WzmBhrQ&5kKlqx?S82B(knTRZVkRO?1jge4=)ZB8_nP3wUOzI;W?91RQ``FvM#kDvR+^`PgG->2U^e&<EO3>IOxjc!09j@8m2jbJk@if&EREko^Z-A_d3$AmaP>jM#XyU^7JLjA>0I-O+tDI48MQdUcB%j*kV6cN3%AI2aDCdM&xRoEI>E5YrLnE73HS89!jryi`v5nhzv8ObaA7A>qzgtoesAoxFoZFiWr;SX#(E4}*cww>@AAx9<j%+cbqbB}0B5V^?GHCg=yz@a*KNX-~_SVAZIY4-=aid3R7Y;Z8zB2nt!|Pf``hSr$4@izar)BJ(UCajjOfTvJ!rnGIya+|j;o?sPh^BJ!L@uQ5DoT*QV_%u$jW*zf_f68Uz&fE!D2UKi6$O335ccm!ldMGcXo(S6(j|{%vtf*m50Cd`OsKh91<vhQ?6AJKO}m>3-^D&PfJ6Ab(MRx9%vceKjecDv=%MQ8qtPN-G!Zl)j{N@}7=PUG)W9hI=ZW8`Cr*D}fIg(>HH+Bu{q&eu`E`qdLkDHoir2B@26-AE1sFjtBg@dnfd;$5atSbD=;Y;>d94g$Uid4!eU}ukmv^&K{|P4=<j`MtETL)i|BoVAgF;aOqJk(ubCripNhG({#WH7DXoANt807<>SG3xz(R7|z<U7*#sX#hk7;&X!u2demBCf!iW^Isu()Ew&V36B_?Ey$6WVAko#4VqvP!S)`ke+8}jw83qB2IcqPCm2WEFi$P2)?xQN&C6AX3e*F1h_q;1>c21i#^tNinJ7HntMA^B3B(7vt0X|GN)#U(G<0D6%b)e;i4y^Hi9_U@fW%_*t#-_5t3UI1w`olbF=OT0VUOmBjc=T;aqL;Z8jy6Yz)5DTY2&m^b3rNPu-Wt%F6*G<|BIOSWa62%j3OAiQo+x5P=7Lb)9V!RG9>V&boh0Nh`n?AV6piWeX*emVSa-j9K4uq`6A};f{J6UUd#(%)xx5U4$sImZkZR<l`74^2+uzD6t9^{D=!EM!783G}I8<shz$#?^B$*#TvEuLe^-&2`g`NV>?>TXE42o2Z_?Nq(GsasJ~0~vQApfAY&eKr?0pm*(g2&iw;f_?lN5XDJ0gX8Z7HaBxc-iKFetmRlTT@@*m-SRRek|#Yfuuy4HVxiQD}575z-2PvofE6U_o?#}tt16$?@_3Mm=YlGLLWX-g@H5w${oRd`Kgi#~+TJQa4OMK7I3c(qdJHGeOnYu!NtA9HnPrw7^hGOJFxUXgCoqLX6x6)VbAjp<;x>Fq=RSeky!SK12?V6?>UTX_F9C0veFM2G>$cPq$L(Ztw0B7vtH#-6*1wNo8{7t*+Ie;(HdPvk_ff;HNvp4zk_N$OInhSu#D_i5Qlena%3`SH?!#h85(kPWuXZL87pSFPf(>@W%~=U!E>U7QxbWD^y>7Iuk0<+>|ONggXULnX%guN%E<B}}ouc_Wf^!iNPb2bdAh)x#%{0y#le3Deh(F=d;m1ruMKt+f8b7$0)3;)W7if)`}BZB}-6e4TFZRGG|vx~M_}UuK#+y&;Y~U|1<?yq(TRG+=dzH{Iqdz+l2+-t#4VRScxUo!ZZRB@~#Ib5pcb!jd5wSa>@Xrap%45;RY~W6c-$V!!o;PG<syFf-EM&A|29h$lr1TM-Ypk5BR+Q<gfizd*~WdbFD6OYEU+o*;l;!jtDTF&f8>cFIsb!}`xIlqWNMG~wEeU@lPUxR`^xUy>?VFoZ1Hd~q`jiuDn0MM})+=j0E0d6#|Ce$SPGD)<}ArVKvMdGGb_t$7D!CCpziG!Tdqw>+7irTA)$+s(+fP068T46^(J%o>4LA~DXyA+WYdq76m$Jhl4Y$cc!ZkWaV2dN~4{L&`7IwiE0S%?jo9OWZa75CUhenn1=z?c78^4tR$ntH-+4AIEHlPjr`eTh32Y1WLZz>9x}2FnF80BAWu0_=&!=N6MU4sLTA*qAhF6yq!bG*j}hX(`p}2HL6<8yk6IR+NjHF8UuBDNXX<i)DL_;@uaJz4!Ggk4Si#|`e1PeRy{g{*#|eUg23V-2%))Xhr;TyJ+ptdjeXO`a*?D~eMq{w?)*&qBI_t*f0|&s7&(CN8orA<582!i!Y9y+WT{cQ%}|43C*WMr_gL*zf>_&Pu>^vatR<79qy{C6Ds`DINV^!&F3xICA55iRWISRj`}J7`Tk$Vm{QN-TukjDNp%+Jg0!5Y<L#aX*dUNOzC|r{RC=n)jfe$@v+T2K66r{G6ToTrwr4{cumHBe|J`o432@Wj*4X>xuPltvXx$o7DCeg?vSolIx$OjqFysacXoo;j9CquE*P$Z_2<^Q)b1LY?wrC^9+X_yP}kU2>z1NXB890jlO;USA&yN}FB4XCGZofV2!!ZjU{^RYTA`~B;j2a+Qg?DT-Vp)PrM$HMG``|Dv9(94=0wx5q75-s}4T9DZ%t#{SoivPbiEb(@vGHN_%L-#1P&U}HJI|(C3Ve!4c@w%Z9SUs$G?VM|D9YTi=SzZczw{)<5n|tgU{X5zws6(!wtmGLJGDb0)?1N4GlW&c)n|$s*j+Ed)V2g!B=2brjj$k*sy9fL=Mj#p2K{0~hbwZDTZuGutyYy1H@#O1M!1{IjxIuR+Bt=PC{>{fXi(d1Dh5!i4dJ<iiHyQ6;&+uZ`a}-1Z30#z4!gG~3FM7?eu!>^-HpIN|mW2OMO0JRv6If(gFY5fK6Bl^edy;>vi)AQljDax_Tu2`h9RDTd4D<XL$_5g}4o_xEwX@k!hrd{Ze3h-^@CwIo2@_RJjfV)oZVlF^6}|h(V#I(F7F@1OiS!3u7?8|?z;-t5{pyu3jLEF8JtXORo}3TRiiBVFSuEXwieK$ITa!qFAy1>zcskDvA1=ie2=RE*Oy_WL0f*I_)vhaTa+7#j*u}=zYHyXAhGri!Nw)sD0H<YY)76#jC+nt7bKlzlF*LLBu*(Nz*T*P|jbP}=irok)7Uciv6G6~L@mMVj)a*Tmp0u!*^<i4d?>c1nuH(r!I3t#ZeC3mG-`Y;KAHd1G+ST)x?Nl!-9qwY}bD7m>t1E3%e1HY01)IdHh6MPB<RL8sAf^%w<gf;$7wTaI7%OP9(qHfk>HudH8MJ_1Pz3{AodIA*J;)NkN4Ntg<lbR4-ryo!c(9w{RFW~G<D3I+aJiRU{xp3eap6^>6S?f7$u!3u8JXRIOr4>Zv{SfKc-?JqqHI%VSSX}YTk_wkyeN-P#{<A_(qP-Sy9Iy<m<sZ7rRbv+l1YZ=L1`0IN}95(&VH(b;cO=SyqGgc+C><3Ov7K_Z=YrBB{(@uYd3guaI`>Q@U|!*nSEqX9+@y@<Bi?7W5WY&J6KG0S$K4hkC6M$0i2Xp!t3wG{-8NjV3txMsz&fz59ymw5&VSCp{i_T!93ExsshpJv%UgEiA2!haW-D$QE~4E`AQ$L=>}7EkRaOveT5Oaeq(o8AY4l7@~$OM59ychmHR3o?Otb;#szekf<I}CijNH^@ew@v!JZMplWC&+AXTabqK9kd7!w<GiRlqDYm~A|W)3zifld~e&^EJP#z@D}fb1>tW{W=1W7hQ0Lcn_Y6bKr86QPRLU1aip!th`*+B902Yr(l1(z~*W?br`ng=dqCs4wX4hHn$a@*Wmp#M<_BC5DvTUStXu=QONQ@Q%B3Z5OiakclasPqYM|J5&PAzpx9Z(&_k@p{N}*-J}+W(#US6c=VRscx|$Ufp}oZm2eu_6Ul3`a2)cP@3|M-a|Jk^Ese;#!-_wO3ti;>fAL1(lNtL%v)eQu@G?=q;Te(*1+RBEc@H-L++1bVZMw5$Xc4@r&SR&5`{26IPKZ~M)gRbXZhbJt=4CE|gu<^V6@EAqnhA7wQ&u2A%pBehoiA@Mf<8Jh?;<$Gky6fU3F152kNgM|;_4d>pU7YAjh!2MicxtuwD<nKO$DU*CHrA+9nSb0&Ld&4Dz(GGZe=3$=%RXZPe@zVq<t$)9N5J0u=LtK1tmQo^h!&{Hb_-r)=}7mht>k}Vk05Z#%}`xflZ&a@gKMwur<IX8@MNPig2IilFSCm$}fI~=5l3+He*G_4NEep=|;zUwz#$b@|$_l+y~nX$hF11-zDbufE%HBxeH-@8*!L$K9?9m;1!UK7a@gmFY!2dw>vLFj&AnI$|>d>jLy@~sQ3s)Xrkl4uyjt6w4S0SQn+51YYz_N<!~}dCN$_UTV(_)4i7n6Sh)(ji=a=KY1a43`wJF<_8T}8Hc++p!nOJ<lK}Lz=2RhtBJIkdNg#k|!tXvL<_T6%D_|wgaFjhq(a}EXiIzAA7*P35^!=I<BB$clPVBv8Eg<|ty}=6-<&-+kB#(>b(@UC?0l9evq+0GbRW5N|?pmNmP0UC82GK4bWdd3*9GV-xAa?iul8MGs$NwAzxLx?GPE{i=W=RK-$QHRk=j8@bX+7&fK>H8GSm;@tO!C>3d!jAHC5dvM!wSR1wj9y>WXLunuQkeKmA<hjvp@~f$9*?Rs|*}(a=oZ6aqdMy$D{fI<2A*!HjeBN6(qZbK~Cp!XE1<EWQByNc;SA1LPkTTOQphvR%+D*t_XuMqP&xJD3ZnGyvTH@k27G^#mk{BWsbMPWSQ`{0?=Vxa+y7)X|NRfp4b$Ca+w!-o;kXb0{#^cIz~jW{r{JrJqJa~bGmP)P&Kb46h2inyTtxfTu+#n`Tpvy)de0l+FIaIEzsEuXI-ppIs?Y0VY+cPqqC2IGP~c6UNK#WB<^;>uEHq&z$zD`F!#^@slJMD4h5nFq{)VDjOs%g_>it$G~Mt9I3D8ARdH8i1?wO&nz$<}IvBuL+p1Ma>fHCiAmo+m^dX!$^wpemXzb4aPMME!eXX}oPox}A&4wmk`nn(Iz5DUm=CTj9-(5#dr{z+hEpIZ@UQ}A^uhQ|IrJd9&svV>hsLQyfnF1h^g`&&xrx5K!QdWu+sk1$Covjvd#Q$uHn%;G(FMp=?6BX)c4e+v3;7|d@mQz?H^$vw^=EbbhqwByQfnVTAY}YO;Vvtd{b=!ayt7SI~3>2^P83_E&#`zje?41$CXE$bi=<geiKH%kXj7m<%Mni}v{5~Fu<$CHB4>Af0)m@^t6m-)aIy@>hJiDIEf@tU<*+AiwJk{r9zQ;|lR0XAwFz-C9g#0P*HzRI;t8H|N&z~&vwS5u3lCr20&E*kNaPqb0wmOTWy7hdk)=QUd659B$*BSrx>vqj%D$ihY=xJ<<rJp`MSkhl&=}#G`A83ooz)^|BPw{%C^ixd31Dl3;kK67Q^<&mWV+HL-Ek>E_O6pV~pf@9YoG}jO^dxP7JS+mFC$L5NLTo&DOc#sW>_iH?wP-L{rXqoo8h8pp5-jvuzAS@?%qEX2ue7{@1;5|jQ<Sk}z8{vcDv$aFap7`bhLGj-$Q{N-bt7SPl=^(KH_<+U;Cig-&JM8cAYDkW!^e8B-i8{g@$%(#H0d&4c{FJaEoTNcwgIe4b4sjbfPnO9le7_F#IxrS+NZTWoxf!W;cP+<V|^?^)g=6$v{gzzka6Yz#-8}h7bXf3c(YAgN&@R(Xoa!KS`DflG32)V*vHfIcXA&_$}NrIIv$JY0eb&QnL=cy3D0zdj<$7SWob(_*DPb!*@$Gf)-uNSuJHV&5EF0b2r}+d;uSxn<9=VZ)Z*RcB7Uu7Pgl{u{r>$~oz(2AWQipwE4n;T{oQKwmm*tlgF<KRxpJd+UOUYKg&NZ28~V0rRsubc<<F!n*5pK9Sx4D%dWSyA#I}ACf57vO3Mx5(JS(%aJ?t5!3|$F;wSn?77`8yXHqMi(&t<D^d_wJgCQx?=19*)1%-}9t{@{(Hc{IQ_$EE^p@F0{`)($g|b{x6YJ2yhamuXn(!y38t7>JA(9Ja_}5^ValQE%r+(Sw`{zs`*MeW#`18FHDJ*L`+*KQ=`r?EKA`18JJ%>`KK_kkKrTqhs-XDOc&jWw5yv2AHNeuf53SfF(qv?3u}>K(v;K=3^KPwJfR~Ml3$yW@3o$43tHMSm`Gn+BbwHM{22|N$E!yC;?t>iAKP#fhxVC4LqSk?^3<0PN6-Oy>m$O=s_uu6IOG)K)TU?t-}VRD}^d+yI1RDVg^OSJ9aO@hHOo5B^gaDq{bmzAHyO)>{@aRJ|}>MZGJ*F3Z&$o)z(aFgQMQHg@6i8h)bj#eCgZo)5c;<YU5p`Wc&P<_sF;%KPRx-E<^s0lnQ711XBr!VQlvV9>>48MMB!x7m=0{L{{ksWh*!q%5Vshnp#WadiGMVw)N?@<jSP5qC+CN@?!uopcG|8%fE+gM<Bt>SEjF6^LV(HtR1Gd&5(F}7@8AzYMkZ`Xg+mut9Id5TV9rIVL%U1y}Myc&A#Zy(H6FP%Tjw^pnbZt-lk~VfSjcfc!7e+SqJCsj-?XnXQ4;h{Rh2|i13D=Q;S5T@Ff;zSwyI`P!M+#bk%vlW^ig8^yw6|pIa>8E+lsovwRT=YoHjyzS5YcoHf7?frAl4juy-dac++2V*H@RYT4w9^RNPZ>V`=Ggwq{n^Q6UE<%~vBfym_u965ln2kwcNwVB45Hzd3NmH}QJ(BC4+>LZs}?jliD*?aA*Ifc!XBfJf5$epDmE$L2tRuwJ;Qs%L<9Yw(W2VMzn3HA5H2HK89&v;D4>zV?LD}7?uG;&AEI?BM5nv0sFEfA9%^~jL1k?Y&W7fWHH#I%z$GcISt-0ZJP-#>jfNf%!1#m*;`h!dAdxy;tmCA495&)c<OQi?;ASH1VVt}8OgORpSfwBU&(^_bC6nx^A^nI$9!3cD*k4~M)93ZXStf)E06Kn-KohlzWB+Ccz3yq(pgc4rT=wTC$WqfyuU`xNkY5oI0}#|gIQ28yvwt&>O4Tu{V1H1zFp$39=zu+6q7X?a>XnKd3`A&)nH_8Mx=a+@Zm2_X}8du_F|->IGDGC>?seJ}Km6xHQrV<UI_9i1jTzn_7Sg&lf5v&@=k;{TVRhh(`u0m7YL5G=+8err?^kIKQRoaGNZg2IoNqLBg2YMkZS)(Decg-VOYL`jyGmJx3<p{OPPO#`1t+IH2g(mrn9lvlZ>p$kr!#WGNkoBR;rpq+KmCnl(&{G`$HHni|K#P~L6Gwu~wP=|(ulFb{1S65WBqf|hJrYK4D{6_6({2ab{Lz}gV<YAw4OC@M4B`}+?m<jx}i)d~zUE-}nNx|shAc{rE!JSA8N`P{*R5*ua0obZ+@R|#2t3d$(00i`t`2J+o7WQjVP+?<-7%8k@L0CaxId^$4;wn(Gp~G%WcxqrVqr^*hAsfUe6zF3hbY?HeFGW(jY5HZ2j`LEGKR!u~;?+=opk#KL_p5Tk@!Vh6ZGDh1KOH8$>N0oK90EBsw-m`4a1?!jFd-yJsmO#=L~0bMw8z#4@QiXJgtSjkr_T1$?Ypp$OWR;QPr%4$7mPN3s<-SC=$Y6o6zP?Q?&SGgcn@J$oo8-bMCYCddh88D5Z1L(5EN`Ax(6YXg$RCj12q#r*<<ktz669TbT|x|$j+5@5ByxlqBVf=KEB+H9iwWBedEJ_NGu)SmnRt*+8{lvY}hE5^)rl0&4kW|3%QBfQM1Y;IE>YUe;L=+_V`H3L?BG8wZWV8e=M-79h4Hp?z#Tax9P{_%aWZ@$RPuN>1gmlWCilG_I-cQ1|{zmj6pm`gF{<gX&Ak}s7Y8F8wpXDT1u3i>66S9eYI_4CJ_~UlV{zU0};C;9f^0>kcRl+&gm}Dz@aZ$nfD-Sm@cEeIl8?tSog=l%S}}Cdcj!KQX?wrMn@*cru~zF)W)gPr6oXZR?w7nrNxlEn0tWBF<Cl~l|SnuAkm5`59T`oT6oC%#!>c603mZ2^><$%Ug4j$?|P?TGY^4L_Q^VD+hqRVM3615sXRqM9pW^#93Bf9AFN2x1dtlKfY$VdEi%tQZCqs_N&LD6_%o1>OQIGzgCEc;XNO(X1R9;4T%%)0FWJPFn;(0zBE4-B=<*Zxw7eHz-2g-V0lAWQY-uf&&i^??xEF+?xCjWeI2~iBIe<xI{u|K9IOBQ1foOfMol+)wjy9BOy3`3w)W$`8U-0FmzxEilN+xL1_rtqmyJ+5~r?Ka1yspxvPv2w^X+MU9BZ&xLdffwUCY{d@zdC}ej5}eRCeG5VW?_nRsj$qTnf07G<nwTHw(S?%>@H~PCFAi+n(D{Iy{3}_unBvGp3Li?&)XC6#{_ivi_8)8<`NuyKYJOWR=XaN0Ug2{OY2frHMV24Z*k*$i@wcJ_a;;K%c{o_SjBqxGn$XI49ka2)~R!~P*?qBTaF{q1;(+*R!ciK+@&pZm)Q#2xQLG&*CrrLaZcpi+k1JikB7d=o!15{176uj?C~uR-4#%)J+*WJYwbtQHA=qZc5%brr)hPEp#Gt3{9fPg!;Laj%9H#?^kXNO^j*`yyA~`7bOL;l6IhzMy5Zt{xe=Dv8t66iFNd7YV|<e~HLPqYnm3yKC`OZ$IzbR*gV0<-$DKchAhU)+j`&+!6Q_~dN60P+BGydSGecX*I8<+!JA&Z-1+S;l`2`ribn`@_3?zWGmhd$)&6-f#E<T^weol7FtCvY`A5u}Hs3nJocP=p=F)d5Ut4p5IXf>)STgghN`y)UTmNmcu7;*M7;-HG>h35-QdFaz_aoj(zBL_5&-jY>80_&azc<;{a`XZ{kcbQKsl*VcFJ1Le_s}%`uHem6WK)h75#ReZjR^tdK%P%e3-O#n#ieiB#&5i=Ku2h>34jO5f1lYwdCd)?BN(?i!C7|UUDTO1Iiqm8so<9e?2LQ{7XY+)sg0|5NRDsc|ftes@9nd!qx=19&z0v_7>T2Qre7-b;QAdGiV(>2Aoj)s-tORx}K*u6jVIC&+lEqv&Lr{fsn{=-s(h`tkxVghnw|5Dms*$=Iw$QF0RH)@yzSLR0WS770f=wBBBXg2QWy*=ILukNiRT|Pl9OOphJ!$@u+;+%`F_ADFrVouY1mC+LmyhWZ?Z4&5h}Y8GSLdWMQy(U1dfMv&VnO})=henZn3}=0iKd?c-(~nJ8)$ez?<a74Sv<EA#mGv7_(>-%Dtybu@OTq70zD(F!Wzqj{vJQmtd1XH1d-~U8vaGR>5~X;A?$%K>LUREt2+K^n+8PEwCDxcI9_5i8}KX0Ri^a>Wj|OKvP9qDc_EI@k+5>nJWa;)y4s*K6_xG!l;Zw3#7+;yv>K!4i7o-sS5=12Bh$jo|7DfXG~JU`O11*C$=G!P2XfB=#}jCp(<QPobVPSoZr~=nUH(IVo5chx#-9twC@4*XCv?LpmLiGOY%qB)RGh7OWG!~DRCYxt9u;lIrSK>;T(Bs;z=gak*GCZ<?mG-+t2rYToCq&t7f7Wq((o{OM}_!gD8%-sa_Yo?jeD=!NvH9GUut+(>zC;b2nS1PJNL-R2sUVAnOU*cn?wSdBC7~0ctnO5Ny3L_Ii2OZjv++ue*AAyE>_~;tA0g-`>>82;Hk6>d-s8t8*E%~EU-4Rey;Ni9QANL-9UlwklGa(55{%FzlK}b0{Wt@1i+5<IIO7SL~_S?iRj4&cdo~Fef=p)((lWns}~P9o0a_%k{1KQ-wC0J^gz*dDM5vmsBT=d5~N3_ve`(scd`T2ox5h=ignM-C+v2uyJ*|Vgx&d+-!&zjuvQ`@JGkCvzMgQcBo~I)CeO(GrB<YJR)jgxIcZtJ3N_D4*%@VMd3XwhQeG+SPd>77BXD7^j2@1ez77*aEa?NmARn+3Hj28C88j$S#krn9)`}4neE}+HJQF+cmeT>uz$?df;GLzviX-Ok)h{HuVxt<6Bud)<SZR$MH0KPy>ACQcQp%K4O3J2)Fu<`5o5(&VE;K;_4*??q)@YPjo=<EeGN_0JsbL0M$-gy{=?BV^GIl#v2ArI-nF-=sPa-Lk8izFGG9?Ui*t^0L8m+~KanW`W(Xf%~Wtyay846{pl4@&~1rj0+g-kS7gG@)&s2WYyXw*iP2&LuY@vMA4*!9vth**Ge&_ER9tj^3@UesD9At+u;bxo6XP1l?rw7>#Sn;wa>)JKaSbE2*}a<yiv%AhIrp|wU)t+IZ$>I6dnmb@>6(m7$#{T<2>7}gTvJFl-vTBk&IXfEBMoqNgtK4<2gra4JmDyg*o7z<U!LBw&BqEs{IR2gUtMNP-jgK%=PIwHEP`!Z#+nNFuev8=58Q1MKyTA2={M&gF9p2QGAS(9aID^i=yqnXakOg$_kRnhtJNEeHQVV4Mu8besXc%H2}VU#ly;X{mS=&+bv0dikU8RN^>Em!JG=>A>yi~rmooh5VRkg$#)Puof7{a&HR_v|_<e2%=1rCa#ky--P*BR47<q#)QdNPxh@$A#UcuY?aiJGZ{<&%N)4&^ed;@1Vx^7}rG?d70UzjPLJWbm!|jB<>|8cyuCgB&4W3=%_@0XWm_R(W8`aH_8}$dEMK+SKsqW2cPW74{E#Yep2>(EPIvzarAHak>jpiM|Y&4W+dy=nN`EA7=5ncr;s@&KG-mxZL#5FSX*|PHpSKaYaVPXlr*(jsa(uF;BA^55zW<BazNThZDf*A$Lij*{-y_%e;{dA?rE@!M5l$HuBe(gu&_5**2_c|sB#UBpX&-PnLn!vaG5vMopyD}ldeP`F!{#GkcC3^a1mq1b#lTcCyrfh0tAjuR8v1DACn2!eao$BBw==)*aQNBp2X)mHJZ3v`%LR5Z6D59KB87liX{|DrlMwM=G<;rL@9^^S!2O211}$at6>dX7l_Mq0nms7T=SA9hPE;xj>@>mJBo#UkU$(CftF@7GZX+(6o!=m7GCCyg@r;rBXCY+e7(<4db@P%{m%KmbPDDA#;s6+qhQ2{YlB>lAD@FA<wJhXZ~L90Z0F*Wum3rhUJ^Sm!O13NL5JOs?HpwIpo}hc*V*N|$R5`u$gkUuk3TwmQXRT>ewO|`zH14gdoaFrZU^5v&r7}?IN*>>0wxp)Dkc~VOSiMT*Ku{>Lik>k&|M7r&K+Td`lMXnzNB+8K87p%b@%de%SWYqzYHP2`1~=4OC!I>&vKz$317nAcW|Fwa__?{u5{jKmg^8Y`@?tb9-egh{GZ)2@4NGBd2xoj?~>WY2&Lp*x$Dl+H}F>`<%B^33uRgdnoK65I_FMESwNDaGR2r|wB~X*27Dteb!lrrL$GnFBy2_%GizFNp<o?Q$e#Atl1Ag+_#4M_{rrFKCdUfb%FE1}#v*1rap(IsBBTiY*W;Wf0+UM3-!Y{vF)|hqAL=X<Ckh~VkdpGC17QIP%mtVW)(ds7&TfGs!=y~AnIxztkS_?NjtcSNitCzrGiv?KaplttC(`B&fiz^HwAE||zyJ_vPE-9w_XrU1){t?mB-y8-nE?PG0SFS4KmZsV4~S#}VKf|#gB;+~2eE~vTL1`@egH^I3`{T>GJR@Ut_wWjVIl0&Y)5&{_aA<_AbrUYvo2px-pZB&xP{f@+@&-t)PR83Uf!w>W>dxA#JJ{BWr<NrSFi_zU{(Myy!pby`THOdV4%RwNAY=n@Zkw|{wJ4<!zFrZcfpAuRAg&yfwa^4&<wA7B?Y4Gmf3dz(4W<%|KX|HL-D5BzAsn>3Xt+_B;(AYy%1^(gcd2YAz6VkfldpSk|<7DWl%znXRcPjR1O5_yqRfPUPNG2DP%%f?x>aWG%m4xiXBiXIn()%DFC(Jn-k)OX>WuxtIo0D%476%XaK?XExVYY3`v$>P3!mla5_C^o#<w^vifzXBZ$1&EPLQgzzIYO3Zc-kGa19xWi*6x;E}fDCxvh<dMgtJ6*wcoC*?O%UGe3)+*t4%9nY}XZ4jePFvnFWbZj-nO4zoU;_R@Lwwpt+XLRhcDYi?Z0jf-IU_UQc`EXmy@8pIKs663pzDn&D#b{5KN%)&{@Etgy51np?2@@riM?hfn)j+iu^Ck_@WPyw`!vw`Odeb=QVL%Dx8B)eH@nrq>dhBGej$n?6!ko%gRP3<53XjDXM|9KoG<%o!XWE{5483R2kW{je3^r(=d**{cd;fB+BGt3X%0vDgn>xZ3fVTJ=+1W>yfh@N8UtUtpMg8G)sRkpY{dn=yso1@m2p5Jjxz#-xz4^-M8iyg=ru+3RP6dYJ@I+&z%3LimVp1~Pr%*SwyL+6q*$yAz4cph+=0;-dXh8wQ;ZY_z@D?h@#l1`e4^Z0o5E`LL@X8O{MiQFVPNX|p2}F$2iLWEn)~1F94B|Ng6`M8%fOJ1h6Q(vKJ{A$t@FJcr-=_4pp^ZK_(d2|sN^HAP`0=o_?JYPij;+BC&?MqiN{<n%%YSSqA;|jd#^=Q7Ew;q0>sfWhBUZG0jV!|G-*Rfmq_x9Pq>OSZe&Gg=pko|Try}P5#gR6oTDwpqUD%m9*_9Cmh!)8Xiggcc7B6E#eE3E?xGDXxwudGn#_~`kC`YZvRhr3P$JXRJT;OsZol6cEhxe+?4nV$nT?0+5mdw!qaFh0KFrX!w7>*iX^gs02tNcN4*S6~G+9-K9=n~|Ld^TbJ?5t-st&Ps4`hOg-UUMvK>acPw*oR$NF=7^&HfHk_K{)0yAM;+6x&#Moya|Eq2%K!jecWRoFnp^7qms3|SpfP07A6GK2mHBMKA#ZgUfguo(UOf6)^XWui%NDp#WUi45D0vsX1r*EVIvKrxwP}V>*J{^s`c0Bs1JC&xI*kS>C>o;?y9Z16JV5*yoPpAOI-Xg%p2AG-JkH2_-Aj0yeh4KX}#Gq4{PLLfnH!yj!UN|iSC)u!Py8xIeb7KL1C0>E)Kh2Z=$b$YOOuq9rO7a6y<U|p)xcB=<F*VE94oD`G{f&6T;w8KtbPUkOtdyX%&9-1-sY@C%iyx<n`68&n~DTx(V0?hE_72%PdO<!!uSaPX@V86ryCk6-RaqiDY*^!Lv|xw`elcOkcIhT?gR8mU&(S5b(ICp)bRjT=n3o18OD_6B)#nooPz51vT6D(dJ@f9484n5aZNkkx=<JT6Bw~dTGiu-XJ&;cL=Wl2d7Ve+u7Q4Gl%fFhvYv9|6V%!a{icAQXiYHd8GtU+u2RhU5q4XZ7?SeLbN$e(<0pKR*j}(Y;sAW=Qtsm$*AJ&Ef5>?5OIcaF|%20tVv&0VQ6aWdt(kaPT%U)J2c3GB+8V=Y!GtOz9>hL=g#-e)^Zuq$CVR;;))Ta=&>m*R)v~}=Zl_t&)|TVQHHieIm&9L6;KZYqqsvPm?pc)6!Yw$Ka^F2Yhs`%mig)#&Jg(=ja^q_weEt?TP4*zn-=$G(KVfxJOwSiJ$|2`@wCKX@WfDT7Jfdy8CIEx5(GF^wB7?$L02Vyy6MhX5{36NJgV>r`cQXPC_dZ`g}=w9A?a@bxfg0D)k3^cW@jB_YVLjh42p8EhwciuGN6M<!(IjJ%Z7*7Vavqqc&0=dC8Ni|BN44sdY4?Wz~$9&3LTHG3;nF7(OrRo60cy<nf=&&n|oH)fe~9)XrF@RKImv+_8><BYJfnWFt@NELYMDSvIly^w@y^PYXB5O-AM`r=seDrp7m)u80R=4Qw8W5GkAHH*Gjf@g1@FNV^>$JSqLhDcJj|$J4ba(Quq>{L*oNXCjbntZZ6bM9?Ne$Lqimhk5?oZGb|7qE{Z*Db&4-5-UBHDWT^u5DmB@va&lhB#@09)>qh!?d4EzjsvKRX=6MzF1emmd4#Qq4RcQxcJ}bpO56H5xa0VT%(N17XXO$cKwjJPN0@=BL+rIUFu@iv732_sJ2kAcfC)J^22dO`-v8u<o&f4H}+JD@!?VZwmpx0j0S#cC2ZpV&l;H%ZvA-KE@(w;ka8q_)rJM9yh`~wx)fc&H<+Uk9GAviTAR8X=eFdz7dA@9jmF{S?T!ssm<(-*_WinBMMp+5?d6G2kBH?c}ZQg4YskG|rly}6R%!-?WRS52kPc+Zr?t;hjjaA=!&8AItyZZzm!tV9}EZ$dZycL{V@96uK2zO#H5OU2?BI!!X{PgB-)<6%guz7NEJo|j_cji=nSRJ*W9uo<HeUkUbMQ_WmI8ct)A?;YE&c`TTO0a)hoj}Z9=r7}b5^FSC%Lcr=NQ0*WfcsKS3#KNRQ6XZ=SDD7}ZU2nWXXZbkggYGXwh+9fxgOVR<(s&HoPMWyol}zvoVavO|NRaKasE(N;D;;bTxrvR9)byS<%qVA#px`#%B*%{#EHp*_acl{%l4@bRKv43B_*L|APWw*U@`(Cl89l?2?%3%_FyZ*QvRW~|Z~q>y<zV?(F_G;aF~3pKy08mN0YW!xbr<g&Kq4RtFCsyf#(HS<E{P`UaBiMJnM~ko|8K3zi&~T0;}~-e1XItxOhIAX#-(0U&^NX;UHWTFy;0y5_!-U%prC_7+IB(&*JV*lodK0V#R|>(G#Fta`z##B4>){EGk6)4)5E5MTn#mRWDs0S)~{pQ+hu{XZ21QuErZNI^Tm;E8=;E@3@q}*0h2(MJY(>gUk|j5>40MSJ|Gt;8Mu(jkR<b>7x0!OBuEB2k_+$oa5^ctDQl8$*78;Om*gx%=dP6V5SU!toE(*Tv~+QJiOpSoLPe2k5#N~Gk!0Ebip=*|-3kR^3otunR*GLPS${w_!7z9%xNtW{*>uPEQiV0rVsAwF_yC`I{TSA4qb(v3O%%#{53#n{N12^u@NRsA2q50qib%FYk?8_@c}hh<pQ~oOr}Ny9XH|inQb$qM4w(Ne*|qznqwQuZ=;QH`9*2~+2{5s#)9Y2_ia_E8ZB;jsFC&`w%n5VFS=bYur{1}_F;gpq;3AbvO?w0=N<ItZrV>ch9}JgQ2UektPyPSTajKr8Ke7SW1Zi*fR`BRbxDChXu3CL_5C<5mRYS9qA@>2$`z08M!s;@ed+9J70LQ(s1XTvkeo#jn>hnna!lIQzJZUq%L&s~G9Pq}~xkZ*KmaG1O6Y_h17XU>c`c~iPztu911(u~>*sZ(a9m+XxwZ)cT*ol9LtI$Vr_1B$owW3-E_9U1y@=Kf-sS!9TLM9*cOrWK=818BapElO&47mq}3dL2?+YpPG^2H``>msaqNddcP%F(}R>U;}f{%abDG>v}l=DHu`c(`HDnMA4iKj(2v?n%`KbSzrkQ;NEmTK7r4&7STp3X-4!NeA5wsWXQ^KtpwH>1L<f93xm5BA9b!oFK(ycX^j#yyz1VzS`0Cc^zK!dSUH(nE7(eE2k?evG|u6Any?5{!wRNQddCL@nx^q%2)$ZmX?LyB0^<GgOv%<vN2N-$9KC?Hz)n6Y6bWnzwkeQT$m}T5M4y(Abv2&WuQP{@c42lL~qJ*_Jm-ptD+VNTB68^PaFA>G+CVI4t;UTpR%{1&0T>9Ibl%!pVNO3*&~9^H7Z?TO(#-B=|=ssRMlL{tZ4`2Zu}mqs9fINJovOS7n!OAKz#=XviWlwPAY^kS%)lS<kPWfGl90N4R@Jd4ucl%!K-`71lO|#Hn&~zA~=lF(UZEQ{0!pUxbYNQOm`auewz)#=YZbDqaTWWI%ytf!{kFQz*({Tk#iE45K}+R;-mJ#P|g-P4W6JSMpN=4*bX!N;)e+myKVhn5$BU_p~<x+I_UIV%EC}x+K7GzNvM5J2-2A`9TW=HaybFi_u93HQ?N@pg27qDP5jx*Y*4~vwFIrUo}(xc+ff_sOBG)`5@3Cm+;1<e{u-__Rhr}p{W_j}c+jUo!h1DVUi`)FZDqWZhwpVveB10!KTW##dLf3)#52BKt{^J(484f3d6x+=yiwZ-vj%R_@+xB|hvy$_MQNhwPHr395os_|Cag4<SG)-(3gS+3AY@5dLM`_|QL-Q$k!4#&uY}V7LaZKlO;^Itv9hd+yS~zbsM&YNJrytjx{8(%9^M?`mhIIpbhXzxXSH*{pSmdOAX;*glMW|eL+`8?hFdIs6LP)tO*`oq1l(wR=DY%$%^0BX%>#5`^Bm~$D)U0yW+~C8yPeM|ADxdh#}O{GG^Q+&jSS6#d<*BKxM}GmD{hKcA)rh;TU(XLwi}f{P#^#!PJc{)vh_EN+V(NzQS41zLB<r|poRTuIq0h?DZmlzsv96RsVgshf=2nb5$><>U|0+48}GO*y6wgNeGl_Vv4ZRu+{RiMFx2DKu@2xo8C0r#C(oKOh^Lqzr`~pJg?<Bc62bDuyML;Mq$V!Ei?4wAdXvGmWUGAX$7+@toWtDmujrH?g8#I>m%!OA77=(?R`a4mwB?<4fvuRm!pf`eIk?KT^4(cYWSUqcfjQ*`Eb%<mZcTZby)`fKRRKJ}O4qZ+&p(J7zns;8cvE<<*s8x}W9pis-zu%$C62i#5UOws_WAjNc89=Uo&F8kFL#&?_rr1VCRbBFHsjru)NHqf9?|=C^8Z@3i4W_@N@&EA9e1@BW?T_sT=WK2xr*5m`Ci>bwMx)b;*<_tkpbf-=*}Q4tRton9%fKtr#ER}BJue@bp6_IRc=!%()&l9>;Lf2y!yX$ng(Ts?k{NpBq9OpZsQYg2%@iaS3jUX@5yHQaA#O4P=W!~%Uy!lGucA$^1b}dwO09Fjf732C(Bnf_eHothf>C95-w<<l?bFV*NoP^dO{X@pcaJGwXP%olCROlEbHFn{vqnnjn&tg<fIuQV%U2fC-)+;0O==&8=Z)j%@z<<aG_Bw-LWo`IF$(s6zR-p+UCwLNPKwIzCYpqnSU7bkt(jv$WqDaaE9X|Q)ps~m(rL@Tf5cXXB5T0U_IC&8WIL{L<SIUDenm*l5e`0Pn^;+sSirl#@KYhc!Znc<hH^I(Bwd*RoyuZ#8fC^_b70B1#-RI?9`vs=BkHnI(d@*gzGibh}7O|^05u5oEw^ijLzIUF*M*mUjS~QpM2?8B&H9JrM<T|wZsG*q4kK-K50D#S#R@FT-%$}n2h2Icr1-G5w@%S*uh*=Jns*>#e>w~+ONZFXSV{C@a0<Bl!^a}Xm`<km4G6k%umbkJ54s^7MBH(GhZ>LkC%D!4;^fOKrRu8yp_A>ig?dYiUH|#TDtjVKXaTeKL-B>_iL2*)3zyM=;ID&vYNmy|MUIRN^9Cwvz8~!qq_`t@W9RjdJH!IrHDnj)n-SRkoj|Y>^a&GwcJIXAq_bw`u+WMh>jDT#q%N;owSWa`}TvwOW&39`vmgIji~KAJ%)Mc@YoBe6V$;NERKvE$kJ>E$lgQOEX=EyT;4QI)5l@bNuGKZi2L$|TW?c)kl*>M!G`&M&+`5@C}z5DJk)}MWG`SC7@B988V<-J|2=AeL36|u2uw}k=_xz!0wU;&T|#nRH$ootX+;w#94w&nW^hV$%(cq7nVek~TI^nYm<ae!vdNI{M0*|NhI3d22p1=WC^Hq7&!!PU57O6$oUdq;E10Z<vN|$7Jc=iXu2#VZ1Mi$_DV}No<Zzh~xL~r?r6~Ah@hlWz$DrEKUFXCqg)*>Z@ak%+u2G~&tl1iAYaKB#<L)6xqiz~aZY;e)A|&x_)#Rg_UxI8dwe`lWnzLR&?#OE%Pr!e{KrNkf=ohrn@E7-aF0SGE(|~U!ZW(6yLtJm*YPiT#o=GTe)v%f72o`kF$MP@!AMGSOyQxYAX;hRyJWOIiY)kg1#u;^=8h}1UeeuXHiq3wv)uVeJ#0dXAA7cI59gHTOXBnd_4k^E=u#nGbj38nN>6@ye7Ko<)DO%?ERQr<yEe&;ogphfhB8_-1&DMvrc<_gr8gGUekEkxt-AqcT0o8Flx|xE9V2sd59G9Hcc}eK5IB6EdysY(HQrGmOP$SNQRsw+^zcnL3;NxMH3E?Z`6RIo+Zwx9~UdOTo11E?1mU4E1AyW&+UW?qac@?Nul1R-}S$^k#MPb>c23Gj&P+VTI8#Fz32v_^NOrGFUBrr{r2TJ2S0_0==DzUIy(Ph;P1uL3Xu}o&qw||x28umL!`V-Y;q(%LKplyR}Bx7p)J9pwq@c-zRg{xI|wjJWb{?VN1)N)?@j|T=>-iaHfr>5gDH~f#8yh+Tm@GLxwMP$^M^An4ux<Zo~xVH!Oj2?p|QfTOd7z%9xj!}sUt8n!<EyiGZ?(wRp-K5W;vl&~gGwsE@Pg*mTN|QIT)7ytje<p)U2Am062W!$%)+Fcx;_$l;&tn&#a<)W44F|)@^Xq1SbfP~grJ<clLO9$m&ZuvmR<am0{0hcE7Jt<vi`_ZizYbo<>=;g)>fe(x403!Wf0>9?{TxLVsGIdbFn5Ucn$+PV%>(xb?rQe=e7{QCcq{th+fvB|e6X0(7egT7E*_Ym?5hl9TA(lEg8B<EvOF)a5DZGLsD+g|`Pdqe0ex41KYpO936EW1j>=TTq{p2{cUgAAeq9osxgiU2RG?vND8s>Zv>}2r7>Hv>b1dtnyRzgsq!`Fw5{F)r{OTKR<5KAa{gL6}mIqGwLK9EE>HC3CfU5jyx!PuDaES|~G$&m-&qi{8v+^S2@1`7qOMyWY2wkNRGhlOJ<M!5CDI$>|P-yl7cOcQy2k$ibEdDr}x8gP>+?!vBb)21$zKW{H*XXpz=lV-;Hw9^dq0+bJxfG=C<)Gu7HXaQASvMQKPe1Z8vkGLq580Br4OQK|9jFQFdpPE>(W*e0@wl-_KVVx$2{xTFR;ckNqFpFl9a*|{z`Y3C7pYl-%t{to<6pBXZWUNY9wLjk(vikAxk{TkC2(~Dzrd)<c?taWJ10V+E}x^-D3#2H-bZ`{tyIHjW~au5;bH6?SYUV%fdKHt{I8RDs~$euS^9sH(cmSHWc@9xMGo|c+CsonY6F+7DsVp4`!+Z?*i1x3HP@=~fI}3Y(3|gdKH9_#M=gOy3KYq0B9KFd4mSTC(zwjzWP?*g9in4*Q$w~V;}ZU41>ma75s)P3sIy`|Vq*?@3z@hB3hXDGL85Jxi3*S&TJ??JQeJUn`kATTv(r3$3bPvnvsZh^gp&v)&66~q@6&eKBXiANg`W`EDnU}4G=l;Y3?BeQ$og0TD2Q-i?t`*?3}TA5`gocw1Db-i(FDFEX}GbG!xBfD&EVD#svc)d;k1Kn#zP#kM0cIvL_rc+<O;n7I#8ad=d9g}{%clG+&T;-gV1IIP6DiTTycg21CjvizPJcz-$vc$J&Yc-*VLdWAf}9B;)Qhi3+a0q;AOWWpIG~Y#TZvwiRk@BmkW<{YLV>^TKwR)jTxK3$P{?--L-&KBwcstgup*O*NWS<3cm`sCLh+F(i%hCoqvh@r3p*HW9KkLBXca{qGLd9(*Hnt?_$+fm`IkJ`Vx?q5XfaqpxR^!N(xO2uzUo|v?uPkk;>b8F?}S?3mN0*)U#ss*`FVRLxeXK0n5pffo+4cDuh8k`%=q-gzm?sj^HZiHJrD@S}+2&;Ts|=TB&?BRWH5}(Z+L5ecDJqr$Z?x%!aEl*B_vVq#@1{3DXl|H)z$+k(soFkMcY7R;FXeS5_Eww$gf5sJ~kQ>2#6uu#jb<RVUh~48c_Hk_rQ0zB9M;%g%-DHzfrT(s>tspxhLXJz78gB8fU2;lf&osnZsk`PgI|In{NHQ{9UGxOkk>e9Uz1hbqsQHDtes0~PeO`18H(4*=PPEu^hYTY0?kW8~vl&c|uKQS<~>OPq)$$RP~ymtV~=C2K7U-dXu*zzTFT4N8hWMmJNm9aVF_2ih#Ti`!gq_J96UNVKQkh(>7p!$oY>{g1qcF#1~67UrVEEfbNC4t`_e==&x5T`^o@7COf4H~i#%a=rJAqAf+)KLd^s-!#Jf+3Za4h~&*)QOA8_Dzimh{K$(x$$nXQ6*5&I2=5piV@9zp{{deodVbhi>H-1a&|d{9lIEL2JVLD{B)~E)jWiWh3}>rzsU_pb1;6kpzfVf5O1aG4hpuc|PH1jcdl`p4M%47Mlb-6H?7s%gLbTwn8ctAfS$YJj50IqSYI2T6oF_BLDNIMzBlOa%(L<A==vSItl9k#8w1iF!Vm4W(EklafaO0slhYUNJlmPBsnDUx!x0Yai5Y{%(ocu(t+L@(q=DL%NVz%cD8~_g-jwlbf?{0GD9uKP6&PG`WZxHzmPI_o&DiZZ}W5SsT&=kpFZv?^3%oBnGhBdlI@h^uTJ8bJn$}zNtsY*A|8ql<j(l4?{+nNXDIx<mi{}4^Zjq~_#;($58+3obIMTK@qdd4?kE^}BtL#=C_$`Ww$gp}VaDKA7j7hH6xTMSo(EI^7rbvoi}kR;-l+QOC*xlP$1({^VB9gkhdu|hWp$y@l`#0JU8W`r7U6&#?xjvzZlD(d73Rm!E9d{YK;;yx~)`r&E`+aQB7;+`o5fTt9|SITLLYeA2`INcDjYPAFvU<1|Bx@}a0<~8V`GYDz4Qvy?a9q1-WM{E{6zPfrZ1|}?K!%Do9?X<uop8&dlDq~~l%oOSSF`QKi9iJ&N1n(H5F%itt3&A1<(uH8WnDJnP=wO+CCSX66#roEu!Di-ah|#ogFh@<88@(d}zY;xgb!)KS6_Ap@B#NlZ@F7GVfBr6ns?)eLr1csY4dVR@V}}F*ta2|-f;iJ-Bq)dFT?KFpDG?F`FOm8Xy2l-n2F+JVdEJbBliqJAH~S7Op)d1xbC#o(7G8rB^J7n*?}&FS>*CBDfpeo7=d(7JwX?F~ry~oGY?3Tc?3L{Gv}~5-9w(_3L_=fHr+QenS78dRu0>Qn1K3rh15Tm@ie@+E>ef#@aFJ{8d;N#d{a;Fj9&uGRg0So}&E_v3@W79poLM)_iQ;q*CC3S!v7nzsV5#?qJ$dq7jUP!ZR+=tAL9(|6rNS{|9;1l;5niSnaIo^wt5tJVk=ER?ic*O<7!QjUH!3m|wK&j&&Ums%r|s3GSUjd~=xb!j29gJ-Azf2^d?|sIG+Pmfp)aecS>sl-tZ+lY0_1T7+YBKza5ofj)+-!*c-zXc0{9_S%LsGwX^F87^o!t}4MBlp78m1{mKUT(7aQT-m(9B9DZou&{ad9a^7OPUMpx1+7EL?|^%WOG#{uTNnrJqj&RNO0*SUgPPwBxBG2qELl#dw+zc%IHiNvfp$fv$GaB<lh_AkU%Nxk@Z9%-<*9l1{Yb5QV4*9_3H>a2_-(E61cpuiy*q7M&d-O^GO5_N~#+0N9L%}2dW%<bdFlrc_=DURgagxi@5ypAnkNw}hXpuNi^@pk5(HK8~f6#tT=d2Fg{M!tHk=N-mF3(!xGm^Nx<BI$n4DK{h{g;Ai`{Me+F+WtQil`cvew*r3byg2TGnX%e<(kc@cya0&;0h&odSR;I&s1b<$&h(h15JhRx0~m@{uQ6-{0hZNTRf$<+lQ|Xwb4Q;STLUhv*)FJxkvz1|40v4#?A0o|#lKLULjDHJP2YqIqYF89#V~Y+xX;g&EF-Rg!mZMazFv7t$mqOcAzZo-^fIdLcJG&<Z!<x2RfLZCRdi=T`wG%>WgIV9I@bwdP_ad?@4g9%XyM2M5Tbj=q#qy81)VT0xI%o*)$16JC~b1%HlSD|Yz&s@^A{L;vC{ULp<(lJV7e8y6JX8QTL5j4lE*QZcjz;+?;*P>$sGC8OCgjoJIC}l4MN66M>shxb&|(c%>Xdw*{R}i1yVx$sE6h;*W;{b6C$dUcNI05Pz#Xk6{x*2Blb8u#(xq`h3jWe#kHSu*($3RLWBV^OZx6aDIr7&xtzdvS>TzzAXAR)fV4jN7=1tn7-XCnzz35Ym1t&ou6;;>HPI&z`F%*%K2gjzfNcDq96-3Tv45aZA}f%HmzojoozJZ(9m)#5{m^5jik^N3tGG(aNOV7&U$w^wh=H?uS$TwqH#`WQp0>vbOWNGn`Ax5ik9>CQZ|~#X?_fSA#?{k9^qoAN8vwlPf}CzRG<Cw`TBjHZX(STdxr>%WVJspEHyGpmV<A}{O+hrJqg*yfPi8zzf7oyrSWOTHI{fRL4nI)9po8pKgnH-_6rI!vSKkn_CB+Dp2{zq^PTGyK1anX}F)ae&IK9$eJ1$@m_J(l6!9c>>Ax$1R&LMf)HZ%Y)$99bRK8ZkW7C0o0Itxl}f(2y1`tvUOV{xH;;p=yT?pOPr@I?CY<ka!lFy<=FC^jrr1^<r9Ne?0@Fam`s{oVBT>JPR}++QrbMJ%@GWvGx<+l5LPP#mo2jLy42=jiC}K{l>^Oonc(Af9b*WJ0NyG2iaaz15E}_%e(=paufEF>>R=y#}|E>vcgQX3GY{kckjIr@cur9LZNM0a8Kc2&-2$z>*b*8K}EL{ZFNqGLx-H4d79*qn3dWmPSXv<f;8fwmyZ6nsJaG1xL2eq66$<8*UKw_$2&O&(^8Vj?SofwR*witi=pn=uDef!3>X0`6P+VEgL0HdtJ28OP#MEMG5?Bf+H<{w_)+X$Kf|!eFUCZ-aS!2q+djE>aW2$7k@rChjdCyklo><XuS`Wa54Eg(QmRsNg`;)HGC@!6e>+946Tl1+SAZk3ldQJ&&Pdph$^TSqNo+^Rfay(qTQ(*cp{-W7b5qPIavob@9i=U82H!FwzK0~m%N5x>5km^&`H`7YhqGpa{DRaIi*xPvQeLFR2=ZElWVd92}MRU7AO^3{>{*J<`gzo^iK8OnAkGVXBCFYR1t6xL<@F-7-#IjJWi(b?|*7B6k>s+3@j8iz1}}9=WLQmyEB;99?b?Qj^-jpn+h+6+_;=tEQb@DtwGgwg_PA|cNkWU5a=QKb@Gd?3y}jd52@D|6DV~GIu=ibBX3pAfnFAs4Jq;EWiC4B>eBpNB$jYRo%Fy)50_>!*ge~0nqU_oYk9Lrgo^n5zy_tj6Xz9sk6k5s#UigTfh-`K7HtYBCzBusw_~WF5QcDua%WDaMh?|rz7Rf5z5PUnmuZhMd>!E^*2v<#_9YCXqvHwEPmV52?58{|_mL&dSNPmQy;u@Ix1i6%UI~;`TG;q}L=^OInGv8dua~N^pXtdl0!m=~BsyulZmVUs_Om8pwn??Q3`Fi*RgE2N{yog~MLp5e`cb5O6NVuYH&9WUXx!|8&<O^e>T+LJABay8vb|syE3_Em3HiPo1@b}U2BQmrH=NK-nEPYLI|D*<GSv8-l$&)JQ9Ie%976H>Rz7nU7IO#ZDaz-V(B!X#2TWe!E#d)Fp~z=Tzl3t3my&rql#E8Gj{$0+@A<5|T7c_#z&swGg4%qOJGj0`zN<*fSz*YKLXdzLnC^69iv2ohOpSxOfjnoQ9P%EtiFIqy*;Hl^d(NS?EfI{c;GiBnnx`6OuX1dxeZ(e*UDQ?2C-P`Z@i=OePVzm3o=eKnLjcO~b?eUHLBbtk8t>|~W5{ns2Py-eJ{)AM5lT8@*^f#=?@R)s7!jM6R#?a2n8wL+1(j3q{b`<;J5<q)=T=PoBFJOJMUMj57F|R%OfpG)PM|D$!%9gIxb+Aa)xkmm9mZtj!wHGY`D7qIozI_}sYnC^#}!B~Gl3lQ5HB{+f}Cj}J04zKZPvJVKbPJyssjcoQBagaYGo3MuF_=+mt!iAM#RTT2;zIAyXa`EtRTf?T5t}**S-DqG3kr41EPE(&T~bMk*m!XG1oyEt@0o<ZLqR{x_=C(Oap(2J0%g5_?hCvFkhLCdxfWy`oJ@IUBu<R<mVG|DLd|ikIBmi)aW#Ge1^a%M#eS&rN))oG7mv+Je%J=eHR;XT%$BILQp5H6Il&SLxrgS>1NTIuuO!dVki_8uIcpM$9u0Y^8|*aO^`5P!B`mN=ZUM*=ddy*)%q}<;JTHZ>i<uO_$M%$%C3K?H&<?W*uklB53gRC$P;n}y&f%G%r*Z{uYd|NSM5k<*ODSv=K7pCE>&c%VH#^ZQ%Z5_RUASXl(48%P#p5Bp}5bJ-=zQmIrH%}0IQ#?usdOl-<9ARQb``UR4)*0Ko9O`An~P9Ge4g7f@e*fEh+uVcyW2xJu7$YAw$%uFYy+7gNw2HhFoT>2&3Lnm)xiM?w}$$)PIj<N6zmUVF}_()&jR_#6vLL0llvk=?gBKEf}DA6OV#bLaGK%kI&@g58Y}vOOcZ6!+8=A-z03NH^XS6$)2udZ3I-$=w_%m+&B&NwuSHR<bqs&SvJ^}!V1!PEVFT;IU!>G4!x-Uu`FN|%Pi6?G#&Os-|)9!tr({cJ~wN551xod=Qw`cg=^!~VMILR(d!B@sm=m-E(Z6Wk@-CI6kttBMKls+yh3n3G+v+jnhTEIdl!b2<80|$vdq%(g)6er!=P=~7?Il@XgLg<m0;h8@Ecj3#i2*k<Aw<SS{9eEV7Z4Ks3agR@NYtI7*$s;4msIc@djuA)dMKfo8g?tXEpP#pKPaiG#!QcdV%m9#`k%icYeZ&_SR=9kbG#OBzf?qmhR&)z&%U4b78?I0$Tc2s9N`K1o5pLej~iv!>q^?wONfjI=mQI4r)4qxI=yeZ=Nf<%tKFs=3*BRk~_)^i#MG-IzXuq`oP&Fs)o>1I9wrjcqt&6PnpL2C`BL^mC{GSu%~=9ldp%q7anGGv~f<;#*cZAV<pPgz5({T>X;_qghKmSo4?89K-y1z=AdCK`$c0<ECUz{0=VXEl+}H5azxuk;I%k~9sp6pa^p(V3q=(mzxAnJ1-e?yfOY5>4ksMW38CYhyRc;(k$Je&m3t*<#KbMvR(jx2R*oH^Xt`XUQhTv;AH07QU>2twjqU4V`<fiOA$z847pt10DXcC#v3*)&_YT?SW5-nPc3bj9iuBgFXqjR>$i_@3^$1o^*nGe8+twP1+GTkw-V<w+TwVB@zno6Q+gOA}KtUBwzczV%dL~o#OpY){X6%GG5OcVo1f9bA<jmY+V(VM5*-2y#^w)5<XF+~)-Rzx5O`2&Aam5VglHt;SDezY8S$Wu3SIaZq#_Cbt6)%I^kIk6A69(a1%NTBpCS@Ij@6TX2HxEV~O65MwBRHtfs#LSQO%gxWM%761Mu&;mD&k0CE`ME2YLY$e@=wZvB5e=~vUU^a0qR(;W{lC^co`?;W|?%N=xiGY)&9LNcmio5!?B#-qZYNq$DUM;5=RehKmgg5xgs`aCNk^VK2_VEqfr%DF1yzkY)xjTB0w5u+vO@S7M&nN2R7?v@c0&)T(44q$t@^YR}0jG#3p$XP}iez;qwRt2qc6aU(KcUZn42ba7@mZdIiy8e<Hh`N<h@u-+Y>-!F9Wdjy7ftPrD6i2ClZF#_)JG?9`ageu_Sed=PE~slQ<a(4GXBHAQfw0i=nN#u=!Y(kj*Y$Y4(^MAeR!R58eEfOt>=0m+=9CWBErQ6M0s6clo0I5kGCNNQDuY_}eL!1gY^+=}JT$R`z3L%=@M61Sf5yCr>41HsjT?xl6ckgz8EQ>}pF#2yc}(<ThyVb~meHuR$R&xH-D`j(}ee8o$)i(XM3BgQVW!s23~j>CQtwfN=>XMaSgftlWu|H^92nbx44J8l@XVi}sJP1_Evds6EmWsK`GblV&dChp;H43F_?m>QZ#WfdM5dAx$#$8|PTHNtP?Vz;v<TJ<v2r~_nl%@TV2uMS6|mm3`nw!IF$fi!fcf3gt^p*-s4w0vSOjS&=7pYD_s@ZOi?^QK`!U^4)A6_wEg{OSVQ-fSsCz|v5)0dNts>#Re}{d6;xY_^b9qyOLg_B>wK@Elty*4qR@RjZ(&s_ZS{epsYj+LCrgddoyaZ9ryI6h(pHx*3E5e*$U(SNnL@hZB_n*k!Jb3#%E-aK!_9aO4hXy~zg+UaB4RRF_X2jX|!PuA76|2`@~-i&HT@`&#AQ@M}N_i|gKP)41=29LmCArL^Q?aA0^mj}(MPg_R7lgq6A-w=wB^H4hQ~+>c3`N?sBXv7D^TW@j(sY1RobJWLuJJ{dhm*wEpO6&23i+>!egQm%WAsu8!*2}cwhO?Y%Ul>nVi=0oOYTx(p?OV|y&n>&LQVj$qzfRKEe^j6Cyj!!INqoQ0@73|SuDk`U{s;a6AQ9wpjm0S@U{L!F39}kOn`Tjz1f48Wc#YH7nWVn1pEVU~fgR<aMRw}2W(n^&TleTAAHblHbu8<kHgib=;U=tfM2KCRp8wQJXYEkVACeCO6#iY}Nj-+2LERA!{=ZXOkEHWwxG=3X_B?q4R0xW>(Y$BEzXXqd#W3w39gbKg${?sYhh(7kC2>rjp1@!{5+^++IvZs@XY+O>5MtAx#lrTU@hdQ9SfQ0yf!GI>35JUZ!{9(g@iK*fP8wPAppUr1h>M2kgTrd*C&@4_%u_jZi<QO&pkwrSY^g%<m{I9ivrvPNxXy&#<s5DOtYlSfemf-`gDo9Q&+$w?!hAPAb8;sC7MR!Rnm04$2QlIhL>r?sF#yVr{mX=!Dayq3o`;N4&*Usqdx9#(#yHBUG#%%giI_ZySnRTDt)>b>?e<t15j{eo!Owt%-jMUrqyJt>goG!hhcG61Yx9lwI=(Jx}x9#sV>&jKM-XC9DI{j^(^QWc%u}Rn&LY3SO7#AN5xU)YRJkh2fnjUSInL6M7)@SUtZ=;Aw<k3=}p8b?wC#~;xe!r~&PVrnG&-Fqc!a76=g}l(UH9x#ObY+LGQz4X1bop(2#m1;(tkX$KYqO?KXVdu2HH*|fZJK>|<w-mKtg%WfGwa?qquyS#Ilca@lV&p7DCMlOPnGORrCYCE>4nahw4=2C8I3(>t?Yl-+Vbg)*@%hAR;f73V$}996A5x6r+cqEVO1(lq2YL2^cE2@xfm-lH&d7jRe>b#35v(>VU`8Y`IvTTq?cpFl+Y)Uoug4&Z%GDGo3ozgVVEV|g!cl`5rHH^+DRm$u4v+$xT((3f)HU*k)YyGTz_h)mS;7-q>@MXku(=47U?B53YBaO3&6T3JOF@10wV0L1}>p^&yK(OG5d|V$Ex)x&SPU1QwwLWZXxyhH?n{p<A5!ote%ob8(&H1BW)w<okSv0Pa;Lqh1tC_Ww#*f-O1(<%^vAZ%Kwr)@9i9GKWS-*@nOw}-=l_f6VrSwIv=f1|7z|h1q*ZUCL(XfB9ZxUmImmB(5WKg8Z*V^qur0Dd9;wi1%*l`BG-<A2GhT(+sf7I4$kYVPwOOZlPbE*N=MO56BHT_4xZZuZSIOdxJpHX>SADdP*Jy1T|gIBFeEg1a*~t^=0~@xnOP!4r@W>_n#rcLi{BAe3AmUwrD}?iHDTY;2J+QZU<K2ZI35Q{$+2@CY|@mNq*PT-P_81u3RqMKgHTk4qR`s76x3+0$lQX$>ayxCQtM2SI9Idy?xaIYxzf|!CCmQK`rE>%w6Uset_;mg8WTJ+!J&#dD`-ac8Mbn%S1#N*6ofR(1XbliRXvT(=EH+xi{XbaAJOJ=F=-o+)M0~wY6HZfiW(@MB2zQeCb~dN{Y={Vo!L2K{Y3XZZpOElCti{>@#S43HkH`K)wy8Kx>x5EVQ0z?4%fuN;TpjqLYH~&v5xhe%^<~C?Hv7fa9|D&Jc0w|wsTq7SyXd1JL?LG(=pauW@}?M@*2*{v0*19ga`1jT+QKxJiS(aN_|GBcSy_J6YnldCL`k*wQwfnP(Tt0K|JA<*qKA(8WS-h42J56`Iv9MQ+YY1$0PAHQX+YFv&Z8w8r;)RkAxlNQ8xqO<qURtYThOvHS_qMU^Gw2>5T7|cJq9Bp|h;K-#`1GcE*TNxpLy9e8>8;Z>;HsZJy$~VOxv@1mtp@$yi(#Ib8?yh{?rXj8q0Gp?Avu*+I2ZyHeeRnG49fHR-oJp<BvtQPJ-ePLH(q1`8pb?_JKZ5Z_6M(_UpeZ64A-%D3~`XJul{&BctePrG^OboMT>EH(Y|%sN@1t4RxKQ8N(F?#a?w^hIY}#?ocB&DHqM+d>P(QF>G89}WNy=vubJqLdvel(2R~N#RF{RnPdPopHLfQ9{qO6X(zyf~<8NU0T;iNpzO$(57Uh(84ZX%11Ryi(k^FFnmhdkI9L9CoAX$<eEuDG7wr$7K=yp04@&3;ZPKVq2LB?PLq#E-6L`eRq$U<h{R3j6&DtjH7dfmibZ8+RC<Jz+c?FiT`{YqUfC;jASZiLp47=K%dA%%hzXlBYC0L&xpiD+RD5cx9lQ9X$B3Lo{hZJ9U)QH9sbWMd8PEcCLV#=~9{fW@p2yEcPS$fq>0AfU(u$Lajl9T+<rJ5M8oXZzVB2Pwhn@^!0T%<=Ko7+|_gw4{C7m^USEJ&HK_4C`L>b+woRGrq3;G99ay9p((cI46CX{m=5#~NTEIOrkcs4d}MVWj;`E`@x!_@BdB~D(7Qvn(5ZULOZmt^9!Jup0gC0?M%pm!bS9A^5`)i~Zf8&Bw-I-8qVGS><I;0eWdOhz1Hcdv)jIc*hJ6qttlVG@oJ4um}?*ztIHMi?SI6i{+cmy2^=Y7#pqOQsXmm`t9LQpvNG;8F?S-iODtd0bq+7{N>>4wEp~M7k)wTQXfPwV_;!b{W0yp=-JfxxQYE)W#Wqx>p)q61y-M4CM+phnW4ONqPxt(<S^0(K@(!VJ0D%$3lQYvgmcOQpj~-CCwFbY0re2bg&$Dhnsnqd!`N<=Z&$G7w5_n>?OEM&|4aLd@ns1B_yD9xqFmCZmCp)^w6DsixOf{CUzE!g%om;La+ylvmOEz>xxYgJ(6X*;L-(?F7Cus3IPCs3TK!~d`%b&g$;Eibao+@q!SuCB+|8{7O|_*>6)G8cRB27lTei*De2T$J3Xwp;*-1}1TK*2l1#6;6ivp3a}8f4lOd5vjuf-W<hl_M5P#2l7h;WF&q%w_JsnU71fn))XLTkXD(~n<rW|lTwi8=!$6_G`2xPtXQS)3D*Uk5MDA)0J4m<5>oRa0iJku|ag+2EHq2gn9@e`+nAWDe)Hc%xl4<0a)2M?HudK}h>=fV3Wh3!zol$v)r)Z@<w0W=rInkFulU62D&GH(j@V0__q6xIpKWV$@Qm@XU&b7@Xv?Xf0$+I2zBZP;)z6POLuyPSoIFp&kL_re^Li{_k$h|N`_NE8}jCSK`<@M9bFI8#Rl2ZwcyxS>$UUH6T&=O~z|1TB>AxFa+dV*#LcsH9igDVhNQ0Q3OUKmZ&Xkw+x*csv+Ok|2<jA9MnXlZsCz)HorFLo~!lMiPV&VPpVcK!8C203B1vArCs*VNrlX_&iWI6q0ru+hTzzDDV;cwNo1l-E}xiQR9}mj4fRW3{oskH(wn^xp}EMA_F7&NKb`8hNg{C8cM@b*jJ(W@483%#scsdf(`Vu`4+C09D!8Xub;==&*!+ptMtDnAo>;4Q*1%lrNd8F;7<3)#MT+C8dM6Tpw2|K^-N@lA}d~U3b2sIuMPK{XZhtKkGpYJ4+e>4Ya?XGZV7Sbm{?rKQD*jQCAx!)Cl)gM8^w={1aCUm?Kj+vl08X9|00EmlS%ZzVl|4!`dekZzujxgSYg+C5^+dSIXD{u$FPp%618|M2T?A&V#T8EjqedSaQq;1N<r$&`=~-w11A9+L5vdvexq4?@0t`sUg8XXlRN2RK?^X#L*%Tf;y2w?as(a~`H<*+l4LAUIhoqQlReib_F3eLhe<k4KbfTUeYOiB?`Nnr1VS|yf|#nT1r0}c>mtDY+kB(S7|0?c=Vq+}L;&Q6`|s&pkrs+$=zE{LeM?U&jzalEp7+#n1DZ4?$P&L*fW1;j-&gTA)Kl3azP)02X=fIyZ9sY7fhF7ZQZ_x4^_<%WE(1fjsVBr@y})G39nukYQ=84nerjPYl<DQTpkYhIrvf-8(!Q+`5Z5-9?voA65yST#B?qS*l^a-R_TjvDRX*R9O~h31=~WE4SonmC-Ky?+H17$xBRRM7u9P5gJIN4+$7`A})MFxlY&l0^l=m**E_DQ2fJtO2KhLEccP(?knJ34@Y){C%qW1HmYT@m3dSk?avuuM-INz?Z8XxX*80Cj&44?0`|1HS*eo7BRRk3pVkkM8j5`T4;z7;hMW`P!X;BbZocr?Gj{TByF9{|J$ltXiVF!?t^5Q$8JmBrq0!Hk3dhZOSxW!)hH+Ce_Ql;MQD%|XBJ+yCSMH5_n=fjLmFjLu3nH!ElHB)qc~deY^Kt=`iA<-P9J;G8N!A~hzbUt0*R_`ZH9Zb?rsFgF1yy2(+m^_RN^kB%ONc(I863Qvw8BSZ%g?(195M=-J#3VbWfT_;k{t?_IIS5`x<%86C0GTI2IWL3Y<I*|6k!mw5qy}DM#j@YX4PTa_kt=i+#umtT-<DCGq>{EDI^#Z^%Nnl@&srKOY^Du@BBHLab13z>ce`#JmLLfz0Fd3W`_AEP@(=ke|FrPG$$R#Z<%gNQ{ox&8hqM5?4<pYHgQ>HM&D0D6e-L7&rW3t0~*cy;d&xlO378E`0p2%OHe;5NOgLIM$KhH%XzZ!#3!J9Ky4=eW2Rt|Cnw0damt6W?Yoq4gGs>)RbCkpqhI3?lIV}T7pvf_^v>OosHg!f`!xX(j=xq*64e6p?5{Rb(QO$k^<a^?I3R`WN-1+wH;dRp1Y6yORrJi9~mq{S(yl#{V-0hy%}l{y6(rnpd@I6iD%4X-xV0~ml}@uA#PNro5{QL$B};mH_=;_a*0821y#E9R122?&N0LKb&UAd6nex>>SP&RNcI!wE{rPfKXreDx&l#r5~9FYP(@5WX)>p(Ommo<z0T!L<k_){>~2qnKx2ozfbtbqle(t*^SncOh=|q2Jeiojw-TaRbd1=X0S*HaLc;Vl@|^+Y6vJ^<zz@52EE4teImy4}6_|syL2fLh<iGS^HXuxCg^=R1Om>Ht=&^d*NLB)M&{+-}4SyN~D6)hCEbflFZ)b04OIu1~jOPlly~&&gv;48~L`c3*dY|T4`O04CVxr#_UdIVWl<thz?8cx!J)<O`qp&$f))wtB{ofWHuZK)ZROya$mD^uR7z~fxv9}=H=Zs9|om#5{4*YQqP7HWLpZF!pwer^27U&V2AG(TOzpfAu?`oO3jwKtR%VtllUcWDW4*R-nh3aXsAUOyo_y`#NGq@Lu>X1E{V8S{-B_OXEBN2VST}FGfX!ZzQxT7?^<qPV0j3GAx${3(e3|I&`zGozC5a~;pu1EBNPT6K-@!^q0qA|qR~1k9XQLiksNi;7GRoH*fIOq2)-6l#gMr8li?Tcg{mwmoiUmG(C$KDPYtEvh6ct)>&<IcIQEbaHOLU&?Uqc~N%P@40wPog@VCtSv5fIsWydYLf~LU(v359qgLLnGb*c6F7CIb3m6a}}R{F47=_UK3t8?XJ`;#W}xwzJ)OGcF8U@b8N*78BM3fS_a1lG)E=g|%vT$wX|{C_DSq@hKRG0TokQCL{TuHi68>-A}4Gyc<O-*Ob(p)^T+NIAP}FxKlqnJL)!_qK@!Zk`8luQ()FM*GXtH!K#299)Cf?)vu|?3VLber}5`VKJDiqL{Rkt{$M4khAFx3LI?iCs<ht&_q-+f(&EsC7X9*1a?=Tb4ZOkZ9mX9*lZ~HZimWaTdm(6*bDDYA8a?f?JUqyFXY;!`hw~w_U*A_rEAEr!(u+34wi~z@7}inAE5R_p;M$lv*ZGB@&h&+DB^Z&_%;QRW;dSgJsggBTj?zL{|1V|5_w=7*4_rj!Of;@{g8MpN;z}`mh5%DKcMOpds`IvU(4UU>J4DIxTpYSTvpVbg^PXMR)bf$YHtk9pMb7>#RKS3y4}3FvULR@X$b*yE{q0~tI<t{PwBrUNWc%cDF6diPEpzZ#svB~D$A&2Up{H=)b?R_J?Y{`ll6RZM%N7kC#h{^>GezHna@_b;}WoX7{A^)Zfb`SSK%KtW@)KG5iWVw097r{RVlj4jmGpOF1@|2d53KWvgMoSZ7q7*nE{?=hZwN+Y;VD<Sfj8fX}!p*dfUB$=8pie>wF+MT!^bmlPvhF2R4J3Z1%;+fv3H~2zi5Pg|zzZLtF+vp-Q^*JNKm5GoXZfeT0Fyt@?hEd^#3Wc|d8d)0c$W8zzl#^jV`&?Pf;Nv`W(Aj9NFXkKKc~Pa!z(qNbS?udfz!cJ{=~&h$i2h2~qna}n0A8BE;hhn6HO*VwX{ihW7G(;!BoGH|nrkG%_YmBvA6wx(wZut5q9g~p!Z4XuG_YI#T1Yi9gF>wi>ogex7pGzvfGK4<S`=E}_`yq^Dq&QjK^mgt;B94LsxzE#R>0xWm75Mf7sv)wl>PE~yc0SQ2Dc2E_v+**uTeWhb3OwnOm9@**&Te?|-KjCaZSp2V*G>@Dd%$yVORCAG0p9b73*Oss74CTWyTWi`Z^x5uWoWP&N;?$#K5S7~jEn++MSbr~E3()kB>p3AFu~N!OG-G@j>Ol7Nz>1f*Qxh>M-BnLSwB`3OG>30eSpga57u`ZY;mQK>y%KfUWfZcT)a5{byY;Uk)2u`d=(H{_3^P{sRI3fxN~8(NKowwT44N{E2}2-XAy%K9$gzxi7xBi0ESw|I#UC~?$~kVEV-Fp=Ih-Es8y^@2IQINZY-q%#Qh<)zF;aA&V;WK@Y>`sV0r_y}8kBZ{phXeOZ(0(Pre{PdO=z|pSD=ZAD8}$iO9Nza=|O2T6WSM)x&0{*qVjM^sHLv+e@txoQ&#`gxhEo_xo2g=KGn}d$>hu$b)3~QGaP9Xz71HbqH|G46861G9umNw6H<%(hgu~Y0qWBXOi!u_%gCQLA(UA(b<G>lk6ej?M3`}0U;bxgrCSuTFj?uDw~iJJ5^m;xgZT8H>XiY``|O&00V+A&cwD8=x(Y50kU_~amaprSkhwI=BSkVh60>KDMGDU>op!3eE)oaO2!akzxgsaF4oMssLRGy#n$+vJ9nO;?R1XB9d+9)o&p$PEx+zwCq!&xD#SeGR-^<;?uXPI%B;X59W#&j>AawThFJhYnHecd!rwho+U3S76yx46Pzp>E2Mx)YKWm3k(32lyYfbldWB_Gb<=Z`Prqx!H?IK`PTla3CH8yY(PBL+35ud<mFtZhA!cKss@uC-2gLkJAGx&FIsL<a<C$ht!D-fp1#s*!2Reg7yzkq`0x#&!6Pamezvr!B(dpT%~%xMJ?r10S~RJ;byJPqYHSyU2+Xq~Bvncn5d4CTLPP<6nh5;D*%oL4$3H?aVDgtH&TuW#lnjT!b1QcUy=<9ST~&Jp3TJ36tj%_ErCt4T^`v{+({!)5iG#ZVE9yCw-!A##@d=lyzL$AKG-m^V;twW!homf;7d2e@>YVt-`txLCz&m5ipJuejP}rjc+I6hPm<_V^`JAyGj%a05^LGb-D@~INWYCVvv3f_4X|7)pmyh&vO!z`{P(Pm7k~Ln9DF;2Y~*o!_jP2;rVA~9a1bf$V6Bw&gY3wEhYxW6>8ksY=rJ}g9r2fl2rdp5w>K~PE-E#fdDkn9(*G*^9p~yNHqZYuWio-A<NemJMtHM0DoPkkF2^?Cbcfb1gxah=m>EjC(FdA(Wpeu@uhHsU3!1)&Rsp^2T}m!FU$N`7iWEDVJ>b^GN+VOB4@Pu%AnDM=fpEm1Y?Nk1Vm4R_<}SXAtZ%gM1+&R<{o+~jpIJtGexZJ9Cz4=VEu%pE*zvYk)5#dRoNc5p*O{3#YSH6uHce1Jd9`=C~dYN-UsI}q8mz~IBKYEl*Nvajmb4uk<WbUl#Tse>_@tUr=XD!ImDJ4@2Cd2E8yq8bTH$xhf$PA;1F|d>yvC69;lc34+bR@4EE*%=0@-u>GP|kCXXd~L?!T86Up;SAdZi>NH9koMW-c!*ky(EC%p0k1Awflabj%k&$ri&f!{AE%{2Dl^+37=lnhU42%bxiTn~|l)f8>LCY6oJK<z?NI=`(!1y7jtkpG)FfQ%p3T;{2r#tNnIVW0mJY02be{!J!N7rjq;H7lKY3;Kknk<Sm}Ox_#emk-VmJZZj6ju$h>Wd)h!#ABX?xq%rX5e)SeQf4<p)1H|(@g}PvP~BILdT_8e+a#s9^Et*$a6f2M*(Pc<pBEw6voHthPT)tU^!L_-xXiTFBRF)uL|rEjJEum8dj|?*v4|-)`Vfr}lG+IR$Gt3GA=ac^{1(~`b+A6;ajA5E%3DR)nS@X9dcc?Rv?u1PrDY7$CKw#Kj9m@_fXpeR#4)&r24!KeVCL?iL8@m5y1KHT4+iqW_LRX@73dbO57QfUNO`m`0i2ZB7NcT_>Y>E3{`vZe$g+)B*Px&QCjy{aBtQ^wd^rqb`JaNsI1rRTWB}D>_O=@e*~g%u+5hot09X18JKAa#ib5DHOdy1pgJ{t4aB<qEt?aEtnRRXHh`DLWnm}?c{{%6emxu|=Pe+p<o&tjHGbh^D75fS?qYt{-#@_&wM|LU1M2xm0B3(bP4d3kZ1mWZK%x*i$WGd3NAsW0a2!C)tC7Tc8M~+z6uR*V7eQ#jXA_Q>m31Ge<rQAW32N^?bRBI#aJwHwZA@DK9OcTuGZwdIbq+f_OtiA?%?!?E^lr80soQ!djQrU>tB9k3iyGJ~mIyc>EH=FV(wk0*OH{p8Wl&m}~2#Qfn4BwnEHm<T-ZUNYVqo&;rTTjXGC-0S=tSorReN+=P(NhyJFhv%}aN8xJe?x<!cl&b-ngz54k(4i?M52g@7&4GyOS<6t54XGwV})b>>unIiTMG4v9QlpDtAH!N)9GdiYCRani;z(Oz$!9Glg$lQMbQ5XRa<<9enJMZ#pI7lwPnNLLYQHcsr1Da`qd5TnFVjW`^abBjC~-AE?+Ar%w!M;U1q;CwrWDXY%fIJm4&fTc6nduuMst&!mh5}vx>AN*AH|;Lp9Mm_7FkRUEUeFGnksfjv!@k;7uti12AM#FLyW;PwRj1m}`YCks@3co0b{XB#WmxaRf6kOpO($k!m6|$34S?4%0x&+e8GQ1Gu$S-aqLfs{Pz)jp@GCrLD?>j#izu9j2EwILM9P6qE8n*YEgsr9oZUU)mP=6s^%H0=VG}JGNo_nl?B@tON`y^b>)#<O|VUIaaky8^&jQNpYITv@wUzv_Ux|G7q3Z2)-QRQ{lq`ydwtlWZvwTPcVk7r6suI@9hRWF6a8oEp^K~@xR61dL+J-u8yZ9fawf+G!7m>MFOVhgNe2{Hi+vI11)3Ng%iWu#^@Hfs!DVcpCN3mB;-R|xgj4V2C}Lgj-vNSt3K2G^JHaiBVyw)n#`On01#4G(zn*7B~PweUu`S8N=;T4;kI;<Ll4Sg|Hteqpjm?r__XdIq|H8X%4z>ly}bC?r>e8-{Jf+Ih*buzV!Pi5G22_a@xXgy8{nJe=E&Gc-4Ed<6%qhPN_7OFIsufy^B9==zk?FaQica(`Gx@^r9}n}FK}NxS&Uq^F$g2OKno|Ec)aDZRiF*q0p{?`;R)z!!Cb9K2UPKWZf(?*kOO}OlDOFKAmZ&?JIK9SB!$sd(4P_>wm56lFxXO&@b*C-=^SmnQ$$V}h<P^}mR&vc`Hd!)7sCz9HU!)GD_%p{-Xose8^2s6b-0i46-*$u{;vb*J*jtQ-58RQv#?IJe;o1dVf)z>!!WN0tI_G#xs=rEXj?0BI+y^Y(bGdFW^tFTw?&B?WDIU{5VCWdshXmLnG~Dp8T2+kWQ;1@@UI5)488S$?fh&=xLyM!;jZ&7>_xI$hfakR&~7%95>}xRqVi-=M3lasfuNee4C1T14PoO+1q+`v!yFktE;qm9Y<G!yRMcQr^neN=RdWC|6AHR;A(rM0h57wYH!^4F-qt|df?fjqjmoX62h-^^cP7Q4mwd=aH9u`{f_ACIf~#H}AM=E4d$=FreMA|MhK^%62IA?-Yk97?URxk3EW$=H3lZiFHTPKe(ny%j7pJT3swRJ*Uu@J9QY|Qz{=G*nn4{=hC|bfP2rEE;d_9Y&!?tQrKe|I8{YFf9Qdz^GWMOpETp*S4N->cnpqXf)|HZ?h10^!i<;GLScpQYgF9d`S7)}b(60-YtBtu65qfBHND^l3Et3l{+=m!Pwf=<ekL)}qrP+Ffm`qLcvx~IhcPE;Jc&6!XldEFO#|1F!tc-R{GKr3L5xG+c(7W||ehJH$bsX$D1yh=O6$8wlSZ$#i>kAx+GYcPoNqh>oIN{ch{2e0M(A|nA!V8WkAR$n)<IvLO+!{CT=mnEj4NV5;|BNEWPYMLk?$xDXR(|sJWG@p0=<EED}r%$89wQHaL`)uLPJucsod6a;fYw+4i*!DnGV=6z&+|pP(liEBjACLesb=m{nH{<-T3Jr|(2jJV_zj(!}1QdUuYgW<(_b|fi)(1}Q!At^r=@R?!oB=a|2LDK@>ti?H;#)6h)OW_nW_F2qZXc$lbTd;MGXN4_>0g5pfhe5p?bhzyxxSs>G&9<HPY-H01`jMO+D@jApjWOCPwqJZF^m)O0|i`5)2fcWs@gQXd>FN*xges#^ETpfXA76vjm@c+HV;`n5x3aR*7fdSR@>ayvW4^h2^(FoYJiLP)`nwwi^OGmcrJ25Z{YEsEyi=eSOPO8c&jXMi7eL$$nHgcoeNUGMHex>DL<mBB>*9?R%rtG=W7JpxWAlxjP-?q&#4SxVE6WMIY5cYql6q9@OfAd-C*MyhM1#L_x2FVK*-)E0G3j3<MqYC#Xdv_Q6w*d#~U?2lLC@+OR0J*lsBde^%Nj86t@2nMAmS<hGA>zf{UDQ!*MpI5eUTNHjlwsQ?5fYpseRDocv{Qw&KcFB@tFnVy#?~KV(cL4Cab-l1%S2FuO5Kd*fjm<Xi~KBP^y_B%u8&R$^D5{pmM|xz(W9CDaR|JuHa8LJH+|aN<BZai>I23g+)h{YAKyTWw1yd<Z@bGH;6y5b5ti*N`81bRvuaf|CZY!uVbo1v|ro5{5tm&Y7@jOt_|F^qryLK*4N?c~{u}&Dw48`5K^x53p3;{k5sV20<{qI*t^rG><yiw56Br(AxJ4Kw|B9vW3^uo;C=TB9c7S{c~r7v+h1UCEyU~UeZ~81jNM;E)?<5zxgga2uadhmrm0J0hwf@bS-(LrRSQ7>Utrinr+-j#gIga_awM!c>A_FF9qyFW%K2qqx^$S@{u;rkw+VDsgJXA*i&MhIZ#9q8#+S`;jxYqHYSCLPALt!kJEz^-oymZ1)!HE{}43aLQ(lF)m3RHY;kMaNEY2y!o>@hiswfV2Ut*iT=aNxcm^6V%f!w=P_0l*<t3Sops9#O0y^C)0)x=6thIRJq>vypxE1{$3X*BK#6xI8!CjpMk=GqTRE?u0=6#W0K15ai6qMW=9oUl~gHjyL;k!Jo3m+>lxZYM$YHse18*3}`Zc9^Mz+E*L>uwe##tzGwgT|ZsA5}_HSQ+q;CPY$DdiyYmB2=^fCRC(O0YB`_@4(K!!>pDwK{5v$;)~wY^f;v><2{|XU{s6Z2QZIvhGJs048%mIkR@(W#p12k8a+J(n_gvWM(D041?m1u;bl~qQOE8aG<pmFk&i*FVp86epv{B5vWIRI!X3_6?m^aIY5FT<#I*VVvQRc%9fI$fFc<cZuPXATGY5a62O>@=F=Cd~Z;##7W?|0GXhJBT9D_uA3)-#ELNUv!IYLkT!VIntklm>r+<7<LMLqs1zu5o;;T&Z~aNCL34?!5GEokrT6C#u;)sZ~?lq-i1pTQ1{vW`V{Isti=a3n5f4YM~_Ef;|`iS&|(=2JUqzxeDmNkVs6tHDX)_GSY>PK(Xs5T5EVL}CE|q$fT|Uy~?))E#oZbRKxrT!qCQ)!`SG+>yb=*9Lu0h-ek5o{$S_X1*2n3D6C+iKrG`#5l$wAP0|W4|=I{&(|DxN7+u`)30FhR|8QH`ntVG3E)DOwV}mvMClCkK*&Q00hiY&`)TZ14scN0?>?E6DZ55v2s0Qr+Vzfs+pF|UAKi!mqfg?==o&&Xa@A@ug!sZGpLwS9rA<qC84+IzDCx>%dls=71U<)#<^qA#;3|_1KfGi8L$3h=x?%A=9WW@|6Tmy82G8!USjB4d7IawhjQwc<*|r8cU-A;BtwS7tI9B0iD@*fZ!jcWe6da~}NGrWaRm6m(7PgBIKpn{lYV!zCQ$S2?n=i=p)8N<Pr7u1leXp*ZD`eTI0$|MX-12Yv7SJh<*8FQLP){;j`6I@-5q`?hx3E{iRhu+Fp@XY}CEd1+>RV40QF?4_OTiNqb<!@yHW0U(`Yyyu5G_E=%`fAtLZkYy`&BD5#NhtL2>+AZHMniuAn!!bE^xeq`#Gt$HXQNML8x|Qu9FR$=+<Wq;q3}&p@pun0>crd-n3lkd>yS`+|D}<vBg1`M4rn=L`c*ZU{%-;b`<vdQ@U+QQT?GA9<C?#PxHW|3~HGqqT$GHHGaP5CknO{>vZH;^~gYq(XLQK0g9*7El!xa9z6#YvsuscCo&cx^{AReE=pF&JB$k2@x!-cyxFyDG0RyzT**gMYqp0wOIZ1U`S$ZTU)>=`aWHIC=BCuKvoXkdD6&hsBXyZMJiG-Ow~%_Hhh%$b4y0M196q6ZA(4R5P!fJ<BQ*I(S@R04`71bJY(pa2=bRct{HTJb?8d$&W1zlN<#5(90b2euEETC>rDUU6`Ru+(ua&V1n7h_c>G6g&1xFX3nbgej-B%5`L;lb(Jy=UD$@UW)F(s5yd*@*%#=U@9TN*5n9J00FjgmFIJ;F@tIT4OP#4KtwBTP<EFTU0%RF|yEFoc}?h*GH36@lOdB+Q169#H8wCgCJY1*l5VRG2_^PS}48c~4d0_k5{skgW==1Sv)jLQ>ZN`X@lB5L^UcbsMCFXVZ0HT`L{W`D!z{A>rJe6g0utoU$y=ArAKChBUQE`A|Aya2#ufOK+&xrB@TEtJ#orr?!dFmB?^*HPet&G}~wmSf(Q?OrNOe<NCfp+k)C9fSDaNofH9(Bgs7|yV==;!?IyjHo_vI$OTV;k@|KJ+gi19;Vx%|tyi6b{|Q^FACiz$D>oE!(CuqiV}+mqI7MX4FgjdOU+{cSj3wJ(b`O(wEwKKIil4F`lh@XJqqr1luZ23==1)K^%@dDG?zDyxB9rDDX0#r9O1)OJ`bhyw1p7e&E7mXbn`q$&4(+-5h}MxTbzGrEOp_1oTR}4t)zS_vso$@nG!L{QLmU444{aXO*>@Sg$DSx4ntf7h0&Y#HS!aTQC<POKZ+zFYrhr-Q|8*N4_}%VemW2e3t9!f*rVe5e$te$awhE?&qkEA2K3u75EFmc%G)M&>Kr>%T0#A?jJgMnqy+!$pE3{8Zu~~~QQwd84y&5T!8=N&KrN~6lWdrgY6KZ+hRJooLu5T4tW_HrcLB*o`V?u^n2gOo)h1#BvE8{fZ<0Icbv%zdW<Fu_5qtgO_lOKh(IHZ<hJIVw97O|j1x>Vt*fwKaUU10Pl)c?ke9c3zw>Ybtmin15AS{gqG)<m7y`{vIceoI6;-Xt)oO~!J`1R}!L9CU*kpcI0T!DqR0UhLj&7Q43Bz8`)5p}JKYJN&$k(voZe3>nqM*WzC|FEH5%0r2fZ5w!(Ijjl8QY)Y|-->&c!3%?gmpaqR?ZXMt}(9?92jpm}p-~0b(Fd`+E#4F0Dc{M#NF#O@0v)_G(w9ob|U5auvgT#-mxhD`9>o)fK2_hhyx`7EGi0MbmDq(+wTC1a168tUbDC(k6uH(?4DPWRND0sX}_se&ty3835ioE-nI(>=W$xs%in91`E^w&>%8zb`{O+972lingXF77KF?N#!=R@DnX28@8o`gM$SNxVPrp9a$?Hf~lj?oFMPoa#I_r7!>E?Q1AuwbTJ$>%{@(rM~-g^4ZOCl!95KHNOO!gOoGQr?~T~P@Zq~quwc!HuNvBvCiZhZzhug%c88#qbf<T;E)vb)T6P7^f0ce+8_;O7qy}yzMuz`UL6}+>j6>t+Z}7bync)`G$ojSK3=4-9$7*$F-ynt!SGLfAw}mM$jcP5|2|8~>4shBLS=WKxG(t%GRkn+s;1Ng_%CPFf20J&RQKGW1=Bd9%L^5k?P$Y!zhMi2z8#e#DG6u7?3*_O!Rj@n%$(H5D4G!h#8<2S-7#2)Bib+G&0wqm)*t*oCblzp!3BJ84SU3bYh|<Wq}%R32%M<_xZ)?0mzH7>va(p?e%)b-s%6j&ufxB?Vhn*g#asla8}d&}#+)zvAs{{uy&~wl79@0E8U@|@{XbDCbsO=&W>u|2lj6KU6EpUcPUm;I+epUqUwM0apqBMkD<v0W%Nc|mne^&D=uV&JTuF$5X-yav0}52~%7DI$L+81mE~%~{&%2QtY%A0p(V#aJ^lYZWz~V|E_vQ`)jyMJr1XF1q40X;x$x8)izS@5{IDc6LTK=_*npr@UWcpbJf-6p|_{1VkYaa1yhjn5bf6vTZ-VG>zvFTyLM<`*p(Dq#UpRbX-fqcwo#8LKEqInY09pUh{Y;ygv6R@XH`qA=$oVR--P)PWJ9~U$n&{I4#rMpkdUDSr*{l8)p(H$0q`!;f(XR(ehpez;ncVSL6UxmB7qtUz(T>r)g;R-Oy&`brG1x)(XdC%d^EGAd$+dH`}i17aGrV!FMNxl=pp8rhXnL_kL9a~4&+1H=*_y3O9vDFhIfBaVZb3z2sOt&wzmXa}>sBo;ivxZ7ddMuua&fudt{GMBIas=3CuRjPy17#y%g6B|G<V;mfv^rk069V*6=r835#jd#2=0XbciHId)oOIX<?u(5O(BC$Ebh!edRkrk)xspB?Fp3uuyZmeZu}{YE9$ep3=HEEwRygyWh;BUIX2h#<K}D4y4U35IRs}zDCDBs*<R>Rr;`lJ-O6YA!OS+mX>D%1-3eQjJD4%b$`*P@YJp*~=@7vibfb2xzF>|K(T}>{RZhTQCtso99<@{*G%6aC<COZ)?$O>(kc<@V!2!ON*mCQ8jj6{=n=Z}xO944RaJhP+e{JQ;{9#7`v`5C2L(PCA{H?1SKb^IHgH<VetYKJtUXIHr}@=zOAgW%t8ooe$T-o~rkkjX>;BB8F0Lho(ke^vMWX72zaIW3?LN@wg#d@K-Y*QyTUMhUkvo~9Jxhk8P1U+m<QevZ!sJJ0n;>u_8qrf8@_A(046mMgk*ramAWtg1aAGO{KpqD@!W5}_{2R3DQOK7~M^5N@`?;F0j;5L_;`&c<cu(nLrMcD!EUngB-H?|GU!<z}LpKu;BI;4LHUsBg(9CvPn|rMse+#JZjGJ$6>+jPU;?gmHHp{uANNhi2(6!O-ON`i+*;PHvK@><$v>0QSy3K6-)y=Cgs_)C*o7zx7WVwH`mgP*Ey<!n`itcS|t!4ox1NYvKBs#1{vk7Fo1`#WO3>2JW9tEy<SooYP@2)C8ge;|G>l`(7G<@GTvSBf2CDsj_1_`xF3{rZ1$EuRxFu5=COLS1Myd_U&dHQN2NP)WDG<_{8x4<GANsJgds<)L<i*9K&hIR^VEj0%5RD$GkFDlsJ;|OoeKz-aySGAq+%0EwfA?VI5BR`_YiT8Yx6c`!gKzCfwim4nnQ73@~{IfA;QqjNLL|oVVxWy8o)n?cOL|wXmpYh;!zXUHKu!74V}^h>HT}<=66A<j_U9K2mx})U<Pr)X%R#OjwYXav}M%66mNE06(1NOCPyB<?LMtt#B7rtN77ovqc~E@Moc0H1cc5i<fTD_K<YfpUMCPxLLgpc|?Z)orFo}b6jRM-g!Kl9<ihY?t`dJk1$2j^G$K=uh(BdxlV%dWKKFLehyj5fy$HBu&}Mo98aio+M${t9xhh<3pO~-%&i@^o)PLhVq5sS_4r?De4zW6SJ!Tu0@}SIzIWZ&N(^$xxtRuB4ou|l`D0rb7}43X(Rwg4)Q(Qzoa=xzQ;FY|Jyg>4|6i)u)My~F7g+_d$sBUm5Dc0<5+>(c67569QZ)_VP$5ScM8ZCqxPmAGDnp2Id$?Wc4T0t6_EF10O8(a_SG88;_k=P=Euvt^AY8TKWHk}(vVsGISRw$@{wN9-k>%I=kNo&ot@!X~6EPOmy_GN|8Nnk|mg&~*c~rb%oWL3-&hDC%ml~+r6aqqzF~{~R$ar!7GA|=|*eRLZ+CmSGB_GwY3J$}DfWEt26HvE4JiKI(LNAY=FS7PaqBzb?nH8{eY{q1v9I%YljjTdxvtC!$&e9sko0Vj_9DcE~hu-4%9wUI$$4Dsb)lS7cViT8&weJGyjZ1a7U~E_`<K@*epS<V_f*+v;$w)J)CDm>#{K7D6U(=anBt|+H6KBDaz@Y;6#)G~7WfEZPjSN0Y7vBId`KNw{_igC<<m$3_ksM>|lV?Z11~M>-3ItosYpH1$Y;N7zN6xvBt?Zyt#w+3R@2-Uz{Kn%C7!(IPiP43jOVZ6@{F~=-j<I;4hHXhlY`u!)c7<Og;u|NHs8{(I0)rAZ(N+(Re8FcpHgIK|#S2<_yHYZ$m0|~-0lcPoWr8=;#$q*%;+cza{>APeE*mb;Mcj=nw*eTv3UFkZMz7Pjl7%2gtDGjnZs5&@H%fal5l}SNf&`?D6p*^(&hRu!i@w}=ZbA)u{5QcA9u|WpJkI{!48C(hNtf}#I0~TaFa|+A`U?%){MHOSoCKYmA>TVeL8yd?JJOD_PLIt49n7kKp2k!xz{K5$6@+Ueuhn_i5T@Uqg~*i`zFmbDg0Mt<rFnLZKOF}9FGm`CMw-?@`cNd4yrne@qqj}^^&M9XnjoJ%N9e&=4uy7n9Q@0gcltJ~{9%Iv@IN3KJaX3)jt)EYf&($BD?W&52?Mc+G=MdB+E%;dQ=Gg<eGO*x`rs{D|1))B@@A1A5b^PqITb++vuVXcmm=abPw{yki4)3*L!MvBJcdj0na9r6`AY=$viA4yzC7|_%cBg_J=_jh7?gu}5oAQJRAC2Uw{1}2ZHSNKxZuB3DxL|%YTb6U(Z5ara@iYBgCZOspD8F2H?eK33&F39ynVj$2tLcgyOM73HpLlx8{3+k3n=v`BH!~czUm%+FFQlwR2?ADI%*K`mteQ1&G>jM`k;`^#BpeE#;h#`0p5X=C#kC!PF!w)nhZ}tN|OTfV@$M(qamJC0-c~ba~LQn^yIvXO@#@-?<f!HJ{1d{1XV)%=xpPnZV%#yf@q@Ca2XiM>Fog*QHwkR9*1N;+dQ^S?mA4u+S{44HB^mU^|x%0(%H2qqLlB{ygI(z<F3#!@{rBry?v|28Jy+oVY_XUK#>Z??*R;bmlKKE5vtT+j{+1u(ijd-_%1Il)fON5ex@CfNgpV`8~xnyiH}Mm`-5bnm*=))rnWUNDmXT6$7zXdvMTMQaXtj{W!?h9!Y`g_D+$w?$v8}r6yL~0k)k~v5Jdy$8PJ0;h$}MvO?-qy9L+4=qDO(@i{q>1MLd#C^}SH%`T6|>%H&QM`kvc^m>t?{`&i}7j=~Z|z~SxMl^p26(O^3gvX{2f%S@<x^6EoZ%SNtVql@;Pjz1QS$^fMcrJqe!Y_!Wj;HK)uM6b7O6|s4F$g57dZXAJbPWTxH4&;fcvo=%%by6-zn4pmA%{uBvX;xY`=(qcrATck|x5^bzEo?xue&=-~Iw(tSRQxVZ2V(qcFEdf1GYc4O4Y0DJ0`OJ?2Qc6vH-}oYh??x|7v^;y;fAwb@xM4<^B>%`w<~!h+e{RKr*DlM>RDJyg(?A}04q7F-bX1p%VhY7=`J@woF1bqNbW(9t|U^BkS3VDu4&*(4VaL9s)}aQF=*15!+mj1K<ay6OG63G<%qdM6C~Ux>AU^f5X>s`B}hmFN2_d*riz?M+7Hcv1e_$pXA_J)V2T+&f9GzVhgW2$Esp&X^t*nS65euLF4f)ER62jKob^^?g8RyNVFT*6*K?mMWhAZWdjoM)(}?}%8>gkU0wUXIKJ`of+K_Df)lIO43Mo{9#zN@6M^6isDMHbQ&P!yxL7v$f`N+UcCDl7Dz#)KY;6T|35F;6!o_?bq%-c!$YGlubIhw-w$PzjGnr}j?co(L~EoX_<o>_KY>VrFjhW07{6aq-?=!v<4#Un}$>wTQ1GUkybb`^22$oQ-^$6p2)h1#=UGq*`Us&P>wVwG)wu$U<nJr71}f8wE`lT$~iPPLq-Pfb}YWx;IFp+WK80+p;L5io8<IOqtnC=C{X9sy*EDLAac#O?+K_ddT90RE?wn!r%bNOp0FDoB3w%_XD_K~n#L8teXQ<;zUtPhux`Wv-6(RqB`=(Lt!i=!A#XHo>x(<z$>dZilazikxto;t==Uo|PFqw(%bdy>%C7LBWK$oh6F`(U=AR$0v(v27z5fo0Y9P(O6xx*DC(k5s2@3cwS2~rb;fjK6Ied>kbJe-M$5#Zyg_xWi@oT(1uqzC2JCMuqaQR9Ijvqg=3K0Et@*Di~H)jrD>!8k16sflW!_8R<jI*+b3j^g;<M<BsT?IPt+n9?wJZsJmJaT6H!YB6s1ZV<;4-S?-)G&P=HFR=Jr>BzxGtl!1hs(p&7=EF<v3f@$xb870aCBNePl+O*n2rs#`yC`iM168I{js^kAH*k!oTT;SB5+mQ%0PzRDAmEW*h*)xVb9oaa&UT`)CX4%oKH+gx?>X3vr7YAurCb>#$kP$OGfnqUdPi+85N9rb~#N5t;+A9DnSu(3cJ`+<jOzP}5MBQa1&(FcVXD>I|YW`APt=dhzS;(t)73gZ){2Dc)O0C`i1(L2IBcs3OMLPy_~nf#)t8p&xrqjCgG41f-hWjru^Iu8mOONfY#;T5S}m(yIhNvD>h2>>e@I3BeHnM-;v93kQV;>|cN0V?$a=On6)5J<I<i8EtH^nF6RL)mctUX)1JykG(a&k$lmNrM6fefI<kce!PQLQf0aVe-6MW(VbXMAIq<R_fFGP_F_7U4`5pCDENrO|Oa?<+6QBSp$VmbN!};e4W52OZR38CsiS&IoFjO(~qO!u{!#e#{>I4;(3a8PK-68_~2x|q5H^nq?yKbzXxfeD-f`ZRUS*S=0-V!i-cq(&>k!-&W~A0S;2@B3{@cv=zZ%%UHbMmx=q!LyHMmrj^@>*+7r<l%AAFw?qCqpNb|VFz2PG`4xG$S?UBa>X37FG9EBYLn;R%IZ!%ke>dK(4iYNkwL*pxG?JIHdfmiswEh1kYu7JxHoN8ADh3XwStRS_je7nT%BE)ox$92VWcXZ_xt1AXOa=H?>VXk1VIb@qRLwopLEa+DK)-SB1!$2$uk<A@xsXgE1mi-}+VU<@>LUx-Lp(Y?c;ExY)sek}cM}p9FkmCu=C4qvRBmLPVKfjU*55=Hmc;m)-dWsKN=LF3k0{!)_qe^TeOMA35j}d`rd_=&bo(V>~lg4@1_?=#<lS@8Ca^0#uH<qPY>2<;oq)lFeq}{#>=7DWtN@KX7RVODo>oYS{LZ%hQ$leKH$VLNH)TR-@_bG>)T{87L@OS`I5q53#?XaXV9hs>bp0BZ3vA=@B$BNy2_!zvoire+@tsRuXHtQ%n{~G90%6seg8v&j<nM+Um*>5VAZ~mg#KY9b!$W6^ACN)yJyP*?=?C4L*3`#@rKG@LGPrJ!vWwa-B3UU6WW!6oaL4BsmV^UqW2^WB|f`ty0^HLkHtFYcA%j4X~0bL2esfFT;4a;MxJ!4qi@J^Std10X2SX7m~Xs=9e3j(A0Q9GpOc(k|C+NH8-=nO~kp-><P^-rX2{42UDR5H0&(0{|K?gD`3Hq0?{G;|J-94W_(2p(bPjT|ZzW(fjhL)q1ITq})5?|`Nnb2-<Gg0uSTZrsdctB$t0KDNXd<k3zcHfrG|`npe*HofLe!ePw7DY}8UePi~O1eE$m&>9a#Et@ga3zj?<x~UcKv85L+{^hy2@LIc*;->JS79Vfr5@B&$0PFreVjA?tT*&m5m7YTF12qmawClY!a-0kMGx)zgk#v9UFUH(O{B<&1@xH_Bb<s0yOQ>$L8nhKa-1nAz*g#hf2q`QXal?bm+}ATS(<oq(8dnx02mSQ)5c|d)oI%FAL82&DQ$}M1*rY8$MW1ER$u@Ou2*A{0JCuA?L1oa}4x%sKgb=`(bKNRiByg!ibW=}>V?t;xL<wDOgiv8dd|3cvu_GZ&Y?k!j1ow5}6a}S{jlKv{7P}q(CAgwfU1p<n)zu})iLQD!9jL-<59C~WjeEJL2hr7usT5F6rVvn!_Z7sy()}!GNv71y7clsj6k(f2Z-m~OgD)aS=mx?37LGKt7HX53Q;`od53SY~M3a*ri$?m%2tJp1(6x!Ey>JPkJ7Pk!x+u7DL!{_MZ4%wJwAOx4k~79$bq7%i3bUVxkjZGQ6dEnNQObz;5o8Hyu2eu}8ow%Y6rEJUZ(A8W)ayirdMPV&F&LgvMxb*=$hOO4&M6&oyYITk9qj=23<-jQFV#&ieJNS2avMjVjcwX1lgAuQ9>jb>9f%y?)@hTPaSQ?)4G2=jb2=+2u)kr8=lz&lW&^o7Da*(DD{iavB*L5A7pU@JkP<`PC2+?mqpfg^=%M5D3bVZ=A#i;+#M+!GWb$ILC_o_L^FsvKslVaOMr2Ddc7<?1pMw`l$8%1N4j3CUM0*K-qc}0fqdnL6_7!e)*k9akW6ih~$+T~&KeOF|zqmih8{o6L>}A`BjqC<Lg?EZLvD|P4ZX@&hpe}^~EbO55WW38Z^oc!RM43*iufM7omjc?2tmK8Cj5!@|n;|1JgJ@gU+PfMaL3PX!ih$uCcr)P%jc*$FAzPi9`XmT-#mF#@Zq%zGys)<_Sxb=#<`ck;T^I&)e4T4!iW}^+&675+@Z;48hf~9rI6Hz%vS_V!9G2K74bS1a^}-DFpVq{&#KXyOF(WePy4>|cCtGZ@3%r$ZVTAA7@dtD{aENSGgo3RJ*)dtjawAjU!o*wag*hV=lay8;*!qf=C<))St6SQulXFDiKdGRuV-N80eox?#MESouFas3gj@L9dHhIJ@N^aI@>_JE^8nDUhn;2r(>zY=b;D#dAGRyT>sb(f;&0sR4Z~}Q-Z9p$=BXR-`ISqw{CX`Sr<fAVI5%z$oB8S{3h5BmnPDz#oo)jt`t{nG8e30I#X@y0~sw4M51*rVO&ntn-5WeBrIOenN<Ah^ZHSN)36<*Log_e8Onq(MSPF_P~UHpcilP_l*JB<W%E(aC`MWV8nJTGyd(7<8=C+J^GdiSiAb;c68C5XYeNtt3sY_^BwOVsdT@n_tQ7T8BF6$(K7fJvM28j!|7`**mTuT6G=79PAEX~G<paCJsrS&v9-BTnHlgVZ@ggOL!TcNks&2S#vzV7%b6N!>1j3;)<4Y|LIz3U=HaE9_JBtDwaVG+&}qd!bBF7`FUO@ZY>XH8OLa#eHGQZP^d95w$M0cgV5_b>&l^@qq@^XpaAHm3GVEM7V_-+7AuAerd*A7tu|O6yl-2;&>*E)zlX&?4(I!9OGap5viC~yfH(GWa8;~Np$Sn-m|ku$u`s6Zfi6|i8C?`6fyN637+o4m<;2959dc@ug`w~Ex!q6zggVhC82BKH=W!MmMT^9weK68B=D_Z$AF7--<9C}S6{6woC9e~DosfIY{Mu0JUbj8I*K6soIdNDCvUp<R06?#!kmDi82LLD+Mgc%MaIvY3#~7SMEk=09<=%Ocz5(Mtqn_RoeTjV4A5Clm;(L}kQ3gSNdC>Or4;TJol}SHR&7mHCH#sYb#%8A2!MrT&k_iNGCo6PRtH%-=Div`q<{Sg=`%#7j73hA-`YA~DlDT^On|UoF&W03$W-N)iidV_6gh}@J(FMn;~Mlgk@DZma9gv(y8r~rBi43_h*06tOHHbblV16OI*bDNLCZ3+)GJv?3HMeKXOB-v)7I8;S4=d|yD`_H29;dp`71Vk!Q-^cqk44V9}XH|?OAz3N>i+xdwVR=hS*ALnU|i%oVy>K!razWi^;EMA3}vfN>sq2x3Ukjh7HIzS<Oei3Wq9}d3M*59>Olsn$z0}!5~a%H<JdtqH+p=Uha3MFC9(^BIo)kaWwaZO5BPFh}#LVb}l74V=nokA~JHqw>PQU#QRFKL^n(!$aDuG6FsM-zidXUX2nq_CxEiuymE@i7P}F}d<}Q1DF-}te|DNauw<~mLC3u&59j<=a*J(l@2fSYCN)CIkO>+0*~-X4&<TBPRp057PlFY2XfT6GuTgjEH6s3YUT1{l-LGnmGuY`MFxIP37k@wb>hXg+iO}bw<W8A_!{SUKg0QLw*sP?o22m6UFaeA@(_@g>p0$2cYjX_wL~cbj+dPu?(>{7fV(Nfq#=L$XMq|CQDU?J_>AgCn{?$Rv5992Nt@|03?^trFhs{XOj5J^ok1KskglB!@y~(w#9BBPxEGbe?61sd9eUHId$x&0~%PIc1+XWZzH9;YuG1d5Wv+UowH|&B1!Y1<21tJ6zC079kz1|z00@R#}Gmsf@hRpQYT>nBg_>M>U8r)R*L4OI~k5vv4ER$sPD23{2eR&Ga6H=POek98hcT3}lj#*1gFo2VU{Jomo3@t<}vBuw`6KvEow9KF-CFE+u5|^tlTb8<7cZqMU<`+PMD%^g+anLhCZ|R>dmAEvLO*(>H`OgnkSwYtCfRB|q+1jd)&@HLf4um?HVJP{Gg9_=?{cXR7Jnk22+M;L?yj%ra!Kj@U1ch>bcmic`*sC)8UZzv~O=njY7ex~q{Fx<uZnGPCu~VWq>d7UA*C;X<&Q-qQ(bhPbvJ|V1dfo;i`UI33fM8Z$J4Tfe{gX;p*M31K*28jrJIWLkob{qZP?8!SAehpsnIP<#r$;k3M|NDTjy3}8+dEM%%YUsu{!IrRtwc}_qZ<{=EAXN9y46zD%L`Ru4%xjO{&C;0S_#^`>GvDtv5E_&-R$xS_^dlCs7x`!unX0x)$K*B$+#bE8|?jI(7aqC-Pm5R7eHZ(=$MNm=g6XYrNIJnY#scTEL9?Z7b$Q9(5em1jPBkRi>|rsD`*@};SnkJR5Uo{R+@_AJ=N8yU|_;nsi{ik;3eyMPm`socx+Qj5N<>Q*<Q+(1fW=)u%O=rpCje{;1aC7G9Z-r{$}-3EIxZbwZL*Q*rdAqtLh8k*HI1S52(fyYPcDsPV0f8kVH7LKpg2Ikl_j!`46_zwE;c{%Ba(vrkM%JFy!R4nD8<niCJi7%f}!~Mo<Hp{792yxp&i<Ptin;Q+k*of0R$=*6sogvD@4PS!!V@N5fqe{s<?Q2xU87|Gzs1x8?cei-1i@r9xwV(lLk^zMP}0Q<of4%u<a-zKpK=v2ayZaW@-mFQsRm>dtH~9L4>^%`GE>aq-I#ZbR5ar80Q-1KyloiDv#E8&t2l;XHP57AD=C8SC(|Xg-Ku0@cF7ZjB-SEcdHyVL0>X*{p>*7HMFOiA9yf78wCxC$kji(ZIUV5>((%{o9)hA8Kfswp+FevQH7xY;=jkeRr@1p~KKW*uALHaL_u5)Jw1emtIj#+fwo=Jvh3()m!Icgt>b{rD(Yq5~JcYx^mmp>P^tESKuXTc*V}wes!3y(iiEO$Y2^QjhD8lbA?xtg3iAD56p=30<R1z&uL{7gv%awbAw+eU^V_Xru2ci5D{F`SQ`O>tg*k#uHF4R5#=a>Kv@)4%x1dWxPoV;2RQwlHgbr-+pAumh){?MSI*F>VmoLw&X7N^W4|!4A#j=UmafTTW6E!!{k{<KwXH&sd~yeDL$a(+CMS_XSRfXG6wIJO9yl9wX#c2)p=;}S5EH0{S(Ux>;_}Iy4+@KMq_35T;QTEe`$%8MoVT4BWXBJ@lt6kH>oo?5F`7eh>6%qJXvt0GWm*8PBMaoQw20Z1Gf4xq9YhT}KrI?Dg9LF}*cozMtig_IZXXe^h~2B=8`J19Rx$XPTZ~5LT5;*_8yd5gr&{4xd_XB=GsA{?d4pCJD^OAp%e=obzFS_uQZytuzurRyHx0vs@k7LPSV4hC=<CAy<S$cnzn-hKsYSC015DwwRo@;qnx9ooeQB98ZS>Us9nJNcq$V&F?hO=aBP(08oQDzzG1wFgLu+v{plj>ehG}FxeCX=BYQZN5s9X(?0Dqnq2X+z^;oiHCgm4D9IAa!`>a41dKYtJ<#bF19NJej-LZhwHRndGm*4fM)wTzbvRC!?gTn{N-eK}VT@>I+VSIJ43Zam_2fZGn;65A3mIu~B;@&IaX4L0afiHIAcfGjQc+|4mluKbZ`uz-G0mR0}22rbPSvo%YI*wt(|m#Q?pEhJE9c4E7i7;KeB9J*hvW0_Nhhuj6<L1XMxn=+&hq|c~W?C*D+B7-TueSp)C?z+phCLonnUuK=`mZ>iQzyuYLIlvV3MW$bcjW<Z5%kfKn+!VO2KaCv|tD1f@^`X9ae47o-wC$~|&eXra-leTg{RkJs2qas{6wvUCHqPZ`_v28?Vw?)k;wBB|SY3X5f%BQL17kXA<SEN+{ze!j^293g{K@DDu}qmrj0#}nMBU?IT<@gs=)Q`EWH+21mDEt9HO5!lWWtqSD98|Dx*=A+U2_~&Ts!DPWCQd0v~V;U=29e$kZ0`5E<}10PL&@0UL7<g=dlA_BfA|Zg>Y=I;lgo^yrtGJ6c^Cez7$lamByY4I$zA)EH(=EqTT3Tr4ScZP0d`mun}gsOg8<Ot%Mm%>S)NU3X{7vVp^YV4gin)Bok3k*1rudmZEZS6lG&e-(e6nUazEG=5))*tNLXqvd#7=AO(Jk88ZHp#(t_Z3gb3lbw<+KcDS<Qoe)1+x&e?zeEfG<{3uOYj=rPFz4(js{lV^H)TC<t3rCE9G4IP^(b26cYJrt;7JTNiOBjsaD3j`x`4Dx|@M-mJq<nMrn+o?mPQwl&oSUzVhatZDJ8)t`m!)pE$Tx-ev{Qep*;W+k63g$!DnHBFKBPRxe0lc;QQ(A2@qML3JR{+6^D~@_Jiv06OovAtN8WCucN3X4!bGcMwy@B<5kG#Czd0-8R>|IzW^jSX9fx%M*|J|AEUvwWC<>SvKFU=1=w>?Y@$%Ce7EscFi4b8o*P<65w%M%Yt~gq$fRAYq<>2>(a|1eGU<$9KmKLXU!#dS^HbPxNbrNkbCePpqV<ua~CkSJP3JRmD+X!k(#;$h)ajuTW6Ici;OmpU7ln611050)=(p!;uWiU#}e`<8Va(3~<QoKaG7i)|@(_<H`)%uP_1WDV|Ys9@ITwum*c7r{HUX#rv-F5D_iCurchGtViy<@=2J0i*BF$)yms=%iBmc}&OyQkm4T)))d@d^yR{Q;myg!^rZQ#J5>tg7hP80C4HuB6d~z1J4g&@l7yZ&WWlu(uS6M7AiCiC+kCXQD0YInZ@w0UjFMI^vUF`MLzJkkj=YLfT^3sIF@+byy?@vB>3jvJ8PG2Sp6keNHW(M;XA|nNFheE({bljFahLxPBWB%SFMHRsX~vx+2bt85gpvB!#SdL1VTDmYYK*7H-+~{Dmo&m?iNyx=xHRLs7NKjMTUGDFk$Lar$V_KK9yFE+Cs=9`uR^P7nOYM(4W_I~b;7J*+#moXTtRab5gUvOG?l!+FOp8tl4wO)Q@2!fkc{zrRdbna+Qj9Shi3L7E$s87Wh5%ag}htDS3Fn@K6)b|L<6_JN`GOvEQF#q5s6BTTo62X6^0cE#uZcVLcgI3e=@ta~LlT44+j?Vry;u3flT$&9I3<|{%2lMF`nePY>vw^*xGY(x;@=mUKpm*uebae{oTN(lvu5RRybKudRp(*k`2Bi9^0&e}X|G@wzdjuw&suwB&*WNf%AMC`$b9y;|L0W;H&ysGLroys17r0R0q?<8q$wup%iZPvOKWSuFKvfF5%<IDi%&Qhwh5TpB>7a%sNldrhW2EKErATD7@UCTPvQ*Z!VWB8~G;C8kT=_g}!R(T+iT~m^Oy~y(f5cW1LH%#4!F@uskKu1j4)iQpenyz{VXGNgb$rsx%mI{t;g^Sgs9)s%STC7saM~4Fch2Fvc7|i2V@iM#48+YO&)>)zK{tSpnVZzgjd-e>$R=Nahpdy6z4NwCB|A)LKdt0=CDc9l`Zju;wR_gHz)YyWOJ;5RbfZji#&x6+?lkIwecT<1$8c6|H%6jyi9{XJJZcXHImLSLR+Hj*N11skUs};{j!VN_GSgOezKo_Kr%^k$KQGiw6?+7u79KaixUXsX2bF%joQHR?3UynlfRh6LCp9*0R{Ak8>Q$5Tdpto_S>_HWZh9E~f@A9IdBU_WdvBC*Uto=w_qSGN~W)=vTqPC2ot;u<b@)E|J(VX0ZYklY?&!;(UML6w5Y*$UNDka`%yOiBv|9@3UtXQuL1=NiYB9NCbO_)4U8dCq`a>c`5uo1eZ2qL~t>CRs_j)Kim{7!y5WNcg@-$EUn2SiT<E1Wme6Rec4@@qNo;?&`+i(MRE;{wvK$Pyk>&U%Pti&hMe>bP9u79{u>F%oBzV1;T0$(#g(9CC|og(%>Ozd^SCTU582JhG9tGL|K>xZG%!QV!T)9aFzXQ;c9P)BSNN^#an2eQ`N#EbR~~ZM_VRb`=!@GDL{h@3}<-nfYjmaILN>Lof|aoGGO}@d?Xx0ADK{`MhnWWj`;Ly2PSZunq?j0ONg*mnlW0{mC%v6uGvX*(`|_Q+z&_8C#p-q<WaB!?OrIV6Y86c8NhCB=|C(va1J-SE7UW{7b_l&Lb>cH1<sXCwv$+n*MK;O7u%~AdJ6vSB#2_=H|CHdVS}E2NbE!yz99fy(A>bsc`{Vnq>h3YVuTx23GhcW<+26HXBp<oIvM^qb`molNhGOF^0-w?qYR#^}9t`_988CDY!JfaO)WF293_Hd_^1>!s;#A#J?}bI-XLLk{6R>A^{99=@zy7i^4et*kzH!=TCihAw~J^^W56wF5{*3ibbwPAUopfmmz=oZe)<CvA=XulqsWbPXQ?JJ_elbvWrIzp|}$t{0|wh*aV?l-71Fx<s)YbzSyR}p+%-xue%X1un@mUs(;!vL{d25_%4A+fOU=kV7=G$?q`f{*r~<fwogg~*v15QCIoGwL>lJybhFVDIS|ZBAku?gE`Wzdt@s&EbX(~h$AZvOgv7T(ggDyb|6yLP2yOYmw_r~*v&(5q4xdnVc-$js9YutjxF|`vD-80*>BQR!LyCahv<sxC;;vE<c=1wch=$FXFmQ!yd+n7Snv>Utg$ecB;u;e(`bpZevQt%;M#axn`XlP$({Q2w0u%~`Q1)Jnwfe(5^p~%0;_K`0(YXGhg~)2fB^GQprnt|NBZ+`&DCYCOL1{s5D}=|o)O8LihH+4m3#ZR3Jdg*7ouw!=UWbK8__YA|3l#j$o_t8)iE3mJ@~#OX>s<0LbcDS1%0xDCjRA{j_}cq%@rq4|6$ta;1P!pjw|gF-cVrq2*hrBqI!j=Gm#Vg!Oc2=|V69`4oo;(nhv1?h86Bl1WwvA+gU0j6NTFMH9(^4r{lSAYG8cFAkx)a_xxB=a*-dDJ*=~nS)i=E1Au`gTS;B#Dj~mgWD8k!8use>_Q`-iYH#Nc-u33b+IN<%imVBQJfSnQzaN936j4+X(!LkVE@f9WfOg$2EbRmQclEi3w4JALvP<K!iW@RfETEF%FiH$Tf<(6$gJReS2Gz6Q}-rqPZ6j68D8~Hj;_iA$_6>f~T=L&`|>oU5@$n#8mW;YpU4aj+HSY!cyUJyEKLL3U^mxM7=uxoKqp|O1SnIqE%1s5tuybZ)k`vu1iLib^i!dj7z_=N)`mU1M}gHP8M3F;%^lTikQJxhj3vpA6GR?VaoVU&RP%tYZ52qCAP@X+-;^sV#6?rF_0rQ%;^Jx?EJT^+?bK!UUl6_sgg%4d#%45xRn)KPWK0R54*X_lJRVBl6;Im~P(jz}sTeSzq_u)!Bw_37dL>TUz_MIDk?Og|v3+n@mKAjX;K2!|A=6NY>2$nB;cq;XNZm!sVn8E`EtmHauOG?TjB)MRq{{?g<Ih+oYoL%^v>X&{XZQNHtxaA<2HM*d&Sl4XoV7aD&8haXnKvNsO&lpzT@KL(Ee@iBnvkG`zPbFbg^@`>$A2+$&gU6T1=0nXtl4x`Jur3a|CXNwHGL=MF1fE6q7Dorn?Cq0W^jSU9tn*{rG!CwJ6>wA~?!EVF{Cm5SlM4`&}$P=^&tn?DKD}sfNBTQc9l$`1RQbcGUO-tw>8vuIChZyTjn<Xh|mzXLJ#$k8qDg+(j4*#h$3iR+TQVj;&0-`w=hT7jKlIp_gD2VDrk)jLAi`#vlG6h+2YMX~u5o-HY=$DT{2N+LCs^KzP4bbs4S{`4y7sT!B@z-;WQL>Lx@}Uc16NWoG%yhsC3~-?#UC-IX2tkTk;{-p5@aYYX$~Nh1;>Hu)JB3?jj(iBSJ<6#eGqSfMp;{!{hq%&oAdjN79^QFbwZ?0<lnU>fS+oZ1?7B8guN1$g#pC_HRiC`8C{U~$<i%{0AN{K1!tdmRagcl3MI!`t%-O*kIc@$ywM4Y~pm^}pm1NJQ^hoT-Y&vG%E}MH`y$Cfpf^YNf+8g_Gr6Na~(lhqle*_yI)qP{a53_lURPk-(61l4v;N&2Ypc4r@(6CE}Y76}%Ru0NdEIp|;YAV~!TjFx)x5HsA>=~X&j{=~F;8f{V7e3DI_StkPG7Q$FZ~i60Q!PL>P%e&#UcICcpGt=;Z2vS=ktUW@tY=-_GFWiyqeZ@N)ogz7p}%w|%{%QVMru(4yG~{=4qfbEC=M7_%aS3?=*EACY{-?;An1iF2M2=|g|=)7L^+W0M#b%JEbO_ZPRsm~0I?sJi&O51ElZl5qxKJis}<vnrda5r_}fN2E!e-|839sWTXm5uidDlyOzX_!=O|ljw3!p}-o7gwyXm<GU5#ByjJ1%exlJ&dY)~_@RIf18vW@O7WZ=o<C`*UUo>G$yChTuKRY|v^j4ZSKeX9X-pmZHVHwy+L!W9Cer4L=QU*G%UULS5u_ToN;q^CS-*^zLpd7UHP)1+j>X0>D)a*B8E<{83jYLN77Brvub_A^<1wz>a{_(VSXvZsF-`@p`CfaYNxvS~CEgPV>DcR`@GdYBkuD8hQ(ffUd7rNAMr^idF~q{12<3H_YhWg}i>BOv~hIR3>TdW1FOCHZQz+Gd4#ArlyaF{JDKf@f$b)$3zL>}rwZfL=nCMH&z2G2Mp~7-09hZ+mqQOI-y8O8JDjZN;_2nskF)Izd73l^4#t^FHF2TWliYoF&Wy2=Gh1*-6_b&&c<ypAL40xP9?C(P{Z@`Y7cfz~+wt2^M^Dmy~u)9?98hk+XG2Bame%(1J_{3<s}oQQJ{+5WU?k7YGphaa73hBiJ0}5y}OoU9d8x{oyOn!f(J)iPWkLnzSyX<!57O?b!<EL5r`k4WZ~(QP#i=HTcUK^9^QbJ{hp5(iS=Y%WR`kh}h1AZH3+tN6C<p2U?`mGkvDVe}WA%Yllo`BD!Gwy8w%*pTs;+KJbXMhVcCf6-gIn-<%*}U7_(s0!mF0Jb-}C@&m7f&{yRi^x_{oDV7J8K&E%DU$p5FVoA6w?cK9)<$A*`Wb!h;HQa>DKTeblE2Uxy&Uz>jk>w_>y&&!oC`%es?yf&R-`gk-;fQM4p6fFJ=u-x5A2*vk$5IKp(cA{_8`Fjce@iAHX9s((qu4+JrA04S>3lb`&xE#Fg9A1`2-Q6GSX7a)9Bqu0H}B+RX%jHeQ9%zxOjtK`s!lvCn*~;e8%H7T7md4Ak1d%+na<F=;`tFiuj5{JNl~MwD3PL0!#edJPgz@jg4tB6lWD|r9fgu(LOP-4Lkt<qbvToh;MlgnLftNohKv6r>lHc*^|Uj@;jmPnI$SP`p5#viU*<BTIy;i!<vl?))hRD)O4$nQ0V~S9SCxTNN2bWEc=fq=fgR}#w8uJF)THEp>l_m)o$Knutp!@m?dBi#esquHCkL29P%#i(BO~k+y(9B1VdO&-gd=NGXD18q4#(S0$sw%;N;{rwq_Vx#U;zS#r(dGzs^8$GrT>T%V~|iXAmWutUMt$s7|pKsFgFN`GT+nI#iaiP*T6^Lxwyfia7#2kM+k$&e$UE>#jr^ks;;(Vle|4FF_8C0l{61zxrW*)uyXxSl!|!E+?$j+&gjKEIFiB`!LT%Aj2@%DtQwY7q+Ymgn7h;jqIGu-f7WvNI20bkxLwLPYit`Nm#gU$#Ec_|LnxZ3$js(W4g`zj5V#rIJi29m9Dhxn%Qr1=pxJR(@r~pR>C-((ize{d(bF>p(#>^zr3Ao+Q#eo{-3Ms`Np^?Fr9_7<(~5iqrGIFRj$Sz9ciK<DfX4D^3aGTZP2}crzR*9_UughN_k8xNT`1<T60?2j6`!N;hhI;q48om%yfB9CHSL|HhVz>RLQ;xGDbIu^V`GI~f<X`;w|P&!WWP@xOgI{5D?M8Ert|v?u@H8_2-7a1@>v|Y9}o>#-B_O>blLSNV!&KHtN1*mI|C90U41xZh<96S7{uO7v^tW-+k$%oczU&hr#63`s=??BcUf*VR-ITF<@Lnqs&W_Gx&x%W%;i$75r^ql%OO2%p{<oIGxv1}V+n@`ru`my<;BbQN(Zi0)~FU~X)R7yRXw@PO35Ek+HAQTQyB~z1R4O*E=JH!hN=yK1Oov(VDK?w124=IZ5=Y=dx~SQZClk&K$q3$W~`30@|l;(8qZPQ@x!oFBC@-CrzA~CNbB}p;s9Sf3a&OF<^t;i)dD4c?CS@HncA+)aN^g6R%;TSPG_sCI!xGf^+RiIwf2mi6>l)qiCMyeEtW4}Xp;xDAypQPW~n5&RAp7?e3!6uBWv)!I6<bmUYx+A1FD_vbV~c!qGBwf`V9{ksPaVuvq*TMhw5}%iAqFhY{fd2)tK&T9g3Rx0Y>|LK9w<?4OM7x>w|qh80_PK!77XQ<6LSP)nj_mVWaL+Wnr+6879DkYU#oIVKNL$a5hA1!2{-LFF+aQe7I~!Ov6Bx1<VD)w=@rbES9CH4S4wTskD3e$oNz&@U@MH&s9IWp;4hiMMbN1R8fE+g+A2>ll)=nNZsAw@aJJGpZ6b3qGrJOd_JGgr!--?uGT~A)T?uCg=z25wz5`)X{e$Nzie2%$5N%J>c)H!A;LigMFa_o1PV+M;jqvS*{~Du`+dAC;s0*i4ie;TcZng`@s@*BfmX;D8Aj*ubMF>+T6Ii+J0uD2a)8)9^>^;Y414qr$c8oXB%?HlxHuyN($F9c(m@z&^aze_L0hoB`D1W~Tx(5)fuXeq=OsQ1tu@Mn`0ZT9gx_n01{g+FD~I;qyjIRmj{~PAq$|t9hV|II8a{2TMyHwto=<iMyv`J$_~YqL>~aKnUtYefuB@z@G+T)V5TUgCA%U_X&1QB<S0zCz2NHx-QL*0<Vr<efOavq7KnEmzvE6)^@Z+njeeV9+jEBx2oZ^g7gK4B^AU=NQqE|5u)-dZZlB08sQ?cTMRPXM62h&8*V;pHoKggd)m%OF_E^{=_eb1CmNk994iPPDg;iFsM3wKU`GJf_ZP|^s0jL<n9OK(SU9r?MBvwQYJNNHqJX8Q#RDoukjdH1eZISwe)Z+gg*{DXi_N`5oSpO9ZNbP@{3cfsO(!eE`wY9>rmH9Ub`I1|{b29^d5Iyxxl(ZG0GH-$8N`7{T;Lj?`ehYs8EFX{?)eW3N>TKF6+o*>&aSl3#0kT^Q3s;)=%s1gt;C?Hr=JZgzGnpUYFtN9S`)M_n#cq~Q*gEOJgR1{PR*vI6739Sawh)Bdl!~`s|yHmyC(oz#fLF!O-<bG%N@a9nxIjOwN*i?DLJaI|%@j$DEy4YGj-c8k2s8*vtaJb}A8T)A5nZOW&VD_+QIYb=ViL21{VKjo0DYOa~Z2j<$PgN}{lciv<s<v9O+IAOf9<{0*ge(m(Di{p<s8o-ovREvZnlUl4kU;>NNQHv7)aGJ_yk5k9?|^-Q*@xS~f#FasRS(SLX$xOp3#q29ATB&=wV)^rt8hTr2gC&xJg6*)8l+_)pAQv)&jlD}QK=O?aKI9X3nCM$#N%CKuCjob`J-00WTt&U)d`YX9YD2Z9NK{=C679ZL?>Z{J`Oy5kGcb}%O;W{slapT9eRww4t~Hr3;1*xco7`n0Skcc*`w_Oaw-6WhmxrX&B5518K41whrtIR01yz$K)`nqi~s}7a|Uq0#S)D|0!nBT0T^f$L-d6966&!`8Uf0Lat04F#TE**K}V9Xr3^sS0}Yt?#~D1B%pm|ko4^H0^8i!SL{;Wz!Fir?_*jBU2M1H4KL`j(oIqv@62d`5;)_5`CZ)_bAyA-j2_+PY<V~C;gR$f?O8Ke85b21_;*&GdhOgUc!+$PPOg{7)At8bYKKc<h_30t!ujO-(-Of2D--Sp+!zBqFrLvvh!TA&Vw*?JnQu(eUm!5-9pJovg*e^op@pX(XtDF9we2&(i63%ZJt91G(d_6l(8lCeB<v)MXQJ?j_=-hkG$?5K-Y}(G}(}o=<{PqjKcz^yeLi)4a#rHS=z4Z1MyE{U8;UCUPp?jB8PUtvJIwOqVa>||=7ZhH|37XPf_EQL_gOff;{ojO?!v2PnzBt<{W$MC3k2A`diDbMN35TH!aGAhj79+zLJe(YraislM1(}XIbY#|4Yu&YPuWAGQ8s`+Bl9nGO=Ffs=H=E6-WtH>L<mYH86zYap^})SE!I4=GEvy+!wG~&87%^<8=Gwuu_zWdxF;&|(n~3p_1p`}87R&VPe09W<*Y6if?SYg?iEK6-S}4&tft7n-Jre{6#QWBsCR9dmf?67lI`lR4U>Iq2;2?rxB9kzM0|*g*5J6!91PU^VQgki5^jyp58ou{4Qt37&8L2}T<9yQ52_<x=Q+|AxQaXe^D~OPQK)tDqQ?}2i4&#hZXa95#LKi>6eix^M)V=IS-Ge{r|C<uhj_-R?`6QL^UVKgc#VGxqLpka5>C%ZT&B9szSPM}GH*Dg+%4!p>$g^11sTvj)%u_j-2b;QbHh2;t!4wb_2h${{%w{S|DHdT=KPD;|Wlfsc_(*Y-2cP6wBXsp-oFk(l$|e{FWMevPG>agkQLC)xuH1wR1KoX$TYbh=K9k{+bpEp8gp}V!fBGEkiM?a#(P17Cl?5wlt*k1yur^d%AvHte!pu`55s^_u;0G2+;0hdM6k>$@Y6d?;_a70#LqY?JQig@1D2ge{qhixbcmlgpM&)6yTStr0`Ka!jkG7r+EHF?%sHsG`PPJBM3+o&o!?qG-%hbfew<>1x=7SIIZb=Y`yZsv`3HzR>gPrf;C9weKzfpBtNv6%H;e{My=ypa(r+xRF#Ku<7CqPl}>BVbdRcqkD_TROB8bUU>-N!xWhOOeeGCaTa4cyszU#NbOE^OelNNr@1Msh<Uk(MWzLzVrHP;d7T;7M(K{(1qOBD%K~MFWbb7Aa)7u#bX!sS5@M#<a<RRLs9Jo^w6h$p-Fj2*H+OUWx)i0wyBagA+<!1VT(8jZS6|5y_+}6Z(^P?)kqbBQcZxA}@P))W0X1#@)t3hl_Az;<5?NAcTYLB+;L@Vvj}Bp`aE*s$dRL15cNya_l#3CF#%(9FS%Nd#(1^gmZd~Hcuty5!VX{A1x?@(99atcKo$)Yw`TSgFOT7#-@MvDPQ)s3fc>Qkz<l}#cp*V{ma8H=H2%)i~G2vLxM_2$%A>sv;o47)M8jG=lyG-n)QRmwBBy~s(PzyZ9M1X5`4E9y65oyFl%~1h<P+Dyf8D=<h1|cmi&+TaKl#HJRJnX52|QWB5hzS=gU^>$>594F1W)O=pcPnRMpVBw(wc(BxYG84+e{!^G<IMhTn<D7W>sU)0Y7|gNm?}2Ln&M8tWJH!^Fid^FN4HqNPM_ou~q{c)Dt#RWTgl?CBKa>BD)VvtebSicLI5apl0E8r`IUWuOa+1ByiDPwS92D#jw=pk&rwqWbVK4|5P@BvM6nz(l2w5_2s5;GC`{s{C<ZUhI#f-&lxI&hX~$Cub<wn)@+B8tNtTYE29h-QfZ9uwj><Hv{Y@LFHnqSZHDzwYC~#ugY3D8|XvYD;mR^DpYWVjtbId<=en)P}HY=M7-=QxQH70Rk=CZQAJddu5Y+FumW6}%%#=~hE8*%eP!%(Qs~-T88(=@{I2$_$?E9lW_qw@kPqpSc;7GTSA6%=dZ*seYYkz9N)OX+LFb;t^rY0WlHTKZ{&A_dY^>lAXJmYYYVF9Vpv7RGC0QXzb!|8VxiVljp_gvP_^{#Spt6=#$~AT3K|Tvvqmgo6;7DB1UIDQSCJKsgL-_cb;bbG6-`@MzMrY0H{e@*)nLV&<YDuxqQ5c~||E#~Gf$-Q6oymW0$?`#8_~rzkgYJTSxG&h_M_;FNxxn^!=@Z8K;S1>U9&byK>_-PB-*DD?`3Zx0`KCKa-|>X&l;=<QsC4dEo&Dkl&iZdJWnY?s4jY>!XEM|?k1wv#^l!eSDbyXx=yV>k5L%qI&{c}#eM&i({jLG1<XC#C5dZ)H0E0jP7#unzl8A%RU=&4pB56JpB8bw-jsyu~rGP|;$S9bB8N-l)fCxar0F0&q0CcQ03<o^ANRr|nj8XJD68Fav_$z!y0wN68n!lI>iIGMAqGMtOv^zIS{~S-6$G*_qa;g9UHY68;lLd+M!+kOVckuM+N!buPA`C**QH0uaxuT^cytQY50IvpC)6lvjD0N8n=*j;K-0j8LEZstoMj*tgIj{`RH0sTBaiQ)^HGL4MUvm7s5CNg*SH_)*g_+zHC7$2w$KIc|=#GNy>@!wH$L_OJ496~^_=;{>A{g16r$mL?3vQ|xS}0?>qke)!@J8~a!s^noounff-b!KO#&9@2s7%w96s~Sicnm-RZJw<N#aOpe7)J8-GNhHQg&}C6$l|EEJgKw}2&y&Dl^q(g0bGAk!^0HLM3Y1c>j<`wm^#e*f;q)NA^sPryW`#1Iw(6xMBU^m#aTt8^hx}4DLe#yjZ?3%(VhP)fo@dCOcfmWmMf*b+Eo$sjX=_jIUv}_Zsb7g*|t%d92XuhW1o28mF*un5ALrqRp<_)Yt;dmaT0^<CWx)`Nf=5fAlWYDk;s!PPH3)wszeq9F*#`jl?Tg{0el#>xOusmXatA@0E#U|AH-LnYU7EI7fXQ6tk@LdGWr7S0ybX4YK4e;+p5NU1Ye3Cybvtk0=_`G-Who!6eW5Z=uD_ar{sF<(%YKC{vw(WA)%mgQ(%7fjMR~nw7|O2?1>yf1_RL4aqNJw1O$f3Wvo9|)WiVdtSi||S5r;$2JnHHB(Ysq8DRJ=avLYRvA&sFj)*cn_6Vr%K%BX2!13+dgNa}Q_8oGa#TE5;d#tENewR}TCO3T%ThqwDWE}3^G+0749ZgDX{>+q?g5E4rc!+csi<s%f23Fy7?1tH+DXP!}7J-eTx<gSE6FP5!(l{3g95X1uWn*?wa0(pA6Q(^kW||yP>F*?cz<F??z?q1=k3-va1&u6iX;O|6VD*CYLgpzQ?4d#h+bq82N$>LIWJYG2EG{k!%|dO<tL=sSN$`sh7<y)%xH|#?WT}Ag`)4A&;Asiy=R5Sz&zw4=tS>4zSwM9u<;=hG-S46;&P4s>yQIlH0age5?C(pbzAZeXqt+p+lu<0QFg7dlS&*SOirBq%JP!Px_ELyq(D0-bKF-W+!Opc?EvQA=MUc_N!mGme!ka+OVjT~tP{H~NZZ&?|f<L{L+HJn)2Yw_Z<1D528>Ac!Job`O@vFj{pcKU+5HCrHau#!dHWN0s#6U%tq9h$?A#b0Hn{t%OBvpm<69zMVRV^2E>zeAJa%g(0f~_Bvqi_z!@E;3mQ!x{>X2dtgztH|n1gZGPG>+8uFt8J|&d5B`F>=BVL!tUc!Uk{8$u5mb<*r%Wj<W&kcS$fZQ5I)7&#}W0Q72&TDgBhll_jDLeZnP<+Nzu=>`S3VlGGCBP*Yco=vK^Gi<4Y`0pLqkXNrLMjWQ!Z6dPGRi9=6l%E7h2-=wa{pTJ;A$u#*uxsT)du78gaB8Y=Lme_39Q~UCuOS8#V?h>#w#?TcR)z4`bNig?Wv_i^RBWI>AJvIv}83|h#yH1==7CYZ2ho%#XXTeaQrgY<%h##Xc{D57}-jQANBpTU@kA$nqQo$oot+evq;znf)0Y$<gwAO;?Q+p_`A)7cyhvCu2zfg_hG7fIpoGXRw=+d9)PjTyHe~TW6<dX^ShJ=xu=JcE;@HA)OR8FI6>z;WjDyGl&u&i+<d9H#kPjF&N*HEhZ3FF8_0>S4E_x?nmxFJvyp+~L6CKVI_yk`D`C?j&}3~0x?u6ghr6>xB%g7x89^Iki`l)%2@?gnB_(FfiqTA74?{ANm;?Ls#50pQlQ2o@h>9L2}tRCZKmAqs_k$jHfgzkcw_!}pVFBuKJZa+mdAVI0w<_HeIF9{_j6Hn9bpL1PCHUNc!2SFM+Kx^D)er49cdUds0T>;o)w+ziZRed0{@-#itIMzOI+e%p>oMxej`{th@)Fv7V~QBj^&`w8dV;i3I=dFeEQCX6otSGC3(3mjn!<n;~th?j&V4=WTN308pALZ}LcQ7^cC%h_+3)m=C&f7)}!N2Q#?cR=oejULUJCI*i@#&2SXS2E;}F&Oo6C3WRE>zmF=eDpLsAwNx5uAVV+b(e7+Vx>ggU9cOR)Yh^q_Iu48dB+;N1+WOY&`21Ui}WLGVT<@g@lBR3Po5<mD8?>*m^qsLAz)>zUfP}R`J~rAOagKREI4W%=Eo-|!PWO$d28Asj-P}0F(+;ye>LHZbRw;6<aijMdRGF&hz|}i%3xH$Gnj5h*S^M-d^j<*=d~7$dJ5bG-#ALs`O5zD!beS9<(VN$<GB-zR@}f7tGjRsK@spb#&sg8RAnxZm|cgF+Oape;=ECm?8U8fs{W5$V&X6z`~3%|3B(wx$R1g`OWgyOtBcA2qF>UhCL()=tL#PK?Ccy^;m$LAwTyx%hwB1!6JtbI#0-kAL?P(z+~K4x3hlK8kannFp*9bMcxv$@Q9do;KduzggNTrkSOc1_P2g)cQmH&R$p~B`18<1DK{+eY6*g=jkcAkLW-FFumj!GlRs<uN;)gn*`dXO-(F1AM$#gd;yisF<=&^sI_lICXD~iiRF&c{Du!rsjWJkuu$3l$mE3|6j*($oN{S44F4iE_Ln@EU`(uO(F8mR^rKz!l<gLTM+Nf3UuHo96Hv2V<C`xnc(P--wlz3QADAP^w*dqyghB#ZGp-c?7kaoed2x`1vKVB!+E%kG35A_a{&FuGC+EwKmd9L#TkS-^@n0-I*tsAZYvM=ipbgWMaRH+c%!PQFKFD_FgV-h19<5S$Zl7pGql!~X|hk85FMWKYE^#<FeZ%(|ys`v{!cQBB#d&w3V0OE-P3&-w{dX&sD;^n6Bi%uJr<rC+GGgPAqvTpSjVaG(iH_-wt*p+M5)6+Q`;B!yA2&!lDk?-<K~LTfO*GbMDX1;~w2ZG3>Fi4~xssJIOCCMqgnO9!a%5F7^J#I=ko_~bnam4ayP3u_+kKwO4z_=hG9$Si4PpxQAl(2Hf*ir~3iB!gwD=Lh;IseD6N|3eJ9Aw6KeB<78+JE<_m-6V{WAat2QG`r8+y5MwvsgJ%ss*G(#0xo>DFana}v#&FeiKHr$<R9`ma8~6<`@igL`ANX_aD*J-MEkmNk`O{W`7u;LR*IBN^@*H+qDCXw9)Bym$A78}5LD3NJ$4&n=qw*;0)UG8h7$)8%fAc3`^b|UT1YcBPP3(jV+cKhdCLCt%3JjAkSyIv`JX*@k|_H1sbW3{5$fPN2W!DnhbFDbNZiWz3l~L0PvDjmmC0L7x}D5RWr|8!OFg4?RW6n^#UkEU%G-?UH;X7e{E&lQ54P7TN&W7v*oRM^5<lo~H)E6C+IgYl$Eo+EN7`p2xxvl1M?gLSyol-<c;e<%b#<6%9ZawJQj(-(J=}6(wgu?s2A)k&Qpzo5Wj#E@=g%h5eqS$k7h$B<F%ZJ6$MW>mm7N$;c#hISn#PfR2|x{7ycX`I;g7>W#v&<Hh5LF$bFC&PBqZACVT%8!6;P-l_v(%I{R&Ku)3^<NuLkn$Kx-TDfQeuY@`hyys9t8y7*$F+2vxSlB6z9L5O=jVqa#HCCoOvs<jGT{CW$`TgLKS|y`+}O&bym_Ikj$_fOyc=+<g>+N<||~@R~wGtfy^pjqWpv##Zjn(51lGr5$Zy)?^Hbpjm&}uu4O~36i7LZ#>~D?5%;INITd`0ggz2(r5I$0zw846z7H*%#V_TXzxb9EtS+^@Ef=;a3x|XJi%>e<dJC%MmAIDa03%ew7eDy-%A2+=4aMTC6|EO%rr8t&;+a5!Sk`7mc*sdQtS@q?Rcga_Wv@n<j=^wF-iW=wnd)`<pUiqlkafH$;$p$qqQ|jRsGd03l+O8*uoY#QLj1tdiQ@UnPq5xy9Uyu3ewPaRwJYfG%1b_a;eHRo8Z9$CC&$_PFCGGa3_G4t6+iO8#au@&rECpCZM&@0#ZwokK1{r6+v9v23XEl6S$uDRyQgI#3M7v@`a%?U=3fm_rgHn<AP#}bcNfz>l=gWt%9gu$IOdMBIaLV(6@@J!{ye0xDbWDMazyxpnRKKiS2{X*+6Ji9w`y|)lgVZvAmbo%9HGiZFwMm8Yud{U%(1N0`Y!L)jCXA3nV`-cT=a(sHdfEWmINrVkWU`_Ie|bHyS>Tbh!~RFHe5cL`?-qkEbz>pzm@tDZQ<d3c;YDCR>bE2PrD0bqa#}e3QP2>Z`L(lRV7W99A@fS#W<R#z3+(@?VWbESA$=0+2=$4GE%pW6c&EDL+<t#W~*~BKYZ|_b3wAjBcOPIs&9GT{HOc^92Xa>C!H_K(8uVTFkMCyNh;$Onyyo<0-3%DF7SRkPjKQc%DOUuo3|v{s+DpblH?LyW#QYIVl<)JRoD2b0x@z6^+>)s%r%a)BNDOb(Uhzy&>u+jIG9LZ0J0lJ+}O+0C+p$e(BLwOvzXBZEIYNESjmi&&w6H>fAHlgoT0=k_1yfZszmk-SIIRm(YSwjni@0$m8MrR~u?O;p;In9h7WE9Bo092vD_D1N}Xm#&-f_bixin0mqP=;9;N+pRO+<NPD^DEdIIb0o=b*2WUofzlB9VSxf=e-MzIzeGj2>G;;oX44r3CdGQmVwl`&{1RK5T_^>`<!(mw5<F-q@20ZoDkCoonSLBWPA=7Z=H#^Bk9r_W{AVWj=aopm~9#3ewWw#|NUu!WCk@rm%ZW>K-AW#ZCvMF?5Knka}AX6;Fb21BYz8tEJTc&;i0Dwnjm3^N9BmemwoP?00*rWE9nKQ3Of^9meNS)Q6I`*7)LcOX_YV1?(;S<j}p}n=OKp%)wg;zp_`ZS8OWU<En68Z@Uc8Bo@QWy5GK(m=1+?xc(2KEBOp47aLA~+~=`#XJ;XnIKqs)FbU=gd52ztYTPkv+$S7hd8GW0VF$A`-T$!>uQ%s;}0A$`d^@#^4?oT8D7kX7EGK;CFHl?iO|I2Ug1mZ*yc>vX5SJ{Aia4Nrbhh!8iKs(ID1$ZAh_V{@9mV=`&Purt5N&$uJgmQ0aF`U0nNdHtcMB7_4bHFi6tF=--J`)2Unk<rpp=Z7dVdg96aq#d3fKQ_}L&K55TvuFBH;GsDzuB2oF$Tgq6l;ck`UU8=Yzix*PPX7BcC+m9A<Eps?y05n{~j%w@7zY-4E;mXX!d?Ujjh5ifzK>T(F)P8k6<^zCBCC{U%yP7p^gsx=l!->;P!q2emFOC)U)E<y3-LM$%ZW+f`B9y!}($)A!yV`A=XrsLGIQyKR=sg-GdlD40hvH~N4@Tnf$9R#bG<ImKxSH0mm9>Jofv&#2IT+71(C2C*hq(mVaYqNo(R2sDw^+v9Y14O)c_esX2r@ZXC;Vs?{Si=nrGS&Cbk{i%E*1M<RqiIS%pJ|I#W^of(mfwp?7H2EBEXrto=-60(xrKZ)>3~%LjcBiV1ye;-*@=4!lG%%)G2a3H{-3xA=1t0NED0%EO0p%3Xi1SN(*CxBuJa%P%M5Rm?EJ6q4y6p?gG7(wmNx+6Kq}Z&JeRNtbTY8lzCuPrE@;}_UyhZ?A{^Yz{!`D@ELU=akma!bN(gc69j+^ASya7C31kz);U8==3l?h=>Z$hybNd>@NWQ33@{j^$a@)av|J@baE5NQfZ%=KcabAJ^xm(w0pJU27k1sq;7$_3k8G36U+Gyc+LU7pH|xxtBMqknVo#GuZ!(wFU)5Nath)d@sEnj!*03^#E+eGRf>%?MLq8viwd5Sj-y9X*KQIPQqOD2fAi?jvhKOjmr7CUh+Y0A-H9(7yC=Yr5W!Bq^9`;z3urW_ux5c1hSK427N@CJM@g&`ra<8PF#;=3<KEcKoY$Yle*fbJ=fz~N5eiKVkDS*lmN<5Cw3hi0D6;j=j9D|s+kW@eUmq=(ZJdQk8mknh4b^@>4%C`<2c;NVXG^+nSY=YvNdV*pQ?{IqbKh7>R3U4*D(q(lrO%Fbe0GY|)5s`Zo(Adu9<eo4}PCDQJ3RZMc<UK)ySpT<pZHB#5{jq_Rrm@|rRrNSGiBn{->?FCQW<_e^!F~W&BpVo;Oo7441+=t4bx<$fbN*CjIy6ZOxl;Yrkn{GFtwAQ-FAvF~Gl;N>G4;?xj+lZ|U^9xF&dp<aKnfvr+5O*j90QKb6vlt%W8cRE7*4W?0<bFkj_)8p;-d=9t!h&Al^QxZJOlN7CeO4U2km_yIu(mrj|VN9u!_crG4HXd*7xfDf8jsB8ftvJpZ8H9dYBgT9-t^hXg6|?lr=<zuw&}8>KeOPqD3IdX|06kju#QclzF!Fj1;6xg>58)Jb;yI&g955)?O3vFTwfa47ZKX--Gjw4OGbKRKK&<(*OZj0k`MO{?wd8+8_y)(31=({>mmICTPWszk0a<dUn>b6ao{3Z>L&e*9)No2x7qH7i$qTg*X#{Xvx$S_VUUFEw`QXNa&$}>ZI!Z08(heQ4K7dR5c@{_9rxjq)|TNpfD7<9GyWxr4y1RbP)XlmlG4vc%Vha5?<YMF8S%bR0(eb)c{`@oNXy!@0x?+%JWhWS`hhU_L=6;zk%aq83&Ogr9E=2EZ+%J(*ETTpWrADlrhxp9RqjHO!ZQBtNMaZe8QliGdrb-CjnwLThx_kkX#|N#C8uSDNEiv{v9nw@v*>Fio%v_(^d-DB)qsLv%7-uJolX~j;(q?lh~5tl@2vAcm81ZK8a_~m7evg4a7n?b(+ikr((16%sm*G;I+igTB<MU7f0#`Q$jwDEipG>4xAyC(937b0X&j+jBzK&-9x~EK^hPj&O{!rht&XimB7zEQV)aR!2d`aJ-PCMvC0VvIHSdUX24uOzd%I*-66*UC63R+E6al)n}I3Zhvzn=vM&ZE<p}@{4A});I6p&P{f!g!GiBM2%5Lc7Pm3%k>a$*&gD5NyO{x0@#VLAfat8?S_kmx8zMG>=zMz!;e_YEU&HZrfnb;#^BN$U5q-08M)X1ATXsB3FBcnGNjYt-iSnOfvv!Eunz6)i3lx{>z8?4BZ^zHG-J*&R6YzDxOyTSYmOrD(k(gtb$ta*+0HbYhAX3&bdl#->?4ag8oBG99V&*`4j=H}q)^?wR95lYPbuh3XO$qt18A|!Qe)gf%EL>{}B<3qqeyc^AoOe_P77N_^jzfQ&%QpZB-Z|*OY@PJHT=04Y!Yz?m22!DGT8*#WoPaQcB07OP%|EyQTxizsJAtI5S<$P|6)$@>pgy>#FaeY^sPgH(B_hZR=W(T^(nsXGM!1x`W%6=)V-$BH;l7P<~!B5e8;`f3{PTC+C(_^XeF=}fp<c21VZ8Y(*J(-1akMaw}XKvWCM<nS!$${wig7v{SAF_*@%(uJ;M?vjPM)#_lBG&F-L0h}P9<l?FxX6HqX(C3|t3dcd+HuwK?Ock2ke}de1Q#kx@A2!Yp>P{0S@`q|2jmY~jB)OnH{>$BM{Z|?f${#NQ@5it=n9T?(LJ%o<9qWdZkbwLy4jugH=g^NmHumgArR(gq32CoErhsBzKOv6CX5`k6Amh7$QXwcss;M9;D2CEIFAv!QOcM&Kl%9cI#)oV%EKR?C^$KY=3E&tFJRK4?3@j4vexWqt|c4GM9QMwGJ4exQ@@D(26Z-?!<0l**ElX;!u&D3Ld->-`t<SCcG(4-qQ4x4L?$?%pNHFWuo4<L6{oDT@Vygc_^zWwgp(!W|DW^cbTw<V9?f9@$DtE$DUT*wG4EHmM5Ur#NCkqwALTVvO5h_dn<pf2Do9m|2n9R>)w8=WEO8|SAt|-3KFME$rNyiGQwU-Sn8PN3mVW3AQbQxz?}XYsS_-~0&};&yuL2U;{RlBTMb!0Hl1R9TEu;t%gv+p0;LK81-jj-7_mmkK85bXdr=>25WIVSRUQRjQhyv!u_kZ{0#DjwU2n3mhdBD|$p#}yM2{%QB&XlJSm<lhV1Ok-80{ZUZn%OLWKSIbvnXFtHR>>ZgP>i?J7*Vqf%>mSFVgX|l=3%_Vgs)m;>JDta`yX{j9-eBLLnv<Oy}lM>KD<wi;gn%dNG%>5S)0cr8~N%Vyg9n4CM<hCzFGJ3Hpoh_n3+SRHGV?8^-(*KyYBzlH@xG!mA+t??a|JZ7LWBWK57i@So5bH1EkEEQNY(~>>@jx_(wbEU<ap7H{5XdEjAEocJb<96)XCWMrjDkMg&L+CAtyTyp(P*Q2+~=aY-ZPQ7?tBrxFuH1}<#c^?!>P3G(3PDko4W={+DAb!^z8zYXHYU)Ef17(>a8hb>V8w$|+oj%{M|X>O(^27&~aL+>M+)s83YulnJ~=zuyqBGNe_F*Z$aoH6MdOOYGqIc3qt?ZC>Kax%81yfbjsLI0zmA$oQrmwVubE<XB2xDX{1gvE!3fj<6#w5C9{j-#0qnB6vYSk@e@6r}wH6z7jZE4W(x^cd6#+NW-KNMkZ_U5eo6C3|e;Xa`e1#-oWsjgGs>DvuM>cUZiXZ(=r-)p7UtL5Py|f$9l@;s?;DfzqlVl>Er`PhEs;FrrMWD3ns8njl=?Fp3#74wYWJ+Z<NB0P?}mLIJ%7It;4GzrsJ1J(F-^5}JJ;x+1X+W1Tx>Q}j1vr7VmM%f@RGX@n~gSg1v+S;ePO*=*ei*2C^GDNa=Wc^%Fk&(wWL{w<t|#PUPudUWwFxa?%=(H%XQi`I`ciXZ2X(XH<_sG+=$q8=`|P@xoQnPky$xP`e}*#;BPFuZo;#Ah>RneqyStt}Yn2aC`Xq-i55B;#<!&sRTW(i1{gMKS$YGVDl@=^0o5;kcV&bRupm{jhL82`lB(RHI%?P1Y(Rl^yC8wyallCdVjoj{NC_6s{qXty0+3PH_dOu3fO!FyQ6Y(2&$#cR~1L*1%7{uNJ8~w=5+Q_|T?;<l#Zx@X!o-X2Aor{rk7=A_f?wW1~0W2rIfTL+MEk^g_49vyn?b?fj^8sq*JfrC!+8ClF2lgTEMhSp-==03qWa45QuVC9}hmmjbmXheq*Ej8x`0pHI}{sK1+tY60*j<q3fkaw#U+1?IeG7zvO<Jc6Jy4<vGvT;0~0F7aaQFKVNq?D~yM2{bMZZgPiJ+;UWedCxI?s+a}QTcABCE+nZRNW-#53*w77j^pCeGM0RhvAz0c^-iLvR;qhp0V10(0adzJmH)X#p@=|l#_Pq>p%KO0z@MO_1BCh11qJeP>27__ao=&G11$%Ljn*2UX+U^cotlbXgomK01WFIK)J;2$O7ErsLHjD*<D|5C5g>W<Z{ZFASx%`fqdP_z3NjsL01+G6%s2xy;J0&e1g4=YjW+vb;lsSD%MrDckVV0lo`z?80(+2bBfkWl%-P!hNRMDmI|}pN<m2xdBInt4!BnsFM{JTNfU_tH`z5_5K<Adv1g0g#@xU&L9r&e47yu3=f?3IZCb?ce;Sh$QN3&&>&H~;{sD8KY^VZJKngbV0(E(vrA{%xpq?r!sQQs(v$8P=ahuex-_OWaX`PRPff#DhF)Yvk-DvTyrR<HqQbB~IED4&A)fN$nu)9Fw6r>|7uTyWd}QpWRNu+@;a-b3Fy0bngS-zC)wW(~EtZU|$XW?|e=?;B8i%lyI=6FG2YQ^x(EN7AgUeb%}95R9%vsn0ri^HC?*dk17_GjCxMb#*=GuoKvLB=2D70l-hal|J|g$uaYzo#=7foN}6EN@!Wj`}NgmNG>%zeznNUEpCVKqQHh9xevuu5K-`|kYy00G5&`4a=3~}@xvq}E-5%NHM)4YoH2t^`2C3;d%Ml$yN}{0mS<#zOn>ZC7+uab5ihW1p2`cibfT&_7@SKYKtnPJv^!EnCE<MthuS&jKQ}$y0kJ_wRSH=M0z%xU1LXe=(P!XVzI2g*BKoVjg(ZCJ*TVC^!7~K=&17)8e+r(PbNE3QB#pi*V8Q*Z3J)>Mh#$#&`y^H#qmE{O!q;ZxAbeF-MU{IbpeMo3Iyik?U|U1)d@y4fdqv;LSqp~{6O$dVl5T_0|NLi44tYE7+(i+oO+f}K1Je*_s2Jv*PVQLFinu8S!ry@LwNwg&3;wGnXCWUBBUQk?b?f(REgqWBRWYT^-ahI}{){Wl8S3+qGvN<tUAE=uyepTigWcNH?ymseF|rc7Jr3R<4^%7eI4eea*10s!$hLa?_4IFis_>rM+P}YLDGagOUYUys%)yJSK$xC$dl><`Zf(}+a?oBx9jJ*|>p&@@kc5L(a<d;4#QxH2gF+v%Tin~BlUtyu{hmh!vwq8k=;rzmD=;G@kY@WUJ_9X_cJ9R=s;nDA>2dX>jLXC{$Jcwx+a{_M)x6}xG+9#rPTK0kZ2#K<8!{ib$kzRMwEya@(cG!!S>J`JPlMf=Se%-XJ`wam+6PX`Av-=KeyH(X`tT<h)^Sw`XtG19q<S4&9fQGj>p`%x=71mpF8)B)*bTs<>SyFIP`0nf6AF^+bntNo9`#K4cwExk&GLg>8LP)SE@T72+~$*z8(@_U9FLbt=A|_eo;JjuRF4Y{6JuD#HiXJEHJgsBr??todYYPnvUE{{8$;QF;0EpWLP*VxCs>XA>^^97t3El0XY6&C#b9e^$0H*kfON~0D*$H?F#`h!$YY+b5;CX%umNI%eVRYD8Af6y$|@9Xd$-69{89Z>5s(veqek0SeykS~;1bzgfDdLYkg+tYqPo1KAB|QWah_!j1Gz1iN$@TTOXlT8(HqxYlN?F3E&^0a1h?IhPPb1+$|?}BTX*VdIsqRmU-*+?D@-?I7L*0I)N|6bBxo@%-9hm%AdZrECg2&GCJUTI=q_3L7;%M&kOMaCA+WC?g@w$jMk2WJk3g`te$SDzzfK(c*FW4Y*s>9mSy_xCT>x6|qhA7s<xu>QNce+Q!C-;$ca=ia86E*ut~(%_)8S7OMC~(%BJq7vjpVPxB!37gDeuenVM%T3y^6<ZXS=Mt3~XuCe<<PM5@;=VBw8j*K6Q%~ZcIxaaMX-SYQOa;#IA|>c6)FEGRQ?>oxuP+vA`&9FgDL4=OGg&R~MjAZ&DsbQ&6YmtVG@p#-3lL45M^l(q_w29IET8tSMxz>SxsTFHn&}gr8`#KXg&-wM)Wjx#3RW0MUXah51O5rA526%x_BwIU&k^9B**-YcX36Xk);vJ5S7n8n=R3vI_00itdVUji_dpVEi>g-mh6X(80A9HE{<x*zbIFC>F)i3C)NhfrBA>T_qfbfn$BMGFtJk7^~F}7J_G9QBfg7az-Yyq_qtmz7;z^ewy^U2IU4FD7J5{1ky2^m-@t#&$Qfah7S?tnt1*kX$(7uGj#yf)oI<8`5H-|m<KwWUD47RunOV;UMdfCeotgB9;Yh~)PlxHTgR4;gaZNW2$-{1^<^mkpxFX<XB?-sef!d@G0RIMBU*Iy`-@oI48?vQlS8xo4&I_il}}jJrD+_b2u@l@sE`6=p#?N)MbsgvO-(TGAf40#Zgh-tGY8*yV?x}2vjq-s6e>;`?q0VVjo-Nnq@4k71T>C04++t2Qq@I3FyO7rkdNi>AH%*p=a1DgWV9{9MzXXB^q%4@Q2#;i^vOA5-d!(g;v+b@w08>K@&@+uiwB|#YW=l0Z(0OELp41bT_Z&)STa36?+W58G+@>Ij>GK)sfWW}B|o*-qkm;saEmp^Nmv4~YWW2rCa$#88@~Fow{&o%_6m2RU}xk-4eZ%R<u9zDot>2c<u`(ysKTX_Hw<QI-mN8=XS$V+F6oJ7z%0S6U%yFSZ!xEZvG9h%$N4(vW%rk_WofXA#nYU?Al<B&Acni#LiMyh_iF)Yq0<9z&}%R60%qkMmII&V@Mem|p|&tL{&1G8c*iAo{VLl<zyGBUr!F<cV*f+_N@V1mABFMQ-%E+b3!-03@ow^^YW|fE?l*xS`knHN(<F&&ZM%m4FTzuyxGh;ghrq0+Y9q&m028LLl%>FdVv7Ca5Tbgv8q|Upl_ZBZG<P)nxcSNI)B}djfJ05ijj-C!<Qsck`<ORU4n-1RlB0#mFY3N_K4<kZG!vl)1iBFn@ZS8xAL^(nS3<hj@uiGdOU<hX7s%(g+TJajc84vt1-bFNxgdrEdM$_>&TOQPS`dAVF7<|idDMo1eK-yS<Hq0CVAN8%5G)~mc^9^sKs(cwh<_auXsF_*AVabrIP|0*!t?)TATTI+Z&K~%vGr~T+*GZKm_g$H4}cVPV07&mMN1t(S*JP#NuAsF%Nk@xZ_^+TG~ZYlZUIgbFjI{{;odX9dMn8EiZ?Ngs=8K*Ff&S1aOPJm0x6f!6XXBE{V>42Ul9;AV0|-ozkqK!NAwd>CL#wnFb7R<n|}cm*>1|YtNc%7T3n<0fz$RJkMq{oXQy$k?|TVq6M@;8(fVy#t~;*R|F0Q9`W52lRR7YNa1>zn^|=`T&@#ucrtv+j7DR^Mj5B!&Q1UqKu*R)Uo|c=kDG3PU2yB4{GTl%rRs-V%Em-gba{3VwLQ$?zUK$a3?xHlNDS!ztL(CkXk#o)^TM2jK>iRAAum|KXOUIjvuzNXOwBY5bmNzO?O)Zi5Qm0&!l@Tec_v)WiEj?(y%<+V&XC+?oHXd8nn?DqVL974DFR7Z-A4m}d?x>2HW_+XQsRUBRWc9koHdx$!EG)!qBao4)wp0jmo!ZG%J(u7e;2!#pFo9H4p!_xgSDLU)sknKaR%$~iel>|BXHT1NRJIm5tqH84QXF7d%^R8knluls6>e9iWFmGbQczT$h92%SHHuXL2uJl|2?ZuCOxhT=?3qK2UGMYhP`w*a>9i1W2PPm^T1VOhZ>5)T-dlx_6K3mYg$1a-7)UG68((M0glHVJ<!i!sQfKRx@*gs8AtB57##wJ|g>o2W&;{e)76pJ1<om1B-t)Sxo4!80A_lmQ$43JCi(t;?sBk<m-mAt~dKIBV82+9)hO1*PbYk6^D6yIu%3hBX$2J|EqZ^q?&o3*i-ali;pg@o+FABxj_JEY2e-mQ#v!rVeI7~^AYO$ktW9`Pkoh1d`BZQrxCz9X!b|?Npp6Ftk_)0EB!qL;c*Zv$BCZ$l*dAG=iO#o$c6tulO0&Qk5bCZ)&vikp71;TdmjwL-cIn7IU1&rLi-K6T>&?(<be9H{khpr*RK)TBw5(@5IVG47Ax8OomvIDRNG>Fl4ZlU;5iv%1?`I@+%D!perc1+XuQj4O9yg3QJSrZz@j=GKePo3}BfRiHf@!hIE+fe=KcLc#wNepX{m^V7#%5M%(!L>e2dswU2s3BB66<v}gt04wG?nzq_fPGK}syk}22(fjQP%>`MODyv8Hwdf2w9RruL1#$c%NfGR5^XqVY1B~@CYD>m?R|brXJsHR@jW7}b-MHAN@$$e`qqO0`C9-PB6aSsu21o_?*N&@RiNl|Mp?=C^JLgyR@-Na_2$k$KnAkLMG16=xfH*MTN0wo;2?PuuNOY-_PUEj1G@rOY1Z>mu5CPn2LNCay-^EGMGlu11R4_uix-9YF-}i<nbg2n(GXb@r?z!<E@n=C_C<kjt)6g}>MenX!{1P}oaM3UOxm>fBjLJmBrK`OXW)_4D6F?H(uW|dNAX*iBe7m%JO%4!!yBY8V_2`io&u?YLkRm6v$n13pdGpAPTC-q!+$0ib-0CYA@}Xb<w8y<%EbU#C#oS#bJW7!23%iVJte)DS9ng<suSv#acJ$4P5erKsbg0J*P=dvRFmb&IZXVmD&yEHlchSeQN8^bm?)sJxid11U<uF_2m3eYW_<Sot9!SSQdYqwoap?hG#UulUwUl*<&mbV&7_dC=!f6CuFnEu6u-UZXFHHZ;%h%*)h6>&R4slRfx^9NRhx}rer2(pOo<2k!chaS`vSc$p=}z>5Y(EZ<<66<3qfaOXYhg7d#`ShDg1`+d(qRFaK0hz1q*13%4beUSoxbB6bRp4o~^P};F%4%?@=;o9Si(A)R+i#_OQiCLPEErmcIvFxB0cvvcGz&6^Y1h3h<XCfs6m_=UgfxL+Ax<ULq_0c+qayV(3Zo?2+eylE7aE-z0Owwpwr$(K3Ldw^7?3zVLwvj=Z&vr+)$Gg%3#T@Hf7)(W^6+J{=-yC#?Q|O3tnehEeymzmb3p(p2q;->C2x_RqN?br&0guuYdPBFpBQT72TlSaai&dtoZ9M!|sI<BiPKp_%$u^MTvYfH0}VH-=u5?#X`sq}T>WGt(3sg?Igg)eAP)N;gukQSDk>AAi&Q8eSwPTon=F-Oz;88kw)KzD>5+TN7Dml=z>Cqb;n^;F;}ZYFeb}nK1g-P=V$ySlJWx%|C|*llFpdnQ4nEPcz4BYE*4jui|Jq<ck@*8b*&BVxxz~UBm%k$b2_%ro}~)-P~>01wROckB@%)OsCTm<Z{zX+v1a(^{*(#kyG<?^l4mFgrTbO0(u|aVs5I=ewrfWO3u6Dmo8FF8q$9!G~HJqcLGtsJe_3Cbm5J3o+-Qn14=GDuvP_Hc9<IgKkFd52owG}%Wz2Ri|G5IKO{*KJ%-Q#WkL;+6I7gD^^Jz6D;@2Vv%v<p0BS|<X^&3|$D`l7d%FCpWiZwe+%1H?etN%0WZe~@>;}3~SC!Ur1&CTfKr(^FBnyklBt|ZxbO4uc$(^YRq+(ESLiY1d#AJ7$=4UJ>Bttr9<_?(kOcwKT>*(0JQHJM!I@Vq{k2Fm=JaN^xb!Q%RQF{*UNNb+w0+%Ehr;)&$5Jw%vdo)~59$(zc8qycw?#qFjLIVeneyIN)_~F26KQl&#TX6jQIU4T*o!WkmASGe=DaHIL1WvW#xc<}{_or&XPtChGQcUE9nBZ6c1Oxa_<W7P*gSf22KR;m+50<s~P`!URc?-lVm$$y3C+LU6#e=^sh`-;|df#OA4$#-04!x~ut0j{W@X)y>97gi;(`Rm{X-(b|lf*-ZTc+lJVOZt3pZV9gowpN`x!}9JWg!Nss&d!?<jOW;>L00`jFhI&+b#!Pjb}A0<^~#ri3Gj&&+4fOxBkchJkSHhHa#=Rviql70_vKfoMG{U^heR3E5*jP?Ll@c<cd`jqZVmdsot>43K|w%H8iC4FqdYUf}h&E%!gn3K}=lCU%{4dg<C+bmQZ5&lCuBjKw}Mn6R9-5QC~sKGRD7ou}P02m)t`zbTv6!#}Fuq6hN~NQRC@yUZLYYRJlL*=ni7k&Zt^H$1XvOi8@D8bM1<W%`0%&!lrk%qj}jmT8_e3(-&K44+B)cJ55UY@Q&_9sy`9&JsXK-#!q~A_gm@NKHKKM-s&LaBT5tVrNNt2rpVy9xsb##+3EnT*FiR!3m!WeQGy3pKtPWMYjr{ka>c)8u>!+cYY*%Adb#&mq})EcWo(c?>*IE_f>*PU2VfuT3~lVIthPQhjO3W4H8QS%aNn=&6Pqqm^_fQfMo)@1sD;DIo;I*_(x%Agtfx&?o~35gD5fPa9>NWcgwXv2D<v1(kmiU3S%?%QYj-%t{pEaNLYRfAET?Ujgf;dig}Z=oYcF&2BmUMh<c7Clp0<movXedfQ3_OLsqaXXG?Ke~1Ckh~G*j6)G|@>yCx^cxR9cM$?e9E$4B8Hbu(3XBjA?w261SDA9hU$up=Ta9%v@!FE$a9a-gBtWr^pigj2ZKqhbMlBm>x*`X?kK#%)6(Yh(cJi?@yHdtA^AOm0HLWS)}kyQyqN}A&bzDzdf$&cLIWiU@@{<X0Z#6P~kl9!74zWYk;<rFkM<aa{*in*=~AWiyFrN4XK!lG~nIVsT8+zlM)_z3ew<>0*>oL(*w_%R3v7%k7i*Mh|{euWs}uzJPTH$qXr~qjk#4JtvGkY>~wXJN-JWK_=gZFa$N2OF-xTOcY84wI?|*KtfiyQfhoW;Kmxu(^=`67X!URK5)Gx4qgD{VyYaPqI(lf0o%hxrq-OxaK_EemZuA;TQntSPw?b{S<F@*nxXLa(*Y*awTYBlS%0C6~EHe$TqgUPJzFYT8B3w?m`~~E(#*$<jUX3r@#q+dy)X4WfqOdY1UkxXt{qL89LN-OlM=f`!m(tDL0HL`WcZ|d&4=<uR&>aKdt=21%loE(SYoawvMEYXlb8>Ccj$Z|Cly!&=;^J5`^cL-KF@Bd=mQEKY=xaG>Q-XtB11Ue}uqDCqa5%W&!F;7^tc3$qy*yVzH}2OSUQt7Uye{@uWh6WkK(}0^63uyC1ypQTfssBJxK{-!MxX@J*ONFFwtC3^R?PWp8r`qOe*Go7&2O&RdMQGLH7r~>>Q2dlf2wrhe@VjsMz|q-rx1Me`&u@frlZAE1J{;cpQ8liCz0E=nuv0DQ+c;Um!7H-V5GUhEm>7f8dt=rQVBPzKbmFwC+{JLoHE8hrP+PI0$sJt5wI}28FFJxVMOKmp~*9YFVVUD+W9_Oin_FvzU-*1+h@iNPT_giY3gDn5T~#%J~?}6=Ttd!_7Kyq6OL$zZ^3HEE-AN{1|EV2a1<nrTXp2>(FowE<NqE%CH{m)>;BPd)OtPdq}4<FWrt})G~eg!g+(YR9M{E>Aj}wgZJNFxBU!jH#8%o}75jSiAj6Xnp21AQlQKSaJ;<^tbFd%@VN`wdkthlgxcX~co14fr8!k(t@)b&3<nUh-55WDB0B+PntQcLaEBwfU<5XM1r-saQHtImSczf64vI3HHq*6t;7dHDc6*}7=U%lxVZXy5&me+SB=2$&Ipx)-e?yOot!z297mzO!X1W^0QkbPGu+bZGL7RYD!{;YLvLyS@<uR)-5Wi&jxcy{TNFlxK6x8Y>zwYK}tHuSxOp`S&g;FSb=Zx_^~lQ$XZtp+G9P>)PbmqR_Mg4E1V4-8yM!(U}us0U33_NdN|%fL^MWygo;(_`5qjnZ*-rpo#coIC+g#1s^^HcA--szbAhWup55{TMD(Uq(?#@<|tBsoE}|k@NBIrbzf0V14<wM9e(P=MdmJ;2>>)seV|hBkaZiXu=|NT(dXa8g*d9hFg`*Xi<kaC2<Y5%xJXqk4zd-RA1uDWED`xGdkq+<Da+^CL6Sf&2P>TJ4Sr`*@?bm7+KabH~y>GGA=$KmTn!-TZgb|%IjAqClw_f=3hf{1EKkEItL}|I6DqPgH7S7e{wwiD-u5$<Chk(lvR`)wK&!h%<ZZV%+H&byo1BB@NR|~rEM9D*a>s7j!Jkj#aWDlM`bc(Cq}qy8_YVYXo9{mPz?$$?m7OoXj#V%Xg0{ZdQ*ZM{6gId1L}SqOjgb~`i7QuxY@e40AaHEsbb*2?70Lru3INf_}<Kj5PlqB%zjYWjb_ya%H{^kEM@oQFp^eRDN<wBt&K?u&f|KCyo;+>NNT&SDdQ;A(d9a{D)ww*V(E>?xQ8<+1%<EX>eA)9I#dkFM=2x^+Jd%*8@MsuZi$fxWAF$lP$FjM4{F~8fW6+4-p~hPnAjS_d$B1=<Jx-<2jr%100x9jQyJ-vhB`IDn$}iPEOOd#_X6_J74JyTr2Q6GxCnJ@r?4-{l}ba86$mfK8Y-evbfv4A2`Xe9F<(U*I6Pa6vIQ>{ky6olhFQmEcLunkiz;;nvU$A9nlO*Lm5-@8r0*wG7{1~~P$QQl+NlcgS*v4l23VC5RF$#6hK<}s<NWsonAMX_ht~7x0F1`cPr;W_g$Hb*_4<(m9PnhY4ZxZLwP&L%-^H3aHhmI>r+BCHd%-8R?1<*2?c^vnc$8H~m-K&-Ybyu3;N{M#T5|AzTwXT)M>2j%S}$IG@Z1tvn(uC9RJNl%1&)Bov6!E)Ra~auT98>uOep`N?B4o`qK?tF_!FAk^nG`t$iFN552S9O0Z?5iuN>=-gYLf7hxc~VSa!qceQPKg<a24SLMdeAaKqOJ8ULe-u5Qz$U<yd`4nZV!C_RZrQcY3d*~$q6-pIz_W0T!g=L{Ab`^W+}nvp{D6Z(^%zh_Ff3cB{Og<_-3WR0J|kis!5;3I$|Lw!U-*&(y_N;uqmOy|0$_#d#KJ>nE32?;~t2qSR%0d`^M8Eo!zk+QRt0%WWJkaii?alrD=Vg+b{Hb9%FK9BXeT#k6i1+a74=YFd@Y7r05Z*we~D?~hSzZ3cNCPCqgYaZG-J7`w1@3OMjx}%_14X({}2re3c67j4C;?Z?ghXrP+ZsXk368w!C2G0_NiLsf4SU^7FQ8bdrUIS`Sl&w=()Zvo6D?xp~<~Vt?5~OHFZmlVSEGQ|TH{!v|3U3_jfj$_@)qYel>3~4CFGA#48BB6Q3bMKAJ-JA)*!0mm+k6L?QcAmJQ0>ge1ttuv(F0N^WW9k-><NAW-lsj6w`30!HkDa{bR(E#38W+YjC7D{FvKzevrsi^xzjx|5>hSS#pc90(l{r=tpu;NPS4}Rr>`;x*WY434q<7wgeOt&T{-={9qOj2wS|yyaYb_e7VR&wo?1c2iDpF<t9Xajg|Ef_7l12Tb42R8S3!b*_Ff|nMSjhv)44Gwpulk)4mSBL$NmSbe98p*qrh_bYm;NTC&b6@lMR8|XC?8i5KWD&W;0e=jg2UnorK>1s-|2d5G-J-F`mvp!B>PgHO7(#IFr?<(4Io%+_AmVJv=hZb5UU5abB3(58bc5gPKUuIzp>vE{AP%3?{|U{it-|5qD4h^Wd)7m@54~SZP}r@mktIVDx<p%30tULz&g6NyCo1ScPDodpQ=dsjkPt`PS6-J;aAKi#bA^M(Js^K``IX+N-rns?+e4hU^+tP@@>0ToXb5%h6aI)WF5SOQ;|;RXT{kXS%g~_J2q{eH`FuiGy03R(p8`V|5dVLP_Gwfy7tDi@;#BhMpQH#K~hpv|n&}X{}CxKnR$Ks_Y$C4gNl}7%8-P^hOSG;<MYG>r!@3^=1P#>BQmtD;8?Fpxq_*(`kVPo&~2GE_n*^APouTj6pUChI}G0FfkJda5(Jip2wR!8GQHBd@-gR1BNKOvV<?H<rJ-BVEYaDtM!7b31EdcIuj$9OYMUIpQ8PaT5<ayDhH2>Ioy>m@TBv-vH%+zgIv?BQXBhc*9(jxFqp~`_bt#Y2N6Q`6=iqSPrQyV<Vp5oFyBX+FPhv(xoUAcQT<jTof<f#GpojwNwu$8nv21wi4JwKcQ{hCz9L3bEkJKjK{sgaLFe%mk}(XOir8%=K)Fvk=N`>F6e<qDjdLob6<c3=k{uNmd|1&MUX*)8F>*xK5Q%UDH+VaO_+&8jz4C*7-XMN%n+0%3YOJxvs_Qw;L*EoO5U<f5&|K(Ts`hFO!K8$#)CzB|4!pC%a||Yb(VKnfUI2)FB`7cO!><G29=yQv{$`iM%5|!O+pcS*oU50<FRSI5pVjlv-X(%}NM|dzwTZfHWz@t!hT5)&K#}W<4$iI()Dp&`vUGEh4$ZkQYwVK^6Hi=RsA8R~wS-98T6OR^gTvzj^Z;oG(>1fVgV0RAq~4B=xTWKY6${clcq78zkeF(s&BHNu27jHvD3p2O)Cx|{O5D115g@dO{1Bu9Mgr0yepsIo1)BeBA9Xl^jz?SO?P$&j4#r8cQ1KF2z^BVuGqnxZ4&C*mGLcK3IPX@&g1<Emk3?Qi5Vq|pKs<g&(Qc1jZ7@J@fuop)$sy0xi3N!1jBnc2-{tg(e&#ScsWCFc4!OyKH?-l=Hs@#iD_B1filXAa(isijrj5RKW1$>^>A%Duu=$GOY-!KPd;-T*LLJ7h(!;Q|sQK@Vjze5iy%qgRi-Z%s&hm0<kXLG_Z^{$JAMs<AqG4>Mo>eHpoTPP~E^z;JhT&!%gyJtgV&Y?T;>f+af%{)fS)%pDidg8V-SS%WxpkbanWt?zucL+8U1vR)7dHbCywYE9o*nA$MwcgRn?gX?0fs}mL$8j*fpl{DOO(J($v3G95*|s9F-~6;ufYsL9&p*G9vh#SY7Hz%1;N;TW`SiXNon(B1^8cH)YN<wDGuis+*R%_HRXUb`NHTTd08h0{x7@~ksh;e(G9BTf~V-=k=Vs=PJYM(Z5^N^C&jk$riS6~vl@kEP%+EO!Yos~3+|PHuOLI^V^|Hy3My9l{oI0={uO|vNENT3DYcK8@;Y)_0Z|2;<a4pM0+v_6E?r!oP?$(S)cZNwV_CWqy7w?~aj$c@7-3yhY<Td)LJma{PA5TW$O6|KC<XExfW7U-g+<yJR~}g=HED1(p6R~}0{xqpkx_}Py&T7|AkD|S&CTL0=kM2H!DAlhjGmPU?YHTr1rmCUFL93`BAh;uSP?h<75!S&4C!rhO!-_k=D`z*5p!a-onI>zoeP35@Ay76%@Qxc7Lw=J^G8V=!zAbvHJthy0tOr>ofcM$5)@7@Y|4$1z6%D<YQmj?u5^qVSo~{?Jx63)-lD%%OfwTm67(EA3{!p~XS=d&mvgrRbDf1&-z)e>J=RY%9+e2)#xPQBuiB^M?vznZkGL<@`1?d&BVIft#dCx~=II#BK8Ww#y$gnuH&uZ)qosl;Pze!t`mkZCyQXrVHfyWSNh_a5_Ao`tjXB8<ZoomBKsBxe^|%iIVMAK*N%D&f>A#{aMA&P3fjusA$c_(%OYig|_?>SM=neDq;y4)CT^Wmtn6Vy=%9!87l!q}#^sz<E28+K+E;bk#0NFOO;ZqoVO8&am{p+CM@rn#rDy$#b{5FGMetMn=McQ8?uEl|BP`~(()r>O|tnY_jSWeUW+r443S`?CY(}X)uS|~U{$wkFVfzKdq1`;TOC=qM{)4k5!aGzJA_2iQXyR@vmA7{kCR8>b_0rj60S;Iwf%ylAq1qfGjGdzgDkAZ-)3%lw_s7~Xe9^NoU!mL~A3`?KT%svazNy>1i&5Sy>m&HC~*&UAx3Yp>$zRTFs0%8n*%DbosC9C(eTPCb+iT=DxGDr=gJj4*Z3EF#cv(A#<p}M>5Eusji*|*DvBdB=5ItT<`V)hg@KE1L0jF5^?+2YW}XY#<bWvnowL3)u_2hER5W`z6{1=TZCCSJpAp_@Pg3Pi+U??cu)>kxysI<4fpqP9(TTU?L=(Ov<VMFI^r_$C|8ERoK7@%u87ts5rMaJk59mpv@Nszwd-`&;e`LGfwywhhvM0t0SsY3R18SxbWQ;gnDU%JgE|1fl|xSxxID7Z}eq_nZ{2ms(<*ZxE`xbF$wJwSqI4C;F$x&_eorRCrJup}$pMO~`jMIM~ghrW%sAUG12pT?)L=Mm>4)QrYl!+ypynOD|1h>l$?9)8ld|%>pNv*5=}X6In*qCW>ie8*(LhYcQoU>ZCl(nM)ojijK?q@v@$eRM`(WbFd{t`y`)=e#wux^mFR&_Nlw#L!yS6%L!7yC4CU1SlvzbC<;w(T2?QY|HW%*QS9+$Q?8;v@hF2;K)glVNXxt5os0&Z-EqS;ZdZ30xX7pH{3swEd~q~V0CJPF*b@AZcVwZ%UxLh!(y#+B&>;%x7M9#_6Y?2_$fiQOVAj<!KhrD3-JV6W%VR)DIOMj5oBsIgHbN_GN6jR;<+R^|QPVWKn|9jB!CY2dxCE0Jn~jR5FvraR4i+G4TuY?Vm5FAcH5>=n_{uEH*na32q3Cm@Q2A}Nl{ko>+<q>#B<tO(;2)_G8hd0peZ;zXt~+`|uQ|Y(B<Pqhy)*vg-yk(#5iF?yN`=)tltGSERrcou(~=PAU;t)$r-q38tyvtuO8fkuj>Us8g7jCwm0Q5?T|mJ}EqI(0+)?ih&WI`FV9|>-QhCK)b7l3kP>>Xku%MqY?jcLVjDTr&^MEcBtd~9SPmqeyt6FPsPM@I`Cb0R;v<V)x+X)Q+IeQSb1jXuCLM_dpH@^_>e0m#b>8zcsYYWGTL_!L(FxKJ#E`p6TVKmGNYfMz+3iu!9c+4Vcr9g_OQM)gNN}iu%lqn5v&mx$5!_q5HMGj<2kpDJUV)iTB?}2G^kx%c-_(N8vsAHf@K^4~kK{fKf!B4UEM^AM|-B=D5mvcMJfuGYeX!v_yYu=FGBQ8ZczlZpwBeF{f>Ss!yX9cPM0wRg-z=Jt#R&!oNv%8ZG68cYv$ATXR&vfu8j<T~+=^+0S+PUvGHfG)Ne=c+}3;4d#^VOZlMeV&?y0H=$z{W&jpbsH?{on?zV__P4I8Yy0YUNtP7J7`Pue+m=3p`7nm0LB5I|jLK)+s$*RBQRNF6P*HJaV+A-Ky)EXn=m*a4bZ0974(gRALsz+7qrN6iwE#ZJcxYM3Z%=G_6Fnlmp}=il{z*nMJI*WOs{RY1Yv#BjBWj&*9gi&n({+(>BPX&z}cbgpH+yy9l3cf;0J@KcoTszbVLp*cc?^TYN-2@Q)hKnWqSU?vPhY#1x5m8tKG{`+csy8Yy1IK)D(3RvCx%sS<cz<4T;Kp=tTW&6__=0zFQ(M?c#tYIph!%B5o1fuLzfa1(f(AY7?81$x<X2Pj1HJ0mFV-z@78w2r-qr6i^^^VX0hCC-+tN|4<s<4C0r^pX+rr2OgR?s|1)>4YTZF#wsi;+IEx>~T@QgRHnaiQXk4rU8>1CTi1JOPEs3Cag_FxqPiDAVQSyQf~5$`Q>xZbRS^Jg|*C<aC-HBuTrtox*vX-4peK|;a7Oy>6+0_J11EaU3<H-(C=;sqfcz+^%uiYjHHT#M9&ipqtOVm#!fwC=?6aP{s)R3@cQ&Z40sqIm0K?Kyy=H*;4ppKt@Q2d5!~PyJJ`}bvP6JytpzunL!B7iw=_)RpMo9sh7^gb5S_C9C_c5CsJoeD$VxjwF-6z0Mi_|sXG$@;f|zwC`1Sh=Q3>%z;ozC(p)Ko`l6cSEaryMHnD_P{1S6qx&EZSHOXfkOSx{?gtom;jeF`6Q!4heL{)zw9Iv?zRWqqdgq5d254Dg-irBO^fW!mS(#l&!V0nG{&>4PxRjzL=-vcnuz?|Eg<X}}!M0O3I=YK=GIMkC{G8TNJVGoQjFmdVh?<7(vk_D!!3>v~7*n})*6bx%nAbiSKX1qGpr!I`#Qo-%g5+9bK5Ek6EBzUn<dZPT4e9CUZm9s}f~7XwBB1ehg8ORtY9*<tcZ9p-^UOxdjIKh*E}qC^jqkLHuyD-)~~TDROvqiOJfvP7CfEop*yRRnpNqc8EmEr{E){LK>g6J(b5Kx-A@e-r+M0L04rwD+(RKtW9FIy`>e@93cHwg>zHRMcaNWTp68oD`E1TFLCrZ!n*2>ZBOmz<|J*qkk_U@SNY9u^V55$|Z(EQPM^kX=;~O+$5gVG)STs$dPgYg0Q!a<s6-3?nHP+0VNH1Vkc}(@dSsE!D=%!<Up4gPMkxwzKc&$awdRw*PbMdHPK0j1Ss{?oR=CJm|iH}2F}uV0Z&@_Cm)dR`>J|cZW5f|nU#i*bFnhm49DsnxrGW%j2)WEm$hd!cv>316yi`ag?ukSrSjMpP55xLhYnB~0o#1K#4!7$kXp7lu3oTj)z*+y50;ib!$-#Y8sTB_txh4Db7B{O5jQ94ddEd#(p&v9L6<Z0@+(Ci*?j+&D(;!(J+@siNAPq$)o}1H4ZYy+$Fd+RY!O8J9VES>|Ft{{RHpUk&mdI8N8ZZ-v=W%)2uno0ZXsI1|FmbH$ZY$SU6amXvfpp4uBBQMghW0&?WibTiOaMBI0b|d!-4k#P$*&vF(4c5lu;7arnQbzSB<mf^2J`$p}mttk%`qZL!_bwtj@Zrhwx!UR?+xWk^e%ems*i5WwF6ggGWj79*7v)>`w^s8OIDc4r_jiNsvl<7TBHfq5_i#?@cL$fu)V&j3iWj8^|SI!J+=d?S#o}k1rk_<cg^-iFj=tIIdLPiKZ|J#E%5hF#zYt#VP|>mNc(`Ay6E;825SZgK|vTaLy=0*z|MA!=f-P#y|SXlL&=6m*f+1u$jkwRaL#OJ&~nm8qdy=YO%_P?;--O6-+_B;Kb{W_mc*Z8cMr}uvoh6*ZS(E12zSJ;+<H+II!^Gvw8502Ar3dh+To-dnHyvir7?s8w~~C@Azo?tEQ1Hs1P^i=8(1KedGL*e@~-hFP9K6{E95_EgR9Sp()j_Uv=}nM{T;)>y%!M@0C^1D{Taz`q86TKVDMFRE*-PBmRi(6U{+d6aC2jIB}Xq2`C%iqtd|9{HwZq8{#AtcIUe0a<i1tZ3k!JHh}0KjtpV#i%le6Y5E3x%;!KZM{);NKHJ|hyc@@dI=-Q{ivc801^3hnQLwivN-eCK`*clvcqqjl&|?P7UDml!SE397;@zExAmK6{UU=x|kM@WQJ=$$oFLt~iL(qk7G|I7<ql=_P_<O8;%O4^TK);1EkR--Aaq>;!SJ62wYA<16iJs10#*iy?5ZdwtBc=6{k-+dZv*~5~C;T43?HRFCj3V*TfN!A-4V@{y%K=(~MAu{aY+XQz>7C`6jA&2$Z4As`Sy~cKh1&qhn`!cN<)<<w88&O5YnHV19uqVnnXY#B^a$ju5?jXzv+&OD*$a*$!UR4M@iU}FVRk;<Ik0U5eh&ghDx0D|*FHvm=+M}O_e=O7L!}L(-C*fRANc^Udb;55tzXzz(5JX=3Ag7Jb~+XUqDkc^n@8TSTg%qlxOIxCZka##26>;D@*04od<NMGi^69WAzUP(;TiN4H@UyW7K%^_C||=1S1$)QZ452+!_{OP7Kt~Av^o*PN4tlcveTKf3{5ClHRJu%VzzT>MB1;<!?%Wbq-D)kq^^Mo`fH}UUEpd1|0ZApm~ihJal!$koENtDp|>t3S<|fi6kKng%WGL?k*r7ze8%-3dn84GVeoLByt4`nV|0{Zl5OO@YcqzBW-m|~j<`tD>H;r04KSRjS}%q>sM)0q;SFGc9WKGh$Zc^7jyZ8vWc;66H$ecWY!VzXR>*=9u7+C}c~B^_yshQe*n}G4!IB7%3#Jte0dNCN=X-ms8xgc_^wZQM%ydtg0$4G@jwk1&8ry)Z36d~WIXiQ@;1kA<cMGAncnPRde=yh`C0l`bi`R{p$n3C*Eu^8wpiH%YLpq>!Yb{Ms76&4~IwSWykxD~ed%!X6HbfL@weg%~(iS|pQ0X?@HI&BmXAK3+#=zL>55TVfO`_J692g^MGt*gXq1x<8o5G1*5TSAs%zsk8*tKA-wVVq&F2kB;nK%&222h~}%eKAueE!?k){+XVLZ6?xu~v4nX0eL!`6Ejv{$PYgNZp4%mmzv#3v7Z{^lsWgj$4p>YS|bp!IB92CrfgI6c`DNgmFtToVLZMfEEbHfy{;Ej_4SeD~Ri4>Oa6%8YXH0w;WI?&MK0DzA8rWsMAZye8BLdQaFlDrM^E=Ng4j|5^S+bN}Y3_K*nfvS^`{#+%`X+sHoR3HGk3V**~-=8dvn!Uo|{(uPsbDX;@Q8*;K;j6}gZAA{xu6ay7YF-<a7AMQ5V=0qlK5z*(uBW70nJFuZl`7zp6=e=1eSKB^*<JboiiZbPd7ZS)#&A;51x28TLe)RtyU)un&oFlgsV6`-^C<`!0BBHzv=SU4n`q>v&%ee3p3KtlojP~Z6_a00NGtW0G7c{>>HJay*d<qH>Sz|46Z=wVLPmwhBIs0v?92uH@=zwb6McjIv=xaA3w8_tXW;+eP5FQHC#R@V~Ii^3gh_FT6JcK|krXLzU`9Tqt^VA4|Qn_g4-&KqwpkLO#x^QGL&4oK&5Oj3?RjNC}tqi3(Pb(>v{2yv?p!F-V0*$Dz*4iNk3)&YK5JsHP(5J+G%Q3Gj+)Zr^GqF$gNTMV~tT?a>n0*yOkdqTu7*^m2^h$+j2Z1CEXat*`D4HrHmbWGM8evcXW8D^6+H8IA`<V$x^Hosvyd^`V|uq{kd&nSmHlwzHXa%=W9sQ(0C6%Wif%!jF>*$4OU>+Rc3PW-w7w)<$KB@@gNhaJ26b-}CRSP}1(QkU?M0sO;~!F=UM4kt%vM9VbKNZ<q+>ml2fqCJyZx)d7o(}j22nw3=huO7Nq?3Anr0ADuiHrBq;`hygkz{pyKJIMfL!71uYv`*_r3t^$aJ@HAccbS#CN_k~ne83DO1bEq75ad}cYqk2yW40PM;S<#u0#kbCkgfx47c>(w%>HY8b!^9bDA$7Jr}-gU&R?DI!Pb<8-NWiqx^{upt{aj`PYpa69DS@?&O2-uFpHZ71R2qP(C?_RjQXW)UR5c{puoh~sx`Ua;A&S8lAy~m$Y`GFJseaAnolBbWFO;f<pleaY_{?CWfp<iXJXe0`$jR9?~F1E0rF|oP}(uJrYcQf=wW(OM%mxR-2`bub-kM6q`3H#i0(rv<C|80(kZ@%rZ4o#jCw4VLS4|u){ztouw^Av-Xrqr{GA2%ok6eah{y{q@1Pj_$u|CY0SnP0cwM|Dh{c{Jaf~#QQ$-ZWO^yuVUY7hRq(lXhpWzxzIlZxLo)&1GTiau0Xygg28#ov=KTZ22?f54(F<l!@ExhNo_(d}dIFfF2`$bt9@Ak)<Yu7bEvN2YbYXzdW@DQv{yG)o=`(MUBPWsr^2&@)^6SQzmIUDFTbj~D#%IQRjP>PYYj*jJi+&FnFKl%z%Nkb*QH79vCtHCMvCnuYoAv)yk_c9Z2KO7+x!p2e1{#X+bZBYSPD~ZBUB;o@Hl4|y+1;iR6%O$M8V(B8lR;ezNsEui56J11|sRE-E6g`L#;#s+CxYa8{=cMr4t}txIr*j8jIvH$U$ajceCSW6&W7*MY<?dW+ZxzFV@H<gD)-MeK<5|R4oB*cvuoMmZ%%uv$_1}8-#g@07#$X~670YW0F#x)=nl7~lC&+MN#VHHacpy~p9nh;(nI%gc1brAgcP>$GIqQyZ1%5_7-x{eeU2=#AI-T_86H<P8Q3{DWdk-DI$)LNm_7PfPi>h$3FY6!|$=oW)cBbxf>v^b0dK?(+OW6Fm6P<>?-9inUS)wG>&5k7yJrG@ZY;af2m4tB<hYEzSy7DWAm3H0_mK#oT4zZ9~POn_B)Mr;<w%BBa8)dea;VE>T-29aij2lBEpddc03s?Q)qKMtb&?$ddboa5|&E8YKtevS7CE5+)vm`P)JC%hP)FKF{bEgyTL4197OR3&(3=@{5i&8E)O(=P6OA)n!Hqw;&S*&Xf=?xzA9Xf!I1v)UWV0f8%WDv&Z=O+jia!aJH3es@|2cG5IPrG4*br?NhKGv|-9hU9Pk263EEw8IkI@r59oyn1WB~dFxwepLqX(p3}7^XRT@FZQEyB7cF!(k&wC8y5xhQp=R*OG3F5N)4kOmN6@7#`*aG6wgNdUA_(tFLZl`Bd8Ss##Jbhr?y^6bvlRHvQCVq6UqIKVoZfgoeufb}i_mWEAEonI#@syjDpHC-X1}GUs|=v9yl(Yz1#07L68%TU`RYrNPI+?9B?|l<pEeTGkANIwE;rN(2^jHxL`UA&&y+pxFatR}Xhp`C^%O-HQEd-O8hn%e4#(9gwzAq-Z<ykgC}+zL~oO%24|JydED#-&om|7AQFGw}f$}tqh`z7bMv+AVYJtu!j8<Hc;GZf}Us$bodWXUg%v6G;nxO-BB<q9JBOfdURILZJ;m=H#OPb<<UC)SlME=*x*bxxYEgLgc!!}Sw;4gaJz&I2!r&AF6FK*AWH|<LU=?AF&Egun1}07Jljc(p?0xw0@r=~-MZ`g>@qsv`e~8(o{WxIaRu!}FM2^pgMCFn!?kc7QW!Od3-e7E;MZ^=Wu=6M*m^*fMMRw_3RpbfvU_RX7U^$gEecp2LjhN+UxOECN;YfOLy6{?&zDQ;46)M`iJDT@&dqaF)d74ZuR>eUzc_4xu-I#OlFs_JoQ|(RPL$28bR{KJeni}aJiPZkFZj-eB<ST^p*4a`pxBy%bf#9ul9|dAsG)PkEmIRd1HZy%%u_`t$IfrZe}ZAfD$IxM?`Q?o9H@}b;6`@JF_K&1)I0h(Zgfs<`jaXCIz^qvKIAnHL`~j&TbayYZi4oc&LYcGSUl~hc(rrfOLubAOcDpz9<3^7SGYq=DB!Z0Vfm{%#Twdg8OF9oAT%C;x~is;hFT*D7JYN!-sE!UKvxMI2+s8?sgr77IC&x|yEZm^G!yiQU?`g6hc8hBoQf+rD1{=~Cg5D)qPKBpfPlr~z?U|L!F-#HAfgFVPL=8|;pjxswZTmn5;0QyDNHQ`AQ(5O4rm0<QU%Q5pZw@^1;0@$Ugxm)7RV4ZF2#jjP-ZjWaF$O5=Pj@H01hoO)t>t&h-8H${pW0)1vFkdIdOhNyXGlZ4u5dZdq)?*0!9sg96w4oO~8A<<+0!z+>bVNb9QTc)S3+ehTYnbo8#p`uv;w2GZSR7ZZR7u_5|ie&hEGc#~J{p$*)7Jp>Xij_zRGvcRHR-lKy;Mct3n(u3?+|Tknw_w3%BxEe^6_ZpxMadF-{w=!$VV+=^&C#KeF*#71SaHkc$_H9`AC7zzukQv-enC%K@viM?_s{c~VN41A&*d}s0$hO=x(?{1rqEPsnRo&YvL&OKvgfRv5Gu7TVgs(8c}k;Q-e4qj`f*eeA1HK+RMz1B)5mW%84?sZtav7lr$PSb7h;|mPN3oh3p%Nc>+Y}M+9wgtp*kC<axeIW>=1QF(R^F3#n{030Z=N7q&LE_w3dWb7gF{?-+d|o!CBDSIQfqyob?KmJ2Q7tEcb@sg6E?SuJ&=Uzre4u(pS`D=vlGbT@_C#GDt4EpJwN!OKpgHL4CiWrMiq<G5p6F0cFmV3*<q~=_c!;$WH}8?jDwnQKb=3_LhB<HbXNpY7kYlqX!AU#<oJb$gIm|;vobDz)QQ)<|Xlhz!_>@EgiUT!Ec8)14vQTR<=}7$?9?|@utK!j-BLr3<7CY*S5)8M~q*>QF$uIDc3GMghhyDhKk+`nYdQt?_!s0$7&@$^m`WZNmDWNeEbmn&UdD<_GAJbex&wH3v0W`r=^+O_Clbrg)W8B{k!G)Jlv3W)IZF}5nI;kk`f5^n(v=L4@aVs%&0E}rdNo7Srf|H@~=CG{*CNYsCHMhQuiL)&U2H8k32ooC{Z|X#0<1i18h&`S#QnxZn&bM!n;7*h~`fK*pX5zDt#@ZHMLSlgF8v1G!b?iQSB{&CJIQY18*L@a!5*fKeIi-fhbdW$%26S`!iTgeb`2XV8lQI3k*&gqyLNtcr{RG;_pFqU3^f6zAdL(Z8*#HdM^h9d9beAb%g>2TWzC)g;K5yMhSp_A9hOiuom@5L%wVx5xIZNDWZvWamUqy}0IZwOWK)lg{7E5%%dQL15#OegNaq}_W3<opn7=xTasV&gyFUVEg#UTbZN_5YW`MsO~NZd6-20t_P!u@)1%7T~TnKX++KA6Rd%N|8t{%X8`p3LUjM$`VpIFE&eN?R!c(n9#|8w#oPowDHtD{1*56&{7kQ%1|I<`$_ZA%R(oRhZ)lenJ$Wi5&{#66gq2!byWPq9&x(6Bf1G2xoywIMbnXC)`J)d^NcM&XTA~2qdqp)5;c&%*LfnH#qpKUdIOh4Yu8*1|3`3<~=s2X!Ud5rLtDqK%bO-IaR(912zQkb|loMe~yb*1j9#RRQ6FP=eJMCJ$*vJSj`hxWfHo(Zk)T%^07dX@5DhB-5Cdr)U;yCM?X7U3t-z#66eB+6I?X+*F;I8Nx*6&6JG5|N-zExEhNM)k#rcTM}Q*Nkr2B#Jin@vaf4XryE%UxLjc`Rg$+Fo3AGM2;y;Hqs8Lo>TX$<vT>8TdX^;W<-l4_E_u(k?;kr_gyRdislQKjR%CPym&lr5H#Mh}w7ERjlW`)T))Xbl5XZ<P-?l?{!!nch)<AsK@ex&*PH?r!M_jT&{a<RM9=Ql!u*vW~Ln~v!chG<Yn+hPQg)wgnzCqVS^28}iQLN1>s=mMcHBWe&daiBy(T6w>|D#0b@5zLxd$<Y^Q&PMIcsBy0XDox?}(*(^`OFq((C^;ztMRkX~PstrHkryf&4tXFWM+?pVK$JUZni07qEx+$Oen9!f8R3@ye5az@m~Ef`P|#btP2TJL&M;HpB{;%TP;@vjj3HePSLZ6rD7m4w*r9p@J)<~ymOhIUPj)=&_XZQY+gjG)5Q|!5e~}ztnrlnkz<o8S0grJz(d*=QAZBY6&+?A25`3uJgf-=`yh79h+aH@ru;UOMcvI)QG0Wdlb?nq4w3)_zsq*0m%ki?3QVWCw=`Pf{GtYGhX&X+X#*rnDeT-vxy~qY_bJuUsU2_~^kBOjfN)T1n7l4yR7TYevTMpJ%{2&x0Cy}qRlpe&0SJlDqD%<2@O$cgNqUQ!lgzn%sDvPu$+seOEV7Msyz(bAzH5H10o|CBXXjX4b=`{SUhSg&nod><*mI>(`tGZwW>R?stEc|Hz)jJTHT}(QS-klQn^j1mNY=F9mHn&gz+Uf5p$?b#Zog%X>T(Py|{%gXL;=$AWSLbPB{3A_yzt;b`e7Th+JUdc>%Q(vdoAL$dulSKL!L6Tv1l;frls<o&0&`W_z}FO}!0pJW9ij2Ti;1!D6Y5n3<e+fdvu7(w5>lyt{COqUmd-@vgy>coYpdq9R^?C4_Rq+ubhH&eZ`}!qqxR7)nMvk}Uwp|K3^~xfHvw{lArDI~P{u9_A;X`2G3)TP6SQZLApn*ROp;U>J?uohgEY~cQrZvKW2pO4nGxC*)b2?e)D`~L@GxRMX&uyNrD*08oAAk-U6x116b>w^-Hy^^&J+|tfH4Wq$nkbSQ`PL^N^ht%WSp=OFx~}Y34_fkkrg>w=g8(3?Krj=PCkJwvP0$dcLGWOImaAwI5^-fN<sEY|Jiz~G~^ifDiWGYfqv~}wBWlp6ukaOVb>+Zn!mQkP(l}xu&Vysrb*`5C{YSmti|wmxdAIe9N|g~?cNBz_*N+{3xPpZdm&8nT*B)bw%7~oJqOBiS_hf@6HW4h*%Hbf89#69%<A4fNP(vLh4xNQSP`IUYr6fUD8;0x67tx_#%S&K_*~ZD^4^{~?pC!cHDAoPAbDqD;Xg#-sBo!!oEC%yR-*D*k<SW!{Ssc0bg&X2ML=#t(AEhf86gdHl|D2v0kTl*fIU}jZPX_IQ?WNIU$buiZ4{=DJo~quyPxN;qN?(08(Ib0OF*Y2r!EQ55iHo}xR7&!rlSfvjqLz*ZW9?6pA0y_=tPT_`Ol<G^5hg(gFRHCUW3X0G5|zFb~k!4IQ-D>ia=gfa8#2(%1QsGx{-QC5ZVrd2w^mR@C6YC;_3lLO(|+V_B1%_E?1WEEZ5?kOu3%Fjt8+DNBIyfTD6faa2ITo9#BZ%7y_Q?KlqETm1=tWP<UDXTDFm}O!sP&iW)Vap_2#j6DMR|^(5_LqBFv3?!FH0P1H-h$#NvR4p2zeOi2PXvu@*>g9Y|iqMX?uP;uNqnQg5zfPv3(#0UXvn$bCRP?Y|j*eZ&pQ|<YskW@WFV?P4nIh4eD)>gXt$1h?b(RHLJq3E%GEC^7l*liQ6JYvCO5ihtXQj`O74aZ=UDiq}&Vf)M=Xo5^YKEcI(;hMp41qJVkwk!D7wQR2Gy=QHK;!0p;K`rx@5XTBCUF)}%c9$gBw*o|SopjiblM<hYoCG2+uoI2c4}YmZ+;6%8CaoM0C-+9a%*pVKHY-_<y7bPYaF^SUocjL|4b;;50y-igCJS2jjIb;A!f9`FRzIEm+&!sJeH}4Sa)<tekXz0kBwbyEmb`4m{Vs)X%}=@!0*Nq8?g|haQ*;Wz^gi0-N@Qm_u&?rR3_>BLUf4x~bI^)@%nZz#g+08q4&XyZfd<^~lhFYlvlUCX15)8dH<igf?yT%3%75?5Uhf_<2Djl0^5hV-9mZ(Ne;bV~isMvH&YzS;)zSDeGEMtbo7feR0Z<I1cX$#^Lp^a9oFA-PhKl=Dt#Cp(ylLELAVii62R$wHb1*wGSPUgtRZ=f}FdI8KHw&_dEOjUhh^K_=M=!)+Y|_C7;<oB`OKzyvPoV``nr?7#p$;y<8-j96LbcV`;wUb%o%*Y=j&{6S9!nJ%{K`86EBs|ncC~W|0epnYiS>}2Gd5{Mm)jvh8u7#>%0S8zeCC%*R+k96EL!#);L<kWV6nc|k>h6_+3Gj<3s;D->)D2WvqVJKy-7wS-^R?YOlrpGxo3M~W30pxD}3t<%oxq$^!p_FSRtECSS-jreeD$giu2gXQa4JMq7_o*xl#+I8OOdE0)rHEC14??h1)ScbDzGF?+wP2&thAp(0JA5$9JD)-S`~TJ@!*DG}d3}J#^Rv<@1puEJ3cUS_gt?_NN2eA}4T^^ne~QW?NOh03!5Y%0TztX_OlxlP+L!N(KJJuf-D75|gkh`+-t{ZI)JtBwE<KEivry2hM~Hh099r``EMqVXz+|bW`%3<Zw*QK^VRo$%sxo;1@0^)%KHO=gRSn)R*145DH+ZRgUF2^2D>ShgOe5E~}Rb#f}v5{*Bnra1$ZK-MVcTqJQ8h8Gr_^=UxG&3)q{g-5cH4v^8aTZ7@mS$}zWp3|=<@r8-mpN*$Bq50Ewm$FnO5ztSs21=E4hp-LWBiGAcRbvL%+mFm(nglOVP+kO9<zQBVLH=?rD6D{#oYb?KlT$zs+5cl)H-Kp`)%wbw!4LCfoBQuy^+^k;oGRGNPEu(_*uWQ-6j~{hDLvZv6U~1gG0x8?z^(%$6qTcDzG9@qsHwRF{iN3IJp5LT;?5eZ%IuTK83yFCQq~kG?Nb;?ir@g`bN*oc&Q#~TYorl3`FC6AeR7hkO4y*S0oGV*^>)ML^C7G!A3WyL?XN_UzLnZLu-)V0Y&+oPzVr;{OuG}AsYSh1IxtyA7P#`JhH!ymIdQ*<4WofsCWm+oF$89=sf1+05#ijUUBa<c7oO=8C!(vZSV#v(G1c^_Wz};Sf>N);~&B{~DYw$W-S^?`ib-!LyK(RmtK<d08vy4p6zqi=4l9Ge&H1IR`89|eVka-h3<+p%ICQ9gBzXhI51|0KBc1@o+d`Zc0c9JP!KZ3TyWLhf<&%XM=N@_L`$#)(;firI+R7u5G=tL73_I(T$xBklkmbLKt<)(0KO-Xpe5_t%JquCGdUXJzPk`t8q-a#SN1aY=IP4SnaMd-(MLH{UOjim@K%MkP0dGF**yPie{oCzKBqM|$zYjoQ{WHTfA*wX3KjxN`A)v_+)%WJ~u!Yu=Z4X_RL>h49U7&r0dcPId{!%->wl53rg!z&BXI$r)w>O-3UE3CP~mqy*;5QR;&%Y0nA@5Y?v?8GyStfUukZ}Y<F^|zSz@wq8vB<CS-SZ}-|Rcp%5Y5o#(MJ?ns5&xF1{DA2`Z^#>JN(qyYl0dHIY1<}t1yPJ#vV0LsS-1>3pUy(xI<sHdJ%H4Ld4%&NS_vP+bsf3lxrw-ht~l4Xm?IlZtjn?ClJiQmDxUp}AkiT5W}|G^2$w(D&Cm|=K1sSWO2gT+L^Z-;*ULH+aM<JJFrJx9)R3!joy|BgAe!KiVZwA!;{5{5B}w=3L%H31)fu+r_$OUL^_sJSjCLjf|Fn^`Ita|Ct_ylgm-lf77W4|M5YbeYNj#sZenA16Dws*GF`}4F5dyD1Hgb<jv8s$1u&;HnYMm4mq&8W4g)woMH@W+PN50T!PujkQv1A{x8o?jzFRU!_J%`j$;<_UU?Li4>TYcGEHi$m>k_?-va^L|lvA^D;(K?-@x1uV-LD!PO2=BMq?&u0~Ispm!T==b~XN;Uct_9&$87fJC3-KX&jbZIhB*6JO6)N*dDC;gRO($zJxbJ}6&A-6t22=0{=Q{UUmwBk{?HmcX9&UFG&`BU=WGE8MbF_|yP!pL#&h<#H*;xj_5DSOl?$cTVqopB2X%?a$oDvK$DXR;L?<ws3{3M79AqTS}3vUm8E0&aB$azdVo;Y6CMI$(hH}B!N#Gy1jCL${7g)e{{@qkvps+N7~`gKCqHEj2GR2N2^T`*@P;uGrLdr9i7z8fPk=u{fhXkZAX?(uv?>L)cJ&h$&^z*gczbKgAHBLH+0@dW*J<Ngv76=fnhEE-9brZvwyM7yqW2u>%^R7EF9xQ#JP)#I|56Q<t4#$f&3^xIDZFfpYzJoGm5*o{PF!Uo<OTpXeR8JJ`U@$3c=P);I=HiSbiE1tM0{5<2iHz`CU-k-v$=43l?$MlBa#punbE0VJ-f=G6MBswSqSjidnn0ir%{pYr+@NFf@N?i_951y`1GmfY!W<2UW1ljCtlWpgn`Qylwts8sn;)mJ@cqVHUe418TdQuX}s@|G5!EmDP+waTd?C3zKC3>wC34FO;A>2e@4nGnAohb9*rw2$sTrpy1vGo|>!?pI@sA_Ptjb5y=#0+OV^T9$zt0O|YHs)v_eUe`bf#NNjlQ<3hvSj*z!XF3}J(I-Zc%{44`ShaT$Bx7={|-ST37r*WP0Z<tU-%6!@AyezPz~Hgs6uy_8mYiM7%}?2@3EU4HiXe>G-I)itk`H@xHMcI)pFNaKnNsQfu<N=S_*S}+$GmQEP+u6cU#a;^TO-Th;Ewmeb8@8#=8+S)pvec1L=s8Fy}Syv+9YxA6SII&t@{wacxqzU0&a{ds;<T(@(aZXUJU+gCB{jr|FtPt==c*-Wal{B=71wNPt9n{(JIGuT7o7vr$LNj#coSi3PrlQHu4D0uAz{Kp{a&Ysh1j@LGABhiH?XO{CBQe?f|_l$%<XI^w^=L9SUv_TPfVy@29*2D5>9sRtsm491kMC8z<5*;W$v^S#_b)-MsTIbs3+YTJ!9PKp7clJp|U!uHJAHx9k@<EKcvRa50+z-ggEm@Zec12fACe-o*XjwLf5FYqHur|7t@1ljYbXQUR$E)O4f|6Q5zN$`~TsAXnfxumd_D+Qr#<3Cz^CnSsw-hJPh(7#$Mgt9FPlG?1L`i!?1Z0IrOy~8ismsXG!q#i0`f+p^il*iCh9nkD^G_1`HsqZg|9jo;s6-?-8eeWT;g;oZ^Ed{mS6jI)u1jn>Ow+N-M=KzRggFu{(JiEnEzamNlZXNQpSdryWT+Rn|Fv9^}bRgO>IO`OiP=vn4J0*SEJ0vb^$X7-L9}-+)0xf-=-MoLfun!VK9V6aQl1!-(kOI`_C@UaBVwHt1%doIjnXa0v%Ae9@s#IggLCWTZx&f9af<$HRe$<)fh&a*;?;+r9$LUoJhI~7WiSjV;(&iQkHt=NFs{uC%x?NQuHU<@k@ChnOg^!N=OG8Kv`;>2Kn6adYL%6g^bA%lpS)5Gnze12r&wQ?Gv%njdk?motiXMUz&qEO-zSDx-;1_U#JU1qV$;XlynikhVd^Favq>t8f*o>N^LmO*}Ouzz5fyZ1npHbD|io1TM#{-EUAeZmq8nl1P7Vw4ilG^~HPf+I~<;=Bpr_Yo6Yy;Mukd6ln2(5cBw0_<$eZz?s+be+!t){C5fnHBR>bqzC;NCUcq)zsIj$BYQ;1sFT&7}U_AOJDtar}94xMjQs2CYDp9vY15{z9u62>$>}!t&)UoOiM?O79x~4BP}k_(L#!>zX&ICu_y~;(P?m7o?pjw?ZrfWu_O6?ep&JY?xp%8l|Qq!n?)itD*Y;jv%SpLt;-nVM=e*^O$<F88crw=Z~B8oC-t69A6XK97Zypn1ZoX=Q>vot=5igtp`c?*WWTk)llpi(-H7{Na2Q<gzDFSc`Dq3s|Jt6{Xg-uL4+PQnE~1Ht5(Cx0YO4f1rJ-PRVY)&D|xI~i;+2=Yn~{TOuh=6aC>j5YCj`~#B&#mO*HI*kMlDSbmi};5+p2g4+0Vy_CvMdtG;uo4nAU%;cej!LwCGka5P3Jdv2I!U%FvrBmKI3(fe;8HXVWFaSX~`%=TvuwV$yMbyLaI>VEuOH3{jv5cWN^2kl5gT|C&s6xTX2c7{<Hm?)=&6%|kuTGbRk(%~FE7>0;PaOwnLPz|R<ut6jJ0T^74j~=-J7_tDn3679>zv(4d_C-P{zj4CsLX%_-<0l9(9hI}p=tbY`HOuJyxVjbZ7%4(i?%2ZBv%%D%O6)Y>2RbL`Hh6LB0Q3<lg_T+=YDfrzTDj<lY04%_#_I$a&J#0;K!~kHUe>Yv@Pi|H{z}q<%I$k@Jkfp19EuliB8qM>z6->BaWKf<&ty%~247Khc3OVuvcwWr1KTB1Szd)v@!_RDkduNZpzhA{DJB>`RCuyyG<jNP2PD8s8%pMiHo?1RPz1Shg=s8+ePLJnUyq{#_>e9xVH6?6hpZ1kZzy&f17EE?s}n_La-uztNR#J^=*`tK^)0<M2mjVtSkim|vV3sKJgQ>t2rr?S9j_#{kXqKawYsaGeA)uQ3JZ<|`9;x;bkRTkkv<`(4`4x^_M7@#PAt96T+TV!t5FWCr8O8(+GE`(JMdfm_>);G7PQ5;$K%e25UH5tguaj#aw#8mpgEdRB7bN2PFNo^1}#7q`~Ego)T)e#ZMRj5e&Ua)A;sS3cHV)bZZ80q3QKvEuSNAHA)4|RoX{rl{j%Eu%QYS7Y90BxsFft3f<6A0?dND6`^t~qnN!YnAvy*~5bVf)B%4g24iHH_bTp;{A&BG46q*G~8=_uv!jBE`IVU`&)fb4S1d4cznTR?O%d}Jid8~=8Wg$7T?4%0VM=68-0Of1$g;M2RlAO#x!bxOxVpQE}Ou#)LSl!UNXUDJ(dMJP`(_IGnT4%=z=W=-NX8JX#sOW`*8NY^kcK`dDlVMPPI8Qq2TYrzmnbPHMydWA>4|@<sFhbXLBh+&t!!U*(qxZpPT15}!sGa2FQMlBn)L3HuIk`A{N*U+GqLM2V>YtsDoKO7myZgy$a0_|n$s9+l+5yoSjGH9>bW$d9T?`Oge!4#|MJ)O|cEGML1N&O50@|E#IftIyMt3w6fX`dBz_GL3HGFil?W*BU+%=>hXB~sRW;%2AP)uQw`tWYHAOId#Fy^urW7B<YVPFs-iHj#yLe+@dQ&|BKV}K=-F*>PS0kafiCrh~@J#y*Z(ZhT2xn|A4N<(_{xgYyN_&)b5Mz&_3+3L?g>)NUEdj6HBD)TAWsGHi-=qaReKT<!c@9U&o{ie;z1-o1-JzS5tWtAS?<jj`oud~sh$)C>o11^o8J+ZxSM*^GMdLuS?f1pds`q6GpdeT7Kv=Y158_o8XFE4IjpO{q|bX4zC!ICUC#zlkWlFE~!8W+cuvAUZjj%q(DGZliZC6~Gh8>Wth%ja~IEeZ|&A4|^44cQ)P9tdq$Jy!e0#=k?3DIVQn!G3<B(sAKlFUk;sj`y*SOa)dAxjh(n@MiEnD<11bPb0YUeMmcefnyShVk*=mC%s=yfacthWc?k>VmVPCyX8Kq{sHcM^anQ}*pdj8I7Vd5+v{By`LOQB&Z$Z2yAI(F!*zj~;OH9eYlnI1i<+4MrvK>S;pK8cZZ~rP$x%?Xr_($yyfge{OOrD6MLGiYltX@gK&vHqu4_$zFR(Z$&zBM;kE4XV0bCDbconA%GmBMEHhh7GvC5q=P>Y7qLmQ)=nllVdbcW$_Hx;rQLTpMv!?-XB!FXZl@V&z#1ei@M!w`kaD6lAj7YZ0ILF^Y?GBmsYD2+IRsGxOHc?bA3sqfU3k)3(K4Dd&#n>?&rGL(Nhy7}*+^*2{=8KpRoxYkfU<`CEmE<HP*m!#Ln*rYtG8z8bhI|PfX7FPM*Ebb-KP8<Wg8$BMb^hs*^n7@a@kcDPZu-XxKtYtR<E|rOu&PvbX7Rq@1<03(Hr1j~cdUd{x^vl#o+5oipf7GrA_7EIzT1DM+awBEDjUhh^xvcR>=%H98*v=-*>oc*0MZd^t;<LL&))QkxvV?(}$QHCZc=zF=J(s{bozuM7sY*Q2<4o)t(10L64L}9+qnjhX{Qf=eBP9d!Qq<CT8lo@JglfJ_sh(x<E`&=G37(X398Yd1oN1(~uejJrsb3RB+_Ai)_c1<vi`-3SQyWxS&VB`1FWa93UCR$5;K@Y^$xWaT0NkSQHGFbOR1qd({3T2-4(sSft-O}5(gingz~UXUV9(cGCWQHRTMiq8Jas0X;N406eus>@uAIo+@OH9|3UTz0hY-ZElK@@vDHQdjaBDNa5qJtaHUfTUyQFlQAWEX!Z$}vh+Un}615=zy0V%LL2QCjBhk;xmeYLN%)=$wM{Rp5w$U<7Em@#<GPpsxVzsUhAoqRQb&BB2FotD;PL`h%Ib!>|gtU}Q+QRt9%%)*pzOUBq_k{(uAVw66!0JzS8z`3oV+#mG4&11$(-y$OUM@bOT#;Eo|j*okZyR^I8jI_t+f6hSE0eZB|zO76TQY3c&P2yz9;pI2A(){;O<TftPxF#Bhm`=f5vqZ_Q(s<b@qd-WWurt=8FHsfd15(jy;cSu|a){*JD5##UnlHg*2FY1vEe~*;rHA&2_U{>xPCqH#HF5CBOF<h=BR^#bWw}HAEx>}F=_c><Lq^jdPGq9#3Hi$%L5XQ*g8D{q&NwxS|DA*z67ak$0*MhL<XM;~6RQ5xi1C%HWg$TCny1o}90lK?x0Bl7XB{{-1s7%{Qr>mGgn<J|u?I23*|Rx$F2CDo)wuHdxJv-4wzD~l=Rs=Vwomo2Ff14cNSgRgtd0BD5DGmA_EkA261XK20HcWn^p68zF~kFJRexrK&$Zl;TZU{_BhT<U{k2j#HOq-91oL)Nkvz7(in>M84Al^7mc_QIh%hAMAK@<NAa!*zS`GcWyGJGF5@MFWt{-~B`{FQ-x{dnID*Vp?pC242+If<O>!oao?U$u+6kU5TH=_q`9`>w^*Gvx{ICjgYj~|7&paJsa#FyC5A-?BKjiT76NbzHl{xL-jyCgJF^f3RM7hVeiKY%j>#Yysha__Nd-^az4FU+W`>|pS8krj}O{g+WJ-#KgyxfRq|QhDTN%4XP~i6z+R%r1Gna$8DeM<zC41qT)!Zf)I5z0v4-3BrKrIKAOIXz5S&I7mDtLPmH>9ELW(d?2San1(mI`Pu4Hg~k4JSTcNid(NvFuOyGBy3xbYuqAR#6~7(Hh!2GONQmX^?kAd8I)2=DII3#%;wYvoOcAGAN)GV<IL@r6^GP_I^&lUm-j7RJSZ(s#^L|iB<h&o~zOcFh)?2|JTKwhV=)XG`*ZXzE-XVO(G0xCoJZbb3zPYKy+sVYAdR-y0KN)l@kp^DlIw{X7CvhuNT=XSc%2H*@`e7nefr=Fc!E?d_G@%1ZU`lqfZu8F+Tr8rFw1nvy_>zey$FO@mF0OacoQ4d%BUtF(lSbvnh1bIsfGj;=0CK47S^NB#hQkL`szR}nPlJ-+M?Q`4pOcl_mSy*>@{SJxaq&LA9ZmR8mY;qgW~;;vd?>PEkWCt5>aJYe=wEia1Yw|*IKbFN8k7Hf5Fl}P67i-qVf<idr=%JfBJ%nX2_i6D3s^r!?G*+AvX&ixjhhWk{i9fSqb)7R{8fZz9#qX*^pB5`5Qq@@nGt@j;UD1D5RzXd@N92M)Rfdhu9-zOY=E}DTqyDwv;?szT9L|~8Ng!_AN#RizK9Te$kQ3$ETNR!wl%=NMY-|)oB3cuDUXOV8hwlD!sBxf-9?N@S$Wsk1<Ywqrs0>|fSU}WR@B`C!JCT+-te<M!Brr5vdgQNMXC>sH5EKK1S%dOGeh7^hN=zl5Mr2Ium(F^c(ft_p*fMcLfg8Q{RXU`=j1o~7f&eWS>&s_1x@=|_uiG=-8&^)%0x($;|PQqW{fbx3pE2011JOk8eBJj4$k-5<58r7=5yEXYlI{1nq)ykfhEvIU{_3q3?&kgEC(tBcr;aN_o-$+Jp{avnI+A`Wtw{8I&JKPEvH^-eYdKby3fs)dU8`%UCU%uMQ>}X=E&hu1*2PJUhyvcm(8))WW^O_hiKtrD%T4IBf|8e3kQwtqCqa|#K0_mr~+FAO+|y+D56ZITdR6Gt5~hTu&rQNuT50egj0lRBlTXDgE^>*0M#}C0Z81h)3L67uT?~`>{||b=j|6k!7Q&vP;9*3!LMuP!eZ78?CBIm;Y-DA!E0fmsI92>0LZR}V&-<=h{`S$zLIN<K@iXb1maz8-iQeb5Mp37OLIAvX&@Ev+Cw%7>OM>o1pKki4gh&|+6Z-mx1xIMSJ*52;=~e&%}ry!%Bh^Cn3|vkKm;x@S-{aOZ^?lB<$>#S#<4i$wJ=4EEEVGdj6uP&*QZ4~@`M3+CMvL<v#K~=u22;QlDH?wl&74NGNgzUwYF&=E|{suP#6>_rr`Y8{$T>ks?t=!R6(0iS*>ubfKy>pM|@FLF#6e?!P40vmG<$(BGM*FthIPIQ&|nEds52CRQ;QA4XYblaNV(;v*OByDR^IcEOR`Us;Tl)Krv|Pp`l6|m8pm>f?NA^%~V8;b@i&SsZ%w@lHrx3Vs42lv^j=s7#a1!M>S(POkPB41jYoJ=8vsDEyyJTKycH7ggN-a1i^vBPcX62BG~Fjkpe*#uWlypGaf`B;o6BIx_?M~&O)qoSo1xuZJbTrRBgkVER2d~v{gi{QkBV2nEDVwbTSZi<B<Rz&!LIseO#H!7>lO54T2%;r$rvLNNbhK25PEi08F~AE<oLGwBHtv{;FleAwsIwR9QT6Kv5tD0k9MSeceC!95j(-w0~_VSmnGyl>5-Z`o;Je*2=ez(X|}QnL_}ijSFAJ4W-3CO?W+poQlJN6hhy2Gq&956p@AHqd7p$;qdGIIXQa^!s*)Dtw>SADk5oS*D?mRH-{0r=G56zv0lU?>vL5##1|D8(0uNAixSZl)M0;1Wx23iRFH+2@k9cG8-U47IZWsN7R;ipSzxpgY#wH>EF|Zug@&yOWvf{H_K>2YNA1?6u{oME3Dz`;_cO}()%JT}E~ZZ1W9_zI3!P1{VrA`Cu;R@}THZ^tI@eYi%vyGdVg}?Zi@6p0_O8ub*S2^0+E$gkER085%X;?Bx#*OBt6*g=16b81L3TM99WB`cSuL|{>&1Ltu&Q#68)0PA!@5wmFZTjvE*y*CS~0p~?TlU5gs@k49qVXaOc1t@ZM?XE>}p)Q?V@6#n)z%VfL7w=1ySHqwYEVzRa#NSA?}T7f8)9;(Pq;cJX9bmC@@q|V4&LjJACcqUq~q1cXN-;UBbV&>d-)d&33dLg7s{m!HUtmw<2)wbpP68JTUH*9OLvXx)qz^bf*oeEC$u<#>W=jZ3QXxHciVutu#r~^!Z4bjk-~%y1;-ZlgWfH{b#M8ty;WIdc$??omx<`Up6O5l2C%*7j(Us&918!1F2FPh1n^SI=zRWR@GAxsVEJbclVomC&zD;Z$Gt@3mF7pYN?&lr06aiicgoowXC1bgsI9%kf|DFLX|qksZEd?L|ti=-pFpQwMKw64GfywY#L}7FeYdYE)JQ6$)rv)R1|=GJz)S7eE*p=NxDejKtqAD&>-R6T+|N5Ui;R<Lzm5B&@y~s>vEBrW!Wzb1mjR0s!v7o1|5Q_DtuWi&gyKJqnAJTFX^j}$ylKcQPha4pr|@>^udn(v7LO*&51#Qzg<)6qKgo^`{aG>pOe`Rp+6{b)AgGRFZo6#^wDmZ@4ex4Pd`rJl)OpP`0+hBo5uHZ_R}~g4X`7U*|H(>8Xjy;Hn|{i-&DRAnX@0AxHI^aEtyRt@<|w9{%o-u9DD~CB6JdwL@EF2jP0=-gcHeg5z_h5>BrYFW4oIyJQ`u3v17~k_!`3b@7sUjBa=2rA`IW~dJ<{)p30w3Cy)U)P}gR3(Y;-Fw}-IJh$Kd)q$iNZ2Kch2d$d7L8G#QWgdV@ehRBRehW>8-zNMovO5lQo(ulik_<A8S8)iR!69(@+_^@Z^#Zf{cS}gERIBQck4zN-B-(K92o71Y8)-~9(e3ln3c?{<Bx>ZV=U~G}O7{6tak<lj3Y#hGa;~Wq1B_Wbv6A~=q$Gg|%jGwDE1d!0+XH~AqHV~19L`6a*!LN#h1pjmFV;&FFcd_d^>a&(T2j~@`!CDSB>5oniLY=ke^c|C+`nAI)6LqGBpbn@L+5CQLVtloG&)D7p9?;PvZR`;}&9l>|zvk#RSjd)FU68mO9jz=-vv70O^{@Yl`XfR@E&E|uvm)ltg4bNKEYftZ!*w)z)iODHJf7HGJBTNKtULW>WK<0{L}H|q#|;q)YLz4kuE%<-j3nT#;GK|~o}-ye=Cl2%Xd|~v`7hu52_L#U?AP8tp7bMhrxQvC9hC7o=irp@wC7r#${|tlMN00Ezg-wcn<rvg8TAV7^JB>3429-S{s#f!oHx5`jCR>$dz3FeH`$l!4on{S00Z_-NRc+N1Wzk1gUthv1d<-F11Jgr5fmwcqN<2!DGF>w0Yj-99)^!j)=So28x*Tvs<rH*m|8cYT=nsRXzWopC|gaEDMG*k6KkLX%nuI|4yNj1!rpKhQzY2%WmA$GrTT0#KAS30o<d=ieNM#v3_=X9?5fSv9^_T2REuS!TBpFEd^`>OS&E4^s!;1j!!Yk)55sS<<?oAOmY<yh30KFjre7JJXK_X+VWc0UW4tZJ_ulgD?*&TeuP3Iddl{EUM#Z!TmLObJJ4AsC#UBVw2XNZM0tptjp->g#@V;f=Lh9ZvO=2sDiDE5)(6DVkcWvJ-FS?$hgU$@!biVymjXv39m^b%fCS0>UD#y2`98p!Cecc`~u$s$ev&m#AESt@Hlc`g5KZU<{=oN6Y0>0)iTl|(j+IO)61b8HYj{W9eLYL><qoxhB!@A0%ZGi+g!J$M^D7h@>MZ#NcS5@EpuhUoX<BBUrEG#T6<{BLJ?gDo9s1UEHOn4fvaXlc@LS#-NOQ~z0PaAP6XMqI&%+GG*+k1ic-?`7{Gg%~@bynS2E5ug&?{1fSTlK@8z5=ajbPoT~hmJ;%(IbuXz3HHQ5XO!l>7(8b`Kc%0J!ryoIGvm`PWbNp<9qCIew?yD(&+szK9BFshmSt(IOqH6q>NBP>JPo0(|<>)e?xCaQS!y+DC(v=2mjy0`1Bt}Cn1$Gx+kgZ=sh3GN&87SsYB<}-8p~h%_V$}I_M;wu^ZBU`d<2^bo%2*MLcyf%IHi@yg2EDk<M?=GkVj-$x=G%9bcT3J_#K-Nn?~9J5nf}J=)Hp9rWqso0DC>yF1hP++TO=ipiK!6rwRY_&psshtxvhJ&Q9I^lD)N0wG}!9y~e@Iu0O?g&<)L71!0Y4TL^_h$JLbA-#-|M(2U?26)MFLvn=A0txMNsTwS}yo&}C??v8fuB~pGm{>P?P8cUdqOvx`>cd7OFAaw6?eo}`s>DKTVOE7L>n2U`*+!N#IODQZ7B;aQ4ulo~LIZy8p)b3a5=c2q7hV2Bj<4Nkg#9D;8hjNN_7a=FkJQf%e3{&PUEl}YaWE%4S|KD1K{A;k(lk<C5$sn_1lDhS_@47gYzpGVFFvGB7k6bUh)^}SE4U&!Le)f}L!S^nN2bq~Zq69{F;Mp;^52|1XZh>GSQldiN?g0>Hl}GEysrI*b!Kqy=6e#g-WuBxm`7j^p^DSxsAqModM7S?6*Z9Gdgg7uFy`-VbNyrZS9F(zwP6o#Txx66pzWd{#5^GfV<FBZVpTM0@C5u1({eAye>PD)-dr)1T9P&!rffEwj&O+%M)BN4v9m!UPzq7uAvWe8<`9jf$yhwV*Bm;7_5fweW-+#@v<V}Vd6$XX`+5F79#6;WbSBQW<y0B8#p_Au1sMrat?I_QhlizBPGr?XhcPfJ#)!JW0+`wW0+>pG0vs%$0hJdbRE<DT6@ni+*8>0?NvCo~?(v~pJPkc_&Nz3cWgm>biOo(ukhM;-VPs$_;pY`5u>Br{M3@$7ItCe4;OA%a4d7Vz7q11g@R!dNyl0{DpL8qtJ*1CmOy9}{;lUMhC}+o=0k4;=RG8^80sujf0K-rK93B%%#PMJ(5=rAQP{ci57y|hCyV3=zwB@P@bVndtO$u2}W^7&QH*ZwyObMc>i#po1{P1+z=la{16(#BITO$Zmg9qU^H4j>tB#XMPP<DdWs4Y5|5~+GVgVHv~tj)nKN^u~JwyC%8puSe-wC~V!+s;TIBiu{0jRjOZphT-xH#~%~+HQ9L?ZDtQ0k4TTVB5Ya;$RFV5CG4dJCPJW+PW2Rd>cR-XncX&;^$0^HO6MRNX=iLAhf5v9SheQ9IXpjUSsgxex>s9%$|iqw1Kn)TRZmH<=TFb5EG@tN|m4U{_{SXi4mPMoG!SE`OYUh4-IYk9$@Enm!;QbJ@T=*7COnQ@-h~Sl)r^!-raZ8yplUdF+LE;D$+wV$JDb*XhGNWNak?GT-3aQL&t3;Yo|G)HO&(y{2Us=I#SDCzL$m@Uc1$h5L);yR<>9aPg5&mUC~-j4;XGA%gkU1exXw(<!NvZ?Gc4!y+wmmfv9ZL@FY|rK`u4x=d}Q}ZdASgZ}tJ#RFL4qpONCoQt|jI+Y?x8Tvxdm6qf(17IH_s1rP>~b?EjWeIbXa$MNLV!e=RCM^vH_p6^k}edAJWwrJPjrA)1K=qb{P^qzpyuy1XMR-R+vL6Ex3SxiAa)Mx&w@wCqQTe|#qG^aE>xOvB*`H7@<q1ImvIm$xTcxfG7ADV6<euB5PW(I_AKN`BZ=6xSd4!HIuO?$kR^X~c6lW5nBsvr!ghIoVw)C2X!H0>E>w2>dB$xFQF3it|DC7&6F3dvF(blTdDi-w~k*=>2V<e0`|LS90!Ig2SF`|%KTFzAR=YyF}e&_X3Fi^Kt{p;C5gBT%Y@NC8W-hc!jkZEpD#7Fi<aBO>vbW18P5Y({UgKex?sUEpfOwV(pMDbQZXQ5U>EJ6%DaNz-8_Z0%?!iKW82{A!q@ZYU4y#gryzZL+H<2Yyu}JQ$)~ZCS0TH!m1#1<D<n-O^;27J@iR!YYLt(*hlo7~#0vE1{sz+^v;$7JLqH+T5;buEHktkJ#sHBK&yS2g7>}vN2I1Ha)yiA`uQK3?%j*P4P2RlQszU@ZKOU;&og7tf^d|U=-yOG#p!}genb#RuMpXI*~Ke07*PhfNknE%eSt~6pBa*NK5a41M*T$q=XK17@*BED6hN-flR6{&Bg{ps|jv(dyl!P-fOWHnVtaPxb!!24Rttg7mE;zofXbC&?D0aM0`lOhN>+Vb#$?+!xVZ6*MNi|ogmhTH?s1{|HKN?g8)s!eH^|b)i-W6U~6wJ(lq&XM`POoky$4YRH2q>1vtlGD5L|p?pd2Kl4FmU<fTjQB{98MM=vqM58roTxHgrkfN_4ypp>3V2v(10P@tuaH5Y~3dlshIdyrs~OtsEOpNf92jor2(>KkqXue+zm<!sJ9afNi~x<1asD~8xS6`&%Wucc<`@Q3IQEV=V&W%`nmkFDIp&FH&9h$M3{SV)_ZZbZwPKePI=w3maJTx%6AoQ5yQ`B~Fx;Wp{OUBy?>^o|z>dr!EE;sZU#X#I#An(H|u5=g4JU;w~0joqU77}m%O!wrwSKU&g7(Qjk3EzeRaZ>{D)%8z5t63dUqepG+;*hrs14lrJui^@){69d!BUwSWTU&jIFhLDScK<Tftb~8yXAJ*}7h^c!%CK7sxY4-q`2p$pWrdq$H#?ZUpX2nAB7l*|!No^)ne3(WxA4mMTm)SG1J5CikDRi0b`uqw~-*&tn<gVH5!GK-+;bXQSBYvhJs~F=z@s`Ckx=Zjna>!8A+NNj&_t8N!ZYXeku15`2O9#CJP}4+dPjnZ^o|uA2WKhu)f|lHJj)R)*60{U7zck_Vk;@3Q3)|52A&}Xw*SEQt4+fq@3qy4c<OVSg;i1<FVpFyg?i6)f*#(a&7AwI#WC=$*Pj?G+(J97Bz*DSrF4HV?r|3xLrxd`I5T1JsYEGoXHsC*-n06EQ2__}+0?tH?s1}#_3L`g?*kpbs#+e1*@6Wc-!DkfZlIua;l^sYff$x5R!^LMpSNqU!g&3n8gjeP}Me~YR=88pgKD(T6Vo44xM$5cLx|6xcr3#d<YC8dLYT6*bIC<X_Y-G3Q09nB>JA_sfcB?7jGm3Ew8v8>*Y87_B4;TxS81(+fqH;$L!_lOcuVs&EIO2Ga7G#1l)b!i|wVzBNgWxb4(!erhUj|`zwJ;CrM(C+#Y4W^gAU&cK6WB(+ncN<~e=e0gsAQ>N>p>SDUmw69T@(#6e5+4=O1}=4Wh7sVf@x+sy6_Jgpk!Ek7=KO?0ssvb9Iwva#y+y}d!;Pq25GDPaz7=-FOFnm3>Nj$BQ-J4Jd<&KI@Ss*i*kjTS7o|~|G^6Qrgs$cefHLz_&I(b&NV3=p}m&llU_vNchk@R3!u=YD7{fW>pYV(b4+Ym8&<llX+kD4jD{mSQyb~=Vd)QWg0qR-#&t0!7US3@NnP*Z@-N+%V>V%;%L6@X3uNx~sI^fab5PKQ$*2^By?=|lI0dtEEU`cTs<xd}0;Ui@ibCDWqPtIvYMjK6(+K?G-%_JllWB3(PB7j_Kw2WmXuW%OIqM2f*y(B;j*>h;f)4FE@wSj8WVB>D=dA&)0;;=sD)l$7INL)3Jyw1xD@`wBUY3T5pw)E&F2F$whKcA*6qf)=;h+#ChkX9*ARt9~qVh=^s9^WlP?_m`S`Y?PqD@{3-ZLGgFS20_Dh5)0*o!foz{hsBd>^b4JGPpY8bu3B7e58gjK%r6V6LC8br*J!v^9vK6ta-w;aPH~&XXjy*l9W%<aAn~sq_4C$W!LtN*4krvl=b+XH{t<xBM+?Hk9cqyUiHMSPIi%l`PeJgx%J~g-i&_ZG8Iz?15GM?lPX`2JGlbs@ORD`Ewg`073|uB^lqJO1=eHth{XiBt_(*ISy+;F}eurI4D$}6=qXtr*N^$Jvg%!oJS=u?PIEha~|x%%BDR%HcP8+Qgu#Ixw(SaZ~5y~MK1fJUST72KSS_r4pxIZT<uRU?0A%5gq@RYJ0%LBP>1!;sWHeN4Ow_%NDl?+sDcPQe~pe93H54y_!E?{H@GUK0>pkB53TTcAtBabCa%V1o<Xe!qB2oX`7zR$VA0h7T5L{L|3N<X+M2YM|3^DFkR~$(J5I4#V+_}X<=@(aF`LRg4M-300qKl0Z7jHAhNWL9P{ZMWw7A2MHEc<2oOJA4LMx#Pr(*i%2_KSjwMT~TFiP+tej++p#HvDo-ZN|xQJ{|ok@V16=isnMlu}<%F;(8N!<4g8TFjv<N3k$Wn%k|8kXrBn6VW6$LVIm6=)Rx!$zjZqZuT$>LTjlwdU>=*SDx|!_-b|y)?;c!Mx6)YYTz@7+m6`Fi9xKHM&Trw)u;!V6KN(=vIUJ=_{*HS2F7;h9T7Aj<br?Lj}R;Gxo}|@wbC}9tuas^tgQ#6ZIv%z8b0Po%@)*Uf9mTE{1}B$4Qq04*J;e=Zdbl6g`~cWR+{)Z(p)QDguv<f#nDl&&rfTUHAzC(M_XT;AyI<~8$1ABC<ubG<OoZ{>M65$dK~6yL78$S2NT{+&@I;4BK+-;+*Oa~gqYFrZ=eM~JfqJx-whW&T--QCG3`!G^nAJ^a$OGvWgakPnhOYu&S}=xc;kYYMLX0`$`PSg9!R8C0rQTDGCl3m0o5fu0@G{5U17K1SImH*o)kt6Q_yW3vwQk;8-4DzWGKw&d@-*6PhS?(D9o7N-b7&*gQ_s&J*+T8Px@ciH@Q2I_HWNd?F|f0|Ljrf>qSO0hI1A(R1023a!+~3D|0b}$b2Ausg1%693p#W@<>nUT84HsNg<a%mt8SF#mKB<3oSki|L2*412jkLmXMW(2Tawg<kA2_;~8Qq?~J^F9QIDBjY0_9^0nIQ_WHU$bDP2K?CSRLi=`V`q8key#o-pl7g0$y3iP*QJ#fxzq-|Kt$?kgvNh@Yrlk3qe)&MA&z}S6uduuac<jV}?UzJh=i;<|A%}HNbc7%1lP$~0`2sC@fBh3rC&^f~#xc4iqA9lhF_H}dL;`<uXl9=_;OMb(4qs&Wk=G2h+a}3TR$7gA+C&jO#7A)*`)2G6DtFAywG|<%71p&c^N=!!WqnCh{^TPlq+Z!Qh5m?K;HlaH-pdcnu<ng2KA-Z+7_hBx-dfW7nUwYs<05hZgBsqI^*z3-t?=to*fD`2@)^5@_;GvpvFzz&$#XZJhTPBg-kGLEpx=fBvZAB7ya+;6Yt*Jo|ueTWT8YCXK)(;_u7Sedg^!pc_a4eaB@Md^~$#C|<p_X1c)?tpqfXk>ir12I&PLer`o2D$#GZ3XnG$fx^Me_rkwI1qD!qSo$Zi>7ij1uQYSiJ-80eWAdC&ufTY%K7Qt^@Fmz~(M$flWbaq^*1iCjikPQLsj7dUL=9p$o+QJ5jF92OLx$9W!^PRw$GB4ucwOiIbKp;K0O^L#X2EmM@TiP9@fWp<}KYco=cKhsqNp7c}Gn>DW+d{1vZC%)|$7S~llQXlVz2Zl^*E!ePbE=y?RP7ZXelp#UO*K%d@u!SEy3+bqmTUrSy8wO}h$CN2;#h<&iQ6l%d+U{Nt&yOcs#%<B3Z%{Wkt&et`W{vJd#Q|{Ru!+p1rIt5n^v^Fve!iIx$(SQ!D<q_h5_DOwQF#Iz-$}D*knUPq8+CP!@eGDy`c5(|nwPI$ECzNJ|adr3h99*Zcyck_$FY25K$yrT7UYf&?M!z0tuL;OEQ@S5sh;F8mxjf}4eXa#u=3iDUkmwx(>3&}UD;6R|NR$F@wC9tY=vgCo4Bl!bXN6I@K7?_ETQU#72vEwdD#5SoHi0!AY9$%z$(Q5aOb`WEK#)0__3i<BOG<X4wZsj6hVDt3ZT#6fC=y9nCL0L4aT}Z+<d!7%X;<DI(Fvk$;I8??>dN!HJ}SfKXrsj>1KhbeCF^yVk|@UR*!{D4r!vJf%$(QVjH$U=xRyR_A~Hxh6q7MPCiIC&a6xSd^AND6c+uyF=6FFBd~azW{!kpItl`#tEdGZ`A4|59LK2GqcEy6*U<vd`^MlEP)N{2)vdMunC766B2&)QCJT|#o#@d+xEpsr<IsB%;xE@mzRAwBN1rK3E_kPS}5m}^Aw+*{^jI{q?PB)(r08GYRpkJI*-T`XcqD=RJDf8SYYtub_rw`pvAqN?s#%m769<b-Pzh2;@*YA>_`jBN3TwJRxu(F0DR9yD)ZoP%FS{yg3ZQn_Rq<6f|W))gO+m$RW=yGG<APGb66eOSI1a(jp)sQ`njXdqOlH5QfwU~DCOnI2YGW8Ltg0{om&6Z9y(;;?@!mWbQNhD<wXvR}vs;lH2<{7HZKEGDZqB5U0mZ}!bFlvX;D{ssQn7~q~?by9M%1G2E8WX)|)OH_lxV`OS33_k97?s+Pb4WfNoZ0mVLWzO}LH49D&(1GArg_Cu7D(l6wHGQKFAb~!FS|D3iXt7`A4El(3mbyDJ>$WQ)Y+CDW|Om=NQOKR#^W};SkYflJ|-6atHJGk!M4aHu$wdj>$j%e>_pyz|I#FL5vuhNdsK^=WnLAndEZc`(~KsBehE~FQ23i}7>l0E&A+zyx9c}xufyYbVS&Rw3K_XbbVTG&Y>)`R{_Sxp=^yHOr)La_6+0&Dypdygi}6cn1{(G0gW{*iAp9zGFbC(vE_J(Ue)b;g5+hVm94RPZQM<#v<D@c_*V?^HDH^2qT5>W1hb;c4C0ND7Io=icc6gWd-th;C^b{j?pUGeNQpGs0M_v0en(xSwib}ZwdAuzr?ETwQ^0BPAo44V&H;|P8laZ%oAPSdBLN9sv+4ET$AbD~InY;-#`-Y3CRFn2gIhcUNuZpTdBK)vt^4w5xSk^=IZ9k^-0U{_zxEx!(e`3XQ-G8cp{K=^srGMu>Z;ttG=h^R8!WzD<o%O&%8MMZ{>-6^Q8VqH*o}gui(;$GABfpvl;m~Q(xWupPp1_*`PswmrEP{=<ABu|Bu;|*qm$}V?XjSL5qL_mww1jjw55l>pAtvCAJVw@mfuGAhJJc$Yvj_rZ*3)V&e0(Vv`&vkNJc8UUnMO1isTC+(p~*h9i!r!N0zT>pCt^p`bq{E^8*1U`DqI<mbk3kYYi%k`nu-XpUYc&>IohunTjr{Eh=uD}X=?*ocWXf3OU+og=11Dd7$lfM{N#6K)3pvUECxt9kQ-PnF-^vYLAkwlDr7m#xIf(dcn@o?1kI5@k@feEItc!}bVKaUnyV2A2rM$q(mE3J5>)CR>#|f=g^+`G=JGtCZ)6}5XvTID)xuI(mRxhf`fs3##}5VKT&n^5XV1$NRd`UtgYAe$k?a!{0IW5duDU$d!VI$`7;L$eO_(%s_IZtS=p`iM%LW*UTl7$}5Qq+kkqqR+^PA`<@h4PwULt5@02S<1bz!Y}k`U-e<i>5tVNA5|kmdO%e;K^~9F-+&v{VO5W&qaf<2(OMrHUX>mkt0Fdsn5#qXD=x1%s{+q$HIIuYz1TkA)}f0Lc0#!N=%cS7uuGq}G8^@tx5Gb3+xDI;w#W!Qh5=KiY|s0xahwk7B`$^UR^0pSmLLhnkUawFoI%@7_Bi=k1Uj2$;vQn(e}X08P$cEJTUj6v$BOB6&zq(U%iLdZS)#rz#sCVVmsmp0UaF#E;uuctBz4xtWQn^q43M^9;IlQTvmV4AI%(+(JN#>(Xclz12LzR?q2U1U%!F$X;HZr=OEXns;dOYpejqm8}+AmHhX##Z~Q@Sl&VrpGdzIOjOXr0vvisUy3-+X>i|suhA7@{c3Q_Zn!TEJ{VcmkPGwU$8git@LPdz%X*F4LS;G<jG$;FjjX#Z#J9Gs+&0&X6Z6q3yb^NeBt?xnBsTR3H{9mOv2!q!bh$5>U?S>;WY+<?jGbiy;()xdxLnxg2kMp-`;EG{RCU6o+=fhZQ){v~G&2?XgKqP|5vLbaQ7vfhZlYf{ILud6pOY4_rd~2QK9OFuv%iR~$Eg9F6~`*uU5Ox)3|AKHHU9!|JH<&mAfkYL|I3_+DEfEt@CkYqggB%6bdY}SPT5rl_*%mYZT8Kb^MwvieBcP99YvGzaTXb0tKN&IgrJ03x?=KT0dXMBIjSs5kyn8NVGj}W#a7p;QoeZ*lU9wMABG><T8b6Mq6M&&&7;1CGf`{+ZJ!=j@<Gk+r3&f-h7zN#nIC%Aq^U?$aX0p$rC>txZeEyq<d_DVe27(T@xc_p$9Qf5SvUd%L0$)LAyRlh>roaNKPtxV_8#=<xzG|Rh3?^MYws#yzZs93j8VH|=fX6qAZa|g7)Vsb*7{3j1O701tzrz}>r$}MbV(CB5Jdi*eDm1;r7or$)^VlrU6G}=K+>CD&Aa=9MK+eFc*iqf!xFNFd(w#Sm^vv)KlmiW%()}*$lUDVo2O4z;hg~VV^d$@ITAALa572flCkSu-y_p_puKf+Vk79D<7=*aomhiHje2RnL%Cvaqil9ehhD6Q33jtYF#}*L9UH?)AhKJgCq_&vN%YHGjO$|C0CGE<T^YB!;0-V%E$lg#9C6w9I6_d-9_QW|TT@A<cGYwREBi>XrpLWXo<EvX!KtdJLN6SL7u6u$V3{WkLK?!f{VlS^h=I8z`RKGtq(MQ?QZ4#AtRc0eec@wWk|>uX0c8x*2~l(dAC;G%Fkl!`q}sg&Fv+Z1VT+wFQ5x=}nY6S(;+L{GR&;7-%5J1bX&)v{N{SUCss1mY#&`uYlnMRl8r=o~b~cP*T?#2_5#HM5ibx|0E~^`qPe-EIM#K4}{3UpfJWad?oGwhcD^c;V$df~y$178muOHwcz3^7m!YdSfSi|E6i_^?UnG}bIKS1r^*iGq0*I4UX`k_7rw?&=!J8WY{0D|ann<TW2GkZ9L6pW#0&HvxSu}IV=Z_06iy%b^LH5_|aazl7iEFjQ!WmGFiV5*uEFI}o3Jokw1$H-tLtb(j%<)ZdW&Q+}pFA?D{vsAn=jl9ox-hG-rc@*|zEudZFEu%l)EkDk9`Ef9Q%@#j)!{l&W<9McIS6i%Z<Galxnv;Iwlt7EK>S`Np<0Xb;pMzCFG={#@59o}HZcf5@7aR;}DSyB^K{8XH^U)Zw&5<Ec{h#16j7Y6q#5FV0IdNL?B&$|Wa#}MWG7NYQxPj*^9YiR>>UmsFWkpwt7DZ_7;kxnj)THRcIb+DR$GEa9YYLyP@JlOai%)_{?d|Bg0n_vOrK5xayY}Lq_U_bgQ9%>1Sx$0vyqodAB2B8D>i^56?%Rzw2(usrY#;zZfsx}taXzwR(`8#-e&zE8FrO>~p#ky<CgqUZVMHT#^KM8A&l)F+g+Bu!Ol(mm)pzzBmMk*M0~)x-Vo<0nZiCsoeb+@fn|c(EERd-2vBpo$$Ipg$x?89rifvJ#9v0GsLbz(-f2L(mkgK~yGT4q4A5G-8jaj4lquJzUI^P{e!!(F*)JpUOixA^a#!abPxVC<t_lBCvivuPJ^sG_(7sQ}80^hyXCN)?t@{|1I{4qJhPdv=^cd-9&og2)Qge5M=q#J)5XPgQ*QpMq6CFo{f+C1^oHo*pzQh+&Lmw@i=@HpxLl_xiGV4OS`{Co&L>0#u_Qt^UhRvx~#9E1Pt1(DV4+RAu^GqyTjhtL3Tyevoag5!~Qo*U@`NMG8YeMN_>YGwkod(8;$+y^aHxYxk&y6hqIp=FE{XjbwOaV|-dm_mRcG~W(&2Tx{_TqmVSs@F`peUfx}(8AeSfuKqBP{ZzfD0lhdby-dxCRVUD_K?sfV~3?sM%+)0HPxh*f+(-sL+1{K^EC}1H$OWY^K-O8J5cyq&B7LlpqqXo7)xbgHkXC}dWeW1AJ0dM>OFWKlyWW{W{pHWjZ0U{0Twdq)}`;k59$F5qLSp%@w=u;`&CdLpLY<ed=s?Bx!PeIxE2-Lgr6p4L6$zKb(&737zcn^h^Z$%jv*Re?Df3+Ek6@x>e{f|-FWP}=xJ#}qDJYb8E470HGgNzO7vH$fFtd9{o@6wSQ(P-?8k}hZGi~~eK~qV-pZrs8e?S4(^VEf(in&MR@~$$IV?b7=O`yx$9B5s#{f}K3@v3#%q9<$pmDxw92pz-c-8PMT~2J3A7m^ga7_i+*G}TU>I=Jr+ag-#^lI3{buZfXmQqz<HQLh676L()0}ZdvBXN1JLe^^(X?uvbvj8;RNH|yTCu5?oB8)ejJ78&o%+DOj;@zT7NW_6GafVv@pQk^nfZO&3-E{K`3H^<(4(3nj0zpG5$XFYtLP-xo2*Gr^0Ej{vXNyP7d`7|~WsB--MN<G00N`}{;{XRN<Z^kH#T$)<d!#kE<{6;sTWAeqcj&;Yh$97<P(so%t>GdOBSUZ?AIW(i(H4DTAs+Yo60^{K5vTZAFbB^BVY-m?EF>){u>B%IFiWRs{Kf2L&t#p?iQyYuQ+)7<e5sJRRHGJR4_K)bQ(X`RS}4Tt2@kFj?gH`*FxOB+pal3=l21NEe@G>emQL7P25uHSRIVO&pzq2WS2=VxQxtNX5I0|7GiVbXunB6phZioAtQJ8$d7*sk&?)2&P!Kh=iz6j01z=iJw1F8F8OsNyBOm0IWmfSf4GNt%De?-YDDQ~0r?d$2aQIAV1Rog^bxCpYmPgXN0eSb*PTq@JK++pEsd0T4vTE+|KfTqZ$SdTKQoijyk5I*zR7d+Rl<KzOei&x==ptZ6v<93v8zF0$CkXrIQ!AmIXvIlb#8_I0CTvA(Gf{7q6~EWTGIy4VGvJhO!WlbGA)^{5pY6NT@vvC+27N`zI$10(56q(Vo0{~&rQ|4hD}XQ<q7qZ)UhJj{x<5h|yCufS|Fx?$fxoi~1J{NF0IBAn$HJ0U9C&Pn{oQ3?2t8L@Xy3tzXC0m;op7`Y^>wW?nH{pOo8A(3Fv+QMJ+_m!h+C8|wf-nm9Kk3#44;G-pD8%W3`+ck#3f5Q%tucFl8M<&iM|q}l$WbN+N(b@*S-;8*`fN1%(;LyL__=-7Z!T{Eg0`k{nqP;Ccr>$ypah^VHE@$qr=%EZ`G8Fv*bUGak>R<j#vVVGp42)vfBpaFykaJh+OEm1eanrWk}v@Cb$_wUCyzt4=#>m4;6;mh|&wc^0#&yx-%79Wtcwb_%3RY(LP=Ru8b%kw2=0siqG+9|6j<f1F8;Dxhb6E?vyJz<hC9_rY1qHUUQ$&me1J3iZQmuvk*zz2Btq0ytEcLXJ33D#H^YeOzN4|csVmF@&F0TAFZNbOf>)52pge{eGOAl64RifxY74{7ewTjTnf#H>O1!Me`m}5$MeO@uCT%Rz7^sz^>HvL=H{r=-6j!v3<q$h0A?6u3W=Qx!-`p)duO(I0Sd#Vj4G!kY;`?KKp6kT{MB-BB`cw4RsAlbT4-{PC6(?UV>5=zl4bH?2wYH3t!i_o$Q>Y_0#CKlQWSK*s8&o23JIldfl=Y97?ITYvs2Fp(P+AY0WHf<BmczRC6OWfr6@Rzcps>?9w1~G3U-d;YZ$u#gmD+^)KVNvTa|!-5fnv`coUA=$e1eDI9!cD(MGTj>Y1*b5&OZ0l$D8Kd<QN4%y*gRMvH`bnlWA!(>#aiggH&bQOGCah);*sR&Wv!N@dvAX)}!g$U|CGW?R-ID^BZUQR{CTv0U-PS+AaUD#*~CtSh)<bKxfb!Xd%wz^>$T#VY&K!=gvhxR!Qig-hHXZs>oJ%QEt}2th?wllQCM5BCP(H(Z0n6V0!&i6yK+;Xl|rNLP)LBnK~<AnbkOkEXknwozfE%N6~Jh73NRB5cB))hcdy5oy<P(2mFtt7N^PalDcqF!rtjHm$8uf!F@VC$tbSs>9kp6D?B4hg39%xM+9=Mw9CiSYBFa^2XgP^oHU9earRF8$9X*_OwL0`K)%h6mnACouiGU?w&C?!0v6^a8ezb*!Kjc>_35DQn~)<*KorFu6IwmQI~6lxGoqp_l^LtSZ<ce#^{s@GkY#Rxv-;)wAW-moFEFqU2W)3G(jb=49T1{o;)bd(*;_PpaoJooaDxccLI<%*k#jQk!Q=TkjrSAcVN`>z%zs!xgdChk7AZ;8^ca>?`3#$<R)jFsAS@|zJZpAW#MD^?<9*|>#4)8C3GQugHQ?ZGR3pKt2<GkU9~uQt5quJheDF0>~kDS{t!ivB0u~F%e?YlcPJ8O0Age^=}3g%_&_T)hU8xerCfKK;xZXAA%AByy_B2Y%(aCxs;<G5o7-8qMd$%G*0kQgW;iO+w{znsXZd@FHQ46!R>E@Q_n2!Fc)vxKWvF6WeGl4vE#RRG3Fb@aDQgzr0NG)|lI_l7YPwCPMDe-mY7WFy>$Bv5cQ{j8S%3m9ywt;eu_-4IFGM&3YI;7XX^OjU7nao)(zK188S;<V1w~SwZX}sQbqk|&0V=LkdIkGHi`h`9`fKKVR6m;u)hS`kZ3<Rrw<@PoqUis;HLQ+x+0x+z@L>+xh>c0UTv8@tv|^oh-9QYAr!dW^(G6W_8%U(oJ^JZDuVG~f-zTZiHyR~;rNMe4#X_J&^VO61XzVjFa>j#;N~vosu2;~=GTW9~x9$T+Q*+XS{YHSs)^t$)g^)x|%#c#KP*tlzTj}mh8==H{7PTY}I;w#@UW6t$svZa&rby`Pp0%nBf;rl-j9r)}F(}cyWKMgL1M3}_ps8rDU3lo2xna*KcAvQIJ9(DaOY#3Z@jSp**ETTZIoTQ~Qd=)ndR(U6u+`qQ!9y)ACAFWWX(<%y@7E9pMigAb8kZlvJ<Gq|$ayLTsN#k8hDan7P)VqsK}^ofni^;Ti1`cS^Z#_J%gC-MWCj={IZ=2e;87)Rgh;An4t;Hegb!LP@6e|-d}WkhSG{;TYE=k2<+2PPmZoIUo0eS;QGtnhI<=M)HY+JZYI0;qZ8t1UH8`i!PUUo|knQP$;Gy<eAcIsyq{0gVeP(vFR|pEex>22mN(~Gq7X?-0YOQ#_B|JG+7^r60I3|U0Fy)PEoJO%&aItTzW;MCXtEonHwn&``fFY}q%SQQQc-Pg>23=vY7&Uu<WLK2B?~XmI6u!31_-p3~H_lom%%_0j$=Gm_3++1%zfKt*@L4xO`4rZc(OaIG0(eJBaO0)_F&}fM4rrqH{bN5#OD2g1V}kFbJk{Yv_xDdm>HUATzpsEo0+Sgd&5Ot(((0+Ze2tDL0R&likW{<#&wvWpTn+gJ|5eIGIA3|qv!4aO9iW>T_?<5BW?mAaGqkW~1z&Ui{8zV*R7vS!x2b6--N3W{v50zQanrL>FP6w$DD0&TmW@i074Ajz@z-p>S>6wgNVwJ|A$b$kgCye1o++@xCw<h=2>Pmgb3Fi?J1|AUq%IYOH>AX&Ps|!q=^5Avgu_du9y$&dI`6!*4bPTFHy{Iga0FN*W2DmF)v^}?VrFTL<y}|FB$R~?_R25oIQ(db&?UxWRUA-&w{f;vVL?eAMlPIgT99+EbXnlKr@O+^X85sxm+Dc?QiOAWF{ZtYRM3xD{ydp0VRJke+Mc-%<{ho@!_|Lo9vqz~;_UP`!<rEvZT<j7A&`1OC{aHqIS$PStb67h6}0o6QCW>jlf-DsbRYICpr)ewKP>m9AUlk;o#I{=MN|x6Kw*J{rA9q)o=9xaNO6#iiRwLtCf(UoB;I_G2bFNT%N$8a$-S`wSaBmqIB2z8J|wE7eKU1vcV<|_Arx7;cYB6|4T8{8S>q=-Ap7ljb@+T`Q|fbr4uNbUCOjZ)?j)o2ux;}Gh{lNQGk?G+jtXEwaxZij<BT?XUZu8oC!w0Z8VNr?6k}MaW{Xh8WcwTw5sxJt(iJ9zTh+-9Bj$tj1;3_J&RZm8*kO`)cgsHXm82a3DzO`q2&UxR&^zU>uqC*uI=bFf%>`*)A3E>1kY@-Pg(bGssz3;k&j^U(&Z|fo%yheOdcicY?4uPzA|V2?uXU_7{20@u&U->jds}CY64%?DME*%Uz3ovGH^fqojR-YdM|;KN@-}dIMqe4lnCJk(B5Is!E{MOa>aj=n7yA7JZnzqk>{BGb$<qq=-|x3h&^@GV9k-o65SeEF==iYV7AofusXY7KN0AHE7`YUl)O3sqDjatR{ZApujI}SN`$?3X%Q*<o4_L(y3Qv&%6sI~9Qxr!133dkcuOm)|yaeQrAR_R+EIGOca8b1fEJj_#nrv%(!mmHT-Zrv%#jqk%7FduP%&A_#v(DljB5D^!wuQ)jq~<LrHe+3O`xmtYj(1b1J?y&z`e_AK7li2bC0^Dpn4GnV{N1{>o+}ZY<`>i$$&d_1!_u!Uo&8urp%;<CVJ8;Yi9}|~SFj?GpcjE8(AkI;5zzTXeG+aN27b}Z4j-NcpNt#F_fvb{T5jPUjQ3K|DC0PtKOk)N$BdIh<UsO%Ede{hxJE}@qS_pv%dpc)g3Z+wh?QGieif@}2G^_sps1|V3Yrmcy^c%2;|K+uEQQKX?g{b+TpVJah1#BHp#20~DYU}M8r`#<DKdbQ2WVZ%U1mX5^Fv_i=8s{&Y7wKl3RE93m$Bes(e`@gC0?)-o#+KBGw2PqAtHCzuvaQN3_ed}sg##ruKY=7nYh0#O@0_bk+ym(UU~abX5N%Dsd6xysYf+q9W7$*-3_TIh<I!8^BzvhYhbpvpER?CgA;pF)pL0R3(aq9*LQPW7>|3rQ0a85!N)v9u<XkO=H{BqAyt|w6@cDAPy+2(Y-m^53X?@doDG5BE7>guBFIFsd_zGSIY{(28FEyRFq15HnMj17A)8ToqnIsFR-2O06U%@AyEOP}o0;Rc?6-{zf~$<<Hfo$|VL3(__&QghjPRhZE8HxRDP(K%hj0Pzc1X2o`zBugsKwFC<A?6YOf*)&pvY)b-Rt~bF_QUTdj>2TKGs2mj4Zg6*K`QfXxmFN)WK^%$G2Hy$5l?WuEc&3S&I{`iq}SA|Dj`6VI*W>Zos4MKYy&*p{cMN?B*eMtAo|SuYb@;IXf3E)jAiGyIQ7T!s>%=X5Ib|R<dDLjdN+G;}Q^pYV%r{Yzw#;uFQ4*$E1RXDNx0&Geal2%YQ0<*vVMp1@C3%D|KWX3Z;N&9Xc%KLGwm>;gxfNL~g%uv`amypc`^RkX`pgppOeQi7Bc|Q)Def#q6>X>i%GfEtHRZ2?_{>XgWYWb&(mo2ZZXuJvA?4=Vtmt2b5O*Eq{sAV?{i`;n)*tNSsV0NEYCT<Z+8q@SJKi$9jRvg6V03OU=-pjSH+HY`>Q?K1b9kXvx`z1#i;;>i7AI7qK`ZFP5*Glr|?^DVFb^z%rYczQ&g=I>ochBo0o)GZR@XxB`v@*~Hf7Ve<(&(QArX7wuZ8^_3EV3<#$5?Ok&Y;OGPzMl-Yvs%nVLS;*4oLy@M(h5bUa;#H3u8p7h)?yN>cz|bO-RI^W_d_z4N@}(ze>$*)TeCT$E{>8Az*k8dOXuSF<!JQ=z>($biSba^}T(d&Hr<V3xB<|CdOd+XJUF`rX+AM$1=TfuJNoA}s3%6z{9dWQQHs(vmKQsWMI}|>Lea<m4nnW)ME;#XwdhjKmYvX4ujpiPdZ5nRDD9RIbIS_SJW@sW3YJ=ZQ`r{H2Kl}y@u=yGKIv1!8;Vf0f{7#&nok?3d5l@{A*qbiAo?=HZZ<N@1#U+q|KPM9hflqB|^&6vuf`)H(L+H*9Xf=9uj!NMBqkHjJ`&kj<v@=ifhpJy+9wHxzI^HEm&vsNqpz&9vEV>L3Ik7W)D)J5DzaW5$x^;;&p)Y)nDb{#429%$zId~A;lq}S6(Of?I2+aQ~jC$I24Gnv+tOx2!5=|>21ZEK!8m-Aten#erUBfG#IN8|A!D(DO!aMRjLgE*rzepVIGs1+Ky*E&~7D?Iebp*v^AX4`-`=c1~&ygG&Bg3cAg}s1HF*OEN`irlk?djL;ZB$rOB@c#~YG>l6$Ney8LcT)kwTR#u(-0^)PGSVzyL_l-6nO!2SIZG+3V2t?wa@FPeSd}l9tkQeaZL06uJv$MfuLg#rlF(NuR-@W5`K&-{xD~6a*B^7^8~Skl37Wfck(5TePg)Yq=p14fhL%Lr=o{xa&MN#>;;%2?L1|AJH#?>cnl_eRPC-u%AM_ry5k)jn)-b*8bO(+ER2AsF6*mh#GnAfu;Gep$@&O{Q^FxUuRoeBMXr0?@=6V;g`QF-+_A^mfzk{!4y8O0n;UIPc}5UzTpkNSZfwYXFksW?b}a8P9$#*uZBiKp94x@Ii205wod$^So&UH~-a^eX0hcSeZ&&_89t=j*tc$f|15hPnxFyuZw@z`8a0niDCJkOXWL_|-ON0wQqs6;?L<K*%k<Aq`+Tc{fSMlEzoBOa)sMQgqE60~r=@|jrNK@?0lgi_ANU<fL=EuqhzIs0oJ1dq0(WcX4H~N4a6)Co11cxrh@_Gi5ey}auL-zP<vGPfflT?#~Ynu10WF{u-YDYbOLP$t+DYWaeM13QNpyQ7jR!>MG3sx>nWNPqNUAedJ`%%e<Df;j}WHlqd$7ye7wrbq$5xxc}l&)g+oHa5r&dJ$hR2c!c{|^AE(MhIIjF(Y>lLTQxrxmX)DIqe%u$Z$eo|h?<R=lFf98e@_F_Dziz7NMS#h0H_{4PY9g<3?{i1~TdvdVA}#gQZutmVpaO2WK~<W2+uk>|ccS1?mHfYmP9V+4qlW1txba?)zUaF83B%aa`{(@X-3aZgvKGINlHG_@ltKfYYeAE`KeS9w9>u`XX49f&^4d_a~B4=3Dl#J(F3Z`x<i7aV=TSArRWsj&r-{S{~6RWD}BbyLS7<pG^gYx^C<j56uPNq(2wv4$OE@fm0^A(C02$Ss-`yaYt7*_fi4Ll4kdK#OP{P0-RVP6#k8Rv5JYGQP-Jt>)A+EJq25gNql<rP3;Yvw~Rmub|DDMUKDc9BfCMm(ch-czxAptOcofLB*K^2nfHTc<MuixM;yB9@0%u#MN7^3yvIYi`dA2MjZwC%74I$7sM^2%NdV-g<+qGG#8Jf#Y$Z1Wt|8|hDaFtL~+#Awuy5QN58rP%<y&Oh3gg2Hv4RXaXczLT#Bc6XtmJl;nUJ!OeocXWR*=^MQ@UQtHvi4GC(5rP-E(mn%7{Z9bQVp3CUm-Ku~+GsiArib$=RonMEY!rUx(T6!F=ELpB*Gt}u!7Z3{d8*^k&KKhgWY)fuZw*@k{+TiB?5h}lgQssXLos=4Y%t@)0M>ZK<~lfYi38J{GH|K65)jttVWam$kbW3VSd6L#e&;P`UErQsEKCAvSH=m_Po`Wq6vNxk62hQbTwC{Xb<=S)jyU;)cecbTC9K)!K<s_P;N7%e7lh`vr}Xx0tyk}+dLju4rm{30~sHRJ-u*NU75c(|{9Q_Y9>G^z`sZm*FJtyhBCRTtlIXfLw9vvWqxW5q_N^cm1BNSyVEok3wiwT<U=Rx~Raf`W`Xu6Q6yc{C0z-s1tA6$c23a=k_Rzt60(#Z}3@y5^G!0DZIHK1{0F`7Vh2FgrpdRH3h7WDw%sb(|6Wo9*pcq~ZLMI&|^7L&@WQKZKm$9R)l~gq6QrouV_#!cG-^F7iJv^YD^_u&ne@mesfOI+F)b<s{;uhB`#BflrlTH;Xp#IOOTVfg-c~<pBM)pcLn*@+r2}g&Da6)xD9dz9d%F@A1bOu8AnGXfL(#F5hX7n25|Xps4|b`x(y(?L*Vv4lUH75DKWc^Gf?Kln<koTrmo`4Y|aKen%N_03(=V6x<Z)fWM&Ukrw`1YQ|Jn&Yl3LNq&6x^GHww6?%@eHuSL_NYGA;{aGMBt+fa7(E6NRMENPyWW%~TR(W~Lns`D7)G)aqi9--K{uzOl8IfNKeSlM~6r2G=HgJKd&LCz@w$cN0NI=Cw04)GGp$e(dA6^!bii`5W1>)M=ikPJHrXMLL=VN=AfgR9b+?<|)UlQ#Zz<YK==(E5%(IyZsfVAROpgJUI^!!?#cL<}Y<vVmBJp1Sp*|nDM<X@Fbx624ONTJiSEa1c3y^h?(EjSUA=Hcy)8RdeYxm7TeN7)>kRB*kj5v&C0D!E~+!NSv<+gl>)&fPat9Vb0x#Sm1ZB<2g@FV{{PaW;=!Xks#63Q4;@+CC4h5cprHbG6rONM`G#sp05U4hmj|TvtUl#z^kWi!o($3J^(ia@dH#G=s~-W~`In;9Cfb0VOPa82Tg~MUce2r~KQ=(Gl|KPJ^_T0KPd#8nnP`V+kk+(d~p_oJJO;2Y$j^=eDNauL&vkD3oLfO`^JNqdSE*=rnjNMcLFL+(K$@<TIS2Yzte9w?jfP%8IuWP*pv=cpd5?vy1Z`*O=-pQSwcpVfz%CcpraR&4J4q4yBCGu-ZQ!_RCi0XgLcFpOmzKTq3sca1+6U#RyMTl*N(rQeq<JrvUU-0eiun8Ay68QFi=ULUJSYh5q0<DPa|lpXk)6`}Wf>SL~(nRR6y3>%K3BH*&-TBb|fSqV7$h`p3<F=7D+H&)TL=hKSNGZA&n$H9WEbTSN<O5D5PyUu^V)1||lvgL4HgJ=1<lVels1#aU3m+oeOvLc=q?I9G_TY9fL`zyi6yOk}#edhiPGmmh#4&ampzhPL<LaLhH>kgDIVwYcc*9$?fQQ)MmSJ72`0DH|0(u@~9VQ()m>5~v=ji|8}5I5C;0gBmh==<oh?79bYiIDR6#Te(5mn)`oHA|vNuVvt@9p#sOw9=O~u;1|O>Fr8>h&gE(B2FxTwe_^!P4ZEi`kleTPhZ|4bkE)vQ9jhZp>nw>(_%X)wuWA(Ma;s#OSxsUbe!{|BGet*5C12tlC5{8`_i)m^=`JtPevFUz=G96vxpIc>003gc;6u4iMcRh@Qz4qj2@N>MzgV>UY8Z;5s)Y<JuUf5!Wh0YU&1G}jcsY>Tw@#`9=*ewp6%sCPQ+`Cc5p?ZqXBprciWb!$)Tj<obn!0zHSVpd28D1F0vfNcj}FNQxw!R+C^TukUKK0(UhVd$qcqtkweOsIgF=)1a*Ofube!4R$f~<ZEgf}4MZX?i4vlnyA=}i14gp)^P~&^c1%r^KrjSZEa><0aAp<Kae{;<BF3J>0gQV|=_WJ*Eewu^{B=J(zzcv7d&FF4TVD{d8S&yGr7Tl-bkiJ)LHVjzP3>C?SEob4?`-a2IX}Ec$%FE91{d1y4Mb-N>0we-85(`IpZFx^K?4J9Ui3@6`1L7oZxJ7#h{evYzECSG&W|ANANA5uXr#i>Y>XFdi62&4aenk6enR2ylg4Y>>dmbcjJV0vxZ7QBCYAn04^y_qcWK}YmD%KYFiB%CNCnRe6p9=%ha<ce=bopkTaRQTpiXD7I&Zf{iz)cPn12Mzi7|E}4LO5O?U;RJ?)mItbelf)r_>5~O*Xf_`4P>J^5`iDl*hw4ECC`;%V$y3ovFOe6Z*|migs~lme6d={3Q=g%{P~(xeuB(NQ-AMlXf7a#vs(ilLlOHi0}`m-)qQltL85`jUeV=C!Gk)G2>#R~qNK^c=lnplAyJ`9b7zUu7NB>O1gpL~c|#@ex3;4wvzmb0V$;=8lZ*<xfFf{=2E@S`%U-qI76nM-!0r)Q(E*8l1)6TDcQ<gfJLH`5G)m^2qX33vs*tZ!UGQee^#v~3B5?PV_G2XkP|8)LmXClm&Xv*=(Sjze^D3V1xY<)oDyh2g$F~fxLY+8{p3XLKh1%j*zp%{22bGp;kmDAM8SL>TUepnH7amd@clsp2hCDbg5MzabrKjZSGa;Ppi(*Vp123)Y0Pi|5Pdd<Cls~NkfP(>V|3%&XKSU@`J6{?2`wx`G*+xt;Ba(v^zY3xRhBn=q0)$09wUI&!%%^Si-=AX#^DI<!cr>r$-Z4`BFf2RVkOthsR4*?FFL8Ys8kmt0tZe}=+Fyi#4D@Xk<Nzna;N5h-w0N)Fshm{e^6HtIOd=JkLW^M+niY3O1mMq-J2vIrsty*Kty@tN2pmZ0$Pxew2X_etOT&SKm!hihu)wwsfEBazX9|3G?f5v)N^frQ)kJLpq&(EdKl5J=gOt87?okW77szTM6R7{7@hW5j^;gNA4)!lRUxIFzHk%$@;y8WT4>~cU@enmK7AB~-`nr1Qe}d-n98o`DN=)GB6rCYVP_=L6t~{*Ttm^cj6C%b1HOPFKi*v$Kfh^;+UCBh~jS5ADlTi|^<Dide9^$zPeSrf1g0G~iwK%8oE^`~9tcY2t#x)PG;gb`h@B=okvEoW{6nx|`3&VA$kcUtZ;wpG7BE>|+o~?i4s!2$o7*Z>XXBJEt1UPFhJ@~Mp6NL$(JF&ncm4t>?7!EuM3}p^P*M*Pd5kDa;`!r~|*1!x9gvL+1?A>lx6bC`k@hc$k$OTioPY~eeg`AC-!gqcYX{hWM<!AzQH5sSe{7ZIye)4C%#|K~@BHZq^go4_fcU0;bxL-stGzu((sB^i}oFEk3Mso-#VY#nPFXpZXMO0jREUigG^Y8P047#UELmcD(@@KL!;Lvs(PoB07kF%{pb>-ubwGvgy7{Lr%srxb}8d}g>lpBi~)6&h*HF72R#Fb10npZg<#oVT9V)o`UIERXUv*N;q6%mb4W=9SOO-uWflCoy^^`e%0u^F(ccodh$WhW5@Onkjyw!L>~$X*mnK7EE6!;bt*L5r%II;Q<+3da?bW@>+UxUi(Lnaq!{t^SJ{tER(%3)d!Qagv3-9-wLDClfkuRdfE3l&f)Re<!kpf5G)Ir1w0l#<B^^#<K8<W<fCNe+-`ePRfAL9lw(#;pg;2*siJ3bWnGElDu`{*(lZ|97};h&ejn^f>3^z?__bW%EVMS9&laXUt_Aye%)?*I&nS1xHRC)^-Rn|jzObc16?}K5Io}cfKPycagRFanN3%`O|1ye&o=A#6e0NnJr@!!Z=b(I8KsA^(1%i?!}5deq*LL-L~AbEfbMX_+N>u{ae@^7*hxq-Lk|lrA-Rkno5{IpffzMGJ#wL)7biPF86M!@>>scu;gJTgE9M{{cl=m%ThB}E;LFRd$juaAf*SYc4u68mH3FSG#GjG=X_<$eEwSW#ySl!tk&>E8Rr?XkT{FzK8=6YJrjqbw<tw}}75c$69^_5eV;lQQ;9%JDb#h<}ZVG)^yf4ER5>WLxPOEZ)GZr0-`c6x>>EecrB!1Yzf0fHYC4h5${Lc_>K1Qz>;U}+sA$rEt)usWZGglL_0hl~`l0+OOHKJ@b_2F&Ujp+vc?OWAcyxZqjbolQEI~gA{b^5s}l{-U0TdpU9n?G15+yQ4#tS-mmfim~BsP{TaCK5z7YaJ}+%=uo<aAvQ!qY;AR89fYoxKuHT>;pG$c?k#HF-yKpnX@kOFfpwvZ&QQFZOCGU8NUl~AiS(?d}+1WBh?>E1W$1-3!g)l6bv~1#OBv3VG^5-n>*sjie(L+4xyIuaOVWBG0!Ky#L>l)fokh~uT$5o<L!i3GR;^cSphE7I3VDO6Jgc;aWO{#ZVF8g9aPJ>!E-`Vv<pTY?YuK%_5_i2PY#uOP&uqjfJDC#bAc*wA@yl52#d=bNLBY{BQoQMc99c1&n3%KIyFNX!J$PoPan%zxpjTEAvjd7V!hVUVRG!TwQ8dTi1Q-kRcj6_^iC&mx^_-hptt6^KCqJyXuv@pB_-Dtd~4YGEI1>*F$6I1si-L<!&dKPPB*^A^SARt7I*oQzyV@LXF3DxGt^+RAbR$cRHI4LF^YQOO@~M1pJ^Qo7=#3%9cwnWg89=DY|r-ii~Oxvkpz2B2!E6Re2>=FMeRWH1{H02toIY}iWj77WZ-Hm+7GB6%1OGXzsN;dG28AhQy~3Jx1^B>1bAN^crrjPfb2=;47xE9JO)70)$DkekOVy-k{I6t6h;A@jWE(y-DmdRj!-ql)N0Fo%>;Ps4`Hs~?%nxXK1+tk%#f0);~=rOiri!nu{-*%+`<XiSu8OUrlIj5;#ajLgLCdB;k}w}Yfb@zMZR8flk^5B|MmWm@U-l+E!RyMiSt)DnRQI;_LQ$73&%1rA&}5`I9>lHDb>AN2(g~w$HAw(hlg|qy1-5v;|~C`RzPg-I{z=$+YFntb&N!BM4-{(FRSsaR&_Lu_eN%V1G%V=!uK##U4EOnKECOxLW>EqX;5$&=*W3O<v?@d-6W}IP1UPv6BAMSxHtmB<QEijzXK3ax}-8=>tU$Alq|VC{);9ppsKH_=m+?E_NkRc=Py!1cGCuZ3ESK58kq6esR-u5@4eVa!WBNBes-4)FXG0)tq7?`j%xTKu)p$&t7z2Ltj9&X08N0^fJdAFTXW}TV1uWV6U522YlhJS)X4H@^v@opEZMY4fa_P*wmxR8C+x9{Gu$|a#IwoFUWSFs39pWCDW@+8CJ?{lp`~bp=RStU53|<-WBn&2ixzpt6|)w@h+&Hmm`jdG%(XfFn+uO8&EyN$ohHdN=2iSB9oRMhpWM*+ML`CfXqOXTlvx=|sthE(`0LOn(xD4ucOHLUmcW?(K!Tz`%{&(nENbdcKA=7Fkr_|5viz@K8qKPOg9-d^bcFt!^Q)A)R}Jo87<}bcp?PnLU4dHxYJP!rP<E@|$zYqiF>}*XPFwmcEOvI!c2GkwSM(W*w|5j#%}Drs9u`D)Ow|l|cEUnLnUixuvl_^_D>$ra;C&#UuB)QnXx}}erC$_N@IO<~)g=*UGJLqYEdtq(*<NyayqqLcX~t<7vXL+K(#dT^K0Kz6A`h|{H-*mc@_vg`Y1I&tk;bAzGhv0MlX;9g-a4x}H9cKiuLWYL^=2IFMO~0-8}enBL!MMow2D_nLnWm|p98u#_0|s1xbwPRFhdx4?|XT$`yAs=l3#Fmz^v22lTFUA57alTv^V=qygk2ABmNA+q*0S?!sAaGYk^M5$>lbefdLTgBPBEvRk4zHiIK?YyBoniDT(~h=kE&qN1RLo)5X<tOjK&FbH??MuxzN&qyuGWh|4S%^gi4tXt`|-Sp+!5mJL|gI`f15lGxbOngC?@mo``=e0VY&{SCZAIJ2VZ6kE(ei86s1%zfZdA-oW}!-ney1(#P)r(WI(I)9Sbb!0AV61&1`WAb8Ep_&#<@6#ph5!O;Vj1>H(f3h^nzAAg&Lo{f*b^|(L8J2j@tR6K5VL?z*eC=HhBC~zmOw@1;+mN)gDDNc_fkHCzykR-eBoa)eCo-9AJ*6BH+jww)Skhb$(E50me@$EVfYu#T>5}n8iSy$UTBqF7sv01vxigcQg4#!`nv>&caZ608cU6-v=jS=rFj3JH=jXIhfAzr@--h>%upnl$pP|pQS4c53ozIu;MT#4?OOWT%t5ki)bD^3uD|Q#J`+=q-;M|tSnsjkin5S4PyY!Tz=w)U6pj-`TVn9nFSjkft(@4X;mEtZ)nv3(lgu`cPjT={AJDCD1+_hh1QJNwe<jv~lwqB5IHE^>;G-ACuLqdMma!>p98cfyD1%+|-M2MW5dNf@y&uOwU7+0>L`>^FxJa&GWfDIix*MI4uSh^Tk4i%D5_*Mg=0BSy97}y87y{4dv!i{kOE>xQp_1aid%ZsRj4pKrcsJly#%Ixd!qe7^ISl#Q6^E1H!=Hu{?7Yd&*N+3a|7}h21`;w@u7-dM_gSxgj`#+?R?e41P>H?IQ)i22`r}FuB)s#%r4u0~(n<!^OayJPBnXYd6Ou4WX$kzhO|K&va>{PsmP}Gd#p@K;9N^2GZEwk;^<DG#%6euXmEpdsBIk>8JuL232kN4muB?<fOt$dJqJ~R7*zZ%8$saXX~kPd58WEa@lCiFNLtX0RGF%wTH^dh1#-&@B*n!L6~S`&+Q;{hm^jYiE=5C?=*s51WvnQ^xeRve7X5yHqOIvELwFc@X|CyJ`u=sFKUKYB<%O7##{i!nU#xo$CO!G^|Vh=4klk`f4Rm~JuVsIg$pWZO8xp9_13I|e{SK;fD7h>^t)E=#Z+O@SDJi|NX10tKNSHUvQlk6wS<Lb4_l$XlT0ei;4zsH%F%o*pREKS}GXF8|lW;(ZgvOqV``2mR@#X5}&=T}H}eX3K2gqEV#GEPvpl6Cg;j%VWEpM>z0D;Wr3pG{QQR9pwivsh-p@AW>(4hJ|&On8Bgv*u3)$^I=s>229Ord`CH1`!8#`fCq91N(EOEFF!Fpo@5r#j$^Hn2gAemwqL2oVy*`x2<gNPqV$HcI8d{bEeq(;ii4IJl^&}+&`YG{T;G#5Rc)r%(~^>5rAS;mT#vW{HCaR7nuj9wUvk)2#B@~c><qkW!t)?y#K1`Kj#a)TLO-z^m&juzSv9yTkA}S)=8)+!e!O?L71n`QfA%~p-ukpBpVK4{^GI;4Ho)$+N~F1_O#;lKZVA<s%sh+M`$ds3om>Znu~}#Ypu7+*uPk>1P+T96K+e$eUUU?`)SU`_<nT6C0Ahp!cniOqlMwGgQ7lqEwQEjLr}HnwaEC%JG)bmhem4(<`9%lDtcVtsy(VAb5x%`9=x(?%M$JM<*u05QHuN{G+R;NSxB$`-R#-PAHrPxwK{HCz-QrOE<X1%3+&~tUfDlrU@hKa&82i$e3#)OR>+l>3L&T;@NnR}%92@E^Sn=%GVvJ<lmKA%YN{k8a+Lw|^;8WZyN@v?6COHzs#n?<WO%*+&b`={!F0}ra<iIfjz)|;3P7%vbb!t*gEg70JftaegjcX*D3c11PAW!Gvp@eY=-!T(Ev`Bd&uEp=uO{;efIO333X!*(ml-PfPKgv_>EbieSHQh>bH0MkVeo$#q)j2c*l8PPp<s-3T-sA6AO$>2|M@{-{oj+Uv)yQRzajLZbnu<~!R^CMlIFka4XfH?6Ov;QKZ)A`J!zQL4-I^^RDJ54jJk4iL=@Z({*(KmTS7FepI}){^X_(Y%Sn7roVTm2zZ|0?erB4N&cwBzg7hOl(pMhK%Psfs6P!lLrpZJUhO;Kp4D?^#9k=m1x?wO3K^oDzt3TtY!mcA~mj|%6>d!VV`57k5if&ML3z)LaKxvfRSB#Ca#(>m!}9Sb<|XHgH!t{caPtd`E##23*W`p>8zLwLX8)83~ED$@u%<86M;wUSyxy+&6;J&Y3kQNRUIq^;EFt`B!J{p4GqmGQ3Q0n1aH20AMeG`B4Pa6J1;_{Rdhl-On_^&74R5CD^3RVf@1g^uJdoCbQhP;rdHmFmQSM#w<zi9tzo1>P1m@F^e0E~d_xT{UPG9}4Yf!udra&>DH$02w)2xFO<0WFBTK3Ej_M!`e(YMN`dg_c$0!#ZgyujcK;|wym1}f4sJ&i$&(6nWwsh9I{r83PaQ#2+JjhtzkdU?{+gxK7|yCS6)ZLf&^1kJXi<-qhf}SQO*!p(Bdg=_?gCCK1UeGrk2fMVPiF}IrDjs`mm=lkBS)7kyH;9HQA%f00oorkxWmscK{32Z0*n5I*LG{0xFThJ=5<)eNat0<(L<K()5p~N!6)G#T%QxvBM7v4Z_*O)%<SOiy^R}O8LD=kA8H;k@xaS0An6R$x4ZR&7F`Doc|p!H$GvGBVX`?6X>+mXXOjzdxnLy?nF()JK=?Q1IAr_ud!CR+e_CsH%dk@ecg@DUSih-nW~_upl5hHqL;{PCjT<iJAlaQtOaO1YkDR-{Nr_}Nq{m3D^~6X<-UN7`IMvzKW-uhT~N569y!i-9}aC(!FhRNsPH@y3lL&Y*EDP50!xGZsve4QJMR<u_fePmwTruj_pvYU^zR&+gxv8wGtJ|C78}50z42dhr(DsIU`~XGe}iz~1-zs~Y<56VNC_HqW5hudq%7Mori=SG#6%xA^v4``qBm(ml(IooVyuM^vLZJsiL-NfvV8K_L{prqTue-PX-*B3h@*n7CpF{pHv-Ao^Kv!B!Z~Fzz3#js&DRsI;fP?Wrn7@L+Z!-++BI;=Y=YI;04s&n{-O|CzF8@Zoxk<RM$3ATW0U~tz${qYW2aRTVuZ7vX=0nBMs%SW+IMZ9<1hv>GM!<aL)N%4LfJ!F@;1q(E9LSCBmgGCT`+Q@mj-j}@S-C&&nASS`K8n!#k8d^K_Po-t{@j?@hl^u&jzQuwuADoDi&qqXM+oe+~Ufp3HMZ32!KKg!>>>xg}|HUo4hVX_V}!JA|Zev3t;+K<ODtb>aHj89Dy#xyLxgOb5`f(oJ4UFrZ#?PRtYxN7LjAP_i!Rqac$zmhl(`i+fbo(E}8hnUU*|{gi^Sy*0r2AB-N}!j@Em!8d#7|fKBZe*Al5%9*N+AvfWX2hTlq?5f0AP5&BOpnQ)8z=f+oAp&WDiX!d95O1{ZrT@Z?Xwqxa4J`d1{c8Y(VLf{i4^vMKJjLvHMFAmqAdhiwtz?cXdKmSkPb}NLg(aT9E-A##v!$JC26a5#{T89eBjY4eyJw<IkwfqY1xO{YnIW~&<I*@ee<TO;Et<^KK9~#pT+2A3f%tv}duB8ywSY4VGOhf*ugYK9heYFGaPu7Wz>1&h&8&r*rYf_NKvI8L=>bLxt40Tx71_}F0YcGcR`)`9F(<!h@p66oU6=@N|T=^M3hzTJ0lAw~Rp9Xm_r6<3A6z|GCe;P%S4slX$5UA?^D6H39y+{GnQI$>x?liSZwUt9w8iVO*8cOhTrr|W<Hb?M7aU)jE-flf}{rff&+H(>xB$?BRN{$Il=5ff-7U{4+q418ku*N58={txq1cks{qx9Nj0B}0YZT#q&|IPvB*?B}Zy-GHqy!+FDZo|UGP}Ypu0&wH%-v8LieTJaL$qv}j`j7PKruf;P>>S%mKC2O^Y2nTG1n40=-eU)?3aA><2QU&%t;Kl*20MP1y&aUU{5OCY*7pke;DY1pu}CBGAh&V>%37w!2g16+Vs4JgU;d4R`XqJ;kj{+-`1@?M^Ijsb6BdGWS8J=hySqh0L*qmJm#stwBP<9j?$dC1saDMR>hW|9!Pc7cLPo|<#hsN1v*ETRo2kb183^F{cUDZPrcg@kuc60@`QT&~hY~QKBg0e<M(^5`5Ibr^o&ud4F`Li@KMQ#~H7G+x0SQ1*kE7HGi?`WaV5!#JKyIoD4rsCWEYN0~uPLch)-F}%u(Ms#9aYz`LRW6>5=Y|C=Iio{MCalGjcr>SIWFXn9d-xa=$pS9^)U{99i_*uW}r%v(%Kk^xPMn`hyhP;=Q|bx?b)7UdvwME!JC2ElTuk9JtntyJ<YoBcGAksvCWFS7f$9-I)ic?fa~-s(8$(eoXrx-LOCof!GkNn#@<c_5Lv<I&Y;`!7*l9|24nYt@U<au+2qqE)S657HP>b=m)6;{ax;wb3&eFW9yo16{0`7lR_0M;0w;Rz@0t{GLe*<VweNYqAf5sJXf~DFJRTlz9N>D&{33Hb2KfD<$^uvo#UDy#(@Q2n^0W`Uzp*={^woG3H=x#J>ekP(ENH&}hVIz;sQ9mUiTBLJm8Gx8UW&L?dVD*jPLVSMz~!{p8g}h1Oh;kEqNgGccl!l^F<*H~m6;s0{<m8tFJP*j%NHjvBqFMQfUN>4cb@rgG^mwMf&a%C)}J|l|A5+I#Vivd>6atK<-PeYIDZ$P0s86D{AzOqCtQ1n7j3wBDIWK<rBkWCifuYd2_<jKxY?t@cSF93?*-pK^!UsG{^p4N>k$1i#Hi|T32<B`DG^bToCQTaOB_>~^_tpNSIRLe{qJW4J(;WDEVOUr?`O_I;7g>uim#Gn(1SKXx=nVlx!c@F=BWR#2lxHyBm9yH6i4;!u3*|JXu#i}^6$u8+`MsrYDbL}V?+%zP&Sz_2?#%t-z|^v>@Y;#9c`v#`Gx+wlOEZf%CixY0rvm?$9Tl{*7<Kr3>%vx;R5=t47<L=uPy@!U(NqPzn;M>y%s~qPn?H$UuQ6uTNvTzgSqR!c<4UCD1(?8{o4H;-AflDuTDpxhY@$!gAv|518oeV-RqYK*VCgYC}A2Ye6&OmKt?~&#LXJB2^FacXYXx6H~3z`)Pr5e2N6?Yc%Gll-5EoSv!@kdn`tjQ21IZPR2pa|{L82c-vWg+u!2GPWf-y=ya*s8<Wd>AkR-m$7l?P<x}Df<!byUT(E7LKY=g*axO%p#yvKFNhztX*c<F-bUI`{vhCO`X7`Rg)FW*sdQ+G^|?+fV_osLnd%B|Yd5tA=NOJg%lBnZGwOvob<-g=H>`tsbwk(?pL+2oS=)y&K@d>6m#&PIn;X@yQv+`AjLWO~iTT;8QT$oN&yZs%a&u?4?3?mbO4R(N+?7?eccgC?M%29${nK)^g^XKH@)&qe{sS(J1>$mS)La2AXw`*QreOYBY=P;wkxpmy&VG&eP3G9OIR4kVenF$RfF)!-8wGeJHp4$2o5-?ETe-f%lrc}ziwTy^cO6EwBF=WuJCqdg&5>-7qt$WiPje{W&>)ZYvSdk!IcW(_B69)sr1Fna8QS|&SMIx$=AF$Ep2ZxSC#SA&rWH|R(?i)JXQ_WUd*(lZx~iayI|hjtpo5yqNl``>nmw_U~n^sBcWddFO}5H-o=Fa)@Yfr(ODPv^Qx;4@FklNeMqj)TMq&}bc+8hr#X&*3ZXUsj&U2qfW_hziJ`YtM)DvVuuj_YnNTV1wLaE@sI-<!6G(@P4nBAXf%>TX(FiS=zAH7mkE}<RA!I_7F+&k`@pP=je;~lJD7tvoNUS6gt-l1Y~8xK<=<wY)!1zbJuLfx&j>lW7l;jEGpAOr}!ohRcmWO!dyTw(CJQq$KC7hAaL^ZNcgL7ARq5Dq@)S`!tYm{#^TJSX@e}WRvA48kw@fc)Ky2<X=&nCS8cE(y|S<5)ty9wA<FP-2mu^n;ZLz_*WZ5SQ6zekPiNXrAMx~s2ihv=z4X9luXAl(<wE6Cce?#`E~Le4bb*ufDBoLJJ@Ms%L){Mp(S^ZZzwgl@M3CM*+Y#AbBgGDlgy;qHsv{$g^8S;(A?>j2=dMcPTO0nyEKk~b6WxlZZ@ZU(h24GTGd|kj5h|TSV^G*^_J%FLEmtD^Li6lctFu8jSaZU{*c(<-tp6+=KP@oiH2n@lb?Ii_C+Y)!b{OxRO<ro~iK4E`F_8k|v0&<jQ06lDApFX3N<I&S)Cof_5^lzi<?y~F|C*05BK}62YuOai3Ajr(!B)DmPXguIl3?W3kGLM<>$8*1`}mxfPDHjy!N*~-TpO<>!!a;Z@dfc-9eaSs{;`m^+0s{n{5h_amDHHr5vf5V!&G@;0ZK_*Q*R}+M`*AUh<vG`I<}84L(wV@!zuRid|qDP=@+tuT}(6|5T+4`li7BPl^iu_27d!yVYdJpks(l4q(mhx|3$E=2j)iJo2M-v3QW9&%vuyU_ltRCHQA9xHU5b0qJ4JTp{btu=pSeX0g|K}5LAz(-CxtqUXI%mr)Vl7G$k&lv`h<_fW!HBsUr_aM}P!r&Q^)%mGTh_-a<w~o~Me-P#`1Luoqv5DDXbf6L|J<sLxA3AnSaDud(uT>?nUg@$SLXJhf$(8QU(G_SY7}ResG)_6YIT{gGJ7RBI8B1`IVKxsUoE#S4Y+at$tvpb+@$AxtVHor!xoqJX9J3<<cx5k}#+vi+y#%6}OKQY|G!(KN$YFo<Fw<AJA`Xk~mr;ex${mr1->_8at^)gT2G-~q*kKGnx}whm5Zv7%60TwM_fhJ(j8Iy2TZN9%g~)0eqx@JpG%|ByvfwRj0SVA{J2)SpnhAU{axsC=|SRhc&`sw^}dTZ1<F%3;npzftFmtHmx@Dl%Ky{?@b}1Oy_Mt+nlk(%?&O)=e&qv3YsLq~!1mp(SnaqOtniE5Z-F0~CY;woVwbfPD3b7x)e}?LfpQ5|{DMV2*+Cke*8yVWBQXS4(H%&W#mAMhm1aU-#D5bs2vJl<L6W<N-nCg=2KRSclJ<%G+bYi?~MUi)+8A!Ak-C;!9R>-NKr}0$HR~NX)mO3VJ2T9+h3!GN5Qkr>iRl4NaQ`hQPAS!>7P!mA12i<iM^lIAq$0=a+*6q5qRJb&CP-VTua%1giBK=o6e9?bp9u`PP-4(L=ev+Pd{S2>;`N7H(jGKN-!1h6JmSNJ<+*o{u3vmEz%We5G2(rM8&()yEt7fA|bvv!xS}j<3VhER)Pt^WXSbNuOldJclHXk6keX&~lYmpVul;U+onQU2#F%p|niAM^9>{qqAlL^YLm)XT7D;C%1P&_hceVOZyMBUC!zX0A*5D>K~t-A^5;00Aiqp+j~kvE-<Jc2Jd)E!qLVn7BQ;YKcZ~1D=JuX2UY|q%s)jvG}ixWT}I6BY*O?NQ}6WE6Y-1_P-)Slu>rIC{`Pe}er*ZGZ%4RSG<<-%0`;G|Einc$8+zIx)e|%7goIKG8U+Eg3@_QGL|3RYA!nadn@z2su9w?m_65m1Lh+g5`*FB`sTIcnCnT9w-5086o;n4u@m4u72L+;Di9C27PqWVBST_v&0jNMsS3bY$+zg@$)DB6m%hXUp;d9;zf^eDgW4s(q-rTcR6+MSrPf;c8BaS0f*K$-G$e*|o_4DqERl#Nb0$zerrR8*ryW)xHi}gkH=kkMvC<^=s^-4Opd4&eB2%V4b17ah$-OcFrU>#mTm&6h1uE`1XuEi@q-|)+ni0c?%M###u;t^)>7H#N&%V2)_!MB$Py6<})*ghFj#2?|#MY#Qv_<{mR!qz4@>f=BrttlzY8m$OnWEw?n+aj%v$HUM&7h0CalQ%bH!>$+~EI-!ev)`wgSwQ<G9Tb>4<)EUkXT-JGLb~D-)xs`Otv_@thP?IeC9*}#Rm$dSYVppQmA_p`VG0{X9u_dwKtMm8Us(qeVSPf3M!i|EH*WG%@uI&VT)4b;9c`>X<+-GtT-VL58kuy~?TOtWXVRyDYi(8V31=1edkDw@3;8szZ6J87OHwf60;Gy+<u2jm)Ge76?y$it)auhM(f&i~89(7#s3>;n0$Cl5%akMclM6~>w(dxuhUaNrLYH`4mPD`WA9}kGqz}eM8LjO#a%Ol?@0QO2B_}V7HdGTqqjg0RE>UV$(X2Sz6Y*W}{V%I904PU(s7BbdKC#&m)lsH%hh|`eG_!s|czvMhQZ&Vyvm~``-Zgd6Ie>cSfFGNPzd5iZdc0`VQmTfS0oU}F=KMW0M9F}jiM>h<DfN2ELNIS_^egRUwR2Wk0GF&Np|5SZ4`eH_3$HDFg40_9Li*0!$bhcVizoUaKlHLGpzg&BZ}-#*hG@dF(Q38ik%1c0YMm-f9(vQ-9F7V8&+05N*X!<`S`SKe*-p1Vi~P*cI&`wbj}`R+i?t?TN-#PTB=c}b`$;uPZ6+!afWv;J0?(5qhmW$HmeawRNaC_>E*b`shO4mdsUkh#EzU(>4k9QqscEVQZi1^S2SVSZg<-y&<4JbpjZ12FR-L0y1zRt>g4K=Zt^mi{RFI|}OBt6u`Sj9XSvGS*N((blm;jr~R8OAnp=MsQ5~&YxuY?6Ho%U&#SwQ@`43K2$n1l)Jeg#0;n>D$X1Qe}As-Ec2zFUIYUN~+peKP>YyV%Eg-qbhCTVd$T-#$(|S%qK2#!@j@GM3Fov;Ld00LV+sv|`XY=Q1Wz{31`bmaqa)+L1Ik+JNBsQbwxvYua2`Gb()GW*H&lAQ(T35Px8i$S<&h^!8a;wNYDOGtG9!amy$Ymd@f2sg6`_dA*Z8J51VU(_D$$(Z?P$41HuJ%XL($-kJS<ee{AP>b+caL?-9P)f)oF>VTGd^hZ-m<Co{dHpgYd$l5>sUIV(P%P&};-Qc(DI~@Ab5ddmYSditu78){ebU<NCpt{wt1fe^vO&CcT7QtBJjsGP|#QKfzGI>Af1zDNd;4oB+6nE-$qQOV%Qq1f>^YL?4BEe$vb7SoU#%BDs=6use!MC+Dhqf9ZvuO13aJ{vL8+M~Fb{cC64Xve+eXuBwrU~RO5dA&FMEmHY<W3B0rWd<~LIepZWt|9p4&so8PLd*n?>7IlcJhYNYtOh0Zm_1$=nld_Xc{%zbSLpIM9Uy2Si>KM!iVq}n?_b|C#cq0R^D7u!Xb1qI7Le#D&W#|;y6%M%-x9!+A<k_!Z#-a6u4Q+1l8-MJj|BJ4*g<?@L^d?j(ik-SM8sTz8@s#MI{poeWfF-26^hYz7(i&E*ym3yOm2Zr1iqWgdCT-)^p?*+A)LS9$<sDA`eM;i_C`R3v&|92hUKUO#xo&t8N<rMMO3Fbf7~Ws&lQbS5$Fs^P<S%I-%Mr%eG|VK%&oDT#`JU$s(~i5q@&DbQ8^(a^vAGJ2x=S&wTl>qwxF&(rR5}BVK^tK6ibOtd>%6xU5@pDS=}!OK2OEV{I@W?y<PiizBA_4<@ppVBQTt?iEYHy^gw6&V4j>M`+a96IQKR3;K<>{VW36n%w8rK)<P)vZp_{!1Ix#(Vz5zL%2b}=g+?Vc%eB_G9OgdTP9e{Kah8ZUT_=28T(_Xx_&?ad}A+v1GA;Tyj5V&FTvV3o7${(Q(1>)vmjsEdV!gAK}QndZ6Tl9a*mX`)&_Q<CP7ED3%1He0rkc)aCIxhXGz>(2un=2DMuwRIcI(gXz=QWu(JU8u*{(vcbRVQ!6lxRg%R6Nk3V(KBGBvaT<w%|FQ0+Fd2yC(#E|DD`nxQ?nj~(INgF^7Fr8*%&~UF?;79bu2KsR<=1&hnnp`e-NSIqohwqL_NhU+C1(#8?#W+9D6M^Z=(v7FQO%X=+P;!z=2l4>kDT%T?WZ}-RV?X7KbInNV_XXUff^Ip$yJv0fv~LyupU>@A3N&Qrxx>MH?j)>qOlAgVFRa%RnJi;=0nTIb$^$(0LR?Jw`s4lX``Q#xvRyb{Ql{~hgY%R_CNO&6Qp<Y~(noK{tQgU}IOXu-7I0RCyQ}Tc4p;&dNd39xabiL+Ny2iCHd;{%>Jzr;hd~=Kv52!a1&2~tfZ7yuXlU6@Nu2qZD_-t$)zvKImxK&~8Qt|?Nxq8T;{qmK#EZ(6aW_2&#wvL&@-|NeU@`za=wNUUH65~cw^faM2iFY5YXk?pE3mbN#ZgGLCa)OyaZejeND7VEWSq*#B|n%7<<ObfE?DW^2oW0$lKCet8L61y$ylDA;P@F5s%SB9$rX~YpVtWahg${;@VwHjY?}B11$B@91fdAv((PJW`dRf33xxRD^Y~bAR>~Xtqcb0m!J;D!*a(s;WeQ;WO(61ICK$jyVS=Z){$S#Hp1;cYS5h%b%()>P&y5r;^0+4UqMj@7sBpr!Dy^ZI?wvI1Ah=%=o#HULuVcJOGHcCh^cs6kdTqu}uZa9O@aWA8NFXXw!+n`R6i>N7HO9(20*tb`4UmDDu`WQGL^0MeC6goIU*emQFS5_B=@cgHvIi8GQ?*XCNsK;p=SW*UJZioyE|Zo{+)w8Up5E<2#G$+Xi9C5ti>%vh4ibz;E)N5FCm2Y!WpdBP$j>9(94!#my5hNh)L#CPl^$y6-3$7z;DZ%<x_Cwb?2{`@A;`q;l0DT4W(!yh_m*{7I2PWAOO0DHQcU`mfFxEp$*CiJqM|ALFzHT?&|dwTOHto)VqfZBaME|Z5I*V?+o>4J|KhE^Dlb@mVK!qspVjcpPy+nmZ$~k&--tN^i-3L=V1y*J6{?ybDdPG`fjL(+4R!vdFF#WaZv3f3+=yXkb=>Z5A+H6DNZaPOd%bevQ{^Xp7a<MN*1ks7&C{t?Df$Ju4f5OH0qeWbHplQ-)cD>RAsgFV(^Ry@=_|SRC)Si<XHC|mne2z1$?d`(GsU_(>9*CGn`rf1Xzmd8=(@T1-Ae{9S`K1$c^?hc6XR|(LlRVMCuax6M=flEsbJsPq%3jSIR0|Z(x0q(xEMXr7-RV<h!eEN>=nsOx$^)p+m}4=<#;B(qh6DKy(I@DmdK(Li%8?t(upnNh6+;F7ALK~dI%w%iyu{{V8%%W>VU^L-wv@Zs>`&y#8t$=pm*IGyi?&CJ^@d%`NqGAT-KT3d<IBBOFjRDg6TfmQHkX--#k5cd$M*Cktmo|N`Q!xze1MxP78%(Qd<AjL!k44yOl2xmhgHCMGr03K3uP%Qz*S)_p;yWh_|DO=BlM~kk1*N@ZjZG6nx|iNJ5{Z`pF!(Q!l}Za_3}45!cv7%g|O`QkPS9@jf!<Nc4)9R3FFE%Tq<VAVfbox=C!K49S7CLi4XRub0$o7~bHsB8sl~af%A@0UpJ*(vISxk50tc<0YXUc}e>Kp+A`jtpJP>OCqpj<zV0To_Nb+fN?)o;27Wvg}QwFHWBDDHGk+w`ZLB~YRXzpGdDpIGVUBHUKljmtKYk-Z|vCn0!*hxY~80=ab=6{{TN<P2X`$o+7EYulYfrx+VExsMO_d~VN^O_)4MORW!H5hr#VE0F?FTJ%QVg~rMa1tmm$?6vAWNIhr`7Gb1xVV0HUo@GOPoDriqk=sO1<olCiP8`W2w#DN9zXFhl%|320XN+u!sA4-L|8Y@ncxIN*Cgfq(9KmU^9$eXre2WbM@cAGtSe6llgywLhes=SbF@Hb!eUdP0{3hSMp7r-aUD)&RMTYm6KUk*9^9(38QV9!3g4j`Kzg7Snw$+lB>Y)YTSDl=9(P2`PK&gk6YMk}=kNp+Z9Cza?eq`XSu9CKM<7|B@vi=Ap4B#dz{{F{5BIqf1xL<l)K*h5G>UBGSy__3qO*TmQTXqEmpA1a>DSV2Kz6uiFf?rryTi)X@m{RBjFoH+9I?(I&mUfh6KfSn<U8ii<<FXdp`8Pfo`QRYsE`BA7uY29Oxxr{R&q5MlDkAuH<(35oLw6vRvSs`-&(F9>G$WB-G8d>5a@Ki%^cfH)&N@F+q{(240<U55J(!XMbF5VSEue{j8faz8Xcz{3Y=Yay}bfmcebVAVOpk&O>}G#vi8V9EnCpK~J?S<96#C74_dcU2}N$V)|aTSWe_MG<j;x4*2I9Uj7hP&}7XPC{kX!@8+4W$(dV!4ql+*=ourQqOkEy!v9Mifq&+%7CorG?I;^0-qOe9ib+kU;cF+@w~>eo-DnuRH@U}Rjucup9Jwqzx891K0_jfgUqQuKiNO{B+OiY*v!hqfK)$b2b(I=IhMrN3X^$`SVO^FyyJPYQ5?v*#V~uKQ@r$iOrys+IFG<YDryyz_AkGI2|bJ+-$&`t&-Y$8`ncWpR~FPM^ihaHnrqR;sFuZK+<sY5wE<(%cwtu?S!5byjV4PyUMlvENeE&M`d8@x)*y+PIra$?X>Qiv8sb^hBwW+_z5l76hL#VG3t8%rREtKsD&JLMuE?Y$)SPxgCfy3x3W{ON9UUrPpms{*yrpp(zX)+y9#S*8j>_ANGinJpug#vqN@*c`#&iOP63V_yfWJso>hkrJG9tOe6FX#W-QcMmTyU`8!~Kd!|6094RDw&IhZ9}w#YKsunev!E@WQ@Zvfz<cxCAZ0_X`+1#8mLUof-pJ?z_k22k2A7ZnjKSivZ$S?nQh@ArDw)2!qBiv~w#)MJ*4Pr<i7*5+B!gt3qp0#%QUpcVB?ObSCAQ@+vtmQz{!3f`Fx?<{E8xKHyaiBs;<kAYrU8mLz6;S~s4sLPoH?(<a2R;-_BRW7IGsy11{9WXNM~E>FMVC~dt=Z^_ed<FY$$^hy5k<A&pqo&C}<oL6Pe>bOWFOW^DB|FQr0tJfJI$+^U#L`B;^|FBhTHEE{-h&}6}`)Jj?lNuh`vYrS?yPFR9C3x-^lLKW6kL!!(zpBX&(9^0DmslogB6^R!1<oe{mLL?Fkm}5$9)m|<-=q$a72!i6NW~sW&);P;L9%OEmt!MG^hafH&?-T0wc=2K-;4BXw=MTL8Sa>Vi~C8F{vJ1o#h0r8hlc|JtRnY<l3HAbYGkS}J+jtvEVI1j?99ou==NC|1IWK2^}k3pg(%Ln?bzX7UrUNcSzyD~2`dAnAx}@Osio2Xw>-r=p&Uq7lup7I*Uzf+mBq5vgor_1;d#p)Am?&!r+<{m%wO}CKWRyZ30LbT*gTvku2Jg<9sCA0S#xFTUvNcIT_Hh#GGNDuT*~^xzJ-T%jblFO%k^%tjh4x-B20?{vbKS0t%7daRJ+!O>YOg#tyT3*@(~UF)^6VdQH&axE=G&DHf-4k1q<LZBMap*xUCr##+1Q?+_qgo#xyRQ&OP^)h8iSxkKFp}C#p9aYrR38SyUU$WiZ|+EOg*{#pxDa2!*8Q02@h8yJ;GgF-J&bL_!15OGBfQwKnvhq^{`?=^Rq}nHVDn=qTuPZ~X=n$H1Sp6u(h40SpLl|7qO+VZRuNB@PzWCKJb<)ux7CRPQ5y_web%{1X7WfH{vNna=`+n0;_bUH}peX<U2jhV!#)$FXn-!-C`z+RTrysumwVU2EfXxuy)Sj*!Er-l0%wLM@|(aDK0E2Mi${TuCgZ3%^2I&OUK)Ztj|THZVG<yT|a{d_z7hkJnaQLyt(`Li3f?YGyUrZ(cMdt-|>fgJ@S8y^h)Jf|l){y;eX$=?r2F-$0g>nvMG}zyRU$Wy0olX@b#N1rscB<e4H%=6g6iRt&(?>5f_5qu3fUKILy@CdmB!tT^O;$tRQYR=MKKRVO|O8Q=)f^0MeAGf1$pN9{zI4;K1ifA}TjE@E0mT?2sK3d$sKQbv5TVHDc)RM(KBr!f?uVb|N7)55`uc8xledGx(Ua9~IioT^z=xR^%yJ|Ya)?!`849kU3Dde1PLt_fT~wP*!<mMDv)TJO;jHmeAL`DjzHCV5r}N|T*2RO{MuO(nIu)unI0S38MrZv>~?czjU`^!>ITWRPm*g=u0gLd-%LCr2^+7_8;?oeG73L4htU2fyJ76#uE4^&s=7{x{67O!2*<=C)qxhVu0x(dBAy@}M`7)^|Y0)^6RVJa7*vTt*~MgE@^$$-+Qf)6FoUuXXG6VZzUG>vndUyhj=H8k&A2{5T^i<8p_p^-(^8Wxx+4<x9ETsd3V>B_Cf6j55*|BS?Y08DVDB@wnt3m;BYu>m35{Gaxq&!|Spm$a5Tskb_@f>e2H7B`%PlsbKuS><!?jlDX8q2m-?iiT!dr1D}5fvTlVGfGYD6u7qTt_Vm-Jq6&~kl=6LZxE4^B7<&?zu8d+=a#ChGlyl_<Jv$H_#XFx(Vok7^1J9-qwWhwuPW!~U_IZwQM-3l&6C&?YQKesjUxS5Nu$lYH_M`d!DMkv}EF5=by2XpbvFG7MVTDYAT_9x)JDQBiU&u^eLRH*L63a$`yL(&U-d!eesAJEioeYJMO(JjXh<(2qeJV~p98J$=0&OP<wc3QhpWp}-9HDKdiPnc}b6IRv|B7-CqYkk+n8j0qj{`*HgA%IJU}HB!u*fcp01@l#C721RqpHC?`0!PrY~P&Z7&$h1JRvw<Od<ZpfDxO&qKvwT>99N9jJ3!rIIRYJNfV6s#7YUfJZ{@*g=l(b$P~wlQF_xMt<O`35<g~6J9dmN;Mug-*E~Z@jSUZw;ZBB$f=G>k3O`Sp;2m!heALo;P*p*txBTO!A!4SLZ6F0A%RqjC?yYI#!^;`5((zt4-3JyPc;qrI@nYgLhhv38BE`fwi3ohx6qss2%c-ZEunsr5tt=a@q40@py3*Qe7O*H5tN5b?+_*uc2IO5Am>CED#jdzthrw1d;TEt4dTPE4L5A`U0W}Ec`U7uRQV?VC^WmRUUp$4=eK`tQ5yOz3Q+7~Q4O+9mf|7rJ%y}mtZ%~sBlAjoL&FY*id<YCqh6(JQ*^q}_j`Pr@ZQ!+A*9KrsGhhqzq7<;)tLq=;AxRRe%W!^NZGtlAxiaR1&fN;}Yel_nNFk`A{r)<X27ExFVPXW5k@4B9<5$PSIXVJ2@D<|%B$rgh#a;@mMWuJAY{nmO_-MLpbUjxbYR*o@n#c831OV8w!UOP?y}f}5jBcG=!F=gk5_94!mgxZZ*jEz)(LY6QyZ9FUhM)yDIxVwTfj(&rDP-=*=@*y)pvLEDKlM2Wspo>a5luKbCM&2^!GEld`LBpLskyo~@M^QTE=7(zASoP#SBm^?&@(IFW^o2<_gNGto*V+07Y1$`fsvy_2)!i(i}9PG$v++nojbZSce9^z2oD0p8gRM)?teQ{L`R-REoWE9uI-54gIVgn5G{?xyBG}NBg)V(xxc>S-89HDN8pTUg#5lNxMac^pjW7G?XJxe(2jOqy7v6dQln9q)yQDzVe?fj>y-+tRZ8y^E5PfM5@pF>0%uA@u<8@`aoPj;1-TYXVJ#GCl6+|}P*QYrCg7Q4jf5AuVhib0<pw`s<-{=0MN5v#r{ZC`r`)`)A;IY5S>lI@orgndqZ?6<$q3#w*31p8R57BePcyb@A3ImBcX)I0r)3yFTPnRJBEu&*xt_<!#7PkE4@q)Mz%trT371o?n59NW@I_BIhER9xwXb5n*lcz_U^1@AE&T}{fF3AQJP_q$fUBl8>-2t0^XvGUrk%Gkpd`(ub&+e-o%nE89;lpPZBa;#gqgmTDA1Vmy?AX?GyLV>wwEV$V~JEGZ67YB3?YSWk*GZ5(N61j`?Qzd2+5-A!+duEmSJ<O-vQ=CpB6KfBH4=FLus2{;9<o$AEnT|)652afl7RD89`*Q;!8Gkn2S-G|3-%X=f?8ngof@qc50L7D6Z7?fr#N`sm7*p4lQ{c<p#VvTzd`1(yIy1h&tGnN`qM17Ydb^-;q-hy9d5$P=>cHyes-wkw!-T)hdXG91Vtjfk>7mr!MZtiQ9-rHlqyFF}^&mS2jE%D=vAWhT8b)=@A|o1cETN*dXi}?S!P(>#sTpXLCAq-W3MDi_pNNDeC;mAi2FLCyGXT2{4Vck+3qQ4lQptrw1~W$6w82QO`7=orK4K!FIv^`yEq~&|wfh<9OCzz%XWrVE!<ohf{wk?li?<GkN}=S*gEhk(rMQF6sZiGQfy&A>=X91Btq<RxtMX-|QEOkUuIh;9_oQD)ce&%(nlK86C=Cv)oI6(x@xK%M-c40A?A0;20eRxv#Uo>6>wUs)hBeGwHm!I>AmMnOP0MC;?>}XY7QMJ9cC&DFK{j3hJ&jU(QO6dRv+H8fQw@;pdYNA#N6UY0nvsaqNT6K9aGRcSdn{;rh83U{uqVho*mRuM0$fl2cf78$=~+Bn=U%wAvsb7#(%KiOT-8$VMfdPg>;iZ`9L*FZDeHOQm$WWe&qJ%m7Jsv8jNkHY4|6$+1xcE^SprGEg41Q>C=447(y5U0-dDn+yLPD!SIqIT>Xx7l+cx$WSnHYP>*2o2GX5Qlao8s{WXSFJrs7(-kChQehLE_5tm6{T_5tf_f;^@IDcu8TpA>dR!xdePN~}Qhg9{a!HimK0H2_{Cx;E=@8O9^kkjnW|$suiS!yjJO;RDIqh81nRjJ@Tfm=y?&DDh_69}N-rfEkMB1DBpLR1yHOlem)j{eZ3=+9gqM*4s>+oOX!{sHxHsx;y$;%;>kGd#2I<zO30=~J=f>zhTBqt4Di3Bli4Pjm6)}rEAAU{FtmCJ+t%mf`U*stIeKJW?JT|?i{qK6y5HLDe;>YbOY-DMHRc%Ufnj6d4ieE0DYM2=$LqOk@3Er$}(Mi<bfiXvIH>3(heJLt?Nk0Fz{b?TY#>M_*J%_@5AuU~&hgLfz5V*Tif9^+9^Zzce@1Ymngm03hHyYIt==w|LpV{d6~*ls{J?M8RmIq*89C%Zl*5L=_%0F60Q*L#Uy3b21(Z|mf6dCmZ`PSBh(G3g~ZP&+?Zh#0iw{`+me*O7$V5ZE_zVRvkzv#}Iv9YA?)cgp_~?u^#fp_MTTuqIAw&V?p1_<l(Mo14w4QSrNb2A2Y|3^!Q1DLgntp}x+kIe}Y%n~E7e$%6*FvWTrrG}bR-K5i~6AM+$0GPvR4Yhl0K^3Hb|>rsF!0oVydokzA2_`nqUp;RTBWSTqiPlIJsP?mQW3HvU(z10s$jsRo=X1$R!hvhqmmsY3Qn(^Wx;v;W^6tez0fxzcWd-KN%DOg|hA3^CSe@>uN4))!|(zcw;@$%c<vxE}WWhy;gdBUsHI1J#Uv#&&LaroaS#tcKXS&{EI;Y$ERE0xlECV`86{a8gPBT&gf5|BaqA%uwU_u?aO<HIu&A%kX;exC)X0Mwc>GdSbP4?QHAXQ8ac#TnkhcPsdK`hT|JP1uE#>pFH?kv>Ci0kwaL8C0}*k%>xZzCes%2iT=D!sPWs!c>FZ%xx~g$USk`5Gmc>HA@cOv9hsd={SWGQVn-!U{cp&H>HPHDxoz7IJz0pOcSF@l*(<P`q1T@O>2<B?<N)cpMYLuMB4O&gZ{f4TJj!!cZi8Q<hL6x-(Zx5$}YJ-+pJH+aaL)|V^%Ro&qz7Amm`QWI1`)%k_Cj%l<CEu-JTA?c~wA&{=E%z1XyAj;(0n|6}ek?)uY1TjUYKTpA3MAzLylCkpfym-Q$~DA#cu;4$m!(9OhBHE$He_fVlNat1Ql6@Qga%O))K;f*T!~IRcKVsEy8X7zIU9$?m9<{Gc`h?okBXrh2qTH|}O(FUk8)*z8rGlEze}LYDTO(dpZRp^Bf-!`{7ZoC|`^9)!g~x;3PtuTy)Kz7!lT0M!M4E5vD4dCd&c;mlUFpC~wAJ%?7w__C_(fO$y?V(>m1*9>lA;KUj+ITXTEULx<7b4pWzX>bvhTKh9Hla`^xoz&V1lR$F~4{(+@sg~_3Gje|)QDl2Uc>-*+s{gpJP4!^)qJPCvbl{p$Kr8xXG%OZ{{bwN*fQk~~$i%?aT=mJ85}R|TVdvpb?o7MkZ)2E4cbK?Ez~ZJ{^}jHg1?tl@P_y>}Y@<{+IMn(0B|!hkF!gQ$2OirZz|=8YxrX#ZR45dQa2;}`p7hK-09WRn{RSq;t9r$C56DUiC--ZmBGPBdT(SHVCkw|M53_31EQJcv-6y}vzHIc;?5xSN5F32fM3xhcfR&#OtV7Z|%J(ps$g}}?$PR(Y7y$M&P%|SV&^HWZf!6B5pelnT9|GpIPTdS=zOay$Vc~75NFSSe`+zu#df+6C8uDa(z@zqU8>(}|Ir{3U@MCj`1~A^EtU|4%E};zL8$k+Zzg&V$bk7?a(oa846Z$&f*8**Xuzxf*;vJ_}LBENK3upmny>?nI?qN3=d1%Lzfa&qhj0N-@y?yYR*$S?Pym>@_IFRILc=!^c1SSfll$*DV7*KWAQPe4`O0xzurYL#Kdufl0yDK(M{fuCZs6B!b4)O-I*bl`K)Z=kB>~A*gi8~jaVHz6lm;ln6Y?z5kn|_$Qcd}PYr*qXE@@q2W_RFdLF&KL{2GTHhg&-%bI~Nk0oQ?#{u1{}G$O@QL=gx((jc}f4=dFBQZqrjtRT){#Znwkw1mvSir7jKrd}ecF%}CuAicbl<q}Hve$CJc+T2mSLEp6e+1iR+weHs{WRfBd$qSeJ3Nj=tfHa!tSlP?V7-+_&L@#3oy`$9sbJ_^Eu?fM>x4G+qTLP>Adbc184H@i9@^{xS93NiF-4w$6obd-`sN>nJCk{6+!bXx)1C@mu<Ag?6L0VDE(mgQ&Hw#{E}*{qG&NO37;N=c@&>@I#a*Z?pDa6B0T4gv}S^pLxr=%r%0l&d+TdWKRaA}JC#NF<MeWYJgDO$XsZs^*_e3R?C1P5!7-4=UY}W<GSGj4h{FuEz;U#MPcAd#37^NTV~QmkkeAAu0LOKJ)TxWh#X_D~GNC1mrc7_^!n1WN6r)=0*sS#l>+svxya=bgj*|pNzq=p{Wf?o`4iIk4Z+3(w}`IvcA&FrlvmhjXhhABUM~8^|F$Sfkwz!gJ(z$g^xGlnPFESsTzt;a-`*5x8}e1s*!^`$rU3p36H$Mzm$h(Y!W-usi!EJmdp~K@n|}$MIqEMYf6<>`$m!(&GF<bm!S`+rbMtFZN^2r>p;Uu(x{bJRffpa#ba3=6TZpiL}0;aKgy-kKFhm9DmvxWuA)u*VAN<-qt19fkP<mwMXkDwq`{M5RXi+$K?Jjz8EF?b%<w@}E}!O2w=t}H$i(%Es_@4yN$n7)4XPobDa%2LS<E0E>y__4>sPyps(W!WDdXj>#!{<MCl4|d6u^M8oF_U+F<esBGV-0%zl2CN(N-2I;<cI$Z!*)3E+wbE@|xfjkbuJGRJg!L%A&v`EmO#MjM-6%-e{Sf@d+h9ws)F~N}|O)qzWC`$LL7!7YWsPqU67~BJs(rij$=;Zel7@w#e8LT~S0bq#BdZEOoAFPh`k0T#<=k;ab~6q%)~J=E>$0n_?&^Fo6iGYueF=eCF}nE3-K5uZ(waC2p__^L|q$)FEl6Hqmt|mWk$}oif!SseMx{b!7G+!?@l#v`Exwxg<+TcfS2SJcoun-7+Ei=PgA&Ef?P>JHi;5NWrztjHBp{zs31Bid*)KBW;LJB*{|dt9;X!61fbC=-}=}!_(n4CXqHKaz{4i+pV$omN|(n@d|P|bEmEg-5^vcnaPO6t;wXe#r-8+YbIHUzD!O;mZp;`7KKaM3L<pcEv14T_it4cZf5wF7B<b1DYFY!PG#cq)u}2kL$c?8Oh!Q*D%F(Mc}3(+$k@G9iZ)je;*1nOGeVp&JT2oabyIBnIuYe`)hyTZnZ#>*Xr?cW3~7X>ucN+Ih^~;;F<y&8r*b~Cx)4ibk`PXK7}TnIU#A6EtHP*WYkcxUyIbT+(flRbHx12{C*(*>Tq+lyf<E8LC<=6y%ERzWMAg<lG*jMsiARW7C4I0_B9^Y9$k|###w-*&65?YgIVbVL<hmaW!vi4-*`tjT_Z<Er?6O3Xh<2}{Sv=JgpNSF2ErVb4a+D&Rpn<A&g>dEg15Q}6R+L^tj+7=SbH<DX3^YmRmo83lMxSo-Y1v2ULHbYR4YKN_s7Ay@D-quidghe3LOirZ=?Y36wlZyul4)_|v$b5myk$~L9<jwVwv>f?urnpX2U4vkQ=g|*T*qF`VzxW>PO;E3t<K4+QeP^f5=m3?JTfUQyJJw5Cv#6mXc@9bCZx`XN^z-VT5b0sv5aCGRj#Kn!<OvC4j-MU(mXVub}BexPvte2$M~5M>zD_PM!6sBOved@Yz9rMm(H&)QM<0s95G+9j6_tOct)!1QD=(Hr<?qBswtmrj}%ANXY|jwu`9xv^{j0+JES=GRactN35tT_oDd<=Yu*j($7_V>T9r`NMO9d+>a?hLIrZD7jmXMlSWORUl%r(gowE8^C`NTXkq>Iklp#_?<VADkGhsg)QSgPD+J{K3$YhjnXjq*pj~)wMo{1T8(w80{$K^5&Bw~i!i$NsP%anz*^QFs1T%<@9LrBxjdZ}=gX>;jUJtd#4d`qTIhCULlO2YL-4vC_hQ|p}iwSMvL$={S)9tl-^O2V{pgqxA<L4TaCRY=KH=F)M9JZa6gTZF%iaH6={UhF$Z$ONYt2Nx_W*B9g0Epz)O%}A{%-gFibCtXpcibx_wUAe-JNr~L`nWFk^MDA(3MysgM%%nI9y*O?_E@|&KL!QqqBGcu?97rLWZ8ODrWRrv&g(So*nJTZW0>f>U==E$o;^Dh?>}er~{5YPnKnvL&+DsuXwUzmcNJ=+}!YfbbCRMz6s<N<*w1V(`(7hwGDc2OzknlA{kg%Pd!|7*T{g)u2*UK)l1g((RD&)n1f&dB^lO9xrB#;LOG}aLe6&QwqgbEB1DzG3z!UYa4SOW<XU?AawQi6jCgaiYKLjvnPFwka@Kt_UPgB}<$!&wP44{}%o5DXJ|JB)!=paFwH92Pi8kT5ji5FTg%0RV>#ATTfo4?I{r@Dcz*1`%+;K$HoB8O#R`84!iAY`6_QzZwo;z`y|vFu;I<8D`MHkibA_U<g3G18_jWGN+gl8PEU&8~|_u3MP;s0tgmRfEEQq6O;rK!6EPi7C@+jVH>bukO&oMfj)7F5P^ci0~|0+U6#6o^C+n>S^A%0YxuJIlC?o%j)Kg_$f#a5&feT2DbFj)nr4;pyF$NF^&gvVb5--z8eg+rr@7;cp7B)4zh|1JJJDry&5D$XvqKhcDw)XQ(l_XxX-$Lr*bKy2Mfi`yYABTSA|HP&&oJn;s_@f?D?aYKsYi;ID&h$l#e+cQdDV{*6>WdHs#FoniOkq(`N$ZPn2T{%Mp@FDk!UAn&XmOY)ycn}isKjgsO}F-6K>blv~Zo7Tj)M>nR<y7ndFzM%1Pv_7_K2>k)pL6wW(pTQkQrYCS+k-W5$U{wN2`c0$p|TsrA%i{L+SGIIj<dXhjlSXRkVy*XU+yJ|%UrJQBnA{lXSTJ!HnzPt{V)`4LgQHSUawJS3s9tHM-~B-_tWPmf4Xwfefeev+!kDV<3Eo<=mbY34;q<er)s9T$b#G`dWa*GxlW5{)kvvzXm_hh};e&B&OdB9keHU8Q<?@&tzxXXh&GRvr`Si54}P9Nm;9Q@Y2k86jVaB1YWT6akO!sPs)u>)U|>ql5tr6o$#+a9N@UT84<~0Tcm<lpPufjR(e{un;JQfe_SCD91>E2ml5E0D!uo9*txha$O~0q#T7ftj{W$o{~Q|TJ0}WfxOMZ+(7?%4Qz2nH4R}*t(Ej$x1jS+lnHJ=sEVY-SgQVhA-OBk*AIp}lm!X8830&vwzxHU{hC;2(3>Y1+$1hB2l5AiJYdQY)^Hh9y*D6>g!I`Qd!GL<nhQg=nS4?7d{yELKX^yt|C3F)lLHtw{Hbz{VatjSJ%%<T8Tl`9Q>t%8p7zLQW-tI<_#P}F++V1>p(S`NyAQV(0k%})c+6z`qVh|;niwa1cx2ZjavIdS(lb@@cb(s<UQJcOgbM_C=maU%hc?CxDn|0)Jr5+)8yp^ZFu0>u8y_tNaa@UcM?<{E5~_GW0SHUOMt*f<W-G-fp|Z!p+ILL_Un<z(+!x76DvAQPR#=wIBQ3#Ox>WfTCWZYhTPWmAuq9#doSj!c_oTp=w&!3qPUoV`N0gU}Zy`@3Y;QjYz|g9j#f7%>H-M9KJy4`>7Oi2@cbWQVe)I$8CJ=0XMcq;uy~W^UuK)k|q{(nBcrwHQ@H>6@uU3|vJ5M^OB49(~x}3fvTWmAU`l@%W$JwoUJ%J%Q#>7Ws(9cZxMn%;3p9P*c;irZQU;#ub*hsxOo907RhAgd~l#nDA1qKxziA_<lUx294a0t=X%mb=8Ul!s!|6^7Rww0B5{C|C-n#Km;IYE9@*HTnKM?*W#i>#baseUbF!O?R>L?a8m(FF(oL(;k(us6bALc{J<+Ra@*f~po)m{YHH?$inm;pq?&^N2UO;tj$ngk*k=LJqev7LgPT4sVGD-)Bn0#Rl|M!anOVSb`M~3wW8Hhr-C(qF=T-aqemiL|Tb5xhvO3D<|?yA46N_N8{UJnw%xL7zxd^Tywb_FM6t+w;n$CC${8~{-HJ{1o8Kv;U#N{BVM<ELr@50D&zc%%{9{nJb<Oj9YU5(3V}HYVV(K%tR|USOQOfj6|^bXy!s?_GIzorXUcL&_RiEPwB-!HB$eM<{h&=^#z9t4|I!u@?lhfpaP6rUh9XQ5H#l^V8cYmnhs&Xp)BGcQo7mlQbz@VUgGi@D6kYzNzB&_I@mC;BEcVVB_FBmWLef3Ga4E;eJ^w`(cvp#J*vRj#uvYsrhJA6#Q?*D}M@nG21G`!ts$z<R+dn|p-`KjKZDa42q~aTP6E99Oxhx{+1wI$Oed5B*Ts!X)&>OhLikg`&?3YDh+-pqDSh&osiYX01FgktaM~-k3zc?Y^YEFttC7M-{&w<-;xXW81WIApCL)i*pxq7s(PawR5HsOlKb2bg!a%abgzRcs{PZdr4-AEac(4DCOA{8?_6Eei{O<PcpEj`ZiuQL-Q2FG;`CoFhKVhUe^kMsx30Fqzd;pftzN;n=~SCHHm+p$sfl>HfnU3oLJD#kHnwWN;{nc0mii~(svg0}HGV5%&QfG%+M5kB}{k)^b3tUV|Yv&|n20@!3$IBy$}9KLc~S=_`1J0X$>p5Dg=6=eS2>CHYY!256;N+8a#p-xN7RX6WFxQA-iL`k5SOVz>-35XfO2vSrJoAGyZx+fc0B`Tu9B-=B~HQw~Csi0&de^EOe=2U;b&shBLT)_M?uDh%{TcwKNxJq#q?uQ@APezQGM*I?)Ap&ag4;Ad+#clJ;ixuT4Bt&W9Bw&$o$IhUUzGiHd{l*0yX3*a#u*Aj+@BBT$zkGbW*Kp^M2hUPCKQu{nUrE{SdMtlQ!LSFL{BsrTz^PbA<sLopG&*9G8aB~MmtDFn0Sc{3>#DgW*0pYja;;t3y`@<^UgB>KxHKqvl`D#Jm?d?Y$v4Tl>iB_$-|bE~t(vr1Rq9$}$vnu0p0PgULN3E@jGiqcdp+uC@hYQ1Hb@@q`Ir$cwkH$)J0*bBZ#7Xsh~ln2mB#5JMEn*P=ZYV{hkM#JD=6>vGJOGnLU`c=T1Y~?>;R=cUL~lkfl}}`$%O4=nZNI5i;((HjoJ*)%#nlzws^@*rFYKw>LzQ`1GP{m;?OTnQGdTj)T+h2S$N?{*-Paz4v+O7A|*^YouZBZ$df}|B2rSSNBR*r79xrUIM5RP`(`-IK_*ijp9p5e0fIY(q$rYty|!kkN#ELQfElauHi_!c@vhx0@Y_djJ)8l<C3hDzBa@x2hmO05+`9D<Muia@pnA#|Cvy}(Z)Wv#B)5g{mpd-1vghF*Wl%r7sb<K1QmNWIkcnc(qE~q<2g}r-ScK4uVs9Ub=Vt~8(jc~~gW5Wz&ZeEeU?T!9+<Rj}PQl9$-YDj%OO?ta<Uf?y2Kk?dRTP(+#>`*R0H#J;#NL0im=+Ba^OM<!mt!4(hUX7HV8<c4xt#nd%}=zp8H|N}+9TDbu;5%;Lq?>h^18w#ARYGn#0;<f7e*;KU#lU2DIyQ890l3GV~_cv!;bU-El|k{F<kV5zI%(uTQ-(|)d(2MAlf=6vK<@_(%R_Tzb77(;owC3Xv0W~T4c7NES#Pv4YgNzp(Oy3Gec))WZ?vB=`!_6u2H?Njj1KNJ(CCTnqbMW{apqPF*}`zmnLPv$c$CU<+Hn=C$4KGXvPfSew2661aA^OTKLnq20;@N=I~x6$oUsL*r<^8!}6mS2X_ZoIjDj*Ix`)9F@DDWM)f9pBqNI_?(fU@gKJ+n>oPM#1pImAOKTwxH(I@kG})ZMrbpRrfu<*q$~0oV5Y_KTlH!#?Ti*hr_snvS3FdbhEgAQ%D3Mi<q^hn*3~qki<BW=w{}MR9#~e%zo2Okz+*~lk+pGKSYGYMj)KQQlR&ihz!O$j^6H(^O(+MI6mQ|VY<XiLG)pkoOqXyM|qBB1YnSLC(U2g$Ib!m~2A|8XcLbR-~e*bA|`UqKJ^_e=xNB^=z`-$B{NZJ)Ew0Oe)&IH}&ryFVy#85-GcQ9X#((V&7<W0+W|9$jM(xZ0%SxR%aaE69lILGp1M4@36&i9~R@hUW-p1&okeXLXMqvR?y`BXJ1U1}fP>Sf}wbP8;;dKns8b_Kg(cKbaQa9&3dYALdEQ7wsd`>(?jSWp515W52;2c8u<Z5T>(q$ZN4&*K!8U0>H#mvRK$2!V&>rORB6t0I|&W?7}lEg2|E>H9OGw`UQElNKgV9nw4BA_$N-T#bV2jBaEPf2*H%(U=wV%`afUyFoeBNz~4R&O&4hm=m9HCt@E10$PfOpUVBVm0?c+z%NvU!^Dc!o5v#v=O6CV))Z9jt;vFcBeQ#Q14H$gg$ZX+)I?jeFL+mT6ZIbiViE5Ztp?RWZV9=Ts_~Fqx#dzupZeqQPLD|(FIoT=KY-{Hk`+cN<7oFq*L~!hIDi2_d6yh|5U7JsWTWKBG#zKCn_K#ZQc!$J;}{_AyT)RN&$bk4&rr*nC1$c%pWzJQ1TVlNNn?Bv9CJ+Y%JSVPiF$J%_kBFv8z{rc%ITlHGfMk1KW-dcCk=nhQ;vai;j*5Meh@1h`@#E=WKWIpfWIUe`6V}y7$2KDDf(Xt5hdLhNFUQpK|Ww4wFDZ{V4Zj=?^YI?h@D#_laR5T2YDoLn3+UtEr3W8>}FmIos8%`X)2zA+mC`s*$H3XrT`~CDTxPF8A6C#JY|7pHwrVViD^LT1E3uk{f_acio8`Fk-vI_;;t(}&FfATSeFP`6_5X$rijN~9|cGsfG7xIbPs@K;GoWv6etV(>qkyb5WYGVi>6V5_>q!H!F#SKi%_UAdhfmv@^Or;_F{8@W?97nEwbeQQ42B?2N-3S2%e19|8$l?<!MVI_48Z>w>5`;RB8NT1M}3&nWCktFm_rCmgi*w5A6i5$!=c4&^6`$-Xt}Y{A&6Ti-gG-NLHwbu$jchYF!RfW9MRIdM_Ob%Eg6bhpbvNRM!_QdkBKUa}(s9LO_})hi*8~{h--U4+>dzr^g=u;<YUdPLQe*sHge}-m5oUZ>7SKCa2*rVu@0d{T{<;VbNqceS<ka6@ZQcc7b3~BlU{op-BVl)U0Nq_4)k(!}kNNr-s9BHm&+&>?tlDUxePix)2GwytqG69iM5?ctWMr()e24TyYw~ogdiNLn6{s1#YXTcKM9a76J$5F?fdoFYZ^Pt39bMJYe+1G|xc=BQ2T;_KHCIqIYi%;JDc~5LttAS6x^bCHS^iECRF;t}oio%<x&bMPOm18JtwUzzTu#)hGrXTs!lHX4IIz>L$|CKYw-od5+`O`D12Y$(*;}sxcl=Bm0`)Zfj&Kj8Lczf=s2QH#+O7p)MgP)`SdIP$aU43YohZEfKvqqMJ7Bugndbmoz8bi4|<L07-pSw64$$G?Nj$s;{NbyB<J$#VXPe9QOKww2WYmKjUbsg)5Q~*3kSs>Z9c@N5oZvcOe-U1w)g+`lP`|%|t5uq!f|`bQkH}75EYFLB!nE+ph+1pn5<fAZFAo)gN4pMAk+HxUE$^b3GCcAn~mrAb=c@y&G29(bN@WGU^4Vx`sRlAjDy_VKEw5v_19|eRS8~*dVX9WG42m>j#O9#$ho}I95#u0p?=wM={cpzV$HFIn~8|SBJ<_&Ztf#@xJ!3r`X8H2;4$pcAeI)sgoO*2-6C;T!G{iT91=?EBsUA!nGHieDC6m$W}07|LHLgv)7uT9i(yI;QWt$wSj|+ALe~XH%L7HDwIAlvm=O$qk^2ex~mNZxOQ36Mwb=<)cJkMX)jQ8MX;@XQ62gKq(hAr%f%Mi0L=DJFZay85~q6h_-muHXBwvC3aTwnN#Mjj7cf}{_Jv&<yTs=C0}5b4t)$)h%WB$X*EHu>7tFECj5zx>zH(S8gbBDm*nvT^F=NE-k66nwP*djAO#@s-(N$;$xwEV0^zmKfQW)TE*xB*4C5#wx>2#VJ4OdywX|N`17hvDD;D3tU>xq1zYUIayPMIVJOHxz(`to=^znL2?QeKY=PgsEMrRu0*xv%-f6z&?Cb@dj-WIEg?0ptX>jd~G;lFBjfWD{x?9VR+mXHgtW6Ttd<>2TogpcuTMMrJ?d#<3OhqdN7|MpmzQxKVq3OO$pRb@V5zRH><M{CixSTwj6Y8FSc0<qDr1z(wZ56bHuB02Oi9iPsjU_AD^<d9dQS)1+l`-mLY0RZbc6*n|4~r>pfCcj}eq2zF17aTr8iHBaT-lKH%n9y~bcy*CFFSa~WDaxt^qbSg)Vco~8TDm+tj#jA1FSCx>kxcutjjshmHsY_IM(<wB8-Y76)bBZhHe1S3Z-v>M)aic<3^xld-SW!ZCyIJsyI=`+FyZ6DsPr$C|Xf!}yX_akjB#bGMj?F=z1J@V24_F&y8Nt4=zOx7ycVkEKfz<k5eeOOk{#A1oNBjdx3{2>2rdQzJe>}C?T?!Dk5RGhMELdB$Q{Q4op$oG=ap&^~Y|GM4FnlW0A~c1H7P9)PHC|hS-%9?NEN10=S+L*ACsVskW<a=^evm|}MaV^H-C8N=Bo!U?k6DPXFsO}k&nbreZgDXAT5veb&LV7Jzo2E9#?+fZe0gR!-WH~1Y|_}NI2&-WrzohAsS_9LmwYPA2L`9bUZvt4&Wdf%77Na9OJk00Vr%BRU9EYdThz~D|CT@u{)ExAMAZ^amD63Orq@1ez{q)`iQjOX?5w5JriS<yV%B3n18q~eg%*C%yJ{em=G!E=dJFe7d2}t73xVaJk|=i}ioz{iqaIMAjXv67_X|y&-!OwO%KIID@|uATy}&eJ*_2md#Gn(+3DOtuai1-zJ3}tU)XTZtwa5gQVq9otTV<pzLLW0KZgxY6=Le*~?g|LQ{@e+&X~BwP{&=9i)K|;-Jo+3$2vPn`f2_-sRTUb#s=dCiCXOutAHX+|9Tvv&e^<D7;|Riorm+QK9On5qr!V5r!phR<IwkuC5eB24)0W^{oW?8yYpUzH7Asn!>-9bbiJf5quo1v1Qa()}+oH`wm#QIp#fR`E<r*^x^a5r@REfbq;Ij|wuS#829i@1IaxC(2F^)oB!)OF}3D0UgXdMXFo5mv&nwT;qG=%IJ)cPYbjqzJ76$_SArLrRGjhDDs<g?NPfu7PU6e%aPxt#g%`&Qm+<*sOSO2p`B7xL~iXU;b{Sow3s_+D~h0Hk=+_Vs_!*L3~9s?sTym#|9_Azw{XOV$TOQCJ$U)Yl+Bh+wZ<Re07SNcQ5VRxURU>Rf!wiexo8Z&&<B_*j5natlO=RorUeu9)DqIJa-H$<+e4@4^D^Kdwk+CW!vn(9QP!k-w*2)Ho_E_%~iUTorvB^Sm<^0fhFdeJn9*xaavD`<Su?#-@Bm0KQs;Jz=_HyqI9g8`W$_FqoSczOc94R2KRXSGuf0<x>&Cir-Lz_!30P4yO@nnQp@@tr&<S0>aXIE?aaQ%P#e0`-H$NEK4(zHViV`sv76}t3t!hGbQiL!kgzIuP0gl%FgMuNE7^{$~O$k=Fk)PhIGU@as63GX$s-k&r3?19cmN5*dF&z0)$XdH8lCJ5$Yswe7`>6lal&+-CVkeNUtZg-ktdzCzZ8Ok!xM4lz))alO<b(PNoJAObChOops(jk@!ymX!`oIwE9{3=WO^%ee1P~55Y9N)M`gn>1?jr&!2CwV)-6sGEg`KWO}I{u+*ruwc8B)@*EGIBrJ`F#vKeMp-BMxB2*WTGI?+WRhXE(^5qpCb|&qX*IF%p@iotLqlSrD=-_1f)y`)3ldq>MV)csujKfoidJZ!@Hog17Gt;QQ-cp=3<X>EG`7b8=Kn&%l10WyCuv>4nEV@m5aah58T?HBjrHeqpp`g!E^RywC69Xpam-3oG#HmTCX^4fVtw$;dX(D+oMeGuNJ{NWtvB&8Y@iJcg9nd5l@triZF$#yHpyHupFhyNtvc~z*p9Dx$4;DJppz|JwSaJklo~idazE65Z;~}bFh;p+mQ~P>S3{DPVIi|R;*r?uQBqsdOGTeNz!!;;nuaTy4X<1FQtx`%%B*_$|+qb<G`#Q710|~hBD8xnOY;`<n5ww78ZKa&GzoXq{>6Pt%mgi)1kA0aI$aGY6`+0m+qPV>BV|{9$+K;UK#oYgn!n)?wUMJ2BL3%wxN>m5zqqDv%by{mB<ba_usH)KriaKK4rOGkt$xMPMgn;x5MIEFL4+jW8f#3jY@4=S5XXI!@E4--Z-t?F}bZM4nchP?T#E@@N$q0bPp#*}WkGG?nD9o)XKzvBxBB0UbG3FooA{nr5#>XQ6ftMu8pc~%7!K3*g0dz>#kF~-uF|c1W!`tFv9T_b&9z{`Q$Cd~3P75(~B+?A_4dL&L{73kUVn1C4Pf(@h>HJKx)SKuVRRg!LO?}0>o)L8-l5H>peh{!e@+-x+1f%_b9S>l`CvzP-rZ4qt;(05w1adV4k(Am^0bp&_Q!SYKc(5IcOl$;O)$wZ{B9+okkM@Jd1oyZ`f+@;cLI%;>xJF6pdCoO7(~@?}f6l6@dn-OxaVmKchrKEUPysxvfvF{j@)9&k=6rpJM)Pma%y2xVmAxAAqsoQ<wf)+Q?tS(->C@nE&I9;nC~ET1xjDJyiR!a&NYBIdZZ-&P79cKz6N9z_wyt)l0+?<^k+#Pi=RUwvHQ+*FW_F})Up_#>|58&Q9}du|#Hvgu#h&AVe3qeB_7HV0RTo?$yD&1xNUba{`L(LHd+t0#c6>D7hfMTP8aSd1j*55nP+aBVd8(Oa%eYfbB?dkCmBx~#h8dLgj{<CMKfo&RU+{4`6N|AP7Pe`J&_8BQB7m;|7aVWEunMo$4uGz4So!E;!Q#vQ7jgnVNHY3lR5lB)GnLCV?muC62Go4cPCHI@dQ${kJS|`(jwJJK>w)nV>>X5r+V7Hia1k{&+Nl8*)*$IY-DtyjGhTR2(+G^F2_?rKM<ls{T2E+f_Q<<v2fBn4YNm=#I~_aWS5Nm)=K9!RjTE`XUwz*{CX%7I5w%LUg$C2%W_{2D0cB<$qF+80SRY@jOD^SVe&Y0Y;3tCbKWV}KX-VcZS~C;CFb4aJvc<-zC=VhWAP9-h1A(4*fSVToEmdI*3ILDQya+wk*1baxSyq<5YWS&4R$T)|Mj_uIPpOpzL1ch_@hobbyHo~gT|o5k#~u4+q(e&xRmZ#m(E38t1)4`PVGRHx0VtyIo@n&;56BRN@L$xQOO5s%06f#rEc`;r<<bP0(lA0^SE=OZw&qkQGAK>R^Ehc%vd?`xz_vsPnFX7v8){B;FCeWXzcC?zX5niHrG1pm@3b<bZa7l#5V44eq3cb=<>P_!y9#Lb0uR#eNW}wy1?U>Klb7~y)`x|)U+a-dNs6A!<JhcP5vDc9;N(284BK7EAXq+=V~45<=VT>$o5X-`qbM-kl@BPjM=ZeA<7AyVK5xyX1z?>v?Gd2Dzp9fqx+_!_1aTMX@kk$M{PmTn0oJ#ZO#1IZ&gm8vPY4+3hdxn>H3Yi>`$*tQOPud3fB7-TtQPBHiWYltgywSf5t4~`O%!!1^1K>K2&nh&104%Dz<~-(VJ4Zd=Muan&g<6^E(U+H;{)js<%QTIVKUFkD8q}KD{aJ@1VbYq$Tg_j`eVDYf5I7Xx`_)%Tdg3SvG&`&7jGSsx@Q{TB$S8XA%wy31Vn9R<|ap26!zN0%O)tRu{n?xRfI&Ht$w$gw)yG2M}JT8+-IYLrVG0i&E7cTf4qO4(I{nu#JjoX#{(EgUQ@D4VjfUM!HByxmI@HDASQYK&ArJg!R)w(Kk=XLJWbF$fs#eyDK37S#y4ZmW}$hChj^nAKTKZ5Zxl&SMl)NF-RSbD=4~ZE6NMxxn%QfMPIe<c2fi`7^^2fKGn%!}3vE&9#yv4NWb5yD+M_vE*Np=1A<McM2eiMLF}9)uT^IKzQ6#MZxXIzUXfPokfW2@U8r@X50Fhrm)(9gJ6RY;2r)ywRx1^H!;%e~&1%YYeGx~(;_l-kC7=4r8sc@c$J}>WJL$<%_0{H9i=;1LgTIm|E4*A!^ZOq5>1<IlcK*9yU^q<k(_TlbjSz4ztCkM4oX34>&hm5XICeMY{4CJBA7w0L7*)gWJ7-b&;J(xmd%cY_RvvYxrf@<Dl+V>Nf6aKm&js`ytqG!~iq8Q&!j7PhNHenXrkUialOOT0wRL2OIDd6CxG-uj`>iU?xwF;8v66lpj5lz(oJjt?HlBT&+*eB`9@f4Wj4S)BTQ|=O|IW${xbB@?4_>_Y~fz-e~(O3a$58sx-M*!(oc}Acps1&kf(X0L63G{SqxnbmO0Y0pUE$%7U3<jx9EnSBQr=`|ghiK3oyYz2NDeM$$+f0GwGGZ0A$~mI!dY1aG2@6nc;=lahiOZJELh@R+ZTXMxXH#tH6TE*b`t_m1agm?S8UN=~XfNXKj_g6?tb!f1pj7U4xBln!IPW+Es8SvwpSR?P7awNz7JRJCen%|LgE&Qvf&yg5PK=7YBl<1+pi(Z&Jn#fxkPoD4h?d5vhQLpA3RdB!=}7mNkhgJMks>O0k=+lO<DT6B_m4mF{7|1ur&yCWH>gQg4%5@*5l5X+=+5&Mo9O?0x}EJ_f=dg+VLXSpkdv=mX{$7A{>sm$GOWD{ti{Vz9S~<CMnYUfAS0vk6$<#P3s4vli=VMHrHLCYq&^(JX742@RtpMgCNZK{a|19rRj&V~qjysXY)-gfGmGY5EgXxOm}ye;8oF#S%j~y!KJ?fyOzaBLWd{rM6C)7(u35R|20NDehl~3xKAwJT3z!w>_Orx(DHsg0tKCED&Ne$mmV=Uid{KG`P;F}Oiva5GhP(Z=5#tjp<(CD=H$jj<KnjLb-Yo~hda;fK*`gs0=R%EfEZin;w<NZINto)wxc7ICh*!9C<JlhbA!CSj&=k+NO73*ZUkq4pL`{{t&EF$jfXrI{Bf`KjGb%3?sP9DUYsrZ$EC#vhh;`P;X^*@vgif^3;$P0PYxCi?Dkr1(PVQ{U7RNxmWc7i4;`l~nUI%fWSVa50Oa;Jex0!=m=$gjMh#RrvVUu(D<o<)jQXH^V$wW}E15Ob`m4-WWaRaE@8q}4NSC_w)y)<P^1P-#=5~G2_#cvc<JT{e*e*MwL)~C06n1wxln}<+K%aj@Te{o9!K$a1zW6&W5?}^_`?`|;Udwn|CNLR4f;g~vx73&R3p<=1WMBrQK6rVYZ`A!Kvk`qYYDMt;WYO>o{s8dTK5&<PzuMmakhaC4TrbwUIeVoCUGeNbv4-?_H3xz5J2W)8g^n@&|7u)p7=2Z=<B~-%O%;T>SiZgMS$ID#;yquBx1;3%%07JBa4c;J+&KTo%W0u>5=l9$3KQ2&|Nv-aU<tUr86X~PZtFE#*qEI3Ed{n`_0WAxeY5{7ChhxwlEh3R>+O94o4gxi{wSD}v+ZR?fk8Ud}E%feTVqw@?9tyiEB#y9LH&<IEmi4k{cuYzJ@}m}1nKjeMObye7yxOA9ZX#DK1<~(x6Q&2jlI+FLi3K%dEf;Y`>EUgraw~lDS%7nLN<G%b1wY9oiG=cBl(YRjx;mPa$;H68TvZoC5LtC-A!c+-wpt1W;mx&j^RnePLB<&e6EFf8&I!@YjQR%xL&)gCjk*em!s%H*P5m3fBj){vxQ5-#iEGOFbNo#g5iwyAXuBwLPtdNk-1f1WI-%;nlTlDy|7p-EyZF$48ZL)8Y!mD!l}d6kbg2TgrRCcDfV7ykU>`rgEmbcY1w?Tze}?4$CyAzM8}g_(Nvz7|>X^Dj%%KBhN%*ysK(R(dbg~nh29hOXLom>ej7&2Ds8o2Dxev=oV;Q^^SmGPAaMKSfrK<oo@ECvq5k^WZfP402bJE-0F>koKrQQFvnS6;|I}_^mL2JUUH@UuYnAdLIRuG#Au?j2CXZ{^6Pc15^vQ9m!Jv}6?)$Jpo-i}$&H9@~bOK9*|vN~GpCkEPn_JTI+!__vP9nq=lBp@RQ#dU48E%pZ@_-wH|_=U(2E%mCtmnIz&v<o8NE=6L;)W&JQMZhR4h5@b-tYQMBPX{u!ZUyCti?vn`FQ4z>X0Lk|Yp&|DpENct1zz~L<?!tq|2WWPeTj|EMk@)@Lo~$QTYJ-n%VdclM9Z~#Vuq{5ZHf&DKeOBH?K>EmPeT>q?k5b_+>=Q;=FSl<Fw9((F5*ILbXIKC(&}UB){%8sB_CIqZk!3y;Fk1Ut0gr000@Bp)ml%84sEofi_dS6RuTBa)g*BB5v;SBWiPlwZumBE15@_cPl;7E*r{%kQpH8L%$~@AvX$xY1Fkqan{aykYn5~Ww+NV@t36|@7^S%GvBnEGxhxn=+3$b-w!B{ymMRP+D=OJ#&C4ckZifg3vq*cQRFKI)`r20@s$GY18YXQsk(!U%>EMPfDU(H>g$xW6G%VXK-ia{7Y+P0D_oQ{Uk8CwruNqlMoD74TsSs4&dP}v29n0T$40cjA0nO33cV1q8!{G&J?cbl1)wzF6UA;As-W3lk1H69%I>PuNEU*$4JwsLr#G}Bs9_Llg)Bykh1aPZ1TyfqmDUzfFd(*z?;K&d950-v#F8cuv0yYAU3CTDz^Ks_bIM?u*qvS}r|D)vi-tDq>YqB&COS3Iq)5Mq9#zO(1*nO14_(v_>z+j8vy#JRRActN4NB4~}FgWvUU>R=rP^9lVySwiH{SQ4poS$JDVFqf8b?sRj?i1hP>$sF>Hhc*Cy>}6Mv!2jn{B$q6kM0i?xKzKjVqm|cPr5(qkRnsa?>+2p>Exs>H&{l09vZ%%(LMPdjM6oJZW{lYp$60GpmQfbYFH-PX%%50L4*Ma7o-UT5+Gi6BDFdwz80V<WXe{zAB+Vc9Kf1U?JvYGKP*xA4_i0yJBQDsyMrewl--cV7=OkGXMqXdvzTZscKbchlySBXurUeaoBck{kKey9#weSM6xjQ`>Fk{|V!!9I`^o?L&&`%CH`67Q{<7VvM~{$WNBI5R8{Io+2=_VO@Z*<Nf&fKP6a}dzk?|huj2J1CVo4D34`v}8A_E0Fip*1Fm<0z<#qgs|lT#YoY&hkUFnY(H^L33pgeb5xuj0*l=A8bXy;P3q?op3V#(xl(YQC0HzW;X4IJyH<yZiQuW1Q~yK$PyHyV@i$wn+e>kZ|nlcYg+BM+tqt*j47a4eP+LA<Skzcda$Phg|rvln(D(b$=G?0fCyWsHuLSmexuYfG{%zdHwCVUpXE6^p-B6a~Bu0;zt+E!hqhoerV9O=o)KCU=sM)1G>QLuWW@uIx=Nc&;!CU!8D8`U}0B=fT$2Wo_cj6&W{(i#+-!zK&M8?I(~ba>Dh>FRIQrc&@%8p3|9?@{dQq)MNz>yHP{Ev1Oo^dR0AA%s22cSK*u||D*+xLkt~J_&1%bfSQdo3k$sxfo!Ug<I3^Pe4Bp*^Tvb}7Nq8kw&9JGk7sl8N!{$U3pn#y@Km<>Wpk`oqkYHfIi#R~1?njKh)G|>rPR0K98*lB59#Dq>6(T5{dU<s7`eEHM#4`8hqB2EYe}3l;z6L>Hod}_m?bN+jaE8$3dv_+z1;xZ)_RGhy9v4?Rri-os-nurddVRZS_RZjGMNq4P<}_`hh_LlR`Fzf${+wLP`}=(FMF^Qro)6My_|LPYi_ZCTFv|GuP4_wB(}#5W({@yP{P`402cwHE``?5!#uwXJZ3%_&pW}1izfZoGZ@zv9W9GR-=QIIiVu5t$jvwK_n~uIeh<6UVLHF-)%9WL~8BqS~*x$09;d4j*TgrC`7AXAr-|l8Vl@25Ic8+#WDWk(UX{7MY_dG(sZ{GbKjIz-frK6EI8h_F`N8L-H009Bv%h}ztA&s*@1PMz}O#Pc1sa1S?|D^PVv0AIDE*k3)u^y{sSnJKFmH~lHJ{dKmBEEk<-CN1=b^OZo8cjvjY&hQDL+Rfg;ig&+$|?(GK$J*b0TIE0v1%%6UB=FuHfrh{eTZZx8O~f6%k)F-&lr|WxPq*DRoME+v0)y}V(LB^K1OPW28EZ>wJEI^4Kf)P7LTj4sk|-wStKEY*5RPcbFaDRLB2({Q`C;RNJOzrvp|$WG|j>+8eV(HB50pu)B~YF6htljB5{9}b6Ykncye^zP!v_CX`;3tKAuTZA+MT4@}BEvQ&o?(-LrKfs~MJ=9Lt0!6@s8gM#V1Hn=dMcF3v!as1$Y}UVg^AypYOD5{c(S@7LuSsI4Yhl7ypD3%OJz{Hj;2ZE^J=VI@dlUTD4qR#7pCQ4|sDFm_22v^9c)0fPk#(Mr!z)O*em0e~XHYU>*!n0taEB*0*ynImw54R1WWXV_(tVHDM~c|wj;RhP7t%SD2(R(7RJB6*8lk|jOtVrDsKoPj@h1Z5@`6vb4fE*FO+k)jM+D=AW8@whA)`-i&XXO+b=wU{!KQ}+dMYKQsI15Fwh88kGQq7iBEgr$e1O=_JM(rE{EPd0e6;mt&=!8G_%FB+YJ>UAwOy{a;mWdnz*GBh#4Fwq1659}Qy6B84aN7WTeTqVp7y+^H*q1Xad*TvO^f~X8H6;UjbxkMMHfjicU;_7l?$ZD{4VE}6NhX(1wlAh647>bQUkLM!HrkOYG0ot$yg<~^u1wg^wUOhmo!~ls2tAParAkc~<-P4*PQ$~i2*q)GtYS17d>k_Cp5{aSOusLV^UZk2*G(yEjMc6#HZ0F3#Ptd7UDpYlkVIEAOz*IPF&NjFt+8}Xm2RX*9Bj-71uMG!FlJvet*mlb*X)YV7!cN`Cj?Gm!c!NDssZ=DB2XiJK7TF2Hu8Jc=^Cpvs1tnwJxr%X`<>5M9mxeK}s>K1S|51g*b8&dAD*wZSx#ve>WG@z38Fkt5Jnzsyr&1U4nY21EFdP^aV<%)EWGxkYNwmA4<Sg6J#FwO%YK^E{94BfLO~Z<1-j-|~w}sC|k4DyE&K?v-5Ei|^eq`)<glFStzj7#<%rZO5)S>t^FlNv@kSFKSO?lfr#$rsZSu8b1c7oBNDpEyNrC4~9K1p`M#wa_PKkxFBu;cfsjNHc<>BpQ0a=d8Yd%U_4$7#dIrVE47ve_nV?vUe0?&0~()y?EfG+iG4uTkdMqy9h(--)(*+>Tp9=joz$$k{YwWc|-sRS}_f^u49tF=|?|_nz;j%&p`0u*`V6^!9s492MJeVb#R~IXW|EpANmlGct44PUh)br5>VOf_!cFj1W6E7kA5N0|e@z@lVyLIP$p0B6}68x*=P*%0UpWV68MX>Qt%J4;nPIYb!ZTQgJR4OhRHa*tu5b&dm<;c06`Tk7DGiRGwon4&zHx!P;r`t4ldH-7O=vsaNjkp$42usH7LFHWL8jKmZ^fkjWzwc|0BsG9ZoPee^*HmCQ}$1W75LiEs!484HX;#DD<60Ky;v09+%0QfBA?6Bk1cExY%f%_Z`HJHSw1E)ALs0nW{!WT^Qdh<MC+wy&Y!VaRrojvdk3>7;c<m4Oy^%}31@8DbkQB$X3*y4U(12i0Un-BHZi$>vy5$;qz77tm0E<=DW))@vz6?aiu2D@Y9-XOW9MG4-=7PTVN>MrkO*j~C7()1b`TtHrR|1KQSepd^TBIFVfDOrJ;0J5EsR9LAD$T;Pj;5W($V`)jY_{<;gVc?no8L?>V!Y`(EwVhPvOC!oGQi%#pH{YXR4I6$@vlPY98r80sM;;Ro>jt|{3aD$T#saPOGFgNQa=aK4x3y0zh1%6NG1*Yd$dm)9SdE@Ao&tPlT|J<gcTQY9aXvpIUsxYM-9oG_5MR()qS5w}~y4KtQ7BLIr@ESG>SZO|Cw>>QrK~HbA%uVzDz;_IPqyC2CXFD1cuFG1Uirw+tO!+59YKo6uB|yOQOcnWzT2!w>|2q`HN=Cl82WKS$bj6_8fhBi8BlDq0FjzJT#b(<RXB=HMy63}m^^qH}Z=5YX6p0u|jE!x%VI0|h()RH`5XKRCkzwAw$B|v%>K;ekBd^7<Qt7Qwm^=?S=Jz%!&TtS^cPupZ<H$SH<eq;XZc|J`3`a3Pg2kAF?Y1o`K=T2sxC~m_EX-!6tcUSW@iYy|VsuPSB3UZgCLl!)I)8`R>-QyJtKZ^OFrEc(b`lSvPcI`w<7|=`%O()kJj~}MA~CM7M55J``G_IPloc1nEw&O2(}^0anBAaq4YTOw0O^@@DOB~%J1OAJuIWF0^Q!sA7`SB5D#JZDMS_;`PG`XT(Eye>-gM+)dRo5vt4;X|N4+$YD;J2mPulz9vaZd9J9dDi0(y1-t<F^0sbu7KX08Y(^j4n9w!8U;$iy8vG@D?la)UhWuUfZt6t^iXPcVBAuM8uc<B!JvQCe?KC{d%%ezMnc*XA`Z;S|guphGdh2)tv3?+=AEp%rg%NrdrXkfs863k#I)VpoUf27{xnAkt;(xLCJ^aLXgD-KCXBTJsvNz;7x8u^DhGlhH^+0bbrmdA%A9UCYnpy<JEU@kC=?+h-l~A?`^-W(bkAqO?{#6_8t6QTkKdJt_LuC_<w!Z&g*ge$qZYaG)_O<I0<#nIdKSlN+iq3LHg)SrRYxR@W@%FlVv(q$Yw#K>es~zVb)d9z(U-sKhd^v04+omPPJDElk>aWc^N^3X|<z(@ZCOv&ySMo|M54ZMIUB8V;p0x+Yg+?WJ0^LF=E`$cnS^ILm1YEQMw#QyVL8evsA^J8|Xd5@{Uwd~&{pMK-}T>8aEj_6$e5DPg`7=NCQ|&+i0f#-2&(0V)wjfJ9e7?gcIec*B)-<!1Amr*gTOIL0$ruapqk7C;vz=xR}2I3h^pdk@VBl_WZ8X`^Qw)gPk}W%)S?845|S9Cw66M*X{C%`1MStQJl-&N6A1Fn=3Inp003Q}Id%@`DHQmM1Pu&bv!IS%-lUkOk%JdQE2+L>mbOg^Fq~Mma{K(bWQq&hB-C0%}p(Q^|0T(A|n@iDFK@4_b9)e((=dBkd7Z=ngJ-N1~YDcd|+`R!4$-`&dS%|BxA5FcEX(o)r#1tS}1_y+O&}okocm0z6s~soS8wLm{dgLVRIsarjcXA2moeaDLoE`LXR@0!<XIXW^zbvj+z?p~y7VDKZc8;a08sO#r#00Zl=ixg?TWD>@6ikRb-H<6?sqz4^GgA7kcu7=jq$RJ=ilL*glK(WbsUYq@}RR+(DDL<0eCD>%PFJFI$*bN1iNKLUsW)jT@(3ZwfB6pb9#2NK5|vgYv*oAP(KEv7`pbxIT?M@uL&#k0cBN48s94F!ivrKr8&2?kw7DDSPf6Yy39qldv3g3*dw7zjpH<cN6Xg&Pexo9U8v0-<;_>VUwg+Tx^O6csE_Fj^+IBk=!46#?akZ195!Msc5Dl-DRp0hl0K>Mg?})Y#%*7RBgxC1Qt#da@&q7_B=NMspxyG{N$l6rw^S8bv9<(r+fmK@*LO!$s63r8+UNrSFS;CkHtEiQ`}08sP`N0kSKc5}P?pC`F>oK%{+kxlD%O2U$=8tZ1*HLwZ`R-HwjOLS_XMCP|p|MFMDARV3QONk#HhmTn{zF>WZZNJ#r!VQ5JbYsI(BN-q)(!U6{{6!AYMw4=_r{bb_?J1R4xm<tL80O5kxcuzY{hudo)j<08tEJf@ZnYYq2;9C$~x(XQ+K5tJtL*gK*ukRrh5xQ?ar}S1O3_USc9T4}|AShp)MnOU_bqwSnfQZp1s1QXxS9k&2EHTr$UW$1Yr*<xo$({O{7wy>UtS68O7U=|96u(;#2#RZd0|tFX?Et$BfzZazHjpPPW?l!qTbEsxtO=MB06f)%YP{e#6C!Mo_ylQ<UvPWUu%Cx7oZ)JT@K+35&?`d?p3<e{Rr>8#QN#jsx_I)lxp81yG)wg2bos7Ss3Z^HAAW@XvUm*A>h{9so$2HM6PO5F0BO76jQaynC<+yUR8iYWc8R8TRE3O`?&pm%rr)S&?yr3E(Df07tlk(jP5lLuRvid`=dyv*QUAp2)H05bMh3rHtRalFM>xwh8fg02^!DtpI8W2|7W63#oDhO5$+jB=3|Qdmg|%nVa~!Q@U_Inq?J%Lh2|(4{GYD-BAJ-6$i4PHfSLv7uEuH|^YtaoPACYh%mK4X@p|Im!HxQ+0BgvQl^joyef*F$w;JI%O8HqQU&#JawTMhB9R42e+8#dU8D9!yWM7Pbok_La+W?HULhJ`64%HLQYX)1YXNIi#)6G3{K4Gd#1NU;H6!GlpSeJwPI?sUrAb=q^FlmO=zvR4vd=IZzn@7t&BY0a|^Eh+%y-=o?C@c%+KvJg55vtfE$JR|)I4jDsVKOy!lq(c?@9-Z|;V9*N0FKCdOW&hDl1kaiYE&EM~ZyG43Iks^Xr}sYmW$BdH$N-v2j-u?3<DJj5&C@MxrbMTBcVST>w4$fq4S4d8rdjfo3uViRR6-P<*^EGwr9pxkQuL*G`awAN1#I71=k79v@UPFkv>!+G2&@7P<hauz%&axp<I^PJqzj?xU<pG^J+ZVj!cYw8bW-N!ZYe2L2+mz*Q)%@<VUKgeEfT^f3^;~JoROC$6nF*SRk&$a9x?Y6L2(=sQ`<VM9FwTg8wY}-6i{0cWKcuzrcyPdd3m%ZfG{Dzu)gXEJC;rnm=79XuXo~>v*<tY1KXnQycXoX?l7?>2k~7!hqfM!9iLj=FF?a2bQL53v|DS3HvgwiaeeONe?=r$*E6{f(YKJ=ouFjaQhLq{o7%mrGQ3>N=f-_aV6;atsgoD8p=7hiP|o^Exo*e!0d$1UANc{^*$NCJHWnEgNcPCc(o0`KqDUDnFqSr^e*s$K#wHUmU_jblpGN~Az664{@0fe}(G9nSzSsOE?%|*Vl8{I53@1=Kz0*OqI+WDK(jbxY35XY+JA?n)So+Q)I2y~>*=i&($Mjb43AS-Hr|Jk&`loSkVot!|APCp4InWrMl1}jg+et?U7)ARwUWgH)lWlh}#)FW_ZOTKd?e^)(%7fT1Lef3kuw}F4qhhL<#Yv|-6%&ZWQa9~bS<P1A-8_@~ze}0igW741UFFav*ex0Io1vL*4fLb7+`eH=zL@b8I<9N7&Vvj~(z@hZLgK=~)E?w$g}oPz%Y)i@e%F2l>aM29ppzRzQ0*Dv>ihhs{_MR8>}enGpyfjaboJlMo*EuSTv?|&3jMH!(!>iWv!|3*C<95(HM9=^EWrE+@b9~g?h?sPgP@gypq)4;70fcKMdD!sBX7|SDHvTemAWt(tn(kwsND?ktpgFYnD*8FQuoxH7ov3d(U#9c_6CxewNycYWjXH`UMlZM7d-hHTS*=p=0E6tde@_MJ3mkJT(~qdPLz?0n>JKEd)7(;AR^pV?kU{dg*A0<-?Q^;xR5my%@UgjU>CwuwRc=y^52P~eRyVMeBKR-TGy5Ln(N#L5ZgB~NQLAO^z^z{5tt!TbKD+of+{X~V-7EA8?k~naCeX(jJCOfHX~k9Ns9q2STZmiqUVkmKk!hXqGk`ovA!o1A=@rx?||5QMOX>p@;WZp<%q4tQQ*!y0{UJDh)#N+M+da?>o5KQ&Fu5K=f?FgE`Y2~XYG3~Y)x)ZCUtDZ&}H@jkTbCYgA>*{6`~*#4n>A?;AWrx$YxP@)qOa{D>ld)SxkU7zpq)N6O{9a`n=#KF$fum2E$?IY}R``mr+QPmM_Pcc%8l$ypuS@cIig?5ltBC$7?*d4!-`t!Gh^%V~*}jM%_n1+`c)<)$2-7iyPWy3`{JU67}fF?!nD&%9F_Zy$5-Q)U9OrhY9F0YcVMb4!++7sMyMh!EbUq3xKlB?V4w(<K`P(VrffBP><9jibJ};sbtDn5bSb>yz_qnZj@)4T0$Ki|Fb;9)%E{pSzEo=uP2e*knbQ&w2zbRqFPh;WRtc{&-Qm#b;%F}(r|^4LMZG9X5Z}Fx~pkP5af+aNfJJ=bE5l=54}Vju{5ZkMzRHj%=7UMrWqJwT3}g%^eFv^Mh_Ij0NK!ckuW4q%+u&kQC(-%P27v#Goay-_gr2_N!S`}1FS?)`1lP$_toNw_$(;a<ESRvj)<yDx)m!JQQPNFv^^?rf|s;U7i8HSG44lha8cK7(9<@tvMd|wFemc1OsO^V$6zh5dJZ^<N&akc4*wuTB=G(`mV_Wg9N*Q8x&T2M)cq8$NRBe~nM=y?iI56r_kkpwtkCC)CJJ}XL|?~|7ja^2R{WA6rq3HG2sc$*-2j5&trYfn5w~Ct#Ys)Z8;RuxEaup2mh4A66{U<K7k;7~_@EUXYlF537;N+cL&vECJgQK5{TY*I@vB3TY57gMKE-(a(i(>i4*|^sS5!JM<_^Ev(Mw^>L5+?f4ah$0k0$;^2!|z;jQLH(HqfV%Sr(&Q#kSV*{&Y%Yz(uP3{)PH|rS%BgzBYQqS%VB`R;yP6qlYiTD`BmqmlzKDIhjmxTVj#N<&gODh$z3PzXco)!*@Y7$})7MGa{4)J{@FjV1NO&$x=K9KBos+1Lk-~fZIOSdy$TH(`$3$EB<o!sqaff&1dQ}CaR1n4?i66E!k}~vv!S3c|ba`Oms%_0R_xRBnUY5Pj6w#uqY-Wy`t5+Y1pXwLOWmBqjK|SqN?R;hzzfnB+ZPiXwf*+RQdLz8VROy(QJ0-%#?3)=bk3C7iv75a|pASXuRyF*i-A6HTIH1&Swfww6`0T6vTtlKKcL*L!ndN@#G|2_FPZ3P<KQcq_jeqSc>mT^{@pTg{Ud|a&$H=t2|J>fM{$<vNtMg?k@`jv>sRAkA<2to_muLQG+Wflf3`z%CtjzJ%!$DxP+sj4KzFY?%PC7cn2xm`QT(_;C?Z9j55n+?!Sw5s2wE`%xAtX!;P0^)$Z4Y+bvPp%LLgPr-h1l_dWFsEbQ*9224onPZ&67mycJ|h*r8oF_@LmCJcv<4pK~r4lf~-`p^Mms+Bs&I`5RiJVfR#&@b}sF>hmMI66Zk?mZIOJ;<xtokXgE2mP)s5fKMJg!LtG0tKPVdQX!S>yp~2h%X@VNz;_ezF3P`@_dRDr7g-Oj`*~#P`!NWa79B|R#}O(RP9le4mojD3vUAtzCLjtBpCmHhp0whlb!vQNm8K^9c)j`xo>+GQedw*o8JPl7nA$|X;I~pGC6WjC6ddV<Y+$;ne{{Y(ROHRzxM4H<shLW03l}mcSAuvf&^O6un_JZar5&6w{aci;gs$C>1Aw9+r5@*SuMxe2}$Yi7%^z9^RCyAWl<l+QsHF2h1A5oN34k9YX^<no*FZW^}=F-H?@ji<QhfCi)d|r2AG{zbnHE9qghnDHs*;MU|^k0viae)d&^4xao24HRCE9e))<`_w-<_I(CgH1368R3BjNRqS2a5k+q(QAU4!RtRuI?rgxrbtXq7H7F6Wr-N2+@bb-)wNV!0=mf=a<C<4P5;CS8@4{ay>Y-w!wsnS+l&J`))0^mpyyRu&u;hn@Wwmb-W2Cj-&go{DIgmfny_TE7qxuKVZP+QN3+hd)49001z7H=l8)1SL6)UBq!3Pk+e+p7CgSPneVYd{PbZL8E4qR|XOc`1Uq4lLSkcH9MtBgqI>=Yf3m;<5-grslAN`NGXIgAJ9y*44&EBS{qmx;4kd{^S7c(xF)8<YVxEKLEoV<DYBO7z0Q>$CtA1rtE9p+@R9n%y`>HNj&mnJPfRX%g0ypZ{qNp?4fp(^!p|E8!YrrO5O@B_88es%Qh|`>8_gG7_F?PCA4odK#yU(7*^KMyPvBI1hWN&~)0P+_ggm?h!Yhz`XT>1nuoY?wOOdXpzf6uz4tvGe6dP_9s@6xMVgSU1JDx1vgM0NkbV1#X(J?{AVad#o9fFpmj-VsX3x?)5i~gm<5Cm|2p_{M!(_DT~^Hk<UkCbH-XqrKW;q?)}HZArsXA2)AYBxmlAhD*#AQLqc7_`E?fY!ARcP<~tN-mqjXd@zp^{xnS@}>TGpTjWa&hx#;gazZhtj#|+{!Y|Bt$&<AX1RjwaDTO?NV215q40d^e}O`90piHCCn1faLiV?N?aM?y5B|Svn%y!|(~~^nNx?f?Zl|O-Gti}FzfWosY!cyKnwfyrKnA@(!^0);XB6N@o4mdwSV1klKy^<DF_uhlC?ZSbWg1NG5-%bA8u+(o&O!eTtS4zwc@rf36n8VtWZmgsy>%}-@SUxhcjLhhZ{l5CT&f;>28{sdFl}}O#isF;FI_+yaXg<HXO;P!*sxfWvX)^~+>AB!88_VVATCq46t~5h2MCKCa&3`#$NL_4iy8RFYp!IpO#fN>Y(^Vb%2dKe(p<wrgL+W30WqN#nq3?S@N%eDuZAMuE|j^^Ac>zZ>SVS1utqYz3|N8TfjP85!vyJ&>XQMaID+#dgfIB2Fv2gxv^vcrzEbRGJN+a4SrX<<rEnCMAv_FKQP>+qrECNE1Dq5p%byKT9f2@MEyG?JP3d|<1Li^NH=0xkQgD`8Y;F?w4apUk21Nl9G7e^<14NCxf33rfc-FK@S;_4Md{8<zy-t*?4>?TVbd@~q`ic!35CW)e-6IW3;?!VsY_=R5g443-p*W>@h%M?xBk-p`Aej89NkDIb^err=Uh!CUJXeI&#^>1hha&aRz8EE2o(uMbl>D*X*(2nG1$!m-Dr$j30D6on6z&-V1|z;ZA?ii6mN*atu8^-o8ptt4Ex9lGbeTBxjUdVB{bVx0FxR+EP@J}Ulxb?w8}hvGZ!LM3iHJyTFncbt>kjC{!(M=yr1y=QNeVP~B}xS5B6oe6?fx>cVqQ!B`)VLH?j~uSvo8-){c)VCtS=qq5Ss>c`>%!FP~~KLt<mbg4e(s&O)t}hfvp0hGQ`RCh@l}HPIwI|9e^Jlh`0IH`UnCX;?rV7k&j|{R!!C^D->dRZO<9_!1A8QqNLu3#k=01)+^6{Rk&<mg-hB}nzR|B^E$5OS53@>N$4*$5!0%ploheEsyppg3}lHCd!x2r^1#;CM(hU*TE$LobGQY>NhM2m#%(=ZkQ*Ev11lw_RBKd8Mxu_w6NH~C)&-^)l+&VR@e`m1RSbk;-95AJf`b|w3H-LW61aiAmPeij@c0Oj0i|DaH+)PLO0ev+@d@WFTnw?G0f0ue`xv)(M`?;^3RVAn#lgbptbvskS3J(jMUDO6LI6RZQ<u@84Ra#FsaKB<MCLWJ4m+of2oq~gn5=;#^eBA<i|(EaDG6nn!}o}XEO03{I7FUC|HA9Kko~TIA?*v9E@)ibM;VZ?-(MxfsS0W@=3qK9Es)KQvA@JH5nfCCRW*l;;wQDtLcIntyQD5J2}3kvqvj@GcQ#HEU{6<?Pt}%>)Q(?WGZqIQ`Ia*&VDhU564J9o2?D=Z@^`X_u2Rx~nDq$=8hD_#&R{T`pWGwP3xYh{huKtg$Gs}^Xq{9Yw275ZU18N2g8%<{Q_exF2$@Z$tQ-pUn`Aem^(3|Py=E%IyC<5~c<Z+5yocUpZ<q&(W}~y_VzyUhzBpqJMSVkDsXMw*-7ky2Sff)ocurAenbP{Kv`V+iUUt>G7{Zdz%%p=UTDUoOQ3XV1!GRZKr#0CNM7ENVDeXw?ZcL~dg%F!(*_Rys<oUj)upoO|vQWOkW@TqB(>MI_%N0T`_PDWU@sndfMc_GS0}bJ9v^Mk7DU>Z^j*z}bM}P>G_p-<fux)*hsadxksR6uxvFu;U7gpaLVllR(jCi6x!9sDXu|zyp?n}9&Ogz*ZDw3vg4R_FCOyUjDniiUhpPqb+cxwnqq~Q8;<^H*16|=0cyCB7TY(vGlAHMM4e$pg1=X4{dugjyS3ON+6^$g<R&+lx#Y_nzet$cIa&H13*sdNpR13XYuIKmHvB5MqtG`2cSWx6l{c<GT$%O6QvWyj=0fKUvuo`LVD@U+y~-$lORB}f4b&;PYx!<W-UfGI_Catv4Q1kio6iR(1{DYnK^g<&q((*W!d?!Sx9P#gD2`qFR1+>ZXkh&sA2!KNa;=Ru+Ae+5+xXAaUFi~ke)+7oezkd8EYsK6`tnkSi$Lp{6(qxtVG+%>xbRkVj9y?*s8D|pqRuU!xkR;M~$tiL8qdigquphv%OWIJi=pixZiS^XJuh-49;Hh_?m!*)=|E?<wCP?qlW!Ebm(7G*EyT#Q(4MPeyn(}i%ltXyLza!*kF#0-@)Nz@0id})I5>-u`1X@TneTJKuZICHE)SM)B1!Zq>6v|Snbwd(>XLK)ryIr}k+XfS`T<3jiKuISaD3VRR_@hST8;XJ}YA@(oeuhhxTQ#hlzke6+yCrn*k08HsdI37b}Mc#lzE>9ibPhaO7pPuS)ia<v;7qBwUvN}+0S)}f#tWh`!5$BNDl%kg%vel&vw=Yl~9PhwVJOSE=75~D+=OPsWJ8i!Kpu(X<_p3J$gb#Rqz#KsO%p~dY8)<|S6|hQ$>j5`lR6I7?xurkr*FQ^%)`PzCmKG)P`@${#76|9}@dmcTMow;1b3fAm>y=b6kxn`jL4}b8^d)-p3YK`A4Xir(+g0pq2}g_OA9S+`O<MMRKX&+{Q7*z5HKDl9qk6~nEN$+vgxz69^N8VJ@57b^=9Xt8?u}MH$|t4FNm>A0+QLSW2jS!ki7TQhamo!g7D2xK3O@MUUy~9VtdOD;@uP+#ZCAtft~_4+)(E%7Br61AngaSmYljrV#IGe5nwZizh~>cRd;$_Dx&{St(pwK)CZ~+DxWmVh)_?X{n$i%-$VPab$^<^Ao$#l}_NXw@0$hOh|M}^JR@JaecaEiJI`KbG4j8TzWf>VULJAX*4`-Q_2W_p}{dnSCpE9itQc^$<>#ic_{Dy}FB1bBXwIg~e!VX@4Ei-Z(1fqE-3iaUx9ZBY`do^a||E2y$HEv}MT69L3A5Sc)0s6?rQ77QSlU>jV=|c#<Dk`g1{YY9Dxm!@rF{xv7{nx_9!ew}eq|PK(x+xO}y?Ww9e)}SLrhwZqV-ZCZZ~S=(VeONU_I)d|(4e;AhvjEgaUWV7ds-T#o>S0Rg|oT<j0*d3j;NCGCRrHkcOroE*qA!nrL~lvJR4=cy&?I+QJsh``XMfK3Rsk&q6m)$Pn0{(2k5|4SC%)*kr01GI<$|p$EEwi^6R{fq@)sC?DdG;8Kql@kjs;jIzhGIy^V%+O^{lzg9yVI5mLVP>8-WcEsKZTQQQ@pVLFO`n>@d#l&m7Avstfaiduc@QO4I3HqqsNO#IrAAD&0=Ul<o)t;Ercn6vANUt0ckodT&)d}U*zQ1+3E@y`7)`pJ(9yOW`iMc|KRaL$Kw`YNX2z?rT9aC6069?lD_ajsr74u&aEu(Dy>KKJp2V%H;EwqRylQZvdi#?4IjrXYf_M~ruwuPAj^`q*cPV)*R6Di8J9$2FZwxtcTG!Iz-(0Rxh13=!-bgGh-&5Y$HPTIvBPLyr;nyP=YM_JA)IVXqx|u*EOfVS8qOj7U{clU!sF8u9XZWG}=stHh*IC3WXeWLs6CLr!6a+Kb7sT2#et))f2^tat{+6iXwK?T97bSbOn%7V_^W9!u1Sy5_^DkdBN;li^SIGnrZno>FFsI@*-RvYE#+pn%HEzyd0Utd%mQ&M}m&ownwGvUOXMJnI&D?+?1&VKe<^(@NY6weJ;^JWnG=TnU!I)2d3b$R5lUEPs@FXh&|G%*(w^{DMJ&XW0;xfX9h6s_WN|-m8>q?T?yKWzq;sj;BwC2kR~`7T?N$hv(G%c}nNTI6ehSj+D#zb%%ZqSn~h4t%9W7>GH>g{051H9|;_a@eKlZkL^Mt_=xRs2GH>2xR&Pan~4<M4e&KwAAXJ>@G*z=!Rp9_&kg5si>ny<h$O2*-9!7c`ad^FCDbeqLE^m+%c5lRZk*8iB)82&gE>}p2*co4^S{Blh0w2X@Z#N+-V>)6Td!7u;$Yd76(f!$`il@aLl)xC#Dh7YCbv)kRZJj4k;hP+qbAt6^J?=~YSJyG0_WJk5S#j`yCG*~cJB>N{xF(zfqg;?PDudUKGT?TEd5J}V-jA!j$Ou?MtuOD3AyfcLqm?Q7arjE>LD{0c1A!hWYJ0_vUiI(_56^L*+ulV_kW_=r0$Zn$ct-UvT2a*#2jcHeXNleZSfFK6q9Yu0EMo6=+zA3vc_z;$)}#gnQ^7N_*B}U38`*^12O(2TmB-%!r=cnK%r=Ya3BRJ_}_S6`F&nXXsD|Ct%^_(eMV*6p^~3g!!8&U%<QftJp%<b2SW7Cx{i7Hc<bYtj4m@5^Z>`YmPWfC`gI?M8+zk&Qn6gP(!e+d(s5iQ){IyfL12k*R++%|0gw*&{WmhP-HBRHlI(~`a9l6+o}4ujrk(C?4zqvRK-mT>&)QBS|M9oOwp<8OYc^Be`n;VO^)E+iog&6m@fw$50eq4z@i6XzI&eOM=4qZ<#9P$NTQXc!?#}`dG6-cZ#o&$sQ!vK6dqaI=vfRb(j#Eq;iYA9Z*k()|go-kOLAFLH!m}jfrB(@E6jg4b0C<{br=f{}!qAZN#J@TRLC^cI-GDMk2O*!X-Gy(eiZW!nDxDAIhc~?xt*te&5lP)1CkuEIHtKouaq9QYW5z@3<J6B>ScVmAm*mGdnwSCbD42YDbZoJ;rH~4P99^8eGPI0HJDyc+&^2um^+jX(PdG~jFMk^0!!K5er=X+OQ2Rm}OgbWB*X>3mSiN<ZII+k`9m?=Bw17?n$Z-9X%K@By{R_FjtWam9lk$a%F&+F|Ya%4QS^W@pX@XtP5F$Cz7o>&F!{m^B_7%cZt;pfx(*U;#W(4Al&%0jvRjrbF-lTGZCdHDLb>g<}$tvUT$)NJ%IQN#$V}sM!Y;88_1*U(e=pQ;>6}@tK>4dbGPG;01do{ACq1T6cF-9wM*aUE}8cji&9KE%{nIfi9n8H_U6`Y1^fdu9+7L3NiO$QjE*9AYwsx}FxpD#5f3C5#O^+pb%DchIaMNZdJp`I4>0{3n*T_Pxepa9ms|EBJXEQcM=&i8(8#KfH0UVqa?$1hM(#0{Gi%JAc!L4Tilg>d0KpooiJGl5U4*_bGk%M^>?OQG27S2QCsnm6kp(M+K1RiepLHcaGhq)qaHXu-)NToc7uELLf@&H_$zO!BcHT_n&V4dC&ZYCZ5p0oH+KtekKUfbD?L;lQN!FzWip9}`LIDw|KQn9wV(nQ=uac_d*@E`<{zYk^!-Ajaj0y!s{PBEVZw@^QeT>e!0$!Dtu97~`fa(t*9nTZCW-+YQ}ra0lG6FsaAjGbQ|m0wXac`Ie)^ZMqs<#m>C`Zw$HLB6)6A+Pts0T28>A5n3>lbO+VX%%-gF!@C!^t0DCH0Ces|em{>ra3wPb$%bk_?48+fd)6;oBcBT%>LMo^8!S)+9ogRKD2aFKqL8?l_{fz)1Y#LDmoc5LIic?w+4GpN{2t0!K?nlezqHMh{nm!i;mKnu?O*P^W4<tN7n)T;+6Kncl^>hhKwP4tH`U(^)W{>H-yRQ$<><8CTR}*sQ%FE83wI)#qsiReW%1pK<k@}T!3B8a=oEsG36)jfg0T>Ne6X6qgp54$H=5l)Gy+Ztz~_am&x@C<ty9-bKHe8Fwm`w!Jh4><F07chPn+ZchD=bwc>3LbBEvoULg;@A{L)uzJv~HExO#v$Xi+GH8rX)*(lfw(?Hl5q+uWOcqGfoUk_cCk%V`_qciag3y9m0T<1MNEvJUFZ3MdNUy1^1l;S+-)a@Y@%ItH<HJS+;aUx+Og1SW|NfTIXy6bMVtJ?B<{g2t|EQ-G-QTQ(#);VPi~NO$?UUiMV{zz?b}j_26Kq{01Bw2hIVZI*3;CnqmxnL9Js864jSnhvRUl53rtHe14z-VV246`a+DbYzDBT<nC1n2D;jc?~C|Kc~AecHF7$$|3T?EWJV**!3O-ie>fC$;t$=Dk}>KC<$39O%rO!aJi_?#&Q4=CzvmRB%?bN`(0aW4R=d}qM|jZSHFyq4npEQf8w&y;g>{IZ${9rK>mtv)4Pb%S)X3Y5#7%PIa3wY#B}G{@sHT&_jsnz#L3KJZ?ha_HFN`uuG5__mN3wOe^dQ`h6>EBN@!mlX1#kvBfz6ckNG~KBfT5}lU%j?WmZ_9+S1C2Bi#e+-ntP~N<>kViaa$rLz~wa`%iNOk0byKR2cda3|wum(APh?L%smL=;Dtpi>;|MxFpkt4yB96Urqd}2E?WDo1l$BEaC0SrL$N}uvPQ-QIT;HPqO~xZ6LZzu?!ZIG0|{4n#d4L5@>ZYz#yf}Ia}3EN3L#Vga*G6<?J9?u1fui!8-n*mKFTrY#x83s5}i;!?dcv{1xTVV!YZ*OQ<&RRwf3%3%I6*NP4W4$>=oYF}1p(7@z{*0FkcoeDT8!b|d$)&u4LA0r#tQi^zJ#y*;Cq{X)-$fzE$SRBw(nek~8^f}-krvJ@pkU`qeil@DNF6Ghlbl?<yU`XGYEnj2eriAr5(5j?u$CtsZFSC2K&ng;5$Es|;}Wo>z)HAMQs-`Um-y7Wd5??5Bowd2Kdf!dEE+8%PPwCs@UjZb!=l*U{T7M`n9U>2+;I25ZuiO4Z~w;p>yK4Wg33yxjDdQqek3i&fXq>JmGW#iHZZo6kY7Xp%9bmC;HQ5l%SV=G9HnLoM$P2~8&VY?!zcs(?C^s+DI_A&8V4o4I0LUb4JxBm~ePHr396|Ju{ew1`{hsQM|jb8s5FH4F7@+5F}Lft3e02BJNSENV9j^j?m3MqmeL?_4G^i~K;c4jQB75><HuzAqkJ3Dv4%YXw_@k#4!aAMscHgIt;dZ4ckD<V9^a|F15q~W@LCvX7!9ONkK`nMgwxxXrfi6&=Uil^oGvf=!9bcX&e{VbnQKD|2gxFLwu)Apx<?E(fkp*e1NsMrz08!cTgYo4}5Ah?OMGt|g|-5Wg7mgf07`8v3P2V=GtQ!3+HTL6kdbp4nudl@560TrTqTE)_PPUdgUCbx^P@A#oL?XW+C197|=+&Z#ltMl94k_O6YYJ`jC)l8-<ZUkD>AdKY@32SIWvXsx7i>#$G*AUXIRS1+VQfrZ4fDUhEQ$ExKr~a)xO;itgqrPhU)Pv<MJ(*Jv0|?cp>^aaqKIV4YDy-d7nZC963PeJDP><PCxeTJn<VQ?MqtYcK=>d(ENL^tQ%OG}bk`GU@%N<6~-2HgCduBINu5FquzQZK7!LeT`kLEV!h@}mMg_g}6gbj<Wp=Er(FP%2!nAnHvA<j%(7g#_S{}g3or?D_Yw1Pj2Kpf`Dd>x9^R=tQ;7cR5RMSN)hYs90a`Ng@WM)N?vjP7-MnA<odTcH?H>EVI@r@CdNs=gel2T<TYdor{hffJS_u)tN6P*VIaKERcmABj~=WXOO#ctu9BdEt+#+Vge%u#utf#}se~JhxAzH-Jkh3=vo%5c&M^1XUFNJ*-rSpy*+^WCXZ<3^ZQ!S2M+#f~fo_8g-g~Y@Py;G<HtLN~MYAe_5gKi@Nv_ny^mb!Q+{nupu5g<3BftTq@+zdczb@U2KJXE|vZX*gDr0+mV#og9aj)e0rbWgP%`L*Nl<1FMyhThOf!aC{M&)G+8mR;6*a4V1ZcO=!WPSku{u6-^__py51`4pQ`7v_Ja$_eUD>ySv9}iRnqIc6`ijI8EsaCIq~~B1ftVB4z*%rHr<xMQ+l-4ocnb?_8LzcCL^jzX|K6-XB1s$PgqenK4LSwEwspv&+2#K#35daLZ^uAq^>D!6j2p9)XLq8U4ezv7U-cbH34Apvd0YI#r^NHeEp(>xMp`BHp$VH=yT7m;jFZJsZ6XTf|rF3PX5m$xSV>7a03>bnLR96>?N4@9q*}GjXGRbqkGs<!nv*@w6VG+(NVv6M6m?MCJ8oHWA!|=TA0Ha;;QTt?WLIw7=po6h92C{1{5)RQW31nlF4|x^3L5P-8hj^Qu;AO#`rt@>ci%EjpjJ`E3_kwTd8<i=S*G~^SSLj8W`oN>qHCXvMR~M`JV|g?e^J@tXEpba;LfR&?Gh(XDzI>TZBx>r+=%jKxB)-sDLj*1Q66=uk_v0s!A$4sMX1zRego#s7l8bG)jtikbv?W=|)1CYH#VwQ-;JyMTcjD_u81g`L6m%Rg~8d#TqF>w^$au7qh8bqlO%UjVK!=0jbgTavXt53L@QnEfBzFbw^c<>HCazHDmYPl4X)iG;`SENI(t<%|L<al7@iw>-qYv|5ff)xvoqW)Y_;K7Cr3=6?Bq|ivh{OxvcAOP6)z${nTMS;F(NK61Hh*OFe>vP?z)(cDuRy-hJddBE%?;TUv}*<lnqdd4bIXXdEy5eG(cZGRQ!Oj1`MeqkOX)xRKii)l@l9@2Q!U0AF;s+|s+T6aDZ9jMen5Wg2|hdIx@luR|Uj9|As5{ORmfMK3jmm8h5za|V`61wAKJFbg{|oeHVM(K2izo^oc_L1``}>mIXx>#2%~;1KeZxGX{NtqDILR~xe-_FEu=`6RwPm++;+3&mV}xnv#aHMn3E<pbdDt?}l}lGRLhGO&97pWasKR|*;dJI^RFn|9lg<U;RGCJp#vmuTb&ryu+Al)@E410&a2xAPSJy6gqV9mWqWq4}h5DOSiy-Y_Ce1+#5|D_m{lyFxu2%kTykv5SJCTo2$!8>uJkMpeyGks&72Yl8@{-$?DIFA{{Kt5rly=?3-|mKlF$t_A#xg<afzG=jy6LR9z&H<)@(R!I#M!F^H0IA!EBe4HQw@)=Y3-t85#@oE4bb^xkwTB#8)4e+4|2|zM5ORc$)O4tVUs1vf?)$S6Ognb1ch8SS{t41*|1MRBL{Ge9>Xu#+QBcUVxMkQ6txIjb55u0k}0Cy0$oj`?A4z$7Ok*ISX2N-_zg5rA4<d3bdQ@c&U)_lQ?=Bv3X;c6hY{#ChkO@UrNLpw7&pgr{)?>+9^T#o<Pz5Z{@K3Pn1-z|>kUXUaDQ=r2I8If$P9m3y7<XHRzw^?ePg^QJFefuS9oP3=>;*(HyNVD<!`mqs9tHo$k);op@9es~agRL95s@%KzcOhoe3cZ(c>ka#J5bv16O3Q$2VXCV1+@ht!c8EqZ#;^HKaC6EwjaWY2G|<zMw23YPY)xK8oZ^9>IpN*(k-KYzHN1EtE{fRoqoS}v7|wTzC*GwoA|DAQ!OB3HB+fwN1`QFG9>W}mmnZJuDIm~XH*SRG`rd|Mk-DSNefC$l*zT0>T5OSGjzlV`Lo;;unbXFrbt^$|EWaC0g&nE<%rnl!D3XIL$o3gvdv*hV{iEl8&6(lQ#erS0-k?DSmG4|McLxzl5?$HoOBY%RHE9(IDiPdFA=*sjlQ}A)OjzywRlwEB8s)^*O46h$RGPGv$7~DH^}7{|h8egZ<YMH;AxfDqQz*ilNPav=xo?+4jb1%_|J=&FSVR-1oYpRN^5SuMQ;pABj|ceM?Fg{nzJ>y<Oig=B`sr6ydTLq@5|3g)@;6f(bGHRh8!G`a(VaUZR37=_hsMCg7YCGr-^0NJd<w)7Z4NLF!+wIU>NwPY$vO>4o+KBhU^sxbJ)(xE#KRH&E_awZj?SJb_2o<n;=iq9gNSf9<RouXkPT|gCX4`#iHx@b7jnX>L~0B>#Zmo=lKA!7ibtm4Osu4QcmUV!6BR6u(SIM*Sg-8P$1J<3Y@{(`zEg4Re19(vY5e-`D<1(&u-G$oQoRJ%yf`>awYck~+XIrM7=MNN3ExMV94#qq_hEF;i}brB@2NCJU2+h{lXAe+no+wWBH6)fti?&;t;)bS)RU6V3A+%CW<J`LXpfC-t%RuNnt(;Jx4b@hg^00&p&a53S$foX61a?pS4h{~z<s<%FOvxM7qG_{mPXRcsdjrI0B^5ar{Qzn;l{E*nE%dN5bq?-Bv7?UPW;}f@PdL%9G><xj-=q~z=lw0;dSDULcm?8RyQyFVrj*@s$<|toXF6mWvB9)u8vGik7?Ako6d+eMt|$n+ConvfVK;6x9~3g@D_X-o_P9B8ay47I`3hap~}yT_1}Mh80k2CFx!RBKeFULHgF2J-q&4*bW#Bc$mzYm6XtcKGazpIaz)z6Aq1a?CixJKx6w5UWImV~Z;dZWrB^@W0t`A0+t0RRRhbSp23P!(iE>L;yabm=8RFVZ2oQZ=C<I&nC?as&EaYOAs@x?PX}U~lLSUKDsA-QR&sP6QZ4?wcIjq+-M6iJnlSx5@-QZ%5gt|Fc?3~?CaHD6in|IX1&{iwyuggiV*}JTvz{2|GAZRnpi{t|73$&r5$OE&m!;cmg6bTEN-xIp5VFZ*dZuF6dybhRT)F>>c6rn)#X9tDgq5#L3u|RR?w=v*oVYHHw4HP;)$p{l@H@pOFer%T6V_TqhokfUHW~vXfFte%w_h=Qn2EF)JVD&iS53tmvI@T%Z<yqEDs6B``xf8iW-FYX71QV+ZLw#4R)=Om==7SY}d2iAp7UX;vZ~_pgWZ;D4ss0lKm<l5ecMEY)npt!cc=;xminmGuVw)Jj)5;GlV{>^?{<>9G(d&g0{6u4ifKQgIN*NB|D&C_i7AqGgohtF47m_I-nLD+3_b_0ahjmUwwfn`~x`b(V>%l^D*s_Loka*#O#MVKnmYv7e)#=DNbLCwE`28r#St5z9>HnR8t%)#-oMj97VwbuMC_cE4B&As?bhf)n1(Zhcf?Sj>xMc1cmV~@y3LC+V8Y-8N-%O%FJ{z{4Va;ITWQA`428uUg3Sz?70MWKt?kgaSr8ZcVU|r*>rWspI*ac-@fY=a=9<>pY2HT)teqkdGJW-#;VN$e`C@ql){A4{cy+r~qXh=T-ssUDtW7hr>%ak~O3S8B?s07&)ZfQLP2Cw)5fZKNd9Q(okea0KTLoalqtGSaXkLa+j8LsH!l@e^VD^jD8Uty<BY0Qkc1H{Hq<=7a?nfKGfO2$S}w7CEi>i|`CrR?pbiN{kJMCQr0v4W%{o^Y%Qyu001Di*c8=vU_G$F6T;nM1wTOAu3Lk?HSZ<_WkKtyfX5fG+$(JOZpZvfZT`hwn>6_#ze7cD-Ee{U8;xReun|W}|Ue1ya?zy-L^nwfq%TBdHjuhup6?Ns$VzZ0t4|zuNDJg9l%-o7D5`{<6po4nHDTO7K$YGxD}daE27qX`=)Si(;D8KPr+%nLMqJBKHSNa$PI)YDl+Zhak%DI*0c5gD+;P*$C0C8_~J*H%oV{q?!bBL!9CY0l@>5?12vx6h9idduAcyLn{Iw#CRPWPh8tzR(azDQHCFAf+G;=)=&S05?Y-RKD@YaT%-k88r;8T`D=tGEZBnoHTa!Al<_5kXqUHGc>hsN^o3EJ4sn7=p}>wACxLEwVvu0u?AOr)Qejzh;~wApjS(DLs6FVq4G1}nI-3Oid4x(A*#gM|*@BlC>`44rslr}Cd`(TjZ-<OzANb4q09$GG>?N%k70vr*l}T(=q-5y@(Xx@t2XN8+Ol)ua1`(>{8$<uQPAZi$``y0fgded2n$A<lNcPi|h=PgPm=y0~YZr~oD^5H@KaGN*{JLBP%rd3KzWzv?Z4c=r^#uvK^##K#=;GSy?V{gk?xnrO0!%gvF#!T(g<1k<St)2aPfc2j*aY<~29kJW7vFUdmVqMK5sDr2aoan6L2!!5J#mnp#+6b>L>D36j3vNT!g){#7bU-_tTcS1AM;K#ytMRZPI_lzI{*^KyOagC(;K5vom;JTp#gGz)5eoPk90ERbaGK<q<}N2Jzuai4|1|(^sJi@2I`@B-#)ly)q9nJ266nI|8Y`f=!C~C)jr#D_SFB6nzHrMC|T-baBVpTN?F%=aIb5ERrEg#Z<F0l<2TSY6O1bhrch6yoHjg?a94nMjsCYDqxb?q)9-5|Hq)_2v5C|3sV?phI#j4hxR#2nF7IJfCbl@ErJmj2xhn~T*h=GcMiTPoGjm!HBU7--_T_Z7%yHR{J2-mY#)1y){TV|O=$cRJSopY+EeMdO6UlyPhIb#u1?4a5`8-tfeIuKjNXnFP7j`*vP()OoN{DkNLCe8d6&ui`U(rB8Ov#2)l+S%m#`su#@2P5pkTiaHt+5~P;F4i}=sKu8oC$2RbqyEqq1-A%Kih=3*s%z9_G>s5*;4ZLqtX1<M*^EwFYfhmr*ZzscU(bkS}h34kZLOKz-AcsDi(zV5uG(%l!(tL+0NFWbei1Cw-6cxKr^=jcu`rxWI>JtQF4chBczZgB_L(e^xswh#&Go};X$0P<{FpjL=<L43KXP?<m}q~T{)2FF}t3~_^DseB*Hd+1TI(A`k-i_JLm{JQ0iKvR~F?TJ9t>M3?J1+;QiK|GD#L}hn_RLQ(WUwPt4LnL7>9_H?)jn=FZ{N5?AW&PLP>h2EnW5sL-7Y2->}Wqv+1d=!c!gM)s?-v4sH~?|4*-(7wgWbI$O954I)xQrIG9nHVw0`07NeH;OD0v6$F_@Bs4_YFw)d*3Z}(bTX{Sv9mn~;Q)x)xRE~UQQj%+7o4}43Q@x!s-1wyzc6Jbvx_M@fNBlVG%+3oE3-Z0h7sKTPXsW%I(%4F7LN2Td^MnGm<La<v%T%$2AUc?6YH5TQ2{=`(f%h0G$2bnplp<xmuorA+CRlA;>itQCySj0o8F0AfBL~d*F)(v>h=)5k9+aGf5A4Ac2g0u1Xj%|>DKpOmML@eD4iEiRhktmUtFIjf^T%IgBNj)N!2z55MpV=FkuD*w}7l~b15Po#Ia}$--z&l%s^*}%_57t!TUZC*r>mD{%^eCRR+#3{HTj<fXWI8BPY$g>o^Dev>?#s;u)|MiCvg8z8LCSWycB{z=fe`_1Y=V1J6LgM;2^d*i;d_3IDs{0yL$)a7!d3@KY2~xif`@v5PMTjHGp09T>ttJ7wPV_2WeI8@E=lCmQ4Yv2<g#g0U~nt0D3;GiQw&%1@LBU_xvN>*2VX8EVe5!`aYSFiz6x?eIYysIS+G9)@?{jZ)xw_Yi8!4{O*1)6Sw{rrIjgLg|+>O!`+YFXS!e`6sbDZMU_s!12B?D0&V33mB)ibn(s%0p^aK9lA`WWF_*<-`Cp~si=JsR=fh>6soOV8^fga%4~ID!#vk5>IpqoP)_FZxeDeOFC{VsdVE3M%vvg@(E`ooII;Zf@zSgvoq9@5bxu6v8L(a7A6M1g^$gqSu|TZHnP-=H5FXLHvo{ZpY-ZrkdW$;-z4&LzmuJj@ug#Ct#NE3x9nvBsz+mr_GA$VpoB@c}kab07Fx)W7vnyavllwfihE7V;-qGzMt)u8T9;cj*B-584<vZVnd+tHmM7tK?#DK09^JLoO)`0*fFAy_?r4+ivvKF_S5WwKy#rxgZf6KDOr}|SF8(@WiKrdTGY?-D3JWKJ2@7}XZYWEauxHn!8*ZL+#N&?>sgHfx$+rtQ<7T<|#*HnWCxIk7o$$#g~h=;%~)sQB8eW=UOap!$&d*Ugt&vy?_z^UkQuMGQ!j2ryyQZmp1@SJ67;D6;n8ri2aY6cqXjx~fBFQAr{f!JSCj3^YtR3frgHt;T*dm>(^)sN6zvGC!keQJlQL*d=IXr3P^0x-Ycv8QWWt|?Tvi1shAB4gsjM8Ql76WLp0EY6O0T>vbg>k^@3f4Kqx9Sl<8U6@4WAdzI7HD9JI4Q!|Wn7L3p#^B8$Ru7dgL7$Vg#ogYO;LifK!J|5>@TSx;eKkk5W<OZ>p0}iQ#blvv5!Nxq7VEr8yS&s;)xU&P4&yKD3Q^ytcxu>pc?LDazNNFNXwBa=Zh5=;mnoi3oWHAQ$gz33pvQMs0@8I4jx-d1B$B2;c-}gTz!;Q$1(Oc+_Rf&8$z}wUciY&DQ4S8gVkU#g{>@Xue24=&^cruZrII(VZSjU|zB$6i|3RXImirteg2yBb`c4&)QN2oek>>=S=zs}vQ^n%5*lveAcM=N#U{qQ7l*rsr-_(i8Q1fZGDB-HbFKDd;O9-C_T~E6cpXCjUKq^Qjy*!-Ir8Ev3Ju{KS(zb>kpRQ|&nkt>U_&$Glw*Ib5IA#|TJ>!OT*>3tQ=3q1|iHO~d%EOfpRj)hv+)jZJv|j-LOqKi8wx31KC*I-OM^1SuzAu8VHyPN}ws~+lZ`R-Jc&O{7IP(veJBuwd6bukh*<IbAvY|nrf!f)PTsUDT!Goq;6kumEN)0&*q&mwC@zpSj2d!9o5WUOk*OC)+Hy`g~BDnF@i%anQZok`#fO^gVx%aeAQEtg^cyWlB7q-n4uI`BM$r&kXR;-3jNGRsrxMF%6hWrOY*>@&a?wn>SmZhx<3t6%T>yPTh=#T~wI+G&y>z(Yv*N`53%`Odc7Ei;671O|ixP`$UJOiO5{bQB}F4k+4hD)>2>0%eoJO+Oux_OvtGVchg+280c`-y4SN~B=9s|-u&K<rE=`a`G3BK1~(EOJqJWDJ1i3`vGAsOSzhTo^+7AZZ3-SJJr>OKeSzkx8mlnemyEpilDw%&C=&YQ6w#&wxEZ+k$No<Ad)f$Jw<<WRH~f&V3C^;AnoizQ&J!&JNl85yR4{VL|z>bS1l5Ud0CEnw}1D+xSt*uE3y-IRJP!7^Wm&18lHB3FRKH1I(35JEHLUt=U^UE8EFt(B8<u1AhuxSZ&;sYqF0#%=loy|6O0kfcO$Ojji`uK5rnv<u5q^dd2w&dxGILIW`O-i-X)Oc)+#s7CK<p*c(Q!d`wh9I?8$^iLYHk=Rz6t72)7W__gFp!;n&TUE#XYPzwd#vOwpf&X7Q$WswCPb}$?*__RGJuF$an;h9#?D_UBz-UiuTT`{QUa+1Xu)KxG&27eYa$&dA@d5|oQS_fom10F(nn6<Nl&7d-IrGa^aT-t830#qh_{pSu&rzQPSY33E>-gl(ki<U0`^o%Wzi^o???D^<~f{<<v@a9qv%`<ukE*p7ZL@Z`u5vCJDUa8>wl^Io?`3h;IJLn(__|q;aEp_IK&b;_3OUx1U74l3fOZN@CTMH0hU<H%v$nc0|Kxr1X7Esrb5yM6LZ^(QoDE3gp9Ao$iQjL}bPL;zRCh=Ax(E>Y7H|UcqP+k6<us(;*-<Ygoh`aQqBOe)9zF9T|t1&2L^yPG#MmbY=ff*Do7hZ;n9b_Y2%{&gqU2$`kz$ahi5Lk};8ieG~l0Z)nszE$30<h(vt&$y$b9{jsv)CEbjZ|n-x^V=ZAe)CY%h{N3>6=C9ktUxBUBJI7L=I2oRTTO1h#(GD6p!7&E~}|`aXn`^S^oiF8S~W-DyCUbV}JMp&@IC4`#us0rB<mtLAmuFE-fdk|0x#+kAq4^%LG-`R8pmrb_C!b%<A8BqGh<A^_ltxz@~2*BYv(Mgl9LNR~2?wEfCE=I28nvHGpi<g9dO9xNtN1nQ>_38J_;Qs<Ruo?%G0|iT%wg9fXr5FEI7I#_r$JfCr|;-69^HAm9=vSb&<O*l}o9QhTnJZ2sV4BQ^~`FcKUNq|ULB)J|rC;&v)L62X0!Lo|Qb6`8d1k45Icq70=2G8tRY4>b}?GdKxRa)Pv(Pr1n~&I?js0G@|d^nqJ7;}Exg!F)}&<OR{wZLJmo38DP|+b8)CbT|lcKvGr{2%vwT%iO2(AD0d;<TqzLV|)F9X6!&b7I~C;Z<+Nf)8o>7zfW|v@EC5uF@$QHehy;(`6`y&*ex`ur!e#Gs3YMPqovI=zB$eDxSU?vG3=s2N5@-clyl6*YhTyQZR<mu<13$%(p@x!{~l-w+9~&uQ<=dm{`ApR4dF{s&fPlC0bqh0-#-pvYks$)d^zFz-2Z#aO`SO-+L8FtZI6QbI_Qp1a4&<jT)KDHRnd*~?q23`EH2Ta<l2}XxVf__^VH7(k%O&_2&V9%kj0H%-T*YV*6A&yhMfS&hiawROac^S52__i$?6<=eL#T2!+cK|a$#F7nEAjI!nkmqC^#Bcm9s}8$%3i)%V#nV+?|V4wtAMRW)yndJP?73+=Q7F?4&^9JCM1i^9UBzSLkXYA-TMKc<31lEDvJP3*}K30YMxJTJBI@ne|cGX~Kok(?3FBT9jQDa!2!@dK|3O@pUQ@ggsRx{=2qvLln7)!hh+C(OnQtO~+FX8nLQ6nHOxDL&Y!zF#mZ~=qrg`;C^oklc=m`plj3X1~3U*-KI8H4#&&H)PD+)S2k(GoXs4&&qU<YmM_Oxqh><y%%JjJF*O{mZB{syHHx<aVWMq*Ls=?t5_8?bVVog0@wm^jVJSy*+d+!F%)DZS4@W(E^Xx8eR`RKd*npL7g(hn};!y*~5Agr=+nZ8!DP1H&oP54!FRD96Im!bD!suq0c7rPQUf3wYc;r^ii<P&IE^8UKJhyEB>LWj4U?-#2<XJFq-mX+nUxbZvcLF(Xe;^_`w`yW|2#C)d;^QUWZ%e#b7VG7Bb%#|QiGIh4Yj<j6t}3?YseNIe#u2ZByX`#PWXj8h05BxNek8%N9$32-Hy5%H4uQ><s|SzRvFa2A(gi4ZQ?zTokbw4g`ftAsG=5(}DTXbR*_?Ra>9VkNe&9lH86Ct~!y0AFkZ)1*5BDa^vJPKX%|6l4$~3UTSd0s6x^*RgI5R19B7yo%pDHLBUeV;G=)Z^5KN_P$-3$Cf^W88&<o>l=G<7m;d)Y`KY6TT8Fx^3k=gcAvK7lm3P+MG15<a?kkOT_@!=R=GdrToNH}y72afqIXl3U{K|D6QOt4Wy4(@gU4F=tGRjK&9JZm^6OdsiRrmXX|MprYq#-fc#CO&MSwM?SG7Km@%hq{c~?g{Bm0juA^;a37};7~yKbs=1?W=%!J}Y{>%#exJ*jQVXt6^3|O^0RqKvbe0?)%f&klLevk-++hxmKMe%5u_I2u!YUG$ZE^C*>G0;WtU@J50jjGnm=$Gy*`bEb!<uMMBA_rxhB`uy$^2XLJck>Bo;rrc%9}gi`(>-je*^RyyJKerQYfO4TG7$J1M662>yNL{zQKHc&#1n{0r`KYT+<;&9h8PTsa-k#gm^#Y?%Hv@Jp}wB;BS9()Zvr!Fc`Iw;sKp(=-R0Rx&OR$*65flg8=3nS}HJc+ki>NX9O^6>~KGSe2Cr|D(b1vb}`a!q)FtaohC_?WWGhcFu+UUO8`p%P5|4ROY=ss-y=8mOKYq60vp$yl!@IkONAO${%iQw&Bq{jTanW+9Kd5wRqbZzFq=);HODOjDHB8E;^w0#oX`VyW6>i1N!6tcWeyTS#)4o;uuz;rP<!w5`F$>1^7zi}9RIT>z9xms&O1cW8p5aX{V_X?tncN<9x|0nk#~B^vg>_XirOgKpa0*(hnn{Qq+DGG%5fmjMc;$iC3N8<q@XkWW;(Iz)M$XYu#K1hk>4*Y@0B9<OlvLAv&UiK6z2Hyh`h3*@%d~R18Dv<(7;gf&CR{mPx%Dfxx;{h%0m;LjE**ZD?PQn9tS}l(H<PI=OQy5;uA?vMj0t6@;<e{yT%uCnUI`_jFc>!S5;M8dGsT}QB@9&j;Y{eB~qtfQR}ieZGJTEbSBd<O;eZ+4TZqCv&=S1+X1tXL2~&hEJ;-$3rPquBLy-e6UYQI3X&w14uS4Qf!DIyi*JFd(sMWfpsV>Kt_X<;_295^6V;~zivHR1KVgBGoJLjTD1#B(b*8ZqNIy0JC^aIW1pNfju}@#DqRzl50sqVii#dV~YyRBYOd&>)OnJy7l(HMsc41%yjx%A9+9?x{yp&<eOtEUK2o&xBAOtJCzUxDr;#p(6S8?`)G9ho2JqiVtp<q}y90#o{U-_eqY^JzS338O%vjEdrlT3i0mMld4XYiP@6eCgpKQ8Gnc}2P~k^{D7nl+Iddd~O_S7V-#haB(6?UP`(sPxTP9LbOcdBY=9hT@|Sp(G@*^6=-mNy*Yruu{^N;{hSdm<2|qn}*$?V@nMh*rXl#U*gV*sJaJ&;gX&o(UO}_tW28|oMB*+H4zd;0amR*#6(orfj3oaz6Ys-9Z+SnH?YF3wrh^2{nc_!tDB2dwU217l<sUFC)Lf86OXW<>(?CCBLVq~c56+9^=Su(G`UC+-ZWvR`Mw8)8rQRcm5eR|z!FJsFRN=dx>^cM<yRzi`ijxcl!;(5M&lLWHWO6DcgNI>*Hurqjz2`&E7zgcR6&+?@UGg?#`xAo5IMuVBxDejfdCo3vmHUzCO&kbI%IV<DqI^Z?lLU%&_d@_1fG-dkqxq>eF3`oOGmf0L>`Rg1~3D|+_mbXr70H<mYOOw4#>BI(m>++r7e^Uaseu}W5&Wzy0rci2r5P&M5s#@!bp5-BBrWOr4>U`mZ*2NuY4n$V3t;`jIHe3t;NweEkv7rc`_QlRDNDTb^WlG-Kl!>W2Rf&aQmUxejFI$xX=;&*lhfSnmCkMnCFIzT;@IHO9Re3C4Qt(S09P6PLTzJX*)W-E7S|~RJhelW|jd+pxms)gM7DTFIeAh+tKHYxo9&o&OWigyM1~xVyi&8#}QuR^xSP6ER|1PBSDp)9$9HAk@A<tzK%pJfw3dd2vn8y1*I#h=<Dvy9H~UeIsL#Ds#6CHw~j(5k_IaRAbJdjQS-hi4z*pbCgsV?ZBBA<5k7@!wZ^=bN4fZM3bR*unMj1qgD3T{d7AT7EObKRC!i-9<G*Ga%72XA=C!Yg+m7bz)T%NA@T0-iI%f~D=X$`$OdKsS(&)dY=u0wF=tuU|R7xhe0jlMk6H!(7ZG{FW1*B3etl7i|UFO{y#HVoitH&tX@;AIIO+=)ocjsVgWDXAT7A#lwm<-tc$8_SXDQ<%C3)^APay?I47h&`Dc{P~}`5mEH#TI!Ej=9}Nj4H!;=m83aN5x=9#eOE?k4AFVg8YB*@<TFh<HralG0PZ`Q`DwsP>3*JJT7B{nO^E%2WiL-)NEKD_N^cPgXbFjxruEOdJ0{|raETO`-XwIzLlS)45QV{47{moh6Cwzj<#Z<Uq9kDr`{)urz-S5_cBPmO3&(+L!c0?Q^p3PN{rm{N;5V&e*({>r8NCwkvh&lnmP@yw#LQ$aHr?h9gdB7-JnHL8-d$u1vwr&+iu<hdK*)n-;ma^d+?fta`fQ^L20tNpwI4=t59aWjCXeDt%I%>oxXwS?_Z^$=|Rt<FSSn#j3CW*7z_Gepfbji-20L-&~KnRnAn;R?gFN*>5?Bzw@rDelPv=Mj$b<*EOx#PzQLBIg?%&K`~^px;Ae)P`Ibaqp6hDWAXbV!%L<3-6}1$B*zf>E1dk>Rq@^tg?$$%7qIRlvA1=lf1=!dw^?GptGFHO6rgLdkz%$}S59IPLeb7eC^L)^G)(sc8T9VL@4)E9|T9ZEupuKRYQVl`=l)=rBY66GFn<M}j#u0im!a>ZC9=-;_;v}p2n3wA=)xbH{HF(r(Qut-&%+fNnmugCNV~Iy;->Lz86V=6w+7{&XLgRLlHd~XBX>kkh>D!UT664th{ZqbbfM8vS7)s-8v_7;<e@0`A2EQBy_KdFVHo9&)cZTUS>*DuYx8SSFikB`~G{{Q_<?8L}2(zt#bh_BM9o}~LFd*ukuCCLA9o`dRt}>F>ZFR|>xelYo@oYB)5!Vy{lc*P9dl`YLB{qC>d{?0Fp?2rIe6VJS#Zz$GG_hf}b=NsVQq1*$>{c8<l8pPz*^Y20LoM_mNXy!NhiL)Q{#OK^eI;><(k6Vb>@_B4?f04aZGC2yK+S^+jWKLL`}swhKd|}8fW)f9AkNPW)%1k#MEpBoNskw2qaqA)(CkMvtCrW`0Qc9!5IYmi;M+d2C^hui!caZU)~iRh#Dtx0b%eQQxA2ye!t>m%^H&}(!!lXYY*>$1?>d%GF?Fc3JOhZ55n?P4=V?(up|4mlNxNn}v~gEj`uvzWLZb@dIEh(?mU@<Hyu-@S!&R1=j0PnyPOkol?!HUew^dx`C)M+V)D(DT^+M|;pBZI7Isp~bckck$;5MYVoIWn3mnqrK2rSIXchq?Ufa4jN<u3sqIvEW`Nwqm=CsD9<+q@!}2u@Je1(iwL<R*zVS7mGPIutbw%vdR}aKJ1!K?i?az*u}W55>V_<afhCymrew7|V&z&1{RWz8;fa-^KxL(KZ!3M$7qr3~&ylLurvN<Y*_aQ7IZK(QfQD8W)rX%y#>~nF`D0p&A=HjEs$$_T!Ux$q!A|IW1myO#3vdc#)TO_#Ekq@7W@AH_M8xJu|lUgN@(<W&4K>`*$Ud4>Ve9S|#2Y?tK8yxawe!4|bT2H4g@C$!h(^?`qHp&@rYp^<D*_x|8%iKfV;sTFiYC3s#?XOe5ZIww1mFaq=P%tEgKX-uc4r|8%dHJ(et16k6FRw0b=la~zYn_Gw3A)^-K*euF=vtVj;FN<CArt7${R`gKsPsw5Fi17D`m2lRzSc?T}3s?9M{*?|2pVOgXDhUsb+A-GaeY1m|95HTLBWMR1<uO%YJ8G(q{guB7JW8catN5Pp+a*#v{ei>P%U^b$_&&~|*&aQ#wl+W%5G!)sPHCf6I{OdKh=q4U1-mo_9yd`4+2;A$mnc#%3ck1BOwbj7ItuT>G8Ken?j>uJSrvG@?4#KbntA|xe<GiKCOL|3}rFnm>O<<0zx@Va!kp%ht*@58_NVw}Ql5)H^If#G9FXB2LAe=ncgIaLo;+HRmQQE+Vq1fGY)fAH!Y{@O=%USndmI7!d<zl+*`1Xc;$)t^yfLX7FBxS9d>>qBw*kQ4#uM9tbRt}ISk!VGv`e`I8r-b#>xTzn?0M9!qd4997um9H`V}fibGB$E#-AeR4U9j(TBjv8%J&p=Z2-qB%1z$o}=w%3Y0X~u>MeIPvmy8^NW;TJ6YuRZon%E?1w-%8fJl+fY6tdSYKkYlozcL5P5{e)p`(w=cM~L8fsiaNi4xF2XUGvj7i^l>;H%Mo8a`vQuJa_9VjSJM1K`a|32Kk_>B-}8`)wUEiS>6Ptg=doC-SZd}RpEj`Q%r&%z$GgoK(z5s%|2~o-PZ6_ixWm%J(R{0*?PbTaMlzs95?&RD<^qR4d|6X1n3R!tAKw&u!R|7@27@2i_fwi+ZlVRBoON9#tgT)>wIb_q2ZdbPGVkd>z$f#P`FLjZeywixgzjo{h=F=-b|g&6xt)3t6M6ul34m4E}Qs(a?_y?v`+!IO<O2qYLzQmHle=--qjQ7<i1;NT`0k)cmy0_%~20d>Ia7Hx7-UMkv)-{JnJBi@Q88l{TilyhkLNg<ZVVlr<R^^PH6_a@szZ|N12Wy=}_$>c_^&S9T!WEwIY^2dULBl+4mYSO7mGHK~d1U&fD6`7{egHwn(;=1d_M>f-Y>-+&(Owf5WTuuY)dg74->OlqgN2V8f1d8o|r;b*96Q{{vcAA>k*KPF|jZUN{TV^fEjYBwPaT0%jCWt*Pt1^_3;ax!}BgV}g+1G}D3g0;lNQ3NC@0h^W9{uUYKO03ZM$ti?t7g~-;lk{6pE>!c`+QPjCV^1bj#lY%D*h!ND$oNg~*-kQQYTq>#4cD&x=r^ADp+~z?Xq1e`+mFeLs&8(_t(dXXxm%j;|Ibj?ShznHXVYu37oP$LWDpx;-_4mhi5II=Xy|oFDtpdjpT11uLYtSQ~fi6weT1Ws*7oJ*C6Xc^ywh*(^tT`ulI;bR^3^*UPiAS{Jnk*{)gZ@TTCMXsMy45`{!9-hpVLR8>irS5D_mxlm_AASdMAJ5<;0sGM=8G5e9$A)`E)!Y8h?H?~7VpZj8aU>1Ct1n{e~jxNIZp1t{H)72{*QwFzaARz?cdut@DTJc6GdRJ5p!8rR7P2@!*wDmgHE&>mJ97Yg=|KjT{nMXd*3YjLYll?AkA4q5bLgLAj_L%PSx6UEmkOk4tI_n6Uy$FDTcCxbY|c;chf&c{^!p0`qH9$Js8=PUv=drsSe9A1Dzy<1#Uoum}M>rs*>64U&H=Kr4Ts_aFnqX9q>F58NWY9Fgs~4<qRnhJ%>{q#ox{Fry{ZxVXa~}$QbUMfUFLOd|xM)K>2LL`^H@nbq)^4n0eF?(S$5DEw`c{SB%FMM!)u>qaqz4vOXWE=75|e%~e{@m5;BF_pK1@=QThe@pD8DOtr~Hw$&mt3o)-15sgsyq*8g?NO^?aXabcT{%m?EXewG5A2-)NzcqfXnESxvnkx_GzBeStQHcz5r27~<XkAXhX}9);fd`<Tj8i8bgOX4C%4r<qR)*)m=DfGQtSCnM*30I_8>Z7GhY@6O=mBG~>;{aWQz;A^=<&O9@^X=S-61(!kF@Z`k+$&(n#DknL8Jvlevz*o<g+axc)^z8jI_Ku6gj0E9&NCFyZtg6JJ8HtK#N(2szN@#4&^~-<a_pfjN|+wDPDH!vTHSRMA`c8IS=%wbeoFoDGRIPD`Lmp9i3Hd%NI!Tp<o>>3vaSW%q~(1rJ9xy(jB<^?MT&JK<V7iN4pz81~RSd3%8VqMhcZIhLPA(wUer}ZjFc^48=ae4Py@_XqB$U^Y$dyt~_MiX|oHw;sg4(m?BEhl4?2tUpxX|`p_7M11Q#P*QgDG7EaA%M4f4N87}BWE;<xNb-^RVC^W>Nlgw-Uo`{A4cFUb)k|`6}J2!FaachMaT#bh@2tooP0u2Juqnbia-Da;zR}F5?S7VKu_UTz8Bqabkm5b~22&l7tK%M?{rUs>$3-=-B1;aFEU=9InhVei>m~j;J28!9pBDRWUOeS_9A!g<UOe2O`;5tmDR3mzem=|^7KB)5-6k;4kNLpC|>rjHK&QP)K4+9fJ;v@x(4>KEd_`srP^zS-s0~Iz{pqPsf8DRP+7Z@UdD_%H2X<>zoYP^^MVMePEg9Z%8ow1Yg#4W!U_6abmA!CGH=sr3M8D50&yNyD{rV+zodg?$%)QC~R%ndN^LkaI@RAz<D#^O{#E^ejeQhm8zWL$s)Ok_Pttr-RegQY;Bp&c~0QZFu)>Yywz8=M9psJ=MWkjtB?!&K&D=A<(TrNB4JP!DW?F#~hT!fk9APG^`Vs<W0JEu;)hl<pBV5E<e!FG`y4*zX}V5FaKU3Ay9L<DoYQ4~ZVx3N0TKTM3ZPJbG-%fAn`~pb!Xz*}nwofDphm@GL>PUxp8eGl&j>TK4f0gci~*zC$%l10gdHk!D09T_KU?xgBspe%)gs1REk-E{I(aUUozm7#JrcNR%pIA)2{?+7}m<eT59h#89d=#U0~Pa3OOSJc5iWDCNz@wsxb5s+cYjXmY4*FkdOvCT7+~Cb3Zy@>Ww7sbh1ql^noEZZz7Saw?DJF}8udA(=UE7dDGTvIM@2U8Z3r9GhujQDX5bu^hWfF3zhoW+Kjpc^+fx(Z;SVM7J$EHhp<M3lq^OMjCm~gNDG4C`x(ed{uPS&*pt7((BOqsWf5+jG(f~p-x&Ou&og$y^vCr^5n2IBuAoo9Lw>+w$uE08z6RbL%-*nC$JJwHG)wkR7c%tWO~nZ;<0ry)pVlNw6=#~A(YWP(apK3b7N$CpO1&*Mb638==tbJS;h3RJSrv?lg0|glSG+pD2}33BodLZ7MM!PbSEK}8Jh1^Rf_7IEO9%*)^}NVk1>58PszsFHn**_xs!;rmH1c_$fV-C+*4y4Fk;tbl-;{g*Lgqo2v>PjYIXt4#nwuuXiim?xf^btAi=>?Vc}2!!MUI`&!jFG3CTxE^lg-oux5wFBdj=hqr|n4Slr4y5!yZlkN~NGd<@Xyv8AX8Us7j6__M@IIGfJ&0KiCRbLq5rEJr=LW|$~t1(9KvIjXruGs=ko3ZU@y-R)S*6RU*ntE0}gDajLCGS>F1$EhxmCKNkXO`8af+XzWSgusQ{jNR-dY)1iWUXjU-+Y#%ZCMEeyvdS!m&0cE63_8rh6)?^(&yt(7_?LG(_oYFE5v1sC_p9wP@Ru3N=(A8vr7!G2h3FcK12Zx{%XAsa;D;Krf5y#t_E*b#r=a13%~X7Vf<}Cp^#+$`u<TllE1g3oUdR<Tn3k<Vgc<NZhK9c|V#JGvKpCj(%w;rC?B=bZD>b^mltedlR^p+?Yyu3Kwbm|BD2o8n7@1kJ=GszDK*_|+|GEM)x{09zg>7bVDYWI~ipU8B+(|K=QO^viWzXKb!#>$)!l6`HM9h8@*^f7Jq`riX^320md#^{&$K}y#(U}`=z~;sl#VK`Ly|G&K$xNFy7~#vlG<6Uwa)l)1(%m6<2yS8NW2JDOyd25q{oW*{DineO0nLvG0g9R-1vV5{owlhIHL2;M9~M;*kOSfyu#r43gaYb3uA1+iRH{x%Bt1crHc6Q@O_Co%Z_?aI;fS5G&|lwjXDj6cujzxZ^37m7=V^;c2<~v4Ts7;}t$s>sS1EzbXWu50>(?wxl(?kTCahAE^xLj12_t4DFr6WHoL0M4y{hGz<#RUgC5*Erfz3t{0q|E3P;c%mzSPe+#*1D1xop;`oWMtS*({?*l6w@EPXiv!NZxWozWpubYtE#16jh_h(S;$5FD~SgKklqDQ7YlllBR7~=auxWY+T}OyOIWS1OEAZN>mj}wkc2ap6Iy<AVT2z^3**2md(~pB*)|ZZBvw|nN?_lLL1IiOdOZ)FK<K#6)-`L^*li`!axak0#i_Ex@^4nLa}^ohGuBG$2zu@jg+^`8c;|?Kc87?bVQma(;I1s?b4J?RTbemt*1k`-=ktoIXTfR$dPTbeo8v=AQDkp>Zm?lzIL~oC@0erfke>XydF=EYP7H6fF?HD5pz;1@2LrCHB*=aE(@QzN8moc{6N+?+xPe04L_&Jp?SlW5}uSI*<46csCR#Tt*q4N%@<WIjN5Uw7wQrTK}`LA5f4+Oe<R|7`8jNx^Y8CnlfzrYL$o>~CL%CUQ{Qit_0w4QuTcl89I3~Bm)|&i6s6RsGJu+H`$?AFj&-J~AOjff4|`eA86WkvgJyY+aQ+ZF$@|VnvRgaK2=`^&$cFCZXTyy~BZZ$upb6lq=3u&AYQV{c+pa8@VLNMj|DV#1|G(kxUU}=5`;1E6KHh7$JZ^sdqg>e5widM`ke(^C3J`vqJ|E}J%?$E!UMAw7PAc9vvP<Y5GP%EhQ`i+j4qXTm<k0Xz@2vrYk&kiv^}DZZ&D=EO*u5|^^$B^foS^NsiT8dPG6>_qI4sIbX0km_irPGe+6_ZM@6`k-MrYU4X+)`K)ZaZC$<cFFN~3F@wRgM;t5WIi9U=e6p|>U5+DgzhlhpqLsa=nf^fVuK<+_xb7n;78CrqeERj<E2%vH-@&)z+}P~NQ3GxqNIB)@C7j-s}1?dzMOC_iexS6x_$=N3N)fQOtXl`ZG6O8Z*)umQNH#jMTID4Dd7Rc@C!9Lq@9%7a?#Uo9>Cyfshz9fiQh+nK?uojY66w3M6zts$s%I#+K10)sFB6cP?cBr=IiBobpBMg)HZK?xGd6NE)^GaRaj3WCNGV+<((0T=)fAOO2TV)3Iuxg5c_cZv@RSk<pkjWlJwF<&k756`Iys{I}agaPe+!}cJu%jR*tzM~=<0Wx>b07C`1%9k!h1_id4OqK0qCmpz6uHvkOxMjWn8vK=gD5b+&12zLsYi`64+Hz7VaJBf>OU}*btHm;{wU_v%E0X$kcBsC0d*BG3b$Vq4CYd;<OpoM;9N;kgFv_n3X}0$aPeIY6XyfH8whN-KKRJ^2t2+43YhMo_61yD>jy>$-ssJE^ufYheqUt(VZZ65|a@s>w(VCI1la2z1aS>^|@0`<PUI%Aihi&Y4{6tFknhrKlycYUpfG9<S0^-GGn$2e9{KMEYnSKOa0{~f~j>adl<9=9K-jyC{qe~;Qn-#hOj#ZBPj}h!iOL3#}5JGxT7}65YR35Y+>~$9uunW0C0v|Eq-?4*eliVs_TBzMCf4lnhf<`$6pbV`irnQ$C%?+Bcp2g0OV6P$o6T0xIFgG^K*``}~=%sdNts0G*11&LH4xtnH(xM~^#E8HjMbKsPt_H9r2~=1}VG&mUKgV6L9jHFi_aW~=A763nX!~FFX6MAt-D#KD)-Y6rJFJrRYtgzOVsFh56<FylaOD<Z8=yvgr2sF(aHnYMm|+NB7(|3Cp9R88?gX_Ci@bp|BKDPJ$IZnM(>Q%i7!Ecd@Auj|M_@H1`k<DaY_eFlr+mJ#OBtzESe!}IQRfVTZPYPtJWuKb(6yG`0*VxM`Cy^mSXc~U7KQYzpk(c%=?}6zLMBo)Ae2sI(`fE?Lb{gbLn_Tj-aVNDo_P;nPU|yRBEkpBK$oGoC45D5yWTBzrw0UZO|^<azV~0LsrFx%e`8aMl)aFlbywqDK06Q$XG|qpyx%G#p6_H6pE2+F=DTL!8p$s4p6^2g%`c0~${wSX$^%lmb`tEZ?Nk9xWL0zEPPHAsthHDdQB>s-z+3TcajA=1LH$MkNmDY;Q#a#X&e8>_Wm6S!0x?ILE%AJMQEkwfrk>RbiK7Lq^qeTkyNzcilkBZi=1DpG2pX8ZaQvHO8GJ@If`X$X5=V<6if_he1(_0EdO?h2q6x<`cu`-X6mY~YCv%5TG-f)JeTE0Q!HFj^@cTk8XeEuUnZPd=!gs5e%r`FZ%ZvB_zI2!bSR;F=jjq+nm392^PxzXw57NAmiY$sw4$S<l{}Dz3|EKpo-5~kt_PzP%kibcF-iBT`E{a;5)|lAW<jK+tgZHBdXU&qSxMR@IZUWPNTtp%X8pkwoDy_XP+)y)JlqQhwLHi}9a24<sgJ^bmN}T6*b=W!PVt4MMHNf)YT(}eBJnr&m#T%HljD90Efj(W#DfFQ5A>Poa<l%Ez)fDo|M&d|yEJH6oG8w;HEZxO}%NZS5b)a_f1o1zvrr%-aOhOlJJx-$w4;c51`c_<CcSsYvp2>8<SEgD6eOvA1!#s2@rNF58U+^#~4bf2@Xh#8uUVA0Nrafnxt4cf<A|1L;ug)NY1757#+J%|6uPfEd!snNE%UhG-!gV_b-IbWFQf0$jA$`ZAJ#6#Y@$`P%y68Gi0DN6A7P06*gK)s-B%G-)Zh=Kx5iBZ2vDCRl!oz0>QVWmP^nG0>@)j(6oDaF&c;DN(rU`RIt5)Hsb9u1ou&(O9nW)OtfO4>NupVSa4(m=fjvLr$xU?m+@$fejwL-xylDp*!i1q^?e{XPQYjTGvgo0jmz&h4sG6=@fW5!+>fcxcQ-<Y4iGmFpFMB=eo6oQ+mR(VrYxaW)5B+`PT@hNYM480Ll!*{Euh7vkgeLY+;IwB#O%Wgk)gzo2u%o0X(2(fgs8^gA+0@h$!J5bLYD$T>JawoVNH>L;ZrRCvxxZL_Q$$c`8@uOvTa+L~I9{O0?uHWv7+rCA*fa!;jP3l$fm#B7naW$dw?~i8WYM{RdZ0NCcjJ|oD&TtOSv_uy*%u;Eqv*jtG)y-j?7XxRqv^LXPSuzJ7fm@PEH+UuT0!kNsQa2K*Ffv;YuZw+J5h5-=a)G-&Pi5cFNRBTUQFL-N9wLu3b}GUs19_k-QaGq72$x^TQc$2uqj7*2$wdX83k^IlsR5-TmCFvZh2e9&0ovJ5cIDgDT<gC{YoG#jmHhXvDk^<~EHtqZT=ro&x>`O{I5{FKq181df(L>MJqZnvP=J5v5X^Dfrt(*#z-vHu>E(`z3$`I}TbE=+6@J|y{&-o0%xt+okNcYNdW@NMoo68abeB+JX)^#52M`ve=dU>PYf-E!#cFh-`H~3|JtFVhdhWpXyA9oU+x*J?C?LTahJ$O{@@4afPS&%#Pj4#Ph0xvVP-DM_g0j};Y^O6Bwv%&zhei_4Px>I(c;SYNv*L+3QTPIPgR|_gkd7PWxSTKdZi#|~h}_NjKh@D~D(eXl{GRKtEZ}vMctjYJE(JX?n37Z040$O>lISGGV)_9`ImdIOHd0L5>j=G}4leu&+KJZ$`N9lt%{|#*EGtz|uI%dJUjc%^h9BLCSTibjoLe<oP5@Z{E?#Q+k3+*(P_aV7Pmr-E<VR<_HmK2D{LuSn;ECn$dCh1a_oPBJCe9vQ|BcjMzG3XFKr+fP@xSXO-N(MUi)07agUl#Ou?Lh)g$`ORNCmkEDsKm$#=&xi&;yU*3E|bNMME#nF8eO)uxGBoh5{IEe9R@wO&XeA@2^L)w*|}Uy(aBB;CEAh2ymNilw6BqO>dcR#&%XW?Yt+k@&={m4N6hbIQO9}WU^}R+fPKQ>-~6KEKm8+a6W`jLHEXS?I8IF@Y}zU4h}l(pBQ$25i}RE%I6uvILvL_MaXS&EW^-CsRj5T7}qS;i_!xyAb-3?Zu`!1X7oG!2nvk6VoKZ&OC&9$=vJhc*_i73k(Wp7Nl<p!PMrrtTD{&xK%9E5O9Yk_2Lp5r=%oQimPuo2Io+6B%Srl!SmH5d$9l*{+|s`2>x6<}Cs%7_!rZ}bhQ<!frX^}v8ow`UE!z}79?pznq9LKCtXC{NFWb^5m92*peSt}L_*l%^W^5fa?=Rl~ZE0-r3S^g{QDQ6Q93m30RjQFZfZ5f{I4-P^NN#P0i3ceywWkitP5#A?7}1Is0pfL|)iTr6mL!^isppygv&jQ>;01~f7~Fq5n6jF|h$i#10*=vt8x84-k5qih4VH-`TWi-ptDH$8j79x-OL)IY*N@u0i843$OHVzSR>L$R5i19BLXdiIrzRdQ3S1?mW*-roIU~?skt4q2HQ$>+oF-e>S`;}7I;9T}_4M71KuH?bNo1(b8agDV{-Y7g*oo7e2|B-Tma+F|@5Q6?V5nwJXu|ET<T(2U<!Czoj+LoK0%i<kbJQp)@=u|Z3>UX3p>O@JGwZizuyxr?nZ-+qlf@TI`o?IKe-K|`ddGwvduxdWs})XX&cIbRqg|IpAXPwc2H_<n7&uK9rFx`o{E$sKhnFbi+?GG+Dn;&Z?BU)36RrTkJN#TeVv`LL;x|VDHZXC921K#GUN=Jji+zhOt}+1$8vY~UkY!ubm5$6XhThDth~}Be@bB{?u(bGTDG|RmR9IRyYs7xV5D1)5@+=V2yv4|KPFU>UOgeD00yP2>m%e#ceBht-)_Pfty>ow==K)f^7ZCJl{3~6DXOy7;8##LvhD_FSeIuT5D(!?iHE?Ip$7TprDHk4-%6NaMCD`guC}Bz1yRZ!j$wD@%uh<y{k{01n!IoYh?x2}K&<p)f*cFF*^&6&0gcAqW!XBk&ggC66N&827@uL;FtYX66*gN}Q^K|HScBABYFI&_pjY;=OfbL?Ve*EypJ#<^dJ0atk=dcjR06&5hvQswmK7ezY>glz^Sq5a>4^IsWrwg&nK~&A_iz<26lNW7egvtjAE+b`<SR`WU7_>Q|hu-0VijSM_X}N(0@R>Yi+a$V&<n3(`|IHD}nl3Oad`DW=D**vdhN{Tl<h-rl5Wr>!Y=soDY61vE5rE-r*PFFveBj68V_ba<Bry|->*6fya_~*lk5@>2_@9W6R8Udw{b>WIUdU|WQB>U1!J{xuS>IFPO@<TXuj{(F_>JuQ!25%2>l0YGVYCi>s(zpuO6HA?H4PQNCn#e+RISh^@g9+*#y4d1YReK1B;y3oKfzsW{(@+cn1~NJ@1V5XgM+uVhv#Af)Bq_5R0H&6uF=80lyP~0OYCIIJpJ;s-5`Zl^NKp(S=1~}(`=GdrZAksM%?xG+pJ>o?~v?`e-%k#<!tOouaLz7wt4>-At_}zMG@if{>tBQd7_9dkO@X+M!JRFS@oh#LmK#q<+4CDqqG1RsidO^ZB*{$E}4F`@DfyqaqZz1r*PyOULAd_A?Zu773NtG0dOpfaFEDjMQshFX^H~{DLJMc5l(hk;B&HTXR1zy5KbQ-Xes;6T?}0cc}iIe2SNbn5%mHH9t%S}R+jbKimw5Rl6E|OlSn7~7gRt4q{D$tdDuJQsYvDhyVTCFPs5E-*R=uW*wGY6alaFqVRR1FKhgPzoI3|3+7~1GEq)H{R9cvV-uH9?38n5a4=2#N3z|1$vdY+i9%9wP&fqic4A?`9!dHR~O7>^otC;<jXwXL%{<`yJOO%>w!l!cN<M@weMlZE@wYuf|m5BNAm~Q2^{5Y3u5ydss#E319KgwVI>7@nWShCb)UZ?s2$>b-QOuYhEt}es};u-mW-mWvP+4Q&PZcY_suyL&qryu6nI%=Lqx`IV&TPVs9cV(>CT#yJM7vCx$ZLW)OB2@4p|59AB3ex=;3)ai)Ts3HP3a^gll0_ddzOskb88m@WR+dE^BO#~f7*3hH{TY&Yz72iXaFwtrXVvpz9D8<W58{?c@uu#Il~kbQDc`vAl1-}>jfroSZA>1KAa^hQ&o8tKfp#aWVYyuWnu?GXVJwnFMe81n^c1FuahJSj#BGNNBt^a}b`DHe0!m9FhkaD=iQ=DnsaRAIQ=jq@%Ui4nXR|^KFklP>1s>A4mzCXvJCst79GL8lg)zOzxp1?|n_p%gdDEKdN`Ukbm#c3Co1>{A1HjKgN`+~{_y7~+z-%W;Tk!a(DWJJ7Ni1E$1uPi(!m$a90l2?uV0TZAHGT<li6$Kj%mkv?tB?5^r8?S(<+DTvQN)nK#vC!WP^s_kfEmXU-MDX_FPB+I+NvZOc!_I81fHdr15)q;(1K8wt&Ir%qM2$e<^1sPwy`}R@fBMa%=g@#^{@5D@w>Kxa8!d^#n4OsDh1VJW2DtUNH7s2C>YIj_#&VhvFZDQzXdqOcqVT0*Ny0B^oe~qqsmLfDnR6gfm)yu3T3D=?=N%qkffJU?BBW#oEu^?gF;;&WA^wEw2_6Jjko1U3`NHyeb?iWq+yho+?zPTJu^HNNtMf9=ZUIaaTFc2cM{6Z*k<L(rNzal7BIJh_W^;MG_pO~AQ9)r>LqFG7g$=>ii*Z7V5L#@Ily#Gc<Y*Tw}8k4k6+@IbR`gVz}V0R!-UF;1SpYkqaKj;ai8&n{xMo$XrL$N4X@CQ=)3U|iAZrQ5dO)GFsB|$zYSv%q?#alA|?jH7+UzyUu|;jjc4*S32TJlIIkjEqDCL@)mxb@<nLNNm=gKJyfQ@D{`VRrqli-mW2p4oSB3P6$@RnDB2lspG0<-d6fPg#z(gCCF@df|`v_CN=2z!dU-4J3jw&DW#y6Q>n(Y>JPMEpsu<SSdI`L+tCq9tke;Vk7^gpo1JbA`CF!qu;U-y2`0HKrCtw)Ws9{Q1a77D$yD}#~ivF1g5NS9-jwmJxKz|z=5dRXa`pMzNqFVEtc-9yP>LTXL9A=?D1kytdZ4<KB~@OR@K*8FrOzj1nq`*g?c!%kKkiWeWv7%!ebz|26lW5D=gLJ(J#D~N1GQJQu9V=O;sO*`3)Tg3y-oV8|2+7$#rKv+BQVRZRP1$SuXjhxQi!2aL+3g@jbQmxt!P){4;LlsaqI0x<{j-91k1qb5c)C?SENwyv?o8tI+=tm$Sv`BP99@;mBid6t9&}eDGpj#43i9xw=6+XSB8YPuS$0KLLvo}!t)*(1D^v&`Qz}PUQlrZWqbI3ynABK=Y(pHu~$~LA0=;Z=xWXOx2JJ)(tQ;a~a)FcUbv$R;pP(z6QhN>s&#`}+7{C%j(E3|2}MwOpv=+DMrYrp)e^m=?j5q^_7d*Zo+?lEIOypPlEqej~$Pm+ZQOW1gW^F$w-I}%nd;Qqz=6U-&R?nJ{?u<rT6rsbw`1=FTGT8ef`2YyV>^d9aBms$V6Xom@sFhao#0tm2%v<=V`G&Bhmp)q|S?VKE*j<XMV%(ACu%ajrU&rbzXlXo91Y4lvulWE0(q)`}E6WH_QD#WxXBVJvdpsB793-1w?V!C<Hzt`~)yEv1s;0?G1jKT5O0g44?n;rJUj#ZhjAmy&<H<2TlIo3`gT(RN`S*Ca^rPS9PYZR@js4VkVgr=Z~?bQ3CPNK{$gQ-Sj#HUW~SWk5fbWO3)pQ<9qt!`i_eUBx?1|`l>PWJ#|G-(K&aJ~!@^*Ep#Gdu4F@<I_!15St-y5NFJps+IK&l8e9dHAgljccOXgs&Fm-g@*dHvwb%>ZteKmV{3rF_-pGLBt)xcaHccTJ{hsJk<{B1;o1lFw=c?e4fdeEn<Np5z3;EE7Zu8m!`L;2TkY!nR(t>snXZwx{CGM1g??T)_)*7zi+mK3K?JppJAy2P(IxK&QlwYW|pHqfWRZ-o(=D=jlFhDIbT*k4B4FRHQejV6gy_WP8F^3pqvE-`AyORp)d(4%k^a|g9bFV5_*qLL7JK6l1N~%moRoVZKPAJ8bB#jov}*5((6#cz82T#;%-!zyb>Ojxk=13;}{1vF4+)B>M%sjfQET}aL8}&iI`{vY3G*{_D>t=D@_AD`M<En!TEV3i-{W2Yy|yUy)b{S*lWgOd3D=0LT)hI)B#pm0vs@Wn<a)M;0}*$<(D9jC5`FFbe3!&hXmPm+V9<Q9khP&-OeBR2tJ9_9%?KgLB(%61E$~H?u@|b{0~0Pg9)Apz5DVB51a!L6!tK`Hc<~g9(>asAGO6qdqS8}WukIq>tFY=2Q(w8#v`mBmj3;{L<Cw;r$U852%JaaJWX!a7_Dzo&J{I{E&%K^(-j0Cot~DDD9;}OVV()Sy>xW^1t1@>1BZv8ql=k@1Zw+aYcS!Q<SV-+i$Y@K;3jm8{8GN}z#FQiKyxe(HGnS^v?QP*(ti$k4ts;!6w7)Tn|VsCN0?UQLp0jIHhx&p2kpQqK1Z~uf*C!vsjx#&5<*L#X_Ddp4&akPz+fFLnU2p8!csKk>{B%CP~DtF+r7X~HOz4^a~n?8!Ij(pC{cc_ir~yf{OyaLLa){^GO58-6HHe?Q%1%RpwxGcZ7nC07*#j7WIV9}GPn9oEkRPzP^^<gmeo*AobxtL#n!qQhN{OGcQ(e6de_Zl%eZK%eWii={}mGl1eHC2u5@mdTtbDACmHr8m8c4m-VWxWu7Bl}e>W9VOk1~}OnKxzT!vP}8etbSOyVVSg2t$LGJXxWg~6Ti+@18HSfCL*4IHd-Dxk~Cx=9XbmC?uZ4r1-FU$L*q^y$ef)5vGxy7U;5+;lRYuZS67Rte&aU<(S}o_>vcb#nW4>4e);O2r5haYM!2|2z1IQL*BOQ|g=h3MTxUnzEDyb*`^T!7)DTNkWwHuW&D!onZh+GEVe;V0<HjXQX=nBEsmA^}QqyKvyfBRVsB1&#nHkSt+<G^|2pyDPVD~0qOTD>Tu><59CK%YM#W~rsU!D`J#z$A9dyT;3YvYM2i(&5YO=h94te_P>MVt?~Ec$pHQUTJnBlKFoPsH3TztOvsgnYWGyy>fGG5>fzM))qK$bfVYYqgL&}!uxfBKgVhMg!6Y!6~$wA4M(_B1e`0?n2_73L6hXHz^pmd0DRSJtfgI4%i2wnt#kHIzIR-QjwSPogFl4X=3cPh2c9FnPbn4tDtZj(*;+)39X8<T#hFg0Fa%?U3P3SD7Biu-k;j~Q2OBKd#p>=@510a|d)hA{=~O%3^aDFDN*e+G~q;~9Sv{3A*-;48&xU|#Ka!CI!$qOzb@Dpew_a3qF$ei0w*-0oxKbDrWU!eaeCwygmdZh>le(72P0L(N@LdqUf<x#R$gR(imO+A=h7AIW-jBkNIShF&?Waps<5jDb0PPBc-KOO8cFNG#Pe_%Lxzm?W$D<w$T8*sC~NTsdQHWAc>APw|aVxZ!Cr?0!iGY=?L$MN3&en0@dPq%f9iS`9qI=CK;)Rld&E;&R66IsB?N83g+~$4T&aFhZ!4<uceq=DoZ=OKykN*o4a6I|JNKATTa>k>6ZEwW6db!G_i?0<R;hvG(fejF0m5U&Q%|{=pW0AGR9G7#d3Ips+jUV;qSHS609{EbQDm{W}ZZqFDSs)vqW+Tl^P44GS89xB`>&7|76k;U0>V>lL2cGtxTSQ_=nZ>&g%Aypr^5q-7uny=g?^pDm$Y=}(B9^p$v)EM6@0F!XD^x~6)mS$gN_cKVetX>(QF>L3DPA}G1hOGITa>4a}gVj}8L-Z^FP1mgG}w;9UmM84b@vo+y_?$kt%q2;s^B-zKbW|8O2%S+y%rKutr(~)sI#^Est0lo-_O)_~jvtnwq=*30Be_`!~CC>&LEx-YFQ7*g#-#1`v)EHalQ|wbF;xZH}lfa=UwVm=f_DY6U_e3f}{DwEonCIbnDmCSqMtMNP)=csQSf_<co??reMJegl);jri!^xNZ+o#b}sD=~MVC7jFQCi@7m>I}NJ$5y=JK2$tduT`r!H@ERhyk=LEQbB-LoAa{;#*1`(R_+=JY*QNi>w8^a@|3rxI2h!986DQa10|HrUf6!b9n45k$5x|^`zV|6eD4jzf+(!VuasN42;W2m-SiIa?tN!6}Qb=#Zlyxc2oSB&8y@&o_T7IL)k~+A3=i{!{LG7aPUBKDuCOL{F7yqodxB(AjXrPDiG6R40`|_AIL!jf34KRUVy_sd)7QXR3UQ2R9~jvj(5;Jm0KdA6q)N-*9y<Q=dd&FS@LbKb*NR?g2`-;g{LL-PzBLLP<fbe+2!ynD($j_HZt1i24VoLM3@{>`%R9PwM`{<ucW;105aJ)2#-7Rl+MAFv(}0E2TgfwKixTU!L+HH5~|tnIg@XI<j#hWa`@js{a-;z_cQkyR|<(UJe<2N$w=b*_@R)B93*dS?YPW65{IuK$V@nWo2@HgN7O?KF58O_Q-cf#Z$uLR%Aj1P3t69LOkI5^4oocRqI5x@9>%Xxeu9$`FjvZbMx!<bSzd!mF^JyA(RR~q2|77C#ldSz2@S8o=LljL*6@Ewhx*TRn4q=L$%WiU&OWjNhM=&UzD4yXHQIor1+N8vI;C_@dd{h`=4(Zn<tZHcB(TA76k2q^1agL;wOOIxducE>D4VU2?@A6|mX=_3#MhYBHmMJ^<Pgr&+-7d-y*!y#vh8{T<A=8emmwpaV_>LSBct6vH#ho17BaB!b!QunRtyt*g5{o`asY(DVa{nF@C9$0KV^zeq%?OyZ)qPc9KhwdI^?ayLz|5%{3C*?ezg_j4&drQIl<7dc^F49kISDVGq&nz4-IKwU&PMibKlw8((swS&-nK<jxz5z$EiJa#9DY$xd`3(Zd?-p$FvJK-zc65EQ@i^es$#3hrPGiSX-qEjO#faks`vIc0tiM2cZg?a<$}!*7wf^V-kMXX3Rg!Pt6Zp7{oaDteW=pAtQmHiwsD2SPoD}`5=i|L!-TzWctLurMqKv77>B^h`%UeBTXG-oOVl@y_KL&eN%nJ(+j0ug;X}fgTbhEly(tcUu=u(=I$$Z-fzoI_EYjoClH@HmIL6(8Eh9K%&CU<<i)uXHK0a@Q9$f%kE&oP-zLf34$!`QYb*HBGH7Qn7K3s$*1n%t$yT^43s%i#;gOO*D8^}7o=H?vI?o7!!NDVs1S88lBQ19U-X$Su!>F`;0i6j}b|`(ghWXgBun@`(Wi&&$Wm+sJ9f2-lK@sF*M}ac~(HK4g$W@pIQ%UrW(T`qejrG(fiBSEhz(92jai5kqcyiZZgn$T?mP@sdw~{ZoT|oce$|k1=*IU?-Ywpah@2lN$Pv`msSeT1C{q!JoJAfY=1ysBEh(&@Cd_Aq*O<jWi(<TJ$EILhkiF&|K`iGFEM@5(nj;|$e4T`7~#NF<%J9W7Z4M7Eqyg!~BTzOfY4FzBVIfV2@?d#$~2#Zve=46a{d(3A>AfOZ>=J1c|rkgawO?+OsA~y*bnGzZxTHJJr4N3+-5u;+r19!yxwY(kO3lJV?a*W!wOU!vuQ7jI#atwgbTn|_k{=7mcc)O0@oXR<3`j&vR;0LI-jmwHIds(C04vjQ3)W>ror+~?>FXI9ym79#?*W=NHP%LeYstoHE)aV$jJ8yzicto`=(cJ9wP4#PlJ$f{!h@b<4d3@Kv%vunsQyLsOG#2#Zc|1BX)A6!w9&#ToqEUtHs}Ai^m6$MtLah7-s3nNRXk4jSK2r$+6DlCM{myCalL9Cu&K2gQU^&sJw-?y2r56D(o&W>~YjLYU$s%KYT{O9IDfS1!H71_e%Y*$tLAcQa1Yio(^h7+&!k%=H=_WcToR`uyk|-{PyR2k)XqnPWSz%<^OA*<@XMe1?sRn6ycqvr}JHelbZ-}tcqG~J6&nHHwx*Rcdt14vpD#)DzT#@x*g{y5I$OX#93c3(Z0N57$SW`2=(6?sX{rOlISx8VX7Y|BU;5*AL);MqJG1%cer<MNRk7_q_T7{0&{lM6ZB{aPkhV;+eFV)vC)aamc$G4)zRK7%OiZl8L4vx=KA<8ttQ(`pT@*g~sowQa&F^4MepC;nb@yOQ^%ZpLQwxW}^x5EE!4gge@=OGIxWnASUB1*U7UdX1t-AOTj()j#<R^~dXc8Wu4gg<=?UIPz{_bDh7mN1kpAy-t<*~6apWJDLB;E=wr4d*W5HJ+fF6|W%^<B`M`TES`M*)!Yp#vgUO%hA^*H?3{KvnZO+6!#P-Ww4g5$N?EC8@qer^~Blq3`==ei(JTPrXL1USaL`ViV~zt=UqdL-x^r5>hVWj-=y0tXoAX=$x!+QCNk=}>rs=|yapMHS8hYojz|PWzuV{tlzfS8%o%?ZNlXaP5bhtTAQD_>X8M&V+&~GR|6oq-RRBv`{%loZ!SeW*Y$P|{JbDn;M#XkezWhGOKsNb8TGMQ0->EE|2bBKiE85tQi0faYP^x{ExGojlV0smFt0xL6uSwwyMvwHsCPO0?+XHcBp^W8_o=GLCZf^~{iiaVA>YppGZ`horkl-C!8#Ou^Vnu&bl*(68oHEA+27B|yl!#DPVJR}J@P@GpyLji2oY_gugpQ{B-n>45)u9U>LfD<`BMGEw>8R>C6;Wv<cU3ug+6g%ke^RgxE@&+6P#CjK>+Gfsb<jdEcsPA8&7R+nqRnS52ya?Gwl+b<IN_!$MYRW3JeyUBEak0=8m3FPl6G-@a%LCm1q;7B6~uMPAQ{2+PT(qO2n@iL#E9VSv8>XXt#Ua?e4O1%KyWDJy&ZaRb)7th4w7E>nBKp+Oa@f+vMESu&>oUeTUMj9;3OC5i0NzF-3O<O3`JpOfM=jegZow>pyadJuN$VJ{R5Co3sXQ8GAJo;GG)XEjmCc10|eOngt8x@stk<nHkn;c1L^%k6<#3eD2~W5D}X7?2P#rUZywvl$C5f=70Y9kgC|QPsQ&|FB_42;U~rW&8Eonnc@9yZ+*nw!a4im_g6{&RcFsm7(d-aE<-v}w5O?l92i`vF!dSlig8`iF^HCr$b&@C*aKyv&U)*k6MXxM<D0WVXfgX0g@)pEUcK{j&#tr{daUAnyn*OLcp;v5@mrX5y*w}H;b>vEQ(hKs4-L&5jKx-S)R{z5W{`;;7WKZbXK#`$w$#=hhfW}T4eaH|zxMmO+7MXtToCo^usJeb#%a;;uPuBpxq=}p(kD+SWP~d}~Wz!4q3@sQ<$D7VIfq(a!&hgnTBZ|kU0R~f=?(9!-@m^09)1pUQFtoFp-VvNT>pWj-b<@qqPAL8RiZE_LIB-qdo0W?JNccB}E7!T+G1a4X!w9Zn+MJ>-2SUME6Pm9loe0-CQUr6-WGLlL5ytTi>BObJYSAYFw=dM1c6wrx2sh$6zCdD@Lo@S?hhTh2)g-|p+zIR6%KW^9SjUrP#CBd7DjMVM>(e}XJEZ)h$r8lc{8@G9_yNmqv=C;`AtY(edje#)t;xIG?=6{PCp>Rkq%367UzZ{=p5rAbqkv(;=z&-z-e6rE05g{h<QXw_dVUOxwXsWCrj7?@ntoUbX&Yzr_a+#>c~}GHF4rCnL`gr7{*9fV^REK+f}y$HBa*8`39gP}<cb9|O0c#kq1MQfyS1Px@RfVjXk4cZ9Qy^gbqWP4C6p8rb0uIs4f;1rP@QZ19RgR551t%hCnxcb$P*3S3ew0xw;?A8_gco=tnV(Qn!y=LCB_|})f*QW=lmeh_3$<hmDtF+4|)rr-*@zE6@jcR-(lo|ASZEp)T%Xc;%pqwq4O<bNL$HiZ^Q`Fog=L&dH|738Mu@DLDEjw(L#Pw$~?N1g9^4ahaUv2YxoJWvEVi-N6O@SrwZlF*$HxJN(;Uo<KM1oV!9LKq<#!110CSl?T2xf0e0GN;-s?(i*RV9KyX*b)!fSt{bt58(ePZbDke585?EqIoopmDK#3-Mt}skrW;h;*S3I~T{ODTJeqaMK8^h5|KYY%Uyzl$aCXFn60XKcJ)3QUP{NGQ?7YV^f2OL2&8SB3AU(lvJt{v-65EG&0Sz?b66)0a=_2tQ~Y1;I-uBXX~zLGPd3jJm+^iE*QZapheOp0aX=MCXTX_Hlp6(c0Wnrxk(A205RH6YdvHo2;1e?~W|ovJ}#SWn5m-E2WPKI6+}0yEUL!bhqa{*DRz`9&)SuzlAF(oQqKHEKEREmg6gJTWoyfT)WJk^BuWVC&13AMbnb%aOl7fa%Cq7{u?k>;nu?M|Z}b?;pYtp*Cv&vF0)A)*!zB0%fTN@=#<T2Z~1&eoJbHe$r%_zcr-R^!#T!EBZ)wC=AzjVVO25fVUmbPyjv4P9Cd1{tr$gSq#lIO?~#}t7v#kI<ecG9gcrJJ}6C(86zlYIC&Q4Q={<$y+Qu4YQe2=5bSy_hQ;sFG7QRe6-g<Ec!BkiCujP6QrFsRXtFab3~VX@M6PfQ&<f)@tP+APh@4wh4wtu8<x{~f!8HNz0%-pE`Yh4eW4VX;*bD!OM0+0w&`k#rl2;H;sS(ePc#>#cu;uKCm%`;L@#LvMKiUa60eEpSiWOg_&KjEV2M1X4jT&<HL;YmaYYPh+*j@zRR9GC?UV~?jJZN$e45e3r5{I&)P}h}hOQC}>2Sn6O2)#(TwD4+BJp4K9bs3Tfk=k`!{SkQWiR&)ZIK)Mea4?W0+2X0-DnynkEe?FT&UqlPs$_gJ;!xlP=3Uj!mUeG^)Pa3(y`CClKv4Wz#{p}*sX|rZ0{t}vFrkt!EhI0GIg!5A<{+8Um@hi{T#NH3@<)6~M+S&osAe0fJ^t5Iwv~#Wi!0_)IJSQuD)ePS{VM<Q>8uxL<$oJc{!lqEgYS!+2E#MimkkvU-odL<IT@MulkAhrKJvt6Q5XOm#<44{<&dgaUwdiQ;<ru69>bLS5%h;mMZN8WfS*r^@YF|esK`g^v&7NXk8q|3W&bzjdI<cJZtT%|MN`%=uh4+!yMzh7FlsszjPNUvWnnnMc&|M1d;VqU;`&%00{NLZDO1LkPgjVk-IW6Y<A>q}o%L6-j-Gs8F#7v?!Srb_m;)&cj4*2ffN|;s=G?gxs9u`Y3pPIb1V#@tfAPk0)>otwlrVx<^&+#q1bnqmG_Py;!3c`N>f>sJ2CY9d=`3>zFoNa3{U>DT)0siS|M>x<+T@&YjD?j;6B}Ivh)+I<`-e*&$lBzTS8Ki)h6pY!qm(;zA%b%hDdhRe%_6m1u>v%&39I2p2uu*+)MBi1%Dxe=VKU0iyrAPFwz}Nu^kDg%w^G}lCpcFUMY(aiWCcRndr#oLfp!R*Njy1(wEilH_>Iz`esp?61V754A;=mjhM>6x1&0L%7)`K$-?Ck-8G=CG&J;~vYtpA)4VTYv_XCkqXr?ocS=Kn@kn2|(6(bxJxa8WPTUQc_g?_~lQqjV?%Sd2N!v*waTqWi<aNsHS4GWg#-OEgKea@t!YQgll`KW78Pj!MLLFUx>hK;}~y$5)#xB+@}`674}nxlpPZNe#Bjo98a4~aUb<kJ@qtx_1|K8kFly3>a{4X<e0Qwy>*@!3{gL(;FQ1qbD^zm1L@6~X4oI@2iP+vpnc_@F!-XcO&SB=Vo8JuW>(ZPNc_-pf;#2<^HlUt{S{cTQU+oh%~ga#{%Tclu11pHQ51)WWQ^jO_h0U1Snei_%shx|6#Q{fWm^3!P7xq>gjNk5O2zf}jy5d0q0dQRlzc<w`|+ss21YTx=0^H%~|$1kJWmS~p3G#_%Qf;(?Vc+Y*u{N~=QBDM#2(jpVy_$*Ujg42oP{G8FPhOimzvrmWG$;g5u%h!8h&r5LEEa!i2Nj9sw@lIQF^-l%4nRZM*ifP}9yS?gF&pju$X*gLr>=%n^Vtjw4IN;oRzpsp5x8tXb;O^s4Y-b7x)iSNd5<p~F}f$$gMdIfTzXr%!9bA{hiZXZ82ONh!A%M}A;I9S^R5`Ws|nizfGjzDM=-<l(8XGcmRwf8Qh@MB^_{)iRh<|>l&kc!o!1PQ}r==t><oJPhrVy;nJT<i6hQHHPukB+qlA-7NoF0O=lKCsGseH1W#SN2zdoMf)27!9r-d@m&%q2k2pfCEW9nY-4IW5TR*nKm};QU)%ckBuK4b%3QvE+$&gFJbhV^E;*Z-~9x%U}bYW@_n!W_3sbxFj!xS?!sku;=u7jk?^zKMM_cmyu|2Mop}5!$h{!jBRHYzB$dcgKlo3fohfq58z6#2WOp&NA?#ERh;8!Kq&0-2pXD4pUSY$q;gDSuL7_EjFh$jn3f)k3&hUmXA`7(<eitRy-tX=Ult}Y^h*+Wj5|7tng&<^2$QvIEL8kG@LhRTsi|z<b#;6huuI!Wn<@yFu=&8;JY-Q+=9AQ{1&W=sCleq;x_2f^n?DD4R8bfJ>(r{yxipS78JD?09@yH5~4JkL1l`CYs29i7{=hGKMrL$~4&p{uA0gFi2;pey-ZRq@U|A!C)H53=r6c+Q_zlL=JsiAfWX`FUy*dZ?~EIMN@+C6#p+Lzl1g7i)`$%RfX?w%d_k+A<u3O$0|d}L8Tm%vp}%W-h@zVxu0ltMGCSZEf?<3X$MDh}ixM4CleJ%gU?C;p%ogEY`O@p?-OQJrGKhd&7d@F~Ocvx@7$8G2PAG>4c0HYHUD?{7=ez^_M0_`m_M6szF;!5DtssG=wlnF%l`*@c77F$SW+-D1#-4c0o`l1#(a-VP$>>+xZ9J2S#)M<<_^F6VBVVDn7jwvj&}C{L?&vbV4w@-{Hv7Es`Y8LNZY1mNW#MV^VJfE*;zB!eSvZ?7|we5sHzed~1Z{%`CHjZ2gU+^PXw`uthUgZ#nD<tKFAv1z;c1Q&!hu3oSe%2=h6PcGjv*!QRbU3<(jrl}KmRzlndOwH@Jgo$OczG0G*b?<gT!neyub26L*K%9WOp_jF0$Kc-`fEJsxVEf@X8fJir00=x9#%N_4(j?#oDhIOD;Rt0n4vFmROBxkh?b-<H41CP0m<74=B6C7+h}|{B3Y)yM@8hb4=CC|VZ)w?N(opM`@3Crw6ZtfOaZ$aozoF0CH8Bx?<_moRTEtK?Y0w{@a|HGu*|!^}e);uN5;y$gNdq*`{Nr1(WJLlivWdJ3jY9iz8}Y6H!ea6X;dnOy4{yDk`;mi9#RsSbpt9!zVG2N+EDY4dxk-8jqQxfN|D^)ud>2Z0q`k;0kk`K){Ku45Q7qJX&DDApbsba1*5O^1n{U+XMsG=1(_QLb=KmEzs+bt9;0)uSgcr;+MyD&fOGe7cYn>03bA08`DZ88jh)5Upn`aaanb$hdoN#FWXBGx6g|&lBm#_gPQDvueO3Ljcw$OEVYEQL|v{!Su@{!=>BEak)3eQpEt!)p7rx}c^K6bc$#LrkWXlP;=4F`*r(@Td1yN-<#%4iZs)f!AwjG`Jb<;Ui!Y-MvedkmId`R^u@IY;F3!QwT8JR#H4W8aHj2Ie3=ll_a?iYq6xs-;~-ro)E=SRu=Ib({k6fzUwUlS3A?K!iohh3@o2F4bUCzr>blc*ueX=Bxr#m{-exT57<65BeT;48UQ|+J}>{tzQ;Tz=NADcSC-WobE%P)B=3)5nx2n-<SrA8wzpLn?>_3!Yy1PFl3A5&ONYL3;EGCN;y~bjayD9O5o<tVRGa$qwP1UGw{#i%T|Se&NL%ApDau9|NQJft?X!~?oUi@8kv~~nf;mPDauO)ljpCK!9NJLs=c`kR`D3iA5f_vRC;qg^MMKj+Z@U!#hjE_$|t|PQ)pJaz*-c1%lMN8pa|@H1Sg_t6j2j@?5{lLWIzB)N3%a#c6HigBDbgJwKsYwG+$kNd;i6sI%X!)JCkDK=b0iC7cVdk`YRVS!v0gbl3Ekflqo2ttsP)4E92NhWlo<vrVMQsF7A4?A5zGfwspwTN@Tj-{lp+Iq3UdFw&0WSoAY}x6K#;@q;RYCNO1T4-oDxq?cC|M%7N%PqnlII(A;U17Ux4uuW}<%$YdIn1wes0YXy#ifac^irkAPM;0!DWwF>@^+n3|X`hgf@jh}#^^dgd~m~PJkL6D;Ltxm6NsbvR;EwUmyK-J4aVs6KKoQtlF6hCpz+O{5u|1&Nmn>~U@BV^%$&;XRcItiurZLd0)`I_gs;LFDZ)0Yq#Y2pm}QSyjjGpcZ>s0O;Rf~Ouo2leZ=m%Eyv-|aOL-uiXj+Ji6XvF6%ymcYMtjzm<V_U66xz-UK9O(v|@N1W>0px_mXA1o@W@lOde*(_yiL6k;Q>bhPoi9s<oFIiw&(T9Jb<M!B8<!g4trDhwO(+-)JLu<Pv)UaOICe}buP<vigX>9oRQU#05f@U^M3y9WR@%wKcq(M&|owfhnHxylFD;{)0evQ_7c~{1;&iruT<bqDFXfY0ga^g<3#Vb>DO#jgSZ3WBhD9&9WoDKfr-;z^lSi0cvp*vurz@~6uf<gdXz^Trly1nA|y5jlE9qS$`u)Ro6A6g9)Y>EpFw?136E=lhy%wt4+o&lRpncy126wUYg{w&-yHSxk<M$+=@kmD`EQhVKVl&h!CVt7O6E)9#TJXN*GTAlM<aRtIT8j=KTJ$uOAPeG9Db}=N+Y2CDnZ%ejsVt7)v^hHu8fn*s*N`>&9a}yCOFPeukp5pfEgi~bNCzYU$U>kHWMOFvz_kAA8)=RF95Fyn^>iJ2;uXy9+yE}8=KG)p04^rY}F=;mvJ<u%S^?1&FX27!%j*BPCl%Tka&s$=DA>Mi)V-c9J8TAPhSuH4QUBrUSH`12lU|J;snYib>Y3M_-PU&>a#lGH#n;W|!`z-5wKRR`)J0Qrji%xNXwBc_{JKjr|S!6EjBs;UDF(cjzTpYl<bq;8LsR5=%fzO-Z57wWwH>lE;9U^cXeBf>kzpyq**VSNqrSn4C(*RR&91XAlCoQmR-L2U)&T&TECS^^Fau=1-$b}Z}t(M2u&O_z@^k?YC#kBhL9b;5W-Vt4(3*_MbjS5HPe-IRU!G8q}N(Se26HUH1mhlZiBS!=JE$9Mc<b(<hVbZp|pnfiy?B<`3X>$1Fvz@6B6`o8^m}`XeE^m`|)M<{MHMB!y5!9D&mWPYjBu(}=%_P@*OLG%68S)7sY4c0}({Uv0ClAgiP?HfSU<RvMSo^U(D*=<tujRF=tZy|Dw1cIe3dT_mPE<;fjwz&?iS*>$5h?KQQRFSb5V0Lj!K}NlPIw=%3Er;O<oy6KGetx2MO_$_>iIGy(Q;BQr_KrnP;SKY=f;SUfynR}d6iJaa%M8-op8)WVr&dv&G;0Q+A!H0I^~*umINOa2bN)i?^&3^dlas;>;k8ioZ|Ip;m*hDqr~l&d8NN~kM&mQq#+ti51v;5P=ES9-bX(v<AVp&5c(K{5e2C5g|IPl9~PqQ3}63UNTb8wHQ2F`{7b*bv{jBz^2f;d$s&Rok7blG9>h~1$Cp6oc3S`>P{b^jO`1_h0i{$No|6ENfOa)>DV0c!Rq^|c)^My>W_TeAA^f-;wIUPWpaUO>#psZw@$%JMQCl#yWq~q6`lZ1Z+x|gY^eeII!Hxv1=Gyd-?=obz7;ZR%nTw4Q-f0Oxg>L+~y+3SJa}O*#WuaBgBLgDY-{@^5<KM`=hM(q$(_PYt3D&b=V$wV-s8sJbt!{p(4v+;i0BL+~tA`UHw`OIn!_U@DNyZhq(wPGXVD1F0j~GnZgln+ZHK3d5pae2=c~#cfd7)kke9nY^wyRk1SN!)XGu$DS=9r+cN=oCj_1Sj+GTA6}SGu@^DUHRNQdo|?CLXHq`h>ad!PX6Ha-B{kNQFSjJYb}lI{S-=;eqEqoDu)negtcT{^0M?6F!yG{Rswubth}J>c3AZ!Hzp*^bC&RJR%#-y=5ZDK3oEY_sB?{0Y#VXEeR!jSc>_KgcHov$aHC;dPg?hE%qXJtZTC-W}0L{E1%UCtYi6v1Y%QuH6Xb!Imruaoim|^6KH&1nyLABn;}WZmr1<`_U9^cjQ(34buWTuAX?UMqrIXf{!SuX)_sNr7YuF78kHhiLV@e1VsFH4%tOh)x~EqpK@C^CQer#4o;|~Pv=0P+vqX9hCd2q_tGzI2)utzCD28-?FX;3u*pQ}g)3!2HEX-C#%0C(hXOtCTU#^NeJ7FJ<XGC17ycxrGqs2LH>xUudgNRp@q1SLQ-b-xcB-6(*U?Lf*xl#~;zMNt4N5M&O^cZahmV{1Yxa&h_|0<-S<joyTNNt_tKjZ*u6#@}_ZK>9Jm~T;jC=le1n7#gn2cyUXRV#7N<p#f;-rrVjh`@0ZY*x@mPA1eHo=mjJAL^1#qGAcUIlojN%fi-NzL49qfKTAS46rbhsJ+Oa>5-@8woix$mRXslo$?^dlbX-I&Yeom5g!OLl6{K4P%Xu7rrn}wa%QyD&yE#P@EBycQWHA~cbTB+!XQ;EnFF$`tt8H-seb4x7K!DUyHnthm6Ae@2}*B08GchR+`vog?25?h8grZ*K6{Wr0{q@6(MCpi3-OA7s8GlgILBKN%Pm-K<iCA>4(~p`cZrE1R?Zz5PB(n)4b5y%c5kZq78IL4xC2)lKRlY-N>T9_e5(qSKn6xK8ruNT$WqjqlPJzBDA?P;kdK;Y!tlK3OHwfk{)XG;eGXlF(d><r%bs;L?4nXGi}B7%a=2>nk46pR9nW5)@Dkxden&5Wf-ye2Lh!B=V51obCxRM)u2ngZdmVxL^UAAZm`&ea@Y>M+H#ixxJs+`BoRvU=+(KNva2JZF-Z(t3bZtF=aMOn8vu?LF4!n+<?ki-Yj#PxbXbKnYYbiU@(Ry3?H#9eLEQnb@HhD?Zbv-1YE46Ux-op6-efsuJdNXQSD_aMX%qfpf1>nNNl9%~ammFuNnP2f6MCpoFt$E+(B%sO8L4geX1qx0GqG(knFer&+#cR@tC`X(0HfG;fsu=5l@;E1v8u<M+l@ZdBWS-46p}z`W#gMHZQTHzh_2m}24ZcKs(c9#+W`dOjSXeP1JS4V&fUIc)0~;5)lCITm?UYqQ=A!CDSv$CMov%@5?$;8n&>Epc`wwbJ?J_P+W&H*GMv15Pn!4342)LCRL!|dSDle!wc2p|lgkil*0XC<6pcyw>i|s?6xvevVV|ZnM6_U~9?XL9o>8aRAqQ%?>^@g3R@M|!U$UhR1VVp+nSg<OBWlZ7#cVswShC4I-Pm%tQd9pkYGOl_)nUxdwkG?Bw>idoEwD#l|$Upx25Sy{WG2{qXT*a%L?4xeea1LN7DimKfi^Q7;_}t%4td~hW4Ye2@D!L{veGlyala1=OlTC&Wwx3m%oG})M|7jmt#D0Se1C_Yu=Xyr1+osa6<-~GAIyHJ$R_a|K%{$IPS|AEFci9A<S&n3~!tdS?C{GJp5*s!iVdi5$*Uk@41qaGn$|(}A*NCQ5ybJmL*(nQbAnOd$#A@yN?1(5IX%6J_JUQ_J6Q80aeN&!<S5E<zmQ!Xot1+#HXf_4VfP`t!FYAWvRIE@)5v(bE;sym)LxuvI!Q9tA3<-US#$|ZIM}=yjq2ZrrGkNBWd?1>t&K8GgkFR4KL*VkNlOTImOQxXt2-InYe}I51ye*e3riV53woREHw!ARrM@oe8u2ihgk`W)#C4joinZSW8QJ+W(yf(e<WL?w)un&71N}LGGgme>f3DP93>;rzg^KeCJ&LPmlrI?(9Yr0ikhM)WdseK@M-&nZlF`adQNed$VF+Xm9|48T1r`7hm2dc}NUPUHt0G)jtEF4I7hE{R)CulTJAt$_ozVctPRt?N=VOV2c5w*vjoBtb_Am7Bg-N+b=;J9PtFDbOIclQ#C63iGO0`vL>BLW|S8CDvG(kCB(6d%|cWR;KuvvM@5gPtC$fYACubeEpcAt-SWiorN~=R0SdflZ@MFt!NB&t0s2OVP4lqN2UQ8a`0q7~#kXR{^L^<}UR~z_GkXkTdL5I;8QUYoEhNBT7bVcYmB9X0<Iy^cS<>1~(=0peHnL!?p_x#36(?$$X;o2#H+#%^<}Ro~yvUAR1DJL$VUxDhU32gX<d`*z5FQRT~v2NuMKPlxv5APV5xcrrJH`BF)qU+yG~_S-R0@!VfAf1o6P$-J~pV_eE#SI=1lC@Q#pm{S?<_?cOL==qjaqz48Zys>4ow-Eoe4lcN?kuUk=5BTEOhlv&3DEzK0IwdtFDAdbi$Q{UwFX%z04)yYrxEKr#euddx#)v;rcyHa8j4C_3;V~G9;8m59Wf(`<z_)~k76{!)9?YuL?RnqdS<aq{DAb{3UW`}+r7g2tuCP8F-lSv>kwQCk&>OBWU&bf=$0tN2**R%G8=eOVJ&LOs_V?+=KPTE)3;AireQC5?!Ld?6iv-zIp$}X!Hee&{fY)apkC~a5;2a1YO^vGwt+AxF~6IyT}>joQtN12^G3E9{3Pj#w=%Y-pDt<$zMS2&pgq7KCoyUZU>m-E2AE-W0(R{WpWnY!oaFcLLY*^h27N+_FH$Y-xDy4f)3uL-c!4lH_x4t+9)s(ObB{BFGCr+Z9;OYt`9<lMD>c<kQ#g;0Lx1C|J|)dj80Bz_9YhknmUBVFN^y&;-;-~yDmy`}D}iFT?Lm`Sj`WA5^gqr{C!dq4&z`1e9oO9FYW-1Ptt&fEXecUFE@%YZx{u6R8_?OyLfeYgWesIS_xVzBnJ0XiKhwO~26D-kBlzJ93*eDHs(p7~O0?4v16FobK$TLIeh87wGGvvi{9p~+p7vT6libdrtn?J!6KYj;fbX%;opv57Vh)e44|a~_r^p0E0Fmqpot(tif{sfgnwvmMaf-Kt6H(Y^?Mescts^V(z*zXcFtNF(4*xbI-R#C}I0O3Plre<W?tgkFOnDRN?r{b7mB?rHzjv+vVl3d;Z=K@yk~!S?5q-wPzj99By%_blS;1+c&AvQ`qQSTTIyA(Ygh)^ILy+!P{()@&ksPLxmjV!5hblEiQCtB&TJTCMKS5!`4k*1oM*8`kiH{S9or3XnBYWf@vCa1x?3U(tNeeG>Tj*)e`|HI-xAUhk-a#?%E&F%I?J>xA_eQT>AS7k95Kq3DD5VX;6f=^pE~vjq}kXSzM+FeZxlJB`dP6Dy+kV_(Gl+C*pxlD&Ik6Q%bkNc!4}6&RY6AneMBuj1sTIWL%HMG-WF_?#2v`?-TNdBl(m6#bjTDYvd0=$y5A9rH8})<*+{>-5j`jMY}54ED8NlYQ0dpBk0^PRzthvr~6w`5$%u3ja8hrJ~!xEz*<Xp7u(u^b1f4QA&Ym7$+bZmQa7YgWMx9bH&nK7M5;VI2gSL1ZUCoNSNG^T7YEh`X%O#M!AuD4j$!Bzmt6xdW8f*Y={f^2%MV8Fu+rz<2**iv-KgXS5adqfb(6lZmMniVX*B-3#M4rQ4)D!WL$=vk$Grg@PU>i%otjwBN{nq$>OKE^@YYNizzSTYWLlr@`ja$M?)wFCiV~*3$Mp%-UYG6fkqLOjf1Okpa10v!0G_&JB&7u4(NU=9VK4}iiB36fZhrrB(*1P*XHByX!>yH4Xmbk_2EH5lsrSMAYve#thtR1Uyn-R>z8ii6YT#H?km?aAS74^hQ52Ro%B353Te^_WU6b#6Repu%gIQXg`kP;9kIs&TtB;$<<pTr`Vr#EqPndiM+3&)ODyRaR|{bMHe+Z@iZ&nfAU)EU>g9$ME=TD%wmNmNU68;*MB#QpjHF*&N#d2s=wd-OQ}}e^(K3K8&sm>HO`*||ko9b0)>eC*%rO%0+w^j!#!o_SFjT$lPp#7QQks}_IwnmB!MW&h1NMzlVnHuRe@V3J%b)xtK5E}%?>@9I>o^w#0Y+ZG>gdyAsrUi3X{aV{lu*@I=RQR1T_$M};D?mze1?h&-Xx@YyC)$>pXDAQEXWjo*jEm=7lrNDS(J_LBavoelNmJ<4HyeQauI~D1j&@nffHvqI$+-3dcHEG#%(|*>q+2V=|!VHIy%p2xFfC?c*L=i^!B4AV|Xn3%;W%nsd|2~DDYw%M)azb&2ajfIJB)!NkSJ~rF#Bqkk&Ba>0@64;8U$C@e{Z0*5Yszx(x<z>YR}SVfec5&B20e?AAEej5kDfalHz}DZJcpkKp}@?;;-OvC-Evi)@a}U0rc7IK-5WOBR|q0}z=t!aFC~*6F^uXiGNs1z(74!1frM45qsrOga!ec26CVEWgw2t{dvl-fPxw!y<%vN<h@s?OD)n0TEk?1Otmc+M3S^M0C4NRmMD!UDCQ9$~{dfs%CyVB{a?KIK~X`ft}Q5{1*`JI}2TVN)60v30~|xad7H3#tE-frLDt0ZK$_!%x^WP&ygpR-uKrJx{<=qyb5;&Hu<beVoGRUW^X{V6-s--wFw1`KJFP5+pc-^jL5wLt7;`$(M(g&AR?4wji?!vg`*Hoa|D239}$5dE#P>@+B~H0J2SyMR7E>uHAgU+N4IJ#qW0$eE(9N_8;tT_*!`_W%HI}P66iiNEiigMOh8R_yjL-12miau{IGp60|-D+6`ja`Z~~7~QeWOb@$xQ~DE)Jm(P)bo@LS9uPKm7*Io$gxf~h1ut6I=rAJ3kaA2f8(Qi>!@9q<)9;1n?XRuOihmK=l%5-K?G)*b(^5qp*O+p@d2eXP(`Up>qTZW4@tI;s6f`Env|BXIjj$1bL=+ptzuHmu=IE-qDxP-q2t;7qAAhFJ7>Xikd5_Na5Xq-GN?EgUyBch=yBYyKjaiT`>~6ejo*f@1Z2bU<rtm~&Wn=_mKl!&^MaZFmTI3|xj4&8YyE%2=BP7d|*uQSt2=j$qV8*Elvl7K5m69ejR=_~;S=xiM22(-}c-@;$++3FtI`99^19FSn~?EN7)zt7Xk>LJwk*!_miha1BJPwP}o}Iyan{yW-q?+P9c|4MoA6>>P!@`pYwRSdk*F;KCmE7N86XI8Pd*$ZNA$_L(d<@%E^iH3Xj@h?(Ow?moWShbmeot-WI%LMlEA_N}r#u#CjE_EOQ4XM<^OTLBVIf}{aZnA}{Zp(^|^S8S5ao?n5!5%PKlPSRcpl%<3cii&Y06wp-B9+PUlEfP>s`O1)aE*A0(9hu1-AhnYmzAqYymlhb{V?PjY87}t+6HcHdTZ2r7ma+j{G6{7Oz-}kDS3nyOo?r&Vr_q35Ff|~ae#+pl>{=>J>y2DgpJwkcybkY-*bHOvxe@NRYS()R$b%GNS~)7?YdM?c2h+rSA292LCYH3k^|r>N_I!n(?BPk%SIfuCWI1`%{slzWv0o+I>BrsD7cdhyB#|pic#zCWNd%NQ=l4`YR>^hCMmHCfsO7BQs~2PP;(UEPFdLfeR3u*Y@7uE#bcBO2`<r?Oj{TAy>%Xh-cBA(nUR>V<;8(Iygr9@I&qIn~m<tY<4I{hsl4Pn_NYSXWJfAeu$8?vz`xKM9wzzp07C_!`j$<RO9EZQZktVGz?j9!<R2Y)*eDE@u$BnxB2%DIaq(~pj>)N`G4G<EV5nfSGI8LFir~?cK6E)fJ!r4j_Fgn4b6??f>j{DK|@9;UPVKtaHQ`Ft~jm_oLeYbODUi5(^YW*xKBSgv_*5#pb-^mw6oC?@Kh#ZzWod6q+P(GP-tUEV4jskQL7iV)>q8c8eM^0=AVAqmCcizBGu=*M&2H{KSV6E00JjBC~*YeV|*KzQ6Kjmx&3jX!kV0)=Tj2L3n%;lZ}Xzwm6cp&~o6JrzD=ujcCENsvoN=R_f`EZ~sZaVB;MB~NQaR+}^w$6jl&Cg=p7zg#0#TdxKt}M!0h{wk^r}ZmoGY&tuM`UGb^roQ4xA!ecB)SYj;Ou0A8MDUgu(A$-6BX_&%jjqOQ4H~rT}+^op5}v|4p8aOxFk9UW`XTFb0O+`F#+{>rHhO}t)f-*+9F-b3fdovGBlR`vm(oD`iJ0h2C8`p9GJM8{hxTgAjaHXy_kzHklXm#K1+aWn_2;+GVetuM)!H596)wSB~+T<U1bek+++3@fdY|*sK&4zfi%~Shv$?PoVx1$h#|Da=fx=oO?ln3y4)kSv<!)|yXX?O7Xm*u$OL<xu~2+wya|OK0*`tF8I#PRyzjY3F)SCGG4YcO;t9>omD)JF5~i%$M+fizNb-htbIxLV0QRA#t<M>Iml0hvl0o`>FcPK*;^h0pB@>&hIzOimh=~Ck{nY;KVQ~<En{pVAw3cPbQ=(edS4nE##|5$A&Z{cXkek9*j}17_St$!wF${b<vaNWhGK_YB+13Z_CW>-z=$LzG>PG^Lmt1d6b32z=$CyX#3%i*w<ndw&p*JFeNy~vi+x~*9?Er#+-YNdDO_wUPPaI|p_t^7$r=PafIo*eh&EgErIkkCYpsMCuLd=S#qO1&^(JrVqpi7>OtroOl+))cuFP-W_B%W=nSL7Nt+J8+jzl4)Ffb*lJ>eX4jRj!Ja__IbbP$A?7@1-T5-X^Sfft|GjHK5HIw#b8L(c!Z+FF9~1zKmT`q~)=8+W2R(<BB@&C<0mPVF>HgbW_DvWrb$9OzFz_iI!u&iUgIvI`u>}sH_BkOK1NhzwB&FE}){No!*1u`xmw7z3QBlT#qEV=0;#c+sUJFTijIH!=5&)RV;!ZY%Tc++pl&7LU*>W#DXF36BwGg!A)avB{L6Wu&$R2rx1Y0);=KMw{Vj1<wq&|0BU(cf_~cJ4myO(@x|{^t%ld{qHy7<#uMXH^zL=fjK@%LB+@K~XW%v1k5lKSJE}0{sFSc-fLuC0F{KIk?gi+W?fSS}eC{BVmU>7Jt!*&>Gs%VmU`0BVluH8H34EfV<_-fQ%1PEQF_}WY6d|Wnl8>CzKA5weYvB=%Tj~xtn^}a4+bU`UgRMia?h}fjFbCGzj7Jhz7cyX<gpP3+2(z&pdsn;!$h6uRsHO;q2bup25~8j$ce#SF%_sSS1Vc0I-5_=6MU|ZV1XBM+(JJKfT$L=W@s3(U%RtxA1+lbj+QYl_*ea=3B`69sOM#3zh)j}c_R|pm3uqMnqCCKM^07Pz7&XD9F}uT}ckI<(HMBSmA_+x5HL?vmiYFt<U&RNlwD0*oLo50$wZdiLh3eVW65?D+vT}P+nxJ>DMKh_(Q)nVsX8HyMBJL`dxH^He*$oX3k!WY8ka2MxriQ3{xfvA|AkesWTsO!!YuOk7hO=k$w34+hJn{PH5pe%-OcZrNqwq&s0kK&4>=Ax;)e*f^muysXuZ(yR;**^O4hxVeMZxgo^@s>la2*6FlThSUbmT#~`S=EFSFt2jPEp63WOCw-FcFYj!a%3<P;Rcm=p<J<1q6nmN}??ZrnS+C1hPAK3A34C>tU9bBP3}tSF;5Mu8YAf;WK1uRxAy6`UF@e;#%<lG045&e1$D7Aw{f`&XFL2Y$5(ZvEp>L6et~BEmRoA)B&Ic+}<&uaJH}E1_-!f62E+cnD%^9IFk;EcPb_VZT}vyWx_mpXFWf<@~%aD>g2weo9$wasQ@us^xCTUMAxKu^Ie^o{pm5}3{6bc@&W<KJJdwV!?Z!14omSjifvfF-haVjwTmp>&pvl2DJZTTpOq@1q*z~<Sxl<d5#iTfA%VajTzx~{$T->+CdV|@qqF^3_)L66r*8&R+}IC!Kq+LzCx$Ed3zj9_5h%_w;pD`VYF_k}r}#@f+A&9JbA&o95zNfYd~~1ix5b94vFcHcNQG6q7Y%Rx0-DX<aEU;Gf_^iE`L>{oT-wNkt%h&E3*8>J(~%p&>B1H`#0m~e&?b15k5&f45Hmyo+X>wsD|dQ0>DQ;#m3afqe@SJ`2{N(Pzgw-HlZy-i^^W-zP1^nsLh$`Aw;hJzO&ooQQX}`8=AZXd&!Zsh?(7=bE>dMWpYUgq*%Ik^$raE-I^W|V4o@VcWELs}lADco<DnXM?~x?YoUktiBkd4sRznJBi0~#goCQWfsVAuwm&rQbR+^*u{zZ#|%?meF66Ra55i7>78LZ<Rtb0b^B(Q8?x|^?>OT=9}@9HjX*>H;t6GEeHT@%a*y;^RsIE%PN1xzPLqB6?-kEoa;0FOcPv18!h*0(fC@*y|~Z`gUoZdD-~ShZB{!Atdo3vaP=)A$H;*Nz`J;`pyiAy{DlgAMczPJ&W2nJ-5BMx&zEfiEk<sFu$&NR!!~vEafKZJ_+i;*4xTywlDFdwV7j($}}JeYcfd@#PzY|9*Vb#{^Q|+_MQ5oQT^&;BbD5^8Ge^m;QlDV?%807;Pu8D7Z8OXHYGFYkH~)9^9QgZDE0DXXFb)3phKBH_mO42ac(Z`9>+TteW&2n~T?OIq6bsIb}Cg<;af+z~LovC~szSONsLK2^Xv=!Os1UZ`*IscmSBr@aqGO6f47C^87O*rU1e<f;<c8u)5$!5G6~(F9`ta6VdL2I-hHHZMM$y9<316CYofX`ZwzEkC0O}3TL*pQRtf&8ItY;wJ8BprSVx#?q7cf93(``Uz{gd*I1R%U}Y1A&?0ggGI(%H38R8Ya>gdmcRjFp5aNEuwKC=5lVIlv*+u2R!rUow;v<_eK86Z^`RUj*!R$NZ8?n)&<CO#*8`ef=0U5U-97QAjuW!z6fSg(2NtqP@AVb>a25RDaOD0toRRCb1qccxSfwhrDx()yc9<fB3+X47=MO=uiJnc2lA>$1_f&out23qP51y!z~prx=z+@2U<mB^e}*=+fIJ%sxO?ZANnYLEcDm<Gm1+|wQJeP*+^0b$zs^ujlcu+6)t`ND4qW{CLNq)Tj)Fa0!zi8hDhIvY$C><}f;aA`LxD)^GHg?ky#0%EH0D%u);tCUaPzzh%M4!y-9m$TBR|5*nzAL?(%M`KP2D+Qf$ieh$={sw#Bg`5-3m1>eI_;xotOgu&iJa<cWzYo6}*e1WA;rOEU?))G)c>FKQk?(3B)vp#T+U<&yzX(6KL-hwiWj(#jf!mA}vyM5?umgOp&rgG>No|G@0S5&+&Hm$l0Ga7<fKBYoH0k8qk?TWwU3#AtCr8G1pP-A(WV7`v9d-79R9Ejz?6k{~xM6KKZYa5HnpUmO;Saw>=RC#3>A(ekY7R&0wyrSZV(4lwg#2iHmm^vcerkI+Ap_KVmKn62k88zpQtnM&1GQTqu=@3D8C3g`BNBgM>!!%yXKJ7uxqbqY+|8gELS(g99j2<#&q$)0@(^}IK8OpXu^w3K)s=GA49@LX?G1w3qEyGe5{J@nOfYu07Hg)ogI0ILO=}PLq<c&3kv-p(&nm~&B)Hh?d(k4-!x)h-K-_aQi{@#~jW6pn)R&UBKPpsCtLH)6KT1M=Q(vx$N`Mk<h6+5-j^;zL8FsCEkyp~n8GXTU<qT=w-f|%}(g6XvDwX|$`e_)!CUJ^B94sQ%92eWUL$~DYlc<*b-&X7x6hZ}%=R#L^%zEDWNII85Z(7`@oOt4{9?k5_lNQwt)}a{ApihR?W7!-eTcqnsuPKWqFoqlzHsAD!=5Q)1L}eeuKA$wI7;JvDeVhXmF3LQ~4z@nnrK^<d$!dAt^@Ps(Oq|w?6AG7jS``Z}`BR(ih`to9yyO4EmV5rotJV-(<pAVj#V)?0r5Iq2Tfz6{l3=W7F;fs`zM0(0aPtV#KsMaUa0#Y%YMEV>DgdR65&)OJ+2cl>5kk{SrdALmlo#3~I+{m=LrcC~EJob;Q0aIn?_~zPx`C%v-Skw$@`mji3(t*(thSm2)+Dq%>8x^NIHhac(@<c<O&<$&iv9)A7|~Sn-jH8+4?Rd?GvAsF`{rt_%H(r<vGc(~LCRj6H^-?2a=)zGppc>&YXow+DHJF)#0!UCxXa!_dr<PWYq?xtS97ECr`Hc-WO;0hwD8~P<-mgxT&>n)OEfNG#qh3b_Vh~m-_(?&$^HScdlZkjac$S98MTOTS4gx`e1~Ab&YTF&$U&y<^*Y_qfb7jQ3WReNJ}DIG@u@6ydeiMxgjRo^R@kLG4He}-wQ@Ir8{q(DRFzGt`W5%waid(KVuje6bu-LLVrBXJgn@49MYQRN+2CK8=Y6lDfa!mJ2}*@1BFQP4V%*i>kOwgx8!#gG-SWClp`?-yJz;t+>PBDsMqYtmpVtdbVc{+NHP(SjV%P-6lpy8wlZgeGy)R<j?a5k5tE}2c*CCNoa6Ej2;BCW8ZFmAk)#J@b8Z5J8fif!QZg#y6piAJ><gVwoFj#IAHN4;)#aq!Se{w6+m2y>Ji9Qk_PaHEL!FMegPJKykVU?xH^Dd%115t_6zGW&EQDggDl_kn{Nv&_VLEkLUz&)A@79`nK+UUIf64?$!kHLeZp;7oGYw08Dm=Bcb`sC~Q;HIVDPwl5S+(xLyhn6&VQQC!IRF!gf_+f2PZdBVL%#Mq(Sgi>*Sk<oSwVqj=E4-(p&2`}BBL%o(g*u_394BvGgP4-VH@sVtaKfnM9!Z&%_sys`h?O3Gdcv8S90e@w@i#9aXnF*_eIZ(*JVsHtSuPP@7P<|u?XolsBw;50Hn+Tw;bq&(1}(R|8e&%#RYNNudBmK4PUCt}Myn?gZLittY}iCL6`!YQ4#qx!YTJFn68K&y0X~tOnE5qu$^k7H^12WP6S=zSadIgKz;eYh-5^_Dp#MtF^vF?$__=?}C{d+G<eW{W-fxvz_sj{ud=%(OxhM$*fK2#X!RLH2k!dV}r?$pMyC+JasgAxHl*VILs%GRSi<4o73c9;3hccE<-F0r&zO<!V<ZhM1FE>z|VuJTU?%Zn?v)g7?HeKum{5Y9Yj8*nmU>Xwj+{?e!kgLftl_B&`Y*Q1dGRe@czL4V(m{8@U`BDNyru}^hQxxewD3D16-OcKy*R0|n+O?RFGepe&vc0fzP$r$a8O}-1^QAx*WuYB%?jWWR-29<#y(p1QBH(hRt^0WEm|4intID8>HRQS3r2guQ9urXK2&*DYnp;TFK8k2U@XQk_dUAAv)xE-3_v_x}6VuRCU~zEW6)WyRBEcuJwZpV!D0uyS^<i{yppDA*m*>c8N=HHlII!d2-R@~I*;LggZJpRGG>6FCNW-5SN>9_#PN6xc;IP63`tQ}2gpiLiui85(lv8z{!Flh5*R`h22sTDlnZ*Egt!1jUoETfvdDLE9on&@5n!&G8CEUEE@I|24HT4b~jEnRywXG8IEJAD*u)J6xAy$fK&?P!)+rQG-hu=<wlPf@l!67h(dZ5Hou;ZuqL$dW6phik+x=v!CogoF|o@b~chXkVUjmn`Uy%#esY!yx8#V~=j#FWP)xdwoXlzSbB{t4o;+)rUV|L56dx|#g!d)H^4(^Q!UD11EnfDGaT9Vt-|t9M^DXO4xF_g-=|YDQxG*FmeER-xwYk6Q(yM0QeUUD&nMc@0QuJdCF{LG<}b=)!l2YJNd`f+U1f<tNIEN^*r-{GG!(IAw@&fzMS{XS0{yZ6&mSZ`uIMFBW{wh+KUzVdIt%%$N~S)MBwfph%mw$L(l1AdPREFAI2FwWOTC#%81F^95Z&m0BKAe{x?63F&nkH}P$eTx+?IN!Ss^RKQ}qOy1Ix9d?27LLmv0p%P?yM|nFgDp0gcStIV*8mp{!spFX-*kO0gmr=t`h_CB2A%QeH8k~DW?`JM|WDX2-Z4QH@;~DeA8ww=Ma>*NCZ<MgzZ|W=qYGk0HOLC%;&jx&4i_xCr>Fn<n*B*kq@nHnmZdIq=4*QfbbwoN5A2m+`id<*PGRQklOR)9l$oLDvbrzuFM3j0SprrFD1b<*Pv=TOi8PUe)4}Tp$kj;%rx!D9YE;GRKVqrG;@@A@Qxb@Q{VGK@UxyeJ37u8_OJw{?xRR?IG?3yq51o_iJF>>jby0>>Q4)kqvOJ9q$I$IdZz^Qf$2tiw9_2ZPMlmkl3yj};=WbeB9fNKO+<iZ;ASG7tXMa{4)@jZ_}nCwKNpyLD6?%AQ7-N{U#eI2MX2s9E2T3g~l`{t4yHJuZu2b&AkM8E{ghFb?-==pHn-$N$(MII#IvdwC^#d190MW2p((WNRPJCMW1B=+R$1eM4^9Q&NaV|Qs_ffLPBw&f%g=8CcYlM`t5+_Ggv`C+QO_H*KFQp{KV1Ds5)G8#6*G(P~HJYZ>-zvrVI^{NCK%GtUnND)qtQk?@n=M*|E<9Dlu5xf)^k5cBn%I+P!gwl@TM0s6CmvAJmC%bM0SUOqG`4abrI1gZDg^%F!F_@`8VJ#~sOxs}Bgd?HV=V}HJ&%c5JLoNu_A+fMHo0*wJf)<-?Rr4XV_EQ>7j-4*AX~e8<RTFQ9*P`n051Ov`oaz|oEqE6@H?rjjGP|ybFb~+WPVXKZVd`DAazTpk1!zp*=8Xt4d@5nA9~ZPN3HL6*Cdg{D;6$s2lP@>b`5-@_dyzoDQM0PK+Hl%>IP}0AnMb12#vbjwDXEq#t&dXpI&`YAaA%U1pvk+b7cbVX7o!0y)><=C=f3Jev93-Eonj!$uIJ}FrLr3xmQG>q2_6gebV=QSf#vnkE>{Fc3nCP%cN@s%wtY2ks{~g!#MzFxph-?8&)s8)5F<@`V0+QV&R;mfln|xnhUf0K-ri3tdB%LhP#|o5K_^Ew5rDUtV>w=P*T>*wD9{8cQ|oo-<qfVj*swpzV`;L|1P|%S9a;hq7p1tS2p+{VqaFr4D2`$E4xkuS^RLFhwmo_13-Me6KdTM$fiD2QUqCs^_M+nKN1i6sgH5SKkEc$hG6C02lCqazD&M{hr5w$mQNmA#H*bQV7qw}}00hXqB7aB`F`N~*z>p9N@Kb2a971BGxqxJDDXzqY#%Ukp8L^a^D!?xH()aXS0YGE!)gaPxG<uB9P)U~{06eSYtg^o|`wLW5=>qE!t&AIZTWjOWJ3*$5xpDUhX6E;Vtf)J?`rakn4^X%i9=SjOV+kdB_0TX}_@%-oO6bWMz&*3WsfBTLMjxuFB;aj7*=W7*$xnl@nmSjds~A*88#z?uuS}Jd^p|lXB2XDz{ieZ!AHu$AN6yM8Z65)y`Vea_3|);!>G>)qL}BQ~4(5t&#pB|Nn*PiokzfY@OIg%Bl5aGYpUTn37E-VC3W$8=wTa^wjgFVHaFUd;-X=hmP@q*oN88h|t@<`s)>Jk1)B7&}(`Sx;5)*lxYLr(4q}eAjRMF8S&g#}lg)6V>9L$h8r`)d4FS}YBss}7(Yd|6~yg_hd6Xcdeec9lOclh(<(cCO`HroU9(A|*(B=9NIuPfwfYz&;nKSm5WHEt`G6xH>%X#&+ItZCH(^Gh*?1vb0}F7=_2*viaRH4QdG@r0>n1U2DWy9c*Oy$6uG2jR$N1>Z7!N5m*h=C^I_l&NEpb|I7I=DA?Q-{WEWW6nnQV3eoZ&ACCqSIF4w(+X6Ip%d7c`(}fZ6pjSmN1DkIT*QvHUB?T9&lwRC5>dEfBXF>Sx$i6r5sk1#bI}?o;)DAf^_DOK$0fwh*+?60A6D!UfV>Az)sC39pte;Bsg^<I_>mNC;M1mzIrHkTdQ$d04LM2LH#7YA&G&HWENX3QpOimBnCusX-e!hFv9IlIqC(YW>=#kwcAD!!9#=<;G2(@Sv$ee`Q~X8SsyHl2x#YfH7J{z<`)u#cN$Afb_)`v)m!l>xkg}p3m0K<Hb0{@fwmuTfR=kXmvd_A@ojAwFEY-E3S2*SR>&&9V5uwXo2d;JLM@_%jKy-Eg9V7=w4Zx9PR69VNmX@nlM6GnB7Y{A)rK~Q!s3<7IDlmY!6BMFj0{4Hsr2t?ula`2Al@!4&MbsrIFM9MJJ9TAUC<e#PoDo3}NNBGu;goqCX@@ZUL8p~xG1KlNqH7})$_T6V&kOCVjX|6!6fHw${wB=O%FiXE5i^wKRhAIbG~wAagLtV!5c+`!8K1iZ;^o?NkX#BUVo6SsMo>mA(&*m@?ZOj3Vj3HKT48uQQq&!4hj+3b2@;4o`qa<d1^8*O)bLS~JMBM2k)g$<ug2<$P1|H=ofn}F@{tvKiV1{Hdxw;`1!5xx?AY_&C{0Ij=sFx-*TwE%#U6i?F&mm&Uu%Ok3qhnCVzuucbkm~c3H0Y6p~}96b`jMd4Mm)}s;Els!$%kEJq-5hccjc4+PV^^XQ!An$Z53(b7R)G_2(CU>OEx1SvT}kH1D_Y?W6PSVTz1=IDyOjSG1WNkr7N7QP*H)zIFiRq%qy?bN$8!@bEu3<9*d{xJpXGsA^b*f4HX6X<#}O^9m%aIr%uI!{E6-nJInp)~q`6!#s6pgzRWr2n<oAdaLX*L@2pm*xtHevR55QfUKB57$#9mvm-j_&Z}TktaWt7w;(+K8ty?dQ-z?K{w=FU4Bww*#)yswkrF$dM<WjQq3qoZ*h0`$EY(l`oLS-1qt@Q1vAXM;40afD0gn&*?)J^~fnZ<;75_$pD}R&DsAB^@)+wU0r5+D_L^s#K@eLz&n^Gad-|F9kVOuZ_9R))=IaMOI$qWNTJ+KNrp}^fH%mNnpFFJGdl4sw!wXk>4lUioI9)cn#PWI%kgJctGDLV|><cCUm$G7n2GGc^o7uXbaicZ7nMVfd*B<<LWG~XS7mG$2;i?H~o1a;0qjf{)!K|4%mjA)+@+>V2wt6VUe?d~;+JfL70OHM@tIWuRs1Xq5**HRonaBG(<A*ljnEU6;~E;;KV_B}DwQ53$VBp7|{$Xzw}D{%Q0VQ-9?xS)Y`g-(=_)#tFuqpf3{L;<oJ_7I^#+VoDymaQ!jr7Yd2q=A`fsRhPzCfR>xy~29qLlpUKSP}IOBS9)+yc8sy8dG>l`i`vd_fi@DS54_-4N=NqX@<4tf}Xx|g{U{kcM1UwcWm&h=>?0e!bg0#>zB}I)1h8LkBih<goB*e?|I#xY4VDWKdef8;aLDSfTvyZN1lsXrN%(%4&g=MiqS<=*WeEgOl7dAS%nI($NSDVfL@8~8u!j2T9}Mrqj%(DDR7boF)l^X=K?^=7^K9<(Cci8%x7=P9-M#7bGr|+MCX-Yu2<9&YMdL${>@x;2mFijBW}Sx2@YbQz5^ol-ACY*o|FFTtO=4jA&10H5N58m`V9J#+`<siOWnQ$L|j(KY@gkvB}Ct<?8u0V*Xq8*kDvE$|5JJT4=#j45T=H!d?jajMVEe*-nKITk|zRGZNRl7gOjmm%X2_M)t>r+IkJMxbQx5nZjdwJ;j48`ITCtTSjdLp(zxYqj1$c?%R)ES&u21dgg%J`Gr6G5!Utk~lrKf6+=Rds9K(a>ShLbGs?~Q9P-A!~b3*cww?}C39u_Rt_H!I3pddn39vCEzjcL!s_<v+wTH1^-AGwaq)mn_ql#R*A@twzsrwM*(?(Dw<+PSjYUK>|4mm|QDp9^9`C};X=|7Bh`BgHSzOZK##-@RPG(0e!Uoc!OUC>MNy>DU-sWJP?p_mVI;wT@A#KyTiKt`D)y=75?0B8Uil4TD}LfVt*BIwNJ;qp?R>Il~`+hHP>R5C65L37N>SVXBx<jh3*xp=5w*rTc}J9N3Q$oj9FN_8AZ3`Ox(2f~1ftQc+x8`J|-6U9TE-MIM;?Hd8=u*XM_?IbdP7s0w=k=hp5yF*LlYaK}<3fwqdu9ANdHU?uwgW@K}RkLa?0IE(S9br3`Yk9T5V9x6BJ^f)zIt~9R2#)(m~OskTZp9nl}jo49VaJH@o7Og1V6&a`$Wr-YIGM}H|4D&l%6`h88P`9GE*gtuzqOL^9@}*wjq4RX9mk7JFkxx}jpTPj~_@Qjq8I^kj+X%s_T5KVXYxrd(pw5^$n^7=?Lk;2Iz)9Ytr<c<kjIxyc&wt?-?m{;4lX`(;p^^H%Gw_>Wa&TESMdM+4<RedqLnpI!;ha(%zAgdR92(&KERdX2Nr;!m`$i+&axR~lz2I%F2uWUnUR5ejZ~~>B*BBP_<vg`zrDo?3i+8#llU~7_sdL+i=j4U*N9wWAwTcRtow&)OZ2L%lL4a@;l1%1XXPf!HF=MY`R~#+v@xwXG1oiYc-xwQ$mU0ueS*54uzUYFQg?y0yftGTnypoqS4j;g(#@)O^LGx7${Ot?x_gCcH2@WK{5q(F=PMv6xyW)F77IY%!qlt{CYD3Z7kap#96r1qG*>K_Y?yjKqBh`KSs?AOPIl&J4kuUNAn>ligM*>^ejDA~>vATrU`+mMD)Z{N{9$S(~20AjpeeHh<{RO-@I~VJ~zD0odEc#k;UsO?VO$r4s1f6A)IT)(?Xv*u_W@~k&8N?#LS#sYlGY&Cli<jFThG>FpX1-Qw%giX`OUhe%lHmi)*;ZabEL36+6}qmP-R`i;;wuT4n^7fmW;6k!I37;h{h{#VIyokg3$(?HMSSXg(6?tOlf_Uz`l2qtIz8(R1Lc&HENS`+_BM`Hf#DP1>HIcn-jowIMs*<^0iKnK1(L4wKUT;CB|2jUF2!TciALQX*ea$Tk+WBC>tnS_`oK`XZ~s?_<F`ae@xII!*AE%T7fZ2FZR*@Sf#OkyBwe^a8YJ0^=3g`S0bf+s?tUPD4j#}?Pp!7yK>3u7I3&s>rf6o8USnOPvQmrX0X&k$(<XOQoy6li9HzTnzas&&MaYTT?9gb(m_CpOPv?VJ*<3+fYFB_hDH7Zipolir!wxJw)Z*doJH4qzup^s{!=&jU{>YlKea=ow3Ru74w(WT1mDLzx70Z6$nA~Fw7X#&3JMC!H;?apqJ<%gX$AKY*5e_{n7x4@CV*j{iEhTEIs8B^~<vU!Zih>2s0>N*~`aKE%_?M9BCv}e3g|3rfYdEsqWVp6~ot==fn7t)iPU$5AARBH@BrOORCcvO;eUnB8&?TNWGqa^KVfoIt|M?6OnmC&bhabI0@Fh<e@C^cr0EOQ{<6;UkRDqR>b8Ap`fuu%uaBQ|ih~KtrFX1?_wn)PeU`~)ZOQ8$S28bAy$di#3Gk=(29pvLM8lHv!i+!Y^)A$Sva|F(fE>FX2q|S}cX(dsMUjTs&j~}6@x{Na+Qeu|FAk9X^z0(_q5mW|1w%baXWw#+O#BqXy_~sng9xo;<_3=)Gx(Yy0qr(FP>dZEc`Re|_0g`yFf2wZ*6q!jqw!TV=S(|V_vIx}@w;Mbha?d%>c<@kVuE&GHMih`LUNNR!a%bkn5zf~K4D=2?^Jn-6joZ|(@y-ycW>G2ph2dO*!``7cClbm5X%&KwwIc(kZfD5x>#5gmP~V1-7_@pVFqRbj=aVV^dKz4W51H$TNSC0Oyu>~=_Rkk!q!{e}4`WKbbsUjBRKBUUSsPGalS-s7^*<Vtu6#Vsg(C{2#eb|OV^Rbo`oq|-733k<l-+JgIIMp$cf5D`<Pw$MXka1|Vx-F)Vli|AZ&XV&f;Cr+^SyhU?GLoEyRmWUZuyK!iX$PzYq%IE>Qh4s1I{Sj1!e(yadNRf3cd1j^`x)cGstUKC>io>XKL4MahrM+xn@G2R*cGU%wuTFlfPs|VX<uEHzU5iLJb|6HG(y&lQ+stZ4c76&aA8o9EARJ8WKbMC@)p&(ltl}2(G`z!|*vGYb5P;n=K0!>MlhPp_kq_#K|Ajcng04Bj3Z}sKmmp3OQ01HP<j;wOsXwD4}%gW2O3ySm7NDbE4BqLTvxG<j<;E#n<RaC8LR#)!$b*4b2r{pmRr;IukycE$!Jips4^RCV2AFpw2DnCnxy+%^@_5$otGJpg!zSO!wDmmTblSGQU~bOy`Em7!hEOne%o%eQq@Pe9S635b+bNLw^yhD@lR)(hg!&1UUmJjL?XOa;oMGZy>2CGI9d|oITK}{%yOp$H>X^MQ|)hxIJs@1uwpAm+Xq|?%(((Eut@U*Tah7lQ^(C3+FE5>i;5iz!>ZaUdXW`$wBU-p508C-OjFTv7b{Szwf#QHEn*OjFtTemyVMjvn7?TdnK}4FL8S9!H?`BiDNPAMFtTSDiQeLSy-qu;Nwsn1}9ZDaNC_<1djl1KWTFDF+;w&a9KMv8kkqq_mAC`)(<hK1Cj$7$CPr*eQPCC#1pVk#g#s+tNBv|7;(>nHA_bA8eicTD-4F5kk*fC+>~VJrm6##x|P=Tu^$VPDU{hAg%$nKL{<5xN1vh2$Ttc<AXSb5Ma!DxH1I7j15nKTi2QMAB8j^CN<vJDKd+4Kc@KICUP)Mmxv&p`s4dx&8bXkcgFgLFiOOWYDo13(R5VcH{z<$$nIp~&*Eb(l1I<ZyA8W`-T{R5;nX$ZmwY2Xv{c8P>BBfS9k=c#%2Qp)T5`Ur>n61#L?3yk*qfo{@%6HZ7dbw{jMh%qfXRjpA8z`g?<Az5(uIQ(eg++yy=$aCGE9@LX&GSU{0IZz5)B7%%94$C{nDpc^*#8I&RVuy-S<%cu(7DakLYmhao?K&2+cd))g2Mqak9f8rG6wKXtS5kJbc?9&KN5zs2ki`KGFlTxP5m&%3*{R6n*gxKiY->r!ubsN!q|WdAuF83*ar)<%kG?)HZ;W^2k)L#+V78OryDT67&Wk1VXh&rQuIXkH{@Va%=+zO0miuwifdC8ktB2XK1x+laRk|xX2v4WCo#<8<BnKAy@MA`_xJn}sGwyUnFgNxP!aj9%H%gd*?H4<n}DaNph-i2h?)`>@T+AR(iiqb;#vEGNdj+t=%ZsS_<H6T=(Gv{?IP^Y#zm4%_5r2ouW^e*EJ*X7Re>FRo@(bl0oe2{TH=q<2*}NZ3dUPzQ<?cChH`*0>{kYwSqNMaMJ?Ss7RpmYBEUu=v9y?iXK&%6bB$FDIPm(QD*JL#yRCs?8Qdr3S%ck$_XZ5aHGq^>umq(*^~qfl!AvS!$~miJkpnACEIyBKGi{RWmrSU<beP$%TA+l22K_f1JW(&AvU`hQNRSd?%GWY=>FIB3$vA-jcPM$S&TUhCcD_aTvI)}a4)d957deO&`F3xfu?AEi?_#R5jvMZ6I>6|<!n1``cE`Bzi2bWw|B>znH~l++?OofV-6^2-c!^L3PLk0_0W~UUB4^3O3#o8`Df&i530FW9OjHu$(4`8Ir34(vZsNSE1}-D{aaw$h*<2Ms&nDa<Dpa}9ieG;-U_<QvRD@5jS?^L>r-X=*mSl_qHd;L4i_v22!4Duc0d@*sxF|D;yaC()=}9Opd&-EQ18itm%+-b-QCM0PL6K>i?Fj*Y(x<)SWd!^|6(4Xaxg)X>$??*?Dx4Fc>nFo4_hoaY4JV!PWYs+5Z<F}<d4!q*`mnbXOXtenYTWZR*`WaQZ5&3N-7(w3bHfD#k?RhW0fMN*_QZJ<d%MGFoR(V6gI*A%qYj1i{-|b$dyWqz&iHw>)TQ1laO;t|ZDoBM1faa?x5H-p&GLhW=NSh%yQkwlSuUXHO|Ej2xpzBt&xKr|iIrV_uG}mhcGmvY%#j;(u1cWwajD=hGWcqFAu`4ey@E{;JUR&NT3y4|&GMMfA{xoy*{oQsRe_E;4h`%govoEtpi|9`4dhk(QpCXVi6bI?EltUPBB(w+RNhs%r%pMw$x-oKpJlnXMAYn&j4%X|@xlN=97Gq%n1vWp0~P-QI+PF_Kj4sRI_QOK;R?*YkjKPAqye0k=m^!e_-u4!r;@m(4P|1Q-WpX_SSk?BeoL8BN-0V2%|_^g?3Q7MnKOe!s{yS6wgDY{BQHdWjDH&I-mTBd*%fO=+Wbq2ip7M%655M-(Cc}1q5dnSDi=PV1w9iH8Y3E#B;r+SWI*1`&L6W?F9cuoO%?yc)W@=td#VJor+GXU&+}X$c}t>7l2;k~Seh@})L*O*3346^Ml~GJwfSVc4<h0x<Atz{=Th_{-x15j^As;muhd;+SB9!Y6Bi`8kht&yjD)ICJd%7XVwI5z4Vg?X#T?^{bJvtIVQfqM<;3;1>%bwxl=nnTCS)oZi2}z&8IVj!b7h_d3`<15o>Va*(XoK(NGVkTQl@}h*A<GSNV=p7K^Zu);xt9l^s?!5NDLIJbQ^<MO0m=84QLh4orUfN1~z>d*#*Hc#;l}Ta4&A@AbZ)iGNFk&|EtCul>jikl9FWPMBXR(CT>;i+{B~;VZ;z9Q(d6+AH_s=#a}bqf>Xsq9>NqoX@d(hy<m};1r(eS3mz`$A^ko!goN}-5er$QW9)=U3V>j8(_fv1%;M0>?&*F{^{j{ae^=k0$HUf_HM`Artc~l+)>Wwe>+MAYM+c5&OG70)n*%#=1Pt^*m1?v32;t|BveAK2(W#C5X?eEIejLGoK(5#y7zg<Cx5GxKvHj@UYg1<8jZZ8mmX_JJ^7cB-ESuGHb%8ReT=;Gk2)$DD2t5zBBo@7p{63^$Feq;d3BiayJTx{maBv7wz@kF0E7P)FrZcUXS=NYXF6&Ab*-X1{hpnxgzP_5hy0tqFYhKgps>yifvR?C(wE3Vhf`al8u+VIXScQlh^tjl79v>VV{O;_G66)B{*sutNbR^)>jr@3b7gd#$)dP%WP^lCyAr!~1srY3dNMJx14h3NV!{M=v(8gsJj*<`PBEbOa<M2*hmuR7MTkXb+it;!@j2cc@;opJ{+yoAQ;Jp<z-w)U&P!urmZJy}C$Kt@>UCX!J(E$xO(En<+0SO^^65b&<299#)N?k=j2{Pzym4*<(b~^suOs7&;)Cg0*<=(wo%~@@qxt(*meAnS)N><DBvpLr;Ffw#(7!X1V-wS8*FhFj<lL0&ffIcEHfHWd%gADUvb;3XvF8D&;*q;^jGMm+UJf3Zj$K$bR=bCkWQ$wn2qSNV6TmdE+6^UWFXA8vk+*dHKDkNY+`~bqoCS(Z04hS(uE{*6(?=cK1O(ql=l}W@Z47RD5umtH<fD=w1NYld!F8D;0^g1FmEWYoBL@#0)nGrZ?Hh?HWDq<xtV?#vffzU#lHWVTtK&H1SB%PQvBkxjGP!C^93SK@Q#Ob4<7ZM{#fQ-Oga4t4f6(KYopH051LI6fhR2BO?JVMaD3j{De5~%3laFMBxqr$>3HlVx?7^}D{Vpj%Vgd-?%Mm`baaNcA1LM4~a2P+%6BU4miQ&m+HjH$~!9zN;7SO^dxLZHL}t6V5%MA*tyVF&`fD0=Lg&Z@uOL7x?^hSF5oksUIl<hF*ILm=J^vLRg#HTODpf8$WdLs7%4?duwzG}YgBnD|+>cy}*LH=9!x8gqx$F&}@r_BV<T#K4stX60|cO!QbYz6;B5kOn<On24?9%p|4qWl0obCOeUkNFFKbL?tH@g^Wodst}(_%7_=T*x<2Y@giiQ%qPP4-g}!xONQ;Xp4%1}D!s0<j6mkl!>2!EZsu}1<AZ&6U_L3J=)(c%9~M;!1`HW8SUM_^B^3}KE|bh;0n@l88jaLJ1xi3H*WMeKZ9GUIY5}8p6(1EBRq|HLPAQ6_nEx$z+Oj!2*ZNOcnN8bpEagsa=jgt!a^K&yx$Jf8{y(*{c%RD4*Cn^QbNueKYL9B^?o#-zvNE}9ool)5{#NZwZQgBaHB5eOO>&w$wyf-Q?M^-aGnKw=ozrj6yWCduS6{s|;=K9J74gb)cW#}CrZpm$THN+G-u=52<&rJm=G<y-ou93yO;xe!H$|l`^{CI3c5|HVENA`ZTJCy(Yb~qaRqgH5+iI;Ax3f4Rzs_x2#opYmcVD?}ie$IQZ`OTpIGWX<bFb=aar<p`ma@BZ1i`SfQrlVSa~TU;<1{Z4;^bsibnW~99cyRfG4zBU1xk!nA~teGm=oAkk=Rf`!ZZPe>sEGloldo%d2<!lX*zeexH+qtwR5(N87=b!J7?y0^9AU17zm9I4IEPd9{HXJgH4iSnEEOOqDH7hnkR1nAV2`4KmZgNl!yfKfG`w^(lE;Nel%f+Pl*x)N}}fQs1OvRNCpU$LIeV22w^}7N{AW&>G+DgRGkIg|HTud0{EWU5`pDO8$M+q?Z6=i<Bk{!;BeY2^G4SA?J{@Ih1F77nv8`?O6E<{X`F|C+^NPR9$%u152$tk=xDm^KFLk96WP$kMp?71pe8X|vsc)W(U&cD`v!p+v#HbGYaPrBE#UI5k@E`6yTkHn*}NlbNP_AaFg8qhe{Vp^z9P_YpNz@O)@E6^$7HaimAlVOYuE5P{#K;HpHWzE$;uvJI-N$yUc6p9b)}A%s6akIA|Ah8j3MsK=^%1MI9VVbowD3^w~haSe7p|OVYwhldm$zD9+-(jQw%=dSqcYzOT5lUA-_)7wGe73=4sdNZGK3G9n7xpOK!nUkaTr*Roo^WvGhGl+-Mwp!lXQuu#3#DQfv-~R2cU>Ij?#>)R!GJ@d_nQQ(IHHbyycqZ%nNkmPnaM9LEl=Tm9p74s9zY=oj2$6N(6$SU-tT%fSf~idk=U5Sw}%dCP&<*Hy56Tln&Z!~Dta{^HwS0zgs)uo_S`#&r)<cQ6t>%+*YJFLpwJ0VwRM7}xk4yUtc;wz_UcRShn-<9;gmh(p!7-X$z4pQ`t-z|cozp}t_kK0%YfjslQt?ROWnS2e3zR}bj<UMXnqi8&La1dO2mzfuCUT=N5>)a{iHWKfvAUp6X-ryJJH{=j$2*+PE(J-i-@FaZBGr$T1+Cij{6YW!PTt;dd-xLzVz^+z4T3kK9IFO}^t@idCPx9+0&=#5KHqC$hj9myWE1JViETe|re`8)-PTw29H>YT?6>8R|MK4roYDG`w#Z#COUL$@3GH)|HA$^sinhjBGP%n#_Ax8%thv6JF`%`PC<y)QAp-TC=B0TaM7FS|%vKoG?ZyLuH+T<za#2z^w7Km;$V-wzbl8f8hobVTNWzX=CNjGTrw<7JQ7REtu{n|m|ifDi(B4LZ-`n-q#33y)AyC~N7+A`Sm+2xO=#4n}~;)1XIfU@Jl88ylHRgeXJfBbDHSl5LN-_Le2odsR2tM;Pt_62ADy#EwI_*c=Ih&o{tp=uP+c8TI{ZGiOWvCgn#ag_t=DD5Dr5SGEIPN9*q00i8Y8=;|IWC(6Rh@}y&7&Q^q+`&G+^u@34jPqy+ib!oG;QmF8Jzo$=NcQg)2A=wX5Y+L5JxW5f~Pe?aYEOpX07%qH$t6hgtD5?O}gz*CPs4z@`QSs-zY#{ONuUiJ>lo@e940gIGTFp2Fr_t8$r_qfZV$Dbg6Y|WSss0a!)xjm^U@Jr;GJ|r{d)z>%&e*B1K5xr8N1Rd#NRQ$2VK~0QTqRN(!xE@^-PGV0ng{zH%HTL4l0%`I%%nHJzJ}$_mT4(d!YOiQxIZ90s8kuTeSsumfHpieI*f~9oi^u0wQ79|oLhjOYOQ7K7Y*zp-~)Z(c#FWrMj#wbmMj9X#!Z0wF2-u#!IqTw4IMX(S33FbdV<<OO&3t-IJpVJ3?&T?bBxHAS3;G(jQVA;Pq4K*$pGH$3U#HT-M&P@#9{hg#x=dA#Z4za2Lo6;`f8%Yk8`$ZGqW*qHAm?vcXZ;GZeIFnC6-~sJ-k6LN9<rwFD~>xwuzsFQWq;99aS*Ge0MI`5m7psIk7`!UqA<n2X3cg;t;VEwPc7^TT9{HobV6%ycpBT!SU$~pn2tdV2%>!_~SPZjSuzE*08}q(<~y~A(NKvn^2klT-=^`EpP{Fa+@QOCd(6;@^>!KO{U=V@sPO3wNk==jNQAfS1uz&<Fgto9NNs^`&Fgfy6y8EsA=$(5jIlWZ$uxSp>kD-R?9(UARm2rxlDn*_ujRWT#q>(yR$Rtqx)^n@6`W&xQ8cr)=EQYvkz}x+rxslWaSsL2TZSzEJiq@dvN=W4EEoVmlB{hroR_Chm56sSUR~jaF<BAbn%i3U`c@jL|&-tm?S&}orv4txEz5CDQs+bX9@Z#NvP!7$n5!}ze=Kc5nYf_l#cC=5!;-Q4sI#)IpXXoW*{l;8!gH5DD3PJ9{-w>3S2|Dk~&lOTbs4<e-_MrjLLa&+95ETDweo*e|kktpp<59ZzQf;Z2{MjBy7#oMFL^(+vMfp-{;3U!nvMTRV>bbS`Maij~{By@lX*Q5S(!AKaot|QPz2y#mNc(#J-MXSi(C6@cE><l+zO0#r49RWLXFn5TsX~PKw0NYFpv8rLE$9*09$n)WSAV2P_I=#$W5oH?+&-C4btB*Rh@z!c}Fs)A6hGze8v+d&@jYCdA-<WKC&H2D{ucC=@W6V{fMC3H=j9d#bf2*Fo8l6Uk|d`vBzRB_fb~0k2Paa1S8%+YB~zKT6%U-%seczXIq!8bSwE1w2ZUi8_Xc{dZ6VByoM<Q9vh8Q%C1CVa+teiWc;AKX8@GCa@bbefUrjRL0``zhA~HQ)zSJzgQ_pUwbqE9z~)>l!#JZ!Wn_zFqf3QSDAJfi%Xkh;(=d@j^Rd62T>#8T<)E`W&dIbGG@=6{clUc>c<{dx>?mRI8bTcz%U4N*vm$qc=LyDoEmGSWW2qsfS1f)@cb%QmX6ltn6Z(r+bW1nWjSw!;}*Co@XLi@CB~O5^QD?$WTB4J^om)Ic6C}(+}~kaP&6X-D@kD>JGymMzUiS%MU^lV0@tD=hzmC&0Sdd&J0TO$sITsBQ5T5xLuEYlb?0*ytojO(mkjJSyz@xxaM<Nl68qNq%nLLGRGu&!zFeoo5Q0c^^o^&)4fv4B8r|%M8$9*q%YNopIDXn90gcYum`XdVxz`z!KQqAr)*%3k{b=KC$jM^JLTJscjM36pEnq)>=<-_`ls(?YffH9mR|9?qR#1}YfK9AQrP9*Nz|hF}MY+ig>NQZMU+kh6>I~dyhUKC=n;e51TjmcGP;F7A1~jy?ERK1$<`IMbfe($EE0^JJoJ?QQp%sO2;f9M8%`5kshO4VBX4t$%KEOCj6276uI*7(ZgOYt0K_DH>vV~=T{nh5#=k+1h@#`5VQ*}J-M@Kiq<AQ;u5rs%&w|`<u{7oSCY84H~MybS`L<!2!Q@7y!zaAGI%JQm)2BC~PY^PphF4PIQlULqa(OuqT-FI8&-4rY^27G;6Ngk`39s~Kg*HGet>QF}kZCb%`q0IyqV@~zYtK{fGUkDb-hC@WkEN~z!Au?VUbSnY|e=%HHu(eFOM@3CnMMM+Sa)}k%cuBD}HROhmE`NW-CHuEMPiQ-eh2Z=XZVDfpePI`aA&UQxOe}w(PKC}*MIJTe-&M}%;c#ae+!+aWqgIf5Bt1kISPWM0Rn#|hINQleq=ZY*=AUDG8<#YvOQ=3<xL8z)e@pSOK@-G_^Iqv7o(@XWUVxxUy4)ez32JZu0JEi1iGELCgL{{QdXDawo391H0|)5_CBC)QWbhVUP*cf3iXrFDZjuX}NXOr=0BRu{<$x~gwwtU7|A3<T>)r3SV1$>rv*384)=YCi$fC3X(wm1|Xdyre<Pd=#haiog4YakV+v+>egsqVN00B}rH)d#$WiN*;`zXNahP=j*R-~1$!U`y$K>q9$V~pW%D+kCR*!rX1uRh2l!|2)JJ#mYJ$x{%jXF<AM7IQ(h{Kuf(7ib#)_ypowcO%dyj5vM>5J~UqNuN>G0ANLTxi{kTl!DSPFdWQfaNPa)u?@eI(+n+JM`^q8pI4hK=2@lt=7?IPXy^WVOTn5>t|f$nXg>LLl<{L<+^F&f)vX{qk+8%IXfYfD&OprMd@2YSYQI?Tfkq+6#2xMdA*2~hkkOZo_G%d6wf+J#UxpS;_uaPPji|Y(puXC22<_}1N<#U3juSiinwRDDB^wf|Ll|r@+wAUD3skdSHE#>BrPz@k^w5|$r7P!tPBXs2hyLg;uc6*9#q;nX@T?CIJH(lx2ugke!Lx|0={-^wlaO{=m(HV3l(FqpYJ%S+Mky%;dY!YyH;Cm$ORUq7O6>g?yQr~}D{FfTt+}c+Wn@nnFN$WUCv(+(J5)}KYkX?N>4n(6%9<R1EuDE{=<CUht6K=*oaI#3kb7ESXOS0!ttrp7WjX$QyGPtnI~o>$8Rktb=<zvZ4hE?BK-?iCb6B`TOsbFd!Z22HO9O<XFo~rLhc-xveN4-z#1eycLgqsuoQ(+HR-)y-cX6#*C&C(XO0_OR55u<#v-6h9@R)Hg9h8}gNZ1sDN2X4|2`bB3HbyGH0!w=nz8kiJ2351(RYl)HZo$^xr{xWMT8kZ<ztR!Cnt)K*oW$2RfA0bA-YEcmNfg`d?$kMVW3?2lp02K^s*+hX!>elB-n5Oe`IG-5F6hYcKYf`Fg|>5{H5C_DRhsy`1UP=&SX$=Tj0uFZHA^;ENC<e^z7td{&h$q*nffIy%HCeAyU{O%qpBg|^Uj<~3&Sq<mVs;$7T}E|VuN8wu<p)vL{2;oVEEJsqFd)h6j(?!gVPZU>az%Sh+%#>_T>ggHWHT$H^dm{2n<~VcTNmzkyk-go2?D<|NB+yL=Nw-OzsU7VwOFkX8h7VYWX`)Dvq_G@zMgxl+iLq%G;`@h4BfJwu}5L5(KpehL7$X<dk4iR&-Xhc~Fhs-1_$hX<-#rYrE5BR{2QSIB^ya0<Pi7eLFAYvz~%;LQBdsoXy8^qd*vt_N(@A^u)qJ3NsAD9bZX?h2iFZ>{#jR$GtfBa=_-$b^Dzvl0QIp_~4qa)|%W+{%-6?;a>dQu8u8dLv$slcWeBn%%SFJ>TyGjY|1*LKK$f<ixdSbkT#&%shBK6<-o-;)Faks_YyclUYZb4w8HBhGr&hYq3otQwJl3<MlI?KrV*-HfAR$g5YY%d<}kEZsA}@Pp8;VxV%p@yj+p#9#z}E#hWFs@G7y!pSgX6eTdS#*^YwO0J4aWWY>Xs!v@j$!y#Hne*p$Ppn2Yb0jZr~NT$zH`X{(PWX5Mc8bNiF#;@!mdBQu7>;~=OEl1VQOW=03RVk9>eyvQ0N4-xxY8xw=Uj2)LLTG(Zt!D_sAJF6C>`w?2~f@O=N?Xv)j2s2Dr6BWq$HLE=lyDWH$$s1=Vk}AsWRE$`Vnc60`ob4WltPY;qBOBo-qr%p}ToY<&blUEof8ony1{8^DTHW<GB({pynD=>0ZStLSGLJ~`!X1PfnakO;Z2cmRMJ9+imKz2Y23cW+K{Ooj(COQEImUqUYT+>8m7_8-U}LX`L2RH~s~TQ8*YGA_sKI`%t_jx&I1IKu3STbRt>9Yzw?FXQD(r{jT0VYTV;slN(ljY^3}B~SkQP*gPV=YUTRKw#R3!_c@C##jl;#+~g()QvGw9!n9a37}Fy{EbcP87Sw69d=|9gYM<?4voOX^Y9g?SHlXChfNg}Fu|n!F}d$};r8k*FZ<))XqNhgy*q8tI<&^7CC*DqTvO;$t$RKK1+`@esrJXfiWK83M5h8nuW$MwGpWd6aTMEth3e|2Ua~63C*L(XeP8*fEHF<(ah}E#ht~nPNm3URTq9u8Bn#s6+#0TGz)Wnf3A`Bi)omJ=!>Iu3vaqgPk*N7TsX48FWjak7)ie%eRHWk_Qa&=>nZ2ZYIP%#_es}x{(7$CHcRe2A)NZ%7$fhi<}NHbrD;eKmpexMAe@f@L6Imd9xX-kNOBiyU0gwXp)cZCuOSaE|&O76ZL!bVe;pv*Mg6x;P9_-IIqP@a6V=Ub|#vk(M219Ax}LTa8)CRuKI;QjK1<WQ8E1`e{Bh}kUS4wBPvhgbeY-&#DS3y(RB}J3h?p{@ZuRUGWa(v`E`yW=pk3ith7i%RkG$axA15ai`RqhTF$@+5224-oo7L>ga9k*!7ubz_Wg76q}^Hc_-ob#D-Kw-!&fk&4fJKOKyl`8pt$Ps=hDYA3o{k-+zKusxDM4Zc^+JjB2T91y{qpD&h}d2zxt?15?ena)r(vDwERT8ktgP7t*<H3wmcS<@I?m5Xq2H+J21=d7;tgrw^dkyaq^|7|4<iE$DuzUkcww_Oa-0SCrKA%egPJ65!cxt_(@<raDEs9@M3V+xf^JUIC<}p+Xx|^VVj4X6Svg4KK{^AcTSo#m@^wFgyVQ;5RCh>RFmC(RLY@4Hd$U>bkkQ7hgUAz<c0T;fv}EJliIqxvOu<I(ew9eJ2}ZUnF1ZUG-FCiKVm3kRzhsckN{}iw&op8;F3hviEnU25Y=nIcJMG$H5EQfQOA)#60VR66Qv^q&;Q79b#Gf%Hv^lf1wBZW+A31~i!n&Ls2lvttOaP^$#pX64kXWhY#jb~An!F!8~BSV1VE2vW2L~w0|zFnsj1g)@$}%Lzt_E0${BnTsc{~eTP*ijf3BpzGoC8o&Bo2n$fWI$X%mZqBUi-9Lu{#!`RHY>SKl2olVSSdZKg-<U&6@Zb})`w{j35=O*B_SC|H6<<L+Y=+<V*F9iU8@Pb?r@m=HfOhK0bgKg$xN7agLOKq@MK>lXw!9YSa(7Z;PSR@OztV3pc2J42$qM<0R07)nKb6aI(D?46?R`5ov75*;Eo9o<3-@VE9{BkP+qP7AOFAy$lo^!Xa;Z?AYiAspuy5mFb24iY#hlDg~dUQL)y6}UA?lhNm#|9ECc!4xWV!5S3m-EBw)B}@U!G%)cdg>N*t2CsUcl-6v(T3iKJx#9am-XHGJVoT7KP8+BVpU%g-)DA?o4Jd#5rv(TBu^AKn{yB)x8AjJRTJcBmWsRgg1})}>W0Fl-hfk0Ik8~V>lIyq8eq%1Dw`YAT>CJsJDmIea@>`s?e+BQW&7+Ky^Ox{*=bsxq3&Xf;$8CEavGYJ0O};zDo}Eg1s}*^N79nuECT%+|SAG=dCtG+teBkUUg<}!JTIi49rJ2O_jL8j{OTw%lVf|AvfAlb~_Ao;+!~0N%71hK&ecL`Bt2n1bNOmA!S0<O$VnpFjm!uVbnd1h`!<dF@<)gY!u_5K<kCXid_N?XJOG|bo>Td2)@k&t2+Jn_X-RZqK7Bq|$7Eo^6T>|N!ESb^=z6JQ-oF$?Hj9qj6Qno*(UW6$lK}hKbSwH~tm6{EurLDM?52j{f8tB|{oRt}Tp;^|PO%|;0*Fi8)1@VZIzJJIU4{oe%UUAbFmKwj#_tz|0s=FTs`^CY=pL7mZP(KDKRX;qAy)p!G+(apb;LP7fRxYaBLzg_PJ$utbV1gLt{U?4yco^X6Ntn`N+O8t_kC64L%1R(XsiMz#<rK|40A-V=gJK#KghUH4t(2F*le9_|2&0Q)Y{(dhm_c~TlGA)zf}(RRgZa~02tnC&K^JCZdhr0U#-PRAB<hMZ!|LIsu5wpq1AqtIQB^G+2B0B9ochy7<m7`(;cC1OHlK*7-@%}c{RbOxGtnLd=j-q%47I}WR5m-LL#TxVZ`H88HLOl4)d|a}gT(R*vb~8FqpSdisx|rmcn1yNvo-rN*50l_rxgW@AzZO!hPH`PRO}MAr^>?xHn|{36N3!iGv=`83Aj+G4i+*X2?a<5#oq$JWDKq4s}-~#?fa}YE&JPPN$^*ZmIKreYbUJ}l?MqXrAVDl%fCpZBOSvQ1v&k978Ig)mSiKosE^l!1*^Q<^d!$zhN0k+6}kj^c@q(mK~2NY$fdJQQiw9lX!0RwdxgF-HRF99W^)Mq-M-#AMs`JLL#<mYUebA1k5_9Rfkku~>fQsSu+NQqF96;+*e_mb@b5#80M2A39+a%~0bqk!k1F^J2s~?f(CEVQwcl(cqEd2%KLaUALBQdZpyuUa5CR=~MXRQ5)qD&~M)DE7ESkQtB(XbmFtR(yXpHgH4i*o%g*u1_OIo07RZg&=>ltRsml&|1yp$4)cmy=e#vB=3itZMaty`3B_zTi4u)qwospclGaL9n|%6$TD0Y}EP4+<ix{Df2zXd7Q2Pr>}9NIa$f8DpE5IOgOLvlp)F_01*b(fIRh$fR~|1~n)lO*V?c)M90NUxY!T`o!|LT^X)50~!bCWzL2Z!4bi!SH8fyNAx}^B)w|h`pLLS4cE)xKIQOX=~}_%qsA%;V8)X8;&+EhZ=O~AdZc))jG36i8vtKj`*%Bmh^WVi6*XNYH0(XnHq)L#9p~wsy?1|sqq#?j6)#81L=?9Lu{(I}nOYXV2sl3#YflsEUC2O|Dl+rhGkUb>zg?fzng;t23=uV4-EhC?mn)D!EmoKCg$=Y_BhO&I>&sIJvl?pkF99&*#gY)E@krHi&8OMP<Btl6)p_}l8C0ffCC9~_v~;snbS_gmtt1`nrcbJXN|1q<wd}ymxfSW-8TiYg2D)2<+8_%;L_EQI5XGZT{;_Tx&>g$K(EypKQ+?;~fm*?Yn2G&3!o~!D>O9kDPPvZ27iVv>vH(IXhD&X;v^yftt2zjK%E*KixglDKTHDB-Y4I6X?AjGh-4Ahd8b4uy(fczn*^6u?AKgQ9VHXg!u>~)sNMx1fq1D$!@S1}nXiYwDg|-zvZX>S*)r}6w&e206V}8{jMy-&a2h6Fezl*KEb-jaPfCCe;h#dXgYi##NMc(bWd1g##GSUKtZ@&J&I5U9Qhi2AK=YtJp{U}5@#}2Jbx!phrt)^<~B=6~13xGfnk%l6I$6?|&q8KE%ncei<>rgEa-xPN>%e%P{9wi-fc0vQl1V^g%0JB?4zhVWB^oP5xa?*sGqaaeY<13OR;9utx^gD}Zmwz9auN*lCg9piustml>B0oS4+Oz)1q0GJQkHl}z^JjbZ9_gp0e8K(4#pz8S`C&0?cJhmy{gc<Yjss%Hi?;NI1sZ3)PQv(uT%rFH@M_nbUba<p!u16@duz%xc=?wxsFHdWmf`)8VsV&R!qvY48xNCaPz7S8U{?yj-ZkH_Jk}_U(A4AtTKT4=Oy`f$nBy(rfN0n09R%kBW5H}oR=#DMG(R1jO<$+)uVGlqRbBNn&Lo9-F;4)D;mHD@jAhb^S-z7_zjX?dK4JnBBRH<yD%pA}%NM53Gyi8!sHm*o7`DO~BA;5K^dAL>M$~FXiGa5O%sQ`r)?<~ZqH0=PApGYshJ|8awaG8Gj{ousZ|_2bjVsnU3p6TF^d)!T{@Rb&wa>L*J=t@Wt3INDW7|_SaYRiky=>K+yv#yNp6PQW>piSbpKqrc5AI=p5Y!YJqT4cDf|WJ9c5=c~yU?<JO7pbw8NB4<uxpEPA<ez53!4_0T8CouE(@4-wzD0vsp~u`S1T+hWoF*QoessKT+=DdMnj3mYoP~zQuaDoS3kzF%dXI)g}~ten)6@qcuRF@uEdn&k{j<3<`gR#)eQicAw~B$W-zgO4#<IS?Mrf&abk)aoIgEDg;coX(_(`-3G8nH+6h@?xvA$f#7Ipp%J^3d)%=%1ORhpDe6FQHla(Z`jr@r47^6{75{YzhAqUtV;|BIDW>&-;#dc#L%aWxA{uom_%C!$(S8x{PhJP9zw*ClOn!l)Y9hIQevLSY^hx<+`Aj@YW*YmScM7am`MpcH233+N+H6n$G71YGB)~KAUd80=_wFrt;$`m3UvzvM+YRZtcu{m8GInglfdinz&#0FOOnsz=M#Dn`pfV;EUC`)L@l^-g=u2MEv2rEB&yl2Jtih`L;L>Ziv93t<!#j-frl`-_nupTz_3PWJjK|)r5Fw9ukdp=Do{j2!AH?!<)0<^Vl1EDJ-)I`sS6wDz}n@4T*qledA>Yl~LP@rtQ?h@c$9epg*sgdlE73<)r=Bcvs;Q)nBr8;T>3>*KOO_UZC97^IZID|SzzD_+C^jR>fWi2jkvmwl5($6y>fObd*Q~z*k2<a50!GOu%Xf67aJ-APJhbjEgiz`iR${A9C)(k|+gxtS}6lV<C<wG+=hZg%moRXv!%+#;X1z$;Y?Sg5`>fM8=c3BkWTFv(%Tax>PYhHy?M_Cjzu+vnM6TQFkt~g}jS2fh;4D^F^G3%d%Mvp$eG<fyeu2SeT55s|*KM|YaZ8hsUKZof4?iX6lra1vLv80U+Ik@I|=<O{wDNi>0k!Vd4&Ol<RyOdM%>$cH#HBa;WU5>&+LDxjiPI?F@g_s7PdYorXPPr#Xb9~JobyZ$%W(wGL6<8B`Msijxmdm>12-+DtqTSD}lHgZlk@(d&z9#FGCF5*b7_Zo4@3Iq*HKTaD6vh~!@A~7herIz=-)j=Y!+uXJu;#6#_`H}HJ7T;My$WIAsgH4+(q~4?mR}il`=(~BO!%3w6m?`0Oi*<H5^SI_P?l0;wO?7n@cDcyhfY7H-LAv?GhF+tyf!j(p{3oNaaI{;2_U=jrxOim5e`g*9W#DsdSHX0;P=_x-KQClWv%qfEUK=_V!=H-KdA;_8!nUcYoWRs-hf6J`UhqnoGUdQjkVuQlht5eR*{$`_?Pk@4Dd{ba&cUo#VgB6khtqtk<j$n0);ZvZ5*dX)Kprl(NM%VPlW<#L|O>ceue?%qA^dhM)k>D1fFFn(fs0>pO!^6mukB3tJO9`(?9~%Nj$lLr}JEgkj7a`Zof)D%KlI<LsbA4QDA^VziH<3i;Xxh!;x+dB%aJRd7_?TPps^yo#749D8CkUit>2Vpb`GFDFf(Rx9?_*dskW9NX02PxzD9i@Rz<bhczr#9R`Uj+N+*E(j1HU^QX}W;X{OUb21AC@eGeYUfRrLEjJ4VtxBfQ#{5<R=?iXSq)};qwKp5ay^93qvk{FiHyx^lgi!rK7{bE!w`4Q%@{siBa61U_Jw7gW;|t=tG1Zh@de&80xVe#wwpk*j!^^pBMq|SEsd%PRphN1Dl*toBlKa5)rW3Wa@+jN~Ja1g#cIAGYpz<y(BhAIbB1$Z9X=~sJr(G5c<!*&7>{9aj8X^6z&_KSxZ#82SS=}wt>KIiRl>)hw6D+8m2|%7e+Xaa~AKLT)fOw$(3gFCYsW0#x3IGZ<=0Hl7CBh>091bm!pCzoI!x71i{&c~Q+02!vWBJUMVpa{@pLUO0a<X!6@F)|GeIV<or^D@HBk?-!olj-A&9RnZe+WYC;Z%G&SEX!Km$KzBx()1ak8&0_n{FNE@;DPTC$CVk6#v0?NuAdfz-8tM{Wz2G<C4&6cM?_`EurugJ~X}jKV){?U=L07cSsY(bmUzrtdXkl*)|gPxLcLPHAbCH2mkm8Z?ENB&a#QpKsJn0p+3yqb<)#&9znT&r3z|l4KIS2v}zxE<W&|kL?-aOMbrb#d4-ZOCFsoI?B|6?IN#2<N&6Rd8`NAicH@dOOKzJ=P64~LRA9>lAI_q$f25i}CZ{5uy#(5?(PM}?9qs^!4bE?N`ZrPG^X8E@%8o~_0ctQNs0gs3Fy<Vzqdl>B=*RL_(&&nWFcf~0haLo8uWRS@KLIa}buCV@!I37AND}Yvu}pd*6IeU3a~h11XjilDIx7H)=HV$M{0G=>HWCw|(FFXvx9I_a%z=dEqJU7is6WY@Izv+5?8Sy?#t6Fr`Yg9+|3Z4Avy%&aHI^*r<R3zo^lSm{y(r>rf4h^wk6YK=Bu!&$nr-}or5iE&aKhkfUw?n$sxc9^RI4^%aU+4E2$n6vF(xxc46h<wpHQi<7u~7fI&tWT2^FPwg-P6;Yn);kcf}^It#q*)Zn}BQAN@fEy0hk$s3X0N*%(L7E9X+@^bAk2wmVPnQY8G}WrKC8YjlTNdg)l2Ir9$%=Mq|)e-Qcmw_C+RGzq}mmNM%iCeMLG<%_?P!-=lH;r{s)l1}FK2P=bXDB?ukU&pA|%YLxqtbI^sV3%8Pbt{OnE|-dJ+5#(np>>U4t)5Ks5Q1Z!>MK1m09m$5%4%skN(?+Vr>N6<slu%A=PI*V`q|Ge?h3#t8-H$ms_s~K4^rgOhatSqkuS!H+gV)15Vg~rir9|rXzb$32CaY*xyPOPUQKpac_)5a2fhv)0%yB=*U6Nnozctc1kvldWhft<4z{5j&wWaNEy0nbK(mlqd)zQk_75Em*o7*(hw;b^*rGuG!fq37TTsx+NhjSZ#{)kz$lz_AjM%Ip&cD9BD#aBItJMo&E8B7<!jpe|6VXl#Ec{C&wupCY3{y^j^-e616f!hCKW=rEL96^lHaO6ufZg~Ss`jVsdfV{ZKdW*5#Ti@rY4ha;=jiMna*gUZYw66C@@Tpz%c~6||95#O*^oXpo2y&+fo!iY<-iUww0zNMsV|jb>JU(BPcqV1_6iLL-&Mxa(LXnYy67&^zEw9|$<vc<hmRaxL2V67X=cTF0yJ3~T8J~#e*o+9x~Td%B9f1ZQ8t6#%#i_lps!D>G5$`GU`j{P0oBwKYvnyR%yCn)2Et(H2wn(pz2vbS&@EXlwCgiO*j^6{S0%JOh<`~=Pc4IDhx(Av1Q5Bx;^{P@QVov%D#47Gn2CKMA3HHplqX>D?Q;R?Z)Kp}!x=dOQYgvk4~%w;(Rpd7#}6HVu3{aPATrI7FtCBMtFFP}C}I_jL<f@bIiz_<56i~A^uOWE7@jqh@N=v1NO-(3tbDu=H-%Z<V$KSZn@nQr=CzouH+gTf3bGh%`-B#Wp4&R`h%y~Jsb6a#%Cm6<U{u#;$Pkyw=AU}|1x+PvPE2jrMyD4uEk0QhqVwXTir7Wwl3i6f{m!kF_3@Av8QoE#4pF<TEk?UIFTp-me_p&DEIMwGyckzB3R7LoCO%W0qI|TeZlkl|WW(Szyf4=rd#q5Hq$^rl<x^7trC-%nAe48!4WS%oN6<T&vmMq}!Oxy!8cIg#dv}qhjIp5%r-_H<k7HUA3@LC}w{)d`#6<kNX~GP}tgWDvuo?`CkX|n#?X;4Gog--41na&1E^s8=vF%h=!bc_klTw95nj7y1dnyYaRxFccnV;j542_xE!(!XtEf&ElywshbnoiV5XRBR^G7MbbO&K<zD>e~*yy>A5sM$wVA*zMG-9RY8ZoH*y+#<sh?#bP2E!2~_P~+*Icvi%~U!|YyU{`7Y_!o9O-tUw&L!?2&oznNJA#fR<WHAP^*VCYlP_6)I&U8DA8{d53mHOWh*Ph$$iHyddX_he&>`Z)HG8)?)yR7RS&S40QcEe23g3kE+k`s>Ucxs7<ZMn|`dbng!G@&HB$DX2*Ol_(+^dUAE2Ea#%!$xk&Wo~@KAI4&so?>pW`>b#=3Vap6^<(7t6%c^V%1*dNMs3wT(kowX{wHq)WEw~lYex@zU>qKB<?i2oNTM9eFI1Y>pQufo$3dza3FypmxGuB2Bvj5vJRF}|^n<zhZ-t1+RldeRebdsSmj3jULQ|^=p{_!_+l(swCWFEIkrq>bP!WyUt88hd)Uq`HSrxS|o1M!-<o+Y%y{eSNap?soYaSAxz84OZ=(TdM)mv5I*$a;nBT5?A^+YQ@$^K4uQ=tc{VEFz{sxy(D`=7-t=sXk6EyLz4+W~Dd;PDb_XxW8JLY`FzF%{zvf3STwUZr44>3Y?E1d)3m8_Jj^HBVQnIP6<PGp^$L%tTb)lXiFw$Ko+GOw|4$^5Fm5!1*qJKWUEOjiTjI7@4Pqmv|h)3vy<nPxGxDBvn`<3J#)Jm~O_zf@eH*Q{kNw0;z4Y|Le#@?3K8+bgTkd#w9BFD%u#A)ZBRIsR_8Ho-++kSEc6TqG8=2vdVKKxsL$FhfbwjtzPCAk46B{$5P}`E28b<?|AdJ9`3`$qBpa7Y<QxP9S{XILhiJM#B6)wmvLk7D%~SqTYX-v<Yi?uvA$Jc^}84px~<F@?Mc#_epEy%{|%wjBl7TdKvm7(iFr-vwxQI*FmaUKXmPO=MJ|epq<xWrD>i(|m)_FLXx!guHj<0~qzn4YA=PEm#Sp@*1+>|-cBC`(yw1&qqS<!Mr@`dc9+$CI{g3Hq+$~4AcL5q$AnHOOe+VnAc-Ib+qRgzH`$7#UM^RmMnUFaiAZ~&$GKj1^XD!0&21}Oeo1G%vgiC}$7G^5vQsX~<l=hoOz|gp>#jRlzqRo}SHBsKBQ4GM_Tu(UA&RM5?JJ&^1COHf+2@{A}&>E;1&w6Zi68UKJQB*bbDwmolAJ~8gYCptofW9O>-({268kE?B<OL|cXob^v0hJ)A@9$s8oB<yJSdorTgbcqGly$@gPqOZv8kSfP<B!lF`tgE!rZ56b0i^8SZDzyzU<q%ymmnDwJ^fyNxyX#n2D$)4m>R~Iz`*aigmM9MfpsUkR9*FYIm0e%<%JRu&ero{m=iY-5-0s`691)Vl#|O{nCPsWQw&$fpgk>*DeC3i)c|bh;yDkkFNTShaOgj4nv71WCEl}b>Jne;2DrG;)3Y80)|5KPue#R3kU13|`ABF_af5DB#7x=`Nx>1i_<KFk@@cW*f$!9+xSCV+Ph8n{(WR)ifx#k1%RvuaxX~GLV4~z0+cYhqYb~R2No6TeP=HWz-Qp)og?Q;;CD;o&tYEYKb=p^~R~nhQ1Q~j~0X@=nS0}JD8(F8Q;h4qQHsP<ou3BzpO;WQ9?H@cxphVXw31N|FPDveSN#n<4)SE;GR~XU!cZgG)oW_Z&rxMD>E+VCXM>rawB41ztd|O5X3BRheKR{$u3XY3b*rK16E-`64_9Wfi4$N{RKz!h+!vNaJ9dc-tEdC^U1Yfxr9Wkz~&A!j}n$iU#St-jYu?kuhg{eTG7G&6#P9Q;}vC0}XWmaAAVVIQ$NW8Ac*|(^n84iN+-~<vVwtrshLmVhsKw>v)W}ZzI^CZMw37{(rEpt7sP;_O_>Uh(c$nKzok=fN0I9aHu)ofGPwJ8T;YzBUktTTKT{SiEr0rLDxnC@6Wfhe6Jt>@)<4MjREMzMAxWRHM1hK*+ncSkv=8diDP{(;$i)KaNbpPWI=izi$BqTc2Vbs12>E0vd%uS{;!09lZ$2;CfoM$YWN^_=drx+o{aE0HpL#}bmUYGHIpJ&Bp^i$qVR)_(DT2dBj@OFr5}38av;#k-7lyPdA^HomRq$VV~gTb>tV)CWxQe`J-p;TzZuD|s^ghe_S=1J;M-0|q?#PF8mD*gfc?!rqNsNG4Mhye2Oto!kq9i;0O_Lo+mH6V@WCe8XH3vY><VBtaBU>Jf_Y5l(DN_npx6nV<znO@xv3&!Lp!dsuXpoLHN33!G)29!bx=?F(ZUv=w9U&v}t}0+?8s;tu2v$)=A9LDL{;2xc@jii>!F_;eyw>`7QN7GBtw*5T%qHq2YJ26@aJ&v9ir$yGorf!&gDn9s-Ep@j|KYHymc*Qdw@E8Ig~{1@S(jp1K;fSIxhgU*OsCjOlu_l--orjyCd_}c(-p9}|lspD#>L1|ZDK*CSfQfDIyR;%E?=*<)2@LxqV)WqUs8~}-g1SH+vDSCl%XfZUo!G#(Rv^rQmBVJ~oiW5d(70YvT=!#~#NwxBJCWHGl%eA1&{aDrj8A^DmBqf_O6xy=^%=j9>@v#L2>D$eX()w)pHBsNwdgGwR`4l;dQ3o}uN*fw8o(@ai1Vq{Z)NtOVeDY$E@g=V%Mvf+>4(DpA&yHT>2If*=bNU}ChPlZgNC!KON!N1$H?&m8L$O~D!A5$iB|i|{4o2Nmw5ZRe5nMB+(KO^b-}|8Kgrq932oi?$Ws|Z|EX>9guNnQVQ_dpoTtMI5)-dq08VOtwsf4qX7E#xrZM?HVKkolv@(d+L_)+a1`RQ<Mi5ci^J-cl^y^vv<c-TLw*ECe%<|)r@x01b@l|(w|=0A4;Q=}LCb9`zA0oZQoLaP<wfjCjp6_PEKeuq)G>A}6zm{~Seb}5>&I`b|)*g)3Mb=q@T@qA|ur@_NHi+u)OJ5C^+EX=o=t*V+xsEWZ{Ym;+=>Su(6a4tP6Q%J5t*VH>X+}&x~L?I-w`CXBS93b2ydO*p<Ed@?hQ~I#COybeZ3q+lf5ICYS7!z=Vasvm=7u?=nrpRd-F-|3zZi4wc3uUc;;`g$O19o!<HNYv=nf=S3blH@uc0+TJ_O1l(rH!_J+=5toUy8|cpURDj_!x%+4YvKQ;H$ufIdZdMu<y6VjmA1iQVSTez|$C2Z`ypN=K%mWcDxoORc%_gFp3Y&i6^(chlpB3ECF{vQSae~yFfpU=Oqo4<XPk!McAZtP@5Xxkvy3Qi44UV<5o365|i(=b#~4lh#Qst9!MgX7OK8=3Ou1y;gp@ZQXXd4k_BXf$&?E=$?wUJrX`W;m;p^tu(pSpSg$COgs|PpnEi<Yl!{A7jv;^<x(me*IzI2QkVmk{M0iux13IfGIogRGe;qqx8L_go!Xni+u(9s!56#A6!ga|}#dm4i3Q@KQ+pr;tR*^q-Rt%CnEAZqshTf(vD?k|z$X@GpYxagwpkN9SJ0}Vd*j_xF_L0WMD5A#;3T48Y5sBeh5_DOuaQg^S{5+zMgrQJCpo}Q-YbKJNjVaZ*`_rz|{vd|4aF}M$qwK1eMykL%qkEO%?EEzcHFN-_+m!pqiork`l0JkIG9ZOk{wkS6y-J)_M30JvrVyIq+giyD+xzRiGL^XCkRc8T(bRnz4A`rT<MLvtul#BPlPk3i4}*(3UDLv<hsDFT+`(_S8+0h=it@6uCuW(30%syN>QTqYA-)MI>{`z?V#p*Id_X&~N!UkMX?tZNs>LL(tlPB39vs}f1~1_mnV17OJ5a*OCpQT)jtXjJVK=Ng(=OWj<-&M^yLuYf1KSN%03j||>$|nuk+y>=M{S$FIf@2tAZS7@8#)}M;&*R@^?eEpZlYz=Tqyt%$`ZuV2%dMd)A6Am_A3B{&3|+1UWKT;XDe-dp4zM~8kh=bs0vod+!`((kvFPe!tCe!tO`}#Q&TvgB7^!AQy>ajuhPkIegUryL~BSl*LBnc?O@0J`X~%499}_<QAz)glU-l=5ZFOG;2x<>3zt$<#3r>Nd{Y!Xw1>cJS7X?Z0+<An<}$RnPT(O56S4K7zDEOlzba3_C0Zu-(9jN}u*4#51DdAklZyDb6ALnn(@O~~{#LwLWm2GT9}G~K=Wo0tv-yi4q`U`QkyYAx&9SE?_3<;IMKoLoiMeQX*lcF!aQMEJ?AUBZQyf~j3hCzgB}UJuFf3a0<fFJj&!?Xgt;zM5XaF4?UABQ^BLhb%e$|5}mglAO<9;Lwaq~d1TwW4cqFPk*adyteS`qS{gbwqtjey#BjbZ?hNhW7c&141lmDYj+813v#pkWLCblOEtyk!#rsE<PbKeXivM*^FYgU-g}LJP8`8>~Tl88U9R7Pj*7@THrG6(^b>rtuh3VS*4A0=W~x_W+5e&WQ}6-*z&05P8}T<YahWQ<U?`v9>crFpFjrD~-5bG=X0`b0uehl?siiN6ig?aWg3vuEEU&2ZXzR#k}_N8te4cjn3Kx{Ux-VcBDV(3@WgsuU{#!O4^PB9*zsyAD-Ry2m>zgbp=6Hj(6GXVdqJ7^SW2kMMKrhUtp3>v#Zesju-jN<N#n#4g7P5FPs+op+DP`6{em%h)t2uOpYLy?!$j>Gs4a><Nw?k&m;>J5mrkuq6oB7#PMTjkQ>nK!o;;l`e*c<990-g)LuQ4B-bhh`_NouzN0fbf<-jPC?ac>B(mdmTd+!hNQ4Gz*wxtQlCLwWAv)d!3r!GRJPS6rRG(31$sfPg^hLB^GE2QPaYX^xY;+oi$Q6CjDq@J~Z_wCm2`FUcv-uva$Y;Kq87#Hs1Ug1$PV&{X6uiNjXLA`<UWUxGgdoIiTOEqobT@d$>6J0+p)gHntoWnfz%r`IL%cu;ZxxObLAnRm1V1Vv2G8yFDcB?m^)3`D?*f4PE4*h%K#G_;8C=b8P5d@fy8YsM2Pi?4nOy}rYBWX|uqtS<xuwZFAVA%e8tHdpCq|5<OT|KorPRXCgx(#DNTs;~MdoIM0P&I1698ckO2+F2N?4nC%FTW5cqWp9l$WpwAqg`;1Nj`4Iw;Pk$u+!ta&sCqcVq3j+!T#`zBs>P%r8F{2-cK9h(v{ZM$d21fKHahI}FAQoexhk<bv?PFFtq7C?$Q{Um<wC=c7rR_10D2HX=US_z83>+QT2C7Q(6d_N{h8!w*O9%gbt&Imr=o33LjZUZlUZH^aZa(fv?D#});_CNu%r?L7tHOM)Ui!4D-tEWG~6BW(NmLaEYG`IR3H7>JmInn~*OQI?PhOCSD$S>O#H&KS{RA40Vp-%dn|EFPMt^rUz}af08O-~p5D#BrEE9%lEcaBBm_Ha*0c0_~e=o3aZs{*)5huQS$82e2}sgqHN8v1xu+YGhpFyFN3CY|)gJh@VK>kjQgrl7r+H3NnHm2#|Rt1;xHW0D&ZPqPD=~=yB<^7%%PdPz`l5zL2iW`K=s|QFEsKR<_`8<>w_eSeM1x=*Wh1XgA9IG$B+GfMxaus#21BcB2Lo29ErKtIpNYHiAI#NAoH9XAOwtb%DnAM0n9~0jKMc<GJx=74cD%5pLh)sQxf(&Y!FEgUEp;5|w581e%*qW?C8HdnQUWtf0bWE1^9&S}d44aA%<lmvkG1GZTIc6%tlyt-Zlx+h<t(|C4BDTZKK?ku*<fl6eR$dPR=Hp(4f~rQi;#NdtPhcMvGl$<J%b8XP;I&`|v6M3ELLU!!Jfzqbpb8mpUreqyjRuaR%=I{~yo2gt)Ll88B4v;>H#<z;gz<3dGJpxw(9a6-bUPoRFuuxPrWk*^ikGsetoxyC7(<TKoP>o(m*M9Xl5ZAkUd>;*m20C=@cfRy>c_d1h#AIYGz?xMM()cjF5KlqDk@_Eq-bvTtboX*TnO;-bN(<(7kYuS|h@^B&eG1C7eZ0K>aK3|>i7{jt!HNbQ>DVcUONUNvf>K(`&NMy7glX6(;&^Us1yCb=<EcW!vR31EiR2?oToh^j&<D>AF`=B+z2-Rca0`uZDW>uReY&C=p_G3d%A1Stl#nACl0v5dq(Z(E^3vGxbA4AZl7zt;$Tn5grO{0R!kqD3;;)K*a(1i?KOS@Y2>E?3TW(5nckng}dg83QCgKD(-1n}KKn-Tkbx3q=R`;zAy?h<Vbzv+p%If?w;`UYO2%kl%>kv<?Ktkh7M0j7h5I&iZ1j&(PKo2+n>gvgj&n8;$&BiJ8GgR8-B;qncD<diJ;{|o#7jeN(|Qy`wmrLYBgK*n2-sl5R_^akh)>yL$4U1D4{UUKFsMYCpXh(`_N^O`m=Gja_DzYeGq@3S}z>g!97!yAbeYSX6bOEcj{ac3b3dnpcFP8V6zmqbH=Rx-nAHcu{e<;#iZ1MbUM`bG}6=Y3ObN=-j7i?g`IYAPc{6p#P1!)kUMZHwnu>X^lF`VQZb-hotWYq}XggbKQnp2=<q@lYEbuvv*`?B{+B{a??_;Wa-kEOpnOXu}8h^!eu~Dlv7s>o6Wd0-fyE0@(QbY!Q3zaLMp0;ccCyLBlqJsBgTOK0Rt;mcxvEL{>;q`}L5Ax@Ql41K+>n5wf?z!uU|gj0uO_Ik#7Ho7pcRPGJxnb%VpgEKLtlJoXOS1j5p}u_O&cCJKm^=ei1#Y`Bagv4+)BtQ?<SC5d=Lgh_o>zpO#06A()>0UP)vR}L|Zxj-8X08TZoO}t`L8N!KIb_Iey0sO7`+jHPTr!~|QG1HH4a%F*$EBAqpcLkV~>NUaG9plAByk)(k^?T=NJy%3glxOh7H*;&dhLm)%!}bl4W`4UvA|-9ct>HtR+aP|n<9~1<qvn0dWXCoy^_`+>8<kXQb&alAl;}F$Jce~#9J>tC8aA7KkCY~d17{MLl7To&ktc43hm`+0Xl$8rZV}OgN?0DzD2Z7oNc>M1uAP=h&J%D(@+L)~_I~*!62a*s0~)2J{{e#-uGKJ8euS~n11|ur`jt@}SVk@`Df8!aLpq;lD$1I2JlX`F_!VZ>mK9Y1_<p)*0zff$q(*;raGYad!qV^(@$ly<@EJTXA1bCq+00#N%s*Nef;uvMz`>#=9DZ-PBugcQe^}fCz^lm)i)7vIKeWuTsS%hDb~ZH=o&giwJv=#i_7uw&C800fIjz0%Wka%Ybf7*y75(t*&X6dJ3~}L@(7sRnmTzcqgRT+|12t7|1idI}Lm(xP_?KhZCak5+*!0C*;YQXU4>)S-{;=tX=OB8}ochZ7k$G4o<Ck*5KTPk`Tc$pFl1f!X$j#fjV)F1sc>(MOCEq5!T6LGpy)Z<$6E=PG+W<Bz4;MuNQSM@cA0QNb{cygwlEd_exMxQ<^hrh<4k!W0ONU6<6X^Oq>TVv>OGQBFXcI-Zp{2my5QVluMa+Kap)_w3k0^r#MV)X7p1reKL$#j_Q6Ut2D5|wDC}>f{*CdwCQG{_}###w3cQZM-g+s4Q;Bxzg<!^zj!w|hwe-PAj`|_|<HfjK4GhDkDK7s6&(%RN7kk{B&KJ)a1oPw6dc3q4JoZe8JUdR(Q)|mGm;{vwzgtwolzEq~ZO0H)QY%=m#r!r>q^#+j|k{bKh4VvopRr$LQMuSv*rs)jGr@h*3c<g#LOZ`fQ9eF_gUihi1Cj#Xc&&uxj)PLJAF#!@UyS5vNtj|Qfv(@IIxM6Sq9kpDE^@|C|-tord>c-=DA8o1m2Pfpv$x?&aTJWxbY$TL9+_oe}laWLen;s#L*FKG8AjC7b0Nww&<SD5Fh$fwoyf>5tXM~PEToP5{(6Q|$%l?=OLOJbba9R0ZP4l0b;*&LwZvIbmQyJs2j)|2Id?&&-gJ*sKl=v%>|Iro)yV6svorMYrL{&iRdyrVbefsS0g@=fjwj8w%wBsVHraqb_66Cj+(qen?CIgHrdK*c<(h}AVu>_*vYwb?IlzM724<7ABquH@DM+kC%Dd9fdrA+5Mf-yw>(SrWBLirPeMG|DODtY`s*nKNswK84<(s8^`*@)<>WsyAGbn&~7mNdfn`*X<qhr;vgm&SU!5)rg+#RHy?5Gm0Bgv~2Nl=zouAw6|HRvR{yW(>Q8!$B1$JK+iA`KnY>`vFbv%E&k}1my2nVSX$)<TrK_&&NT4d{LBt5<?=)a6@{UgZPFmYV?N{SEQvWYCu(`Xn{Rpw^aV%jutTHu9=B7vN*4b=V~<H@@-;{{JBGBBf(+KJ~C?|?j-jqeQ%cPm1YpAn)e`VJF@Uz6xKp|AdmP6P%K4=5QS?V-KUSBB-%+uHN!EcmesR!#9ABf6p@fjT1W~&57QNJzKd`Oui{xIxL`d800%boE#7F?^(Gy@>2mfg&&pmH=$;5xmBONhiHVUOj<=hJ1u|k{Vovi~F^TzPz=j1>=7Dp(Trw{KO=|RiU9K8Vf&#;>xvrFQcO`Cw9p4h+!+zXVhi@yBI(>IMi2Fdq8$>WgNqAGb)|T;46Bq9uD<LVvs-~TQsMH;exB!O#Z#Y&VjZEniDcU%O0C64S)9`a!AmiZ3BwJ!9Tq}b07#LD6X2%PX!N)lp*rOQFB|30aUA4eCb5P84j&xN;xv^Qn0QEh6!-BLv)I^?22x%}kla39R9Co^wS?+n0O16=-new5T1@-R|O(ce-BN8nG$b@l$lT!Jq28KPtRxMH3iIVR#n=T<{niNdB-QWg3XaY>SWvjSoNS>R8I>e|A-R)DNyZvWwiI}$n2xX%Ma2n7;of6FAl~wLp<oY7`j+QW1F0cNt{O;rjR~|v5%II?a0)_odSP_tkLIrN@$Q-MT!~*sdf5uw+G>rM3gtL1{Uy{FP?}5Z<&KS{H%9pkPn6Z2kfPP`mpM9(dJNSi4TnwJy(Q>sKtjN^EwNqO+ne%Fot5~Su4AK6;mSY4n3hqLNP;#Y1V!r4h(GzBhNy%G+Gq93E!wt&%FYzeSyCa6(Q3^gfX$#UuJRyq+0`aSap|woy(ykMX<a|O3xf|`!1KK4sD{+PM=Bww8J#&l6OO5t^5Kltyc|-9?cR&}UlZ&wacGbfX|Di#!oZOWQzr(5SS`^k|ih}up*2H68y^4A;A$+=pTU{2>0x|`Ai~HJem5v*bOG4TdUvRv4n^;k3lGGgwhW*YTA_k78yV(sQIwv75FMdUY?~QF3b(x}mfxuQXh;Sk9pfGoCrN<r}{p526WNf()UB!aLd1iJ^&SoJ>O83eXi$ouw<ojn`rgPrPe3tf-WM#`67uVb(1n=+$4;6&)#Aoysgbx5zAVa<Lh)Ev`Ha}FEBbO8a+1VbwpfmM>h7r^z2{EUpiHpJv;xzMvRW;bueklkBSQP<-UIVfT1u-HG`;ZhkO;S-bd~1I$U4}GPX$gkx9`%n6%iR;ItT}5vZARV|H9B$DeJ=sMji1W;>*lh~k8hMF0-t+_MG=x`wcel{n<<76NE~8<S$n7iq!!s;t9RRp)E@&-c#wDVEa{!?N+ESF=0F_q=KKJX@nodYfA&_~(iNIq4eZPYMgD84P}twI!EP{sw5OVT(J*4{iuPYgVsoUY0R}rL+@(*?Cm~{szQ+#c+gEll84rRxlI%hwJJ?as*$%RsgSUgMUuhm>;ku|gI(h3Oz(#=BoBqvxz@wqff{4R}(V-B8(HR(RpYWoCd15VJDEzJ8<qIbRFfTuRp+Hrps_=#Cj^hjSXYDlnK49HKAhqsk$p$RIZ7$<TUs!7N-a<8%)msFHuCtoz*C$vp3~6Ly7>=2pV6uJ-fJMfdqP4^@bXps73Nc|AS|1F<Q#a8IFO4|8@PzoegD|MEBp*%jdzOI=z7<%f1$HuHdtqNSVnUc-Wr-w}zCl<`mzP*6sq}Jr6qYN>aDbpMY_SSo*u0T=TB7UejA$+27hq^Jt%zYM?dD<hhM$ng@QghGeCUt@tn(MjVS7^`p|{dehV;Ap-2MK-Wu7-{5Q3CaxVx6&k2;`L!nB=NE_MTm|6>iS60`Wf;7KEi(0fU2Plg9I;*+ULi^9B(FN09upEo0G;40k2P3eLWT1&IIUqEFD8yd{S%o8A%7YMGYTb$n3Rwkgh{0)YZ+$>s*$96^?lcS)jmxW4F^;QT1bLl87<208XGhTzJ`eB(4Y&0e%fkfA<!w(4{u|SpSfcx)PnRK7428D2PV#S<kyHIbzns<-oo+RV_5T$h(78OTCl(1Vl3uYC}VN>jC0smf)RHTb5Jew{TSKrbYFF!DF5vROu$Yx>WJHcT-lde^D8k2wD5>#kn3vy78>L=Bg2}lguiC7s=lp0b(jB4`aG~QR-h@6en>>E&0gWWbmCn>UG4bWAbESVN{5^q7Y_8$0GhNaUC+pX@&w|H0(`m`>DbY2cb+7R`@tUJ$(!Y1pa4t*=ZaikJ-hh=Qo-?cWNqRsXt6c`}O`-rd1vJ1TZ=Oo6ZaY;!M9%EO@(Ew^cQ?PV3tKm%?tX9L*>yt2OWdSHkNf2g193<z(^CXBSvixz08zCHB0JV<Q$jDA@M?BoJEPgG>YkQn9i-qC`aM_ZgC=Ld+9}0upcDl`XqPr_;*kVHE7DzbeNoFOf&5Ce?V<t$#6pj>S$h?|kggwAkN}E7t#Y+&b4L@n4(yV!RktJnPvklDjTYN)38xs7q<B%I)BP$qJ1*5^!xZ^PO**&(mH?T+uHJ|iBh>#K=(4zxtsp^j$^q1HNb{i#Ue?-ww$2D1K;vRj(+V0W;0osmTY^}Jvpo5++9BSSK_Msg=<}vGMElPfysGMR4Sd&+ZUM03d9HbILzH8d3XN%@wozc)7LXFlSyugR?0=}IbsI_rok#X(g8a~X`yULQ<Y7vXJ4!zret6D=fbgE6=3D_DE4%=2<mE|O%AL@@#jMc$papiS-j5?-jpF#w!TOwp5u!~oNWKC3#X00;ViFI=ILifvSOg6&FbYS=pc%?{-`<^hF9^BtuFwx3W_Cbyf%p}ee#(_VlUVJrFjAcRF2gO4q6YJW4Gd6mSL!Kz$6fOdruy$S9rbgfV{V3HZg|j)XSGNsC0ZW+3FiA_2=$qry%Q^Qaq%@F3sG-sSXC%|T21@=6zi-Ioa|WDvPMsz>oI;Z$Tx1@5FSNtyHiz>3lTR}3YAu^uW*Cj%QAA3CvCaIfrnqr0T<%!sE&+%*7WDH+zX8~cCN*?!-D%ywt$%E32b@vu7u>7KLrM8s`wg`e3<bi9PBN1t*l2lQtN|{q&<wC|zlvby@~#E&=xhS22Ws*8as7!hp!@CRV5oV&jzd#PqPq0#&^)}l!n{XbnW-X<@c*D**mpnS+2TWlxe{kCHkE@Ss6I=1&jVrC=gEau7$3eVtd&Qu>ZgL7y#8A=WFkuA0@qyoX66FuMLKU(h}Na@@UgwMJcVf#Z@X*jD4(R6ztAQpn833_WB~Cu@X3&2Ss?hexs1k=*h5}n5z6%T#!T{{iGUD4V$}Y-mqP_5)wYd4y>R=vFHQHm+lOv0a%ztlfVT?(&GygcNLffTWf4{lsJogi?o;GUDOu$ROAR%RLs7}Q6?n0~a#(F;XF_Q7>7P`=(5N~a2e>21WRxlpCM-d4Gg}3a(o3g7Mloq>`s^sBrYRdlBc!9O{o$lJCs~f(XL+_tC2DH%n6J>$Aj#TmG@4xc%X1-+cZP+~A2_8$`nnXqABHd|cbYLp2;-VoT7?-rN)(3{$F47rniPt5lQo#udrNFm^{jHrYSP*;5uvebwMeTV$GE#kmLK(&8;lB`Pdg;q`+`<C#4ZHPmA9Q150F8ItZ*qPw5^f5hPDSwZEZ&&zC>8DCQ<4XdyD{y%~m*<AN58uyVCFVUqBPchC{HM9<G0&RfZ(tS-DCxEmUPw9C>J9!bz4IPSXGD&ZfP5m^g158*h+>wpKDhF<UF2$qOvM-)k+NP}W*gWT+mM1Jyh@BnyEUa<)SJlSv`E@Nk^F<U!^CCclz0iNi)3PVV1<v#n_`>o>Vfu^8J<vZ2I`z0oz;NVkKb)5RdVa_Og9SZ+{^fD151b0@A3&<bd)FmIVb=eUb<+5)NiOpV?4wpuABe!2M$#!16|9Zjn?ncyj2IC?mS&io$1YR3coB3cI%@k2KGZ!BZy-8Hx@1K;YCWafpzlwk!D3t{z)wPuvFfkq?Zw)_<0oA=_0*eE=KgU=I)3Pvj2f>!~+maTd(H^)rSUHG_ORrO74;>b|520{ZAQH@iw5DX1u@g}?pDEY*4{AVg=6W+CWqZxYt%JN%?WH6u4cLP*MY0A=q%k>jBOs6BJ1W-Mk78On75R;-@efkz|7~b!hM*b+kR4F<QE(R|>xr+j{H3Ty31sp%MH!e=OlzUKQDnZ96w~k;6RruQZY7@&(n)jGCyOp~6X!!#%sVzLMI?E}AQw_??xX!5dZht>ytDFtCWE$cX*{U@_$jJ?_mh1RQ&ZXxHi1ZL|oIt^!@i2`-G6c$j?O}DLdaHl%Qc?xsXF8y9+kw>+vveB#8miGCH&7ei#uou&ywqvM+~Dt6ux}t(b(mvvRF?$31{qz-k}H^!;2{WLr8MKmXbW0&gW^hv;)uF5t0{{z24E#_cpdof%W83?*Mq#C?O4K^FNtGYV5EuPT=22;D1v)>_R6|fHFc$zFNl>a`?H2eo}iH`{2Vcm2FR^0cMO6S{yfn=iuRN0VnuTtIITM@?6dyz|8j{r7qt@7c*uFwriFR*Ib@|(!QxxU2F8y5?#MN=mUBAme#e$88^Dys8WHXqaZpU@CZa43$^QKgI4TYN-UXi9u@gG&d2E2zrv3u*{&;7G$D<u%D57HaZ%d%!olSH6sQWG^pcE33%e`ZfpcXLk_WrJw)!qEUl3j&2n}7YRbiHGKnr#)&{l{=VmhE?Ti>+3wOR2IbrC|;sN|$;S0ucxyqLgHGby*#SCvcqkNV)m^rb!iIMY9sGKl&Zf_C0NJSIkTQfX-OFr+MRpmKH2gOOR1ckK&m?Ik9Y*3yE^C6cA;!{a7C_+|Tsm)$qTlSFH-0nWSYv^Mos_!e4Qw8!IC~P#dwsFqu@V#^{HtG-A{(M?7Ds5!C<(qD&=)@waXlR!O9}fR5~k?3}&as1d6pd(+{&mbxnz_by~;EQO3``rrE5WPdZ{0OGu<1|B%hDCY!>GxeWSM-N6{1tEZD$Q^F+v~$I&u$DkjT7~NGQHlWeYs}o;;g&kADY(&uacCa4xED*0xCqw1aqSXPJ=@`On50lX18S@_uT8_(6GP2W%1o(y58A`U_{hOB*sB#27m8i1T9bxAnzd!_IN%ga=q;yKYp`mqb}La-Ptcc|(|9DB{WMD{qIwNR(<}W^W7Akns814N0$!G=Z>;_ZsgT<im9e)tP_Z5{QTY2EIE@*V#`Lt=iw5>~X+|nK<ZS|;s{E&+-^kH`ImyH9p#kj`R`y_RZB(61#ZCYU1USpWo%*D(fmwyorjMLCFRKYNq}XT(%hsrjd&b?#bNbX!k1?hv>TsIk|2|#w)yXhi&8N9**F+I{7LtwcBF5tDi64=L*(IQv{6H80z6MB<cQYMsh>%CkPXMUi{VqRo-?#(%)gF``6~Vp($24hX*`h^IVu4LOgMpF6?V4Qs<~*avk3Qwzn3|5}eyIGN(G1J>7tqnsaDWms=r#ki@N(!=8l%GMJPG63p(uPbP0sR-5Jly^=R2REE;t2COlk2R4Gp<%9o#EWh}y=+16NZ(DpBHR-^09ab!&)|n(F7w=x-=(u<r7hbKFV3FNqD5&?)$|L35HUMDsv4_th85nsi~$np4QGmupTA(nTLV%!w_Ix>zWH=0SwJm4+B$v${Fy0H6kg616lctQ2CHb-eh=k?lOUIX3IqmnkaM8Zx5uh(@M<G}o7RSi^&`cyUa?W(y!wuoPY83e*;LM^a?+r?XWShm7x9dn|Bb_b-tEkjJR?+&T+tl5XVs<z}cby0#9Kdoa%hP1kcD0uQVO1G@<-hb=sKU{f+I6`2+T<qd3>U87V$zt1s!UIOld6;Xk*jfbY0sv<*{y$jVznrlAN>UI~nl(NMF7!_u@60!KXsLA>{s2dB`1ACvyL*^*En)W9bgS2;#ijjAJ3nhNCQF8fcp0x1c3ZAV>XN%(D8yP-z3C|0&ZAhPz7INN1!|=bN1>rJ@SQ}y&EOV~AZ&ppaqfnpUokz6ZB}l9W-l@aS<G!Xe8~dWmbpcxD96R_H;%96bQRm|cr^ml50^YzR^!Rt-<ihFur!Z>NU5gJstKC}{w^)M(-Q*&GxR4?d(#wAcmlG8TNcR02cXeWPaoSF8$oOj>fwZ$hGIz5OR4><}pDRiq6Pn#CyfN(osEn(;`Dx`swdV!bLHt96j@G}Un_uude75ZgCmGg-fxLrg2<Tk*QaT&`2uE|K*+)3gf3Z$?cFmEmqLTNXqk%><?<;et34qSrMd}_J8^4>o#I6v$Zj1;q(LBX<901997T;xqe8FnV{G_=K0w`8;#+ElnFC)iT>v<4WnT&4%qyeAQd&JPZVt);$OXagbwC?^^mu(=^m*+GtTq|8UDiF4-E#X8ZuX<f(&lu%ttl<+_#k<^qhWO&oLD1x%VJ>yJ*!39Y=m2AMZP|RG69TMC(Yhd_M;D&H0i&HbJSrTR4IuF7(mWPG!e|~x&sVt`e;^Z2QBb_qkNsf_eHpM$X#^o-_HRXR&}a*;Xq2cge!{0{xx0(XnNp1=9)vJh^`3Kuy{9h{&Mio7wgysC*&ewD`R5w5S+yEIC=m}putdfaAfFxA4cXgbDNX;dQpJcmoK{+KoHh2y383~fuVs}IoIJ?2XOF-6gr1|LP#YJaF7YXAeOuvm`e9Ez8;221ryPcENUO7WDDv|~Ul6*XwDhFu^bMKd_)d|zm1vjVKAvwslJv{z<jWUx{WVy$Y&r0WmY;OF%aJS$uzID_GemIH8LE4zy0Bq1Ioq1We!GXD16S;p$Hc%fS<WvLcN`gx+5ThJmJRmfT?I3rHnmBqhmBg~_;E!~@TAfs^T(?of!WSO8&Y3<kAZpt$hKm!>cp=Rm>0i@N%JAwf!KmDASjTdK%H+mQCerZijh0^7j!zTiY5sgRRr1<t)7aViz#z+(g4r^NjnxWlfrhS<RYD@t(Cdi0QN>la+*q}dBE6{F@#YMcz$70^t7xtZ9*}j$4&gXZ*<NL3HKS1*>0b;Dcf_A;<QGdA~MxEC?()wXRNyYR}mJ+4V6ZY)4l-D@FF|<|3P!`S`Dx^Hdw6S*<s$6B&T6A({K^EHKW@&wKXD|uarvj^e=KkrbJMaS5Tl#bV9yy=cH6_8^^8Kz>&(6LTLhB5s5RKlw1K+rY^_(QEzeQ9?2QvOsAudgjguU#IgZvR~>rNf;Sv^BlOJw9?VUe(1<XcgtV^o810-n#d%Jei=x<0@mxH+6oE>W-t+?9E2&8onWx;hx(|jgiq>Uh*}M3DKu+&(zDs^joe1|;AOb91xZW8=Il)6pcr2bVIZ5RU*iNgkFMC9#o>>lUy}=?f^#O_102o-;74L8-k9c;^r;{2<9Bt0?DqB0oWmka3-1MURfY>bQ=Wh_bm0g$vAPl77Ki|-%5o98x3IENZk>l2&UMz=%(sx3T%Jr(J#oycyqO>Yr*jMjX$X)%I=UE|l1{#OI6dm&Hf)Bm&mr9#v;0v=0mW#F?sb|x}L=YhU{|$6_C)seYg!eNUgBk`PE~c*5HfcR=n#C>i+^$l_4YSO?-5veEzci(I(`DWb24F<_{T<-C!Uc0J;Ps}P@SDT2wLyRICrH||c8-h-07O&d(R{$_;CX>{m$m$62cJbkK9ZBjhCo})p%#^BO(q`?%XwmX#2GziVa~9Km33BHGLG+m7G_^AN(FRIGZjtr=*mGyGlp+)u$sdZabb$2%m)*KCiD&7Zb-JPiVqGaH~eH8d6DkekW$sx9)q4|f*2Bc4iSP;uMVx01L2!<s!_Y+PmwVNHHZ#r-zf3iQ2hRZwTcrGClhf4zjX@nog&q~7JiBcXoWdo-eT?Y1EsWqEXO&3S9onAQ@cK~EBNCWj7DY7OOw%(`pFmkXRcW@mE7n3AiAA|xW<M3d8w;&k`B>eGy2JWRKeoxWc!5_Tyj9<UwqDB%wS9I5YHNzyx$_$kX4z)OC+**zNhRrtY(>2tZRg!-~i4@MZACzhz}m=&`>trj+KN$teW7JyOcwY@+Q&GuFTS0B=N(PVJ>G(%<SJ-fv=Wa;5Eu5hlBVny@UIaH^1<<Zw)VJ)E2mYK>s6dGsXj=NjO()Q6!3l?9F|^@d5B%!LL$rY4qd|akuKt0<}MrWyNl$9r-Mg7vSLFwLt5fmk~!6^`2tG9N~k9gI56-?Bi$Hy{@m%e96Z136^HC)uVwtG$aQz7|LwX_b<whp0S3!RTaK2_kxB^_MRF=01jt~c@((=0FL(}I}~Zash4PRh#&<G{~Kt)@g)TFp(p-Kn3Mbx%((mtzz;<EyL<~INGF$;e5$}yBc%5tgD8jhV0}#*@jvtGnb7e`KnyS5FvbNulS`kg+Wp$N%Wmj7RYbc1of=bTM(D+@Xfs&j-|$#^CeM#kleW{KB(7xHac=MIg%`M?_W*W-SpGTBgwd~oYX*{s`%9Gb6HFAPOdy*nL6xh%{x!+end<N^?07@WF;<m7OIK*<6<?n&>$8O}x;k<Q8=p*XrEAbjuZ=k!;lKID!!aGYxnvUgutUroTJ4d%BP>J_OCvyl=18p2i_(W%D~)aI2m$~A",532770),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",33050},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109718},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local ORDER={"pistol","makarov","m1911","snub","taser","uzi","smg","thompson","shotgun","saiga","obrez","ar15","rifle","ak","tigr","polar","belt","molotov","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
for _,i in ipairs(Boutique.ITEMS)do if i.gear then PRICES[i.id]=i.price end end 
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3}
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
w.heat=({uzi=.032,ar15=.03,ak=.047,belt=.032,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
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
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,n=#Players:GetPlayers()})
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
local function giveWeapon(p,kind)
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
Players.PlayerRemoving:Connect(function(p)Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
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
amount*=Force.share(v)
local left=math.max(0,(v:GetAttribute("CarHealth")or 100)-amount)
if left<=0 then Atelier.blow(v,by)else v:SetAttribute("CarHealth",left)end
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
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick})
Atelier.convoy=require(store:WaitForChild("Convoy")).server({R=R,store=store,players=Players,Guards=Atelier.guards,teller=require(script.Parent:WaitForChild("Teller")),
wallet=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.heist=require(store:WaitForChild("Heist")).server({R=R,store=store,players=Players,profile=profile,Force=Force,tide=require(script.Parent:WaitForChild("Teller")).door,
json=function(t)return HttpService:JSONEncode(t)end,mark=Atelier.changed,spend=function(p,sum)return Economy.spend(p,sum,"black_market")end,
add=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.liberty=require(store:WaitForChild("Liberty")).server({R=R,store=store,players=Players,Guards=Atelier.guards})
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
if m:IsA("Humanoid")and m.Health>0 and m.Parent~=c and not Players:GetPlayerFromCharacter(m.Parent)then
local r=m.Parent:FindFirstChild("HumanoidRootPart")
if r then
local d=r.Position-root.Position
local wall=workspace:Raycast(root.Position,d,ray) 
if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and(not wall or wall.Instance:IsDescendantOf(m.Parent))then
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
if th and th.Health>0 and not Players:GetPlayerFromCharacter(m)and along>0 and want.Magnitude<=spec.range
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
ok,err=pcall(function()
local Market,EstateM=require(store:WaitForChild("Market")),require(store:WaitForChild("Estate"))local yard for _,d in ipairs(R.dealers)do if d.id=="yard"then yard=EstateM.frame(R,d)end end
local board=function()local t=HttpService:JSONDecode(workspace:GetAttribute("NYDMarket")or "[]")local hall=workspace:FindFirstChild("NYDHall_yard")if not hall then return end
for k=1,Market.STANDS do local r,p=t[k],hall:FindFirstChild("Lot"..k)local label=p and p:FindFirstChild("Text",true)local m=type(r)=="table"and Atelier.byId[r.i]or nil
if label then label.Text=m and(m.title or m.name).." "..(m.series or "").."\n"..EstateM.money(r.p).."\n"..r.n or "МЕСТО СВОБОДНО"local q=p:FindFirstChild("Look")if q then q.ObjectText=m and(m.series or m.name).."  •  "..EstateM.money(r.p)or "Рынок машин с рук"end end end end
Atelier.market=Market.server({changed=board,store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
save=function(p)task.spawn(saveWallet,p)end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
guest=function(p)return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)or false end,stars=stars,rootOf=rootOf,players=function()return Players:GetPlayers()end,
share=function(p)if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p)end end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
step=function(p)local at=carAt[p]if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at)if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0))end})
task.spawn(function()for _=1,120 do if workspace:FindFirstChild("NYDHall_yard")then task.wait(.5)board()return end task.wait(1.5)end end)Atelier.marketBoard=board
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
local function sells(mode,k)return(mode=="black")==(WEAPONS[k].black==true)and not WEAPONS[k].pass end
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
for _,a in ipairs(mode=="black"and{}or aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
if not sells(mode,k)then continue end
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
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)and sells(mode,k)then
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
G.autoBudget={}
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
local R=module("Region")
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
local light=module("Skies").new(G,player)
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
versionTag.Text="NYD R89"versionTag.Parent=hud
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
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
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
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach")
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
if G.hold then gas,turn,lock=0,0,true end
v.mass=spec.mass or 1550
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
light.rainTick(camera,garage and G.studio or adaptation>.36)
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
local cam=CAM()
pcall(function()
channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true})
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
guard("market90",function() 
local V=Vector3.new local Mk,Wk=module("Market"),module("Works")local pr=H.profile[me]
local sale,sold=Mk.shelf(),Mk.shelf()local clock_=1700000000 local broken=false local function guardShelf(x)return setmetatable({},{__index=function(_,k)return function(_,...)if broken then error("shelf is silent")end return x[k](x,...)end end})end
local profile,notes={},{}local function person(id,cash,cars)local at={}local p={UserId=id,Name="P"..id,DisplayName="Игрок"..id}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end local own={}for _,c in ipairs(cars)do own[c]=true end profile[p]={cash=cash,owned=own,life={}}notes[p]={}return p end
local Eco={add=function(p,n)profile[p].cash+=n return profile[p].cash end}Eco.spend=function(p,n)if profile[p].cash<n then return false end profile[p].cash-=n return true end
local stars_={}local all_={}local function server_()return Mk.server({Motors=Motors,Works=Wk,Economy=Eco,profile=profile,publish=function()end,save=function()end,touch=function()end,guest=function()return false end,stars=function(p)return stars_[p]or 0 end,rootOf=function()end,
players=function()return all_ end,note=function(p,x)table.insert(notes[p],x)end,sale=guardShelf(sale),sold=guardShelf(sold),now=function()return clock_ end,rnd=Random.new(90)})end
local S1,S2=server_(),server_()local a,b,c_=person(11,1000,{"lord","kaban","suprema","ironvale","treff"}),person(22,60000,{}),person(33,60000,{})
local function money()local n=0 for _,x in pairs(profile)do n+=x.cash end return n end
profile[a].life.mods={lord={on={engine=2,glass=2},own={["engine:2"]=true}}}profile[a].life.paint={lord={7,1}}S1.refresh()S2.refresh()
assert(#S1.npc>=3 and#S1.npc<=6)for _,r in ipairs(S1.npc)do local m for _,q in ipairs(Motors)do if q.id==r.i then m=q end end local w=Mk.worth(m,r.m,Wk)assert(r.p/w>=.6 and r.p/w<=.81 and Mk.chance(r.p,w)<=.016,"a machine for money")end
local lord for _,q in ipairs(Motors)do if q.id=="lord"then lord=q end end local w=Mk.worth(lord,{engine=2,glass=2},Wk)assert(w>lord.price)local lo,hi=Mk.limits(w)
assert(not S1.call(a,"sell","lord",hi+500).ok and not S1.call(a,"sell","lord",lo-500).ok and not S1.call(a,"sell","kanzo",500).ok and not S1.call(a,"sell","r64_velaro_notte",90000).ok and not S1.call(a,"sell","puck",5000).ok and not S1.call(a,"sell","lord",0/0).ok)stars_[a]=2 assert(not S1.call(a,"sell","lord",hi).ok)stars_[a]=nil
broken=true local r=S1.call(a,"sell","lord",hi)assert(not r.ok and profile[a].owned.lord and#profile[a].life.market==0 and profile[a].life.mods.lord.on.engine==2,"the car is lost with the shelf")broken=false
local before=money()r=S1.call(a,"sell","lord",hi)report("MARKET90 sell",r.ok,r.why,hi,"of",w)assert(r.ok and not profile[a].owned.lord and#r.mine==1 and profile[a].life.mods.lord==nil)
S2.refresh()local key for _,q in ipairs(S2.list)do if q.i=="lord"then key=q.k end end assert(key,"not seen on the other server")assert(not S1.call(a,"buy",key,hi).ok,"bought from himself")assert(not S2.call(b,"buy",key,hi-100).ok,"another price")
local r1,r2 task.spawn(function()r1=S2.call(b,"buy",key,hi)end)task.spawn(function()r2=S1.call(c_,"buy",key,hi)end)wait_(.3)report("MARKET90 two at once",r1 and r1.ok,r2 and r2.ok,r2 and r2.why)assert((r1.ok and 1 or 0)+(r2.ok and 1 or 0)==1,"sold twice")
local buyer=r1.ok and b or c_ assert(profile[buyer].owned.lord and profile[buyer].cash==60000-hi and profile[buyer].life.mods.lord.on.engine==2 and profile[buyer].life.paint.lord[1]==7)
S1.check(a)local fee=math.floor(hi*(1-Mk.FEE))assert(profile[a].cash==1000+fee and#profile[a].life.market==0,"not paid "..profile[a].cash)S1.check(a)S1.check(a)assert(profile[a].cash==1000+fee,"paid twice")assert(money()==before-(hi-fee))report("MARKET90 paid",notes[a][1])
local function price(id)for _,q in ipairs(Motors)do if q.id==id then return Mk.round(q.price*.8)end end end
assert(S1.call(a,"sell","kaban",price("kaban")).ok and S1.call(a,"sell","suprema",price("suprema")).ok and S1.call(a,"sell","ironvale",price("ironvale")).ok and not S1.call(a,"sell","treff",price("treff")).ok,"more than three")local L=profile[a].life.market
r=S1.call(a,"cancel",L[1].k)assert(r.ok and profile[a].owned.kaban and#L==2)assert(not S1.call(b,"cancel",L[1].k).ok,"somebody else took it back")
profile[b].cash=1e6 S2.refresh()assert(S2.call(b,"buy",L[1].k,L[1].p).ok)local c0=profile[a].cash r=S1.call(a,"cancel",L[1].k)assert(profile[a].cash>c0 and not profile[a].owned.suprema and#L==1,"car and money")
sale.d[L[1].k]=nil for _=1,3 do S1.check(a)end assert(profile[a].owned.ironvale and#L==0,"a lost offer took the car")broken=true S1.check(a)broken=false
r=S1.call(a,"sell","treff",Mk.round(18500*.3))assert(r.ok)c0=profile[a].cash S1.check(a,60)report("MARKET90 the city bought",profile[a].cash-c0,notes[a][#notes[a]])assert(profile[a].cash>c0)
for i,x in ipairs({{i="lord",p=1,u=5,t=1},{i="nothing",p=5000,u=5,t=1},{i="lord",p=0/0,u=5,t=1},{i="street_btr",p=5000,u=5,t=1},"text",{i="kanzo",p=500,u=5,t=1},{i="lord",p=9000,u=5,t=1,m={engine=99,wings=3,glass="2"},n=string.rep("x",400),c=1e9}})do sale:SetAsync("bad"..i,x,1,clock_+i)end S1.refresh()local n=0 for _,q in ipairs(S1.list)do if q.k:find("bad")then n+=1 assert(q.k=="bad7"and q.m==nil and#q.n<=24 and q.c<=18)end end assert(n==1,"rubbish "..n)
local id=S1.npc[1]c0=profile[c_].cash local q_=S1.call(c_,"buy",id.k,id.p)assert(q_.ok==(c0>=id.p)or not q_.ok)report("MARKET90 rules PASS")
local M_=H.atelier.market assert(M_,"no market on the server")if not M_.at then M_.refresh()end local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_yard")and G.market and#G.estate.halls==#R.dealers)and os.clock()-t0<60 do wait_(.5)end
report("MARKET90 shelf",M_.alone and "own"or "shared","down",M_.failed,"list",#M_.list,"city",#M_.npc)local E_=module("Estate")local d_ for _,d in ipairs(R.dealers)do if d.id=="yard"then d_=d end end local fr=E_.frame(R,d_)
local cash0,owned0,market0=pr.cash,table.clone(pr.owned),pr.life.market pr.life.market=nil pr.cash=500000 pr.owned.treff=true H.economy.add(me,0,"test")onFoot((fr*CFrame.new(-20,4,-30)).Position)live_(2)
do local lab=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true)local t1=os.clock()while lab.Text:find("СВОБОДНО")and os.clock()-t1<20 do live_(.5)end report("MARKET90 the board filled itself after",os.clock()-t1)end
local text_=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text report("MARKET90 board",(text_:gsub("\n"," | ")))assert(not text_:find("СВОБОДНО"),"empty board")
t0=os.clock()local lots repeat live_(.5)lots=0 for k in pairs(G.estate.shown)do if k:sub(1,3)=="lot"then lots+=1 end end until lots>=6 or os.clock()-t0>40 report("MARKET90 cars on the stands",lots,"quality",G.quality)assert(lots>=5)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude for _,x in ipairs({-22,22})do for z=-70,-22,2 do for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(x,3.2,z),V(4,5,3),rp))do assert(not(o.CanCollide and o.Size.Y>.5),"way shut by "..o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)))end end end
local shot,pics=shooter()local K=G.market
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.3)for _,tab in ipairs({"buy","sell","mine"})do assert(K.open(tab),"does not open")live_(1)local g=pg:FindFirstChild("NYDMarket")assert(g and(g:FindFirstChild("Card",true)~=nil)==(#K.rows()>0))if#K.rows()>0 then local o=K.preview()for _=1,20 do if o.car then break end live_(.3)o=K.preview()end assert(o and o.car and o.car.Parent==o.f and#o.car:GetDescendants()>20,"no car in the picture")end
local page=g.Site.Page for _,o in ipairs(page:GetDescendants())do if o:IsA("TextButton")and o.Visible and not o:FindFirstAncestor("List")then local p0,z0=o.AbsolutePosition,o.AbsoluteSize assert(p0.X>=page.AbsolutePosition.X-2 and p0.X+z0.X<=page.AbsolutePosition.X+page.AbsoluteSize.X+2 and p0.Y+z0.Y<=page.AbsolutePosition.Y+page.AbsoluteSize.Y+2,q[1].." "..tab.." out of the page: "..o.Name)for _,u in ipairs(page:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("List")then local p1,z1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+z0.X<=p1.X+1 or p1.X+z1.X<=p0.X+1 or p0.Y+z0.Y<=p1.Y+1 or p1.Y+z1.Y<=p0.Y+1,q[1].." "..tab..": "..o.Name.." over "..u.Name)end end end end
shot(q[1].."_market_"..tab)K.close()live_(.1)assert(not pg:FindFirstChild("NYDMarket")and not street.menu)end end
VIEW=Vector2.new(844,390)
for _,q in ipairs({{"Посмотреть",Mk.STANDS},{"Открыть сайт",1}})do onFoot((fr*CFrame.new(q[2]==1 and -19 or -36.6,3.4,q[2]==1 and -18 or -64)).Position)live_(.5)local f,far=press(q[1],nil,14)assert(f,"no prompt "..q[1].." "..tostring(far))f()live_(1)assert(K.on and K.tab=="buy","the prompt does not open the site: "..q[1])K.close()live_(.2)end
assert(K.open("sell","treff"))live_(.8)local function act()assert(pg.NYDMarket:FindFirstChild("Action",true))K.acts.Action()end report("MARKET90 button",pg.NYDMarket:FindFirstChild("Action",true).Text)act()live_(.1)act()live_(1.4)report("MARKET90 after",K.notice,K.tab,"owned",pr.owned.treff,"lines",#(pr.life.market or{}))assert(not pr.owned.treff and#pr.life.market==1 and K.tab=="mine")local mine_=pr.life.market[1].k
act()live_(.1)act()live_(1.4)assert(pr.owned.treff and#pr.life.market==0,"not given back: "..K.notice)K.close()
local offer for _,q in ipairs(M_.npc)do if not pr.owned[q.i]then offer=q break end end assert(offer)c0=pr.cash assert(K.open("buy",offer.k))live_(.8)act()live_(.1)act()live_(1.4)report("MARKET90 bought",offer.i,offer.p,K.notice)assert(pr.owned[offer.i]and pr.cash==c0-offer.p)K.close()
player:SetAttribute("OnFoot",false)me:SetAttribute("OnFoot",false)for i,m in ipairs(Motors)do if m.id=="treff"then index=i end end spawn()local p0=(fr*CFrame.new(Mk.PAD.x,0,Mk.PAD.z)).Position H.atelier.estate.leaveAt=H.atelier.estate.leaveAt me:SetAttribute("NYDOwnDriving","treff")player:SetAttribute("NYDOwnDriving","treff")place({x=p0.X,y=0,z=p0.Z,yaw=math.pi/2})v.speed=0 live_(1)me:SetAttribute("CarPos",p0)
local b_=pg:FindFirstChild("NYDSellHere")report("MARKET90 sell here",b_~=nil,"car",v.x-R.origin,v.z)assert(b_,"no button in the car")K.acts.Sell()live_(1)assert(K.on and K.tab=="sell"and K.pick.sell=="treff")act()live_(.1)act()live_(1.6)report("MARKET90 sold from the car",K.notice,"foot",me:GetAttribute("OnFoot"),"own",pr.owned.treff)
assert(not pr.owned.treff and me:GetAttribute("OnFoot")==true and me:GetAttribute("NYDOwnDriving")==nil)K.close()live_(.5)assert(not pg:FindFirstChild("NYDSellHere"))
M_.call(me,"cancel",pr.life.market[1].k)pr.cash=cash0 pr.owned=owned0 pr.life.market=market0 H.economy.add(me,0,"test")player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("MARKET90 PASS")
end)
guard("found89",function() 
onFoot(Vector3.new(R.origin-427,3.4,1100))live_(3)local p for _,q in ipairs(flow:bays())do if q.car and q.car.Parent and not q.body and(not p or(q.x-v.x)^2+(q.z-v.z)^2<(p.x-v.x)^2+(p.z-v.z)^2)then p=q end end assert(p,"no parked car")
local pane,panes for _,q in ipairs(p.car:GetDescendants())do if q:IsA("BasePart")and q:GetAttribute("Glass")and q.Transparency<1 then pane=pane or q end end assert(pane,"no glass")
local cf=p.car:GetPivot()local boom,what for i=1,3 do local ok,b,_,w=flow:shot(pane,pane.Position,1,(cf.Position-pane.Position).Unit,(pane.Position-cf.Position).Unit)assert(ok,"the bullet did nothing")boom,what=b,w end report("FOUND89 glass",pane.Name,pane.Transparency,"boom",boom,what,"body",p.body~=nil)assert(p.body and(pane.Transparency>=1 or pane.Parent==nil or what),"the glass is whole")
local E_=H.atelier.estate me:SetAttribute("InApartment",false)E_.fromRoof(me,"empire")live_(1.2)local at=player.Character.HumanoidRootPart.Position report("FOUND89 out of the lift",at.X-R.origin,at.Y,at.Z)assert(at.Y<20 and at.Y>0 and(at-R.flatBy.empire.door.Position).Magnitude<30,"not at the door")report("FOUND89 PASS")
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
