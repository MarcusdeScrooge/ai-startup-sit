local PART={start=true,market90=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BphBP>0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s#IggbQ^`P7un-M#4*Z~hJwNCc7o|nfKOEIWz4C5KRkxn1J1#preKd59M<mj0+kf^S{jaIGTNLjB!zPA-p|pK7Rj~$<Qc5Y4NKBN3RFsf3{VDw^WoK6c{{!*^2n6}cY$_WaI0TR(=Mtq$|NDz7@2y|=topXjxNRRRo>NYYJ6_sRO8fs#wM~cNdA0ucW;Z;ahQ|x#2j5tpM&lr#5ry|zJlAXO7G9772da|^4Gyvf$76k<txoRP2$*PCHwZxn5oD{iRb@Z~wnEe84JVDpbg3>@^#B=ECNL#nZ+n543vNys;Bw;fhpRXnVfG<=LQPNqFpPcH*IfQ8a_cU5b-dZ}V8{E+aaD$#@mww<8YEH$;y4eT%w-yNA{>ujr&9?^7+I$-I6+xzwM~=QGwgI`4`cQJl3X2I8hpLj+MhjJ*7(_`ZT@{C;e>gDG<&V5R^J^9nXo>fyWt1>TD2?tgJs<rM7UMevDW@eY3+Mm=oJtkgBIT6N`JO>+NTo>QUJmWEBFCUj8MI#WHx-O_12VTtKV$}C8!~UpT<0>CFt_ZK|=#ZwzV>CtrL1DTMIz2Xraom0=1~xgq0~-5qrYg5K|~00{<Jz3$1qLjQVQA@o}EX<Z>2q_N~O2cE>qWhAa~w(r?9^Wk}12>Hkc&$<!=Vje-}Xz$&5MQ?zvhjP)I2RE%r6*z(Nz!^`=@h)il(v&bLCxk$@$pmQ{60de;Eobd+!(fo5+91X-esyBZg4tlT}G1uNdcf?i7;M$VZr2H{L1Zf1k8a6WIk~=Rb#%GkmS;b5p)*^`rD`j$oHp9u0MoO{8=Va>Cxg)jNyf%DorSn60d;r3O4m@md(AXe=3=S|X70N}12M-MntV!e|Tflg|Y>~wmbAmzPtkZG03x&$5nG85#0uwgSf~pxnspiTmwZGc-+TW+Z)AB&{e|NeraoWV`prwEqs~WZ?Q<i-u;g~23NjMOO`w)T>K+fw42j_7W3QuVRTyViF5NOlw<4vp+APHllUrMQU%qG*c;By^HqXarL%wew+D|8E8WvD7A!B(v?m6}QGjPP^_R$G?UcY>$2@)Fxp`4l`M^_<x9rjGKeOcM}L#Y(@*5V5rK8&|FW=KAn${EMy5i0;R5RBCm0M%Yd35sXg)Em}#MZgR@DSO5cOfrJpiK;l_Z3nTS5oJy+2l;%;q`s$4Cl&DFhD$hR3qddYBPRg<=;Awdq4|rt>XumC8O)q^xgmyv4P4)v^u-_DGrN4MKo{-{y&xl9^lwG1IEoG{G{n@QjYa3!P7g*)ndGYxBH`;g-rL`Tujxrt**R?eg0?JT$9(n^sg9e4RCoQ~moDfXaA<e<`BxjBnB9TZW5{cyV$sdYnDaFUDpt{0zoM&@^t8akro-z790GK9pQoA{PaC(!vuSJ*ETsV!dJ5I#1_r~fWj|imkgdl`3wfAmrW0jl<_DQdOjK7$-Nj5qCN~_h1K`&^Pf9>UB<!TfSz`IIVZa$yBoxH5SY0_&3pMovrq#m#1IV~^c%UrieEf$NElV<WqoV;Va<4&tlT%jsdC71w#hSzVy4r=qSUcXYIShlZG({&g$zMMX#ypHL|zTeofD__n@y>E|sUc*gIYc0f4QmsL6GR?+FWRV1xBuFj@|H?^(^m;Cd7nF&efaGVo#qFoJbSk3o#HYxnqyWi_hPkSDO8qY-VV>q?oArhkQ}|LUw$e@OZB|VFVv|_*RxL)7v@$1izHB&8AzaDl9p2IK${ny$Y1-@V4;MX|7~jdI{8u*1{Jdd9gNDVUJDLNfD;A6|O8#J>Y)mLiTiRTSGg7BAe<cKn58}-_qiSR=DyeZ*XSyxxat<~hyaVlIGJIGi5nokRbety3AE>$DRYBOvB{&>Ti=4dv<WH45o&LzoN$-=?RK;bF^SBPDsv()pGqk?au?&OJy3F5((_OxLtr>*YAM<F4VHB11nSGF97xoV`DB?GyfFQ8Ad4sq#O=-ULh=&JvZ8{8i1%E9MQlsCN3JNfT+O}pE8SmAYrl5JC05dqj!+Z%%7*e*Na24^icW}<0>fh(3#_(pPj{>`z^^qY34`4DEoL#T{{;8DGk}SoR{ht_HdM(SH!_zZS_Sa3Lqno*`mJy$Ry)wGZPW5+woU1@&4g|(nJ;!I&h98#tfE_PqZ(dYymxo8}1D2>12o&M(-=yq~v`gc)`?bg)45@Q%I<Qkk2%@;KoXO4=AWgKukTn;?q|&9e79!I|eaTbvFu27Jo;nZ^tCSK=>eaqdRn84KC-v->uuzAv*<rlNZ?ikhb-5-`)M2_q{Tk*ndxJrZ<6N1<6X9N!y{p2TRC<9clkycw*?1N=iGFA?YV^jN*N#u&@f6w#g9uo4zK&4`nTn(Et3uj6%1Ii{#Y4!4gismsfoG(p)Y6XkIbM5Rji@L)3FsJ&M&8{eNAGxY?wqU-lexv~FH7%}%9mbmozbP%PfMuE>NqqN>~v7D0u;PsbpU>N9AZbo%FJZ~cv=*gw}FSQkhcll?~7$0FfLE_Pqs8yT3!$yo&nKN(;r-e8-r`w^UP)O4;S_??({Tp;e`XVko$znNjPEZMqW`TSg^ndG9bYP%WEx!6G#{VgerpxM4$ptz2G6RV0onh3nlqO2M`zvgYoc7dr;j%VlEY>N(-^MytMBUW5Wx(TGSuSW)2I74jI)yTQ(*d)wOPA&gk%9sk8@62ZwXy5+e#`67}yg;;1aq#e-0&s}DiqnowlPB}f4cKM$tk`ny7x2GW-m@*+uMN4bGWbb&6N$YUC@mT95fdVwuZx%6V#wlBXTDYjCnh`3xWF^{_Px5UzTm1^IlF~lqqL7YECU^MhbBj<o7On~63NGQsL$sokQmRd&ud1(?uV!ARZXA&f&lPnOBP}aaXNX>D&uA`uafr_qUfC3ss1D%vLp5{aVjz~yMrhXD=SyrFAq=K6+kGM|AbF!=w>G|_@pDvM8&QKrB8z*?drUE@34rGE8EWly}E`)#p6P~ehiA}CNj7Z1xjPw?9B^F0Qbop2y5~<3goHwEVzD%aSk3=G25K)bcWdHnwqYu|GgLoR$T?TbY?ns$Lf*G$ZFN<WHLZQxxx<!@zcqamWUFPU3Mmt~TjP?PeW7%83Fi%^V!_Y4+I1F5KC+l+&xpYW2o{pA2Fo>`f6<O;Jboq3-a}Ep_2x)WT0v2!p2TrKK1Qk%gf*3eJ29phv4$sERCldzK-a!myCTBW+UsHg-D2rM|q(|Mc;6N2HcPMXi36YV<JFcr>cWFHNL&S#&7~&bZK?OrC%1{Kubt0EgXmf!w$m=R|fG*C_lB1y|O&tdi=n|>LSoZLN<rJ!_m^GP^s3FF}FB=+)8f2u(BYlZNGDwR;x`T~(kb_em$(Iq0b3l%g>a^utYTI$rE#{7ibs~fWRQ*B}fwF*Ol>+J6BHK#q7OCfo?&@S9gxKX#b=09AeIu?xw0Ctr%x0?JYxHcfV8od@JZAoY%5=_$AH5TjeV_gG>B;T{ULRY3L>Yp~myZ$I^sWlMY(z#gZF4vRd(WiHE9A;5JffB+M#?_0%-MUdN4dhI3`XqA%ufHD(d_+F8^y>2O!HwHyc2_)k1Dp0^Rm#cs=p8(4vG$vK{TargMp`p@K!I$thA=B#_z2XT{vtoA{`Wj)Hao%Q3xrUP8ma6o}^F$6$CDTf^<nSru5QzKjze^TWOLPUnidY{HK(9Zng7!ZuC|y^JG<S;JGvq6Qmp%E78AJ>iA!akGEO15#0dfBLdT-3J6CT1wRUq3#9=04@#-+`L$(9%pfN`nbz8pyiLu@>6xX_`V?O)h@+j>(prmAC$)<fV+<m){rB3Cx~XZr+N~cW0IX;LA=ohzIi#nIKV?S`GJYjN1wu-&TRI}4LUXqMTczAEQZ|{Dit!tXCh^L|Lwgjwq5*hxXrOop4w`3O$ZIA2mmihdcd<_ICEY@YiBHtnX{B%HSNN%HOkn(uo26!Tu~m~cB}Y}Ua7h2Qb!zb2B*MX`VX4>-94d<jWupV@@>*+~<L#Xqhi&_i#{ap!<*3^#Etb@$#5|g<^j%u^8`g=x#!0c4aAgK0`Z|^*cq7?jol^EoY2}1;S_tJfZS}x{FQ(k-aHC9$bWFt*LMtgckK8KVB(?sx@5gGfP<)eh%1N<w!w?&hd9L@Xx}_tu5g3#T1>^1V*Z;4jKONT%1Y29D6f9}=__gJn7$&=H@7MA6*HX5N>yb+7uR*KQDiTx`4Ib5nW$kZ1>1}wS+EQ?3(kf+D{T<i$|4Ppd+H2)g-5MPYVdrA<jt=>mwNI=1Hhw0vNoDj-+}6INQ_?u8U#MXYXVUup*=&-wXhss}CTG9BFc0G>X`NQ9+03#_YZA_(C^<(XaZYCAwA-bPC!{k<++S&9ukRE`Tjf6iDh2j3qi!dO<_gh})FZCAPnz{~=x}j*noHHCRD+^Co)SYN+YeXSwm5ruTt@~BQnBIHuAE)DOY}%zsy=l#BW=3C={buuF7lnJjas}g3}%qT2UAg<03hswvC^*!m?2+4p9;Ht*Q3G^RgXlAi^HKlj^NXlwK3)3uBw6`2<{CW-_VKVt}7Kii>yvLR)aj;rbUjdGhBCRtduEuWnS@^MXnWa(=^dH$t6Ob6Kn{v3~Q<Bs9j)abB$XYJB?q06HF&aspTC$aS&eeK1@1XXw<iC(FhTu0}gbfgNBWb4nB0`jt(AZ@DRV|49Y1>*^%0u=`J1Rr%;kNI^e)55~T{LLD(c7d~6la9qYQoAfA_2bSO$24E}}j+;~5K;@o6h-Ny6ahs&d_KNvF&vY^*}h{*Upj=I201(+=|ENzx$9JKgdYrIzKu8O3~<kHL}-H0Szd1T~tr*oTIY--o&s%C{5Ql)mUs1o#LgS1w{2tYzr#f4?hD<6(Ho(uXfvzOf&HEs;ChP6Agw4xQ#jn@IeZ)#Z>VT7tJSVyYLzHh-2g(lrHp@11!BN)J%GFqvX8veu03Mhb0?cAuShzO?G#{8yj6<M9}a!1vSm+|7%N}wpS5-1}9S$QW2Yw*%CI+-kEHqK=34ya3@&RvFA_7hsx%f_f!EHR{IgElLXe9&r>;;I|Avh?*S6rzBIaRCOE2t&sl5;aCXMSofvR?|B(s*F>%rB(z^xE3kG6zZ;of(vOIP<JWDf3zBiu9jw!L7hmIvON{6DW>4JJmtdDw_=oZ;Li)IGqmi3fzaxNQdVMfSXA5^#;^U!kk&~7wW}$`lVUXTd5lInHh2^%m*|d;-?8EMebyW~b<LMjE_F$!pnJv-Ev-7HP%wp3Fd?hG!}4Ht{n1q!Pv_9(<CuyM27?IKWKG`S8m{XyY`};xn5v?(@-`tM-a#S~1*zev^p+~NqXB^c0+T=h7#fmDB=V3<AdnT_2Xuo=(nk+uv<M{$L@)?Zm_!C4gTR0Y5C9A?003u$0G-zc(HOwn2qPOHkOQQzHPk9Vc8uI6-$3(j8u0`oQv>0#L=5Z4Qk0$MS&dyg`|i9@bO-3K3zG&YH3hkJd;=QHdH8S#YswnR>O5`edWV0Jne9B}6JCHl`_U07LdY6#cAlnDVJHCYo>|jBFrPsuD~PU?f{1PEn9OU1?$c17fXCAF{KVxQHm_E!!kZq`Jvvtfk^}Uy`*r??WQ-JC@Okh)Ad7B4&$3P<Zo_XD^%#*@cF`IFlQ{0L!NrK+!7^3rXhG~L{G0W;zYwW<o_=VW@2d;W+|cqUm#=%vHM$yBq_sEyU^bT{6@_kgM}LBh#j9<P779_kEa)DSr_&IzS8-;{0i%67hl$op(9Xww5a{XcLy$-IRW-Ft7p`<QDF8XB>b?{5^F?sqS{SVI!Oc+P7Ci;=*CDnDw_6eWCR>0COGmsndR}NC*$gA)lI^9&i50U89gK@@0`XPSwy+7JWe9NrP^wulQ$t5-T<d|;I<+xGfJ$JRt@&ipUoRwp5@7g<5!#7%vQ+d;<p$cr{Oa2GNM&C(Vu+W1juQZQGmJgsK-J%$h>U~KI2gc71?Wu{Tv2*#N-vxs-qV5t8@h2}CZkI_57#Veb%Y6JePH<q;Wt(Ek&k5T;-j6OJarC!FHJ2#0RjnIkz6j)^8q5WXmsWL8xg*2m8QO1Sh9uz{xyddV*8Fk9ol_vaT$iZ!R#J!+6}7B`Bc~tGeCu&QwLX${yItFI2QLyF5HNpy10i$@bp?HyV=u(OCK>c?4Q$1^7un^AloL^eS)5TG5B`o2x!Q*RdWekcWq7W{vM5r4UD0qE0+d)P%+JRyUr+E&9e4*m5uF^nDLKxL`*?7`~wFG_+<iCt+0zO^|Lfo&HY~T420YCT42})tAXW_o?$H9(JRMV|5M&M@psSO9x&RAaA~yWCt$)MiDQ0jsyQ!qf$lXQ(vofqj%QiG$Q`+VOCU(%p)@Wb!HY{{spG}8^UM(YImr|Wh-7jk4m)=;1)i|(9ogo}_L}Z)^o}lAHzm_olZq0kNf?<=A_mLZt{)L};4%H^Ug$VvI2}xhL(Wm8K9ql`Ur;v@|FZI2M-YDLS3)@O_U+r~*7X<g2RkP5Ta>fyhzFZ#bBu<Gu~bVoCPpY#EsawNwbV-W=p>%7k~`~kZf~8DjoBSLtNkE2v8=rpn0z`-?$!=ud#L0NkG<>w`AttFR@W_7o}M-V$u{33;+2GFWdif^N79aki<LFc?_s8`Gm1{}i$n>(3g&X>rqP@FkWs1>ro7xK;1Fnxj0Fe?`mOZ{Si%KUATN`?9*3m|wBcxg5Qh(AX%DH^+#&ZK8#aKCQ^c|o*%906@gTMd3Hqe!iQO`8zNJ#pYt!5i_+cktd1V9mlBo?u6s1dU(Txp7U3xLXi?X`>-u#R_`5OF17tMi#kR#Mxm<5gvah02JKiP!(bQi}X&qxTxDHwfmq<<d9>SyIj8uRF}%PE5<MavGLCjs)&N?zC?Hy5Mk4=gMEI$RHv{bwKS9nl?O(45j|7gxh0L}PP=VCon9GsLuH1@6Wq-iikL$Q^Kr@9=*1(5Bl+O3@Uv!ewJ|pf({yM2(5@u@+MSA{Mt`bO0B2*P?-obI~#|ntPx`UZFh7imdH^<F>Dq`N7qzGJS82(TFae@P<I!A8}J`)i-|~I<?9>OFS3AZB7I5t289JW%wdm1z)j%g^+OTaDA7T6P)Al!sBY5;*0wq4Hfqj9d5dq<iy7(4bOs|o_=cxVOVB;bdfDQrBYDh%<1e}tXuku{#MG9neoToboXwI-Z3?7t`9#g(dzC^F-*sLeM;{IbWJI_%so^p#I9X44f{L4#*v~L2)0lR|HB!IJy(J=N))bMQ)3*tZ}!6NyisaJD!%qOHZ$qO+A%Ni8Ma)ob7H*lwIi%QC8xgnyl84(D_PLFIBxcH4&CIgCghH>l`S4w1xXmSDw%A7N$WRb!WIKJN%RJ_)N6|U%|n8br)Un4(ZsyT&^)}zs-~aUv3FQ{U5E{o8oi0l2-J976Pz?RB&J8+^|KLvx$86XPK4I`tRRCvX<-h|g%UbBy1M}FYrw~XGdf|9zBhNugz+FfAp+4i8geWCe<vb~17XE1zSWSZPL}fBfRuKO*3UGDp?P)a+8Ph<ZC6_x!;Dg`F1ZL$9o}^U06qwTAPlTT!)NE}DFN867ouwSsGrMRD!};gF7Uc$rVcz}sxecl6P$9CAS$&-*c*DpXSC$EfxNwL2(=$@rxg7dIw4-{qvDrJUrS-SfmbFIM}RRJX4>n0^8HXiwG$*w0fSKcCy{!IjMh})B9{_5=85Btp)xpc#(pR6K96{`g+MyVh<FtNQs_`{1p#)vfu9eJ4|+uRO%(BzM*Nb=;Cc%`u24wl;OrG28{;Gs6pZi2GhYXlp3t%%NRo*!G7m-rSs;3a(n^@O1zGtvPLkRC&vOMl1Uis*WL(W3r{FZP?ows#EL}|>H5o*SRf(>YRt6Q6x_jU>d*Y=pTccmyx;%hj_U~z<JFI&`EoTqP4lPDu(|DGgJCMifd_9q>j(21_wNGvRZ`Ia;x4c&IreeC>GiGtU;&)G;Y({&s8J34vFt}zYYTeTx^_?oah{y~T5Aw;p4zf|26OUwgOj=yhvx`kA<fi~83{Pe(<uSZb;nrH|WD$fJj>Kpbk6j{!yn#FVo!lqo4EUjRVYtB!g__tZR4;u;iAE)x$v$H(cm%tMAz1Onx2Vc-cjpW1hM<Vt4H(Sl6s5IC>sonE%m)D<w58Ufp0GPL8`7EVKL9uczKQcIY*D4~RFsiPOnp(Zp@NPz4aU`ul+_i>hA~7xCq<&PL9HBV!n4yOKpl1j<@LD_X`p?`M-kQnYHZtn%S8E2C^oV>WAc_BRXO~9Ltn{Lc~J!J?ILCC*L2H~<H3s&zh~BvGBU>VdaX}hr2%{t`Y+K?!jDm4o{$V|u>otIYmJ-da(;LBxOJ@9&CrWsI0N15sN9l;;a)Uv`4l6X{oK?zhHvgm=e#wn$uP!^F<y?CAGYwIDF4zHd;|#3oflqVF7S@gj<&Pkf*eTKQ-gw6m(qR>>RB#<y0a3<h;KcZ>|etlkd$*+$SguIoKsh4^&od1@ki#phC~uX`o}g+WiKtg19oAZlwpP<7yoOapF_DAEQqX<U@w+4$ij+M@9DW`*5%UY_LPa6lW77wg0uOO!NC1$-yaTW_z+PypQZ9xLeIF*g@E1|3OdJU%!^!5+vnLgfV$ABEv)i%;ZzgtBP7vV7!H{>rJ%(X8sk9+i1ZcKy1$f3XqGq*vw{_NGA1a{Le~1`3kiX0JS@eWn*cDwnHY~evO_wNVZ3HS+}Ig^HVdK6Z~9i3ybUMLc9Gh!u--=`oH9v;eP^#Dd5JKxud>w3`?hQD3AgY8<ErW%pv8K>aoEJTP4OGy<>1xW+>v}&?)xk7u5_qfDL<+BePY4ol1DI;@)LIAUA2fugt$0!R&yE0#<p4Po&YnxYHi6?80(tJG_ZrfFD4^#c8&kcDy&9AEI#HafJQlS)*;@T=HQB0h?$cn{4kBUE=0|BxScv%jQDP3;G}ds8J((GXxb-KlRM6M<1n{uK8**_GjLKeyUQvL(2YwrME}iT@j41Dq2D;^k`P#kre;f)^o1LWvP9cu@Fy!uK_rxG2-C6mJ{9`6TP_hQOItOLzmkM^+{U?u=6rUt!jS`8wH~ggO}ZP127KtrzAiVR|FMCc4m0hSfxZ@AHMJmZzlGDCj%%15RHlo{DjmCJ(g(h{VtN&d@?o2G&szv%Kj*&yk}vOI)Rs4FHg4?0a{qzEyZxJ;R(9*Bhv%}9NaGwX;e6Y6c)OR$m=P>0hGdX)N|>1X$W0c5hU>P!<A(JWYv%m>{e}R7iU*hd!P|(>un|tVjJ~7~HqRqb_WD6Gp<sghQR-JC(1`JR?e5=YHQonPFO1pqfnJG79+hK9sG1N^gY=<#T4lrSJxle0I4v1(35vkxXamJ_?29AtF<9b262jKV0rzcW{bZS16znCL%Mqu=9f%=GoGj<4d;w1J`!*!JH@h(#pK*HvO08Hfj%CVCm2sdfYkJ#$vAR7hI(Y-5f^Z}h4wTF!4tO=y;ffA%Kr~726fU2VIdwNpV)_zW-A!9Ld9D?%0FDL+5V3O~o52IuvXi*gBXLD}IS*p{Q~{F<F`S@-#sN~WA)~76LI@Za*D-uBH@V?S0^Q;<bTIno2{$YL1Fa$T<hpUGaDK#%KBw74%Rtm3l&41KncY(w9~VRhTpBJ}Jz&SHNMicA#ods)c$(gYj@kKmjhW1sPZ8?7j<gXl1*rXWbi5HEdTTjL>_aCZ{){+#JQ;=8aP`Gw_d&G$RMsyWsci}5%fg6bRtKHy?Zzk&rgGuSC0bTM>8skB+I~i|WEl^2iSb5U^D68`)B@yJx&(EKnj&EE?hD*hhou{w>yJQ!;fOCK(A__DrCpahQao)IFqCSK=NJE7<daM#=HF}_uwTrV@KNSs)-S%gPN>TiRb=FbbQ4rE`g2n>&&y2!2hF%CE<Z?eUtaza7u9X{q!i<o7mPX$lBA?k#^iG?f+dF8IaG-EdEbXZ)mk$V_J=?&0FKCC<ln7hWoA80$(@Stm?h|AD!Q4${8#K*gypRa7SvPC%rTF8MqY4p6z_cij-6R_A~%qCzz>$wpT-qMrbj8MyhRLydO!dKs|Sxis-Ch}y}XI%R5{>+!l@wOL})8=bt-i9^X1F!2AWVp^sVA2L8YoP2olx|qAmmG(7a7VV8=oN2YGrnf5}QR=sgAnqpu5&A}8s8zglFf3AO=Blcg5vhp~3m{mgK`88P*j=m3r_amuo5U~w^RjbV6xfH%+l_~LZUJoZRKnHE%#VSXP)25=M@ibampxpvf5Vzra`&aqvBVY`W#k!y$sfRxnQ6p9y@u!sizkK4+o3MA|+m<@djGG)t&_3aD2x6?H+BR9f6_Y;Ind@)aA{_q0lferkQ_ZmEVv)ni>6L`QXBfu#w0I!k|;t$`FTxJxGb_6EO1H+DRq|eo9dVq($WRMuhI}=@bJNq_gzxMW_p;jtFd}Z5gP?xuZ%#h}F9Ox&LkUD^;sZgf!1WB;U;v^6R&c>&fywIjFUKp`TFfK4J4EX(>f}@=Z(MLyOPw?aVlO94TvEra}zs5|6K&VYM=2NTg;ZAa$*U^rR%?u71RqRNFahkYuVsL93BtB^-H1@Zl?s^ZMqN-_0QsMrCl0RBDqklo`oQrZ4{?S-xJ=;$*bEBpPG2QX|7H2~{NiJXG8mZIQLCByrtQiN`L;-3Q;8NulW!LAlpQ<XL@$erJ&|+ln<!i;Pb#btQaa;Ej;5{i?!uesBJZxRa6<pVxP+RyF#sDM-^_7b}mm!G5l_5_<>sTh%@2+B9P_W2jz9UEog5o=SS`}d56>XzHW}WwU9&$TVJt#!nNyH*S9)Jr@2S%a<r@?tVG&+%Ge2&-y$pxq7m;xavokI&<{^m7ODiK1zu3BRUW3l}RV$`Z^G@6=T%RlPDsU=m?WtL^aQCB?sFq-L#23cc{%Keigms6~cmP9t!C(GES8q&EPuK%&a;k-&@^p!H!t?#kXvz2`R23!<3RX73i>=M$G0$DU;o*E9=^$PVJck#keI>h20O&T`fMzQugn}stR2s#2leCD4^XN%J`06}99OK!N?;7JvEWhkUN$q&NK>9_lcoJ0FJ(r~KGk=$yR+7`G4G~I#qHi%Mtitz6P2|8X;YN8z<z#P=k9#*Zb_`1SU)gb9O`Bno2=_AL(+RmyQ?hIwKm+R9;1+>T<M^-;b)Q=W?+Wg&@=he|XDGSG;F09u~mzWIg&JheHX6)iYaLjNFWTp)u5e~NEIW6D^$LO!E^vs4&R_5_q?@vt-u?4U}?pj1gX+DwCe|j>u&a%vD4cm4!1c@k2w7`ON$-D_WIFX;t+xjVCljBvHc{y%hag86a@bTDZQ)nJpXcmZf5OXruB*W&4l~I0BSQ$&pIdZiZf1`N|31z&dT&i_r9!<kg$#V<3r9f#FOyvn9-pgXWL#>4T4xjt(G}G}C^C|Ho<$VEilK}fh8*n$-#&eSRj}0vpgHkC}I|HVh0sV@-?wcjWULl}wofr;Fr^N*`(|L098uyZAeE`_jmAOsW)^-C0jjSFe>+!oh4VR83vHNyUzqpPDokPZk*~wWI%Vp~};S(2|%c(=0OqKymZpLoMt6^=(7240?&1hJca7Y%Qy=Aa7IPn3YUl;MfXL^py0TrZ=hfSyr*+|Q$oi_jH`_@&QDIK@PW4?V2WEsA@SNio!d$r@DI)v_MEd#c4YSyf21}G_zIN*lTOZ2ltNXT9Cr))W`P4GlmM<tVZrKkH1M_OwJo#JCBx$-0X1BL9+otE8g$qq$K)HIQ5L7VB?t+Z7-ovvE7-w7K~ls~>Y9bMddjG!^yQok`Bl4Pom3<UC-$DYA1T2(=(#5u-HN>Ncx(Y=&hf%6t)nK3s|%k032Y;J$iOqwdtPEP*TDmSJkCDqfxQ#^t8q~<Xp<afKR-dFd9+`6Y2O$3UW#Y9Bhf}6aA>Y%h=M}+1&gYf}4J3!ka1&xn$EVz?|&-N;|S_R}rMw`+!UdJ9)2`p?@=&-_0rtk}wOJ=cL!*j$u;`6rD=F2=&`W~APK-b`J<ohqh@YdIRuG75t6U0DHov9LgEtxY)<4$O*ZIx@^c$~DW0iI7i2H(6z8mAw>e0LR-fC7;~k<(hSd$nTqkL`ocIU71PQ=51v`KGJ(JldW@*T?o1L>yb0PfCnA#Y^5P`koznBEu7<U`u|i|FI>(8QfskV>^syh5|!|1=QnsHN4TWM-ggOB3A>12`YI+w@6%`*eo{Xi;@n1vYnI12^qoyDS@T#kLQYnmuKN~l^CB8WDkw73~}?cIoaRV%8L+5p_Zr+t~PFW_j)#gIKaSYd2&D9+2bRY^Z*ddM5tbZfuJ^io@pvj72L+FS_#<7W9w}$(j%DvHkVYhN6E&MSWz>DRq=)gY$?&ye>(>4(WupVsb2G+#+ATj1z{!Rn}vz{(m0rbJBEe9Afz=q{bln`9jQk$w%RyAGy>jNd<_2p)h#fuoM<u_+^qTL8BJ!399iub^d2wb5s;<s_(cEQM6?Tw#_H$-<b*`#dUdgvVq-NUk9&om%&_!(s+#Rjsfj0HZCzsk5ydR)JT5MC@><8tf*u<L2l$)cr)~B%VLIB)<lkd|G83P_4vlV*eng3d;04GmL>nbFXi+t?ys%`}?HZ>*!th){NG!f`F{T$+74SK*4UQiLJJnwjzM~n?suaS)GP23a5lHy^@JVq2+LBb8sW}CPj+|$wd=lq*vGly<$(MtHEx8MHLGn2IGhRr$t^b96p`dOo2$}QLmS-NseY&5d8)`V8uB%QyAF2P86xhDmgHCQTP~UfX1VAXA#6H~Amqv!;mgXW-5x<~Y<&x%rC2|79!cg#5qG^@D*L~pfL>jA0rmJ$2Tx(PwVSQh52QjizsU$$R4KO}MRB*SG|E?7@9Ry8i`P>{Uo_kBJU^2`=UfL9e!2_Q7La}2qG(p1`G59xvO44SEmTikJtS-K<6dqzUkcvLqjKK*E7r8uA&In06ZgSZr;_!P}O+aUr0M&9<TkzzhZbR-9so}Jo6lD8zPAcuqwa5zbRe`Dz!a{G@`Uhuq(dHo8vb?ubJm7H8X|khR_-f!O(TQ<Td<F-xWwK9G?9QY7<(J%T?kVrejWY9E+t605dCmFvw(1R;mppj#4R4jN!)tTBL;c%UA6$b9ukgB+g)g5ABp)ByCyA=UqBoC~>D}2$AxUYyubj;9wCjKkLsP%+bm<z;x$C}Bzlw+YOUkuEOaiOdFV_c=`dn!(+9It?r&A$B3?>#3kfOdmx!u4%y#5?2a5{FB?@m$H4f$Z;Ty%3H1bl!(rjX3lRvgY_zegIPftH%g0UH1A6}x9YZlysU?x0@S!?e(L2{yMe?xs|lA$an9AAq)9HH#~lw6|mH!BB0R`Sc2>Q2+qD&4c1xZ?1F+E!ub3aL4A}Wc7=hr&o5$jnq&d&gX}~+}q(u_=Ng_I!ogcLAl^*2celp9?A?*Md9%?u)02EkK(4Qp&UAT{ni_Nf{P#Zk^k+UZQkkVcT&X|`nsGE$rQ;T$VLTSmOuuV+6W#+T^+nGTDiOfeQ_Ioi(Iy>dbRWw_#fa;F;JyLC<J({L7HECfi_9<QzxE+)a!9FvrcGilunC(GwK{=gfH^6(TX!+S1rO3g=<cfS&UZkwT;c2+4>SM9r7CWMyTQWI{;bmzW=&ok~Xkz-l~!u-pco-G8kc37CF8MZLW$fo~L7>3H@XET*}3zaF3aEd0m`Z9S)s8<DcyxvzZ7JaH*se&FYF%YL$Xj84&){_bhG=9&^LD=HD!ChQ?poqfwa4G){+S0v3XuqeAh+HbZ}_S{cB@O)V0NjN!Tz9As>^v|P>n)iOEp*eX4-J?}!Qm^AN|5saXktK|jNctP1kBKQ^Q!6Js}dklSb0#gi6q#coK$AEL(YOpuHHIlC6xkDU&;|WCh{TFhC7lNpbl?|MhQQbg}HlVtE%}ITCU)}^^Na#Vq`MVU+PEjHTaj9@Vy#f4UDen>h_!bg`!ynXR0GiQ&dMAaZ8A$Y-XpGDf3}_q>7)&PqbwJy5ihRj@;xO7DP_h@o^q=#<tk|w*5r}p^zU}6v0;!Wgo5yDzmOoEMcri9aaz4&#!Mg-nnVW|OWguZmx`cvNe_NdNm~U8M1yJ2kg$Ji0pW<+?_-XcO^q>1bf%TJo`gyx3m4SOly<61QA!Pm0LWxFhX&b#2{yA3wsgTF3_$a)XOb)81gy%?d#S3MLQbi}eEHSIXGmiyd6`Q27v082(O+40T_6as3T*W3i)kK$aw|#KD>?>2~qVqs33bunqNq9dZD~YBh(Z&Um+^t*1R~WygHmONd*eMhR#%u~F{lc8%=6qTQlLpze#%>QAKUv^1Z0@yJ5CB5JgjfJ`%p~3}FdvJ#sD!JyFF1DzfgqZE!FV6<!Nd5Vfc{)pdGU~hAQuO7ms5oa`ELs9I}d&`Ce5a_VEWvpv?M*()Qr-B88J+s{$?J>q3BMpq~URbbi2`>1R~m9)R2M?obNCM1!)I)hiBZ=!yjyU9mv(C74PhhYI!^|!ld`ky)AAru#7qv=>za5yNs0nmd#n{<M&@_5tA5>R#@nZ48K@*0x}Cf&LtD>7w(+!35aj+9PH1s0Jy;$YyZP<P9rS$TjS&Mq3ng;30M6)ntpWG&A39rhRPRLF@Mz^$}oNM>dk38mb_glR#OPYKMT;Ens=Y2mT<Rp0B^o=AuEn*ricnj+nXTvv!Ti;G(=~;)bF2@CdqHk2Ct4hf6jZ;Jk}W#Z6->*JZqU=O5S*;AnWG6qoGryKKSW&;b5pAov9;ju9z>IzvTZ@4$73%aTa>WAEVx;w3{Oj7W@WsX@q6~sWf1fwX#qR!y|Neg1GHD90_h4)1kjU&)|V<mL9x!P1{%Ub9Io9QA0Rkwwa?tsP6~8Xo_?ITi-&WN*L{2q#DKca_aXoUTHEnwzdgQIO{!3S*$8z#{SybL0JU7t`9Tm;Bgwy#^wZ?>(~=Pr^P?7zL=8scCiy-8GK%hkmX0GdC7Izom3LPZ&M>?;MB0e+KPvQBvV`qm}bQ-R+W0I<$byur7nw1nJ2Z159C{>@O=MNp65IcFpWjwk1VGB^p-;b`3}V^jA=SVrv>osAI>%5Ay#a@zybwyzqYWFU#K{M#G=nL@2qc~E8Cs6IWKPZHApnzLtOyOTuZDQRhxJz7pyxrTftgC-S!ODJfs*F&d3CAwEQk5iCHt{5X^A63$uk14Ba37FgNgo9F38A*i!3Jl=9d9tXg#V#@S#jWs{9#Db(7b4Kkt(C*LX#+x_n)pW*L~mwK*-REw}a<M@k|u$mCuB1z`t;wWu`2IA|;P!JpBJ|}MTQhO(yCmE(S_i5Jhh#wPeTi2>1%`vt6$Nk7%=fkQorxADI3+X%r;wRxL!wbt`4}28JsgN)xw<zaNhpAA$<5)2R_MV9wpU&}N{}f+Ld&l4)0ATJ+b8RD9bf)NPr5B!x9;=TYig7N3#@#$#oP(j(E7kF-8~w3lgC$-L)L@U)VqP12NVasFtEgJuED{m_%oHk;y6X&PSnw_2zNi;vFeZz#%GTYIi#gB4=GHOBByNHZKnWq{ec?QNi<_jUNK?nDn3=zZU%c8B{96;89hJAj1{UGD9)BxNX+|Ec(etE$EjH~#PY}@&*OQyu2q}(CXc6So3|c(RVuvB5oFs8i*64QH9Te=57FHjP4NZg`!4LAYk*CxXcd^__$83D6&qDP>(3kpTW{1LwQm5r4`gUy^RWa@dc^enh@ho2Fcw%G0fH$t$)Q1Yut?^T>YT6BxsBXx{N8JLE8#yCnG&^{84Umh@DA(K?oU$VFfB<WfK2I`Ncc7S-TB68XIL)A<MA&lF3;+WQvNP-xta9AM*P4D2*WC1LXUVCa&GILEcOJBr(Jd(_!647rK({BQFUrzhS<Fxqn$Vs^&_-=T=#GB*-1)-XEw=QokawP^oQic_I3UQNLWcdQ6zpybsewDuExMcai;7ntorhTUcP2m=B#ib(@_^XTWPXldhI<v&sQaJl{5|ameKLM_6(Qi^K97ML%R;=#{^4{`nr8r+ig154SZ!)UAy{ei$e5TqVEl8fPj)Z&BHj&pJK~X4f2S@xG0+A8!I|w8<4k0P_LIIh`iGLmN~N@ALJEz$G3P<TxfqEE&yo4VVU6GVX#2ZqXMlDe^|=|U=2=B5++^#t44=hpu1mu3{kPb;Ov7KVHZVeW4R$RB^+ST$r9lK^BI(HKIE$N_^nt5RBamso83WJa{2T&Hkr3M8UoklTVGdL9$;-2OiNl!MqB&e~&0E8CQ9)!hP1<gV;41T9vHvvLxz;`BDBpT;5`c6lEN;s|V{$drT`_UknY#{(v3-z#mW;H_9VLeS`0Xe+TC)pgrY$h`zha)oLdR6KKj{KhPU6*ZW*6+m2(yrFGxM2!zjxl-xTA$u%j_pmAQz?&f)}bfeOA}0cFCt+jzE+o#^VsKM4%0x-kTzm*bPPd=p!7%v;N+n=qvW;y5h&8)q=vZrWFcya|=CiGhW<nOehjkDtq0a_<<Zd$5=t|u;GU711V6dG#+CE^&m8q<+#Plr#6N#U@Pxz1bu^6qmhjw@UR;*u~~Ga)aS!`$&YOc)2I8vAepJVj^KHhoz`U-?5642C8NM2^jQxaG)zp+&JHZ6l|05IN>xM3lB)~qCG77JUV52{73W#Ws9=3TBG_u4mw$^RXj1wg?~M4t^%yv0=MS<SE(F<zA7Eg2KN|0&AZn3a-{@W>{wEO(AC{ohq8Wh9w|s>Hjgos7fgP!DrO1Dstmsk|%QEX#@#3mnvcC;;9NT#7d%&c5Gf`;|t8Ha@LmN)GESC$T=&ee@IjYn8s5&-ns3(%3GnRds1`}$Z1`?>WNCS-OFoZ;(btvnnwOj`k7L`(4=-L|;%49i~tc+t}M)P|PSj?n&jYC+KYn&Oz6?t61H41#+f+1kl|AVn)h*%O2qPk<bQqis7`>q;TX4?}gY_R?vSAZXZXvySMYo$|At5`;ck(#nsH?=HqDeAgy(FfxU%#DOZu%P_?%(rL9Rv|wmV1e|Wp^|B)f<G8|3VnTLrv_7EGN27a@6Go2(qU-DLnr%9ckhV~Gmq83Wwb*?mfC(KE7T%xKnV;6@B<$qFdI^>)t@FDum18YwTZ4cA3~phCV4O@cK)GR0(q;hlTo*Za+0>|h6=6PQyW~7fvknx6{5%KvuIQr;zgY9?`Y*xv*}v7ZXO!iIV5z(77ISA))-A6Q8`&F*}*k%)h$6L0TJ9y0}pKXHX2}ke3bRQWTp2*>Z-?|xO#+8i!M2e`xATn;oatTs)CA3OY2jvsa<KrHAnhoKi1PzVx+uq6vaR97E}~e0m@b2fjDN%V?UY)G0M`%0Q4ILF(oX6*KrX&ZlK+xTMkEPBB;&``T@IPfU2jfc~f<AoM1*t{kw1XPQYGm?S1Bqx=RN!{$C+%4~{VYBaA7T+5pW;e`F=+$3lX9_9ul^K@C;i0oZv?f|L#$1MHnj+c(@-wq`8q2a3H?5vQC-!dGPQuF(XK&=Vz8qk`(ZKy-Gc3yyAzW=w;1&xnLO{MeZ0bVmi*5Q*rD+EHsDZn*KAy_c>UiPa^^Q#1LM679|v)83Em3&4;~;dn(u=63fLv%iQJCY66kjL@!97A#4nBqrQBr=-8LthJ{1)l^HNTYb8DUVCA+G5H7XjNM4%c*vV~hu+Uf0)#=-8hPAPDS~cJ3r`H7wny?j@7%6I58E10L1BQ5ous=H#>6jzSORc|sK2_zY|s7TgU<DwumHMf3DO}2RX(OM2Y$X{6i#g7Hf^#n<XZQRv&UaFvWsm%u*u5xHS9mxi?BHDL={ZTp7Gw1mmCdYmu!?l`m^e2O<v(WhF{gg0k0$$AGp~;U1Vq>=PB6ofi{}R(V|lt3h*G$iv@1?jn7bcefE&x*qNx<YL#AJd1hrAMKXY(>29FiETLWStnjrwTNcM8$5`UPZ|XNTf|d9!1^}}AhKZAOVExuHRP}<5OHRcKr)lz3;-kl|a~5I&y)W&C3QRV$FB_W`p*F9H?HW|sV0m)UHd^`qc<lj)2A@0$=91wj&*y#XlB6(LdcjK9gyPxJQxAV1=muT@ZwX6iF4Ee(gMf@i7~EuWJ3d5z%;zQILsv<Hn`qjA{n1w#Ex7H?dcj&*rVqvc%LJ#jp&>~5Xctw`gwOr^QcSeNfi9)`0ALx*B@Yr=6$*!Ct*))C7T^pl2XNiU<UkNIPZAamM4fyH$FwgV62_uaZwLW^vw8cC3si;7J~Fb0JeuH$sTnwmuM%H8F8m3^{Lql#$VTdN_^YqqyTq^U0Jz;QjUAU0m_1AikeEr`bv+X)1p@R7ju!ULf}MD6XO5ZiB~10*miTC}Ti|t8gvBc?G0s}%Z1}nabASLB<?f+9G^9GtpTnvS@aFfgBJs_OzKMKa)m`^c&lccU7t?wuoo!NyJhn^5Sk?a+!mK>FfC3K|n3KG`uP?jtpu@5BQ3V~bw=pYmjl2|$xFmMCAcZU+LKcA*iLJklKI~C<`8vf$WP1`r?H<eluu*Y$re;^jcX3Ta#(<vSIoe>Wkoc9;z<>lDjA(9&sYZTi4N|i9eD4QmNP^mft2;O`dxMV}*cYj?2_U6{<{#j0XG%?_TFIj3R0I)bH1Mg9wcV1dg|j~-H5Yr_sI3MV6l@xRM1)y{g=jf1L=%tv%xm{mA0x7$9=2N^1o_b_xnr6HBZf{%o?`5PbGE1jM!6}r56oE(jty-uJKjrd!fRoQAglVA5ETHdgw8e_Ar<BH+tvtZ74e-OA}vBivT@{<`hdYH6ZdU)jAZVDpaLNLP=0CM`iM+7k0J`=7@2S?tPR4>?G)F9#}TZD%6@{R0{s{wAde!NK|Ff#iV8;~(P4ZchVeBaEF@zXZRjjV%7)a;*>2GZhN-;RaNn5W_cz9=?CD|pS2RDEP0+$IFf~|>I4gYouy3*^x60W~loL|_J&Z?4kf(wXlpiS|VmWE0P;nWNm$~q|dj}aDGK(IvA<pqY=V}J1=2FAr5Us-CTSp&d&>q}F7jkZ#rh;4y4UmqD^9j?tbh>81>=(oEIBE}+PDcL#pPhCf`5jp$N(+~@?x<BVykNS!9IVnIDNYyxBcoM>drL)wiii;;RUmPOWh9U$rsLm9F7Syd5h?bYvl7HeS)QTQ<+qKRgEHhItkvxdQ2`p?FJd}MvVhDLvOY4D>of<w{Fgb`0z^vMry^P|3d(RRq)*^qUmm<(--MuZP7ck+Z<Fvh-+n3N8g&D?4-Hus7>Kpy(UrnI#WOyJ!cw?9t)?Phx=<CKUc_s(Vi0$!U$R5HptxgqJ5L9&u*|%JS{P!miwnZp1bfHxv-|_|W3byA&xmspA6u(G^DJgDw1W<q`pvtEF-WXLS+9m3&clgB<A?Q$AmGx-@IU^>P=uolHGbl<sf_c5W3;X~5y@u)3Vw!m9~D6p7b_MgYA7ofK<=mmjTNLr9{`|%@%C=tAaRp2`WLeNfw{wgQq4!H+wW()*;&xD=AX<sSpJ!sCV!v5##GR>!Sy!~@pkG(t(tlrff#>;2Nw_rEz4QKQe4Y#;s0cg3!Z)Yu-8g%pT&)jC*(e*crRf~ahk@viZRFy<~ZeAvj&v>nu@~nA|L~TRc;pt$M82}r^0s`j!NV=&N|6kU_`0|mnoUlT;()%e|aW;-3>6D&~+*tOKUcWNEKAxy#~i@zhkZv<x*r_+W~BA2tYd1@%EljU^}jwH2l<|#VSZ0K{7+3jazw#Z6OZFBF4#zOlU$r(g;X?m!g)KQ7cqa@MCJ38iog|i*NVOYT_d_1?I#NopICcSpAovrDm1JiCkpa@X-BL7qqTT>cd>I_ri@d5JL3adz{=l*q~k-+_^X@gqHa1ka7s{u|@NSc7n$1pEYuhg>ibR-W2%nu)~<VR7-xJ+<)~cq?nA09K9kEllNBy%oG>Ad1d_Ym|?Z$MDMjePOvPH9dY$*sn1pf#o(9j2tP?ATyg(G3PNz$<d&N^0iLwRao4TlPG%K{DVh#iSBS32yFr_=j};s1y^HQOAQ<ht!b8RZ*F=vI(}Rj|i-nNA80(4P897%Qoqa{<ooK|D)lnnicPjmYVy&mQU{O8pSTR7NJV4V8vaCE=>3uaaQZ9@2Cr=L8bp%4Wn_sQb3nTKJZ;A!7CVA2>haag}7p1zU%+V34K6jozUN%ql!Q0gF%P-3|{uxM(8_9HJQF*9pq-prA8@5;dz2`74?7%Xi7sO$z@>PkSb`@ejxPrC_((fMBqGz-=sCzk4I=o1ojxl_7%z9<*biG<Y$-t^put$goz=vdCQX=xULmUkQnR+pVYo$=Vuu}k`)y4#@?k1xd3D?wUk-$a}O>7`<?E7>A7sWoJ`@aik$dlQkxzV0fo9}3U#=|%O8^k*fe}MBOe5s?b2f_BMn3-_<O4FddhW)>^8&L@7&DVk#u|ZPntZ%fCR$Ga+x!|ZEPG=V%fV+r<`+VpTAh=tSH<~(fEa(TD0dMC}*i{(>*L!!)IijF90IUx^fr`PJ598}lU%bAf&}AR55S+Oe(9&IPxyC(=+Ilx^IfsoJ-<LYGDqn9uwW>js`z?19`D5&qC<(g`;wicT)|4a^55_LTWZxugT`^rBaR4W~V#12Usu0fXG}6sx8RPTr0oOW&zgs5t=5XQSCaT<Ayh-vBBItj>M~EhEvafwvm%2KTHPV!pJuU6Uqcf<|ovoB~zCTAj_;edCXKF83PLjL4Jl8V}+=x18Hnt{L9nD!I))<(3iplSXR?rcO-S2{A9mQ5Xo`*3}u9#0VYcqtPj0zYW=|4>u>AvXkWYyN#-JJRv?2izv*Z=e-dQdPwa{>EpG<7mY+v!FZly7z+4Mx@UMPnV^#-3zcyEG=YPr1`J_<csGfV&9K7q<rwC}sUVoiRE+Wzk{)()qy^#oMf^l#gNpz9ka$N&#L%7MCN1mzFo(DKk3?<95N<ePH17%Uu|^yzNIdR-QI0AeW3U4XbYjMHa<tsE{`+Ozftreh$M3FT`Nr2jL;Q=(~1vSP6Kbp6kTDip%Fb6CqQ3OIW=zKEDaisd?fR255c!fr|~<S|##|t~W0$p?j7rpEawKbtNpm11@{odK-*&Cr7>M^q|$2=>}DL!7|GrYfzXwUEZ!R+vrngrwJ#i%hrkm3k%o?t4osJnIIp*N?J(d?jP{Z^Z-zvhdI4;+O_Egc)=#jzTMHUfb-QwtRB4#iUvWfOX>_k6RM?A^@Bo=y1ohFs=$}c<ozQue3`YX(SY?RqsajY2DuK(x-HdTcEUVZT;}?vX_9v1V{5dPkScR<z`aN-C}e(T?WLjoLuU~9iGz&7S(lElTQafierNrd<vsl@2nQzqs^?tB1b%-0(XM==0#~uuo0%!Rxg=3=D1S*lol7{1mrv`>&Clj+X-{x7%r2-G+!|Egj0!fOLEOEK6i%ulp~PsZOt<6dyHZyBWPgi6Z_2!_ZiH{&87&10{Hb`>9OX#i)795~^Q2=BIR@e_Va_4Q>Y75q1a7CAX|%}0cpKB}5yxym8D_ToUKsG?J}v-bK6))Nei>tSMEuzx0L&`BWA=#x>u!Kiggq#(j<thAP&`_kyk!KAg92FB6pr7r%~ar6%Z~|g#=&_XyimBdI2+CC#RH)d2SkD>>_zgx9NbQ+1Qee*m&Fdd`s<AYDAjC&A#i5?N_g8K5inBM&><>c*lNShw=kjcHib%SZzPzvQZ+ZFV=Cg2qHRgCl*&z~w{IALfZ<&#;q+EpqqpiKCr0^KRh4LWQ=15b&U%8J5o5F8;Q&OO#j^DTVN=Z5m~u5~tn;!`zeR|S!7-=MOKyd~XjHXvjU5z8e?Ay5iK>mcO5gpbLf@XGr{s>CrLuw^&dU~{5!m7749?@jfANC?-uoA{>y6>qNPrm)XdI-HCZx`$%D5I5aZ@~JWv75a85}BXFSWWqI>w|urJwK|rH(DElFk9ah3d#&VvbkN*uc;w1Q3soO*cNU_X^#pt~7ObSUx1!&tAPhIeeW1_cMghRKLmw#epK16XZ-<=PI1zch~`c*^xP=TFzj1vFC&nr{HiWGw0?Q^#w;%KT(6az%efiA43Li#Oc1$iQxbi?>a#hZJH^@^JX&tP2|4$-BzSdFuD21CrO#-MORNuTCImA2h%#JkrNkO2V=Bm{RiKYQ6=Hb^9nv!bT%%@C>?o;vZ1n=lcU(hIbv}Tl>cY(wH_NOLdO5qE~R<ms6qMcnx65P9*XYd7+Dy{htG`S3Bkb}zbr%auu7#VMEftC>3iwEwzLM+YH1IL?>g1q5E~;YirK;?p*62;&L{dy^8_uU+85uy-rw^`^@+PMmFmCZm#R<O>9M23U=?7Z7KVSYJCL^w7@`Xfu-Uw5oOfN`9QxcxjoD2Ce{^_5Q>?XSX<1HE7exe&>Tc#RhTG$S@Cg4o#}i~F&8e4CL^#5|&4!Eyv7?0ooPYB*zMLOb);eG4Yxq4S{vZ;kymh2Y=ucbk$FeqUg>E0nV;cL~(D*cVBTf&m%^x<()nM{7ViH&rhAUYWhupMxET_nX+|?N%w_0`EjAi%A0XH~FYG<TA9GdRc;BLRuHZUmKw5v>?R9g>aGLr#8)CpI$eD_{2Pa>g%P_pn?R#v<cdD4-59Fu0FpStcHgF}p)=!)gB@AwGGE3LOSWG9;PT4Vc0oXd4(?bO9O-XK0PGJMuJGE(f=xd$Pt#{D{0T;CS8t=pqg^B?uz3YGd|nuYSY(`JA~te@o9l+U+8gl5d6=}*%lJuFZ?FomjNS<BHpg&a>34ZAc={9xaM`LnzxwT;wJk{fj)obV+eYvb2wW&UqrmW;pULnM?avzuT^UEWoB6neOA*0}V)2rIkgP;Ukwe6AkS5pGb_s?Jpxwt<q~#oqazObG?7<A!=GyR~%(9WA?vryv(0hFpt`e#KC#Uoc|7l5Qgi4KYVT-SNRAQ0W(vA&TJ*Rl90^c}ehZih4z$2;*Vg6Nl}Chf!R{hp+xWCXXGCv%?$7I3vPF-$M#6c5ViGp{0~A+%e+UHP|qKDGaZFmk{|&Pc$_Vh#opP3qC!32@q#(>l4p}GqW1y9l*38l^G>ba$Wi(uM59|dqTw$&fZmzKXz*gPI`diqzItgej~}&yR0x(n3_vs@0K1id&XCfkqIr_aIaAUm7GoyEsMaqzC^|1Eunryns+zYqzU8~w#VJV4sdkdDiQ@bjLiMy-vBdGQ-^kgaDArUH9cCa8Om&&?Ni>RroNMTz8fNf{W78Yf-=JLObIu@JQ|68A%ii37FkMRq#)Vrw#gU6dt=?5)+o@8>YB9xTA!5TSlF?vz-XM3<NbXaxC+|%JgVBrSg{}wu#>O#J|L+AI!_64;8jB0oHD^}aE_bbLDzLY&X-t2O~TnDy;zW7{*ySmlv<cS#FWyAS!GVKXjifG?5YU`iZeJ~b#U_1l+BV%9c~ZTz?2V!Sa0kb6F0vCT;i5$p@M7WJQ!UyfpAb19fa8p>vI|?FJ}uP(u*#z8Z&Zo6uO(3U{$`7FxK0=ziez@0I^(lc|QDwYQx}yG9i0?D^xv<@<#LLGJmu8+>iLDcI_au`744V+6Gow=HVZcd`Z4+fKqp|GxrA(o7N+7FEd{wk~vP)Jhf+PEK&Z5+nBZjN-qYwQZLB1mT?Z6v*|%o=f~%?VSL+hYPH2ofX_`@2Hcy-Bj>Q5e%bc_n>_f_2XZ+>dpY(Q2l9Cc+WYO>`Tix5=-&CAZVf3BDQ<O6c@+-fw`zMHRsRx4?w$u%?T=erjGWgRy^9KHRgqw{_vVr05OVdQ?=2t}r4$NC&2SEU=Yp?Z7(|%8O;?2pMGE$C4>%g!h>^Czznb!HyYG^8NDPR#VaoMHH};eR@@stXanx~hJtlU0_UfgkJQiWeUT#bS;Ajm?f)dCha~#H1dAdxrT<nKdF>7W3xe^tl9qf8!fS@5rWb>g^+cm<?ZnPy>0m`-YRxEcA@9gb86umt6zplG(v9;+?v-9e`K2~H=jfQALPQ^^*0;!VX1|Y#7FlyO2yKi$OVzsf`I%)0H;I#vFgAFrmOR37LwRFd-gik<tt5u=lsw^bds<bcGL@}a9pe7Wf3H>SD9SCY`&J_RJD}sX({YOGFq1FvuXxFHy(wMU5Ba7`fbE}m-b%W={i1;XC*>FOlF_dUnxqdfC4qb%Cx3831bk(_(hq`D#VSw(E&*nA@Py%WUsXp1cR26>t9c3>tEA3b*CN(z|<W$dP5PxF3Cb_dYDK|A_6prF=Dk||+&CV2kcmYG+e$glh9g}vW2rnkCJ2}$USY=Rh3~P4yli9*^!l0X^InAD=^b`AYP{hB(wB^^Q_wSe@M7axd>Ae)59<M@|T?|{W1H+JA6hPDZhCkF^)k~Mo;WI%y`UfnV_@JTR!>7N7Q*?kbq|q6Nzg5wS;VZ0YZx~Y@{cr5hP3<5vIEVxKrIgS(+}Al;GIGC;n5ihBOSrNr8nA)NzxrFQlYm{Y1>2r^G<4HM{}GGoI#KcYj@!0}v*lWEqxas>AUAso%78k=?0UGj@$%6hY;@=>9Dj#X^#wI6;ZIS@ZwY@oZyrTuB$mrP3b~|FZ!!tN<O0uaUudh77&@KRrzuDG@#~GM{JHlFuCYvIQ|TEJo+g~JQ9@ng065A$$2c8le6$infKM;+CY`mcA;w;4M$5IgD*WpbxSMD2_|ILLU7}pBVjrHpAbQ>LHW{UUSpu#ZUx6(90*S9QVN9|N2=9O#_Fu|d3_Cr}iA4!nJB3zqOm%kH?%uwC{||Mi*y?))?h%Q?<Gf`*ceZLA1=fFvsaSdR+m^YC;sF%=)|Oq!7muTV_<KBb$_Sg7<?d=Y<n{ZAu1VbEG1GyUqxozt*fb%xr)fr}>G$cYJ6Wwb$#uV07T|&ZunM)z$&ace?O%CJlgI*%VBsYJIyq{fApQWiMGzEwlfY)BZA3QLnd5J`RQ@~J<Kt{*d<59lU`=E6^mtITbRb%6sMX3Xc`^H6D}Yr9o0Jl?m%lP;rjVRRD}}ZMSHqD?e78v^PF^NjLtstKZ?45hp-9d<xyFlrd>AYHgze8^V40LhM#R)bI$}Zu0AOzWhlVDCXW<<LvvoBP&m|UpT{o8_$wy<Oxet?Fqvso|Q87LrpMU-~dZu2;suxzDxv2{UsR-(1QXtW)T7=bm9U$q`O&fB=2bsE4^f`5-ZIm3fkQMx<jowT-_o`gLp%a{YM$^UK06EXGPRSq2cc4ccsDP#=Ve7pM58Q^LipxhLD^zTk_KhYg;xO)}1%r(^(zmMEf$5I4&o*DVb7}ic=pTc5lGTjTMWtF7e8kg!vuKJ<HDpCBfM>PSj{|Z1)sV9e*7d`G{M)<!sJ@lbE)UET6%Q9cykIX18A0JBiw$Y4j|!_`{U$4+=V3E0^z$qj4P2_3djIVix*MZdtf`Tz4Vn^b{gywi=i&~C*E-9G2JkVUQvn!JlH>ThHuz};^cT-W&fVrlYz08M#8)xZr)}ZfdLQv2_q5VGB4<ffaeVT|(?u?fN8X74`tw_w(-q;~l^zCaJkO0o4UY=Eq!sJk|0iLUI&n{A??6$DF$<z`XjC_v!IzxKbddsM8-pQm8NN>*YqY6Twjp1c8d#J8nx?pc3Xg`g+Erx@%6qt5_uG+}hwC)+cGr_6VS!>!Fk>>wL4b^B``RJ+sjWVdy<`?N@Z@S)-E#B)*jse+`Ao{5LsvS~AW#y7bi4vOiT%mM(Fu7e>A8+vIeksk!!VxVnC!d#Y$fn|Vzw@UNvBmfFSSc<nx9$A7~8k(EV`(5L5=?GRrYhl(l;oN=Qb|}oTTxV-71C?RZnbs?tSJ~fU~S5>5SXHzzCu>wDyd_Vd0eoxRI>=34GHOSPZH*dr98}IwE(S+f=+fG-lt0%2P51GkQs&8jKtl8^$gmP!Mb?gIKgx?aeeQ-Z3aj)i8IaGf4~}auE(Us_Qo3|Jpf9D*^6(yZ8_v2W%inDW&$dR`j|iHSb2r$G;LPeA#T#-~#zEYPo%a6itaBVz2!kHeZONY^1mb(63mI9*|yZz#b`%Dzbo8)<h9?900XX&fPN$Dq{O}+VYl5e|WrM*6H{H8zY;VEx3?lbuhX?kDuW!heO^mK?@8b#5`0?3_>B?){IACP9nqWfY^FN))?cZ<sy%NjRUm=!k}z*vU5qa^oy*fD%yB>Yqj^abfj>dX43XN6+{x$om}OiuA~WIU6~29khFvSXnc3&(u_Aik1B@nIn;fr5xyYnen}?Sez5K;-!Il?*62_aC~medyhwiji9!2TO%Iqylkn%|bOX$)iF0$9S}j}42l^J2jQ8s+PJG?)kQ919`*5j-jI$U6(IHn|tM2V$GP|z`BL3w@skpwI*u}Ec<D$icIS|G^K!!&Bid@#9KPorJksS4+(A8idt_Z*2999I7;6#I7VwVIe#6HKtgcfQ~n`ZZ+l_~nh?febHKB#l)A%v+BCbXYx$N!K_39-i&8r;{5n=d+O3n2Gavf9b89}>+I%A0<u3hPafNc06Zh^Ua#^*Z6xtK%gt4z^@+cBi|2Sur+pGkGL7!m=U5MvV^bGeJ}&(F&fw$3+h)NDx-owQcz>&&<qwaJ>@>ykufM-G~AZ49%gyWt1amcl`4=dpT0Z|Nlzl0Y*UaMi9mZEHs;AV70248=`kBP{XG=$W<$s(rNJLVT0?86a@1HrN#*>l$F>}f{1}WumrVX=#?@Ioe6TvFhdPi&R9jUVYJ%KP@jy*kXsSc*b2eyEvi>)=sPpsC29A;GAHF)1WE}@3bA&7Jf6XT$-qCYzyiI5wmuE)nxLcHnBbh9tfThtI?8?}Z#7K1)*<!1x`sJ^ponob55?vm`cf?ZDG$@@(XLqX`mDol<4t;#9fPgFj-SszfrI%F&&PBH&|9T%z?%Ba){D52G%3vp^iYzkww#(?C(lm|nYNEbM0yL?(QMs<^_{;7>pE34G@G(KB3ZJ=<7Y75awK$ktL7RWNs#}Oi>qdGb~`})rQu~1rf3=N9Wg+n{Gdh^ewSGfYhLXT+pU>`racZo;h+@2PKF8nfJ{2r_}59gY26YY3YWLjCrRob){(?Ee-@hz%@@nuW(2#<p?wSV{BjowS32C%0jTKW>6J|Pkr#4pav{sfg}G=$qci8Ctbtga2^{7~l8f{RNAJXTXC#V<&t84Rmc206)47kA1*x81fU!=VcZ&189LVe_n;q~jg4)*-NQMyBV?-O029e(yC6=~2BA;ROmyS+0fMqZ>3o9E630CD%<kF6LE9%@Zq|O&a<#-oL;b!`Lz=P@hm<J;HNS%#^u2(m6f&h?@tpi@JdkJ;u7katFdgv%tQeHpeG{`Wj7Hn$Z)oRdB_=2FOV}R{Dq}#hFHx@Qo*-|WE|A05zfo6oTBm{0#9TSsj`9;AF1{J1$f*Ar5xKZG_#d|>X+l5s0h?+tHesZ2Q1Gj1UK%idc^j=dwhlviF!)bCseI6B+@UGYaGD1A4a(X^A^sJrQsl`llKam7+Fgw^*^>P-!R7B75FI!B<oJmEw)8L6f-+X&{5>N)X?4SA3MNgh}<QPt+S2JKCEH5~54F<viz1@-i6Qhl3BK4A7V8%Ta3UXkfrZ!7^reJARmx@y}F#EAwzGktaLL+U9*5RCJ5<b{!E3z~IIAqgvOq_YorDj`XCx7@iA=p*}g1QH8P1okosgs!3UYA|%+>`~V{8x%E<pDe8)k9{;kaGWuP~O*#;ni&(;eu3b&~dw{A>+|CxmFKga07KZ=kcaCt<Tj)CyvzZ#dvI3aDYRZ#;9u8e!nCi@3Dof8%!Z5gY4Ct0AmgH^h@%}Dt>_z+K|R2rF`61?Y|tMI^fw(9UW*MRcS6qe`bY%eqp_;0-GQ3&LVPcwrq8)f4D|j-0{t+!JXv%S$mhav(K0)Ig(Y1$yc$nPm(UBGs~fUq75YdC-NXb&A?HlYScv$%IcdkXG}Eb!ypPYP%9(Agsu_`-7{ZkGW9cQNE1B%9Edoq17WVub`f0<m();p?VGP~F5SSJvRmXG%dWoK{h|+!WV}b7r!IZ~SZ_HEbCYx~?Y2bVVzKF$nN{(x<I$2JQ&ee1Lf&q=_9J%74VRpu{_lCa3a+*_qru};HC>NsiW*IY_!f|+o$iT&rI-Gik(vR9X_2`NfJWq=pHuHtrf7K)b=L9%8o~KYTn{J_1`U7<P&R44K&}_6WHV6JR!RCK{+LW5^kefJpN@lzQlv8$pxGA;Ff&U2-bhbK`Ec^CP&tu2ssBCQ`TqoZP%2LM>qN_A96Qvw3zYzL)p{aY*zya!H??4lx%4MD4qw`qKaq;E8D$yHFYgrI0wRLhU+GdFavK4_o_D;UK4^VKfKaU>A2s%u4AX64@Plv-D6AYA-Q1y(;XYedz6|7_c8-1bI_5Q<<^1M4qGPP<4jl_5ky~7>FSnA7j8h4eaU$!Eqc}#aBB!g*X%Ylko>V>!95lYlrVOS@Ujmqjhs@u+r<K2v>=~<wGE3pO&FTGJq`DMXfwBc;v1AJkHb|_zMyFJCqbBRxsRqbogYO4n4jbgu8@CVM8gs_S5_<AQxqu64!}(aB9?5KFzerTqIFpH4d>0Umg1f=C6IEl@4-7wB^wob~IAs;Hu^bd+Z~|7CXYqnS^#`1sDsj>mej1&*U_K>3c!w-E^Wlsj0RC<|AUC_Wg9Ipv^D<MKu-4nBn|I@11o|@*97n36NI#zs<hU|1-sdT-UtOjdJ8eb}7lTKnfG!IxeI6@XvE+i?%;<7ug;*Nwu#qNtSA7G*u%tpkxVozDSuD_~U};lwH0mOZI6a|64?Jg8eE{SGRzHlY6r&%QB_P;g4|M2Z&&X`=o#%LpsOnTHz(}LumFG&p`=2UQ1c?Igr<#~E!j+)%gUZ1)#6TO#Y6nJu0w6)UxZxItc9HGb(49<V3nys|<6+b$8TERRAWH(Vp3WCK0Y~4U6S;PrsIaTS>~j;BltY)9CA1ssi!)ESjIDhxJet=dvLf8!3sCQ@K|Jb~Xz0P$YplF73Uf&j*pU~>WhZmCQ<SItqBXA`xxlDM>@mk(9xeI>^|5`Oav*btP4R(60;%Kk(G0EN@dy3lbev&{NNmpCx8d)3AP+niO{H~szP6^jRzV=iZB?DuGxDH*M=(OWo}kEe!`;*^K1eVc2QA-DGjWvR{2BM$Pn7OH5@)bytz_Bgy9U5hN7KJGHjJvtBofvCL{3vEk&it>Q*`+XGO2zdh)neF==`WSYP2HrPNCy1MZVEix1gjCmCfOsN+>X>>it>WvPJtGe+LyCTC)1kjGh|S2sInF(`?QWfKjcbZEu;3FKZi)A)+iK;F3+GCS1U>jb;Ly=`Vl;i3}<LiYRu6CkFvw!cWEqEuPsRqeVwpq|wllL346szlTkorFz?gn2@J%R?O_k@r4&8#DVg!;5$w51Sf{Sq<U2tvISW|R-bLVk^%>tLF-3@8oN+E@%^g@2%lmD_9E>5gEC{7od#J~0A{T;NH9h5*kyyny`T)!ThnNcUt1(|`URXs=8<|K<5z(L7N*?MkPeU{4cefib&uOJP|C*oT#10U0){sg8bs(<CPm{-vJg<9pC3NGxI=`N;6V0xYmvhfdtFR5x}Yw^wB)QU|3YXXQvF8Ti*d`EURh1*1iuO?b4f;<CfU)sF^e_!iKn|^#+I3ppgzK2f?OCk&?1Ewsc`AZt%s+8YV$3qSQKh+W2nCs#s%W}d#HrUSSsH6T2W~oGMkjDv00wx`IRpV&h6@;Ix6Ll!D61epCQ>7=BY4U0(06z*$f_A>Aa>r<5ffQPIl8?TG1!*s##rl`~K8`%DYB~SHOf-c{w-CvSAl&^>^y`1*jw*s!=Hjqf!w4lg%+sHBhnv^J+U@wJ@`xVtimHjQDIiOJ$DSKpTd=+)=tIvgtK40)Jzlvc7@KF0m~}3l|UzWbwpw&2LMhSYSn14VxsUQoZnC9p41OeEI%I?V;^2<b^nhp22S-A<($}<H^m#D}5y{>f$g-rSPu{5@g59!Ulp6Hp|N2=|FsnFuPGh#eT}1l$$it*7pO6EUQ8mF)v#&`7}DC^?V`K1Ycs05K{-CXq$R@RF?{3GonEn<w1-kAaViJY%jdToNBZQxhb>7+%AbD=)>F449|?H6C_+(RX73hEKC=rPC~}L^@(_WY&_}cfG$`U9&Bh*T69Qa&oage$6TKkG~SK%mc)RWQ2oTh>qKdlBD<HZU6il@xurZ_M*fhK!!qvS861k{2rD|UJr%5|;))`Wj%cm2pcxlDiFZiP_=I;i#PyV)Erwn^N0^s@(8F7moS^lR%V6jWOnGZf>!~zvc{zf>r#0^}=zGj&kKxOv3*icUWumJw=5*1v67}@SRH}dv12I?E+Q<n_WRR97)0I|BQrNo#9_O&6dX8%5gAmL?g&-}*GZPno=w$%hgy@|*o3KT0WJ~%y`&&v^uW-40y}w;4kGm-7;_d;)4x8XD^kAgL6F$!()>VdOiv-*ky$P!)DCIY9b_I*DuIvvRE5e1*nHUoaeVV@L8v01YI{YyV!;uccLpCZg;S>Xhcd}9%v3q;nE3~$14B9}Fty2!g+G{hvZ7$bFL~byCfsE=?v;Fe5SHZ}&AlWXh2ptNaYXaC=tn^EXLhyd_k~8J<#q(R+J+Q3b(#`-&KUEj^0mJRE0!r{q46*6-ft~ChmwlwHfAKF;DazDI1OjZp9DETX6E$*}n#FwgDtaP;o5=h!N2T7vjTp-~l!g@IB-ta=VnSMqGSk{Lr|%}*5u_}(9VlK&oda&g90gzXW{#wNtprkV<*w~%3L|S)w!B|0z=8WMKKTsT72A-)!0n-rlwdYy_C3nx?fnswT=`6G?Ro;z2+2XT45v;}zUfx=yP0UN6gJ7Oh5X}XSK(;_HV6=lit0rTzBDVaRjcUfH5D^omQSLYFWHZ*SH0Ja592aJBtN8G@XE`r!JEZF+Z%)*l*P42^8XK(?|nA_@u^x_QQD{bh;?&Xa^H0#3J;ZPq*S0OTpyw9^hDEzG4GDjvp&9&{(HTVu%E-Cg<z0HCC!%`k5$w-^0%qff%ehXQ-K$?z7`mmx&y?+ZaHo2RuzDw;I~pm2vvvZ1|zZqZe7I;VpVFzykcz;9npiTOf+zBCT-QzpQF>6h?`g`=s&!M_@_7i^Ow^jPUOa%Zz7<GUoOi>dQnT@5Y#l934DvnEiPl7uTJ?3w_gh}HIJ30Jc&#XoJ>bHLHom8CINcumh}y;sKAbvl6M-)99{|`8zsfQEemFEPMT1ZtwPAVn@W`+LJnH+Pryp3V>nG1Xklsz`6RjX%IQI#gi7n<2)`u7$fP_s07GM@s?cV`vciaDTnWcS-7Of>cvx_&#(O~mMOk3V`UL_?M-?{@!=8DJ^&f;>n+V-23I0Fi$kret9`&b(N)O<AT#(4h$DM3hPlLJe86u!&>}FoSR5xE#+zkHZrO41GkFwljFm~1=J;yED=ozjwW#ka6MmpOWZDpM07=@rNApdx{s@!?K*q$!Cl@Kx;FjN0|Gh5jWw~pF5GikH6s(s=%+%iF*=Icze+VOFlWcUM=%!+68=mc@P6#DWP*Y=x3Lch{Bh`Thi738=}IBUe>u5O<xp?gt?z0k4N-ND`pmXJ{rW#01?*Q`ZZW}CA|ZHBwLK145QOfr))A7v_*C^;@^pU{++QW~M7t36}xUP$5}^6~aWNt5a$YR4=|C3;o=SNG2st(c7}<nmDObAqeOMLC<RJA5->pa%oe&04__k7@ywR@;+dtr}vyM|{aS{tDTIG7<#aMXWRBAfGiw+;3ly8$kR`*pmr`WhNx(CC*)#tO_BdoB!YD(1GRly^zxgArRW+(2_fT$~~LecMCg@2F;qE9Ar3ao0mW`_C0A@%Wro*p0i=Q9W`Jv&V6=bREadvob>_`v;uD77c_#nHu9akISUrti|w&BSm6TH_o=zTX~l`vC`R=_9#_KG|JN+gRG)Sc+jWu>?`F|C$S^K8X5aqn6n_kz-T+pwA1R2w$)`}w<DL!guFYYGq)hdB=3t`tzkF8;#X2j=^mU)=NEpb2kpv4WE+M_eBV&P0YL9={uf*oOX1a5CZ$N5+(+?xOysjS=^CzfB09v4AbclCB5b@?9gu}L?6c|L8^!Kt#uY}h9siL`L&Sicx%bR=v{Iqsf1*ToO0<v-EI;#}z<;X>qQQH@=<f4hHklmI%)rQFuaD$VNy1zLKK-e2PtaTlgEeZ$a^a7DqiH-ee3%v^xO@OjY1$55RY*lROCZf&Dl{mWp5v<PpHI$sb&n?0Dp=ONJ%nk?HNB{x;2|cu1zz!-~8UDjgE{D8xpHG6rd&P{VEe29Iql{+Spzuj>iRuIPwtXYn7#@E$W<DM==gw=iL~g8|2ee!RM4CDyN*=6y4y@-A%R2Li;f%%CEg1#O?QR?dR9dD6#Hxr61$kQ!AB;hP8T9t*01ln2V8zQ#YDfW_yU9Abth&yDyq^%@3CRpJ(zX)IMZ{*||A#w}-t4T6JjQnw_k2f@+f6W<Igwu2dr}!L(LNqH|3KfY3pBu;7dtp)eXeZ-8j4FlFK^QU98AfOe4*Hi3D_i&`0D~h<fMf~k#3SxP^at%Hl<xzM-wskqYOPutu5AFes)kWdp-l_|LwKy*!=U5@~9sDr=uVIJkG5HBB+Hw&~DA8dPgq|LN&K4j1OHQGL_!6UMH&qbFq<FLT1%+36o8nssC9sqXcyERDVNN`^~VF3JHivh+#Fx8LBPJ$c}wXIaGt%%14-#Ef@)Jc$^9mr3l4RR4LU0{fc3#Qn6;>r=^F6B&a&wRpb^(AOSS?0Q(F}19;w<b*I{?Wq)YAjX&o{d?Ib8F;bLJqO0Ize#1}Z2aLDgRK>)pZst^B4sfKEwdx|{@kM1e%JXyHE9fODX+1N;E;K5kKlO*OBUYAz15lF%&i=H=K2wBZnsg+QD?*W;q|^ioDnA0qo6&)B{HHi-7M%b)Ri~2@tHV{k9Rs79+b11aEP7sfN=vpH0$4mE-3R*p4RB1+fJ+59j^^Yu82G^Ssl$cLE$_9k%6ko=I#TK7CE(epj*vhxB!$k_tKl-9HSW2rJ5(K<jGga&*6m!zov{o7b@EC%i>EywoR#B!F_qSk&983TrKUi*pQFv4K52wtn}h9QF0*WD@I=~e`DEEwnMCg#w*Ex9rL8bm_JQ9&x6n2ie9`oRo>n5mF*aE2({>VY;B^QPegkEG4GtoiR~z8cC!a)PpdBM&9p1MAHL$erC3zh=gca?<MtM33^1<!ukLnPqRJw(fOPqvJK3U3ONx6&s6!8yc&(sGpqUK<EQJ9?vDhdXOa9KBQS~g%=f|>#9`lh1gfg2+LmsSJyjQx+C7>bH-aV0tb!*SegkGqGq<(!t1){%P|Aq$Bm0^-O`tWrwgt%N%cWP@BoPcJFEz=AGhwc>IwB7ItRqQElV4L+6J`pwX1YbODR=W`K*zb&7V9v*!RW%wl%!y+~rHy7LsQKQbnN-CoI89RqsGGer*I)`_Zj8RT^4*ZUr-DxAro`yVDbxxDfEEh%iQVA9+cujlj^x^6N=of9kLd)ZIS~??#DdkYOroKAA(d0oIDyAPFq)J4y5KI>F8T_R17^(dk#=Uf)EwLrJUxJhK?h~`*aoL@6thGYl;(kPPpv7*XG~fEbh`A&HUgb?<JwQBl#xNFr)|o{u3VI6BDZu(!{1vP&A9c4)iT@{+U2GT;3%J1dV5UQv@TSm&8!c}DpdY(C4FXZOS^SN-C>O1Jl^1?M^AC(<H7JyYd_MpY1=Nbl8cRJ>|I)BBmMPFE>S?r><TIL<BS)0fgbyDUvGv4<-F+GB@x8hHF=yqdTf@u=OcbR@q)O4oBvHLU2NrjML3Q&;%5Sz^Pe#*7SAj~AGV)0>;pv;<s$lDai(=NcD^dpwZYLtfn*k6_br0`iPE@74KN{lYk<p;nEk0p4w89uI0Z@n*AWT$|4SB){fh=nfli+0GZlyx22GrHR{mrN$%MIEal;kZj5d&q8F87fXz)P)QEjLI?RQf!|7)^`L5u+TuI(RsUW7trej*u`L*ae~I4)9RYq{W%ExsIyUe54w|w>)gF8H_$&*;!>6^u(Hg{v=9fiF&h9+DYO(n9bP4O0%z&w@4Cr>zZM3Zc5&V+RBi$F50jUMV^({h?Jq_Vut{QFzB#sjK<OojFeeYOAv@-(YP?JJVvr4-)N?(A;#n-txLOzi!iTRf(9OEm<|ao_{RAJ=ymI`6|y?LF{(u^kq=sdv5acKRFQ&#Fqv2LyJN#m0p4G}K<vGSd9fuqYB_4hsM&>L1GBTXgOtW7p_AdFCUezbkD5IP0_jje0vjfC{QyI&9e_Bz$`K!hQwFaJ`GAIxmP#1PCO7I_%haY$AdZ%CHN4JrnuOx#xoq}j{k+%i9amgQAP!u`IY%`Y;lsADg=ShMfO}eux;0al`=aN4%+Q0Ee!rQ&-p@O%O0vY8=0~PS(s5W?LT$24qrUd3Vt<an4@G(5+E^oz|EvGA-skW)FK4s<8RcnChJzC6g~H#bXA8eMKIWzis|ioG5q6;(5MnQ8g=L{|a-VyAjSrVy94%s=>?1^CAgBu6Uj&ywh2pHXd#nY?TKzzW#8FgldoS|-I>exO;ADlv>f?uALW6is2V25CR~;ym!x3?gkgubmEiHIAuwxf}9SI^vk2!JpSpkkkX0fUc3(zr<gcO#~AuNh|%iyT-y<O}gE+<ypZFyNwnnhxtpT+{ACYhY4Ea(o}ys5UyfKBt<k)bf@xhhvsZNz8r)&nSK*M1GBkWFRcw`+<yWpag*JTn-nguG>w=_1fR_6Q>IA&`7E8FkxvgDhf2n==#9k{=4oX;o8mquinV)9>az%A&8EgmMJG+;uIE@~<fP)nU%v0W6t1ljF$EILV^C>h{mxb~eL~l0*ppF;vOf)mwOE$3%h{RMmaxw6cequtQy14quF=^f!j7qH+O?S~m)1gUxtHGQ`<1mpZmV7C@i7>B#v3Fc6oawy~+Puz$*jW^Bl5%Y5hLHxw}Ua)9jDxO3)PKb>;<*2>tJOLt{Mx;%B+M@Vy6fPHCmuCr-kEkKxNa4Qo4{B3D_<dH(s%Z4_d#6FF?m<FF7O8Ekt^<l*>sVmKF)*^->{(G_Kkl9^~k$H->wm!~Wqt<|0_)-dG@re8Yf8wn*rgPdsX6$dM{g9QzbA@s5Xr7d`*##8G#zRVQzaywh#^HEk?5-svf5Z|=-67DWHue3TKzn%<<%(qs2&qWQ^c)xxFLaft7&DSiUxJNk06pV@Iz#U5oi0SY*akWTdoV=f6OA)HBjN}nFJ6`L!t8MOnstd9XH`5<yxUnC2@ZC?tJe>5L#`P^EfN`%G&^WtKjCnO1VVT455q<j^8QBA><w>H++{))CfK^!)0)yU{G{TPrNPRX(X0KF*X>X#yGkZ>a}E|N-DQ)Iu$g8{ivpH$5ZYw{0~WOIJFn`XULB_s0)ayUq2Rgss?*_N>q_!R=0i2rWRvMdJ#3&5tNJH8Tdka^?Fiv8l;v*NB2emw|M`JgfaZiuIcEG?HQJgzP=BPFypOzw)5+gspbe!((8~mR7T&yE={#)@ju@p6A?^%W;!z?0wO?Zf6UuSag%&`3bw_OEYQq&(AU_aho~PInC78dQ$^SEC=ps{{X>+1Or-`xB1T{&BkcxIJh5KW$6C0LL`BaVRUm_61HOQbU_7Zl;naOuBO(OeyxW+Z~bwrPlH$e#F@ng#U%y<l>NPLz)h*;cGiJ6-8(hLzP%VUi~Y@{{b1l^{5DcqZi+-gn0&?=OVdhHz;(xblYpO)*H(^-iR3_>`73aJHJaAs*j&xs4a;|btX<mq31qw42qaaOEK_N-tYBaS)=iNzyg5+x8Az)yAL^^HR?RBWf?b05bJOx`;A|7F9=&{3mu=^46oi$t8k6=fH6K<I<;Z;VzlNSva0obkX+P7-{9pTJGAw_d5j&hh~10EI_lj(QR{Fx$i@%%&ZpLF>TyD3Cw?UL*Xdo0z0aKh~ML7o>|E6VaV~D=25FBUIRs`frbL9?m08v5B#7PUrBqkF!32xT1OMNaNm?_Mll;&skb&!!I*Imv5}T-zjA)S#UP5G06qb%ByyvESGbC$M!J3L{PGfMtb_P?=KlpEEl#vUl(1>5ZBk=5P*4AvHP1_6Zp&rE$DafV2=4ik~?tZl9uO-aj-<RGK)Cdg#h;MD7tI6$)wMB8|p!;z06DyY$r_l?uJ-+^n6K*xu}2%2URanLM|T777N4~wIQdg!1uim#>!ns6My;P!(!sO3rs%o9Ki`>OF}GZdL;K`=qFTQ(6yY`bw$=#FPt*)X*eS$!})L3weLEg+Hsr+=5GXI{;9ac&xcMdl+x4=M&k_OUY~y_MCIcBCqx~r1VzehJ`s7Xf-%9f_kGqjF*UK_>pb?fYaJTeJ*x`}n#V@zyct+S!KMyZNSrM5iL(gbw80=D@)YfN<Zf!#EX6d%@+C5vHGmn|f<6W1z_&g23D6N||4;9mB@GKrwamP18pI3JqB`^BA`QLrnHgi-98s(|=0yB31H?RA7=mncw#(ml5Z@UIf17iI7z=KYV#&>8faacAz8?FTLANFk=z7tZRHJjqk&wWOC)J%ZC{{;c<{f$2ak~83s2(q(jI7`pMmCm&nr8i(weDr5OoU8zigOT@6Ie}&!{^nISyR;J(B~93*0zKH3;0p8=z)2)ZJiwj$iJa+enyPMMB?PG80E$t;U<V*;-_Y&wl>$lItec+mBa%@5jD}UCfyO4*PR<VD1gaXV=-8KbI<{l%f}K#>hApT#;gXV3%yDw<=U=fyeHT11G}${eP^z2lvJYT`R<tF@$bqPyTHl&)WHr!CpEY;uQ-ChfAd?40g7k^Lg6n@Bx~*})?>9URLPGk2}xc}S2nT54#NL(F@_9z$<%1j1GZL-1wx^g@yBOChM&osh(f=ukZ49zGCTNfR5>}p-0rO9$NdMr3R1f|%5W=6WZ_US{ilT}V5F++^!rtB5lh5Ov2YvCR<u{eKu9(x<Hlx)0K%@crYVqjY>Rx*WaDeLlS{r9XooOj{d1e>P`v?D5(H|F2BtXwC3K}q`&H`kmk|4Eg5m3|(&Y$==$xQNkgbD5=BgVb+CXzNt2uFNy(eVxYeQV^5B2s+ZO@eG-OEDIcvcKp3aCTxA<d`b(dU{4kagx_nUlA?g=1v8<pzK#*Xstw@w5$4j!D9p^>#WZqcS(N`ALvA(g`UytC1+ri4{(1koYu!Gb(j81PR!~SSnbSczkeiL{&ImFEE&;w;l#Ff`W-St4AIZ)Ea&>=HT8w7D_6#B!X&((|Ya^aOQKVIDwXv2P<<F<!ioRblhzww)8Tz$D9Ehhtn_;ko+6aneo6=gBXujx1sk~dz6m(yZR<NOR1KoKbc<zTM9CY6vGiWlTEP#W>Ww)@W92p1=jA6i>!&^#V)a~Ib-%?t4dPN1k%v5fQxU@%eort#og$mJ0FCn%aZ%puJZWx_UIg+SJ(Ok<X)Ho9+*zSPIz>h4vDC6SvjSx<etx&U72@CzWf`tGJ&Z(tb?r|fuAXYBZyMfSvJp;?gy_V<iNn8TvjB{gIU=nsa^0w;X>iNB;rtMB?uZUWWH*}lZ&-JScy5oM>Lm#56f0F|ADVBK07`Kf?4eCLVaYd2%0|;9Eg-1Mc@28p7fz&%yypUKf;_&;OA70P4V9eKKq9LXu-Ib(1EooG8uA(T)*Ww5;K$xNO;XkKxdKOXyM<j+ZD$48wOocMjKZcm_Wd9?#}FI2{it<ef=qWeCFSk^1SuW8Bm$`qAB`6_B3dp_^6{6en=Hcd#gjn5E-1WMopru8yyo(<X%QeRx%}t$XX9~(}<G)@cBmC;B7kyRw1c!RUuz)G<~R})h+BvZQqteW0sGW6mc0KRiG^=sjxJC`OfPm^Evv-E*gLUx7h}N(>lvSdpOcX!M%0z#luUMYPC*F#0l(!4E}H$Z#_H`>Rc36T1^i#xZ3lPd$+MR8ejC6Kqg%za}CZp6y6uYK%VlME{8CtsI`_2D{~+rm}OfBMGV)0@YW&Y2JFE_Jr|wN$u9mcg^^oH^&wFVWRAo0pQI)am-n|n+=U<fcn~4HpAv<V6_Sv%+UTHyA^$k0chX$W7XGP*0w|R}_lcL_y00|OSkH7Exg-cD<9@#PnZGPXo9=z~=<AbyKLfe<?aID$3tHLA_(G}Hr0Grpx1GN*q<hm5E*B~7_{`CgLL*^|$526POv!pO4tt$WmNH6TpP%BuG(mK)N*HQ!@9OUPyp?hSTbo*)ZHmE3H?fnd&2zooK0U)hF97@Y7+5x%3Y^;}(iW9RQo{9Q3RSX4b=ei@*4fDO_+KTd;Ij!3_C$e@m97FBNp(1bX2$&~`s%nN33sq3YY(q~+*7-KHpx$cu|W^3pC4%06dtxJ&@FKs3w|ZVt$=F~UGgIQ<B%b<<hM=duh~#=j@!6^(^{L^bz?(-1CH|rfgkDuY34eOxDjjp4yl#DkQ_l`+HU)%k$Mf(C#4rBMAp}T_9V|RbOZZNK%r2g&XLqCR2MI!GpxBxV0J@o#ti98FQKgdmG03zNdj!jH##$acvxYn4eS;*NSH*(*id{B%b5*j^!6OQ6A4PxC_rEm6j;ZZWM)*rTFaLD%pVN{5R}7=4}!o-)gp%9NEsBO;iq2SDjN7NGswzTc5G}ut08*NFSX8ouj)+-?oG6GA!lU*T@e~kh)9UCdirzGT%&L(U0F$0Xf|(85`Xhl75#wXHRw2q5>2Bg)fTYmX^P+clITge0tIl0xMGvAm_~cTc+OX9FSg-#%RfB5tI*>f>VyrgHhZflAxS9me%|E7S7aY`A}xdr%CSUg<Lr7&uoszeY0_U|Ca(9&Rzr+~unQ4DaQ@mU>`N-xv!hEI85WjJd2@{i#Di?dI*^&zVP>GRT08;++smQEp{7(edD{h89b!UpI(RbXC5bh;&MH`itDlmu^;@wnz2pMh&;XYjeK=vqVGsrk>j0Zxm=FU2_y83FmA|O;;$Cc;%z5@5p-K43MpQa2RZ{vGe?5HIoZmPybKtZTjQO$S1;Q}c1(q7*b>?+zu@V309O-XBa_zKO;`)z)L4Usd`xMRy@%C7@W_x@5^|MuOWx@)_t-ka*p%`*L{f$yPFZ5+sck=!?lhOEf0|=vqcV(YzRwzHGy{LbICm6LN>0?T_@5j;BS#zG$>$F;*^RfN-7qg!N=?0&+5L0Ndk4C!~0|U>tm9JbxO?L=xxZ(NM1BwC^->>n?IU>XIiZAiM(^=)VS*gK>QdTTaBaIV2_E_&cMJM}N#fobAi*2`JOp3J?Z?e?WDdOj<vKzK9am5g@EPMlh<rXdNZIfH2j&E(aMLgwG^yidWO8ZuZ@FS5wfb~v1r<~A!znmV7IcvS3kuoi^=cUy(VbQm>`jm0Xm!tk*bhG$pb%~+NNyT+`amxF3yDlg2FTb^Vfnh0MH_NSktNe<cTFYv=E-6NZf+v0ZcTx?SBE?kVYDCjHr)_&-u@h75H@x<zl`?MB@>}(bYb91}{<(o^n{DdqaW-u|F;AzZU*YM$8?A5ceK@gGTH)%G%9m08$%+!sO+IB-dr>VpvD(^~_`aM^kxpXLcW&0!Iv-1ahZad~q`1PlP4`M=b+@baPi!rGS~Xm0ZyakUILaCG`dproMvO3o#|SHhfF3Y=WTe=yjgWE)L<Y**^v>HG#@GT@?3fla3#z*H`sNKUXfF~ZNQ~qVp=_%lfuj$kXOJc_Y7#oDSA47|E8umJpREWh)-1LPieyBiswperg^@@Rs60}sRgf65^s3O17|}>Z;MLvONG1`gMw%p3@k$F4af3G#ZDKCLx|)i8dp4C<9_f)0S!srGOvr;zU1A!>NANZ5;~0!rdA`BZDt6&XPUu%JW>RxFoDvKc7)Vwk3XC03C?WK$KM5zrCS_6yv^)sgF&ND3(c6#j{ar>?b&49%zHCx&6{M=tJmZuWBAkblIaDoa^tG<peY-sguPvv&($;uu#kKy#@hj{aAp26}36ZE&$3&uXC^y?5>z{D#caP3#Y1|~$HkUuC%ehg&uhl!9wK}d&E%i-OOewVQn%IBCTgFj*@_MzkW}H(FQmb7wi$4Nmim9~}Ufgijidl($S;Ri=@BDC$V4J9jZAKsWC^{&xC*@BE#Yg&Z-v<mKlmG!IEHLe)wpOaCpmG&dCtRqGzuH?nzV#8RMgZ-fQBo~ZyuGE=uFx;Ipcz00FH|l#RZFX-vTOV*vG;<mPGsnS?K~kWw=G6WWwcxWR;Sb|>{rG+Bb`^|8KDY53lwldo@`GoTCMhmFIRm&t&);}fD+!Ttv{s|X$Bj&KE>Xw6O6R}eR-cU(eO~cb(=qQFoL}nifOFWH4Kec2h%_RAQlmcgCdboBBq(95AftiEHTSE@xVc5iO)A6yT^*K{HnzYmi*B){j;Q2;zLo@s567CX0fE503hQPqRPJ*RRuc*w83Ka=u`9Gm4HRzkko|@5@)K%&jk{9l}5YSVd-ki(8~d}=3Nk20nV_%jtA&Jc>w6t7_uV=n1nJ$nMWmI1tnF#ALToi5523Sj2_7Aej%KaF2m>er)CMIx+5_kr$H~&_m(3-H{G7kd=;#WAfu?ge}V{lkOv80K}cwH#6{H%%dn0y2`55ctsMRbMRt?+Ed8v#N^On#7$CK;+TM5LPChNL1FJbM7YppPZ>(|G?GH+M;Z%!nvaqeX`&JcGmaz&Vrp!2`$8fFHaqvcVGi<zIKF=WOiYM`6Gu>Kt&|hv#kCQ;XSPEAiLXaKjP(Fs>WQr;z-h$MVBkIyD2)Kl>3M<#aI-xklQ6WVQ=SBti+DRxHuo3J9y|*hYc!;9XAnC?_rdkm~2Oh&nhf_EdQH_&Nnzep=Q*!@@;jK1z6P1`p3B{JcSXho^6t$GzyssbuwSNhN20-{m`aOCP?9SXetG7Qe^sndA#*!Y?fu~S}B{pcMBnn;riSxgq(~`4Jk+}swq2#?NPvNOp!v_^K(GSvyxY!>RK@{aIH&bYkf!oLxh#bG(Ytv5ICN(kH^`=^GkXcn`{FF7D*$zW-ojYDKBZPkf(mVH`<@r|ocHM6+V@T7xoV#fQVh#}vwi#!<sYf~#&F;ZP)}-DG&BglxyquB3uC$IHM0)9bvrevJH>+l47y9^wcU!iFTirTvj+{9WC5E<PU+BXKM7R-TJWd{QdTXY_9`rx<6DB@tT{TyLxL9;hd+m%0jv$6Ckz*`1@BkoJDD0>3v`3U!P@w|={F7Ed5QrRo2soSL!1XiYybjK9RFtFCpvrYX1iCEXp}ps1RBq8JC#Mpn3MZlTuo?bub*i5htC72CT%-&W{4!F8H1l$h^z*R~P?TPj)5fXM*pME@ne5^DvMi@V^>Kqd3eaLBIT4{Cq7YQ27pj%9T3xF$hUwIPzH9+8z;-)SjUt3^3kMcTY-|Z}<Jw(X4@}?pQr#tH*y{)hHi?7M508{v0*r`f^kYP@MDquTqES?r7>?VYd!{DZ_khT9H)6K^Rwp)r_kd>DY}drjJ9k1r8)^S@AqUo=l>v*-&}=U)G>{*0{NgsY9c-4jCvF(-r&SUUgCR)pCRi(ze-O6_$-Uv}X-Z826%;D@I#Vb#=6f7#v+R_(a>#&*T5z@58o<UoQY$tV3a5-@jP}XHfmdt!TMP$?9T5U_r%JVF&>&*0PrGocT1*fSAIJ!Qr4qn?w1OE_Ui&dR&Un+K=FE{UNX($@!vQP~_X)2qj8}@5iVg1HNbK3XFmwjgjNu~9hRm5r^2`lZ0zxOkoJRS_)npE~_zh^GF@hpbAu&W2%z}D3%D^Q>35SNKl0ng@LNP=NjHpSe&HKM1LJV8PD=GD%zk;<8JfNPC${(=m9~dGdxXSSOwq(`S1>+g??R1pGk?A>=7D;qU)PHpJt3$#l{TUseDSX*w8B5i6_T~^8W6tNU!%HH&dO(p*g>bkB^2Rg|NF~0pCvgKkhfq3_2I5TbCJP*Zc9wT2#-1wF+Ice0Ym6-p*UXsbj>^^KOI747IG)Cpe(@Z1y2|{wI7%+11VNE6bO`zh)?r3GBp&qmQ}}jDWQS)-06Y?Pr0GO?p;uWb><a;jlk$&>u}XC@DQixyWap~hZe`xoUZkA+1T{X)hHr`Lk~~)2IuD_Jn^1OYTx`%9%V7R1PD4I`no&_+Bif<OO|}cz&v`}TymM;w-B<e;J*nWr-{IlfMR|qy66C3o*%W~+6;$tI)76J;{xdRig@bImC1!b6y^ZEr^-x9f{$;&HXq7-4NgA%jXeuznfTy-o*FZN3NOahR#i(fPoVn;SQ<oL$sbt<WKn+fxWYOdwo5LQOLej;#pG$5QpDx&6-Wz(-s~{23%-ZduoT1S=Gi)jVR4Cn2gt;BHl}o~=^=e6wrM_u9t<6zgc;$uY4O7|syrOisq`n1BrXB`D1AII{MlNXIgT}myMelMENpBm=&K{a`@`9hZ#cab>0$ryIIa>4YmNbh42xBGVD@9L{fHahY+^(a2Q*6*g<K;%K((x9urx&gKp=wMK2$aF=;gG+gFBlAR=8HpWr}->f_=}`IU%Dyxi~fG*fTgnwa{A=E{fh}fSCB`kL+7*|RZ?zdm1DXCh5Mx%Y+BHipLB|vznMzF&?|Wfikn1Iqmo-82DPxM!eM_o*+kR=rri-sE{lznX+*eB_N_oQKjEahXc27G$R<&F$(^>0OVsZw+=CYy=mX4r2m^i_&^5c%Lr4F~LSli-$yl4*;Sl7FvbR;K=EG6p=#sBx;tx!c%7cUsW!6j(&PXC4t>w+S%RP5ubHh)5L7@6YOiHP>d$&s+P^8S-s2QcVI{iAHvokwx={OgFu_kB;K;@i514W_gzU`HO2U-5BoBfN_X@yhUqN|Lig)MGP{b22DNeuR+{6?FuYsv%k0!-L;!R*1D+S(!tFAd(ZS|`YXoRrV*_u$k2{~>>8ka?t&T|qmGCBFkQ4O2}Qibu&pMsbMN_+q&<)u~h-{<jertO{KSD4E!toES#`A&^Nn(Dr(3s6n`Ls!F@CU_gH_)%mNk;L@rnPR4dh-5GYa-G>XOIRa$00tQWobJc;PyL2wS@thPf8%DeP6E<@%w|U|avRL~f=w1Cp2l|_v78K%C!c13T!vm~`j5_6zx5E8fhl}1iG9%Kbj5uhBlqL~;Q`ve8A0v@ZcZ+lHBeK|~uc?R~mn}vH9u+EB#fj+W<woCci%?Vz@=du19Rb7Ub$C3;)BaxPy|6Uk0@;yl!7iGHw>R&sD>yr9@irZwm?T>y*I<dm_mGS6a}ujkBq}#pr7ps%OJ*6zcRJ?5f32kfkDdS)q%f+@t;;wVgjs>SLOOmEb8z(?V$Zk44hHJe9^u(8RvoyuEieJ)TrxceQ>Z3gITy63E^OW>n8T<}u*-k20=R>Oo;g89qT2xryI?q@iO^}^&yVcg$GGhdsRevr)+^8Km}6b#U$!+KGci~nOCohsN5E!d#?*s1ao>lU+9kD!Zk4@T*QClbkC+FR)WTJe%R`fU5)fIzI2(L=(!m1_J>mQLl#0ej2WgEkD&)p@4MA^@5rycqGWUMmT0-d~xip)gm8(`bQP>;W@S3rV4TpTRJY^)8<C7yz>+H`4eaY%<GU`EO5JlF#*eMLh{|BAs`a{CAR~_vhhW?&!12=hao~+mF1XeF+1eecsY$Yn%j28xD232_?ul&>27z|A%zY1p0jIDsQwN~7Wk>LbJ@znxzRO69N`O`gWivB4MHx91!yi0~|_pp($1y(_E+gs+D|8Xs@I`(kVYp9R48t&8k+Tcm(%sm!hy^D;IFHT0wM^P{OkO|Iq<q6BY(_{%!rjq9)MO&F?q3~v5_Ik;%3LAj4n-P{Jk|&mx$+*`#GnFFN`ictYzQ;1wvx~Di?p@ni@zS~(AFK|QnM%)4v7bh~Q0IIzNX(M;3rIhB_tNc0VkkMIm*$WrKau&OjX%uZspWNIK3}<lhvaQ604Wb{@`Hy%&NKgtty>t~$fkxSP2mz0D;*UUj75Td$@5tzj@hC?*Po5ZDrnF$N7q}0bc}JtFd$YjEu$b;n&X8&F)EU&a*@VF{tsc;Hs8L;=yl$}fr_;W;ITCZE;kt8Wi|v55ULxIG^aas=lyE$$6%tbqsupGB1DDqJ__m|cxN{vGY^*Kt8tTn367PFmHspm4)3Egcqv6SvXuR9X{nddkAmri@9A&$wfJr1Yc)(xG-kh$cVW13)BX`nf+jDI9*Vrr96@}il(H?9eszPFXa^gSm2ptD>P#8pFqZ~b0o`g2yMUz%SpY~=jo|hZsY<4WiY<MeHYEtPOMf8Cq^i0eQ6pPT9%h<}6nzF@dw^z3eRL`uhmH}gXs2al`4m7^Aa_t{l~lSv@g{WXXqJMS*`}~c@zBk6_=Q33L=3*36@*SQyCLo^6TpG!asH=f+vsfUn_i%FBFC+r0URWZ7ENjPpML)%Qc4nXhgBaZ?~EBDe+$GE#E=Tb4~l@d&>vkT5+538cTr8jaw;FFPIvtjLBakuZ-e?MOkV7XMm&hDns)xZu=m780vO`$KDi$U(DS5#3_<cEu^;kIrw#TV&!Q%$q{Fm(#9#x76)UxLqTg;gbH1W$cZ=g&4JC1?MG~uHuZ<O{a%CS|fzbPuh@I^=B=kS2)vt&vF$-G#dLrW4C;>Mt6An{{Fh`=Kb!9emN@8Zv%!KaLKQXapzld9!_6cs&u7Mihvot6!$IwwzLf08m_f~UQw_AB9L9~TVg&^h16rU({!4D1rq2AeQfnbDQYmUqV?a9pUN)6(!9>G}$y^Ws_zHLc(0BX0@;Ov>@#dhOrj^uTRXvgNlnN7DS9+hi9d5Of`Ftxg{`bTM^kRgw`vVD-4&Y`h)h{J~r9UG9UTh&Ox2uuv~l%<Dr&4g#zQ*S;)1=r!8wS#huIi!KVZ)k$`hQ7j)ZZwipM24U&7TPUpEa=b<4~$$lI7bZpWb&fTCCj1!V=RW&-76t*XvTd0c;^%q18}|>_)#kx$BJP<mRc_(>Nw}pX+-B35GB+5<Ak%Yr_JkK`~LiZ>17nE3sM_7PKx;UBx8R2KNZ~9Wa{^*3ezeB%de^`QF3J&#I&BdUEo3a7*Geq;{Q0Pl7q`HY`D^RPuBix>iQ<!Khcj|EBUvxM?%>2A61VCt1iz9{?h#srCUd<8XYlz<ihet4P0DiMfw9ig+ay-gebKuUcUZF7-vak<G~|JEozNF{}1wpW<)qbsK1^=SzH{v&jCn1wp(g+1ZM}3x*FN{iXOsfu*9TJ-Z>B#SeXTtq%xe@h2x-Y_bgVidv`wYjfHRPS(3~qc`_ZB+AMkjWn#%Zi^ii5VBPvMgAzpnBN_L85#uNA|7AuCoRzy3Ce4d%LWQCZa2K;SJrqCe^Pjeu76OJ+bugVIPUOWH9S4KW@rfoy{0>p>5cEkPrcSia93w(^<k!gnZ_uu=LM0NZchO<KGbLQBzoF-3=-B0)FJ4QLa)=#a+nm>i4O4I_nxPq~2kT`qgbuZ_nCJE378B}<iJ%tm2Tt4cocPXWp_xPZ`GH#KwMQW$J0^k)eMB;$676e{kS7}P=<}w^hZ-6#K}GR4)kro9!=hex2WEaUD=m~{IAp_uH0A!E&Z?$NB1gW9HXTIuM-I3~5$bX+Mnl`ZsfhH9_Lvz&rq(*<7oR*vQ{rGav4YpsQSXWvmT-Nwam$QxgK5TfE#x1r(z(hbwsOfC7xv>TO8FS%LaCzc3h66DQf7=zTS3(Iqde^ranVvZ^VL)A9V=2|atL(rN7NS06az(xl0Q-vy^U|-3j6W`!o_W_1pp!dV<wbBe7SPA{Y(JW>o5~vK4(+f4*{}dVAj}8V=sm*wI@$9;=!h6e+q}Qs<FgNYP{!T%%4mU8fM`Iu=W<5nQ{wzYXuG1Dh54CIoxD-7LEI0IkKVx;5fl%%vpO_K^@w)ukxYXQH;Y4*mxuj4TkhdydnMUe_(-nt2^BRv;4UY4sfdiBNl-|<LIJW1MUBInsTh_FHW{uMTD`iA_w-I2k=d+|3GgY*0IQXChk|)o}7Iu&86NDGg&e-mW9$nWCgw23<tc5zpgwP@SZW(wP@m2(U;%O0HYs*4m5Wz^97fhVN7*|2-e3d+%duV0N)FhY6YLOrGDw%mmbkNwr5JQFhX%%iqlfJJrT%4uOq4||8|tw_TI<n3x2-B&1+x@Lra~0p@s1IW1AqUiY8T@bkw?jL$=5T0AjNyYlf|Cs%05CLn^R+*L3udTQmYB6z3{)ay(r^6o7x-noNK`aRdUQu`2SpQse;0vcO*(JX^MMN!lo^!^;NzXkVRHxM&K?0xc||t2|ndlH&x-qdmrZ0yKl0pL5FmYX%rD!psXht!C?_on8~%gsW2&r3}A`Zv}4lmzGWaC{x8;faf-m=_$-YiWwF=a`{$aG@jx~l?d7PLKv7t4&=fP_KDlX%M^z%u;;o>*&A3+E*T9P{R{QgZ;TXfxJ_~nWREYWU?p=9?=;Q^d4*B84A7kgaLkw&L$MrAW@n(;lEPWFgqd3^xpHu&3wg%DoMOT;1gA28xsegKW#yZ$6x1LUdA;7155Bg7|L@UP?ph0{x1<r83Kx<n?-Rx+uk?-KQrbR}K`Ogtq)-jndmfo^j@0RqPRPfxVK3d|-Kfm$#pTPARP4H4rTQCc(WYHkAif#ulUUCYc4zfKAQ7yCK@Qm`&5GNHz}BihNfA20fFgYbp|&=0J*bN5nW18q!Gd?aUZM?L?rNj9;D6Y}6ZUYQK=vJRd+`?H@@^Ia!Y1rQ>SKk~57u*^t66xMQp3nJN2&phUqyqK1Rh~iRQw9z5x>V+XFan@Ik;@%$BEsRqUDCnS^OQ>9tblvSMp<d_K&nuhAD&RNbb>H0xe};prbi--)mq2zX?&?2^L%)i;kdgyaUd=IF+mK$MNVa@Q!Z!-a-!U5^3-)CX)s>!No=3bv>}B$<nfl`sO?CCj;2BQr}YG+J#_%T=8`aERTB5?CkIA3cVJN>PPzk5tNZ@<D_0;Uj!I#i-nPGLx39Y**VMrM8KpM8fxoJ{wiC=7R0!LBgM+F7uM#N(kxV*x)??O$zuIu$i|U1-uL2DyX%WiKx^Sr^N|MY5Y9q6<qx1+u1t9rePDC{2a2VbFLe?XT3vQJtqRT2g#+Qrcg_80gM%Q)KL=vg9(C}#6;h<D$tg=*WkMDC%-i`$D&`Q)b)1xZeT?4L6$8aiQK<m@yX2g+g3D>oSpJq_6q9*0@`1#%@*kQd5Y+Jf8s=s>T|mW}V&{6)Sjk4t1xYCDZiobQ)Mba=+jD`bARo)`BIZP;(W_gp>#n=GL{Zt78^oU9002vKsWn(s2QN2M`;v?Q)mVo;Q>+3UqG~NP?#e~tgc?iBVirpI;zXZbQquFr-#XBMLOU2g<iMfh6-x0$qFz&{Ee}iiXp(*gqfCjh2aPyy==hJZ%U6D+Y-8CCAn(o)^U3v(D2JRI>*xJ^!cjz1Em{&~qp(nz&Q7tw*LD=epod@sXai3s%5)Rtllh+#oCVSKGI|jY!Moxeub|oy`B!e0FHZMbZ9r<|^F!0!mh%QpQYHyDC)}3IrnBnXw%!d`Iyp<5H?{&d>IKI*lckWYX5|VClir+T1qwxQwihZ{_~X7IVj%8|wVx|#P<+}3-F@bdgV+y4b7`^GE7wNo&SC|4zDW?2=uW^4>rfIOnD43|$t_aY5|n6p>H{9Sf2pW?{z6QI%#1iCSMlBt!NBEbT1)&35$_>?+pv)LFV6@j;*zZcS%)@t*S^UrDvc)&lL#mi3KmSW<MK2V|L7jnAKyvlM!3}Vu+|V1(7|1q8?;3P@nAYcPw*3X`UOQ?4Rz5LTTGgKRgfKtQS)2OL&qE^{iqZBfHAJ?GzpCk^v!$WyRCcsW00JE4@)tl_6ljMwkEq8`QLhrI^`|;%OiIdq~M$ua~avAi>Lmpjcxz8oET`p)soIqP{l^OyNu;K6-c-r;J+_AS)P2`xp-jIf`#a;wSe^SsXrN4cOdftO!mKu=Ksm-Lu{mQzDlH;H>^cVYrjA~P-u2J>>Mx13c8{Y$}78D8%67jz^>+<(qyZ1P2JFVz<dLP>Xj)VcTUR{DjWZE^KgNE&vIow+KvonU|w@M<N@piDGbGA<An{p$^_6`eb?5-Y861o!*ej)a#gV<%T3Z7YQav1z8p@aIRNapopXR-4<5@*z~|1z5ji}k@ws3#UB?jw1<;}6rY<^`k(8kKlAyIMtS=zfu@C2R`j~&I3BCmsie%<bL)N&lhzpz4a<&p)5)sTaPCpcpSdVZUw<v19dr~*DOO*QiBkQL@&3E~oGz|;T-G-d;$w2BwbU*6m0)^MHgM(cxZ?U#{xw0!_;qx$5BvvI!3D72dLNUR~EPzetRsYyzFS=EuZR&H5o_)jk#KC*q6MNpovmGwA2`*p*+T`e2B){sDxkN%_olYmK;~ol{+1PqZ>?*Dprc!+o;e1XVq!O{LpH}|t!Nd6agx+$_VgWMXFWik1Ns&7usVveZix~f&)lJQ-u%Bg#<e?;p&WeQCvLw8}EKUkPN*0R&a=tM<@9;c<aJ)h}!I8XqisE8yu%ZLj5@TIRKJ=o-FpjX9_sASX#tWb_k$nDIb_ZpL@p9m|`EDxC-)5K&SCl`hhCN)jk&89=p7~s|?<?2*BnORK0c;|n05A{X0g(ZuhX6J+m?|KX+5ijytoQHRru5-9|D4_Le|BwDMN#D$UeeB#l1`QWy7$BaK*vBqlmL|ghXCuYVgfmaKYKNyN1|cxZ#Sob=v3VDn{mR~$Mh`cNH7y)7<XzPk^nP8keR@+G^$^G!n`RZrDiB3K=90i8Vvj6bg}H4C^l+t#2B>P^KjSXG&Cggfw{1re1Q~YO>E!QVTst)kr7!ek!QVYvL3u1yjn=p4(FJO$b>TS08Rg}${u@Plpv-=nPoe@LK4gphCv1rRnhSzXsQnfL=vgX!V6?0XWYf3G9K-<M@dc^v6V)#w$}<3DF-J}!(bBYSc>|XW(Q1oafbpfMpVtyX#)$DhoVVvI!tN-u%K8b0Llqt&SDdAT|>r?DYmctg&w7a5H)epVOKbJcO`V@htJRX#BAuTbhS<tUY<$FB=iK^urrqs`9vZTlDBaYJ?1d2-Q*ZQS=Q#3^JM`i(tb)`OQ!R!D>OOyfdkRJdQe+9s}Dkhr_z8l1s{ci%0r1pRC|oDr<B}Wo1YiT8J}xY`ZO-}I-ld#D(O=xzfMUV&UT*AeWQ#LzAV^=R0f+T7;ie{w{e9dzvpib7TNhMjvkfN`?#+^4Xrm42OkiqO@-z#N*<f$qY%$LtAEpn^l7`S%uN5A#&zbMQKTd##yWC?O{1QIDx&#8TiGg3$K$Z6Je@k1=S#Zs_o@5-cBL<)v%BQFU#l~3|JSME_@-&IS2?BhrO>79Ug=ZQ-T;E3vqv0kJe!FQ1%p?XUfY?y<D8VvSnGUtSwHr-bdT{PMlx?t8ip*aBMXyA$+8&}aR`v0L?n=g$iXy?@?d`Q0VR(R41CeuJA_Z6?oPJkthk@zyG^?r+fZJxzvvm)%)d~5-r31_1uS@480-aEJeB0akP!sdv(QlAaraRMI{7{uK(h`pGUk1c%P`VVX1?VrzWT>0`vG50_a1N|V4B=`@-nsC`z};Oq>us)6c1ZHol8K$PVuicJY^BP<P(vGDsi@YcrkTc-_P4FXnP7Z8X^D$AT`Ia*ku|Y^A0lj4nsFQprvvbuE_W~m!&LM=X(+lL!{9g3Y`2A3hF_+o-N;%Q4SpVN;b&hzC2f$$6H~Fwtud*Ua@2y<2%>9!P%7C6^vDHsjpz1=2gi_q-!wKOj=+7T936N$A@*N?<aG5to^ZSLk#U%jAvE^F~#Veq03E;r#a?1{WUA{@5^1G)A1I3-7-ukg7FCSdm3$%S>s-#ZNR~jS#D3b8RD;5d=nM;F-XXRBPyT|r#59qdX&%pC36Shv4#QP<_&z$K7{V%3LvmIomq54-)o7Qa)xCuJlvy}q~lE@&cBHw#o{1EvO+gT73UMw0ypdnp0?*<nowNW62j!#9$i4@EL+E0t~Ov7(4uU1f<)o#xA0Gyj5{|_Y}BVk9!W(lHI+e*2CI9|Ei9Vy3&;W|XRL9r=WNmm&p*X+b5afXEr2$H>UgmHo?)5a4a6nclzXRgyB|}bXB!fFXwqCI@!)3T*D|q&3Ngc?+Ta9PWu|Z&rUSc;MUB<=L@*Kus>cw^?=T>RqSUej;Z+!9=XqKQ8&l<%$fN)>JgqPV1(~U~6i#5a#rWvois>f9*7=4ncDj+dwh1LM29P~A7~V9*0%y%n#-x51p}?y(Hzr9IonmP{56l;o?VWCg8U%Npq*vABM^&GoTS>wKf@-t~$}_Wb`D-z!<n>X@p)7hQ0R;1OC4<!W*oim|JO38V)7rQY_#VtmwA$}IGylS+w&{(9K1LHzc0kQBKl>=B(kGebj$`CSG#m1wRd0G*q>;a;e3>o~Se*D$eDWnHW=%v;F!@T_<dBgkNn>J?!p6siKah~Gm}@pw@<D*6inMaAxN&w>V7Y`2baW%%wP?}oCX5A!1l=jm#j~=l$C8KoT2fg0%8g@QEcH@>-uQ=i6oT%-My(6SV!9^RtCL|gM=l=cTEdaq+s`g*&pM`4?WgN!PKL>{j5|`&sEz}Iugu!$_TBd1Zp_S=(;{Z%08ILDbS^p)rHtY!+i`ibDpkj+(lv8-etHi$ciPe5Xg{H7Ea_HopU7gJ4>j2IpgS5CO~M;(k_Ft9%1s8SwWw*l2E~DR!_rnyko%n%G`9YBuOwO*8$23cHV4>|{<Yb%Jm)iBR}I*lXi+aIX3G!;EojAxsw2#3g;@cNTe}FVLVYx@*%aPWae#dLv^#>>=rkuLYNvXqsD|#252<#-1uk>zXK8(@O{Vy|d46&zgax#QI6E~7(gzD-nexrXe4I4p?`cV)VFJiQ`c}yN#)4#$<b-tt=2~3vrrbk;JJ6v3Hcc;fb^BFtA=2(Bft?`~(Y_A}7FXswJbCpjm`@cukRBlcZw6Tq2qPUMSOM=XE`ddEMQWRzQDR!G;7lVzi*$!Toym|{fKORgR^`zKFeAOU0QOntLQXWU*)#yL_71=TPn{@)dGlv|@KMoVqznKwVu1@XYkf^98^yT*ABDvmK#k|uRUL0``>2;HzYaRdd?;z)70H@CVV`fJz7_G8!3>mR7=o_7huuGii=V4<NQe*7!P3^~)wpnqj`>MC#uE_1A6{PyJ~CkHd^ssiDT>eS-P%t7%xhUc%q+EhHDi9zmD6>Rhcd_zgsJv9#|<9ZKE2<f_Wj=k9C6xFd(SKKQu+ci>F6l}b*^_?myn2LJxzsB?jLLb0P@p=?AKzN1Cj^^FvjVSbkoCKsa3c7-X7fNLoHOsz;X`RMF;Q~Lx~e=Z!&+T2kNp0=QXJhp`5+%G$LU>nCewe5&j}U$p)GPL6^sGr<x|&A9bW_{KLJM3Jb$ob%=U9t?YX3riH|w*#jbtt}hC*X}MN`<;nZ`1qce_rlys%a33fpN>HDVJ(XDJp2)+MB4`#J@FtIT`$bs6Y`qvjF&JL$_W8nkU3l&dLLhL6I{7#QS}#tbivc;3tj-dc%zF83H=lFXpUho8Z<6L!1$^zS92q|_Q9QW-g#cJ^G{0<oACtMqz3`61e;B0q9i`~`M>c<>rWUGkDTnYRwi8+igXExSMTj`gxRw*Wu`&XcJryRKL3W3#F2!z;l}q2Kc&ga&(?Dt{hR)dbDF26fKQ?!@dM1=3#>op2MbuNC6t6ZcHHmqeq(L_Umy!@{Xp0<_4zVa;dRBPTMi#Ye8#(VXgCI9~<M*h@2Z&>!nKv(h(?0TPl6u7RwrkksI7|dudHwA*rS6v{Kt21srw&B@pRXDHyI*<!z>hM2AA5XtXk5kKY<@=xRY{j$i!I&w51nPA3*+D4S-s;*vxz;_3+ItaAK(4<zP1djvV3ot>oPR*s{o`udaltFIRSckDtHMed~tZ+vtrbcFB+i;1kt9|OjA611Sn8DVy?PN&dyy{CL{0Zt=SLl&bc6{X=QuugVr+S6u%g`$vcn)U+#|~543fg--QGFE)f2X3|Z5FkjeVJ?G~J=V=1%;{X%E_M@!{?;}@;M`zg>OFfSE@J~W~!DJ6BJ{eo=Uw&$w9=jCLem7Qh!%NS_n;Z@^ooY^ARI_s;SC^3At?ED=ApmZ-aJFaYIc$K8*-V)P0;z}Fo+y+eJUMI*yyFvYaYfhclw7Ba7W_t*amFKxt#I-K!5tP6J8rF=BK-r35^md~V_|HR#cIOPPJ~HbX+nbq2&i`}9)KeCsmG})7$CbEVkNSeZ1uDNFza_jZ-yqA*s-$Bg3#61p<qAydg`w{mL4O)T=t~|y%|g-f1wuz{GPuBAE(w+si<(6X0+B;mu(aNYqUW&1L~l^|UNVa}Jl{+AnrX`M-nvnv(~Fs2trwV<)Jj@n29dhsFeH39kdct~KjC|yM>;PeFfRzna74xLt~jTP6#f9l!<{A+5Wcuercq~0?;yss5O(2G$BEkAqA%A<1Lb8Ou~aS`hX;+0?FfriW?Asx0HJ`?4adpdl6D0yAf#i@ODpMM%+~T&5nh@^zPm}a#fZVZZ8%93%d6EiSp6dCjp{~tPw)s<2wbk;i}Zrj`_T|@DVTX)`$EW(sO|n^8d!H{n^~n~m<qh9Wl}?TO%EEjwr>Ad7BSp<6V|PMXa@con8k@<=?a;_vL)qkyX#`Fw3B{w#nk?l;GoemX88Y(h^q={od%Ux82J!PB%(byi;rTXIm6IQW<9|-IWmh$z-|c@l7@T#@S9j)pgxQ=_`hfuD0pyC22O6&Ke6RHNfK^suamugR*bU>{T1w|vl!t9pf^~LLzyKz%EwUcCXM0q-vx&LHZ*{*<GbCO%>i#Q2Cd|m_|Ai2aw3Z=(c*6&tp|AB`_3w1{BBOHwMl1+yQIVXY0x>m3G4pT^p16wF#r~fJRlH()+3s<=>wUB`}i%1EkOkln=DuPZS@VU6st>uC~q%`O;dJgya#o~LI)9n71OcKrnFSgLR^`$V>g0Y+RiC2qRJ0t#usqfgSj`V@`}#XFcZz{nV0(#VfD|ytfDQ{5<D0&@U@&M;B@+=jAeE&+2Cr+ghjD)C4Y{D)!(Y*qXdh(iZQISakRTxRwT!G;3U_3E~iEUB8CNwHOV~1Zj<Kvm&kG*zu8EPizZEoY<Mj)-3}f?;yfKDnvejkR0@vz+B-h(XO`uU^YM`8qrxE};;KabS8PrUrmriO0~LW-9!i4vubU3aBY;q)D2qJO;#UuD?dH^)G)0ro*>Hd}8UKag_WpfBjdh$i=q6l6IS&0%RZ_IO5MYwr+-54iafq7G0=f;@c5|WvRVAcV4pweN5rJk?QonnPAVPGDK?c2?jneCN;T}Pt&jqe~z~f~c&W&!!RRc|>)U}}@!oyw3Xf@%fnNU!15hIlf4(nciVx08~P~+1ldjKQX!|is%FjhRsv5|-vN(r3T%(-Mh&zNLMWri3gnRWf8l#g~`9Y=x#D)5->r0wj{nQF*hm5XZljtHI_ZdFuZso@Lb2c(9hy@mmlHsp)u1Z^l5H^s7Hhdvv|;v?i6rGFT(eQ$5lVU=o^GgmuckWyJgSqTwOUL4Yp1AU!TC+Eo-+ed~6?MWV|?ShR9gPHOA>ymWvdxevH`r)AGUIf>me-0SXEx5tZO6ZV3QX(l#xt&26O{cJ>o6nNAA4&JM_sS#Gc$R@gRq?6J*mT@-pk#Mwjz$}#%V2s)E*;~axq^ax%#Gt!`wp!<Sec840sR^+!fA#o+E%CQqDME1?KU_wuSOnQvS@XpM8g}rtVvAt(@^Eur3n?bq8*T*>CN&X2VIodG#uwvRkL;Z&tSY`C&(XHL)nYNS}PB_0PF^(<E)_sV{VKceohd!1t8vTTL)+_d&b)w`_{hOnW}8u|Ek2Y=l~~&%bWRU{;mfdcODC7zw5X+LfBsS*@S8a^})zIR4p(Hrfc2o;t!-7{G7MPDcXyB@2<T5xSIPjuQ^cAlUD0}&@FL1rJU6;nR{tmKxicn;wt_GhpVbp;SjSJK(x&L1-|U*<YB+z@3PRCWQc+9>NPJ2QXV|DN^P0_5ba{8&qR9^I&(dTX$o_f_B+iL*Aa!OX5RULQWmAl85X>1h9DYuMXJp9l|v3>sZPg|7_H|6#AG=M_{A9rxE1~%5DDs$Q~=C?NVMYKywGik5}JSnZV{0mHEXC~pgS8(Y6YeReneOj@S&il%4M<89T<=b@&2q%P6uo-0ouY$B0vypiaG#55dgql^U_oP`YTvC2%s8dgu?UU1MyZ^`rvPH1FS7+C9l=UE%7p6J~GLaQc9V&tB`t5HUIz=06g;n3<5F&8TM7b^Y!0XXZ`l9?|p#;@;ubRBrr=_axJOL>iNH#uH5dzpkMElpX+t@=kM;Nf+!G0=HXnM_RIN@Uu!Nt=ehcrAsIyKKn1}C73#yN4{flD47>QEnD&3HZ{3}p*>#uIJ3=x;pbAVP^MpEA#bYd=Vb{iX?v1Suze4w&Vf3lb2v|UMu1s@Xs{0m)`<$;jZ*Nt39WRtHoSah$&BTOcOy*stYx8sNJ9n@Da_V~|+>YXSLLdr@&UMke9%jYvUiTk6v+}>UTUYf`5j+`RzE|D<dtYY1dOB7ufs`~dit%u=O!ELSiamG7yWRch-w<DQpOv}ebm|Ckf7IskOqk#a`Q>50-#el|eCK=>E6q$$7?36ex|B1?7<Z?tZC$q9Z10=4`(|}j*CXAY396el9n3TFxl%3KxJ{k9r{d;&{Z4chVTerZ7xrtwa`9y^=l!mo^L%#hl(+KzEiJp}FR{&4aZ&Eanw8Pt{hxc?j{Ev6sQ;xxo{B5ed?-8@#jxivvEO^Y&E37R_32(HkvdFHv*MZnQ5y~DV&TD5K$<M;NNBJOtMGs*loI`mxA#_EJ2%|a@7B-A4(&*!3+`R()BzTBunE`(lW5yGl~r*<TB*dL1k*Qj-&s2~chlQC|8)1d&SeG_Ax-Deo4@xeR4rW;w=M6ROVj$Y@jKI*<aX@N=_A450V1+7X_%+4K5F8VQE+ro-?pjLQToeaE@7kbY&5Uk>(1MU&^PtDL!_*z@2HLE>W2=WyZ&GcQy+@YgaSgx^B%&*Ic)m8ALFvP+E1|rw!nBSp?=GI*vbAEtTe>Bq4}wfN8*YQ0p!n^_#qi4P4!Bw@u>@&$TU|bv|&zkAMBE08&4LxKELld^<AX>Bt&t+Bw!lOCE<B>&Tn4_hzQBA=PVYO5N6|<kl?W>yRN#WcTT#JsQBM}Ul&;>UnSMSI24-+#-%fLv21Xj)oREut%gt2O3MI^iPaj#TB`$O*-DFqsyHQUwY5x_>o2VBG=CYh9VK8U(lzrx`Sm`Cs9W;^Q5MAtIwrd6zt`RS&~*t0h7M9lh$(|eE3xpveMN>Za_R;kc}4|o6CLS@M->t`84HBTr`hp)+xm~)noE^OBU6QS%uc5~mrLpelYPB6-<><TpZz^Vuv+S}xHwq$q0qfx@;Pi*=dAvjuhE?c7^AEId&#fl7u9{YHCKc|b4|Sa>tWd6**&L-><+QjbUna;QyKQxVjk92#qr~3$JmPO)-iU!BN1&(Ky4%_%;t(<adBRSRbP6dJGv%2st4u*n(Vq@pR2EzNmXCf-S()w`TjNC@8c+05M8{Z$y@;xs!YS$Kp`PHS*MJ~V8j~9AVHiWMj%E`rwYS#;S_=B$zVi)N;6?x7Dz@oDFc{@po4~?W!VD;gp@(V(H=Y~vJF$_OAQ((s)7n4XaE8VDw7Zctc+qg*ksv;$}*L+<-i2OVR?959+t@A^SQ`26g(mjKsrPM08ywQ5&-35lTo<HG87&n5MYfcXwr&su+UO~c0qx%VR9(h$Urz61%OcrgrWkC9!el4ipWDm`Phej#Z_OWI^(N6pUdwObXNl$-o6S~)oEf_pReiLmzVGwkP!98bUYS^3w18)kBi42&ijKRf~oJjb$_k+m|atUMs2DB!|l*OVv9THdv^EkylQXi0j5E6{@Ca8^LMV2HJLZlp~!sy^DnFO#?4pXnaX6arWe0FUfo=O^{qDdMO|u>@oae)<aYh%ZmR5ys}zTGZCu?|$?G@P#=5*uleba^U2Qe6blrTsU6r_hnaStD#*-eDkB^UykB{o3`oRCywy=dMlYfD?_uH|*=Dm&T?%Qf8Z89v3gg_e!BrFv2bSm&jLr7)=>s5K-F8tyfFK~3hn9RMni|W3=>5$aRhR<m=beC59w9;x;GvGomb~Lg8;lb}-z-ZL3HMi%hd)P&@@qF5ajQ;ZALQ$K2`&4l+`d5Z+{@c4Z$smHUft_n&Lt)`)u4i8A)b*5IJ6$(CoTD(#=bGSc?w!POHI|!fa%n;y39Qqut|7bU<&e_lS+Hxd5>D4Wr*p^n-iZ6o-ujePcRBf$^?CQxn^zsWrn+8j{pI)X%}SH`sr$O7t|sm?I=}b)?q6NDI_7@Po{LYv_2IAj;=eO{x?Iio-_JyJtjU_}yes`yf2-LP-)ZW@XM9IwUu|4mb?0VvPd#7x9lqvoYz%5G4a-4;j|Y6$AmgF6t9+>2%11=wwhu~1rDc3H)RC4E5-5-W1q&=XQ=C$A+r;9EfVn)G1;dE++D;$cvO?E~gYjk;1q6_$uL&9K!NtSPvP76nGZErP)nG18zJy7`w4Cw=5z2-pLP4BFa7#f=gfbdj5cSC}uNDy|C@KWPBCI-0LLf>xgwb#uLuHsuCIz}W9?MBr-R4qML*v2PFtVDlx$YEUhlO9PMZ&SX@3J+UUFKuQ=C|ndB_eaSYyNxNFSp$}Xy(6M*VRhz=Bm2?w+`+cW_PNpr*|`Fg@of(tP-nH+DOFd1ko}o5D}+S2nHpD0i{BfEUSU3Dq)ByVQ7G%S(d4pI1I2NN*<I-X2tixvQBNpLd9y9sUkU9)=1^R%D8Aqa>`IDSxeF=dU~*6jZi8N5SszP5M6;#QDyW15dzUw1cL%7sA@GRJuslCVpJY1&4@<Hij~nujVf6c(NIwckqQ8%wJZ%&2Bn2;oH`&*9T6iP5F;8|NJWG~(om5gL@FaBY@MV$akLSR)(SX9jEEX#<bec0jbf-&k<Q2|Gywnt)1m+<Bn^p!5|JoLA+>tMBn#0;k>(}Ik^&hAjY0~*j0g+>Bm@K?2<x)QrCso92~k9iT3I)p3i4JAe@Iy!_Og_Vd!=s^3|<_E%>ao6imRBa>8F18zFC!!&AN$$h9R~qw6@140&+JXdbr+(;mnN*Z+|~Vti@J|nN_Q0H<-zZ0~YMCU%KW>!?9KqDI~;dZg{#4O%$-}>S#j>$c32M{&tuLSgALdsDwVwfCfDX36=-aS9<(&GdXZUvqI(%P}{06SO>2hjiKrlbQG;Us}K|FENNB)6CuX}$bE=mb7l@>rpHcrwYM!E2zW@c=uG~b8fg&BB|gqbbp><twP8rZ5V9QmBbWUy$jlHP==l=luGdfOK$LxGv;hG9{0%IB8fU|=N^8KTQUM0gTm-1(%*wE(9DSCh<=zuyF7nl?-FO5749FO6AnATh5)j^S#=4dcZf`JX$EBLlX&G4Fdt)Ug5Atm3M=a=jTq)*_mSerF7(F(YP#Pxn+AP5IpK@vudNLoFv(d&P;caj)(b$0h))$OUz-YoONX%#qEcriE@<^5l?IixU4?wypKy1fxRt}iW)CUl76$pBTp$cH&bH8r)z1ud7-9Ys*dnl8AiQ8--1KYZ>bB<r!oUSm3UPL<DACaLaF+U!+cIPChZnXPhwB43;2;6abWzG?m?K^?C^+AH&G6fmLa#UIsh&jGAL5|Qy37$Gmu~}oGr@>aM7T*~4O`^f%E+GAS>!)=W>LpYv=W))IO8PXpe*JP^ed|+QOL^-ZCQN$6411cK_wL1{F`8;%!?w1Uhpe@|^{V;792jq*Sk;W{R#ib8pM;fuV=yU>d$$TL^p9kKdn>kv{_jDvO6t=62P*7;@^<AjOGq?+8&c2{XVL!BSO}(d32AFhfmN|i9dN_u9rDZVy_fxY#ldDFKcj|^wMTB*9hiFdmr~`ia92{4j$^zJxE>m7i*)ipL9#wb_+R5VI3-LMQce8X4Cbs8KT9s9XkoN9CerjihgB!{v?#ocvkBQ5pJHUE!3(IS_F9slV3`=-iwD=XIz&aiMKGj*M><yW2RAmjRmhcc=Rx_%E<g65Le#hX>ONXOxA3nQZ-(fV%IY0DP4mD)xItu7K^`t%!QDam!yk%%C{-n?990N0yG~yPlak<404DS50a6SPw|xJO<=JcYnO~FfZvgy>XYhx*bh5k57pvtLfdlf`6$6NwoodV&gZsZiHCLffk4%~DE42&^QjYv?>gt&B-+EMQ9lhSv`d3a8e4gABhDs#UZ9}t1yhzP+S3TMdz*1guX9<W5Sw=00BCs39R#n2?7)S@m%ohc58&Vpoe+I~$%B+Gz-c)2FcZqB8ymQT~+#m0<c6}U<otI)EMTzCw!%F%xC`4EpcV&FZW_UJv#|)afT5C6-+v7gV+ZWUkb_aEZ7cQ9Sd4~TKJ)bqVw@wquck0W4f^02shpwwORrHT6jXGI&12||=NdSXBl34z@45Z->UxK)-drW~Dw>X?4mj{C-AZh~`1@^41BNNa7gX&waalhutft@SAJ8TDVI@C{EAGQ81?noj|ZMDZq_rbBzOssUeE2k5Sm+vWob>}{Y(vh8JJp1@MViw#w|5)GF-}DvcD-4vPlB}`Frd!|Ajnmr3oQiTk1{nAm<FFWpY?g-AJqQ}$ukH;jKx$=~`{jzl$0a_d6qD5GvaVMwGJLY~B0<f}0b$(gdl+AElAYt2v($$NG%5GUZVDE2w(=|`ne;5?*LkS{r)#VC8HU~A{=bdq#+tuHC~pfL`*(z?`|2#RF?y=zkw^yoCiI&IUy}^Fqrnj>sBumLBB>3*voXynYWg74frZR)-`(ymDbC$ivhb}NRk(@pRPfR|AZUG^BNAA6U<|+KX_+w6HyKvWCw2y*buBO4Ht7nT=}TkjWUY;vS`jO(KFQOFWCvaX@t+*S*R}|i!2`}CzywPA=Nm(m|7CK2U4$h~x35FJo`||}_B$!W7@98!K|jM6CV(PqYis8DeXtfA!1^~!0q{lml*YsZKW;E9f~rK@K>r(s;+QV&^&MQNcxG_lJ$qCzT?!yp|L0em{naHg^Lw<=Z8KPaX3`tFnhM<l92ZP_dR##6n_X`v5`rFyu1mQ^c?Gz=OTrgfN)IJ5*@H1OKxVFf-5g5#LSK(H6tGRHhzx|Mzye&iAGk5#lT{VhIi;CY=kIw<XV?ZqxnX6R^elG@(JT(XXbMRr-eN8jY%0v#73D;PpdP33j^jfh{{x?}9QPr7h%lzW2|1~5EAyY9jNQMk7netspEuB}K4-YL9!3R_8*qDc33ZIA05s`0XUWnix?3fz0Pss1EeSL>rVw9e48xbBw1i}gounUq(|MRcL+thbE9>fM?r4+{ClCdK0*ffppxKMySx4ufF^3<r;1OE4k49ss7O7<5*O-z!@WAF2-R9&HnD>=#FYyK<ffyb!{@I2s%hR?N*QFr98iu*zGssQu{!w7fG~PUl<6oi{8!pTd5XM*zrrrP}YI6WoJ2g&B<iMgM8#Jp%ScK6hbcN!=D6!<4totP1VW3w-2n~25gX|!HF^JG{hmr(FK#C}$#xP$(p-Yh3TBn+cKQp{$@K$J9Aqb4>rUX%bIOFA_G16HrF1f^y8TnwF7ZwnFy9KPxaQ0jYIFzeNNf-lnmnCDMc+B20BTjK`mbO;_;PV&TnPmzA(o<)8lDLU?gy>Yy=sx)m8rVd5xAp(!PPA$>+7(i61#C<fViz*f3_YNg=w0AM_d%<4bvKD2)N(PAKBLdon)z}{0sR@Ymas_UPp=-ITuhM4Ue67;LnMo9e(V?HiWM)+<{iWnb2E?<w08#m#LlgFaf`HaPR&<wlY|^?lEkDZ&>NMyD5p6<aZ<9Zw@`}dA6WT`(XSHZIB^$Bgws-|nn#^n!YT|P*lm)RS{r$o&L9@0sUV%$I#xSv>!%Qc8}Ph4!8NkRRy1`b(FTnmb_Ee}A3M2f37imwziNXPWk)@id|r}n@KhA-;G6_0sa$9BPOj6ioJcdQnsJ&FM$|zpGtZWl`mahbiuI+>;9X<2op%s?(<8-z3Sv=H<MU`udA`Kx!KvC{h=g>7HL?^PE@jGY&M4Y;M#>C`2a2Wp&0?1GoeF)zp}MSLe?$zDxA0x&&1(UmPV)n$IEZ2PcR{tB?-q0?s+px}8?p9j__JuKvwCD-<3QRiGX-d{l-lqu70vRpf+SW0q6ST)KoXP_9ugz73$d|gP8?N}?iuPOt&fVdxUZXzeul6w*%I7pK0+}h2!tD<<6^k{e#%KkaFxdDzY98&&_qR*qZBq;OL#33QA@<8vMi?5kd7@4f|UzSrRn)o5ucv=ahWvKNR$~`iTg5l1_wb3Vhe@IlwiCsZvXG7L92ppIk(-bKB!FUQ<eUd8M)S+7rohZDyQ440J7xSSQ5XxUXErvC=JA_c2>tc1fz3_pTM@A5k}<6rCaxLD@h!}8;S#}cSeij@i*RH(ID88Wm2v_1g-4cPvD;pwLKI7BiY571G)0&+#XTm{d#cZZ;uF@T3G#ybN~***3grizPo=@@4`<u(H!Ci7@eEt)C5c=2DMqYjJRtKE#?}!_*Rz}x3-+M*ZOXtG#RXex)kzC$vWcs*TQseaGV(3Ih>+hH)<ww3M}r1E-xz^V_h#?^bYqVz1wpER2?Mb+d*w9n9*{A4;D;kI1W(gC~F+h*nAi;P(6GPKjU_x%_HN*nHOyquhpAGfx+%@{o<uPsAC=;G#>`oW-TMm*<v2nDkNFOJd#2W3mr*xvbJMjTVg<bys*Tppn^GDdraZCf4A$V4;&JhR!})N0ca9Jg8sBM^wM^exZ)BykVt?*WuSuW{SUs+1UHTM<xXU#hQ00b4Y%eb)|N(Uc+;?C(_xYoj_`@Pa>|Q2_N4skwXq;|5ETHR&;AEv|Jmi-RkK!fHO*x6FChmAB^oX1m1I?rLRxH0C(2+j^N{skGWS@`rax{ONof0rYsQ64N;#g^vH-C+)rGr&o|=N_sji6|9dGCD#3I-c*>_aTNA3+skH~!lym911?gE;b57U~|ymE~2iY^Q_H?dH0Qk=akNVgH`I?elhn#hMm89&5D+m#r`MA;hfOqJDF#Kwj~V0{>$Z}nZOYFKxqrBz*!O^sgCaZYR8@N60l>ZdB#ns86A4nVr2QEC3rHQlTsd?i$5oy>@gDd`|2IHq}f^61J^kpC8p&TgX4A_AY7but2vjUKR>G!hplvI`+BlG6&X$~p4n63ZioJE#^)Sx7f4>X&sD(&r3k7w^isF#<i~fAA*ogopThHLqH*ur7uA3asW*c$WpsWFpGXs2P*jP*j)8Jlnf99KaxrU`@Y6!v+5daGs&7b84?glPOE2C;5msxzg)q2IB<%SKi<hv;69Y`+`t$+-P((T56*=cr)SEL}ra;rLIOR>x%dBnU=HsG3CaI5ZkA0M%jNjJ1Ti;ZDO9VHTRAz$?c1r@7ZwzYyY(AJQI!Z8T@AYB<ziL3h3xad7Oo&cDj47w+q=rHf|ZJkw7LmfsVRweo@2;AI)VRLSWtn6wHF(U&Wh4LVlnlQ7bur4$r6lEA?iKQWGUD79Y_`KDmGwbG$k$$R-l9>%qgFC)ES;CFmu{2`tNBN8(WjFPb;n*3bE_avPZ&qj1qI2^*q`JD44k;%*|%AubpMZz2nvinGusxX}&a%3BtSpO-mB3$C#%N5syPbZ6!%sL(C$qZLpHlpC7bjJu^-p9F-DmS^wq2N}_68z1tSy@4Cm2F&K$X_7GJ&zn0nCVDD?pN&D0MOv_gSfOD~#t##yTCSe=kT6j*&pGq@=q*)0Bh1w0;<t50`3wh9^G1SGUf3;)l%|MMR@IAOHuWu@xP*~lXHaO9fs*!Na4^cI25t*ZhU15H#cyWy<AnbquZISied!OGJ%iPm?s@9m@k@@SmR(Sg^@Ib_U%OoPh;_w<n^@op?Lhq1NSRTTnu!U`lpY@1d+%wc+_Hy>3&~ZeEOOR~H2wJD4Z2<kwCXZIrMCd!SCnHcI4duojR>^=6&P@AX>iG6DYF$!w5rx=Gom4H&_@{%dMcV*QON$4Y0noOgj@a<LrC+BnoI-cEg0)Do^1t^1#u=~pdLZN-Q9Y=Km4|^7?eKj)-LZ<DQnmQ_(XbzNY<40In^BmjK!by-^I)dCkVS?=l~mPdOf}?WlM23wkQ73z!ayq<b)5`Ar*uq_^z5sBnm@YvHhdLl4PuvI*_&k0HGQS%8^(An=C985@>Q@5sHx#$<N4`5{=>8)R$if$alk&7tPfK;GE3L2aXd4++gtee~^QaI$Qm4fU+~8t;Be{mF^5>xm(=wTlPaJNTqCjN7{9<Q3b@{ey)rAS-P?4@(~|!-i4hH<D^ilh((=dI0;FBZMYf@k#yHU?|U)3T9JU_i~14JWbX`4UB>ZE=(yDg1(~-<|L7TO&J%DI>J~K6Q3STQBh=^v_q058>iFYlWZRgfm{Nni`jN4@pXKN!ub?|3vDhKLg<3+JC86}fQr^X6#12)Gr6SxmQ)&BOQ-$TV;BI;e(Kk|Hxx0UOy&<^ug|&;ps^l`rxtqYkm@}E%Cn7j$x*L;ZN-wx@AVx-Tw|A+0>#-svw7NpTuh)_U;SirgI8(fh92H7#Q$>1HpS(0gy^6VQ;eme3Vs|JX*1nGX2Z7Kj3WF~^?}^|cx40qLLcReUSw7a&#NJz;?i4L`Dwt?qLlGT&l7SiK5tBGMT!$tmA<2@aI~lwWL3<XXC?cl*Lo-SI4;WdLCn0Zx%Qoy9Nt7|YI@8a-N^?N!_rU}Oq(ek?%*=4k@n@3v5zyLh6e-+LL_8H>)pvWLOtmGwixgJ!kHbkxtr2F*=D5owYc}DwANDgFt&36pSejJY#FE>id`JFi%+3-<b8bv{DDp(J1Svi7b=@G;MqS^Kg_p*Q4tD?8sR|{3ioYlS9YxWh!)_Xd{E}4jW^;xNsxy*zKQ=^vw6ZVPU&>5nF3mzu<WnoU-Cc)`0om_?f@~KtuL*_W#4{v@qggrK59gdeR#Jr2?qTW8VxwYq8Pwg;`6EF(mx&R@uBjBE+GiTV_mw!U0AB|ECFst|IqIsP*B#KUzjlmu@FPW2V#Y%dN4MKH($-*5iIo@Ea363E(tiHvboWs|luw7!6G{_#MWMp28iM~Di$z(!OfUm30KmN{=w5_M7-U^&zXI9fV=i$-jCA>>2EI~qT8a<=kVMm{kc#U$qME8&dUYeEI<i<51wDbnisGCVQr2T#6z2h*Q>SS56U(R%3Aot7(TN7Ya8y@<R%Q#j2b!j4QVXQC^E%AnkQ=FO?i|I?V{SH%t=fJPak-^VN6jS~(&c`mr4IP`z-_wp$+bKA`b?o~4?3cl@7)v{u5Dj1Y_a$x^%l;JG~ADlaIeDI_^oi9009gPy6p_wo5-LQS@at$-sYIPC4~WQ*cN-!?B5ppuTn76Ema1c^9j$-=JM@oV`#fsKIMgK-WvEIDI$d*V&X4nP;{LUo*vK4WnZ?7y}19uD~^BI;3yG+j9j*pGvDR!Pb-ist9#YIfNFA4OlaiJ$2_(owy@3xz$|Um9(s%(NyM0P7Ei;l3}J%evS7neHKSc8*h>KOFE3BUHVz^UW)tu=)ksZ_@@Et(L{+Z*T-H4BM6W<RbtjcbaH?ifMK2Ra{(dVans9u+MGPxM&$=x^FC>w<nJ=LC(CiL4g|?3D9z%$-M%H2phf$`C!f?9Zgquyrfs7QRflmemy?DxeCA>UrJ+?#s3lhs3t6ARLkIine$44VA1&q@HRp5-q4+dy3Kx9$N@nAssxaMX`p!0_1#m6)TsydFD{#_8#`pJ1(abV>Wx`oKU?~k9zf89oROw;C_^YsFzJ`btik=!R(?<(>G9F4``U{0yS>qXcW;*%oTUS$5;S$U<>3CQ>o!j5K#QW8_&$oj*Lb<1*$v*mUWslHGoAR<&Mb8XJ9I6(_yn{yTkhsJCFQij%R=pQvSY8NqdYxv@%cF!b^iTP<$b0Nky1oq+5xZ_(F$H5s5N#%1Q$w?1Sa`6sQ{E?yeYL~f!Pyr!3TF5@mMGiu@_Fy5vk|L}~)H}Do*w(1f`AMh7U<{C1ejia(8z4%!ojXe}y~Bz`bn2mrY&hE+C7VhxB~D|By)E#I(`gHk_xC@G_-+u9Wl4{ou;jOMs@`F!C+8riPaHk>N7c4d!T(N>dn_yhhEu{_%|m(M!uGLZ>VFEVQZWwz7AA&x)uanDV-3IP{cC%`$f2ba6^w18OP;4flJ3J!Gkjx`U<)+1qzUONmsY6Hj1hF98VcGR%`9)33X=$kB;MvPQr!Aylm%?&s7#)iRV8;SkEnNDWPJCFCI@YoH4oT5HQ!P&kn3&iLp%htLJ3Vg^`RG?IUMY`8fAq5?LB+bf>ztb^*;gVW_TOZLqyn9!BEz{HQ1yFGTW6%gfg+8X#HtQ`saBtX>&2m0;90DJx|pErN6Z3%X^>*s3e5BI224M%rPy<eDMNlg|)n{^X@&HACa$D3|h`C<Cu74=+L%*`l=zDKk%d*p3~bnn#KCh7I@<bI`6m^r2O&*<tOM0rFk2jQ^;Eo-O}VPmUD<a^0V-NM{p1MGz*Z7KMo2tD()c*A+%+f4}S^3-ux2&jvY^l(V?fK4ml&YyRjoo6!2PGfH9=nD-L4yDXE;W0CylG8g0;^yhzs&nEmFOKm&!S@!&Qf4hwl)d(m<pwy~3OCAPmBltvUC$*}(L|Id`EcEPf#?VmnfimH>wzCcesj2vYC=r(${^Ys)EjThp@aq_|!3=NuG4PEw|j<$}X<a)^}60=vS8{T5!n5?j0#n3xxnRC@}hE_H80y@MzHf!oI1PLm3Fx+vrvUH&x4vCN)$~WdWCMYE!<_shKfl5@#FpcpV1cd{Xp@Dj%P0#Bh+6ax^ZQupn{E7gY=Orc-u$+q|F>PxtJZjg<`OIqj%8%&vQ&cN(*v!d<cF4sW%hQ})AH|g7wu2<<{}sD%vyvW=F}W7wlCyFegAmRt9q?s407*aI1hTsq3NSshVF!q;XdP^t<cOx*5X^Gb+8qrWH!pJ`wQwuQvk|JHKY(8F5dS~E5CR&gF@k_amtEE%IG0e#0;7a(u*@8_J3E5177eMc04Gm@NZqJ>i^vuc=&P@|{>Tn+Y=CYB);4bOq}EA+JMpR^HEf$0?%R|Gq2{xX-)5!uFv%l_@RL9Gky(ao4!3sHHRkj3XNXW6$w8=X5GUwCKAUg3kD4M{XR5Cjy{lII1dF;Qq2<{_&=Lh&(~J8LDmkHyy1jZili7a4rMG%yw>=#p8k}~O10q=Bs1kG!G8ZQ}HF-5eDJ*d}-F(l*I+ffux#HcZ^RuAK)=bGvsS{_U#+DIA0?WB@Owwb84@+bnu0U268r8;YvueN)ehv}us;9+x;Tp&9dTv)Hg4SyaD8r@fHBcXDs_*X7g92*%R}}&rd&F=_&h$ZbPH&SEOzXRvRV`l8x^;M^WwkNz3Q1q-t=?9_j3hP(@NouL$vv?aeglWrHn8PRef=jve6>!+(tG(^(9{t(_eon>dNTq8me81kGje>ds|+2w{*~bRz(bdR>Q1A)z3pr18m*JuB!dWidf!wiW7as*UU}^$)cIgTD8i^<Nz_fP+E4GLfxn6(CjtJb50*=TAP0L8$ZK_j6Rn`K6`*o_Rahx*rEd7<|0QJ_Cl+Wv*hP@b9L2zOqxBqB_K}x<g%PntKXQV#Gj0LDsx-@NceXnLmR*RX+}3&JBq0c)E8+2;i@=+20Zy=mIH-H0ORMtT#0UwHCxA)1SQzJ)JAE|67#1m#a#--nc6G=B<U1ZTPymJb=gt*IQ-m!at)w)|0(;O(Z^?gE8r#bm@@fsO+Lfn_OZv)c>>pb}tjLL~(r_yzS*h|9LA?N{i>D0N3WF`adEu1-NW&HD7NI5hT52<Et|AKe0<j(<f#zycK$aJ^M?&+}I=<6B50wEa%xbG&HYU><p%s~X&m|E<VXpM+fT*EDIN?8Y#WUDE9CrO_@_CFQ_6?=6p0;@DonC-bDO|sy)0m^!?_-e~US;*NPGd`$qTMKgzI*v$OUoQmIE~Lh)I^B=xow8h_t5mPJfcJ(|5~hHxq4tgo{wl9-bWb)muSOXft)X0=nkD|lOYhy4UT~3dUlL+MzTNKfQVJML+7<IVySRYwIIPuA4%|_>l#bYcZ1jZ;4AD<*93mHo^LX8#3HxFDm|WHq0#+%=F^z80)N@btRr3^V2Sa^IGiBJHCgzPT?K&Ym~Jm!!$;5^HbNB=l)3n(V)R3aI{9SJJ|~djtaXq;8QU{+UgTt1t?`xoi(*P`;|eESRUhu_vvI|JE1MUh4Z-0SZ8S^qY|h#o<Q^Vh;9Yy&Cj_EGE9Q6A;KB0`t<sp7O;qt){d?b*eYB-M2y-VLdA`}1c}$>V^@A`*^ug9%%%EC8y)>qB0y-Rn=zky1FJV5`v*&e>i%)@9!y@3g;i0-eUzkKg4|F*1C%FGtJd0c962cllbJ)Uff-h#KH31E;A&___7j-fucy~Q{nq<Ks0p)}0KyK=!GE#?ZA9!~@r4CeE(W)B46G;`>QXK^GxP0wIx^dBtRBNLqOmU@;dGZxFKepkY`bHrfmU`t8^f-V`y0%?p@g@bRv?n@R>=siIH75unYRIat4LWv8T}&>l&Q3jIilr`7LjVH)05@!`^v-+Q<-j8?NqvD_5uPcbdJ*hx09r@j2MwU5umho`a3x>|0L}?{0CoU&01}j5LS6A2;<mjeJPMcbey#}g8W_GSnI1VP9|Kj<vbrHtUU|YVtvQ+UMK7YxRA+Yo4AFho%nP?pWe77R`8W3naQ9)u3~d}uPZ;$=4Kdb*fbl;<M8njhw2ine11fFxn8rm%P;LTDiHHVyZES>$q<uN*@&S_Q+hCBAHu>O)B0mPv9Tgh3WWk`j@#7}n@Ye2(uCLJc!Lxr~#oLn%ual~H{r(%D3ou|YRMVtS@Z;ZuSMl}3bUNRobeu9;f$hT-EY9>pxvQ&z+b69Xv@fC4uT|+wlu_~>PiE*h^=?Jp5hA~kT;jM6r|SwM>hc=t$sh$^G2Z0t@`kmGg|~3vboFCyd9Tc2qC>&qz{@{L;YT0W<Mx-aNO`*w&dVw^YNK(JjGHel+Z$d|>+o3zTEsw(Zz(u4TvSmSxu?Yy;i7WyUO4i;qk^=^B7cQasVW_XSL)g#u}cYYCT2k*Of@-@b{1jzBZDEO+bgfe(`M+#fYXt%8)`L9Rwq!$!l4)y{xAkg#pQyPDEEYr!0o@N14=0RNtnn4AD=+@_$JV2b<hX`!$OFK1&Y^#*rQgbUWgzff(hdU7YDNg`{5n=AcT4%Vt{yX$%~Bq#JzZ^t*+clv6Vr?1%|Pxb2_rF4&&kw7;Kr1<Tx+gN(a-hLQ4D=)4(D{WJClNv@omzzz__a5;`c?P{fF^Z}|A=z~%d_a+}7RcoS+H0rwe<zy!D1p(ViQ2!@Qc{MgX>;-Pv-vsfdtfkG-%DkAXFi|m^XEJ)MFS2#^x;cIJA0#lS+v-<Q_tGR`@n!X)UL~&e07RkRFn8GOuXKyoM@UlT$O8Oo}!{0<4>g^Ws-ID-1>350&h)jWg-H!eC)-1$GMq>Y&r!Pk|{h)ku)4r(3kz`aVJR0WMNLeig5v066OI-&UXbm(E{JWPwH5$Zo&ifXe3=GSbXh>}Q2GfTcQyFFgC0C>-pwcC92)`bR-e9T;?e|Nv3`DsypZ}OOi~x_Yk(l%SGV+A)E*l8Ms1p)0hnN(ddr_aR``f-ZrSQY(XRIWZKgGIX515z@)(*u!Nq7JcECkNm;Jqld0MhUCAtmZV4bX9<(y<^LrN}}<2A%+YWry*re4Dk|3VBVzOCX1LlU|(4(mnn(oKQ%6=A+H}R{UO^O1_|+D#i6H<o*I~*QcH#`5e8M#02a!!cOn~rUizuls_3U!4#8M6iEt|8FnZnbA#wXU)VAAO-Y9xlvr(QJQ>f`i8vSuyKf3#bcQz1GTd|UnQ7M@FvIFoNFqE!4BjCUl45EYwoC6#^V={sdk*ihEFjAmz|~ntNc8&xS7@A~W3j=p+gqB4qIy3Yh50NVBNem(H-z>^!lyj~2pCG^#4LTN%au(#5WfQif=JB?|AV^jc1436Y+%p+Y8oK7_bXp#EHM9YurfFcou%id5~R}YSQ)yf0`{TYF6dr}1&}_h8QieL@R`tt)vd98r|fb)MdKMJICQSjD+t3%z&Ec}Dcvh6V!+`igD~Is+ag|JPZ4`piI{>DM2sWMJVZgi<2lOyscPiEB(eX%$HD(>yVU<}%jN`z!d_Yl2ia6aL_twWW4xEa`~C{Lh(Y%G38FVm@y@j};;Hs|spSQF|JR|1R1iHQmRF7$7g!!dPyQPSVs&dsu6`?o!f!|*s(o|qMc=l6XTJ4^LXsC}boqgbaqu3{af9fhV;dAAQkM2qW&Pa?q_N(n*m}lWa=pSM{dzejt=z<Y?dbL;K;znHoPwL|9;%0=Ey9DW$h3x^buP_z)WTc6KN;`;077J{F+W)A4B)4Ai@-l?ag!|Tvdf*5!8cCi+gO>w*^(gx?Rh|3IeG9hTRw9p3dl%ZZ`z|Xm)^@ybS$EGIWw9N11lx#wx9AmPO<~N;YzAcwiV$us^&#%_5yOqk;dHz88N(@R8q2P*JnCDsGCxULZeKdLr>F7$Fg4iOu<r^*8PHs^Yba_IE2P~C;qt)ar@RLCz%BzjFzt$`z!C|$aD`p(DyjsqKvDNi{{H1HrEykPI=HzvwIr0|2eba=pzr%3F(q`Ot6%J!{hVKMUu6-l*9TmeFEyHgnEx<#n44mr;448`302kIe>MpASqgQJInC2W7;DF^aW0+H6wnX3~bZ`$q{)E5VQ-OM9!;9VOlWtJ5o=L0x<ucqyoZW#~^13KaC-Lb;8&dH~#Dik|SugPcbtP*-PR~jJN6pCTRqTRPR_dQZRCpJmHx&r@H_e;2;JXwh%VD$)gEk%|9|k2R28Kx0{6m5ayHQTvL`@A@ta+UHUSx0`C_gz^;8-VKnAIwy>L)_G%A_xi`v5yBiZc(1CZ0sjw}Ic|F8I<^KwDl$}}pPBR$qBt*QAz1SkCAnsEG1pmyuXGSwc>;)@R`DEy%i`{EM5gC?D-32oE3AP&usn}P381-b08ZOU4-4opP7}^WE+~q-5gbe4mx6a~33NgXxvknLmE580999km0_;M&D*Q#r1cff<wLJU29N<$Dat+^oJ(CsL@?%*LAM=_9j;T-!5B}Tg^0T^t(OZxebp=he{^C6;Y^qGntpC(&A#){v7Y3HxgX8$|;n?rM`4Osx@inE5t;<kAOS7z-Gt`<t1P3pXP6j5J7G&?9Vz<QQ8B#jZz4ucn*PuES|WmBq?@Mu&sZB{x#SIc@aWnXw{#sH_$*Q)5wc`hOA^kbs}(KcaA6q2~lE?jFWm|!7LO9_M&8Z-ZSh(C1gO>)#?v~bV|e>T1|0>5*nJ+k~B3aYeswNOT&TSH1`wZLZx5NJXspn%;iCxU*afGY)C-sqoZAQit&ex{>fXge6SkOKbSCUm9T0;(CXXXSl=$`>0o#tmjN^_Z2%fWdNsevhSaD?dEQ=?mX(h$wNH&yi=fZQBi}pL^Q=!j&2!uwiET+K@Lvd7PWmmeIn<3tvr7;JBuyd7wY0b5%Zbv+HH&f7};zz4R!K=vL(d3r$Ti(r@%$tUOT5jD3XMqj4<T?#G7AN(%$Tv`P#5!Xb=2+TvJgLsO?Tk^c_IX(3KPHL;|Y!)aUyb=T8)oCZ#4NU4_%3|ShGr$lH6k--L+#7-U-1Pc`sqz$<+2vMBkad|#$nXa<x?u1(ci-cAY7q<}F`VwD9tEZdgS!)>dt;%=U9Xjl*a2|t%FndXrHBY}_9l)=8%)!5{EIFOY{!WZc1}Sl(*08=k`A5OT$G4S}LKkDB3{*nz`3xzKo$JAYrdw88fjj@E<)gg&*I|{_on2G>ZIQMszIj=|u^R4epj5dKse6#1|FF{>ki1i3#d@c{y^#pYwmQr>E}CJ^^`)!$vCHUv^dJu`=~%m?GnQ4-jhZyI<AL#;RQpeOkkjM$wLZ`>bYdRwU!O@SR=qkt7(QT{S45Em7{m!BQ4t5B_c-?xyZShcmIoS|eL$j}n)3R2I_@LSJNd8O4G0k&zuT5kaK-aq7xL<mW`qx5b!iU7m0mr<Tedrm^&J11a$d2ZVIaXu?LrbbtZ=I3@4fZzHA7tz&YyBX=tS<LT=lE$#iz?DVJ40k<O&ryVdz5QXAoKjth|^+!8l9FzX8oU*2zOr<{(8Pzt9ISrJr_+LM3ZEs}mwuq{>t^_mM73ip5PZgfA#F1By-z!h{35DM6~YaT*IN<T}z8p-bC@<bs-c+rxBNb)K?=9LW+$O-xMUfgpT@#ljI6*+5e#2jS+%)i7$AKyc&<Rf~y)Xc?=Qw4_vvV6u#zn02yqNN0f^@bdJkSWB?@d!tH${P>L{lnXW5qS|Cmm8DM5&c?NIae$<_8t|<f=1qAAw10%{<cD0gT!v^IC{0KDV)^kkL{W?@P9<gLqBX5jic~yRc-K$g5*74jzBkXee9CDkV+ml7NgA8`uZJl-M5%oLi`XcyCe>EP2846PQwb$~PX7`Zg2mqap{-fnj(&ug!tI;B?=o{}t$Db7+n)BW0p~Qs(121G8l)_VyaOF<M*>6t{Y#1N(#f`0=Ia*xX4C}sG?+_5kQQwMBQMy`tnrwO!XvL$qbQ&{CfJbev(%|Tm2U1uwqUS-Q>C2MTV77Ijka)XJdc@L4{?n!vAZ^w>v?~NDB-x1>)z3Gq6WrfFwTz06M}9T225cw@lT6Fr9Cd4mD!<f|7>|Ld+xfdWbJw0Y!MN}VvVPBbEn&LRVA$M{bPe*LA<qsQ9bW*k@7oD1}5nOB}MMbP`ArY#QXi)E+l5WvRX0DwZH+ehHqa$%H#G!XmvRGCBQ=0e5jS%Hd=XJms=VcrNt%}F)f8PP@q&bA>58!FkPg_RVy%mS63S)a758_J0eCytp&=pz|`#29q|ha*p^+wk6y}#2w?kWWhsu`O$1Xfb`Kp0QcFbrg6^7@p1*t)I_sbobWsr-;p*K!0JvhLPB}3@PrCV*-}X*ykX-htR7fkH5VC|ao^UB^QNuq%2<nCbd>duEXi+*^)z2V%R0CaU1TOH(YvTi;?AnoO{f+t##(>QjgQSKuW<esI)`gD>>)6Lv{YD$-Q3R(u+yP`~<wB{?njS!!f(&eg04r<Y3%&ro0J{JjSpby&t{|eW<bqC^5I7`1t-W@!2S6#ZE`mK>XFQvr*)n<9Od`fK!{mWW#dv-!M0A26TSlpKpU`1Etm2Q*ULz(*%_=X7Ds19eLXb^DxR)S8f<)G`OLQIpaW(rx%evqpI3PcADN4PyObGAzX4nAq=N#tWWJHwl!r%^RWqEq@ka%B-2t1XJU9Y4p9-0GMR`O9OlMp6Fi^*C%fBB5qB8-q&9Ux*5BpYb-P)8sRfe$3?vP}hS$`6&}_AvJxsu9EXfuJ%hA-s1nRKz5{Sw$x&_It>&4^_~NLF}Htq~taUq-DcR5Hged5;`3QJz=((h{GmWh%QisAs)JlI0&PhKs?>JN<sy)W`dOHqaZ;k9-=elgadKJP;@U|sBGLI=RUhyLRcm)VryFip(>gOIlw2ySq_eDK@lvBo(U(V*FG#nh(k>H>Y-oD2myQHRT1K%zOlCNNZ$y}48YPqG&gsrVWYh8cVyZqg$uo(!vetvhUwr`Ce6SFOM5IMU&BbeBV((M$pH(12=QhnVX&-79vtq=`aZ^Lcpj2QS;rwuP!XI(A`jswW_Wt}_|f1yCh5iHv4=lyO>jJnbK#sQ3>zI`q#I2QCBf}N=kx({WwX8Lcwz%V{185FW^))0oS{PfhItsuT=66Fu_b~;M<#{{4i6t?wkLx9{x-oY-k6b><ctm0%T<=J1Q%ls4CgFF<r5s?$H4a*cX#DmHldDzq#5St0jk>&x_F)`|DoHN$#an~P7_9WePA0F>0cRw7y0Re`AbxYZ+y}r(0P-GFqF}fFI38DOhUzAkmD_NkYOZ8-JAr+XqaITTl$#XfeoI<h)`l1#k&b-sHPYfk8s6w2yEyW^Gsb*6m<+Sx5Sj3x&?6a1pq4mIfM#XsvQuIEzDcup}yC`Lf&D9cD?{uq?5x;VlYhjn^7jFi%^G$v(gNTOaYw(0nH%6EM~U$K+ZdGu?bnQ1hX;#j)t<RGdEnf>63y8K%gup6c35B9#&%m@nVy#63nDh(%fm94&CnE0HnG+KQhC|u-rM`VnLUohyaENIopms$(@F0apcSSC;x_8z^UpRf)`2nQ4(xrjX%jPG&{7Pp@l1$Lx#JuV1@gXx>NWu2ooFaW;@!&Oe}T&!cw-P@NG6+Cc~bxjn<mQDPi$=o6$Z&I!A7HVVUUo!b#QP7u)G6cMD?Y{0dBUyS5#%xZ$!&495Sh2SVLtFW#<l8qIGO?RcB!d&Zj&6DFfePRzAx)<>j=K72e`F@b%q2G3AW>B_F-$z;aQa6aQ19Rz$f*JZ0HY}jHgA5XAE{eV<1kj*fG?X&kz5}^Ss`d<U>Br#gl`cie5zhxKpj*YiBzBVid|7bXXDyN?c_VH%`I&@mFe`)`}sip`mc#qYp;TQT&GM|cHw)Q0=iBj)2%Y(^r#V@IWs+4hjzj1_T`C_7~AMJy^--3r~E+_g3*+l_Q<D}{U5VA$s;vl3gv#V<l%hu-<x<#*v>SDFHQErl&CNRt5o7-k?EFj$z5$btD;)wHIx7FF$;UJ2$EzynEA%n7+Qqi0-LJ#D#h^1pw{bY#gIKk#mZO<&8&G;mbf2^z7vv8yG4`Ymi#^@aWH{j<Y)>2#8D32-SaEZ%7{iytC;X}saI0LQZEbRpwCW`Q~9q1Ak1X=QYV{)|QxXo@MA8^<Y03thD$L~H$mlqaxY7Wujj)OAXQ>k=4JFz0#k|}8X*WX>PxNr-Yt*-d}BIy=2+yD`U|81dZODET(9%VbLA{N>2#7P&^zm_zQl%Tjpx3cgD6)ahC&!QepBTjE#<>2w|h|TgL64V$J7#06Pr}?eXU&9+~&cpnkFyeQ)D7@MzU7<{vjb91u=6KVHx+yEJHZq=oAvqq(M>gM(QOK92woe2jAHO8Ioedk|+v;Tq%arXq$E%_7Xb|{>J(N!@X@<1hwo^jm;i@W9r$MLUSHDyhC=k;XV4c0yPp*!~bc}zHdlZ8-2;y=7oqfj!kF<I&R3HL%ZxljzM;Hpk=lEbA5e^Bs=C!cgLJFSK6n!s{-NhE9LtP!kF%E9OZ{IiOUqSl$tA}NB(1;QhXLEBmd4Q93oy~v&wa=4)4%==!8V$fDJ<5EpfNu^xWz-pww&Q5XIf^RcW<(bEB#D?%swEfG)Rz_#@+A0+)l%bDki;Od=;s2H!kFM=c)XFFyZKoU4`0Aaqc43hnG&Hrr||)kDh2`Emt0=VlZjmso_zXCFLo0Pxfxz?19PnAz)O%>T5#fXEF$^OMByh<tQ29RwW4zkQqCWE4go#aX;Gx&)5aJjX~EJhvM<4)DnYP<_|0(FBw4OoRE1ih++P<vpy;yarjP{91-mCpTSwZg`QV?tbNTD93q}6*w)~BvQHMNHdvwCovOh{y63Jnii(T&-(oMofgb~d$xxk*WL<KT-64xYNLC9?`Myu63ktlXAz)YFKR~#Ilx0c)d_fWtF=!pY;{U1G%OC}^xnt>k$20fN)DWU+L4OmriL)EDcAhUwpg&ypdYg!>~1N$FvV{s^JUy0?l>>?<&shRTQI>yx77?AXDjJQ1*E3Rf%dRZBRax)A;>Zd|*HdfX$O^`OUy~Oc_$QW_(=Wzt*a4emr_zPf2DXSdi7F6*bOy+X^15p~_xSaoRsL;PY_##`3!Lg(HE0L+JwC+VqWZ&~sv?Vu4#e-%JTCc=RgUs1b!=WXM5?`0t-hzR4O@0+<%xPE(LoMrKx6^IG%M_lm2<pnU5;sHK9$34HkeRfFL~Y}EYvsBXJ5$M7IHmT$ofr^5oT0uMwkKj1uY}UEXZSNpmBQ%t>w@<pxNgL89Q31SKclr+K!+^oUCPd6Lz}?2Dd~XtFIW*dKZ<RZsppXBqZE{ZKaV|RYEOQ1l+mvTGReL;8ChbIZ}oFm8zlpm^4@|;ag<Tal#bS;S)^WNkMce(qzVl*;k|lMA&oc$0z#tjzy@7L*Enx0!7GyOs%i$;@41W=>Hh~f%>TxYfWaP49O?Ei55uu=_?<nE*C5h!ge{)RbI>#25w5{xpo!L!2HcEJJ8vqI@<i#uh4{>^k=1ufRkcWU^K}W5#5HK%;>`+%u~oJp2?yjvR8t7laol9B3!4ZNr5irq^p89n(fZJ&rmcf64B0~9;oGxnsO07^3xCPg#&dSYf=fvmMehrDjr&co3*T(8Lh|6sePgRh-pjrQMHRQW5bvKKM=THmuZf`_o*1V9OJ%;qmYMB%(~?*cPc+q*_^2$1_u2V+05g2%*p0ZvCdHt-&UZk)OBU61L`YrJyNXf%EQ^)v&SA;m-$d3s7+r=#>;ao*-7Xfg24*;<wqR$&IrbPo|Mqu(|134E7ioVEu<kONS}OG4?FxZ>)4uKqqT{CXWT=NCJQ;>fJdBPdauAwYYrEwhYd%zOPbN)+AnUqubh&YhhCRXPzJ-8CNb{+CxULbnj=jiMI=^^=jKD?Y-LqgkI_5yBg<ROou-lZ+H*qfp3_Tt;lVWKFI7snoMDFabUcq?9`#PPdmWRFWL@%37s-}Bj`*X{@C}z+Sk(1A%ukO5J`*VZJcpw~98r%}5c+Sr>N-qwwew&XP$=)0YbF{?;F0|JbXTo?k4Q6|NA~Vb05bUpl5MMY6uJ!`6vy7DdoD9sXx9xU5Toh*me~$Q!8O{D~?ocNpZcSn)IF>o@c4q=0q6lm7aGyU1Q@2XhXd&rH?(4v?N)t>$>sFWTT9qiCD+`NJjg=|}W>eMV1zF1H{-(w_Pm(GTES|}Xx>o<KLL^=h?x@L|&0r9ejfKTP8m{swuga%1LeZSqBz(X>1M4tlEM)BBP8VjdwuWuEDaF#Hkc#4Kn%J#WB1$48m29Jd{3gCn9GEqGgen-vCZD`u1A_-<6H{coa0crzUn#E3RBgw&XOfc@n5{Wb*c#MSQY^9sfQXle!1q@>gUy!Oa~Psz0gEd(0cEJL8$TDS)<3%SNq7Nl@3lgbxYZ#g#{+^NKx+jZrW=Crt)@?Q4r)h-*zturYZ&PrJE2}us^gmgNZBdEQ3?$DC_wr+M86Ljb^tB_XF6noc*W|*P>VG?-jaKv0q8R--!g>iT3wRHp%~?CLvM#D%4Uvc)f{^fg+}>mS&ieN5ixWm9v=Q%>_E1+Q%kCc*-jd#Y`yL)1>IT#K$tVuQ68Xdl;hgLnzQwlMR_&=DYi>m8-<tRghVC>tU~&`VIa0-0D@Tfb#&MdCyoPdUah1Sv~u9t%K1@Jf)cE4I~?wF(k5_VOpimX$F8Ds+kRXvS7BDr{&CDi6xC+<HKSr?lfVbl!+(-P%eo(m<`|B6S0BiDQT`}_&Q|^sh`x`@z!$wgWL+xUOcZJx-II0GW_qph=2;JDT3=E(UB}8`vAS1FwAb)s(g6uq<W1GoHo&*o$RhdOhPy?n1R3DI#;D_dIPNq-M}+R;IaUQuBYO%+IOUpQp>r1Nq{<#hBkk2MKAQG6<Izv=Q#Es!s-$_n1@XB<bzIdi#tDR6E-p)((OvQM5tftU6kXtn*Nu9t!T}`30IHxlNvuSn-JzH-t3~t9NU}nva+EapoN~9RJd7ps81G+uy4>P>|F3iiYegb0ZfY~)3Ibf%*ivyS29yp68%}+@lx!ASUW6QR{-D7zz=NuW0dH-?eW_{kYb>KWUfq29`YFXH%^3QLgyPBEF%KdC2OgKtC{=Ok<7U%uSK)kbHlM31Wqj%1)Q7)tFMu<5OdYY)h1bx#GqyWyT(HLP9-|z4edAw6<Z*%W#n_f$+KHx30M*>UDKa(2I$)5>1AenWh75#)krpBaPsCg26MqeW=BH#)LcGF1cBp<Ht{U1PO!p2*(CjZcNogD~NzwhysR1r~FgBBo+|gZ+MPY+KhR5QW)C2M`bJu}B37Ulgq#jbRJQ?1$Z8*HDalN$7-ceb`rFi{c@RWFUw6JWXoq{`lKDZ0d6ZSTbDX_bWyU@7g)EbO$=!AWkddEN+D^>d_TXk>lTb=<z+Z^6~mPv5$4@Ahhj><4@DMP5H-KTczI#I=k{`?D@<WdyK`Mz2tg+MZ&^-*8@n4(3ph-6OlJmiY6S$AKeSMnl9jpss|>F&CM2dj0GQ>b`Ol020Ma?Q)Piiwo1e@^N1l94aF!EGs|?QB7*-5*h-gyqboWVZmyKZw||a(%X7ZAyI^h8HbO;y!*Jak{O>_=uuD{bQ%U`BVnPr_{~Ob$pt2P!T;;NxNgF{CJKh+N007Fw-pQnv?E|=baDA`y<+@FdN1ltD=6%CB#DI5b{8vd*#(O*RNX<tB?{B9<{d}8JZTucJ-^3@54~pBly*W%C$xA@^E<GGG=rC4#_Bli5BOHTjwpSi82`T!OdIC$^-jPsMsi^S-g~J=9J{Kp&nky=h#!t_0Y$H<o#07@gV|H^N`BXGG#iCxX6X*0i_+nzl5$<k;_9fcOys%5*^Z_ike=$$;}?ci3O0_w!_8SWJtvip#0~`?ghkH0%{8VFht-?W@;O#7%b<!hW!*QTtWN@s!owY!=lB<>!rV5|J(gvM|mwT>2+3iA<UeZVmLxXdS&m7#NJ$axW5<-V~j<Zc>yQ`<pSmc67A>YV4}WI7wcSuk!4Bn3(y`_COxd8Nf*n4v{)$|V$jo{?0I4qHxTQMM4^Jo<R?PcMzU-+8*4LR(-(TOnTT@sSYTfEIzu9>Xb+6~lRYhAx%PRLYgwX#IBoP$+T&1C*~74G1F?-n<AT=gJA|q@KR-s8sp=6VvBVQLFfbL5sAw)(l&Ty~wU3#~8I&nV^ktz;$k@FTC@3PhHZYLjh(v+`5G!r5rINo%vlErH1A{4I8z^9#gMqD>fkQ;%a?%}u4KQFr=U;e;KkCWOSG{>-PBL@)!U<(6IPbl#fEpbwbjH8Rv;H3FVU!9CVU(^|5?QoZ{MGupI;3~@w@ZoXjkq?h(mFs;v^lx7`0Et^DFlRr1{>X}oYkhyihoK;t-RlWkWk>@QknnrUsj)BvRFO?2oIFvxG;T72Lu5~8s2DRWPdB_?oiG-=Pa!SfkK-Ob;W8a#4vqdn6{^DYec0!nfE6LS@CTdPNhFUI8Yqa??mO~{xb4EByHDRZVRR>`SMu6bR2&h8i*73Zg_?nsSy*d4z!^*d;|eV93UDTrjASz8i|k)frvD~wALHpFn|a{LxKkf_<rZDmje_c6SS?e89b(v0W`QbgT>S238)|v;dffx_$72QJUCFmph2PiFK%lu^@#xp3L@}(PFXQN0EBBNdFS+??|7I1;X&KS<VpRf0mnom=bZgP;5r?t@eq<+o7O^0(+e3_+X-PX$j<<TJHVmg;9AE4JdwtQfqiO$hQov(E&!v!KSe|%f>RGzAUM#-fCM5M7#)C9eGqYQQRLjwvLp%*+^d+;pX6mA*pSq|tv{g+qVZ%<{Hz@nMMM@u)zWEaCBcC<#S|hCSNi<g?++kEh+ri=M}DPJ12gD7NhHyzAZ~Ib=})WorMxsc9asBR&ad|NH#xiFn!~h;|Irz9bTF)?Ia`jLGSz<av?5m;ljB7}MpKFdfPl%)>466{U;z`rfI~zh!UG5rKsZPq<o`E5P=O0n;4netz2j&^DFa}D2`qquNaK1cdEbAkKIc~~pUP?PeENR_^S+w7cP`A$`x#D+(B4dPlbNYl9ILAml7T3ev7%&h`~H2358V{qNZota=#;2@`s%w+{F$n_?~QfJnbHsnMO(GerJURS_e?#X@m&kFV2>0NGWl!F6X{J<BrP+2F=Vu;b6axG)j#6uFV^a@-iD_cF^$xPiKUx9KHN7&cX4!d_QcjUnaCG(l}6X{;|@ogB&-%v7WimC`SDdN-`@%6yfijO#{HDt<Q@j&GsZiWG*m$$RrmSok2amMM3y|`2GTC9Q-;i7K(cdXT+nnXEpvY;Jmv}<YZJ9>%*KkEPuJ9&omk5Fe2P=X{5-#wX)FHBX!K57-y^sxjMcIuCR1{hghCIY7$zy?*&8S4yc(rUa)~&pkGcwJio{JbYL`djNDrrA!&Rh5=5Zl8kHgGsF1gnp87X@ja$=<$kK>Oy-M8sy&e8+JVSp;jN2y(BiQdy;xLV}(hv$gG(ikN-q9sM^;Zt;2dK}mOuo8xgETlC`DG4c882@<K=mpfY#=>8#6sF~rlZ`*C?Z&wPLDtwiX*b6oUvd>gS@>;vG1Nx7Qae%k9;!^6FFMl}tD0DJq*yd2b2Wt`A-hX!4hh7BOn-X&>8RvzLMM~b^<h7(bh;)<uhC|+kM}6arawh`Bczav%b|C7pO9taQ_v%XxV|XVco@1MqFj*Xd`TI)NU&Ybu03q@Oh!3Fji))fo1@l7ckWIZAC(haU~S@uev~T45z^r6*07=V+{g0}tID%p&IK>ZMadcHISll2)E;emWZwS3ux?Ku?zde5^RdG0T@-gKJmie7Wgt+7T|C#CM$@+2%T{L;8G=#3jH0o+X^Z@U4T3?(LxB-mNEPYQKc5&s*QF^wnN5aK*~euc*Fx5#sSK=<%2XU?S(eoeyLui8b}owMlHAK=mg4wARt9Pe)a|15<??VMCNxf^fmC+p2_g?7;sndeYJ9KV8DXZ71C>YuRsbK%D$1wA$6cTGW8GEt`E*zP=}c8BEz3MC6E(}SEDF3b)oWMfGS8z_4s)QcJS=KWN(KL_vZpamMan8zLCmr$t0`4q6qZF%J&LM9IkG4!OTyS#9OY$gX)s$TeKp=6?ZLsj2@WJF{{SplpGE2^R;o%@6__!)tMsa_Xq@@MK~HcnW1U$71oAvt<^j12O6rkuAdk#7hm_tpC0AXxf*|N=&jwU=rCQbLcW=(it6q-$>4j3RqPxe@HEX5E^u6km{3s=!(ceVnbblG8e(y<WC)fJo2?IZO@Ltzoqt#j|Pp~@~lqe{Ul=N|Nxp=fkOD~>l)7?#zSsy)h<Y04>yX5DxKAk@4b2H*M`D=DIIlVurIhNccQJN|InbN@*dUif3hb6owsZzh@<PhSNKRc<IxGo4F6&XemwQjbzQIcM5^fPUW(p$sEpkEtkv0U7f-hKV9E3TK55vqG`)S=|A^ys42)}!ZKI!}e%rtSG&lU~f7J9}VXOUKpg{T2IEqvT?{|BxPb4#!>8ri>7mRWfYvTHDE8uH0yzwb@PbIBX&`X@SgBbc(jdL%k6K0?kNuX0|s{9G_aY&T4GTTLR7)>5P<hD0OvYa9V{8Qm5X7ttCiuhNI0mAqKKeZKgQ2B<;hc+>!VQU87(@l);zf3$WHMC|IzyEPJh4{fUx`j#|o?OykC{u<q5}aMSnL)_uFc+_^ptOorw{!pd0Au#U2{+Q#YzKc6hxe7-5($M1BOvCjnwQV>ao($zOca4?;gK}()h()bZVK>1y8hV5b_y{K|^L4hn4Je|i?`lr(RQ^{;BCa+K?F7Wa$lEtAvowifmoQlRo^8^h#Wxo<OhlJA~(i=6?8t<dBi7Cty61i!Z(7e%1{p_t1{fUr4ePUOD<5q`&Uq=KQo$(HeDgQr{wZGC`=&yuT9(6S~n6Y=E%w3mo!+&EAHRo&=NFop*K6-Obd!1x_ohL9Lh{N$w8S_(j*G<q&Re2!~X){7pk%3Gm{AnVH@@&mZ@X~CgtT{>#hr^K?JoukjK7Bh?YUjM}5=2<=0D{AV1{S=%m%5$T(n%jr|8`Ee=i7QEemZr%_HlJ<?{p`~iYEiAQ*4X(kV3MLHbu~?vl!#~Q1h=@jFz%hF5Zkj#nz3!y!s^ym0<BtS#S%s=hq6`q*ym)*4)|dl4(;)X?ictV|TZ<wzY1Pq#k$4lZlI~xVQ<O%ztOWUNUVNxLQl=oTjDr0^_htmz&%Kf(R;@=M%Xj7P^A17URp{ag~_Hz7^joLK)OcrDW3SExy&OOFLmq>9t<zwe_ca8RpxD_c>KO*@-gLdS|5=&*@Mrog$S?*Wx)Vp0`d76I*IyPaiX$D`zI2+a}W;g)A2ui6UX<>x{cez%mLUZ1Vmx)(<79IJ9aKqa%W2!mq}r!V*PO-WxfcD<GKYR2e1QRv1JTma0O5kn*i{YpjyMTSu<zzmzD=(qyM(jpvgarCAlIElN|Y?lh%6$K(0ZoX7z|c59CnGACDPk|m0olOdSMdDC#wNcr=aqYI)5=_qnE$XT<YV06C=N=R^WCQq^zO{{EPOf)Q>#gaNqw$OMO7BHp`fl!zr5-&EuM3IFhXQuriQl{D^)ucxXKSZiL9=R`$g;W~SmGcF&(r6121h}ZKi!&QU7jgqhyUbcfmNjiYWr+S7jcqv@XL9r(jlsR&C~+v1Mni$uqg|9wwyY*SGQ))&i6pAClw8Jig&ZwaRaLFh8Ql*+a$P~HFl{kB1_p+xVHQwkftUs6?#%KmT3fiwS=R+U9*^hh>cYUVI?n1mOx1B!hvDI`LX13IaxGg}Rkr>gAD_(-&BHVh!(NtEk!Ly3Co<%W0mcYq=!j&sM0eWb!NEiGkkrHH6Me>c{~!;7f$<r{Xo<GKc@=278&rlkbh1K8uRvLOG+BX8@(T1ymY(dN&*$^08n<Vun#QOURZN{&6Cfc0!$1HiA`?$VBAGxAldOmzR0PWu%8;bQz$^(v(ivqK7!VK;0000G008)y0PAQH0JxD@%bVb>Uov!FGunkI4cybx6~C@_xTPBK1?wwU8q_1+@Ofb&PtzjcJceJ=(+V18L!1*<RJH8YOnc~oJG#ExGJ<@#l=WQKUs2jst)}`ZdD!HDS=+3v%H@LGk)L^>*CMVVqyafV5C2Tk#(QG+z?W0v49n#}9;kr>Xjr$`gXHsB?lay!uyG+JP73W2EVp^_!OK9uk3;=Woe15|gHTb0K2AS98OfW$Q>qf;$Ju9siq=CKXd$SzV+{MAPH@y`&~fHd9sA<4_#5|Xp^g&|Pbx0dqfyRZG_ad))CI(cD_3kO=99PGYcOpUYQ1tZ>ZWJ}E+`O0`WiI`J&o{10K_WKuA?1CPhL@?OsF#zNf;<Q)D=`=FH4jp^bs-#W(6N7{8|NlKLE0bBd_oZj*%n;9Uf<did@JCJXLxk2}xY$*};{^`EiS=9J5+9e@)Dd5^7F4BQ*GQD`lR>B-IiIB%ZXoF9g8mKFf5B27bEqj`6ATWMxQTviwG%Vpwz+NOA!%CXzQNJLM{<4mX+L)(EuU2<t_1+MrjF5!V2os}4?gNq}yKU<4=DW#rocWwM|{txI;7g@z7vl3tpf0rT|b2{WQHuvV)DOyYh$>O`xJwGNSvbwENFs0~Q-9j@63fZWmt9VD#9!rZ~suTdRezNYeR-RFW&eLn`59S1DuxYirqZcC7V@94F`$PPIKjgMtk;P;<ge6EE~=0|30U^^2;QFV_@j}pmx5vhI~{mCs9gEjH0E0|m+9g1ETQ@iQ`=bs5%Ps}pPQz?!&@>fCxeOprE%WKt*XIHHwn)15=gedEgf+8MMAGdq%)w9$_d)qJj0j{nr>rNXc!R@&2-$_G_FJ<-#?|HIy^R6H-fb+oG-e!rH2*$&IUO;EfZ0^)>4T2Ox3XfQDx+vN+aDEWBypw=9&d(&K3u;hnGcnF6t;B)`g%v=-<ae^yufwq51lg_|inz(Fy4>+x{5`yGxIgjtP;O44h^nEhOFruISwk3tgK-MU%tK~%gyUbho~kDRQrNpt5@2Q|IsJVy|0OB}hsppbC(erqe)r);jB1YDx?I|o%C)~HK!j1w4?vF$|Hj8f=FIMFBOk<Ys;G_gL$^M-oT1dVl;|bmZlYBjm|f|5)Ke;?r4*bEn2Al6CD~JT=8A^(_m1p}7kz0gNAS90aoQvr*;he_1i=a+a#ba~#t@2z>Z3aTu5cJRl&)R-d07pHy_>*5e*+TeiP7kNDS=+rZQiR`DqV%#Hr#zCN{G*}w3+PUw{q8DND-V^I7?5gw(tTL!EuN-h7Ie96H<Iip@fAoT|WFVwZV(5?xJcs+it7r>R&&TX}REWClkdK&iXqs`F77W`Yh`KAAm%7VT)!t=_aI~Dx~?U%qA(3jHia*kk{ufGg2{86mo;a;PeZ$;8Ziuz=HM>1#oWQyT@3+x!vrT3ofmFz75>H94w0<%10M=!2Fs3R&+Qv2JqDYF4wwr1)O>1yY6s|SYkJl-HMNc1|s6B6Aaj;_k2=mJ>^T^i1rcaR_3BlC)xLE@B6RZKw)L9ufdtB%;tY3&psXm05HN<mD)6yZC_8pUks00oL8w*tOmlyDu%m_tZlQA;mwUH=QchBpUA!XP6F$kiwNR$rjf&TAD$WRqQ#-Pv2*1i-+Iaa<q#h4w1zRh{#i=0!{vN1j4HL?mRsD*n!v<AcOv7qMrIfF+VpoVejacUusNC0!M>)6A++gmGY~VWTd`nl?jv$bDROfZCS0m%Ri|<(fG9TvJNxTrpu(|V*7w-&;HSYSMe<hBzIn3}OJ8Vt(60uXW&uf2rDPNiX*Qc0O%9aSltZFxM2#<cLxQ2G=7bGVOThhg4V5T9Z&y?}xnUFMX4-qq@Qif;H8U?QocMfTx5C89=)k?l(|alr)Iw>zHFpG8rW(Nmz({BD%g!0y6_e}qI%`orGLyg*T16i7Ll~Oz6-)n<T21E(2$+MyJAqRO+2;JP?pB9#Lo?g;rP@h05VEtfca39?vQGs|LPye`p$+iZ9o?Kfb(XBb=JAw!*sR_jYynqen^?J3sD1-!brCxnwu+jL4{WrTK(MXpoj5XT`wr^hsP%a=kw7;slxq+bc|4to*H&2S#GdEzk6mJmWFcslg62-x@C119k|m&6JMGtQ)-(#Ewq9X7RA{$g2Ww~*8&J1{QJ}%Oop9r?-zpCTdZOWgRcj9EV1FA;-Qu=ZhZdXz`g}J2y?t1b@9&=RG-DZF!LEH<1o^%cV`sx>1T(y$kHWg;2axyO3UML*cXX|um~v_1hvC&5D%-$Nvx8bo$ikCaE(I`LnEJa0mhJtTByzs55Qz>m0_(=$Sod69b1Gq@4{Dc(J7Dgy8eA%(kxaq8Z)@pptzuErn|kK*?0b0qki#!H(!Z&XAdj_v`iI*}%)>@5&@|(~{kRz7=yMXoCYs4co<`6zfJ2Ez#`D;t2|J`0|1c+9+^TywYS?K4=^mFV$I%V=be)fjaVEV(U_b#ojefS{DUdpy1g*epi8ecKZ>dfn+Tt4&#X_%M-|9Pw=Q4fp0hAX##<s;2OEFYC9^MT}5wiXfQ^KurkkCn2mkP~>%6`%a;#^3l#HTM8b6A<pFsjOC4?vF77M7JPY}xclTe!Qn+aTtgq19kb6#T%{RYb<Kzb)UQ$^orR)=CS3lkVRIgdX&y_I1}QR-~SsTjcSzuN8#(`CUq#iP73FJXt2)m)(iM3elSu?-NW<Ni#EOYUd~&woDh2Kc+_6O^0lU(8TNY!I%-IHwRgKOOhyNd|A(7h|38KhQ|%Xa`%{52W*yH6hw6P#sG{=9M)V|g<j-G#h{%toe>(J$s$_KD$%K6)?FY=MN*>=3`!I;RcpLtpm*{;B!UILSgRgu_ayGZ>G1<<J^d~7L~~K%IosEi4ufRa&#s&yXyeY4T2#7i+%-j-+KTUp!ro~_4Y|2ZXTqlH1lZU}c8UHXqKHW&%;#alft<qcpPy9<ZGPHyh-&A?7owFeA)~LnJ~D9RbY!AL=TA*4;=kblZ)7C@Y2MgqoPnS;IxN3SJ}pr@EdnA^kJWLv-JE#oY1=2RQAk)qP$jenxJ-<PQAa(4w&>p507)znCxN(hF}a6ZPjLAvMu%!S+giu&T0)(f5^#jPF(oCF5!<4}d?_>N-b;zW9I%s|4u&hy`$~h2UYD^1xHZHSo>|t8Y@Kv5Zzf7Ox~;0#cTFMKCo^)u#vQ|O?)b*7JNBEvs46|cG!552OKc_^*%sV{<py5#z^vp8Wh(8>=;`NC#^-#b7L((NPx`{j2ws)2KWeRLh|Y4G?)Po<b>4W@g9Gc?M5BnS;Awhl);LjBy^yu?YvgM;^@=wj2a7KiCJ+_j@dXvLiXb>74tQJSBX2RecB`5<p+~#o9<Z^{qxZ+oG-w;;=(Ndi3Hk~0n2x3|_@3)&16x2}5M#klTQSEorN~-$s)j29gxMb6IGT(^(gP2p?riKVI+!1J-bYG_m}o67KCAY!v`4U%XnuHT6S8vVu1DuxKH@addLwl}`!dkLql(^?UJmBaDIRIt^UdyRiPx@Mgz5%4LXUi(D%q%D7`d{Ue_E?fE6vC&VheTf`-+9Y)bZ;%^Blei;I1npMrD##0O0>iAbJJxnjm5LfzsMBq9`3sHCd7ro?+?4rIo%r=;VKxn=6W9*Lh_G!++nEJZpU1Y15c%a=7apFV|Vpi>qQD1v4T?4ICjVRpb}0QQKOk<If(AG?^S!u28;kpDCSc;lTJ#6B4U#Y~1IEZx}~~$LHg*T@#)6L?ze<#vSfmLcOfaE8}iI=l%Sq%M(>Kizh)WIlePJB222A2<8i+vU?NIzrLsTeurocj$?19=~PkPymbD41Z$3^XmJcnBLmA4CM2qq3WUi(SeG=N1ba`aJ5{Ovu(pkS!)vHvDlMk4NUG~D8e;j#)RugJCv+>SL&S&%UDZL$JK@-XCvVs^u{3sv60zvW$PfG~LRU*P<@J?GKlyI|KQ{i(hrfnTh>4gFC_le3#iZlVy^hCj%YyLprw<wgShP?GJv6k5H9OffL{b`x7fBa7PU#?%UHK+HRrWAyl91?D)H3?#Ry!b)$7;R<7R;O|eGAoRhbRYJF>2kIj&DQ2<L*$>dlI<2%N-0nv4LAc3dg~1Z@m;DZ=xXNtxm|xu$mZm3L|^x?{8Ovl^Lr)3u)4rI2FGm!I<TP73RE?Np%h{>wr}_XniBtN0R?pY+|^Tiz>n-g|d^eqMUuWjhOvZ41P$KoxVc}S*l+bL=7YZWUdav?5@wtKToUjQZm%3C838(rY1cFF&>q-lR_dr6XZz7ktOk(8!Z`wo5*xj>$p)xBZT={cZ|Y-O$tAzWn9cRDLh8V=1ziuaEJtCMrwNsfrIweZs(3!HpOB^PX~?9K0fsULMgoryS#=^PPFY{l;Fpa2<N`Nq{(@+!oAo?wAdpNjIhj)fse72XLJ<?T1Wh)7j07awGo<&u}`PK6sBF1-dy!MqK=gevD<TMdZN3(+#<FwPzcj5fs!vMM(N?DBZ|*e(sT>kHkjm&ecWnzsR_adfZT(UZt?`th8xFT&$KA5zK>Vv_a?1Vm7`Pzn$791&hMY+4hzN1ije+m;eLv`OZhG_{Wped(hXo?LOH#@g)!Mq0Dz?jeLK_t7d$#z6sHq6F7F^~e^Lu(27fr6mw~JoOtEZSWxJl(@O`#P=FGb*I?zM%jfd|II=$qz(Mb6=e5NB7=tKBUbkXqK!E~P-C*brjnwGJ_GCGj*)UyEVPXIw;eag>gA#sR2|6ar5!aqycz)=fc@@ub`rFthe3-NDckBY(;G=VN-B}f^J5q4z7MJ^CqhD$U0eE#m#a@d4C6I8a;tXNaS3fr?@4pYVz-!?E0aVR54Vfpm(qfPWo{MQv_XEj4on0*XU4d7`PU;_I7g`ZBeom~mikX_*!Rr{7g<Pz9D>v1P&vAu-zScME>OOsHtjFoqq**uV_Q&~E^!qhaUIN$4m`*brDmx7@~F{PvC-=V6IJ9&#Mh6k;03~-^xA#wC-n#8!NAwt4;{m{dKjQPs5dZJHvySfdR6a$S}qBG+3YCz~Q!Vl-Y&C}(A78w9^aDEub{l=_YG%uI1zcnD$1G^UKup)j{8M#i%kfus8zuTF;8`)K>e{$WTiADEUAx&R>?TtKN?c+7x*7FQX=4GolA-lp(VMCC9&hi<Mj1&e8^1OeckdODW;%&u(Y#`Db_fMDiD8hww-^TvfN1@NiVyBvfd?Nn>YewT$3tcUkT3Aoy-1`*i@u>!MTo{*-cVq=Knpycw{7%JeX(@?E7aaOJxwhYr!QM1xFcjkyi(IFxSD4*ae#S<NT}vvkECGqC?N{Yt*-@@^m+$U2Kl+i8;2`sdKnmh06ENlI1r=*4h8in+?^x~k<$Kdi>lSXRWh`-yEnKo1<C)ftk$GYz;71%&5Z_`JJ4bAP&GJz77wn`Ab*(r4EEy`v9}StVrCmM4h0ViG2!4=EJYHS$@p1ndT(~Zw3&>1P%Qvzt$509o#OfHTMjbgtTq@-G00IR5p0Hz>7FzHW3=0}yW&p4Yqh7IxM%XiN#T8L7N+T$`4IZA8rj+}8d(cb-42hN%olc5FO4Z$$bYT!#>C&8n2{ODRX}N3;@;~I7d!!PekdXDi4tz`Sm}LYAJ)$Gq`W%9&nz0;{vJkn-rIt51PgxAC*Wzgr>s5M6Hf!Xgo|9sZiunm7zvt3K#k&0IL-xr_Hof{?iT;%SuSA;aABFN8+V{wQ)Zc0)>^$CYUYHCS-gM#D?ZiesN;!3d;u8nqzZ*^3bK1~7f^BsOBE+tWpEX57%7JMAXp0{Sv7;ZA*J>l57tu~%pf7F{wEGuwrD@Pl&JC{aBLp{u^LF!Z&<<I2mRv1oCm0V6;MjAn0(Om$q9Hti-}#Gnj+KNgX^0RqOC2Yk4e%+y+B)X6V$6FQj!y6&d*YUvzTj$0mmj(hqn74AVf1N+;c^%e67KLXisAQKkvVIE_38Zt_OvU2^oQWvzfk9otSMOeN*srM4i_ELxngx)u!lWQA-~$Jw2BVGzUB56;Vig69T0gz&HKsjz?VhTxg;JG`-`ra-+ir_U0KO&HUWCtn3RRMjjk9((r|s!aPm?_<$-^SVw05k;;)~3(|)iLSnz9B;@1!xGHiZ`y`)SZFl7cM>%|r-ny&N-eS_re#wfg?x^}L?%IC)DjD)<u09^e!%)1^wp9O}V0&sS#XmsV$OQ=2t&RQxV4}IsXtoe${_H1@%p9?%kZ|hX&#yNJ5Np%Ggf&9iSc@G(jEP?#6?IHY+S`_Bj>}P?RCWU0$HdFbmX~iuwwJxx3?Y0Kh-7~jA_q(2!#uoJUXB0vUsC$_%nz^j>pnnKweJrG$n}P^y*c5=qs|UIM&utOv899l7*=C$L+5%Met)c=0xNlE|hM|IIm5lzjk0C6LNxq=)>UTEKn{b_{?GR4awlUcn;zdvnhVYANMXR(;0QV&Euy(LXkqhQ;tb2)%QJ^J-7FB>IbjPikws3{l)HIX4g+y@Bkkkx#Ie;L6__9w45DPIKY`Ms5qgBUbS5*86W?7i)i(rs?>3*UDT$M`A5GFfPihDMg1vGsTZOp()4tTZrh6D%vc~Ee0NUx@f+&bD<V|^--6~?h5Eg7`JDx1uA!l=I?!f(>g4&UP>uU|fBhV@UDwf+nJHoOaHKYRm89Y!|%#bo&xlYkeZQ1BZA>3vH<8Ffky09Kl{0p*3%gEvx-*HG*o0Ej-@Hi2x4v^8cOpi?VXB$h}ecKRsOfKEjnoB23es=L=FIYB;JvVQ~hkUQM;rJ@;Tg|f}M2o(%PJz$XB8AXaMI=OX_ky0{kKiVW5TFwc5inNxEG`znZoS3At`&K3Nr_6DCK)u@_a}$g%T@C!;I(b=Qk^5CdAFoA@q=E8;B}O}Ppza-2Q8`G;lFfq{70lhTc%M(0zRB7%jEb8?8gQDv6jB-MIeZGf2^B<k*|emzrjsy@&as8rTpi`nh9zB2TjgO^nSdNo6e|B@lJM@!e)HKmBddbBL<{kD7-MgXx$ketO6Wwzb%qUWrP2*vVI~MBKrqOk#E74xgN}hT@Q1>iHVO<i@wdu4k`TRDijTnnk9W;ug|iY>t0k=O^j8Xa=>a1avQ@NV=wQagDxnQu4CEcEz<{?e(_Vv_pmB!LikAn`cm-J*B=aNtn~0il{rjC#q@E90tQFpP<nUHatw2`CCx=Bz#5nrg7G8)iYt(XLq6c)$<jA5t$&XZT;WQE>z`cGPZ9Ro&WTu0n_GD0HsuX91HXUwS=N=cuwNGi%^2(`>M>`v<;9=M*V=J%JtaIlG{!NadJ1!2!D&qk2gXeFoBn>c(7eqUm#82`dK($Iddlsx4%cTX9fG@l9In&!3N2w5i&@0;Ngg-QLY)pTF;L=Z0;rDzg;uw$tXk;RS>oqlbTImA`LQ4}u=RweTaC*vrd@U!SmJAbkwP{SHq_%+^<y#!$Z#ElGeqR13599B01=2`q$K?*|4z4&%TF}hmIFul|%T|jS2Mf_!yokyO10t<g8_#^(q=VC798zci&~RaduamLr7a<LYlKPgIqC+b^Kls5keCUH00Nfya?)z3r0T9Pp5TbUucZw;X+x~?Q$lSEyFFCtKjNPk*_%r8zIRr-BHyeasVKHDzv{D1WkHTCG4_qx+8dMilRh2g(g||^Sb^-)521BX--+`S3DQ5Ht(rIZJ{tWSQrBTR>yJY_S?nT60-F|M(`A|oG%Ny=GA_&1MV$)U$u5}C+`?r;H{ZuZw+7Pm1YZogKfwP=cD`p_e)8Lk>4Af`Sdn^Ga{^nU=y*A|;0Jd=hZlVbB%&=Ab0v`l&oDRQ^TJVnu2CHwuJC=UAv^+4be_~O1*QwBPO@D;k-H2Q8>K#}(lFgrAztBbmX-JJY5;VgjTnhxVkynYg?!jBG4AD?_3CV87t4Q(L5X;8B@Nz?GRgt-1#nFVI0Kl-;9zQb1Rr`<ay?M=kJCv0~a-*j`i^K{r2dBxeFADfId`0(|0l8(v1{_Cuy5JA$PV3~C4!{_W;6IHSL0kPnXj#!Dy0MCl`fN)CggAmG?LntthUB;eU#=fB<28#2EX{$1A{pa!24l0?s^^huJ_y2W&#}xEhs&#=&y<_MWr~lxeE?KVI1yX(^eaxj1yGpezEIq9eQH+{d=s_i<1RX~ym~+|iXvk*Mshz^?W*%G!94o$Cik7PfUA#`<Go@wC&FE9BEL0x7B!AxV#2!s>zaD!@NeM?BZ`F^SY!qj<fP{@OqhF=JY#mNvyP{_1KU%$Q(dAOiYKW@$Fq_P7qJLM!3&>L`h37^=0yZBvMV%CJG~7V4Jn+s5w2NJb%CF0B0<RPvyWrNs3k}A%HT*;1LyOsyTO%FTvV4l`822)La;vEWmHf!>Imyc=1QPsnP7&!(c~=}eOWnm9GK)cX>S$f@`8*YtS%ziApjI}#50PL5}fO2$013uaad4>Npb(iu?4@mtIWNtT*cFRvQGf%w7;qjm7e)iHdB{B+EPGzQ7$NG-0Ig0>p!DSp+^3!yW&*PqK^%HKkEP8oF`w4KE0*7&lbap@uHtJC%~`G1oz$77T9nIh%AvWyVNwZ@Q71{4MQoWIw4G`Fk}vkF=L-Z$Ghk9xoA#(8SExh;Eh4Euz$CIsd#hJ-k10pcR+&F%CNWY1>Z+iX!}|ehdu3=VE2NwR$P7tpZNz#V+^QKQnmu4KQzz=a`ML|#b6VSxv|Ke6gCgf;&@0i3_hgpej9rY-<o|gjQN0y<()e~1))ueXpg+bLZ1mWH(yE6T@Hfh!QiE{6!F4_*i~3rO~xZP9=V06$sFwYJD2rYOuqI;jB(5zEca79DoK#2>6!6N>Z!Np({`yvU)mBaS8cYPsEeJz7nw;HA&etY6&-S1fgYy?sPloSA*s&T_Bft!y&<)_7UPcjiALk9uRC!wN(XNrqg6r^G$;J4KmVUx#P5CrKS*dl+i7gJV8`?2Z#8`3x!n#d{=kDs%U%z@=*U4#S4P4j&1dWk#&*R@GK?O&z#4jbbGX5F$<|w%Qoz^~M76}G&7b-PA<-gG^b)GB^M9bA;9hq)?JZE7?}!C+c~dCWb!>GP#WtJXvX2pw@GBHQ(Qc32zeL~gH35Tzq%plsx7Gm{*Kr$AlgT~Rv7fT%q7_>!+T14fnaz~bM$j6+pAK>U;f?CbJz$&#>`u&)kv8@4Y3owc5*&MpxH1=mR$tfIeI{25%d)jOe>5XMWD;eCCjyjs6w7cYupuDnuksP}Ewp^GU<c@!&_OxYaA_#gn3mAn;kL;7wlp8bZD<;ZSkIP}mLq*gD26RwYXuAn)--LTNPiUx)J|g?W2_oLzgDKIM1!_7Y;6KIJeTbS)$BmoC+PJZP@s$LYjamY{~?L?)0loF-Nkn6YKan8;~bolxdij;&7W#Rkf@tx3$0kOL*_KF3YW$La=86~l+P$rOLH?_#ET9AJrs55@0qhnWKiMQkH;iT$6CanJPjbZea;5jD#$3E6EF4u_Eow?<9!zkU&GqoW5U=QLDavOikD%a<R+_9a(JnWw7amuqVNOn@9Id^Pj^kB1d_9M#tV6wa`>AaLRi17mv)>Y`^W>+TyeMQ1HR#-S1DGKx1D{}ehdD{?ICCf7F+T9FdIezo{Yp5LAm1No6+SEt{G7W?+<zZevh$alblqmmjY+yp-bBVWF3~5t2uYLidnrR8Ha-fW{c@~yS~+Xd!3jlsqPOU0mTsm6C+KpaR0&}78u!wuMl7>z7dexIY2JCIDpu-hT<tPrOTL{Da`14Vpx#tE5)+E@Sbn_4Yc*m7(XG-O!bIQ*+Wetx~f*B_6p>Q8wq9l@=}g<uk^M05d_)IX<2=g5OQm@TR*DyY_FW2Q2HTGqL#&ny5uzC#uK=l^<kKzZiofLR&N)f+>IN3%L=Xo#3>92WFb6GC2et-9vt1gmQCiN3@P*=mPEs#WDN-1FNAwDr%HI@61FnuW#Ebq%>=&^<TJ<X=9Qk(mnU3;;U%J4{G>J?1Y)f1F7ZKHa?@$Or2$1Y{lj;shG>=z8nLmbL40ur*Z&F1yO9nqopHiF&*(Un=OF{s{=apDys@>TpV+sL^cnV~#6MS`y(N&Qv(y`Z4AF`JEmw&otLXFaIhfN%;j;Td-vu1z+)qa?8f8BHf@wyvo{Y^}Xal9+{kAQ{%hc;VZ~}XJ6(0|i#kd37L9RnWo(`##*z_EaR?Q7l(78lmH;vb<%cWgRFO+=NN$5{I;e{+JGqnrg5P4NZ8TVBcA4+XPly90(;Oz4|g-N=g#Eq#8ispaCE&O|Pa~3<7J(D@eE@fav6&&C8RICsnEod_;ASu3sIK_e9<%GxYH;XWDFKaX^oq-hLcNtWo?}3xWQtJgn0sso%{M4q(jvqsTTDa)`^-cjQi7iE}N*8gt1%*W4TK>}j3JShNq6J~NY0&LIa>)+g+&5|Y#e}-LN^gBM$MQ}dtsPwYXzB+lnMp2?yq=)`6&?Io630+|Z!%MCYL;uTazGyiKd`?|@d=K71c*7IiA|$uUX`Py{Q688vUE9dr|L_P-!52f_SgXYAQ0{y_hZG!X3~S0gdAdYDb%&xxd$`(hq_G2*CjNS<8OeaFP)qAIi~FRk|~Ng#PAT$Wg;VF!gfDV({8~4!GHD1AB9^rMIlJMNM3{15Gy&6eK60fyv_H~9tuzf%|xHVSIDY{lG^xtj#(x@y?ALeUB`i%Z<qA)tv2i2sKf%d-Wz&XAKR)$7p7A;K>XMj2;li@SXvuynDbbPj>28IX?0|;t@(P~`GBb<cl$A!E`!f3m*9y9c=#mpC$Pmfak)N(kxpr)n<u4|KwLvuzvd>v|GS{Sg4%1Zhn+}T&s{fWwGz#2atDleOfO>r{|}~X8Le@|(-#LQ%9y($?BlYuFqz;IHswfzDY7;7)SlXwXwYyj5c?rvse=IKC#d<7;5>I2l*5R=>kn>Hl0V1R&m{MlM7DWCCrQ1xv=X^$lz%QFi*^e^UmTM*QVkLKkkY&+$Q@|c<O930Tg7lK5g-&x`H&f?ep9kAv@g)AnhO}DR!iT5UPpRmbj78r^!WE-!5Cx7Y;n}uqLG>#cYYX*F8Rf~#Z;KI`rkr6u=dy-%9@J7xHiNd4xyM*Co7Q<KGWsc0(uW@M4i=o39xWg7J=?AbKMVE__~B?vpU6+;Zluh({oq&&5hhDR6>GSdwCC*ByQqh`@FPWgmopIyl9s;QZxc4?1q-=GtrefiWp7s(XB~T^7C0O`z?H!C&Nb7({JEY3;VlN)eo9y!BgILpUSRgplX409zi8(mV^F)B62Q}*YG_AhM1|SIjoXgFtY_{#@6KQ&q}^z$o{6UcAV5i*i1z7V3P6N$dMSVmNk{U+8E*TE>ouw@VVzSii8vG{ZH4X9;p;eo!&i%U)Zmaqe(_HJg7v8&qf}e$G{;L(q3eRFsE?*^VXrI(oE!6xL%hdgK#$*NM(gYUXRDRC&z`Gn9bU0`V|Kair7i=$A%@xFe8J=5AF%)oC3R>CmaUwM$K*_^r-WvB@97NlN5@A6v|hMUz{9v=ZH0-Y`M3PZ>e03LB~DwH_YdV@V%F~@`50}&pH<EJz$%lkass<8%vSDX~n1Z{k;v5ZVkwd^+ufd>djsjQ9QF{*_ZuAB=6%^KNz7<ZtD^7?F`KrL2bKrSLbZi{9a_9dpbbs@o3+%h&SZ-RPq&9DEN$C@UvN>#JuGJD(TUiX)!5c77pfnMdbDez7zcS@^_>GMCQENU0`O~v_3HRxI!pRMr9fG@2gy_$#Fn=r^7>mEWdtPHoc86b9X^)4bRfFM#d)5YAGam*Y_9Ms5Sgr<l--QKfc3R5H&n8Rz?$#L~-o$_JR;|X6Cb)Ab?URg${cAIg|2Dd_8td4^3nVJ;un)2~5hami6b3zLrAJ-{+ZU^AqB2X9<FwkkNhApWprZ-&*gJ3(BL2I2vitw&zU8Sy0$0k@if?2TZb`52tIgkgwu09ei+%ug;RDD8g<i7GpIAUu*jLt*v1Zh^Urq*I~%5NZ3>CUp1`5EaRzA(e8l0ly80YhnJr^!xoQzz#%m;y#w@U2$7&x@>pQgvxQpC#!Dh);FA6oU4!T4kxs3=Ue^Yj+f}X4h6~65ji<)*P&wIB#_KwD<v^5pD2%RVn~nM_TjD5nugHXngju>n3C>D&E^jv(GP-#*Rid-#D3C?WsdB6huoiIJ>?bN#=q*nCmtkZKmzIikR3`pM0Pe`1fvaLs_r%Q&_kDt9et5j7Ra*r8Z%s)4%|-#evg8(vIvs^%u7V5vobDm+qv_hq(@IKUDD~0;oP;!mHCJ~?rHnduCgh_&(7*-1xO^GJCluq#oa}&a0(3OuO_MiTfm}!J{zLG_erQo8PU{BOd441F<=2((KR3LVw#^@D!@v;LJI;NAhK2-Y)22=nSAx{=jzz}Dr_-s%SBMCV#XScJk)sZ9heoB7Xe|6lbXoiKDpBeBFwN)m{A(N*ij|6r?kQOQg#A@0!_)Ld<30c;8qS^68k|O79D)UH>Rw1<puo%IMVLoNu>a;ENBCY`L@kWtP7N}ePDWfcbDv5Av<XRH5I@|9HoqBm^O|EOZD?BvIRhKvpsq>YVqqzF@u9S|F*_ZokE*5%2iSPTELwAwQQy&Ls|Gi{Dx-(D*w5DS%!upbdpIP5m0HNVs3uB+mki))^v2J2=()-B^Qim_7c%4-CDxHLp&~)d6r%nhfb)>cnRZ@b$UoQXR4uaw7z756bkn&fB@-@41H`hoA>=3m+$gXe{w{b@=>uX>E&VG*_8q}Ng{V9n+5PV&FwZ+g#v~uL+pLCFw#_EDyhbf#{9Uk9fl^cKswX&~Su7%cpdTRl%$0JJbK52;+u@6|?kt|G@GOi7P!mELfEdnn=fgJH4rqkc4;uxmm3L-03Ms0*^LCP;KfI8Nj<44d7@E-n5sGp++ZfTm-T9k8<ctQc6?LFO83I9Nwv<2!jmAT<#y)-uV;p0hB(O{9Xl@y0`%DhN_?i@t?Zc5KrVLyYv0!?bB^?POirW$VTKbI<eji04yqa}BW%w)-4N?56=a`hbap}8C)PNhsB9-XMUV#61$zOdV9~-rCZ`s>pWl-Y>azLhV-&)s<bbixMFS?n9EIc7|DU(=RX}Hv$+pA9Q^%UlgT}=OOSBe3cnC+p(RzxS3spf0|a@bLbiDi<={Szc#Z6~d`<Jqmt27m~?$0tUA@^BjMw$5`^wdg}9zB8dA^eWhxP2zsx!T~HtN*6!T6UK&|`)ctDb0tk*82pP#hnl0Np?L>jAUo`uXw9j=d<wlVc=zd|{5A(iq<-`=Zkx6DLJvyQ<DV;z;p<K;8nCk1Os)sEfrhnv#b8e1Hsv!Q)01J*-B!m&o~+HZaWs!6gyv|2^w25fM=lliOBBoFd;<W-C_hWrm)@RO=T&l$piE1m0#wl-uS?hU(8c0Py)&o}HM36R3<m*F5<aPvCO5jkxn=ST&Z|LjY(etyF$pwqQiL`Y)b(ROH(8yN%Y<|9R9BhluTu5@T;lL#W@C-JL5vQLS^0UuT*4`EW9#;+kbAeQL)R3W%KZ7beY2B~A}m1@W&#i1w=w;xSL=##l+OM+KzK3wXLxz76Otm|vmZPmQCwN}WXxOPfiW6K2M!Co$YHK;Wpt9i)eKaQ@ZiOuaWCLe6^1_srdwGh3@<&s|92mYKxFZ!(;OXYv`Tbj2V2geQW{=p0Ohs!57thY;#AlB&PT$vMF*=jfW3u?>D-~8eOLM*WuGfp_BF?)j0R=^RY9_-yD{E<w`nqVu;&4}1rdoV@X6V(U<A%t;GFFd$PC>+cqc3qt*xiE^@N#QoG3<=H)*fn0DSR9_t?_Q(8k1)VDjFk(yP<EYtu}fqrKw6+k(fo*hVaS1}uY71PF1YcK)*Q!n%`ky1>^0hFS~O=};TMXWvQyeO#Y*yyItO&yup#d0VkbC=%){4OD}@V3K>)NEQ*@wv+tizXpNzF=kB-1R)Y08xkDE#k0g4d9x6%;S03`)x1aSi19bPNLnxns;@au`%$04q43btH8~nbD0X@z58F4(%uo?ycR)6R3&_T!UtKlc^}@#Ur|0=xIzgoa)6sLT>Xrj@B31Wi>3RkTr)I%3k1@tZ&GV>~#Wc+oWrQ@fi3@?Tk?F`j>i_s{PpKpH;@{LO5Po`?*!ZvYXw22PM@_-3UmQtO=bOic<h!YXykW29U=5o}0*g}}!Wl|<cb-ND(CqwWrV)|sN9GpM!^*Qr*5>Lmf5P&^=6xQOU=a^kN=w6bHf9WhQ*pU?Z7wh#h%C|S3{)kUShyHhfK*`A42)QKU;>{RK4k-XT>l^8-?=D++Ey~4FnT_38I)y%Lg}~X<x#G}O(+rYDMc@3P#YUWKre48n!*Tf9CIZH!Y8H|xStQ+C+TVLc8O2Y)hqoU*DVn-BHx2|IW8sS&W-8bEI~XeokNq#=bx|ifk<^B)$GjeE$YithJTPK8xy6R>-Nidb%42hrn9-RG}SO6k}p(~<*zZ!ZPqC*&j}OvTNuqLq*pQ5OO>Xn8GDzOj9Xi@$v5rJ&DR~nz+UrTn?M?frXnGtyv`bl;1l;Nznc9rK*iwN{OIGm=4B<xgA!GV#7xlNQW=Q*Bb819j;*&Sa!W?7xqxi*Apot)u>lpdF}*MY=m*jQ$UK#s-s^MW#ay5}k1Y<dbSe9Yl8%cWv!?FjIjbvsg-jPOf^=3tUDwIRLhBCX4eh~~n1tt19J(#BMlHZ>19|4+*Q;J49X+*75Rgfy+AwF-1IYGyqn%UI@Y<5lXNc7s1e9i8j$-e=v|}{_lRc9Z!ePSV+aVLrpw-gurvL~N1qJ}lY$<UiU<w^~HQVRWQh{SaXyuoIx5CSs0Z<4%8u9RHqrr?=ZAc*)Iy*u{r@G%a9V<?aIfAgLEud|_4+`Wd9tv1nTeB(A{m^ux|MlU=4dWUkHm=RQN2|FHiJs1&jY^0!+{w41aXWjHCJM+Rg8|GL5mIYFWoHnx@uDbNFY8h9jsK|i%Y5H^C42=CsT@ZV8>FK~&jWr0x|VmD&ThU#P@RZXq#ms*`dK8`boa21Gs6a=2}OdAsG9fP*UzanIMUBMVZTQdS&4AN@z$6Sg&D_?fc(yfU_T~G1>vGh6osh4BnP+90a0m8O6^n*8XegIBxg16_Q7kZRRlp&Y+JXbo`_b)QUjtgYOyz7@hWOA!anSU;PX0Q^a+T(O)|6HM028URa5a?D2+_1^{#hVZO3*tYvq7C1PH!7)lFk9KIwd)j@`EkI&tos77o7fcm_dm=%v;R&hT!}7q!i~2#K$E2z6{p@4e?V8hqaL?e+UQJFN&C^ejFnwG@_He*}&5W;h&WDPb4X_+Ydj;Nw;n#X?9()Yk;tPh6=21M{o$71rVv#WMU7HESaS0h?Y`MK)WH-qAj3I5if4npU&;TX^geoFZE?;y55xK1?B)pnkX5n;wbT?WlRkXv`fW@yF`3wYze=a)_5oERxbM{q#wiw3$i(O}IwsSbq(z0r-5x8W)A~r>Ahj_POz{IyDQ8fhvMAsTMAZ>BS9+L^L}*p(#8Dx{D}-C}5I645^0cO@YCnEVLqGU_<-3V3?gA*wJBPn%=<q;o=qMTt!jf<1>_fiE*sHLmaz6QVJtMH{b{gZjm)SjmzYWq4frA@xfzyl*n!$-MMgTVJV2OjfC1#c;)aMP_ynP)QxeInECJboY%t^fCW9---r;<bp2E&Cx-7vLkj|sn3pbOESkGyyYWSY>`lIEi3Ik<1tu=#i3ha!o~k>&k@&SG{old~v~(J)Th9?VCx)AQDN95K{mw^lo)+(g>N6b#kZD-&UsG-(i-#Dh%Q7f`jHk{SlR1T)0Bq_la!WsXyH6~&4<<6OC4Pp$enEsufGv0fS+hyCS*k?D)Eva72bfXzaP*Fj%i|!Y23;*p!L)3M61F@OVoDtJ(R&%@#;?I`2qJjLf-H`9*RHCi%mPG%W~gV=TZ4>29UF656JQ{o{}p|&?%NBTP?=SH0E!t?sa4yNmm!761!^!C$dwJ;AmRbt@jARJ`zRHU!0O4?)3n>y^`xyM0K<WRYicH;HBtmD_J*R+2paa^YGhfNo_lN<AddJ0hsx5dS|msgFGbmXdGCaFz^ZAdIHC~LlO$4t*1GIfyXz-gduP-xajlZ-HW(8faJpOF=GSL2MY*~ON`oF1tU|lZ*+db%UTx83H|no5W+vTTwpvK6@NV<G2aV2si&s_}-)(tm;br=s%bZ2AE07-b{3XCj44gpH1HRYhls2qx8Dpf@QJWXD8r8?=>^Z(-Ta~)&v=7=9NCY&z(bP@a2r$axAHEN%<cjsJBxppYC&-lEJ}8li*JMv*wuq_lMmrLj+rwq;XiEEU)f;G$L1jipzyy0!o12IZ8&HC766ux4zp6>#`^YACcQe$p7bw_b!`Zv5Bu{`&mW@)*+%ox1f4DkD1$H)Aq>|1y3kxwe*rFveDA;q1pOR=-ZIjxv>j@Z7Co0FZ|8+nD@)R2IeB3%~5gz+A@vRq-x<B9GgAKT*NtgdbX;yS&Y~LOSkA{nkC@e%AQO0z+^&oP+DG-@{*3ZZv!FHq+H4?uF#6aIK@11TOVt|+gV{@@#Kw^z`grbzRpPcPYny(&c7>8e5ojeb%6-a@LX8m1@Yg<|Wg;SnDva?|%d}~Y__hX%*iu<<j0iWt(B6y)Z*{kKHPLBFt0K}j>p6PT%RiO)_;8&*5O(gnX3YBkzw_9{fMkb16{!kSx+(NfvivsewGu*B!5h4zGhnm1b^WRBFmXoZ@{g$0DI}ZCzJPBP5<}}6ioYoh>K~SpPfa*Tkk#*1sY!)bIgH3$5P@%t2@$jRPsPB*Fyci%dNi>;Cj7Ea?cu+wlT5)9>>(=9+i6hq!^|dQMDqrkUh(uF7*67loFe+citBEN;FSQIJkSfnV8umquE-(31;}kNb=cYOtiot9^m?%kfi59PYo@L1i=gVz|j40!^0+Z3QgT|n`K!cX!FkVqbZA^2gXF1jFeMUM1fFL?!XJHIgW#UV!G)jiGvFMyIc0`rrGeW25C)ykNk5CbpN6McbfDr(Mw!=c}&u>;Mv(j4%=G!R?!h2Ph3FshT$q%)3cMP}c=zpu!BGPXITw&le#ut;Y!k^s2wK}#=Y|Na$d3n<Lp@wZ+r`2B`Mu9rB`XLC!&0t10zur3%AmG{P-Kt?K=tcMwh}X)a8U)(mwoLv7e*-qb#yA;_nw!E*Pr5M<;ZAztRAe;}nFCUy2rnGqXroVJPjx0=-9GP-?XSyfpU0+zHvw9rr=IZUv#&`tIa`(-arfPaO*bWCw8zzj2%s76t$g-cBOGdl#^HS3Z@VrjWSLCZI%LL7as6O(Pw?^8S#5$Ab;joV!pjKKn>`4gIzEdFBYY8SmV(C#A%Q@E_rsC8S-hMC1U0iRNnvrR(PA`_8m0|>UmNh~kCQ@)mguBj;!oe^$?WJ!AS4YCV#k+rz%T|1(Xdh;^PW8+c^^4$LH754B*1#CdBr61kmAFJTC!aMF#wr)6jMlznfd1#X}7Prih}<%l6~4vy#hpiurqbF8|5JCeP(NY<Ov6hHwZJKHlxXTIy&J#MWh17#8Z4}u!PbmqI~JrmHTzRtR^D_33KMX@6bM{?feR{uxFhZr}#UDGmSR#5B?RY=5yOZQl0Hc4G6uHH`rqT8Zi4QVby`KDgdzd!!*X|_ef5u6Fy1jCm(`EVKO~C8pdw(>(YG`uB5PbNz93&P@Yia8-?>xz8Qg;V4c%tr#B<UmAVdejk^`)=7@<9kBeM6X-5K!H}?hQMSe9k(>a}(r9!bz?`bxrGg#7PkMZ^==NE}-md=4JQx$kEnLdy~3{GGhD)&pjQm`z}27oh{9Du-=VtJ|=^zye^YVZ^C(^f`^O2yXl@H@iVtwDS0$UDE<8ghm-Ty?gZ5N=;&b;SYHAEYhro?j3z`Q*@yOh|_9$4ldGr4WylQEhVxn2`>w{Pq2({e4@54^afWtUG^QHm1@(M~z2|%SrSZi|oSKIvElD0{mSxIOofI3A`e;!CaHJ3*e@5uGM{*26P{qk`>H<^m2K`u>OMA+GMWD8=u7(4a+i=TJ3y8R=r(%X5YDs*CmaDuZuo0i&iIU6uB(wN_AvD0uZlVwrl}42cn|aIwy@1w)xjNj}LvowYldJVY7Ue&ms;A70A_`heI}NsFM_H0MW65uQ#@nfd~2L8P_#|WAvl~Bb$Oo3O8^6WIF@E#&fMw3vEP6G49|L;lmt($F3BfwycXy4}j?5FDcZ>ksCWWfyX2jUy87jQ{X4V&wk_GsS0FpEeJsPq0?BfX$dFb7k%dnaOcu->6?RfC$pIwW*-$A?9w~zF2bP5Vl;^~N;fD3z(H#WsgAm_jVxl=lp-Se!^5O!7Db((kYto12eDck1A?bV4sjeW9#AZi4jC0MU`!4K-aJJ~3b*dEn;L<IQAdLA*Wb`|s}Wn*?6^dn6WNmFbvx#a2ad59)q@e8>25q1F;_0EcJCccOb80xvBctjnEMIDkeXDrju*slRq^}M<UeQ;=}E|RH&a%!b6a{~^PCBNM3Ky!&q1evfg3%pDb53ek#^{_nT;qP4bY@lH7NU9k!B*@+&JAFzK{(_S6-hyRY=b|x83%j6tLAS5Tidt8XGdP_tl`e6_dQA9zE@x5qst{%o2>1RAEkN0zJ)QaadX&9eSgi2YHTYsDNY}bJ#hr9A`5Q){to`J<S!m2)4*9&tvS~c&j1G0D`oeiE@bFsXv4`rgpWrCWx`7<JAZwORc(pRDHG*YWzDumq;i&Nkc3WfS%Mg&2COyQFLoBa63mmjZ4Hf2P(z5vpMU><lxZB15IBwl(Q1t^>j$T46}f@Qo(}2qET4seVo~kM=}4}+;#GSF^jgDXL4PvI1I8U^E#B*lF~78pBQ<TQSut`Rn7I0Oe8Er4WXMylHnB?GDpI?0nel}%%%JP@@BF_Mu0rXVt`djsbHyOM*|mOHhHik+1J6Ga<-1ULYIdG=Fu75$mnWy-Efk=i70Q&TsTH2sMI_6Hqhu8>*RRNYfH{}Z)z$V>eND;-6(bZzaj=SPBNTHvG-uQG+;=yf}`6l$kzs-&mJr*=pdsuDPXyg)?6VA*r{%sUmUGl{$96}D63nom`jKgI~X+v-OI=&Og1qgYawj?zS(B^fRO8`La+iqX^~R!fR!k@jUXtU5RRf*Hj$J_pC&yrE35iRwSd=yGQ{?|V<atym1*qNm_kV485TJEEifWQ;V~`V1xFnqI4zFV$$rEX-LVQcgGZq-T$!P=WvNlP9#LQjJPxdz6&*2Xi4Hg(PgXGIeTjJ>xdYT^IX^EjtKn*M4jXVYdAiNsW=+V~9(Ejw23GDn*Xc~^Tz@Z>hSdS2Aq1a3(YuFEGoQqTKY!5p%5FIP^jU_L4kcUth&qdY+U7IY$0fQjMph~I6JAv5!z$YvsLG=t5f=ihJa*vV>J3t6(m^!-Nd`~EB&X_(X3?!_*U8xLwpcuq)lAFQG$wv6Lq?U&<bC8IDv^OP^{DDAM8eVAZxKcZ*9>?TH38?{7326>Md42&zo<rsotX%2Rw;tLc(7$~?4mConn~o!<O~wh;o=X!CFCT?O${7^RrH33oOV1>v_u+A95c(l4_ENLEkS*P%0o>mp@%Y$<pXc6sq=u;D!y%o#uYQz7Bn)7C*w^#E(-6*3~uu0E@h&HW=iKM172>fJ{-I`)lP8@92Tr0GhN}8@%Pdo?GNGuP4asZ4E;c=B4sy?Q_jc#uAD7c20`AC-Z_~oz%H~)RxYujKr6I`S(pvq3_24~B&W}pY+?&wuW-&SLcoupWyWAJY#3hbHCpypclA)2W&AtIrLKXk=+qGo#Px}_v>K{yw@fC&zyKRWMI$}h{S~Z8V4#a;K(-0TYg4e3Vr^5O)<+cB3R}TVHfds^fte<US8>=*P0t1va(+sIEK{p<20-=R>jEfA&dbCO)gPmobh6AC`7R{5gWx}KL8?S@2H&0tN#;h44jTc6kXX=TXHV>*b^QY-a;IR7<+~ll@@hSRN*8E#dfYQ!)D?gxGKf5q$HbK3c@I{32EX)KaNmO{-KdzLYjjh;LiTE{@yA5zvNZjyuwE&9pi|8iYe&DvS@ck8XB_j>|Ko%PSV*=lV0^Y)$<1rOnEX2`OunD1xrlm9n<XDstIzh_k=EfC)(gViv~!8R{mZoPF?F>REvcF1mF6xaf+}*-{?4Cu$QSxt&?t4q`uSWHfR|zi?umO`veufj;xa&Yw_1xYesXxo`?@Dcp>Tunyhe`(t}X^^skbzGzQ&8!HmaW8l#9?hlg1f?o&Tm%WIFh^q#js{3U{ijfIsRi^f*G%bVSO2c0O{(;&^4>qmjgla>j0hWex?KyObNhfz6k~9AerOsgEOe93`Aj^PU*s#zhl5cTbtufXtQWJbxjTN`)}$o(nB$o?K>t!@*s(GXeqKvpV^RMuC8ssE_cVsB45Y=BJgQ&t^rUId>}TYp{hnaWziv%Z$VX&&k{qA%dt30lLWZ@^I%$lUjSNgEnibr`=EmN{12-h(9gR>UdX%fAW2HP3as~b6Z4mO|mD7kw>x+k(kJvm)@q>MSq54da%G+{33ofi$-X&QM6D17VwHC;MC?=P}r&AzeNn`eVYawc5KzW3!5@GC1s=u=bpeY!+OML0&@U*0Ez&}&Dq;8vlCl8xB2_Jd*1x)tP`fPb3Xmk<aRIpy{F&F*SYuHSDtYFHFacFeB4FM|LisS)X7`or(?_A2?^SB=BcN4l4hdK6E)I2AKR~|1F^6U1qxYLCkF%yn#xd_Q3X*4E}2*L3*~_+Wuj)oG}IJ~wKNLAl5I50$1)v&h%g}mmu7+i`4BL{Fb@agP?^Tb1z)6DU_=5gq79Sx+pf*;8lSRz_c$GiBcs3Fvy-#8)&Jl7TZf#y&XxT&<I8>P&#t)H|B~Hbuj{tD%C7n9<T8;{Q~N0{H~(^HCoWFRQIY%8CNH}Ws1sEwl_E+=H8kE>4XIGpuEq*fRYEOnHVB|>6G{wP2O<zi<LQtbnrfgZqz)3uMQa@l5F;cbDkB2XD3TGyL?}PswVD07MW{j`?8bD5jqlYhspwF-opa~ch_K3%Pw}~TZ(lDOFnA1HW_>Cot_JfBFb>CYl;fdXxFuATym<%ZBv4*8xt%08v6}gdzgd=TvJGOU>j72VF8>HerPtVspI=vv#-d;tc447WA~)$NeErj9r)MT<Q87`ZaCtZnmEH_g$!&0$e)8c3sx(@l3cC$fpz8`9AYh-5=c+!JRbdUEtMV{Z&<Z&ubV@#ZRaT=)gjje|C=r5%cn2_<&Zw0*6ou+y>99}-R!4(%sIt^njwA(zbaFWa138jrL8O#IOwt1aiBJec5HW)gK}1GI0uhlw0uf1)q|gDagb!-}*fM4CE$UC#rNti9urxb&0Xydw=z(B<)pd{J4J%GQG!~7cSy7TRE3>}OKm;btcpqPyrg4%b8;8C~$c};YxxQIvv@@Q;AnwxGqz=mdGPsq-xXL)l4-q;1BqJ6Zw;P5lQkI$vTn9{Z`SXrFu5Wza$ucfXLC*849njyTxY_2B&SmmW+|OuQOkxrQ`CL_a=n6eq`P8xcRsP^hHJO8k_f5=E7r6|ooBGiuOg3)t<-*R^E*s0p7~5>|6InGH=*!zB!5~S1p)mmq7%Dg3Z2{Yxz@N^FS4n#z1*FRcP#WH20wIOORgGxqX6VQxHyS;Us>*iR#KokQfiB%U!Vp5)v;`d`^d=|k0VcbJAy_*or5VJCARd!_Jfvp0WRgYAr9BKNkok>Zn*=I@zyH&lir{xi(kLWDz}Bqd)+S=smYM{uhI&`za)6nkhI(Y~G@`*uy0RgX*A65?X{wajiFnv-3W>-uLHxlRI5=`SC@uD)`sT%0!NfVRv)s?YK=kv?+KSs-YIW<50O<7YEggpXKKTv741$SZj2%$NisKZ;i^6aN$>FOdoeJ7#8@?T9-mSl?6t}?rV!cpAFRQK{32%~{!Z=<quOw6V$W|?TVk7WGMg^SMR|;3-M-$f=Q?iI%wXoI-P(b*mW_kC?%GHq~VZRAsT51lqY{m6UQ<`}6=kPuz^kT|TPx$tyxZp#N4{^J7jsCa?iqus|VVvF^S7e)cg9Ktw5M<c_(0Lu4ff;xz8|PXLmG1CrdM1|g?rH>ojW|L9+~AF3Zs;;zngN0wPLJcd#)oP09K6@;00@rd%1jw#HQ{!<oSyG<PJqbiB#>u#tdK5H4G`B0QFl6gg7h*?xA`%P=YgQ~L^IF-HV%f`HO)bi>S>ZDFiyr^AOF_SB-AupmzAKnm->Hq8Kgd>`O-qZ1)u1ykW-gXQ}+TohzA!yn^XGx7T>fn_-vP8N6|ob7)EhKZCFMM3!)I#`g}1MgJPfOS1jG)XwTYD3-&J38iJrz^P^r%J1O<G=!?h0GJKYJu9X+-La~dD*XLoRO^c{9dy5RaotdaD{JFnAttIUjUn_Cb0zC(ZdC36a)szd6-gs&H#3}O)Y>J$wB#;rK+akxG?GkH2ffY@g66@rO7Y?ef-gS}?yRIa@J7J|q;>L_+@tks_XXiTu|5+)>Xd06n=828i+0vsQ*a7JF)c6!08hm`R#(NQe7j^97t*oOR@ut;72bZaf!rY_y?3|<KU7;pTMP+wq8-jo=<0g<J0HwT+42;CC*oVA_7G2}!3>r-boNEIIR`g+3H*CW*_PY(IP}aH~Go7mz*5hA~u<c~>D?u<pADyJ}#27<ZacmyI+1z!ou=^Q!^FepXtBDT@IlZ!2C(sBf_E!+XbzC$)2wY2EeeW;vra`+vHMkf)_=b4=4rN40!pk=gB3m8=U1g}{*li-rA^gAjJVhi=rpAXPAh@KCxg%ho=RCCuGLINw9=h|Xja;VO0kHFSGQcC64!1{cBg_WfXoEV8Yi8E*3Jg`SmNHi8en3T<vr*=+Oh27PA!q^B{M3P`WmLOE^E8jHEP{ggHlEoJKo!gDU0)4BAee6bl*YzFQv&DxsZpB(@V%Z*5y9uW=r7Vk^%vS$f8kdD;vMQ*A5l=AUqB?oUtq268yKrmE<=(mqNiWALW|5=?G2qwrg8iz{q<T<AS%(53;H*}ZQqR|IRm%9G~&<T8@|_Ni{OwZI>wt7X>z#yQ@;{Z?q@^p#_DM~1FF9dA0RQIdx*ed8yyuS2@>}DfqZ2vcOMPRoXJ8>iepK+FbeEh>z)L&?o8}Srb`~}gyw{hBaPBGlTFy6Jk8dcW*c1J&KHS{COo(0@?9c%nNH8s(v(@SSvTZ1H>Fzb(%3)<j3|7>owm_XACUtCgxLiTD&4rSo?VT&fFwy=m-YD)mEI^Q!zb7gj=9H<AUny~oe|lTh4WJ2;y9ZYb|}D8Eh1G9k5S&kM#LO$$hvD0L1zl+0dd^g<4HD(g%CvIiL%@0eh^N4W1>!nBR1jN;}8hC9kY=IOO^8@*M9+{d_gqPW}w6#;}ImOPpD+e$6=CZ&8fgMu>e3+qUEvCw_VJ0ypRu&aNa+TLD3kOoXaMZ36X(oR8a!Wl?bkX`kD+@8F94atL!Sr0iLbuE6p>WQ$5f)(z`q7Vf!>V)+ZBoStc8B<Jq^OLJCS*7pRDa4MV4xjq8Ro=YB41Zp{eaBnykQ&oc~1xbCT&ycu-CG6kasa*KjL&o!c-<Ig68#xaJ3M*%k7`*xuq!YV=q8!RytBE`ZZAi-yVkGlNyF(|%s?D8HvVntg*Dc-zGU3aV?RrF=I^PKL&k|<!&<Fne@ao`Kf%QR#V#v1KJt)#ypqp*{&!_Lv~n)2Y8+uZ+lGCO(%#hd{|E!qkt^Y>&33*1av)eP|V*~fdlfv0fP>PiO09S!0cxsX9)Zv0KFl-)Rxv%KUC@GNOeGldU9phwwS_6N?*X`HE)VzdTl!}r2Au6icG_1nY+Z`L-wlA(~-9Mouz;1iv7T}Z(rqyc1~0}9w>NHDO<Zqf!rDiNSWz~meD0|*Mx+y!L_?pbj8QV5dW-QAll&G^yT!TA3{|H1YT&IMxyuLGR}o5XTZQHWWJ$C+o9$<21u)UB#)iD!punTUpWJZAlNvDGfmSnp?Ph?k1Wm0QYo*2d>LTg1gv)Lg#R`V9-KIW%794GIhRO>LOMHKa^Sux28co^q?N^-)`Q8IxS))fU-HW;1JM)mtoVrnpr_FG+3slJwmPlamu{%&XmJ9e?+F+6AR5+ipJh8z>wDAqjzpN`(c2Dj_L)l4T=8br#a^^P~z%5hPCp#l({;l?e|Ih=Z3GEFT|_C9=>DPjqn-kXS%Ql7Pe<3dx5hq&h01SfY#%$ASeAJaL>T;}-xdgm63^DT+WUo(ly5gM@Se1oMy~ia4AL93dkSD4PrEc_8S}0CE}|1TLV9iU*SLz`!93n`4Iu2-?_qP5{85Of;ZqK#?jF6b({^VxobG1(HBfnW&^nh71mb@h|`d2QZvK5-z0Zf`k-7JPtY_)xyfe4Ix8(c7$px&@yyOxhE%o!ZYZSy`eUVQbj2uOqm%haP)NsoK6lU7%b=oW%@DVAb&SqaA9P@$%6@#(uF4_%!S286jd7Bf<}}wKoy({8KMj!QH7A_sk$Uc6;6f>86F;t#ep=N=i<V`B29oik|l_o4*@zVJO~Jo;Yk|?Hc`mN?15<Gqrt~V1oGhlk&v9E6p}zSgTWy3IC)S)nBqtbnL+n}7nw92lroueHu1}WsK`PF21CzeG8u&uW^yeM85n07%Ryi=5ai*Js8P_P*?2HW1I9u_2>{{2(*tcnN*ME;grr0PZ5}oeoRjLPpkV_f(x?;=GIF;8>Ub&^MkpaC7d9prHVZ@z?$9F#DQ!e18^@G%;GnSzz<`pHRMLS1#9<?<@JQ^qAQWk+#|jI&qz4O2BP$rn;*|08SSo%trD{FK4uar#EE|%Af(JP#8%~9R(?MfFl&Oj;rL=iKDi&xkh+L?oCrjxd6j2No2NpO|5J5;FCzP}pYqVTJB^mU9d9*^5hVk^6u_c1Yh9U@y6G2f3Lk7J!6mB1^KtxZ<Jb6}~9y}t6Fvya|MxTT18rXLF-kTlvai29j8b%g8U~U%;_gJC}h=v4`o?lc2O9jXyiby;%FdT3sz?L=~<%ECAv2>Ddk}?<~3>YYUjyhM8#^XE<gmiF-=#VZ09}`QYp-B=p$_a1K?+B%*GSPIG)JZ3KQ<dXXoXu%^9{w@=%jHRGkU4C(+9#8}4s}G&T_7+P3N#K;m@Hvh9xiC<P$A?=<V+@07)yY$RQO!9LwP6*ro)oSWGK&bxsavwJbBAQf`pX_napKe6jCQ9&MTf&c`6b@Do8vb&Pj^kjwOgFk&}@u!Xu*LW8@@R0_RC2muQ1YF$Oc43`ZrII3EunC!t3m508gOB@d727)(e=$R*m)p~(`_L@AXxu)shb$)P|Y=>Zw3crFsMSTvA;JRpw~tPK{{2?9<IkU&5ICQ*Y05#?|+Fz68^;7m|HFi2c*G%7j{pjbV4o>ZxF@ES_y%>yGEPz0nw1mbg`LBatN>Ouzv0(qMX5}C|n5F3{VE@|n3%7X(YKvCwD$ASPz0*nhJMmz#fn6R~}%pWIGHJZ{*Zt_mgkl9{$Um!x8J+XGtvVH(!qT1Ikv8%VC(dg$loRxKqmzmCJ;@KVpiL?KhmJ$;tC?ZbO0WY@8hzLz4)0rd3GvClG<a}cNDsfgK8H-TGPs0VY-x|K+!^VllmYBf(a_C7&815~gX}>bqxV$ggZ$d;xi-W^DtrG7CBw_|NpAvnSkVq>L3KSH^o4$rE2jW>)BT7gpZqgbTC)P?YVgUvb54a>GBvK`crk0oI>+9k%HZGppGb{6je3{tHwTb#>Ropsb?AqrK`^;|2SIcX)wp`81YBSrj8?#p7DmIrL?i;gzYfZK4wV&cHKCkW0P>);I*Jy2;d6>F+h`5JWw)`ILvWhpK$HQwgd@9E6>sqy5VfOF&KL4I;hpV=Cn78{zwAbFRudM8PO|QzShNx@(*7wi%vvchwFCU{m?Vam>)v8+G<m*;GXVxnbQCBn7UE9&l$GXMKOlCt(B?-w^Y(BQE(-%GuOAk^uMAb~jP279lwXgTB+`qCtw8g_^F1s4Um&|6USG8L%vTYkH9`g08I)A2#wu+l|wYjfD-Lu`y!uxKX;h`cc=Ux7k(F$9Ywam`aCa|8>vHno;ddP=}*~e$BW9ikedJDOl)$Vv^iP>kBx9#M@J0jXHm!7_lOW(g=9$I3i-k9~PTB&$ig?hY0L$fpGO}yz=ANN;}H*edhTFZ>cm}lLVdaU`%JUp89s&=N9rRDkQHW$BKeM786h_A*|yr!L+S)r{hE8ovr{jTfN*)#LXYuU}Vn~8nj#=65#9F_x$1oV9d_6A@EDctRRwZ-}5LO#9j^|Y?`y=6BlW@qN2ZfBmz&rG!|b4}5{xM{82teebfhChhatdiTf^|`oQc1+e*=4Rx3p(6gQx>IwNGxw^uSqG^WzusR?Th+fjtF7s_bs}G)roA<_@rP)wH$BcQPUYXFwJsK9$9vz`-gQ&&R+(kUWth5~%(k|xrrl}AXv&GVuo3r_-Dml-q^iH-KHajfF`{zgZeFeB9$MNZ9@m~(>vp#3bBh(is>FR_S8<kJaf5x_)>OOWA=cTx_Q;xkWm}e8c{?mbhBAGz&8kn=P~U}mje7UIQm$Wqi=X=B_Z>|aZ4EmMwR^D{@4bmuT$xv?>Cz1s8Le&khq-#Ubv5O*<6~ka>*g}|x6AmMUAKB#b-Jeb!>_S58}r`ro~34;_I8sKE!+BPEwlKpxQ>uk9d@4TF?Vs6RbL~X*-G=+?%MKx$f~J(Q^T{<<IX!}y}H_#YV|FqHSeoccJ)JShsHlHYC*cWs@zHKGPzhQdv94=d{u9L<ziAh#Q_QHg~g#NBsOJ-yw`Pl$XR-L)r*I3R4lc(9Wq~AZ!fRCsj0kohu6~8E=<<E+)dW{GWPxU>hA6<cW)j0RExK|cG33#Lg$zDOB+g@v{cs`?^r{lH8?nu!#GeiHkxZI)@~dd8x7fav#UkEs@`ex9;z9a@llU=PUF+eG^|T)<U?y-Lw+@LQai=FYu2@o%eGf8%to!-Th{&^YhK=!=2jxw=HivD{*d`ni#HR~j`0>v`+RlS@6+T&tKPgjvmV;^CZh4T5Bs*$AWg<YW>!^9<WoB*{;yI?t$Wcjxr-02tyxtW?J#S#I_-IEt%`cQn#k?(71s7WcQ5aatf+j|!acjJU-=9ro*lDd<&k%vc+799Wh3(SKmC=p8I`Y2Rqc7qnr6(Lc<r5wrgmI2Y-{{=RjZr%*v$6yxce<F(_*{a=Ce+0%xrjOSl>>&p><vz<_(h-GM26BO)d4TU3Zz>Tl}-_+MC|;Sliic{j&FAp62GiSG{|yv)tRVt+hP0^O<s*X)5DO#rpAj*E;PKf0oYL%9ncO#V7JTEiLPcXWJ&MrD$E7s(sySZPxp?-}>86OtZY^Wmg|sotiQ)ZfpNG^~~R6X`SwUvF@%-`!sKfPpn?#yyecq<=U$ot95Ix9lo~~aqrr+)l~HqvCq6!ZJcP9eOp(%d1KR7ZA|Sly~};&aeejJjxm!J(abC}%W99!B$YSyEH7)V7Sr<VOqp*-)lOY2zRWk5p=L4iVQ-iAYjqC`H8qdT_zIQ#dS%^>yosE@B^s|~s+l(DUMt_;;WaCpscPR6TGqAAw9`H{tJPh*zFS7jT;|kbM(xb}*{`wAem-6ytM={MmuqXe$J=CGt?N|e%{12HyRO}{?YUXjiGNky?%qldn@v?~tIw<|3-4N&*S@st%9OX?@?qn%{?y#P=b@=3GPWI`Q?>5CmZ)pYm5hwnUHf|>)|qp=xSM}te6AUPJ2UNeySDnaih0VvovYS1-^+H_Rfea0Y<sj^)GNg+%~xvnuXeWkQ{_5lzHx0&t+V#XmsohkdVFfVKWnvHa-LoFrmYrUi}~_y&#2#TB_8H}cd;}Lb#w9X%7vHj>iunx`?OZ?o5zP}w^zr?r`qZ=<7!?u?y=VGQq8)$Z4>K>yT^ZT;#R&+y#DU7p8oVq@eo<LT7S99ooKttyo;)boL9SxWw*4u;$>Rn(_XL4+%wz$Q@O61XN7x>_q*z$_GzNE+3~rJyS;~)ZC`v|VkX~kvl}hDS=Xv9mv310Z9`r}u9x1?_Ir)mg=fpynp~J|s&B(J-n%<yJVfriT;BJ!lclrrO$(E8+T-0;|JD^D2{F-KWJwZ<{D9C+#3Vf$4F(uEJ{}}Xg@j0?LIQ;&vvpR9a59(+`@m$9^O3BfO9?aqSyCF*K;j@&1;v5!@I2Hnw-5mg-7J~oJh4H?2yN;yzt{Z>#sX2Ha3afwLxY19q(=+bV0j*{d;~Ev5;@Pv$iqk^lHkEW65>Qy7^uS%qJc>SI8n6W0V1NgL>hH~1n2<^#^O*=p#*;*dLV&ZE-WlgQiV&V0wxos3MoRFM9v1~0x}H6gPDLTKn^8CB|}OZ5FS7dqQpQ3#%1G!QosVNyNGg<PO2P=RM9c0NEMoAf&u~+Ptu?)pbXC9K$vg}J(mnD=fsxL&^DdiKAO}fCXpthNO&F!3!#{hKru1GkQsC_kq6R*$vA^19x^y5NyDj}tL^N~clJ{#ng~ORQ<><PaDWG;=VBSj&~w%IN__o7fFjK%>O(1|3z`TZ4+npt0fR*+=ojRPz@roPUH+sGn2AkEf;2b)U{IoNX!DTHViCF=Ldj3%=92-n8o~mRsUgzTDHufnsfmb)s9n0|8jXfh4|1~8I2w&%DiWN8R^+5NH;FVLjUYG`M36Qd$eH0c5u9Jt0!UGY3>v7zl3h3?*WE5ef?H>8ij8}J<<~rI-sd}k0wNN{#8dc)G&6qX8F*6iEfxw?K8TG{k%PETn$jo~gceO-2CyBnkkvt>SeGy1Q64i(w>S$NKu|y;2#8cF=>lYd=fVPG*;I&<MY2d3L>$Tu&oClfBBYB8Ok@#V9LQNZh5{G`6tG+rh@imJQ&J%U#&W5W4yFKr4ll{TsL;_MBFSvnurV^CVX-`Dpp4AL10!SO0s%&bMgu3ap;1DTJS;kFNDxFLm~_lHfTRW~f*d5u$H>#b1Bs>qO9KuG2?<HmK$H@YJUocm+(H78lyrbLFd8(FkSu_bjt(6hIyRmsqof0)q(j0eDe2IGLkA@axwt5?u;`GYkdhSAA%$@00086Jkil3uR7Z&Aq@-ly@@RA<O{CFS4A4X+7Z(;5k%A0H!;|u2myAZ^Jjo-aP3n*|Fd6_nmZS+FfhK?rMS{v5qtS2_P)t}V(gP1PuSOf22t%U6BC)ANiVg_RFBeJ%C4+(k7!E`cg#;s!Y@FwD9*f9G<WNjJ6$T8jP?AMLvcTxz$Uu>%Qo0RLbPQbOyZ6fW8ESa#<kdFJ!04)HzciV(QdO(6`BE1ngSob<*y_&e7#Vp-JKuH<?HCae5=a-Elk`F1q=pXS!WIx0g|6V@0%8$4BN!+XE-(N@5kP=87b@RCAuARJsp6!AgI7}nUWjd+K?MYgHgB%+yK3tZ0S_oRfWUylL<MJ=rYJC&s5r^62JdbB3^&pS+dC#GD3&k%tR5s@s@hybK?0;hLc~M^3JfGF6p%2TC4tMNWC~cSR4yMMmfM6_oM`VY?&UTn``Njz7g=t+E-zLmavN_Rg!XP^&Q-)`DfHvre<*@mx7*gT<?&sjF5+5es_t$@O)gvAzTD0=>%*^Vmf=(G6Vtd2?`_xLJWN(qWz=8gt<Xf6*{;*-cI!>srkcvQeNMIGez)4?&&gGJ$XS=az3U6Fb}P-2FBS37P~<j^`;ON3?L*T-J>*rzR(qrJm9pg-)~`1ixtgza6LNog=HWGB;_-P^$ogk9c7N9}^`6>?%!s#Fo6OjZeU;2dw(Z<|8GcV+Wyg3|xfjXpI_8~s>t4BBeD2Q6`eEi1ld&#etIXfpGz+Ros8mzz*4hX_KmY(UqYxMx4+bLwfjm!>toR=EB1;g+&I7dYC=?OnVhV(4#ux+?7%)RJBO^cq01Bu?I!*jU#l&u#3GzHP>~NFm{YcG_*Qb1zq74g{EmGnQ<Rl^JiFhl`j7jw~;fz_2Q5@Fg*~E-?B*69|Dn!dP55Y3`d72xIsm*+X)vTnK6Yj-{MH|-?ZJd#?b!kbCpc*Abka|z8fdw&fTP%QM|FJ29J~ovW3#RNs!u(JOv0zCT7Q&Ja#D`}2=)C1CvKae@96uCfO$?}b`SUN^S0QLP<ASwms2?;9(a72)cF^VmiuAkebgsV);%2u0tNKiL7Vqa)O7l}7q`#W!2p99O48ho?-`B2%3KON9tP(qj1M~bTn9FQYS!N7mv~qA5X!Ft3=A8b}n(VVohm2}d&=BeY<957!uU6cRkon2n;w5PbK<eKLYtgbqTA0ycnA@~AQDR)`mj%fl?<Wp-p$f$3pD_0j-+};74Dl^t%C%!}>xZ#td@t<D8WGKOU3XVScH9P{y?cPvvlwhxnk=_V3Mn-+BuzE^Mh%QfvlKB3KB@SThYCN6pThU2K9|~n4(rEhf`P!E4kfAFYpQgW)?Cthj3;^H?~Z6`^@)C(=(IRQ&$-5Y27iS9Yozp%BDWf<MPc!8M4D>Vps##E;<!wC3tuW8WU|cYQ!=!3Myrb~;dIx01vN#Ns3GY3urs~a5Me@rE9t0Eue@s17<#;CygC&vZtNa@=20VJtJ{+y$>_BR(6hn7nHR=LSpfw-WI3}i4MZq4eF+s3p(NkwWl!w5uwxkvasF;DACx)WK(We`c=Dt6Sxa6?D$r6H?{)YqSj9g>gODWbxK85$-<(rQ6kjDG#N^SzB=I|N1$7Ki$7<}T)k8!eGCg>u<uVl5k)e;B$kml2u3wH?6h_Oy&g19{P*RcW=yiuQ+9MGDOx%AlfQQt4>I4;;LM$2HXuW7bEkvAbxHgDB!2F^ARM4hFr*U`{xG78q>q!cjbS9?Uh6Z28yk2742^j>sObO;~Z4QWfqm(V49+ct<ZYi*z&+&>GI)U11qSocZ!|~3B9jn`F%nLHWcx?&K85>Xn2^oh3%y-Tz{lv@*9-*_TbS5N9vX-x?Q8KA!LPOQgY+iTSer>J=cBp`&!mVhLjqa(V<qcKT;KQ~HX{6gu+Pu6p{0u>Rp1k2M%%aAf6`FXvEGkh+b!DkP+P>bKns7$G{Wv=GAHMtu48uI89|2KeLG_x|!q<`wh$O0j!2I+uUHDcsh0mJLG|7%rtDXbY8kPiM9rS1t?CJ`0ECKXh(~Pd7(>jm`j`qv+5@c`w=-0=85rHZZPOv{WyBn5m3Mvl-sN$uzgqo)W6`Zj**67DeaZdcSa+YX3^1)x?gi$pFOTt^q^9hJx67|zCWv7)=O3EoO281{1-v~>wR4tE!M<eSrf+hmoLy@sb?Qt`Q$LtEgaJIgf*PjPQ`p6@QB-miCVDYn?#VLfN7oRz4Ao&4^3;_Z3F)}jPUK9>VO_ctbdH<OEm_V&*)ZQ4u#Y-aUsm0b8U52BAz3$k0##)5J_-vvz5Ch%p{2VHLIw|cEhpXmtg{t=_p&6brO^5dJX}Pik%Wc4>>i`dX8(p5^MX^e#>cf16de0c8;S<YZvdK}pNcNo-kDwd9({OG=aX=>bHB;+y^loP?SqG3Ie#e;*^of+j^3vr;nu)jRUE@iCe?PdwX`L`<H6{b569GC?9dSBeU{Ry^CXMgEm6)TWqMuBQ3D+bcKu3pv#y&ftqHHvyn4Epj^(unTzjJ{^gT<L;EK<bBe=72pqaiv2<6wCci(1fJuJ7X(NNi+}-+Qojn`>|;=FeeaC3BPn6R4TAQBiV3C|oUY)?7=)YjQ&DMSnL#ZvCLd?3!kC48W)};7YgB+SXU{UFr(X3w4v8fjrqw@%H|DbB?ERM3_&DQy~?5Mf562pkgVm<H)ejElN!5OSYf=i?XN!f&;L6soc&|s=>zw@u~xWJ9W`c5H4v`K-G-dN26b7MIc1`GqEAGI3NMX9g=42FaYAYW8ww|-T3}5D!6Nx7ibC1dq}t@T>-OBx@bU+*zc6_9EmlP@Notxlx0!|^%)NOPVYzMI_5a!pV=agPXDR$B%+?AJySDF0TVj|YDO7BmC5`FZKJ8`t%*ma;3pj(%u7H7Ao~=IOnx35Cga4!PQoi;W)Y%>EO*80RE|ZVASM(qrif$G`p+NPl25Z=de#6?E<U6UIAC(qeXYwc820N|Y)O0D^SSmZIwDm=ckQ0b*i+iC*Hd+o>7sv%#<%1$-9<;j$T-w{uo<fTWH_xjrEfQsOz(9gdtoCc6`{lF_p!*M2a&u@w=g4Xe*3RPZE9g6Px2K${^diq4dfJZqn>hZG8b}$kFUCCx8_K3cpY3*rEs%-R=f2S2TomPz~2@PHCphQp|=qKRJF%qo$jK&u)ca)h{XJ6VGq~kFq|Ap0EJ>w@tP45^ZzqJI4SEjCj#`Sw5oayH3L{iH+4cbj+5-OHrm=EG&%?W+D_2Z1>Ee|yp_qHAWj!p=R#=)AS{_vM1>1Qa4QKj4Juk^+UCsWOWsV%PjgXCJX2UkY8rM9Sy90nUtEbs5WUA&wwkAZ4_aF473{!_XH}IZ0VqkrB{;~D!;xRYb~5A#%6ibCDC_{m+)}KilGc%WAhpQ$RTL5%967M^(ew)QxR)4BNSDjuo{2uTg`Dq)qS{Q=Pe}+AgBy{84UN14CYL4Q5zAR=kqWV}!QPw<gsO+Lfs-6Oaj?qqemxQK6FLUH*Bv4tZe~$$N{S<w7_6`5Y?9XlFLu?W13SX>n{BW&<(T?L)T}VkHn=XBXAFx6%zMnJR3aYsi*(NInf6{Sqf6#RINFy5Co;xYX_D*~LsA+YPSCvGWDSh5JW^=+yv2l(9uB@%#!KuFDk=4AV+;P(jD(Au{63PFNNRxzdQ@+iYHBushq9R$^JY#Wi3HOU=`v8dQ4vK`VMIh-N2S+?WOPkr+a-x)T?ewk!+=A54<UW6tQ3iVl1g-Vz#%BWI)EGhhiL?~_Q$0QH`{-$T-ff+=azB7B~S<{lA}TtbzGuE0!+~1L~vs0Gm-=kXd>i2)tN{OFiYue+j16eLuDW>2xW$}ed978v)}Hr3AfeIT)a->SScU5rW<W+cB2K2vj8MS`=h)EKo_<eM)y30XYIKfkQVAHV5nW+W3|@u3L~A~^FRu8!5c8l<V=9JF=K2Zv#5QGiM+n8sVk@y)mriZOD={{$UvgTY+^iJkc9;Y6r1;7R8j>O%$~{*MsK;zs{Ju<H5u=9bZW)+_7i{obegYaK?B2F2)Nff3hjClM0qNbMIz!^QGKTs67_-H0&p`ZZ$@T9wYVjz=`Tv=t^f^!zWgc@O9p!<DiED>OyQ(kC5kBuMHdp@Qaj#dc|cnVwF|zQXPT1(J9K-X?9I!!3w|Z(oL5%gys{kgE4$c`n~>$)>nGhnFtja;13wRFnb`xuYAzp?iYc$|GCJbU4YnGK(3nEhJ+veU?PBtpPIi~QfGrMukM7*J=bBtQK9(V@x<UvWdh#=c2h@Ww*IO|xOF{i$vmF+yiKNd+73A2;H~%zlxAxrX>hgPOq<@CJe^?TvD+dRh5yUj<T1Pj<W{aOB_vG+jp%muSfu@;7%fX1bCPg@+P8~^QOt|)EOV}EZSx8S+Wlk%#N6cf=!>GZ#Syu~hm_1U8dSvJ?-9`nurH!8fA^7yZa!r!|j)l{5YmVuh-}zEAz?Mq~t20&uJqDp$v)jBup;UtjRC+CB$c@Y%WMZ0IT-o<*(W9NiPUq7Y0F@Auw{|1Xbat&RI>}S?^Bi+L%@g>mJ>MZf!;BtTtu9t?xaikw)x4GE-~0@VXnWBbZMsvJdiPFXP9O{--iKxM7NBC4s-XD^rV>-=i-Pq?<iIkP64!`n-@f~_<J|?dcTd6dncH?nHPlVANbV>C)C-!eyG3zfAg-!)O#(+Y$@yJ57a%SK=KG@P^6I{o%OkIx*kw)Za5gU`Ucm;lY2MI>m5=Ke8ItvK+e0Mx0se9aNPb_6qKyu#2X|d9pK0lyo%+r#Mc|#Jb$i%wx{^Aium`^<dA#njakmdv&s82qhT05Bm3&p934*61t{6RKhuVQ{#0JorrsPnLkOFr}$2RMfeq|u7=aDn8NstdRrmsH@l4X>(E@%uX(i72*o$kPjhrB9GEBX9@&B1(-1~PdWJ{K_hGF1VFA@dZlbii|<BxL}pV4EjA={c9B11Jo*%Ew9=6tjPc2#yp%4?8SRM!Up4a51c&IQrt>R6<V0Dxw0BseNtAr{J`t`>Q|{MOQr{Hrldno6AW8i<9^#p}mpN;)`(-vLTe9ibcfd1S<Qd8#-ycqK*2w-<v>H4@|P4lP2hB;w=^71cTypi#YEYwdMS%BL$Y2+{b4g$ev4r*$+4~#L*?}3b$=HV=r-z;JF=w757iB%q#L<2^vO3ql(*mcZ>HcL5y^Id6e96tQ8{3g>KjAFW%#r0KZu)<_He87V$a!cGpmU@OpT^anQ(?QjJ@LGz#Un<G$2z*t^n(>9w-N!7=285DpD<Qq<ZRP~K;qKgJBK&E6~^m7#)w;{}j;?HIEY5SMX=66SlDIL`;LPgsBaJgn56sm}4uh;VJjEG@c4DO@s{!6y_^rr_4?+-z<ebqYwz^;!1e<Gj?|OO5@59lxh-naw`{NTvb-o(2IN07>1t7smLVxzkV5=A*9*Herr=k{1E}Zb_01j${D>FF`OVJKzAfs@e2lmkQH&sIj)wTx!(u<$ko{dYdY9#x(X9!Ao(xq?OqUKHeh?Z`2<E%-tBwLwIHuXceM1<toi}1;+acnneb-`ya-3jpfHM!-VSih&kd5_F7!D-=QciuoAL?vIRCf(zsim)r6B0AI*#p)tYWPY-sqQBy=rF8Cqn_et~5aNN~N#6CDttnP%Tf?71t!V&TFNX7j@yBl(d;%S@bRh%88~Qups^YWp6$#C+AZ1x%uhqK2HH!#xQ0vlc!8PjcQTcb7?G!&6KmcMIlB5Gfjvo*Lw$|6gcdTm#^Q(L_`BHg}(_C8yjvFMSR1=^7ESN5s3><t}(B_Eu~nK*PDegJdqe0qf@^9a)2Fjg!0%H9ou8%}Q6@q1x4peU;2@<P-^R<_5|CK|n|tE>9dcAqp~3oGL6)oLXUuQ;?hU;&AvSXKus~am4O@g*XOju&j3&TJ9|M8XrlK98l0zWOH%qkb?eF14>ku7o;~q*SPOedX!9#54S7dYU>dvkQH?*O*<!?Re_`B7q9inJ!(PEKe)Ob@u(<V@myo>+Y7)h^YvIC@HWe5TR+|6ZShg_Hq}a;Q$tDLhEZ;K`J&VEqUP%1ZCg=DjK+!nzu!FqOTZGbbt@U52ahK2cJdgc+e~T!k3QVZLR*VFM8(B54-9UvlGY2^17u<Db-x4q0OG>4G*F$C%pC(?^R<QslQdK%_PVJD$^`dgXi;5=xCPdvr6A>@{=oxA)`rUdBL5_DZ)%PXCjxbTiD+^72jElNW4K<hUw72b<7$`KFZqv^Z9j&!j!qz|s5F=hyV}=W6A4V}vRUue)QA_;7*JvHe_v$x<+12tPTT^2?2GmcObekySyQBS0&b{dUVUmWC}DxKohZ|sgl99c*k+8~qK(rz(8W0;g<5%~X=$tB)-J<Qgq=&iD|7f)fX?wLIdAW}@!Sbcv1rS=pXOW-y9Ch2Ok7j7sg4j9hW;VF1Q|<Np}ez_jL$tvcu{n7gp+0#O47|!%kLYDu5ZpwDpZSeZc}gW;<U34T`HI!ryH%>6xmz|x|Kem8Ok7{n<LxJ&Fa215YR=PLmB_*l&tYHbd2D1y8a}##OW-vwnv<<J~pGQAUxDM_hz4hFs&Z{ZE~g2CYL5`a@|B2=l~77*y{O|;x4KEC6z#>r=sf=hX_g>_ecE*?LL-z2}f9gG4m-R&IsPjP}7^{v510)vIo|tv0aXX<N48~%1vpx)w<B?vT0m$^z7CMnelshdm)h_g}9=bqpBz-gQaBsOHg(qv%5Ud97?ro$GQ{xzv4C<d&_awKQ+Rxol3)e$^|hc+{i<Fg~-Pv@g6?{g!fCRdbYI{3xk1YHXuP)0gUX6B@<qUg=Xt>MnUwSlsX-dHb~xZGc|QEjs#(wkJOyODm=i2>zZM(M%@3>3n9dxUV;f#fJ&nlo$KQpNS`Zx;ToV&V!<?TC7LsNdw`e>F71ng?J=(v?&<GhZyf;aFN=5BMtfrz$v`H?!Gf9_y2=?78U#7NmT$B8brr5^#&43SB|RS!38k^XwjFOf=I16lh!3n0lz)2OHhejq8vN|x_>wg?ozN?_oc?&s<c}>5iS{35l=v7R{w4k?1#4{Vx%VFR!^y_h4r-RJ-U5}<BsxL+a5Cz&rQpxLJM*Nbezn(xzYdi_`0knvva?z}jLbS%B=IUvA$n2LJzfYE-}8!dj_{H|d&4BQBY!AfnAk;w#F2zi#Jq5};(48<ub(rj-HyV&>qD;`vDDWnY%R`LLgBpP!<P)QrzB+&Frh3XCWnZ+g5#+>m64yW)a8+#^g>r$XT^E_g$)Oe47dnN147t7+wh8KIC#9@g83-M9}Z)EIONX|N6B(^zx@%CJ2-dT%*x~Vt2pL|PDGpmw%9JV*gG(0q!Y^HC{qxoySpA0-RDbaW-|nBCH;9?j6#ru)cbV+;o*;?F15F4#7Y|i5`<S7j-=Jq0V*rF^Upo{?$~U$q&$_9FeoaUUAOWEHCteI7rO61x%Hc9Pe>60ujfT~6yo=c45>rVU8dH%r9ur`hcx@ArpXXpl_QA2_(-|GK?%1eSeeQm>P#e;0Vx4G1%iUm9o;0il1JD#caYAyk|IZGT3OZXG2b#&Fr<7gz;J+O)T~h>ec)u!Ez^6|=y$r7W)94)u=JtcV{c|~#+yO}u^m!2H)7YK9JacU0c;@$2^bU?GmZBPC3(B%5;3`go8DKyw&YzzhwwewzGre!w(5~+J2th|s1%V;JR~fOUBQ6=9y9%3-#77mU-9;V*md3lPlDKkXuWq{T+50FslJN`$WiJ@k#~$!0I5~vFlN)OLga1I?7??(4tvlvEa35#p&l!(#L7eRWQ@Db1xRBx&HG4EB}Hn%Rwve;_PV##Key_qd#U@gg2?vKZ+RehS#utw3`?GwKpXI<bco;t(oq|TC2ui<D?1375<N?(H)HBR;S`r8;mLHaa?Yb(Zs%}K4e*RxTxO{EQ!N>#Afpg`sCXU-yf6trhjMvuVZ}{k?0=-lyC-lzly8Pfp9aB`*OW*gvoIAC*&pQGSM6X#G>7K|u~P?Ci~X=?h0m(DK7fq=fJi2f=gXm6`(@v_VXr7^9B*T9REAx4tvOuX-VKsFe9f6Y0abW-ciPzx>s6*N79HPq^Qn3V(#5_snzh230Eb2P9&pvk_3{GVU)+Jb>vI5Z1)C4S1<tMPDzE1yxRa(92efNGVPBlAvW_~<Rz&BUYc!j|322r^rpLf{K+z@=qzfWmC_sE=>Zkg{1I%11F|l|=k1lZ3Cu>%?y+}maD~~A_YXd$~-<F^tm|=V=&Uy6L|In8dVDNe;3vvd1_@WGi5z%3X3{i}$JA-COiQi%Qn?1<GYU;kRXWwHu-(~+In75D<>WdVdN5gnG4#@BDrv1qT!Eo?a28rt{bc|a0wqc<1>L3PA&vb)Fr5G;do3^k|^F69YKbp=yEab`UNzEVh3j&bIvSI!=YRB7)@Lc&C=X%f2+Cp>Hdp){7IxOEZrplIqg4&cc)vz3HcaM}QFzW~bDeceiow|n)BrgkG+oKAPr7*LvP-t-sj#^kcZw}*hnVosZ=`@=}N?-Waa!@R(hgU*QX&_ZZ-zFL%(4m5Tf6?g9oAwfBG78fNI8~woL-#PaC6t?CaVpz%j*OqAQxqyZw~x`p)YVMcBi=5cM~OQF+~I|P^Q(r*g{^EP5w9em94WA`{>y`vaoFw2N2OR_L~-Pzw)zLaD+YJJc%`wkAy;Rk2x;sBXd5v~)0;6_mN&sW(7#976X1-XP=HW|kv%<-5&a#52VK+cltM%DGjfh%IiEAMzJpi^)Xd-q_>}~{w|KZ{=XPKWF`x(Y!P?!C$DaTCNa^+C=8~}{UHErv*8-}VZX*N2{uuC%(rD_C1@aclEL@Ah)el)2*6C=TG}?X3v`?BgPSlwUo`XK9hhVKOiR1RKzmMN{!<CWa@}%egz7TM-MgUdaKC#PFI{?*AKZvSRZS)=@|H9I?As5f8aTEl>x0p>fEvaL-;}-<gri&$*W)x2|xEjK2kDu}^*Yx2JJVgLBo3+&bQ9C(!`NWRA#sRw=)unDD-8M~@`+w9;xOM!`a^k%fhj#Pa<|a1#9ct@{AgwJ?qAlj+DNv7kVV`*2d^?2@OAgJ1b~yF(Ml{9N=@ewbiVxqg?{3<dSY_IRvxi+iQU33dk82*ZXlut$yC`ypF$77(mw31D-Fc8xUdeD**+Zm~6av1?z8tV6VEM0H(|U)dAlTQYzYEu%{)!&uV0icYQi+?iv%;$KY`So4$i4J(tS{TT`3fWg+Kfm0dLktt<5XDA+*9jfsm{@>Ies4z38()oo|*sNUdi$|t;ZV)yiahDsRFq7g4QIYo?Y<?3GAY=-g-Uj5aEou?d|!~8mr<K7HDDAdL`S2Y*lu${t6+jWfT8)E&PwkrAj6j0z0zTmvJ7LgEzQJLDw38Qbkv8%f6jDkOm3&%cXpCGonyvvwl%LSKxRo>rK%gH!^$<ggO*Zq<B2ud@ahYC_mFRL?9Mh2zA@=wX(!yEvibuVF1qbAeTnuobq`@oMwhebU|{HhP+lJvdK2KM*ah)A+Zz2=0#9aBN01+t}BW)kPkSZZ}^IOF9211yFI7kmmfQUFj1pYd3nXMtuRwsiKeuwWh)7is)Sg@kEq1^2c>0vKvpgjI?HTqKKN6geSc(@e8zrJWBv{gx}AA9QRUWAs(aD~xYN72#ZgX$`D%muBh3e@YmiZrUsHB!L=0oeFjUtKF$@cp%%C%%Lijhf?sN6jq&^91s=K!o{R51G&-Kn!7Ttr?J`Y1hUnbAXt-KUGm}aNxAm}w%HbUQ@FCA{cTYc6HGY-XaVq^YGvTv|$mZVp>nMf@UL7Y*At}MP2V`Ld3fl)BK*E5hp%UrBtBrb~T3`yrhRG#6GA@MzwsYs9<69{7|=Hx-X+~`zmqf<rV=#+2PXbH^zAO3IDY@)J!!T>;Y=#f%!n-kW@;oE#1Qp&J(k=)|_AbSlEvXq#_#L!Ljy{>mNu9bX`@CrFh(i1i5TxD(N8@bgc3yE#=7*y&0uZ0Z(=NY32^lA{ohIGWPL=)C{6Pv>6Ye6Pr@Hm%LxZE-h^3<6i(z0QcV!4%$>vAhDCkA}GmMza!>4mr=&HysDa{RszkADQLh_iFQy<G*>Ek0jI_hJ?B9Hb;3fP^-ue^Z!g+xsGp8aa0>yHLp^F4E}6BqBWMwkSC^?FM_uQi~X!ho@4*{;fZMmITC~bq!h8#)$A#^O;Fk0DG$v!x-@na6??Eo3df_bz!Rrg6t<S?Ja&(n<+`hSaT&!A=pnPv66g>maV_UavLfe`Y$pzC*g-(I2uqytoh>SJL>Kx9+Bikx|OB31UPEw#FJnDVB>(Rz#JslXvDS!Zs2I!K%VCy_#oT5?z8S=o8e=dpNNVgn^M?#DZ?5HZTj5iFE-K;Cswy>N>YXoyKz^~<%pavqw>U1!q)(ccS8RZ##ZQkBpcJzYGD>+jV?S=%C4K-^fL{_=D;SYL}%5pz-oogZ;A?17NQH8w_9}<Z%s4C&3CPnogjbqKr^=>Cuh;O&f4&is)M*xrS@J%LtQpD>pU0eRLwdvC&42HM9_F=QrdKBd~+mAF>TnT@VV)XJ0`1@kkBh%lC~9WkL5DSG86ePh$B0L{fl>lpk)QpebCj^C11+cJx1VB_D29ZqSPEU;`-|0uxUccUMnk&dibn7Hb%f2K8R@c?Tyucuh5Zh$%T?<c$c{`);S^x$T6EC+h2cOK$&x<0jmkd2wGp4(0PN`T6zX63sG5%dSul~it7*xE|-Gg*?(qGem7JK3)#!*%Eed7#FBv8#3>M5=Z)I@Vn)9@hFKh3usyn%^`GPng8!gQ$v!Kp{Sm!&b?d5WjjsV>GKL&a7z7^T;48?(anZ=ozRO!cv6$ICn(vFeXQA|*l}RG)KR5@+j)bUbtZ6_HCLhv>p4dsuCg1o%3=fA>O?$ldKlvXz8lb${f&2GS5P_BHu)iA8O2}PYt3bo|0e9${4%&1Nu~6*3jY?A748m%;0(V=I<g#84f(j;@>wmgZ<_%}HHf1aj9S=dIqKQh{HM9@(gDG!i&kfzDh74AyMQbw{A}k-EvSvi`t57Qj;J&podcIit&kSElmWqzbWk@6QLTt*JdCRq0a9nQ)D2LmJf`2=gfeZ8X>!6MBDZJGatQS{CjyX^e_WXH(Ip}n4$2b2DIm69-CPv!ELpltqW5y4#*-WBhF(814wU5c-UDP5aF+o@>5l!9ETjr$rIhfTx@tJKCu{PRY5fb+YC(65HJNFU$C^p_gwz%5n3TA>}>$Qnkze{YR8ya{0-R}&umsIW1h%e@uVxlS2-f3;1xxnu~m!qnO^jB8M(ZqFOCZTYB_6h$zV9QlxUk@jy|2BSPSdvFEWWGN1@?$&}NDB-B%tm;s7yRRR_?-N8BXEx&#h<{3)dGVxpf#49wqTbt?uv_$+ai`9_`I?~s_`muNg+l2%!*6azG@xtBClX=*;Wna#ox|GjUE6T#VY%N!9XxywR8ieO|=?V{&tGkZ#JIg{MW-Hb79@PRC85z0u{&-h-0TefL?v3fwm~eo6hW-s|Mo{m=p|q?jW{;%O9d{qRYsIY$8}59e<+;);jK4ud!dSSYgYH;0N9KZ*5B#5>Qq8H5l%$;==Xg@O!97GtXhZEZ3}L%`p+3R4j@1RRuuLkk-p)9X2IXRpe^z$(@Jn`O`N!c?2Vbt%G-h_rcKAfC^XR!QGw<yBx8tEDSKl5wtc;lwoH(HAVezIvMRvWPORw%ZLxmpJ|<ag>47!xBFe>NOy*EHWC2sN}XbSmBPqASIt|)?ZS=aZhc|cpUIn}HBKYd9T%Y9pI7!@IL@=Qs&tiP7HHO=Y;Wf;fYLPF#n=|Bl&r_#fbyAHSyagCRI!DgdaofgwJMy7S}9bk^{=c{!z2`>AM(y)4V)d5-9q%3Y<s8n7C?gD(K2Zy)lcqIKWcWW1rWlB3`wP@lY<?6NnY5H2EV9(hL4;^31HH~X?z-dm5j7G@w4v)@2DgqWbkrx4v0uN--KCrsPQ!wc))JU87V_pM0a^?iC28r=+4c)K$p=BOf{Rrbx7|T&ZH%z1Ac*DYcj_anRf-EyIR+kwKE#?lZ^A9r$Ko&tSkVpX`p~YWMmeD+e1nKufyX;sd{E7Ujl@U0_rDUO9sZ<v;eYU{I6WFtwEaJy3Q|RkBk$mdx${H1IKI_;4Fv$h43drYqp_30`2R!Bmrc+)lN#|{huGAxw|tc-EItu_e{NUI|2V^(Q#$Ak{V8-v{AKrko1rY?8#uz&qZPEVrBO#6i|NEN$@CJ;0mLIou>PdQ49ctLspQBA2HxY-<B~e;W}6NnpB0$#-J<c_0qL%=--f03}e%@`_${b{1~r;X2F#it8lE60Ld`i`|5W~ldTDx5@1wcGEm}gs}D4vpznIS;PP4G)uXUwXuq5jxymTqGs`oH#F3Ncm~u>4Qt$|zO{(jgPD7UDE?j()ydoEIV$Uky#`u{(y`*bKOKIjJI?%#<u~%<-5jY$I&Z8rip5CzXSRz4kvGP6UovZ7u?|%X-0is8tEzO@IbTX}4wQjua4Yk0F&S8!|5=Rc9gq29R9EDdSu<uH(k!LT9eA=Oax>vA|M;VgyoiqMn7AE(tK?-W?tqzpD#wzEi*Bv8+7$ynoMhN`Quz?DCheR`CuZP7#;xq7^Cz17wS{6|amjXD3cU*wqQh%}k2p}k+*JL|!*Q6FTnC!&HqG6-gqLp8z_>FAXvgOK*yT+&G+dt7nndmrK?ZD`4yE2QV9hGTeaK1<!CV~<#WR>jHh*ev^J(iR6vV(O@QYA;>S%}Y*ZRIfjmcy6CIybsW*_og1Mdx5-e`-*0wV9lwlW9Uxt6z2jVru+Z83U5zYU}l3Dwp`gGFA486NO;0B63T(QwJrBcaFzGa%UxUb)ZDmP0!^JT1L~dDiIY1$wh=Dn2Zmo0k%+N4}dNRgFu9}nLahhVUIUb<c5VT>n-psWmOQUPlABDmDU&LepTt!7Y>^4BWeTDGrgb#dhZ}0#BgG{w&j=HveDc{f$Q#^BS{rF;6%&MjlfH}dfvcMM?>NyOb+Ic#iiKIkbOas5yC<Q<>;BG@<-D}{Kly1yeSFD62~Nu!VjH9ZhvPPy=#X$UX=v7Pm`e)@K9QKfP$LXg4iYh;a1FJQXi~X6BU5)vDV1O7TpL1@yFt!E{IJp5gtnf%`;V!s>KFt4wh2J|6}Dwsjn}Jc%Po7SH11~?D86bEoBm1tbe#Ou5pTJ$OwmX!-iekZ6b8JY6ahlxNG5t2m)~P){~p|E*xH8Zu_9RDGK}Bc%$Tjnyqxu=nJk|jrz96)3X3m7UarGf@AjA;qLTt7i(z*5`CBlV;R!B1iE8CU0IoIG|pzpmVyR`Em?HN$t8B41@FvMmAbKaAg!b*yQNkM{z~5SBS7iS?3_8Znr488IU9(pLTwiV2D@46(B{#14JY?$j#(_H)Thns+yb`~C-z}QCyTHb=)EK*#be}?hC!5E;NHwYpT#Sth~xwK*>*cy57)oqy0yZm2Fk1F0vWK%G&ce)XQ?t5rHbw-R?FNopstL;uJc9e_2^=>V()L#>pO>Xe3`Ukaq8S^9eHstTp9mXWUcUyNXwOZ0UDeh<ZLiQ^U^{F-^8=;c?>$Uc5u=kUeTSED^?yU0>$iN^0sB2IH5Zakl)4sc9Vr0iUoi9y8%0>Q<ld$#)<%`)F>jYjwWroJ*G4m%7uY(<)LMEwo`5j;H7`ce*KY?VXGcTv0)P(*90m3byH8Wc;&JE<(Gv#_z$xPpZgv4si@ml7&Kj2<~%M&J~LUYe5RVKtJHffq7Vph>ykA0J_u}TP0f~;R7Uo%5rDmO0{9CKQD8<VK1W9RQP6@H<5cHJhb!8mpjJ|U!Nnv|TYCsACK~rcA@f8hqc(YVDq`_N&FdjmR5B9MGHC)<+yUlr8$`PsPJ-Y?Pcd#&Rv5D=^qdynro&Pv-hTNnJgTD-sifeEoehAH4O52&S?ix!0Z?z2)%JY_8TjwwHcvmfp=PW}%USHkF?7{CVfh;j5oTo7xnv2wD-b#};5(_7&u4QmO|e<z*}#@n=Ib+un6>2%ZI;lrzOU>oww`2bE>wsXOuKR!Alz6%=8!cXQ2{h`EYT_u@j9G9%X6)w|3do}!J4LEOj93?eD`^xVWQV|gBN0bOf(h($BQ2_CxwoSy`mOlU>`V^myQ2Lgm<_#m$U}m;8<=#@=E4{E?R#hufM$h1JbIA&<06+xdoSumsYrLY|%ebm(zn3l{!~gFOTVB1mGNgq|0UN^dlgEyegELiRFpSR|8?arr)Jjl3b#3W?`qjDF@?d9(lZGcxBqx6B_&4t`7H3(njyUmQ2LSMpNp^t6`qWdt?26;74pF$URtd>SPq;bRA!0KI-0E71+wB&=d5!K9GB7ZMi!@Z8nPPLS_0+q7M7_eCmD!y1Ak6kWCG2Dy>K_A(MmI{IY+ZhIAm=%t6vRPFcglcK<ivBHJ?!gorc;kOL-;4lekc)<_UeMEN~{x(}SccKy#Qm-YadF*~3;@Q5?h_%`;#g=!1l-Xt{#T~gw)CmdDzUXBNqt@*!X;~4ryu%6&_j(X3OXQ*6Ro*3lki(-rhZdcCs1>=cSwpozDx)X9(V-oLuD66r3KDt%v(rX7b$lur7I|f5GdIXv4FN?K-A@^hMnBZpLzIa~yRhSuVkfuez3zoZrfZ0oZ5}`DNnjo=e$v=4_NvaIt`jBsx{+hilxIP+`q@><c4sF0?RclJv;J+@Qv|*u#^zv=q49L!idoWYM_Mc^)U65AKBPErX0&$z#QX{>CD8%Azq22kxm3o4nGFs+C=(c^qhH-g1fGy_@{Q&iNi?%Q_;_t@{3*8>=Z7>-|B<Zsx2w=Vo4J|*z5}C^j+x!=htRA?}M-_)ny*X5%7tsFoZu(p(CV+GLh@qEc?jdc4!aPZ{A=fpfA?9$*o&3hxYsvncR>{A9tm&{GjqInUT;3P_;1ce*>Ci^R|LKCFP|uPCAf~p$v>yO9_ix3>A5Hm1Dg{#ST%n02enPFYFWYK*iuge|*;g@vqns7}0u8RU3qUCNG)>ssOUUP!FTRb<C<N*#SI$ya_tf3t@pLq*)zG}U__dwliYZFh{dpNjNXYs<14o~VLz2kQLAE?4qUhnJK|Nb5#9a*{`&IZCRA?l|ueAW^)$&*e&9?H$z6OgfxIX+^9h|NmFi-^5pYQpX6*G2c^!PDP({Y7RQxucz#^RPf<OLv*{%-_po2MlP9}+o?e;K(0L_Z9pese;~ki>U^6hf+3DTgAM0;0{}fBg5c{~WIZS(24?VQjnjU)YGT`V(6qvvTytWmk>XO@dAv5y*Wp$NwLzywkS<&E?X&&Ca+*mRGHX&XX~blX9D$rd4&n8zgF5MZ}*(EB$W>WowSFJp;Vau|ji`OVa^Y?02OCc(Mo2MgYJx9c1r@5K&nINRm@ps3lOcXIm;_hQa^m3|BMY<Cy~5_^m))@(GxNTHW|mcBffBZ#CTanuw?A$o<qj1&0nsZDO=Stj*vA{J$PW$p{f1&G8YM$G>@1LhS<hQ8N;|{*|7uOif)x{|Vtwg|*md;Ml4#uFQA@kVGXP5G=W$u%>|Zr3@7IO2d!qf{(ubVv)C*Wud_l;hQReIJYj*jXqt61ulz393VX~*Z<?`5H;Nr|A#;RQ6<-Gkmr%y7&-oEbvLDj!A$O4;{RrN3kL__Urlct8hJazM#EEyHUO*W1F8x%yt+F;<-MgeRY?1#EN*FdAr<h2`mFx+@cZ+nI1HZZS9Q|7^Ss&v0^u2`iRQawl&iI?hK$|bpC1ZH><s<kej<NJD*#JQ=8Vl#f%;kiY<xI!%_od8#Z65njz3WIH6LwQBz`Y`wiy7aQgEmwuP0BP(EK`txzFpIrgr-mfo!b61<y3las}fCOyk)}!++IA{^4U4#=M#oFM-vs#vWABh1TZjLecqp2=7QoS%dxh`M(y(mgRWX=*60p`<t#g`^~j=3Z|_-qXlL(&q`mpx}SUsEN((P*^Ud$^d*vPhndZgI)ox|{;8pY)z-GJl?iZ}pPb(Hh=LO4RbuK$Mz!wpoFjuRz{<KpoB1SzfUdoPE)Gbo*K^Ige$y9;Quj_l-1EzPC%~#IoRm<&^4<|ckUX@~4*UZ}-xiuN!90bM<Bzk;eVi-E<KZ=)E`rIOiy@Rzx(|1RnQ8kif^)j|@6}i~HnM8|qU2Lhwe{7qEVl5B16)G_s7P-#F!aRS4m0*)Y0y@wnfyv@I-Xlj5#l}Vq`c#;w18V0N1>dY$&`lwrku6Dd#7RIL@EkZ*bcx@UAn2EIGB~z^->(fGI@YFHo}L9<y=CqvJA?}G*u-NuVdKED9g@HsDp>Y(zLvEh#M6=v9O<|JVAld_(<MaZDWD0LE(=_n7$K~H=>MZ%bwP@(6cLWa8q0{^O2UUla3Szudhd;i##ExZ_bD4ma+1mvGz4P?W|tTOjVw%m}z-9K%z*`%#}yvW_z=slphrR5Da~slRFE(T5JSo`KaR}&g=!P&@y<He!(`YVphhPWh_Q2Zg$xYf!GnEJNtNz7OmjCxV3Kx*TkP9WQDw+`D6mF(G31g0;-ea(LDycZL@ckJfws!NbbDzPnNJPF|(+r%w{$g(*?xQA=e?49aYU_OS~Idn7p(Qv>v@5J@)FU%z-!#Hu0cRG%h*H|CcGJr&6L^WMeR|kiY?Xll}|3#v)K*o{-suZQVLFud?Ci>BL43Ip<mV_PQE?Z%l%HbZq`&aYG#~V?S@gnvYKAp?p22iwB}E05kuDEnV{iV@%{h>F_0x#VE*~>AzfUu$-~yvi6v4gZ-e3n_q4rkNgNq@q)9MY<5X(ATHur8vQg6mQIbmS>StXFPO_igqoooHo{(8K&GXbg=zW@b`MZDA0qz+GwOP}Ne~X?`<@JOu)yhmLVb46%QAOdIfksmb@!|hWTyb@F}9o-wG*4i4cqe9PSJk3tcY(<Bp>!id?ky4gU18f-S;xQY^jVlQU&||WMfLO3chQ_@2>pxpBh|<Hthcv%*CEgs+nC&iGMHb1GgZdRWIf1={x*I`VAhT7^sB3EOlfhuDWGPDpj1t4V7;=?hlJ{trgm8m-b<Mxd2Uc?6_QRxH(SSxxPCb=HQWYeo-`nlwExZVHdZ}#8EL?Dd1u=X0@6;_RmyiF3|^FljB%0xwya;UpL;e;QV$e66-}uiAJ(K$=b%*r3C@PMRWEoR2NvRtF$2gavysS0mcO>374F)%CQN3LfgDgkY{4%>yw^73<b9~e0+q))3$$H64@+HEy>MppB8O>T(59|(qLUZ6}uL%sC4uGMci-DWVbq{-{%$=yD?EtZ88TU8@?&9r5MKHh$S2ZnIB}uCS?U+W)Y+-c-deV{U5I#qikhO(_CNUfOT<9VENwzM4aG`F2I63BLL-UFD<l*v(uu((0o@2vM~)>ATe;($wGDWNj@^>9F<NgGQ;m;127jD;(`0MAhij*k<S*{VMzKEXpmo!<VKB_EVrt9>rOC5_ty!b08j5n7A^_kN=21oAVk}l*g5olA`DC8yz62zqpL*<oUkr_{?$Wc&eU_)(vNaN%#CshF-5$vF+`b&F1NrwlP+7f7nXKmp$pzszLqw)mF!rSVNl{AM2T4xay@}=fL6h9N;nRea0?Nvr7SPQ+sXr|aPrKne0OmbFd9<4@CmI*saGk~zFH2sN<#0T8@JS3a^se4*&*$9m17oXO(1%50Am?5XcBga^>#w;lVYb5Ey~r9e|ZuVUKBT!#wK+KyD9pwP5+h>6oW6ebSR9f*PlBS`114223;A<F<ufA&x<`qeNp;;(gtm;Qgz#xPHY`fgU$6K4ehhZd51IIvc2Qo%d|~+aY(6`_t5!|z|G~sS=)SLk=D(pV~-N$8{!j9heJ&Bf3?y6ZYoyPjy*4(ZNNM{%F}v*QcFhmtGwKqktee9n0>Wr;4S!ip+!`l$a@w*i=ii9ed|nhcH@NLt2YL`5aM@X-eVNCFoo>O=TgpV=xSj_abG^w4G{*Yq989)d70+jge)iUTL+G<?u-`Av6Tv)Wv?FKJ{&pNtq8tN0OBhHLGosREUKN~g(~!zX#m?pSjwkY#Q7PDMG|P8v>4dHvZ}GIswyp$=eEIR6b-<7X|Mpa<ny9{I7ae!g;+#Lb~SNaRU1e`up@L#k>3Fa2G_(;{fXbM8~xZd1e$jrZgT)X_A@K1Umm+rSCmj|tl&Xu3dXI}FboRnYL~g>09>Et)_<Da^jOcj_L|k<orjDn_n5jj`Zu5yxc0qJC%oa_sP+o9v&yInr8eqb!`=!14*%UXC$LF#96(RDqNqdEwBG>pB=BgbuZQUFW+I;lX_Z}Mz%=6N_L@iK`-8PS)|X5B6Tuk)d|}7#6C7B3|DCc|O9Kgb+Y}>n=ojPf>GK|amB`f5AUpy{-5;q|X(B@~fO9^na*np_TfF~|c%YX#-e1PDpGI$hl%gaii}?bZP_|Y^fb&@C<C8ZosLo$TCJEcG)_BLIBl#IpTfytNq~2XaXF%WB=Yf^Fo?cGl@TukTW3cr4D+E|AV&(aHYA8n&pg#G?Gb`Dw+cy1LtKr4JNY_{jdkvxKNc~mX#m5wHeDC^=v3GpkTu1o94HU%`?gvNdfVhhswi5pfjb|W@d)(m{CMwom5w(KWm$3>3xY(+I?|zZ>Sif3%_2KI8y=ML0G|&DAlgc^W!_U_!Z{@GiE6t{$XfW9Ns|qT097g_%bKHZ=Kf*DigQ#JiJH%`b&j^Ju<lS!KPOP|bsOPbs0b+$&`}@&Xz)&|9VY#axx5RS&au@b(Y$D_Wt~sN|HlREMWKslx;FhH&5h;Q*=d;hOBr(cl=$vCL0?Gi7e&sH(ftMsOPb7cv8F1Y;NpJ#vP`@_3)4*ZsclYh~*SN`*pU`ds{Hmdqlj$%^BLSWb&>{M7+(ylXtgK|<6u<o#udkntW+yNi9iGoap_XYNvBO+U!8-HZ&}e$<&6Q3wA6XghZhT70M4<KwU|#`U1m^^ktDL&D3d1zrPD&Rq^A}&?+kZ(srf-VHk-(X^7D}K2KsvZ=B4*ylekmYPNx`F%pChFB>G!V`xc$^}!XCMTJJU&}2{y55O6xZDEV9HUyH`FWJipI10PWLE6#;vzW4@Th!1J_#8{o0-4R{U!EzAF(g8~}Fj9@K_ldA?@|LY_8Gv&CS{E$)q%T*JANmYEI{LD-8fC<joA5s3Yn!%jb=HARi%lDw&7C|;sX_NiS)>#BaopNfQ;%9#`!LCK<B^<BnXgnaC|0wMzov%-XKnscGhv}KnU4Sochj{$Y98Rxr5};8-C0hR#xg7C7;pd+I<F|(`1A)8$W#iAKzu&EPI+*HX!u|9(IkFj2Z6R#22dzSF90yRegu%Roz(NdXzCM8V-zTlRT@qA9IGvsT{=<b5oeuv}y$&8ppR=SyxpV)uxtb|GtVQwfOn~dTN<DKOjBK*YW(S52Z3OCg?Vz)dr*6p+xZ}gNt@uQjINa{W;eGdj%_nia#)s)sg3XH>Rs=+<D=%xc%tp(}<XPp*S3*ohoE-ZCCXjZ?_{PN!)Ei2AZuq_pB@uq6M`L4$u>VD^iERyiR?xIa3EA7>NZ|{}dUK3p2~NP-65q2R6?Fs&>oQ{aCN*fWB@>zoOa`%F$c2FA0cHcqqK_SMzNX>ZM2lio|1>C3ka~8k!cwdX_3G&Xlo=*4qd#?4dZwti4iG}kJeWU;g%$x1f~+{ZrZQ``!NYwbbOA!0i+##$ka@`1;Q&(gVrLF?yGhQUqeMECm>7sBnIwjSeS+y+i%w)8R}0!5#2st{JuIw4MlTMLzTu;!#(hcwUE19Ixv)e|;?wM)-WBg2pBNVhb`ZKviRmr=png{DJ#KT?K+u=yPkJXh)A0tewl>=WK$LN!p+WsUUXeLZkT?at9ngVEqfKn`wyP;z6kk95+=cD(7_~Y<nnBuwY;La0=OR0F^NZv8EhS@-1_KF2dZun)2k%8k%A;1&T(N}}RQl*d_f0*N^9e<&lxj%^(?1?kA!ZOMO@b}@0$Pe|w`T12;Q37M)fF%rtK1{?xQWq_MCHaybmxBIGFX7RuWbyd1;VoM4=TrdqBx~NFL%wfleKN3uBy?na*vmoQOQy@gT$E(ZJ)@s<eOnjmE!rqEsPI)xRE!-b~79(ol&aT^m;@7kG-V7+vSMHjT8T-)Z=<$-J1>Eaw~*m>h|O}wQzV!{<wn|A><`CqBtL%HU!l_pIivc5WLfb4ekYDKQ8k0ukrO1I81EnHKiqsH1Q!a;WVUNGbQSk0U_bSxb+-WU}-<`>8D=d3BrR$W=+mSsY8~Z11G(4Z?ZK?R=kL^QtD3}CQ^8%eFd6w`{Y59hoocJ74$$>3I>SoPyg|obz~@ZxUUXF%SJ2vn~&`Vi*6&Tnj|)WE92e#d|_;iHU)8|nblED-bqPpVU5b)9s+R`X>=HM9!PCG8gqj%ER#<uN1_FJb<tLk$tEra3DVgn4i0;BE;xRTxj_ehO7($_^So3FEh=Ktzdc|2nw0J<bqZMnjdNiTfU-a@tv6lb@u(T$s*UGse+QFtrBKo;ai@eKETaJP2kHb+#`JoyU`SRnla08GNUQ<z^pe*C`yZS2AF<B1Pv(Hqki%do_g~h?lsUJ@az-`xPdOI`s*O-Z(mmD1NfO;$_&JD@roz_cu9D&bbUuj5q=rvg{y{b{TqPu`VkX$=xhQMp#1S0|A-1`p02El98#9^R8;Lbd@$^C0OZiOu@<HspQoFJP9{2EvQD%~DJQp0R5ooX?RNj>Znp(~o-dy1B+MeVHNzpkk-ahaMjl}EBvYP~1j%C;<CoTGZXXQ#luGJ**A#8t?*-7p&V*N;VYR`f~h5gazG+U!$&vJN7y+KteW@>vq9DYl=iQK*@-EhwpRLPMvI~Chy2JbjWS$?EvTW{JRKdd3}8KTvUBFA>qF0W0a7@sg8e<zlJ*}$Nj^kC9NXITZ_s_D=ZB0Pw#$j5=S!qrCyJm-!#(U4cJ?V2IrZ-Zayk*9ESz2giF;nYY}7gVyWmYUwI8bnQTeb5RtsGylIZ5e0{v;sC5@viE0tchu1;>RQOewajLEI25LuwW+07nsXn2)mHN!>KAOrN!FiH7`p~x{?1D-oW6H_XW>8#-eI?5MozsAW(x_+2S1#Z}}e@S&8M<miHrAPwd7Cv2d^;N+=7q`i&9uu88Z&{{%HVE1tJ)Z7Ef248uZGVhKp#zlz+WsVy!L{wW}bkEz87#fA-k`QuSH=;vaao9iZiiQzV#(opszexa%}8%a%$ZFhF+P^1~iRN|uIk+crG&DK6BMuwY9W#Mn6A`$;Dtf~9NzTw-;zLY@;3Y$Ko;uU8TOTIJ~;s>anTH43Y!T&|X!8X7Q_ul{;ZQx)a+UEL<*qpAeD4j|f(sXE8v)I1w)Y1m18+!QKl>Y|CoS<k!l4+x%M6=|z!oS)OU3lqtzGinLWZcLj#1Tj@WomY$lKC);I%hx%dcx^1D&MBt{t;<EMFfRAKjn%$aO0sh+2;pcB(%ZVmdY4rqPvLP)Jalstow#k4_Q^&(w3DFeeCQgE&s<R+&U9I-k_>mhg^0#!k@zQJx$xNl%6nrQZq|VPn{GA9Y}E!NkhD7b<2G)#|VZZ?o?N_B_@P+KvD?e2&D`bsWiB4!tyyUNMd3gn9%8m9?Ts>&_e(k3~C}>@NO}52o&h=evBA<hG}0I(@h;zneI<O>z69=|2iObf#yr)<E<f&fFy!@XH7YZTynE-spfDMvC_cS#7yj_%&FkaL|vAEWXDYGcOk{l5fNHQh49#8J(f*+779aud*$C{>Um-IZJjEE#_`y04WU6aHtGL(q}BxQhjjQkHhI&2C1u|1j#MA5c>|o<&;lB(*F26l^O7=9tag9|weW_vpjkP=nW(<*Qy|FDA0#ZzNeqQ$H<5-KVWL}A80v~p!h8=hV$+tv;6+6(!?hZ8_&(?l0&^(u{G7te(uwoTxePNUH;9ZJrZb3gJk;!cUqvEs`Oa&eN{j`p3+Pn~kg9!I;PB@FC~?OTvmpSHFd%zO)lR~K(zbV8vIkUf(mtW-b$D*)mQozp-MlLuY;r1{U@X(M_R#vY3dsnBIHgjKHRB(K^DCgKli{#w-!S*1r5ovl)IN33JQoE#qOT|62?t%IXnYQ85hD8y6h}o(Rc0+zPSWhvc#0j(VCt8`@%y-nbkaOq<3?=(MELP!rK5X92r89#q{~@MwbNm`Ft-Hdmy~j}<0$Q^P6+ywPNFMqj&r#MU0_Mf;Nv!0j5%rBN+&K<koAN@UTRDCWS$au^r)pJmTI)2$a9unLj~&fl`f&}#zKpa0Ffbk=N8s@U4htjtfQ&!4JOvGIm}z$oLo4LY&)*B|ELJys^ZLpB50AvpEwN@9?chmJtk<KRfQ_DjttB!4=SzY!oRo0*SV;m3_Ocs;;{BUP4>XoN03<3qk}|EPPDE)cs57g&m+-L!y!<Ia%U#U(OdZl_r4-c3S0(Sb?7bs&Wo$z#{K?2AOH5_yDEk!MB~1VbG;#$$^WRaa`XUr>~x#5o>o1)6$->7v5_%PZ6viLR5PK!abPC>h4VKZt6t3eUO*svID4OBDFysEGRb6`P9y=$P3UH!d%7b;S^UkfyKt3ixhU-dV%jVC>YbR?O$Fvjroo1jrn-pdmjKvUJ2pw%A1a}Tmo;@Uu8c<Z%CJU<sK_l1JmBt(cU#j<B|bAMK{Lgh$!WIBY!nHWDKbpd-Ch{Fc>CAD$b&Gt3TLx)OYpEKDD*I?ZzElt6x2~x0-G<F8|Qj4C%eHU3byA}BH9h)qnhm2MQ$mf>_~$)3xUuc&iA~NmUmx7N|LI`1Pv7vVm~ml70v-I(**sP8=f-{%&Q@hqDmGCFoX7S%*n|N{A84<pYHAjz#L?;vd)>yv|vLuwvV%1=F(^iN-oVKmbjvLBbm^b2HinJLZx*MwacfZ1?ygCeE<us$P-txO$VS3E?b+|Qb(Y^Gyt@ry{>j@Vzm|99YfB$(+17iqKrz!bZLr1lS<TiiqpHh!7_z22Fa5y96*yNq19t-zXEIz55K#-@tU(U$Cpi_!JN@-8i3KYV@vY`P9H{IFPP>w^F*yuDe)Cq9Uz=}H7z~5+*~+oIhXP(lpb_{uKdbPT&<Pr6ezo~Oa-(@K^g#1&^*<|Tuq`VdL@O%)BK{%YdIWoGD9iM068CucE6brR6(2_)zD~G=BlEP2tryQ39&BG_ijb(!`k441K5V$=MtRrr*n>_Mr8{86<9>LG`-jdF6xqY8yL7#jK*vihw0b>%6Y91DKIR@?cIFA<BaMx&@n+{2E~-55V4nFTlS89{j`Xh`tCpT6HzNeV+OdIbjj<d{l)w3V4ezH|7D1@i~!pwCSm`?B$jQTuPpz1pdde+(PfB8!w4f2rz3(xT&ugVE}54M(Uo8X@i4vIZV$|e@`+%Y%S^PT0C)oMi7|Jov2F??&}vCG;g&prmztN;Et-yK!3jkwK#O!yj!u`W9c0#X3U2CKkD3nuO94kTFY;ot%f-S`CsBT7U_B&;UrCN7Uhmro+g8%uK-?GS%!FZscD^74wjGgrWEb7JH~zt_G{q`5u-tnjstwV)_iefk7<^xy(1I7NFXm)iF2QL9+TdPZOk_`>8-NVOo{h7jLXRjF&R0Z;e;3Pd`KfkC)eqyRL=bUQMAQW}M6dvKQRKV7J{1Eba8x<AM0|}oBj%voKL~58XuBJSXTN!2g-C%D7QBFXS!TM~f4j=_CJk#~&fR6bqBV|W#<28Ewr~u34>|T=$>3_gO8#NSv-jYW9Qa>Suh{V|D0QHnkzP0c8~&OpoePxumng$h*zdY<?W!S$Xjdyj=YVdCl_VnVJ}-&94HW^2)@;FJ8$T~LS|^oWkVpH9EflE;HtL~dC09`oDtxikCy1p`6gP-blbIR}4J{QoT)O&PEzk`MZRTzM*m2+pqsStd>G?jB9|K{C_dv3IVWJg-y(I!u%>((~^GAcQxhxh=y)Q~dm-+u&#8YZw&MXdyDRtsSRvyE$o82BU_D$FXb|L6uP}3?c$R3m>1<<a~(sFPnYd{uAGzBplG+?K+Pp1ct5y~We<8-vpqoj$=s&NFc=uZWBv3x18B^s8I2Lp<opbPgvk=qG^f2FLLMkdbFI5nY=9M5`>7&V79B#|_3Q@wS$3=rMo(BzCk@_G_vUw->e*<g%wGRsW_zm}=cd<Fi;UmL;ZvdM}T-ue{<2^C#t(WE%s4oD@hL35io3I#{X-C4WT@ht=qu$cm-j=wpC+K={@vZ3G$Bm+^g6j&n0(2ClsSEA=AfzU7piaafpBV)m$gb?kHC$NO_$w`VtMDuN{9wkp~FEHVgHNNCNqe_%mIkwfwhC2-uQzUfFR0nGc>F1K5JQFBmS=6H0)9xw1j*EHMTc+*QM&K5_q!e5?ojOiY>DvAz(B79xu#mWL{Ym?$M5NAuHz^sqAbP+i%|S{ovq#Gi?1(1BKGsI^5|DITpZ_hd2`>fQ!GXJIc{)G1D4$vA@Iv9v0@%^Xj*$!l)f@?3M2&u~;MHT~Iyw0e*_h`^g#<5o>1^y#;F5KxK&(UIADyxvOMcR@9m<3g>`_P47$E+F;6F#+#C1(7k@7+=m=)(4Mvg4)NX1RxG6e};>sf>42*j*dG`Im=ayMv9&T)mfU*1_o0lzr|6)|-^-A?_BU)0a<ny|W?57re3pdiK3L83yff3BV}?=yuu8=5VoIEaOoxLo)+gQA8o<i$r}dAIyJGroX!v>h%_Z^{0x9xjg<ZGs_05`H`L3mH?{BtSmkPbCSHI3y#jz3OGmRseoMhYk=dQp1=k^LEcqM<X+Q7Nj0qT`l1!vOh_rx6LdM@7k*<mq|>ImQlW!w6kQ~D^EQ3Ln7kd&3mW7@~6;mH<k&Rh4fg7hmfL-jA5;aPDOO5wji&gZ69RkB~_hvWkzrlM-JDj7z_uiz#E{vZETkSM3xVoY2+|S;7V_{9;jGaiABjNaXZ)ALenx<$pdBTdV#^iT))DKQ6ObHlA^@|`=v!}JE)X^9~y{;=uU>?5=7E5IR%f3)Ji+{DF#Nhd^N30yZ{|EdF#RSHFBqmJ}rKn)i|58;<)I`kYzTl-NjEDQ9>kl0Lse6Vc*zKvH52~TztW)se9k2UFV$lA^HLs1N-L|TG(yRiWKY45B}$spq8hCG!O$QNld!Yu03XIHt)oXm|;%%%alY$l9ebi)tGc81Z0qH5dj8hQ}dHS;q)toMKVwQ2W<qT9J+m#+i3(@jA~X4L;c1UlCTkeN9XD(|MvA4$SK7z(wO>ikz9*+#<ofy#fAb`d_u8!gtAs}Cva_=VC@J<wf}(JSbymJb9@EEHG6mEqd$=ii%#rpi4rD18s3y`vt4Il`8snvD|_I8QVu)^K=3?+2GccJ=xY-FA_k&jVV?un-BQ5?#Zp!y|NWbS)uU0yAW@6|_tXs<-k!^)@~}fMknRXwVtD51{Z$x3|60#CxLQTCxH3EI?;MIOt~F3wSv9JZm~QF=2fjGGBk-3PGKx5a;eA=)cma+VxalC;=@hNtM5_W3{~*k_9IxyH8nLY+;A<@GrC|Y)DT@xV6jt*c)^LpF$;h#i6yXP0dS`)Gtv`q?1jb*ws0ZSU*dZ5Z08h{WK8rB@O%5nm<3qEYc5gdOyG&FF#Q}}P*pXGVt3!?gFnBg2S^?Ni6-t8))WdfkUxy3jD&+{JKDzjt7r;S<LtVWEc&=;NL$XkT@CFPlfHhP=T&X6$D?sHO<4L^7BK{CUJq7>{U^2JyZ8eeg<Hl7JY|;t7t?Pg{M?rRO@rO=8I(R!4V+?#C)zGT~OElDr{Q4pcJm+nDCWHt*i4!U!vq1d?JVF?}J#wTr9K^P%4mr>F-2Jrr%7n)~8urO`dIFg+Aa`_%mY*F<X}AY5BGjKp26=-i<?nA50BR7^$;j(ENis}VoTGFGD4boa;Q;r(W#p&_j`Fpt2IVYaHgkke)x1{2O7hhevmKKXh*XG~3{MNmt|M-*g`{JbXWV4%z*mbZp7S0!gD|(opXhz@1CB}hE#~g5M%wlv-8c_BG$qCi?G+fucVrkOs5wWxrXd1dGx-;dYgC7oLlY#AB~Br80qHq(B=FKq;N$|`yZBPadsF@~_Hpe2Ka$OOl~Fj~30(#_!Y$Gj7TN|rFT{L@6tss7Z1vYKB1hnF6J)>$xkGA-iQ7~Xm`F$ym407Lw$ZW10H4~5xEr|=;>Rv<Cjrmvnbbf#ha-%!g`9RNZ8h4zhCgPZs-IHIg{`Iq{g_~s8xTBReZ+)9(-K%!JXeS)Gfv>dGU?#IStRx*qvZ)tqpX33)rphovr7@z3=WagQ1_%*wMsE=Es@#gH}o>mSN)R;VBbPoLIVfYa0#2kyv-AQC7T`W0XZuRW9~VFZS)?Y`d0h0IkWW$JtyAhQjvLt=t+evSnc&JmRdOh_1tBEn!FLS!jsJ#5EgjQ#;yhkG^7ZMR;W{vrVBt=hA!so90e_1vas|Top7nUwy%=N1vp8GE7~Tx<i;D%osSUi#<Ox4Osj28v?g_Z`ii-RfpQo9M{(_aR5M`CY5a?|`x)cKf25Mxz^?o5kQ%JbH~?jyd1C<<)SO{cFewp~_Smsr^@vC)%B1Xci>D{sq=Rcpi~AwByB1f#p_BB`o3h6cJb)L|3&jOrWIufH$6O0wmorX^Or&}I0%avI=SR}gLV>VK1AtvG^ypj++bZ}9g?|eu&20HTrHG!T2K|?4^mxNI1Uh18-i}pf25l@pkgC6!B-JDczXbLZU{mXlk@{TB3C*(4^WE#N$->L-4!T_H@{N38pai1?;so6gh~Z`GH%qIEBoMvW=fQK`&<XIP7fpCXnL|Nho1dy2Y~b}lDKZ~mV3YEdBYbAm&4LoVa3x-y2Au1{rVH#X5rnG5(nGu#olpXO3cmbtvdBU{l;Lr7ND3c%_Yf_C%`avK|7{b`Xuz3#R>Ka=v_uLMXkT~bKC4Uiwvl$$28JG!qQM*cIMyB}1h0j2!_3N+W<e%)EvuG1GAVZKo5x(t@yMNip{sCi^s@?}Q52*)q`0ObBt$<{DCC0zs#Hn=7`9nlMAvM<Lz_W0;349v2{8jy+IgpwFu1q`ce{<&*+KZuXEdW&$GxWx&@Q1^#}~%^a&OP}799mxy(5<<;b;V#=v`XLvqasI|6ue9vi2D8Bri6o7x)cT0a#_NFbA@aMyHA=<<!0-+2!uj_b75NfQ}_)I4w)Ya}n~Z%4ah4`R>EcUL+Nr(2lJ{y{U3`(BKfLdKxdG%A&DY?u8(=H-O$K_{aFaB?(8S7G72`r+`{5&f>k7IgybJMJTQ`XtpVoIynyv;RI{NNc*8OXIoFxjNTxep+aXc3pF{!qc`(i7KLe&Ft+eiZBk16Jha&D1rX7M(*8;TfdRZHi2QU6*U48D!+`9l+*is+bt_Z{f&2ySP^ep7NT5_`BzHC#)5OKLg>RK284y7nZ*6N?+q42(B@n9)n-WDoR@Mq|Fj@KNm9lM_{YS9AwNQp23!QKf)NBCeppVMve<fd#{Ap;)lx>8?K&tEJ1<JEi#uq^p!BAHWy`%6R)a^qI8N~Qd5tg1lD^BU$S>fM#Sao#I8ytAY<-vNhcN^L(&SduR#$c$kuhK(ey{1gCd{rI=N&pEf)IQt(Ki#q-(ur4u=^CBV@u0{|IRbqUsTewK*EXlnWvb%=>D(=iV27(w^4l-{bLhA`s%2=0ewr(-kd@g4^U$947rVR-RH-2#(GkF{TJw;*IOV>lNt}}yToZ{fRc6zjzZ6<)7WBHFX-tWnymNWLW0Q)0rKDpNMmCJUcxLgauYvBg(++AV+f3R7$Di}cDj^_f&P9Jf0B=Sit0hWk#?o!$G`Sm&9PysxumK3s54bCwQ^Y+7Ou$ox2^!br7|PFpqJ<uzA`qU0b<3Aiuh-w2s$~fMG#hGO*r>VfwQoOX&CgMZZvU_acMoee(Ji24WO#x@I+C!Y#YcG~kT3g9D<2d!(f@w~!ySVa8YN<=T)m$&IY+O}iCy986iWcXDg_xuxY{6tG8|I|fd7xwM(p%HegYw;pg;VCo7m5H;h09cW6%YN`lCTxAAJwR%d!8~I1nA)&P_N7;3MedkiO^xrr0TNX$8s$mPwo+8JFe2>2*X-&C%u|{kG%IqW%lU(ur>~O}Q#DfXh0*IL$GbmfVl41GoaRrASsYd(ohriKm4;bRC2a$Ye)o&lnKCigdpSNSLaigZh;+RQi2;D<XJ_;)!uLLXkBl2<$&9B)3DNz-_@evu9hA7b<Go89mV8W8m=xIM-j?^ZjNhXfEkFDnpY|QLtE3lg|BP4QTaZt7eRB4cyP+B}2nl5h+a`%%nK$3BQ{>Q8jL=Eaytcj4G0hUGcneLHm-p!jIBcm9l1Its$5JA!ztXNMCmE%3tcIWQ}vkZ33!Cd5bl>2?U!>R~kD=+yu^l0m!3?Z^j`1LszA}D+q{hD1o|HhQ8}P)_;1d9uNby_Zs}*z4rbob0=)*4p(01iL-EIx((=3Gwtp-YHu_RehfPmGF4wegS=`YH(yswu-yRaFt-mAnH3R<`X~_zlyMP>f$d_mB9eS5=m-*0ItdbGZo{5n`b#Vus)Z`!Be^k1jvEyQNiQ=M-pHhHAqT~pa#HevdLZe6WLbAbMq59k$jp?$!~oz5gCWqvS;fLD0UVFpMbPF{SYaLt>=<OubMM(?s8~>=)m!EC(O#e49}>ucu=pQ}ETGge@fc6nHlMA6=|V3}#?M}#miQ})1Zt_>-DT)78k(OZ9(R3}v(tU%{*#Z<eP^Lx!%uXMKSqe!=|zd{7;LwS>NSI1yaQ=h-fr(Ffjj>%6w0o1XU)xaG<3I#ITflgtq}ml3!~Na7R{*CTq+~fkhzMQ5sP?}Wh|dQw^5p7>#&KlYG!E~JAH}&YAY*G2zfQfBG8)Q%N6`XWemh4OGdSoiF<24H@8Q3;w0prwA%v>2UspIHKk?0+^%WRC&W`FEoPVg2?^?h5?uw5rOuR3bS>b;R<_t~*<BEF#!z+(vDDt!YY&1K8%N^Ayo+5!tNgKtX+!mt?5Wv|5}i9b`Q+6I!>rHCVmjioY&vo=)Wf!YhDWN*TC&mkgMLv+JxRiCJ24|l`5(E{9?j&;U<<myyF8>+&k%dlsu2eivY*ujx!_61m&W4+O%~PUd`7&}$=f$G(2U;k|9t(}6ufo(GL{|KCA0+0RKS2_bW4j{_kS^akT3wnx&5jA^80rUYKQ5?vz0@RR}}Q2s-oMabi1^A$qGua=xlv~Yl{3L!gt}`bHq@@fI~=sdGhXD`GLGN&AWpBr!IvnGxa!EdiYyU4{vtWuhOh9nV1tEF4E&dU=r2`OiCPtX0=M@M}PXrwu*JP^to?uH`Q~Lb2ftTv9{sN^-C^g?jAX4ONzCHSQ7sLz*dNq729z2RRDDc2(!UN)p+zq`N){*P)(b0uaT?R<=(ZR@*P}fvO1TEuR&sHdZkx1bdQ~cu;H{f2&KOjj2<b63DH)cf;P>nhbCe%LCn0)&(O)*QHFKzN7I?ZSbI?VhRPPf-CrJ*jsg8Nkpf}KI0m2DQKX4$Ds>lmEp&-4Wx+}}*b2j6h*|XO3DwZmdvAUe^$h%hzw0ISj8v>rW<9IJsn8TOGiUgQLs2!)L-Etk!X->Wt{n000Wl0H<Z~RDrkeMT1^Y}K9;VWLK^gmZ0GOb-<wr0RyOqV6aF@8k^GUC#+a)+V<Z$sqc<B<J42Gp|w7~$~tpY1@p#h{|s_vLc3wY;A4{@GfS=cqI6NElqz@A*|{UBjBK)S36tQOb1U;SdCE1AfvUJ-0FYgT_?&2?=B=Jv;u9}EZTTE(nfJwP$`9OVsRz9L;LS^b+aJ|KLgoWz)M8ZF_<T-ZZ?g_bm}Zq7nNsrV&l)9uLFptXGz7Fe6rzO{6^gF9Q$HZum(6^pTK5qr4^HPz}BP9az=Ct{6zgi#OzDz3Oo4d~aW2yc)(3Thzf3UXEob!hQ%OFCo|#EKCkp*<#MHwQV#@X-s*5xH`qD(Rj8)$bPwnf#+&Mcq837iW2??r7t)YgY=nY|?Vqt}5nX?Ke$#4zri)Fr1pg9;JWFK#8Kr)Tb2g`lxKPf*mAr76nf89bj<@WVepkhm*D57!}KBDwLaI55q|TQkG6s77RI5%%}yY1p!qouLmr)2oEx!O#eg;V95~cV-!JtEu^6M5n<i0)n*mJcFOB<vAl2cP)>s~5e`AEqi=o9j<IPZT${_ESxXQAMhB}uhQ!tcC*YjBf1QuXCP(3j<|>gN`6(WrJc~%KWuF4vZrzZI;Lyg>_UKP0{+`UvkcPtMH{ehn(_6gt?%y$&(xCm9QIC+>r-GVcrYGQfv+i^N!pH2iY4orvG_hTh4D4~74kI=WwGGcsjGMyktO{;|D{*qcwN~Ro3v8A4RlO6LZ)2Z>;mJiuB}8Kll-_)!AIan?G9xYHl|blX+_lN1GSm`DbF$z7IlTI<#Oh^uIx*>qWRUi1AS~6U!M4DQf$GJCg9&h%9&Qj+GVk$|I0}inBPQ5^&w;3t=JLvH_@5A53Qca3Y)iv2&vmhF5XoU&jIkhuYoIm*QV31;4Wh}NkvkIx{=D<br8RY=kpw?Tm+r780&No=a>i-;hGz9Xr@~h7u-{QvC%ZiHq(ualV{3^uqM3)++2#>H37Zd^5bc{pax&~es}g|>wP`*Wb6UcR$O|1(1w%WaM6)W<UwKQBmh4dGTNgp1XS3WIyZVJ5y&YOE(2u4E;}elu72kbmPq%@(!87r5>l_kQ<DF%kqnbeldD8#fyob&paL~QsQL1p1q(eDvjz>hK+(bvGg0!OI!j3cydV29sQ_4U)K~~3v0EQd0K(m_O>8cHGoqEH^8Pd#1P$znJ#B_*B2`4$YQiy2{>!)a`q(}Wc%J`95`_?fwug|m5L77kaJv*5gM%Os#$tt`tgfKL>+8u!um-554+wq$K_%Kkm?^bgXzSvWbsKiTBa0AGZ)a-UJ<E(ocJD$Y_4+lrFr7C099(bZ0W!}NgCmCdYVn>+hkw<Z&cb2fJLT>SND|5FmlhgQO<)LEMrJI`$7x-!3i9iw*+B|nRmZ(qWV7b-%V5W*lTW)yb9%i(dV0S2dfe3yr1ihQbvoBB<tP$fU5-7~*@Mm|s{^*b3%~PcR6weq*h5$7n*!bPKJ0inc*8Z2^wG%&oPF#icjtNfOx;T236gMO{&(V$~f$HT6yHpaj{N$YnIp<-A+ApeWg*0fqC_=vuTr5C$FI}#dl;g+8k8SPPkF6_T2%1k%QTwWM;(1mZ;xuIrUFS03^#GlVW7iS%4EcpXZ$nk-pQQ3wB60uL*cfr81{jA}+|vMj_dR{EYB2UvYOx}r+5G-m(-y_a1=w`bN{kBIGPT4xF7R26eE~{X3_4+<HOYg{W4vMDnjpQJ+I+)Ss|KXqA^Gk8_ESh+dE@=b*ys_1K;+=MF)pvPj0)GvCgD3nPN%#%q4wT>51>{jPeiI?9>{YoM{Ha(!-x}#+l3Rm^Se@Mmh$+bO>g3DyM~Ru(r{<u0yU`wcj`=vrJv-B+Y+M~X=Dwkfue<83J(q&g28n7ZjGj*ISV!+%!DbPG4r5SO^V_)FhNa6?JAZn!;B%Ouyz_0vpNO}bia6z6CrAj$D1*;s%dBbu&jGE(jmI+rFb$TULg>i7l?BV6wJ`z`kO!@Q@a%~Wvhq*k+7$3aDB-u@J?n7OSa64i}|EoLuE9d)~7-+cZl?zM1olVvpeUu6bSF;tw|kcFqYSt*nV_b)79w<pDW?AAD+0D?eew<EhMFeIpvS(m!|}_UKXhOH3y)3&o~Z3UQ2WXVR&N-R+ct@SP4xf;0v1O0<<_QjB;fkmeHQ|??A8aGYWkI75UwV@dA;}F!9WX323Od%ydP!+<MA)#!AYGDKgYJX`)7zTrs$jdl`wI-fI0*=l_x*VcNve8^vwkhMs$3TcUM9pLg+@hk`9uz!v4!a$VPRgrZFF_{H@N-YE+}&$E5(o8c4r6+ATsIaT8tH@E`OIo=>=8ps7+_Yx*6-VBz82Iy24VKiI?o|2;~BH}<4T$;p?;tU!-KD1@&hq8T|4w-1%pW1EMD_d%E${{fs5}gxj)u3wSREbvqGC(l>2LHRoz?ZC}f)5%kn9iAUEZueQw%EZfI92ES&`@`F#&Q<|ov?A@EW$NVhu%&wmrYo$h`s^!EHR9_b9L#Uej&UpPHs@wkM+5xIB$x@D#7YPvyh=yuy)=8#74Mgl1n&E=ufv!B>raJRhQIkN@~DVl+e}>m+kvVfL>vh_H+E!(lKMA29`Pp?*@Q=m(q~zLlu`1uU20aK|RXdRas4vwV!|D{>mZ>^rhgVq+Wc8toxJ_k0)gz-L80Bq*Q4SV*MN;L6zY7x1khm#ftBkRerdQa!V`|ysm*P?$!7l!ds9FS#eRBDL6n-r7_w1|0apjep^zlGQc~2U~sZS>@8Xirs;<+0|B(Lu)V7+;f%TYbNK^zPWJGDcHWc0+zVAiQ1qH6s#Hw=<nA>*#ViW7m(lNWRsI6c@G|h${jw$$Oo13drD|wZyeZ`M(7sQG{rC>pqP9b+0HI<-x{Jv729GFi!vxbsLQkF~I#RK!%`VjQBiZv$fa2}JjWL>^%hm5+wUmeiHIf4Ix_zhd{+I%The#P&08kaZCK!M!5EI0aoP$uNMf8MCdw?R}$+$3)zohP_G(fr@bg#{K(Pnm}?5nScru*2H&cn+V3P4wWws1V|JTBa(_y7)Oxo)vZGbQFt@J=tiWHl8JVST@6h%&Q_y@lnX^zn1|$0}IaaG?w-cM{SRhEp~Ta*38jaev9CgyU(*`W4ynfW$#^VS-7Bm8>`}d0V9=H}jSgs|L9C6Th@FfEBEbgWBT-46p`(_u$D07s=qZvH1}b92%279U)`jPDwzb2yBT2DyL~kMj%Os)Bykt01V(k2@;@O8hJqi6yXK%req7|A^<b!laVUOM?D<Q=Eh;<6=Uv$8eji0nPieFrARAx+FRaDZ~zFasxtu=1hE9L1iRn*?>+3#_m6SwKHj(1*Cm7umBO8RDBy$KI5Xi0Zp-d1MOW3q9YXi&%<P?2smu=b-#LH13!$p>wvhdoT|fWz^>z-QgG?2~kr|)MIaglG?sx33```atXNB%@+h2axceh;IU!8R8_O(CWgWX;(e#*4cPs_W+#kG6&*YK@xWdCd3*eHDH{LuNMbbGMdYCCVcyuH(I82v-0vCEf-S@%JPN?j=EY-0L!88YYAMWP(#9z$?A*}1uI-+~1V?p`;C%dYHPb7OZca=fAzHQ@W!;M2w^jKsyV_FX%N{LkGPvOesE-R%3`d&=&xDLa3L3?E$Hg`0_;s=m6m+F`#|*zb0i*LSlYTWSLK+9@N0z5Sp2Yul^s)^$W9QQU2EZmZfF@$~H6r|wr-M+qGAMo{ROI;IR{-b+r@T%fmh+Lk%p$BtF(%cM5IXIgEa=|wcrcRn7BJ7wLtZS!Vxm48?DA5%fqM6TT;hPAboHCM%f7e{`VwX$VKJqTx#!H)e#Y@facOIQ6p$lR_s8+X{sth%siJ5SfTn$GszH`gu0=5^ZIa{FRm3gPQ>P~APhR`-_I8@uMr&sEU%d!dGN4(<J3A3n&dtm}`tr|z1Y+R(7IWyz||r2Z6#FAml2^|(rQZVy|uZ%OeXrgZs4kXdeb$}3c5$K<kFu4pN>k@BO*1#$3Cov$miFNaKNm@o$6-B#z{=Dv;}Y+kpV<|{M!zUs>S{mKu!n|ssskD+Uh5FF&saCd#|m@-R${dN5L-iG^52n4M`vNgA3jsBSaE`Im_>0pcAL)`H7Y2mW9F1hWyySBaWoqOOKlW-9YKZc!SO?{RzD^lX{F05#cmps5``gcab&&aIqhRM=*aJ3sY_Fnpqwc*scE;#by0R|IrU;J{s@Q18xxm!A>uWD@DQE;R-ZnnL#ZBTGD<7IYHd%4G4<^7bj_AO-WJhMHza;+Q*n~P|s1szLO-PO$0pO-76c$XA~CWslz3JMc629BH{SBwj?JRON8i7h}xPj=$M;=q<HMxhv&hxH1@7+qL$!y-c=F<GH-;M%m(`d`~Hw`sGuf!wY}nml^fyZe3cEz^dstCb05=`QSVkDHYr?nEy5-a9tI<alDzzzvfMQ+l5=S>W13hfZDPRazx8aWS%)RynfH>jKTyyS$!nH`Leg`8D`^zbCAK-TL^kD=$|T{=bU!b?Y8AS>Ig^)`^RIt|`Cj>Vj=qm2FL%8WM5hw>j&?=BEoB8XDA<6+ZY~VP;<kg{=(@UMw~wHuA9+B*U^m?8cTWQ)<~l>2-IUkzo-tC@9h*7mzYqEu|P))=TAfmKvFTz44f~N+pVe<28zSTwH_}VrB#_R$vs;W@-{_6K$kW1j$fBDw)dyQcFwxgi;DciWm_mqNIQ&st}i3=M?HYUE9(mf@8BpCVe)Ti2`n`6)P}Hj1drQ0*B-Fv8t(WD~DU#XnkAVE(2xyk1=MUY<&;olabt>{(5s8eg8dBIx`BEhXRY@Xc%A=ny3ONdK@UCs6AS=pu3m-F7%H5wQkMTXZDBBZl5E=tQFGc+Pj{a9qfO(=Dc8+*>N{sP!O$zKspZ&hvSb3?$#P~c1SMZcMi;xrR+imX}JCR8<P9n!Lz*uod*WQX#>drJ3}Pk##VC^uB?QN0~Z<nK7kEcv1~Grlvoysi3}z#Fb0d0LBYb}K!Z_8IEW5Fm`VXgM?-;PW5Pg&C^DK0hJj8e^iF~Puj15ID6Yb-O=<4k<8E+I-G-Q5yLX;UCY5yHcJSXDzTqJy>SP$OQqjtEqLh#eN=24vSrV5A1$eB`r6Z+|#3dsv8ja>b0VsSZNEPQHSGH^m@_=MY$cY223j@O?mnG5zTx3kpU>0NnkEK+ujM&72M2Zp`Q&IF-%JWd3iTb8iGklr|b&}P+&L31}MlI;AG4ab77H`9H|3i%2!1k+@YYoe!5st3BL6{IDu9YMa4R}NoQD{ku=~&V#6%nO4QE_P41e>s=#Bv@~T$LojXyI@ikF7XjbD}D0%n-q{Rs{>cR*+Pwg9#1B02W+EY4}7sx5swsc3pum%Tq>VDbRY71t_AI(wH8nB|@{*MwP5?Z70X#$DB2kZKSHesxfi%w9yTjWon-+77#r>X6!9OqL#F@T3-R0K$5#gtTHU53<So39^6Ncgq&EpvO%aIe3HV4!UZEm3YbcQ;(U0$F;r{34fWa75i~2=A_)z(Qxz>76h$=+<#^zTbR)t>WT7^)Z7>hS#KeTO{hm2x%gp^Zor6o$^?TnFOnf@)t;bwr?48Y)*{)`*d=ce>Tu2$g;YZP!fYE?2fEfts4w{CXXs0V|&dK|#s?j=P1O^hdP<BL1qDY{?Cb!$g=u~Q1QZsc*|GD4{35!QGnz(V14+o!JC5enj>R37{sYLy1R!*zuS*QH`AF6=rUfqfEov5eEaN3wOsK=_W6|@44Rj@Xw)u0U((vD;jdSjF-m`no+(m;wEj!+P8m4aXr79_+d)QJriXh4yG!G@*5<A7Hs7-KA@j>Nm<R!x{`IWbXHEovnk7)&QO*qK6Y%u-GFj`$oYXBH{Y1N1<kwcH;-QMDKd6e+ddC6GxZ`ci12HfU|&ZKDI(c4Ia#1MVWlo|Q~z!oL_XV#HAHl@+TNJw;gls5QMLO&JH%%86>W6JE7f$+AdPW!dFSNO5r}WIkfd#ENK9pDUx{e3nzLAW+llb`dfC-UE}U2g`_=>4Mn^wIoDLf<(b!!eFp?s-~1I6R?|Cf16S(w?%MnXH8p4lXEOJZ-i2*0B3PDVh|u=KsFnt>B`iil9?UJcyT3VG8UA5>)X7&&MFKlLs1eFL<>b?U~oPc7805&ol%dtIJq7x7f9w6D=^OXa>Hh-xmCLAyV@2j^nKT;ZjhgQ{xd)8Zf>t}m*|)~ck|QT2P=^EIj4@feyqK7$;{g8806o|{d1=3b~oX2OZWCU=S<#oY+4Wq92gKF^5BHs6Kw`NU$RwJ_RZFA`D^FRa({K5HTX|qO`mNA(vGZe3UqN?Ii@bFV`=~JjS!i()kATgbc6DzL#0Wm=sb|D3NFQ658swo5LR$W61A%_YeC4i(!;S|zmH1D%e@CNs#c4V2kF5#tvF335<|Cxtm<a4!bsb>KD#u6an2$h8JF}RE~ns0lyj;Kuu00mka3ELODn09u|ktfvMm)oM3xjYRQ#l~{iu|yNer+gNwSA3dUUkq$77K(7a*c!t%rxIimXb?NX8FCwLlUGG7%n#yevStx6RHUn;6&{fU}YU`=pil%qs0n%jr7Ws%jNiBjqfzI5?t3fq$i+@O-F`fQSkzVg%%sG06gESUjE+Znnjwy==&XNR~_}0S;&&fCw}oBai@iJRa}>0YF%-$HiK!q9|%fovSVqFP2zo*p*BeWJb=g8y^ydSsV|nNt|ki9yB^CF`8T|F=I!JXtE#Esyv<+8-OxaU;wdQC4`2JjM@Vkt-OG8^RdLwWkYFjXspjfu({;Ml9*@#B5oj}CN*pUBCfTRBsoT8X(hF&@!p7`az$3_WpGU5k=QFw^=vt@mxC$Aupq=rLt^N3dV8tMr2=g;N{ZOn{-Imu)$LYq+>sfJ8ID~kr$tpr6{nWOz;UP5Ff6JyDB)lWEQb+FJ>LH3g-bce9Xa%uX}bF7d}-8Bb*-7xHP;sQ`|DNi)waDHBZmZ4894muv{9`dvwKaYGR7Dqlc)MjRFq?$2nPoP*z46Jk>TS$IVQE$8;Pvds#gI8C7(y6p5aq{sMWgM^r>1;8ac81*!nWbv>399Vx2NfuF}ar99dQ4Y^-4Qq@gsNPOdX)qV(YuP)K+tWD-iz#pwMCDwY(gz#botg@oqe9vhv2@%C*M0c-~-M16c><Up0e<`d;+v)MFufTkWSWC2FP14c>5;v;2pNfymo8tMpXJVam`8V?MOj>pOji{>#Qv05%&otT%{fZD42vFYJhqAF^=)}qJ4z`N=kiw$Z8UX?^WG%HG$CF9zqB*}U#k4<cA*}7&Gt0I?%`GLYpJfBQya%|c5V;gZpDXK-tWG55%F=hC~M<)uoezxi|;$@m^m1%Tnz=5StlCi@gEkHavEps(tdbVo1e*l6|0V>1_6*5jsf<RgW8Yzv{YU)jtYm}_G)FMR_IB~%P%Y@T`7RjQ(x-cw2#76|2yvUAhZt}>1#R3{F67jJzAyi@~TUHenQR=cWP!X=TTx(_J&EI}S{YO|*LqT!zxzI?67FkIkQ4VagI#YJ0h0bGygzKT5HCVbky`QM6X(mOroT~Vd&`i`$6_r|LRc!=P+^9>Mq=<}wFb1)Spk$kTtTjownm%J_5=(qs(h@5<X(HOxq6k_Mjl(u^6QN5&RaxxBDx?XC9#JSctvx{T5uv$2A(eP6or+k&$y`WH87>lOiOrIFxkMKO=rnNAOS441WXq_QY?enzRYD?FIT;&7gNXWQ5QH89Ef+!}ohg;UE|>4b+ub}}dX&6`KRq~U#(Ln4&5*Vw%?uG9b{A*lW~651<#M^KhEZ!{RP5TZcaM8oP#=3dRZz^!{!JXzLw$&l9KFDpi1A?|if9E34l*nq(pnS|(9|4HmVKE=!xN&kzKLp$bV5o+YzKxr(*&7GRc!+UViT358`YwqbVF(z%Ur37qHRSXX^LT^v#~H@%*bF6D`Z57BG&^85K*XOQJ`4&2M!pB6l=qR@p0D$3kbl`FbNoVbUJIF%Vgq`&;TNTF&PHUC59*>2$ZX}zg?!<sy2qn!J)xuP&{`IY*f%tG>;l=NgW45&ib70yM68V-><C<-LAIn|CZ3T@wRslS^sxi(|u5%+t%+;U7KH>d)QvPeAjjS(El6vGOu#~^VZK7sxEx|-<IJzf7a&O!{*TS-?urJ%WfZcJBQ!Dk74Tv+v9EC*L2&Vx0kNnGXJkW$ol`#{qpnY`kuRa>(^#~%ewpPtlJ)J?ws$!cgwsBl~q~!`@K7N<9>c!-_`wpu-Cn}x#z6jt~uzqvBT%a?>D#Y^S*P+4IhNwzx>#j{b?(EL)iYjZ~b{yRrht7AMD@tW#4bkpW_U%KM9Nq7N2Mm^?tLrryAvgu<O^Y?Y(u4QHNI5LW~O+wm6sU<W9`s{J**VcG~)NDi8(>JQbY@ngL8?R2(#v1)>Nku+k0MkUz#K7wBOE14>7#bYm0676r*Nu}mA{!!y?y0Ymcu0}dL1pn---WwL-pfFPPYRfh!*&Nb*R6C^MqK(P3+_*?UMfGAnZOgZ~$we}EVBrPCC2n3)52|zB$HvQ(D?VCox0M`%+^j8nb!@A5WPE4#$@_Hl;Dyc~;!?Rk99!xiu(blCwY$+kr;56dTb-7$tJ9Kn;s4}ld%R3ID1^HxrWxG~S)LJC!m0`sS%@rtskwgidW{>Rr!c?ysS!KXHtvo9|(ISO1=9=CTTc?5aU}AfBE|d#U9dqm5bF1=r;=rp?H^rgB<=V%Lz2RG_F14FRR1N1CH)XFq_I<jo_ag+S4=X4PUT#dWV<_{+{%_qf2pzxObqsases8Dqt~69CyS{qmMk<#LQr>;TYxk3#P$usjKIV4UQvRKCFUrKBnJRa~`l>>96@Y*Vc$+j3z=25v56E&lCszt#YV$kWOptPJ=AN$iCY48d${x9yzFS)pBf`AdNR)Gs!n&_DWRN#E-|1tls><9`e{7ZMHd_tl_*WUf*QbDTL7L8p6xod+j-B;oy$mj-G;F$c4i29B7PDTwl-qX`_%sqkIz_f-QdY1ulGKqxSyviXS?>Gh+H@t=q1xtJrf-=O;)(w|uT1pyqjb9kt(!ZfRJQ*kM_B+@DH95RM+i1}1%3miqqCO(Z@Oje?Dfl5_HZ(Rlm__T;QY9qLrmu)bJ5Avd_|!?9u7jXnX2n%=O;6vTPd@usHE0OQkwyQ001-qvp@hG9F&P9B8fnrhFKWs8#LkxQ;HA7)Ic#Dsell2h8ltlAQ%u37(fsJ0K_#E{OY}8awR2mE`e5Ma5ZWoO$Q#OqPbX}Q<@d|seD>ENT_FT0xQ+XRh)sPfuH90h`}(Sh>#JLWKp^SfSrvM_ggx|P9ELutxtjB4EIx*skeW;vA_y}J3MivZ*21O%2p(yV3m95(qfx|tqf1!W1jwPJ3O+IF+R~b0#EbjWt}nK3A@evh%D9Ax#_m>#fwsKJGO=k$Bd|A$kU|aSe1H&M}r9r@eIwar5xg-$34r`0My2C_WFkcMN{-kYohEbkytCYM{hD+sFsPMBQ)nWHm(=C>qGoXA+M;`U!fR>BsMU(^mqqL@TRAs_zt*tS4PXtT7-!p;PVLr1ym3i??EB34Tr2RUn|JhhAe&eu0qvpb3@LD2-9n60*jI2Qo)wbjaHq}5-9k3jS0nRX_s%<rVkU>S3*(&fn}^@49|90Du%9EYY7Ntz%p-uq%AT>91$gLLNXLHF^qVePuDahhzjaV{;p>-Eyh#_=lu;>FJs>R<xbap)<222acsgrbZ0;>h$X%53$HWW-;tc<-H`!jp&7RT#~&uyUvX(EX<o62*S1eJm$m*)buXO-dtu=fNrsjPU6Ve@1Q}NRB|iFo*6rWx3L2eE=<sgL8Y2t4ol#VL_I}k^Ous2XIlSrvDi<ivdD~o0uo2TWeZnn19pyc?{3bpJ2oZrwD%IG++@ClVDD>L_o|XYg_8f>L4dyUN*+hE|wt6~DjzDPQMyfsnLyU&%d{i0@&%tLX@@WQ4c`Lf!{;ki(fi~1}d8`cLEs!eLn{$}~MgJSimGF$T@pNKfDKBg1E<ClbdnAL@O!B;<H~^_;0b{XHcs0&61C_Tn{go1)iC)hyWhdo&O+|B?Uz66QO=bc3$u|F^sQ#M^DvcReLjrfcOdf0h%)#EGU||d8bIYTeA2wh<4Poe0+x3TbMGjbdE9=^Cjo5U7bb<tT8CzaAVo&GEWAVI;v(-_RpbdV8#jO3SwG-wYbl3xQ8e=gvy1K9eNv7xpx0%`49{c91x5S7XDnrXG0g%PF=?2d}m2<^Wb2X`}ex1m2L2ucLKr|_kIz%rf+~>PULB!}N^q>Q%)I#qJkrW$;g#-20>A>9AaAm&*znJWm{DrCU4#I^wiMM{*0tEiE8O5Gw#6*G3((Bh0e?XQkrk{u4!4sLiI-9)fT2CAH@EUb&<5O%19~S3bpyzn$5LH3wSxES{UNX8vKS<D*sN18%lJlkmke4E}`IN5TrGS+AJHOT<sD2m|8l%lS)Bi(RqQG@G2aQUkfnN;>!I9RCO-WIg9{}w?Q@8oUPCW$V$r*R30$cn-`wtZ;Z$85eKQ77zx$>bGsXzybXKJ`K=o$-h<01bNTQ`t7BYnj;Br5ovGOLcoUTEWAO4C3@7}N55h-RW0zYG5HLkt%TG<5Q2fo9Q#Lc72%h=#n~kYS#W>1TOwEeyTR@AQx$vhcfBlwvL^Vt<;FX4GnT3HgR4HY?D|z3_lIhvCEw!Oqh_Oz46>3iX6!H!zAHFu3w|8&I>M8ig^>ZD&hud)2&*qOcs;2+1i9JoTOnuDPaZ<^JNUL<>oT0IJOyj3FvLR7%r2r-r<=5Ns^FG(w9WZ<n&rU|9K~Anwn%$nxw6)r8nFlX3m`N>scF?UZyTSVOc@g#mM_QRo1ef^W6?HnGZw2Q1_o<)^i+N@=M&mj*|-Luy1XvC7(jl%GUA)Vq}k*+D088Es^>OSTMeq^!|rci!qqTMJ|?O<fk0vDI~!8<AE`xs>TIuxUk_bqPS%JHgjhZ0Bb5p(`%!01X>~9l_E2nnZEW#CZn%ngaG}UjN~U%1V-W&P1hTNsK|Tl24bc&&}aldY#avN*ENmGKdQew9G|`eic+wjH{j(87Ug5n#EvQNPHzQ5bJu+;V{nFBaWz|0_eFhfc|OtYD;c1&o>gYDN{Wx3W-*guRGni&67+TwvsG9hQE_nJljGV085A4-eaf}y4E9@m!0(CU!w6F(tH;RG_E{D*?%-YGPU(|29`+<UL?V>Ml+g>{q-30aa$&M*lNht5xqb%Cs4mzH}Pr>7c*8O3#xE+$lx!Qyt=jpfEW%c{CF=>aY2yG|FQ)iT-sq=$u}zdy&|C3b7Oa5Z&)453WS8tDd)?FFs0JMF>Zaqu;2AUOgQ^M2z@CnXy5!PVTh)9mnfs;QFa^vc{Xr7cAKBF@H@&`0n@9sEE>_KI`m#PG-q9#3P{x#E&0O4XX0*6>ftLOw*I>dC(KOobKNbO{}jT*o?*fa)HRMTW@ifL`BWm95i^w&YVolmQ{F{(4+M2}N^wnx<z;3iyg}f7qQss=VBpm*W%Vw`%)mez6}I#?g~-<g3XKG25;Xf(A7*@$#C%6ei}@-%5=q7e7EZ;7z!*jXzO)ShKz<w2XNYZZfo|qt6*`Nl#P2@L<_}9FbQtz$Qwf_9;5>cZ$v&VY5hzJZynXABnWsc$mk02|g0w4I<6nO$Z>Bhzg25`Xye_s!Wy}^jc*f#g6`*`O6gT3r{>4+AGdAAMJUx%-LbC_Bpiy?Z2`Y2l^-nV5o{{Zv#!vuWqx!W~E2)zL1l`e&;a;<N^2W0AuSb>8Z;#l?^B~SZMV2d|iB8wgk?2!(2rO73B8wG_qqVFsJsQKJAYKB47&XQPrwE|Viq*!t#89FJkE_vSA0P(-1Ylz&Zj$5#R_p!s5aN1(C4DAc1F0~6+=y7LV<Ul}1m=tAyEHq0a{Pj-Dty;X`_zpn?htOgfEZ<zP0`c@>+#4Jy#*}nvz6??<|iOh=<)v_NB+7eJ7spiCauDPZP24ioWh9&{S5;iEA`)j$MbX7=M6Ra4MjRm|J6-NFzK^tjHpQ|NPdK9V3-+*q@nriO-`TCFa8wHLEcnu>vV9~1MEe)*~8>!{(1!%wvB8U+Hc@2!Ce3cN-5SSG5Tc4#C;G17gM@037J1^Hw7BI21!}<yW2<(3|1!B-cX<v{neA6n*+5fDU{5+FgyXz0|;W{1M!T5O9*~x)hr9=C}tT1pqa^C0cIO;E>C#oB)CjA^jyrECrr0}F@%4PHG>Kf;(AeH<OS45>w|qn`M_&phOr^lU@sD>S9sr{dxR?tF2lK;`$20pgYkdfBFmd>KK3m@uwBz-+XAj}nk5o~RZDk@JDmRjv<7DI7_@8{Q+x@aFfUg@G=}2ggd*2U9i|!K>R}OtODr%(y-FLMA)r3Duy@zv6s$Pd*=d@73nL@?X{RVeN@hZ59-Y~pb<rUc<DBK8p3sAhdMXcN=rBn{09j-iVW2caGu2n1hGzpLP+^+}xg~3$)hg)ZOpQ%WGQI%y_-B@;8{u7Zx^4_=v}2XAEZ|$t<|+8jXUcwT64VZxOUJwJUGTtU!uORZqvFT=qQbS{WiqHK7(NNl+rMmU%s{cO8^BQRB;NEcW+8abkJ6z1akd!(9a6R&iJ4n=u|kf@8-F8m{FmtU*&O2fmdMl1xOAZfI(33^+mQ}C{3v2$TfPx4QwJ&jKK~bjBvPx<iW91fM;+#yulu<!lIC)xs*8?-=Aw&&YOFG16>`j&KTv+^Yd=Q>p3;kUhig@hsH=3L9YyMsSqrN9sLN>HfTsv7y_(&E#v3T`0tWF%(3^CIb)l#A^vD~ncj`=%A7=S50Bs5p*5eH>7byRGoiFOoalX9XGtBECEUU_<@D3-?wlO6+e)X`wFgKTbV}Rwc3ai|j^7s(enh#_F11S=Le;s02!ij8nV&L6-0Vz=rzs=Gr$N}Q;L%xQm^Akwpl%u3Dtw1^eE9p$O^VG0m0ncB&%}g|=_X&M$xEhk3w;u`r&z+bJp=kYFh+#PZL~OBiS#nF)+JzHB-9|Jw=Y?FD!eqTt9r<P_Q4;i$XyW2%tbi<K!psiB<A?bzx#1N%;}EG%|H4>?6zA6_!7@>UlcZJ6E-85IgCJ*!4bc)a3`wUgr5%U2c}|gmuG_s?XOe>puCK6&(GNUZLER35cEoJ8XP9Yjo>#)pQ~Np)fmnEUy<}mFG9(B(SzsJwY?#V{DGnx8@KWZobtdt<KrZOFfX>HnFW-sPYv>g`@%KRiMx!0E)~_gcv5qPeU8TO9Yut+f83}IaAB8WO<JPX^r}`1*v~h`+-}Q-kjL7e?!l00)x0Ymf*YD#=HKppVuc~sHW<JISRM?7kau+uivQS^~3I{p>hXDy>R9fjl)doqKc<Z6em23@WXRFB6Z`*eke-dmlvc~TD5SgaPCFE(;@V_C7S`0SI2}@i(z=2#KZ7@<Op{9F>=qBOkp+{N#j~?1x8@j+$fefQI0P%>C^q#Zeheq?47McLsx))XEJ>Wwp#E_iGii#GE^vybUNr?kBN1B0`<djASdCit#r#p>$JRhxQl@y|;s)gk|Z&Lr0^Zu(<=O|@MB!7g6<8edd(KwYm;8hG+-y2`%Km!tyBWeQ|_-Doz+0LI0+-yenB(Q-H<S35}!sC$=#{Ui)%Q^AB)U&rlV!3^<`QG0DNDYTR{dyuMf^(-+zg-Rp^WGxJ653t1hVddlDJ!W$l*VOMkX6V=)kXCrC7rDVN%IPOVL)~Qxh(_@P~&pOshw`!ct&i(2WgF6gC%Z^4WhXTovdB%yz1nPkG@3+sIay_oY2CF#XpY}@f0zgG~$1Ey8eplNDvrGb8W0q)b!C41mWzQbq9oU`D3_dVDPt+N9GT<^e^Iq{<NSloF9!5mlVY3HGTTgO|-6+bc9^z;e?!E?E)MF$N&PQs&=NQFa#1mqK#jT+9#dM+ic+=La2NjCyIFo2pM`|pKW8T_N`)`AWytcQ)$1Ru$Si?{I=rqwnNR8|5*b#4e~bvT33*QI|BunBRdD4*M)Zza{Uy{tON?V(!#d-+UAMZO1uRHnvDSGP*pE3mq}3&L9wJ%r@+o2@&St$^656s5syNx(7K@yU7s6Q*-9U(t?Y}X7`Jx35h!b00Xx!NPOP`taQ08flQ;3R6tX<BSRy+<$RjbD3IK142&q`59dCC51H9B74*6d4`vBsUub;Zz;W&uE0y+GWR?@g6sd^7dXU&RZsEU`RjP|%@+8NDNp#X%rgB+qlh>F<S^WqUyk@Yw+G;XQNd(W~kmI#1$ID}@SX~luJc!Ntl4H30$C(6lVDc}iBq)dCIo3V4iyU@JVCN9V|U>14r%<;7>+VCtY*q-I)iKOw{wCrgF3+kHOkaOBh-`CKb4f%tnXP`D}xBK!MCl&hHQ_!FM82&OM;j<-YyCph_rqz<$88jb1WjFgf++Z&8I`Uncie{F8Ds%Dp5nV2l%t?USMMw@SIZ1P$t>)r`<X0KhbIIJ4tl7Q8v$AG*W$LhF{uera0hfWs<xGId;nu23tc)S7f>68RJaN#uU2$3*Az3B>_UBMvz_G!6OmbJ?$-U!SbAj2PqK)JAklVrRM>A)F96!j=m-N#PMg5MMK$}GVXXm4Q?{m=($Os84ekD>@G*=|iv6#03*JHL4m^+vQVaB&pXGsa<3fn_EYag^Of^Y6h_Pan&t$h<G*E43g{1P&Xel*yxKPjupd7i<%j+SLUN=A83Vx%ez5u5E0WVvH0R5_I=(-{f3-!GFdHxnks5L_)S{Vhv7@@Jt&Zms|v(x_VB@+X<*MWCSBUYS%F$RNw{K;jSP5)iN6&G;uVcWxZ_ZVt3s_dVO<Z|_}pVbFlYj=JiZv)^cnl=84R5C&x_>-Wj6z!bX7H2S0{w)!Q=3;8s&DYW26SdR{j1VSe7K6y758NM6w^27_MX9^7?_invul)ZQGH;HT0xx?wJNOlNvH=KvvG8)O|M<ckf;_DCFn)_}^K%jMBQsYb5q_oir8rNLcmUn1l6vVl-Li)^7AQ<w|KcVI;!-Id<>n@Q9g!CcBA`tl0_4mqX*G37I2^@rDl4Mxz5LII{m5Iu*dJ4ut1BR-RB@WG}2@Rq#da6eNaQ&;6(|twll3eQEUthpVS?q<8#Qr#ac^1B}l~H*Y_$NI(516-d08$@mDz6UlKq<<h1FZ`51c#4p{@FgTUe4qQ%ni80Q`ufUylfWzcaz#P6^b|6*9G$}V?dYV9(RUT7l7$)$9q9OrS9=4^u1<9U+{ZLurS|iJ*OH^RLZ-sm+0Z={FLB{yGj|GlHsTxxh=lN0u*8870;j^J=Xqr7Sy(F^t0E-&wZB@X1+I~5Er9w0w8)_0F;>{EVa|y<mFU~Ka&>LJ<fYUunn*z4;(Gp!&M<axtY;~gTJJ%l?t<=l_Q8N@Gbsvq+zQpC8LG3;qD~VZVIyJFuS4{;-pgBC(c$O^b*fim`bkKPEQa_OwjMR6W2W~*#YDq@v27sBK?&WF15J~wsJ&CH%uHE=@xcwGQ>!#jF@sC_*y4}EU=xP_M_p!lhO8w7e_L!{JLmRc2i%YbJH9fw5~ID&Ns&at3K)rYA;W1in6<D!_)!nCqzLBvT$HfP(qqhb*Wq2yxLUmwJ2!$*L+cxOUn{Gx>q7xvrDYSp$U#Q!F^);NWM@6y9_oMBgT-AR)WLED`8HVTh%z$@0zzHQCp5}$DW%uRaK$pN+vdP$6MQ8Utxd+yQBYca^c_$@ny6`@i!7E{4)BSh@v^iORs>jjJ?6nndgLh8>fsL`i>+uBzD~p*g924hNUe~6<66=|I~NJr(!!JY~kQYxQjaT)YhG*uqW%H5pusBONk%=AMB1BFCOcyY@rZ%k<#6neM>0)nzjTK9w5XNB@oypv^h(BK#|!>P4(bbeU?~qVLidvndW^3*<oxn{mz(h=)vwt>P>4(n@gnasOTR(qQx>blHaSPZ+^7ie+%&N*AY%`zc~l`>`ZXhF4@N%EAY-w-i+~Y(7v!GMJJ^Mo*@}IFG0T&lD=!g4${x&NqHowFwg_dkQWB9g3sspvMses&Idt$No>N~<Mlg}Ud1_SDW7yJv-N`!ZiO%!P0JDM2oOG3oW0oNH=t+}toyAsU{_6}<R&$=g=*Sj5Fz}54+Dh#!(imJ9G8kH*CRb|r}q{rU8pRTP6)k@-Y!NM_%O|xq20<K=Z?s8-UPoqgi=C}W=d=r%Kv)|piBP*AS`Vgif>Ao(FE}KbI&Sp4_+L_urfdfNTpVrD=K9VzBJHcGRiIY2MU-15h%-uxk(sVGofoOEcm?2i}EZM4XR7$<1segT3{+#$DPiQMP`k*4>WM}dOT9xu>^sz5ZhFK;uhOgNv6-3H3o2P#AQC{Enk*wq+2f?_9vOlAg-9=rU}=DL<lFgdLofUKz^iv#ly0uVQU9(1_L2PHRXh`Ui0>+cQ-oOGwlhEV5-J|zs+<z2CZm6Y7$)DJ*^YEfvymeK53Vop5D?4v2{(04An|9Va@b_xRBHy>#{vj`EG4J<!9&ws7v@lDpbCIQpO^K(ebQCIW||;&LGJ=XX-OUz!1I-7+u3F4}l+8SvR@Y6qS(%%TS51TTv|pNtrpf8D1p$X!7$T;EgEhI}X-3{h)Kp12xV9S07F2%J0bUVh<>_ffY@Lu;#{MjOip~B3!YVPNXUC4i4oM@}ZsGErzM4M|0z~M~h}5A4~?W{c}wSc%^p&{XEOz&>D}^RG}EgXgOk16k}bQJ~ChQ>lgF3jYeQzbo&FJXN=fxNyi}EM%^g1xc-J^7bcu+`py}EY7B?JkdU47NA}*CzVil(c!@RHfV2%mB4Scim%m)-nUC)DsI<zL4>~EkdByuTg9%Z&fu4(6eZwRP!M?vua6^#Q3X^jbURFtAdX|20beiDv34~=Sf@ds>Tq73neCASq%KyNzf3|A5;k-8KwcOq>kJsj%^rNl+OZv6mqB(TZt2t~obMXs3hZ9IGb<u_NBa_XVGIjzvokUp;BY1kvulV)~2w`w0!!c7y>uh`48ZVkfK;0<_oIb-Vd4ZZo9Ep@2h<PhIcDpDXQ&5RW&X^kzG{?y2pcX{cdT^K*6u`Y^7r?_xQ5eeS3!OtZ<QE>wE4VmT^^3FFM(8j_ch2xAS1lgMrcV^ekjcm*!IjgIOluUShm|6{k&L%v!-!PvflsE~icNz?77Zd&U4y+*?v<JSEBHGCsTIJG1c)Lf)w1^5+9xR1mi>A%1RKWNoWHK11b0d7^%5g$7#211;<N4vg1tgVexg-S4AqY|1wC1P`UynK8N_JfPv^w7*gg!Lj3tQOz;ztP8x1APDp_`90^SPtGBY)Bc2#dQbi&^a94b$AldknKDgtE$H+iwdu7DwWEA3ZzVEXu_Vz_<uL8FEMwgyp0$o^YO&v(p}2f3@80Kg#>Yc1zGLx|qPPk_uL+tHl<6UPdp1cKlju+-F08)kKU7IS-4(AP6BB=up?i>om%@Qq&TZqW%xX|?pTz>qw90X{~2Jua6Rw{@zLYc*{bkYuTLGL^hk@;80}(&crUD4kz!n9j+$jd3~wkZJ9ADXu)83XB%2PXt(ek{@Sph<rB>JMyFgC_M972u{Qkvd`Z7g|*na=38e={MsyoUTYO?3OV>V)o*RZ@GcM~`FqBoxP6`}`j$i3DzVVo7-!Xrf}+jMyrB1OIP`OkQM_-M?<r(ZVu0Q>24tMmw^)oeEyi?s+>nmXDhNunb<7_d#$xhJgO2!v9~EN%f)GM!?Vc(iHDu&MnI;Bdf_Pqb^)AFUHDXZqwv1F+34)caXixQa(XWU7nBR@nGk^6K8*!2kr8~)8N>UUrc{SbdtHb+4aM2?bB_IGffk&^9ikl?)3Jq}PATdC0ILMbUR#8dQNA0-5ElZ~(7q-~KHbtH2h;JwT2fsE7b8bO85IlQtSbf<OV3Mi8Enx%INZ7ebIT!zw*M0+nnl@4|muQWgfo_FLtU>hUYfab1Ud1B`tAi$+?w(lQacFC8iWw&Mo?!wYAKf*;pMMT)cNi3GkJ=etfaJLh>d6Ub*$hA3ITleJ^i^jTE6xD~n(q-mSuYCjFA^GaLAG-OzSs@OF#j(<t>>PP4f!x`);PMn;tkF;Ke^I^A?q^4BmiFFk_o=OptT{!C8LB@u^Dd&J<a6}7J!b8T?0u{wW5Z?H9w5FbVY7Bh*&BldE`%oi@zEM`1xEtO>3C}xq^{;Dr6d@i+n8w*i(itC>6Zb5tDL1$g{s91Ez344sSdrm2jEH8gr6naT}IN+4bMi+PDQO#9;-1d|ps~P9nUVk=GP0mL?~UnhuV!b6F`~&baN6b=e7AoackbZZGl1PINho8blBZW8p3qhmJBkbLQc|A3izRn5#}QP`SFS#j4!(OQNY{m_zPVG#tCHRJ0WRLocqrjJLh17IheG+&y8IO2j!+oCER|?e&<F13K^4G0cHYWINaSdObt(fVKd8IMR;+TMzfqG1zsrAkV-&6ZSIU`a%gsgUcv?e-yp*Cqtg6LF6m}3tzO$JTUhND&c;({e&cVMD%3JimDvm(BEt3k7(Oju8{8dE>L{-?viy4ta}}A+#1os6h@gJ_3{J+mS{)Bkl3xK$xzwk2^jKQ`hX<L3v?2f^!(y6lZqFQaiC~0_rRvv!1_J4aVB9<-qSZAJutC#QW#O=WCT_D;ZkOK_&h@hLn0KXBF=bpas323bEw;P7?^ZL3&5R=-}q&-R&v%PUtIa*5|K|iVEvsy)Qk_Wc}MJy*{J610`c0a*H^q9a_7vFxJ037e^y6*p%(vTpIY)YdYJB5HI|JTK+lzNnMj9=IFtkhU}?)2+|0tpH8o*q6x>@Mnt^-GgIhls{D^(z*9zM%@Fh8c7MTN;#7Z=j7R$<)nR96HTPY6tMT>>Ko&nEL{Ti*V>PiNQz;(8c#@)fxgNJ?*5BH^lcmIOzdP8o%d&w!i+=jM!CcGe3qR8Z{eQQBvI%I#dC$XmDM$~S9X+fGbP<D;FIO^BJDi;)_4LW2_4&tnm&dSh4BN?)l5=PS7V+3+~2Fez(?fq*sEsv5}3?4Mmp*KL6l+;iW2V^|3kZ=cgNLE8M*)b52H0)lmd0mgZAv;p@W#T*-<m_5aDi7a<NFK6$B^HeHB{2}hJX3HI^BJ~xpfCXV6fBACP|>VBZnP~M*w<{JIqiYeqJGgK#Ve_|%wOK5MdFJP7t9EZ9^itcm54BaD?eg)?BBs1q)*;*9@w&OWQwCz2VV6+!j8A<mHwnw??bHW$5lQd>qqe1A5Pv{9ND~9m$HyNiu>#LT;4UI+VNJ@hXcR_6`~#8rtwCgvM+8ukXOP<HKvO06kx6hoxG~;i@Q#YH2YQldW0tqOkj4VThhrM4TljuWRMs*sa#Z%aM3+yihhgqrutKe3)fWrWsf1;5YzeCT!n6%M`F}@NbB&!W9`H4>a2-I-vVCa%PiC137k}e`cv3{6O?X64-+yTJ=|ky(ePYBi>2Zn3jUqiy@pi;@z@sH^?A4#IFD6vOjDxF5lF>W6veefelvo;6LJgQc3BiChGdqx2kr#OrPz!t>e8;d*hmkD3a{BwY%z%V9H`Ntqexb=1p^~dM3zN8WydNkAh3;0uL+mkPjF$Q`}x|`sm~`PVuzH<0a5`hQ#4c_C$QkA<nNB$WebR=a{R!T?k5(dvt*QX!&8|K)}UMQBK?ip!VU|nni43+gSm1d=gPux?FmY0MRyYRi`W$NsotQ))B$b73m^nB|85?9gNJ32D$IK1ljr75#Gs@bd~+C}cHT<uhEhmb6jij#I+ruUacOfagnSua-=e-b460p(Z^hVZ6jfs&hT^gMj4U#wsu%1Qb$7+OV;y^lfjeat*u2b86HNaJnFMfUh09VidU-iG6d(T+1r&HZ@KuCwRej;n;H>gdjfPoPgTk4aEwLDIKME6pD^7VVZ_k#UDToq7+|Im(hiP1jFszk`MreT@cgtQhkEk_aJGxszWkj=}qot(?t{oQB_W(^V5qGor0<EWn{~smO0<-u?MsTHJY!1L9gUyDp^bm}c6ku7u2Y@-PuWEljhID$FSL^RK5~9Fu!ZcVh?#d1rEE~_8khX++ZFgO~MXB%!%Kv~vA8Z~`6dmM%Nxo4J!X61>qv8p4$c%5`D}@8zRCU@g8grf&4NgWb1HV>$PFJIsrrJ*XBxs3HR2VfRT-<T4IG5HAGPB>0MF39j!N%|=aMV78_bhNowbTL(Rg;>Rue5-*+ks#tZkPJ&;XY4Z-I+!#XY=)f1S0%>k0b7>f*R6`w!lQun*0<bzDQHQp#y~fOK>oF;}{)4>EX^K60st-?$gm5w)`|Ml>9MNeWz$NGYR|w+pO&!YhvyeWbQ7uOs;KVoj@(e?YLNuty6PAEvLo`j{TgW?TJ>di-_;>NR(A1oRYC4w;u_1y!~OMIDxoYu|(?=o;eDp5WFpB&P9nL>$|W7r>lS%ckxAPtKj#wMmuBlIcYJpl_YvwifEnpaqUD;VMD_0PM6(&zraVjl^j19g2Y7{{xyb{)nfH=E}6bFaJU$hy~LsLG2E!+aLT<D1oV4Vn*p@h#-ZG9Hg5;FF8O0w_qX4GO-`z3@Os2a{~3gbo8Lw3E1jtYix2;{UFJ94v3o^20fpm@!yN0Z1}cts(g#t}+6J|_{2lcB9kn2iSkz)(6d?Qad7uXY<Cro|r2D}Xq0E?kF0B_vKbmB4NGokh>7kmv`H7XA1E-PPoL>@mUco~SA`lI-tYVCDyRNunE;HpLq^4HBV&zIs(|M^Ts0A57_w=iqe+H{4`bG)6h14m_zE{2$wsbv$x{>*z(gZjJGwdR>S}h#i1AevYj~!8i5G-;adauuOh}q}rr!B<o45*$ck+10i`=hJk?43b(PEdZm88p|uH@t^*pPEU-vJIgiAv+Z69E5|N-{r5LyA{g<A6JgbHuMsRnv(l|<H1dP&LdEY2&P&yMcWzb=gfZTIfJxG6@Jy9EmBBBhEl=_oyv$CDV|#ZiEs{fq)fhNPG*L)8Sqs>(vB-NZX}q4gQ>|wC8;7?ukuW>r}XrSRk*T5SXAZ1+7}^vl<-47uof@#kwD$Yo#TV5ha38#1+DgiECFIVz-yz*#9yTuG3lzsb&k_so=`^Gzbbrcecl*-tkgM&2Mo~V_VB9vhp<3i$6R~<z}?a6{^>rF!1h^L^n8n9Zy_hhqTb8;ZL0N@b?Ljh0?Q7fss7!BBADf(2`~pM3eT*gr9w7#g^Q+7i=^G28KAb`E714u3WmUjwdtddH@paRYEK#{mTqck$<#LYY&n8*Y*r^jMtAJ9`MgX(-Q*PvTM=?S2>OnJZy>IRVuyHSDb`PePA-6Sk70~AEXEkx#@GuOzac+F0z~<a6SnvhV6@U}-5MY&yGz^Y1-OZAtxwz9xkaKAN;wy=i~^?61w@oUhwpB808D~jff%dxWLj&gs}ZraMgVzaltf7ob5oKVc&45BGLiMLs0<cAb9d||?~(RWP6<&Y7M4nb<2A(E?q6|RWuVa|goNU|`E?0s!fnt<dPccJh*7|(#+_CL;LzYYPE}|$0d>SGj@=A!DeUpXD9=Bc@tmebM5mgoX>A$qI+bM_CFLuXMH&VhPL+(5HD|-dkOIvwpdPLtZ4H@o%({$0eHG4R{al_i4ga)jt^oJp2)o)}{=fM4+pY*Zh%+I7IcjE>W6QPl(f0cLD_^4izW(}OUQO};{#Gx(>IA}2+O2}8+(4CC9D`n-uJDr<2owrM@dWfC4N(rz>YcI;k*)LvzZ1^e!0Ao&IT_QR7$aLp_Q2+E&Mk{l@byO8=L)lxbc{uC&b9J{m|>Q401Q2Z!5P0jNh*WG`PQphuR@yBfk5i9j9Um&6<RknS4dW=CjEmS4uQBjPeo8T`+5sel=4Jf3L?JAFK8%7Uic8{>Q55|!?}R!-nYkfA^h4m>LL^#l6y1lTio&6fYWCCFc~sHegZj#h|lp5vB{Ok5X3vC4{6Y?*tLz7vvN>?!gnRmzdbZ?-mz(;t`0aY*~`-zV#9iPhvtmlbg<H50W_n{?SwWWc_38r6<p}Tw2KV(CyQz@%J*oCHd+uqbdVDkrF~$NKAK29G8dy^##vv{jPy0ucLKLBSvHnHQf8l9^;a_)2Fi1}-96+#MH+OCU<{Vj^L<#cFz&91Qi-S0FKSm#Gx6xjM}i}VDmk~zkLb)I6I#gWR%7VWxW$%}t%>H#WXnU><7?aQVuA$KfRi!iw2Zy+hMvWb_Vbz4z)Wc3zyVuGPpa%JC8bZAIKSXY)sgA2Di-i;I6*O`ZR9tuoN)lUup6OaW<QJmxHVXRYPR!43NQfmcBCT&CJ7sJ8A#*7rLEKIeGC-&(j)XE0mmbs!uWEs8@L;T3_zg{D@0rl0o%`FuT%F?<s-<Vd??ZxqJgiy{|MhB?dXO@Xr)S^n=i+w!}B$~$cA%<B8z)*2~sa5JbM828i^;B`LnVAZh{eWCxDL_^WKMI*1a_UA*nyII3CO}KU~FpDM*z5&_0b5l;WdQLvKd0Rk(?wSgJJxt%>H#7X{G#$#1NJ;OdUG=0B=OEg1H*#TY--k<vS>{HybwqC<lUzJohaK~ZILj$ka2o;GuU9MK`zkR(IzhK4;$430L=BaJTyRy7Go#R6dhUrZT}-`=fRtE(9EmVGZoc}H(&q2-WV?_PERTpSI^zbM|E%z{lmaeOb)`VpIQ(Sg6|S>Lsc;c%M{3NAWMJj+upqZU5HPS)HuJgj<ps>D`_tS*yI?aB5_1zSJt+Gc5l?5n{93q<s7U5gz{RKXW0St|@?8i#^Ri3}4kOqDxL3@{AzUJ}su%JW+|XK?+j7NMlDkZwxEVLV}BHrhIfoPs;{=2w65e3;GEHGhNmW<4*GF4P1(Wn_Io&iQOSxO{ZT1;#<49ZMqdSKAFg3B3g7m6m6?HOSeS5qtTmK*ddbX~Se-CN_6Hur-@J^kOLP=?76rJM$0sQtD|33b2PQRVgoatl#~&^g#J72Kr@#0Arx*Mjvc5WAI63i^JRjSj#&FD#Fa=B!fN(z>XOSv0@dFk@d9HLym0v!w0aE0%pGVDMa^hk7UDa)u}YHY^44PTi5Vd`h_YYR*1ld6FKkVE&N!FyPFGFSo(hYwLv?q`sEj4E-Va=*Q(Rap^#3Zw${gT7oJZ-?pV6@4*?Q~2&g5IEXWlqYp!K1eZpk7@GKOwVAorjAs$$}WjB3kS%B*KGA~Qa^yEo?DZGzP4fPW&`a@8Ht7H5_;M~ANi}}s1We|=TPxW1C^vcdO&*piYHuNM~*~!b#6qX5D%q0?$HJDz0<)qj>ps1@dasCVrV;{61KG1^DKHZ6&XmgqqVyH}duP*yWw{4~N>MzQ5<VMt6NoivRf)t8G{~{MwaSG(nqv{cOYfl+F$<Vj)qR7?xiq*#<TAllXIDTKibP#~cWsx2RL4)=eS-d-i{}<&Pr05}C8HgutkP)I#I`9@Di?kZt;l+Co(woGaHnQ9fM%szB!}70+bX~YOY^lD8^2A<~c#Ca}Xx3DYhs$_7@DZU57Rq?Dsv;2KN(A7#;CS6~Mt7wOE*(e+u-$C#d#2bqdu0~|Ou0m==c2pZH@1SLwTqTf+^iF6Fe5nU-9mxL;aeA|izFHFaLPhOWZ3X?3fj{Zbv;;guKM7fDju+J-tnMX*DYonX`2mA=T<m%K8b!zOvm+<tu0<l9oKuggk}s4uGQvvO=)n8CPw=Gn>{@cycIhYg7Z2m^emK}Y+AuMHo9i;zvL<UZg7T9jyH82K<)kp8Xa0}x7hD(ogm}yYF#}-781UNn)`3YB|`Cnw5q&p?Ml-mH`C_yBkctsII``OB*DU+gE8z!Wjl^KsdZNGf~QKbV51ZDxquW_G0v;5N<U{FLNw|NH4n)7VF1#!xp-o0^T$*YSUi^5paCNUiyy^<znFfibWJ+|$zrrV+cWK;Am;{?=}iHQFx)~er(qtfmvREIMb^gQ%TZMtgS&hAeJZ|pLN~TkgXdpu_%}pa(M_p!ESWzkDu!zEk1P5ZuyVLCw%vK>lgQ8!EGt}W;2$3Z_3+WyLjDJqYJ4vh5EhpYBq?Rv=J22282la9b+hS$16rbI)f&r8Xn}P;+i+|ETros&FMPysz)8T1SO`I>J4L|lEY;|E7Cpe?MHiB*{1Izzpz~|QP`I=Wo^7MW6>S*5&}fNXnYMJkBwFmJ0o>%FGDZ`|<2|>J%M+ODFnO&q+H4*TG||&nQ((0CZ4cGRT7M34cu8Pw#<?X9)AP64r2!Oou&iVT+^>C8JC@l0ecr%gxZ5gHiwHmn&Y<~+4KrPVy%C(1%8Z~G0IMH6enAy99eyVi=)?#@%X_`;4^Z3&Vc#&6lc@m2yrmvakq9=My%*fo#boMGBrwi-Ut|#KAE_Kv3yQbOQ74t6$Ueo;KqmULeNU}nyqdjCKnY4<o5i~ia$GeT8dUPy8nHyWvu#ut2XI&oNWi{-ho<WzZUq!-fgdndLWRmPB<WE?ev0@7E$;^M_BCD*xf(=+tP@&`2Ur0W4_6t5F~6qlFE`6`G-@KbP&}z^$ZgvFpB($(Rj{@(n+TC==&{pJDatrIEM*GzhtkYhtA1y-rZeJuQ#uL)B-s9<u#l2jD64A-G+T%c!|G?!cz2(K{bPBRa4^3TwGo`_z0)28C^&v>@&p@jU>U>eeRp`B4|9>tf%KAuOh{ppOE?D%Hz`(_3)q*N>XN_DcUF8FjO(09MmqFRQ25_Ya;+AkV{SByw3_PMX9Xc_#ves1ZFdo0ki^0413J+zqC;ZFL_zyB1LBWd`-^-KEC9bjixf6+14jvtGc?#H<}h9^mfAx%dY_t+;<<C#z8;bshTkkkN)Bt}B7t67u;!-%A%L92Td@W8PejY^*Vn;G4Ld4;yI7+Uu(5bLF%buBa3Q)tyZRc+&y83BI206895@;x0}I@LeO-0s)5_ME<_Jktv2^)9EP<pm{X3``oC6UHNoURyp5lmDXiB7)w-Nr&vt{sPK^JNwyc-WGz*HKO*WOPtvr+2(s3Sq)Zhty{%GT(U9(S1joZ}8c2QuGp=^p`QcHBRaogyA(9S~Z-LXzmJ{z;v;u4ZCyfJ~aqnGnN2;g?5XSDTbFgXvD)JH~IITc%?M+(Vzsl*1TwJXL5ooRUi73<_wiAKbL4>^n{VOF$2o)F-+O93aK8e>(dz>Lf3GMf~P2p>y;~cTQaQ)9vfSNU{dy3}1W*>(C4_b$P!$tD$|6A8mQnrH#}46Gaj&2?b59Pymm&tey0gLU>;M<`!*&@)f55H_?M5gcrEiv(+hv&;U5cf18h1<8;;%I)vzTQ8J7y^j+vZr+h52#tQMh+#nF)A>OUXvaa+WYy}GX@PNxxmGPi8e*#v3N?qIS@ht7jwwutl&1=FN@>y_!RRt}&PdrSqU7HdEj3x8;->CgRsQ1$kEn_h#l%eE)ivl-&HoX%)?o?j6+M?)VFR+PgE>ois74Qg@O>SZ1IR`2Sca6u`c5DJ1@FFaAF_+xjFeaIZUI@-&ab`_i%7U9tyH36jgDUCSW~L^qr=5bV=@~YIRlwdxrcUB87{@SMR}ABYmH_<T&6cFl;~Gk6i6j}Y3Rdq>s~Qso#xvgLih)|GV@nnC*YF&HWFlMskf#a#JYt5CMxUX%%Rg#&i99DAPqUdcuS^wK{v@=crEQ;Fnhm$D9RkD-)_8jGFG(MC4AXT;_C_!1dYSgXsiHMnp3G-{6^9a$3=F6T4VLP(6JX&h-aiMPKm6H3XKE5cP18hg-CcvTX)!{5Po(VO$rP=sU{a_Ru9c8Xr%SmOf2wG5MP3Zb+MaCQ?cpO&ZrN_RnM?aSM;M+erv}0N^|96a%a%3CDIJxG1?Ll}aP+LiCz6~-S$Scq6x=n_y5zE9rFXc8Ilwjv=_TG#t$v$#HFldt@6j=PW1RhLG#aL*O$hmu9sQc0iw!+*#ssZ7a>`I7saJv+3XPDbWyf6yg74xeZEdtVtu&rD%Lj$KT**wQlj7hyLV^f@-JL@O7@MSNQZ@eciiwJ1AD+_8dir!jt9*zq>r$N;EsalzcnhZP)(l5P(4tph2FKbBSx}SlMT5rj?FOMx^Yl!7dGvUVz+?9jpL6e=y!at71j0B)5US0#l_hB0<{foK$#!y3(=74ODWe9H4V>hrTA)qb@Y>ytK?FdBa~@DCwx?DI8vsG7qLz{N&?$yRI6z)i0^6i|tfQHml4XIj7yaW9M!W1Vh0l@E1&V9B4c`ym+lZgx1=a)}@L-J=0%F%J7WDE26)zk+2>Ds(?jJ`)e^jXAiG36SGHk%N-@tL?xiDU17oAOBQEUih-<f(QQ!<qbX>*ET2+`LAZ3-t2S*g?iyaaCW%@L;xi&0!5DCMcdFskFb7x%n`k6Dy2pN00HH0+E};v<(e4@F)#DV%H!p;S!0<wt$Miz-OV-zNFW?_a7zKKp|sY1oR-5w~=AjR>w{8G@P&jVO}t4$Uh{DSS`9(}dGpRqS_%Ey6gF55V-LWjn>Y$W|p0=Lr;1m}~c^zA9S{7KNcjZ-L@R973YHnW*nWF03}X4bi62OoNM1shc{ua_e6YOjf;RC`sItXj|Uk2;x<;m_5o67hK6!`x(vRnHvbADM7?BLjs)I<xjS1JYIsvH9BmM-pwuB<ChJj@6pRro~I$iJyD#MH6~4h-NEMxd#2mVCD2RtvkZJ?+SWgp3^o1F{CO6QEDx?&GW-X%G}N^`i32daI-c)mHN+F|xBCO2QfGho6&601k@5oyb&4|jTg1#e8@iZQe7z8Arg^@K;mf8Wk^_Z&rys<E2K6X`Pf1P$Z(b}T?NRq;fXt9!4=QRu{Y7v;ryw!)6`(a;F_ltV)B`WrS^rBBiWK3O=Oh*Zi|u}WBaR+oJZZy10|>>7cWz6z4m)~-o0M3&a2|rF&V)j??mD7SNTaoBPBYOGg72tV$~a!C?V9P}<O0vTOCkM>^c=l9M$EpvS0^AthNV_&5_%{EXn$eZCU2VZq3g0I0T7$C_*dQpRKT5L|M89i`~`!5CTuV0F2=AJEIy)yFPh_0Q$+!8lvsfg0np_@gH0WOK4ZhK%&nDHFEmBa)7F=UNA{^xXvUYr6(X|Xp$kE_53T_Y;;~A;#4UxPN4IuoB)#QG)Plk~@((C*8**U@WdCBv6s_!?53aEQtSwN~!O=7X8pRpcYUEMyi#Ql`Rc&Ky0o?{8o2<7pS#R~jixJc`_)H<`=Ks289MTlaY~lcD3o0(waF?VF(8G1mhOQ-;x+*d$Ht)@tH!E(TthO8m@CT5=K2v?QS>Y4SM(5E%_;fk}1ue#8ACs%{96JAan$DtKWn&1QM{iQuTHHI2yp^gl&wemUPDK}@xPGC{=`pQQ5_%<>8SU<lED{=I(~}24>;Pgdf1G&9qgY{rn?(HM0T7{<y+cbVOK1)irqtynCJq^FVuJ{Y4~@C`&l=$$VNX&QKjI)%o7lVF4~5S6!6Z9tV|n6BO)$`?Ax4dgQyvQ3=qyk_6X@67#6soT$0R+MJoN<YGm$DQAud&_iL67SiX|;{P>Zvq{JEjacbG#I{x(gkA8Cdu2P4v5t(u&lTw_5!ZKg45F9Sc&sVy{Of7e3H|0CU`F2?=WwVZR9y&t&AcgJ*pPx4)1pc@T11D=%}p}*H9fJzC3vDU1InsLBrw5yCaF8;zTBNQ!D)h0oZFh$Ac>Wf||iU|eHSMk*b)a}LBVp98;$GlY&gjPKrm^n(MgjWj>3ahZ^MRY<swxXm>#Q~703<rce<KAUyiXtFL9#Il=z-K5c-RH9nbVZvIMGA1lMO6=*NTlk%KQyL~wL^*M8xN)wI&#>$SaIi?Wf}mLdXtqi`NRZBkvFsw-UBnt#TeWy=V&9%CGh4IIy7?oSZ0p05a%uf2N#@*BJ&8nwpuGrlGu<Mp_yz0Qg(=U50lsDMHsG82gkao2EIRp4MSz7>!3t#{%6W;$MFT?f3Wa4*)!?rLsN7-K=>JJ?^I_aL50C|0cffvWIFHcy$f(qt8P-!v*BASF;xyuKRF1f4PDl~2;-8Kk!jYLRRJ_0nb-{|bilOuc5{?j&Y%h@zN;Vp!kD8Eg>=}=u?<mW<cBzym%mCcAiB-gI`Xv(1W{?IwHcX*2;o!QuEvK#8ANm%4*7S4i{fO?E9PE-6FKX`c&|#xsp7QeK8kiEv{Xw3X$knBgD}WMIQrt3w<xir(H*{(#z(P~+R@V2-9{<ts|7_0qF9zceaVl&Aq^1k9r{p}xW3H9n7({2ofZ5cnG7)W6<U(+gbI7p;%Sy~KysZnUmy&;J55U{Iq#>P;1ABv_)wxM<F@_}<&4ccGYfIXH_<l45TEE3+xl;QL7I+*F47pE<QL&s()pr}O;wdD{oHT~fJz=2c|(#zDIjo`Z|Ei=B{c;)8Hhr{X0teobJC~20+1&B1#oO@U^L^81LEhykkSq(TG*2^y`99)=&^Kc>fy_BtpqK9u&so1P&_F=ei6DYSBE4CZd|nJ`jHp02JK{{ItuGlz(Zr8c))DP3hLeqI$zrUW2k;MczjgD97;lD`@^)Sf7W2lY8Ru~&T`F)XF%tfQu3cv)QwP~6{t&Ox3t|7PUYS4o&KGL!1if9T%aG943hW_)Kk>XLT|c)Qi|AAjmR$N^$rDFqIweVnVjpLH5v#N42up#Q+t#<!4VjMW&DpEJ<bGwca!mb3V`U1a_y_Srt_G+%l&d9@QI0`SU(33l3@&!$GVB|0iJYcMTrleg1nvZJ5GQ)9eP*29qgLQ@%io#x1(s50iN%9>McGpqMHWO3-~(UqmPSsh-u5ga!nB2TIlh%L(ZI*Xbu)UiM!suDM7Vp-6ny%;P*DFs_xH4re~5QD?wtd@OO9ZBkz$V@9~)x_;rh%<w2z<jddif?}bi>vwi~?Nt;f+FBMIA5ME5wLTCYzDGVym$pp70{cswq1B)nhiSp}W0kvCbQQJYxo1%RlrpfjhV>Yir-L`?1hf?+cL8ML;2v%zm#15pkVVhuo*?gOPiO|JXftoHQ2g#=x*32~vJ<xLPR>POtK-?L6bnHn*33M@rl)g7fRy0{uN(6^A9Ht88sojWs&N2-&67_P?Alsx|s0HNFDi@?Tp>31|`z!8P#3mn)S=H|c(x5<td}w1X2{v*eD%63Z!zrfF_t#nCm|!Q(Fje9Mc;pFd|MrEHFM#~248I`U9>1QHW2Pp3Yg@4qXs4=;bQj~AI8FU_ykc2a#I_*|SBEKy0P-jrm;%-54$ZddYK50A%~44gap~m(#$XZ>ex%P1tCG;(;|itQR2_*#B|?5S?D@Z6PC;Wu0~#LUm6a6f)}%&9OFtrPs&-Y_gDCe@VfwS0PKE7Zu}whu9<N@cyB0QIT{wylZ~Wo=8!QyY!JgZki5x|#n+yHVmDFkSl<dBV^!=aCF-(+;^r{mjVqeddn?h~!99FJ1dph|!FXhIh=lID3$R7Vg*;2`UyWIzHO+hg$0~UWfux)~^peDg(ekn~6B6LR|UD@r&gtKP+LmMheeUqZZX#`+y`3E%N%&l@&{Ndkb`>g0Mk68JU|FHz%>h;Q8BcrFRjwK|3gIezmSS6*;A!xE0vY%Y%F-c+J4%l)SLn!;%Bz(U;Ict`y-j8QXkQyWm4JL}k0|KmQfIsM$)h;aDJt$?SIz98D_tV?(k1wgTe{Apiy|7L$sRlelhkLsQ&9rxE5t*8bvbqNPac(}*h{VS}8V{!~6$#c?054JlxKN4h%>B;3WuQ;W%!GgU+GBO9uyO<}DT7=8G=ue797k%naj-rqtE9uEGiwSZ4r*q=0ibD+YC+B-VNE6EcH$tF)29P?D0Q^~D1&3{ymx%X(QFqLnwmjjNpw`<vw><`IHlNUaV8ZL_ulW~YIiLy3bWt08P5<sn{XlI4_MN36~-;5JrLO9J<hM)%6P>FKD5tDdjA{meN?3^T7hOLw*9AHWK-R9$F;1pFf#h&$b8zIAoWW08yGJjf(S>gg}cK4p{Qw_9Kbz^Ay8;U^U}NkkBWBIW<@HHwFz@5-X+hIAc$?^$_H#|3UO=Yc#uW2;_W57slP`5<Q65a7EK((5DmE!-$b=Ik6dfenBbNoLK|)x8HF4Q0pU9W3n$Rt;d$LGy$FpV9xhq4^F`J`VDmB%(Bf!ZqRlA`q9@=ht1BMZ%VNNcQ3A&yB-V3}_GH6#E5oi&_L>rMn41W*iok6p?j9t@<4!7T(hc=$c8kKvC5=$lgHBr`U)Sg0CsreY0!OZ__p<0*Q2>*<XkoilO6YOx4O^|Xk@>rU#g+~Ke^6hW3hk4tBz7_DhBwCYu~X)#+<eGpqyzgfSMwJLu3Qr%EJ&Iul2uA$TW#2+qejW{<8yE6Vhxw->+1~uHC^J3dYm3{9bi)ETRkdabR8SdliX}GBqg(5-Uqr~%Q7xUIV@L=q#R+iUtYxoRC7391_O~M`>Eg(*oUHk#0X;x$QBw5ShAS7GU%$_V#m6Lv64XhcAV%sjTMJMH9K4i(?F!W8R*6F&??~O;KjwVgZ0!zH#vu#Dj2$axdfA{gExbi7R7gGxh-a2(lQ_NwKCpDSj1XO5SIc3OObnl9R-&Xe@?QWx5pf_RIwD){c2)}vlfIY8wA^dAR=RlifuY6QBg6EIJ8mtYD+W`HHCJlxW#kT-~>29W(N-8j)1<<<Y}u|rR2qc6<7DQv0sX_0EWN(_v}cV4Yj-nA!-+!$5>#A`nCrO1s<{cpBK6sVI=PLhKr?neU795T(g9iYQE3OKWZ59|814pn3)ohyeszSlF(~ch4yzye0kIw+n~gpsTBk0v2H%(sMiTPOILf!)4DyVVDT)g_EM5I!J$)TiMKG`NNKrF^V?`Lc3`{V@a?3~R3Je)<vT&|J^c143FeUD=g2k2^b+VbxPfiJAfn#O!#2c@kmfiYjX6#+y7#bXF<o#`H2DfFU||+R$m}XX4)-c0<{lj~n=O%(Df?xcO=6C!<H|3CjJ0|`)@=vH;4^!HDE!#e`4#r?gq|-ImMF>DXaJYN<+s>t+3W{~W|}R<;lnZOj=cy+<64K0=*cYebY%^APRj0$W8*{wOmAXWm{)-N?1vghT=V)>7S~=Z2dO+!QsiW5H<|+@-O%$K2x)AZ78=<OsXtb_Ynd_S*iJza(Bb}0OHy4Tr!Al@(vEHsBTE|*I;i4s<=a{?)2r(0ZUp#bvj!5q>LnyM)ROAq0LOYa3fcJ3z<di~q|?6ZR4z4A-&MR*%ND|>#-GWq=4K?=E!j86kSkXz8eMPb#ia6qky#+^jX;KAs5(D_3aGehg#n2&5gRmk3NoQOTP8j61^w#JnRdo{l+0Y{Y0*j;CH6yN#7pAZu<}GnkW=}ArOPnsl(LtQ5G%iCtD3kUKuWV-dGq1I9d1)-{Yu~<C2l`A9<%!nd3&jupgv|yZ18&Px(Ut0wG%58waO6FTseC;_%_k^e&67J3GuwI=Wj#*Joi!o(~Dm>Y(63H1=58P84BtRm4Rf_zcs~e{J1#CW^s1+$FGHHi8Q=^(O@*U_<RM)^Et?oSdfBIC(i<4uwLm@5WCmT*tYPTTm`F$!Jdu32+TkNw$P$rQqVvx%d=lYNT(9kRpe^X*7iskl+Fkt1vKsibhgu7sL<r$hGJq715ECs`dXabG-ham;o5-(9Ig#^;nDs-wc(qfVTg(#F0lECXI`hUul%4x_Uvp^%NozNDq1bhSD&UlPal6}m$(jk?$mOy%5AYQOP_c#K*3O?%bfypT^5)oYWGB`&pBX5Qt;=X)nfDY?Xt-Yx0S>a2lDa(iNR2*aWNoQm~b!HJ<RA*xmgFZ%C=t&(qkKNVk0mjDs*du+>g4Izw%m%d0A>_Oyy`I-`{Wq3o14}f8-aG7nMu%G3k1GbFj}#-z)Ozlx?L^7QElDy<ly3ngb*?x6SHSuDQ9?+;YalWWI4#u_J~+Wzoa}CqU)OzhP0VxO~G4k^W~vXF-8!WkxR1LHJ{Uks<g8CNE2WQUnL`VBDe`-&J}xDIDVE&q{$CZx-&?Yn;YeiS=>oB_d@7Zt%X=#VMn&fJ<Q|Z4YiPc*v=I{LDxYAHK8-Z^WsQs%qBk+2eE<8X$y0HA8t2C2t+%vT?u!a=ol3c`^CrqglEVnmIPKd1j`cawC80?lO0vbH5H3kug8c5=_kL@~CCb+-8%J7hH#j0}x@QZvcMp=sV!6`NW`e7ykmCW2fj(Ke!eq{Hc3qC5#>u9>mH&D(c_TUcXVmA-91m|4xs|<J)B4_{8>YyvuuCjlJK^E52=DNZCIn=jnB4{daw|J9IjjlzAV?q#sOa*LIMcr;5<=ZAYnHjalAa;0iq)fJ5Mfn>hL8AC#U5xn(9=lfQ&oBMKtDR&etRawZ<0`yOVGZL7H*D@)$TQf^Y4eJvyJSYP87R9H}gLpuU=kuAa$VNjrz!e@Rwo+pcF>i#-gtFX69o$~8Yp?G*CL9>AvKhkQ1n-n@5ew=6EEKb});c*k?@vCHozU(dLfW4kK56}o9%c?M3DAz)gfk7mRv~IHmJ{X3}=fH-0FTnO|xOf=Hj-WPvS*2lL(MA|D1gHCJ*`eo&KUJudVSJO0yq+=A-l_di_%QY7pKu!sUM}$+JB7g*aRli0Ly1K`^~H@<A{V_4V0gn@j?+;v%qGoDlyZ}dadY+9H8cYRKCu=3C<{9m?&DTwpMF29PC#$8D(pgK;&WEb>Zv3(Ga#d@cWAtWc)w!!q}LR*<B%wP^;1x%B@hP4xARFhhWj?bQPnCFe!Y-3yo;bUR=gwml?gVGu;~#J2%3ki_lpb&NWSWzb{Q}A&WGxyw91Pui_s+PyOBA@Qr_0~W+`J(x;Ee+51wDjLO|;Y>#UMfz7fA)aaS;J^G5i%iSm2zd8vs`eo#EOJp7mH7Fj{Ax~)v&32Xq}P_La2eAV4FS5;y^h6LqMo(B;g;%dXs+@rZ6<jr|#>%m8V-XuD9@%5MLPjQ^Ckb_N6d0;uAjUh1>^QIEW0$t1fT}wmKi~?6Gh{;W%xF|(gB5%|pZydv=x~IE67Y{#joK(DKCo@n}PxZ7F_<2}NnIcn)MhN0PKor0T6sJYCRg_58;mhyIt2#w0EWi^zw&RJ^heAAW;`vj7W+PR9dHJ93pFB!iC;M0-*sT+~f*-R$iQ0-t)_YU4VJ=tJLW;K+WVn-2JL#8n&GI|7T|#th{r;wama;O$e)gi(0x&LHlj{dULcZm0fGJpU+tY4_EkOpV#J)yzyx7XnV~VM^Mbx36IlqL6I;W!zb>p6>V>S7nGCR8iu^c$&Dyr)gW^9!>ZDTZ^@u>umhO`a#kw}qV^(bDDC!hfu1hC?A=OqZWYiIqj46553g=x6<y3~<97Jd-@iC1L9o8HV`OvrAb`jHhr;zctb6ueIN0AWMOhl~5n^l!UtrR(dt5`fp!K1WrE%!A>QHP}n{upx*ooeQjJ{zm6|j+AoSN|_9e5@a<(E1Ol)mbW|I203mh%^EL)Ha8$rta#Z9{3^KubNmFQG&^^od*f(_<;krRU)_f773K?(CLUI0%$Adm<r4q^MH9Nyc2+wv6@wl+m>~A0JDccR?fC??C*4yA;MTo}d0`|>Wv3@Um|OFmK;^^%k1yCM2Jdl8q(M><86%Sl+*$*2+@N~zOw@z1!OyWv;KZ^1Zw45L?t7?9dphLEU%PYv?}sBu%ImQSJCvYwIyv<QOohHHk6n@%XKai6p3#g*41f~WyMzsO8QL~em;F$i-Dtk|0mB0YA2qrJgd2c+H9NuXI@c$%p)?%0DRvw-^Q84~wV)R=CnsoNV<y7QL=7zz^Z;w6WkF_HhTAo@=KpS84Pb>GF;Qr?kYY_@*#_9)ktj5x2Ume5U5c6-A${U~;AC_}1UKf08xtv1(0-a00^JgU2~-1_;2&3n?vJ!x{7F=kdXHF1!N$fiV@R@|!9O6jNpk#;r+{kOUn4WH<NnZ4o-Dwc;Nk&5+_|ZAW+S4i<1kmNpkt}3X%(8+yE2<?ctfK~8ACB2kdHM=-FN+5Zc1Z3%i|OZNgG5HAvw+Tg=XUgD~d69r?}Mk=2lU^G2J2>(<m;Kf|E;RwGZ6qcvPBL(B6_w)wq-*2+f094CrklDv0sRg}u`~!S2OcI;z=FVrfP$lqfbi2*J&umCo-9x}=wrzylJhN(0ID`G}R8xPB0jFCP$S1Y17f8S;P$>i&G9MDkJP3-vW5xz!t8(pa-7z$NtU>8$;RHH2E@*2y3`Z=|bD!@7gl|9d5f3GTs5vI_fHBed}?REH=9swgib4q$``NBfq>XnvD3nZghx<Sp>fkOEL6WrdvP-p*0CJgODd$XTwEQBD=U0HWLT<U$o`G}-h8wu2;QpO&z>r%Vpzo-HEb#V*taZW8?;x}1l7VLgyJ0lY$M^|C8#cT~pU7oFi)O2>=w|4L9E5m4;fb;4%I<*=g36LxMu+irukrPh_!(~uO9ug9!=%mitsvc%Y)+lN8<pXv2`ut@>Q?0EyAIKJo>ZKzCbgHZ<WEDo<y&~_SW^zJE(>(`M9L=egXKfpyllRAMw^0~?T^!$~lZlQSz75Ib%R<_fw;c()smXD6~;m(a<Kuvt$y-iCg;ppzEgUT|(6aZ!ob7xCDf<;H}q?Hq`z8T&nJ4ifADPvABLM#kDmfdodrK-mXCLYEgx2;v#0&oc#-muF<c*IU=iR)8SIfj&yMZL<jKgM&AN<sSh^BbIqy;j8#mgF~MY_kX?6u~fPRTlH_MQyVj6=#;Op}n`xsfTa_V0?9B??u!R^DkqrsHSrTJP~X!TH4;#d%#Qm&6P+$q@2^V<Pl*a=d66O+RIgHQ6n<3>UXT$VDiO`!RJ?{KS?H%m)}-v^VF#*1X&#_gHDOiUADgPezmqvF;c|G0E)~1k*M0^**+ijWPXhZwCovr0;inT)YrZ=uD&$w#mI_sp+*Z}h4GY_9!t4XttFTGxB$uFFEv5L5~4(vH)hhLW=BXkvXWB4WE5#n$T0@-rRLu$@LO#|9D~qJt>IMITCi7`sk`mO<FtQGB=EH2EZaF|35*riI?eKJQpI>GYQGYomqNwU-X>wtdy1vktyq2}gUzV|8zn@dB@jT25>mKd!MA)RDD!b2PUoWmFswsUx)BZq^#1P=SU_PIQ^=oWkVf71O@NV*=Rw3<SjXHbWa7JmC-C)IhnX686E+-76<d@A2Pjjp_5fa$1xhWS)g(c>Neipf(719ClCy+T!3yXGzcX}cEuods{^wSjh}OAnP1k_j4gb^`)uwiqtYMVFPWh0-FNnT$@+d*VXx`3Hlp26QQ&NA(I17t1HPH?vUvCdkpjLRURR%xy#J(WMmax&dGe<iAgI;vwO<&gW1E<KeORCRKP|n=i9>9|wYX81wfhwku{R`4b;k20eE;A0YXe04Cv*@A<HkKvQ77dmtE{*}wO!H(=1i<gmsdrO@k%nE1Df|{o%+>hvNDxZ<GE7mFqMphjN+#RqIFOzrieZ(;^4Mx^<QT*8g5B_#33gu*g#}pN5*NdAAQrLXZ6cKka_Am>ke&Gz_{5-a5oVFaXR|LHll_+qDu&o;9|rNYv;ispe23YD$!{5l*+^c&HuL<29%gXngpwsZwKBV1tB~kVGET<Ks^uFKk%6J_2Wj(82#EA*M)0ekK#e_|qqe9TCD}s&H!8{(zrQMLWv)Hwi=|~sL0_e5<S{gF^yC|1^^7p=p$vQU_Ba+QHPMlBRG~@4D+(VIK3n19aW^}M;PxrEE^?0sOQ*gpld-H!k%C{IK-6%jTa9QWg7hweS4svEYRr_4*abVkTtcCUNd!70Xp82tetgtdj_l;WKSnBp>}m9h0D~uP<7n3A`gGg)Aqf~|oQBe7eP_Hm&E8<mHn7Bfp9C^jec@I!P8u!uK!pwF++aMtCW;veuKo@XUK_Hcg?IgW%RnWCvI^Ax(2Z>P=bMXf>As$;AU(q0AV{Z(xuvzyYKd3d!7!y-&6n2mJ}@!_hBqzLW=*RH^e?wsY7qi?*bWXUc!Ov#%FvoFsl<KIV^J0p!LXJYY7~M#YTU6kw^061t@pJ)wF%6A+Zu-WjyLxe(+OvfE-~SA&P#hgo$6SLoM8mFOljk>gXeRZzkDwH{N@X1aLa-BSU>w*aMDZ9Bej00_}Tg3D9>*TtsdYb;d+65%-;fd98kdG&v({QNxsM8LzIXv`2l(x1x8jE1!`WyTgJ>O+qHvcb&WfEanB`-POI(WKd?B2XT|+c3(Chy!5!Q%sPi}v;AVe}*Hckgg>kqzt4=3u^<K#z^-`P}mQLdwyfzZfaQ(|rUx9dm-d%S5XDWrmUH{a}SSA#moaktp*Yz2$TuMWe3zfODb**m_l9;|Tj)oCDPiOPngK#ES>vrW#7#EpI$O-O(CkMb!ya!rX4F@jkZHCC;00>qwJfH>tq)-96Ur)ubVeEU<OMo9OgJ1(;D0kEa0n^f&;6`r&v+X3EFS{H~%LR@Fpm*_x0}-bCh1TI^Z?U^(V1Lc#&1u82hw8#A@ht2l(RztbE`!O?b5;y{YS&sTk$a)eY<o*tp;zd4ZvO^k#H<f_$H+%dM(R?&=4CXz|NG%0yY72kbO45#CzO&oqy?E-T4SL^MD+f_hB3epNMoHVHr+mGn}udTwT)+2iRSsj`4q9NVPl-`7Vzs?HS(nZ<m@9kZ=>{C4|*4txis&`A|9(|7*{C3u2clon&{+frGhP93gGZrA@SBYdq*NFe|yTp<y&g!K{m(fz*tU^NHFsU91M?=X7OkUe~NJ|12ENKlcj;Qm&(nUg$_%q7xz9ljjMJK?hy?0E*=P0DIt-VOswdO@5j{=fClu6Vk0UkxI#ttQsMA-5P}takVt@86%Hl5cf3l`-&+)d6Bm5L83b1P3(HRq)RZl-#Zu{ngyz<JYsqO6x8U-??P3j^-&?%$GC>(JclPOLb%p7Ll%p=<#1`pF!eEeEL}+uu8yirnB{s5oPBQrBk>v*b<Q<&y)&Di(<NDr9p)v#u5jBaj*)K93-?7gW`S`EvOHo45nj}0)8+3iStG_2e;dCMp1T+~ohC%z`jOTGL%ElScrfc^1vEcdJv_#LlRiTsgPz}GQ8)7Ws={=l2)lUPjX+Jou8sIGophm<O{%o;oB8$c$w>pb4q7qR}jM|CXR#laF^g?>}C@NW9-`lD(+h;BH9iKr7zcZq#SF>}olOLJrro{%ZE3FT9eLp`Q3@o_9xULe%Ya-_+nF$IUbpc^RI-pkDPtR07I5<O|XhJEF>$xcAdAvNzBEQEw9YvzXV4rScd)lm3t3*y_O=h61bm~#l$Pu>EaLaM@InpQ_UT_iu3`<O~OL2f-SZng2T>hKUx6bs$inA!|zjPtcZf`6Ff;cIGGe*1?q?&P?p*Ok}w6!Yui<NvTOU}&Adx*uOctksxOEk+GU5kk+$#SNSd{*k-t~kr)nE&hFZMotKeWOF7IY?LUj|xW1uW4$1;bomAlLHOLjMtNGaM?4@@gYhU3R1ou852pk$1Dw(DUYuYNtuGS5VS>F7vQ!pBEVQ)aH0ie7Jrv{m&f~Y0BzQ^ImU^h5Y=^IV}k>P3y-oYjp&FkeYV80WDWI38z@KD;stg#z>paY>^D-@s#}4=B@VBC4*v)QepM+Xux%eI4SbbC!BLWs=|2ai;4-Ha4ueWTl4!sJI`ueAx;lw3QB{a?_)QAXq^hG>OqDZy^Oed$`v#_uc}m8urOefsinr+^;UN`I#S`t>Q>%M^wV^qLn<r3O@n(|6`$@agX}Gjkfrf;s-<4a{l#|ZhCwEwN%lCHEP9b+FaM&KeXP`U+e6dt2U=ye7mHCItvs!|HbPl1Ao-E%go7#c4hB)V>ag`4_EW6yDibm{&J{FPvV~=VD1X+OqnVaV~n7VN36GYR$0=2bB#&XM3k;F~^B#tb8@;Mt&bUrVk5LNe*FfKLaw2$Mz?iJQsoPD(pdkH>>U~*0@AGjW;P~Zn<lLH9DPJ$Kq3%e84%h4*i6#DHaj#uLk06<KL_=4sIWA$$Xbu(IGt_;S?udNd9Ij~!JqJ<Be1juP`#LX43-RbzNhT%S}WURWHXqN^jW5j!X2J7Fx5=_Tco1MF(ty0Z`8px5jA675G<pw`407T}YDv*12S9#dGV$IUF6zuYCQGap$Xk;2@-ysp$P=(P{71D1?ZZ@gdC?n$0uMGqX^vae+N;?hrG6&*UlAByV$7(+I2VU^3al%r3J~HEPRdeMviH6R9eD@w(f_M;!T+Mq@6UW}R{}LsB!kz75f+VzLhTj{AXf080R#CtuOAg5BJ0m#UyV9Xa1dr8SPK5CUWZrZKMwT={=&IXS8NXd4j>B7%=f}RtiFuujP-B$eQlYnRP&`<w2fn(d#OADCa(QV}+xNTzpNx}(b_@u5i(m6W8`%&<btKqv2W_`V_RplVe@m9^T8g@&<H%BgRU%4GiHh8e4iWqqgaj<T{f|3PVGd}OjusKj+I7a-H4WChQ<DR;_wvodl+sm;i%@$L%k84YOiHFA&NZNK?8}GY$@pV+%)@l{oCnw{5uzE2uV9{yNZ1f_CYDtj*8X>ZHffP0P{|;9v;F(6Ocz?tI6o!%htn`wE|a`1*bGyZU2~_=4Qj^NVCI7)x@xOTOVJ%<a?INp{T%FJ27U>oE8nawt0c$c+PF!*zgfdwWuk`m$cGWhm)4+LjdP(H##`U8dW0t^c2(5mrj|ML80o5bqiQjklFlTX>(xT&m5s~bIJg1I=W{vGP)D1Izd-xIx*I(WE&KVyURu~$j(l>gK$V<U^|^%x-?w8JYbp$E<!GqiQc6jz$zR#v3<0oB0P7lAMOC6wmdu0z1$kkjMD+lKy2hX_;6^Ot#U=9j$!|d!ID2Pck%jAcsRU;Huia~fp#O+L+vn-{zwmWX02=9<c||oVVVdUL;Lz5&u3T>XW&*6kL!YhE^V<#HEzWwdOMsv7-Bxh6E@1!-*>nlHgMZN_z{Q6EzdF<)X29iU^}QfLcyca{4_zVABdXq{Lo~>yDLF?5&V+1fe03BC#;A56Va~bl6f7WE#pd$N^7fx~Rh`F-wD9GNl_>n91Dxi{y;ZP?*mEyZ7$}<lFH5qWeNU3w<57*3)Fv`6&ou?Zi7+8x(S>a@zw@6~C^^9;vb%>_G%v6b`a7M{w-prNsZ`OO8v9i=|Jqu@=9lewA33*fu(|F=#?d4=u$~&)3}_N+{IZD0A?-~oMn)>>vKGQlI#DX$KsMAc8USI*Pyks13VEpzrwQnJwSDyypd=AJer<E1S8_1=qi@Sfh6*J91ptJ~bwrVOuFqLW@((ZhMZ_6dE#~u%P`#GX#%|^Ok@Cq;H%|7Z@Aa8;3CMNzYLKH*gk@Xzk{{<Sm|n>&hVj9;cHtBu9o1TadpltcyYY3K<U|<S#O)%!yw&*Z<~Fm^T{1fzWFr>-mXCwQ*Bo3HKU>{^@5FyZA}<F;Dlq_ZLUw{Cx?u9pB?cC`HdpSF#nJfsY9qAV?*Mk7SMjba2J2L_Zl4@flE}R8hX%D!Fr&?DU?UQZJ2Lk@#SlLw=boUg(}^QWJ5r~HHm-ybRFq|EY|?>?3yKLib*UX3=^f)HUEKuMOx%T&gBk%@P%=U8lk?vTfFbkEYyDM_5SRjyBJ+|J#QHMz0VcuW&ue>yE#!?x(<v{-jG<UXG(>D(3o=mK;y-C?yDd8XMT=;omQdA;CRr-nQOZ%x=SX}e*$v4l2;7%2;GPd>#_G3$Xt8VK_NKb{?*m?GhdDo|#B>}`r3s9Eu3pt_cv>a<`1X5Wcu^MwA4}l}w<0r|7=PHIXB*kW{^#NA2kE<~vb&tWw*8U=r5L>_DqylniyXr`Kp==mIr^l2@5XGXX)0sVSkO!QFkEl5=C%|Gw1OK>0qz;*Sy4NRJi;#%58zmu8672GyO|7(vPRPp=m<-$3Ht!3_+=9!ONRA^1AOzEZl-lTIAA>!l&du07VGn3+Nu4{A}^<R!vtw_R5N#VLr^0V6=ZMBYci^Z>0o`d@xmnRht~f6Tg}p2t_NAoLpaCVhn-fY00<z_qw-<3(Z*dK8hb1|T;0JALo;P36$%pw_+(O;rhsl1FWW&<APAZgMDzlWBDJKC<3RY}nBpoiVHI|Z$qb-CR7o6%M0GT4GqeOq>!&G1(c>?LK5KDo{K#<j*q*IBJ!PtmcFaHwCIB0ZkJYa*FCWtqRUSJUj-_D&%Ar>==)BA2M1~YS97{>FM1{8;!a-<1l-j7AFHT6>4MKZM^J7HZ$F@a!+;ij-@F3b?xD*TlE}N7~#4&97#^22Ox;T-Crd;}zMEspS+Trup4$!c%xVG9aHx(bk%`*|g2ZlmgHu->w>msJ?rg^4e$LjBo&`M2nV@1sJ2(}@|flUTedEM3Hd*}v~iJR1=fiDE%W0GuG;Bf4)$jHJfGYe0_%SU{e%dZ4#7q~1u#%)CoABkaRgzh*H97Kn*`gugG@|XZ(fD(b|R)`XL!kWx79KOfJ&QIjPMx#_BDZam1Fq%vfxN;P=f%3RSrD$q8Z_Fk_!V7ViIIwak#JJPQ1?4krcYGnQ58V;BSG<09@nXQLkBT<hh>KS&HozLjRVo{6M=THu!NRkd>Z(M}8EN#K<1G!IM}Vu6>iA0Dc7{TJm2|A{^!!>99Ps%mjc~{3g-)g7{d6-)7=%+18sVdmm|>D4mS6`I2Ml&&()rsqL|t2ao{2p#fl9;C0??3(x2654*^66nSl=e9@G?;#=@#&tZJCp6kKz@WHi(M+0pbHdl}+rw+-%CfF4NFsjMXGh3{hOrgW3S;nu`PJt$n<~f5O|NsUzYmODxVUzFHID7`H-I3*zF_-5Vor_LDxR-ILXR6MO2V&dfzL6($qXVj%J;tnjzvgBMwH9K|&lp-OaP3Be9g_ohdWS6=3}4>gCyQRFfE$O%NV)VVZ9q}23x`#Qh|9KAwJe2D$w%B~tqz%qn`A;F9U01lqIqZpoZGi}7*Qu<l45sCGM5!-@p)(GXwCqr(GN`%PbiCip?mEh$FmszxFkgy`7%-$>p5WMpsxR4)535BlDk`z&lV|>cNLt91xPS5YsOwrb4nqj>4dSs9UNI%!1Pv{*8x`!DDY}+6}mq279X)C4UT<}ku!j4%}wV=(5XdK=&Fm+PS?%VS#Ec>OJ&)#ENMk&%QGos819rKY<qya*guNG+=d5jU3QDk8`q!5l>mtN@WNlM5~PD&qHdzJDADz{LKxBPn>fL}YUlpZFE;o`wnT?yYTOp`a1jOzBy*2Mn40>D5iQX({;2{@*<1+H{M8C0a?iW~kx<#{5h@$6`%ae2q0io)fTDGW@3C*W97cD=&wHWH^r)=s@=(hX7+apmnYC|irw90I}Ix>OT#F-Q)8_TJrVl<7}-94g!vc^{t%b3OXmng$If4TS4@(x0<w95Q~*zlfOimP&)_fv#aJM4tl=!(tsU5aT;%{~!~~eTQ2oXL7kO%uLI?qF;iD_`Lvb0a%wy9r966y5++3I^z+tVAk+jra$NITNOKlbH^AvJDR=2>CH029t@3hUGc&lw09NL()dqPi~v6jkdZ13F4hN*f*V0dbNM*S8$FyvWMDTA%evsZy1#qHPMhax9r#W(9Q-JN=VXNFj318BZ)a@Y%)TmtJ4-u>7Q@>OBK%$q$PGJ*Ex+!Gauo=Sv$C%SW%ZtNe6w0LuBwZAQ90K23WjKNO&3PPJkPGz+0~Mbf_w+I2%~Gct;f>i2L`kGQ;MdF8kwQ=nnDe~#gE<~Z;VfKHjHEZ?yQ@p%-|pFJ{5ylmOIgYQI9l$d<9q&B9_(+DcNMdR2|ib-^UnuI_DoM^o>R1|L5LpW`~##l$Zc4!z4WCoeUHPrkzJSNtb*J7DKEs=jx39v|fo~2)04?j(w|bAmmCvp4N2?VG<lj?@=FrE)bhb0Ck(k4<wGFyFkU6*CuQ}fFo~~B!L0CKk?5mKOIUg$d{e*Kr>N%2k4``;bIK5RxE-*m4I;j_+nOd^I>izetsH9UO#9fH8GrFg2-_t!p>CD4t=@*?sQ8l1Q*s#1ml}fJs8+95$1}c{;8O{bQ?hzV;|nS){Fr{l+AVLvB4%JvUZ-WYY*OCpOws5ybH0Y!96ps=Iu1Vp#xtX?w_%vWQR-ZbOV3%hM4HQadaAGhWqMI@gW8V!|LS8!Yz*FF<Qe8%~J=j(_bE@bwSpqiY0;6Wk)r$-__Z`Aj5k?cORmbu4@{CebPc|yrJ+h1@}QW7cy>J$4(^cM_;x<E={a6$|T}xf`<3%Nglf4>eKh}OGN+pxdQDKN=o$AEf%&HJAA_Dn;z_iI_14?1Dx3?Y@)&aTSLWFCxeq_qnz))<aLY=<fP|sZLZC$6A6-5U_}lL#JJ98NzaH#tF1!Sa7&yk*BI+O&LI&++dsht%vMC-tk#!#U5UB6{0?JbIp8eZt?K~Q9Gj-vNUXQMzOHeU3bX0?pZ+;w3y(nTwKz}?W!eGDxEOkZi9A70V!Q1n9E1l?C_3m}oa+*cz5GdsQ`y2Yy(!VKDp>2C51nkR2zjMku)R(KPh!45EnbhtBAySB5BWPYU^Q3>1C_VGTkWo2Q0KDv9m5ix4uro}zrqUqO(~Hhx)&{%2K#js#V8%HAn>e`8#00YRQb@BlxaNLMNP?jMfnb5Cb}7DTcXUPLzc(32oFMi=C=OVSBPCa>x>vx$(Pa+9|(H|nPi|d60xsIab@*pjhBq`JSSVE&M8-k6(S8_WqPP{T51fnwI;WQ#9-KNbz+-AJnMs%dtYE;a2o|n^g`t>N;Cf0KW1Xrr}c{y3FYh2VVETW))lfueJ<+#MD(UAezk+Dum8J5`U*^hi#w5Na=!9uEh)#j<pkFpv3e;qU;R!q;EYeuff0zu^;3Hv;45A*ew7CCfQisDVgn^)(0%QP!QAUwqg9b<qh%xD^-#a$UMr9ar;wgOqFi->qgNH4Hu3`z(**Cv*~yem>ZMWmfx1vv;L5ICMBWvDJsWiAI?IfGLdCZFXBsx}GEJ$pVBe=%M|6Sgue>S8iqR?iuF8KHeW=m=ihDCWeMu<%!1y{5SD-=<3(}R&@MIqCgSb?jh65fJjAptvm55M(c$q=c0;`f7&Cu0q211N*B&#k1^KtQRvww#DfScPjq*M_oiH1P&O9N*=dMZunc)c&K)H&lB+R50Q^J&^~6Z(3+6@yQ|^)rln9&}M)%FtJVyq}H9crH~w?W4}JL=Re9aR3xE13*%OVCwm^j=2d)Zx2>{RkR8&t$n6#yEDRx4Exm21$D>&;AH(~!zD$ZfnrO3J|APK)f^3C5RS51unIZ~8D{E=^ZmsN>>S#;Sg;*E(Q=qVn{m-cJ|u}h_J=U;-RR%GX_MjJ_RjCpc~BbUt&r+@6-CbmC@_^<R5^>fP!F{&?SG6{Ot8uA7cmv%*4cGrgN0NK9ADPNG<3dbRD)fz+&F&B)0z&;PdF2QcyxSjjE!O+1bq4mKf!6b!A=39O3OBC9HXm|wR~$g>gbqd$@`^{i8+fc3_+aCT1nRJBb9iO0=T~X=xPp&<LIvfSRP=*0yvadnVYP_hWW3S^fggJz9+0x68Qm^=LIZzVqUN$OY{$R9Wti(7tZ0O`<{i&FvM^O)UeurGlR-)Ix@t#tDAZhR%$Tzv`rkqBka?)4C0K;)anD(iJ-L+95)ocfeE3Ll|39r`#>xf&_zX4ta3NQgoZ2RC2Swj7Xfhy@%1{U$~l%HNh`lq*1k5W^i;W=lubhNZoXc&V1c_tsuvi!nse2I`aYRu9ak$|07Ye=B^F9sXNCwgVO<s;AZiCC8v=NHh9<^eiCs8qW~X`B4IMB;27*%5#Ui3mFTyNMFhFpWef+>OE(+!Y$5BOTtF*g?EB0A5%MP(NJSwuX=)mY)?AL+}xbwCGsT|RIytt=&(OI0y3v3$I=#P1CQ738AlpyKaiA-P94P|J^;D;DOx8_kHjJj{Kg~3tD1H|^}pBo;wmuM?T1=w!mh7YkzLwMA=grI{Y=kfY_=CcTI+?Y~@@QTA=^esIACaDdIQ|C+g?QMVfz?cerpO8t{%WeM;Ew)wfsft&s7pUpyivwXay^OX%J7dZ1bdqfU4H7an1n#fWd?cZ)QI>8s8N$Pte7ka8^P1MdEl=jdbTl~SQ+o2+!_MY2*kgsp(&06nO!*Jg5TQZ{=SQWuVX;P6P$hmCVst~~W*QRik-)0E%sKIuSMcAW_O!j>nqn@JW@|=Ia39PZ>@*2;uVbuYgC>1ro6VsdEag$g0t5_my`jS^HV++60(0f&0G)>9U>H8T07k-4G%eS=f=WDyCV5NzE7q)v0O5t$_KWTL{R^6_{F;EW3_zPPO`fI})dipYl*W4(a51tGlUZ4f^^D9B;fiv|D%c%0a65r{qb;3Dxev(-lnry(OZRbDyycA8RAAW$=U!M0Z)O@`kpmzRbFbK(AVSy6Z$GZWpn+qJ@NR9nLFY3$*Cy#rl)jKmCxDClGec93$jW6E2k0E1up(JN*lh2I{awAsg^8-Kg|J2jNcdu48v*d@uRMp+0~RpaCz+}Mc3EdtP1FncAfUZ4yeyu=ImIOY_LbNuN;?GMg?ot<#$dQ60>Vh^H0A3U$VIgkG=I19x%_MxR5fbh{5@>pM1pGKg2g!4X>JmYtvO#~>1se;7AH+L1K~(0@efBzosNzj_(9grA=&e#SEzk40U7Z?P_7CQnlm>qK?1Cz!0{k9Ly&vkBa;*)`Gj4?2d~IE<QiX=dK9#zw*tbsR@8xxjUHuOW`P1&wGR4T=M%@-N55T1Yh*@MBy-*Oaf#SM#9uSd|H}Qf(EXGXpKr_uPpq6~8Cpr)3gMsco}xg$`gU7srCqR06M<-~WCNvt|Jc49OMGK_)1{(Pdx#x$#eYO<ao1czK%TG%3l@%=g-dv~Wk##sk)&4L9}^>0T1J_3$jwtv3WSi^kQ4BhT*7w>RpKt3hv~3GirX+bpsmbJv60nev6JQ-l8oaO&aIGzG~;)*493x<^sA~V+lGK-sANXV!@qea;@oaP{Z69%F5EV>jetKuyW}0JL@k|oqwp5_w1M|c6bcvJ6>vhQx~v0=J)|_t46U*M!eOgNUB8|7GEDAoL6!mA4L}K!A-{k+-+F}AM?r)_IuX-OiOf|#c%Lq&h82}V)@Vdogz4MV7y%KI>F0pi9u>GT4IEhEcjT*B<h!1A&;|e*i*x7mtpAMKID4jm<$9*%bTD|8OZD-MqF+5yc7WiN-*tu6XmwZVyfssFFeyP)gdJX+$kj&wq`6~#9s3-FVrVSa{dnd=&`c^hM^bT@m%%EdibpX)TGRD3MMt{i^!6-m6pU3?>^ZaYb>j<hsn^L-RlVv=c5Dprt0jn;yDMJ#$&BA7>2yN%9mztNFeQqyIM{!GWARL<C4^v<LYR{Pxuz-F{EH#BJYbdshRBS$PrT}izTlSu{AJB<Di8!5w0F|Udmmwo$04;3*g0t(TpGyF>-!necOQ+tqZG-H70IRMhI5;H?J20uo$B5sbOB_mth9_^E|Gaz;18iRn7IV4Tz=v_M$8+Fe-OBw%1@+*h`>9r)5B+L>ldqNkmIizB9Q_ppSj9OId#a$%e$?N1zr<$nJ0UJXcNOu3he(-%`WVDh`xYBw^j;-eu{<N>2PG4&ckZ1Pm6~EG~rn2hQ%U0hW}{DlrM9;x!-4ROa{2>3(z1N&DB~!0>r4zCQJv^j37jqhXW3R^pBVO``Qe!25%y-LOx6~qgq+QMpz~3S1k#jj)5$K_S6c#m8l_t+TF%sZF)YW#r5(|WS*^(CZ{_b)kHm&kdl=`Ts)Ihc@c(XmB9#UpH(&>ub!lJo~0U87r(MQD3<W*hN1@Xun91VI$~SW#pousOuqjNzMVtiUVLKZ;ACbPn*epVkiih8*c!|)<&g^6ELck75VZzgJ1uTk*uLG+Da_R|i_GPYQUDUGdF_-3ot_ACSk?Yk)(9U=-Eh?NF>@~Sv9oDNnz%@QRkhey3CN-{t208L^dTzK=j{yba?%r~izY*$U>&~Nh1Wf9{AF5Bxlp8L7g8=s9-_=~*ht?pWC|c9DBx{WTu5V?nzz20SEg1Jfd;~}0(0whE+#CouE>I|_oXY=j~IgHLBwY<McQ?n&guzz5amXDIBiV;=Q{2t9I(OGK@*Y(9S)p^-T8V2Aouz{PBxX({%F^u>quBqGqRoU8U%KODJny9F}@_JjoADs{6(Ggmc^jTurSDZQfvlF*I0=1V47CIewj;n7e?BerxfT+D$XyBjLt@A^x5MXi1oY$+$#)w2W2Bu=o2R)F0g1SR^l)~Sk2UmFrVmM=@<;9#RJDaV#Ub`1x%3-puK|d>$^lmiVv9Z71B1JB*==`lRy7?eYJ;4pI|AvdG%hP!FMQ`!soI4S?#2jM{-?Iq#fgSt!}9_V8k0El{0Y#^S~$h(*f?HIIYy+kZ4w@f~+HNj*BMogwhM!{(m7E#KTU7?sWZK&@f89Vj2=qGymUFB0SOUQwf{cU-7~vn=(tq<~4AB3t9gHn?WofM?S`y32n#|TQ+2z>R$d;-?;D$N(Ic;%*jW4K_}5m_=Viv>`h0#RJ2~EiXPJuqcF`ldhIfm>xKJ{ia)Y8_gi&o@1B4=UZmmoIYCbziyDi$ntL750%~cv&`7%_cr1t$anj4FaQz*EylC|J?4NbWQ~gDniGeLtjtq+0vdq0)`%-~04}^ED5r9ut-1ryc(7P-SlXepy$u=;=v|i$J%1;F>EW&<}B)mt3x>9`?xrd`el4AT7dn~@8B}CCa{px5Yu$2S99qHe`cpa=x8qo&dX-a#+MQ40zqfc>#HJqvsUyFy4Q#e{Gu`bY$S20LC!@)*CJc`;t2nK4*7PP>KB>`agtEKs{VsI9b5#CnDQy|^VcABNsK;FoK??x|vhU9Fx(HH@TQ4d9kEm>>yoHnp2+a>*iF7PO{1?#OtMfw;QzbrNwR3YIY0m*oyQl1-;xKJy$s3IE`nQoxvwS10mq+~X$Ovm7$zMOV&qM0)URKpH9wrOp=m+}7m5HH~Behvwso5edmllD+y2+qa^=%|IhAH;+w_)6aO@y-UvDmE*WYuni%-v+yY%KMkMn(#(5@}ti8wNa2P#qc;y#hI>XA}tPQDjB065tw49M!Mz&VkY)yo?RLvHidporo`nA*?mGdC1HWnaHIK&>>%mmE~of+<unOSybRTNxM#2|5H`}~uMRz!wCKOk&h*zcpu%TpEvPBp6F9V5d99g79>5u6r4*2ktj?&zkw<y>Q(Wp<JtERRI($A9V*tWy6G%dN6!<7rlclTrR#j)*p);-oA22+YCzptS^9{i+6)j+=R7QpW6!K+c;ogdZ-7!oy&`{noGK$PK<!xJg++&0MsdQ{VBsEclYqdd`L9$Qz#6JWHI(BRHNO-Pld4_7`!$l^&$L3w;PClp?$tunAF5FXtXvgbk!xCfOeY2@xgOi(yb1%JgV2>9a*l+Y0vq8HNt=flQ^Wp?XL|oJ}7Xx^802=}P_!Q%zz}VODH$mec=cFNWH-{Cc^s&r@e-rG(u}aVeYV7-71z8guhJkA)H)wtL6z5FlT>oj5*{IQ%d$qV_>R|wN2Oht&1YXAz&gnh!P!e^)J5S0+DPv&bL!dHOVJ|n1Kpx3YZ0h9CAktT%ce8Y^>CecZg47fMvYK|dD;68NGr#q&J#_8|n3n^PRBG~M@!%da#k4|lDq}C`EQ=iT&r`#VpJ#~zqb)t{rwEmgh&0ZqK8^1uB>ir(6_?mBEVT}W8SCxX*3SSdMT|or^ijjczLr!9&w)=rbQ$yYTy;ZKnc_&6&4SiHZmAm#iU#$!zhG2l-QoHv1nV*umIpmYt4sBalY6KnU0@Tr^yWf0QUI-OliKr4t`DiOOoCo=<Rpr*&CbOli4YZQN-)bs)cv5yIledy(gNFRDja$o78Z)IK6b8VVQ;u?NEP9k6sT;f5AJAsGLRmt8wPSroLpSiKJh*d^VX)ch=D}$v-)vN;F=rt3<U*ogY0>K2Q+B+!+(hZH;@nQO8h1$a2Gd0yN~6|nM%;=8Ix`u*rx{}s*Nke+14EvVRLRYJ(2KTvC}Q`Q%w^;bZrOfhH6rhyVMdrwj*2*wSELxhBUaip}NlU*@!Id5S>wbLt4u;NAYDMQhZ5ehULV!$MfuiRm2|WM6{z$;47bcLYV3!bJ~dKzqRi<`>EO@G=m%7MTS1uA&~SCvLqtFQ1eSdl+g4xwi6#mi}(lwg0MaS6$A`AMdi*E>52SY2dN(g+o6Y<qmtR~qX_#?zX`KpppskJr*o4wAP%MB`^X0oZGfSQqN7xXh#5i-@Fo?<AZ)rizBqjY1XiQZNREGZdowDgHOn7wejggZw4w@qwCt=(fo?~`vm&WGE5%5s=fxp9F&mcTlG^eAz+)YP!P!w(p=69u5Sq@6<4GQ#;wL#Om0|GnFFEeS`fXp#8%#Roh{*Aooi9t=`$e9f^0SsMJ1Noc>1t_=mR{J=W!Q!>{lB6Hj3hN+^xX)oVkqcnd}6YC8nRl2AR?|)x5y^d3A^Z3!V_~6tT$@60NfPf5P37V6RUtODpo{Eakg8E_)x>jNyrDgPcRc`mYURPf6%y0kt^v<7ZN~H*FP>1x@heoB=I(yf@#BjvUio98Six~d@GWxhSfL8po!vc4?~q>swlr>_mI<2R%2x1&&%YyJq(v$@D);`%r(OT36qfTK%@ESn@OJ_vgx|;5-LY?c~M0(f8T+;PC)#%;dC#U?iF(s6IO#C=6_G{y%F>Biyr|bPaghb!TVijexBKcUeb(VRi-uN2r81%gl;(1k^>)?8LibxgEZlT$4=cd()o|?xTkWLG11V?gVe7Jv3=}4(onguRe7h((Y;OhDyyC|q15#77%DzsKM*;w(*}~@V$z*fNGj!lJZVbt2b2FdE4n+Y(qV`UC+)&%AS~ggDy<kF90=7RCrsAyMDR^&FsX^J@9&iol$KoJo`k^kVreWRvTB9m(!s<y5!s*q4j_2=L8bu_i&~}<zAi+FN0$#T5S5C<zD3X4veS<WHoIqo*Ltz#$pyfooA<&;I?KPvN$}|gFnEN#i1r-44+JS}H%~8|@*S#YqUMby^d@|?yH*{leP{xttPI^g9?0IqAROCoW-CU?-t^NYoC!Bn|B7rxsgpv5tO!aL^XLS@{Y@OS?8MrZDK7AP+;HTGsK&k=%`lQY-VnkLIo{!o`;)>ks6HOo<#sKnWa$Gk*P?;SFVHF4JKj|+VdWA$lBxq05o`~KSCqGy_01Bn0=dYIUebtNTB?x?Emc<-4ChjhaMC5_@8!zM&&F;^IskT2^AV_XKxg=mn@=I&`?!5lq#lgmOn=qs#YaHmAqCjC8vl!Oj5Ty;X1xG!9NnguqJg!eSsqnnEDXDZYU9<+0zX+Bi}i+#5=C8yVV}UHfBwy}9a_q*d3W4h`+dM9YfE?H@Of~l`SBEnW-#pPuw29|z|&`rTwyodN|chuZ+^4@Oo<Ezg{E?Zk#CL0Jl}x6J<C!42s;%4RX}7{!)Is<0!+7fkd7DCnII=&;$cU^sCJjeNv};oDMvV#%v(B_DvCgK5;naX?{l9`HB^C7*j2(JYtlrV+C8RLF=GJETcocYFzp!yM2SyU6bc=V%G)I68lmwE2~|jGzyd<-K*i=uvXSwdnk^7Xs1eIt55f@R``AqZH2NjG+D^+1LWF6sMAkM35v7R0)foPE*}{#NKiPK0<8S%z(Fkd}Mq(_fNy;*8_5e<6Ij{+-Pa2YuWt`-Cnt$2L8)LYC;rKB1bnDn}8Hn(~Aic!`z+xmM?_Qx1(hnTy9?~XS=(Oj?FtrdEf!nMEtl+&VjT4`pUZWd;vIw6~zHY)MB15Bsfnk~s%8?KDOQ*pxdNOch`I0mtDRu%}Kzw>yfm*EjPbyGx5iY9suR`#@l%NXX$w5~}74~*bl)>7}qc2rfh#_Go=o#0(I^DT6x9w69fqmX~P>X{Nn2kXIC%;?et3352EoLAKMbhyiNkr0jI>dkmNN^nzo{^<5Um2-dx}UP`CYLjW+tw4AI@HU!6pFgSXGhl|fBP4rBR~G$^6NqTi};&hzfVvS*B=P@TOY#vj>4HY0scUEta&wOHl*vfSB%5zuM3tt5R;@Ul7^?v9f8BRX}pl>SW>|UxFRC#>*aJPPGA&rV`$z;1dM>3^u&I_S9TWy3jPIIhj_m?a1-dE5*i`q$_6KEmJdEXEebv-xwMF?@PryUasFaxX<pW`2fRh1CK^m7$A}LFuvA0=Fdc%;agk$Y*u{0)7VxweA9Jf%E%AFW`O+shr1dsotDT1IK6H^SWX0*U30F=iNY&vYCB~NQbdFB7L2e;Mn0g*w!!1)xtZCjTxGU#xy*uh(xpY0Q*MPti?L9%j7q&Ja#7`MIpcH>w!BuOHgvT#*P=MYKK5OkrNxeT&&DNic-;DsK-cTxHC4cLM2i7S$ArvD@LjWo)19iprQ3v>sE_aKl!7%6xJZzRi3yWISrFp9q+2d5!l{BMt)}drtWR|<zmXCXy+(~Vo{|@<#F-<NI&-&8f9wIC0Ef&Am>w09?=CGGK;l$SCr}!<0Jwkx##@6Bx@iBdP%DL3t^$<Qx36=Fa`PzVFu9Dhyxb~=dN8oSAf@J7EJ_dV|{WiFGha?b2uoDt78B&`H^!+GSAR1^<6ii(JF3d*zymeJei6u@6?>fsn{%U5kP)M%Uc9%XwtX~OI+7D)wt{ylklj@icL=gvs8unK{7}YUkrn$+cRuI+*3iHGCk;GGsWJiptu$JI-H=mBDOQISgWseCKYu?VO?*N?YWuxEAg0Hi3Q@$O!&8m7+7+@QTpFoKT1}<_C>?fi14BF6@-F7FGcxsa<IfR;nT~eC{(L~X&4=r0^lR&baJ^{{>CLs;!M7Q9@v^h(n9wYR7>SyG+?i+8$R+gLxw|SnQupug){UjU_RubyG<oL2@V-?1Mj?8z3j_-@{fdGuL1NSva#=!OS$x`#`pV{Y6g#&SmJ8TLerEL5CQNc{FQc5+AR@rx{<HaqN#i$&ARZNM$PW9_{1gzEsdLmj`KoCi4lLJM-U<5D%09FJ6?j)XKD!u;yqiwxaum0``QT`8$aavRV!PT}AL?8%X5fKq7`!A7%WIzWO0DvlhRg(oy1(pSlsjS}_<?e>$C%+PHJx}Ko7a=HgL<*T1PoH}wtqc#|LmV=XgTX+lGUDPGlnfol1Cb)Jf<l1<Pyz^&^wg&BevY>7Pnx|u>z5|ev=Ng&YA*SVFw#(BtrL}W<lK5vX``2{gt;Z4V6GB8(ZNyz^6+o|ts%v5sFqSB(#M99=%-_rxA)Ca-fXXqA4k&*dDr4M98X$O;*=L-F4fFD-ecxGf$^#mq5z0p{WOhG*)T#oaCcvSww8^#=T7d8Y!{N=y84;AcAu9u#m>^KUiMOKC^3E2#z<?YMmJ@zP+f^RcT-a4Ijv-;igI2lnr4+^w$UaXWf+y)6}WO$6ft0GOM7*rC?y(k+r^uUPAgE#EF&bG$~NM{iG4L0r`T67g{Y2**E{N!zD*o?2}c^~4<Dj$5ld4fNm%!{Y?J1bv#3cLO)ZJKqc-VIoK3j>O0B&|k#x~t`Y5hC7>;s(>ieS8tk*Obqj~e?y<g?|%;{kCI{u@rv*Gip|J&Klk8u~r78#$`bhE9@{)LW*%g}J0Y9DEmD+Z~9!$n1D9zP2$LL3qo6U`g-jiJ{1pua7$+?KbSzdL8{FPI!Km`ET@3>q+i5J@BtAUt>=i7+vU@PGm2!2$;sOb)0(0|pNkfIuRN1O^MH2hji;Xh3qnpuqysgJ=N=1`8k*00LwH18~6L0VHA|0fGPt3?e*;5HLjx9C%;=$;2RvL<~SA5pDt$Z~)=pK?4m)3`~#)lGVTj2>?U{VE_RVK_n3r7qgAmy035kpWS;Gd%G*wHWt>}tJ^X6q<vc}x2A&lhw8t0-^jo0y%CCaE9YksoqQnd*${_?@*n1ijHik2{-@e`Dr<{cB(op9(1<oObY5|tQ+55R<kX-6I`&gzJPqfl!I7_i*Skxf%$u|8M9ii=n^1?fyxuEOb&=jQKF1(Rt%ddJ*_!Si7)igs+k?0qU(vG8oc1|eku?^Gn;|YDd(T{C&Q~FK(tjJdB$3*p)cC8~wa?~|)8UDahk8!kI&;WRwk#T^sHP*a!3<Do(1F~s&b1PigJmBh?)oXEyvv%|uN;7Ac+PW8TYK9_G#6GXpM)w<oQ6s!k%&q}wJ4z_M>5vdwSC-t9kS~3buD$VYyQa-)#l!skwnTx*Hv-Z%T;htd}!aGG<3*AL`4tR*aV8jUNC#N{=~>6k`w<%6u$wa0T=Ke55*QaT1(xE-jAymCmRn@fyKc*mFN#Pi`urU>(V+eGdLA1!SK=K3D3q9_oGSLDIH{qw2_S<W6h1Jj_oz$7_s5JgYQI#-HT)H^|S@0Pk!=f!(nk;7l*=TpW7Gny7&~aar>pa8X4QUp-ZGiio~X#@^Z;Ng_p}VNxRrbqO0lKJpC9`9!}pKyFrfY>aeE1arBusm0(P9qS7QwhxN9^W_)Mg=XO8xsG1S>eN%a$3K!pH)@#T@<hgxgtbIO5+-_S>($q%9boN?_x_h5v-LR=Vcx7@fY<HlJz73~OhqC~=NJs+u;GvnD;V*=Q2ZC{|wE@8cqM(>iXMvuH3VbXU2eL>=R6xgJkrO^ZHZ$2PTnMq{#Q_1r9x9jfAOH~|C@=<L2~JcBj5~<txXh`J>`(&@q6HUWq6`%;8pb&Fe9H`9ahj7^;S{QYaR8OK%C!(^97F-)U~Y+yY$Z+Bw3o7DR$z(1?@w)eegc_KbuVQ3P~Gf_7wW))gNrn1Xi$QJpjoH@8Z<x>AP_*HvtQR_|NZq)2^!_-d<`17L2aw~8rX6$nAL<9!*MX6ZL`F-j>7|ed91ji7_U~pM5kRMa$ek{vn$o|vE7U3{5Gh{wTszTeg0FwzE&<|sJL)f%hjRb%oX9hI=mXXWCVWBupgh1fCw20kYpr4LPi1@WF+7MajZlgS2-82`}Z{QS*kg}ANxk3HvDKzKv6*@Eb77l%HxfzkyO0&g)GuIwIuSbwbWR$%dM!szRWg~-3+ianhx~*>c>%!<BuY;NQ!*judeR@O#DU)b*_8Jt5m}U7hA&Ki%s{UX?UR;om0!%yG}nbIrXv~Y5-?n8bt>;TQ_XAL*+LAf+FY$wals{;Lui`fTB4gE|Hy7$q?SzJUw5V8T0ncG+_YJU;zlkK?4muK)?bABo8!L5CK9eK!XVa832R=L?S?l9zY<`glq!yRGAVc5zp&K-pD#&zyKuTIW<Y+2h(Y1y1Az4{Z#Y1_j%^r$Lvj|(mtbn&;0Cli7UJ5*c^8M{BJEeD_p#b8Pq1Hqs@y=FloU^K;6Sfv7hs1c%6#xq4je3p1p5x_fs*bMPrsGm=J_0@4rS9DdK)sEgA~sd)umZX*s7&+?z*uoDMdN%g}5(85-3Q4cGHbvkqqHh)cVK<!#IDk2wq(p-pWJ(vB%&YfmDbe(G)9(O)9!bw9RiPOrZ!xgImy({t>m%IN<dEv|1ainTVagcEi?fD`~Ci69I>Tsv&-59<e6v+^{x&#clQ|9(TvZxOELcYh8W-MOjn*Spxvi`QyO*?Obo?~afqQw&bEFcznGnk3Uy#+t0{;=Z$4eZN08Je-#>BH>D#L>Jd!u;oOJrbwi7ElwNlq^+&BMcCi0po7DtYg_Jst^I#w^2=t)^V5$h^_2QcGveXp;FF>2>Y0gXVV^ZiU+7Upa&$Ec8;6X?vf*5Ar;TXK)5qP>iRZykrFetc*f@)79AQJXzmC59V=sDYQ<j>K`bRuj#efe6OXoC6tt}mVhIDH#&p+fjxAD};(CkTEeH>*f%3+31MyUG?PX>$$Cc`p@iuk^4z-Sqzc5mdf$JhI{+*p{grH8F@jJRit$y&F=sW2fOJG-Tq)Eo2Or6qEz#;rG;2RckQ*=9FIRsGf;e0WzW@27(iB{(QDzGG{)&k~<hWSOtsjw&)9GgoDN-B#*OEhFt!y_SdB*e;rmqZkp>U$F$9E`InWE_FAzh-5+Upg^Ina&zmj=va<@VxGmFYpBhfi;SZdZyR^e`P^pX_?z^K7v|BQUpG6;wB`OWrsB-C90fg!c_^gBGtqHz9U?Y71VIF~yp&lb9&nb-TmJH|M^1K!Bkk1u=X~4Oe*d<7PNnVYenZ2kot&D|;zeUiy~n9o8=JpR3a>+lhZ&s?j6b_rcedrM?IcA~+v4T0b>dRLFo);xHT8y4rfQbmiX&2stYkgvMM4bVj+mEmn=>hOlIpoywq;LU)#bLmyH@j?3kye7ms26HYk3;O)noisPwCW4C>J5-*6dSTnm=cTzZTIMKg!ZLHtMBWZ0SI-9R~{s_V!-B{@W^D-@i1-j{EJpj9Ii1XV+hTUa{<L%x3?Wq>Z$<%40<_`Zi8(j>)$e-W1Q`>FMmH@AmiW%msaIW~yZ-tS`)*@OZ0`TS5^ujoRZ%MZ}1v|CsB!n{bQ1%DuSG$;|7zPG<1q;=X+Zs_}7IaDMpqvRjueUoLEVN!^QsE{%HZsLO(bx&B!emW6B*I0!w@g$oJL+df0(+#cyKa%8c&`5<51MG5EvqBI>8h8IuQbMfeSplJ*xGD5LKbQtp(`<q=Lwkn14{L89%s`gQp!z!?6tWdwtpG^V^2nP@YKpKEVU_b(iM1Z&oZ-y#%k-`I`_I5RX_}t9R39d#e$w_KwjI#m1LB^m3Tu|#=dmadJBqY({*lzzFZr#`)s|{xR>n<jO0=;H}j-)2}2^A&H3cO2Yxf6s12}A|s9*>7&C=|`dgbE)hT&NEfJRDR3dWI?^<GC~!7)N75U5K6w_mG?jI_aW|YfYoVKpnF(oaR+%W_Ua{AjUQx)Oa>dLq*QwJlw_NKot`xmxm(3NPr%X1P?$&RM=G!z(ak2paq!K3bjjN(OAH6l**7H15z+Bcj3aJg@=JGM5qo1BPkUZ(PRSw1Qj5~7fxM0Y6G%y4RfLZF=DWoa4bqi1*F(s1+#%eg2E}rC?MlF2R$AWj|mA)NMfR*BGGv9P&k{}(;trqa^QhRu}29Ant(RgZ$D6tAq^X05XZx))+D);qzPFpBuXrY*~VHYPCU>=f=36WpgcvPoPwxR(1U>>N8)ipL7?Fza3BP5kh%uk<J5)n;Sx|l>L?KC!s8yLPNgE@SaeuK;5Z$OQi_>6P$(3T=7Pn9L<detK#)Da4saX}84A>KDx%{al?#;Sgd%_<SR588%mWPw4G6%YwsErL)MN=kxyQy{lCl%CBiYKSJL#{Z>c*0qsxkJ-5k>I1S2N^nEtS>LS^rm*y39KrmGP@@uB|9yG*NB7Y_=3CSU8qd^@!(ZW2l->{vS1wq{naSovz=nR+omOk-i!_+@Rr**{v6QF1Z(%W8!0%(#z$ftW|oRbgA2M8mQ(|+wLEAf6A2N#h3~^sR5XVyFoTM=)wR8O>F3oe){bw;wX~18%6xflImW)fA~E7x)<j!4sTwdI<BqV(JDGqaNxb!h1xYy=1^m1w|ljZn5_#XNqxe`x){s{bK?EIpNj`W;(;-N(Yu~U#p%FwsNjzrTO0c1`pVePEZ;vj|B=yi5p$i>u@RGDHgE+M=I*}zM$O$tR%Yb>d!>7;Dva??DAWqf37O#BO$lUY-FcujQo%*zaKNAw{8$7p0ck4w%Y(4wmwb|@?Fd(wg|Q&yKoSsz^NYY}EJ{&D{EPD(d9nV*%Z!=%a~-B_y-qwh*DqukPtyp7%n*Aj3J`?^5tc?5Ri$)oOjJ)!Onh$Q#>~2Gzh$(mA#EF~vy$Rkji}IIe1)7)m8>NRC%WrVo%{^(Nrj*dEm2u4ii0Z~W}gSh2?=LIhKEB(!=b}sZ9<C7Ko}GYrs3dpbZ|N}9UO+jHXJvL{N%Yy+x1b%y&OOM-^5(WVt%&l#f|7UuLGQ@zq*K*$dWa}O@YOEOGc82CCNvPMVIs6w)k93*~)%@<xl9@^c15pBTr_Am<n)-&D`=aukG4QhQ~V5^j`hzdCa0^or>)r<qAdMY+%eA&T<)+CzFw(kZBT~*XF3Z+VPn<V&%uC+;%se_Sep;3?`z<xQqv)u$1BD?jRO5nc6m$)>tD&KiSJET$<>#)c4J6(PA$Ih%>|h5Nx5jd7TO~mn8ouy0WQa7}P=W*i4|_-`i!L(!b}<cRgmRg1OC2kQF-ZLx`>RSpM(tXQMAN))q2|#6(-@Aac8E5^I`#zfUs=BmM2PJ0mV>ty`}|re(|Lf3PXDgRi;^R}t@$ktzMAa=ll(bAMA=yw~EjNAA2wPqy+&ZB<t(S;nFIbLZDG_P(iOhSXn<hk1EQZCnPFkSfTy!%%HA*f&pfI-JUOKal2_&itqr{aI`MOgsb?m1A(!aaDoxVJp@7P``-Re($}tU7KP)(zR*ZR<+zF)O`RFIj{f{0sU0lXljkG_i@MKG-tyyrNR_V&+ykV*ST2*+935h)IlKwUsIiluj%WUn2a@X&-or3wb1-JylCOEAW0gDAf7gN^zCi??b<FH?7pUWp`6R=UZM1RhJC+ukD8Rzg-W^E*en(vkP39rQQHo}0Rce?C@Km9f{TcWipFW&bdSn&N?A}8#e#7X9d0T%j{}DX`#ahnHlI@p0wtk}(S;fhiUd#ur*Xd|7-j+`)B`yX#u}7S6T29R21(pt(b4g2b)X>RSRRandN3^4sbJ7xDh?cl$!GwDLcs?^L;wP+!r^fTWyb@V$N_?&j*i2K<Z#I0DvIF*lYk=VcnUaCVeo-GJOG0#3@l)c(>WkvaFD^+gTjIuraIALDD3!33#j87f|%Kt#FK#HE&xC)G-RMy0K_p6#RAY2aZtE(1^*knv7w=1p#i}qs%!mhSMzk+7y98{LsaWPG$XkCh%BSXVuaao3!T*Ej3m06ti0~6fjT%YO3bJsIy+7>wXtlssgchV?=EeQkBvrgJr2|N&pwyDxLdpZN^EVJ24XAX1F6ugNDm4Xbv+grY`C1>?bR%GZ6>zo9uI0!HJ5*PnF0CgG&E&i+`Qb``o5?@jHQGO4gdimk|=KbpbVuKy1=xDB7mR;7!44UgJ{w#w-+wppn;EgfYMR%k#$e6ZxaC&SUa=5cY7>9MRNlOA_W8lRKX}Dl9h0xlWdbm+UvTjY>IG160u}$`{>G+pEbh=UNFp1EGCW$C0Fh~c4JGMGS2^n&CV7^<#z#uh(Kf`w)f7a{R|<X1r`<s`NG%9Qm;RMRq=99S;I%WT|-`*F(ZTl_Fyk3TY!Ni0%_2|^nixyjp!}?8KVE1k9e*1!^_Qiktd17SpS&j!d|zY%ruz)?MorAXOYQ1p5s2p%iOvcr*U(oRI_+%H?wwf#JbLZ%95+h6z>#!=1rdP-19gXFtFCHF({^s5gZVtAh7baY}NSM?O!TSmN|cSrY3JX_nXIf*JAF*5`=(A0CIbO8;qm4u{F`xvYnYWuJKX}O6ws7!@WeJTs1IFvk2V?Z9c(f*&>rq$_ZJzkt6AE+i|iLQ$>hDjVCpl4bJC+Ql*B28WamCH4ZfxVoLDZU5L_13g!H}v#l~cwfJ~j=Z?0#C;rjdrusC0Zg`53;iFV}Yj}-p(d}v8*l2Q{-&F5-jJT3XYr34;+M<+bGu~*Nmtt+#SS-%!OKmd2YuWhP>$45@n+vlKg&7ozMe_`u#;`G6M{VY5I}FM|SKX?y<V|&{Wsx~{oBT6mw&_^dZ&OKzxUk_ZB1S4kghlcQ^)VUMhbW3#wl=w>5=QEo(>M>t`upoLr|zb|o;pj#UEY?{tGKZW(9!(R&o8y}uB2_-{}74bgtcFam?WAc@7$Vkvs-Jle*4V*14JSOhz2BP5aegw7L_j>`+al7)x`D7R(*Y5`M+5ezaP7@ViT6eiXm%mED9kjE*EiaM(^#$jgB|-=iwF>3{577N`^|j)yHz1&sCaM$%2KZxz-hXW980M7G2a|n3;LqY&?zSHO1p-P><s@Y)9C3Q8r}wPCOqDx_~Zn95@o<;IPO*!A&_H59eeyHOYicCOc`_`r9gnjKvzY%kFs~S0O+t?)9*KoD3PZRckO36^#jJX+RU_s>#&wQ2)xG{X42-I>}aN^TJFoI?x1WEw10GJWOR_(x`1lwdD;$&5zUfaE)@le;-PzE{D+vwef{+9Cm@BaB=V=*8~SnTpD+jX>dWUUa?*9#l=O0BRQO-FMIWt;~qI6a6m}7*_z}jL1)mEpULS_YThgDY03yMe7Gfui>OEZ07<y$rUOjW<#J&r^08PdkcSCSA|4~E=DeQ3D2I=VjS2V+v8%XT(96S$W$1&22aD@XX32gv6EZA_tel=uiN{9H<6u$DaU?jDZh=~Wx!^hHq(}3>!qB8L8zPj&f|DQ%C~+a<qOinOXNnYyil$&94T}y+eOtYuzkRfjsFXE&veXp-fB*o)KmZ&X6HUb7a5NszBSBCf)L{u$Oi;wLASECaAt3|}H3S(T7yu9m000C4PCqI!$yRO_W0;_3PtCF^a#;`j2d702!buqQQp2f%83r{8Z%!du``Q5o<AY*GAfOr)YH6Hkw6BUHi1p0l`vS!fWC`eVVju-vS>o#AGnwnC7s9m#EP75vA_H<ovk<j1SIK^Jx;^P8U}EgJ_QpsRy`SsVUfq_GG-$TT`E<=ye#6R|Ke@!GDu95Gx?fsAzitcPO&qyY_t!-X%c3$E00lhQQCGuX8z$5_&nP;EiZBgf`iqE__p2WpY$p-CK2SEV<dz$w3;rtq`6swvBT1U9$brBO_}sj1ul}FvEFWqk^XFx@C|<`sB@eZseQV{tDfLEC##p3M5ru+StevwwDR^I1`QeFVQrP#>#%J|^kB#k&_dk>{Kp1~~_Dpu{sruBUJs?}lkQ=93;o!pU09$(Unnn5awHSmUk~;ePSEQop*JEf{;o*2Z%bQX-A&2{B+auPtpiJ5X-Nw=lR?ix>ass!p_l4cI|C24hw`~8$IBsvgmsipe*Fafb^{SpK+_l;wS4N`ZIETqBJCL^#;!1Ip)9z;<aI-tG%`Jdf1oh;#RaK()V7+$AaL%#VnUjZ5k_-iMcIxb4KHnWtrY)7|Av8S*gLP$4_5m>F1K9Qbq+NLJF-6<`FC9~arS(EAU{9RSA6jU5u#R4Q!J24;Q(sWtco8uwRxDE>lq*t7fnEgp8>g*(yHxdL+K@Iz@quuaA+$|lr{=B|ede#WGkH*YX&aj;w%tJ+l$&Mhejwo?9(~0f5fhu3pF&M{hK%q_BgRW59}dnbCxeA{At+!T1UG*I%f1Q(@k=f=opjDX=bERfI!an62fpJiy2ms)XAwvgYl})U6kSSUfPtSZrmFE&%Tt)bymagk#e_YpEqaTI-Lh|WXffP~&%71ES0RaWqnMNp(P8_Ojj9j~sEOOS)63wWG{p<{z+c^7Ii?Cpj3A~tRhiNGGK>vttUSoH?k1<_lPvQOQEr?W=9J}ZV@b6D;h1>F4|_M@m>DWB&25Ur6ekmZhAd}r^Wl08zNIU#J;S@)39o`BP7i+>oB^@|2!v*#pB`plJd<@b+KW>0FQ>LnJdB+c7qNo@*xrh?M}w4mPqbh#pEd6wZzeJID)DP9p5jf^SD~nowQZN-?7l$sg2r)*Q)XkPQ3biDb|?I7pUtrpn7jkqjgc6`%|K$i9^~a-A`c2?cFXT;pV$pPVMy9jp1bFHwXS>TUh!8Rk0;9S0<@l+yWJ>65r!@k$j}L8@*Q(m_K;1As7b=$GPI04d-^cpH+BuENYp0aoc6J8VMcxA>$H+Hmqhh$q&gGz4TPwQSJ`2SbsT!R)vj}zU$X8#;{#^zT#=S__<sDiqcV))O_BC&u(yuZqb2M&;D68Lh?cT*&kqf}+7yW%72Qdb&_AMl9<+;NEDzlj*2zM~VV_ktOj6`*IvH_*#Yrb{s|%RDL^x8nQJF0z?&&hcw~=?^TeliuLuj(zD>j({V#ARHH*yDw{`rI@p4v{2{S^GsbLa5U<VRvz7NMh#Hfsxe)+11S;{<qQf1hQ;f06=4#qbJu{2pONojYisR@=&2Bs>Ek6gYBU9HY|Vn+vA)#0Hfw^m$Fz!<p(OVft9pF;o{lV#y7F4L!n;fa&>9*uuJyV4P8P6{|aiwv}m_^Fn!yhQxoLLqYzCc|rASckCCbrgy)<sBN?h&i?}<hUs$#l<Z{jyA?xSf42$Sv~<?UnEK$!SESJ>n+Jc^8Y8D9MUxblIuhS@E;TT&2F|Bm6au^5hGt_n_t^HptW2-tzuYsXMzMchiT9Q(C9y*{6Tr80qp#0WG-GJrTT}+F+yq>73Xx=e2{eF@U)pd3+?SiOz39#|`<bgDgCAxj8G>i>NHiA^bXCyD#W+SY|EDtCkXs3MB&AH*d8X#zE0>u@T)Bb%iPzCwM!P_BF1v8J4ln)x+bz>0VCP2@g8?*Fuj<2XtH+6$?$X!MJ3+S&`QNICGCr)hXGd+Y&LkR01=+}jq~*T4v-4{-#2!UjxtjaQ&~t%}ay5BNUChtc`|!3Rm6m1GEMS5GWU`2|a9C9Tu{G;Ie4;=QZUus_&rp$m74aU<8f!xu>KSus(Z)+@e}>qY8^&ut)$-g;z}lj}ALP~#=AmzGDmaZ8veUxIT0N}QMj(@?=H(=KN*l$LUt2WZFn5f1IhIn-BNOkQJeZtdDnSp3KSW~6)B=PE@rmJYX?%5t-dHb&(c4;Kq&TR4)&t(Ds?z%*1IMZmOzx2(Msml=I558`<kJnK)EifUpLKE-|0){)a60X)jn;Ac=bxn$pY>qE+HSGwMMV>j6qKszS$ag9lJpN-8(((<QyefP=uUtG&Ksb#J%=Ov)z8<nXqQd1$y~vsGa{Pmt5GS6n1M{n2_unTu1H6k)ebaEpdFPP|6@^^|4`(bt$q`^tgo-JcnFXHgu4mD08wQAb7rkLc)i$4(Lt{yywD#iY3j{u3wGPt=WF62z+^f?_C<3FK684l4#Pv;4A#tM{>55kcZFf_G6S#$z<NU2ck&hl5XZ#NQ2u})aK9Ac+>3OJM7m&WvdxQK31Trl$(PRbjGnMOjEpfyEe+M>@s}wv(ft=vM^h`V3{tIb;+8Sh>OwOFLx_ZbV!1Rt7EuGD7TdaqSnRv<_$a$dchSVONW9Vlh+3a9l715rf;k67Z6qnvD%{}^S7Z^%#^FB^5!wKcW|;bw8qL?%KMYdGXA4bgciOcOoxpHCH99l;+qGCO@KgaNSmLR%VI#Bk0mJDP`>07qz9K_7V|3RKH>#&!K4YVro#?lI38)?9WOchbOF#{O+V2w9zhH#LL~}Qx91y%*z=F$%)YvFRnl3@4P6hj+r@KUI;wd09#%tA9G0)Q4eyxs3i|F|xEU8+{d(YPzfhDa}K|Lrs^jFdJFIJNZ#12&vq{CsdYXmG0pg$c_!ykSX`oi=fMS!JZr6jD3A~Nn+k{^&XvfF3H21E5b2AhWwXe#`s2!ohuC-jbJD*xu!G@t`O&-zUb^=%{N1<AoPX=koPikZ^nA)Qq0!~!QP<;l;K04!VtH>{-Y=l@<L*ueA}d8=O~+2q>S019<GAyvIi@u%CWIj+(->2ND!E25Z4<)RySD7EQ!Gl$Rfpb!q>$^H%ho#-x)`?a_q-@6aZ*0({C{_}yE`r2eXOeq=uvDBDTe-b3R$8gTO7e)n>o^w<1V|&pYW~rc-ZYcl@pFn{~E6c`CaQDqaSVBEn6q8H|N8ZVl4Z)43fL-}_n6Kq<mt?9`#k3&~ah>`co6}JC40{t233tq{ENI&!>v#1CsCbU!eJXv6NWu0{FVr4lfiiX_-%u;!x<O8_U_?+bd1DDEune2?Xd|bmTSlBftEcsJ<j3{yRJ}FzYdak}HQVyPr@jWBxbp#U`g%F+PHf}Vryck-I5R@>y}P=^EiB0{kQ;&$Ab=A24?gYR<^>~$)&w*FL{S=v*HW9XH(_$0l<$U_Too&5RCkEt6EO6^*qg*|IF-r`K6=RCK6%ty$3U=k*ZD^|V*D)iHL{98h+jc4DqdUKe_BIiR;Zd$c${21e?Nwnl(q)w%PQ+C&JLzMEKx+b%`Vf<bp?%ormI5vL#O_Yf(8OXBfsX0(JF)D9x@@9a#6$neX{|EhyWN-&WA`)oTV%9H-bk)Iz>o~;3ZLwN!8Kg`F|839&%b?Q52HSzeEd<^h3IbSxb9*`7MGEj;a+i-?R$;A6hp#lnvgrGfi^{lqX#U=#Z4-9(#NVLx69#0vtY=1kF6rF)JDZ<4n8Gt)#}2Lh$^oIi$-OS3inA78(dCSAn@tBZFCi&(*Q6m~%aW)mAz`3YmHh_rc}yNix+d!px?=JsW-L6qFw(s~(N>bu=+epyF#Ow3xC9O|TNI&!);z@bz-{XJo+vAgjUkddv++1{|g%k`9<d{0~?+gK}6OUai_tNPA52$p!DzV0MQbuZ?nEg~*S%p3oDI-aa^ht-eEU=V|svD6!fG0dAn1LSPkR47=t7pynC=&#h%PEz@Gl>{b$lf?cO~l)FE@i1-wYLp?k|@3z`|=(>*Cou*b(1&eD><Yj|T#gj?01gk<K>XQkm9^z<`-+dVZ#B6`c6txyISayY(_7Yf^W8_cqU^nJi2j^;@9|tK}f({f>;_svr5>(fo8m+xNz`YdUHbT37nFr@qj-D~7^sol*qGrd#MWKQmg#*tA2uYINo21k?cW0p)j^3A|7r0JdCJE%YdTO8CDQRc{rLf@`?&+Qh#bZl@p5lm+l~Ws=vR(HA;v8Y#UT3oOju_8~h4_x%*S8ZdBZarY7#rnou82*hfRYebRs3zT(!JK(YwY=5#$`<Dmtu76<2{(~QoNo1H0qd-Csl?!2mU>#5}COQWK)5KS5_t0opKbwNHlRj91i5ag}{L0=Wp*-hb&?eXIc^tD4ww)59!4#7a60q8-TXAzdR3ZH_f7^$Vr^J3|6+4*r!~mmXq$bR&*{1hyX12)l4Px6TMNU?Cs{L(}|;SxOOX%QeCs0Sx8b3a?ye{)Ni6>g)>FV+W{vU?nWX*w-gusBCTj#kxu9VlsLHqe50D(kwI1_vU?UGTe;1AwlC<#CWR>1U4FSP!OGeyqt;YY%MmLa7HdEhNjaWol`T-`3GFnLvAL(GeX~y)u*FH`&7V9W=d2JY+x<KW$4!EImv(Y|dWAm#Dm_Crzxi~sSLEFgV`G}l+)qqr*wpcD99|qA@Q}OYV&)NN5LLf_nF@xe1`w}<5w(_v{nRfqMayLB-OSh?vgW20Y0GFP(~%@I*zyKwW3J||fcrwPOb|l#J0PctK@|5&=E!9c%BBI>31wuaLj{>zs0R#~+zbe<sGyZvP`n4XF<1&Yr>3?q+WuT&I784XHVuoknv6zBg60v(M&IZqM;bWDrtV=lpJO;x5&83u^-Ekx-P*%;0%sM*ABzg07c(GTtAl7I3KE+CyjL8KtmP^u$3%v!nxT>wSyge?4xo`3lp3kKj+`Y(e&8T!HT}?SMG{iWvN-ceD$Y!j70EA3t;o8BKJgvAIs@$jx?|YJg~=1JXOx=)6)${G-cCyseC1#4w%Q$Ffy~GTFChdA{nbA1zSSH^HDC4KZu*%*xcbta{6nokfe6GPfgBSI4+KJ1r=gEiWr!09AaWBZlXUY>kZpGOfo^srN$@K?{e%ez^(t+5Zt4)%Wk%o~K3I}cMU?6Uiv^-1FYcdeP!Lki2leB)sKLu3rU|d~ApjKs@^IF`JtP2BVx?FnrX~06=rURyrGR`YX5%#J!h_0d0tT+inM5pOD>x(4gMA`Qim8|SU=?CQ@s4p8HE&Dabu@8epG_rn4|jg^BqroV2Nh~H^2!gcTmLNRnFe9kVI{fEXBHujJwr{L839XTxU~k34X}9iDdq4ZO<HSY@+59WxU^47j)?ZR2v|_O#W`fyn!%-Tz#o*5j+3k(QkRd(4IdCpM%h`LW^4b$@EyH(dkLr0_BGK5ew>(|o(LL1<)NOI8w%`<-F(>i_-HJC^#WD&&RclsZxvuEfzt@gn4|-(!$a#WcRLPBh*kTA@0EoM@hqF{4Z+qG1jbHSQF+A@=h;*M)ZnGnwgiB7*|aX0&KnjU5+(k``Z4c6QK)5TbmeC7e0DV>Z+du^l?w)wLA%Yo?@ZEPo}p&QT{`x2?uGExYCI?0M)UAvW{MEc`kQx>5?}4<k_rRdy*!P4Ej{Zv)Xt)J*1)D5Rq5^fB2{hz*dR5T``Kgj0(!8sNGgidOt$`9Gsv}<CLs5M+p&j2ocWUvja9K+p>b>9$EC%c1@Gs}@Lq^a<-=9VKw}QJ<X#5LWE=z_xUrCK^m3}Ie^^v#5Q1oc`o1q(yIokO(CrP+8mm{;Dr{sVeh$X9Nzxz-8Te{x)qw8m?zYU~*Mk~-wSf&^jpQ?}^L$6OJK4mJ2O?CcL<n7hjE`@WBkM?4Us#a38Z<)DQw7y<-8lC0U^~&gGw4GEa2NZzPt*_g`x^aZU^^r=>M!yj5kVRrL76pE42sF&a-!bV6V$*1sw4yB^$!9gYxUIh=7fk45$Hl)H-1h&n~?JE`?yC5;nsLmd`|aeI^G5-vpzt$Jc{U&Ss6j+@^*{PFzBm^YAYS>tm19Wa!d&Prhu?fNumHrb!2?4PgiKp!l}piNXg6N+h@Ac7~}>{J0)8y^xwXR^aKdq(0E+@jA-S?RJxt&B!qlyi3JE1%ZXZmsX!WD`jfn?0^5m6IKD^9e~9U3`)ko%i7+Nm3vaB|@!L#ohUN`r3N9(GtbmvQw1QK!Ofr-SKnoS197Z8)BD$zJ7-oyJW%6@3JIsjm$j5}iFjD&0AZMKSC6gJHDL!e4oDNID<s_<QbA4B4tB1Vu#T$P7IiJl!3x=owW2M?|$abX(5lmCF_<s_<$Y#+Y)}FG|iszoeCcSOp1M~|4O{La*Y5@=NMK(mw{;48DrAJ4K+9h>i+Hj1lI+G|#%LX;<=*-w6FKP&Kjp^H^UJP#eSXUKL7jBK~P2lAU#m{h%qJAn!qXb7$2BRwfs0$Igv7|~gKF@}Fnj4;~Q!IuHmXYRjZt2pq>3>Fq^h2rgONNGOV(#W0yPZ$B@uF1?ary+!8qVU32mQQRl>ebO2t*3{v_kXRpDeLoK70_H6(_8I6NUNx@1kb3;qr9q4jDn0)=+GH_NB1=jO<`QO&oD|nXOYwWklR$;ae>|mxB$4tQ-Ov_4lJVe-F?)8><tJxN!`;*?}5^EpYVy6BIkEQ2w?*UJ1bnU>djF=o0EIc>&iE12(te1nPcol@dDG_(|SR6Z?dwlNs?}KsUQZ==Z*rD5dOVEo;(q63h98Mey%3U7h$^FDlb%xiJhZxlxEhc*Zf<BP_bRnNhuiu34tIMq#)x7;I6wgiu=0&>^D_0%_u2O9=uP2WmG2(>Y-w))E{y(#l}eK-Lg|3T0e>Ri!RXt}stF0<2_}{lf`adm-3yR*`$3JemU2QS*d7eS@csPi!S{;MAj<V*0XxG}Q_#dEf~~L$l~b_BIPjBX3?o8C=yRYXrRPTUwJ87xY|<YwLaH$X>oTWAM4cBsj|fgfr2I4{mP!Y>;ZwZq9H}UOy2<Qdg^C0uktQnV}gcg>l9wLsFsW>#n;vob(-!^|H&Azku~E)j-o?%aLQpOX5xH8{ip9tiI?qRVR~iDGKP~AzeR1BrNS?sZy>cfK$T7Gc%u~a~J9f-dPt1nQ@A`yKgPJ7R>#w`Ot6)2{`SE0FE3zr4Sy_SP(7=HZ$7xgi^Q*?6^8}|AXY>ZhruIc!6#S7!nHyaGKT!?rYK~?$_orgGqLI1!L&7BTgNf8|9$)mHBul@VzJ+GRjvf`%a!-Zlnu+go~}+6uB`jClR-c`TA?j1q&;ayoKb+qKL%r24qh(`6q<OKbbWnedn7y<uSjx;eOxNO*drTu6>mGALuUYfgA^Bq=!>kWE83bVIutNJwl#}EQNzzNJy0z6h!I;!K3EQvy#<tq|QyuJntZ#;a_mNbWOOV!6p68Qp1=0@Q_r>5gKG9@S>>-KDN<{Oe(a;nBvK8>spll8^=}*qJm?Aysfk`NGm<6z*SKNB=On)E1(KhpHW{!#Pa&ZKf<sWxqBPT;jy@As5d-sf3*ve;f4>#aPoZ>a6?#U*T*@L3pxtA!ApOfGKKzX^zuMHLu-qPOIXr5B^}k{+h~?!j=JRkB~pd=MCqFhp&A0$dDxR8V7~^Z?}T86s}c5(ZjVBgTaNwp2a_osZT42&Ftnp>BVAV7LleZb=q-^pU?{X>&A1wg+#twZm0}9?Z524dq!AAa?;Ly-7*ED){$jX36{)J)=M(*7r-rjnP0U@s88aTfk4~xGPe12zr&s2BdL<hJTobhtcVh{%;71_3_4U}-5L_uJczQr5YD1lT*=!%5QXc}tZ2o+i!F*w2ASokxK|z~&U)jot`JV`}KPwjxoMLVPXWY$jfRd<x&n-+~C0cp;$YYT{TEX`b?u=2WB`q({v%ta(LX{McNkPl)rd?JgpwmOa)T|*CiKV(Wk&V|lo0Aotqs>I`Lxd8-@yH1fRE3(N#b<l1ew<2{C3V3hvzzN}Z25jy*JX~$?g%G_Une)MW6Rw3Vt^s<Ik7q_MXJV2pL1Sq&DOxJwenlRu*|d+4x|=JAM@6H7O{3Bjq*ti8DHCe)gshd^?lo!d;D2uaKv~)DN8zl`~8x@L~qrZw@pfF+~W5I8AL7E${bo7#sds}U%(q*H+v_5zNfzepGAwe8Y2$*f-q)tYH=^G`c0Mq05784O9u;sWT!nCAJ-1XToJky;q>vg3Byu-<a0<4>iFSgHUmasbZ*h}nSbDmATV=Lgw&e+#*EZw!FytLg-RQs{W3F_1kVN}k@D@fe_I|z1S6P~_HPluP`#1($9&*Es>U0R90aI**TA<@GKWM`ZLymY!>ARA@sj|4;7>dKBbDb|Z2HtGBH%yYW_JUcs3pM?=y>#qW*3d{<l+9T;l*>?9$_^iC?s#P@2RbJ>x@q`3hnGhNe%_HKZerU2VKRM={VI+RgDeiu(op?j`8Du({b<jntb20vaps(ccT*_|EgAQ*p1+mou+cMFLQOAMJ@%gZy<_HVs0nf*>(!cKDhhke*Ve-gW5^ztHAEB0i@d#UmhOv1Lq`rHX5urRKH<D0uno?<p)qbp8Jv9#H?VN2XND)S+bJ@tAjsK^l$ix3CZ=nRe0C~z(SkhgNavXWG#oiG_gX7MDYDHjXn_|q6L~oujZU^cnVxr)mHI2-T1U2wqM5dnLGuF1W)@D98cE_sRDolSOjx@;7Z`Xe+kFJ_$b{v2=!i#eaxPn3&ZJ`EmuGq6PvPI-9$3FBUh#}0-72q9P8SrSSL`O&E)MOsh?p|B~qiC?OJO6Xi^X-O)RZXV-`QL&Wpa9Fv%QlP7u2Kox#LZ);!P+UZFGs<T~-POy(-k?Zy{n4FVPIf$Xo>V~B{u47YC1L#K6u&bU9T|02YGZV73W0UI-#<pMi{RRVqmGv*Kwn}8b9hjFAlD<$~-URfZslLf%>>@jy&5^y3!lv15uZSkQM>NxM6<t@GZrM6fDcgjaSpam2E!k9>0$*Z%ygPk-Gj~}ht0+XM7TP?H;%h<}o0tg(I!dVkJ-<)UJ_tS4-D}WeaWEXe@g3B%;81eT~i@}WTfy1NF7DlnwOP%d89G#*dCf8f8zy|J8vG}2v&i>Yi<NhE&xt{AuJ}65H-mVX2A8+0G&HnuaLj%a8#H+KR%8!b`N6V(qB!&z9Ir$fS<bO=kbTn%`LU<|kgZmJTm<@wW;@f}Ii%}?HR($?daFX(9&LKE?cvBqJs;CQ`9uuIHG8d1s<L+pkU^aoa)Ju+6AhPm_8cjQN37Cl1iW=_h1_^HrHAJmII#_w)MF=b-w7xD;9py5qO`Mt*6f$0K)uthr?hs_7f<hcm<?9h*@kn?cO8?tzDi4LwunAU|r>IprObQy8LA6-BZCa0D&Mx-Jxrsvmo-49_bWnszx`KGVN;YY}Q$EgA&Y0{ei?N?;CThAcu5UMivinD^;2$k(e9fcZrN4dBbO7th?*VW{V80Cw<KH5~u$2aKzD>0*K%B~fqcoiUD~cHd)!nnXJt3Aee36T4qfbFp4@kYjG|OQ0ww{~9WgLXZRLT#gn4*BNul8^agq567BM90Z3vIM|y#Bw)oFeWHJBdOq0;sH2J>d0@)_~Db>UPE>HL+^y@(H&l4lheg2|fEH4+1_Wb-}aKi66QMVuD-ATRHQ6$2^)yNEX)kQiYLwSs<1|fDT+P4j$3xG4$L^o)KVxqc!drYnNcvuF~qGv#S<)8$dLDZ+wS{lT0otiu`fsy*nX;jjpE4Ti1&S#{6VF9*Ld<<5D+QP;h}r@<tRC_umf-RC}LIF!S!%!-@|adsu=#+7(x2y?!k7zX+zwVUzZC1g)z=@;p5T?w~eC8+^A;V5^97GF&#TkOo(_i@GNr(OoFHK?8Z`6ksbt4a?u%g4RyRhyJNdhoB@}Q4R&ssOYm2B`dZ6mD&H=!H~3bH=`tamL$?ncMuyRSm%fss6ts2%dG->5y~n^-1Y2sW}g4+Xx!yIngXlK|9-Aqg}B*q)k<FegITNa@n;Pqpb9USro?U+5H)o{N`qk55-AfBw3)%k4P=M`Kw-<(4}vXIdp`n1d0vEBE0`2jMyGNrj}%>V9=ti5b2E@vw)oeB!VSBYJwN}TK)k>OUPP1gQyQ{0=~&DS$6X97l&g*7wcCgqGx&s0nqMzThclE75T|V;n|QTotd45ea8W)!TW6!>sTRyy$0NejKykBhql67x^f)U?!HPlFkaw>Es^R|CfzApM1Gb%q#GCdFn#6Ylh|vI=wq9*=#7Jh`Bg4nQz8!+o8NS<xGKd#*f-7XfH(fu$kf`;s8xJu(kF}LCWhzttspDDdJwA5kweZ=1bxvHX1aPD3`}m9onP$Vpapv?2RFrG<6b@HjPtCfX*|RsRE(ZtXR7&@ju`67T=nVt+iC9tGWFm1#)nkLn|EN7aeY5{<1r+la5o%^_53^xyLjmbYGv`-_SyGi$*<(=QPuzi-As1v+750{TD_JwJg_Qn#PcjXN|A&Y;+pKB0E$Y}^le=n?YgAB1ew;QSDgv14jWYKLxL(Y-BUt)o`g{zWK<O)$!S<2KujX&sWs<G6fzpId^pDz_*=xhndT1yA%?Op2bV!+LL3{M}H-nlQk=n7DCjo1WG2d3x7DK1okrT40p|vtl%D_(t{$woZvjF!|UtCF@L1=gjh&Kz$Se=OngFb9i`Ubv(`nNR9JmQUKCnDbmJ6hv}v8^}D*o_M1zd|M|Ok_lRjM4`%Cv`X~`^My;e3!K=&?HojyTao1I3x_{;r7`TMy#uN$P45rIQx9l+WP+!wv>6>>`IF0`;SY)C{xklDs-esUTnhcNXeY}(i+k!dIOge{MvRXplJQ%<|4>$uiRtpyK1`lIOzen7-^@KXmTR0^un98P0b8L7!F0n0mxeWyLK8sQ<^pKE4luK+R?rxgeykaKOV;SDW~Kg2_4(0y0ZS(Z@17a16si;R~#2Nt*6F}-)&^|Y40*36qy_(w-5Ap=3fC6*SN0&EC$18)e~uag}4)5wk$}FM=pSf7#2bR(Lx;2AYKtM?-^>3+K;Fm^8jIYkfNhx`>LDoYrlK{;=_Zay2*vkm19gVodG$EJtqJR=0Ku&5IH6ULKSWi%&>m}lc0{X;+!6xJMFet)UJq?0||HqAUNCd5y5aZ%gC1!jIP8YX{};!TuR#1WkyPFkY>S)bof2PXVY*+lEEkq87xOnxlf2YxNnnD9UruN!b=i9LOz%-foh28+C%mmX7M8KI!6Mo3J9z%xI;IEXUy!6_$gLXg~aDk+|6f6`16IytMsCMT_SkUy_N+f3!z^ID=B3DL6;I)V_*AUUl9pN0X!`>9^qqIgHL2$_;3z<s~7rNaQUnkI{zlMZWO-$5oVbNY@s%!6NM5Z!tQN6OxCafOJ9VyT^LkW9Zs2saoCvX89s-`C|I_JqWj)_D)0Z#hy$2{R9;PnM&&`VKsu_`H3YnwWslrK5$jhC+X@p1KF#|0(})@XxmZk4F}_Ko3lg20Zv|MW8kU^cvBOzj_&_R(v9B)Dj>+r<=fdMN4f~}&v_RX;3+s`}3m8`w1D+phx8mZKtg%kb#u|9Z-KG`j55Kl7Lm3;R2lrFK;T**)#PF+@;2oRI8%ufDiA)nxzPo~w@EgZ&-s9Ngq_Z&O4V9)Lclo|6U|cmKTuaoHW61k-JTCR;(A<;)$1XRkSjJbg(W(DUBq8_~&gomnrzBO+2Zs1yGr_?rZ^oq&oEX8v#=Z7KAc!8gr=-IfqlL-1^OPTC2q!CZd@zaUJFm1YS2=XlsvUA9SmgFYcNIlZep?~Qzsj>=y0m9lcF%L`{kuwz+Z=?xQx`9}5b8Wfb~ciMTQwKPm@HO{#J2(LDRh-)P)u@!GB1VVMKd+t@jP&DjY%5(*ZOKuT?_pIu7iFkc*A1dBDNrt@cJn$ZI*>?HD4>ZDUGq6zR1O_BTfRfFw&N1k(Y{^t{tWVpdD)u*4k6_KUH0!SLU7PZOuO#5fGzvPbJ;~U=%ONEJlg+7I=|w1U0S2*&TMvyh0rjm5GsMs?HmK4(L2w6*Qq)ionGnnb7!{V>}n5>bvq$CMY_I!Er10K6Ek=wDM4lYWk7a6RRF;|D_JP$&(j~AyvLlNIyCrTIBZ=ZkUTC#Fow{h~@F%ExNSS6$I-17A2wv3GMFsPlokqQQ0zxTht=6prwyzIzA$Q)n&?kaiyg&&7dbWjhID@zyDE%)9>a{Tiw?pMHX}qqqmOW2PY_dt9%3~4y{QWV*K8m5Gc;kg7%_Ag`LNh)CDe*dlutm)IEtA$h?xp(%ifggT*m&h+gRHNCbEN*ex<V{;M<vzt8|-X?IJQmSp+UR`I-ePJ?siq5<*1BfVp|6ucoL&pM%Li2!1bAX)D6U&|>R<NIUvQcUpm4w;7~Y*x0U(2`w=;N*VLX>#53Z{T0pU#0sn0|v*%*cXAMB^_u_O$J3-TX>Yec$pwQ0kRf**G8z_!JbL+x&eu-;ENV7RvG*a>0J3XpCohg1<u%{-H$;DX?g_oyCVA6)PSanFgLZjJQWlW>Mz!G1$0KVaLeRLx{$O(^PnpB6!dgWnVsG(%>u9=m!K!t&kw%=b%hA4=W42yVIC{;Og;8OL+77|kYoLk132xr2GRk`oq|E>PsS7s^%$L_qOi&;VqS~GH^xe@CdSv1jNKS(IuR>vBsiCGYMWu%q{mQ17lzrFC%|FQU(`C?`D$s+FREa&mNBTB^J<NzcZToPiCHhIOV9Q`AJEY4`T`Xnx!Lq_h}i?f?7tS<MpGsy(-_lccm=GYA(%P5l<dth7vgZFU2b|Eu`-bqC(D<8K$~En?0#X%nBJ+aRF6i_3M{}bm=&@|k<^LE1E|I>DVnt3_DK(Kl@(4-Nl5#2T3>N@O=_Mo>my(Q+z{41C+<CaFm&pb+N@i|t^;2f4=4!KJ>idEAdhg#C53Lo(DNE=xK-?Lk2e)@P~X`$txx?a0M|V7^DOzDq~hDYou^2`XU^U&N+}!^#dLKbhX5&34oR9Qmnm(7hdusKx!7+3CBONVRPZds+I~4rm(yD@l|)Irx2+JpjSBdt{FY=Jy=m3l``AD&Cv~O@8|yzNa989EEzD&26{A*@T(qq0vV-$c*{C$Ya8jjdkYPf)X>3+lVj7em*kq&L29XlYpz?PF@KJ)kZ9TLcCm?oJB-Ri*N8)+E2c8NirUO!UqS0^Iai%-(T3-A!C1&=4oUKa^Vqt4zYD2=x)w%FyCiVQ%V2QiHWq1vpt*@C5H*mH^m8~j0cf$5-omo{lnt-ZUOyBUTLWRZb0rx3Wo}dv6v&DBYKF6((-Kc|BBDm-oOmyCSxrzhJB1js(#O9<fk>7-+KW9aq-Z&OSA+(qlNXI&~P(F#GN*U$)$z|Cm^u)uZdV&N<M4RS&y6qL&Gop$<MHG)f?;`Tb=Ywd+8}vD@0Xo&JY8qt})i5&HsHtH@V>vM@Kx9nd1{^wE<apF-W8{P$u*kt{cU0s6$`(?h00bm0z@23(y*$!Bm{cbTj<kJA=}Y%}w_y1g-&ZCD0+_>vhqX_%O-*IYZi}d|{SmE|hA}rR@XBhbIk7A6RJ*!&3TSi`^^68F`60y+9|i_v=Uu-kaC8-5wQi=Zp!=a4*XixTKkcKhN+vUfn!ZgoO`HA@M_qSUJd`7K=7hbY2qpCpttqw&WL&1T*afGx#+Ub`P@k%TUagG`({QIVi?ICBK{Lw16FN#C?4u>kK~dT%HYzuYa$ZuD!7fD+<P=4%sC>M`#WMP=Naa5Zv#a`jN>LOZS3X*Kpf!Dxc6mslJe-3?C;mWksOIIv+Xpu)PmlVetEu`<I(GsemfWH%7Cf3B2a3jshw$YuQ>Y)O*sd1Q`(85~D)KMHukw6fDDg9Z&f+OR*jErtHOYKn`;Kw|A;O%;D2(vxtDD%nRAsR_)Nvyf^FS2Rac-J)|KVZ9nWJspr%To1G2FD&e&~uT1t@~`4<08=g<`J6Fb$vL0?&*(Iu2_K171Y*{O(9pbe1j=$Gc!iwFIUn9Iv=`E(U}L2WQY*j=y{s;5AJBbf4Xo2$rSXMMD+nelI*Q)WWzyAbIa}`5YPq4VrUA5F7!dOoN5IueMeMXCg@@B$}5hwkR+UYYvmDAko>Sa|2$SKV1H!N}f-WZ|GNM=M8oN$VI?BX<jz_jLWsQgn|mYlQjY3EQ>>2&>0X3Ny-)kbPbgw=inTXGGlw09-IPMVEp5|Dh|Nt%qps^#Bs|~Zft3m>e8!ijF&~M=5nT-J}Gk{?$oqTXO9UUtb!NH{vgi<2Anv&OD}V~X$r-j<wOyg{p9Ea4)+jkL-&%M!VsG{LYWQQ{7fi{$n5b7dDo~We$NHmqVf7!71$p^;>k%dXV-Y0W4M%eC2k)W7gDIOR!mjqLH85t*w@V9|E+TXu0(VNOfBdmYA2bRkEec(e)4J%XkSCi13bg6w5pd%oN!X4s=?oysLQ^;3R=p#o4VvohmytTCYv;2AH`twi4j;@j%K%Fd+Oe`v^l*MkGtlD$JN^PdPxPYEd`}JH*eIrxb1lY+gK#!%!J-7abL*bC^_=!?z0kJgrI2CTP7t{vcT;R5f+u0HpO~=G@bT;(c#T%?Ef!lLd9`;$kjOKgUFYb>f#9>8p~s)#8b*>d895SzU<KZ1984M9T!f;{?$}P!g$_jI)iNyRx>0+QAQU7Dd6?QYp*GeC?{lDPq82QvX}S-Om|t5*Q_fzNQ9eK(Z<8eEK=MArJvUrjU*vk+Tu>C>LF;=jdZ@u%cZB{)~(x*QRmJB`Ch7rFsUa%A9b_4x*Vk*?+nk@l=r8ZYZh%=<^XmZ{~DBW0#dk=EfdN1AQiI;HN*T$<D?HX(Ww=r2u+IcXgo|@c33X9$5McBgq;~8yjyj;!}8YeW{hh^m^Q89Q5_m(TNUp%9UB^3l4hSFpxMs{n_!(n*+$(BxtMW7z<`mVvA_q7GdQSa<0~zPjhG+cQ|{nmqrSroKCLi^@(~}cv_LDo@JGT#-&>aPM$>2tZ<2?(2i>xVo}Y*!fpc+6$c~336M#=okOg3b!i)ctknloD_L%aRjz5-YD?;MYk8vfAmD6!VtCr+jcbw&EG|UP#3zsZ>uraWdx&#F`jP84p@T=1-n<_HFi$Az1B4b;ZaI=Jru1ZaOxXLmzkUd^ajk|4b6RBtktEVcr)|sdJdEo4|OVB25<n@V0d0>pz?n&=LINJ;f=gPGxa1jTwMCBJ2TvMV4vcR;&?SC1Ywhz051sp)|2O?^?05bIqY^|5$K6}=N;jbs)H2n@?ydfwd|LSxpgbqsS_;<b85TjW`zKoy&a5McKAf}UqYu=Q{GgbM6ygRGZt3&~UU)bu(KuFs}#;8%@NZP9^C&Iy6jeA<IYRgp6ryjs^o3X3^@mvE^&6AD*EZJ%4r{=JBmv0Xv;>dhikPRg8IVCC$c<D42z`|D4(l3vld+T?$D@wuxg8cH18J7aU)SM#O?epC3Ge2Xkw1w|8nYxD|zu?6j^~mCHH4r3HVn{WSKi+TXCdD+rHOjD*X8U72pn5c1m|zb7i#m#zCD}Xet90BE{2d2a{l1gXecoF}jpXUVw{SoKv(CMOYRxe~f2o?i@7~;7fuAm|&E2D<dSun(%tUkorC^it0wP>wH?Vh}PE4&e7;hSb<q=v&K^ZSRX8zKQXhG5N5?X$W9x<JJDPN{@vO%$Z%@!@bKen1;7*#1DwWregOSEmlO9H9WQa@{5yuH|>$<GVRiCTpI;+}_LO2*5i^R#XL=@p{Ko!{W|c!DA_2nSe4y(RIBbdLH;T?D;o<GCwGhGfQp|1$suxz0^6PY51QdlUXtiuH0>G>M=n2*--puefqWYk3!zO(uag4n`L5pB;Wf*={3L>6m<13(W%_w17gS9<BQFsL|c^Ys|neQ<|Ej6+?~F{Bj6tSwIX1#|Hhq2jGH`0;uQ{wiP6U;1u*22#{WrdS;Q83W+5Z9J1KCe}Me*lTd-r%k9zqMRjJrq>pq)1l5oMZFDuF-6Pji_@0&4N96}s%KNA3MSfVptiEa-o~GYGxk$lKXZIBfml_5Hv(yR~a((QR8z9z^Uj=3A{M9Vt6F{rH9$Lir^<_#)1_Z-PCwBb5B75qLpi^uR5@hiNl8psNUjkQfshLS;1h<6dCN}{Tsz?#UV$icXx~R80X2a|l!Xx)3!>RoaWwO?{j(J#cxM`Z8X{wgKMaoSt5VQ!uUB*AChy!wZp5KN~-p&cMnN0@&3KJQdpm55Bx%88<zS0Bh-(iugwJ9TN&$cVY>LXu9fAj|Q7&e%)R)4Vvp%rL41k3Ww%s|3!DUM-ITZQtaBgv&kPb_zAbM0m_-JsK3Z+;p|!$#S8?y|512t-)uPs%+<^7}S~Nwi5JyWzq-iB9AE6vntEC^oP349!h}F)=;JQfFMT`_ST>brw{qfKE8c>ZP0ri`L|!i9?Khg|RuZ6GiAdoVuZKtbGe?5J8Z$%Hddt8K+2Sy%kDT$Q%|(hULj7TExHrugDKisjGe%a%VC&H821{n)S$1O}UrE@Q7DU;Fc5az3!(NNUP1U>ILh4hbpLI5-t}$;n-gnAE}E?{?+zI#l0|S+}SLCTb~_|7oo?CpP?K|=-jB|p(yT#OS>>(ykC1Hx6EuQFmY{Qj)_oU>d1IDZi%>)xWKyX9uG(tdMUw1gQVBQ;OjCADP2KtfKtQB5hsn6-bcnbF*({h^3S3g2FO^5kOmH9E#GRLA1iiy77(=ozZ0}E0v`GWBiiLsj-#|yL|7Th$7L8W%8gaZaQly~uO<pT@%kmEMg1ef!HSNo4psmZQaNRLKWpDNLW?4in;rMS__K<*rB=cAA+2KP>YPi&sIFs=C+pSw?(4XmJ}0M<Ex|OIF?hIGvH?6t0MmYoDT(PwVI?>~?-v1G-dVJq2%DTrxM`-!4VMK?{_&B<8xEmWA(yg>8*<tOC7<^}HqG(96itPk<JxBh{ME$fR9NS2T9B#Kp|8SSoW!2pT;)M43zn*3xtTp`k_68gY0@WxAdV3r#nKeyz^^mY0Lq?38Ns})A+m-b%xy-ouN0cX+Wiod`yt#fIP2xbX#fqdS*J^(+An&biB0uGP{kS=jez<m&ZB{-T~=NI<zlY-p|-!;ZCIP=vUQnF4V!9nBM~IZ>3gb1tnsPjSDuOqXyW)InU4O}>R*bVV`Xf!3nW<m=`C#JP#(-4!cM5vl#m6*B%Nwm77rfJd!hr-VqK)Cd@{{)6h2&dKr83bBrm!$6N$@w(03<|8ljssp}7tIn)!XUyYvN;H1MJ8!yf)W$9aoBbwP{w;|IMnOz*S-Xdu539;&u}8=?H{!`O@3>@VNEmJI5&?Tx2iyG$oMqZe(g32ug*FT>k_L&V%NP&Vt|ib>pViVN~6VtBzI*=fpgCxTQ@lzFd!dA&pxg${-9j$WfF6@EUJ4{l7W19eR6e0hYz*c+Ps;Fdf>ID?StGU@e6xglf5G8p7|b`w1*lpJ|K?T@6U;f6G@$Q(<QfvzUx0Ab-jHxzm%!`RN-J?cqoYlAEt?gZ|Fi=)F8;6mV(0itylqJqHSX#>{%-pW;GDA%6aHdu|JYni6+o#ol^FF;ieLJMDc{6cAXUsvlhx3%lw!YGsSv)-+CVs%9wG|NYg&XI&LRXit?=4ig&8IFeY0C|r#m92DI1JKA@Yk{#=#eX=nkN!5N?}C>$`+Su)WEeTk$fz2re8nYhjZ)?S49#iYWm3oZgGgd#rid0C)0nrW8~hUp>kTE(lCj)0QB)ZA8C^cuMwj%@VKVNiPRrC^gHda(aJLe5<3b%&5Lt*ZrEV9LDDz%+F|n^$VOBxFzU-1J_)>KNQ^B`pY<(Y%r^fNZcuD~(IZ4^Ejqcp3xAt!ml^)Bwgt5nn5l~Vi2+l&q90FO`PT%#<bhMO?IU%GQWuA8iU55O*H8p64IW!i`e@A#>7dn6xLrJ2&1B5|=dr6X!q+uH0D~SN>8)`wN*X!7AFF!RRT=vg)m|X8t9HKqi5@=fLJ>A^p@1s0jfbpno@MxJoDdLR{t{3m))3B>ZR)X?vj!5}6Qum)1)%RBkvNp5R00#z2P?&Jh))OP|MF9_S<Ul}jZAUKN0chkX`y?PZ(KDA=MeZX++M&Su=-tfW#pXFQppUU(*14%gd3^?K+J}_L)5>p3PU2Y?*@<NC&(RlHvQ8C)Ce$IT7e;z0mJBKPOk$>T&k>aX3?&H;ewil+ye@!@v#Q~QAg_8it3&PHM@XwoM?jk_NYV#Uhz9|G&5Er-gVyW(SxOo>M0cY-AC@VN!m?AHxgRGiql<(%a#pVhPTilWe(}>fM_S;Pb?R9hYZynEC=B|<i^a=5ay!&vUVTN<E5Bmy{K!lT8Gj%Q`^5*`jA>e+2K@Yn=i8;I>(C5N!xF)=<7nP1G225dx7D?d=EEF{VLA^^AwRPqbiU!y&`*j)w_%L^XLC}YDpx8S{FjF-Wvw}sWs7YJM@YVZrJBH>e!}6p6PQ>`cK2I*H%aF7vW|WmXTx~FTL<6q^By9tXvFsl7}#qAbS^o+a`+2FnX9?w{7hsJrCG^&bnP58lz}>#?fN@pS0=E8@ED<HRr|m~!muX`9D_*^aR{a+hZT)v%cWy{h#U1SX6+hsxY8cYYvT$dzqE};e)}z?uSm_~5I~AX+)1!Lp6cVMzd<CYA>|>I21KzA0dg`**S_eu6HVVSVO^{oN*fq+#qa9g+Gb{U&0ds%<V33LgX}?xtMG4PeIgmCZy&a!XLO3tg)>$(N~L%!VH14~8PzYofzbPJVlI3$Q~b=KvLWWiwt}$)W}{g2S*vs*z>(8{w2XxBCZGx7ZSsj8!cyZ|q{DUB`COoU;L)E?Rr<g6M!cCZFpL{!bv~yA5EsxoA6O@~W}-O!g5mf8;UJCPSZ!t*O`95GfZ^m!!=^$4LcJhfo8p=OGSoQGO8f1)hTqxS^rx6ZB@nvYb32E@DX!mafJ+=`-TCCI$22BmpH^=|ypg{RvYqt>W)J39Zj_dP+m;)9Q=uW}MjHBv`kob(&W&0@5o!JCgYE&z$7m8qW@n#gCqJcGo)~0Mn>+E&!c(-Z38aG$Yiy7|8dn!Q1*o=0^44ID#cSQmHb6ig*9TXGmYC4stKtSUus|PH3->;uAzvVe>H$_fRRd`_f7QaG_FW*3ZNN|QuH-}3Zuo!SVkR0SCq2iD=PwkdzAwZxoTjjU0Cnyu^Xa_P62b^}p8D;sqeu#!shx1eXat49PfTqmw5hBPZrLd#l!oIDa4n01;!hdj4nm9*DjrYd29Xt)^xc5Je8HHVQ5gnF)wW-9Y*9dq5lTGyJiigBUkUoXuSgat_2Sd>#oGU!0iBk3Vba{}*QNqnp!mSkN~DUD@fN||eF*NMqxP0O--^&ig{W$B$t)erSy1eMIf#no`ks!mH2_!F0Vo7(ZXr9(kb#*1?t$jm8@JG{q)gSmr8s=~f+4Xg$>X$wj}3VZV+h3|s9S$J!hYSLVe3-rbBD=1xl!|R-%_3869h@5unn~EoY7U-GR->%JCU~~{Xzp-F?Kj8?^tqS2ckMRj*K9R{QfTeX3F@}<#`9(gMv!vV``Bcw?lVQfIcA9tR@>;baeHz^XVLuXAciB`}-bKq1!&Twk;bg62)OJd=O+nQlZlY$ZIDwEIWLUJMa(1|6=h;SffRVD7g>&IMo&@jlEh^z)1V`2?%ong|O&NLgB)mUs)B=nsF80J`@^iScw(Ds0rJ1FWViO$4Es;zM|B~fJ<IDcrT>+?>{g&DWfNHfV&FJRAIRM7uozj;gUnOG|bH6@_k4l&xA&S%a=HleaLRfl)!_`=W&kxhG1xzE!LiQb}r~O@YE~t7<F_4<X6VGWKu}z_aly=(<7o!K*yrvvgzlWc^JvyiQz+-1gyv4YXf4MyxcYY7y!R?I<&lafQ_t$^AL8JcVG#!6ik*D`G~MW?u5Iv#2~g%8rEvuLq?tn0gP|V>NkjCD7(J!GMPwLe(Sa3!xV_6LI7|666U?M=#WjujDicfle~#k$klWa(xJT*{|CVgR8+hZ5)N{Dn~=>{m}~#4HrQ|?%zPA;4#K>vP$GwyT5A_zNWgh8D1<ZfR*Ha&7k=U%qz^N{=)Y-}vwQlj&G!X-RuD(XI<-R-Et>ZGM<~ctg?~)v))y~0eg9LEn<VtV6EZxtrJfU2lL`K3tjF7VY+iaX?O=IH4{(H8;Ujv)CuVfP)j65pVNt=zH^^_qn3a5NrP2u4N@IW?NPsjX*H%~1E6zmQClpI9ukLa0oYIBG<*=5FO2K2iJ^Y8)+1dqNnW@RF87>J39hk#`<4lhw`;4>BqNaP1cm1n`%BsJFTd&NQ)f+$^l_$E}dXVOBH-=ZLJ4nGPsYc+CFe7~UoZ0nJ!7{~=a%+5MTTz9k*h`BtCCb0BhA*FF=U-i9^17nQn3~<GS_$Z)ZDK*T5(%1@aaZy;W$OR{1Q@_GHpZsRq=jeD+i`(vrs-#inlg6t<A)AMgx}SX;x@yu?q(hHA5w4T2&4GN_r9AT+~vjVe<n__T<YP0>Jla@lJ_DeUz8;1@>xof5c*V9zCkXtR2|rk=K;~-y(~@fdxOqj;4#4K@BOwacS~~F5d@s0bIqV~;m;~393ld@`<B(f5D&p5sBF_mDHjI`-AiB7=;^m}Ao|LCNSV53nR|7i@*AkJd})eAlmEw}aN;{=rhD?4XjjDrE>whdS@fZ@(QIAlA404RZhsTw+8%)N7~l^BeZqxNQdhs<PIHmnw5NinkZg7qYZkqp+Y;R0t+o?C)lwMj_%%?}t%6^eA06Po^_$zpL14T~SJH7@T-=7}EMc{&S)`=Um7D@jO6}z-CGhEm6fBgfxUIyEM(YMsDk<Z1jFQdlrges(3MBmF*$0=nCT<E4KoFYqgbAKaYT2Gd7po?rju-U8#p3$Kx3VCBP>ZP;g*%Z?hYleR!a;mVT2QjtIrUMpvsHT0DWxIvu{J6gQ(){j=fXeOIPPginjsD^7NWnHW7Af3=Hre4&7|@QTiC@B!G)w7c8q|8Ay0h;i!Z{b9&Emc(pwu2G@#p&LOwo8Ds9o;ahfJY<{F${{k57Eg)Bp4Bx=b2Bf!Kf{U14ifT)3y-d`Og*|pJAf>cQdc3XRq`JYhIfJeK~4}}^aE|Q6xQv?W_q%i*5p!2pQNxrxBv(E7sSM|!~#oNaKCta86%e8Y(jW?jR2}9+w#812>5owgt;s@GbqFECyXSXfWr^n1th@qQ3p3AxJ;5y+TUw)Q~vu5Mo5@*)Lm0x=YBXB9$NU4?}uB0R7FwMagR6YfOYzhm0)}8zv-6ZB1h(~o?6BR4N9R#x)*(m@w#^rl=uDZ=pmTQh6+zX;p0ALVgN|ri;)`BuA=#4tX!j)OjfTQqp^LJ^ao6unJG(moG^XX0P6eHYE<9Rp>QC-VPO!S$oi^T@?j%)?_pNsI?q5f<1ahtfi7{WnOO*mJI$qrGF2LnXhH-P%YQi(@3-}IM`LSfP=MF*g|9&q7MC)HLi_YQ|$y}lYLeu>&-W<VU+8o3XSe;{TWtZUS{4<Da;wl-A<mr}|JS0Anc*}$AXB0Q9oc?Low0$+sO?f^<w-a-T@NFai0+&o4&DMm#xSyZ;gG6+_zF#|y={;_4Aq*PhusSKKkNYYrPWacnGN2q>T<Y}y&_0BX`8~knOojYeQ+vLca7`)!U`eg&?t6N0q0j}+umbdQ)#m>`zWY|%v9f68$;*}!)G#<N98VxQRQ5z*r%#?W!!%Hgf0TJ9_SZi^ccSnKZ2Hw>nDo_y;-fFfsTup1d$8D5(F8%dCWpHqqgwp!J24(=N<o%5@nGl{Ly8>1JY}a7g@yi62v{8(R%USbHPIm|XJ+il3DNV+&{?hfGH$j{QneO1n0La5p*3@&Y@T%t&Ekm>LU+F?C)7xz%OHD%5Wn5Tv8en{|oJMB@CIDGrGGf{H$;!M2iV&#0yp3^~=YS2671&c`BB`kCBx5W~Q9~WAfY_|URd2$0nhM36Tvho491WIJ_OLCuxYMq5-6or|4&$8y?nX78NhH&l0JWOG_cNKgX*jv`E;^ghSPH`HKK>JlsvP7_7y{ArUIkZ!H)L{){T)K;aPDsMTj|xaGy=>WehjN9l)gAPm)I)D-Fu8(CKp4zdn*gsQdTRTn@rtUPFc^89t5U*>*8#I7{(;*&lk*Wk;e4$MPPQyUgvXeq1X*r5>%WjsNWL>xDoK7$K=t?sb|8EDy1ugl#9xh1X`g_`Rmvb3@-Zt1WORt8PJMg2`QiE)3FdR_N;Omiq)$6K`!xbr<=UBg&#$;=XOk!<nB?6Yl6tm>4NA6U&o7|1U(|r@$-qP4P+<(`v@<3G4etIyaEvmb&})<VLI1`!{rFlb5VK(CkE96g3tzxNw>W}W*dSIIyBG*z-z&Hnv5zq_%5FRrBrqch~5NlSG+!)5d;9E+A`8(XsUPz6hnX?w~K=w)GjObr6NJ(4h$kGJ;G8U*-;bklzs^(u+5dRjtp3UY1d*3@u^)oR|GwxPGx+E-0RSz2Kwzr+3a~=r}J;98oHE2;sT@rBr_JpT=6mcJFrlUR2T(HNO;KZ%K01AZl+OLxXmXJ?$#=XMJ*&22)#g?{ZZ_HYt_pn04k`Iai^OE`lY>hmjMQ49pKb-(?-VTDR7!MC|z3dzy+6=a-9&m_fxa204UjT18%kV*=`>>O2buO1Oc^v(A_Ve%2|v>81_-p*LCJbYd;oR;+#&pa~gD6KRPW;YONxXqOW*L_B683Dov%<$gQ5zS`vJ9DrY1Wl-lWcf)ME;SDG@l(Fw_|ubYC8Rv&Y&@T<Zb%lVqI&u{-M=nlQ1@(be$y{z>PV9RF;R{%cNAR0(Nz!fA(B&=IINQ{m6;<y2+t_T3iZ7}cGM<2Gkt#z+|nDos392cj;0lN7Bczq^;TS0#1NKhB-Z$;hucp(~rd1`U|IC)NhPeK#B(X8zaOJKE%tLN$IUDnU#NX@8#DK#R7fMT6hU$FXtKr!P1EFvfi@}prv1j)8rKwK^7N0;-jJAeLL3DEB+eu4}UQQ^N<Fk8CZdUXnKw6CUQHVvVOtrS4&KnC1c^ARItoPGFSZ~xd&hf#t&0=!Uh<J<g~yqO#+8gDAt-?NF+@gQ^DU2LPs^UcJ?3see&Wax<f@`GJnIDZ4M4^fm(XNOLm-ER!n<clWg?%g7%CD&itji;$JSQ5;W{faI{9)j^`%r_gZ1elEx`#-~SoSG0(lGw7O<01tVp3GHXxUZ~pKA__29<k>LqtiNsPn0|OSd{W6LCCViNE%RUL;@F<DV1wB$q03%6nILVF}ggE02?PM5(qSZAw--jLj@w55$iHE-ji@-M%!D3y3jMvXvJJ=y+o%XiZ2FiL?Iq3G!Y1}XqfhU)oO&1wnpS{dHIV%cw5e=@5J(-OIA%;y4J3g4K;mzy(4Wo3(v%U$wnhQ(Y2$hwWe@q1}^>gSVRRJ<x)Lu5IqzacH|r0@wn-MAir+I>&Beyqo<VH2XBT+B2gQEYRowqmN!)eK)<6gnnC<B6~=b7tcY3D1U$rC#!IO<HC=AQj%ec(Abu!!Sq|E{+d%Ol)8{q%k9oxY&P8&iLGhQ$9xCZtf-$G}^o?$^khH)YdA9H>F}THp3<aN4(#{H?;g>9KIkRnP6tazg1~gnfvpP5Z6v#VE*d~T73+p4_YAFVHp9S~Yr8DrvzcByZap)-DU|kv}3NUVo`;>tqROo8`m!-hvuquP?`bju*lfy_g-6v(Fa4JT=jG=BF3Mh@k)<!`a;w&sx(epUxTBP3?J{nLNab1RVtiAyoZO1=aS-ijCiN-Y1jWPI=K<Pmckz!Q|)=ggS0&nGIwuU|N8D<)!t2s^;aaDFq%Lwe*_JdyV8Enh2;)*Bhb7^jq33)p2>s-`?S&zg9r)*Lu6-rS;ZFIgnv0FUS-*L}gX$$Gx-%{!u_-9i`{N%~VBY;r|AcN18sf+<4dZD!j)XeGxOP!+>+H>wLX@ZzEN4}G?Q+XV?RKH`^rjR>+Cmit2vu-x!JL;>03YV+>*gbmi--3cIBSzuhx7##?L|_Ka7ZI#lZbh_QvpgUx@SUiKCYigy@xBui@khal%ftc`_3^3`9X$ckHXcw_NUXp_k8zp<cA8;n2AA&lVZxoh=gD59%daJgz?@gY%KHBZOAY5P5vGy<x0LbxVuGblIO`^WM4vR+2;r#!z&QDo)Xl?!N_|W2`j^^k)eq3@Z>hU=Z|Xo4!w^?>Zzt_Mi(VWsZ;n$0r+KLnRRm=Of>M?*?5$HV2slq9?vGAD22L*&&HAg_CO=nv@&mu_i1cA*Qe?!`G@SyoN+s<zxZnu)eUI9q$6RBQSW~8KtK8H`g-T+N1bkF=O0#`_=yPeXC}En$FsG32$^}$ZcsPCV&d4wbnU9;!k8AYx3h>^Hy{;<QNdc#uU~Ll<w1BzZ8Eqr`P<m}bqVyd@l+~bcFXwADZJ*ri7uKL~{s0Moik8A1@EjDz@uu@v5@1p%MLWHyez&W4mB|SIDML8;gDo(knh;G;7{o>iUe$$~_6+6Ij4x#%KEQNWS}FPSo8HkY=SD<AC}ihsV6X1%rev?`g<OZ7WJ~Vdsp-AJFhZ(P7JG31JX~68>E(k<hQM$^rrxKIsA^dgxlBmkDM>Mlgnfy^7QHomNLfdV4a=beTZ4!x@FouK<63_-K1&!jI<L%iP;JyYQ<Cu}tiy6R-Yl6oyUAVH|D_L)#L-vR;8f^6)tThD&5n(m*gy+$oc*<qm^dMWHc+P5fJMSqf%i@pg@6$Oz{Y3euFS9IrkWmJ;99JXnBnON_lhl0E*2^||H@mR%jLTRDMf(t%q<fFmsv}vGb0oOmN-v1oS7hDn2%XV7=~-qrqK><9gLIHcJFK0c!JBnU=WHmmlKT*9>NNze}l0=eQ0jpkC@`iHcS_?E<1;J5RUhfKFY9E0#&7XGwhH+iIVQ~p-X?r8Zjm>j<sS^kO7@Qem#P=#$LJtPKhk!z|2X~Tn*3^En{HK7Dtl0TuII>^OVX+!2yk1D2vP(lqaW0a%~B`2?Mp@o2zsrj*IQGlbO*cvY0WtIU@r|n9&uk>GYHJ7ynJ7D_9bg%Ootzr4t)S0ZT0IV+~MhJpErqym1Oh5xl-^1nTBQGF@d(qt_e<K7JL*^d1S6Fb5aYCVos!J<8m!eS-)%vTEHdcq7!ZL!*Tu0i!L$&Z3~cMryeg1<-+<OapUR`H_e}Ro?}4OK_*qfPD>|x4nI<oiAW<=u0=k8eH)T?4VS%<A;^+VI|XM%U0A(HHZ`V(S0Y4En1|6BUy1ov=UhNH*7?bfU3B&%Gz`SnPA-}t<<+7>0ft?p~#2>+6Q*AcM0Ig_ZIvN&LvC_L|jcmHEj9qwo1lqRlXKv&BfC;N~c$cya3oyhb97C+7!;AIRAL;<kAqiZv|_vC%SxQQPX6aCPXZI%y^`9=3HensQj!7$tHo76<|Oxg=nRrgV$wG{y9klh=!V#s#5j(^Q?lgz6KyCP5KIVv45aJ?7p;RpkFTuA)tow2_+PsdIA3CAJC1j%FDUJco%`)e?1q3g7oe8=}o>(X*|#lV{Dr**4Ur)1K^<lP-Al?&dq?GTA&Ju{6^V^Zm~FF$xNtLE4JX~fV3($^{1I&Ac8?uJ#tbbT#MJ+p;<eK%{AtbL)e4=-i}QZ^s@fJYlz%XcJhfWq1+fPuH@0-Z`KS8k8ouOp9fWM^m-ANTm5)b(w$RC37hlqWE07qc@7L4q5Qc+(lTv{Ony13KtBxdB(sw$l}q$QIC?{s(yakU?y?>P<AJweGNE>F1f$oUB?zEluj0^kN(U+A+3=+B$B&myK09kRkE{?3VFOHe-W)~+v+L!!SSnVA4ru#xnbt=)T(~Bdaa+%Ip59&)ET&TR^;5i|&j>AXnl#AZ=9+(P_E7+G4Xbxbl)xn4ANo_Pqa~!88M9!capzZUPhUS!ftw*l2_|fpvc7&Xb+I5nVl}O-OEdsm;Lwa~Y&`&$wNMBF=$iM36ei%@%@{)`9KKWoijDA~<<0d_F{mx@D3=`oG}l9ly-pQMc1l?x2Fc=pat*?;Ypo2RElSc%9!ucYyt}YRL=m2vqa9@osgPPB$J;_a(@M3ahiYu}gbiXdj++iHlM~;f3uy)J!0$`=wl-;VVP7R`-eb==&pR&!sJtogSD2z_CX5-mJv4Xhf?ku_ro{e2+?`z<sd%NUBidc(bHyH$7q9^O8gwNPwOYo*);V8bqNy(u#*0?^00(0ca6gA0q-6;EFcpuXmBn5{g6uu5CN=?bAR$_4czP5QUMFi@s2$Sgv%&a^ybI;qs@l$0`)x<N?@(X)Ts2s{O>H;qRB)L$3`%#ve--ze)~Lwh?%GclSC-TN*86XdRr+ZCXlJOl3$?PO$!d~_BrPVS=K%P!b+R0-xVCzY0L-l*nXBnOm@tBGILp?rUvPpO0`{@Ig3L;z2}_e&nkYc)ANq77asA8Ax9M@2^IkgnnD&;M49ShccHY3{2s6lW9drxYL-5imq|y?{0$(1doEo`kkcUtN#tPlI$Zx!SA)`VxFQC&2Mb0mZ=(!O73gfzKR^q4Yr_j|sYsO!NQaiEP0)#}SYYyM0YE4}}h%OGQDBvD+*pZ<wgY(pkLeGRc$%MyU5(l=?hbvL>xtIZ|Hr&pMkel{ze(!!tL6YpkaW#Z21-N=&ZD*^i(iOsUK?>{obRe(CY04=I&<CKbpdi>+kzqd)Zml}mSbvZLc_m97l3SWC#&~!Kx<^lf411V%?Ekk|O2yJ{7D`_3q-#?rzEO8&H$5Gf3QQzeh{0ldf5Efdwvu)$TM{NL#d05hm*83m1PAEh7C>iNI(H(2bVl;!gTY;NCCc%SNWsD?CDQ6Faagr5&EE?B^FU+y#pTg(n5}=P;c$(F&H8H8uh;3sAWqr<!vLb~F2=UO-&eA#sf}4e=Ra}aktC$0JkwjUuhB?lVdHGacC5-3;XLr=&Ib%`6~>VXw2O7W;mE<gR&5qU8aY%C4<p+u_(xWY76{arAzlA1Z}aiAQvpF;HCHS~U|7S9?O|lHx8N=W@+D(j6pWP)Bk6nJBBDH<E~WUOpp@C1$rR#=>e7C4Pcn=c%AX8Ac~2iiY*-k&aAuV><czGzwBjH{Q`xiDdtE@MVFAiUcZ3j6jzTAW&*xnZR%Q+`lQ}l_KR4?Ip2NwPG~6k-V;p3GIF4RNhiXVJZbWw$n9*Y|`L<7@({Oc}I~FR{&b;g47F-YUh=wa!4K<jh3a=o@D`t?&-$6ezgM0ZY%k<dqSgipU)tjRmo>&Cl`EjrP0}0${M1vkJ7~IrKv|t05?1|)S?!!z2$N?zp=4$yilI=>J)N;vl)WDkXuVs$r2HdDHbw=gSfj#%j5eM``AMYRPFkm_Nu<`(cUi3>dhSgF=7Z{m$m|nhUu9Nw}BaCm04na7UOwsWx(S>r4W;AVxsA~@!W&LR2bqk8OHtx`Yb92?goKdsL=Vb~4b3O&o^1N<Xz$cgD3T-*a$~T+BYRB>2s0vhZw?t$5Y`nj1MqXO*tnfWy2kb_}qi-&j_TbWU_F$J7r;A4Hya1q2r{d|-n$>7jTLO0el};Wbb~E~ObsUDmiDvI+L=H%>NsMGPrPdi6IHjQMDR%zt;SA=@ANf@4*YR<PsS_G<n=Ar}!D|-VjkUl9#a^{+qY=yqpIt-MHsc>w^xGf7c)`Q4$3Akmu4hZg9q>4>I^++6_QLcvM1}G6NHC*POfx%s5O%)jl%w8v>|nSz0P(+s=XnBW1sKj!SL2N`@4=z=d^zaue&-4POGI_=$Tey_{;XKR=nI7icW_Nltq{7aqP$5Mzz4`}96PWOG9_wT?+~VvTsz%$S$Yqc?!mMHz(I|G^RX`B%H!N!4;3r@07&l!&?Q6V(E#7~q|5eU08Tdp3YoJ%;X#b`=0{vYI3wKd{xEag1Kg<IW|uE}kB|PC(oBe3H$LHBPU`*s5PAQidYV(xJiw^dEh)@15;T^gr+iYtQU{CkfoL8^779=uJn?5Z(0%2~HjZ=VMQYv=L97I8H(q)2FUx@n5tbz)u(VIP)u)Of9<k|uCr2}8EA2GV4AqVrQT~07$tZ))_!5IcZ|+V`AQFsSlt&=i95*|a!zp1W+4mWr?G{5#1txSvQ=r`;VrP_$Y}xG!XmJqSRf)?EMPpdB%u*HQLc?9aaL-iL7FafXlXN8EVl1W-*+W&^uW;umtw+_CV*jDkMz9lNmW)mYQ3pwuULKW%;gdmS11H=`_quD$<L)5M#)V>JVo2}zU-Z%U2F?1|tKD=OvoAmM^#FrmKsp#FgrvG{Mq{CoSl3aqND4Z0Y@$=uEaI}UVRaRc5f$JrQ-`#I*(c2xzXyx&RXEx)W)!f$ui06^3=_R9rRlB6OwW108$g*Fy5~1JXzpE$X|w5+lIrEdX5i=i4F(^w)6!uy>hno9y@!?RLfv@DEvJC6f2`&ThZ&^oY!cn~-J!_<^3snyINt<GfS{Rv?7YrLu7)OCm9@3g9T(2A5Ni}2lxQk^8l*Xgl*25YkwCd_qbuvT$i^0oU7oRGBpzW)IQnU;cxVKEkIJW!QPO0uX-+a)zXeY%z#)Gl4(N8rp#n$q8>lLZ9LRbsb2Ucovw$QG#<C#UdpVuAcU4?MO3%Ro#s_)7{0Hdnt%CPR8C4)YH}-^Fh3UD^x|8R4+u;H=qG!ru)O`kSO8GiI>sFlUQj|=x*^M%<OXsTzBPRxp+$yB`q!>M@s{qO@cy0z0Gsj(_DRysE8D*910M-c)=*Jl!{mDOUEHlFUUDY>7%ovzhGC23V8kqUh3x)D_?TC?}V-8ISV#vY5St~lGz<_G=zy69WXh^<^S8G7n)l-C~nW5?RVa_Uk63#z`_R>;@j5IIQ!&z3H(LvKHWql3N+zoCadwjtu!j*#sES;1Rm~-CRcw|Ov&gINXK}lM~%M}oCfy0nGH$3#KZw^_WSTMwE71H*|-Rr2uV;thPpO(w+0j?uGue5m6`M>sx7A1FXNzB4MH~^=fnaQaau**o6-@9*F>{_=CNGl=U)%I!xbZ(KgM0+htM9*aTWs)6@=|d+4J)hL%gXL&as+K~ZseQN6rE@hjt1>X-LqIF8IllC(3)(Gy$uK68j_x7Nj%^@A2PBN*BD*JExAqwMrGx1GN^rFgRmj26pVzgzQ=o>Pr%`KAR{bI~q9Bb>(*h^ep$8MNimci|-|j4D4SS_r^8ltb$TrL}w$1xHs%i8LklE8Jp)E|RR;coO;|7Sq7eYN~6sqZ$L*M6bXE`6p)A9+!VKdiT$@MjQ#Jo=mJ8>Zk#6);{Ey-(}Zy&e1s=>WQ1C1igtt;YTO%zL^=G_#OPz-4>i>F*PM22F=5%%gl2uRAqooIRHkh!gz(tpgV*jLcXFd~<nk@TECAW5dn$i>3`WW)e%AcF_be+)+gjDAosYAm4q+j@UDNw>V@%REH!gYc~|RYez8VGbv4G9=S$8x(U#ygQtW7+ub9)EfL#D*uEZcQmf}FV70_Hl)2EAh`{gxv&$QzK8<Tyy(jPA|D=B*@d_SlX=s8Tw#T@xky+*IDZ47lQoa5E<OZo5s4pzm6<M={!tYep}`<{VIp%3oa((bU6_WhgzX}pKj2F(1+re1xY9k|07-sfCEch^Ct}LgJ=Q3@oi6~DVu2cyMiIx<|D82-K~*6B-nb0p62^)yO}{B^kQSql#6bbio{vZXJdn3iGeS|{p!7^(HTu#?@420IIhNC=Rq*qb`oF-JhJGcT24LQ~S%|Z|2pAbo{a+KG#(Y|`-6>$DN_{-3tAzeGk*i+20V62Z(SB-10hYLJacVJ6#xjj5rKfiAe`_+RN5Fe$TMrid35cWv!&D(r-#s3QWNkiDP+p$t6B0ZR5Mc%U9~L84{BccL7F3}ZAwEop^v5`vo~)gC7gX*59W0{P77k}Ah_9n>^*8C)<1Qd`$&~+99HTZs$U6fmfJ!QJ^U2G;O1$fvidaz;`^23KW^4bSX1D7~NpWIqk;gyu&2ESjG}{n8@)s!v{Q>9M>Hk%fqPbiNpmTiX5}@vgE<7ljtl*2)t0c}O8e=o%Ad%09IPEpiQsE8`8kSw+oO7s^%FgxQ%qnk*J;(YGB0Xaqv(&&#&V_-G%6?5;P=eV^lVWNam2<Gf@B$VuwqkZ#LoKg@7_fBAB+u&x+Rr@3(b;dx|7e(b|AsGJcMZ(E1hz^ksrx2mw*p|V^#r|n&76Ug+5;>pqw~?BIMi)9q1m+M0FH-H1FLBQW_5)f>X#j7RNE*u|DPH0kBPO(!@%;erAi33Q1tjfq(vGXkE={Fy=auL(IbNw@f#oy#xgNTB7I}c|I?TU3;#h9)JF6p9L>EVQbn><5MO?MI9JQBu6WBg;U%q3hkRG(hL&{7SPp%atlt_hH;nB#22N<y0=<lci84P=?d`}<M2_yh&TVEygu#QyXD&B#W`UCH1{4wD)3-XIN|WQja<W25>sQKxjpIYrU4=)Hd~h+T(;qdfai*99iN3EW3rFogv)FL&)J}Qt<jFI@w2poNc)=lAU987CBt*`iV9ZQF_K@0KP(*99fVf*B)*xaQ>&&$m#J8WFse%$^vnAN)oUM=W2@ceEj_wzgHJiuA!&FLTHY0iriVkQxtMj^R``AYr*M;v6hwS^2;AA(`e@KrSK6g%&fTu_K(VN9FIYjCPgE+l13CW^apEzLhM?!SV%R<KSnw&10X8O43oit>OWT6zyoF*|V+-V4bU2!1NE=b1$XgvvN#BPh!eK<>wq#D~?06DxAoFr*p0pG{5Cu^FHZ;D8(V}=EHwk-hN)R_s)8q{RVi}PH3@A^QaO)I4Syb3+_7u7-v&diRe3aOc{MPwoek|@;xSs%H2aXR{$Jq7dWKEmju$rh;;J@Bz&EAlt>-fsy^EPaOp)nrJbR1_VZhZ}3l;g?=L+vVHl3!jaTJA{M<jR>lc@D1rTj|@)^`7<l9KupHniRjn{x}?#b$Xygb-h9cE_xuE)roUX)DVPTs+htB@fFYz%`UiCdq_dd=3L32vki`Wlhhg>Lj#KLw&AAJq=!pmNsfv&ioh;53ZsFS`cC*bIB7+Lba!{dqcWgFkHTZEKth114c2z!%vv6cSj>PXatBWrW_iVapSS)0)Dfn0gJ&7AGHUpARq=$wsl6m`sj<&XCE%y9sWzncqMER*N0Qeh!-engWb*Kx)hWW&>7Lr0D7{RyKD$%ikSMD&#&YL)-zmB%!<$7S-Tpak<A*RIU9bdIoW8$G#U7ONWN_cMHBu_Grs0dC0Rq@^3NDY<vyXJw16~G%LN#YbOjT5M)guJT8t^4Y)tQ4mA4&$Cp;R4av-1I)0gmJSIEOEWYO_y|C@N`;~N0x<S;58ZTxv=yR$ONW~><8BdsWJTv8*WhEzDLzW+8@qIF(-j&bji6A3%a`yli+~|ut8{x|1$ZK9Py7fG!j<H8HX2&o&<eD|0kRZ;6v@Aohf9Q^j5D?Ipnqhj4Fh~O<UHo0KArJu_$6+P~2#lR(YlLWyKg9*;Lok>B}hu-=sUJz9)S|huH=sBP^*~d_}{X<z{+E`gP;`qEpcgTH``31UdNPKz+Qz76?M>9pj`iG(J@wf~z+ET^rD+$6=rEK}hy3RejUzs=5VjJpx*EmvU91pTzwXQqoX*amhL(3ivX3?Hgb#<0F$>Q&CMmPdE%E=pTH;=nlWj;5qqW-(3;|6!=NuNLIa1$jd0F^yLxo@`AwS+F9y?_Az~ZJB!lJW=_|0A~pQFpQ$ssf#^he-U9519f<6Q)P&A&XC9p$P$F~xU=uoJqt!mbLzd(C|IPuG(POZAI4?0Se@SL9eA)hMx&o{EeZ$I#%I%e1pH<^s#O&_tyxlKbbqYl5Dv?OGp-VUDFp2>Jo@-AsZo9Z<!(fYZF*s#t&kaj7OjYe)OtX6b-ryc8X|+_d6!E+gyZH5@EncrNMRxrU?GWwALNjbBb?{xCH&7^U>zRnVk|e`39D#v+LmmEblykEo4Znar$EE2Eat&b-QHQ9i83Wy%N2Jqwb;N5$<w}Zs7sA7J!-=5{tF%@n^;>;t`?f$>Vlf7*5E}YY%xJg)m`*6$)vaYVJP?h3r5)6fRg&4D{3D@6-D>LOMU)aNl9lO0@%aJq7~MvldO`Fa@(PJ;vj|?yw3$u(;U$Novzrt}Vcih9uja=cl@wnvlc2T9TW102eyIl=&o*hy8j^WJ2@8-an&bhY?b06KAOMX*-(Wu*ysVC3oP2200f@t{iT+xW1&8Kd6~UiHuJI48_Xhtd00)RD3^e%tNZvEmdyF?>T(bLYlnxjN?_BTUI+Y<r$aonxr)BvVZ5(6dX5e0b3DHC02J<c*qfrz<gIg_|6=T3I{(fJvhCP%?N-Zz4Hf(al%NrBLfPAx26SsqtE<G}ho7rVNYU0?pDvOx&(ldK8@V`kClNXUoR!0=hZSRHR$&48}kL7A<$akGsNcY7qJi*+CGfS-2M9u1A3iPEG(~Nj{p3;#Z3UCVf)S5;=oS<a=PorpYuL7-~fsriJLU;4YD^osBos1Kwn;gXA85lB*-@5DH`VsHBKVK+?IBrx74a85s$Z~HWFW#=0BHTauhTo)utOX{N^d9s8zN<zu13a+S_#a|uhksa5gchR$7L*~B$A^UKb=AQpfv+6yaOZVw$+6)l4PsL<g9_cJSd&8T1zN-b{monF{iX6c*Asu2A~I;<f|2*w&@<_cq7S1ThtRMwrNA(bdY7{cSPs%W3P+dU^wg7Lze4&&Xrfe4QGTPn?hIlk2{@ybQ9wH~S*?QpUtu-r5>$1#vkpCD)`SW`4w{G+jb)V>KV;6rhnGGHB*NR`gX!Z}o7L!|&5JCMI(L{QGHq6=)cnEyP-6RtPW}1BU>ryo{FxY>kS}D5out>7u&hE5o!l?k=;?1kuve=rZSQ`X>C0y<;#|2zWgc)9g9R#=1<S#p=Q|8Q>9N8|`q+@oZx)e?A^e44Syz4`<R53=x%+{RO{;HMeH7}QDj|b_N4Ps+*eCAavJfL{3u|%}ca*feIp~E!C~wUD@vnTak*jlJmT5kabgS&-dLnBPTR>wd*J%Ucy|d~<aJZZI;kq=+Bz91*sc18^-EnL}|Fzp++k?0UzuZ<>;|FxC`WAVNa{2be{tf9Mh+GXSkHQdCp+KZ{+t7?Al%cg0Pg8_<zJFgbFKIlvM+#uO5Y}S;cXlzcwH)-kr@Ym@x5Gq=aBi97c7$^zjrf9LR6ca{%>|WOf;{L^ygBz$T>FlzWGTmN0@6wVPfF0L0zlKP94xF-G^iZ6-YiI5M7^(A(DY#Hh$!NZ0zh8}QNB8==+p;mq=~hNjSuX$;-dlO__=B=vAgD(h+`soN(1U)>qijGY4ov&3eMQu2IDi59LWKxJBestN?N}oo%X}i1{_%3&5lPS9mWLte}Awg=qX7<Zwm-8_w7rWbK^?&Zf;qFQ6knaR*Lvw?%%!+)7Mhx@>M%qJ9l?cZ$*{}w6&PnJQPOG9uc4CF00Q2AYU(bq=4%rg9=XKJXA6SD%pK>FF&I><OHuKaYA}k$3dJV)v5m%lqYFInA*nD^z{3h7n@&sD(X}*!{EfZzbA4xVU(@liOG!A6GD*`t`dVZcwCh+#BnCwlnM?*EWq9jRaoHvT~n?u+OtXfYG);~?P$c54R#7Edi3lPI_SE-VmQVs#;`F(bjJYK@oji?c^S?<<KhGy&tg$W9&JEP_wO5G;KlRrV4;k=uMzdLW|IPDy+}m<J#+_${y0@{=H7o#--PG7!qvYBUq?${^{jOS?gir>_1huXr#J<4VRVIr3ErMjkJx$Rgjh-*HPV(>Tb~k$j}!>${e7M(zd(p@QP@K+Wg0HPV*)i@Y{;`RPM^4|!~32%`5Jo-z8l*@!AjUFnRZV^7de6qU-H!MC#y^~+F62^3zE@`cF~nq{jucA7!xRI>446#6-Uw}hgkoF=wzvt{%9*U`;#&oZg(_z{}MM9+?C7&0xmKc<KzN;`ZTT2=fa(Z6qAuG*Fr{1m#l5JX_+()2F`x|PH9H@?g@9zD&9yA4XHQ^eJE-xFcsi5$1wfhFZ>u~p=BG}T)fs2qq~weDNKcw?EJBY5P`?WY;6E|+m3r|-!i?<Z>57ICh=+(RBuN2YnJpsVQ(3k2VYULJWT#}FxAzl_rd1Z0!$3RVl?mkzc1xaDQK30X<dEN2pkG4=zQ|@74bGTP#&X8L$YM+(RZ4<RvrQ|5*|Yg@<@gnB|77bvi)3av}|wtYAf7Bpd9;(wKJLyxfV@#5C*2bA?*Jj21=G6(m<b2kGvzkexL!tvC?=Ze{9)IE|>wfPDLdF<l(k4oHh<nA3`+!5@|caOc7ko_N?(m;L4c&xF|+T?G~^nKx(r9si3Sz|N2=CykG{iRJDYmyW_GM5f$24cXOq<mbP8ZiyKVuXwGUk(wy<XzL{VjW=5QCTxfyjpUFnK=hCBw!+Gu_As7r~@PyR-RKQDMxkXYNriqVpCzL<-<q=cj&b(z_TV7kh2^vJ>+1Mg6!yu<40rC;wVGsSx*$Sv6nyV5gq00%&Ww9<JPAx4EX5XPc)jd(_f_Mc~pULCgX!}PpWTacfgESI7Qt!kmBujyqsTcuh*!+ir_USg9%-c1&(vvyeeh%wMm2Z0k0e63bjnM{vfrkz}kc&K%`nbb8v~3F8)uAbdG1v0!xEn8Y6iHy)KEB|57xS@n%M{1NAadR!T^0M2uOE&l^!6KY#2TZUsE%)GN|fPp5{OEVLp*<idk5n^1l1B5+!i&X3PounG$x4DXSG#Pb5Cuh3aA!$+reB5<`Cv#+evbBhZ8a&RY^^?4FyIBattZHd2z{+3DuYwgiL)@T1t-7qx3(hF5UHTH;dE}i0Tq9RNDrT1JYKK(8-uNbHiRc^;hhs9$fae+BK9<`LGU(J{#wTO?c4Kj<5%k<nI8u1mjG6j>0d57bkD$Np-E&VfA4Lp^gxgSyeDBRV`*k#oI4@5EU!AHLD_q7rRvCUDE$=t2$c&oDHN&F$>CHzl5B9+ep7LK*Wg{!VM+N)gxw?5-26%>$TqWfH`83a5Qs!y;?{hBEaVoLpy+PT@*Lpy||P;2d>;F&Tsh5LdMCaHzbH)EH!5@<QkdjFCqq`Fe3$Bs1^5t#6paNqa}&pN4R1WmQGLVY<%2L2WSF7(&tE$gWFVr*66LaSo6MBH3a&A)9<nC;(*S=v|kgWPECUxO9>EaOT!MhKV9jb1AE~ygS7_-lnP!Bkd$t*7S);ba~?MZMwcdLyl%>lTfzhyrAHWzkt_nWq>MvDf0T7dJ$d82FP@sRJ?s85)qWuT8W_mbu!EuIOu6OoSDS2n2F5aUVxVK=qYM|Fg6>W`IGUHa4|RL2(jf*yQa-H}3SNOzJ5AaFg_s^$g!&cXPiGARs`Shk8Hio?8^(7z<;Rdh7(w<t!{ZI`9OxvJ3b8XVU1QxaJs|siFP=^FKa0E&uE+nEF_i_6AarNn7aof5y`bpuKyFMQk2}ta-K(SxfX<&u+(AZM2|Go67{oe41{J`Pz;mlR73_yyXs8_u`63>D$7Z2Cb)YQ1`(|*2-rEQ$dk1s1mH4J^_sC-a?OSa&>EoVtRc&ZkiQiL>8ALD_)nAzUsYFEiapOj~79B#9L`R9p{L9zB^{f7ey6H%$%-otBNTQNAxaNnKJ~YBJ^d;%JsI}Hhyt^S_B~gTrU*GWt!klJ&xy4QvT4|+KgoNO7O}C+)L+K_`dAkB@#ae->VUXXWwj)6X@?-beccf|si&ch2eXa@P*$KhS3jB%q*BhikAZxQe&Cp+`xWog<-cB_FV&S?^brmlfcu)!a`9ZDMTSb39ffFPO2yR6;uA6FeXYi^yo_Wtd;G5Uzxy8=cv?-|}7{hv*k#SnLQ7S>20at*C@b+Eb?3U%QCE`!~Ouzb$BpgWilH~l<1B6>;+0?QALCyCg_PE*~NXwq466xUjk?#Gr=7j(0W&sCdEl8eNG@MRG@I;DS@YPN2#0yEjTa0Bes-(*3#Dj-=6isB(1zm-spsNEW2<X<b|0=%L3wC5JuPKZK$K-}>^Pn(nm4*5e<?^~e{@%I}m|5smP42ohv6^_N)NWli>~Ibd9apLwFz*HwU7iw~M%_7zs93Ybh#^SNJAG2;boIWXg;CxMNr3mt#&3nqBDtRQSA(V}HJC{iLq&{(DycqInL5xenQ3|y_9;-O@LKP};Zw-v2&x&_rHE(R_S!Z^hYZBCU9B}hM!ax<z5_V$=EPt8ChXAa7u7Eq#1ZThqKMJ3W44aKn?Y^MdoRcwYrL!O7+fZUaiQ?YT)S}cIR#M5=s@81!23N16i~g#W)5IsUKBnm(8qy0)&Xf~d<hpq)|A?{#`qYe%s&y<D9Q;k{sZnpi%5kIa=I*}l02L!b@40y6YEm|QLlm^)#mpJFu23DN)1k@1*#*4MWP3P<I+Z#Dp1pT&i62HZAuNNtPO32Te<`W+vZiGT|-)yUck;@GfCiL7$TG&@h}bYoQ2^wmY%@4@W*(<WOEqRxWU^e2pOsNGI8P=BpJ#cV1_qL^4Dk(BVe{@S}Nx{`{$E-vm2A22H=I|#|*(0ucSuc_o46A5Qce}oVFS9jbnt8nDH@^JT;?WZ65qs<HTGzCC!1tAbF6bU$3V*=C8-eBc(}0K*~y9H(r9RjphV*TQ0}(TI@iK#|!@T|KN)>^>9|kC@UTon1UT&`c}?&*=N$j#1}hadC~Xb1*mn>RLaC$*icLl5){!E$OUc6LWLR1hAoXZrKZ}^>Jewlot#+x2UtW8yJS+H7H#nr>5at4&1^EAG5Xnm8&L=%MU-O)nbx~55(5<8N5I%x=^+WbL3=yh!eZI>`QWmd;!jJ~uTB{o{<RO|JPeJ@!=xWoD-EK_4B84?448=SN;=9h7i6$2h24t-<4d$j#X^P0Omv!xi(q!4(eLZD$`1nNMr-J6+W-YZ%N2v@JWii{@=l0HCTICqMn<2;FJNrp1-OgBB^;ACnI@Gar%uc`BchSuK?`P@D66#uYt0o0x-+cBUII87&BGl)O937htRQrF&7o|?NgM*7#v$c4$j+?VqDx}Slzr8mH&$mfLKvk~uoBCk-2tUP@gCEtA7FRf;0Nt0F3anu1T7EgbLeOJ_qUOyvj~e)5@+VYSt;jvN}?CY&d-p!CFo%{)O@ERZLsrT2@`KBNl851z2<18@DmRa-J$s;>P#3Aw<8dOreo#k++4{>>UG5rP&yPSaNC<`-ce!$BQQ28|3B*FEk^hvc_X1fdi+b*pMua(?)Njyl3Tq7aG^EYUT0^Mm~N4*xPos5S{2smBSZkCY%g9Ryb~1Zu|_p}mLhCIY}NjCtGW;k>Iyj~m6~r1z+hSk_~Z@s5-MK}qM3lT{XkeH*$s*9EQrqpPp>gHircgA97$;-dbb|Vot1$rpRNjC8H?>p8jCTAIIgD^NXS~CVQnKT19uYxvYoAs3+eBLa;<c?3DM07@Kc|FMytw_6t$0g6j<Dl<wJ^~<})t+sH0xKgxNnVbwrsd><!>Y;{eUX0ai;;5vw^xIDm30oX};`EL6o7P-h32z7(R~1iXp+odO5Ud~j$Bsy1w$m~h?QHLv;4s=P3iX((pt{3Op=)s$Dl@RLK1NX4jxVxP82ARR}7rx@5092i`+<Z9$c1@iyqlwaWsVcnt_g_$9sEA|>?%U^rzZ+{Qv#X5>+rKI%OTrk*_0k^y-(WHV#K0`#?!tj(&7L%;0Gt}nwmRtxQ-s`0<?fa)}22cbD8tbQ|C#7>Bc|GqbDnnt3y5ZW9b=taIuyHbUr*y};56sEh^JEJZqQ)1sZK#tCe0{|3O|wM=d0!&!8@n!t@@%5!^3BGIyRj|86j5jBJA0S5(AtMQ9ls-ZyaIe-Kw(ATsbzTdAECl0V0Km}mytR!0R|t9Gqdu2>hCN0D}(W0)KZ{I|7Ho4JOM1ERDSl{oqB=1$zjm_46CmKBoj$;`AIMuqVLvt18A8`u$>_Vi+3!x3_>aw4KrNl79SS=LqL@TKIP9wFi*|PaFFK+LNd?uq_(@Hsd3R8ZZ<7Nka_?u66FRM8B~>~_H69~>MVMRR(xA%8OQ1$%TsJ!Z<hP?!-|5ox4KQFmr*$PRqEK{uy}Dsk>k2=anqLi^ax<!9Eflh4|DlonA<Y*NE}AvS7D|#N3!B#Mb}A_iVM18>*=A#fGr0X94T`Y86K}-Y8bRL5F00ieeWY$z=w!{*|!~2_ES{y6_L&=PKjJbWV5XoepqV53$Hz@*9H1fwtdF_hEy*M-Zh7j{X=@BR`p^H5Xs2)-)PWxn+2%LOd+h&b$rj^-~h2SiZM(IF-Y}4Z)phyjkHohAtql%DDdljFQbaVa!Li@u(bSBpuC|&y}2186?~wsEiVLfdKeRg4m_HC%+R%JF$U^-ElX93yZ|fRYrt=aD!9Ech6u3hg=M0`*2rnaO$~r*{cwuf1siFVXJq(BaubgW(xFF}DoB^mHlg>*K)YY=H=phXuv&^(OmU6tIH0}y$-|P^B{tjA+y_J$(7axx_krK=q)l}gkhPD$b`0EoFi&8!&f{GG5FRv7{W|%CXSi_CvJmfu3UO(rGC!P4RM0dU9Z2F0zl3e4Pg=A=ff`bkF$>hr;(Q$s86CjKYKEd(d&bKRlrc2iU_<mF^8IMM276meFd5;8am-{9Q?Y;sy_{puA&N-0I7rhY#4*f0xN`4?%gS+yrb1PJPjXc%)c0#3i-rwmO?UtkjgMHTYE1)<E*9zc+)diKqJHB4|C=_z?KKWDP`(jsxqnc?B1C?QH6Oz`MBM>XP`VKBaar$UDF&r)Xc?vmet>?#CR|<#h$Wzd%1YsC(*|E1(yg(j0HY>ct;g=ch`~+qYR>)<rR%0u?7c8GGZKC|pXjI21gMJH;x4>1oY{Cpm7!RRkeRlx&m-9U##h0NZ&?ZsJ1DgVRzZF@WDhm%ewP^E4dyXil+D*62PANAO{=08muAZ=gWl+0q2p9|QX74ehRpdIGnx~s@24s(OPECQrR?&6Kr%s>Em9E-z5X&OAdnrPJDk^3+NDhn8>vRcnt;@dV64HWjUl4a7`Kd^+FgZ3!mOmIwx_?JxlHPCI_4q}z}v%<m$r@a;>30O>0Ld*rDt|8A$7eMocqNioI9`>jCGz$Po$a2B;`zYcqjOVG6I*N71mP+znN)CNqF~_cR&*Bi8*6l8v&A%o{r-mCn4x*^~`RA`=&>_YEOVPw8oljTIJ+Fq+?nftthKxzY-yK-dqn@2LDmu`ln416=W`ZTAK4p^4j)iDhgKWQ_iJnuA|hZd!-=ya{_b!uS^EcUWif`E}3n@vzi@N0F1d6CheEbFgdCpYL~%8^3PLn_&K2D3-A#qbNQ;BK*C4Z8Uw@$XhTDr7mJfDfRY76h*J`ZDsm3G<1e}_Xt@f8H%k_Of)0EL1R~ZUo_mc)KB&+^?l+x|P5PeSQ^4`*e;03}k9s|f91ko~HvtZf;7D~eF9hC#^i%xp^n@0yk1Z@V16H~s-t-khB0sn-;J4%w?Ga`6)sKZObZh`ylo1!vDWI0HfZ*6}W*zI25|7xhqM-XF!h8TLph`UDQTXcS3}j>hhAJexIy3>p15S=3sp>x2@hA`~@<Eh%;=YU!DW2t4@cK!pW6k453yxdA3`e*fJX*YTo5vZ$^)!An(A@P*pnrD(#V$G4e-ZsWI&4oC6Ub}1faQW_Wy#k1<z(1gHI}SE3?_q_b|AY1Kf>!4!?r{WEt%|unKD>Zb68`aMxTj{9v$v)ewlTig?(G&_KxEOxcsQkCf0WHvc#W5DW4&(un3COE#>x?5^Wyjt+F1c!n=E;xC^Uasdkh8Qnd3NkIVdQ@6bRwF8b}B%b#ws_yX-rZ!of7PY<&MgUDw$6dn~~>={6Wd}c>g=`D>@$NAW}eCA?6aqV^LwcrQ}Ho8EX{QK!@2Hr)>NB&VyK40piO8g)S2z&dD9C5a%CE_&^Wl^G<3G>2wBe8*I>+B4|q7%s=DOX#hb5Eo_xU^0Rf!sXbqwe&f&d55orko)U8nJl21LLlQ_%Q7Knob-OgAf1k+K0r$G;|3fjaZYo$V62L{PDSX$^*+*yk^Fea2j=MWrGOA^nyob6j#XU!laTnLeCHkUh=Al)lykt4gu~`XR&BMDWn@{|C})ou|?W6h5ES;WIvS$Nwg*OqaBF^T$*=vamJ|5#4fRRP@agP*AY-*GgUKJg%xHY-RnWW&-M!=NRgL;|8#iKdFwF(JykVq!bT=BhJ!%shgSR8tB=r4YuLl>zBSU=jvE*2cW~5Z%$e0d1fXau!~+j4+&g^L%4|>3qA0-fx2e2il1QWZTLT)OC}Sr`bU8c34c%ww9YC2t$4*=AsEw4@<<wR?d55CU+g*6tQ~`$FZ_}4IqJZOpwpS+V+|1}orPPUb0)Ieh6osGRV8_crsz=cp4pBh3Eu;%BLU#-&@gSMgX$^8jKnX8AG|yFJ89dlcA4vd@P9IdjYp4~O;+$=}4+hS4>Z~p#hDmo;opO(ZBzaw{XF(2%(2sK0L;GiWQ-jw%TBH0XHy6Y61n1=Hj=o9f^n?J^T7npp7)a{I2)@c~fnR-sV*z;mXD0!gAh{|04$DmEXi^aT0`CCF<bSOoP=&~NSBo8Rt4oRe4np7k`+^J16C$n?2l0VBK>n^OmaVFwsXENig&Bf5a0JYSSshe8Yr+{65`BtzVb`Fnt!c`DI^=y`FwB`w17)iA+*ZefnvxmpP&Dl8?Zt&Igh=bFNfPd5FHnO`{Rh+sH89m1!3%+aoc%uKf<P#GbBsQ3LAq%442>q{0{^)R*O>s(Q+GH{!jvs}y?tUFo<N;;HQgOGx9ZtHj%jn9p9s_8Sol!NF}@9mmCw_XdxOkv8lq%KkB*dsOjj*4a!k&Jnv<4j`gidOJwGe&xdQjF!6X#$@k-)3p=v__I<Xy3x7FE)pV8iAuAUBcuBzRhyCtQT=fH4O_=*Nw7HuX!5lhaAQ?zgJ!Flo?uWSkk((}dW+vW{B`z&Yfowz%gcLs-7HacYDmpcR5;BuSy6~zr`+T@fY@qTdXiOp=5f^W--;YsXRUpg3V!Ccwv9O};!)(^=Mgz@T2_MR<N*5g;u;Y2#2Ez6L?HN#dEwv4M?9MK`Rx21t2qXtCy)bO<mead#H@&RsH62WCMNFf6BmT=ulV*~+u;l&0H8BN=?$Ic#j{H*VpoMlw)(2I1(%!t{3h(GJjOoRu*N2@5<ZoTb=e%n51Ld!RbYC4X+O;?E@L+(UC?yr#Jdw?<IG#+E`+91v~Fvuc|nh4wdaYpSDEiSHbzxvt|65CDL=7>DlQUkk<97Al1#hp8jAgFg}f#jl{n7~Cg9mZPQWK6ihDW^;+)cGM>kBR)`wL6-sw!{jT3(}=+mFeetZ1{85jMMu-R^#A@^ZGJnNW>;?R<>Xj>8>gYY$!~sRD`D59aB!>ON>988f|kv!0a&Eox1p)f_G4rs{WKiF&z6~!rCp93SjU-mp}uJ;Yf#!-ZMbQNzkSN_dk`lXbo?_=?+Z`99H8&sVIlVtPZyZT0n>tACgQiakpz3McDtc1fB5JJ}U&xwpPf9w=qjlQL`GV3mXotWM40}YR?|%gJu(?ilfX4-f}!Xc4Zo*Oc^Akbc)BM%OLg4O|GMZdQAF=nmx`WlZmK4;w$X9u8fD)*Om$A^bDxRWg^pJkHvdgp+vqo?fUEu25{->kKiKAM$SCqFq;v{BOOL3Pp{}Asf#*#rtnYHH^>#v+Rj|Z6BF#WaFkW7xTv2IcN%%z9syxuJvu-RNmp^8+j^@~W!zz@X<J=$B`H5TWGI!$!F`-2Ak$IzCdBOsfecE;<iTrJ?|_yTS`f3Vi{3S9kICc1)=(Pn$gbY|)_({AnUIQwBwjxqLavD%bf}U6(#O?#1N^Z_yMEst%IbFum04ABcyB7zS|m&1s$|JOBeW@WbDAb|3wqG>ZkB4kI8edXGBT~XKDPp4f$=5Q!G2ImJ@YP{^}cExC>1?WpS4Vz-I3|%zwDzx=c>;WyA(NdolU1Z&7<46HO-7-H-r~2btzl@`WP%ktIZr*zQV*;?7nRK5rJs2Tr@n?dgOp+(@dZ^Ftqfr9iuaw&s+rZo0QG4P08S0Gi9V;s-8(}7H5uN<SSqPsc<uInzhIZPDKTN{z<!ZkeDWw#^TC!`k}?1sgl653Xm=U#5f$2g%bl-Qkb2bMl<)EhbG-)M*Y9~z4(;k9Bax1Yo3sJXs@)?EeGpp+%{d=Ps}{R;qhqw>sYuO5SO;RN-50=9*h$~%t;FS1#T61r`M&@_pc$pVi-k$aps2YPt6T8YCZ7~m1woZDLX#W3b6(d#iCwz51_Ul$nG8*o8@kVpFwruvB-(eWi_k`{pZ6+;K~N1IAXW~ED2vWFw=;;vSBrX!$Kpf&&U-W1&&%uG?0+wgL8jMMFx#*{8H6K-n-Df&}s{(p(|l^nf6Me%S0UF<~*qOjkMA)lPInjyry)A72LHaF`;nTy|rZ8FA{OE$&TTbgZdsx7z9i-fmo&!rz7*$M(Xr%I#f9${twHI9kLqsGBEq|{Kj_s=Fg-At<E2J{LN9~`T5-qZ5pU@D>S!CXgZl#n>3omb_;UHfE$t+1d+eLLtA3Yd-(TjN)JN_3v=xJrfuk4(!36%<z%>0StB*kzYLIF0|Js+le`Y}5z%?hKXI?eRkIs4rj-@@lV53`v+<Xil!OrF_;l(nNM#M~C4I`1Qzykj$YWwOb_{G1QNje6V?@^_UQG!IkP$D!!^&a+aM^YDwmQHP0PIhyK10)6PK5OjHKeDoVbf4BEOIy_6G)|VIa8HT=@;-<dVV$cLz113xN#Lr(3<a*fMxTQJ)F?uSd@@X0N1Yhd5D6%yN+Yp5EKFN!G4W+`cp$P{L)lmD&Juq5G#gqFSuV2-e%dQPRc*kL6#{~yja9i>Vp6&gxmin%(&u_Gt8N;N2)x8o}?pW?+PCuZ1S#nT=Xw`NL~D^5f(urRw-kXLC(&pT~$Jx`a4POqlC5X$g8a<zry=xoi#Z?dwGD(c^)fM4ng^Ii8nmhGU|1JGr0dFfbB_XbGWF>Qo2o|!3cnjV$i0y*4sNDELX~jO>%SJi{5g*(%%R210F889Kp#YBq(R`63;je;kIbSg;MtRiw*$M=C8wy51lYlUO8O#Cb$hg7~=Ik9v?fFSlEQ{WF$6HGW{FX00v$+U8?Wxh7|V7#Ag&ybCVycNh=Ucs(nn!8I;XUIxeANXp3*F3;E$BB{O%E5%*r;cW!_ulyqpO)6+9_rl8GjWCKR_<akfgn4{?{>X+H$Xl8stciv2DWC6zUx!+3yaejQ|uLk#i=x;5R<`OHGS06ScZ5fko@h=Zdc8Q@bBIKYUwnl*PkB*oCfsm$c3`UD9SK4^CU}zDFvAJ6VWn?JpC;gMawRBTiEkdU<l=JjdMf!G7mgC$d8^D8V(pB&2%Od!$uP~>qw4?M>+?4u28@1827W$7@_u}MYosqlC;s7x;=0h{jKIRVp4-7j4>i^s<F~E$d<^h1Vc7ftMzH4uQ`kD`_M;8&BCc4%Eo{Q;BmJ~@+5}PUY_%RYiQ4}{61t84=!~&ZFw_z4DjPvVID9!})JEMSGz<l#Hr1U&)#mDF(y#wZ8a+sV=Z4Q?Ud@LigjP+v+laodcj>Wf_-fCQMg^b@n@{!(D>FNuQu^OR<jTc46h|RZd#pA})BAgStt1nX2E2@exa$v?<Ld-pV)N?z!yIbB@qY8t$M35vd>u*IzwSMZL2@EqJH`Z{H2BqO@qw%0P&%2$^u1lZ9UVHZ?_(!9Pk{sUiJXAbS19$8gF@yPQ%(ge_zplg60s!t>gqWk{I8J=@+0}eLD*sK6j0PtG=Q?*%K^=o!4;VxSbAh!F9D-L0Az1tPb<x|Ezz{T`-pmv#Sbm(SsLb;##cwMDTX3EW1j9Pyt1)U=Uvo*BhjrYv+eXh|3=KE3RPg>TW5&4MI<Sk^;eq0zPTX6CoczcZ5WEEOC+b0cZlPE>)#gTZQMn6oD2jp`P%S#2iwMLl!Vqv#alb<qr6l&GXEF>`tPKUG0zKHmUBKZBUmQ26YiyA%jYcA6!=La*e7V)-(uyfd;ZEo=)|V&=mf)@`h+2)}1$!`&<vAE0$6(k2ajyc*Wm3RkXn<%IGNUomrqrSJ+b(4Uu?erl^O&GP$=0VvqLDOvhzgj?dKmM5%eC~J<GSYHhr?a2gkekaCJY8xRaM21f?%UP1%0DA1$hJNhVzyCs$$=mQ|`Y}4iMxC7YH&2HuxLPt1lvVLiN@(2p=d2;kpm-a=Aba!;0Z;?OGG9#+W(DA_779&P8L_7?C$&*j%<$4FYjtjAzh-7=)&U5{ghRhd$VKF!yo&ItJzu5z!p+Oq_ydu`I^3WOA8!lDO2wW`a2avd<SiA7V88^XHer=kHuppY$-QEq5&u?%qjeQo!__n<@nsei)-Y<Nw2AovULpVaiP)$K<IPd>-^7nrm#lnW5p{>G6=fzW2U$`x0jOl$|LU1{3eH2;+kK+wzD)u{apiAc?AvIT1K^oCL=XTX@`%Hxd@?JvkFL?Iq=72>}wWgezfp3e)PoRbPrttg+iPPBUkvQmIg-@{IzyrjT2=u>%NS#*xfpZbX_l5uToYt}hJV`}50{d@_+93pRmxkR}x(io|_5_w@_+<u#t5;7x@IN6~0(94>-ssvJ{p(nnWg-G8+)Ut(@XNdmPR77C-V3ahb?m_}0}LJ^7FipVDNL?RLAS0vd`m@5i}G4~cwFmHEEGKS6++OWzHl6V;9VY4PQrjBPjoW)Tn&$&X$+|>?K6z~^|1x4yuV~@fl@C1|o9^_WnnczFY4y!82x|BqMVP|^YX<wTf?`6jsZeiQr7$TcU#OZ|vUeLN8IlDL};d9I!=;@d8;IQWhg22NV^ypNN?a@n4SBJ80hmoC9wIcWTqB}+F^`-y#oaDF)ofsdD*w2pM9rJ&E&o^gMT4`QKfGVkEpN32V_1GhH7xh2RWlbA)1TnWD>UH{TD5aOvpY#rPWFk!8Eoi<LXN{y&#~72`{#aWs)&;~IR}Ry`YE(E5vx}iv{h=?KZFV~G$rvU3-k4vrMup;ovqpXzF<B$#D0Hhu6dI1zC%t_+hYL+`{Ja%Y#ZSoLxXyh3E-|=nUF+S3b<x|T5tOg42wNm!Y|19N5QZPIr+Oj|TMM=-?%_PguLz~T>H3W>J&)(%5Hu3*b+3$>X=?A%v|7@dB2_$|42-DQqlnd@LgVMd#hEAu6rhj5q`OQ8y3bW&QcG{%7?Y4hclF4^;*%IpDZa*IjYeD0y|k)P9lJ*5XjmGIwbdqU7KR)S$Cg`3c1XR+JO^cBrckcKp-?Ck$CU%+FdxLI$|2GwXtp)tgO{NpzL%2y!?>;*#qM%U^6sr3Aga<J6Aoj>AP!<d^Wov40}-4%w#+<i!%8zQJNAqd!l#VS8wefyQ*NS!E><Zeg!cV&cqfgG&-!>_VIe{|10Vq9taHZxZaCYY=j?SuqlG`OOZi}|?;qd$#-(IPYn{}krT*|`rR?ynw}cd?Lba6T+sYEop8j$E{P?y#$~vcY2&ea~^gZMDn<K1U*<r_qP3NT2){k+@_#S;i{LA<>N_P7%XRIG<?CG`IZu<0_S_;BK>Az1YpNw#}l~hij-Bf;z(bgF!S6i)wa5{|*BV_1tHvQPov`QNPW1ZB$qjlQ$V^`=8TP3@7>#sr!tMoTvdvx|lDXr|3!lvLTX{8W4oRWUEU?}d_82?2$=R>E^*ZvbMPKD>qoRGlg;m;bO!w04P`kXg4UdWX^3m91V@-3|Kp@sILlgb$({D#%(r68tz`8v(w#hs`yix(I#FkW~QY+^Y;G?h!iK%e5m;em^}BBvz`yYQPB4Hw=D=sk8N6PZfW(348_IX71lG!a03r8BEkC~VR|G*1HvGdmL#8ckI-<|qY}b|>0&CzUm}uT^<IH{V<F>q;ER7GpA!BFB07$oeD!ob_H&T2)n)#;C9Mqp$l^cp-Q07Bf%O+okG*p!lBs*N2=#)G;P+N04>QnEHHjHLGyN@x$<)e_aOstaVPujX~`&2{ax3E0LU3wYC3PtK)Qu!jwsIT&J&7Rh<CiGQ?ptN%)rIxY5Dj+@~Gz#`!5BAu(mxM}DHSp|}z}U5RcRIk1M%ab~`Vr|t>U6ul{D91iJ==uyUD{+v;X%_l9#c`6~xX>46?7H5AG^T*TlR5)?tYkb~_zNt7m)?i-XtV1A<Z0B#aHuOb|zaTot?-1RNO?)T<0;wb`qIw=0#Sf4R6&wf2weW0hHb$pp%Qe#YydCJ&nJ{(cU0Ea-=Fa58JefGwWI}P6(~ffhN8kY701YVUsenBV#SL5r4nP0`gD7c~4;(abz<>dS1x%p<q!nhS0UDsBbZj|oA9^HN9+Y1Ft$#cjgP1`bn$T(lREAH+zLAU=GpEK$|4IA*aXzR)mp8s&(DxkAknZ4IZ2|e$=B(3BEQi5bFb7#rgNPt5K^}vl;Ytv>F6253>{e7%T({bFETa*EZ#k{+R$K#|Zm=K#zinkKx5B{y83t{**P(_Q(7)v@XmXIGPIRa`Zm{?++fcl|w=qd36HtBApQEcWraOjY548(1N3%(VTc0)y!@n^oa~=5dc;Ip!26zNA@G1>tzgL+!8jrc)G%^-zeVl<H6kl66Gd)-G;5qQzisUUcAg};~>~J_72nfR0{E^QAF&83!zVzxdJ{B$H`Z!j2C}VY=P}+CoJIIINYmowVo>^hX2gVVsBCoU$g3vzu6np`47nj@OlHOxzkjO+gb0_eI8NXQNe)$si#?xjqA5zGX(r00XP2JA6@J0LYaJsawQaRs*?;ZA(&(?;~e@YrZLVmRG5wL)P+t0%o8fM<~)0XGq_j}tK;iPW4yT+C>zMV8u_84ik)xADjX=%rg^?-M2o5pCl(h2FD?zX`J4Q#0VXr+9wJT3J(TgsmFBSR`@$BvLLh|s{n;dlr<Xi7(5A}AQJrIYmCNAn^qK)m-b8ZPcAP?$`J)h)aT7u^1={vWBGZ5N1+9|RC88U}bn!HpYbm^~^9I6!0=8V~@$;b4y77#|f-fMtM*!3E=N?!6L^dmSJQ2w+0uLFG|Bn79kJs5lI98${%nq2Y36G1=d0T-_9ES=j<Xfd}?2Zwv|;7_8D~X>eC%Wq(WU&qsE>Ja^7__>l*E_ztD4y?J<FtWQdY&})V4-WLI-38=)E>9rC800aOeqd)*49ukfO@_;xX2x64855yq|)5?#;NQAYJNJWGU%V1-a0YwA^1_l5G06@~!z~;ZAx?m+Di1pOLwrgQ^r5uQ7l9lPuQIvnDd-uMd-ltr_8u@<+IbE#Hb~$ok_UYOB@d`0e0hPvWf5OT&|1WQN@;})~XbNitEF6qGeDGNQ%zI#(tX}ffM_NyesR<$P^tws|vfS~_B`*%HT){l`&WQ)kCK8%<|KJf8sqSLj%5s<SG)7(v4;w&Ts>J5Jhw2Gs#QJ-}chvNM5h4N&QDJ2Kep+}b30y?|%_RgAR<yR41(tard&rNl?g4hZa2>FAn*xR3C2C-lX|R4-J_{#mV?h9e1{p{(B!s`Y`joAaSm#q2O)AKrOy|mL__m5;78}#unF1P#3Yl}2$;`rZFJw*5hilbj!BqzRQXspd?zi+$U?pwVz1UD);Y@?Q3xn!hoip^p2@oz9%&t2#b*|GYMx@Slb(z66pnM(pt6^^!__7y~i{!Q$z_Jp_%W@D0Azv;=x)0dd7lKpx4C4tQv7xGf&x76I%s%kbm+MJ2GmOFY`*-@{<T#dvnbbfuF&CUW!d~`I9JvN!88!?l=1~Zfz4!;CBYa4ety>g?vu6Hc7w}Uc8EiB=gKai3*vtfZtptC-3sn6}FojK`!nAHuF2WR7^j|__-jzp+igD?C>GmX-$BFqbQPhxP(g<$YdTMvC=x8fM(a%H0e+LjJ5;k)ZD^RtgJ~vuP1-pr<d^P>tkiko<wV0XVw&l`qgI)ru*6zdo39oR-W-_71BdSj6;<?%?)!u>00=MHAw|*yt2X#tV1pT)s*fMvYZS^?+F+bZS^ZSrK3O&QF`wF^fgRvt79H`smlslGp_1}RHWLmtpc@Wl^dTsz<GdNJ?yK?K#_dfE;XPkkQH>sKd&JC5u=W3nUE%vvDZAFbE_$@$a{?}BQKdgb(V3Z;jaW&{!pE+;;G0Tb%ix^Z|TOLLVvX!3A@fv?Vo~5Ey(mWF6M9*T>EEb!mDePO(N-iWRoQ^ZtI%He^1U<~!9NhRVL8rqJm(kKS98sz}hsI>GUujs7V={WJ%5mGQ(WE!JMWBwIxx_MfF+kkAb_#CM0I8;toKs@9w>+d+>UPAjrA2~CrU)yry?J)*8>7`Yiniokr2KN!IhQf4v=;DB>+GVdP(3i07lszl2y5mkDQ~ziNzoDVHJDLN{}Vnc1ZlR6D3Sz}c#V(#cDwT?(r)@jq;W`qXN?<4eRXT?V!nsNan6bie@$~|Ng`y2Bp?yWTwa@X-;kR-FFtk;L?HgVJrL_Zqcux23GmLP)tBT<r2;R4no?|`8eAWMYuF+wX=gB@H}&d2!FWNxkAlUZwnHTiuU<z?39C&ZGA*BnbLK=?ci23L-W}SU(F<5mRaO7^`+Zes$if}Ej^h$z)xpCrL_w0jjRDFQ<`58nG>F@-wD#Fk;1WfLDD;%v5&+tyi>Vlfr2Or4h@Kq6H-l-qzz|1@G=0p%aWEcGB%svb$m0t0h&NaB8+aSC1Fxbu6fM#GqPI`QJv>QCe17^Skdy}3!mx0RV+#Pcz&xvD4+V;NW9<}ptj^1Y8lv{ck39s0a#!s`_y#I%5JA!<ikv_&+&Kl6!tu;zK+oQQ(5;y?VCMg>V0~v6;MUX@&qI=ld_ZGP>XOEMA%<QE?PpNAj?QM)Y#AB7|K)y7>B-QwleIt!o)m~`n9@k1X(g8OdhSeWoyq+XP|m41LJDH62<U&5seX_AT;M2saKsesr-~$cIjpzE9DsWb7Y*!+F#|StzSUsp!1vN;IKDG;QhYlH*HZ@^LF|J(IxAt&RXQy=OTED)rO@6%Gb;C+g;Nq=!9{pE94q2G<fRELyf#BM5=G-_mlmPIaeMtC&Fs8)642h|XhdI5u<BZoI<M;#fHDB-Pbi7p|0ERMJ%U~G#1vzR5~+4)N#ej4f}vjAEVr?XhPu}tyh;BU8hn`Asw`%GO~~qU43*}y@~1~<L_Qx7tvL^|6cM9+o4<n-Qg_M6poop+1Z~-8`m{Z=a9b+4pw@g){>Pw?!lQrh&h;>v96Y*9-pP4?Q-R1=+G%3|*6?CXkP{^-i=_!_axdb0-{7ikt&qCdda@887y0se)J9#_VSZz#!VKv66kx+oTi}>&uV76`7Wn3P2cs6guwn+6xSX`&Sj(xuljlyuR)GSzc?YN?m9G(&ljwnZgv^fmLr@8LlIk3&v!P>jFT^=IY{Vu)h-5^U{8NG?BykByXZ=LD*ibWIh6DrzaTn85_K^LcT!L-j`TbmSmEWpF0+RTUJ(nYqIcor&FEkegKM6=U&VE#{>Etf4H=~$hauP69XxPWnchc<*o6!0*2P1&s8^B~)ty4bdPlA2?9wWG$O$h5oyIWT6uP5-r85R9-&Mhj;vlAh8S_={Lh^ffTr7OsaZE@gOL#L_d<jrxVwRIehXge(|`5aZsk@axaH51hwpN%VB;?CR8q9i(`iOaLVok~W?+)Hr7r?YHF@OrwH1W5p^wqsKb9RP7#bV#~5MYJoA31Dax!s6HJ*o0!HeNVV@;3%f(hzsjJQ<%cTly2Qp*FS&Twz-1P=B~$@5bO5Fqf*+B9;w-=vo^>ig>i}o_&G2WxRRju)<3@?A2Q4m2O|oO$2_W8D={_nAhBxYkzpaMj{L=gn_+0T6dmzUl-?T&h+F5}gHoaI?YapI4{l=ogzEsAbkz|_*p$6+0Gb_3g*#*0t+#SpWa<i7+e$HQ_}Y+J6OsQK=yIaJnYr%X*gMv3P2#ea1h~?%_#ThvmR1SJ*MnsXLWp!NGg!-&G^A>wbqTN<xT&#Vfbc1UScPL@bDp*z;As_Thyh(KtRv8c;nkLwyW=L}f%B98oV_ZRBn~t~w=*%c=w7pKG1QVR?I;<3AdR}c&dq8H)Yhp4r{VIX?bks{>68`%^YC`~CrMkCjA7bd1m+EDv~JIfd$x&bXKi&Bl~`8hTt<@|@SG+}>x^;bVPUFeqhLc9SB8^dK{j;U2}pYM1$U6EAzF0`3b!2cQuT5m4UD^>xSW=JA&M;F*CAD!B=lhx@R3HVla=Xfucx81**IsfJ63b)pJgQn-(%j8$A-fcpV@9T99usvjiir{^x~+8W!wobN!J4XplXC(tAto5mgFY^2#EFGR6u7G?h{GI8nz0HWzTIw?NR0E4CHVuZIxw6JkrfF#ViUt`ThFxcCv^-<4vmUx!_nC=6qn%9Gm7)ortO+kYz*~(}-k328F+j;0M|pgX@NC3d7=B%Mmy&x`uRS-Q)8c<W=Vsjq2{Mln0xq78x<UHvFE^@8<zSd5&ruoh3-#;S4PPG$5m%u(3o78!j=wH=OvAje^>Q5Ck{Bi>*e8PR;6><0~4Q{1S^hQkT5I?S#cyU;A*iJR#1_^Qx@&&3G35vAPe0iZhdLerWd?b*ch~ril3lJAO(LHHa6$$?h?EJu@QVaNA}{8M#hu2xIAxk1kE=aw(IgD-8jmP2fqSrK(Kf+s-ba){Y3wRgD1$Jk(M-p%PL(S3;PG1YZ%;*)J1%)}pOlx~p@Nu+1T?hy)mwlU0o2df634HI_P5^7pLgIYmx8*^eqmLiahtkPR-vjfpOl=(1opx`I$y*sh76SWt_?;Nao+DM*x;(faaxU%SRXrhCOc^6Uc}%s+zU;(10h!9cnCuxQGcjluS%L)R-KzIax7$|mt>I)XNZ?IFAlrMG!@YmDaYTm$gpMOJx&*Dk)zm$_&1%jk1t;h;~I{@$w5sZG^gzyVGnpp9T#(fxpw6gY8V=Z?&6FES}7h_Qcj6~OR4MdZnij<(085I)M7!T2R-tAu_=vXsz3FU@I~UxJ>XA>CJl8#p{(<<0Zl2Mf(7zknw*%Icoz_);t3%yMu(<$eWL2?5z;3_sx;*l^q@F$t~bYF}6w{fh!)x^2=X-!8lC9qbPf4bcq4-n3Ci=H$9G)?Q*P;VMK&E<TAR{oS*=I$a@HK$V<$yb?iYY*D~lF!8pmy58{|f|=@q>Yz!;)P({DtokB#pK8m`CndVo;fgS_txwjBeavD7OU=2k1cZpounx~yO;jb=Fvlyr%Tdkz@#I80A~?_x1Ow-Odk(9$4Bm+lG=xYfOxT?|d@AYhsKB~myX_Qd8%!D#g407-#q_5N@#K8Jbu=B`{nws6`0gh|A0gGM$hvvx?y-}Hhh;~giUcvtE_oxzOb8?(Snx~sOyoq+TFm9mQ1hrDCNWidRY*bUVK^b%c-s{LtvxCTgS=rHCNL%pVMmgw1#^_!s?uLwm0ht-pYDK#Yb}JGJ=FNzHFy0eR<PyA<ohk`n8ZJ>F)H1$O%nCdLB^lPTM!b{Rg#f9R2bNA+YR~xmXyuVW}{FL%&{=j^OU+H%N?8mb<_Y`Y#kmWbHRs#X)gexY;nXA;!r=`<-uQeg*4(lQZ5h6MO|PdTtpz_#4*9foH6v>c@g93n-)u@`)m&EChExQ5f;;kl@ir0Oun&v#<;4@k(8t^=p!Bi47JN?G=wu<juucUPdNBm$rCUb6ZEpK-(8a#@SP8fJbzS^tG-fwH|v!xTUfzypCk9{m`=~NzehM8JY1NfCo)U50v;Opp{15zKeu~(9TkLda=e-P{PRqqOpG3|Rxg0|iumYJmpE<(fgu|gzdxKx7t@9>#8cX^ig(w*is9y}atC=jUS!*9?;#%5n2N#jt}Ar}4dPZk{z@jxtL$AYzP|Y!!*pIeaa04ifD&w@g_qw$g>u9KGFb-;y5jUWKiM;*4&gc^4?mPUQfEDpEf=z<Ww$Eroday!xG-5nX{q`@dB9|WR!XTiLAOZ3MJUe9DBXOB-yvkMBOg7ERk_CAQdD&?kQj95zN<1YL-DmgW1zqG7AuiD7p)#MBw3CdL*Rl>GR}iWWXvVAe~fu<ejQ_On7ziB+p~x7CPa55sCDH+NRCC=nXT#%c|HenazW<NidTs$1~#j7m<?fbs|qt5?`MpbD66}3_@5MrdNJ{EA)0*m>1EPXF|cC(@?Xx=OL#gzr@)UMfLhcYL(h+Hx0?Z?of1Lwc-V0pWGhkxvS%+@)|glNT#(vd;S!Pa&HDEY>77u#(c+MF{V(Upp>04ol+NvH{|q3-pi9*Zx4{~I&OaCphp-e%1h|X<)u=NpJP^ZopawyJex07Qv~@b^Hs;OdBd8#348mcEQTL5;(Pl)PGqgFh1TXtq)fZNDhdU8$=<By}4wK=9W~AM0gd-9}3?>6N2Dv|IB5YoU4K$dLm4QeY>PCqs02OZuM@;7d*G(S_3#_4yA<#u>NiuYI4LU#R<b*mx73G8utXgSWY9E-Ph4|>h5ZM%aJ@=g#G!H}`6cE$Krm$*D&V`vt^O2c3L2RIP#Adpp0Do+l*x}Hb><UdSPN%jWd|rxadkExkU!BW3<r%^z{-hqYOZI6h!|4nooK>VmNMcU&nVEivRNnL?@xVf?8#m1&N9;;Re}ejYeK<|dd0bW+X8@TO6(pn}MAznR$ItB3T~$h@05c;^q7$Z@$>4NW4B3g;;xj#9l&KiDk1i7nXQ);NI9-n}&Y_p!)x*0+p<xITgwOIU#T6P;K;w&jn6_zHM4#NRVS$m3PNccvh%%hQ6vDB>LY(|kU_Uhm#hBJ3H4hsdB-jSou|%}%{$jEu@$TsRPa0^!<+-@+rkxz=rUi@kbR>ybKHri!#re@wDzgXHuBCo}sK***;f_0~IXTyCSA6H~Q^WErEO34nVxpS-LcwhK7QGt5XKHL(ZwA9-&@%ccbijOOGeP~s<X0W+AkaaKau2xV@N<?ZqmqNxg}6lo$46Q^APL&EY;X3i1BkE5F1*9$;L5fS71+AWBmB_ar%$b?XKM_{=5P^-1oV@MgJB$$xwRsW>xVBXHci5z%O_;}W<@_X-~Zmy0g@L2@pF@5j31Wddq$-;j37r25<r0Pd+~oWp4onJ-QNV?f-4syuYjtRaW9-Y4ogli0jD*0(5m#&cU6a&_Q0D)`4nV^uAc~H(4+DBY|z!H*3v1cA=o6*j2{fdW(|R)T(^?_+n<MpZP%GtTyUfXT5zb*2@Htu6hX8#u9{(7C}s>Hn4tD&iF{UN_#vu>xRWc(S3U+m$shrDL5;Q2nIjdD9oe-V6U<7KI=}_*kSK|WPsRNsj#ESVLh`l3*L=>CDHSPzltkwA#{{+bp)Sa}l0p{7c*-f+fKWdvjtrUFY{*(mWiPJDaTh_nXwm?DF*Nd68j+HW$;B2#-N~XHoyfG;jk?hA_c6Ctk<L>A0SdG@Sc1vxLPttrrh*V}*Be8CN3j5sVVTowqQ;qa|JVECl96-*O!uI;$QO*^wA>Q1am2GA-v^7Z?{NYi+B~BSR8_;o)ywjF?8ap)tyw!%lQdPqCN=P(ybwN+*67|T_}$|QjBK`Nx{R%&u4ktQNw+q@n$mxi^xwlEqo^Pp*W)`^X2|lEFGg#STbQTQY&GVr%3hf_uG!LtcWjx2l(^lgP?*NBH_IB*Bb415Ku0fwRx<*#wYpylYw;@F4yINh)&ZTd$S>Um9gN_^{6KoWR8*0ZFJP}Fyg0)&wgZCV9yiQLu%ICtVKA=l`!**9Lt%*C2%n8SZFG7xPcSFl4a+{JWHk0fOe`f)@LjV%-=MQfsF!C+=LrL3emk@ZkktcTd}>C0h8KO^Kh9iWr$1La<^Ju?i14x8N3MeHl$aSB4$I%$!Tw!x5l<;RiD~WG=-*Qf6eTCd&=91)o}ciZBq5RTcc7FdB3AmM$B^&q35KSD!0VCT`_O-<G-V(bOP12!Oi5rSYOdprzEU^vvr@Nc5@#4D7-?Bs^hl0TRgvW}E4L$9(m98~L6XP`->AA@aka+^jx4c2H>5wJbi;9;=#)w3>?V;U>^hXUNh9zAe}aIzny@rmP&pNAAc8ZjlMn2k8RSxg+%Hg!pw%$*9>HFjnGcK6w797fQx|BZ5CNf4uQ_SYIdYDuqo*{~vuF+zs!$u|kW>}ktaUScCIN0RAmlq5ZQ>R&(~P7v3cxwAPm>^K?jJgC$ho8W<L4sFG7Z(EtA3;l8^s(&E$NWpa-&k~k-Qhd>iGP0gec(DG%ZOD81<z2)X>34k4v^w5ic2vRk9CAP%{1k4Gzm7nF6_6Gneh=1?7{=L=Y}Oa*13rJN@#bE8M*GPT*!gbx2Mu0;yGqhy-hj6@5qLd*68pM^-Ess@aDFCBqd_Pi4@5+5<IW5+f9&@OqBO1E51pf0^K1Cv6lv;VKj^V>%&k%@VQB&rE-no`6tsGibuKzCK#MeaU}GxQFQxQ&!RKA+dGqa88FM<9cOi0#wzyN=9(Qrcc#T@A*6m(5Y~SN%M&U89emyjLYXU3=DhG4UM~899U1a@C})TP1lMRs+xb>R-lxS)grhaT7%`vKW+A5Acb6Q;91B9`I{Oj|I!R%rhrf+g|RDcrpwygB*_w3XKFjgmCU4}S(G}s6!0a3LlAWIFzK?I+WxJU=u!%J-%>*_Z2Eg87ojLXc<=^DsxE$OMjm0IKH|I?ouy`{Zi5kA+{?W|!0bk~^pPvnza}8)5_Xu%HpLxS1WIh^xkWV<+;d5<TYJf?#2oT=$E3N6i6Rh9))1T&?We=*8s2T$?fPSkUEV9}Du=tIp7*d@E@<B6Bd*0{E&<S)afpDIk`tl;=lk@6i;YSPNRmf7L*<93)p%;9#sonzSM|XT1ylfbOjaKE3R6xvjAOMm@o~Z72@h(CYUq*TVON4O!}BQhKcxs{xFlV%5C%R(V&ksWVh4&Sfw=hUEFBFkTY28I)y>s`6yg6fOkwNczJ(59^y2`q`zM`xO|a=Lf~!{?D<a|}n2M~DW~c=uFS4-5Nu11msQXj>ID{1&!my1|npR6I8n)@1GhIhwL=A{?i^6!H&;daWi(;|rmb-=$ppj%0ZVM`&x5a?g0>GNL`Ao4bn#VbnmKsiA>#I?eBw}W@H_r^enZ%Cr-RV1VTrY2Dx7}Kxk(`DW5q0QmLY-tK`-{glp$9vN*3B`dxl}b?C>@JxP?Mg!2tvvj{JWn43Mv2@C`+6DCb!pOl1Q?2Tevi4j7w*I%K1>m7n{*Qyw9>K5GW&)ui)J6gQB8UEfE!2Q6iF-(AAN<v(@JrEmFr^VIo^JSoDE{ECsB0+okM{hna<`ih`BJ&EKJ&vR(0kAXXnAAl%i<H<_Yh{sa|JYyn9A{UHT_<(@uLg2T#l$VpTAC!}60P(Sa<I|*vX3kJAPRObeOr|=jOVmc3e<_qrx%dG`i&#Z)u2w3P!tU7VP@s(*oho3orC=9_yIIoNrBYqifW-|ip6nY##G#Fb&TdUm*QLPbDRjgmg9)`mjg>8h*_?|JB`0WHydqfr*JyA+{V}bDuobe_*I}*)Nm1j61(5N2O0$@-;<Oj;B$clNwpV}wUD?`h|iYXtvQKnGYX-Sd~)W5i%@$di{G-U@jf_l7jWBq@NMxHYRfP;?$0)+V2e(NB5Q?}przwCRy4nv^3x;RQ}`R&db6+v6vmv{Hpk!Z=f7ZAR*`<bhi;LFlPF9rxnYUVaCSP3a((Yo4Q7gRc^wwEguVp>kX59=l_#ac6z>R0eayQzHXnfNJ4g8-TXdzzpq5${V~f198a3`cyt=k8B1PkR+UF6<D^x6(87cPJ+_#h)-7S!J>Lm`P2Ri3RMHnG)%jeX!CC??6o5W)!+4Z9l->Kw8?+;AGuV`D{t~frNg29Zd!7M`mx!X~p3)h)gC*32{U~XFE6mzJ+!y-!u!`BOhH6#Ma=@$jRi%*dmQQEed3LcO~3v@RFiJOYMKnxo#*22#cCyz|^EK&CRVw^HU`bJ-x6!j<`Qw2_u-^ddheN!Yn(7<bZoa@UsOp>)*fY#A<w53CQ`Sl#|&OX2>JUAbe>cE%HPXlnc;Vu;<J|1?sb|BC}4}`C_~Dn~7CaU~<fGS6spN+`3zd1sV+y1!@RxQTW@Xs~!7LXA%RPE5d>&E>D6*PBYtgaA7ta_S<zY40<m+EIwiUtDtNt^S!(%aJ6x9YDe)K#M^3FjfQ9gwOST1tgw`e`Ru#^;TC3LPr)&HAZ=9_A|`^-4*aW>d(@^}R#JlZyO#|^=8pw5$k=$meP&xf2F!_+K03Lns+nUIDoYUpq9GkSV*{fg;V2bpV3?)wF`NEuu_1h<Iq(>FBxC0q42xraqa($zkU8JIMKL(R=StN)Cs~qKy%fL2cni;<legBCKoj*q&$8^D0;j^2JTgeEOay^mY!%tZjth?G%*(*z(}Z@>lbxEVcf`8&xZ5j+%cY8$&$H51Eq`bWNc)yEIF(&kI<>8vD9ORnBGoc^Oo9t!<q}S_JoM2t9OZ}Irc?tfPd2x(0RY}MC)XKX`O+VGxS$)~N<>>J<}K)YCwlGr!#)p{5P(CvR0P(;xavIt^RkSTz!k)AR2s7X_j1Va!!N1!3K5qSb3^eRXKykiT5Wzr;)K<((WeJFaLwB1%M|ddsrgw1{qC9vw$LCrfE#NlvJ-W-$DzUq$keS2tFoFa(vpSoL>UBA4=ge~Ts=zK1t~!oQ7-6#&4BA8f`~$Vbn=b9^1=X+T~u3fLp1^WT!dVEL(I-+Md__P9Tmg5!D;oW!Ny61P9<?-`*Bw|9G9k7(6uKMo;}^A`rnr3*JXvv4FbTfWEgE&75R5;*SqV*<S{H944oy{DHw8@$G?{_WE+)S6rmzaL^R|qzi}vbYf8XFDAy;(z~J@5@N0nXfA9E;J|Jc1;96M?h1l&C_?0@jcDA{+KvN+lX-pQ(tCyvL-YX8hB1s9BW=Kb9PNX;C&6vD`r7S{Gs}F=E$0bvXNa0dJ=LKMXKbsay(XYGB#WXnE*E;Ce?(G^Qe!fl=AW<dv%oz4@>^JaAo;5e$q!KG7w`Lu`4V&gXj15UzY6B2a6?vlHa!3fJ`tjwZqaIp}48@^}$O6!#db)q~Ybbs1+<f9dLWKR1k<Z@`JW(^A>Qw&8spp|%Yyryk5pZ(FhAssck`-{}_(U_s!qwu9h$NkFW7BN5Jve*x!m*o4;HY{~%E6~BzTP9-g3(h(+QQ~afa>kQkW}_nhF|_DDdPc5^GeFqeOx^&g@h8c$X;2)uX~X_-g9v5<~7H(>lhu)!4m*!o~;Ql9Z6$z_x_tvXJT+@0@RUQ0fTRDXSUB#c9T^J=n#q)L2?>&Jf9vLe~MoPRTRjYn~!5AY913shft0{aKmT3PvhgNiTh|$zhR%=?e}L@MaM}&NI4~ftF5R%?Yc3vM=|zbv5RM#jMV(yYSfYJQ^%LcF}<dX?I31^it52iSw45uBsZrslI!&Zv*(;-c$6d}swq)-4+vU0fk=xClZa??vKrcpbZSUFYsmuKqE?4H%{7h4CK8nhhPYvU#f5_|u*i6r-9IH-F?{!AU@km(Z)P#eTqY@z{y@DQ<cM@vEq*>Ia2S+vju0^Z{H!KqMYeSl^Je1x=lP{O{Uk~<`-}TakMp4h_8o97u<B`pbS?`((4^SMX|r|8F!0u`d*qni{2L_viOm^|PBpVtL`srTo_8ht1pk~lh<3IYE02|h8N7x@21j9-t%Z+ZVT2m^j#{|5qM!ViVJeX{gYqH;5l;&c#j~ejW{+j{Atw&X4g2&W0^FEn0Jg_AxZa@Auq1-r-K9|mQ4M1E)Eb%3RN6Ujx^0P><YHKWt!yO2-|N%qhEboi{#$g_Xp+(|pj2sgKLv1IWNzeHcm*9|5yRu~nU}6RqKbYjgkD+N7f@8u4m6h_Y;yAK4Na~i5p{7lC70W)XGH@F4W8gO<{)2*%fMh9Y-un`b~;9AW7PC;&kv(S;QFK42h1fKERjT=;5USV&=Z5E^#(gqo)M#$tFOO|hKvy@NUt<rc;1M~v@$`OJh=_*1cCj44aLH@F$RO94jxW@NuZ&h5`;OYB2EEZ@t8r!lf6yBI8>_b5Nf5-pQsWm?f}|W2@T{TO0;H58uWYP2*x)AsESxD3-k~!^HkFR62^&`=tj(rdc1;ZXLK6IKM+*dUfyPoUnNuC&Hf-{3JrQVur1)?p>sud<o+YvA!0_uQa}oE=}ow0BYg^E7c8jKDIU|;H1n0#AOl)SGMQb0&Bg72I*jscZ!D0DppdQ|u_;A5l?^8Z0gkwZvOsSg^5y@KGiQK)4`l=lgr-<Dy6}x>iGi>?J`hjhVioGy!v&_XY{dX~?gNY}stoafYTu;HO0f@k@o0<zcAW#yA2%ll>jBO3DZmh*`>H{412sA795NV#7P&D|B3l+(i*d;ZD-^uldp&<wAe62MTqW?X?bEPo*=w|&^Ci+lh(-0fGKglpXNaOoSi--bISEnRN=cZz`A!IP)k9CNr!A_ORT+29b2a|wCKF!OUCJf`Y|JrQ1+>If$U;6CM$j$N_EWjWu+pwIF}1PC0s_U^aWs+Z#K~AHH`6S0JpoyjqrGF}<~J}jDn675^qo2?;(|}m%Xg;}AZ@@Yn5D~cGQUZ*`-GS+Eo6)l%Lp>p?BKi0$6jRWHW1$FX8kW)5++7e-QQCDx5A8=TmMZtrjH;9I=#A5U8q5XH|83zd=6>f|3!w(M9xR^kY!LR8PlNxm#8ZvIM)geLQ{s|6duJ%y0&JikMw~*ipsSpum${#HhBkKZuTM4Mr6Df*7EK8IKC|a%)&b?>@q6AoZ!KK*K3%*R{)R{6rd671Ew|mcm!7SE8g>^eRe9Xf5D84J(DqTkA_KMCh1M=-Z#!De)v#;uhM*zC(oP%BFaO!2*#ZlbRBn0HwmTDCEk+oqEWxV^5SnGYY}zFb`f&_dktTSa8q)#&LiCOtKr02ft;S}2N=m~sRS5zJ`WyVQf&UV10;k9)syeXvSy~|onu3N>6eT2)}5;siD#k!Lh^J+pcd690XX)}bPXlQum)vr_-ZH%!LQ6U9=NBafZB9?z9dhxH4h1$lA6!#SS`i{XbFP*=U*akWW_j{O)|^ZD+Fu1M*@jwBgz5BJ5DLTJdGp0_TK`a#>7vD-3$AZ`?WdLCAy<PfSZ-Ld|RYQ4;y{(=3_Kc44t|SNNBKrF$%<SqOfB{z*dHi3TByVTC<}DgH(vd$b!nn{fOAX3F=I?i>P`Iy#+SG4^4wCJd+N_M=$JO9<us%ijqzK9Sag_Z!DxK!>x-JysP5(s2Jb2e)!yCKZ|>ik2e5iUAG(WCff^H#PB~u_@sxbp)ehbv;bSKn5@2)zWyA5Pl_JVV{aT#PcXUYS10Ba+QO2Gq;^Xan@E|M7+wRIuM%=Ubfzapz*26n%!i;xkggvz0UfApIxy*$k_fJ|r6M>{YlpYX_>0f@pwZ7zB334Pt*&qihO*dw<4{yAQK7mb4ol*qs0btdnxOAJdT6zK^z3$+)W?gLaKsr9UgOkdl}{qcH{HsEWG<|7I&+Y<Y@F}@%<1jHAYr=B9`tTYM}$GgX^}>^XXy+C^VN6sZyzlyfW%*cHc~QA6r=w=_1Fu<C)Rpp7TaNzm(-?A&qoBALSAShY$uFDh0loS7}$coa@R7@fHpah*5air6aB(r=E#sy!F&uu=!^5)@d>O=m$$9ukn2a2<{iIDI0~2Qyry7_Qsoz@=LL<x{k@oc@k6b!4MDK*O9mx{3vHL3?{^gs9FNWg{RH!h0)Z%qi!p=1)QBJ_2bm7Q_J$0p{o3d^eCyhJOZU|db&iI2k#Oz2i>Z>s<qMv3s2v~)%%>kV2<BtbIcu^o5BqBA%3@62I|U(6x_7vtV@)VMR;k7w%l$m@N|Wd$P=&YW6;_O`-aMU$`y*TIN@g~sbH@340(JSTnVW<8Svz8ehLz?J-N!<IZvdsZDPaka?yq-dr|Z^XZ`P1wgU2d<@B%fOQ-!*u?NOWxxk#IivTXEeNG*Ff98TByr)-2=0q;JasX%d~RCc2Z3UR)DLQnyDX2WVq@FMCBd~*c5GYNO!j_I)PSPD)YMVo@n81cX>sMtk`2GTtz#Jh8-_e3c}0l6Y$eCX3hp#6rx({zM=755-I!pzpgc*SHz9PUxUOww!W-^@7T)H%_N^U<a#YRZBz=TlQ@x|htfHBBx{EJ;a}D<8<%8UvV<$d9OqT@r#c;Rq5M2_ph>q4putT2FRDdiq&mf#4XOnZ^p%@mMf910yo842vy{#t-h^eT~kWQ{q%0ceRoG-Au;Dq|uUS?Mzm)PDGbj5mo|E*M>0t`u*^%gN;vnL{#_=AG%iE2%-(+UMQR|I#J_Z=<5xmBc{U>mcQF#AMwb)Y8SQTERLVPHf5n--A{gUevd|Mz27SsL*Ur%J)0U}w6F)`CvZGLG5NiI&!`zI>SqHOZ4`=2z(a+2R1<83*X$6J+y#*IDyzJb_+p|wZT?MIT&7%d;G>);+mj~qVa2T0c^0XN-AtnSc8+(rA@C*DkM7G6ugKU8bgx_ipwUkLM=%FM)@`d4G?}~DSPsvz`dv((g3OXug;+*Fynf9i7w<lH32IbROPa#g*6Dt5wwO?udDUVXcK4!4$Zz~dXqS_5ksS+lRp5jYTTfNI?N{DY#lFoTf7I0o2!p?{0jM8n0EMq&6#I1xd!lClTGac{S(lbBXR95qJF7aISsTq{%8-Eyri^9*a?J7c&3L8h%9N|P?0GBOax{=+Kyp#R3%<gB&xvK`TIdW?X>=k&q&RT&>Gv@zlu%*C5xmtfw>Ga939j6S4GF%WiYRXCHaygK@K%LHV#&&yAmL%M`=5#z8;lvJ&1b<H;NX6`Z{zW=iF#FYGU!oc0qNWirtLaf*XmC<-`N-clP>Te)>^v!ObwaQh`4<^lb*C}ip>N@7pCn)6GM1EEZuh}dWUTD*NrZL-_a|21-Weuz@pmtt;Bu?&acQMfpFsjvGb1~4}}b}fYFmRd_Fi)S_oSp^LK`JE6oxY)Gxuz@LxahnW$u8Z7+cVDb`vG-WpH$4(r~#uWGPov24i~3?05P1kaXWu!Nu{oV|A1n;BG2L~~?(7<V6G?vPero|!ew{g`$dFDu4z+EN;meCjE~&#X9MRNd&COQPS%tLdF{AjFw#nCZbMbTR^c1$evyCn!+l_>O7wRV<R9FxkCTWMOj2u}K{S&M;FuWe57x0f<NTRNEzj7{@hk!r_qfiG;VcXASm}t}PczXxjOPnV_KoRSbrHFpkH9PdL<FtcH^E;Xo76p)JfR9hTh`ZVS(`BsnEXoK}$#ZR!{};r-8AAni69m|o2d!%{@HdjW1s#+jB+EF+kf3lZm*mV3vV7}hOTMI@?QMk^+m8|GL$;>k69zoS8D{Wvm&+<TrZy~{kkEbYGGL|>EETb}r-;Gaj}G@?--oL5!g+q<jS`tnv@!{6ORl?U%z)gQ;P-FrHn$#<-_&XhIFtnEsFWJ#7I(jbpjxV%dMw94{9;&1{jLFat%DgxRso>nY#P)RviRvOOo_^9BQL6IBTs&DpqMC9dFguP(*;rlFSF25W)oO3xq{q51tEDkzWHX2!^T`t4JV_3Bupx-+TPx#p4GA3eIa^un+U3uerG707Vw=V5&@9uJ%+A0M3=q}e#E9S9xoua@C#knRDP?0aO)Vso*s$DCt!u%@e=`9RKT@NzVK5uWXc>Ubp=xrXjlHc^REA%)gGP?hQQYb=^hs~)l(`FDHPo*uY!@slf-OqBY>MvI?iOIeaqMW2>*s6WI#UI+KZ2W_?d`CPT(UrE4o`AYy;Vtlac9&&ZTmp10eEJy>3shmS-|422O-65UprlHvQ?%EArN&Bwqg9F;UqSdYOVWT^@5_e?iSmP9U41~1$}Iu7tqBAV<qFfLZdjB{p>`z<oFtVZB;9h5;3W~RhjY;sD<BIIqz`OjmZ7;LcoPDsJ9lHTJ|kZnL1Ttp%R*Gf-q2{_0r?Ic|1_@=+t}epW(~<D|I0|oLR3}(;mPu#pB@LXIv1@JIjV#elVsE&W-!sKr6`?unxgo1*)UAJGQDW=ihHC$(V99&j9K7<x9qu2#x<8{z|}aW5nFt*Xu@fIKHz1@zO8=D1RzHituxqrX&--tXJ=j;kzt+mTJjWgGMj}|&$I{G!L8!nCglbMDnOEsPbicIs#0exA6C+b`+%UBfNUI6MhH^srvy)$WVT@-05>tln<}%$ue%Z4F09Qsv7{^Lm)l9kmEth^2rK)P#`MlFRkk3kJVN*FZMX<40Ahb6m>MFh?gP6w-6yD`XnHC7Vq*n_<(&;H`i7(vSXE>Qez)K;QSUcxH{`rv+}s5zu5e_xTf7^^ai+T|-ld>&t}G7ofYDHqAwyS|jN2c#rit<d+<k%#KrjJ7c2k2kV83Bwd5Z;n$g(;(Mcaqc&e79ARhQuEIO$!-N^Y!#_Cp9pfwPhPQu@~Prx7cBlbw6t?KI;@L~aJNE<gKC!O#JrtpSl3NzIEz+{m~J?rLr4<OOIrI;fIT>1K@4LDzP8{1>?}*EU&(-)Ql(@&*lwOgLVpzn-lc!On$?l1~J1kud|fq_EkQE>Upt%*Ip;lN6hrrcN%>p-hrAMdEuaxo0R8M*XisBawv@4Ma{7Bd|tTt~q5En)-%YPY}Z<hXW_25rdnd=PUI~HX(F|0i&i0{N{}*N)zbAVrGisZ;wOm@=MzbdFDSYkf{=llypGU53jishW{H@Y6gz8lfIX3N#z+I_Do27+FT6Y@-BW<(+#hLx^;ziUXeK^<1be=dKx;>t9|(C3j=~YeGfMHEk+?Ss+2_<oSjI_ojaM`?{@edBTcU=`he@}qzPnD4j=NEGO}bYTO(x94~wZ4-lW6ypn#Wt2wjkAOmz{??YN>gx$O{>(supt29QdSJmMcCNLr8fx!9cD{w<)<Kc3{174eW~=U;aqqpe;*krNhy2w!<xYq6DSYhJFcE>HrLg;`Jr3MCr}tB3_yO`FK6KI@9gf721R_>ZEnPI}uXvsjFC&||86CR`bli#_6-+V?>UisTgIAp_aH7&{5t;{{{2ikn*PL};|sV&ZkQDuS+MV#Gp*;4}w4a{kF-qEg7s(xzvgRrRHud3s$?RJ}6+X|E{q&W5nq&es$B)=qMd6j3o279!`t<yBaaO-33QOlEQ@G!{i3?I*U-vBo74ud;`ywlrF3Y35?KVBDH`I2u$DHSzu>eJp|ksk2Rb+|lr@4VS1)JcW#}yCAUREYjp~(!!9hI6i5kCn)mdeAXV7--#xzB?_Eq*7|Jz(6R3pUQ}#O;iET#J5eh$nww`L)p4AOK-sx#s<{ZD0K1o0K1f%wZSClL>U#vJm2(rauOEjJF)7mMsOXAO3RBV-7`VNeI*_zaGgs1xi)nQzk>wyA&yhPd$*2K$dlFgs++s&aFDP<;i-3viIIr_Q|BKEh{m{=QR8Z_`L7x&<Z6HUd*e!HAk(6yzG&$20sE8E^EMp^i=Wen*z9Vj+@>qm<+A9}W+2!i-m<XK*Hhi*sy641zwg5A}cgnf=G^$W5BX_LFM~*tj21R5G3g)ByW3wa@XOn>R2tV=_4wdPVk}wm&0STiP6r>Kd@u(t08It|6M&I7*#H>yY9}#VunJi03W0eMUI6y&K<Tzcoc47JA_Lyv4ZB2wI-R_U^i65WTfA~yu%|h8)?4o?J8>i8uuQSDU%;-Sqec+PG#{5K~;=Ky^EXEs9%ClHY*0gb*zWoiM%p)p{Hl07dfVhDry6lBP3&_HTbFiTw^P947)T{U%Qe;Y{6h`k4s8Jh6MBaRjk}ytYgcf2r9FFwa`_;{W=sB>iPf+2|LHAp^0o1)*qO3J8S#AtZ`z$K#AN7$%Aofk^;>M7@wikC8I@?G!W$BR{wn^)i#O7vP1T;(6;7XNelKlFKS<ccWrt~^h>R~@)9|iG!SguptSIC&4#jc;1?SY&O;-K^V#C+Ut`HFmUf8*YDdU!oo8nYHDDc@HtW_cqs8C=0O{U1j#(3Zj%PepArd4XVh=?CFKULHj_MSv7Pdf)~<)@(OtqLn`*1f-na&TK)kxGK3Y+6$ILJtVTo28JD^&i#_*ljJT6rO1kz7c7|NiNgy-H$Mae8o&~e7sHt4J26^n4!42WQ)6T41FBbw-jPXZ^`LxN7bC5OGH+E&vhvS1s@OT;1`zZPLG-acI-wolBr+?%SN|b))F5TPg@O;`@sY8jx9W#XDTW3N;l~W8iC}^kW^{|5_^+aAMK$`Aca!_NiBhBw=4nPx5!>3FSsj)!qIl1e`5Lm!RKdgA6T%%IQ_8-rBm=d0;Z9Y?I3oH+6GSB;vW;kOSqEp_AJyq?VWa4VQ8Qvq2OWx1w$k*qok9j3A9W4^W5EU%@C5o)-4P4m_R?0v+<iv2BUU^o(g$K)ezKh=E>q~c-x;E{L6dxkvo<sBV)#qWog>n@1$D=o)<mR`okHg$r7?xRizNoGtO1?Hl!aT?Qi9|5CE>A*754&w71&%$EaQ|rxYg&Un_ceMZ(o_HIW~?DnIv*9|6PpqnuzQRy^XK+xRd#9Wj~V~E{S24$z&?M8a0&du){DxKMlv&6e6SffH)P@4=YbzgA&ebQmSWY{&7CNRfZ!6oJHlFcFfgGm*3Ki%uR^2bv?uW1tqb*Es?ztd0*{%8=0iYSyDooac-B9i_}YTkLOXhdP#}w?H;FSt+)^U3hvxECrpk%!~YMJX<RY;WWK#Ekm?q@QXgo9>VA&IckipcN$MA@B{`D`!mVBmE^$Uv>6>PJoUgkZ5SpM#SRkEA)Vmp=235PXC|&pru{z`5q4MhwMWf2R`X@Es#|Iclw_)0`Pq-!7Wk~GA9~ze797YZ07j&6jxhp&=U|zOj`u$bcfpfUJ@lPf6IOz{52isqG_>$z$cVhkCN9ApdI)_dmznGvKl0vN+lp^~5B{f`lN(GjpPW*|&PoAjru?8ImmIqoc2ak4d;eD01&RJHWRyZ50nVGL;8LiV5{X00yyTu<U8}1Vdh6J6^?3y?ijr@3AArPAPotc4mr2*}VJT=PPvGqrFCCq(l=NJUJY|2rOqD%S4IJt);vgsuB?jlWI!Iwq-Kzc9@s0F+=MTv+?$8~GX1$3M8PzBWZd<Cw8l|TIX_QYN@(aar6ESS5M_)W|)PZ8J>DA6!e&`ev$)fY-jDcZpPkUeNs<W6grw<e519t(ed&Ma6<%>-K+T%MU~l`f=*jF@{L658|H9&OEQx9W(jjMb9{eN@`NB|=2z2`n~C%ih=uPD+6tIGA1X-4E5j=&(hB4Au>uYGtd70>(Tirz~q>#=EMjrN3kX4J&8n2@V=09F4C`CBh-hkqQsTlPKda4YvRV5_Jye89ya;<w&20p%qr-ERz>Lky3~=e;YObK~E~JaVF=YY7cai#RUk(t4UE#Gh+W(K)4r%0om^cd4=1LZZxXVLo7qoB3K(?c&r)En?5d>7vKvg;Xs_EoOfZw5S$%;r3634`{_gL8X_5p#92QR2!jFR@FBM~+u3(Rj*wv+Tr<Od4qx_yYTFRK@_g6qDY7wk&|;DN&u#DoK)-?{K{|;%W4Z;7Z1<w&=$m3G->P!pn%}y1(gJ?LMQ-y5xWV~td-&z=pUvCnQu8{;L?cX39eh&?uZehUN>eWVibeRxBAo}U9Idrag~SXu2x6c-zOgMBlZRcU_Kubm0NZSMZ6J(xwcbr?{BKG+tqkQN9injw#g|S1HDvBBs%RzrG>~-`VGAO52G*`RoBj=JKD?UjHxNMuFFMAuxADKY^Ax>Gs-g>;Gs|zs@_+&3bJF>Cxr$oXci;MKsJ}RJB1BhiD>JL6P-p-*&zk@TOvtBe>Xt~Q9HNB4WTB)aY=ah4d{6?$BasYtw%=z-#2M=;;AXV-!nV7a^4AkWDjtzug9LPAMjzr3#X|1oc7(R7%7K8)4ouyFGehq9HWtn|EM-fL+e3^Xv>Q-8SE72oTP4|~i+WAHp7M{wkP3pVULqAcpK`QZW*ghj5sqi#xZXivaClEGOaP!7K>1&ONyvjh(Nb1|ZU1!J1J1rcSOi%fc_>jb{mjbh*?dZFM{wOFlb;R-@$cYt*VL(2&{2lH_$aZ_a0j0>7|!;kjz?YDQgayStg>bE<#Z3TG_b^7gw~}1`(W5<F{IjdwwGJVX~vA60N9I%0fxJG(&w`6S6^-nVGs0{&Dyvc7EH>j02){7a)ZZHXei4A-fNEPb}`KBJASq=<Uj$$KeLNdOXj!*L?meqA&a$Za+|X*J=vn;ES#HefCK1$WKI1U0(}XWzK8lq1#69*5OY`d*3CG5a85n=y_@+qs)!Q<st7Dhr6IZby_-TRal37~gvDAb;b7IYf~TAvOBr&#-m~bgH@rnfL&us(t?DdcZeFpITmdM>8a_nDI5^u?nrPW}Exw0Jbhsj>&48ul1PcuQdi(VLH&egs1Qj~pKpkZUKjcIih76Y7#UV9XHI1FZ!O19R$%85W8G_>46fvmhNoL&u*{0Vlh;9m}-fv{ld6arTvSJNGx!zb@Y0W=V49`sdKjd(Z-#-}1U!X!aJG?tTz#T)jSs|ZdlQR^kgQ~LHp0+mi3c{)?f*5BKpKp!0Q!-y{SB2evLBpG7U}*ja{2I%7v4G3X;zD4A=#t^gM6#9NfYw@h_a!Y{5n%-|DmeI-RB<K|>GgjGvMQ;t2u}uA+4Pg~ONNFOml>9_xFilGos7?+mK7zI*utX%zJk&WY~tlA$(n7<h_$G))qGn&CUy;j42Oy6b%0`4F}V<&mj?WkzNFW&GpAqBaPxdK95Y%YkZ7fZYGNfbDm(S}fi@0c=(y!;tA$m4+3eWBC428o#_{G^+F)R7&2cFsO6_ogpJ`oQ6~2}G3od<pU7F2hJLogh!C};?St!N`p#Ce$^VF552aMk(eZMuCl*L-(&8=(Qm*$KjkB&?zon}J%6*%+c<CGR=m-|gvC}l$gIhYw!raG)C7)!l0*wQM~8Nl5(oqv<%N+0L*>~`(f&nXi?)UHBC^%hyBm}(FR_=H!;%C^_qjP^>`toA7GlV~HxBKezRI|h1B8+Y7alHJCR?=H<(%=C%fZ;!}p0q{kjQCif2=C)<Wc4r|~hV~5r#FPo86kUh`2{`J3(C#?jC&^%}SbHg;B_11w!@!m1f13FLYzCx_<}bTY9Ssw3J*FU><~e#r7okxSdilQszD2$YAO&o`o|UF>Q=>)+XVDaK;K2qj>X?J>FUJNY!2xWpCsW_kOkI0i%_NFWz3$x6d*b2z1wZ<uIG*09(YX?~xq6J+^|<!O%<m66t!0pV;2IMd4_q^8Q~y6KnIxLTaBFh;v6a2|@D0!!Ng{0aR;01cvUP-|M6c^4G-5$)v-B)l#jE^^T_=kR`{+lgC$q`HE7Sav*WV|TlX-giraEz+66B<t**IOIcOtF~H8{D;2F?`14)q=(^=z7fgRDYls&aN4FWHEa6D~I`v14pVFg=g=G>P5;W!Wp5e<FS5@)Jk5KAe#mI_w-r^?{#EM(G*zY~=RhxW|vtNLv-3n7oF=h@iEC?$=xs^7U5Q$9ZdYb@p@7C#BKuQ`i@Dj}Ha-fA07wE;|IkcKBPB&bAufACEJ2b8weBNScf+=(tW(b#n}N%^23bBnn<!_{BhAH0x{fC{i-&L1bqxsTbZ@;i)ce7&HpmKbpZ)LfLR2QPY?xpm*SBD3I%8_RCc1=mK?&T_Q;_C=EsSU8yBH|IaHk964-#2$D1-sdi-(fh;btP^X?CH=C+0h7(Xh@kyrb<~Jwuh%15$C@D5N;5_VXrmfhx%=JN(X`CN(-qQhkBsIO<b|x3#dRMPp%H{V!cd6gas{rn|`UAnRdgXjB9cl}}Yd=$CXJ_Sej8M%038aU*;9x1*G{2fO{-GmC5Rde^P?6x%I!LDAAWz)|pjogixGg}q{`=o}NDx3H_Ul;uugMRGJeH~=6=RIzOT{MJD<+EQdT}1CiA4{g<c^Tihdr3U@0NGqGguh-73-S{EL}3Z{C;%5X+JpNYNm({dt@TVgbcKS2dbs?BEqDtpw0)1Bl`Ra&P~f)B(1Pke3A<S1bPOEMC;nGaDVXZYSaVI#^cVNNJp~o(j;M7hA42^xq=d27SKfQ5?dpT0WW-CACWI(z01ISzSUR$P{{??ntvAxA_FhD===i$p3mPRXib&!-FgNS*cyarMH>x5CeZuuHlAvKA4H!2z)>>W*)T$;6Q4d@j;@{a-(1MuhstazzBNzA!O2E*IcSH>bJ%^-&tf>@0<n5Ll&I)aY*p(U@+YyDc<R-p8A;evxx}+0XN#b%en{gKZ@@*_K}#6|OPf^TZ}cb%*4jF<-Rs=!$i%iLpunI!&Nr-`@_|&)yB7n4=|XbPU9BWW^f};I(R2={{uj~d$h0+!DGU`C<MrWqEoFuxtXMh#e)6F}6QGIJU>lmX`ey5m1zJ`1@=}dCnzVx4HcL{Uu{fGFOBoWBX>H4vZfEy&AJ7d+0JnaReRSR%<p(TjdkTd?K8JghS$4ct*OT-S3qSm=9E=)rybKxbRQ|aU0|vwsSIuK>uDdw>I7(Gj;<^}TyioEx=RsmC#ka0jHG*|tr^!>le!b&w8eqTltNIhSqPAHBJ2}IGK*efFH&gL?EX8j#zp<HI(D3@CISCb;(z23H#bJXaI)@-EunJmK+@;fxa_O;E;JYn4)SWqn8Aj^A8YZdNHQv>s8fJ)BF^q`<x=M~L8rMIIRj%n>Q6+~d`Yu-PWi%&by%SLC_uFOrcvbRBJcsQ@FU8o!ae$tXFv7jy6UkRytkz)9(R}0!L#_Gc%8S`5d<A8uK&O-&CIM`U18Z2D%0Rqlnn>CR2B^)5cl7jEt_#r6{LJ|Rp%N>Uh3);X&KU;IFlNQ%LqOyQgnBe8%!&VmF+3_{wz6-3|9I2-8Zv+(TM>f6y2{@Ya49Y6SlFb7iUZ$Q^)1MP0-9`CH+pTjFp<qLs|fU=E$0^Yns72U-h1z~(-=fo?ePB2f=R5d5Gxg0Wbgj#uVKY>pq+uVVeiyb9No~+9&+4KTOqa;1mgedDflPCxUgVa3R2+hPP%Y%$YTgxGA!x=x7jCG>q)~`>K?)r%O7s=a+$<`Dg0<$wbL#h0~z+Tj5<~5c5-0vFb{rZEHZ>Y)17H^`cYjH&FOtfKQTg9=Y{0q(nFf2<PN6BE5zXsQCX`10oM!>`yX%r5157eU~|wsL40;DyS|y-ukZRPC>?*K`aBB+m8lD<0Nq?uQ^is$F&;GrFtY=m{VbNXm6=;zd}4)FUv*`7Sljpp%L#E=@0!w^-RZp*Aok7qf$NG6%O}ihHk(q<kFjHi0}_Vz60L5uC0u>lu5>sXbK=$4`jSka!!by83aE~7?eOE_sJ)-}MdlTI2x@>cJgJ^QlWaWWJ!!Rs?cSG_ljlok=Yw7A2HOdPQ=FRv=_V7JE@|bi?NT#`nMJYasN62f_*?^>XN-R6NCoU?93q$)ntN5XtkwKj0hr>)I5GDV*uW=Va)!t!1d2L+P(-4w@lTF`=u&fI@12loH@XfY;>Jk-980G0s`Ht?K7y|ShO#9$mnZ(bUfz5Q35)1bDv}7{up=T|bOpxAL;==}gH1el1hhr;$*Xvps=awLR2h8G!vUImfbdFjjDju%&2M9W^m9z2cFHe`RS+~!B{lwYYA;tQhQPsu_s6n&R?69a!iaV<>B$ekH;c}(&@dj;`V5IcPMsxjw024_vyB)*D6Q(1fBFXjb5mSEI$3pT0pdT&exYJe_M47x4ugPg_p#H!FRUoRb#nym_{OjZLS-(dKXS#@Tv*-ke-+Y7Rf|G*6_MwPW#!Q)^SI$LBt?_H$$E5rP=0{ewH`KdO#y)<l8-E;`s+2SH-F+~fb0)gg7T@S<TWI;S9_d8&8b!kiJ3T{<$nbti{i7i^}JH>oq@eaZG0gfKKc$w9jcJG<iW^BsHFFM@GF#y6;&tiZ}55FHmRt!>(n08S}|2=0kOtPWuyc&i2Koip2dzoFnjnGgo#^(7s>HSIq^*p;x|lZpy?ttlIlRlRD+k5^z|Tbqvw@VHyfkbmfpZ0!GR;!cb@A2YNNVSuI-dhMNGC4`%YV|w}$BydeFp4o>Z>>k3vIeGWngVK(2vU;R)IOYt#UZWz}y{ZNONdtgjASQ#krquueLc@*6fc*rXtwQ9JW`3H}{m5P}H25m2!JTV4xnSU*IH$aYag`x3|KI{+mzkS6f+qZNR#uZoNC&nxWUKw5<eO%s5bQ&Y@8Zd<A@jD4#{s+VFF6ymJRJy+1CGEQ5ji24vUn0dR)MP4e-{F{PB;Y$q<-9+={tn&>PUTB~uqQ-63)tOt;SC_0kN~|~`YBLni)6yQF_q<e7>r`yk7`%J$3RJEMu%3kkpA!-W<th5vCnCOgEwit%ECcSwxs59y^{WnVnOk}A$HHNw^IP@jzdVb$MQq_LsXcS9{{YT^?ms!kJGv+A484o!Cw0<H1C0*I0bwKK%Mk~9LfiNKYr`c)Ak`fdS>5TmE4H2AMQR||lYDFhWO(~cqAmv!>%)&N7J4L1Ig~6x3FFKFQ|A7@8Zrm@D3Y*+WVC@HT$q}C3=SY@e$XN03)&&v%}X-{cz=nX)&9*x1*^q_26>Dm=OHT3ljW0pagzYRpIQLmLqmBxm5!FdVK;T^PG8^XGihV*;?XH5=AHj!<e`+`l|f?8T$fudGm+FM03nMneJeZ<3J&?>?t$IkaVLOH!;yT4-GO3@X4ffo<0X<@v*>a%j`I@`pa!j<ur#&Fkk*XSsfn#Z?$0a)YJ3D~;2Cfw7^v((^w5gn3UXMd`oLQ>Fj}F>T}rTbAyo0z=EFHU`xY49s?hGt-e;X?U7@D1zX-g7#>4tIl+7nV8w4zB(Sh03hHzPO_*c&_dbHKk7;nkKyq>d(ZfZ~Y2uhJi01xzWo)0~d!FGA%jQX9NU(hphHoHa-Jn1r*6IFu32PgUj+uUu(p}0g93h9x;-U6DV=2T?IgPW>B>0_|rJ1F4=7pR~*U!pi2pl#5)D5;<*`-t!)?^r@hU`Te}vOV7csTlt)gW6MD3AE0{=V>VFsYE%L&50sKE>G;Fq*xN}R>ujOV!1SdL@NuyuqV$((k?(0&1}f_sjO^|BtHDK?&hb{A(;MD$UyyL_3bY}(ICS}q)&g#LZqg)dl=y1iYr&p>jyf7-knA0mBysrU`;G58j*7bCox@77iyrbbn|%j2W+j-W(=HUZwP!0rYQlf!Qhr&d>E+F9Bmqokt&pD;iFE)D8MLmo3Z3RO<Oh2ZLR+3?xJE-xM~DSasg@mXA;hAN~=8A(#iV_U>*nEYti&gS`txtMU%#9;`6vV2%d>9VyporesF?ny3w!6nOpoeL@LE(Ek@$$s!GvLNk6)nVaz_QY)N-_%UAa*(R7%F{ANlfwp8948m^G^l5~LN=e&Y7krU%ku^{va*kHI(ls{yjgRuE`Ask1gOT5$$sqD;t6fMt(s?{_jxTTqk0U1?*ZV~}uZ6PU8alN&B?F*WGn~X~xYH%+Gj@qYox)q>oax0I82vT47M{ed1TlVs`GhNT1{IBqG|6zT^Pv;19Ab{ooCUy^?Kp4pmkecrPpR?l8ldN&ha}{&vSR)%N{<YVXyLG;tGpr3lsp!l;Bb1W5G5Cx}H`2Y_gZR2RQ2{suh_xz83*z~%lWAjid1l%I{vt(;La!j}+KS`t;>j!g$84>>1rBK_ejK$Z*1nCQ3mQzhRyQ!5H<2I9y}v3%FNZeYrp9@cSmq^@{%RcjIc8pNc6XeIm9QN9iElg_c%o5a!r=Qsut!fB+Uq>rcUa~<FIeu{48gaR;vkuegF9b++_lDxr`t`fJe^Z?4<*mG2z&LfbLUSm7{tGyRnQ$$Q`Vq$T<lWY9w3mQD6MaKhQp%YbWt|I;~e4pCsl{BB4VZ^a#Wh(#J*xo0R%?_>HJkl@GM{p+W}Bjh*fk#`@mHdho0S>B2V>QtH3kgy6S?26@xd0INP3CYRZ82>liV}xCsEcG`U-DgqR1T*7reoCY4_jD0Xn_p%w*PX$GJe@C!`}G8Mon`JxPzZUHjT5l)STj;N)azJ)U4K5S*aLu2&eHb>;ckz@f2c*k?oVlYjOJ<5{*0s0rS7?s3gW#!M5Bi_~&T8LR7=M_HjeunavYfgKnDH6n<cvujfX7Xu(qXy{31$ipbk)&M1M*{mqLWnO*0nUr4F{z=Zqv$W0{}fFoVo}ZXZ#RcvKz61_GqG!gl6lF($@#(aQL=^?LiA%=Eti0s1&19tnh_C`2F|PO)c{GPj&Wl;7E5|y2#36j>SwW+xQTxWV+>$4BB~Y0B_aUPO?jk?3-Og{9Yj^S2$+U;><H}EPMKx*b7=>zog+SiXkI%EL?%yYL>OJ@v{)<@a-;Iw(ss_>D~BQ1X!|`%0r)EZ+C%vd$qA_}QA?rDgsxOssID|HfsXykxu<au>jQTx<exp$&!Q+h4eDk5`*=sPw)e>l)>#mgNI0G}&mjwJmv0~KPjJ1}rUTRWj7!2U3z{8kJQc*cjwxv8jh@Fm%+Kq>Y$<O1?X=}`DtD!dyF`yqISXJs0DfM`TG_ZUNbYkzki{xTdm;dciG{?X#Ot2(fZTb>jTtGnVlNdB`u7GcLZKj$Q1+ajSN!d3`DS{bBmomr2Jlr9hTTWmN=aWlWSF|i6u8-|$&`5z6J9GiyA)vPYZM+r+o)(Qhb~KsGEvc>CshhYor!=|*0)jF7XLA{Q;E3Z!NL)!m0r;yf*qYP6&*7KEr+SXNG93EtVXQBOBe8q%DGz`Lg>A}oaI{tYij#f@On*)#}Dq?FGAJtj|jHvpWj|5DD(Wg7C!Yi{mU7PovhOWg*WKG*|PvYiKsA|9w<&(4PYejFu^=LsRbRxfDTsha*egBJSY;`zzUj}?HUgfIC=<hByZ`#xK&ZhKKgKtfHwu_m`$!0Z^dH=MRrL2Lg}C79LQF9P6UNiAqj9kd34ifk-H%v2t5qFHjtemb1ON}!Qs|ZG}@rXbV3ihSajNc#C@MJRMhYc703&B0sz<vqM0Gabb!v>_44@_LDmf_l>>->5oR24*?!l$b$6scQ~u~Z9cSqyu=YH)2Qa9whP|#Kn}Mk+&Ghc>qbG=8)Vy#jHuO3^&x~uobp8Ot>GCW%HBb?|6Z^GnAz2G=Ta<8jto;WT=ei-J!yS0tlhiDtQW{+0!FEfVk1gcB5oV2%i4JJV41b~FpKTQXts+3ya>E?aZOI-Wfm><L{8IV>r7G>FYw<{xz~50cxO)o#wQ(mLR0ov#?M$%!-H{827YnJDU7^JFwdD^dc<kXeSXwO2=OeyU@J6yIl7UJ3Wa&=H0$u)@B|#0X&D+pPO{KsV4v|p)G@+i!(xU*tVeBtTZM*P2x{M{QZO*s{v!dNmhvtdPhd$r2!`Q+h5!T$&)7z;|>FM<dL-zsrdVJL<yd4%%LZ~nYc$9VGe}ko(O^fGUx0{q`2I?$!-vU~cpruw;aa@}Ac0SN^q0%ce7Hc#s5ZkJ<3QZ>5&0^l#Y%MJ7J2HsR62MC^2GQ4RI3iOU{OkOVPC<zi0r(qnQP<fys-b23-}t4J0e;-gRM%0B5xTZc$TOnh&B~rzMlP?FoY16WdsTrNpimJk=ihRp(%HTJnVW(g2P-r*d_`8{i^XRJ95U1p7jPe=Vi1$IgDi`Q>X_oqhGJX;=aj~N@{Q@#8EL<&k5L)}t9%CoWY`iLeT=3OCXAVKSQfO;UA2IIynsGvd|0Q+%IYHFEhc|={EuP*1Pn*RGx&X40*@@Lapv?ltWhHu(o_OtO<zk>OD7k+BTNZ6*%r3zn6BXDm~K*zjR^uPLv3<L$uaqVysZSf-GUim3^tVsvN$lEHVa*jMK#OmNx9~G%#+(++)q4}b&RK~x@5m&5jx6@t-eQFfvO&rWkgHtz`eF%1bP+X#V3^EAnGWXYd#krZ3(L$c}bY89|tE^L_@+<B8Ko()*)Q}2nP|4MAKx3wT7Fxatdsy^A=XceUYR;0=RM%k|?-RD}o`a@dAx)_>~!S={tEUkhJ}vyk!uet+iJ(j?9R+E>waa%ivY@?)4yE<3}R;p5Cx=f^i;{s^sfPABvYJx?^@Hc4V*F#|a@S!>309#;_a!1i=z7SZGGBP+oj9Y9f104ImeB-ZL(>W@Yju#*E-#l?q?5N~FSwLc6pS+*hjbuqps?T8-X-fo~hliA*UNG>a}ltH_4k*9-9IFO*!E0g|((`W`i_rd0Cr7qF}nXOtY#GC6gjrkC6K7;Mq2-GqPpC0qw-=L8?{j{S-|W~~4*xnZer_Dfr1*3&s8n5a`!gLDNV)Svkc(6m(K7l-{Ngk?k!_z{xL7WslZi#}!#ByW_o$?@33(+-W%XppzK4<(}CSKmyCl4it8qFA_?su8*6JzF-QEm9w^ZQPj>R1x*d%X~ynH7D32NF)V9xv@v{Izap)!=*oD3R>Li@ejkQ2K8b>xvuI@v>^H}XoNY>E#YAJCaV?L^j!p5$k`l2w7SWF`yx#{$jM2=XDjU^8I$!5i2APvBHx{KJn>C-P{EBbDKVtNrP4XrV{K@xGz-B8GBA2b<bttdG%bjRW*y_KGC-$Er)a2Vj2*=EGuLT8+!DJ817(Pgm;Jg!%ozXt`>>DW_uD^^7#pwtrRY!PdhCNcgV9!oGi45nwxtHP2i(FXn7=2xf-vD0bqxSDmSApNctPkI1iv&K$)Gm=rHY#E<brf2+mKR9>WHh*ivdN{o({g&8P)q5ZIlL@a;-XZIn>{BNKl_L{ZpXVVNe8m4wLwSLj7<r9y>;M?W&R09Z*akbAYF7kPYbZEau9%68q_iOCwEz;50h{VS}0HZUA+jRLQabn{Il3hv3(y=eRqfv`ivbPOzXXRy$zrx3^|i#gZGu>(!7NJM`p+9;%gdok8a$!JQ(sH1PaG-h?319(_qfVSJJ><M9%J(kFRXQDZoaFu{VT=m0)ispDY@)#MYj{lSF|Rlyc+y^z`;>_H?kh~o~eOpoPsN@DRwt@QzsC41yLC>fk+L`Gj$l}YldI09!Vsh(Q5dWL3f)cJ1)!G#k3Ip*{Rz0>;#>$W`HCu^(+FK`-GpU_b+F3vjy;BXWaiBP4?0Ig|5lrv96Uk=@;o}Z4kuSy=2vSOI3k8E)$9OC{mQllS6HqGt+*N$ClFw}vG6abZr+|^DyqujO{wdp7zawqC3ad9xV*pq8nUrr1#L|`1F(&6bo;e_lQ5N0k^EtE_>tq9$C+$YIYH^s(hXNc*5MOLr3VREyhbAX*Cx=Km$Nvx<v(}GW!=Pi+|_6F`Vd0;{Uw|8ths^<BSr1#J`7bUZE(TX{Bv`%Qh+f0cwpbe_p2=|r!xLL<*BACPQyO*fZw8bl44ego3QW4IWCTJc?C}6#wHf6QC_6@Acf_8x81f15}St?2}$W5M-86H%<xEfKj`VB!4{xgUW0?>~^uT{Bx1we>G3s9)1)JCV<%|WQE=c9rW8n)~b_OP%#eN~J!U&865234wx^iP1bL@>2V7BGJnjLwPF;IpSZx3LM5B*Y4HYaPy7o|B>zD)WQ7tHFaPrPxEKF;J4(#19ryeO<tvSrV!$UKphs)zkULWlRODwmN&31x~sC6Y>}?9B=pt5>`46#c>XSz$gNpBnnseXb8yljR{X1IZ(A0UGQhF9<czZ;O!^=5R}OUU<R7w>2#@$%SEqLeQWk36#|Vs>>DaN%k57WDZ87$VyODQj;>dY$$5$O4hjdxai<}dS?~DCOmO4{4$9?=-eqY3k&{R`tTvAwUDxr~D)J?`jWi;aEM>-!dbGtWAlD&u_7x?Phk43KsEIa>aGmhDS>+#7SaX&<BGb@V8Q&#&l%Qp(9iMH0kv>0z$ff^m4y!HYV6|~V3vZiw3#j915ajq#gie)j4`Qy7Q@vVnZn;YcKZs-r-t`cptPZk(U_;5PHC>@fi0*FpB@-7qDZASUZluhkvI2R!4;J*HRMi0IPP&xVSg}GfZ$T?7E+?nK7e(_7bOYLC<GBklc$?}>PO%3IH#L~2qD@vM@46bsn};$=n25v`DHEv@j<9_&4s&>W<nBfE%zzVP*P(=Nz$k}EDA|rF0grt(E55>CuZbll1I~yQY*n0&{d_)$?&sG+nDv>0UexD8vkDxCFs(;ghQdgn1_kgFAP1-Q624YZ%J>5&evBezz}}WaR9+L}gkp%3*tPw8;Ku=jrwydiOQ(_CJ4yRCv!fvF>++wyn1%%jj?4XFAr~2ToOE<OsrQGk4S-Q&Jbc~sO=p)eRA4w$B{jQBTkDnca}v_}$g<bQ3kr<nsB0I#L4`DH6-XRhRsTDn?R><O)SXO}XF`eVk<5yj%V7pC4o)y?4v9G-xAD@dhYx<gVDeUOQSU#1eAoe5X+$<D$IZA43<kOw4YdfPIE+p^yYKEBBD!JHp4KG=g@f1X<3)N2DIA0+akVV@=?6cIlGn~^2A19hFWA4P><uU~-wPXl;UN%!s#Ab>{D^;^FaRVI&^SJ0@&0VmEEjn)B^Rm^IJ_g%=w3KJ1YHwl6#pYkf$asYFMm#a&G+3SCujse@WNaZ2#ak4Q}mimz`$cmhO!6@v~rr6zT1JPSlVbo7uH2MiHhJ`mt3T=3trFwj+I%k{IG&rUp(Cn_n-PN^gkkk_xVHxA%qFX0YPK0JLzCSvtAn6C>27j!<kD>NOxb_s$!?#JeGV@zQHOO*JaHJIi*u0?tnasELu7+DS`awgL9(`nVt*pf4!%oIk2k@WcmqEzZtpibBJl`Qt%Ze+7KcMD|pk>vV9|#lRIg;1sED&^4h{yY?7@2V=bX5HBh8*l>Xbm3FZq6ThpMiS5_$Uzfz093j4;ZXY#KnMf<n>^Gi!%n%Uy^*g7q)g||5X2#f*_m`V3qNIik=JzBSE(WbY4Mie+Pb8-$GB^MK2p@T`|%+PX>LQ7&sdD3yCU<ADz*_*wP+PWuOjGPb8p%&zFflu&YtQjyJ_61Rkz~GkQLJ2YLSZME=18y|Uirr=N5}3X4oo4)_fhmXm!NO0BgJ};_NgiX1oIH}X!`?L~2uU!3aAQ+W_~f4KC6_KmM+0(H9K<Z%0X5wG1qTtA+HimjE6t=l)<HaXQ(*A)=vO3BF3<a_zdJ7lM!@~mTN5EE{s-5MNcr-q$>-+<Yazm=;s=L?Y@r=LT(yCOn=(ud!N6+Xymb0j#PX42bjbtQAm1VQ;@wi>b4|@gR+~)LOT@edF6|`CZ!-3HT^eL7GSQlIQ9+E4M;ho_QFd0$lsaAdKOjJPIJDM>osJi!t!3aaVbqRK@yCmeGTGqL>O|ZBz|!HJ2a5|EGj>yFh?qTCzzd~#`n_;S>4BkxBZ%b<&|(^xOaqBXZq@9~pT`MYX)pJSsyEka*HC{5vYYSi%CfBmvLF4%ZV-!f0MVy|9w%3@{Htql9=p<$@!?G$VI(uuI+q<@l&l{97dZ(U4xT!$CS&FNNfe*>2SJi`cJvES+lHvYudC#rQ%FY+J=(~icb!99BX|{<)@smLVAUtq3gH|Ht<$^~&*@p$kqk@$3V9$GJ-}3P8z>r)9RLL8KM_Ig6vqga=O9LVdZ!wY{3wtCr(|IYK!BhCVnW8Q$nNf)k#ETVMA;-k5Cn%wC>K8givef>mZaYorMB(#>v&!tWZSszvDVIze&{zYt(XwZ=?hh`stCKc{p?vA<2(PI`kmfV&c3zZv-R1Q`v0^UbF#GFlv+ADxJ_=mu_*tS*nVH%7pri3y|uRSThTKe(=Fl-m;3MM(6`F9W*uC6-b^mjVEUU(WfMhfUAI1`#TZ5sE6npdpEQac)dI2zG3Q_U*xzTJ71P=ER!psGt-akKzn(&U{--4r^$L*^!#jU^DO7%M(w$TjU-La8Z7%b=Q@=_~oIOkG71!TDC}O@_@v`pqPR<JK-a)#5x2-gDSaIJkbxUj8`IEAwJ`EcLY%D44Kn_p)=I{DoKw7cFHJi@PoVKi*m^+eEO>R_7n?#Cze$+a>={x7MzFWV&PN(#5=Y0D)UFpx3HZuW11aJf{fF}^b2Uq)SYQJlrmLPuOrD4N|*fHHI+y?|C5G4rLB$W_suY@CF+D4~R*QKolc1hH70B)v!F>!;%dvU|WgUaJZF0aY^RxcW7C8=}KL?rJN5)uMoQ>knu?PJ+a+K7seRyuDhAs}fBRGvtK1}6qwUU!hvz7}oeouX1`gRRRM<a=P?zz4}>QjJ!frlCYEUCCFH0Ry+8QV0~7aHo!HB(DphL<%aPL?h8GsX(w6j7yuUjy{o#6}Q6fPZ`Ya)Fr5tg2_k$&!fF~+{~qJr7~$P9Z6G(gq&0;(e{a^3X2CKai-2oDF^}G7a3Xb0X;wzw$Y27(zE1Rx(cDMq<YavE2NT3$_te=kF+V!PO6g@LCS3ENM4Fa^{uoKmtaeAEB1ORveuDi+DILXic3W(fnK@_rY`jHlEVBiC#$qk<yJy-&gV9lm!OT5x;Q`#c8wlDLwb0?c=CZB9vLVxYJzZv1#^NqqsC2LxKEc4K|ngYWkyntwJCl8mNm-&mu?9|{U5ha+cH|#gc+WnpvUxL9V=No8W9FoRNx#cQ<fT4BQ)o9>O>h^G51?Al|^XUGA9fJ!AzWcKb@y6j$|y|jR2rnur~RnogDj{c+#>`N@0}v!i>b&ggD~F0}DVBmWNISfgfOuca#l^s{@Hon;<|+uUG)JZ?VXAmd3HSv|!EEwRRdtj4KA16hMp;Ya%CFPNu^VAV5kNZ7dGfiR?pli@<1-aumN{##oBxrR5x0iWN!XX6lAo6op98f&?QU1}qX#0$Na#j{JlelfZ$91CdUrFA@eHnfoRaWmcUBMe6!<X7immzHhTStxj3T>g3C8Rw<*D&es`FhSra@`keA+mrwD8UMGDiKgOPU_I;82Fy<U*ZLiPCILMObnf;@sIolX7cFUnMqj@0j-?uos%p4hSy#`)RtF72pwDVf`5w;x{j;#MjSvGRXG8ay>EVrTFWJ0rl6E!Y40zm2R>Dc2argSKU-UX?wAu5YOU7xYGj8(HFrA$*q;%PD)E4xrL8!x-qrbA|$jCZPA7isEySz9q9>dqo(MHNQsk`=r2CP;~?XFUB<NprOl<NR)Ot~Jxg6nk#>uhU|jvvv8_{bQxAlzLv?0`4)XPY<0GPp=;;sYkWd&JXIL`MYXweQ%x8F|RoyuQwSKER|uY_Oci+Y8eRy!&p3&Otk2=_TImq@jFar#cYr<fJ4nb)0r#9m|u)bJP$}9ZHp(qmR5UZ^rYGT{fXtZ*kAYAGrzTONw@yDT1?K*tj2iKhCRS9>@TZhV7OF_nJ)kO)BH{6V<oF=d!E==iCa#2DNKyZ_Z7z|mR0Eo+J45VT6S}^zylD(1VRvr=fMX;fF&AfMf_5xJQh`mETll9gMN%JFDYoHP*AY?hT4onW=*Wvqa<~ad|bMTju`rQP*BDmkju~0jx(rK*Jwhd0RRD`PyiSpl#1lRa4;H8lO#;@1Ek`~(+f{V)KDo*G%%)|VusAXzyJUs000Qc?BweD8|YcJ>@<05%Q=1rmFs6fPlV>gp?Q+Rff1S~<eStVdDM>r^GW_XDfkr?yf8;Bke*?oHS^pegy3RqazT}A^W-nk-`P}D4H7t4h5Jq2oV*|OL-}0-K}<4fitfk5h)|%Wl}9T1v`3u<M>)+1Kl3K9iCO6kXgngLDOANOgc2r4b^(>1bfVOP)p@G6bJ)}#l(r&83#|q$Hvg?rG{qmR&xCTecoo=LHLn+q{z=S*JIUNAb(qtvBLixI&l>1ZH1+@0khg8@8FRe829mE|A>1G)WBt`^mx>(7^}tfdOCHgfOVJS;RE?lImCB^lswqByn0mY?3@z!QLlF0llbZX<%yJ4!?gdpH?ptSvd^Y(n&mij^5sCwV+_qija6zsjZ(>8beoJ;Am+#sXQ%Apm#vA7{rRFAX+Hl>2EC0`3I+p3(1sZJ448xu&z~1CQ-3}|XF{dhZUiu|4#>8Nill4(x!97cm`IToKYI4xNxWc`Ok19$DgJ*tLKhQ)OiJ%D{!m-k_9gM;zbm)WPoFYPI!|faUIq^OUHYR{|PfuR_X+R&`5C<J6;KOPKIaGg>c7rn75V!krV4motTGbeWToCnx3AerE_DxH{Pw1D&#=`MS@|e?jh#G2gicANqI(w#Q6IQ0l5n<vY@qhtVR{xt^kS!>K6xxWku>b3dH|T8H0a>7|+|+O<ZKS;huv0kd?gjTm)o3jXPUGpvPcc{C6wY9~Kf*zhVWu(=F>ZZ|Xjte}oRVy?-dvwD#4-{Yj1Uhf@@l9CIlT{Hw++43(-6__5Hs<ddRliMWX=e*YhpUd>|gSH+sU=Ge=b_b(uo<=e6FY@-of*3tOpA=Ze*b_mIf4}FJ-E+h6<IW3v_sFK6Z%|1Z_al>0lsJHVubl4OJk#-W{ugCAfEFZ{^-+#gQs3#-?2>a?Kzz1XJfi2`UI}+%Osn*j7V25jqf$apzOtmVnUGlVl}eNf9LGg3j<s@(cC!b<`7=QJvemr4`#}8iA*>OZI|CbqpxWsv;#3so>cnjbNxxrl>ev5sjcUS$Tx=*p0Qw0bG@y^35!48n@N9yO={EXnVm42PPZ94SUDG`f){}0&YoyUQH>D?|798^W4BCzPFiYZ<-_IJUsZ0aqNt;(oJcfh8XZ>mO;w^*%`56i<4t$eCrnQdL=K9I6NR~1Nz1HILMmH_2eMRKBAO<9L&XIV{hc?8K;JrMKt8t3b*DR>vI}L!1)hvc2gIX{>}S3ImDtw6(9eImB(_LH)JACtkEbSnBjsOP-Zftsj5G#26!s1^=O$KUHiqKikTPZajs`BR<_Mmi6HKIji04As&(L5?-q10Y#PPDEHf3w&e4i+D`M59Do`c|geeJ37g6$}>Krd@C~3{X6wHW+Al(*lBbDt5xNbzLSyYhBWtPL5IT)pCiPQ-iqzmYQZ7XlORNCxDCRXHL*~SbI$^Ya_(vsj@Wndcf5WXzln8d7a3TuC=t(@6zCNo9cC;oxTqTHE0r^{@DSvmgqm3wiJXNmeg{-}-77%mFV$qsWh47X>INjv1P|2F_!A}deRT7Jv=bx;=xLPTX%-Ae>d<6-T*TD>wpz8Od<OVuf@&4DiWIeOeAGSFKkL7|~!QWu?9v@flaw|MX5c2!B@F#2fBs~)Xo|C2CuNY2p;hX&xtTLQpR(DSjA@X7QA*aC(xEugl6--$^gDG3sU1ATcX7?GNcgQN%hvJ@MtW5uC>+rp*gW0jNM7sVsE;LNiGjej^$`%zHm)>0ArNw<oAL`6-`m|w(aSFydZr_-bz#Sg}mu#Lf7{<f+tOXpFL9kLI86;%$Z%lk}Q^g+jT2klx6C>4fD5k-yj7{uK6tSR^o1e*tDQQPaV8b!pTPW`Py7~PIZ?fTn8PqS46_G&6CYgJTPi@O%EIch_#L3|&gXE_AYpb}7UU)wAU^~N%MGwIL;HT+nt2;lhgmX{)CdRis{npI@wFocKx)=%m|e41ve&8vr>0f;lbj*T|Y3x!8&QkDxfEtPjwbWHpjYB+%t*Pytg!682gPoqg8`=_U=b7MPTcX1UJC?@~j-Yh`?_Hdg=VjRncHv!+5&<m`8`1*}_7<&CKxhn9)F=iG5tigE5V~8}l?O`1@US5?YuRrZB+CX<Lh<-dllh^us642s06}(Vy>~1liz%>Ok(%S|>2W}+70?dp;h)!wjJs>^95Yx-bt}14UT>UtuRt9#aX$3O`na*10t4b7*^RBW$bpUW9qdXWU(I$OBT)iZaPkVwezfXwlr?^w~ZM<-1ClB!!ILkO+Kou-^8epz<lg<xvw>*77q!VB@2(GZ~K|kz>Of^CkAi*&<I|gmM3Ox~6Qc$+jU}IPcHUC5|4YzO>K1oOSg)U1q?(^<Q-O#(|ku|$7&}bgBO2Ih!LbeGL=|j*Um9aTyk>##zO34)wPEW3RLe6SRvI9aIjoiN!>}2sddAWWNqQ?Wfa?G4a+N9j0FHTZ+rB8}V0PvYaQjtB%5KlM6s+a}{>i6Q{11k(efSd{@-*A?5)@~4*j8haJN}$^GYj_Ksod-nVnE=tVI&d$w@2s{84L)Z$9!eCdX=2lAaAG8bD!js!&pWuba$tjMHmMuQ93}%jkv2w%=M)>}<y(ey2u&v74k!tKrvID%!(87c&`vLl<(xj0ED!QKaR-SesPqnps)dKMVMk9C?2#*bDfQyS5%9DoF!K)Cc*9!Z&yoNl9cuw_h!rJj=PaE7c&n5dlS2)y<jX^Rj`a3Bkvo*vWY_?3HgS@fh-W)@tF_t=MGgZ5;i;Bd^P4IrZRF6dq}}5cTpkE^2t7++8-n%Z*l{xB+4rvVW2N$8L2+bNHJ)PUz3`6cNulUC1B+128~o={)2#eUgQ2GZQ1jGVVgV?qya_S{=hi&7l>~k^{ROGjW;1hBK*>IRu6bVW`h=ZcpIFe|y6)TYMcRY%)JMpC@Kse&9EAH;u)INwS;1;Fho}Y9*3xuPcsz|rQOpsfYScwsJIA`0N*Rg8o6e;*afXqX>_Z%-uY)_MoIux&G%li(plqAJ_bVkqy(i<LwZ<p=UeB!@ABuctqN4GAZkVPQ48J9*6%lZizEk&vV|Y()8~?^EBruN!{VO?}m_N3{*rPpsnp_;@?P{V=v0Sayli?*1Bp1*E3b@5yvjL$u8V$MqsLS)i%;rP^Tary=khz}JD|#JmMiU~k#wCl5OOI-x)zbM1x^XF}4z~T_^oBS(*y#h{9HTG=IIN!LG+K~wx<=pu?5!E>wd5S#ki*=qHGi;u;ncX53#l~$c3%NKy;F#+d@=>{L^ClG)~-(8yiT)v@qupB6cH1riCf7uP#bpOr-;ajm9iox%njs4j8p_EZT!B7_cqB)5V!J{3?>Plm&qAai<>4#Vy&^2N)lN?VTa&{RQe-sILqatO_u_lW<WR7GiL;TQaMpV_-2d!KsGDDtX_k2e{5#U;|B<NsTF+Ol~c6bBB;|>go(p5gvF!xm9uj0o*C*m=zWPuM{r_tEccUoLyfGJ`VD80qLK6D%~M0&w}#k?vKtGkV+fL$P;HKF%slc}0NaYr1QtRsH;I7Q3qr6p(7FIDHW9Z6cQAgjULm5k6Bb{H2t;jis-fo1ukSWqV+4>f7PB^MP$px^+&T!Yn~0QTkTZJ}gOrShd<p2TH*{vfbgFQ5puMULK}5kNxWgJ~eGQK+vOX~p^X6os*oCSUZH08jcMj|Lsvz@XW3q`I5$9$`-F&qE><Ya?T-p01?&Kqd_e*Hpv}sXEu`?nOjkp<}JzuAX353}YXE;Zykrge(uAce@#Y5YJ3<HIAfyT6TIu`x~8eFc-(&}8kz9148Z+MbJs(5B$(Be4J1*A%2!+c5*(&UQ#YX6Qtv3g=~zfp6~zu{HgqW%VmR%7wCiHe5hG!h9zV;Q#`TpdVPd}L`^@7N1ffCui}K6Usk(*;5Vf(4D|*z|MVuANZ&SIGkGj2z6)vIi1+%e3ZaAZ1RVo(H1PLK;VvfQ5)vZ`ABc7p)z+4kt9E4n2b%u%r@)?4vU!B%oxLKw%uBC3wyEG_)4#K76V+Xj#)HD!_mmlKmTs$$kJ&R(0M`7#|ImiGHhZNM%xtKf<RjkqR~IsUy(+H4RLX4^Go57}dKS3Up%x|2f?Kp7szSbTrU_j9}1KD|VcMJD#%pg!CQgpHcv|Lw~NgKwc}&5<D^D``+z9^qD}QfEXA?0J>2)qjj)?7*U(B`_#nj&ZCR^zza_~NTp!1)3rwRSAQLg{hQywI&g8Yg5)}J9_aatoarA-L1p`q!bfZjTs~wtkWK@nyNU)kyYr#AJQrQ5x<z5T!VO^s%+{c2)0C~aWuDI1hALYvgbYw{5Vs#|O!L1g=o2;Uz)|2KDLR}Yp=9ue^&~JZ*5$A^3R?mwMjdz<T1xkoLls=-oa%ll^e+L?7Z!_;#-vi>pnzS1BtjbDluhcQqEbnXMl@4IolH2_oV^Suco)CBPH2GR1#utnQo-k0*CvE(0`(i2M)YZq*~9U9`7SNO?)vMLCXSMtc_FMVhdbdXnT)vqUi#(VMEV)3l5ABXsI&$Fqa%eg6r6gq?EG^4LF67YbA??TY_k?~(jU#({kvy2;IGi3kTOUP86FT-POjE6Df!<sHM?td;AK%PS4}Ko?^slUh^!U8Po@%W!VbObZqK}4mG-d%=Mlh%MD43BGlej|^p6FJlX(>`g&t6@r3(30KGfy2u~UBwC|NR9T8Q=>Gg%>V07;2eP_{|tS+RK%jGuT<C8ZVbj~<zu=ToL5!!$0D;>9iWLde(2?7v;m4ebP@M~L(9oBZm>as^q5yB+t9_zebgoP&#5&FK-$>0!b(rShKHE3<#Uu1vuH?C0mEUC$Uzv{9$esrh?hcC|=+-P!&!r;e<RMT4N=p}_uM2+q+CD`Qtc_#VwU-2$9}2yd5KOST7g2H71#*iu=x$uSOolZB+aOKGvIGzM=ee^p!eSiw@6QUVKgy(r+0qOu%z4S4+D5VMTpth?FYWcuskfA?DKT82dg*&Zo<lyTT*Z^7?AV2e{wM&ly{W`wu_o2j|5^_WaK?^;)&KviYJ8EV)|z>mlv*RfhUg2g|mjnn^f0VlW|VGMae40O)f>I9sK(Mw<|D{lb2%c#R8>zYv3w%ZV38^XABK@KUB=f@x4S1nhpe|<qm8~V=S|7I$c@!_j<&zsg${gTLAP#&#_w1$mgpH6CUiQt&$OUXUvwyFX-HXjU0jv*c~YU=x43_66=uj{_pa9X&tWtk7VoJFEoi<vKAt=~*(sGCR<N`egwCIuxMlSjr7>M$MlDR{wDrBLPkQuzUJ<Q$Du9(d+*wwr?EcJBJQZv2Bm=Y3fvK`GoH%`eeQ?0`VthU1Miz}yR)I0}*OpORv6(R$mq86aFEB(p_~8#lvxh95c<>xqf!=CVWfuHdn*A^qyAlMeh~YMvnE&Bc>pkA~?PqYO7GAV!k~YvJ$ij53)rd{U8c2pAkDZwy$J<;-C+43looOOCR@#lVQ9D0S<e5G1E1@Ag`g_MJJFu(t|bL5>kPVvt2Kf;K>j{`Y2Fpv^|LNPpi~Py*isvfpR_`7ym+&%GPr_+7`)&;w=&irm6z1WgQ@vp1*+%d(Og;&FzD;qzBMaD|b$*QTsCI*PX`-jRP&XuW=hTc)3jwrT}T=d0BuO&Y)4`i5kG<|n3VGmm+y3@jqx@7hN1lWT6W&;p7{`UnDLdl2R}TZnL`qa~yapgE7=((Pg_aMe&Wk^M0_P`18xbpVNA$4%4yt}Whg*<O?qLxl+i0RxUQ>1XPLzZ4w7WXeG3URwj7g7>r~9&8tB7XbcPGfJGvm@Zf8MRWzWHMM*@-e#X2F^FEuPyWFGS<o>umFLPeVcwx3XRc4OMP7r1AZ!O|gnaq6TQzZhE2{cYp~A#B&Th5*=w~5)Dbx4yvFNF%-lqcTw%w}36`BN45Gn+doq!2>73dcRa@>%ub^?tCxWb&4a@{HZTiKRH&nPnijE~U?kn5&eHE`UQRU$-EE1>5M$qr!A;i7vPFDt3VBHL(@RmIHr1}^K?owPP7k}I#LhA>~hOw#3q!;S|YCkUQ+MONh496c-~=N4SzB8rXP=`7|$@$FE&6DPZ{A2cD}?wc&H8T4KWAbu%zAFQhh@cz5_kP&|)9rsC$WdWJVkF<_v$6}t_+aI*_w_qTE6c>L85l~m~{Bwk?Viyu3pM?QVsvwKIXJ{nC26oJ<Avc!k@+C9)SLz`v&)CV)Md_*)@O=l^vm-Co?6}vWdbCPnXQnXLurAl$3w?^fDycjcZ;>;X5tFRYTZ&^r=fnEqoqcxHrq!qT-$xh3usFa8+_FWZFdK0^<l9*n58oE?W@D61Q8}%F8zFyF|0}Ex4a5T5dSl=jm77RvD9wE{m2zbz&+7=GjYcV8zSaNv-wz$Y1*K;Cw{%IF8H=ok|77>u2D%Cmq4&(D&MYDv^bEE5gH(_dzUf6D$|eDME>o@}BkMe?4va@_uT&F{s4<fzMM5Cf1EN$6m~NbyO&gpkswtAOaNG$o;o(q{{zAJYr=aLnV2Sdmejhbkmp|+-T!MyyXq45roItb~BBJJP;bg#Au^MKV6-Zd8x+8B-#Rb&b2SG~BlbxPIYc2#E7F`LtQkEZ2L0l2Nh$Dg!3+Jqe+=v(3lx^imq_VuvKg0mD<g&d$=unNtu88A6CFjAWs2_47)AUYBG&CFJ=)@0FiL`UN@VKTh<O&?wK2WmfbZ((Y!Eq|5pphDNZpQG(o0@)=t)VJkiu_!*T&N07j@Kd&qQP@wC<vN`j88Y>+r6kCMuJ?S%!pfO<IqSwyN^nTJn<_fow<<s*XM`1dI*lr6{TtU^Wo$)hB!_jY*inB9O%OV3Aqc5YD$s-3J>&sOHij9n}!gTp#7e4?!qAhvow1EPQAMSricNis^JE4e$Qpl*6N4W9%^Iq&Uz0^GZsQe>%0~xN!YRH#{BS(hzn2kN1xTmS(ST*{Yv>u(~okLC+smI9mLfbS<UhVR(XAf>V?A4Tu1?qSR^e0Cp$(cm<>Zh!_(Nxz3L7z*|goQhiVgriB0DkraQn9r|~NL^M-v(oS_duxhDeaHZ`PPt5%Z~{j8A;>x`r>N@XtT{4L(zMeku?!`o1NeT3ZuOLhh=v%Qagd<}jc1nFyH!ezL#L=vvgHI|~iF1%HGeu1g27rNkY91mgX6~nf3xzKb%)9w1a_1)GgyQtfqbRE#7D1=*R(W)O~Imd|^_%p(p@<2L70pY1kF`S`NKE{j0ygaZ7+`@9XSW~at$9gRZ-+1M6lE)PkGryOwK*Tggka~}r#cOMXkAHyBVYOo)SG5d5m<~wJou~oFD2w7rA%MCd_~rBvL&31QK4879zp$=WtTvXd+V2&IkK7eNPH2QOB$yG_?vVJ#j8#rh1kNh(4TM=3k&i!}rjah+gn3mQ<3?)$#XcGovL+jVW@l4d9gH(X4-#3B>`q;Qp$Hs@?)EE(UV@-_ss?(_pPr6+zapXx>&8{WTVc>{B9s1Ad$Yv?Qh)nTrg*CWx29VIyGPKHDW?-SrGbzLoAj7aqzZUneAg+!RN|bFVT&5J$9NJQWy4L}l15S4$`S$xm;@QCjw_QmAiZZNnz8;maqb=iDE5;dO#0S?5f%)MJ%vuJvh$bdU{HT(fhU=o`~9+AqG_&+)ViM};?S<@;}S$TdK*FK`7q$>IBC+&3t0y(`5HEEBrfdokSB@Le(H$YWn5!~`Mh-{YeK*Xppbp~<ToqfteycZ_n%WeAvm{2?L<nv)z(6|QA|S9wF9^6JV(eAdpAzi=pv)zbvyb4X@qV8mB50B$AGnN(Ye%%`^T%|CBp(P-rj2Opfz+qgA>(7K{RuwWM_?}mh`Z5ETvl4)#dm|+q5TL_Z3`@Y=!ql+q>CCZ`mMkU&X#9D9X?z^2K4gMCK6VHzNr?jk*LOuZ@#_iI22g;e(-zFxw(*3IuR-C;&8>akSF=-Ij1dQ4<`hdzV)6GVF3GpM<K`;BbB6O1{;gNrYmbRdON*+>pcVRzG0XhjhSs`Vam8QrrK3Js5@~ef7cBxIqZg=q9V1_h~0k%lut*&>;@tz@%+##l1Eu7w&grhW{C5A&F&D{P)zFxlz8%6oJW~!WO0d1zC7KdxZ_gaEw;(2Sc%DH4ZU-lH}|k?3AM5)8RlOG!6^WQa7QPHIPV~7}J_JssQO4CdL6bh)}envINjl%O9CiH-e1IJ%T}^naw90GrbA%D}<lwC62oc524PAyFMm_v!qDWY2w72fP_aM@ThuWk%wX85@9@pxRkm~6ii(XQypLBgFAp7h=Uw=QPsOpBvEs67y7?6Y@iIlk-Oz<2Z<s8tyBk-HL|JN;4MwbHTdwz(UFJ#nQBd1>7Jw3FZ2C@qz~&#FtBYub+V8{Rc6o3-(slK2R^ZSo=J#LiCtx+ZwNA~ZR<Rf2&am(Zo7Bk3{kla<OcI#KLebKr3cdc*0!r2#{6ix5ABXHdlxDITqMN?=X4%Ce0f<40|KiFEfIo~HXP8qQXck^rgaXK>3GC*GAPJakVZ~cZ+-Qzbd0#VT0tPlCgh*FVU(n8#aA+M1g7zz6AZeVflwR4(I}OqctK5hme-~b8Frb$jgUU;0A#1!GxJlR8+Y6TQIjIA7qtLj<G!*LG(eYxc}Xg+v>(rS@1(PF19+xgXmJw$#aSF|$EXAggs3tR&`}u;dtnTcQlk{&yF19d!xvmU2AZig=A}E+p(+J8n!L1Qy6x)8*L{<qWgeW9a3bG}0%9J2wobDUECf#5&Nl@kgqbDs4q`(HvaJ4M+@>u!XzRrSluRpSpQYhl7Zh^}AV9Fj*rGM}5;qk%EKktCdB-&0u}UXQVAw>$Y|4`R6Rg?G-QHrea1cE)(^uNaO;ne$*0rrG0JQ8p>?$?v*JaeTg7^;G{VUGbGt=#ou8MKWJyL@4a;)$6(pK>(NCjs0wepB*z3Y~%T?Nb~0*dx93Z7DfD}mfQqOe`$jF?~w&K=j7H%%Fn$U1;JBPXz7s0V0(U#M3jk-)DmZG$C~K?l|Czugd*^v|3PbHEu(*?T9-Ol&WvJzzo(=w=mZU6Vb4q}F2|ri7I=tu@rIAZygX@iI7~u+@yWt+G5^;4pXi!5HIpe`u~J9zY$mXpG(+mIKR4sa9HCM^P#wiDKKGQ2^Foc?+U)A5LAT`YaS-S$?V3YqUftgScuQnS=>__s2i=1spI`s~d!H5k&4tzaIk|$Y<yLO-q~>?_T|nhAV>_v(NDTEBM3vyMkAZZ^P$3Be$}+QZwc#dtC4POB5I%wyrL4dNd!l)XJXTdLQ?~jcZ~szXU46^bE9--D5uY3#HP34SvI3)uk8AVBKdSdz4|m8-}VL(bchVB9yamYfX{nX+8YUufkl^2JvEjMXVda!h!ve!91!6j_sqL?>6vAweuA?aN0Fg3v6UFgwK5{a0nz<&x4Jhxk90UcoNhAP77a`O6*O%yj5%T2SLML9?zn2HqGw3CV64C=9Tgx%(>&>-gJgD3c%<h_L5y)-k=oNur2-R@67XE3JaIHASxSBt%2?w9AC4DC=&w7nbOhk)g=5~`2*K^%|~f`<?S4p&1F&wpy`Xp6u@szOYR;5-f$`gEM}B>RdCN@t}D0>j6!36__ZPnuseJB)|s$;^EaqOGu5$ATIn12LiU9HV8r!cyv#0dYNY3IxlW|x>i|2^fFS{B<cbpo?0)wr1S0&&IeACQ@h0h(hSj~)iJHw*maxsYN8vvL($4e82%~yO99i3kMOUoN6%fPxDeAbSAWYJYti<?tXV;d*Z+PA^aYmXvy%OaTfptQB+duZJjWoLM-ggm7>HYmZrOD6pLd@87n#D83ZqYun^;(&!&Q|Z+<eQI~d@9Qc8ch5|G->tIUL}4*mUo~p!BSjDriiNh`P0TBPjC3lNcr0+0O46bya|H2xlEy^Vi-)My7|+0sL-8Y=4yGksX|=Uy!r@204M%iUL_PJsuuZ8huk96;SAUV5u+@7iuETKdWsa538a8kULOet0%^T9|327INFg}g7VR4AL=tLHiNiRgL8((f9Q*p?aXWz%of@UbR+`e@8&x2ym_t3lR+kPaKQrXAo$hTZ0N$S+0&bUj&3@I^riDH<;;o`F<IJP5is&%|i!Sg3AC!_4rvi;S?1=@Cpk-i0zTLQle3<h;<+(u)mZ1dXP$QAX`33W@<rf~V0$c`c&T?26s#bq4YK08<0c}L1XJ+3eB}lgLnitprvOz6C65{jyV=qkd1e7bljp+}kn#I*TzE)&<2!!F%1jL;2t&Fk3JVex*+4ywIv`06)li>4C^&Hu~Swj^UaWi?qgBZA5LcR>rs{kECp}2Ru1~iuPPm^k~Oq(MRv2^5Rx3HzEY#kAWXnQlLfza0=rWC8KohSL?qj2Ubr3QIo$ED8;GeLQ*ZlGs@lb2&1LJg!<&qjR0Tt;BrF1+_@3@>x70ow{tqMFB!^#2FJr4&90#tr)f)$fzt!6b)0b=X$wH}U_RL<A@jab!TJs-=dhduZ;|57jr$F)I42|Lq>5e|n!pR#J?tg=y_d85~h1wKNPh#k>kyZvILtlG;@xYV~Yn1&4PQ;+s3$BOvyN>Wb{mHGr*Co&Ou9bk8#p%j7lmAFpCp&W33WT?#@(hLhL_q+WuYG*#NN1;ouxXrX%5mN2c&M=8_1BInL)Yt!K!HF1Ch_w`O9J!}gVCefgK2UFwsY)uZ2SztJ^I1Hj-4fokV%zwdQ;L=RFZkshuGFm<KRf1#+_IGQE0paW<5yyz4ZAchBdzuOn<T(>nH#l4T-^KDzh(7i0lDvDTN=0q-lh96KPa*5`Q|?R)TQX$isW(FF@>CiKpR)O@4T)ZvJysGnaGI=ws~NJatv!}s5{Ft31CI{7X6wt)6&QYAJ!e}4=}wWlz~baXDg;5ZzZ26^f?hViAHsypkH}zCMql-4tl2VM6oFfVbM#vqCe~?+p{{A{=*G}shI1+cD&v@Fb(_%hJ+sz(oM<FVEHWGH3!=mNf@FXKVxlx|DR-3W9f<&;$JHoObwsG$b3%9tY9f5TCT56<VUaYOb*Wkt%X5i2P39BwgB_UY!qU9%al4C9AP}O7@W35T{k`B&3EN-}X0nk3BUg%u5^%J3g4c}!$BLu8uIY3ki{rAo=~W`^Zr+<mR7s8ovWgkXiBO-8S077h|MvU_6*9Z?o+A8DFICv-^H&7-m*k>va3G47$5Y=7AJaA-w%kcpi9^VKYlo%<?v~}0-?i&!3vuBmnHKamaMZsN=V@*p;3;_!FnpfI!nNeRMf1}0xd!Z0IC{3s@tMi<1$b#u>P?Qsi(IJ?#&<p=fk<f@RRT-ht!3ja2AnQzF$9|Q0_?sVgC0y6tBv*_Oz$Uv0BH$ydEzN>l6lV`YgC%;0))Dc>HsGSDkw;#>DF?~>sco`k@>^kv|+fTaUA9m&7Ax7;}UZONAd4XdXjrbClXz%<(a5y#-!oEZp7~Z>`MY65qMn(60RflN7*Qjj2G*)p)s4tN2b!+-6Ye1OtP}4-Qgzc`lM^D;s=R~gw4B{8HF;D13eNYohSM*E46>v;1m#Bq6TIWPB}-EGcRDFi-p;kD_DJww|TDi3s&)Cm6co4;uC$qkXf3MX-5qWaDcnUOiY2EcKW-6uXAe+F<(x|sik+UBqz8tfl9)!e+{geEr=7xWXxxA1MDgU`t1-bOVE-yZ2(`KL9S+yt8vJH>ULBmB8&(iYDR>dS<`F}=v$+O0jh)k<C=vVwgOi4pDJoa{MV~*>RwveJ0rh$B9uex1d9jwIu~3(mI9Ol-2y0X2;_|>3+6y0kP+Q!Vs2@<7)#wBeHfN7*Ti+~E^83hRD`lm`+TA_HSBH?dv=sAM=ORc;{%$jJ)lf`M%O+}^L$rxYl<oMrZGQWb2_3Fos6ZVM2PxTbwG#?2`D$xX5;=YO&eR%IHOCBm;IOAEkVB}Qwtkq^vWm_ML~b~+4WpZW4|x%i$>|IlJDCJjhD+JAAN7PMZ$d5EUal9)Yz@8j&y!S-J<&AyR@)dl|Bp$yK7l#@A9aFNXh=6ThDh}NY5gEN$G>a4aL1Jn6`Jf6O@n6Y9}$R-lj`jHD&`Y%B9a;_jMg|T~f%g#=YYg3el$*b}S!II86&nuRK^oD^!}JyW;luP+l&-TIrFLugG1Y<QdU_lRjBt`}0@1CAH3U(yN7MJ-V|-7_X~3g!8(3(kNd@;$}~1n)QEH-(1p!@N3pW3X$}cDI|^hx0pK1_-9l0U>lnoH_Z}?N#**)Dt)<%3eQ)O`gY&jHagnAuAbC0V(vM!kCy`*k`LAV(Ke*%N+0)jf1t=h914wEqAp`sx;>w{VL%r)2ZVj*vr+6%#aydr#f>F%W2cdLTC1M0thOwtg?=Y?4w=+76^xL^iW{hH{d6+dwUVCkNzG~(m{9BME|qm3un;rp1>$_FhVt*l+NYYXrJdlQV4LY4a@XCJi&<%S(VjH&#IR-sM%Pe6?ZSCEV^mz)N`E|UT}+4iUg*^-3v0$)ees1t6eaRr=wAAmcQMZjg+h-#uT{-q<h?Z5aaPzj^=Ws^t?DiZYgxO1s0u&1E<PpAqZTzKZL_3GI-zkjJ=+OP2oyEgnW{^=q@+Eqavo88m}Ns@Zq$;6?mSWns7}|f)guVG%G(+!9S@Z*l^^;@)ZVviiwmFOPtZ;bZ8s*G;5+GdJg{Ceem*>T?#pSZr1E_P%8{1OG@_yo;F|GW`YMg|da*NSq*r_R{P_Ieob$TgM!udja#!nia$dg6VJcnH`0kIgr>RT{DX9de1*S~LIzMw=mtX%96eG1(KyF*<oNXt~P|Fc%ze`sC%X(X<|Dtq7%C=c*WrYu`o$_s4uM+yE!OQ2z6m2AOOq;PY+7pZ=MT$-)Yc1-I!0(Ie)B?d7rR3?gga}(U36YX}z13MkKln!(?TEVgD)~}GF68h}_wswb{eYrA`!251oqGR_O)t<%i3dVLwZs=Q-)mU=*h6Y$Fz87PzoI4?EL5r8<xUjz#@f@(_cm#oT(dMBSAVi>XV2};$V1UBRJ7?Y$?^3d>+vNKBO2a*uRWYe6DX5K;Gz+{YR_wms_a=uFM=?NvJvNESYv8noA#JyjokL~l6^gOqMJD}@~-ae?5ke1x_cI~BHPq`e&)ZwAPp?QfQSQ3WJ+v|coH<>xnv(ivJW2`)UY%5&VFJXrMV~4bYUD%mo+rzl_K#6zgzvn<NQ(CeBxSA1?b=O=aHmog3nTtaW?CApzijdy!01iWh=`ouJK*QDxFjkj_voWCx%{gPWhLoT`NZ79&v2_S#`cv)h5k}S;t`JlMep>!|seKJt@RSop#elLXwY%Ryqb_F`9cbsUOHd?Y4~zvk|<QOFXH{Z52yJ!y4GCm8@kYt5;Wf`HPsxGeHh^xyZMK_N|Mcm`b>z0surDADwbzN=kE9%7xbV&c($4*J>yl=ro*)ACP4ADy#WVEgN|{ljx-Inl{1+>m{MbI^&Er{$CbO_v+ET+4;2s6Fz5S`)Bgkj<*!IlK!ON309y)P4b@7-OJg#d~T+7)wgBEYX9{UL8Abe^}dMj(^#Xxj!AhWvCi%HK%&p6`y+9uklr1H%rm|QjFw1-V)~K}rT}=aWWoUi30{hdpSK!M0^>jm?0H;X<v*X_Kj&x)QNjfR(urFLl!Q4o1=Bl0!iZmk2GjJMiXVGqWQ5LXVrju<-K1Y!ekrary;h(EQzj^rHu30gcjGV@rA)-cq|?&}D{#x$i-XFHto;ngrWaYL)8R01f+@fw52?Fv_m#Sv#C4$C;~F56CJ9a}qy8|lhNP!^vksrQ_}&FEc%T~SQZBF%*0}rr#I=AxqmhfAScN1@_-UMVN)x=&o9U#`S+Ek8{_`l{`~4;9mu%?K;d8&GApi3%MQu>D|D%)*H<R2*BO}ttg_7b3@nG-w2A~G$5>bn?tP{Efq~K|>H0@d}4BCqo`mZj1q$4%evhH-xaR_!OWC9HF|E;y}?_|t)fmn1L2O1;?m$PO^BzjupCkhh~WRze^w{HDxzhKu$O;G+sY3*70e_E6I?k}ep+&DNIXPoiv2^4pl-(LVzclA+&;bUzZC!ld^%I5{+47JW?0VxZbvOz?$NOUps5YYew92W($00SVC0Q28LM38`okOda_7wZUzo*vr}Vu#j5v2$2~gFZpQ@?6gw5p{_P2OFpnDHDmGUC+&$^U)^92o6|3s53N(6u2OXu#-cA3}nX*9f+VDR|g}k07J$HMTHMIc)^1ZHs}~(Cm6wm9w-JR@Zc=BqIrb|2+mp>iSE<tQ$#eXJB*bEb4m(`Q45=xXz&Qf%06^jrcsNE#Y|E`*I=Qd;UdKai;%`jh(n?GtZ-pjJ!0Ycbbq|8zEvmAvOsiD!2a-ZzV!E6y}I{kbUCEof9D9%<>=@r0Wxn$NamviNXJJ*C_QBCkRznWbgcWLS=Hyf0oW@kVSk47&Io}6I4>n25~QB|l5sQSZjp)G!`8)I+^dWUCK&CSG`xNJ{P`MHzKR3qY&WI8$BFobX@z!a0mJEh@N0qYyNk*7NACqj*SOZ5B<7m55CV)44mpHVO&R<DqHf5&bC_cBVkU@N9iwMr(k37vBSJ!?4+w=s)@es^_oPk2tZ(=2h~S(Wv_Vi+Of^`7;53?o^8rPt+cae(5S&U-F<|VTKsLRq^o~6%mEn?9x1C17zh<=cXG5upfCVTEd31YR4u#Da*t{@S!MOpW-V;dyOM%JhUkC$9Dj4W(uz&t(>Yk>PdooQVgoqJC2`Xanq#~nOV9EqFL;kmvPPrz{BS4-D!U-=>GFY}`1^@uaAW4^+uJqq4R!HsGwGP=dW3tyTlL`}V3dYuGsx50T%+Jz@80*3Bt+7lkCT>&+Ffbs@_%0-o#Qu~LUjOkSoe@HcIhGAJe@ZsmlFf4oh0~FcQc5Vlghol5GOh1eSo*9Ews)(gd>X&Xrz0Bo-uvQmNVEerL+i$@Px|#{J71S;t}MGjZ8HCAii_<r_Pm*RZO}*mp(VRxr)7Dl?7AW1>!_>ugzjypy4f*$>}xWuKjJs4PnS~8pU)9K2=fTteM^UH+n60OX6&_bZOG@1Nq**Eg!5<VVx4gU3|ZqQWT%Mw*L6vvq#c<Nv&Og8ZLG}`KIgdHyPbPOO8J`8Y&GrUkKc6uZEmT$kH+{g*}d>Iom__%eEO}CvW6bJqEr1%x2fo}rsL+9L5-N(TK7%~UWXU@M#jv{REN*Cc~U42%11`AP$3`R7q)gXFJ1|JE7eO2qL5VAIcjO6ka%@1iKEL@9?&>VQ(=yaS8`Qa)awH2oS2sw$+b1n4up{2@Nam2!?=+=uQ{k>`HJNPAV`BS02~}55y<25U^p6$(m2!)ltBp7ijRZ{BbI<ripL-pLK(yiae#=xKmmh60?B))06T=NNPs{MK2(yB;0{Fq$l+LqE~O<7s(ekUX<i<=6}j(rH~Y97CX3W2N`S7y!n~7*U1cI6WX%|EN0lvnr%8Ov`*P7vrb&yiqXcS4{@2g-;MOx&%u}Zc8Ig83AlGDFy4;H-&A}0=MS#&1|0kCxJ9CTe48bs?-y$p!!OC%&Un)`!Na*DjG&F<OsR_wTsI<ldQWLPJx_D&uyqz(Oi0w)vwlw2|AX25n#MOmjMFLdJW8fe8@whZ$00sh#{6aW8DW%Rgv4Udc!xCwV(hu9oFWToVZ^yB1-l@B7@M*^%4wCn3vPEO_7EV!Pl&LW^ZL{liTXVD)#fHg{T-V*Ed^-u5B!IsT!S^q)-@peC>8O}H-%RwL1VrP7DiBbi;a|s=kfF!>3K{T`6T;)WxEJOwLsKXuu<Ykx(;;2?D<R3lFP$i~AC5$9f7Nc7Yi3bVTWgX<G*_qB)b>;2dWjziHcPf_gG{7Tj-r4Mv0Lf&!tS7{Be*L}*TA@b@jDi<DvH?dH*((zd=pfc(zHnho#Jb{^T5f&T!GUxNZD#?kOwltYIDFXKBZIaY;uLT=eMjJ_Be|g=YD!!<}#@@*>U2REP=Gl6#m8q^ZtgAx7HkeYd2uzpg(o3Coz#Fy-<-NG3EwWL!B$tr44Bk0DR@=7`s>&6*-?-9fOr|1=x1m0OBOvRv*D<4T$}oa|D4@_z^)@^p995BQ6Y8bIs31fLOTgpL9ZMF8(hw1eGPwvMgUAdjPkMC;Z?+F2Kq|2aaBJzeZye-*&C`_(q}NOL{-dJBn4j$>>or!nS0`-s{E1T0Q@0NBgxds2R=X!%hkjikj#vyLoN}|I2=>hT?t|LOlx%PI<WYcu~J7tuD3-r;IqSPJ)=_4sDoE>WE@}BtxR=N05~gX{SZ6$nlUgs~)zQ=4qHMP=>z+vz30Q`3gsGNpA~N`@3ud^R->(7w)xvcPI>TV2syRm&u-UK0(A$KyUoM?M{D-B`!uxcD)@N94@QGb-Eh2I=e7r0%fD=h-PRTM=spH*oka>l66D5k)OUJVHD&Wfoy(|mtFSAO_Y#}yw-2mA#kHdF-}$TlKsi-UthFg?Lat@15*;q8*WrTN$s$MLR_RVJVuAW;xvsb0<y6YYqA-J84d%2bIkKzT)aG%V0T2|`U*=_CY6q?FIz46Lzrz~0W7cpT&dj6j4}YP!(=@vs5_%3sQ70!n$&Yk2&Fa~!AB+@{xb81!hMTij*bRF0d_$g`Q8&U9ayYLI2T1K!?cl-JSXKHc49r`->Y5M@Y6R=`FLP=S38Rs7zWfG4J)co4-IQVK5KnFizLFxGZOlWA9wv`mfBJnlTEPiyMz!!#~r#JAflL)kLu1s41XEK?Hqx0lH+MPBufaJf-zna<?eJ!p92`fV93+yGQ4!eEnnVGZvA8nTs&ATP~R5nj}X{#%$JQF!W9;O2`Iit*ab66P!*AjHC4sYZ)oy$LsWK2C^$2#WgCZ*WD-NCk><iH9`DlfUWE|6zA?F<ldcER`Xxic#_D~Q4zFJbDh2drkAH<CL<-y~S)r6PsjizPA0sE#YCzUYHtp=1(yD6Vb7RWYw!|rt!E-R2rEv9653>h`cSW=mRdxWzijA;qxH&h)+sM$x1f;adcrI>JECsme=RC8}4FKLo=nJt_K|}cWQO=h}9N9(kZ1mrxlQ?7;ISBhU2=k~7K2D&EY9J?8SrI^l8?<|SDJ9U;^)%avM|--dNq|a6yXJ+EofM~CIJfR<b1-q<f?)s&Mv%h?y~lT`UB$rAu5+`8Of2ov=*Z2+GfVT2y`8LDj3j(-O=4*6Bf-(a#gTkfvC9w&nT`DBfr8zA@V&;~G%43fZMxd4YjX49=bVTjydf(NRV@d6xGM|z&vMwT!S<jcCfU3@@Fm9=`aYCUP!9OUt_5LKPEFD5nfDrMnD@+6G<l0g^W3*HT$!Z#V(7Wc@4_{$t!DN4y>DGG59ww-=Q`^Hk<6Gi%S*6T`7YwX*~j^mGnYY&+!0q3n6jC{NP7zyh&mFjBDKv~Ln=DzB4EU79bb3*TlkoNU#-P);rp<^wFKm-5r*gZ1dp*k27O)ncqJ*U<OaZY0$TnJKn%N=waLoLI+hUv1@k&UMW&tHoXjVi9uEpvpY}UEXwU<hHMBI}VD+*gXxb4&mB8!-miZRsJ#(NQn+tKPN&*^4D4(tMSXcVP>duQAT3?al(@$NG@vpi!tZA`P-+9ro$W+`<QHK-kDYr$Xry%&_r#`IZnuswn;r~ZMR#^{>p`6{*;Ypud#lgY3H^ouctx?-5ZjoWc_tlRtGW@vt-H`mBz!tdk<3vzx(A2y+RU0T!{CnsGb%4X}@%P`Fan{nvdyF~P>8xajUw#&u+B?TdC5bCL{iJ>dn!N@@O8%hN<1)--0P}-r(|7#UP0q(yY%d<YFL~u1b5n-{$+yhpUB_}FW&~W)zie(*ffhfLt%b1`b_p69`Ymc)!-|4uwgj2R^3Dt~sngrP%LBUu#S%`d7U~yV>XlsUr@oDN5jvQ9AI+;Ua)SgnvqJ0ij&wD8_dOs`HGmwecvH4G5eR0g3AFh2RTMsY>G=e$T9<k1uOZV_sRiOo|1dRA(Pt=^bkA58xZz5ogBNH6v^tELMhp}ia6;6Q7s~NXJTcLz$gC7%48}eQx;%sDie`3TyVvfWyuI^Bw?!3POsK0v$=*3V{sGxypBpqYwYIdOGj>A&?ouIG52&cSlBCf-Y9S!8Ce_b?L6a0)G=$T6eGP<Fo?I;NlA!Df;TSXkP@;^nW7?2ir*EnWlU8onX&jf*y45%6q&@jtt#+n#==H#lW`j(qZNw>1=&mYE4dh_KI{xpCKP|3JWL&B)FdcLgvW4FHV7{tlwjYAYW@;MI2Z+BI*Rm|EzLJl{%HM9PjfY8^HHzElnJ$S}IQ&dXjW83b1O-9Xm@Q5IFcYcCa*K)}oQA)_@hQK|c3s{i<r_KTkM_#92JIoEDuGS2K+l~e1agRCyoae!E}>ZC!FwY1u6!!?E?LW44B9e9N;6YkN+^Dp)G9SCoqglU`mG%{726I<G9p8;?;+=?<oES=2Z|V-H^OL)!%>O?TLR9Wh_P&!m4b0|vK?*S?(^^-d6XCVSWO??sBNevHrJx_#SRecyAIp?_8L9Ky2)X@ls307U+{l`#7Q}dFn3mfak3{6E?lN<0>AkCyWBRTx>ZH0Tkl+)vTAkWuwO9;FbM`h;R4E=9vsaUOkq}7BzEm*KBoT2yqb;oZF7RR@jl#~KAIEcznN7z_t?gISiPLoPvzR=@cnKN2QvaM(nQXiREw%-o?*N{6Vf<lgsZpcm}+Pw8c-y9Y8b!^G<btc;TRI-!QywEHq~1}La8+KJx}(yi&(K((foibtr+aEsN0_BHeKlHl>zR%j`TV;8v0-hx?x+qc@XG@VgR)FiLDF9Gur*TWXec)=XycwsN!V6060dvE)^;tB)tGmn5=5`tg>P~>xXzEo9&Uwq+~0=%Zdm^ksMpA1IG<s%)5DfPa#=_gZ*=mR$|6+qhvs)&gySH!}pfVILFRS516~@0o&_u!&C&Sm28$s&^fq#N2G2_16GVwkUUZeQ)D379PJ>Bjp_gZfgzs{!L`za+Z<-~FCnZYcI^B;yUc~{I$CISBT45gdNQGGq7qbYp$3=RS~PgP+fT8>vpuQ32Xn|W>(=a(<5f9Cyka>U6<<$}Z}e5O;azf*9Z}K5Pb)GnIRF3p>NLh$@Q*)`JwQ?Yc71!kOTh_52U8D2ceoq&O!-R}OWt0bp`KTaKzhTaJ$g&MN(w6c^tFjZ(!T;OdBfay@pFu?vPgStSdZyRvSd=jUMNplSG2ywmB>^^X_OpGE)I4n`f8`U+X=uf{0{3;@+ifiR|wRidQi}OQOI4F;|q2MF`e*JlMx)`Z#w9NT@Wpv!?iDy_p-EN=LMiA7mKq1zHwgb)k*z{-wddJD`2*@q>|0XXGu4Rri#>$m6#>RqdzGjhV-Y7Y6qEjne|$2cQ3TEA@q-33_vraV}ww<&)+fENYP4tuwzT?)^McGb;t3}2ZS!)mHuA{AF@`vVH{XPsp65;weU_+`}3Td`W~)VBd<DbX>ZNP#@V=#bQxQos*Od@%bbPaPtKyN6#qhcP_(wW%$@IMmtn6NFu->7e3H#N&<iKDyXYR#nd!L_{B{?B%`Jj4?$xxu(HBH4g0Vp_zB7aPsuJ2E&~Z|~t}TO%Oo%>RK^|0Q+pNM|EU9oboezgE@XM)TjdX5hL<OL9yj~g(M73MHR-=sM<+Zh`&i*0r?K9CM<Y1lkLP2RAcCwpyn*#r)ZOOFpfu`r#cG;M&v??+u^~L+FCR{>IiZB6wM2!n-0v4uoNZ3MovDIao;ZuT)psj{Rp|YAyo5uBJsrL?FyPGfif)C@|E{&Lh&DC3hcs|)Al&L6viN=qlckggGH0&i7*!p0rjPFN(FlSU1!DW3s14Gk6Bs$_9g&=FU(uupn=LV589@ab|f6DmKQ*Ix$&7xU!g3W{?>T$*3H(?P4Z5r|s?-SQ**gb^Gz-(p#{>5)jOEl(ooTRwG2z4n5qR&QawHiF<qjgKd9xU>=+h+p$nX5tDPJb|L?SUFW7N17?1;G2jn0mNk(APc|A0cvg*uV>#Rh+&uGaD!}f%R>-evQg#SWyY+jt`?o=-sat``rES*$jAd>h6(FsN)<n^T`~|2q!O;*c8HGQi9f?Rwf7<q>e#vkBQ%${b1wAyFFwrxN&c<PBcvZyDW`FiZ32Hyk&<e{11o+V+&bsGiheGiN#GLd-Og#iC3os6{-?ugp#zt6D(y>Z5iYyitxvAAu_BPw`%D>1LE1kOf#G^p(zY1nC)cX-$X%C*M8LA(sfnaoZNpli_yLjV;2G=RFAA3N)Z|LB38Ulb!2e!5azqx)=OS(uxM_CUjR}x1%2Ml<1$vb%0bG*JHQ=DAHcgoNvlWmW74irW-z<E7i3}0sF$@_*`|DWCf=~zGkL_CYkr;I&F<~I0a3PKd-2=_*WrjHCEM6sQHOXe^(ECLKmz~&eMap-&rN`}L+#bhsim!qu_SQ*L^3}14=m<dz8h2$%}c3nYb*7|*D^|d840rijpfT{+dtPF9RcZOr&ebho54xj$G?YAk?j`Gg>Dd+k+)?shzcJ@?jc?ix3?c7<=Vzv_1aI7K0bPrk$XZE?wVLpzUg^VVDOss@H{%wDuV7EC}fx-y>2bi0Y70wcC*qd!Dy}<5nKsfY&f+O)ecW?fpxZ8k^|0jrw0iI#$Xl7ADHqa>|4fmi5HjVh|7yxFpuKipwm2zP*Tq+_j8T`?ZWg3;4_9Ne{N6$&(ILRZBE<%UuNml2ys<uQ|+^Rrv4$l1vxC(Yu}bp;NXx7ht{?ySrvuqPjyIKOo}D0w$|j*5!A=7tkuK?s~1+;8E_lhc_ZdJkWlyauy+(`LCrXPx`UF}l|e3{+-sjU>MWdpVg1mn>g$FcFGAA(M0W(P&cs;rjWsy|g?)hxgD_G5XuIM8mXhxI&D+CofdvnvjM(DMba5ph83mTVC)0#5ZUORc`?)4Pr@aF(PNv`AsoN<2FwvbD3C3EF<N`^5T5x=`Toq9V{)dJx>T0>_pw*nv`Z4u0RZCn0z{6fW#N514j2h)kl1i6o)k$zAG}zc8vh+uqLEo}CaQ)3XDB|&!wTm&C7TF-ofFo`1Y~<jx`A5a(<wDQr7bS;mO8xN=(Z#O(5l`VUoklJEFyR_k=9hbC|DWPC{jd7ANlP%{N|o}*>$as%!O>ZJ7>fg|SB9tg77&dogKt3}EL?OixDf13>KRb2L-DqF4mWKU6-ni2KSe6*0gFB5rHKDi!Pm_Jv~3*dlQ;w2%VP23UdUNezGX52o02|KIT4<nJ3*9mXmP&<m-4j=Mzx<%0eC-{^JwW$0)PuxyKvNLC?1`f&#;#}`+K_PC)TLO!%ptc*V&<&aRA?*cS96sj869a;THD6^jyQzvu-r^o1~kStJr!I1;+^^(gd6rcCYxpl8%4M<g!IH9yql(L^lbfsK{Z`i$9G}|DR58_M~}8Fuhr!A4`m)8u=gX>qfqy99dCyY%)HvTZc)z>==Z=Y}F{NYf=cPhuPlek`5Q~PDaq8BYLptY(^6*0eJiNHnOo39WXbsJl2!*BU-S8Z`S~Yoo2sxH}!YepRK+us~um~<ft{`BHkwS^~TIa0QKkEyAE1YEoym>jFb|Q%NB8ecAm7zOd;%~%ZjJ;@gzQ021`X<OIno80YR8gj*F7~GK8$2#=RXlQPdFWlDM!bNS*J|IY*yb9I}XmfMTnH-1u1#;IbgHd?e?tIq%!%HAgp8Z_aIh2o7}|Txi;PaOVwxEK<%*yfS@4G&lqJ6ryD3>6CV;DA|5xDoSErRchlf4C|=BfD7!XzTp1D6w3rW=AGx)T!^B;mVfq|cf5!x1;c`SKAIh4Sv=-4zqh7DdAtr~r@D@LV2#1=n0q?j-NQLVdz6C6C>uK&3AJ!YO%FK3E3A1`U0{|WhDo_4%q;IrgH(*clj;!>To2)48k4EE(3S&=&eOsYwoXTy0)<}MOUo7h>u%E0qAnzaNMJnTJd!Azgul-v9Sgiq%xIHao>hHZke_W<klT%f6;S?814IB35{^ofhPO!=j19!>9xB}uo?H@r71Nb>6aEARrpo)@ZbdDsp08d8(&oAbf&FYFuzrW4^>zQ#n^GKzKGd_hpG-MxsmKNhti2^~Cf8%?RM3g|0uiCWR|g;TEx|T|pZPBlw|%gxt61Fp%>Cj|Oj=hAYp~C0($K{Ie??GF!z4W3!aeUTk+{&I5RkTwyoTeEjFq)cT`*nQ7B3=`<INg2<9LZtz4W0ya{NqEFuW>ayjB{~7_-6<Dx<vJjT1TG=EDb7%c~r;SiPhi)WK!Qz$Ct}J4sSCZBdxX4X4B<*tI~=kcfvzDN-4=O9mR?0jNQ$b~iW%8rf){LFqzZrWsVa=D6-5zWFKFq4W9s8Q?1n1&PE45Ljizek*Pe=Wr=Ijmejs30#!6l^N@8_4f*S|LyNyI;)MbK;d?ie*?6l?{*t3NXU@GR2pP?SAmH)^>^UMrT6>=-we@*Qqu?RZIPQEUtogZ+JJ9;W5DBI70xi&r80A^AV=!Jc&k1JV^JH>U2ypaSJ4S}3jwDaR<-JcT{(m-kC9pj{hLo7LIwGZ841BC!J-Li4oZEMCODGqasivB=oBG;H3?HzLabz9#*=b91E38Q@%9!V!Ws)S*njIf)M-woLip)soQ<=h$d+nLJwvYlCt^Skc1965t$WwsaE9vK!@St*rpq9$mTER4-Yz=P!z6@?)dqg|a#laWt!y2$4xjdo;KU|Jo+`1vqTcSu!so^?!!m$oz(-=5b4Q$(R@L%5bGo-N-8wt?k<#bars{*m)o&#Ut17bDaC}vSZOurh*m(g=n0`#a3c5>y<qK5=hvWSjS&0jTB84D&fOwRKcydfNajl!TG4sf2s8902@6~+YfDBNbo0At{Yb@1+6Y(K*Vd(AYxLyrtWn;^5)N4Xx{E77&l6`Vnqy0%+^0kDj9R0tiN$o?X>-gOvqyu(hbeED{ab~`qBgz3-a=l8eTAh)K)YtL%UWvz&L`3ThzJ~H387*F0GmZ9INe;HsG=C-G{jApG+#gh?jDmC7y8lQ(a8x^R`v5v=O_93-B#$RFisNr?ns^Kka?Cby62Q0=#hBRT?Qc{}%K%FggycLutR9U7z|YlCmJhb*?_j*E*Q~@HrrS@Gvf~t}9?B)xBCX!1;fHzu%^OYn%1F_qhsZt;3>#X?D~jf)k-9B}P>8e7sYMsF;^^zU@0Z!12;5dPQZe}Uu0d^+Mg7l~1drCH+{rXBpezG_8r=pJwQQL(dz4llYF7u;hJt3Bv?@%)s9;MI+pkCVHxAc(Sref<@6?3o+ru2bVpo=UG8^R5*lbF{{U5tM?R#WDWo9gq9fR4LX$ztT<BGwbXdc^V-?`yWdgG#ZK^mux!nc24JqZrLv%v0zepe>XoO)DxB5>BUsI+Bz6*CsaMiH++t-$iVo|4W#zT>&->RnPZfGVC`?k1s7awD}+7<P2Lm8X@3Nrv{<x+w9k+KpnG#{0VP7o7OXz5F~n7`HuEbheT*7(;bD-I0X#oUSJt83V=m-V_d>;?6&d^8q2k`<H?QVF~@4dUqN(({Rj)e1rvud?<*h{3C)7mOpa~I;Xp$Qa}XKpe=MI5ND*9D{rhqk~r-6q1w1XIu(+E->S$EsI71cpM|KBTxi)k=Bv0wD6<|Fvo+lFE)K%L&ttqIsjbz*mP@rMI_*Cs=LD1w6DxxWw6O(jYn$Gb)OEwq6#&>b&Q0Py0Z@6QP9#s)O+4{sU@6p2J=Iz+re|TR&#bItwuHY(?A*sY?<}mfc>4Fer{7LHVe)5EabF-e0UEGdF>t{(IfGmBZ&8X1vcQ~bA{%I7q#y07+~;(9t(|$YDm35g9fKUC$J}{Awfz!WT^P<~RCOr?ZY(S3MPX-BWAob%WJvF3p6%Nxj1|5a74ljW6;}cW!Lq+CtQKX?I<5uGWnjWm_C96yM;Pe)M?=dy5vmmPlVJGYjf-D0k9n0`K2O2sJ_*_JAQ3tZ8s#2GP=SyLB2}ewN8s`j=gE2UOK|c5*34a)en*~B%ANw{wIX4!QP7HARt-EBY8lqsiZf&@V+772LVKL%+i#C_09p|C_e8Ho011F64L97%*hU6&Br8wS$ho>4m2Ds`n&t<AKV!NLsUY7<bl`d}zoK#QqNWoXA^vo8ff%)HKa^Zed*9f;NIt)oU`hSv=<GgjuU>%}jEC#xo(#J~lqK48Cfxl-w*c23#(#wzArZL<7zJpuV8PeKLzJNjHN^TbN?us11%~w4vw%8>1yrq1MNK#iw8V#PcVbutS{#varQHnGdp$AekR1c1B@ZWLk##4ftay&pYNidNcZ6O(_B_k`9Z*rzBXTUyhe$>Y5SgfIWO;vA<Mp;_(d{i%+*#>?k+y@UIX8jYp^KU3;0S^}gVvVwbCcfGXOWu2Af1?+bu_L(M61P<@8ZUMIZ3Nripe_t2Zo6!du2*~2ULgcy_YdV>IK84we1OR6_K|Gce`!T7Q<~4&F$$07c)z5i1Qnz-`3b2!6sG$NF<~&P7)LT<fo4d7@S6+2|(9qjB@UD^{oe;28Tc82=qr#;;{3G-iDJiOlZ};>4|qC58Z%}A^%N}qT*yoBBkpX?lMyT`Ie)S4SBHGj*{$NN9m!<fi6KkZI~ubv*?V(nkLCE$)vDSmH!@)**_`xrz&Y1Qb$*OI?}fLHQ1?JLw~k<vJ2S<I$v%fFCqC_3IOIFJ~=)qi^Pf2Im>x^_o6H3Wr-EKtn|vg31D&j9<t>{PoRU#kp~8tRKvca)2cD>YC#+13T)}XSRVJ*Y1#T~7co=<m2U`M6XDfu(X#;vWP|^f?`yV=zDS|5&LQAl)WvQ&C{W4THEM^%YuSgY1B5xZHTXP(4hQ7GRiR>}gA3b1-1tmKrDJ-1K6kGTri1eu=i!7IVCBy!YR5}e46sU&fF%z~4{(-MEuqw=?Oh-H8t;lYXi}l&mHj^(02{#<Wolh7@(eof=R(KK)L>5+t8A(mt`>XBUC++<y;7>sh!A^S3^pO9SFWY?yvuv-W-Vt&HBaGCc@IwWHWeMEcEekAQEF`QBG7v%H*Dg8YGF^3-ttacP4I(V)^S(#%Ezv=eMHd%x_<_f(g)#L@RWj#5|8<!z|S&-CnJShV-otvRyhn=orn2KoIa?vpvHu_rAK<_%<k}(V)$@BAgg<A0@&}uYiB|}&tn1M+KXG}Dv+B9#8k+yA}@N{X_Cw+tF4clFlW`aPaW^Ip~O+4M_Lw1hi5QNav!pqq?XSwuL~00u2k}jxV;SGU=fonWFn&RYUP(KGCRn8X((-0mA3xHoC>jUFEm~u_pDR$F^NzlG(LH<65*B>KP-u<+_?2=r6JIEt(X&Z+^5L$jpWJSa04&fiP~keoWH)USqdpzEuHR`Ofm^2<_fKZOgmV<Ww=);bKqc`RB21<C)aRaFi_ADH?#pJ>+m0Ad7H?y2)EnXnB8awVYOnQNrDq(wJ~=HzC(uw<rFK4a;huiAiZ-{KFu?EPw-*>lCW@<;HwO`DarFSY1XWOxOd^Il<CVNXgX+gp+s{Eb}`8_Ob*il28uSQNZxtA)cHMluOBfj*_$N=te}ahfTx4!ptWk=iEy)7O!_b1q8Fl|vd%)-@*1Vi;ASu<Ovs)F!wwz`dn%m?qe0gl{;>6<-(<qG+%bg#S$_QKcHs%8XMFh+2dV-_>h&ISeeQSy2)UFz<vureFg32@kha?mi<mZg!8bsgvwiY6K;IBEez19se-rE7WgjthNZ5V(89!~<T5*KEM=k&|QcMR*0d5a?-S1-Tg=Ux8E@8*nD->~w8oA`1S`|hpl~oiTi~xHnL5I~Xb$&Q5l11kfvnp;BHUH_Ow9My<N<+K-OY$c&*9CBbL39hP{R(9F5^{gsU($>s|NH&>Nn6Xc=>G!s(m&x(7TYXk)jv@P0A0x%H;7IYREoGs6u!PHYx1uXR%RL)*bi!HyT*C753DUbTTR1bc|@6<jO+|>sf_Sg2oS<v_2fyD?Z(5Ev2vX!lwYJO_ma!Sq~wT~m6{q$`lDw7nCvAuIxJ5vtR4$gSXGq@tfwu4;lveCnTPvAz8=kg=$#@+W(3JG>bX{ykU(H7(a!R**4}d)s4KyY7?S-NE*}V>PelehT2yzo+EvatCSiJDasD?@`8_;^<^>+WH}~^V@Lo*mkJ{YVXjA$`5hj1~s!9R~svaM+yfgISH*A}Yj&irdhi9~^&b7Wr8;pTgAe8zQR%tLZ!XsTrVg2NvF`3UUTdl%CpcgE~&<D8_O2W0fzm3DB;D`{J_BXPHbo}qpi&?F6#<CIBcqF^}=IS<>(w7_>MAi?Iaq!=j>uz*$%AL_fX7r&m=mi|kM6onjkd$XBwcO}q{Q~rOWBXxEy<J%gW_-}-$^cZQbzr{wLeSq$KSGjA;$ixbq?=KZ&Q@oLJy1kd`5yM{=&8t{K+2xgHpsCQi7|vrO;VfpXQqIhy7&3S$e(WlD|Oo?X9dyeNe^m671EiDkD8i@9sp&fbk{TL(<97+5+$K(b`dmFO$_CaN-;$ckSjHyNA0po<&&k*Kv_FSocK_y#tmcPi)~A`0S`?3Cgg^dB`l^42~%V>G0)MplK%qC_OFwuN(1-`PrJOGz!;8AaE#X%J@n3F$GY&_5@aN8zV22Z7a-^~`eAfB*S4|gT$jMpB~!teB^JeL9<U5;L^aAsZr`$&!W2juKo)|<$+Xu`Y+&MW835Q9Q){s@gcebGw8F9O$<dTIBgESP_54~S5T+^BH(aT3_~JZ1iPm8SNy)&@m9JY1+$Y9)*VNBs<d>sM)(|X8*TzFpkjsKbl2G!6KWI#t92%EAuJdTW5o~$e*a`B7R_<{3hLb#03GjgKqP%jwb!5wyf*UdvrJWst<^j?K>$Ov6Bxvm=B>}9-Y3+q6xm^%ZWO}E?+{@1I>ESAG#W_khk#p+KT5NWL)UI2{2WUnmzRjAcWTR6BZpU#$;+g@*V*C1S;t7nw();O}0ylR(ue_6H%}i;a3vR6&<}6*btSRga*~8To1x0?An?<k!;FNQY18p3Z%)6|`z=UUQRG~V}7mX6C%Aq6$1UAwW<mSun`3fntixuuu9<2%i;G6@95xdhdEAiF?+Gc(T4Jy5jao~b-`cngDc>Sh6|382kLs^_7IF_OSv#c>i*Wyjj)dwdP#D!=+h4S@pM6ROQ6CI7on7p!_HNP|kt0ozBD|{V(uE6sEqw8+8IhFX{_eIpsFfLiuFfF;h8FRB6L!*O(5ZvatEYBHr4Ij_V<Q#dGpe^r8nH^RxJw0@%#VPB6@`dGDw}lNdQi@%_S=*Tf+0OCp<kL0YypZTYib*Eta>}B|e!)dJQH&zDHvI?)32yFQ0f1R@iU@@E8`rT6J_PDOj^&sTV3i80|4z1V7-&_;*qN3Vc0GCW1!>uJ#~G7suI}sLmC>XrJc0VL2Uua)5zxhgG&7f|ka|)J1-YtiXu^;{JDyeHskmAGe==n~N%}W*%i7PJ7=p78KlN*f{Cx>K6XH*$uHjY}tN`G*kk7g$*il<}l@?B{(p+e<;g`s^!1i$s?3@My#0Kl{1jS$n20fCRe?UuEB23%NMQ8&l-t4VCJyEARO$;J*v+#a=`@Rm#Veh7FPvD!}>pfB}MlVz3S#AzrV4u?*=BdoT6Ros+Qk9zC;bkgPISFQmVT_&A=Od)|zTI}zE(gI}E!M%CEJ-BHTg87OoM7F@jeC6phqBuEj8?jv=9;g>*f;#N4r)KuN@LZPxN_q_$K1vWKXtKZ2rXozXwsx(#ibUDesQ^B?T&d@2ZkcuYFnFSNlMCaPPRe~k7$Cz(>0g^{^#eJfsWk>K(<Gy7$2W^At0vcZ%?gDyv~HkFK~43Yy~FdbJG?Oe4o^>ZURfuTlS!<eWcr+No&vf_}5iM{n%;C>2kc+PN6ZKv=|}$J9~B%&zpH$RCvS^>H@}XH;$yUNW~E?=TvM|_csnEEC2f5LtHJcIv~KUbwT~b)}<H?SmNVyb==>7;Cej*r`^9R`{N}V=5<aGwp4h1;?UHE5oIbn?!_Y=an0XCnAGAaVR;6B$-V@BF@WApoes9xV=$xyUK+Q+{|ldn-BGB{0qsSx^TN^5O_7T4kmWg|+(00wmY|U+Lm80wzsHinHnR+y1LI2o6=2^_;iBq&N<~zC8X6#f91JZpFc7c-bjPNE&(QF4e+t!A5;Ex(14y>eU&Z_<j9N>%46BnEGhrSxmQ%Fec1aa%S}jd?JH;1`!ie>10sdmpn7eDD4OOCP($b2W%s+PI{SS;a!F;1aIystDAoba<eE*Sp#I1UeL`QjwscBcsOk9fY^rQVDTtdHz^gar=0Pe+byIVRl9uYv^f=m$+`{JGvNl_x`?6BB$lfoanAHwJWaCS&f2ID6&<WEyUour-U>jQ6MtA#pu+kn$!1y@l<1GeUCFZZkjf@-I_hL&_!ENSKU_}K#Su)SRywuEN@CxUfWmzRv;?*8zsAqmPo6^qxcd0s|DI+c!DVoFN^N-6L3;nMks{Ejx_sK$UWF=azbHTQCsSe_>i!7X<uvnbXMC>>|YjKu#obdK{-2b+T$5+-w8Tz_4XB8SO3h6(K(@FrNp@p)uDf3Ib~%~NbK(-o=O3eGgt|0`==kHrRO4kpO#4Jy1(3Q&UYefGXpe6mAyzo6aXPu(leABt`y?;XRsZOfS?36$J?ekLyklg;HqhSSL<v{JkT!T)sN;_dS>+`u<K-&x|Jbc;SyeYKL9E4Kzn@=5PXJTgr=?eZgQuQv1>5j9Ts>IMAe#;B-jUR#Q3X$V2sY&`j)YZci^Rz1P>=-nv)&Io<low_p@0MfWBBf<~xfy4z{#D!26h|EK%mYj{k^#p?8wz_B7V5CpXK{!e@oKd)u^DG#Hbj}kIFTkE0@?L}>UGyiw_84??UiB2?++d|4RK89T-Uu{)EAn1c9;+UUN+_$Syq4)bxs6nXjQzrA2KZm1*^k@t@5N6!9O0S6(3-V|P_f{~pyfJ28nfJ&r&+FO!?N(i#I{yj{&B>47F@^%wGuGSCKk`3>eD)^d7Vx1$zR+}k01C5%{(OXxtBp1qlAR88yV7Agz?LrksF2^Dy%`JqYS%~Z3ICwQUy&!?D}8&faq%sAq_N51%1Jrz{r9XZmm;Hw)C@yJV#+~C_XcIpx~w(=fN=S0|hDu`W?|s$tkcJkfTBU^bOllL&K!fC?W>?-plS!6H-}*fK?aUE)J-VKAn&EauPc8wn$_ph?v7he7tmG4#(Skye1B{lw?n<q1My9v@2@pr_rGb7pY8s7{@1$Z}`5m-Oar00>u`h#&q=eJ`O~be1{kYqzRH(v8?yG6rVZ^#zCtx@5_unWAj$lzv!DT3#jNI<j-?DTuc`Cm8ozZl9xJrsZhM`s*GUKf}&A8LR5^$z(zYVVsp*se4+z@JHp_%%3G_-GOu$vgWcQ<|M`f%3GBU*9{lSCYScnov5LLHIOHu>MgEZ+Uw;uRTjFZ|h+)>+9=La+_-P&-7xR@F+f%Zgf4TT9R0{HSZgBC>d4)4ONTfkON8v|0^4T~B9V>XB2quId`qBL;su`LCw6o>IxYzUqk_SxtgJ2A^2b$X6^QRV(-+8(o2zrfN4i>yu*-j&ZLs;X_7b~qA8*C;S#}6)AFPq(32}TgLDxJ1WZ+BnrowL!=Nm7#xRdp11=IO*6AO5IXLXyDXh_98n*%WU|GME_|Lm$jGO_AR0W_^JJ!eyMEx*m2>Y0V9@d}jbbz9lJ?CV_2SXkJu{mD;TgD0>wNy1V&r1haG(kXi^Ffdoa2xkm$^fsBeK^uzd;!5VL9g8VEGmth6guQdr_<)b&>XxkM*?})Zju~~OqZpfy2Jgk!`syDTvu~Sw}GAZSWUBY@HN)BHR4gtfId>e_!sz9JDm~12bPq>dqRN=Bi53RYA<^xNNOka_ZneHaT?ney|s##JGUQLj@jUgq8gU=@hE)TQQl#^6)=q1ZxyD&M2aLYH!>Qx4j0G$B_hU|Kt!fuVe)|ye@c9KLodmTh^^2NfUf)K@HoWQ}_c<c|jd@Lb&<k<%Ph+xoHR55`9y*dq>63|muonSu_l@(o4-Sk9RhZSZW??3oKCcwdF-M?*6g-n%24Ca^U7S8{dXw(_N#Vl%qYjP0_Sg=rG)_q<+TICaWPDp7rwBXhs$eIKy%MvFx3JfC26s$_Bzi7ep`Kx6wr>6?C7TF<ywttM_xjfv^{w%OET$F%<!C4zpu4zGrh+W|Xf$a^+f+tSj7Y@3=E!u?E#hAn;5X`noSrK3>947!GC46^#2#2B-2D2_Xb4&vDUy5WmnGzV$q4C-U=7zs*qzFGA<EW?JoD;+ESK1F3E+#^lJ$_y_scwW{GdIoyXD;hVfaOeElgg$4vOKrzRon%`^E^8Pd*@#q=NV-jls2eMKx#I^M&-~^#{_UdP~@#Xl#d;UkkwDO1U{+2ByCAncLbbgyy>ups8Q0}AOm6gs{L4{0E#xPQB4n`!B~&(8D7wv*IkzZPt`#-jQS?toB|q9NC>Lm^8q3onaem?mJ1VCEygDyIu%`$_H9ddnZ2}z(p;sGbIcsGF7a31x!RoU3d0gY?P*4~L?vc++)O4gjktF7mXUkq)9I9PLqoKGeq$`PdFflPL=<WRsHTohA;qLO!>6fnpG<AhLPE|vkZJV=7bq79CRdwNr%HvIW}*kHQu<cVWs#!<oUKfO!?&qQW<Z;^VWldgtyrZvvXG0a92{7Hd#EUDazk*W3&G`np(>RW+K3euID2WCU#3dw<yTIt|1GDNN%&c$(=t`gKBxLK(|bP{_b~lgPBcjD(FyzVRodzU`%K||R!SZl9*H<2`sPihqKd^vA<kGBpv3P`!5zu3fLxq7p{y%UmOwA>SD~*2^5$gC+A)Ed+_hzdPMA_-6F=!3P5s_yV0aJZjJRbtw+TuIg8MfKF{|4J>9pZy7wF@tC@zT@V$r1p5xT*A|GV!IpabDEt5H?pm|vk;D29H|2E6IilnPvwBmzdU_bmRZK5X@zD-ouvJNZYUgo-|-%A<V47tPG?GmE=t??f)*Noz12xCmua_d;k!ls}n|@8;5=7{#sYir_{XL0EmRp~dkr$J(4w%7PkT6E>oU;s8<VRe-R3w5E~RFX&MX`9zXfq<x~D%9R0Et1@%ReAiT~ttw`9L?5Hh(9qIVwJG@?4MB8?HzUCDAdW#9r1aEkn&Uy0^(Dt2w1g`?GKDv%#Sy-g!BmDiKZUQi$kbE9m<J8d<D70L!lIlN$$sBt!b9d~>h1ACLA0^YnRb(d3~pKQ7{OH=VW}J)W&j*ZOdRz8R;qdR(t~LX)K14w;Y>jIH39iK?roQY?4h`J>$Qiu=xyxUhwW2aw9Me2*Ni8fE*DF*%nYg2#isBmWSi}GM;<((kcV19+?-L3tiyohjliklsx4Z}TQX@X`hQStD<V>tb0M6udXR%q8sctNdA5m<X6lDt+}O4(COdpIz&J%S0Unkzxqz##NNQDDe_HiG;<Z9Y<@u=%TIeTNew0-@-p)WpKklb#7<m^)*mVa|4cmCmlmxmVim`Y+@&(qj9zGWhMqM87A`4kl*8bKu8XmeS1$wfFqDYFSR%8--zR^&^&?vgM+YJDHJ!%MOl)mjwY~p=V$*QCA%8o6e-Ux%*Ky_9fg)&jc{kIIUB0Sc?3*o^tgmEI#@Gs;OcR1#o0NwnZn=&zyxcz$#^mmPmB|TozTc$`U5aNo$5QT&RXt8fVmuW$6Fd&-$OG#4`htzD;6EK{GPas<p)~+g!y~_L(qs30I#Bwjy@IlF=Ip_eM_Ul#q8c@DFJT<ye>_@ThoZCABh+xu@u)RQX*8gazD_j+E<ypoEl51T1GdtXZI77<ax2Fst4H=^Fb-7-=zhbf`vPg!LEFl{C#OZ|JqN05nrHAh8UzRr#>oSuRKZ1!w?j#BZZ?bSlAJys`Ao`s>%*2y}oK_txL|N#DkP<9}-?gwkT$gMr^59`-nbg~f6%`-By$N2rBBPsomdCRKFcu4dK-EKfT741*gvNM3RTA{d+QA(_OojS^n7@B0OSYoP1{4CAuQv38$J2fIgs5^cgoN_PGL!p26C|=p_K$DU46)e<TsBf1U*ITtwlm1~%0auoL>hm4HYZ`K3({GbjO-7m-nXdzp5>3P)k_`R>L=4aBFZ1#W3&saL72`=2{h}W#ST{}1X|{S*+r#DvN@&du()lXvXoWy+_Jx=iQ?HsMabL~nC&w-&_am~#JY`9xDx5t6qrM^Xg{;9sh-5N{Dv)cg*G$9rfc-mW?FwvbSQN}mY5CxL2amEIi8T*RIB!nqGV)Bq}p78N@Ya3Ie`sJC58nbx;;11V+!J${-m90HCD3n7VK<CLOL)iFU5fv9m@j)1XF%Et{H;P+DpEJpLs(a!}&^>uwoRUg%gVk6eoJMkIQBQ6ll5!3FN;u{yRg>?X@IpZnNW;l7^NaE<SL;Rr*DUmhO`+WhxP`xm!<@7P0kI7K83Qk8Bu}>X)lbDZN&G?QDW$vraFU3!hoYOO7y+wB7u;k4s}8liCEYA~c~EGmofZSpS~fAy)igYcWs7zVc4t-XTQKh(S1+8Gth482cxWU1!KmC<k=tlY&ldS9H}@8ztQhcR|CkQ<3`5Nn*Vv4}4r-JTvt`9~T>Ha+7c%R;Tq5{bu7A2)sJT7#b3)DCAWBVPQF9yNtqmGpjADURu`~?cbI*LHME0W2BHPLEUAw@yG5coMHz-fRJ+;Et;KB3-eTu(DU*ZH|jMebIDh^9IYm17u(1N*6#z3j({b3%99bM&!&@3{(d^c(c-qaBMnCu?dla3wXGtIK`iwO#NmfkK^tnj9&NroGE~m)jm8qm!wW20;`hH=gD4;)Gkvnb`pO1FXqCa1XV@svQ;Bc!@bYy)H#`Y8PawP~wGuAt7kzKt-2HOwUb!_Eh$q2b5#@~R_f{S;?b$%OaV+BOHSd}~+Tcx48#smO;xtRfm)l9P85*;o=T6&0dd{Sy3eTYDvv0lgg8+&x%p}e%O6IGgU%@wRJ<4`Qgtf8D;WFC+s=Ge5X;yo3ym{FO%gIt~JWy&Eztm$pbsSb39Tit*rLz-=>>whl=_il=v&6MqGr767^kel|xW@H@7uNC6Ir5jw-%kRcx3jH?b{?fThTLN+)eie3`$UCBk#4C96(H5OlI+ylc9CdI60u6rBJ-3^Q;>>1J@9&W8kC4@T^t?FkZ5+2P{>(#!b4ZY)2f(BZ$8%)kT86ePzZh!42s>B-ON9kJ2rO;3GVr1IB%+mOde53D${Ci%|ypR4G*HEy7YPx68Moqk;&YEHtO>WBP|FN;_6d<1O3GaiS884Ay^wzG(G?kAWXBe*6QURnA+J9EfvOETPV|l-lb_7(1B!TRc$Qh3p$UV0KeBR)Sb<fx9cVr<iG<xQXxj3rHMEl?3>WP=QVmn8zNM(j@u^uzbZJgh<h+=7&*(x9g!_|vrAwnC+46%iR9fHu!gSmdIxrj`>!nCV17)@Cu%q1wN2Dz(7_!n0`4iO7G85o`c?>AN9EkOTEt8Ly%K+Ug#WzsRNGw4`M4gmoCX5lxgs%5xWxlG@kYmHplL-7VX!qxcR&F<AmbNpEmuD2!XDdIXcbgr#}04737Fk}DR2!WnHC5Lz&MC=tF+7ZBDfm-CA?$|=7jDvz-w6Gm3T76FQ0N_LsPS^Zg<k&n{R>w80bHtAzxiZdCWJi0g(z>a-N`ZZ0JnJ_--jnYC1RlHG`FbItUcoR&3r-9O@j9iZqV9DM3XY?t#HYq+y1}bgo=fz7l|;-g35;*+^xEQUtLYtgXD&wuC8Ql3&uLfqQN&9@C#HhVa}ig7ep{KxMts#`351G6FXOTR8+MBY4dk-vZNMh*7MXS|~_r8f&oW9a{paGu#+06LGA(03WUAx;8jwnqMUWh!jV&q4IH$8QgfFS%(pz><ql=2#~p|Z2L*uc!}!`Y_H_BYr*HY!8tY<$P@v3r96CM#BkPz<tuN);wst|`|C-|A#FZCSrq*^lOLD(?Sp>j7YzZ7aE^nXjF(x37@yNurjHAei@(Sey@NGqTv4jhnE*b*S&ftWvtZK**vLDw7`92n)#C3XUul5}FbrHBR*D)%Rm=bcKOQ7~_kov$C9U>Fk;wIMJ8FfRwjOJZK`?-yn&P>&Mlu@SI9`rlk-~>)-*6}`$m0l_+E58Ve=w{mAnOCxKruHxSkXaQDSmvv{6N;tcC=!E+n!Dco{m;Gg7ZvxiV><=)t+R8FHk+AmTCl}!R6!Ex~+8s7=|1HTHzO0&YiB(ad7DzKNmnX0Uq*d!!1X;3x=m#Jt=J(5dhsFHioF$=gPDMvQV|L(<mtw*|;{WE1-sC`V$PTg&+!Q;bk@)@x$dI+Z@2#UNV9xg$#?p6(;R|gaj0BX(z;!A=U79yeicd5d%L+o0|7of!UMIenD)+Sz(h%MRCXSH=OLJzDJ?lb^=nNTQ|Vw#FHX<7mHPqYV3%nwzQVPbwe_v#+WVMC83BwRuWl7;W81cutja(M{om1fSHHXCoz9c41v9O_tC_4!giexB)efb5;LYKS6_x~8Y&+y=&V4!E7$=418O$CI2et)TKsDj?pv^dX&P4EmSy`#S;;{W>5NA)nzJw0b8L=*cXI^zp_w193mi{DIZ;u-0R?r@SA70TV`%#uf=S!2kE2qg3ElqKT?oao&#28Hu7N|$LY7^NHWPpXQ`y1TKlK7<hU|SnO$6D<P=P{qlKqvq$Ih)74Ijf%<9tiUyOt&}q)5sMBJhx4zgL=o4J4!ZgFBtIj=neo*}61l28#=`WTiGvr2`YjGM08Fm0`#tZgv98pR+2{(mfn4NEI(A9f%dBxkcTB1;4CH2K=^S$ZVYoShkHc8P{2Gq2eqyq%AW+?tYgf{-#l{(@aWQkO%5Ano|eEeIewvRLj^vxF=}+nf7~j--O~0A2Y@@xa|Z#x0nlmYKFP=s^3f>F@xF7__D=D80TX}Umy@LgzKV+l%1?QkwD-eQjt;RH?K52&GBLtJafMk8kt}?YVxP2b`!cP$$vKHOgX>;L^<7#7toVQ&eNrx9CM#E&26s>c9i6G;@#(?Ra}kbaT6zqUxd>u2v#51>Ix@M<(kCzK&Zt~U>_?$C}$3^$F0JVDKig(WZ)<3H3#Z`)oaxVh2!y?3yNn^7lq~%kv;V1A@Vi~s;)qjEXF!3n2*PrWsCAY_q=?lg>;bGaC)aJ4~M8!#bk2jad5;7C-caRK}MX_+sDS7wr#4!qsyw0_(PY~B&dY~)-F6cE+CyWz-)NfoYB`nMjhb{^WwlJIVcwa^J6iZRTqF_*-$V@bXD1ISZ1wED-Fz@Oic<rl_gw{(0!YWky2Sf9YU2!92HOk<_I5JNw|$f{BhuE{!IVUw0qltNbPp5ivekoXM>{}y|Aq44t}=Aa9T<(h1%EHM(T7gt)rF61`A$)h4O7JM7ResEV!eQ&pArj535_cQfB7_5Tcj?2N6b?EwCd*i01Rw0|jvlSPIG)EKvSDA2ZIiGsN7+#syB$e&`LE<KIN-gh;3qlJ)KhPJaCIR=T|hZY@`YCarv>ab+AU5~Za@PJS=nNURtdilU1@ou56C<dDVruR44qU*CeJjv_9sdQBw-#;Wc7m8()mlOS8@wPOqV++y5?M_9a9MT3P@m;5pKgokk-0s<2iUafU{IwKdW$r`$oV?kM~yF@!hgXg}M!G^+#9MvlZb$CQXZaYdmt)nWo*MH|g1-frbXitv3o^iUr6khRfaO$}A<l}lulNPT98c;)Oc$p*y!w{YX@aLKO6abGs4wX`MFYnhfSYBAuf|`~8dXuH3&)UvaP(iJ0_pXZBHY!7lqdF#!e4y6E&>^^akweBseLb<;hW`3AW3uMS(+zX0fs<d)d`WR;aeZ!^4cT!#ws%)j+J-0B8rSyAURp}uk-RCcjlYEb^La#L`)k?rtoCGl?CQf{coIFR-DfS{4eBAAIdhDcx~Ff?W}TYINuSK7WuM%CAH+|!U%$S3D-+|w8k?)%Ux#D5g8<Wf0LTY+>~xmKq@u2N*!8oUa1M3#aQ>4@>@RC0Fond#XM7DX1L|S;o1^G)G3tDq?ULD!Rq&DiK-a@da;|$dgu5R#jCV~T?Bw$KWVQ|BM-8Ur9F!tB<fecX>u*YWMOC?PD(`ExyQD`Dg(h%ullUBy3hAai59+<1;pauI&t2hGGzG;c9DRxk;(lu-42sISY>jcq4A?8(OcoxLhbPW0mrQ^%(CSM43jHZ#7r=vYPNWwk8Y)b6Jkjx1qS3xqQHmXV4Wi~=pop4(g<-~|4Ca!SBE)d05fie?S_}g!xB5UNrHYx=RPsX2*7vB#Wn|#SjwTVna&xIdZYV#IU%?oG6k-vrL$!opka>9S-4?H5zTZgXUX`Fn+2B=_8V-RxB*>nGM4pw6PS?8|l9reHw+6?uDr|=4pyg4<MmPt>Gb<gL78UW>PaJ{u|4EmpmYyqx@XM&c&ZOEok@zNQKT`xep4_@{^UqHy)DG`~-rXwI0Cmupumr?Cx|k#(%ik^@O!6)i@=}b{n5qY4!j{q#q7aMU)XSUZSaN~{cRwkN>Pft{V~rBae^aJ>t{}!R8kr$26B$FCTY&lRDZhyiqYYf1kLvfPr?vNAM*?3Kcg1XUKgR*y1feX`&jzv7@~i1LmkRt(t#nj)a>y1@gg)Zm6POsu!ht@8i6wCZlkun*)q@QnWP-IWQgFSqD+BrhN;qh(-4{T8P&ouP9hrooO-?QvtC!oe1T<{oatFKZfTU>Iah4jmOeih?6#hP@Zg=*KNbzitq#-fvi-ku1ypyVL1FG=JfyaPFlUJuZU?GH<UWi<=hm@k27>GN9U3iX~B@8(rNA*cYkb`m@&JO+|fCyD_Bd={@r0pfzpN$GHL6)dvmI7l|yZ2U4t)r|(sb>8K1SXzvVaw<|=g20>;-yv-HKK=jECun}A3#9`-m{`H>flcMd)_l*LF|J{J%;(uvF$>S^@&M&9ee5rBACk&M7g~FGB$&TP1g6ZE(-T~7amhF!y5ztCVeKcTZL!udo8k#zZi1HI~<%}TjrfT`b-5r8X6ZmDS9Idqy>!tpcN4t)QQ^%{E|mFGD<~94#atM=LLP!>LIGBasnr+ZeV$=eIDo5Ee~SR?{3Rw!Z7pA1kO<P!io_XEKNFa?~CeRsC22mJAJR@ts`TS;n>D|i(rPJrA93vCIH4w+tL}jDS(da^qCrmVFekcAb`XrW)@~3KdBEk8ok1TGv}#!!xe9+c*d9h>P{$Z6*v21FLfvDCp@O0?%bt`4_67#p^Rlb`5mul(igg<sc(1oNTN^<!~0cYL<NMHdWT1_U}PgD=QcsrnN&c{7s)!o2AWIQ#8mynMG1^OTk`>V&aAEQVuA=gcQFGI8vlE^;s<A@d&_*wlW@l`x|!UXfKreMgmlT49vn5#qVS~x%D)?h3@(|g6k;Z-@e}fk+?QQ7TOoHTg?(r{aj~>{?D}V!%xL18-<i5RafU}POT+FqA(tW{xBLCIWgkPVT=ERw?BbKG0gtyhBen7fHD=y444^Loe;Vy|+G>~xTx8QuWxaFaq&N=eS&T=bchMKLJ`_n1<LFD4C5&SpfeaW&C9VfG0!QL#ya9o!1HEV*dy^4~uoQv0f6C&=+T))$Mq3F2sZr>qlC>3ccr5?|4SiAxo%|s5@DkCsZ|2>*ou&WY!NkkqeW^J+`M-h|;!(}&z}QmQz@-d|^@->E?+B%F!kD=u2uVbi0}&uJ5?Mz#A629=fBle9w`?3~ea%tp?HA?2DLMP)En^}ifM(zqY2q`0GV|@qDBVh9xi<22Y411ED5=lrx0?9!IUU{Xy4qd~a8BPol)ixDtaeQh&c&z|(70t{MSfBBj~iDXvGRqStgc+^Lu6LIJ0SW3t;K70?3BG~P?h?MLWB3C1iU`dP&*A%>)C(pd~AW{$BN6u7y@z-E(+lG>x?YcRUil}B5kVB#p++qM^+gJWW-^o5-F*6wv3piLoEC_fNWPosSLR7opCPFXRK@(9ybI<Yahe#P%54=t{?NX?SThsCe}K!JA<96QntOJ#xbh=Q<!Iv8EffI5fJTWt#KkW6D{F?L^~(o3+SQQXsytx?<BKTF68HdX$%!ISj==7ZzX<YiJ}aBvq2H0MFUwIUjectJ6P-vj#?{pxZL4kq-#|OQv^Evu6krIMGDA2?^qV-(oR_8aPOcA1)dyvQmcsfkW!yB+OX2dQy>{%p@qSvo2@69mpJz^yxY^`vaFW-o5;*a&MkJ77mT|j%U$LOS#leVnNI}9jpRzd*h}m0>S=WCf3fY9kOMLm?Mg~EKDu1+QWj5xmAxH(kx-A-b*PVVf28A1u=AFU@@5u{a;O#;F<UHHk(bbhZj}6!;RJ6Yh*7QbulT30@X6{CA=2C*<!lvgDNfr~!bU7E;(AErTn0WseYgM-so&mJ##8|GHRixm1!3SFsU)=WB5m8XNwAIKgk(n--LOZp$>xT-V>gh!Ql|8&<%-tZ0bcDh>2kB9uL1OSg?qrKTQ>s%IzS$vLlI!Dwr=uNVpJl>DT|%+ou9%ZnNpx=%G`?JX)cG!&SmYQvwCcpK45}KZxom*OoG5i4ockF<@3Tk|BkM8<f(#TxGa?$7)T8EhuvM!UGfC!NSngoPO{|bR1fu38U*iP3A@|}^{#(hy)OM@_*a>e<XNh^&-@Bv7i~#2SO68dnsPpI{ma_$m1_iH-H;WFaH&GP-=_kk@GV*j)=$?kF{$gg1<X`SH$2kde1ZVrxG@lRLS=Y+yes)ISa2&Dd|g@?epDBP>Q8K*`iX)Gg#|ZIN^moFS!xG~H7_~i?WNfm#{%dmXOR=~Cxw1PFQJ?2ECJQ72Zpe1n{J$_@BD%y9E3BtsGefNm|W&kSP))n%vh`$m5#Re^^Kgmf;j{Fo|Q73Qu$zR)BMi}akWBEM%!1qZU;9?=vBmv*zJF^V=fFbD{N0BAqmOX8#{-^{!==ySzG4K&m_VC9#~t`)p4Y3hXj@T(-B*n=VtH9@pRiMqt`q;o(d`pRR>%_{-|KUely~@HuDk6z7)5CzUoB|OBu!uNc!=D9BThMB>NBL+FBe{lTF*6Rq51P5>^VBJ#+PDWWNu+F)R;v3utdN+kQFd^Tn>z5M44u#{oFR3J23Y2Gv8j1M4~!A#z-1Y*RjF&FP3@XV+-LJJcG+M%=@155lc!DM2=ZX2^WO{1Kl+bacY|1dY>iFuxbqcZ86mMA2`V{UR9=!C(_i(M3wY6IH(N`UhB2Ru@&~g+Y1$d{=u|94YlkakKK8FI22#pr?4n5{xFiqhc5ah+;fq4R&UR(lw-4E<C5-x{iG+UA2?~K5gaM;8C-Cu{|3g$go_z6FWqXr`&vXV#6_s^oTHC+<F^Rz8i|N%IpI*);Dnw>?|~6>y+P&9xU{KpCXNh3ie|+q@uF_2qAwv-#=Z??+vbSILMX2+-;0E+A`N~@L4&nvcvT$B=I7o0ccq~ROZCIrX5*53M)~c-(8?Y1wdc}iqFaYha@mRtVQ2b>&NLQU=<bj<%!@(50~fIBlKSs+cW-t=v?9b4mjM{o6TkJLn){Z?ci<|HZ&G<Q=gq*EFK7gekl<mLp2gSlM|ZWQrhZE2nBLudg59Wh!|l@dDp$E!lSD9;c$V*tTUGPSUus&xl%hmH0CW~{KageO(1F;vh|*jZV!Z_cUZPBz=HS$N7csUz}XCTfF!D9XU!~AktOrBs;6l<3eG9JY0)%uozo0!eY%#qJdl=Xu0n*chTLqalkWO5=U5p$ceEs2$?*+AljzWo@WwbK7~1%>E5n69$fhsg=)diH(no~uT6j2ON{#CYEFt)Js9Fp%{_rxy24SMOU=x_!yq=9KuAvRZm8GlP5r+eoG7#Z0<!J-Y^{6RA4%F1!58k#Uvj%514mO5x1ReU}bZ)WF)!Loq-8ye-QC(Ug#i4}hG+~1Y2VEkmO)*?bh<l1qAajUFj^1z1Gv(|OG9Zw`VZ|uY9{~m*IoNmvy}liwCACngsjb1XaCIxOByYc`<cGj*Q?&3jW%Rl34)IJd2nGOy74~_EeB-xD|1h~<w`QGaXtzPfYI4VzBK#@!lyP8YOIW(*SDwR~Uy072VENIG;{n*~u^0>{q1mQP|F{r_8-qt@$~!mg0W2Vmb-b1tglJ7U#xq9%6fPxS_>`Z|w&)z|;W<{D1(pO1aiX~7&mW1Dbvf398>o_CIaUq+VLshgj`bjDusOD~4hL=V*CeG#0FabfC(aiSazt4c9e5h|4vsKyIy4!t#a0k3<zP~&oY-@2TRTl>VJ&zt64R3%fgecZs-gU!FF(i%4Ep}SXx`VE-^;1PLyh1UYd$L#lL{fQF9T}oj*0)`6~I7%fn6gghTpJ4$<?toR~j1y<+U{CZ)1W~r&`MJ4F%OJs0cy!Q345nZ^{inTMI?bhE2JA#PYM5DqAA}z(CnRyVWAbCffulc<M~d4zAKrN~!4Zy<fxU`;eg)a>*LW+~?F=J<5W?&=}AxuZA8cxsrU=-`|<|Pr-`LakZtA#pm#X3T2cwd*EcTPh+wf?BIJa0vkD%R^}{Po$O<6?aEf@JiXcRLxaIA7-Iom*3Q?VzQH-Bz5A<bBez3sEt}LRT@t<OUWEWIj~3~Y!s|SD5Hvdk9W+O!YBcx7W%`bz1f>F_ogflB`>(T)YG)PznA6dGDZnPP05wo64K0F?+3lnC^nMG>WJH%Ok<5{3n=XSg_;}bVHGLBwu45Iz;o|rB8OdqzSa_f$0ZaRm5d{;fN6<)FMWCZAX7cWI?I{{&Od_w}8z9u{Q=&eDzKcCHgjvgurD5GjBpM75zM>M+Fi4By;=UE?1dN0_Vr^29_<*K&Zos>7(|yHdm|y?%WE@406QsfO4DG(P_8uZ58*VQN8Z;vQI%Hu>tfE(Sf()}BB8TALMYDEBwuM%}QS^=%`X9R18masqV}Zl2Hr7}uN{(;xy?0zNy!DB6^`gw%`ftU(Y2~ipOOGYRCll{Dt3d>v5<)rt_QTW$Pxr6Wu#h_~H%-9prAvltK`*6R-|E+-{1I&nes1uQV!fb7gt;$ROG5<CsUeH%3wnvld}h=VYc}G^wFDy@!C7Ri8Pv>Otmsm#UA9zf;eigu1mgE^f<iXj_ab%y>eyY`MJ$t=7=B<;UVci`-vxMoxQ04gBZA8k>xJ9FHS_O?LQ3leDniP>oG4&)X`5JKPg$-SI%m7B3J9FrFKePveiI`51?TJ<3z?+_cEB?Z9Rk6C=Y~L~a%uqzEat}ol@-|xm_E*T!=)8D?zu_C8Ubu=6ph7OLfQrdt~nma0n1eN0WJ13*rnXIH234{u|n_bcXR5x=$Oc@glX~)my##N8mJX5pZOaQiO<su>p7<wy4Z<P)bbUXJRHArRz&%roxk%#OJ1{`SiG8XDUJ<lda**;B*Oxt7^web!ep(}&AghggI3z0GZocD21!lkm~|V~o57P0O}2~lN|9Abp$wX1Onl8Ijpn^M1vxP9$vVl>1?Tli>(`P5_o~6{y3<+s5Y0^zGE+ldaJR@IOOk=s8sbgiEzowN^c9p)ftD+=jvMPhaH&=;h2W)puuGk!QE~bczT~dTeKkR=i?eZfL`tgI%hXoT4BIv(hHMKU%7qhHyjJ%-#@wh{7;xCBR((!eU>)q%9Q92@Xz6X2)}koc`5w%vzpz<8OU9x43|YX1T?gs2W$iY?@91pH>vtM=mqm-Uc1P6lgvu3d*i0oR1X-B^Hh8cLA5>=HFO}@1KLx=$mpm*@YA|9(KNc1Vbt-!dh42Q(rp&vx9hzp+$l+=R!Cwc}(zL~v4YZ{qDhEI#8J++<r!A1Y0_dft!~n4QdVt}Sf+q764={!bV-u83i34wadG|t`-9LJVSx?+jdtHC(qA>kjZYBKeXh02qDKJ9aM_;@dr<pZxX2UvKd?zV0(YZ{Nq49U$r8J12grK4s6wl2!Dlrb*OIX)+9$V288<QC*;=h<$kA`Lq9@P~q4=QxM7(1!ybf0K{|A}^dB{0W0_)zK@8Y2j=Mfm(18%xQ_FJ7+v64P0Wh^N-Z{=hB4>A6Lvt({!8Hmm@KWUIAGCnEXHhkf*)u3d7JkgW^Dbz-_tmP{KxU1>V1^i$v$H;@HBFs*Wz&K|lVrMsLGSd%kcM+PZ)A$%2DQmjKqBuifU)m`OaUu#;0!P*c-oTx-LP*iYqHSVhA?X^mrVycKk>`LXw2->^#OD7hr@4jlEGuZEQzJAobOgSPAu~XNxatHMfANO>nMKN7Z5q8$*qvGGYykafcjBg&8e&`4+ROBe7sL2gBHLnF)Q47JTXRG)p3y_EDas|JzVKnT=TY+4nt7@k`C?<qGxNZ22sCaJGCuY|^;dL&9k7-6<ecT<WWEKlc3_n+A<6Q~L)Dl}Gtp*qcNpgVGaHEEz4l9>1X=VH5iRlB*Mu?$0)ziA=MPwAv?y*9}xJG*U<ZDC~hJI7=@`uo0BPj1>h%wO+{^Ilw-P5wwKQ++o4qfMLS&ZWA09GY++SiRHw?$Hk(W*sW&Qs3noy>L*FFSyq<W-+Q)++R{s)P~g2p%UKk@`{gW)08+rJGpc>A}EDVr3akDDQZgrSZr}UVqD!o@wDL`*sXPA8;VK*@N6SqMQykq+GSfaAx{gq6^@hIZ|+Tol#d<shoHkOf4GJXu;uR*{P1mtb*Np1rv1r=4T44B-n4M<whhs<gJ~uEWOWlwoC0_#W#ZOBDxnUFGFk`trl=niWi?4tQ+pkx$XHey95g7sF%~}#JnEop(dt@u*8D$OuLnUKTHt%JzW*TYh<YD!nMHXhwbAl%!EcAkD7J;UskxJ0F5O4qlHUB;~&8+r_mS4YA{jEcYUFqhjh6?w1wtG`kP@&&Ig-N4#qz@Wm}FsV)klrhak0g$Z}7nEWAL3yO}ghw4M7`?iSSv%nUmDnuLET$JT^SGWgh}ZalVb%}9z)>~+1O;Z8`{vtky%3wS}!h}n*W;bp@?SSY&R4(u)~9}fX8W%LAc^;BxUd#yjF%XW{(GHEBWs-gFu2&b9eH9Xq&jYngPfm7G8K0(=c74Si|5OyE=UU&Z*hy}l30v{)Iz+kfM#gQEnAD{u2m-2zbOFY0ocz6lmb9m1a#ArYc0#6nxSF1KWCUy|x`Hpp_6f#_5gDmeIN20rgBvymJihny9cB15DA3)EYP?N(t!qIDGDh~jkGP!@#TC>^!KH2{bIoRO6K==L@!Wor?sr#MNUH&Dy8mVmgtM4pLO55T2D|D9pes(ADdV1K{h{MS2;>5SB>nkj)4c?O$1u=vJDJQ`;KSQthBo9<fYMj(~mF(^YPm4;~13sZ8EcJT%A}VE02Y9c;%$*C#YR#eBiVfoCB0>GlG6Nd&6<|tf$qay^g-0PfuyG&RhD`}U;stzj3?%gv>AboY9YqK?-dCTlqn^P5f5ZZ00u87~r!%DCn{EQ+N=Fou;*rszBw>6#Xoteh!2*NgqL!e1c!qQf7xJX8AcLU?EO`+bForu_L=<t8km+O$)_p;t(a8a>KY&o}H;_MCwWAavsu>xGmPHtlM}kW(rrbr^#~X7MI7T?wLTcd5CD&WY#KP$IYoM%x^A%4ngpp(VmNtkB2t*Kb0w*Q*9K4r-mENWo)6gkr%-KkQbZ|eBN&YCpF>_OB%vq8NsN+*smi<;$!GK`kpU14^4=%J{p;Pw80e6U+A0CrDQhSMleU>`OJ0t=i3A9-d0l<l0{uF>+E@n-KG%*%PDMJ_4`N~`Yq0Uw}F<}Z}u&p}oQf{(J+ts=kJ{VpFK`MfwHfl5Nbk3-BYL=o`RB^I32ZJiczYk-xQvFlJ<k)s^D4#W%aOU0?H#pb?E&#B<BU;%I@-Q1=c2%{cj&kM(GE#6hb=xW^;2$jk?u6cclZ$S7eqTC1ao0v?u5ZrruoA<Oq@Yg@rR|tHFSUP0DChDVPBu7^cId@%9#2rfVMx_|jwNR0_~rOad3%2Jt-PL(v?magKC4G=AQb5dIVsKb3H4gUop(@7G~Ak>$gibzzg|)loI(WQz_kSiKnf9daTsv-8YBOF+__;0JcE&Qb(tHp1d~{Zm&mSJJTM2?LLyHPfgqWow#xC{jDYbIR#apI!`QGE1Rk6X(57qd!X8Hi`1878V}uZb9<~!K8yp4{D1xZ)%5VT8M+PIWL%hAoOm7}{Ef~nE6BKyk(8!Gis8s8wZCn}qC4Zt*nw*U_F>eV&Y-U{{U<=Dcz-As%umP(IiYy0V=QQN0f><_tln`r)L8L2DCaVdj$)9Yq2F6aY>X~8otU86gO)(?vU`Nf@G59K22<ehR6{FvbT^{V0xT?P<`UH@wzX^PXz|ve<DieD~+8v<ex8i*gm-|iX13&3d(%&6KqO#<5y^sJ@ZI9niTml0@=-Bb9#fv|2pTBsl7M4Jx!M|AIiGeKPx~;e3mDmm%nZ_h3PEq?5eP0|@Ftu`u(_D-vOEQGJvsF=s7T*(XpJU{+fg+{*?w?v+nxp5zI?xP<j7^=03CorB<E_@IIePi)leDYAIO;(~B$wD4Gw&!FBJ62E%Vm&f*@aJtoodxOu<^F9X}3Vq+??ArDhsE$2iUEd7!g$83HVkocmO_sD1@*0u>eyB!VFL2(FqbiE_E^5Kq>(V3^swZgK}v+!|q@G6axp_CD>ok0nJF;>oCkwA(Qf|m^}f8OY^9|;=cKoW+~`3&qGiEuk1JuwU}Ex=U)f1l1OW&i#>p?M6~E~rrHv8v~e6QklAm2PL)9-Z?9(36o<w0yzP9MIGJ!hIi>i(&R1ZUFGHiOw4vDIz%H7~6gcxj`l@Cs)UxvyUj^Wd<s&V65F9YxLqUqSZ>^Pm*~;eaG2C+)t5mj@wermNZ$9EBTdI;cNxcFd>uiC#)Vi+9Te?k8<uoP|T}*26^jWbd(+Vu)gZt@+Ux|s&UjEn@AgouUt&8|dDKz)`zOcPY_a)MnVNe7-gID5~r*k^bB<e8SrjLvryY)x}g*Pe#!h;z|s3J2V4YX-ssmv^U`ZSO={RGz1NR#H7&6PlT16~U=8Ek;nB98s?=g1woBJ64-!=DerFw`u{yyyJ;!HX;t@?ayyZ50~iQSI5LK@DM`2LoRb)C9xLsaMI9WTe#iJv(p8zys*_F+)qtRT?^b<X@HI>pQ4dNwh*h8C;}qB)!Dtc`GehhH70EbtVBL2l~z${{-PfkhZmwZiGMuR<tFgDT4<T?EGO~S<@C$F7d2J<;Hzd_HzLYGypyQ6J^#CX%o*s(&K}qsF_h!iVP!P!|HFl3U>D>ewf6d?*dl4Nh6MaPS!;#-rcrr(l?QEr&}}Ia~K95iQrwSW!}G5Kh{#{PA+y`N*m0Ov;*)pjj<Vq!YK9io3>4~UfMe%ft&gKIDIXI*F9sDqMVQYkh!qEzXj)`@`YQZS3ok26Jq%k6ut~r7u99jp^9$=JU~1zxF=yzqo-7#Q7F4vG}QEk8jkAsNRn%KeLM2!^dfS|QbK*7Wv1aICo@=&gg!N*F9eNb6nLqQ7qb2=TeaKmZnv*$_kjf$T#a7c*iZ^ozSVM;6x4sN+1Pni6Mz4#Y_vt{jS#dUxpT4>sxf+fLy~oZ9OVP_2?v2~`tPCi+dmqLFaKAY%zrR1rGr(I_gO^<h<5Ar!-pnMy0A2C=W{|a=Sel;!y7f(th!P=V?h<z0l-}VOBqF|!c<WOEh6b?6COfhO<c4>GtN6c!^lw+vNk4hN7e&cz~=zU=qus-I(&v>xx*Aoh_RUvu$9*ef8AI4N)Igj>Xo6wuX0H03%DP2hQHR8kJ$iD^sT7SZMGleSFJ^Ul_kQaM2E2Q@7I8xK=Q?UJgh;2HgRxcLyS^3SvvjII&G<$_1@Ob&m(Ujb8<#x#^LYu?ajl00Lh;A1&xDf{4%f`i~1>Xk|9J{R8hC4n~z1YOcpnup-#0x7x}CL6seUH(SMs!>PDVYH?@`4Sz|eRGr^{M8C+_24=Rp7EL2-5hsu%f{3O%0I2*n(+OXun`iT-|a#^_}L$mkvHheCF7*{YGZtZk;xn)ZCBLPbIF{MGddz9Dn7f7GwFH*Oi?Dz_rue#e#3(FU?IaKq&R03X61R~4T145|*H$eE1xEqR7wc(NN2`r!KiZ0c9UY7IuLO@Jv3|lO;JvwEkAuRCbf|-f^1>tz`3119$rNmA`zLlb5?{{+uXKUF%@Tzlgcr*^Kv`&?AxFh&dwdRZ5$vik}mPnAR{JprAl)&%<Q0`!{iso?#DBuoonWq|tQjMb;5o7PLAW5s_BhWNG?0&w}M3cKf71jJThfVl?kne1M!6xWK^`&_M2PP1ot3k-N(YUP?Te5>P^szTYo)7x}d_Al=->Xhj1)Zg)N>f)Z$5}yl>#NG8x}FRrmyt1<68usJpRzbqjg(V%sbK-pC5QmSfA*ZjPCV~v&JHUoyj#PzPh5l@pPD-^rV#cJ*q0Kwt9N{72#v7zgz~NNXg$BTKHnUhWX2w`4;$XwTuN{d`_m6F65Nc;qL4r5)Kdic4oYSwzC?hAUupWMaTfCDJv-*)RMD04V8HOgzoiGK&3AC<hz>M!O@N;~p9+C>436=flxx%h`%z`J%sLgjMmdpDiLOEH+&s$}KFW9j*kkP6l@&eUQ4!+uQmB$+zvxb)iK}dML{|2WwJx7DAA&_ML%?VkG-NXp4&A+K&WckYWYg7Li@36;G7veIvzc&eA=7mOL&nv(8NkSFE&iCXbR7E1Dj<+>n3%-FHC8v`vSc9v+Uzj~fL`zC1G|FDx)v@%QG`(Kf?;8nIDR|LH6bhnp&zK+PJm%z`n#b7y>?+AV#?=SC<NEwZ9Xnb+V{MS!_3jmSlkSGp6<$jR)@|8v`!@lN0jtY4@UITbb8|w(!3>%TBm7^B5a*RzbH5sb*h~jS#X{1^s)u|E3?H0(Yj7N6U>*r{n3WPwlM!Ur;86EStoH<+(Hj+Su7KF3cX<`Nu7HJQ_T@rr}X<RKc`e{e;*xehJr|kN}<*|=Y~;=)wo!~??%Q(HVZkKyw1vCD$c;wz%2<oN{o5z3fgwi%EquX_7#`Zmf0NyajnwHbD)MRC@gmnrn^>Kns_fB^((sH>(SZRsix7Fcnt`J>`hi!+V`u_YfBI%Ae~q|>v$|&*hXBcbJucf%6Eli0MDUjC?09A3A9Nj;nb;)aE#dW6BD65wbz_jy`BdJ4b=z2^y~@PD>?LcoTSF=p!I=-ll-^GOyq!&#Ty>m>)gI}MU3}hJXt{x87MR#46%mHnhOiL5J<%;87pV4uJ_3Pf>0j8#(nh??9!<Or3Yn*3CdEooeep#)>|a7NG(HAQ{WhfVOKD&WeORl<?j9Ugyahgv;l0J03S>PfZWcV#{iW|5FM|jisM;!uE^~&2xtYQHiyT`IQ_&k1rQJR`x5AsKefJ_=@|vsg7Ao3lq7N1Qm?Cgk8@rT=jdD>@)+F^I0!cyQC1he0HC0pfSI;WUPp~iE!I~NP>%PJu@iOkuduH2T`<cpGOIZikoa1Xu4C{W_6+oG2^UwH35Q1eBua-gi6mz2niY>Lw8%xHl61Ac^3Pk?yWr`eK!YtmyzO8bR`PQNY*Wi(StPmk$Xo%i69{B}`wJLLoS8qbWG^3_C$u%)q(C~f?k#HGrNlVavK0h3(T&Mc>&oL*-O#&^F+y^TM^<~F2s#SHq&PNd|FVvIZsR2gOChGhb1*-G%ZX1#(!SLUtD=GkCp<)$@I%0$MST^g*BmPVrL9|JyEOO{srGK^p$as{_0)xAaB(;sn*2>B{d7BcP}JPO_j;NIwXnck6_(S3H`DMq{o_;cGwYv<J<PZ$`>0=I66&$_y%Q6;E26~S)dnF~b3TlH`{U4btC6)54?u*7y0JGpY!NvX8mE;8<=H1io7(j;W}LQoU28?i10HQC%fZ`gS+&s~ZDV(c>p&{FnX(|c{3ksj>K<<+3pavnN0<^Vv=!a#xvr#4V)X8DJJDJ4USb799yUO=h%?VD5cvPH9~4d50nODR#MPnftl_Hfi(EVa6FK20{337cR6WQIHD}H|jn982LdP=_Md_7uuI2DDC?a&&`BK~7((Ca!v?z>Jk%*!*1C71Mvg}<5`#C6$CG&IKoLqQR_&MU5$)tzv^q3wI8ABT(ro|V&wC#aG5$$HQ6=lNv6TzkYrXgumZ4#EX^sSoEVrAW_nR!?@zx=^*J|YZ%@O<uCY)9E8Lva#N{3{>!f%M!U0auH3OoyWim3Qh4J9D2sEBS=M#|(@yU7aTzne2FUHdE3ynVZO&HSSG=5Ti-)lxdL1Y%5L&;hT*usWF{J(@a?=_Sr>U*uiCr91E(VU>K}y9kj<)DrZX)BANQtqcEu7C>~Bta1}__Ef$Upu&*CbSe^k!hQxBt(Q0|1*8BSj6r)y^f<24(*m^{T$mM_+Q&IwA>kiAQME-U5P?*HeBsy`>%TmtF4+jwPiGe0ba9odgph-a4Rzz`Ubdn8!d##q0-w0)cQn(5=nZ6f;XoVGX9@H(mVgv{b@!#(V$keZ;Z&m71bZ;7j7NGmfFr@;`uTPIDetYk#{o*NV3aX?}xps(Lj8NCRn!5sn-l#Se0LfoA<)9?|f@@5ho;(krD>i|6eWUCw^r}yUC;DqO54y0|SSdbQ>#!{>Wd$#-BNovru6fA13QfcXK=Mc183`2-wof{bVY>WX;6J^aSK$5_K2+dmImwcU5D_39PCdIhbMS{W20LV`+tiLAv-mr3V0qrDD5M;i1iLz?q2Bo@LK8E59eleKV_4*n`EW_^A;Y~u(=CL(fodqGT2S&VJWeF26Vx*d_8izP0@{aaz)ud($v)Y0`zx@FIPz@$tJ%&<WL=qQ1nQzMq_ZPIm0vvR5iXh3cqL>lDm%~*wTK3)gFde=t;NR{U{;*uIGvw5x&AN*FV);}4m$zHozklTL-)3J_F2X`<Xg^o#ZdLIy*->;HLxn6tt7nnwWmVB^>hvQu+v**B=vNB^Tg(?UZ7pGKqfR|_9dkF_EsvoI+N`RS*~8z6)4w;Bwfv^=3qlDPOICUJ#RUvt-JlcuIQ%lv%6{4+hMuHj`cl=+ov8y__$?y!R~fZ)mO7OnW65bxT06K&n)2eV1l7hM8E|GSYTd}>fe}<Mm;SL`w-nxpp-~Kgv#60Wz#UyqqrP?C*@|=0o~?$*k%@KsP_)3ZlVQu^9Z{tpzGlm^)KHW1?&kCiS?vg{r*du@6j{{d=u^c%*oV#hY_IQ$-&Buk-gDSxZChDx~V$PmaR38J<x+4ZMvp#$(f&lS|Pj!(~uvv6ZN}b7OS3I59%UJ83?AD5&9jGLn%%261F%h+(RBI-W8JyZ}w_TMeq#1H{lVdfwAQnj4sEZY+om(BEgDdip2ui+Zs~;fj)^0EL02+p`I-w)L(@iaeyfp5!faG%vztYR=T$TM?(AsKWD9d`9>z}((7dTtgKetJa5=k6@rww33OHzHc@g`aOZlLS&Xwh`TxRbQElUMXP{;`Ari7<ws6U=58&cf{(qQV$`26;B|d8MA7sn%%56H%y*|YvVrK4V{yrgS#;vaNh9>y#OYC+4SFKB_G;Xb{79iP&1b@{E{}3TYb*;piUA${EZZQA!97#E~OG1O&Sg4_6d18WEhENit^(q6H!N_qeWXe9gZufVE%d75=m;wFz@-7XGMA&Yj8gNzS=MPceI_d*lJS5*RP{w&#*UzB<SuANn(xe5s2B$E)Q*t_aU2<P!FQ75>`zFXmbezAoV_Tw%8SPkD33|mW1Tr#jfG(jp4}HA&)o4MV<Q<IBkn9wLKIPkDZ@^3$rz^kYN|X_Z3j!3=440e|tKjd~>R2gF{>7*zSg8y%LR=p$70XMr1VVMrz#c#Ulr&43y#^k}iW@YBs@g51`_!bIkjeM-i#Q#3W4#%)&t7J!`;IO<$3VCJRWT+?iILI5DO?_PX&U_QBQ%4#9Ze6YAs6jKmgKN+r2{Q>QsN6nPK+%-st{`T2X|bHhwFqj094G2hvj6nH0N_0`IicG*AQeu28Ojq!J2P$!_yEA4lCWGz}(4zYAr1y>o;N%#7b7gYy<)V5WKD>#1f@_;tH-^QRWKce;LY7rzx=;pY_f7I5*J~17^Mt*RGh~7U+6`>s2FO&D*pk`G=(~Auv<Ymaorlr|XgTvlyKx+=N8chF}Q4bT2KbnR-&|Is{&n0r}Y)^|$tXc9y10;<MXcwx#aZW0xp|MN|OJ_p0m$5W&T2_30Dlt+JB^ygk46n*YKCZ#{c}x6a&%vVY16sQS!pX_qSJ0^ZUpIAe%31uIP9?t~GM)%pzDvC7de2*ZV6G-^M2t<;b3Wd-H6N#8Wl!%as^fQffXE&tF8Uf%|52Pzo*dPfU9$yCX*o<*YSuzPSSn0iVZ*VH$;7R7=Omyl$gJX~P`b;5X^!55%iSu|>hVE9bngj@TjN0)w0VB>BA^P)^qFZX5o9Xo832SV)LYm@F@wITKqVp6l914nYRO3?Zw(Jc!N6TXclc4HC?BTMt$rX2Bym)?X&<TxGqsClfsWgem%?=uq~<?7G1=uFMJvnllK+)Vf9#f{w%Fe|ae&=<vs6O0rimmSv#)Z<wpHdxjod#QEM<cfD$(+LHbTeEREtp}k&cB3RPK-3KtGK{Je??os^m+Dk(D*>_0bT6$?f_+2d+Qd<umNsxaV7^#o+M%dzmTw*?R6B_f_Fq!bxe!fhp3^9psRcX9A+ZQn`X#XA$VRJuC~3N{W=Xy)N1Su58PE*`{~^;#i$RpLih0k_EHIZQ+XXIYm*D`2LKn9!O)oTB!HxLc1U!2D!)SMy!p$h*2cZb%k;0nUs2u#^6aIIhCYsTvQnoj<G`uEvFRJp1C#$`A=(bk&lC*@q+8)mLBh1I9X=7BhtG}aUIk^*O9jjCQd%IjR-dUeb<Y?zCz!~9?7?KfGH~G-V<Lsj^v4IJZ5AI=$Vfdh3A)GI^m-;uYjtXMjv!2m0#$$gw9&|_pU$&Kp#!Sf;y&)X(T)v9>7=j>yR?EwmOi+i0sc2p7sr$=r%bt2j4~;tXnc`i7pv|ps5R_d5JXL}-JP<zyJR0%|G|Z8-5w)sD2I}X%Uk@W!dvtmgGL@i&vtd0z&{i~H<Q8!9)c&F>j0Y*qRn8*#*ePLh0edO_4~@jfz7Q)dhZ?`eTyhHv637wf`P=GJ@P83ZSbvrEkdcYmX2#xz$b(JFpc}r$SVfPGEIMG2EsP?v@9(AZ%1;%gxVE$zUTnx3anyz-x~L1nR{iMtkCFg0l+f{qmAb`=?F0E1U$}QLm?g4}P@Dr!-49k$<s@p-!AQOej1D{OwwW|iH@!V}fX7F{#fV=GqJQNh93C4-GSzbJ8}_8u$f(o`^;TD*JfEY|+JXye&N?;8IHACm&hwqc3LK_cOl1N`7x+y>*vg;*4nz~qVFf?o#J6NJF$H9SmA4SaacAP^u1ZybDSV{WUJlkKzRF^Ng2(JA&xstI1zw7+K4RUA5Q`w4xVAsev0omF4(fbOAkHUh1zt~4TzrF?`>Gy#%rhFond8Gx@P~dx_(cuV`@r145R4C*?l;8lVxr(H$m*2~CgbTm1lSpVQ8fo$EDY1HuSa0`v29tjFfsy+$%yg1%@-j%4{Xwdw-w1LCLxOh={FIuSa3-P1tB@&{$vDBWdP`}!>xyta?6FoQ99rwIVg^X5(bhj;&w*lt?HKDz*hm8H%q-OYlEG4^xh?q|MO-G!W`4T=`Vu_{M8iTl+}Rcu%?-meA`6P;}_YPQ53)UtI)kAIz@p&aV9cS;%Z&65h->{P_Sw?h7)JC)XSDzbJX;h=?m@Q5#}}HRtK&DcP-BkXMpcKsbFdJz9(lvMDhe-%K(mnk;D>%*i9#1>N<3tBiRf&IStk$FDD47Hb}O=%#j0|O~Nz(%^P)0s8W6m_`9k?z^q-^XVuhw#I2((MhEBN7a&4w8(Er<Kn6Q~(2S&n0lic%0qg98zFK^_Kpb*s_<13S)s%riMKv$37oVnAQwpLOM6VSqQC=`AgvK~9>aAa?EtU_1$*4~$(H%RLh6f*U>UkS5*jaw*)Yu2e)elPd*gc{gO1RHF@Ta)<drU*2FI*LZAElp1!jg!aAi0qyofTX~%!>3s+?0xVV8rX;$I15Gz2VgZVrK&>x5OyWTelyYt|DUGT+tyR&>`lBMuNs0mtHv$aoc=-wTocJfk&h^yJrxqRHxJ?a<Pt0KvYQr)6|gCx)bYJqRH2`^f;@M12`yndeS8?$xRD(^(4s*gneNy=JCTp6tHR;k{H1YALXfaQ*$KM)1#417x?p^!1%2=7$Dph%=$Z|W62vCrV!QWn?P$+H|4iXc5LB~eM4}erK%eK)~Ec6&1mogq}zxXS3Y`+tJlEE6o0H&e-eR!{!-H_zD{UMNdA=STc%WM=p-I4-9rnwry6WEzJeN%`V|7_imAvFt6BA$2Q-Tg@m#_IFxjofYE0)y-{QB^WGw;jTP31`z@klS77~4J>~T)nYgVjAn7QAQgp6B#r#QTlF<LWy_`Pau9*0-V&L8Ulk~gY~$;$PHMaFcn07cIIUqH=A@;>4Q%$mgsnoL|;w^K8R|8xDTmC{0hlOX6O&U8-;Ed%=PalC3&O`IDYyA4q8V<*4{3XG1<z1Sq;Ry1X#b%ELoZ;AVIJa3F3aUUg`&rpsMmCJUOYxWNR?$!-`iRwdF;cj`6Al`baE^b(q$UaYSqVzEill(~`ZsU8wLwWq#M(;*i;<MXQr-RcE^T<8!szB5dD7xb>b-52EW-V(g8X}btp2kb>F~m`J94sVpoA6jN*%1+-aPo333hT&gFBPevdY{@U!6LcH$?_JG54QK>@7ZlrD^A-6(?SWVP6=T7KpnqfUwi@M%5a@Zvz!~417TzEf^h6&SX<(&a@xu(w2bJ3v|oaO_J<ni6dG!H@x(c-;=@WZTH_|On}uoKi>CxB6L9&s6H)ypyn<^@W1SblcF`IDMqY`ie_RrM`WV?KGe+bqfo|lI<r4!Pq-6t+6bM?mA5PEs5Ey*OMX9VIiFt+5FJdZplyWxhk|@zrx`*MIH@w*jfXZ*kd(_Y*Ev&&Xm`W7O;50tKRS~|=DSAqo!ijI;09$6Th~;UZI`CR#Fc218aY`zp>_)rwKFQjwkSnw=^hSXL=#cS(U*#1NEta^nOr%$Ictyy+1HXq@<D<n;MD1&m4v*g%yO>BG9W-wfYg>C|O%|OG6%ZI=RjeqIbjfltlt@~~SpYKfUcY3mKP4HFz@?R&&URP>4npLE1OpNYi3Eqh0O~W6;-0pg{5a0YKqPJ=PoC-HK8j<ON+ssk5G_sg@_$HZ_zL{y7r3;qXV7vEmD5HVf|oBuXpa=zN2E>R0;ca4j#bh{9iGY_5dlg=nTO4`z;MsgF!X7$jw%WSrtfryjkyMiuY6SJm<2Vq1u?K8DV#0TE*LLp+>^f-p;`tqT=U=zKu0r$z_BPGcO3<?+G^rgR7PF|crA+Q11XY2`Ts8A^Pw(6q9m6ngWkTH*bkjCSLt<$>FCFc2<7%XQv+K6YaEDSh<TC9<-PisF8qk1e5Qag9b-i>2i?Ub7#(QP)f-_Cf2k#9x9FQ?Blwmy#}O;6jGaf)3~soax&Xqt6j9~yOc%{qc$yM?qxxObfC+_>gIhQ%hq$$-#aX3VHb0|ny5J)xYERmzw-jh1l(*>pPwXV?pG99cq^2GX9~+~U2BVSTBV~@w1A40GmUHk)_GoDWk>1^<lw%ZJi92u$Fgy6pxtE0t%r$>axyd$Mbs4b~N%*ma$w$|R`~+{8A<YQGmSg_dU6HJ2XHH;7T%(-T-av+4yFmtu{6jQb1llfkivY~}8{zJc$6?RVu4dgOb1&mcy9Qd*RpZ_h$)=uWmV@Xzd#*`-J4w|F>MIHJd~C4*V}`fQMQ3E-1vR*|#^D8KXjhzsuqHB#uRuDCkLVXssy3lE1r~oQj^*w}&XbTk9Z+@mu5fQazGW}1A`r~VirDTZO$KXBkzS=e41=RzlPjD3Z!7<zu+sUN+Gm;VLpu>I*$JDNHHOQgfTekkZeuBb`8j%w6R`st1W%x7SIN@-H3Gqt@544^>DKnOcC$05qvvN50aDg1j6thUkgDn31<*%cG(z@VGnikq)pa<f-)=)s_f(XZNg+Y|e6{Oq>J2CmMSWC8ueBPZ<?xxn2o9^d!zD)jABP!dkGlWwi)Bn{ne9>_IN$WV{C?H!JzdW4QS8}1SorZu6N&szFhGL_Ox6NPdpJj>JvKA$C7sxnue;1=AcK#t*h7!+7Nu4Mu#28SK&=9fZc=jaFm;KS3B^z$4+@~Jt7jsFIpSAg;bYEDlGzks$TTX$$vw-9bbNPpG&l5LwaStZx@}Ff0eP5VeQ)vfQ5bMTo5%1f1JT*il}@119Mw^G;#X*R!ne*GwLIqmRgDURr}z8FI~JHG2>2N4EXNA_$Z&&O8wRULHjszQ2#1TA0Gu-ZU3Lc)pkgFm{AwwZNu}FhLAYYUMbWc4tDlzE;}nSpQX+^CwHGh(i0HJa(sGRQo*V+8gmBcm+=EsNV4$jp_frQwI3;_R_55(V?AjsJRw>YtWyJm@?nIWlejecwHobxm2C*JaZcC`>g@GYku~sgP2<;$fS<i)qE>~OBi+2&YG47Cq_t;V`D>6SKfeI?uNTqHlTgc-t1?2Zv&o-$k>7zQsKwVAC)w7)XxZL?MWlTGe$cHY%#dS|*eG_t-tXIlhq@EmNjjT4T*R37YYF1Cjmnzol%M$i$U|$h;`g^rs7ju!jg^&9ORZq^I0&~GD1e(cUwk6yA*r^%cMZUkELPuji?I673d6&HDk+E`$VA?+t$r-gm0*)xZPLXCX4LKyCI|w!6H;&wc(N9frT9IdsQLfpLzXp!SEiJ{3PXoD5{bW9YX)JV(mN7e)o`MyKp-1gXLZJBZ47Vz9aC$%{4VYk%5{g<EUM4$1)GV5usVn}}6F3AcX~29)_q#E%<M<x3EbJHfQ^969zei;afK@|t)4PmDMpGnyJX#K=w6{hjy4}5$D)NJfYf^`#=YuB4d|5L~keb1aN+^QpM7xN0fRKRjY_#j@p}<hMm0<CaunwTMMsD<zjCB5zj7sLfXW2c3NJ5>?@I&@<;JwNbZP?^Y>Kg$=&mOe6HjcD=@Hy#J54!{}C1%GG*XRrWf~<Uf&>^acsm!9h4K{3_agrieSJ<5V3KH^$H-`&8Ryes-3W~K%J}?Lj5Z|kPix96t{YOYps1Ou+*9uEgu?|FJlS;D3T0z1-^tb0;F3!c~gepO&sD}21I5Ljv=?qv5ds@P>Fir$p7&Co(LbaSLvJha0c@aGA^f?0a&wFc~)>bsg2IXglc5!8bFV3bjE7`HQoUjbKOc#A(g+Bs7KF)Mbpzv}z5C}<f?ZYCR<D^V1Uku8Gv6=kWF=$Xa8nfcSoqGwXu>gqJ!vgi1Dp-BkO<^6Up&M4A;g*AO5S6Jxa9<wmI*1ZNx?gD#A1i=Df*kc$?Bp&*072+CY{d9yf^be`_>T=10&UDrXxy9xL+twbGU5S5naC1+h-!8=vg$N9lB3#94zu$rei(|Uva%6H1x;Q{=JZjkpV@SFUcH|(*0ov%+a~0a@u$9(13|oq3S5Q&CM0t$Ad%Y?5a|s7+)XNKScUFCODCgNFCQl=)c&ZVDu_s~++4veiR3RqfDkZH5M}^j0A>ITA!bVa_>V|Vi*-wKW&HE`K<7Rq0NTT-Y41W!G1aW+)r9hsU(kE6m6h2z@gn@<B2*_gy`mSfAiguQm0lTqoWD4KJr8}Z;)W2u1^;oP#+;{Iuv!u?Gc7Oj9GY~FN>1LCR*+iSl)ZeRyMv^P`t+(++1B<AU<CsUvnYDp<A}WDAxRoaW|k>e&^>QSX025et+`cgiZ-Tc&7Vsz=G{@#D1~+<DVsi<&N-#JshC#P=(Z!)-J2PyY;!ceEpoj%3Kx8<ILUt-#x|J62J0>2&A$g-PSZ4H?8JK&YMQ9Tl>up;7Rqz>3?IxgeinXQJwKH32C7ztoZD96K0!oH=FySu^J348dg5>u8smG_1*2yQaRR7^G49+pIe){RLrGQ#VN=!yE+)hTmv-RVo>HI=5EOL8!X+W#!UUIs284sExs1uw1_=qNu|aNM6j~LGdA<w|9x;!JE~<~gUROGu%>2rCG$suVjf*6O`~egxeMxHdcSKK*jyJx@%ZU-4ty3&g-sxtRjSj|$=6nH#z`Rq8Hk-6(5=yOt53z9!GHm1Zt`n<H#)0h97h;!4AnNi6!VB^9tPz${KX)`9MAWB)|A*hIr%92aj^lzFYybauq(t<^h|0`E|8|;>FAIw1Vmk%GlI95e$vR#+CJ@7B1jLoO6AEA}nMz3dGlck-PC)ekIs%BcqH}qVjNV@&Je{=B+f0%i@>rs63@6~GuRSbEk)hD}5W%y3;lwHJ47_8;+681UDTR4Pe%1y!;$7+sa26?4v4kpkal?taRXL53;)ykTnO9r49Bixg@*bu={$?wRi1;^HsbLv$PVU?!u&-g#<hB-kufQ=3G>g^(`!855ox|$<YS;zUToWWFsx}MMZ`;CeI38e4k}EHo-gZK`|K+a73zMdT0qfr#A7G+ST%<eTUFFj$)UH=YM0d1n37Sj<&URz7Xyrdd!$Tkf^Vkq_^m&Lk1-W!vs(s=y{0=%t4f5f<S9Avo-<vAx(RJ+7qLtSqU?7Rq+?97yVfQ#okl5Ao4^g*HZt_G5rP#>vFbPN5m`V8rma>&?%WDX*q0(}lvF>yY4SX`eS<L`A`PlGSKcl}#V^)sC?8pd#>O4y=VR-lehrCfg#V1thD5xR>VW_nE6r;bWgU{@iRDj7OgfW8&Ayp+`nY-cyS6<n|SyjUA8%&FTGO?1?J*ydNQVh)rQ*SDe4(=Bm8N`w<ewiXYq@%}%wm||cQm}THbL7L~`LFV)+ak9on!rch@q+sH6}++m7G>yS-eY&8C4F{zOl`ek39Y`9W$$mWC19ulQP*8`u+!K)(eoTh9VRUVhP9y3CE64p{wLOr4V-K2Pl42^@az!QxJT63FV1Lx&=@FOx1_6K-HI>`LGOt;u;+$O=38`8(OHn^Vd;96T_*z*{i%W#7F{Y7>Kaxequ1aSQ59_i`DM-^PnyUZzBUSZJ^E5EJwO0nkV1gMkM#dxoAzWT*{elr-X)_#W6UtsS>7e}NXUAm3%>`fW!3M4$L;ox=RKhc-ZVzP@yR>n?iw<kkK@z!vhs+xd`g2im-O-dOD&0&Ytjo1{oQ|@t7WuCDpj<;4~Otl!USX0NA{C&aaGePDsyWeF_rk5U}TS-1dWkJ#j7(R;_zRzQ&kRQbvl#P1CdM%BvpCHG@K*d8=Ad7druGI;|@(U;a_zOhx92;d=7i+OC(3;xZk<qIn6bC_*unXy%Lm{jN6?a*TjxUnYOEUZV*f^?Y6p__|GZG!_k=g4v?BNd$=Z%w~<jFDl@lnjm5A@utQrgqnbEWNS>@FZnU0d2D+j1ELt^q1l~by8MMd$)ujqyrBpKp;fiUE#}c*YBEMq+R;PFyD#ZM4DXO<K;yFaZHayVG!A8(z&4HV~@zrd1Y<EGkwFL>)k%u}uegG<NZ>-p3{D)dx(gt-hoaVy0NNs4p@*56yr<nQYZq;@V&#&kYx*yAUn%Gu4!S+XQL=2_0IY)9`zQs|g$xt-Hb_wOj8(4?N5kgB@`(;x4w=^^j1gvOfumw~>0wcyy@DGV=!%*B}#-Z1a*Rc}bh!zJI!ZVQJu?B(dSBD!|PnysGg#d6Y3ndE}Y|()12XvrMDOGGymTv<MqYYaSNf`taMuOmvFXviykcN8{lInED8h0+UuPV%(vs+CG`R0x}I@X#$R<B49%GWX&ie9#+xz7C3p$un%LM5~=J_$8j2g7uw*V+Z<{K7`?M_idp`&?EBOsOu-y}I@?rbD?hEg`)XYbLZR5g+}AhO6^4NK3$gQcdem9uc=Sr(Lp(mPRfV=X&|4S6r2^wQtW6;&O*NtCvwxotdoleq!3m$c*4)nW3ERjONZ&Y;bHp92T;B<0$h6#1Gto1j3{wTb6R`z~kj7*llT86*}Un*(-(qE{)8`Ry+&vD|HIKfjqqB2_T!BB-}lSg4{#ztOM-fp5^_PNq_(hm0he*S}9&4ju7Rt5EDgx0_BmsarGXgr`EEf7V`%!w*qf+Jy<A5v=L(I{}m#jE?6<JLuhc}8jG{sTv;%p^8{}D9xre#)eJJ4I;FMMsB*!8lM(C}Fv}=-+G^8{N#qalSoC^>Or<%4%a|df(P1k|vlRL&6k)B7x7e72Ak7L9i)YVDJ|@xZJwHF9w9t||dE0zZ%{GHo?h$2MnIET3Yj^{ip6{e5NDyus(m=_ihMS@jytsp6RfE~D+i%T0s?iJpbHMOQ%Vk`PYOrR2eO=^DIHGNI;$j?fK-eu$+1Yl@v>W?mNn;)Rlz?N1RyTp&?_Pt7vE?`fTV&NNu}+XbVo0E1c5jkUprHP{<4mxv#bQeFGGa~&OZUKg+u5Vbf92cgpHp4=><TyZ{>Yn9K#8L=iNCsd#CDaScs*#9z%C(F)Q@YlrcS~K_&Lwu;OCUFg`X=5$S+X<4Ix|_n;)+wCtqw{ANltq9Z(#cFe6%_R8IpjXjogyq(l`7HE`>PF@`l77_aIJVFQ)k12g~nWf-8RF+6#9TX+*PuGakUKM_7|=y`)xVC;h@DUNr>9PZSZA8|qyal%~`o-$8@ugKa~N>AN6LAX{8RzW`8>>)WUE-4unNBWLX#j%4ed+H*G@wMoP{s~)7MbT1)KKE>gQw7*ez$D5sfK2R2@S^Sl{)Ii2)<7-ezc{QkMfPN9ltU1A!Ex`>t`ccd)VDMGiF99KOb#geCpQnPi<<>T1qyaQ2Um@235^8fT1f=;LQe{VKkl8lC&%qkggFOq(w_I8cU^<;Y|!MrJa_`Eg=}tpqI#00AaBZd`-=G{TD++AIFjkY)6VzJq8Tgxv5K#?7T6dM<`r9b@^X8`mNB3!o;R;~dni_#>V7AB+#Q`*r1Q=7phrNh0W#nMnUb0;jTqQLR&~LGLoE8vw#w3T;0CQPmM3<&o|-uIaRRRTvSN@A-<T-bS%;4k>n0^5AhbV9%P%&h>i4=4oJxmyzcY^w63Bi=NF8-V&jxxBNrF(c%|v8!a)MZ(fg%F)IZ8gd#r=ooO@>pb%xd*t$UYVa$}$5H4uP@)qTaQ0LADwYO?nE-0iFz&Dv{Z&Ae5&So=eq<RX%3L|E11e*X|n$sp#`jFo{#cU!@b#vl~)j_Gw;YemiCFE%`$asDzP8sciA-pIz^bnOPhHA0rF0vz$sn38L`A+D4dHi-;*_`utDjjy@cg6yk4sz95qQ+rpEYid+eY5y6*iC&_mWAZUT}LB;Dusi8F6@!R%Y$#Eg6K9hd8+83zK4gka5_&A887o*QMK5~dx@rB;d5#=Ap3%`JW0lzK>*oEy^dZmQD#S8m`{6f7Az%YRd1naj02Oh(>vx9zfmho<@HK9)}3~`Yd9aNcw{(M{nJ1`UU>6LG|(@IB?QWRv>S4m;(t!;rrE_+QIVo%vseBq|x8p$nMzD)}19i#t*BxWJ|`FkL+g&za7+l+ickL00;cSO_aFw7rf(;FB}r-c7(Zo4oC!=9ch-E}}4_3cZ0fu=zmRI9@yh^kPC`O}%DRMn{p=vOmr>emq-w2Sh#jd~2k#>OJwo@VI;txLV0Gj>H8F-8d0jvAL3hzL18HI8dT(nC7T0Lb<MJ<|mbb~Y3{Nb!i_n>soNWh@T=+a)R=`w~|SB=}oTUl_@3v@7@J8pw0Pt30Hyfj<9C9H{%H1yP1}8#|wfA=RGaiVx?!{z*cj!cn@T-xbg+x2J5cv3kVx%Oxa^EiS@74hI&Az(`xjQK-SdzximTB-P1MFjA7*k7zP>%?9Lc0O9p-z-<7~Sd&}~)yi0>LK$~ec?M@CUr1Bnn$PbAZu?b(KeZ0>Sitxo_kCbVIfpI;K)U~t`@m>O^%8tcK*V_8cN|1~(@rCZ7x9Om*4z4^`JYAqha0+Q$2r(^+VEBzt*YryA9wedTpZlx4_OTPtvN!<^oFGLnaVtMz-8*6Lx}zH5n|mr)y_QW6TlU3ws8q=4whnB`yhY<y`D`GOboxO@UMF8pOc6$jH>t&67L(aSbFt&7I}CwRykA(cfE2?z~Eb+@oe=YJVfMn>2P)S<|Gpv=^q84t`y`Nd9)><(N`pUDo9U$Fr<PPKk6Fgyq~vEwi}+;3IklfZ%e-%4SX!td`H?Gxv8crzINCg<N6`xgBsy+Aku-|@?-qQur)RMmzC65o(97+dI>Set-Uzb(0Y864`c+LT+oyVouBjM7x`}`PUq>r<xk7_w;(0UTwW98i*^tfjL}?rpYV{-N#t}o9eQrlFvr`h%4l;ODT+5KJ~Xwl+r=%5yphyG0&z8vT#+lFCsfMX0f#A_=Pd{`P@K0g%qZ0dz^3X4#~UNvaqvL);8hvOWM5JZXz1m&3by<_vBkgrE<#dTs5=rrmJ<YA{&Y9XWA`SHQ03-s7c1=C+Rd1Mk~*w>>~p&+c_OD@xa>2*4%h%34_*(pb*Wh1JdiS}7pp5u7gkKJcbV*&3DyuaVljoO+EdEBlm?6)eFc|;*c#Z0M_U?OvFq?#wsads%)>==(TRA1sYT>vWQ(X}&nG6T{~%JCHIu%fIYhsPB53vGS>E*wP>*0FN@yq=Q<38UyUAjSu+50Cc}#22O5LN4FKPjG1&C;^L*&#ARI0%thHlMmvXt`>%Cu=Hcp7;-KH-q|IVS;BNz328ViqE5Rm0{`l|slQ_K_Q6n$CV62bt_r2ULc{Ux=IR6<0HH>94^n8U0=(DdP42!3^sd%QP!)p$Te6FtoGsCI4s;32jfWmqL0<wtsr!!UH0fA0Z+(pR^bF7-hHAY|8hc;?t|jvz=&51E?v?e{UuqerCtWE|~KJqrn|kx1iUc!bVL8qj~s`PWot<2Ym{;INNOhMJr9_?xCxoVlv@5UHJRRlp%Lp7|BI0$8sm%F+?31C9=Gra<_zu3qjYjLl7*I<BesmBldunnWTji1tvx+q*ng{dTC_vn66ph>-rnS=79a|IoNlWL8|#e`klOI<#GliK0>pf3<aSM<P%Wi&-O{TnJI4?4Hv{F%f1$Tr~}GASvEibONi6~JjXBCUG}%wF92BMy(embePO>vmI1HifGcd|!I7$}a?4|oz1wy|yOc7elv3oEJNu#A1?m5X*M|^U15yJw0}l@BQf`IT=k(epu3X}z$?}aXk%~+2He@1AM-8)yO!~9^4l?8Pc2#@jA|Y)9iBY3=Bm}178tN#Ye-bqtghy-}Z4wlT-blr|gCc0s|9XM|sw$W4r@FA$_gC8eDS8h1dJ~`4RqtIT0yPeUMM1=9_GZpjQY$GTVd=fNSh`?BJjH9G-z$8)#S~WSw-x+m7XR3SrGApusoSmJ;<0{vF^wEEJa)Z*Pijw9XV|9N&KqNHvvoTmM?OJ`OV~|*J>Oke6-2~B|LU{DcD4|e3DjhoxNj6iwJwN30cA&+_FOp>sT)i}2AF{Y25Jknh2BnEyMBIc*Pp+JzNOvuCrO|2n3165kNN(`jOU7_H}x~X%jzh&IQ5*m2E&CRn*j<DsKNy&Tjf2vY03<`VDwP1`HdiuY)W~m6at7B)**8UeERC3MWQZuK}4bax1iVeI$aCWR4ipZi=xparD9D~a5~~>B1Mzips9#B6**C%QAR3+Y1nO;Fl%628fhL&t>Jde{?SyJh&Y-=sc6$fYgweKuEr)gF>-z%U(J(+&jRAn%-58;=s>myA0O?bcu)i*%P=29Q3U-y>mOu~p-E9nccfJAJ<8V^e5qZOi&K#mkAsK0Yh&sRTA9zu%*6BlIS&(ct;TGy*fyB9c|;8-D;(Yk3?c=D1|ge+1`#1*gINEb#?OzJCMfkLGn=Sf24G<|ko@d5^M7u<O#dnLr}MJDK!u&nU8YOg_ueWxFd+$9(Rx*Xe5z4i<pXWFe{I+OcHs6)LA+cX&a~NP=XpKI&af_#jI=r0FzA6{BZkYP+Q7RF&bFah*Xw^Qdb%YK3=pztAAFDlwDC5yeQ`5=bqzj*+UmYBH(#d^E-TxOR)$&|QudDdleX90sr#<}bGzm1vuHU$fL4#*LmO0g=<2=@=64)i=uO|-xhwy=&f+Md7FXsR>udPFEZK3I4myC&SMT3f$2;<;eaQJ89SEa|M3|+-gfcQKoe^0X85d9ngh_yj8pj5@5Tl7F*G55;{*|Tf=Vje0GAbfXBv&_7K)ot1G~7aiCSuUDtT?jZq(-B$sJLbkX~n{UMK+7bL#_*vMJ6VyG9nv1<O2go^uUm@U;)gmly*8)1_~$!nhpys1UamZ1eUN58L<r!kpa6H9oU0}2oDq!Za}K022Pr6+nuO$=(a1Jysso*N&U*&t<smKiosL-s!EwR>*(?_wU3&XCAVDdw9Vhr>+E#Pw>?#ka+B*o2>aW2M3pq!uvLxrelvA!r)8_bppSLIeYYR8K+lj#NpdVXn?>wAlQHqsS)@!eko`U}QVbeA4ZZ<HgXPlsVqoI)iCHaI!=QjbFdGaM7BCVcVsQZj!=4BcAwWqGqsH`DPoK8YAs23|!=nt4cJyQ>5~C$X#86O)B2XoIk^#a*9B4(Gii)*1@<4>)b>x<c5gm_@R6Zg)E<dKnY~G91j>xJGN25@4P@12NnNjm-I<s5s%-g<#y58NbO|Rb{>(XykZinx-lY4pJW9+g4*7~H=htz|jcm1|O0)6KZ&@XG|k2C%1v2^VQ+?~G*n2U{yW^?WWH?7YxYGeDM){?8|_3Y`+^`{><rq6Qzo`mXWF@+#|IPG(@W-Lr_;C&SXFPgncUH99qT$?67ZAauG_ukDmzq&r!tEy<0Cwx|8uUlg^m=hx5om(mJY7i?c_?X6P4dd-up21zJk4#3!@(jf~rWp#=Nvqn^)%IX?sWRv2Rmgx{zav*fJHUmfDW+T*e70JG*BoS!-}9^A6gIXZk|zuDpLO+5$DYUP8e`|2fvr1}c~y-4b)UFkk?hUdHfykGbsF~|0dYhT2NZQPS@7UwdR$3JzBh<N&fp+(WwyMUPUp$)`_{`S{%U!!F_{U@wK6H^SJl&x6_)ifXjkJ))8RUiklny63VC4yCNlw9M9At1wPvpDp@!aT2KB!?>WIsArVAPOW0swqcKV=ALs8-ZgzTtQIBP49?eg}lYDELrqHs)XBFfrKa6q}Sfhe08!Nev~IFho-iRsnX+kB^0P3bdBINDDKqt)5TD=SBC3c)IDhyy`J5G<v2^SGRR&8;f@Ndlz_M-Q{z9pG8p4#57c#G88^HFGnt>Lu56gn`AcIR=*F*A&{zW1|Wuav+AaqO~fVjXr94XswqSj{+$uekmyWZR6=3Wj&7+jZ1T9X1&er8a#Mw2^(_l$ARAdtGOBkZkrioxf(X(=L%bsAF)CKAT+XQ+H%+IfwRePqu#biT*<F=I^YBI99rJKWpdqp@vNhB@7Mp>VrCATcJDLtm%W1Za@hkh#PR5QXnpjaswAs`qh@Anr+xcw9sjOBYtD1FFJZDi)G^3ZS+>XNp1O$FD=cT*06DCVCPTVe-MD7!?2itKp|UZG#!+{<|22cpokoj0@3?0Y4@f^vPr3FcljiE6GxLO3*W24&(y6<(AMZ*M$@J6X$!pF|vXhDON~+#XCUC-!n<ppz{x_Cz)$YsEgH!wIJ;|FM|2wUGli`aUlf+F>gOj24Kqye4Kw)iQOqPlS!h;789z>eJeFC8&2E+q`Ad3jXgC`+8z&MEc6Lf-QiY%76EDRgVf;0?7BqkP#3q$J&mT0joh~;95s{^5+F#+;Gg$WWdJ$2{%PTTggMu_U+L6T_9Kw<KDJRE49cuTJjUzfG?{2D7Fx~~co{zDd#LJg6FEF#APLOmY%!b&;PY_yYiU)RTvalFfzwI#QYrKOZB$ksn*Z}GARhYXUi>$?o9L>{YD9#eizOFL_hgd1q{tGBEBSd%yVmbl~@^nG~d64tS{U_nud4;hS(Yf80Mjn!>6>3-G!`ug`->U>^FUi#nV$)l#9Ow;qXz5OI-X=;;o?AfWL?!1&-!$8W+gt#wGc6AhQ5~nFau{_%KB8Ld)GLI5XpM;%(R_FZOT{10WzWOF#HD$cEcPo=ha=u~pZIqKpR<)ww1oe4mulKCGGzV7aGzA^&rra7P_tVHoE>ToJrtHm{8AzpS;r_ZR>&c&9&ut}-HD9mJL)W<aDYjjen!>wvwE{u_Iq37<)mieQg{)iR_nwp+GINmIazk&4ANlRv+uU1eyV{NTIZC!15M=LC_4!uH2OIQ$zU#G{vQtTd8IeO|Qhf>kN}GV&M+}|{wCwe(G;S~#WXRBF?fW!hjd)$N7bh%7TX-OJc5hF$Z0kO8{g!Im%j#|&<CeORXyG-tIh95Hz<P&~6Nq-2Ucds0@vR@n8YdH+*u6a?N{(IiEct7c-^(#w5!d(n(RB6q-Kq<a2p}snnRf*)gQ-{&Lm^%!EEWa<6?i&}R~0-LmkUJ%E))=mZzW>EfC)ezV)c-*t#%}EW|_EL6@vjMr~*xpF+t<uA>Tqtuq?1>$xi;p&huzIRs=?5@W3K6p2x+CF;ih}M4|_fMwd&hkTC*Jj0h^vLy0gkv7s>`J0ddIlQCn)C#e7sV8Mdyh^`43CR!1U<%v9WV}ke^<6_nqBVA5>MAk)&YSDnL2WAm@wB?>gQLPJ7d@ztRdx*y65i@4Yj2&x1o)xho6c9+fOe!pgr^<*%Ru4Fk3n-Nc01zQ!B7l*AB_+rsp9wesK`vk*F-EXfMtnCiG3JU?vH}ZmfCC;;!32~51!Nux7>How;Q$IWATH3rs92p?SrMen1(R8o7*{4DfCj4*9iE9ekrp6}RWv#mtFeKI1`VdxI6^p3fCd5}0r5}~V8JrpmL_j{uKbXyDhbsRd@XJ3jWl<^rOG|H5yvcD)9hvIXm|Hl+dU_I*uHwnwYGJ3zi*lUm9f<QtRsDizcW)St!q`MxN2|jK6d@F?(T|e&?PA3y1)9heRU^PYwZ5rxM`%6Ctv*gw%UbyLfGR07TlTfe^dbg5h}3mzQ@}o#!1_Il+4<_wSUfn0s8Sm9*|5Z$%c@*N+-YIGSoQN^!~S%LG1C)`ky6y%%3mxUUYd~HT5j&j)*iUwE0j+sm^k<ap6E^1XC(C!lC_3CY7VyS*j%7rn@XD-mRN_wQcJ3q&;+2Zze#0A-B4!w`=U6=hN?-xYp2euT`n!xuoY^=8my$<a{5)p~Pq@h{|G?P2bdFS5@mr@4uBQSWOgDKcV<}<!E@+AVeEA2NC2@g8*$5MbN4`fSQBI!>Ohw6cs`?2&oRDE{MbFsB3lGXej48Q%e*?RC%TwMM`Sf+poX>+55uQ)>p~#y60a1yXLR1HPUs7JW?eGO748sB4n+R&U&FJp~`_a6p6;+kf@2`ey`Z7mpS)sKa#up9)r#~Uv>Kb?zVLV-Lqe2&Ex0nyXn6Fdbn1sWAC3igODYt$Z%{QNVm0TX|$p2le}c|oVIQ4j((Fj`fgo!?-)O-rs>?;=HB#ncOiSfTz5U@eP<7<ga{g~q;)bsUb!)KXY3}A8KkN%m+#|T_m5E=sRyiN7CgG50fHm}<4^z?5|E7~0*OGL$Y~UEesGPIrl;5F-5YlQNYhaLkN$r0H&xp0`f>plUgVS>SU$D7B#r|2Bz(*)0O%z>GFn12^ekxX`2|o;Ks^V|AG1Qn^~{(QPx8rDRES~)_XUpHc*!EXBd7VgO#0HLTeaF#f(QKfU|AIFk-)qAItcmNDD*XW*#%xZNQgD|TVH^p2Nr8NY1o_UOt@A3VR6ISe>F1e%Z*Nh$t1Uni<A#J0u#bHw~7YcPN(llmSE>g2xHG~)thh+au#_4`DmM${LgG{BhJf}!VWr`uC5Vb)}v{P<x*}mC|m=heX6P@dCzwfRK4aE%Rt326GUt|9+(?A1G3qdhiLwYVWs}WOeXi=NSJ%{ah1EQY~+cs0_}GoRoHs#;f3l04zk!f&SFdHB{zHeLojLJ+xwWD5MFrmk>P=XCuC~+W3l>Y{A(=1e5FBJvSt5X?|qf?JZbbfsy3;yTeG+c<Hx~~kZ>qGwzFd8)3+SHeOHWf{oejp$d;^PqEfGLtAZJlsXkeTJ`Ax$5ZvT3v^#*Vg9E^>X?>hvv2yCiUEtg_OKA_Hw>@iL8G(_pvN#oWt=2boYkeVBo<EeIRC(;aJ9VC8XFB0;q;#5vW1A_70_5VuKVwa^?B}dVGwgfvTpi%X!4U>G2J%?yDO^KH1U7kG15m6QM_5e2hFfWcoNA0F?iRt-YLy_`B%Q&AodIi;Dbq5E&WF|-U4|Zs@LyFbrJ#rLRZr!LXGUwIHsIaf<4%+HU*7B(g4-XnU0$Jh5SFe9xj7QZ`4>~{3YABmb0azLaVDfzCoPbq4*Ixz3L64AuqWY?Z=dTE1m7nV()JwX^}q>*0hTI)=ju;<^p@B5%!6wjA{ygrn#0N?7=33s<o$~d7_B<1;OGh7>hC$$48hKN^;v_IjE-H+X9!Xozv28>ynzJys2Q-?qcSTcv4Ch#A>P*h3-bMQ^BxEtRz~jjS>Oy0S>M;+A1~XEEU(yO=#gC*6Ex2{i_J5wvPpYKFR4aPXH>1pDSrBoKTVW{85=);{>M96#$JXmxKO3&I1a0F10?W;JIK{AT9-*XoqDU2sRb!k`7DO77`C~IZ>3PDWfXet&{BxhjHBd!)~Z_H&|#7YQQ7|W#@P1!XM<lJ7}#V_4|m};oyA9|v3vR%&snE~0bR<uGF~x?@F)?NEzZ&W{>K-J<NAp&GHlI9gn#BUjLqvHMGiiTP8M``cdnFA>H!baUij@|3u^u%{%?5ltdzA+CvvPBt&4V*on4bBR26&h<E)}FIG`=hIs-Z~zBGsBKpy--|HE8>SpMra{4!mBkfK`!=?1>8ks!SQ4#f$$5sHce&i&a^P}8Qn-D5n|e4se}R)D-E9l^-EWAHNA8PN`p(}=Zj%ld$QPpo4-C|Iz%<9%S(%?=@PVuO>~=(7={S(`e5(AIx}+<p~U$;*zF{ojavskgm}(MSL}#&tU_S-K$}9t_Q$8|J2RaC4FWrJ0<pS)mpa(0Jtg=j?`0G&n(l6XzIHJG5>CMS`0C8)q8{;j3&_n#RPP;gGF)Mw}SPhd{ruo^BdeQa0&g@=LWO%Gu#6ar4yTpR>q17M1l_2S?E_IxjjHORMXK@iN&Hj==;N)AZDVu!^i{sWl`+xc(84`zQXh2fv^Uq1dBtP?|oXiO!|Nt$Ne%v$2@d#Y300<ab1C&y2~Yjgvw`zrq2fJ9bC%>Z^2XW(_I&76PgayfYo<j71@9jt^e0P;&PWdO>%4Niu5Zy_cq+&`7MMbZ$0`;)}=P0T~N@;riTdiw^9c1XtMt!jk2m>1zi)_6V*}5!WoN+c;tjr1pY+s8)ltMRhy;Y7zIIZV&P`O}6f=Mmq4L_aDG(!jpGuFoUJtnA|`@`RIvI-*%oNt_WCaU7K5m<{UE1B-IJ;aZ+GUH#8rO2rM=(WEXC^z@;cT4=3;yuRuDgcgS>xJyxLQNdCjWZRrh`4WM|jOSj6|vE4FA6Q%DX`ZGI~eJ@n$i?>Lkp(Z2yN*%1|RX`5^03v@LoF0;&S<N?Z61g9Wsmh|dzYwsGe+R}=530l7NEC;Zp;Qy)i!qs7S+kvL*J@?w7m*HraFtx{Lykqk&mF%eHWPgQ4870XgD|CWrhdpi!ph@G*1N?+cuv_oouV75NLXrb_m+`u7}TbNVDzquhRpl850>$pU?(mtU8%}Plp@~>@l+H>k7iyW*GXzs^|cvcFxa^SE;Acd#?)+gNQtUYkgFn4KEqgR8C4aF!_s?(<gy$r@hMd=FO?}d@C3uFP*rqwqM0rcq+_Qh!5#GwJi{`oy3({K5pIvQ2r*Mhd#Q8O^Wl~v!9p`LGZB#$>PW#G31iE-AuC~*s;iR`w0F7QN3$Pi#c1N6tcrPJWL1gF3R@-izIH4UdEGgxf$0-S0r?72F#1-~go2q}6Z8>lmlZWElzuqhOgf4a#Zm0W*wI>zjJhCAfPD?HJr=mb8Z!vBP%m_Wy?}2-^f0%aEcSwYVh<xmUz;7)K*8Lq(yA_CZYgkveDmU&F!b{^Wc(1YtxnXTV^{QIyWU*l*6A|Jg*d7dI44T1)tqFQm1m2#PtfCmQMRc(nVbwa+=taiF|cVJ8=SjJ2)03&r;Ncr#Vad4jkf}0aqm)&O8tpFuFL7dpoIDA!0(;(yGGWRpAY;r>xG_!%rg_6VkY2YV;#xSptI9gIkD1PlNBrS*B3cfa0=+b$jzX3!x3FLws7;tt<5vXm`ss9LG!aHlo3M#&d?*)3h_h7*&d%6^|>3*gffa}s_t*?ZeAzao<i1{0)@0JwqluRW$bgA|H;3dJ{<_3<YKPYyNLp{86u6Guza*p9qa2Nf&J4d1Ru#=L%%^9Q?07EW__8pJ;}nyqddb6ARk*Z>-?@k^!!Nvp?IJ-VQ+=1Clq;Gw*R9gP9%kVdt7TodA2+o8j!p{d_f#p7+h-(tZi%#2aaVhwyRE<_U*{HX0)OqxLmp=CL+!U&jbkZcKcMb#Xr1Vls=DYom`_*lNumw1+3LvCfdzEyW|8R(V;9vL?dknvK)e2ao%OP$iB&1!Ao(7@Lj9W3=z1|@!8_muJM?8t!3S5zMju`P^$@otoMP$JrJ8<%ZJo)DByQD7ywzxpcDwL`HU7A*14IU!G?K|Yn*hi+K(hen7%dQ(9RJ5*~#pcma+G$va}5rwFWCNS4BYu6*``QPN5Bj&-3$dWEiC?_=%QTOd6GcVyxLN*U!;1ZFy3kf@{{jm9%Xw&}U1)04}i8_VB%=<TS%iIltWMKxVI($|}r02xm`%N@xK@$`<80S|c8l$Sb%qY?*YP_g)KqGo}r-=#K#umB}2g9~bazsrHhXKTloSvSK?+4d^Pk?^BoX4iD9CMaE^1ev`qwHQ`}QPre%#Krn-I%}a*7^z1#SaH9QtKyjHd>=GJSwpAu?u;%$U{TlM(N>ia>4FkM2|A_eI$IC!?NC#j8+E?jTf-4S#uiV#%%;vX))mc4}9;Oc5`4dE(>NQ^SwAY0^DW}oJOYI$_EIGw!s<)&aI;_PpiPPd%6ydkfh@}9%31C3;zN61D3gSAMnQ+pF+w*VUY3T<<xL6%ONxjLQwC9C2$pF8K_#!SLp-DWAl|ak{nCG3PW?38K&5h{REq^XvflUY7tu^RBbI*{~(k!1MUusI3K(|-n=r3j!rT59zRIenU?boo7;(V_9*2e`a-V+Y5th7rcK<|>kAp#P#;KKvBfxMIb)bdfC^!nUaJW>N<-wSfi>$VM@4wrE`s${Q)iNxc4qG^ruAmSAruhe4?`E0-T;3r1H%dM2sX4{+wwL(EII}j)Z_R$GWkPv{=T`vkPBBV4ZSKZiBaS?k8oGTlDS1u8s?w$m@M~={%Dg$WIA;{kn4Wr4+*j+!0D#6Tb$b-+y3mhjnIB_FA2~6RG<2sN?^9_O_o_dE4v=(zI6Y7j+>nu+OBx<OvJ6%h`A$$r~i374G_cd2KPsMCaWyvF>@d*xEhkB<JT$}fkgbqh|!6Gd{`KROAJACmh{y`bnm73#5$anX$r<k|KFZhszQ$d_Yrztwzw2xY1q3{U?7JKGK;kFjE4LO%VYqgm~nO8I;&<P0WP)Coh{1%P{B%l)Gz;>>^RPrm-+NCDz4?;6e1^YPwtrz|e2kwXY46hwV#v+y{dI|8sq>m&FUP>Hy3|k*EC)oQ-Z|N=VK5qL!8=ypW=tyJ(K8b7%?KW&8T#zdKeNVh%S#go!U)X_jb5n<^Gi-z}Ro>&ap99|<Ys`KgeJQjXQ(n0@k^l7RyC!)#eIk~+>Y)MD$Gxl1KfUQUNH%pG)$9dEb3jw)eN#8u#Vm7r8}}o?)E|$&|1!!RU{Pj9GG)RBN?-Zhx>`EU?`9`Zr0*r+r5WzU!X+KuT6e&3)F#D^AP|fojeCty-tFl;FNk<u4l?hOaMrP<$pf{ch>%2@r>0!RH(&)s4&JB$V4fG1XA6zJWErelm|kU_CR{22R{>0mf{*v(P@u7YmOTGSpAVfpYktEp4HY=_>3YGCIhoZ}l=7=4x1&Xc@r4E^I@rn`tp%b1sR^ZC;lYTyM0F>18-`DUR{@AHj>)}W>;VK+_@E2PBNetl9V7R2Q%8NcsoB$-Bj+!xDIp$ampVCvYbl}^lfQ;yjApWz6}w|aTg(~s`X=@30{R(~L>J~_$c%$*2n$Mn33vF6`>-QDE&V(RFdSQpq-r3?Scko<OJwz6|6JiC!rl{TN0ZSAR?&O*q?23I2}&79Omf67(EJ)GIVJZ-tsN+k2*vK%AcnRnH2t41Kxr$^nV_SG$LWj;Gm1E#`8)mMlryC5(N+Ik0wV&o^z5<WYJ887(8ePFO)+?BU}{(i0mZ{o5r82LMkpT~T*|sTUR3Agl|f-2g7f%Z0Jnj~HkS<8fH0-##Jl}OIEG0M@HLZC-Ox`!xSF+#k--NBg5e)=1RI#Pps3oR_d>vXRB7KF<vQ-@C&4F$;%y7r^y!Aj%I%rHOZR)5$_@xpME=o7&^L(V{hA-uepD;3kY$@15YwDq;ibtG(`<HachyEO?)>Uyyk9i0wSQS|tp#PS4BVtS7~+f+;j?q&{?HRd@PJr5j}7K%s6n||R2Gp<fxI`spois!j>a%p5<i<YW47N({^(4{)G+uw@n+;CY8KaF_h;k&h~5r}GI6ALo=m<*KJc^La#d0S8q+~ZvU?Fh80U^Sz6VE|SNCfn_ltkk`LdDH$lPssssB$C(%i8N=Y>DwpjHHJ_F0%5IxAD^KwY)<8Sa$cTOfi#pYA5sA8K>ykC8j)CJjqf7Svx|<^2^TptHd(l`fv@9GQuB3O)3mKE|<GDz6f{&QV<GD!tRt&V>mpS6Ha2L5JlMxoh&dRs`s;<5~2&JhviT%P0DC;f$wu6(f;LR=n4MUS}Sj<B>1vG>O$z|C}};QeaPS*|ojrn$1~>M@G(uKlgPEMf0pk!vKRWJtM7T7bCW8r0l8vk6`sO*wiZG{!SbRz*C9a$dxE$8n@6gPZFT4blNLq#t#U;_^&$_PX#^wlH9)xW^g;=T+U8$aa!1YM?p>Twy=96K#Q67hFf|jy!A<GS-RoUFGM^%Eh<4W$%h|4Efiol$dzI<spR_E(}XZ4G^_!?1`QAr{?!@Qmve955}wy!JFa9?_a12taSMo8Npu<_eK$L8!s5cYC}o9C)cwVjG#uOK?{|Uif_Z9y%z}3olFE<3g0ih6=!O#kzuH#b=+b+SpFmee=ms=QGNRDsq-zn=gE@K}iLo`&sv($zrcy4c@6Niqq(5aIZicTc&FNvO``ZhUKAP5GHz2hdg0z%gVsu6Wy0}!n)Qa`BV{1G0&N#|fy88_scJRvnrgg~fy44&w&T();aj{^V3wW(ns0$YZ754dQf<%3%u>&pA3=0(}bCYB{pQ<nFB?*<7AcL8?aUxXc6z&M5_-7yYrer?4GJr0pl_$Lk!9i9?6r>%s+C1EHkjyb{iv18tk%@vn8Ksn{w7CN0Sm^spo5-vMLNTTq>8a3{nDSo?xp?&V(@+yPIMc>J2gFbe5k<C!Rmp)CAGw+Zi29-0vk4WsvUUe;MAhy|M`5j~962cJ1BOHt)6^c<MA;~@hHT=N^8e>n(X5MH6HTbgA>Nh5|FAXh6S4O1NOiMVqv^+b>{cHhBtnR3Eeydco`A7=m!!Fpi9zD-@nyqQLl$WDgogwLOIh4TzlR&NknkOV3cT2Onn3O_z9{=&LD8pjT9O86dIspUMc!LRlWCW;#trHPiB8`mF=BZp_-zBmq(K)8ByXz6od;@8$C1GV;3td=NdfJh{RoE^ef60YHXSyt&4GK}4MPfyUgM{@@8;UPBjDYq`h~zCto5jla&x-RMPB8Q)jSsaNbxUj3Yglv)4S6t$~e3*=l1&aar`oiwp(#UGF*g~OVy|Kxz^MH97El0>ou|cvW?1Jxo<CV#vuSF1S^rZ9!A;~ctL*zyd8JD!96l|*TsXkk@Lyk<X5>`kVXH>0UnsUqc`di!913^<p}M)Ow;8CuKV3lD1kt{;9%jdY@@b=gGi}u?o|)B-6$9$;>LaD7n!K#fhWI3Kkel#8HN+laYhfUZIoK+dC~<QYunp=E7UmdVft#jU6OYu6|}{x?cg#*q^Gq_kfs>f2a0drhCO|(KO2P;7Z_R)Kd-iFg4NS3abIv2wy^kTHi;IjBq5s2i1B@VE$hYlsTxPhG0N=S%WZR5wbcxooE+**j>fz`IT#;jmupY?q|vLqyC!)-B3M=Facl?2dYtxqten=-#CtfqOKat4i>2*t{FM{`{u^x4{Mi<L#{aZx8X8QCdpy=@o4R<J&(jB_*@+0<5sNdh`Pf`JN`+>y<Mv*Og46+Cj6%`)`;61?@;x7ILxUtI3p)Ty6AHcm^2-E?VeT)>bczT_v5lv~_o{Is_h}Q>VuOJPWrXwrO^o}_Dk;ikv6p*ZfP)MSHqIL>?T1;5-L5c#W@Awt=+(;LVMA42{h4JU{P(Suq?|xe>FI4p%|9RO_Gz#Couw6iI~yLsGu#Z<){r;b&b@u&SQJR8D@7Ee5ogo{c+4Bf(wcZ(k;Xzk&VNDb6Rq@IYqy@Ht!eH1zXZToT8ERtzmVq#^)!Tb2=ak@04y79+i|--VUL~eMocuPRIvv&HIF)X^o@6@8+%D{y#3Uak{|1!=GbM)tZz070^5PfDibSYbyx^q>u(%kQ#3O7M!CixYs4-nxb8j~fm)0ysJVsAlK7koQ<lty@bx-Mva8`)xRlwk_tS~aFle_-S8L@zE&s3Ob{q;AMcdEPEjz~e=uL}uRZ$$b26ADG=)r~r;4)W9c~Os1J}9_rJwS!KCYn-RZf(P#<YLo{Hm$VATJRdqpkXu9e8InEdhR|~RMVg5ySaRZ?@l{fw|=d^(v(#pbAl7{mx>!M$i}oQ3vr~}vV!>M&ZCY5q7qS<!VHUI@geUkVp$*%txn?5ECD%|mH5rtxF1YiO@S?(1r3$jw(K;zKVmT%8=dRNZM_(=p1CJBMGXsFbzL{YbS~5iuN>J=eKzAn5Y1Wiqvx)*R<w+1(8^@6bxZN&qJL>2ofsT*ST)7mLLW+CO6>Co2!1ON{_hE}<mSA!Qif>a1VdJ%<~O?@4yI^f%%g7|7Aw~c{A;{BR^<%s_f?o_k$p5ZmzR4lfPOpaXOMTc6z(jjeiN$jb987fI-3wgTkiSQ_N0-bTvN4Tl})7(1(=Myt0aV48o##}e{G(=K>4g|a305bDQ&w7^lP3w=-r#9BJ|R!-u`s^V6N#^hJ)Kl3xUrJV}<Z>AQlk(M-@$EXXk0*PSRHkBE{BiyVp-l6?Q|FCM+OuNB&58bGbkTf8|LJA)LRh9T({{(+{1*+!iitb{znWDIMv=BLq8BfLoy|P_s$$#4N;OVSJ86&yNQnxk?yZD9+Y`3W6pz{r9Ur{u+q37Pvth^$q@5MkBMiE7O})Y#<E4?~<)O9IBDoAK>Q+5PzdsZJ>OZ44~oGE4CRfCk-Tx3asB}n?UNfiq`H}9R~W@nE|>y?IP!bPMfUzCKTp_k@*Pey}w7!gL6YIijhXnX4-Yheqa~v>N5b*9u{oVFQ65(_vVdTTDZX3%O%_^UHz68@@kg#T6*X(kCAl(AQ)z_m+l|SZES3&ZMRQ~uFZpAq`F=Y+Ed6P{;!kyxj1%3xEPO<{uq9EyA@qEZz`^pTmWF!8~+)b(oACf#pKL-G|Km9+n)8uC<g4`P8>eP(mTF#!8$L!tB8Q^!`Vv(5mf%>%^BF95-d>X59P}m@3V~R`qEp|5M<9Lyi8T$)c++uL;WDxbwBbm*s~R>_yfZ$&=92c8;Q3Dx1PQDFfgE8iju=>521JcprdCJfNSc&Y`{(h40{@Z^$e<04<cc3U{7}Li)vx#DS*~L#HbN@Ok##j*IJgD*s>4U3Ltl6eRvbBNq|pukps898xsdct<@p_B$|RYkUO53xvy0Ol6JKl*@P9v2}CH_2paft1#UNW=_oc)1S75-#?ivMho0$h`LECj*C~9BS!F5g_ftyVPDCz4V$uu`A}?C02ea{{3=t%UnIXJxnTgPBKv-s2kU`SS%n!4XQ9*>hiM=yYrX~-G%4q}Z)n%XO4)@{A0<1}e|8{`-qzpX5LZqIFo%j5rG_s0ugj?Zr?e+jI@iMo8{+{~;SAD8?5_aY8hwq5mieKG91EO-i)p+G{tWJ!!d_2q0!c}t%Tmj9PiyO!x8u6W<`|*B2MbPXIIRLvFS4x~O_-%l5UTBfFiZp-nqa?&{y(|jk1l!Bw!wddmt-BBw%Q$7r-td$^vcmI^BpA<{_TWa0D55kewwCJnemRO^h`ABD?afksyd0PgRlRub$q1qoaJ<b`7?sLz_1F#q|Aflrx_ePyXke(w?@t(ahw%&lhq>X0a6*Rjhq)Cf;FH8*O|re5Q?4W(RPEZ!mZf-MFlGaUYcDzbg0PHT{1cHI@Zw?#H*0?U4T`1v_$fnN-XPzqxnS!wyS_a+M_0<nB4HOuxSSEf5kl31RJt;Y^)F6rxlx?O)IlF>-K#N7qV1_D#cznU%sf;F`bA-(3lbQUngLc}=CH0WUOnCiQ)7{cIH$764xgNa<a9FU4&j{EM*#QvyPkEQK~pbp4UDKGtjM!>oc5#nVsTU9YIvdlxXQf5xn(@?c=I}Z%>C-sRbFti{VFYy4HiUJ;R2iL<i&b^7~{$pc~C(guZ3PmQ1ue}{IpC6I<?&cW_pnNAk~+j-N9M+-ZDP;$rLUSsA{b7FCEFw6i2c(nog=ct3L{yn4a4i60yO5I|I-S=D~dQQ0g7?rW}lsseW<<aoHU>#l%qY$iyL<b$etgMYRIr|4IyILxDHIHp3PE=UsTETZR;H{5SI$y%gtUJeDpne?=~nGQSTyC^C;dOO_GY-tDDn3MPl;-vXoGRH0-VMaMk3Jf^*f0Oguq9J@?k&ddyEhIjxtGApBak|>x-DGme2p7fi`=?0Cqn~Kh-_4jJ)s#stQikyK^T9wjd`fQnfqWNd-DZ_et{y@7*Vz(qn+s<w4S$tM%&I!+7k}(0}T?fV#a22w*m|F^@`(ju;EO<#yfhod>AH$_g?HLXATEFmnd%yKQ$NpvYLWyc>bZ6I10n7?^Kk%RrCryEI(g@75Qd%*4nQ>Bu#+K4bSrLoihcYSqMj#z0anpB?idXxtsSzy0eH*5=+m?pj((inh%qTL8SSWg;E5=*^8`l}bUyZ6n4Q!`8D*F%-Z%WkPjzCjKO~*^SKgZePbKO-~TyZU-Z}y*f?xh)kh8NoI?M7r{!dyK)k6$7<!TsUsUjax1a~eo;@cA5HZ+W>864aLUb2VbPxvW-lY_lW&$T2#_pqR%d@|y*waEo6EQfD71ACCObv^!+Afdv7Q1Q1~^m5~S3Q&>`Gx~~Zj$v8h7C4>EEa*KWi0B}l}#{i30IBeo6?%|ywu}Qt6BH;l3*{38jF^>6ka^E;wO%s{L(Z(jx7Xf!PK<2aMk90&K*oBS2a}FV-exo>zV2n4yI0P@ke|9K-&Jg9uFnWNSgX4}QdT33JIg+q>`od&pB8@<yL~W;wpeRlYDKyk@zb*R0`N7>P;R4y6<Z(mz3;p_4Ef0Fma}8`P;^ypKk2aNiK$Vz_EU%nqTX6+1?d}&xq8oO-9S^hOi1Ob76(IS0?(-;5$cV-Za&-ntn~cs@rBg-A=i!bmA$45aUWWOn5IDJG-u37WG0(q~mCjrR<-2s6dQ0f}{?HTzR1dt(`3{#yCa;YA2$wo-vj^}5+Iywq5G8ZGt!`(2ddksT-urBrPm8uueCZ#?y&K3q7HCx4RBClP)z{)j*j+{?J6u4D0R$UvPSu?$l<EQCEJh^TYZ>6^Bi>EOx!Q8J9kkniDkn*+$IBr-N)h0=N`}cn=XC{hgt+E>-4<oDutU_!rUJpVthnAWl-2ga=MVj*rhdo{#`ZA<1~$gqgOr~eR4Rs>RI}(7k=Sz{W{LUrdvazHg^+A0J6C})=rs*qK~HM1TL)}!mI%ONHV|9H$>qB0n=cqn8Bxbz`SJpzy>L6*XEedwNPV18@yG-!wdGC)XTl)^AO^%+H-2^6QHU+S0$l~4RFCNSieG|i3My&lhD3+?7X|<Tlikgyhyl~GN3yaeYdg7m*2r(GGD{8WNp$;(;K}!kG}N;lX^RKK9o(LhSd!B#!eZa~0ug5g0iSCF&8?zAIwzbW-FoIRSttkJWB#SBCBx+9fMYx3gosIs30=l&93eFbf=lt0oD?LqSAA4cU9~-Pr50`vE$Gb@2b`51n&BlG;y>dA4l0pn<8zoq`m8m|(}Sn+s*;PE15EZqzUFosW#`-U_*SoB>|%uy0BL`&rud!mnV(Aap}69}<}J+x1F_b~H&x!V^jRLRSAz%7p{tiL<xXV(!JvDlvX~i3ldCbC@Ynq8iTOsrOXoCB>xQc<8NGD62^Z!QTVnQb66h6&<5{9LqGNS2Mu?8wC!gQs(&}>5dq^Vg@94Nyhg836LrTjbxwt3RAz@+y^{A1O?h8B35Qp_45*NWm<<un^ZZT$%#_Fxe?G>eSwe_x+>Z+Ch!uLSh^=2pMuHl8ue_17AukleDr~+Y!UY#C-;KwCmKxomm*Xw%x-Wp;+tM=t9QY6p{HX>IKI;>!KFWSbuioQt9Yc2XfEVF6VOpoGoi>GQ~I`O>~6sehsA{41L29XdB>Uu}d3z)G*hev*8+F;0%j)HI6cuB|jZbhqSs}5M}jLq&hE<{86OSM*a{`TirW`J5l25@#PBzelq+VG0`L2Qi*{0sUDB{eCD4W+ayBWD~B`Q8Cq;*%dBb;EDSsUjtx_&Gns^yN9UkDLyjSPn>HfB|ION0SL8vXmAb5{8n(WRNKPH44hmRVCR%Q&#=IlmKkrG%t$+13Fpc$zy|wSVv*Uj3)CTQal(n8Or2SP2^3qDfL*(@;5udAfj!yi;?>5o_bFaD-625{sv6a=4nx+He|VivjxqBdv3^*3cK<qK0F+so-ou99&&+hRRc?)uaT1&sKRF6B?JEyev6OC3_h<G;&4F(4RR<JvwgJZI<6KqH4~)+iJ)wn1Z{nj#S7%IrgNuMg^dT8Bkx`ai;zQtOcv+F*T8Dg;N>8mwXAS8+zo5!66mcyipwFeE^+c-xiRHw-GGunVzAJUsD+~HIiNkQDxX+@xFUUghUy)~j(}=uRAW55-)fH2PK`n?o^VO*zN}lgp}QY??a<P}B|5yypr`L!@;3C!>b>NY=!NYtOt1V}?By9McGkeXUO`NBCvPe$@rBrohoefoT>P%b(Nwa?rrk!x{3khPgBW9NXU*y{YmSyfdlNUMXIK#keE6TFp~|RBnNj0$Dq<s%8%e&ts(ZnKA^WK{Wy3a@f}tF^CWYZz9-ItTx|?Vixn9(pkc0uHdJ{J^YEjC0{q2SB0kliQy2OD1bB<9Sr(Hwtu{8k&-O7jf^OVzjpD7LKb^wLkLm_es23=4QNlH-A8K~HZuCDaZ!dOtF_7lVh2MfAIX}G9{o?La^+AB$v|8+8up`>Q_leFCZd;4=ArQMF_v{l_7#HXcr4%v!rV?*+x;v}h?nS%L-Jfg4}gzo{Yp*nVKvn2(qtsiIXC5+Mk;0|Xx1$&j^!?;a_8ei^%MEA32=i*n;_vwQR;`PUTE+tm`OOL6X1o!_FaJA2mOU`CO6Pr~tTdYTMiYm;O*)c&$z(wZ+m(dPmi=rF4iGV}1x1saUsnkL)uhsrYs^|lI-64Tbz(3tXpEOUR=^;(z+F2MG;JM+kj^XP~Y86iD8ii%E1TELR2M)_FleT^bYFn*PSs{m8qzw=*phR+uY7;JhNB;o7xYzd<VrY8(9SwxD;+a4zMOIjmw2@t8NWOq1Yl|2$j4V-MQ@*zH2n+49srJ{7T#P?@Q0?qSFrh7q+97cKhPiE>OLmtgNobA0Hk`k8(RQ-F#8D9fOLHD;S63FlBByQw8g)Vjzve}%sX<9bn-`27`dG5X2Ry(26PvBDD4_g=Vh{0#AEomWcnF#sp(2A-g--#{FRg>b&O!p@YbC^K(P;)M#qBTFcd87_R$;iDTD5jHv;&lukx}~nx6s-l#+?Fd<A|Y~GzQg?PgQ59Z{;Krn-?Mtxjt@lp{%^}t3pAlr`q}iUmKz3M4{!+@2KAVs|Pi%Bt7_V#N1-k2fR^SCJrDJdC#&FHXf3zXx8+)9GJyB5U1^rNH}1D7OslUqA+%SgLwzU6AG?ub3<l{F%~E0y3#iC&bCl=EwwbUfnM9w@0({<j!1Jt0>;QhQW?S{3!OoDzOX283bw30O0l}IM>A^)(_NL=S!KZ5_Y_<%SD!5+oZ7eq#_JI^0nQq<<sB|$Onr%V4X=zp^Wj=4kadGJX53Xu2Jj?#B}=w9c8);Lcieml6Lj?0c+~cYkU*W8$|Vc~n1*x0VojKab$G!tMFjpoKW5<ui+%e_TRT;SLe!u9M0i!{dvwlE8It{JrQ@zx;-qb^tB!p!TEe)hn7l@MtAsV*vFH?xPoNhO_B3!0?3gG}88nkTi$4{}7fL}4cbIDFO_+n%-X|xvGsB@S5mZ&p4QUf(G5gkh`xI6)AzLj&(4opibW-dXZ4)h>x#^Q|qJftDqzj-l$b#`c3S(*JEs;fXv+(?f4+DD?M9FH9FNWMJJT*K72Ov2OuV7lH3fra*ER<?;`5_2K&J=N3LM4GKE^<}=Q-YTY02K@f%6GwHisBgSwQG~PLmtEdZ!Bp0`gJia=ky?}iUI=DKLA2RbVpTjZru?@(;$CCSO}6$lx9MDf)Qr777<b$c@Hw+lwU|g&2Ke&%0rQ?iApIA6;|O~Ocyv10c5e3s{?eA*nM3rHylCc-!H&aTXhh&+tv8)%KrkVg!Re!xbB@7Bc_|t&>A^$-DywBl&ZSeLV#Nqr_le|GOBwf323u>4Z0ZB)T->p3Hv%&lmU3&wkau!zhhF?RB1(q%dB;zAt*=Lr6~V;7ZPvq4lHjHuTE0&n^u60$%i7TzL7;2<_m%_4G~fdQ`XZ|fePmzIqG4ooi^rr^UU|f_GlFy+OC1jFxBAhdWA?^?hQdT_rs9p94jOXKRrP&kWL{($FKU0jn^6bzxH8iUuihx8y!?eQKb5Z5Zwx3#uLy}3A+q#qwsWN1`?o!)_$XTrXJu$n)03!wJ@c(8F>j37o_4}#dEl+qcN@=GKC#7(a=Ns#fK|I#XHb@27+KPJA%X+7n{J9fw~US&?AGaHEFx)2QDY4yhd#sET6E@QD@qJ$tZna2LeGWemy=0)9C~NZ!ZttjW%Qx)oWyV#R#=9&<`XUO_E@)F!I$QIm>jiGKi;IvcL&~Xz3|EkQ1`ffv4`HT=uMFXRVv4L3%FLZbGxou@jNk3e617H2>MZrQV=qGI*g{hbk43ELaH_g#*MnrTSq&?{Lkv3<p_5lvwNe@#zDkD=UiZd(ydd&@=XQyc$we(DR&PyCXS}S?ktJYR*2+#_rOJq$%$&Bx^)`HcM%ov>{$FniVcfPKfNWYVUu^=^TmdHIZ*u4%RmVH_ZW!X_y{6albYE3!~)Gmq{dzb=C~*`shGg7B0(4twR{0ChUur@2W72hyCQC%HG0UIx3$%hYx%iq@%aF0m8ALs{!JUN@6oWNKOn8ysS%esD6fN`Lg3;N~=mGK>>Gtpw=ah)S%FNh%hqv@xXx+cyR?Q)<O{^u3+Jq5bFrIxs)_-qSU}}5Uf=-sTl_H&i{n0if{kp;%;!{9^xf_>%8S{3v3wQB3O?6XV$OQnDTR^y}>VT=oRd0J4CyQ_30UKe&BDdtBBPsq51A;JcCC=BPC)m_R~h+KB@>kZN=C=fcBB!y3(ek-wmj<TC~)9OX}P(|KfU$2oJ18f8ODu2Qs>Eg~pUtq4Yf>k8fnnIh||w*^M;xhD9x8VUq%8w!AIMkXIOhkx-O03%Y;5fwNI&IqukISshb{U!6!CX?IZFVHjC_WSr&I^(Q)TeZ3*4+;1RUiy{G*aFw%-lp0o>Am=r@Xuk7jMgX2iNbvD=z2Tiup)76fGCK;}5QYB)e-Z$*;Aa%dlFVpvVb?2YcW+}UZUt^TzgDMBr)@ZJ@s`X|_>HY`a@fFt2B4(ylJnA{VWnd))I*$V2NTu&?5NKbl>KF`ZBSHCM)gUaEfmNig~$(;bD_{y#Atm^NR~7MgiZqH7DWZMtymknW3y_k>sjT^hVe%n8X~<TFbYN7bvMx;voh}@4g7z(V7S#pLz#4F-!0{8rZsdah%#b6gweodcsb)LkC<`cr2R)BDVPbnV>GXtIzxIuH4&&oYBpizLuKXW+x2(StL$Uxgo85Aa=za&%!b$b9fjX@{iI5^dIAsgO$uM7bal&#$KJ*=L?0Ro*_I_PA%h8iU+H7VP5MI0N@Z(oR4mlPt!-G{23QQpV^C{#yC{Nw{QY4{`B9#B$8TV*L~v=ikgEA@KetAJVZxYdulrv}s-=7^n_LNA3Vc*!(^JqBX`R}Ja?9M_)DZ6}T$;Ufu>uS^jcHL$f|<TztI^cjw6rV)_t$-wEi?O$bTp0rnEZYrHg|Doy4t9_sKMf@qd?aIlXv!6K#+Q#R^S2ivcMDsjQCI^`F6$3?dclS41Np=l!!p=bl17w@Z(|*jGYHxpNR!}M3<d&2wj8i$=QP5U}#ngj5(;-G*lhhRDyY6pcjtw%70fWzc{1NZQKRQZ1RXelK%!U1N$if5KvyFnOiGyJ>(FS=A~3%$fu90@u@4e-&9igN2~XHc%E^y1F$lRsNN_o1_evL+5@Cj?Jyf)hiTcFd*#5k1273<E@<z<L@aU01UtAb=Ni!RSaNs|=Wa4tSzP-bA!W93UL>SW$m=14Flz86SvoIL{@chb0%OTt<wJo02uTT;Od<jhb-h#vs7y1QyEE;f>x1lx{!FlMw^+k#@#Mbqh3&-8vm~|NY?~2r)CR-5fJKW#`I=?FJ~4m-7l8P%ofF(bRsm(9)HaC@PO+mmEl|+OF`iOSzchpC8Pritf`f$X|4lFUcJ(AA-&CC;lI1?M_n}cRe?isCXG+vG=gJ$EKPpQbR8I9DiOSSAXd3%W-wAThmSif`u$dey+>N@@#3rF0IArFH+x917KIM1@+c%92Gy78M9%)E@V~N-+oyZPPJKuSR|MoKU_~>E{#^D&QeE*1TiBEmjDU$-qtf_qc-MKZ46XcB7>y_eChx=Cvo|FsB*Q%2cmW!GFJ`$1`njPC)ViG=X2PtBeJ7f8lywYgHJ}V^iT^Ud;oq)m{782v2?P8Wi3oMIGOxbWR#}DggkYkQK0$@*`n?SVoBI=KSmOIGt$&>`z>gLPvS4e}0Hrs7anR<h&l+A;&#HR%wHy8rr1}37IPZUlLW0~EhjsLzkA-rbv1-#r|WMCZ<D@P>EnAPDGUB!k|Ee({J87HA2lG;KxLi|Q-FT(bsdTm!Gqw9-GzB6Gk*S_OKe~gG1JVd9SpZhM+k<j^_(=_j+moL@?cDTF)od*H*@|+|3r3L{!-Gg+qz=znj3ry?T8U~<)ui+q7kN8m~n~Fx3@*avM%?9m0*l>W)@UXEUJ!X`GDInANc|LICKvR{JV*}D5`~*ly+vui16@vo9jKQVy76%P6TTJU)apA~(jh4-ASo@v=JDGKH*kCS<D8*ntP_6<=<j^Ug-9UQ`D0$UG7CT`#-0=-$7Ns!j3kcpxVLui-i@2V#yV@3m15h|T_xA+oUSmT})OALoRH9|r{jOlyynv<hjQl)<^<m$zCetq<5Q|MCnQ$T9@rXe$c&f;u^v@7UZ6xT=_pD;AzjGt{*#?G8$dJ+o?8?lmVO_1Bo4E=GAjR|9YV5xO1~%Pmc*fY(U?D(wDr$^i`FC5rbBEdy`gYr%a<pw0_mE2h`wwBi9N(e`%%W;62?ME7Z7Et>khup~jBs~5r^=()?v|oQX&lP#8;T-03V1d9@k=KjyVs{-H)soz0JZ8g>#bVty>rCs_CI5nQ(ac7mGI<he!pn&Phl>gZc)T>Q$8oNR*)cHr&PjC%4AbU%%uh50ry*SeQ#r;`Ihsa?N2=qJCZN&idm2}76k@b*mH}~P$7XEQbQgtmsngu@L6;~%C`L0SztS_3BV)`_yQpgZApr<s{Enxe5TvR>dmU24p_=Ai;N;>Z$%_f``n|hsDUm9h6<1Y?~9`iK&PX_%nG4i%Cxz|vI!-YBfUyOX7unXGFJ%Xt*p=?hwFDrL_~K~E2-HDor;bu(vDk7S=e8rpwpdyH2#EiM8|SY%8wvyga%NN3ET@}7j0TVK=BN*@P<k>LD>Y$GcpZtjnFv~MPSA)3R1Yc*3N6CS80hg_!_8Ch&wqFBgN6(uRR+-x<7IUf;|O&#=zuNM*tKUnU|hh@)gFgty3cJba4Pn#WVbi`J!LiU(~MgIox+(1_{L55;R2Rkpw2Rs<MdoAVQ_0e&Xub(g$M3sF8wNRCGU19F;|4&M^otv-mG?@v&*<A8s0FK9n^f2ItyAj`qzyw((<-5xq23n>Y_{xu&@Ef;h=H0gwe!YFL4>^rb}37E@t}6^Nior?>nzRX-dQ?u1wM+KX6ad>|pN&AhFQ%D5$+un-(6Lbt*dw9vPNA)+G$8DrmgcIpIB(4zD9S|)Hvk4s)EsrA6K7_|O+;BvXAIrMkPR3lrNh4Z}_Ci$#h<XO1l6qGU9^?i&i3eskUugLbH?BQ?+r<NOuD#kzW_2ze4{vmy%IVfi;<B~tpCwmWQO)9fqhs}xH-jw$gmgU>hZ-1DP8;41pMsXf@Al<;HURn(`RjP$)>zIcKVv3y)L(jq{x*_)u+gv?}*1p0o3WzJ{DjJI8sT?2t44iS9P6tc|k*1!zs?7I*g6Y91Z8R2VfU@=~Gf%2XJ(52mlwEYJD=>KyID~G%<SlR*{Jf<^l2zC!jOZCO#}N(Q5yj-aK01{x^R?Sxg=4r2Pb^aw@mk`0XszM}#eDZ-$A!Xy(TGG@2@Rj@a5g>##~*Oz=Hrv4dEa??SnIZT9MYM$$trT(B<B*q@Vnsk%C^gkq0Z=Tx&+EP4X*@0G7FqlS!pRVsLi3wd{!x{stA~dE3p0^3B%g4z`v8Zf1e`t?qHq6mr=-F(|8Bi5tU-Kj-|2>B>_sores$a#N!t!2Ir0h)Q9SJ!fGPQgfd#%LU!z)->s=XJAjb!7L^bSMpqe~K7Mv1t<Z=iHAybrIJ}B)zdh88ku)V7Kkhf$y`E{ti#hbLr#Z^-MXBQpb$TV;zLYFx^jhoCrZN?9pbU;VW9v*>rztgn;>!tJ2KlW4>to?@`pCG(Vq6TkfE<E@0xsc#=7VW-W>l$U?&C&5f`RvK1bYa5<KdWzf#@TSzlMlr>xSrID}U5oOeT?gtW(~qlI1~=8JoOA!!uI<Tx?OXqKA@kPl02tSXK%$U5>LrB<&b(1m|d3f1EE0sld^v@gSM^8r3%dE~T)sTkT;NTl}nnLjb+a^j=lEp5|m>WRe*%dLNEc2_F0txU7Sy9lh6bTBVctM(D0#a4(UF*8k0-4Nb@t&M5-et;v&}q5!kgm#k?JtlzR-g|<;HXP5vN(ldicN8#sh+wWG<g961_)8h+`OMe|8@|}Gvz!ld+3E|jnkQ?mgp5CF4jqXoQT9S!hW;Hn#M$52c3<zZCRs--@Dhccnlx~5u@e?$MdWdfOx4+iNBlZPOem-<)d9B_fZ36l4)693MY2QVJeiaN^iQ(|Dn-2@&Tj~$5zoJNwzLmnG*Qw*^VZ&Tx6`!qNHT#}`@VoetRvYl%)q!YwmiH{c21@)YPcxr)_)3k?K3!g?E`P2%tQ<tqkVlklU(t>jgI>{IOu70?99+!*f^0ihcsSY;%Zv@pM(FDa+ie{8B4-{#@B>-6TyKHulYD*!Uj6~$isVQhfMJ?+oO6J+VB$k&E<3r$&{VoTOhm6Sc!LDiXt$(>K(3|`o%8P5)|KvtpuULu;Lpd1FRnXH=)sVsi0}y;0s;mLHj;N;^YAN8Dk6x$qe2HTZJw&=;!Vn;5btR+rlOkr6j@_(Bb$t-`U(|{cp%TglC^}fH59$I%B%8gpRNOc$^cVD9?zggGM=hgkp0Al*+o4QZFbgQlGeug)q9@M`E;xy%WwAOS6bEsu(T}+%tBa-><|z|qs?Z*T)pa48U?D8W=W7>YF)%&f)V5kaN^c=oXD_BPc9O{FE$5B^(3d;$n2Zx;VNv@fo4FeXM-Q1q9W{rj+|Lf{>+SlkP=Rp-K(=?YctxEF{UCUj0l^G&q3*SE!|u2yudN-pZY!mDOXQa$#?CbmQosiB_`s*bAC&+6G@K#k4Azy7pG6yTSgPoQwBv+_nn5O8%#e_kV8ULr`g~k=z-8f4NBApFC_v63{H9j*ues$ni10L4Mw@tZO!{Po?I?d?jF6|2GcFb<hpZ^=`lg*$xIU19GKniO+L}XFdO<is9@w+laCSsqFd3N1_BVlhRq8Fa*NZ9owxwhs;oRSdNx1_ejaT1ui(~Wu43_vW5s^U?VuN`(w{8-5#m<<>Zco#Fk{<l3eL5{t$V4o1xWUg2SHC=nfbXT_Fmz__Di@#+KsSL@j3CoJFdmx66xgtNK!rk#MpON*kKEwoGn~>8g!JJ#_UHvL9`)l)IoL59QicZ@ZL6V*iyUQ44)LRH^)FE2_6=21Qe6i`%Mdd@ka)|Wshc-hg#0v%yK;JKc}9bqBgsTtV#y4KxZV+BE)orX@Ujg5iwm{?r$v>Vbq`pL)R?DHRjSlZwUKmG=}7j((^2-5NJQ7y4+a;E;NG-{hu7F_4y`8PW@Iwmw~ZZaiDwZwuPa(oO*cnk=f0<s;VFg4d;T4jd+T}mr%Ts6$3H0O*-UZ-d5@Ni2cu<N%p3gtxRmS!Jr&~ne7y8MrI}A)IFk<F)yzJTeC<A^sC&lxMy&ls>?e;Ph&leiB+lS>_2+huYxOpr#!bm+yQ*ad9q?g+woIe5nVsWZR<>P0ZrAIN)xPeT|ynlA#g)}s_kmxH|Qu;QXQ>nsBudI%Gxv5SOcaRx`YS)<0k-gC65}+DQ5#pLWchoQ%@~Ls)CX`fUj)aBuIQ{A?*2XtUqhgbfdxh^Q(kO;~;Am=~(l1Unk`;6a#Qb4akI$Q)+?i7c#V^>x>~%9rM^FuoLXRooo5Pt0;rbHPSBX@{x^1&(1@4N;!(*`5-^0&oI2zK1d|o?}>)cSL77S*TVlplc{cw<qi}{%_SiSiE^Kqg|#QMs2yu0LGY%f_&qfh^?NyWwG}h-?B2OQZDr!fADeuOc!coid3IzZg()lNgti6ElERxN-jgfURtA>N2y0Zm_L;6_=kJwVO<GkbPXGF=3-F5H615E8{4I+%h6hg@5S#QVXb4R0YsR`bV`RD_R1fg*7t@zyy&r&U2y)VUK{~u`ZeYP|ti^}Q=7Cmu?$r<olJ$C<ig8FBi&*z*q|Z7_1(AONc3?d%kjE+2ZYm_3l`arU8z_P0KW+p^*qgpd^2)7mcIBv*7x7FuHddS4PyyBU0Kv~-8A9#zFs>Xwy05>g)+`Nl_JSu#!Q^PA-;K4BJvuivp<a7>&N6~3@SMR-L2boWn2u(iaD^5R=OsI+U>KUmtC16F6V7c<sibj@>vgxc)!Ah~DN-Oil}^@;>v5$7)=Ux~&~vM%EDI?VbV7r<)qy}MD|Hr0z_+FdLg!v~F(!iZ#cD;yJQW8Nq@5%=FDf50i4FqXZbp%eKsXQ^(-8cfePN!`SvspK48BAjQ}Phh76NFb`JZ-+*<sm@|NT^d2G?!n1%zt_zpc_QCAx;lfFjb+g!%R{teiK^%{-j1l*sJO{wlY!GX$V00(^MH(Yv82myu2Az<}E~SdUYt&JSZ77e=$4MQ-?enCV*PgB#kg>?v7zDS7`Exxx<GC2c0QsR!;Akv2Y1Q6I5zGAtwU>Y<ep&^?&uO6@7005O;GsTVrc!)2=sQ?JbNe|wpL;hb!!h^2H~N9DgCR_0&Wv7R0#ui&Ho4bol63uq@~bd3DYtWs`_5qZT(u7bogc^fZd`9$x0FzBwpK5*kmbwmKTo#zOV6IiqyI{uZx2vy+{cT2~46avRCrSLies(9ud4@q{z`TRpydJB*hQbGKjMdCvn`lP!$Ink;xAMXX|fZQ0#0cD!>cG^U*BGmeExM#VQ!hMdg%-SuZJG4lV;FS+pJlx?czGyT5sMSPJFf`oM6JCSP3&yQAivsYu2Heil>_`GSY5Im)##3pg77EVi$f2RkX9kogu}PFO#_XIkAI=eQA>l$<@zqeK!=o+>dpp$CKf#E2Mu~4V&4?A9g1>Ie{b7Gnb<jk-R)11%FaT;IBT=9`Ri{`)$CRGGz-6TH5Of5h%U6j#h5>er38MSrpFg+O4uAqo^C9;{5h(!7jB~=0ny5k)@F@4;g=6YIc$^$r+YiV6W?mu1nB82ML<~ZFwHa5#Kywvi0NiB))<<5+JQZJh&4!&0`)w|~zHus@IR`usx<{--PINQYzx6qJmh3yUD|C1&(sRxMtuRp3Bd6g!aIH+NPgwJy*LpbI?4oMt<oi<qDfJ(zr=otj$;3XAlPIyUOtwB0fpmMd`%vTm6`MyT<_W|*QRr&;N*F&&f+q3XLfn4#1z8X6y{-2}m1!k6a3vbct}Bk+4SS&{aax%W<-lU{#RK+{wK}vfElmCni=g+XnEWZ$nG|zE6TNq~@9gm#q0ZtHW!fi+35#em|ILa~QB0^Nl1H7>?USDYjSwGm_O7k+7+IDFbr%f&80d1@@H#6d_aKPSdUAY1{H|ZkR5K7Y#cSIMwN*!*8m=I!(0-$MSdwP4TUPVGO@?fxw4WHI{2-trVGdi>l2g3mIBwE^q_gdUO31wLAAng|6wEd+Df`kPCXvbk<kToIKRcV(CG+U!bThSY_emYj3GALtY3svBOrMnfL!v(>P(R(D2LbogS9f{rUf*D7c4^9y6!O)|ti+-NZ}jwU5~(zHPxZRaYAvPm)+5jKQrDhl#WYvH$*xMPq=&7PCOQI|Ju$h?Tnx_)%ps70z5KokH-Bi`S8u4jVW3AmKhabDUa-XpLBSrU1z1SL9vNVAUbi0RWNC18^_$a$m=;Vfc{|+Zn&`(M)Pa3brM3%`$JrM48z{XNRNG>l{%JQ;&i2R<v}u@p42BW}DONO>+j7So-wu1w)WN~hkY=r~2&tgSZH5ixl=D^O!p)|SpP>*K0-jPyzXY5XBAht0La)rt?G|CSDNEw^fHP3Nz8@auV%coT!f>=mMS4yygB1{j91ktD9XawrKUFW|_HxB%8m%Z33LnmIk+n{<;d?BwratJ}WPQ-w=AOFd5IGMGmxNmKE1j<L5vWw6p=;AR1t5^+E2$^YhbdHJvQEXeBadzW<dq=F;Oh*5s%eaN9;G>a*pIG(EUtG~YR$9D=F?$PNxnTSuA~^IyV-O(Z>F#-iUgrpv9q+L6@DK@;=jjVRsA@_%<pW=$57PGtIQ}oYlOg^1KDfbSYlOi_u*rV76mrv#?4HYGp?&5F;nC>W$Qi;$Gx-N?Ok5^;|6wYf>^EsDg;zL1FfTwebUoeH{7g<*O0)fEFyGa8y7<+G7$|!g#`s4!p~jXjLIq17ymYeOhz|4STIYluWcn@u-_!hg#Ao#M%w*Qtm7Vz%R^8%B)sYNnOEdq9_dHKk<Eu5^oi}i?o79Lv;a8xq_Uvt@@l13oWrWi*$_#KNxZlM(COZbpfdZKILHG#CBa$fOni<2M}}ScQiX?N&U#Q&LDxsj{?=iAqXI0~-aos-)n-<%hxndkF`U84vtXxhW*iOll*$v~0PNjO_dj6?Y=_Iuu7H($TGZ@7-IXz)(&VR5)P|N;LAF0Rg;<WFDid}xB2+@^txQ}J?m~C*U{IF1k$tne13k_@B1%{qDQjC5rmZnwEJiqO&=!oLHIcI&X#?~V;2<OYRvF}$pwh1g4^C>Gy+nm3gtTZ*o(NYnNv3I)l#|T5*3sF?2tlnllViVUUH0~lH;SLCiN}(|-$5AUsTnX7OR<}1lHazudWQoz@&Jdeeg0`cR$XTS8lOC>VRYBL%`Ly#_(YoIAp7s#2$<Bum4TF_<xmOd-u#UH_L3g-Lu~i)1Hblcm+Jm1{@)GS($#vkD)HFtfdwPC>mP&ws>@H48Vv^kKALZfOCja>^$sVV7zaB(A4M+k(nBO60hBmmi9|=hfZePWIXkC0Dv%5q(0M#+|I<y4|B3BSDocN|^<l5t^yXQe^H#+OP4&8Y#%+?=jDzt$R>EPfL_B-5Kfe>|rXqv=HCpYzVh=4IozY9MF#v~HfgmV5$s~~IfST0~pkmbw#=Y0CTnM!oR#$>v5+rh&8FQq{yQ3(F``904Q&W}9skW$zs#2_LQv3n&?Tp)x;=}WZNT86IYPNGxYp+Q5M+T9)$icwDgOpK9Io3PLk}`;tCh6Pq&rGcP@pVx~)`Mb0WuRm9rB+xI(U5nb^lwu+*<)rCWu&C#+)#)3c3+GEVCxOoGG4ABoLUQbAh=kI!9Lq866S)^iVS3Zb-bkXGsIYE>m$1S@L-WclnEeOO#eg_PTh#p9H@bK>_rn`a37{n1Dbb2XLD%(4gTOGsEl-QjkAs&x9&Hq7Vx=YDPgn~8rt7y3w}rdu01Z+wWL6D45z~EuF(%=-ANDxNoUJPRN%R?_F{VfSdTIg{a8dNv?_*bA~ikxC<06CzIIitBM5t+Q#QZ4MKsbo)=EA}ejv1twMR*gmIyhrUp@1~alE}!7<zO73+l{!1|hPCz><Yf2@nEG6(aW-r~y5tYkU!ZPf!lwHnhb7_bBDg!`Sjlx$v|`$6GWcxE_#rY38@6?({Z5ocW_}nhqE__Z4GTmjO-EX;OcoUMYc)@0?${C5DaC-OCtZS`6^z%7Dj<_8STJa=&!l*hiBru*sr4Bl^E0z}nI{!aafy&R(g!H$;6Akrwn6eYu1ZnOD?j>QiAdqo%teK})X-=c?e7Mh~YNm$FzKi<UJpD~md!_+f!yn$eZ|YIXl@=+3T9p_?+3=#U5LQm;}q`l9*)t$&4e!KokDriZ^6J4{alV(48JRIyJgDovc5KI3t%(NaL%yQ!de$$jr(BT?ciS1NENJ*Wyim6$6v5SZh%KnJ{6aNwR?7bgLmKmMnz7a-Aq>K(aelCiI6MEbWGOlGaJxV}*{L7owuPqK6;2<ps)1{kSFHe1J0YWgEaZG(n(0*^8B0GbGE1%GOACa81aoSf?k%4z;%zK*PI79U$%N~th$A5kkSx;CP|tYyU0yvfQWoG(sV6E&G)Y>*Eb*8eP?ruy>UOU+tBAjV<FxzCrS7+LabgSrFQ?1%MPu|z+Jb>tf)7?ZA01U{U|ta9#QULLf;kd2M7tE}!{^QurpEvA$s#iklFIXwnYwgOUq?so{<*N7veqpKp==3#2l7S|>)pw%(7ES=wf`~Hq0qdnyRPL2=`#CZ5e(f9LPj8X*%X+}XvEqE4k3t_B<P1QPmii|O<Ly**^if=_-3qE?rGjtvUK;RJ;(xD?7JE$jR71dP#nOn@#RCvBo3%fqIWp@_C&axjv?^={q;=|XFhgK6vO+o^WY0CFSfru@3`U^dH(R-su2NYxM+Yt#F28g7Gy`L&7I$5x<2P=$Dq+nz$9PPPR8Qe#u#CuJvgb^6QRa>S`kCl(kqzY0{+>bERsm2!1p|V;2YLIN?OSUM5X`VA>=qwcEYOBMyk`R<b{qTrlyy6h#kF`LRa2@Q6ssRcK|8O~^3$aX)M@b_VQ!iZ$jWj_C{83-&JF3qJn5M-B+O?BqsIM@#^5~+cI|Ml2y$~tpTmE39E0N>4^r}~qionMay3>&_{|_4MZyy-<_&HQjQ2M&JmiX)V$~Xn}xJaq;<AH$>Bb15AvIqH*Db^SXRY=V(SDgtq5y7NBvcbL#zOs+Kty^4+Bf$;pFiw+3Zba`AI<EwcO_Ix#2-xA8{e2)lT^vtSEkUIyb^Hd%s<_}f7YfBFtb`^mjK6cvX#)U@c)Q9O<yN#NHbL^KO%4V-n4#P`Hh^+Yh=p7EL7MKJ+BP(@X;s5+0o$l=Y8TtMeHVL5WBKu=ulu_t1%Y~&1jf0&$#B}p)C;YT7l0QgYw;0?R_VwVGdgPGe<Q*+Q6+<xU&}imH1$&f`ekn|e4Yb@*BUo^ly>2O1K=yOuQa@_Wu*TXN%Mf@=yO`e?%Bm`z|ZueE+Fh}qr;0()EqAURDftI7f<9u+ODDm`8)QNIo@akPI%uW4GXLj%7lUlT~$%g2Ml5Vel*ESWRI2@fhAq?NH!bB==kt>PsW6rt5x9Kj>Qh^d)u_TnebigQv*1J-y3}dPsNNCf!OHRRe~O>em)v4qD2!y1LDa4-+}SR4Nnb>;(wm_oqFQ*=LP6PdS0`LJ>O4{d6i$c7&vrLcCC0FJ8qDt@lk*g<TA1hZ5(K@8!VRq6NXM+ewo+GAm)X?vfFn_@p^eT8}*-XqCpP*b;lB#M*sgPf;A`<6(A~z0yI~7*px(aYh5gJhJ_}0{DM(F@Oee6y&6sDiABC6ZJ!FH^Mw&tO6E%Ckt^Z~tZCK;=_g(Pm<|THE!ZA_L_$XEQ%KzMc?uQr@eJvCcIG&8t1RNAm*nI#`^^FZY>VJaJD;?lTWi*Qi${RlGg|On7_``9eWyrEfu^~)BPDXxu`$cFzbSKSh8Rsz8&?4l#uP4kB5EUua~*%7YlE#TlNcenHBmr>&ObNneh^Snoj5YinikI07T;!5BFV<!TfLPhKS961sQA=<d91t~Fk(KUhmPg61+YBcdz1*?kO2{Rz*pDVHbIq1An2_7$CR`Jd;tQ4=1{g!B5CO-sKuD|Ek~NG^dIi1x8YUi5XKzLN7_Y*B5PTi|42TLF(R*QKZ6phP{EJ5fMS%(VogI0p`F_4oAW-!savd3doN^-2Ar_+HaE7T<$MOydw7s2JxdA{+KKwRR4?nK)eJJ`A$R(U3zCiEBe3Y;B;hW@g`YxVeX7B-eneu%{pPcrCQ;Rk8Y%w~-d8oCr&4^Rt*>kS_m{ZMe_zqhB>F^-x;@b>kakP~nO?CVC8Lm%Q7uV5T9LMtf*4UN<X45)M7HQd=*&}LS6cMaX@plRbzbxLBD&TcB=9j;XLfp!eJ``>l<O7gHZ3|Sc3-igOx2hUhMV3#^pB<K$9$!|@Bl_j?7oHfUsJ;6NJWGgaD2CdOchOxy(1EMx?$|Ot5`eL0eB&e`}XH?eegt11S?phZR)8_8<M0hrD|y1esQ0co#Zz}ADSO8{a1|HCjr@D%iOjaEq~Q24$BUs&~olo_1eX0@k=&Q;cH=+_*1UC!j$B(Vlz}?tpB>vyH>&!`<pi+Nhf?*uyTMI@mxK80x6IaWR);|?HE(GiCQr6#o0>hKaBAq=PGU}u_bsxcH3rUXUEs+_D+?_?5B$=H1K7nxziis$ODFzqQ=|ld_)6Qhj`O%z5)y;Eap95!dJyWD%`34+*d+@SvfaFOC>BBl7WS{Q(@|3*e*fy<U7`UaWD2;U+8ouKnOD<{oM>)pN)7@#IP0daQpZq|1o8$Bl`=qoT^8wX}-iB%H|0I=p{UPP7|YX+-Ro^<uk1R>_T}m!$%XY%?RcKm5z%!xceokf(1j!qRkgK!=P9n;Z~%?oPJLJke7GaC++uK8K{E4v24oV^PKly|K6H+P*%eH1w#XYC~?b^=~;@e#<<;#Y}=F^O2#0|FTku3cqJ0!OdJAhn<Uy$RL@hZ|Bal8*a`V``>U5DusNjsLTx+24$-VoUcba$;}0Ql=Bf!~Y}C$8^y7ecII?=ITm5m&X81&RdAH^KG)17~tDRmeO%8*%xht|MP>G-DJA0(eS%tdHKP}p_rp((pbd2qV8Z@o;@l>O#)y(U4-KUMZtfnzgr-y`0ZbSXR*Aq{=TIzrsuHDc#ma7jIXJFN%GnjpF11ktD9)b{>i*_ii9@{hfXWQ5}Z7df_YSo9No9oWcv@f!bLiVQ#wu_Mi_^#o*sPmA`9U*)Iy-1cCrP~ZO7<K~A1$~dzP9=!7Efz~4XvtbKIZA3!vZzv*>4LP20qx?f_VmG2`bEYgrm|n3Rj?KR;>FJoB>o!zup4@D^e0ecX)%;4WT7{Q9)ZF&Ie-#jf*1JEv!>0Bv_(N`Ysn>H{aIS^j#HU0r|%PSz?$ID643B^I{kELn34Nl-DnbxJc5NUB!zsC0nOV=($ncS=Y291I}Jr*8d?5-D>G1jqEZTmD3*q~01ugyq%v?nOTba^8Xq3A=(YREjMRX73fEboXeC_J5jh{Lqq5(>&Uqj?g27G?$Q$aCcXuqzKDfUgRsp@N>0$f%7$VW4pR5I$ebRbY9j^HQd&3fMM=GPngEn-JQtQkYxVe)sViXqN`x~zt3W3$bir3D$#?~Qp=#b^5uy;!b+qb#LuF=1vZGt-F`pHV3F(G3Vqsczl#6S7gIJ?Q`?&C-a4g|JXNMv61bKnSeqq}>+Ut<K4aUB#R2wo@j2<S%dtF}uog&R-4J_W2_w~rfir$SPcl;z)ie6#2^PiP2$psXj+b$OHV-t`PGc0ETyB#^*G`6WD8dGn&z3=69$=5IsH`)*1252fTPIWU1mruCxEe>!o2r@bfnx4Kw{vc?z~1Hpy#A;IxqQqC~XkD+WJQS9(!rc^td4R!d7HON=lIu5UJ{FX3L#ngC+@axuKZCcU0pDacUC}F|n%9Kcd(1iiX90+V@!``o6`NEjY`r1R1uII`50If*)RiDMu9jN%#uCq0XBpC8EI*q6E%<$n-T!9deC(U#Y2N!Tyy;<$L(k3^FmxWzye699YscC5TA(Le5j|*^GrZ!z&*?zKa+BEmQ4G=>!8xOmDKz4nMqSy$Aj;z>?kYYjpk3JCuT@;VivOvw=W9Uf>Ygr$rrTnf#cJDf#e1kJ$X~<VT`Sz{tRQmy(ysKS3Z`n@uveMx$Mn0EWjkdbdCdCI>fLgFgylO~*e@GtEG5}&K!9WgcKzgAbMu4$`CM*2~zn~6qMv*}a*acNEz||Q5X4Hc$0eplza6;}KM&k`G!i5LB8BQe`BRbAG&<2-#$>mSeClVK4B|4GIE}Bep+>w#l9mv!fdPzHlJB8QX1}Dlkb%upPDzzp5t;&n?_;fq~>?RGieY;x#h=8deA6JS#N+FqKcpj8CL8YWAyXx$xDj3dY!q1C2gQQ)AQO7j=_5Jo)wqAmh!?bpTCkICh^aXE=0+QKB2IY|nQ#Rh%eLFTh(6)ocRF{QE_xK38?;OBMX(hb=ZtM@5Lj`6jC8BBszx9y52^GOl=p3rbMi$H?{i`Yvoj&U;K$J)X9Uf=nMIIIRZji6^5u0u>RR;;OEznmOq3btxmj%M5q%QAT^7N2?`ChrN64LH<Mrm9?hbj1zwy5~na1tNElOOCE5j>eDx(`yNS|ED3W{xqjL6?{wF|$S~t7PV2!xHFZaS3fR>t&2|91Y0c5^uKX13hL<4=n_&mrsG9!8Z}ASlvY??<Wio7Nbq0g}D}-t0BEBo7j&1uvK_Axrq9L-fs9dQ7rFa5k{<SPgi0{$?Zj^U~x{v8U^pTE7x`*%MO{C()mP7@VP@J(EJO#a4MaSe;JC}G1E<IaVU-KW{O8|$&J@0TNsE3hFl4!kv);TCJV<QpZT79u{~FS)7jF9ygRJ;qqxvT-v1YG1U{LuKQy~d^8qgt^&6fc*--F$ca!&U1HjEyR^6sMONJJ~o9aAv3b+rh`|N~xC0YG}J>}L1Q*2)5B1kCwic;Z+GohJ4cQ<7P0>sSW?a=x1_9Ez`1M@C|QyeMfyp|xoqy5N_Fd?qK(eR1<#opMtp{E#?heLbs-`i9`ieIuH=GNhizu`O*2CGs#9PCymLXR%0C-;Q3Wlh?*!o-113=d1M?Nd<F146H~WNd>}6=ofUO?YT6ATKr&5^el8AQ0H}SsVX>y8&ART(W_CGN%alX)eiZpsf7jXJ{^0c4#wJRNSy6gPLx1yl0DB`!Bzl7tMXJ&4656%==wpZV$K-ikG_(#<vlN3FmW(Ap~9l*?19BDEAVNgLk|0BIM|1kF1<xzQO1`{fvr_P=qEr{tHXzBuVQjY9fW}b-DK7FkTKPlVn1J4zpE8pyKe5qlJ~Lu)7HQgqdc2ue`rt5oo`GGhqW&YcE`@zcL9xPisyUQYg}{9GV0Ih$j5*Lt>s_1+@ZJ;tWUGa}*uzlb&dabASPr-$dW986k2ie(l8GOV$FyFVq{nAW=@K<4p3nSU$a^DH)KPS3s)eepBTV*X6DSYShGhv~LjY@=+$B<-(!4;R|AS?=P8XJazofL4ezZzv@&q;$oI`0Eujo3v^y?5S7-m9t5=iK#YZ+#mOX}O}Qu9Qe2WK_c^REOl->$y-$X0GxA!aOjhX|dol~uAbs3-leEgf@g~=c+7jnp6m&eQA2421Ol#xF4pBj}TNvbY9(M)<xI|V+h>92P*C%8&WV%!;Txg|MP2h?!7$eF%S%)H7OwNl;hx#}JR$aUt+EV6tD@>LNe=7hT#wC~8Q<?@#q3?-J0VtPwk>{DCD=FY#0ik0=1l#|A`Pp+&q&%nlW(rmFN<!gNMYBunPsR0wd71C8-dbJYVWX`D9@PS!y>QmW%BC}5Y#OE;XEQqc2q?4r-RKq5g-GIV7wjsG(hsb1F$#14{GaNp_~uX`N<f-y*v6<nq=66V+C|e1Z-C<=4qX*@HCC_=5~GQ`qN0NVe6_7wg{01X9}GfXsZJlli9=t_IfusX{O^?c7}wW&`}9Q0@ziW+;-#<qao)QhpKUJtQ2X6=)O1=d1={i^GwnsCwf-s{-&xv8t)kjNN`bnJYnmwlB3UT99DfSYJ|tzOIFUNr6W7^l0Z07Lrl{#%m-_N&YCln-j@AG#D+LY}P;5DcMN;oj_-0<r8a=uW{1NyCj>LBDvLXf<bz8R$Sg~4m!@xlCI-h~S?`)i}(Zt>vQG9k|#)tmC(dYwS9>=KUWNb8qc*5`Fkyx&$UhyEKpitc<YD+;k-J!#yQp2<B$t;M54w4NNKFL#kPUd^u1WQ#=3JLSh!%E1X@_sYo_P5$bm-zh2B467V;VUVND$!gXAq6L2Yi_HvII3IEw`#p~*(RZl|9YMAPrq*0Y^L%ICWoHJrdayv(}N}bC6@k_f%<{Am<$}1Nc<G9S4uy{G(50ri1)bdUQs`0T{KqEZq#Cw$*!bM1p<0A!p9loU`|ic2FSxAKzagOlrO}_bH{YCxXn(auv?1;gJmibD5-&`5G27uujR`!h{$a6sPan78(8rB-91GaOXmAw8LRTBUl12A_hkrKPLJGSTvRs_Mn|d7Cwmj^69}%yn(piX+YZu&^g4X3_v&q^p&Bn=PDhh2<CRB~*3fchU}GD=sx+s>S_TM6k2Xmg0Y*G~9-)0&+tc}5h7iss<S^F95>!pX?@3#w<O3O3{%`Dw&wOE`5P>(_w524l4u)13o2=EK+7Ux;%a46LEq^EXVWiyB7_Q^7h#sK#pOh&?W}5I!N9br<7gm<GRCCQTW}S^lc55wTZ0`!sUkWktc8(z9J|$l9LptvFWlJsIT`uC+I`(uG{oC)~pVdjtu1c0za<Zb!1J&QHHh(Fy^)@JU)}AXjYUj1nEKsN+O}?RTi)JOz16lq|%3@7U<dt=l9jABblT2*uC-Db7@2H@X1IV*7JKMvaQOeMj09YF+FN0wV#B1X`srp>D+Qui;-e&@JcQAm*h|dh}vgHrnIGRTTY;$ZX&;}1eS!L}o^JvGBTfK85M0}Zsl|HPIOOJubXu)BNEGEIGUmNvyjubt}sqpK}sNZ*53Z5aCiFw^;m-k~+RKm{Rj5&~|NzSfRECm_O;y5}M-<NWgE?fqiOJRU%iu2lwTn<=5M9Q9-Tna>MiD*8C!BESh+F``v18ydU=*~b{REU*+(xH7rSaPJ68k&@Tbb%7!<(6m!>>8-jE84&lI`l5ptLhZmQ`tL*G>;yX@;G5N#|xwz{nt8dFuGExvbKA*J|<>RG`wT?5^TuU^j4D5#6oHuvh^`6^24qr$KZ1USlH$#WTQYz?pbZkv^F^EU0VpK(1f@|%E6bu{XT6h#-ujhMM}2MZ+VZ5+wpS(tL-x6|46BDrcW@HfEdPhPvCL<ds`%=jeQYmDM4hFeo(f8W1$R(AgQUfG_Gea1#4TMZcDCA3M)D!k}E$35Cck4HnjYE$aVx0%zS0~iZzdiYsuPSYTFEn$A_Ugai_*<-hk#)7q@B`ZnfoQ$rc9m0M)x2w$$v4ZX9i4tG6t*_XXOgJL_$VwhhQx8i5xmn4EQR-tJf`p?(&6q}_ke`-li{_&K#mL<(PGVU|UNN(%*XCqY-82W$qX#zCJ>LHoJI0`5X`H!;f>k+24eA?z!SY06mx{17-8G302$yb$N+h%UwtTCA2$t~d`Xz^87Q1VA|5VKz@%tX0lvBo&BUj=+%v2z%h3cv+iioOwgC`)?WG)dBr2f~-DriRCU5Rh7Nh&YDx$OgX~a(1zSuO45?<#Aj9ELLg-xJKIqN%zxmO(3VhtPi&y=Nc4=yM7*vkz_`*Uc1<I9q^zS1OsTo3Iobj-xlxY{85_C2ZG5p5CQ3{@IWyyOHq6cbs`UNScawDC#a`@uLWwwWnUu?HEnPwzM)$m38z!YVM0wSF&+ED(gS_<0aYhTCNK%g(4W(&1?w46YVxX|Q((`c0yPyzSV<iY75C_ySW__5r=cgS6z{A^FO=@@cAX|Hg^FJDOy}wTZZx>PKL2;a5dv2f@+tfOF1kD9StV2WJ9(U~Xbq(8Wdy<x?m6KWHF&6T8<7cm-<}9~qVww;#QMcDtJNup5SuPXA5!LrX??_QyUN$yzx8Koe!t?tX2wB*n*E7qki6;Jk33^DD+Y=z%=>@@JT;R7x1@WjHoXT1Lz#}O9cqtkgz^ukuo^6dV=~bw-XiSu3X=xepCKHNU;@>pzd8BPu-74+l=1qB(TN=9Hgjp;D1-Z!&5f0i}7ky%a8p=-^EpI~$k3)=ab2j5%fdzGFNGRF7QFwJlB|Az5RA`ElM9**3e#Xz?n>Vyst4JR9Ik!}Two(GK35%J)PrHcb2Gb?pI+PTQ9uA^dgdE(7w4ekiCrgEMSQdb-$_B5wu(lc$002NhKZ);8R&8Ow76lbHc8HO}`W1u~1eSA`_ad$WB^x^I#)PK^7Bfn`bQiKgd_sXf20~}{g8Wh>wVS42*627d1^MHX)F@sJ<p)Y;mwCS`CmhfHb=}qn3G>ro(yK0WN6jISLvu@!oB>DC2M7~Ff|QC(I7OsJfl7O9Z2-?GH$q7J1a<0cFWtTi3%Rrn*7F36e0ITT<EMJdE`gqj%|el0Y3NR#&xQ98cGY?2#zl1Qd7#JMFa%*;8wEkZMxuKVGFgb=XE#tY@sm9kkKju{xI%}+kcsSES@*!tWh`0)81LiD&Db%jrr0+={D;KS@qKxcfuRl3v&x2za#=sasMJj8Y`Bn{s2w${Jc7emJ@}V#U2Tt#q)Y_D#9AA?N&m+JtJ*;+LF}IEAAOsCT)r&X8HF4&@RyDTA4FClKWpFj2W?RDUcnf|V>CFl)s=?P>x-I%rLmC^b*ZI9*_l4cOwm`{Hf9o0!8du<tvL{}JJOMOcMWNX5AK}q0u3Dcl9hQ6qK4@*+MA=>3xjok9K75_HLn+pMJ+X=qHc6#a%|c^8AxrMI$c@<)Mf=uSyx&N$&0xMxEzzE^H}+_E&>v*nDSu06QG5MtZy7;&jb)Mhf#m`_2Cu%S^KVc3O4f)7-gTVbGA+9|4jth(wfRs1k@o;Q_JD8knzEa6iooBp$lkDU)Un^4AjO|29m_DTYx_U>9{0nku&%Kt#WqQMNOd5*~v9JcJz`>Y`OWd7c0`+Hi0fbVNc6@@zo75)E|&5dB>L4Lh1aULxg)lD2j`KK#S8ccA5j2MCQK%jf^v%2ONmj=h`V{lILhcnWjsfz(j3a#P<bXPWo$)QLAKvCVfA=JGP7FZF(AeuEy&sUHbG*29fq-NH~&+0H)VH&}P#4{P3$IxXQQ_#%ba#&1x2=IF|~`44PTbnL|DgCuiG!q0R1srd~20zoe;tOx$ZaDFB<WSLn&S{`tH;5r0fThrh@iF>fxx!S}P55o)#T5gE`Sys@+{WmRK4M*9{wzPISx40UfZb-%279D!A=cR!=~NXxK%*kqkLR||F3U$*5q5?x>%du+9|bHiQQGIyD+u#JoO$Z>4~!W8F3&b_^t2m5&Fo7{PAurlD4eZ(H$^3YuYwc1ll7qHfT<XofVOKul8?0uS6cL?eq%Es^Y?LOQnL!~^)Z$v+Kf=S;s4ZLf?l0YZG7de5YsjC|<&X*fud98t7GyihP={&|aX;Z_>mZEv1$&X?*IjIu_K{g1@6?EMBV+b;9803h*wKZ`XseOd(f*@keWIZ#qg^WY>cDW-6-e2%~DxF_|@k=*PB+5VnNNWjSBh#!2we8~biS6fPx4e3p<n|#IHHuntczEX$;}O%cl)Sp+8I4w>nzEIwbh<wRG+|i-9DosLA0rN`cwTtEz?6qR?H0%V^Ez@s<LE6}6(q3kX@K|c%&sq@x_g)Tv_ff|M!%C{Nwr#$;AR6Be+k4(HCt@(A!Id<aI*Z;qTLN$tF0&&XwvK`Q0q#y`QV_Dc1eI;{9>|fB(20SLt6q`-jPx`QmHsi=HdBsz<U6&oOm`*xGHEH%|I0xts0mKa@GNT^Pr1FQrs&Y0HUrI-p}VtGZ=LgcqRt#(%t#9Ldi;C#{zULf)(arQZHG|g);<ID7Q)X8X_$LIfk1%40U^#AgUUvyI~9M`ay+Sp5;rO)k}8y>n_-oaW^t2X;h}1*gAv;tX8EVEyO`?G~ScuFUf6(oEQ@c!(sZ+NJH?w3v&6GF46v5Zj5*>&3$!FDl_$Af~Kdv9v~Lfe}7(WoP?<vT$^b68Sq_(ud;!L7xaDt$Ct%(D^ZNBG>D&c(xSq*TnvvlQ6tbZ!YZt>Oz7|NGtKJw5k?TH-l^eV#G5{e&=$fT_@X`n@V~0#pSEd0Bu$H6fQ{oNHnRc0f?Q=<Pf+%Qbs<ai4W1X`=o|?v7tPaTJg=(_I#W^Eu1_iMe?#o_KuoJKYM$s4AbnM3=sYql-27iw2~E>IS*2tvFq@2B7jPi=9B@2=ra4_A8$(BQcjX3dvfJf9^tV||uwwkVfQ*9DG<ZTcoMI`GSj`5L=R(EVnn%`R_ey0~bmCFbW?Tx7Lc;}%(hFS3yK;RLk>S3>P_~*gQo)JvGIoJf`XUVvlXp~zPliHle=4U={MWems-1KiFZiW~XSIHr-hgnhl(ut^oQz<DHkO$cYrRP%peeG7pn^wac#$N0XqMAizUvr5<nG7+7Ug0k4!-JFB)AXj$N`>8%dmGJc)7vG1;+wwBkSinzraxs*V7FY_ztOEf$?BmH~ee3g)N{j+DZWISdYVsI!+{ajF*U>Y;fm#Y}ePHq9pykEV_E}aI;z2FClp`ApD&WibxL>U6&G6Sc&S!H7h}SWGb7DWP2w&K;5}(_N`d=%zVOb*Sd?golMxBPx)O_(g|xNLb8MFZRYC<*Gh6>cy02GykBZXDrZHQ6P=Tm6|7M6tdyNmhL(q?Kq%#v!v5qV8#e+M=E~^dnCa^<LBx_i5DfAGJ7J@!3z<QK5>=e*31qDp0StWs8fZKdJMfm%0nETF$93SHrN4@~88N?DD7jk4nINNC{{L8MjT|)R48G~P@R3r=lu}B{rid`Wu??HZJ|`|TK>-f|BLS5)8fBK}6WfRkDq=xun1NREZ;fR7fwH8G-A<JOC#P&?g80^xNXn$fAq}}q3Bw%ruJD9LYq4Qmv|U6rY@~XbCh28{LYb<h+L~p7gh)dn6OGj%(@{05Mw2xfwNWKPY590OE1wT`y)+Oa7GNAS5XCsFGqaW#wU$W;iq}$I(_~%KHKzwHu)x!%N1`nC;o`@fsB4Z~t(mGaXi9x(tx;5~te>qqfzZDt@5`WcPFQq*hcX0)wS@T2>uZwMDUltTOLu7JUb4T>nR%yaP7;?&Dy=`pLRE1PaonUR)yz3n1{y<A)3Nj*oSdwVh%W2COqpz^)9FwwD=R-#rdF*?2T~((Lsw5?h^SgvlVxfvQk%`Ana<2iJuD+t(fN@s774>H5g0Xwuz>MATXVuFXC}gj7}d~WF}VU!?rSMyeEGWNN_`34zsr8{pZlY;WR4sX*74(MJL$aNEA;rDT}Oq_k=L<w3*WmJDhYGsMn!`Z1e*p45P0~wu)Fk?@WE&2)|dUc_uUXW=W_oY)Yu;5y67S=GrN@W{oRZ1d|ijcy`%(>P6UpG6qN@ZmFVxxyX!7`l=AIH8DlT6d%O4QdtT|_lO6d%ZI|6o%6^Y!ukt^R{tZ8J+_mfIjuh04WPLibYM2$H&o%rMGRMRR8^*IOHhc_g%P!NVxSD^>gKdS9rZy{;i<t+!O_L*{x!Ot&NE@k*OcLr?-Fw#G^nmgYB+be_4OWrpwD8jvRTBpm_U6iZnaBcFuA%XBUBM;uX9WtEc|+Z4SC>5LO7sDfZ=4KSC{&LZF=kvRCv0-!*wrRL;OIm(^<(lenQ+~=+?qxbX4i>LAQ0$De6CZYiMzGWv~JS&;f&=YYSpAzLXl)DYG!86?S@5^f;f;h7VI+c^3k^%*1&avxI7mCjVQo1FKJ?ED-+_VjElUZSl9;%#PJbmX*M%M0T4xDSP5X^WxiNgDAY3o=S0TW`~0N0OSj(dobOAgP_A#>3KcjCMvS;N$mRI)IoMG?<mddh-x<nwE<XACpL6LYvGWp~Y*H3<*!|efL52^?=u&r`U9OAlaZQ5!y6yP*qr)fFp=;-7>CfZ4mJqrJ<6Gx;@SXF#<lBJ*4#^~7LV=)Sg2AwKJG*-wR~IgX??nmS1^Uh%VTAgmT;IN=b1^=KEBkf#@^Z^ZrF*{&A;0+iF^5YdzsJvVp<D@H!rpgqpIvhA!z-?I-e;EU5IXzAckLdYbou<B-7@dH^J{r=hP&^Q*~JK@<XySz&e1pUS0?3zK>`b9S_hg;CZam$PDoimlA<!jm~6D>ayJHiBQ14lYd}M=aj7J1Minz_T63Xb9Z<-g_Slj}<KFli$8-Jsf9@v73fIcZ%$mj`W;=1``!*t^2>sXNoF)R3O3mLfr7bZs77!omEE6XRAb60H@}L7@0SU|nm<!gV?$y~XP-K{tNi~xM)dcbdfz(kUK3s8KGjB$%zd5dan&Cv+oFR~gER?pI%>Wnx0?lcvzvvzT0^R|Ta;zlTr=ghv03ZPf5|cmx7#t6XWCCF{9F2n<;L``CllIME-GvsgmN0|09$+%e5KAzS#V+8!4(k?|jCMqPo=DS+27!?b(P_|iyjv&=ei1eT3pAyskR%8s;_^0suq7A%hJuyis<asOTUT&(puPk6t9IoUJl)5Ezzc=PYbPJ)SP!p;@gL;!G91@ylIKi>Ohn_FmUr7|z`)De)4<fVw5ofDsr*?T^B*47?i4SY<$e(rXhKRpV>cKUnT4=hV6#sdg=7_+5a=|rG^2Q+Ducc_p1HL`p>lWt@PYQq@=ODxB`;IexZ~w?Cr~N&33k9$kuydA2mzGg-kb{yOu-TUQ+197_Z1_~p#WR9W7)0$WawDtYMR^^htcVw)Jc`uhU%zCbtiIW^Vu_CScVaq9)v=R9Z?KdD5C%)2cEPY%@4wH;w?cG6X0wT5J-OGV8xf`<)*>!n|MBpqd`PAAvdlv(4W-<E7-P87qhcc9^D-5J=wA8p;$f=`>Jxhf%&;y<-=`Tevun8pzyqA^DVVj6r(x$CgI&2gYV#gHgvxk8W<C)+yQ}uuU4uJ%$qbslL9i%j2tMg)lK7|M*~WzXGjsIiAVI?>$5|PHG(A~3cpmY0<gozDm)h7E~1-`)9k(3pK12vG4!6ne58^^GO(b1&NJTt?fuL35~-dkD-Zd1Jk$~H{n_H%zRo^k3}mt8fAW%QjOh=jrWy<(O~=bm7sT$>9Jer(+E({u^ww9SYaE8Ko9?G?aS9mDuM>@tD)VZIh)KzCpSHTG-Q984W_I{6H*8;Pn>7-nqX7jFhl?`L!CMFz7x!WsctC02L+A)i!Ye=7Hj>a+JCW*WO(0@KC%(p2TbuF~Fo@>}6l>ZP?9u%&{g>L1&{#x7!;5aZe4EnWhBo@#M3WOjDY5NF;m5-+wzuH8IJO2mK$D15DLqE4F8{Hegdpp)8=n)Sx7ZT1nrGDuk66+2HL?g(f6J*MlhzJHkuu7u_(d8xf{t-Wor;+I7f0HVYVAUebWLaGWLE|gAX+3lDAql&S-gw|@!=co;HLD$+8&yS7|TPEpd7UtS7|1H9b1#@aDgj%bS^nu9LlRQ>;L%Xbq(aOS~5fb!%f<|!GM-zVmNAm$N$h{ukr`IUE8X!Yo6rYpi7V|^4Wy+v$Ouxv^MIJ>i==Tdc(1-sdLJ)U>|m6#b8-r+L+B#1mT#%e9U`M>Jl8V$tDDfBXF`AS8<Ph!0@dNj7o;?W&!B8SC|k?AMod5`Fui{dvViUM@!~WSjT0rEdtr`6wh?`K_Kvjn(U$phK)3g=F-mdu8*gxsMcSfqdwr>;tH|Tq)#I-x~sP4PJmHL?HbxVEpeg4FmF`za(}{4;-9@0qN=pkrS)ddJgkv}1$u!+IWC==B)Vrp2gf1^<?sP{1cgzixj5`<y@|g1skQcacg*K!P?XE<gv!tiptG-dtdM6o<|B$BObCNV0R?@ZK^kn+rB(RR7wlpuobUp%k=IwVKD(fX=q6y76<W!3F0(8d41ZX$JQ?IVQAm;X)*0C`{E^-H@XkWj-J;3NFn!e=cO8HW3+8zZKp^9uHogpFa@B9A4yc(NOk{9YcBU!K7SwFpN1Ka{ahxQmKaA6qMZ)6WXwfZd>ZK{uc!S_X+@ZMw9GpJ=MQ3Zz%^bqx9+Lkc{443`EBRwqKYeVv=8F<QZD%)0cPx^iwY;1-2+`&=O^a}^TOpc`vB@Qgp5ugMCZme8w?IV9L&O=z#mr{0vHpBjg`ugf?~OU!IDM;4@6aF%k|<Levq8vB_M#j`p6lK_3(I9hA6HHYii<^*qQ|DNSQTm>o-cZuJ%a;cMj5ga<tVF}RzN)rjN%TFV4CbEQ>3$l{!rEmu8Dl2SmCQ@I78%fDt29o)w&BlZ<SQ@>{r~IMb~s%$`rKp_V|5y#?uIc!3jgLMfmynW>{q&N)X^w(RvR?1zmyo>83klNfe&S@TkHg-a{QruRU!;VVfPBCs^?}k=)N4Cv_69yV-^gG8*@bKLe4a*MoM2n+@nPNQ13H=*#=VOT)NhP83r*80);_xbdJWl?<6&q`T!)IBgS;L<>?=KQUc_HegrqSD1a-w#_{g>%b1XRcKC?avwyrT=pPDqG|v^moT@w7DB~$39$oh;<HXv$~6jwq01o(MCcr6>(2UwI}Ycp@Tdau898`3%WI@qI)J~PF1M=-)hq&)R6EgU)}0G=ODufZo<p+(KqnLos?IG`{~e2OH$xx_+`TIt>=?Ea8eYX7G&sef#qRkO;j+{OdZn6dRXH@T<6vu?Omrjtx4b`}8&!_3EAzYxcLF3@K!;(kl&YWuFrSrTp9f@FSondC)@UcIrL)S7ecKLjF?a0Tzir=owb%*3+l07@!h>|5{1fQVv4hl~(^%D6TxV_YIqg5j*!B)+KG0#W>8v=45v^lKHSpDH>kwRChGx&5I}I8ghE4W~O#Xq2Y(Rd}6K$owyAYfj6DlKF6G#vI#E|#os)SPicwzKbjOmMEW5v`P(9j=+$cYxI+?!aXBB{4TphsU_)ZQG(@Zm6VpsSKnXS`=hl2+sZFgUbLyo{mrB{v%ME><E9tPi1^Ub_T3ERG+Ga^G1#i=|@m3!Nqz_NOW9y74e1Ro@3<K+j7t@y1hbTB==G5ZH`Sh_C<pu&HLQ9}TCm$@h*O*E|+X!T>Du<VT2neo~oH^m!l*B_Uw-6sUF(5WL&@17cy#p$YOPc9V9vqpmkfp|gB+@<I1+A;c{uu|dg?FKIjm%_dFU@=7Lng|OvaUnIzOSyabNeU%PoiQL4-Mrt}v8)lTQMo@6eZj$523>KOq|2VdUS4p)n*e^H!fbf`o{L`MYqC8srW=4;;gxc$Lo=x~isjQ^P-nYMkYdF|DR!n4d56nkYBrc@FO@N4{TD`>k2^JA>Ly1VJC9xhF)k~s}I+vSJpeR%L+OJ!y@}kz{_BfuL1HsR;FH=w$w`{4`6!eWFO_%=AQg7^c1%8I}{U_*_khYx=!F5^6QfKfaP_aU@J`F}h$UftS@dFN@(gI!v<@B(rAXh^T9~lJKlJ)DD_I6p|EHnNANXyXj&s1?_+eYYO0fUG<alj;yCC?aqX4M0&U^<{!zWc`oN(L^ZG9<~o=moqb2?>&Sj^rYHKAcVpZpxaZo3(ru{w0~p(77w+JOm~eHz!AB9xYuQURZNipHL~JTEs2pb|hK$zasNJR<}Yy*aFN>nU%ViOV%HdO)v}|3ohJ^Q8r!gy;Na{wAdSwJ3hc?UNwd_i)f2zLlXtC-b0ve_D5zX6ucYNAOeW@wIYb^P&~STUY=4B(3h&&p6NU{<XKf<r_@nYwFBlqOLpyk=~TPf3i^0_q{ktpZ30Ye<@9<1xgwBwL0gqf<jaWWJ#)e|aTfMO=c#vYZp_pQA-G7}Qqvv*ijvO)w5bFV^#{Y{)qzlG<5U0tbC;^8=#N;yH9^{&y%jvV5^lpWx}jFz7sLT3YSqxJWJr4e^nMA(p|HA4=UzJG2EcJIEJ2llpC8oGhWb1bKdxw{5Kr1i@6hpDCI=jGb#9SmO6014;Dr3%w*^4a2fWqyS#PzBV}WH!7k2ALc!zSPTWzt07k1*`;41VfT>W)FT&-A^fj$4_jQ0}frD+6CiIB<1Hxp>-EjGIv!l#WjI79A%p`vhA^ftsIrhKtU+`71GUediTnsW4SnmXS?nE#pv4o#z<ySeTMIUa7<b0$%0{?B>bl6z9M0Ue7>_mraUrPh5?Z?mU+i-II*K+-`sL+Z@o571CuTe{ilF~<lNh6vnT87D|F*<Idc7%%!ngfDb-eO`yxyk1y)9%jB=^LpuuN-X|m2FN=ExqsBzm(&$db$r?DH89qIl%-{%w}?=g(O_jlv~0{2u<_k))Xg=2stN(VM=ku%9~WFoDnu8N>4zT-av3NP7(Bib3elT#oE0G$ORA^^f|e+f;nN0vBux?LxkF!<@~2E~XmeNKp-mW6|L5u-MD~cFbB#(DSks9VQMysTELAm<GHcoaxf^eXDk_(EHxE9o%rT}a0Z`h(fo%SqhKUMcOx7U_8ToW<+DxGBYI9wtm&0I$d+_QWGQrJkfz54Kya)~hbo2x+DL;NVH*P#d6w}=Xf!}6>@HwD&@#u$QpH7;`*&O+h3vf*Ae&n3QCB)QEv-qfeFqE?$PJ<^@iP4n22o}Q(zvN+p#BNdlSH$_mT4-`@i4HnFmohF?mo}n{K@w`8>w$D;Ob1;;wH!?V^}Tj2;*{x9j$m*WaT9;`G6$3}*(yP+t-mNr#CFt1`%=Z%js)0TCHFfEtG{xqOqCLOLVt}XA0F>%knmoOl^1_;ds`Xr<l%cA6W=zw(@&Gyy<UicGVzRWmn(=0Jwq=dY~JPn3va+S!mNQ?WW37Q$>Gt*S`nEjx|7?+b}$-@R0u20<rQy&iGsLO8wgoVmQc$*P?RhPM`YQy&?}+zzYwd!UDK8D)2l2i;I6NXAZqs5aZmdTfUcq?goigrxD|V~3mxor&ROjo@TV?{I*68><fOyN*U&rbh2a)U-+El{eA7<)1pzl2pD(X~X0rq6d-DJt*gOYPyvn@LwpmKF>29ZT%17rT&2fawER87(WFtefAm73{DQ;Ri$%>oeRrDv5&em2Xvh7CY4-^Q%h*KTYpB()SqpW=lITL#mSCH`oIA~#iRSx=U$_H=+yXuBTP3p=4pP*6xZE*W5JQ&u3`o=phi$;5Kf8WD=QY;?(1-G#l1`PFhb!-ASPX?7L+R3vf3*sr}$AP!qTA_~sokXy_@$R2$A*qSW@8a7ZzTRYTE!iqx`mvg22Inxh{OdU7hs-~%ZzFJai$w(9l{LKR5N-LSU0@+*udt%3d*-cj4SaW26PczHNnj3m0ZZ&owOdo3W^c_)d{qDsu*mgn@$(O&#@}W&Al?+-E4J!yv6#A6=(i$kcZp-};e#sNf_;8@pxq(nSEqkD_RF1P!~M`(yvfy+kIi`3BsJU3phxt6o&3L6ZQ{c^vJx7xWW8Ojg%nqWcow}uRjy*TM7~!oQLPd*l{2LSS7gAr3A!@~3+sp}gohcA*y&9gm`Hs74_!a>Tb0|CiuC?b=lVbVGq3*JoTl+up{q+;0EtMzy4(1~8-nO7-PI4M&U><1KHM2r3Y1_#^>UXW_DrG>yxcCo)2vl~RwH4PXvgvu&3y-M(4mwunuH4)Xe9!v%r&ERubz;F9;gK&bzSSof8%R(G0VC)xqpZ{bYt~(COK(_h#2->$H_fLEI|5+;YKH-WwQlD6<k0ROV_K5Bu*uP0!2DAnzp&~3lbk5weL^3f94;?e58tNGO|>1I-KFS$P}8`;-xgE($;RZ_sK-DFIW$Dh+c#N9gzWqR?2(Ah~%3t<`bv1OzK;bwc#~gFdpHiIJvEG0yH@gX;pU)12GkfI6VrSUV&UMH#_wcwYjQbn@*mj@8Eh3H6pe5ntW_yDd&c!9-}k&P7DqBPZfY$=qF$L5Q*tCV`*>eO)athMriF}v`<h^LBiWS64&+|H71X^0)9&4OyulpKX#DT6wmv4Zt);Bxc2MtTGy>WC49M7Hf7?!BHCRvUnQUeDD%@Y{7#e2x5Z@v<jmKJ>7!(x{4WRFACMyiA}{3bxgy^4lVUbHotAEX+0PuO%a57A!ToyV{j_b082Y%wnXD$9%l~};w9=Y3)vV<S^XM*v9Xy<~fF6U*e<@;7ZnfFbC1n0w9(!i?LoFwfXQ)CBN_~Gn9irJpXYssvMJH|h(7t`%@X|M={62wvawF>aPLE-JIXw2-=>*j;28$yjhp#l70jT%TH4F3VC5<;tzw~jKbdsl@1>(MZ;nv609z=KkYOrBG-Lt&E4T_nr8xOUhAlVBT28QMt28IK&$bXLzV9*>f@c~m)csj|>yMPF~VwaHo){T${eOl233I_|QycwM89CHnFZYF0(g%*1jABF+`lWa1YJJB8nxnUYs0m8)zfyqpT+p}pz(1Y}~A*U+Z<OL?{poET0&yC^<qN`Q#!5}-QT8gKd{Wx4E1TL6tbtwuySv(5`*fFR!bk{ktN}&vF8N9lhsv8t35^J_b+FC~p%(#2V(Wsk7lN(EKd<aQATQ&LU=9eIwOKrVztLChCk2~_3#}n{hkWWkJ^!WvC4E)7?o{MXE{xslQiCcyl{t(w2xEd~Ul4lb7S~YB@If4aU^s)Sl|3@(i&u*#`KpGY04-b=A5ZjXdS#d_)q6VNvQC}#si+Z!4ZS`oJ2Qk7|&xcsQb_Y{Q=UK++ibKlZDJ<l3$|8suLi(nvs0E^_b&8fbKGpu@Kua&3Ac12Zr${57OSARiA|Cu<rpB8gvLmVsbhnTaYCv@yk8Y;mA@Cyf5yvHGbzTy>D^8jPF&k?=m((@=DAb6vpp`)2$8XID5cqf)WJ34~`GhLVyc>f`mY1+B!NAF3zNMU9V93;hvDYHEY+ePbl_XMgRhHlRUr|_gseu(fI~12!>;_Gb9m3WAE|Vv?6bVez<N?q)j{y1Dze+5uR&-f4L&1usRV<U)^X*^dw}$=Bk^V$A8EHp<AZXhg8_AOz|IVFwlKDTnW#Jl?oo$EnuzxfsIyIUX|Kou{mUrSt>8a@?%nkoz9B&e{EIbR(Vi6hj<^05Asjkpa2JY=aJ)_4Ui4+?8AcjIwfMZmmnkroVO^Y2^p4+?XX*cOJ=xoLo>q2|+?vpl5r84A=?BMp{(x1tok^yIe*1?)|lr;&ufH?fFuk+Z&r(7&iP{YBn^8C6PAf4z>N@-}Pk`NBJi!<t*r<E)Q4Znghki}p1$YOVn_pgK39Xp28ruz4!41*kB$zLX7RX;~j1?px!5X>E7y(V?|Nb|t`fxDW0KHsmBHr|SU_>NR^0Us=;^u-WJ7>frcC|fE6nHK1yxS;+5j4a9vtO0|PD{5h7PCkwXWI*2);Ex}uYQkgJmZLHiG3jyV(OqtxuwR2jXKu(s92IET8p?2R9c_qs3<l!Z(HzSv>8>m}4v7Wwm&Bo$B)|Gb+qhIZL4Ra;xaENpzJSD&Z~A`V6QC-8TCTR)8C>E5Dac7z&J&T`->kgI_`4}bU{GKX076%Z!wlG5)4090R*Fa@1Ue(|ff-1?;safpym)?G<SnO7x#H%FLO9M#h_Z^*x@%0;<B#;xgEuL(AWdW2%Cr>e?sHIh&Z!&c{kfhE*Y|w**u3}{V};ajZrxLt%x>54TAPbG>awa*(%F<-)E&mHqHi0deAv@C!q6@lu1=S3iCiy&%tdN0QD!C6tMQdt6;}!@GY^qvTj@w+np~yLoDz6BfnQ)$<-7#``j``;P?yiqR+LI+L+>NLe^#pDGqY3U!tgM54g@efh(G{%V*c03yA=)}?X3DgNoMd8N3#Bw)glLGL~SA9sj`7fE)_Um>3tiV8!ROvqMB>fc)%fwPw36}Iv;H!g`<{0BLZB}_y~C5K?je2do)5bd1k;Vf)1e-yQy2Y%aDZnWHoT<azHi7`O#UikJy-lyhSGNfCBduZjfjjWgZ1ck5(<?w-m29nSNoa_r+-*p2BR6fr+cV1J@)1N%KgG=lfK<441ifSK&|kwMvlGrkO#p35Ev%!LdG;`x8VMnERkC9|kd@trMP3mI0-pZ7P8;MKs)4<gmn%W?XRVd8)@5Q#i*#Hs=tB+|XU;kx-CCEVzZ<{TwL#({sl5qJJx^Cms$1$tSd#fFl8B9aoa!zyV2zxi2oV*|(u?a}T2j$7^aR3WzC2F=ZiL{(|&f26)e{$o#AQfnkg*Eh2jVqRWLxoLc1e2Pl59ZNrQuFfs*Rd{0`yDoNKJI`Q8h&$Xg<tpZ(zTgiuYr)UkJcIUsu{mOr(;IUsAqQM-?a?vrMw)8(J-n+PJD<+cBroIG7OWbkUa;G-A1d>9N0W2R4W7-pU+-UK(Ui}`4mxYY6a_U)GefG}}!6Cv=g@EN`$w1rS>=MGD&%V^M7((}hO-FFRc@5p|u-+GeTJwfT6|GdhnyTL_M6}_#q(1GC&*@;36K1|uSn~(yInoeeiG-O6v1?g1bjeIw!lV40c`M1W<Es@0oh@lS3+nG)fONV;d01qb(5e~jTZSN&bxDN*Jm1;vz-8w`(oIQ`2<f~FA1H2$XOGrTzmP;7N4SU<V(Mv&VLmq5MxE-qys2)bKQ=s0X+ADp`$JV`%o=Ck!-3%WTIzgniw1z~R|{!7rmZ~Q_!Id!+UDal-zYtSsU=Rt5@-km`pd6onDSN2f_GMZG++YVOoJvxkI^j@ZKtYr?}2uf+{JAoIIExk6cE}|PedcM{oxW@b^rHWLm0kVY72AGp|(Wiqki9*XyE-4eOGLkm<1eT_8Y!-pIqO2M#q+-;?IB+hi@8T{%j^D1R{AerKsbwF@0=Nmwx2MpJZPa-UXQ|z=L-jjxnRymj8gS!#qE1Ep_4cZ|G`)6iM?<4IZJ_5)xoZOJkY}D#qE;xzv);*@9nq%<m_q;i6pT?V+nSE$0n4t5wEfA0ujd*cncBPxfEKWFcC3R}Cj9kSsj{)dxt@Yc=i0BF>W;<O-$(=n?wp)##kbQ2G^3F3C!E0a`*Q2C+?+(pDfvZ20leoI`<~OeXvGE=+mNyjx4EJ_th_XwG{gSI5lK4|CngLowSY1`aR>4o6f5+;^UwIgSTaYi9|pgSUxP1}8N%3l)iar!nD7v}cOstv7<;W~KzefxsGF3ig-7jUBdi1m)OR!&If)V-0B9M(Gz>qixLtavhl{7k`MR;>Laan>dOa;B0n!)uKW>Bt7RFFqb*3n4#7cPGt!$c|ywX6_OXCoeM5H)Gcx=Le?HdpE@1vHAoWiOKlO$h}@EFkZGqgf{wGU<5-~^gyb!J9%6%JP%}c!wF(X>Uq?`!A{BM=gdpWoti35?IB_2rP5p48gl&*F8F4R^0zgp;;48hf#I>MDzngA|SfN^iYOjInXx-+iLGuuF&>4g@+9`ply##a<q9Zm79^YEM7XuR(vtcFPzjj(+lF$9zzml;rbY_b5{TR-wG>*>{7J_$-(U=HkNrhmM0+~WEUd;HdL3FT8KNGN@z+!!C&|oujHN?nSIGCd*%#Gd=fggw-xRN#4?+QrCUlK)xW%v*xk2-%B^3-YE8Pa+UhX(O}g|S0|09LsdCqbO)9TJqo@~#57g_QmXf|p2r2;Jk3NQ369q`YoMzDe&ll$$LFme7}Zr#Z{fO82h8N%*lR&v(Q-jCFBlj=;ImjI&r9%i394@zaroM>a_oDE3PBdQ~<{a*vZ#3ZkJg=u<r`+p8;uR@Wjbp8@PDk^m=B0!6c%a&_w`9=OQ0_ig?|=>9LILXWsA8$nq1nP&5s4|w25PR^_wrbBVMhmzyu%~;S+BCFK<o1Q%RuEvj~7As8`pdi`Xf>M!~F^^Hi{s@oK4LDeN=+&yZsz__@SVgHs9E^fRiyIXgidr1#L1#SKqf_*1QY;=*H}o~KWCOp0(~zzyKE9N|s+p|_#L$<})U0u<Sys5AU;(l>f^CKd8o0}eIO`P-KD=$^Sb_PFs%3;Z`Lx8?2Kq&C&W50@F^h}wO3MpUql<&^?#pIfbQ0hurv9zc5^s817Go;u6^kYwg!+n$q2mB^UQIOHP3Np+-0NIHt&{X%h#2tX9LmRxL|&Wn??hrk9OTnn8@RY^`T7@PtE65mJdZTki;i3;{^=+9r)%=(Sk+a=5orDT3{c<;4ABP#vu<gr3W>Ty?O12(%jTorCg%3>V#)-k#S}+!Zo=)%1zyM2t|VMhKG5D}jd(lr%$g7z4T^uY(L6TQH6vd=*YgD9p|$6yM@$>Fl8|&i)07($jKU~9Y<_G~N^Sa|iAonGgIfVVc3vF!z|2@}JZY5)3toUkd;rZPA*>O;PrwMoe&=^gQgouUNC6B*tCtrxg6);neS${%tjU~gfH~1e#a7uCHf_gMok-8wXBr#>0=tchF1lZ+NFl$xa)UR)LaBuup-vdOgzfWVB}*1}n{X@YMMqcOGBRpPu@H>h2L>4xyWM+8(7&0WtSVwh;3|5upm7yxxx$VoESc+sGN_@V*LUB9M6__^0SL@JW73cB=7LU`7Dyq!=IV6}N0bh^aq~~C5jF-R^!W=6y;y1c%+QGWI55}>+X=8{>;-@}NXg@v%RBTL#rKfilw^*4)uj;1aGhgXn+74{q9dG~mO9B}p=JOW^Xyb{vjQoNebhtqnCo%Yvk4JZ$GeIeOsEA&_6pRtm=SxN9pgWVro#2Jr{daAxoq`R3n9XQm?eF8qJR*hgi=o6yDacbUyvzBc0gJme2hLI0}L|$3*duEj!HB$Jl8&?!20KtNBce`Yo91)7C<)s&kG=2&)7fED3R?)#H-8*_s-`QlMZEt-hSw@QbkWcgH>E5W&F9H&96FR1jN8uy{tUK!v`J&Pfy!pge7fm?EI!z#YYx9_P6)(+IKLY5aa6UA^J|9&J6(GbwN%y9GW`eajjE~gftQf?$<?2qA<pggd2=;{;`lOkES4+(orrOq$e|;n?G#03k)U*V;uf<NrxXOV9-H!EJ8hW35xz{gsU$H*^**}$^@HQL#OIS*?&1Gn^+ZraGYM%uN@b#2zx^=;b0))?T{vq9G8$hZ5tYZmt#9deV;_2HVYh*Mx6yEH^Bn3U;X(M{jsD_zR2}E8TYIG&UGUFcyj7)Y#1YzW&j(O3W9$}MWhE202qP7ME-74d-eU=ChjE`-WV3!^D<N@s_jDk3n=<kbVlc0plNh;_aGb1J|;dlRuIoNH!`7A%b0I>=icf^7<?Hf9#8`T-59xX;a-DV$?&=$5wksmVaP;?l+)g%7>?g7mtd$MbA*+u8eqwa!wl42q5gkTOPR?Aqz3RP*ip;Cw@Ra<U+C2SBU_)sMa}p|kAfN7XVC%nFbg+`W_%K^sb}j{XGdpLyjs0ra@Jyoj&r6>tl)#krhJk_W|WN*oxLvF=cUe9kfH>BHNlY<zuT~Q;N$R{uKoZ|EbpGEAJQ)(IQ3WFoQpr7n?pLKCCF~>QMBHNO1PN(oahf(p(GKs;u^jc1`3rX6ox{_G41K)tOW@u{b%96IYbpy3sKaH_9{c4Y0>V~4g8PLoC}eA$(*bMoAP!U2MqjcXxrKGtxH}*uyjXmeCQ-?i8V1PD!KiX@SIYr9hs-kH7X8x*2y(bfrKI>8Vi&PE&s;nI&%seD|)ATZ%k|%=(7sL6sicA2ciYLK#VhXU>?`f`S(Aym<O?dPzDx?nqKdpmUA}Aq}>!u>x^at6bEt<qpgG&FK%2;EtbQH&DJ33x<blo5jza4MhNtf{5tu?)`iFcnTJ&AiwTrE1s#j0!jZQY=0Got%7&EqQZg5vGjwS_EfPz(qE32Xqc=;l7_6P`F+;EmkhQ$ABSQ6ieqe)5;0f`Hy~nQdyJC?;m_QbgO^Y@Kl!-|YgWEAwC<sG1L%B02vm%FTCSM4jq27KN!^?C=7(R?}6dPo5Ui%V;z0vUm>DNY=CH7Mumix$(<|}e;p<XNrom<eCVXp*ADlKe$o*@eQx6BC8n3qb`*w6Ij7y%_PeiEHD9=6poTl-o6Fx#ZsT*e^xt*XWjHvb;x`l6obX?-SAz6rw+i5sXWO*C$HK<EU6M0GhWs}IDd2-!+7i^W+C@q~QejRN@~a)Z(FzZ)j#Cd~b@<DG$?IhkjCPRh+Xj0l}<Z4RM$eJdX~3yZmf^AzPvOla~~!uchyP!{oksZf-&r4K^6&`Zg@9ZE(c)W-ld(D!`SSS`SHJYXJ=PeE<I$sJr@B;Qq}<*YDdNFhkT3ru%9F~xozG@-^p$v~d7PY!tx+QhoG=w~Xkhdt-e+Lj1LSa47e9?eq?vsXDbHa=pL!!GKe=M#CfrFa~*NhkRpLeKr==pg`Q__}px@SxrfF^zXk+A);3q63uyPah5n)(9mXvFt~spm!z#QH+Q=ODn8nYfR&0xq`~6_5QTX%N?q~#&atsbP?n+;*LiFY>O@;8YY<}J}1x<y<w#!1KipJjOt*aSPo+{@}YyoWqLBuozCaG%~T|Uf#V9KmzhA0d59MqV?oX|kR1;yt~MLoyPr#+7}fWJlqe|5A$2i{L|5rDh08IOM<e26B?R%kfn9WDRaTH<GA%fV;OpLA`k3@Z*#S|$5Z$>V$H=W_i<s-1j8;*QnKoEiK(#-HQ>H;a#GR6eA^c47VVJMD#=XMRHGSY2yd>iCUh?h<xquz_!N)}918Q`d`8-2l6dB{1|48FXZJCGoHlEGzp1zCiH?C2d86jvA)=8^|rlCUA|8%oxNLVJqQZW<?3fI*6?&H1JmwDR4(k4h4uwX0<a`D7f)pJ;xl4^aJPH@RePW9_2MEnyNO=Z_VRGBNcIqcxTxQAD-Oymi<f?kgn2IiXor&mA)nX7gri)%@d7ju119GB`a*D#GMo~fcZ^(qb_yh&Kpi6;*El~3H~dGAsHfSmbw8i3W$RoI;{#_vjS4XGrLT$UFIHlPRhGm!YwsF@$ndcm_M&Wx0PWxN=?>z?&G_K+dv)R#C4y}@-@eM1^ER$Ni<s7vn2e0NZh9O}QqvLokrJg@}uC2N7(G~yu`?ttFciu478%@*X(yopD_iXc@3r^jOQ@`rA<o25v#_2E1Th;I@$)0<&5(PU4rvNnRJXLR#Y9BxbodfUBscW6N_wJaOrN@3mTJeJwG&~y;7eurL4|5z3<ie(n50DGK$<b7A#8=T>A=io0_%j@8gXe_Yf$DMF(oEk=iXDE7I-I3}n;0`9>-ZPoc!<hoCDXFL;QN~sX&WFbJsjqXv5qs}CI60IpeM_P&jlOV2HaZNN?HVIWy92Gmu(1;C`w+g7tFt)t2smzt!C%Yb5*C(wm;;p#!~y>~=nbRla&b4=jTif?EfmBz+c=MuK;}JvGK+XT9i8#DGVrYI?sGm~yMt52)(=t}`Dn%x?cjGU{l;V9-6u*jDO^kh)byvJYM$K)x>-5+jqtRGS&`?_W*v8Qcwt~UtaJiwhx`h>IahR<2R#MM#V#OZ=_oG(Z#rdkfU-j9fwLi04WUxua6#_yQb004WsLa&ia=acN{@nJPx*KzUl08(Jj|>^<D90AAL$;)N|ddA{_A(uF*&{oh4!;Hf0M_7w0HW<LBm$|i^iT<hAk8XT+P{ts{3T(h_;QuYw=R(VJKGvIHb}GhpqW%?p124#XPVse_?ULb~z!O%ehM}Ll>Fn+PQLHK_eh;Y28Yv3+3X|5xOFmdnmOKOYWolM*wCKm7|NkE_koWp&Mk+xOTCsDKv%cvj5trZ|v@nZN76%<=k!yo=DMbjf-w6#?#lB={}EOb%M?3S02_{Bc5HBH^h4)Y?5n(ulbeJVR#$!R|GVu!s&67mru`RF3;o`#z@9ah-+aE7fR3ptWTVo+a<QX1r0li!a#rJW_v8iPXe30Bd19-<&ad&Kw2_f`WNnQ#RijyeciM?liOGw<z3w}xcae?(09TR{<VC<Z4sobH~9XH;^yW})S*<4W_dJ&`dmsiN4H6$Vr^876yNBuh^-)w6z1}qi-{&#-7fz$IZ!kPp&)BFkvu?+<!Z(l^^GrMLN1j_M--j4aZv4F=Yl7c7BUjcd2!UDOML7}l~LmA&;|sMeKA+Wc4i{8uI*!K+jAOKfyrfeeR0-gHa-!cE^NCztzG`S7CN9$FN^7Jk?(qo0=(Q(!5Uet9;El<c~n!6#uc9r5Fls}dVFgxt#^yf4Z(48e$y)mhy4lJ?JNSKW`Fb1EDf&P4Ro~eFg)39qy@Oz4j9AZ4PmFodDc_pDe{MKBS`&x5kUJSxQr9Q5e*<GN)TtD%v7sX=OYJux)4<{R#Ia@R%^q93JN51GMWsE(uw^5p;EArE5oT1wIWih0%W@_^a0y;>E%|eKO;Y>92x@pOpCbnjPI8AK^w@d7POb9Geg3f?2BpzR1$k^u$`7L00qP5;IpB3-ajjBP};XFZSoaMvR(9wB8(V&$ch#h3w0dQMbyGKUpV^_r3Nnap8T;@W6oTIcCK+_(2C{IoHpBbV4aiN<S1ht$<XcQfH1L#zh!ug&tb~YJStastjO6F+#av9p{g0bkz?J?=FqB_J);hi(QD?*<9~G+iGJJYV374X^aiA*GyTaQEQI1wFQ?^`y)^Ehp!#&DPJr^hB%im23GbQ#*#A_13*_noD&Kf1Lcr2cwE=Juv+Jxw%>8sTm29?<Rippk`@Y{c!4*}11nH+mS=A~is49Dl;rvK|T-uU$MtaLcL~TH3Qxrvk;JO)w0)PT(0w2%%a6%h^9p>7&u$n;(YaY;pBX>aSO+IY!QthCpx_sJf407Fc-5bnKcwrJ=n~Le#*DCLZUjsr|T=#Z58~43%Ls=NCl$Kl!4h)ayk%G{uP|F}oSgFf#8<W0w^9bS3{g|Yw<fV|1%E`)XcJ?x!W}Ohj!=$m{lhI>@4IR!{p=~b76}ev_<+|6X5^)_m;fR8x36Jik5`e?Oe860cYmG~K3A<r;b7!zZ3<NwRAS9nAz14Dw;}eV6s3=!e1$#7@3hh)?RaI3X3dpFck}G0^KN{5M<6-eG-(Lvs?-sRVaiK*`2FoX;QoF)2C<{)dRyP%uYE@QD+MZF_5b+MVLT2C+Itg_HlGu<jsDI|&FjS;di)vpmZ9elaCY>H|B>ie(X`FLDR}6q)kx@aQ@tqM^a^R^izycReC!`YN3>{=JHj9x>sPG%_Pn`l1(Z_xiq5oI7pn_llS?<RHLD|zsLP%Uvlty>@F_bVshC?0DSU^I2z+gZVO^BiXOa8E7z`RuPfeiyTs1M0!R_ZBG8(bg~y3j06OR)x1tK=9q0FgyHyYxXrw*0TPfu{ge>Cnt=hoCi23u}cj2A1Iit|~@OEZi!B3Wh4g1sjaOIYoC#E0tMiR#Knw+v`*L)y6tw?3R{V+HyLjHT#aVt=G=z?6>XnrMpk3vc_!sQ#$F3Y?*bR-PTq+<9{aI){g$w+Dy_IWsKC@_Pb|JW1KF%qIS|s<G1WA>*%y!R=4f%H0#P$wB8?IS~~r0o%5%q|FKEfnW0K<2aJmk2He@74W4Mz4^59Y%S@c_e(N)K+qW^qB=TsfPtSfzuankyJHOvn2?L(X<GEhQLs*9>q09?io#uy^hpz0<bt*&Yh%Ucvuh<y%i*-6lX>Hcj>1-Omxn_~tr%ki(t~_bSpEXu#WoF&mX4KnjHmBF0b<#{m8>O68_NkIRsdVeLE49%1l6I8VKclhdtd;%mT3bGyF&i-n>1djxEJk(SWg<Z?<aF<KCoD~K3Ju5WMDGw0lY6lub2D|(C=HUhCnz4jhglXp=VRNYkzS4wQ$n9ac8*4Ay(Jk$b)5Ay55p|!CcGC2P6#9s+D;-7bwv{=i6qrIS`Z>EGzqE=#r3C#YI#=UODcJEA8B)OVv$}_qfp7lumG%k!UF(EBoM;xYTy!z_w4waAG6<>d#qZI;ygBHF|Ba+Y9~{#f1?WMF%H-Q%IYb3)Zr`Xe5B5ZdMA-c)RRb&WMOu%OxZ2SdUvupM6*YFlk&eL&wD$^+D}#*VtiQh;rFN^-NZB>i_S;u)4!VgNx{0@+X;~uW0AmoI7<WcLg=K0_{L0O`E2*IZ5}P8a6zGxiO98MpuzNS>b7#Vx`Xrj>eD)jok<m4W~HNOrU?oS2M5p21$EpNfpD6pL3J^(JgBIvRTj{N+J%G$Pfn6j!Tjh}H8V?u=#<x#NHf`#cJVvHDghU>rc_NavL@_1B7uB08q_dNiQ{pMlpH(P!6r?KM@p4;f^roJR=}b%3_?*Dib8ASQc$D0B6AB0tIMjpNUbw9;#|$*yORzrWv!>XOP2ke^|ysjX=A04To{^}G$wdtf<qN^R?v*>Gpu&0YgdDv4F#dCGC@_jP*qQZgyh46VvFI2Eguny#bVkvAgRL!0o4YGLlrkrJVmDF-2$*uKa+NTXLin5KheF9oAK@CiI?O|Y<bs+O(iyQaV(g#?!`Gp$eFT(!!>bmxJGb@&|#i?jAK1#Ge|F1J4e4A9GHUxkKjPL<y;kZ7S&wM&bl&jI>wsIY;DX$Uc*^AHsoY7Jb*{#ZVo5p>9z7x>N7gMLmTFvcz0DW85qZCWi#Q10**ik;>o7O&YKa}mv|9fE>y?M$9(gh%DX8&7Kta363MfhJsx+_;GTwhBkU-Tx)=yAXRymtb7%5VGmr1dW%Gob&iHO=H_w+BI?KxY{j>jRXN(xyl@llBJJz3lV@)rN<SDKjw#7z3KrY7^jKx)v({(V9m|X0|NM(=`dZ+B49aOd2T6Gg*EFkaJq~G#{ZYjS-MZZ@#J<{46EQEBvcR9yGd?y`lds^qz@zC~BzMaoLwTUr1E@qT{+Kz`#XYUfrQqwQbtdj-0o3xM?H3RYNo-Cb3Uo^&LEFGrPaW%g4w$K7`l-?BjhXcR^x|Z#*C}l?qC9K_0Qut9~)iZu+XPho=l+ZKn#5weaAZuMmm)7-B5}oBZv?&=Ww6M#U@==Y_;+M2344;zrV{+o&$qH%#x#p1&41|?arQ#7ifNO(oHWa;FC`bZHPLq#E-4k*ORq)?UXv9tD6&DtjH!8X~%|e?Ql^!AGHcs(rSIjD@SM~}W$jP3RCv`H*GV7WHF=2B?O(!Eew~nificd|oV;7(F7m>55pYwVC>-tnB)k{bv16m+X2#`*R2mg%7^Z2>A$$HKxo$CNvT5%FFkq;5EoZ^yDgZJwIY}@SmZx1~g!kiKvpoij~doFf}lFpjFyHRn(pbw7|qKxiTPDo+*1^t64xtjaYXfEe=CX{m<5#~NTEIOrkcs4d}MVWj;`E`@x!_@BdB~D(7Qvn(5ZULOZcVyzUJuW;zC0?M%pm!bS9A^5`)i~~WNIao?;&j}kg1Juc2Tv%zV>03pyL&ww&Z$#zMS*F!A0FWt;Xv4Pf*g;BXM`cbLjfiCWU)Bsr6#d+vSd0@jmhK@DV02(5?m_bo%iAKbUZFDUx;9)(uPTwYa(5g-YuCdmm;BDigp>j?xAbC47t8ujMT;%f4Wy1T@t%4mkVW$n?uZg(j>hEMbahw%4{9nye^Xr=CKf<kSuy#tdzMftfaXz*Y-@8Ne9becet2$xo7Htao!j^d2OyN!Cr#91iht^$M@2MQ9=Srm%B$Pb4#TXq=)Y8Ta=7Nnb=h-6;kFRg<ua9XFUWc))ku~dL+wq!KDi(UEGPOlmP$$jWbLozNSls!iG2!I=c`{(g_V566soUi`d=hbj{B4yBzkmNvO(@lyq*qogP+P@kw3~0vE`1Nv79aiYDX2xrQHt!H`HKM~c~Ga-9eWh`(pO3$ezoXS7}D&cgw5Kp?8)>@3d2L**Ua$dm)_N9V+q%c)pM0RmaSecU{k#dY&N9?EgNeZy{h+ooiBFwgYMV`0yIK&bebUHrr;A&3&<z714~%Yz3@<iP`Gq8^7e;(73XNntzGFs0_*4fXi*K>*D~v8IVjWf$Z?l+2rgJs4kj9ffs*GMOxoEhfu`x?G#vcze8w-gaG(a~n2X%*15_^)6>&B1}}l=(RA%#IiZ3A%f(pQ6vhDFcYuzGW=KvdYq}FgM-7mM%+*+<gWWh+jA7mRDu;scia)0i!rJrvIL-XsFYXQEt&xU0Q3OUKmZ&Zkw+x*csv+Ok|2<jA9SLM)5=dJ)HorFLo~#Yj3fvl!pH!?zyN~)0B&V-VO2D_euIwoRTSt2pJ~bsh0|_pxWtHpnuB5m`P7zX|MblQ)u3c9E2As(EQ*c$2DW4MH7~hDWbig0d0r4mO0qFL4bZSST`H8*Q}@i@c(6MLy=(kz<H9G1BVbwa>)^QO_yqQiDg8JrL4W6cik0KKgtKD>bnA+i*a`sy250yv$eF0VpP3mZd5Tx90&b-NHo`sNOtM@}V>8a`8D2Kn+KKGg?ZD0G$BP>~O3Z$L6LD}c_aJ1o=ht!nznd<S{f5gZ*-KK<cbX7iyM`X-42+`Cd@DEgH!ExzVJt#VqTFOD2hJvy7?$^3BI~Vkpn=P-TCvy|@x2uK8^1TFRAqg+kLqb^;3Q!4hH+B1*BT-3+DZyH$&bO`>i{hiv?ND(5Tu&g_O6Ob;^A@U4+*^|$*csjJ}o<#BIWw3xP>6KFUg1MFZr{+$#h}z{*DT*A5_Ca08%C0pyud~Tm-6q|8JZZLoG6BHy~Dk0g=34|1Z4@kU?=sk+h}TS7N2I5uqPqo}<Q0P^QVk1o6ZD>s32?zKZXpo{ud;?CZ(P7qfh@vCGxbR<d`KvbhOaPu?P<3=FzTjTtQV4JHikP`U6yZN5?Kr(e}(6TRr-8TKqb6_7m9?b{RqakeR(KDn44v6k=X?NGd^ym>k!ZkN5QviPp#BEC~kpUS_*#^0-$r^?%y`Tc+eCAk%Eq+-d6NQMS;{H_V3ZWj5}F*yLEt9NnssT|YPCXopEd6L_>>y`uhdU7gedqSQS#h*773U7hX8)^d1?gn&%<aUi&_;8n#CqF!6sC%dKZvmFC%QzRRVS&?!47B==c<-+CxizMNH)Fux3~4Mt5c5mjf0;e{#5R0D8JhEh$uAOus1OpY7IqgD92|T+B)1Q!b%$oy4l?qKC@1875<0%U{YD4w;DA#Q%7IQ$bXH(vvp9=CL!B+rBbQIQdJpTD_e@QLb4>|SZA^xKO(As2_w~5jk`BGVZ5E_^lZd_gz1&eFI!saGISl)qd_989C^}fU-xp7h;CU;>%dPOEE>T@`<B>Pq#$8%<(4kgcRHG1(RYe9$VC#o8O|7cf!&<ewu2t>b*_QWORmRe~yxE_|m;lP{H{7xc0fJ|eZh>5V_2B7|VGI`{+qyi4e;XQ)(@Z`RAhog>6_*tjT=M%9Est6W+s{P$7oV^!=S7!^dnue0GKB@k2kP8bOrggpXe_ARu9_laf`aXi8jz@z5jnE9CUx4Ol)s&SvQkjy-bpgPe-|lj8Ut_ZP3@^3@Key%+<%3WdZ<33Tt-85W@wwLU8+Ji3KdbD%H+}l(c3?={)!ZeF0^R8?P7Pg=K(vofj1{6vMr(gg9!Ww|F7ET3abLF&cumJs*PK<w0h`KfKoQRe21u6(z&8nCPUj`A4|^`bxL4Iadl7JM?$;0t;&W6u##dSN!qEXlc?@c(K|rH_sNCgf~z3SpA+U!;i9b?2+k>(#gQj)L@%nfESZTp`)5pWA{KJE`53oN9RYhm=zHx~-yJ)P?=I(13B8dzqFQ6#S}iGfBdVsk%d?b{w1$tlh3Rf9E!`n#NH%`(N9#U`k1K23TxQ_syig(ojsaGY$`fDh1tgLBVW0A+5aSn$%*h?ia-Eha4zyT8!ISFU`!5~tW#Bmdhv{q<_^+<*FxN_F^wb|H@eV8`l1pjFJ~n2O<k;pg<_{VJ0<Fa<!y(~h^(ak@e6Qby@_a?Dz$%0c4una-=a`bsirVoJ<r%rxvV%=DjHKHztDY09fOrLHS2zTajXPo=ui12}I$zsq#Dwt;yVr9*q@rx3dSHUkWP?qpEqRv0sOk8`(*7@j58rLJL}+E?Fm47!njMv=B=$j_(<ROwpHf6++>0B~P<|wMiJUQs>+<zSX*SF(i6K<}W;+1S(n<b<ra)A)tp+Oy#7&Dn7HwdC@;vfFDq4br?Y~UOo{Xb?H9%d%lg_k94+eIExIh?2q4)WsQ4dsJaF(5uoa=Ti;2o{72h-RHL;_L;@UHkX<Ez;V8AMXrGfS<|F7{tf12)5*8H|lz?wWaX?6r@X`yhPI-8ko@5!Y)3gsQXmL&^L780M{5vMu^<rqKeu9FAgxs^Y$it@T+R9gcjqO23g-8f04Og6E<`bIT|8lM1PB9O#-+#*LxbE%9Gg#6>CvcX_k~{$sPBS_~ZU?0x?J|ML%0Fe1X3_0y)X3s^-ZA$vmW?LcEQ^669hazyS`n$9bv{LD8K>y@O;80?#I+e8Mw(K(?98<MBASMqeHSb`r1kM3(neftJq%P9sw_sEts9GI(7RJHRykGi&#?9L6U^O~zXn5?i25w%9K-B?bL&GKP{!4>GzM~zb3Cte#A84A0zp)$8^Xx1Hs#GA~u*+IGOpy|T5cW;7}pvtWH_L5&I{bJZqF+ewh%|}P--oL;{miEs`VWi++!ooH=GMhD;?3U57cDG1WSE%tGGRE0f+AQn8;qt-K8Su~59#3#^Zroa*kTMocjkf`T_nO-uyr{(9-vj=r<!@GI1K6>+12-~mb=;jruD!sj!7-%TTQJQJSSaIhE$AsFXx`j2fdhne8FrkDf-d-~Q4xit=s!?Mu%ERl6F@ahp|Xp?1V<z)i>M=CIcdGoHo$g0)Z#{C^n6`B*JS}G&u)?G`c=#`npS#C5-^+~et99?*@O|vK0c^p_OC(9F8Sp4RK=@QrJNOwCiKLOyuC^D-gpUQpEadpEh@A#Mi<RKH&!sSJ(}YYje=CtLei>g*meW$0s-o<^TCN+=yYu)M))gc|Ez+h(TgwWrai$CVg<VjLV2|hOBDFDNE0Af?;Tyw5D4xK2$Q3-RP!Q9I~Ka%fGS$kub2Di@%W+Qnf}xlIHq@GNu(tXwPpGeyKk;f6?tA<O)^qw9u~7@UY?m((vweP$ak>wL#%Znm>7r-Z8%omI?7_T=aOuC=eyuAPT7Qyn<;jcq6uoYsADm(Kor7^$exmq&`x}$JO-%Ob{a|aPZSsQm4Toh<v0^*&SGRn!p)mo&zatwEzzs!_%n%o?!y5QRZ9DSz-v*6Fri?H?%P66m5+kJ#WroeG6-3uObqVv#JUsj>tS0(w%P|tdINbpnI0e{`zuQNr4P7g3KuMz6~d@5Mc$NaBUD}u-SwEo23IUD#qJ91fNvq<RBf^#!ioW1z;WtXwHNjzXd29xmZ96WP|B&d`M%6i;Pdp@iifqE0I`+smM2KMCH1hfhf-3Bf|ks$e8Ro()`$2i7WEl)^N*f{jRAjW{#X0bY+8->-~et9vwQXIzil{5uerzY!ntz=O<Tk)Do_pvtF<QN7^bd0@r*?zJQUEs6*dKsIPR1n4jrvIKw9>l3JgU!cHc}yXzx;CK$qJwo%SrIhI^20VO-9E)3FsA&UV~BqDUBTT1OJS(??1;XjUZOB!`H!De(LjG>C`kb!9Uv+!B<b!YNO!`IkuLP#5|?Cbl?ERw3ZrQ<HL&XGLJ2y3(P9>}HK(oz;>Cj<n?5241VCb5SM<o7N-`V_?q#pGAOstOADuC4q+1lWMY2<PS~|3K^Qa?iuJup~P6?V%)7S{MlyZEeOfene_afCqQI`vU9&@>iYd{DFe1WyL}|smt4;~u9{vKfJ-aOo8+PV`_&TuSDLA!NCu9?`Lv%RO|5z-Hq~cF>f0I7-T@+4^xZI)g)<40>fx^|eXVVWWfCmtfzasw9a!Nzg$8rk6w5i%ZwX@L;ZE_dxR=Xoy(|KJ<qoOnJW>RNCV%=g*d{-luGs8wf_!zC6|jESn;W}t2(;5^6z}^&$}ugWse**?`Hl2N4rhk@<BI&CJR~L@{v*uLptHcWHHvrEpr-HZm2!dvTTj`pe<^})t$<wz0=#ZE)-GGj0qqP~?xDDh4Yags!1%aN@q{QM0segB&fYOvvV7aL(=iohk&7-3IPS&Q2S|IjMXmBq#DP^?<Y)-~@>urn1os%wXOaTpmqNbQhV=EIN$}Tp=0>5_HJ9h0b_~JWL5+jh7CJqL0#|?n{-E51OSuHTsQ=A?;(=rTZe9Dd1$_X=HMyCS*32>EI|m`kI+yJ)F2CS;)pxs#HbH41jbi`*XD>mxu)_PtSz9gyj5<LgzLMxn_Al2kF%-vm<J#HlLX4>3EE5Qwj#mORHX$1^?k{_|J#YKd$)P|yr&`IaIhK8e&r^5I4UbpE&^gQD2s5nV!<n%{6AS2%2tQl$xxG@4oWKyd8dsVnLYJ7aWAb82>PgnSS~9uwasO=~fD&jAzFC`jwLgDSH-JR75oRyG^5w>c{>2NxU#IDFrf&6<+ND?lR%W$1f)Aw2GEs0es^sHSiO68z>5t)Xdxu<s6sPxPYrc?+vxlEBp9YjXEJZ3&2-+NY(Eh=55)KqW7@{TtQB5H}9~q7)Np>$H*hyS>3_VqE>=N#cqSJN`5H=zR--B!l2lc#umpAyTqmSF*n<9x_BhT<EI7k|XMyL$?YqreogH#034SY}>1L}>(VwpmW$rKiYX1+j_O?L-MN4nC>_Nd5k2$dD@rVW3t`6Jy35PaFIekTv~ZhqzKNiG;3PA-YK{3JWt^k!V)M(8s76g{M-y(Qr=B~a&ykKRi_hrhQ-@Pdk<(-i`dK81AEyK)=ve{AgF#FF-h+<v^k{}y|PX?*AP&}#&=?o(PGH<v<R4>5+-W=ndFPK?Rx+F!Ua>b;a8)RpvPrZ({af*)?o%#%CB3OTyN2LB3)k;%;5NG4Oax=(vGD?RIG`GlewpB++_oEMq)nKeV2y7|(P+GWmw2r^xX$AN{(3)_Vd45=ohTzP_QGcyN#Bqu>e-7m=W5G9IilZqwhGl3=HemHTlO}dZyOhT}G!E|9dfn}J|!)CwXa?_)qpwacJ)SUdRi5jK%4t~kRq9m~?7&M|RHL2u}dszg9=t#NNwrBUrWc`6hQPue&w~DYb*F3>s0bkkH4$t?Q!WiUDkV@n-tQ<tgFsBlUBjSn;iu~Zr%-z8Tsm>0{<!Zmo3gkW88-puepc`8sMa%0D!=vp38U$in%EYiFq2xxr`T@`(i<nZ^LURBoRKPil2%+V8crJ{Y-fa<M=_Y}@`>D0r?U@rYg+W1K|L3y-SoEy*$kpgJCWLDv!+1jwZOsnXlFAyDy+TZ8(M67!1})zSypW?m!9nQ~$;a}4Xu`u2tgrpuqPbt4zQSQ_RBg88U+LvBy$LbS{OyQ7_2b3D_w7v(&61vxR3{l=L^@cG!7B{03SKc{^WOc4Cc^cDKDrE72DZXM0R0|rK^xM*ojo;_5rqwCZQiqoWuPqt8B@Rj!MyY~3O&ns`#gqKYM>n_$}E~^Df$qMF~%~Lk7yN%u#q*I;hEQS(?WH#YwvGcQWkp?P%l27$-{@17)@Y^Bq#mGp;k-B0U}9iT3BG>Df)Ht=4Yai1+$bwHL*+`P1*(KIKwe^T?TY+^r2|mpJzi0c`fLKLL<~gf}g~T0@<v*30|#l%Mma`o#j8>!XLa+sb`!cU!z<FBKn<iGD8T~vo*U2ul@h6kQs4uZm?nz{9jhk;wkATUl7~#_fb(%Hq<Jv4CA4sFA<?1=9*`QapN8FJ+pM|p2ZmXTHnY_W)pO__d5VsCKRUQh4TI@1q+pl_CgdIQ7J0ye9%3EN<+Q+87083=57;oqM^Bq5!H4^cT=bku(}Mq{9+pbhBh^HhnQZP`~`)%QrRjBg!7zfVN;r<ZAueI*n?sI3Sk-^O|-AKXG(-&8mn)cXn`dFcW3qgco;_24}Yvt>6;R?RZh?e)79PKnf-!;{Q0IND<5#_j*nj&mz4b~Z^tKS8l4fK9tvK)HfXof218&FU<lej^{b_85KT76szGVPdNw->rxkKGRxG6rd1FL`>=}I0moh%l1_!{45ik$So85VWF?2PV1Q*u59eUw%Tza|rZ+SNTEflRE;wx!YTnY$;!=NjIbOGTIu=Nj7WOHbit}eZ_jKm5zG48^Qx7Mmo@+L6^LUuJ*KC~qb`HW&92g>1)dyio4GtHDvR#G$~nBvgnp56kw9)*X$Y(4)wd35&G>&{h?BwOikOSK&GqAc=%>RSQCHMRoCYX@aF`>dp#7y?z$i=TZ4oL%S7OHII8W#B5d?R^l}-ntu)pf~o|-t1-E#m4&m5FS?{0XU;n(f?FmKpDJuz;OOq0^uCY@C3Fuj51P^2xwTN^u@TvupJshO|T1aa4Om-l~T6yiLhPHeP@QAUQ!EQbBJ_L65sA?V`k|&$5!fxi`|dX-Tu}AbeBcK6I~5WMes1^v)&AYBM=FP9fX0tt1UK*C|rTqVB>Dt>D-*(BBgm5ZtTd0pq)RlHDK92mWlmQ<$|un{0K^x3AvWmb)aF9ddpfHgAba8eNyeZi1$=%7qc^bS~FNBZoW><QdXUnwQ{F}1)vjpI+J1+*RmB_lyIZG;O68(u3IxvJ37>bw3*(Y-X=alo(k91)zH388xa`6uf7OZwNNA6@7=;mBX)~~sW64?1~F;WN**f}R&692(zm$+K?A}tAD3tdk0(wr)+7~X8uy8p2Eb*z+mlCGsbfX5Mge%~1wh?ERhOJtLC#8<-z?p_=1l3W0H_k@<-s2|7hZaBjLwQPskC>=;Xg|KQ`E*8l|mKVe88ES2gkN<@evO2lfh|NL2_fjkDmXPV}R>r20dZn-6%|mD9tcsPcbfy`{aBfTG}qc-uKbdhN|&t!6&zWlxaaUcfRe=0(T0x0w|9kw|G~NR*kztcW6`J2xIjpYaA|97>#oaq?uhQ7?8w#CR%ZI@zB~iRVE^Anq-UwSa1hr0O1v*tUzA^fz^(X(@_9669&c#6U(|993CS5>fv&9TXNOJ9Mxt+#-yXahXaq$Q10&<h=T_?12hsR`C=Zwv~w7bTO$!@HF**D6i~p5<8*t_4+*e5h>?ya2{ZKA9kM5k2tTYKVI{U13=n42*?@>r>5TuJYWc8XNYN%(@#m1$+)aF)Of;8iX~e;0kx@|O$UwY~gnyfwCYk5*k|1?zA4e>%=N13BX=RMprzvsG+9&xwUbyG}ws*9=C0x=PEU*%`cc7w^$`3zop<bOSG*2q?BN&J36fTv`tn6=u1|<D$?`@=7yaFl#j34NlA~gYK7y%IV0axIGQej`}#y;q!fLTj}E}GOWO3SxsufjF?JF1%IeBM0w08yl{go2GI0Ec$TP-Eyn6y@`FiT7?#e$8)fF4}cYeybak_XrCMB-{_(CRd<N?mmGG$0<;O0*0h%4tu>yf-}6vjlN$lY+T`*%<s5*gv+$N=G01aU#xE9TI_-0dReWgZI-o+rfMUG^&y}&z=eBjhJ?I@=du$r7s*#QaMsKgx;Y?%z|1YZ6?|<(mfHnnSCPNS1%+zSrktKV9Z`P>6p*@BNgSJ#2En$JUJlHnU2xJT>j79useRlPR1oq=$QZ+=c^IiSm|zXH<EZAQ_K-P{JZ}>YZz^x|sp24Qb-Y0&9V%KaRK}lv!K1ltYPb~+&(Q@yrV0WZ!1@T5fp9(IXqtQRjvUk6IKRmV9E&3<#o%ws-3=Kq{qtIXd>Ou2aZyT#2#@EgRz^V&nTibtFGseLOpFZ7NCMO7T`)~@5`v}{+*8&NpcQg&!){^!{5NRb+N<nR)r;01cthZUltOE8BH>25YhCZC9=lTaBHYRiwk5nAf|CZB?TZgk;di0Ukf%Hf5zGMMWDBr$jJKECo%cASA&@zIP2BG<=z<#OJtJ~YVb6%8Rm|X$nK$Y`P^e+rlnU*9Z9jlU*hsV)Q+HMh0uDBx)MX2{>i7eYNFqF0=!HM0D?+l^NG^2)sjk6kyCeT2;Ea!1(y{LYVp0Vc$9RaE`L3{VB*9LX?lnL_44H^D2_5O8b1f6NUW$v%HX&qTNL(X(k`<9RQF)S=zV}(O`C!j6zraTHNL%K}w+o}x*Rpb0p)Sr`H==!n&d@=4FhU8VGlht%6tK3BpF9bR`TsN7&P&2P1ZBoTX+KL-P}(6{%4*tNhVB-c#Vb$6f2zd>Sl@44(qpMP1Hlt(6=z`jRiU8mlD-i^)4?w9IR#vSx#*V$vv`8}Adv~Uh5SDRiE9#q8Tyyt`u=ao+wmaoBC-wh+Iufw#BDzXxE_tpFA}u46pqI69hlLDkAWB5Xe%HaH)qF9C6jrbB@7jCBXNsm?gc4v`^%J3<7NGiMj$D~5b#Pn9VwuC`!ER*RWR!&#3QGl8FD5&$z<QfRm+VxGA|10g4EUYAgFWdJsNL)wTj|>9FGDIU}9PfMBb1e>9z<>=hho?JU!}9uS+z+=uTkc(WOWs+fkScr$n4PiVCTbenIRCDG#-vXMw#=hdwz%7-muP)Yn`p{k5B6+MM@eaWUO8f=V?REJJ~>=g`twiNB!TAx;%x#A(WJgJfzO;AZD4`C*D2i(K^<oT$&h0+!SEKu<`H3vQ^5-4Y!z*fw1LJwq42Ne~3{9QltR)rtEL2@|I=Xxv#KlD8>UmV{E2D+kY>f*mrjZbfxT0BI=U<}GGKVQ*?I4&s4^^k5H-&p2tZ<m_`ugKn@^zbE<iCIdiDi|fV_m1<>p69HhOe>})o^Xm95`{I1%P~b^(fW=v=tuL(O(Pv`P1|20Fw<2CW7H1om`PNn*@1AO3p!Q1yMBWe}pS`p{{pZ}}8y<9{1ZVeL(jKj=fs1Iq-HD^*)gWtL&f>(OT){k*q)qzf<)zR5MYiM(oZjuTb<D{%TcZfVY{iY%T412|s(n63H>g?BM<_gW%@>SZbrK9As&GkXUcdPwd?mbz2VV`BBxEx0is<HnKJKE`L43;KS`@<%x?|l|*FZ7Tun0(e;wPLC;9V>P&xWoTczwJbZ&>WcsttgwCV>tid3Dn$BrzleO2iF{rG+wKmaJn;4*NgubQGk|Vh~cN-K7eUr~(D;c;LtsUM8f%a}qr%xq5i$iw>rUOV^q!v}|CFGe(45`}ZOWXa#3+|J9R5Pg<%}sEe@!zp}=+MtqMSCLKf1!8H3yB0z@eTdzM+Qfq9L=ZUO3IaVNoh1<pYYGWk_EkNAnpK+@~Q}3|*`brUEF#j^7`XsG=+g9MlyGFe(An1TsP6~kVjTqWt-HtuiX$4|*>$!%2w%b{tK{vR1jfh&nS1$Blzn1rGr(1;B;xfw_&%s9EA}Xj|Ri6hL6!u;zUABIxu7C_rzmw#*c>vxP)G`gxR57C(58i7h%Dxo6bL7eL$O`p3u2681ie29pZ=2k`n*#(h?c({H`oogd!b&1Bs{i60aS*imBWGh=71`TC<g6b$qDM13o1vH`DEk2A3iIVp%rW(Fa8Z+UXxCZW2!sF>xsoanVsJSuQxs@SzHNoT*gQxMkf?v(JfVg`A_0^r5-xQk^q`N@*|mcE73g641G}|PE!CcDRDoXb72nc(Q1lcya@Hu(g#1Sa6$x#iWSj81>%OJe3RnPO4y?f|#TzPDMsJFlRK!u<uNpu{{`kUousVt)yEu(lKPce6f5HyWS-?cJv_2lvu(bz8)!K6dVT#m~7odU&{%AD$94GJ_UrY4V)uGB$LR$2`O{nMqfv~kB3`27iPyt~~QVL527)a6dN<em27=IM<I#uEH8LSZdS~aCKON@T<rz;`4AWXa<7)@Z+OijWUq-!Ny>m{C_Wiwwn!qHC(FSpkaXIYkckoa<m%Dj%;J{?{-PD+M~7V4cxH4{)Qvw_>D7Tlq$Pi}VUqv6Cc+qMSc=eQaVO;k|h>REs-K&=iy&2=H2RBgx6WIUMN?689av#Tl_#iCH;0H3x<A@2>_a;tKQaTCI}YaN2WgYD24lE79Agev3)<7*!tLeMt&IWn{+I@DHQsCiF%)7n7s-k<7PCw~QznzD4iYo+%9%ZIc?9dNY4A3ts4&5cT^Z4DQac~Ti>XdX&wy{2h6OmIsC*9CwTh%fg@wEn{kt+_2kOIem!o6sJhltWvl;2??om<=te+)qN9*QRQrJ^!vlTgT@tWf@<5Pn6?j-%&Zh=lg1Qh3GAm;s`4q-@rh`!EE$@-IBli&UZ1@LMq4A3HS^qh+&jT$^+d|1rx=oe0pjhrr0(9gw1{%`o4!&D=j5wsG}w5s3~aulKd4DM^RFeSc~RQ!lECp2K|$p@M%sgbfuo<jr<&2b~|rXx}N{dw_q4E>(6q~JLdkx+k@JOV(Hz2TA(lo<Fw!7BgZ<kWi}tXwC#zqs{(+NKLNKKq-IV#Iy(9mL!d*NPEo0WyTXxc;nYX2eq%O{MJm+=Z@r}+*^4nP&7p&6qL$45($BuZapH;Igv-=EeYunhB2GUXG$0tDNaB#;WLZew(4H;NNZY%^o<u@Xc?BE$<?~L+l1v8-b=AckL0>q*U9ymYLfZ$i%?gZ$uA%n1l41dZ&EyHaekMLr1$}H@FvDpLC+-HZtVQFi_b<&;`y@8SD>`;~wJ<9hZo8Ya&wXbV&-N@`ie5B><d3Df=j#{iE%y2ak<*$wiV5I|>BqM!u{ML+ucOx!#MtL($l?mu(d4fwd6Q7|y~<_wWj7m9jKvzwUH^_cO^RMpP!Hxs$n$jcU`=|NBl8m*JY^n}UfVWqUsyQX75R==)%4G_i{Nkim4N(lpG(=@h4Co1=PDWQ#+oQzaXr>Em%okeTZ^z&>gRIwVubfnTYai1*{w<_g>s`vUji*R%Gu4Q^53eU-M4yo-6>u*G!U?{M!y?(X~`hMqPi-hDnGE$ND7jvLhP~ES6m}mkfx7|Y8Hks&;g}*9s8_$;E4DOk9V-PA792X0`pd77m+XaNGJ`RC6fLF{ujLvx>;@U(s}l4o>}n<v!x@aZthb;M!)qs<*8Z?@iRfD${8ka>w?(oUOluNnug=@5yvHo63w7BECIvk+HzznLX)tCHqAn?G@dClg7rO$W=MBX7OJn;3zl;J@XLQ03@d<D_O6d<b_OH3fS)bx9!D^&to1yJzHbi#WrhG8$cgZ!B^*QkEY^;$J7_W0QYFK5@LRqZX)C9#hJfdSd~T9)fXitUY{j9C3VP5b(z}nZAocmY$S9P9MxL)#C2P*4Xj!1?1p7&+_qluwlY=l``Eh#0=Xy^oC8uCZ7K;d(<oiD8PM_vnNr;DOAFLDu0(@eqfxe7EXSAR$sjh&``;!`cDioW}AoLUz>g*9<nM!2!=0XEU@aQ`PL$N%VZ_aRSNri}gP1bOrzbrUf3fnIrvjmq-`q_O1!<kmP!*`rF4`bEQn<F;<v87zzG!&1>G|(wWC|)<`eQx?ouTeWd9{bLS=B8F+DiVkj;pkc>aQ#^PI8!M4RC##HTW|d*g!~|Y3nna^r*JQ&Q%mzMlENDP|6z%!4i|KL8!gXqxsHgS`i$(`UQR^4LbJA`abzQCuZ>UG1eh*Ct^^qBFzI`|+o41%CjOk;yTpA0=Kjn+4pMp~$(4aUx!6aSLMTLAv5tBHtv}_P|6R^rt09E^ty}b`k`6?r+P?NKB~M18^1(vE5GrL{1^J;n1CZw2DBMVr!;5`^2TYr&G>urof<sv)cd9jknrvQ9C{UxJzsU~@KI4*$3tF@%f|dk$>M$e<!DS&tt8D-ng93uDY%w2msT>+$9Cbl)`M<7X|J&C+h`FaEm2nEGfl50Ot$4is6t6m?mL)-47WwC`6E5RQw59g)k2|j9&f>?F^lgYObSqclH@Tz9oS)NGKG0_8(a?{223g8){<Bv5*fEG#`b?O2nOt_T@%05+LEPIa`B6zK=e3hf7#e6F>zy#M!Y_dm0H6j`qHC5D5>4+;KR)a_EPk?rY{z=|{NQivlT66x_guMN#d3*n%xmlz_HXiSD1%egPHjX_eYr66p~tKqbidu1!sP?E&7yfj8HN5M>0H|@<!!WIRSo?uT>*AdS_~cZR_x7kEGR?QN)Fvd3`J#JODRY(;0a~D*y-2&9Ffs<p7saS;at?Eh=K)$nh`b#t_Z12-$1xB)BA?V+e%P`MY>{L@L0L2@I@n_#Q{Cy+AMY2qvWNIwOpn;lMItf^GaN0cD(|T7#NA}`92k;W#T=7-U98hEF(Td-x2~R?`GtHI(=Wq3U~7T7)<6AiTX)6U3cs6fWmt~v$HNesO0RV8|}bOj2cnV4!`99AkMcw)&)bpv*AV43|<u0)}I}<Hqn6rR#bZPy#Dj=<}wW}nh!d!cKDc@B@Sqn2aSQPWY!deEI+eVk{!J`XVhTp2^Ina+bXfxD`~v6Q98biOh}kqr9tX66##U&xAl^*$*T>+OcH0Wd1EU2<7OLGdPD1I!G_{eiR*vTxT#$LRTa=F+(vG2w9+80Z9QxX^PEm+6JAywa4G{#WkIX{p_-W^Ohh{AnL<CoL!4yz5wHF*Qt>VO*Nr?SxZnIPfoik8R`L?`>>+Us?y8J8Z`tRyf1{q86;Zl#VSs1|Wag8f@<V|uU{g<sgYM>~hvn1OAzP$AQu2@pYv;PuPf&q(Q;-hl?)bAx(ZT-yJ;q|4IdTW3u3QH^p$`41_<v=STRuqUXYE?d@oOR#FYw0p{ok(Fbp8WqSjrwFL<VV_goT%L+|zEno0*xOrKE$2^RA{RQLE82#xwSBvo4@yo#gREUwSA%hlS)|nUmEZ0Nx0NC(h)wlbc`@E(iZjU~qooIv@U=5qf$61HNwh`{O)5t9!)jIgF>k0C`2^aOs$o7-YqHDos)j+63|m%qA8P(Me7fRw`l-IvSZdw-*gli7S=XD@l|1Us*A^X!PP<`LM8wJBZH^E;eEfCT0o}P4dJdnlpT)ZVeKlra75#hE@htZOFBTkX^A2>f7dkR|`Xve330zmQm!{#4g5E<mF-zVrxsuH4)#-tOHdn5#!RN3I!L&vY`8c-fyd}`0(qF2o}8_m9Ufyt7BBbbORkJBs;D+(UeJS?bMS?0R=#cEkds&YX244Xdkv^Uc<i$MNFP+hl5ky9yJIBXUyWG55=nqRIPt50ESFqiF%%oQ2PO^xUmIIAONmXhPRg-P$2m|4}}uFUN=H#2_+8jm88#e7_n9b>4@LSjKGV=NT}JX8^k=!5*K@B--Xh%L+WtJ*vOcS_gar)V(bc0mO;zCLo;Fgshwi2!the1=^$sMUpg126D<*e;{Z(AQ+55bBs|O;$tcuu+yjVyp#G8fb?DmT(}=rh2djO*vm@LHGTS-@YFLaM)MQULw>Yq*%{kiEhnrF9)cQDA*1~4xjsFc8)NDD$kZ_?ZpXM;Enx_+v={8WRo3N7OR7K*uf-MfG8s}BiLzxAEo`UDl*1~&yfhIH?gs{ya-?H-aO)?@D#okB(45)bZ1?SR6u^&9*S#mf}RQKm0NGZ@Qij1u3u{U~lW@L$ZUT2e%W!6S(?fzf~S<3}krFt^BRJ2~E0TM?P5VZ05PYp_oJG5~d0tUVAH-;%>Fa|XAX3swiKJtXbl<|8!>XlRzgNVxf#f5Et)fi9&2}DaFe_(<<Bt?h2*^U;cj%_S-CK>)bSVQE#M27$tsnwD_AoG?HrWr8{M<(ym1_XWnP<nh#dH@|SHwIZ<CL5kSnmIs5w4mpAOEdzE-<bU)I64k4Asc!A!XvXBSJiRU`pX^Px!MTR!^VLAU(jGESga?sEIW4v4NDSM{3fF*45~4TgQ<kPD0kiSp0THv3#|2e=9XuEy(cjNGWrM5rSO&9N+VLzWXG-4MPM*p%Xyw~C47*z7Qf0g=0hkmPuErLPP6i=3N-ANJn}osBMLD)%nn8vDMHG^WJIl1QHQ9LZBX28hYx42;6oI8&IGO>-B!}Po(=%g&l^TSfgInM6iWv;?;o1DpbJaXK6j@OeEkK_MmMzf!z<o~R8NW$j{k|~mwDW`(Z27$W{k=U14K6pB?M{G*L`FeUySu16p~bM9I~6)#uh=lJ7BmYb^F4(iyNRp1_h9UFJMpYh_)5jkab$;HmD9cViOd!IWO;_!nXAtuxdiMqGz>_Eg>a3$GG_HEV!W{8s;=y4~&X=dtf`%VmJbxLNcE=itS@#9mcR4SjyQ(KqDt!TQ*k~#@Z7Ws^>GWZModhS1TzvF6Qxd+G?Q;&LUB;J-@U&kqL!wXbZjQB@%%SRFTJS1C&?lF*%&@!~dJwfalSE_NvHG50tVI{R{<(4+Ze`2b-uaPgBQ3ZJJ(Gb}{W5Er@KoDs@nCK84<876ZaEpLc2J3)29!I0TFocc()Uls$xrB4}sm=%F~p6|w$J2$&&GXBKZ!r@+vN@YU8L9?7Qqo>H&;{AvPaN+--?p5sAGi|X}1R^4Go0YI{-?{?%$kZRyyq9qctOMR%zOk6#Axj|R2BG-G5D*MjE9g80@K#@v>&n8P2?ON1t6YMcj!iTkrOnP~|Q>XMY&RUmC_(=jj=AksP_N*<Pe8!oBC#0R`oN^=Pk1QL`qWgf;g_kG?a0O!mV(5u}C$agfktI8-;1|kpFp;#Q9#NVw3wk{o-~hn~aG3xTNa+AhLoEwKP08#x=L=8zz*+e2zf6DUPnxv1J6K3IW1s{N9!5TTL_|s@7Xd_4D><~;M@4yNG92!KF00*~o`p+J?%|Qfgi(;$U4*@EHuwn)7}=;_a(&&b-W=$=LjtiD`%oStNG}J?DJ7B6pQ_pIQb%7_(Jw(X_%{mGJeoe*MADMT4J5`@&7F;4?9p4t@NXt}?J2y%J8kFp2N}O>1(NVX&vH>tTeFY)gEcI*8qe-4;DrsS*j`Uev6NAHMW1qqBk&^<&NnEy*F)&3&%8P2vDZeW?e9HJ7Aj;6ZVQX6`|3H+QKs{z9y;8kcfogNB6~;X86~OmumD>H4hIJkC4iW9u*UKuQea+U+^Z=F8^&h}V=N2f>}<aYspegnBDb6+c6&zPc_9<3j2hae{^?ZEOM53mC5v~B8rSo2NM+5V9@r}4UXk%NW{#ldEsAcZzb3tt7CD29;>N1fcFvSfaVs7yX8&P_#w8maW}SXHrJR~lS&9Oq8HdK<YYU*X8l%A0hzRjU@S^};K$Zxk4^y~dS%2MA3f#f^evZkXbkc+hIO7?KOGY5!&8teNC<s#eN61+6tJN(t%{__1-qoEtR<_SEIl8CNhv5hhS!{x3G0U_#f!q#XF9LGHDaE1KcLE&JW^AKA6m-{x{{`jIqB$3<0-`<}&|6QIG8Y7bh+SQ_N(f^`UtX(qN=Lwb&#QWhr;s4Ip!()Jr-M7BCG_@<=)Uz$c%0SH;f6MR<&?J3$iakq>UMo0C6p=ys%x>;A};1jm#wCao`1aVo=i?tfmF?Jpog9?l`O=RCz2d1vYv37U;)ZhhIj%IW={y342UTO*(moT=(J<7T|<F_QZ+|k0m`-CIRl4}iWAK+8e>$SG^dcq9QTwtV<*H=I5DAkgRXA$W77x3G}RM&7MgpeLk*0nNrf}C8?fBE+V{1c7;Xut+k*bRa`hIEqF}*f!FpgFk=HBN$s7EO%pA2PL)FC)a7Y+g^wKy=5U@BrmG{6gAwOcUUmY7ED5%90UD*i4pc(OFFy3N;Vl6x<@I;xpRoYdFc^FTPxf1^=J{3|=D9vsaS+nC!M+}gV+}R(W=vO(*uIJ<z&d>}*>x=6fSfT@J;*9b914=q5^jJbJHUp1C$GSXGXaAh~dQ5=T#=yncD_<_Tb@7Bn^%qmt@dPlXKQ|}ipg$nvXFd+CsbKCC+#CwFQ%7J!Iu9%a3I~Q*$6T)wDA2kH6rv*Y3<`c#;2M>$(MUK##Urf0sPSpD^|{y*C^)b72}(jnT<Sm<YW$-1nG*&I>caKtE974Slq`8~Wt<el5FK5arP)?{hTqcBiafOJt)ypw1SK(k>%`~&@=bXm*E4Ww48ld1nBI-#Wh^?JCj)%cCgVd$*SF!p_9Ak^h0zLDDB)q6VRq_UZJg52Z=+#UjRA$?Cvvn<L#i+na!{tDV7g-wF<CW5{o8vhg1dysJhC5UO>WW*kU?lj2-t6BnK_Ty@hn${ZdJr0D7+0{kp`{AmleE%-rK@a@^BPATWA7ZaS4^}sAHwq_zcx0ii>|!<b~@L$$dA=DLAdbN#x9tXkWSVO3guxycwZ0cekOumUp?qI<Ww;nuw$1NOSg-PCfO9e1KI<ND0|&un1)gbIMORM9HZFh>Q>xrGxE{SSblcbdDw~COJHn+}J1vkLJd){S>>GJDd|}K7``ZyAYM=hb)ex>EuKNsMCl*q&;IYnwrKhU*lSOMbJp{fn2z#_Jy%5u%(v_qu9yu5)SMpvfy8`g+7fD1#MNXCH|e6APL?=7&p9?*g_5msM0nm0GXs5_U!7l*MYe0r4rd|v$i)Qjl8y)6f=A!;x_&33`$iTWVW*4lU0vhKefE64CdBRxF^@ZO{t4p|J(@1%+a`X>Zbrx-FEXw;`{?}Kn$;`r8UnWrG*XsrVvNpOO!#m0xy@2D!r|dOd^Q(VWJRoHd=N>(zLBI6}yn?W|44_*(q3yLC-Jc*?<!^XtLkVy%`W40XP>>fUt2|0@V}r)eYcu`7$pIx{U=_iAD3s$>u;%h94C}W{!spHwwQLnVy{C6FvrN;wJv-#EtPgSFt7=_d2L<*gai<L8J{E8AlDB1LBchyr7g3rrgLSMEfjf0a=p$-^TTe1NsgE)(p+bTL7G-Z+^p_bz4|#8_~yH;6R?)6p~7<5<<NCF{;t4VSNtmjAb#K2DdwAMM<;?dPKI@E`qhaA;`dz0-T#B@is^RqJjr~7Z+g`J1KV@KJ-@cmLei7djzo7X-8bcT+Dz-zVh)YWPjkpFw;HUTP)=~Oe=){tpoY{WB-=suFzDcK`HVbKDUEE!>$M=Cl#TsG?uxy5{JEa&^<_pk`Xc<o=^9lff<bvj?|Q84RZdahrV9l49Ur69Sw?#Ff?VArog1xf?V{q1{Jqq7hV9wES90<S5+(h*>-95jv<7}uRY(d!n1x$Mnv^_O1vWkN+IUaJVyWbGNzXWjf))#TVk^|{U*3o#eXQMEZM(<AoI@c&|d--eX7eFC9Ci)K~DI}v-g9VT$2{(LeJaFlRRh{olvAeuu4vWtKfZU{uS8|fJ-t#W}JXwLW$ZmKy*l{tT_uT(n2@L?{{TJGt5&P*&LY^ka^IdwjgSq`&dj?S4H4o+8teK^6dRgM7%TyP1Zoc2?VVkFDg&|tz{qjJ<phtb+tIic5s^gAfs&VV5LxD*_~2G%#WbzfRv>ME7LesnN(F$$yVFy$qlX(7xbf8*~XMS^Ni}wRbaN49?K-@z_ER|9j`+N5VYF~>QO4EzVrjLSP&wPo-%e;uMGc9w0jUC1qBe9d|QuAYD5?WbQ%z(70-d9q(FJY)}Q!e*4PU|2Bf?*)*rU5&MOgaa^FCegGTNEYnRZ@q71RZJ>uq#PX^5Y|AbKQ-B@iLb3@6?>j8maxaT+Lkxl(3QZ|w<#on<1{WR9RQ10i{HM*1ANSW#-v_Ro67!O8Vec3C_z_6dtyM^;`E0}3krv9SY2L7G&AnCzp%E(@GAD(I&{IlKZ&6FGlF>1S-4+9Alx<%MA#$(GaGpHwCZiupSq`tDM*evmqm$UK~eiw7HvTfRy%&gYfvbgVBe$=ipo0U?9U*={)CA7S0{6qFQgVvKUEfr0~_})lY!@aQes#!~g63pkejTUK`b9^1u#)uoNrZ!K~xWb#P2#3>;Epd8+$7C7A=s4`JP2$_ab?b!@SRbtke~E{a;mSv3ZoAyYhYq(`VHY?mS#N}o*709-KyZjUstA!l6QW#MNXSU0$%aWN>pwX2e1?>!7}!dNmJ6SKDMGipSI5s0r~is?y4oIw#mm*e3F-U)7l8UsMDEu*IyUx*I#$`N0oHey`fDIRug@@uVb`_3y7>(S2W6J1?^I15ZpmO8PtgDuZK;7?pF!jZIG&gX`zFAo1j%Pb3KQu8nJI@_CyDaa<{TWBczDveJX}rhiv*FLnWlA2UaL>fKOIl`1z;D0iZOgcw>YMC-6;u&47JsxKP$9&hl--T$}`CTgic;SWL^3VtN&iYs&<+SxU?Ks1d1$XYJ6T+ctUq#VM<U%OVZm}Tjw^3%sIfps34gvMjT)(=q3K;gVSd;2rb}=_*N)heu0xVqYOwhK>G)9H=|AV04;p79ckHoD{(m7yfRluYbuyhDibqv#<-D?TJJET{{v&NH!vn}*;MT{!EOG^CA`>P;0QiMj-^&nbRf{;1|VOev%OHKPZ-jBCOF=_9yKy^oW<Q>%5~WfvbDc1JuzfKM|DLf%=pY{)0h?ivWfu9;QVq6DeWe_y#8Eo`4rLbBZW#Kx8nF$j3MglA9)l<V>Dba#0{w^YIkEC#97_xi038jZTpScTc6Fe+-@TpT8cBW0xdH+NG_gqX&%Guwuj6|sM6<8L44k%*>9HYcS*#xkeezt4_1aMaWeM}y$JkPFdyK;6YWY6>#M)q)w_Yjl!{YGe>&+&H9R{_3|&#fK6wtd%oEY+Jz0!kDLPJYKgNKan#E5~|APDT>OJdYlz@L>Y6h*Lc|5v$OpS);S}TSS2WxV+DNNJr14M=QG-6BS)?^B|L(k8!P%BpfRf%Xt;FY->2Ly6JvPXkhpkzO&9IC^h9CL#Y8tPxygp?UV6l3jAfVXxw9}q%NYC3JOZ<RD-PHPJP2Iq!$+(QnOcR7>52;-VkKauj^%Wz+_!@B?kpd;3Hi3m~Q&`Xr6j1x-vff|g0<Uva_^*Ae8ND22=60--NfN5*4aTiPUq(R0!q=t|j$>djv|AKdu%Ms1!g1H%V%i8;KVUec$H1}aF=x*N%(dsRI>}-EOARycpWDC#@%|2TRMT<~@I7MZDWpxgSFIg>UzY0o~i+Lv3k{i7)X~}8(2!S6=d@=U{yApGZ;fVITzn3hh1TMqylyIDrLnRzVbke(wfo!1?o#~alS)n#^MA4hzhr|1Ovt%8n%4FJ~pcp-Y@_ATBgLB0du?t|mVLcP##+J_@imktPs-A_Hx@l~hj@MAIzx2jEQ3}or-MEFMwD;*X=7}1iVu<LAd)>;Q8|W)@Y}MWAQVf`ex37i4q}OOC^>!7l8v-#x+V5_)Cd2CVJJ`fkc<+8c<ec$?t3>E)QF5<Lu}pEcz(06G0c<}ju!hA81YrO|k?A2wY_EoXla)Dkej<HEHFSPRd&J)Hj@;~kp2ctdF7#qumMPTN{^)%j2>oi0!an27hrRn5-FFPR)XHX`XUa8Tjz?Ddmc|o$@ZLoqsvKzU$5=U1PeHp}8;ga(F3eGr<IAc3*X@EC-g`j-12JV-b+hJQwj1u>3Iv7mkZv#t<SJL;hrM10ogToPj?W)6!h_5d*<8<JO7I=)_8R0Z`9Wg@-_u(hB3hGJn^6jVXMNce;t2swQICYm5_g+%^v7)_CKynqL4JCW+(_p_D|zGp(Fs5I8S1An78oS5bBWu9mrX~1Tz8#!SG^ZN@$YS);9SrfpfM)~OC`r0NhKXcNcqozs`T{LfAh!MmTZUY9&|{m^)*68NuQUj`k-<sb>D|;cn|#<O>6Eff<ITmD;OnfLCCkw4|CNFj!!4EH)MKhpWp1ta!~|bXBM->hSBWKEdC|1GCj$sxO+q<ms|xm%-v%Ar7XzOQRmx4L{mWR2O!T%(T;&K;`^kM>iQRS!FpJwZ=&o1CTDdyC~c%hkOb2XHIs*3eCqj}=14nItJ9BoX?qVYmt9_l8vp2^162pA-xaR%R0{l(UKm^6dLcX&YDf4Rho4Zx?McGjnmGTC6jt$u6n`$S2|kO#a@$gjrs=}M^sc>7<R0$FPXv2N2bxnLq#L#k?1izHBD%if$l<VPt~B_7N-+nwlHWz-!$+pxfHGpk3C2Edi;yla``!?TkjjWmIVl=wyOpfPvAV))v=n$~tlXDUi9y7ATBJ!4fgKx&60SV*8@Bg)c?3Z3Ce+p~!6!KIeoX{c>hcfDaesrh6h(OUNG+Vbh;6d3Z+7{@ov%@W(GQT}316fcRAXzTL99f$<P*nF6vz-_MgCAHxNNwb(`9tm9BpP2?-)`n{XHHJY=Ry%Z24%xQYUCBkzd_5vkq)hbLyy9b00oT!yi|Fx%+(?_;oWiSr&Bi$*E1Q3Jk)dAVTlY<Nv3r&}(IW2~@zia%#}nfq0z2YZ~Y1P1L3I6xUN@YF{db`mwz#OTU{??N!w?b>A6}3zOuwxak2B!4UW|sIwu|nW+qytO5T{QKGT`j}6ybH=>UnD1%BeXUZPFZYU4$6uesSuv=rqUvB$#R0n6?dNS)^4j~&DY2rmCh@v|Ju=AIaxsg>jB4#NtWq)~d;ffjxu1hOh7WJtT+AX?OxG!$jq)jk1CU!q*G|sdPIrRptz|SkU($-A=c;}4{t~y4y7;WyJN-ja}sbC~JOIL0*wb~}=_Z4`F8mh7LvR|F%W%EUZ6B(TbZGLIg>YT(9DNxy$paGU*!K^EzvvQil1aZ^DKF8n}Y^+xL)+BvkE<_}iG@?c)khN^Q?%JkRCo<V15PDW)b=pFfD5>BN>un~6(*~y|0Q<~!a}Wx;ZgS3@HXH{H#~b?RJLZMC8i&D@Klz$r@lyWR*ze+pugnyhMo%8pMMx$)nUGK^hXvv?$Z`ky@gUmFVfv5qjP4qa2R%W>on=j(*So6a+(cNsj|aF(1n0MJ>?i%2<(%wXkUh`IQgYH=v&|UbN>Zi5CC6=8o+X!*7X;e3&RifP(js_K&KeC+B@Z>|9F=Gw1qmW|;hp2Sv__e!Sy+g84Yt>IH73Iar(!r@(lPEUwc^s<Rxf5Tue74B_(q_R#a<2L^9HmFD`4Y5jCp&-dv|#)1*U1>ye$uv?cBKzMhZEGU<D=``LBi3lpn5WfhkuN=oXm}!X)9-#BV)>UHYs9wFbeI-DrIE?-kZH`GdgBoDI~JMb<*Ya%Lo;_^qiDeAa42z<Y#iL%+!6^^(warvklUpt64*0ZmmX&}Ngs#sRcF5?&Q>cZylir?YGyZ@3>yK8MkX5sbBE3JqSVtD5rNsIwn)Bpm11Pvyd9bJf(kq;al>;i+&(uAVb1x$*GH0sJ1aCibkqsG_;ru?I97HF%5xBqAJ4M6I+p)HVn9xpLbC!Q%QYSvLGj5Lz^6s)Q`T9~QFRSXt6QW{}{6*@?#$ghBByVsHCuhs8}5x`=*zhk~&aZe<AOpFRW6VmlDylp5IZ?TMWJ+0<R)H9@&m{VL{U$xOYE{UwTf%(qO&7wLT!Y^fR&ot|3ioBn{CuW4)oimF`?Q=f~#<8W$V5o2$yC8oY&^)6y)>bH{^2Jx?z@2-X~Ygd-nYBdhUcj9#x8`Cg`)md)|m|=^Z9v+oO{<6g68{wA7!LP`Hi;M<|WqC><0)TPU=^hTot^Rz6&s7v;cJozHhz&%o5xTF<4+{H5L_Wo&8?N##lH(BOx<QkQY~P-wg^Q~&HzYA}JU3UAh)4-=YWq|7YNk-413A#BnCdtOgH!Yx3IiwcmM3c=Pe7;USWxL(sneN=eX*rBZI`iE+(ute3T5LrHEq~6L6}KvBKKcXCd@CX6Xau60Pdj?lXte)5qOl*nCLgMe)qtq6jL{&=m1+%3<DS9_2_n4OXusm`YZ}XDz^6zDG;ofWOIK4<R^%rFch+@4pr5**;Q5=h4_u78UWXb<<$<0U(uv?>U)P=DDPCD6EqHtih$PN{D}Kk_1-uvG}x-WEtCXj;fP#cfWdf0O1+LXpZZQBpAXT-lQ&znsrY@Ta_&Hb4f3@q7$R#g2VP`vSwI>pd0)6)oAAdgTSt*DD)0T=@<SPNLCS&5hxS|$5e~PMpI17>Ga~$LHNy#!XDqwjpzuhN$h%^uB9Yl;n3yNb7L#{3qQ{^5VQ$2bRkDB50Hi=fmynKswivgA#bxgk*8#P!N67^rEuPL14z9H30A)N-DoFhX{piJsHk*+=7l*Y97<(E<93GzBBA`nHxcHU*o5h<ou+DkUW(!kL2ck`|$TM|d%#0TCoq;i<fWoEfwosXpVc+HfI9De`2`rRKLw49NN<fAI?Utw{N>n6H@QZT$zef#NLND~Ogr~!Mv>--@rr1T+YRwRcAa3LI0+E-b3)mN%eQ<`*XtIH%i|%=wya%7x5W#fN!{b<qCnR`8w#0i63e1#S`iuwNJHXq|?LzIprNDoq2LJ*$-0rDGmVq<IYKV^Q2hTw!CEfn(JvNMk5Yvl)1AP%fyd}~avUQCgd<B376TPd$1D#Md<w3mF5!LXX{3ZA}xw-G0)oOM|g%WPH!?G2KWpjBa4-qiYPec`t=alrh>HFOtVG=pu#sC#xoFwaa^;?3;Ui?2f=O;Ga6|f^lcp<(DG~_-kG{0wHSvpK$VVB*&Uz$RSSrTfa>m&#>kW!n>NPS(JLU=b9(T_ITmrI*kWU-0f0|#c{tibPXxW5Z+2a{{6N4#Uz;k}m9*AYe{m?Yxtn>Xa5f!BqYc-_G)xQhb_sJ4{#cK)leu^>VVLViFQt26cD6nR{rWOIqyOPXr7%hUgSJz!iX#8txqgyl#WqIVQ{`j(&~R($?{2j}mm0x}QAx+}R+6~<!Fe*F34(nX4uJK2M_eC6_&#D`wK5489%cUomn0ni{EYmDz>zV<ghF88-l3TW_$u6~N}XLOf%FTi!E;9BM5n9UzV;~FLCkP&GQ(}QLJg@(F4#JqflLT8TuG&B9ft167s>+Rbkb>HLuZsBM%=9&4>7SlBv)~Pb>k&PA_XIMP$tm#TiA=>77fhvdDcf|o7uJE}vGg=txa@J{uf{ASHd7&=dwX<NSe#V)zKm&<BTA%6bMV>E=5WBwI80tP08I-mII%?7$lkp4Hbk#FBD+0Y<wAg-|R8Xj0JyBTn7}+ENFgsFSUd8uMw|@UZ_lLX1%QU&axGur4?scB~c|$}L|4zY$vgZ(6@jh7R#4$1(0384q74p9JLfQfbP=H#v!H{9Hs0T;T_ZIYwlPw{G&Hg<<D@uoKxm#_!oBF|PBnr4GZ!^zHBoDj0)%%W9=Ns3q4aX7~m|K9WTDj~IP9WOHij}-crXaPd(m})<*{cG7jt~q4Vm;i{E?M}@sZ`I+bLcVa>%pZ<Rhh5;91DZ6LuE{B=wa9Pyx(;&1*)9yRU7RFhb|gUs5QoRxg;#`_BS9UnvzsfX5sIL+6@P7rAQ^prx)|_=0x{gYqyd-o7}V=g!2<^x)_78Um``@9J`VIe|18lZ{2GYyk;RRAg@iHz<jMVA^s3G9x=V3)^m*?MChF=Jb#*v0#uGdm;5M@`MAI;f;xB=pqVHW5NWPYFauv!*GS$aV}@KVb}^j8g(o|aW$%#5I3dfGP%#+Pv9yW1m}aGX^qdJO6RO1~QwavykQ2uWK@CrMgDm=Qu^TlxGahX*E&FHD?j9>uJ2eL5GsKQ265MjxOULE!1@dJK<Z`sNlp^|6>s33mtL+eWAey-k;Kzob%x58zbLiTSpbZ!ez)~v7BrG!pQd*&nXY*zX$L?amB_UP?8xfGqj5^btvgisSnweSQ<-cXM5s+B*h3OZavHFZi#m9sIT_ThU18DWk#0>%=#g|RWE<cV{X)U~8cjnFH-1_X|xhK(2m{b=uW<zbvm?KhvEB>^mVgMwXeX6zD^>x@B5TiPiV#?)XpOPd(#sy3?D-tOC<OxwU^URxoJ^I|+)7V9Eg3A*xrZ_$%(JU0l6_sTx@2Zp4caOa6n=HUMaw!|ho3Pdz5@p!YH@=wZ$uqLaRo^J<Dy3*7P$ma23p-w>iwf|UdN+me!6HlEBK7uWmGbQHJmkmy@TD6Sa~kkK4sDhohb-Y6!XWv_7Wbt1N=7}20t()V3@q;Q(v8}1F@7IBSr{^4#l|SGRbBy#G|3bYV$Hgtu@$gh{HCQqWc-4Sf2K6bnQ*A$hlMZ!;|BPHSxeJP&G5Hjv%~VXxs^&_s}lk(4jDx09PrkZW}_mhU}hwct3lYP0k#e7_~}7NvG|BXK`4Uaktdu&Y>9%;Feg`FZJFY`uq!jo1#71VFFdX}W)Pz;S6Iflq!YT!Am5AVB(?J*3dD)E3xY{;cl!qXV5u~z+~%+faHX}q@SGhiWNE`|V(@LD1rs^&9r`R6R2APwsppcr5H&>7n4rF66rzUMxTJ0^{qPR?<YPDd?d$&>Tz}DWBsJvH4L18xG=_~MX~=2^^WI-hTX4&Y$C-H375ax^G*sEbspaa<;=yG<DT-be#NZK4Eq|>7<#V6?JtS8|Z8Zqho`g`zEBQw{LiKgYAsb0!z(_O<?fn#X#ZbfwyZYe-8d%_4I}gw?G8+z%s7MkWEwaBU^;Lb+hb%S#%Ph$}TYI#x;9Wo*ebuAVeW;DmvG}7?F|KrbzFv{i$OBjT#@!sRr=hH_&ELuV!`R>u*&*HQ$lUOuGtx>0;lQ`Tjpzv|((7OpJFe}?ZG-RGI$==PsJ~nseE(TXu-^v2M(G9^ZM-y$m`DyiSOn+sj5}7Rek<g<5Hrt6lI!R}F~4IB8^nk0$jZJp&ANX+jFb$bY#Y=b?nzi)f*o#uBM$qBsE7APTOOxx-yB_qTjK3mf?=$^9XGlBc~+R&8OB+Lax4}W@xssD{+#6{4hR8CLO3Z<t$i<O9H4!Al34-73#7wnvtvQ&g5!dMd>~1JRz+i3;0-bX90`f?wcAQ+)j^=h)PQj6a<StqxTBd>E0+=-B^ICAtZ0EEa%vAWy0VA<U`Asnu34~L{<*Iw$Hz0%(b5T!xNqA;#cM$1%*o5JtsUGQy{?(1t%2I4rRFdUOv-J6nY6_5kprVBAUZDg*T=s;%^tp*+hDw4)8xJCi3;nE6o4IwVHO?nA=Pw>fsY+pyJ>^8T-5e*bT>+dt!1W?JbNPzr`zWXPgc9fnBV|nkNJcUaOx-yNFzg3;XKp0$pwjF$(Ok_fSJ|B=cA0nIiX<J8y7tp1R>)U1EfC=2B7mtL-^#r>$JT5#P%WvY!T86dLB1G=pfo5?UH5b<W=4oQpS}?FLP?acNFX@&&&0bFQ+G$)PMEjV0T{7y+CF99_4-5H{#oA!cqz{S9xxMfo1?}E>XjZ;H2Yd&8vVVXRBX|9PQIdc={&^1AXTKZylv(<pvE~=FGuG*ri>iQAeTaf2teh9!`tgOaYJcGY9jarWb{&4mizXp?ZWO(S`qF$h1$rAl4zx^sqvsy#1<e`I4vscECq9&O@t_hX{|hkmu_u*!r4{PPvBo=CAZ?d_ve>;cf_1DzHlcF6TbiqddxkAVQrwL32ZR9fJdBo3+eic}ng+VOKK89>UNbb!zAvS$HH=n-M`Du1h*Urd(PN&)%Y1YZ`e@$GZ#@%fOxQUH#;hqOI}Dc=t?=kn>ga(dq_|k<sK&x#}qOEB#>f!W}hn20=t_c8jK_Ie$ErxRumT3_fWKv1d{}Uj1&32{vy(M+Vqt84W_hyZK{nq<tQ>)RU%~0#NRmw}v;uKG^Uhw09!a(;ZoguoVdqd$3rx(gYhysgjo@LI1))eB@;Q{%h?$71zx<XE{(0fvc9B+$@SmDCi?T)ugHmM@@G7RNmDLF>BK8dP(qK4^X?4i<5X)FEzTS(vAwdI1M96laPL|vlg|$EO=7U;y|@(au|I4zO-KRHgXiO7;6A`lSvRqBF4;#)0d}NIjd$g{GX>Rtw3pT(YuvH3FF!c?WV+1xt;iUm0N5qM#xgP&P*<Wo{q~$6I%~kNSbU=sSE<sN^_=Dj7Yov+bvI9i+^*8Fj%g(LdkY_RpY)Gi_CLfCfo4n0Vg!Qt!O;F=?ep02)nAoTB-zdn>3nuPz}j8-jpe0+p1bN;P=VVPKW$GrI8Iz*l#>ln)afMU9-gd<^h60u@2!m3l1XU6@o`guT!#T-51YZo7`6Rc72MHo^@&QBM+i^Ek`t+NtX@NvP4|Oi<jJ$8N$KT{O9?XP;(MHLegrsq5rS>M9J~xd;j?HaaLg)-(z;HX~ZP~H-^McL7;opo4EN<1ogUuFrK8Pz)xEBK@jjug>@VWZ8^EYM!rZPAgWi(+r>|>2v>$n;ySXr*$SzE3=)EAuGaZp%Fq?pw~~Osu&um+MiQ!gz(Gv+iKz!zd0q2fyoXU&F#=sa$GNTI#$gHFSe7!YuzckyneK{@*vbs)fw)o$qXC5aVcvSu%8+M__SKLB=Rw@E%}?Z6UV{G4qYL1&zej@1zO}12J7(%9c7o=bU`IQ|7z&|+`hkK&l~&Z6QCdsgE(R?S7N5fta;XTDLP-%C17W+MmJxiR1+=C&xKl*-D`}eKkx{L)5x#m>BxZ=j2XwVjNUH#DkPl`3C7PWE9pj$N=mD{c!2G4MMkzXM>s}R7<bQ|D5QYavWYcp&w&8z*0U^!~5oIDeV0<-zMRY&;+*lu&n^eQWUWE$tg<?Mt9$^E)<RXz9OcBmWfV<_!rGwC{Hefod8*|t}2J*m3ZLU`l=@Ix!^eXNA^PF<F46`Nkyt}o|zvY#=I@>HI%d$9nL?(3M;&oe~+y<3}8dDtC4L-k(9uCn(EpK~@GaiGd482d34R&rm3EHRm!0ns)jWd5?#`$FjVMnKMqJV|Pgj8uG8Ck-FBCN*_>^{P(cGY9<lL~WA$Q}?dYm&VtPC`2}9*Fp2J&vS02`nqStE}C<Vd&J2m)H-tScnWJL*vBl5q=EEeN2+nnWlL4fq(`z+Xk@FaJvb|)Gd)|!*V+cC4}kG$<5E{D3;OT*w2s1w)B3w{-=ic|0CC{C+d4==RCP#v79;yE{pET3k<)^Wk@q@B=5>geQMq+RMy<66~X{kB)eA!HB(0<k$I)*GqrLu5*c`pb+D)jEdOSbB@#N<oDa7MXquaue^C2qipS4wRtiCLAh@=SX#RO;#FN9w{$?nT*@&FQ6W+}ns7cBCvlbe5OhiUy(5S(_1&j~BlpzAY!JtZil;_Xj@Q4BV+LAo9XjM)$8`;Cj4;BHcr!C`1|GlsAR=soQx)p_sXj~p4%!s~xRvwFvw(+96D#_aD_PhlkI$Ql`9{O?(9;ZOh^@CqdbXztzdEma$i#~6p3S(qpDVW{uMNJuRI9&f!xQb!!vJr?Rx@%sl<%@A%cv!eyMQ&EQZSWG;=@i5aB@l|hdrA@RW`kTp3Dp(29$Im9dj+|F4KvSa${Int<}UCJ8x8TL`yq=a#I&zxJ%zoZYeQuO@Cj#7q3^v9zyt#9eu`_E6I-V7`Upw-&`KY<j>Z|ZPk}^@5laYA!|zs|cis7Y|6c#n0Q>a$>{q)R7)K>`;!^6LI@}Moo)DT~JHL2A2jXk(7j7-)g9)TZi+W~Xg(h5R1unNBY+oQcPQA20rw*SP4dehl!gVCx`#ZmoXc2|U45}<e9GTaOhVE`iPY`(7l|(U+DppzC)1=b@Sp!^Mwlb82TXP>G56)T(&LUZX%>jhJ%AcE#z80Y2^W}8eJ&2W~;E$I2+I3^w#U}M1v|he-D3}Sn^LO9SCVOVA70b+N9Ez8Op#jEoKfkKP$8IG%S8A3BinJT8jf-5KFm3Th{#2jR^ce(70wpg-&`yS`4G8!k6eEmVAV<*UFcLj0#x+lI47P2n>T5u?3+fH3c3(d8GFjs}$~%4-c1lEcckh&>2?=Sv=n@C`;!$w50Rig*?gHEb*w+sXGqqip$%tPUTCGKNI-RYm+Av|$)efz-)!I2bE8bYB6LUlbS1ebs&?XOPL#iwn%~C~hsmiL(`7UASM%Lhc5dfL$dJzB~9Z>CTr&HR;6%}I<)n{<HK$R~Mm_@=1JyfUDN;CpOV=LCFtj2U#>rm9h4=&p0^Qnx<*boH<w?5eCgTX!x7_72*KhCAbsUFjd4jXlsDhq>k%y0o7R7(!t50hayB4b0e7Cc~{)&g{4PKV2O#54?4VPGy0zNLBiW3ennalpf$Po<s12j^3n)&gJKaQIyHvl|)|C{R$eT1V9d52Vni`e2ejEFG!48yWm@*vjYq2aBi|E<T^n=kqB^Sgxz(&^q<%Tw7t<H?*y+6=4{vXu~fX74NZBC#t$JA4Gs~Krs;^f+FDpo``T*XoqCjiTC|J-j(oww`~Ur^0vFg5bSu%L83q@<ckcWXYh0H7I#{8On*Bh3GQ-$*gf@k?!^py^bW{|HSr{)G=R96!+|g~2!nJG#u^=hqg&7xY;XP;oFUg*6J1znt-*PT52Lk4c@V#yqnPk}rO*JosA|<Py>DJ?#!gQ|#<qlXWnpYskIk#$)5dCas!ibeWOu;pTmgzdp6<jhSAh5B<;&{I%Bo4Tm52ZlN~<3dC>zpjW|wqT5~OM%K}Zx7`yC<1CN0B8Pyz&aK*AT>&36euzRKF??yu!MbpGHJ=k}u!YA}s-4aCRqT=XiY!5U^AMsjqHWmK&AAl18j-@!By^cY84(hu_I(Is!`zsnqrbKf(iQ_|1=U*dFjU-;<O_rjgipNyZq36wO#A0u>5$I{zTTt|NH<LsWj5K<bMl-XWkf=bh%Oy0d~J9?~K1}M~TddQOedw@<#elyCSkY6%%5(>vx!Qy<vV4cotCQMT`EP-7zCa_lxEDaiTbWqNtf$_9%3TgK8X%6~^3L2yj8@A(L)D`OLK&!*G@HJFCLAGgCRoA0>)CdR@6A&sY9<{_8O{>(8)qIF|YPFU=Joch;ks+bcR1{PR*vI6739SZFhzNuP!~`s|yHl0HrKKi}g0!LP$o<aj;mxBYa#DGjv8nQgdE%1j!+}-{WwEt>yql`4P_0IH$l#JkW$dGIN5Vqrf!V{J<q&abCyqi_htUX1zMxUSVC#o}e5zVenJfi+RkhWM)wa7>^QcwjAY^H9QMq8yN2OMerLtHomdcTsU|bl0CQ_lGEw!<jA+Hv(-#cJiVD{m5a9}u8OVtDOc-q3(*Fvgks|O2@S}Q0D!zvjd?BfB03LaD#q6TRh$mc@|;DZ5%Ra9yP4;--M0fWedD)D&Nn5!%xX8x#^EtzQ_P<4W&)&@{*nTBrQNy(#5BGE}0p|1lE-=huz?6QfZNG$MNdWRk(u!A6Q?*cwu27UwxfB*xad-iC<fSe1+;GtwHLUS-S<_2uQ-(>&-7=Q$XG7s>51SQA-^V|U*aB)PNh=3B>Oh5)2#ScB9y@Yx!lS+Uxp-h4YnPSTYv_VIbuq6_J=m#7iG5uo_JebTP2tcDi1xfn=Q`AIN=7-@tPdR)%L8XI(Dbe4<gCtHM^9Az3Jw)P*JWM8~%r_xiFyRtPC=|(?I7tR$$z_!CQ)wa65t+p&XQT~Zx6_9IT%?$M=oLaj1QC4nBW&u^L(X5z=N`MAb51@Bk%op#5;{s{JHLbTC-iR&O~$11+x>Z*)OF<2bMTu+N1tX86WA|8=<#)oEvuXUo_vnhpAyb*7^`&pD11FTP8yx_3gth4(NUlEz3AL~&dKTSq-@&G=hKEAC;WB`w|Ia4F+%#Y-NpAe|Go6~7rQ$`S>YefNuhg}Q%>kOPC6ru-*U>H91999<OEIWF8e8j)4@p}r2cP0N@0J)Nnf1plrm-EqQ@EK%tSKYON7Hv2e?pRF?*5W3?5F7$~e;gtAb2N8#*#;s<rOgw^y|#{*sm-CFT!9vzyIk)3VBWX!3J36bf}itm@$2nc&DQhZfe1rP_)sNQ@Y^Q*-TLT6~5QtC*^7n@z-c$AW>aCyQlzcD_1d$?NwDrS?Edq(nBG4KYeIPGIHUSI_jo@$kO2rwNtO13)c}MjiSZdN7Q%I&c6nA(2UV!U2Q`KY*C900ISBL@BzKU3#wNa}D478L4!el8n@$i*Y{b=!6ow(<wi`ODP?~o)thuK%m}K#wpw9Q-^WJr?Y=L2ce4}VZV#hLF!)iqwc|<^#4r>X~*|HseF>kcQ3xC{$iB=&Y_(2`E=<-mS*9ser$z^!wr-8ud>=iEAlLsb*e^11@qJl%!5r`Gd6ev5y2A=6bI8Jr_5$5N+}j$R6ist7-db8*!W0sln0;WStE4yWSk?TA<8D$1!QA3Y&44?qfx7@=C0g?3j^JKj9Y!iRX&s9l63yE;e?dmMSuDn>{*J~JC+_D=J8Nju#(ows&We}L$wuBIT{yco{|WNY$5_bus{M=;2^soM#!&n_!+u?hzK4M8cdWp7K)-MrYMh!O)udI>`I)<!(6wH_M-Dq-8Ua?JtU~8Y$*fvgPKZ|>r`uH##rb07`BxtTc#uyzEv@kHy?CpcT0jm-0jaWN!a&19qfD$F9`;m|3=kqC7CuOh8J>-q1zcDo%Y>x5gS`QrvOF0rx&k<RgED7w*Rj6(-5-3?LO`~Gi(*#b>aD~Z{S|rbKVuIU!)2f_$*QzS)`HNkVvFu3Fc5`|0C4feFS(?8=t>gK%a>2Z8gz=;;F?8E>zez!M)Vw;^Jc3a3B=(FV1tWXFJKj-3=kwQp`(HAy9xsBztf|sf)me38c}<>>(nVG-X16^3FZ~_hckyvR~w7?~eMnMANw2V05?$M<y<t&<s8}$W9Xdc`No<G@S`*AtVas5Hav{c`C;~!&Z_GZLDjpI!GKH0UH)D*lV@NCY;k_w0SBqkGNVq_-H{Hgl5*Dw&QPw+luE79_$xrH#YsVPx)>_D0^E4t%bkHF-f~(w>psi<zW}|?t7WVecaJ8L8YVQ!8~Hh0AWXJF|0M?{cE6_wS&gA-fsM=daG+~Jm=&Re76|7*YN!?YeI;5Ff6<<Gt}g?|KXPWkNGgeR@*!s1j7%iXj39>U@Yg$R_o!g#by@VVGMMTzA91G(7LwpS?nZcStO4Ii=FdMZ;ypviN_WD)i%?|fz6>JEakDl6R*bl#q1zqvCI4qVwGqqQClaXz$~7wT4+@aM>u;r#d!K~mgsC)S*T(Xk5ODTFsMd1X<!-1g5rP@QTfw4q>YNPNH{2&wU?+mJj}xyL>Y-hQ5!H(>7&FMmUeJX*Ai9!xGyjE$I)*r#3*yTx%<f(3by8c%n*ipi6#b#-rxXv$gs=LdjWQvpkgsqEF>|FT3dawS7j}n4D=!G6n$Y$6eyTN2L)-f@@-%?DC*NbB3^bFE}}+$Rc?-UR1sCA>lrQ%%m7y=bE)-Wq0`)GUz~kT3SFD)!Uj{9-_@QqSsmTnOb^xz@*!Ok@B2mlitm0}@6<bbt)Yuh>0#O}=-iW-o|HOP(t8}wKQ8r_jT9VW4(B6OYX_%-7K3?~WQ8Erwc!xtx`5e)Ub-2h!-kiG%34+_*HnoI`7C6OM#@<sBLahV3W#AaO;CIr!pGMPCmZ4X_TIlXI%`(%FD%>2?15!d%ZYW4!U#S3XZ;<`gU5d8O#X9AmJj;EHz)WUbQk2qeZd|-`Z}G<1-8FSpD@-BUqF}lcw2&GKRPJ+hO^eoPZ-S0H{C({jwf8FJb%JRrE|aP>=!d+tpD~>_N5u<u(3&UCPO{*9?NHoYc&0v?`R5jhd7<iLl#1dvlhBaalB7y#$}&h<DB9%t@x<qSbC`u00000gFpZn95^JBh=b8!D9Z9g(tH#mh|&p<#0X=hfJBJMD42m6!;pc12tdIAjHUqqI|RhPA~%{+X$bQhT@;Zi-pD98bzsvnlCSGkBf;ZG)p{P81Et9V-lBSE7PLDjLVp}jn8$|DfFP=Xy%~cR3y=lXKEr%6Eo1OR;YrkxJ0c7~RM#)<nKIG-|89X`fLN{us%iM%5rpoddiCUg8}ByaY=UkfU^5UR*8C~MGfef?k+_g>QW~&u$nQD6Ux+}E^DE(IVrxzAmJ-j$@nhFdTXdU(?BFw2MVI&4=?-I;O#F&2S%NrhP7S3(;RQFz3oX<z-BCP&Ww0iBg7)ju&7C5VjKDylu`w@B4|b>N;vQE+sDVMDfF7PFhhl_9DNxk;x*6hqYk?6^D8gCPY~WN{0u-v|ea#N-Yz5&j3h*$s=1`KP!#aZ5Bc>{|zE46iP>BBmb?10Dw-RLs`CX5CN`F?NoIc60TMEg?L*rC%F}fR~O0pZ3$W(>Hy^&67@4M<}c_ST~oCkpZu@@cY^dx0flY@}2ZS02@MrQi}=fS82DF)r`^@%#_GuC00-UQBec@k*j1Z1}j@>o%Fg^s56Z<q}ABPKwFq58oIdte`p7X4i=25ora3IN4oNepoV#AH0#(Zw9FY1=i0;*7pJUBJxiGqqw;4?nH(8^Pzr11<zhS|ArF)OSXP0Y!~I4J0P2=^42&w)C`;uwNL>T}&vL+!WYPnILrtlokf}9J`-e#$ezo<%}H%EZBfB$=&IXm6{j`oOLDp(pAbxUinraW+mG-Dg$hPv)tosN35^Y<+P}#%Y}dn9f;2B8WL@NJ24%YMtz53v$!?=XvT^{<Y09wSz^;yqBRZrf{b%In+80drl(5D*q^!4rLcxY`sIhtsuMF$*=Sa&61%}-G^JH&(l@YC(ZZoC#f0=*004&ru|^pvzHH=<_f6r$?}S&(5v9OR(ixlw9@d-*%^PX7tt;qc2}?8P7{ga3INoEP)4?7f1h*dHd!F<@OHOuV+L7YowwNr`u)LxU$Dfv87=VKl*2%l0GEXK72+w~e3Jac=fPTJ1e}1;4Gs>!=a+3vFmon${mG}Mbdf-eNC*L4V=Jg#-u#Z2!cj}w#86s~T<)I8{AZy~VBI{CYyivI6txIs=7i5>hHhG3e)$4I=Wee&Y8`XlK%l-rzS*_+3wg=v1au@4FKm`r9N1AK!Wi0rQTZvTjz4lQfAsuJwn%^kpaNxt0l!{+f+yv#S4}o|gLX@)@2Xx=C@hJv3yVR0AK?{`1yl%x&3X@dT)KBb~DFkS_>n!C;55+~(TNHdXs2mM*kb?i`tWCvI%o;P_n8k%?GZB>MkJGTAu7{1C$ht@FM90Yyc4z?Aw-Yva2Tpb=RVvT8;&uWHQ2z_k5s30Q!%>bULp(VF^H1qeB5;-nXbcrDQCeHz#I!GkBnhCEFk_oKex|nK=31Q0`~`?yi<Bu+#BbE?|4>n8rPK{QgeeWK{cZDEMgB@tr6SYe1LeLR!@GVwMu=V<q_f0kS}*O(4$aMWwDL{Bo)|+zWK?-hQwV{%e9Q{jW^<gGwOrT~DalCTy4XeHezMq&nH*G5D4vBze42`eKjL+aLdyeoFB^1D&9i9a6h8@9^QD$YY*=Z9ti?^m7Q%`SL1L`}(WllxapA@UQN6*6jQ<}sijkd)#pcK;WT#7Su0O@1$^HiPI0TqXcs_I?H_g;@zQEs{K~nLGs$D$uf>=zS)ni%XNw8c69iHICl&+yyYZJzL6A8>t4DQ8=&ObxIAx1})&t?QD;(pEjgDA)3;0$O-b=}}#j}mYotAe4!ODAY{#3+G%`|bvFP0@#3NwhLK{rFi*nt4Jtvjgz0od}lXViZNi;-KuPv_cf>f6bAT04@C>Rfg}BY9ytxS#pc@U$GpaN$ujSO&tIi#WS4+1A|5lApB-B7gtR$?{VJ@bW5B6KctjB{p`zG=Byc*m;A&T?7w*si-uxjuYQ}enMQ5C{_^@av|wg5q@r5xR;v?x+~Jjdw!GB+fF^=30CcsUHC7*C3)i)+xQCabCC>m9EfO4n)Vi#SiBVs>eJj>|m_=VWEPvW`#Yd$a!*@XL5sV(mnPvcwEXHpJh*vV?k1-g9apiU8IP06vNmTSSI~PAqSE-&caz~eO^<kw%-CeK~{L|L5EB1TM9eJl3y9KZaxzI=$my7fxVo{6u)Ur&Lra+!$mMO*neVVzL{jp&6t6thY=jo)^J|_Wv1#CE~9qz|E=lj)9TY2m3_{WTc_?Z(2uezF~400k}Hu5}-rQ$2mVRQ!vG|FI6z%v+ZMpxi(N;#Zhw5MJR%5n<Y#N9Zo>3r~C_(HUXt#Z4;P4Ar&M#Egn!m4}m20;|?1H@e-sbDalPRuBWLD{kUxZ*t#lkCNvbgF)nTw+2n9sB(UrU}FtsfZ#`l0q(VgUdz7U;vRW;d$$j9fno*F3@#$39NABhrL=w!INEgVadc8RV!i=MHiqDbmcs7(RPIP-U5I|)6Y~kj{`il;E}JG7H1z93h8}h&-AQaVAmw@wHu}68JwsLE}`Kz#NMF9N^~t3HZb@?Ql#1H%d#s08y71wkxY?85m5bJ=0LeX+BGp<92B{!G2!&s57GHUu<#YTWzxtDC2`n;a|0YB<NC1>BfAt@V}alDxvd>XZc1SX1Y&(&h&E}1(y>N#F&7{{!v5VlHi$_O*R{5?w2gIt=eYZqYq>aRFowG-W9t+s2KqgGDwJP=@l4-&B3Vz{sTf_rjS4`A(zeU%gqtD-k2o}4Z3!)~2kQ>ZH-Oo|iadg$W?lDXnd8SBVR=C74VpJS1-wqaXJzACjfqAq-DM5V@wb7qUQuTK2fD`<FfwIN@`~PBZgRxByA1n?P3>Dvx#VX(>!hWc_SR>?gsHa<M)i3<BRXa#PxFK>)Z4+#8grh92uM1R115YnTjo$NY4RMO1dT{xl<Wg(IsZGxJe$xy7~a_ux@iG^W7Jh2AnCyh&=^&mA9oXrBiIrpYCnVuqj8d#5tqKAXJ=6m#BI%*ygL#1wHvOkT?8_>Tdh=YrVMJN3@dx^Of8a;nciDKA5s;@$gbZc0yq91sxP&FW2+eurdTkqV|)q`W{nnX)wT}Zap@|suW@SawzdKLTrCuU<YMfXOyH1Iap3)j?R-(IB$@r|ovld{zydfzE^wkvJvd1Pp{@Ktb&pj?GN-OUPBBrl5oeFJ71`r6RR%D1>F^Hw4Keh}N1m{sBE;bYxx|uRgWy^e$buHunR?Z1$>0t{BLP9#&%6>TdRJPO?hO3T9y?(a{pbWSABPBacb$VZWXVI5)?_4Z<@<$;+My?KONz>5D<<7e<yA68rL3i%+R7^zYnsB4>?`$czWU80N)GSj;FyETp-M8oBQ5Ns)lSI<jJKOTiDiwwr0a2tIME}R*hreV=KEVRpRv7&0t|(FbLx9JOtB88H~c0^Xt5q1xiDJ^y2${~)*C71W(ir3m|^ngOLV@kci&~or*$3(P1b{Z`f5{a3?e*7VIfW9$i4)ih9%a*PM~H{nqr5v2fq-y9?ZD`K@(C-HF`{f|1AODHKIMGrul@TL5>rs8_}!rKO4_%!&71+5Cgcdyag1?%o(GQQVz1pwv-6YA~e*S>}GUS5x_|kF9Lb;6saV!M(!XTas&U<vYPYgreAi}p(7v`-ZXcPLa<5Rgb%*vCj;v#TC4^d&A+LX`~T@mVC*8NEvT{#140e!zkTcK0C0lju=<P7vpT;u2rSsRbuxw{)}Qow{jOlhz>3}6$UEty<Phzh>9<RhI(%jZt^r($FojES>x?|27&|%0)Q7aefC(lqk;M1jeK7N%xv$J6ppKbF#w#SjGCH_?42F`}m9!*gf_a?HG{XJAhHMx!a&0Eb5wiU;r$S;ths}gx-f;xp|Jb*-6;oABaAkqPmIdap!6oXI55FAzkM-OPt?1TO=t1E#bQ7zQeSsz|(Luh0GR+d`oInZxL4lK1J`WTDpncv~VDSx`k@&}1G=Pc57K(<{48h0!ue9ubYkLRF?W#dnY~JcvND=0$46=M7ycn?d7w)|<FvoGho}#C4dvnzep?XUkHKt?a;*$IP%P9J`z3SlU`VTHd*>BMzzY&Ph(kiie5I8mrX3C@GL~I(u>nXDL(pvK*d(kWpOqT|3lJ*NqOGt3<uepZ9<h4-Kj~i{$6)NPkxT6dhNKI@ux`vha2SG(AMI)UQ5fl96H%jzVBI)q}rV+#u98F4NtE5B>6x4DSV=*ZuHnetuuzkKmFQWe{sQZxTGdIViMrbbh-o!Xakc}3)F%pa7YA*wvh`n+BsD4;;NJr||3QuUx-;fA$y66)Wi9gZpd0j_X*_WD3TYf&^fH>V*OYTvtiiU<chH-b1osh||>1{m3DhdU{c5U>-^On5V$PHF00En-^H-VlkrOcW;{`?(9qXQ4f_;RiY*|6ffK7)F%x?tKLIB(5N%-J`H;ss-@>x&JQr?bZ`zX||PPq!sKx{4{;0)E>lhLHs`74=ytpjMT8#%5uh;IK$u>qq?TJ~7;!pmAqwL6eYlyhl+yY~X4`)lT?2My7@(tcc?+XdD5mmexSKhXnDRV2n!GAz#2<ax*;)2;Qgs5`x6umK@qYR|5cm=XL=1Xl{5|ge{9pfJM01Y^ZNKRE~jMVGpPCI3X`V25RHOj8<Ty5{wV`qiHxcihFB!>DPd#k^QLIoA|Q6ftO<%3x2aD`QktyQ8rFv2nh#Yyt}&-O1@yWkY?&y4lv|ZgTigqP#ih4;YK!>)YqhvYBb1Tg*r~AqUFo6tI%aiE&$NrsC?P?C1B()-@zSdb`*P4k1*rW%JZ;&hl+Gqf4bqwIa5fl;&1O=ruN|C@vgKt!Yj}sqEt+dT&PdJ(G(`uSgM2u9paoYUV-3Z{~~x6<4b!X0NEkl!0=PeOHsxLMS%WJGZ9T)5`tO~9pOAPnCw@dA?ez4u;7KAyuoQ{5GaO(sdm*Wf-3Q?rNHu_BZ&*%NkXe5&TS0->I`O1?)Tk7nEhb29N^X*IVbzstBxP7k|c*%dnWXYK6@Z2`tB@}SIob0eIauAR9r~994pquq6k8MH>!&@KhBBImWRZe<^$s+Jq-ObIW;+T>r0Pe#z&iG@jNfuxhq(X=TJrZK5Zi5Oy-_kE;;j-HHRcBr}UOe3g)w{QXC74doc#hAy|IQ1phMop&(%nH-<vFHOwe0ozY{s0V}SIMcp@&{84C}K?1~Y$bj-ws>dV%SfT_y`gK<`q>a#(jB7Ywx=Gj=mi@%>qMn)oQl%{x<J~OJ*lLB6wnn-V|L9h$>?V3BZ~SL9NB_L%SwT%4VD^X{jYhz@6#fWLGo4e1wweoRjkB^=I5*(ctv3(jxdwc$Y~*aWAUpnH-Z+xp;P*1ilRHVO?lF!84+udf2kV3%t)f2yimw!K@|5m6*TJP?|E;2(qJp`D_^UYQ1?qI?V~U-2w;1|2v)6M8EL^%g&#<-B!_XkWcnJ*R{L%j%{+zIAGB9;oYUXBQE0gGRGc*!K;ed}>j)}sfwOeVzNFWK;b{vYCp8%#%=-=u6LyfyYFQu(cp5X+`7`&^*OcvZVyf?-?aMY-r&s=$SrK=5hd~dLm%Sw4hy;t0gaMzqSiSz&gA%lnt4oZpq;Innk$CCNe?{a$JHWLF6O@sW4po!B4!^nLv^NyDLga~BlcJ~Jc===Inj0e>FB^Uq$K<yf-d)wMcdj63acEgqa#-dGWwm`FP%sIwzN>prT68SmiTK#qHWXZV;pi{O;ip?6crnqf{94r_%H917vp+HM+V4<7K!k`Amtx3e1qzw}Bop&Cw28UdwVShv6JTC=g2#Mt(PaVQ~Z_~{lu@VsWMC`VhQtYVxL8l}dIw(Zag;I`7+G%-p7#1ej^lq&r<N^yu0ua!8MZ<4nDJli9I6{d>_F17lYd1!!69i)r0(X+?7yl9u4TkNIN9;1QOy5rYbqV;^xdRUzKaYm$TL_z=xTc<<7_d8>9{rEA3ysN9&4_eaok&xQ&n`e#G5AyDo{;3SqdB?foDyZ6ufBp1T@qzapdi-&Dqh>}?^NvAKuyz_>D20ZpL^mIF)TJodQwY~n($)3#T9u1!6u!;;0ysR%2gfFi{&MM>X;6l(n73M_cijo{bp;B3HQrKa`+4yZFmd?^pPW`+!WY!;>_uKupJ;nhb{>JcCEmWB9+4ZFY4I$@h}{%`M(*V+^g=?!7GFYSyYDUP~{VS3k_QiZ^V?(*f6aV&<^=Sr;TXl3#7$yUeSm##KI%hx(?pI-TZTFGt0*^c;6gE&$eRT2h@ZJojmT5v_eFPJEnS8UDt~x!U2+;)k=8p_<KQ2nP*GSNI|+(*hV7A16YaYO#Coo?Jxn&5?npTaIx`uKDgGnj0!nb_1k7WQ4@g1xIKXkTEi(M2;xx5J;8wD4s0SqgI0t2t1OqJmSim=ARa(idMb%_y%2bSYz#hmv6{ddh%>?Hl}ue>FRxtCa^E?RlpboQ&Z^!GAcaPcYG5HueKSI^KOrR_jjHJeg`kKV=nR56orf%;L-b3yh?s!Kj2^{GICM*J$xq=`O1NE+N(bWMW;00y{v8%qm^ZxC0>~$`D>R4V4IC%S7>ML4?a^g*`A#U3_BZ$W1h;sg#I9~P847cTYnHNa(-(aA34?sZ?DS2r2oQVWVy#3)a*Zq!+doXC?0C!gcT_aO$NEr-3EL@6Tj7Hx;XIJcrV7GV+;_G%wkljrrdo<uF4V+)S%X>LB$Pehde$o#APPe2?vVLUy>8`cbYMQgQ<amo++Wf+juaPDMl_C@YYt!z%)->r%ah9i2YT)p*Qt#=hQNV<8xT{#L>?xG)c|>wz|TFB4TIpo|417)x$=>*#0d#_BEx)Uwp_=*kVV1nkdq??jx53}wZ}cSWfk1V{x;;XZySyBWCINh!v$R!kRjiF#0mN{W!YcKZg}!1K$a8fvlg0z0G7us)qREH6e%^i12FG*hu<~dO{C0TXcqi`qvd$!ez5jT(~%Joj8QFQGNmwT<RUp^s90p8oHrSjL>6UG?5Y2==;pM(ojiWjYDCK$tjHqz_BhS~tD>`P55O<oVEzUsrJTEIgT7YQd`4%RiK=n~^NJ!$$yVwLWDBMv&{D+DbdPCs{oo3we`>K2N@w&}bgZ8w4~1ZYBlWiG`0P~Tj@{K!0^lLO5=Tas9e+jH7IezLD#iz4vqH+!?kAP*fJ`USKF9WJ4X)V;fBP95akxT19XSvHGzMV*tXB)UHL)EHB9WZId~OOW;~|Gc=iWv!eN~#ztNhCLL&$n&hPTC^OBDXV_}!hVekoJGgUz=R0G}bjf6?mVXM#yeT0}6k$Eoo#aO+iwcqUzK9Pybwk%e$i=NG|eT-dT>Bndysf#~;%_3>|-Gmm=AwY&#kLG4Xl_o|y})_z_=SGy-3G6Rs12m%kIA_l5g0r+Ctao6YVIEo3Op1^Gc7b;8d@&8$OQJpwhnDmPVV2)snaqej|<TA2HZa;*9@!qRb_oFkQ3XTQLJ+a2)^5!aT$yyz_*<JS+p8KYi{%3!o66Rx}N3B||iMUI|hyeT^7&%ZUyj84_F}~BPrTR1Pe?U$6k1@K@%a}Mn`S|lXS1_VVz#pC{I5~*sTp92#VA7%NoDFTVmh8x_B^%2`%A(UUdesgKey!*R<v*HQltiMgF<idT{1JRX%tW2K_eIuq*#$_&rktM?A~>EtPq%QeIy5xJrmVKGy<<H1ZbpgNlNBWYzv$;aX%=Wb^1}d#!yw$!k0z@kU9E0wNTpav8E(Hf!UME`z!xt2ry+1c5U3P63V0-|e|O<6ais`CQUzOmm%0Yi#jD&@XvGpSw`BzVvUQ$PLw+*d37vU76nw4FY#OJpQgYb683H>+<n>TeM>q&8qyiEcM`0<(8KbP;LlwXADKj+k6t84XOI#Akcy2MgobtR84d%w{|LVbs2Zi_%D3l8G0I3T@4Gbm{Zi)(>DLW%D6<%Zr0V9Q}@ZG~aZwvl@glLH}S-CQ-k_9Zim~4|Vl4cRK&Yssq0)_;}llF)SU$w~89oT#qKkAMYGSx7LP~6yiU5&+jc%K-<Nx@z;SUecAHqS;rqSrrmBXsc%SN6|*v)sjckd;6&GY1N4{D64uqjn-U-T$+1c*l1ueZnryqn#-&o~vGb)fn2r=1)5aNSVW<fVZvKrFS;!4|vXD4kw3ixK{69Y#`P&;}t|IO7tJC(-4-8{*My+b0e&IDP17K{wrX{0X)hhT%t-(HB1m0OnB(b|1C-6)L)ySoP3+4FGFnVPIG5J6||3DSZmxcMv`METcQMPt=kzK)5PYJ+*3;o1W7JGpGGt?9WB;N;lp>%{&jXRBzpp3Y=qu88>K4|^=(*l%At+(ftADLWMfM?W{_0}@{d|WwCqOia=s0f_~@<RE(#{784V2xeY}v*EZJraMJp$;cWtDyyg4B$sPYRa${)>EaJ8`Mp}-N4Pt9PF24PaW6uHkr=10p>4xW4rLJoxr9poZwKL)1nVaZay$=q;7$J5^gAsp5R$|nezA3&c5O0xn^@`2Vrbuoy+h%zOkP*}}q!f<`#7naU=R9@|F7g+HEKn@BEh4&TcGzcdD3ja{nOu~stUiNwDg2XM1Rqs$!(ch4nvM@HB7~dhJVO@m4au+GolAA^q^K>If&vTDSbprCwYjgJar=CMnZs8ab%TJsG+J$z(v6Eeo;^V<+v_7R#{5^k^Ze_1whVoVw^?Sitg%P7=u$9A+6y^qLn^17W@Wv4!KD#2z6g(72%)o%*R)m)zO(Z`d)rU7dUx6W$tdO@V*y+cT)Q;qxo>BH6j^m8hiFGUAhXrz8SSg{V8dY1UvDS%H<52J1y3VqpIW6kuNI$wGc4RcR%3@s;jw{f6?Sh4dftRXIhqU*)2jL%D$3OkZv<T`DP${Y9!<!14$_H!1Ycuefg%99%?Qgc*8w5xXM`gkV2Xx<vGCo1p3!Sf*<&}OQ_*dy#Wq~1qdZAhW@iF}a{=(?x66AU;giL<WjGmd7WalO?8q_o$^07NnQkmtHo2Z3Rf438L0^se*AOud!1x&IYm_z<x<R*oHgp|rKOdcdT8mlw$g7MgAWJiP9_1KjX7(5!><N&L-C8+50o@4k_u@0TLY<o~rND@1cre)0*EQ+{~Yv<BJ9{DMwS@kXTUXG_0RQE;!Vn8kdIlAf~|LclE9f014*Tw3wBMRJbpP;4#nEBKQ1#<1p-2_;2cXDDp!VPLU)|wX6u<#(9ikZIhhnT2)N{d+Ppgj#z@8+w5_KCscbZN5?EO}Gj!UX_vPN{99JH|5<R66)~M;~EUa0ck&w{u|xRznw~?f1(fhj~|*FKX8zi^Ny{h3D}9^>EoTepx!Pv&~qMp2C^}3Ul9V=HGKg+Oy<>?KbC6XHpXYPf-;2OMF9sQZK&*?(2!;!E6!-@Kqxipa>*m1CoO_xn4s8Hw<NuX3VOxMZ1}hP;Oi5E!%cAhZYN~17~(36bxHPGYQheztJd;-TL1Tw-B@JW7!z;t$p1C!!u4(n>~2N$V||zU<EGb9u?V8J_YlE+|0v%)1UB9U#Y^mkhcG&jIY0ds~~T^hdyzF$68RoOQO}v8jo>ZjGj1+&bXo8_n!8a^o1!Va^T9QjQc^4q*=LpsUh_z*j$Iwh3Meo1D#;kZpaYJyd^@Wt1FnpPJqCDyn~$w06+E4_uvyGzs&aboyY5N8fmI5p}Y#-PX?p)xYW?-)glbGco@Q49tVDeKXg(-O2MnvEJKk-@EbnJ=PIJa&uWkuq}Ir!nBpZ?vJ5ie<xiB@TQnEm&5ED!Jb+a()v+IUL^<2!o4}TTDqFZEiKXHYa7Kv$8Ob2f>PRgr1MfpJ)Xrt=+{C>DA_y*5d2}Io5OKSVjsGabj)D95(meu-=&uGAmT;|K3(x-s&k(dXlS%0QDR^#%;RoH5G$N{i0Qa|wJj5&*eqW#5ClP;)7n*%UH=9v{aIYG|RBll~4~H@9!1d9TZ4G(w!Q5mV6-}2wEmDC_WOnRI?gmz^^Pejv<jvgS^CD6cL9i;jrs>l5C(PqJxr;x4a61_y-*E9wQuKohlu%7e0Xuv|f`)s;)njZe$(Ek0?-ZqYd&!q%7*}iO{?A8ZdOwVG*;>7Mm-tr)L~B#CzY@HoAtZKfzTF=MxCGphpBO==a}k_9$Lc}q(QomoGkY*=hx(R57=pIF))b+IgV|YuKy2q%G6GuN+SKTBn7v>+5EHT1fl@>v2@b2|Z9jyF{iW9ig+5}p__aePw?NVR&pnTdLNs$<{3<a25+G#z3tx|<nC9)>581_S5vI6WN9N7MH2<r&idQCzAJsfn!8F;We>B>v!nOa+0x8iCQe>n4?Ad?x)@ZKOLe;O%)Zv5DPAtOXD4$5#q57jw$~A305<eOFroHM341;kk1T>)otE6rmTNs1mMAn0$vL=lnAs1{w)EErFo9fr)Fi^HHMgWS^b$amQEFFcXx_Vry+s*O^S#YZcCN4w<g6YjCUNu{l8$1>lPUnH;5S}%}yj0T$4NEst#Z-W$X=;YeR-bG2X9Am=^|Y)~gEyi3lPU-6<&u!wjVD-*{Omqx+p0b}hiB|`ki@XDZ3iM_?tb)(6)EgyuMx9>hEOP-uir8n^{^RhGS`_uxeOz<5@njob$YkL4*W6UH^{F!xzVC6RsC!W$#{wEF2Dyf7RXqdRa9Tb(~m~04s@R72m`qdmjPrKWhF!NqF80?PF9X&85RLvN(47tk50>XA=oMqGFf-5XgY%LlrQ>8Fd3#BGfS8Cri62nS`xB!RqY^nP!LDkI|c9zPL2isB3(A5e9X5(EYL9<`4HY$kP<>>?I!8lC`KUYS<lFkvhPYv|L;FMH`ua4lUZd9Af*6YAEFOJ{BkJ1NhJKuD$lRL;Jb!G)EpE6Rj8XCnls@K6XfVK;*NMG2}bhwT#`Qp<iz)LYsg4#;LW7RXt73CT{gBf>KnN5Z~=I2I}#y@CEt7h3NM@`4?Sx1B(dLmEX1zK_;BMel@{b;kj88Pp4qf0jv1Ec+4_(sbE6B8sB2Oe1yfMBmaN2X2ZQ-<MfjrpGE(!<O&oG|7HhWxQ3W>YY!;~OK+I3PnNK<@X5HnCwA^whaDpJrQqX+3h+m8LV3}WD2&dr4enV?;b^0+|tY~B4tvme7gx<A+33<A9c}Dk{w|~?(k74|^;NF*60qEeub~JI{B-rnN*Z>yA*a^spg~PWHVO=FyhJj<SSvOkoq7$q24i<uFZctGnOL9g=u%xvW6uuQZKYrS9UBk)qohY_%t%RsCo0s~;lFzi%ZH5oQ<eJ+396<~_hYNK8)zx?1gZVj#K2ZlL8(Gn?k!Sis0AA`0RQysDE}o_<1kZx{k+$NNPJ{yiV+a_p*Y#^Cf3?}6w_zMWp?yQt^D)bdAtQWn@B6n{+{|ICk4d3ft_N>{Miu(3>eBt3p$K-Z(_BLV2GD|ETH)(ZQB#LD@9O@vzyiIdT<4L=yD?7QXxXCp8^RQ)nmZG%#`1U0lAO)}IMU0-918?_o0MzORR?%aXUGTk_YVxmo^xSU7!Pfe?GYo5HYw+p1<D=Jn|TUE%<JJTn@AfcH^2q$w7ff&{IU+w>oR{W%9}d@=mSkpbJy-u3U)^wpECRKg@#8pO`hSl8q&k0S1+fm_2?fwJZ}N=aYzdP)fT@X+>R@{8H}%<?(*i1R4qZ4sJ%0CNCSHzQTb&xZPm<5z~CDtCQftd1O;=IGw=2d%=6DmUy}4hlV6sw>Q~t$B9EBU!Wer);p2RD^RoNK*Rmj3#o}pBV32OiOAtd_ZlQWoU;4EGw8rUyH|V1;Z?<FdPN#g&GEy_eVgg&38-G|!LcH_xx}KHAqG$h77gK|pg0BA|e<d<<PL0BN>`$e{;sw#KRd_e~QZ<K)1NWN1zx+=5#c7hnwXt18*B9ZhP|%SqphMtQQ?-%fLV)Q~2+B?1PBF!PeF#xHyLe#16EBj}8=5RieVqJcb+Q30XmFt>=SEEJXYz`@UVTg&X+|LlP3)k<lol0VJNLGFahttV0|Hse1b9sU@Ly@vl$MZ=CVc4!$x@T-!3F7QEwp#ToZTUdZ9#1EZVm|JfL;siHZxnQqZU{nqj$Ywz!$Y)z#opofVuIv*f5enF6>Jvzqbp;te@R<CFWnn1R8p9yU4KE4+cFc4-x%eiUkZ3yf+Re^H|8V14yb?6_i2x^#|yQdPp@phR{t1M24wOKvKt|^@;|G(!27;15ytbW?Dd!1k+Tb1Gx9(uiol1sp7p2qw1_x;?IoI9d!9si<saleq#LNzaRX!_bUR*#;I>MZWG)s#|U~D$|Pjo2Ew4}jq@*no7hb`_mcmKOp9wkKXBT<<8cD{itK!@J$)}hZCWrp!&?7M3v|bY`u{carC&<ioC+_k8AlOjUyF;uA6m8;)*j!$%0OiJjd#{Afg_Jo9oF3H`DuA5n-YQuj$kj)K*AY9oocX7--7#2pr-c_0T<;8;H44q<}ONOngW>cGQ`yJnIY#~vXXEosIK31=X$_`vUEkM2%neJMGJ7AYFVQ?)ztEcFLlbLt&B)%y;uLNYPo~v%N9?VT}<MwZ&lb*yqQB$8?^tgcS$8VeSj1VaNkwTROw5Ko~kTWOi8bMvV!RDqntrZGy-{ws$GSkSgBX0N^uDk0q%j|AQMQ{aLR8JaHR?hm5PtjX~i~#;!l$}^7FL$MrCV<)0)5vD$V?b^}nGlmPvEbS}AvBOeRo)B85QUX;{O3rAFih0B}^VDWO2n!a^IP#hy9B*dsq5uGKmKl}!sVchCc3rIpe;cq@8|sk~LnI$_5CR;Ymbi;-1%X7wVc4T#1?m%Ju;2XuDICjTg#780_JKb-X*QW&3623;`zEm0r{LB78_?LDvCy6Nl3i(vrlcziXWzbZ^>4tSpfBfV<O-YcFuME>fTvr84`LMy_~gixyuRrVSjHn!H$8J)*Wc7D3T>hT$;2nrghLQyC(x38lF<)2b}p9QMQfS{BVQC2j%E|x0{Txf~u9ue$xP9z(vBXB?;WI`9qeg+E*5*$4pZtdZLVS^M?1-?a|*aQ~$MM2qnBXBZ%`5T&)E~_7&RdDPO@95Ig8PdEb)Czdrds6yqgieva;oFIj{c{*F45Mr8p{U?K6{fHb@Rl!3r8oe4K!X@v=XQx2wamb=im!?5snUD4W5*(GFS96$R$G$bi8Wzi*r+Qw{nY1<4LB&$KAx@W^Bk%^Wyc~|+Qf(k+4Dx{sQlspCAf-pw8yY|EtWskJ>MlkvKoq@pFL?SBCraoAazGA76DsViAsj<d5J|Ne}hmofVTN>DCi8ydpScAnV}8mEPWj{d19p{)ZXW}#8w94lH3D?wMKWoR|(gN4R1XNkb2`EgHz{z%=(m-_6ZhqYz2xQW|WnDKTk#*Jhe%tSZ(fn4#+^|xTueAwoB-X&m|$v3=Wbv@p|FIcCWiQ8rT^)OLL2l@@>R3_zXysNQzo4RpdZEb)Zoarg-6!pJ?)==#d<}6%COkVSZbWv%=-1WnXak*5wIjsooNJF8mEe%UK?q&ZJFyKN9W>N5YVbycZtHOTl{mBE8GNdJ(_1Hx270##6#>Hibd@vV-*s>?trSIE1$+F>BkP4%&))4kQawE&OMaQh{6OK1$y%Tq5Lzq*4q(b)uSM8nx!#ZTkA^`3cf{>B4iO);ytZ35V9+Y~mODOGUfVxAyeyql#HG#9`85RoTQ=N$k`i8<pS3z@$)3#T^n&1WSmnIM6>iFNSt6oTqo&lro4b;ZWU2S>u3!{iVd_U(Pg9Z6^7gMR)w(b$u2Pqd4rfJF|gI6JPrkqYjyuqGj>h2o&yBtJ-V~^DB#`UrM})7mnI^-52P632)PYhp?O*EqIh%feyMPJHsD*!Fzc#!`?S&-(OGTi-Qe$FIWI5ii;&7fhBJiNgI57Wwz>5!Aok$evg`@bx!BkQNTpt+aD}WJQ6w|u>1*@y3O#2mQCtRs7MfXQ$T>2Bq2hwXlJ|-S*Q}U!ISOybI!P7z2Q+3WRKhgr4N6(-;<V*yb0kbT+0v@^NmCF@Cyuda^%%TJe>?U&j+AchrDr>ji#Ma^>nzJo$%xElXG_M)}FdGUyJtTk)~=dbfcnQk{`|u>CD&=p3S+mXiqlJ)Z7tQb|;NX;)SWU8hrz3g*WO`hbC=f%?@ruW5T@Z-e~b!y(g^sQ)1f&ZHuPZz`ctVRxd?TD@7o^u4z}|n*8m*Yj^>iSXD%ncSBR9Cdho^`ZlKGY}sX@@!|R-j;^pmL&6|_ts^y3BC6N$R&$pEJQH=)bq-C9;|0ezQ=e6yIVWanBrp@Qf>4dge+9d0i5>@LqgUZBV%c8E(_7v&iNcesx+{{)=nV*~dwy$)4$lAPV(>=W%9Drnt|-dEQ|8C@X<RT6QVH-<TpwM0-SRs74+Sa~Io}+uaGIEueSIfk-B)Df1j03WI<{t7x8~;5xVZw2D!G_qt?+0eWD;Qe;^F5a9P)Ek?vU1C^erQQ$gE6y4C4XHOdld=4s*J$H>&(rI^QB^GY)Qn4->gp9w!&(N53cXba`5q!Js2fw-9#7=%tV4x@)MVJM~77Rled1kU<3jnE{KL7Zx*=_@qcv1798`7pFQv>Op-9@y|68n;m|dud$eL#&yKZ9Wm~q%;sZ<ql4$x8fy9rjH+%vY`JoHBC7Y+onh4R>N#{E4W8#pFK$3gl!3P^K0b)|yt!<9d=V>?NnhxaFUPim267(#82&N%;qGcb2kjhgA@uJjY#d`bb?6*Hpu+G29P<apn(AQV`U5xa58Q$u7#Gw?F>)7TCSUzC3E)4|n+PfeY+31lUeO}{Gs5E2NBrR|C=kCL-TH5vcppv?5B|0w{ytLceUsHYKp%QK^tPt0mP|&#Lsyn?*viW*f4H5rG<j245)U12*_!_au1e~D=40a)YJZC4%5}L2g&3Gy*g*y8RyK!8|0r=XlASK?HSH)go|~*_6KK0lq=QW~s}*y0^v4-^eXkNbdS);Sz@KgasB5EghRUCyjv|g%ie%gJ2ic_%SE~(1+XH1~Y=aWpXIOvL&=$hO9E*htn$g~YzPjZDF`+Aeg(TmKF-Kc1jKuKEJpWJmj5XTspVD}(juU0d0R860PaQ>?e}-U`b#Q7O3qcjniW(mY!*lN>gsc1T|9^(po${ldO|u@qSb{VYb&aIr+7(kaulTU_P0MOWW2<u%If_wDU%b!;2B>CtN*d+E2f7!j=0wDUY$SRbKk?4pZ`JepY^(ly>w^%CC{4_i25&x@B7@`RLR!OQtvj^d<ZChrcnoDkDUWmkK_wcj)d?-gh5nYc3k*lB8LZRm6XRWx;`_{*G0pz0kK4_fUd>b<dwsq$v=y(i+WOEil4FwA$fg3qeYP@9Y`8+zBO3J=da}Ww<PIbAv|-0dYa-XOl`&QMmzp6#F)@LGHp5MS1uJP5+mJcp1m8mnrUgD6bBpEt#V?qpQXy1r7L~DalZ!||*xk#7@#C(r43USo!A0w$?ceDG`cVO>Rn&L65sieY+<^IqDPdY{9EI39wv)q+2z;y>f&h1(6N2D^LJ;g^HOB0`H-uB%s-0<oYN+QAg~?pPfGv>j6H++5pi{IP+=S^vH4iF(XFPY(e$SqL{pCGg&W(bw!|zXr{Z*l<Zq+wrQ!`Rftx_Gjh|nzP9NwNa`p1u8p~d2>7DwkoO;zFK;$XEV&z+!?BKEEpxBUIqU$&dIU0Yr8-!dhpI^FJW;|j&C-%1I}n}TS5qfqnuAaz@^W*EtM*`p~m6ykJ<E9J?$Hr9oe=tTjNwFXR8bPAh0INQ0pD4~y7jQS^nv^p+-gMbpL{ocGNg^qmErii7Zun-C`86YvN2lXS_uC@CAvz>-&ySEht(cKt7Jsr2SCXx5nAN?8la6FKtK{v_{liY)*{hv@4?TE1+mLO)Ar?uT9x;WkRSm&Q2JIjXr*HNodvRzU48ws~6T*d|jvt&s!8D5VU?Be-ec@*Y*pHrAJX0C>l$Nu+=K`fgo<0F>4qnF!fZUVJl54%EGlB?&SI`obK)RtK&ku(AFt2I%PWj=lR;2f1UTBol9C(63J4L-uL<iio|@RGbstR!Ux9Lv{|(55hly-rmJ&hbOS;gE4~+ynVa?N}=W%71y3!fqVWJUpYuBy?R4t;(u+Hi1uEBrBTpf(jwp&I6-;F0hdbnv6gjr?)2otZDU>9cK*m*EFzSi@o_vbQ|APWAzdY5mp3nchnW41N4;Y!u66w{*6dO<W3>%=67U4IPFGTrbcZpzgUhE%1<qZ)v6-W-A#Ypg06q6#(<G=gP>%!E&*JZv!oKa!2YPq<WIt*4f$n^fJ(Cy{R#!u(nY{R>|w}}F(naI!t*E35x&G#@3o`*=oNL{Qo7l(u%5+?H@Jf5U#F?Fl|V>g9sSzu!Okh=xY>heTqhL05VvKj9j>GvUb=q>5Wvxp9B$Pasz-yrqfY&M+$ganG_U)Es>#9hG>5Dn=a(I<4bfzuv)MLLP(-*+hs;IB@U`FnelW@^ilIYk2P)Xts|P1M`TPuK37(Ygf$Kq)O&J3NNd$(bbB_d7hJe*o<CeLJ9J6^@N-AGn+DQ)oop>hP?+L0xJ#59i#k%507QCmb5<WG3CbQ86(#5rR6)pqNqa&3hvb~tuEK`YN``gw7$IT|9I{%fvi}A&31OoLnk8x+!>KY#5Z@#?D!6kOuPloK9g|a&dzi5FtyZ6Of*A-$^0C^1%9W0~a(cNQ9--J=yYrT#Bm04@WceWMV%M$uo4h3%|&~+Q29+7;=h;B`Q(*5+{WOgOg<0?qa2ldFnlOX(6CWCs=WMB{I?6?f~^jLOWNIgB4J(4IGS7#cf`oM`3fIv*KVM|bo?w&d#n&~CFAJBo#LOo`tf=HiqL6@r6_KcwEes_t4FB8@uyr;yBWPFa5*8v++l9cLar#gac46Y_DLdR{$lnJ8_hOnlqf;Ujqak13UAj2$}jQ)A2Da6zlpG?An;ZR0LM1K51R~{mV1Y>g=Ib!EIkH6y2ce#gU;pV~rYPnoL2L#gX<av`PV4Cv&m03u;q%C}XNNynV{+o^gWE~qvxzHO^p!g?qFu&sWC+YIi_6|;Va--M9Iu!E&>fiD6-XQN_a8x|QFuH8Lj4XEWNUVc1UW{=%+2GNc9@&W*4xF{Jjw+g<?+H|cf{S~O|0qz_;Q|^A60P18;D*jnx599`Uk8(IGmgFiWgTudtKC1CY<{X3_%C}eL5=IyNfW*!Ga`f^2N<&-6nCRpb%C<E&oMjMSxbzZ)v=1yn05POLW1*LS|ac3>LUW%Za0d$2X)YLom~}sBr!{R<3H}<3`Id<Xt=s`xvmazL$b#T$%D3_t>Ff4Ot)KNR3R8V8VZzy+4%$8HvwR;cceG;0UjoHnD7*AO47Hs-m@XO85;lt3Z7Ktz0qNunlMeRRc;F`ZMeq*8=@V9E3vjX%VSVSHTL>KqVg!CSb^zitY;9FL{hqbGCYM|2lG9oTf(!6C{gg*iWKWjXBd8LHUyw1y6CmeK$^#^k_daKBlp;rL;7Dsg+V7-1ebE5qMbYfpZj_aF~EXYrJNY3tJD83?&iM};8Q&uQf)ozZfVpuEf{=Bq3~E%?`<AA%7AB{SpX&%NQKN_`ChHb5rT(2JpXh$u@`))%2qT3MJGq0!FQ`Vl9B&|D712*30v+KfF%e2$K_?yccl84fY0K^1J4cfq<Qj8M%_QkQ!r?U9Fpbvy2X3?+XZ!&#FX+c>h5ioC@LFmn?Iq!P2Y7VYW%CRA3!Px8u-+O?&^O1IJ)XzeOGTc?PWJ?-bamEK|YA~jFuWkPBm10Fz`RB=$bZ73Z{S{?^qmChm?~slJk}e{+UGL-;M4GJ~`Q42+mZov3nM{+l&-?pU@w>{5_Mq|DbDy1r*z3CJU)a1to}Cfjk2~GL%MS$_^h}uh`+<b9Amm3O^qjNUfkv_(>RQgveXdKdTG7;5O$z%9K5&yp^$nu0TInhbWf6O)EfXv;jhu`aG{s{a?i6EP&liJokB>e?&YIz6~4EG#BF0%AHr&hXf^GSM%`3+2In39j}!=^c_H`YS=c@;kf7rN~GiRhlkWvofqVxx}9-POYk>p7(7c5CdOtGVgb>JN6|<gdkv^TDYi~wQ3px#t_1D#np5P>N)VzIwY8=Mx}c<RwulEWE4*>A2l`tmSNl=Lss;qIJr6C#x;MlL=}YG__T(bHe$z+qZ1WvlJgM64K(#af7IX-(2Bk=yfTadH5GVM7b)V*3=8`>3*hFRp(v4V>)sK$sGtyxy$H2-&%01OMMou@!WKOkw5t|a-NaLIc#}XUXIz5k1pT5EzTz`xCI7Fq{5}w4lcjevlcA%T0))qnnz!k~)I~Bh~QfeF>Cz>@;r{ZB+m%bL`UmC7x-H6nEuYwBypnFXp6!|w#PDjR=fB?s5I85@{|NT#!^65D82ZH68*Pe59Pp6OFCmRBF%}Szih3FSqO(LvxGtf~mMiM&0tC~NNKqSCagFT&>iL6LEV2l}UZ>A?5#CQs{b6@u|cxzgii=(){;~akqpL2hDr#_L^=~%6r`3VEp7($A7_dw~Y`|XA@&Uw2E%oX`PIY`68W!K)!fRXggfpNeyLNcpS!5Vf$g(-wp?qw%p3tf)`K3fa#Q;5&T6LWKMnxv;u2C?{lCalpap`<}64LCHYfZQ%TaVCP?RHAV%s9lfQmry~V)cZhZ3s7r`PyHb={y4zaq7AjkUF`)0#<D69^&sL)bi`qiCj!bp4G%P!5GL;h5q{kA3fMXU+7K}9ld^Zb8vIeFB2svNJVb=S32rw+sY}Z*)fWxiYy`*YuUIJKf^L`iSEm&bcorULxO5c6gXAKZGX~k<1oDZ;z;sO@K<cold#-EF$>8&=`2Z&6Kpdj%%#uE<=2NtmQQJ@dujUx8R{#aPwM?92E`<dFR-Qn26i4fS^4a@Q%rn%CKolMJ%6Qh$IORgTN}cVGMVFa{z<MgUvv1eNI0zaFsVKX5e&TPwFe%x~&TI>1er*yk%2fmHM5$VTbRO47rzMCf4XwTgZ!V^aCVlLd-dv<OIz)`~Ti95acy6HoL(Ss|NVBja6|qc4fVDo`oO^I~nAI8pIi3H4Ol+O^KX!yC_^`-AcoDDt#7H-?=5pW$BH_6RyMMtT^vbnxcY|KK7>nf-so~fbd);#YhvHFK3SJ9(>e50d2-<5*Vob$;Qv11CBlt~w=YT5eq6hc{dNv^7ey6<pR$Xty-FJbt+0CxCkn0GAg-O?lKUdd#Uy#eQ9jmvTz3T;UpPH)N79Q%7jGX2A4`W<ysUk!T9fY!=ks6Op6Ee-g!Zhbz!r13EP!x6*p^8<n))GcCovDLW4GoSHAjLF0XfB+y9V9dDC3SUd&@CNTRxHTyU=YFehJsHMM;?y$Gv4oHMxnrkJF7K0W#ZQ2zgf_p`-8U%#1gHJ^n)Wt6m<KKd{q63j~?xtvZFsEAQmU%iHeh~0$yF-n)x>TI&>G0z(khv#L3&I7W}Glc!cuWfpBh50r2=eMXNm?wZX7^3mif#I1WjuF)Tp8U3_b<{$6H$^z(<=ug288I;1BHUO<FLmN^UC7{K}+*olgLKxfP|nl`jrt%ZCLO!yoAtmYfalcha1<P!^f0CgsoD?Q|eMJ?IRlz`uw%Ud~8TAy9#b()udgZvUYeI`#7e8exS#0KMu^=7REGo`BQT!HncBo9Y?APj%87Zcy26G!gV4cz}?$^fmWR>V?A?Uz@s#jWFP{Won(ejQEB4t?rzsJItk;g$ZD=9#~4ZZtfBrQkk<4KN?l9eQ<q4m6YJU%CV?NWKA0aPWY7jB)y?cnww|Jb~Fh<JI%TaBG}_BnZClGYu?DN^6@SE5QG9g`DQ=AaS_3aIbPZ(v%z0<V#2A=jEOlxIp3PiFDg|i<VGzdOJlGM~W5SZ}M{=825#aJUH%;2OprkC)RkDp~Wm{6z00(Q{AqN76lp78^g*qD@aP^M{o<;_pg>DMR&Y{U@SalSLJBZ3X-bTB-<_5%C@|MaMj|XLRBK^QSV1-jAe<I(DB2<MY+!HV&rw9ao|A*3mFtOIE{p&AsbwCxD?J$0QR*PFV<&cSb57bsd<Bwc%=U>545qo41mkB@p2dg2k9N}Ha9D?e7|4E1rIz97{yN_wAkjAmQ3g+zQjJBh;aKrV<p`5SM=+tou#)49py8$4Gd4PWXx%7M}Dn~buL=8yzBPRG-SL#8_$oB=kFR>48v^^H7xg)2L?h!I$dEECDcz`7|uzME|>$(IKrWWk2Z@M82Q%*`;5poZ$*CxOfw%O8S-3u3{yuTXHTeXXLGlcy^b5I?*Uw+p0H2zNGh?}CNNUDsoMGDPfk;g&bW8g`20Lx+rB#_#b1O$=;_$a_K5G@y$fWMH&uZWqqBnN9SIS4`mkZCyQZ?8HfyWSNh_a5^e{!rhB*-qmdHVxKsBxe^|+4wVS`w3P4bHl>A%7kBGl`5fj2I4jE)b1OXc*k_)TvR=?&@hayS^-Eg6g4%y=I3$|&Bxlm?hn^wCAkE{nffE_N6g0NXaQ;8R9^N({8t)z?A$<CVWwDybjY_BI1vzVSQ}mULbs{)+?4ps`UOs~G1cz^{g0QclVG!@Xg$RAiHOGh8}Pv`{cYUmeAo;m%-g<^?E%C=hG`!@bViT%Xrc>&cerxwMS9ABV)iR8~h`0rr&?A;U#+xOF1>0ti?0K0JuOkEMXJ3$xZpm`+2Y9^Q~e!mJDF46B~d%sC6uNy>1im5e$zl*R61+4YVJ3YqB-{>w<x0%ClB%DbxvC9C(eTPCb+iT=DxG5`&NK12j~@2~fwWSxQDA-ucfEsh9D*tg5(BdF+T9h3!MO7;{jKD}YoMM%1*Y}L^P4|w3<iV7T};d+s$2hHyl<bnJ&h0-%wCSSvBk()pw3Pi*@??X=N>JWo=INe0MBDzdc3tUhFkzV(gRpJdcuqGRkl!$L-yZW-r)=j8rII;+6*B>Xq4nxiI`&#J=LG=0ewhdx^0wZT_Y3QP<SxbWQ;gnDU%JgC)l%E2dSvl)v7og9z^qd^7SFN*6HaM2Cb5h?8Rf03{qW7o5&_V@1s%;>S&<~fd*5{*HYjJbjQP%`#^L9+9-I2LaT`76Nsy}=q3Ym^twvDD4cimq0^yVd$27?kwYjSb0i7caQ6UAh)4Y?BBCs<J#aY!D{d?k+*MW>ehcv;U!s?Z0JIn$EqeUgtszvPEp`U&-P``leIkZi-u?F6dYk}!zTtS%XQfI=rXZK|Ei|Mps1KJ55XDR)twxD~%D5^uq7sO8=4PG-Smcf{cuvAZ1(F5>AjKMJg8UYyYsfzsp{XvzA>9$ConmvHl=WbD8SbckR2CPr?iiN}mWoT<<vn02+!{qza}H)PT5@(>Ub4zI1@roULajm!nxF*6}-70sn!tY}i)O&K(D@K+Bnv%m|C1Y?yctZ&U;rz8+1D<e|SqCztSjoG1SsA7IHw?809h=jR9C`Gon;5vRzPI%NW$qn7AHXo^d0K2i5J__CFFAX|muek)7DClIEh8ch8Z!k4q6_%m^Vg+j%%D|4rRf2OA(~=nIA^T-LOAQM9owS(SK>N%e_2OFqMM^Ia#`Wb_KA_;3Ef|y&9M10z4vA^UfbWYo5_rX3^JMk3Q27;(c%`4=?=_@hd|;Y<^O24T{*W>DXG&eXRIO8+&SwI}glRsuDm@PZ?*xXV93Vt3>|%u~p%&~ins<ad6P68xFx5_O(8590kT7oDj&Vr<2WR7vFby-C850$`0{(|N9<#_^36bJ@)b2~65=7@1WlDqFvj(Q#u=L7Pkpr0$$ZyRRo&C!2dtlmJ$kY33>X4Nw&KT%+T*b9OQ0;td5JPNzz*C(mH<nSv<=hTq;OF8D(*EApnl0qFieqWc4<bIrh|Cg#>Y4oJMM1*9fC!*Fs$dRj%bd^9B=TfKg!$8*G2q9`GaWSgqr_}PI><kSHtoBNjaeuBp9@!v0X}Q=e0AipP<zL2Zfwy-voTSa=|iwyKe)Blv2f5k9F`9(GfS;Og&sG<#pEbN0?&fxepXGwjzKP-b;?fH)^@6_!#Oq{h8(T2x9S=b4Ph@ad<qd2hp=-Jm6&BP^n_%&L=$>!TiaYJ(WKug4V0*k@&fs&;;4@*(-C7X8Q7v%nsr>u5jZL1bAsjOGxNJ*fDQ8c`ST`=vx$_@7vYneK+St+328w1G6hKx8!KW|i_dR+_>qQlW+)c^I;7N+m?m*fBdF*xzRycm!-jzy_%;)}Ro*9kr3CU<Txp4CSXw@CbLMZ7K#nWzk!M?j+Fd+@@~_BsU}+K(*94MNhl}(kLN8nV0EI|?X9Oktn`Iq>tQ!=uhMaV+-UhP7#m(ZX1k{afJXdOhUNS6{l;57*9h#&pkwB!p1t8Nl{N5;UJ#O_om=qV2)w?9D^j`ABI&E5Oc~goBgtdu)%U5azY^3-uT_?tvR~Gl|R{@q^2+Pcgq*wkY)$4RxjB_s&gJ3OVTncYK4Ko_IbBZ;;YiC0i3h(wXdcr2VW^y=)k<=rQ_dMy~84VyS?bM@|Uf`1Mf4W!%udgp;zlQ;W`N##C7p;&@1Ex>*`Zm5^!tIYSi!I3`^MLi%M!<$=s6*3zhDJ&lNwA}C$O3UKt^>A*;#0ec8n=`TQOT1nrbs*10t2ysrgV092v=tuzp`H;ry$ZO5<F8rw8gyw67N|%I-gD!^WObOuq0GU623INWZp))WwfTls{gj5Pw_Dq0Ffr}pBPX@^T7r#s?VH06n|r02;ccUCB-zRWc!r3*cdKvpjiPR9SI}gai_((c9>mNJ+JiX447aSASUQ~t(hWj^fJztTwlR`hAFhfG94Ot^hTs_tLf>muNR0>lTUcHZVZW^=sWZjQxJ0^I~m(OQMsg7vnMoU#GjYs+gt(EJi0USBh*f+XS*!?Qox8_SXl<P_xk#!G)!KqTRk*{sEslGkE%T%l^C${(fk;DrTmqG>y}n&6b)WhmPpg61x^sAiXfOddM6&d1+^`^zuDq`LMCi~W^EsSOXEKS07QjPTPm{x6r`}8+Edq&j82k0l!0$RM?FH3Rf^Y>6J%0WE1A&U4S%yuVT$n_G!U3`ob089Dd*QSb^&WZdBf0SO4cZnP0jO|o5Yiv1}XCbInoJ09QM|+oV#;`od~8Vprip^?1bAXo^W_}g8KjsIncqi4(CwUcd1pBgW{jPwWknclsf6~1J7`3ZXQDefeWSKz*)~ObW1C*%Lin5Q?EY8t-VKbW@Yl@0#t_ax>(&uZmmKSV~S?-JNKjyh8Dr6LL910q21e19lY$a2^+5V(4i|MY@1L07~4CkQu`Js)C=AiwlyT^!M>%!@R6{&MkH8#mq|r)j;sN&!gHeMNOn5X>-#B#4szzDJx3leeE&2(?olZ3X<0CT_w;+JQO;i)*qh&PVKF#tk<#pUEO^oNYk?oA%<Si#L8!(ji^~Aas_e%RK95<Qm}rl<SI-(GBjJ_Zg0h6khTYg^D|mny!+dt~i7A>AjwH=+^0**|Qho!VWJ(*v;4#{TRY?#`E9+9naLyLzrB&1Y@=g*36V$Oo<cSfmx=BtC;lqf`MdPU={|TjDYDGHBVk3XW)RJ=hD>2k(79sC5uID7dtO+FYAeH0EVt0l{1pYjD4y6zZOFQ}rSyJ_tA(vo-L*5f^*U_?lw>vtE45m7Vcv2HMegnGGP01AqaT%k^vp0tds}7_HX+(fAQaJP|7WV80kxz|**%5)z_|KuZqWoHn5A-XW2nB1GWRXg+Sq_J#vU*zfPFCeKgiRw=vAP|zLo|jJOvZYF!K)tc4h$e0Si6WYtaRDe<J8Lnb_IU|ov|VgwdcSyabTVXoRF6Y6N2A+C00TeK?!{u3<cg#@6q(Drjad>5Le{pkh$o6^ZXGOUxs6k${8<AiY)vX8|h!4k81Bvb?u#$HeKljO0U81l_=2bZQP%_(6bkQjG|;IMr{ovo{8~^{vd1<W8`%Vc$#4W?B(v!Y2s+r8{Kvr>LlX2bKP*cnFQ&!JF@dOn&1z2hOpv`LkzAteY^c<2Y@P7@`Elp+t3-_7RQG=zCGK;05GS511d*R&|49uHmnGEx}qsOgu@<SV+X}8doJ`aQO17b9r{C+aN(b(-do^DdIUv1;(NDtAMc9+=$1DccdW|jBG+R5ek<QX3lV75ZyEd~iEk%bZYk`Q=y>PZ%L**V<g&pS!i5P!Z$ABquU--=FkG71;_v=({|sRDM0twQqI@*xEi$1YcSY}%K+}!rnpyU%3#d7IXW1qr8$-XH0e35fmZVL%JxRNnSUg=;DAOQdT<ue3$X35&(i0M))sDR$X}+om;TTy8PfVUY?^r~X%oEZ6L0TJT$5J~Z+BQ7wF~h*JA@<kmW7HRoiamI{438XC8iCkRH4p3&PjRYF7u?<Yh5ZITMXoKw+L1y{*C=>0D=xCR^ZmMVVZFgkCl@M?`SW+s;43RH03ynlK%FoX_pGc!BLy~=AWz|j_BXmsgi2iT6+g3jIcU?ykf9&0OtxVWyFnxy(=U9odGwSWLY!q_l47+P&!;VAo0l-8>3*6#YY1<&@9ffajmH4LIwiM@L2dQd1p&aMagUh83NVU)VY?r^ePf(8+0dt;Y4o|0)-qeNqBr0(p?~bDDS{3L&+GDz)l3-UqKp&NM$}*HF&O1~0n9GqIzfXAdeLRDVTx+EG|-_ER$k~JfW_zF$V5i6i&J3c{0$-__|&So|2I`Xa3E8uYe~2|Tt(VJ>B!>ND!;}i!3YojAv_Y8RvrXky)&I}+Ob}Ppml>zQ;#dtJ<JqhjsH5HJSSCbW347gg30Ra?5PExcoN=CgzdXaz!CVtVC(3J3dAcuX}m<H!(MD54H}E)ul?icpmdqFyh>SR5aD!ArDsl48vWw|FK4%*qng#;GnL8Q;OC;!ZMkbM>+AnAR5u$Du~nl1yY9Cft(o~QM)b-|A=E;(v6D6lCl(+=<s_K=x_*IcMYPs(E+kimwPu;|U?~frqzx9{_FnY-wOU(U6jnubpV<?wVCne9O5=*#Cz;BP5&nz1k5?{3bc2kr39gLYv_m;=BUg50V@ko2<q4dW1OzFt5-<{umEtVg79aO45Z(nc7s;K`oirB;*NW8UfURN-R3L6O=qQ|>s0BJ@UU)5{mn0tmA*M=kiFU?wf2yP?7|FXpVv9*y&Y6ObQSP-Ey4>Bicob2QPj5DJ%<aMNawi(9D7n8n6mrj3LqBO`r8HGe34tqofdfR(l{s^D_hO@%2|E&dqDlnV8;Ss2$&Z9di!y5hc3xu>3McQ0Bzt{S1!S)9jr2!DO0e4KIKzcbwT%r=b-+m5%$Q7<{=#9<&J)EOXD|B~R+jkQ?n%HpEH_aijh}G*_DvK=0bW@j=xfjbs3$99ZT>?Y5OtY4`{RXkEmDc)yiU*)q}11ZOckVtFUI(u&EDa(Z9sm*;!rTl69g5`i+|#ox5h7_mg=mw6w!-9I@IjBZUJ`)Y!32us2v@~c`ablrr7tprt{C6YF-u}v-;#qsrMb8?s04q9S4lHk+h>Po3nMZON|K8Rvm&XklWc41X~Ue`;x2!{8=_}jCBwYU^C$g(-1l1tCFJLK!HaLzigidLdJg;cdm3o1TC>9_xFq``Fd<fX-~x(#+MBkJ{RejxG%rQZ2Szf%bA)m!^iTGb`b)<R2<4W&xEi-Oah+a9C8K4B^h*UJ~XK52u>j$kT|Lj1*6$K-A}c*L7ALK>jts=7?~xdnI$kCrR(d0R?Aq)-YI2P_#p#yeI<h^!WSGylg{=AYMu|^Y@3fJR6N7AaMin1WXw;rcaCe;NbUbWFI&MmS>gc0Y>IEJ#iEscDPuynwf^9=Ivwz)h}~!z>5Zttf;%bV6OZo-Y1371@ssJOna&DzSy~Vfvm$HN$x30ij#|Q#s<8#WedZlqacsRb*EP%@*YIj5llRc5h0BlkLs^}_HsP<WBnG?p>T+{!g{WOZB>vvlb}%yf;QE`dZ-3y58w3Q|qW|3QsG*EDq`|z3Hpvjc#N4Vix!>SrSCEsS%QML6oasFr1P7XbB5rga$85>)`im^I@zzBaLEC3y*8uxQZz{ixA_{r(WYj>kV{F_iEntXX+NO-!-X+!qX@lyTn$JIR<&!jA$x^_#Rmq6OIM|rJ`hOY4TrB#!%E#7JC^pBU%2z%vg6o2ucI`W(Ue%G87kclY3>L|D{_zGDQX;szKufTSy-mUxd(@_iydX_78N!7u-9Jdt4m3Z*Ihc}qBiKAm(@L{8S!K+~6R8_Q8#FH``*hv0N@{4j>6%)3&ufW`W-d75Zlm=Jv{LWpk2U8meL!tvNR`(Fthd(CT2A}fFj@a!b~aAB+17}o76TWwa7{TAur+kfB#X)k2Z&IPhqcm<_5P$dk(D1h#i>l9lEybDJp0iQEjO2wvYjJ3@9p<B32#pw6$-)0k@Ef+FcAH!fK(|deiW1VK#xW>iqgVD4ejF+)?aaU5nzv0ms`}vgtDauqSjP_Q3{G4L<sS$+&<jy6{B-&`0X(aobh>c0<feEHY?@Z#V?bvMa<RhXk593m)rXa{y@A<lpgJu#=&@=@kSkh2^1_1!akRxf*k$lJwsz_Y^Md72$^E#MMMnH>+sWUTJsW`T=s6twlt;?iu(>yC?(92Uk;ofUK}}>+_#*e&s!mrQLnJxx1>ud<GH4jF7pZHUtSFG;ZBN&_-_)}T|xNZR@lBO6mFk7$b7Q43bOgB$=u2v7?Yj~2AC2}?yp0qtnaTtB4(C0VRf@(2}BP>7akkjRr8Y|-^2p~A<S+BieaS<@bg86(;Pu8<d@Sc7c8~d6}T-n8Q~^!?PYipT_ZPtr3B-~&<H4jPwB$t{m33-w>5Mr9~RwxtaYjPlqG9tszZr(L-;I-+|%cp)(7PN!Rg)UgzXJqAKg-{-;HU)8h6o<i#-!c9%?C;H;Be{GWUvgn<0JOV}17p(y?$Wh8GM^Gl>ku`273?p&D+9)G<LiM&Y=-ocn1vY@oiP2gpYd*0ICfoo)CG#PZ5(70S=_uAsAhBuA;!3QL*%;(U;EvJf{fM{hhy(Pq>F@O<fP%uzw9Gtbv><@B`#+c-ocrx`aKvaF7WE#MB#eYc+8UES)dTUozKqr9q@6j|4B8J~m$N2SdV@S4a#qXB!^njEa5GKF0O@F-D*Cn9D^4Hd5$Nj;@KOit$f51N*?R6cUSGKL+a#doWVfwy%0%a}fWK?l%XgO8TwfzU)G<4cK@VeV#FV>jnf8XflgmUOJ(E*xLw@h(-df6lGERJL3dv4jDGcZn3$&-$fGj`775=mSzpKZEujMUi8&Ya}SRGOdJhLD#yWiw8InU_kcd7Ffe&*=wMy&;-dS2|8TTJmF7WOkdzI>e^B4DIBlhWV*2t9w(rniXt`Hw9(P3<}HX~mA1T@D0Y!a<_Iw@?^#-Fz;e4d280{-i58H%h9gT~Xu)(q3z;s^c_qX38$F98Rxa(Li2tpds@=LN&e=uNy>(L<@3mx(Na4EwMDL(*Bfq|J0DrV_X7Sf6hfAxb3$fO4DPX0f8f-m59YsXn5e2lKuRXnVbB6Q{F(?Y)KA`|*)wqJ!Kegp))=0@@%r}=yx}>ht770r!tJ}(S<O14zRbGV_pT4;5{a{zF@Pt2nTUL*+c0`n&RI(%`Ox8o(v-I5if=xhRlO*UtI8tkbMBwR~HtVEyi=~{!6QI$Rg<q!D76YGS(M(%~J%{GE;c9|G!OG_|$M5U{R2@{v*Zd+mOKp%l(CHluIcQXm+W8ac`kG`N$G*jD6o?wW_;xdy2gw9I<IA$kQ&BSQc<NB+xED<JSec~Lu0E(L*e|zVLMX7bndJDZG{vU1AM%RrM4&nz^t)PrkuF;zxfOkLKi}kWXFgXb9EjcZDk-LFzd3Cp0lOwPd(go1NMa~@bA>No@0<EMI0T0x?j}IGz@)eTCm;aDqQM6?hQNH8hai#(Q%-g0F5u`y*|ow=7ZNd2_9;v)10Wa^s18H~&cX%Epq>2a4F$i!DO@+P_X5cf=v<0pUeI+jpm7$>0p}&J_6rUrGQ~aePq<_SB0cBKIcsP<I=Sb}L%WnyTn>L~&r3(QzzRkIe+EA`H~q=`vE>oTHRzA_aC4UHc+{2~gM;0?fj7sCVH0SvT9^&s@C3{Z{Mk_em<#ec<dGB3IuL)2T?VIJiAf@-*ER0PR?-??W4~z?S%r41MTTumHuFI__CI~S78zL$PQP0bjYpms;3ly_*{lbXgy$ycn+U9IVRzcV@8KjM^ftd&?vj6wuX=&ssUhP`K;mtdmB8H{@W|Y6F&h)W`lM`T><yf|Io$Po-64WPY|XLwrtj2h&9c2-fERPBqrA~j$uzk*Q14FX#G4s*M&lFR2A6&=U_9t@owS_sT+NoTu4r38`1VRTrsWrcFij9)R4?CihKX)K^qgvuTj58XJfw#x6BWCP6spf_rYyv^f<Exi2D2RpHW;eO@UNbpm;Xfza~ygi0fP^;&Pb$<mJ8B4O%I(o>tnSjbGvG*?g2E1INr!U<XX`h#l-6z$_WO}-?>~eO7;)2G{ucQGD-2$6|1fqLBcSn4E{`%$sBSlmgH~}O@MRh!##&NQjyZ#1Xc=+_7@$SmKcVT{D9&#X0>%=ii<4N4Iv%TpMymRKXO$vI@097D%xXZUD1W%ZL$pOiY5`<J@To&z4?`w!I2{>>a;<6;8$2MX7pNSdysxM$FL%_MR?Ab&OT%Nit%F=Dd_(mRw{lbZ=ilmWc!lie|R17+tIk#5-L8g$+>Ncd+jF`_5BZ-4@nz|ln%E%LI>bj6_Zm|lv3~ta&Hb*6~Gb+Iil0*i=8stjbMsp1XD1vt?{8wG&T_P@JKr22_tnYqvU-11}*M7xg)=3-)Sa3^i-@7;Uz@fm#(3&Mp4J^vsW^6kcH!pJ9pD((I@ecJCsvuSVsp56lFj+lb^Wn!(hHHZe%i+AC{f*o~}V-Hq=kpJ^KkuC`-@tMW`Tg)0hq5ph!>1rb{224OVco#x*@;HrDf&t<+ag8Z-pT5s10o+g$q@L7lS%oaXSa&Fxhb*>v-?+y)|zHfE7V&#x!RB0&Nrz>}KgBd=>PsSZ8JZxmpGPIy7+;>P7LFi@hKj9=f&7J;m;5z_fBQ!1RU2VEAt0#C46g6D%@r?}!MD*i*`HT7grS3QvSkH&c%EmTTM5s<FpyOSy8wy&BEvsB5;`>22@I8QbjW;I|+J@p98TCBnxNAMG(08R8z8iPPjj1q1e<a{+DS5Fv|Mk5@=B;inp&YoC*Ugc}%3dokkRf3h2vJO&CG%_<TExXO&ud+Ng*l&PM9<}bo%BH8-oTXKn>z2w|nFD=lcI8x|Mhw{C!P}5fnf@s*IuHzxg;BXjjgQto9aZ!R!D1~+43$ai?z(aAKg-7gMXD1ARRm}pFk7?zkB`9ZaJInKIthdeCr)rV++TYoWRrx|balMi5g@&|F#<>kT?$e#O^<jASRX>H-s}9RO2P&)%=dKpF%1C}o(d6W8bZ`Ml*NAvS5O;SLCfvd5V-UQ8WNRB7~kc0k9XTq%)_-mkozd^_-|#1GNZ8hu6Hr`T*TM8NrrgZ2xf)$IfxHJ&t^Su6kKwg@QZJZH{*LWvffDZS2s$j8|&-;_-ipyr?qcm1F@I?Cf7dc5)G-Kj<>}HEURx_k{3Xf;tjGjyFf0D66m_1FXQXQ<Z$3bLRxvhzV*SCw-L;mS;>JHXU<0P&7^TJ+bK<j`SS$LRZ9lak%TxYB4u=kzLUuv7?BsU1`c^3BS#C(jy9A#XqpjOl9uQ9CqG*GrPbe-J-!38+k<1DZz$*?T|wUKOlKI&;3W`Y0VpIKc*c+}1Xm|2Ta+A7TfCrp6Fq;tKTH1NWG_22*7t^qn5|mY^oT`4*@wuZFJ-eOuIQyTs9}P!UeE*bn<HjJ6i@Mv&<Q@&^Mp0xuzVo`f#Z+a)Yq{L_ApZ?yYc03RW<i#5!_5;Wa;_v!|ZceN2vw+1L+*#-1X-=AQBDdQRB#s$3Dg}yuM_kwYf_-=&mo0u*V$GHzkNFBMiXFB8zR8;VlPivU?B;ev`;oDf$jV#H$M62Zn9(uqHgUE75a>{6Tl{Tgpq?wQY7cDR5qtMa&_mLCpq5bk9kAcr>XuoOA+zX~UW^j>>~xRm+5Ajz?WEdT}tHbr$_JfXbK;npI3n0o<KJ_jI_Vt3g3sM~&8J<n6R{dg<)JL(Y!b;91yOWPjwLa_rz~{&Vv*G5!(XvR});TfW%}k((Xcz*byjfhB$c-dFr+m>|~AKLQ?j2TGqmO<B3BEZ=Ji(?jj3=M$l+!NZ5~`3d1wg>rbf=b5tAO9rV|AO5_NYfEgRaYA&PjI~YkS{w4NX6a`nqI8RPpYNUogirhEmdqsc#|M9|489!b%9{Wy!jOk07hpRVg^=OTzSwp6!u8oR$O`~%2c}Uf%+hos&q11KPATnk>oJ7=sLTlN3PSg!g}MfO>n4ma|4;{evC_%&i9vqy#z*DR^n(K@)vly8FK3FFAi$1+Gkm-q*Hrbm@X{SB4H+j)1dR8^m|!?_ie^QQ#yP9G6*3N5o5|M@Lw0<5fVFSZ|IUFzjto2eq*8>xIuu)v{Cpf8OGTo5DX>@xSr$h3hAK}Q$vSljMf0EUF;?g*5?aB38+MW@8&#C(iiMcRE;nOE7DuuYTf0v}KfVQuOG8Xh)h`5)%$GR0g*)~FE6;(loWemS@kEonAhm?@M8?nCy0W@eFH)dsexXg%3|53?+L~@Z@jx-DsysZlv8h_SWh<98w;Z=8jytc)ip~x5B}m?%knn#|7$jWU&ZdQEfrF@eR{XO<;GTz9oDNn(NRgDs5Y#%#NJdEmCDsQ^OoXi5I#JJcIUBYK`_$;o>esBJe-VXcAkXe?=V0aet0=3y*mhN=>J89w$*~IobegsL94+Lups6E(PI>iz4s9aq;uFLN7_}JD@_(0<Up(Q#O|XYxslgDkUj~3}$ml^Y4u_-gT|LWNl>(I`kQUOvsV<`46rdKvAXykqAACVXhq%^EP*b>^k6lg9tjkp;JIlp5CwpG!uVX*##!()L7H!<a7Fch!NedLpSL6WC_22qM((0I!J``N`xQuN~EZ>c_Ni}WE=kMgf{lp2OSG`5M9Mz0C{<<%Wd!zXEH?a(Y?gNySrE3xZkXg@o<gk+Xl}OI<2P8OdHNv*O^1ncGoNa`dn$I|#Iy54GuWZ$+zNsdDX%SVGFxZbv$Q()`JnNBZ{z-^fsCO}AM<~Kr{|Ewrs&m^4E00*SSlDSTibu);8OkxhqzYPjNf7=q2!tROP)_i8U$|v3yLf_2QtgU-D=wRpdV|ASKvWyBa!|_&g~Ks{O4R0UC0rv3;G+Qh+aw*{CrLTagGmA`$JYr*N{2sIU~V<t2=i4Af|J{jRpzukBh;!7p)R<?DBRU|C#SZRLj$a|xR8}Yh{=MMy&&w0y>N=#oYhYyKYmYIQC|ldDDkB~Vc(Xs2T8Z@pd~L`alZ-RTl0f%gg_gHX|$q5#1w-9BE1*8o(<V+4ydNQ4uW7HsW*5L9UXkpuQCI3W?>I6t>=8mTA-oW`)u^!V+zFr?ErC5(T!zsZ@VaaiSo0Pve%mj(%^Rff}EHG&4wqMO5a8oi{ki|j`Op!C^&k)f=qKh^(J<u$MzF*s2m=`zfdRK#pMU)Mxmm8RV#oH4hI_Y85r^8LPJjr@C5wM3<5(*R)N$@A56p!!_9(hAWIzp1Mi8TI?(|!5QlUiJ>2%XU6C8u`T-O`%cL6wQmC&B@a~}8woz>lTAY%BwX?W-te=ke*-KIdgI{?;VR65-$%=Lk;efwTaw6G~bNq&9=psHO;UJ!-1Q@8Ygc0-0k=6A;m-ULB145q#93$4!I!>&t<5=<Le$fH3H8a~F+$Rxnb#D@f<k0xBtHJt^c_?h-AB^=fVm)r{`kJ6wxPG4`9xH^j35x`|tFN8nUvVBgO6rd3QoTZ|PFHHbG~?Jm8(<)Uu7oI>v_d<^VCmCI;S0fdI#K+(>={3}?EdbNm>Zu4RE7Q22#ED}dVR<>AzD162t$x8i&lRin(67ljL0bzB|X|zpKR;OH-ZQ~N*UVT*~;Vwo}>$~n$r0?@%OX@b;^`q%6=QmU7Pb2J&DjZ&#MbNwSY6m!`iYE`Mxu)C5-ncdT#owlRS@+D+oij78uLP2h4&9O11q2n7Hye9`zAVE;O+h8vJ7Uki4raY^cIfNY3h|K`|jk*1u`=GmOOgNVl%r8T=3IC4-Q^^-C*2bq0IgwEG12)!a%MIGRb)D^bDi>VwyMz^BC2Pg2L~_{n@tL7~J-B3IOkFPd~<JGB4jR3aex%izWqN2OZ#3^Yi1GI!rUr@!N%#EO7ymBdJVca1f#AXed{7sL(xGk0n{GLxBBxB?Cc>=0q)H;dJa2IeAJs~J>dJ=s<En!86$eh?hW*-H&Fgg^=}cs;+6me4jmo=FlIrkev?@kd`1o9_*&KD~0!yw3F0`bAHk7fCcm52F57^RyhKU$I1lnpF?7xLZ0nO^~j9RTOgyhn>|v4CgQd;L=%Vmq;e*8v%lv>fkWU^sWRl?u*(R$oU<HLm*YSQ0Ml+q8cwHTJBSGEgXD{KW0TQa%#%Sq%2K+aaonh_PI?~+|SXrY`B!9XJq0@H6`6XzO&d9l~^&ZFhxQW=5V)HfO?LPFkE?RA-!EEjw8al4&ARW3dk3z&`yaLBp{DT_?H$tRT6Q~pZtA(bVkD_A7t4CPxLJ~@`w_Y*S7#AlL5%Q60GS{=Pqd%oKZ4M*bj%<Fsast656*Uuz1Z<ASup6PT=-Ue=3pq0-covR(5|v#ftxOfOjp7xV0&~TLuZ2*xMb#)M)l2-OB|%IOd!^z9(6Tl3<_haasJuXb1W+F4;dKtKnvXn=-_LcHTTW#IC2I*=EWEx~MEC#5&7X5NXYRK7KsSw4+P7u4>ms(DK?ax^Ub;fdgy<xw<@1Dz#61`5g*C>~K^%z8tmA;_%8~v<{PhbNYbiw+d^#@TCcN@IYac=rSLk?z=JdI6G+!BP;1WxHqM6c}-hK`*dzLK9cg#8`c-<Na<R!bCiq3=uivA9l^gPP=081M;r2q1gV6HY)Bx(a<gp{ylyC_FIl@drA%DLpU+{ThnS()eox%BU<fAp5~T#c;ku3s@Z3aPLRX0ETjt0XCKhs7xFmQrt;#(=BWyG%dAR_#i<HYb>}I;ddY>fQ8KvQDU836IXzN9s6*yt>N-&<muhS5&VPxh~7!6IZ$k1UrBJwhB%OyT{>_d9qd+GvP()^At(Rxj_c#H~D1NyW%5jqHsrtS#(kjvn4mKA(OR0!TwmWe#afPSG48g$Df>+w)5O%aIqJ+^d@r&v8k4Vc%uy=qYka-=p{y}~6ph&NgNzzd&CvnOi*ch>n;bNdGf<CG<9KadKP(5=isdphCW%4N9A2BOEo(?lDk9CQIpAne_0TIl(Bt1mz}{#h~{!TW8VJ9>k3PN0C#3rZ6xUu7&bU2(c919jhTQSc(~&{eyQw3{EQhRQy9weEtX>P-Dy$5qJPl*=XEU?O_({^UMy;SP1(4i^D;!}f`>ISH;A89;*d9Id|)YC0o?+#YF%H*3E!1mYmL^IA(}6f^`$%|gHjr;q_oU{#^)KJA^KlSHRbaUCmy@QvY@;v@ORd4@a26Y1;TG5<#GMm-!#IFzi%gi0l|0Sb^N9#HA8z9mgvqnwZueVS$(v%-jryUCeE*aW!$DY-MN?Z!lmF({3Z9eA$PDL)^<R-`7nG5zYHt(CB7-l~lC<m+uB9)S_)kiUc|ADPHZ1*K9owdTQth}JcZ#bE+%4d{dkw=oE_dSH&_#H~G|eOM!#aN^SdOiYM{haQbQb|Vp47$@}x@PvV|D3c6Ae!l?(z)2*h4Phi@#gi)vKhJpX4RMIX_a||xxzz{mn7*NVO21ikisbZ)AQIM(f(B&)yMM+dwkz^*=Ny{~v{6aIsmp=Vqp|d94n&z^hi7^ZBdaLuvhCC}e;j;bb>q%1uD}KXH))LmC(}w0oRqL$s~>993?o$k@qIb@932c=Vje0*j%@2?P)h`^@gt$53mF0Y?}iM+4M~h4GLON0u=buCQ}NqOgNwCc%w&#dGKf<&IWol7hCOmcpZFUPDBH3*2JhltHU<wU`SStACwf_mC%Q#CpI8Ncz>)ZkyG!sPAz6W^i6M>nrQg8BJ2(Zt+@M{hOX!ZO`3ji_W8Z7`J&q}HlQ%j&Mg-V06>-uR?$0d+E%yWimw<!;FpTkXzVS=P(aAMH6Bq#N9^Cx&M|iD_=mMJWsQhMxc)bWyb?0YxpqwZVa~sBe?VR-c!;1+1OeYc_heOJ?^Xpx^r&V-n<7DeTN4d+Pfe}0FG>Mhec0RGlRn&Tl!>+31iIsro9~Yl=)YNHkF%@v@*h9~`ul%<dl~@lxpg~Uxln*quws^D&uO7FF5K*wRiHIuj7f4Y{xl+NYqx@eu$oN!be_OD)3#dHLX$6QMARr>cSdY@R95rAi+e)f^zPC2WS`Y#@PmH}^4ZpF*NR$>-n%p5-2%eeS<G2?7dAvv$&{X*i0#&FG!sTj-W@h1p-b60ZNj=6xL_aprDFI)AAiK53^QhIvB|Gt+pV|^WVYU(<wb<+?mlQ_1A`n_H|1skaMM8<e2=@pRfLEo3Sli|y0mE7n&bX#hr9krB-@KuHtAdaK#vw2!3}AH0r+u92AP61mg;mF3Jbp=LW4td?kc3*+0|vw$vNFiqGD|B$A%)vXe5MszfM^U-902b!K*3p@vy%+<ms2#LnjlX}#aNC@<9v(^1`y!652P1cWS#YdVD`(rv(u-&<8c{6syEsAg}@aC%hH$F&Et{_dp3dGG3X7|B%%s|Szr-IsoD@?sf@fVj&fE7v~n+ieM%dgO8s^{q^wvz+q^tPA1Xg=wx(*)2_dcA4*?2xgsEZ(<J(%6C?W$oZMc14LrDh58r59r(5Y&&F|TZgxl<`Ce(2D>^g|xlGnAgd(qozq#-())M;P<S%VgC3B_iG=<}(z_38W}q&mL}U=OI@1lZP1LpU%bN|Na(aKx0z0{3(f#X>pB+kN!H&`Di(ZDXlp&w2hX?#4W27cFbex86ORZa~Fv7_?7qp?(#jUhx1e!0=|%5avVVT$>?0R{28`x_W4tqZEVc}>2<Jx<U3)7)(_gHXgI^7y%MT0YC2yA==CYEzI&${+>K_Nq<Ow?kqZR|orQEdO6va^L<m+rgLfAP8pdnd%?e2Axx=V%Ewu1~@Z+#B7+(%W@=gjyX<P%&K$;+keF$=IUGpaO#H@H<oR5I{fi$z?R*yxYr1TQAecpYX%@{1kpwx6kc(?d`HB|rK5hPVRN9>6wOzBm6J!VceW9BRM=y9W-NnyxK<7?iS!}!A!(>InFNaxa~wV{!%BM=da`djX<8pOTnbp)iFCfu!wP#4fI&kMI8uB{_wsZV@u{Gi7sGYBz$Nn=<sAV~A1;Q21K3T4H3C65(Z4Kg?98WW`wqE}%NW=|_M$aLghc<zIoiH1G!aefbzF8LT${s2SnU&9~6cYro*)psuSz(-6nz6HEt+KD#|dd3JP&JEM-MmLOX++S}m>VFHww;qrz-CVf?v;7&P_VckJY$~@}-KMOI=`Pt9!oENDpfpKnM+bYD^4cWE{0IsI6Wf%qqS|RftD53RI-J7?U+8xPNKF6?uHl&Q8oaG50K@6=;R_=GqZeB@^9VKXm|lbBy+|15D^BQLGzqI=NWvYaD|VKKUi6enpN!@RS5M-7BHs*6ynzjn8-5)s#GdiFp>x07?iQyJfYXmsh`B*S2no4WdxLH`&3dBbQ=O2xdFliaaAmc~9CRZW{GcSyUrAgTX?^dUC(I_9gR>oiHjL$XN5UQOHt3GdWKr^kuX%O0Rv&0PSP2UTza?@gzoDb}K&3uPlA@VY`OY%vV~5W=@YKv2^0cE3J|J@&@#bns;GMT9^0}(wXzWdVc|!UhfTN=Lkk#g2lq5uhq7NW`D4w5rORWr{y$TCbqD9w3lg*d)%~druPI3!x{q3-@)CmCO`}7i+RNv})T>>_nLP=Kpw7hI<`B6_`vIT(`>>Ek)il!ayj(@@)XF{?S;Db8RH`x=M*nWn&+;g&Dqa0XEYaCG8*NRW};J3Q*C#O`b=m&3j<6u@7QW?n!eW76F9CFlgMra1b`_53FFmh%LNP8?Y^KE4BTiF!bN~sjx#NV((n7u#kyaPksUH~j5hVn!Wi^>cgGi95ckWS$9WVavAHQkleI>Mx=wSb?(o&A<=<Y*lms*i6mC+6ZfI_4P*><~sI+e}avaHXC*A5*ch2(V-dNyQBfQ9C8VkBIf0VV+WacaWykg?Q^pY@JTVw9o+|7L!H2kTkMv*6`~iCI$;oX=;E%X``;%PjSD1Nrcj0RM%;YLNg$IjiIHp<Jbf}MF0%bMGf**Xa5OTq41iA^J^UHHWt(hevQakSobw;hQ0p5HgeR1{vO|FibG_)(7D|+?BNY@0)W>>xUy9YM@F5|Pk;@hio(cIz}p9@qHRto!NmGWa<P3%TkymRu~aA=Pn{1!n)uIZ_p?pxLFQ>eIgVXT6-1|=o47p@QukwNEKOTbx<9KzEEqlJ=8mom+*+#uQe1C22cFwTXF3>x@{@0Ye-+#{eRQ+M%HXcsHLV|OItV>C1?H-HOc8>Tc{;gZYY%G!(>=r3<iA!n01KeEiznzpA&7^rtN^DmkdkR4-6z~%SUQShN_8MTy!6V^WA)s*=4N22AWf6siG3k#pX(IkTBE>hY>{zp?No6c|H`I=`BV#(Qrc4EWXai&2p<)9)hWTg>HW%8lt)UB)njdCN{`rbHp%n{-MmoI7jFDne@T@RYwy>Gz}6Pth=b)1ph{Vr#I`1<G;p4*ME~$c`*p^bEeF^WzDgsD()%FFL@LI(V*vWEzDQAR$1%Mz-3_uVjHYDfjbMezU@c)ITt|uIbLFEJMZo;W%(9+@Y_|;$M1QKD<ax2t?dCg*$Nf;VpAV^Y=#bZ!GI*flF@z(#fJ;N78jRe!8J15KkMmMeO0IkZ(hj`4G1<_eS{~X}baO@`ZtkE6e<!wBe&}O|vQG;8eLHLZ;JEr)x>FIy;*GiH+U{a4R*lpHXb$IXh5!h2YQIbYx(4|&VO~|@Z)P;_Kfqd$xm;k4n>mf-!l+sp`N0a1#t+#BqI}{`At5Q3DnAqSi4vsbp2nmHGaS6#O9>_8C<#6W+=4Z#itEA50?(5T+nr(TVW$H8*+9c+yfnkmNX;<ZYN?QQ4q_AA8OF8AbF&L0Fxop@LtxxF8HVaoMz}-?yin8u5MsaJ%Awg@N9n5(Q?aZQ&O3mmNqtFkjO@sRCVxLX{p7<sR?uqvk;;1=mcO|I$f!mGfUt&%Nr%T?fa%%qJR-e5o+jm4-2jp8*&!%g*|5sr=DU}cHsKx+?(uj;rCh0L#pD$f1}$`pf^A3Kyq4V(vs5bVGFB!Qw^5$)pBD+@`>an7)m!s{d|!q$(sr;#L&oZQcn{!s-zw&wgB$6`+gSS<#O0DVL3PDYg5hGqQlE)1Gw?;06Q$EFdNeV%C2Mb}3AuQzgGUb+@HzIZ)t?529mB+nDbB>#fJRvI(@?Z8KVmuI%P-&OK2{l6EJaU`r$zcQPcZRiiu6qK?m{{uk>E)g$MJpl(wUYNeZ{REmAW)R+V#qNdmrQMTgF{(BHG};<?J!wdSMMZ5SaX60-k(|N^S%SQ9u^WUc<4LR25+w<3C|)U08P`YVm7!l`O7-8y4zN1be;iW&)RQ_wuVT=u>S%SZ_fp>6eVB>+*@r7cVN?=m)3akO5H~Icc#YpF$-k__v1M8(F8ov3Kx0lO?4u2$CeaygQ0Mo>RxJYBt5i6eIw6w{m$Dm<uEt8C!jw>`e>f(fRi2BaEa~#f-;mc2PAa&>Ic3(h*bx*(@;F-YIDrMzGBFe8=u6G3pWx8ifvdhYpf-Yb1+JM$}=2B~9sb31I6Q2%Osk%B?`(TRdjG6kQ_He;mq4HAc4&g7~18xXZdb$;f^@{AUkD-JwTI>f6fnAO&Ez-=t5L99e!(E6saPM6SZ+4TnTy(a|Z~HA?~A0$P^MWt4{G89Q%{w-Hq<?jKdHcFm^#F@#9p4S?zop!sOn@*t~F`to45ne<p6(aya9QsE+{vz9F$S&3&OZJehBQ7p%dzXey&Gu^;_5)lCLhZC77c|!hjM<`;NS)#rjoU==r;(sFHh8z^{Dna7O2%hXe%93jNX{4yiB@z%IyXL6sBtyYJ-tDF~_*n-|Wx<6R<D{u?Z~!Zg5Xqc?n3JC+apzgJm0lk<0-$Cmn{(hiPy^il0UQ>}igCbI5~f)WZ|6WLQY8onqnAh{Bawz&CDMdG&UDr-gjLH|3LBh&a)aAaGZvfiQo`vkT*)bLNlc?ycbmZ^u%%V>jz%+>Mqsln_H8kQWqJN6c0mX6Z<0~V<=4L{D!Gsnv&hx_5EIfDhly2h;CIO4{{r*;;5gAvku+Q{WlMCwECoY!?bcj_l5jNGJ3_Z+T=3+vdp~&mIK=x5Kqn`@XIF>#5|A~DVz<)7k7)WQ6gBLU&_L0{{4X!O7H0fl%?uo;$@|IOV}ZVp7+b!uQBBzqkm<t9JucoaHL)B+u<_neP*X{8#?1uHt3Sh)V1k(q@;BvKh?E^S&A$qC7&r{tT9?8`0_7!y_s~Jez;z(fpDKZ&?v%I;?vyMH+N|<{N*geZWO4K3VoDWU`p;qQ@agV3S2L25pq}bR4@aAp$T3;`c0?h5((EJJ%h@TMXa;rsQ0p*L(B^MWNf(zQxN0d7;QyDKSx=Xfa46OrKB~MQor<t}<+tMf&><1=e)xUCbOTH80)L$N%h%CAb}qQb>sY;u@EOIJp~Lvx=qEgJQ;GM<#Akb539BWUI4hG4pvHBwo>KxbDpN?{C5px>WeU1rqEdkh6ve-D&jM=l1{BAX++@Y!pD8$8L>*}fLoo0q%T111aCTgr{(3nL5x9?FG5vv$dX0;#hb90aJyrmMP}f!ate1v}50q4;ViBJvCxt$In(jZRmD^Ti_W<P`6Tos4{<|HJkRM$-{n5<!x*PgnJHud|Gz8R9xwyGM@01EEL3KH%>>@2B{|iw?Tz3M=rUYlq!O*Dm8H^&VbtCdA@LUT`Kf2!Q3sJI`D}TwG>rLBH%DRy+;m4sWg<&4Rn1(1BN0ac65K;LRUZ@2=K-EC~z6$5rVRP4%=0c-=MYTChSYMGSl>IgWv5YjIDw7$yg(E)dG465j*zxUSn~p3Q$~D=V{C`sr(Efe+$U`Z6VKcgO3k2@?v_d8kbFNh1H4bFuG;FiNLMFmZ_EOjA?g8P=HG(xfX-{w~NIu!&)r+PKAv`z)dLAt^L*Pt?stxcEVwha820L7Mv?2hZIgz<S+q#zh2CSdw<Tv^kPblVD<g2;`P5W8*-j&_mJ0)AnL`ak42!t7Cj4;9rHUkp_C<AZ8e+{miKL_V~?eQp5LG!t5_cg+ic1^ONp}-R8BCso_LWUBFNR|VY0X&*2wfj^vpB@5U$jp-F;WAA<ah*1H!j@C7w7y$aP2J~aOFg+MtFC3Ts-m~GRdeL<sDjZgGOu_S{>$drYqH{svO~1+F_r6uf)QbQ(S?IXcF`agbz)!^KU9G&f~KNDZ4^<a(ydj!oK>t=VAxhLtk)(gYr-kQw2^wR%E25|MSyA>fB+=!*XdZ-zSk<ESoST4yz};ppkS6)BPcdr@8H)pb73)S2KID{qVT0+w&1m}P}EjbdjMotLosu^Z$xDm3SY@J#vlmj0Rr(ZH*drQ1qd-Pnx(lM%QTRRckLk?1a%)K2?G9DX9s}1I&FkH!CO(i^(*X^eQ{z5#O9{4U*%NJQcO+I0w4kxm@MFEmbYZU{qg|e`kZkr4tXt1Q6o#mxBz2Nu<Z3|k&ZlJ0G^2oZ0D>hj+ZM`g@GjQ$uZ?A=cEiNB1Nrj+J_5f>M;}s1&S#+Kem6Ez_O||RWMc1CRA1{Tr1#g>WD9@3PwMhGgvwsq|!c~SVY<+iM1B*W-6;8bx%qenW}#?u3>d!3$8o1b5>lrFa_^Rk7bVMQZ-dx3Md9GJv3BFqcRoIMR04Mu9=F6v94YfHg&3|STekFRLm_=g*L~K4I`sI_^4(qhsldbjlh^7)BLg3rv<r000?eckT3^dm>@WC_z5N!S_E7DC{iG(;?>Q>ea3?bBwRZ&ME4Jg&sm6-4r{*0wT-i>o2qR%lZ8>yjJArXRjM)>3R52<h)xEgZafm8<2f|3ypJnW8Dr5@w?Qz3{j|t~7HO?g*+5Oz41h_u)di^AjrQBZuUa-7BBW|fmBkYW6a``s080_j*ZqUfK@(X<``3noRn8kkxepzzUyPq&t$gbkUCXhYIRrr3xbRinP+IKMgx6EZsW==+A@prGW6O<B5m{J1ngi4v4!_=?le4!VoUX0iiWDWRB9dlyEn`r7a~Pp(PMs|k>qRWGK37#kd{J=$&F7A{C=p#j9rm|WmJ7>81zC6*Pb46?0hr8`!*uQs-091LS+q3^j5dPJ!|auX<XpATur;A<6^q{<QdIP)-I_EuM{_2@nkMmnM)|(leh<vW)Tw){-S%stvk6wLtlbJ$y!lAWdr4O3+A4!t%PvvOfP7^!w?g0EwVCVM_AX!Bs*;z5@knb~&%QYqozia=tjuKqtGXn}E(fEdC0ih?WtMHdn9mDVRjzR(jBI*X7s~eKUZBi{V-Z{{Mt7{8vFn-;_Uf)<9j%KA!uGL^7Z;FSjcd1ER4i08pUnf%O1!)v3S6qzHb|#RE2=oey)o@?TvsL9Y+8ed3Pc43h6)M{RC|AiuYLRr31$0k?y<Q``1e*F8VIo2j+R5Po((iuF`D;Q1n!;gUwe!P#+{O5oSsFuVpE*%v>}znpnBc-*rL0wAcfwhY1yZhCTW^J9|^NjH|kUu81Q5=nee6mto5^1i?>N{xURiZ3rhCO<^)L+O7Q!FuJ^Lpb=6`ZRZ62UJ7rR*_Yl;odMY9nrD5~#epBz{_>J=Ir*?87g8)n|wNsiD-DN}Z=@Ph>^|P5URT&8~RijL(QpY&82~vZoD~-|{+0C`q2#}_ML35i;0}TVl1kJ(4A+s=<)JcYl0+6pK3}AxqKa(a&7YQ6_C{Pv}B)pr8+M(EM-&%O+vRMpThA(VgE>g2B`-OpE9I8Y0sYu?SLoii^FN?)lo$Ye;^5^~~ebq4;E3_es8c`J#RY#6K*s(vhlh3(1F(~l2Yf4>o5khyLypR2JGTR~a2PJO0eskd^->8H>+70u)H=OS2#|fO0H)$F_z6WR1_<qiQ8t0?|c0@8;Hbh>-gU!h%7bNbR%J(93_M;Pb2A{GevuQ*=3FFJ3Ep~&0@8Cj&P9l;h<v*RVJ$8d|B6%)CIzKx7_!?$xcaw!jBMdZlZ22BvLpc9^`!9TC(gsO{;Tv90A`RbD`Sa-nGQbAv+Keu`x9jfq5VjeS#K@HN1k%_5U$%6QHpnR>@F9fI<G0ulnUTrR->u)bbTmc@T#!&2ahDBWFGOa;?56?qy$2um?7TQiNJNVT-U(-I>c#;!O8?u7J92Yc71O!~dzR1g!X=Nvd|tOoNfV4MG8f~wEHX0M#F>r5mwTM!A-*I;5^O?(Mf`a8x}5QI)rJ5P8vLxv71;(N(vYY~h$Q$`k&xhjj(yDIVfrq1Jx6`kvgZK30yJ35!6yCD=|QNo_ME<B5>&r-xMZTv)DYAGbt0SJPfd)kcJCS6JHP`vdZdj#WRua;JUe~*YmRP%g=~4%1&Pbi(aHif3pZC?|N5V(KO!X5vLA*uD`NgEc+DltB2D)?Tt}l<Et8|i<B83+gLvY{y3=1qM%7?LBt|-U+z^qVR!O4ZdaPe6O#<Eu-U+GcIhx62KHHCqHgda^|MI<`@S(fIe(mk!Nk2k&I-zvXK^dQO4o>+_d#=@~91;~@q~!ki+l67Yc_OBjQLoTGKZY#MP-yPte-IGPd9%C5XqP><NBQD&lYOb~z~q4sFks(=6loJn@U+r0*gWt^AnEZsfT92pL6IUTs)~q~qQF)ZFqFFCVfg4|y=3jRL9yzkTFWkqsdXdDRUaRS#vXNpvehJ+A_Ocju?8x@{O};*V5%M_><yPOMS=}qHYKT1s?R3lv#Ap0DHKN8=S1AkAjIIxuG&29L0*+gwOBT)bqWm1$J4-{rI;91sCA=Zn0K&;;kVfG_r);F&rX4atK(PGuME$#IHQv=(vQ(G-j?EfZ~6B30wwg<6VueajLRdVV%h^s5U#2nqQHgX4}_)zIPGD91Pj|xs0wj--?DEZb?=rYv6aI_u@*pR*tVa$w(ph~T~E<LXNGS&-+rn_pX@QroBJ>muGt=y<6BdXs4CCCZVwn(&1KqbHkk~CWwUv2GIfgXr||a<y#j7lz}Ng`i{H{m`z}_10FNZlvETel=<=L<)U;uCSXWuJEs)?QIFu*~C70#ANO-I5s_J|Hb@~c^Tye#Sg@uL1T!W+DUBJ#B72*|@2~XoSt_NgVh|Ec3DRu4hX(LYMERf)z`Pq$pdoS?*JNNl~CX0l#&Z--0h1lBt?{1fSTlEv)Izk$q!+-RlqtRpZNaK8OIw&86vExVjsJBCY>dAKxnlK$sC+Cb4zB~W;9y^>Lr|ge3dcTX$<9qYrqfa}|`F=VnBb1Q(LvQEw-%;w{(A!aze6cx-y6Mir|MxIH{fE&>NTrPKNh&*f&xdl-eiBaV(D`(C&R=?S37?}5I!R~jhP0o)mp&<-{`gT5Po0c1I#UxbPWoV^^V{=`-gI%Yl#Y7G7bm4pLI+OL7-h$f6iR20wsU9)eLDH(WS8&m&NM#v*WJ2eGG-KoXp9biPY2E+wNQA^;*15oT3CQUNZ5l1kB)<m1BhcGNSH&#bv11Rq0b*82?<q5FJq+9d0@N&UUJ-!9O1J-Li=2*1`96lqQS&_k++&_tD7b!)=i!h#tD(AtPQdHu+hj%gJFC7Ja(ljvCvwWRbk7zNfUgwk>w1|xGa^0O)Q54p+$hufS-Hl%kHHFQqIyvm%otXYxfyp|H!=tUxkIe#OCiK^>YJXCih+!_yKnu%*l>c2nj=wOlF8QjZ{|z`_&VH^&20)=X?^If_U+Z52@3|U6~3ZR1NM5t_Y4$HBso$Cxp+D>9eJqGsb=l)IEv(Hz&_o{<<*M#TbDS*Dkt^X<7%bYrkQg8Qi=1o<yy;#&!he5tu`$;&eIcSskn1i3?vv4dl0;d7Cec`Fq=3{}}!i-6dgd*n=CF+S)W|yC?`TPsqVoh;xZp6-^pE0sq6a+>7y_O;nFJR}7_=q|JsYo6V*pT%v<fJU3D7Y>)_)LR5H&jroT;L?dZ377y?>ht8lqK-sccjBP4y!pLOaW#aaJo_~+W)3G|8iL-4vRR(SGdeV78MuJqUy0PxzVX2i9S@qCi42+5~qAsuirZ#{8rV^k42McIG<%I}UBM?-D;D^rj002kQshp8}eCQTWL(iNu&fRI*2cvIdvr`Xbt&?mR8CXjAd4&mVzXu@^rbU{LK}Hq$`PqB}IF|jzYr!o1<ue8ES!nzx-O7Cr>0=txw{k&vaD^Po*>MA}maJ5m=`jKTL688$PyierlS#z!U@Q_z<1kRPJ@9Rg5t|1v_p|B3*|hrV^>&9z_x+QH_p`&Ef6eP$Yhr>$>Y^G|Sbi`wZ3WtGiioQ8j;$~Rs>Fl9n<@pZOp;$wS9Eq_YSh-9i->$Ze?n=CW0EbwE!Q|)L|de-?{L2MbJcf<bK6FwDI?q^+PZ~NJd~n!uG=2MpxS=F<LzTG8iJ<^A)wX*GveS0B{1yH{5<IvKb5*o@PFGuN@%==oAKjJ)HTp#xJb=kzahk?U>ytB8XT<*P+np1-9Dx4@vU}+!@60tgx5QU*y-ASoe)#f$I8#o+5PkKo9Qr}7oC1w#r94en+^?U`H!(Pcblcx^*i!$w-#Cnjr)2Yixj<uXW89D)6|kXZ;?F^^s3K8Tt9=ZO7KD#zK=PeU~X{Kz#;aw61B-3(UoRO=K37Ez*ec<D&MWbO|F$yObIQjF1EMG3s2Q`v94)N#|IAgk6|`oG(OO2nC2;DX6$K%wBDnEs)DEuDt8h}kSv#~^m9dk@;7Q^{p<DtYbZ^y!=I@lWT{Vtm+c9-wVtb#4+@6=tL_m;I|d*OjP>XCpnc(@sLt`^-NI)%!$wr2(Vt6E)VbkOXm-;s#4Ajwbf8lJ6Xl+O(y(f6h*qxL-9eDL%UjGoJrri{CGWJL@wYnqc2K7@SFU;YNb{4RcA?o{JUPljt>@CRx;|{(9)5zgwR8rAZ$BH#{OP_KP6)XEjiyb#Rf2B(>49jMj8aews9+ue0@8c>V#@a^H{Hlj)g&h069s&QDwkh|`9gA3N1Xh2=|bU%k><9x*>e2x01YpJ*_>@k@U3`=8~8b5)mnZ%4(L)AmPJB<&M+x^yg8I0AyeRztY=M;^_p8Ag^l*e`AVcAHkdwl3mfPS?80qxqzhM#*cK$9ZVK0nb5sO}&(2lgGv9QW9a}q=Nn)9>Dh~}_H1o+rc`>C)Sb^*kN`GG+xekU!SIkx~vds(XGJ(=)c(*hmrG+5Yl28StytKds5F?=4_Sz}<E_ahroh6<FoM>ljx(u)h{So_qO@vKf_5sOWV>(AvIH!l_Q$Yv^r)vyxkLLQBX{`-HLvwGqh<NcWKg$o-Cs&5zgbK&ji2{^{O{xeAolfeRsf{Fi{9v0VpCzv=FNHBu0@AWO)_}}ZGb*74-2`Z|<jLzTLL`%_OEa;7&uYS3-Bn{wB=2o(HKrc`7&ZM3xlJAZ+Qkw?VP}JL4Ft&K0SF&brGaXTqaQu5>M(^~!nGt9NJqqa@J3dD@;?!R^d&%(fF6afNUe=h4cPcwi*TB>x}!06He|L56t$;iQ2~zr7)aFso>{C-rG(laB6$IkMM;eGRo6?L_~9omR9U#n)Mnh@GKfmWC2X&!T0NB4CeOv<?ftE3JP#85kg4MG(XB;~NMje?5D;>k;A`yZ3^bd$>0BZGx~`Ay@QO*ckN{Az&ey8h^Yue`1eOeVv?hH?nPW@u&1Up15F(Pa7|f^5F@LFL@t@iK*w@Qd{H-;Q7ES|~<NU1Ys&G?u;GW|vNPEYPounto1?vN`W3&p18_o5!jRbNVTrq%Pn&)m(d<1Jdgkg)vT@Y^HqByV-&9^!P-D*wXVz-Zzp~Uj%SwEI~fox>3`3BgbO<Zk8)`^j7<d3`;+E;IYMFYphOaLuYSvymbiv-`eJLJ?o5{hshVzhgJP$ZlPlv0*nP-E!bZ_{I;>W0HQ6=*dRsXmCKG#?}WoXg^w@Ew`PnhN#cpZdHWWW8-1J;Plw*n@#k`*=ZaaWec&M>agh`N&(5YjmODB;=4$r6Eioz}KOJX53KV_*{=#s+JDA0idRd(q5=8P*Y;coyb6;Cj>l^<y?0)S0iZaS$=89=be`k=ohxZ^QR!wU$5KnHy_MAiI#`z8sG*oZsDQV6~w4)hu{=#TPX=1)72@#D9RFIn-Ogb)X`xgNx+^M;9RC()-LEs=4KVZkr38<3~EPq<u@Qd8<=)C_X#E?u>sCRf~eM%_zEI564+$rNQ|>AcfS{RWP;ChkxS}>Dv;d)ErH#BKqtj#B3}E@Z-5x19E4Zq14Z)+ROW(3^W1egYU0ZaEJByVLAuAd$aM-7uIf1f#?+J`zjE^06YR=v$}w5Za5{fhAJ(fWcQcA<3v&Bm!EY6IzYiD-lo<5<$J%m7Zo|=}RtaN|p*!N}AQxnUV$|>49krioBZFW#7N&s>W#2zxHnuSD{YF?+<0^U1KOp^WDJ9uP>P&7)e*e5}JV<9rL)3#<9bcQkUx+9)GJJbUO-!vd%QCL7Mc6d695wg{%}_F|Jq$9ZNCSWd3yxQ3Z%-d-xV%ypbAyo8b!nfH?iWXLF$N3u>5=l7XJ}ovJ{21Ul}M$+jH@y!!oOYxU}H?u`97QKM*JL+59gYXj?iAq@ky^HfZg<i{{`T5BT8=wpLO0#X*niF*2a`>`<jrQ3@Bre&D2Ks2#EBDHrd(qw_RN<h`}><^`x$SxO{?cOD`*!=<P5a)6$lEV3aM>$CfE5a2hIw%%0ZbmmI*X8cX2Czq)NFm1<WgkD^j1vgqz6Lp509$JqxG@yDq}n8_SHnv?eT5l<FZGFl0qsApXj61H^PR-<qaP@$t+THltRfCnv!$Z=@EJb<bqJazpA1)ObF_<@yK3JcQ9*cYl{vN?3!Pz(65WGLazRP7Q>Q@|ty;~bx>81Q#2dC9Ki1QM+s8>ln04;K<+N&-lt+daQft|O?!Cy7C-Z+X$&Ieb8tGf#uHs*lwyP@~GLbdhGinKYb#2)g^}M0eo;Nj3yAXhR&N_{mC6#`*K4Ml_Y8>YbhlG(kLU1oD)=x6(u4bgV|Z{KZtl&#k>hjRa-H$hH|pB9_8rSpTK3jey&_xG-~pa^}^(n1AdYtGnzNxnagTNe&z5-+yjn1Au4&vn2WZKgnkji`8xcfYcLtGQ?puC`JciISvXnvchT#Z4@r{di%|+1h-LnMEe+%a87u;u(4=Qv&|BP8z;;uIya~z_UrySRnf`*s8omu9Zn8Bn}b!}4qNfl8#^8)G-2oD+D?fAD2!p<=@e43$Aa8DG1o)Eaa2JE&)=F8LqhddA3gvD>J4Hc5&&Xe#6u@2UWgIlFjH6CGSA>`fT&j#Kz_98KNvO1S1p!Q(0@!Gcy&#BrT)=@7D&?!@s5+!EO3SarScE%amA*RJp`l;sDSjw-3}Jqi(%;(3d(ReKU&@4M;W$6G)~I)t)-PbkyCNKd14Mpi8>=gcNis_5<3wAEW26|pl}y9xhT*_F-SVFtaFgEBTA_+D3&Vo*kQ`qDDC9XmZNwXlLpFGM?@`nfQe|58=<{67}VZR{^X42NH=?!1);T69KCATqbFYR0B+T}2H__)w&K@Abrs-=$5}`0<=`OJN`rqArfL*`M1nLDDY-I6?fGS_T!U`=@`eZ+6K=sj>_>=~zgV;ri`s0P&z3R}4Yt~sskTZj;0+>fq~65SWou!rgo$`Uh!xv#ZjbgmW4|U}l0r>i0xM1YeCex|EkfY>^kT}5sn4CT$*MI%Pos&h&A6|@>H;_bE+Aw;*>!NG0rieq6e=9%XhEmSBnJt$O)$pl>?73e(B4(IM}rvWz+vEnU!N(@Io}NncP?%mql|VZA$mT!B65un1!W5`C7TO~L+3Qn)=*=Bm{B{_Rpp4>R|q7ct3X`$N12A@(tMRM9*^X;kFFrwujyvMS5F9|kO}Gzj+s0CnU6m6T9OlHdcGK>{zYF_&l6@r55YQNR>4x3#XYAm<4XEp*EhL4nE!82KkW?+N&oaw>NE94GlnA;GgJ#+MRHGh$17<ugUEbnRjHlA<QoEdQu0Vo=*ostG)W;7e=fToKC#G5Vhb%i3;#zm1=qC2=$4k1hX+H|tMt-H!si)+Ek8!yd>;0W)Q&<3?Vz=q>-PG(5ObU1?BeR$+>5oFR-zUQFGb)M!<VU~x(oERV|_U1CDPW4<z#Gbf+Q5PQ<K-xtkz&C_`%psc6)yxVT8-f@^4G2g5^=CnZ-$8S$2eVzECOijR-V*#v{!Oy3jep9Ju!(tpj#J3ie}j-}3z$67rXI)k}WLVxz2Ba;DIb*>eoeCzsCBf~N^xMLAdq<)+U=^j1XyNi@*Zqzm-G7l4?I-J|IMAm^<BvkWytlptV~du<Bt=t470a**_o{6lp6Y42xQe(<(MUUcbkcidw}YbA27$D!ASN5^37Sqi74Q>@aYZ`?!m#=*GJEEf01gl#!Q$b7UEG<5k2ohcPb7~`-!Y89jg&Ai?y<TYL#JFWeK7!hRWkZ13EI3Zm!zt$V@2-D)cfI~IERIHI4g<Z~3Z%E@Ui5%r|7TKXJ9AF@JkvKq3tcnJ7IBPxKorJC>G2AqHL%0&>MhJQb+!OS^LeGTPvE5kUv0Vq~jX>ls+=8Ei(pX#h=$QZnOrmCu0`=yG3!)c-`*%XFWrshgFx?h+l2<5@_)Z2jbcu5<Rs6vGQAwy$;+8IefKKJs0HI?J7I;u`y!FZxD;G570qK}eX&eEsO3cJNZdzUE3@)kNeXglO3&f$sFsOJ0sTYGy4xs?rfk3a+dBN!;*K3W-$Q%e<|D|9n<Pt70Ffg8txD-s7Tc9p7U$m5BNX+W`7tJ_O!_L>Wy8b#u6Q|d+5radwkvaue4WKrn3c})pbJ2hftmP5nfYQl8Tx{4g7|JX+6M>LeWZHKk^mq)#GQE@*O1*gI&K;B<hjFF%_S|2`6uKB)V=vg8$dDtNf>c_<k4nECXsZdxH*dP1AqZ+FTX{R>DE+GiTxMNXERg6O0<nHyK`9m@glHrYZZu?(oQPQ?cg);sCT9^(xhRBjgj_0{ya-Urt}4N=;Wjxn9qI}gY0a18-b@lrUqGTIn$154JzqyVaV$ZEUPJeu%{CToViYMREHe-U-HsX~9h6Pd#IGyoPSyz;y;emRh252Bzdlpk8*5{HKL)V5*(Kq1=u#)f`q<mE`KB_!G~79_`;4ZUy0?}%tRtEbIRukGKqizDec)1U4)YMRp?Hnvhk1Cx2uNpX(5+D1=UIcV`B)RTNFVFCQeOy)lkI|n*jow2NAu&!ebigE#=k*=GvzUJrjb(>T0AzjQO0sJfmh~mnmhcaU~@C3=BUirDhvBzgVuS>y)d#!5Vj4oc!sop!kjaoqy3k-y0lB2Lp}j&(T+?f;VJgqsL`f-0!|#dZ}|q9p2pwYh&{IFH$Gh8kk;?gpSqBRCAes;jAmtxc&M}NW6pXDxq2Kes(n6@2yyRnoy{b)h&GfgEz#u$y+JF6z9~om%?a+HD5@p<7aMKbYbCh>Mru9n;<fTHhhyp!Q1NWXyBjVYYo>$l*ut%n&`G318qn+mVJcC{Is7wJ%Qvf5PDK?yZI!AVO)hFXp;z{pv6#e2sJ)22yp)HiZ8Z*h#i*q|+%S6EMF?hZ0P!fbB<GNP+?v_$5u_3Y3xn(-VXmG>cuaGNMI~@$)dDXZU0WL14zGE$!j&!^-z$jfCKoovb9-ik$<%=@6J|DNIq?j6pvU7jOtFf;I6fx2{0YJBe8I8EB&(Zr#MpmaMT&|17AvGq=HgoGAz*n45PQ6;Tl2oDqSHL5m97F*Xejtw-7xkzm)ksSZ&lYX!LCDP@gmV-AJrT=T6Ap5pROR0kr3OXoyb4rq$bap5G!m<R(T`Gz!u{t(@Zw%|AXQumO=Pk=3vgI!!G7_)BNle)@8?~qB&BKz+!cWbw^HR6tBg5mr@|e>a}<>0)Z_4HcN1chjY9u<n8b-!@c8=7wIWO>OPdm@TCfJUXPxpWwhIoEET14gL=FbPFVW4r}444xSK=XZ;~O40h2qz<r6yaNJ7={@U#0_*&|tV#-_XpIr|2VsAQ9NsJX0wjF5_|LL&I9XY#yIa99>Yylp?W^8q3zN4OMQfq7z~rGWoLfV{~mBTC=r7B6u1cjsL0Ho_WoM>{*f!WqiEyub9e=QU_$ubz+#4tGj6AxG+(2hG)qgK-II*F$VKkq5|d$5<o`;T4LCtO`-Ie=l^K2GJ_YX;U!=EszlDZXSd)PD4Y$HF=Dz0|P&eeRinjlCvlrdaS1%WBBn>F7~yM@OT7iTk?)*@KZZbxYCnhX%{Q_N(q3h1xzf8C|MpLwAK~E(Pg+AKwg?bwbI&zn>6hRu<Ffj19LQ~7<1;*Xb}rnxzg5#c6V+--!q!ASmcN3$QXo~LHzLV%4R$qV(Sg4!;sK+EwQQW4y$&{;dsdMfdM?+;Jt@cPzl<#ej*F@j@}FYy!1ot&YoKlhzd+H&D1&+^Au0&0qeVzt3t?;_T%0>ploEI5g^5Ov6X<OFqRB+!un;P!N(8f<!r10Yi{ey6hnB-k_X#}MseLIDuAsucDA}a(xPOuBlJYMlubx9@pgBOAJI!7##ar{5LxtSvJi-VN01Ea!}FWet>I5qciup}$WRsR)at@oGmsEyMr4dTNMB57-yzHYO?w%<_#BmGYqS&yO2!_n*T;{3n@SZ;AT1pLSohRQ*+m1WV+sbX&&W$E2uWqQa$X8a!~u}>O@fHgz0S=1?v1WzqvFe>3C=SpEEQD)2ZF&Z;CZw!B?S=9DIUFm<>!$@H$TnA<<Bys<6sdA6yE)JWK!87`4K3OV};ta02o@EzgUP8u_?$Q)kX3kxS}s4ruAmM+9p*tGQu{Y@ZMmPd5a%6y^w>#q;4}4Q|VDs7Wf(b>7q6y9T~E+!MPrQ6xpT65W1^*#IK%n#~66d7m*FQIuE{+hUM;%;umZG#XV6i)}H)FX^YF+GqKW2DL*2zP%x3NgattKkiNump3`7>>AhAf0{_+Em)&q*BK$3~r6Cu#j}ybE*URq>dM%FHvxTDR7#NnKksDcKTS(m6w!ZDJ7fPH*>+?$EydjDja=3fy5!)awk7KlvuF<7<Fu_685t3ayq%yY4M9YDCA90zmO&!=<QfwP_C#j;uOF0jjW~0_*6=-HE@(11MgCmYFs9Q~G?*5`*esGvKskkRCfJ~-jaC{=2Xk&j7TaQx%IID|Qy1NoVBzvtG*bDy!;C73Xc5FledH&0spi%Vi<;@c$D+qhW^68L%?S9!+2m4yXi*NR=JEw&ep3uP2V;n`3-EoE)UxR)XO$n}qS-oQNV&QQp&2cI!O0AcH0$~pk^Tk%zsXo5x5tCMqo*#xE*;<Ma#u^J?X`DxG4QFE90ADaYPSgiABUBZ15r&4Fw#GSZ9+IZm2jXt%gFwLqleT%8Rmd?DBKdGwp~cs+eUAyc1^n;@2Ewxgu7%*`{cJ~B1mdU|LYqD46MLuqQA*sy{jI%J!hSLoHMyg9!OnnbRDsiYaw+&wwQTg4)&~4x__csB<gZJ?qUmxNbRbChbK%Wn{+D{0?yBQT@4FUD=VC~2ZZ&V=4_0g}AM=jkBMVE&6z)me-Z70TkZ$owftf2uz#~($cW#~<RRuX4ypPRy!E-ao*u%-BocqO2cd<u6yMfm0u*62CdybE#?zOrefExYKe%I~_ZjG|gs17|Dk6*Bx?=IwjZFyo0Q-_EJl%9Z?gqYASAHZ9eLj%ZJZgyps(*^&)j<mpjv7~@Y+2aU+ik2|<#&AuwCABNNEm#>+iZvne1@au%oJx3Amx{n}e3q!j_6AEmX;9M$O;c`>D<f2;C5fq~)v3k+J;!U&*WV3?OEwDo*ODX%A_-U<lg@~uBN(Wx{D1+2-Xa6)Er3O4RTf_CJc-g~|G`|Rg%V%O*YTj!KXZ4p9M}1<eNs|bh)MN$(KN;ogrQtaN7wl_h_Lfv40mxzNz^E76Eq^NDqNWpm>e=S1qNErBIPx~bF}L48mgu+g|kG|f+0^FaWAb*QGR`Zp7cUcRSREGuxAZ{8!S#UA7xS;p8Ei!gBv%b16?DmL+S7JiPIJl#JjJJKV%;WtJ{vtHU`;~3sN11qRW2$9tK51y*xw00iH;Q6kZe9fRY>TnmXV=+jB*=dV)pugm~%pY~Z<jbU$VxBLR!Y+6pdu4!&HK`{1QL{AHGg7q64|J<mH3k|vMBbgVrzX}s0U$6Mtm8E-u<%ddU!1#g%hj(e=gTy*)zDu0&SOhzBkadZ-R3btG=B5S<JpjL9Est&}^dinvNk!j>6>~xd|3mN6Fs}oRS0&+gOBlaXhYpFl%T#o6e)r`0<g`5+ibxtyA>m*kj21JMa&W-bT?xll*60DmC<)G~8K+$gG)gGc7I!{d$eK0=^DfSp$_OPMwp~<wWa#E}$xTMsMmK!-elUh2e7*w)1_OEw&{lW^GMv>(#!o<58|0Uj}@>%}>4Cy}Hc;hh3LO|#N3lu0h6qMsY3cFmw6~o(?Pt5VjED*YouV7LUxqYTHVz%stsqoe~5ik7t5JF^26{)`C=c{D7Sr-t4!!QFzEpori-0j&K${97I@Mj^48s9Z;YCdiayp!BL4O?tW0_DIUO&-EQ3)5%X@B}%yOFV;(S+OxhuHINaIv&U-H_rL|FdBYA3<Fl;Ay|YMe=;`Z-MzK-^V}QyR9PII<j|8w8DD&Zq73|XSev@R5|V%9A4hY^S$^Uv*RO;9|Lfc`Qxc0%IR>@(TR0<&+ek4E4<|u4+fw9zpNa`Kkd)F)@45=QwVUIJ^HcuZ%7J<ET=4T*_@IZnKTGw6$rO3)+H4HAvlSvyvt{dE3TJe6+7F%C-FRDyMg_+t<vbhG1&}_nKk14N7Sv1t==RzYypazYst{j;=5^m*%*V^vC+?!;zvDv^D$M}?KzOtr?hamjBzcsSA|OgLRXZlhLY{@OvjZXW=V7Sbx2W7B#RG|)oTIB?$kRhMB*u=ALdo$J8f&&mE5Xq0wzp0j3ZWM?*slHHtY*fM2ID~CZ!ilp5K%X+M9^2sLT@e+`}N2XLcX345!QS7JSdf1KTK1JavGPemeVR^<>qQXgCo=#6iU^|W8iH~pZ2TpygTnuR{17?jdPpAIP@(l7KoK5L_wDRs9~BeNHGDhvT##RU|d2pRP6PP`5}KV%<t8(|J_LJ3enTl<V20qq8Z1MVPXCb%Su$OQh`Gv?B2Z#AhI%uv)Qi`71{!m4f=BQj=WVtLB8F{n6Jw(NRTm}@vYp!OmaAYW8x@FvX1TWo*&DEAPse7Q(PhslbmtBWgQuN_D*X4ta(mnl{&~|%I30)w6C4W|LP07d)gveLG-G@ll57Q?TxqkAZoPKeHOxC)kY1k4g<M)u0q>p6oEa&dk6kAb^A9rU?pSFZ#7K#m^NTdLfX&VR^Z*DPDsRoEO8Y^`k$vi;(*(>1>J=61qsoOt`6o;=mH6%l&Dx6r6EZVUi84^y8wtn8E0chtbc~WAoXJE`$cmB5(MCC`{MuyY~}KCmE|0b$35zAaD_HNgbQemNO$O6tBBVECZSa1F|7!Z6_KIMk&m~0AKxu1MJ*op&5}*%9uRZ;SjdBC0vcZwDi%_NM7#ZR4KGWRHNH3Y63C>m&k4x8Q&Wifi0~g!b0L)$!al4#%BYTddMy;-_k;r12zvp3hMDD1Ly!chSCS^bLw^V)kT-|ja|Uh#9%L>TcA)Rd8do`DHWL(bNYE8um}XEA9cB}xxrY-jk)jr%IPpSt>)esZO;8XmXcu>;B}KcJma_pGbs574l@A}pBFj<iCeaRcHwo|xq$vFWVowPMk#P6~X+RYjN_0t?^^K0Cz5#j9l1|=>x`Cv(H>q)d0<zj}^gq4BrNk@5mNJ0tjUHi&FR4f~FN9X`L;V$I<LDw#MYLv}HyfmEmM0!t-;+{8lW3KbkchFg4JIr_YcuI(m4&?5#W8md5KovXuW}hX5%NW~N;%t=&hY?Q^+|n2wN0`ZFAvRP^c$LV?@Gy$cq_W_2P5QO(5nO5N{_{&Ppr@X38plW<yplC*VX|eetP!3!YTna@cIDz8zeD=kyl#`YlBfe7@p1LkzN%7`bB4Q4)PQ?y#sbIxj*IVX(tU3KU__<f>3yH1VeB*!G!sjSICr|{QCu&L6#K$jvf)oWV0DGe`SLz&eh-2tG|F(`xarb4#9=YS&KCoL%gRNES%T3P}3L%*X!Q|09|^!QT~{<DhQpCVi+`U<SFs4<QF#<bPEbRu>`MVAxE=~ZkteG#<Ajt++MWgmqIKhSYB-=1mlBxpU74pED8{RV+`F07ZrX}Z0)88Clp)!nLcRgUHc%TVazS5jAS&lkka9W&#A~7s*sNaC>^4JDOxSvDLT0`X_-K#o{18?rZ7QU_N<5P@pg+BLZk|tns@_DdoA$O_CBD9Sv4M#WHs$WIkPhQfu!M&mbGBaO#f`~7y+MsZ8A~PtDw?zy8-hqMdTMPU!M=%bnN?UXM6RJKfsb*X^;56DCCv@YG_bwXI3-arjqCw-r!CR$QR@rl)My-5VM4DXFGWTGUHOFHK(PP=^B*a8NaFd)N+u@2SSg@`hQa`HohF|mG0xk1`d^pVDhQlYoHw0U~{g#JD`mMPl2-17VL5<C6*ZC3Zuya6Y1eFqNwp_TF&R8F=~ZHuPi5x{O7uZAw#C6DB#ntK1yvpfXO@*+#JXC7%K<}(+9SCq&R{bFgpV23PpgqAdOB#G1a5qw;I;RMi}Pl`N5qLmpP3$1|~vG8?@Z$cWJeamYO@wuv+9W-W<jbRECHnt|H=KqC=a(FG)b{V%YGpnT-JaBeJMWv1pQsL)FKsv$l=mzoNuh>7T}1rR4(D%@1jt-~jwRAx`OzSMrxRm2Eh~BEM!_2ky)PlDJjH<`<9}=kd3@pgx2qk5akx?XB-O9O9f4Enj1kgrY!!_v`(otFrt^jzgIs>^|a;o?B`yQ8Ciy6#dzTWS&nF^uL|o?>6jkU)Q-*NAxjOGN+(%ph-_0d!GTDKd4cGbbssrS*QrrA?=?D>r)1NDw;oCG&KvOk@W~np1Lr3Q*IV|BXNL!$o0<~zjO!Uj6|ATs&=4?s8X>@qYbC*o&h+(#<8{mB|SQ^?+T{iKa;!UsQxI(Yr_MsSAuk7l&=-iEf{;XjR3Y@=Cmmr=IIILdagY&kfWJwpULiUIt;=cY-mquf{L3AIh;H;dBAj@4#SbD1{Smpz`S!Zi6|}`aums@yw498leK0jwy2-G#s@dQC2aE_#r)(MhTSPWLT++ICTE;e%Ov=E17#9x;bYL>Nze@IDTZAO(L!`%nI|AKHOYEcCZZU)(sDAo)p<GZ3rR?*&*eq^A;fwVR`drf(~<W&qDUABh>?w?Be8yefF^28_`i@E749^Z%S~cJE}hzJquj7}E&x=nG|W+MZb#u3oCh==rZxYa;rb}1yNyqy;O_;(U>o60;mS?iGuMXT{noiGv&1xgK4^}qfCs4|m?{8MRxW%4Xp99*wVi~h@wSUxVrTBiP!lJvXI}$-aGNQ!z!Q{s>6hz5)1F+okZc5~^kfj>P}JJ)4c0p3(Kb4h<DUo(6gh2jBijx|A&d@CQ!Q4x7Hj~mf}tYyn%wg-du*zxz65K|6<8fwRlcDlK&SY{@G#a1Zf*;MIB;}0Fow~%B#r2xB02%;*fH>qjx(dEY3L$sV2&EZ(T@h*8!HQyPm*ijXyD<^2HgoMeuq*zp(i2ZV4taJs~cRLj;=AkUI8Mu=(bdmz5R`Tjgz+C8^M&@ph0jiOo$a&hUDfYsaBV6LNjLC4ij$nqa}4{Y4Y(%h=$xKb`(314x#Tcb3GIU%j5>2bumrFL6hz`oc5L(EaDM@rqQ!@vEeLp(OOpOJ~3N$@@TJDM*Z*Hd2p$&O>Vf;vGvcPwqBm}@C>?PqrGW?hgnrh!hRObQYcX0FEj>58@PluE;V{_mfKPzrvwbp#yjoZkw~bg63jgV@O*+bwZ8xmuP#iW{{&Orfx04y8DKu-M3}IEN0qn{BB_!&@3j#UDrl{|L!Z)Ml|g=8^`hyhRngEXmkoSamXgJ4Rdy+i3M?$?OxZNptU@7~Nsl4H9j1iUVEj$HAg4=Jmy-)Z4581W3{piRbzKnk0kfkWAu#aOZ6zA2Dq%3cD5#oIYsI6M@HALqpc-W37%Gf|DsNP?H0s2HiG5o&r-=}+rU0t5<?3DljaH4)Hwx#%yDon=ZiSYysM!G~yQ0)VclueT>$PKcUt4(Ca@MM)KLuS+#;S{4_}Vu3b<pvG%DSO?r?5kY`|{=#7>=^RS1CP``3gF<qLJSCkNvbQnN>6Z6LlvgR)-6^zjHE2??0=Zz5)RMOV$_}UPKR3`Aps5G#Wf95bVO!r%v2HGhE<9HIOejuH-L59?FaV{4Dw{f8E@`zp=n2^O7L_panH6_}cU0zdCk^N=grnO-(!LBA)e*wbUz%o1T?=u|(!V5if0`Y*dP@a4(vVzh?i<^nPeX#5F4k+uN=lBvoH_eRmahnWF{{&{y@F>jBu@fhjU4WvD2;K@kppV%C@v&%j3b8%`n>!g0{)yycy30JbK&5gG7<8DI?`3zg@t7P1f!GfP)2x4H@@qil58E5BFAK?gd7GBG|@V*nnGjI-qm%O!c3f8liCK+bW}vjWQn><T4zwi^4DSw}T^5f0IevGg)hkA7tN^Zr~3!*Nz<d*Bk7*J*{Hs7`b9V0E4-XQ$c>-;CI>`3F=8fz${>3HX@sIP^bYoipdC%$@H>WiKjC@}#Lsd)Q$CWd`(rXxx`N%`nb(hI?5QS22JAg#`|ldh|d=Lb1^!#X&?Ttnw5>y0fXBc=JIHD&usQawH)I_r@k+1&myC%W8@Fkhqe{%?G^hOu-C?0%T?1?HK?o2tvzezn|ck?6>=B?)jWe$xjA-0~riVcxc#MD2(u7+uZ#Pjfv4`^?*V56kv|zzUL0a*~qBYl-g`eLanN5B(I#H_+g;>6w#Qq_B19Uh?j64*D?r}YF&2l&p)6G4ke`wX^{YCcPH<-))MF|q52H8U^k=#EY7(}YARbnU~v2C=(=WUE~6`SXxCKnogrQn7R^#=0%0wh5vZ`8Pmm;=r`^x#vuI-Vhe5<%Vhb|2b*J_E7=26~d9IeGQfI*>4zoEa{YjL+!=fhG2rnF)LaKgc`}T~BWZ(#jzJd!c(dPt<XmCzk5OK6BP>=2~;&&vt0d!n4{E)y5r<MJGhrV^5x4yD<7<Se{WTxh$Bg2L}P&wyF{n_moihNMU$)$KDtAnYfaKwX%f1V^Ws(mSG=b+?t%i%gdT@|)act?h!5Y^e4qA>C&r8B6v&OI4&5RfT?h&t`E)ae>9Mm2x97+n!3WnSCER{b3ow2{p#hSiyqz=GCbUibPPaTf0oS-S{wsX^`|HE%g_1=q4mzo;c>zMDGjVcr$cPb;XpAVjZk@v>UM<g88P@7B@v+>PMGaY3<3hA5~w8^0F$tY`a#hJXy(Pb?-*B=TRrVvj(-UigzBeIvq%K+`YwN$6x4{zWqzd@vV$Hf|jDPwl0(mW6v9-%GIrjAQfufSjv8AUy}G0p|O%4tC<`8bi1^v`PBhXs1nNUx!g3W^W>@Rjj?mUBv^SU5RTe5=6l45-z=*gQz(96e<geC&(LQaR_@B>U^Fd_7iZX(3+JsK+j@k#{e=v(6Ev#O#Lm*&%;=nkHJ3Nf=Kl(P`%1rR)pn6E$i8lcmdC7qF1gAskhjMoV==mLa8_~iae2}QeJ+!@+X#Ma{jiw`JrS*+6t|>=dGuh`6uUY<zPfokFv%(Y>G8-Bc#G10u8~>d$=jDf!W%A;>;2bPV7nL&+Ue$F~7A9-z|57J*)9TjlZo{&+=@;(t{Eh&LNirsx(tS(6^TW1X>kq=u%-TM-~x98UkOlv75_BkXcLf4ZjX@P~Y3c=BOXSELrT9kqAQrH=}%`rfoVdn-bj<{b2z1kMK3)nd2kR+lJtRYk^~UYPxD0F-CuQ+$+$(pz&T8=_iqi3pV5r?1J3wz-rs}O{Dw*#mCEo4&4t=GzPLfktvh9hx7AdBm-QX2CSMp)_gb-`9LYJ>kxTs+e=K;Mpr*C@5x}tQJG_1xqb;*i@UApwMAk7(PP$WBxG@J`JvSpe~j6osj(L9&LMWIh1J2Kf8a<tJD{x8Iv10>T2^3!)CXN)-Tr^8WMb8qb16p0Whty{^GKLT3%GQy%ys_Gq=J<xP{pM)LmzU-f8uf2*W2X<?`7sIbz~e`rHE%85|;9ab0DekO1nTJwAXgDdp)VV8;3%WnD-RK$7Pzt6kE+KvhJe-c8L*Ye6VCKln=Y)3TT9AHNc*_s0@AwgzAAkD=)(5X8NTAI;;LxdWqA+A|BM?*cfR5P9`Ks5^zLPxCJXHPAN2(c(==ri8ZmNGcdu%#nvV^nwK*KM^Gqe$=`ehL(^dEH~VUfSUDmU%U?N4yAw_*mUZu9nb1o#;|tQ8V(^?2ho?cBl_{3K_>Clq#8&^XIfk6*Xo}eo?O&+%6%#=X2&UleU9%40djtl185#vuGeqeuWXw-Md8WsjeKoV%s>cZpVL@#71S43$&>~N&8BL;;p&m8z1t)0kx)3R>*LIWsMY6}3AR!)TzWS-gJtYq1)zX?+t*O~uwL;bdmUh%6?&B3nA*oy4?Eq`JEPt@)zOK(%e5`P4w+1Msmsgk`^TozLv<RX*7#4?JFEMdWqL&OVpm;_l@Fm}AlV>b}<{p%78qUC|`V%xi5M?T{(L?}XgI`Tr$t42w`UV3q`x$yX7YHlD*{h0?oj8}BNm@Elm^xY8+gW%$U}s?5DDm^^OBMqwCzBBZALP>Ng9Zo%4dCU5SY8~^T=WV6mB5*W?sZ-EGZw^2+HZ<4ReP2^B)AWCd<z^sFi}1m<1a{Abe$b?d}sEmC^v|GJOBae)}_yczQ_@#nBys#ZZ%u8a3fYJS<vA^aAEWf7~)VE<+|&7G%Udq9w;d_H0=lum@Qyv#4<y{jK>p0ZLaj@tcjE37H{nu@9Oi|>Rt@KA#oee2oquU+`!>_lQO=S5ge0!q}R)kkD^v9M`CD<4F5rw@d7rr)Cj23zrKntr&qAIv0+WMoEK(VHWPQ;^~0M9sg+N!IpSu_383J(i4k0H@S&1N<k_6N`i?k@;azdAUACY0@|g_gNT9H=F>U>GWgknmqZ)gx44J5Y&F{aF-p6?Hhc)}pQha{6aKn=G%&MVyCmLw%qd@B>RsT;ZG2#5X6FuCYd(#1CFR>NU)*_s@FD(PWX}js8m+pG1?rc(2%<SM$*YA^Q5tPZU!iYI_)V*5f3<{8l4Hxlltgk>gMdsky`|o2R^4;T#*Xlhj&M9SH9eex^lxA4sM#>wp>1avHg9OoL@>2*xV?)*l0|Gs5=kgw-@Z}uZER|NkkpetH%z6ycK}<aF{D(eeAk>vTAh}Y1y8smOATfew-H|05hAJ7OTSEPP+KYpv1NN{rX;{*s^Fm2oFkJW;Ezad%RPg(aY^sRV=1etwpZ})R+=h)Vt&T9A3%)$2XC%``8ZT$QRHn-z1up@$KUTi_YWx}4xnEO6KAjw6!UyEYNU;sj8oJ__(;P%vrm<`rvd7<ul~0(QB$yIh<Gg4kGr_E@J!|h1MnalMQC;68<r@uxj(^M$dUA<RaB*QeQ-fJ`W!(DEk4jt;eMkfN<Rd+Mebe4DTQ<4b2k{!rMy+BloHg{|DUh?5s4@a+|GxlI<23xB7*wJFJ;|m-+dfQNvL^n-@MTAao0mRS7`LKiIiQnhF~5M+E(*sf6KTJ*Xne^1Rar#8iH7`oTh1^`>PJRTSW7J9maI?}iII2*@pGF%R}e-vKsYX0={UhuX$2k#kdf6^CXm~ztF0ZX;4Gt^pq@odnR9Ifcv>LJFTTi4DN;fHu3CVuXI%>#U9>(*yFu1ehZ9aW`n_8MHVn_*_ffvUAo&hKNM^&ymK{TJ%NH^wx~a1v<piB@W4lgtM#41pNhgik0bCt}RT=2~56QVt<ZhZ3_yYr{*>unh5D(BSpw+$#9B3ggPKYV&Rv6g)GF4Wr`f{p$mPG_)mP-oFrInP|(?OW&D+uY#T<`bLy|tqYOL#6Fyu4~N)`C~$pjxh#3&NSA_T-@gy0~Bz5AUWY{OYaK1xFgRB`8IDqK?ArgMT>n3*bi4rGlro!hD~J^NZ!oVqvV*C7cK(b0p+=B6iej+rv48qhDO1X81VH!gdH~iG6Ot_#c&??ZZ<)bXaKhtY~4dB$VzzvgRhQqBqIDRpXNi1^AE(sj=}$#cO!UhL?`ugmf?(z|$Vx)PTJRygv<u%p&4)<$^bLiYWHrlT8d1Rv5!E+rp0Z)+F|cOZ5I))z>OS_CmkY#x<%wq;}J%YJga*?OgRk)?`O9^%4`HsbHw;3{0v7es9Z~BL->NxaH6PG5cwNgdK4d5PiAevUrg@itY^qIzj~;{)UU)<SRI_pzumG3NSqTS;f*B7{4;rU1nea5a+m|>Ul>3eT#`3YFraKn03{=<S^Kf|3aonmI!@%4S9g^ydq}@9&Tu_R8!$S9V$VnqiduKtCZk!Rl+wO+KZ*{?Br48SnJVgJq0w04`(7`XNXv>7V(_SfM$I|P|#NHDjrNJPsahoQ#`<AzyWGeULlhH@5?o|j4J6@*MBkrns0L0heS1F-v#9#0wX+z==4NJMk1TLj!|-Ov#sulG?-da<6ZnpC~2xMhmf;$hk$2^nDT3@(|XFX#!~IiMe@gE6kf{sE2}<_Wo_!bZsb9$oCF@!Ab<!q_Ng+)&7yUFhCDhr@W?EG2B5#Bl;ZGJKJ~V`Bo}w!y9bgLFDXRzd;D>RYb?qu8cJ=nyLZ|nCL;3;Xljt*e#du0`!KY(KudKfga#_^yyE_w<wI#Dx9<Ti^eu6t-&e*az<Z{Qf}3)Rz!yY3(vn|G4VcQxy(d64$&bU{+6U^QJ<p5QhE28}|Jg~MKSRXV74{$;TA$gAFg`(=sBo?BDj)Bx|DBKl^(PlxaSY<dKO;ah`|*pb131u1@v~jX7%l+S86>TdR(fy`37R+<pe5HQRKgnllVuT=eo?+8IHb+3{7K7R@*^#BK1KyIFc2DWm=g~0Ygs%4T+d1feHJ(;q6ESPj#j)1lm{7&o@lFk3}GlVV}}le7a!dqyWVn%{JQcfb{XLYDRg?4MLw>(H<6oI1}92t9zNgLtuL74wu(FdhzDVlI@hZfL6HDmjoY*uPI!8DTT1NR`G3<3L!<|)SVOf-VqP5nO6_zIS5wG^Af~~~9BJ2u@AK0Nfsciadwb1BWVUXL8Ujw`Al_vNc2)E%i)3R|jPW-I0`Z-bkBtcb8eG0MO`iM)x#h1IQ^LZBq9@W(WJK(G%72<103fICG<akL;Inh2IrqDsf`GCC-AMGssbooJ;14`=Zeq%QO-`{#A!bG#4wYnc-RW$DL4(UultInGt)=GXJ_9A5TU5I1I3$XZv3R><Rn;Sk@6ZgHtvKJI#?;&r%^eDjw?(0`c7T!9AY9JtP%3?fHUA;de!Sj^HjdCRyDkgJf?*4JH&-86Wbl+8SRAuA^(T^aicw!{u_c6(Efeb!H)G!t-X5Xv--nusajUrfjHpI|qkp~tV0@0J`u#0m_arfkks~U)z#KfUI&BK|zd8Gv4~AtwE1OC(M7)-aEzt{Wn5+Y~ND;Kb2>y$F(UuMx&M}CanJe66N;51)--~n?2SAZ-jSfX|8Q$^OT(P_|i;xQe<)Hm#3RC;lX5QYrf1tTIBc`(hTHfEnG29@9)PA<snpC&@fl+x3m8F2Id=Y}CXjCjDUSv!Ug@pr6*m|VqqR+_U#AIHK(U1v4Kl!Jo_hDf&@ZkWRA`QyM+5fSLjF5wgO?oxL6F4?!;6gt2C59De;;1P(UsJJrJwpopi8^BU?w;0Ia^GeUZv43)6>7exd`E)T*^n|J$2fn#YADV{SKk)1LPb;f3IDmC>>SmVJcxJA8B=KA$@%tXTwbGnxj$Z*S1UWc%9*r-26PSM4&~a!XnV>}k!U&-G!Pt5W6{Q@VW@|yRtONhYQ7qlhWuT%lg(}8<zUO+`ma8cC%1uBSh%>&{fHDs#*ME%C4Xxzx|YACQ4ykG!gu;>@LN^Q3ehsOGhSXF9fc9{eCrWWXwrJUDspnW+U-wAd5TX;-!%0;g#`KK7Te|Nn6s;q)pwIxI_ijuekQye8tDQ<wy6mn0=CAX#s`-R1|dtWAXRSKk^z>646Uf#=ZNXmlqt9iN#Bp`_5S00{AdzL=%uK4ZD0)55#3tB>|=vZ1QJuEnfeXU_WfqVR$-d)^fOoPEc}1p@D@(Pnbb>O)+XP7PFhs4auFjy5N;zea+EKM<20k(k#Ctfo@OR+PGZ0f+B@zaEK0;81!ifc{0D!u9P}TnbKKAjNYz_9B_g{=G?PpeS4&3l$|bm%Ap6DxcJr@gyK~jX(gT9NQm>CzCYMoFHFcku`EYguBTav#Fc2-5>mEp#Z<ZM+Fd2wg!58Oj3TXqJ;!rWtVeE~+{3?G4$LsLbABf3)wfbHdlX2D0j3&A6{)p1RFrPOOc8Ere6a=&KQd!L$y{3dSYp(f{LtG<F`51T?izHs-A}70^Z?&=)Bv2asy>dBoF~OtV5@;Gq*vB4_ZuPGGk0TBe4SjJ%4=gz!)Wya8#}N@_F#jI715t~_k+hjR)SNbzy`whRYn{j&A%VZOoe4SB1l;zTu8x{yRQLsSfMYZu4$fFMY2>yj&<)UbAKQvDB|g~CG*i93fur4%bIh|)G6x(HFjP@Rcv<L*H-oY&a2xG_+orT1Js}WNt`xO=B(QPzl#qxP_-Gv#@wD;APBDE+HHJUd^12Fc<v4#j+qSJ)#=bg*WhNX-TEan&K`iF9$CvD)j)=Q>kQ$%UCrLKsj;TP5l?RSAB}a=1p=6~JV=^0fLtqCG7lCimiRPj#v|0d`2fT_GweBAwLb=&(WyYT{C>EzT5{j8l4u<?H9)K@2ZfDA*-07*p6w)3lZNvHgWV)4SX+{@&d0ml?5#Pr}?XWd6;P|IPd$M_n<U`d^M%G|GyLS=&1_V@~->ZNIxD*ESrshVA)5;y<q!N}_&-!E%z)*!#47<y$xHBU5e$L#HDetCrzJP4qf|9`CfLtR>8BjQ}ODLE=4wStVRfUHIwh;hrn4Lev=(}q(%Xw6KZi}lNYP+}Mp=I}$|LU)x^o4DYTA031RsoqH{P&F)AQPm&YVLHfd*S&obi4H3&~6aN;0u3{7aEO+D3P(SKE2b;)jR($KrWAn`X5sw07s|B3?YCjc`NtiVbxKpPLG_>F)rvq=B-?llbyO_nWn``287=Duv7Sq(qZ)mJxt#a|4ry46l^T`N>{D<IgMwTTL@r9+=XhXd3z0+oG67~V<U`puOvUXBS%_AUuXV2R77;EfWrqVMp6Du{K>4wHi7&Rd|8|=Uc&g`tZDWj^G!7|zYw~r<(5=1c3B~P;0ZABa-eP<_K-(9bbZ+$f`nRwS|DW_BkdyO_GnSqv_!`*y1-*DN9`DZgU{#K7<>(`#G7JyWxox_1UjmWaZ31~+x6*qpS8#xfTt1RM%SzrbSK`CRL|;BAtIeOs|<>h1(k-1P~$c^p{In!e06Fp?Rwm!!rWuICW-#PPuF8?y6OvY693me6NG@n)ouJ!v~32QZSd5^#yQrKs7j6iGjB!Rmr2pkmfoUdEap*5??8){YlbH_BoWYA<=_?bFjWe351)Y=3ihXq2p2F!G$NlJR6J-#+NZ3PHRe~78t<iKz$THRxE{xxL@Z$9D`c{*zC%O8qF5s7Gt3)C<Oj7<l-I79_U~!GtC$K?`&lN1C5L6QJi@N}T*6qzbOl_zF)@vkEZEHeO`$xQ@{m<c?1!XAJxe<+eI?8bt|uX1WLP1V9atik)lW3bf{FhXc=kIx6~yfL9T^F~u^&QnRgDINx?qvyzY9-Cv1WCQ1!`6{00;?A{~3Og#eG#Qro!idLw$cOQ$_aSc9YYI>k-DS3STZfV!m<=;_Y$jn)Slt5w|O3;slI))j`i~0=sQ$W%+xyYmcX>DHo{LkY0JO{2k&bJ;a4R#0njj9A_ti3Ku56xoBH7h9mf9J!6U!->74!Ly{%^WN7orGJb3#)21zA)TE@53yr)u?Eq!P0RNDGz~N*@s)t>k!)ILcV<|LxUMB}%IJ>EAM(VO?$C@Mdunm_AbneK0hWUqL9!9o?pmw`Df6Zk@8TzX7?q%1kvF+BT5}@Hp_ySo9FH41V@Qnv`)79C=-V!v}w0tBQ*r5AC-`VZU-h>2HEsoQroZyT_$LhY*nr*zKAw$FpJBVL}a#IQ5G#~sMgqyGF`$g`_YafT6TXi*dKxysOgv|eCqZTF+M`2|sn}2C|JAY%kIWYTHwG{8<^D8?38^KP+$4seKZc6K}U(oXFiQwiBR*H1MhY~B#op^xFJrU}?PJW35QO#PniurPumlK>(>+L{>;22F0fSy^Zm_GX`8(9v*0cwmV-zJ*Nlz0$0t17e9;NTdtH6aDRs{#gICN_>=?QKT&eiP5*Ny|bc$dbyCL_g8_rAn9tVdLhHII$jCgQr8NWjx$DfppB5fKPFhvGgKoCF|zYG3$6c;}uaOhe$Sr%Q&713gTY4ao<1E5&)e-lN<-nKW;RfFlNPqQBgZ@@r*q|ZPSwnpdLmJD-+n!FT`A+1zaS0+6&C0_XdIkx!H)vc)z{mq|S4J@{|V6Tt;wc5zW)bGFEO~pKS;LmGfArm343&D{QTbC<1X_TzNIjVQC%G37p&J$q01FJQoRm@d0o+$m2-KwF`e5mOl$#OK(&HjBqMyO3AQQJDC%VZ}H%*sgT7_z9ev<nbDcjz`6@HxGac1JtY+=(R7s}-*wa95&36Y2P1=!kZH%7&8=YmrUcuwA^swNGgc(w-xI=L<v-s8wRKTEi@Xs<RvxQ;35?<e=^Ej<{)zSj3WxHQ?&&XbQC694_XiY6=hH2-t^)$guih^ipp-rK`kcY^Owf<HnRGoi-a{nO4;UuKNq~j11C1k$>X-ZM-~TV<q?p=)F<+BN-Wn)O@*7-ozOJW|0cZxLwCcD@>@7DpIZ6zZw5feK2X-GN2E`yWZj1QcwqzKdhc$Swo!dHNfT&TfSALS-9pt~>9}*rXX}0CwI3oe@3Yo5B>d@Hs8q(pIXcGbok^83Gmm{S*R0}oMGYmLHbbfdUOQ5^lr^XloK*9=$!KLQ^y?d15a<-0<=$QyKO#Edzo{_4FreSYnvg417=25r+hCzehW-!M$+f{8bu`mt74+9-zPv{2BCcGOY6)&fHkwszxFAo++xS6O!;p+DZ5h0f}WN<VCRhI%K2ao@vISYC<3>D?@UQeD{d(b(8BxFd6pl^TsqwXDZP&+xry!hVJ9!a3W=f}_Px?xtF8R&|z(@0XSwgdJoZ@8F7?VLqb#17B|Rt<NQ39v0=Zss<AIw=90Tz8!?dVmyJ{=hyzqm(||oqS0Bs?FA9u4%m<<2b90<1KhHneSz_aQX0R$Ch&PwZMc?JDydFRCw-tXv{Y&dtj`9gnrB-^|<=g!jBkU^?>Q-h@Uw)oqyBeA=^j3(7Q9Fmd2EJ|HKEw%l}CfD!4d2zzKyS;){17V_C~Uw2QxJ8cm#FVMNb)&f^lWvmba%6sW&*M8Tq<`Q&fykusUH)Nhsx_DktnjXIbVe?&(tza_t_81||i|5fCx)e4pNCiVW@DyHVQUPn|;_?=eltr0U%?&LHFpBlr?Xl$o5`f_!fp}25I!NH6y%ICH5W`{w|FVF54;tx4=6DrYw<~D=F8Ufyy^6k4SGJ^JPC0hDNEh+yy1z+7Rfe5dMdm0gl!*T6pQO3()GnHnL1|utZXRn3+MdTx8?kF-mi{g{&XfMO}pGreqkPIi*Et)x4m>tSvQ1J3G%_;t=#t97&LxE`EvCP(jOkI#K*B|oYC2xax)g>xFCH7zWy(tzgfySvO=miT!jQ3uY7u@Gibt?Ztt5d2@kF9JGetkZ^L7=_arsC~Ugv#}2Eqn?!F(Ecr(%3L+N<KwybQySn);^M>kx~_zyt|J?G~L~J_ep8whdz5(;M2rplAA8vgJXhIOLa3IjfCApjp7~*gF)=GSWxicFu~8YYsdz`Dz-IfVe`xvoR`GJ9@7Lc!#}mbHi6;EY@|OR7DBoe?WfrN1ts)_q%mKH#}FZfxDR_&pX|20NTpSKSL)EEwadahwkhShx6sVbszt3^Fzv@g*h9~_-!N+Vu3l|vX?+^@G($98bwvh5?J~B?o|%|^Ab$k~q<h1<AVs$MK;Te=0!;a6he+Pb6axx#;(3FROPfvjm4d)yGWE@JEN$aa{LrPT9H8{E?9O$6Spuy)hRr487$r-MOQ=k_#i})kQ**D8naVduD~FS_ZE+PCh~8Cg6r3N$pkPL!*Ue8}BlqQl&)=r&8=)P`=7gaSW3Q0@=wd!}+KU&rZ<hkk1y`x!jOTtee>UtcUiS@6K=`>WjxgzBZZA(rne0+1MXkv=tU-Am(DH4TLN6pwHKq}sQ7eUCkn|Lne~E^>(h4`OzI-wTR5Vwy@FFrrUXT~7n~$*@*+R$7@{ou1D28zSthN31D`zlOy$cHOnu*XcH}#`*!2+hqA{?&lM(x9xOSRnjg#a6(!?{^R&(YHvvFuhzX2q8PJOI?l-!M=Qa8pg8Cki+E1z(;vBkHwrr`8rxc^!a+TnKlU4n^75zK`mm?y$Po73W8Tfy~F>Aun{EUKB)<Ofjs>-1i_+S2D`5y9;$~arbpdA+)=TS=A-3F{@vaT~6im?cynqrd9mp2Q^XBaOAcK2I5?uvY2vsE0C`tl<Uh0^4V#4FQKRz#ZLv10)@yT1Y%~_smDG3d~i@ymfLc58*{j-b1wuExR2l9CG`&b?X7%}e@-*|d`pcY`k>hZG)RXHQ)E}%+D4=}cfX;<vzUqJs_`PMVBcE@AkAN!3R)10rr{F+mdzsMDb4^CbLcbw37v7b5L6tD6cNHmCpsAkh%gvsc_50G+wU+BNz(I>8msh>RSPvY@NsJ>;erjs<qLi~5(N|ZWte7B<Io6Xfn-&D(_ciR!#6fSMWB(Hb&3U{2p3DRDyCk}z$JABHA#a|mm7*G!lSLVZ5dS)3J5IFL_0A2eqvBPoSq(N=%1%`wr>CHYVrOM#jHek!DHj}BDZpZkS=h@Wd2tyaG_D8%$GHAp$QPAc*rxmT}C+MN1+=WXOzJ@o*n21FTtMLkRQ=tScZi<%S_(T<=DLA4D)4GZ^~TYZ+uT3t^GMo8Jq`(-$_LlUYE}gKAtxVn2uxFkq1Lzdke1Aqc8_&B8cfE4I=QSSsb|4eW}F2(W-(L3P6t)E0B1f<*1#>8q{p2-O`et;l4;5oEeWe1VvdxUz~>$cwaKtSITsQ)^!G}3fFlWWfZ_j@q|^5B|M$5o0N!E8d)j0D@4QIt#YVz1wS6UD+%ks+yC%9E8cM8r<~I|55vf9tQk1>8YazLi%kN|qG1Wo^UOSp;`^gWm{hKVD%k+#0gzwlmsgf?15lzL4=QIEx6L{V!qlJ%z58{WQU)=?MtIBPzDv<}2~aF-Prqxftfu@6@xMb{F4Q^mCGX4wLH42zV;U8U%1o27@QCMr7<4zx7^7w(By8S9C>vUv*3i+z6_|*01UU>C5-T?oZPP4h$|-Ru7xE0EkTwubB_J#)$f2Z%Ee5r;>cUQ3=lgh0(-8GFDQ&HmJ&p}M7xeiiW)E7~wztLbQgGwvyG&&F2YhArimcf-dXgL(;tFqmoc4#YxE6{HTUVd{lHzcIka9m}C)bMoq=+)9!4}?3oIuPi-G)9wPKBHmI>^wuiWtH;r0BQ_9E>Do57*)M`KHxN2OP1;Efjp<0VeFfAok?Bb{6-@kD6|!Ihu1O20y5@s4^TH0ZGMf`*NLFG4JvBt0smxz@v&jqs||8K-J^2NIMl@Kc=Gk4vX0$#mD4_MRelGJ(Eh~78*q)0iY9;O1EAGBn{Y=^iNL!r!)x-=Ij!?=a(|*dX6l8G^Mm!4H4Z0CoCn#xBk3zw{%0HQ;y3I_@XO_J28-J;^_dA3kn1Zr4yf_K~wtd)NP216;eAAvU(<FhMrDuP+=P_n$p({^-<9X@eDMDiJ^*RAOKcNLGdEPI`^z3nj}%T&RZwtLq}mw%v023-?h;AFwqj3HE}?6XYS_3(F0?bq?!5C5DH0Qb3TyYA6C-z5XDkVNpD?cpBOlKic~X!xjVyUrZ0C36=g*0Xi)L8rlHHK9nI}W02~*-5+aE}zvQ%;^Zgd8dJ1gv>sAUqM42P;3$uY9F1Q)9eC0TCgb`9vLt-Xr4ur#njeW|uv9nbFt*a2N%tNHrO!&V@cvT~NIzYyc9&U>G5}AY4N~Y)e`>?jqO=PN0+mVLFQZm#<T!XpIzU`~lS0AsmbTNn-$mMAh$%c-Xt-=DdAp&hlz8&s|@jK8AmQR%8<Q1KTST0~{pXUo*U{uU-F}fIn3R*q24L`HE%f$$z*Hp3@ENraCHD|u=Q6Kgg218+6I@0O^uO=IC8H!<I?vW{FppM1x&DP;etYZiqDxfGS+ynhK)DxCTN1I6D_ep<xhDx21sCc`n8awJOp~0O!Jk9S8z8GrbsZ_&@bjJ5q-1J_q^f%^4aIC}G7u*S%fZxAkcEb|psPY9rG=V@%eHy(;{$p6s>o(LhuoGTjw`APb7aD7Yt-WM(bHhJ^4OYUa#3hzZ5UC1+3XH?s0eZ>2X7VpHy;DV2CoIs}v(huU)~~<rhQysTSW$EDsNX9;gP2JwMd4;_&_%%gbj{<?`*6%N72wqWLdE$+hF^%iU&C1w9WSls7xYkw+j^hw-$xzi*G}Foyoh~ykbmdUq~wmrnQ5Nnv)%yS{Eh#LyWon2#Ec@m^BY72w%{dMViN(1;+3FTH--*+HDwuualQz?@g~~%On>^gzj|}<qTmgp`ee=T$I6M(kT__9Cxbly!ZF3y;$lEcqUO|?<~J&gDqS<y^i&`{Y$I3CEWke&6M5(5q``k8H3bJujk?n9W@!OK++9N|d01dIKscpv(BDRcW)Lg2u``+e+-Ru}axA4iIyMFtgX*-Bgc#whXPQXlwDDXhhW2%v*C7~#Q%q-YhahX|j8JQke!NYl=}M_N0}_Rh;42uZz@@=Cc52a4n`aZV)cjQHKQY^am!O@!^aIER_IR1`=yijWhV9_`7di`k@v|X?Lq>6B_=I~bEJQ;gMdH_$Lm~902~ED1B7J<8ok$u$d<DRLBvyiEKXg}-c&<P<;$59MjXA9IZ%!h+gzb$VzEy%BY>Skb*Lx5-v|AhbNdrWh^ljK~oktRW(HY)=mq95O4A!-I8%C&2A&ctmq#6LUCs0N9i))9>EdN6AF0#E(b!p!M$q0w+>WJ;9mQ1@v-sj@0+n`=@`tbZ`=}Mk?Vm$`cIotK;`IKh>hzWIfp2GHtp}EKectmGq{)+?0Pgr<M!(L1-jh}g@4|^zuM$nN+C!wZ9I^b-(q}5-Hg{*Xi@P%@2<z7eolJNcthFm9f5xEM=;X2$M=;Zw9u6^z%*%yxaiJage;^iaVAQ$UNX{;{I3a=smR6%L1kN((!_L+4CPx|8Mzy_|y#^os(;>SRU40Txki-tNZKtm(GQn)9>)UCHckm(d0CCGE5@A@<bVX*uRAH)dgd)ZJ)Wk{nv;L?+)K8gqBf<KKbNq{)H8x~a6>nKcW_FpUj<*2@s0VGYorP>~lEd!f#G=L@L`O$ESaE;UVA-xf+_HVbowElex3GF!v@R1DW#3#purt&ysXp3}MvQR+BTOi{@v=kl07=j8g*HOA}B)~iGbDMMY!H?j8Qtmv0U9Xa@DDVD}K^Mc|;!reWrvbRRE$)Brls?1K;^ZgiX!$|<bXwf+Pj-&&C9l;8)U@ViGqUrL9_6uvL<Q82=mQvuhS%b_v4Z_StKSYvPwE@c4EuZab#MXl^;o14c_3Q>170oM;{%~?aPc)qohtth;Q8b=1PG<Zf^++9nt2ZsXa)-*x~p|nZr$C&tRd+k^BYlOdEy%gE7sGRyHpM)ZUt;Q!WeB0OCcxX=i&~%2=d&vqME6O{ftQG?|0_O@t06)<(tssDt%I973~Dfkx@!g2nr`{YLXqrFK-Q)8^xPw1?(E$P8bTaqTp;F=<+BXo8ryJEwEl|ZX-8^00&I6BL=i(nFp3<(bF!u=CBhY=?<ZHTcHC)?Q#v_&z$Shq@gozHe-9CjWiwdM`&{g-Z0G{s`atk`5L9mO=q|+-D%1Wh~U4gBSfC(a_2k#h1UFDVS6rO9YNpN212&%l3tUDySp~s7ddHV`##1-4rC`|sGmW(9DwU_6>h}W0<UJtV4<89mf+tNU?XoQABe1Qb7$CXDU4|~Kf|$mVtj1~rff246Kc(kea*EomP;F#TDd`^ya%B?7@|%~6Mh%yBP;V6nL8jo$9GLCm_zj>quTJiZxGKQzr2-7ej(?MmsqlaGS8jao+W;dVO<i;$l~|zfs`g=l02se_-X8pQ+jnlWgAet;&f|rMj|vHe?xcQ{8h~B9nS{lb7lO^WAAeSs3K5ZRp7{Z1u%A+wT5SV3r7)^ujpsV+dRVox=g0Mn=+Hb-T&>P%BwWhPWr`h6(Jq;ALDxt{W%YRid9^%(=`5S3=7YkPkw;wuws@8k@w3H0`lJc7mU9{&kp_c=zbSDf)if*^NTjcztqPBa}&IFu41oiTn`eti0SM*;Ljpo^v!|Hw?@jujuO*qve!TovS5Do{jwcbiADsONX~zE{sA9fKlMc+LsuF!iuw1sgPx$&`xmeW@^{=OF7Q=C7{Ni68uSA*C!G&4_}W?yAhXs#w5#TZ_lgYU#1tSkc1JMH6Ex885BXPQ4$Hi4J~g-oQ60jjDqdF1G_ne-$T!;Vbrv5wcHj2rBYx!n9YI6we(-Fxh?RY5{|3CPiFF<uCA*evkyrtJ3Geys!|$04hws7vf&XQr|5S^u#}m!r6|et2{zi=Od%~>tAzXLgVBA5>41Vo*j{ef1$m?k$(A=mw=fO~Ko*^^_QT+O4F7@;|3QAx{l0I6?h>*-r^jxzx9YO{0gtK$E?;EVIVB*29qk)F0F+A_j=H?Xm#kt#xuwB|qHv=Mo1W64v6ZK_Og>QjE##X_t{4xv*4IT*4k#DK^BqU8$<{QO3-d{}Y2B9NCo@xCZbG|p^Wj#Gx72Kn_V`7FAR@`(!8LI?|mFXT{aSYrlkSFh`xT!lP$oGKsicZI<RApA}cHPRCF{H5>HxdNsCbr~}NJ2fwF@1S%;z-`FqHc02{c1+$3BHTkb!(%8SE)i9DC;{7wivzMVkp~E20i?GX4@Itc^E<AjcoT;O;8XfTNq-Z@2v@2rl#_U4K1Jvvvcab`An=pbH+e2AFO$4B`6ohlX^M++9iII3`jV#D_OgD3|g8RJDC$EX$yW#H5f-sqH5TQjTt4MHOAwMoNrlJDSy1(tGq)Hx~vMa!vu{i?~%W?cG{NwtJQiDQ0^Xf2aa2qIQ939!Tw9g{y@WdHIFfQGnyW!AT*QhEFFwhdm5nzb2kZP($z3~gqt!_&aiopklpV}$#I!yqoT4c+CiNLb%jCh8T>bp;=v*V0R8G`hh8ujAw<pRau^5PXJBF}t*3C^B<-}5@&OVRisSH735>K3MT0)NfamZP_b)5YWCYT1YedCs&9&e|V_8|EtZ4{*VUR-Z{S~fc3FT*i$bY{sOK{2qtSWbG*DPIFs|pu|K5!5OD0`@+*pe2og>$sTd&&9iLQ62HcnU4o2?W0~Vel_p?Kvh^`ngMPhCodYx-n|H<1RwmLlfMAheB&>>jU~87~<-Vx5v8c;urWZdJO*+;UMemGgPbz)xzpmXmxS&(zJmsvDO(qhL(@8#i%=su3L_X+mTXWAR1g>DXY7H2!;qxtGVOJ!a|o~S+2j8$|H~JB{iLC2YqDIcMr6Ep!doHn`P(PlFEg0rS5F|>r_a`*XRN#p;5k9YxTr826nd}exeI=zJA}6!Vy7Yy0MEgyp|t3qJ*djCa{iD95MQ;d&7$Zq|e=$1aWQnYnwc1CoH<@Pai%nK?*z4%)$6*UL(A8`i#M0uGtqGe^IU!_>tzxu~tWe9<auTg^@L^q*(u1aDG}Kkkirv5Y?fZZ=aYC*xBK`b2e$Hp@)jPs>(!)pT~l!7ebrM;Dhii!zuZ^6jG-Exk$Jfz?DP$lK5*J{)lLMXl{$AP$%Fn*#sTw%RWhzX3K+-w;yml!q+Dz8}ad`HJuXKqJWRbVp(lGlg!2_=A#PY$U62$Po5)2%4UnN1oU%sDI?i21xKWbMn<ag!YY*hwx$jZ${w}BBoKK`6aLsXx?G@DF${y*#`AM|C8l3^a&>WPejrTKAx_He6hd;8)tvr7yn${3cti%Ttf-nw8vhGmQwGnCoHtLScqpc52*GMmoX9U;pJTHl6VCe)+eQ2Awn|ey@zDoR3IZfaH!>(Pl9aHfTd^M}OAOFdC^Sx7$!3`dFad}2?@~P;NR9vr)12)R&nx947QBVbgnTa**P%d4tYP=jFmmBV$rE@M<4~WMen8*(2wubG=h#vHfa2YQwPk8MGb^@VF74eZhEn-0H~u4pOjpEUC0DJ*I+_|~M20?^coZ)jz7v0`%!WeJ4?vgzkaQYu<A@?l>G>p>4l9fTJ6rq18hZa_B}ko1h$1hBvFZ}V4GarKF+t1taK#6E2|tc_uk4fHIWr~-D!>DZom8ri?_3?6%3?*Kwz#??vJ3}_ZFFv|X^v+0+E4E;u3<8j0)J=LQjPp2V8*o7FHl!P?UsDaLx)Ueg#<Hiq<{IvaBM%ckt=UGC|E`v3a0M5Agxrka==>?QV@`>NU+wX3Z=n%x#TptEQ-xT7n2TzU!Infq>IL)aIeTP@a|F24{RMaWC6PA57zJqYPy67??_yX9%cgrQ9^o-3V((26kR=?p*xob44Ehpo^st2TUTY=6;NvE{gDC$5ig9X^&&QW4ou$C6iCD$Q7>-#MGZ6s92W(;is2Sk78b}7WkF)xf+VPvAbV8ry6yqRA)SV<Bxq==EEEEJR~|kHKC6J84MYca<-s8nWQ_kq960{3^3+A$yT`35^e0fR*QU?m+`zy7MdVvrc1G9b{~GK5Z&M_E1~j&Th5KX<7aA(8o<x${5ZZhU?WvRvhqIMx5$?0a{8t~%z+cpD<eI%oL<;-BJYAS%G|hj@Vp01f-t#=FI6i#E3`fgVUiy?)iJG)mH0X+pX@|0D;<FyEmA#A?73jc+P1?<t3PFn91)wwQE3ICC0Cr@?DZrUmin)J${O0fj#{o!(9d2_i3Bk6YHXNLnDTzuOHYZ}jYBq?H%dTi+Ef`plK@tBH?a-_K*U2&xKAK69d`!NBuAb;;oUlrZ-i-~E)$g~}^?0>qD}KAfxT47c>Mp1s+ijT`)Y(wT1}Tl0$tNUD*=RHgprv`qD<wKhtq{5UEZS^p^>jtKy|zykZ%KvE%-oN`{R>NR3}7M2tlE2_vgD~mc+GE>gKkjZ>UFb&=XILdK8^)vXaN2SM2Th2s}^Sv^`>@6Z(Sx@CDe=aS__0pl*6FpXu{^6ZB>bIxOEgIp&@eaK=lzv#VvmVl&HaWS9BFc*5BY|Ox291Q*3lkL{F?QqCa;ZEJRV@KZu~Dr_Q^0;39-+d>L>&xlK2tR}AaG3THBmKr2s9)4LW!`T4qErd(V{^D;sr&x%2q!L?{d1+E1n%Wr_aCFs5zcwly9h!LNFJ7dBfkZKncMGdwRL0;b$a<tl{FjZ<r2BT^Ogl+3-ZTt;G4O?hm8qeR{@D00qXs{%*3D16&W(EP;?{rXx>Xe;|nw}Bc;tJ_XNfZgY1hw?gofz`&cQ1ilVs2A5x2eTGQ&y&SCxz+QDDty_X#)YBbbbXpm<ZSj{2Fy+5%0JmNX29QfpEmdwCmWh_H5^pclxw8w`x?<S*a)TfSf^}0@&KB@+X|N-S2^3M;88RG~1BkCzhmr#07Q~mC9Z6301dLR=D?OuF%vwSc3hB%rkz%YN1f<(gm_37?(vOw`m`g#BAM>J`K;)x`Y7nxGc#W)Ia!kA@C2@=Q5h^HA1MeaN&Z?fhPwq+s>yZoJUKKtS(VvucE&=dlT_h@rPelcK}f5e|S&W+B~r_71gPx+Yn7^1a!84LC}Ay-%=#N0wGN5WV~w)(K#r^&H+9)fxkJ(aeBN^)KXppF=MXLEzS9OXo!@-{)oL)2r1Ee$x>wAdh{zz<-2p1ssOI*D517vxdUb!VHy4md`hRcE+Ksfw-siG(F;9#pVZLHS>T(B7cuV)zaGd$Zle{uSRn)Z(dzCh%rErLwK;46^v_~mpwnx(JGF9@h}jeOBrNiy0DtIwhR+m&0qb8)DphTWB&bTI&g_$FB0Nk~`+>s_Pz69Mi3lHM1ugHznaIL*VJ;dDF!@%Y-AP3z(hHnRyA2{*0#ef?58PB&RVJd|B!gjI2glRxSQD4@>MXTKLj_w&b^)tj&t1`uwX7gZJ61iH>U`SOUs+-1^h^ue1c3mXpQN5b--FM*rsz-~>Rt&WEotr3*k1tsLk&>Q5*aHK*pmvdvN!8{O$ZcCid1FMqkXp|guQ^>TuL*DjCZ+@dEUS`%U)qXnSWxO_FIJ?c#UO4u$Pui0A_HT;RcXvnPkOCbxwUuH26g>wl=d=poAkcxVHg?^W~0I=Ihv8Sa($T#LaR-#z8TDHX#1wBH3SH1+ncjy=o)(!)C<oq;<=D5%wa)6H*PSI(fYrdj`y#%}%lsvjdGi<_Udjg_dztRlS=1!1|H_NrZd3e8f)9jkY)BjJ<=F^yrV~7Q`=0g>A+a!w9y2<X)q6kFGCU-`?Q&>ia(Qq$5CUOjxM7ufiGGdN4s@x1et9Fd{<tue~WLe+0p3n~gyv8pPs_Z=Sq4It7`X*<cN-RS|#gbQZ$LTq&&fV({_XD3PQwfqRGT1m|WBx8?-XM!~VQGl#YsXtU__@v`1p)%m*NC>DBZ3JI+xmHn_Nu%@ZyE*AYgBSiZgqvWm(7t_&QL8Ai+t74s+{m;-xLo11p!Q?jYvo3kVrL|{R#+Odh+vpCeKxl#*ZMu~>FGOLGld0j8LV-g#jZHxoZ|A7CSytRMQ9>akFgUHHB`W38bmcgxDwf@emfD|e|KFRE0V2pOm4P_*QW2(3KpybL;P6~oR~+9JeL}6;Mqde%^PB=eg+9^|RRbgS8()HjIF}AWL*2@q7}0tGYC?|7T<aBb3A&iya1U^UwE~DFWJ0z|^94D9rUPZD*v0@a^+q=d045R;eM*C&PPKE5t!`Iwob;loaGenAlx4v$aUj&&T3p46&ZLFd91AbL%6gN`G3BB_f}MLZ=fl6!*HK2?02s9{We_jMKA+RRN7nc#I9!%na!I-4#M-n~?A$V#05=6(iOCV;{D&K{Sn%&oAosdb5MM{Yist^7x}$B>i3v;8o(z@7+kT6{Y)$@oU7$ZfUD?ymE!_DS=7>)E@FCk!@OiXvdt7Mll+1^W^_F}V^B&}#*%#cjaK`=^nyw$P2jA$+-^k1;aBmCPw@a}0&8BuMwN%z&*<J{;ww@X$CD5@%cz?*J)=VQMt`&hDs7VOYTp|l)qvN`97F=Dq<Fj6FFhm5?&E$I$*nwl*8XCNH1I{d%J{)rd$8DzDd2o@>$~w6A)8<dzrwDYqI#*80xxZ(iZ(5us5OK)!lJZ@4uO^AwW6}sq1I$QSDrm^oE#gD_Vn_Tq@bag>8%^q!J7l=6r6hMpFw~Nv(t<mw&tklE=V{OM0qMpM*QNj?dp7w>r2}~Y@03JY9<n%R*t*~J#o4El`c(=yeL=S;fZp4-cAm9@|L^92D+N_q^Ri)HKKbiadM7hAvKMA+Q6|fn-3I5uc<t?-nh;l~#B}d|>3waAEZHs)FR9b`Cc=5rArt&;Z>i-y2uY(iZ&r+OUYv4xaSJ#r!rj$&Xa_6-3Z(wr@;I>`m@Q#RM!SkACHsV8^tC`=H?g&#HiekdR^ZS?IFta?O`*<}a4UXt(d=rx<Tptsq8Z)LuQo5o?@0@juEU~E%eZ?S0b}X8mP3)JHZjQs-gz)MLru3_yV$BPz0*Pl;u^sT>>}7!O>qpMT2o65>bR#37bFEn%Q4Pi<bWSc7IWwfY}cvu_K#=@1}XT{AQ>rW!4tDgPf(yUq@(B;&*N$g*Uv$OWWg<S1dy}R7H`_$cL8<0`j9{oR3xIXw2-hW2Qy9gS%T>?Y!;L^GzVrrioudc-r5LaB4r9z`c2sKR3`k*J!*m{y^dhod7hxk_*ZrbN=&(79uJBXE^@dgk|L99PN;Cix4N&5nDU)8vLLu$6P@HRxtBY<h>|tQYP1bICrMexPlt&7r2zO1<}@HmQwx1@Kon1TJvH>nJHm~!sm+donz2$qDm^j!F{#N1@UPcfjw-U}t@#utbJ@!kbE#Ub*CY;~Sm&rd93E-DEbdF|nCqu-h0Wf#AmYlC{)zv0&6Swj+zy&W0au2BxCsn|+mg9mW5nkXE*~wBa9!5DUep%<z)C;0+g%CzNWg*>bh;&@(D})gi4bDKcFCOTM6d-QhD(;9Y&|TD#U#kKBrUSrO8_J)ocO6DOro+W=P*epM+mP($ffk&5`ABSUU0g9y(m8F)7z=I%Ksv*{Y4k7I4+xHJI88x#!v#{;MbwJ58ntr0?R=E3@}m|z6@1uP!sWjNr66BoQ66HB_%&o4Q~9YL)>g(XW3p;Zy~P*jBMN7x1+go(n;lSRu^Fo(Vo6W70A=6Rv-GkvJLXv?*Z%FXdA?kxYPLa^p}l=-DvvS;_Oj!ZAh$%5n@fc(@a<FoJsD&9w)`Rdg->+f*Z8=d}!_v_T##n_}yy;FWLn0ba|+})Dz-vbB2g3Mh9oO##b$DlBi(k*`$=XZS;QmPtc#Zd0vd3Xda9F6qpmVhT@fH_S+YLy6rKZM<G0u&+$$Zz25(WkxG=H6ANmCGSbQT;D+{7C5n^6UMPly&Y>Sw4&dUXeQ>~0{BDO^m(*p_8gWfB=xDb46E90}4U>Rp%6uc-WRP__I5@K-Af~=QoM4KN#;7FtoIjVJyE;@mp-41LC?zza&|4wPc%p?`F)0my=pn|@z<taY6-#(`g~C84pbsZ+jwzHUFd6JO6~wFq#^yq*#G&U*J3Khj?gZa*79_dPQ7vS_?d+G}bh>4-M}5npnYLAzSj#D&vX7i~Bs!oa!;fQO@>EeT2+>O%olvn+9^n9<u-(@}=_S)LjPmVS>7o(nIBi5Ttc>E)8l$+Vq7%@p@RF=QyySjB=zpexegH#+1(7LPb=Wt3O1$A1;N2T5b_Te<p)Q|vn*^pzl^^=q{uu)wMX)N<%%-6ljmtk2ZxYRW^~c9*G&+`c4bp27-r7^V_|~GhZ!hcV|1KJM?1x!!@)E~rZIF!nsSC1m2x`th-S#DQ)OE|j<%g(Xu3Twj$u!J`($szO5>mAntL`gcVKDf=;w6FtfVx*o&YA$A>W{KGYdQaoge<lzwE`4;5@a<I%#dH>`kGbl@tY>4LK8fb4HSGX4#gf&5Z*nXrrR?z=(9HyLY?yeBX>=U0?l|*Z4V*mIg<6J#)yoKF7YM7<8)eClu%+n4G;=%jg><oijDA7qbPWUW2B&PZ{CG_VY>gYZIY&pU$rxeQZ6nl;bz^KumV9R+2f`*1SC_gw`49||I4*xhvG#42U*g<95jTam<qoxL=;43EbGdN{9HL-;XVLfL@%@8?mjJJD`hP~)B<Rdz;2}YmB2yab&r8ot6RWK)ehl4%gI5|hK@`o+LXJu5=VY!89Om-Y;h2Y7l_#S<ZN0|Gc*~sC^N{R0wj9(G^mp>NEj(?$kO^vA@_WPg2?FBG`|>Z#9(%X7{QDk51*3wt9HKpjZb?5k2!QCIuWD4t0lofcm}iz!6H8N2UTvN+z%6r1$<D^%1K~7i<JHeRx!?SkK;p+hU-5gm<O!P2RdS1({dF{36hI%S8h^$yqW;r79Kck@!=WZK$jIIhliZ`6ORbWc?7I_gPZzFS#5I{v4r5jvr^f_+u2TEufDFmn2k3=8Jxp8t%{LU=ksDpcGbjl$B$Jao~fCv=SjloQ|kHZRO{*JlOR1(HziK!XNXKVhzY9CLE;Zqy)t(}nAyxQ;L#WCV2fiqM-uj0=CT<5YG|+&?`ocG2?04>vpi081Yi1G&gelKoX1d<iej9k4fSsXdHbTr_b562^S$}g?`*gI$^mzZJ8q#Ab8+MVp})zDhZ_rO8^GA|57;${icBi1(MhRC(Zb%gcuuSVVuh#Q8oD4RW_>~?o16Sw1I3H_%xiMIVII{}3G>ZyVM?VXanpD&<tr|{D4dmqmWxTqU|U&QL8;#|M}5i<)b7zZyfjXu7NHKyKvpLAQ5l<kMkwLt<+Gx&Vp_=lnNA>~go@h|aOn`0s(gKEi%2f<{0><YH+bp?7gX%`aJ}N$zgBAtmH1NUojoM>%A&-%Oi8RBc(Cf00C-rTu7(zf{Q{EDVd^;FX2SrU=k5XX3woIlo7JV%BAPgpaS=CDC=iy}!XWYUck7g)Qp@}2DWaRFJhHW&qtLc2W9;th-4`Hmok?M4yGoX~lsZO*AY|#N`6yeO4+v62$&MhCNXY67a}qUI+l@D^AQS%DwE1ML_|uEc7;ntTPVOs48S-e&<*8^m+O?OhSn?FrxGaww&EF5b>he(>vfF;!a`P&Hv-(<q$dWsIqJQiH{%U-N8aX%flBh;=&OZYITa9!YFgniqY74E};iLxoQP#`HqFr$TzhJZb#c!B3o8tPC{8tru0`%bJ#L?18njF<5X@YdikQ9lgLP(9Js0Zk<>o$^y$%?ST1ya{e(v!D%%#xg0!jagBTK%YK4`{V8w^}|5aP%1c8V#0vNJcpZe{21vxtGTc!s5%8`{O~O02s-A^hm8ipc?0{AB_xcX`ETOaxm%Sv2@#5xdO;}keXk<?TU%B=XdNUUtb@kkr&u<NrIIJ(ZJPH4hmTI|E>DsQws-*f23363+-m%@s%ZEHGzr&#-YFUW0cdK+wVV`GF#M??GL+zRKm4&17^P5lVwqhhz|1MeJNRa@{hS9l1?B&Pa4{KgaeiC!_I-1x!Pw#@8yDz*e07Xc2S)vAhK>kwJk<BTT#0WjXH<S_jXk+L?(si>a{z!g(#5bOV_f%TUE9!Beey%wxB}UZ*6Pa3QO&&LhfW&sF}u<p>q#;<x~(P9&m0Q@7>dz60-84^b^(M(=tePm@Kq&ec5!&KZNqqbGREF({>sil^H@PJR;ls^QugyWT655n+DeOle865%1K;`vFyle@}u7folE#<hmGIpl>h^Pw;VJsYuFdoV2O?b+@uS=ovqin7bPv^uLtsIU`11eDpt<3LFKa`8_d4ZNZyT!hMumysNp=M0p_>>!u&;Y)NJMiR~6F7f7c2<T}I>#nnv#TQ?infF`1UjLp6M_>@!144q_pL)74!eEuEb{JU4eoa5m5k>SV$2EW9D#o1Jef#-S^vZ%gx)XqnlJypf9`NlWgO34a<VjizGOnV^M^pM3$KEOZ9R0fs?*3eLv8z%l6H@;zen%yiAsnb8D=bR<Zz7W2J0JXQqY>FI^1?!9mg89n7Mq7uk__^h~dzs*NQd8=IF%UnkvL=M{s*_c^0lQ|>EcUN_4%tsF$SA8}bavm{|qOQS#`35B-aH4s9;V_We{_xijjies{(1`TsyJ>-8-F9s}lsWX?6KGhNCOF}VDj1Q*d<`NP*RFvYw}u&{M5|{IRhJaHKvA@wxz3kGGA;G#{+d+;z<kt5K%BfQsI$?YG1PrnxyF-P?Q+n!;8#0)*Or0PmL9)2C8T{@0|lgN@{Khy3mMFU4b7*RT?A`kkyD@o6Q}_-D`$)0N#*|3vuq@#sQ(Mr!c6f7s5y^UY9a9T$JKHbZ1P5#6zc~dBT#JJIv98YelE+ArwyHUpkxb(t?6b!%LCkc)EUChCF{0-nsyd)c@0H=q-|JTWo_G`8vBSVg4Npt+2Kg}hMoS?#FCG*{6!HNixEka-;OgI>Uo^79^d@x`0EY@{|vCThT(p(Bj_?0VvxiAE_G@5fF>u<;#5FCFMGsbQDq|QzW{-7LdE<dcY#lJ2g+NqVm}qW5`avymvZ`HS)z)nQKiIcIUEb9ii|xO`c{S^QgUt{9m?|Z13epUjbahcCiNy*+JR?tids|OV~6adUHfzpaHEBfybHf~sj8b_ft$g)9MjBEW&6?6{%O{P?9-1s`=kYk+}QIlrLbbBz)mk^3>A&d<aY!nFQwV-MTun(z1`hE@bPZIHx#uq)=uWu$g0SjRYIoUbbl)756Ar39ERH=yXH3$^Cu<(RgusZwTUk9wNVmVwP&H+#+XB_55Vx0%SV(&WakN0NuDvE4=ka};^4$OwF_qQ&Zr7B2S#@lB-b`4Icy!9EJX;e7gLOvA)tfJXECELVmj<jHzO>v3QnuNRnollGqF<AF3;I<S`(e#IcLVPZIs?zBI}bBL5b<iX@ni44J?~R#Y@i6WMtC=WQdDls!XIFp!m9zK5)m2G9S3~8&p?N>>d5_(}<XD<rqk{$g+{YpL@!*@#h0ZqjbEMIrp)J2kP9>me@&r&fTk!7dkP~O(N3YwF5>qx^wq*6VlBlca>A3@fE(9O&3}d%>vftVikXs5I25^)PNjx5i<k8zl<06b{M!h6K;maLyyh(6JRL6IiQB)d~e`gO9VFtCq6uK>eHui+AeD;+c7-Zf64+?Wr2UzZxQ+L$DHlui>9XjkEE;=)~v+IlFxv}$gqLQxsCOJL~<^gw2Hh~`?UqEG5NJ<E55Rp6E*$KoY5b#T1?W1(IzP6U{_`~sI|usKfu<f2|=nV+TTBi&;kl5v?fO2BTgN?YCbhQj6+Aj1Yap%K<1HJJnp4{OjLSz%4YZj4v(hG*2}qa!N=Jtrpa92K>!dfG#CKyxwp5Fgy`19HP*|!B>^YCWHB889(~0T5cetew$o41Z3voRqhgu8((^+zR3Yb%T)%(@_!>W)9jebcL^T)6jUd9wA$mc9y7XgZh<-(r09uBTjYpeBZ!j|40m))hyi%a=1UR$e0gJP@cAud!)T9u=eD!eC27Em_15hy;m=w7g&FQ0G!ralFx&M5UG9LuQI(!oI9H_S=FFLR_mU%Y$tl5tIJ%FUvMa$Ajyo=6|a-s(gD;M><(oJV8bEJ+u4ZQEmic2P)0s4db*6y~M0_|w$rEA9BtZW)vV=yu>JuF`(WQ}rRHKFu2Wwl*>@=zB4C32>uCZhV(JtVuGxbSPmD5&+2=E<D|127eA&a@sx$@q5>KDJOns#dUKtX3E%y|lnkp(#9(dvco>CnS)5ycGO8v41F3H@YE<Fd4;j#;UY|-9zQ5`X^(%_W9?^{T|*dB3ef9OIxL~KV;knC(`m*nK;Yd{VCF(2{48I6kX?3bGFn_gudG8>X6DEo6nVG6`S+c2VBNWvZa6V0f+%$iW@}v8gkWCvqbL?$^6>CX}yD026UpCT#L9y=^`-Rc>|SQ(v}FR@fe%85)B*oywBGbb%uZWTfOp}E>=uM!tBGL%79Y1Ckgpxy!&+YwoiNMjgVMWea!a~U>i1v_?^R?uxT+{Cz46AGnCqEN<6-d^MO^|y9sO<C!oaF%>zUZ1HPo$!&Qt{_HT6Tziz%J6KI&Vb4G1;j-nx5UnwzQmTJ(-=Fp7CQ7D+Z11i;Ew7#0;jHs<$soWK}xsVsV;2k+NiF-gg4NBi_A-<yc73rAdpDzV5$$2o0Hi)D#ImK-}gdGO4EgA7l%jHYxdZn=$vU02^>cou0O&;MjKOkyT-3{%>=+#UDy8bo>;mmSEXY?>=2nY>+n!<-o3=+MIa;2!?NucOR8w=G{lG^g#c6#uE@~CST*Y!;Qo=AAK7Z8ivc)v{<A$kU(CC8Ip0){I?gy9ZjZ9DZhaHm-YugSx;GL`xp78(2K!KHuplK_|)mxDYeK#)j+X$4x3Kgxd52J#;#0hi!5W`*7ss%`#r%xIwuF)R)A^Nc!8w><F^46w=oWRIYublH;aK0mp=r)r#@HAL&o)iHP!l8vhYGX77daK>&4aYt9Yl6uf-_Mr5X=Ea%R=yogCQRD1D9e(lh$puZpGVQthxg7gMqYnud^F9<;ez-mi0k#iq>D~0N=yrmsBspa@w~?rXUD8kmRY(E?LdPrT+hW-ni*Hm=^T`7w|1Np{cMIM_FH<Q7M_N%a+5(X573B&QRx=Xy<s4fz;<Q$Uq6Nx}=~N49C7^B37z@+Ja&zJ5p(2X8ISwo4a_j(}OrQ$}QyDK@Uej#dUbYH9PNYBP`?aY{Yq|nFNh<7*(~cUwuIYfj22T&+^WEn;2ts~BTppK;U|-F2L{uL{o46A4+k(djB6}a&UJ9g{hp<>Dzj>txEe^egA1?!pvz&90be3IN1}*Uu0Qz`T;JrcKSMLVA4@t41{{3$TUSd5SF@KPRfk8sKl#Xa_S~L7Aa;Chn5SucXK=yKu<s;y;9UblD>HsnBUt%sMm}GZ@SCI&&g@dpLZ)U$ZoTX3DcBS$_enxo%2J#^|)zdsdc&$MgS|D`ey$!75gm35TYGGLs;}sMo9fQBNHvGNg$d03MUo`CE8+Rxrw@GKY)D$EuPTikf{@t(HWW8mwdQCkpUEK{E#8gGU{3HJFXzgtbTrA<OC^8;J>&pQ4Mu7IC95Ty7a{4~5Bf42#t?n)V4SP|@#?#TA_yt}k^@PfQW@2l^9)z8#3sW&z;tA68Kk02b9%c{dAnRz>Q#U-lfM-hQhe#2_k+z^8#CshLavOboBOP{!A8MtRLZbtS#ky1aZsyNuY7<&9rU1soNwc}6r2_63RiLrU95fZnd(Y-jpt5j7vfBcHL)_MbJvDc{WpPvS!!2ddV_6mvl!@NbMeO7H@^Z19#KQ(xJp3x`lUt{`6T==KbR`-)jg0v?ZUov+jUKov(Mp9L6aO+;6a}T(bdg-`B3I7(fYeC3OyJ8KIptZt6TG-|s;uoV9ts>*HVD4fk9r4uUukiEtYx?QGOGxx_~ZbElFI?9o7ik?$sEr<3O$QHaXO|FCY6w0y{O{}ew>9*{1*ZFegBxjXq#<$5ff7ayEJqv$n&P-(N~43N3jBxFQiH>NMmRaedu01<Y;_-OVcoDDd}fLfCfOV9J7Tpmi+ERa(E5O5?s9D?R~dmfQSBP6W)MbCb_<2r<Lpv<TRl4mx#eehZjelgaWw3=x{*IDI-L=eu$e|uv^{c8VuYo2MYC>_HMo8;r)w)HEU*57(CT(bOt_QEp}3RaHVouvw)+M5zUk_DnO~67N8GRbTeTHGS+Sqs(%P52u6fWFF60taYIY?5pahXghTFl;PPyY5<cdV^Rsn*-kjV@XHiZG<{22PhhI5#Q84G9lTR|+e4b5dR_r!J2n#EQz~!&qFk^rPgdwPBsjE2HdaeE~dff=ZW1|TGnCOd1M&c^6GuJr2F$zJ_Jb8O=1K%*u;cbMe?n1<^x7z9A&H&H;;zbq2f)&o_=#V2|-E?i_97iZnw3mdAD&oIsLvgQ6%tfk)a0KseCibhmA%z>3>r-nCXDUQ*-%*mjy%`GmOM2(s+l6vL{Mv6$9E7%pEc!Z?SLsX9;R4WH;I$&2R*~1dAU4hnMG}dE^VM@`6^bvVdJedhlxPNjlwHl>CI(Kd{gOK&EaW9(ZMod^7MKQ?QK_Y088c}SO590xoiGVJ*YE(d{GZPHud*k1HIYrWr&uOH6s!7_JJ?hYb1ynq9Hj~m2?<o9Uq*vrQK)|kLIbF%5bjL0q~=ObwnVkLJPkV}esX5o4ScJHWx8|;exw(-;Z=DG$1JqIN&{OPCCWB>b*)1k#xD(eLWbFQ3t*73ttHHDvz5~vI79_Sq>JkSEcLW*VgT4O?;1BSSl;SYFGqm(PdLI~s~{phM%;?sS2!8I<9Iezr_E9*8SFmyoAPBZ)@5f+pCvfpvpi(wP(#@Jso6R{Eu(x-#ss_#KtT3ELdNi54+}Lj0)p;IJ{H`x4hHLNC#C!^2X)XLI2(nWtc-nrO#$b&sq@FgQM>~uQIwA->H`(EZ|6Ln%ihr^gGv@QZ!vK3)?k%2B`p$V7|;k(H1XwfXCeUJP!V(c`I=DHF}fB+AY|a9krD4WYZdZKn0P=7VAkuUCE{LngOSJkoCKGC;LKQlU+L}RnVGF|ZK9h8_lL74Ket{l!6YzIC#5W~W!NBWT^)6tvZ{#po-vM+kGvQ6xVV#I^VH7>*oZ13Nbx<NQtQb894CDpXT$Pl!+^RB(HS<P0h|dYjmU<zsC4UxSyLwqwR9s_-GRO)PHw-SS{#G1cS9h}a#sj;5|MMEwaMurV3vM*vxAa*Np;#>INPxE%y!V~)#b)LmsDBCeRdl@vadhBRw^B7(7!WF8f&c7ZMArluuG(FO);J%)~7Y~z;9U#PbS+nr|)yYfUDX!F%s$S*GTHI_Oa=SE}5KQF#ld`=!=(7jp!E=s`*F@3s&!gK5T?gp43Qs%BC$GO<w-0Dd~F+*f$(dzBypM+T1Zq7HO()ro97HTLD@qAtN9lSF#*Qfu>7wvLHW=ea8YuN|{oUsVt;VDZrHgWB?!;0uKTT0`C+V=plDK(M!d0DOYnw^$ev<L{cPfkVu{b$)c~Qn;L`*shWQ>DQMO2H~FJVJ*ad?n)%R$GPayzxgIAZ5m$Sf?3t=tB8|?JUOre@g{0(9`^?L)m8lf!tQ`7;4dgYG_^!n1WN6r)=0*sS#l>+svxya=bgj*|pUlCrp{Wf?#()$wk4Z+3(w}`IvcA&FrlvmhjXhhABUM~8^|F%7fkwz!gJ(z&3?FaAGsCVvQZ*Ex<VefAZq0x1RU-#?k}F1H5*|4N|56^Fu}SPqr=Fr@S~5#`#-r)17KKp5tSMDi?HfsEG{=*#T!&hqni9c!v>6xet_B`Pl18n(sxm~TE*{J3nD9+5#{v#U`%x~P_F3K?Qqd`|b`@>f2ct%#8g<6gf|SVdDr(hbBoCehtKwmi4=k9?%t*WNVTKQ)a``lGy3JwTLnf|QRE0lwNot2UZBPvfO<4{~%wh-WSg(BVS-;v%RNaf4Nf|G1HI`b9I(g86!2t-$a=sWYscISd&gox5q?%|eixlx%&4xFb=|-25(_VQ^a1J!UusJcL@R71Iut>`k@*QJ#RH8RpW@mgtiI44_=Ax2lF%Kz*j_hM}r1y)2YCKW$-&>LRWLCw=(ib-|6)9U}Y>BQYA{kPRNobZj*R&@xWEZZ;#ISI!?IF^cR37tW^NCF{6eW-#!s?oK^l<ph<0me%%;L1aGG2o#@q^7U?>ALK9g=2h6J4ibnP?u`DN`Mi+Bd~gM`jN?jO(3-7Ks`ymt-mF&bPmZ=g^R+TP8&Ryrrn8<>LEfM;Id$VQ?)o<0yLLZ*jhj;+8$*NE_l4NwSprD&O>_L@q-jYH;_W;i=&@CXqHKaz{4i+pV$omN|(n@d|P|bEmEg{UB5+naPO6t;wXe#r-8+YbIHUzD!O;mZp;`7KKaM7)0o_TS^5x?%%2?+|2MTEo_=2Q)V8loXW)It5a28hGftGn2drrRH`Yh^NPrukg<EI6m5<{h%-|B%m{J9@U)Dx)J?JN>qL~(RkK{rXA-aNp_!gxWJn`4eI50!LUe_!j`3O)I+gR8)rD9hlZ0@>!=P5x`#LSSS}~03wZ<nuw7W&F6wP0<ebdlPc|wlF#HDiKDd_W^jDmr#Qh6ADiKyDzhi1xKFYyQwtE3M$O2pDN6ggW<$e0Ypj)eHwNzO^UFuCpr<6uFELiT8*#65?<2)itiB%<A`XckX3#b;u~aqHmMyd0$nCwQQ0T_IdKZh;e4tQDo#kRzoD%A7HS!ht5q{L;k<&gj!kJ}vtQJxKqF{6SWo6xE2BXeHtsLeHG?R)~kTC|yCRhOJB+qhwkf`D`uMFK?ODl1FSYjV)#29_&ns(1KL!$<*g*71yy>vzYCU1*VW`bxu~5`ce^<NSc!8kx6OU9fPVonR_xq%aAoPA$2}fic2NaYP%1KWfaq>ay<+)Y{^dS@X?7X%|r8Pr-CE)R9<s=jGq~?j(N~%l>4#HbevGgX3(^H>HO*vwd?xK5%U$xNJQ0%XQav=b*9*Sy2)Rsn)1o^NO5F+M*oZ(yCR%f&)R0QLyB`>b*1^7pkQ#E6Cxyf&AVa!c#RNUs}jn(s0taXIxXs5PW`rNBeL=wR?|Zo<tUkWr>s6Q6r;MH$OpA%$`C0c@}jx&nXsRYD0qgN+J{K3$YhjnXjq*pj~)wMo{1T8(w80{$K|pSBw~i!i$NsP%anz*^QFs1T%<@9LrBxjdZ}=gX>;jUJtd#4d`qTIhCULlO2YL-4vC_hQ|p}iwSMvL$={S)9tl-^O2V{pgqxA<L4TaCRY=KH=F)M9JZa6gTZF%iaH6={UhF$Z$ONYt4Q8;cTwjb|x6JLEG$Xa5c+*)#oODH%Dk6y#b>#{>CM9y$XNu~x5xJ-B8m*#2Gn3*d^x|j&xum_{40%4ch)kCk(?AN*Y?~?0Bby}LC?p|f$y9k|F)-X#iC)jfBObnM$DS5)$dBVG8E7H9Lz^kYrM5DE5lQJLQF!I)+@y*ZPgNF{k;Wi=Ep+e5Y|1r-G$edY5hQG9=WzO2SN|nQ==E}Kg~V1NFA6XSz;H3iLPbagvS9!kYY`3_9L7Ke4Gtn`z<~%AJQ%=(6;J^L0xEb=sxSZvae)ERP=WO}5YUEDfs6_k6WYLt9nPvSvq2hGz=Z<_-Wo<gPblDU5C;bXRFF8d!Y^1D;Q{~+AzUC}15jXLLBV^#g%COzfPg4d1v{7&G=xAD!t&uh^!$2Q;P8P0AAImZ20QF9!l42IF~T8$cny$%!7`_q5+R5nfd&9l$N+;2EU4fC1X>vkVNe&01+TyqaB!g-4l{ua2NB_fGSDX)L=YhZh6xlnOkI|`gYzh<Fj@MaVQcuZ`jWLlVvd5$#>l8%HO}7LA}P-+%9>`C@jHfoqv}64-R7$1t2Mr6yH0b*7d_*tl7G)MO?RTp=$aKN6K98HxT$0!i%Z|2ccwKB>SH?)V-?{)8rB0tNiXv8$MOt=POAz(eYoP|zMFcaXsIHekWst~RGwG;7*Wyom#az@v7E?^otBS`F^RbtXJwQntr>}SQszuaoL`;%>!~<?k&o*Bur%RzT}=zunYj$zXD(AOks_1)QdK#Ld=<krWGqs&mZLT`ELQ3gFNO(O*w&bFB2sOWdV_(kI{DOkYB7FkLo%G#heEU>39hqOoyu!;Gc})*x>z2G;ro7J3!@$~W9p}BDdzl$sNNcP#zY>H(AX8jRFNdx&rnZ~NKdu;y1agps>dmvNdBHiG`4BxMM>nIniw4y47F)=nI^B9hQ=fsUn*uXyY&vu^eUQ>F-1itQx3aI_44Ei4kgacRo1OMCejlvYBD*xDNCkwk6SZBz7$1_xNnc{s02<;3(SE6gM<ML6o$#+aABe+T84<~0Tcm<lpPufjR(e{un;JQfe_SCD91>E2ml5E0D!uo9$>rT_ShhYn6Ki~w#*g`polI1mU%Fr!=PrY?>q;q&s0ql8ar<p@*eGI`x1`?pHEAXEU^u>y<aFZir3=@gAV0kLTg5&R=Hc;LTF#@FDdBd!U}F2m#`~=68fHQ$#65e2C3c~5d}heZjL?g|BGgaA=^w=6kWb5@q|0R6Y>8E4({YIJiGf;(Vnkm+(W$~n~{wC-?%B+OA$#w;_ciFfUdp=KMdCwb(3@nUd!miEkl4URUA(;AwHh`67M0#2@3=5)<k>{wXXC`Rs3D&H`S}DDwuGY!=5?;N_3FMF@uQh902Emr1S=dH3CNU)Ux8Er64|c<lE7c*Kk6(KPW)R!mtscGiHXS`Xp>#I9UE%)9FhE6^P4#7D)?H+txChC3es{ytez4kH|=2Z;KTQg#=srmYB2W)lZ)ae9`tyjK<I09`h;EruY!#V;tK%L;x_fDrRw^b^ZkK&|D7`+0CMLO!@><AI+EWfV~I=*dM4H7!!9fIGFSQACWW}jy24N-WWfn4cD#8QskN^op}Tscv>Z;@8~VtOtZe>-1c#HYfevRi-s}r(HQhI6SPqg_5F8&2hQQC=SJTFiwa(@b)3YxK@}wfs|O$viDj|DJ4Zr>DCY?TYG^xzYi||+7S1OH@f`j!3!2@I&NTR^m#F6C0WwbzUeLAVDxj?)8|OJI+e4}^D_MOgj!16KLT_}zf&Y@UZWji&5Vg>-JC%03>#tAM!WUrIway({p&@)aMC2@@O-{T)IEU=SuTjX!ZHz@G1tZ}tQDFL%(s1$V9gDC-wHYi~#j|05X3tH*W9{OTZSFt08e`e36pZf5-H7CjzR<^XHuur^JU~aY1Q*0jNtSCaV&g@RD(9_+&;7}kJk~$dCdfv7IX1lHDsjZ`_HPsd1KG+Pc(I8-x`1au>2imVvv;9>jG$OyKRc@>Q)?Oan0aIE3v6Bq!i3D7aKxXW7=|q|b#nT01|gdALsvg&PRt~f6{mkp#e-9=sLfFDR3jo0CWRXuI;92^qpHK@@Z>cA%-$wuw_IJZDb6L*BMe2CZ>g`&iLLk>2osCFbA~-$=5irf9M50Mv3}3uMiw|1K}l@p_iioKzLAIVc=A+dI@J*#Ozyz0wuh>i-9hFbAm=Y@T`sG!w}MddrQP&ZCmCGc5a|V0mfk*bVP=k9eTnG}++vEFnJ)3mqA*^!OwCwW=2pd!1|S%pKJz1wa1vXPKyNiC#iSO^sz}d)+i=|Ftq?Muw%?&_g|J*b+Luot%t4!Q#n(BT25z~tV??>k<M5}7BK~fqj7aG2Q~;3`GddH|;`pX5=+c%RXZeSj2@-?jx>ynx940}FGm+=J1?~>W#;tbqaZn{FYpyFxDvIsiFmCGatOKsDA_Gu^Fl9p$M}WEPCR8?o>L5hJ@H%W&7L0%hIr}^xcALl|rp%Nd6hgDjpCtiXBA-}qn<yK<a&%mjC<ePC69G@yp&=FR{tkG{K6Kzd+!IysXV_3kN~2W=k3G1G>}Q}PSpKUzQHKP@AHWD|s&Cu)JDZ&xtgR{{qJfbn-^(@Z`o2_6#K@nQ7!He6f4^Hi{&!OVbcyROs7|a>dC*y<L>2A_f#fIik4z(kq|A^XLh)}2`ggIS`Q^o}awa4SY2gGwk+@@Lz(`+XB$cnmg(zas-yj%aV}<wpJ;1+wc)Vx0bI60sUI;%hGP<s$V|P7n_kiMDhe?WeDd>TtV|V2~+Hq<;XS6eIVi+NlbXf`qr2vbnsYx_w+zw`1JKnuDGkLt^&s1<}P=YI0q;i-~`ZBj~vh&q}pM}Vq9e!FhDVJ)<RI`$KlK4EM9`Zq6UY!^{TRk@F(b3{HMuU5pJdpD-BbpUK7V1@=4yoTVqJR+PU3(%UV++XqIWDf1`E?EVNY|>6yyt<n0||)`ga<Hra`D>%kn*aSpmMD=VcKNVRU6CTjT<dO^_P0I8JICgl?yEJk~vA`oUw}=(oPT5!=4Do-`%3j{oI&U%Xl+<!jZcF70WnW^({n7_~mp;8^4*Si%N+|&5ynmB5ov#C>40<C*sGOdB{P&Q_X!b7I}w|JA_ABBxU>1no-l=uG4^XRP~04<<R9{>n!%$=UwzLH&YdN5HzDCBvZeRyNNjJ!2yg4V^@F$x{sd7QLNm|^hd#O3-2*EE-J9i!@6V;KfJYG$bB+Vy*H4R;w*$-*;bV-6JJpop`n7_J{W(`3=uIvZfyr@TS(2Vowi^j9xmKdM?y~F%Macw=D16hf<1IUl-L%96OUCCx0=SR@23E!mbQqwM|qiM947Kpvd@=8#UKqoAADfIAzEYUcqq+Rw6;4O3;(DC?@n?3OsYeGU7_-_qDVkG?5)HM@B1K#QgEwQLx?FJFIpP`Y5#+b^+U^!yoi=usR}V!^uoPk6K6F(#`V<;w)7xc0lDNI4HMeh(C_^+o+rcPqT|TWNV-}iZ=)<sFMoS%RXCs|fXHz}r{1%0B8%+u^~qfuz3z>_8QqG@Lx!4Y>DlToLkBT;nZQpIK09Q_D#+xsyPqf4H4-Go4C4--J8ObH5j~P{r@fA#03yucSQX^#`*XEXmHB7%tBM1^Wt$vKFBXdlC4Lyc#@>ypCVNgG(I-yc&-YU`FC26?E#?ULv)GsBB8eNVE;4DhEzwPn+P72FljapDrSgx~?+26Em7$BS0!QyzQjZLxyNqoa<f<rnRF9;RosXDWe!ZfMO35!9Y<$0sriRa=UC!OCAjCVX|LsZ=RlC$E$bn7aU=+a6T9uPzrsBm3f+v>Mw&KZD<J%SXo0XxaYkWGVAC)9OPB^-9!J@ji%1D?VL$^XSlQ(<+t+sh|St0b9I^RRTWgz*v?IE=97Av$WB=gJ!+riTg8UVyl1BQ1XA1qM!aS6gLDtq_)+)UD`cK*o<w_7wXhg=v(`Kf}?APUa&B;R;dz0jXuCB8jYtBd36EYy6c8X#F}3(xdrLbeocwz7H)5B+vUo#0jbzYFL`M*)=-xn!|QUOxGe-T91Af(3}(VUYk2ikv<eN^_(p6B1146_m!O>(WX=g!F*OPx6|}T#cmon8jvUEomzmEK1?~6Qb6$P=K=*WQPvfE87kWkhh!<gX)ZKV0Uk;pSHLh6!hg^5I{OX8^k0Eukr3-lB<}9Pl%&q9|8f@i-MoRep|X>ZUDeFD5m42iPW3*Aq?_=?<CX|RBV{Z;@Lx6`ErBC&X`3R=cTNPQnPP-R&xXN4F)2J_X-^b)p34;d6BC95HxAGGDMuZqY)hkLjW&YfG8gD=rfADoHAq3-UnQ#XrD0w28g{aIp`x$I~E{T(SV^i%wPw$;%%UycsGq>fV54G#m=8?^2DB@mNm=5WU+3BGlUCXf<e-T`nx#hnDBz+w^0g|=Y8S-c(@><49DG-ALf}+Dy;P^IJinO{5_*QJ!guL-4^}uRyfv)t3$H98e;`{Niz0JazSEzjB0YozoKGF!Z%2g)2+dLkSwVH8Zu!$@%oOeEH-<STL(Zw#s&qsX<#xj>1b_3Q3-hMyatKvqI=y`yhO7lI#JmfzPwF|4t#PFj;bO`30XX(D7$XdA}N)I0LcgJI$^|*!Z#T4R`V`-)eS?tt_qtsP83+{4zMd8e_)D$N4q`>mOipp0K^E-fyI%*$dME*1p4blOil_OIu?jXBN6hGN+t#Mxlk4ts4?_xe8I=R3@qk!bC`y*m;o$>M1O-F5+F`6iYyU4vC{t(R*?GBR><OaQ3kgqA8(~1xWoeU1(q|!O_gEnss=3ArI0V$DO^$>o`j*h%AGajG?d)WR3R3LnlC_BsOn%dosZSJ5T?e?V`TbXx)YS!g=`Di!sK;_FABR61ZC$Z$m0TlBx8=;KG3aE7@!`Mv+7Qdecr_jBMeWeswYry-4nQ1kDhNO#E~YY(qrsmWn;}ff@^_jQqjH!e~;RL90lp`z~V-07r;T248y5OtD!x!`vI>vLt0Orh21P#^=Is9T0FQ2UAc83l5nPYe-cU_qLF>*PEkwYYxQ!)sf1zwWuu2;$0-Zkc5$EZ8bm)N2W33)4g%8OPot<y(tUftXz?k2mrIC{D2eP5X|zRcZXv*NBTq=I82MU7Ffb~yXs=KdXk)G)s-2nPldwBrVL&rDt$YOw04=Lg3_3_V^9qHi(Rme&k*!ZK>iYA{#;x<i%sisGY`;ZiJ|Mt)w29T$$W92M5I6*h8Y*uz##0|%LQpR&Nvfa@d5#d8ySN%6DsjX%Y1WyUTU9SvZh0IRY`g%H+NfS#fjMX{Gg!2*rI&X-F!qX7q#(F#`hm90!90J)YpTU7Alsy&`4QA(>n?#nuoUlZQWpiyo_G7C!A6*gRPsp?k^+e&;@uT6qVFNph^wbx4&Fc)z(zpqsX0}idYQ?rj5@@vR1L>^CjOw<Tj3x89Ux<OR?T6kD{L|v3s2Pzc?1CB@K|B7G_qnNb{0NbmtKg1thHq32aVJZ(woL%HqJa&ZU6y-e*8ytp)ub^VyHj(^}eeE%LLw7oF(z3?ct}INJJ6b!oqAj^F-;B8-R4B6)wGiR8(4xi||(XrpC>+7o2?W=8MRNV8rgzW2Q5xHG><-BHrMPkNQ%hn-@FG`bbwyInQbfdNVTu(bFsd5H)odnj|RwzNC#VmqB#$`=Z}Gpy)zyTg(M?_5lD_87uUQEwTxi?U!EuoqaD(^K9|g24HV2NM$=%o1UWd$^0&3dJgsl!ZdcN$@7l__=3FzyVcupwu`Q1-mfpt@#`72_G`RaK(q-Ha6PdDGompd#Jd^0rejf4CaRkT7|PC7Gza;jtMcjNRpe3t`fB*H<7rD6HTu%>nwl+FDbdWqCc*E3ubbgNk-L|Z`a-qDkM)9@B*U1brhI#K`JSy=jaINn4-uTO0_&vkQ9*B4^N$hkf{b<bEQslJxFG?5;<k<Sk%E%Swf4d$Y8@Q{I4Ng=SV|DU{knAE@adocl%PgxKjqA`751Y$_0vYHNxh7ycAZI>Y8pY@Cp$FN)NB7YZk&9tezF+z+@NwqehT=KxjNB-@%;d`(5m!73#dKG-u*S$I@}4RWio5_`oAiZj_&QTUj0+ldh9cGmF5WhQpYd^B5&KT@@dIj-=vox4ocgb%>Y*Z%7I**c_f*70!K&;!Ni4Q3S8k;KI^AGNLWNZ@VK84NbF`A72I@+JODQo*jb!{<#)QkTH@j_o{*qfA+6mvcNeUdQ^g(&{-RH{YpmvdDCn29@iGz(=qIhTxiJc3B(2kDpijy5nSR68ep|+~E3EGX!o^+M(Y+uw->cZS#|2(hUE!$xLK2J#$(rd^+k=m!s&-ZZZ42Ew+Zqct%erM4;IZgJ{uBCz{FMz^THz<(inNTRt<pl#zPjG)j-gvA4iks0Oz#V}k9=in*WE1Wo9T{{OSK4d1LMQi3c9)$0sb`$-5UmTBKJA*VBRejCSM2+$G9wl&Bz*P3CNjVGsKs#5$w~#av2*mZmLEHSnSD)GkxmB#P}qdV*Zr@r1)2<WXsv&-t%CQ<k`YPx0$dxb9dJ(m(FeUyI9{6lY<puXc|V^#wPwbi>c{F&KgMap6K8QB<6Fp=(MUKKE<Etu^mCpQEedtUGyzK1SR{Mo|@hwdO04Qi{(P?7@-nnE{LM>zYEm^DRQk(Hk$jXzt1tu=7aKj=TDxq(4hw~1}qE37mOTavbjNmwtK`sOLce9!Z`JU?sY9N(xliISlLi#v_;k9i-PO@5EA(T4S+iXLg>%EFtavTdBigsu9f}@vW{QhhtTl0ALtybak83HL#K8w_f=xIE#Ry02CA3BSf1>JdzS`5aAXou5W{JnciYR0EIO<Vy04FP&mhb|)br8ey+vu6h(Jlbo?mgHC3JZ0Cm^wVD1aOVoD5H<2sAe|J*p73imZ5&d_)q<1%Y10u83Mh{sUR|VX>&FtD57EDNtOGI$QxV%C|5d0iGJU27{~v)qYcW#z7;Xgw!@6eGasKM4;h)izdWEa;o55M5(zXE{uFedLXu`bju?33T<o0HqzcIc&+>u0$vk2GFqZKefOOAOb8a9TXDXZjCcSk)U-YQKm0cZp+yBcr1AiE;VMW_!&H;)0YMgr1}pb9=nt>#DXJEnT?CfD$hnlvO@oq)Z>=I(PAuCMUJ^c5V1wLZ5n{<(Fjm*jxJ6#;TR6QM!RxzFD8H{2)6N9B0~@s1eqY3|#E2Smody5YONXDjk298cBxC^4Ua^lQg&1!A|3D6;tbn|E?g+rQ7hz?ru1GH>SW2NY(|IiB=Ft|8l$(u#F5n7Ib*Oh5a<Smo6b-(_DcRu`LoKJvAWJZ^;fQ0{Tz_SYjbj;xzKk3Wc!g(aM%IQwc3D-Ue1B!=*?Feu{CR*m4{ddl>#yu2TZ=TnUp6gA$Se-M!0(c7%meoybeE>F{r%jbw%Nn&dP@JJK1zrX3e-g>|20BM^~UVhggPr+FR#PhONb<LQtO~IpZNr2EnIl5sFm~!5_)803(Mqa^uR=;kUVnE`wI?V6@x^mKT4|)wSU~EuiT$Lt^5#7!&I$y6co+ss@eQKg+mnUVI-BsLs%Zq>HtfXN@Kgtu)g=m@L9srWN6OuU^1FSh(E&h_bB6ot5AhW$}8Vo;jwdRH@nPg5w~A?pId5}B*g?L#a-oWc0bvAx+PYx_|GT|wWv3l#_{0&4xTxJdh9C2cwk<@_m+QaqECd@e=Y#yk^sTgR-3BZyb#0}&bLLNVPLul795KDJT*xUGC46|a(<Cp(j!helsbkebV7H$f{-GX*HXkT5!`cO=NEgtP7yEQu-`#V(jl{GLqDT%$l53#9LqMfA(LsGjs8S%qUvy=iw4dAFN5Mafcr&#XEAw%Y7_@iCB-Ngca_@D)5&~tm6kEZg~UeHCU0WI4?Qc*7ap#WP-2AykIT$TqL{bRXCRH7qV{>q%h=ON3?4$%rAIL=DrcADLCZl4U~4GlvcH|_UYAno?q7M%HFvbnl!$D_MF-F0O(KoUn-=Q5?kRt3<u7gicNE$uxAr<wWen2m2`SS$02`h1MXAGLE0Y(7%5_!Uvry5H;2>4Ys3(IGMFCt+XDJFoaCkrv_(=c`=1mB;-g_4N8!FpHZSghZRfF#1{xymc{wJ*5lV)WQG@7v-?mo@nVTt<AnsVK{6kq}x$B*scP*=&Ibu$lGjF??H7Ncf($7h@TcjBSGsvqlsVPar^(F~2n!#XocXk3b--R3M0mYpGFXv?K}^eup|7dwsc7nOdx1)U&D4^sX4M5#8^F{&_ZUz_=wbUh=IoFv(J2Am*ZZR}UeE(%8bi#i^_sPE%CeC%Fohl_T5<VobK5p)=|n*hMts!f&P>+xWF)H3lAw(?`uJZvhZj*eD>$K3Z>hjhY9Qc(_~X}3n1%JGO|1eT;wIQ}`aqxRMe^6D_oYR-F47~sNtR)bSZ9;K!0mu&m~4vpsD4$P2yNDFf`;zyMZ|Cje`A6<VoV&bpCU$h7C4O776!E<x6`J?KyWFpVQ%3U@X7#?su28Ts06l`7iPzSKxiz4!u6ioWXPz9icB1d+xUB7#qg#V>xFFzb0QVFk2M2eB8fP9()>i8w<q*Wul)Vp9}%t@tuSL$0m*q*hZD+ifYCPI4ZR~q7?JROPx8Ba;&fkdhvW(!bLbKQX+_LXwkQh^oS@&gfO?G8v~FkSXFVk8z|9Tu}_hlwM;#^8Xg4i{Kq$zZjr*AAMlaj0X_Vo7n!{;zNbKFb#RWL`FhS22ZzJ?>k{>;=@~$Zk7M`x_C+yFPVfBuq*Ed#Hk$#p)eG1(n{7d1x8+_S>Zi)m9DZ0liTL<K|y_P16XFrwK;LKQf}bjLO%vHe2NVbOU`}2MSY#j}{&KD5;}6Q?q>9V3#Dh!rx}!OC+Cxw*grnmxl&};mz*g17YQs4k2HCDzP7bD?91ss($A5{o*Hp?>|kE{nJS1G+HwkfMHDgi?+qasVEO(93TP3oQDF=-;g^7|0h|(SUdo))u+fk7T&pnO_|md{%P>kL56(;4x8|AkZ06N5>sS=e*cuWowiH{OIbkX^vfFpMWiDN2n~;T17`e;_63?#GGRRcD+1J_c$R4G?+?fn4C3>N7)ujf82~)<&n);l@#UJtn9}z{nhTXA{nwluj#M_9{yg8;N`i5$1h6gEAhQH$>H+SJ?qw`i@(@f2_&)f$LuudRH=RCs)Y(M}Dufh~H}1bgpqW*8Q2>s(UF!zdjy!4r7z8@m?aaF~|N2~5tJ`~IC3_upcpjTRd)JtOvEw<Dr>DCE5jd2OQro^Z;hU~xXJ#7k-xoSIcjXOE;ZYW_b)1ZE#^<4_v;Z&Drhnw9_{UYkW{!%e1R>obJs#=f2!H((mB9M;l1YC)$T^&%Dv8iT`niWGF^23nWDf{@Z;9i5<v)FLoZVm@$546?kKA0ZzCyDRmVqKpb)L6F2`P16d>~^X2RUHjDb%5;;~a#u#QEtq!qxD{W=tR*!i*4n7N&<<8D)HtGo=g|qhJi=1G^q|L;rtvHeWamPdD)4c*|9sQvyHSyXLJ8t8+#VLRw*f9be`bo&()fWbX52MPb)XyljHE8e0P~QANnqsr?pB`)q!9ycheVcsz&EvFR$mie}de=?^xh-P<T-Q{p|CqQ(UzM_vPR1@{(Epp(Si8oOG=pm{Sn|8gH>mF4Um8!oYTcbKNuJAsfp^&};}&Ep3%$Jo$#im$lQ#xIi(!5eK7lhK^5hxGJxRCBb<&qRSq3di8JMJBxwpMh_PZv6u2(Zqf2^Hy6_yK#@060&7=JMCVK)j^{G=a6SzY#`CUZj5N*K-JZ~fGCoNK-}bDCK^nLYtVi;ga*EfN2cVfC(4W$1VE|!ldE7zUOH0AOsQINMv<YKQ8_)M`c39g6NYV7?+Bcvq1ophFOluP-T;65JM(yaODkF9m4W^>v5j?cc!9TM0uXWu@V~Qj_YN*zm7R6!;^d<0WSkxy@DSAdWN>piWB`9C+i=b{F(<Bck)zBZmIq5)woF1aY<4b?A?Rj#Oxu0JhTyM1#?j`+fwzou$SB6O^y$$q&_d|iyJhd%@E1M%M0Ji0nSzerlxD1zkr}_|x2#ywObWeoEw4%KMUy0|Y7z=|0iy}MKAZw@cmdyyB}+{tYGlfmWd5j~wSRRm7LuAhC#qI}+QqbGdJ#doUE&B711V9JcvQ8^KY<U9EjFC_El7to_^5jtoZ+BqM;q25R%wad>JSc^V;lY(h{7FWSMw+^E{Rwr?NW}&UC)w=G2sV}P5X~OGE}OS*;Ze_?G2yN{nlhX?QnN)MW$VJxY+GeA@2Vv3hha?vm<+wto_gpMhKNd*)2ajE$1EM0@aj9%-1R5@Z!(A-h_`C+0TilX8@-!TtkG&=oL`yH$%Tg7}UyTnFOBm2Z;fthQQN!)DZe_u3;6@V4vUqDq-8l6^TUU6xcnXFyFH~!1wiHULW+iq!cT8a{#?$CgN_IJTR4si0(emVH5g)H%G!%if~DBxyExyT5|f7D~*+A%~APVRFcIj!LxaCs>5;<5mLlO95UkczOsftxzH*jYV{L1s`S{^8|p*ASL&DKL^Wk8og^b-wORniQ@wg$O62Y;zUF|Hc4i^$fyHrHikc>SSzFf)hC*%^&WElFf{7givgF`pR$@fp-x@2o+F(~h-*IuB(nV;DMFGFw+J1!43l)P;ca{5?+SxXz!Afw_k1tdo37R#meIY8{-TH3d{a}2&vi!=R_a+n;*a*P@BD*C(ST0tRCc6}%;asFM{>E+Mc9g{SX$eza829`L5#carZakx7K4d&mj|TB@EmoaNxsMU+kI<Br+wgmoJLH(cD`o_{XRhYe5M_pHJzcqxwaFkg9kX5%IcCVSj_!mD4SU5eqbL>bt$K1Y@1)MMd~qm*OI|P7FOO+N?mG1KicO%;%S`~fSc^F<g<es-iulnv9-5r*=k*^@bVK)A<x~WFAMlu*c4^+3jr5SJEhBb0VK@A<Or^obM8M#E_7@G9T0Q`gR<WtB^!N0d_CAf#i&yS-+c0oZ`p%h=-4_p40I+~i44*y(xFr6EG*^S+zPIOrj&wDn9gMkNSg`(r6e^N>Ot8I$PVt#Lnr2EYBPoI4o_f@vswUIMLM^o<A~`S-;tJ7-e#mjjVv6*g-NzVwD-){8Q7{pHvrwlqaKeU%PM7Fjy;@AaZYI^BEJ7om#yt8yskj%qFudF)0LmGuQ{@fS7%)V8$l%R+?XhugH@4hAe15+I|2O~>uf)b4?2f843(LN_J?bnA!xEQipyLIYJAtx@aUtMs={t$iuf-%%P}`*y;UGxEwps_ClYQr^@^m`_C5&D>P7=-*g`u-orGyAeYV1IZgtJ`s7(YpgMm)-3m2vw;=BkD#$V=MmtWI)6L{R-gYr+|DF3C(jo)JiKYjr7Zcm{7fCHL|VUj}H`6WQQ;Tz^O=iCCP!BRtOiLVzJCxZDc+O4aIW9tjH$CS*vL<R~Q3Cb+pQHY3}<iSV6qFdZ+(;LZ@(!YDf+Fd9Y=?$=d<D43r0PfFhq9deFu2<zF6Ox)gyKgZ8>4-*p>E!#zzdkXDJ$ZcP%sTiw|&M2{L7}{dT<A~(i-x3<{+;Ui>ZNhxIH78?~i7K3qllvARAQ7{M?&B)CtqP<ONM@4<|Ir}pq;)d30TXQ^$-iu_)Zir|!|6bjOt|){6`f*#CEe)#ft28)t_KRn$QA_*m5R4N?gJfbJe8PcC5F)Qw)8{4^Z~)%yg~ac_EY79wpWilCGDxZr1@5da65d>5ij8}XTnHb(8k#{W2eU$oi_5@^45e?R*`D;0oaixs6_?RS6z=Ds&|259zX_kY`9wYrf(FUha|MnxQ?*@q@|wEdPUp$a72J-lXQy1NAn0O)5?Jsp8i!IpT%GYiHK#O4JWKGPLkLJT07)!W$UmpRh+au1dN*Bu&!4Go41YX>9DDmd@MP_XKUr*<>uSC*}!H`&DAdZ-QlNgkwX`^9lV|M0Y_cZ*HO@I#4|j4*p|3;vk&EPosn4NXgQr1uJn6cW!PZladw+|Wf!OTHH<1;Ji+10b0n$H$T{M=hn%aaBQBhcqN<JBonDsMKih{^{NoGL#hD`!?n=A0%ApaCfROlK?QweO;AT5I;2Z~OIYB;Lt^rpcwKSVqc6ck~mTv>caAn{8kSK+Rohc(JJ@)d;_?ZHf9hv`lAjJ_gi|MOAtF%K<>xB6m#5K0dQHt-LYhH5y&pt59X8-Gp<sD(z>h?ggU3r&HrtIY5c4%nKBAGj^6iF7MbDu(knmU1%HOVV;srd*Jtbf?Lk|feu%dId0gR;t!oe1KZbzRLiPTF-<WQ(csdQpU=j4-&F5)I|8w^wb@!TxK-pa)fRXdQjq%jNYpTwH*bUa$LQq8_ZgWIQ11?c*ab<bMLn!RR3@uo4wLLskjIqrkTw=T*+s0RR95aH}?4ao#Q|lB5KC)4u57$PfAtmVR(9`T-3BH3Acoab)J>%&~E<;WJ0ck#he>$??70W$o5vX&#nlTe_x+FR_h>0zk3*D2MTnTDpP37Q=b}FF8OCyZn#t8)IN_=Gnk9-0q=B-*t9(-T(U^dVDxP!!*JS)E4X7vo_o(zQfmXDbH;95cYfTBJ^fGp~v{?UUVPbA1H9Cerv_Ren+2lf7BsGrjXxz*xk~}Nn38PjQ%_{d_SXm@;w-(Yy8|a{xd@jrqe;^PJYy|OtjM~!a#xu0}w7q69yzeyy`@1bx?dQKvT$+t!_UU3qUx4HKW>Jh+TeIqV6BIZr*nepGS8GPf{qmA&oKqj1SHN6TW9L(OB&Ed!Q-fY#(4_62>?CeViY^e_xDIHWw+d_j%LVJ7>gx&t><M|MQ=lEn9A;ODO$iyHk%IA;*sJ`?)u|cg_&*bG+flFRKIrilQhAQcEJ^J=Pg9QYOWcAmSg)LO4VQ3Um~ir^ql14xWnPN1G<6G`87r$|qs;jy>n=8hHp&U}s*%oAb;${XKiB9MRpQ9-oZ=ATHH>Eu(z@?VNFR2c~xS?Gwj1-S2@Y-9>k`NnmV~06-z(*w^p=491QU`h2mg%yS#ofnh_K&3x`!YkUv6@M9?*-nZ)hEY<@8HCs_r{Xi|Pl_~&XW(e~7+jGBiI`ru+T|(yp7qj9=7tF$d-nxEh(6#6qYe--c_}Bxw!0WGUg+V$pWmM1u!ZN`$j3Z!SSB8M75ImlGbt2A>7q-Tng#SRNM#wsTdz$Ilh;3A@n%>Yd@IMS!4Tt@9VQxiH!8tY92hIco2pCiY9C)Y~09-)FJGm<X9w3oiXjWU+!?GaMjqKB;?$jm<$1#~;VDRoPtSYV2B)pQTX4q8N3uEksVRIr1P(V;{Ac7}GP&2SQNH8$qMI4}0_anw$YMCe*r(*y5jkk7252!<c3K0}ey*#>k{jlyBVwrn$QJJEyKfm(^UxOg9PK40OcIw_MI78_2y*m@<f@0z?`{m<UkBh4u(?wSRZ(SQ!y}n&E`(|*pBB)hCbDB0$MA-VEd_Lz=e@?FD{e8aoB7{sQ&j)EU{O8%yMd$oE7-f9-ru&@m=|ejGX*()C{(K6hgVDv7{cpk<<BRRAwuD0X&+)nM-zVS8H($SlG4tG^bD97$u|T?W$B*#eO-J7!#5;%Gp!;_?<;u$03@HC~>~Go5@VTS@E#*4|3l#qRZ+EkwN{5kpJ4d^xl+j_FG*bBHdmf?RH}C!qM%ieL($UBpjX&v}qwXb8fPjGT<?Qa+kj7acf`la~rvA;1)GEHce^UCwSglo67mam@SdY~*to7zo%YeWppNyJO5#K+b?ycnbI(}ukBUPiRsG1GO+j}VeyCd9G%RyOXp$v!;sVg8NI51XCMXk%&S<^;MeWMSN%p}8^>tdOHsQnqkk_lIkRj&$L|2Q_xgIP@72gAom&CsCmQo1&!^`b#0!@}ZmRW_BkWj~7~WY9VslzHw!zD2fE)Q-7GM6pb>K$Jo>&B81iUVFzPXrE)$1ED|^L@oRxaetL_TQ)3sa&+BL6ji5bqP8DCo=H+6ubM;hp6g~)RgbmZvvne?8J3wG%Y-Ktf}lr6#V*#HFDiyE&Oni<6m}q9e#X1JkjhFDiRVM_*X0?gttMHLgriamxl|<ls#mRTarGc!B}iaiXubqiQ89>76cOt%c1aSnHG+Zxg9QuGO3zW$d(II7fFi<b>l-4Ndx9b)z+j=7BXEKZZ#=wb*kzGn6xFkNLXH!us!Q6+<s!jXE4$Jqk-Wt&$&wy+F|(XA&cGi$f-(~eiejo#my1J^NKuBZl@zJ4cw82Y{X<>xv&v$bT1=VAsrv#rwZnYqfhG-$3>q3t(TFs7!qP+1Cbdor>9m8oCmTH3@MfabU>ba>7mdz9^}3dtUR9aOvVlWY8Jd`2m}mlk2lkGUiHV8Iqw0z!t`cU4-lJB@P;7y!>*DG{K~#p9iYOMzT%rrpz#VHvado*cWHs2jFaWjsLxXf-NzZ6248_Kw$8!;8)6ARp0BzWU!m*jS0-)e-uO6UPVt~Yi)xd%Q5NO4b?rBYtDI-HhY)_JeYS17d>k_Cp5{aSOusLV^UZk2*G(yEjMc6#HZ0F3#Ptd7UDpYlkVIEAOz*IPF&NjFt+8}Xm2RX*9Bj-71uMG!FlJvet*mlb*X)YV7!cN`Cj?Gm!c!NDssZ=DB2XiJK7TF2Hu8Jc=^Cpvs1tnwJxr%X`<>5M9mxeK}s>K1S|51g*b8&dAD*wZSx#ve>WG@z38Fkt5Jnzsyr&1U4nY21EFdP^aV<%)EWGxkYNwmA4<Sg6J#FwO%YK^E{94BfLO~Z<1-j-|~w}sC|k4DyE&K?v-5Ei|^eq`)<glFStzj7#<%rZO5)S>t^FlNv@kSFKSO?lfr#$rsZSu8b1c7oBNDpEyNrC4~9K1p`M#wa_PKkxFBu;cfsjNHc<>BpQ0a=d8Yd%U_4$7#dIrVE47ve_nV?vUe0?&0~()y?EfG+iG4uTkdMqy9h(--)(*+>Tp9=joz$$k{YwWc|-sRS}_f^u49tF=|?|_nz;j%&p`0u*`V6^!9s492MJeVb#R~IXW|EpANmlGct44PUh)br5>VOf_!cFj1W6E7kA5N0|e@z@lVyLIP$p0B6}68x*=P*%0UpWV68MX>Qt%J4;nPIYb!ZTQgJR4OhRHa*tu5b&dm<;c06`Tk7DGiRGwon4&zHx!P;r`t4ldH-7O=vsaNjkA)HL8v=^#269D5t03aTa$s-bZJRS`)AdTaF^g#%f%uVG4NhutPa0mh!3yea<fB?V%!XN<vK_djN@l2)X=)hDLL#i)3!=26Y@PJ5wAtf%|nF~2D73gG$co3vK7Px|4Lq}j>PmvCvXsvaAbp@3_3zz02#VImm7B1xa);it$J&uEBvZCH7M*L(mh^VARS3(NzD8trkVDr37iA62Vv_=$6D~`U{MXFfyvs_N}5D&&T6oii#&Vy-C*4wMau-XIK);X{wh-i{XF278lN7Oq`P|F;~lIysz#XknYU5EX(#m@e^3a@_&SS?H^U_ETUp<Ut)*VGqKUp|XY<DmWMK+iZfwu<s8WILrYf)V1?2Rz58-7-LfLk+2TAVc6b>jvkM>Vb<x@x=pvPv-@u=U00ng`|1o=$6l5A?tt6rlMOiZqsPk@f4~sr3@X{64OO@1L9W`Z)LgG+yRR;3u5LPHVW88_F->5Et6PIZ?eoyGwQ&12!ErZhN8oEv<a>&TAqTtTiQ&yNsMTVqh7_TX!A@`_>4eLuL7%gC|Zz=d?OFeN(AVILGK0c<bKBHLyc+BOcF}Yws*-mI%8trhjsN48jx>XT6`$eFOE2k*#f>evYq7j@qf~bBl;r4Tq}<wyM~oKj=D=;i(#eGTTr-m9&pU>ZBm?J`KRtwXu!vj=h7fN|2%n7>_V)LV($8iF(2D)GbxznL#uf5wBC&W%uJa8`=2^y8j^tMaEL^*HrXaPicB?sN2C|_C0|Hi$EjdcOKx@&0YXnNBiF{+nivI5FsyQz!AnMBS>H>7sgwDLB}yhMPQ_PjCKv`1wFoi0(QOU0(aQl{G3nB%>KlGiz)M}zfBWWDbAvH(p`KNSdv1#aE#sZefa{|HEO5N($kX(cDD+pG@)eJIDJC}%5Otrl_rzsg>j`)40LdHl>i%1tsj^ea$nDHraZKo~Jd<sA^9_-SJ920?bWr66Y1&_~ZtE!SQ&^r5_8v|dMmR?wjs2rkZ%k04W}W?Huf?v-YhK1Fm?5A;6@U?V#tN@KMr1-O-r$l5<HI1W0`C?UDBZ=b4$ln+M_oartJ86@ZVOSAN7~(GCXclC8eW0lR0eW0;8Z4~k%j`i-pBBIHEMLNn#n1<kYwVC;dO18b*zKjlLVO|L}^81Eqp5ASjMBQr?`7k^{r8`je^~(3UvJmdwL)&V^)eQH$T%H%Je%oR7Vtei3T(NF7@40vzT2DPxDD2a*t5@QKPx!kMKQ)>abBMGp@0%Cc0V{xeBtdx5a(+I}jBndvZ-Po9xXgZwDDy1~0UE2Pidcr!u-gt_$s@`fGz$m)OVzXYO&9uPGyC%1&k&E57(a))R^1CetM%IqvS{&=!eo0oSBaN$~0!E_BmjzO$TPc;B7hlfaBUn?eVuM702ken3PQxERcaE2YWJMq~aj<z`|S&qlA5P_Qk4zLcVCqPppbAo6<;vk@wk=!B(;iEYF`Mj??+ISE4#lHNb=hy)n*Ps5sb_mNUqI9WK$q*-GAW*ljzo;Fs+D;>xW9>iNtT$nuXF7d=121Y=J%h`20on7#Z2ow||)%p|V7!9JU1vEOl*9{7&MQI1!+#X?eEB+G29Q8h2)m59|9|jp|k8DCGT<#8uVw3M=mBv^d1M>B;7@7V<Zfrp#&c@MIIQ+1}Ea-THl74rC5-}9;XvI@*gZdAJsBVbzg{{TuOXXhFAlbnEaqIHKwpj@@wYQ$(NNXk?45$eK(p1IDJcwUgwdywk;ARFiy*hIV{%NfQ9PBGY?6?k#4XE_y<IMe#dDCGCqKMP(1|7YKr*xu?`*N)171vp1YK4gg1vsf-`3Bon^}5N~9cO+MKs=}^(Xn3`y=TBRa+p348*|7ukAK*dU57IqC8|6rQDixqLy;*W!*)KhYZ+>sHB>5!Dg<<3&_zNCZ;3krFAR)c3ziFvmfb2?U{p&-geou8XaKpHmb4HEwVM441B|K_#|K7H!P0@zGGaS{*I!g2DF0*=KVV=Krvsz>iZliE322wzG8v(c8~=JtjIJ*cbC}fA!6d|J&7Cls#}A{K+`dUE6&k%LO39Xfdo&IjYg}9}RF{-$iGhW_Z{IsPYT!>C-|N;0KkyBZUE!SAEMY<^iSh#??X$~UG6X-!q7q<1I|v=p(`xN@bT<|<D_Ac{!lN$}fYVx$*d9(Ql83Uq521)dLxDxY+V?8PNRk*T;$>FckZ6zuIDn~$|1+T<{c)@&8&}vPnGwZYP$&Qh7q!NF+HoD%UITG`J?mpBVs2!;m7dMrg6Ps!$e8eDd(s&ahooM8?^8tRe)Bn{wJKrgiCJ|(9KQxZ`PMHA62rt}ASVDq>NP=yDC)Vw6Ku1Ina=gn%&VN*DOybKuwq`c(^hAnKxVK=C(wfU-9jKJUh^9;<11<d7&HVz8+NvdJX!U49pqnL=B(6Bz)JwqPZKKX1(%r+xk2J5NPB+4Ns~r@9%kXpsij@NVr+q488vvGmXbHnZ?{Gf3z*Xd$&by&fo*wNq8F#jyHX(~dHepb5#rb4F_c!f3!8UHAOBBaMBD<bZGtmyAApxARK%i++HTY(nr5RaWKy~pZ<JAeqoTRb>d6PLk3_P1rSP)h7f7?}K<b_A44f|dC!SNwaeQ<#sMTVPFj6zZS&nC*>CdLO=WE4znzy&0Pl<0r2yRKX#UNn70;d<&o=wVev?c@VkaJ~+2?ZvQspj4j+M4<}LjW8;MAcpC#7ro3g2=2zcR%?c!r@s`;Iu<Aj@M{`D6tz!K1$JVk!==?m{0)E5jkW;WXOD0+j{M4NV!to4F1~KU`0eL_q!mvZti6o{KqzLxr8z-tdOJpV|}D;$-6=7X)>M&;?rzU7<(bbW&n$+jl#&a(2VF#EpMl3&mBqzoEsr~T!4dDmk)TKJ>{k~A9Dx^0RaC_)!vAo7t+W=JcG)HY24zCv_o*n4*m9%vA2*Ss`q>Rfe+x3SG2$2f~+hXAKf{4HchzfH&6VrKzABujjJTR@xv-hfnM_tAS^lJ$|jD7eEw~kZe^1ab&7Y5hzg+-jed)OQ~zjU$zHEeHvUlw$@0u50u7c13F=GHSH;r@;oKLneKR_DmlcG6Ja?x3AJHSTdJT}{E)FqfsmZQSlSC&Sgyu*_7-IUw(qa&XVvN&CnU_08NueM(?=l;t)h7yj>^)l~<V_f$7$VV*yhJGY3hr0os9kw<?up@v;~1tw>$Va&qDE^R2nD5pnj%O*4Lwq&9!9goqelQ?g9*b5>qyvjIz=db&|<y56SvBu|KJ|j7H8+RojZ4jL6jWCYxN+s^)Plgwd{TYo@UmSkN}|FdJg9KKN7|DS?~H4VZXXS;yy&zLfY<tlBt%`IWO4M?wiW+;#$5N_iF-!9>Fx7yvBxdS3HLD>nG)OJK!>)BXob{XYbBdFpSuU$j|`ULq?V(eH9W#WwgKyv@v}I$Qm~`OuzsG(sq3w4S@I)2-?15e&t6uye;&-@|U>RgAPbS9=~Ha0qyio2ier2q!vqq#FS4PUUb|U{L9ADIt#&REWb{xk-%K0w?a;^jnJH`BS`5##k~o00)s<AxOV11#&}9PiWg`n9UWjO+Shm?m<Ua_-J&rbq$WQ;9$L2B$4<r%VuMKG^lZbH%`zVq(_<DVo$geaKoYCENn;6Xwu*N1Ozw9sWl9ffeRIT;LwCU5B*<@sX1cZ1kJ{ySgf;obj3=PCuE{#jGAv2!l5e?)3kRltkfST?UNkNN>c;b3`xPj=nnwmsZVW}WXSA#Dvp#jR_hw*Ef4qY>1r^ZMe;RvgcocDko$4sN!WK$mFQCkxB37XcB>C3RJ^;D^^B=&!?;f>FB>M}3Rtkc4;+#}4kEa&Ngb56~MOUg|bj4Ka!eFrOe>|ghGr+gLLDXW}SNlufQ*T~q(m_XCJ`33!U}Dx%1qGJnq+f8Uydz!kq-SiUcx;$&p!dmLkJfGdJk4_9(ws3-MlMd;Q1$FtDFuLtaM!!1aPt?I)VY1n&M(YD)=V@@Y#u<}3Qy(UdFsS}Z;E!}DU|U+H!W&i``&9VaUalP-$W4=(jkE-;$FqTj7ZIKd$<Xzxa19Uyrj*D72d$RgMcvF<_Fr0c#R4z24G>yz;KM7J6`<ILxGB#T_7&{o=}8rxs<&FV(S%iC4|fCxLlB<UW=;&m+uiU7ag!T>3tp@&<?M&_yaVv&(}S7*TcF1Vs*N;?{Z-^xj~uKu@#3d^8-N6#0nUkG3QiBfk-$28Oi}S`}78z6}zkM*D0>pG;3r51={$XW{n1*%;VMPf*Xke%0RRkj+wJr&*NF9LQ-0;IL5?t`c?2w!~xqyH|a+-!B9V@@!UH5`U4IY?0StkI5Qcw8Ub<o&ACFaE3sM}jh8WCuw;^{&{4PtzpbfB;_vt0<Qej?lIaf<Adgwgq*3sA-ylE*pA%cP$?Yxx+A<e4Pp^)HH(H6^mheA4GKy#qDSVTV$+2K%mm~4c=LNWY&oX6+Iy(Mjc@9_W|Ie~!^}b)9M6w|tj<9JTH`_&JO+AxMdYd-e+pOv)LkMKP6+((o%nwX`^S5<hrX|71TQZd-(7?_K_cuQDQaEDMKtGLS3kWl>;vLLfV2ByOvINni^br+3P==vUL+|T@Ax)R3AwNa6_*6F$EP7->h2Ptwdo3VgYq<@$5;F2JG<5F^##8)RAgsqlL$+P`sV-wstl&XypFh#|sJI1Qk``T%Wpl*1A31VGUAI9mw~4^AY^cMK$lErhyv!eix4iN>s30cmv)?)WM~Fy3`!_HWf;4gNu0ZMn2B}&1)3`D@>eOd$(?caf8lT-9qSR!?m?zp$I5-mx9amn&iLtU`&M=rhbEH80RJH1c4EDED(Bma;(b^R!g^X>;$qjg!XRle(kM>oRR*78rhjQS9R&;>|ZFOKUwgwCxr;@IxLSgi0OrFKB4kd}@7vuVb<MB&t9`-!MHjiCV>A;v1{ANclg);{=I;J!r`>Z~i_!AKvmP|6{KM~tNpG#)PopKdRT*uqfP$J_OsdD=Z>ix>mBV2!N^l)Mgvd(M@UJ2|x9J#K9&5d57G2}<)nBoo+i<rw{v6n|s9;E(8a5!w)3u-ER(2-6Mfh@#y5N`vc2h=7*Neqmf9*hRe#hnAUU0CnMIo36=O^B~}%GsB`FA;H{si-lril#j5;ec<+ZljsCYh2|4$%$pc8Oa9}Fry+tz^Q+FizTB)F^BY;sn$!wM#&d?d|@w@Og|G<EmuKgc)cWPW~`z`<AkQlw-?n&FqMn5**a&YeVaS?n$R9_;Njdum`0+(Wgla|P{*v@%NBCRD?HJr9V?+A8no%r2N)O%UG<JL2f}UWdZUH71JaPC6@q}J7OsSc4cjQhOVO5-v(U22x9SCXW7v|tQCV|-S%Q}JxK}?G%9Q!sJ4*BrTuDswzGN?^z0>P2^g_d>jfS?}?5MGC6KlddP+`djhbsf%i_v40H8ykAU93axlt3^&^Ys~SJSwYpw=UddiNby+$ksS7RJ^<Isb64Wzpol#LRx>qz&X2YyqZRI=?;y-tb{gcIDB-FVnTFygiLaW4j5Cd)H&9?QwruGGH-!;k#CQA8#}|%85xoHNaXH8u4;EOQVl%lcWsG?IQRj!FTn|%1zpxXO|n=^YD-0Y0f|qVrY`%&8e+-kQ#zEkST1qIr)`Dm!&8UL4W+WmCDO2J-=cJw6GuC|t>)nCpR<yv|Nk9uHQEo^*{esAiZXPtYogC}*|UHGd*Ez}7RZvAWDbxPiA#ztk$cJ@xu_&Z?-P+hK$IVCho<_qZ+*QE5;_79BI~~^6x0zUp!I}>;O-GOKR<9A*C`K2*~p(BV{6*oYw4C%Ii8(RN`H<KLt~xqdi_|7dMlO^PUZ)sCeC|AiWt6j(Aj3Gk!e{k77M6T>-fdjC_131R`WBV+3liZ|D(QUMYUyPM$`ZU*2$2~A6~0k*4iI;Z7WDc2SBin(aE^IP#lB3PGL*vC?oL*ulI9RvlGtN<qy&wJnv?LxVA^go#;nf>4I@Nj@dj?-PN!Io@iE<JGnGe&O{lPvhZrssx0jHUeNt}z<HQC_ypoJfmx@&>koIa;HYxg*&kuqy(50Ig~s+QM8mA~h6bfmg^1ADKcAm1Y{xzP0lEbM;0V0=4`)g+$zkjwj;rzXM;`DTkH&k#FuCHBY7`$BH7EI1kYIpsx0x|XP{LfZQ&l2dDGFP2gwq-aGYOIHZ8Shi5v1t>ZJK59%-+=6(82(}V)vcD6;;A*Vj5PHPbvxe4j+?-)u`@uuFN>mdb__S6`p~Q)F0YgTG)4-JNbEHa&ad}OT+8`?)`7L=?@h$Z!{$gJGF+m`T5VB!IB^qh*ZDPpy2WcTffyn(it|WV|vJDTt$BZPsL}#H^w{dzYw9o!y6DDg~2;3hZ%>DP+geL=X#o?<k;=_E3Qqkk$ISEeWVlv_)NI*<i|ZYs?QM@g6$U_gQpyp%zW$+v@CT59pbz&bbhn+FFTANfa?{yeBD3h@&`4OGAG(dS(-qz8DtDUkNAaYvF|xs_!v=pAesk>H6;d_s+ojA6Xs=ST?@K%`9K_T*&IO|<0-7%im;k5B^>W_3sdMkAA4|EFz;ny>$&kqqU_W9;{-CJ6=a9|3pGU&8#N1y=S%+!6oLyBN2WaqX&mjbznyDeCUSc4|6SAUmXW?5$&pS9-fU?*rMR7eE=~G<l7C>63K!GNM68xKDE>VjK7l`@h8x@5^$o!$YWW4Ke?o|PWWqyzSYjd5U?P@yk>1xpzC8mC{%UAFNt4PO7U8ErnyF0YPXCInd(i{m*~+{d5B7Ky@8aT8_1H6L1VD#rvok0*jVFAW0@8@%`OG@2%;)5W#hR3{45Q*^tf9}G;f}X(nd+suEzUeJSmcmvi^V(M_qbckz&BoVC9`FE&(dcz+PFfd5;l@18WtMVgQ5+939!)Y;y{3xLltl}6#4d{%#8+F{BltztKEh*lJRB04h#>>p#>WzNQYFPoE^mxlpi5{!B>S5ewn9LZ63i&f^@di9O2KFFvnC1M|T;5VW^72szFprHh>#Iq)^${+3>&-2y<r{=9SS**ON0~9#Ovmr9zW}vp~e=hPp44oVYYD4<La{FcULCglPNMBHXC6rjoRP++N~?f@9O0F}eCh!}M8K-P6uj{Jw#Lf7<R8X;3w;1sh_M<>VkZEsY+vQ%b(r1YT4E$NB?;$xoRCv<5)0i^Vh*k5$HV^^n?ij*U|&P*2!bQ4;03$)1vuf9=jTLVn-ZD{-!(1}Fre#|1*+{$jT}g5BApUPRUs$2M4n$aPW!6;9OB=8})<h*RGPl5E~jrUDqo;o1b1(^gBKW)Ho=&-*T|BkzKUEGZ18=i)W)1bz6^3ow&E-l+McKyz2PMBZH7t}h$pFH;)fwS=p$2Bt>cEUh{FGD3<9$EmX7(oqYxxqxm{wXn|zO{TXRjsDxf|8?FJGF=#mDnM#JoLui08nWS>*AUYIn9<>Qn{Ta;AiyC$Ep`-nD~4y$WS#OtA(q$loPp1j_dLc*>U{{j>kSIM^85#d%SKVSq%EaMnjty{<67?3#H^TvUP2QQsk&uZ5izT}({9B;mMF0oYP%#4Z2E1)ezBlc>?Ajb3q!okuViQ3*24vf!O1bOQWi?Jj!Hx%>nJ?Z`&2<(V0uA0Em{^o0cudiKq!XYGwUum(9n>;Z;LB|8`x`k^l1Q(kDwM%`ZYJh$5f#N%RU>IaKysJzzP~bXjD6nk$88Mrii9c_19M%ER4<ySXpt!qpMuh*#9jA6!bcE2@TphClbtj_2@ffo-Hf2bJ~bZV$FxiDmXHa(nkj7?zw1^P)0a>k9f!elVXEI<SXwlyrv7;Z}=C|zL4oc<Kj@1Aqn{&R6^vcWc6Y$q@&jY*-RMwZwwRRwX_pfbGRsa63r~uYY?+a>hh8?Bp)_vZt`7c$4LVAbfwu;z4=JR_|+9+aY+8UX<FA)Qoy6C1}W58Vq;ie4CoilLsvKDN38mM1P%OArQR@@ouAwj&I^Jb&VAWbT*tjCeY8$m9khwfr>=0&7=n-gc~ka5R|J_&rYsJHdYhy-qxGcPd0aEK<=rEY)_8W?bhwA!fj5i?369ZO<71|)GT%dEMlHM{uBtnFsP31GzO2zHIC!S0!kKD)uCxkSWiNNtKn%f>&t%eoDO$97x~NJcbKr6UWG8a$1!G6a$TjFl445U<Oob55vuu|ffAV}^Q`jOqEm<fR!Di*ImT7SK!{y3_TKD*|XPlGc(c<87&gO=2HME#{!71dHu{a@pOh>>&DzCCg`LJzskGWZI{ip#{f6?sU%ok9f4lx+Lqij5}H^Gi#sIiWCtnW)HMwuw;O%=(fH5#tbVb~!Wpg;?w3Z9<icD!E+NT?w6Y2|)7Eflldw!6&1dn`l6xgUPv-+s~pHs?$ur;p1cr3yJHT=X2`(9iE|y==42?%Q&6Th4i-?5PwDngcvgn{d<*gf?q{P8t$BXk|Jx0dDERLdzdXS_Qr2LqJaqu%3bMr{=WO+22LJ;U!7|4B!7%VZ)cxL_jD-a&Qb)?gWs0vuW!z@+t0(rHW>**^2<|(e1yh&QM$TN%%{@-MS6_`-mF6FM*~adGA3X>3;)N3}p_|6pQx*`pSLc&>$UYZ>T^Y_nIb|n?pT(2ZQ<VZOJve396`v8ofUCD;s!KwN<+y5mu)<U5vgaOnS*U306nHU}QUK>0n1p?O(MVQix;|pEiz{lgd_6M=t*#BSw~Pu!DDaN0!fC<Xp6|+Hqn*V6%j9I;dQ4K5`3C{KSlx^BblQ;(qCg@yqq~zSjclyhQIx9-KM;L2vXf!@?zTaI#&wRcqHRDB=v?1#(6@6wxGq&*Ojh#a-xCK?!@14#_Ff@nI<HMj`euK(Ew^&Qmy}xTu$HrYB5YT_8;9MmQcrL`B|kLk>?J-_O488=sb{a*9JoHW#ou&H^}4ZCRx1r;JgT2N7qG*ubKf-LuuC3vVt^9URZVrC0*ihZFvV|K}bM0Xz791E|8KMB!I&6ND>xd%zqhI+;o4@fo=U5<S35g^QpyV6E6}z`dnE>=!@Zh*k!D@Ro2S@mmA8^jj3pPvfm@hee)lQxiX@|Cg1bU?QD#HUWi?1@24nwiIme#tkez`S(@qH3&z0&Od0g2~At}d_NZWqEQw?7&W1!&Z9cV^(-gtumrZlitvcSKkCDl49u2iBkrwM?#U;mEJ<1bSK7ixkq6=A7ZTS*Q)0_aY%D{({R%$#xnGkKHdv9O6Y;Z#8EseN^{#kX{FV@I$s~CMVVVQ_V{6A0!t}2t7M)mpZxH{$$N7X41F!}KZ9-d*5K2zzz-NaKEiHfcd6d!<lA(?8-p#~3$DDAclkHJruLZbR<NtH$1TCmx*LSWW&ve9po?I|&C+0J9Vxko09v=>9QbyW(+Xdsvr%no6Gf1g`ANEN_&ikerGCGb_!)r(MRD>D4^jc=bZ4e0aPBiMD2|5yxw|?sU%J&!jjcVY^%d_Z+Fdv>+LjLm+6DLo=_58Y^iK7n*eD$cTI`|0@E^;TNo?}AC=K3!S7wgOI4tbrKSanSj+-LQ~grxTQ?My+o<Bc_nV7&3`&?DL>;qChd$U=h}!w<{Ps^UDfF7~u+kb<S4Wfg990T>JR;T%yV<xRve-rr3C>DX9w)IrNqx;#6|pt^_TfTKDwX!ZwP=qcbRL5(6D4PH|2I1kW{r>-n-MI#~h5mjgxX?IBX1jD!THc3e(L9v$+xu{3CkRX>|N@{}Qf?^v8X*NM>RR>XqF(M%OhNibxwp$hoa-nQjD8OVCpKS7IPc2zRTW51^o++C8)bn_+C)1+KJxKSpkt%o|t-mnbzgi(j8ZqadCw{Ql)^&<gq5P7Ki7=m!RO_Akhv}0)D(odgAwj^;$&#Fp<n$Gp0)bPy0^rsa^EjLxSYx?*%^VCStRT&1wSCsd0>utrw#b6nxTMx7#~61r*;_#b!yXyiWnWS1tn^}^p^D+Ne^nmpb00UIlu|Wkat9kh=X?g$)EGKvzXhU{K}_+qtEGpc3^zs$cSCje?7?3A<fwM!!4$t>hwYjDF(Q>kOmdMyXmHEt5xo%4yb_bjl+>NW9owpc4mpJxVlO7cYCILUSyS+jV8t60Q!I@{wj-8!V=cw+Imo|<cq~yP>Y8JoLb@>?O`3nYe`0DWK$0>`>S$A*mVF+!fC4Hr{tBoVvY3=9J;zXO?b({&)7EXN<g8ody}#;qhfVZ5n^qz&)V{A6?L3VbaV1y+Ppc}$BKBZbF#R>=p%}SwGA{Qv@d*Y6-er+k0vsohs*YYiII2?WYJYG>sY%-{xjcQc2dr{=O?)fcJ3Lln&(j?mqx=*c-efN0*IoKKV2S(3UEq;&m&+f1@>`HdbR^JF3<C(9d*llN-XoUB8Mwof!?cJu8zxF{N!ZtL@lZK_o{te$&#R7hJvaP~Tl^N}LnN6BbsySS>i=*+Dj~Btge2Mfu%iOW8*f6ZCD}IJ%iLJiK^VSYjsG3u7D8=>12c6~`cFE&Y`szii-ToJR!ni^-Y-I6=2(b7As*&1HMv3olwtx2MIJ+OE|_2g&kL5n(rsEwMVn)<hIrPe?uwkF)V;Sj!G}@O0{gxyI3)zO@l1KjvE-L9j^VO?T_71}3iJVUK60Ju8Vz~9UikIz#Y37{SZw`qA)yJ7$i6K4)blGNM#Iq8?tehFiMm%lA}{{DWMhL267!8ZdbT1j@{2*dB_<p-14MLX(5v|nml@-`UHW+vKjZT6;!|UTrj0rXCdYV{EUra}#e)BH0kxtv;6RF{;Ai9K%J1uzFh+&yw=^n(S&Yhf4Rt@Q#=BrxklCFj=>-aEt`MRR={hEp<E=k3Il5~u=p7vEE{()^=<_)YcmFMeNX42Yq=BIvkd6(ISaWG%1W_cu+0O*B4}i4U_n*kby%SYE2~0-^g5#>)dvgYnH0{8(iOl|M17#nq+|za%M2^1!+xO~?S~Edq>s;(a)SvdKbr2g<#a~>8h5IZ<iHC0w#DM(>vZwiJ5pTFMZ|QJ-xu3*`ka2{$R0cT)Y{9s--5bh{N$nJ;cbo!gD2W`>VVg1MAXGdB2E&X{WSb=!BU&YRp{Q~b1<2E+od`_=5{5>~|NYfD2zuUs?FNKFItcl6?Jj;(b%7z%Rp}@wKfLKhw6>OsjYvZDIGMl`-LTKv<J7Tl9#fwNAE!=4V;NVhU6Nn2(Zo)GAHn?7qjg}dEsIpx<QQ>Cm7(!PknpS$H`lbo)Rzb4KX*SBY<_8k4!;m2o?`X1hWLvx2<eE3L$@K4V9C}fals;=Iw{J_P{BCOks<X{t^*kH^)CbdvO=7ZNy-;0);id7-$a=7XSGAvq(OK+Q;4KRUyv4?hY3OQ*(-!YwIb(=PXpa1n32F4pCG*Q8@Ed4mPzFlnp7n%D~ap1C(G!%Cxhn4@!VTJk4>hr*{j*42h9JS!awSGRrJc=(g{giI+>|O;MK??Lk|vh&=@u0unE9HXfy?darD*(XPlUZFa=*dDmYE91rnIQS}+<DHw`dCXV=CcE8iqYKfBbFBp8oA)f>5lShinsAGw94LVa4$3*5WObd8_^NC8+|`!_XQ<Q!JHDc?G^6LWIr_4?Zb9lza2fj3xED2g9vgZP`wNrbrb2qgu2&7eMsTw@~oTc)shF9l++8`0{J(b^o1JTnonSBWQ2c{h=}BTat~L<%R5P)`)&TrpDFItRGbG0DdTd67ViG+4)Ds`Zc-1y~1{v2wzD0JZ}{2LY4XzNqWVeoQ2-t86|!aX7EIKE@U0-;sncxfDzUtp##PfmoLq^6H0}i$HHhslow^m}4v22SZxi>iA7}M+cTo-l8`hY(u@>*a&dP!sH%r&y=7S3XHmx<Xessx9KvtiYD{=UoqsKVC1=#wDq3icsT*1M`$li(jQbSGn=w{4X<3>j*Zag1JJn><^4R?z!l6aBpa&quy<y^?OD5QjeIV6Xo{R@Y=}S+bYy!Yr9|GOi$d69;^S5dB8bJ`T*hy@<}|)*G{s}W@_Q&_1tAD<|57YZ_6r+A2PKb%v_HMGkNJeTU1$~rX&V?%SAOhg196p#K2(3xuaS(Dels{AmZQ^lZv`QRP9X`gEZm7`jwT^@m&JD{l4tjU3m4#nqgx0<R#YGV2*yJ6@xf{)6EgD1-e`9J&=fc!0G}7KJ}+KZyG~s*`FKyj*a8J>^Tbveys%>4K8?-;6f)5TBj}g>i45Q9i>3c5P)lE}_4EKe;pzkaphck&YG4~KOV0rL+HZ(=K5}pJiI(AYN+P^OF6U#6-*F@C?_%hBj<-^K%Q~nttDPu>>jo>9!e<NyaoCSBbqw~>@n9#!j`_7z0GLEOI7U&OQLrFA_vBjv3XNUXrU0tSkA{%sq^jcaBMtC#UG2H}(fFpi7*AvqL*x4+K^r4cTQ1u|pPalVWA03{Gq^_@X!`WkNiKJ8S^|0}z3tk5Rd7}p(h(a1aIh01VkT9a<u#lTr<?9V*zu#bD~HGnv-ApOVAp#TaF*3WCo2<TrK~I@paf*4G)<@>!{wqn8_NJhoM65Ll8o+9?7OzsI@~P{ii$R%Ui~scf(VKC{P8k%hhJLMzZpS;0=XKhP46O3XFa`?M|7SGa!FOJiPD|V#y?`8@8Ow3i4!x6z0Gou)zA$rx^6mOETNzQ|4eoL87i1t^`?Dwn0fbzjsTB?9`oIVj`VUwOmfxk$E>h=s-=}PYr4nVz1Buhok&0t6?xkAfi_HI?BC`H1xarfs4(y)7`r-Np{IZHHGBa&p^J}M7H`u{TuG)0-AWfdznWN6%@TLUZ%-S;+r`U;OMkIgV5{cNM<n9}o@4!2yFql7Vi_z3V}jv!J&_^UG0^&CfIzB?bGE9Tj$GZ!2n~57%Gp7(T$YN`fpz>ottj}z**t!uP&o}&_i0r@|CP(51$p(Cwo+~ItV|4iS8z=ak@i@Y(b8$kC24hwCqM;g0V199eDNa>>_%>7pU-mP0`6Dq7L4_Zw>_hs_=TRk0-gVusBVrF{c0J|1&ONTWGMy-p^yIUDi^@ECW^k38W~m%bRhzXH7~ZN6P3EoB6xJgKU$pYrygsdwFlH`TOid^%G&ZoYl!rN%h}c(bm@&A-GMfE*UAvf1?n}5XnM$7Y1u)pH$K^cQW|qXSa>c>fm!fw;83grWsk$_-Flh>If1!#Ryb+^>xGbpP{`l+kglzJ9u}9r(RMQ183@SxB6O3fz{)@l=l!D|v;ENnn#j!ugYAm&vFo9sV`VETx7x((bvOWE12MYzwEjPUb=WpMuIOQ<v7@A;J3Ou#Y4rMMT3J#6$P<FIb0VLBgP72tr6N5lb{jV&7OoKNAUgS>p|`?Paxi1JR(NHd2jQXJy|WtwUd9|~!zZns1}An60t*+h(E$1uD2VJsJS)KQBMpo6JJADJyFrew>yPdDUi($aO*BctrFdCBFV)?@qc)Vs($9hk^6AtwkGq1fo}PRjSQaqA6gqK3L)}g*ytH(^wC0HtfuK(eJHw0|m|`%Bc4?lk%GZJTI~cUJm{J*IZ2_kkO4pBB*~^IF6j~v=eicif!DN2gGr8S=ea8>2X@~b29Pr@H;Pc3qeLKHhfiyTyQzKb4ufj9E;zk;p22m`BxL89NlBHPI++!_uTtk;;tujz=ky^9-9_Vl?n^;f}T=Z{ckxo4%HR|gnO+8rF(vvUsFo2XkWsd{h@iDizt-{2X%5+<MejpOi2lb?u$|Wg^Ojg8%G%8(sNDpXCiPRM~u?%9@CVhAcyX-Lf%*DsUoo9A4<=U!b@f}R64G#N-dNgli;#b;GD70+MK}1+=A6nS^{p+YHCy2eT-a0dJX~6=z`%{z~JI2BcjureO0&$p6=IbC*x9SC2opG5Z7ja7is1c9m%P-EI8qEW_WOOg-VUETr*@a?6O%D(JAL^Eos`}<gJwSo~*~!p&1Ws6zzyhwKLP_y|@c~!f{YZ={ks$-*;T0Lh<^_LD-Ja|E!<~$~A5*R&o!ok&-T<zL!VqbNy0qsHBIp6|@4;Omf}(}tk`dtcVa9mTznUpd3Zmpc(bQ@FZF34h(y((fHkBqW|I329FY4kGG-16N29FzZ!UlQh)IZ%E;<}K*oeg_Cb+H!eTq^Y^V2iFBZAVgQ4;olt@@fBc3{pOouIaq2eKE-O8SW%@Mx}$hXv>Na!HYbZf(6d%FdL#|IM&cMvzdcRnZ3oRPpY1u+7C8F?n{o@&Z>I5D<QA*8am(9Fxo6CbK>7~2s)j%IMj&|+jLuJp3>H;F87D@*y|~6m_k&OfW6M>j#hMCi?E{p_=?SJSm=y8KCA4)iB7x}Z%&ciiCk0IIHIa@nDe?7s|6MoTcBrOY7oFeXHU<+i@V%q`O-xP?V9O6>?B7MQRJR+!)avo5;IXu1TPB_9Q?0GaOw0IaRV&2GkaLD*h?_)JKnpp8g-JaMi)Rw2^+2=w8H8ZQKNqG2x|!rn<QYY#_ILZI$)MDq@uIW+DlU#Fa#e{**zJb4M^PRNflTTBPQc<<(;E6x^Xh29P(p`Dc<k!%ZJV3QJ<`Izs|v+8DR{hoEelMd0ojzw)1XapO4lHEz{*wl8JNOCg5ndFE+BD(tYJhAmglw*f3eNW6~}QF(n`TRv&?A2E(KRN(vE9sM9>tx208;RCG|QlRvA{3e8a|9Rp~Tl;S}G<vC&+oHD7srJtt^fsu+1-Ujb$6XE8&>SI+=UPBaXqzK(&S@7P>rf!WJ@(5O<Zjb~^N!P1!1lULr>GZX@0Gr(%RoJBOGt|{gx$l;mNh-(8VbLRTIiNBFET+pf1J<wS>$m<_xmV@73RzHVqefWtv?o;1NiHrHBnRiRu0uH?So8H$hxLGGGBruqrXef!2rv)#CvCUhZi>EFj(i6MF@|GHdokAhn-?rz0Pz5th?gy&gl4G%G9W<4D#6o`M|MLl<TkDvWetpbYBo$TH=QUS^=@pRzLx`Ig|ZcZ2LB)40ZOjd!2`z!*ar&jG+|ZIukykQ_sj_EfHO%2jR>{5g<Xe9g<R=O0X7je=}kH)g3C0$oh*-fs-Z`+1ZYZJQ;@~h5S89*WcD2UEkiK+o$HuOVX-Qqm|MNvtV75eT;N6d19)(2cFS3^8Yg=O7M}liw^hw61xJ9*vj~_SZpS`yq1`Ey29Vf0G%~`eW9M#4;Yw&=m}}N8DMi1NZG+=@<F_R=59wRl6|(+r7?G)923z1trZ#%lJP*eT-oU!p1u&GA0{A&2wV2(gRCAOs#ANc?5aE?KQn&O)0^#VoiU?EMz}|*sxX;XW0bjAOOLreeaB)J23O&M&P|wLKQ3K_+FN!gyWPFAnCrB(lV+!9Jy+Ss=8i2zNfT~SPal}gjJ`^Egj|@$zb#5dH+kiUigtoh~UBXgfU%|sL2AF!)D9X#AUDcWO^C|!hm@vXfXrv!XQnij0Xb5%0Ce0k+2?TDZr7+52Y%mHEy)5GZ!%tmMT+g}uvGsLow<*|~FF2!pHCH8E4W!n8Rc@^*(A&>mXJ!Yqr+(vo#+^6I@jrI2|83bPi%IUg#qpdH<cQu0ba+7~l8v=P==+Eqi*MjIOP#TBu@bG{eu-w2uTzcqM5+#HZM?odHexBX7>$a0$55eD-{Ui{bpx)d`}_Sa1Z`T;_u`Fu!+s8YIi@hN47ff_Rkfa9w9MEJQEJBcHQz06uAfaKTz#7cdRh`T(LjK$$*VY1Jis$2yqi9Dca5-y7f-}RMRt8u6c!1?Ibz|)yC_EFA)!oI8N86h8E#ypAwte!G~w{N#DzNrJeupq^_^Vb*$^zscQhJ^{R;O`<&<2D{nePG0tIy<3f<vw+K36Z5{8c1a>I$B9V$2Rj3hDY<$wj*e+CH8+}L0L?yrAyGaL#yXcx>k5M;34or~PvL7d4jS2la;LQg_XVnl+j12^MD`~LW3v?9t2?l^ySx;j~}oVc};Xf%aBCT-=h+d_2xZpETG1}=zP47qWLQs&7NitzrCAMYsl+2v5vt7qOnw=zE#(S#|dv`d{Fd0gJ);Ir0a0{(Ct9sIZNp@At=)7}z4{aTftnwEovju?>qQ)*-GZQ0YtN`N?Y=a2}MXTR9c0KE930j1#g(C+{r0C7ay0mh-QpMX>yhxT8x{sNLG$%QExPM~d%sNqR>IHK>%9j1<>t!GO8oGC%wYU|h_)Y}a?$=eiUgBr65BLL$c<E^+tPFO0D8Y8ASs=uNne!aHhksmk{i<Ao<!1aA1@rq;g?}Hl4E4%YC%Pxu-Y0Q{UR2)11<;5WlzrKCtBLEWw_DtPWFTpi02ZvD>cQxsHKqM)~Utxa2_bG>?OA5PvSYGoYxi87NR0>j8I)p)|95Ay+)Fz3@bTE#!ZBlMj8Mq$m$)<AxETo6bN0-XSV<S<k{HVDmVv)lwFWs&X8?0b7CwW7h9`H^AS4Kk((q(RJA6cW9EfW0^?EM9#k$D+k-ChFQ?bWE$_MBJWSndzze+>)bT}d+usy3YyzcUqHY`PMMC!WSBDOepi5DG1PouH$Owd>TZ%?q6^-QqoD%sUb%Fr;bO2|mlKBh%?IO?B<lJz|Z~_lR0s=#vP>cEQ~(yr3W6+FgbxPv4OSPh(QYd%iMM`SN1nI~Win9fYsVzR>yWEV<1F-oowsx{X0iDkuR-dhc(;yoTxw&`pV~NaJw`rIVXUPDSb=T}*+@2d3iP;Y(Ze>ZiMbL8tTfvu3PnQ-Y1bmH%XFx8%`R!1XADxi$~{p)VJPV26_-!i$)Nl$chP`{W@_&6GwE7{M7e`H=j@>OZWFLSiq6H8Z6MmJld0DF|mbxXqE!ZVrlFZ}-b&^bELpZ}qSvYbE`)a?)#imo+HxRo@&0ZHDP0xgULDHgpvET^4rnqlJAUVJq|ZB#||Y0cGwQedLDMfsPn8YHdU!6lnd~K@nUjz>zQ(C>}bT1sp9H7BRA+OUEYxVM5pqFM`dF*J$>@7Tk_N!6B5H>ccF|tZKkLUSii^F1{789%uLiEH&Uhbqe}Ct2I+<0pc%rTrN=u?>{2JRB&M^Xj7{-1sR5Uu!3K{Oj^VR`R@cw0LCd9IFLNm{loy{!l2=Ap$n8|*8T-1-{e~2tp$MC3L{}!`2x$>G%w13Zk3gMy^sYz(b?hg$#Ml!hJ%ud_vpl8<;6+A8~*cyHpb86PEFb#2K?r;?tiFuzL>JEFwO2gSac5K*RTc>FHW%CI#tTD)7UdO9eK`Rc|U*zKYW`d@~bQTM<>Xd2!|rEtWUn!dzS}~4@M*DAS;E;DpIKcF%P^T9od3o=Ay%rFqV8_C%6%zavSotNfel8!&WzJ8BCl@_zKWKSstdK6MPN4+BOTn0>WYnfmIpSYrNKku^$t5RrUoE8v@XyF&t^I6Z+*xut)<(@L3#bMXQO@auUH$)+5tfBya@{=_8;TVC6Vw=`UZI66dEdtJ;bxmp#Fj)<a<MjvoN9Z3o8j7wq3>ywQ{MLNB|TJ&Ev$K-4whif+78!B)FPYBcy2cG{4}%!@lfYz$S7jiH=*KRtfQ*ukRE1ehoeP+M23-X2Iio>o9*9$p(Oi=;)FW37RA=dMx=xaH-)G9NW|eMOde>Af!fm@;!rf0tpN08P=_6y?fv;S<C|z>0?LE(JY&(==2SeYCb^=VIv%(wD90KOsyu8b?7ORju2rbiH58Ur{xZih+9Y{fd*6P$A03?t}BI{EaYp{w2FfJ-_Z>7P;W?BZ8#_FNHoMZ>j{(kYb!YDzLGrrb#`SBH5S86ZR-_{$NShwKBhk;MVLGr2MY#(4K$!d`2}J5ZyWvopye6>5fXuNFX<gQ@jumdVta%_%K1yqoupcEMz>iB=8{^FJ|M3wM}M~H=H2K@Pj6J1j5t$=_@FqRWZT`5f_fLwBSmE``0XgpU{L2Tkx+2ztcw<e=!j4+7%0LJ*ug;Fv>R}PVgfX*s<dz&<#%v5{#VvI(k4VtZQ!E<9oj`f<p_nhpyWQA*Wk!^MF2&Q0X#TAbB8K@D_uei62YV-6M#vsR{V)l#%TNe_0=3DXpHpq&1_WIoqr=iH(YcEWIFFHgfp@E}EZ-?QK6H!jyO;$bYYs%2H;3cfFkON2~zTdFl|!e%K^pF)`aD<y~y;qLFyTiI32)Q4o}0m#e^ArnK1m7-_?-Af2SXh(NdAU^*pSSX+f%^jplm)NQc<$VMwBU^Z5$P2fBx1ufyJN!KDaK|RMn2#@SyyAHx;ph!AGv15L2d#5i5t|D?L4w9#FQR;~3JBT;41h|@T9tz>2<QH$1hHvy|-YJ)tmj28M?JP_Ou!QlBvcPuHVl+nQPTnpwPp%8v6p;CmMuv+{Cdy0{a3-~93zp|WO_qY5brWzvJv#532e+(pud+`dZnpDtoL5;p;jy7w-jB|n`u|Z=wq6<~OMMLPEXP18<vI`Ubxp8}{%7HBvfF9=hK*)|ab>|2>IsyqhDQ?a3V5&4|JGv^S^#MJd~HN#I@TyIae6-0#r;7y3N@kEQhn9swTa5a7H6{5v+H;63V{$CXq-++Lf(94oEBna3I^G}oDP&ZF57Vqj>y|sfq}gZV;F%xS4kb4k8NZNO5`aqS)69D+(!YRd_g@Qg=%2m$hIR%S#R8hEGGsOk;<hK*3Be{JXk)l1~lF)8YmDO*-&cabMMKR%?#grd>SF7#t*+R_G1TJGMHyr2Nk$x0wb)h;o5sBSY;%|HX#l>7C}G1hIb)biuw9zG~fA1V6)bXdw=XSf*<)DS9ndU1yM4jO~rlK48y*PMfD$|)2NFQvolJzv$d4&CfDpwLWcpM%v}Il2$j%Tl<7c}+(B^!DdedHq?<JT+6sU%T)kO%5T~nM<8nF?g{(*c1!)pFyEb@N0`fd|*Ap3j>IXE0u#E$O%c)u_C>oItdInD>x>ohdqWs4W9tbVN8FUe7zcr*zk_Ee==S1uj*JRWabCgq%c;UxQgK^BYa}-$Ox_-M8IJ3_{@bWq<bY}p9_Uzv%y7MynVW+W?{rYTdVKB!#Zj~acZ?Wo}BRt@PZHc}VHi=m$M$GZQI+5y)A`3?>CUzh^z<h-o*Qz%4Gd>2LESGZZY|cSA0Ae;yq>p-(cMAIj=k2CK)Nq7qM?mBUOnJ%d#*_}AT0=BUj0eKXVb8e12=4w90n@!YTt=03NBTH?3n&`YgP)h%UYgqm8XA0p^~?uUfG^+3zY$~&$Os-#_RP%7yqu2qPk|Eg@y21N#FB-lpT;dJ{a~)^p)@w?D2U!cdhtEI!!|OmsR*$Kt8y#p;`=X~DRWUKo%f|G%@HgAuJ8GPZv?B;i?|L=)$alby0mGSFpPs-K)P>p-4739RWv4UL^wxfpew{?Bg@?2Jr)RT;9tA-H(rod0cV#&ri*R#WCa8x=gqvUItTo=AeiOi8L$?KU6`|740Tjx#0pyDhoNZo?34!s&p^RP7HnN;s))4-|GVJ=HKo09%Os=m6BJQ7F@=S;i!X+Wq;**i4B<aJWp4WR<3#ftqE@gMjd8xQbi=fQv2V?*5IHiFvsMjtPm~8>LQDwjaa@=gYR<C5+0j@zPT%S8@If5Z*K36y26o?#QsDWn4{FN~Yrq53x}sr*+A7lm<d-re`d2<L<So|uC$Tzhx23S~-M%m=dJX*xIH$IB@yrAQ=Elw*x=f~IrSi<**V`7UsC^MuUIE|~s;%80!=Uw$Y?Wcdyk9Hoi5x2^S?2P43Fa6EB{Btid_~<%TPmv2faY>IvHa=r(ySewdJ0T+PCVlb*lyn+tLpCh4BP0jK&;38vs+LQ9`RkeHxK@7T;R`oi#rCr__O4TXUxFY&5zWC-Mca!Y7r!0us4%3Eg1-|0mR#ubwy7w+#AWWE0Cv!`<PloV@}iF=ys8&qv$#w$Igx<>8CzQ6TZuH?u@dQyH>?Hfv$mhGR?>>f&eB#Al3*=Rd$KxGH#6_fPwIfmu#{Bw&caf`(ZLRVTG)LLbiw)HwOcF8t{lOyhoPU?j7uKPraV5^=*!nl(H2DqgH>{hY>(czZ2EgRD%a_fvk0s|IV8ce}P?^A<g#skS@dH-uu?}#8Y3N!abOP)6wH!8G0QuZur@yB%lN2Im^<(|H^?hvQKB!3^X<!X$Uc1KrJf+vA?7aQ79HuL}aaOz+E)giFhTeAECKo;lriA(+*XK!n<?PynZkR!1{W}-qyAvlTh6r?O*?jOvQ<Zf?5<NvbV%qoFDDF23SDXB|<0ua((SN7(<0uFp0`UBB^cG+)Q5@@DBZvbI*5-!J9#>9x7jgJ|}C7yS*#Hp9O5ee|6TeO{!!5YK>~mHLvc?Z;9zr$wJ#A+%d&1)_IP0d7+`Ie+j7^vR~F6qJB*A)Yx}<25Mk^OJP%q8n|iRGQ0UNQ#`#mk5KQ)+VgS&j_>RRr0gDSHWaf+mZl(^ytNvRF$jGHL=N;moFNsHT^lHW+rSs&91L~EjD^Vl&{Kr@1_wIy8reuojW@4F%?%m8Ir0YogQ0_#@f_>{kEsCk9V#HBdX@4bj|n`{851^46{pW)$qskUB-ZV}sBiBn5o@8oDJCYv;Go@tLa$b+&MpVm5gr?K-Qgz8m0}Emq>zHM@o*wKrP<l!%r1$g4Gld$SJ#kiaysSWTT<WI>ReX=%q~>)j3L&`cT--m!JuFyBDxtBg)1MIz3w18ItAv?egXh6?a8OMaTc3TjKj4LJDpN|{|WMJGH{)3)7x@hw7*$#qpp*2<{mC@Ew&5*7$B_5u62J(f(HFLwX+*{;lQ2*w@kSxfX!r-DsmJ^>Wmqpp<xscTCwyXe3#R&B`2ocyxzw|c;j3bm&p0vzFI2+u7Ckj?`55;+>%4?;!rm)Y`-U5-4eeNBvaI^SOuMsP{+G*&Ga@5`45D$>rAfPInPuqOSdY_uw)I^U%-jcVHzNGCPn1eJO6;Mq1^8^n;Rq&euqaUrh(;f3xhs*@<K@po-7Sitk*^jPh6wZbS|864Bmz4*5%V=z7Rx<ztMGOCxWe&2*Gkz8J5_ovYAY@heD5Y>bw3}<qGb|7=Xp{kqlo@u^nvKFb4F&(&fXhq;rKs*qW;Ql2i}O`1B@$O7j8Osg;vzz980=0owqz1=}IU-`-D>^St-T9x3Xb_8L^h(VQxM?T-$gNwT*Q<9w-MVe(zcP8OuRiVem!Egj&t@uQO6f?*kR0Pt=wOi7*w*kFMY$~_DRm@5@yMC|h&vbUB@wv)-At&w^MehOK?+PJrCdLQAK@v(qjy0RGqf=hgwTW`92-Ymf7jdB3>it82jL}6s3e1<|64{}rRfa}H^bih($Ka9Ncv8aM{l=Vm)U;7B1i!w%AgvXKaYsr;{A*JNH!gHme77}>NfX<IPBY{B6BFj5$XgFH%X**I}p<@A(XWE`uw6<iu4YIwuVo=THB>60;t6+Kz{w!vaAL~)`AXyx>CP>i+yoB&DYi9+UL1mIk0rLjAwB2L{sGRh@&fQLimi;5s%qyn7??}5BEp7f;8Cx6|k8d%t=g}brA>AI}o23xSXY>%1Y~;a+So*?In0|yjtb$J|GpcsxE7Fqg;DIdQr(H-|>dY10dGS+`7)Q`+$TM9o-8Xi(zahSa6ig};!=p|?YFF4=fUF}^3>W#|kolpY*h397#_$ugS}YkjRfcRE!U5^21$H&wpiHhnb@_9`d>%T#v9iPvztWeEe5?xj=4}X0V^GrQixW5P?M&T`8OXTYy$l6*P)NF(DLRe2vgVA2Prk?@uo(9>2uYzOfnFX|qj+FMV9P>#B|94D_yQGXu`{ZxsnDi$+Xy;A22W|0v;F?d7mLs%O+FL4dw&y(9E!@TFLD_XK^Uwke7iwhR#Wfd`p$5&{sX=;;;SE2OtYZI{_q8$yMx>JeLNCMEmC=ccI&-bT25B~Qw9tk2bGML;i;;rq)I332*5v>Rlny*%WysGnfkteP2Vy`yk9p6&u%=gD(tRWA+8ViA_(Yf09~R74d5Pd>1OgX<IspRyw!14XE*TOwT1Q(`<qod2<J&&(Cc}P-Mgg$51fcQK|Gd2z!OYxG&M<~<ItR>_FgU7@WI7K>>7S$Bsd&Moo6Ab0m=mB>{L1=g4-^KXnwIPvT5Z%i_CvTSw#nAGS;A<Y9y9sa1x?q1Zgv$Qj=Mn7o@%bTo0}21D9&XA#VMG`GRc83Zm!Pn%@Bu3ikiEPx2q^a4^q+q^$i9K>t1$uutVbE*;#(Z_aYY_WA=&*y(vJ@+kA(GOJalFQxf@o5*V6G2DP-2$eVe4r0FURV-<-TWCv9VP@S?N5U;eNt<VUahl_CIlaGQ*hPbmj<?Jx;h2lpzOISemWQ^&S3V`ByJ!giJ#Z7WQ|=k3GJ{$D>3gdh;+G<ww{@NazyvwIe;mTn{BA}0a>Dbu|M!NQI&Ma^Bk_Z~9wqg4&>f%PUJhxwbg!<fq8sboeVNBuT%twEi7`EKb7fP+shR;I2OAmDP2oi$hZ`Hb0cdP3r&mS|I{~mCYL#O8ged5EQ%hcv)j{q0fDng=DV`AK!dkUp=6orHq2lUKaCE0CXOBdd1y|>n4`&`}E!U=O^(>;AQS`Vx@VkoKgqalNq(I?!fVrmg5Eju_=xQP**}Q~#=wb?N31W~L<<S)ZK^+QO?$BSE^-<etf`!r3KVo27lwU4wNAsV09IVvwbvhB`JXNIhyS8#e6uXeZf9Z<RT@X!3$5Rd(v8pne7igM8#V`ag|5;V&D2d(Req{=ipsaVnXj9k*FbT7~O+8l5#mmIdUkVVRY|_IVkvVoZMC8+!PkXUO`v|>{pYp9?YPhUzR%t40tZv0&V*CAua#SD^bKTov97AmJxX-e|Qm*EjQ54FLdBukhM>X{3`Cj~00)vUzMEPumHU=xiqgKZs)c@)4n=*eXUnItze16UJsymnh$|DTMb2Hp_10?lc#OTNf<eFL&YqyRrYcXuuw`@=NBR?^CC$$D-T5#a}T2xP;f{k)^8aZx%AR;-pX>xc9z>gf_<0am2i+FJs%jI}ghgBWPe#ePR?9|4tDwg7@ePKQg5wC~4?L587ILU>iGi3gLB+;@KuyzzTBV+>(QJa^mM**?1>XhK43-ESRwAXx*fcAI#-@XhqdtX5*hAorXoIu*?vSI1`xdm?-9fPyR8qJoWNKtbi?k3A(9bQ(=ex0F}Ik3Wb7#C`~b!GnWF)4IH0`*OwDkw6%(&VM+zlYR68Y6+am*+!E-7r8={jysu>dV#kav&jU{nk@p$%AswnFS3#L1c1STU-GWR(5fQ1dEu4K@AJ`I3X@q>TQy8h&B-=TjI_CodlMzNjR6sO!DxtXZ(tc#t&m|ri>SRS0C+`k=$m8qUXiD%SCw~Fu)wwp4eJ|NVqAa+DXg8V-spF>q=c1jnim0>1x0Xxub3BrcuY(@&g8bpUYUK7936T)hRmxB939vl^lg-!#fp1(+`8(VF1UU8wAv1N8G+*D%vL7aKaGa@Wy8eLL~<LsjC~971jL2p@yA@H4#r@Kru)U^+JwG)m!qE88-r-I*5vuH#?_yWUI>e2I#fjv6lfUoT33*(W8F>?^tEakB`tEgM9X$slLPk^8cn>(;-G3^o2U9T{-><@jm75wPU<J1^HUwFa74!A%F8QoZ2JF1DovVTDt>%AD4*lPN4!Eg8+uySSm1a+ki>NX9O^6c;5FE*S9%CMLqS|E=JmoG>P1_(<F(K%(tjPL2)P;N&rXzO#qon^G2}WBRBO+YpeJI8P}Z8#BQ0TLX9f_HGJ#lW01S8sA(4t;IXHwb~9|4&8F;{<9311yui4a>F5b3^nlG&w1|IFbtyv`2$TfM;}nA0d!5ejbJ>!|cW&qSpEdC{CtPmcp^4TIK8^2>*<oaTFE{pZsa%S@(?83u_h~6=qilcve-9sO-UE<wb-mpJ`X0nCp$i`&1)bqH(}`85MgvQQWxV{4{BB`+uM{z7T5EBhJ&g)~nB$8h@=A@*XR{bU^QVCZ28wTP?zMi(C)my%1{6#l93+AZCGf5E)b?^51aU-raKIdk%XElNBt02rq#(%q)c)=o-^WEFQUVe(vTR;eRc*!5j)X>4H83`&f|HX-o&H3v%hI&j(R8z!48t%@Su#{L&I76hg}}J8%r;8f0ke=na`7xINmU>VNeD3`1u`QO$OJM9k|dQ5cKu}A<$|7@2N+FucmD<+OV5c(fUfr+@dl*R)q{_nO_UuKP<PFi_XPrCej1gPQHDv_uBXOEu6|^MqSPpi3HpgT$3A^=#XAF|1pYM_6*C5=)?m5C356Izvhk27q{wd2?ZS`{5@*67wNn;5@>0W;nPSyZ5m>kb7zkF#`mX9X#iNYv9>wJeWs<y6^r#Y4rh;KzcU-rwpUNLa*-X)S669`V&jP8jCXoR-4YRQS&#*CJkr;_oeOywz<P{-dB!}IWX=Wlf<T;Z!T+KXb9&)uGHzvVsN$HC*IG5rJatn`45v4>gLitEw`{K_-lafU>!AhnD#~VGCF};gQSB52rj*-qYu$f}yFNu3ABD+rrhD&;W#8mE*STi-}ZH9q0)<k#|0W7rw!4grO10AZ?d@rR6HbB+P)W8Z`ZPyg-@vG%}tv(lN)jp!RQo7kbPAoS|PCUYbuCF;<j|Ai|=+>GP)~9tGYi7|vxM{*{;fwVTYP@FwRx-LMfH9JujjXQO=xXsUm0v#U^fit;QxjpuaEw=gXC|nK-yPF1UROQc9lsE1uUv;(tAZ@sNx5oAALCmaLF5ecl8`}A1_NaD{_O`;%lOcR>X3WYr~qxS++|qKLpPmM5j-csM>fNf_GJw0myX=l68Suq8^Mfha@VSgmZn}f7%)|6G$7vwMFWZEm$ncY<O)>!js**$bYcA`5U2=!5KtFZ3?uQWiI}QBl~xQ%S)$(6zVeN1ZdqEja<;PXT8l>GwGeIg^<>2NQu%oW75`ywcBksi-;{3g%l1QW_Hm$S&O%3UVzcoVYT{6eFwYGIa+z0@FAX^Fl=zWCQ+*^tIz<)?Hst8^E>17ZTj5qSnOO!KfpW7F5AxlXy<mO2Z9|_k=Ay;O==;P1cl+eYh^+#3j|+K?({s0Ru&O&HjdY;o^dzLEq{?3s_H`6uX|j$$5l~Um7kpjuMPGL{bL0~tC+r8Vgiakd+&TiClr&fZ08wHvN6q7fcBn15Rw>Ucw|$ZWM)<U()f(Wn{N&=7Da^XUdjcYC89cFv%`2U!;?oKFADEtKjQ^TxDF2alo7cV~ZabQ<Q>)4hz>kJh>zqBrp6dZ0GjX(aNTdInqA$rzp&!{-Qz@C?2B`L4PDDf9w-p+k6p&1@ux1k<beVT+5TA18uO4H|%HQy=G!c=SUYmodX*oE=Tku`OV=`{{-=q^qNO6;nAJ|ST%k?yAJ%r8F=Z(pn<?;T+Dp;gBI5s95F#;L(p$AYXJgNp674tI*d6bf~mX!a4_xF)$AwNm5idk+z`%s%UgF=Ll*l`&V%=AQe8>B_{)UaXsurKrYpFP*$<R)2@<S9fIHq|AA-Z2csJ+1s0Wf-kqX5mOxGxSHNPqecW`t>1hbE;#acvhj$xfei6ReDyR90Co|I$vinD#qw7$K_&^lOym9Tk7c-A1UPgqp#EOiZ!m+1$TNb-Qj4u>jqbh+7#TDE|B9Xv+Z&jptnou{Kjb=n+C60DC-_x5R@jH3;L{Gxe8_0%XnvZ-ZkiI(diqA{$EuJnjZ8#`cnI}z-ZB2hq0jl1uA1K$-OT*v-}3CgNd#AKrUdKG!^;5yxWv%Fxeu|@A$RD!D8pz;2UgNT39#J<zH~b34Uhynr}(;<*%+*4PvF(v#dy%UVTe(hYdeKB=K;XKw8>@;BGyHdTXZ|_Tl1LQQ&#)QmmJ|KgK4kc{)>71>7KB>meHN(m!p)KFSB3XWd+Jt0f8j=l~B}qBZohfU*mRDpeKaNEzQOsU`qf{3k&oFpf|*BOE%0^z2~}tVpt&7kN2%VGW#PT@yyVCWT*S&MYlMd#R>WH<oym_N^MgH&J1{sBJ-B2Q+RgX)`kknHInBp1vJfEHR#K&_Cs?1_;)Lh@mvjM(ab%^k+1-Xz<HXV9&tHZlmj_b7$B^vo3zWbql_#ta#}Xfd=_>(5aq09U<E{NT-X9+u?0@4+Em!>FPQ?*x@}f+$tk^-By?End>lW98Yw^6LFpKKZ$x_wU-f?T4HlI$2SD}UTSyF$_Ho$Sv-ZeO%)qv8+V;EB*oMNvi13oGe|PxFlS@I9Y?g#RzV<Z10JRgi*|G|Z*~%iJkpx@bals=X|>-C%rEFE3yqpbKpM-i{S4?AVgBCcvH=#C4ud|wGgOTUz7z59fF(U%oQ;Ym$U(Co(F|H%g9F@Ok3j59G=s<c#G=5^XA3^{G`p@I+0qeqy44Zpn%%<NOA60(x29itybQ}^NwZ-+UcKR1KE>2g&hiW(szr#gJe;TX0ENC{!6faP_0YCmsqC|1>gXC31mPs68d~T{rtzIph8kBnY7!d6yg0e~Bf9%8W#3kDnV(e83Q|*Gm(>fclYHip`RLqJP~W`+V1wI`;&OfLhF+%H%@MdU`|oJx4FJQlFw3F@7~^F06*biccb!D3)@^e{a3EMgi5BE0Z4;~!Yd)2&L3AkUFfd~Uyu!h=*Z>{;D*$7WYAzHDkB#3AfOzdbk6SFKJp;2QzWRJpdT|>Ev_;!g>=-TQ`!T>dXbz=Cx{#wyyhf#Hs6@M`*JxZ&8Y|oF|7NNwmxpR>=&&y~X4;QW-X%XYS?9Ef+%av~r~*S?+TnAgE52uo%-t+2w)V`}IuAC23zY32HtgS(I6ly5t!b5bXSnwPGoz}5Jv^9UI@U87uqCGT8@sEqB0$HO*3^3yfa*`uQ~da@_-QfsNi0}>*0G9syV+Ly62!@iK&+x}ad_uzy8m-IT=rP9SW#$YqtNQ5V9aq$;@W>5iCM=L$omcch_WI%*edl*ov*eH3E|g4wW^XtFy(uh_8-s<7Uj*iq^dT@_+$h2!-Qp#4j86eS%lz9MWtbri9y78tdfQ0e!P~56K4dXUlZ=~?vCwNP9Y&S;*)z2saIuW41n1{2|qhCygS4El~X3MAJ7nEht|X>JMgd9+@ec(q<F*HwDXpX1t46n)8>B@y56aSQ_WTb7p=lXE@hA=bU7kdy_x>wT{{TF7OWm-DUI`%7BA@)b(ZG+vo?VzuBn}6mWm|6^JfQ!OCaH{cSp+c-sB+u9lwa{c!1FIKo4rsjf-Et7{<v0A2wol6ID|TMzAGUm@ntse_1Y|nahhoS@Z1;(UM6vRsyVE3#rOlG_`-Y|6<q0B3~JF-dUbMp2z|fk<xyVs749vZE#aJC<B~rQu3M2!oK)_JI4gAq14#Ok##T8Gj+i((~YFN681PMG$CMfWEOl0U7`0N*ai4Vk`%E68DBDT#GKg#N`PgjxoBdOq}^IXe(-oN>{G~IgZ#9>B>&1BC`%}UgzS$o=N};mjyKk|AKF|f@0vbssdywnxItNF=cXV1!#lUGKwOZXtfbi#G01OJrR0VwU2VIN$@3;CEj*J9@1Dn?s0tGdnxY~604`Yx0j7=r)a+>+>$c`oQI{~{?xB2^(AG0WfU~B6;kfx<R5{OkYCx|9BB3|<Ulsj@e=STAdk;12EbdnH*iP!HlAx%kn`gNGuK%eWkcMl<I*Hk|t#@j|LE$!8yN#(9<ch%e^oMRddLMN<Q)rKDu5PKsN@D4IxNPDB%1wtf&^~2to7PdryedDpY(n1(ysIbDwSBkRx=@Et@dy~fnqz#M)c+3KZ@CvjB6}j|c-BE2krCs{`z0m&4)<V}$=i&APAxs-oYD+-<0)x_k5U~;(xKW%?NC^odoGq7Yeg)5q|#P_u*o%GljgE0g`%K!owv1>F@`~YZINs#2_$d%g*Vu!yM1^%M}}ADUkBaeD(VxmC{db3!G;~FGlG}v>r96q{|B_LLc&idoxD5+y>J$!?`8NdNO%U83y4uDwV|#z;VVl+bHQ=@#sVQ9Xr|NZ1vb>L6<h*05mSM`UbEPl0YCskSc{AD3z4m9B`-ET(MeGnqo{Mg<a;5KCIwFr86)VSIn7=`y)`v=xKvW7?RXuF2Lumh6`KcfgkoENR;GumG_$InMW1`$U;ZX==7jM;U@lONhmoy5;{+B#v|N2MtiKoAvB*J1_tvICmWm!nXg#WcuR)F+Mj>gcra%H{y6{9injoKAvW1wP*3CJo(?KQRWB|~pO**0#*JM%YAN02XGC{E<(5>!l2`1X&3p=^CR@82MyRUrew>MdK<e0W81s_+UF<-oxx5u))beYH!Mx=~+vv^mI)xhzUJIV4k&|_TZ$f4g3%+2b2<MgQQ|K-pa-u`{YffqpxGqDBs5HXc?qLRvTol++vG5AC)u)5IRP{?NZOw{rx*38YKFQm!a1=5@)1gGw*2eQ0L=2Wds*JI5i=zQnc@u5u9m|`e9NM|N~a~b`s<bU@}pf7E#XK#^B?G-OxlIpM=GtfywSl|Xkh*{>6pca|U;5F=rR0@%^07n^H(E-l`k@5Ru1hbR&QqGV9(Q`P(Q9RrXH!C7b5!Nb(gN)(63CPxP$oF+(36{?`yl>ofQ0L%qjG0Fb5lF~V({d~Dam9FCV)Sc2Ix5l;BJ1;kst(CX(p;tWAo=+Fc*hFCeqR0q5<f@ez*L)DWP2?#vk>!I5zz=GPbz`8jf6+oO(s>@;l!rbf@Y|N@iFGw!MDcCig^rhT+`#B+-rv9m@1LMj&uuS2dT?3xa8LUF!b=$vpDs|11R}zUs;1=T+HwdY|i!8$co~!Z@u^&c*6``A{jx34!vP4wyx0wI+Y@@fnKUBCodPN*Bz3x^~eZc9BCV$pjiwA8AMv3;}`kbK|b38f){KV&PdCvW06y8;n4=$x7#nHu>;NQ1+<u9s4D8?!%!Yn9lmGX)40zsisD_OF8eGaM})2Cp5uXj>bI$mJ*BYXy&~$k-O+Kywt0aBABwGmW8uw<l-ME_0IF%(Bi(_k-;PwxWs}bRe6+jqV<6MIzHm!<XrxfdqR5CXRW_+g;ns-vgQ4#u&M^K^f>!2gJa13(*`<|E0<7W#Dz|hZO3;#OIsjih0$=*j7>5HW)@;|P4T2U<&16KKX?7Vd=tV9%6h(ExBg7~)#GsSRYy6&wh5>fVon(?J6WKdAaq4kvg%@0nhcO620v`el0@oEisww2uZT6aU)!^oQHP)zUpPn^BQUah;xwuY`fI8a;)ag%WYEX)~a35k`Fic|x<`BSU7!TBg8Am~HpqPy;VyjrjWMT&rVrE{zG-9X)t^=hS(Obm4s0;T&oxh+E<1j+f$_iMA5>$1Difw-wm>3c#DPVk<*`UJ*7CobX*I^r|u)zYwTztp?(?7Yu5CL5A!U0MPD`ZsT#S92DT7?)iU^woKos1`L`Mt1DfKd$@BkV%=(NW0oB81;<6e>227*0<e$cP#-Dww$e#(gN^-Hghtkl9$AD#*pHv|Oq$*Ncn`aDa)dC#f~Vz+kWxC^WQ#=2q&(g;E`q1!jZO00h++ry6p3Gj*8Ce9WA5CZQDgMj7gX4KQY4PFc8(4a4aS(?oUF(xZixp^4Hxq6Q*ET;@ed^Bwy=qz2-{#3Lbhe0V(c2H_#mBU_>6V`3`-(wRq(4f&7$4h<9nfiU}*ARQ0_m<FCDNcYR|0dWS=AyCUcUV_j<y2W>>rfDE#<{{FINTe$y(mb~VF37KYEQDY~WXlDy3&P8e=mG=dganCF1uR4}H&FZHqOz}$!I&6IwWhdZTna8^?t({<Q3a*E+1S=@G*K1PB?3(jl?~=ArP{>I+Q=j}YC_&>sv>o4ZnlyG*vO4W+fz>E(LBaBus0+#=k3B~kw})nm$Az<tb}7TEi6hbUL}@eSINbBmBviO*)Y#zOg-AzwT0-mMaQP^voH~jVx*DxJZK2)hytvXXU<neSN&|>ha$ZWou5i0X21w4n;hz-H3HijVbTjJMJZ1XOG9!bn#ZvmpVRz!8z6RbL%-*nC$JJwHG)wkR7c%tWO~nZ;<0ry)pVlNw6=#~A(YWP(apK3b7N$CpO1&*Mb638==tbJS;h3RJSrv?lg0|glSG+pD2}33BodLZ7MM!PbSEK}8Jh1^Rf_7IEO9%*)^}NVk1>58PszsFHn**_xs!;rmH1c_$fV-C+*4y4Fk;tbl-;{g*Lgqo2v>PjYIXt4#nwuuXiim?xf^btAi=>?Vc}2!!MUI`&!jFG3CTxE^lg-oux5wFBdj=hqr|n4Slr4y5!yZlkN~NGd<@Xyv8AX8Us7j6__M@IIGfJ&0KiCRbLq5rEJr=LW|$~t1(9KvIjXruGs=ko3ZU@y-R)S*6RU*ntE0}gDajLCGS>F1$EhxmCKNkXO`8af+XzWSgusQ{jNR-dY)1iWUXjU-+Y#%ZCMEeyvdS!m&0cE63_8rh6)?^(&yt(7_?LG(_oYFE5v1sC_p9wP@Ru3N=(A8vr7!G2h3FcK12Zx{%XAsa;D;Krf5y#t_E*b#r=a13%~X7Vf<}Cp^#+$`u<TllE1g3oUdR<Tn3k<Vgc<NZhK9c|V#JGvKpCj(%w;rC?B=bZD>b^mltedlR^p+?Yyu3Kwbm|BD2o8n7@1kJ=GszDK*_|+Kbn@3lZ<X+s6b(x8C(i&dATBT0s(hYOlQ<HLu%Qx_wKMyHkxoK6&4Y*-$eG~jU1^jp`$$W@YUYy(erV6v|4oLh8wWCu|;u8-Bxd`7JV|)W(`L8vM)^?#EM)Y3AuE4$Q^=PSo&BgoF^|w;{Dzvr79GH0s+mB2LXzjAq6%RSDm)06g8>oq8}Dj5Re1n8?cc)FN6Z>Jg%DWom8q$NhCc%k~T@1G)<BpLT}RCNa2W`vd~}Oa%U^$1Fz|Wu=34dJLhSONeJ$6oLn{Q)vbO?YF8<N&1c^xlIzzjOO&{z)h4V`ll0rJED0lKB`}>KcbrzcRlTa^ndNh|I9n3fY!ndyfAs+M=FZ|v{fuM0*tMU_W{t`Td~}!1GHN8bM`8Ii;L(iaEjQ%b-%`HjOnOIAHHsWv7{d7CLN58^&MFh75*{sS+J<#rN#DxGCC;`hX&^V?pU<a6RiR{?@<i{6o{In?1fDNX&C_q$Y~4h1Jl@|nMR}T8g(fJp;atVUaq0f@Ms!dC6XaOW6C@)HlyE071%;-|#(OUm%g1JDhNgS0V@ugcdAqCug+%o8nUzLIq-ip}k%rhV%~Vwpp3{0dbo)Ij#*~v2&4L`+ChMo96AvO0rKOJQ)8%V-tBG<lEfGir{mtv~<fumb8V+b;qa86PrShJdkXAE=11<}nxkunWzx+VfINSI4-VHye$)S0}mJ*(nBH3I>QmA)-eXXq2=gk*YEsWc7wHN9V2|-N#ei08-q<<sgf%!RXoAdAQU6aFG#6z??A|@g*P*dM;l=ahC_peb0svN1ueV5-jd=#bBr!s(=Zu?1=-HvspsUQOw?GJld&>0`~wS#7Pjd1=DI?4OaN3vTx$_V#m+{lLR<Y&W;Mk9rvMW6}bspeq1U24F|hTE<zmSH<<djFr&j{m>m?p}H8mivrK-9FxHw>)ls{i9si*0vV4BaogcvkDM?n?4`s&CLw*ab70kpH3>?H?m9U9x}PVe^b~MK@MFA66DbELGP^rgOQJM`}Mo8Y|Y#><Ji40GW7|0u$-XnwTbtB88Qgtz&I?*OJ=e?PKw$*hT087K=0KAC`M=3(`iJhXVl+48p+XfRZ634p0#(p39C}+?j0fj$Dy|++uBOdHIvl;0;ye(lJqnmcICR1nirbBmnTf9M^&%CJ<L_hU(en>yine((KGh$_$0q;w~nH=Ztd%vq9{LVzE@pXi02kR2Y`p1CzUPduuA({_^<)Erp2ty(I}a;kX3G%I2_AJ*vf-i>t8J`{Jb?!`yGYA$J?2~tDQSr39TonggRGk00M(B02C4qM<g<dOe7Lx97Y6x1VITB$`gb|aWfpMhzf$n5@QT0009^P5Fh|ES)D|TU*n4lS$umvJ}BB%kB922DX$vy#xhg#eN7PV%0QqWl<*to0Fh}opTg^35YgNqa~B2}`^8n%bg5EMXuO2j49F4*`ZfGjekDE|iT+E+FX@9>9cDCObMI-*0fvMxC%ihV#W!8j+#J4IEMcv>#9bO9sm*7H@q4!eN5EO5SF>Oe*)iMckyOY7hsBTO{5nvzeMsRckRDMRZ(6Zk34Qa)y|iDagO|MedIpi$vP0t710P=n3^MrYMsN*PmvQChUS3P57a|d;8QGEK6}XIxPYZnKcpvjRIQu$mW544k(sZwBuz}*W&@ThTQV<jnFD|QZHY3L$#*WGKN6;Do$P(&ke2^XY!^+aG^pG}P8j;<s&=uiW<=lUaV^3O&8yycJq=&+gmUyP(LHl5@yP$wwksA{Dhzb9W9YmYpR{7FG?Oyq}t4|j+${_${Xgx74dx=qL(1cYic76nV6@i)1g-3<Cv02YH*uq2Kv^#6nXw)2NiP3ThoxqnSN+KXe1pX+3E|YgPfGtU&!a@p*uzLSF?}F_>^-;eMc@6Zaid)Cq|Ef1TXYAZfyM(rep(5O2m8@U;)&&iFYlf)6N<V-rw+Pz+HR>w`co>E|MN`KNNASWnB3$__7+!M!r*&B54U7@7uOvHeE{2%K>1)DpumQQ>Ys)zTt0BDywd7=z#j!o*^Nn4~NUcKROqz*0XAo?ozH#GuQYV0}wagY!<fzLB3w6Z8VhFRSq-TXDYadO2kmV6Fk)i>ibRwHZbK42iwKN}6Yd-Ss$rSL+d)RVXpTQClJ}3iS48^V9E1KK&ZmByxAb@MCQ4I3F|Ei|8|FZlWn^L4~g$#we8t3xafnYd8D$(NoR~hkqC!6SudB->3HTz~HyNvgI9~x+WU0hc77^PGmkkYl2U~g@=2WTRznge&L?f7M^#kz>1DvuW4if@ZcUDOKdFY-@H$vB_7ne1|wE<i22s(=%SInr#2=fjI?Z_YH`tX4=IEnubRL`mK)JTsVNADuE!%GpQI!0d(N-z3Z6GqM&G91W2;TMSWtGd?T$l<0~JVk8qyIF`YS`Vyspqjou&JA|S!)0^xwJje}BJc)td7ji)>X>82|e!URBf4yYBaRFFfyzBR+vn0S8*+XsgtIn;gV|{<Zmt=jM=8d#tQ8aR3=4btnFpBVhv+wB!$xnCh%|Ay4PNMTR^15+R)Z(<p#J(m^mR=aVA4NE8f=tC7gMM}sn9k!O5=qcFrioK&?Umt%n(3l6fpibrFE@p&fUg)tyTemrJh!XE&M_Cea~G`vmLKQBkr3x`kv}V5!>ncW8>tEO(M3$51%(gsUPdJkpTnxAuvaz`N2+5Pdf_9J@!ewSE*@OY=)kH2wTma{|8X__4wGgQx@hZh8kKm!xM$RD#q+vDn%MPBrVG9@)f(vAYA2uOp>rw4M8*FF4@qf=j_N?W3OM}QD-kyBIg?yf;<*s%({*}r1{oaidfnDmm}z}osa_U7zqA|PnhX!F+d1g2#B3ER8|Dh>J09)Ba?g&Z_uJN`>o^hM>sqmh_5T@!13o9=OnngnEZRC?Q7Ofu&Ls{WK0}aNcv{o<)-sW|VA<n#$mQ1ij?Og+m?K)X3g4N_gPjiRQuob7Ri*}%gF6T7ATx4Ucd~K3K}5r)Etw4uf0+ms3T~6!ZLWZjANctD23NKwcSs==)T#rfu_lv2WGp>q?1cf`FBkj9{Pa7sc&;WAkIkYL+(d=8o1(%!pNK6H6&#J9@>^u+k)T4pTQxP5(7D>z!#&Xv3DI13`>8K<KR;wvVKfJbrIXzlwhJp@2GiOB_3Th-9%hw0!L@N?dO$DT4#&gg)~Au&mvM|AExVJe6j9~S$I^E7?OxpWEm8zbzX)kkuY$iswNn>Y6Po}2C?i(`{XJkqA4|vd&FgfA({H9Fa#6#UN?V;RPa#@e4&%HSI3-JKo7TjNIrs?Nl8khNH<1@my6BU-kw}G6*m`(V?9+-6aqW>K-0gWPdwxc8e8CV!m!t6zd7P0`5k?uv163o1Lrp=r{6aPb1yUM~1H4Ese&D%K;DJdEC>5z(c9<;;pW_{%-F~tw-?Qdg_f1*@6`-r+zjswp=@Vq3NgKhk55v*b^0~sv5m^bXt|<{b5LD<%XaETT{G*3pj?*?(z8VEy19D0)cT8Nc4TamfBqOTu>jt66%OYfE%l&y=*M!$&%&hA?1M#Q3<Oxfg0hqXeu!uZ=#hG7=a#bl_qZ7@SOpxfoc;8lY2e#jB=)T|PSMEmv3C1uSOxu<(n}2k&p51+V6VWb&?pB8y`!!^gwKiwFo5`@99Qix6l5qad2f@Y*H(Z<*PsEAB7q}bTWru}y+$hK8e7SW?6e2|AZqE9tj$2b%e}LfkTz_Q&ubadp!i01w=!wCUoU&%fOF0rmCn*-w4>-y>o*%W5V$xnm^oBZ^;ZM*`{3gg3W?*aX$p&Ltse*E4cMtyx5Cj%}bVkIQQMu#Ts?l-+!1{Ob3Cn*R8hizn6%u}ej6F$yblSB+jpoD;y*~p_EPu~yruK0s6{0b5_Tcv4sP^&=V`l{lqa2g}T`%cg?3-I8JGdTXj3S6VpvqL}&}u;{);&;pJN`5duxH30@EA`BuU=g=bl~i=4_Svja|LE7z-Z&a{8(1f(A@QYJ(9gGSk~TaYR_T5oBD=;+iaucS`=$~i}_}Zsk&+BJ&Bb!RBGN(ii*a$4`m@UtL8p^B2v5F$K!H&%7=#Y;rbMGH;!uvVm|=C{eyIH&|$yCu=5uIxrkLh&mfG$+~zJqZi~Y*484?E*ayM5X0f~|9e@G(@mu8Dch+S_zwJj*VB{53;_a{`X&IxoBE5)>sn(CYJX)UwrNegCc|fGq>n#FGsn@y=u%tK`sK$U^8gOJu8cWORhPkzzq<_Q`k10FWLpH)K?W<lV6a+iDT3aT}4|X#&?$B&nBE!=74WQPtS@Gj>W)u?*3Dw7X#lrKFl|HH1dN|P+OuECzLaJ@X)<JuJ`37i~#+Fwgy9A9Aw$jTXB6+Q)8p#99u3pA*;R=c5)@DpRNNK5c>ag7MFMh;`R$LJvUNTxOlcu&L(F~e;p6NeL9;gdmP;|iH{kMZDs|iLlnV%Kl82z`=G*^72;#2NmnK;^7yZ%|_nH0h*>c3mU`%Sw2sO?RZxw*ge)RSp7Oc9A#IgsN5srNQD@o-T<Dj_xF5wXb`f%XtN;yYgR-UQ+_**dMo$WhQKeR!y+&)o=0(y-1%hG5pvAu;tIjaZJIIOa^y`F*a8y>Iqj9+d~fYGy(cZg(Za*<UC})A4t#Of@E8#vq%cLP?Q-1EplRaElWD)_0v*e>8(Fm(7$}yp)hx{K2F*Mx*?L^cALeOzhZOOIWa4;W%>!uCf`;by)<d0)jILUqXU`)1)ZXBW+_38OS+&i9*h8--E7F<b7ig_YE*%1qj~Z$K@k7*&rc)e-vN?lQT4+6sziWBlKVFTXb<L6Of?c9|?ynTQyzj$P6R&X8ww3o>_)}pBDj3i=S4B__d*mrB$;=>??+V;Dl1o0vF9&OrCSXV*kwq11l>~BapcC&9lM>{z-3*m&M#W_m_Ddkm`E@LC?lN(mgn%3?;CUvqvGwWG&Y>;t8i>C)82{cLsfIMxaVr;W4S~_J>-=R_}xomV~_v+methWRv=eol$_a2#*zP>3!i2nh6BG(Eo&8ai}l9VTwd(;=nHKQEEnr!;3R%f20>bT9JZPOz4fhv;Q?uhrP}&N{%OGU!BsJ>AnQ$E+*=SA6nc)w?(`YVjS~44{;3eBav!$$};Z*E~lwFy|$TUK*s&>)Sz&3A<i5`)x3OBCC@r}(N;!S`5?hFQg{-JM4XO6H79iF9rmaAxapoNH_%|7$y2sXqI<}^y$$i-9FeTk1-8O>q-DJl5D3UnmHeHY$MqWmn6ZGZkOEds0D%$$Fr4jrv$hNk{8)U9tIvZZW+HK2oMl}OzG?a~3#kwP6Y-G>D$2b-#oyEmnJqkuihDSCw5C_<dn&xiT!Q>{T^AR>k$oR{e~@i`0t+{c)<GoI5A;FFyo<4>q2l)hWz5H_71Si&B68IDhHPGKS%QINoB;YKxQoqS5G@iD@d4+ZmUeqw@V55wTugupAmxB+fS$}XI=GiIE)Q^tolKdhUw*b5q|j<!Q|CL2n#E}vO_ItKhEv#xyUu=_RV@A;lD+Y-A}I`<jUC|?vbexD@Bbnsr3|MiA{^dd`5P`z6!8KXx5&&$x3D{_T(oIO10S(m7Kmn+762oGboAgx$(`IK(}fmZ!s@W1J-p%+K77Ngqt7%XeF?V0JPQ&4hh;GaiQuWIt${SHaG;=)W4t56$p#C2PIm1~)yWXT>Ei?KW52n@&><mDDQn?J2=Y9lUI4*kX^7X#vVL3f^*~W+$Fpw|>16+c3RHk}IIt-XdnddQsl0!e+WGa_urcbUHozP^n&K($cS19a&Y}7zI{uJz=YT}}B1ON&&w-sv3scbhTrD7>%01@c1X^}M^JYv|85__;tXkL^e5QQ?duUMjO0Yr6{!Dunv%eAz`pCjxcfM?OQd3R%RE~Te|Iy6oW%jODw|u`6F+Uy?s@#?z=W;EgxQ3blvBmL6`Kv#zv;aIykebZvR39Lj+$58!SKtc4h4?@`Bmd9ab*4F+{`TC>se%kPuJyU}!#rC>&5uV{ut@C-MH%R>OzSll5+UT`Tjit8brH^m3O?jtiYrz@x*ub~dU>5|2aQhk)zPD5(F4XW_Ru<m1~AIDvWU|p<n$cFDRZ|!LlWP&3GW)N0ygEWdOnO}&+h3#+!86?)D5wc3XweJ99Leljatz-@vX9r$s-cv?xp|vg?Ay)?_@PBm#be>5z-=zPLil--h+`|VTv*Ce)o*H?TA38$alrgcj-z<X-VX;j|x6fd{QqJixOh$Q(j_uixuH)R)_(nje$_WLmKz8vU_laQtFWdlZUZ1rV}|A?lyVz%giHZS~Fb<kRIZ4^^IV2G&N)Z_#C9DFijXAU_uUz?IdXn9v?LYG}k4GB}=%%f{`yQHeoRU_csmf?y0fHFF`KRq+@}Z026!lF`rQ?M;ozxmdF5#7*g1nBgPgg^~4=8L$Smgcg*w4W#~u~lq3T$aa9q(v-EO63jPDS56UuWBSK#^Q;nsZKm7YPwg)7>V%r7tox3yDwca>>*ES#=S#YZu^~ztRpn7a{Xf+TCCSn97Ml&A12v{RFeP8f*0ZuWVNlgB_8TuK0vJYoed5Kg7h`ey17HEW`3{~d+%bXsP^fHS5wr<07Lri8+sOw|QIz9w#vXB$;wj5!h=-5c#c|002jPjCu6HahvhNmK_a@p&6qG~UWqCD-Lgt8r*tQfhpXECZ3%&qV~AaIj_Y>zfb#MxNAByIfymX=yk(Rc-{G^&0MFpUY%y5`(1Ao9TROS~#w2}BPV8`@wPp|T<YDiUtA0AzjKr~9CPL<<}m=!vP}6+R<<H+w`PQXC6}e=;G=sfW^U!zhAOCy1ViiGeUf3pMmt+gy7?nLJHkjSx7_qezyh(Z{`dD`NrqyH*b-LjEvchA6xLy#~n?amrv!D*g6Vk$z%w{jj%4l(Zp+^xLw8%SSda!NM{ooU3Uc#ni9))w$JI{OZ-C%0u1=O{SM-y9J#SX0AFc`-xwNml^4a52W~?21FtKAJ&*lp0NwYqGZn3y+1QR=+bKIQRA$Kel*WQVejn9VB|Whc@Yok(io*R3j!Rl6nm&1R{G@UU{=G+vv_9rP%@B^np1AbHi2p+7tQMf2p2N^ZM?%YKV8XhoF3vn-F5r0lhuae#YZ#7i{}q8Gmz~VFus@w;%emzBC9CMW*z?+%g<R8C!6tBaXvF=s9BP91ws4|)((7#E<Z`Z9h!L~r*k*h|GT`xc`J-mtF{5^zlQiw1(XfW!S;w_XDL^~p*x(K0f$+Vt%u7}96uWR5oil75}lBT_D!K`6+j9!TADC$OF~g%P%d1BPcLbs6yVYE$eHl$1!~`Q2#ySWv;6rlHcTlcg!;=I^3cVHA!LxWmE}*djp+h<xquoO^3rq9wI0<JBhZz4Ap+hk7wah05MsZf>LJ~D|Kk^bAFA?%HvO$p<tG~YvoUS$m%A#x9$)Z*-(+V`yzZcT%-Dzbak_n}(RRs`WD#Kr8*gwP(TC=az{&-*zc~K{a|y6J(Qp9PJ>S^0ys2ElwCPSuv7Lf}AM=^shkL?h_Wu{vVS*%#P;fy20oIT<1M~z9O@SgbrY}P~Cx@qF>H{8I_S9^dRz$$_Q-Rd}?t>*7JxBCpni!Bg3Zt$B_B?e7F)d}ptE-b}sw-sSJycRm2h{WLbsb_CWzv;+1I_?raQ-@gVu9JF!~WH=DswAHS!?<was)HSno|f@thge}6mO*{^)<#CMOAf_W!?s%DJZe6dY`CUl)2?rsu3CSsly%Xsg5~aQ{3~Xs^qxUO&ChwV+qlq#6QZ@JwO-{8p45_FN30<2<XPl&bvWg_(apj2@%5=T%-~xtbF`=Vx><WzV)F=ny5D6t3|oDj=sxH*qD|&>V4ai@D)hRn>|zzafk5E5x+yr9)b!_wS#(rSa(0nbYC5mXEJ7sSYRZAvgqRqHJS3#^!DjN6M8@<&$}p9`gFOjdcC&5H4@wEAIQ${&2~^B1FX<zSgiomh8y2`ZsSpz<){xJa75g*;oUW3uiaA4m+prlbF;k`_xdu$#_ZSmqBT4yXF)-}Nje}jOhU@CzHG^$0q3lQ-qR^aGqb!T5*X|i#?GdVlvS$+PztLvR#7l|9a6BR#r3<mjp{;I!eeD_67$R)<G{ux8w8TN3{lh0Fs}~|{hNCtCK@5_{Bpvk(-M89(Ev~WFRXDeKkvw5qKY&dLBFdP=1(j3nz2}*Zo7_<8%&!zz*3d~KZeg{i6IHN!;`K2B*<e)<MT0{B^$^gL28}$dv{j{txtTn^G7~{Pa>s<8Vg8Jp_|Tt={L7GBQQGugOBsze<wokzIVa{=RgF7J<P66#Dfn7-*mG_Z86cF5T;a_s2rL4*L~>$%}J{92<wNXe}5+tcNWyCP$3Wk=aD#1lbbb0>zkBwMNP8{0Q<~z@xVu?r{yEc^G86KXF_W)9UXrG#7FGF!6E4AVkRMh+CJGDOgJa`%5KS`kk~l5Q5_?{l<ymOUur4P9E)xZ;0pyU2~ddip96lw-rzRHDjddUmlEp{rq%cmjsCBV9~SgMJ8+865iM#UK~HTe?9jV~(9&m`Wca@W_+$_;SO-g{<1>V?6b(K56b(B7HYd?`FYwa?a~#avhEsKLh4w%Clpm`iIIt0a8;+;Yt2K;FYB1FV(-qK^kud})^_^o|qsb&j&CM-2Pi%tBt$tHW&`&fJ>m-q7^->e(yp2<_wJwIC>hZ;$jd7&jbu-yAE?R0|X`udh#l!(YWe=b$om(ZBP%-352D3>es)ESd!F;IeUpeL9O~Dk?)~zQ~9(fO!(G{^q*aZ!fc!`{#F<PFSU&C!-aA!PsCw(OrXv9tf2kSZ&=(4hIk^@?0^zpodSUc>O*jF)qdh*IN=Cg1uJ%%JVos8!zVuqMi32`IXg7R-qU*is)+<sj;!R;wUF~UUcP%-!a4nAU3tWe>U`s}`f34fucEM-BR*K1O6jL&+V5T*Jn+)I{c7%-8H6MY{TuMxo$souYcFnVNtFUd1d)k<eAl{&6-tAA_`3a(0h?vJ_%Se$D>`gs*~oH^G6`GGB^CvmnZc{ureXyV&PUHLtDlOPz;Vnr9kb37pqmc1~PA`i$rqllbOC~`NCx{^?sLG&91wg&es)-V*Zmd)TE3VmzfXECT~L!L^QHDCIWvP<+Fg+V~E1V7aT{3CF3mSoE*10FN{c=SPg2Xpen06kDpI&5xLghjuBD*P;jTm*k_!8PDkkUv{2hb*R&5R@TzDz#<~Nuqa1P<tr1$xQg%N$-)3Nn5BeHC_<rgqI10u3$on({-WGj4N#-^ndK^82c;%TDWGznEUHZt?zm%0K=^-14s|?jK2~5Bg!%0mEtyBUhQ|m8dGUeS<s&<RU%b5B<6a45g+Sr_c6wEo|P%WqJAISt^pTrA!>NgxRZ@T)2^s}Lffjj<bXvhJzzs^;4^Sv$$E4n>rpmCPdTh{=ALJa!5n-}G_lGh$5KT|EYdUhn7AfPlCAmW$Z!<cP#i6;oUvwO@|4LB_(n*$;b}2;za#^;gLo-Li!9&GKJXHxFqSo~2A=Kau^Q%8Hs@+FILGNZ)T%ZKf)zW*3HUo0A=Js`GT1}rU0$Cgx5LudguvZ90d6M{C@#CmZ!RFUqNFH6KI;~N*O95Q_Uh@(NBQ+H;`oXFU<>~bTMcC%8j9<nupRR;iA01`R=_wcY;K+YodxfrSp1&q2b7`h{EMFh3mQROfysFq$k2S@4#mgy3ZC1`Xq|1R=>Ds9<tOgELi#n*G7y8_1P<}fmQb(XPlz1ym3T`QFBbDK^n1O!R=w0Ly>sMt`js%Wxhih;0D&+Ol-y`bM6s82!Z#-|5p^i<oHFtRa(s{54CQnpFWMNhns7pQY9a@p<unPB>|<K9$n(t0OK#B8RFN3dk+~h?@EAk~Uj)M@nLL_VG4)yW;-cWcu<nJWVgrp9;DEX)FT4Yf8*pqii!Jjh_9+wbG8C#w;82v>5_ueZB}23JL@FSD!y9JK^RPXYn&O#8J)mK0CV2v^)51&qu*J=y^mJ?2I(<8r<jel;)95)=!*yw};w+6QE$}|f4CJF8yBgb_>`2HxbVv!|NBKa+AX*j{zW((gmPtSHErE_`KE-i7B#hZb=7L=%-9e+=9Yi(`rYA8V3?mHFf(7I`Ja(3n=o*T8rra2ckub{NDbN~mgl{MY#$}|-`mAa>=y$M++h(oeC~``>DgMmn)$$zAJhca*?4$ILAV3+z0l;rKcpy17fZI;~$+F4Lf^rEE<4I2yh-oo~Jb;c5<RF5-w$x)Uz+s;~Yo4B}5IJnBFH>*FJ7}27Ln2X%+;yyLh0ncb(wSaa`L@(L)VkM#$!w3W(-PXJg6Kn#JWROka`+XMPO^kH6m4`DF#uL#lN?g`CPz!!rs%p?lDzK#GHo1$#~pc!&cV!CLt*&`O?hm0?i{&b+9XT~)#vw|nQwsP&PGT%{BQ95TcD)-Gxr%+3W+lw&buwiNMe2bP)J1%C2wr#xXe9?!<Qh)OgMd;trf6K)I$m`*~N#MK?Vo!K@$IBP_EDgbWSs-Tzw}7CPs8o+MrK|<JTxZ!I=>-SIRx3QJaEUUV}<8L`UOjYtwBBogAIwU^AtJ4zIy;1ThS2{6C~a{m*kq&|2u^Lhd7HA6Wq}P}oi1qVgv-Z9vk3*MdJarF14e=TuqqwW7?j6Apb6*kCvcZ8~5AIYZFeS)t#%G#DF{%{GqjN;WS`OJ#N9>&$AK)DJXr2<K^TGdDxMJlQDOc0Gad!`p((P>{|sAWyB4sog^~H+>-uGO+J;w+%-t2NQaN<xWp=0EEC{&S@a<g*VOVV~S3sG<QL7sSg(p!sWR-<gLV^%|;deA%dTNwdHUJaO*%h!O*aIj3bzj%bz4Ow(1y%hO}Q_#LnY$?`&;p_)MzL`1dm&nfF`AsXcYXT6j~rdTxAoToV9i+J&3nD4q$N#kkIXb>!5Cz1wU|Tcrxd^_-5#BAT0aq3D}~P}P@mwO&K(`{x2<62{PGd_T)Cxer_z!Z`Q5n)dWzBLS+53`lNR9-xl$Ac<K+!@Zcx^qsz?y8~|)5drlP|0rUkN*!dJMwT+Wm7q?2Q$4WL3x!#QRJOo_!KihV_9DK%Y>VsW?n~~xU&~GQQ}RkDP(F1mx8KMaY!@OdsfPB*i*pe*phkvKfY{rfs$ePKCdu6n(0%#VD)`VcXlE}LgEBBSzn@phR=8CbEX`%%k&-1SMrT=`NmNpL&j<s910|0HMwUGzEq4LlNkY(uQE7bvoe5U<Q2Mxr`Pi|r5Xue9Xok3DS}Z3Wfm+0ZBFM*1finZqFnk2aRhR}-N%W4XA6;mT_0%SbQ2kNBKy?h!KCL%+a@Sx90TGmzOSO-;k}tSjK(F7*#!C;bTiB3m?#%A!tJQH&=lTS=Fc)>!^dNLQfFBwKs&?^-MdB2EJ*_=WU4s16CIsv(I!$_sdcaTmAu_-QP!Xoh<6FsFLzk7AA!nEC&dRKc#!)0A?vGgnS6)IVpa4vD4k1NRySTVe!Xjk@IT>T#9?O{#7$~KOIsBu7=?2Yk6Pg#UkedQVri2EF7B^jDgOb5d#HbkZz#YkcEpJEn0^|mo9HVya5_4Wu6pO>G90MRU*8^UKKd%r9*{<V{q;ig!z9rx+_yO8&<Fca5Ufw9TL*vT~_3fO<DPgkf%ecTv<tF3!^?2wY6iZv9s>8YkH97|C&YK_=9(ip`G&lQvBmEj+j~>k_BEo=Re&024W_?5Ilm<u6js^XA9*<7Mbi6E^hulYtXjCQpszZAeBqq$D5G%g{N(mw{8doZo&qTt&gt`ZAe{)(prT|JgbA>r6SWfim-39h*=|up9Cji00THGp763AFzS50nsiv2-wjfp4r`e6S`5N`AU0hj_cJrNJHiYFapx`_@7=cROwB#KMnE-Tv|TBh_;Rv20KQbcU<*&i!zszDkWUP{%$PUa`#8xdAotlCO5^NG<ZE=LSqstOst3Ua4_E3*Du;cA-)a)ENOLKngr0Jg;**3<+T`j#1Ye?HJf76|Ie#eNbN_|9^RHO^al40gE8X{D?8qgth$R-xl`KaBHY2@URrA^kJ=OLg-LH9Dx=@vUevl`qlya7O<SZ{xF6h%!y^NQ_pu{NIjbC#@Ax&7sQsr%88oJo0tK@?w;+t?1<TR`9=@2LM&&c}U@;3|D!Gh|;aNm)X>}cT&usG!{Rg)m$glo#K!h;ZNU!*TBQ#eFSBMB@AUt%oSC1_OPd(jK~EjIHd2j;oJpxjVGvP#cRl7JQA^mR&ZK5duBJi@gE)Ua`g4&Mr&K}EK2j4!aT)EnW|+ga`+-;qwbz~J#jWY!BXDUq6-<C>4$+7mK=#eQ3C1GdDnpPn+BGw+WV2$n{+!1nxHaeGD<&ziDbI&I%?9Ir$L6|%I(m!BN9Q;cUw9FC0}A2bH?8yi3tNVg!?BI#DD9|ntmk;Hz>*H|CUpG4PZ&jpRGz*usr@HjoQYWM;(N<QL!D!m*3|xkWIdj)|##CJC%jy0j0nBiWVCZas6u~lxklkuBW1#j$Q@b>WM<-D=C~&&?7ytDQBc&dmvm{C_6c%C#fXW#jRmi&S6NH`sd2^4V$wR5_pH!MvYD`tmtowQuS37C+4`oU~i}~B_fnnSW0FU-Y`~S7t}c<XLhKW(9v|iH?I${I_!dn5WbUrB!RS8I;wh3B`S^NTvaDeJ0U0HPYSk!3!0_f2xB(MI=d-D9a^{r4=3MC^Yi;rw0VXF;Z2s0?Ix%gC)`w3QSHHs=dcQqNqH+#^K{v*q+DE|&g??H(8BLdg}5#mBw2916SztafdROZ7$SIkmQ`A_Rjveyk5ji2Km-bTZ-<^+T_=yBgQS-|ruT0ylK~aIYzk5uw1;HWjMeBQILQS%V*1*4_rd8ROi@@F;2EgW;Hnh}DEVym>xOBle-h-<!W0mN3`)w|Od0V(qp=TrfB^PBq3lQKECXY!LuQxLKzjdBg%?OViXbw03SbKNfr^ZxH^+AIv7`=I)#V}O;K`~B>i@u4i3>O;7+hsc2AjHyJVVqcH`Wv^T#Lgg!FPeF-De|nG&{skd9b4?#2tIjfwzykFqSX=VF2g#`RE8tmspevINjm-7q{D1(aW4Z<Tj^dpog8WyuD$lI{*!Val`+qIF9);O@Gvw&@DE}%BGedHg>q@>v5$z>4Q9CZrbk%ptTLP)&F4w|9v+C*%NwpdC1Uc=DYtNps}Zn9x?<OTr-FZJ4`<}=Yd{#R9(NW^QA<$r_29d(nQY4L$z9FD6qh1+4RD9h89fI@uqW4pucCOb9{EoxZ+{dpum)-d-kWexYrYkY0)DW4DGB<Zxqg*JI_~H-E`+;Cq(~VMHsLk95~bV&C109B>bDgRq9;toa#}#VT5a#ZBEga15q%h3C)L-PQ-N@DS}yOG8B2!2;=yMG~!ZUwdj+8`wPKLJH0UpgB$UVFC;O`p_zHc;}#!MYm#6Q?u1TnW$rE^*5k=CVmmJk73=W!^=Tfx9a8+!WC>zz{;az5|9~YnS_rfE5Rxe8Jpr=Y*5uvq_mxZ$6P~wPq%7p<Z<C@J&+!s;QNS=^^nh3;-moqXfSJnx@{CCCJU@oT+SsKmQ<noXO+T!Jw2ia*dlT&5Jgfn8murs(qNJZi|HjVG`B#B@!BExi5y@4e1Xo8fvcrNIC0N^&P}j(!-CEE9_{zO%G^tYtj{SnGbqWQQ5=sh*xe~BE4Z2DtsBXpk9RkNk020MMo_UA@o#co-(9o@58X4#Y<OJcRWxS>O?!r_vI72C2-0``3y8`2!9|XD%Z{v^>8##ALZvpiCj-FN#$lCIqf;<oeBu<a6TK^`_hQm2@-y()|EBWh<7$Mzqq%}nkAjlL0calFO?Q|V2`X{B#qDwih;I`)QgTQnRKS4GIye8#HS*~}gP@XwEK@P37#Mfi~?W!iGYhs+xkLzU60gko(Fzy;)PWw%qbQ~cO4viE9cXeFNd)c9HW-KcjS_{@<VuwWnORUt1jf4g$(PYmJ!}QAx#{+SQ2iL%lTT9vxY(Q*dIGX8)&pXNcULVz@k!3G%(@%C<c8Fa5`$_pCA^Yfn<7g&h-534~+JMKkW8Dd2BD6ef>=B{@<qK=QJlQo(n;zHoG&#{PIY(5X->ik+32fP|XC;bFv5fq(A>1f!vTCtrgcMklt<dw?#T@|z#Ja&ISJmv#=ti|uF$fInDcQH1EeOYFe7Q_uhF&ZBNL9zjn6RI(XypL5?>a%+Y38>?Er-3ODi$0iCPr?EaxpQIzu_fpeYx`E&Fp<S^7jYu8`%nj_;1U7fCTF3&iwPyLl`2|M(sb=JVxD`#P?sIEOj6sioD`L@rc52N$t=<nk@5UhSZv#*Gy+c8p#d?;o2^2rY8mPw&NMvo@d#~V~vmh!D$4Gp_!(s&)$3$O^*pDcDs{?^RLGTrKvDu1P2YL&$4_fGhSde$RAcMxD^h9UGK%P_+46tL65E?Da8;kus-r+OrKBcT6+!6bB2Y1Lj{1y6@&p=X*`EjLa+sqWvj|zQnspmD%d5sCg2SK%|G9qB|3X7_Yfa@;XjdR??V8(=>S6VioYo}=GhSs5v>choE`B}xUnRjJPzo$A_7i;8!kq%;;YnIg(m#r08752Le74wpUiY^VL<`gi@-M(76aRBq0Es7O-=+u=_*j-P*xPyb!96gbPyf@(YXmjFH)8kUJVKlZ_aw%awI}zyN;`W1YSLH-CY`ocnA^>1`<g&b}G2&$1<hG0iUjO9tc#GSWZS9?stKCSJ~Op?u{RHVBcG>Q)3wX6Tj{_;BGfnSXEd+dyN1loZm|e$;&Y(qH47{NT$@~i%ve*;yj7`i4W<B0U{Tw*+y!w|LT-&rK0EJyF3bq?VpAUeN0Hd%71J+>*1{Y&jyq~R1U!4`=Zle@J#k)L&bwPcvUP;MyCBF`*hidJaJhx{Qrg#>`H4nWEJb%URt&IZ4<J`Fa>-B{b5s4znu{9=2Id(>k%9(@{#(yZnX6;oavy9{!O_a2LGfRdz8M=lr_yOG~oFzF{v($n$83x{0d}Q3?~@xwM_h;e;K;CKGugoekM-Jl(F*Z3UO+8<v_qV0KA~HzEy0aH<cHR{+3=az3K&XKnepR%vt~-jyi!kckTqLmnQUrjZdGz=)ufiys^ysN~s9_i{RB+WVYV`U+t6Tbq((qK~b{$xEi5B`-di-WiHu^VEJGF2^sn(Gf4P9KVVceIVT)rVRdO@qiX>1$q(ZG;gSbhn_S@4nlI)cf(ykc<qjJ}aE>B{Jic<XL+w_qf#x+~HTV$%6BwLYjFz0TZ^UaDM!Am{bo_{|E_XT~ET8k%thVQg&Xq(SH*S}#KuCMv6S!{x9fD?wCx<YtZwey5QM#TVo!$_^kJ>T>StG>|#BD*rVL<?+3HI+>SQl$T5Xjq^qRH!;^f{~H^7-w4AhHyi<cwp=8iyQm{gk3&go6T?xi;w5O+vBIuP}sEV6W~n3an|k0KFMkiMcHfJjK4lf@OL4nQ3m$nN*xw;5=?Vb?xa%o#052oEqP-DX?nx0FM<%K#yL&2#!K?wD7-8cnVh&+neSgJ?E6{^yQ&d3In;1qK#B{`f#V=6^8cILYAgJ+p23w^lP%<pgi`s%#ou?uz6W$8in{ax+5MR01pS+M0*!${ikV<f2XKT`k&1A@{}e*n{LY2{`=|9fmTT;iwL@$7D4_FJk#YT6o-yln3a~1J@rf%nFQ6Mv@1k+axX-G;xW}i=XE8i<F5EIN|);mG{S_gOI~c$dF{GfQ_)_kKTi)ATQu(G2^j}Lv#k{CCP~p4ehIsHV1H#>LXe5ls*rTb5%#H({H|T{<%c>!k;_YlLjDkw6Nt~0HFR<KBOxdP;>KJl2IZ+76Y!d`+x0-Qnw`hvsTpP!Q?CJ#@TE-FI`#=vD_Al1PA&>MseKWZ87F`ej!GTW)dJAQx=z=rQA)|1$g6PTyYZ_$;XrO6JRn>TfNT`46oLL+;d{#M<EPCMqOx_lVt@<>D>Q+`pLSUjqwm`>5Zc5yb42azNXba;9SbS^Oxln?V#SELigF&LVzrncVVD_ue*K2i$k;}hD{6~tz5ZpCA#B0XvDP5SEmVSwn-I?jR+(EL1*GrF{wk0snd>Q{!PSHBRmn!Em^dA9AQ4Yy*BWw6IICQy#)e(WfXjzt<D;VvU@4M|2@CoqjDF^PrxfwKi+~nP*^EcN@Abd_{ee6T_AAj{xQv}RaJ(oIezv=oQdB;#7~QH95C00e7i4DyCv=^pB(mrS|0%RHMQ-s1h>(cvE`~M;JIw*HO}U!1hH&a<xr4`D*cdh(vTGtJXdMlvs2WnC8>*f&-VjD)AvVJAQpDQ(-F*cmYQ7H<EA(HY@mj19gsd6z=3^nqG#*)qJGN!f9ihn>Rf55lopL~3-yjM-)%gLN4E>QK3}?mJvB`EaZ-Gyp{3(`Q-ZWifD2-JbZj6%h7+Plslp!P@S@E$U<z}*Sg>2VClIP_7@nWcS8Jo{L=)*f;G158w9Jitkoxkq?5JI4a;v$&BVpRLr5KbU9)GqZIr=1Nu)MbT5XUvLrC+}YSavMRA-l-<J(8)!tXGcB~_J2u1k6<^CEDGons1#&59vr=w9(I#{&<raPnuU5iX!Tvi1Gxv0rYNgt(3AOzKhR>323jXx@6tl5Q%v~qCxZZd%CP)YaUD2AUNwZ~5Hr9|N!8%}9Z4G4>k$$kH~==qDx5zU!>=2uC`u$V0R|;@;h<ZLfiSpR40^Fas}8p$Y1rD^fr$BfJdAE<hAZ09(X-O!+)WeAJX6><@=plDQ<YBk7WPBm2IjK`)VeTZbr2f?`1hm8GqEHfha{S0aK!EH>5P&u6*8u8ovyq8jeVhUiK+p2HGoT>KZ|)#ez3CqgswZbZa1Icg3!jb7i>WpD^l{w<vR@aJxZW!k6Fevb>q%Ti2H!4dHt3$u_V?vOj5G$-7ZM*?eb_&hI0Ujlb~+svexVv{QCmXV&^Q_?i)wL3@~;7fJZkmT3JJyguFoIKz2IzpzOvW(S3bMqg|_AJ3*a+k6D$lAXi#sP6!RLyM|a{l6UrfT(!^~mS<@xEgM1_YTa@?R&8)1pQbP_qBr(8^0T%kCgP8Kp)ZRTaY`l$`onXM!1N>g-oVr^zkW*MhJQS1faaNhd@Gi$NMJ=akyoKn$bQ^L-Zem2Og^DF-VH+Gt(S8@a<HlR0kr^B_FN!L_eYb3ftolsNv{C8*rfZvRG^&iLg|jQ7g+_$`j><Hn9?eWg*vafS}&rmW2)FXzpHZdM!jzIE$M2yOWn)-zamH#6QdQJVH}k3g89SfbVYY*q?}x>^C5DMulzY>motDc>7st~jG`fPtp=JC4(<QUf}f?Zc97{3HlQb}?3hkTxqV~{UGGlqskV{!Y7SRE5<FZ4nEgZHc}l#s?cwmW!Fbij4!4i|j5Py|OzfiJ;8=2c>9DZtxKTnGO~R<!!8C<YR3oPR*gVZvb`EEc!P1-mZX%g;id;TeJTS-;GBJAW`_9Wi4w7fGe=%EeaWYr6w2Ndqd^jL0WcjYnDG)sn8VG!H$UuvTuxPo^L_g$G4JP%L*fI@^EQnzCRDcTeYWb(F1`K#X-=2;E$mOiPa1u82%i{VwxY=?y#4nQ5b?B2?zy}`zh6wr_)3CUq5I1|XXzn81!X*X<u}JRRBNl5RKiZ>|GeqCG=5(S6T>cy;M=o=({YHH@{#m?iRS4+JW+Ye1vK0T%&;6&Bk!I?C!qlcCGjovHpLw35e5qh^{yG`_2f<dgH^*QVkFop#Dit`TH`g;Cs4%dd!)#K_Ntva5>X$c#X2lCsivn#Ke^~&Ez`jS!L^MqiHSx#(%460H2%vN{`=e1;r!7q6_RL*-qlZHK%eA-nzxY!}W+J^aDJFiNDKc?!0Mnp;<$@#ZKcy>4vC7l2_F%*`wgcg^GEaM`(CKr>l*VT1o?WlELK;2Oo<lmVMD7c_81my~-qL4gOSlq#bAAsd(FSQw%5Syy1b1KW?OQvdojcvG9EhGX+H#5-%$-JQaeRo`Rc;W4Or}A(04OkLt>7pKXpX$b@iG++&cJ9;tKk1}`*NJDABbYC@d*e@Z$wrV>Gmv;2vS<#>h!vnn(VOIB3DFbsCq3V=63v#bJ6uk@guHT+t!2lKcj_YvqyL|hAb=)8bArGlTg%t_NwMGT=Os&y!x16{t_Z1P0pYnOCAwyMiuT9RiGPJ@YLhypnl)>a#s`d-Cjn*W53Q@yYK}bYp!F?68N{ykw7JCwY--e80~1I$%OIxh*NzV6uhGNfkj0%{wZOS&7^ECh|*|EUF+o~F(}67RST9C`tUz=+#Z`MzQ&HY)U2^N?NIY_l(v<G8rFqv;u;VIwP&j;jSb&ks$j@0XvT(V0nvJ^y#MBcH0Y_L3;W;whN8=C#e+`d*Ju+j@5&g~nI8^LF38CcEyf`zC+>;1cx5!l^pD!Rt+33F;@lO5)4@OMTXHH5OBeh-WCu(X)D#X)PzZnvb*eK|cWc~US3G~YW8I?#wpZ!tL#tteO>v>&)@O_ECFxy-d8~-fFkrJO6I?@>qWNCmuZ1_HCSKU9k+ggra=ay2-d<;p((0{Q3~%VyrD5T!r>YiNt8>2VT!A=8!zAIYXAh<ODY$XnUJS`Ot(#WyW6AbO3{T3IzDUX>kSxPUsSv(%ZX#kWi{>H5Q`}yiW{OPvq!P3cY=ds4$m-VpzRx4sddX!GBBc6AJwJ)~6>pt<aZ~Qw*OmMBF-4p#rtQX|2bv|k9`BjY40txeZ1F^y5)^mwQA_MU#9QxUECLfYqds9G>jY)3i&&6ZM%wZcOsgay6Zd>K4SguqDVUDA*w@=|b7MDTpJi3=N2gA82ZB6{(<u&+Hur65$9w5Ai_B%cWM`H%X2e?oivw7<&H>FYHNdne@Ocxw!TOW720^;ALj=yj7u>Dk7nUaJx*BY+bY4h%8ej^JqX8ChvITaXyEU73InIb}Qr2iu?xIo(xzNI?)$-Wdd8oXe{tVqXOsk*113|Uq0ip|ZfgIewsc@A14}wB(_^+TrdElJxpUL-jGQJ^b<Y=JZ0#jg&oKT@5JZ;Mtw9h4z-Te7@O%DHiwlf!^y_3n|a*aUm_HELRI?d==lXi$Kg8K8#@^BGb(xmyOndEwJX<~vVLp~uaZGP#0^NeKuyutYdYBJ&kOkgz&Yx=ZjC0mmDwY)Z!^$jM1cChqQ!7j?diAn*|F@;n!k)9koA_d+(g}fyNBDTXRn05En3Gah8!Q0T9ydNNDrf3Mhs0)KaJzu6IT29*K)LFp*%8hvbToy4h7#SWTuTqK_&P>L<6OLUZhmFCj8J|L_4IFzzr(Cno(%_@wz%nMdJPR{;kHV9dUEs8mQ@kFn-1#_tl(^k8SNdD-vEK@v6hwpR!Sf0L>Q67m`{*ZSd`Q7GgdSrsq5u`XP&UTv!$MS?;p@K(>2%P$20IqPf9dy_wyNVp{ur4(S%_fcv5a!ZgYXo{`4Z^dWD9@<ik!u=Ni*sopp<IEa}wYY(5!|or4os;x_-aW8Vc&o3@^k&2tA&oR@%fHbl?M_FgmC-UZ#30Y6}f*F;Iq(el^%)+b_=+{YqRt=#c=cxwaniT_%|=h7CtBa}iO(J5s`@(2bw8_lF17?15#cEVQcg$TlSV%e;-`_&0K|;nEy&x=R`{!J=%KSej=8mFgWwtD9fc0V2Q*K#tFC^>Av(tyx;@u-Up%lDQ&RI&<Ix%$+vGz(WI?O*jPXtql+oU7wJQF0Y0gJ1*c0fX@-pPj;0I?iJI$N)0<?X^syDRz_+3x1KHb7sHy1^hy^!G1XzQ<`v$d*Te(#UB57EJ6Nn?O)K|P34#FB%mb!2#?Jm?Vlwco2Qtb(#z%lg+#mUR{6eMWcW=RfwC+q@4f@~dRj}`dlAgp7sE_!@w6}E7*w-ac$UZXi5>ViZy``ZE1xhi8k#Lfk8cQuLR(E9E-NIb>J?m=L=1h~g*vbdln01=(Nj7XMSA&!Ln3KG`>~bDzXo1D&^*NgIZjvbJm^RdVV}H2f$7p@qQPsx53`4>CWwb{ei9aF2Y~5#HcY%<xta0h5B^0=BD)vU)vOJXhtMl}VB-C)VD<!t$>y=YDkM=;|H%FxBU^a};w%QAWR&8p6hGIzP_kvEpf(>c<Hf@)o!oqA-r0k<{aHFiK_9d67vlI4_cSgjQ%9}B4HyX}ykA4_(K8Scn8G43;;=RO1PBMKA1E!LZngaz9(16DlJqk{4MGrwPuz+wH!wVidO93GjS!(WRaBABe`ytnmRuK5(YfbgmLtBf|LxF(oSnBl`d@w{_RJ9UEEH~)o^xkdVLj>+O!Is{9<d8ze;Wbf={GlRQB<dynP4i3TAq!h~^#$A>1l)pyWq^g6M4d%GO@}<CZu=tsVu_V3?WlvSoYZ*sckEPZj`&rRQSH<9g}RdLmUgeAX)>>+k~=0q1&>t*fSM>vSY?=|^9QM4$sCrcwo-C7P31#ZjUkrD+?@hPR;md#CRBRs$?!|T;07eEvui|F*O+sz>)C?@65w~EL@P4FTZmWwp+X^^!0O$K__biQ5&!n{b9ndo-X$i6vU2XgaQg6JZ)j$Fvc9R}x1iYM!5uhp{Gia>R*H(h;9DtB3No;d(bx`%MwU=#okVe7LBZYzMm}mj6NcwKVUmhb@H^Z#?KyOTie_(!T=uN1L5oImS&Vm9lEYQOKRap=?|62N!b_t|`Hk8G3jSDhhrzo}fQ@DnP6TBDx>n^t?mGhY*DJ4%VK#kx!K<PDZ{TFec0R&NaaIBex`lZ4!d)nydU5!?($RVV!A%>O&$`{#7<e6Ny04IpI#L<??-WS1uSIsGqxH7(-_UI2_#kHeY;tI*>smfQSL)!>y^Zq&`smx8^k&quRzw|4l2aa?3ZM%QYX$SGE;-K3VSdGL5TzBZw1&RTNkEe;2URlg3ly9Xh@w@Qz*rK=O0P*HQiL|?-I#q}sWR39%Hy0QHOTvGDn>|0k~y1eLVp$B6hpRtq}snA^p@M`Huw_lMQ_PxjR{r~U}42Fc*xEI0<xwR4{R=SC0(oCx>HsO*+tcdvUYHLb-qTKxvwQ&p*2z#?Vrk!+GPlu%K8`Z8zr9VHMLQ@AmCPN43XY*R9;Zx*gdI`6T^C$4s1@jfo9wj7Tbq;=C;ldj^UyHDkMjfw_oY&)2Cu1i57DY>J7WD!Y{%^B7Y<z!#EkSW5KEj)|dnV?#Qro8UD=hpCbLg<;n6MWL))pGAmEqKl-k$srMV*X|0oAApiLFVQj_<$B+@QxEil=vOV3V;T(ves7rhq3p(T;0OdZIyoc-z%-0p8<ELvur0=<1f3i?yJ5gjwz%6Gbg);_m_<UM&3+OipGO%&h{IZ^KblX@OLY-SDc&A3!lr@zLBzfZ;7!9bQ^4^+2HRVV$>-^mt4yCHlCDF;oB4$YJQSIUZ)xm*^PB}%x!8W1^lwV2ye>;VP0c4taG{M!L(T<R^k;g;19wjFqFfmA!O<>ZK^eR|Di2}>)rc`vRab;Zq4KVQSd1ly<ffOeQDS|bHPuxL4Xvk1wGniZ2hap5?(6|go_$Z+YG&KD4*v!qGaSs$z)Y;Av?eTRCU<kOpauQ_EYRMF6K7l&T@DC91d$;8ho%FD}ylsQh!<HAuypa+y-j#~=S!%=wx&%;nIU{f&CF&bVfwxVsove#`0QSS)hKLhk86n+7E<u{4E&G6Pcg(FQ%`*h_uoRPXa80+Wm*J<MAhi!9?;8sjJ*Kk`aMD7gKPJWP?;q(r^t9T3_ds<yqgTnK4WP4+gM|ah&X6gt{sV2zE98V%&{zIT)~bQ|EgIIyE28$;bMt=#6UaBQw;LH_5gd1n{3V6<_3mCmQGyvGb-=v7U_{_AFvIG=Q2LeQkKzMcgRGKrU{;P!b<op86%blKi0;x8dITj7!Z8>}$9(6^Gq7pY3C0$|__>R<U@2PmOBA#>Sc3%$93vcY!YKf?$=szr3pked2y(`qN{4h=bnSB(X++6r?e32g#8hnyiLPQ6+~TH09_fk3ZP<3<fjETrCYe8U9wCuyZy2Ol!gCe4#zRBOZb(+5TLr;?Z!mmg1ACnwtZJj;AL(;MjB@QN(21SG+ElB@T%?(rb{pWVHXAnjO#4A)g&-a{yPK2+?!N4dS;r2Z8a@%SuAkz%tlb->3SFgiuUGznP<7a;uRG3MZ*r`{=5+&VYNT{fl``vCprx6jwVr&F4|EaPW96INK8-^CvN{>bp0z1c;?=bqt2%ZJaz;u_f?=IUbqvuTK|@tg#?TQ!6@RLavLaQ41DJQ_aFw+DDl^Yu3Iw2Sl-a${<08uMsYwvo-ei(UOzrvrn0l9h$T{zFvOt0R`}M5--udlXbmx#Q>KF&afs^*vHTZ@6Wt7!qs}T3D?QFiMxw6aZ>72Yg2%FNUB}yAs!HJ?`G(GYer8W$q#)QTj$hyJC?<i*{Pd)av{8JrZ;W817P3yGn%oR>%f~Z4r#4huP)8#yHuL}zY+lv3ab*Aq5IgCV2RrY(^i;~AC7RuRci*7dL`D+4}ngffTp+ld{P?g?c0=paU_~{;LaEZJPoSZwVA0E3eej)Up`2b4<Y;{2^Gl`#q=0m?T(nwdhW!@0Y9Jl}_ZXBumYDGKM24>P~@0gSP<0x?>(jJh33I4qh)g*zOD|bD>1Ly63^PN?n)iNL-4<}v^P`lT=P(R!O0_v-_tQf5QY=BM&N-ek?>q>+Pv#(!j1wQ!Ss%O4{8v8&B6Aa;+@>YQM><ku4(=44RdT4Ujq^w%O7nx*Zd^-%Jf!iHZeVRqhbZnx{L$!jT<(P-1iRY^(++|TVp!A;seiq_5(QF4aceiR%dbBS>f!`cKMZ7kd#BTwF7}7Af6Ye`0FEQT{h|;nb@E=JDG=bL;NQ#^oV}Dp8vwPY<_3Znkn8Gr^N05Z&L~#81<o5yzGKbZYOFWDCdI9Wjy6lxiDpm|1cnBpms5P8R95;nXp*5SJo)hJczF4lR*B|lQ`>LZkr&g=`a|Ab9i?wg-)rK_uV08mquL5+9R9S}B44j1N%vUtubDsh~es+xCTutT9w%0qVpfPm;Q;b4=_c~$yMO43#{>0tuN+|lE8x}WcCCy{KcCrA->r5xd7{&yMzmp)dDPp7Ze!PodyfzV9f@F73*hJ|)3X;CIq5?zZBnYcA;;S=xY0d?6Sy2QHAwK6s`+n}=Odc6h14aKPG3A!#20A}%UdKF*xB6&E;X3^@J!9G`EPj2hmt$YG|EET!-V-x%sO;38S^lHWzrsJxWU1&jxJCM;xTn2REByj0A(T=e3gZN%d?nQ1?jZLF<Xo|KmxZNU77kYTfZ$m)DH0|ZQVS#*x;}_`qbN6WpMyoYtM6o=La!k~5F6qGKLV#FG7NZXbU2Su@oas_swrv=3gCQ~tb4Vcei&@~(SjMPI?6<{7a5mpXJj6_2|mzrgc*}o>4-)KEot{@ZhfJ($};6;oZ5Z&SDs;|;b{ovz=S;n#=`SB&AT9MaiCFxvR!aB*5`jY0az`-`VM)`qXXSfrA5itfr8Kq6r{I82ubavZP<L=?U+8?c>}8{uRc6b5GBtRD~K3`lWlHe!`GuyeErf*dxHHxgZs+03<wG9z|i;JYZ5(=O(6|CftgAg@dOW(W;q!NYauAHy(8>#0N2mnv3xr6M?aEyrl`L4;%LBd_YzAw=4t_~-)0=zQqksP9Hd7YQ{A>9h2<#y##UDyY!4DRh$yUG5ToW7SJJ&Q8C@)h%?zJT9JCCZ%X8`zsZ(e=2(q4sn6=d&i#bN(RW`lc&-h8m4Th>O|EUF<UP{xEPRB?SAUGF2ZoyuolvwD6<}Zm+efifui4X02?9qpI%i86FAi&7$S33H%7!^N&HVxIVjS?#L?c9gxy2~Uj0{oDwI-fyN!JC9sZ}%kR=(F4-gaw(x5BqF`?M0^jI*YQ=eI%xt*f66;q5)&!S1y9=l^~gNa^S=aM+d^&TaQ<U)VK$b$$J0WE4^scM@Q!w4eyBS1&=sZlHPu_WE>vzo|zorSE`OL77D!BhIL+*iWyF~CJt@EDM{#pt5lD_8qx+PJpI_00C=iZHGU#(yR{r{Lbt)-O`WskKn&mXy*Z!Y8rvGjn&ZunU0heeb_y?d?GgMw@m+++DQxt0W|7U2xvMW63=WynamhjxX8`1}MtJ8W+j6=uE^W!izTg)k8`vIWlfiVC(~%AYz3!<alI3@r-Rg!^*?Y~}ZCI2rPZ1Ecr#%Z=D<EPkkzmB44_5Ozf#}?BtIGHXvP)XmL%F9Zgw)JWr;JWByTq8`J+PD7jDG;aeP^L-Pe}taD8Y-JC%#SHhH=7`s+4uurw#QMj`^+T^f~h6&-?!QK}S;fnOEVCz$Tw{NlXdN%j^wkwnAx3aBaeavBy1wV%s&3o)NiMVpXj~E1KyF8sLF)tPz!ivT!uQX^sF0>?0x;qy-$ySeu8yeP@PyhpK32jOGX?^XyjbL{!wA-<jY8b%Rm<4ZFY9Ncr0WO9I_TrUfR?hY6^uj`u3YT;P9K`5v}UWdH#Ps-{!<4^H4wO6sHgCtlvg5~Y96G8%310)C76!zr<~B8PiFRWOyLXH^T*>*Lwe@`HvBQc978sRO=Z2b=<C-zp+c)RKcxK|+NG-umPJHDa%_ew%jpwvQFM>Z^x2!A*kkUnjNyC|@VyHUn-S=h(%x^$2TK<%Tu9$;G8A2!*yF51c7=#u$tK4$Vn%*p4~}m(*;+rG;ZtbNd?HaLpg&GV@Olioyh6LMT?xjt*#z4Ra1_mwwV7dU%Tm$%cn8kAcguqB#}7pNzGc;KB!|?iAlX!x4;{=o(|Z$6^rGt%T3-5Fb4ekUM57WBMb=C%q>uH3CiZg`-O&>E(7+#&WJSYqhMIP3RUDIW+nh53ae0O*W13RCmLPIai!}Px}^=+fWpllbEB>ufIHFhZR$#6<pY3ZvvDd0q5Z?io7C=WuM7%XWkxFSwrCS1F>_Q#*N2U`>3MNq_ua}VMxVC!QLv{!;xv&)?X@ma<(wdZ7aaPNs!F{gbA6;G*rbO=87iS+Vd;WHzAK=;3U~AfwGh+p{N*(gaVox?K!Egw?zUfimwcr=VC*ip(8Vy0aA97!}mpNcxeIuJ@y6SEyLyhAmIdBvTKmZ(1IGkWhS9c0{C{w_Li{$;or)Dcn%s6Y@7zf<EIR&m0e4PY5mBh^lA1UhF9>D5u0QTo*UurtM+<N0eO%jOe;qyzLsmVykDA__yNC8Xktm1x8Bxx9M4y{lRZ3N`fB;POqP?!+P{Em9s5->JN>v(`U0kILlS6Z2@jI2lypET=lq^(h$_);`Dk-NiCUf2JM>~qF3#7-1G7PsiHgK4|Gwp{f{r){v%joo;MiZXWBqseZZ}H*LBsV;+WSg2MEE)Q`#hu=26MsT*)Xz8FG)rf3n^MD%kxR2`Is)!cTcgaYm1xi!UD*f(>ONL#Buoh8)>Gs#ocidK!qU*j|yG}Z``QMkFbfUaEkP?sIIN+u>nG&8Q~T6RKh9L6?K4NFaeXzTsT{40)`VjTCp$J%5gth{|=v%8fFFaW=7qO-`HGfy6<*?%$GipM75tqWrRrGVO=~l?mPLSh?9W*2a&^4rxUQz{mCbjj&*yZ$5DU|;^M5AC926o^vH<~0d_4J?9Q9A307a@#1Ot59jtA=L4bJp@mgM*_BsyU?nj=@K*7I08@88Lh!I1K%3SVKfa={v1qb3^Y+`Hz8yzYQ%fd$8L*WPx8XpdH#Z8CZMYO!wI_}`liq?4$y2)9r8{@EESquYN&Xq-33-RdK=CqDT+PvZC_K2)3jouXW`1Za<5{a%s2%McvFypN88dlZ;aH2wcWf}c!zlR|nWEV43(sO#mrUNSdF)oSD!7Q*nXI+T;UM8SCUg;tuP^)MaU0W2EvV!)9QijH||E!4dntl#kPChj+;{y{HWdA3$7sQymt1sr_3*;I<TW8tc+NMGPsqDQ-iP3$Ym;=ZzDG8P4cekv;i+h;8B~T!;5Y;hkM<C7GaqgV51gEaLA2EbB@p(DLpeZlotS)!NE-gc%?8aQe_CnxK4Kl&5GZu=^jBi4rhrm&9AjTwfDDOS@D2C<6W=#AfK|H6q`KdN$SAr?4_R+z+A4%TG+?=zR9>6}MY3p;w-etsVMlz8;AB=?PfjE4hxWmMTtIp5q10peCqo1`uD_9%^aI+i+Bdujwa!Rz8^;MFZ_pu;Wxbvz?6mnD8>S6;<Iatc#D#ihyj&3X7sSKkXFx&M3yNOcn4IOh2n)+$L;+5-J)7;Kw)-m>oeZp?$3mv>zLg?*>U~)MSXt%%MYCGT{&^v`cY?Gu4?TN#f;U4$=-sz{cI;Z;~V-q+-bEh^J8K}X0OGsF;)E+BCXS55|26U-sW2*&ijC<4q)k|kxh{Uta>J_<$Mf<M_<}cyo4d8yXjJ-NjZ<SNA5`Wf67F2-T;Jvh@r?-LiF0g0qKn=7xxfXfwEPD7X<s}CW#g|c+6iGbRi8lV3?6^|L9mO`5dKki*nr>9FRawF8mMOV1exhZ}SCJs)uTDJ?2bE*I-_qIt$S;#^$wjDWX~%m|eE&r)dRLv3lItZ&uDKByXgj$m+!i+_d)U)vwH1rt2dgC?VSC(`K<JL`t5`7PeF8&eZn$YIu4LxH7_9el;S>V!xU~-i{1#3seEBJ5A3!ZnNT8oK-1&rXIllNkF00}7T@;Qo)p%n36urCdneiA3j*2vk@C>{L_T%c@bVm`U9P1=h3vfZlC#Ez3-@Tw3vt1vTi_cxiq*V{;p|uU>|4gzW`>RNYl5$BXJAqF$)ZAf6L^;X&B_>mtmm=g8O7f9&8V7S=b1gigaZ25R#AX&jaa%=gU~uc`)qO${6z0M@oAF5E>Vgc|lhE<*0%10GWABQW05Po^1JxGc@F4R$gGAI-<}Ozdw)rGqkYH$ryc?wMyr_~VKSAohC|reHo~!Z+YrIEmXc_1lx*(R8O?!Bk9$O_Pssu%WW+{*{2a!oK&3+o<e*ulcUzA7KCO($u0HY?DFlKjH^p3sStBw|*K_sE*rz6{9NAYAN`K$P#mG(W~XJ|#ArB=8sygWU-T0)#lNmgzTN(p-JwP+@Fc?wMg%S_*ZK*U|e5*H?LHoKwm5DD$f>@hBG@^py0ms_Kv0tAd}$F&9dW^Mc8-*EOePiwN)g(t6n9szeBj)_tiGzx!2D<BpN-yY%59v#t@>XMCW>6M8WA$+ovz+nNJQWP1UydHrt1=m3UWfBTrMU6ZtHy__%Z52zh$|>r26DB9#2nhkXB@DDX59Q`6j81Z;6F^`HswCQyU|JiENFcj&SD4KRwjO3_IYN>ab2VFF;JO&x5<WwgX2sHArB8r8BCZt=h(X@_%~#mc5>mt}*&GRy$`;}a6f2HqOM%kC)k1|?OdSAP!0nC!3TOKoZh$l^Ch^NBh-uF!g)`}pY^P!((DLsATPDntJL~hKEALvgr(W)xx!E?>m<kZH&9AMBPjn|eH{aEXg+Dz*&d|iPEH99KyhBZ-JeW4b>97=cqu3_P*ZmhPR=bF$`|Wdgl7iye^I549N{Z?0lEtKI9RdFD6%q*i!BscpgN&nHVRD$JJUZKtg~h~2boyp6#f|-t2b4lad}6qQzhGI?9f9I36P%nlspdsrd8)tE6CQJ<Hb<y~5y8yN%#H2|-&$;_8mk`Fh*Vg$d(rsDFQD1%4VMT6D(E*um~RWZ$c2qO*lPI7yU^`nI~{o$oGxO4Lu}u$1Z{#>`DkSz3^79lu$|ETuyUt|6MTJIyD~4p{FhY5oFWrz{kzrLIl0ITQ16&e(WI^aAOzp<cH3bX-o(*{C^d4gY5sXXbv=ri?#`}}ZO~Mv^9g?znJtknm0STWr1L!<;_yU5N@k%#Ai3FSA|9$?_Z~?S%?tZdFwzd8W;LX6h6ry`!&zVylq!;1aha^oZKZh%?O(Jg_`GmKC1Jh=8?$2Un!!5mVBK%@O#;gXru%%=xkTKx^RDjGmJPSaFd;PBCNRM~(5uDm6=!u@RKRp{Br2nt|A>ky0uUM`A3Fx_+xkkABp-qU;q9DP>{b<`fmMsj9lTUexbPM`H;s=lca8V~BaZ*N6oLhsf3U&a;3O?Y^Y~)4Z!{`uJMgk1jB5EjgJ?4C8S5@gy#~sES=`7LNO#(~V6SHaC4K!Cw(7Q$D_Xum?(fHs`bZ$9n|n6Fz=^mW2prB&@!fC3cga7{H)@CtAmerdfr3kCa0b=#cTG<<!GqYz(<UtN?2LRt=zz16@y59gdEl7p7~d#m)~bnqV{`G^EvGJZE$8fpsvK8{035y~4nxgsZYfcIpKyg0rLwvI@ooDC8xH`}8Ge1xNMdE!OV2+eVhTXGMv$(64p$fa2vV{n{E`4*eInXEsPnnTuFcYU9;Fq6+C-Bqs((uz{t<GLM&V{#8w!2%B16)BT$>VLsx&^!$^G@sfP;i+`HS)->l&*P+Eg~-5L!e|Lk17Glwed4NzT{=+O9Vg4?^58xK^e-d=ls!A-kv?UYIK-PJCoDX2(#$FFzf7CYXI^eIqV<bi9&aV#8YKEFj|+l%r^*|Mkte4UjVnJSnpR_G3u9+(1oyW67k-q6z>EbaduvDX=DzNY?=X!6TL^b2|W^u80enm8ZYvd0)JtM=;>Y%0Nr~p`gkY6too9irW(dtP+_ME1NB!uZM8Ir5!jhKn)Ur7u&$th<m#6-e+poHXuwJpI`Wf5w>~bG+($3!3+^Pn{<gy^3v~km}up2470&h!46RZ4KHn?qJl38TevUdEg)tIucEEtXO;To4b1R>oX}e=A~`F4`Y-E1=Ar&}d^F~iV5OiVrzmE(&);D8UC24AT&d=%g3In^$HZfVz~gR7_xtdxfo<{^6pk-i@6Hbdhr<7&*!QmXQT^3|qTQ}I`HOJpb_jnEq^#G=+_}w2G3y)$8aBY!`dl=Kn#yJf5pYnr*6cs-2auT#2iU~!rb$h{9l1V~*E#iBadKpA_X)blOg7uU(otvqM|Jhi#7?^$i5u2-<ARdArfJn`4uAMtbk0*eoDN*zrRH#?ZsrOj=7g^HLdcKCcR8XJ;itBL6EZ-(XPH6UdAL?AB+b3aHBh?+0;^xYmO*tNIWXccv~GY5ex?Dsk=9Q@%H0f#Aw;Y8s$r@MU5q4BQyyVA<b$|CI@W`=UR^0?-{9Pi)!rabTTFHAD{(FT#yn$pGh)qDJLpa~+_d&^PjhdH9@(=@`K)qWO@fQPz85WW9gGqA0(3n`vn-v~-2AdWLwzY}{i8zlw0a)2{i7sgZ|X~$s01j%W~kuv>}Wm|n_<^l7kMSEoY5Bymz*Ky?JXB#BOMTst5SI~sGo)rG>Oyb!@(kA&9SeYJ9JCVK8b3{^=-wDK_OHC`Ag_($E-)4kEC-6=uL}j%2iL?)uYM2JgK0%!5WI;0{UdIK9<cvVvBTL={2%g0%M4y!sbnnXbz`Dg=qFc?DLgI6@$%>(Z@M3;Zm6=*}>+6U3!&rJy|VJT~BD5&&1N2NkZY0r`4|Dl74E_j_6B~m3RDK*s|xpsA>&ys~mt_Ozh&avlK&naVz-CToQD87BdCm%(swR88(j~4Mc=n87{$Or<U18Q3bGcQ37!3n?2l!86h;SWa<iHKzVsRqC@j&TxiM9#bU$_36+kQ^0&+kS2yr5)lGM5Sl+N*v+&$l$m&)TU`@ivlg?Id45z%t6%7T9xap%%r|4e*8WBw;?+y9u?!kj3HuLSsuy0<CRjEC<7bhPqlttNV^Jbh%Aoq)P8w4quu}09An}Py`F1&E~g*(|hXb&oHyOx^^>}zf;e|r5eiY$+|NDKdsUJg8X!@JcwwnXDatQelEW>2q_|4of@l<Xf6yGQW|H?DPkno%1OZiPe}#dk;y_{@pmj2vXzUa!*)4alyUMnE`k<C8*t9-qoWr#IbBMQF|EX@yw2(^64>Q7d=;w-E*?Q&rids$X%>9XHA)DprWCSvJG0BvzKcCk%9(UPPOYm<|4gdEPf53Yh-qm!MRLBJ!J(DY9J+4tWsMu>m7;-z~4}6iO=T&=aQDoo@8eH}cZ|`n+Cf3JY)E&sYa4{=z0OrUWUcpG+*k?0pgI?oHN0T4mKnx(<nu0^{Ku1aBK&YQqySsvd7f(qP$+ZOSMyx7qbNfG&ZbCU>3N!r-}0RN)0@6mLbR{K>6Mhm@-VCHhE!JmQ!M1)sEJIQ1pDC95n=%Dag23`G7(`&Ls*M2*ensw|P)CAGfchI+F=FZXCFSP;ox(nja@OXN5ZJq;clheqK;tfh}g$9$kf?~||NgEuYxezc#|a2rJ}ep=GpMQIlTqpH;1;fJ+Fx$)YLFgq^B!fH*h!K%8Z*Lr3VuJE3YHm(CV9}(b+6*>tG<(#~A4Pr_bzu|pJ!U?02_ef+`-Zw|R0akkW=?Q1*<S4MP$KSk!MAH%U_Ty)T@)$+I&GJNiS?E@Hwad~lkc2t$_uTS6hL>$C8)~`bYKUD$R1Lj+<PmfFxf<6+8Lgf~w0X_0vtbk2RQ#TzIT-r@O564cOW=E<1o$}Q#LU;gDF?J*$m>EFOyuCE$H}EU0LvB2aD!}lf&MEw(<6;C;OG7=qeO)ok!d!WdcOr`-7_cr@=>5C@uDOa05aik1)r0PiA=Kup4u84?Vc!wraJm+P#TX}shXFYEKY<OB<Sw89LiWYb=SF7`_h(fk-Jq2zucfUl?mPlxpS}8%r2W**>tfN@Z)4ou~pe$foVw8b1(l^L#`&r)P~SMu}w{+YLY>_`a+H`U_zCXW=aVRnYQ*NOi`r!pg<-ObhoRQUbBjSXxDN=&JZ#8%Ti(EV3c&~W;iE3%a;OKlzVo_xr4Yu5c7w+^`b;JiGa(Mw*K+0V`d>Quc|>4+mPpGQ~j+kdQ3o_BTPk@WNslr`zX?cpfgXT=*iIutM>|D-LJdLCrv|BfyKcUD^}bEi3Fd>)(&Y)q2TTJ)rZkRLK~IaUrr;dDIEz7aL|r_ce~SKVpCO{v~}WHXdWVSBMpBxls-*II|Xx2!C@5>=)YGj2}M52ylU^DAg5}12IsvCuWL;=BbXRfHH!i2T9c{Pa$>fo<5Bx=b&~CFG=sZFm2mS?;mbg;*VH>~Fc;}xYFkRgvk0**V0p2Kgjgw_n@e=kw*N|FAAXw%CszO!218&9^@tKn!H!Swhh*zPfEtO_bUlfIc7_VZJ)5CQ4hclx8<WG5^e$#x*eW!Q7efMTbt#XBaSZ?~QtovS{S(B?vY*0u{?BKZc{BOh_g<fQPE#chQ22Q512WDBI#QxRZ128mjyVP=@4e(`)ELG1uY*E8t%91jAGZoZ|JX^{y0B}h^BRzm@i4Azg6Q*=(1q`Us`>5qM34|p)lZZcl_V8v@jHigaLN$l20p8*&So#Y+mg`!-n0QOzj*kX5xM$c!i`%Zm@y-uki}wwK#?|UkK57UfHdDWUl#CaYDqc&8p}q}=L@=mDz!YK{^Yt864I+RZsOZwZLQ@XldvO-sR)blnY^VXJLm%Ag+l2iLnX-a=J9r1RG?@XWsTgkHC9>8rH(T}u*2?}FQbN?5MPI9LIP`aG&uK$-j7@E$Q&5v+872$$1~=FHxxja<&yWl-Y8+a-_%(K%E&-Nm*hkxpAGo97Nb4K)7jrEt~~^I<HHEB-KtK#9rh_>>WFkAK5Cu>6uHinWsrBAmSF48ky#gl>nuRUiIjRgKuPCQxc$ItV<l_|Gop>pAO1Ri7MmNBa@z!DTxNjd#o}!6<;_&raO<Z{!tk5Ka+61q7plROdyK!Tst(XV*)?DA3DT#7V&u{<^*8Te9O&ET7G8_Ab+#~+z^Qh64}!MH>c=ThkprrhdA$y#%<j5*0oMqu$b~iX*J_nMike|3@p&G9FzH01LB|KC-LpeE+sRDu`Z`c&5GWD}w6?^9`{o-tYC0!Q54H=niJ%FV4Yv+nX!GH^zlSFIMINNIWt-J-%W^#6MPD8DqDxf{JCKu&N$kn(1eM4^EcQ8x$98F8ffJjjY|9B0<`iT7rxR%P+;Yo^@<Xb;_H)A7q?oV$1Ds4vWwed3rcZ&wEk6k9VGrk{67>oM8q3+bCm<2dMk${IK8FCEmi4<)!&to35RW3}y>9m!ywu2!;iJ4QqkB9O&y(GLG%TGe=j?`iL!6~eWra_0`54U9pJ0}i6Q*sjYr<>L>T@*%i08k;fFT!z>X2AioXyNaB0-DIwyOCMTIVT^7ROFU*EC{Qx2g$mhHFvv_XSOt_gr<1^A@~|og3M51esk|M3@C^S*Ldo9$})cTDc&__X0E~aPvk489tRT){hHXmV~<ta1&&;S#Y9N!^xMM>U@wN(7i~Y--xSfu4y=JeH?mLj?DScX=9Ie-jt-}O6x}{d>uMfTDUVwOVH%q)QcBu*Nf4H6>F^-zjI%vpjcNYg-$ULW!Llbol@yW4@;A<_5_cGJguZ|z`*i)XqPL3;{_24)!PQra@)R|_bS1u8{%w4Tws!`l1J__M1GMb9oSxUW9J7PVM>Tnx#78WTW{}|N}jQ_VJHYzU(iXTnh3yK%rTDFwCiJVJ``v|%B=Oe^YZ*w8#L_y<FPbZX~IK#as({_h>KFLsRWPWnNbe|9*JYPdItcEs`*!Au-%?K^o2N=fX-@z`M?)|?<b%fV0%$<R*|O(>%pc}QpZzQsZ4=urljm8n96S7hEfhQXe{9;!<#oj&`WLFF#!T(UeO;?L=5MOTVP1U0{j#pW)9&m(p(^!vlLh2LUY>3ct%;uOckKZz4T#vt^lB!d*z3;oEkmGGPI;i5CG5WH>>R4nf(P7Rk*<Fh*ri8+}7H-(w!hv#%$a@f|<E{LN4mguD<UQ?gt1ig)=S?fU$&<Ts<@l*MC!ClM;Gz25`^paO%Q1p3#SDDsk_&pKMs~d-BsDR85^#=_&@*q74pJ@K>g9Mf%IQi3n5%tA2B^;D@kp+L2@BL)%Ayt9^(y7lu~jQF^`=6QVG5v4go{o8qy!qNYD{NJucl|4kM(AIU8m%U5!=v4y19y#gX%d2M3ni$>?AEQBN_thWiEA{1y<(9!lZY^%P_l{KZB`su#Q|MZ!oKZ!{mryAwe0BQD#_*8UMiL<(OTH(s8I!7~P&MCJm^vkYR4b=lm*&2{Y3~wN~@dUXgQC~J##XJ5yc{Ddmz0LN(Jal*D0SbJ|^y`Xw8XNpg<Bt)8PL11&O^SBCZJI!}32R!l!2D8-Wq}Q^flGbSNVGC@RZWA9P}adzGeJ$b*6zV6Qu6_%?m;+mNx-)ZzUwdwv-xaWJ7wxvpj{}Wxp^+w;qQ5v{+P3oJs9Qbc5`kJ@D(!l`n1B8V&DX}<-VDpB!we^_mO6M1edO(ZPxL^;B!WVghUkX(+C`_VD3AMJwzjJ(MYrgV))>GN4+JCz;Ow&dp6QW+lLi<1R(E$Q?(<eEvRi(LaG%|IX)jn8~C&+W6r$#tDclSPeV?U_stCdee*q9I*VG{+9&0Y5hnWup|{C!DC}!{o1##)jP*q{xt->E(BtZ8VvKpA;B9Sh%G7?*wh9glQf|4gmxbVKz&_i1a}ql93I3D=<>jc!76hzlN99(F{2WRRmaR{MwG}TTq}a2rZYR#AF-vt7^h!>-{yMYhFd}rR*MVzY`ccy_HV|Fizk|rZQ3G%!8EFS7r={hp6;Ufa>BU0}d?~Ac7ZnA{unG(y?u0^gjKKXLZz%$pETko3R3$|)OA&Pm%8MTTV`p7i7mC4gGczLS0TSA4i#TPDBibPhf9SO2S<JNdi0E!)gfhZv{qsUAwJ{hc3PsD%%-;z!wDNN)Gh&8id6Xr@Gz~nP%piX15QI4JK*r}Tfp~d)4kVYtiBpnO)Ch`Ei!}Q8pj~)!kC?^=pB4;nmlSn}+ToqnBY^~hjz0A>y8wS0EH!*ca<BcrP-JLv>8n^hv1yynS?5Kl1HQ0Ae`127)7~K^vcPG?fI9YkH=^k%9J&ri!@Ai0tJtI8WXwi$>t=1R%0dw72CVkogKoNLc>?`8BvjeA*e;^?N23vE4ir_XefZGDdJn@&{f?A$LtDRu>DeiM205+PVB47WZT<YhPkj$ra@K}^istz(eEaD9CQK2L4^7}Q|A{t}BW45>M${Ut%-0S;IcZG4eXhT;0X+QYX1uTZO{|iVFe(j;@DHzPbQ(;DVqO7>H76g(Zx}qQPv%LV+?rKKUM^1^jF25|Yj+`vRNg9Ih6pA13){0U81bqD36Lq~4~9u<X?8>hUFj;=6l;yHcoYQBzlQ5aW(p8g(|^mV5yShF%ow5LAyQ(e^U{c0eJFdIfiMV~Dy907KW8R<deqwXX{_#Dlfe##SHR;#zq@~PeP9@vLB+d~;L6{m6LoBYk2Q&?Y<Y?Y{?W}faD2l^-A<{H@wa;I!LZp%Lq~%lot~12MKZ$>q8_Y5Pbe_939|qT{)^5WZRFY4+?wni^rV(quZN(>iIY9K>p-%FTFL~2Hu<4ayyGprxr`X0+XXg79iY>2^dgO&5J@|>BF*;>KxO^6%pxrQDM6icP$T1F^q?Ke86(=K1GmRP&?Og)X1jY$IuEEZjFMB)K+eqDEy0x^@O3E;5Zv13N<OLpF_z?rfk)2j5c^IHbrgkfDH4o6F>+VU{R&)uMc5l?23&ApU7-_Y<mz)c@o4K9Cs6^}hdo4SkhXd!vSn*aL@AT*lV)IMT51VnIg#wYS+B6Y@exIS8&*WUhLIqP7%v40Cy6OulD;D={Jm6$UsY53u||~QSDIn1xj;`}St05T@*P4z#~mB|YI?y!tMCyY?)oJ(+H~kw(BmR?7QsPI{Ci%vXPUgG;}5G6Uw9UQ4d7{){E_FPRH-pgx<hzTxMEDv)HV1+15?@TX;z`a>+!zl8$bu*y2ib8h!$oe*ytS@SPC4XL5xpPRJj0<G6pH}G4wE7BJ<drvInOh^X%?}EP;6?Na_`}gc|1tvfpMd+yVch{B&DzPlAIO$nStiefJSKrRSvoIxB&s&d4E&6NH&-sXm9kBxf*0v{JY401=nfG23VNX9>}_Dmx<L;<dW(@Z;xw+W%CU{(}pl0K%!^DqqQ2UeTo=rMIojzvPJkRU2^aWN>Ee**s-ulB+hJ5B!=HX`stsNa}{1!LT1g*YlCk>cSWn3+~_+p)t8=fhP+M#yp>)@lpFHlI!G&YP%i?aVB4?opcidQ*Z<io@32Q$Ea4{ML><=q09;8BX3Wl!FyP+Slj0~mVkl?RXJdgG`7&5iShrDb!llc!hCQYDOYPTGE+7#Bgb|gC!QwwQMt4K4ru3MwS8?|&0LNEM?Wiwfl$r_q5YS6-Ha4Jo|o*?c7FG00YlH-ymRt@OHoenA*N$PY>^f5{oYH$;M6+CQh~jB7rH*WGMfQr`imeU@EHbsnIz_#>*$Q+X^+MppK^vj`x&yyEi(MqP7`7x!-lC?J~fJ9cSC*wrj_mwEp=cs26N(cp6s(cjNL=ivkOUKsz^m~edSY0C3n4Q)D?L!^=(!Gxn186pXPvt*`g}&0M1>zXTs3%s=^(mMgrO@DszC<d%#Nc=9`ht9X_H_|8VBSqt-zX4Lt6QfqAIhpwr{ju(;B=7Ml~JWErhWVtys?yftFS&fwX)9$2)Zx+`L!Qj`-pxMXhr!5O&kY*jQ3^Pp~p;$r{gEk#|akmXBzfrrk+QZMo9&PG0!m_CC6eB+05TxXQ@2DTA`qiSJ=IPUPvNPs$H;%r7?2#3nSzkw%tkDflKHyC9}@<0EDE!>6J#82u4y+R}Pd*{G!g2};UYl_Chg2+dn4u_`9)^T%6t$AGnt~qRg^RwVLr;-parR*CGa?4UaGkd|?wjv~X1-+_N-ojawcCRsC%-4Bp%1Xt~KP=kmaxA@gH&f4TBc90%<&Uh#!fO>3u6E)kOWF33`~m^OS;!BWZ<B52`^L;(!$fg(+T#!BEECkzVZLc>^jXTS*Jc%-n){+_X%_N9@&{VQnesMX));(1TN-!s3I)wqE%3K5yx(7ub7we^07vv4B|CMZM(&F530csIn2#nhpQ`ypb3@uy;V3pK6KBJPSGl`F>xWeL>8my^_2&dTXhpur{cGmPH695ZVKe$|Jx+BAU+;VPrcjf=q<L&f;uq-1?Dn<)67m=D;_O_k1AU7C-izpKC4EuF-kKB=ybyGjN#<av>aQs;X`8Lrm1Yp@`)0|$-OM<|oGo6qJs6_lv6=Z=r6V(=kS{53=`F+8E@xY11+h?xIVyCpYIeKBN{eq2?r%n=%*<#Ch~hk)Zuf`6k89ePKrYZ0FN*kF_d%bYp^O$odGAGC0PFOuHw+X|uCb))7wp+MRt1J%zSHyDq<K?L*cj<Tcm!ltCdNm)&i+^-50vPb8Mu_kEGHU&dtj?bJp#>My{(Vcs?C9+{=WTPA!gqak>d3-TU<YsjW5<>p|&Y;^904?3`x51{%DqDFIs-h+ylM<S-X3G{5e=aKfPLQy8-1>HeyJWNjTBW6nTyHj><|6%LDL87EhbpO?8Qv?{JuYyH-a6W)>kQ8nZ)#jWK;74Y<x{u(CM?ajDG!eNrSiQ-C7cRDB&-*r>(F+jn}W7Fj|z85fhLhxm*&WBZ&vDJfw6#%<g2#sgMkh*hlpz+rNaF<cDFF?8C|PzyyTE_tFys2T@`#6>uCR8GV%+{^xP&DxZxsbZn()ylVUm4pcvINgEYmh^j){NqbPrf=#TuK`^rgRSAncI$9$0XsWE%3}UDHaVsD2Y_tcTu8bgT$lhu*V;`Q8Nf?ClFQ7NX2S9v-~Q(_h%<3EF&uRC8sSTxFyJ=`C;}9|v&JPS%uoPUD!$gBOajRo*}<{dh7iAP*S>_~z}kX_L4Y|yc9udCoDGm-B#|fMQ_TD@!#c>vA!v9O@)!F^L8s|6EX)yf8(p4;$B{ZMKBrBh7T^8@GCY2SPIVb)Li~tX4nLZWh}%wY97d1~fNVD*WtLrpyb#$02cgY5(0II<Lh9q42z3>JLX9>D2-KO`H0G=OTLUEVTKB2G1tT((dTf1_6f<qY{bUiUOWb7ea7dnWp55S~O1K^mCYvarQoLfEcFCR0izA$`53tQU^vo~t4;qZAUt^phRLz1?_;7`D1-^QRUQVQu1JarZI%`J;oVuMM$8V;F+n~M`LNaLeT3{?v@Sjhnc=I&45k6$D1CcISFZmMt)Yv~?fJiZ9`#+2+_3Jp&dZ_%S+7fL*eI}JiU)uj@NV@WPoQp>kd=~$)8o{IpM)b$AvsP$_U^Ba&CE>9C1@Cy}^2sAqdZU4fNW@5&d4t8!3B0M6W(12{G0uDUHrpR)OYFwRrMu-BlPHda3<cq0oYbd=GzOfRbQhS#^5W!6eH8TO<?2aaw`Y*o22e8O+3wV?+2S_!D00n&K4KS@;giSEmM4G7w!&iB#&1S^dxIJ}GHY%%suORNnTj5yEuA@86*vfe<uoJ?S5aQ7+@(v91|VF2jfdfLMAk^s>nvLqD%4$yAVM#_Z-|pW)OZX20!F@u!%@lNS`~8S7;3H|V5Pq54^cqrR>ey78?nSY7U#sIm4w*-70I7fvx=+HkxKRwFRQ$-aCw<4!l37lE_Eh+G+WBEZ$MK4OicUarJ&AM(oYWX;hRHf7?JnsSwMY=p_u8f(=6Em_sg8KvYF1!lQANM^)lz}YVh1>@V%E+bg<$lScm@7S64Cu@ueNas0eblO&Fo!4&}1U8Qwr9QDnpo065#9QT^KnYmbqW-HYH@l5l(0rUqVo+b-GJ+1)?NO<F`>=&pek!G~~Qbsf%K#=-wZ=zuZU6ReP9MUsQuMLoNjFuR>y+5SAIM1J3O3u@Z@LLMvo5iT7kJ!V@fUH3|4w_f7(+5;TfMRLYs){9IcDpVqHz_YMWcfiM?I1Emz8sN6OzX%=y+J3_1;$wz>bL6siY&0;hDCr-&E3F@54hAF#EsiO*miyL9ridqDp{lDWSXc9>2$13q2G%T%+BLqyFOD$SHzBPW)wn6io|||FDqSnBtH*xZN2V~dI|}3ULz6D$pPqV#I+JfK{A^S?1{9VxlGDJqzy_d5`4QR2p@}5g^p%7$CH}lJ+VdXtfp;Zg73RVpvQS%cOBx74ItP9Fiy|tM<*FRXgsB*y#Qi7n?plsG^H|?}*an)D+CJ7WCw0{@_%mbq_SMq9)AXzL8bwM*0YzpT<v(QZ080FcE-+hBQQ396=!`-c_mJ<Z-Su+6(HJ!#*Uw%_95zr$Ka2++@d(jRCl(eJTB2)8=&gu3gqp<@)dR3Pcc<rAFgc;%=n>MBXR!Yf7(uD{=3+%Nfk5YyRtqU#YkP9VoHo)7ZwPJ%$UO0Eg~%9SF|nQiR?#g&y8lQR&K|U1K$B5O7&Z076mOJk=x>6(9xJq1MQiCZpbBFH286625@UZW%&w<%UfR$KdmL<gQpuD*qJ3_k^J3J%0)@GTxJuCz-QSRd2{G%pmjxK-Iw-D90Ys9F-TNq6Ma2<hTN)ROK$pZYtB*S(==2VrG~M6xN1%e1X=D(1^4~<{w<?q00A<fBqT2*KMFm9~`a{%ASioH^kC1*`PbALTS4@I<qedS+#)8i?$3TZo_-`-5{vs}tY_iWVO@EDB9AZJ5_pAym;PX_Q_6fkDZ_yGzi$*|hCd4paFq_JnUow;fjA6er(4>XHiYRKq-my@g8WKTl6m+G<lsS6~7oDqEPr!k92UXekirQ@rOv~UtDbE`0KD;+zAg+O=^nxWQ1=1()k_cu}*;39~9g7?=VPesFe4A;L<lkgM<)y>Se$@gc6fo$&+02Q0ag^O#1ViGJ2vfe6sY_3P(@6#Z{J#mwYjtj$;<NKDy7x?wR(DvsOuNWIe8{(Z^Ncm1g1n2Vj&<BLZqors*A<>Eq_R84HAn0p?D~jwH@NA(18gt1ee6yFrN>JIW#A-?eh;Xzf@WuyOngX%15D9(RFtq8G{Iz%5QjFU5LrsV0dW)OplaYUk{_qV7tG960rYIb9a5o+3$3{Mn*kPL?@vYe^qP8?(mG3sXlO}B6tLIg6TTQNMhboaNfWA5sJ%s*mB<^geV?9((w?V`2pz$O&cs|b^hkxJRS^^!rr93+?<XzVJ6<C~9aQlFr;;}!8-^S&jjO^r4SIbt+;?9zC)seMGf!5{{QNeF|2{paDWDH~6R~uz+^xntUxOVAFrSRWz}X$2Ej%||FfhCBKp7wib=VUwk793kIE~X%s|nBxf^^hDA-zA<>~PPafy5c#9W6D|dj%pqGPj_tZ-W4oSN-jfYrk23(C|FtAZPb<d`^}H6urq+?q{xPr|!9s7ieN;SD%5K#e?*;e>HPtgI=l<XnNch_=^l*EiXjIm_m&D`ux)M90YUClwj-7ydzme2{L$=I~HqOP!qGE0o_O!)=K+vL*6k)?bS328d7MD2ufd0Q?lRnsXs4ucNOlTQ!Z_CY&h4CY3?l-GkXLh2=QY)JO&U4fuQ986$SqS8k7thK;UqSI_QOK;R?*YkjKPAqyd}~tPO768R)3NR$HB61Z%X=E(y-CLXA85EVh&>rIaG0+z>+-`2HAUjJYu;1gin80ki?1jGp*m#KlL9b???^W!H_BGOc^d2nvR}P#NvTI_MR>S*ri06-6QxT2Ukcf#JcJCJ=89LnHELhW_bZiys-Kf2#Q*u0oZa;8!D(K@S9~fFejD<gKY1alFb{sM2iNuHIsWLb4N0GP>!AE>7qohB7ll7x9B#M4zN6`FbiAP}H<Qy`1hQyEGL=ny_SuMTCVHU?CNSB8IrPBu4Q}WYB2bRtz$>K!;B&62^AKTS{DGLk=6HJc$tmWrBvHnJDm#r18*<HkT$^$S{}5SDYv$B0d%}pXsC(Fu4<t>$*nLBu&@UQgo3NYf_XnQPDkpjfsgyP4}^ftu)(V-hg+34l%kF7Z@et+4aaUPDgQC$+dXplPtQol!=Yh?!P@=X#@Z&j*K|Yj^tgEPvTZ%=p-b~gEL1WO_QkfBgKSkioZJ7m82*>@(?H~P8(R5sYGRB7Ep9N7CKncKRR}3_!w!NBsRi0$XE%R6!6Hnb^Z#iWY&gOc2M`bQ_zB#|9ATrK_IritQoFr$lAHCY$2uEzv5alXmHS2wlYv$yVgh!8Uay6X&g?+2S<04j17xRJMG+emb<sEKRp?d$Thpe;sAgChS>=*wm;!}eacAuaY?15@|=6y{KZeR%DVR4Bq|b$#P@5W^rp!%iX3c1Dk|YPikxIJCXxF1u#h@9FfuY|Z1_+BbJ6S4Jl9aunpUS--hgZ_>v9aTnugynTU*)r`fm2>*A6?p`Aw_qM&p{x`pr`lM+C!TViFO+Y&1x$W#%S1Dl{ZVheig!J3E_<HZm|WFr$x+1UR~rBk%5}s&-s^fH6&Km4ant0@*j0UnU|VBg$x~2Ll-mP$h(R?rK&vMna-X1Ous2!`taXmzGJt)qcFGCQ)O=nc;*L{w>%5PT&9t-dn-*{eWEpMF9if=Po@6SseH~eC{pxbU*_R^uMh(FeL;}!o%do09NkY)K!F(AcNl5G=vDY9pvA24(imc8iDG!;KNtzLF?@^H*|K;J><|qIabTvy9eQ`u)wg9VZbOUd@UWS!vJnOmJ9$IKokOTL4+Yy8)z6PTL}|cuw)$hV}Djr)U0a@0)e(cAP@-C5H{=jI{j$Z#OL#&xB?T2#l=}z@EMc&BK!;U){+1!Q$&=JQOQ!2A5mI(E(|G7F|rG8qDUw#8i~Z31>;<(EMbZjB$d<$6BToU3qn#g#SaLKif@b`Qk2+*CPY#j4IW0alGup6$N({lqQp!ThXTZd2lW=kq!ZM}6D{ph#f&E>X$gTcsSt)*M1&CG5hBy6(9kX)HX9*My9mIliFVn@!SRtWRv=)}k-%kRLxpo1H7*#h&|nffV2lEr#4b%nDLpxLJRym7IxOR8#1aZ6B_r2ENfbu4)+RWeE(3wMgaczAJb3t!69<e^p{WsJDHMgJNE9V0va54e{dErd%xOK7r^=oTli9>=>!^9;;msa9(&bTeuV?o^9*sCOH@w=u@MXzU{cV^oL#r0=?q%t^2UUf~{9*NUpHE%;9L*?V;Bp;ix!;Z&DYE8_7UsT1o9rNEB({??o3wJ#jYuO#vQ$XO1e&CeG*U8E$=LLveF!niNr*VYXyC}eL`fvsNE4DW#uy`Kvw~s!t-Ec^1xhb$l@Q5bc6jH{n43Yje9^()ZDc|xB1z<c^bSlLxo`mkhRQ|*VWJ}x4<Z+dhO&_9+>y;@`lJFQ9u|D>oy#~KCJ(ic*~Cl7rJ_0BwhXnZs*3sFa;VQeX9!#WD@((9oQ|d3jvM;I2EYI5gRU1Y{C}s-;{D29zR+>2L&%>FwY^WZ7VcL0uUXD<d+pYOuKQcHozv#sr`Aiyuf1`d=a4PSwS(<mJ^wRT&i5^Z`tNy{->Uo7SO0jNIp1zUyjkuLE(F>12INwU-#*8?f48cjW6SqJw;o*QXY1)x)qMJ0RZh41)aOe3L3Rx-X#Kji;Pw92T2?=7?eCqp^;#`%Xmvn-o!`F3-rTTvU-_*Aaor%#S@_NAY<80nzN)Xq@3$3N%I?t9Bg4vCZM&usYOL%H+&svL9XnP{_`d%ivVJlmOVB7%<ir?7VxCLNoWQ6if<plb)C3f;TiF@5gR1?^>sE82I_T~eKWH_xhR&ALNy|LJ(3!zq_X2!A%mYS81`R3z4i_WHf>9G>>GU<CM5siXCvN~CKmema02COMhy?P0FcgW>Fv|0OB!Ndyi4w#~qUHdp6cmF<1_+cwL=uAlVL%8<h#COt_=>y?cLm+s#S<d}Xr9>;hUG~YKHVU#b|DAbj%W#>c-kxWM%LKd<?o&dtEEbsjMYU-=Eu@$oQHngtHw(nK%$EesCEGCXu9q`%T2Re+t9^ctl45wlOC<vA)+hj%NDVHgFuYgOlR-473PH&c6ry)d4=WOLHWXL-jOvVLG=un7$&^GH=tx+5oowi)?{W&u&mo-K3K}i-9x9fYj~Y|E7IW446G->${t`kokl`Ryk0tWrK*>xem+1V9=~1uA@0oSFmpsXSs)(WvfOsJjsJoCzYfr0xh_9@Atm(=n2JJE3_9Lf3I}~ll+H(?yiV7(5aKB2Y1i&;eu#n{j0W#Z-oZ_b^n7(yoFpBw^gUG4XdHaPEIpLCi_Gp)Yz~K181OuK&w4%7mmN0o3gstLTT{7pSQk%kOsyJ@NSR0;#}2t${oQH~?GGmC7u;hLiinq3KZ#Mx!3h(JS#Na^n|f1u%Yo6?Rj_<}?(zoB=*jL>;@h5r6-gDCYtb>p4FywoGm<^b#Y}n6c0#ZN=<2H2t@k%}nyt=hb=^u;4J)?eYbyALL)ErkIpipxs`Iaa&_^VpzF@;XL72cs0+4I%cUPmgG^<)y8|e97DJboUITNKMjG*G*QXW*i@&lsP?Ts#EP?%_6HoAvr3~OeO>pSH<9KZfJydH8GfcKhHp|N<A`%Gsw{wl4?V@K><EAg!QqX^-91|pT0s`i(78pU2%hbesY)TJl6LW9JNWRF<^Qe^B^-+YXGo&rQJt>P_p&SQpjRCY_BGU14nh)9oDmu<8m$&Gx?w1uhS#71&yL>pk`2jt*g;mI|2vO$lt3&?eUy~)|Gf6h+80z}WtF40a9L~+BeUPTjE`?nfGAC({w!Ncm82MS@0UivE?sX3r;$KXhiqq%0h>=B!)PbztHZ$capLMX36=Xs@*LeXR32`UQZE&W-f<DU)D3`s@92oPBs+^8CuC8+ntMurk8%FuX8C3vM|&*H7UWeN3O)lI$;hI@d7@BT5V;}AwRM}pw<1@IPnll^@aef`;t*;2Dfd7ViiW?lu#C`QPY3_;h?x_fs(XOA_yx`#`OvhcV(=~x)N6(RqA)v{y9N%|dcd6I>n5tcR^ltPH-b9ws2xubDF3CXrWV%tK{#qBo4eLmexvD87^V7PGkt+pSgLQw@&6HXVXPle$Ej2d6(WeAFI)7>&4r_6|Zda&qKQ8eQumqy!sKh19BkTfGfn9yc+PR&0!tPU@+v|1sekQtWS-sc8FYsOA~^=(_uIpUPcLwXFC55w^d<_eP17?wcQ>!t?3&^*`|QwGNY0U8RmWCp(Z^)*a(vP{pG63&z}BmDvSOr^?*Ef4?@11#UE(G@MPCYy6hwU#?I+byWQTA$eBLPLxQteGb8*&+aHBa?(a?m-|Ra&u_!<&PCrNedc$LyA&Ds3i?6Pw+C3kOFzU?rs8xVWA;cJ{>vAH34w1O1}o|4O)96nFmB2pstjcTc0AB*i78kK0xmh@#@JhqbKQIKSI>wF)>iyI;$l7)r@fBcZIlFH-~Ooj78XU6YtT>S34MFhzq@-ZQ>`9)WxnxN4beGpE?(GM3ipLobaKtBj5wYG&fT>VThm<HDicVJEibKPWWSdyBHJ6LGtMipq+B=V2%do7~?nB%>nhq7GfiT{w(siD-$i-H(Qz3UEG~`Qs7?H(e@*ewwK2@C4Vl^O{U=V@$kRL{ZPVx%-p-JSEe9D<Fgto9L&t$`&Fgfvh8;qXln44X>6o}Uq&C2p|W*|w!uMVB6oIpxlDn**X-K8T+cb4zH>0?)BQGQbnd@C+`|*iT1nrp_OR}?eLHwdFTdD%K=t~|Vtpfe1sB}NXa5y+DFL-H*?N)lVN80!(wS`o$3)7Zi<hwfN;(uE@mgKS<l!~wM9lui<7iw+p<*jLOQ@fcKqZ%r%+?>BRTAUN_ks$=@7P`p+v0?DaZ8z>b7D`i2pMS~Xl0fcVQ0_q_}3Jyz;%Ty*?G9%daV8b^I`5&RL-B%3IW+vq0hDZ=@nIh(lu-ABB5@D1^iEv(B)1SDTH?4rY{dipC8E)&iS{hVp9Ioa&VP<I#FwmfQsON;1pxOL{j=r^3M}2EGPC8`(Tn`2`?2u$CH*)CQE24t{>*KWg>WhD7`9lQV9F2?Fz3gZ56k(hP@6U7B+}FX;Ba}@LE^Kp`9cz`4eA+j&)WcTvvu0A-_7mI)o;(w~UTtLNdG$t|`sPpusJJh5`<8?33wv!u~YJo@%ejVNllOL_TeG-vGJ3bhsm5SV|}l-xG*^H-imHk5aec_Y<<~uRytvLg=7Mfp<v~QOE4C?+%KHq*>oRX3)WDYUG?I8k&Y!%z~co2QE|81a@Pl4`UQT9W2iO_RDx>lr|^+iv@G^wKwzcQ6zdqNhswdoDnz-?USbWs?)AuacOf*Jn$>gG2H0sAZjF3&Ao}Y>{tvz%Ivwb{|rg^>Da?WH#;4Jz?J3=hCxW#UN)}8n?H2p)L0`W<4t7+oMirjXJEOqbhK`ciH-2xRzYk^%Rwt}w!lq+UoHVFF}`G(@6_xfiv*lTubAa%=cFaY{T(_3MWa%`k}V9pK)0^Sw>Xros9}aexLR}|ap9&TKw%5Ldt`!&`tR;9>H@iQsEmic?tIQ7RWBgIlE=9XZyt#woVff;BFj45dBF@pl_%`>FCQr}fgsWxed7sm13qNpjBa+r4~}~OWv}xq9G|ux0gd+Bj7mGBx#x_@nVEn<>JZh%9%$oi%SkX~A+Y97#$_pi7O)fkcKPiL%5HDtK#8lPs{wlkRuD-v%O+N(QfcWWVrUfnqS$0c^g3YDFLn_Q^&xIF!*bD`O^(4nE%O5ks4k{b!x~sw7XLh_<`9Gau@8+JE0<wGoUC8bq7{W?;f9OE%`45ChwGs&=GFW}zL_{n8or_BI#|P^LCJm>LGTMqXN6_;daBK{f9pep@QWELQ=53)FOF`8K?4KJBMOn~u76@l(wji+)heRIMyZH52@{l|lWxKJe?2Zjl;vFw4Z<09*iOC1T&U}BC$GG<;<~)ax}UbpyD3;;3^;!Km^@b1Jl6TS*MR1MidaGc?O4HazRd*IV@~z`tK{fGUkDb-hI>S+Eq)*@Au<jPbSq8<e=%Jdu(wp2$4E_AMMM+Sa*7qqcuBD}HROihE`NW-KKr-5PiQrYh1C3W9tt1JePJJi35frXOiX^DPKDS_MIJTe=T*-0;b&*r-x&$kqgK#8k~TzlSPX{aRn#|h9NWoC6of0+=AR>b8<#Yvi%>P}xmc-+e|zz;SQFrjqrK7~o(@XWUWlM&dfwsK2~w~AV6%-<iC#}$gLj7q^@#4jn6CwZ2fEUYO1x^r<nk7spuCcS3`5qPwI>&tk&Yi&0n|b^iUCj51vgnA{sFb-AG_av!3i&EXF>2nt(oG0kV9z$%r^~*&_a+B(;?#P4M7@D7HDfvm(};930o@t0Rp6MZp`Q&%U%yz_ECV-4S9_rt%xgM)fG^10{P=9(U^x{tsIDgV5^UMKYKNg4AW;P^u)~#4oyMGp9N|7vX};S{6E&{zMyIR;S(5FwHu)}IpUZh041%fC;dlU0{|4=CEm!-Q<#x{LE>O5LveTF$KLv#oMvd*HcHz8^}O1(nC~jhHw9{uL_5FNTZ-2daxEboMDxj~ql_Q>;zX4<rEUe8iG(FyK#Ktpa0YTFho@q|P`kxC4-g9hChl+#NFhyNf{ebjv{%Onp>=eZ`2w_HI`6ivw@1xI9re|aKxk+AP!iVXbDY@8*Ssu;FWInA9>QRg*=Dy_Eufn9I(b`=EybqvppV9cDP1}Dd7AMCKlDdec@6b;X`Yu30bqUU*C9@ZVp8%GNS;MxPw$zsn8wCwU3<QDvW#uNQj`5AV@XLV(5sv+Y(Xp^T4IfcaAM!T*hP(%Tp8ON$jnuRDI<EqxKeaMJ(;Wi+p%&&T;o$CE?9`{Ro3SCYw64sLnkM5t!^RW=PakPhTPKvJBz#+Y)yHtEz1$)+dblr+R?E1%dl^1!H?e|b1*>V^WhE{nd8D8;!%CA7lyHtS{fi6g)uCR9NNG^EMr<fy_VS8iJT9Ge>Ng`TbI`N-pRFNy$EZ_8`ZuDz2x315a)F&LudwG$|*A>BKcG3k4%|>6H%6PY$&O`1uiX3_-<$g4P<4#3yOY&T!O8wPlFrwQ0-}K`ASIiWrB8Pa}r+{{Jn>{d#3>OB~fCxyHmrt8>>>Vdbqk?s!Ar+WUs32deb(>=0N^=a6u=A`SguH6xz;R)>K?rRcZ3`6X5uC18Lb~DJBrkhAi1+AtB&$`%dt!c+nsGWcruHD0_3U&PTtni>ijm%{y}{EeyNZTL!Xz*um>ZgocMX!OETM2su$4aPX-W)Naj-Em)AK1!p4`G-VO$5ySZ5(3iU$(MVY?Y!Elj9T-v>(m64y#a;!eHd-6x-}kN56FCgOV!1a^iv{)wnEgxRsHN^asSs;J%S#I+6GzJ!DsQVy2IG?=Z7=e#Xbx%*Od8$4C@H~&tmsUU<v}&Qx%JW;q&8Jl-R(~Itn!hvamp?p1YE<D`!-$3=e`2xgqD<NFp-brM1e3a?N{xgX@`Y_6lM^HJHC<!3&YL-*s;>rk9%?M<$%q(>-JYwq<Vnt@WHOH{+h>4cx>zk!o4`TT{T-3Lv%f-cV+zMfkWYF>ghslY|3^fKJ?^%izWptkmjG+shD)3=H24h>Jdn@d$Al#UYQUnPT~A67~rFjP<m51H7qMRqZZYJX@uIspL_v=M07)sxeo0Ws+xSuXTV#InDRHV!zRCtaZ($aVUc&c1VkmQ*Xr)>)@mZ<SiPOX&e63dPa}!lEDWg)@3)z-Yswi`0OGslWK?hym#5%j+UiXcvu?Njnb%2k88or|$c)4AKL{%0WYPnJnW+J<9LdcB1X)A$L)8A($HZVXW5*dq3p<`?5YDdMXw_oGK0*s@VA=X(`>bLSVS@>1q5*P#$x=@wE(_jb%*Gj_q>3^epb-l)qqa%?v&+Mf74fM(ZzKC;AZ!ijHK7CzrtMy+7rsm;LXnt$!CikP(XMEXypLO|knbFldBg%Q+zF?V*_=H~=NEA-GC{<#+%Tvx$O<bAV!{CrpuV%qF%Fbl7Y+k1IVw{HmVP}9A_U#q)$l61hPMJk4V>5NvT)<TVX$*g_;LWd)id(H4VvdxVKW?8UifW|aU4Hg(*&7g0GxI~GFuTk&7XR&=}ZMoZ7hVeFO1<)nqvU(rIdKgpnofNNNIV)nB)K6nQV*FzEYX-?+pf*t3$Gv<VPD9<~`U=iDcmv=9-CU^4(A=%k6<<Q9*ndQm9ZKYB^bGq<hlK&vsdnbUAH{kEw{#)Z>4^Lu}up0GV;g5XC0Q)*|Tfq8vTUqZ$FV{FY7e<KzlT@QGgLf}wTrjsfzO$E-zYId`#SjuFT3vYH-nP29LZRSgu^Y9F&?hL_71>E<lz;l|;(e&KTsmYiv~=m&f4pj85KL^F?BrY#PZ+-itV6zC9fn-KQ^x07w(Mhp0t<p1WhwkvY98dj1lax%NrMQd$>2ndThs(Na`c8R&ln`Nwy*GC#{A^&~@fqdLf%2AcOSi(=*sNa(hlMgGs7BHHU#=pX`ycPq&ftaP)ne<F$F4_QwOzP2~sG0?I)h`4h^_AC&is_Ubv?c#S@;rDAu{?>>Woi?U2Sz?h*FDTBz?(b3i)X~h;NP(1*EveULtZJfQWptQ$r#n#!q6tpUQfG|oRAM5B0lmu&w^G7@mACWQRuJH_YcXFa%Zja2dxSA9I!fve_%p$=%?X+;>@2van<9`ppRu1W-8{n6<9iE9V)}|Ja`-ho=nktSKkxl?X|*w^}&%Ow*Ek>7q|3j`H6UgPt43}UxT8NZ!9X~iw=;|D3?+@ke2^3;POgr3$TLX<WWx-p*EuaLx0F26}Q|m6?8VABwY~s1z5*LbZ39SCxLCl`C$lviospyZXl20<h?y^BY=2?Z60w>(^BW!@&_i}A!*Wb&Rn379mkhJ@b1bIP4@SZFNbW{WI1rrO<zfzUO8!_7v3QQWgP`f>gn>zLfIll500ztc#>-~1u%3e$F!7whM|yG3A8Ou0+4mv&pVoiOA>J>zQm0{6xM+4>|v&Bs`z*@9Y=B`Tuh2gw2lnSe;`BFy|*mg3|yif^dQx0Gf43;#(?OeZtyR&7N_|mSIeY3l{`DPap+%xeAgyz*gr}kP(7B6l@b>nI54^9rCz(k({mT`UU#fg_Fzh6$9eKzNqT_!b4%!*u~*?$jGGHb<{F>ShFJ_KxgxF}BBV~tM_+4AeRoWe4AU2HGd*j6gV_|fgEeY(unG)lLb=*b!3CO$+aF`$-m4YwKr*3eVgc=8LKJ~9Fa$&VSr(ICbctF5@}vB%Ul2?=M4=g8T#UY2=|x0>1#0JUrinHlO@xJUC|&bS_z#h}cZ##;cc33gbZFRg^aB*YU)pnx)Hi8-Ex?(CSg~x<=WC?jUh#WEI51yCh<_Y9sNi@cbvL%ZnlL>eaBIjW2%d8e>zN%zQvm6LH6qlD+t7GQm;%-`F!APlZ!|a!UKL6yty#iaTmn+L;qOD<AMVhyWzdxd8>mg6&f{Hb=b{=PD1W*W1FV3GjEPR`If!#sR_h$O_|x&_M$#UemhXmR?WU}=Pmq=;bX-Bn^?=EFW3K5vMc+#I=B62a8}ZxbElv}C1@C<G5Qeq+OaI){j~^a{Vc50fVmyy{^1z%Xa_2m=QyIl-<=)|R1op1kwjJk{BZ~hM7CsLjc=oiy>A|oT@kj8|OyYXZ<OXv|FzZKH^;FCsJxt#oW+Y~KABtf`HEB;{+k?m1%_$Md4)oWR$wjsJD16f;X_a5*xB&AQ^Q2n&u<lZ9NVyzwV!wgSYq@`E$+;5sa(h%<36<jUV6|3v8aKy63?oJGliPHcSpAcwrt|@C!TX!D6j1?v*IZXA_fOP|FylxNM*2Y(2#0*7(uUFuCT`^tQ`49Rx?~(@<qThFrZs2Fg7x@1_!y{)c!Z?yPh?>SH<rySYTCl4#;@S}t0haN?uW^KaoqR=n1dDAkKvT6e;>zQ3_+Z3qJ1Hq`F|q|7n%0Zy@$7%y(tkGGsATL#BUHD26$=-tF)N5XN3MUVEwH!0whSP*fZX$LNgDbY@sQom<h#^=n{-N<qi04TBVA@h($5U7y}#gAl$g*n=46B@BEez{!|MgXf|D;TNtfgEP$A9&|+lLx=5O7_3Bbr+(om2!2>etRLcwlT#*c?|7j38`fMpsHP8p!CuY?1VEVEDU<2Mvv^U22G5qDBR<%48ZclY!Y5~et4KcNbHBf4G0vQD$v0Op3m)OYY+kc_@My~;mL92T_vyX|jy(?&1QEV}^S6rE)t%;dzT+Z18@!`SNEa<24AhUVy5@rSg7pUsABEuY!3K9Y9+ufK1p|#9fS^LqP9<R*`e-O14eGh5101+X9rPPpR0XaYd(&<|Niv)M17HrXfXZKMAL)6@o3Vtu@%4J)@l-DgiwKJ7LbfZ*7SOP8H<ao58rpsqk)!CjBQAX{Ud^ohdl7>tTVXY3EI|RNrUhn)PyQ0O=>eh;9)I6)+rZtbOBD$Ko_XtwR=VrWDfR`O?#;!Do`yopJ=URyePFCFeuR+nLDrEr{o~JxCy0Cq%Z#I%rjU3O<K<=a<AaP1s^LiMBiVnS^p=rHpKZY%%eWXklP2X5a?4@-u?hZ0$$9QT7iwA6>pyI(2DbR714i+qDhMDRG0~RPRmBu2z+YGa9B7<v6cMD4E7R4JdK)R&?FawQibF&q0FkmF*KG|Eq@tF2OnMIYKCv^l;<E!E6H-9OTr`7+&_~vEIoIGOo<f?kTxx_pgf8GI^<j>8Zzeh;(Mv<5rtW5hBVM=75D1UBOhC60RW5RivvjHMFB0KerufX((-lvqLR~@x}@-u1Gy!^cm96rpvmR&y0ScMeKh!UUq-C+XEvs+)oEgs8mQ!l&$2vFC4Vkg)S^*FJjSy#=&4jFATuxDuFD4nx6Zdo9jn~K=#Wv7ffaa$3~2Vb74zIY#j^V6|5G@%ZKEV9&**`__GN4x&p{aLMK+6U?jQNz`p?$`T*0twV$b-}-$K)W^43+9`>{D3g7q1OG90YipZ08tW;tUAbin%yNnsFYYR{|}i#P^wmXT$%$$H%mY#Dy37Fm<McHq>8BoS@68(9hf<4C4D&qKOAbH5GAPXU_oezmtZ9#d6daNRuKoh<LqzLMkdNsUmU(rn~@MRDL+QonBdPnW%|r0*Ae*Q>}{+(K#s+5iEWa0MPz+d2Z{X|`H;Rg#4FKi6S*@lKIe*EJHn~^18z?LCk!ikKLkv6k*%bndl)Y40-!cF{G}9$tde}__!tQub9e=%$$y#9wxP#s<dLAd&;hV>^iE`+Up1hf74oBiIZ^d@V(X8tS4Rx+V<P@Vj{bR#?Y*fuw?Q{w#DsPvKcMi>*WVXs29W<y&HCwl@IzT2g$M`Pp%p`JH&8;|RLw}_J*{d1R0tx?P{fmQn8-&ITjVy2M>-1bb!ZDTFoj{o^J9+QOPUVDzJvg>=rQhk80MC;p_oRF^yS=^kW9ji<3Gu``qfI(4`1%Y^v;sq<$rI?5$?i`U|b}jDje^2c@I!gjaq+XRp#D~M&ci^`LhjsFZ9z~{`~agV*I9;`MDW&KP@I_hsiTtj|TDNMH~FW0*$a<r!oFq?$@6QD79-|FaN4Jq52P%JvGG}ocznUs(if)!=V01u{z9L;p%^YjSXoARlkFJlvNisfSGH)>39h6lPc7--?j1$Ntq5|qcP#F>HsR&=^ZlS0#|O?R;YZ7o8&&7y-i>B>aU@;l)}5GXPmL&@?w+zFIE!^yb=~iC-$07Iz8$X(DH~WGDiNma;RkMsfaJ^oM-;SoKUN>dP{7D8ALv{zS4g@941Gr=^_Hs12F4||5@)+LWHVmg^=*~$HOhej@5cu>;wL5FOPd887y1jbMeurD$y4*^Zhk(V%HL`{fc2v3a<J*+KsJHQLT%bS9+mUZ^AMYEqS)#NLJ{uK2Sb#HKyK^{G`w$v@Ex!jI<<cCgubIUr9jAS}7G^<8x)n$Jy5wV?>%;S{F7fFtrZF=Uom^*4b%0V#BWU2Ci0YPRfkDi3=Ty<-Mj;8jt1@kJNGx{AAgmWIcY0V~<^dM+=R^;Wg(!;PIC5(p-rt$t5@5A<C(*WHcMV9Yc!jZ^U3i>N(&9-RhU*tl`8JH#iS^YK5(E$DqX+aT2KC0<;sdpmI|WV2BZ$T%`Em6RJ5b^OIbKObA>{;U+6fTKoGEu`x!ZUM&*oAVLnbJq87KF2+&B7RA=ZK$aOw4g4{tbhK+9y{_Oa(hYbTy|w-bV1~b_dL5Nqsb%l%To3V1$sm!>MB4LHR7AN)^hVW$iYc3?mLGY#EFJuffz9>~C<rS*dgM^sORQ4J5YOPcX*p33huX%bU=ij7Ikju84t$>*IMr*~M{y7V?h{?@&SIl1p&3_xr~sEr`CK8A{OIu}7T+rh<~k8&a8h!Jyz7R`;$+vy5G%8K*w8Z!fk_7mSb@bbLt)GLG;Qi%<#XTEva^NI(zXkPu82^NJtI;umqcwIw*ijcUUP?g1`tDmuJO84fctdxy_ZgPWKmZ9gF~9<mEDJ^6grjas13ky|8J&LT2OH)iMilNsAJ?Fp?{BRF{_r8T-xG7m{TNo9FPFgA^(>8C#xYOrXXjdI({RK=uh<EKj9vx@kc+bG|^MelmfJ7U{)sN{vM>9G2}HLnid^e3<q&Zl2$NNxxNd0wdmS5)0Uxk4}{ufgP3dM-G@w0?s2VojY=J5Sj@l%RY^|t{>s1Nw1r>QP@6N*57Nb~e-a=)`f$+T)oQy+t<OBH25xa8n!?-auj_mW(Oumy$vB&q1km)78Cy-@nir<GwAlDO+3rWOHR&${iKXsRZg{WTj@NZOk@L4T3J(Qs69GHvL7WtV4L*fBoi*9yo*b3%g+HrRd3Bj3U~N@kO(+=2nXy=o>W(95XRL^JOSejbUy(uLR^Rv<u2Y7L^J!t5;*Pz`oNlZcGuWjt#sGcSAJ_Vw%_)7aNn{@UJ(<9Ux02-ZVr8ry<ALZ^g#o8Nvu#S48J${wbJXp7k+C}A&V;KdB$MER;`^82fx^f#Ek#rN$P&iR=kqzV_hXvvIy{}>I=-ScBl8hjI?X6&)i`4Sy(?!pVL*G~Ku6d#V|FG4Rv8k0pU+)<no(KS8sB6`bxjis?#=lbH3r*2nUG%})x&TNXu!}sFyz6pQq$31{bqVu4gRu<iCK<+G5>M^&uAzY$I02fvit;@yM8qYPoFJbC`08&a$-bH<+U6QRgCadICe&)i$FDJ7*H=7^CSyYkIcp7S=JKGES{lgS#)!`rVDpkaWgm#BvAg}$wfVd=Q;#yoJEqaRr;aqZ}l=%0*HtL!xZ{WWG=JV^zt%X=;lC1v}}_t>gnu>6#}(0ydfCn*P>2Q7H=9<!hbepfOPBj-FR{DDvKMbIOS&dxl{`N5_RUdhTW>eoN+~a)f+~dV->&tG+H4XL`XL$v)~Y?;c>uAk22Y5%R<3c$t>EK-zp$|!EKB*D($bfX2Uplk-&U5qVVO`p}KGg)gOo<>|K9BHWM!oNq-KvlK|i2<6<{{46YkNP06KaT`LPW8M)9gOQbuzoQuaZCVZZbXDbCdEIdgWpCB-~XiIN$QB5nS!a>0E<`wcQ_oM$Q@53^xTs$nD#3F;X27qwd^|4UyR@fpgC9kg$((eil<O}?6Gdz*i-6AE9QN^ef$eo;ELG4Tc;sn|)Nc{P*riTI41BF+BGfPW-f@e`MP^d8nQmQQx8mZ@MXo>zT1qE=8NDlhb6@JVx*F7DhKeiN?Y9Rh}a?~=DwR3|@nQ-6(Sw}w|Zx<WS>$vTF>fLOP^@{x`2(h1%;?t)p<)*rnEr(5OU|)Nbo4DC<>kvlAndqFngNmj654Hp9yr=*+Gmn_ZnTQ{ce@?qgc-m-!!l&?|>FNI=6X6DXXriM-A}Hqj?n-HmRQ1ocQLx9Is^qUR>SH?i$4_{0Ew&0#gn7rmhWRy6UvF*_>HnU0rHrXki0WJ`iSSH{w2gjnl_d?A3A|<z^{;bY>x4`MI&(VvIpYzGZ|8E-{vF%~HLV(}xZ0VK+oqC>fL$#m*fQ~lv*?>2spgN#s3>PIf%b3o7;;XBG{9kn^BbG~%~im>aU_j0!;@?H8W<B)gl!~jIp^(YkF6W}alGX;x{@Reg`c3H2Z7gn+ByAC!HaWUi&N}#qzN=h;$3?*lb*-~)=umk2V*39)wH|L3P7THxC#kB0Y*!W#7t;30sjtcdO#p^AYr*ECloH`PtvB&kkmJGu^}2g!Y+*N%I(>|ke=x5WCKTyC7U_<0U=AeTYyh5iWu16&Pm|Ut!r<-rm;23Hh#d;jb%QZ`nK9v-(R3=l;|x*t_@7wNI@ooMT>wKli4GI2NC)w1nTREuCH&M96Dm6MXB975;sdTPH~C5WE0n3y4Zu8ZXV`ef8YY$S^P>AklqGujH8~FbE$KBhNqa_ouzjvg8uI!#k$lrl0z-MbS%xI`A30sIW6fwi1+>5tzsdX1YmAUNp%sI=fENI#oy&{qTAoF_k0RTCv*8jmBBUiaw5U6W7Oqkzt&yWKB5_@r4?Kq3a6CI9b%hyfR#09UFlM*r+z$y>{#dbl^z2SmaWdRLYf982JX$Z>$F~|Ff06dmD!B_jJJWif-=g+nHz_yJC@ypOzr4H!(Hd-i*dqt7MJHk?dYZ~w)^WDyYOOz*1@Fhac90)kGZS76FRK}Rfmm$vt7IEXUfvf<Yo2h=XKpJln+h^+fa^YJEgyt;3!gjT0X5kZWt*0hmHp9LKWS^_+<uUQP6%@w~4kbO6cUIlWvvcfu9-V@U~8bY}OFxU*BGpB1Xf<>IFc6ZMhO*!9Tu<XeS01{-qIH#CtS`DW|`BCl<&O6dIl%x4O!pRsJG79OzNNZhUvC_J`wo+c52)<+yxtGAsQw_(FnnJa!Kujp}$R=*+b8Xu7h>s|_RncX?E@A$MvvTet86**adzftO)u`J&NMUnRrTA?VbWU!<>^6&eP=3&zq>er|}m=uo16RX1G8)01t7k6d&O45vzof5ia?H2pTT5J05=64oW~PW698v<?%)`3!nBAp`V4N1s-MTAd=fl$N4Xuc>Fy%6op9<ECT@l)=^!JP_V`>0>*fTS6_g*Jp~b{T>$TN@)3*e_c)wE(0Nk`gqU;5Wd2aQ#2u64TAkD)r^+d6Z_&mHe#fxPjv9@a{=jZWgyzaDLDdCD23<`taeN3JZPt<3>|>3VpSC$G7XThyMZ&SuDRkKVik==7n1#1q<Kfr%ErC)&tc3Mo)whvbF27Bdb}{K0K5-3g;`x=&dQU6OknEjwS3l_Aa64Zvgo&cHi1M>*gEh)nU1y8uXzx)vjGAyR@Y|A(3i>PgL?amp%S)BOl{Xdr<XS^J{An3^Wvk5*hS{@Tvajs&W)7yu|yUbZBU^O(Xy;9sJb}s!CqE>Uc9X=I$)5@6IZkaQ(eraJyV^eyt1ioqx0cp!|XJ?FV`G<tZ<m5Kw4VmQxgECd(~DTly}(Wpd4pM&^wuvA=XyG&(>oSN<!&tcaav2v7rp7iHGfvV^|0bDSlYDaHW1kMEpBJ!VEpEt+11j8VriGUOyr2w33Cz5i~6Z>%ILfaOB+)?NnC6M+N+oQiVji8|DFfDhnP~ER$rJnBx)*ZQ9zyV%yOz7Qsrq)E%IjPSmGot5t}y4_w_%81|v7BO&_O=?xO7c|%o!T7|yVz*mADvZZU<BEuc-$<=EutS7Te<LNu`tcY8`N}KFp4r&1S7IwVZ@08R-q^-rB()+44YZ;zlF$S&I$D@r<Rsb|hx|79?Z$9Cb`pFR2eC_sJMq$k~i<pRaroS!ujN6V~=1PZi7zajMVy3g8^Zvf4gJXI;HO9j>+GhqmTtXIoP@>(VrvM}qoc0>}5W$53fFnd;Bb($hFuvg#V{uGRaW>d7D_ooeK8M))F+}_t;y-7JC)`4yw(1}0l_)p=6E*@c4b+LHqlXzV9tybf_xC>RPmTo_a?R^c)aK0NAk{wtbmll*mm@C;C+903u1_uc#T@)MLqy~%Ut^)(X+cp-fBNa6sZ~R$tBBie#uXZq$>6m^i>V*vMC0mJw&hZ4nViq1idwJD&Se|9{|tGrBqfokbb^zdhXki@3lvIpTshh5ty*~A!lT3$g^la#qLm(=zmwZka4rzas=xE<BxL9RXYnFBPoXu%*PKv4AP@ySUQZ1wyKub|qUs>hN}-28u-%Q<A~2;<y(B%l=H7dT{<EZ9=oTps_iJZPl{~(f2+eQR4zJ-@Jcfpe+TTSk{BavN-{ogZIwOct40#+Q=CR==28Zy1pP5L|d@B!06~>5y;}sUBo-zH*84q<TyjwygwQaV49eISk(zlil1t80qL<J8|8{?9i8}B?j0k_mslHuv9)O=httP4a^d2VF)5g_=WQ<tk%m-)3L2w?hH26?oK=(_leZ{E<ueetk}%`A_tPqeb537|%poraL;ZJ+oh)7Ya*_n>QQ&ySUNDQ+g#w+f7Yhl9em^%<i*Nm}8LilXx0Aar_O9<&aw`h5GB*VJzqO8pEYjsgcQE|g-(K#?MuFEDV$24C={=TI^l_ct0ua^pXC!JI*eyKK6cg)n~st@g|v=}bK>b913E+pftpm@JRuGODWov3thd&{7IMH_o7$5+i?`R&(>l8l+riR#$r}4V@fCamqE}ThtJPUSBp4jXr0w3a~quEETLanQs%e5rZsk>4#F|`Ca|!Z;kNAxT}*}!z@IbD}igHyi21vfVWUjINHuxbNP3!i%=#x99t5m5VN2as2Jn**zP3qapj|NHS{Q#n<&rNfMKB@V*dbo8G3HRCa*Opu?NWuP%F?1rzZqdKv2Klw%|Dfz5}o#ojeg3eOoB!hy*-o-5WKGvEW7@nK$%f1T&e!0@wp6v%TBQM)ko0-f%BLGAR1_wfb_A5g7q=0fsO&3^##+-?>2L0`3BHC%Tlo>fLgNUCPP}B_N!w=|warZXP5~`rRbrOUEb|`MNOSSplb*u8sj%TAon!mvdtSu(^xdGPJ(%C0fFv->_*iI;oa;#kQ%3_*yl<g+WhGDim0=)F7Yg8V^I}RCwegp*_V7x=9f;X$B-kM+oEZbxq5w#fDqo>08AWPSHJaV_QX+t=a}ki&!rQ6}r&JFyhoi&oSnGT0+-aR^pP%QlOx4p<=qlPn0U+J;6%17jjs^V*BfuugI@7vU&+J<apzHq|2mE;AjB&>_CPCi_>X>5d9Uk9ECNi=DT%p^BjOebssTxeM`wJ(~@Jx<g+(*1HFu><$KFRD5u8cgpV_2?I;%-+!3}32!xy80IVY;QwfKtv}b}SfePk<_L1m6Eh#bejXeg9><4D%Alx``NJ9Vx&K*r-l&t@fG#gsEfGe?lS>b-44V%ITk?gyrXE88dW11OLU>q{+;nPOY5>91xoN}BlY#Ex921C5=%2l<f8w*F6QSYfU5O#ig>ce{{S%s$?MKaH13-ctBT?y}tg_gOVR#bFl&+5PFOv&z`gvc;zcsNn0*J`#2?2;)5S!{khNvkukEczsP$O3ZIN|@-efP$|&L#ijr5gm#QGDNX<Aj%$Di5NDnQP7Sory{KK68wRwd@iF>X@7E?m`5ku_r<u)8Fd+<f_5q|lfO*frUEjOt7zT)4vm)CfAyTsXBSLPh(IGHc*l~FvFgI;ka~y-?TaLwOs)9hxd*4$F545^L<yu2wZ*#xc9>09co+$-*5RWVr!CLxF=}F__&>7B-0%(T=9D~{{@bK(_yOy~@&N-*d?zcrc<hdJQDN^!E+l^`3SN_!5>D=Az{SKQt)ZD2vxW5#Rn~A*geFKqd0r6Bllp-ol>R2Rr~4*V`b^e%qbAyz^yg5j@I7=IN=`(Patod1OpmPR-nQI{3)+e?_~*Y!GeJcxJa7kLhtej;7{Sp9GyrDw8bw9CLwpL6s`tdK^$RcTJL~XpN*jVGT7x`hj_0_toa8E?U0@eUIL+td;LvEpd$l*gSngB2g%xNakN&T4aboyOA7BpIgu!OSJrloAka6Qiqv>RDv-P$!+$ZzwUh1|QYEato7*P0>wcu=o=W02)B6|CTIQ}cg3^ma>g#%0?A(5o}cZz;67+M@nZnDt3fmYF!&j^?Cr@F)Ft73I-4qeenH>p;^&gy2LX1o^E-aE@WAWsRuN|Lh~Ly>s~z)Y{P93NT0F@4$G^sCQ?UxVO1t(OgIq)(Bfd2mo8tF)mo<LR>GjW5y$poSAJ^^+Idj4yc&nl_r$JN!gJeRl2|cQNY%yVL7P5zHY5!8)jEOkK}KxuK;s9=iQ<ur_i_o&2D2Qy3*q(V~4WjpJG<jqZ>eeeVOf6LMAgMNl!MFQ2T9VgWX;_|52VnsOGua|bAQTcg0sD%Ed6WE0L(yod^e7UNw6{k#8zp=SUw&W~#Jh);|oO2R;Io7u(n^umVE#9;hMyrw|{HvoBVyOr$KtR&I}H^;dHm?F*KpX5^$M9X%6Ewoxu9*7ntMIqV3>T(#Ro1W~Q#+GGsW!Ir8&y;s*fDL4UuA4ZQm5p}Ra2h<Ev)E_o+HnHo^i6u3S*faVgpwHCT0J=@oPNei2xsX`nL^|$yrv$X;O_3G?G!?SmERSJ2m!)9x(AeuV<d1YG^JB`%Oo3>`G80>G6F{c22KKQux<#Td4b#8YXCVdNkdeENl!3;f1#}NCw>pAID9vEOap`}o!OuMK$lIaXg4wkY41v4UfN{qe=Yc=_XC(L=c(MJgO71P)L_S-3cd(znBzA)27B_>xMi$@BsGH}i#m-_b*9aw^gPhv#tznkgrH696khD1x&P$0VTgh?#B$*7GwOZaFb(LZ_q?Q4N!~`jdkCAD4r&wPgO4YZlgJI6@o!ZVBr#o1TW9C|hqzJM?}0pmXrby`r@#wJ6)xF{E9G%^F3CY2n9R0dQ@ox0s9O-Jj2X}b-)ehUi1o@XNeJ7mXW5?s090H8-xz|Np}RDG(AD!^33&u7#DO<e?Vq!HlB1p2@z;?v77;5+D=Z3c0~_Mb_Rwr>CS08yTXL7Cxe#S5u#Fy)=x6e$&Wb^jX9b=-W#esHbOkEI4cTk4ZtdNW3lvO@U+2UEfo+Fp(>@ij7)9Lif&!ngVMI!Jngm{ED`Y%^)INXovB4)45GW%?{F<p`XTwS;?)kK9wLgfVEF6Xf^eDONWs)ki&gfocJbQJ`K@Ocm=`ZE}v0^YlhNF+5gbYZbUA{`@P_GhYmC&PXp(*^K__kJZ!}k7YuQ(+xIAn+eLZozG#sc;#Be=ZS*DJr4z~otNL!02DcGtA9=3(&~D|c`k?v@(LIikF*Z0oX2o4_#)8+EH=E)dg%5H_pd8ZhJuCO@f8Yz*wtRn%UYC}}aVE9*0Du>l7+PlA_ljC2eG%nlTBa?8z^jH8TNUf6A`&bW()ez`D`;JBWKrNDN36+mMP)}n5$cC77S#!=g)Z;qkC+Xk9g%Z5$@srcR7U_GD00-NaBG}j71g0cj+G=k#Y>~!3xhh6c1uvKqP&8iye&e=)^f~Pa9V*|4W4bQ#`*;vEMBXW-FO_;rXpVds&IcW-~R6J0dV(LUO>s310oqyo9foKis=DHr6pdak6Ux~tm!pSSBF)Qi+adPe}4+3S-3fv{NY35Rj6;VlS2rr6O59J}w+Gz~=T>z^<vRpA1*C9MaVIs6Xw9IH=>sRFoxQv!*85-(f6qYd3mJ-r5eNqu0cVbOudwOYs#UG0ot6&QJ?ZW{I^H7a<{4;-1?UVOt75Pe-mwI|yQW`%KOhm&4KFmcNhRx=74u>zJWXESNn&PE}Ye+ZEFR^<*OJLDjCm+PEdOlm6XdSM<MgzFuXtE7V8<{#vv8Wz2Yk6LtpY|h2h>r(?%H@y98r7egYqE1R){2(z@^qMoZ3NW5D;xuW3^F-<X(lQ7UTG~A!2D-t0?%3Sm(wmv;w_tiLVXna|Di2cI1<>89CS7|7fO&L-Czyc%Mfw1ys(9jr!U&XtT^BNFpb8LC=;Zx7|4Z)z6U`x1y5uM{kN03gGkgiAScB0nxcH39JSpnf>|_MSZT!eq6rMynJYO1h*W4yJZf%uiJJ+vPzT&hJmB5+C+4x2$5?0n$>^*n=oz8pv?p3YXF!2Z`ugR7rKIf$pmAKC{pZ<TgD~U*UlR~y<#>m_54)s9F|RuzEi^>U{0%nbG`k($)_9R+CJg|4(!f7|_@cDX8~w07xG<IENo?qYW<m&Z=^ozVHlyww8~%oQ@l3ox6=Ahh3xz<dB92!>tI~jG7Iv;Zl0T!z<O0H20`{tyWVlu-*oS5f!!|mjd00+!ToGF<P9iaW+JdX}LxO2w!?ea$K6;%|4w3OjuyBHo#Iqn6BlQ_MOR)E~W?rDZljY}~iCoZr&8DYuL{7kqRuRTc|Au7EmQbxIpUv)(fPChrnG&fjSEyNJ<|enMRp33*Je%35@*2ZD%L)Q%+v-}(Mr*+{4qY3g)Ckk`#)@D14U|!rJj4S+^w!`g5s<rZO|YW!V-W6GpMoiIQ13&z@-Be5X~KJU1fYmmlfh;D*2K?dO0O@>cSIAEnHg1(qeo+e2`hsJ%TtxSg97BH)M$Suc4Edzx>Ph2SV}GI<nr#IibRJiP&PLkgb*L8od6J)prpN?P@=Vqrrg|Tl4m11NPG#15R?c5G|;<IsgB}&8cD;iCr6S&b2-*t%T>|Hr;Bqa#=!DpfnZH3dPr2b=X!<)P3dG=y~AL1X!+D6L#_x9{^EB>N2$~I{S||kJx`jn*<_vjZ6hM1k)J@XqCKuLYO$D_Z(nF9^!;$;zPzqh7m*zClt8Dj>P1Rhdo#M~8{H2jbZwCma6%K1-~Lkvv?M6Q6W~x1#=^~y;J~(j-;*jOmEZU=fPrW^xS6CLA7u$?vh?E-m<7gg<%|<8<{@0mq3py|$l_^v%0~(m6a)OuWFBzIRvf+g^I>+Mnp>MtY|}%GG0?u5wkf_K^PQB?eqCejbigVT+Gt5H9Gm7hr$z?mz3X$6$QDgoiSUV}2#Gw0Cb<c1p&*0DfpGa&Qc&j`1aL<(uWE}d96gQ>i}BtbkHAnT;|uBPoZreq7&SxMZ{-XARz_Y@gHc(mjgDM6r*)&uPZL4~0aRvhpt3ZyXZJLaXmMmNxZ_*}Z376DKQ^C|f6#!)UKeO=PoNiV7jU{B2|OoXR#6}I7~%Czj^+xprm1svHi$T|BvDbOPppyoWWJRVzG9+8!V2G8wu;(=1I2=gvvw9baY;5mI5X{IXdz*h+S+S8wmHM%A74W=J1gvo9f@R0lfpw_Su3&>4s9a+Q3`Q@os7-PJz7Aau6|xq(BRk=<%XiaC9<@@_8Rq2dwjbf)L7lb=f{Jkd5?TcUkR{nOn^MfB8kA!qD5GUT23~X8ZPvb2JKv?juR)0x&$hhj9{i4I{8{jJ$uZ&)@z5-Nj}q^xo*=fB3i~CY{RN&&0fSK4S-SG1WMWWd#^W{@{t@m>n@rrON}3Ovx85mCVz7?*KJ#Ar7g3Q>eWC5R7ec<RW>EyJggQ^M*0MWf%!PO%O^}c##BUB4ZypNeBN+al}4#_^-ePfk~f-+T{*TiG=`wu-c7EtEcW{il?O*3RrfC_9VJ4k`zSo*POBPVtkPp5fqC&6!>dgbq8?%f{jo`>kCfQLI&}Fc0Uo^xF=CEPhh`p<j|a5@M&4z&+!A-LrcpuVNF+!PF-^J}+(HC)C0_^nbbDrNv!aK0>vv!p!Tea|K^NM5wtIKj&8SztTdKn84axHjcZoKJANxeyokYHF{Qxh~tNeiFNFOi~2DMb?h3R0U4xCvWoVuIG%}_YWAhJy^WU|=q5%-7E<7)q{aH$4BbIQy8;lchBMo!}DDG^WPQrv<(pvK$B)cyb-N(1y|&W}Z`E-|hODminwqS-UHz@r9I^IA5r7`cW8x(@J(_gNeU{q@Di!Hq=Xv}rT-rFnFtkh744y}S!tP77JnMWP{2E15Bxl_wuv`9g^?&-*fqK751iecu!|<<gJ1;w%ucYRVEq#p8cMu$mo4+v5F|0#-4ceuwX*HzL*Anr;RWp@OocXR;eYc&MueY+m9K`?(E-{?#*c@|s@?OTBCQv*G(aeT+GJ&rF@}I*f;qKu33L05*O;8^oqIT=KojdwWdMpudeE3N>D6pI)1o-7rr+AS)EWem$Z?UE4#?DEIGppzLk1Fg_G@#)MzwoZHb{Vz!qMryc}J-Nj+ym8MP<kG+F-g0eJjj7Y;!5?w*txh}yR8;0UYBy_bDE61l-Ng|*jW>R0%FK^KK1jJe<qy|3K5<yI3HqZ<PW~Ul!6PwsnhFqeRU4@`e0Dmn0)*rY?rxo>h%=F`%T)Du=#eJadT?wX;dQGhD{4g;QZ&`2A`aL*W4-`=oWgAfE&D;hros#Qz*tQ|i%x~UDq$JC@Reh*48^lj_{7-PlsA(^m*|Dvqj#E^v$|Y5-Zq*fwa$TqAj$xgPV^=_0!)CMZk<#RS;7kHjG7v{8@;uE5A?07?8C!CkTa@$w3CrULB{2g88UL8VwZjteeFDy0-lQnht}mZN!a2ERKm)b(KW-4iF%V`-hcGr;;00h+zcq>jE6BwiW&50NOXu@UMNw03Mw`GBzrxJgvZ4S0-%l4603ha$wCMi{j`LfXKpI{y9{zd?a0U<JL&fwbo4E^(`9teMD2xmrIGDAB!`EAW$x=!E2a8((c=g!fkgS{f53M<D3Iygu&!%RGXJUe@hbAY_i(=XAB=luFqqR4#Y+yEyKGetOqHlhE7!t}NL$Ej|^zIYC^$iVc(DlM$pib2rK#xn>5I{L3hUHlH3S((7_P>~WxRG^72##92KkWYS9FQI~*Izk5WnPP9%u<H+hl!o~%GBpiN~!7zp>$hUNp8M<UQoM1@w7>=R^8-sFAWjygiYUkH-OE`!$naWl)Kd61_%X1KYZn_WIX*L?%B~XeUg!eqe>w1k|PrK1iF3?yPL=Kk`Z7!`b5!9(NfSiQlV||h}lnPD9zi%Bhny2*(O|qOYcn9Q0*r}L<qGRit6kO3R)ELHHksz7hx=pu~q@k-Aqhw;m|7+xZFNr`CH)XFht+f9|Z5*zC0|IjT*q%4A<_3ParF$w6=8%<TbdJ&ptg5C#0pZTo)|@rzaGr7qUc+LCkx{xBzZFQQI%7EtP?<lDpUgn+!bGp^VvJy+Ndgq{ixXgQ9wUP5$l^&ma|xX*vV)X{>A;9<*LfKEIN0N1msCFTASii9q$mGqO8A<KOm6On_9$uB}EQt7oDfY_(A+ZrIy@|5~oZSYpDlcT6y`y7BnkM_WSvya_q!WT||%7ThTy<9afO6fKF-V<i#&qesZ&wNFDB2=UA@K=*$xc}mIyqDd=c?hW;u8KH|0x1vg1d2Bn#raz&AAkMiN+*Y1fYtF`{_;igU&i`rORL8ii<6`9l*csYp{Fy(168nl|IojgXuJ#mbWT6TIvC3+F10)uJPn`Wd@el#hmao=<LRVzf(MPjF^8EHvT3ip^Vn9*#Y$K^ws>0eKia->7t=#E1QlD(5z@xpJXLgL{2m|jgC9qF-m+2gAFovi<SkV7hCVyhENb&?$C8yu@x^Hu-R>o^U8jklF77<;hERsJr9e(rC0*x?Ue-2sxq1b!<60n}GAOhE|Lco(GL`npJup@<t63-GXBz~^PLc@kq7{e{$aIC`QCOly&UzJ{JZ$J~dk~EGCDfxRB%#RHY_r^}_`Ew9pE{gu2#1MyRZb(TJAU<P7joz~2incVB8tAGNnXo76mg=A0(H6$s6<}hG6z5gqxf<QKdz%<A*4!Z(k>J3vk4y+5?!^0)zK4S9l|Been%^L7QnElVAJ&3-Acyz~P$mVB5Q_^Q-NZ*wa_yvIn&B2xyX)CG0<8_V6OoWiT1Xl|57R|(x{GiKui|MYI61v#fF(BcQ@l~twI&<6>9VCO&-z}N(>;+@lmaz_iHVUPiMJcR1v+A5VpcO<F^WMvz=jnn^WZsN4w;vLd^h^PE>{gFL4oAfTvtjtx)L{niEqj7VL$Gwi?@|YoxVFB#C#y)4I-GLB)lnoYuWgxnTvO?m5`KSRnz`IRO*gK90J4tw;8JtMrO{56vQ}&fVhVFI`BC!P;d}r$d;@tt`&iM3=BaLv*QKH;NzSP>`{#85?wfouj*%<9CY!VN4n~wTx?cgLw(P@p&&^gdZMHfL%Ph(1jm{shi%;pmiyi$CEEyZrf^thjrw<)CKyA~(TSEZGSs-hrBpkqfuWADm8KJR0?GHmO_z<CCM}cHZt#F#nShh7vQ=DHAJ5HP9b#XE?zZ00-BvNTMC4lm=CRR2oCY*fr=(@^N|k#SytxQIMN1qjmuLT1zB~CrE035_1-V?mw8A<kRs^J>(4reJWR6xw!UKESKg*Ur2V-)l;_M323(4Q!d!S=9G{$KxrKBw^W-R{&ptrE+-#%6}9Q;BpzO>HoP`O$RQDkc2)v4_c<-8i>Dyk|tL%u(-`53`$f|Gn9l(EtwQC0Mi=;1QOEaeG7H84q`;RdDu8}TT*xg&<%Q3^hvv`vynJRyt-g7~$Bp-!Q8X{-~B4?IB%xf|`!2ec(KD<OsR<fi8hKXc2;OHKaX4^Kkxc|-9-cR&}PlZ&wacGbfX{~=n4oZS5jzayA#SQOS`s)YH0ha_WOy^4A;A$+<pTU|EM0uuXri~8DdpN<=FK|<OjzTgFQoA@YblHR=w=KabaCz^|<d$J88DkmYWUi->v-W%I6N|~bmjKEfEh%gd&;3ju&kH#LC{p4o_WNf|+-HQc@+kEVr%w_?UkdDd}i?ko`$=A-h%yC|o`7G`wW@U>U7vpOYLh3MshpIwQ;xqYbgbxH%pg`5|h)K^0Ha}FEBbO8hnZX{tptJZ1!zk4z2{EUfiHpJv;<WJ#mTIs|`&kf7U{wSRb`8j;33P}w>_bxEG)YC#@SXiRbeZi~Wh5B#_o)9iET^7O1<hIeX*2RJt<j6K?tBUOWBk<CU-!m3e|)1f6ZqVlD~gajtMvw5*i12mK;jS+%-TmKAhpQ$QoY+nr2ZHjg$He$X94eQQwphmF$dv*C+7!-j3+;h{<pVcmM+lbxnNy3DDtnRMPV$?2K&JP(lpiFqlU4uE6#r<gUvlWQ1I)ZpqD;<&V-09`V>2ubr0FWJRSr$B-t%8cCe$Mt{r4I$885$zsNkunsrfibn@0$fQ<mTH~r)Lz@wqf3=ty-qk|BH(FGW7fbc?tJz*nXC`>I*@`dvOm=PCzp;T3J1^7axC-H^Zx^^0VAF+-hkY4w+L<1IJH<x;!FRV6ZZ=p<O^(X=h)>-ZP^^pb)Lwflah9hAon2_HB_#%5vI^16vI;{<PiC8ZTt>=Z|N%zkSkCi07@QV03Q5c#r1|LoSdzS47z7+|l1$Ht!dtqNSVn&$XXgMU6zClDymzP)~sq}Jr6oM<tkARymY_R}e*tU^)wM56$8O2&A8o<z6S`o!k>dnK54L>25;TC%Uh{hp>F!2{kV0*hjrZ;Dz45@bax&8fx&OB_^AOtz3Tz4(QKXzcNlxdr<T!se_=f@hTa%R!z;9VmL(|buoPli`D>L;U0j>52wFN08*o;Rav;40e0P3lrTT1&IIS2kq`8XC+5%@d537YK%_TU_7PRwkgh{0;t-+$=1?V>|U6lUq>L+l5LJ^i~KA6W=H-T$)Q8^HGDS%3+xf$ulNJfkfx4BM%9nv4G8Viu><hnRKtK>_Iq5;v>zpy;5&Mn0Jrup49PvNS!$hONygFlrXG3_GJ~zK~S7(0pDJaRE&!&yl^fTzuwY-k{_6L5vLGq$Y$X2osck}Nq49^Es{Up64Yp73lgYD_mk@3@FNC8M69eQ3JobujOy`}H13OTL_Uo(LK{$`!EPI)lQgn=4KQAuESVN{5??{I_C2Rph9%VuTdA(iw|F=a`m{WR^mz_Mk`V2|tozOj&L-=m1br*Paila%hh=Qo-*q*hB4_&&9~hcteZ*H}sRds3=cL4?yQCyZkFoXTXaKd(6fD<<)$ke*F00}7@<|x9vH(<}BnY|q4U+TXc_Ks;S#DfnKq3570JS>R$f!<jZ#>)@Dt@iVpJ$vfqlMykyKG5$)CB|D4E4cnINj&dqPr{U)M7%F7DzbeNhT%f&5DqKV<srV6iyW7$-J8Th<SjylrZ6E#mgpK`+m|!xmh#nB1>gbzm1vcxA2DgF(lY&$2m8?AS+0&3U-5{amO`v+dUSySFlK^H2?KMC?O@j(4&KEshH0==r^%=>^2I2e?+lQ)HPWs;~so8+V0l@DYX5K*jjOSK?gZqIJCS8>_R(s%wtZ?T6Fw2(KN*lz9z2|y$WiD_(>%Meb=-J&lbhOI-|8Tgqp0udw~z*1$_HF2+_ugImWez>-w-&?<xhg)hrfZ9oo0SRyD<II8~cqCy;AMc($#uD&<K+Ka@H`F;)kY#g*0xG3uDAeF~AZend!*z%E`5k~L9Dn6=7aCzi|A3*9fTK~x4ObML~3+bcyH-1nqpdRTv7!E7s8)CYMFFq4o@80Y_-Xz|t1oRtNQ4~jRDOpIp#&CuvI4tb)7Q@99h{@QhAn;L!c_oHN=6wc<jUY#}+4lH3NLnbY4qW_LaPv_i-kkUXBp~go4XOT?z8Y%fa{LUeh!WrPjb8?#G@C!|jaFGc-d!bEE$1jv;o&1++Cu`Z%m|?X4t|3wil5OT^n39cqVdIW<?ihfMV?k$r^c#fDXwpMR>qz1L?f)}NJK%~czv^C29!kRh+HdHlU;+?Udh#+kf<?=lq8i}Z3eAmu`%(n6m3K9JN2d}{y;6(Mh}55G0=nNT2SCmJNj5aq|J0?$hUO8}6=rATl^-f%3I7B2(w6%P-xdc%*nl{5851~=f~vlh_m&TK9Z&9Ph5g}MVXYkGs(UK<<n<q(At0i3FR;?uH)}4SUgYz3g*aI%50CAQ;3*7yc-vW9N3rD0+*~#}{REyBA_RcHfe(gg%L2i!O=UEe#2)er>rf`PcQVOSO%#Oq6{8m29UUqjmA38q>4opzzBJ$OZVS4(!l_qc0IpmBkk~&PN6JEkDU0B0K+$TpxQQZXq-0eiEHV@{4n-#Ks=$l>%3-jTITJ$Gr@y5N7Dm-MF~9{uCZnuC_^<?to7p6Qlu|m4%fzG^(+8uJ8lY?th>#9o?GGW%naFY^?#i<*m8f}*$Gk#E11@VX2hrrZF3+Vw-f=91%D^cd(-)+8{t9q8xzmg(LKwHS(kjg0QK}ybj$KzQ)TCIno20?CK3ih5s&kc7)|2*zi3p5c>n5#&7~^g^vb?FS++aZPtlQyfPYGHb5xWpCSKfBiJV1hscj1CiXj>C<4ecDP+s2MSY>BX9O`?n`^cVpGo2_V$KI*Mxc4FS^uYewq4d=mbx?KMNs|-obpK_H{v{02zapa)^2PX+DoTT~Jy_@#(FfqR=H;y2y+FJPpl5DLUQx>TF-mbN{LRkxqk)du@PE7OQkX8uTkg*H#PdbI(g@@tXC1)e+H~E#6Nu4v&@NxfsoNY~my}rq1ipAe{k_<&=?2WC#M!Fpgn+^xjl}kU>`f|fC0zRx1%|CH{gjPUXgn0{LImZ>0(=3px&eRyIw>3&J;mghUF=`t2r)XNG$ppXRh2O(5Xy*P1R@oll7tuPHi2EUgTCwyyrq*<`3|gyA$jmAHQvL-b_LkMN+nP~kV;YUhZTUIGH;;)YVo-R34L(C4Dgdc)J6;7qS|;kfyc};q_u%7tRMj_Li6dXlns5dvST)YcLSQry#hdUTNb-rv`0rKBD!g~`rZe=$E6Yb5l0jZS-_1ZBMJWpflj};@FguKxl9qZnqAHrkAtpt+`t&W_FudO}jqOo@sS<M<TnwIiavudiYX~IF3kZIy+_<=NDaWA5)PassY8}rMn((#r+a^|@B=0dvb{p#E)AA9-inj0=>MU0Zry3wH<1nMzrv3fPR+$^jl4;7TvsLQ}Atx)m+N|Rz<CLB&AksqsZ~_H?#*;KI$q;A*p@->8^`QR2rld;1&s0F8w*xCrywYiKG}K0ee1O{UGrkBC<5H&;=mvYo;*No!&|!$laa~eT8f27GmK?#90dGJ6%cL3qMq3cjO%*30h(y$-tfn~1cz~7o;dSi4Q&xi`9UbI#ZpRi@z9bHNfssJ`=Fi8-o(S&l*~{zx)zmM&d?{A4%+4Af{saxHK<0=cG(hgS+|dY1`13~hc+gL(hZVi!U}-(Du$lE2Kg%UXx#;;v<2mP1GcC^JyCEx6Wf%WKwlH@0cSrij8qVp+`yEqmY`{>~Xau@zgh4T-V??uPB)|7N@ToNLa2I%Pmrm%k=dlM`oB9jL@yC}L9v$t5p@@pvzf%GgZ)}odLR}k}fU=N?F85B01iOHVwD+%8R#Wl|2zC|PY&`X|#&z=fY1XUw_aDRiSZ2SwTWmE`T||`yl*T%=C|%xFctjwSh%%AURb@pKp4f2~Am!%pn<k%$70pV#{^)l^+wru;Juol*13F{zp5~1YT3WC~EkQ=PJc?%?<;1dKo+Qe>Qb3f^_G5j#a5vMB7sLOeT(v1|W|5Ww)F)ic0Dr}RZmf&|L3O_l17uRI8nqv)(uh&F9Cg0XK~w`Ch%%)V#>2YZSS3;CGCIl+nQ*3ZqYAB#ET_ZwSLzN~+_=!Hv6LB4^uP7X$$m)40nYiQ8n{WEQHT>CXF7FGoj+K<3YGwxBlo^VLFbBHVNwF1v<kJ~p%ekQ*O*y%hx>I{J8+{t<Ip*5F)mgYaY3wo!`cy~8n%<=Fq1<0+|pR<UYmfgcZQm|ikZ^+9<+mt@qvS7vsbG)E)@G)wI+i=nqkY_cEBlw&|9Zgi(u8-b}QpmPtZr2(|9DBT{KH6qPh)2(<}86S<_g2s832_0$!G;Kdk<^m5|%+l(DxsQ28D)QTY3vxr!N;#`JXA!v^+tX+|%a<Oc$ds{E0m(#Y9>n#9BG;Q{S6SN39U1ymhQ#ZDy(1e#^xcKuV>K&-;(fk)2lFRKGHWYuU$TWeHxJ>!PSQ~K0Uh%u%+bT~-ybDxI!&SjVn=F{}G>xm*V)sT(<MV!UgS3e@tvr9-b`HwIle2q$xmts2HijYT@pMX%kdtQFxhj9n=t34>|DS{yej)~HYvPFxa1P7Zc1_SGe)-}2I&8bF@AAO>|F*O~{{ZRQkqZyX%51^ydaDXIc&}{~&<K<8cG)5KHd0OMyu@U!Zx|-#)3q|F#=R1?2E+7R<Nog@24P&`&9o#EWh}y<Rg{>*T)dBIdXJlTtl<y;-nCj<g^fyEXSQl29^S%(@R{{@|&?ES?!7hF*q<NK*`zjW|n$$widM;$+<(k6*66hQ~bclV6x>&G*5X#?fZjcyZRcbjY5#Yn1R4<4MLxdQ{3<3Sok-a>(9Gf-7%M_n#4cVgef(EC4G||^5Si_^Rcp*$;vjv*TuoPY33e+}rM*>jtr?yqVhKzT;Jr+2(`<G1s$V1P1E{O#-AUAUJa`~k&I&uw^OPJ@<rt3K?d<T{=f!)ND!$$Wzu(=kNib-RE@&-1`u2CwW-{+V<FM+#Ya!R0V!9&weRh}W+-i68}jhc^mb$bIYC2O$&i;A#ZiTr#ndRqOQoQwr4guPGZA=5`)O%s!gDbTw|#@M^Rg*q46D4~2fPs;Ft3Y4wNX^Y~qjUYaC1<wj|Y+Rp63vwPr!{lGl+}|=utO&7d7;`QaZ&sb%QKHY|&I7bwg0xE(?`YxYX<nm=y?xi^s_ZONj2&tV<}$YIUgzV$(_@(xA!3M|@%VAq<dSLmr(|phx{425t6gfxw%8W%+=NqrxG2#OQm$_aM~Vsr>ic9GnK}W#xMRU>yz$o%10LES4RW*KkY29k))l3X=bGK8xiQsHv&B^s)U*<y+R1|Jp#MXJQ`Wz`n_uHwG27nA9~sv2f!skfK6I}3Qu>R2{02GG*GD+-b6BU_wdROektlo5xh$hu>?>gC1YBqC(vSs>rRnA_+$#j>xxxcWG^e<Zcpw>j#dpa=8nD{6e$oyH0c22{vHIp!X4)9rJr5`;^YIq!8PHBKhS(@B&aQ!osZ1BO)=|ppQXj~w@*GuhYeg?dMNzxj;^(ySs;y;3jy;~n6?FouNS1e?;WxC)1I@V^<}QbeM~_kB4h)R06`3zwLLgNwS{DTL#)Z#!VQ3qNM<oXl0R-+{mdBz<7|i3O`6^c$AIQX06r67LV=-(|Uka>KK7q&>_O0k08f}Fu8iwhMr|=FfYj;sGQ>xI!vk=m&-t&yG_mm2PbITT+t$~zOwnwf({@KNBR;`8)io^pTERit)$Y;lOL-w{<O3^>8I5DCQt(9CHXMuX;1P%L{*NRFBP9Ef%v&Y|PLeJe%sEvzIm-v^pzAf`Q{lF8SjpK+1Qx0S2qt#(N6!E#EKL~G7+IrFyeM3@ky;Ee;O0*qrA5YtlApLSK`SQ&?{u=CBupIb6%S*c4l_U$pnO^Di3=!RQ#?~IH2pkwq&bDr`-|i*oz!kgYF)@Bjmh;QR9Y=;^w*Q#5X@mWESHaAuO-%smVWX}bKd#XeJgNA|fbl9wV7BwXhSW#jqoAG)vaMLGI&p7=<i&5IJABAyAfzA+XcWjOQ0G@flvXhvV&jhO#hn~hHIwd)DpKu+R!?JxVoKheGzJ<_(vB{S5!a5?UZgLov@$mt@ZRW1sZz-l4={UD0%6nvo(z~2y)9!*n{Z4Bag%-S8-2GSK`BOL+{LptYkN9KoL0)yMW#9fr384`iB-41D#FciL*2+R9xuQ%yvUAzd(aoW)&h);4HjE?Hkh}C$!SieHrxUC&*-*K)sKi~l2U0%{!N>Z`3Pb13d)p;?vU^9G3m<f<G58e(4_LDRhj@RB6(($mMefZr^}H)$}N`CBRPjS`RV90Ar|T|u?(!*Rga$Z;0@E<2%Y)ggLjj5Dk2OLA+0DqMn7jxd7hJ4peQy{JQUF`NuW@rx4uAkN@@}x<|+TJZou$G;dL2V_Ab6Bkkh-7?~>P3C&K*{XaUw1u5$)4PVkVR8;fU5UQ+oYx6>-@%N|i_b(TX%Z?K3=Z9rl*00!o|`a9eyLcHDc=}e8Jjkfc=iqwvA-eq7hH@y6Pz-gBF`8z~+B`)lN=><~QpBw0_2r`|~gwN(s$U$q6FP1~X={q4v=6cn0;%_eAP+I90_L(Ou<gz~IsjHA%1C2vmiU)ZH!G~V0jY^wZ@P*k6%LTPZ{<G;h5d<9n{~S6zNjAJJ9sNuOKm!Afi>c$ajZ;rsbaBf(x2u$K!z{CJM@RqfFHIuebeVU90T@w!e+Rg{aKT&)c)jZ;*yeC-YtSF;36ivInIqx?{L&P8G#~IfI9}l8Wi6Z8gKLqHkEA5N;oTN<sHGCE$>if<zfUZWIHSib%o!H3vd&6Nj`97^BJ9iMsDN%krlL`g?i{o*WB3oQQgavqE=-Y>!C=D6gu21e4M}#5;)9dP1V2wBf70?BQl<LZ!yv;<5JMu*VL~?QDM2fxAUxrm%4&DiPGrod#?m3}2}(Q@ir*Wst>VPuWWa9Vx64BOQsmm#-cRvByf6oxTdYlgpp-U{<v0iM3a?FMYWF2}1$!KW$*9cPW-=O5Kly_HgfMHSlKZ?GM77fq*Ql^p9(L7E(jl4IjD8Z2La;b6+5V6cOAefTDqk`fbK5#Qz_W&w_gl^yvR)>!5{V<8*OWaBtJ!Q7>+UciIN$}Th%F!nLW4&zG?h)KV=bYeRg=87mU75j-dyyv2eY&lNqjS9oy(btnSC=>V5*f1v__ZYFc80mcYHPS=6>Eb%<%GIZGr0t)IQ=iV>}?51aq|(MW9HC-js(I9{}4G{8cJOMo(@b?$)STp!+jf_UvZboX^U70S*pc3$)I8DRE@U>?wB65w3VRcokW}K7NMX>-zf4mt1&0ed!0=I2uSpLvmsULv<|r&Z0iiGlr12dg1GQ?`T+L?@3Vvfbf)<M=^H*w0JMRLvaS2I*AsC2}jW2zJZ22u7x-sI^xfSIE7zgjKg06_(7JxtF=IalW1wl0tKcL;ky?(M0I%Y3VQ~5$7f!HiLakry6{REX<XAYxstPr-7l{jX|kD9L3A3>z?d4g#a<joyUH5>uE!E%@=TYSw48<@;!1=a$M&9Dcxe%O4`4Tl?Vt0^F?t!eW*}K?zeIs|V4_UQ1X7$5RJ@AdUz1Foi4X6>k2l0zV^#UHRD_0J^Y!VnzAu!ct0RrD`N?!wng_jfikQ=x{*rGzoYJ8ipA3=@afq3-sXdZUgoPqvDFp;*?uiw8Q4qK_AyrcY",532760),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",33050},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109708},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
do local n=0 workspace:GetAttributeChangedSignal("NYDProbe"):Connect(function()n+=1 end)workspace:SetAttribute("NYDProbe",1)wait_(.3)report("MARKET90 does the signal come here",n)end
do local p=workspace.NYDHall_yard.Lot1 local n={}for _,q in ipairs(p:GetChildren())do n[#n+1]=q.Name..":"..q.ClassName end report("MARKET90 lot",table.concat(n," "),"at",M_.at,"place",M_.place and M_.place[1])end
report("MARKET90 board by itself",(workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text:gsub("\n"," | ")))
report("MARKET90 attribute",tostring(workspace:GetAttribute("NYDMarket")):sub(1,160))do local n=0 for _,x in ipairs(workspace:GetChildren())do if x.Name=="NYDHall_yard"then n+=1 end end local ok,e=pcall(H.atelier.marketBoard)report("MARKET90 write",ok,e,"yards",n)end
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
