local PART={start=true,foot=true,todayearning64=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpl&@J0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se6|6)pe!Ft;I24rFwEc>;~JnZ$nqeqIZ}TqZw{t!%@MsZzshh{BWp&)O&cxH+Blqi@Pr@AzHb!p&m-_1iO|a4Txn@1BGmgSk}$)DVBQPk0ptPe0rEYWI(2SYFGej5XV+HxAW%M>7*N1S2M!_|2nfjl^5N0J5i)`zlHr<0aO4drt)K03F$c|nP#D`r9!}FyC+$!OVvIn61}eOUpw><{?TnvA?c-;U!L;g5`oFhPmppCqjNrvUeA$R^$%J8_Upyx2!WWKZ!;yd>0_3{RlyDvQHuzd2fC0nbiP}{Ib(v}f6m3-W&pBhuY%<XbKDSXKDJsQq$+cp%=okGm-g6Y!#>RC<Q`|&+dV#8|s_HC*>Ah1U`_}m#I3sFG@yDB5PRoN*(7=<n{>zYf-uaDf?9Z}&_*Z_0t4&1rZ@4<6rJIPW#STIFFR-firK>jS><Wbz+yx2{T9}x=dZDb{hEoZ9ajiKdt+qO(w-S|+)bs429Lga~A*HIz0@JEfL4ny6q4wXB)itXrJkTq&)Mifr<9=5hOP^udn8J$xKM1&JfU`?ft)*NesYzF}_1=b?jRxBJmvTJ*eyujn$a!zew;|5Qg&TE+zzPco(~b0o4h<q5wYzztX5?Afyk2R~rZYKvx)za0Boc{UK%fl5$XhX>PJ`;V8F3#K4s3k`boY=Di4=e-Q!}=k0|`=Z(TLP8n(k;g5mJx15!KByX}#s+!qWM)KnQ=v+U@WmiMY(*Byp9h>va48PzckJK0cXS+b>vP!NEJJ5Xq25JfG@=uC~103RE<-0)UVaLcX!9hd~Heqch4IPMwZP^EB0)z=fw`lLC8R4b)grb4mftiOV4FaaTetWj2MKrcS!>MXE^6Ws=9#Mi#WTj&2>?y3ZW<GBW3*(Torgi5?5bjcgpt6dH~2eB3&nL`V_3URQ`g-Fl-ICw2^brPxDh{l7%Ejw=A(X87KxO?z7Tm=-nvKA~7aPq1Pin@0QY*9wJpg6@W(>#dF1Y|w>uXFQO-*V5YltXA7u2BTXv;KGZ)*w&|gz4qyZLJ22QXyFXRkidG0613sp*jm?`tA4)^PL_rcf_n2TJy|Tz97HsL<ZC_XwKh|;jHbegjTbMYMcsI<qRQ0NkWHa&h&wud1^zdj8NAWT81*kxLgGFd%H{0B-M<s#+M9dmY^hZIN`ED@JXd<kP5)!FO{RA7ngkX~s8ZPMB(L27rG1AW79{)N&@#<ArOTN_1U6%i8<|9TG_$%M=$;5SAjUwSGZw%>(Lq+_$w1nW%`)l3!Ovyo<?$VqiLgo>Y<r4Ylv6~65Q%`9h7K9IL`FF($YYhln7vFR9OaA4RpMj`FUON*l@+4}UCte~sMahLmsbijVW|UP2!H<;<t`MhPS@_)Mh0y}o29bB?McXjv965G&KfKoxq%^fEQm!VD|Q5d#ZYT9jok$`NrI=*3A}8jTrxI`Zz(%z2S{mkEGu0t-Ez^<rpvrWd$h4MRtCC^Hr*}#aigKFa>2-Xto+i2@b2Z#(&#d_a$pbI@gB27rMtLE^ur5cr8m~xwtNiAW8w)z2>3RVNvHtM<0>S*mG+KuQKzFBS^1TfI#)h8XWm+GZJE8N>#kpjl5=ywBoqpHk2JZZZ=amEQ$>=Yn#}xX>7Ca3(`{y{^cnkW3F=j&lFozMM#2dj_*QiQQ$7x{<7<OEIT{NvtuR+7fVWsJok~mgon7~n9h7g)9zC;s(y-Gc-ocH*JKZ_Q`fw7C`y3hV0DzGK121x~c#a~5X%zBD#c*+f1TLU}QFR>`Sb;)<6E9<g2dDvF3ci4g${zqON@NlbCmU+BL2*qRV0~k5G#aHBL0FNbk@B({6mKs1;NT&|`sa@h8IhM=zcYuJjC^?X$cIUZmt+$m3T9Dtk|tF0Di@6bEiL^X1PO~mmyc{hlr4^mM+Xlj1Z3oFqNM46f0x(&^~}4<{<TzU+DnTmofPAiS#3Gz{eQ1fWdzc7*8X=N>+jgU|KAV#;n7sP^QjgwY4{E|lE&mFCfL2#2fJUN{W~W{sd;N>6!*P9E1gwRTRnsGZ^RzYt@fpZ(SGSl6E{}HUOpd9&Pn^Pb#)laSuMTMVid!y8JmQA+S2%#l6&Hdd$5;R(wj|hEvt<w^$BZVOh+n7shqgq*2dNCd(D`XV0rDd)W(+8Vy>T9^-Etm*2?KLt4nNgpJu$S&D)jB$Abrs)7M;TsnO3QTFSRiw#;f3p*kMZ2_o_yAWlBW4BJ94bT{6N+-pvERau@vg~UD7jgyg5l|qo-(-?6bEQ4Ujg4Tm@%O*S?Pmeft4a%UGx2-`FbJ05$HTAgMaUHjLo?YQ+9uhm7eqk4s*JmcFct)DHZY>7k^}kRWUKi$Fr`QMVvaWv^f|1`415Ylgd7oIFt~F~K0TdL@QW;^uCwx|o%virG6B2mA_O;l@l$q7IvWOle@WP4_`V*QqqP#(2JL1#6;haC#NhB{dh8b2OVXiDzDH$w0*l;XJ+h&vWU+0`xbStjzKgIagtg75OOr0ZVztv(5WgP3q5c&13g;kAi?=uQ=?ww@r04U}A5>jOwrd%ooZUK{0sN{A!x+8+1AOM3v02mx75lQ3$c}OPk;s=!D%aO;A1hfb#2}CdmK?)*ckU?NT1PA~GAOHY|sICWfJ~h|4k_GVG8k?FLu5@xClWEOaotONVK-gsV92Yw`p+5<vV4K*+YSp#Qces!#SN6054(~f&7+?$ho}QYAD^@T*uWs@wriz{I+7MR;dego8=ErLoEKonG`+OobWjea&!er5c{}%L^H(aWJ=ewop@IX^Tcb!-)Yf9ib0Zmg^&_bev|MV9pRA^mO+#W-#GgL`hprUBe@*qXV5EWTSx}=WHi)Ax24kYRDR7UGruzS>p^0bq_QyO=vO*usW*;=uLdUU$;A5s=r$@|;d`o@Tk@P`wPKR;^cxLlyAhAHM9LFnx$r7!HF6Yixnxsi!Sc|bns(Lqt$Up^{#2@Pgt5QLCj*=K|;TnJKf8^Pakuyl+zqy`}7@H@!tg=&8de8zFh#yVfi9%6F(e0gqj5Gm=B7vt~WjKHTNJ@W!L1%SzY`DEvier;xv2v&Tc;TJ*HzDneGT|J<lW_ikwtB|=R?U>2MN`pI518xJv^go3Bw+dR32(~3Z8@k1`M7lQbDWwc6xGk-4R!H<vb9L3~c}5eV|8>=%^$W$sRV^{SOG?k<g5^s9@DSYUkVmAk02E#M*>Sae#QzZ+77%}qY+;r<vxHW0+bO)E46cLU|D7D6pTne)g;f%m8*9CEV30PArAfu*?I%Z*oR_d^mV<aHl`QQr3VHdpgf?i+o0~Va>uMm~tWP~F;Ubcbo0EU5uVnpNxsqPD`Q~!!2J(dcO8XT4VRgQ!Rtk$8hF(}%3RH*7F9A4Kw>wE4wJu*HP^FfR=&?>M?0o;qctO~87uo28%!T%IxsWwJjod}Y-La*D{STQKoEK7pE8xXm|3*d<Mw2I37AAa=N9`pg9-77hrux390zOS9z%Qi|lUWccMDx>C{ZHngf_LD~Y^Vw9Km*%TS4z8Mxcn7<4xy0Q(Rzz+5C5_F_;R#FPi8qx+9=4S`j7*?xsd~0GLes*wy7SVJos`HFa!<7y&8<XmcTk-%h_Xj6pA&G{D_F^8e-GAt8MawQ*todh<VRukUzx)3y2+J-X3lkbs_ZU3xXYf^FF*;JWeuY=ciWnwumqD!J`Pq9D}$&s*lXoFJ`Vna!hP1Ef3jAI=8aS(-gaXeEp5u;i}iv%UXioRBQ~%rwLo#D4EwP2#oZdBXiam0b6Myz(t^@dvq_^p%gnKoRwYNnt#x>;{fE~ai4eHx<sv9TdlqFO3i*_?qqBG!I8JBy7QQ}7eHUBf-&`8Am8#h?B~h8pf&Q8Uz8n0H-&}7F(rU>-K_=xo_naxxa@ny{UNgO>b!M3caqmQ3)V%(e7utBw@Gt#eE=x*W6LW@LyiND@aK5ulo0~q%xTpC<mM||xkS;0E5t!JN9$})u!$nKztcq1<mOY|DMt<Tires|Y<Gc<WL3Y>ljp5u^-y6UGmHcEX<;qF27EN5`1|pe-vk~-N&aRP&3PPtWf=Fjg8VnB*W>IH`>xs{v36p}bVnex#1s1*Xswi6+GDm{zX0o4G${wPHNCRiOfk_%3xT#K2ZPHhiEr~*oGM0qAi$^1dVGmHN0ESc(2w_j`mrt66MKR~!7`KwSHxD^Xc7s*IRJm=p95jL&tm&f$dq9jVhaTN?f+V|9Pj2tdmr1iiMBsBc*IbhFu&xVXsdd%Rdbk*=H@9Bp+G@5kOE-(w8gWY^MHJTE}jr3Mi0^DsNWZgey-k8+h6I3CwgE?xtIBk8+zf{B-+)t8ANlAvL+u62@V{~fh~2>3O@LAVS@i*Q;%LGmd+I9(kirTYGTB__h;~7C+)40vM7y|Ru=fT@J)Jiv)tnXPj<JZWzo9UrObE=Vit)ph;DWw7f3VgxC20)f3;!^p>y8}k6!PVKPpo#v>^%Ci5d?_EU$q?A+Vq@(AJdNd!WMXTkktcD0x$i)A9L{`~~h=PN{z$Y`&F3Y{t}5g$!B{vwq7T)^qR<lw`Hbmw_!F&|?n9DAC`jTN^AUgBXfyVh-A-B6im(-1SE6d}>yI?Rksoa*J~5f03V3RD2KlJVMBv<6WEbzrR+N24*(6A!`jMHBRUCP-~&y2tn0(=MPEu&E~mW**g|34tHQ0$U%=s=f4mWg)T^9>_Bh_I>Y<z`Jx^E!bYuYMWaO-0A>OVp!(R8@*R_;hjr_bX!nl9$hVGhowi3R0t@V%fS<{X7y`6c_UlEAJlafR3&9X#XmFv7T6ci|@z`uO@?Ij{U{y{<2cib)b`%LZ>;B|P${BwSdekRm+y)nYVd%jy!0t@|dXj`<7}iF`B;d+~hzcerBxD{eV*8ezWe27nho)owN&lP`Eg0;>bLWd0kThDYZhLSN*3-$Jw>P5`-~_WoJmdbTboFqa$39MkCS8XPxA&ELeUrNY%XZZ&Zqd_6#}2N;O~t)S2BN#L{*>cjPRt{u4rXjy+uL<35{Qj)kR5HOfmsr)ik@N=ddj{0c+`ob7^E>yc-&_HUz?IN578F+!@B*kz{&xZLgZ&pi%*JBGij7?-rE<%245{bztkR!ZL^a|5i5Zs=GWb5`Ia2dB7ePq#D#lyLhVTKxJpc;s^HSjEEk130IZ)9w^s?;@7PPz&Mo8q2zSE@Q~3&Hu9GUb;0CVKc`F04KS#$KmcP#fix?2l>_KrJq<y$``2)LHjex-c&MO3^ImT-;7fJA}4;1g4gR*y&BdW=Q7x|sSw2R<5iR~kFNEDrxN$^D3gH_Py-}sQO#87lD)&w6&%)xqdZKwUiTrrvrRlV@@t@~CZg;CWojO?HNtlf;Wmpx{gsgyWRET>PpC_nHdKx5l<)0Y}axO;hD`9gi-xEvm>&e6jseT!ohcaWWCRX3SrtjW%_ww429*2jQDNKvjO{pm54>njFP|2v~ZtnX%aK^JpWJXmqg>{wFB71V?x$13yK%5|S(A?6cA4MNlunkE~J0Qr5qW}p%gC-4Ux2+NYe*!qlV*4eT&wBHCP+Cb~_txAWu%R6Bvri1LW4_T5BX{s}W?oZ?OHHGB(WmrRwIg$P}qI*J}=!cxqXDUa=2mrf^IF|s|NyEMB6uAGyW=^VhbmH*`MFSjDKBCb!<8^3&Yn6WwJXMj_;W>ON`Urv*CB<Ev+F3bf=8T6CJ7oY!2%cvmGeE&CXc+*E;tOw&dj7m0BaL|Apu7Mi1Q=0-XKe6*KS%|Cjk?i<TIDNRnb*LFSa6hnWuK5PxK~L59Vn2Bnj|o<#EUMAm=}PFxQyaU#$o6n$T0vjH7I;v1(pV7^_e-_h>+>4-nrC@RnI-tOls8c%s52;E`S9gSzzf=+BT`JsPm&Zj0RLe`z$FI_MX=3G>oq*ouyGZHOuKZWdD%kwpT)ArCU7?t-r@f%qJcb@?JAd-28{m6N^8`p>FV~Q$Ts9h~sSg*4h+?fGMa$`14`$Utz?<F|`0{lWAzIPQU4251OWV*i7SO`gB!0QZsZS_lfAIZH9@E@25JzRw>ZdX}c~YsW7=nQ|ATpSl0FUjFuNqx+=gbr~e{B`}4S1VWn1X41m0JP|{P3me0u%GQ_P9@MPd=%<w+&3J;NJ#S%2;VFc)wNet_Rok#-bbl}IZ&g*9Mtv-_axao0{lm2}jDQK2xu}dbuI%Xug+e;iMwm{A<e=#A;yk#C36kRldQY#!6K(0Cy5;=J>SnLcD;PeCo=+yb`;WG(hqz4<lOl+Q!s!aG^*ST(q1OwX6Q<_(^Tzcg9b+QvvUY=JAiDlPtfa4LU7L|xugm~$XGw2_P*fx(?D#?3zjOZ`98DRk7fbE`Daw(vxsHf%t`;}`@1gSVb4~`1+o@{}uQ{}@4!~4-Rmt+N3cC~c2I-irkfbR4h!&DVWC_%@!h?}La3R~@!xub4@!?I}r0|lxHg-(NST=~2Rrie?r#9xVZu-y7+ssP^Q%|VB(BT6LEv8}^h%ZA!6>ZS}3r`8Fs2P9yG!1H|eXv_8+s7<RWhtBvLWwsg*F6E5DXql#WowDyf8YL&s)pGy5*1=#|DbY%1IBPw7FEqzl!dgs=L37e$1*%~jnB4_(WRIvqm~&q?1`e8{iKo*j6XBz&bfFSJJAC}8`P)UYo?QnQti^83P)uD>K;RlG1^kJ=!}`;Xc+*V+k;=~ib{5zp{0$m8JnSREDpj*;O7-HUbzB#1Vqi>Bw9n2#r7DSkz^UCgz5oKq=E2~&L)%Byh{$yN!DB+faYmdP8_kmR<WQ-LtJcQ5A#G^!ji>%qO43ve)6tyA<;Vyk`(1AQ%ozu4EhqsILovrwd+s6It!qg<L(L!sjdV4=mTlVbdk+adsM~il>Dc3dBOwN)mUMkjN#5^bNi-XpLyo4-6}hmn^5E&HaYZ+8Ap<Qf10r*OjH;HcSfu)B(mdT1XqKClm_<C(gg`-9ol}8qTySS2x!0Rsb=iDaBUIe%UQ2`5<Xf=RH+*NInn^m=s$9a?wez(~H+@&+P<_@cqVqEY%2OhG(4`UG;siAdCX|d3=20v_z&_N{47k))#zO<<4$UXi^9?!T;eUXb#7;2FsvMEo`iUiNW_-SelvC3NmPj<gXWpMaHuSpj4f=TMyf9ti0q}i`BgT}{Sh2Pbz+wQ?3Nw-HzdFEIQDuwLQEBEf3h-Ozh6v9tC0%-Zb^$(3={^(fZEEYDBO<z$THcnzCcoA55=uw>CI@Q*g3D6G7yya6<$9yKj|9@1lWjETr4xcVWTj5RIv0$KCZA>|ZlAh$z2x0ML*7VN67q+wLm5xz%C2q;>q3Up6oMfZj8#Zfa@W{kpvODLt~lL98_WGw=k3QsIow$-XVBU56HYEPybBluYPZ@Lv>4zwX0MSHk9PzoDbnV)wSDrHT}h)y=(sd+c9E(9jG^LEUZZ^jk}ltwf@o01l^9c(3Ug}S#|vspVi*9Vb+w_sVgK5~ky58Bj~)l`v<W_N=t}TfR?D5hiDboGZ3ijoCnFajMCWbYM&`%@;qw|R$T(Raav9T+bJhc7Opq8pdP!#(lsXNdu)G9VHV;w#x^uBPL!vW87NzHgYc}S)_b19pc~gSy?JW9ji-L$;hPmjVL%$g~r_J4%ZZy|j4NN_!pKc}d$(e!7R9I4ry1*N^IHd#2^;s6h@-c{Pvx&=35S#AW!v16pZ2!=74aYD3^e`j$+v9ZJ-Nl4a%mEBo|DTuT3l$f!_vpa2U;L_Yb`7wWz~J47w+@!FN&x>~8V~k$4ENM=5NAqKX|oD%g;2gFzYS>AUU228L~{;*8{Dy6COpVfN`v~lyLG4;4Q~P;X#Y$!@O&RT8KvC8=BIFJIzsp=>j?Mh))`+-3D!FW^vS7Wu&2UX5hSZd&I)Ci0%u<tk%4WcnjZqafa;e*HN^-9WGM!2+C$wJuS4vW*1=yMHU0in*7wsncQHW{WBfq1&mjMU4O9jDWvFs0Fz9KVN|<J2NwGiyP^4r;CpTowl2@_4Ae?)sYC&{{3pUNxNTU8t5KI&~q!ansb_m-9%0!L-HZ^pSg*YL)wul95U*5trDMy5y`ejg!33nwAhzM0xh*|i&M-6!P_glkeykbMclgbf*95;>}k(@0vPtA4N&=)|{{eV}POyU@IVe5Em<5mz`sWOWgr83)IKoEqT97QiE1i;7HH>49OORmIb`xfW?HVOPbFHM~Xe|4Rm-<k!?<lliQx%Sw??FynA-r74=3y*I*)b_ABE+;ESILVPXrA3hMs3$1>zGDtu*9+6p+1nYyiIlD13`u1e2_b6fzeS#}j7Y?`c?o8={Gz^Z5@#f4wFo|Ej=NF;H)}x2ga?9Au}qL&r&*=cr~@+B5NY@?P`ijeORhMZ3`=@@E@n-;Yxz}%{?k0-2$7H}rfok=N|Qk!DiS9r5iBncZHW^&tl}Qn-17-?VDiHcB4rML!{V|(b04%WI33&tb5I$nOaB@QV!`sWVf@ARX7*YxNNAWPYKn1|@dW3AAN%*~w}{^2hsQ6DIfZ$cAQ?urv|bMYqVN@5_biy6?R03$zo_HnxhjuK_+AdC!VqFDXny1OPFj#g&G4Dq1z9Wy*|VX?Wit9xxKk0r{s6(j;7C}hHHNWI5)=V=5(Vu9TqpH303lBz4yGHfmT=fXSd<dh9zjJCOCoQ7AcSnGQ<IiGf3s{(t!gZX0~I#+c6c$Gw^-)3l-YKVn~o4Ny;nw40)!oRZlRCJqLmhjkmu<Z@HwAuKK$vnK-KLDDr9|HIlSOOr65jH_1%_4<yQ#fqe#bK<$;;s`JgaYNC&uRQ$K?-@kC&TZocU?;Y<bMYKO`UHzwFAPhHdM@!*|%)2r~NXX3rN!S4=#3w<(fvBMWMg{ofV2F7ZlbB+ETgni9h(${K`2EuI(gp{yZ(Wun56M*ivJd756Fg$7l;8KKYJ7_5fm>shL*ze(_sY(-XHN*0IfXGM;ygKW&$PU~M7MSIb=%8=FfdYC3Vhr<FOU>aTfU#8*C-~PrR@vva6_$5rz*>Rm1X*mF{p{)fQ@4EGtt8(#O11EJH!+ms@>v5`h@s{FV-5&H(RCYr-`20AksQ-!Wef7qNA6Wz8wQanC?Jg%Jx>*=Jklkz3vx9|B0R+l$}HWrCXt@BmWLaQSmT0<*+BTw$!mDmaaAgdj<aNG&L7NR3TNqP<_ea!De6F$6h=jRC1L2K>%?Cbi|HKRI2QwU2Yr@w5CuBSGh%GQ*blj_eSI<7A~w1bZm(DPCQqqyh4nbWij4K9T6*eY>>Vr>76l!i{ZB|DRRo51KB@>8gF04@qQ0>}ZnUw&OR$D#kR+ato3>v8-%Kq>32%$=ma&m2vwC;J-TAs>cLQB|lFPGvm>*D!%d_`<z;#)C=lXI&)W=3sp`o_oDl%R13}!oB=L1UKqsYtsz(s4scWzsXkw0YU#0Y1-pZa5JCjC#g2<12{G4Y3X0}w}B?<CPd8Mz@K>GR~@QoCOA?@s;wc5w={i$d4&Mi>?w6TF4bBQ1j9^Q@yzB4F9dfD=V;#(kQmFk?nv!5G$+#kR4ME{uo^EFsuWyAw@AkI7hM9|1#gq(SpGMx_9>9XJvu1<(k9Z<q8+%~n+)zmhC-3Q?@^4gb&Ma)lAOzW9GIs=v(8@wI{}Bh`asaI_-asGnW)49+t1Hx2^feaK6yoI53+za;d)GW}MTu~u4A#l1Ur+1Uvw!DwO#O()3gl=)Z<BV{$*AA%YolUE`dfLF{Rj4(YBq%71dyx9lQ6B%H_@5??*{Yo-oA@i^yQ;4s!M?(vXw3I4?vmu^uTDXg<18+O{-!COx+!}TihUyp`N%&d`)8NX~%O@+0gjv~|d9@$|_ig{=Q(;%8A$1nFhd26zSzg%;l>J-$BR;zDnS$8$bfiJcV^l4tx+xWOOZ&T}Vj3@O;(d$%`^m1f(}dd)Ao3K}g$TZEbYNq%qBm+T%zUiBV>4f7KXNYh!Z*Glmne}O0__6wK*k-s5g&|xW`KgSEIkqwH)J^uNuw}Ib)bsoI?Y9_Olb*S*X%5u)KsJX0!`ie2vMg8vdb7}?<jn%zc$i;tN|SMZ!DS)lUJN{zT);GM~EX(f)bq-pFKU51FQ8qXJEowKs>7D#A3H40GyM*l{#8for4?ck%e*VlBYqdH4Et#f1@Nsdr*JT9$uQXOQk>Cpp%IkrFheSI4<HJH2eqnl}FqO#$5RkP%SUKvW9?<OW-Ri-DU!RN0kB>v5u$v`@&5YLyY*bGGd-YpaUm|f=wW`@t#TW-JxZq;3_8Y#!^zOp`^ph39`}I?Au5%n^w|uMY@(Vzu8n+38H1tBB6jp1`5N8$6$xCB>G9RvnvN1yc?H}jH8DokH{p&p8*)R4ONlNh8I3hlGoDU3C$}J(p0rzp~kob336wF!uo|dmDMP2uERcjjNv~BVw(utF9rTR<P@M55q*-=LxKl*J;rB^^3f;j>uEUlpCNkKqusG5l<EeHirK-OUW)&0vM|d%fkoyP(i6~R7(Fi)xM(y)sF=)lYMP%1a*Twi3kiRmux@wW%G=X~Zl#FKMKg;$f5}#ta07wuoQZAr47KlT!$cEwV7^vbP>++FB*p*f(jf6{11D@wmq>p8+HJo9NZciD5#lZ-wsJG>@@I`PaTol_SLo)1*fBWP#}{mlf{ipvg35b4$2HBMl3BL1XIaA?MSm6-%uF)8%$G0~c@i}4xKF^Bp4K$NSXT>R?y``DAJXFuN1G=0Bl3?~HZt_;{;T`LC)$;b`pWW__qo5T%c7hG(*3F#%+v!$y3nkE1*2Lg)M{H9$5mU5H?uD?kH4at98`i}(~7Nva<H+cApF}yxj`YmFrG|7Sf;u`FU;JPWK}%E_~8E?g$_7#-wXDP{AdI`N0;1FDR(f<oUOfhG_JH{B}8(DzFq>=vG0Y`S{l3SX3m%`J!(K^oEvr`ff6C6A=V4@(F$I|*lh&-ZMvNtj0N-UEu+|qD_ni`WVK{)3~*uz6c#;To=W)je-8y(;L~7YJD#K@X0u2gxEdD^GjOko;*Ue0H-OOVhYQ{}y(m<w+_S~IT{`T)%0xKN{w8|d%Xi69OpTIElKY%p!ay5F5()6U^nfkij|KP29-ppX(Q;mPIx2S$QfdJ<79$*9*Ai81eW*t0EYMb?jDJDU{?;OddbVB))TK*idRYNi0vMiO(Ug1VlIYB`k`MTw*2NltX(!e_A9pgc%6lbu+>wm>VA3U*O<skRSqfL1B~!)?4hQP~W-I`tG<0a|dM;a30lDY}bga^W{p5w74iYVPvuy_Si_&Zn-O>b+<z;j@x+@7*m%TnEck#Ie)c;U(<9lX@F&nusz`yBXPzzXwvf%MQY;tAgJ^lGq{Jf86G*4h4pABVnYJ)l;;Y(Bv*xT(R)JC{zmN74Ju8H1>BOK?(dOncG?IhA<G9r7hQp#Z6N!07u_rn>IUbpN9OgE)*5NMMWH4>|m9YFFHA6^)SQZwlKV!{ka2ZGHxgVB-%u<@N6I$w3el9Zef#|g=zG_qKU!B=Cm`2Hgqo?m)a2=bWj%HnB8k${_E2;}&_9`~dWN}??unDcqxtXB@;_7`0_z&>N^B{ck|N-rtWp&L92fZU;2iwW41$f;i!T!ND;i|4#aVo)copV*X`V8u<u=Nx4?uGH)BFyO3%3XaTYK*<k$Ee@MKJSZPk{s}m$nR=cwtpi#}&mV2KMpB>A3umB0Rt1QvE3~!Jo9dNfbzlNyas*_SF_#dt0hn?>YqFKVFP;t?@}c>LrBq0OCudgGbkC5WFe@DFW9m^2cvC)7E?X`nyu~;_E!sL1;~FVd9QqK$RGnhYvZsY$LKIY$v8%`>xGDkE_W&7&1w5bk=iaFj^s+xq*v6muCO(OphZ`p)%<3v@eCP0!AYde?H&vQA)tEU|V>29CSu4xPEM8Q2>3Mz;dj&FCO4`-TFg=ZG=*Rtm?})Wa;Sn~=0#82+u@8h$XH3ea+KRyI2`n`wL*-WmLNh#b90b}$Efw?2soDxDF)myMV8`03!T2OQi*cV<1L;?+wgz{J2z;R5w*i(Fd9$>^F>_9CgRv3RK4o0!za^xF{kPXxQ_xB;mVnnlRVN9o?Hl?|uLf&*b_3^nTuU861a?l$JHK-o{>Cx@YQ;*}ERq&?fGfw$#S|4GeVRHRrS5}}V~uun`V<Jk7!+(Pxcy~|;OW6`jFV-&9RM0V*eY|$kT%#n4<ESroWrw$V~XsibaROujj;vTr};<#0)In*;tlff894}Ks%&_cZhzSyQ|+h{*3o<ls9~UecgyaP176WSVx&VSVVI~k{`7>X6Q%r-_TelUtpH2Qk+iyqqln*WHYTSb6A1^v7p2lX4Mjnzh==LMgJoMSOUMi)U4IoP9*P)&UDKMyXKZ?MQY|Wdr6fshE{<upy=Fa3^Ke>Nw5IPxg)Gp55U?Xt&Qg@XzZ5PT%6++ko^B%B#)5~tyx}|-kw2XSQI;|^20xB``)2I)+PT8v5L3kYZp(8>4>En0GHgU921jh8+YKHbwng!4y(yy6v7$n4h}bhzUBo-GBP(H%1Fyr)wlt3$kCDemoo+HF<)R8-yurc%|8u{Tc3k<Kj=kQ^QV!h@R~b2MD2HP+<?C)5mIvWbnLlopDs;_4TH?j$F_S{;NbNlscj18Yv8AD30$<JxA}q;+{hh+D6^p(hf5dGd!ft^#-)wTkTp<8<@}@=e5dV=LcEt2`rdEskZi6ueurr&#Sk`4lcl%ZOpHkVGg%RO^3x^J7Rw|SKv`skD5C?$zg2EFKh-#R{U&uwdhJvrWkPVtADU!87p^WbRAVzdnD<*0zuS^{lHI%XPp;4%5^n^S|O-t{NI9{|K;49+T6IH$Y;xdnKV8{h=I+)xlWu9Pt6oVq=8||4i^#VRDhJ*-}%Qv=P?{;H{)|jq7OL5Z6mt<0h@01IntqV=mtgv0_8r*Pu6d~CR?9hpO7#H(GmhQ4OL=#2Epy#%@a5wA=1GofW94%Z-#N8b7bP)nW)~KAsXbX2KHCiRmQ2*df_d{Se2>Vi!IGl(9=p6l*kreI+UcuZIij*kLEbB2EL02ym9=wb{qKMOF$(s(qm<?kKqP7mOq0L0pWTLJ^Zn-^D(c>HXHdiS|qpsaVGD3RB)`vfAB(uETFO+thIEU6uuvzQ-mgg<b0Bv2{4ageFyJ6djlFp5`$wTvK<vk*0^S{`aKp~noEZyR}NP<-{SJe{G<D3~6;PuC-g=8De3>z{`yoBnaU5rJno))_Vk29u2l7hZ*J^>2c9Jaz_Co#sO2rdK!T5(?xHDH5Cl7U<q1^M0C;A{Y`UA~Z;y+-?DD+6k|=E|twghKVR)077(Gbj<ra5Nxu-el66IJby&07gOp`?FpTLp$Vz9A3zXH^V9ItxfX5ypJ+XX3Bmw5M0aOR!*Q9El)I*oG*<V;-|Wk{<3h<8;_1GuB3gAT16ojx3$87U2j7(xhDXR7PH){Ww}T6Jm?G*@xs~7=MSaxPF6|Vc!T{U#85kqdr1iI$|~w>g9^;gar<7Bm${9@lIK66-!J<d!scaa)-$O*$>^|EnqDXX`E<M=mgAgmUR_OW*~aUIvf+unkQMgw+R1(K@zOqA9&t<(qYfS+iGi#tbRQ9H{S?kw8T(kck_G!mlN3jBxvh8PEq;jE;z5)Ze2Zc~Bur=w1L?2}<}ud+ksNm4?g$2UH1HA#bwf3F<s48W;!ip!7#}OtvB)o0S7DJ7CQwOX1U-a>QO_wHH8$EAotF5C6|^m{lBC%fhT^FwkZp?0O{$aLL4!B-DY=Mf9y&6hCOxjWvfV};2X8G&c|`3wT_+aU#B1LaqH@e?C760l!U9=3lYo8GzOo3yx*>eLwjOP^^AcM~Y?~9RL`#MW%W<l#al6=|gdG0z14`Q0VQ+cCFL!?}ba~<w+`lkE>~JMhlI0k^7fv#O*OL4*%sb=CQIZ+4K88qjb`=&L*fEd@1XXwsVXW2AVeBx4%HfBD6w}7A=TtGUnCU`LHqMN9Btye?Tv}-x6eaD-eUNiLfI%n2whi-R;p3DqW&oF(lzFtt@3=8v=Kw9&xW~D-sZHwgj_R~AI(KC?cX?>pw=i?K9w%u7UTJB1E<kuPk}4|!n90)U<dIFX=npNNg!MFT0cDJNfbazp<%6-Uq#c{tIE)ycUhm6ZC$q2^Lu3@=ZhhRjNB_W7_0<%7;}O;Y(1|xZf94EwX7j({;3N!Za)pt1OrDg(v*#DbMnX!`KO)#{R&zXo*o`M6?ZOgN?lAS<+SF;CfOvTv<%(<z5U5C|>N(`ZtL7?^12b%rFIkK!A??TsPfZ5*HWwm*Y$Gkh-XcV^MQ=^dtT+nf#St-HH#^F`@TWwLuL>M!)a~SqOoMHf>K$Beh$YjIMWRL|je+*rCy>vOl+XeGp`nV-zNt_&6YwVPyL41xC|j#N))Xwm4=zqw8mxR6y}LiDZAX!^r)R=8XIP=0zRY=P5y&ih(O?-4p^b`GupqbZWY<AWI*um<ntBPuYv+cZPv659K=PwdMYV6T$$QZuHqc>Jmp|?;0Zud^LeLIn?Jc&5k2?B~hB3=fP6(2t;MWdw+3czNBh?Rn<n5eJ1s(%-C@o$u3(<q{rf{Vr!S*o0==2OxVu%EflKofF8&fBtLr1+G0mD~!SXKTOT(JdG5@BY0ig{7;`D-)z-;<0l(ycR#5jvPnOhgmUNkUdCE?A8BD&RFXB%|^#jY(4?P}%F~uqe12JM1$PGxR1A{XK5u8hAP~9wDYe2#iO-6y`IhGjJjCLwT?d$fZ(dYJy6=BT|&YnnhcuHC{B`M!yvLo65RsEx-_F6c+WKbzmfq`q)2>($kf)9lvRWGKLDlWg@}F(*!XS<Npo_z%P)e3;IR^&cOg9#7YLOVB$m^hZ0h)MRQ6tAdqY@)frLW_`#rJn~qO)tRgT^>2T{`d@sq58p9Hvd7o}!FwXFy>~_`>`sn_Ry?F-l(I_4lJaCkgcv$Ww@T2Uvuaq*XI6zN;<&ij`-k4h&Y9o>+%?<&hb=dJJm=u1j5d*E8;jT-+bf%UCX|!WBbZ24(Wn1P66{<}AZ4i!`^T-REZ0&<|Q9t@PqX!5pvTxBc?&jMbe0TM5rxhN4*%Ul+V}SylQqIUiRr6vbmswR_{Dr1DIiEVVKEo?Q$?}i%G-u!2JV22L*o=Jbx;jFBP(K2IX|4kEH}odZ;t$&O?{r{}?uSGG;CPUhiHmWZM6{Gen6(QR=<Y;x&u9}QAIdfyf!0CImmt_fSl-<kkzIN|P>L%Q(`>@@7srS$o_UK!s55Hx_^QCyywPGMsv~*7nDt>fZTt$8?>ued1Vkl)E2$Hbn`G#8q+&2!4hD6-Yy8?EYw**UMr?^QY%jX+nt|H!fo7V&bHw~iIKes}oII4$9vy7l8B}sT{!R#27hs8yjAtddP#N%a<c0B!IhOtNS)d2h1m>vk-tSjw({SZk*&@&sHVW`&Y7Ip_9bO@^r;G|`TJWh3jtWs+(*9EJHed}`tb8oHA(OEOn8_`uRZvbn_E>Hv9dY}Aj^7VyXfxH-RN1r#Yo^8H%riwF^h!1p#$GuhR&g*9@f$Y~7q-wU*(hz7w{_6EGn9WDqCv2Nn+AsD#tx8E!z|m6`pihK$?v*E119O{9LP$@n5~j(<(mtR5tv2CGB`fnb!?R6mnkDE^9*A&7KbiomCr}lu~PX$X1C%jNI5aAvT@k48e(UP=rGbdg~!@f<Nvxpjwy<7UTIrb;Q@I}Xmnh}j~FO?an+z??ip@^;L>ASz*N}H;Ma%QOTChKyeQ})npx7F;=EqEfkWXYC3OW~h;M|Nb-8>dTBOGE!=qRYo?Ym5C%tAH%tBMH(Z?}goA#Y%-6g4H&GT73#p2(UFZTS&JF$WTh)zUsDz8wwaDVfy6a&F%1w`Q^PaH6J)~-ih7ks8a1mNF!4HVf#yB`EyaWSk6d9c<fqnE;3e6}8iiQ<ow02yfGxDllwwnC+ubII)PHw;tdHs^NK#sjwz^g>Kk>zFoEDv>2n!8)84Y=gl>U8mgdB`#u(m?_q6-MNVN92p2T<^0&h3=`1m(a|(5@{V^A3es+TiB)om)&h1IAl6U)NrYkuV4#qYpFv~_z29qB9<^T&4u1)=S55eAomCDIAsjm=>=POJ;LuQY&xkg_!p!zg5Do5`U;NS#Upu4T%c$)T6}@p-$Qy5Ez@i#;2q&b`b!2?J`vV%tbPG9Y<?RO}Q!Te|QKqgNe~z?`I~+s9c=~qAcLu^Wp!_E%Z6qP2WvwJp${j1rrGe0Ch-K8vm1iVi2eMR^trPUYQ4>`?eZ7!iX0Y|-W`rgNI16ui2-X^S=WTE=jSI0VM-sut4$^vVMsv@n5pfokGbL70l*9jjnd>;>OwQ6v>W{Gq98P|Q2|@B<2OZlFJa`o2kvkjOV(kYu(Am|um{}OL5c-MpRY*{9AoegE14G^vYb~4Ds6h-|DO=!oe^6vm4i|LvQtP?29}z04XVy=-!GchH60geD_zZVr7%6<{SGsArkG1Abvp0iIzkEw|CTQ)g2jlQK1suVoX*zDD!olQ}a@8H4GjnI|klfI3tYj0D`~VbN8-U+;1ShCcQD@l>lTH;cLUO>sp*&8c>w{^2t<*kvRcN6TyJ&EDXhlp6Pn`K_ii?YVJd^}4K_{AZ!-piQxA|eOFF!jz2gob-^+FK>TM?T(5pYh*{&F|}Hjg2?Fm9jk@gGgmIqGR$W3m2E0MEX&KboR@aXT>5MW%ySXb-e3K&m*C0aw?o26PsSMr(h!nujpN-_ZS{9oqQ&fr%OX4R&Vm7fgn~O`!u8kH|e3rHog?pV=)F6l#n9=M97QWRIrUo)W1`Y5#SICy^1uFHuJ;ZKK<wY1+%E&qh<@BeI*r2^f`$-#*{eH=&dab}b|&SVH8nj2a#aQ{8r+#O&KbZn*8QlcG4|Qeho{kctn}Q|-K9vYSLdjX~21Q2jQ@pVoU8zQb)6b@Y&tud&`i7+un7N1VWU$iqjD@rvk?^v*?9+;W=o2FLPOoFxRlUwzRU0(me_=5Efp{xB56a*)nhogAiiKx_4dD`OxbFw|Rzdo<TU_13xJCfkF<JTILqqFp>B1)6c0@u4yd%w2|uIH66FE=l@7T!A0_LJ}c#o>C4~64p?++5lVyqx(-x!=yP~Hvg&U0zj2Mx5UfbIwCaAtYbQq+z^C<IMCGlyk8bgo9=pc`}G;n&$!`Ter4a&fmV$%zU`<rH+5&K+ip@Af@z8^my4A;KBs9(F&JUiy;hKlG_n=h>RyYIrQXt4$EO%dE}Txhl3`!mTd8|KZ>1#Rt&ObCHf3;9>+Gbe=ec{dPu*}3cmSbQ5>`i3@p4;7+E{TUbxd!jw~;-{mt8@(&c0!fbtp+)&!(}bCyKsVrV7Bgal{$aZ#<;vz{djt!Gk@uAKu+@BgxpgB|lkSgC5zRpL=Oj7)-EbNEydb{FPKj1)NiK$y@f{vE*mj%L2`tXBOZbN8^IJwRW!84JCjlc=9NVQm6|Y@C+Mq%B}Syq*nJKp@PJ`Z~I9jv>U*kWG+rxtnWH|6r5p#LEROBF-D2P@Y^h<O9&$yptwxnu`hSVw0n3ip$z}Z74keuM4K`Qoq^r_r7)ET_CyUDNu)D2)E-D9&xSgkJ%>@!fPNdW5ePyO@-CAMBNbR~*}`}>5KC`?a>&t7EWo_l3Bzwv1|VqoxgKvd7o6s_`LgLdCQ_f(;M?>4S-;S$>L6vViB99CvodAN0}V*B5~AFjF1l!LYdDmOy^;!OHfc{%xp{)oet`5`wE&_7W%QKY6BRv~@f*O2p29UyP#Pkxa}oyZ(VjY<e@^YeH~ifEgF){)^0@bR!k8_`UZ*FaE{ZIiHx0Z??4ur#7Gnmbw)$dob_GVTC(Jlt(qDxmu6N2N<rp8bjc!2L{WVtD?P9^6GP?c9@PUBY%{3(u&)rT|fM`DlLk8fa#Zxn|o`<>~Y^AcT%?5_0BPN8V!(I#@l~}9X^g<e4{YC|~ei+sz75T%qMI)pJIC?DNG|ME90lKLq9zyVtMjgz+6NdUHt2r@w>13Nar&_@1?_-t}WSDjgAJcH2IEDZ7(!IzDHG?uN@KVZ@Qc5XN+7N5BZqFHbo_Oj7wgJci>;W&mRcf!X`(N8mId6O&{};!UHH-1aG|Z#4su<e{N|&cH!kag)-FvZ@wrdx5yw;&r$Kw6WMK-Qqwmzmsg2JI}tP@Bg#4UgG%<Wbc>&+0-p5LkS-HQuUUfs66SX0?@Z=E9b_|~m^o~CJ-7YN5*<*Q-Im%dQm-q-#78@h@vwacahQE9fGVW)~`VqlH1CbP_s@m-8-QcP8^>;AX6j(t^OCV0`NuGzBvlliin)?By0Y%z?RS)JkARfM2;LQqX|7Z<MaHLJli6#{W_9IoehUqjNatt)HF6&z7<I<ZZrZa3TYy;o{AT&kMQHfzRfUFXwdD?BR862&Yl#5cRiXd2};zu?UO#of~r$XSUb>7V;m=Wc_^#I4Sz=@r!w_d*_%RL-mV>Q?iwrH|h=Hm<o$<6JMp>8`UYIu&TGSB^gKr-`52ur2e=CiB!eQ91Md9BNWF!x~ZPOq-LxOw5qqBd8G<8BNA*y0@_{m)rMpx@3PMJpAm8CtFA5W(udW>6DGP+0wmjpLv*;tn~xUrPf5Eq!A<y0Uo3b2?I0v$JCd+B={MpVRcn07}9LvY4LnWEo<7)ttM=_qb#095;CGB602oR6c7*&q-1ST$|5pa{GKc!L`GD|XiXNBQ6*AB8evGs1Z!#`!rr8Ph+q{4lL;j*7dB*Uoj$7(R-BDdHB#@2hU$YOEl!D$sKeP#rBIv%f!0zKPjWaRDU=#QoRm}A8bP6#UdIq(6$o~8bfmzbL1IB6flWzB9~I7}<E5+Ob6bKi1gSt$tVw7sOipq*6A4Dp{xZ=92qZ}(jQuKt;9DRdB=3qX>rsr=qT_*2r|MWE6VIe_z=5fRuM<=+g<fg<Z$;8k`J28scjvzB*gE<)ee4_G>vYX=t)!P(E7jjgCXhh2mPkcJ%bT)eR$jlj%3A3RoeO4nOtTDc6uEWFVAA{U$;wz)u|1xCPc3_@voLQ`FYdgliKhNqY6rWzNIB->GwW~D9GmMis&86qUuZIpdw;1;<E9o0)~?k_Be0qI@iiOF=GkR_akXDn_Ik6=vpLr=%~#7AP&`HyD6OkdJY>!`f4jAGaG%t^uitjD%WlbeHo)Av4Hsl&!qoBG4EtkzqL&H&cZyZlR(Ug;A{T7jTL0advBP(on`@)}ter398d_|UHrPU$uvm0J5YLle`H4ajlZeQ(XlY3S-U4yLBL^m#`4Rcp@Fa*$cRGC_U^rD04blopl4D_KeWvE|G4W6p$*cEPvZ^>H3Hx;5r-K6|`E+pf(*Xg;2Xf$N;y{l4V1A?$i{3icsy-$}NJgMhHR@>eXGq?@IzyfGr0ueQ`*<v{JIVa&N2dh4MC5@&!~;=CQZ9Xu%X~+i<7TLtS^m?eUg~nE@~c?u(q^-JI?w*jr|r6e5>4!KpIgWEDxV4wuIJj)-@Wqb&+4z3y25sZbL!Z)>;GPi4m2Syc1K2erHCp{5mDQmF(%NeAPNgck&p;ws6teEGAbwwqLnA3LImRZh%hinK*9tnP~ZVS_q#Whf|L>pCwRK`Z<H^x{j@;B2^yD~HpSY#{q8RTPoN@rVFjs$5&!mYMQ7{kLN1_$0stYriH`{rof56@J*Mm*?sHbkWmDFeHMft>1r|sFl)yp-DCi?o>?z0R+Q*Z(U7H0HG?+lbVAJ21b;25eXK!;ySc*4k-?rK|b1C3}uP_wwj3`U-<e5640vP+?fwDl96Caj`Re7j@FkET`Qk_@;M77khTf^s^Tkdg5p;*O2A~kRM64xXmA~LEzl&CyQ$S%tg0d>%<96%9J%{gzY>~~u~L~w9CAfoz0pV3H-0|r9@=`SS462@i&hXXde-*(&>JLcLybIf0JtiS)fkGc1Lm$`GVFPqnR^G)A>+|2u|<uki8?u+Cy32gqp0v8$%nhqO06!35Ppa1T=cDL60Ub}sMPTe{Gt2(84mw7kW%g@)j9b-1y+_i?z+uCt_JU$-SXc3FRCIRU&oQA}*F){=&fCI)w<ATW`0E5Ay0);An)%0dw-{<R=CAYeL-kNL5+P`+I>^<*PZqC`g=Jwg{?zi)w>1!<;E2m=&^Q<_M4%xu|Tx6;vtGW-Ji`Wm=PJ)i5hOlvkPPgjd1U<t5$u$dHWN2teO@Q>NlUM1IK|p3web~TZfD1;(M#F$g1VXC{%MS^rYmuMT09F<q2_>v1YZ8)-R3;vfDv89T&q$@8l@mzXkW3^Utg5DVN@wLiaj60r5{C^E02(kjc#sy@Y>-Sqz`#HSL1RD>B9SZ(Nrz+)1gmFKf5wjG>qLV`8!i3xm(3VsoWJYREv|2hc_8EU-qf;!Bae}XvoQ5^i%N-479j{E5@Co62tg>3T-mP=lg8R~?d;-#qRYGU)e``^QY^OE`k@21#4{nsS|VzaYzC3ftYlT}lxT#Y0rOA*ARLm(Lt=?YAgAHt1NIaPq53Wr89jzNi$s@`yMMl9Aoqi9cPztyh}HhyjBnlLDn<X?9fjd@le?Fi1k@tElf0K7Mv;b!Or-q8j~6$yJ8Qzu;iGWg{ObuX6?y9yM&f_yKdv4pJh2Y1yYYr2F*J4WZT8{cs^*|AHbe_VT0?^IF6k3~O6%#)sWg~%4pW(<R`{46Q-rp+99++b0Nd1_^f~qJ5heESUrB-xSVtb_FbmCM8eM*F-ymZ_Zs@xSUcK3RK^FYKH*mjF>KdrpB+&yu)7bGt!_fRM=XN(uEauo4){E3)R_S9HvZ4(8(VOls2da|Hg*->mTTK}XLiaU2HRCPBx`ioSNaak*N0M!5dK~(G65NFJKzI!2rToFA-=vO3`K@}uMJ@L&5{-g@^jOc>;(Ev5W0nDV<_*BlW)pnn3LoPkp)@)TvD9@f#0<PW;&35rsbP?y#4Q`rXlP&_)48A*gCNcqcGNt~bDmB~mo-Kl-4fuDvOPzkHkY+U--NeO=#ndnd~ir4%~~eZnSbMycoe(xiIY{NFjt52l^i;(d$lYqGKT7v=bl`M<A|;L`HLbEoj4Rz{eTy$Yl}NMWT_mj!w2i;E4=%22w~iOi{VR*!=!;&;(WxOuf1t4cwt8DY72*~_%U${)Yr2uTupF$<{3MIsvqk69hyz?06%x6crSy)9y*k>Rw_i*AZf6AP@5?fqn#{P?*wJ*F9_vXfNzf2WIp+#s2gd$O@JMD2HP9}?O8)M@M$kFsqs|B6}(<E`jj7|Rh&`}!=3`Sg(gI?1OFXI=J(*?4`@k}pbKfE$)^s%+fMJjp}$(uL1PZoNg$>iyN*cgm$vQ<V+5K_E(Es^W>Bm4sm{y^3TljZgF;_o0v`f+ghyGWa$>Aa7V-~=SYfV@!$K_q%<viQ4^m+!PwRwZx~9*aQk*tx)GKLwM|h~fioZqu*wzc_#;O>851eJGUy%lLDam;^n;3_Zv(R6oVQ`DgBX}Jk20!`Hx|Ih^9*b#>*D=98Soy9*u=FCq()cIhXosl{3%AS1Vz5TZOQ&Hhk4#>`wbYSbmklmMAN4$W>Q6_=%w5oJ40rV6`~M7VuS9Eeq-9t4IJGvAhlm+Ds7Zg0TSSYg9HEF&JBp`QCD(ACwCXvDfBK+3_pWFlVGp8c=h8_~7Lk?A9%_K;DN~L0Ciw(KBMTrXwGtU*9IR>9SXvvg4C_@L2=;qlSl+2Jy(Cf>E*!JjXvXhI54qV;zT>4qSS7(XlBlQ4spSfk7sONFk4Lb6HQ@K6ZJ~-t(bB5qlT&v=UhA|iSL~8zY>2v7cS4P&N}A(CR6CWDm+AI7+5Uu3s%W}7zl0Df3pIy2JC%e5uLW85#~)m_N}7K8DCEbG0;WP@EM&^X!cLg$)(W`lwYcC*x%8#JN@f#wpe=TF`=;O$!62YHg!wQX(GrEI1hF!5xC8Z?y-)2nP`8je<J;MjytE4=W{&p~URf^(g*9X0M2SMTs<uuGJ>Rxdd^b;x%UbI{%r=0`d#^OH53~-yqftvt1ASnD*bfXsn)o9zK5`w5Y5*`P7MO-+l_-{VGTv%w=FvR(5m>1K>F%0*P+A^{rLe3NglI@=fp&2-Nmz3yI=G_im@p{AHw>=N-W&Ai#2z9eOM-6*IhG!cE>OWB)R7Cc$CUy$WOEd>D_RDoHp<%5Xj4JHTL!tVR&z;}uwNRtSL&+Ogd+QWCf}E{N_{5#nwO@YYcPIk3Y|qU{GSY1MP~3fd7qOPz=%L@oY*JKyApQ%BP8wpdHit8y%NNVOvvBKQ!J+TiDxlNJxM^?O-<OEwWa#UZGAOFpeQIgub}#oT>`-055+MylUhaZ5G!SYkASaE-zpQojL3K2qdN9dgxyI{%FoaPjpg~xqGnb5>lCpo{<Z0)3c+xm8xnj_AowD{fC^=s_5gd2EV?F_J>Gq7@cvDsoi}N%r6xO+bdsG7IqQ=odjjIndn%YK&81nAz&xv=l#4LiY{693BMcYi_Q>8PQ9K)vgo7AFwfXyj*NYSDnm~?Pts($sMK2w0Vxg(j|ClR0uLB=Jj{HqkIm{m%`rzYfg-}p))?b>_#~<(MR^RdbmqEt%O$S4NMCUJPnko~NJDT|tIU!aU6o4W*Hlw&v5dTGQQpS)Lp9<Axki)%I9qk5NxfVu+*l7Sc51B(b5X!bk*Z&y%AvkLFKq&|0CNH3bucth_UQLvmJQh@vre{`jmk`#_rVk2$SU@(tH@tQri>xcuy6zHyAPjip0A89BAdaprNoIgJArF<58o~3t3$}||m;-3lci3x~_Dc+a(f-*}xuLF2KaU>V?L7C7>NB4@`&}8uB5EgnCtBC5jSEjgmf!e~tLoZZ_y^F#(y_kVL{;^gNS~1p-%V!{w7uW5?lHly1L@{_sBY&zr?KBs0KKtFFmwuq13)OQh^o#m%7X$zFmyH26dxEdm0d>6MjaPo6>UP15e01Z?8m`f_LHCkBAed_g?Nw?{9>e?-;EHwxj(WVt5)`Zr_SoLP8bdAubO#<Zz=EQTU3b0J+}uX)ej)i@_^mg#+GgA6|e}-Qc=-IxHK#EZJt#W$Sy?a?TzT=kU{q=^0iXDb>r9DW&f}>S!=;}jVSS#&0D^0nj&8s8dpHRWgcHh>A5d>y<?{oA)Q<R^DYwtD39H++I)|M?c}?_W1)oXk~S+=Pp(__m$jmrqy)yhP(-L3?~a4fos2`^2oK>{SGgXY^?YXkZbGHrYmsuT+P_@3K_%J+iytK}_@g-3vlHPL;@8<Y<QqZ<nYDB}vVc%YWP#dKQB_Hgp`L6_lr-pHN}cla3(OuhC%ABPSUUEptKub^4#*)&YXf?l?zwAldlsQY<5_ILOLS4!3@9I>m4+It*Nzn_FpFLbJ^-(UGBt+;0R}SBf~RKH{pUfB7my6lD34*HChKmTS;eyc;4wn!2oVUvFv~ts2gExN!-N{Uph?H}?QY+fjZOo{vyV<G7pm@AB9_81c2c%A_!$nSd%CORlCY#gfNLztb04G?j4iArxsyO$8inuHq?#~*xEBtr39<6(VoSb{BUz={<KCl3Fli-r=_R5Uq{m0oPvaah&#yY=Dz#*}Q3cqtoj2gfu*`6P*F`>Kwy01DYs>QgLBv>IW>ivval`Z<7TsAr)4w_PUvohLY`0kKLE<$fAZFcI514&I0^v^;lh$N16f&K&lrzB!H$uZGmnk;D3^O;G8Lj96k(u2$ed{Tq?Kn0Bq3eXx+hLU9R6ney;4eyTERTs88hFnYlW?<tAP;JBuD+_k)FO$qvgZZ@8UY%k%(@(b<K|O0GL-z+z|hA-yUIG@9_Mqr;E8<bKQEf7^k6)(<x0Q^o&b*m5veYHNA_;4O}e&oqFXD3DH&BFoDx5+PG%i;Y<`jhu))~+mvUo<GdpPLfe_(}Z|i9(tU;_Z%eDN&zJVkK%5=YEZwc?`_W;ensecvr3jzF)3)nOl>RH7lnVm5zlued`a<oxBC(Mlkr(7`~V;LuQeho_W0qC})0*WoP&*!T)U0E=HwAg?>se{w>No$`6IBjE=N6)sVktK7EFAX;G`6wH!1!A1<hj27Rri<-kPvE@OBzeLX0OOpQTx$svosOm<OS3=&$V=Xc$F-71Nl+1x`fcq>k(=PDQ-G#XfCek!bbU>|5AKOf@W-*io$XO!k!o=paQ`t<e6K0+#Gbq_kPsV|Al!GtTgq|~icyqxh$OI!$L>LlB>-oH5#?kf9%q024B52S`yoKDlWrCCQ=NqLT*eJisszy8g@Bf1XH=*{vLW6Kozc9&w(&$|UzOZ6tzzEIEFw^e!#-WRtVFz7B+RBu6w~*wX!VGNJ`zUVgBP!2&5j%T)X<*p-G!u4aH=bnLya`m777|7V#P#=?C2{<ip4S(v@zA^FCb8%r#0!vg6#HRX6Y<s&qA0prO7`1V#%^$!PzQt?Lxu7t{pnZ5o8?^WEnf_c4#?^W918x#If>taX2PD1s#K90hINDV;R}8Gm?8u#2&+njN^GMq4n75m@g?apR5mGx~-PUPHK>x$#wc429M(qut?xpV`$l1TsxvCBH5!D5)U~MsBahkxWI)$;f$T%6QAf$MY#;0E?}DeA@Gz8(^Ep7-QbT@M~c1;qo8xrg6+mvYipIAEZ8nNH#M?OyWMh=9R*S5FNWL7tWq>uknXd&jpT|k`ZKqvg~ePvs}gBODPnzy(J<h@(I&{LME`>hcE!eGX0R%pg!WR8?KVQtB=IO+0X6&5RCB6~-D;V(r+4A{T`zw=G_X>6p`k5Bz-o-kJqE-3aTfjK8wv;<WuWq?uWI#ha*>3R#rb^ffOBlJS3vIlp0)yD#46?%X~sGJqpV*VHZX8lN_IGtD8x=P!Z;>il&@(H+U!TIBV#J`*I@A4@KvA!;}c!$Cuok|qD~`WQKv)vVv6r8?-U2@KFg;i6r?wRcdj1z(A^J5*k_Ula|S~ja@7LygUE7KJ9=oJ=pz<Nt_w)n;EAyeS;HcRM$DjrH}ct8Tgh@Ed8JAjW8|nlfxsG*QV4t*E&V%IL^BCRr<rnHQ8@8-NR%06g6_AWZfW?dh!8cYIZX&fWX%yRRqA*a(F|#d4Rn%lTb2gFzmonxk-WOH3QVeWw@=)e3w!)6C`!nJe(_e(Uq8?kh|C6?+#pW?Jz^DEflyF$GONL)xmR40AU+E`nTG)_mX+Z%U6H!5V8q{J2L)m$0s=@*cABKrSw(!9mhp5y12(^u5@}VT{@Km=Pr_28)EyYf3`5~7JR+F8C}c`$PFoJG>a}!NE@V!eczEY9W?ZPw_oIS~3lQ)u5)ruOB5|Q*Je3S24#&lDOjo@%95Px87^UzX@dG^wMhOzf%&0?lsuhH5>0(2^xA9fW0aM3Z4u3jzmh(MWCV3dmVh_X$)>}5aS+Xjqa4SWNI(GYGvfFLV!*0T{EdIDF;iAE^5<35eA`#S}-!N-SH-nWA@&#*GcAv8=@N}!rT`_LK-PN8WMld<te=xxdgIc^J%XOi*;#zhKFmOck#0eqYEGh7<CULNWu%W{&oa55jp2y<$^w#W$2d$-3$$ve{Uc6dn$j)zWKZ<cejVc3gVXnzBr@>j4xM*^LmCeA==YSJHzC4_d<L8ej0rlv?aD)h`SLMS3?L~P!u-Z__G?8dx0D?Uz2bTjH^ElyLJp1nBB^y5splY*q5s6WhFTNgvg$K#-IuPlPystCa-X#?pz{^`|9`xc}IZp=x1WO>-kCICZioF-Xhr|ivZdP|7B0%|<l6aSXVm)vVKiTy@=wBR6MVw4Ip{?BIM^tp~l$+ShAwX;7cFRxhAh+HDq;;`1HL=L)Z7w&YtU#G@Ho46f&VYF6j(V=k`cJ^ycL>ye9_=U2^;_*Zu(=|pFWUexhm&F37}}eePu;zMNW9cUD7kpiK%g@&`?rhp$echK#nI^vyO}hDyFf#qT>S@Ez13ix0i&JV2B_LgWgi+Dc!=BxOT1>J=V+@Lk3IiC>rXm-lpWQ4@?(w;!pZO)Alw%526gH$(Glh7V1<d)Al>BbO9wD;fMIJ`i;~DWnSjYG9o&LO-Uq!lTIc8;^RbI$jcf@CLc5|gT;{Eb57a=ZU=oHNuI^WR9<&6Hc_6=Zj<=*t0%|pFh?tk0!@9QrTKcYqZa|FXP3GPszN^>6^QS-61i1=OO19LKOhHx%y0Ps2eyonCRR>ca=g*h7_fw&4hjw3PAmzjWvLNpT5??dR9M1#yOsBW*l4JJr5CRqAXoYU9a%+mK;2Go@;hbom0is5f#3h7ryGRl%(Bgzb^s=L6DiLc)n+j1(6?87=g>WLQjc%x3%P}@s=+#mg@a-|7MqX#N>+x^FzjN4_?6xu{g?=HbVaTKqScB0(l<|0wSA_iGK9n5QutNn?rE6zu02|_x<7k(SBp!5SY@&8N;Uy>l!;lPEK|0{BOcmowTAE(gl*9cCCbN&jWYsJAR49Ya7+#euimIrm9E%UI7izWVXTM1SCC=HUjt-4CJ77){dzM5UWv4ml;`E*H&S8*zqC#(|#;|o<C@O>LjP!J3oz0Qgj*I|oXg8*|;@8?7Lz!G09&;cx`lLt#*RWq|*ZpPv<7y2>9hxpBY)Nx4l_AMA0w9IV`#(m6Y*a)jy7f^Qf>nEYY)c65ADybN2qKu3>e_#s{*+y!M#f*V!a3sMuTzZG=q0)mwTenzf;D)<)9cE<rF*uq2D<n9jG@yphH>?>L=amx0!7XQ;ffltnF-0na~Y4Egra*ppv0s(xv?9^7jO-lnurt~OIOj<))orNRjh-;Vz@l``f;5D)mvaod<sFxQeatV%gj1gB^L}IpyolW&h{j-!VcB>)0u!Sva7MB3GdH&#AsGPuR<t{7c#fnd=?+45~4I*tY*ziB55C&3Rj>^HH#NcDZ^V~H5$#?V!kAL*Oj70d9>F~5_;8%%tl>5n%95fG-wCVG2)7)QgF+P|N9V%<T0@EOx4z6-Fk7MIQzd?n=cXuJ&S;gq%D4@pu-A&Eqa|=RJwUa0V)$)l;qN&Ud=a}|BlS_<o#^kYmXayfXQSo0&D6o!&o4tQ)3pK1iU(_h0Rg37`aPyS)>hpX{LM%7a1iqQKcQNf(KW<FXbsP`Lok-@gba0Z9iR&I;GH=P9k5WOqkW4N5%X}r57)#q%pu6wNm}buzK5APaR+I_v6G6Ub@SS1{%WjB~j$ovs^Z#u@d(SAgg?JES~RS*1YTZiJ9f;p9&clCRWc2oQ+sOqiY+UqLO=8$brCLr>90d9&|P13nVD}HOkCNk^{`{))G~0axixuxxVqHL4eteUUZLennNJ$ePr<bm8XM&!84x`3J#iY>K1Ap?(?0m1=QL<iC9I4Y;pRbzWW!G0aYfCRD{Y6X2zvX#yoRTUO!<LTV6zDSyA>$9``kTyr${<N=5_`znKG4{_U6(S=g*#-rs!v8+TF!2hwv{D9rrJ;|A!FIx9p3rLt2Z^t_QFRB3}NOyd$``Kn=tmuA2X=3s|`i#Onlv+4gM70m^^j#ac+1Mh$pWTM58&ML9v1~~!$>v9A}zLCnqq0dWQs?Ll^c1Qv#s7s;tBp{8{&~9!ERL&8TJ|d&Zy9JC+d3U?kvzcPIa-3DmVK*b`7>Lvu(&cvCjf|!krBuV3q(pw~wO_iia`t1ZqCQ7|_1-Dc;u?55nPR~z*q7yhK?Dd;9v}v6!$lYC4?^MvNM4HYr(02XQVvMX0-8=1eCA&zA<Wl>AYRUq=gQdGWjJ(X+Gq(W+DeZQLMF&zsf$G*X{&SQIozb-=99`(h#l!=PHPNh{wO*~AgIW7V9+Q0-@blZ7&@RKFRCyCA{LTgamADYJ9Hh;1%q-letEsax??bEStG}#>pqNww~8rz@`b^oa;p>zI0PeW9QiHb_$DXv=I{b^oPA(WDkXU5>rtl;D-HtPeKUoV9I)NSTe`(cLtvWROn>T)T0rnb0Rpi=J2Ex!X#85o*pgstoaP3(RupuP_2&AqgGD(iWWH(bJ%7M=UMBo@ar}RSGhXyf{(wxWA~2d};_W0?e-QK!wY^Q5PYcM<1I{=|=7=ALFlsJu8;Hc^1|jg^R&|L5D^8Id%kZCrBo_K7K>W=%kX@jpm|zEslCu!wMAe+lzN6pcS^|o}DJkeZ{DM0BQeR*ND1FJ08Sz0(j`YYjzRR57jGD3hp#Vs<(n4H<Y9*8w`W?StSq|6{tvq!H2dsQ~uPk;aXuH{jG?iz<!!2VG`&v-5{K4ZMGqE2)LxIgG#@vP=aXN$>b%zf=Vry_+z85VFMe}dsDcJor%7;E~c|~`H&c^@wGPvUf0yQE0(R}6M<F#p87~pQd__wA(jxmntWX%PBY*d1Iz>dWP69FqwSubJNHO)1{KI^X_A9{bJ6-4R+r?@rjV?)mJpaIhH52j>=WiHkA+zGPAmk&CQ`d$YwmB@rT+B|3sr|>nA^Ce1lo_Rc~36>o&VTocUzC!G|gLKl%9Fl(;;I)CKgzZY4!v;-~XqsSi`@bUh<CiupaQb8;xw5}DI$+*^8cA?CJ=f2Y8AEY25_}2On%wyhbR9zXxXS;KORx7rC;+HGO*!(R^W}BaTf|-~ZDPJWiTcooM3@ZB*jgWS8Ui94vv<MS_ZPO6e#flaB`d2~z=S3Tend2`B{3OAi}Hft2x|R$qFBtjYh4eaNOXR{A*eA(pPcnmtS_jF)Muh(1Ht}Uc!eRZ)tA2Wvg456d$FDgzC+zlvO#2MsTso&kul{D#_D7+R|wiXQU)Md3=WE@RNTqQ+=+fvErf0yP^*>sz?n1}Z3=^}nrm%NirU`r-4{b}|9*hM&<VM}tg;UpV`>=ktSYHdUaHVT9xw(|`{Nv25E5w^gmGp5fk=XNAQ1u;>t>RNEe1}>FuKkt1rP+~HG*zVg!GWa)xL+p7^|a#EY<&@{+sB3>8I-K3Q6k0R=(R?XSs>Xl%?qxA>qVZ$k1Z48E?8m_6umKCZ*@y^seq{0Pg){2D;U2PQ(Ez6zJ63IHms)QGzDVUk{|-=cynLQcAjQL%+Sjn`KQsWE2|u#rMQ|1#p$r4a{K`kWwL%08rta1D}AZ6{-1q575gZ{kEh_n!M%aBIg#~bINM+$CGBV`(0EbNVm!1W27;7TsAXE8;Etn3hu*AHD{IJW`9jq)H>0CH3*k&`U{hXa?OlaDa8}9WsihT=%f>yp|{3!opGt<1OE52?UEaHd3pk!a67hofr*5*8S3zx!=PgOG(i&b%AT_)9|DEhcMAma$k5{AMK_n?D9Ivi6%B+>*0DlUN2-~pym0a%|MaPTHt-10m$yO3@8&Wjt#qrq#HZyQ9+p<ztqqkC_?JV{QPGaQ(>n78%^TdhL-}#WFZ*ylF#UKFSMpYcvOb{SZh-B76<-$_;ksDziSq`ZHE+7@ap!{x+38RZ9NNI1`B~K)hw|58vrqbTL+lQ<OFq)B%@*$(TNf^=r`M5OI2+6}4a}k4k6LL+olFCV66RW(Lr@asmTYgrWD13k9<ZLT2jC__7s#peQUB_o`@8bsG5nC+N>W0`O$ynr3B{TzPJzv$3$uR$nY%|NbRTzxTRvo^T-!S8ZR!u3x{}32Qh?pEoP0=x@77%&jN9(LmciJtV{O(a(~YD#KU0lQ?;gcLJBlAldC59PT6%tJg<-0`;UOHB2}9C=$pQ1`TnHew!JFgs(`!YWUnzqT7ht@rQj+y6;0|~P<dakzIF*{+i2<hVPV)X1hXQ__w#xn77$IGEovJO7G0kFj!=o^xn6TWj<gL%+Sbu@M?6F~=r6a=h7w1vt+(5LE_k4wJic291oOl-eQUAuViZE8&h?hcj6uK0$t=t^QjJX~;Mp@u?3-vBwr)i_NLN)5w1H<fbN|jGN{_@xVP`S;;N~cHjPW0onU!_+y*?|))+P6}s3;Zx2d-35|?28IVa&y62nvb0%MtkI=#gqCN15!;SuZ%wDwK{TWNM4H5Q<vT`JB8(OaBxfNGKg>tRkNU?t`sEdW^i$l6^RG<dZzy1y;qi39E(TYMk<0Etkxb5di?nZUaS3$0i?v(43xiV>>8Zv9<kjBJL$GT(t7usaDOIUV>7(G75+N;pItVXZEi68RK{$&@Oj!c&Wd%flVTtn3n5Z6OC&??2_ho2Rp`{nFeP~bYj&wa;v~}yx-1G`$yE1Sj19d1xG>s&R;pKoQ-oV170xGsTr6RFeDiv8JJUiISgJsz>*A=`&7uQFut7etrzo-m=m;6uC;6&B%V_*Bgih_RJ0i{O^=w^Dq(biohjC_lUQ^+rmr3Zpmvah#Ethia9WJ*y*M~(|aGB3U)%*Z^ve<?y+H@Kp^#K?Y`ie>UxG0q5q)#y}O@0Mt$pK7Wgn1ZBK*Z`WLsBsFLxj7d%?@RG#3Q)g(^S7y!z2<SyNDwjNm(&nl(b!u#7*9ysi-1Ky&+>RllNy)H6$i-tlh;dIWL=$3#<*wG?Ya)=-o`}yZw9L{#zqSd9AqP;<JFaj@YZbHEK<mdVLKBM@W0T&@cukD8?wY(A>BR{Hjqb`H~S~ftEPTSIB%<<if3@I8o^*Lj*IYP1#BN$w_$%wj1k7n-8j+nN~RZ6v+W{Fa{BtiRsKm$*@0{3cO9;LM@*#BZSJ^3=2R-@J1#ugm|JdC@p0^)H!3=<>mJ?rFszbOU7f3Ra8sdXQ|<io?h63E&kNZe5>)ui*mff$8?@NFot2;gJW$`Fc`{<tmcF@AhsADB;}oH8y1)DJ9W(uWWYsm`^8AvdxvMJcUu1||H?(iC6ZYXF^<lmR$%Na?oB%)&7%txTHSjO6~mv*a|PEB7zU9BG`hdPHNO58X-cKkyoA?Q91*m`iX_=%UeBAmG_uTAP~|E&%fr-OCi@VPOV$u`haT2aMot}*)$;vf_cK^;c{g8+`;4oul_rmBhWP?T-?hhUp!T)Q0zTfgt+f%NkUoCkxB$+F`CbUkNKMA4>L1<J|A<Rr9V`8)B6Nn=k1IQds~t3j*CSPlemi}_)}EaF$O`w^#3ejS{dz$K^ZEOmI3LhV$sAsevDZiO7Hy)C*pkV*X6qT%3hT>%1z?{j9R!FPZ3hX#xv88Ci4I?Q_^(M586cY+|G)&OB8aOwH=r-;;<bTxNTQd4Mvf2FH%mg>)Ty$?87%!+C;%omXO5Jd9^$b*hV%&&495LyUE#(OG#0e=J9b)LIj)U6eX-w!!709?CLl`Os6}~V3ELjMivkp=#V{f21rxerCdY0_zGc8|Iv#0>Oxa`zs}GTnl(28aHJjj}%HfL&=SrMx1eUnV3wYibn8w5#A_=G6=$v<CCz1(OX*m!deU!Ygq^gTT0s$P&YzO*ji<Un#y^po)gY!*+oka9&l{h0)lg}yT2_+x0;Zz25-Kd9JBgQ(PmPJ#LJbjPE2>!IT`DE#9Y+bn1kJopZH3gG8y$|!tz4|o_=SrKXL-nZRS8jJNG1B@(MeN#0>W)LOy<sz~%6MJ8aJi*oj24;d`T(`E3-oJ-6C^_9Xuw%LqDvViK%GN4ldi_i&1%V8eY_Pqg8^-M1vj&{a(W;W_si1aS|woe>mjsMmb-V<nmG=A!~uJ&V#~^(k86C~LbQ1I7YVZYorw0pfR&2vxy{wvGmI+^G{ljXN297}ZAp?9)-A`cEE+F*EH&1XP-k4$xQJA19RFF$PQ(t|;!ksXqGi`vxyL|UamYw0O!+TjbVs)YUdmh_0}S1LPuZg5tt2hlSj1b4?nHBVSDkM;@lw}~3#TlwPB&{<NABqolL4{SH4SEli@AdA_8?&dc@?!^e|G-{z>t-wmMZmwZ2(Q?tHoF@^kD4wqgg!NcwIW`2}K;phK!u{qayvovIuB9iyga5xxlcxI0ruv9hh`Av<?fe1TPdZ#Y)83v?EchVPe*vk)(;MAaqeRNdLhgVn+^{G${zIYbq4bzt>lIdS)=olwoj>a_I$eXhJR;uu1+?E5iR$KcylHXQy*YXx27bWQQwFXzrJvxIBt~Y|bnIlPk1PauNNHQ@~ucAXS&SF47}|G3PeNbJC&uXoT2L26CLDCIO(mk~F(&<xjgjbSg*9=<$dbl`ZiS|D(<bj!U0<<aD6ZS5+VtOIr`$N|xtLEuk7HVP!^iZs^=S-&~Nq>ap}(L>y6ndX?6D(sg;mB}R{m^tTXzQCu>EBGnyZCeu#uFJZq?eoTu015Q!3E-Z9q4sht*((sr;(&=|}$Ih>pH-a|lUUn*j;R6{TKDDkCO%g3?YP978rO345jKXwD!a(IlUdeIlQW)g?KPC~~yglv0EOR;g2#b*J&H6Mvp9YE)R*Rf}Wo0qnO^^r+&T_|744VOa(_azMC{r>BONy#y1{S{5OY`y^Y#7CNT|s=8n@;7fd~tVgkq#&?`2zK|CN|e=fY&KS2O|j=OlHU1%CfbP2kc&)6}ua|%Mx_~baiDstjfq4q{2%i#&aQtbpa=9p|yo1?w=9OBSI{|at#Q@mD@o7VvqeG6k+_F7B)jp<@n3Wo}6e|nIL3+I^jC3Z@oru(2KGF>A;v)H&<{UgqW&_Ok3*m7DXYQD6x;ID$$(YamB?~aMnVpCVq8sDje28KZO~Y&~mfoJ_!ItkN5vtJA9rDOm*od3@mJCr#!qzUCbsew<DL-2)GsvO3~%A(lzr1k!WDrAV%=3oHju|u10J13oB-3eiP&gPJr~5?0ko3IzfwA&h*d-Rq^CKVpw-L+}fUfZ%SVLdxQkE-bFjC`=6!nI7K1-5g^;DmI_Xb&LTTwN_M|G9&W?_rEUOg@dTy50(E$3_fbZ48&i)cKKPdwb<XpGy<T$JV5SSX#B5LLvrjH<7+DyHGnj-&DbDz3+z)}20`@9HRa1Bd(YJj|quMEqvDj<Tb%0N6ka^nWBDyQfMQsKxEC)NAJBhL-6Y?e{VH=gJGyzxFdlx|18Ee=ock6HF;hTN825`N#WvX@|4cWm^XYzrR5AC&&g#E9|8QmLyS*=KI8zkZ3d?>wDQHB0b5#F#M?7ryZo>qbbNCp*AG(W=?^k<Z(izyOoPDTK~nR-qex;%6^adS3uc#gA78(m5y$puL<dv{3wWa$}m1Zt4CK#n4r`RB=#ag!DAgO$~4cRe>2c60j8Kh{0sedtAD^SVfFKPnO5?vL!31}>Z~+ki!=0lMpyGYBxyG!czJ9l7Z%O~3^1F7~wGYH(d?%1HYBE-D&Pb)}q6gjrFTIKc^^+<9=}z!yps_R@al;*rw#tv6I^Q&hR5=_N}g!poRQ+lG3sNgY0yE^&fLK(*JTR_?3oB7wJB@Zxsf%2{7txs&+^=^+-|JN=m!qssnaZf|$TdNjrI?IS&o8>MQ|ewnB&a+3u@@}5PvLn5nvwzq_yBV66Gg&0<4MSnq_)Qe<_1qIU8jLb`So*#;H6I1$PFV64%s$!3HAbT=g7xf1{REio`(j)Q|KSOx&O_#`7v~UhJn>g+Q-)E0HaAm&Z3hzgP*dubAZ!v#ilE_iX4<2RE&?$gbq}DqC)0r*-%C|6N51_pO76Wu1;I4~=q=1gk&HoJ~u{f9~0I}h6+7eCee_IiF8Z)|?c1+%v5G(J1%(}+XfWUX<bgcq_Q_ntJuBtcnQLnhVNU6m>;Q74R=Ge|xt`_)%pel0u3VgNmBn_lNftn;S>Y6sF$tfg6e@X$xe=6E!wL<lYa8EE{x%E8f0<)T@RaQu=C*B|C=6DRg>2Av4;mZXI$8rWxDciBn8cDD@&kT`<jG^1?HF>F`OH(a9J*fxRQC^VnVYXzdM@K(4G8m4+^ZG0P5;UiLfXzIqh$DaX5A>w*yq73QbK&Lqb)5!@ihehoXKPpf;9?i#?Q}E00}??EZ5tnQkNU;5y06+uKxsl{MoFA|bh1f~zj3(qJ1%{KtQ^ogi98g5%9eM9j0-J%b_Nj1SQ9)J<oAijF&DYkCRH!?g5lQ+x)V<ViETw~E%eJ0!X)E@=CT55-R!yAYq3mAkt-?N%<DPe{}yHgIhj5#=uh>Y+chz2<D>)IJ7cg_fMfWjZevSU9d8?OJJ3+D;z!D;HYE;}t3M*oUv&Gzkk|)xA27X}BVb!x&+exFiOb+X2q*7Vm#P|F!Pks;StJKhC(sC<J#8sYZtRkd)9WEj>F8en73Js;RU*Lg2M5OgP{9LMWlMDjHqV+0?j1$~{1yh9YyIYXTtgF)?o5x0uq<JT!4~#tIO`;{YI(4ai2x-HN^r73A$IM*a2&m&_Yo!R8#Amz^-!mWBSW1IA;7haw!!KdN>M;Jc|COLUs>c-0D2TWi5(-Z1raMw7YJ-Aa1lAn^AC<5C-pWIq&ZtIy*A|&OY?|7%#P}xOeZKv_D5W(^-_I6f<)Cq9hl)J+5|@Q=6L`bfwMfkd@n3)DJZ)=n^EdV_GP0pP(<%#;L>6tT={`}&m&fZ+)oXU7uVoi75_`pIJO+=MAS(qnkF!1jsO2JuVHL%>ki0Ze$>$b`iI~cKoDz+IsiZs0KnZi^pwAP289!%sO(C%5h@r!#thsaJfLKR=#s9QwQBBeKD)WfBvVQ$rQEJU%JJU-0Ehrk0bc=P0eAuX+P-u5FXuxj!u==-4QGPFA`>so2whg}?{y!tGdoxQ_kJ27(Y~selAy`>`d;<_UYOaho{v>QA`pi~D;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow<%mfQI82tbD_F=N!6!&sSZgmI$gcap6ovWlM6!{pm|>`?BR`gWt5@H><0@Hg#(vsBXSwFipfJrc$)sHht=z>Ner)ce-{mIwSVz8bS~$kvBf?fBl~4^Yf>?mG3WT`9X(?VPeIl+>bRYJAcmyyWK79ub}>y;%F*jcG*y9F2ykTT)Ku3{x)~_cCAo%1M~@vo@Pain4mD1iOWJ$nM_==ECX@DGOR)~A(4z|rE>k{4Z_ve&dsfUw|;iqpx@`S@nBr17Qi5b6@XPRh_+3_sz@Om7a<a)1{!HF;?g&B-&s2~chlQG|Md5|?`6I!L;rqXy?^ZsRW<qu__ziIZ4ByB4|^!2!&oR07&gt1A>7t~*L{hq?D32!th?-VN^@PQmrM5b-hB7ue)j(;xoW9s5hbu}L!o<BD3FryxpsZd>Yw=>oq>R{bM=QX8IJrqb>D5x?O3?Ph<_hpg{z74Q|H*9bFHCKl;8oUGVJ44AlB97G34jRuGR6|$FBRINT;I$3Ijn^Fj0a<lz<afh3V<sooli?{c!2PC5sofi5;OORee==dEslmU+4j<(78NwvBV7f=ew`Y@4fL6LFZ&J2#k`HTuSP)dj4v<a=%z{9{(xB*X!)i-yck!pe86XjYPz>Ury*4w&ptcJXhZ(=|V>%psEQnsGLHKdJYDw$gs$lR@xu3!gY6c-evU=DU&l%fk9*%P9|1-h4L15ZP(AeUAwQ``+j|900Sx$vrCMs`;_MvK3{#_;HvVv+W=WOy{8R8Tp|icu2}wMx;8&&>eLmXvTLVn$H${EiA{{)ZSS2F+W2_H#uAe;#0y6Qfo0nDH7}Du7o=cu-K2tZ$-ILQR!$XksoSQ!W8$S1X1i}oTax>+zo$^d!iT8T!O$>IUxie}CZmwhbqcpfpb+Te!+ZkfqQP8VyVsvvHZG(%&NuZr)KONa|0s+mHgwNHe+|MErZyBC28sw74g3h#d#)+;{)}tgYCpvj*rKALaQZ0_x=!}LT%{aV1e*D&j0Pe~kl@cQ-IFdbG}V|`yQd-+kzJyNgGu)`*p*=zO~#3vZ}^=0UTV+4p}4RK*hL~jXxejz3qzvP$0K|cu9UK<a4Hy0!~_jR`E}JTy_2CUh>HL9^$vyMtE4iR1O<kn!VSK3rY=fHWwBZ?t>&Pnl@<qsC9&2DiI%OjM5sz)WUaQ==!$=_cEV+sJ)shju9^SIu=hos?#pI^qNt;E<tENuI#+!NyL+K~J(6J|^dXT(7fNlU0)+P!nfuNQ&54{q)`~QVo*F7xCds71VKp4sp(hU7nKU?%9J+dV;8ZOEKn)Khsu`08OY_0fXr4x`mO>`#P?`V$TFc@XX-FEW;}mi@g&s^H2UAERO-hnaNcC|jO-!H8Po6xQ$)mLcP7kI|ll+@VObs6ZE~<>fLO>!Sa<Wbu?SaWMX?z?`4<-lG=~QJ*OdF>M2Z{51U<$y(q-BUgql}mj{z(T67Luss251(VM%GXfeJ*r76le_}6xnE$3A4j7vZxC#pa6mi7%Z41U}X|(08Ex)sLWFN$n+6;SRWtp!|F8HY%ns+g{Bli6nfBbP;xMFL80V8f`Q2{Ffz+Ug9HOC&n2yg1{E?>Sq<Z&qoZS_BNKTviRA%_C@N0_NHpqnJ~|*E9UveTNCon%O<@a>ktKhFxA)s&^WJvq@7soeFd7w1oC(Z?PpN}(IMs&&dqO-UQer#|$M|*_u3<C=yJYTlyS~5KASsy5J*Smc`?S((R!g7(V?CY<4j=sP2VlSpkEda4ZqL^TFBr|H^N~D%LAWR=%)*7LZZG|qVVM61wPLtX%II(r7z&Dn=6Yrfi07;{(T>M4gaZHs0OO(nC>V>!;xegFRaz?_OdW4Ma_T}Vc0P?eCuNZ36+>4p(ScYvU<{iTGMUCG4_|(Zp>_=>>++Xbfp6&SQACe;Df@~Y@f!9t6S5maD4lfN%?&p7C=WE*cwk=wTaiNT144x2N6BRU!U9FVfJ&OcumUD$Lrhyk3?n3$tZ8_%o+=oeAViQI{EAY|kWPR#W!W@8@u(#@iHR$$cfu$OUJJi*Sfo<n-q2tQY9RDd!lN=nsf1;L8HjPkA1Ek4WYAbnoxQ`<s{+h`WDr~pQkEO>!d5h824#q(fhf$0Z-xX;j1j@KIAEy!L5k<-ndIgNpU1~^LXD6CK!dmYE*C`0k~Cb~rubB8$@SXeWi)%~?tvAH08CKRctFtT$tWt;(+Y-cQV(mexzICj&5GZwIEZ1Q!J)b2&<Vvn>2#eDQd|!z>Ytvcnl6wP0@j2Bj!6zt>H&c6cH%Q*;JD*?G7y^tw=9Yg`FS^V*<(yjmyjI|8Ajmasjtfx2=K3*=YZ|h=^az{qY{>AU3(b~U_E<(D*H(RAvkMdL>N7xY(SBU_kgQabR!gJb{^pvb@Ak$HS-cwvS$ZrDmI$>XRF8X=ml7zk`XbCmdM{~uM_4Z7k@?p9%0bv*6zh7El%$>+9*q0otP6>8)$Tm1_6Mx5Iv{8n%(HqvM%!ydfg&pM|EU#3*${CnxG=Zry$o&wRNs8tZN^D$=xEa&$MyIBnCYwr3l6F(v5QM7zUNCded-_qtz?2L^SOtH3T$T5;9*KoX*r+*wRUYMd~Mc+<VqF8muc6Kfo4JM7)xg(No!qK$D0deQ?NV=^DK(m6vj|HNBTLN(DZS8IyKj!7YpsJO;=blmfH8zqlnuJOxjO^q#09h0jTMh9(TUP6_6veP`_3_J(31_lRh<-j+#{L_`TPa1kZuadaTb6zUYznd(40QIlPfwSm<4SJmu%$+9kq2!yPn8+t5|F01Rc^%517RI%2^Bmka=zEmdaEdXs@5s@`D+~VE)E>mhw&hQu_<<Io~Q;sBwL&FN!p~_cGj2(}s9urcM5)P@M2^Sr4pV{CVq(?cqyYR%x0~Vm9YDGtnTx{b*Y+4EBzgF#>_tUskiI#C(Fv#s|H|g1m#f|(pTIovpC+=K^gDRCWffbbxl1tHcPF%5p!o|qUvpl!-*KLX&<4Wo3?ZttS={+^@pW9KkFt^43wxIGB&O<^|n!)5t*fKvIUZiK6i3W$N8Z7C2eud#}n_MYoy_xEnPPI(L**PD8SXSf~JO3wpqeYWB6Vfn<a0%?P*Rw`m&))C`B<9(1WUhe9+)&i@RY7j5<@H&i<=i6WpQa<15kgHpe&oaVdr0jD8;Ce$0f3#)=aXe)UO3ErFTzH>G!%dbbzR*ySJt;yXv=8G@D|sJtE>IKeAM6eS4AH3Ac^gj^||mu%)aEjFpLaAE2B*vxD#lEtm(P)akD!}tz`xtMc!ZZFGs_v>~#d+1nym#xg>DisY5bvmW2#eWv#UeW@vSqH8TC5Ij6r1Wx<5feK#l&vyk0X*%ySjRm(Iy%jrFoEk}zmFPzn<alBVyI~ylH-=jDRGhbzbZ%o$pzQ#cJVyD|5@O1qgp(j0sbT)^mgSqP3w!$Yd_Q#=ZSQ40mEt|>Ss-Aozg6<ewEPm?W4|sb^x{U{ig>Kj22|9Y{>Ivb+7a+S~VQy{5y37Q3%`5ZuhRgHHMLh?I9JaTImh>!`!>YSCO^EX_U&%{vFG!M=S0JDA2fmCMzc~e77-f>+)dSwNcs?vAbYJF#nQ`Gdt)M{#;*15`^3HD&#QW2`ydlTt3eHZfD%<je!LU}F5n-l5Tkk;pY;0~h5B5m3z10{gTv{tLK$<z#7&U}M1sBxgSul`XGIu8m#xm!PO{eFe1RD5IE;+ah!?jCC{3#!{C?1h@A(Fk)<fn>=0DS*R65OF#HLtLnO9z#)rN85Q;nz6o#n#oI(xS-Nl0(9{&Xmyp?dTBUs&V8|m`~LvEE??kmVB}v$ig&rls^{6P%OMG7Z!PvYdWxq?TBsi6WpgnAbi`;_{EQWnR~L}TvbBz$<+8@P{N1<gY^FANN}LDX@mpzI<xmmj8OU<Nd+fH;TC2}4m4rFNx{1HvDyu>IsMZaS0eV=3iqoXGV0{RJE(IPZiR0#DNs`k_tFf?A=cP!*5q?1N7|izuWRS91jsL%O@{Vm?(XS#3=1X+Jq;IvV3m@xTA|T|DR32`OD(shStc1!pvD+7^hWJ6$B#a9I0DLZVD6MgMTE%`IO{sP4BkG1d+S8z_KcC+?{HNMTZQIhp+s03&R93!5d&QMmI`RUF_ojYZYo&(0{2rVY2Ww<hZy_O>otH|!~Es*%y(U;>^NZDY7)}f;_}i25}Bzbd9i}4GoncD7}w^vmy3_79jLY9C^+|8O~4$=ay(!LwHKq>%<@z@-V}<L^{Ce{fZ=qYA4YK`B!~T7um5R*&?^d#^3J@q;3v1Ze~X5%17{2{H)~<tA=a01>CS7Z?SgmUrHL4+rx47u9+AZf;F=I(rC8LROx?*QUl8=>Ij8S<%zvn(#J5`w9EZwmeVnmjmt-KtKdenZkDcZq(~S-WeMAzo<~heR4p1%;&`&(d<u{aFPp$LolU7hJPAUWI@JPUtQ+%FOUd5T>b}Yx#ARCk0@Af^}kW8cMwQRSl(;_zo`SAU(DVs_e1#<iHP#&`y_@w+1!;3jW25R#{78a|c#|Py*=;RjXPch-txV{&;JK-8Jyb9^rRA_?+iVUMOa&bR24E|JS-}b*GPG#mPPzknHoa=Fg<+Cf*fyQn(XkMEXAPUJy70c4>ZNtX7F2{<PmfGuBgP8{f6`$#JBms+;m5(CP!k!Xq=N2t*`ZvKkfEl1@(ASRc8o4X3nt?_O9rxFEvd^!>!}9CkzC7lAbQ8Ccv<CWe2X;{g>4tL+_nULNG&*Wk<rF3Pq4d!{Kniemp{l>}r9@d5%V~g@OVNv@?j^3oUtSySM!Fjqb0i}oRaQzhUb%Twf}-gFptA53G9f*OUyLh$y_`rH$j?`gK}pUftj$B*6{69Y4oOxmrfC#Bt3M=vvGq9x{RHEay0S=Q@+o-?=S?PTfrJ?^+6)r8Zrb-9suX_AF~_lLzLYiuEe9PZEh$V`?p90KfQt`SX7E1A?oJk&k|~9zMv5u!))wg|_}(pxP4CEVpHn0=_8UGiCFe|STOLj^2RsISb^!J!wPNM*wg%WubS$@}#cnn1<F;x0-;VynNe(<$hFI3I!5=?snope;Q{D~!EoW3yY~Y_AQ${WrM&amhYtS|2W)yThD@R|}R3*fr;#pP+3CE@)unbhTNymI)<WFOmFPB(Ce?hm2lVVaJ@8$%^X)#edb2J8KdFz3DaAJ+*EViga(7X_f%U2X<pg~}d#*R79zu-s}n`sbHGr~HlsoViO9?-#g0C?AR0gzlK<!RopKm^wvW+EL_O^|io{7C|AnlLAPOFpZi*W7~YiTubo17Q(zXsidEMq35yW}Qbe3RXRZ)FLQ2X02c>?or4;`C`W$;1h^~{yk;Hq}#G#>wzHRuOO}0)SvnKF(?pUcVcfQjT{F|pn%H9ssL~NbwGn^`9y`ql1mo~Iqy<9x+mfON-p#P3PkmeTbmyL4#OocF9kBC#BJE13*lSeznMt7-DYM?!_GT1?*$osmZN=;{BT(BbmT{MG-iN<NlTsi7cn`+_m*Ufl(=<g6<`803$;j&b2a;u(Q*5Q{#3i9TV`RLNv@@l>Q{;YM4)zku4OeXoS+b5j&v474{X%_85QR>E*DbgBBh7q3x(X+`Gp3nHfd9-I4o~i>u{MLe9IM|r3YtBvM`AMv`HtN%#$BP-I1;Ly6~|}=mtVwxR5lHi&E)s6>1?^AlFf(`kiaKSXs0RWxpa-Q~5>RMNJB#09%G#D@%7#k)B?Co24|4GdYyaeo=|jtrQ<a-tJ7;LZJO!e{7krEJcfn9(iWTb#fW#Fiw&)ZcBRPpZl4Z4+r8u--19!U6c<M2sE{E7h!<y<K1EWLsq5ACV-JJ(bS_%U64_0IFj$5{sZ98g;MTg{FJu#{O?Hm?si(Q8}pnk^w5%2M8}~JwV!Dg^yOI;H2j-MCNq_@7l<}^8~2+y$Je1ue@IiN`bz#;1z5i35q5(`cA}Phc|+A@pa<;G%=a!f5c(zdkztHy&6Kp3`fhXyG*J7%w)U!}--=iriYq>W>1OyC)6G|yZh}eHz2e(s9Won<NB}h9CyM=PPx<q>mb4{C#88vg`p;7%$?nTvbC>sx!%-4G+;Aw{05Nph^%j#A$WozY{tJcW+0;V6Ix`443l)bYW$0A4C;r_4wi8p)zu}=fn#-xAu0bkBMdFC}-We`P{N<%d6O|T9)2D=R3N(VoF5UCh;7^>jOz=DO>kuJ^G&=cXsBoWgZ>N|iS&o!eX^c+&b(vc?AdAP-fuukkg5TNB)Q*ro;B9}uVCafBj#~BaRHlcUG%!3G>;OagGSCpT`Az)Ov=P)ZaN8<3ZXVYsq{R%_3Nvmu;%_icTm%Ujb_AA7q%s*f7{hDZx=&8gu|L%pAd}sLWZzLY>~|A>9Y0LsDZLoGJVA+}`z^q7`O9+JSc`JWYgW=>FJsv-hlXQ>om$0kvuD{w)g%oKje3z`hy}@7N*D?ZLEK)gBZg&Xx|a@Ov$|>E1hQWE#)M%4NCA;){G&f`6Z0{=I$m!S-gpj8>)Ws>Ls^6i3r%7JFFHL4D#B7}B<^W4q{DJklGL!Rp?Fjfi<pOY&clCWh0#mRs5Wd^f|E)96mB+YJ#lt{76ZQ74nXK*S?sdd7dMcJai^_=vxI5f^jlRbuH`1%+LAt<1~T_Y<7avu!z_rbvJMtaJ_7hQj<H+=c}HTb>1EETCa@yyY&-`3K~~}+>mN@y0jaGDN(c-3TviC9OE|PZIzyLZwKUK<J1LeH3a3sdPwo$3bmRM*V76V>*PTHBs2y-xM7IuV8+7rY)?ribR8<3{!w_P)B<_jMp8h|-p`G``<b@pQH*oB`Lm7<^%NXAC_p~@{hLp9f3a8peMS_l>v$5qqN{eWx@e`GH$D#O%Z0Z)bf|!@SB?>ABlDL~7!;muK)a}0vne``}c$A2Yy{D1qhs#_Q00~>-l1?GxD6)bVQ>=#n<)e>X!eZjG=W<^uw^{%WW!LE#bp4v;%+xw?MvH9qVRfw>R9>2XR){?-Z{Vs=o`taM@%mK*`^m||wBB99S_?0EpW?1!Mv#uBH_hF5E4?7UEE|1NbuCJmzfiz^|JsfKJq$El@MRiBpsZAfShZgItWJ5A=hj7)76#71^nd&6(Xy=ummF*|@mM%qio6Nea`@Y{a$wD3^i`V#`%(iCD^x22wkA=LR96<p_RwH`VtAlo5W7?g!{ARMa7BVAW79Vvr0Cj*Hkqb~tm|R~+I{&{&M`X+aj$yj>)Cv`Cl7B_Xs}LSt$3Q=l1B21B7gv2-E;X%;TQ+|oeREqy0o%yYu2kFROMuAtp1*)h!SGG?t`0&)r8!(Tu#=9V8}kNrJshdSoMmd6&(ghvd6EG%xVZEARvGf3laLbrMTZDbnNMh1w9x;z}H8J6E;T<qR`%Hg`JydPYqk{2bFy+c26NeG<(W})nA0ji$7qmtAsj0KPR0jFTfV6WB-*_Qz;z2t!B8_0!-4XZ-KL~%I{U0Ai=H<$8pt9lM^Rz3ll4fRaN)50G5@NpS|ftcWQMexGd#MaG4ic7+}_M$!;;WIA1xNxnUJi3m0hH5M?Wu`vM5}BJCwubT(z<J#kPW^8Q)z=ok3N^f<J5YLm1G&V{Oty#xC<mCl*OA)182g2Ugg3r)_)m^XMy(8kkyujB(?aN3Av{dYRf@%Fv2LPD>`jNWPPOFg0;Xb<mvGsFJOJhY?Q$rMp`Xek(yzZoiT5U^qM$i(6N8NPlg)dL0j`b6l#=q%Y44=D-?+`sgs#3GGh4uLtuJ^FaAhc3?VH|_ildQ&yj^Sq+DSWFxQE(pF-;u#(^MBftV0=$mAzeEyUB_P@Ax;><|yrVCMjk-Qqh!~JZv0zNpbwMjTm9uPk>48aeQ_zAehrvZI0rddb<*@LM?em&W$&(vKb1qM!h|@}$ekh3za(Z@P^m<IK!*8kCNc!|e`YhkbipZw{tkiz5)ugMc?|lh3F63@yb4Rp)p4^1F9Y#E%-)#oZhlkTp)-Dh2yoCi}zF7^HIp4aKV9Sh%#fS9oy(ICECXO_(me0<W$FyHpCql;3$o%AstzY}5msY7Nk;h_1N2)uFSt{7Sz@8|7c|K995th}E4O^@G$-?-~b3PE|r`NMkoFlE`A%Q%`;IMwhYmAJDzQBfOiI6wnW2X%X1a9KflTb$4*NG9#YsLsH>Wz4l)dV!h)qwbqe#u(7iVPYOL5%NcyE|QAX!ol%uoF(<>H|xklolP+&<j;YValFlsw*hY0Oz{a9wv<_M8G8?`U-aIqzQ!(1iROe`1&9e>>7HD*s_z|LA<GWm5v&90#F0^P^;1K?}*MFezyedC+14(Srmd9((=Uc=L@bp_?iOSUDYKUqIwF&ZHe7l4YkXD+y|Zozi>0&_4m8<1#c5LfS24c0Jd6ICNOmyAOk~L7*qh_3f~cW%B!lWePV>}$?oo*GBIc}2}EF^!4d*a07C#$0QX}0fNHI5O55FQS4!tf%89+)%8~0>tU&a5fsVyGak$ff^D<G+1d~7%>O>(zDCTVP<W5w=oY(Eu-*RR}6=?HvjGaw_6)R_zppXNf<6-d6-tG5uJ{oN~_330fWwey`MsAqYN6qII>E~Zdz3H^wcveX#erX-Ilyi1pjGy9uS}nl4FYd4Y?$Q5#cN>0X&6)B+8i@It<f}vwjRpNO2?XQtm^p)zg@SUm1^6}YMa$M_3dN-&ijz{a*so*?N@5{@l0hVgt6?mPEVH}=G|D9NNdXs)3T6^8(Va~KRle6c>2!;|ug_~Grt?xsIT=R<wm*+@A$&r($!iIoEmG@+ZoROh@?*$(yyyv|bXDvQ=8C;u*2!7t`lE*VEa3N$7($)T4T3uC!YG6zT9gDy*eRxv9&073P4(Fnm2!OYsNQ`J40lEZ;FcPoEtaHFS8QCZQ<j9kw;`eWBETpGeK9r>8=4jAJMiF~VUtYSH+Hi=>Mq($N-A`Y6DgS3ce#kICdR|9A+O2dElDo}hFyebs%Bsk;HTPcS!=ppph8!`8k`!v_bygo<7$Cg@{yAK&!2`4<)5qfg!5b#e!u~Gi!pm-oK;+gZkMEljp6x&(h$W(!=|CYwpbK!M%7b|is49W+4NOqq*Fi}*t8^nksd(V^QxGgICL6uIo|@j>q5W<Vz1vXvp<#zJsKNpO64fSKY%89xx(0L56r~ZDW=B@l>;O~K%u6PKmOE6^9g35W)*dW?V5=Z{^b0*y84Q{>q;QVj^tCOz*NT&b?Dj)DFKINGW+gXMcVF$7<S8b<HP(DkfefgeXwl;R<{xmo-DQ1ZY#EK-4Zubp$Tmeach%ZbVWN#vfjQ^S6{r}7L+Oz_&~=jzL5!oLO3N!k4Q2~a{mTTiYX+FZFd2RX-u?tK+G^z%UT0NPT2z0s(K}Hj;{mjcs6*gj+;#`Gp*IDMKCANm|^B`w^t&-+)8HmPmO9-<wm2K&RE2>pcup)Jx}DSdIW#lQe0Utn_8T9vA`GJdzzZyqq{AXy-RhfAYbL6T@0BPm6%vvgj>s)*Ct4I^F-|@tiJ$~LuA`UAh=yjOX#l#8LAQutl4fw{Niq14d(n2kJ4VJO_*f3hP%YN#frf}WxW9$`hee$x#a3R!6n7nO-=ALaYt1$hi{fx=}ML;zod?s-&2^3Mv)agMwd%cu!e#hH>@VRcW+s@waCJg?0Tx5R0+?@Qu-z+HvmqHR2U}0C2>9Nyn?LWq$kU2ep|@qmf(~yJS~iZt5;{#Nm=uA6V#ATfX_LW>QD!^Zh2;*XaIJHEVmV;=;PHLnF;~rK9F!9u51{Hk-&KO{1D)?Ze-jryh^XP1kT>Fx=tw4PMc47$H8vRJ2RXFi1GA6FS0ROU+%bP`=OMA<|5lsII7nuYzVX$q!_z5><h@j@a{IiTTj}$Rk2HQb95;YRpjUQB8LiRc`@=BKce884JE!SfOxzt)C&oURjwAfVJux81w-rYduITS0`Pkhd7hnzUgYZnj|v`qh)MDVkb5xYqK-)DA%azev@Ysleb%XD_9?*fW-@*$xl>SOQiJYsHVEo{85TI+$WQI{mQUs4bb=E8EH)n=Ji@H+|Bk}3^sk#uh(!24cw6=q#Y|j*NJt=mV}=qP)(Nz}vmeQhKO?O*OmONpNd;efG-IV?Wg4TrVjUJxQo|8V4*CV&KeI*Isu7}v2gFZ6O61UrY(}iBWs>R(!-b~WpCE-^qS|cJG*AX#-W){Zg$uKw!CK9_czzUE8y&#GKU2`>0(E9~@t<jkt6K|ZZJ<ga4K#lnh{N<HuUn-%7Ig-Zn>bDe6;DB*)jxE~CQsTV*cC#Hp+&Yx*U)RP76ftI(|wVC5Zuvu^JYxvf}yw2<tcX|FRgArIz6{^oD$}}Fj@md3$^YRtppkRJ(Xd{_8mpepxp)5#oh1|$2cQZv8l7n430wRG7Ubc+~i!RU@_!v?}v&oIw?eXL?N+~xjrBvd<vHYG$a7V5+n<-6?UOzWSh-N+zB86AOIf#mEc;8u**W+jNh#_;&h*vBBoO(OR&ovxW%Vhh{qk#a@Vr3Zlt{KB`=3I!n5~<3Z?>;2Gi3x1%pHQzmaSj{23T#(w4j}ZR4CiCg$YAa(hTCMcXdl+<nHW#uIlJ8;j29t1gE;sfsQHd2!9HeO7u5X_{xrSS!k?La>55sFJOYbJ8#Z22Y}~l(Mwxg6Kd+RVI^b3~fZ~J+Ri{Vz5*6!4w`?#%=%Ke8eRNb%oXRZQb2axK%SM0p~eM0h%?miN}76a!pl~)szc`U_qgOCH7vZ0<?NB4iMhgYVve+Dmcw~(12#Q8ie*l=0O#<SbuU31b*{`aO;M|grk1;Mcbg7AC!@~5DDh3O_6-EMv_&1?$1ZDM`IvBcD#hVmCsIZ^A~tdM|ouz<MoGCNvxzSBt$k)IB@uDCZ0mEKBv=lW4h;(aH!_sPS;t`^Ir{L<mg;+9-`-xz9CnL6FwOgl_n{}k(r}0f0Ne@1pnm}+1itA7JzuV*f{@)vs|K@<H8Hy!4HfPq!fi%HcD*XSybO}xulc&fLaCnN~sHdlc&Dteee2%(5S$;uF?M>gN@%iI%QZWG)(8-lguq)Ti5GShb=Rj!s~g_22vW?yw$Mf3e^Z^#XWz&q+EksDbLc|^{vdO_0hDzhQJa!Qiir_fqDv@zZKLsVjBWvnJBRI(#;3{A{mX8Vt^omV95G)4`eMNc?I(t()GUI>b$*cwG53I1*A7=1n})IoLN+~#A|;0c~iS^K^xr^TvjO~tazd(8JgY0cv}mi_$NSMHVycz&f3mQr@yH#hirL2tV6^X`-`=25Y6t7+rpdk4r{=q?m<95nBlnaBr)rNF)i+fZ$6{k`BYdLKU9#e&2p{3N&^CIZAKSefzJ|;7W;d+rK-5AhA1fyCO-qCVLvIh!kvqJnVF9WhOZZ@Hr%C!--Fpl^w<}N4jN=Y;nr<u(}2Gk^j%LNM}`RxT<OjnhXuI3^;O{|OROwP16^%ye_MsSp}m|=0Sc6R(v@km1_01ofd&Em8sm8C$xF8Fv_dHAV&VZU`u#P+O;1%|{o_j`fivKPtSaIe2;52F0o}2f*i1Op%1BnZx44{hb+V(;jw68T;lNnUjA8l|Lhh5T34#T+w{spgu0Vvs1OpUF;QtUD;;jd^8v;yr&FI3_kOdDEi{i@t4I~~=Ub?YRz@x1&if(Shdm_GosZfoiDq9jZzzxCZVD}r}vM;@NWwsg%Vmyl0JraQ4Bg4o)J(@O9yJTHk3X;i850xd3-};NbObVSfHpE1u3*;llnB-Z!y)=quH=!xB;o}*z0Ct`bk^ttnlb5?gAFOReTd8OIXgbjEEFQ&hMi|lTN_ENd&#g4G1SoK=kjDkk4GS;r7^K8Y+^Z1|0)hqCs?zF#0Q#OOzij)mx{Z(b;`q|)beZd{jRJcs?e8hXt~E<Gj0}kq=V7h>&+T|D<F(896~0+^F~A!X0W?Jb24p}Au(bo>N_v@2a$GzBJpeiYVpznZq$#uCz~L#*uW+(+9P&bhc$3<05p54qFKx`q$~VxgYm&T1JQ7csgJI&E@~Dr6iKfWwDNpztW=w%%t09xQmwP+IX>($xuR!v$@27;@gdtHvpMQ)W3<k77h4cxJ2T?o2aDJhDjagyjLrB5e3_t5lJv(RFj@c#B;*Sn<Ygu^V6*XyOey-UHb@ScyJY!ocx9rMNEGO(N?W#6c(I)Dt!jn?kmyM?Fv7iNe)O<Zt1kFnl!3E9YGtEwf=B|+~NWqt!Atc1I36#0zI2)ct!Qv49w{;(VOppJLTkba1%|#<p?rm}hgmkE5OWHn@!U$l%32mZgfmEJ!lR$G~02`0Uk&=-}G)Wo*d=xmu)1T@X7$5{x_=P#@rGg+l9exP7`+W#mME%tiF&vVJ{!TzdpILH;xX5>mv);b~l>eeT{nvkF|ASsM|5t=n6PT#<gvleSBe6z7K#j(DsKL`6=JN8$euF0jy=aPO!>Nc@(dQ|^0rb)ip(n!;y)Gy#?~E&qbVRQ%2J&8QYsY85<y*pU9=K%RQe&ZSwdc>bk_xE<eTMmekr)SUu=@>`V|Q#Y1iLJ)z{<MV3ujrcMBRGPTf1J^KfPYN|J4Y%PldC69Z;ctMXB@2_6j}3RuOs_L<HApoo~|2EgIh8w@%|7Kd>TG-9+D7M_n(iQyIOpChQhvo#(e!BUcjfzMYv_Q(J;DV8MR0Wi;-F*>cXD{|%V7%h`D8$fbj6EwMcSh*A#CtpnoNjTtRtSm#lgQtTvHCFVgC3F)l|E^?G7+<{mO?i8dl_yxX`lDN@4v*&InQE+il#)m^c^Gt^#y;yOPUQ9QB67cfzp<WgIfA31$R~Re^3}?2#)C!y!6~1K2?Yeu5wy5jao=}_u;_t`iUQNdu&FXOu_+s>p+fOQTjvf@J-FO=N{&QqQp|{?J6S5_rVvL<7x%vSjv#)Td=Lp8|hiQOO<jBssa|HBq+*#IuQZR3-vhy)tEIgfntTTdt)Y!J0fpQlfuT&PPz{Q3Wsnn5^GG&_wq*^4R1(EjaSOyk8H>*5kVp11XJViOd*8P--35OMPeh3!yg}@Y&U|&3myES+nPqT!g32SX$=W{gWTQ{~yfk@J+;`L6Hmg=IFlkuGv=4{G(;SNr1hAr5}Hq9$RxbTnT9$cV&(ur#mheO5!H0QJLFjFW_C$3HNIvCRzD>V~|2sz)@X`Q2y4r$#k^K7Zs`WQB_&r{MRVt5(->X-_b9hi(4Kcqfe_M>voB4XAQwf{*2^gbNLnx#6n4}}&gGjd-(t&4^tCsVj2d1^bmYfm@zA(@h!vFabaktwEU=gjcB4zJ!JVu^-w9^9^-B*40znFvZ>;L%r9l=JIcQ+c7HB_REz$6JDjWf%w-%i)_|dJ2zPSqdf)V5vM2xuXv@#2KHO5f(z&z!P-`5lJP)?aYJ45m!(ZAo|qC&(ep<1L@By7~TXM-yZs<+Rsj8ppz`jrBy@%g4TYWI_vBZtR4-bc0IKugZ~YyS9z69MC9aIihGKpa&kkR&-Kxu=eor@JM%F>IUos>+QoCk$U=8^r`O#=syPSFCWi(nlE4$!(%;pxmjg3xGNiKj8Ya%)B|&B#GsY;i+P>(cJGIN%g;cW+gbx8PN~ov$apTWGV5f`r(V^DRynDm^%ejz<P6wp8@|+0@*qmUsnrzSoS<2Na;Wq3I2telb1iMugA(A2Bien2KJq39MV{docTXH&vE`fKVb<3B$P3TIvI{N0DSpjJ_pIM8Uid%yjrrwP77>g=L;o~+c{Hh<8Irl}i8xz~OEO8-ESlg;^r{{Ot$OyM>B$jN=3ev{8f#t#VHb!)>p1d~Ybg)Uv&C=g-y<Xq{vU9<D+iXP{TOL<|?CFS{(|uC8T8Jn*#<cz6B^TQZbO2-J6z_E%``nHK$7Y8j3RkMKFNKm22KP5c6ki`#(@X$ek>mMVIr&M+SXzuuD6p4-OO3?58k5EbQ0^<;e@BKXBmOZhe^G`Zrj>aSPL}{pi=z`^Ml|qBQruaQc(q$(I^L@JO<Eg^c&i#0D+sgprT-*zPd3eyViO1(lXlFLc5WLykn(4Yeo24W*5+IX%$J^F;B70SDcs1wg%?~Y)*`(0SpPlrSrzlKKH)_Bj`<$CY<`LRv$B{zJ2wM=%^D+?S%HY2oMrcX&39^q*q={YQv$T;%T;wAEhcR}+-sNKTuT|R>o|LV_uMzUE5DlEbpZ{%HXu)@Ufr;?xES|xWtU6W0W)0a6e2(ZO46aVplgOIw5=t&Y6lC$8mazIFOXy7k6B;UF=S?*-xp@e4Oh847#Omd%|b+`xELqYk*3{3F>7LP?C{u(j^Sq35f90%)!o&T;8=;!b_wK)*MR1NBW+tR6;!1ES%)-sNKa$thnP!y;HPwPbiA_hBc*U8ZwPrahsLvl_cXCmc}yXkmM&Z$6(8UHyRdvSB}1!*3|KkNtGi1l$A2`_$Q2jJ<*GVAXaVo1I<y4VxTqt_0D|UUN@neveyG}<O(ecMCH7KEHH%Hx=(21#J)ylbR-;Iv{pm8MG>$g66;``2MeTDSPE5Q%)r5ZAxK3lGx?qhNB1;D$<@TFyTd@T{n@8U1K2joPW}_Caga<kG2$YRqWa+++j-2Ig@YVfZ2i2J1I1nX3TbwJ<6f4$P;^!APVlga(sY${i>`FKwxHM9bg*HnBp$S$=@+p-RzMQ&FUG%AeRaK*LRyr|<ZKm8kKS!0C*}(U@p=<j!L#ETSR~7^V)N5A*vi{n{YqR<Mg6z2^(p|M8U5WlvTF3_!Wr`#_DJb=2wkec4sY1PJaq{@)_<FW^l$Q+yvZc(90J>#>3k;y89VB678?^%f=LEL^vH-FGmwADz9!MIYh%(5&OojB)X6OPY;$9<xXp@nVgrN~LP2#Cik~VxSp5LFzQez0P9YUi}CRHxf=?95KG$X$VDYOxE5Fo)&k`6IJ<u}NyNI_~On_1FYctY%1`#6pDMiz36#GmDjf#Z=r?AQc;*Ec#w5!F}}%gs^I5fu7VCEWf4rBPFu)I_GF(gYy|08I#*`N0jvT2)soiiM6k{;HvEnCiv}BoF(;U*wS#>eI6WN_7cA6D4I-J!8&;ydB2&$>uIO5`s>?R4>zs{IShJ7?v0+A@_JWvQ;#!#)lD3%+ID;wesqO<e)OmW-IvD&(SK0$$?`wdBo&4W(If!(QrfexHd+oh(^X1u3_4199aS8Nl_wUa=}wm#UV*!|FhRo0j9{j)<2%-v#HoGlbN)0o;9IxGdkaCp3qUSSu=>E8J236)9|0$DH(g1j@snA$R^dBB(zcyq%R|>NAB29!^4oez48!Gz;4<8ubwaHpyX6V<7VfuFU~~y<Ql4>><-e1(EQSpdSt<By{KrE{hx*reVdY^<jx40<czK$GYI3-OQ2xqVi9N6n9!6Xq_Ie*n0s``>9T2fERxcbhNxkV8`W;&Fx(Dp3Mx$YQvJy5Fxp9JvkD@oBl?h|sT>tEmi#7$nA|2sUN+o>%1r1a<?*om)NGx|YZF%WiXyC1c@}vIYfg}lyK#NYlne<$x#fHnT^_s7_$GrA9;-u_4sm=N;D%NJEkL}&Xk20hl)Ck#OQ~Tp#d;y>J<A?ifs1(Ynnkdz>1i{{bi9_|4`(Jt#(?)A@GJ?l&R&mE5F)*}ZYrxwn3*l9*z*NAj+19`rTNcggytG4(IfMR-w6RLpp|cCAuLTx2-S;DGLxzEaH$b7$~<pK87+4S5vq_Tr%7l|bx9t6C83UrsPvd}J}hxXTu@khYs4GR2!~XtgQz2~>4Sn03@{5xg%jecnAHK(0P}*tj)-_nNdui3F-ekP4SW%ya0EeY-(AIVpzwK4z4fN9qJpgkFUn0grYXZ*@Eu`8Fji2FMv?YY5=kQGeO*-NB98{q4ciiNbR8lTiQK@)v<p3^&$KLor8Ox+%rOOlb80Vy#CXQ{Yub;2H+$SRDw^QlC?clHLB1hlj?Y?4`!sPft^8c#a#cSnKWg~!bob4`NJdF}!GekP-V_abrp1hxJPI+HYB~PsfZGoE>;(Wa+g?{jKS~E!SZZpX(u6n;a=WLA()E$WifE1fzx`K*9Pd%_6>Ff~n!Q9n(9^ns?=ql+ho)WY5DI!&+iBWS!4D3da?8L<P7a!D1z5U%w=xO?(VNxWYo4<}qtnm$Ias=x$0)f(AOkUA)c=p_wze+Ky5IH9dCV^<O#59z0~CEN>5Lk0!Z$x-VCnG&Ac}EHUd0?hf{1N$D8oNC#7)2$x^)Iq#1}G=LiV1vU3AUBt0}v3?x{g}bWeOePnGu?sf9H6mO&!+&|X)h*ovZpu3wi6sHn~Bv@WkDMDDQ1!DdWv4}ORPLCvrMw~uD*M;!#$KM;YcH}*^~BLoQ)Yw5wH7}f*au4`SfWed+}6xsck0v8KYrFC_NBd^VV{hk!e4@dgPUJnFva*Qv|pG{zF7vSN>x5j3m0%Fe#f(|oM%Zvso&=q9_R|Gf5UK!~rBKqf!!h&<J650$rgC~8*Tv8?el_p`yPY8c7Dkgc2;rS7Rl==tdZHqqEir@k~md_`?Ig0iSDu63S+kDWULP~pN<1dq5gTTN8m&JKxq*g>Ne(EKiJbfsJ*Ll1^38TFx<R$nl#X8ADFOt2V(a~R5>~4WTQZSbq=1hlpj$L~GX?shZ(MF2W-qodhvMND&m1eM#cQeM{B&&XldpjbO;N8X_v0zKx7?3e@kM2^-D<(bjY5z}sT)_3Qjsj(Uh|MU1iGo=WDIB@Bi%{)~??CC)uJ7tvH`qSdEiq3tZi*#%<k(s)lbC}r$GM=OcI-rW?B+ByW!_);sbhTWh|I%>0_H%EsKu@yk0&n3qy+k7V3WYY<EWOB1OT=nOXX&$Qki=SbMCGK9*n@XZ6RZT{rId4af}+@Vnr|eXQgmzZf!r@4xHN5148E;J8Z|rg8qzEFYDBx=nT_JeSd<@#)?`7<7v>%OmR#R85gYdd6!@sjU|%Np#aM9&t{`U9-w$HC37MFfL|IqUC@8hRD{=Oha{olJQ_8BFl#ECZ%j0H`ySt-efNfBx_st>eI+^dw9e)-W?8aA%eKY#H}AJvi@gHpoGhjAdaMiGPRru+DNJS&0+hAF%#59$g}*itj*%Xn7Tct5Rk~KjUKSsGsI-G!r^t=@kdC3(*=u5!;F!`d!0?Y!m8-sm4jT1(w>TZu?)o{rNDXS=fPnze`^z92jXMnAc&0;U^UR9x`DNRtnfen638m#3#Gu$z=0NiLMjx~d121zq8S}-YdbN8unv&Z<cn{Dd0?PPrc8eCpEY7L25qb9(lAKMEaCMbiA%VCc0V$*K^bLwe=WlNV;uX!f{&!bf<aw<kK>p7crk1hSVVH)KA-bK&1EshCd|J;F#V>MUTTEN!J?WWtg!Gv7&<}gb*9tcy(|0sgV0jwpfj~rkE6AQdrFL4l++?~$0K`pbF5o8M;u%=B)Cq^3L}XV4vH-XVt&3C$qom81Zz)DDLZaysWM4awBc>4pftub2tHvj{I#_sU+T_p%uz-3}CaLi)Ai^aRbcE*(CP;ehEZPyP0PkV`iA6OKxsclDKb#~G3-3mt<$f6ZZ%g$rv1MirUQZJ1=tS_wk|CAd&Ltah-6evpGjJVa3AV=|zBW9dL7yzUboyT3>>V;F6JfDDjCe4~(KjLK%4qd)ntkRb#)-w0YA6E-A}!F_;KLpR=6)N5n=zT1;fs9d3Io=1>6((%{&$W-vOiaR9dtz}S?BT?hce=A*q?YFPfK6`w6GGo{vJDEsAx|BP1T|Ff;oEI9J65{jJMkkxZQkydxwK7fot1KYz619C&)lq#Pgm)iI>3~n6+RA8$i3)@bgW`i>IZJhl5E?*)d!i167p^;Kwf*Tk#Z0&8qRRXF8S7N+6ZxE-=8n%*Wacpc`4`IgHiiSA24AyfP3{o=1Z&&@CPYYnu3lU{>1BaYk|m2Z%WY<1!;1#I>C;v`d5cUL}J(?P*;0-D-#)C(hMaVDKz(O<4QHyt74d?#QF~zFm}Gbjp;K3nSfML>&_-+Wk(-1f9%wZHq(z#1EkhKGbs)H`TU68qG-elKF5@Rpo~%&9XpZSC&=7mEfG~h9#>SDHTo3230HNE#=|=mY4YVDoH7Vb{uTf8v0@tZQvDl#{%A92DV69Rag@}8c@;{!LLfQdI0t*3E`b=XGRTETp$&QO?Oh5!6DW#Y@6C8I(btK-5XQ=l?_B@N7gcopi1n-pNT`ZW=kl95i14RB(P1n2Z+5#5#F5b{o|X}6$@2+pUr2C%TUY!4s`1n)Sc85SvmgVZ9(?=yCZ|%wBBh5aPv)`K~WHw$O+stk{#Q*80vnUw}uEi!O*?RB}o~5K$3M(WB`<jfbn!o5(4#Y)6NGW=-PBjp>z#w`g9NK8>NoEr2z4UBKoCtL9Yami__xwl!nc@3l^A;S^(mTUt-vz&5i}<-W>oE81c6FLCs@bsN-NEioRh8uqd2nPG(&cY@vY$ZtDx7<3UG^E)z=~;%Iiv+2Pdk8pAA`Gz^P+jhO|onhb!w6BfNZE;jO)2K)7gKMr63ik@cBHdKT!PNL(Mz@krI8b;q@1t8*E-|}HEPT&=}w`ZkpLBm_m$-Ey0OD>3^w!MYxgS2r5AoTe9dSJrIP6+Vhj=Rd?vgSGtO(eSd1-}-nm~|2=%!Jxs(V;<IurI8~;XCL<hhG8|eF^fnpqF_1O`P>|?VX<U(Eh0eF6Ss#8-XY8q}~6Thnw>>fXVusyP1#G(PF<Z?4s>^2OM=^$`lErYQYo0eb}I0^6J78W(aTz3dW5GhvQUnplR=)h)|0cvzp}OXHR|zN9Zynx35JfyY~Dw%B=p(BOLpjM*uxQWfNVwmbB<yAnrW0?P^Dh7eGh_<Fd9H{mP{Nvs^IF++{6s&wz?`F=R;biB%BQv@nU*?nkVXl@gP<^GK19krXAweSz6nDwkpjF2+j%1l<zxd;d{7)wR+|JEtybT#<l1HY#;Hl7RPtie@?%sO@yJrck$-JYxEe#?9aiYOn@vs~V0)t%6@j8S#o$w9mQUFr1PAF8?Lun|u{hbg$pD>+)Gsxh}=HEcElr9i7Q$@hWC;zD7a4ugA)o+AC*JoLI+Xi;LmWua&XXH{-DKcPpbH*!r$eh4(nad=Y`Il-{_jmbq%);6My&bc~w=8>#A>Zve<Pz@%W=!d+B}fOWv}JAmMRs!d9)XZ;81i5i(|jzOR9BP4xxnsPu)abzU*Mrqa}W7&aufowBd9pqRnjCia(s!aN7leGPawYd91Hwa1;O#m{<mJxC>+W?_)mE{JsA0Mxb^mo99=7%LnD3m%yEM$;K!7`eBpd6JImQwyxz~&lz*>c&cH9>R3ZTA7^okAK}74~XYg|(4xxoaSfDU+@th%J9JjE{84WH#DikS`rPO>;lTtpTL@594Rra3xQsu$)(`eNxCG^FSZ!HRLIRA&VmO`ty)$d|e&;miA~Y64iLq2F$djo>;T2B#Gv(2LXxR%4?a+yIaLX4%0t#=tIi*l%2szqA&ypEMM0@GNXj=)N0ADfVzJW(NX7WwUC6V^%)(GSm^itb2Pn;*A2x^mh`o{*sN|vms607&xLm1D8d)gUvEF&hJ;EI9M{u_l1EW<N8fm+#}n>Ix>{1O#6woViWDf_*v)$P#LIh^EL*X=oDYN`0HnNf1%G%!mDE>2;&<pxd!iBRjz2Bi-IwOZm#^|$^Pxetv<2!i#xRIwil6#Jl94w2BQ~3|;tK@8C^Mvi!_IM3bt`B8KZ&rR^<i*7!luTIZ)C%Td4@g_nrdS6VDg^+P~K+)Wvd}I>2AvmGGgf${0G=~82!1sN)@>?Cb?UJEuZL;R;viv{}vqJv6#SyWV!tyLLNw@hV8a^=Gs3fF!qcm^AEp<;#iT?-11>>N0Q~CsscXDWIWwj8~Bs4oZ5#3WB|0oE?~$61;+~bpV0Xpsu@l;1#{;Cg^Kh>1o>(fS!M}~Xq%HK+~9`w3fc-$o`QlU8yWgNT-;YHHu|mDZ<iU-C~;ai?w5h7l_Zq-j)TEC18Ecwy1z6cSx}*I_loOYCa4m#j&_?sw`{fs?Vd_TCI?J^v$K$)=ZDLEkon0I`V(_d#@Ur`&jsKpKZGr-&*`VO%bfu?Pzzv_y8p!UJIrqpWOy<}wUU{^k<0!IQ}GV-C@BIEFG)WE<(l0)q<*hm?x9Kw2CB^R{OKt%*Zc?mSjG%<;4>i9b1S>hZvsZK!a@R^t4h(83>8<B-#b%0FdeO{w#j9;ZZibF?GCHc75nalW1PVb@iu6lIQhs*`e9fODMe2Wa+TosF6k|3fgcc9`&af0UyYmfIYQ2!w3gtc{3b}TCrcovGs87R@6Y7etnbDzB`V26hN_go*Vyik;~e|c)nVD;58N9EQeh4Yp%*7VfNdKP=F_5FOqL{CI|QO6H*!EAsqoOUu;>85as%*T_r*|_r`9AIk8FFIb|g&w+j&u&GxMxG%<ABUWxM_W@>u;O{s@nd!i0>3O8M@GZOVJW9)#WPOoS=kANL>lg+c&?27(X2`4UQq64c_!n99b_=Kc-kA*nTg_7)4sVj{ePu0oEXogX$P?VFHiQkt2RI}g=T*|P(%4|I;GdBUCu7oMP*lw{QOHL3$O3z8eTatpD*+i;vRI4nBL`Av5~RkyDg+Oh(|AFkUKqPGy^M#B&5L^kNK#JGFI4p?JnQL>9I)R-@Nl>&?#0^0UeEkpoKX4D2wn)kvbS;)eA5G<3}@CX;Ad}~d>|Hemj=g~g;C`BDTJfmbyO*zAZI25uQ_R`AU8Tq}ra$8H?|NqecD*@L6!~&@Tu)#yb!CPL?2SC6E93VmGV?4wUb!6wO?tnq$p?PCQGHbe``Dk8zR!b`)`Zsyj-}5|6GJzlHftI8v|L{-|SENw<)%v<Rq<407FW)XDrZ?i+xJvr~G0|q^(&DdC{HG8Q4j9<zPUW03ZPHlrPbsOD4G0Gc98@OrfBwtr6GRrvpU@z}11fP~MBma8VE_&dcQhIq`6&l=_b2C^bC%ZDINkHf^rt;kvrj`rR(#upNaJC`03a+}fDl3ApnfANBlnk)o5HEUvT^)va3D&!H-m4Okvbv5^?@>|41U4@93CJTJVYIdA~Yg_LIffb0j9NH2@etwK+^ku=dJfbWP-L;c7w;%K>`Mm33s}8gT+zg3$PH8;CEWw_#Nnc@IXO>#)bC3xUId^X9gfBh`{eTWyLtcwUN9tdeC<~s1N}{+qYzi`i}z+42_&~_6LF6u*QRrYtvdtX^N3?wE0{#$kzabU+{p3hJ$Mz3Ft&9mIn5z1sV?#e%OGE2>ul?A)ztBsRt+!?YN+!0SQQGTr>xaDujrGDI@2M(UGFq1qkkCn9-lZyF9QVseM~tf;I?-<B5Mg){ZHDs-@HYDbS|)LImPUpI`eOLWBtuEQQy|uT(}A<9W{kipXThp*yYKmvbX4jZVkaewFj9z5Pwjp19^Lt>S-3%dxqzmga0VGRjhWiKiLzq%Aq-40C$mf(}5y0T7r#1|B3dCP0WlfCuvbKTv@SL?A%J!oviS_l=_wr364j01v>x1R6j=q;WZuyzd`XpYto0Pvx|i{$EKgrFhC)t=lM~e{b}5MlNl1>%~6(U3&dFt<#I2(rK%d_d0z%|H}UxQOEZ0OFXYf{}w~)*1cYgqp$u}*6Wy7`VpO8vHbb--~VDuZ8ZO}|MZvFzSsGe;wXAtt*!J<uh-(In9iuyuhTt}^HPuSeN3gx>F+bsHTCA~#8SrRQJga7=lQiuQ}Jg;qjy>lKs8yYmK`lwlB2`t^AKuTl0u%n@l&J4F6I$YqCV;>q$Lh6noz4enua~xNwDE2>~VQ8$8mUh&6#_VlG@|KGN+*?PP$QXPveg{-M47w%pMo+!ZT62O8k+v>nP5`l_IY{9GalCCCQCQF^><AqQmTIT>HZ^=PXdjkcG5Hsl=v>e>`lo0%96N;jdN6(sIhk#-G)8(_ldUAjlYdC++6=<1<$!3coGy)fQ?aU8#+zeE&?Q%@uvgO`#x@py()}Xv?K)35Dz`tvMVZDr7pn{dAN$l%Nt*()D3KtaQ4@*lV=eY-F<ON0HtLDWu}^=iOcBLqU%aX6ZqnhaU@|3eub_`Kd72E@#&sHu@!@oFRtO9No>)8K1S$ox4-UM<<X_nb@HpS;aU)Ublt~spmSJhfq_V^;#Zyc`#MJJkMF4m!bA((c|*=hh;t7Z`;E1vBK+B5_c^gvR2QZ&eSfC=dvoEYYl^G+wEnF^)-<p)&#sJ+NznR$Q>A~2^&O%4F*y$3(G{h^iC(nPF3lN&LwkM($#TS$F&djp&l(=V2#pcLQxde4SRYV1~-)iQ!)20^+R!dAL{b7<>^*cDvm}%g{GM>kjc(GK?H(?Sb?Ih8sED!!h9h|w4aUFSfH**727IYgAheA7&DLQV$aIZ7)3!^tP>6`$m!1YIPr=ZXmy5NuplAv7^)1*P!lbaX^fW0V1TlOLt%N><aI{Gm7z5pn5_&@=k8=qM^LVH-sD=2un?z>91R5x!Ep$Yl67UEm5FFr(3*XRNR#I0#|U%vD6zy7HZCj^myn@3qp0L?seQ~+&Ylb}yojzUWb57v7-(XGMQ~-%zyU`b954Xlq%F3T`IBfiq7DpzcxVtsECUKyTbrYSt@z#$;*virkpV+hK>*2+Ap}wDG_$>pjJ=BEbdCO{MNxWd*wzH}Dg!B$ihJzc*YCRGS~2J3gzBCf^(Z!TS9)|%YwORsbR3J^rtSG&V=v~;oiSME(Em%>xO%<6VvlNMPSfr`*u$>TxP#i15#p{%hV5Nz8@WoA8?C8dZFXavhjzgP(4+xmj-pqO5^aqK^+t%tGo!Sb+1@B=I8n>iSB-7C2pH*%l6A<sIx;jB*eYz0y7V4wO~D~&INFR8S|00CCW=urX&=t=CgLM>?ScUy_^xb$)mp^`3buA#uQjSW6%94ZmP_Nt&p_R(yWytqv8}7*ZxvW|FqRBVMFf?td|3@;Nwo~s4R$&gl<9m=ypO->D_b251|^6?hOFuvqXdm*(=G^6@~o1^j}YR?ui|dR8Mcazv|`E=My`-N6bsJgah2ZbOfDIU$R`pE6<B!{Mrr6zr|nX=CPO2ld4dLwvR?_CL&E6~>5ZCcjrU2{#1!TT2bp0YL30KZ^|Kd4cP3;|pV%4TX!pml>2*Y)(HZZkv*rI^uJ%{D`}}3r<WW~+gV}obx!m;z8E&}7_c!KGbIyKz^S<gfm;0vrSZ?0GXljJ^Ud&0%%f#YXU6qi_L#+!H9U_nJ_WgSlAG!#-k-GP;(aETM`s%w+{8_5FMmbAbBGKq$t2R2zx!r%y((@VLr9cYyI8ot}zs4-V9)^iS%S%@c84YSmQ*zGLKjP{y*6Oj|hNBrVjS|Mh(nTL1+!sYhXG_@HBrxO(x=N#K*>Q)XMG{sEB?^4BpZxf$mGAF_b6y(z;^IEaE^^Ou@%f@FrILO!OfU@9Nxu4{O_wMTCC`|Fv<qvLAukq>+*BDDn9ZbR?u*WZ$84dYGEmF5WGJY4OwuS!mSha4lRJ`xYLZ4xl%yq8Z(7n`!|^;ps?ru3$RWG6M~ke<7L8FLs5Kb^3^`{QJg8`t{CUh3WPxTv8iE`V<c!HkF1lX@BO)~Uk|i<)Nl*}ApmKxaSuClu<i@+G0AuP9$b|?J@nQrP2%@0m%(NebWvN|CO?s5@L)hf;$X#hHWYS<&&KAr`qbrb5fQqTAG&2II!Y&v&0*7{awTvrc+I-p&{WTifYA#LW=s%i!*P7qRG!hAek-+NFDoH0(RAY~c+<=iI5bG>mwzMZwrfHg5r8ByhfH?~bHd&f#cnu8=P_rnWivleQ%-t8|QM9ITm7}T(ayT4L)e|REoC|8>sLiuX8#iql9{wz1<l)S<=PXlDQ>OkOAD_(-%(F1ivfgz~kw-aCCpP4(0mcYy=m?{F6VaRYc;MiHc}S_#f&S9Ge~<^cxcCcRv=z}6Xr6^!0j9elWr#y3Cz5nNfpYR_asnOm3G_*pne3fTr_-4lw`ZjZ6ag*3x30-mlcZzOan)b_R`)b@I^9!uI!lvDyDrbVK#ig(N&>6P^jbB!i}NItvz%w@$%CTQluWRzucpjti!))@1Se=w)I@bfwPfmQf}$p-H!-y*L)64Xv5O4FN#50z1~Wy{Rpb599yoYc!2x6WC7@t^6xLCkOp~4_Fkf_6_Iiq9^uR$^a4=(?nF0jzIM>DTxC%B)BRwt+<Z-#?kka;UoXky?o#5nwoaSUaQ&*`?n|}A^ti0)E$e&)w@)X@Yj;>kD9@F>OM=9}){-*oO$ojn}-9a0<))z+?_+@wSUe{ow)moOLhP}BUn~*e{)<{Vo6_tudd$hFTxi;NhBr)rwqlVhS=9sHw$a7hrPM`EeGdedTev!XsXOq$UW6d#h5u-Fq__Jh#FZAquN)Ag{MT~kiBM+D&sN@ukRjC>P3e!LUC?b+iWg?+GO_Q+M2Lwb5RSHrCwAd^OLsA)K7#IKm5C8!{KmY*es<i8eu_l3{9uDO0rjh&zVbr+r+QAoaA|bY$Xb?8T<V!5(GZVHL*I!2amcQeKAKRH##Sl9pXu4NY<x;UrK5g~!H9A{&P##!?@f)^V`vT@%9Bsu}iDV`t!Ua5iF)Y5NkS?^~${m5I(ZM-j)PkG9Bxso`Dkt?8j#3LrSrPvgL&Da`ETKhK7Z1z^uZGA_;%r1$<`Z5QZdsY~FrLas&z{GN7nW!ilYT8kDa5&aGTjo%@aVbR4sK8oFc5sx{yd+|^Xo;3tSv0pPUd76@SdCy@+sBh^6A*3g<3=sL$IeB+t8|umck>1u*bB;7EG}@AoIj`5^1JFU^z6I1#OdFRN#O6kwq7WR$gdg_xqrd?L^eWTbx>v8e>GM=akWl4U3gWgMvb4TVzmF>?MlZaCQp_j8vX@_0g`!#zz;>sG7u}j~`cq7F}QIRE)Lp%4P@^y;dj@tEra8MS+TvgrQ6E)v37YP+cZ5G^bu4$W`<g6k;}sS^L_xAj&q6(VqD^<EsZf5y$kV(Z+2A^N#7m1R~1(S->P6w?PT!PdHI$$*IlS+%0`H8u=qk0qEFDv%ZPSQoF@8g@{;*+6Y1h2C@QJ>LI!UM_eRC_8o^NP2z2EfFUv>>>+P%G|r?J#sD_!85`G(>9@r1CsV5fCf*IJ^onUZlTcKk2SE*VlI${BEn+FRbmP@Z5pQjs5vR(yG%_*6I}({g;$EFg7HysQ>8s?8H6$D-UNtVs<e;9!oJm<n+WOjRFkkH?Q!M6e+bbt)q%P?a>Q`Zecu2DXG7{-BEOY~b%eG3@(N57)VuS_<wWw}sq`J+Dsjlk@eAJ>Dz4f!5M1IRuHWC10!ojA7$=-9eK+scRv}w#e7@xI~BHp^``Q%|Hh)7m@`y+Tos!Qoo(b2~bh!m6B=-KZCS;ygpAX3R4Pd{~!7!_C+nY<dQuc%0Rdmadp0(UawpoefsP;su{f-P-;w*~5Xi<LEu$TVE&!A0Byp04vvp0yPRk|UqQW%)%xf<YeG(Igd7?WhlxG}r4to%w02sBc|gSz&yLEg?vlv+HIsJiQYB;Q0<K#^ntF2DTZE{B^__)hG^69cC#MumFVQHW1TU<@T;PVOav<d}zJ&bAbN3roaR9d^{a{4GZ1%#BDV)yQU?5dpr<9hvfjj*}JPqqn%;N&L+y!COfW5R*nx_$O3UI_5u^?U(2kact=3`K$)mDgc<-qTz`_dJz!!&%^^KSe`j5O<V+>t@MSa^DdWrd74ebD@C7$dbYnX5RAl7u+tqXae%u^rH*0c*>y(k}?&-1DSda2E^hd>xv_&2Q8?K?7E~ejS<wheiH!@XOgHz-)ow9vk@|pk<TFT)mdc?mCg=`<%&ij&!-mH~g<O6|=d&kN|Bqo`0Z<(`7Hu|WA#x;xj>=GnwGCjmh>WK&r<~DI=MQ)$0jPK-7BwK~-2%n=1ec_Pd={Igaq|$|$u%D6}G@Qz&3d9T9QCXCr2lo<p&o%C5LTy{%ss^cHx?85OOsdl^7G+luvdGoJ&_!#M+aV1?L685SS|^w_AkrHNOl-0xVY5?A<pl<46=B6CYVyCz`)hf*|G$l`Z^FZhq7sRie}|vzOwsK4-n}lfu+49Hq^DF3f<bf;LU|h6jG7(Y0cTRG@k-Nm8}0NeEvS4$NtIkM3X=fkR>EXtkF9nfa>pwF0TzUukhX>EVuvU?Zcfk}^Nz2^<8kX!()9#x`Er{EWMbeVLc%zA+dB=7kb|-iGR{rNC|KSbcdz$bbM&{UBiSsZ7ljbgOp%J4$StOZU`4O)<V8w=D&7|dyl*7zg9ASMXbhKV;VVoTP_`&u+3640xVu5h!}v*O(RV5-Nu5N-h30GoP*)d7mZ#77KNnRgav3tzlE_1ak|w<i7BH6Qlfvsc6UvYrfu+Kcn^DHLEoSOU3)>)9Bc@b9x35C`CQ^RD!3;bjQZh%#gPgntvIx@M89D25h6b%5Y)?6+#WY^zc32_q`t_TSE=tY~9p=A2DUnGH#&^`@GGSZaa@)x%u-m;lCefBaf;K`*azzMZK4-)w0}M=@tS^8h%GYBERy62iauvedDj94<7bL1M9G34Ix}cJY?(u+$*iMHaOm7a9u-QLGhe*l9_(GDV8-y|3PD~0<`G(v(v=i7?>v#sr_!9Jt((4&)eJ1+tWq8M?C96s?n(m*C&rS3G4i6A=7!cgpPf47o!uzxDVv1LzH#2~s7BiI8OSCY4Wdr~cdJwfUCN=mDIwIET#6t@_5Vt>a!LcDJr{j;H%nz7?MwNhcu4KD;+Bk!Eg?ug0#?Qt7BOg0@HahB*au#_!h#!p>4V}A-?pSdG<PY&{nMOUpTFN8tnsrU|csQFZpJzt&P<j4+Hhrb!PeZT(iphk}-cJKXCU_okQ5_O!#iT(2I^(w>4TUnbLB*jh5HN<v*wFl?fxoBIM2!iPjdXUDsVRv~o|i8>V)3O};9<`)W~5?df;4>e1|butO605KYb7c5KF;X|^b}}-1OdOuPa$pGuS9dm#`TOa{j?Jn2}#dPd}XfLYOtcL`UBF^L<U(dCY)-m4;Xc<J{{)V4$Hu_mGmmR=@XaKp^-FYpymn_8__mebv0>jY|#I{>~Zr(FCLbdd%MI-_>NPJM35)GMHVai>8Y#Ja7^vcHX+eP)Gs;+913`BUiG(FJW!*-L9faWmEG@vc2nM9sdr5Rl#`^pM0U8U>(xJ_#3gBp7V|h(dbq>goU_m9x>Zn#KoaLW%OoR5RQuJ&S$y)rz<MQp6Rnr$^k(?d&jda~R$hkmAkX)`#N7B^a=td!?FKM;5&z_PkFXaa1l6b7HVWO2EO4T0$S*R2Bu0pzd7+BriTUYS!h3@w9ZIU>Dm1-#*Bt}Ej8m_i6N|HT#wJu|u=Vrfz>bCcZ=7fb1VegG@xJRA^@{0AO0d{~ZC9a++L$@<&wjlkteH_MGe@FXTDPBI4-R8KT1X)!HG#L3n<YI}1M~(>>=(b7iBU{fbAwmL9>KxF(tlLlv+fhlWAuUlcSI<@g1p#mk^SM4f7ajaz^sL9-R)<Ix{@Tx%<H-qyy+cYJZwiW8Y$%IXv6U{KE~Lx&n4clfqO`OBcp*&A8m8UA`rzAImJ~^jd*JVV}wtjPjEXRf;6x`Gke2|H%7%8wkg284XucQ5yOL`;dmI^G^JO+H`p}tVt>_9BIu+irqqCTqyf)2io@hsPLPW5^<=t}j7turY=>oXjoi0e1frQupzC2eHZ^l@5j`5qffSpOKrVHJ1AAjJc)b?S6p?MEhu>LEetgavb9l_p%I8*m5xFk;Gql+!MA-@^uXO$C|2PtGs?ijx?kT(n|2p5VmEiDrO7P-Q$hcR8e>5jHj!`=44XcYd2>;x<q#ec%oni7HBM343>}X|{#JrDEw5Tmg30<mBQ{D{upBD-BDpFqz%btopdu15tTq+9g@dzb1QXIO;8g3zJ6s!2e2aTR(FLd<&ad$Bz)r#1VjIORrn^-XpevhGx3!fu1Id_gvF+bcj>wQjh48qeGb-Mjn0E03H%dpZ3EY)*RW9hyV#Pb)!o0|W!b3TZFuc|Z0Hu!}8O`gyCf<u4Ef&I%{eVm0r9nbEZ>bYo?NUVxAcGenpR)?@}NNE{0sLI&JlC(l;>BHL#-tH$D1z#|uPM0V^v5aKKG&c5+D~p%ShDXm8*0PZF(RJe?X`4^l-XdktBHKTyY*R`=?bos1Tn<*-j{KVGZGEC4F2x43d1Lyh>Z0sf!)+nY=>*t!S|2*n7@=5B-S%tA^42(<!3S?3fvk2Ac^}K?<3Y_su%7)3jgnqki4dn?sby4e20A(`8lM2{!4{fq%OP{rzfS1fm?M=jiJTA-95N7c*~PyiC6M#)#?l%A(1dcgJ|Px*R^UkHv{@CWd8@*A5K(kS4evHIs=K|mVQ|Y+xMzY?Mdkau^qt+S7?=aNbT`+aJD#(|owl4mi9lBCRFnqek$DZxn0g`|5%7P;2_cTg6!>aPz>=ft>C!5y`0vOl$@cli+%gFg6qK^F9%UNme>n+y)Rgw6?tYO~2LtiN8WA|!hR}XV#RFqhNVzTg9@vX9hDEs?z^VdAp`mU8wgou6x6|E-9L@KjL5>+<ITRp)bhFQxU8AjojTiacwn}e0{x+Xk=?KNXJ|I%#!~G;mGOsK-BT}5+B36bk^+HGg?DT*K5eUL)K!|68sU{t4V9BmSwtDn_lfTFv-&Pc8rPX8;s2fwCov6A=aXWcWcU~j@;3L&vb=E8zgH5nGmz5?f+UmC05R6He-z*XoqVC|U22w&N5i#o2Apn5IC8upwE#);*L4PQQ6_BORzMa6EqIsXPQtQ+PD{@Js%MPMqJZMH$8!?}umfG%#le3afNZIQkMN$X1|EOrYW~qQ;GbmuR<U0m&5#iO#xyd94DNH5P{iChJA#2W-qF9j4PQ1S^6dClg<FC5x4?IU%XttZia|4+<T@6<7Ir6eRk(XD9EUkr%q{#AsN`7o*oA(`s5haHfgq8TYTe!jCGx;}ZV|*j>O=yj1Bb!1bV@`~m!um%=sa?ohQUn?pETVI4aSm5!KE|_DBb%z7?94LBxr$UJm{`)_E#3#5ok6lxnTbIszELs8Y9aWP22x@QE4t1<fJ|!KdWtqewJ^tU$0SBi998ES{0V;vJgbpGsD18Lw)1?Ay=MLb_IVsLPxa4AjGCG3d?j*GL`wIKSYc98yJ>_O>#M{}e6hegZvi_MPA?0C7@=WlSKhhjTK!$!MYf0)SyVBD6HIfx6O!yy=v>9Z8%7!a*r6p5g&2)3vXyWR4qbQ?ZkeJ87BdyVcZ$d|x?qk7er{VDIS>|KZwX;N+cNT_OEijnm1PQ#vt>3tJ~MNui)vz(b1ck^^hf&xD}ESZ``EJMrrG!=H4u-BbFy9tK-Pmz7z;_=7)F?D2ax!^yos&4iEt0a3T6+m)F$wB_!3ULElElxwjfbNg_l{4VspUZ$<)ROJ>TI{P>GcTN|C(+T%(~eZl${=h^R;i9|j!b(c2T%_ywLc-5N}g)n>3OXl}*jh;<mEg4tf**1VWc9yYzp6QuRh9%61FK7>>|&4wJuOQK^XH?AyLI3YQ)t;7cWSv`VL&9`1Um<H1#T?e3L7siO35GsRclpIPl^>#8qOdoK~(ZC}Cycl?cP`|HQr9RvnD=i3GyO)=OCcr4&gb~TMWbv1WT@;g@85#oy%`eAVl~A)`^-GcmMu}KXfTix38F8hk1-3!ONtH0zCXD=%Lif{qFv>Ao^*avC0+7=2M-Wne()njt;rql*o{3BBQ%`R*iqGME&VYQS&;|n<L7=O6tgUYUMjO`T=qKgOQn?7VL6aTBE|wqy$8tiCnvwmcLF`gV)bpkHazlCiP3xBZnetMAui=W{L>;o3!J{`w?k379->)yVgGZc%HK^d(_|_U_9#HGISS}7c#&jHf9%0(gTOc@QM=Oqu{K3~3S|WmGQZtT3)RGatfS_WCn&Q2A@K!5@XrQ_dFJ9qQwcu=sqJak7-6>l6&0OMfG+iiQ5*V$=7L9P#GPLp|*KBZy>L-zGG&##6WCrHpH1Y8|0KbEO(NmuRb9sx~93yy^paV7iYNShNTY@9TpVSN&S-mABYLPm+TZ@VN>>^Sbab%;wgSs(_<lF^ckgu@usvQzo*n#Cgxo|pDuvu2abLKQH1W|ua;mm`h=GEIXWtxAPVqrQy04NkrGpu>!iobZv);b342m`Jt^^|`@;eM=hf1?D59uR?p$nc=Wb04dmR4*a0haGQKEv3Hd)r&0nuh16Ul}Q~pkY|C%v0W!7@axPp0N5l^UMR&_l(R*Zpm#@WP&6-<*oOAjf2F4afi^d)QzwZYikFndj%QJQEOd!TM1&-3^UlYlnKC5+sa*+iI*qVrw54#=Li}R=)Qx`jX@-!^$pxFKsQpTlfUP2_R4(<%xB-7eK`5f4w?F7>gbd!#W`(NoTJ6_Jy9D$s&Gop+TV688mwQ!5J-7xz_g0cCFQ{`o=}9j=1eP+nJwr@V!m?)0LjsYcHxtEEMvtbq+^_}O+_B7*D?r6lh{QF3r2WMcjRw!mC|g9!wcFAty$f$O=#g7$4y)FqWfue&*B#s(v8s>3eeYr2ZXxl4n4CtYx`Gx1kdR8u0wOl|+~cTSmEQddK~Z1VlGaSTM^UUc49!e+-{_~pgc}Rqfai}Ec4tWu(Y(Jc?mksOY=eNX2ec1Z@g`~iDm5LKjD+Qt1>Xh;mXYc-k1ui(cGfSKyca@^W%&#WU>ktY7)g`TY{gBi&>$Ha!;iid11%aew<7cG$HvaZ5v(|Yx=w<vI3A%_)%M96<`;tHIrs1dh)juNPk4)kKEg4#lCq$^4}xQZf$wH1!pl(DC9^t^jAeC`bNf**9XWYUE}K(qPVE(q%RB-s%2QUB(2^LbA_HL}Qt#_0Wr^3lqzMLA>1Hv84s3b8XvJHbVVrK&p(|L8?ikC0(s_JTJQ-z{_JW(xojbKijUmUp^t-CruZhXp{e&A*o^nDnkE7<Ryxrah#2=sVIdpq+x|tdbfJ4sCZzX(RZns?)$MJC1^6dv-7J#tPoi#8;^Rbh`sR1#pRcgH%umEfo;vtc3d?+o~G))3eCpgz)W1T+(8wAKA(C;OZx(42W%fPzs`pBD7XT@YD=0dCRj_X&hwv26w4bPM!>Z4Q(V5^5Zr4x_7r`M_l2U??n_wq0*6=UZ%IL=e>R3kko6m+*D6^&dYXbW#lx!IOmqs!@Vn1AqA{g(&Kwt&WiIl|Jb9zSngd|HC=PZMe8(x}yiwN1{XNpPuTA%~Gnn-i>~w&LkTiHBk#^#l?T&>v7UK0qmP%AGff2!!4%MGb!g-D<&gK5(0=zrD$!*D4Z%ww~damU4X<B)U~uYvl$I)@(MSkpAWpP#Za6Bxwv<%i!13NR^5KYEW#I)WeH)W>EbFitQJ3chV8Aw(rMXiGuz$)o9G{D%`~?4zGrilyTG;$Y`No)ZdShAvn}+@TZ=h!$mQIOofv`ld>D+pz9eSHC1kAV0bYox}o3(>pi!jccn4(dqPaE>G&hMLgPLC&HuzeIcid;!$<o6e`q9hXk6IE?xnG|F_>`o76)oNav#OR^WA4qO33Mx8alGD2`J2hC*m3cgQ1~PD9LhA&JZClw)yrF4<B11qY6(?5hbdjjaLkBAi*a{4s<M)6tm#GO4CIy<Pb>PA=P5GJ~SFeOHWpFMZ>t_@n(EL<Q^h=!kaPP2ajUx7o%anb-ltF@z7#+013j<(3OchG&k!ilKXI`1GL2%AFHp@?z%PtunJ`eQRfdsh^V#q<-Pk20&geRTfr_?j42>hcWy3cZ~(|_3<*#o3nXJwb(qh3xnTjr>#(wSAD+GUVWzjhP#}@rg32FhANMQHf~|I}637I%k7PQHT;|+u@5B0D2szqmja?6CNUP|eP*mX3ywX1z<iWmVmTkj4YkjlUCJv#?)s@2(bB9<tv3it5;BL)$Use$sr4FZuVjks8kb@oMSj@q!sN1S#(}S1+8%8vq-+sR^*V4lL&K}kFZ0q@1Bm;PFN<+TL7#qj*6cc;GD;Q8yo$*e(;UH3CWu{Y9>7=tcr?l1yoS=BpSLWTu2!gEx(Fglc+}nkKQ80JP8$RH|8z**$gUd_hP*%M;`fnzXDq2SI6<qpnpP{mf;<@G-cmheUOVue?hE_a5xk@crWyrR-FgXwb)2T@NF4VfM$2m7^jQ`Umn1hPdTRd+Ob)CeyHxNUKYA?2dmIPBJKGg8o;?D67QXGPLnvPClbLM!4n_Fr_-y0o!Jd$<$R<1~CF8LagPE0!!3;$bXLJyD;rCMZ<(dG!%0d4BplCV4AhU8b#B$*VihLJ&<(aodZW3TC=(|eic<+R_t2bQ6?=oe*#aV*l}G#3T@kP$@e4&p{@cx3!z(Rf>Djc7$C>&TsydW_Qi2w8aM;}k>c;DL*OYEgC5Q*SMma53X(Hwa}7TVOnsKiKk8`l~&-|9GMDxqHPB0Sre6Ak?p-<L7hxv@Y?cO>WPeb_zfQ>cL*J7PPuw4-pw!Pk9WzZS$&ah`N%f=V#2xDuxyDhpY}@O&rpFnu<n)c^}a>cd$RD6qbmFcn(fZu&ge_pG9o1hl&9Gh@V@81Y4$h7Fx>hBR+-B?DNo%OwmmtGMVknV9s!u$Z+LHS-Pd`2N3HkzRiSVzzRq*QDK6HJaWHGJp>5Y<|e9|Er%f3u4?eJ|3+qI3C7ZFFf$149mubfx$epL&`m7Np!Khi>!rSR?jc!b?zDvgt;ctRVs6}|iym6rc~ns&nowbmTw(6DXk+^FIk%4e^#ES3-qM;o4TFrQ?1;G&H&l<(wFP-+$Ok}LQnX-}NzBTOqdUl;@KA0dqk=8N7Z>ouAlWCa{6JC+3e<TFvT1AyW}g>&J*cVdCEFdN;h)q<M7OJ%KklpYjs`N;82@1uJ?k6C-0pG*#Uyigf=oo2$m9N+!UBUKr!~LSNNp=?P{QS`@T0;~^`Yexl=xD6L?euRhrwR1k3M1GpDh*NlIWpCK759gWUIG)Oa&`6oh!oAY9T=|j+HjbhM4$N&8W-uuB<B+L9n+eVW68x4TT$aGn)J@AKg?z7{pa=Wy=M0M54j(h_6#sndEaHoy4oOuJ6djI8Lc+?bl%-JvBb>X_%8D@YB1gs8DJR|Lsr*B0Z>t%BFIe92sJc11zS~t0ly8x0RIW9kki@yyB&*h(k|A-EF<=w7_!V5;@E2no<U=8UUM+j?^<Z_EohD$6@vOKKKZ32%|eW#k)xFN&<Ok_bCEALQO=|HPy?YJAYKYF6g5eNR;#kP?h%WJj_%0t<Tdj;1Y#Jlup&(n#aKtn(gy+>fD2Bd3hdJCE=7qRRQHuid!D@y#Wkxsbw6Nco(nCPP1dHa`yTPe}G54roDBHHgVJxJMtOL_)=tO3=%Etn|#q2cNS4}S~Ne~n;wNN6AD_Vb5V0tx~A5{fkrskuX0p^;{^}SD9LFfq(>Lvm^@si`ZSCqj7Q!wqg0mJ@P*f_q=_5VM%y!}q``{j#Fpf!myFe{*`MBH(1^sYDSyB$_zdF~i!{Mlxai0yN~vrw03T&#D&@h*Kk7EIgidm90cA(8LYti8j7P>UJ6csJLx4)5ZD(CgXRmsWjmoBySltJARY8%w?=6-#Jc(vh$kZaQ#=VhiUdgw1^xn|O@hiJAL?c?VaXH6?=$8q&xyuHbn=^7p1fEhjxrvAHy|rfW!MXkDAUk)y^}FTStuG)TJT?ob??YH-9KLc04WEHH_~odMk9sKpm5(Q;xmZWkz`Jm-l+KX>*M|RDERXa9qE<A=OVo@lmLKMxUnqDOR2v??{cLB=XB@;EUBEUF+`*R#$1FJ_Zhy$vrZ3rRWEdX(_EO5-e*4L7ZO-?u79WFGN*~GMxdDn%8t%9sif88$0z#tGo==m4EGkp>w)ODXLUnQzgMiJG-EW+LwMg#pH!(%@?Q!nF{uDC%)t&hPcOxEZmJZ1MQGzG1a_9O1v~b~)gGY}_7_sPlImAmWir7d1{A=d*C-HZdR<-GnGumZFJ^1HWCuR%kw9A%b2bK=M2J}~Njr$_dL-Q-~f+1O@W{hIH#Yf}NPfshm-JSZ<ElRBoygcx9R~P;G45{e!nqXu@3ItV%M~GD|7-K!QJc)WJQSEEeb@0z^GfS;rJZ=2Ay~ls14EX44s4%WZ*^{$lQPt^GeqPcs9530}Y}D3C8#U{$=mUjGT1v=@%?cY_RxlY78{+Y+SZ5J-=%=zD)>yOnCJIj(^yXFEETZ`1!tCkAQt_rPQ9;qUvWW6iPu9GL+f1TC4k{$tfqp77k^%o65|X0)Nr<d?6Q^0!KG6|#{Y88m=FKsbLBDTaP`K$RY+xTw@Ptt^r~AoKzHO^Ljl9EYl+`?Lv>YqG>Cij^1Qvm#G*Vo~rd^>RBQ^d3B|OGhSLH8t)5Lju@Xj4{+xOC2m%t+CM>b&wh++fPcAz0jaxp>0x*Y5c#y!I#+3;_zAw$`kxd);Xl6rzz=4hVTSb|A(8h&|{1i83)RHj9A&Qj<2AdI7+DJCm1^I^dVEAlPaJbit-kAV}7#ZnXr(xOK~JAx{L5$EACCzlKfQR@iG?q^CYLHO-(<4CsC(i9odTOcmOeH@JgG>~M}|C>(_4bd4f<|A)AGiU=Ba(pqa&i2Zwv70A9_)p?t1bkX4oVJ?o3!013E?RS19lG3jPOYkKgL?lJ@xT3`{VV4Kxlj|qEN0^%hfocCOIG%8dc$oy(s?kD1VU!}Dg&L!5Y9-UQ85r1wCFGk-~e)S=G#{#^6ZO#5SKxr5`kPt#B>5Z&Ywg0PVB0oOb!Xap$6gMsbJKPo-#_FVkYYDggKarRKtNSIl$-+z6%*6?@@H~GBkaFHbs>e*2*E=C8Nq}b+Pt(jdO$rfbkOtk3^`C$@i@|_fLY}9p`aqXVqK{Bp^74IyQM9>P5to8E|1Jz$mN$=tofNl{uA-yn8u`j~;F*JoE3>J{r1Npg2WY&o;E^jdX=WzkcTE2WL=J?hp!s@gSxAKA!K|^ySkg7Fg+oHJ95dQ_W>F3?o2h*hD;%=V_cwO>@n(Ymqa{%L(k)emwF`QKA#VUkFqXV#MvDGF(;?`zWG{a~?`~^b1Z|4aoBl)xYoH-*p@kPJ=Du3cehsd%5jh8EhFs&WH5Qh8)#8Ax_Nw9r~h-S?t3jHj_h%wV{Sv8d9c0a*vrpU_M=b>2`(Kki7Ux=NEHKqE6DBZcR>62)cH2u@h0NPN6#6u1GZ7;y7r4L^Kp6|A&W-XjgK+lnSI|I^Ntb1cEq&_1c*07i2h$e$;j8>V)!b$a|ms`~PRjfWu`##vml6+LSPm7il~ZH}Qmy{*dCOO?&~mQ1xyL8#6<I9$fjXWG_TuCPq>bh!|XlJ|)A9cHQLe_>{s?b17(93Yz;rzb%st?9^J#o^9hPxW+9w==k%Tm7h<i;XHES+0UW~A3qI%FJ_lobYCU6+}QC2fCFXJK$>Gv4s;yO(!&pHM`{)o`_VnLh$i@Hcgudtw9}|%=$Xe9kZ0#0sn|qfnNw)xO(L-E+fW^p4t8=I;#?FTq*MJGRirPcW=P_VHHa>#|KI_YYYiCq;PYl}{XzXvDrm@+Q`0n!*{OFKhAedIR$1dOJrsFZP5J|7?PPRwkpK*uJg*k<@7HBAG;qOzFjpysHeZmK<s6tvwRH4b*eiUD3cq{)E_H*pWC|eY@^MFROAX);IqLEtCD(3VhClqWWihOw+c?^6&|GvRW(pLbu?j0y1IByJII;#bUve`oTbck#W9q3L@G|=JkqpBLKm&W3c)`-bRxtK8iod9YSbYlx&0fhEn|EhJy-MpObYYPVz;HTqgj~HWS8<y6CprpDEQWNtFg!fKhcp2$P9!HzE#wMVDIl%{+`aJ=3B&mQ>~MPAJ}s(GB+AS#WlFmOkXI6qV>da5PdvEHqwW+Eqyxf#$we$Im0bbaRt@bXJjk#%SWJMRF!pIWJ-mb2;*nA!`v}6YLHHuq`aEIut~_ofyB6%wbVCbF<m6cc!is1zN?-;-8(ui&n3z$Q-8cAVxthHVzEjq0LaYO`8(xQ0c16R~7*8=!iR1hj-*l&?x*)_l^I?arh{eG$k>skDtwzX2+i1KX0t&rS0u-C=VJ;1#k=miHe42I3>cst<mNb6KQrQf^@%jTnTV%`+yYqq2!`QpI=n9K|0icc0bKK<M#_OM+1VE7Gf9eDYP(iX25f8BSlH!WsNI8+&*J~1Jv<j6%up2srH_$B{++foZW^tWEdPd>=&hy6t&7m*DBt+<c<h}A4imhugYZoo~bV52|BX%B87n(9&gmH&$X8;?ugNN+Lx-RA%h@O}bl>-Wb)vq#NAP}IyLJh1|vG@0T1zOq87+38hEPXB>Imvbhv~)Z|=e)9k(L=K4pm{c<@H52(nhM#Mt;auuxYHXZr3f*U42E2FMo3@9+6%oP`)nHO&6=1#y?ep_5xoMCv6q?hz73*6g1oUon^itA4SySHP5vJ>b6{It=$bik`ypGT%AcnqieW&hWZkBW3?2QrKRz%HyN?LwCdY;IS)###$zz?iqPKbKL?3ac0^#cA_6h&=JhN))GowV*3cTs=^ladm4D6Nvs-e=*Y$`1$f?`2t-nYt~?Z$%&3bjgjBP`~gboA|*YoAQDC*77Q7y@t`hX5F<UZTjwGNw15&x8%M$vp56N)97cUzxhlAO#doMVf9$eyPS(O*euqjInMmMTmBeXCA54&E1SGzFlwprOAu94i|>%=;Q}zD@;7WComGDz&pxaH(J)H*?b=$Pb<sY6`g6yqXiluAa|+VCRU|DwlA#fv`nM-6vh9qD1-T;+!DNxM~(=;3CRp7GQdPQxlBZ!IZ0>>dR}a(yXdOdUkMJZpo+vbVslB5lrla6;e4L0)O=Yt01CR1#xPxImd41hH7hhjCt8TnRI3`(5!C4|#|8`8g67DZMUY5!Gmz5@SU<j9p=p_au8=`2^#xw^r+K(eE87eapmm=CY$X#AyWIWnv-t3Y!(j^aP6p7Bz>tW+kYJ}hW^BbyDqeOMz8U|X>nHoVULx7X)mY|6x-<k_rZYHkIp<>X>!e#T<hDO&tKgP7EX!+<ri$zgoPiT|W(6LdF;wqycU#ZGaiE)z%S16)gcL-$Mjx?79H0YS2aO0q5ta)P;xbGttfLJaPKCEjO6MpBC|64yMF3F;`oiOAiQ=3(1+_&+gcyWHjXp!5-PGdPUf~5buZCUWW%v1_?2VD5zD*h>*hF!{-14UCjT>i>Qj5*1o-7!f->ld)G!hEG6tz$j;}w$AbGm!pOW^t($S>TR_rS&dCTy*kWC|9sPbaDMkBiy({)^es4{w<6?7-l@-5$YaCm1O<J&exLEJWqFkNR=OvLUl}Vay8l7<k(+<0FkR#Xyii#14b0EjI=N3-K@TwTJMcIjF;H#a{nFkg!*ZqJLX)PnA!LanB2wm<Cy_EhOtQO}#Cbk<L`^L%eABEock8k&%K9wfFG<c1J}#S4phwRym_o+(i|8P&OA9_@pIivhrR7RAYMUt=3Y&vu*3AdS>I!1tJx#R}0iwhfR%jF}vNVT-73lw0sp&B++FD*~t2jb?j2lAZ(jZDNrWcbrXY_yU@3r!Gg-eg_*TFU_qFOY(AfJ2-!%abskYzCNr@9#ITn>34B4YT6kMQ3E>F8ZrDE#(|;1B4YzKh0FHdXBDmB?9+zVqjx%h=#?`wBD}Lr`i~v(qyJ2?`?y4cLxWB2#TmuAeV0@@*ykgLC8C!(EzXdA_xU^V$HmS_srPGbTLZzYf9Va5(vjNl`ni?K(M|HaR1Y1VKS_6Y3R3!V~QWe5$5>Y<}<7JB|4D%hJ;C|qqz-m@HEP!@lW&T@k2)34DaL5#*oX$=U4J5Mx+f3f{eo8gN<eBLFKsuB9vo$`3EP4Bdk;GQO0P$=r>lT$jF*TR5dafOLe0Q+S6`pD+F?wlXdxNNYo(=7J4WVLNPl=QxAbzmBZCJW@9i%sCVD4!Fju;Mr1%5Oo=qa%#{DCRvjwFCVocyo#Gw=Umj2$P6WB}}A*ia>3@-mF@kZD;)R4`}dMvyO{A-gg(7}!)`Cbe!x&p!nhhZJuZL1sLp{AgcIGW-S$&003^&63=bp*gbr(nfQc0}T35OWkHT1)^sQBTLgO1_zc~*Fwp{?CvFO7~A4MQ~nO$B%UPo&K7a4{MxPb;0zO)a;lmfWo3z!ddJ>+@=Q^+q0vZ2kQ2+HrMvys576s>nuuiJugzw1J`An#qV`%lCL(E$H}1cSjg7A?XIL=$S#RlA5gmnpvf4$5U)2HA)3@d*-=c>R9)RTMWiF>rHK{ko&)$^<S6lAbK9G8IV4&uMf@=24(G8ESI|7ApCISV2t%#DvYKV)!mR4@^7oyzlh%qkw<+*T2h`2|>dV-vf77Uo~p7R8oJu1bOx=JR&k%36&i5y46OxDn>Gmn6z)uoJIVfNf`biP3o2gLZ7zi?8^{A5oRo*Ramp>d&43{6~caG(7abY!#>>uPl&x{z!XM$69g+zcHdb7;c2@Iv{S8(mE>;;ka~dlUR^G~l%h-*^Kf@Ld5{{99_)apN-oG`1mRfosvO*ez$7%(7MxX^is4bz~T33**x&@_rO5q9wc-Kmf-l1qfOxX<!$L=LVy3Q6e61ha!}7KaLH<N(O8A>m}*s<vN~cdFUbq(y+I84P8$xGH~K{XQIBnKYTe*UU>afqM8;a4~Ncm1EMgUy!LiJ1aeI}=75@j2z4D97vm-s4|Mpe7;L)Oh!T`UD-cyzYH=Rp9R(-O7ytKc1V$z;Do3}MguJYTGzwO0P7tq)Sy8{{bNxqUF*JsWNy@V55N6y_8LCJs+bX3Fs2J9?^~Ak`YuV;;?Ei=lFq^KBcM2@wI<%%f{Giq04M`=L8b`Ljk}c3r6Xx4$8e2=~&xDfJxRHyaGd0`mJA~%%|8y{5&vKk?Sjx4{E}N4@^fSY?O*!4`KtTI%Oo2_q$!gg4<iv0s+&U9eAPc<~?8vTQ3X&JoXSUjigbj^tL;=Ggc3+4eC+AfDa1xK0y8Kfo(4p3|WS_?=M4g@0kSmCsh38XMrLth*IUt$_v&`ry35{gK5-TWaDR1);h6mc*&p9(<{}lCqJd@|5XhhVFvI$BtwGk|pXW7uN&XSQ|5g5g^(9exqk)a<+3D+ZTZJN0F;Dlk^TpeHj9h$HOqNl#>ua<F7GxfA-w)k~S001>Z|NDuqXar-H6SL9DXXrfGKxr!N+)&pRjg0H?81#L+j(_8poc{|JmeMhp$Hz?X5WQ_SMN3|`r!fD_H#-NdZG*f@IU!c~?Za<$0?T`XFXd>;M;p$<sG5m?8<GZBlV7eJF2OeoB;g9;(X<UhvD<V`6d>*C9BE1Xdb~oU9AQ9K8_K^GR9cc(yBTQ}=*-Urf@i#r03LqLq4=rWdhRX@5bt0A!6`i!On?3&sV~<5(~=OU=kR+C`At}F6$zE23*L)cLlkY=38O$0z$Wyfx^)%r6{@iGrTB@H5RPL!qMrQ~PH1o$YaW-$gEy0K1<%axdjHH@p{Qrrz|X(KN`LKG)TD+HM8o#s8DKECjolmFKxRZE7hCL?O(=uE*+qfC){HY-^smjOV+%MrVVC6=>|mCpjEVh@_v*qtX)#7LGjd+Hz?&D=GAe!;ZY7%wIU4M&R1PmYh~7s!vC+Ot1R6=Tx3<kLSa2f^5s%(Kh1{R;3m~v~?l{&4by^{yP)W%qsG6vny&Zh*?!Ux!`n660SygzgOU?iyxKt*c&<ITGrEnGn%-+kX+hMv$W!YFz-O$tU^>?&MArFO|5zFAZ>aS78FSX7C^pDT#qI8#f?)=AS+sA|<qd$f&GD&9I0nHCh?B!Y3ItPat1iYe>>N<a_jILRoE-NN5U|FyX0#?FI{P~IejHO;YM|ev)u{3Vh#&qExr$X?`NG|EyNmAC>j*6^BXHOMKpb=A#OP@?ZQ+4HSU^M+_a38!HZ4VoAx*vv$B9)*`+O;_<y+8TKTRNUw5#L?S$17IhTU*#v5Y^7ZmwasD&%u>oT>nTDEQ(hto=`gy^GFIg<+Ds1BiFcN$8CD^DR5~o+Km>)Mj|wUxGn8&gh8hS5;?YBylyV{6JQwUU=2{G8Vzz2_D#qY-S)nQHBb_8#7SrPj0a@9KQoReb|OwX`57{Z=J~NpA!+oVP~e1%c#)t&zl`N|C^Ol-zlu=VBodZN>w~hxUKr?5ieHqf(I+!Q(HN;F@5Y6!SR~{nqA;l|V9GVjIcJe%&1MIaTDQVT<`s-sj&N-ZLXtE&N9s43LJhs=LH7junek4|O(6!!FxY!yD(|o1HX@(?=?u)7MrN@l_y>kp+e^@3NT)oSn<LEJ3$RUQq}9fMn)LS8g1T<GZN)VZ9I;OgUM)WqFjeAIWok<azs^FykS>eT+AOHNk35;pKNIT+q~reRAPv0tZ8=b!UBngFzmZlkk+>YM(J-~ogw!cwWU#`R%;jo^P*KD&<nZDhxa)v-XGPXkNGvFudDw0QB4mwpra64(7Ty%^>^RrC+%h~6ycKmbC%nYAKW&`Vp-+_{@t(&ilj9H&l#mX@pCn9f0@^l13W1S-rh_kGjz0HTa51>HyN@169*FL5O2@~+QuEk2{xr}JoIqxk%qtp30|n-MntcjN0Ps>EC@Aq+FqFPJz*rL1G;%qO@s5AIkp@=u#z+|59I|#*6Cq~&Ea8SJ4H~;ZsFfw4i)u*g42J{8QUC<eNaMDG_~3Q=JpeKN^c@#?hiQvG5l;411KafJzD_H)#)6nT&Om~!4iIh38b$RMkgp-(GL8`2OtadwxJL%#4ISK&!(lkB^wyh&=7!KL8dx`K9K}yBSrYirU^bX?&Lewbv7Zb$2?-?9t{9X_cntc$j=piQ$Zl3>r@U;9usOe0Mwq2$4Ye3tmIz2S=K;v<W^kNM&oV?hYB8i|BnCldG@7A-GMo>(>vJOUPN&7jGc!$sUg-XlXR(!m3H~OU@%?9)YKF-|Wecy$O1pf2ZrtSLLipGrcLC3QDI+kTeIYQ7mnR|lv7MTX^<bgQ;2FZ?uT!8*>h-(6<pp6FCgWqI7ZoY!5!k8vk7VA1^Z89P&&R0b9L}aNkz+#byYUzt1Y622a_`Ln4l1Fa#fc-D?~Kq)6WR~%HJ?s5Y;s?^Wwi<;qMRHc;REHam9fGIl?IjA?SSm---}FeDA<vIl5&!l_S|<7W-dTxg`coLK~xw8A$v217@Mj@qG0lBzVSGvC^{!m`dew<U~djjsquJrFPg|mFyPO<Ad7M`oN4VnrCE1FW0}pXvAe7bFx0G<zkt$*9p<OyQC{Q3vJ=jjAGcR%oOPzEXlQybvbILJ6tnu@En)eREkm&wc((P-6=3SI`w^x`lvo@*N)V|=s-*Pj=_4jF-m4e#l7M=KGgh$h<!dTK_zXnFWE@DYjUN(YS__O48ZzLkEmyMv_@YXVfgs}q7)dS{{QR5{?(bDXm<W5pY8IhE_lt`3J|;l3t=&mJ<2x+T!AxU|zAKSM9xwGlV+~R0uxQXV+LI2g-f4U3krX^)n_z~yiOnYv3CntkoK!n9L?@oqt}}yt9qhvgsSKkhi+u>}wd?q@#Gdj8@a3IK%07HE^#_=>J*;IGfs$80Ds+6bF!~gp#fK(R)#akyFkBLP@txg2PO#08q2G*7_gc|QvUM_mF`+yG1mtdil4S|&x0g1A`!s4$BlnBBctUZij1)^SaGL!8ouc8dPM9`5P0q!@KLZBv>{dYJr1q-LXWh+{lW{`VbAyKFCKPK*4{5yxd2+bB9TxNii&AG0ZqvQE^@B%KMi>IKN-8fBs>lFr)9Jc{X!nZK935#-<9s)vj6o8&G0TJ9RGmIxMR>Wgsh?LAJ)gK8<Pgtx1#02OZ{Q8|07Wh-fKhoKJ!pvG8)Qou>n*)lj9FL+aR2(~;?R{~+5f>|`02!N0K(!W9IP8VAs<ZCRIgd35DfbYTuxTjgUE`e?kO3t1vES7s6~g%WalCepWovT-vfU1Qe?63)H{>h&DK|6*9LmKo3}voX)4rWDOe|apnA`E86z-g(SgjA%_{ImGf|a$RO0pH{e=0a1yVYGi{6DFN@Pk@e+g3Y)E<kNR#b+q%{iA?sG+-aPqsJvr^h!&nCi(M9|!)1gbQmy>@WAccrlSAaFd{SYsKf{jbd27FmqB);cDYruTWpoY3{$RK^ewxh1$u|>aF;*7!XVIo0Cc*Ou)Bg<==%A-<)rDa;1EA#TmP#mFm+i0jLY3>-nszQu0_R*zax_^`#TK>xlBBtk7Qe#*Wo?Lq~Hp+Qn^qG>MjWp#XIXcOs0<O<J?>eCNYwLBCc)#}Uv~o~J}S06c)Y=JcY#rh1H5_HmP<KCOyIpuoWMtTX$5zNW+tTiGqcRr5|JqQ|Q&yd?JJLCum)?Dda;u^=pX<@YtkqZ}<Gblcu@faHV;(8x42mNU+AJOKJK5HXzLSviv)!Tlb|Lp6?KN&c&RTV_Gvp;Nly3X*8AbYx}49Eo7ihP9uO3*#}h47ml;dj!`2{JRzApS1Tyv^|{3kacteB&CAd+ca>wT<kTsRqO{Wv=WMAon|;kkj+PKDplq&X>s9DYBWb(g4-Dk>8k3(j{{%YE+Iz@Gz3=EdwwggQv1|)3c%Z2ZmRj&iiT&K%KMC`x+rUM(O!x3wJPcpqz4iFlbw|ZcE!}72<a`|uz`44()kBBZ#wV&K>r+b&G4CFTfpp3ufdw2AB&YEWRsAzCT5woB?1R<z`u??Cp=SXBJ7p4dws!oR0w;-+S$-1{Hw<SQbioYZhUwQ;0K)!+h6?u%CKe^yT+q0omx2x<Bn&3o_`2t_26=jpo-%}p;-}zBO-a1{eVx(7W8Ujg=S%qs4@(8z;3{R-!SiII=$H8aDl;TU<KC~SgZsc0-EeBDJ!rnOB?e)3vtdZF45Wg+n4_BQN{RiJECoFZc3UZ$Ff!cb4q_o=YC3X0eAwm0=)tjwh#xV-v;G~iv~mw#>*Q3;DRy2OT}dsC`C{u0Wi3tN;vW|E1eDnL<izwfMD`ZkVBmWz(g30FefYSxotB~x6PipMo`Fyzqh8Yt<Jvf-+gn;vbCAD?dH7GDZBRFE!E#?H|NY8nYS4>-o;d1>ngYRbGy1`hy>+dtj*0n+gqL8sk)}GD`We{jk)H{t#_qvGuGC-)pq8zee?Ca8Z-7y`L|bcbGR*gH$Ry(^<SMqUUxOrd~J!!ymEuCbuYHTU0>c(yw^j~U#YAl(TR|lh)_*tfIo)E;IU+`2E*|9jlJ72Pekc!uA;(R5~>C>I!HPsA(H_aw=|vW?Y3q<lhKcX<qy~aiZ3P!9|IIy8LAltm>w@?QyPV2zLg~;5(yKLV3%EPuQ%4t{Hh2nA|z1okRT$$`hTnQdvmXAyUxuaud`3L-H^SnW9t6x8ziXY!(;<hGOR6}pxI3b;|r<<P%Psd?`E_b<s+D>Kpq-i+Ll7qt4g>d8Rfxzn!$u!1`!oeUdA>|@y9cqZ}gnuc#Yj3?B~enLPUk`N+GJ2O)7aB85|i292t$);N6UfbG%k7j=4AE#@_DHk#UMCWts+n0H6+yW;|>VK@ex|+(WEm>3ZQa_pPBJ*moA-ZtL!uGEHyJb-yd?cebwEzXPvxwlUYdwF6_%tes<iV65Bf0`1)~Gsn*whn=^tkCKw*eQ4-YAs>hnipXPx!F(_mtik6{F*r$afO4X-s(B~4n-GEy(1TLZSnG0e$pC4|5+Xq~O`QLWgiitq%k@B)gCHOzh|mK9eKwoVDuoJ9I!09ClzAd#J0Js}&nGv#uvyGj58PzQBxcirS^X%*8I46$iYX?ufW0mipAT#BE9HvHq!tP<>T*%S!BHiwpwliq%bPTC70Jk`WCeG@!Gx<Bg(jLuK_!3FpU+2hL6vDFu_n?ZVMcj)Bzkx}^*}e9H=tB1X&!|R5K9u!LrjTquvs2BSyl-Zsl-A(U<=~_g0no9$4V#1J4Jz&iHiaTR33ywLy91FRZuWdSVkcnkf}t(W6?2T*_2QUFPT%bTPmT%vl`Y2$$E|$xtO>}kd6)l#v>e@k6MNejRXzbj}4T75)&Bfebk~bBn96KST|_JW3&t<W2#NT90W=au@GZ+-u_=ru5i1`I$P`2iEh@u+EzKOId6bGPML<DC4V#fxR0~uZT!IDRn=z8I2ah-6gi>!%dDXR^!d1twn#s^;Vk=^vQAa!@FvM;D_+_50(a^_&-vW0DOx*DLpN<AXAWn(Ia^hK*kH!mRvDw=;wciXW1Fm5Cs_BVohjouRt|@4l0?`KIrVH4b@MXU&G8Pgb={hxtv@t;ayT5kfY^su^*Nt0Ffbl49x`{C!otFs`#tFiIZxlLcy8O!Fm*beiOz*bvmNxJ#_g4<Yg1Ja=cZ-^1QQex4J^(W78d0Ntg{vB(o@31((EBQ784T}1q^g5Dkvs66%!Ji&Vq^w4ut|sN?b5F5TR00!4ndmyHUc?bb;hXN#~+jqZlGQI07*t;9xGK%PSy3%3aSA3T3>J3gugX{Uk8o1qM!FBX}H@m*C;SfCa|Gg-R5NU}4cf5dmW0Z^4^DBv7dXk)*%@N{Z((oH)Rj;t_o=^!3|%cXNyla4sy;J+-m)bieJQn=H4TvDW$<B6K(xb(@YobL^bcK>>vW!;pAIpveuX@6dsOVADjh%HwE1JcB6`5)*`6pa}?RlM#7OG=YdpB^4G+2n3ay&@n;+A$vjy+EUGf^}wQmS{E4xx;{eMD4Df^CTruep#Wr9Kqw$O5FNZwbRh83p@2}qtc%V?L}X=T2t<GoVp&-iAoxHoN{?X#)3MyMli|D7zdoH;du6+rl-Sz0`lX;R_E1z_`=yJl=~Bh!U5u-4IhBVOZ^(xA{|AT3HTB_}^Wfkda(z@1!IX8~0i?uXMKx{^K^Bxk+&pmb;Jpikes~^=ERKmoWQk-vk<#NRDV3>NK#NI4L?oj&n9Q_5A@$&a0|$t)Ja8A@G!oFkp%4fVQTXWyy;5jb!rK@@j7Fo;BaJ+kiOGrzmKNOgvk4(l6XV6!CPnybaTjO$0YgV#`1xqm=G5?2<;0NhLnGstem<X%FYFI%7zT|D-VcTuHlO9;(Vkoiw2|30vPl66BotLC<u_`jgxFc3OsJxRV`PK$Jf(|)4w6y{Glf;^P?wJqOKAlpqyiFJ@E};1K8wO>1vj3`hSE(6$_Z#Qz=4z$OhG|Gl#_L0LE^zW71NOpO|NH3wb{8es<S=p5`x*sd}OL2rgIg+WH!r-L8LGgaDk<HO)DF$nJy2LgL<FLmxvfrBnt;n2nomq6&IVtLog8^{{|#L(u(Cb>l&j2F1RbRQI2^ejz_{aLvi;9U>*Z=>oH)aw_fSjE_I;@+*Fe=JcS>H68cOUb}f3^LSFT>TXuC#cex$E(;rbIB@QDTWj4B+5muO|A&npjl|D!g49D_#Z<%OhM2w)2{Nl#suP!-h7FSSJ@DuVvLM*SM)K`;gQ0h2oKta}MrGoK*@WLaM{@8BmE@kb7imBqrj6Si6{bJ@cT_zHCRO(eXO*I;YzH6snRSZ{CSI1MVVc0krfbnFM0g+)cn#Q1DN+88L4coS3+3s9x_sz<B^OG@7=E$hq{k?A6D>rM-+){o0+45_%PWIkd`*+%0?ki(1xjB0#ds}bi*0#Uy_rI|=D@)&X*tj+Jte3fUoNXD)XU<RU<;m?ByYs)xXSwOvb?g78JL6www~U$l-I+IC-{xiKcZ}KJIn}qNdpd3#=Zv*^=5ng8U+#U?Ztc0evF84q%Zz=#Cv#1gWy|MGb*we|YG(pFH9Jqzf)mPa>&yL(U9xjOOXucvt+~~;clxSZ?tgXX+?c7m#+>;#W^VQL<}RDPGiI%^_tf_7Samg>bIz&1b1k(UyXUub*;;Q?)wc9?^IvnFrn`lYp6+d3Grz~<JR%Vjt*G6z;Xa#1TV2sc$V03%!Xmp_d-F5Kn~c5t-qm(=&fR}m^K$z#*1gTzs@z&TUuL}TyvwY-Y`d9x`zLGZzr1c=KY3esYxZ{5o|~uYc6K_EM^k^J^U)g0&_~b_WNa7OE(teW^l+SnSWBm#qio44@1w$+e{)CDnEmgr`*-Ko+3q`T@lzC3)nEA%1vm3)3c7VoL2ZpfWo4yZuZGGvm*aYC>U1T)wx-VRaxwSc*4Vq>UdozMh`<a=h#+&Zz^rvC;Zum&c<obLuFWl0m?dl&DL@m|(4kOxxnN`zX=-L5n9)dK-iOPm4d!X41(VE(gZ0*A!DKg+#bksjWk)^>=4p(kj}H&2SElJ{0Qe}0R0qEI;dvt@kBNl}m?EfTRqM145dZ`L0ssSY7$6*wM?^A-I1jTt?LI_fOHqi=gQEy76cXc6h=VkP5CQ`TW`IO6K>`8_wh$}=#<g;8puvE)rme(I|8pH-nIahBo&Iz)Wbea<&^RSf^IJ<lsQ}0@I1!|cP~wbO0hOK<Z}#Fir4<LV2*mVg<kh+*SLB$HorR)IVX+V!uM~t=0ghFdto);MOOdRf=m44}k7fjHO1(1RyN-PDF^H)FM!L5Y?f}e<f5i#}urU+@{SHoC8U+2fRwE}+3OSNK=KjBVW0G1q1ukqEb<G^`x^jZ`qTJmANaSf%_om2ic~oeYBFK_-(*1x?&3;ho6a*-W7yd7mor?;lIFkAUOBpc2|FM0rvpG=_a3HaIYj6BpM1UvS4s82h98_^V3b|3ACR)S2N{fFVpxxB?s~bxOxf1^8pFer~TeUjKUyXEZ*t4d<O~41K8j+DRiLvpxNj4%=^L*F^mhg<n@Pnhn=l=%MO8N$_U&3iY>CaIpC4vO<?``XW<8-0rm~sR9@6Oc*>UkIy06Uv-6+@}^oQBGg3o&bN7}18Ag4cvjcs!INHv;v|FCD(oC_%5?SHpAY0p?w|-c{FgLCDVq!&dYswSku{;mvwlvYJ`tOHV>)L~IZ4t0y5{IUa#+onj<n65%I&-_(*?pYEgOEza0Is1|T-_2A#2=}ieG8LBnR7i9IWvwFz~czE`hIB9m1qReu@x>kls^ajnA7HPU(+0g(a7=pCpQG+F?O6o+Wm<A&qEefpShfAy=MR)UI=|)YcB0qrgl?mbw{UZwcM1UZ9rl8y-JxK(V5dcwRP4%psfu)#4v>b%`nm!$1kcG&=k^pAhNiD6FUDWemNg~AJBbxJk<r~|!-*|M=;vVS3yY#c~w}Z=2yu1#bJsdjA4gD5sG(2RWJaS*4D2*)Pdo7|j>$}UQqQzVpfRC2g@8V;RXHUGxDNHpHeRbj~C<GcQc93wZmNlk{jPp$kCtoplc7C8gC46Yc<HX4ezbW!8elYxqi-yGFeRUq5LE!_6Hg~8%i4!^$LUwzLVAQev4xz|pG^G#W-N=zWtMk2^cy9Ufv-AODyoV}xLI=u{CdncCM>B<EN*Zs-f0A$BQhd6-!5#yjJh^i$^l2<Sj7{05E?y!k7ocvAyh7{z7NCcCsfwdu;adk`*L!4_lD=a5hF&K@VW)6+$x`mGmP|5j|75$MgkV4^-FtfX;B$FcD~Ax0l6_5pouT;>E*qz_AM<au{@qWqck~-Eb9{~1Vj&PExBgUJlB|_m<#DJ_dp2{Er>ErTV9M|Kgzt+rCILqj!OH8H=YbjLNw2<WS{1>{RqpbIRc9gPBMQDW=vp&?4~gT^(mBoEkyHbs6a5<8tQ#$9P2IPr7jYJrXU4qLOrRXHKpg(%2lr09QDWdlJf&1(IgEFB<+)Nz)A~NfNd+5;ENTpc5tWMU%Bb`ojn?dErIB4nhL$C&Y)?<?23y_QUha`=oCzZHbIz;Ln-rZajjJEM@J>pA4XNmn^pM3^#6^_~+H7h>xU_DFz(T{6GBXxL>mpr2+?TkWNss{B9S(-}8Q3qvR-S#N#lKiz8uwI`khYQE$wtxZr)W_~@`EXSwte0u-CUt$c(_xZ1(vbhXan^Ql(8(Qh&hM5C~IM8@fT-Zz5g*|{}FXYX8I7vW#SAbzn|>JmFD1%#er(@o?zDc%)Ls+a`egtIr<M<AIH#gQ~9eCR7pbzbXQ@LWW&Xme=!G+RzRZSO@fUXXQs899g$xMswod8*})-h?37vGNJ`rjPZC{~$Y)}k4<hwSRV+K$sfXW1K}eQ)E<RS5(L9sNFn(C{59bUfFPFP^QSya1P@oS!Y5VX!G}Ny1-ML9ym@UJGR!*Y!6TmAe&{p(_4~1SheodTVRH+DSRQ19lg>R!zOs>(hJAwh(NVlX0Rj(dCZ{;<S3KfZu<GI2w8Kz05*lHBKgMzYbk<XTcX**7^Hsv$^)gW8GVbk1SE0Wkrl;-a~Cg2j7^+``pn$VV2AZ?_Mogu=j*@_$qqz@;L4(ysceybtbx#DR?;BNy}NsmUAea#Zkh9F(g+Opbg#9cLnG~>^{kS-8Fxwtg!(Hcq!LKd;JZZOscWnqFNkNy2{Ey!3n2t}~q6_76mWher>px|(fFROi`%VnaMZDB@{A2n|v5#-ex&+D=)ujgkO#YUrm+S11SfH=i}n5RlSt7P5?toK>tgjzT>6XkWmo)lKW0x{ycxIe*9Pmscr9TlQ#S#4P0I+maU{Z-^1)v>q$WNG2VO-zjuYUVrqvyLZ>px<z9t^k_&3d?QMrGdsHeqPnZM&3n^jW9b^DPIHWp1GLlWK>6HvxPgyC~`w9GyaoA5FymUvfiBfCYilhrOXB>q{tb4*ON_Ze7S9u04$zr`2%(i`WMkcZGa?Ay#a=ATru!nbG<v6Mo6%oDC1j)z?!A#DNrq~)1Re7UA_7L!e8;2@sy@l@^s02<wx7hN;WwRKd>7?>!i3BM`*anrr9=;%vW4g+kh156An>SK7ekkp0uB3;13`L7VN-{m`~Z~uhrq&_~p+@^<*+wd}}JZDfnJ}(^U^+RRP<|5hALc{Xs9m9r_|mLNC^+Xm%@xGHUUsjJ~Hk;Ac}9!^i*R*RZJbEMWy?P7q><JFQUH2PV83ad5{-Ay-VO?g*t2(Fsa93u!dmnMcu_7npF9l1)JQd4>7#5(Eptfr%xW9bOkh6|Nxm&fIkE1<b6&7!o5U%}c1c?U#i4cSj&zpk1L_e+gtikRP~D*UeF6R5cSw)rhMIk46mOhNw2Ga#QdSMcs2$7>B5X+Z4MIaau^>Y>7BI+gZ+X!(?hdp-lhFG3vKvw~S!N=eNq_XuKx))50$&cyGz#bL{#}Qx6)NOYEeITQk*j>dCaD@_X}`Y9<TGXo=vw2~6%yb1)tG&J8F6)^Q0Xy3tw^vQPJvZNbi`TO%Dxt3n;c6@bq7W=8C@42CF?)-q70(Y&Z@*%v&(6>^3mVLwV6cH`BYJ^=ike<{%}e|I5mDRUOy4V-#~vUB{nKUm>15h8jQUoJQNiv}fvHDV_O;1U0h@ad|p#0wytO^2-DrDH-9lZVMW*P=L#yNNSUOS)7(Fd`+AZPpB$O)|6~D5?@!bMWJAMDw6dj*`ZF!Q5|=j>yAfim7{)UDW7^cF*|}c3%C{_&n7PL{S?k4i2@d_%2lAIuzgo+Kp!3^b6nlJu)JlMxU)KPy-b4$spB3NF&@OB|8cUO;9~OOcHa8aZaVWoZJC|N2gY<>%u8YrcKgZ211wai5Yo>T#7N%TRzKKmoC3(Idzg(8_7IK#1ph3D3-|6=EHNQ{b=bA>O>xf7aum72$-y2`4SIZR}imLUo^$sU_JnwOEYTYD&crw+c~{<_G~SbsM+PA?QzC1o)EhbtRXrD)#^!PZ8A)dD=ubrzPBx~rf{^3D2v9pXI4o@JusUiuvH~HD^-=q7Og7}jial|jrTdQ5J1ag?9BY0S`{xxT|3Xv6Btk)msWK??W@Frgx*Mzlaw1Mtx8@-R+K@lZP-lf{nJZD2mQnjcE%|$Z^$pUyn*-&Hh}Q-lSmDasv-gXEk0BpStCj@PtXQ7mxUr{zi%w+^!kvH%$U{)`4}&wyDoCGv_yzMeh=53p&BCVm3EjJ{E7{3N)Q-f#~wN1R>v0Qn|O~3&<n65BWX(w7Pae~x+p6nsAV(k^593HLW;>e&MEzDho%w@8Pm|r4>LIt-DRqQ1VR(;L%FsWV;3*9D}M99taaZ;Mrnh+Y4Pw40y*sK97q?81@*<sV>1$Q<18Ixs3VdnzkD-8tv=+^U~=qECAXkRMje9&<n+A><nKAFmUlYhqru|G{1(Q2+bukSXf!cVp+6KN_^Q9p=K;(p2!*aZjRYU=ajlBg4t4irZ>XMb!GbGC6<OJ6<^pTjko#J`EEkSxGy^h}&ydk$*HDX+Z{7F!q_sM??$Umu@aGl#0|Y{=PT~rn={a?-Wb1xq+9NPZ12h$?sjH1ljDy(j#}!Vl88p$~YGbJVODG!ZF%;ct7eK_-@ZDKmZ`l!XG$tpnR2}#e6fw5POblb%4s4L6))u|44$4KdkpYmc9bK9q@cRG*l7rgVG*8r0D&47WNBe{isObL|=R<6#KIhU@p`@1mr-xfYBIj#$rxY|n;7(XAYSk|Q<=1mevC&+P`d3Ws2KF*T98xlFse)J=y~CX;33s2moEmoB`5!mY_ZD9Mqg~!u)%Y?&D6J^-Fn2aX*GkUqujYOKF4Kz{ouDoaZ-It6715ZA&tbBTfSnhtAswMMZe`~GXhcTjK*x{<1t>;iAYz%pw&WdsXI508mLRg&G>sYbYQmEa&)x-^+eP&ftt+;lyhjA+6O-}(HB?moaW?Kn#J^(i!=3$L+<!VY!pOlD@|Hi*p^kO2$g`ica+pslHL{I8FlNbT)qzQ&h_;A>C-EnS><`87DySu`7Qhj1*#USNcynyg^#}wL^@#xfql-%C6s{J&zl}e*`?u~n9VSbiN92aQ2<RBXpskbYvXFFF67{ZR=@RJzbK-zpT=0JSMwMhO^-y#n)IgKFksZr98}~u8HHQTjh1~msYlGA7{WB{C%I~X-CwRg8y>k+@TjaE2BM(c!L?Fr20V7b#Y>+4_=%N(6v?4O}d-#6CThwF}Zx~-GL~&H<$ngG0xCK<Jq?ErtWxfw!Xq7v0iY%7){z0y(jdm9c&r%{D590ziC3wNTEEnBOc}L@UORAJr>$`h)#gS{Cu^IMES#frw4H^F~G9WU)4kL#uqV@o|a;Q$1o{J*B?KmAsfQuIdzoxAz>2VgQ%N$)w3MsoTxUSOHWZtxj&>*1gsZI$S*zILtc6yyd-i);|GCwby7PX}pohVdsvm%vZgB{9Vau#~fM10)@Q#DwO3xg?Sq-uj<-8f2Ir8$i>r35TA%iGM0KVSk;6cL#3zt74617YBJZnBIt$=_ff7y={dP=Aj<e;9Qx^@0sFa6-MuH@9?5X=9wp9eiY=#EYOVT6W>uvx>O(4T~FjHcfA7l_az5ySc#r_3>C32b2vM09lJ6T?Sd|N;}|0O$(~_=)Y-bqhH+2Wc3OH+?{izcUry+wnL&jie|vp*<Ey@6u~EW{*^^B)iR$<>ltqt29Ee4hwM+Ln`2|wx;_Ji_d0Gr<4ZCe9<S@S^lS)Yn335Ta`D7wTl0PRj~z@oo8jMzo8B@h3KJDgY*C>&01HU*smbd?<LcI$aX)LzA73RXZJQ~pta_O<ApL0mlnr-ufxHw%=>=^kQdSIM6@#xK6Nvt3PULx04wZtFB7~gkc##wHCntai)y@CXdQeSzFE`<3H9i17LrJW`at!I@s18>vCLWmh`+ZVK=^hD6IzUCyqS&K$d!6zQyqHJcvTcVEzgqCeQ*ifkYBQ<RWt&Str7xCR@CkDLEBZ4cOF@1%WeZ(kZouy3Krt?p?o|nPq&&n{WUFEcz&aD4GL4csl7bx-B6`7N`oSge%pAc3hdam!+Oi$=41=UO3iwc3`&_|Aj{)r@(;-zn&y!aQzV^~lq^tNK^u(y2C!&7@!hV#%lg5cC)=s!WcBVm|E354{)4s{}M7?+EMlRkePUy#Yn~ICRWgB^0>ldnW1T$8G2FFD%8FUDmj$?%`UWQ#oNy9~59{aARpS9bp)%tKBiFIK5;Jbl99n!`QTppqg|7wxpc&;c>B{67m5bA59hVapX3Z^jh9K9$cvz!!EG5d7%NYbSzE#=>8c;yjSO)y5JqHkBAkg>OIpyvbTR+4UsIWoZ8D;+Ph<;%Cgp~HMd&hS+g*&YZy(Wn%D7SNtmUFGx>tv^XHw3?Jx;(Ak*PT95$hDknFBH}EWdFB7W{hC^CHQrqXh<*xIyHWlh;Zl0?#M95B3}9i6u~Shb>{Or2YTJia!brI%-eg9w>qrt?72R+$1OFl+Z<Xy5ZkFXwHBChZ31WP*L@&Qfwy<b_N^a+hDzM6nS1Iu+&+Uj+$^osgS`?zDBTLdFY1kuFq*bwlLL2bGwwz*c=415|WHhG$tw&|G$Cv$dJPZ*MO<&?QS=%zDr%&7#7GFhQ{DhbS%wL=(LRm1DNQ&9zN+T>H?*Slil+0@JoRalV2EGqfOQtA&leNB`A2)hw7=!7@23m${4`^xb4*C7}R?xvyp&N)IYU+LcdfjsNWAm0*RBTT8I;7K-#3N}aO6oQSd<mU2$Yuf<pt0FK1!_pYVJz@@>O5$p80AoJtK6nWlf~nkRU~X~43dNq{X1-`C)_90zaS0eex#ws1ChW5x2kTadXyssxRQhb@d#N~u>If~Hz8EiZvB7Avw0%nBpz#C=ThC_!sw6Q!y=J(N~nYhi-wT0d2Hw{tej>hd}U7tC}Zh4fVXA_B+?DCAiGJxM2FpS0Tl~TIB=R<f-vkut~&Bx_B}rijWXmCZuoy$H`RsVn=u7S);rP)0(08%{L=e3#dE?jqp~D_D=t81z5kTnsIr(FWz{f4iBVD?r2FC;j=(4}kUIGnmp1feW%1@c%*>rNQ5Zv8!HEC_LGRYzEhm#2pkuZ%1uN6^eA_I`LheS01w+mEO2cw2rS}EE8EPL^>Y)icvHqY`pszn~RS#qvfkLi30IOa9S|UuSnFDIx_|T9i<=YN0m5B;+6hP1z`^_CbBF+|It!J~KDrz@^Bn`s(@DDA%p5-Z*;|P^(ba@dkfT>C$vU&@^?8D$w60Ja(s|Oa~$o7c1vPOJYfP9kB1nE7JeN00=Iwm-PVL6Al)mrOEr7L64CoN=CXfJqU5`+q1T}eBnBav@k13?&h?nU|pn<&M(ZVk#J>^91LlmXhsDzr&m)c)d)kOWa{M-~5LHmvGZp53|QG{?$hHha3)W>XXD2m{Un9iV^w^3!lkgqhHi^Jk|}IK3ZpW<3b)d~ZCGBzy-BEB&=U7wXt-DaBddMIWj8?&zbts;Gwm6Of(we3pthsh6+$!q71(P^ACLq%P4lO~-jwbnQCO9?j$F(2%|vpro9EgUvf<l&JUxx=FrvqeIv2f=I2y;U6<XafiBZ!)Q%{nhM2hQUK_x<*>wXpgIr_P0syT@F<7r-<++&G&K#0le;dn)Eu?EHzgedBh?-NMZ&6ASw-iA)x{yIXHQsRSOfnXEEK(QY1Rud*s58-xQf7S^Xh=#a)%h;or0~XP}0dcB8@MNTAFDX#Lf(f1$X0`gb1|@FDDs(jp}<bnPfNuf{i;37k=rJOwVKR`&mHfN2ChaDir#8iRQtE=qC?VfMeN$b|J+xXDEl^MDw)cgDie~kO>SOLJO2zolIdA>!le9kx!s{_@$0Y0kjsu*k&Jk**mL#LIbe3kj+Aq*Xrf~CT)2hnkQ?svmTIDoruGbQ#AS6phUHSFPjrqgYr!p!fBS!pz`(blv#~dZdxZ1RK0{Uh^Po8nBir5!iYIL+^r>WaUjfU*;>>_ovLLz^_SL<K}H44R}^#xt6R@TCq!M+peoNf=9AR1qA|%z_t|(}I-+Pq+KDQ756fwy6H_=qP4*I`AUEx-Q1^qENjj7MUkvEY*nfORl?XX)=d(a+0Bf)YD034!3pA_b^``JH5m3-rtXFlwA(T*3cE@7pNvCw+PH8TE!20fC6kIu-bcrUjhu{$~oL<CQ7NXao#x-1v5SOz{5>0Fq`~qdO$NBkNX+eTjX;{x-O|k1-u1zz1rIFuqRx=~tFBy)_lCt_G!r{ybl~*3qS?^<Y&!Crx4>#OjRFG;$!%rA~BG=S9Y@|G=V6H8DzOK6tku1)3W7p-9tx@bl9ZK-8sYY@`Kv*y6{p(vFIJn=rQMB_wmE8abpwmlJ9#LSSU;?XwR}RMi^?^C$Lm;uK`AQdl0P_Gsi7-;l62$wG&kE;e)0WPHCb3Kq@8Uv~pi03vI0iA2?}In-I9ODr&J#!>x&nVHLKS%3#*3lFUp{+(`C2reK6LJGDi^cbWCN(cJv{<FuA;%b=i|6Re}_`*E@``?tz<!(9_S9V+WL_IGNLYi5w<gO9l6{V+}T@5$Ks1<bsyxKC^RAXp+ct58K@#B1#p|LX%XFh0_4LCWP%5x!AmI^QkaxeK8ZrNFdO$0txuiWo$i}aZinb;2fdXSV{?ev+Qb_|ElWem+)-lVXKtd5(2C9C=NUgJpc5Zg{!An<T9g|2J=8y}`YI%gY*vg7^vTs~JA(|{o$x)%%nPYl5|kV*0XdhHU$H)qp&vNkJE=J-`zSEBBuRu^bYyJ%He%G-g;cT9+}>Vg7_<T6v*Y*2k0;sF4R6&Zh+ja_a;uaRWezhYL&@fu23cEFsWV-Gg%cE1b!d&2Ioi4VW^5PXL^wJFl={wDWxbiUcTqSt3G0J7VIz%&)~ci1bs;7R^?3C`U_iSAim<Tsy^}BbY`pSa%d3>P>IQ=j+UE;O%us*Vd#qH41Ul&%k%>#nLQ9-Olo1sIBQ^KMQ%L_;N5Gr6vLlvG$*h0XYDEN05oPo~+qUJ@FE?Kc;RsUchJ#zvEHwuqtCjz8Jd62T^x>2R8qY;O=;l4kGpCXi&UEkHia{F%lm|UO#F~qZ4~&l^8SNSYLQN8s_s&FSVU)$~J_gC0RKQnxwWkGsk1=E+rSsiM5+xF0$SToErhowHjclJu?@wpl%pVi)mrIbyk-jt}78JaFzGT1`+XJa-86f>Um<NS@BdFd>QLYB>w+85+<?U=bgJ2IWK&~|Kpv;*z^LAX`hN?*dvMiEpm1-Uy-UXTRmc=%SDO@Vmaw>6hZKo1dUoe)ns%LsoqKG~&pTpQ>LaUVg1>2em<F88cHQ$;a;8V=eQZL929l=pxe{PU*;pm}Z5uE|CeM^o)3x?2)0on#Rxr-r3BRV6N5g<N3VA0DfuKXNd0dp$s0T4+ul%KpA3sd?`x+9@Uy6MEBS3E*gO20=O^ixyw(+h9fUcQ|IX1Y+d-DcL7o;|uXkuRXsF#EY*q8-aWKI%;DSo;B1K3r*{QGWv`HU{sq9zmnPhF8pzA&8t%3|=cxUtO;ftAt}C46pCLO3MHkpGa*CVDC#OFlPjy^Pf<P{YXrUX*|aUMSwIErMC6;J!)T0u_*}b+OtD+?iW<UxE=C{UveNG@xzQYvFgn%IuMsQvt&e+0}<CY<RieZuh@(-Dnxx0jM)=6cbX|x;tY#ObU-CE+{Q>9*Vj`ABn1vi@nX&FW>6-9r>8FB4oaiA?g%GY2$yxlS&o22yb7AE-+$_+pW0i)YqBCC3H{U}?l3`EP@n7n(9Uq1VY04?TWKjO=+$)(_W4+De1Xr4iY4Dq4GQ31vJO{kvKFPz?-8-%A8VzRL0Kg#7YE>;g_lg8v7$kmoXOan^@`U`)~OmktE`RKqPD#QZdY@=j&41AQGeliY?Zq`8$*qI3<w#=PYL%myDMXDKc&TU=Hq7_%i9<8@&%<FX1*jep0xhOR}2#0ope+GN;{!T3=n%o0(rg+p4T6w|Ah8evX2_a_M3GjYNw*GR^X*~&N#hKT=>Ww5Kt+`bG%n0Db@n`nLE|ib}U>*Lgtnutt(O%CW(d6u8VNca(9dp(A`l!cz1Z>V&%QN<4w0hwL>yrwL_HKYc^6td9fT+3v0#y%Efjpy*6w|)qmujWK3WfGvK<-hZ_F010sPHuCK^ZaWIoJlRhR!xJFnDp?S_~t+9X{K5pC5Cc{|qU7a(Jq;GHCazM%R>Gd_M#6Q{{(-V@=1WD5W;0IpBzW0(n?B(2MEwDE9^4ECQIuD|e1-%Wo62}3AJItx%CykA}V(aYW?v_#WMAi4<{WVOP&OtabYY&(xQQM?@t8lbfzPK#eD6`!hgw()MYBi83O}WmHNRD`5_U<6fNtune0s#Q8<f+oJXv(!&L5}w!`4ov2>+Ci+)}cNdAT-D5eTqBC!}4#cb;#*t2#?M)$vOk!I}^EL2lz*VV*ngkH>oZi2&B?<>}887Wly5>xDW@#F0U_hs;1~_yT-k?Sqf0nVqW^uRzL%aAQb>hoeePPn)AiPv)B;yyM{SqM7u?w8V5V-LF%yaujou!Jgigs<p3rh^*o`Wb3#VW&fOx7JV!v!&~vAa_1Oi-S}1CG>ln^jcvg|zb$-HMROyq;blZ?-WSJM`od(p<f)uu(9p14Uvi;gt(OR{4FcbT8@o5)u>G<+_9B|UTnp`jO^gvz)%uF-7hb`tYAW@3cNeq5icb2FP7&ZO%*6XdSV6wiOuLpV2*?!lrcNI<uaJx35!^N@V#u0<+j31HQ()UEF$pWk$T$%Ot3s3`!#1h9j)-NSOw=U)o(wIDt>s<XOTbeG^;z+}n>Ta2Om`e`~t*7jlt@`E7dilijQ0*=)axhHvK42C>6k29$V={Q9kG7Stli_EE-JYv^lFZq*)F(!U6SiM2loxU2I4>z(QzmR$0RVL&f)v|dZ##H&R%B+k4r=t9qvSGXYg8D?Ys#`!80|$kx)57Gy@ik&@iIvaLW0AVUa6t*can)Au9E}|s}<~AW^FQs`cL6SGx<Q%V+;!B^`21UF-w#YT>(c2%pq?*c>V@&7S-<0AV?=Depo97zGWaWpKY;gQjLn)L5?p*i5#;)qSdfM+AmbjyfUIkJ%yidu>7=j8aaHrUQy0;v1$kFolb#56XwO7<xTBz^~!_7^%PCt+pS=RBhWpA^mEkR;0)92b~S(Y4>d(lO}6Hyve(%#K@Gx>;3S>C@S$v%>Qc`^Z-p*PXqqQ^@d5CX{XarqI@AU*i^{Fw-$?m}YK*Q0GjU9>KhI7q?C+I8lgAqw2{Y~wmdysl%caD>?RtY(KkkGD3h!3mQc$>j;;M*mXB?UF!`y>fA_cLjW9I1CM~=jeLNruu6jyb}k}&n{<O2)IV`D&A2rq#98c+yDd@F(cI&h2&rDR?_aa>;li6?qa@I)toDh1<n!Cafg-4cI#uxbk%X~wv^`Z$)fv6n4HO{LjNk9-E1iI{zlFdw?Bdk{0v(brI>1D8oAKcKIyXU+W}o#9p&vf09Hsqx_!(I2L`bF?@dptb1Eh1E$x0qXQG2y*vBOT~tp`HT~NX}U+b%CsxxUycmhRj6XMw)(VmbM2aj&u}Wk{~Zh+RT$Q+=%}U#*jZL57Z*D0I19fI!-Z)fa6)(vEhTBeUjz9HIVRPhsuU-sd(yHX$^n`4F6<WoRl(Hltcizm8RqOi(eo@lV~K*o$?s1JO0oc`>Vkt4eWo<VW&Iv$4IN))dK_Y5Pb(fLw=yUsoP{qxVw_+Y6heRHN`=;hCt$SQE-<bX89v=ma|Py>IvvAPq0hcq<f5Qb$)>2?D=b*zj_wT6SY3lvxUO;m0*CmRHq2Y&?VYOj=`5G5G>)=Q<lV6aoiO$fFC{?hHy@Rl4J;L!m`_cHJ&wI&uyJfj9W;`v?{Yb-VqT+U2f4tbs&y4&Q(6l30)_cTa|S+7%sQbV5^F+wXc}#kHz>096suRV=*o#pm_;(IA(9R(IALDcLQ!JeGTeDTu_rql8T40JYtsr@;C-Ze6A3EcmFZO<bmV6*t%)Ol)*W%i9XOH^^l2_k!(wnla2eI)xTG8h$qVXImGJe3>25tl7lhCQHFOmyEURyHmEGB3GeE%xHWHGRsUt`pdYmq^!)y>J%~ps>2jbhg@qKg)XUM?cQL>XQM095jk-93n7K6qdisW9Z<p@KJK4@Dc#FPM<VTbyZ^(DVeb2`##iRY7J<HzU@%yJ0@@3}^YT#6lMhge^Tx;Fims&ra*+E@VGpG44+&@O`^dQw<GfYAfEcN>;%HWS;px0&)2-H2W@bqq>~pZVwJmgE`?NDUdfT%HjXju0JcQ)@g8LMn@tovO3~!R3H7EEs|z#TrXPlRuF#Nr(=|EVNg-?`&<!SF30&b;cJns_0?cj#G!&Y2ng=E6<p=xPC%VCDGE)5C(*lpl`*nc_n8*!I?kze|DVcMk5YpELuVsjMv~?vT9`(xLrFIRRC}>blYOp1aDt#!4a)lk^yRtII@?m1>c!}a%fp73tp(;U@cX|RMhB+0I}c2>poFHYgsu$a~-kb9Cr2;rXFu2?p7BuD_suw#vX>s#cpNJ1_y|oh9WRpcTQ*P>x>NNY^c};;hIatK2CGBi)7;&4%5T*B9rWny(|zO&Ld#nJbv?hU`dTBJYk^dz175qc8$<~;K5a7E)>r(Nlk#L1byi492Sw$G;8xDQN@dQJqNE6%m-@^+`7QqCm|MT@6+CqER)<kTbgEx#xasdhwqcGhgU8_oceW9<F0ASsp<?mxJ3om);4V(g~IBtu7Q50*<TrVmcZwI)%=Mz%?4cJnjvj2BP|TRc#E{kf}S#+XG2*wQrH(=BD?txZ;T5?DwDg0xJL`B?g)KsYOuN#H`y%VC?{@)WK-Bi@MctLR@mpvzLIW^!-|RGqXZ@1<uni<O(LlCa5AP?Md{TH%{PD+QT(?%_};U(&vLj)iT8)Lz84Sg(#f|P7rinKii8qd?5s1$NUu$RD)%;c05ys72r_k4Kps~)rfPWR4{!pZxiIVyW<M*9ULG241}5&gYd}J;{F8}$_2*3Lxl=qu@$-8=v)gLq?ybL>Rji1cOoq`kTO)nQ0V^g+_39?Uj(|B#ot~ZSn+#MkANB}MJE|FCsfXFlW2z}M7TxM}DZnn)UP^4WXyVt;{;O67b98vuBd9}yrkDO;WUWGddJYoL4OC-paB(l72-1e84a)X31NJ(zuW4|!Buk=;cVaQdO5aVO%*WL=q!4#np%uo0A`+@3$zlzh-TYh(3yEkFLy9Vdu@T0^4-+$GALqk+;Upy-f;6dXsxCsT!)X~cC_=KBqdXk9-Lk0mRCAcSdo~r2rvmTH*YM^atn_L50fves01}$|0=PLVZRQF$tb;YV=Rl+GW5j)SBK%hAoEAEptupgPDU#=G$<@hXZn~APoRuOKGf>Z7Dn0M8Q9o7;;c}l2cv$a={Zx2=f1EHl^~4k|&eK6M5Cx`@FqXu*X&}m(1yg1!`c1c)T-S4Cm8oU?G?ftVd;~E3Y)*f3S0X<df~>Sk)n*6;S4>8Zfv+>U$c3G_)K=nBpCvp22ULs9@LmP{lB<IV2_(wy@~z@AgGOVLi?Nhmwl59pAZuH`VQfe<+p#$h>Z=Qh4c0M4soLzCAJb^gzY!4x*x-cSihC)Zs}PQc4%68rjv;;Sy*F%dx192>Bxr^0Y$xQdMQLr;M1*S0(P;Qal1_s~W|bzwSuhL4J*sn!g#tkSd6Ou)hu10knpxp`(@<9_r#!eq_8SEf)LZtAY=MbGY9Z3^B%SCK1n^p1!jpt6fN3NY+l71G4<$^m*iPF4&qe7hF@b`GZhB3L=yxE@v5sR5RYnnyy|hsT0QIxKvY)KhB9n=WGC2VB^{=C(l=vg6dluv7$w5OBTKr@qRmO@+o;LFT*|8bFp?PMDF20(sLXjRl1;;vvuVaI8-HykVSYNsMh>Mn(ng)Eei+St6WR2Li(JI!86HnxUB$Ms1?@SF;(+?~|R9bf7u<MbK<lN~<E_<N#$>#B+M~lp$Qx~#CkiJrh(%P3F^!ubXT(H7uf$SA7ZPpVRz%OncpK-m2X9~v1E`mji6HZ~zhxVmlSix|EHEQ!gMSOY*2?=b@L>><QhN=5SN6%CwT<vjvm<nnaBO%9h0esq%fMs+xl&(HPytD@rSU?Jxy58IA`zOe7C`6h%6%ba5Y;-V`+)hwXMiPW|7k5DR__9qJPD;WI{W?B0&p;TxSC?k<gk&a>?oqGk>h|JH^9<N>DbV{hwK31W$3K1wllJsVe+vZ_2>6yrC3k;<Bp-?B!^09~&n7dQi+z|SmgxcUv(95ZRn|_3fwkUF^fbkB@}mLXYB^fQUl6(6cy`}*YkcOfVI&Ur*n_&qWCLIn!|6LaT4ORtCNV;Qr#b;;%>sat0RsPfB!nTw0Qx+j8-chC#EsY-u_53>(tS%v6Yvj{Rx>G<rZeKo7@3?$=F+~6u9Iv(Cybqd94O`pjjGEo<3$u1JOoOk4B9~QT&4IvgCcQagvCeHCMh$FnUy(?&AL!rb{wATL&7}O=bhi<o}8H=puFWsx9<2%WeTZxMQ1;y9y{Q6uVJ#VZ&t<DYlSpkT=f~6%YvC86XXT@pr?o=m1ffT>>T}plHpVm3!_{h$jKaMw-0%2>K5vS#{RzlAlgq5>52)8mDUAO4~##})>M#TD|&9CAs)lo6>Dn~!fC1!BUJK}y8Tjl0=r|tO4T()@?*!hxdRuFoLl6yfHjgxdCnR_O`3h2e0&4q&DWMJDG=9xB3;as>_<)?an`E@yNe1Jhjfp7T^2f0n$TglWhaV~tDl5a!{WV0lRYR8WPnEq9+;hNPnwaJgd}e+JB3YB%{Ib336w^EoqBAs%kXi1_0%$YcF&awOvJr>K=5;i3@he1z-U)Yk3@2f4X~1n&OIgWwBuJzmAX#EfSnN}Vrzo%k~=uo=8`^0w7)GzK<p1o({H?#IT#T~zLAE9@Dg!u-3UO|8(xB*FpX{85I+#M7tX8-O&mu<beh7jOXZ*mSvp<CpBr3{d;P87FU4_=IhB)r!vy=aKJb}MFUb01Oq;~O1a?%}Lk!e;NUzGRH$B*D7_dVI14;&|TPSM{)B<9Lx3r#@mARwsusg)vELCI9t&I3q6g!;HPk13lxur5N+i=#?!P(w@_LktYON$hI3_SHIenKv?MX|}|GuSb*Pz3PK_M6X8eT_5Et3{D=99RZY7^Qe<HQb;PcPImGGbXp|7rZos1o={rt&QgAHct-MsdjxJprY4QInsKhG<v9Eybqjs>2wloLr9-cK7a*a)e)nIbW|KMHHCwAgf1jBwmeah=e9+_(4gh)kYp!S)x?pLr(0nkF$pL1C5k#j>x0slX_7%cJyRp?GNV5tcg2le0+H_JIEah{!L|YY{qZ-|$0qVYUxFh)>@ayPPL`rppCOUVMsr{5bP5OpMX!$1Si0ZQ9>LW=#*Ik3QuiGZ&jT#26TgWN#^WpuADGq?nbM>RB1q|VUq7}3fx(sky+v?rjM&HCq`ALl{F*e)*J|D+B==m!=7x<NAGfq=>(3zZuKE{jAb!X;eL}|WGE-WbiviNAE}cS1N~MP(kyCEDq5z>Z)z7krDK}Z7bB$ZpZ)U?%V$VC^67$ePUL^B&6Lt~JTTO|8&U3VW^kGtbHiC_O6pGfG#E+(qfP7i&7=}3fn>k#+sYPLD{9@m=IIq-;chmHuVsq|fCsu0$#u5IMLoz5++yfDyJW4cmda`Xa*kq+;JAtBJSpnHC&&r2`Q}$JCp4lQ^ZQo3N{2@#RjDsL_&<AX)>D)`A*ko)3gNX0dTnKah8Tr6x2&<tFZ*o$@V*k)|6^#Q6$vOiWABHT#t6%lo@HD7A1jYlvI$tSn(E*H9B=@^Xy1AmI2C_)$Sa_ApU~Qi%K0~yp?#$%L?|P(e_9Z`B&yrd{%;U@#*_{iW^1-n)-bo}+#v##+&1E^iVB*)T4eG>bhmhv$TOTOB>;m2C9x9P$Bcz{5WU4P%j`ItCYVy+p<`nr}IP=?-53cg%CR);XvVVY46s>oo;sRxVa??*e*b<s@txX>j#S|dVTQ*$5M@@k~?luv9DPKh&akRdu_a#CS?L@2OcWyxS3BvUa4uuaU`pF>@^E@`Ax#w#q@`5K@9@irAU)(@3X!puo5H@1oeK(ScIh}}>UYd0tjX`<~f`;)LIdc*xf8<nAT5-U_e3sQM1-&s@M2+s>4oI62dx+a2wvIqd5-04|1BI<q<}aclgERBg7(8yA%UfW~v}!VHfI9y{4-U+pt0OZc1kwbm4P!PrAm(v9aJ+2z`VB~A70smumfyzZRIK|aJgFZe+%v74@le3V!p5Kwn3l~T^1n@PJQ1E8M%<#Rp3k()Qt9hj<BpQ2fBTyB(s1CLk#daGMyWfjaYOZX6cvm)`qKp>|FEi=8h5L5?`~Mzseh|FXu}Q|uCk{*axuJLdAfFb&^fO5z#osb0GSzzk3yZaLZl8m00IS)qN}BjFg;NoUxgt<5ICi2M-|G1o42J)1*@YxgVLxp?60lrZUT}EfxHI*hxuY#tqKk#H_7?R1ob%hoW;yJ#zYReI515^Pz~S*36UEqCw`?Inp8m2R>#40X^@8Tvb^mi@jcop_yFHe^(lVFhYQR44EJG^8dGPwpdq~2Ig^nHU5?&ulemzO0<98Uo+G8C?QMz)#BNAdY&*XN#s&FIaqD8}TiWM`t)Qh}-6SS>7dNNC8py~f$@8$yrkOUgk!u{9NPrhu{@x=gMG!6n>MmGX9I|6?h0``c06zPu!4+fSpWCGtJ1pyL`)^WYCdlhJmMV0!B4C5`50@1IdmJ9^BIV-4mOF09Sz~7q-*EJIUn|V)>;B>P`!spOnH#lLzFIVErVp%Wv+6@sGTDnthnX|F{I{q-Ug!o(p)utssR$BA^=>whX<}|5CP`b7#-nFh!5M<QBBrTob_p=btJ#l>p*?sUPFnK1LgUPP*ru9iQ`bj?3xKd8^9cvqOwOr~5P^?7u49iBdiXRR6a!0}AK>i<w7o(-dy_u<RS5y#U!}P^HfDBt&$gvvYW{7(7qnHb@2D&Dljl13p4LDBB^a(*o@+LZq9jd2kE&M2s%Pzm6VAK73>j;lVdt`1`yUvub9jh;Dj&vX6i%y^#kpLpGSD+gbuA7wJ{k~N=r135N=`WuDUb`s<O<45fxN;r6Pjtacawc~yTxrFi@1|wWd!MM0&ei15H{n``(j#w5%V;t=SmAgd+bXB^GHfk0#T>AGf-jecn6va>Jc&Uy+`IbN=bAM@WC8kTsih>Q<_odir*a-2byqM`>**pgiUWD|8Qd?TV{t=4Mq*0Tf|!UZU*vtOVbN#7sTyMjd7dUc@Z398QJ9=a33e1nsvZ9bY&HuOA_7`P+`+y0$VX7#68I6V+>5a(|!pq6LEkm=vV{Tb%_2)0K*f7FFiHH|GG%81v*SL;#?FFJwA<F$|xeElN#cjaRhu~lpD{vyw;K}60f4w!0tIrZI<G(&7vjgVvuH3WWBOks0@0IO`!X*C=N){h54IEc{8z7@Pg{D$sz?`PTnT17rV5Sy-!B`2Rtiu5a5!Ucj6!eZalrQ;`uHn3;sarau>2NtYhYu7%w&>>O3z`!1r3?N!G!cb45P~1=8s%m@H8pw}-@`0OSf>TZp<50P{&7T&E-m-@SwDUt<nFR;6%*r2@|7g%PB|;+ta>!EMJa7}jw^zSjnW(_L3SJ|G)M>^~F?^A=f)HqUr2@BM&h>P2Q$1*-ig+WI!~3|C++aZ9Hw;y9~BSEjpo!Br0>R7C%hj}0l$mytGZzt-FpH}@fagDVrD4k{adu5o2u7*KzV0mCgm?&}q5qfKvT`@O9$DC-V4OyQ<1-Cm~^HNL!dsbYY1QcoSC3Ni#BDzKKW0Rj@C8Q{{3{(gNl*V|BoYScm;3;D0Oh_H8Ze(vlbCkWv*OeP>Mh=xMAtU^oEFkM@!TA?&J@5y$2-KoPTHtaG$k$wo3!yV65(M!dLP)F+><IZ^NQfED*Wdsd51kZQs^8Ge~M+wL8xn8p8Rir7#DZv9)o+TUoeJk)X_!ML%ASm-30{Q;O_Z)bsV~?TkMmLqR;b3fsFo62Wtp`LR&0oyX)emLJr$9NipE&C@E5DWs={f31mDIRd|8aQtdWca^vYi%I;0W-9Y?@gnylS3~@v$kQs3G`)8{(x1kl9nH#={-(B^nL~1i@4x0#Jo}1iW}p{88<8CmeDI<V&OY$v_R(yu`qW-Wa;s)W6Xi=UV%>+VoW>^{+y)x2Bx{GYIY!X_{P$kK}U45I<xJP6*wbX{80QgDW8VEopn1XpI4sXA&T6O47irrl8-)PajuYY*TM(uRerlLXnG9+(~?*QD&ugvFUc3wH;Zr0sxP_(PN8p4(%o+rV2KPRGir~M&zdlIOAb{p9;)KJtzu1jKp~07oe+C_&iyHR@U@x)aD$n%+|wjvsOAsPkv5Y0)DOYkq5TnVj$27HzW*%Vk?~2$;#bCi^q|iBxZN`NieY0??&h1K@t)13zVO8VwFE+zzr~(W-P*G#4SS*=BFp`jojmgo&FWV!()s*0(E#G3wRr3D-W%JvA}jHm}#_ZKiTwsv9XX+gfmrHHQ*AfAlPlB>CHw;HaDP-+mvv8I{0p49hmN2L_ntl`aWp+@MNJbS_;i&>?*H$?j+yHR6ahby_4~jk8Kiwe`(WQ<pBHVGEUC9CZ6!~upp*=IoHb<SN>n@DO!?qmTz6?Ttm}bBeaR)^mb&2yS4@-&)p6W9=+MT67C7LxPrMTRCbFUtUG(JG%&%_zDS>tM}c5C>G+%?8}kZC*xrYC|9}1^VW%_HP%<%x6glG!iqGgt6%NVFBN}`WVeEoPniJ+kodzm{=rGg}xyN-+6j)!{z;L~>2{R6u_oZ|vP>xsP!_agq8D4n0i4v5@<wrnGd}~Q%&L19tn-1T3b<U}-u&UGLtwllsXW&J7!|T}0UcK1EBdyT7YEYn_((w;u7_+KD7&;4>*h=!}pk1bNBh@bH3p+cb`vx=WC~r$(N&P6YXJ^$ObIQ;LmPH{z&K!BFUZjhIa;E!RMSZJ?LUmUTc#q~8JMS~`31`qmE1W^oyR&47lL-EU?b%E6yCD-{3Z{n?K-SJFoxN6YYkn)+aowO~Coh3Ta)I_mCPUs@y%Ad;WME#KA=#)<#MVpF7DA$ULr%rfW+n*X3T@W7n-)S&%6Fgg+<nflg98>kH<>57sbDfTwL7qYfr?)3<WC>xX7_UyxaLL13uXY8g_N&Gu~D|4BN#(}8)M$-HGnX(J2wt$7AnPpiTP&>kqq_Uuy_K)-42D8bu5O{U<2$NI{uPIv5B}QB^4r(kea!`WSHT-yI5RDDm1l#*Yl$X^fkmOFLGDDV90Ol>+YlyqUKsMGvQ~$P~L~^nJ^Lc%}<Aq0aUR7I<g297=SA&<k%zwF#rY_7IA0qiik+06$3M+0Y3pZ0W|>{Q51B#UHh8I6@T!{haN(&l9hGiF5zmAFqBc864qk+hY)F{=4R$oZUviFw}}U5V?WHZL;{AR3JIgNL4#Id%2)UJZJ~>WTqw!IXo4;Q7oTkF67!5K!tPKp4P+$%3jhHFT%!U)0W^UgKuyA6Swe-^L+67&g*JUXwxbV|0de~$*s*tthBud6yjAkx$;fDrMnmFL=;tCM3Vkas%=nIr9r_s#9Q;8PB!UQGL`%NdV>YhPy{EZ972D0VQ|utVi1g;sFc>AMPzdVbQww%jS3klci$#2&@g^66w2RO-6g<OOVS@i+kl`atF=;Q;2s6Z}b5J_drG(%%kMZnsEXW59!40|NaJ>q2)R_CD$~JJJ5UN}thDDeoSYtyg0}B+LEes#)HKFJ9q|9&$q7^~p%c7yWM*|coTNyeeG@lD5kX*Ef3MPV3$p|BD!n@D3gri3(oksb|4z@ytB6decB!qj7{Efg#Cxk3^IPId(oNwm1gTrhKP7`?ujdvuB4NX1L=KjLO#5bZcXXJV{yy0}S+pHgE+hBE>73$~^BrK~eXRCrVMvsL#Lp`Fbk%)4L#>N*x){M}!QwWN~urN;S`o&-S*l4bigyJM2XbGY85(FiIVwnFyVd2b0Vh2fZ+s7>k<V>AJ4UE#Z$a=ql1w8KvWe&VTWj36H%i7<Th8vWr4<|I25yOIAlns$EeFLFIwqE}<M`baSmlcje7>m2Rc*B7q9184%i?Bnf2y<m$xtO$g=|bn1hmG?LkaK}@v9Hbw+j=OH1~r^P{3b#rjC@qNxgN@bwHQk%)pijQ&TA;)0Wr$@Ob&;QD}@jk5n4Dqvi~8%a0|hq)I-qv(BlLPtcfA)R1R^;cLZg2pDUeFB>n@bnERMWuvE&K5TZgGB;uGLGZK>~m17gd*d8M$L>Mhz^CC?WLM*Ha895=WyqvO7=ja(;hFih+NFNs={t{GM(^&A+&_Ue{EjN@wPT@BpZa&Roj$y)!hw4FuCPUII6v1U3iin1LeK^YM5=v{rl%tR=7L?&boC;Iej=`V?%U{GxSEO;%o=t=DpwZtZ%q-j>H-aKf2xKlC-{mNRGUvs=u`pY?gt_Rrxbh+{648@lhKOjG=20*0P30*l*bZ(nk}pBOxzOO0qJH+nyPHjwV;V8R)-y$Ay0&Ny&vc%V$HL4ZT0>CGD$z<%IMs!M(@!WD(zzwnvtP4@NCd%wtwAxK){V(pt6&V3*&8;|7|0KooFPiuG7&^vObG3o)ez&Ejlwjnd55K7m<TO!bVOJL-ji?_Z|>lNFrnWdl@qb?_=*!qJ{Ov&NWyRVMj$FzD9>}y%f&n(5AP<-&uMgGvrT9wZ4@Kdn|0F@hF#!yk!Z|E3|}G&H9YV^MFYv%hqva+4N);WGSkqI5Dc1pGk1*DM2I%X+2{Muw<D1VVJ7b8VFZQ<YeDw;r~ZVUbSRh-6sL?*Ti$M)?XVD(J>X0Doaqn?QO_KA5l#Kaj|HKvk+9xDD(nP@4<Chiu%Y)&*@V4}=yPT&;fkfXlbHSOBM#1mL6#$z?f+;Vggh4Z_~Ew@j~IsxX>EmwA4K}GEl!*UP7;-&@{gtuJu-~N94f={c;NVz@a)NhP!EYLs5DG&?tUagmI*LOAc(?oB8zHdI&>pVQprn2(~uMnjUt1Pgd_q07y=N0!4QFgfFJ;<sQ`uB5rVYM!$BY0SZ6PQxv@4L@N|~0vya6-UD#(0++(p&CaftCs2aJ^RXdOEkV=i3l$y}`Z=4m#@8+O2wV}6*T?yQo>~mJ*KsY>~PbHf+4RoQm;;r5o>fEr<%@KR@6FqRX&9abZwu1W0eWT<UG<!$I(p;$)JBXt3Ul!mhGjQd%;<%>P;q0|h+^l8qr5{c<V+r?NHt820kO`ftSf1xApRa<Ag2cU(<zo}p&-_${)Oh~R$nDZ0xlkkHM?lVYGU3db%WG<*VX`2&YQnN%fVi8r+M37M1Y$m<IhaIJ>g?!uZq7~=un(~4V1d2rAyYLlA@8E%L^lD0_!&8Lw&uEjsV1z{qy`=3yg(o%q>>A)nN(Re9nqcCw&$LOx=vuu&#fe2N59~-s8tTm<msJ#Cr(}G3jPt)E7$M6tFX-5Cddw6P91~^h0<9sDj1P|**q?KdVw&8d9_zAw?-c1Bby~f-hLB;Df6h})#79FdY~BP%io%JaVtBKrmIf{BrBOA>Al90GiJgS!?^jhTyfgaO;hL6H$wj(3CeWqfzP~7G@$B|Z||m=f|@l&m2m`4y@fBR9hGvg+x9gy3oH|ZkLxabGUt4rZi+>DuSq-v0&s1(S@uD+?3tPsB&mY0K7nnnB_q71+L(*e&L}Cr<#xO{GIHcjsy4pSO6E9$G<I0KkJOfnP75-Bb+S2`jHJR_hQ;OeNGB@&2@On2#$p5&&fIr*j^VcS9N}#OXuBDOx~GMjbm*5A7r$&x78;e{mK1cb(*)Aaj<AGN-mw8F|FW786M#wo-NDV>lXK3oG?lY32!bYvguPok56o>hG-P=+5s|Q#Lf<Kz00<~Mx6CZ04*Y;``Zx$Zes<8Bn%G&cW73+BdpeWWkzbYx#L8<%7T;<#n+;tGYo4bL-!}Q>T7dpb2}eR~NJYDzIu`A_SnrLAXT=F##u}5fSrU4W%wVQ5QyW%gH=!>Jv&gKUGu)O;2dVICxk|D=^RgmZD}4i(b&AuZb=;9YsG9Hsm+dUA;oX>T?c(2ce&f#d(@Rz>kN|iK*ihFxwtoYV>QN|H6Uz?)aLzIL`rWWfvPEJ#GX<c%&BZuF)-~0P*3f>t(A3u!e3BP1A|zdbxq`(lll#hi!@O7b{WKp@SAxgY<kWEua#EmN;sZgTu|DOY8d#iV-8)wT9ssEa;UiQ)qfWvKdl#X)=AfDz@*YB|W~v;kc$*?Xms$L2fMk#>I7ply*t5es@BYZ2wLQH-$muV@D`0S~t!mv=AeoknME3`u$#pEQT%ZMD26o49@E}%>?-2LH%X+|jNm4hAUWmu>BX1n@jzDHndN5|*p8luT1M?FHt#T<;!LK=SU2(*i>D(??QQLTaq-|#VP-;R#+05}i73EN&e1z|Gxvla@>h1atvmky1+3X+AtPPvoPtog`uwcJ*J+CSi7C_tdrXKLRB!-~ca{Xcv3SFqF|Hox(<QW-Hp~mau%fS18-kag|om0s!?w+;>bJF>1O1=1B8&Cq^x`$-)ZAM|qjwx}Eg(R?>%CdH4U`fs@DIPWWb;g#7c*h2TcnyVi=kJwz)@7KLkB?#kY`e=GG|N=Lff;}(9tqx%mi7GxW$3n4>CW7ctp*MQ80(HvJ~;T91_9zd=UO`-@32~Dq*j8UeSvY)a}F_qZ0e(y-fd%$)_>p_7qyMb)DtgKbC{o5>_ve;WlGP#1lEPDCzk#CX3H(X53O*=m4*Hr{`O7@O10?Epq&8i`u+bR%{uYjskES8hYIyG@!!XnE!akRgSETe`*Aw3p((E~W_q$FQ5l~iVFbMNbABxFS854X(=9@bP1)DIelT#qj^>J|=D@`-UUkJpq1qq2I0|>;W9&ztQ6Pa`RI~CBNYTDavoI1N|E@;8wV1yk6`Ik?TB{SU#tXj#Kt}c$SX5Mfs@>|Rt0D;$MeC0e`Bx$Xx^s^416$KuRerMrEc<G8>?3mL_Wyxk1!Y>t@R_?~HWZ;B@`@|2u<<3!fRHJljx~jt?D-$Q`=swVK3}0_<?LU7i@)PW#`YVlW>?O)pFTy_dXu1uK1erQY}$RVMFV`qHdC{R{=I6h&U0*KQQB&@->fF^!y=|8ZBBnlgbHjt{Q)o&Q=2E#Y=Gzc!53gl2|U}N1A>1yYmCZZ2WgU07IcP^c}J}9)+7A?K?qmqSf{|se=CTb83c?4J=wTHST6^hPw%bH?Q2$DS5Yj}!B{s@B^@5DOHdTZjf~+j2Om50(g&})7aYKD!5fl)M})5|)GzFfU*-HUti|38T>i2Z*2Mr)s6xol`s$~Ur~yG4%-Jgg1lP5~&FXLP>w;w=aF19tRpoOoSfWz`x~|b9u@+z$n9Kh-I7AheG-u0yrt8>H^O0H;fQwcWEA2hZ(3(q(8*(k=1^`%%#x_u1sR3R?SmF$jr8a<>rR-Js2l&Rf^kxXs7-|-muC+qy#}}$@{e{2oiA!=fu0EOyQLd`}a&<<D-1=xlO;554g9f#q{u`EN=np%7BY)UHK!|fPOJJTN_cha3k?(CbVIvS=buPpNHzaM?*@&?3R2wkI+Qq2^P9<@k>jJ`ZIParGyJbT_SFA7yju}WcD&udwNNxAvdR1*tauQpU*)^nKqfQO->B4Dw3Q}}}dkEjp=-PxG8xo&LXju|yjqcQ>p??jU!{F6Zxm|K9T1JOaz~G_u)d7AQumIzhQX8{Cf&I9|4g50yTg4%iA@FI#jMCY%cAWrgadM{XNXRgjFVx9EwWTF?<W2>gT8E;oH7U0V>QP}34mkgH=jIjAP2Xao?yVJZbC)4ZfFf2XqVxjz-u$sh9w?=MFb3K}?>xmz2tI&e4><SJh==sA>4)M7t|63Kx*LTyGcC|9!rrcF^xE@wY=OT>mQ<*%WMccaP;Cal(^7zzrT1qidSdqVj8Uv1wo3QEbt{kia_ZuqdL?hK_ZLu=!2u~}Zkf1ewaF>}yTvk0BPBc6A^^1#i8dw8{nI-A!=ctzK&@rmn{vr>uPlpyviYin4$!dkQ<i%b-@!j-Y30R=pCUZH-p@wjVL}%vc}VXtf;)o3jYnYh&Y*BaG@igZ9T`e*v3TVAin0DISz&lblz`qD88xQ|QsB;vm6e&%pLh54_1ZmCRg4PE?jBBr2v60y!f!q>DaMTQZOtDAH{YOh4Ona=fy+m7Z)D~PwC2ko3@imTH;$QxGonHh0x5PU5Y|FI6zQ)4i(BGf8W{c4zN1f{Pm{fkerS0V4@DUd>=<-QH``SSdx%`xn)g#eV?GtdEGnPmWPb2;x%G?`io;v>OEnY5@g5zRPg;avkCW742A0`#wOh{v;TFJ>`2YOGX)ghCkqHFzvdaN6qkm(rkxg>OOjZg@6%Jx`__k+5ZNwFv8&{q`8{jgZ&<bmQH#R8N0n`z$@wq2#hFj*~em(HW0}HFbY(?0^E+A7PZzAaMl+2BS%uK&SG=--epL?G$lA4K&do&)zZr72Zy4G3zbGkbl%o6b2?H<`+x&3bU@B^<c=4g3SlcL{fmmOph&3e;Z7;GDW52E9DXC_{&J3KRle0K+;kdM=cq2{P($*?{igdx`2Ykoh1l+IjF-sQbf>9dgmMa1ru)UT~<ww~NP>|!E`&eaJX%ChwhR|G8`;|22m_(?QEb2Q?WW5c^r2pTS}X6xtQ2Xi)_Y|!jrSw`^%c{-?|+dSoC_njK^`wH4Jpc3|wcVw~YvdnvPvX!m!<yOf^xdtWlpDyj8%xY<(!E(96xZO(D=G=*EtMrodd!k5MwOmEGb6h!bGgU9%%EyzfJFF(@54O{ED*8TO1KCU_zY(e!=Dg+U{F+iE*o#D-MtW?L)8gDrY7j2S*}u510O6~$5WlRC!9$=9Rz|o87ppoY=o_@n`;R4<81#MA$x{<L%g2F(n$z}FTypLfC-r{VH?-L6W2Cj`9Z^;r+pakZJvR3(V#Wlmg4Hl^y<`k@^V`NR^6x3(n<W6nKsgT^>=pTqe~@dQ#UMVgmoZz>2RO_jj9GcsF!I$WmD~iDVMucLk?T(7xg=38Drs48bf&Xt^@O;>3>*!b)2FjfR@<Dj`@VCpbaKiJYZ5-m<{2VuAtpR?Foj~#67k3bwB-v}Ig)^c7I>GVv$w=*l1@SvrV`-LE2^~SEIL)O>p+tYn~^?ux+oFdP$cH5i#B=^J-a!R@UCHl`ZbxmnkuI77dHN?iSBYa`JC+>wom(td@tCmCSbb|m9y-y(%@JV^DA;W4GpQ=aEdFna8dp1;i;D4Rr6qJWu7t1H`Jyuo<I01&F@I1{->yYm!RYVgdEp8?(}ylSF{&NBBTwZLCnyF1fu!RTgHsWwJkQZlbt@fJC*fO&JwTileqGtpirbYi#mAV)!&)vm{NjNimR7;VH6u$v_r#}!SHOFA_>nDr<R<@s1c<iCS``DDNT^5bVGJT9%!OQq`>n~(sb?Q{eLfF32j0;2I{@}%WuSqinUFM5~Ni5l<=eSsOY&P%G#*JhQ6!KZhxm@opx;6-Pze+enb~;<wjacpsvB?56(Q86Ip?<o9>DcV8IN5W}-4@<H@%c(`WL9<~lGa*Pww96-0frTSw&IoA>)7@zSJnz*J@z=%R|f>f)2CE?&z99w+51t5S2nx7v)!*gC$Y1(4AQIaXKbnfB@*-q%_T^@Lr3AXX3{{u4lu{TU!zs-3$5g+6!<Fd>C)6?Nx-CSfgsR)k>Sk;>ocvfS?U=;gX!kY-K;WG*cZz~<#^p)kOg-e(D4VK}0Mnwfe<R6&@6U=2_rh0E`D$RGx1wq$|XY~o%QpWMbd%u#i9+P1PFgfF+(8|rg)?*gFU;Y#f*gDi$Lwvv%^9Wb_!+*UTQn;uo#^a!9jiil&K3IeKo>8mpe^n9=ILV3X_M0G-3v)WgU#<@;_TAjWI;QyZPmH8`%(@Hwe_9WXDpJz?)1$d@J5p9e0%)f#&Ays6!N&}Kate{@AuzVvbm%H#|NPn0g5nyT9@$Sm?aQ{b{(|SGuk*yP($-ycc!~qK1wRJ87cynaiU!lz|94mmL&r5F*8}eB9|9uB^WgRc$zx~K~cS(r=idpwaLb=j*lk=G6zVSuH1|A^rS9OV^+OKW#jtd<5x37)E*D(bOT|;7^P3+@Jhx)p>xHx}6#Se61^I!jkfK@^bm_cj$lB2{E_h;zAk5b+A>Z7yqn{|!duquT3jqp?@3g5VRO{>AuTy~h#;pY?-J$3z<O4pXVNUp5J62q_ao)&22A^z4CDM_l2`YPDMy;Y?<_XGCI4hhO?3e;!I#rnmdq4t+dI?joI{%8zYSN^D1HS<z5{6zhQ1(84;z?BtVIJg|Z!F3X8$OMB@X-xg_n5qR|+Y;{CiW{2$XEv5oLubnxX)%8_Xcv$|behv$g;|Q_tmTFl^H#J3-;H^!KOzS(=^FqBuEa5Qmm<z_UKE=h@L?5jIX@=^46BTOA6_7Zmn>k+lb-?xJdOdEK&3(b7V?hGCpaC8er*4%P44_k0)dxRLo|C1v(T0(xq(CwcHc0KI__KJ20{mf9GC7r4z<jl`sBf(zC;b`4-HguS{IZ+#{7gd)yWUDgCeSM7%m&%PBsWschLeaq8a3P1L{4YH#XpijN9-u!wfTGe7Atx>cI2KAwN+9f@h>YjPqPNC8kce&Pdstc1jtUO-V%i2@#lKMxGdOm;*}#Is@u}GNCG&NP&a9?pcXE^y3^vp`Z^;A}X}vViOMvsBlcJ2!W4?T7nkzH%3w1F^ta6P(KaXrE+9sUb6vX6uhCBXh1Qc87(&EM)3!0uN9@aO-vHhf+QQA<mQ#Jn|Gt=YG98b$pmI1K{sU-Q(kPWo$PfQ_ZKc`^SVsAO;tOt35^5tz3_-2y#l{b!zOS@b=ecOt3Oo}7mqd%=)feJQnt&a?4w#hZ&Z7Gk+}ySli=?pgT!!6%41%X+sNmH=Z}w%=hnUUx~|AEkIH>P*Tt2j0rVRD_{htSOsoB5h;LznhIBLgUKl`2JtNS~lpx`{8iprI<VDvFVdFS-&63}x!`_wb{_B?!?ptYqf(E6SV9vMUF>_q^)&bKOSCT0FJ9cA_9J$Hr4p(0vN0B$^{ObmYybZ#09m~asvDG_b%&aRx4ha}2+D8E&QzB8-TxbxmQ1)?QQArn#sTRsEETCxFn*jr9UR+euVqUc7HS10es17(lqBI9EIAE1|G#FG8<vbl;IM7+oL<1u+IhK%+3J8cLNz>IR7K&p+sZbjeiX}0r3$j!!4@WsHIw86-K`PxUvw+zUjY{Zj2{g)pummQ~m4K80hr{8_1g0u*Cg#;;B~IgbI;}F1kZ8apM&QA8Fd~==V-yc&;_2wb<LPunFwxvxTzD)jIyyHV-E?##f;li@A(l!KaTpQn<MC7|W?}TYE@^;^3k!?6V5vNqK5C*Y*99@<Q0=H?9bkGPP`D6WC?vhrWkCxR6Vj}J06{Y{WQ0E}mpOT;kRCAZIR$3HQdC5VC=V8xEHG!pnJ5Qh3}Vs;$b<l(m|zkI14xldQ!OSKj5aT)8|{$R4%)qy61HQwlxN?UFT$7Xl!<h1pIrAZ#&_@koqIC&dpM!Q=%8~hvg>BI6Uys#-na}QJMW}{fdSe9eKbP>>4AxC%|Jy92I|``Tu_?GVnQGhA_Xq019QSoYC*enNH*lb%SaJg@xfq3_|L<8!<CJwSP;F8@Ij6%or4epJV>x0;=x2ke2y<SG9N@tRD3Maim)r&>=ms<Ud#jq1&poR>;!n;m%Sc5XfO>LCL|t2Jg9~O4RvkFfL1<$RYGMlQeQR}pC{epzTEBK{rEEa$9Dbyysu;Y#~fqS2zlj$&d=+R*}Xx@(sv*JJ1JxA$jq>R9m0j~9lwj*56ajqHFAuRy#vh6w{bTLN;C}~+!!vTV9Wau%5HzY@h^S5cUiji_xgMp1J%KQR({;lo8LOe?a%tzN(rCbf3czOgWUYCpZjk3s+Av|rO0~`{tn|t31##4!u?-mT?m)XaocU$s*Q>INHu-g)}6tw*4sttAcjnu7tmCx0@C2Z?f<sfr_zyz3UkUJw$z5CasFhIiU{{T|8_rn*$xm5tx1~M_dBxt=hskr^J8zj$@sj#-O=NAl<w}|EsL<_^PUPY`D90r|ApQ3<3@fR6~fMou95}LNz{4!>zxnVMrIvfj8UI-PMykz4Z4_}=bu<|WBeS)|L2^Y;d>4&PXW{M>i2qKY&w-gB~3F+4&PbP2OCq2-zXV9F3cUG;YnV1>H3{*e7!CwSJvUtjsh4+Xzz&Jv*V-eW!&!cwS|=vVSgGPUFSSqN5kVi*ID%*DT(!aRTn*9k4pCxFcXun>FzT7*lc2LX7RO3f<6+aev~6*BEc<qRD#aQB<y1&wIoUHz+`^tW*%S~=`L*(`pn5b8vFEwIxL+cnGOW4Tw3w#_Q83CZll{x8>}7YF=M2L$eG1|k)ed#*5xnnLxTfbX6ezv_TG+?F_cLN<7*NojHm&kAsQaq!8tlKNIVx`zI_ky!985qQ`nezd$vtniB;yz&ET`UT<9`3g!uR#UnPfhU)ZpJoBM%fjF3a0A3sPn@H4YWFGl6T=eFZ6GwHZh>e$38Vwo6`-M7v3hAR;P0kOZm63XZg-TfS~(ig(XibCjEIvO!1@vst1ca8nFrMN8z=l|Cp9@9fZLm_AaNg?J`nvlhyZu>VCxiIt&Z0o9(D32$u$OTcNj*icPsT=ibw)T|t!Q<p@KSq>YRzw7hi~uTCG?*Wp1{Dn=hRiif8X!w`!I{dUP==+aO*Ba#OFVS*Uzkj6a!WOInXo~`w#>>9v>Lf}^ak1cRrz2`xl2{uCWC|mn$kr?qT7PLf)I&0x03+`WP*T9AoD|kMabZ6rn{<Pq>WW6#APGRS>e!pT-3B20S#J)<SGe@{F}mN%na2~7Zw&D)u1dIm1U}iGH@dkszeu!D+*RkG>ryD5+o81OjKuOfdDPR3_8LfrjkPf0kF0|=8Wr7%u>wcDn$?uB+?!h>lHAV+0iGRR2h*r)<&h3sK~3;+X{a0+lC*bML@ap@<csP6x?k&bztv8N8kuV7y;{0%sCs>XGgSUIL|3PTo(#SLLtqKR-h)2mzuPU0~r(gY$inl3Wo$3bS#LEisrSnHfc?zjU_&9S54Q%trt{PjM^}R=ejo9ndJI)J#K7Q|3_x*Nqx6TaU$hF4u`S-3w6qYD%Ln0Xekz-K{f`4jnaqZQutE5<2j*@d8#)n_%|z5>%(OeA;LK`b7r=ksnj@lxxLA^LGa0fJ&dnS6q}+XO_z#^=|p*B3|4tA7ngxq5>;8u8VqSNO^9kVp=feIjEc%UDh&vG+m!;;#N2hv%ORAg$meCMT&zH`45(#D85jo|45kbN#(JuzNF@tHx;JlRw-i%$lvdubi7RP(uO)A$ETsWxm}Y0jfSn7O2ohFD?Lw$LsOpHeW?e~_3j_y-{LIeZstk3ZD2s$?X=o;+0qKBX!BqN<TCj*F(<qCWc3W&tXc~5Q>HVtZedcwnS3bw*D0i~qzsA@do4dDzu9>56gfL2v3L|Xo%di<Tets%t%hmX|9~#Q!w~KvgXi7Wo2iakHH{xH)7x%kc{8s69zuXw#d+5ya_q}7;AGx2ykNo`pUcx8aF2|!DQQ7-`fKJ`n<Lh^iFh<DVD<5pfkvsOrf9yGqY@?4KL;nau=?*GuxNWPAYQ?uyp1-&cT|)kj`i#)Gv#~PD?<n6x2X|1q<MsEB*}M4GT|zO+7QHQd_R+lzWy__u+f<?Cw`t+>V-<;d)Pp_IXedjmD=R~W5)u&qpu3mczx}*j|8vl52DvFBVRTNyb&a|#6^n6v{IVnb|CYT`I!pI{h7iK--<K?V`+aQL5=w4nxiR(Ijr$z)mkxcU$H&ag&#X>iNM}5Gc=Y>6_zxXBuRngSfRU(nH+?(a^;LL%b!E6O@;09dyll4E*H*y=Le)%6MZSCMxV>fAuT}lrBwqkz;&mVsRKP%maRc&k{oCfQ9eZzVN9NrauSzZk`gJ$2USHo{We*X}S|J9PF7pKAL{)B8Daz?oO%MxaqIjw(-AXHNAWfdjq)DPEMbg@2V{)`@L~N3n+vpgq8KGiL#ZcVjpvhqrr)e8=gTj{WZkwA~Z7!cx2^2ve)j-ZgoEcG88HckBAJ&G0Lu2W1ZWk&RwWhOlD;21NfQ<l^tvG9LMV-#I)LGGI*J9CKjZQallev*w@QK`<&@`lt$ywS4v>|;UiGEb_dAL*(NY(`TsPvf{lQK6LQwqR>CQSDDy_Fl^GIptf($iV9Ngx|nLjaE}HYYS|PRgW3&}be%hplq#t7+#L;%DE-%ouFj2wUs+QC|o%ARgKdZsd25=W~RRqu(vWiUMGi2BV;9U?9!>h|qu_7deQ@fAAAuKXmS^ys`VEjQu$FY!_pnb-&L1syfnQWY0<863pGN-Sq(k5R*tYktWh;G%q2dw7PRne!oN|I=+U8?gn;XmQCW49eQ+$GW>|whv=Y$gp7o}rI5rJza<H@Ys|fde&CGDM2CmRZ;%hx#wAh<vnCjqYqG|GX*@z8SQR2o!%{ITI9G)rBV{(2kc~#CLF0m{TnaXuPkaaY5k9<q4-W64eci#m_+UH4gZuc?{rtu6hK7a*jc9)|#)pUyQ95Kmn+t<p3SyTHq#1f(Dae`@vs4@)5V22XM5T?Tq7(~*!8kx51SCYNG#AR$F-as*%}|U7tg_Hqs6hLm!y^KQNf?OOQmRnHIKUvy4A&F{MeG1SsE>)F7-FWS*--W|Fn4|r<#soU$#;y%ZGkmIaC<|HGD2o_L%Nuuo{L!1DtNqlC#A~FQj@X7KxrU?Fr<;W*9en%Daw>4M&)T3mReX7QIl1YB&StTDxT+wxbjTO+%-_u3l<h*6Rd{59I4t03`~XqCb>}}kD;*f<o>+kT-=j~0#h6YB?ugfGbJ*?R*QmRs#9t2W9;f-4coWKR=pxqdruvA*{sQbvLH+@pI|qNL@|kN#UclDCeF8&q<@jh1A=s!T#s|{;^b&D6oV;Kr$D6uh=zcK%*rLrkgKv#nyNx+e!nQ^nq6*elUr=Ho(FXhhT^H3mWQG!C$gRk540VN4rEc=QAcSX6ATOti5<rFwsE)r$oigq4q<c&7$6%48EntBepheYjhQ#z?tqj@IwaLJbP$P<5#S|cCPL<-fPMr9LL1igSGsR)j=L-3D3=6spQov)w00`SngIX+0OLRa93B%1L;`t09*1!}`DDThl1WZP)HpR7Qz0e9j5Wv@Fft$m1c4wy0HEP|mq(G2gD8sxpzCw7h(>d~;A3*(9Hi2m`kdrN`jOL>*m~ou*hs8+3gtw`F1W|sMm(7gSd0R<!fyt<vp4|8OS^P^f>$YtNl<HOcN`Q*z@gK~k;+9*&%+uc9CG4_mgA-aJVo7E0p`gOAYVE<<49uH0~$YLU6M4a;Ikoz3YLD8%;pR(=A6Bbz_HwQUFgHA9DmpinMs73AxXfpc&;37F$RKhPt*h6C5Z$SW8q=Zue^I3^JGS0%1Rdi8)9xh5oI+h+-tp-O;blkU9!#Z*-=xkgk<n~0lA9QLEIm;{2#J3b;)7fljH!3Nnfeq%zD66Xm$|W5QJQxL)j)=o{J&si7Tp<$<XoG3acO!Wtg-lcT>GO^^>c)4DIMM{I4H%j%w8E{BuNKCxZ$8@r`3bQ;pfdW(cSLu31w8=nfawS1C+rjp4Gs<d`XB=IHD41_Hhu@1@?HM-aWVU!GLJV7n{^00>n)ZZ@GkmjLG_ud4`#(PTy`AsM+vGO`EmQsU}C%^;-cSt~RMt%kvAE*AJS@T}-7k2UDJqX{Q#wYE@>$UXePfH#LfU`qi`cx@|15~jR!+9GKqZr=ee()MQkqm&$Ixert&{~N!4qKo^T9W6&F^P$x}o#lfw-eJ7-b2&|XSdbNiowVeu0e%YuA3YrBoj*PkEdYxlt+GDZ;z>qMK%^cA7T4*}GxnJBJoA*jjfcqw{}|0e+^0`NsdK9rcMlKuq6BGquRat-4wyijLzp4EBh1b=6fntVI2RC3GF(6a&mI6ImdEEVx+<m;jg(2X9kj8IQ<=^-SCmLoDy7$T0FXMb+*ysf<z)v?7GfOSZ<1Nco8)c5QuuPcC+(S<gC|;4?w!FfNE#BA@#Lcod_zNyY^}apQZa;|dr=k(Ty*`J2yWgva|}{}DJc6+vJodJ4W?!YcBG)R93Uzx=nQQ|2amXBEo4+njtCY-yTiN1deu+|_$FhnZa5c^+B7vK6|1m)F|dVcem!zKDU00jXJdu-oS)L+9p{yrUHST$H!P06t3aWaN2}lB1q6e#h+utaC8r$CEc)YV)_<wa-=`Z!-64KkU#Tn1#O9yh+iVpGouvwG*rDN<wWlI(#QfHZiR>|n^|i#dY^PUyM-$y16kFO7Z!fhUMcNLrO1#TBX-Z3KS=~mgrc((t@tQ7$W-s}{P`<-@Z|B-WK}P|bKj&Y<-xz*FaKq++TLpO!iG1&E5SrtDH0(VEa^4fjGA`16lH^;u0OJD?VzR4LbK=WmF-SbhTeQ4K=D*A4(No;X=Z;&}VzN4H-bN9F+Fsz9eWvUviX!nefrl&ZX&thmK~2u%FO=8B^`q-%i8TRp3YT!lULB4yTDOeI%p}j#{Wf6C#O{r(78AMmJbG71SAYlYeBuz-NPp(ynlgo*dXGrbKcwK~1s4HUKvtXEAgp#IjgUAso2zB6Wq@)lG#we}knx?~QXK<lEkJ(K{%&!177m06w4oel?t<VZJ8`7a5ekzX2C2umTtezK2%8Tz9_uACO@vv`hHQ~hH^1w6Dz(y1T69;-^2VkH%w&gTLjvzO`K-x^aG^XP57glDVy1jZYj#RQS~-jkHSr>71nip?rX;!{Hqg~;#Ymbg9UxDZvy>b&9O8MDv{AyKqn<NL0t1_fmw+?7a#5X;>*>NtH^~S^<kK-1`sBKt58|=HE6qQpi-!xuxQ(mDRdZgR@4M;iQj2pPg?t^t1{)jG3tms+Hqr1AHRuehRYo$c(%Be;Ux;qx_pRK|0fF~3?0&Fku23p0?FCOa`X%HoK$;wp$)omM8AyKp38Tm>k5te%TiVSWGZo6%(>eJ`203`1^VQvK=eAhHbAM4+%pxL~192-tx>t9s#xUo(ZfX)MUKpPgm_ah+97DaMSka=CTkZ)0mP#;JQKCi5uty?RDnbZsK*=XS+$MKnv*v*J>yw>ot5}zU386R}?~IjTxX*YqZ}m<W&}`%vervQzU>|}q<CTHvJ&%6AVu=nYceYvW$FpskX^n36`LLEJ?G61UF0<z@pMwQ`tD<?kO%$!EmnXSHRIc-s(nMcR^uJZ=S4xVRxwP6uxW3Jr+<CH69)xAysK6Zzl^QRW><WADCFxbfPx@?@cBtBU@3DFi032n35#H3Tjn*4=D<lmKi8)$ohbIH!@(6DW28$hcJAd-)(bJGi_gQv5i5~3Tx2>ivoiDOMu|)B#o!vG}avA}c!Dc8s0Ie!?DE?M4-mj_^MzyV`&8lpynBzFFit^sr`m0f`v}dCaTF~iG?>ef{Pjrw-6=22$62s@~+()V<gk1X0S*7J#KYMB_aqtf&&v`dVZe@41bi)%)=ZZ-T;R^KZX+W#iYG0u%>6PLfwaMWDQ29{I$WA}Hba7bOS3yi4D>ur1qx*~jawI5{-B<}r>*+P2a=l&r)g<T0FW6O*Y_FMvpiR(F`l)BkRCg41x>XHbtPp*A;4B$1r^n5)vE_?R23lz@vKl}ql=cmF@eZlu6k3qx{7$;SpIoVYO8e!5OZ0?A-6^z$S<ZxBDc+U^?uO&!pT#e<Q#al&z+C&G>|B;Gz&0v)?|O~xpq1e(zHd<Ylz(DQ^>tVI-&$z*awu9w>y=4|JX*P+?SLgTd=_5rN-esXWt@es02*tSsF>U)EO589U6;<CCX@B&ujN{!s~~edXnULm*=^Tbm$K($&Aqj<H6ASG6SZ+y%0W%rHAaaFMrAOx7J@FqA=n~ZGFoB785UTK-Rk)pq;pz@(kgXF)=h=tMV&5329kZGK=dOHIvapE&oLHLackjnlo@f4R{UbJyP6w)J>mRB^PWsIOxlsTHqiV%M1rFcn*|sLC%Ck#JM9Vy{?<-AzDU~fPz${5I{Qjlgt~_4o-T_Wtvq?Wik9lFv@{Hh9tZiIZ5|o~mVWv)VPlcy2-;)Le&DLO1l@L0Vi}5bggPLki?@OrlkyI8noWmh(omctmtc&!7gUCT9YMGXtZ0iCibqgAZk6!)+G#=rQbv=*E{P32XSv&LB1vL~kTF;uC3i6G7Zf8^dFuEeW_#xlo5rT2Q0@$o^O=jg^xOmtRC}-4dg1s|pZ(e*cO*Hr!$KvQJ-7x01(U@4Y|{kJi8>IkTP*d4PF7_%@+qswXwvj9=*xhGueG`0!^Be<&GxMh*7M3j;lK&&fC3zRBaplWSLTq_ToNI%)_c5osV1=&7bdqn;7e5(fsHK6T3O%;D$3wFxpt1xRrgX)f>HK^6UfqEJjaFm-E3N3p8K2mY38+AFI^sN=TOm*f*_mfzHzQAWGhLxJ#ampMl9Wn)Y43>xYUvRc9wQAQpC<>m#Hh8;xj?Dd@d+OejM^*9Us#@7leF#oCqz=9aH7t7P{Q_!UJRhkMpTV8X;Bp0C5eEq;6(ywO$7OXns$e-!RS<19%dj2x!%ZR6TD(G^xDWNaZUp=LoB%scP#al>37DGa4Bv@fDP6t*COnW;MGEA|nnY^8bREHz7{P+mfbPsz+Cs0-bwbwsEAT>@t~?4X_FWp4~}t{wb)XI!kW=?pU#Yz`P|o8wO^XX^mJ1qoaE0N*!<8R;Os@JO>fAk&cGc4MJDP9Qhs>cIFqcF*rsossJerwJOodXzEvkPxVD=OwnbxXdz+dkyDT-P6HG^BJM}6+F`Yuf~+smE->W35DZ0EMM#}PDEwgeNyd;JG-aD^D53Jw&F;!GCQ>wGgM#yQ4}c9JG`#TGM6113M%xow=7u9^MgC&(Fq;_(mkdKMT~rN`Hi6US^XoSt)*M^k+XOmgdrpYf=qVkmNLZfabaBWXqckD-2(*)-o}%|lqN87>EzD6L1*JhA(EG#k^8oWlmfgCz=eAwX-yDR*|G~>GTYfyE!$Fl4P;r*#ZnbGpRl&LRhe}_1xQQLo-eRCG<Sg%Cu$If=!$tZm`#AD_Jv@JIRAx9}b3YXRd5<4L6FU`1Vq{iD{pN+-?sD8aqI!emql}FuXyZVjpUU_0<$Jn&qdG{47T=luCzcUx^vbZFuyqOW$C4925<Lo6wqFu|zD$et&uDfeE(qlgxHK(jRU1sBFZ+>{?X#>~j(GfHb_qcKM|;(0#_Xxri^w!%>TH${XV{F&G@ouknk}dhXx-jA?09wzt*6Tuw=@kfBkTD5q*n4l<X1C_MNIPZXM<HNq&C}DHiXwrg}7>=^l2$$%!unVTM8#9BVEs{kGOf@nNAh2?MJr&P)$fBH}Fj1A&=pgai+LI5cd$EFU9>rs**iP-=s9N6Pu*hPyK?Z=2v}7sIA5!rb*GYf<4}PJmD=QpGer^m}?fBm8&7>4XLV3+>*Agff*<2sk5BozDy#%fuppj`!3Ae?v|2O@`;&Q(gxv0=f=Kj(rlm<_5xTGmk9cd)Se)fv?H1vI0cbsDV5R0B+5=?=15U8UrUx!)6+wcxDQGmyD|$Zc<NV=Ez><6_C8oDG9Jjl(hMzxTkM`tYO|g|WJvOPdf6R3gyJp(Be`=%Pcs<w4FbgF>jYkl_7gC7NuaClpHF6chTt(mzfwt5^%p0~xLH)8Ao}EW)>5;EaJG%$6XU314k{+M>FcyiJ^h{t(!+hGeQ@1~H3GeF26|e<ND+epIB#a3?zr9YU963eC8kEeox~ZK%p8E!U7D!q(+ST9QDi)+2xl3SOs(be1;*T_?fow*Frn1~pn}9gc1^-oQVky)P-Hg}9=!{-pj0OPyF*z)N_anDN8q8LwOZ0Ewxt_m@BlH9sFViKI0Z#JrY>?L);<%qb1n}H77!7LGBj)Vn3cfR;Po^S3fod`SNE{GRHiV**vRe2Y58BA`n_RN@R~i>6DSyq&e+q8OxtRd-8<_NDh0gL$l`1-YuoHlhKL9;7WgAv`AmwWz=-ymBu|2`7j*#5DO6xL2~cTeq63wR3s^o1_YpleN=gR6?(~Ro5dxlzM*tNm2+{+XT4pAecx2I0oW#rtiN48or(}8&>zN5;+JdVW01+(R8|Jm~Yn&?Qkx+2k7~c4fLdY(~a4Gx&I)!P<X{Odx#Y$6Rp$;BNV^asPf|jOV;rGw8I4bg5HR6=X@ZeiIio7T+HIJ#r=2a(ZUwG8kSvPdt-r87CXN9b62tDjY&P6;&%)+9YRvCDr-1^~GMXYdU&;0YzMax9w9C;aeEXC-Cjv4CI=Z)yZDt~$1VG_zs;R;Ko^DW%v9>0C-z^MZ(Tv$UX12-#(6REy%{1sr=B&~o6$6fwF?ZpSI=f_7q-`9w{mKh>J$mkgB{~A{d(wA==1MfmP_Gp{FA_656#{%k9U%{m#Z8@Dg_Eqax!pmal?SU9y^$>`FtYa#a8AXfHWpLDd>FPVNx78@N3}V^T1vF#c*e8W)keW$n#hezC{X9K~Wh;zXg0Z*42lFUpjTop)q+e;`rT+P}&r2AR9y!x{T`VIA3#O=Uh|)o#ISU|V3hCXi4jbAMbo#iThx5?@$o7*h9Vrg&z5k~4<@Sk03L20MTGefZ1egzd9$viPIw+k&2wz$}q0m|QhBWTuaX9#HPL*Z1P|maVoLf;Z`6``;n-B#Cg44H#bahxm&g7(~J%4L|g=%)wMsMU>i&myQ%f+xvssU9gJTn#bF{6k~>y*KceE9HE&|T@oRanBfv7HCQdah_wBsNG=QI0Z^SoyveK7T0CRcO|br5OmKH3(gkmuO&yBlaipjybulke$qcjHJ^g;jt6iGq?G`ih6{)?hTccBaqG#5d8lNi=proWMVtxWM673x+s+GvNGD5!BT31C=6|Np8SdclmI$q4%RA+VJ|WLUNI1Ju)cg(w3WWBQWO-_69S16mhGnwq{oqrJcH6QwstfKjKFz88)~Ppy6=fMBP;_GmzC=cjM$M?gQXHaG(ZmXX-EW8F^HMs)TsM|^#zx;Y;u9#5Jz+m7vEDGZTjcJT25_A{7h9&l@5wi;~4bIDQV1{G8xLE&r>h=O>sYlREHr`)mV%vbzx}4qbgVTd?EG4h+7Iu$`R@4=OwCUlG`YyKnS15sh%%Oz7?r<uTay%<Nl}5Y2-dRZ^+I!-XPi6_DI7XV0#GqycM9M3#w`)(!`+co%xK<#bc6KOE^A8ZU?((^Mtbz+97P&TWWZMg-$%laL4FI)Dpo^ETUUVJRP}2*{ZP16u+p3La>QJ^d{OOgOoHJ=~tNUiGMFf(?NEM^y<ZajGG=UYBSk0Q-cP0z}V!0DMiShDm@RfJ*e4iE|Li;GHb94)1GmDVYv_$&zu9BV!b8mGm_&81W41@D6WQghI;RI_}=_ZwYNTx68`y=;#&eeze&2e@kax(Ch}5R+r4mkwTu`p)f)eXp7*}rxeNTDLT%E}d_Z^IYR`m7^6)yiLuvF50H~og-BL-{lA>}fMr>GH&v?KIhXHq_)-51@Y6IcxQ*#s8zm*{jcHw`w32ilk+>(kf&9=#bJ`f;Wu}5r6C%7|eAE3N1y_%d_KL7Q3xA;vqXuTUV_zQu;kf=R8=j_k+;_ip7w$tU2;7ODHFk-3q4yeiEpDIlwCf}U6HcKIOm3dd_0+F4Jk|?>RPGwApiXH8+aMz=ucV#X^#=hF({#_C;D#B3yp9-$_hLO%AfB-JzF^*Lgu|JF}cUDEK|L*j_{V0#(R<m?D=UjaKO9cHWLmTwVvfei6_%W>%9=*0rIT=jYJvn!0%`5X6e$l0&S{KT$vdzG6vNK#NC#`^@&Lmq<<V=3-c6OOSjP?wXC%A|Ug*Ja}5B9PeZbO!z3;~@3SVUsLK&SX$fdc5O=8oZhV!3M)w@tiS2WfE1%RH^;o2({)Q8&PhoV534Qb+4@lE--79o?{gy{TVt8(!QthPwI=HxVpq@j48LH<MH4mft-vGl{xbgGr`*&v_&Daa=3$UeeTTU`t$iSLjdOrU&G*h$qK!T|YJNx3t|{6AT}CKZ3gUY2$2O7kt1ND^GP<18JdL`iLxai3s067%>J20x8$IrlzX~ZJP?IGcZ<Jyl}oeyDXN`+4%9@BD|YsqkL%&a;79FOpHEjiSOLk$?EfCxin6C{X>CF_06j_5y{t%3ifzOhT-#xUEDip7>lU<?<tB*b4ES7F!f75s0NY97xF7yB)~;wTU3IR#fX;SF()U#C6Ht-7120d$x2FyD=;_Fil`^|<^b~ryg6$eA+457yl9Q@_G)E-=KKLDZj}^|A<s5Kg8IAbtl*nr_;>I7YDIyRwMe_9rf<rkG|i;&Yb?ko>0+!0IZj4FKFKkv7>LO$6x0$xNs>X|)I5r{AE&T*iK7MOc6VN^pTP|i4N_i8j3ZjAv-hFf`xT*HHfnYes;Ak=VVz_Sl1GLb+L5Pg`0COcnYxCgU1(X~Le!c>V&-g2CxH&|pB0nA{3DRn=}F3<|H6IsdnSbQ5J`-eL)aJ~`$3YY{rY9&dEhK-cD^0(<8Ze`quhHHPV1RBn2<F1$&~iZ{_@m7QSE2aRhPWY6{sEj!t5>1FdE@he!<FOLp+O#7^D2fRV0{w(5bW^QWe!e$Pc+EkYcgWw3abZ{e12}aUM?AY#2)*T$XgxKEdoN)Pr5#V6_2&HC7lYm3X|S+T8TNPrm2{#5d^&RvY#`Q-4tALUX_*&yc^l>Ow-i{O}^E$1fev8qYgxntDE!*ZNedg;{mx)FZt;s!JLd$I_6M<k;_VDVrH^(jOQsCaYE?I-jxD%7JDPX+{CMq9RtlO9`+?euCZJDD{IlB@95e*a8lHDN+(r*U{ChHL7}uSc$MKyUZL0(Sw)b$?4o&iY!Z+1u3Qy?@U?ytZaJUad$e8|Ce|J0G&*FIi&M&q3i8mGe$SLra}24L7l}u#{|ZmS8;8$@>$PdLyRo+OKCqMo}h5A2@Mx+9xV<@X#%D~P{1@l(AgJ{aAUoQ#Dba?-<RVP$76gzWHynUC=){m-;uE~fpWrSkkXXKsEBrb{ob+Y8tO$GxR2FEGua@t!}*37GNO5_S^}r*6Aq%BtqBC{obSfj>%+{+2g+mNh<EAo$H~5XOi9M?rNo`vJ<*s7!qnqfQzsk*7tc68LXJ%-MiS4DGJ{@a_y#qV!$S?&9ZN2J`N*=HxQH2Nh=e~=JQ6$6{)Afc!RDzUtULkfia3+NLX!ZTx8c$>1DwPah%|&Z3u?&d*hn(ms&1*c#I%cS%R6cH0Q?6PbzIe#$`6voi9sZNi=LG-5Rm3WL`qK+Xr??ipLX*}c3e9w8}9x_BW9K*8j(3*f0bX{KOg{}%de3(&58O%z+4f8)WwgCrSzua){FDAH?r8_lN(TMm$xJ0D^xq!Qu1u+Qxn(dupaKPLZQ&x1wpRR(cMl^%{PF8n}=nYBZO%x06)lTV)YV0l@v3#RrDuwv0fXXEaDr~3(B&R?r<^XM7a_i*10xrq2%zj(9RY<APEqjwu+N-cv+`CU$wnPEZtz$cDgSOIR?m8w&1&URnS+5r!i(H>szUwsv5YE$DD%R#c~5Ch;|`=LG&Q^F|)%Ey3*Q<uW__?4l||FNIRIpL!xX#l?DV=KGrGQHygBZZ{;hm?F2{n+AWKib{hUp4t%U6Q@LJ`y?g{Ve4FKjx20H@dz_zC%|$<?2|8cdt^v3&)0RZpo&M*kV>j8aD4MiQ@WX^b0#Rb#8z9|!u-xz{;EZ{CIx60BIJ~$rrx64%yPGKyo`ol9F=#>>-IbjlMuf;fViy$0VOtUX+)SK_37o85V{GV_+qdt$Jm9|v{$<#L@?6E^l6O;^fxKc)AV79k$(gIgfaqP!N~!Zs6RS+fW)>TJO=|6OWy!9~F&!0@*+{lvW;s4l0hpn5;M%6JhUJw1aR=_r0ggvx-me+Ah>!|idtt9Oq2@l;!sYkR8l@}5MbJ-SG;mSe#3qw5=eqE%tmR`pyy(<A&L^F%g2aZUwxAgruK{2)A=nT-CSR*I_<n3fn}|@dqvSH_Yy<tSc?hWMn4k8*de+YxLN5^iw*>%?kn}ZUj&6Eu#=aB|lFgM@m9vt&pUHiyWAb+-!$kTeOitEjg;z;A2G^cY>TIxvPnPiH(MN(2iy;v~w^|`WGki|IA@dP_0PU(suM(m;1RLq9piQ-4FhwsV!ttvG#L9+a;5htOL3b`kCh5_p=@)3AShw;8-DF=5vdDZpE1884H&At|RsB@q-OqmpW8F@N{YEu)mNMNVQdFxH`XTVO30l_!!-s@E)lzI`!W=<fbScptfUVRRfd$;);|N%Zyt0Wd-x)-fflItFhyDIn|5zbN80(zv^YH%{AP%Yw#J)r_Ch-Qs)&f&D=a?e2&LwfVpO@y7xrb4trRV2=Ts2Nt?$6gu_#rCD%b(AJhIRY-%Yy^y=ST4&AcYPUG!D4JLw&i236;X70itWsJtCH!a|kwBG==N1mP|+)0ih0fNP&@s4Vd%nD}>eNY%E-vYhf0;`KHc;Q~Hixc{|ib!`!jC5&#veh`b%0cw(Wx4*SteOJ3sZ*<h*w{&9{VCP6^&M3^6cb1@PhullDSl!Y#otkk<}B!iGl3m$g(xre|}Dk)Bl;NYQMZ8uOfc|a2Zbyk_QT@)V(JOYE_syn61&)1VTHUpLdkb9$3@)a#Smm35g*1}C<*5`mWkbxTh=GDJ;yJH)ukk^P&u=^*;wu`lU0T{s0Y@6)@8H7Zvta|xosJO_GZ6g)Eh_)1fw&VcHED!M_!uzZi8!3f)y{6LUYz6!X`$9b)PbRYOb#{Y9wRP3doWxP$v+b3Vn$wg_ueL5`=Apa-&Cw%Kx`hyqKXn&&OZYXfu&=JfS&{!z^D)|uwXvR8GP_JjTP$=|KJJ#fIZ#>rC2vIMle_;tZ39GJ2Sqe@d0zkkt!`W}HTm3&*P3s-wsd_c4prn4nu3nn`O5ILbO>th8b#keIdKph@_b(xPDA03HlYKrNuIcavoBN-`Gw-_EZNtdQ=*J_)TwwQf-rc6Xqo>eol$T>D=kba?Ld>+G0qj+roJ#icR5>Xgtmfs!yEUR*ZU<dT#qfSUs^+zxUqtt9kLP!Ws$jiPwVh0wH^W;_RGI?`b#5XjO~O5RGVW#hA6k(DQj)NYR9E$;U{bh-Q>hc4vjlQ4Lf{xlE|cpVSxoBoVb9<^ATmNxHdv7_Uyc7s$20c%@s~Cr?He6kpt@VX5c?YZ^kBPv#bYdoV$w(Wt_pLQ&8c;Zbq}<=k{Ngz41^|b<u_s`aM!vaPET4IQs)e2E8F#nC(dNAH!bGsel@P^!j`5Mm2J(2u0GLbd{&~R5rHek@Y3#lQvakI92IlG4IxEv&kbKW9tACN#xPJwzUHSWz@!K3;{pFfAwNOfC|%09I_lneav*TThqx}hk<z4gP>fg0$j2_<EC9Q+&rXldM_vfILzvB<nBHiBvGN~e*c<0uwEfp0nI{~IQtsn->=MEv5{?=tVR;f?)2f|Lp8@>h#t1ju8nN=FwhcX*^xtcIAbVVQaAgIywYqSnj;73W_j6;Nuh-<5CdWYcp8*DI0J`@l%BKI;hb6Fl6N&h6&xHNXqD;U&eUcICbSQY5YQcQX8Ej$<F63|XHOu@7=6l&DcZpRF*vI&xiQvjg?af+OB})K=#ZAy0f^y0TVVgzo3RWQ>7gbii6yw+#t@s(?roW@%3i!7XKx1W-II?GafVg`E$O<HW39H%-*-zfJi{YaMihr(=CAKz%!!LiTpq5|rxS6)ztrmCul>moA+vRjbsg)l@nPIN3?XZbvGN(W0G7HE4`qjb9eR&7zdxd-ng-C|nUxu%{91fp29rqgc*OTZMNp<b31+Gf;dzuT?0u}H@^1klGhEN_0V3Xwx^MU86&BKEc!I=4Pay)xXze~DKu3pVt#yQt@&FJ57)t!9a}lNg1eg%Y3&P)HW#`A%fn!UlFfYF1&YUL7g1xC*R(SwsRHizem$ZqvT-QY<PE_6mF`OFtfyxV8Yx>GU0<=`R8L#*0lE137)H%2Z<ngeQg?z=U++uYvK|>G(dgK0KclI6VO{rf;@JJObQkCO5yzScSDw+m7>k3vxYadYClsCBZ^+L~3@n$<`k_x1+5~}kykT@ez5yol%7Y85gZqf<cObCB#{2UW|wE{}}^0DnfDw;}LuMvr3b6AHds{S$(z~hbQo6VBJwMW_ym^g?=^pNxbu*X{V$7nY4FF@rv8|nQ00YenSWxBHCVskmv``=tQ`0sHOG|5SAkbL)d%U44KumydQ`5i|_+G}G3&wZs|X|b|;Z+uUU<TKulcaM?@lNrlSZqJ2VIwob2CDBomL2znKH=<P7*3~`C=<)x{pY|b>1)e@KEPV}uBI-7m#tPE&j;qW7`)l-}GVxJtb94*zSR!m75Mv6n3;<aO+Z{*v$ju*H-9CB}ve^|c3L{G?$ReUTS?^3T4l|Ovh~zjJ@kCwWa#F&l?!aP}&XM!$AV|bN&W;MHXURFSUE<ihcHsf-&iyn)*w*0n5N|DGnJy8apQH2%a|QtS_Qwe}hok@0O-iR0oFt2uyL)3?Rjhi8oxBI_?M>s%LJ&9pT>yV6ADq<6Jf3A(k!_i=_fGM#F&XUv2yIQpD--vt`f6TLpOpzYc&TdxK1qa^tPs>DjTVBy{i6jJeb>661N^X>wDhn(zSr7S9StI~@Q6H2UdPC9@^fqozqWcA5bS`@<g=-5%PVc}2Ne&QzXuA)@^q1|c>wm@&_c_cIFBxXDQs>mKW>qL=6SgSi3iHr3fWN4lqSMp=PGahA<|kbNnpHxXM~CeG4L#a_gkXZC;~qvL@FdNVmdw&Q#$k`lmrt@jehL4q<`4#GGv^;n%Iia2&J9W12jXd5c30$&ti2Li0eDI|Byk5|BiW`qT~X<v6+_%zF+hbVR8ZV7Hku;ed8E(ANiB7>M2V?mipGrdY>0_Pgk)m?c6aIX9sleFuds~?f?{RHE|pGvI;NYwETJ|0XTpkJ7nY+nRNX?ub>YI+AJR><eRihTuIpNZz*TYbKc@yF>Lb;kq&MXO+|a+$MYEu(v5K<*lcIMZ+5;SrBfw+!~w&5g#-MC2S5z0#5#Xni*i*HrpY6o*AVvRdK#2mwH;O0&8D_12?_?|X8Iv>9wu_bZBy&CmYB)()%ej#=XE5A^!VYsz9oN3YjdrU#g*68ec?C!Xxzy|ZI-Zu5cqbQ>L$))@Tm2^n1EO^H__#yRK2bn6<Jf<D+(D31hU_B4&abz?PxunOg>bn?We)}XL-Ii#~S0%S}ok<=`ISxqMb+6(*<MBVi*}Pm#P{+ttmq>e3a2YWl3K$qka0pmVMO?P&h04N&TpUj@XF;d}tm?i8+db0F^&hGF7kvhItE?%?086lfHO4W_5=?*|ZZ7Tw0q%2w!=LHnx}6_ag`k2ndNB-&R#fe0Yw8Pg}!e@B^36F@gRk634|Ab^;0x%z;7FSo>BXfUI{2AXrc+6JQe!1PdPJqlKLjYYA+kf>GJaI{@fGt6kn6BHWDxZ+2Nu2l2v-tR%?NUN~jlJ~BSZ*}lQ4FzBPhA{aa4+R^W&aUWK8hdIk@y^Hald!zn-m`_YVG7A+(Zt>&VnLH)yk*@Kg{PIm(8)R)3qKBGXb}60udxvRvA204~Mh6A#gE36($VZQVgrgsyP#6KmLO)y5aRODoYs)tHrGKx69Rahzj3@az=s=q{W0__0M=d}4T-ibKndOW5b_l#N4xf<lskR5(d|%#IY^O7u5L-OB7i-v8Zw=)1qYX0JvSdn)l48=0-rDNsq1$vhTVU@wWQ%c_UEZcQ_%jkoH7`q?-!(=rKjxV2;b_IUGT74T8>0KNs(Y8KRPL}E)&>ss-8yytMkk$nu-?28mawwEi{Ee*4VvtUS&BdO5Yj+cD_~tlUtDq3tyY;jL$JttHw=kOpdMyo>wvsG*BKUD;U%7a!GmSO=9cH9U|D@{ootK<R!+Hldz}QnL4H0h%^$0wIv+qEylo3FRUhAuOOF=4PDU?B)Qd;nF@X+){-hS=(fo=J;LpD7n1sD3h%{Ke&QOq{0~T3F`%cS5GX};6QNV{s8&4o)r6_BpM`t1fO_ZRe*=X4Tj}R^x&fI=~`BK;kJpn3Et(=rT_y{+dkWB*YBT*fiHkYez9%F5s_;Ru$GEW&Ks>q>*l|^F6G*|~}P6oU7MbK;y1)}XwpvBs*b7ydzxk0s^nyB)WT#XY}+nv}IaQ)~xLfd+5HG4;Z<!5)I{z0)UYDJYi<hLrV`r7{7*E@_vSlo%UA?Ire8A~}YEGNb0$h_~d`3mWLgKeaRdOM+rT)&%_VY~za)>UbO9QN#Iq-eIv#AH8Ya(bm>u&Tl_+BzYhO5Tg3wE|x8<lLPk%UT{toT`uuC(E_)_i?w%P6snfwyQyw$$`2;W7(BY&AVcVXOVTT8JMv)uh<~|OuiMoM1-dORQnF=&$)DtZ6-mc74U?2Rc^y5Hk||qs>o>R8>{dcjeiJ9g|9uV?y4xmGu6@FNMYkNVt80s<E!OY;*CmMDgZqFhSQ@K0B7?85E{af@T#7pMsVAFjO4JtwcaC&$Thsa{Z|^v9wOBC(viGoTdAMMgYd*Lg9o`fsL;(#=%B6iTU<kP&x2W3T;|VMN<W*DVtc7>S~+@NX+5+WArwG88vsrw@K4W&(=q)ay?#3~O|;sV&DE2$4O`@+@SM{Bpzh^w_L3n;w3|&&ib?^BebxPZuo71m4Y~mwmHoa@1)M}y<mrGG?8Z2rIiz5FH=^Zk3L2;9vPaprKX#BX(EK<wnlw|mgZa*%>O8aSF3qNT0!GmVgz2ZU`6yM};P0u5X8&WnV!{KM=HFEOm1I`Fn;oU%rtlLW2&P_*!dKjBLE?D#L)|6BgZ_->;n530l{V_CWq(jY_=#f@2&by#engZOO_U=>^OJSzEeq;Am<5zSP2qHM7M~k>Jz3I&tixL>aVHe@_1U5;o{^6W;S|{Opa#FtDM83?LJXT8MJ)j?MB(@xSf?Bn2axB*cx=-7cuAJ*2g7lQps!!lyFN*qg=jQ{ObA@F+EX)wT-(ThFt)3%c|0}(FtB5rB!S1@rx^?qE|{r}1r;Cx4<oGKP-gEtLN~00XIRsL`B^~L9CBqdY`RmL`^igwm_CgFsS5FBI;KB4_VJOn>#J;hEunI~ax5uJu<&lFUTpDL;?Qv+gODt9fYTRjmKCbjx?GDYe=1!lUgFF=DcxMA13>GYJ8a0~0;wk8e};W4X0wAftcecHA+&&!>teH_P)5Qm3mD=Els%_Rh%Sn!!`^;HS*cpHh0za!SS>qI{d!c^vIvjy4%v@m47luF1rj-;|9o-Q_1bu(+A&cg!|2D--hM&Kp{bKtqohJ#QxM8X#!!clLHAGb_88#@e5->y$>Xl=BPTZqwO4npoKB#=jpH}OUO3((T>Bfk+s?+WO+4M)KgrD!s_+Eg1Twy<4FFSW74fvZdA~jS4|XC^fwRAvG^<?h|3GVN`ku=5>hyvb|4fGfil$d&i`c+_L}m&>wr>+Do7#!{n==pnEDOYv50YwlxOv~gR!?7Kbns_6+FTtaIxVo8c+I1;`3trr!b+)gF`UE-_W`(2VFcyJD8T-<{w^>v?nxrbDRPk@;c)W;3alp!w=ycIvuJ>}e|%G-MM7iEZiDHA3%G4fbTX%ogf=!jq>pnGT9m_59$HyC!1b*+dW<OZkj#?UR@pruK#(L8e;XDvP8dPch<c~4^c&G-ZOOBUHT_3G`a(JUg2nugrOkB?CLk*VV`i+2r{PArP(eNmyh{R?lm=qL4_4zS^KL}VqU0hM&5x?T4d`np+CBkI-&@`71~~Vkdz?4k<Z5gp((G@zw>5_8y8ykG_aPxmugIQYOxKEUuLGVzY+k8aSdo0LbEuq`juIm3DkO&y*rD9%pjrILu2&T|bk6Uv9nK1yh-*my?$6^{#5&4sMI(z(IbXD1V7tFMG@pC(0Cpc~Dl^<=4XRpEkK}`(?JeVy6$+#Il8Ck{#Ku$X7#BX2OSGZEctIi@7-gM~d+nKAkeBlDcMG5EoeeKjB9kaDL0Nblq$Id7$d>7IVG;!|8ej9)YLH%rBu6yW%SbS{RE&@@DA^yr-n1hjdnt)8YF*X*JOT*BY7zmlXy-Q)Y99rT2Q4~+ob#S>q(FzSHO-Mx8(&_mqFtk8CIvK7E5d7zWtRy(*#CBclv?c<bg$0)A7^%ai<&c$X;3`LrGLA@k%geUb_IADQhew4Tcmd0&j;2^-)5jSJ!MV*pJGnF!n3xrs@;Uk0xon|vTEEvd@Q>h+qAKb>6)N2vWV5f%F3ZL-CXl$u{;S&6`FR`PE_tyGAFGnAWmBKGqS%_aTx_U$M&3h!yp8k4S5$|S+0K1P(^{lS}|SP24Bx`biiDjJG+r3&LWsuXEqt?^{3k!3xPOFYSEh`*rm>wzZ@|v87j?awE5!gb`DO2QvU#=$%RWm+XChfOP6FUO{9!dUQ&pGeEiM6WJ2-95Zvc-=UG;2#irCl%baTraPzQ-q8^Y>J87!1L@yQ=@d_A1^3V4~=PrSZ0u)qGyg~@vq8K_7bAX<qvXQ#DhfFK__ALx&mPz10#vIChD|OW{WI_(`qvBZ>N&T)J%7%J)!=g6wS;IenW}J-_X~7b-0eIoUH9yYjz9OgWQo$yEu?kDIl}O!qYpu}1po0#ZO;uZgYWx049)~+U$~Xv1(PO;zjLsd=JX><*rlQU*YgOSC+{K8{dH~WF1)wG8*@r1LFcw3xv3bO=@mbiBIwFqxa3x-{d&dw<(KXC$TroFqKYoo#w<xNEOE#iuXrj2)gGK*LU->%{hGno|_zDE$laNI(sC)|{h76bv0(X)bc1XOT6y3qMzWm7kZz{Lw8?=<AlXD;8n8#s3A9y_0TA65IW?n9xF;e%53~9xc{1lyp@igpc?sz}}P<Q%&qoC`@TV>7|(K>b&iv-RQjKMlfu;1k$?u}yJSX>Hv$@QRsP!|MihB*&k*P|bNqLE^L8i-=#PnmvJTY{*dOX9p5l$qgWNVoPn6iDM3HbNQ15B==K1ik3X7rJX74eE4X1Ur8fu7qRPA$f`@*prqyfNG(OFNWyYfu-T>xXdhFa3toYwUvGMt0FoyXV!iQ@S~PYF|pCe2DKt;b~YsFMeqEH`6kje*mQESNQ~(;;*~`}!e=m4>y0W-EQT+l<J8>#$JA0l<=sxhGbx|`9S3<Q9?TXc_0oYasyP}?rOIuL?cye#7r$AScc&f|6LUj|V>ip;S*t<y@guB*7YStDkpCds0RdxoX>3oq2y0uyT|-XfzU?l<jitnOLHD@9rq&ExAo;Ht>JoG6@??cfQw*z-I>pMUolen}X5NlXjYvuB-H|FMN?j6*<=Wc@oi7vQQq`73>oo*|&~vnJb<K?COW8z|n0k@i5v=6z^p-^hd}rt$=~L^|_a|#e1fVBzh)N+)TOC&Ip3c-7xlA3IH!7*w(DKHXhwSG#(BE<qhqaf2VhLL9>qS*97iMcURh)cfACpc~&W5WeO%;HPonmV!G9!CmUWMy8LD2ASYxx0@wH&6i^Yj2jA0r6Y8K+=f=cfrF(71KF328;=7T4JBhN1wJH+=6q8}ZprunP^;zeqr&wIJF-zO@@|Q8`|n4?_ZMgm*_x7m3iFEe4WdZ7K(<SQW_6V`cEcG`?fiXfBLgo@x*KS6G@<oJSfM-4M_iA>1?8+<6KJ@DOtvlod<pSxU%?^9QM}WT=3Zo2wPxed0?8kdr_c52szrihB}Rn&LbM?TSyY{#dQpw2VTyl~(>_Mk}z$et!Q7s;m+y!JO|xc$I^T@8L34&h!1b?W|Tpx_&<X`zAr#_3ut34O}FS*E%C6n8Tms+}<9M+P%_^<K%C7>!fK;YkXb;8>$pS`>m5it%rl_r-R5hTwvnxC=x?4HxBx`3EmU9n?v8^{gv4<uPGXfvo;2b)U~mPDF#t5Cm)}{wj$#v5{w->)?M{8d%MDWP)IO0ykF+^0=C4F&@ysIL^k>Kvb2t(O-P)KsDo+1$QQjYX>emR7(*-Gz*>7Y&Un*kh$Ie6p)hAzrnSea)jCxZwt}?4TN>*cslpO)7esIQm*|3Iw*dJYUrJ{7IuDsze=~D8v1L%BoFZ6OATPsSGe&id@K$JK`{@)%k&9<~iL|=PRz!z@5l(u+@lF<TbzVe4Afr`}qP&tyLbr=Pov0&LW(keOrL_hs%0YitGC;PL!mo*XzZVmef<h!Vw(m617IFdVrQ^p^;U=sCSBKpYBpA7+(=OTLarxMJ6~50<Hk#oQYC|L#JU7`EQX!TsfN8&$8m2%o(MKd*&%Js>uh}k$RLxx~2g@^h74$g_74wq{V3-CtDvXZR<wY=qjUbmKU9bC@K$}3phiFMZ?c#yOh61i296&%ySY-?9Mo1>qr!DH+M)h2`QF&QRLrM!5Wk)j+9dwY>9!_M%3=nEw`B!CqHs)o1eSU~8+;TrglC^8g3zax}9Q)QYmpNvyf{rG(gohH~0eAbw!m*yjkmM@v%>S>HT?9b+gtuD9YlT=)$0M4)LROyWil&CTU8b6raxqmBf)f$HvEb&p-tu5G_H&-CHO4Iqp2bcG%3sc|$4VXA8#wK!#@hZ4S`YGu;-^;5qTu9k=(BcwXvzY#;Y$9#>A~Sfvjk0!UvUFH>gQAk3&DG?wVD!R@2&AhPQY0`!Yz~;8DD@tl1DxFaa>xeE<94B*>qcqd;wy0P)`DB<c(8`$_!SWq^e=HgDZUu&0u(@&!t4Ri#Oy!w`en+T3RX$QzmW(6uhm7@Q#6IM~C7oGFo0U@O-W~V7M8GZd4&9Qo077VUe(H%tp|kBvJ%aE93(2c>Q7jVUB!?LMiX`8<NPz3@#&H`arcP8_hahB2&rG4qujSfX2Lfo=wk0ewj@yN9k>YJu2Bz@kT5#OnirsC{1{W_aI>S#7%v8Vfy6(ln5BHPoV(iY^4kbFX&n{Ro;K@Jy>y&9+Wwb-nIK&GgU(45s(9jwdunl$*NCf*W$n~=l<pJ@7M@Bc+KeIwj`K#8tc=bSu+C16R!7d2>=+oD0(@1rSv%n3E-0M7}%?Gk;@$ChdOo4WYBRHgBSA;oxX4kGH6Un2fzqSYTd;co4hj-wY|M~uJ95d)~rkTOT=ST1#-A4!B=(dg~Z|%;M+xNO2%_^6Ys6`)N9DMG^$wyRfCTzLPS;2M*rqeoVAA4)}&CbtfyexG6Ob?ShRsCMh#}?P@{0o<y+{Ad4fMjBR-}E8TkoLObakSx1|O!fIG<K{{BvtHNg=|;jBxjU7p);4qakq9LfhN>7()o5!fI6FM^{P(a4J`g1)1|zxJ23=aW3dRuT4u1v|Z6!@ki7QN{cZi2K?)NekF@JhY*zIfrdDdRnI>&$a+H7$1_pc&-+x+-g~OWHK2_4ytPg(l1UdF4&*=7zaz%n6(f<xcGVMfJo@XNfm~#^YLJ8u0Jf2vfIud1fv|#w03`D$qw$`O;zW}^5HcE>huf}Kmu{n3vJc*E7V|1VvBGQ-4ahExL4lk#`USggx<S$48>#Q=I4cKi66BWtY%HUuoQhoF4lKl+46ahO5YJ`YTB-}6np&S%a<vLCE&c*(}P^6Ke<se^{gn^s<CQF|KE>7r*e^li+KMjMLX$8MALh}@W3dte|`lK>4A}j&0&)E>Z;EPsuHk`1Ys+>^@vYXf>3(unYkL&r!&wA+jS~>dS)|cWULmT9cLJNI+^tu)sFnb_b>|vUR=ta@#G-h*9~M(R=KAKQg|8|Rd@99Wau%a56m8V9^`F~Atsv>1B#;sVEj&DT83}_soU9Aajgxi8ddu6Hq&b0bhK=kD&^Zki9ao?`abL#O3$mf%7Nq%8kb;S`x7pf6GhBU1OAOZ0$U^@NONYaCJ9?lo||u}5e7d~7G%P|doQPSTt<=eNIqZ4VR|)P>>@TTb@rq*6Xm?)7@ZzrN6D~JVfrnl2AD~dVM$&i@YQIpqZ|0dTv2#3eh|@;v%E+GYDP8I?Q)y`uQxuoK(HwUh&-M&BgVuIM@$dRnQapytPC;Yg`Irbwdl%OD$+b=ySVW=gf+!acO`&T;Xd90%+Q)g(Bowk2@4h6tr!)8NwFuZzgD<aLm6(`h$gzx9>8PQR3ZGH?r_s+CdLpPC%C6@_;<_{v}YyBTvir1nuG)eG=}48GgatDF<rJ7_t)vRP?jO__hdAC=0xm%$|!~lyP||*LIP9O2cjK_-iSYYw^nR{{8IiA5O>!BKC3sOAt}NjP~7}cRb;9W->~z80_&+v(g#O)<yHiM#jmjinm>MDgAQC>h=x+W|J~go-|^bWKK`MzWtkL5&uth~o#ZSCC7;Jqn81Of0GFwrzA_0AKRkuIKk`2^AXXWE2h!h6SnYAAoWjpQX%`&l7Ht{}&Bl08zh~%CKzGLzk2gPqIcuDJ%dV7&CfayvTIc8R84H#vNwu1KDTQ=G(YQx{A68@&Gc@3982;sJWa1H4%kuGD8$kQ;TYwmpot`OkGYaN;tvd6TTs-@dw3QvHkN$-*!G~TX((Dq6whX;72`QpCm|h8D2r6JeqSyOo;I2yD$b$5tAqZJ=Fmb#Jd*6(3U@U_f4JBt$7VyDcj|&2-egWC-O*ifeVG>H%G<AXs{qhHOabm}oX<ha2pyZeuFS-Ldaxtx*Yp-BwEYIg#-S5QCq0ck2YjT#;t?a{sE7t(2FGPN=cS@?@!OHY^By$Jq4`dHGuLRrz+xJJH4CKu&FG-{H6tv<gG^m|rI6jwVXoxQK-&!tqemHjP4Gv(1db>aaz6AIE^Xqc}+I7x?R45xl-O|tYjrd4N!AUP0=94l}$FYY2pN2c%KWJH{W1jwm#hD+aPKlQ>a;Y{dOc=q7VzC(R<pm(Jb?wDIyOI7i>D7ryQX&#q``5KlzR8MB?>xq7ucEm&FV_UP%n*x%rl=}}&VM^3O2F0<0P5nm5wsho_6-JC({8KSZgWHG8f@mma*98W&b|N$<lU<L(6%7mgcA?Sc!uy33@RwjsKuFNM=}oe>J2h0!Y7H4zS1aP|E81N{1iX8<48+G=o)Q^Dpt*gO`JHj(nLjPEbiQ}w7-MXE+Y~sLCff%w!=C2O&h;R8WodjErG^TBr5a25cF!0P(FomMJa>=Yeo0UW+U`_%qdVS2UD`gB+L3keA84DDQb3cM2Yrkg!{QSKAV@?Z%&lrZ=r2_K+$xI#39t?ybaP2o3|Ygu<^kz;&(?8mE=M_T|b4y$h!aCBLXElEBiemVwyxoL@WS>(;0DYDR4$qaN=zvnzX>{wTvPB@h!bItg$wZbhsOgN{xH@8`)VDy61i+=O4u2MG-U@ZtCF1s68Xi6_uq;N-6;j!OsFz8#ryCI+%npJgJXY;Ef^(&@`C}Tz}?L{P@X1kFWT*uVa)NHWlrSkYtE~F}1u(c=_!+;PKtI=f?;r=WULfJh;H@;3Ew=f+}a>0VgS727@J%f(c2wODr|e2=FVxosiJ(mDGGO#R+I-lE9lxGX#sTCo)=7&WIFNUy+2AgXniEUC8@me&?xQcR&gDom%GieRggX2Ki3$A;=3iPPc?&55x1G%lO>uz&o|UU^+F0Vt<(v!LFOM70}!uS4L`NDf9i$i-8XnYE+nvS9i3#zz1k^K_f>FFg(e<g0hd1vRe#LNz_{L#N*z;OF<8X(?~QfA~{)5^dQo-=vFyiX;IS`H0Ya9{ZWAgdss&hz%0T$v6&23ZE+~zrNRi_?GRdz3p^N;S*)}zicUbD^Gn`Qk_V+EEbqw;(q8S?MAeY9Gh^#bR&^$dv~p;GnhuvzJXvaHX?xe4Ts*0en@Y#W%_Alf!bUS1J?AfaJL)InR(eja0f#3_oFLh}UGr_?CpT<_6u;yGgPR#g#}E1d0KGl@wHDGieJMf4iJT0pj{sKu|NTnxe>d@fJtY%_&XfrOY*~NmOXw^j_}|bpGhG-eSm&E6jNV^HQQe-mh(QdIvVt?RJefm@wa9gMY6IqC2n$fr!T%5PDVZjLA-DR%Ae$nTGZQSoqB9KNwT*&{KFxVy3{zKJ9)=KL1YyGBy4g@4Rpd^qG>p(UHD7TZUA~5ro~fh?2a0jVa0$vf7F<C~{xQhg&6?uk1e8D!ml7}|lM!GlZp4q$o~HRSxnRos49fiNF*Wht18Deoek<vBoYj!C@R`t1`ebte&l({=i0fi{P@zml#|Iz^8X%C``SL-0$7C~#O~Ti@-;2+&&I7!2ff#8)!Nqq}v+lCl>_P-ls7ToX!R+X_)4iUT;5XW++$=1ptF&$wpf(f5O>roPjF8~woBwQgVCIux_b1x+No?CtC}G+eQDPP<_jbuJ0isF3kI-6}#U|FvDJsqBpw-)&idhyVn06g$)MLo3iTq5-?#%15wWTJ%+y*Z{xrRt=`-#7*NVsxg$??Xs8Rd~rq5B_H;9ZO$7=|%?a6t{p7~6|a7QC;n%3HQTTxEW-7AFEJ;I@;G%7k7eT!gaMD&E&3{&=YrR5qC|LoMC145++2#o&nw)3eQp^1KNs*Ese55=r68{?8t0gUqu15-7R%1LlinqSH(%)w9AGoIOUztP3v_Bl}1^^dTRjZIp+!Nnup1mku*xx(^dn;&ogKAVpsUI$y*ciG52;O9ND5qJfNLYHbWv2o*ku*_a6Bfr-dLX#rMBx7>p)dCUwq)67Hz+^(fp5U*xMCVt;s(dQvo!kvn*KF<vu2AAPHCWT}oF+)@F1htuN#x4TGJOXv-HmUo72X22x_GI3cwz?Z>t?88L*g70`X5_3a7O|72&=m_c&*^UoK(K*5OnVAtWzG+lNfd>xB;55!S$~kgvJ?9egYK0xgw*{+qDvD*ye!1{k~C!gCrx^k%mLR#^YbB^L?$H_w>gy7;ysLe^|JWC1agk?MBQau@>_iBugveK0!UtdFEizdDkb7mGWa(aY83gr&rUq!++@f1K-;?q1!^}C(=>HxiAZQ~W-Rddz9$-(1SZu%I^W#l=k>C0rl{<jzTm3Xn!PC8Y5E%igFCQgQ!Ler=IEcmjcJlE;b92jR#)NbOj}I7UGL<h_=E*atO*j(OS*|0y_330z_u4nWy0A(UXbE0!~D3?;P;ayyH6Ry6-~KWL<C`o(B0@2w4*LQ+XBXgW+2EZywDf8;oNlSHC!#H!MN_*i*VGW%$8ClmF0V=#I++z!RG!c5O9}wuv+6mSGGdthg5~dV@Cw_A025SK`{9nFYD$`nVno3a{6_yBXDoO9cGm`@+4YY#Fj1f!4Sy8dvL53Bq7ufu<YC=!7t*J@SLHh=&<$3dxgjEKvy!YXMkgI(=;Laamr#ZSS~?0vS}3?Eo>dGl)p!%O?Y7vIrCl8Aa85A<oe#@Q7Z~H$C8SeF9yWdaDUc??kN<I0U}C83w<Ess>-!(*tbVs_N$<cflMY^#b@J0t3vYLgvi9;ZL5EKJsOW~pvoq3Q_{h<J^-r82-p`7vlWkANd@-rO3qfao!VwZCFEA(pe$UGVuczLv)Y;wKgey`24v8IO-R7kbGG%9r`H5h`zY0AT9nu!uYFQNvS!GK3h+^VT{oFjTX7GC7a-r+j)+XZr&e9_Fj)NjxeKXkccM0PL<8{LdamK$_>a1vJnw9fNJ~pb-zz~oOqM|3#z=1h1PT4)0ED%4^Nkpe*G2w0R61vMGubL%I#Sr+WUs)fugb6k(_v}~0Wvqn^Z_5zo9Mu_G8=TF*4RxJX1BETa7}}$qRX>A1CG08X@X*zwxIfUFq+k<(iD08Y3+VoRyL@VCD^u?L=*DNN>#=sys^GI9mO^I9kCKwJfh&~J7Lrtf{oaxJX=SQC%v3TrpFkgQIfj6SP(+&-xwC>%T`u`-;rpP2H^#*Aq4)mws+RK1i2Wd;#0wcKN>dD&woT?fK8l&WwJNRtJpv<sB^NWJOCn*Fac09xEZk**ujMpg+RQ;W517daZO`7*zW^huo+Zq?`z)+X+xn9KuQmxuJSPRvBuO6Y0ElLEY6IfxWy#gmt$Pz=ESGCA4M|`Wtwn(yCTAFfCJFbuIng=*}sG~L{bT$O`qkjY#<q?fKNO|A&M=1kYi>=7`l-$JG1V5-VMGk9(BdNn<o|^lV>o$Q=AkFQvm2ae<{i<$)Dyosup13mc*x>zJall3_>SDWu_DXf4(q5nl6yj`v(!<?1k)4w3u+F1p#*!`RA9}pcPuIB~m!+7ypWj&k1uuM}wu#hZimA1MecI<y4`w=_y6!iipJ~SwtQQ)*9LIM-0xkd5k|}yF<K^W_yAY6;-3MkKNovwMGvAb1dE(++r~FcL0rrTM@8p)pXY8QHP@BRK(BLXZ!Z?0Ggy}CvRXXG?!1uQs}$djpNrmPU@iL^oj(U|6YR>>dG5X-rfgruzG`2_n`U~y?_TV9y@uG#Ta(S>Wev->f|c0+5R8*Bhk)C7CEz*Y2GG}fQ8#1wV`8?`El&dU$Z5wfGgm0xP}Q@Uzy8qyY@jD6Aka_P&I!8Z=PkifLh8}7dpU#{HQuwAzEdHu_PI#&J3yrqUs5AQTNY?BHm6v`8;X9Pts><G8HhX7gmVMh^kEHGE^$fN*>q~5x^fh95pZT^)+mM5R;xq!^Dl4&=+P3vq@N5fu|@MQaOWnUA8EmpolTk`r==)CD5Upypg<$#mCCMa@KQ!_od|5$M(x}+7ceN7j5W#Y4+7HKf4DLdzA6(IAszUfVs*LhR7wl7Y7#r9O^yMhG$m6{ZWSex2v-WbP8oJDRQSm2^jnkzT|<y`)yN^i2vy${}{#fandwpUKsr`4}+7fqjp7y5exr=7Z&bm<7+*mUTdz8-`T~ztl!?C!1>K|?nnkrR%d4NZ!rDqs&;&riw=fN)YF1UjhcmfxQ<as`I;aLofPt_h{TO}y5aM)-WAZe^;7=~ui<g*dl*F+qC6iNxfTd(k^-7ueqA_7+6BCK0FNM<Nr<RIcP`a4Cc<*E2H=Auy00`Snse?xQQ^$A7WB#8(+m(sUf;_Dn+C&S!ONW3{!1VN$h}H0h>E|z*}3ZTKFm$6eT5<b9JDj}6Z9)1xe0M5Ll-E_bBv<=+y>dX1zL(?U4vx2K(cf<5w__#@OxCe0&jOvqsfq5H1tfmV;k~tkG<LqjHiSXia|}JEMwAag2}a{Jr#wXMQVn^=2zoXAXN+FwvwDyQD>cmHxTrJ06G)O&mH<u#_Tn$BpYVWnf9Q4+9Wv#{<dlW8gu4M50!IVIaX?f;tCT}gUN!~L>O@}>oJv7OgMKJwVB&g_FfmGr?0V@L5MjsXG}tHZI%DX7tqCheBh>JCg_rUgzz##1ow$g7OpF!I(Y<a3cWVDa=V(rcX8q^Gi*VrrB>K-N|0-~Yyi-*83%8MRE!Xg07V=ja50PDl<pVb?7A+geH-DDKSFI0j-Wq`f*b)3g-s#}YzqydyJYGPKpeUV%oMoBH6h;tl1sOookqrk{6BfdI_d}%+eHE`M8T{j%A~=>Bb;rZ^QlO3GoY<MRnwXH1b{$#n|;@g)$PKF9uW24XQjH#9ri0lHt{jnkd0RdXHEHScsoS&y+cqLXILb}*8l10ysoXr?B92gcw%e?r0*!*o3FpAeQYhL#?^EkhWMci7LYUuiIBB11t@GLm2Zu(ZJQikD@YP`mOQY`!!Q6iz`Eico@-ecSuojr`1x9veeiasKNuCtZD!wUv(?P^ns&<!_DIc!?jvaaNkHSMXg;OS(@uZA2T`8OR&4qnD;z)U<`TnCW>z;B-l(o0pnJ}39rNcd23}6jtm3_jmJa=5VWWM>MKzhU-iK~%n|OluQzq%hDj<q83R=)-jj1n}N$rOneF1NGc|Atd;fg04u3>CAGGWVTVM8v2f2*?LrmVx>CjBvvT{Joi8{qGyBoQ$Pj6IPr?j#zuu33%O0C)ZYtz(9r_!JCh5&>91Fu(`DIeN70g^?RZsCT^wT{k@RZmKD;&9;93JufT^vHO8G4{^GQsGh+|#+6ykzmaW>(r<cMm9mRZ(;94l8%?m;2NtrvhRv{bB%7SG&l4ag(%`2>m9TA4ZD!XU3?SFgsDY7nl++}pOe~#h{}r=WA5$^MNShdYKBgPf1rKFSBRm#+G(}CbT3XhS$P;P&XIw~%UP!KK_g@PkHP=zA%;@j?*vc}mb3|bQ#qzy4ucc()ZETZ5iH@s09289Zo3tKLDxzfPv)XxE!3}>t|4-!?FaULz+`F(sH3v{g041pz#HdQ+_CbVO=TcR&7Yc$N0_F5A9`f~zr)oak6~Z|r1XkMo$vRYF700h`g30$}k|QCqk`7dgRAsox9dj`sF6E9=BF8Aas$5TE+S<m`(pK~H6rLp8;c{2>M%^^5)x&}qn=6f}i&CkaM)SJffaAMeYKc0RnnB_p_gq+_jB_a$56V>2i<!{r?5;`3%my{JX;A*dd@OBb;Ifyi9`-;V2o)S5{yj(}w97=$dXm{f=19tFX*u_R$XZ8x*YF3DfejJsgAYpQ_!;Qxc31pGM*PTVotdciJIk)Xg@qFX;PPG(h1g<&(^=Yj#ThcPyVhW|P+-Lvi19Q(jW-ePQ%0~fr4jWGEV{@x0fIlGbAY5IiqMLFFtn-9=YS42Ng5Q^Kt?7kfMzP-7=zdZT#;`<D@g@JqeY#a0Ql;`rBL|UxLr9g3oPwPgu@hxgil0)TbEov#to}Jjv+_%3$}|`-M_%w&_ARs1rP13Ma^#J!gK6T_7`nXzT_vx5d>74=soBPS^^3JuJBg6P%&?}l=V6>VDVB2RYRjO_gf?o`how^rF4U?7=Bj~ogxFo2uzu8$Oe99(W{F9q8mwt0cirje#Ojyxk~|bN$6c<ye`$@;veD^x16qe6$!4S$^_}JKzdn^<#V}#kxpN#IPdrv<{VOSJivNsfMZQsLR`^5vi5+|s8s@ONqjJDLo123et<ZcE(k{ERgxPuUP?~~65wm`k|!XaQJ6>5#&VEXj1b94sBO#cqF9w7Q?Sx)1^4TFeb05!B@*b-`rvZtC6{xXB)X0|m5Brl%!=kR*c7%D*8%@2SCb?+;0#4sN@fD&W~aCD@r#tR&mQ4pHfh{<k&lfXuhItBvGoDM40BsR-L~ngX0R_9#qV6XEigXR&Kg+596wuw2z9sWtnVpu0e+PrMam9P#0>G79;;FzcJt~`q0{5KcjRwwi&;uoRfm7GY*4NV6qW(FQzVmjjR$~4S<z6RxDYQOquSkab?K<TpR|m>{c<#ICkbLKtbfBBs-{9aiV&=%YBWL(3plQWpWMscr;h)&=4U&42-(mKM<K*<TyrY2mG>c8%n(S1RuHpCD}}fTz6b_I1(7ks(tT#ZI2MWF!pxX|)#hU@f<&j{-pNa3smE(pE&tTU`N4Xys;Pm)V^a_y#&G1#I6BM!1Au+7xMKHG5+rW0hD?$GnTS#}F+CJ=2mY6)3dJZNpqh<~MrG26v^<j;H!1?=<dgqgkIJ|YN4a>5Imm)X!_WqR+TKajdE}^0X@vE(Bt;#BnnzR;>e=QRwG$wMHHL-pQHr>hNEGw01oVrsAtw@tXv&fk4rY`Sy$^GO!r5FW=6#|PiSWD$#Cg4&Ac}^tmeEkT41i8Df<>f+xr$`wZ*?vx;9F>&Kw8KM-(R|9#4kk<?7s)_tW;>|J=P7^bcykEn!KeCiH780$lxrbly6Rjbv+Rr;|k!*Gu^peO2+JF7Q`dWJ+uDYisQxbmPg1^kj}LWEc4+hm+7NJoB-h|`lnd_iE%lG;;}Cypuk{+%dHfF93DN`&6t>y&MXA!@oDa6T1NU_H(0+B0{1z#53Xbq32gxhxr3$J^6429B35c?WSh**Z4O^E95x!fsgWhMYqA~)Uub6_y#bL!3sz*mwY<=dxImw<P$?>($p6qqPWU(5FNx~&x0K&cX5`dP3gOq?(C+VX0wpODRSZ_5t;%M4i4;Wymr5A!&tfO?XPFSH@&N7{alojZB#0j$l~#otwRzmV(P!fqA)q&2ni5pCLt2}FL8<dPIh8L2IA;x_%$a1H1Hp@!N{)q{Q+ZjO`fl17Z@A&L;PGohqaS||D_2xFO#ZGYL&|AfDR~&A-*l*VMvCvI*nx#Zmvs%>l*q&ZImU@`W_5rr6f`P{bWm4D@o1%i3@43WgM`yltBREPB`ozvrQKtxEjOx31&w~53NRFB7L`*1LPI^v;?8)$Bq?1MiLn%Fb{&W}rhOGi3)*-*v1bn5k64AI%erQ)0*9lWW03#klX>phap85$F1^Io8a~Vo09tOJGv#J<A_}`4k_(j~*n6ffp?XVVfr_V+?i8mMN@}7WF&}7Z6;W+DpbS1YG7;%UuzU;&pn1I)kseCQel`{9<Nr}S+KnmPOxd}JM5~5PFV?Y=+tSEA$V>00WQU|!OEhm(O~u45CGfr^p+wZ)4Koq+Qwh>~Rs8zvf6|t9-0hewe}bB8tD9vX3qeSm8ygf<A5<fz#?VMW5_$=M_A+|Cs2fyb!#!R7$H*M4D{LngIJ=z}LC&AYoX(^hOb*;^fqN#Uh;wZsLgrvqaR7GLk;ouhb^o9rLg0p;ZNdi8pc7+@I?Kev1$`o6`Ltw%@_j29rRL1|MwGUX6{6lj2<JNH{-Ryx)&Z~h<?SJ|eT9D}<do?==&OOX3x=Qk5At6twu$?y?W>0Izg)UN+(x)llES0*tH0dqo2m12U=gN#<av(aI|GD1WS_)g(JOYcpp>NY>oG}utQkhxI7$lq#t>^6S1rIejim0q)m<kmUyno1*7TM@`A=d4v`tPXb6aY0(Z!h8DK-B77XI4FyT9St-91rWAKK=@F)WzlRHldbB|WP&p!K{lxdwO`h&%LPdwBq;W?G8|QuP4i8aYvEjO^VEet#rX@QwmU*Q>}LUFu86UrS#v2~`xK!Ty-Gm9#{$!!DAZ*lvSsT@X(H8M!hK?oYOm{u@)^vgYD=$mjgdE<*Nz_@L7+y5a}*k7qk)O(BWdg`06Q{z{ACfz(d*GvHP=*EP~^f0_=(-$9X(CQ@c)Dzi=k!xJ-<?VwCo-A-N{W}gG6i}*C~xr3)ECItJIxkZdQSeIcR!{3ZQ6z_A^eYjm9>tadg+wS)fOVK|G&Fg|yI3GU=_I8AzCI!3h!kQ4V)X&@Za9glo%Xtgs`JE%ZbqL->!XBD>x_I={gcZ3S+sK$D<X|*jIgOw|TN5NO6-agF`FbIM2&SojOCWONhe3&SYNkT~T0vK+R!SDUtK{}WY8h-WC-1|KL2>Z6Iily?A@LvnZEVnn{hU@wC=okr!485t2uo<joAeboDhpVE<|`RNc^?<RJj2}Gt4XaO%EuQ(DOrm(PMgX48gr-pT3G9tFX@7^m~aIYV0TYQPUp4vaXH2}9_{=fC7NG8(M*$maW$U*aCrTJgrjpxJb7LG8HDZ~(RQ9B!ANye1|kF8+(4%rdjUx*<PatUtpehmVfKmbC3IL@uEYK2p@mUUuC@Sp)Q4{P6TtJBNq3|kKm}e?VC}*lO=MUas>0AT*bTp5{z^#FKc*?4^rmwq*uV?#R|<z?C{+?%G)+QTudyImGO0Ht0HQ%shq`PeIKngUTy{8*C;W3}HZ>VMdD?p(?dN#XypK3vTuwZpI(w?UC1Wn@Sx7JwId@EpxO*t-hoVYOR;zCJxaQC2PHhkq*8Kj=xwzVCh^VNR!tbeus#tNPe~ff?;pbdG!Th92;>@=P*DVq2Xiu*|H8@I4yeflWZ7```Vdfy|r87*}zaBS@CT_8g*t?)_jA(2|^L54_(_eonn!QB>mh)%?0TMW?xdot!om9yipJM5lbeJzSw^w<9yqXdgJ1*dZzavdZ4^XUqWr}MByB=Jiod)MSh)HKY&ACJ2H#Iu)++B#DLtYgdX?yp9Zx7G`*EJsoI_maIjP)1Zk#JTO^3=v{QdN1{-Y<6cEycw@oVEFMd*+H^_a-{Er@*I{fq}Vp=)k6sw7IjJ3{BnB*^TWb)Ne)o8=2{^3`bF3DXP8o*;WAR-3~qwqiQ&wcy~{S4EN~5AzwyVt}o-byYfMnVK|{atA~dSQmc2?qSZrv+v0TRtE`3=L9KnU@re~N<yZXr0X}9n_`d*Vre_h)l^t^Nr&K5Vye?6wh~lHXMSkpa7@hz(L`jv}=KEUVFTo2Be<q9oqVjp8Q)uLGuF=rgR*&$y_z*YeBw99h&Yq7Md(&o0^&TSvx_t7dzdA%amNQt8q6Sd#xAs6by3Ql?bbw=Pl=|@!d3?gqDBKO7a*_`umIA|^Vs_=uz1GUuX%MZDL4b7f2#4)zFzOn^#x@;l(e?ag;AgnEm8|)UVg6)g1Bo(Sa6g;E`ObCPt&9>58v{#?C}~t2TusCs03<Ps`*FB+To-aat8#q0qo+f;VjB%T1Qwh?>#^Sp-$k<ofa;SM5j1h4L6Pt~%-t;*3OLciBaKiGodYNc*7?gejO><xc9E&U`+{rz#bwDS>x9+yJ}1kEj;#hoEdO2h-}Ve%H0>p8#s>H9a3MoAj&0qo>$zJF6r_n^#Wn2FQ@8Ft5jkYltutce8IZQhEU`9ixYTkDUqSb(T#vKXbKJ^n=Y_3kt1{CQ+QjfgaJQAN9@{XtN4jXKj!ifF(^Fb|W$y=@sEy3xb+p|<pnHpiyrg7n_Yu3F*_*|J+0FlHysN>|?b*AgS>N^yxPT1OjLuT5qo&63`U#OpHInUE-l26@=%9p++<7!+aDc&Y<f6Uzt#*rR(?#VdHEXk2Mp0|=hC}FZaxF~}BW&z@Kks1BX?Cb{tHU)=9s&z&w%-fFd=5opzQZ*vY&Y%J+3zXi+5ZFbeIdRI?zUtFiyAck+mArJ1P~9}pouZ_Y8fhr)q;aG+P^D02AI8w<}M3jyeu@msw{*4uAF)r2aUiG(=&Fa*`grk7iO<TG;<PGuPV>2c92negG83iOujF-6d=YUH|e!#74E34eKc2I{`PVBfu3c}T+;<emV9y5HMnV)5QaJ0>P%WnHzJ;0ep(2-{cmOkZvefeoy7LKzP<Qx@E8lM(zt5I*wA-Z0%cb;5AC<cm8OV0CRS==-En4=6p8^Dy!u-*q-eI3)*4BZ|E<unD7;%hEJ@;c;fD)TO3N`Rig#6yckD*tkC0HA%rqQA8*1^~LTn=%HY*45Yi8g_L+F^uM74rs7>Ozgco`7d=6Ek6a6*baB281lBr!;?W~SGXL`q=8&8a@I8rodJV}lS%EqUxjCc`N`kT)+Yt@4U`F9=4yk<LB;WR%G}DMNaBwQKZ9k5v+^RRZ~vFA29Q6N~VAC8Q51nGpk$WQ(g;-_RBiU7zCn4~u*ndznYGgc{sFP4`&kA}bZKlsxx)cU@fes2JHP$LgfTgm8ozo8cMiSk72ps)3RqWkx6*hn0Flr?19J;=*4;uRxQK?*+&CY*~e;@Q(yW8=TZ)9rmJxN%uNgBUr=c+eBZ&MpyjS;GZGh9^jh&0L_@mnP(c-kBqv^H6I!e$&_?@;T)&?kS;5CSVzc^Py9MSU&94Ebe#^g@<~x|g5WHFD(qi(FMY3I>a0l?!F*T3aPpj_z@FB>o-jD}1Z;#jB5?nI{9&)FL?L{(K{8KFI)pS$S@m%mHsX121W^;TET#}LNTVN##YyxBh(z^ufz8-_DKn7E@HE`s*~nzRMcSj1rpnTVM4QM5|4G+gUSs3uaS`}D8HZ~sz#I<23`+L|?%wWakiH4(is>fGc;#^;7opT)?rl?D!S1H6dky52q-4=7Xx<^1_|Ifeo3i|lONIh)Qn489OcF=Zx@AfI12~=sb3|hfFu^<Bzl8Rr7t>7rNt0;agadiRdI<MR7?Eqb)kYCNEkO3@o)(*!N2kog{F|2hS<+xX%Pq1{(yKKZ^UclLeZuN!Uq;MJx!<6&lk)5k<cN;M$P2(cScPW9&NB9cP}dJX{i*9`dEQNrD9F#g24J4P35_m5{s!KxA=x@stxs>In7A2_;%pt=rEQwJr!~mqze}bejCTTapc%qlw3Ja{XVIKIb_l6ET5A%=w<9gLBiw{Dd`B_MiW%}4cM%@9xsZPk@^iy_NtLQ<Cniy+@clbsu!!;P$N%J26VU%Kb%e2rAW<50sa4-D@in5y`Tpjtm*eAw18@X0yAma~0KMY({Tr<<C#;a}nhk^d!;Fj!tWmVg7&Tv3IzL7*vPZQ)>8#X`j*2|59;(Yj`7r1L7n2WTXK*5FAg-pEsn_(_*r+9tL1MA=IAAZfeTq6={71|g`DL&Z2>i#xq0~Q>11W0(fp>$J$}^+ujErHAUKGU6BMf`&&wo0Gie!J2F!U4}16zCfk+=I{X91IjM7C}(MV%4!jJY1lj&LNmk1}nv3CJp)vwNRJ(#VT4@VAT=RXcN;f;3$k*_6?w*8{z8mc7p^y534TI>;~>v}-rHBNEA;nCu$pfP+&4+{%<j{sf6d<AZlzh#URf=8NGOP8+4s7lrSZPMC_Vs%yHna{e4*M~a$xd;`6_(?(Su31b54H1gYk$V1$zGo@+_FOZkAdVBDG`Uzx76;mIT)%G#7=Qf4HBy)jSV|74$9O~DtJS;Y{x~67O55q=nS3)O;A!zy~%Nx6f|9>mG0Rj;TVj~WCw8-V>VA$RYTkgAt;mD5mZw+Xx-E^m8T3L(aI%#=idL!qo?F$-O1@)4ym&1cx;;pB!V@%NnP6@yYk!fg2N|@tk;2bn{1iH*pjr2s_o$IWr-yLT%_%`KSN%dP1{Yfn@s(Gtf>%GN%(IfPq7Rf85kSxPl=9Jx{q${#qc-)2C$OX_iv;pdPI?4>yLH(R|!E>TEsXX2x<uCv+klEa&0q`lV%t3Oaa!3M*bx@|}GdI2$`G9@&sVnbl=MFs7DtCejqHmcJsBj^gl}^GWu135%L*>d%%rurs;*>mYvF3jA6kp7^IF67gxj;g4NI7(s;fVqUdcGUb@`#po2H$Cr&`!u_lNo>-{AWYf3Fuxh$RB!}2~~q^V*Ey6)v&eY#DC;*QC4|SVAN}$mbc6_RZlnmf!gUK0*!>w>;OHI_nZ3TF<j9J+7d3=3>wYwbY|T}%y|n)Ie>@nJ~tX(%A)h!z`_<Chm(*@4n7uMvGyT*4Ev1`CM#$$fO)btM!-d|x?)c!T_Xfp*hccO{vAV+>)++04}(zSC}99)pC=7;Ja{C92TNzw2BfwD3W~58Krm~YHo(BZK&5bbCQY4@lA3}7WQ;Jg*6ZuPnX0}izq~yvtX6uhay|!I>$6^Ak=>hiru3GyDTxIHVW38e3XB1R0cinEy(1BAUfvOEPCn2pDfuXM))#$N^S!Xp9a+O>lSp~82tz-XL~n7l4nHoUtGR71LOt53jYel1vJ@$XUIc~;9t{>dRr>c2T}E7J^7vrTM+2k626`OUkfFgr?AR;9^iBaBo}mu}!yG;kbKra+%i(Z1jWOV=9~x*bK=UUZjE{vT%tn<xIy^QeD6owUDC0XI-9Q#9Xj^6N{5Ftz2&$KRWD)dSQcG!U?L8QY>*n{^x5*z)AM<D>1#R>virLq0l_m{Pv<CxmzG<_5&Mx#~RX5H}aQJNMM2|IVkIaF0fR$<#EY{*XGM0QE>Oef6OV<1r;@WC6<5!N8{SHimpny7Uw|VEnb!mVDj|4vc<6}S4^zhL3K|=t);$I5kDn<(OPxO^B38F#c8%UsNbS5TY0?>>Eg5seF8Vf;@VLdvwJqSSnV*q|k1&oJucY@_RYbl80x9w-cwyL@dHW*tjC1nL>HyAKv_+;2zc#K^NBqhN(+KILk^?dLt?9>T|41xyx3qkP{)rq!NL|59#{ztO3!^D9_g@<A@5EQT7Js4Tk3ux$aa4=%aOUD*>qIS!#qct<HZ+-<?L^(Jh%Hd@vX~FYRvV!6-{y{QJ7<0peb4a?yptQLD5FZl8!UF;b0$eZw1pq7n5M+S`0&J)-=TazTP+dwXO}@=9@)^uqF5MH#gIx%ebU&1oMmZ)}n|MrYbXXoj$yk2B<0G3*4n?{=p7szloBwz~(Y|&<g#(agz(RC09hURK{3pZt=WPBrYJ+1#T14PvmV;Rh1cKr@6u;RGgP?fTRw==Zi1JG9H_-bvYBi$GTk_b%liYsb@+`?(<J}o6iB9;nktCgtx3}s{W_4(1Dpj;>=bGEOVRQbDvA5vpP8+GZNEWCxx$meq5>>6u2?rZM;jCa4UAvU7XR9}zKL^WZ8(%U$<^B!k|JZoV-D^Ev!syM;n_GLke~$DY9FtkX0V78o<`tcLl9$!~e<bp(kA<Zk^F%l}9!yusF!Bw;$5Iiy2;HRQ@iBADrI~F<*&sL8RUOrOwHeEH8Xk@UrF_sr;pnmA{u(rI5YCFFT}sHSG?-kWRGjSam=|c7@>1#Os6r`wUpJ3739{%hW1X3t6w0hzri2&hqVor*rjx-ULuWVA!jmEB&4+cj5ppkNQu<E+?CyM>GXEHK?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+3QJu-MzD2d$Hq#ZrAlb7U_cni3bNnAh*+<A}{Q0`o@jTjvef6{uEL=`h&hLn;Wt=rL3^VlJ)Aq9#QG4L*}{loXT`CO+v6KM51<vlnYzhg^P}aiGIM9ep@GGQ@G|_Q&Uo{u2G$^ouJ30%8omoz9``#OWRKxPb3Ml@zQ8KNfP(v&gRmj_SH`-M>G$z3TR(9NqBt`F{$^MC3DgeOC<YI#VfD$`yXvW+13g&5z+J(>OTuve|Xbsn=GJdvTR~OpboeFcrXInWa9`GNbvjt1D6Y$w3kfu+g%ncXlGq}CJ$C>pEf|W{d+Xt*oLMVh(h?b7c4H1Ax^$#)FnIvaYos>h7EQgy7}x&X07UxYD`j+B^sf@hyXN`ztC|8ZAYqRNmke_(L`PzUC(2Z$Np+0)3*)*>(Mj`-}6|A$&WpiFFv(IN0D&NlWBNG;__D8F$aA{U4F~nHl8=$W3DlaEjrkdyLro>@L0|ZmEqboryR^+7g=+A5kVRIHJh`$pPQ`Q(%bhzw_GfiZm6!?k>#@@pS(nWlG2n4MLswqd)?X<DIa9#TB%SZoH0AUG;HRF?g$>p05;0yfC4B4Ko9LAw{G#A%kCs(oM<ZOoV~~zBgGOc%%J5&(w&_*BjOx~lhk{&;<#h;$)@Y=l`k^K%*<Y77+EvpcGes9oNQ(;N|u!l8{bHZbbkl;orcZ4+3Z=lSY+?(CjpnEI_BzHy_SzM<0ero#K3D4laQzcczHgX0CO+^7#t{*NkkHPI84JZkPp=12^C7u1k^w^AXE_{1BnI37%31C02u)Q5C8`M(ojfZab^ozY1n9Au1*renI=e1UMCF(N+Zy=g#Zp}tdS>bFJ3pp6cuE!XzUuG#ErWUO|;F9D(7g3)3@BB4R}3~lO!bJ!c<H-2~+m$WCq&s4h_c{EePRs&~%Jh75zR-K~O!UQmR1x4=rly$p&95?L`ev(_am6=+A*#<NV5us>EK0I2AIBgO#+*{){!w!&5uKNCHqL&wxZymf35WLd}XSw4DAA0u;24o2CEfd8?C*C}!}S>nMQlWEj-Gd;EvDqqnmZ1w$ETL%+srlR@*dU1^dvfYbAQBWM~)nib#>^2MC+T)Z2dbx^>p8lVs>eQeYBVBRz<u~|^?X?Wor&R(Rmq@6E_e3nAOLJ-fu@VLM<S|#r@+#|Hs4eGkrza3YdmqM$psIRS<qjn4saMYl}b~c?)EVX}CtbafNZ_I<iMDohgLH;v;ir6$2VZKQQR<V-y`0fIGJqRTnmIw*(2axx_e)4v=<Dic6_Kv9(&kqhR>%Aa4%Nnes`Zm)t+C<H{^9)x7Nf79hC=ww=^=_@Q77q-AX?{x4wk_`!7VlUS0Di(Dsr99`PTqnwr{Xwjfl5taC*P$YXdDsM5T#d@DF9z+HmXgz$l<}dq;{x7tM+ku7Sh@N<hBZY+{<(($iJ?-rjq2iXWBri9>5y%Lq^Xq#?+Gd<@HP|@iTy+U&oQ_6Jp)TAhDuBA!(Rk(Bc`iqdwiW9<IEE>un@s*Jx0Sz|9k4!=$jLegFc`9Ph@ii56@>>P0+74O*2|&pR`3cC;Wv@K~XT%haKo@;~nU0)$B^qno5BhrzAZO9{_vL8$53(BO1zS4fL4JqgT_!=95b5au8F5V?!egVri^CD7ncQH@SLbnMIi{yY;Hfgpqab~Mf?>b#qzLx}aUzMh**H8fI>YWQ^e0ar9Yl1R;2)&K>9aog;E<UqLh?UYzj(UIHL_Bp$IK7yItD)U`nO_F?*0nZ8yw7fLi^~>j*b|Y7lBc1^#RTm}SKgyi)w78KdhKS_9*VDPGDKtDIU6F;vJ=}B4*R#YKj(i&yFMYm5OVrP%DMV=ij^3(*<u(*<clKRCy=y6t`1?TY<$;Lay09|*#F}O>)cL3Adk#b*5{xc@zxSmqlhg_Pmr_AWA1rO$KT>MLIFJp>Vo3+6`@jeM8QTZ3Gms%1FVU688}^YrM4?gz(TSZP@IzSk#NwR<ig7)+?+vJPCWPmIV$-Qsh5Yz8Mr+fT6SEvKYbV5ZnA+&oGAb4Zt#cJ$K-i{5D8`n+P$5VSxIibR4O`GOV_)0T8hb8?Ei;?K9ySGjA>-mxj%^T5@NJ!|S$i9hAIJJO5LsQnS4NUGN`SDSCnS>u1j&M+HMS?VHU`$r9cl{<p*^2=cp5Jv8eL8GRsl|bb2;61sHRuS(LGy%0$K7dVdk-bPk-IxDk_hnl?w##9=8vuO%zzFKTV|#LOcWxt1Irmp(`9tZ}U%mgLV7KLzts<g>AA$`I+Pw{NJILiJoe+2Q8S-_5*aCAkd<4bpg<B`FStT^xTp2p&;j5KZo5!;m&J~O*JD`U~>mKGIr<3hx5BiuY~m2M)k;T`Wj2a2+KHlYWc9w^xxTthI*9kfbO^PegZ)6%`8+P^sO1VUoc28a|D={Z<_#*O0n0Zy|~A<D+t!XNCMq~Mw_&{>?bF)E*$(<>e^Nm8d?PswSqJ7Pf0~Zyx@2x4;$Pal(cc!zvZwa#m%X3?R$<9M5s5<RWOy@?x!cLOiUb3Gy&JWm*@a+F+x0@j_)l~)VWl>FxaN}lWutRWcW>@xe2(D)K4*Gf8cT!`h-q9<?TlZiq+^A%ZuYWt)03&z0U1Eyi!da?EkMb<{Dxo6J(SX8poEWA_}0pxq_1brnL>nGbwash9jVxRqT>OPJ(<flXSze^)uSy*5Ks2hKK7K$0pLaxHrKSRd`QKJINMG=9jr$Bm^I_k}DzEIH1gFBdb7l<fiALC7Q~yjnQ*Sr-~HLS27KsyI<ONjtYY}sP^+8r^&%K$0$M~itb20!grqjsKTy%4s4e|NtqI+=jSAA8#jz=eLzW#U3TpScb__h!_pfR#lgG3J@o;Bdj;;^vNeu#l3gU0Rnt5MYL9GpBY5@c*yWN4*n{qvyyD?$B?UEZvndxHC=lLhOL3fgaM=KuPziw=LyJ=y1{4@nqNuXCsm^*P7y00(Ea87&t#523C;eSaI1^yEIduW+vJF2Ibks2q5z(Ygl_wQc%TYhtz`xds_Uq70cHb=i63n^uVIcG|l$AK=x7(Z>H#lV2vIZfgyw@xlslLKV2?=nMg@x|t<Vm=M(6M`lou>s~=i@U`eyI(PiafW!i5HfC-<kW0)7nxgf(-kjrPV{L8HEmwiRA=!q$LpQW})o?3|zL!CNQ*K(^aTba`+ARLHxEBBH(`DItaqXVmCPhk4s_7^>)eI=`9HHE;N@&2-(}CH{KD0MwsSbXg7|G%L7y@J3-qU!jw?QOil)qjsNP-q3lBkjHPW;_-4ZGk03vkH(3GqpyHmM_a*{FE43`XG?zWRn1MD9(G6sl#10fT1)`O$#O&O{+cFZ!g583RS4Foqp{odP@N+!)_112Px@g?*nMn|V5sY-}h`zu_dQp}RBkThfZa)Ew?XuW~!&&nJuIq8Jo+lRSWaG~IOw2yXXbfV5DJV?<H|D~`=@dhvFM;_ZbuGRCFpXKO_x_s+VXGM?g!Nj^KYgnK&&ag(;D;HQ4*2REfP(-fHvJM5+C8oJyMdO>#IBHWv{<0Q6$0Ij7ny_oI|(a-2SErKcq}B_M<JoDE&2WoT}O3^ydFb@3&AK(?hf1CMC?ZuWnBhIvYhA4TTd1?GT_M3sGkIuV`cl|UIXp8R42n{jM$1YNko+SejD<l5v2^jJ6vyM9<SqKiWjXq|EnN^R~GgGLRVQw)Dk-b(;3)p`vfG9$(V6nmLFlZTX;DUZql?Rx>GnrJFB#yP)$eVHYJZ1`9i9O{9NPD^@7lr1`_1+tonuyMNW$Xg_UTegehUC+~C;=>>`n0Mz@(X4(5gS2bg$92JL`HjHfs1V&x<8G%Qmfp^@w8tUy%LIsTssca|t*=aKdOXrSMvdC3Ok0Y;J&mqB$@Qv&UoAJJ3TRpq;kF0$(xMRRUUt(0)2yP~FQT2i+&m}8ho>v~rxC~B{fd+ZOz<u9P05PW68uPk}nyLtZ8!(z{8L5f9Lv@muUt>VOR)kcL{@cIR=K5d<UoTUG3zt)?|#6;8TS(~Lc4%3r7e~rEkzJ;{GWNVpVM=&+vdG}WKj5ImW8rJyv3aGu{{KPRcs%_C<nvIvpawyXPC1NA7T7&UW;|>juOn$^KijLYYV#OvZE=v%m1|*jlkzlBWM|Ce8LV^MXEM`}|_okunJ#@~v;jmCpKJenKu3yAEu&@qnL}3PrvXOYCXgJSOKp!S&MUqQSSTeOxW)A@o-m215!<!Lj?S1(nW~@y^4OtB$mRy6UQE!(0>1)P22(Hy^NJ5Vyb!bs2Z5I$IlC!K>5&|7#8R}vaxq$OZ<oBXL)G)9$HpOS1Ii<Zqw0sq-sEFo<7xP14pvYzThmf0Mx8`#sQ9KX^ZlR>nVAg3{r#|dZN~zo@qm_a@7L^-NGH5R9)rjtJgayau&Aw^1M)d&~_3$PGn^?HOBER+Z^SYS6NLw-7-SBBqOUNOf;RrkB(gN)9fW}tc724PScZ$`<x!z9zvmGYD6BF!cr2naDrA8mJjvS~ym2o%Bey$g(<)~mMkX|tDw9wxlCO0AY*_U;c(xHFgy%bA<#CsMCK89~SoR&b`R!9}E)$bZ;Cx>ib1H4qmZ=?az97?c;&aWz%9Le$04FUn$No$XYHT2+)Dm4S#4ateKy#$!shuv0EK@_(6(1i|R5;Cs0yj{*dVDoy07+7DHMzu*9dQJ4S*=ocWZND|Y!`cWZ@@cn7nQYjmC@#k)mp4LdA`YWg1Vx*9;&boYNU$NgOrP|>`CODbxh%|#S`SGRn8E{>Ec!Y;cu1Bn66|b@G3L+YYp<3qcgM5dUO@aPm1x$ZwzmN>+J_5e1skLYG4`@+qIEsqjXtU5)6<@J3RYOrUV_`TxE%JQwKpBN(^m)V^+=A8CM`AZ;i6;SVnoXvgA%P@Mfp|GLjVv3p1HzP4Q#+|4M5CW!+>Vt$Snz6C3|TYBAHy@Qn%E<Z3<)45C1BtXBFQ<=`Fx3v&?`S+`j$<uVg}&`qfPSeI@CGoZE3)VP6LUfE!{zV7){FF7QDVYv}Ifr+L+*4Xo#4;;}UQ(;<sDM|82*ro3?6_tYi{dHP-hq>gh;c2~n$dy1Wd0(Q<qS5Iv?{N~KbP3NM(K_s=lh;lv>=*pfk!+3#ue|@BZJ(L<N@};pr5a2)Y)BFdi7T>4mO}iu5E>14f{JxBaxm;%wgA?FF>S^6)3qmX6Lzy6~)==r8{IH&|+-C$|&o<(W3bsQWLNJyp!NXi6RDtDPep0^j&;U;e=bq`V<sDT?jw&eUyA2sb@sWqRl>NrwB7wkN(Ic5^2G#w%WS9Xf#!<r~g%(R12^*eUBJZcMowi<fVdNGF9jh-O<&)punIm~=Bd-awk(|Vj7#(OjXQfh*J|og7aakHfj8AqvP+#JAn-E%vXb^cch9)-<nrY?LS<)5(e>hmOA6LTeKbJA3O5A&!DitNe!R4aistE^4{b*FAoK>L2Rw&S*8Uq3WCupS-W@$<%m4M+*IHm*&v)lkNbYSDzpH4wH`ok2^#*{sLicoYcLBWx1u(Tz>TCch6jDRR|1A(G#(e%h|Y#Z^Dp)pc9<m@x;8;dE(Xhto>?<|wa1!TmC^yESXx1tt6?ys3m&uu3dhEy|p+9{xuOxD32A{iVPaT6EV6wYsjp6f(9A+{r@q>Naa3{~hn0S69ZkWQ?eb#_7D$rQDj6qk5R8VcySXE!MXz7Dch0uu_j3eHN^{AGfQ&LPG`H+22s&u0<*$`IGUABy9F^DCAt$P4CB=ne%B`#Sb94MEe1sA081N~@rt@3H`suYCn(-E;*l;w~{A<i>~Bv<EEbY+iGATDP|B6=-iK+yQ3E3jwJapZ%^cU&w!jPnG%VC#JPlfz4V55Yd$p7`Ske03{s;SbFmbnOV?tEKEu;3awU6%H44q<KlaOd$BnPPd}giuO`qSLK%SV+ke`yJovhFPJ@4j;@vmU=wjj-unnri(rT}+q|Oc;WMoz!989=8RA_tXR4Ur^H*VW72Kc*YjZ#o5-_J7v7E&3C$iGUqRz@Bn>k50mF%_<*_C%PLh*<+=v(~*+2Q{o)KtYNrH&BHk&Q@~NCI6;Kjcmh)iS*V6fnJ<}vc=H{@BU4XQL+#NjCPgq1{)jY%AI7IjNuCTrp|(_BZ!Bxf}<C^X!)-jptsu4jBb3%ArEG>&dE~s%y%(W@fA}qfbnDcl3DjY%Sd7jU|NS&hO1A3kC+?kMN5qNT1|K`Um`7nN7_TFCH#WJhgN28nN0=ErP~*wU)Bta*r@I+kchYju6|-z*gwtvO`p6>GCIXLvWg+9L?RlC!tPw5g}Fe!_Jo0(nkdUtA0)WH7m1dB%3Q{aMAOXc{_OZ%{xSjeaR~K66JT0Ow{!cHqY=>bD@YHlE9mf3I=E+YK39YtuOjzF7#B?{`HBd(uc-(2sT~9@m**bIQApnzq_3Y;Wz-Tbs>*pnzePb4`xLE9HX-um`fzE8wLdnALf6(vJoP+uGk$ng`tWCUN>HkAA=P-sEQ9w=ad^?2RoK@ACD{ULLIx&efie0;UE+O(4g<uC4<0Y|>@lp$uVX8=QSuNQ$9Vw6F$pM7|7Wr4tAed<Y<^~PLhb|nFH4HVkS=BJ5tN|0G-SxQTryM_d(uO%@G!lIExL&xfEqeF)U(=EaMBRb(Xs$hzDQvqlWmUe1#y)66H*h6ZJ5jym68#tkfJ=m)jmGwsrV*vatc6m9nfS)h;bH`k2#%*?uBHOC_@XK4#q$;@ig~a$p-8zVT?n{FQ(&*M9wi1+u_>Yl#;3L?EgiO6nLtnuf=2pb)W*01<|-;2Fc;Ufk?Sod3+w;Y@nDa=!V%GN_gj`sHGx>*rR>KcG<~`MHH7^dPT06Df(N2n@3QsML1Dx!$y%BMH^bBvAMHIPgS(?da5=Hg>FmskgV?1Q~>1-aVH4!6FkYm4G$N;no$cI<6%DjVhO0F@sM;8B#HIKrGvxH$9Zri$BsM0*%XTr_M<QkKszdr>e=g~-+!GUsAnF<>oM*_nAS>UAirSel4UP0AZj3NJ*f!C4uL%A=*m*0ZHHz0211khh`SHIW+y4h4@U`BgW6#vI=Iv@DSz@v1f~ouXh<q0$*|(y4=`t$R`u_5u=92v(EiRf?FA$iX!;s+hZ$h7ZM<)?))D|)TxZPMQoK)`{{u#SFnk12nsvDW`Mo^|4<wLAl$YHhN?!lh0f(qH(#bG-d!AzrenzeyeHr8=$SHd=wdL{2O{py^9PLQBl`CCw#I1Ki?|xrk78i!^M!-$@+dg{iE#bhp>IV$6^|F_HwJ`5ug<wQumm+n7K69yVnU4r4MinSIgb8|&mpd&%E%CN3P*OApKS>ZD!eMVYQu|dhcph=gHb!Z-GLwR`BCy?O?+x?$yCsz4$D$f#(WyO&Ec3N+>YY>D+i2a}e=d^+fe?G%5q-tDSc>KY8SIu*;{<_wEYy0XbpUPRd%Y#9I1+H#*lpC0U;vbCXCRz7yvk>Z&GU&pfQ}1ZUo&URM8n$gEP?eZkl`-+Pc04ne!_I8eLknSLM;KIx1fmX<v#kf=#6QRuic4uw;L{&k?zE?nL-dg1-jB7c{Ee35~f_!8n=N8K?@`fr(fBP4jWEE$S<JZRJC!K(n2%kw#9i{7@nFF0D(7*2-qH_dJgYb99=$>WccD;hP3i$T(F?Vz1nVlQ!P6WNe6K_)*aSk-8Rr78!>%wnAQTQ!|9*VpU+X(c;sXCdGQ&-z%>^}z(}srj&!Stio@>Ksf&;E?jDcEBsdhDwkSO$Wd{hG#NMQ?9yj1yx6ZJ<lY@xST<d>~Q@$&?8I~Kjd<dxG&Q+{j$7x~#Mv1sXMgTMYg7$I>E{c~?!k(citg??MGll-H2dB<5KO~vV4#9w&7p&GDN9%wS*WzHu1XKww3}l7UYX@RFT|~6?-);a^tHj-Fy2XEtD$Zl4Wt{~huRB2Vh%M3$&C;poJ!F}i+!x;IQ)iu=AzLaqSk?_J3wB>QzSp%kCTfD;*WvLu44fxLDcYE7&xAu}Xq+qkvL6jnCP@@I>vdm1eX@ThjPwac_@sDl10?iw5CgyHqv@I%Ff-tLfw~>H%DC4r(FY@b&LfJ7?0+3D#exwyR&1hYOC+tbs;#YPSfa%D@}Vy7N*mPSj2u8Z$1fEZH_%xN3giV@0tBRj*LMEwK2OasGvxIGIZj7;5*;b{RlRz*Gj+5rsdJ1UFmUSa@pGmPW&=TjXP-aoh?_cgx|@i)8hTTZ=7&8m8w}DclTI{m&)-JXcj3a*4n9)-;)J@IwWHIS<C`CzWk=`mEat{Vs?*$n|2@NcZBJAI?%h88#fJ6JM-gr~BhY!DFcq<6R!gG%zf9F3f|{ckE`&5`$D8DNd6=ThE6lc{&U(<hon}Z`2hk#4^pRzjej18wDx05JJKnGzK?q2#R>1ht%2f8%{X5Qb<4?OoO|Laqxk0v-oHg&R8Qa$4ZR@i|Vk*cum!KBF6S52BAVIO5-0l#c1b}0eTI)$T*HrFMhpkm+rwu^@fZXO%lS7n=dHu4uqPH@9mr9U(IFw3(a(zn3%~d)n4fG$#b@M94`O82pN9YBQ&pnmxq6r(M(e#XWhPI#(q4Imi3zKqzBGZ3oXk-mFp6!BWj<^Kq5tK&VlX;O#6lxK*s`fRlqhi`{2By(Fy5VzNBsgq1!C|Bvunhu+LT!F=@lgJ4d*RMSli(QSL;-VIKRb2JAYOjv4az(d>Gg7H4f=P3^xs385yym9=0uv}qr(kfuu4XnDE4!q!23mM9dvm+<NxcdUN_ST$)qHA1<&*W#!_6%aj=szW;&pWV2GY@Fr?Y$3ypfG*idCFU2r<ZX>CxtP&XE1&Jts6aikLN#tu9JQ8?^L0q>(~tUvmV*x&pStPnGbagGAc0tGnZkPH8;IxYf92|djh24(wwJ(IYTAkCxgc0tkiDYt3sm*%)9d!WC{$btiX<t4hGCt6bozPS1rQ9nc=UKNV`@TjFeU~!hdwKwkR3w?&7R%VhXCZ?!0)kn0<GX1f>1?YdIJ-+p)f7nN$mKr_b#hUd7>`p}SYi0PMWJB__QN{f+b+xc-c+~;_OZIZ1fgOYeCz^~&jo)U*eYe|u&yEfQ`64Tw$AGFK7zW@1E1;Rfr#>9=C4FJC`L$r?iZ2PgU|lAVdy~VmaRZoizT6(=I~dWoktGErHH`2w?*)wvL+D(prVdr3T4qll)N#USQf=AJ|4Qnm@~hEnwrNds9`r;}g6Bi6J9puG=qy0egWg<)V|}5-FQ-f!&2N+~)<ciq*oMReK~%$L=a}QaAntJ7r7W^&p`3{i%#1om8{2w%5^N_XDeXqWDFAz_eWnVl34)z%ASkZec>Tu7y8^(gc61wN_;~uq?r`l>mpjjOcmhz?k&YN3gtF1vkUhT3+1goWGvtw{glvBw@LOCZ7<-q+KtVBZ3$*WyA<E@o**p|qo*IifA6%C4P^QliPq5KYB7ElDMu8S_PN)ROe4%|iJkhX)Y;JWEt6hI30I?MF_LR}$PdxU##fB*FrsGLgBm69O>YZ=1?lbcjvikqU@gRbEpei7jd7^NDc3l@iAwCKbDl#fpy^^SnQk}$T1viBpQ~({+#xe>PT>2`+sakb!6FCl9?CqxvDZaCOf0Z8)YxQu?cQ_d;?A6k(bj=k?wV8P*N0<xSD9I*((8gKHvT?4isjy~1RC=vXGQC)WOkjj5K=IqSHS-LfOiSC>6;UjD&u*r4=X>3<y5ZVv`0|C+evm~}QscN{Ve9udMVRk@b4?%l#ME#&T^Y_`9D~avC8J=zKuwn1_AaaidfH}VLRQ73r-if)w1O=JTjE>gSORDWhnI+6N1?XG#75i<%e29erKwJAo``tDZYObvnPDQjelP-ZUPVd1VjaXMRS~#_VcUUj58uaa;%$5oij>?*nUC*9V5l<LL;14zU_CF~7YY!0%8=|^1m+VXxSVpx2Fd+yx<F$5S6eas+<J+qS6H6mZ$XZ2My%~m2JKI>wywaexw(2YZZ=iYi}Ajvj|u<Kh#%@piMkQwo7FM`4^`J9E3<9skK`AzExv~lQ{UJNbY>71BQ_sKA3uY7r+OkRg`E7#PZrY4c!WtUAos;>sr{_5qxb{3ma=Gcf!}GuU?iI;?442+UL#cw>~-a1*DsQBwE_n=P8fI>m;1-U+np_3@z3|e)rRb_=af&4kk~ia?W1)p7!4aoR9kDd+(qTnnmd-j`sF}$DS~E6Ll(S*N?O;sNl1ee__EfUFAIjf&1^>hG)&|rZVC=~dw%=vO!+h;i6%vHBg@cY0$qPFBDiIYe{S+e{}p~yXc_m%3|`$;0>2M4+{^JWN*fwQwdwFyCr+6OX?2MVku|W>ul%S)-&>VQ_v5l*>;k;vZY>U%r>?y_AfIvzF{fJBzGUCvZwb_ftkOC<SVh#XrnDnP#xrfe<3(7jI4RPhtJ5QPYi~M!yQ{B8Y+81;)EXw8%qi<(ocvAzJBV52W04*Vpux=xzn_*u`~~P->qH^l5D*<4un`dT5P`Q)EbwYD*%uvpaAZo`G);0lFrr6n4y&*#@3MYz$hcRanl}wtXL^jdf=f<J>=U`PO5UmdQpE>0Bn_~8Z?R$28|zD$aw*1y*mV=9J+E2kt`19WFo{ckJl8(5BDxj$_s8<OaSsPbLmI*P?QZ}Uhs>ctGZNcM4F;;Jm<618tSdVx4%Sg)=jsSYigJL+O&!;(Tg_><alKjabnfOr$rr%KlXRMp@}9+;tmEn`2TH~W%5^kFPml)lQDtzrPqS}<V89Blf=JcfHpvHNJsUzy?QW~3`G-6#ri-C*?PHY_iC&P$$b4uKYTaLUHK~NBJ58jSd?iu~A&o_*{Xkhb39WJ|?0obj0j32n<QX#%IHm0eJ6+2-2i@ie#P(Si*oxAsf=?CLf^8=1A>k)^boQ*e3jZ`XM0kuEz@7yPR>_DTH}H_wc7WY9BBoeozM&b9NT1@V=sz@AEl%@*<SAXB4fu9A40i@ob3fcu?LN|()8yg+q@2Ziv3=q&9MtTMQj31!pL*Rlu^W4=p=&&*^lxoi$wFn~uUrBiPAq`LXMRkqfL|=8Lv?p&(O_1vB)AyGe_%h9|2Kga+Wa_3?0PAOup#-tM;%>R9G-Gxki%iUn9UU&P@Fice!()o35_#l!@CXXvL*Tse!tG5gMW|}Q4Qg~I}h<TJyq2X768B!AQqCLtSgLS^^(Vud2**QA&y3JMjQ5i(Maiy^a%9$j1X#Tn;#Dq<S@?4_1v6xt(%PwbGe^tv+bDIL{Cx0erP1!9=^gW4BJ=_6B6=fyj`SVWVX_VcUec1M54E_w1bYacuDLAp2FJ>M_Wbuq_-W7)5d=|xur|D2L=zR{H*!7d+W#IFP?+Dqw|D<%;57!+PZiC0dhb3@6gWx69tO6N4}-XLs1uOR&wuH7t93Op&~GcO8Qn2N{j*y)eFj~4P8C^D(Zc}H{TumY>iV#FhxVFDKO3UoX&t8o+0_A*X3_&+n{Smgc#Z!Jt~r8S0+iO8?jPwX~m2g0Kl9i>DfM50LY&^-BSHqZ*b_MK)~?cf*15zQ*2PK&@kcwQ&{5R>Z33V-6%=qW|5o<rmzUb&voSA^qu{eW9OtoHTy0SA>u>JH2rHr)v`k_X0$(q+MJ<kb51@T)4oq>R1oKmjiU-#DNzP~T?1gV9r`fLe(6Im;IZ$2oU;fu<1X1Y^SM?$?X|3ZL1UA<v3{n3>4wESOW<`bEx)n>>9K@ZOTj*u5RGc+psDax4r^SZOfFr))A-06z4MohbSJ1hnqE3`<w1xF+<sY7XR0qpF@$Qyf23N{u7eUE*x{5D`m{YGm4})7f?wbahz&VFAo77G0Jjf%m2~r=@crNTN_I$9)j4Cf_K>ii?q;N8>Risez)-_r-YmRwWu3D~fU1Y;o~gLbI=%MIlh8qmfL~^Q%^l3Zu+?R(cYgl?cM`EqnT895lDr(sB;v{PgJ{5^cAbjA31|hP#+_a2l5ej|%7JN)kVF*^mu~`z3^>w5<CALBMPeax7LuhW7nuQJ3vlrpvR{&+ckQtAG;;*+6d;8Rl*YD`AG103klMU=u4~*@rsJ|-sBYkuJ2ZTLuGIWOCoAjXOAY=+A4a^WP(TQ%Lc(2DrpVVYsU-(tU*lNz<cJ~hSTv77g4PseYm2CgcgJs~TG18rhzl4?O2IG`{}Q;Jds0cj0!5?s+c_1N4QcT@25fK!=F6w~^Co+v_my$pSEwB^vs{8A&?`we3G=<}=EK<STHP~otPs}u9U@U)>j|sTc<^zYcGbkS+hh`@!dUVY8UjKx9`RYj&}+f*#QY5!ZGwRZ#g7|L;GDv_rB?yb$xK)Y;Ky~vMk91OX%)7uX#2(F892gSXg{xDEE8ju?A>5c5CQ5x@T=czZTBCv5eokCJjqMcrl8e37TV<EQI~|~JzHxnM-4RM=5=Ee><}<m)u@K8^NDSC!={}B7No}V?+=u}-23k_;>l_=GTi%TXy_lkC~s4*Gs!Dge<%v<l4^pM%Z5dX2nJ$oy!FIs-VXvD2zR-Si3~UaPH7Qt3|-8=e~43xpu{si+lQ}=`v!T4z}==jGa!ed(S&0=Sj|FDqy?v`@D{7IGrd6%CH=4)#}HkY&j@Mq10df%mPE|R#-wPgWEHRlR*I>c8WSkMGp=<%0=3t~xvTN7MTq1%>(dTk^mbXZsB{Cs3pS%ijVhOEn&fFNb;T=_5vGAI->q#uL1Y`Q|0wm?oqo{E=~e5iA$Ua?oxRZjx}Jkp&r!EV<uy3rS7Ep%m%u6PWr%5=*aKkxw0F)y=Q}_D(>){tIzh?jt^4U!?11XbZs*A2o@|>p5==a6g^h`{>6AQI;7{4Gj}ujRwG~L>8)+c!nrZ$$Cfw@d=#DTw6<%Em^Y^2z?2lU3hD_^BauUwx8_(aR65rf_+sPw`sUC3Gl;0&zhLvLB9-!oFg-I`^MYV1`HqN_S8@*?g*)#I!fMJ3fG>$_OU~9kTtawV<|9DGljszLGNa}4!w@|%(NOj!G6?~_Q()NP!Z<>uyS^h|XUTtdvvyT~$5QZTDTQ4pmfHnEHTEgnne?U~!!0?1IPxa}Ht#Tu}$yas8WNBC+;y9RnZ!C3<eVPT#u>5zJlQtRfJ7~~vA6^SJBR}yGU)9qFk4NWSPBJ;t{X<wA<lQNPNZDgpjXhJ-*ip|Y@vz>b!_sJ-GFCG)>2Ok%0O%W=PCH>^5F|i_>e$k>LJ$K03>!-BY_1MtSP;SwRSGFPxx<K>nJroH7~rCRSbf{L&jZYv;I5q3g?_`o+t&70m&z1a>y3a1AQR3~8<X~Upnc)!cu3(Qo*!^T`c8mbPV9plC}Bf$`2pyy|AnDI<D%p06<I^5`QoW30=-rKrp-~7A@o$wyeVlo;7T3%vv$D2H^y?RFry9rjiXzMp(_x)(uYtx0pz^NmlrPY#T9HuXfRbS%ZA0gZhmJGhL8n@YGz*_<bW#Zan4clb?;xKKrY{dbJrk@%@MSl?;0rFr*wmUW?YZeE|un;WGUZ}-&x9OF(~#xW9w*wkOMIFGeySY^{Pjz;XF|#3Pauf&{pN!g1MskXdg7ZM!gT3NsJnl=@m8<-CAffHgntsc$q}~#=G<Df$v$>awW;-q+-h(7MoX|6=DrsDgH{<u%G!NF4#b(4Qz_Emi7bM)MqjLIIks+cX!xtmeJgTs=tguzGu8QN(3~-nG!|z3hk#Q*faP{sE5aUSv`8WB3sO^%n9{xCj(CnnR)m{^UZ@9MxFnZWhSYxrx!3r(yu2}@R*Ee)Cuk{K-!dceN<Qwrx0R)A6~>OZ(iuY#mvhZU6faZ=^<q635qI~gpEOlB87Z2KU#ud)MGI`U2-DHbXtDjChq$PnIU1{79!$yt6H5+ZNSXbptXz>Qr<6?$6%JN|D{#+OcOTrxC(NhN)1&qhaS{iw_)kSh7RFf%#tnG29EHn6RT$Dq2uZd-xtTLBZ@1H#$Vh<7%iRf_nW0aBA<manT}Ilc-~zt=wH9r(U&q}A@g(#0x~*Q38tpfOCi|$3lYn0)ATO=dO(VVcq@!Q@e{BDE`t3LD~#eF4E*FyFO<3%0We=4)dgSF<HEj*R&L-~{$v0k<etFh8$SoL3$9FDMXnW^5cHJp%Sn-aRx8}_g&9Us58*-1px=YcgM&$IH(x`RmFY1;yK{!ja-?6lYWe?Z7TgBFJ@UR5uBoZyS%vtZNPJo{(d}qSsP4qyu+h0FJR=TEGnnVThjkl%rzsB2Wct;Q8^@@zZERG?o9pTtF0k+cA<m)AHdnZ=t(KY{_!QFtQPG$pP}`D8fxP$E(1#$0viIu+dSl*)oS2Hvd?<y=WOS|$6Pc1LDBuDndzKvG0o;M&iR^@S$G0Jnd-SH-Lo2v<AmownJCZUbEU1xlh1gWlwPv;Gl^FO%En8t`hCeHm4*)R&#F+k=!6gU5gsE;4#TyT{2xDvwg;yfcMpM}3ryPY<e#|63meClc*!9+L6)S>g9I_!1=i$ax!M1l5KUAI@!-Qf!x;(L0x?sR~Lp&K3kK-t?QCJ}UOmOP6bK!XPxlKBk#P-xYAiHPxDXONK4mpX6<k_KJStMO_!^z%Zu%;Fr*i)Z*$w~C7Aos2M$~dpacJ&0_B;?c#EY_)K5#s$G8_b)Ebb}M<`*Il>4;*_gaN6yTrBDK4X@x&SXy2I+q$bh*uYy28KOl^qS&wTn0|sL=TrqUWN91lzmrR=`!Q)_xkTkh3g1^{39MN7)u#I$N+ip~R71V>{Gh>T<dir(7LP~J9`m2OmO|P&grSBJLI+oE=n~EDGfO|QFV~yWkaEb!JC{K+fHh@ndtF_PP5A@QMp#B>qf~hW=1diptt97|yhBh$q8?ToX+5vCt3U}vn%`~9j^|q<a#fgz%xSlQHUH5(V%HW0rW;J0hK`(FB9RarwoU*sUFt!ZFxZslQND=RK6<ckVJVVI|ZD1QbE5^R{VRrU;k<2x^QLM{)0CJZL!;sOhlCAu(uJ;heMl4Y-25>)W*fa6yV<+n#Aij+ORTfc-Fmg(|{7gpB>@BzPo(%ADtDCI<Y^+)VeBjE{u?7K&s<IR?!t)a+0JRaGQ2-!c&QAyEn<6_JXig>*$4Cn)>2(?YO+e#r`dw<q`+H-1y_;|@`(LPOL6Ly0nw~ZkNu)(GS!!*`EWW}26hEsmucUl4-7z;*MNq3R7k|lotT5jdo{_8sV@CPFKx?Np*`gSi(4Sf=rZvx9wSdtJ;VX*+{?^2|v8y{)osT}+c5&S&(u-2Mou}y$Q5dWlddU<umWG2z485gRTGwYu8BD%XXJLH+X9gHH1vsP^r@|bxc$kLpp-v}3?*jt|mxdThCH%B9EX<h%9|vCdxN-bl&zK<!kLDNOMCVOl-1Zft1f4Hd{rYYH2T0LY+gQtcf3~mM9-9gx&Gj>nB_GOO;g1J_7|L+Lp5K7YM#@i$e=@8JV9i#Eg(cyq-oz)3<OP7(`eR_@j}QdRhYxiLC*|U4GA*9Ort&?eZtAXOv#kUTA8ga&Cn&yz-^d8v<1CVZ?lOq7uKlRISi}2rqmDg0Spd(tFFX_(zXco3Lf@B``5&kcSJL}$G*dH3pmO>|ZQ!nU(`Z6iuCei$XnHd|f0K&l2n|}XccRimn;l_R(Ti59cC1h@J?(G}Z3$3_zqWeT?5vH>tC`Uen-YjjX2i##z!cR;;v5sBYE7eosDdG9S@-3ow2dmJK~fBoNQTFm{dWh5zE6^KIa}7gtNUz^={30@N8~Xn8^!f=u#ybT@B~85sDfOtyB|eAOo`-n7UFRT>U5%A`!>>=3VY?dlDqvy`vE+KXS%mAC9gvgOb7VuD2*xRZB)@$A4rw(CW!M|h=l_TZl)zD1wu{Y{l4ws%j7KAq|g@p?~JM{_+<h1+@gpjNUfE!HtBt6k2o?J;|7JkZkDvWUR*Old*H45_A4DB5v9;cYj$8T%7hc``;l^h2mBRI9R+8Incm?AzsBHpi$6_cM=%lo8_9g#dw_BaX==M9y(xYy{<$st+-380QMci_nAf5OAgJy{(dW3vlme*%<e%m&ih?&P;yQUSgu1v?l-=G$^Veq1Y?O=*yS3}Y;p;rQcUu|#2B}!(3JF6J|00Aenm{QX!69r8vrPAD(_Ql=t%*nSR4z_tn<*Bi0AvL4f+WMW#aUUp&ec*xROe&C{N^za3UneL0;aDb#MO05!$VX!(HQ#fxC3(%O>;h9;^G5B<Vn>2RRUxbn)p?KUu$kpxIP{CFHNAeA+hN{RWm{CjN;+x=@_U<4pnT{>e{xooNF>AG04MEixV(oI`i2!Db0J?xjDS?5SNbh%S$97Ypuvy`n*{{Xzxyi+S^o+jf7G_eunMyOj2ZLOAH!$$Sx~sM@x_e9Yg(P*o0M`omRxdW+#&4j50etg^8QsfqOiFNC!~Zy}A?>U$c1e_mQ(|810qq+*&aTR&$r^u6V|&`$!W4?QKJYze2~fqg;Ylr6`e;d^)%({U)hcJy`S82+x_A8xlQ-BM-Cnm=}}@hTNC_d;m`0f9le(1hlc*Ccp`5w!dOcXNt|DyX?_{Z9fR^|M02|>bca$l!s3LPIJY7psdGKEcfa+eA|=H$~94h((vRDd$tSF7ZfO4OA38jLeM3srKkaaLun3z$uL7^R%aY-xd`51#bFd6Wxvbd`%`Am<__xM;9rPp+=>^jh0=v$08s({=YLpBcAIBI)<iKqV5RpX+VE*tQVD)+7x{Z(rCie0iOcf&#`a@H)E@(Sjd4Ia0IN7TsjsT4s`{#m0QPB#q5vQPNJf9F%p^kt(NIK{WDSkCwaw)z&CJZql>L`TLaTXT`Tzg-hY%VB5Cq5rtrj4z7+ZC<%&#Eqi(j5>Ix<eD>PXk9FSn9-s<piPeOJl1$Gv}Tndo6;OcsSHxUqq1={7d>EsxR1lA751jcseC5SHG3{7|2EI_r}+PWsBvina1AG#Xs!EY`>4J@0LOOw}uXnHU|LHyRJLVWU-d(-`7V@qPcb-qAPOH)Um$#N^AvUY;W~B4*ad7XLLG5~~mw)p0ve2-}C{17aK^3Bxc5RX`#_@Gh@&ov83ktPZ6*I!GV^U0hfs%Rr9>hI=v@2g+1buqzCR0kVz^C?cYWxLjeRQwJ?w)iEKmBoZp;v2b@28rF(z#p2~fhS|jT=`Lp9HUy!7sDV+qq+FMWX*R>s<F4VngV-1OK@#Co)SOVIVlWa!Ai^LG3@)IK-N)<GN#gpvw99q@$c$)nOZtyn+^!{NbqggD^L9nT!=!0!OddS2=)(u7LXx0S=ztF&pb8NQCa#xjCvLmCl1L0X82!VCZ7yFE{lijDhC~w~^<dWFz$-7jR|evOZCZ`AR&loBId6Eks0x#=Emh28Z6BFXsgkHC8?yPLCD&F8)ve1@r|MCGG>fQ=!tr!g@xqG+jMX_Fa+^eTbg`{5WYPBC^f%|>LV7?C63q$=7civ<Ll1Ty3<CoLBk4<=ay+@Z%C}RS^w+Ah*>EyZc{d@B|6Q<P5!?eD8zATc0|^EbI3NfiNhyQkqgk5~CZqBI;UQw8*Nvk`(IMg-3>X4qDLa}DX3n!fP#?^P+VDsY<VhLMfk+kzJ{b$23=4HCK%fqg!~sDbJVby-m|+l+kqlsPAt53}`jCOVdKD%#fHF8FV7|)*LIfHLfd-L|j)c8XazMg`Ibt+aXkb7hppOqrOSuu#S$Mbd9}p4?3DLlS$Y|b(>J<PoLL*}_1VSZAM*$)@ulLXw{j}ZHPcMHFZ=t#`d%l&peEsv>5!X8Gzg}GW$EWGH>%UspoHza1eWhY1Ub^?vX8b$+PWOfRxa@grm;d7Db7x$;hPl|Oy8Nz=oxikyb)qKrI#hmMjhXIv{ptSen9a@Cp1OFcV;-U-=i%yKyvvC1i;4J`cX{dB&YZeZJ^hdo58e9}8P_)F@vdFT@42!a4HtT%?_TQnKdWPQGA8%wCF{SkCpNMt-rb>}IwE5-`daQyT^u7gNPvMrB9c&aO<sK`VQC^)TlH2q@<9?I?s*tM5CaUABEYZ?!zL@1-PfY)-qP-v=!kIf*yw;jV}l2ZMPo961oV@qXyx?NAxOf~#{~!?OgbbKU8-?Z`XI@$0o6g!1y_8K1r7}Z8ccBTz`=z9OC_R27iHmrMAUbdi)DBHVnEP<g$F4kDSa)ru%I9YB543ffQ|_PjDj?Q>wIxS9s$j-t3Zmh?9SOk+hga2x#LU>3}4sHJj<khnVhv@Ifmrw>)0^3n0OFDAOaym!2nC7LSe!%G%tif^)5n4lA0<$5sr$ecsb1|EqK9X?8Dr2#t2nASp4E@Nlt5Y98YgTLr9cvchB-MPZQ<wocV;E<Z&`25H5@@2p6&piMxx#Z~;IBhyesynDP{7_Kj5i!pplC`{Y8QXtX9CeOnx(`<pDzOIkSUeO{EDXyg{P>^_5w)mgC?Aqy)a67Apq3?)fNdYn|E^!u|!PO)8RYW_~HV)As_I`q8hcrb$%maFzqWg?=j+OA%U49|p-1tvZz68=#nh_dCx#*Y8^s~eTl&9_t|iOy~5h^bV4b$wcvX*5~o{Y_SSCSQe<F#`VF#*nF#T~x(Mu11Pll%kOw&kM_@NlBtjHt3{8l294LDby524p2^CB`f4WY80U*qkUDYsOK;MDR&`7g`=T-r;f7C7gi02rESG3BgsOd)#iwG;!oL%TQ=IPum};6f3y=yG_fpZfBefgrC0Qmj3{i0n4?d<^t$Z3PX4{4XtI&6^2yV5G8~Eh%4NrNJ%=~#6E)-eTUX6BHTo_(8La0|KI7lxnC{BRy`EthTY7uX{~@xgb3&NMpR)8``A!d$5D*xRlxX|tJsHqJ9Tgah?<P5CB&9^8>sNGNSNYq!7g4<d<$;5XWdg-P0S+ca7K?-l5+qnAP#jQ@;2<KQL4*dB2`(5Q5{WDo95kRvhzNiHVe-H-KqMg=V8TIz2?RWFAR!Vts1UJG!2tyckp)WBAc6!0EEES(B{Cplp<oqQ@W8<X2@oJm44^~`uqX(WNB|R2#KD9}6tPfv&_I8cb}RpOM`ksQnrg2$nZ^0G%NK5a&izK?+%DVo%=y-Jo0TFh=G6P>or6zg8yNzj5c;$FZqE|0yS*_tKl%zHKZnUm@~(3{PkS*_xg}iu@By;rl;5)t))zqsdU93XJ#k$9y^J-UJ8YgpL-Hs>AWB!8)shK=-S9oOA}J{c#gEp=iQOC~>FoT^IjtgHj7U*m<XcS!T3&a0x4aScR<CV9y|9}`J+Vw)Z^GxA{vE#|C#3NtB+_Hav=;<AE|sBKjLeD-3xN*JIT15{j2EL)c-gU#ZSPduQp#0LME3M&&SRgPtiRrDY)UABHe5uImP_R>X@$oQT$`Lq+4ftt%2aKSsg`{^?j`dPIWe+KP_I*A*iggJaUp{HBYgl-yUPn<zZ$^EpdxmgpS^OaAZ1-EsZl@#f(J0ArPuL1Va{vz)66)?XLkT(oI^`^{oH4gzM5`4Z#>|!&bcRXEgFC2sYjHFQqZ}zOthkvTZ@+ulPxut^ih0Rg9IT$NIWZN&G(LzO-<D?J!FR8om>urNb-y1s(VJ4NwoZEW@s=X&ib0(Fk{YNqO(QkK0^lcXcQffCNagIdR)?|a~@2w!CgUDU-xY}>-HeU{1tgydB@3@C@D^1{pH9F@6wq4xDzR!uBH>lPTO74va~+_%st0;??_L1vys+6MJGo&MhTGvB9<s(z=XZsb3cop+eD4$llm@==GN8UaM3?HrR&`ef*BRl+gSB@SFO^-2|jCt>&($DT$!<$8A--rrCe|&=Gw%~$8bnsj$!0Y&fXFq5)KFi;*+begR#~4ON6l|W9i~$M5$C5l^#VSr6lKbe)M+iya0eW66}0kkk@msP}-2!;`y*2PMCt}Dv{y=vC6rJBek;;@zfVDY;_$~CQhm*-GktGG98=^Q;Jsd(emkb(&BkCGNtVx>CnM4={LH+q%NtTPI|W=>ow-*!o(-rqrGT)xW_|=kwTepK04<c;cqq`_lPelpQYo$>%r4}oRnxJXV*DMk!-1jdpsT)78Mc?-Hb%xyz!Co7-2GZKwo~I=1RB8>>f{^rKyj?eC6Td)DUMw1K7vNJn>2P?<xq}cwCr%pF21b=cM9N<j>1Y|9|dT)s&i_kiDw_k+<i4&r5ybJ(#x;J(-=%+p}Grxz_j<rcxfGWX-fkJLLO~M8`>cci5h`;w;rZ>lWty$|Q3Q0zkUdT;2!Kb27FZ4=vM<{Uz_BJ{firC+V3s?VRJNO$S?l^Sq7Kky{({I=b>v-S#joqEb$Ro+NoRV8vq*f-w+^4~Hb6kaSh<X2peGxcbp`UHL6;I~yfqqCeKkt<>4|(HB#4C-aYHFBumTCwdSF3}5nuSF0_iO}=k$N;(4pd3MhMk@TZ#F+0BM^@{m=8+OllDtkj>XU^JZ|4k4RFJw+znS4bp$}bUeU^&{=J^fyJ!E98Is$RD-HB&d8N=@_zli5n9E@s42GtaM6O^(5shI-KM^EQPq8AG?;b*}WT*FGuJ^zr4R6S+4K84%md&8n6AYf5ePjpnvbojY~yinP+(>AH`ng{-^E+wK#su%AZSYyHLjzRc*)vrJ=SFMe}v$;LG*A|{nIpsfzE0YB4p`v{HrjNVUS-W|mo`k{Kv8Zf=qT-MWG++FQd2RT*(WBxuO@%i=kv!;g3sY};T-RB0TVhq~glh~zg_mhf)bEy1L925s^7&r$#&jSxIxPJ9@sh2xS*IQfBGhSYUT2J*VAdEpC5JnS%Az3|3^<X4IE(G>r9<qV9HNq<*`6+Tki!5B9G-X0jj!su9q>xB52RTp$q`}%KGMY@vOVPSow7yk~U9Ilg-E~xF<ttAMiACk=R>t#5v2GXI#-st#z<?stq+aF(JNfXkaq;jTqwMc)>QaA<RB`0>FCCqvCdGy(!#AKs!o`!xT~gJP7}wX`g9$+&kC!qi4CfR!yBrfhiwft%;{g%UfC$N;6rsG8Kp7YrBn=2B1jGSR5g11UVvYo3ec1A<IHi+2pLEO0X*)kuiyk^YvYuAbc{Re~rEBV);Vs;(>;sT-93xA#6N^W`q77@;*LyG&<Xo<<&?(pWX_>)?QRD7TP#_#&c)Yr|kA7&cN)gxD<|VONv1_C4igYpN`I9=K5zfcj{jiLAs746~M><J^=Xic!s^Y$fveD-HeeUa`W9(?+kWe%n#_>QJR7Tcqm{}x~E|k|s<9{`i$S=BK=~Uu5kLl6fM|!LiBE1m=CN@K&qA{k!#TInGq{<{&P{@UZB7@}Z{f6o0%jli9D`AkBqB1}XNl}OHIH@gkS4Y0qTkF-WNQK4Sa;KlHPh4|-ctKZTe@kYpwB?_l6`thr(bu2*+;z?~Rh{OY8Sbr={t2~NlNr?&Q>Izz+50V{`86(u4<=`JPH=JfWj|(Z&!O4pf$6Hx4h=1(4#oi?lmKv;Wu#Y*<==Qth@+v*PvrZscm0xH`}*g{!XuZL@;o@%rwKr=9jC-7kzDWWUCo=5J3kL4u=DekGwD9%QZGcJ2n`|>t}VSrl>ar>ryb{=4_%B6l!)T3y}UG_j|po-AsRf^J~85XVrw5Bu1!3(Ui0J7xH_xH;o&fuWTkRv`Q6vb`s&>InC6%dlZ(39t%1Sb9_nq_9sL9;n4F*@AFsA{0ApFl63(Fj1r7x)912w6P{09)0vk|=TCz`bQO}rNE%6?engraIH|erj2|flFnY7^m#?yS770feS6+Q}ED*n%tUyJH;UbeRG(h4#=kZBSf=yAnQdYpdpZbg%*mAR&3c1JuvzKdj?YPZOSttmfjoE}@YS?^O9)BIr)pJPcES(T;Z;bI!{H3Y#TZ!~$%DLyw#GbEw%x`IY9MN)~<V9=4An85`vQW)Mkm~bbW@f#aGdDnV8`dvb?a4`S^gh=E81PBr=G>BliP(T9;lLHE%L?Q%CIG{pdLL?y)i72-ku*QT~;ZkWd_S1?!a9}{B(nxvB?{nyIucSoYmWjr!kFQ>~-EK5A-Z4UNL`T-1tj4Kg-#gpw=>9zEO{Z4%Jd)y~le}tKNU*}C+C6#vSR=19#yk(9VW^~ZilsFy00;;`kO0#_02mgNNyGtpG$2wWIjs-W;R)AE&*P&&ArOj~5MqWBf{e@vfB*sj00GAG^FB*~m9YcuHWY+K`1tQ2wmQR7?IgU1JvcTm3F1?-_0dLbq>~;EWQqg}QV*M`D3~}xQXq8oMG6T<Q~>mc1D}e+H%MoR>U5080{}C{Q^++9$34%))&R!6cS-Wyc2!}=3HbcyQ3hSZ!&6QW0R@iOEvqbpi(rPK{%2RN7YATymcB0Mv)AUh;0x}SGG<CLchxhmsJrZpO%XKw|Ck)O`-9mn^thPib;LChz_!Pa*yy)z?;)YS4{LG}KSK|N*e?i<M*0#CxvZ`Z*PRCPG*gNNy*#n63~el;8eSXL#9KpFx{S`eUvnpM_+16%Hb1tJ|3;&3*OoxMOL}I8i$-btOIZTsMxd7x6jX9PIC|$Uzmed!EJ#6^zQ;`xWHdS;TB&4zBq&Ob)%C0@oGg&Y8uwq4tmGSojzAFkZ?8mRlbviW(Z%`}Us?+C3<9P4^|kWpM}3Q_AkCfJr~it(DBvLCN?OZvcEbHB*_bNzV3abD`D%^M`JiGfn{$0OXdD-~k#+(O&&S$d6lM!!)8<1VjLxL~g)KC3MD0SV+%dd_FkaA`V$c`wsfS6v2h_^irWABDr67$@$VpplI8L*YB3tr{3Vghdn1xY=R9UIle<UjNV!@(-!-_gH(*3JL%dRY<C3ut+RohAnnfe5w2mE(Jzr^2ocHx_eb4uYsV=<LkQai7Oq^hN@*8&-TK}oGPZqI!TdecQh%bhrvH{QryQy6NNC46GTBx0c`tuoLCoHnb_nr+(;_;kQrf*56NNase>ajlbj^VNMRnl<g?!K23V0QrUGU<7=A1v=H5sjK+#i^m-7PAyUZi03fD4~Vt7XG~(LE_zf^I?cSQyMr-zmr<`1T}7cMxgQ(6(%k-<12^tH=oFv{1nJ$So@})lN?p-=>J)R9`9T9_*VHJ|qfxDd2A9_a?TNdm7}_QyTo~=6IjVcH$VsU3ncl@p2DI<#1nP7bJGBS`*?8_YK^ifKgIb#qFMy~j($fzX5_JzV_lcz=U}+Q83B{qLrdx>)#kz($;m}I8eJl4=ek5;zjg+WFp+p%~PGTcJhT{<sGcf5IWbT7|9~m1P{Q_5?a+K>oD*=~aWgZd6Ny<b3=Zy%%#IN09UyJQRgqTqv!W7&-M))QqJ1ba#?5j2iG+Fcjfpq<2YvHHpURqR<ScqGvaZbssnps_3zXpFJtsE0q%1Pb$I}2c6%4Xc;pdBq>zB9(dHt$G7;i2VUTLLX_fE$#Brw?4Cd#M0I>#5K<=?f;whG*PPr4Je@Sh9WfgrV>rK)?-%ZEdxlJ8HvF0JQKiZ67~~Yc^1>hiLn-DlkqObHN{BaPV+AvSnOLC#fu^`bM`FgeT6fVC%mjDloNmW&SD0OhUx1tUVs5J0d@b?DJ4cBly*7=@O*u4Jm@G82wl`^6+PKdK}br<EaxV5<4gT89fTE3^%io8k)qsD-VQ68cKW^okq7UfC1SDjd0ZWm@}_jM20Fa{l@xvZsfkL-z~c*?&hrI+J?kf6h^%}TF<aq30H4|kVh)en_P<O4{{IIf7!h?SKJYvx}ln^UMvmP3*3D*9hkVGu?}keA8cnpcjIw#hbKBW-%zLwuk-wG6KgI(Q?>;8%6lOXJ#UZXjQw4%)ydo4)LZGbXEg)ym~;)VQ1HIE@k{(zW$L~8E^~<?{=bz(MBRe$+(KOCrT?G53FU&oGTyo@EUYpn#s7Q@n7>m`Bee*Ovg|p1&RZx#fDPZ}R2@2g$aBN@Lp+k~y9{I|Y<0D?i1}<#5S2j7=~EsZ3KqcSKY*AjUpj=nB3KN{=Y@340OX!k_$sZUSC7smO16(=Z<O$(Fnf-JX`=6*j&Myc>Bss>wx#1un_l0Cj#DS5Xdo^5xkY%v7egrk;T3;aDA^M^^NYzZp#r1>P<qRE42t@U&}wMX1MceCW`GAd7-(mTT3nnmqO=ZPXXn3oTh=ntn^@Ra@rTompw+0hjC3xVDs6zWArRyi9H|G9Wo2JjDu^85LFC5nt;}|@xF)Yj`x1_Ao9(D0YhQpfYq9+Mlwi370zKqR<qlikDD>=TdMn6ncC6RwejBQQU&;me9nwfP32PhbJ><hX*da!VgaYv-{?)tE+=g3$G}?#Tyaj}Dt@59!$<G487uu91AN?b#J^}&$yH%#Q*D!$3sfhO&XTzXLM|RpiEn=8X@l@kIFDc#qaXbpHLzSHnqc*15h7c-QgU0^5cY3#95v9#lUwFI*Gu-{Hshoos!r-P7b6p)b68W(ZOvV)O8dEaYg&@;qQkxTrq;$pWG)F`FtaSKeT5k1OX^HDmrg|NyC&^6rQYT0co?bhmsvS!1eBA(<f!3IFgIg6&Ku&PLJ;wXVPxpxZ1Ya>8-hj2z0j6Z8cn0974I=|jf~Sxqt|K#agSgc+TRa$$cvS%m!8W}=WBSj!{kZpZwPn5D7P0X>CI-L<aN~~(oaFNBb_!gu@z5o!CE_<D;nd3cao;$4eu+(NA+t6q?A6vPM*UAui><8X2>YgDubM>+f#N)C7(w+DL{Y^6Z2`y?$qyIhfzFR2uJ_K*Yw4Gi_xoE0ROjb|J%^O5@T**aDY8sVI)#n2k3eQ?J0WWl?@K;qEKL?SjE|B9<D|ep#syf<@!XPwV*~HFCZ5WFbs`hRAMu3$^DS;L9U5fL>#lCR+w+YWF~3z{kQf=U_u{Imt@lp=!XdWR>2%UP7-68A%&t=dC**G%o`!XPk@35C*C#M>Fmtyf>0O%u%;#;sMQ|myvCJ^jGpt#t_L3V(PK;qLQh);|GYpv1lxEJa5vqEQ4YI2+y+?DR+&GT~9x7xrEWQmyxk$lbwy;bQP1iXa)IpM9N97DS@<6~hPJ>9G==sZ0dajs&Mkt?{E29-0&Hg2#mTwh%p|{$w3b=7<X;DQaKo@MJYn+w{5QMjwb0X?h(*f39jg7xG`m2pZPB~}O6YYOaTQzl+Td(N`)MS;umsa$a#+{%r@o32g=reTFsO~6QaGH-x!p~S01$TX^@NEz(ih6c*2IzRA=z$hLpvCL{jqF258OR5(iMK_fHmKBCI2n+vg#ubX#^x*2zO;{QI~=R4tg4rPF?VGW8P31UwVy}TIKZS{vmkp*BUkm$=*e`468Fgz4c|Eor!-!EDQnv-=1nmAtEZ1aO~s@I>D*)sEfODFG|EsAccOPj8V!`d+RN#?{hN?&`|^1a>Y0FFNGFCYFiLHr#9Gz!<Yp?SAm`akuc6TzJmm`m8-%{#`U}=II#GOaOYo-*l%XP5vtL#r4%k(huP%MUAwVBSozX-o-sPhhA*F!2Wh*!dfh}@KZOGlMRnby7=Qu^bF@H21jkw4LnOJdyjjxVBnirS9AVmxDi*7dKFyIThiSflMPpkxbIl^xhE3C#I@)<@qNVg5A0(n)AIHg>AmTeH*Pv+c&?RHk&=;)tI@HW{trSsy>1)5|3N^H89%?MDTsAk-azR45&yCXfi`Ruv4kPh(|tG+=$i#j4o{+1pAXoCO(`Ak<x2Z&J?$ZNUFEF4&M9QD6FmrqH9%B0D~m5iwe>f%!8j#)!P?roXC1~<<%*%YU$uP!mZ2mI~6<Vdm0ezuIYC3zpR=ou0L9C#oil&9QE)bC6<*jJ#rvlyA$b^%}e6es?Vf+MaF3ji_4tI!=ir*)3TR%|4@z$DRH=2dW+OEZIG_V-CX1<fB3m)YfONdl41OI2C3vQXJnxl5?DKK_<Fo*#cn<=fBP4?Lj@jd?`C6o9zROPVv`@LWA!uUVa!Aw11@VD>pv@^xRhIJ~7Ho-$5+b)ExW>_}OJ$2g_5w2$gsX9UdVl%te&ZU%wUiL@dYBy8i=3+*N|>J7Qms!!hf*HGOb{;=;#R!xi)n8+&082}4P+}C(&2cB}xnX%?7+tx0r5nz|ZoeJQn>V)Oy@k8p;{Gym?+MS)cc2|&4IqzYP;<g#5BV;dbI-sskexrK^@%mI(t=eP*r(#(9E2}}km^<TB$%c4c8>jSBz;A>o*N3XPoF|1sACE7r5LhQ9ayl{L_3?RkT&qxcnl~LjNq{Ih3Hj=e@SRu5S+o`WQ){5`u=;0BXhM&`x`@#kyw>w^+9Teld0&o$#L#Sqyi%IvH!7popc=6)ArsC?j=kQ~Oi6Op<ts*_WS<9DKU4Pr3mB=OEEWmzymANBH^~Q2_=IYcqp_!t267_4o1D;;snj+rGr2^uDV}b499hTTgM1<L4wVKIQ{Y1^wj;IN@fT9UxZ=DbdiyM{noy8|3)Tg5_<}7l&kh=0aQ92pj>PF}*S=Kf<=5QLaYydKP2r%5U<rTCj<`t3h;dNgHO*qcRt5LYl0xu+AcStbXlX&MNKi#)njRS7np8bZMjRtNj=4ZJL8P?tDb>_mtlyoN7lBGMqlyryxG9}{V8AiZetAN3XM%HKerECCFw{`vqaBVq*hR+j-bb_Xyug2f;TLvoPJAI-9_H!s4fZf+!)ARyM#YyEH(h+YGA8UGChsMxlp&f#qe|B`Bo&|s!FuRw3?WGvlO#Y|F^M?1CXiJaG_7%}uEwSX3u(YSlJrmmLKZSn=(lPke^;%1IhHvPiAcbJuq%|rXADis=||Dk0&f*}EmU(u+@9mUT?QgD%0w1VMK?bhc!#lv;TlW-K^Nn{B~$VKDnGVASy(x_F?<hbackZHs@m(nXv70v_!q(Jl}li2TgV7C23$%eT0`O&4OwbB0O{no5N#F*km@0V+ubyX{t6TozXA=iv~+2_7(xQlQV1*xq}M19w<`mJl6waz7gIK*{!evu0f`VC7@7v3ZRfYQBQ)^>rSg0D{MZ<T!h2;L*rC*-%^4Q3*OiQImaW=_EjJH75?o2pi_9qDcvhSf%?1<tgf`-5LRFA?er=Kg1ZQAs+fui9(x2)U11%$MwQXGNfnGxbpo6`gI)j@ca--wa2B<AAMRy%D+S0^pwSrr`_847kbvP6Ni#mKGz`CZe$R0uFYi}1oq)Ikeb2ZTeFw-MV^e!MN(qmd9-f^TL(^>ggX}`RaAYBW_Fp^Y9P(z>BAW!}~NsC0kn2VQ~V)+3-DmN+vP?1)01%I(yQ6N^}Y#ETz+Isy_fs<JYm8D(~wfTL0^RDtBcNV;3a84qZ@9Eq$-<@y9Z}{>+kJFoDoP0~_2?Bsxk@dGNBW_CvJ^gTZ^Qxg6qd2ji>C0+mV5KFAtcoI`(@d2k80w@)O=`rO@p^S6VFxjH)kWk`^7QcAF-U?=ke}olXc~$|zPCjuV@BK4cn?ymHF*uzQq}!DO!O|Pm%(y-PTVi)ni}mD&I1#(kZ|Pjl&Eq1=jvU{{8nU|<>UqWlYu84CY4s+<B{d)p;k)$2RFTC9ixl~t%8B4_w_qQ@0}&0&@e&8@pNboQaG^T3E_`hteQ)9-fr%-LZD$oQ+M9N*VQC=y8)zBN=oKy{@k@O?S`##f9CR-yB4&Sc;PiARfBw*pM6zmiKzX940=TK=S2MpTG!yUK?D{i*+zT(Vq&yJ%9K(X><(Ofo&NNV2P!rg;+<gD@zUsP6sE2i`RP@|p8rB~X-kxvd5%p8pjk_W;o;tn{`q(HE=bdFo9wcYY5-Kz2DCqOBhd?C3v9^Q1OP%4LkigBg)BR@Pl!Z%O5k6UKkVdJDztTzwEAPowUp-lKml?HAI~{Q*@@IF9Vz=JDNCoaXM;Dt8>q0sgLm12;etN#wYjWP(GDnA9Nz>c^_=MOM4U~jgR=rzp_>&j`TIDl4`IUSp4$@YP7B{DiY6-zzEHv0)xPUh=q`+kN8_7k`f25lHjNx~9f+=$0mF7XW1vJF5eu`6R?t?#hA0IxaS2E(9=ntJVrZoRA8`PYdRkdF@uV~$T247V-V<JJR(hfKtGOjz`7iQzc}{|@)gIo_R_ss(d@i&<%_!x-vp>DpzO2(#AWs!HNql>MIY9HSZ9YTdg8aAUH=lLJqlJPt(A_AwGw~>^2^LA-twyoF<jda4(ugZ+Y0SAbg@QyYX)hvY1kJ(Oo<#iZ18rv5r~jg0)(93n-l(NH3tE$=PY;VNs}sbIEXW+EbbiLP_SDo%ZaUw2BQ7VPL5|x9FVOx=OsA(sOOwD3IYW%oWo>FS$kQ+aqk!%sa#CFWLzJ`43rH=YKltTJEEj?`VGiw@RQGh7D0Bs9U-@96JbC5XZ3~FDW<HSu*7(XtJ<tD4Yq$>`gc6X80GpaoG>T9O!>r2;;-CY4I5jTG5&V#%U?Vw!0g$A84Lzk|NOrq)HP9_37V1^@%pNM$g5ha1g~gO;9yN{Ae~JRuCu~;W4)*_J*d+j2t3GegAN+s>VX51fFinygZmB@m)+EHR4~)kCIR8u8URw5`-EtSTHnn3XiYU9`;J7ThT){%mfNA7wk>z|<@>Y%|OqLPL3cuyXuNx1Wpq5$y&$7SPh;9%N`7hUD&iuxM_CM;1X;t2UsIwq7fPBi#PtLt`9z<By+|=?LSu2b4n`>iYBX~7R^B7I{4AZoh*>$uXg5Neke4)^1+RXZ%$B_d*(_?f>W_oe^`tN!v17{tmEmi$9%L7U7{I|inb^Qai&bopTH+I)*vi={*4As_H$hMEVBcNjf@;p{#T>z~%EgA6fWMCT`7Bf5W5-#ovR1!CU9-7M8&Q}yhTOCTnkL)f{Uj6=odw@3-)1ZlAMgvn-q26FJjGaH!3$*#j2k`+&*abNAJ{xjr);C2b0AyI%tJYt$fb3!2%7#<{ki$&EzJ!?0Q36z+8o)+37qfX9{__-ye01UZbGvfcZZj+v4pk^<(GlHM>Z5<Z<Yk`>11PH}IySFVrZB3uTVD^v2=UhE4Z0ANDqBKus+ddVuXT81O7rFGmi>vuF~NpPR3AY%8fFAe<Ky1$2b#a>MT7EMpwTIo7-X$4DoGxlKg`2@>}hZXfWnTb{@aLiS4K*WV9e25Ym#-n6eKr{Mx}|)SPohYs5Zxe2F5PWp}Gl6-Olb0Am3&1?BKhu1hNod-cjDj0lXT92RIfVsC5XBZHG*o-$&Y~ccK|^1EElRgq4M+fmc~j+<LyH51f_L!k>zTM&y%k<iH{$2dJr2HS9nWN^ubiDQMQ$VBxsq;M2PWW>j0q$Na%`L&1pbWZ>E5JIYSnjRs`jv?OsJ$%QyC$`Yr?BF0d_@uyRAx*q>*6Q=tC`zA^!n26t={#42?h(~Gmx*2ifyBQE8$x>>$V&kQxmc7j9UwVhZit$I!+Me8#cv2u7cV0~d($d|t7Qh}S6U-G<jz*|PcwTmsZT$GhG@NbDcxf;!b`w!wo@XZnp7I%8O?C?ces#Tws{Qq<HKVFbGm}0D3g3LoQO6ylGu)Bk?cYiB+QQiaY_il~`^RDT_|rXK<D0uP?E}$kV7=|48X6RTny%>dg+`>grs=_M_wHJrw=Z1g18o}j23G40tZnOWLxz`YFWOZlq<~2rvo^564kKE8EFV@LNci=ta~(#cAqRLZlWU*>>hDRwLIVt#bo@tm&e@a`F%}wLu!QK0aN~Y==13IW$kk?tQ}inf*Ck5RMz>}dp^%({{l0e5p1A54T9OPZ+EGHnO_=v5Xi-Jy|4Eff9jGR2MQ0@}6m&WV@fY^sa3+;|j&s0^)Y(zl7zjHvUfIlFmaGc-RYycHi;W2NO)UUB=jfix(d2w9yG^uXvb{nS6rYnDWpp>b`&p>nUDg|d1A~w93`Co^5=7;~O9&$SnDJE^W~kL>LJu?r+8rY9jIqeJ<Xyon4${0hciBZYhF)NnCp;ILFM!bqrixr(xudl~k%UWI%pN2ABGz5Ny&lyw#iq*btUUn3k7=#8y27zY@@R|;KKUVt*>%SimOXJ5bhv1C2@3Fub;j%KypMy>wqy;^^1CEE0LD;1JM?MmW8LsgV{s1FO8i}9H?==@_*B1$xZ>M~(&W8>3Xo&#X^dd6lO~bh!|8jace!y61+3}dZ`?qWTqa|J0b3WQ<9WY1LmV~a@Dds{GMyc0vuT);!Ez-tAnP16^ge`EP#RD!fZ5c0%+iI3?9xR}A!q!_%|*$_!j?=?lCPDH>y#8!`oRr?Ob`$ViqVfd>zu2GiaGxk+eNyy;XEY@)USiOAAk`x)t+-32+<jpuvWXv?wQW8?SerFF;>*XV?(*IpEfN%jZn5n1q-BJ>6$VnBSaz2Ye^keJ`zFqJC+OvkOfyi@UT%Nl<TpRYm8W706q-NQobbbWyVy~WpatlJ@H7&HK_es56~ZN6*ZH3S-EsZ{F!ml)N_<{r{)BITZCGnXKv%wEf<`Ta!LHe%{U{4DOvmDHl#St%%>7Y@s1k>qmUBxj-;usGTt1DsX6DE>9InCw6JAilmX2D(+M7W#~FqDlV)t_HsbL+!#5R#F>>!@Q1{q7uxk+qkD1eri_sWkPKOZ|$jgNDj0weOfNJD_-$hA;7Oqy~uoX@rPXkla%frno-xSV&3+)(C2GdwqqZz0=6t=~sQh3LZLoaJ0dyGR|?ZJaBmZnOnnF}msOe^AaWSO>7F{>7}xWd%(upe5T=REt>Ux$q8Snzdag)A*{5DAY^%tO5PX?gNJ;4PKQE5&O%-XA`ZQqs-pWEPI)10d)}LwkL}r;<<JcR!h%VI4LAK*=xi!-^BYX881~I1Md(8_L?%o!yZ1fntK5pG@R~BHD<NTC5b){Jqhh{+gj#6$5i_9#Ced#zen^z}@qge3C@!(S6-4t;HGI1DR2rQTKxCbiWKgS5Vg9k4pIj)*S3TdG%R$uo@aPoh%em?{~fdAJoY3EHGFdIvBuQ${38q+5P40BzzKl9)M}Ng6+~grbpFG&pb2xQVED*db0v8e;;nZ4n8aD!APM~zqJ1TS%}0I<mvJWO=C0COUWf2dUR!9Jv$LDxG_d3KpB#Q8cZK|y(huFkVd9znOmcfAWgtZalH-5GbnTp%3AU}G=8qw<Ag<>M{LE(d6{U%IOK{JXDiJh7NkCC#aW}@K0<=04+wL~QdoUqnHn*F8#wC0^N%qi0n-P`M2*Gl-y81jPV$w{)RTq;F4l1?z$iz8)d+|4NIqtIA6v!Th*$Z!^h_81M!j496zNYAcE^Ad|K+*>6H&CcHOQ$Z9MpXqk4@7a8mcQVi7@hEg)GEX^^6JR<LWnJMPFhACh+X|HGTWY`tn1-!XuF#ES+h4>>p*rh}fEF8xTf!ecQ%iNr!3f`lu$d;saKCLZIzcT{hi=7?5;bRz?js+0x&-x;u>$w(}XVRD@Au?5ISN`F>gpQ6N(Xr3D_j6k5>^*KdHt*<#ePI0&9S;Am8*BwT{Pf}toe#Oy2D6UfWfs$Pvna4h56DhT;XdNETm1B}tGG?MWJH^moA8_m{)R9Tt*HlA6@LrZxC!RmjRtUmtBAa}MFWOkeoik5fNhI^uaL%6=Ww82=VloXGRd)A`q&YkzaZPyC<+li#GVL}km2_27BWvwYv0J}UL6B1PI7ZQ5>hMnOR;c=l07Bq+#ZNjQU#$uen^o<i21eJ%OXo{#)E9)#(<aM+v^=0@%a(7`aGueIHf>DPNa=F0;&=(2Bd{M(wS>pP`Hx?3Nf4ReacH94{&t6y5iol~S6!V8qMujR!X93UYF8RSK4LDAn^j}0NV#%cdI7dFKfR-_8hKKuPcwgi?A8<fW919RpBWDoe6lkEh3U}Y2L4ic2z66&`c9#Ck6z{KQW$xkm5a>K3;8`TZi?#)RoD_nduvLP~Ov7S0AC<dKi~&9t->~B8^hGVBpxCeUyps3W4ZGwWilDowjGt&2_5LlR-TVzKy?VEbGO6Y*+_&z7ZSE;{^Jp=HAmuGsf>`JCq>xrYa3WG@OAZd+p&_hET$phhRYdQaPh)C+wDF-O_S@zt151Nt@!v>V(PQEeMH-qOCn};_G!%ZL=cE_WvOt~#3^51_`lg!So-xlG{&%=}bY33eq{Y>2R1^Eo;LEKK^I8sk#iM(ZZdmH{?m<T@Z_-e}<WRrF{5^O%g4wP_U}dBB+N&ol&h&X|=8i5L@pJX{+{QZ*`g|VWth<p}+kxDPLXqH~9;l^1WhxnXC96cTe5GXAKo-;PN<3POzha|wR8+I>GnE`jQ2R=#P|=KNhOOUKY)g+QPl^D-<rod1LVzVJ98pnPS0MSj5e8R~eK_S@NL;gRJ-a^9Tac^~+s_CK!W}+vCej>oYJ+7qb7l}}(<dXYp|js4e9??zm{66L*%<P-Ui5+{`#L9Y+s7G%;hoq1;)Z_z=`Fj7?uYdE;ge*V)CGIg9KBb`CWp5)7$E3XU78uiOC3it{!v@EJa$7bR<Y%Za^A-Ulaq$QNIx>YsAv+~!kwp_4dBieS|xkySL+vm;Hoy2?)&D+NnvcO0rKOeX_5qT1u`mVL8fR^XHy)lOBi;vkGDM9rpzobYM^FSUfxffSn~sI(N~!JA;9z$F{<U0;D{X2y-?GwrEDU2zevg&>Lc<D?m1wY9oXFqB*LJhX<wogIPgV7uV_~AeYp};EqzJuuDB)HsMts6O^zMqu;w4gc1f_gT>s?XDnf2RV>MOh@vV0a-s=vw{J9%gILgunZ5j5D(kZDYpyvkw4VsulMQ|h7Y{Je3vw{!8SnhH{0!TvAq%K8WLqosQj#$=Axgb}b6A~|??ENC_yU2<jdmu`x?2=8BMPcEVxJ|NdMouqJObK5O)+p7@W-V5OfAwEY3rS8*<pVS;C-dE^MH^aOWjw)NS(}FSC<7(IS257liP=&gpnoFsYdE86h=-G;v@H$n$rvkv1|LVlE-mJu8~&3MT<IYo>eBHwLC^p|K#X97dL?D(AFC1#3;4WyG}$gT{m*qgn-8w%yUm5bV+qF*HvgHTx*HQYJNH^j(`drueA8%BE<{CB3fNZgN(D8n*mqrYLn_XPgDiZP*0u;#D~7zp#@qU;4OT9w7gXckLur)gJU3Mo4PxB<GD{x(WziO1<sEG3q3*J<53FH5wFpZX0<WuZyL<%O9@fBqp5ey8?Q2xNNE6};BV`02ikBX_lAUt|88KNN2rj!wTR=;-ad5!@$fC$f<9J5m@FtRfqfa#aY~u<CWp`#;$|S?|3QvdijrgdN_}a9sT^4n=)Q?58|H7=%;#lQ$`R{dME@xBF%;=CO7J)Ng*^uBCjUwml21KUCx>M|$I|5x}hSO8|f1wFS9uVcyprJ0%g`hPqZr8^nXv`rPFZiYl!?vi(Ke&4M_r0Jm#f9O%=R>kAb)1%mS-c)tk6<F*W!F?FkhrKqvl>b&F3D*`g)aW~Kq$5XI1Y3xle7iL3FV=V=6?$sRp`46Dv&k_XTq+#*aryvy|$0UXcfo{8t&!5A9w*#;KI~d{p@^<g>S!;Bec_B4edEq84kQ}2O6qC<VSg0uo1xrD|<F<g7ah9qf69KWE20zgmNYRF+#v`<eej|(UUCm79?@Szv2Sx-tfJ(S%LBWv{hr2&-RAPoKpOb2BCwq*B6ZTc;QDwAh531gJUx;-Q9Xm$hec%SdxtG;?j+lEk(eslo^~G`DmEf*-tU;`Zlq#911#W$!)3E_9WNq>ONb{RAU6}0_oAQ)}cUiRFI{(t9f3ikh<!$$}1%M&lyDEd!9OlKQ83l?@0G9nC0*xO)9EWpjIgpX&MzUFnL6Mg;xiIRUZbVfObJgx(0$7f^Ro{s#9;PkZ!*N1Tyx_V--{x5{ena4eoY|u7E3P=I~%T`agDvfzm{Ui~_9$2GCNYqP&R7u&s+DKw11q^O&?wPQ57V{Sd9xNGPm6+brBgJk1lTJUrxZG<=z&{H&NEs$DnSp>gp3nY25bJe`^Rz05t3c_xuDdrt;08o<K{X}KHvc4DL%(k?g1fl=rT3|>U)tVf_GAN1+a(ko)%zbK)>q2X6W$Ft<S{DZhRI=mQgSdlHz6m})QIS8Mr_G7-LY7I$UG3pVxigyEVfI793y34pZGp9NCF;N`5RTC5JT{H!<1tZOyFpP?V7Kv)LwN=!JT}S@DVh!7nQM9V8&nwurh_`VCN?G~7R}=UH4x{j(X<Wa{ka^Oe=Tw&I=A}3HV&1+<#&{Dck$6#5<(|KNK77VVCr`gxqOhG$1g5*>7ubP~2@x&v1(3A8I%xs)kruJyzdU8ZK-9MsGSHfqdbk1Q#m}X%cE9VWvA_rm)0)A`<Q2t?Q?uPv;A-1(@QhCkL#w{$Q7krlF1`t+OAfxHDdqge5}Dc~Wsq*CTdbnYJ)bwJ-#B?`ADfc&FyGO`G6Om={QT$TfP#PCl?E-N0)9wxD5%%z>2<ZXt@f#0dAL(ZrV5cklLp-q1O}zKPu-K+FOcDrEo?w~@I1V~SGi3x*2oS)sf9~P*-M~9q+^Prib5YkDaXMAr?qJ=XZr`bV%aW7I=o4<hsC~3`bY@UCP!&}YkOT8QYOh1mXp1PHUng}Fv_*Uq9d(q>UguhLdMvHil1DF5zCKd|K{lsCc}qn`iSTvPni!jdpW0<LX$NQDSoBDVKz2svv{dV1NTA+{D)*3=3^1ygKGF6b(_a}@obF41VagH>LWY`jh?*zZ(EytbsS5J?nmbIl{q}&KAFc@#a-a@N?>sl`zUh^z*lM^GkqKYh;Mvm0fqx6SbCJ-i2Qf_JD&&SaJKq>(MNmUX%-R)JZ3wOpz3t^mItY~uG}OytfL&qo1(WFLwWJJ-}lOcgj}5>2Bt7!(ydS@=QUy`mAr5s#4ZSTd^5QPipyf&uWf1Mo@Aij`k)QJn!|$$C9>P2rUy|oSbLjp+h(4DTnk1=DThS{ydeY#ejV@1Z9fnt@Ic%yHbhD@Ff=<q?n0EE<Ge3oGZx41k#fN*oJb-1JJp!Y>xRz0XR*~PIkTc1;v~)S(|U^`V!jZp_HO#-B|7a95%s8*Ip<Scf4fs`u`u3%6pd3KC1#aRx@tzUbVW1*B|SjcG$k&g$784_`Zq3&Sm$&GfFyz_FOEugiiHJfCN*>8OAB9ddJ=NXL$$60MFz4<5=-)wE2xL<KPQqH!c_>QoiW>XFrU{%B?mwZyd~`fX}-_3hFp#dt4eDdb-2tijH$-_9`Gedekg-uz5gHZ<<IWi@kpJwX{`aWO5>XClP{S2<EU&U{Q=dBJzuhrpH>pOV>#W^%Ln41I40Un2(w}({pW#*GXi!*2A8%#eIj9Im`Qo*WZmjsX`?yOM5KlwIW~DU2xlZ+>X+ZagG@r0?#9wMeXAyX%)guFBumI(*mUkei5x~4X()KYVgi-bWsMH1#E}M%N*-YJo228Sf>-zi_#D90RsQ4DROh19HRXP_a5%Klj~Eg|Hkl7Rq~V03_j*x$2SsIcY*a{hBygPs4v%~n>bd7APax(cEGoUD4bKocVTPD<ZT=2MCcX^|P(Pz=^1!S^M2x~iFFRy3r)JEY{rel67&N19p%>xRW9hk)v%15*uUU%{dElONrm*rG0_C)&mcM;FJJ7plFLD~bS)!Sj7@FfR*V=bcT0EYk<GzdD6rn9{W!eD1p9wWxPRP@Xm!*8g;p`sD5`B5Mxf=wbz=^kd&1}3xCyv$OOEkaxAE>NHE4{$;<yQ8hA#}C19)qZz%$#w9B0D1TbNN$JZ%S2xErZ<Bp0-+%KTT#!+_%Axme^LoWwI;aXHkl=uoh_2V}yRrf4?gvG>inf>m|1LiQ0_3Wq2GE0OIuxq^T@;Gse}E^BJ>MTiTo(3N|yqd?bMYqI*y0Oonomvdu87-4MkXtYrCx2~JA13V0(#ptms{?DyfZE00Z1(@XeWHQr;Ay@prSo9p{EQ2&!1+V%6`L6nAv0oo4Ybg$<=sOtp)!vU~NsekwWsq)tj$V$C689#vo{>%#A7jNgdz0I-ecbta<$&jkPX*@c~8)ANQ4A#k$GSuk3g!7v1<zn-)an;tRAR6M0($@UXlxfEEH2Z@vCQXJw^Zz(>TtR^bW-j8R10mvv7X-(-##86VNP%2jwND#Cls=u#Z-L(zEIv@>nR#bG;}B+v0M=}H&G-d!jg?O|N_J1WIo@|j%>-a=2W!*UT|uK^Fl+jmn)UJ;1Ox>~3fHWIbD_Fgw+;1$rlNQ3+=p~~(l~xDdDfc>-~`-SdJ8u#p!_q~C<9n-Q-f=A-F{zxodV`5C^Cr${*O7a+*4Khp%EV~FO((sHzO9uWqC{XXL#2VO2~qJ-A66N474TpaKc8g_jbIQ6DbS?hH9WInageMO|nitHeSXEGy4G}6#;OHEW{If66|@c%>;g*_7sUB#*h+359AX#bBv@5CMy_0mh?V@LG5(vllk)^tR%5K+E4h76jisk>~MFwmYCPT2zWt5rcbg*MT{FvpE)61sl=`+Bhl{f=)T)EI!a$kT_?V9pFk7!B;5_dF-rl*e37b>_Vf%mn?-LHa6=EFwWyAVTu2h&GOUPd;}AtY!Bd0rgn}wTmRrI2Eaj-=(HRRO-Er0)joj0i0!tA}ad&&ruhlTk;gOrJG3O;2bW}+N+6EdUj5)@{S!r=@WMU^K#+g$emq-aYHcHcg>aTYmuF8>`3^FBQ3GCG$f+6imN+EqTr}^eIQvagww1YG5R;vw#z8}WEh&o+JJi>2Un(Fl+Ol}!qJ21?|o-?c=w)Cyr>9bnlUm1N5)6c+ywCRZetgf1*CR9zc=HpGYI#3feWR+SGD!?w0c$c>GcS0qJg4^^jXfe6vuSCN^eQi7_#O!$1LrBk1L%C;mToO+b7NicQgF;5iPor7v>*Yg&6N@{SgxUeOx|?xRC4>hXvA6PwI9aMSLY0&2u0tq^+!~8v$fM;leh3X14I3#-fqL<Gp;dB@GA)VToS-k87Ihk{C-dV3G*W8;l2<n+IY5RLsMsyFUNw`0qNZd&6OI>gc5th^0TD3mYLFs_rr8|(-Uk9nL*3YBJc-R^y#R1vxe~(3FdN~i7_UT%{N$<YQRdYxQ{!HCJI^1cw5=q5&{2{Jp_ckCAxJH(L;cu|QxcU<a<vTo%k7AN1yo?tT5}W@#UW(NA%Qk={Fskr6k=*dgAffDor2pPv0!<AIJ9-XW+6Kgfl%6ez=RG$4AG=jh>^-d6G>4gyBIlx>Z*mxPY%RT&l!HYIE%ON=?8%}Sr(zSU}Jz$qYKp^3U6cWCA}njy<QAW122nc5JtsEE)%b<i$H%(@5^8k-}!%NpMXS89|3ZlIlC;Sp;+`)FO8PCQI5D6w!4yH&}D=uR39XLXXMp%swPJ^b{%4QQEW|05jvVWQWk^THaJ4^vb^KGBPWL+z7rac$$L-Cn;;wNW0^f!mJn{yRLe2L5X{3WWCRwXBc1+uzEQMU?F*79Y>5m0mGW<Llip)jG7{1{+t3FL5kKBWsB{k!NPzkgM0zc?My+MQu6S7PYy9zZ@4Tl_PPiRz?aRV9+71PwFSufTUC8?Y<rJBHt^f~_wtFb7<fTy4kRUPnz56^mQmcY}zOIAGv_<fGLYQX-Yhp`uf;te$9Mq>7qpe7h#1@==UC@NyUS+1jVJIS*pC5qcoO|F#aX3M)fN1`)J!ugx_Jbxc)9GEf=i9u9z3HkPH6|6x=}@>;_zBYhzEcTLucrbcgn3<kQ-(aWWG4|e6-@Ohl10FH#^s)z1;k~QE7bdOxasvj@9niONb_u(5^6o&f}(MT|F!$Cq0ASgek@WxT}A*{Cl?N$)&#9sM~2-(fRE=WRpJw`b!XABJ{!6Gi{Hew%GymAp~3znhe5?fTp5nP258H)jl|}5dDtpB`)-@1uYMyv#}E{|+Qwhz*Il#Cj5^fSx|faKKRq6`cCxkG+jzuPr`e`bcRDHR{A?)?f?T_8@9nvJW|ew3%JZ)s8=oAT#jJX&$(x!-N`aEli&lzFC?@G6Nz!4ph?509z{UvV>aaD5I-uXJ99Av^m5C6hy{KA7Z^!_=O?Ed}B<&-_k{uJE3C=xse2~D<?f0GT9K>nu*bNzj@Bv%5^ro2B<q-wx#v0*QPao@KFy<A~K=TG0KEX9L#~cWC54z@Az7)!QY`zB+oki@AbbYkzhB#;qjpX1$WQtNpr7<0&s+WJ<HT6g2MNhVXQ+SbDlrkSWu`49y-0doL(Qf~V_H{uNSUZpL=K0<X+L;hUM88JYRV#)iM0asH(u#d1*r#)!Z~xiapcfJrh?qwACXF{bjBR%7qf1CvQVH03mPu+qhE#ki)#iq{cWQ@fQ-y&=kiX;;aLhqCh0PNlK_MfFmx&%spx#h^>S3s#siKHIwAWqJc1x{|vu{3Aa?3~*IQRv#Syl$XY=Ph5THD?uH^r4hM#qG3j5QE5?w2H#;R=LGg9mOVnhOM{-XDss?V^HXj-$8C;HC-C2-BQ^j7ok!2fi~2@VWo~>NpOq3cBleJQ>bD3!#x59NZXn1*0OYTGI>nilhDcOnScgn}-MoaV1nh-Y11QA|8be>wl2ITH9nfm^6zIXpVqv$nqA4PYci#Dl=R)iEch*BYs^*l62`1?Rw*<m`#Q7;AT0cDI5K2e=7+=od2xm>FRye>9N05S2}wyE|h8f#E8=I9MH}8MvQ$GLvxA8@#)XZO3Pji65;+eriM0%4V*FQmzwB{qfg)ns}k!(JRtqVrmKZuz>#tftck7G$zhtD3Q0WDYt;19w5_pc1VQ@*6a286mNIQ_<+vcKrIYKvpV?OH0Rs~>-hJY~fb4k{3rlQ~?q3|8$<v3)ZN7^q#+*@dBnU6`=^=)?_A&6edZD`nw-igM0HZ0{0MDmOWdbVR6T{8T+KPZ{2e!OH$~O6$S;dx1veQU!c9XinnCB)12tcM(sxFwZW8fhp-h3KTAm0!*p|jn)%yJP*{Nu?lhfKx4mNUS;WYxY>LS~xaASm>H3N=1VYt0az4Ax?IV7}{SE@<v%VvjfRq+}fKV{-IIxa^EO(VrIvI_qM@DF{S}<<M|+ZCn(fg>uG^lm`azH+p%Jag%g@8Io<8KZ~k=3pl=_4-_as6nqjZ;fd$VsuQmqxm5xH7jkpu4eZPpClX0O3}}C#MX|20c)lcTM;&!o=pWIAJ~d}4%r49Mts8>ft5aa4!=o$yOlk_gAtZyu8Y00n{Uu!TX=h#aYS(-6G=sYp!&7NElJH(*TO?i2L{?w&MRd3~8y^-0t_)dqjw)`B#rttBaCHDoTdn{tkOP=OR(j#)YqC`iOpD_0?RKph--PCx0pN!?0I{p0B_zYc`4qS~$;3k~qMW9Fo1qn~2;pfNl@4T>A&vb%clRF_?tc;?h-8~Hw*S>uAPJZGahDg)fPyB#bQ34IUeC6SXQDrV?b~ZOsM=BM56tNvtxNL<c<+U+zbcS(>vP|VUa74F(9Dg8&INP{0~yL@t~*$Krk8Hz82Ff!q;cfG!0i6=kY9NaKROlHL<$1InWsRrt<B!>+Yf*=W*t2ytmKlVCv|U`HLXd74S3xnYXKj+*BX-)Ib#sh>iJO!Tf8^4sjK_6>;&*)P<38%_R}UNNY16!1NBl^5^ktm&}wyqT-=@v-9M5tAhtOvw+v)!h3wA&+x6WrD{jvk)UR4ZoBI+A+Q%_Q$!|~7NwcjLmStwubgFl3^ZVnnwl+AY;|>H5jerscr{@J85(SHOt|PgzR^_aKYkdyZU&Vu)0<+R|>ZepPtOkov5c+ju2wI9I5autMyR7?XJ93r;vPBLiFG*Mub!10$w|xAU3KsO;+iyVV;1OsrXHjUc5q4p$ebk$9e%^H9-4p`bOAvefHG73=Kn8xEWBib5m}fcdl3xl-E!_O5fns$Iw1RXuJxHo5@9sjhA*r(lTA(~<Ai!d^S?(b@wl13$KhdzHqb+o9Gu{~$w6?z83{J5eoKbQV+75~|G$jiL2FrmF&avB<&yztdW2YRKU`!O6TZQaTCn@LyHRAEv6~U4m-Pq(Htc!325oo~&QyAThqV~T`0yUoKh;WNuwix_zW^}B~(8kmQ6|1vLz!{M=_8B5EQzDk*S7I7^9baN|yUQPl)B-u06J+im>X0hci$wsvKs8K&1nq5BN0;IXDI<#^JcpkL8V<v>0!65pNtFEUnU+}5D6TRpTz`UljZSss)Gvbt+UdU*DM?cxuS7>t@G@!>tmdVT_q&@n2Dy#h>W=@h(V?!jCaTv)s|w5a81Sx8xv>{ei*rX@SQ_4$5@=u9QD>nVQceNyf2My0fuy_i+$7bCI8Do>A=4#un+TpAh~q!-8?<I4?iQ<Aj<|rU5zZj}WDJr}5;ptnHV^O+2wN?t^8o!YgN92A@JDj;M^<CnCzvOcgY#qy#Dz!yVZRO>=h4d@q$)(lxHt>8(&dNJC3-YBfeZlpvPG;Pl7Z0%7V5I-Uq*Eqm%z>})n2XVmjD=5%ZY3jH!Er2UyEGXpM7B9{S#h0u?qvG@{7%B7g=Z#IdXr2$VX-lS!G<ZwE<5a0UE>9gA49%hFUq!@Wr9<_cdc)oK0B*x8>Icl;uNib?K3v04p)z(8VVGo)%l?ZTh4Tb#fi>by3GS#<=p|2lG}!sY!_V7;Ee#LJ{2praUI)RI3(?2C_aq6bJ%=0o2J<{7>C4#)N~f0!RsSJTo<2SK2VCL)Zqc^vjGqS4n|$@V{5HkCFp9;(Xm2Nqx*DCn4rv)u;YxcGz9QJz0hI4ELL`CpYEmLw+{-lJs$Fr{fQKrXv!B<|~0yzrcce_h4-Hg&lZ_mA>&rwnI&QF*NAi2DmoV5U}$aKpwbdW`T?=mGN+tED|y;Yu+xVSf8U4;e6qp0{mo<XNVpX<itoNX{c2XP@$e?2!+E%J*8UOBv2?7huj>9nTcLXQ1|HLgVkBUBax<B?8IIqDOggL(?0J+2Jv7HV-JH?eUgi})9|dk<UG{lSv|CkW3askQ-TKyEyW{;JKQxm{lEM;Y88M&holDVY{3PAv=$UC)sEo@jD%i}gA*gx5qyxI(47*zagdPoUL5na2+B|EH*V7%7yU3*dug2#uRY1Gted?^DZW021`(HzC3oFh{?nTJ{xkYcbg#Kpj{Yz8;@|3fX~k-TT^F`K=HbmH6|O^O?9^33+Tg_N{ePM4DOfvETmX6XR1czS&bUb6lMVk?R3U}O<c<5MY|9fVSoZirT#x{nPe2nmY0Hy#f(jQvYK#C*q@z>PboG|BfX4bore#DRUd!g_^dH$}^x`T+H#?cUgyPs87?Q{<X#Nq_`5;2q+|PIV1k_7Jg9OLb{$0KaSLpaz7~ZkW#{e`q1b=K?T(LiAAWCH2ReD12tS?nqyn8y6x+6q|#PnVEo8Qt(93m37uf`@TR&tKF80JC7KCH23llC{82vjpGO~z1Q6UJ30v|)*q^K7#r(td6<q_!;pxevkQiDsUTL=PM`6>=Es?(+{v3WRvBUkZQ82ULzisifhvb}8ztnc0uR%1uVXLGC16b|dZoIGF9cSE4%_sqqOE>@Iq!9pC)ds$aOnmJqQ9*&$zsRKU)u6;e+iLs7mrwL0jlTAGcw$W5qP{7o^ned3b>kyJ7*g6%iI#D+9w8Zh6Y>%ha;-~ljTeZ^a7`>2{9H7Wtvb!(O;x^rOU!Vn9thhpgV1N!2479LVYRzC5yP|x3sF{D!5hP+E@NSNWtJnr7XKslPYon6<OR^x&TFlg3*nOpDfU5Qx%pGz#bDx|<K&=KXBomizaYy6Lcy~47^#bU3qo1tU*5X3iCe<GJPnP#|#VorqpQcw6V(It`&5EWu?_YoY0>8S|e>*`f0QC7l9-u(J%v)My#ezC;)WR{%G_RB&1;VXrOj7=b|&g8Q1J|ycxD@IfE`w%FGUtMN{Iv5g$?LO0O$HeO3A70ZWu{<5ofe<IwN_jE*lq-K|UU=1}WlPd7qntcRG_f-22s^F7poI(CD*tw8Mj(gJ&JZkL52|SGN-dCuAY!Ql7*juCGcza;l@N-Ci$+mWK5iYF_fx4MuW<A;>Jn*pnisUV43{{$Q)W*Io*9E4M__}^a?M;NR$RuZ5K&u48_xlwEXx&lGGb8z<oVN0a<?mAk2Nt2N<_+|&vP+@W|Rfv@@Ct-Gb!8?+7_;Npbe6R6kFaEk!(2eaMQwtd@Alk%MrRF3fgd@NzMuq{hL2(!1EJHbaF(O*!dwigFEv9W(j8OP^X4EQQnkgHeboxDcZSRnxyR%ZrlAH-!evE5e?^h4bb#@=DKWCC4-j44m#*4g<Ix8uf;%#XE+)@xBV{+NC*0!UII#tL()?uHPRUiH$J0B?o@e$4xR^K3iKOjPuKw5Q7b5+99(Q45BRTy9IRNOg8p4Q;}pWp4E2DgDE=Lh2jQ+B%_MT<f$BZ(4qmk#T`qd^apqBiyw##+<Oi{q{>dnuSx%NLpZzlco_*%{Ck+3yfEdjGcurkEaT5eKUIf1tF2^weyl5cU4kmP}Hw`$mr6ewIKz+S7MS)o%$N+#4-t!JbzN_@zZx8d{hgo(bl~+U@esfoJKaR>bG=~HgpNlUrH$*>U(k|b6OBxO$cJg_tEYae(A!87XXuvJy0(-o0PPal>s9rc5UjFj}W8v*K0sZ1%<&EGf6du~Xvp}Ap8ojAmtj<8{#>_;GhEa#@(KW7zc`^g94_c_1UR65YC|xW+)ahy}7R1cavsoMy_d0VXO!tez9*JY9SSl-%(^?Y-5goLq=FQ;fIx~pqO;yG_^8ic~Uw#*igRW2c`zU$44IrryMDCjONt9@50Tp6{ln!5#7-67oWnO5SX|=44A$I$<mLsa+duYl%wuWtXn<z&vi7T|P$*1u|9j?ICEFWI25tW+_1^Haej&^eNoaqY=tSF5W@;&GahJ+GU+K><qI?{vb(V#8hr|Mf~x0Fj8B@A={M)c9m-PD6#AK#Zh$E%;5BZk-0FEjddkZ15$0QNj}!dga(6beSUC`e><Tx^G5(%mKlhmRHzK|#aEu<6vO@6HF+WT_b!Isgh6_*$%MtICY0(19#uAV>+?@cU*4izlDUJiB(e`uv&LtSRqfws`S}iDurC^zzWE4t!*7^fIwcHzY!P0xA(_aa?n8uNW`PZr%WMCCSY{zA^NW#4M!T)oQKPI%qEx5sK~5az;WQSv_0{0GY3Cq_(rT%^7N_s&)&X=*&0?i?ce0AOLnK55j0WaSazSZ_V1%$w+dgreBXgkTZrXl>jg%;^&c36(=$qt4DoVg|xws#m1Adrf!@Mo5}|Jw;+~Fc0ig4DYo#d(7Dn?tBv9z%E9f>Z{zmKoVTLNTeW{RJH20{Ff1FTSC8|OwN^IvgF#BSDivp+gCf8~Xaq?d@7y~r9g8cM!P(IvavkqsA{UL+v|eXRpZ0^xJZW1;euhk>&`XlEr8kLuO|p>Ol><Cu1!o0B{_O$*_f%OR0Q9i~YRQIx7T;I%YuZ%ZC;Adtq>6i_K^0RK9=W?Z4WbbS=ThHZZb{rXP0xlp_x0(PI1{CPPva7uQSC`k@I+M&_n8uQ3GV61xGcMbN{cWfNKsXfs0zq2x%-v*rOSVxw07fF8ev3uhMrXNJ-r}_U>xeW7*BKbxIlkBC&F5?OG*SDrJ;yiu_&%4Sa(rsdntqo`JDntWuuox0_ZnAV^mlY+g`9n9r?N*GBHy?*IIZifZC(}s8`w#!Yzu%F~Dn){)JjykV%Yw{phTAN(n)S-J7q}NweAXp#9JW4k2#*jVS-=Na4Ue`H~Sp)3P~!i$7wmioG!mt$VdXGE72z$Cm~*_Kc+8R+9J&k+SrW(^fMUivz*rDW#6-@~es{?rQn#hz)>>N)LY}P1nOC%*(W-_f+GoRFqVG<|4`9jL={IWw$&xqsvn0ZSvErxrU$EE89Jqmj!mC`eMm-SSBCaCv|AS$lQ(gl}gCn>waN*<(tl2xQ%5)r}ymddnEga{bN9dAs5))Eaj5sPjy4sc%LPSvukxmE~C0J75Zav*OU0}%bx<=w3mi0p2F#pz?1(nC>&|$kkUaq@m%0ki*E<9U$4Rn%D-m=#SqEBh?I8EPQcfAr1L-;C;b)7%~R*pH!BYpu9W<C`_L8Vbki~t%M{n#<aapX6Md<-70-C^(p0P&0gvusClO9-zks&_N2YaL`W_x~?ZfC)5Kd~C|D@D#RbdlP&BGLSFTJ|Ojp>_#Pr2V?8Tu#&$f-6(b1)px%43Kxb`W?Op;4GIY}c(|2_W5oNyH0o08Yyk4Yb5+W)&H}u;H*#aaW`pxQcA!KNK?T>oIWlWt?WGWlNU|ipcS8x?8qhe4IJrk5G2@ufL4_5U<bU=iU@5$LDa~hT62HK2yPK_i_+yk=zkWgYb$@8`0$v{$(WB3+0hw!cb?$pWH!W-X>zz9@a^fXV(4xT<{Qs!Nc-m_?|xAZWsF%lz`@xg?@861(8(V)1f^oRfRmV@vO#`1T6B#iOyR}ZTXG{m_cA@&}*od*ead@`ZW!C<6tR{5N-CFmyis9srY2<Vq{b9wliq3>7OJS@37|(A4Igxvr3WIb<;H0SWX~ydGP!afBab>h0v*0!?W-oS3RzmqbX4hJQ5t?D06G}=y3}=FiC*jM&`QEUr6@>`FJI~bS*jzmtFVX?gPW$!*ha?2{OA0F07fLsd|9X%A#UeZPkiUL7dNtGow+34x|H8TAk|id)qwQ#(_04s!?-L`5o2V)8n4ReT61r1z=8U-VW!7S=%6{4PUv$?k%V(R^bzmB2TSViux-5FE5!DR$ZY_=VJP7MyV_DPX)-bUj+`NEv1dcScH(G&LJTi&YS^Oh}e}!LqYt|ka%Zwd}xw)6C+mtC_*CP-_!yDWVwktnR*mCU+$`jZd%AmMo<3=Lza1Ed5G`C`8LjS(8~wIU%Wh@6-28?tjBAFhu^&3OmZCfUm9TBOqn$ok6OyO8Cw{EB<-$T8pyD_&4r~@F%4X$I2(5sjmGsBe~abki`0M>f-?B8uW9k3l-)PvxBQurtK^-|w^1X@MuRyxWU)zo?QohcuGIK0d{qGW`Rq{|WK)zU8QtJrdiH?2i*}uwVCK{YI>q}{Jd;VHEEA-t2S!W~&lYJFG33kOn;Q{aif)2=ZW}V>>SX1j?)pbGUZi*K`$3oFex_~fDH2oAr7e6qrZ9_;BP3}YuyG-&?XAZD=xpibPh>Y&e4zC~xKVyiZz$xRX$~QcH997-&noe)htx0dI6J@Rkwp|3ibO<Q6J+mQ6#AKU;*J7RJh=7H!L=6ZJA1(>3C&{V17M2CEeJ3AOL(?89|dbs&XprhrlC~4t;4M|&7aw+55mwXn9r1+(+5z+yRk+CxwtQH$)p}_FSe@7Gf3|qf2>x?#jRqXCkZjCL1@qiPCgPXv*oYbzESIHc+1mK4L2uD<8BQ$bVSMv9oSWz!sk#sS}-1yJ$1Z$Qb^65wdqiNIuipXyGn5`pjGliWHUPx&ywWXJ4B>=T)cI5Ei-(*25WsHR@AJ(H~eV>9FY<U8(Xd<@-%)bc*<9FvE$hMc-uz*2S?{`yL~KWF*4i@yxi_0<bEQq1nJ;>uE%Q5u3dk=VOkx9nzq-1It!{|@KcW7=9FmKWOM9+%nc2sCCd=X__13}-}bJUqAy2))_Xg|M4SIT(itR>p3`k!z3I_Vkhx?yi^swm_oBMOh+mj;{JLw5SL8X}jh+nT^ZhN}^dGDHzTV%9zTR0&BrgnD%7y{R9tP0wi3|u!W{hZUzMtCzM)LPAO-)7)e3yeFcH_m+;eLwCu5FtJ3mRf40#z?RR@X2LP3#OdEfCT0%GDU)PuBKYRDruvj;*M^!aHj_sa1mnUwFeOB8rs-W~dU;H9|R`E-537t=Y`<l_!_;#}fkU4MtE#I+BW4+v&YoPiDQwG@~`J9T2^6nx)^oEY#7wLKZa6Y?e<u&4?dx<E_X8L-T@39lsN>v|*-HCh>3eIuu0Ifq_({QcEJ#XMOAwEJ*o}(CE9Xn~9{R3#q@*&SzP}TS}8<Tla~r_P)j?OH<0j;Z<|Ag2NwT9BlEJXW6!W)YMu8B*r`9bUflzBMJ>YT^7!xGXXg=gNNC}d9jQhuclNOglz9w0TT>bqMbEbCYg>ykh|V3B^5D(2S%;a`FQC+e3+gtZ)xNv*=PklgQu5GFm0%w@~E<%w<}bov{q;45qWShv$)L=Z8HMdOkErfP%$$rr=-DA4AZT@4r#q{p0U>OvT6*9J$<t(c_g9F#9mLwf{R-$skS*fU0iF>dgR~xD>|K|s6y;OLN9oQ9gaHROuT2lyG2rM+mIsFa@x&N8iw)#7*qAjyP^G?Q<Q~#aXHropdoS|^aK=`_M_b7L|69|U4;GJ4x1ZVUiLu|b>A9Q>~^186#-34i+Ju-eMW(cFZy%$7EOb&Pf|!PS)}{BF6X5bNdOSeweFG2!1~_OsFi3!dHwc9l9}G3E6+aZ<JjVdW)tjrK+{ssLfo7kLw5xBnkF~DTllDV9N8jG09EK6yM&<)F-K3W>wpE!6SB@)S`fuwvn8>0?kFMevmnbYZN7hn%Ta!--=G0=lSYF;J@V3eI|idtZT#Hq03A54mc80da-eDvKxe+wm6M!mCQ%UXBw(A3a5I1Fz?(GYv!keNQhr5qjOJoO$L!${!f<O{82`mtKhdJE8EY!<2BH)XM;1~;+JjUGc>hoSCS!BtTJcfgky)K)yXIYBNTZAt{k<g-Dd~FAIV7nVJ`Y7@AZw3;A6l6P1!z0Merc}(cMgZX%P6Dt2ND+V{OoJTNJ`rv-JqTaTv$)LqUE}FzAjy1FX<rZ6;u+uYchxYXVcLD$p&L(<5!V}wYcK;t~s%0BK-OjRd{g9?nwECw7js1xq=1m!m9K}v=Pi$O4+d*j;ezg%GN$(Xn>o0vnVSPoOeF>z~)C=#QhmC$tLu9Zndg(Ole8s@nIKW+vG@az|x1gpiygjy4>>MCfQ|ZphryDaW*4C5Bjuz-I5)RW}bqVw@$DhM-PktS4fHcz4)O|E?kW-K&{dI(mW-Fy>ur!?NBjOb2Y49=wKG+AwYd#JUa`FKbIf4D0dH7X<w4nt!*YnPT5w1Ky1@dBS%?RR~rn>)3bKg--^r39L{3<SzT;~QC)WgTD*xDTL-%k8NH?`Vr8_ATFu=iNVX%qXA-TUH^i*20)$92aBS-E-S;VeC|!Y@J;cj87>Rw{1Qn(0E+p7I^6p{Z%#Z|dsXn9=hZfMsXdE;UJJM~EQ>roxl$8{gQ~qmdK8(LQ4J-<ps$@Tsbv&;gpg*{{B*>Kj^VOS~4WgD7`Sdxuqmvd!agX3-Q1aTub`y_H$)*xHlAMazt|z8ZHZIxOO85A%U|f7;D~r<r>~HvIH-$3qI?lmXb^;)eOys^{fX|9PMTX~q`KRWWPC-91rN<=rUzFhTQHz0$5Al!Y_7*y5xYZ)5S9y^vPA~!XGVy{*u0Pg7R=9EekVYX9-;So|AS39~_`#_X1TKOK`xgjISZPlwl$g<E@WlZ=RWjBEdwJ2GdjJ>8&NpAO2~*xJn0|``i2MXx2vui!2~nB?4cab$uY=Km{1_C2=iTO#8ut!H#Gb`xsZ3ir4iL^-y-6AceT#Rz$1d8`*9wEN>XfCz0r;~<w_5v1JP@0E8Vd_}w)$P{*3kc8dnNRXng{@+jROxWoeFx!CJ|)CsF!P@c=w+ACz0U+iRvU=K5@Y&XqPZjL^|LH$2`#jr?2LJ)aScpHiO=%$gejgBD^N3*FTt&pj=l+NPjaDBLk^YB0}B^C7B8!?G$o>;V@Ek>C=!Ba&EX$Lj(%T&;uN9p@6tJ(V~a9`L${C9YQ+gsi@Kj4^LeDWKB_qP$7x?x9ioH$}Lebn<^NL1?g3s#=HJg@?OMzDPXNgTVOL^DFaaViTFgj&;ZePWGnYy{B<HuhTOp2JX!9q3wKB2f~*X=O~^IrHbIhRTdr*E6T=}$ag?%wQfV*>Q0TID!gCEo)Xy@&%?tSpk6zIqi+B(-4bMD5mHWgdqpmk2v0!xr30N@%TyWL`)<8FTMXVo-9`G`-v&b78H^mv274INBN1;d*{5!$W7QhxHr}~QjosxuJF<bb5j!<KwEKf4XnoR-Ztslfd88;CGY#?9c)1^iiIY(RAa3>DL-g8MB)xM#{A^86(;tVu%q|tI#;(sl!%&-P$DAj?&MMKVL%;i3gz`90uAm}4Zt&o6t(0Sqh_`V3B-!o9L4){A;^WeSuoR$h7>+u1nn~?rEkcqL`yssh@2zmsYRTFc{u{Ak@HbLDI-(aHvsMkV+EiJ*Z7-2a|whkLUYU@M5m93gxaDLILil+%AN+wvX#0ZmH8aK=MJ#ItM9JEi^j%Yk4rV_qtKD053QAA9WoLlBid3;At2{Xso5c^r~aTg&kKr9D5geHY^2s#0l$2c{PMuJ46FWU!ODoM!@P#djF+K(c7x-cx%PLLXV_HJAsN?+zmCwD^1-iSXDv2W1+fm4sbxWUeV)KbfFvB$>KdFSFo-5_r`$FA;syD*dqZaKcTq)YUH9YJeoZ)X*S%|x|nl2{T4BkDLwsGG(#z&~&-pZqv%VtJkc36lUz@eUjfo^Z=N1a^kEfz92!ItGYRi;_xlU`N|dLm)@%prBpTD~coOCDUk<Sl;<eqd5jb7PClDmL-_q0UHbk#X_{ifq?Z?_g-)aVHtjd7X}fJNX7uw!(ImTei3HiS%%$I%T-E0@g_4s7=l3s(7%R7uDGFY)78|y!B~5F8P<!5T2hy4WI3xh_8i8!VPIx>fX<Cw1ry&7rCcJu*_Wdlm3jHpEGEeZ>B*)@Hoh7DZ;S%Kz_^GuY$6r^cAq2-N<YrRBd}fliIEbeKhaJ@NMgY+0$Ov2$Tz(aM^7%AOve=$EyYv6x@#@R0E|BR8_S7rusSMO?bqK~TYVxl?Ws7DK<QAzGTN0+rW+4D4w&R&T_7a!kf(=KNT9%znIi!KOcl0_j^s?#MtfRDFV9si3)o0$`Y}X-sVwn`uJ1S5N<?)(>b4{VQ6?J%9pEj~hn-YedMXAUv7Ga`2i`&G2@h8kF6@Bw57MGeOGT|O5o^8qiX7q5KtsvjDuEl{A9-~p0U@Fs#tF}e)KBRV3>18oJ`}ElGG)DE{|eSf#mH?SZVxBJ_YDHt;{$GTcI<o{9rIkB-fO0>0gPM3y;H^zH;JE`6FAnV#)PA3EQSvdMoZomS`b5pH7xVS(~Mde1|;!jU<vx51e$*88axXL_At_A!iCTvTR~C2^Kh_g^|8)pAq?y;A?`tlY9rb!t>r)`EO|2XENf;D_eyFU`<`;Kk4ubov)@bv2KqeJEmblR?5`uq>9WH6Y3lC@5uw(l01THjzqH7319<Zo%(&d}dHQZp^y?bz*7Vt$P9VL*86CXZ#)&dG=GF?&ki^1UbR6m>AQdDXG81CQGzvCcn61M0g)%^BjTAo0`4&{`a*dd83U@w7?h(j0J$FYBJNpZ`XBH$qNL@U67DXSYGLm!fPEU__=^_DstN*zFhWA%d-&&gIny>cV(17XqALxV8>rKJSqu;xcU@{T*j-cIFrZpbx32vc%l$HhI)MYrv@hH{TF7tRu%t>%s^WT?%_nO)Of=;(=S`<fKI4dy0`{@h2nPO8Nd4rkpOVpfa|LF0tZFM4Jjn-Fgmrc-eY(a%3sDU$se3ElFD&+NbhQ-`T)MM47=dGl;G;O4hV=V-$r`3)sh;!5w8^*QP!<cDu9r<{nbvHbBV0ed5_&hyxV219sx|l}--)J-&=&?7m)K|ZOg#)$Z_$cN(-$x!ShTCK5C|(eU_T-Ttu#a-Sjp15cAcwKOY9a(dY2;Kdr4Eww4w`!d+NEy7j0Z&|VdPu{>Ruf^KQKw+v;n}th+9&{!H9;6O@Y4nH$#ZD_>K01{tdybd(C-0Ut@Kgev3fMJi#s5-Q7D=dP~}rm^utIQXsel!vmiK;RBQ9qDR`z-~J4t@Nk@qt)q`$=`^eu{V<D;V+%HiRz}Q+y@*AzFlTrdVLW2XLm6C;yF0l;w+svn2$;uE%<P{LcEogb48{QB@vVi>PjLFcZshB~eEN9kmEnv;9-&I-O-=-^?wgx{esrV(1-4i$EBf~EP`MbB`|d5>dCKoOc~iS1k(hXu_qD_l0sGq}QQnP&A@z(e-@nP_!Cf+&5rizNPnX}C2VVEmn1gmmE5Hi)E6|!X#Ca6BiRa<6a9l}&hFs~obT_^C2<d}9Ns_s+9+Y&!(_&Uz7qjr{?_CEXB5T_mznH&JMcsC+l}S6Tq)vp7|D<&}rd#13%m>6K)QCfez?XRU!}l>_0Fhu&acIYJcuf<0XVS2tFz}`Uqi;js`kXJ9W_cnOqau!YG{}u;2f`k=A^l)zYaOa00Pf{74Zk9hz|T02#C=bqIn^YZVuY3&qb(2YN+wgYWN8z$5^x>oKtUTg8se=4z~Rlk39JYu9OHuYKsYewOeQl;OcSdkBHAI^x)9THaJ3wMlC<Ob>7k%#xGW<YQf@5KkZ9|FDJep^(kCPZjGH8q%P+QMSzz9TD9!Itd@<J7aUv&z;NJ^Hk_t4Pp-u9ql=P`{u;8@2fP#l#b?Dycz8WV2th^NwLH@<G#nvW#j6mSa`vCC{xn-Z7@6nA8oJzX)o2RL{!OhoM_cEw@#1s@eU<Lu`%e|nT=4sOh3zvJk5l%OTtWtrPR7n|(Rg0Nd<YJl@8V3tcgcL!QM^M9`g4aN6+N*ZWny#j5c2w<DA|?jPlz%gBhQmNi3jq`Z2@ZhaXyw0`5C6Tv)Ya{)5XjH>p9nvpj1gEPb$<A4->Z*#Ab6G2&FAv1eJCMyDlLzP@zMFz;gc28_%2qU`$GZ3Df{P(lm>}CMA#?-{rdJfTdGiNV+9DLdbN<wr?Ae-5ju)dE;{Q>c7jLqKkam{^~)LEQGbt)p`||p--M9Xo<iniECEm19BtReT^qi)8e#-0U_Ejs_ym0!6wo)anDtR3HO|LFJ`mnxd^}{062jBXSle5Z6-EoI2pBRrWE4&~=OaR=lCnUh^D)fFLo7$903W^6f7*{fr?jps$Ljvoy+a^0;#NZU4qje){!yis&c@IjAjctcsL?g2!Y<Z@MAirO39Zuzg%wJlRlcvZe*9WpI{oPWk;<n&-T(O~pa?2b&Piv-IvswD(Iu49<*Z$~@}7(lJ8Y2h8<G4NA9BeeWeO(s2pArw3Ge@~?o?7&_=onr?f6f9eJo>i&{B6K9_X&IHM_Rh`lXX|!fC5}w>Cb?eM0xvkieHb20L_3vRHR)#yH)45C7e^ZWtUL!jH1X807<Bxhvp=QaU-Mqx89&nV1Zf``$xb01X&0@JN7eH*n2(BbKc<<K6_;j0TYcJQSw;IGra@00UHvD{1`x2%FlvfJyzgl};;>zTiYzC-@c^_XPukD|rhE2@&E7P~mNaKH!WL#u!162nmn(653du!WU(I^SR>;ORh<ZU@FtQkFol+&p`{H{92t)NuP75)R=%9AQ=2~x0TMfaMtGrR{;n&xwOch{~q?NUn7Lx9~;7HdtM68C#5$C@S4vk|0N)R1cXKc14J5N9n$Ge?b9k7uvYlhXOmG{Dx=Ft0^~{f&Zp~0U#`c$)=3?^bTw9Q>an$qQcma=v(i##whzr4I^mpF!bf~a7^$qy4<Dg?(7X9nDdWpYYuFl_n0VIqoZtteJ23Y$0}{%%KiSH*9cw?73h_}{=lq8+<Fl?ZIytROaDxT}8Xdc~#9}P%bJ2W}MBATqMI_ov2c>Dk_GzLM5}3k@^~~ph(E%-0@cG^%L}&!czYlY|d_Zc)$=FYR5c*wCwWro&!RovF{1kI)lI~OO)N_9*#s*VAO-<{ZZzGJ}sI07`GpaRO2%Du<T5p#AyfI{I?VB#8Y1@<%63<6g<5%h}-D84+wJ^$up8)5R5-g$Z=iz}xSRqzH!P~x-Z7XciI;@XnL5KY^P0~}JGyB{=7#YX^hLgQ}amsVDl@Mwnbnqeiqdu)dtxxmfvxisXQ~Bra+<HfMhldW12MB#Qtp3t@^LT3`6apds;8!1eSaXQ9(h8%LALG*s8`AgCqodZb8KFx=1kT`ZDr8a_V}gw~)(rxJD@Zsi<na<7k%UU6ozmk^JK-bJj`dNxF?eUdzyJ{W8ZPUbHae93R?@DPx<~jPY5#<<!d9WIbxO#x(v}oTe$j)K{QOP%JU|9sVrc{lr*t~wv~oJ5KB-5WL#2m_{?}A4{N53^hmPO6@=OSUfUxjgq%5hGP|k0DXb!9M|NowkM6>VPLT}9DurXZ`=fiDulf{L`sBQW(+(!6|!AO|}X(7gOsC@Y%R^chwx3k&^DHr!%Hw7Pg0V@H_a=P|rW0_2xJgEg$sE9f0Moszoceqxj_0>w9`$2`Dkj1yiHKVf|tii(JW^QPe^-Ko`hj$spYNlv@9g3nT$D;ckk|ekZrkie(QG;?bK0=x35g0*Ykep4u48s^Q8R%L@wyrTOCxsXqN9UN%YIJmk-0mB)5jkn%RX1?VH9ilrUX+XwPq(6*;d*MY2<L>}s*4)xm8OaiVvrBFr%v<zChxr`ud7f+L6L!;OPsE|6`N);_MW!Kf}$m`8BgspQB$kaM4_C<yPeLiOI^gw-FFnK9wG+UaL8yZ^ouV-En#<z?Q<sm*L7Ml2!J;hpKfS5juTy^&MxNDQTc9mlq@(4IM=xgGH5%HD*+NA^I>g*D|n?)!P<u3=Ikoy1|TBTU-ttUEk9aRnhNJPiq9-43ju84G%^*5ok&+BG+AGBMHLj=`qB3+^b$T;xUnUIcXzp&`?+Q47B7PXhC^N8&g#?TM|L#u42Umj5~}kD!{Jn$3spzeZiA!IV01*oV)N;+G+Vj?9aX>gr=psOuk?zFelpeugTe-v0jD#aY0aKjBa6H)E>b@D6SFh7%3NBt#y)T-^cZWTk!Xp2RrP2V)3k#d6cENu4jN8DQMnfZMMgp(IasJL3tPe-r4Fs%=Tbrs&j#gzLD|;l#pUAi_?-#_MP@aa{khd%<l5vmHfhSFWo|^l>*5wj4q#PPRYT1KC-$1>C+3>Rr{_)1SM95cpRsG&KZET+=7CKCr~avVb%*6TQ2kvn2pu$4gHO{ST-O0+G8uT$uxfbOYwrSDjGNoVVR;(*P6ulyvA6{Xo7<R*HB>Szd4ATz@R=6MCqlU#O5y8JT*~#^Bovg0h}RK~1q}hiV3y?jvLGY1B+)bvUya4aqB}xb=MKrjJ9n3%^KT8RE^4rbt#&atBck2Apdx|fs7z}tRR}QMV5V<w;y(prz3arWpfzp5Gg;867(On7wQ1w84;Jo~D3ptP_ujW||I!Vgwl_w@hBJ<~F$VV@EL7Nlg2540sHQs7PNg-oH1Q-Y_Rb{nTcdF#tqjgh{MO7A3_)JdIpr)I+zhIzt`1r&a){fztnp+8TpUHWAlrDikgBRacX4_0%OWV}Y1mosBdbhE)T%7d)4D8}rpX;?@PG(7fSroQ>Aqhn_;<~{x2mdk$7|X(6@DH)=w?)v;!$O}f^To&-3kE|c+(@j0A!*7m-ifsyVf6O9&SyNQTNiVdfqD~bx=E4=m-EnNkwMC0fSz5AtC~kz>P3;!~;X=rU+_{5)u?8Q55~oZD)Nk!fzNSbx!-ctvg57fRErYR`>T0gy;|ds-3fkQT`(VzJxN;=T?}01Q!h#jYvaxI~Eof7gfc$X%JBCT2L2Ex|7NppRZMWe!spq<JY}7kQcLrBFJ$bMhZCVy`orERTN{*SNqY|ZB%$4Z{E6FqRy_Sx<@*HqI>?Y|1^IdZOrmM=&`N2sZS@@<B6VV-DvpUzb-#NYn`(-<L5bid1j-3FHwuCh^DE}+NZ4b;`E4WYEqNyyj#5mBn!74LXvdLncO(x1Lrm#LQ4;9oSzaB5>f?!?Dy2!U|flouEcxxLD+6P71Kd2z2|@=J=ztMiFAh)9jb8HoimMix@bAhQ`xW>uiFgc?M`BMElCwhJ$;SNr|6riW8<m&(X2N#IP!TvtMx&5#Q2ZcTEAD`n{47g5%*DDRzy`fFikr=mm`eNd$t^+D9nT(_C%WM*jYeprzvRdut9GWING1&O!(+qQo6njK*3dTFYW$-wBEbbyBe05@nsk7V$O+)iTX@TJfoiW=+o9^jnL4S+cNcJxzp>{8%s-#=i19ObnnhHH}VAwB8r0-R2-rO5D?}4u4npX9BT`V-auG1jA`0T+5#l0YOQH=P3yj^)BK3rjFAG(nlKbo46ztL#1|J377UB!W>_|shQ(rWenFQF)m>2(b9-R0KW{9#p*MXtT&aT+4W=A6%K?_GY3unW4bv#fc~4LkcRi;y81HbbC(_1@9mNXTf~7mxaI5QB^tEV*tEypL%|&vdaNc>oHZ|Vcj!PWV_BlJ)SS-#nFzEHH>kxF#G?vh{<^(vMkruq^mvV6UyTJ@SI@RNI=p*M<hw^(4Av+i3?i_TbXuW>)A6<)_R-qH4qY(dm(0l9tukM+%l+nD70#(w;HXdXJ8rKf}8`N+vKl<>44|=$*hkBhpAC%F{=`Q+7Pbw@;zpZCFHY+5ZHfEOn+%a1%R>#x2Vweak!*STIeq!~9?qHVL=|m@EjO;t>c8{m}L<eV${g6T|E5wb$wixul)VMn7&sSr(j|1~&NE!2)Os+GXzefz$t!ueE*%qBm3PE2HGU&oQCA-{)h7WP0YFHdz4qg+D;!J);DBVfdZ}g}^X;56@;?i&3D`SNuvG+(?@4_AxWl$OwFrsRQB31-q`st8yB*+8Lb6XV^&;70uM^8F)#w;I+_o_n}jxOS!QFN2zX=3ZS8CFfTb(^ZmgqfJxViPh<Ka)vo%#}Tf-loD$D5;yG?!=)eifUakXc(q@cr$4#1`B&&*Rm-(cn=n$dnx%HMSIoL@Li2B?%vAb(M$xfov7q@`90f!9-}Y-ARdy5<l%TU9L*Cw5<i4th?7bX#mDhVL?#7w49r+#lmSBnAV2~Lf&dg^5|^%oYz0|4%9BjpVNEO;38XV@3^6C#R?Y@CVR3Ap8`Tc_IAF?B)Yas9n0lU-=D(Skdc3iFonTA9?6H?+W4yIx-hgwX5;rCa6+#Xy(o@dk*Nf;L?<1&nW198Qb?6(LgQ_6F3ey3Pd*1G_nbDzQ-OyB5M<o4%o3cz6P87S)nu~Lo&x)Ws4K{vHp^LxyuYyn}x4qxPG1MyEiNek)S4(h_;XXgRMv%uwPLko4JH2JknN{1~D48SW1ORbTL;XRm3s4@_um^i`e8FU#<L|7-kCMINuq5@>YnBi62>Fpi(yB#SDl^mG;$*Tw^t6Fy?m$Ay$LAE#D65aURuR*y#f2zD*fxcXYteo(r1oLAf!jKRzI|zBupL8m(F1I3%PQdhUbw|;v*mxPh$HdrW*R*Qna{V@VkzyB3ds#LxINAo$;-L(B?0F_Ep}jc_p5fA*h|&6O-PyP^H0c^uZf9xlmS|F2za~?1+F`ww1AdngZp?V0D&gyJnpv86hYS72HLSEcF!x2ASN|upc>UcfI}k4!})eB`UHBNc~3jG<W#z77Lxl`h>ZS(HntYS1Pd?JBvjPfxE>>PFUzllNE%d#6rObYjF_FhEqg4WI(cdPI<$gDgE>8Ye%sLuv{`J$>alDzny=UWw2d<0tFxWZFN%03u#~*u#^PlL^{|iz+DO!kuY-IF^GNsc5fq7N(uaP*M<u-W6o{@{7#$DNE2s{ORObrkUbfW{Gw|c-qF|7|Kv6?mJuU%($;lzF0MSvF$^~&K<5-si;Bu>6^90i|$N8EsLjvQhuwcZ->1@y@Mn}Ot$42SN4<GFgur85el?3Wwzh@M@OswzevY?}~C5-s;qduDL7)vtNUO8d`g;FQmqXgmo<Pfj{!nXr7l#<>?7k?uFJ%su-xQ5S^WM4+b{;u0;3{S;VpiChNR3Ggyw{pmyXg$C^0@|yDU{MjNWoJT<8umsLTxy6)6VaCzP$1%p0$Be`9H%{_8^&F><H}4R(ODXQzoG)M@|JG3LPX_`r+E-IDX+)zuLWk2l`HX$J4pm>BKS8v2T|z7Gof2wd?`e|2+&IRTLsr8W<GQcInb7pnQ?`mTr?Hv5P)~(#`&-a=h9WhmL$?{S+pP^@Qqn0D)d$_zN`;TlabMHVeauAUrp<19Mm_8nga0wHV|IMg*<fo-y%<Gvq}T=-vit#v6101+&*-;X>$*V;nB3g>`DV?kBww%;{lBDC_oMzWYhrFKnI*U+d(lbB3D6_=t_ZV(GmGHUcqs{Ui04yz|mC(5CYfhM;Y0c-SnloUgA9D0u+rY!}UfxLS!X`z4bE}6hsyvGhs^N<3l+A>pJNVRP3ta?sBh|ncP}~7uKcCi|9VFAWuLwd!3|^Q3jfH>j@X3qaaun-5QSCDGh+naMpaN<1n185X$W=$_y^1i*kVOfY>k}NH@hl#TFe@$E>hmceVUx`T{~BaD-;AGCG()7Avy}kFLwxavvPip)4}qgT^w{)D<C~e98`9E<6?Erz&mH$;-pw!Mp#>lhY4Q&^}4K6H?>;s0id5viu2QyeL5fUy0mD6OFsQC;6a5X3ny%8uTs&=SO^ifH>@oyD4SOXf0f<UwP%aVO#_(IyTzXC#QWlX=|455$;AB6#?-DgQ;DIA$u6THD~<y>-ZW0-W9@<;!n~D!i{OZw-BUBN`ZS2wF$+f6&Dz4ulIb6bfZCglu08Vo8^n+;s+}QI9g)8<VRo@00G<zb|^rd$T+yJIBn7}ZA(05z`K5aWy{QewpD_NG`3@idy*RSSyXPi@#?t3eO_7M)fRvj!xOm3qittgTzb4LTvCiYh8^$_98}A@bBd&CmN$>B^QHNYq`q%1_&m<@gM)Y{nU;y$R|432W;!kfBmoHZZ6J3j8Pd?0`>aeWbgS8CZ9d#Tvr1nD1fj6JbYz3S{kds^A4e(S1Xoep%*vc))=q+1b`Q_QCNfk&!rOb`KP4KF^Hy0(TjOB!lD$i}Hom%;^AphjvXYW|hw5})^iv1s=zS2n4JRP@E<Yv|)#uaDqlVyy@{794k^r^Nj+zc^0F3|@!;4xXq5~JGQ`urb^)B=rU?+HT-elV`DX>5oun#hw(;p^E0r+nYkQ?*{g|sl-T%fbfs$QOg#-^=++YX||ax=)^9$?<Ck>uUo&XM8V)Ti+8-cZ#DD`O#bU@{hqt8as^H^T3U`F?V2>WcJW7%vjkF_l7gu~+RFJB$<WNez&gD+6uFo%T4JselnBR7Tc?m6AkggmnE-4=9@3WKX4glE_;}E|tg_sKwco9TmUiK^l-lHH%KjYSJ+r36IKhyp6Ucn%q}qSaubS;w;jBqqe=pJXLp<p7)?<*a}|ofKy4Vb&XOuD<%rbspy6f^kmIM$q7`|Vv_EDj<a`QD7joGB<LNN&Id}FAEYg@C$bD!($)LrZ=FcTnc)3qv|k0TJhA>SLn~fbKbI()S4=3Qf`c~U>Qy3WL70d&>DmK8RFP!E#^86L&3s@PWPvU~qoH<5sz5&ta8hL05WzGk5jl_j;s>md4rm+Z(7xv%N(nz$xc5tSypzS&xGG&ho|h;Ahm$Qb>F>0{81gsWmj$Js9onZl2kyb>C%!AEgkM1`vcpg~F(d<&rIAo)2aQlg+f4>D6m8~yZw+t#;?lF#fuk8O5zgoDVl1+^J;CSOX{~}T`;2Ba!F*pb=O+onYhUNp72D|QQv`g{4}}da6rnayr6naIC-Vn&)69~yGPk%?6qwU$bE_6^g*sS|Fl%^rO<W<jlnX!2OdOnNJ_PXvE3c!hI~B`;NfPCpN-S-4$X);zUWXidWX&YY`Bgd5E@c2tO}q;^D^Qv!g0wBvexnDF4#qHqMh3Okd{ACV?*orBVa~6~fR5g4>?rq%pzX4Y?N*~?FHsTTj!T50AZSy07!Mn09kBHbc))-8SMyHgpauhRA(|r29P{ql>$NBD-)#mF7*mus-Dl_T)`_BH_nNo|5msWB56KHm42g;21D26pW6`7!>N-7M`=E5o6y)uzP%Zl8RGS_2i^)H63@mYeO2%nH5eO>jE@wqUjF6C^5kw%_kkBT1E?ytft!-jkNYA-dsJ$D3L!nuLE-DuIBw#@P)oHPWu{aGEgd6{di%M|?@~Sq!m%U`a_5dqMuwOF9Inh^%<$oo*y5fQ9$Fd(i9Sk*T50A1bdA(|3?QWyB?`HE4CtB1Cwt$1eh(^+cyH{JfMseuZMN!*F!tv^Bbvf}@2b(6D*yV|h|9WL$w|300pKT6JtfaT_6ASsD)cg*+GlB*yYLfu~>i=XH@S<Kks0pUT%j}TU_ywr$>fm4{NqOQ3?RX_Wc9h#2i1Ozdex%hNBbbT#-Xdl|8F?ZkI)?=|R6>;MLa)_`J!De@F`<M2$V4h%Pn3f_|7e7siM9=H{^s4MS_~6Y43Oib>Y(vF5KI4_jmzCn;Fv~}sn%Gbh~v~X2nG@A6J8a4!{vM^mh?vM`D{fpB(CFrQw35df$~rV+JMlW0N6HT36fAFiZWPV{6F?X10sCuqQG5upC{4{4A<I+;dRAu`CV=PC8(*pna)NXry#NDHf47lkSo&KULSvtUJ>&dEqg@rmT|+2p9lPkrd053Y&lvi^W6OWAT>Rudt0*ia!^%JqihH@5!`MG3&wWSK)Tyehp4$*8R`^q^C!bY`L?YUUVcQY{LK+sOfLTq7z4Q0X4>0Z{t>u_0{*28+f?dW&HACaiN&|qgiF<R$$agnY8a@ClY*`vM{J=)esVUy&&c|pZjGL_X9~Fq4ArGwO$!5&8CIF@p8U3v&6kZ1e^Vi9Nd;-!EPz2;*sV`51A*Sw^8^CD3pB+aIr>mctJ*S2F0u&sac`lor^f~id-{gGSn#?8N5hb(+X+x90~Nc4z@${7_m%-pZJEZst|PRMvWjuex8*~(TksHv`WE_wMEHIgz;`xCd$HlA_%?Sg!qg#|yNpP-nEfC=4alsR;P{%7r?sii6vi9D!HDT7R~^LrM7#z~L?PQ|+Y#l8Q*=0`BLa|=w#OBCn}P|-CmAY^V%Pk5%-#rR^}g!<r6w2<1V@>(gZ9sw23+Wumaa>^)OyjLgwa9%XI{MBr`Uz^bLd>`>$J@qL{$yFPzy2{2JIMG_@gLtVNrw>d=8uF9NONj$-|~RVQltX=*g4=?sSWUXY-f@2a<7|M(egY-1-W+VYK1MtTgKsB+xThWCZUFW&}=j25&erF|26oL_WAXGl-tS@ST(Xh&-&h@ecEJ>pmtQ%O&>2rd|5(WzO#1k=b=Fb8rn?MV#N8m%PM)9Yw)+rb;wxcP|f4-qsJ_b!4C_Qxa+2B5}5RakH7=gVo?3Su^{!?CB3Ikzzzk+_B@AbtZJm7d%jo%mEH`r&<>|?!HLxEZB{<Y`owdiowbg?6dL2Z6vX}xWy}{l^3&ZL8t@e3tSIgICj@P_<{M&0G@jol;<~IGTo#HyVQG91@*|<tG7$2q&ryDv8%ZmM2`f#)dQ@9(Y~v`-|<$1@P=($2Kg6+hbktn+M6d);D-8n5!s{8<-XebgxB?Uo_xZ~on2Y&j}fL3$aKl08&N!~`Y)ieEx3P9;m8#u@e!5x|ESgzQV@Q{sguhlt5|2MMdP^O-y)J!nYJDv6ey$}SD$f8%QM3KNP}=8Hl>shk%(|td67+9O3wqHLE0*0;R#)aZix#Zq3=<QfH+{1w_R^FEqAh5wL-gUzj{=DZIqtOF&Qe;yuphEntVyPay3X!T4C9LjMhD>#L4+30i`uj=5bU}<>?qAMJE)CIs-+^UDyw@VGGP+Ozd|IafTF#2}`gq(Zn1=_(p)x0YpZ)DO%f(uZ^HE^OCaQjyuU{E#Q%Ihu;6Rv8k2=Q;``%!l6SSar?@okCC~e`Cwk6t{qSr(W!~%x||qk_2j!$gRyfb7E>dO-{oE$8x03uZ9f~l-i{QrwMNe<CJQL9OFQIUq0L@sB-Gq2#1`%cP5oL$-`^Cc#O*zS2XIH)X~(eCg&_WsFFR3MUx~6sw;?YDk>NX|GEVcI(RCjaZSp1{FZq$mp7Y_Vph_bKdjO=@teJpSx7U`WZXM`;LWxG1M0UcI9~@ge^i{=r-mmlJG&0?bosNsSds)79C7BxbTaW-@I!~Q43-pP+31>|`Y#&_ndBsk5>}3I_S_oT!dDYD>8MIlX1KhMsfk3fu#Ec!fB=J{wgs(31ib9Jm4>bc-d-N{fw!{!5>4F*=v=};x-+bOC|KLFEw^#>g&DNCr4~s%4SfDL`mlRF5$YqD8a0tW%%PvgAeL08d8)3CYz`S?+sulTWBj-${F^NmE{x||-r=MI~2u(s}2DP!_UDM>!YG(jzb(6W#cN0Z+)%I-&UR{yqo4TN1PJ_oG9b-rra=MMV{tD16{uKjs#G%-!^rlMVG!!G#63>5-qe)Sojdx;MlJ9PQA;5s6`1J1cVvy)<-6HhFj9dJgi${trS5?`$#V)o{21=5P9u1n@JBk`u(V&pt)aRa{koxq#8$u=)O0W5OW*krwU}<?u22HOqSSu1MQ9lP+B!5I3V@{Q{1e3r#9H3q`fW9g73>9p8AOaUqFu~WnEZ^ph;WMMu4n)=aP)YV-dB};K+63rgNFyANPKF-MlHuw;rmT<hB)brX4p|#zh(y^6FR{Xqt)vCW{6JNyI7N{TGoRvV6~GBRZH4aKnjDZ3?pn+mJJ0uaUJ*Mi^U%QzGzD!G3f51cOj=Hyhn$sWooZUsBJ6fLMN>(cr2T*pp`}wpy5cbAS3uPiMNj(^?!-)!co4u$f}9@-tN@^#(SX5UCnt9J-}EE#-29XC^Uwx&Uvl8bh`NByB@77>>pCsxtv*&H9IP6LDW#Yh3xu?4M28Gl&_7RO&^<a=TJiToN^5bAw<T*aZf+C!ifJA;wwvP%?v&qB;!$qV)=Zb6DGoU3aAx=78=A(RXMu%nZe`mE`?Kg!im9koZ9-*4@YxCZ9X3XEP>wHQ#*Sq{VT>nBor)Nb+xrvR--$pnSk&9H18i~U>&XcV&DAp}LinNq@!-XB0%ES8k^t)<`Z%Tx3mPxgX(*IZTxlLj>FK4cq93rDdNJd&&qR|$W0?$(jR>rX57!b9qdK#&;Qqvx^J5o78Tb0dcd1AWVx&23PX+j#1NbwwouZLFt3W+-wV2PvwD>(`=v@L%q|`n;dFb}t?UYo!N#TqeC7q~?87Z3g2X3K*Za{TAm>t{!zzB2CARm`@pzD72J^@@swGl4=j#`V!#5KSycVJM2S)T=x+s;LY9F<jn?HUn1_Z^#Lr(?$R=8_aEN~!yu{1$>Gb+CFVBigViFryFEpv*<XO`O}0k=P2Z!vNj$7+~o+XmG0GLI<!#;m-Ff_x}WfN`dHQ4#`6fRr6jpLfguF=Vp_vEuV7l`rW$_^AG6wpnI0**lJs=zF4cZayd0B87pdc=#&riioF>k*7Gcx8O21I<rHT&DM61KgRfskMu3{Q2n0u*3N=L%bvEvzM*RYk$>|yW-Dy<ToF=;h*IzD0);8FpSPxDkBHMEKI9tcD`KUJWppLk=X_G7IM@ieqQSMtFGtI2P{kwkZfn{-T+V@Q;C5lO$Kb`kLa-ktQ!LD}KXYaec0|VW6mjsj+YvYXoNj{2}*k9@s;}f1GgQ*v~@NxkQoHHEwo??Jg`$i#ERUXB1WD4SY`#?Uf+j`5}7O|6w$#cT}D4LuTWnlX57pi<7MXt6`*d?D^IoY6i`PEszQZ4;A7KuleEP{`cg3z1MkA>Hz8BQlH{S(LK(nGfF_NoxgVpE!RW(6tC!kVoh$bAIoyDx5CYNHR-p>97Ik0~gzMayBnS9zy=<hy8onG57dCr$_QukI<n_+atA+bia<PPCDe6-rmqSA9+e`&!${k=`UIy_)I%kOMEmC9Hs2!Z*gYcb0zi>fj>|8z0=DAD};e>`2^H9Vurb$WKiA$Ul6B>C@f~X0%3ZKsxB#JyuS@5Q9_-{v3cwfIvNOXoTfeHOo41un^lCKZB*=pDE*Uh|6+`Ld#{twd<X{gNvTyylP5}99~wp#upSE(l9M#D+yOcoNX@P&8rLGRv4d%{6*?J!F$*zQe?fipi!4~0p@%AjtAE8h#a(A$c;COr~_^|T0{9{gn^%{wgpH1Llm<uDLxg|%>CJhBGOhyBctb0?W?X<fTal0Xxh6>(Cp=Tbm6hk;O<q*chN?WKq@`8lLRW5+<W5*loB(U<FF4-#0=Iy)CG~SQDTJ&&!Z-srfZZniG0t_k0}eI@-XL@o^;Tv3{wOQ?521~M~WVse<_7M&?fa&U~T$(;SFQ+bEUbAM#^XED{3Bq$R1EB6m?Dx6hv|wkAXwNz;u4zPP=S=p3fr+iXZ-rfr@ZVcI3g4`%(~b58myr0RN!30tQFBIzm&Vlb{}G8YCn&`+vC@DIv%|JQcl7XBR@ZiqLw|^o;fh&V<p4DTvN2ObZQ0Qg077fgCR%f(1>*7Hp-!(WSdPUPr3uIsaUr-tY&l0}g)Wq(yU?(Iv$~J?G~7q>o<MzjR1UzBTGb*xy&7n&&++OD(BoW?Z++??vj?I0y5nW-m>bdTWeR{jDbR{X*UqP$x{A--OdIDjB$9nP<-Gc7nlMK%45Ok=$KM5^uGyZfdE5VXecN^c!xNi{eBqZ#wSMOdZ?$dvXL+nEDUtOvw5$xJ($V|349r#fHxi?u?HL)nk8VsVY<MORczAAK)fkrfEm(Tx+iTG_f0hXrZiOF@BX_I+wZ1b;H90=F?VGUSBFYa1Px*|5LdGC-*MpaQ(~hFIl5E&M*A?{+uR83!M`(u1o2LY_2u?_<kO}_=F21P(cf*lPS?I%qUrVPD2<5%YDnm!^ftpm|uWeRF}<D3pG2qnb9StGW^n&+jr3RZrx*^3z8zbIaC|>USge#p7?luA^6WbuFL=<8T;%<Dq39Ju{D6|LYVNOodGQ0!dR;_%$d57#>pCz7EQ-Sxl2f1rbJn!8=?oJfI8J%)8B~XBd!C`Tww5zqj?}8AN#@WTzP_@&unux6Df74R1idIg?F=%W7AAqT9zVadTowjC*C!PmLF}1-jMCO6M4El%asZ4dn^PqASuZy^y8jjYDUTrrW(hN^k@Ym=|fWdyjDjWYb~HUk_9V8F{4i{d&N%(Z9Rd4vWSp(xgR)T1$O4aFq4m9O2<=&jYLE+4s@KOwvoc9@+eN>tp!cDaH&&&Nh@ecb`g&@7%bteoZnCoF7l34tUsp_&0i>6fOi~q1r`QB<)Jdyez=$QBGSgmtGh@6{WHN02Y=R+^qWa0^TJ*|Kqo{32)w(FCp;4|IZ#0CE)0D3-*sML$wwU!)$I6`QMO3>Mi};1y7MNFS<Z__!pU(GC#CpZ0Ah(aJ9wqzb=sJm+uZF$#vuY&N~Uyx0nPIvgdr#Lb3>9Prf-nS3_Cb%wwIn^L%GUx<C)|P+<(I?wvyp_PCWrXS4c8Q*I_r)jr>4hFU*eekS={cW34}Fxz_Dn3pl>;%g?g`1?Rlo@jvwq+1%@wn#(;CZ9F|BHQy^wGPV_6mqvkgJ)0Ag7AB+Ca!#dD4wnN>3mZ4<veRUBxEWhwEFG+YS<c!3G#b%*8C+|jQ-V`jIj885ClVBzI9aPPahIxM0_~?DuQNkimc_!so>vF)Zz$)3w#gKMFwA;LhimqBwl9`X(K(q_HanP15je0EMuX!{I^SF_F4XnAZ{0KMf5@H)B@ed#?34=SHXUKon@HR2%HzmsD^F#pqBO*$j)^}o8SO#w00PmE`0!}PyZ>||-l9+C#D6I|TO<T(ZcoUgcm$vl;CEui^1~rWf*j-75jQLH0}YumaI=Hg8Pelz$vJbolnrFuL{0=j{h@lh66m$|DrNI4s>@n(Drp?XRSmKSz8?1?25LDDX3GvPi2Ruws>c)<yWSKEligH<qU!ftISB6aij*z*w7=T+;K2%*Bf(z4h7QV1e^FWT44=~8v6h>3kWN?d!r}Ik-Xu6V(pMXW-$x`hy8hsA!^OFpPq^%rZ8aCkn*e)ZUvBMz?je?rMCg(PYm9F$$B^o=v$WJH=R9U2!g<RbR+|Ujm3uC12Wq)vXncmZteB3AU_qK#RhRinYccpd;gGTxz`HK#TvFS&Mw{RNLPjaT`O9}7g-{Nmc!_}4oPDt<TW)LC+@=vS!05tF<KO_ncw}w9(>@9WmoyKhLq#TLoTziRaH`Dln8H={F!l(OEvQOQPIMZuFdq%*P3Xs#ND{Yh%}OGsS_$YolPeQFRS`av^_s|{Yp`K#DtcM$fTXL_?#j*GAX(d3^53UsF=GNJ(b7aq0BfO_S2~FlEp29i@y(n7)31NkkNIBX7b{Sp&-biDj=|YEC1FUOV|M{r{0EQEK~s~H%E&1xJ^;b|t2rF8zn4s^foGczhyq3*oTgsfhsL1PFO?OP7%D3OwN6O(lQ#T6R{k)BThb^!Zu|mAx$W>S@*w&cV$KQ#Q!FtbLAj4A@+)d<vOaxS5eror6NUITjJucfVnaxnC<{)7l@U+#YT!#)9>Qvoo7XQyJjB+t=cPcliuBOh()V4`?kHlR0OrTROpqGH@XjNWtN&ohsviEsr4+74lRw$MGIXOZGbqa*avDm4Y=t7qRz$_bL61`K4U`6RvoBYd*0^G3xK7%wrhBZDL^~FPR(7Iv96+k$OfCoKJvW=?MADo2Og>-Wy8-zAwg9iOnSP>_X?l}Xa%t+92R2=?QL|faUn^P_*JkH#F4^wR<P7ROFU@+k)>TRw`TU2&`y^`^IPw)ZvG~1%)upvBGop5Gy19%VH3P+qK;iomDUV+%@c?hWB*kxymU>fbO8+Zz`V5``LC`aTDC5eId)wxpe4M&rb{M`%W=h?OAf2Y%lqsYMz3pZ%of(rdjSUjFkMeJyT&YD!DQQ^y#n7ZB(AIuxvwFM7S4{4}Hu#XWkge{XTFf(0x&~UH<e2mgqwF{zIJQ~+^^&{el*^7`cD&1Sz+%v!=z4!gzL=S(BQ;8c{rSEvZ?-#bau}2cVslbJlmZTjHw(B<jnL-V-{%@IR%LrBox&0u9!B7@;?KnVGaLlvjV3MoejQ~LaH}IhcyDtwPxOUGkm#NG7SP|eG_XM++N4qbgj+pzFkArL3d#pImY~k^m;CQ+P|QlWrMR!F@3|#39aove)Je!o@1VVmaGr}Fg{wFg->4e661NvRn$as;?Z1uQKY-Teo_nB=m&F5un6zQY1vVgw%Es_^a`}mx0N4rNh}QT&!ba2~&E{!UN35QR3s1t}S%~$Qo=*;VV6GQC*(<n@u7B2fGC62do*y!O>}!~X7ck$*OWnyLC;c+t$Hnw+;zFY)C!=f*Or7jdfg=R7aKCd-^pK@0l%4hRwN$I&azkfEj7_}h&3jKKECnb!_R!%I@e`NV|7iY=Gun-|u6C5rHz*mEIIp;d+jGR7mqjC|R4ecA!Wu@})(V2>;WmPv72C&BF?6K8a&#x9ux&?htRUHf2}pnI<D<(vM7Qnm;i_=kYCb+j&c2SuT}42=l7>!>`7~WL$H3Q&=3U=LUB`v281#z9Mux{hO890n6pf2Ax(&W*>LlYor;z;<p*tlb69Jt}?@<8a2QY`iZuN%!@>x1=&;nOWBwGv+L(%9iKZ(BlbGPLNJd-{~1f7vo+}=XFP!m{4<xdo!M%8k{;kcmS3L870IiX^P)u;jniaifoo-vwf-8HvZ2o8lcY-5gbdg~m?wqBm}lM58R%U6bSudJ?%>9>L*fEa~-3^=S_bdyVy)dJwiFHzqdt171$N}V9r^iT!3N{UHsP_5e#$QC4+0zDV+sq{2iV@>b~p^6kxEz7+n2tlqN=$|kW6hycD|1Xv`<cBnmb*f(QZzH!-$*<^j2=TjKI00)w&x48N?t{`VKe>e8r7{3xd?95S7LD3nGMDJOe{`%MvEZPfnSwI3925H3FxcK9@Sie#{Y7qq?%-FY>hnH0w>G)RVFWDb`6QqdAmE=w^7z`<XMa%0)p!g%Pr=>&j}D)|H({vOw=_}gWjzG-WI3XVh6XV`dx~)p^M^Hw<qWZ&*P+aJO1oR+@PZQ<KNWQEhAOyl{trdo=aI#K0Z{Yn<TKb}OAw;5TD1^M8E;k<DRuq@kbZ7}qj0uc(}ds?RDFOPy$PfwVaNp!l{F~d#GVWkCnL{gMAf~_G5@5|J8E<cu9|fyxg@!p)R9gdf3=nrs#lIP5}>ER#4SdSMbZHLA*~p@u_#G5N*SdYffT^sC@G4nwO78hC#Tu*16#9PGiZ0=q9}jmMv;EMWdP?I1U1KQC13uV>)!p%?qKWxcU|jDd(Gw<15^2ZmpW1{WuBcVDBxe{H^jH2R8{G=^Zp#va+d5Pp*56kDo3gB>DtGfulfK*XxxlRAF!yv7M}aPgJ<Xi8$`&*{x$Zoy!GXy<j-76a3Q0CcqveJeN{&+sXvx~l($MW4JLXS#IjQktQi{^=uBLtAMsXZt#jAWGQVW&pq_CEk`I}sCH^Qzvl<EvZkP;tZSQ)2hbd_Q<ROXn5ZBGxb4Lm6!vdu0Y)M7c()F_97nbMR*u)QBBcq(?)g9L2CehtlC2QxCfd%sU!KZx#yR<m{JvXE@Mim|I9d@!0BgrqCK&%QI5rWV(lhUh)BSV!C#))#q=TQswEB!fDa+b31B96W6<^*2v6u5b_LiPwRd{c=xV7uX!g4^P>jviD{<6hl~9#Y+#)@qZZ`;adk!Mt?J2W@qH;UyAfrwoS8ZlsFm_$i$u5%-y<r`t#iY9pf+4T_bs9V;~3Y`(Z3zM>3a1OF>(hP5$_jAC+6KvIu6^@thftbax@Tq$Joq;G%e7^lVDF~~z(k&D4v3XUnDUQD{PFiB0&4}4J7d%yuGXlKppC)0*IscnV_79Ae~wP@iF6Y7MGgS^KUY0S=52hRUN@Wa)Wi>;~!<bCtUw5xF2$<`>rWxwl+`v#4+s|a`77X-4hSNvZ$P5p^8g1tDONE2l5<Va51mC)(VdeCT2i%RP`zwBowA*v;X%kIJ}37JxqV3kI9T@nny*vE+RAkbaskne^*P*brG6ACw3n_}leEft8J`y~B@B~<-0zvJ{_fKBPiqVl2;Hy>hrt&Iw;nKiMaCE6f22GPM7IC)BZ7BAcUX6ka~R9jF9xkW{JY4DWbzCKF_0-!1Y+)NJ8@BpHBw6o<nef2bR+kq!0N=~8ZJA}<UXRRy>k@UV0o~qJxZ!L~JGtukBfx~Jg`kFDD(#MZ!dV-@RK0}W?H(VTkJj2ce=l3qbiFx~yYEXhBQk|;jh>I6J6`c1ZP>y6`#2$KtRv4qGb4{6!U+|u0;o17EvgD)u`mA2Cn7F7kqTrM7a9c-GqrG}b{$Q8X<{(|PMRO(hMK&JSO3ceeKd168_nC$eB&Hs3Dmp`uucd$<;&IjLej*&;6XtS-$aw^ccqAxVqZR*;1p!mR#;)vjWg>&R&IeV-h=e%{^~y5yeX>gN&G5`@2{xAr;#~*tMTLaS=&~4+h;rx=K_%J+kTTKQ3)8`-NEEj#dg>Wf{Pldxo_#@vIp_fk`en%C)yF*o`UFI7!Cv<#nN&f6?-i@CYpCioYEsc&b|?nkLEiUf0F~F$qkajf9bWT7WAu%fPQ1`?Ml?P{XL#LYF%1fwETjf}RS>GGI{vr*K_NRVl_AQi5a<or?<@vYtm&YTFes^p{}?MZewt`-Djz|Y{DQFvI%+N|zPDUeFc>BH58b?*O+}%26{o_fSf$%)**-EXm!hE0h#s^bVn2Ky*2a!3DOTa5g(JTbv~@eS%%8+57W;EP!RXD@RYRpL)t+zGoK7^-nTch@egz;06(2am!`p(7i}PNR$Jgg4qi>G%bQQ9jJYeb1Ncx>z->6*T77jZ98rr>$NQtIgR{KLk!Bhnr#hT<%M(ChHh!aiuOWN^ou*X4WnD|e`Avum%PFfR0=^H0HXc9;{raF+8YPjl%-U8QcGq3vDX8D^9R}5qzQ{%`0oacc+MN>ECnt@VK#3*URzSB+vsgaUGr-m<*L?7T8zgG3-1bb_p!*iaHi@(egNXzWLV+nxYfxf*uex<Z%t6+unYkaq@&0rh0F~jp?c!vIR5F9B2M>(D-WV@=B9o$gW1uZAYrszYakm}KQ7bW78CaUH~<Bf2Ynu}QImxNY2N}(jPiN9gz6Et36!>%q&K|U50!FwqS0aoOllaEcs<SkR(tA~PT-reO$E48Tn`>(==mr94V8Rjd@Rt<bFO;9t4&T#9>#aog?m%zegw{@s!Ln<!a(%xEm8oR0FROB1O_-}7Hs6-9)p9PP3&SN-`r})m!Mm)J|WMB9(1l%!lCtrE~e>*&IhJuY><f}&KL8xE+@;byZVtYn&?P0kNQ#rpEHUTqtv{&qmH;QQXIBBML1_NS)EKc#wSc-bW`)m5Of+0mdG8_=f?tb2t`#AqiL5+37d#VJFaP=FDx)3652tQ0&=yI4k0$Cz0B)$WTJU-^rk-3ROO@bSmuMGhF3mLYDrr{mU7j=kIgT5u*fu28s#|v1PAxn2)5dwDU5E6)AR9Gh>CuBuQ0sz3x0I3X`@^(~mNBK6{oTw`OEu+u&Bs~pJq<}H+27Aa?uYPWW6La2!nvRQ&ls<7XSzP_Q@;vb4kQKX!<^JBC$8*L`@};2m1UJpTqtwl}CpjsvaTrbACmKOdS5;v5HgiSJnE<9IHjT6Y0T5{H2q^Ec%Sqr8DFmXxS%K1Xww%7&5{+?(XqnL}iG@-Tn*l;eR@-$rPpfadgm(klS=n2c6Ls@*DgUoeIG)45J{xf5a}WIhj7t8X_#+{REK&cL_C-O=Hf`<e*Ou4glh5Vk>DT^^is>dTdkzQf&d~Z3wH9|x?xeznK&F6ZQ18JZedscRN?`f8exDGqTXwJ`u6;t`W~9ekj}V7^i){7aK53A;A4_+~6}-T{Z)w9zl+**Xjj8sUco*htm?w1rUZwz>*yeWYIq#*z0{OTMSIZ5kWRcG!%$~ArjjE`YC`4`#HN!&)4pZOVDm`JSEJrGkj-XjHcWvRj0Dqde(&av?x@<~(L<7hYQHM|X_QPGMncnmlu;RX8Ow|3_O3J0}(h)``TnEY(?)s@1A~en-U8OKmTrgCYH75MdpjJ#bd{G)?lUxcJ`T_S*$W9EbYHyTZgAGdKI{$v5_aE~-SVfBnyGpYqPw-TyWew~Ty6t`|R|FGL+T>APOrgwGpl}WJi{yp0tj~rHBd4o;xEJJqn>ykFJQWRNb15RK#?mBonn0eKj)Tv{ms2!=D@eXQKv(|acV@aLKadKy!s26|?h49~Dd{yASx5%Yis1uw&AmD#4byiC$p5X2y|p`;7ygDmYDkWY<nI|yn2?Kcz$^&j+Eoir-<98i%M<*+a9q-5Sxl}ZmfAw64FbimmQ7Q&$ju1YOS!6(sM|^Kj4q}XB<W=n=jt;qvK%kEN@C+GXl*%ynA%aRw9*7s9*=_5^LIU?7UdsylSZs4bOiv~O`qrdht(TD;YUCN_F)dhYL@~6gnjHBp(*A+pDQ|gvLpWL&M;q*6<%Y}L~c#K8}Libzy#JvCtZtIt0}1(gEE6nPlHm`CFmEjSEG_NK|axtR*>qjE{f9p<$2QT^%uEfFn-0DuAMku!4Em!AClIlEt-&0e2?wr7`M9giqLhCZ)O9U^CG{nWc^i$?o%xDt@F{W5-iSmJ0@xceh2$pPI!loPLs8ae~54IqB}T_3)`-sdZ3)gW96)Oecn%$#d|vW$`cJIK1w7Z4A(U7sFwVbWX6-*t*PqHGuIBOXIqKA)~O@wpRyaonV)>ny-(APAk8Jxasd?p!5TBpw+x_PQG#^Q0>D!o^?>sf3JHe*1cWSwX7pnhGNvWLfrv5dL!?41puFRNjVgpyJJJ43S6ig#??;iR-md21iS%{3#$pD+n^ZXBp1C)H5#iN^&^;y%GgwF?E%=2vffgqILBdS%Se(=%;@1NrN<nFyfs*$NHYtx(8l+^LGN^wukU_K0v@ANzlX5;RVB<DW^z+q?kps6D(l#857QnzeE=~VfH1qa+lq3=8DhwNRV|!W=nr`b@he&~Fi#4`V2r=l{<XejVW(m^Y4=Et0uu0m>(}02+#;<G%Q2L*wUe=E^dqk4FFI(%`C3H;BIVn{&jt5h8<;G&p-=A-NfJ6?gk7Q!igEER<g=w?C?@$tn7n1#Bd}c4neguc?B+cl5p<!l-O&gr;)sg+D0~3+o_Tk{{qW-gBC2r1tYz+LSipbFmL>Z|=N~C;1@iqBCTBm^grfdiD0PI)>NF%Bf-9>AhKpN+L7--5mXhKQG(<oRaG_h0`!sK+aYFW1-U4+9>6Svgau)z2dFz~SL4<VmV@>)$OL^vxi(WaXkNY|@f)J)KW9eOY%6|&Nv=_fO&lX<_<{CzR6R-^me2Hh;^KN9|syGzUTw3EG$-V)pa1)V>(w1n1#T@*Ce4B(r@sgne`^IFecALeRe9Wjd=cw4pcaw_Vj%G(44pJKA^ccd>~JW3TB7$g@j7ElwnF;##5i4>5qDABPWPbDucx#uZ;O*&uS4f@`1y&Q!Y$t2IYf5p&R%g0x@Xh{%7N=1Ak!7$tFT0?`EUmZ}hNo88r!_$<N8Q$|~r|fEH4YStPsLL9Z_4?50n)ryyM#0HN*QzHGKv<m&l~zSR3<*Ex$Gjxy2DJ$AI6&ReNms=*H#Y+|uLFZ2Ut?ByYhdX*iEc76Yl8qiBbMX&*1`(a{<1ic>4CA2`Zk2n_Wj0k)|m5&tG+EfGSNbSeq-Qr)XEOZwC}=<rQh|ejHe_)M$-}!Uq6OC(jPI@zfEd8*EE;*4n&;Bm<*xIel`$+A}qT6g9N@F;u29<ihH;fU;71t?4YyIa-L}dX)!7u!%^IZ6t6}8H_w5FHbhxaRz@TNtfw4DqHk2<5O9FHMMxW9&77W>9QbkII60bnvtkNy6E0Fb8VlmfXRK-#cxHCg3wHuAcj5#y(_o%HnJ0T8zBOu5FJZ|+y1&Hr_^Tgp*YfZw(ho`XXhqt@(wE?9p8D~`B}?C4_RtCgFjQLgPQXW7QJ`=)H67w;h^y=t*Bj{^3=CP9nLyPDP}GgkuOn#dquHsYGC+ki{y<j_7D6(`f%SiqmJ2~jpQSz6)V2BXLRvDyP?uUl%w5au3k~&IQuSlb{W%!u2O{12w?{8<Y?*T`MZ9wkqCs?|Ia(n11-<+>x&V-J+%ZF^&)nfIO}E;iKo^2ZHIyl>;6B7U4yS$$hyoZn6O(59>{G;8vIxEvlQPSt>)@-E{6oSFjeL`}Ax$?GUqm>xv-}+q^)yS5G~K~My`b23t^4jfmOWZSY#anHu0sUDoRpoPY{zOZ*TmaAQg8dMRi5%qXEcNE54eQV(AwnZq@Eg-ngbe?W$HhZC2I-AdHQLqMP>wb3fc?Wj4dcR=mzRpnxXA5)q~m>m2NNA&`BT{f`R92e4i#Q{QP1FT0GQ$$RMFPSe;=0yh}fEN2zP{)v-s}FFkd>-zpR7P931wf9&+h`DizQUk{K6t)tNuy_SIPEOfkt^%lhI0dEQ|MDti$6-^DT3T~P5#A-b4?55o%gVj+1W!ikBh{0$va8}|VBZq*!gP;f^mbA$VvLHeo<J#P@7}o%u()8flz>qqf+Asf6a#`S=UGfq7yuSSyDd8lTv~n!b*nO+7M;9-Gmx7OXrK++vN_eHcuOj}spQ+7-@Zq`UzQ}_Fprx_oQ?)b_$OTN5A)cnssk(AC_}me!J+oz}*j=P+I?vJ=dRBig@SnhT!_2et|M(&n=oYyTfpHbOr9RFHLIXYT2_0(w6W}<Jmim&jU!09aw^EE!OkR?qib%K&vs$4MB7mYcw?>!P$iPK6@E&N3Ux5i#GCwQPWO7w(VAW0eAteb|ozRkF#cmp}qzJ<I6NDJ<xS16ZGH;VYXdNX6BQRi7w6JOw03#%e_6f!kbdm~2{s^zAFGw0om>7N2_3U!0fl&3qtYze&ac&C3rc#upF7kwaKH9DHFn(U7raBA_7+V6glpY90{_{o7hnSNPw*wu-c4cZ-U4%GgII+dLjg_oN0J&v}D=Re9EA#~Z9X0Ez*6g}veH;~kmgJTqXzxa(Q$JS=77W1{!3rgP)69Mb*E)JTw12qL-*yX4Puw2anrprU$wjuJye;r8y^f2@q=HrtfpJJV-+G#@59KcA86^k*CfAq^$tAKU*Oqg>UgEFxd~&b?Oqc~e?#sY2D;@w!hOP>4MYc6~O_k(U<Mx5tz3@X{C*t{6L=~SAKmGD#{$Xm?K{<FtwzMnniTwmUqjV--HXP%$227-awhVb&a>#=ajwcI!(1S}6N!UBpyi()xLqN3vquPWUV)Z<w>@`%~;fz1xJ{p~D?bQ*0GR_ijy@AnZbAui#=Ma!gh<sMN)HO5qB)W+6Ud^<uX9z4ZE##ovCW{alh$#e*$eFf=Io-&3c~1v8D9E4ONYltJhAzc`;pWJoaq5zkN!4UjtlPz3!KiO8%2}SbV^SC;MZ|0e@^4Vc#XTEeUJwmcI^J20f=;zg(aC14ckRea(!rp?B@PiBbOtG&`gaU+vFZ~hSXYeS_g|2HHlEHWPYYG%NgJ49^o+2j&QUC*$Xco>0j&L9{$$)k`ni(bsIG}qDKm0A1~0UiUNE!ENAg@Tcg<%Q8BlLD-K>+W6v-B-Q0k0!A+)qniDr}9!DyjrLH<K%X5vVFn_GemJ^L4do{h(m@pCxTLsg%{h4qj+>SNcsvc3W?^uY*-x(0g~y)aL1NLLb`SiLm5ivE1E>j)>uR(f|(hj=MDF0x@NOa0c`qq10mv)J6|9oFK(0-#t72CcpYU}jY=l_cJN8Zf=Klkv@-E-`f>+CoMQF18AQg+G-|QY7m_lq3beN2CLVe*uaS+I2%SzSV}PFDBJXziO*nJm70cvRk<iG}}^Dv80vOkNfZ-A~D899Ke;UV)~t0^38%meLy-U9iL<)gC?Lo;>)Tsgjgz$meNLMsTF3u;OUEa|1Bf9xrFP*9C^?j?uALv#@*b>g{kdIQp4&<I^tHUSP{k=l7ba>N-nuxQ#TU@-4h9y!|kcD3Zu@$k}#zj8J@Ny(Hxo*wu_8p*V#t4`0cVK#PY-NX~Lq>3s>ZR<+M76uc|S3JuxCXQHh9*V0?7bHR8|I=fwv26PPMg+I0#wIH5w`JyQx)(MG;OlR%f=_kV=^gW!F{GDACN6(2p?o5a=E4FdYVh*ZTuyWL5>z+x|kCerh!bMqQH+Grk3!5p2sLnrC$ElScPU7Hrt@U#e2r0%b5YydV>2GX+#m+j)d!yhN_?83q%m@8lG8LZu{3uR{19JXIpM)E;pE`jxW)!39S1hqFX_ylJG?htT9c)O$F&ui9Xf7MP~g-8vH)Y1pKfSo}&Cp=1wZmlkTo`)ZTybqwHR6*1CodZf&-jB)=+ECdA*ux}wY;j_wj&mvWzG;w(1e+LYO)!laB7XW^E<Yz91||FOc*UkgNcH8&>3BGY@SL8W(A@`hhnfhWOa(bQrGYSK5B2~B)h9RZNJ$D*LBS|H_jjTI6(OjyM7vV&SO8zA-vf_@aN-6z$ly-LO1%l|^s*`F9JN{501mL#HJ%9CDqClzi@d+Dx?*A5f~TJNg&;T=w%OVoQ>UViyOi__{cG!f)M2-gpuQ=)vkJE6YO|ZEDTqtoP>4yJBXVd2;z1DublkbgU8msq+)cp9i+1|wiwG4W?E#X=C!jQMCtL-P>rwJU954A@Vz8L!H}A7}c6+*efIju@_#d8PVKv!(_f2<?rgi`09&5CYA^-{<mf2EC)ofV+*>T?nA?bwj1JKpSR;;RLG>nw|+BDwmHlU;4M-Wi$K+u;2M-aw(lN}&qU%R`!Bq<IA?ILAJDtAz20X4+B3-n^aoZP6qrE>dEf(q;E#9bTRFdj(mr%^xghc>Csp4+SzBsF%lkc`pRsM71hy#XlERtzu#jvnAC6f3SGIVQ5s0;9>^e#T6bH_CeoPCU(*F@wEH^`Shu+sFu$17m{>1Lk#o?VtJDiS*c~S7$Ox5(!2tz<ZN!yeN3y0i6|J5!2%HKMGxyMMOF#U!bE|S@e5-aZs7+Bhh*V<O2mbMVLbcSG_j{B=#%k_8BGfRw0~m4@?x8#S}0jUx{$?Nm~i4;cl+K8+39QrQ=)buTJcdQacSqBcmrEyyx;kd%>PUgbUsHKcIJGvR_D^*I!M4U{nB)3Te9(bJt@-rhx*ZmMTQEYn!zsGzll=xL(d{ZJscL*^jrB<RCXhpi|Z4>{cs}k7^rvJQdop1$gS2r{_65%ry>gcQHLdtk6cHLvhJ?JMVh<&Ew&1*Wy<{pgs&XQT>Z-sNi4Y{`dTKVG5|#i;QaYTy;OVuPSH5Z+k*YiUH<dD~Hi*2uu4Tc!`f?%YW?n?<oWAu-jSDK6nl7Ys|e#R(O8XaO+otK$IW_kH<Iu6Sl$MCmiFb#xnPpMH3;f%B(E7OTg_N5=OOQC@N@Bl%QKiz><s$2)y|->RZ2W^Y~-p#->ZrO<q`h8L-f4ZUToGE1}gqFj#d{*;?+FSPb<<>sug=lxI)mv~{V$ypG_L&2Gk-1s}~Zxx5RgFZ<%4rdOmZ!&bTIL)Fa9?{G8<k@SFoqmv0%C=!xZAeuR37$434Ld2}v_Q~Bw;`pitQ<33k<c+Ytg#@W;X6QLy`<R7ziMJDhnrl0^jJ^zC&iyx&>e9f&Nyo8yL-mG1x(^-iS|d$g3=pf3)Ufh64=g)q_;8K`(3JqF6-+L-T4VB9iDA}p)uQh-3wPD;ITS;oaBOL)N4gfF7@jJ@fapmAW&*Y+!7<g?y(URA!?ZLq)=m4{!j~PO4Mr^sCi4<49I{{H9(AEJ&eMLPVuQ2afGcx=aX>}&%43F==*+-pN3N6vRZ*k0EjvQ=H+FxYx#<Tfhah>H!L=TM5{pkb)Tk_=a#I9(6(PedLl=twnAi{RGFlqVWJu>3Bt*}Amy8TB8fJ4aKUn(&TCo0DE5Rhb9NXb(jx)@hG<-Uy5}Q>y4kpuOcBj%G9sB0mu2HWTCUWKJ)<Db3GYK%^y-w=adOgArS<p1EtpYAu=3!~~bMp$eH`0&L8Y9_#Jpx^h)H;+laem&g@QA7(K6rvFmTma+QNy%n(nBUOU<lNeV|C$;KfUm0wDxnHgz#PKjo~7Z(i8sg1gfjZ$mWEyMZvizvQN_xTbIpaSZhQBjI|$(b!~Kk5+OVv7EVEosQnRf%80_qdxS{yg37Rh^GN8q;|l&Q!}KPKxU?QL_91|DxXRPTg%5LVB+&Nj-Y`J^qLjj2)M#}i>1lLjxfWO!>2h=+V3M<n9mVG<AKv6CFwt>yCMkevmms!TTPayy+pPFQYrF|!ap{Nr8{_VHNs+!hBze9{RU@j;f5dL~%LF5JSWs|c_<1=PG&^WgT$Z(w_+almeIEoAq;-~CI?mSGf}iYqKRi1Js@R~hv`=LzTT94fagJ#XMsoQe){@0Up0Cr+AYCnb$YMD7qwW}NkS0&G1!{8bMMXK1(M|p01yW!-f*gd}qzTMFHAgs}2D_GJM?Z`+#bhcog%(%ikd=Y2Gmmsd3YfL;F4#u6Bw+AqSE*`RQPZ(!Drlf8oQnyV?0Jn;gLpaZ5*4tos(f?K6j`%JhyX^KC)+Z5?w8rdX{FTFe@%5hRj{PrqFLZqkU%l+Uqko(%oI@NHtsvckxET}UGk=kBtx|UK*JNNH9Qw%vdB3*(NPP?vIMrHS*Of_`i57E*5LI)JUpqmY&3iP-Tv{9H`|MtgEBeR=av|16X!ktFRF7g)U5>1t9MYW#=T(V*ubi_*7qsp0znEbQlSy`F(%#)?M^Dhb6Y+=L$Yn`F%I78`rXt~bRgs(#~7ffKjvL0J1&ZvYEG(+yJbY)SN2c2m>qoyWV^zcojwGHEjX$panJ9m$SCVL&MtVCh07w=3U=hcF<Cn&XD#V#mfF!^(!4D4isD1$pfZiU<&D->?Ae?LsoheE*KV&ETUka7ohG*8&Ii<?wH6|k$~~8y<+9>V${&PY!usI6`zIUM2v=G`zk?uw14p$Hm4%aDo;jsw&LQ&5p!(DG^dMs~U2d@D=n<2kd}>G6m_WTI8ust`^BDK+c=+bFz;}2|)fV;d$eMD~`bP$)IqINCH>V&s-`1+iV|#FVFDQL>5ER8R!U&9bNlIVp#nj*2pxMGaB%b+)#7h)Ogs~01HeXJwOJOupn0n%5=OnysK>-G(cGg=hTka|c!N~(TRRw?lhA?x6YIQ~t@Mn$SrJoQ-1j@<a6yt$|ga<P5CzzNwiy(6eUI~-$4Bgc{XVvu(ikSOuhv<yc+c6@rHP#}P@Mlv_zkZ#c>>HOks3lMsQ^uTNh%8~KY8!5`S+-{l9aT(Bc{7(n>-I?Q02I@HYdR;E<ncAy!C*LQP&U{sNfdaL1svDGtAQ!h#I)~XO^J~+21E4_T~=~Z_b#b0lI8hf$^b1>I!ZZXY`*h8vT)6y0u=po3lr6;{+ORJ#k7V$G1f-ZKAfG3bx6x3pWzv~lk1Aa@yVY81T!Q74ZT!6(7OyqcUe!`>Y2{52#e~+`@{-JZ1}M?2azTvxMZFat@y(W_?~Pr(JZgZer?lJxV`WKG<dOqPw73={-ZDGQEfM+c+WJ7zzA&a3)k;RbF2vl{^OQ?3{q|(KrAjlh+M<S6`&u3e3Mqg?!>DBiE+y5OLi_8r0#*2>L=qJQ7$zg+Y5F@!PQXeK>dVdcp(WAT3a=|r3I2J85#^}i9uv89Om&xw!nl$837qHXw#Eytej`X3l^|R*V83RkWbIYFcG{5cO(D>YCs#C*HC2-z2^b-T*FE#spixA&ss7}z>|X6(M?>WX%7|HXNE68-pDQ`(&9G--hYA03?m+Zc7}<_^lpogmqX$MOHn7|;5d8jDk+jprAFAWw9^R`asfqGD~Z^4+y<OWo;DYFf}>95UayAC+c7Ecz!T<gTp&i>+ub1}iwSwxt~9UnX%e5MT3>D`X)d(<E}=qi7aRVpBzS%31e|8$J}ZS-(t(4n;Kl3Nhc9id04SSAI%3*1Q3eqaxL0r75^<Dkg{A;R)!9?)XwJm9G!-LZ$Z@rL#h#ADl&gm=1%z@y?&Wqxxz-ZTk;AFozADa2G{1ag9*6DrwR2SV@1MWW^52pDlvLyG)rj(-cFy@f%wlLX4?)ST=6+Y%kkRidSUMeL<`})uyI4FFp{=Fm)K*Y>mzXHPaSW-KSE?&>;7TnobV_S0zEbT{ThqbE^8^g&Mfy`BLL{p2`I6!cz3ACNI2MjGyrav{>X=O;;|%H{MJfO$vEan^5yFF$MM715SN$DmsVY0`11wvyC4M_abjOftXkhe7&7;p@fT8C50le9oX0l;I3clHi4{sL6u?f>JuH0l|#vu3Wr-9tD3u`$+mw#AxWl0f$y=Vn86puw7d?>T(VG-k1`iH7}E@Fd)40rK=3Rop(V+vT;5Ybb|NyfTGQ1R<Lj3$1hkCIYTdooWSt+uFtS6p-XGuz{bb&6=cr-D+j?AvEz5j3G<G=@PqHh;220X@+K`0DpB-abVF(JJp&ZU86*uF*TAWns^U{JdZpNm7<3&0(TJLyCNi*Q}U7&kAqfa52uLCC@@1sr4WPW!J3RKv$TN0^_?PN!f6^9b*aWd(Cm4hm_cZB?=Xu0c4&qqA|;j9t5(%Xqo>Db1v!QRQa!LBQVmQ%mwPh%^=mjZDV9M6ro0SEG0TQrtMI6Q$jCF2n2n^2>!%5Sf46I?+bJi<@ZQwR;&C1#ZH$iqm^s5u0-Xb@Cqs+&Nyd*_MTMnO`B7%0a)o`{sH!wfmXk7u4<oS)4KUg?WfvEzE7L%%v9=6Ndcn3shu%3u=ojEdgu9J)s7->fFGER=k89*#g4l*!+8SLSoV4a^Jr3teP4usSyK4VS!RbwwA3)j|3Hd@Qt0z-B<0Sur9;^ond|CN03x)~vC}3MJbJo0C{@3-WthR6A^fgzL-#`ey&qeX3;RNHpUj&BaG`|5MBR*g0N*BQg_rj3{cRcD{0q8V1qRf<ox{}xF4A2JCTKe2UAHei9`2gi5rud|YQT-6BVuDsFYY@WYwnsq1~s(j8b%qcumrWrv9Q#$Un^5`G6YzNuA(uh=5AU6=$$q(%_4~d!wrpfb?&%OZN)K!T7eL2esT>_ot-)LVVY19YaB*)EN>!GxphU-@W|fZP<PQXs7~G@Tdh*h^PHCQnqiAe-s4-p$;ystdOaj&H1s-81uf4l<7X^xB%wBnk<3eg+X1s)kL^#voM1)z(+VX-qElFUIP?3vcRA=%jTA~ulC-2zeB{{b`iJoc1qE}dy|kfHWa)~E5=&pHEja-~xawJ0OtvX%30N$T;sI3J_(2}^-H0j*8~dYxp~q0w^SqL;-<%t$Znvwdk@)$gf4+$9NQAn7q}Qb@@@gY`#dcUb=Ab;!LLd19!E@?#^)2*E?4>5GgT(<L8mt-6vq#@Rxw4VNf>ij*(@CMHVlwa!lul!IYJqhXljLW@0p?ts{Hna|vHBp0LCIp*gUa<ivW3;|WuSQ80aNYn|8!bcm6TOH|M{k}Ss4Z5BEJkPoKf0m(Pid)UOMFYA$i!ZKSIad0H!S@UOao8t=<6C>+?60sVY0Gh?7dJzgRwMp(lt$rlV#=@v^ASrf0S|eXOr$yOpxX5(hQ)@)IJi&(5FMIqb5$@JqP)V_K3s;T+c<r9gA&pID2aeYtm;KPOSwQb3%r!FbrtKuNS}m=T=~QH}<sHk6@ZErIn`^L~OvH@2&kFTM&XNlT{jU<KZ@E$Idr+y#1wvf;NVX71%FS(XaR;FbW4N^BrmcFS1m*9pKL7amg^TidVACalBpN~q1;*U+cl-_Oe+&;GH7)Ij7}=BgRnj3U0>&s~xZH3@-NI<y2>Lv~*W63b6R*2LvoJ&w@3Z7hN|stw|0nOIIbMWf+D;+^F=<A)eF248h~lkIj+lnJO@A3DubbWMNEeB^XBf7y?i*%DBTRe>V=zJrP7`lDsKL|5v%H7j|Kj8J;lZ!ELn2G9aqq*|R_PgWpNE^rLijYq2s()<fo)-4~h`X2}bl!DV=+DX%)G{h5S`XX>m?me%~{trZS5g~{VGf)VRR??)0^A$8j(n<HO!V|`_Gw=6*w$a^;UN9+C8a|$&w_3FH3y&QnD|n$zw>OHy5Es7rDD(bScZGnxeSk9|j{}mEN`+Asg`9f3K{5=!zv2Qiz-j*-KfuE%8lh5`ggadY8+L;38D*I81gBR@)Y7=jHS{F0RqQG&vYRu7S|C9M?ANJc<<Y-9LTM9(PrT25DjT{3{8-}HBa&UsYt<NlGv<njVJ<xo1mJcBlk-e|hOTJ0@1;P{@<R5WaheTmi9r$2Cg4HKk<tU*dPbp+Was=BD>=oJTl)(`?YA`RL+MNLVa-rGI%nCB<SAtbK-PE1VxE_=4jyXSi!1HKPyz+5-v3=SAmepsqGi?4+%|MPf&Vk)%f<`rk}t<eS_Ms)b{n<F#|WmJoq4Ywx9>wfFjYkaWSbz@(G)?cPTp9=k9g3?l3pz4uQz+-P&k62kz<`i_`{5!!>SWQyJqP`l)b{!aZMSQ8%1-X1tpuSNRw(ojiT*{n-G>g=Qf}|)-v~>03vIPhuK+5z(;$AW|*s#a(-R3l8{xL5G7}VeP#zh{is4ZN^l8dE5k%ErB(S!J`Z{LBrYSJT%U^RHSz*8EN3V7MD&C=MZqCYjzF@f7_qxS>E=N`IcB8m@(A~dxTE-_P&Ak^1$cQYG%d!Sh}PyLfH7r1*BMEY*#yP&THmd)`&d7t+U6TI)i_5r`099GEU?sTT!3t_a0CR}KS5^V)jxLDbVL{(R|6V9c7RYPV(mfK0r9nK_$S`L#htfT+iCc80lZ_BxBDYp#BIJFYw~D-9Slo3Vxg^rX@-S?uDPt1O>UTK1eNL{y7o>~7G5s!C3iH?J@zzcKo>+CWMSH*3fpcNzZ|id^DhQc^3Wg9DXS+$p%2DsAWb7;XMk-lBg=>9*I&dZu?E}`9Kx-<J%#j-q(-X;Lho@tQV?s4FWV+{VTReFC_fQ=MR#=3$!Xq&Wy$X1l<f+Pn)9W@ENuc7!!o9$keYDX+MBso2h}<T-tfG`1VfQ|3~rWzXIBJ{Hs1hM+70egASMoVrF%3sOA)|@3Q){HC<=saEJ+NTQ>%v!(CSJe(8$TfU1W9DaJO^_C3wfRDPUV$?yv8K`JOhD>Bn12k{(MQxsj&HE?<4Cex5NW_SlgJA6abVV0i&dU*4=AE2vLR1Y3DjARu?X8dX_<NYWJcsPQgoqCVHPVYwXajme1riqg1RY@I_ybzCgH+ToFKIH(p*33_7;t}Jt?DI>0$RSUZrCDaLtQ#7{1CqI`OnV2$(e8C1&Kus>)#*Rc&WJO|zs)0pu><1hTt{j~Mv13UF4%gC%Ub6tQq>(^F;<1IpHj~QRQ%+c$DQ5zdim=f6+a2oKdJAVEMouvQn@WFTT!kY4+}p8)4#e02Im~rd_pskGAo0+M9%F$IA_`>!K6oED4cV4xKF~NHNpjkYfB%WmK@E8y8cG{L(Xk0v2MU&=Q4u9Ip}o6mKEzp4LDd5SQD1(E7A5ADYwBV~57dAPKpt2P&jYxC>W>tAHB!Q9Ct#zcOlrsnV;iRn*BTT-5HOZh&P2d6<iaAK9wH@@PigfY`!5M4gOh`^1j22}8TDureZ?-8J=_h^lX%@Pz&g+b#tQ&G-ST_D6%@z{Jab<M&N}itg%)8J!yKjJ5-v~!_dBqL{ic_6!cq@>%;nW?fS_w&D0werIy%!vre7S5#RCB0aDa%E5ZsvQ`$sb$GcbG*os8UJZTjNePtIHP-kB6FgMY_FE`HpGuA*49y+y{HmO~fVd6)RGLHeV47v+MbRLxg-=<rG~Az{~KoRG8&t;?b1BX?g1(TUB(3(uB?An+{n&J6)Z6@)7%*i>E@!>ML40FCCQ<zEU9TQDvAnDJYUTMYsJ6#VV%Ka<t9Xmp7+oL|chhthuWEFV*VoD89jW#21>aV3yyh9ajKKW8n<KC}ntac`3xe&8lTu-@V;SvP8yl*wwPEva({?&i?<jenrFDKiVaomH8PqAI;rY!%8;xNMf1OyKUZZ4Y{IZSNThmR^2&skk7gRhj^b3;4z!4&tewOj5Fn1<=M1g1cQV>Z|~ay6o#h_>g$GQbuI_7l4Y?+h#HX0SAuyj7dSe#YqWN9mAr+UI^mE)-iYow0qpe6X<Gq6Jx@8t)GodvCr{i6VtJRwBc69Iau2BpoMRC%jbyov<5phuz@Xlc;4td)u|j$rnuwr1{E|Tgm(eZ#uv<y7^E^^tZatl4P8eVA<a)mcP!w+Z6fE+U{QpmyYLWvN;Hq@`Sg>f?e&q-h`f<O_`XDt*q$CS=i@=);chv(Z}n6dxN%jgfbsu9pe0u2yH`6Q+Cl`XX7|lk!)9Ak<bEFaPe!;I7ZsD}u35*+(nniD=1(32enCt#-s18kMrXk5YHYQYK??)oZOI)A2C@twtd%5+$!t<|pP-LI(^r4I=_+~4==Yg18W&{E##gc}PX8tGh(So+c?e<=(-`7pOeKg<b-G9yTY|%TiFG0pK!G7oE;uMQsEXQ&ZGL=T;`~9S`zDG?u%Czl<=n<o9SfQX2UuQiQ^*R%SubD!Gpmr&EJdbe0!E?Yl@l^&O^hrm5)acxZAt&7bqQol<H#IXzKlfonkJ9)3X#bbrEKrBBHUp~;UtNsxw((NYT<O=TH;Mu{v5|<A&DW>gUyrL3dol54-q>}&6j3!_&zpkUaU7N3o#x`9Bd^v=RAP?8Z>!ry{Q!NFtrpz^aOB~g{t&Euqf=hFgLEqM~<1Vn-jgNY>Z;eisOwB1nsjjU7Dg3)r<9(kAvFn>!#JX!d<*xA^F+56y>J^#;1SI$zb>BU*-`&G7@=;rsa)OJGkMQ;3$?8j%6wO(=FYXdRlk}CN7kF^pYW`CTKxh`e8(qt7>G^M=WbB3-u7BrA-9-ALn2#QhKKqB<%j+k=uoe590G+LWfT;1ok^BGD90BPq(|u2)ek2i&j**v{;mpr3LYA>He>2oqMG)x@;|c0+VZK-k_C7A$Fs_K*jePfYyJkdQ?QdF?t}G5|sD&t@j^9kv)a7S)pqzB(H!0#3hd|stlz)@S-#CxeeZkys!O%E{g^~NhoPzHlleleE*%c@;dSU9$pC+$@<pUPWlFh<@~`SJal1PCk^XGm~<L8hEXl~G$Lc@;+Re&EQGt6g|x#H1JAB~fn!w1V3Xt$Mj+#%C8P5Pbimy{WpH2|!fps7=Y)^QOmKYKR)!@5nLgB9R%R_mQ}pcQHaV=(btUz*k2uhn!>usn6hr<9i;|7@b}ZGjcfdX|!@x!HekxkgmsR3aE83MskzgE>7FE>VW&ml#+bhJyRWY;1s+W?b=@XSDz@f$U>1uuClTYIAc3uSu&SsQwMryLb&Ed}mRgGGm2^_T3PsE1243x`M@;bta5UQI^C{8n`8&Z`>zHGRA#K}kT_>f(d;RoP7q`qj{=qC!PUFio=-@va(_ULQc7&`@wi`1|t569GRl7vNhEQiY#5nymLZyQ5vXzUI>L6LYNka4;{<+186-m;f-2mZsQyf`#C2x`mvx&dc^p1KJS=qzXlm(6-$dm<!UDeSmmb6YBIv6eqLPtH4>VIn#VjUDc~y~BC?5sLSl%*$0UFw24!0Hwodc=Y&aqzd}sAg2LN{+wbEFS$P@<>aYWQ>N4B_z&k(Fb8g2Og_Ay5W^>n6^yuhxaG@}ZHYuj25>-}%1@||mojUPG->bo5yyn*ih5|QrZ$mjyS5wizo)w#f^8FFtXU4HL`x_L3WS7)zPl3bDwq`tb|Do~9u7gI^nb`Iy>M1?V5BR;)kBgPn0N<Wz`tQ!de;|SR$P_~0eajvA)k2n+^NtlJYa<8MKVY^=CF!DDm1$>1?O$6D~j;O(K`mQ!?ATqEA2s2Innc-MN|=6e31VNIMLB(J@3J0c@@n6VHjffLmRAUW6>L^_lUQz*acmA!^gfs*Y{Oai>=n;$Jw5Xy=$|<%di+TMUztI<(oc3KNR&Pe6`V&G)uQP*DQC(U2-%=<o@o7VA|xnBeIhiQDKbveFlAYLIQ)|2&s&2+XCq=0`_7JF4Ky!aZ+!z=xA;S7oHmvApr2>mNad^D5!BeNJkU0AjmU_VCw0!7sZJ!u-ubbIQSSlo{ZG|#T0F7DrWC#7rd`ZRhml`)m_i<W=Q!y?4@=mKWDa1>&%6DCHL&O#@<S-pT#!02S>!MThD6^;EMA?kuo|_4t0{#X1iUL`X%uh!&m^^smqR;=NSVR6iB>FiPkOiKm5@khhDtA=C3hua2JUK0uuUXLGiDEFh`d!F&3#2CHIMdpD_YNpykN(EGZy^5S+ToB&}t4)52SM>GWv+*;Eji#HwGLJdD$w$z_e63lemn`SsZ0Tww&ON_I%0;`2ru3rDw?k=k^gy_@USX!&s`u1olH$_SSxKXw)^lFJ;;vxcEIbK<9{m|is=;GD;5Yb6X@t(5{3q$rcD01Pe8?P9u)c^kwoVr4|y)RUSszTQPQQ(?c}*P6KpJPQiPt{0Rdk_*VVUy?~UP#t8oN%<MKeqRvSsdcZ+%eJu^XQA&gsLNHd9|4p+{T}$VT2rg(>Y}i}Eox3D_x`Fuv^gE{LaqC2u;^I#qzA)N;9%#9P@)KoSMMDN!~9t10wslTEGc?jhDTwrx9F+$fB7N@Totq4Kar?oMk?zf1qAUG@G!`HnVEbEMj9XnC!KY_S{{@IUY?W|w+N7^-t70sd@?@%#vAM05+J)<@3+z;hfYv!5l?bv)C@s*UjV=Pr`_`rn^W^Pecd4l_`Ph?+<-S~2|%D5pcC(XL<dEW@U;JatYPE%XOCg+10~AK$G5Dd122zpjzSx?Q9@x3?MLrCwU2g-4IVM(RcZ<w%*EP5d1#TB%r|}9=34tS_KYj61*N-1W6z#OBR6bc@F{T;vy<<l9_#Pw3-X1$@|esbz2&x@!lQQ$<7m!5C31G`Kz+sG{S|F@d(h~ROK!By56h-v<QhibFhM{d&Z+jn?g?d6q=Y#1HZ8r3)NbW%{=mn<A4K{bKIRGkQg69Hpw|iIcHSEtuAY2edhn!J=#oX=d=C<1iUjo00=MXuLkV-0h0D6^zAd^tpEh7ZE_EeiWrb^gvW^LEKUZLY2apa}IKwtiG2$@>2nGdfl<8ePI_EI=^`1=)ukWCyui)LW*rHpOM8e!QE54KoAP-hf^;)D@2Nyg`gYB~B)&SrA1!L%T4T<>C5DqwL@Y4E=S(7_7-q_VRBgf22PLDk@gYk;L;S|CVCZgmF;c;ZO%bjkw`YNo!jgdNDek%n-lrzjo>gES_T0eIQSFVKoU4J|*!N<x#Co>wPz<y(u!9GE(96FW;PUHAEj+Fnhk5`OW-bU|Z0kEa@bi2z13=g@XR0q7a4|C~ttn8ijdG8pbEC7O+$4QT=uL<lAW`;4;bKVq80ZrY~Wxp*@euy_J)h;~6R=8`(%!)7&LKNgaW<x4B=T6uP1_mK=7wLgu8<!9;`NV;FSR%ua_Q<bAzgWvsCma}#{G*2DsO?f<gX+>pq=A|~{bh#p|DJwgp6h=;Iet3YuG`4^-@3-lPMY)rKI9>m2bdI%pE@X)QS4l^5d7xPNtW@E!N!Nvy;>u|M2$iZ(}yV1Y-n!kT>hH@1{;JqHSo_0&frH42Eq9PMo`zQdoOT8CM14Dt`=nn!PuXyYy!<G>P**?PT^-5&B3n%K!~<T&H4;BL$|mXqGA9O$U@?+jf(j$SKk7KWJo+FT#aN@OX``l^ed&i8?q5=lD6^kIzh4O03R5l_U(Zn4}}1{2|9a<WW4A{#q8J)mANNkt=Y7pz?|Nfn1d5#6TSY)_JBd*XJFlmjY3ul_itSo^=ybtm}1OJEYaU3jGFTjscZk}k^G}9jZu4)Vfx$4P=lXWxncmEDD1b`G5*bV7{1cL_qTJ<1QfDy;D!okvp_MIKVQxy8tQwtn}!q10WNX|+9(|m{R5;5VVWkbdAygK!dC}jhE>X6DaKzw_}`v>17R5_)CWQP5JMaN1b_D*H>d2h!w%L^YlF(PDi^#E>)x9T(`fH?n%@r;xN4%}+d6DqAxrEjjy*9C;ymU}b<?hV?<y)d&#g46>hWyHJDRv(QzK)lJ|g$nKrae$_uSV=92-MKTT*)o{;RTWIqNNe)soVK#AZ+n56mBBa&M4}Ld;rJdG}>l<Yh6(XM#ul-mq0g1XzBuU2Z_fL#WcPKuY{LQ{KGAAiDf=YP8vBJI#bUv}C#W#Fou1`Lv7bSdV?ycx1wg0)#*UD9kQ@qldFe=3@ui7_IgjoKUQ`$qB$)q|giAUVB;(`K=xxIF-ih=2L*PaP*b#Ze}zd2b|?lMhHP+jGm6GU^5roDUU1Ge99V#Za~^Jn46i2!fW_J?F9mH|8y6a(@611(8Q5dFdqb;3W>Xtt;XDXe`yhS%%gHZdwFn=>LBv*4jEfX;6LE8%7J$_Oz)~$E-hrc93cGF1qTLZItC~I3l9E}#||<GK&Y|RM}|kg(xO{{$cpjsm;FEL#OExuZ9k^uPEkj*c`Jc8Wz=tmV;`!m+&i0D_U<ACE-V_|%xL=7B+BnLifVvWAjc!3HDwfy{W2eaX;&9VhZD*Mu-DxY#7!+f#+}UC!YD7ox(ls)2GFYJ=Mh;VkPHkQFPU9)IgYHWHbcoeK&>@0Z@3{nxvgysuBqJyJb9j|#By_hRsf!<-)1A?8ad&9gMUr?d}OFI1h@|Yh!^YTs%iNPkDh@0JNo6vLoz;3`k*mal_{vyJumh89-HvmbYb;%kz6|gjG(G4<VF6;vRm9Y`KjDga<)CiK$VG8gRf`RjC$2&#{oGYX5J#a0=Kh!VN##KC5lZ=)aj`BHyCuWw8yRQvHrGS#e5jYwBg^w1Ww3cPKq@{DYc=nFMN{xVBjP#+?u(Ri<Us|Wi9oVt>#55mj0;$jRwTRp^zlCI2x7=Vs^G+O%?9C*ujW-cFbr6^A+O4?e4|(63|y7m7ie0WjtCbKjge+flMx$Q_^mm42=LmM(Mjk@`vS!sJZst6t|hkF3@H)gi44+`yTF~*9W(xIi}p9=CEuK44=&E4B2Lt@kAXt;ye1v%0LE-d>HsUp#W#W+B<Y{tuSyX<rJ(pi<hxFiwAFgxJLU1PzM#ZJf3;{LDPto>%oT>gD|S=&9c>DLWTnvDl*X%G!*|25Gi#~R<?4ZAX~Sz)v^XC&rP6sMgj*<dI(~6gCW;d_`HSY4U+Ipq_si)Cye-{?af*pQCi*>g;7?yaFt}glr{LYvy?f!2ede4)F5P+^yBT=0m%vENIZ<Vy`p1n`c$xR0J)i5q>P6GYd(=i=<y~k8)XU?0Xn0xysXu)+sopam1b9eTgts?9`nwHy~GGjN5XS8f+*^1d#b1J{0%?fTpd%WHZNMi2__VeHD%(uit7TxJ8f*9o(W4aK=q(}XPbEa;bHex#bP*owooEXq7L6ylg?q_#+$+g4>!PIlAH`jdghYw@J<Y9Q_wHao<RPOPGtJ0uT+Osw?!)y?cv3b2MJt{2kjyhb)z;o4%Y^|XCn4Mf{qTM^Z;80tOYa35fO2Ac;49nW62n8wRW`Wv2vIP9%R#nbbmy!E@2`PNC{T7Py=08^&k_1b3Yc5)0m?p;YDuWM8ch;qOdXh1gS2^XE|5I9Ye>XqM{GlQp6AlE2c8gDFW5Q>)k+hL22ztLb`S`23(aDb`aaP7<*Je*&iY%#i9;cSS;?QS{v_tA$@2#A75839z=O%L8d}Ttwqw<<weG1hLRguV-C#@j|ovND|`M8S23_q;YrL3m7PN$s~3K)4p^)gT7N-k0sgtx-vn0xwg?^4iIRvBGUIDV#_&J^t1JPxDcMw3y`xO??bwp%QogIEAh@c5?7pj}5Bt9j1psGDCGodcIs%9R#?c*XNI1=2(P3){Jgz#mohLj#toJd=h}3|5=$N1j-(tMt69#%Ezb=qnd1H?}*>b=KeiRd4<&r;>JtCq4k2|?;M3)aWXcO9l-K&f##@%ti!(nwRPPYg&rf^&=0;jlF+Gio*cal#IxR@X?w2Ab6HR`E{;iv0>la<z9Ebd*$D@}A=TnhS%R~XY?3}ey>$6+|T8BIcNk*-T`>^XX<eZh#ac6^$AcJ^6n?sWcQ@{Ku`5qLH}myCf_Am48FdFz*nST)ix6d%##w~TFFL5JTE2sZPoVh8~>bl<XN1}E|gQ*>wQKadHBbmo2Vj<<7`T3bLJTH9(NIfL3NzG1LhqUh3Ah*MB8{5Rc$gDj&Ob2s8uBo}24L4Tx+jGT;oCy$-QUA3#qg)vN4Y@OhngFQ@o+k6yD9Rba6U_J42##{8fF}KE|5}34HHG=vEy#TF;!qZycmJ5iNosty&R5b0+!q%j(E4wNF*cktTh3pZ5gc>K(0=-B928^x^QNgDjUko(Br=Z_;bwjU}JFnZqJP$z)MyVhbbqAIesn0C#F4F5|g{=`(^jZNL?KOU79V0B?ql~GpZ%k>Zqw@-Ig`lSae?KB!5eqfPVD^Mzbl=LKm+<W5JsfxN&sD1dA(X4=vgrp?PY8Ns{g*!j@{dm_mZ@Y^1M;AFm_LlqxXaxM7G#-wf_O?+(a@4RSNKCKy2Bt)+X~8kYAsTW%9M$|MMsoHD}5xU<2v%UNK>xBRYp-YgAglv5Q?9_)5!z}z8igQxF4A3amv+fG5d)hJQ0<YXP?S6DSMC4&4B=P&6Iauw5V?9fs;DO3&;Jrc15!%QH@kw#jtc9?<TN>4LQ-v{W?d2LO%f+d>@sYG=ZOLz<-5x3tB5q_1jibdpJ13dD_JyU3fCEV+g98khVRsLg!0D;TS<aF4pzzrmTCthjopd;6(odoU<T-s)eMbxH?@BJ_Kj-IQcj36gI9}qs$r{mv?Jq+@h8uQaSDSWH_XBN(jn#S|(BtBx?cKwLybB0A?noYCsSxc)7(F)6{$#okID0=E&uI0TM=QH+@hfT?@hSo`}u$GZ<^0Y>;|k9#%z<co!#n3Y`ff+>&|{ztGQdc~Cv~b@Z@P3{PoG0RqNQ(es=1XZ;O;LOeIRR};!iZevA6oW;(!QT+3nFf6*T-{u@UBwc{)R1i(}WOTvMiLqrWiB-lN^KkTWkyaCHV)%k&Oovd?yV%g{PorCST>evwj1<hwY1f6Jg1giCP<AP5O=`T7v4e|<8_pst&}rh<c=b-@_gmtu7w5VfbwtJ1y{ZcZs(r|_X}1XD2h91OZBB242?x_?Do&jsMHC7%SE7=;a!hX^g%pkSx=&xbPZA)Tfvtiz(QiVx&@=|`mMa?3@aCIEs0+vhAqY|labW!XvP<-m^*cKe>=m_==K5^rp4&wecXm>v2ooK#OJH5Xh;xwH4f;TrOF3$~akJ~FUQo|bfx4)na%JTCk;0|W^}#qtuqMRzR0ZC^#E9}eTg!L=r=VLnoX4Z(R|ge$`gQ<21DQB=yC|h_AP`d#Mj``ZvXV5Jgwm)b80f>cGMXnmv5=donT7QFETq_eS<MHXq>7(J8Fg<n5uJw#rf4yzKpjnk_$6#Qm&FwAwkB1mssHfEnqpuvFnY;Tl&q#0(XzeB4tq*v^VEKYNhD0ghlvndJBxz?6zD*hXrtZ;BIA@mA$Ej6iU7S^Pq7>a7NV*JQ3Ta~;auW@orbg&Cy723cD+aUQYvau#r&nKk7^|Lu7FR-F^e(pAp+aic)gk7rTkJvXjkcFc*U(242F#Rl0J*ZGOZahrc%9W*V!FSU?dfHawvyF6TxiL+SIW(o9|n-g0|9Ax#856KIpShMNen`c+>2P(v4LtVLK(8JG)H39ZOJxTUovF6;KXAm>QDDb=cLDLUBte!uqLa*&ceL;L>oBIua30lP+CI^ZSf=_)Za7H($GmytDCJvO6c~MU2$xGjSwJCo1c-mZ<0itK^<UC_YdHN`r~6xr0Tm1&{{mIf)wiYelUFl;A>ziv}RZg3dXi60#%8yQ3l@IB9W5*(jaHi%jV-ek<g+ydxYe&cvOM?0}Cjl`R^-wuO@xg0WfP_+qQgM@}DHR6CBvpy^9R4CS7NnG6qO5G8~A*lg+~9h?>kn7E#DSjo;6^t8RVKh0z!Ix>e>-`Ip^TDcCf>&k7#z;lFZQZj7^Py-fnO)>0%Sn(`Xp7t!seg2C^t*P2|-)%$zVjCm1p16meVU)!aI;NN4Bi>?PDAueMa)+U+%^0djWGGXXp?)dC{^)R*Gf2q5G46kERI&*W)(2-TQhpgLum{zqXQW*z6qe;KQ~&cnlA>xp(yPtlMpgERzf3K&&+@sGO>~14T-^HQd03?xz#bYaFU4cLP0m*=EN@POFf;dI_`2Gv3Dp1Wi-|mqFq~Tu^qSD+eFfywj0+4O)zzj(otzDWS&~R!4C^MPI}npP3V{py&<0uOX0nBr6BVVy7#^&(WQm$9rStQOs@$fDMDbK2*28Y>cVk3FYcyj{iqB_0WJh1eMm$K#xI6iX8q6vdt`O{OG6I11x9BZ7A-a*!vP+0#$h_6ER3$PbMXK@qk`frEWW+aLN_3`tOL_#2$~iJ9IFhN%BXxX{Ggd@oUPwXfwIsC}))O3k`>LQo#Z;Cd2#-`<DXT;y58Kp_!}B1ya6<{OFflKK7nd@}EdijlYh>%hIJ4?2g}#pUUt?myf7g(F<lLMi0$^+#(3xbN#oS-j-E(L|u~$xt6A4ny`|Am_)fc7M96z~SG*8gnaY?ufaz{fC`rI2&ztqhn?J_lBklpvf3+woTlZH&~1)iuyt)7s&LBq&1-h>B@IZ)8lwYkh{3eSWD!DSAv7)PJtE*&>}i^j#PN+@;lDvgp>pttlyhp~ZoMf65DTu8rRCoqMlcI?Mi(!XX5)JH?rN3DAW%$}f6Iz2r#hhgj2P@kjmtbOf58i*QRrd1KL#4#!8ax;Zh$nqfZRf2t`jokc)vlHB5(X0$}C?KJ4C2*g-<Ka=`!T~i<kD`1ETpxKZxLzKkzm<_hbmv0~I!<bZOR#zpH)odrsuTBR3`ao_a(AD7_&o$geC(KQRmsF}e|)2CXj|A8OIVQnPwcg>JpF&MZ0gMZX2e4|ope?iaJ6%YdB4>o+PVAqo3deJRW8oIpS@xD-cF_L)y|ECk-X7_2AL5DvoCX|)FmEJ?&%3@R8wv#wsDG%vTuG$7kh$hUq(z7_KJ)Wu|e0i@dSn~6gLmj`2R&SCAg-^-6@k=Sd4lw&X=^p6dG>OJbt2eE_yQW{q+!mdUX2onmyQZeCH}(fZ3X?KMk&#fo+*_Fe(OmuQ*v#49b>)vKE59ED9I{{N~~W17z>ixf&~vIu)IS(_nU(ds|CV0Ba<Tc>>=%F59bmGjTJ99EvcR)-a9^4Y#ed-d0Z=nk&Y#@Caz?^TBq1og{6er;50eH6d$2%FtNM)8Y(_wSD+nu){|82ewtZ<{c(%#t3hffBVtOn61Af772BKk6lK3$)IUyXb$rRy=6z3zhS$NtiMpqCL72J0A#qd-zPqZwJ#+k1c@NWQ+bR{A4|kozhQynyD%c<^FX#0cK(R1Fmd`Cvtq=mJPUtpHmoY>v4^k|#(RtT|LLYCQ6%u<0gEEi6bXusPV^@1Lj)@^c$HOR04pwr!nny|5oPL3D5Z7WDVwJfv?~WD^U7SLuqRr6)Q*PMMdzn<wu=1Bu615qCI+!``wI(M)5!x_7R18$zic<xr?G>D4Irq7G=lR1>5&;YKvxb?_N?pb)=cd*y-u^p@*gq#Ky-<Ko_B2gi`E=*G^>^`=V|~@O@D|gmPo?Ro4xT&FMqIQ3?}5q6JH+?=v48$h$J$h8Wo~sza*0gSF#$ncKebmdNrMj*TTIzSO4n22D6jrQV%Sdap~G}u%X8j!U!&O$Un%40WHWWJq%3yBz#~7Bd9@No|=2CeQy7hR0qfWG4{C3177`HWp|IK#%I2%sy0@HXQIE>As;7;1M886MYT#qtX^6*9UnJuXkcz7LGdD3g0wxOuB@KnF0?ljzUa27U`dvweT5Ns0AiO68_{<xD;)Q9YQmi^Lko2U+&ov>s5$Ec;YxwG`gXKv)qNtjHoYGUYHd4?vy61OreLGzu@8&^$-^G2A3ZA8;1DwghbFX)1|`_=cE^v_(7U2REq;Eo9WfX85_zVdvVo<2?ZEM2npPoA2%U9P>FhwP0>F=fVzi8(Wf9&WE;Wgq!WNbkEnY73u-G}t^3i$HoPUyqmUCxHI6a<~aR@SsGYln_plG_YNuP^@4w@UTQe?&&3K;B+P&mZ7wdR7j^>m&sr*B)Y8KSY>fno|P@?Y7*3i=gYSgvEVY8*<;t$!Z>23IX3g(PDNVblJUFv?LJsvkMDiDFTp7vjE>fILQTB|;QKO;cmB2uw^qPzsI#{cUw%w?6>Ed9Ja7q#~SV3;sdun(!w`taJ`T_AikREWqOdph!>90-vIvLvIVyx#%VR&=~=$h735-Rd{+#uZxy=-WCptHMoNQ&(WLv9|&XQ>@hsuzJan<!G30Ua}*0|81PJ6jRp|^4(ieVfU%k~zOQIxoelX@#|x<qX60Tchv7d0N)(Agz7;L*of*1)qm&@a6Cmp9w+IvT1(!}tG9EO_Blm5cpiosRomm|{wcy1-agiZ;q4`*GvJ9u_+o)t=ZCCR!)^Jl!f}VbkW{y-*UZCSrqPq+*h%*P|*gT&-uHrP#oHnmug5b!+GA3+KvTj2cE7td^XWbwuQnofGLe;8nrK^j^U8F@h9mhLE*$T1x*nXz1z#o7t%LQfzP`iZyvoLM-=S!AJL5)5-KMZQuKGc(``22G7qf*LJHjU?G!PCQiFzQ@FU$anO#fHp8n^3Zw|KU;GscuU7aG6kySU<8PH?qdWL_-#Vam5(JP~EIW?kNR1aU>xxgIZWLIR_;U-}4om=g1rwq2Jr24!VJIL4{T$S+xoyI0v6oWNG=^G1c}!0^o4XFK5IIlxfsBmegI^2QGJ3*QSF65JbbnsoFDMF2ZA-G;n=RzP+mF6D0FS;<JM2e$x~*c<5GGelUR7{UXuE%70zFv7!zPC+>+rW_+`&^TK+J<+YTXLX8_*JXzxkxTK3KjN>~H=$3u2SWHX@-L4QTOhu1*cU6exQT;?_cRbCzP^Qckjkit)gP2P;Qhmh-0acjWH%@a;dO|YWi|N02b$N{n<wNl=N)H5`HN~ZLf7sBi?BTKaPEC+{1R8P+2H4la7Do50j<GVLL6^NyHwRk$;MyNsv)Uu{WFIDZlF%O!+%5)?VX(p*kTz7-)3c`TL@<cGTM=0Ui^(Y{EH4E^L%au_syWxGa<V=<=9H_y-DmIAxEvJYI(%rPIl^ru*+9t1n(donLW13-GjW_i_oaX>#Nle=2>Y-~z920f#BJNL`Gvi)flnU}rqO(0(i`CthL_KL&CLS%9_gk#WVl!Lng0{zip?IX&5&C7rsm<GT3s~g4ZFDxFun!dDuC2n5*3w1mKk-@*Teh42avXTN^nn>jWmFOokTIOrOB|Zu?d5kAbu{Ts}==`08iq^5N<lo7Jlh89q!vq*SW%r%PY_%{p`@GVvSh4p?-{;hQI8y@~~&$g;l>RJFC0>Y7><=JhS*sEjc&j1c}hgE$PO(D3u1bEfIkxOdrWZ?8ha&WoTL^sm-pi!0N<mVXqW%VBsNAC|&VIHr`H!W>J(Y7|&PHG|?rC_>>RfW;}rhqzb6~Jd5z63!KP{#e?!Wv0?-(X@bx;@-=f5Y<K4qnpBEIi}DTqUB)F8KK+3+ulo;fm0>PK{ht(eK^Ur@8|HcX!@@*`P2+<6c_?xll6Hn7RjSM#JlX?CSP55(%Ii+gelzu4M^xtbZ$<4_yHpVtRSvu&kj`T}lG+Ppc9v_`OY5;rk%N-rT24z?kfBVHTRC*kTRHdR5sJC@lkLB&J%aJSkoYo%15q-DurgsL!SX|Anv-u>FXvACw=6UqCT$WK!V+>og$WrpEbK*q3r!U0*v{v!^;&h*((X_h#L=w<xPWO#08%X+I)K3;s*S?>24JHct5Ptt$!)G-X!$-vgNwjj#kLY-GkxW~lhLE5?vc-=kzL1cO*Z8hjayBNN{BiFmE+PWX9GP;cqWtiM)Pf_>xLsQc@Jlm?E=HJ$lcSJFKHl4Y=(fvpj^-ezIp)Fozf16W+a&*EEPh5i-n@WIS$R)ZLb>@i-SnQM5xRb9AMyGV-N68@MKn^&N~C)Sg0i$`dQN%YeypIgIh6nolGHPMia%=A>CUE8@NzxD$KCCoYJrhHYt-|l`--2fE;;Dz>?!qkj%2N$xp{V*06O*GoIQ%uSieTp+J&!h>6jiE_M0*L!tu4X;&QkDdLPeJN&SNP%lE1_k_*&+?4;OBmFf034+5Y->yb5jUkU}%f^-=USk2monP-Xu#5^F{A1{z-8%xzAQ8O;eWYz@`+Eryn0|qQQ>hQ>*o7}YJ4Lu)&UWCnceyG=dwgLO_>WmrGd8`5@^=Bw1A?H^GMAnfjUQYST_CZ`CnUeEU^_3OEL}hP&uHlr9=i71%)kH-z57>B+-d6x*Y`dE56LcWAX#=P6Hl!Oup>w1lz;^c;Br=}$hHl+PTVig(LDydc$PzJ;DH%-otr5%*_E?Rd*l*%a^x475^t8sepv!#j&6k|yNVOE-a6z9VI=rsUnAuSe}+7J4vh)okgVX?WS+Z_>*B*Is~VMaZ*aD$pzqKu1m((f7`4fX^p-AeaS+36va|+Uy<S(1QtAMQJT_Vm!ZM&8*pE|#e6C4~&#e$=)an(2SN|WqD{femetQRd{eBkb8AfZExQagci^V!6ZVT+ttiGO0D8GK*`DvO3vX1~8`(=GwFOJg!7V(=2&z~w~s{?892q02zM+)96y6hp!x7s;k<{TXgL?bo-e_vjbGu)OGnfRp8(Cy$u=V#Cu<sv}Y`(LlTm9@4+l<{g);z07fGobe3@$!eGt6>FQ**$3O7)zR+pE~;dI}?qSc&q)}1@8f+6%&20tO7Odjc%RXlN|nd_{h~2IbZQH(9lf4p1PC6%*G^uAm?2t9TJlXL<Kyai`n9T;3LuP$--LtB=jO!OeGHsG_WsMfbiK?=QpKm7muSx_DD~g{1}-;Wi;xWwD96dz<~pU6b%7ULil(pR7XA1N^%UjPC_Yriap<l6BVgk&~dHkY{&H9#Re<wH_Ww<+S`E0b-+1}UCA$sW%HWWMNRf%aku$bQ$3Lz)CVrMZ)fzk(4{0+#Fq;4#_vtkdt}hQup+C+dv9Xl)35kZLuGTh8~F;t5_iX6l)CnH0nBjUfI$aQ9a?}DE;3<=#KTfQ4seEL2Ih8xJ>b1QpQ;9a>!*0NVt|X=kiZ;q0$&HTT0A%qTr=eke*!takyTYpm#(&W8BJV<7~L=D9SvJWj)ZcscrD!XvCA+)hgMRh>zXeIK?ZO|A5?-?a?i>+SWY4NW}CPRLF=YQuIiw%Bl)zhhX`?7Ta-KNz4}xYA(qMw@bb^J<;G#!ZgOszWPQZDXWi1Fq$HsTke$Lq>oCj5Fc5RJTjjG~oetPsm|)Z{Cgyel7wrrLGV4c48!SJ@q}w6|s2PnU6<|$DXcfy&#x^;)<5mQTB&#7_^*Eqo@;}w6`LO5+<RN=t9Zw@5O^#0w7WHBRaU~1<)Y+A*kd+_)2UyIQ36`aY6XE=bo>Z}`;4C`=3#*#VCPy-xxtA*3ZZp|m8yy9)$jifq8;|*DC@<vd4yL)sTL^9JX+z!$$1cFN3ptVzaZ^V-PM~}I*bRa{T+)I8t;)GFwoy5OZq>Ge@8D1<79$ii`D^|v(4*q(b4k&NQtH9m!53BkH3Pyd@l>RF<JaN^wy^Yp_bCx~%S9kY7-B3uoXPDiKYS~nMujhKa&eaqTgEH)YHbiT3qZmTC|kFA(KcWyTrd{0xie(1p{5gTj!n}od=(3`hznm{$xzZt^4T$hB>I(J2B7qUdhK+8u5r0p^rF%-sIEeugBY7(j|Mq0P7uaO;XP>KIAgW2Z5i*lb0W7<!V_SkOzdQ#pJPXbE{JMJICyv!j{3V~;3=bKmv0|%XNpV0{<N>EZ-*RBKmtdo6`yPn3%V-K`AjJ$>b?!G)}<a3ueOhr`3)3B;@xd8P|ajO7(o){N2P-~ENZ>S-2FrGw^-~6Cn^^r%0q|U!mTX|jlD9ec7D9pCwR{QBF}Quyx!oRq^x#yltz2<XRH_b1hGb^uO2b{5!M$yp0fuz6}_3Y6TPS|dyn6*!yRu#hB_|0_X=|S-y{7|d%W&NGSGm0<gHS2-=sX^!`vBOdNkZO&T?nfJm2$Fv2-Ocj>&dPqqNa@u0ZM|-EmO&F%>!qrVwI}t#7{w-bPPnqTSA-))mrSGdR#8k2CCVeRf;S*6;gXWO)kd90BRZ>EkT%%tjKz<6G)84%l@8@kWdVks}ZjThHSy2W{@HhKU&MTV&aSol3JjTHcmfBj9_><U|6|z4S`U=5C<EmP6{kW(|Jn^CA1k)xGUxcbUC^O+97$oSmuY-|?Z+m8~~qu!^x>WbPNBb#@zM!_i|pvhF}{!7`Geufle)>wDvIs7*p|YqpopZg*iy<Gc+qYwp$+wA?@<9nUNzb3E}vd5e{*uS`4H)VkpqU-GRkWSAVc@#rwxlxCk^HdyY~P+LNss1kqbK~#pf7q97$n5ygdOOGPL4#PEiejsML2+5humta}LNG{0lU(5mww!&-#>hBr)Ljr9-a3pgDxp5{xKA~)(<*6Fi&B<+H=^d7@VO{W;rv?9+S14m_SBCFoCTK1RZ3nhhT{s-{&H0Fb7qiZa`|jn}^}hg>Eg22BFtR3BZ<KUItLWbO!Kt*}fRX0ua0;hMNdrlR8RP@c%u*cc$`p6Ysj6q@iVA9KU0IYNGyX1%dsxUj@@uI~KCEcsQM1>ol7McPCl-2FBHe6Wv+_Apwz6FxfLR-{T{c}|4E)vGA=r~}Ol}0KQ$ajO;7+Kf12C{)57R}tIOB~)R8~-9aHLhF4(lc{3B+hEd%qI?M=MTwY|8bj)<(p9s}Ms<DN{-*GRmFycDKdu8D^L{GdKi=1KtC*1C%u*$)H!=sD-i35R*dWDk>3nTGU8qhOm$@q5(7J)OW7BRNSbDsw`LaF!J@VUf5)zljiMW5z&xTvF+P-!E34OE6UP%ducr5%9<71a7+U-BSWjhVT)BG6Qdpu4xYI|VLv)U<5awBjicGPTsYpe&>8a>n~qfN&9Y392W^8iIU;S!uz-QJZftBsnQEnP8<{tS@Z;aO&l_{u8k;%@_j_D@{gR_+%yZSv@((bQUTo(cOhXvw=gU@g%O?55P90OiGcBhmtwm&j7@3$O(}RXogDDo(@w14orIt|Wal^>14q=lW;d6s4pOf8OGH<_q*&_VcUN_!$@0*OSefd3f4tbWXoy-i=NlYU`7o@5oC%KNq&5qZ}=>4E`(cQnZe9)n;JB%{!MppR}I%kg+cwai`E;Yi}@V#AGQ9(lpKD+$qjrt_q_uRjGkX;-8bMCxh<)Q+!vC%9%a2pr$2|3Yd_t(QVB~ZJVGObA(8J@j9e9(CCcumcFTFEaivqSlu#Nd}U3m|Yn88mcqxtJ3p$~ZU|Fqx5v3=j(rHa1i*E)AZTFrg#CLeVxpQE1Kyf@4lhhC&1q5Dz#UCJ#ua1e4%InweH+VrN9gR1U@7u@#+i4!VyUj&>k0w*+_~8?{zMg9r^4Ve4dg+$(-$2_-*iHjnLJyEn$xi&x@e)w%l-4(U3=k$vax`OEBkXAN~nlHZ5?`||kz-Li4po|;Q&Uu-%}lV>6c7W!X&&mBA0&#lx}H-=#6BXrsPbN^d=<YjNXq5ao}F+R92{ViN>{s?uO<+|^Z4@i_ypJjCS^!vHD?2jKiOMf5VliU5)y$E?nR&qP_jxOr9bJy-U_#S*2+5Nrq`o0YFJ41h6$^6eFdvy0UItLlDgR&&kfslFMe|zue<imgaoP*EqF5~m3QAYXQZ(Vz9uRjOb9V?6vo!R4q%g*IOC)r)><&g1p<;rcbWyjz4nA`1(tLqTLs0(4c6ZMA?c5lCj96O(r$<g~g?%lA5P6WaldLAx>xcSBP-fsPpV_OYHpB+;~s!+)0XW7xYWlIS@_|Lo9bzC@0GL|`YULZ;(CW*<1(uwKBbZR7wgu--yICJyqwYUUEYKccpM2_-d9;Gs7&k$8>Y>Ko9BqJuE4EG=<w#8&V>eK`S)S+_oR~d)1VU`#x!oUI()KR4%u??Qh*h!MHbyV!4ooF2q!@xK~R3!_;NN^SwCR|X66rj^!q~rX8HCSkZ1_~M|NJ!{};R1xYYfTJQqN#M0C1rs&6CjXPvMJe2N=XM0Wp#LTNPv{8Q2xyRx7$Ivjy<-t-_Fi4W7@J6G6l#Ilk#<+FG_=SE}H_m%#J;m@-YVEzRMj|ad40!zbMzq%Q5(n0(Ko~#58&h->ye|5+oB-C+74ZnUf@AiCVPpq84>&Ws6lLk+FyjRqc(-JXnW>`-4+j4ahQqQBcSSQvwvw05*vfVA4<mM4<X1L*W1tNCIFkLPjkiCKWh=2#13L51e3w<n>O66M#b_Wdslh3Mzo`5fbw8DA8Cf9gK)311JLm4j?hWEgu}srGu%cfbqaI$R|P@i4lb3^By2f2VT3CE;FLpxPU-DCYFy2K0ru3oC}DB^TAQUviWQ*7|zKM%?GCg^8uAuJTenFJedm~<YYSBzlSA+<D=6?G$Nmj2Lr^yM6(g1xj-=Sv}Jh7kHzCN7hJlVGaMxBEI2+q69!U~lmzNv1g@e&VjU=?iV8|{%|j#;NFqo;bkgCaczI}ae(D|A?R6|UK=M{~l=JI746uVX)d7i%s_w*>IqLRPr}@C5NTVa?tdslG*9$lH)BuHA0=UcmRZ7kmw$??V%gF|G*@zw!m&3uW{Tg9}&Ah&_7rye!x2?~Yxu1-ebZ=YTpZ7$@lKQOIS!OrI$2zgXn1S_)-+LN4VwK+L94ty?q%veVFQ5|nKPeeqX?12+(b<|GI56x*aNl;n*ct}*l5AGFv3T4L2c!)=pqrs{T;Bfv=&cVwdi3u-sA{orJsp<J4swB?Bsdo(*xVdXNAg0hSU)&O8t(c|6X+;cI^U1amLx%-c_TKx-G_Z?Anq=}?Xv27ml$XO@<QL|udlgX#6zKyIzZCsT#}G5U{@$X69q0}8&j*d&UJNPF)88PE2*83ZeSj_A-rzf?p}4?3lx21A^5EOz3vQEN~nD4JGZ(wH&{pmkS-((QU^(rI83^&{#c(uI{GZ@Sq#2csnMagbx|*jm`35UbtWAV58FuNQPpTRD2-+lvB*VH1-;M+O@f97?loWyRH7O*Lj?;EDEy)S1B(g^3JM4n{ZP>`_J~D-hLZn_QIV6}JK<d9rF2^V#%&ZgeT-GA0k?V;Wep%|w|6%ueu62BqCd#(B{TbLmDT&x8%w~}Hdy2L>PJ};9o($<;*%s)L_tZgtAmoP%tXg_G>wRiN$GfMb}$W|(Zptm5FzFjGlV@|RjP%2WN=@W`W3~cej`><jD6-~t>&d2s2P2(i!atbkKY8lKoJ=ih6zYZnv0vyh+3#tOt-OfxXw}f#vg;QIqNsm=%USg-2OF((do8rktw_GYjl5d*?aA%4^AQ5(a`+Zt|5%;+(W3*zxMWtn6k}B`shv{a}=3B?gd8g9LG*bq|-rspx$zbq@51q*T*iiFUqDULmHVYu@QwkGQyrmBAu#pQWe@#A=G~x#`M3#4LMvsa3*CJR7E7s=weRI=rGTRee^R!8cp*vc{0n4ram)9Q9RQr#$(|McS5ZiDbv!g80Cyn?81oHODk@$ES1dpOSe<fWgY%4M&;VQt{CM}89ABCyeJR-ZV}~5q7&saDV^6uWlamDqx^#&45w1(Jg0@?RBwXOSS}lj$nReBnkAD`q7FX&*X$__qr|o5LrwRPLgAR8N|duvj5RefCPhCwCmy6K%c9J3wa@2cQkwPod>Y#{s-iB6&k4$De`R5vIJ#?DD_#?0p*oLaMJ5SHPjqrgSy8n?Vq)l18z>!4s7l3A4-dUIC%PG7pvz>rLK;c8*Cz6a(%kH{G~^tMJ}JsGRqD*n#8kvVMK9e4719_CoQkrd8G^Dn6E=(DW<{;U?^{guoKcM!g;AX>6R}VG(1@vqqv2fim9ZDPbNSE3D0!hjDgUK&^te(z#0MYm^7o5T%D0Z+ZZpMm@7*ix;DfE`3>?B&e!JrBvG*z5dBwkf4Z$leLDMUT!Uqh$w{i5saMYqQ8uQHNQO*o;m}P!sv?jvIphO~v??K3LW#m1Xkpe*A0E3?_z2$ps3uDYs;ebJMeX%2a(f>gZXuEt2xub)xG2Cr!$?tLG_ASGI%{9-C&PZcyS4kc0)Od<CbP};puVc9ElD)ZsMEbh28^4R{+Ce`Ft>c|~!8UL6-BzHFXXc|$^(RI!s6dLaL6R&mR5(yb7DyQ?7qQ6Bb#P-Dz&sBUpg1#TV&ah^Pew=jwfxNq=48b_R%Gx@7%0|l1t{!7QQ;OcRxH+0uvfS(I67>U6891ng$og@uoEBJfoSJ3lwoW(GDb`)N0MhYlR`MCO=}TaNalByrBA(?>|%<j#v>vFMCjzglI&hzk1f_g-MhQQT!a$k;?y))1Ugit2NDM`5E($?BS;O9GT_ayF5rP_0TKXNG`N9t`>}yPevM@`QMGYLMq)MTzl44ugDC**5fWoAR_tQ$q9iVzT7w48Z4WMBQ0IPj=uo-1fZ@S~I_DF-A2@`FDVd6@tQmr`;{MOf=0y{cIb*k>6ID1hhD^uIvE-!0CMQ)bCz9hUnwgD@usMvezkL3jx5Igd2}cUO6Ab|TZu7PH`oY$j|9(&{ChT*!<^PAUT|Po}-t=EHjdJB<*jwbC81{VqHSe~^Hab-<xK9I+Do7RW_^XmD5W<D<0*iImJ?+o>a7<-<|0@4gp0wzv4SMutC|Bh^-i}~DCMo%(N5?L*I<MYYs@&*qSNSiKa&Vt}gX(CDmlgT4V$o8>0@~QfR63NNsCwAB&+@o$2jT2DQlMFMr9i`DGRRiugYAo0Zf_ZSSGQ_I1EDb;hVftQtj{tcBR1I}i@y6-`CA|Kh+JqGK1>?1N%_VSQZ_chF(SY`En<$VDFZ128i<iz6O*OMty*-W%4Ud)B<Z3o49peznd`F6)JsRp&=3wvV)*T1kUesnBMJy7Q(K!dSSOM^m5zr!fl(j+Np$@vn@^nUla2$-q)5Dk<w7w<!sEeER>!2+p)2Hfoy^LH&}!UEzQPD!+}+Lxu1bBo&v|Y<F=(h@fkHxt%7qFDEpiz)6P*Z+PDF%y^e=s<9k$xxr(6@p6p18AxtKJWgv3J-5d$$Nt1fsg4Y9elJy*72T8`Uq+eDEhIrgYra#A{~mq%4M8uo47m8`72Di)j9J4Pb$14b&ZKIOsxcb?$JPh+G+Ogk<nw^{KURYfZL?^xtgDBt{Y%-k&Vdqn>^ODLm#NgQ_{F4#$53Pn;dW~3H$Jk+Errt5^<wCse(TCV<$OdYXCFc^lTs*;XLNhd;$4!8AY<Be5v7z<ntR(F!+YGg<uPzsRX0020#xKI!c0t9tgASPaHe33|ud0Lc)VYmweQ!xu7uUchM%M#TIZCpFi`{&@xcI_f`w;jK~V>3hPem8FK>gq4Mc3K(pgQ0!i!a*yjoJ>h#%*13;<lAkpDWfpT%rM!--qlghr^BH*oQ@=Qsv#ho*4J(guU9dr-WFg$-FPY@x(QiiqbO5G>BJ`HmXi33#uSq|*~oN29v2)$t||!*Cd*LZ{1RO*yS&lMZvOgvoi&uq&Qv3}(?bf8?Y&W>Po{~c$t^qX%*~`wY-flWLNy92Z%mcEZ9OqT-X1SCO(F_clx3kX)?=wG?e|>0wUoO}n6S0tYZMUM%cO*Am%sM50f-JWGfKbBkcgSaLXS8aMrF*hD5yl(=(Q370001!KmZsXCKL(8@n|@jC0U&62lS!H6U@&f)KDoRQ1KWAGtd}j2+#ls3<iP#0H;RG0Qi__8A*$st@Fg(;%S8^-TnH_I1#g8x|t$dz^I&pvsXL<VVD?Sv_vxP${-Rdk0<%w6Qt252u?m`P&t|TDup8^fP|VH^dsE_07{ZQlRiNl)~ZNyuoD3;&m`8gbkaC4+g7qYo5xmKQk<wj(xHc96-`RcdZO3e74+191y#ApqFk}~stSD!V(fzr2-RSGwb1gxAqtT}1T#0Xo_^rYuUefNt#LeKv%A>7qzipmQM!lqJYW`$g3}ek%EAIyjvegBE>0M^p7bRb)IwBG6)e%|rzXDBCXX5odIsw7g5`>dF>FqCmUaxD<6X$qHu?%GBzHWbB0Zc?SY#!P00j*v7z~pq&l#=!%BZf*urO+E!$Bz>Fv~MGzIzKf`mhu9OeSns5Uy9Il$H-&gcXHBC1w0Dzz&;B*-{y%zE71j#|QkXWmF&93cM{w<e3C%o~Ivv8s*qtKyuVE6+;G-r#lNhqKF08uIrCM=+vYx1^5G3?9}{kf;_5K60SXb<)(u<nBDndB;c+Jx~xc6G0hcpB{t^-BSg^v2e>+9ElGwFh!X;}<`hH$#*^L_ychmlf8)k?Genoh#%;J<ouW4m*Wbjr3E}W2Rvai#RT;%=&X)7Mq*A-mnY3P9<}3SEQCKz=f%SXxb+KEcc@uQ;?YY6Tv?8)z|KY)RoTXHY?UW#gMQKPnGuFt?Tij4}G$3U|tbILD_!c9ahN0_Ys@~`bw%~h#PXHG87uY5dfFeP4y|Kh<tCj8tFGzwFLf5YFt|75SYeR=dj#OfN(ykmLw;8uQ6{*T1!9O(k398$n+8QIzavb*;tyhE_Of_ZG=}0~0+v4>`1E(Pe9wix%VaSyb_rWSYB>}*tqNRkaX!}~K3+up=C(WYR89L~>1`F}(#CdQn6H<v?U`dJIk}6Q-5oc-j8anjtMS`472+$LQp+ljH+NTCgx;&ZMu-ycY`Sr;)&R-|P)Jj^A&EaE<x=QMrQo6ij(0AE{_~Rwkn_6LEmpC?I*J$k1SvFm(ecB%T$37T#C37OcK?S5i#lszC5b@$|At!=Dr<!sg_}R4Ic=*SS@Y7*mzx=tC=?SsMA`917jAMOz|0^9p<beWq%GYjI?A7yk{e>p9qAmbVz|t@Fv0?zHkVt*vuZ7HjN00*R4P{>pDZoeR2r6>pd}LPWFg+&y)T;r@H_LWk`y@0Ik!P2OG?CrpFBYuG!CT~tQey42DDo?SGqfnOc$b|D2$G;FSbQNqi=<MvNdurZ?^Sdw)7EcF>#9gO@gYYK0XhJ5tri6nHK$)AiC*D8lI0_@biiL4&1o?+p&9;)q&28A%*BKX17jf{QV_Jn?A+G=*~1jOsJOCUwKq3zbJB<vqLh+C3+8b&3Wg*VQO7D{@C>jm*bz(;Vmnf0`prz4m#&AdaplR~xZ4fyCd5Pi1^gUi2vGdelsa?~R$S)8Bc_?+hD&cF`g;{N9|a8FVKriqF65p*a<%i-eDr70bvOlAN`o~}mUVfX8vlyZVH@;Og78I$fRy~9(W?Svi9bm<YAqsGI-z=@flJgls|E7uGjIY#0T1goo_Ex|Zt(svt#?z&lnx>)-x+izEDAl3O;QO8T|^2*tknNk%XVWiVS%ioMd^5Bge6T#l6@=cV+;{HuAcp@fH!+8{kY$Nq}``nA(6ZT90!;Ij1Dr#3#=iUQ>^X|eu{c;>KNkFAy6Dd-*YIyGoo2#>06<YQVA8PwsFCeBo)WLYo^2msA<G?BnSuUip(iT!$s}`660Af;sGB})I`n6fXX+CeSqXbp~D8Qp`hjm`@;rRW}Ss?5~p{q2IFg;K=ZD#uD0<F@i6K3Os0L#0%)R0Q}<o--v(FIh@D><YWK5LtD=<1f%;Bq{`H4*JS;S2R*sfmg+Ag%K?5Bd1_cyRKLiMLIW|O;OwDmK|ACe^hG-vuCH~HT9J9_4^o}irrV9<vcE;r?6R7|ryXjwOHS|NF8KDw6z%l-wmpe=6gQMBh%|TM(aKz2ZZL1Rk1(&j#r?<kqV)gH3!7LU8{&Tmb4F7ZNFzXTQYej48zehl5K5urqN^6I9U+f5S)xua8+I@`)4=srBjbXfT0acV^!UG3OiY}eM7_-YeEpc1#=AD`FnT|i2X%srJ^hTRr&J;m4D#YSLXJQ9LCs0d`Yq)5u58sQMc+gtAWVyMNR2<?88`)Y4R6<<BtclfPtmIM-p$S%U^&*M9!Xv>tP|?%kUo^-@Yu^JOCFwOFli-VOI`Rbb?_yCV&1D&2RJAUhJ|_a)xQ=%AaOPL=JJk`CxO`@R8{`M(19>heS8xs(!rJ5F<+slGbO-sKFt&=b4Z2u-Pjz>=v?IRPr;CTaRLBw1GN}A6TyE0G`DEW4K6}$BglzDBiZRjvAs(k#47(*InNF71b)_hne?UDIiS{mo5|*%?4fLpmQrc%rQ0kZqdED2RdIIzKv$>d+2o3zls)K<()4}Gd<*BO`7hon$FCf1_BKp$>Y<fkMniqv~|J+|Q3Ip7NtQ0PdGz5@epiN`rQ3ANor?3X`s%2T5mz#YSvm#W>+RmIMs!=HMQ&wn7d(V?dadoj|xVw*GSZ*N0HM_zID#cJ!Ezz?7ezyIAE7Z_0f%<Re;7%4g0$g&_9#sAwl&j(lwP5jy<nu}{Xbq@EEKY2*lpSqi<B$=giLGCYtKhy~9QzHmuj8Ow6k8;?Gty$W&-G`x?YLgUH;P9qt9>GvMi7aM6=GD@P5U6q4{4fz(E5-FGOqDza#*?1{iv|l<Rvo3*t`JDT>az0)xUp}Qj)+W1%-JMPr(%nr7OdGV*)sih|jkgtc!W0pe9dAq_OX$8KrKmI1-ea@6=m8l!rrzb;wBcibzqK5nt`Zml|bkwu`lNzKr#6WDlij-bm$2eN4%kiO~L>cD-F!qkS89y|O+uDR0_V%M^rDoFD505;j?fpwcHWMca+=a-gC^E?-yu^&wSOJ`oVTn$}`uS9a>6>d=+$M4?#w_w)P7i%B~7nZ)mMopm5Uvwh6ea|q{$5Tvhct(%2BDo`M(KNM-;+LR7+3+c^oBV8PJvKZe9$hC%3pb!gabUYd@El*jv*V*g3gTJNwHH<6+I@dS%f~Q`;H8>bPobv5Jjb2V>x;t&o@OIRoy%E<2|0{V<zviU7lfl1B4D$mGCZlDA6JWXo^^$9@jGbH@%9*IQAh-O4h}og?9oeBnl9hx)76xTxnvH3Ylnq44@i8e&0?%Sk#u98f3C!qoHQKDYHwCsj+}}@mBc$N`^L<(L^)dw*xBHA{6+Dj}gNjFX+JoYp(SsmHzS<P53N3gs`o*ol5phm-Dd$q-Qkh!v{L9QB$)DjTcng7J1$#!ixf*Q{domGJd&ZPLrI(iVm7$RnPi7;OuUk_BA~0e$ShoH^@>{=Kg~+76P_XckA)r>spc!_*oVC59ysHGGjH~?oh~z<7@ku~fX@lN!ZYs2lms+`b(A+t3)UKE!#5eaJb2j)>inDikpb`t%UC(n?r{%uk>p%dSQ4?4Q|NL|KFf#Zlp-W~PA;7M@m=^Ej-hh}c>9`$D?q(G0lj4TX$N7*YO&0gSC`Iet0j3fS;<|a)l)=5A0zrUJBHg40=&^YKKShviwf+|0iKB`R#;tiywK2u9<n}@F9A^>?AXXxYdzbh_2mRQ<_JBM=nD|r-Br}g~-YD6zbA#aS<{cDU6`#k35gzPvRh1amUy?K5cNQNyw`>YVQAAmMcJu&R;TC+sx1zNzKTvV0wz(QUhCDS_SA2FA<1;I5`hdm!1TjO!b$`rST7UXBJXIR`=ek?4Q<hjlLiN1><avvlLLjU1S|H6IH^EHN(~aLZz=a@$`Z&fLoluTG^?G%#3>Mg*%q3jP5kE;3gggyQr+!qy#QiA{;y&IC)hs0-UCp1PiFoNsj8ho8vI*Us`J^vZ<qFZQxl2H2mp?<`(oI+m=T9~Jxu6H@yh~l<vea279Nn|KSE@GKZbw^(`ierG%`Ca`zB)J@L_Q)kWqw73wBRIPcH10zT>&>X28W1!v8(IJ%3tWntg@a!W3o<kXY6CF-A@L-X42=QEJPykrbDqeovkBz<&f#JW;!<R@pbj`8&9sCa(^Bltf`=l#XX&a_+yj+>*mLpaOU$UYw06XSa!86ENzvhxOM6%M8yP-tYHJ-l&#-UY2SbGY>7@0AtAW1z-q4RjcoLBbr}}*Zaua)O{e}zeSQpAst8@{(7FKZ&ezOx1ITbAO~MjuDJpW{W=>P&(3@$B!oWUkA~E(JlpZmRGYkUKY3zq=Oe~a?gE<u+fKmy;?#Vt+J6L(m_6>MYOTW--8E%V&js=StjE#%ft1a}S@9YD7;4%<kF}m3!h@{}Nq&eYbr0|i7c})>=pnb`CPm$OXPEG2Ls%W4QRcXW&_TLPHYXnO#Xrx=dj>9NjiG&Wm^~%R^takY}p5vV$3tJ=^=9>pka8uHW4Id;!1B7wx*0nKZlwd-7iyw$k=i%1mm`K3Zqi+(2VNTf@U9eUv%1^5JJvn;mBStN-KN!F2BFjk_Z##)Z8;>`TWiCzS6TfyLDSjf*4v2v}NLqk*nbUvGB%>k>D*-9J6rcbfKuZJZGAE@EIeT%iX1_=F=M}@Tz7^Hwv%%2{r_BjPsCJa=q5nqf+}0@#J=wZ9*JVaSsjf~RC2iF_U=%m)k;z|#62OHXbS>W6{>9o#&UGiwx79%gN|?rkkJXX@VWgO|T_@cjgD#zlM+8k}b&L8RX@wS`Ig>QhpzgTdi+henMHG*+Z5E+04-wLH+!)aSCLtb<UmGV!ial<C3mJo)f^ckSq^k3{e0x|ZhLk;jlRE45_S7l1CmkXmO67)Yi3L26+i91eQ=!aqh@n!t3&oLREw`S{=eZVW1V>|{6JP|iUC_Oui4&v@m!>)P*#U@zGMUeWajNX50WtZzF(3GZsNceN-Osa1w5&0RKgDUEU|Uz_)66ys5?x#gy3m2e9jKIn!E23tgYK6m(H9tmbw%^wiWb;W^qN}-TPQw9hn5WUy&}LI@6Nbxow>AVY1)$xPk^mIAc#3b7oybKp-FaW5Xn{}7DlOm!ZO>Lf&^q~r!L@9WU}p~y8sPFBHqA*Fuubjm1}`7SJyl6hRkz~CV7Q^rymm7ZiqTgD>giKm}R6R81OCEun#=)hhN*7gO>Pp8`OzFcc4gFm3Pb?k7a_P35{EJvb0Er#eXm=tke>4<2yke2vlc8ru#8X`Z>KU)41x+n^PC9KlV%DTU2gm<R*Xc2T$&75nDyfz9ku46lS6i4pf{vcCHUp43BpRilL!&NnZdm#Q!WwP}v4~4yYI}qYVdn11h4d>*rI2hEkDidXtm_{7u81D(2GThsX@FY!B>qJO|90QK>x<8v$7vSPJ@RDY!>b^R#v-4tAtWgOR)!*%9ss(q=XC{BO|@U_1LAe;k@`9fAUBRvZQ_hDGdoK`9cbQn*_z(2NhU{KYtP1Xbg?_DBG=(T|PPvBIrv8S4jo{8y@70s>2wl0p2%9^@-S1GeuSF!HS_cvvD=kx61hdO+B1gOU*eFfujt_b+18W}9@yTC)hy6jUPcO{g66Q)jeXxU3U`+vCQTo1B|dITH)Q5szt>iSvh(uO#Q|SH+emU&wC)j=wTnOx^>K!{pBR9+w30>8|Zv(%7>GoSZA9l5aNZ+(&0ihO`v|NbrM>hQCarV{M((&h}QR0^pw;%TLSdt07!V6==p{KGCfwvIG%1boI5X1+L=!<8^+x13Hs70DQy~3(x2v;Hg-`0~kmD_kkYT&H@CD7m!euFZo!$7va#F-_HYy`jk7PGedQ-_K@31bL3&uCF2@=%&}F4b`u|WV>RHzrSRB1sm)+Sc)%HmV{Mm=WJ;(mqWOtc(1@<=$-5&dnS|*vX}kUje5m(P^?e3nux(6}V{3X#L-poCqTz%59!)EG)mkR_<M%auTY1!X(g<>W^iJ=wF}BekE~CozI>?Du_jsbO$d&e*S9bg%W@ba1C1Ed(NL3wjvR<pC=narzR(9mj(YtUdpOMOz{%F(`#0&U;SPdu2q6l7$Lv3xWM95<~j^&AW6fxMdsHn&qmBCePC4AFLx%^(FE-6)?D~PjdS@v?2^Z;Mu?bC=p`0_Ng*}mnz3)Ef`ZKO)Qp%z*PJDGQX#Ms6;H$c`^2v*F%XBP}h!w=4+Aq(4!;KxEWGigiXiH08$)Qum(dt^ML`PP%+sn=Dr+0r)&5AxqJ(R}x&XmV~Jr&wK}=}Q&EV*$(grAR+iqo0yIO8l<~*O1k<qp~b<Pq^%=hu2uI218;QvoEK!xb7CcAZ7VJly`WbYISg~eo2c)``ZQkit^N78vzANnsxw)!;ZQiqjO_Xr8wvx%8mJSfwC1@3g{k2IvPuwbD43I;7R~&v3~zzwuIpfh@R&)5D&|Y30?AWXKbh3q0(%<uP2SD)o%*b@zSwK+w{`p<t`3$5Z#~@T7LDHiAb1mm8eIiLUbv+fvEfyH}LTKvRO&xV+>#5ha7pOBeUi!+@$~+6zi)#X4Ak0gxSD!k_qviP08|dUYje{_{l`@<v0==U^c5p*UNE?O-o3NM5Us2WO{?f*eMCC@h3kISQt$>2_zX(my_t$9p)&Fku6Cq9>W#gy^<aRh0r81i5jMYYeWuItQwM{Jl?9w49PPJSmAduBrD1J3swQqTw2gFsCapNc8Q@h+DP@sm%dfeUJH>d%Gnt_BAivLn5hfR?3QiHgS-l$#uhqKMKk4j7W~Afpm*4@s(KoCRL8>VR#{Z6Lg?{AlSraS;e4mesf~DDK8Oab5|u2ZFS4cdTA!%Djk_HE$W8PvjUN|_TS4y#lJx|&q5*#<g}Ee(sDZ9exT$5_zpUKU`2qw}uNom`QeFsSN8+$z)Y+5)%F-GTG_~wnHZ;tnjWei;gTG*&_`;2iJG4b}R6RgA?wM{|FDX0&MaXQH)G(gtirjFshrYuv&zqsr<w?L+?!Zg2)Zih$|G#UOs+ZW(U|lFk6q4ogFoC{R0aWnIX4GsSnY`IZ#`C<j&21@ggUsKsb=eR@<B)yFX%O8Lauv-iJkZ|=ib2?3542FuV{Lbqo@9ao{pFC4TWs9mw_L$8P*FFV+9@^s++C9Ig_k5VAj*k`4w0eD&^92v9zrkOl-_`xcM)Rcq?iy|1O)D6{qNR*r3W9Cgx3VQlQjt*A<Uh$n@GZM8t!B8%;~SA1XvwTu2IwNxl)=pY9vFb>EGM*yIK}V#x(S}RD3AGMb648i<%5`9b8DkG~t+`MfeSLkr(7Gp}Hgo1WlTCF?dH&q}od4Q>o7uk>f7f$XuXgnx{eu>J<$~#udGLwRG}?6~)_Rgu>Jf<t2|Wxw+{Yo1Nm$N(iax_{g8eS^%k6DWYiYH7Z=yXdRuI^a-bVoeHQUq)?Qklw%YANyQrobe(P%j7Pq~e<Sb}rim2XYaB)<9rp@!UaIai_>nH5nSa}mpA}X9&GRINeLI4lA&6)*)VJ9|-uMKL#P;Q?b1oUhnObdY7$xi`-A~n=re)N?)<JsLlW1<Ak^Jn$PkSMtmg+l;<wZ1m{}Zx;FkgnJd|GP6K8GHuDCLLP*dxeLWe7>9Ay}j24wa>~p<nz?k$;n`kxc)Z;smXVmrq=ezNmnsE8|{^tYBg^vfAG(F1-AZI+eU)9>}e7k8s+QGYMcaA^TKO-<v>(Ru;5_P|sKfpY#jK)`U<COD#>qSJdoVHo9)fvYwu$p~(ZDmB*B1y{64+Duz@@?Zw)p`?NmsG-p5*Agwdx3XGrAY=g;&24@+yRSFpz0VOW(J@>9>f#YZE4G>;$sSPa>7ys5a4NhNO&xX7GZR-uWos5n^g*P3ou3!ROO7ZU#B<rJI95-oOBDehE+_vv@iU`nSY*f)?gAEsw&tkVQaOjz~Ur02p%Zn(r4fg%D{jhKx0YF&P@%K(v^zxc(0D|+hk^S62fS3eWI;6h9jNv*4Icv+EH9TtyqpihP(%-i0Wpc0y@4-Y=6|(rqhq9;e1q57se<gP!l$-_fxEq{?1zEz2z}-D5kj)_AuQ8`S>27U|3V`=bYKX@Ic1Awi1X3tZHbx1FDjkU|?xG-&GpB5qc7Mo8w+g^yzrp8+d`+=^J2Sc&`Hg<iG`$7|y@y;qnyL#99~Ee?VH8diHV{_?iEr#|@T;qiyzdjdeX+*}ssF`!;MbkBl(GDYg<l(8n+m;#)W#tP=7Us+MYVhY`Vyy)cDlP#*;QC}2xc^EzsKX3ht-;F#4`^@i^Wpt(i37gV*Ab~mR?6O4M|Lufuien3gn5>erR92J3=OprHtX3Oky9<(U{ccn|7RU%<-(|S17)*I+0=0M{<>t7I57u|MU4TnHD66%L8zSaZ;KEPeT%<OZOV@gs&KQtO9Xl%#LkFEG>PdwAu!qZ+)!RU?ohXoE8=n6-c^*U?f3GaIc%)&F87%g}rKiZ)r;vl%GVUvU>L9beOwz@tV1r+g7ll_?|^H{OE*~GFAhNg(!<cqG%~7I0^A>JDke9C3C#E16RKqK7^jvWPMWsXK?ePsM??lV-LT<0@48*Zqx_^W5n1Mo)wV0IxR2&GDPFjfgGmPIuyPvOJXJG)?+IlP_(M#29(r|X5;3JiYmlI7z195D1HSA^y(48hmnwd899H|9~^3b2G@sICzT}_n{_ag7?}ZiK1gvja6H6e9G3rpW5fLx5(6?W8Q4m)7Sh|VrDjEkcY5+FU<@lQ<RGpTh*y*doLoL|@V-K2*$E8_Y=fYiMs67CK>P;dcxfoUnH!FqMut@&5}z`s-#e;`CW6s@4#^QI@Ur?wPfVKW-05om<CsKfZ|g-ZCe|b$v<N^82@FvP0HX8q+iap0GaDUJb$N9b^GK1Mgma9f*7~?MubRm$n%acsGMOXDv{l=^*v|&)0*YK<q)D3@eW^)vhefj3;!duNAVJ!R>$8QlefsUaO(gA~)lWs=Quv|+F@dCZ6kVHI>k*bR8)I@+Sdx)*W)3yd<8JD#M|0SZwgpZtlKGAbe)7n^sGlg;7RY#CDf6HogQtY7&lV2b;X5yxe^!c(#W^f4NJu*>$u(JlH9&e##O1?3q|007sGIUV{En@Bp1K<Hcdat*Q8ma)*F--tSRvt5NnrII$V-K0$)9BlQtOSB)b!vF>~SwlG79|MRkVZ*C%neEUyY+mtpI^x#a&&g=~TDyAiAZ<?yHe5J=kJC&lm#1<KGMx=iI({B7N%jrGZE>bz(wDMn^(NaxfPwHzW0X4*@obYmP<i|4eBv2-Jl`OZD5`Nt_uRz(XSgX6xwDL}bP>#P{lf7(sj#HcoT7fvO0VxhZ(|^kO>2+u+Bu^FY8rL)yV1wopeb+l(d#@%|W$M$r*=k|Q_<i&nCST}&hfp>esI92>meb?#@i*zokLmj{DMwrBV5$jp@;snoW%RAw;S1VuTk81`li$^&V^i_d3P`S%q5nayXE#K7ItUih+=A9Y`pe~2F~huOX}#g9mrkmUjxnMYpdg+>jF?*4wqv+>2_z)ml<7WoqeO$xtZJN0dplM5p_(FS2LSd*a@z1PU3G{e@sx+&AV-ZE4m)f1EOYHB}gU;^)XBXR%&JQOXfb%7?6FGx_kWy0be8@>P%Fs%U$2RbOjw<YEC;ATu-e%-*2;I0C`&^{Lo@XQDG2FEgji~=sKSJ20tcQ47jRMJ@V3-Afcwu2-yLrh;7CY-}cCB0_05JB4#{>+rF=K<>c6H*MJTv-hnpk>2#v=hKIPF9Oph*Y{Hz{&(fU)oV2h86bP(;5`r5(xh2K#jV{t$5XlLnMw!>G(M34Rz#5(d^HqiO~AxZ3qcaJQ{sMtz!%8{M$gvB+}K<#SaklNLyTKse%MeYy~F_qcpAlq!_w~tOJ%<>fm@j?m~AbP9~I3t}9ru9VV*hD1lIRY$%WTis&K(jbRB(`fq**ZFMw3?*uaDzG!K`dPm1QVgb{vYjV_GwlY794H<B&uDz|bsk{UK4Hz9(!`L&L(-3yEe71N^!;B8(4Xp4PeG(ItF50wS^;sFuomL$KFBW<F9R|_oXZ|SP`A{{Et`(HjQg3d0#eJ_BJB`y;FM5F@U-{uI%S(953LS>meq>-JCk&MUu4`Xk#0UE`Z4eS)PaAEUo=q`B*MV%IFR;!FK#|e)80nNd>ubTUK~Az-IJRHGRNRrNqcvKJos<teSeb)Ja%vnQmB}R$?toM^9+`de?9(tom;ivmPcXAoP}In(a8w@R<#uDwIFVk4TregRe1(^WcI53bWxVRU>f0n*4j`fHFOFj+8WgkBUSp(+o3oZk3jN~Z&N_bj^Ap4_t%%(|L4lRuvecC0F#vYxm^RjQgQ%1^sV%vYKHWYMaE}<EG`Zmvl;Lz@E_dvF@G^P1S0E9P8dpKc0MaK;Lv!Zl`3E~3d!_(1jp-@ZWoP^wU!kQ4zvQl4$H!*tueMR|yK>4rc0qB=QHA3KkSY-oYDrq$%tXFu#cywNN&QNKFqc25u*f}_QD7W&T6`izp^?;+H-1wboV~$<`x*99N7Q9a%=m`Jd747_z_Ufn`DX~I;rWgEzZ%Vxh?>ziDO^BEgLWdCo^gg_^-~d2Y9QN28<;S~3So(koDNW=!kM+Dm8XS1Ridx%I^j3)uCf$n{bdDL?fKSRRbfDXGZ_E$UxA>6?R-ntnGp<emheG%Ruhq5rY>lK8FiM6v~fzvtB6&;daVXjkrGSF0OJ7%Mcw%_Q16=nLQxp-l;r(`@nlz^@gtYjAgs_ALne%ulK6KKWnnx;6mtt!ATGC26H+dtpn%g;qaEx3ayZ3rj@cUuvu6mjogwXYe2qq|%M`6tp2NqMZFAJXSQ|{ZLu6j^`*T1kwo%CYMp}jeVTV~D#B#>+VC6*r?)w~VjD3f0L~Oy(jYuqj1w?i-P_yMieq$Ot0mkJ*RVq=|jk|5#DD^Hytr9{E+#C0HwjBpMG0no3wTS|%$$FH^rtklK<Dd2pxmNcv$V*4wrsggg5n%mZ?zgupFyLq6)ME*ya{%mL!)4D!Qlr3zY#F!VKg0}RK~q;zr|Pb=xYobp)JlArr;MVQXc)zGv(4f@w;7-_(OyU_QrdYBN^X@*bPs93m4-b=hq1MABI>Vjl6ik%XCH(OoGdO`G60^{XRekXMuTkRXmB0sN$IU)))k6=l9Xikm|f4|+U>C44zh9vCLm~H2HQg3MyC+zSehr0(#kOxKnF}cb8mj$0R0b1)le`gEj+SG;Ddvv;!@p|t2uxa0m^y8f-_{ce;$?^zy;=IshOZN#~2Suc-Mm|N^nSsb}1ZtFl-K?waLwkw?lp!G>jXe>VOz0D3~vKOMOw3>I0n#{fbT8VGm;>C9rzH#$DrMm2daV=h>CKrW#ABHK7_@MX|W6%%XzlkuWvv-;pc2ASY*W5XF%i3h4bI-a+#VwxxB@{^aL;6#wya;P2ES{cZ8v{~gqSk3FeJcK4Xa?4eWhy*AyO9A9>C8XUwjhFw3tkKr`<eEJVTa;NyE1hVYPry>niMTOih#o01+sUfKO|C*Du5?`pi>fSXCejhuTrrIP}+?|S=XBtx`i1dq=dNy%~>@Rm2;^PUYTk|jNJf(6y(FBIyXLcc`>VP96@sg>JK!C01RhSfVadIE(l}%3?*37S~28jE0q{A5JY1i62)P8-4Y)~FH(Nx}EdccY~x@zf&B$!zvSXqftGb+|O@Y!8%sRJtUjO7{I>sUn_M~pDdjX=M-+C&q^RKQKA;*`?~debX+sReW81aD{PT%y6y%w9rH?HvN>cd2}AAH-sh5xX8@Hzd-Rbk&VQ#tLFQ_pwMJ6`kxO#U{!oRQy6r`>cjox#OlS3|aG{LiXvu(KE#@M2jf3^RH1@YzTfc4HCEcYxRMie#wl=f~$(cPjpb!7g9@WISUDtnWjt?Yn)K74c~S+(o8xiIj%(5u9(oA``FK#O55FKO*@npQX6qy-CxUioHSiSZ}%<N-15k~b&DVorQcrN%Y;lJEQ$zD`uoWwrEM)J)9#`~RgFyONf}d=X~o}D^a}AQ!h0%ZTI@Ryd7A?dMNpwGEhge)IVTgk*P%kTfREf+ne@JuiOWp`qg_jcb${NV<r@@i(dkDI3G6Sxp{w96su?CpX=)}sYWte7vBknfey^{c3SU6Z3DFyfuX!TqI8$iGibZ@BQc{289U4}ytgtJr68bs#X$<DC$_f)(ZCRRD9~!zQx*Pt{=j>w8=z6>cq=0%5c1x-Jw_e*F8yWi3b_DH<_3XRG06T0}KI<knnBC|c2Evge4QfCb8QD(-_@qHn1Nb(A8TopKX!VvI?KE^VXw$PL(D|XzVVh9`4+5mb^cD13AF~z#E{hc&JC<)%-gODR;f@J9g=?TTKiEp%LZ<u!I4%AfNn~58ZgFlknp+Tz2y(6OUV`rGjYNRF*pML?W5u$8;rR4B$vY><jJ0e6=85kZ5_3!ebFIAVY}q4V6~Igf+cxu2=XS2P*`(Dyjgd1*brHu}7rDj<fhj^R`r$b<ag=x*67f*{J7Kf@G3x8g=N~X1grDsu5}xy*T4uOwe$?0z2@Zj}2F%zi1ktMz^>^Xa0?<L!gs`=BOh@D2j!JGAKcq0KSvZt48nCGH{i4dpFh`L_+%h;1!i|kOY=e3<;V+;y^$d+@N>&c(kCNE%#VSiz)UZ*bA&|ZCx)W^SARCg#xqjk5u!@5N`pxeG9P(2|sYnL563c+6AW5e9?TeSl9Vc|yEm>O#N$6>EV%g*{*WFj%hhK8_Z>yA>us5iZ&4pV7FSMm&c#)i5V6DGVfu{oDEx9WF7#M%gO)Ii)DR3o3KWsP}Qpy)ZZXaf<2CPD~x)Ll1J7cFc#F~n&H!#^fXbU#d7tD@`D(aSfRsgS&l`0p~ZLwo5OuocyaXaC0b5s1yDZ^_)U9b;}s{xd?e;fc2wss8vr@^o%Zp;2V%@?npwl?jQ;1D5IEmRp>OJ%+f1E2mNYV@fDO$Lui^Kjo*e>vKO?ib&DKb7-vF&)h!bMqw%+19!wle7mr+A5wTltlv3ny{y!S!t`Cli<?~6`qd&=)X4!#ioU}4B7YEE+(|!U&v<9#V30b;8<|!L}X@)1|PJ<IEMg-iXLQ~+xg3mQEoLyA(lZb)C1XJQT2Z0&ndj}t9EIph{YGw3&LhW61Ot`j4z7NM6v$w35GGXdR!SpN@ov1fraF~&eHBlC1fNx^viTffqY&D@}>}V5n@~y)CIP`2@v<`B2j)Pa`L40QN#iwi{$%sr|^L~!6y=3mX<(Hf}$cV%(uBUVn=FXeHBA~ty=f#DmslCKX|?03ZTS3#gPK2eolL7Qmlat3_(-4x;Wq7>DvoIu0`OO*P~b(`{A87bOSsc_(X1w$zlAYF&nv=+9tZuDfu!HH}f#-@us^VqiNzn^c9$GLrHgFL%`Pd7|+Fc<~I`wKtEW`!E54<1swrC3@R4<llW{&4y6#1PCd<24Hh-ZmJ=a($VcVMbdGxLiv=()&jFBUuyXE9kv|Yw6rO0s?MfuG=fHb*JzpWdB%ty&l>h|09OVcJz|nm8OF}W?d8ydM>$h+O*YWWIsmKep2Q4|7NfLm&J|gBBa)c8eLW}8dyvc@Dh!;tCeFKB2VxctPuY#^t0-V3|;V%L!zay9$j(1RHUMc97x%by)`U9GK=y@lK_KvgtLN;pDs`yB`eDjm=Mj5dgk>U*LPe2vakUxh90(kgPA0q5~S{*<H5q%*?T-wN|+|QgPxqiB{q%bG$9-%Q=2iSwz8gM#*Dis!r&QIByFRF&^RFBrcuIWO*or5f)g!5P9KfTbQ7`-KQ<G`=r)LEiWMEKbMdN@BO+Gpe#$PwDNy^fh?k?=LJqTOi<Nc9VGc-K*d7>^{H7}-~%l4l#kCJw0_=k{KzF9x;TLN*)7KNqZcOBT>BbXLuV)2Bm&fJe7VU+A+O+E2FLn?8wtt539wVKd$OMzcjL5n&N?)8xfeNa+~B4-Y(PuSPI;!zGfk==fj=iiCXht@oX9Gy{Sy#&E{Dg&|cm@=#nVwx;OO|N0w@ET#Bn4svB-9lSu1)|DAB%3+8?T*;qvsdZJ{*mU^)KBuCT?zCB@F2GwEaXuHm5utEaCqXd4KJZ;8_eCln*OnJo7CZYc+Uag0DOY9-fT24rt7393n60)FeCt1JrT+<^16j&*q~N6ZX5)0+O84?HJ8-m!(x3WU(PKmk7{bad`)o#R8lWTVT<B5!(q+X5skvcEFdm~9Bx1pH70y&&-XFIB8!hu}H?H#l{7qGQ)Xf;RD6i2ScXOVw-@)A^6cYwYQ?Jr+`yDc#nL9ybL)>BHdhULRME)m2?E#Q?49mJaRuA^4=K(~%@V<$?U&(UUe?Z@-uoqA_V^we3>{pq&FiWGE1lC)O(52&O$Cro_yW|X=fnDf9gDvG+LXB=nu|Uj4J#{Cu>M3_wOzY)VjVt>`T=prb4c-Dw8zh~GaJ=5W2&M;G#(3Fn*R;v5ePM;|%ipKbRW`1l%ujKIPrSsan|}z+P{P6>q~nk8{P@ce@eB}Pb0ad?+yF@z5-upBspl{{{vL*(z)soH7dGUzw6@IY!0%X-=aUrP`qZ$GvO{}~O`uU0OXZpR^pS33<vWBF4joGENn=5Ja>ESBE@|_sXQd(|tmV|dwuv#ARUVj96Kjy|$mN(+fJ7S7-jfj7BCz)rLDOtCJ~x_zle}6bh*2@h*0=&^RHm^QK(yCUlOsnC9H}0w5vR7d_4J$fqVUT?3#V8WZ%m##sxuJ|*iSR5e*-Up?|`Jw$xYZQMenLNuNLGN2mSZi9ci!@VcR`}UYHMdlCsm=QNDNL;rOSHq&&K6>^X}ei_FJI280di9i^t6QY*x6kU+C(1!zQ;ahc?zSXiJuu`Tue1iBbl8Tn#btlnd`8Hw55_Iwn?2l`h!7u8G89)tMGByg{R-^1&3T%x?uPlN@BO@!cf+!!6j;rn3-I!po|!Y5^Tj*li2=)`utD%w!T8R$l(I-!kCZP{YNO%p?cfK`sz`E9cz`KXmd97q(}tgScEcgE~8J@%Bh|7wXyVi>fLRm<5~ntI<mLIiy(s}lz0!~M{=0vVQ5?E?>AaO#UNOw+T%A+KfhU%^V{U5JG8gI}4&qjmC$93g3%yQg}%5CSs$VEa1W!MZyd%`AnWT>(ATA&pe4%bJN26B7XtW~vc$0L+~0uc=lK6`9?#yQ-;}9w|(a<0_jXQxqHYw%-iKw~6j5cBM4VHrxEvBiGB<2rc4@%hD@3L`W%(BDA2CG&?dJGe>T|OOH9@Cd5%~f`@x+*wXThsmmUDGw=ltSe`1qn<q_(eymz&j@A8a%00Mnjc6w<&;nAvYyK&KT<dkLA@p{~#A?fqmG8cu2_>XL;HY%01OlbU`+hqgxM+L)#!4pHu`*r3-B4)j^Hr%81m1P6Pj3%;r*e8|fUdnpls`%0Un#ROiRxPsMUH8)hfi6MZkg0{|Hls6XH8I2UY{7_{x$R>rHREA3C~&JGYvr#4f`DXAh4$uuWc*br)1!#Z&M8#76en6nc=l9Xalmvl4-31)$_Y}hUxLak?NW1R8K%AqO{SaD$!{8K@d-79QT~kpT9k`x+!VFS<vqzRYCZ6f6Sgq9IDqrbuzXZyIsZ>xH9bGMd|zpN{8WnOPm(okH!mU#pRZp`xrt8veBP4(Hc$Fvjo@y4Vb~^!Ns!Og}Hi3XrIO;+3&F!cgbIW7=k|dri#VXyJOc@TBxp$9Jhz2?ds#-CH1e9?`o7a6lSxbT8D8N#iYnLqmOv1MwHn72{f*~>HVaJ{?$*hk6Lcw1AtOaWg7KmO__hiZom&Dh@7|rp8@GGQKi+-YR>g@?15R#PvPQyPLPdu`*1>!t5lI3S3jEj3=7~Dh#pde7Tf-_+(=vpb1YXwXzB7AKg+8CIM9NoTA;0y?ZFv^rpwAX(4#+f7_A?sbZn7wgGfV-JXVY}Vh4*GfuCA@L}%LsmhEMxv3YqbNvi+Ek^^omayZ2@^1e&0r^pbw9PuKpPI;fE4|^RFoYZ=~vQgKya+x!L$X6~dp}*WK9qw*HB;<8asQhftM3<w{>VP6B9xOmtg9M>eSPQX8`MQnb#OoDB0ILd8u;o8$HK59-(?%&TAC9Q$xL~HwJeLdS2&wRL>nDmnws2l$)|C6m-$LJCkU4PSSu)ZX&p1Kkf;UuRlKQsTc`Bc-iMD+jZL|o{L?3-e112MtR}QD3eSal3RK0n~l{=q723G2y_$;#Gq~AjW;`ioFD@g?*wy&p(K%7y#$@gSH{xY^(6W0waw%lpxBXc5R4afuBy4)M9sc5{l3cB8*!Um{Jt?d|l3y}nvE23@r1k?qz6&b964~G_BWR()Clx_enpy)MXse#><+*(y_@_znYP{F`n4jBX|Y3nqt&yc@c0J)ML?6Cq)PZRZW8t@gDAXLV2O{$tEE_h~Ss6zO08*Fb2a@<XD&NC44O4a?rPZOdO#kiU%9ULxU<K4o^HIo>HGx;34PNfkP{GN&ne5}A@0C`y+1NZkFil<d<S$A6Q5o|_8XA{&DshX-N;|%aAC&QMQSC<ob0g3pVnWXtbuENqL&*A!X7Q`8_*~{Ie7~(QwdFD>v8PQrZ91>uFYAxdU6BFp5Zn+!Rs{R<kG6_Xo+G-=a5LcyY1W`7XK|4N|WXDx6dRu0~CXJ&Kl!0{hf&z@ZbnhAR3ql{;G-wZg9EPaDli`x<*C!C4Xo&eX)C*{OzqOEjzr>yrWTzL-1s0N-{&N{<Yz6#+2jl29df=N&RzuwEA9p^2Dlw@n_%_mWRNxT-$oqT4+sZDF{q(FLhjUK*JP@HD(r7BfA#_WAW_*r_@yPk$G8W(pwMgijM?3ezHAH!NZ@A8XZQld&7MCE4ibozXU=ar?VqL+Kt=Ej+pL+IqL#ZM&6p>nc6tY<hU1VU)X97wVT)htuf+4$byfEFeaQ&*!w|Yl%&2-$YkKXhABEWWKs=}o;@B^(08^2T_n)vi4l%xhhz!Pnt0cOrv5|jI$Hk_7x)u@0^M~meQX;45}bVPtz)!4piNI94k&r#~ej4G9{;l-UG;hgveAbJG9Qs{jIyN>#eZou;#L&V=~6q=hsF9Chr8R1diBZ*x~ZdwP`D3>;YOmd}rF(pdVl(Dfj?Dm3ho2>TDNni}BpcRmw2%x0UE*+$QL$9Qqy1$6w=|mtnjt!<kubrlPV9U*snBQco|7NWJlXJV<aAE)LUm-2<0L`SkLQ&`m2f6nqD0Vjhr;=%1o}*c?YHEbpS(^{al@VA*l(KOi%4GIFG<*Q+Y%IoiR+ZhF(Ni+iPF$k5cRymIgC8AI6pc44QphLbj``VY1%l{-7o>1jVi2rUc&R<|xgDc{4oN_1hL94R6Dv)UE!U?0aio&-T@7)_yM6B~8!>ial1LdyTj5%iuU_D!5LGoK;S29BloxedYRvo%kvds@zz6y<VPY4-(87ISmN#&Zr3@sU(s}u#VT*m+rx!Ch3N=3b4aIdnbyD-4gYv32qr=aMzm5K%w9=ccSt;D_$36iVbODDF=$dQFGe)l#E`9IBdnp0C{mYLh44<!Z^Awehim8+f>m+^eTrCz$RL}CgQasy$=NxuPgA)kPAJuSF8(X+LI9W@;r>g{0@CLRU${xbBTYdBNx|WH3j|u&EN|4xsJ|)`py%0mlgKz-*Y-JMsv?|sNBwz1H_~ZfC)cbn2^-ao6^<;p8dET2UV$rNlxH9{8<UQ)&uizTe@U$0^U7Cf>NtBxhx`G}fig!gmJtDrRk&j63P#<QZZ1y`kN;7aH&D*6Z#l;3|4=QoRq2MtSk&y~8KszJ<3()&o8>`-|{D-vu*9JHOI#+kk6dA<Uo4dHFp<4SCfi4RIlc2;<SQs1o)fe95ku~{xTA9+qerX7Jdzb|l1Gh?`mcsFYz!Wo&`+g80={UskgCKz-kQXfuD#p3T16wkW6($&R0!oRO@5Hu5-v1J=)6Dv-4iy&HGL(G25Zl=DiYMW2l~*0?;G23S00NrNCTXn0I~*18&yDa}?KB$;cC86~og3jHUe7M6Rpo5;D{jVUj0{?+y0>bowuvq^r10=MvGE%`ED%bbm0K{T(bZ!Kd%1ISNoYzs)2Ax9<Ghf`7L-U^aWD{ig+`1L^J&&dhc02DvI9i+CYhh8x`mZSoSFnx4S>KkeTWr4ebHp2k@TW4FYA_y0i|iQolm4;TI(<zpR|OH2;~DUj7L{ZVrBgSLtdc3g8z1d7ist~r>rZ9ei(G<y;~VA%@W#x5)2lO+dzv(KQ=U3j!KLkH4{>QYa`cBUMMDU0T0a##q7T-M2yLHc|#<KbQl}qOjLIz;h&ENq8PB}Uhas7s5W9|Jwllf5NCnY+Fz6169prV0<|hakNz#m^9%*ywm1ukqPt;SvTyZNsz@@}RgJxls+&$O9zeT+?J2oXlT3hn5>Amw=)G(1vzzYOW21vd_>GHlFpXRFL{Y3rvx|Q$%P1%X3i)eH)nYScxr>sGc%>j}e1+X@WGrSaf_KY<5ImK<#fc=eI)2FBkX47l3KGCWPDyoAZ-lJU%#FbAmB@!N6BoJ_q1ru$oJRk11h#N!e~Z@*$NR{=`UY`X>mY+_X15OL@<9XSgk~H8kxJqz;)_6a!&lVIA-5+THyAb|3JBZ$PzzY~OGKKaX`p5-D49r8nCr@I6PpMS2CA4T2>P6`4S#AVh-8pcPz_NohX}H$q~=Z8#7i&<9gbBR_yLdK-Cz+ilibTLyEr8`CF=5JLTHvHcBFQoXULQE)v)^rsn44E2RtH876CWigkQUf(@Fp;kREsj6M}HJbwb|V?erf!A?XqCJ-y;Fzg`^hgx{6LhSd!HWtbiVAwj&Sd(s()@!xY#Jn(uiDz_WtN^nsl;p1-wf|gbTK(90MsA`xe#uXE-sj0=e)COQz`+g_O?S<tJxf7PWzYs0C?09mSZ8nuyN)6B0oc_X>%DIBtwJ*TJT*&-6x88VD`3_FGzD5Ssu#l}Fp8%Pwpw<`dD!_x98CYko;Vl4Le_3Am!-;U=U8}C?gE3uTcF<Z_JkI(q>>Mwt+vyIF)~O_}+&(c`IJ>xQpzEpbh0grB^NEkp%FBq3v?41EHl+a*IYy0#!Ge+G$!#wV&-g=}-AS1o8-;X+O2O^%;2Kb}9U^Tz5WizZzM=^NL%jGC0r@Ok-~g$4ksHtGdQ&r+$rm1zy1=~H`t2#!*_Yd1f+SlZf(k@!z_|VGG_jnvue%O}KPb}6q=S9FW;aR&DGV&w#pOKj($6IizSxUWLs7RviA<q6d*SDdeHj%?Fx!v*g?XO0fAlf97R{qgcGXDORe<fl3kGlAR#!{{Ct<h|l!S<dTtSz>>Yk*V5f?z|_JTzS$>a1<qK4B%-=t5);a(zBjrd_Q<TW*YhgXbRbMl?to~+ePc(u)Au1pk3Bmh}K8}}Xqp`cre`cYiE2Em^nAGhb1mA6htBN0uqxzmE2vbom^X{t5}528JKbLYmvM{$fNawBkO=(Ah}?B&8OVC@)K#g4!>1{DjsI1gP)O4haTl!C+vIVV=X8A+1PySyt4-!B%KH(N|kEMF@WJeWw^o8p*M&LlX}kSg2&_JdtJ0M=`exm;x{Xn>+tK=J`nU9NjtQgMQ`T_V~;Y8tjDkHOjA>^7D~uOs($)v^I{+CbAo%4>z+@>X;gr+L03i{&^!gpx>w1)0lgbuPd73XOBHpK5JY$a3!&ci_L?<WL+#5W7Uo4S+(f&PN(GF@lbx?v}u^*!T@jc%B6QX?bS#?05<B(39cdjU_2IW*0KN>*HS`sidqAQhQTeE)-;Xu^Kg4D4^7<nGx<9&x{PUoB^~N7lRYoy2Le&az535g~<RDy_-=`<ePy)y%`=)k9pCbO=sE_<Yz*Lzg|gML|(Z@>a(5&Pi%wsV!CVm;ApzTTALigp+6S30jl^NCpo=DYE8_SQu{azc*kQa=-B;Zi0ElBem10TI7eW-CmH(+SPpDKajcn;ByEAlmA-gg`zTzLCGag%T3bE|v9<@g6<0A{D$saMdht_r!cUp005}J>U%GZN=;_eOP`-klm1gV&b%;bCkNM(R)2bpw?c5=28M7sy#J6{4Wlf+Q%I}71pueVZHcv%5Oy!VDG2~;`5swT)J|f;*T!Kikz;S~C>P%V#6nc-wPYWs#qXlyLBeQk<zt04_7zJkHT|M6sL_v%^+qq$etK+DD4_A^-&Po*6Qs8zBz9L<)SIde!od$qSD&>lZZLoZ!D+tp8cYWr|Qb#)*o;fZ!SW&d4Owd&6x8{RbM1_~e@=iti@44B3B-jzbY6LrnDI{;<v*ABc$b{;_Wbwh*N^EJn3Yv_$REbXogcp@W07T+%e=M$<WM387#cUvvvG1i&uZNNmZY?~Hs7=Q{?r<}$rWS)r3d6EO$*pvMef<ew14X|q3(#YcS>bOzWqmplFaaPxlyv52<n6DI#GGFZvl-mt5T*;X;LnRJQq~Lye~W7!9_0e?p>=)0yy-zQ1=H2KQH7a%Zk^$Qai=(XTzv3NfDH!%*DlX8C%~OR0k0gfB~F8IBp3w~xu)2OrXLBy#*9?<6wHTHtgxeD@iYX>5jvgINQS6RoOE0;h+s&zaF3_GXTx%jJ4ueU^&RZJ3i=`&Qd!J9jO@Oxh?tU(Dd#uOy@v)W(zAZZ=Vjc*7smfFtJrMD-qWo09OxOd-qQebHXD%fpZh+z&aK)kg33n=6%A1NT6LnsIJUl#8^`zE<H@f$stEU?U#)ov9x%_@4Q6@4T&nHDJ$NLkqxHV!ZwTUi%Q5q^g&<20y<Wy{Q1T>;qgcgpDzE({lNm^oBfo(rIMAbloS<RSCR)bk{QUZrlrZu54hM|VqnjT}^(%vLbLO9#y|UOdn=%(+7FP{&x_5Z0QN^!QmxFR<DJ3YbYN+o9N+`(+@YyrFBrw-&O#w)g6JikDe-V*oT!zU$Aj@{B|1Wx-1j(x2i1v4Wnk1urs5w>&UiP9L1Afk%39%qUH&&T|Pnu5u0PR70VPMn$(>5+0V`)B0KF1B_4;E>0)SqvMnIN%z<{KPy?h5Au07g?lV%$fX?;4z;Lcb%(SDg^8fZfQIasY@|ha;Eisj(B(gH`^QcBz+zTMe4pn%PjT*Ta@#pUhJdFpfOk3ZeJ27>i1#^Fd++S4qb!NQk^SiJAr4et?YY{IHt1-)2UdYd_PyWssSe;O-=xh&v{)45Tp`w!sj)016A*F>Lw3t5R5}YrLQfr1-DH4RfB=b1JOPkSjogD0Pqd4K^VQW9A7}qOK+bD;XkK(835$-BhMt2m!D%+~3%q_%o067abym01%Bz%M@-GPKjN|T5}wm{*!pSdMMcclZzrAGA#BG%SrRx!6x&XBs%~5SkKK)^)iF{!nF0q0v9vDku7s=7%xr}S3D(#MQl_-33UI*8%weSRY!j1h9C>Zflj80xt5|)mnwUmv0O0x;7BK~MtZ^1R(9X!B0W-(>-l}el4E&oX5hsRWXR*RE6L@%@MB^*CAp<fGeG3ahdv&u>=a;54fjhu(ot+K9V(K)Ttx#f6QW?_z7Q0(-O~Q6*_x!~;4E=kAMo0m8J)LGoUYy^_Da|*L9dieK`J~9v37*7fa01<3VLpjlz~Z>g<R~sa0eTE;Q)qbeEtyA*xJYQMn~L95q712IEl;&=i_^ri9Z4Fja=_h9LbZ4;L+`ZQD|klVjN|03BA*(<kUrPYBV>flv`Hn9S55&M1j_(8ie3~@`*o*o|J5%yZzR0X#pTI`fON=dv?oS-myoyc15Y=vVUoiPNc0BxB?qG#2i8NwnvmxnuBr%x6TgjOpV5&zEUcEKBE?P;9LGpFnrGDPnw`1mAB9lCA%!+09GkFsEQ`bT-Mvb5S>!xDf`@ep_K2;r_o8>n3+ENuz}+jwqKEg$!Bti^yEjsi~t}xuKBQ&85VzMeDj~D+;?~E+JOL#f%E{_4d2|5A+s1w2>w}A03P5u#?>6t<!P<#Wxh|0vu2QC1wY@K1cmH1<1?GG)-i{*6)*Y=AH_nlE~-HHCGRxH?9_KwPgmy5{DANW{^%lpynY)pdI%A;=2v(XTQkyFmCMPGc+&J6{T_+XF<9rvumm1r*qs<C0eoir;$VHNxJSevM^m{!$OL5rG9YUHAfK@1xz<^fBx~pb=K(-tIq7Ivyp*;CXH$wSjv~Z3I4q+~0u^7EiItcxwxm~E*ysv6@Lvz726C7f^9HKfni(T*^WdAhtE8`=YN>xEt5YjllFD=?%C1{2J&jcdzyiCIj#Nm`3IQri`R?$omlI{}FcEp^=o`dHLT|S6MhsmpjX=GcdE^A!%Ip@(<YOec)Q_U@0$di6w<dfz+Xs2!$PI7`mN1GBOo82`jTBMEFa7m_mVraXwIlfn5^VoqclA;al9<E%50+=7r&wK}&Vf)D9&L^*CE2aQBsu}h<@Ct-JAtZj-2XU@Wi2?fMi?AfI*_NgC|$09*t{{MX$Ek`#}0h#JQdfubwYHC>d=Yh%^Q7cv=N#>J>`N=0c5)KDK8<?k`%1=fG8iJ69H`X7EBR*AQ{h!bF40dAQ8PrDE07#Rb(xABh+j3!tsme`{W;ruYnYf;Mea1$bNO9);nwSC`oJ#G-OV6(6=Tds>qwL;G63Q2G6qQi4?+nMIf=4@r42S^{9k`NJ73;N|R4z@Zv?Bwo7LH<VRqlS^CeMF(SOjMtf46Qo)H&vT^d|rDcfrTMM{b0uDuj{3V(f*-j2e6C0a8yF!zmx5RUYZpWKBD{hMn9<5N8YQQ-%C_(=ZXMS&6#UCP69!jheVbD@*3k5}ufww&5bl5V7wd55E;T8672_W690u2BSO%4fqjj!hy<tC*9(Qy@)bW1V?N5U~9wQXX+!0o$Rx=K-FpEpQD1=MEL?D-Y5ql)dwHC5|)n1S67@9_&DrlZFBN+HS$y-OY7)S97AVf+r0+^JK@AmmBjPfG#eP#J9YII*Yb+ts=nO*#t#n8|o<FNy7PI*i<F6UJ8+smSy@juW2q`>k0Fz8iR_OpUP$#)2BwJceAn85ayJE9gJT3SP*0l9v!ca>;iJS#G4+HU;ej^{4UO1iCHimS@)VTu{(lGdV(e*oDk5$muh!*DFbl$QpCx@<G~VJt-M>&0w@u!@#f{x6xt!b7lM$I$cW%2@7!_ft2)~1F;?Fz7uakDMy`%Q~~f%k0$K^;5=^eK$M+E64V9DT|l}D;DCG-le?Vj=jaX6=%Oi)-wPrw{~Fr__~+p*I6QzF(t@jH^o1epQG+}6gX9tZX-w?KIZqkcpsIE?^1ZHWzXuy^W+R`myM?5FU}&R>7;X10CLGyTH{ER9Tfh$iztZ2R;=hhIq3aX<9|ZIjllXXeCxV7idQP4=q(&faD4XdSP#81_Bb8(B>)T1R2IlS{jVgW*+*z_MlDCI_Cl0VY**9^*Ua1eGy#8c67nYRbL-hv_js7_><J!PO0~*T?A^x{BSFOc#C?y;@pB*Q;40BX%^vehcO5#wwqVu@1!-LdUO<~j!c41h6aX`9YXr<)P9<ls<6cL4+yV(mxc@!aT1|gwpec$m)O&R_d0f))~5Z6;sf|_ou@{mbUyg~DM3t7C71OZxPm!@@7Pb2L+y=F$(*;hEaTl*#I4|U%hXK9}*cD{RqgPdYQeD9m&S@q|%#<N0-gU0jb+2Wo})U@`OI6^z&e?Z=F&m!K?X?`8ZK_&F=0i7cWo2;@&hCBoK=9|Dv>_5DzVZe?!e*zSuR9wpWL&sd(aOU^lB|bR%w1bayF0)y70|@)Zp;i^WrCyA>4+Fy!ur5j(C~0Vm76hr}-Nejq1!F08rZz2?KA%ey8yLr1Wg91h+=g#|7-G57d+))e+*&it!eNrjHCD#n8f+$PqMD2&sW;K<^{a@n(`#5Ed8eiGi{TadK<Ngx4lN+%vxGNHSwLsXwLnH)9k|1s*z1?|?d#Hc_KoV|rkYS35#OR5G%CJTm13$Q+t$+}fq!kle8tI?timt@<a3;O1~i?S4@r+)hjXg<aPOgM#w4`a9_}J72<YQyTS;e)vN+668(WLzsXDSq{LXmEeLbvmEeaaG6S${in@i09Im;!#HN9cN@F@~<2vkS~Bg4vYDLAq@QV>uSOTzRA72r<xrR9NpXK9AzrHhyqoDDi2T-`g~Y0aWq*%&8tN{Pq;wR~LEuuTRyz}r0YhlA6@z_@JN^5Rl<wsVxp4D}dSXyZZ}(jY~!wdEgnjBxIMOdyhK2n=K7Ols`GBn^>;$X_i_<R~|#U_x&AGIiXTp!P4K_BDvP0VTeJG2j!31`5NJ7_vBBWK*efrfjCZFyi?nMFMd<>&pwgGbRzXhY@!$kVqWjvk_wm%0C5?MDIWwD8D<>E$4xCtHKU8^F&np4B1oP%8oxKMEtoHi@$_{=GlN$L04Q{ABTa2pr|UsJj_s8N?<3<r?Ep(@?9$wxGNPWANu3E1`ir)@qrsE*e5C|L<z=Kzs&INZPjCfyVz&976D0k^`AhMiGgJ=-eytdvEFnnHfa#B2pyNgzdNQ#nxNY-zhq_D^ZuNlK;Tk@lo)KN75BJgk;A9f=-643K5eJS){UDEuZ)%NvVh-9U0)Fg)cSNN62`MGZMjAZXV#Vx^w_KJZuo!_?lJr1i1$TT2!VvkEocE&zU}}*_2B)DKQ#NIi%181sN7Tx8xaF*;q&Lyeb!pJh*gPSz$&k5&4QG`3?etpaY7doaMI&HoMET#F}HyPuFMitA@LK7*NRUAkWh2Lr&!3tPtYw7z+weFG290#ikUAvO+cSlbl5T$)MpQ?j}b`50eTcRo3u?5dB;0IsB2115;8c~dB2TX6B$s@1%vw_;CrDN2J(w0&<8|glqA+29Alvz!40yIG-XS{T&ut$iN(cFvLykPBt-e%r3MjLKtXc>!{WBa#H{UWAZAHptm?Eue)Dv>n6iIuks>Yt8I;xl=GAMC%6{A%->)?Arzlcg?%{M;(Rt&<K0stQqiJ;?BWHxnt<Vm|k{y-+n7A`(Wytl_j!}Wd%EAruf@Mq{qG`UZn3R}K`QemV6apAHIN;gZYphHQBrFiMDym2`aA!ImkjZi5i}fT}iB+Q71VUf}VyqnqA9|Dy7tacgaIJyQWiBrUTo&ev`o@c6u%?jmFZA2zw&y0Q_$N9lS%z+no0u?0g-#w<v-kiUZe=VYNA+5qjGBP!S)PZ0?nL$tK8+W0rm5k06H9(_9xC|wvTRG(V0vu(1NJGC)tiFrFVr7DHsQkNE{U#^^fO3rj53IWp+?kGuRkunA7qja7P@|&buZmnbM6JZKO0X|##o_4@iC|dMZ*J?kz6$i%{Z^;AWI`@z`&w7<h7L5UL;gP1n^G;FjKoWnnU^eQ0&cA7kr>=ArXY}(SsMStl(<(W%s~o8lY_5c+g<G%#v>@fO<VcIt?{oxb9#ag}?teGzm-tcvg@=;7u~11U!)!*6^N<l1QsOf@B^$-$DnM$zZ6K1#am5|7Hlh|BxU)tb<Y_#BLE&-W~;%r3AhwHi~>mF$sWdfj8)6n+{S6H!Qg3eoLwH$~`KlBa3Vv$oMkpDndptJF4WIoPSZdlXOJpH{zFN(-@9o5jvE!y|nwK4OcAq8N#glHqks#IXe!Ba{IMq_$2UVATIfS0%zGeM||Fzd8v++yv5$J^H$dfur7A9tCEbPB4cnp!c>jlv6XdLG=7dDe~fC@mHbA^{m!Zlda+#>AA9(+GpElmmUp6ckux$^BIgjn0fJXRP%SE9XJ)bQYuKCTmd79+Q;h%V>v|+wNI>Bq=d<_z`M=|4b_xvRgzsF3q~nwpiee4{ooXU);7I+^W0)Fzh5jWoVtHYGzGB(eQP$m$;GFQ!ovh}u&#O6jL7$-Jz+ZEQ@a?ntb@)^U(>_-(*7cg?1fNZ+hRR1i`%8&_dz9`H-WtqE>5^%We0*XyC)k6`2@g5fXEFE^07wKso>CAmv>e$M;v{Jke(>931Qd|blTz`SPxJ~QXoBfVL9!cffB@KYn1lILw_pTNbVFPy{}edQjYdMAF+;1wj)rG&S9^2}kJ!vjWI7|}qxiY`#Z7~Ud_uzDFenGaNq=#n=vjO5j29=z?w4=@c5;MBww#f?mF$B)LNTq<48A;%?|4wADyUg+{>PG~^L;>u;0NaB5)=mmpLJEsdM689qm%BZ?)S)yH^LRZsVvv|2aU;@VDq7ogHU*QkPIafj4W|4hElc@ky_&PgHSB2A!<-sl1y+3nW@ePJ7Z`Iqg#qS@jFS;-zK#NEd^aGzRO)CvSGT9AP02B2lEjg*qOr_IIIxagAjyPGFJlkHAI<HeN{v_t>l1lad>dCvs&3-$8O+I3SWKA#8w;QdAK>&Hx}=s$--FeiITDjDU-$>av?8mR9A0Tp`!=Yw2pZ+Z2|xk#Q@jNbs3ITo0@&D@0H%RF2=B^ZDg;7jn!5Nzv)4E__(Rt3RTrf(ITBknBbw<>SwAQ0m==$%LShEJ|Y=UJc}nV26*dfbpRba@05$NM~?0S_%GJl_Ni`P2-aXTz{}^Cd=#jpCezhL!gPM~J?qzCI&Q6gcsVFw<u1sofcct>He8b8S+y8w?mS=b7~}}(IEoF30Y2}IovP!oYW^G&RQd>@UgA1w-}Xp(TOIEcjci{e(-hao`~GkJv7*K_<;zyCDDmJ{P%4DG>R<}=3jS#i2-XlUY>JMf<4Pdi<sw29ZC5fE!Sz|8Fi-|Dg!~Hi5Jt{;gb|t<bJNPKB5kX0t9N2AVnYh0M>ItUrjnGft~xs#5qG+LrWH|@z-d{au77s&9KtJ++OC>h5XH&#Sf#`atB|hlP7M!MDLvteVb2a7+0p?)7LF55>+9X5kW`%BKv3Ff#*}{Oo+uwGKOkjyf<WF$d}SoEcpk+Y%<cqzZtQ;qr5S>NsYqj)wMS^KFym)7VvJ1;Z>gTqx#$m^U1*>mp{iyQ%YzUk6F>ons?Qq_-SiwrR!bDCVhrx||MOADvpf;Xv*3ZtNw`s(+Uq!RO{NWPB2}gGV-6Il#>tX)7UJJT*w8>&!xS9}J#NLP>zhf)Bx3r2m&rgvEZP+C<hR^TF0!p_lr1RRMfE|2n>c^vf84to3Vb$rR>U|M1;xrWB$FF@%xmSxR91u`G>>`IyA}1bEld}%Q#!@GtBD&UW^#UkMx5zs*wBR+=>#rjs%H^za&)r^kI$POY(huDI-77Tp<_)grff*!`bk*yI>^Y8w5CCpe?xdS`TRh4AQ&T6o6fR^L4S#iHnvj+TR{!U_F+jlf&Y?Cjh(G$!6PxseC(Eh2;t()j8=h@9Ar@gyg@cwy;*{QoK$<mzH(j@K-)7GJ+DSer&%0v`t~{}vXk|F5Q+<q#(>MPsubZ==WUUJ7g79^39d5DGxHodId2VhzeKcYW<mxSeJ@)9L<ZIIR(8Y&ey|Oj964k%8KPeCD$r1nBPMQK6^Mkm!aX0WEYGd^zavR{L&~8D3t6bASP^7J+I;xUno-HgOhV<XYN;#pSty|e4Wdz09r5fPIs?tCsB#sSfxkD_g667u3ejF7xY3mS&G=C3Qh*NGoH24&LwP|;{v_rD%KJO9k`G`eaWWv^0$>0(puYpDkSqil1JMUCm4o<EfsJn^c*OH6_~H!GmdX}+wqyhB$K>UYp=hm<O$0&57m{D^Uvp7)oOan>7W$Y;0TAH-=d0e+P>UfIulQ5w59P=_`=mybf*>BI_Zwq3ms}rk48edDgMfCXU_TK9cX;*@)U)!c{*bF7-+KK?4oG2$Rv)~DF^%zZD$wI|NEoYUPD)FC4k}H=+-7l1E!|C?8XQF5%sfCz3Q|x}g)+e8n?3MretG+vrS&U4Gw_k#|IPx?U*9FQk=em5)!W*h#KScfZTpNj<#z(}1z=Eq+3lHma$Of0sZu|wr=BA^HMnmT{1D})8Sw-jB;7sn{_6*efwZ8tR`Vn56)ovBlCJh)Z#c@Su>FCaupCE-0H*2U1WzoH__6EO_kd9GV~wTGOYJ4PH$;K+_Jx6O$g7bggbMuiEY^O=^&%#WWezwCw4`!MbdZ;o&Oy_41kqeL4m9uWj4IOjbEpDmX1^^ZsYK%rG?Bu-W65CuSkl;q_Qv+6@^(gCN=oJJ@;X3(gJa5inBPT|qv1%ZbMiDI7lTkWBw;MK93`cPU95p;8uqq)Y!<{)*U5I1j&FxM_p({?>vSF}5KYj_vl(1y3IK9dnB`d&=0p3Xm?J`i7kAQqQy6IR41!|MIlS->ijqC=RN32CG!EtP>6uuQqJ}(4gg0CP(~DF&Ad29G1gBfZC*aw=VKFapzChp+kL01-Iv2TJD+AuuY7nmtfKhJa)fC0@cSXO@syljuHi5?5RL{3KQiN=e*j1><`vHo**PI-_|1kZp68nEa4MO9@>HFY(H*gSXSe{kl_tZ|HRqS=);YobsBd3N{0M`{|SK*!wX6R<F0+O;t@S}>(Y>u)`zs$<o_wr@K&+31QCbhd6RJ;!cJ)4ye#3Yi{!~VQZDK<Wh$&^>)uvR&W04iu2$d@2>!<wfq4tz8M#=UFh;2^ik5~fP6;S=J&5z3&@vIKpbndbqR>0%&$rShq;)3(?1p9^V;$e)<Cs3U@RDma_4b;ChOy%ANhD{sV9jr4^xYthEqCOKGBIZV|vY7|HVf2|QnI$M10%!(wnL8t-MXC`lv@oGb{`8KVUik&tMB&x<(R7-8boEjyMy`hlF7d>=+MKdKLHxeIky9?ktWS1~*h9}}P@)5#J#MNDpd^L7pCou<@#8!ozG6F3WL2lbNMeRX0&Mhi#XFL3mND$>Ahn25R6M8u;1W_VD8gYy_HB8Q-Q7qeY(WuiV5W?an2lBf-wUm9))x^0d6sG|!=|v)E&4&AQFj6!2Cv(V04k|!c4(-<b^ZIGq#S!d@W|M^t%%oqncJktg?RXG!m^jHm1B{C)uu7`_HcfL@$)+j{IWq%$l77sUGc&lShll+ie^7g%R@k*31<Cq2{Z+8A0sVzA7&pJN!J>tg!)~#S;~DD}pn!9y2~cP`1`^yFN^?Kd@+T7LV|tuNEhy~r-9h>ex4%1~jwu727nw|kkQ63}=}X6USJT4}Z*#3>P3PZ`i0@|uGmjZt$E9GaKAg7T8&hLq;1SoyVME}6ny(lq+AV0tGh*4)AZ5U&)AX1xWON1K87$Sn&TNUyv;-Vh7Uy2=Y}q&J?t>;Xnc`cfGUfiA6dS$Ull5r~ae_T0eD)E82UJ&POR}xyVeOUU0rEdM%9d<Jj%F<s>aE6s&k0Y=6-y`?lzz3EjCLz`s|={5Vwqi0<yljKRDx<3s&rlPL_1fiks1XjU1s|e*zV_yPjC~?C2!0|ioO%aItJq%f1&J9%WA+I($K4@<Qln7w*|cT_Rk;eQxWbm`*vWnS=qxS%Ib7cJY2j48OLUyzcDYwVRNf=ehy9|rPLbg=_!qra8$Ee6W5w{>-+$Vu*BUK-deEM?+=6X#QINDJDQ|4%<90BB~;6Eunrko@IJ+=FVFzpUqK7<F&l$amc=JSC(0&Exb(1YSv8cCE2}`8l!UnZ16bfA)Nm^cj4a3t;_^to|Btl!s6zkvMik0-QvGG(Opn{)BD?+-@8EsnfVE`>-Z4G%xY7?NZ+KJ(apckv5od5E-dtWYhj69-ifxA@*Vb!6CCy1bpowsg0TiVCnCJYm`RQK@-7xTQd9Y8bjV<J$41d32`s&M@bcbe{LK9!txYSyUg{2|BogOvFk(`qA-PIQZc6k}(L%4>w{jZ{Jqatl{vEXQ=-AVldvt&vhC@F{x)LvtPt+2=iiGlPa-GF{Cd^(o6ZAf|Vt-$||E_w&vxNYaba2t~3r)kYDIzx-O<L|w(gi{m<%yrfk2ByJC7c+dI81Hwl8D0aWr7ZH4{nSH%<Om(d!R}K@VdTi^AbD*PjQ{uqVBY6R884hgc!I;v$o7%~<wr~HF=a@1xb>qm%ox%aV=`uVygs<<;?flee2khfuk3Yr3ZTbYxVTJ!Uo8xJYG8S5(oKCGFHEWg9V&<(%-`9|8$k4UuvI}K@`)LJ&|$nCUqqir7wpvUhs|gl=XWGEo{HbnAep6;C~CHyy0tny0$!dUES!`@oQfynpW4)!>WZ7W5@)b?_MH_eAdx|!D>11S%LVXwyk4CXk4SUP)es1g@FRm>@0p?LH$;oqR}selyknjsHlDZtnBgj&*p%7fv(piF9bziSR;zD<wvsYgG0+4SRyq-dv^rU@s}+KE46H9X(wuQm+~i)?nKO}>-;J3D__tAz*OCU8&Ow*CK0;M!`!ZIoSJQo{P@k-_#>y2^SFU<mVIT;EGJJGEC!r#j_3{gVOt#cf{dEL8ake@h%c?GP+~^UqR^^<!bS9Vr-IP+^RWQ@C)7+T0Bx<vh41S+`$I@^HWyC&M@14R6mB8ln&>aq=WlCFl_Wls{V)EepkF>pfJ}8%wW3mlOr~fAeYeMwkPRrAh$cP)itEYHI@*W#0z9IpWUji5uODFNC;%mv+69sTU6K7<;y14ilk-I<KxzP=_o@DC?g^<R5hVR_^!vj)K!3WF<W;$Ua>ZYQ%@ORzN<gKxCpz=Jok_31?2L^y_t_sqG2*SJo7IFR?3N4so?!&3PaD||6Qe+r`NWSEum|dJfK4dVah*D!VP|ydB@Xetl{N7*>cbnZ4ASbg!%(QR}>v28g0gyB*mC7(@Z)B>NhNFDRx>0Pkc?*b)GbXT`ZbYizoWFv>-dhSlw7lf5hiaEcB)>Rv;&D5WNTlQKCI7<Xy#m(EYgZlML1OPinWPo&TYSu1aA37E?ctd+&+zMYl#_Bs^_-4kKL>lGz|bHtAofYBAF8^iN^gsCSPiKag6m06ga_U?9S=!$o*KJ*(Cbt#r8&-?D$S+!8;`FuwM-&UsP49H0*|7D$ge~{5}JkT2K9p`Z>0r^k*f_i9+p;cSk^+ExkGX`#cwP%I^W<7usdt=A<B}%#ysCbZ3Xs4S0N_nq47HBcgWM=9rooq8>kWl(&p0fy*Z4&RSTa8ma@*se3BrOdH33)=>?lhGeF^enG6w@)q+sdvyjr!Pr;s{<g!?cKuQgcJ~7$0tW}m2F&3V2^Tml@8a^&_X8n@r)~0oo90`v7CAY96#5_rS_)xG-5Jpvw^9vG`g?jQ0wL@zBSXh3P(6>*!^t|sRnNWy&2_h8a7qVv0(>X2BBtsmz&L*l(L#6e?eXB*hvL=0^iAoj%zE4Z08cWM$1WpHiVzp^-@JPxvOW#vCKrA`&kZ%#_zP?cwY-RoPE?k?PLY$YPel5W*p}<InuL_pZeNX74+WmwxEOOI*jy9Tp%Go}p-zkJuyMYqSFhEmL$<72GtW{}KE<*KmLiANjEC(A5KEgpfon){HtVLC1iFK6E8!rH@A8%1_4>!=>bI}C|LrNAoHEcsehvd^O&FOwI%A-RN;AMm(RkCBGz6J@)HqN2P1ipzG5U}eEpi^G`-N7cAqh6mm!m|sE-I08>5rY{U!y5-9xt@|8S*~eBFNDS-x!z<l533^HHJtQS^bmn+Pg7J}8oS||7@8^DohKGPkMO0!RsOGvXMdnvJ_diw<Z=BPIPeADt-0d{l1gm^>#rbZj$yzp%G|p)q7|8_Njb1?Gb}#6bd3AxO5@);8vtdOCs;fUzt9-;sV&ZMb*D2SrKeBEAZLgS?e8h{Ls}RJ7fs%DiuW85k&#wuAq!W`T???caDvd<F#$DRsEgM%7y_%snyJ0yr}q;?fb2vXQRag?gF)Ai?FqWLq>$OsK43>wkMac16k2>B9@#pkL?(q@Rms{N?aIU=J!$`=#>;*iK;nOq#FmDd&xldBFHfj;i}6^FX`{amOD|umLY#}Uqi^KYhs(wc8lTH)n&PYWE}(qbqK3(o>6p3Fgud?i8rtL4qUM1PyZ8bA6Xh&F=l?GSQg^UGSQA>H*J&WpVD$184k@b%@D=8lwu)Dh7>Q44zlails9tzO=0&NsrF5#~7WLgoU9cTSE@onhBpT~?8@$ZLHU#E!Qc`2!SdZ*7#FXe!9{K^R*k}Pa$xbHh3N>DA>Baf0iCy93Fl%L27q`Aq=A5*yognXboZ`{`myBHWu%y`&h1}`3YRt-ar>is1+7Ahc<{Omp>KiqsRHr}ZU~393d0IPbNH%PVSe|-n>f%da=C`C2>Z89-#O?{=7%V)z0U2(m7VV5MkF(vbH(QH)mXSy428yu&ELee>$!ZgeF+=CopfG0ChD#&<{ScX~?xx))yyiE57pX^$ke7@s^!EjSI=j_TCzhlOgf-kn3D=6_jtk)u1{YxS^BV<bX2YUTOo9&#K7=F%`^v0i%-R4Zm;u|Y^Wel>%cjSjs3TCu*(fYS(4p<aKCC)fw?^yEdPnXg{c`6S;kS$BxAK>Zs$a6beGHbBcbDJ{SlNp>&NOZhaa2b=W6j<t!nqTEqQ>Gt^+VffE<8AQ^oz#d+<DT^d#6xt9yD@M4@~Lu4Ex;CAp9?$L|V<dkf*R{;q80^e3GF7p-TemfJ!&tXdpf#!8h&`ut$+yMav=W-jX@%Q5f7`^|nj}YKh?9&|BR#!(dzixy2;bMt9>vnD@dS3f%0isZ818H;B~TrzSFs=(4O6x?0w+z_PAfke7_b=VO6_+b_i(t^a9!Ry*4{vZOC_yfzb8(f+u<iYwQx-aPxu_QWHWgsL5}cUkuL=d=-W-6wKx@X+xYeKE%*7-Gxm)f{`9u2Y^AnPN*hTp7?AH@mf2W3uShcIR}hs4jtDv7>7#g;%!)DTbNBT<RVy`=D%v*OxGhzV3J%{|)2VklBpHs)^Z>qx4VwiatM*qO|wPmHLW@{PqeW;v15VFm#}iCD-COmaO|StR#cVJKDoZ#>(J|B39Ue`0tey{%j{UpBUpHr~Ij^QQ<sNHGf`Dx6zjB)?!%6_vqagKbos-TI36RjMQ$Y$gG$l=&Vm1@qdbbWwVwZth5ear;5lrJlo?n>-qkaidjngND$L{vT@Y7d7o91He`jOkfbw342IL;%K1ZgsJU<G3`OZR?M1btkN{~R2{tlvArtFL!y^GUqj;)()@Dj&dI)^@UD)x%fWeAEiJqFF5GEQ>Xd1{mg|oeILy898`Z+3E7+^vaPh}l1K^(1y^;&IFKWQTJ6G!S*W&U^4Q2c|O&FChozvk|M;RyC6SG*|YF&CsLVu6^E57r_-avZVYuv+XBCIJy1dyM_V9Slr_Z(7lVd24Xfgsmp?se0*R<->SzzKG1Vjbc)e#G`Iuh_fKvO5ZHBA%8b71PzctI4x{;UaWJB2Ju!TIyg^&FJEU|l+Fl;fQBVFFlGQ`LrStpJERgqKw4#zIv??Km(~T4ZeB9=KVpO?EiO}P<~zzkJPQ$y_WBN>ci%QFdI}3(jOMC-ofcmi&2R@)&$^_!Oz;sN;#soPuKURix%y$MXxhF6^_~O;!c`;^g@Vb?gpyxu;ioJ%mU%pk3_CCQn@3F-scun(Lx?HZs_($z`WXX2j|#s<E?7<6z!uLAh6VpnC<c8CO@GjP7^{+im}j;R*=qn=7(yBeZh?p`FrQU4Pyn1aW~ZR!KXz4vKy}6(d$>%>jr4~Q3v^>JdP!eV^akO(^D0!@g5=MD4zdCN(J@XzqW`<X_MKVetrT0#07<g)A-itZ<yvpWRfHe3#XxNdI=hd}*3Ibq$M<WDz8zgZSreS%NtOMDAdNgTEnvY}AJ25Hr?#E}6<oz4mmq41fH1c4ta>!rWr1a%jUmA<UlCguEb9$m&Vqgx3z}`>_&hyyzAG|}i`VcE%J}vfzWCM;g1KTbx9WSu?_o)7p(Shuve&6F$!Kfu4#txvvpC(w7qVDp4iAb|4vL8YM$o1Lj6|gIWTi!7ayd@=5M&{!MoP7J_r3+h^yMN!*RK^g8R+hRT2hbRyDoCs2)6n<Q51bi9I~rROb3!M2@8H-Q672J(%b&r(&3A|F@Wh>!yrx%32nHz_R-3$90X4J$VUZ4O3s5PJtLa3Idh<BncXI^7mf)z!A|?2>%87aGAtFlXwAF)`k0t_b_nDBUp>BEb6s>FoiL;aFp#{AVsc&pUU+NzZ&Y1k|42F;vACGZzi_p%REvsUnP5}~$$UBbs2wVMVE#)RGw<hs6kx*7yud-cSNe`C7ISkxR%3!YRxkscI9i%t*rzFkCzqToS6>0W^JY*-qb~!NH}r_|h^0gw0d!S7!bSrKV(4bNZ{wUIHjpObKt`f<(5J8-1~w6xTYsipT>MrF4e}7nX%@dv;gz^!xn#fS*{->yCG)D1c_YI>R#1+{dsZF%C9p4B(hm}U5PKPa%2H!zU7_~8{3l>+$*-@auYPZ@*(Abm`&oeZ`FByuBpe!CcNBDB)96n7^bj^G+BH^#mt)`sK#uhDJom_<+)iuMDSX1s=RvP9KT!}tb#;Kd5jshS&UPG=RK4@~h#1qdhsizC2-f4Kn=0pKV)k;PpAy1jqQiHHRF`{&S}KV`hD69s_&Rf4FsN@>Ddhw%!F5clAs%J6pc=Vq6VUAX=`0vF3g{lAOC&TgMfl8bJK^ccfhla`3@HtrPFhJz6#kLhyp2^jiigY4HCe)~jmMufQq5F?pcQNnB?#jj4iIplC9p{0+T;J+*}7{Iz$|c3M96r&MKwNUeGT;_;#L*%X6x(txp>xfLJp<S!3YYVJR612+q(xX5y$}8bC~TUa9c?-+7!@^YCJQI)b&EHmE@o(+zV~nyv^-j(Z)X5QjO?kZw_f95%thO#16k3Pp#l}#i%PjVhvhCd39g`a<J14idf|#C3La8&RSN`ksg6CTE}W<Nwp0#Ky)%^hl+*N<Z0*wY>d@%4hRl%BBn01taerIz%_9oIFst}EveCoMaLHq&g4&v?mA!_O0_eziies0JgCd)Ojb>S9x)P9M2H94Z9>Lp&XOuw5AYE@5!a$J8m1Gpc3#iV-+C7J{~0M{TK->4RjlVZcMVCdcT&CdYKUs%hoO#;Hi-ru_xTsS1VPksIwQfu6W4>Bmda?Upl}#NyBR45SB9~OC~h>5uG(-ta^w!UCfOC31-#{F*d0dvx#+{zEsMD3@@*xs>?>h&o$@#{WYp#`AkW0N8uG1epCDKB?)@i9*h204%69JHP*9aa?@yBc2n%c%i3Qkj!=yF88Xiv&naTFyS|a;3;Fjq2ulE5mE0ro0>7Clmaa#qlO}@7hzK^OoaCsoA>`h?B3~R>~r08^UhB%S7Ab=Tugd%?ILk9lS7Q+XAHiLA7KJNp$?uV1$v|tVC%r<X+Ue8t>EeBK=etS#YrEozeg+3sDt@g{|ffYR`zRizi)!*?_EE>=lTbwvEn#HpuF@QIK`l7{G`f<l`0YC3oMaZ^rWH#<1d3)M&B>saW=y1E3jlbu-qLy^VEw{GHg18y~L|;?ai_meVr*B(LE^|$vve+I4xNlKor!S&QS={6d6^(Ks*_qLBi*K)Hx6BVp?32;b>5DG^(v?<HmR11-EZKy9|2{OfGg<y6oCTrw2%*j)+z7`wYRRrb#lDm3(SbOMuY%Um0PJjxT9+#cn4ObC_l+!@DIe0+ZW&WVDNlH6bY3$_?YEx!#b@nQAgYjrEP@4#1YDfi$Rj#5C}F3#g7{g;qKVU3Hi*LR%0tB|h$~)l!Iv^*)3oKW{T0=a=LI~xQU?&(<0VJ&0bwPP<t0A@4py`df%hW<8?#AMHt9~I4o)bn0U;*|jm<M~%;&tFQ>iJsD2SIq?ZO+SX*M$xeI^A5Mfwzra#bUpva_ZOfWxT>g85k$9a~b$?}>9emo0hwA}Kj_uKi2s0FF{UA!4h|x2rN_;B15p<42QHJvbB$qpbkF%7Im{kd%#*ex3Yutp+J@_$QKH&50i@OrGcj<j=^1?vwaHJf<_F#gu8h!mNkj+2mH3#J74OkmrOk+kJIBm?HOg4lIG0M3)@-0Ehbk|A5$PMmOxF{W~%@O~RXOi49NEA=<i_E$g$cPw<z$LOelJlJFs+XqiEq`t<=N+w#}P#|scKRC22?GMO}b3t+V3i`;>G+dW^*&;<nUg^6t)vq0RKGGef-oQsxVi$sS>{27sng9OvpcDQ%f+KRt$O?2SFaaTclPc9)Y!Deky9jFKv4&ibWC{7;KD3Rz;$GT{C=#)1a1m+3v>WcwXH=@pewrEXP19Uw92RwbU^PJ4%iX@^E)M<$}8J}_yOo|m$fSEyJNiSk;3n@PWKmH5=3-2K~EzbRfBos{`J#iEXmG0_U@J`rf%poQ;ttFMBprv85SBQgSTE$&6g*&_1qEilSu5(x%JKQG=cQuDse6jJ5v?aw+)bPBIEAQ4;p`l|gjxzE+O*aLGZ=pfUE?7rXId>SXuXlJ`NAmHtl`xwJ$z%jgFwp|PA9IwA;Soa#1_xDwVT$6Bk}JQ$yMGmkdWEA&h>QO&R`p)Ft5fuUVy+YFiW<S_<cN*G2g`(}<Kg2M(}{{_dLlbY-LuQ>LYtJb$$|idqI#gZRK}R1kX)5?{D#gJ!UH`4eQj}R)P)OfNfwaQ`8cR=G6~2Ta(J0Audb;z!yO-1GA}NZ%leAE%}%T=PC)~Qdx-8QX%{^Ae>0?Td@vo8OW3RH_jedb_*P8z{cQCmwn-2*f-TLI^w*e1GjZR5wR%yl72v~&>Ou+&1U9lQdd}gMs5wm?te&{(XIxDHTkXw&ISe}Kmb)^x3q0`Dy03`!uDS*TFrv3^aR@Tey~-fv+$^^aW|&!vKBhF(6<WdeGp+GuQctk6)zB(ycao@=-dH^Xb>COeobYaVd(>HmbLn8pG<B2ByK@Pzixj5F)NS4iQs+{(Q%RKm6!t~Lxu|A@8P=K&%R9kVJIb)f0C>}oS_+j8FNyBzmR4WZXP92$SB(v8;9~ZSJF^zWSV;tJ2zK^f=P=4Q%wd7dJvqE;WjPKL;<Aau_0As7G&e&VEQ5y@!-Y%OiLL$*UrjD>wjh&Kn+ZkVVhMD3?u*#GfxVZp{Xh!@MOptI_{VY{o_%i}VOHm6dSx}$wET_7{=ey5X#@vz)clwM$fCMX)b~U1?LR=tsAvcZIhe!-!UYcTbPOeK?JAzC>D2L9a_Ic}XJ2i|(?WkwA*+huJP$Wjgcx0Td7~XVfDv0-qETrhHFWYoz(4MEAykBBJOVo|XSIhFZwP>dn4`XgpHBuH*mu=2WJ}Un&*g*7C%TOraRpA62*5JaF3$5jR_q1Ar(0F`cgI0)d-B&Xm)kQM;wd`xe1IcZ%b3|#C1a@!_d-kyU?R&40V-%2(M@(Mo(K+UIuDp`3YP=p$@z>im7dZf#SDHz%58|;IETv#;!rzJ7()rTWQmxxO%R?4y^#B2F606P3(E6L7flOP%+3$i2u+#zb4oV-8kcUm9Rb#D7+;4O?4iRnwZu+$Klmjn9u*;wfgi;YEzL87o%!A3<!TQU<ujc-EGDITB9;F}i)BgXLA1AM(*HS-X(N|rObR-;;fL053+xxJSbcGF08(R|$z&$nI?%=%{f7UYNoHT~s-;wl5|7XzI%%<)0}Nut#5-nM>G}i^naW_R#fPwu?Au2`>`CTf@VFM<ES_RilMGFPk^`AMRT-H|*n1Pg{+-y;@rlm@Ck*T8$nM3AKcm%60UCK5aJns&i;^Z=j0b7*oEUkLZtBodiO|=fh+JW-zRf^C_(7{bpFMz#bZ}11dKN2*%eAxF{iWfbv_u+ROXiBO`Fp_Bwu91LqB;vcd1=-QzSH;nwf6T`50ledDA8WeFjXIVdj-8rgk{m2M@T7Ni;<WOrJuQc7%3b4_VJp5?ZYXXqk%*}pA>tPYj7;VGmYSJ-lv<Fkd_K7XWvY~ks!%n?`Yvu&oe?n<VQSzy|V^sL3r2=CXKqOzX-+xV&9{|rl~`00fr*|Y32zN^f45<q`{s#(X&0;A7Qyg+;e{Ln>^1PfN@JMzz17mlY^8f5kYD7ocLFf*$k1J2Odgs?t)@&jZ)n&lXt4WaNyLN+|$oDPWp}wl}ZR=gZXTMMwnTVmS9!xk$lz=JFA9_il^`{e>R6O{QV{MGI^ZGUY3cg#A)+uyEYTd#YpO=#fWM@VG-D9RN)`P?94(Oqc8LXDsa}x7pzPlZ`DY3eAPRx)9FVcyn?$B@>)sfS2bd%?P6p7)^gE|Z@^CjBa7lQbzd>WZHPJ$&8<=d-^Vh*BB!8!A*TJqi5i`ZCfKg6<XH{oF(e0c(KxAzIgOHr&}SI@iZu6nfyK8m9s?Hh86I+*sKaGUD!_u}7dAuw2mqR~!<qeRe5LU(o)k@R0)`#jF_m_EMvqEAIM4tt?DF^kAYDlWJyFJVV}Jk9muoV~Cg81ungec@Fq#%0#i>TLEP}T+%jQ>QaA|EGI=E=6DzSH&NTD+Diz`*uey9nMmRLmB`=|u+2dgzw<m?@fm_kerY_aREiqJ*)%t5QT>$^p$QkeELVPis4G$#ROZVwJI^J9BO{|r>NxQe@GYO2WlgJ)`z<p<pE?r_hkO|P&_J6I)<3UH=`weLpf{0OKsBAj~K8+&81YTS!MJs=R|F(q*)3Ke`kvKK}dGLury6oX*Hhnks_Gn{#M67VR!AtZYiq$B7{)<=HFDj&28*4>r+A+1ZzpM?G*rV?Dx2#BcDc251ZP^IGArDw{kb-?U+xi6kXEfqqv+bR{Bi#m~&754p=<z+q&Ghg{$5IDG;#?>9Mqm|Ju$X(B8^`!ms)q)1<Xvaqkn*?FVmIKGXOXWtCg^XJvomw~_#9O&SG+)1KQ3eraQ!;HJo+{{PMrR_{MU42Ze}JI@TVxH%Q1lcQJ#iG6%Ma5P|8tuqw=|fz*sT2qi>~L=B-oqcl=T)Wi(LBp8?Y-MF{Ias{auBr$0@ksL8DN>^6lfKgnV(+pg^v%rU<z=Wu0z~9jo#rP=)T8R9S;*;<Vj~M7%`NXc>{wJXW0%`aI6KjW^x|tjlqpfh}5?$iAi*u74+d(tQDPi2vj_<S>8oi^*Qg=+@98o#L^i1}QyP3QLDOGq%T1etLj;eBel<{Ifs)93mdNn`64s;QWju^kt4JEgTtc^l{gjtM7pCHTnRs;c(>yPwK95Tz=b9N}puW4@VtFKv#gfsCO7$pid8UIj)esbt!p>P5|EU^%GjBi>=9t%$B?<t(?;_<_OUNCf#u=-|!>g(#L>U5jTV(Y=PTk#q#S1;UwLl9Xx>P)Spcy|8}sgQ`+%#bR2pxlTbPlggmUYrQ{#7`hX@IZdM?6Wb70`P5b$E-oa9*P?HDiA^?D$A#{^2OCtDb&5mq;NshFrE<nC_&(I+Y-90Pmx2DWTtpL%DDU_EzO_i`Q@zsg}`$^An8kngcg0Ak2^-y)X=UwWgwin*b6XL1>%I(@_5fr(PqM+J1p(z)iqa_n=3Z73Cz3$<bzd3euQM#V?B?1yXWcmfi<-#VKCfdD*0OZdH9at+#*Vg*b-y(*k!JAGqI!hwEHPnUpdTU1WmeE`XK$VPg0{EB=nqip#GXUJis2Cd&m7$X>@3YMV?`K(Wg=bX7v&v9ch0N|qxia#e<NV7=Zd(vR*u!TJpeCsD9vu%g68ae)M0-o)@Veo8eT7=sbvo$`wbsE72E+`UMbZIrd`@hwcr{dms##Jp{=*Q5)e|Cw(Ze7D1$gzJJC%dUKnTg|e#&BrI#-~Aw&JpBEy=YnQ-~yz!5<!zdpbn&$5H}^P4!7D-pVtp^v#nDcDPnC9S5Px@*y5X)C<uWw%StD_5%DMB}ao`;%Vm$2oY^-<jjSYK^TNH{A~}e#jf3-&@t?nl^c%~D4y5T+3ii~2=8UmNemIhBvTT@L?(r}%|S!fsVOTY4|=qN_#hYKm7?kiYAvc@3&_53mmh;I>RsS`jc@=ZltpX#Hnfev0FK5$iw@Y!?gzgErwUaFqnaTOAq7LA5HjD^cftvpHB>b&dHG0;XB0t656_*CPpoLO4w_1Vd;$OgbsF;ARG;@3B`BW94??3X5Br(*A(gUp;>aN65%%XvHj83){$yZM<^rVuyQ>lKU_JfkME!^NuhUg-QcrV(+cP)<mlS|y7XXz*DwInx_jOJ@z|bn(SF*4^pn_#XCICFF)K-cdyrE+1rbd^^Z*fCy0!QCW>oN?zYqZfRfjX*b2oDTxYP{~o+J4dtP$w!YZv!I`YK%;so^UZ?n4IC8K6POM`V;qs=ge(oC;+eHX(C;YuhhRIe>oE21R$btm>>I~htu+tI7MFqDBt};5J&ECV_re@(vsXBw*O+1LhXe=41xJ;w+O5~p1QIA-%-)-u&#&qQ6Qhtbu9zipf_W6c=YUjucHT`fv=;A=@0V-b$J>6HEt8dQCSM_WlS&DK6h$lL9*~sMw!P<v%2{R2c3We2+Z=iW}rB#M6tO;cc^&<4+F|4y5f3ofktIC{H(VbZLsTAeblGjIzJlEdeFzW(e}~zzN_)X`084prW|T*W^*!AKrxyEtmq~|2*p}qy~)IpPl&0&^a97j1p!&CYAv&pIh6JPz=&^enGy#`&PLiV0h@x;bgVM0miPFjf!@i7Mw1VKM_63r6+>eiHzJmp#hfOsfs;&C2*M(Gw@Lxw0~Gn$>TAVXS%8deB%IQM_bj7P_1+CUOccyg5k+%@H@E}EVoNQgV3L$%=8CZocz_3OyukM@bsGnkAfWoG<KmNuAg$b<pw5h4%U0Kn+wq;Wq>+0>fWr^VnQUqRDV~;el9Voq!k{~XN^a&<+EZDnf}~dsN16>+UyIF9PUY&l!1kiTnWoyB<W@#T%!p9}S%8c1M##PK?AZxpT1OTDGmtGj81h^agli2@v1hxNF$}w#h{C6yDpobIAOL><t35<X!`@_ru+A-7W4}-{_RL$SS$m2`SgSfw9KP(*fThriG&Mdgfd<{VD1c~d^}oqiT>E6PT!ARAzX#Clrp}$ne2j4MU2W2B7?dhx#v)akmCr0IABFcn_)C;QCidy6O=+9w1DjchzGKthJLcydB`O=si#v^vn2}(<85<x_7wzh0Sb9PKIT*R0x$d(3;eM+uhWPLRJL&OB$vB^GmD*LiEA>KlWr9IuiPA1_i`7_PQ7m`#!Zhz3qMEG|Cl^kMhEA|@uytPwJ*Sj%Jb95C1Xc!_<k?vH*E!gsWxL>XTP1QmZG25m#Y9}dEEcF~)`!SSwxKGVc|!$cx-f0awkGo~2y(M}3yb-m&I*Rjcrw&#pf2V?af7~*{T?q9K6l!1Ut)wsjP{pSel7*^=&a)Sk-@@4+QYm5!`NXJv}57wF@s!+|5SZKHuVB5q!$RT<|K=k(XPu>cu2zP?$}wcKrY#U15wmvi0Vj$6S68RsF;V<0hEe^8R2RYmmJhMgQa{8|0JR%5`HFfSlo97tYPw~r}FlgRSSr{){6>P)F=#>zTS{g@5|lt)<~i!54uz5MR2D2hyY)SLgzD??D{!Z+?+E74RgEJF}9O`s@K?3_sUn3xp4<@YvW>U69l~|wky+m3I7<p&a3e3fMI@a<S6m(V$$wdE{b~zlQIo;b>Bj|4r^M&gP7P?h=C#3!no`{LHDL!QFMo?l^7@lzP%71N4INd>P^@OVQ>H)!3AAPv8<x^p+ldzChUw4X}d<0BnyR%NhDy&M)FbW;{bWKgqld{F(n8*MI=rKW5H?gYo@u-nt<+Ihxm;sTMOOK$14hyb1qGq!uf#o8?j~mn7g<)NtTk^OdZ#PYv(K(%boPg2831^&ztAwyqb=FD9TIodFVUR7RR5v1oWSJ?EYx)P&(_Jp~UG$5u$i;e8IGLc?%v2DI=sz=^i@14N&vP^JV}7oVo%EtyCdR;E+abFw7x_8D^LRIQVcIvkym6|5N(rT9LBkVO5_S8r@styXQdvqw)Qv)c}+V2Sgb*9u_gxuR_Vv%HA3Iy%Q112T7X23^O5yUl{`K0RRFhSQ>#klwd3KxVk%c=c~Ir@`!GaoC{!G?>aFbN~<|MC_>UNXVeImB9$@%7c^j5Dr2io2o#A~ekrD;QmxjiN3JS@f2qaxdNWsVc<r5zq7wppcVBuC@csT*U2(4Vbn5eAe|I-n=HGsYVH*F~?SEQpPtU8K>k5TXu27y8+X(T1-ckyH3D6=|vrwp!DytYE1XIc;5*OGyv%74nf9%ymqbh>8E!!v~RH-~bf&PEjb?+ZHu#`)gjQjx@FR)NoaB;IE4mCCBEeR5fN>kYCoo{d3x!IUvZ`ObJ;<gz6+m2*^hWpp&0``n}sil^F_X2~XhVK%9*NwfEq3{%gPP(HiE`5!;<tAMLV++F!Z89+kWHcrN22O<>x@viRNZ@0G!;Wo0d~99-_TM)dq@W=L1c;Xuw`TN{P=*H?vW!J#tSEu7nX*ZSSRLZckkKt*p$o;K|H-C|YLJM`Zg6Z&i~)v00d=5+>qBQZQcO@aFj%1C!`<L4&|q$G+!!kxa8(2hR+w->iw`Q$aC9m(@SujPagBxq9MGUy;ucF9mRLGKR9`Jt{;U0oW5Mo|Y8D7jrw*+YNFrHa2(+O%j8fhRs+DqLgOFsp#pHx#by}IIEGR0dQkj@eC9AF9vUSUZ0}06bdeSZ8tM-{zirdy<L}E6FdNFnT)!#98?B1;w=ktDlwx2;bSb0MevN|ViJLI_7P}@2U%#(SEPm#7$6SQs4P)_5@`zSxR+M~{Hn>F3qSmQ%|+-mG?FP-tb5stPgb=sVT7eB{qV7FdtwQnEN`KgZ6>G4xWAc!*!tD!X0aT=UPeW>y3XZ}C<!x|}u@nWT7>QQy}1AdOnB(&D6$#85~Ouxh4QQXi@=^LDTe>-fAS{;;in(ZVkJ^jA+bHl#0EH6dn3w*DX{e5cl?>9>1LiIFtCD^5vn~yx&m79&ff^}QY_L|vep6<D{)=D!rgMB{4ndyXqOo%{XCL>kCtkU68Mn#IIMA5!((@l_QImX*v*C36k6AOq$k?aHnt)wWQC}E)p<}UMEi}{MVVs{PFkwr**;CrC`p44->oicW`{lvmIVa;<~&3BlnPd;!Z2FA)RZ(C!|5G5}sIg_>4IR$0Q{_#nMZLm12P<hgwo*H{$t9C}YWy=)nq}6?L!TwzDaZU|FOW!i-#zB#IFVesbQi|T2!Qz_v0t_p0@}1>7Fe5%4>A^X!FWr8>wa-HbT!(od%vxN@fqnhti@HKxNa4Y|K*4*`G5WMaq0q&&p?wd++7jDl);XtDGL)ZuX`XBZLO=`zBQ?pRJIkKfiS$CHIyfZKs2>I~V3z5)jaxGnw=4klR00-ztp*s*ML|J{*QKFsV6h>TqYQ=e)p{Dbz*|c(R<d?E7R<MH7myXXBvPw-KgGPP(t1{N{%oZfP=uw7DP;^qQFwLzF~)p}8J1+|<qQ++g#_d{rIt%p$tR(C`)zOn^ot1k!=CeI7%f&zJO7eOp`Tw+u;GN=oCn(kw~V>CV-+haStj+&&AEO17F?wUn$|we@(I5wvP^gv#K<lraPYjP^2ZA)yS(`_sax`vS6;<r5(zC<JotnmAk9|V{~VT8@f`$jhh~i3_@-$|5~(*Ej*yV6v`U%iK#f{P40b)c?ak^$b?(k1*0k1Aax(@r4PFbZ9YERrfH;sCb(VP#)k@750&_8Gw~E@A!_}L%#rFfQ_G8`M<CxD`+Tpi7t4ISTDU`~i+arUpj&;$oTnCPTVCY~{azf~QI`zGLsp_PzR3{~=r}Gd0z3%r)xx|477b&>tV8jJ{9~cUIBR~uUgHivpQ=c-aAxFxTS-da-Q(@~wFg9#Z;kq*R^7Y>(C09onI|kH)@w)7nH$sAqP1=^mB-py{0-@Y26w`UY_bfy4N<5fhEmklrER`1$O47Zpb#njo=e2as>*?6H-_cIwc__Nm#*SKRo%KbR*4r0e{1FALZgHI1`_{GorH||1kfl54tdc?5bfTk2;LODu76;Sa+V8r)Ew1|xPrtTumfq_0KG%XYW)8A0IgUE69RziY^X_m2VC!n|y%x4Ct2O?1v@ff*nO0dey(io4)cvWa44zIV+i5dhOmU(>**q`D&eaeFGc)&krq)Ye)=6?Afz?8?RY+ojvL(wZ%I(U`$&7|ZQA)2?D-mpo=4Xnce?<ASfT*XavraY4`ax6F^oai0^hQGwHyVmaN)QRs@&J`Q;7+T-+4uROYHVm;1jNSynUCIR4Tuj7hyfk7!}W$!A4N(^N|ld-dkl>iQE#%SF&83%E3=4?4-bw_-pK3Kyzy{ohrgLj9M4-emC#C*DDi<|t*Zb_W{;Wl^7%#HRWCW2Rr2%_dE4I1GAE~TAd87qmppgaT$kaeJs;2L<N4ET8Sm6IP2*SwAl$H~Q4$!FNUK}2+@RbMMi8i>jVsK1Zh`v5su$7p(@AtK)k0(kq%zIFj%k#?*G{gDN(o_yi4vu?N*Rjk63$Pj>G|Y=H)6A1F+R37QcEBA<eH23)(yx<hz-`!>$j_QzO~O~+M@s)K~JJCc=E1Eg<%~$LAL4b;&thLY=S=2jeLje>SOwzQ0N<lqnzjd%TS1pgg6WX`Sqvnj@3`~ggRQ~wJ$yY|8Y!W(CMNQp5FDRkt;;2J2PQ2@s5$Jyn53Ep0=#y_=+V5v;d<(02~~UNaW#oFcgf2fgb1whPH7Y*$m?$pYh1DVxVfFEgfz>_}#g*vJy@^)DXCdT3rb!^iVeW%G^%O&1_VxCk2vl#_*U;_6pXSVYHMg10Z6i$EcE9Gs>`tQwnD-7I>vT35FzKSKYu>$7850WU?iHq<<5vCY}(|L0BxPXlK?C_^N@ABe008f{cG0j{)H)$|PkXEdAQF(LLl+6D(Z;J$Z4C!w?`Q55q{0|I(g>GvzXR3~j#n;k@Ug%WmFq@y_jQl?@cN*L)ar;WM4Vsz?NMi<vc`26oD5s3`TT31A5+EdmpeWgkxrws=c%OhL8}IkXfXH}hjH<ud4PFRD`@{HIavH!>T1w^~>7ur~>b<Pzc-L+B-yuR>@sINE072-;=SO*HiZ^4N(qNk6>kWkWgJlIQ|WbMo^%WRm6hGxK&yL|oh>O%{~gabaI=?$Yu?${v`xhdSk(WZ--O@w06-dpWKGhFn@$K$c(!5N&3|m*4{|5}#x>svd|Af`C|j68l8QR~IG8lQ~Rg7E2gbpdL|x7eyEiWf<E{Zx15nhew;O=y*dCE{UJn)L{hZ$a&b%<c&F-Bc!Z!U7qcd`X9Zo&U6>R%9<JLCOxX|51@6(50<#RF2cm%GzB-9P6(k*kTYpw3%IYo<}`kPSD;)OQ>(F@?tHG;(zvWbNi(LJ7T)F2r@$>V{ri{RwiEJZmbXcFa1iYB6jXLa?FkPhsBxKU>W0JBoz3UTWG(vCh6QbWMN@qm6DA@gRc)HZgfzn|+d3iQ=~LXt(LggIxrIpH0a_y<@T>N{sZDCRU0S_-HU$?^O#l7L>?&M6iP_S_g`7Oe*OVcoc?S8+@7K@qYS%eu?pt=BLXm$bf%_sqta4B{h%SSaE?2Vg{?t#{uU86!%a24ZN)*_0F{U?hK<gX?K0$^_St1WZm$Ezf^=7gIn>!T6EON2pWET*JpvLig?j}sBCIfrXV9q&c`C8a<lvGCrLGxRLaUjJa0|f90G*huCC57a9S8hhhaM!z7ned#M{z63FZD%-*3=KT27GDApC<Dte-<9tFvzq(<d=p*%-pcU!X{o`$%^v+z>V!Hhcfk7M$>veYaBaqAat)L(HVvL`vW@g4KS%D7EW-$gyE#Az{NbNc<`D!>fpZqQ0jAk4#J-p&!#1%P;w1gBJ%Z^u$K_eSOjpB2eDmuJN5q_7)6LSq{~FN^q`cW9xK1v5YW{n9Dzxd7CoyW%FKXohpJLZ@0V5=J_~^3k!F!vr%6`|&O8}H7n~xMpWF3Npa_V>#FunSGcc8LiA2880HQm^!J~O5Kr``WSU9AcDMqX3UAYpBH&S?8QSo<bIDh!5(UJv`r5m1b^3a1)>-Ad6MX<?2C>kpct5yyuuK?8phifVxn6M9+SAFhk=4y-7jdN^3!t8tj}u=)ZW385A-8y};|4BC+>-zt|(9TX~p;(FJabAnKV{_+74=DRzyA6BVOannpzHR7;H7BEmC*&u#&VuWRTGhNn$NTlhQ{vOJBP~k?I^WCzAxu3=!O6f9RoTqXaqjt8(OI5eI*Yqh67J53q7*n6&QA@K+8`feb%7V1@?<QKb)eVUH%04Ked2{^Fa}`$F;G^Rsd9GRKz)9AOnc*Y5*zgB~%*cfKP|?^v)iolGqvg0_BonfKN?|H$PPM^%<6Zo1xnH%k$8ujS4mnXM)hVYwOtxiX`d5n3)Q;@rh5HvTBo2M0gVz~PLxZsm7V9I9_TL`9RXsshATf-Eb+Cuq9b)3Nzu+5`&rMK@<xQ6PLVKir!|kjFWKk^P`gDG;tHW-o7vjx|!Ck-m$^Zj*hmh5Qzbd&-;pnSaBAn57R)RnQ4wGJq|DT43ECM4rD)_1^fp-Pb{B7Zz#D)D1b1oW`T6=H(Ffp)yDl(w!@YSMUvLYyeWUFu|-sy9?mx3UrD(fFcE}ek!WOAigpWqO!N7?X_0@ju?EZg{R2!Uj@@;pbS#2A+R9D!5CU>NxjO{(XQ`7Q3gbCTN}Ap)w-B#eZqq65Cz&G|H&Q2e7QPOJ?BnbHJEzorg0+65^{N->1@3?{yZ6-E_z5kh{Kuqd&rOzplY#ZNb}l2x8v{|guvk`tS`6ujM62HGOA4i`&9kxok^q-qB=rkE%oY?Rpoz3B*B#hF&*7DaFT%YA?QqTSh+uw#p6x@e&3pTU>hyFB!}-E^s#ZY;F<FF!98c10BZF1OifVV<HqM|cLKR|>)kkVUzA=K}^}rDsE$#ux^H8vDA$%o=Y6jT6O9*z4syLflfiQP!pKgg-_-WeRz3s*?#d4Emo7+HWjOTv^)5!gzf&$Zb8c1^4|MrH<h-9E+&ALj!b)Q&v|d;Z)t;UQmxRfy)gLFc+lIfZii*OxUsZ1V#2>8d)ZvqMl>)JheOLICZ+UdG~Ux23?)GPXNg!>3;HV&iqT3bY2J-f7dXd>wiOd-_fTxHs>MM^Qkc2il>MDEyW;4)ua$Klndf~nUA(c)u~A$GY~{1ZeqfWqgc~W8>duLl;!%dt4WjFP{?nKxs6c-=<1ISVZ>fE>M944`dy*of+W|@qqhub8b%&u817z!y_ZAsbl*ud+f<Y`BXD%{5mekDPS!pO8zLTgQ;qPP8rc|b!Kjz7GV`Qpqe_9Gs5_~O9i03U5+bKYajs<iHwf~zI>cFyS>`ii%x<zhL3NGK<-2?zszfk}DcYJ41zAHgtO;cV(#_c<C<>jCW;gS)xDVo_F<neq7fCQjvza*%zf75U3~|jBw=;!>Q$2Uv<mF@p!nF~+tl<J|!{Jj66~arbhNFu8;;#ni>cUPM6?Uqt40TK#0f@Tou#)`_kF+?+CM$t9oK|c}ZfFxRGA-1OJ7J$0tF0=iTk!#OIZ&45sQWs))?pzd|2AvC3Hi+mE)2e&=Fy;O>l-6(s8_$)RUIXS5ad$9LNr|os<`fu1z14>!)+)Kvj6I7DEx=rLy+S#pAmrxZR2A}FswqbhFIILK@GIoS|S44ha>!&k`65x=z#D7(JG9jTpaU@Q^t(1Efze|1j4A{Bhrm8+**~R#QB-Ztg-Hun(ZA_6)O)~t$??gWgi^5hQAwKuW$!Z)bK=nTFIix_59*xdGRsGHLVL)BGqKRMEw<(_7NUjAvb^H%VzjQt+CUh^h`LlrtbyoPet_Fmb`{FIjzd2&!VAyPURz~B{%R@4E@Q*Mz;ddNxEqHp&7(>6#C0UyvaF5uSXz^GHs^k^Gi|sOje2pFu~mG2{6K=KZZKaq6X9i@Z$f@WM{gtBY1)N1DBCt4k-a(8QYH0@t6njwzOqSBhPNuD^0)gM#f1hnsd`R1uP0PR=(wBc+E}L+kH>6=H*d3x^V@VO<%`kgRGya7b~#XiTyPSVzbbr-Ok*l3XE%LM}XvGEt9Pk`yiAp*Ud~mhH|tp#=1LA2sC!VECY|UZ$oOP9_42Hf{~BS;Bf>s$+EOJup3)00;>^K0$qJ02w_mADtInbW(+Ihg;XtCR0H7fGsFu8zq&L*nk2v$IqO7Nx3k)@$~1GcLMYH!B94f{KsRy80hAgosnE9#6RMGBkb;jFWh+GTB_B!0B&RSq>1`uYmxi}bzVK<Ew{n-OqgZ{JqWnEt5TC;D!btru17x`%FFi_HJ9xim<R%$8RE`eJ;YS$&0UTG_HeIdMu2E`a&%Ovy1|sMZ*!6c$RS{QS62bOdbYIK?@kj9!D8Wl0LJta*i0zHBCRLIN1_wv<PZ{DHc!T;68Y-?JhW-iHk<YG3JnxTD02TC9D5?G1h=%}DG5y2asb(D^K~=rGxb9mCe1M;42@ihiC>4ITQ9!zmN>GALd2D{l9#nD$?bB7i-_l_HgA@CW;R_%BlkUw)I|U_*1d0C;e|T^VfB&Sb_Q1@4(1TtswO!@{eMg`sBHiAbQ0Qv$6#Em=b`y#P%!R=R&xe4zLo8h*Jo!;cNAf2r-1>PvKUPK72W5Vc9{lOR!r!5SLyZ<$?=&f!*)#<Ipl|FV)~Z+cJV;!}gZ(r8cTR;#YPRICPaMAj^MfJ!xiB_y<nhT~xcLeC7~OMP{YnLV8Hdl9C7JM(Lf|=RnNRiZmLSI>bR^O|`;<~?d(X{7(j)963M7}iRPpVuE>$cLl!=I86danA-OdM)*M!Lpv=ak)h1uqcpx%uPp-acp%UVbf^w_QwoJd+zP%oMI(ur7ss8*cNl#$ture{%!&5WcX|LO&%b%Ob!Bs@QQJqltB=ZZ&HnEBLl|7of#`T^?hcVdzCH`m-A;iC%2M2%z4I9cwLP;Tw*%FRa<{2!&tf^)D9nwsY+>S}rpadzXxJoTL#!*yljcd`>FUq!6np$)vyXep9@v0bWu!(%6nA$i9s<Mkmdeppkt$Iuw{P{KYEQs2%)?voQDn4I*GE$<Q$qEc_@pn1pO#zyi8C57xXU`?4dpxdYqOe_R08=_>gKwOeqQ4)Vjs#J)1o5jT*rylaCOR<XXU~De+ed~k%H=B>Ujn_z;h4p$p?Hu1w?AoU(sJQd~@~%kmYN$#`pOmbPPjlpYgK=1c1MqVZyXcew7bt-QU4XVyf66@s$PWI95oknw>U7-~xIug-l-oGr|3dbu`r6FEAB~$O$Hf1+g~Z4dpBJSrX}0TX+t+b)0u&LQW7Qi*;U?A{Qn=o)h$!z1{*ma{kEnUqNFO;y`Ka-N$Ka)|?_+>n(0o<0p{0G|g<n~If%FVu5am^l=%>CsVzuCVdPI74ZiaDGXOTXq2QaYx29jb$`i8iOIpi{=voCyfVQfc{@)$_lnUccaw`++Y_j-RJi{~0V-TA(zv2Z`nLXxkU-p7MN#OQ~ZOkrg|e-J%OewriQ4AGXnn}@qsTk9aYN|-OgrgzR#&!R?}oYU63m(vv%ROzlm`>Woh+AES~G4E6<6R@hF5tFT(uTq`nT#!!7urXFgDA_LJxQ)&?5KnB>V|)4-ozT0eRC6e<D4~pz5k*OB5{-h8vk$XiYTP>*Z3Jj{TBFwI<C2dI?Xt*wBYab}owGD9$^YDN+=_gQHv&v9o}L(nA2a6qe!1)tBb8MiZa0DE>#&2H>jeZ*7%2`kM1>JA8Do6->-x{eLyPTMbvYbDEWj=#EFMs_N@f1piDRx(@HqRoNF-v~(vQ+X4BWIwE0R>PECs%i)G$Jq`S$X=dIPm?bwlt52#qy*QRr4ijaqD6j|z#D3OQayVQJQ|7j!-V8AW{^yqExSP?)aoRCg1{#mHR;-9OkpkZhpj547z<p>f|g*5dihPAkZZ4TB$VnH_)p&xrMhBXrMD=Rm~cp^kQM6LPuk?p|;XF8%X*BdmluCVuidUg^U$1=YAb|M7>|{u}}5!rNxuTO9!=?Ttd+<gPJY%lr)iR&u#aOI|VTs^VWYbgM{e0HdRXlrKfzB8gS7t7U1#g#e+HyLH?h*IuI9-;&|8r6a;a!^=bl)j^&3^~gvm=s?{($c683N{I0lF&f-(p2~6uy#%BR%a3|gGun~c|J%)-?;8VDzprq=5C%T5)I4ak$w5;MD^B&WA>)c51&A79Eg)Be-G9}72iY2H^j?wF!afbAFnT39$n~M<Zrmt1i4Q=yWKG*jjMm}k_#?jxE;l0jQun5f{63`24lcKjj|Wk^wiV6g@XZg?obU<MX`W9stz_bRh@3I!kfQiXKvG}F2>W6pi+nd~PlVV2E1$3zp5qZ^DZm^`{qsH+69-OHNLotO0uYecL-Ku3cX2zzSn|ZoXK;-20+f4sxxx0oV{EgfKQmV$?ek769?LHS-CyG{%c*&*$5rLmC>L#5E)ZsQ|HOAum7{wdSMt`*G2!{n1T;V!FbuqgChKalyz^PgFmJY+O7?~t_2V)T(d}Ise5Na!Reysbxto_{=e&Z;7h6S0&qdB>t7ZA=^R|qSV#SjqwsaySW0c9OqC&>gvhazq{Zsxb_ZzP2YBWdks}r@WBW!oGWl%nu<WMD}0L;-GtJG%UN<=54xn>ty(_xFwyK|(ANGtH5wLFm{z@Tr9mjJP~v1Bstq_?QmQ1~>Cb^ON9+vf}ks58-it3=|7=tX2om}Z7+W*>Efh3V`U5BM<o5^7)KFJJv5Lu+P=jwZa4ho?0nZ@fn!n1eolC5k33jbfSun|D^$<hB}wh02=FDUtr?ZB`Iml~;HDMu_~&C%6GmphPIEn-YJhNOV>4y_0Tn2sd*5mrC+MboMXV)sr9WDBSIJ3ylWh*2_ESH4oD`@UMC3yH8=#S10w~flz|v9zX;YQ4>Pbg{_Ue9dZ8<fcC3grMPa7Cwi4pKFb6ZVb+w(x?}`61o2`x-szp(VF_rhD`_>NfGMPQ6mu-~m;6HgE3SW~^v~;4Tz@~#9L$P6xAwy_NEkPg{?x9#nX1Bp9-+LpU|Xmxwd*%Ntl+YHmc<KGD0tM4*?WJ@l7$`J7bNkZ9Wzu$SpI*a266blN0*L?<50c?aDXW_Ze590YwnBH$BACz-kt!;!tw>^P>PNw;=!6h6{{#h?br70W9#T;wjE)Ulmtiln;o!RKYl}{W3HH6ofI+yYI|hV=uG*g8)9nIFhr1APQwHW{Dr{3rM}o1-(kiCiylC0D+hZ>O{HjV&`Szv=rFreW44#vZ4G>^%AJQ<-E3#x;oOFZ8?=c1K~4qEa0s=-xI@u{Ga5ZtnV378Rhmcu_R9uZSQu?LQHVD|9Ns{aP}a%EkHM4Qm^ku#JD_4~f8AVe1U|j}XG+q#vcIAieG5;h@mOsPt$8y^z=!3?RusqW-1t$qLGrCMGO-B!1}V|MwffzEFb^x_Wsjc8>s)d)gIWb1E|mD|A`{Yx<9&=Q8p-;3{OR0_x$mpF8W9-t9P9&RDt{76e|Vu2rQ%`9jkj}4!kl#$6$@ZzzeNK+dQGkEl!#uUCnXq=&ux(2d?t7oU?%p-qJH2GAhZB?jnPG}SSPJj2doM<wu_DQgoz#xIiJ!Lq%b)}k=2CWQydrfJs*Q49-u*jFCh6eShuoe&(xR3zqnK1_42N9MmEma^>Y!(q$*`+%`a^LQOOj#+wsZS8~)f@d-SaVfboMWs6ISNRhHXAM2duA+&7)}rK(FL&_1AN!d-Ce!dtWmfYnYsw~TqP!TJLD0e4&b2|ffM7$5VbWGhRH2wCvlDBfgbwaGozG+YEbJ5v6X?oLgy2M1P#HPqno@%Z)?_5}6V#tTP0$jl(uu!7q(xc~Q<k#9_^9^Y{&$R<UHc@+hR+(0)_5f#4{`LwIs->jC|Xj}RfABahave`}z5e7=Ml0bQGg$h)8hK<H;oP^Q>1KJN8q<6-(>Y^O(0&sFlQ+c&d6|<24HEhszm{=eEQLy@vs8Uj`#h_P~bx1m^R%-L^X$UQ&W;i;j-QMX);jmp2D#B#?E^E<z?aB-U_fp*r<c9b&;|-|;W==T|D`Fs^PdM1^-ndm2m%l@{B<>3ilq+|lMFq4vUKnx|We;;iTcM3G7rH;GjEp}?d1KKiKZT8?s330yQuzd4w)4o6P*Pl^NI!doVA~$eoPzBo?L%gGzOd5PG37+ori7LA$*5YAgu@Pg{vayh!7}ZO8#c~)kj+F4nP0dz91WPuFt4>ZxU#P7>hi#W7?!C_AUkrzHa#haaM9q};eiq0z;bu2XfXR6l)<F@Ge{mqo}aEJ9ZshbS|XYq<c`0up+yskws7W1Xiz{<SIf)qJ;<{YH2?v&D>BE>GRDcX;Dm%7R$rQXHH<Z^;M5N7=9lg7&RQbFXL#XZh4<;5dks*s!#(NJ|1b2-X!*hsb9dX!Ya5X<Wd`}a>n~y$+*$7jq9t+?TisI;v;2El)Hx3Va`^TRY1X19^4Lj<M#X8Pnv@{`;J3pLMn<@w>-`(8`)q-Jk45`aq(D8BzLpl`%L;~Y#Ka#nD0<__!;BJcGjwbjS4`;-YMS+BRHs}PTrT2nqvPFVN=K*L)5t55k5J1a5R!9Y<K$gIURnVQ?fvWMyt0P!zFLP^U+7$w=xOkO$&m&H(v|dAO0iz5uO(k+<|EvIIjOti_qy4tQ*mfx`szmFYD3U-?ww<J)})2l62m)u8YUG20E5;>*lW0%qvGA|RIy^5)(@T`mK_TM7gEJM(~bt};2X4sK&zk`y#1)2N+aIvA|+Fsy{*Gc5No-1`*tIQ!*xDRUQ={3Sa&8<Ho$YzbKDE?rkgX?uL(TX6*!{?ew5fN7Z7)nn`T%dImV|yB_|bX0unTW%9&?N9iv@!4MR)L`yT4C#H*v@fEJ!MTEFw{h_)N!lACyJL4HyBJY6p0*2^e^G7hM(7dJ-L&fUjXYN<w<a{cbGr!ACTyA@;dKvW(67^jG;1#D$28}GxB6K4ipgJLYxeCDVZ*zj|f3n+G+!08VQ0$3iK#$!*|zgqO}x~KSgR8+}nZ4(Gu=J>SfX`k;xOduT1F}l6CEtqYlqb-4t*4^J)t`*D6DUS8B31{g&uE`t$prQ5<5D8?Bml%cU`X#qIQmIJY=u3lC^nP(^M9K=@MEd)07~(uei!}?gqcODvwV?JN&x;X@5h8oOp6*#mB5PLzf~f!spn=nQL0g+lS*0`hA!Jy}0s0@tBy%!JO6}McY{^x?p+ke#D2+i&e}lD`4dmL9TP7hwiUn9jb4FXnqkUT)Lhu?%ZYZFqw+3fbVr@>&<Tfz(`=O<9bq5Dt1$tORs8Oz^!|9(X^q*RXBh*taM5R#>q%xn1s3rZO&gdzT&xlzyJWvMz>sUxNkAXON`PI(ra|nuO^srLBV;D*H>PI;VM7Y^mQh+BikqJ2Dqy;fm)?kn>Sf^@7!$g{8Cc_Re=RN-JdE+<pxPsikl;*O3YT>QqUcZ!U5!3>awQw+7yCn<#_fS4PtP2LTy#|=(e$eZ2KU_0Nt!%g0bOgz*^I<jS5)bT@;^nhBr_m_MOj+`75*ZS+1vh{4%~hiScS5oyVoWd|ohX9erqVHdfflnf$aLxz^G*rPNgK+CJ#5Wfl=cKFBzX5aX+R)`jU<J1rr<oq3jziHU)6;=YnZOKZGFoGDk6}&tYf+rCy-#K7(g{9K(TvZz%XxNRXxnJ__YnXs@`0B*`ImOGj%Lw%Z9z63fzFlGzYk_hQm5+++Yh#?sp+-2_@yovdn>OugBmD8$_{}3Ej%jYGSir$Znzgf;Z7r(9@}6H3<1)Y+(Q2;fEqK+lT+mP8(ad-?=*`|JD_9NGeq68i8C#twkV~&UQvOl0>APW;hZcs0n7{u{wDd2eAPQ$9;l-nXCyb(+!z;y1te$Y9*PS5HCyYOyOe;+WUa1T`4SAwEp6sSFnRkBW9D)!ZnyFATx$^1mGH1+*@bJn5ZsTf1oE2BsIsvNvq{+`9ol64YB+GpVaCp+a&Ut7jG4=aQB4CX&~J-%A}E8+S=Lfuu2ZuTA!&8E9sg8<c=*(ZZs0TcTk&qAhW|CkHh5)a<rsQKXABb^6xqPulx#bkrqWpz%CiO_{g371S&zX7Y|cjE)`kh_4f>|Is6>08J3o#4_K`Q0p;ts`ZfMek&YD`dG_BG_1;Y^LhFX$u`Gk@z8}+2f$p`P_d~4S%<kyM6UI1vsV7vMx$?hOCO5?>80K@<t<5`g70s$gr;&#Y`=7r1#H5qiH982`O4>Fz!$!7|jKocn5#@IdCXX!#Fo2%M>2k{jFuL2hTE*9D+8=uYZQ-8M#@6G9_-=csxRFb!<Lb4$StWYnEM1Y6EeS!|XhAKw93>|UU}5HrD0boKJ?4SPcDj(}YI8gr(wy~%J{mvduOY)W*2nuuhxlQ;29&cE!&uljk~0GN5CEZ@w9urUDGq`9GvCgX14_z4-$FxUY(NPFuwPiZKvO4LV#hc;3r@J3HFGn@aYWUP!Pbl8o@3paO)UetS}n=pqHaz+r@%CM;=}+11Q*narUQhns2iXKQ*NFTH2FgBLEAbC=h3e8TCf;mD@#SPqrS)k>r`S0UtC@tw&MLcSw8)HGnsMD;JhA}%r<$_R&oOH1tNOjASu%{d{!jD9@BSEJxMGI>fK2wNXBWS#Dj^R(<=d#UO2hN2ObEhr}@?M)3d@<AJu9HaUo|ph@`fV%iaBoej>=cS6~z{lqh#TLSZx$ZV=FcdJsPO23pvx>b@mkrpaabWOuTIChasJ`<|{@$9pJ3W@<;POR5@NI%`2D@Qzht2fAw#Yd^pt>eo)$r;Jyai)VsmZB!iX9$CY;#@$8Mb9<^1!d+YBz;O1)w(%;)nc&4gkhg-W@$I_qxgP~O5Pe5Hw4ve7r32(IIxTrSW5yyMF+-+*b$gE)dO-@J_?gyb18YAP+~Zz~p`!8_v1gG!-Hz_`q&kyT!(ROJN?GapvRfh+7$pMwlU$JbHEN?VkT1gtyYzHe2MJ&*2CdRi6nfl8^GRV?mn0Av+r(VTPhf)J$RbldKxCTkTu!OG4D4m0lbhF!=CT%NMZF1?u*PWpgWJ?o{n}twSX$;85MyTH7McoQeJbgjnx^`b3dm5-Zy+uE-@EIz+{ZTyVnc&J`1fCoK*y!Sq>DdgE+=))_8Q3}iPeUW&)ZGd`w<Yzy<PdAI=uHTZgb<HCv~!IRmRlslw^OhseRhR$4qHd)joUEe@Gnpg$9?gi|Gp&*7%{bAooe4<Ob<3v<XG;n9HC%&g``9W&nmS9lb8HVY2X`*4iCLk66d_90L3%oY}EFBbx<Ubg|5i4F}$qZ@tqz@$J*DsO>n^%W9o3YAi~Fn8y4?X1lNWaB;72Y?zA;Uunj4OJ)YPW3jhYdn${V4P7l?yKhEWdB!zVROfhH+_TH7bJVa-%L8;eg`M5B?o49ra1%0Z4x(9WW-N1?Rx*V9f`j-WgQ**ZCWRTmkAyJkX2`<y4GB9aU2JtoGo(qf*|ya+)QKqDVe@8xvUJtq({_<lUtrQWxtV5i;A4eVGS5>nDNDTw5u$PtHHjIVHX6nuDu(>KWtq;7w+Y0kDp11bH8^&aJdh9&HZ(zcUzcvR48Crdp(bEDCvk2A3Z5x&A2e!+rcSW=Q%sgnbYBd)l?uzCjh2rfb^^AVwWqqo*Jh<)zkkeWddFPPlK>Z*P`i>CHio%YVb7B-D=uHV=NI{t)<;17tf4{EnEw21#RIjqEagTR3NfvHYx?$LkkI~%Z#i;R-9QOyeH=!m`3<hlgmr=TT%!cHt2R5>70PJE)|mt?0SJDVY&>|-TcKmj)b-2D!qD7zA%#Cr917thWdvtXW_|>XSz@R)w%%@zLdS=6Y#gE%zFDcaD`&~ZE(;`)Ld_v#ZDqez*aS!yh8(iqW^IPp#PV`v(%C^oi&shI`*;geuOeB%d!#I~EpJJiCm-flUtKd;+?C!2#88Gga9L%dD4aK#qs-i0B34lyenj80<bl})ylB$(2A73zjRPa5S8chZh+ok~Si%rdPq68z^ToSuFR#$GXbv5IdE96c{dt$gD_N+@k?l~sAl#Ae?QYh}qB~8)Bzk2S<?QD0kaaqvciB}n1Mk;N0K$ULtbz5;@aubfN~F0dma*yd%=3+rw8@kyS^DJGK4iOl%Zdw-XHD%s+XQXs2^3&Ct&PYzD_ZcD02gU2x+cq@JS;Xn<vUUf)4VZYYI3E%8pMkcDDy%#1l?{8+4hDs&V@iaUs9{l#@66uh2w1@=&8Y@(V<5=%E<1R4E4aba%}Kr+T6Qq1V!7Jby~|Pk|)?OT5<?>(LIa@&sRRr3J_eh?@sO!0VzR<9cZM~Zcw*w=aPsAt-Z$;eSLzHcr8|X`}U~ADW#~J^`t(eL;4ae;5By|LFg7AOhwATl;pm`=$j=o70wZd7B>w(3WPz2<Y5Amy6v-{qYP+KN{`x}@pSS_1|?(+jZVag7v}xLnNC3!-_@J`bawev+CpBCnVU6MwA$rOa923wwmqn-C{=#}L+~h4%yzY*m|yaMJYS?Phzo!<iXfLkH~7bmyURdw+Sl#h(LfJ13DG4|DWD(6v?DpEeYy!}q22|#TqlaC8y3IMlpU`?Q8IOAPF|O#$qm@^HZ#<Pq5A*rb`R=Rx}{&dzQ6oBc;^ziEzYQm-++~CuslB5GYB^eK*()vw{B0?AJD{P0)3q<MlnW@-AQo>OPiD^l9hg;G_X8QH5*{vPNZp9+o2BHEujUBDdeeIfDC}FccL{m01~4aD2GR>O+oAE1b88nNDC>XKk1n{O?P^{Yv~OU4<vIP0G?2sKo~gll$)!O8hXU<j=kK4VLB%kp^_=M!!u4HcAbY^YM+<c_U%Itc~!T(JTcqW6xt}h)7d7q!3--^nvOG^77qpI8)Tt(6pEb;H|Ja0HQo&R3sTO)d0=nFy7#$fymX4uE#gHpaJk%a3Y#sAQ>=41TAr7Z^bcWQw-(T*Vz5Z!43t!R<;T4NW(l2_`v7d(c}V5Z`R!_tC0(HfLJLmH4_P30ACLk#e|lcX(jOmk3uWzD?&vvREJdGTuE=@_k?}X?G>v2@SLf?WpqcT2Z|9~2!*bA7ObnwhYenCl`-4bay3Y#TBrL4_oc@%A87Cx65^yc-Uhw^}betUL7HMdlh-~u~yU8U*rGN=0{%ni-b#-j8CpTl%UCoGoyfP*U$8bd8?Cqf$$K|4Vid3y#6P~n7YJiY#t41ighCo33SQy`|0&tP`O9*~&L?>7M<}#s~;AWSyji_*<kZC3s(mK3u1Umj?w%SpvC`=@!#+2-$vadKNRnCFcL;9D6JZKa4btleC0d-{TNe=*O7DBUyWG*F|5^4DSoPW~XF}=k|hZVc@@kn5-?5v55mLzC4$6c6*GA?oiQ;_aG%{pl6tTxeNmBiIgx#@g=pYxHVXSCuP1VpR4RE;0^Xp>{M%W*ud?%}r$*c_va9(T8$H8|u+aIw(lLI+6zNu!)Qcpj>KNpY$EPIkGyty4zXyWFDKQ&HOYst|6V!f>GVm&=1K@C8>ArW77+G0G9N%!b|@*C85qYq3dF3Tq{8Skx>&{#%SouU9sOT)aBUK1CKQ$%%!v!ZuY+8=32)Un)f|qYUU|(cjI$**GnR?RYPs`b)D65h(mE4JoMebxB1(&^I5rz;*H6GMG0NrCeT(8Noz{q%bpV#ZOYOK=yZosPVy@0QpiQEvSkl^9%^tB666F?B|lSVK<IB`daEDHLf}cb@n1p>WafYArGHg9t21cM>o`zkxBp@4+O(KX1caLN|MD&wo7`W8wzSia(zJeN-esWs3m9C(qHrh``ugcPyZLPLElV=#{Fze0Q6|)zFq|@`yY`;VDXl`uiVnqQ$b(<1|*it{S^8}8s$ifeonch(DrSm#`S)<E4#=0n6uyrons!SXD2Os@Gp|S?ARUGPd)yYXyWC61rUCT77i*!ke^KlK`<>P^c}PP@3@v?{rBfcJ$;D5|GpeP(^y30U>y?Gwu&=Y5iV}C#xM@J)!~C?@hFws<1Ua6E^vualsx0r8Az#}Srip1)8#dJfkF2UFaxXRB?=Rs&+{uR=J2z~cz##G^h=yB4`!O8f=C+f9=w_t<{Bv259<IofuUaL7tjLU_~fg2qa`^kV~HY(^BIdpH3*rxU{-}w7C>+B2BgEvxRs#XzWBGP0MhN_jfx>MlbkAqEYBn$_k#Ex-f-z6eF3iwm`ABKir{U@P5WQqkpR_z@4hjB3Mc|I4CPaqftJvbT41~#`hduYI_O@FgtxxPLB2vbv<=u=wcsm{S1iv_s|%arlL@2Z6UJOmFz{m04w_?6-n*=fB)ML|JyR@#fE`T$Qz)S*3^eqk$}1gaXGQcp8*E`s5)HL+ZbAdCcB<$f?bUr}Tv<ZRX>;8VuDMM>zz`ydqTN2S=NKwwpJhC>AbMsBM$&ev9!o@;3oIBELMU{Z;8R=9&`03RGGdmGS$1?zyyYB6CsaAboBHPEQVbWf%=XJu71Ati6x~*RISyUi<1*bEOA3w>+SfTMl?B#sw~AsrIhmw?PbN&01tBH}2qZ<H@eqvj%YubHeHsck`!gnO76?QNVd#PNC>i4^GOB53?TL+<jSls7O&I*|bM8jum-O3u+)Eu@(van6n9%-1x5RNSG~dc6#memd`?P}B$_gZN-{o+a)_tz+Qx&YA^{BIb7J3{LI);>)opDPgI#K1hX6F!efV8>3XRAPtal2900)>v#ktES$b%xkcALnus@p`?MsC`oHR~z80J4yR<yNdJU0IIskddrFa;{pM|%E6z+50}gmjt3})B&Aw@p4jl-rg)HXHt1U8Ev(3VGU2r6GMiSKvs6Dm<}j-*N16XwODM08>zZ?L<sq3c;(5R2lQC{^pNa=~r?j|<^(=Xy-j(yPt3YL>*tm!P3jeu`5al^e$d^gp_DJX%%I8s_q%65z>@rXxmb3ycdPZOjCfu*omQ>%w+lJ7hwF}TL1?*w3^8cb+=qDb#pcaqVcX;A(^Ms<HQdBtgY^PLYY2p?1AxNSHU;FQfH@fxi60T!q9)wtyy(?9kSoCNYrSUt8H`TtbxzU+1OYpbgc5F*~{MBIhvlh;qiLz5W`ccHMaWto3l~r)}uK<ks{lE`&wYj@<c}&2g{ilGkEJeAyn4`0MlnB9G&2Pu&yJBiRAD29~vs>@xW?(ES1xfE|3n-8<`^6Si16tU^I52vv_MC%J{Bdi6D7}k7Z_^T@H_y(L|64?7CkrR&dk&z{#X)n!Pz(P*1ZUlsY>CRmz^0_z9i8(y=jIo+Jp8xei6x2KrSPcLA@Tep0#+JMqu<AEoVrsd`ufQA$6}jYKAo{zPC5`#8X_}ygh7;@Tnv%K3JGS%HY&_+5Z&jvskf@&!f-jCAisPo$$EWTE7t-a7|K#1Do-pf&uM!OJhHO;S)10n?XYv}pj-HJX|8w&FvUP1{Kxn3T`qcWO4mb%&H<>qk-q=isz5;^^@#lIxTrQ+V|84!I?Q!hpB^_LklB34BD;5uhIusi&62FeP8%wx2mZphzhpr7bWQ!SX|-zOwgt{~ZL^;<O%uXuIW;CH0HUG0!JIdDP3FpW<&zx<ldkys)Ci_@l(S>JgOXywa8_p371fz>Re?vvLZKPAe{n!w1s8SoqQ>+sC~K^IOieiPAg9NQ+dIc<#6QV3r1yzoad3sZFrOi@e!;^O5}d5s5WR^=8ut7ZSu(dilA}D&uH|6G<i6CEPJ={PNRrUetw1=50Kb9B_BSu(A+0H{{b*2S$J%5LeTZD)SRdt5FU87Uih))F-*nPo5uA~Om|kGU*+7lS_darT|AF~!a!9{XN7Q-)bTK=Izh0y(qS>_q{y9?1CrQ6u9cd3+fpTbBeiq8t+vg0p0vw<<gsW)f8Z{tk8GG@Ee*t{@Hi0^7+J1-~O>MVHZ+N^+c`%6WCNpd$zPIH7k7yd^poy^vkWh^BmV>LW^G*S(xn=#gwd01W3-3XanS#((6Erhcicr+7sG}rTp28AUWAYlPs<VKOMKV#Sjp0b#u>~iFDul(Eh4bxLcjvXw2tp<Zyjn6$S%s>@RaX%_@~DM5ID1F4<-jLxGhdd?tNft{wDZAj0)YOBq7pT(HU64zS>Ebe^oezLc2<61$#z(rWkP&6bV1iPK0;_`&{F|?(UTkgEFNc!{(EVq@_QSJ9BSq96-&#8EBzg@{|ev#z}3V<ERuQxgjrvncSy|8;evT#ZKngbcH-?Zq%U`&#Tdu`%MbK2t0@CVDG8%Qh0^LC-eS-~5RE4GG?@KC!of*DkcIYD06MN?<j>u)zV$3BaB6!;`@|=WK1mN+&%ATFbgyn~dTo*u1F{qA#Kop_+Rx}IHD<}-Hw7sVvpci;JTWe|Lo#E$j(GTY2BCzQHeqnLRg_B(SAK*}utC8<j=n!GtZ6NH&~RPG=%lAwR$a#WRntp`Hc+aYF9ZOYB6?Vyq1OBMTp$1d>uwwhxssHaGgIJqw~%4}OnTtpm%f%y)Y+&v$V0AVz;y6F06-=uW7sC=ifRlzD!jTJLK+<)JA&psA-cHt2DPCXKBBy;;F?IEE?`<_uuNIPx1_SzS|b?RigjiI$QBqo@Sq6yl}V!=@~$nAQ~?&up<2W44Ey4s4ICU*w;$XJ3qx(d(#7=J$`f3tPY~`(7Tnc2V}O7Y;Nzyf;t=(HP*rd`oKUqgA;7W<cPfjDr`2p(aDUyoo-s`B%fHy*SO~i4>DEn=8#U)`T^PX<4))ry6pb69RFS9B_2_`UV~9G1Qn3e47U!Pywp*a*m0ulStQB^z<~>dtzI5VoPmxnTYj}vyD-^1D8Y_lmhI<&H{==!o(9Z4*cH6`8htKgG9n3S<Y+=izb4bys|LTI}P8qUd=uGr2FyYe^qH^9Cd1Sj>yfFvBV4_#vab-VZTU7EdJ=ga5Z|H^l-{}XbrrLzl72aJ#&Y#z92^nZFk~05+>?8h4C@+5t9M@^TjF_!wYMJ9_HKR`@x@+UKssxJMqQg3*WgB${hQ?*R`3=RRWt}r}3eOZdm!S`qnURG7#NzVmhW5mx9Z1p~CYjYtA@<pq3drSNE?c_sRj;QpSw|!gmNfEj(bgp1=&C6BcogtRGthR1YaI-6Dvx6~lMVgHl(^j|E($X?WaCf0Z=}6nIpaNP%Ot34P4p1v%zJ&P4-8pL6qkFW$ne^-@e%Oc%N`gy!6^2AWFh^NW!mO@9_ET!vF);Ewyi}Nt!9pmav5WX4;l)8Oww3h)uj#{&f{Rr?SIN2m=^EJkI+hgt=QSHBv-`-O(y$+X=Sg1c5fdSEU|eua5>i0Pj8>mk&A5)WZcly7%1&fWP8qfNv`tmN$HT*qi}Ziv!5wfp(OUUZ@FlCLqlH8%{VS}#Jn}Y4p~bvMz9oV<TuQ`V^S=~I}6N9P!sI=d#099IH2WcKUeAYWX}!A>;f(Fqw?+2V3-PA@;wt!WhP_#0rY$@eE~qu8~j9nZyXqtYkdh@`$X3ZJ$m08+HFd61RW+*z4l7ToE!Ihk=tb!u~040zPwOXjP6?Tuo`_4AWB?HGmhEz8kqX(g~4FW%2=0f#aTubRl2S!eF&-Eez7`=f`k!(rZ>;x*((b^#G*q}l%}Z~yf&SL_{xb{C!R`uJA?~@scF;&Ed+zC%&dfr<BlXGi<{qyoT(mMH~QvDiyq})XaTLC>a8oeb#?{W*CKpBy1F@Z&=XR{*Ow>2K<+C3*G{Y6(Hn3M=vjDpa_tYi0Pi*Q&!Yowsg&&d?qEp?^;ZyxXRZ9=MF|*uzpdf7Q4`iTP!$rO@*Wpd^a{?F444>9eh%@Pfib^1oh;Lg!*Ez&PT}-a?GT(=OpHEORmO!2)!#k7j4$3I!dCcJ5X*M(?MC!Hx^l9*ce$C1#w?#QdOtzq-6+DIxK(D<`do%}C};4$B5gyJz#EtR7CdkB11`=NI_gM%nbHb>QO3aer;btV>rRS}KeT}Ag26DAJ-+s<p%G6<iO%K0GfNido8^HHjB#%hMA``}beIhpsBOWhZtC~G&sL@_Utu83E0W^-gK7toMA&KBj>DJEL6A!O8recRZuaKI2MrvvY{F^_l681?YW~CKU1lx>#sh3jM`Y!E4~0+n@WzfbCI^LafWz=mLk%W}{OqM5sPbUBkUiGf8)P;BH@yXc9jtno7Nee@m%qM*QS1;1NGYWcYlCvMcu<5_2t}VAL}-<7<8A2zYdQl`NiVjzCP(2@lBG{F*=Dtp>W|#+%%{Owyv2~?Hu2?*DHc5GC>sbgnYDSIsW8ziBT5M$YZjlBg@D<nXR11t-X<x4Q0Z|hreF;5_3FpZc~lesF%dN&^WmT-7OAq$eJTXss$d)N#SCwvG8q|x#a>}%iij=d54tVVy8KZ4<D(hpB%Jw*`9OI>fx$mENe|Z|_9U6H#^R12MBqy*QXND6PFhdZ=+%<5)Z0c5=RyexEt#y1nKpSRMHiM41*?H{r0`ws1a?6M`ZJ3a(zm&G$;L$-78HO;F{Ty?he1Kmp(Px)p8Wbjqp5gPG+>Wrf_UOWo!>R?7mwn}5-?yYyJObJ<aYeuE+_?voyQ@w=>#wRS{E0HKOLVhB2}$Y1KdEW3s2wQE{qx1iaclXCgQwHv$%`#rBGAhxeZTi6bZa?)n)FjdgeHgtv?&AGzmJR3zh?<0j!T4;mv?%2oxAw+>P656&K+n5wPF_%}mLMi8mv8Tb-j`CNc}}pwMDZuXNj2IbLRPBVLW^vlul6n@!IoB#ftA(CvHf^Ulv0W9R2#5~tjCX$6#6x>ni?rLxHv?8d#EqNYGFwlKUUh@|Ad@=h@v!Pn;8<4}r80LhK)Ee7yIFi~o#H-XTc^8wd{At0bPIkohGEI{Lgn3J)>z>{#Rf=W1dX7ycXIzoJ`M2>00zsh97e>3+8EyDSw>O9o~DE0aI0RGmb=pOTh8M?`ubcTW%ZL+LOPX_fq<dWt1s{i7$vSHvK=8iFKn9<ruX?mz8CDf(x?SG8g%XuE%8njqr6cY!8$eMblSi-6jYiapr9#h|Y7iuyav2i-2OyE?FkDqJSY<gwVHZ@>(N>`slJSEetDeJIe!SbK$g9^_vDP1_3-kG`i=KJRIw~bvdB!5sOK|px{<zH6((*PeJM(N#}5dun|@1;}b0(v6?RQo-5PY0hA0-!JB(hZf_fJ(Rn$UU4jA|-Zeqz#Txj0*@Gva3F~kCJPT1(4ShQcP$CCwqtiFPAq)bur@W9eRvF0iGt*UZ07eh!}l8Gnt}GL*|18YQDe!8Xxl&)rer)ik!K7wz1`7-1YOr{Op}+?mu<0T7EUS8~DaT{=*?c4y%S2-gD8KbKx@^q9UV@c^}@XrY}@4VtwohsRb>1O<b1t57Tmq*sp%cdrtV=n*IEwsC{_cysn2Rk+z7lG-f!Exzl6;0Pwl&4wYHc9`7z}-mdw=NB`CrwJ`q1r?hOf+pzT91K1fuGieg}72kk|dFi0jdyjnHkk7#@SGIZHce0N9wKZvg_UTpe!aO?Nt_BE&dgF7!ukKw!8|&E5`?VeHH`R{F)xkzM+lG!dBn7pyK!1l>!N$jQoiKmjlbyF+#@d7C-4zp`q(e}ySvAU!jAH;KUqXM*&Vmclbufic`FYAg=CUZgtp=DIlz8Q&Pc8XCi28>nBjfdS$i&4K=iW?U2E&{x7s2<}{boB{cx9bCZmWGI+r8n96@09J)&oR8Qh7-fJJ>;XZI;(g`s{<<tB(lQs$i~ez<Lgqo>g4ynQ9Gp7A4f@yQmy@o0}@(G!zN0PhW~YtGG(-*`3+2(nrE7kvLy*Njvr(H*P!{e<RRJUl-;-ZYCT#fdowwMsrc19zq>85B+kl*(^FZWTycoTkZ0~5;D_wGze;Wsu}EVkC%~NR659U;|tmh{%LsUFgGX)UoyPsBB<A~=>8Hm6cB1VY5J588xYDFJ<bd^%`({Bhpz#sAp1sri<I}_&QaAca)Ae^6y#wnPgo-xe+>|yC!uTpAL@}ebL1~3mmEQ8oo^Ue6_rZ+Y~qo;Cajt<WMj3um#f&*>NR2PIAk;q#--L2aDqRF6cZ0qtAqlRryimIgky)%|H&Z58*Q}T38$GEsjD{T9Ukf3Z101XbXKUSu$!2t;rw(vbEwbDwf7~q_YB|4mnSCrZb{E5S+?yaISqy6fAef5MK>v7nJ>O_0-I0cqxGQG{X9X&F~t-=siiupIkChC&7@olafQ^7-D3%kzYGC3-qS*Rcm%@4j^)$LlB&W|^pC=9wy}uIR@3&u^Xn7aI^)O-^I&OzgXNaQaZf4q1|h~9Uzs?C%qqc7YmE&F8Rfy)ErtvxD>_!Ys)#tRRadBVrOR87k3tg2MMV}1pzCYm+!?e`@`f>oK9q>b@rGLS#-P;WE(-x(w2m&V@<x=J)#gr$F8k|shURiAtdBKC9JYd}4Xxq33L{FfYkEWex!r#XAIj##gOsiOy<C~fLk><@_mK@dwjSYuuVag28@DZxzZQWI-#p+&@>SeRb>3+@T>@=-2kF<Q!p&Cg^LX6c_&#}gIzxfT1ibRK>MB=p85pD%^h%?j|L#%5aJDaS9yITJHMYhwU{n{>oL6ddWk`kT4ULSe7s}Yk=AeLiq`y%Q>4Ow^5T{p-1p??*u>lv#XJtoF(k|>ZkW&s}SJG}2=1@2U2k2I@LAq=4T7i_PFuO^H#}~>N@XU1)*#ZP|c>5MrmM0ejw%j<elT_s%#i>f^X>pQjoXwHxmE8S+3}2GAr@RJUGM_m3<7|4Fhm3n2EFfN%xqkjq>yYfbkbJj6Awnm)K>I@2%<b|7n6X`6c4oVT7hqp6=HIwU(m4SR&~dvLzx2jth6JR@*XuCUfdFguOjxVwA(@;rYF&&S;zcE+9vn&?VTN!?$31v~q>pt{&L8{}a81+yv4Ez=U9vF_$T-?Owo!;Vu{}ag?4q0A{BG+|uL)6TZ$(6<W++8De`^@~6o!pppiB2^+$<0F4#Na-vlgTZj8zaAMAcAaUhT)4Ojmk4%omMnjkDfmi0w4-z!nQ!>0(p#>Qqv51~tWM&Bot7B2VC)HOQf$Cf7eYXBgD17;4rNx3B<b3t`e8Uo*%y$M|geUBbuX%x?C>XE+OZzQcb2BRS)O#J5Lvpzh_9$S-4?Aaj*$J+BMQU0L`XNtHFls*y9)(J|M{km>5puGob?J()6mJq|tSg3<3_!xdQq{-9z!nI9b8^if{=sZwJpB9w~#A9CAqx)<06^PH==v6mkxTr7r8lh!ooEUQJ2>-4`-@;f<Ey~9m=Dd@t@HTzn1@Tfi+Y{BXt_wvm*)A)XI$#&F!(Kylfna8~kut30sGijV!eDe*z@nbALKv?c@oH2{gQI65<<5HrR5Jeq|rknc)xycENOQme&2l;3`3~EG6;aVgw!y;olg8W%q!k|@&$mC2#sh&e?S+6q1Pd$39)42Iu(%4RNhd~O12MRA$oivJx21XW~CyDaHTM4EDRD%H;#-nwNe;;e#lhe31GF0-B>Kd}(B)#^dbO<&Gz93&dGP8T0MqLhPWFk03?wRV2(j7iBguzlN9_^SsV55yAHiMEti9aOAW{lWw444miIxB&Da0tnX1Sh_{tMsB!wDWo19J3oiEQzD)(?3>#u2OC|$Ks5kHGw%D-%epl*ZFS|K4!kRp`?5p!8DJQduXwSVBkygLQkH}2nJ{xX>t#kn_Lw&d)(i4*=PoD4gQ5-Fal~&j{RDkTqZIT{2!cuaJ=2r41bn@!1BD(Gn24Lyq>a(F!aH#?@24Q6<TvBYGbmtB$}twIFFa%1lLDXI=J6!Yz*CvmK?^JNOmd_k??^Y0RT7Xe!`n1ucQ;Q_o&AmM|^yOrFh+U*ud#L6Ay*7>zG!{Xta&C{qItGjUNKx&(KL}=j8E1N1e20Pg9lG{Lx0QY<Y8G0P@^D<~jWT<U?IB-{(0;|0|zMgd*C&<~59mJvOiO4D`%=Il(x&{|mUfQ_ORLmy@n^W{-QKP#IcH>tkVp1dw%z6ITk8P|ihGXwSmeS?2lQW5v_U2v%K$*MX#-5&Ouv9|<-y!MT!7VGWvSG<xFC4<bvME?*7;sqzaqT&h!=Y9X^hbz<hk#t52)l`G!;2NzdHf|quW!Rk&Z;X><-G^Zrcnq~+A6(QoI8iEzI7P!!1N)>VRK_sdXVSK|uTK~tsj244?+9ab;r+<+nZq^;mq;1qK@(3$P)ztsKJW%wenG|jw?)fegS0urg*Ou`!YhP>$=~9F_O^J<R;J7WSS>EiB9h>02-@NcRm2IkJsa8iWocnkPaII8Jcd*3=Ryb74Si%_sGQCwi14QFckL?*;P`)={7tXt-ac!J6cl<7ODV+!cdG;)gv4#aUJ(A@nMH)l=YKuMkXJ$a<JT;MfuOw%5mGWUEvI73%k~0g<R*4YNRENzVK$$C@%VyR9MiFOM*rIZs|6HG~xGTECCamP(3));^c6l12$d&MVX}NZ>uc?$!^|FQbB?aJ}MvUy{Yb@!6$zKH$Sbl5{ZcS0D*EXknL}2!~RFD~MF7=Bxr@S!3o%yr5Ttt*8M-E%f<~9Q7xwac)BU}lNtgBzqzidu}f?b*Jy8g&53@|~gRoS`sqyHZ^hx<mRaQTI%a5|xy#(Vm(x#veX1?#;Q+iQI^1$(3#KvR*uw3Q8((rjBVCCs)Jjz+&fFo2#2>snL#Efn*|dr?^R5LKYg)`dQ%?+jGd10LQ@c@y`BcWZ3CJHCpX0eQwdUS~ZdnbW7xsZFEv6C4^(n_e?$vVh`{sO=`iF%1NITXbd(AHY1ip~Y$v6_I;%moc_U7js5v0K}e?763g5W}YuA2L>Ltu2boOI56cBa}{RWIhMadY1r;2y@4gR<{2Z4I~XeV)R_M{kPuS`WXngf-@<_Tt!I??oScX-xQ8t^XFmvd4IWp~cx$2_nIdtXx_sj?8KgubtW>SVYjLj9j|UHEYJpON&G^!u(S!Z~$;*WRrT9;&MqXbKOSIr7d}5yXh`zt)Jgz`Nx|8yEeX3eR#mWZ<E?zD|trEv5p`8cU3|vvltioxSCZPPEwpw_|X)sI<X+xz&z7>WusH2I~otqPyTU|=v%*$r!^bCn7+3+GCT@dkzvZ}>3-!#z>pEmS>p`Mqbcz&dj?6AeytAI4OpcJj3gouY25(lF0Ulpp7xi9aAQMOugV$wSQu-OBi!(qx=4$zLGlfU=CQxRz>YsvO#Q(O}RwtZ%W2$${aKb~Tc$KT52M&Wt0EX21{4TL1S=3?Fic3Ca0Z|5!Xg!$0IfUvpiQW1TS9>s`~As45sO|j$}{;m+G@fKg9VCj}3RPIJ=3(#}JMS~kF?3}g`!sHiRosOhu@LbOx;zz3*9cT~TUb1qtYWVg5hxx>zm<Wd`et~Y9<+X@;Bnt!zTLbhBsfUOqNto^2?3@qw@R%g1*Je9|ERzly{peb6INHV?h|Y(M$nAqKvl2qT@mo=7tS?Wwoq*nD($GX>SL!W%@Oj;0Dx>IbH<nPiMFF}-^<t)w*97*#t_}UBjde@%zgc9&W)NK{EEFh8v#6_nMfE~K2h5IRlix@hX@%{YASQHVT$%K3C;}NO-Sb2xq9{EEE%h5<Ws-&X643CNE*wy4T)`Gh0&rz`WD_G`u()Zsu14=6*5chK{+YKjUV8Oc20q48TUFJNCX}-9PK<U9<|w~ZU+zVyE|z=}SQqlU2c3O&&8uRxEEE{$f`>7uYIh5(8D(e!oE#A?KP<%^V;qS4elkKz`31AAAv)=a!$lv|lGHitF$Z#t<+jSWyi;O=DX><<HEQCf3_^7f-P-?O9>3YQ>1qfh?EVs3kZuUmjL5w#N4S-);~)+HK?&X0QVM+nAT+Gyc<Dw)aW2$>z>3uvUIl<;6yG|FT?DYqc$U>163Y}@9g<C#7zNDBtXmWbMbklw?3gh-vu75M=?;%Na1{*rRbOL#<}sUC|5+?o`6Gy=t{ZT3tnl-q7ZDhXEIW9B4bYqGrcq|k`zSk7!LNBW%zHBIe7RomV1B5EbLBRg!no6i_UwZ_N|NlfZo+ICnYn_iCB-T!XqgX#GO6DPD-`N3j!HtBZBb>O3olxxR03gAv1ivb&j{Ant<rS^<y1oxRZkad+U^(|ES&1q#J?q0d9osh1IwLV$EwadmiS1D+^O{DKJCJXwg!hge<w{Xm(^fuC_XO!Kp(3}$%trkEsn8>U<IJ#>8ZCC_v1}FaSgB%#{~&{LGA4nw(E|l$=kf^umcP@Yskduc$GE2y6`)WPP@GrTeAaGL6v}#*)}DDlg7@+d2Bd>a8q8S$p6-xu-pcsD>~~V+DZ@RJO~U<Ww~Gm`+quA^=HCT4WQKK{5hWvQ`22G%xG@pYyz~@uUn>gy_oF)i&L>`uXSO!zZ;091-z4p^NE4W&R-ZF5Di~)2!)G<<x_l;_nk5n;i<^hxbqa}>v*XG2j%F|RcDg`q4Q9N>5gV;%ETpxXO=2dh@X{<slUQ$7EMs9*g>nn8A1l&0Je&!THUn=jPVq}CC#*jJ>Z5v(4rywqsBkHRRyu+--xb&7Btf`W0jAtj=T=vIn`*yLl$Fv2USJ?zus*Kaj8w!*J$Ce?59dVcP$Q9V_MQ9stl>msm>;<4u)i~nU(YG{ew?38%?yxPb@Vw(fiK@)DaoW2JZ$Ui<7ZsPtpIbg|Duqm;dXqyfdqR`6~?sVvhl{w^n~Qc=n_*fx1dV>Z1X2fi6=BP03ILiN3#BV{SZH(Y;1v1RV{T<T!$NmXrN1d|JYaf1*E&ec?DfZVGe;#%yqJfPmc+mu?)(@FEMycbaFhO70*r@LJr^aN7Vz%NmJ{CSyEvVknqYO(;y<n4Uhbg7a1b7p|mSzY%u6fe#rTHHD<<8}Lf5e2lfg4rBnrG8OU|MF`Q^X;|1Ab0Wp>qWWWNs5Y-}Cbn`5!6&wx(CL)WjZv(rhD8k6UTXvha638l7H$f<v&`}*hdEG|f-K8FK4X5?qHC1PWy#WCmJ-J%<%%nB2(8&t@M5JhB+b=CfqN&iCk#-D{<!Pa%s?ca=V54Qyq()Gp+85vAw2$qHB2JpR1vF4@v7t=jU|!xeCWtn(wj~ao6G0bbXQ1aW)<B`R6XePAYx0WTGL^X9GaUjwvBCn^{v9w$`L`|u_V1|e6ejuHy_gq*kAvOu7KnT(^Rz9wlaREHDyP@2YzeI*lEe{20oBqh{u=hZ>D;C=Q<p6x9<=l%M_J)Z~VIkXGe*KZEly+%b1G~I@jrjYiNjki&%Vll+>o8WRVd2E2vm`Jsks?@Icb48d{)3s}RXo?^py~*%4gTG@p?^#D&O#o=*oiVy(?Ym)A!K{*6FPu5McMeR1DvRZuB%tb$>{UsvL?FXTV34XT+#Fo!TVN}}qDmrpt+u}>|*oJeY<*%4JL=FJheq|?#IPMa}=HlK!_&9K4t^B4|Hafp?bkq1PzTk!LGjBf-S6fLeARR)(!mPH?$JesCroof@?M@FNtK-e22g$C>Ll`2Eul~r<$UzUNS28vMMiq>D0`225g8MKYdxuUa}RIIFQ_tF^95?!mV`CxR4%&kc4{j_QPqTz`QU?P4uP3SP`RhTX)+tMKJ$NR`CZ7W0GRn?!k!im+y>Cwu{EIZ3-<#$ztta*7bPwZ3}{(+SVs=lqV*AeyFv5XDjKH%WKM~TMWYZX{@a%WFo5@SQuaCK%FA^j?RJ!;HEj1)&4(n)FJ=rWKlAIAaBI+d(2!DzNAKjzIT8agyfSPeC<>phJi8Elc+zch9)IdAy(%4v0td6XLM+%|@+2l%aqVOR|Hv;TOqeYOz)g*E8alBT$H#+Y$8<UfYt1Q5UNY&-b18i2CcaexVL843XN>AV{A5e{;JkL=~0hH2xps%l}F@&8UjT;MN_D2%9f)F8%0gE1{){@&zK3#`gx2cD}Z4be*>uo4`3Q0e>2SO%wOwX75bx0D;J$u+V&kNp9~EGIRW=0<^&_&%l7C4O=Wuc-)wwRAd1F=%3-QuY18q!-87N11*xYS}8GM5Gj~d{X%#^IQB3WW!g_iyo31qNc!yQY4jN&TUPXxb`m?579tNf%tIghdJhYDFcX%r+}tJ%YM%Nb7v7k!AZ%8Mm0wB?U0d=`QC<)=N!*{(+u#0SH<QLPWD|Ho|u8$YLJWS!+~VPh3^L9wMG@Je=6aT<3_f);wvRO+vS4SUK=kce}`Hy$#1(qY=ZQ)v@Muf$~A|bNyQWivOmw@Fexy>e8?G(n?eU8rF$@17K9V~Y_<MP`&TMLF-=DhSUUwMKaRu<oQ0s+fyN8nSU4fwDaP=>Kz6Qm;8~U`Ke-`;PueOh)aumRz42#CpZPU4=Z!dC%SCdlPO_w<xpPg}%GMIa$~~8%2+V)BnVdz}LIo5P3a0@ar~g9iO0s}|{8&@aVO3bD?H5V@f+9<1h-NfAPq{{=jq_dN61Dy$^kVItB!TY41>}ZtqQzpdCVImR=DM;XOrQKrMVx?c$3Q5UJ&hiwO?eE&&4y7drduo~->af$ftjQo9?A#ExuE(+JvB;}AYm*3XMvbCq`8luC`d9<qbgBG3>;PWTTvY>+s{-9;0YE=9ngEU=AzRhCR_6wlwrOYU_lg+KGZy+U!JmoP{kpcJ^3UM-x|5VW#Jj(2Q?0B=*GbtnqAaAE9T5lFBmVb&ZVo~z;7korRcTdp_q|t2vBvgP&dDvVKoY9%uQm5+<G$|E^>WDodC(Iw*5B)4Er_4=>@d00h+0-95^tEI2`~IMlhtB5ruFiB+CZ$MEDklphv$&a(=F7JLbt>d)fTdv&$q?N-0HtDN~a5cEUhi6&%C?y#cZT{jAmf$?%O9`UpGZB6TddXvw>54afzgae@jCssbutVS}ymPHI{%B-2}u1sd1Y(17icl+UyTz!+l>2JOeX;eC3#Hvu9YDgX|t(ARTvR+q_Dra~#nNt8?mDHVyLV#8~bc_<mwhfKxVR3Jq~t_)0dc|g^N$!_Mglq;i|SzhK&MgfZTWF8How1}&eEHE=IG&Hz*o=qmxiFcy!Ehd~q{Fcl;17Q32@TG5gwVs3STeX&Qb&~&Mj*&=73iCsW+`pvtd4eEj3)7|oD;xtJ*`1ALGnEj1gBS|u-8X-EG9|uju%|s99G=VuE1OjW7(5mT4FWa;9;{6~6Hl8+nEu_?_wkrRk*B!JC@L2MT;NO%aGgD~c4ZmiUV$BZmGQ;P*P*D&ayL>)-@8?GJZ!)QHjx}?U;@)eEt;@DE@=|iPKt0H=bqfD&Jo*OB^7MqF>y4@31;e>{w>>d;eaa}@6s^k0HO<W;bcCnJ~Y#Z&GhWgmcyL<v8DfBMW~J6$Yr+NnwD95y7v6NWcRk)T3x=Un@l%2S8=jR=8pA4%G&MHIY;iO+|t=f0~Em7>mS)(M&Rw<e4R}Lo1~Rznz}hzd6s!8Q8*|xi;^@H911ryilTWKpwK)N4y0(1!n4zBI$Fe%bhZnzE_11)drK#tn{J<NN#U{DP{2h&DUDk{y1{QwGoMEw9yHm<ZEX2NZbw<5Ex`O00-<j1dGRhoHq+N3LE3LFK~n!TRqw?^S7q~T6eOjUQe~sd*MqB+9y6Yz|18O3akW_ZwQa;5C4E1XhiWv9R{mYa%F9l|LAQpglT-AY*W9iW4&2L>%c+uM#Ir><Y6u5STGs@JiVIeKz^n{EnPn6hY)9GMTejHjBJPR>Y-pN>=gB8C;KZfkSn)z%pFD{T!XujmiUd}N3T>wrc04s<|E7SgqRIvGXX;~Zb%j(tvc6TPpL9fB^zJGSs%;<>7Cacd&AZVGri2Ns7A&MpyKq9X6#Sm~9-p>CYWx~KXJ+BQ7TTQULi`YoF_jy;#Ur_LV!7Nx9`FAUH)d+fWY>)`r^u;{Z&ybiL_@fVYoj|1DRQ{LuIby4o9RR)0m&pXam}qJkw`ex!>}mib!p$Zv0!R0_!2Cn!bLSzO<%Li#*TfzsrL7?a#n^^`yt3N{a~O61(&r^X=y4dQc?#39G;g`$@3t?!ygGg9&|WwMqbSf4~sfBnN-X{;dSsqd@_l>>(chFHjiFvGjnT^XYb!k>72RT?v!y^SO3{MY`{1jbm^}azl4Hx*AJ8{W7bZyO!Vj(c5;Jm*N@?1VWX1RoV$1$&UZ|*q3o(P+{iaMbC^-v;orv6Nv{7PB<v)X>M?&2_2o^>g#-p@5EF0B%VYMDbj+_Bxz-|+c4p|Rn^mK{o}Er|D|?kpYJA<;GizvT>|#R%@8ztpsZAt|-ZPDF?b7WhID48hADE1c)EJ98mKaOsq($v9HJj6yOqr}XSX1*c*iOgvpe=yGNtSFUd#Ne-<{o?dj%#|$*I0UhI{^UQ(av^s%=t~%*s^!MkA!)x!i>RqCWd-91qKV;X4aJ1g9WF{I0q6G$66ffNzDX+f0M{>1sl-2HMDAod#rPru4Wi}C#vs_l~LMr!au&a&Ps%H(WB@!{ZT*}D^r^3l*!OZfepHGNfi)70v8O0vUuL+Hmb&~lev1P{+YdWXI|{!P@APbw*1bPA>)Q!zS6LIBpd(%d9_N3&#A+oYa2llk33B^A+|JgYF0c7$|*<h&R&RL`WQ2`-W*9@=Ga20Z_{OEuNm40I`^_R_o|R`q`KC3A&1JxyrIYyAA0wW&HuI6{H?qmB)43b5cD!uIz%!ZVqGCsu+0|(r=pa-;#b->NX92KZv9-FYt=FPCjsT)3(kAJ-CWYJY4^nOtE4IGW;=Ck8>Tiq7d%mUG1*!Ik~<8XG-OB12p~WVZ@l?TA}_Mt+!+t#)<wQhdoFZNj-^hLL+3v`Ej3*oq8qc5d~3ShO-VBLO9l%h3=$($sZtTCBf>^d2lzlA9;|yJn1cuiIIv8%0Te|f95m6UI!V{hxpI_~_Xxrxh&?yCMd?r^V&IbfC`#7Mbiy5}t1Ho$M06pi8)-y&ouSucj2+yfSB^wZ;v%l&y~o}>!}BDROT#oX$?D9~F^wow4M;w)Ta}+pXyp*(7_zcOW@}wDOvZ(W&t@xGVjgpKo=3t!!jW)^35n#;wPIWx$4hFM8iu8z;j#g-T);q#3%fiM&jS<%?RhjJkM!v{O`izVr<@T9QOV1}P#{J_j0a;uWkFDt<sd`_lMAdA)h(U2K>_nn02mMvk0b(-Os1$w$h;4eduyO<_VRkh!qGU|a>Gdcai@$1hOYgn_|!}-Bw4Q<M6Rz`yN9_<XxbUlJyTn32eH_*{bIGamaQUGam?BA-|)Xl@cz>)8NA2ECG)2<aC9uT4dpHEpXl)9ifEo>I@&!cix$S00<3d^1tT}kgabGzIA<l1C@mWSd~1dd$AuG4hhmkzLV7~W2yi*s2}W;4E65c3D719%&<Wzr#Gv+a<5C*HxbPCzR1F%jaGc-n@vr=&rot{TcKh;jYj@iGc+fd3lYLF9rq87b!~Xs8Ds0CW_Yvt1r!aIRji_^eq>@IdrP9b51l>@IeTFY8%@Hs>BLMl^qu9z_AU?CR-&ZnqxI%wFoj%dJ-XYvKsz$Q1dI((cJpz(OP8oTks~<rBg(=pV{3djOI_b3o@Fzy|+abrhc{kY39{|X5&=Q-#e2yx{=>e-XqKal%J4edN8i`ENd!U+hMv`U<;74F{-}PWPUMO19oMu1TD~OKIyvhYc;4+6Q6S1rRu@kA956U%|d$-O)A$`^Y=$2L2U6CCL?xsrudc&-mgMm(Afo}G`4l*Y2c@K<6s88bt$c@P=2#)SciN*$H%;CY@0%J#`-*voQGa}J^ZutDueQl2=i0-@9de6ckGE#r<(1?k64=_k3_#SHIDo{XOic~7W$>op(#9rS&4nbLPk+?ik+~NVZqa$<2_#gqkLQ87Dl=3RKA*ZFpL#WvDd%A)iUmAbo?2EgDz4NJTJAXJnen3Y=uao>yG{xR`RdQV<1lqrFXrp3eQa=ZQ<JR}&PQimw^-tD*f<a(UT4DZ>#UK2{!tNaD(RShUfyTL&)Sxh3YKHMKZh5>OT=I4cg#a12?!`2XfP*YH-6)Tg`}W}ul7e0_9b`oPpvb%oiEDX4VcpgRe#Rua9|6xZG#P(lQsYD1-@hMP*AlS=IOX|BVk#+m1^N=>7@rniNXF!S3c-ltL=Uq!4fHZBS-&NJ_$>nejDb>*ON#T5NWCL~)&IeOpq;HzHG!UZIJyv|9UOKTe85C7B@T;-2KuH-GEQMT(@Q~OpD(OY?}b(6R<hEd0Uq(@zW#89!7W!$7)jsj*Aiy%0wL8=;2*8@$H-qvm)DcBwV}4;!}t%u5y%G(x`liZ^5Y8B_5(!_5-5o;Q?kXled-d(84O8v7h~0!L>+n9mmb5sac}|7yreLtTa_hxA28Oc(ApK(A0md|F^{8zan0;|4~ca{z;RLoJy3)|2zd$H8dji5VFWh`C@=!v2&*a?5=n3ii)nI>B&luhEL(sYlDn}gJZLPMJXD^GmedmZ&3N?_m6hNb|3o(YxdlXw{2v3&Acs>EPWHyl&r1$QH0vyrRILqQ!OBu-e%Eb=WWV`mzOvO0^+7uwXhAR)c_DcEy$v{FwOu7~jSM{#0JxEwT9g=jF#d+-Mx2M9(-xM-6FZXNPmk*;7an8UF!swCaJ@D;LScyO8RSQV^w;+N<dx1iX7<Aa%ICUT9-Fn}m-Q$FSOt@i)Nkq!9CX>W=w6RX4|KP<BZRsJfe%R&^vi(uEt*oW)0c<aZ*2bc+1acqzw@oY;uL3v>_wqL;x&WKsT(-COefeoQ6^_bR(-nQnbv`fm;UVP!y{#Yg0m!TTM~lv2!Qmn!=_xk^45wrs;@W+-nc3BFE^G!i#xBA;_4;$1ZN;YaQUU>tK#*BFvIU>H^7tBB_l}z&LW8}SP4K2mf38bfIEURLNoXeIR`ms$z|h>;Ge<e?k#OInO`rycRc7fLqc)6!2S=?j}RX%uC^XP#EdZKNsYX#&_feZB?0AMI7gtKPuV`K#mYWyv3?vuA+%?#IZ?5~#6L64oM#K|<tC7fOa0%h-KZ)DB<MLi8GETOv6dpmSC)usyVzKQ^qp^#ZaC*nup6UgPP@V7KyX4n2NA5H703umA)6M&)_m(ZKQ7FD#wV|;*!D%pxDn($nRhZHy6Zx@3%JxfRXSiaHDTL>?R(tfECAk^Mp!XS(c|m8rvSp-iGh(|rLx5)1yCLyXQmHUY^fHVv%q<h%>PSu)FC%3=TwOh+&JT2&z}rb&z4V}b<tBeUXG6Ws?AZL449v-Y78r`Q3PyOESJXQ3z3CnLxU8&=TOpP`9-SK0ay$pZqO=+L#5peKQ<GI;wPU&GJR^vu_KJVGflT&S{G)}Ft6b@0MR@EEHBRJY=!YWL)n))$$l0LE6Zp@cS;C6=Tmb3ZMG#qP^Z14dKuR@BZ;vdTs}aybWPxbSF(mW(swC6TMAGXjk&QNOt*~Co;7|1LZ}d;2{I{FLN&<{NU3vLCfXEQiMk!_xJ=Ws(GsUqHx`{WnUs~GRoH7Q9yg1MgS-ANeT;$Lc=nO8)Ysi1c8w_wzz4(}8-W~vI>%NZBTUAdv5WA;W11F!N!K_GPWk81p-wkaNGZwPyZO<Mf5hO_nkWYOgKe;#k$0;d6OhgyIvP5}wxc-MRy7~W`0B=y`%F=xD|nVfa`)*jY-XTDh@g>NZ03~WXVg_xIkxFR0+_D9J6XZOD?#ATD~pNQD9IEt9)YBAy34~0WebKmC1j=;jrJK)x|bANa?|q@mYDL)qb7GsQA23|@C9V@`g=R4$T`zpKO5A8J-J5#tv1h6_ij=ufqAPiDo%XlafeD5TmH}B;(sC?SdhTAOCQ)?n+cAGOAtN(Jd0}8FjjZPso)&A&?2&bGHvmhwPF_`0@@TS$)6?I*zy{-PaA}VRQK2Qz=#q~%^P3w^nNjx>M2Jrv*z6WsfkCWAcS<dt|f?5p95(aC0~6oXmiG2sczPbHwhpT(h9<jm3H=T8gfa3-zhrm2L_(wj5lSp*HdM}(U^LiFsGgHF^v`Ek2zSl*{m<gZ1qc(5=)?qBSc#Z-GzBk_wl>bqHoMOcOzCddD`@A9rab9fKVWD4D4Nr1jU{dR!9PGG>Vju?i0@65UDN<Ul#|66Ht(yvf96-2uZ^V$`3av!publO$^l>Yk=GA6ydoZmK~rf872b7=#BzYKtS9&PqojQ{m8~1-?Q~rs@0A}A(%mMVRdKr&ea42%#r@%6hn+LcRavcwZl6oQ)HCxkA$$C6#)t&nH-*+AHnlviLxJ2NSlFW_q^iDOQ8*E{XPtnx+*fopDgTj=#mQTAJ(k2JcjKze%1j@p<5gLBniCQRQ@Bnorjdm7-RXm^t6z!iF|y%eY@hM9A=qH=hCUdQQB^s@?>ZtTh~I`IR8@sGRl}r#kVmmBI2!SwCQ3v)SpyDnYAl`E>{OIPx#wIVNfTJeIp4*D<$skVV!K@nIe-(afP!PpN^=Jd2oX|$8LasCuKGFbrNJgCxCnR>|l*@egtF+d?A{O7w^(YI@YGdpWBHq&gO^$1=^et2wmx4!)=-wt9{ydq(Mj4jwe}HD&uu&>scyxw(5iDoR~^HG5=Xsddu|^@J8cgvbuW+PrDf7UN^hx`U284>Rxbg2lZ~f<LbF-m7)@S@Q_69th!=gt{bu&qG~2639pDIIjT&W`~wu+lgG9v4~z-$oIKAF<j4Vd^3)qoo|217?CI++uJ03{2>rD`24i+kz3I<73WSm9pW3J8NG5%2XP=f{DnB7+#Q5C2IWcXHY+7i6|L>i-swaQ^irC#=kA+d9YApIL&KaNnw*UhG#lPvw=|7wtN|-OU4u~tfpb<v(OhuiGBh$R~Jhxv#AV_F4S{DRbta-2c`z!V-uDURQ_hq8+^<FK`t}fN{g~Sf|q)uqGjaT}<HGJ3pK@Emrlr!eMeZhN>Y;w$14>(nX+PorDOHmZf%iw(FN>4D6V)DS$`VO@LNbV*I;6o^%#9mKM!f6GQaD`DEr3|a25j8{T^W$xioH)BZt$tXh7G0X}Bq#ZNw(JEXVkB4fbY|zuE7gwPN^KX$->m6AtD1;z!x#^rBAu?vkA>+?UGI~g4ornG(i7}ieKqd}gSM*@&cq%D?Z^658hPf$#?v1sYAi{CT=eH8t7&j;OH|E$IkGy;(c#V<pU%)W^*7~b&ZztGFjA&nmQmYcX?J)Ea$i%HkAT#DaG)b0eV(r12cWBUjB2%4weVVt2%0=2%!V_xrXad8KitjJ<jQ_t|L|j*u+R3Cy`+Nuni+!6@3YB4(cx&IZU1bvmkU-Jljp5ZVHc}HSyPxgU#@&bPfW#+0k>!@oOgB;o=emV#w}up+koH7DOHF~XDcvXRqf1^Wq(M{$8m;p`FtD+-l5cRfeN{?Z{+sL2BuNUWF=sc1tYu-$%sB)beAx!PCP(Gsh{J+=>}a+D$fS*aKnqrpmd72x=c<44m`gzO+gGZwby_lEL(0~m4f|5ZCa5b84<^^IMZA*@6D+DL1_7Ov?Q;UsJB2Tx#-x2u--@@uJ8l`bw#WGO1!GItzOC$Tsfs#&ggaZ2p-l`WS!ewC9JOyk^Ov9ZegU#f$Yaj@!FHE1=Q<)3)tecfbV)lfcn5cYpBngKTus?xpqc<4vyE$v+^{yV@ooI{Gb8GKa+YtiVCh6!`Xh~OOWg$ofR9vVVQuA00T<;PsmLZQ_kkIqK#<FAtxov1TqGq<Ny{USKP}{Six*3NSp0lL}7fk$MmA@Y2c;p%Rp-T^slxzf7kW`Lt{uWo^cUb&;O;fDzC0ef**~{+L$IEa!fL<)CjZYvzyYBgwA{VqPJEi#w#9}<@(41W6EsoJmFS-3{4_4sVKcs8?K~G?SpSEUfxWZv?wx1@nn*;HYAomioAc1GN1fvhBM!RjK?LY+dyWPp1D!r4v+UZZmvG)T5%B;qhSPD|JS1A?~IGF_$2~(ct_iZMI+5;;ssB17dn4Fz|xu^V^*PssF7!UJ8H=%8=Y0cO-#IIXjm0KLS$~sG6Z-;&^^>MX!npw?vZ8yPpNG2G*iw*f4{neu-bjt>K}vg&Sxf!SAy%+?q0<@1H(~zW3VBr&0ZFQ1b5&Ny`gSwelySqr5kiSx_t)Xxl@}|25l;Et?Y^uSEZiKO<MNEivR$P`?x4m)4pC%9-$*77>mV;Clz31fY4Wh@W^pi1r^E<4aID&4xu+Kp<nIk>xx#JnY*6s`_ILwf|ILvQs1V$6VYqH6FY!^U14`-!m@UU#LXd5<jykX93<@q_4u$Qsf5xKN`D1;4|4vtoRlhXS!Dy%mzprMTcX@UxuY=To;l8DxWt58&e91ROFL6;>|$CFGh5-B)8cIbIoh5%36r+cPtfv==(ft!Ej>!>4Q^^ttCB++*$AQW+*oajH(W(Zf}+*_oa9BZK)a7kW)Z6~_DfV@S?J6H#M|kovdLp?@wY+<dENqclmc^em}F4q8pa`H-ft-oFA1v&G%!{*nAzM-hf}_~t1}l3Yc^maRdtYo<lSVLgy5n;!q756o4FHy#;Co`0&Gm}etGz-q;(C)uf_kfL0`LQM9U|Sk)Dn-61|>IB7l#H$TfZdKx^(KE(@1~;2nK^R}OMH{}e8)OH3qd0zN!;heUV4fV-^cFFUCn)fT)EpiPf*@sx(5KXKwGpY(;cKL47Z9*;e6o`|@miL1G1B$E_oyv2JGAf7=b;)$Dm`#VTC6*B18_-y|>yW0LfW84ul#2liUfWYk}VQ}05t>0Z*t!)A0jMq0^$Su>WNpLL@jNDRV{-*MVDhg>Ie=Ga-s)RAs<}}49#ik|20w7LjT(yJW;GstXV8j%&tPfS?6?v*DK#w996(2m*8zoA;-k~Kq5z$T3{Vp*@#nodbqMW`51^3EuDA6CJKrwJ2ra+Z!e7VU3>qI$%YI!5nv*LCS#=whJGuDWgd5`8;LKuh>))d%<n^J^1QTm*LJZq3&OHVqoh439w#lxeD95N!H!(u}d{Xg~kn&xH=G-Gd`y};VgY8qIvlbHTAD{syOJwavfk#o+vo!#<dJT=>M(MCQWYb#RWG#9^F6^M1^DL@_5p|C~Q1Xk8D4LyYD)OJK6oNKJ!k6IU}DFZ3XB1SBTtZ*tdtsy-O6fsLXzg{)01IsL!(4AlMAUfVSw1Yp8ANpE{|53a>6O=Wlg@;3+3J$?p%6V1L8*hd~G#PTqLZ=c@S+>()Nh47SdRlV>kwMQD4$U^Sq(AP_+Rpsj^0vFMsYZwRXgInaY`+BKZ*dUoHn<MlsJnszGsvCI_{e2MN;($Q11Nn;K)yp6FAEx5BW*7s0-ta(&6RGvHg+M&ka$rv-OYUw%i<_?>}U1=-vc~BnmgRX?1Al-riTqtG9og89-c4PZHd^>e(Y1TWJX!QFu-kI*VRIAcw^J^H<yxMj2kWEV>YWgVi@p75F4Yb{7QoUTjb7BeJlwXUz&+qbv4svHOiy<MXP@THo-_WuGtUoW1KHQGuK_ah^cx$8B~gTBFK!Fv_`lAF<julwvrRq!xcnHqA^tTReJI&uvTKO{6HYbnUxNZ;&2owxfLhbHGkw+pbtRA0GEzbG08^Pb12)ItTD4jwz$%$86yV@Mj+Xr3k+q(zz!I}qfoAsnwmNglM{tujso=}ls}V>T7plF$rN+0tdp}EfyP6^^wyF62*rob^CaSC)Ccj)idajKFKZa_KW{S6iqT6>Yf_t1EL2^{K=4!cG=hVxXEv*c0b&3%;QRb0#m~iW5U~zm`5V@aYD+q(%ef8Vg+UpYR>X;r#B&#6o!v%(+cqWo*sNOiswiqPOqEe=EVuBgfO1_z`OzgO^J<ZQ(xGh;sQI5LVHWo%u#RdHS}M<UzD-BR@M<9WVv)nZf#U*yGw$*!ytt}%6p~P(t(JicDUJ}KC5s)}Rg{l;9s)BB#Lf9~yp&%DHd3IEF@XGVE+l0~KNfXQzbBAN=*-Q1DWzw<#x?5xxox?#KJ1Lc`bk}8ED1g=xjc*}r0F9PV;)ofR20$JhE`rUcb5w>>T*CKV&C;lh$Vo?RM=~;lGVu|IWAb4>J$Mt$INNZyvpP|@dvs#S0X4;6jt?2dCzJSj;q>}v+kEL6P2Yae7L|Ys2aSRu8tK>h~yzwMnr1yt(JD&D;;4v`W&uU;44oe`MV2JY4D*fs`e*9`G@jwS1cE`96JYHY+eY4-7rMdQc<7sH<*9n0Q$jQ>syAfip1s_`1Ev6g80J{B0YUeA#B(wa)6XxKM<Cp+Ho{|(@_LtEv~hkeGt)u`%z^!rh8HGj0X;<Opj|`m7@VFdKjhWb}@P&gC3WSk%gi*YFQ@2`KSPF&P_HxF5`1E&e8m3X|Na`URVcaHOVYSK`o&cl%VsHAUgVh&6Qb_4}|NYP?~xZT-?;-1AN4|AZ^zKih);MO{~Trb<R=&AY>xDdR^si*iAM;1{E0!i(1Uwz4IwN$-CF=#`Ehm2Ya}kZG0wM1J4C4P~YrV_ON}=BRNg};}>}M-jX6jwIqSr*`nDv1KCDL>stk&uVh1gB>gIXP9i&@8vj>;pElrt+CI69o+l>tQ$W4*M>_yF9!V>r=8&>3oQVK9?d&T=@^2aEH<6qNBx~9rljI&*Oox6<ImiOa-Zopkh*izu<3j;2rh4#%uo^c?O^~7yrOe%pHlo7AwP^UL&H^FSLolcmRdvAp_+JuD^p8Cv;t`hQ$%D9TSSs=Wt$K0_HAkxux*ha8%+HXp<1mdV1twKERKS}a!c4_9jX<omSN(YlLw|ldExH>5(F5X6zvBS;ac)ZuOi_ft{+*iQ6yPPx3SG9dWH;ach*<^MXpL~_80=cP4%h*xG>uXRcqjKX%eReW_MgF52ry+GUhK<EE5j`>oXl>?B~|;{$=^u4B(f=v>R)=b6eAOUWE3$23ONLj1=j$YSsyl+NSfEB52mWnP>oqId<XWeX!u8NI$bQXC-&-76Let)F?Pw3GDsFA5a{Qkw6-zGb^`jxb?|-Ny7#yz68l==M-qiEMySCbQB5zJvjAUiRap`p@JJrKUx0uB>>PY(2Oai@UvB2`#bfg}hZaB;@YC$^W~WG?K&H8eT1x$@?_(C|@Jo`_yepb|G_Jk}#<YqS0y%qtIL^`tGB#aZDS(laTMx=b=%eOlES1K*sUN|H5b3pC?P(ixDRgf<X}ByQ0rWM~q~iSgDM{%V2aKpf%Fr1!Z2>J0;vP+-3|dD7xP5h3V-vtJ2?{~%zKf*KnJ>^@)FovYr>B-?MlJ1G-*Dhjr5_<T>}_g(R*pH4Bh3Ir^|yY_OVl67A|<b3J;M^KV2&jWv|^NO#2Ukt&wuTt(g2_FDGk<uGnd3T3^;swBQO}%B9XyKJ@`tLn&$4ExAAPp!y9(p0l<koblw(GaCA+4uG<~F6K)UBkSQeQ3UAQGkJQFEl0T~>-PS_1GUY$q(^adU%HpHkdd96kBuR4qor*p@qF2bkH$=`yx?%;W_4<I_7)n}lW?y@(%$-sUMn^H`_Yg1m3}OzE<)_l=b&cu#++d{u>$ES{>TW>-!gIAzr>e|-nTlDchLCQsBbC?{Y6+Rrg$@_@<$hxysnLgg<%f9LO&0BBK7e!S{ebwwR|agfTRBuk&*r3r6d%d3le==cQ(YZU2;hreaUv1edvT!&DBY%Nw23B3TvJS^`R$?)x3SED{ATyz+`_*$$9YPKY(QZeKTFGGU&Wd9a7%FKo~6Ea$$irdCAisIm@;STy4t4Xf~(_`5=;GqYyP5y(SooOfQ)L9uWPrGs{Zc{&voS!cmhWy9SX&3c`#Ksg9RKMebp;Tj7SqR4?kJbv;-<7*_LcOft8J!hf_7=_ETMjCr-%svkXxj0RjWnMabxU6oV&+h@VuGNXCa2LTBSESXOZy?PuQz1y3i8VS$vEV1=4Gl2*V${~h88C#i7Hx8eDPiP+KGTM0`r4NQqN{uvzj4jzt>tuPGeg9-k}iH3g!*hzU;kEYYeX0I?yg<Tb(#Np{$n;1-Sqiiq~6j&e0g@V6^XG`2BL2m^@4B&!#?vH@@i*6wcBVUMy0eOD}<|6HTYCHVlmfi(G_5a*HR1UxCY)VQ?D+ylzAWdsfsK8*s0K7${%n~d7gyIR_IJV7rTmvxj3&o)Mx<n%7#4~Trg+x2g#67jOP{CP<-5?FOseL)7n_a9R^meWnOEhV^iiUu@e}4Frx>nhcvHY0Bl>>(BK-Q7bVypKjSDN7gO&hpI`2iQfFKKqsT0tDfYIEMnrmT>v-~|bgG-q`v=`tN9$IW^>l4Hu%BX>mg8mC~X`p;f->OKwYvN0Y5vN9w{p^XoKf@NFkOqzRh{p{PZ(6V7H0I=xFDsIk``+#{UQ1J8TXtYh#4&o1_1N>*SFudHbXRJt#LuEhT`9Gl|zst$~Gmq_tcL0A3K1G=y-s}i5wAppO&RDw5Zp~j!$GG5nvtCV#*S6hQqE$;z6^x^%WA{QX*>5GIF$`!Kcgg7wxb)eNM>vr`eIh}e`n_`r`GEXa9=_|(`O#mzzm6TC)Wkx=ryT*wXcEOPU*^T?L)G~(qpk5$dnF$hBF_Tfue6v+bJF38IO8b^`r^a7Jygi>O7y+!RZ|0DgTg8NCh`RtG2X^%E!S-->677XQ4K>5)cF7HJafY*3d?9jGs&9^L`kI!V+NeFw4Vvrs_^JT`yKsb%nItDTxa|VB%GKL^^cz;FW+ZCiz5)J1j0<7{*vL2LD?_&=fe^_KUQ>7sfS4K=*O{OweM7msl)xZ@*ZstvV~E3Q5G_Ejy@AUjAI0@EQM|P|Kr6HSy)6Jabb~bs0{&upe(-$d-^-5sLlCyeem666GB29FU)^Na1tMkjf5l<yX3|BIkVWlxFJj8h28T`?y`0Lx8U%dakhIjHHd9HeF(}_-WL3p;t|Y7Z&-`kOT~<G@A}D6s}s;!2dSb&E&np368Y6UuV_0#oL?jv@rL9j*0Yjsy<Fqx5&M!BQT}lsI(Re7YaXv1i|RJ3C%qkqPf#fdY&nv+^5qk=^QSE3JPCVBzrSFKzg`*`Bj+ynsSuo6NzDw2evC&0#NL%ov6M@(B_U$HgF(KgG~;H4V_UeCDpJQTnBdkpky=q1KS@LkNy`EaDkDvQSdKB)oB_7ybMMQoz%kEQ$4nuqyyyH2fGv;n5^u482RilD7H$<MC9}`aPS{Ul8qN{Wb`X?Ltt7kQs00U4Zx*guJ9(4%24R;rugkDilMM|IL{~LaBFY^(@uUdh);;MQn<m?v95EcTd05T_($w}+)mArjs>HVa1PjG~RCthefe5aaCpEvroFgrevcpXah*^gMz-FZSj5Fe6$e(}me{b!_z6sz(*VcO8G9xKh3*IQqb1~aV?#JUaD6$MVEOd4|37N%^5dJWANNXu#{G-U>m`UZ(!vO($Fl41y^n=yG|9fQ%k|`KIbcUZc>OFG>ID+Qn2<z|A$TPS&l{C;o`IHIp0(C9tz(YljJ5LjHBz;3i>>_V1n#ARhTR9RFY)u+#CAk!e6<(0dHo~q||3!rvYSsVilNaEP5Xk_(aD$Khx4L5qcx6x9#``x1l4}|6Mco@BrH$F;V{00(U-L_PR^|+!wkM28R4N7Q*k_x2i8q?Zx()u#NBEKXpYR1zo12{H5gJoQyfL~RX*~X0+t#Y<&kh_kLJpks3r{K)UQ@>8Auw8YUQj}Jjez?%O4q9h#RUDK?uk|jG}2d_K=er!UjYL}VmIlO#f|(T;BfVE<%d{Gf~pSkVq3fgM(~vmWN+YK9dm?B+g}cL^5jmxcw9Mer5`79vS_?PHzt^<w&?p5I5CD`a8*YfuO%KEJ}4Ebd+FnExzFdin+hzG9(q~)D0?z9Ij{ul>a=Qmdqq=Jx$Fj{!$cPf`W8PN+6N;jq<n6Im|T`4iuW!uPG2KDSf6bg3+BR=nTFjxm)JP`aMBEG#S(#ty@B=(RBT#d5&W!!G*seq<j&_sR;%fsqadff;c}{;WZN2XlAJ_y2T!2p3rOu$`uxWS%qTSf6}Yq#%@o}ik+*lX($ydyBDxZPBY&&BCKfJ7J|8_t#P);(r)#AVoOM`ZkHWi)to@fmggFVsRWw7LW_60B=@%>`*ic}wJA!*a4d6i#51pv|D?nRgq!>|@cO&-`cUd10JxjKWpAXH9$^tZ=w49$52@A6?t<d+-Oi;KRZ~}qOoZq4G`O>}!<Zy`jGfWwQ)SM|oP`sn*@Jr~IEql>$jV`vm(78lUpiw!THbT;~sX!J#wSK63hco$xGd&C@u1@5f(|x!D9qkv4DY#9V@oxp*($X?Hy}TCNptc7DU1G@?kf$oFyqUyAmeI4~PZ|NBFJS|OKLDTg*nfOCYAa%=Jh&&u6CpUwHJA-P%r0VwI5TDLM8>LF&5l%1Q;tsCt0WPm@&Pg9p}7#Y`bd{L=6#Nsdq)L%db!KqrW9f#Cp^HS3W!yp`l`oMrGQw}4<58(J)ZlwJH*o(IKzbFcP;GteU7KJ<MZb@3*xUa+dQ$uUY2WQj@FWv86Xp?iJ<MmGzE?gu$4Mkg@pv!BUAV)ToeA|BJBMYgHBx&V1{0}5HLcrg)&nq7)5NcN@i668^`Y^5`z}3l<h$!a(z&nj^b$NcXl>hC!iu$vgAN!Xp&Q%^dcrm)-Z{`&|pwwDxcE9j3>HS74(8>u~s)PGt~&KJTU|Z$W|*3S`Z#HdDgl&p3u0wYPmmUg-)#7o{8#Er=GM3(5(MeU<3<zj;A*yIguUQ9N>n{)p!jk+<{O4_AGdr<c8QhGh2#5N^*Y>DWgb-ztw?f1~r+b1<3c|N3PPx;>iqyO?wM|FKN1gFA3^}WP>y0MJ1l*-xIG2rnPMXJq!|qAnZ7u_?p2~ou+Ap3B?m}L`2rUk?I!;3oGlvShjh9PEq=blgBJf+jPUoFwiihSdGQIDzwIm*QxiH^IvSxp)pK{eeY=iAAJusRk5)!lReK`I4uvlt%kS|kwpJ@$f6(iPNR4EHLJbm)uh5ZF)6eCpZe_yasKBnUJ75_$3`R1_|m&NAGny7e7wZ-`x)n$RqVq{nT>a&H?fB=4d5=~DvZ5{$-5Q{^KjywD(vRtu7OZP8dqW)Lw?9QK5(`CO;0z#wL=XN$6d=SSkEGC;u0uqV*rn~HCiF_ynF{E;Va3mCHOk@OZw9qSE~MQRCHScuNOj3GB}2lX!g4FwIAo%_oLHh7(bNjy3Wg-pQS*uSSFaWOt89My@u}&NO-8ro4<>yu4D-E(vchkxOwn+f;%f^rPPF2GCTbq@q<T%PAsXD?)7}Bn+*L@y#&&hT*H(l4$1I#xagvxcbfRuN9@WAPaB*Na5&V^56G^>DzCag+tyVKi(M!H9=xv77tl%@focTZ*Ca~XF5>vOEZ_J~ESHxva+U(tq3}+6`Y6<_6~VK4&;ck&x`1uP(`_9pG|Ky;GSwXNqROMO0l81|xeu>=tlP1qKCVF;zWdp+x=3DfKumh8UUv!DpHTQJWD#msl*kJ6$0Jhk`tnQ^^*YgesMdP>B@H#6HutVq#s>GQJB<MeehLex*(+AIKIE_@fD-9Xo%!y#Dd_<jx0@R${Ip=x$$l!L;lUn5{2<zWM9m9Wl&V6Luf;zmGx93c7SP)YlQPEhX$c7f$lC#6o)Z=or_gxk3%TK5X0fC|ttC!^VJZM1u9LcC6#I1^!kd#C<CpQA`5NpExWHzY8z^JS?5*@7FCNtm;<D$yQ6Y!-$RVkYS<Zwp*L24!(FAh>-?mte*MA)fp35^bNiNoQxfrxa8t?pPlcmadrnO1yYEJps@HM`v+7ya*3q-yA$@IQ}O%e=V*XC(^WPbk;9~<hz$V>k=biW_Bgc1uRSo)1!D8muQXA<sZkcd}F;iDt4RfCr%ln~~vc8;7JVtb!+bPZ*gj%2+wE<10FzyM{jB!!u9WR5C|cnQ%JX)`@dU9+cIXK&LW^@u8C(`)9%XN+fBJAclb5toD4{I18THLP!x_sGTT6&8s(Sd{nK`?FRkdpeLIT*hE@aU=cKYBhNiV{R2f$F^LFeY@OgW@1Shn)A}dyKY*ES`bzKCMBUJVRV(=Pztq_rWg}oZ$rd@#~T&@$9)lNyk&ciCQ5l<scCVF<Tcp0fL>c_lLpUa@7e%CdHziGzext3!}7%ZRGJ^W&uIJt`~sVHw4oS62{j!8W72fAjqy6`8nFi%s`^k}P__fuQ{Ja!a)5`LHZ{t$e^Vq-juWZ9qaNZ>CU_#(0P{Lw8Tr8$%KYw6mbu^QFH?=<pfC=}&Em6iJidQsHC8y5TUFup(mYPui+2Y!MZ{OLAXo)a1QE%`kQQp0DRdZF|9}@`72SDaom5ciLB-H<AVoQZPc0hQe9D14;DzKh0s540M29v6mrazXJymh`bFMAR9kL|)Pl|=xaaSfRiDGP@CT@|`o$tnJH>T#OWxQJVc{WsQ0*0j2Lcg{RrS<I>`6}BN_XuQy*f8#gtVUA$!C8?Y(KJuWoh=HeupoLP1@((>_xk1-jIs?Vp@bF?SlM{HT|~2-&}YX#Kjj@&p3r0ha?$afXiAvXRv`EjtMgeYf&lj-p2P62LP^IwD7bVnE?_TLySJZ0<;qYVO6ik_Qd9&g(lCI^R*LdO5x<Af&uw6iuT14;;@_E4M!qn$4gX{?Wrq@*MKK*6UOsgpu6Fr}qUsip?FD-Cm9DJUP^lpYB?z=v7?!ts5(nKhQEyXmalAdH5oDn6CATgBKF^!h<c)TL8mbVgb}xhMBQAJT&Z%{He+)LqGM_Cj?X<sI3&g{wQnf7D{CsL`c{<A5PhSgKg;ZmREIuMl2~-2!uRmrmITDz{AdjsOFgq7e<{FZwt#&MDlqWH5u4=dd`5Dvuc7s|ELztvRof64L(visJ2tccCVNdo^l(mOldCVnt|FMI^Iv|O2d3jnclV+Ehlbh@xtX>Q6<kb-tQH%M`f|c^11Dp&(mzf0dxNPqwV1U%21g=E=y{iES1W`WXF$qvpV2Mk(B8)RSlB4`0HLE}`spg>uk`{<pA!@jqjc5HpbpUQU%ML7-BT&e-FJJ5hqmpNTw-FKEXvH$ZPa2Blq>D`D(goJ=YISbVFcGPGMt%M6xz}}b7uR6mTxJ9x2}^33T{PIj>BVCp1`@I>b!bCZ3a+CGs~r%UabMI$8uG1v?ZY66&)(9%q_3VmxZ6X5g=dkUcT_f<Pa?_~6i^s#HWDaeD~XCE56e<eOmJw`xBn>n+k9&j@Q8QPtMTB3MB2FeHL%XImu9XBizn(H_IQ&7Xm<ZGK@?nlPnO$?t0If-TD#kyJi>d{(*$WQr<qijM4$f09z3C!+pSTK5ORdJlPU<af<7ORv;12&7i}a`^m4;)r&E!gnly{P{84tKt}^IMDHP4buW#U5$lK0!tBA(!LTD_v$8<q8GoCvECp6vPurpHeBA?jM8V-|&$=-&PrhXH_xP!soA7ffV5ZVv$x?WXTW6Va)fva{YPwtro+RlvJ<`ZEmT+!r_xkGC}P<qOzZLqivWRMFvXK<Hz)}2!hdZ&osA}nATvVs{vn=GPc4L4waRTTEOL)p-v82~T<swBRzbG$P3TDK|?iUM=211nFI-M3D}$fZ7<@iN-W4!b2h1^_?f-Ah#m7+3|c>Enw=Z?BPG&Qd#|^h+Wi=aFjuqLO;!)u#OPWF96pZS*L{wZAKk3WRfciB2b9p3e{%nXTH?K^$cqfsC7<BFSwMQP5sRE3A;S2!@Fe8jADU0kr==;~Z}w(Hhig+9$aY6H6ouOHps*y3i9P3#2`FDs8zFz?s+@<#VO$OG;#vAVkDXXSt0DqAO<b9vX(lgBd{(Cg>0SkHBuBbzcMouQWxZUA#7?02jjaK!yiIvC{8R@`hOA_J(%x@ns=D3a_SeJpQP|sIBj7JiWuLv}*qFM#ZpEv8<nhaA+G;MIKE9Y)44VOMoQH6#rAm-93i?GrJB~t}FEpTfT1~QpJpo65h-rwWybnq1rAu)2S2BlTlJGspNx+=tDFl`<3Uu2imaBT!QrypK8!)tl>bTr!OcHqm4(hXpuS<--D?<H55hPwo9gQ7uWc=tS)=$jJ$Y5w8rN-#k$~|VJ!SJuXj|xJR&hOU0E}r^7I2}o7nKeZ%oj>VjI!@g&=0>|2eJpYI@2VP584QO$i{a(|UxBS*zlZrJ$~yQ2PcnJ)vAPCkdFpL#l+^Y=r}aZ)ntCN3gd35^&$hxwuXbp^<fajcy1}Q2$s&q9rz!mo$jMPMcoCv90QazUw<s2IC2&!xzrWya6qxYX=M%A=WPZpr(WP--s0M7O)^kAROtnlfp_~W507R+QivSjlGIUQMRd<`~<>GAJrEiVBr6~xsv#(Z0$B3l5t3LFOdbhAZ-dyINrexpl^o$QEBjx*Is*wS_iV{KH@niOLXEcp$ewF=OQIEdU4RkZmhty25S1gbf<zY0-mT&Ln5njqVYeHZw(uf!DCdoRO|xQ*43pAynJSFOtW;AwUYmI*CS1R*0AtPl+)}!v-25-XAf6sFX$`N(%*%GUb0BOz);nk@mo7j0Yt%u(euFu=bpw*+LMN&9Fassz7uf_vj+@sRAIb8R6ytcW^o{uKZZRqLMWl^prp3Zbtf;v{Nm`*+R#X{e#Rd=^oVd6Skz)HP9clg6`{|uvE8s*du}GZtcUKN{<yG$fO^f*)tuS>mPL9{>l)+ktF{!ZP666`*c34UlbR0ve?5Q#02EcBz`d%9&!BgJK|}%&VjL<p5!IF<a!V;?a+mB$$@>AQswiT3H33ZlGXc15&kfm?6Q2!ALj&?)DS$&YnM@iqDpsoyBRh;gg*X`>5DYvsrzb>bIn0cP2AKgQn#O2&NK7uK3CG@{Fq@G#uXqoCZNJ#b8lvUt6XL&2RH(fZ`h-b2w{Yk6l3(YT3jhAceDr;M^kMRnxJHzf#B!2^`C_Vn{A7_<k2Tte&)IA6ZH2ef4;n&1RGLnRjADuHl!RwWnX#463F+#kB8Hg%ta_5TlBC|gUK`qkBv!rUt_lTdr5Cg#381ys?vg7P+l6IO!{w1-+2%_(85p_#0FMX5s_G~=fI8SVdv_!0cYBn&Vv6DAlGp#^6(vFfwIxa1v#CYV5vj?M9PHJlOIy5cU>S*9qLb53875O_rM5^2w9uzX`!H7%R|td9Qg_Z@#8YW4G;`r(k2*WK-nehd_B`htz3fFtTjI*e;{n13Hk1*zY}3;y`O1EyR|=H(vG}7>!kL8Vbtrv)C{k0^4%~LNm9=k4CNF~oqcw|I{Nn;kuOE{P2@719S-5GQsOSZ<(F#w-yyepS+}@J^<<pYhdoO1tPOzPGh__hhYK_~P{CZgSK7h$sD!7tCk|W9DV!D){j1^*9>@u)?@K5E|b9x&-lx<sSd>#%UmL#4U>#Aal&DqSX^7z%&T?i#rMeY2dD3T<WI-`nhw&;~KEd^2Bs>-RdQ&VaXpP6Npl<q#Eb|l79chpiRb33~$Qu~!oKP9B7NsdUaWEP7H4jedeSVn-5C?8P=2S*1-g9LV~4s}2*j*SV!FdCYU4h{~B)xi-$!eR`Ffg&{&%Ck@ekWdz8Bmjm-Me(R?5Wtl3P?ihI2FkODU~u3;x`-fkXHrEgrcqh+>jd(hR9wVWZ7dt3_g;zLRb$FLb=kE*od0dR#5e66qU6HUeA@U}@)pCE*rOE1u2br{4^a*!O*wHjr3GV&$TqB_dBY?$%rdNl`J1L;jwpd)5-=tWap7Vf>{zU0p#-L+L?2uhWh5h0YZXbMX`}hz!#B?av8C76%F2Aaj-nzX)bg!cE4O94OjB%d+0ZNowMv+k6{gtZoQkYHJ@a@VmM|n2JXi?_322h0RNe&vIi<hWn4K}!kKL`cJvL<KZND>ZoW{q`99b-TkCowhd6_JN9Iu&g&v6cu0Emcow_xy$VMB7^9dT53Lv}^ghQIO+tKzqDyPQxAS8K~zYpH*}-?`>x@k?i(_u9b<6R>&2bY)IhuQA!-?q#bwk3qz?mVE~z7)F3B7z6^C7%@q)0>#H;KqLeN$WnPGKp`JOmW+?*Swb)nFjy*2hK1)sLM*Hg3oe%X5UF(dBLPx?&w>aH7)Xrev(W&;f&(5K8q@;=zg$<SYN;2Kor$8NNg<~dI(tU?2G`FDQLUY0w7ijBBTTOs)64(oqc+avu)~;Qs7Y^E2-!Cqzn`1ThnJ9Qt|Ol|$kFm<PKVwUac>dz`a8`s4Nw2=Q&puV=In|fvv^#TkEq|{tBJ8m?y@q54NkkV12?mUb-)s9UED;)huyqnZal0D24F(s-xkX@JdcEow^@0*%NTe2KtVe%CKqctkvh&b3M*cmC&O|rQZrxim>a=h!h6b12H$e}w)aeTv!RvJiLX(OFaVh^X0%zjw~j(GqC>{CA{<T&BP?q<$Y9J-MYU;{qADoQ@V}LT+grs{j%%z$R%^a15_BXZaR3kwjY`DPXgnGe&svB*kBDl;*S2KQ;;UI%rCzICKt4x4l2%WhW?F%!?T~ik?SJx5!KaZ^oJD>zE-Ws`#gx^Ph~gOo$G2Hrv4ihL6lqVP)p>f14MJCVSv^r7CGPMov3OZIa|JIbxd8R0HhJtId4v+7tl-*dSSvt&e7b-Y{(<o>#tuny6st?nlr!-h|M%{046(!m&W{bA5oo9<7T8vs%m=DG`$+t%K5x3KPM^`B0C}u*bscFz&f@A*_6CzIiaM~PGf3E~!vA89165N?wh=wiqiTVL&FYgXuh3Iokz-Xr&5NWuWg%N&-Q5NMgjVb%aMt2=v7D-LjvnqX1)wChJ<})yee5oxVI;{~?{X-$tOs1Ggox~u8-zxN`tT<qX|hw(aS09|)l$dzvVl!Z-o?u8uaN-U0e=)t_5X22|1+02WOrRR4ZMOvnDM?Gt@rv-0&r@|Z+(lg>NVAQU-w~BFdS@tM89CPi_Dt=$|GF6@U0~X$f5RiM(}Truq*GTiw#ivui_R6&j?chIW3acr65`h^N}Nsz5WS~x2)AMa+D-^PrF$Cv!^(zx4^I9*fd9W`2sMBp5Yg^gd7E8gXr$OtWG-y^y1Gc(ZUC59K;i+n|G8sZJ)341D}0-({kPzYY7hOm|MprzHL&Seb|zA#k-E$G%5A@71pboMFc$PE)8`kv&dw)QqjPblI_e^U1cvhLx}_P*E=h#3p!=h`l#d60{0@x%nKRd(Y)%(GENr3A%ep6QFG5bCz!~YX}c1J#rten&)5_+A_0(HTN<uCkzooXW$av}g&c}l`Cp8Xc&v9TiVJV>;zdYK$rPA0bmiYwi66agtTqea^i#FNyBQf#yUQa&#qI#=uG*du4*Kf@R0<_>YD+W`5b8-WP2Aw#Ke=%=YiqdRY*&t52|s|Xwcx`xuj8m$w0D~=F9RD7CL_ck7MkGAlz@F>o(bp6#L)a*=8KxCa4e8VCye+O)5TrVZ)AIVM1}emEZ8P^1mZW+W%j=Uo!*dNk~Ang3&@s5o;Px)qv>LeC+Q0IU0jc3Ye6QsZKPr#=pqYJg2?br4d4ijp1+Cv9no~{Wo48qHn%Yi23{GPo}0s_&M6s+1Ahm{JKlY`)`}6(_Nm$u#2eOX)OvNZ`D;zs|B$`E`ufxAcbN)EwGXKR`BhAdc!Ap-C3H9~wrrnDar0zc2u(<HK94Fjh=CBp$=e={*pAsoDlhd7G|rG2Y=>YC_SQocU4i`ck0<d4xGbHADjouh6mRyXU*)EbEPD1Y@L0R+-{^4}h{MjQ2<-Uwr@Gw1c0V%;C7-A|kHftjWA#C4%$ld?Y7NiC7$rKbYn`lNAG2+{WH6G5+d!f-G6NR7Gk!$Zw8Jckt~H>WW3&WKJZf5TgwMor@@;t>KS1<3Y&^jHoiO>u!S0k;!CB^yk9P8wwKiEGjREsc+FUbCd;LDM;}5)fXx5mqwx*b_zFWo*yOgdi+?0|{sRjEIBAYUB-^bIk{?ds0pokpQ%uagwFy~P&R_VuyW9P?N-Pi36;{yb8?d2z}S$P+4;{_OkMYtD-5+uGjC%WE-QIkvBrnG`BH+*5SGKT2ZP!<6W=jr__PB96s{f~^pY1IKV_}uJ1)@d_*ybKey^Ov?@`kk>T05+}6wWw4a$&MrMGE&fdm=_1Y8vWZi4af3Hizj1|wXmB_F%hq)#=lIAF&tKBnHt2&N!?h6Lh<m0OoIl5^MeSFb%eClO-$^r^h!~#?9W_Z42?A(EM^uf_43s=Yl*&k84GK!wIxOt!mVo7D#NP!KIv0Q680zVo{r}z`12W+X)7fKSc1TB>*5jS#SJ&6Er^>ol;`WmZqdmTSBi;VM$Hf@cQ`XJi8ax<;xG$ioPX!)leywj+t<l@f`-MKEJz7oSsFP{26`cDk5Cze_?z(=e9)E+E$q0b1yf@O_04fZ{=cu#+O^<uYHIjHWN^y9|L1Te_dAu-+uuVeh=80IIj)0b?XBl90Hjhf3T_o<JPdlS)AWa`8QJl+hFsg`nqea@m)z~g3(A9{np6NXjuV4am~M%#zQ?HZVOL=rXH{*-;HQ($FjGf}*_78GFF07AYy&886_-5An(Qy*#2PYRq!VAIwkA((5tFeYrc2C)uT-BMPX~hG|3j%anO&xqnS~=?q-PS+oQ1(PBiyFPh*LS)THjflZSpe9$zLx^E!Z`!C`uRRYY;5f#Cu{u<`J&TC&gFAfmO+z#*+M_;x3xmxLe9P1S!$1nA~%3p-vYf2^5BA=3M=ykml@qEMXAQ4mUKb78qr_L)3c#lROQ9oS{GkiE*>Ncl&dL5j2i?xL?2G*57esuRWM4_A{v@6YkJWCltzrD;f<VhD6e9o52%A5x{<|piHg$mce3aHi5xe<9=>jpSIu$4DMPOu7)3@4?8gJ{G1aAc>qL<4Fq_xdfmG6fM}-%gT_$vrbAB;Q?#;q^a+MVN8LC)8Sc!^n^ETeNJds9Zkccsdk+Wz?=SRMXZssl?kr_K9#x2D8}f;O`}LRtuoPEW={SncO|f!twJ%B(6Efmm<rLJ0ZLY2UwcEV~cs8z^_4v*+a+`30)IFh2UwYDMLKmS@++UsU05zm?0rxfLq{qPXHesb~;<zIqbao4>kk!u9PMaJz7sML8*{Ib|xeCidmAe`c+(sHUyhkoX;StIM9zu-&%y!)9Gbrp%VyG=Jko^UK&lC?ju^6Ie3Tajd0X4<mPrZbME)3^LB>V9{Cihiv!GN?DgaTC8^ml#)MzAvsXlnq*X(!)c5|n6IWbWZ~A{A^316Ez~r-ySiav${lH32a<ishZ2H!%Ytpw^07w4HNu2}%W?qk3&G^;AWh6xJl5Uv_M3-?pvDq_?5EIUYq~!f0Y^L5oyukY3b1dN9ap=;;>mPh`uhSHphr5Zi-ifGI~ly?|yi!!2t!O5lcIBD-;~%>8Sk5C9;Smm|W63XJ5)w`S`CM$yg0rj6On0{873K(+1A4LSYxkM?9L;&%&n-*e+lgqz2j^e5IDa7(V5nisH2P6yDPbbi7%-i*NbQ|H<~xsc1}JAYzZ|4FLG{=pCnABr?ydu?HtE`3LX_`XBIOC@hA|5N7vZMX<liu0$WyX51Q_n7iB#+m;j2ADN}RIm(cH(dQ+DjVv*#a{OV4k0jVk3}Ep0kp-8M3UcgX^i1zV+h^)tr2h8QMiHgK1?8$%Qrd1slV{P5BkDMQd~1}j8OckFtjxSb`)$>4_e41uqR5VzzML$ZrlzTVtv4QO#VXcYq<{bAAq|%ta-Xcia<rMiA)30(`a1PubJ)bl<OS%Zx5W=_@pOdlJThsnL3NJUQ;WodWul|2MuN@Ff2NCi5HtNCBc>ZIa;iH$X<twk$whlr$8`f>89}8^_9F*h+F_!Vn!xLFIs14S!eD-_VHQ<3#(hEurLF*UPcxm(l6T_w2+_khjN)vPnc_>RX~;Hw5{;!QJ>AO?HRK`z@*fdiS{XUIEb+1d&q?BJ;EpsIn_A&WcZ)EePKg*ncqQV>g~i*eXBqcBIS;P@63Z0D*{2&t;r=r<4MnXbb8Sp$I}{#yqIC33TQ%I{98`;7~X>C=U<d=Y3<ilGb$Woy0{5(zA!GjbKY!`kk*-s{3t?#qnAmwbAZw{PAI`IDXoiSdF1I!sLCIpL*_@io_kICAx4Z^L;10-J#<1`4q+JLH6q7&vk0@6rRnfbH_DocU_U_vZ*Mr%Px;#;NuX}zWclRls^^ptnnKf}BAcKhv;OPz9~AuWn4gse{-3|%0~95FnvZSE45e&(g)6ab`6R_p&Da1$w!O#t6=&YT9l0p3cl;KZeAKYzm);S4FZ?OLT%PJ~Yg)?Mc?rU5IfHcL_e{uHPq)4i3KGIeLAG{1W1Z9yL*HnPVqm6^AneViB5}2|F~4tE3<jsn4Xg!zq3a90P|Y+^;o`6;sIKFO56X#tA+($cM2?=E6Y1>Ko;&i=c-t8F!FN4`KAxoBHW?VXBd`&NSI27(`Um0$TQ{<158cY#i8wyvArRS>vBH046Ewo(;U(KgIvP7Rw<uOG3vAd4W%Um*Mi>lvcs{JPXXljBcws!>!ilF%cisbW`fcmW)mwfs!(qAyFg{Pn6vGNsA!|JLBMEcG)%S^R7?MXHf`VSBE$)n~Y;v+^5L98T;Kxs<9$+{7fIFEQhp~&4s|6_x5{q*gm8f@b1e$zpu*u#X8q9Kl@_<P#3HN&od%0bZ4RPdVyy}%|3gfxspW!71nSd1gLP3#n>>)J_k-gsLo8DwHU8-$|{sF27qy6aSMRX6B6cKW{kc-3PcguH>0g!A5)Q{9da1dmRguqO>aB#16(vT}33&|{S218!m>Z>-dN-fQx-7yf#wo;;}Pi?c8Z2x1Pa?k0xhIR>uw!nxfI#=F->ZxhYzdT<~=H!icCXHzsS9IUvyM$2pC1&x6^O919`=$sl!=+o&Gw6CPC;07QzZX77hs)~JfPE>N&-Oh7YnS{=4(#FBuweW;LTXt!ubPazqV+LU;-7)cOohG?G8VR?4@k%HIsSF;`>FfBs4y(M`$J5Qx#|vm39i_zoKw_to+A1}RBVy(Ija{bG2KMo*Ql33KR?NOR|V|v2*^rlJ2d&Q#&O~M<-6{S8`cueX0K~6FU^Q+_d+{vH?FoW=8A`N4GIG4eh%!A3Z67Nr<w9~k9eGX%H<-2m{}sY8jQYi4LnmEZYS00V+s`~rZ0>`9ZpQdw{Nf8q6d#qBUpCW(8tpND?p+ioXsWb@&qx$W}QjY9}I6+eEszns-IN0{t8T}Ja_<rzGvLjEWd8-x`Cvj>F+vtYYe!DQcNF6K4IvF9K9icgmGn?O2;7J^*f1a@%7Vi8c@R?M*{`~7jCqVM#FhiB8T7~{AZHlZ&Xq43?uuvDJir0oT3#IM}i+OyCBG<l?bpsCqq69D5`ZK#g>LE*xy>*KmV-~j~(_tkEbzs;k{qR;K7=lYwyOQ<7Mv$w2j80S30|x$;!RfhJ3xn)A+8@=`=l^YnWwN`3L#sU)bf}kbV9an^)xH0<L<zWy6QnR6RJ+n%Zy|mN@5q?Ip)w7$znooOh9*eCK&bvW`AqMR;0*vC}pcQY3>4g5Vyj&iU?wNA^{0@mMcNugeWUK~1}2H4r76v8^_m`F$vN-i+GIgLoqRMS;^lTzi)y_ufEbY#*jJ13a(xqOfC^yUs=|j{yWR+}y4^aVF|ma25}ess;o681YVA&h^eIL<g-=|KQlhF`wloxkU{ZaA84n>U=4O)~kT4_8yys2tjo=^#s$h;@ZhjM%e42KPi-&kE~A1_NEDJ(HIkel$$rGD+XYysr?p3*>i_x$tD85Co_RprjNOuS|IFV#m-gOnVR*M0^1!zM9Cta!$;yUT-ONUEsfKBb?n^Cy5|~Q_|(ujLo&Xz8_|Lj+yINXO}AYApq#nJ5FZ2Hs2fK)u_w%~vaZs5@QUcFicf+Rif?e`prnQ29tQY>$qoly#Hmz)@~WohNjryn_JQA%%3PszXt=>LX!*gX@P6j5AZ<vhiU;40DTybii_2msf(#-oL+w6i{k9@bAa>INe?;=@xi#q}9sCvdF0CRmPbkOb+qvUJ^Y`32SgYYoXCTZ_#P@wtcxZ3+Be=Cc_l%IY@Q|3GLZ%2f+dnjWOLAC}#ep=agocd=Yavqft+k!bXxe8b*K%&FLmZ09?KlYXZQ8=A12I&HS8`y}&oc7;T=~3WC6p9bp0Ea_nXDnUJbY8<J<E0Z4u5qgIAFed`wTmo{iUJ#Get3eO9*fP%B)?VOo91Az`JsqlJ%x(=8T?m>85FXX7y||2~au)_F2-5Xo*1#a5g8!vGGVQEp)2EfMn)=!5yCmNOkxB5qbfVfI|iYq$nlmGDAAEkJahZaG+)&RfuiKK84}J9d+^1_<9pNKZ-(IZL{b~(9=p^#DYBno)sgf<q9Fw1}n|sD=8|;)Mud~Os7MT?c<>t6uzL{>pUMvWEX<aBJlD%ibQ)sB(2)DzS`-%ZX1&>icDf-(;~=~jJ>LvM2t^?o_b8g3GG(6b~25NX{3rPl&~Km4M&?Tui^O^M;^+g#$f4w*1x{^>5MVIMO$XJ9d1?|!-5#Ek%o{ySF`H&^`|EPjH}52?oJCqJ*6Br<^i!aDtIP{A85K!tryyBDx)yK<3I0g7P^yP8FfXfX3~|CUHhCpF~t~|(;^Xs&b$MeVv_(q_hH-w3b{;6R}z1hqUP8j4PgUCskKUIp*x@PZw{Z$mFBfl*!#j#l2pf)cDhJ*5&f7<A_a+2j3LvM84>siQ>rZCv2RX*0WY>46=UUYH`?2&nBlh`>f5QLt=B3^3QRH)PMdzo%^bv%D!B3-U^{|1e5$dbYUpgbWe+xygF)ZpOcgBVN$8RQ{}KO=u*NK&ZWau=B+LY*6)o|EGYGd&COm7VjE1Sfl#~kudgjGz{SnM%C#}Nj13dX<FT&#YS)hM$ZkM%ii)MBO*;or0&cb~<lu&@4H6G>3^02NU$qV?A9{|V_SoHP@k@J;&RRH9=s%SCF;k4-Eg;lp59a+_nP{DW_d;&}zHWhJmv9%>J!Lknah6<ZhYu)V?{*x4rL1Ab7lLf;o=4z73hF3mG6|a+a<t6_kcJ8;G{6kCtCRZ^k@l7NdPpc9oEdGuHG&V0X#Wre!|A44oz*f~@YF6}gc?C_%P{AEgazQJ?KO>DVjQ&)M){)99e@}c!_Vw+c5<DAn<}m3~r~$GJGs1O4m^Kdvq`A^DwqfLirZftX1t=*^+^(o~lk?K;Mf?DEr^&g*Ws*4;H;;oh<SMt0;LOc&89Wz!=-p}bd7ceWnm-g<FyV7k7fGaa2K|w;jOaj0uNXEtN@^@YP~v^hf7(bCf3d5MHKGy}`P>eBcM*+0zZAe?5LTnI107`#VpV5=IIt98wyZ4g7`%K4)1*2lMcnBlse?UY<Q4?-ldJw6yWvb3XH|f1rqz7`@t@d5Os65NQjD<FgmP2=4v(KBI|EC4SN}eBxY)D)h_F&^h3Zm)BZv6?Vgv-=cPWuqb7wI5)H0HCsZ-P+Th`SC??b6GEHV1UIHcKVSF39%64nA*IvNUk35}nuZ<ID4z*0CQO%s62zJ=4z?=+8m6He?bT@NU0cw{g_z3DASbEno|+1>(As`p^BINM)V1fA@x15qhZa!X|6sRg}}oKX!5$GHXl09jSGt+YZEn%o~EwqY8ciRRzH)`+BES(r@C7f`mepd=>0EtHm&2bM=Hx65obu$Jgz<)Wv+&h`XmIznl2xIRAzUl9|-+@;Ya7#FCWes7d!os0<NDuTH@d9iqPA>GviObG_4Q#SB3k4TFKh#GA~V@ITfu4M!8ltZsG)e7U28X(&n^C+QX$;a-M9jjY?Jq64kBmE3JgZsaA6(6NQ(o8<4F`9wisc>7>48sDoI@W9Z0c>?fv-Hz>prnV}oszGW1A}&w8LE>{pfsni<Pt^nJTxD2Z(Qm^$*c0ig@Oc~aqADgSA=LA<Ag0<``VXZy>M}p{lSdZax+n;Sd*glk^eOx@SId(gHc6AM@?aNz}BY$jW&ZKWyJ#FTov-DFm(K}c~7u}0#;cEwNNldk7HSNls13o@>GSE?vr?Cu7&kGo97~DFd!hxD*F&T`E}hw^$=DbNQu6J-ntOQ8=U;3ptX*v;;QqkDq*5La+k=})7BZBNP&d8>tan%wFb1l&I!SxZ6bmpx)Ctg&D92YBNdtB&Om=F)3PQ@|8884_|Rf;e+l2|(b)Ke_Bd>z&T_J3ZE^|s3#^{I<RH`qn3PwpKW<pYm)ND-#x(O(mD6acA`t&og{^7g-<Sw{&`K6S(fJ8eudD2GaaKrNRU#`SZ<YDxZ4M{M^zF^7sZNOef8-wAn?<dc9Pp>|cxNb3+XPb)`_DHJy!VfsGgJTTvR_q|Y)BK3EM|Bf?-5~%Cdk#YFcYP#h+2hAyL!1r%@>Z05WH*226$l8ASn!57`XNuE|G0?C_3!7hnS6V$Eq_hiy`YA0T><uB#-RUl7O=%yh|sP3njJ@I`pa)w<1ooOTcv*$TfBbL0>)$P&EKozy%w(Z1Ngvr<2`>yf~6=3}746I1w!@{GzX-mIHesOk`6gRMm@f?ek>SM~I1nWRP?ZpF*O{R0R=maHMUVf>W^pL!@#w+Kr4qHz}q`MupjML(|0>h*Wa=IXr+|g5=i9kgKY#z4vA%XG;&c!d#_8@`0Cz?G2ps(SUXaLrQnqYK>S;!90<^QkCCukA)wRWdwL8RW^rIjWLQmG+Cl?c70ugG9VytM-z(4-=P?d3gXD%W-X)&LFs-?%Ix90kZj9!ATT<-KS?2*)<0O}Gm+F0EVx|fJ4b-<nK{i-=F&L?lCYn6>@c!Bz2ADRzrl+XV)aB4K~w$7m{FjMDpcMoZS<)9dxx}4wv@<Nr(3TIq`ebkURCXb&8#wpf4!@v4<+Of4wQo$Me)?bzxagB7XhfQBwvnq!wa{;kMti#YrmlxN)IE~*kt%=WQB^U&PX^yVpl4<RSw|G%h;-sLuq8kl`{0;_Qh`#qS`yqzIr&gFh7Pg^DXp|av>so_8W=}tDs4HJrJrHB2278--<vgmTl~n`9m>g6iWevqo{ajkLk{L1bM(qI{$#Sx{3W7I$C*QZo(Tt$}K0-@>giE;X%b*bR5reI9m7uM*y)W<aw5)vC0I;wp8FEXC)EKVWN_$Z0&Xf2KJjiBx3PsHkO$a!ahII8|pZQ45$`CxFNDXrKD&AfZ)$56CvSNf6HM_LHdu9_`EZ0r#-1Fgi8_jYd-hq>4*&}#mu>5WuLjIWY+2YCyU9h$_~V3#j&C91nQ5-N>3I;I1wOTzne9*KO%M6<2CayBvPz`TyICNA?09w6N1cKo>ff=rcQT2Lq3rp_V}#fB_o~9fn5!dSSwLukFUb9-e*vKA@yBL80^q$;!=gd0vMg%JO3f6cah@+Bhfo(>SWJ5<WN=nns+GE@(xoebVg`>pkmox27Ueg{z(#RKhXU*omlQXM2fBFF?FDf{S^VhT1cQ?5oCZQj5IcG_CYI1GQD|x1j~nU%~TMj9NV8O=&gTkNu9)Q9>A6WHetou9MmuJJjiv_Ja7McV(R&d7FCP+yMbMNhlu*-JjeWdeRjNap_dsx4iU*PK#`385|M?CVa);xQxTfk6c7Jy{YIixd^NcP8i<YZo-5QFqvHnqr<^cEjbQI2*&WM4<;CbDW~czXlIZdT%Y#QVce-brx)IbRP{FlZtVpVlh25nA!OH+7uY41g=L`NHdBN<3U6FrlO`JN;+@BmGHL2&QBeIabeQFUjg04UAXpE(e>Dn{j&}H2Uk;FKrt;w|pMBya)1f9iqPku3U8VBKid^W;RCcIqsu{O;PFw}NpXL5N9{|aYL6V;N`#a6R!{g19*!JHrxc>cPHyf)9+;4G#83Xib(QQrev<DTvQ&a{}N3SWiM-qg`|@bsxnJ%phzf$FY|D?(O_tot-nr%FxjvQX!^NImxVn)hn0{$W*ZB4d^SCp-Z1HI&I_Wj(`PrSbOZU@E2J3<G@3MASROLwIV}z=-~Ee|T4Bpg^!i&fPlk$DGwnINkEN2J4NjR#ryfgHb%Y4A@JY%U)_NCUcLjq+oaH#3Q9zno=m8v~g7juxa0Iy2`DwoAbm`Nz4+r^2xidyuuThExZ{XMSq8*q{`m?0uSM&AOilJp6NWYx8V%^M`B^RWf2}S?0HzPf74_-zBVs+whnZ#umjw>^>H()FQ6GzYr;EW5p*8)`;XoDSoaw>z`B;Ww13&Cjo2x-#(eM#6*b)5LM3XavC0Iu<E8K+YIYQbbiQ<;hN|2eCxDvGJ%gq>EtOHefZ3;VsKsMaduz!y^~b4yiNPBv3Q~qZI-x&Dlij^A3NEh8su}ReHB?<?BG3z9UpZ7P{-tuIRcFEEoY)UiEuNu~Hmn%N&*)NV#>CYDmPKnSQg2N7(J+SvcD}!mSS><Da&LxEcCZ~d%kj)o!!*R0gB47hxn`T&oCpKa&GA_|==$Z?%M!Y}bOAP-eGzEjLjdSm$Eg{d#gA%cxqy-fZUpjqNe&nSHt1*+(iPr^l<@tdW_&N?8RJC4wXvQQVs1r5uv7SZfE-o-G#h|7@P>o!yi|+6CHh_X)+2V5pf-f#DrJ^3S$<>7y!%1jhta-njFnA9C^Dymob}qXh<a*C`a^u&CjcXff1CjD=qZvCE*W<OGOAQkCr7D@bpD(z5A<-z9@_78`=aR?Op2$dciG!cE<8ed?yA*hWDZZgn8U3hu}EJ->DM%dB}R%rm2CI+mB122aZ+mkqGM(3c>91)%s2y<`ah87)Sl5P>R({DSlhysX>aR4Ngqf33Xwz}&}u}ZnET4fvY!i4<BeXoZvF_CN>VwMZKOeJjf$LBTB`{T1G(%=W)ro2nY$8lqj&wV?oi)6vQJ}H6dz$dEFApr1BRrTFQ3ACnuA(5DukmvJeok-LfNzQ#4kfAwqG1%g}rLA8UH{!OU&ZyoXshK&U)RaxCdB-tucPA4y00k-JIV9z<j=md?LC&Achx>iDKmq4ZK`rU;7?~gD#=UUPFPm?PbI#X8Ema*KMpCN^<$J3#5h6yg{$_#Tv_drmVY%&JQ@7hZoo#>~0sEGbmcUQTn}~RY2uCc1lv&bt94D>T4*_2DKGT7JQ~UZ5{y*KdlO@!5WAgB_72@eva(wf^uty`<OSOv}W*%3%Ts*MvY5VzrDzKx34N)1->yXjW^RFrU70ciG%E8<G0?5TdkDpFjr>Q<SQfJ{lWyszH6&z?)4lj3*OkNSN6U$bP)6Wjyla}dmYid4q&1qmnTqpGKZIkP*I>?3E-(B#+!Xh87?s~t%o*vD$CYT5h{oIu_-b|$0NmSAA6n6+O^(rkPGDxUV?|AxEnzcoL|fa5afqBi4r5=hj5@At=$q01E2*E6Yjjj>!#6)n2Z*MC0r;q@4U*^$J_zhr;|BAX@eQO2hjrIFgb)D$)S)yTa2x6BmGheAZ((%yW<54tVw3pk5t^LJp>jiZ8oK=bzKpIM^FekcM9cC^(BZ%<#dKCDiJ-=@hp<CJkFOg=VG3R302>4ChILAYtW*RXvJyt7oC>Vx5|X8Nbuy|0s7Y@?OPi_3$|~zsr=UraGPudh6dZ{k3!A=YPWOnqVy(5xWk{uJ~X?qP5Lp;&?XHjg7{3)e}I8#Y9+&5%C6|uZTyrSwty7-!j8WFm=bD>DSFH-=!T5IfCAG$>V)0I_IAMdWo*|*c7nm)GC7=#W?3sy)EiOY$5~=rO5rf|1g=5q$y$I}c4p)N(`ETGqC5UR1b2)g0Q*Z{#l6tQQxTmf*AR)o^b%fv0&Rcj{2zAcUV7<UH-kNC_w4izt7N#nsbxFl62cNult*BWcE;U+!I(Y60S(+=w&P^*cuS(|igu6QE!Y)$2PfUm#{#0{TYO=O=gATsUDf0eC;7xupo>raL9fRsi`Y$Uw-srs_DRm{hYqNQLAB3U?wh&5ziLBBd4;9ixj+U@8X`S3MR}wwNolTku{_zNqc@kvFX0YC6q5+E({dESGDP-GDpA<9Cxg>o|D^pyyF#ZqC#8=dw4Mfz%>?@e!6TZUK#=^(_U;-tYJv<fC@W`PzO}vcXlMmy3@A9@&gAWU#f~paJo*<3l{E1Xkb3gXREDw_nL~Gm+=a2{V4n>tyn_aXf&u2WaYu$z%p7&9cb&5ia47E2_t`JHBL2mDDV@v6t3|OuGg(58sG$bLlcq9<+CyUMe0eRz;ib<GD4{(HilyjEtzpCz34XcoE>;`{xTv(L$v<o~{yNmlq@{AcL0sq?G`G!$iIE|SQHshPSd*K{^tx)2+1M*rnEzqrj~=ig!mCPUVx`&7d-RAF6K&)`46BWFJ<Nt}uY@wf)C*@tk%ms&Bp^sM1qCWANSN+5Jan=E9b#Q>Lec9P5Y~Aodua|N)`3OUxgy}zV$cDAX15$HK!*((@Pn?*rBkvPIOwcm@f>yW43vG>I~3Jx31q|y(`fsz?MZ<{;`sP+k&WLA(PeDR_<q`BMrW_M>aWX_|NN=03WOg0n=PM8Mjrw!TmcsNur(l)a{x?%8*o3sH_-tTp&`>OTUq-y*M7@>dn6)lDqq#b_gC7tmA%CsvVGL8l7aw-k^upr0Hgq;02Hc~ZMEh`e@*qPb}TqvVK454pYo68n3NyMdx;LCaND)?_xG1>pdf*O;IPlEt}K(B7k}uv``?;&Kd)(>?_3=6v$l8qMLF26J+t=6u36x7vSv9dhST5Q{bAiyHbqyE(hm<(q)w3CCHT)-OQLrW503DaVgRIPxv*YLB2GZ3OPB`^<zUhOShv@VU$n;c?_EnCbFwmD<Z((&0vG#DJ;w-3=sHuWW`vlduB9KvMEv@J3P^>aZ<<|_{SEr)upb?K4~Os%UzF0jFTc+NNHI}?8QWLA$_Zc-ua#$XCIgSgXuHeBWs#?3a+b!2rk00l7m1N$Yxs)#bLDS@A?Ol<lxAEid6r$TsGlh?boAZGKf@Om%9?e3=X+VJu!1tK=!P=Hk#nXm)bA?$CLf){KT1-2%2K>YVyzZNHm+*mvJa#C*XrTX9+lw~f?z59yi|7pki@DQJ&3E!c9t|L%XrFSpQg<ScdFi;)|)IJSOEJ$Nv(|2pw#@Fq27zUPIEiDdqX>YbvLD5ZT_wY9?zCF5WbmG|M`8kEpHys$M>B+a+jUcyt@L>Mx(S1E!(z&n=iNFjI#{mJLiAQB}8j^MXFUpB*>mp&)ge)Md@!D;|$B(5gi$5+77@2AC8kZfz07NU7}whJd86A;5rQweeADy0fOwv=0qR!411QryKxV)I&&@gHRCv6jdg#*oL{j{4HMopT&-wZ{qfq`G8%K4=K?iuoUI-nqqSi8=@1Mzr2t5>zfc$CY)5}NP>ZuWYbXQx9AV#)TbrUBWn-7SP%ppi%bR;hZd$rOnkt2I4F$r`U+vWF)Rd`r1D9)bm)>njv6$$tkIbk9d-rSrb1(oLI6NK?isS)tKugkit`Af}hL4Dmgvg@i5P2Lh!~qEqQ5>a+Gz0-jFi_H_02u)=Sh#3Dm*l}1xwDOQ%I#AG4B4Qhx{ZMR-~7S~L(D)7mV}|NYQs~WaFFH2Egx>2W;IQ_<aZ3J3j8q#V&8{CyeW<sp^GudM?!6@8eJ#dhAI*mZ<&~q(>O>VX1p)eOeeo<_Nfcjs{!lrrhbWdz{DNBRh5?$3Q%XsI1ilKkRdi~>=zbDoF&&rVkQCyvii~_k5eIJi3&;Bu%9W+Xj8a{enUdE!I#kaC@5GQB}14P&kZQFIBL0$&eq|}tEqjdk1_Z(V^cloZ3ZIAWcfI2!>o-mxxyNxA<+3bsmdK2D-r3OlGe+<=tI^0wFYE4D-XUI<XG9+Zw<PNfDIaUG_1y&^RlJf>r{a$q8J>QaMtJ9nq}aEYGqa*0lKx=h3+lk9onmEcqxQ99b=G`y}%Wd#l3V^p|m)0**N6<P31JK@GEV{uF3=2z(y(A^!9&(F0c9J(vvZIiI65i_L|~eMf{kbU|ChC_5aoHC%0O03!ftoZ2x45J!J9!;=`h{0Ih$M)c`Yiv^x(O)nQbiJ4YO0f>d*nb>9acEh<1VRG{n}*QU_-EUz$>pOnq6Hd4sHc&C)QYP0I06HLapK(?sXf#izwi_$3)4eAovmbO)Hpl4W(a27wc_@k@jtkd1Mk-#Hod{j*Lu%-2)4U?C$SWz8}ihGCKMrhSEt~l+WGB91_f&vi(58%rCkYCkRKGC6we^T?sp{=24i(s&fyf26I<0*5!e?WZeZU%)$n;FbN>|=a5mm_o_^l&5#C-s%Nq3^t+qg5Q;Z?*`JtiL8WjoLqXFNrHxz<p<ZjhA;5r%3~)n2P1WCz^!FOLjlB*N@{8S!=L@EXp+`Ma+2(=R2qlSdyyGzG*Q<3Sx&*kTfR!rj2z&Wh~!YkbTC2D#`7WhF8^hi0bb$=4Gw;Jqp7P+G5ASB+W6tWVhW0K79WC`O+LvW1awRc%)m4PGcGvsU*URBGu|Q2FTYPK;y;Xfkm2!*oV-sF#p#<qb`k?lQ;fVyvQ%dh`|MdK!rLA9w<z2cj<Sia}c?yBGmxE2g>?p-uRo2c$nAj7b!*Z+QA1o!>&|1j&B1^a9w?grr|QK3MyYJVQW%&4vCS(+z4{`7j)OdLVii6JNH#(`4sVWW>*&Chsp|g0I{o(FpRdiQHcV4qx@Lt3@`-Qs4q;c2a?(9WoY~QVQOtqfmg?6&;TxE{3r&rkD_7t#aR>28vh9?7iBgzOYCiWqB(J9kM1Tx9N8DO_9~x0WN2~RDYOgx_qC4ICU;R?M)o>LM%ijMZXIZUT8hjLm`6wea7fJmU>lz$5cei?>*r4(0r1-mahXB!RDp4c%&9{>B#7va<_qiTciotPV`Az?1?Bv-_MCN)k4}U2U9lCWIgZ0;AsuM9W4EKLhiI|&b2M$#v=yXjCXTT<HXdmF?F*@aPfX|f=depbZ8Vk(eIal{j%2oRv$`WwYybuL2?AxxKwew`z#i#A-KzQjwPnCV2~d+$Js%+e306^ib5b!!B4&WABRT%m9MtD~aBvYr<Lm>C5K!b!$`a$3od#G{cBoOF%O98Gd%;=KAOA!fF6VQEb=6OjYZ~>q{%WshM#n**gbdh{g^#bT<o_TTS*3-TO|?#h5XFTd&k~5&!UD5{?HOrq7EQDMP;+mg0K|mDhfxtJ<b{6)zM7Q$hC6~DaO@%i>xI-B6axF7A9(Xl0?43MZEgl{+Q&9<zezK-uk$9%mf&o$h)P*^3!zN=WfWBbIirr^in&yrrk>PC=`leH;_Vwi$KvC0rink&XId8Eh2az7@`UdM2g-@Yey@Vej5^q$Use8+I+J@l`dffzh9U?E$>{w1P|XfV*JL<aL=^y#NIiu(Lqe*C-iz8V0M*iZTM(xDPFwvsM8J>yT-)^rB)z0(9jH~Lj-C-Kd=0~)3{sQfSU1)&glkXT7%oXB0;L~-`u81+_gwn=;~SAs*iWP-4bC6fWKf7`bVsvRxXoy_QfR21VqWfA{7eiTxP9Wn62U*DttSv`C`1CO^rD&fsT3lib;dAQT9u~2ubRP(Pfwh6G;<z4?usCwcOA~gp;RM;-4!q-V`Vo~Ofg_l38~k=SbR?!AX`%+3D@X%1ojTISkQzq3_S#fq0nxsDHyVv!Es62$Wtm3Tq9N_I%Rd$ln6_ZBcN*rpVZ*SkppFA!BL{RpfIw`r`hv^UC%v-D!D~4iu_eaH6+!s_nw=w?qR&+7czV};Z$i6#3LJPp$?hWW>jqeOJn!VA3LnYpp5;a-yb|WXqUXWD&G4rHl=T0I6&~UKP!rtA@)3rF?%6ocd~~sAkiiucW98gyy_%V^uQaFexFfwR**txsq!owOyQVM)lm8Tc@kxMJbbfuJx1bwK~g*s^~~IkY>=u%K2Bor)o4JncAt84R*0x<H*ZTjdUPrM-LWp1W#@j)#rHy17o$oJGtV{kgb33Q_-%TY74lq5-k^;a9lyFz2pPhYVL;ZBujaIi9zhLfL~k`&Rkuh2Ygd92&Y_BprVY)6q_I-8hN=)70(fbur*Vryb8b49w1^Nv;HUYiK!{r69o)uGAcc?y4!JKI@w*w0F++L?AdR9H``sSQ{{+|7;{<<*q$40>0Sb7nPM#{#R+hcPMmm=eA(mc`JtKzQac@o}bGIod2%R{DO)}|`;2W{=Mx;3dFk#XWUdoe5;t8VNwj$s`$c#UTI2kf*GG@%H)&Ozk%N@Y_W=i{JK<jIj2E`lq1nAN(h*Z4w5L_{!@o9m-=R>BSGtn?<j%bmmcAz58&2ZUhqyY>n?l3+PIpW12ZEQWEwxMJM>dBOhjoR)-7s#VJY)3-+EVY9oMEhQ4gD3eThT=sAQ*}Jwv1*8<AfY-+EdXDxp!6UgIyChY$ouup?{TU{p2^jv66z>f5I_@h!h$+^9W`8O@I?*f_W-m)N2A;dg8;g>Ee8Fj(aEl~`IM?ff&v6+DlwszoftzOPa*YAfIUm&DCW^XS#X!kw45u_vOuLd$^%f}cA^&CiAf}4+<>ll=y-ezRZZ&#Xe1**KH9dk83U1%yB~w7{8!E$Qxn!q?zfFK@uo|~Zi~!X+i8+0gE}2B*2q_u9G>tA98$(bX#e7D+a2MF{EtNrX}v%qjsM-3JmY`r3Ra5xlh9WlM_myEw9>~<!e^E>yeEm(yhj>kvx5kqtkZFlP6GE5fRl4fbaTL@>iBVG&mq!p=j|NJ_?VIpkXF=>2%PA5z=8>ku-aWpow%kS0k|W~4+z&5;@<#>+w-(0o%$nwrgZ)jUmG3IMm>k}{~>-Q`$|%?K>-cbw3-x196<8eBOy#514ZTn4q45v+=9lPI}vo@2(`TO^^jt(Thy!>AG1<7YG#Og0*S_+Yfu2ybZvKIwMjDQ@Z|sr3b5#<l&6VHmM7|1Cs5!lVfV$t2T?y<r8JC?6?$0Ehs!d}R~}EtBTX*WMf^kL-%HxEDl5+Q11)qqui~Sig?Ud62`zSEW!R^?847-tWIh!m@;N1(HN~ZJyv!<pK+P`|;}l7u*Y0Nt!^eD+1nR<_bdUl%9H<mVJ6@<jqv0$_grOf%jr#Zs_K>du!gudn6Yk;WGxUyKEDT4We?b3$pfeg{Fa#`}Nj)dlW@E!f>G^ULOqPJMCwXAzix=Y_b`j%T48g+r^E@tNLqE>NXD!k^8fxc~{MSD*^q%uQBLc42plxS<At!}Lz!A=PaLDY3oOk^Nn1m0oF>A*t>fnvVG9#0X-`%uNV;&G65;F8<ThH&7L_!H(7p6O@z}HP|;c;JZ-Iqm8+TeIkJ@(GAw6^1SrK4s3aIvsuGzt%4JQ7G2Sc#QBSNxV#tn^|NA{-4WlMVhJUmu%um6(IO?T+N~A?y)fKKFvTG%Ofri22YsW6+dYd#SCre1=^#w5II22@*z;1o1nE#%~<Ejj7gzU0Y~UYW<qOL0=JDWJ@(ZcI3SE7{Z`HF!)X}8}mVo5q?|EdSnrSv91L$KaAo@j`g1Gipxd574gh8(?fwp)-T45w5HwNXR*}NpXX>HDBDO-!O^#*#{dx7Dvk$I&@bJ}^f{SoZX2i&br@1D5=F%M*+@Z&Zz`rAdJ?|KM5*IWfy_om6>Ot^-Z@p>OFg;-X^{zzRl#;}Rx!_l_Ir<V(K-OKWFHfufg7Yf`tDpv8H6hhU@-gf1igP(7RbWTHy)bd3iymd@Nd;XJQB-G4oj_pd=O?(jG+B90#P0_^2=@n0o;sIJP-7-(&4zU8J*>Y2q#0<aO72qG6Uf(H=JU|BFk@8oNNzBQf9>%(lK9^0$@5|M+zIq(>&tRne}ub>UXuvc<`^~pM3>JL&dm_^Nz7~BI9uM>{7+v&tJA?b%mWUN+TrMMThl%&?GaFzvO?<qyo|g>EOCPd!({}TMSOI|M#GyfsJ1mq!ufr)~c>aQP`fQNS=NeHb3?}=$oIUOB}_3?3LR9Kvh^&Hk!{~Y&ja?>xSttQYBvZPzm*>MkEWxHRs+^nva1<di!OB2kJFU9emsK;)>baM*OCK<4AZKliIF!Wcn_ZtDtt;&i?pmjSEb^a>)r1p}-QYtK_hC;z}rQNZgtzES;iN1Uv~dKJ6GO73C>_rhJrll(cRWM=ta`t{hzhNN}KC(@nOb2)uNRAL~>P1cIN~z0;F<#(L~SCJE#r0cBS+GC$-N>{Y#Ypg8GOtZ^Q2JA13#z8zb+YZ7Edj!r<PzBkN^7vJu^{xBkR&BQ^HQTIma4z3dG)oU*nH&kj@6$R|mJVaOLQv7Hy*+x-L8Dcn+Lt6nalu^>$m$gNETu$$6=8u;QEp_?t1}lV<GMPb<V6t1zGO-%t7rTJcl8D@CYL_cj4&oJvV4~g&uST}xS;9uDdkI4tFm-CGA7tnK&H|{)V&_jSb|S(vi&JFK6+<5C;?+cGU>7<S<4WU(75fpCMw%(7ftVHE7)bSS-EV2Y8L7b1?*4)5%V4!ULvQ~m(`-iCoWg~g#T}j*i^&e6gA)5X8c^?<Y)Ok*GUD!t!@^ywJT&8iW~j!wgaDHjf+M8QjBw$z#fpMYu^xI%{0I<}`Sk{)Da<C}HDF!w)%2kwJ7ITFZyla5`J6V88)uZOXCp)qSoim@*nqx|srtgfIb~2(!I4C2XlnZv2nsuR&r8C?k?j2ISf~;F5X+n%^esinLXv9bybc7I7Ryx{vf2x1xhotW=2IUKO4zL)(B-E>s1E0=A2~qaXXhy4vEgR-1dV$Oy&Wg;=fIwJEWSNM2rAcum%WdF3dA)w*5nGQKhnqgFv6O<ygR>N6O)4BJQXUnD+E8+!(?`IjEhpJMl2fF=qIK&VY989BkfU+a&h^8xSx#6<bj|TC{+wRC~P|+I#{rMUDZ%e;Vq{G$<ST!bbRnrfh!mOMn%gDKsMz5OO+G(!#ot`=Bq)fHE3`A0M09Ai-z1;WN*m#qRTL73k;>T;14B2Zf%cpngSPK-iLUOU44Rnq?`?%B#7q4_*(;R`}&gabv>4*@x5?hD!nW&T8K9l2LRH-Wb7zX)!xEhHovn$wLZha>nbE6+HGY7=Y#hx1S&A0M8Vew+9uKLaSk2O(>V7`1WG9^%aIf`W+3N+#=;Xc=Yl?|YP-OplGu=!MaZ+XOhV6qzl<XCGu~{JpAr-^iH$IYvP#6GW21>PDQJ#5xSdzs#15Lj!*jGwPht`u;z)Ou!HXmUaM0xBD+|biRC{+eD;rfnY(+@J#PX(`#5`Bz!@6UTSt4~Xn9+44?Q4ARE8XlD;>mUF=(U#{H5e@fGPWGPctb1ly#8%-eP@@7BozUTUn*g6x@AY~dpc<$<g&CHa7||PfWzxRq1YbqgpPsob0A8t;M9Rp9$n8NZ2r<6=)MWrInt&tfXpaC9KbDRj%mZiVL2Ly7U$Fvch`SX<*R7oQJWzTQ-~hMxuTUdQAHR`VdV6=o7!RLG^E!OX(;2y5aoS^|8aOjstoFEKRA@TzZ<s!XgDr9_6YxQzoFQOK1~PFY>N90@%;u&f@V?MbZFR5N;f>(0NNM{b&k$k(}#~f%s5LGx?p5>s^pd+P5A|8PKLA(k~KekL{<TrAE776i{{LQMxm1}x?zUefIj=BnT!5T@wX19UKrZihF1zQ9+x>}r7F{K2VkZY?~f}22j~DPONsm34iv|?N~<?*YSwmr6~lTeK5kUra->GlAex>KWM=d+p)v;i`y*`2d;`n`VqJ&{ABd0;PhEJ^#%D_J1J=A#J8+5a+aFxkOgHkJ#8hJH2F<G?_r^k%Fo4TzNKvi!#+a<d8O|llj_7e2*vY`Le?wFf#KWwJGt6L_$JsmwPcIBoY-EL-+Y!Ub+q2}L^4aC)bu=sX4d*>U2vKC(73h5d53>a4?W8=B(5{@wT=5Yp1>8m9zV!0-!jSA;wG2qQHe?(H>#T8>R8??rcoFx|C$u4?;s++DLkqIJ0?nt+*(NDv6}vngjBBk%SK7-sL8Zjd+hs&D!bBnf<)Z#2n{GmcO*?=hS@^Pj)vCXKQ(>M`R{#--WyLY$qMTnDTzJVM7C`@(Xv764xAKB}&SspcxUVJl2H)U9m4N$PJX?J$wMxgPDuRZ_z0PifTI-2R%7#r_2ayhh!Gvi0Z#l2t(1s8X@RaVLI|t(aKBzfDdrL$H@%*F4l>0Bq6gZh9UNT%4y{m!rPQbDrA(@==C_9d!Z}4ZgQ5(c=@zP4kW#+-o*;f#S?P)t1^-acEZPgyeYJ^Tv(Qg{@cM=Y`3)%_LpgQy$D6M{0T#vUd1_dgpuam?He$fTw#0o_RQ5$FfURPy<dh-C+4*dMg0Td6SXbO%W!2;1}H_V+sZ+f?L@6Qxa2Q!9j2bu3VEc|mTNuLe@?Fy6gVW2)UoQo?syX|J?u@z}qKB)>8vG2CR;=@kcE=<nY{i?&*St<Yixwi7^Ob+erWwRvsDq&m#)iPoS9)2qB|D^Japdibo7YYa;{M8{83Y$rvXKAwU>Ypr0JY<g|%XjQEz6sgoe$o)!ulFml4-XESpdw0GXO_M*47ARY#!Nm(#1H7Lp(4CZ0s3e4`;D2khrFUK1ML|n)nUcJvQgjOLmKKEID;#stM7hDa}f&2NDInQxn}k5HWXHa4m{v^N{#G<x;<egOo69<x?{|#|Hp=?$Va8ho(wTlmbcq^FC1!*H_~XEt>c<Sp~7LZZ4g=utv)^&8-}T$?YPMc0I8Ssv})LJ`eN#y=)(ORCTZ#gVyUi2i1@XYxCzt_t_(oF;7Gpu9;%PWdTR8tk%@coYr}~WeII?bJC-|WiG|E#lAB88NYE(6P3^4!wM%YaL}WuQiBSqFdfXQ>*$Xfvs~nPs^$75j<Gqmm!ezy(Jk^w<%dsl!Up0p;;|rJ>x4#IUXk~}SSSs>BCwfU@Bzr&{GR^$wt2NrnmsBc0tN5lzMvME)vblsx53ae>j1p1_2*JH_GlVCQVOEqWh0z6LCuC3H1{g(_-!!@7PxOX!-Hn3H&UDXc@UTD&l2dQkJEb*gPaGm(R&xD95&!9bEz%Y`3YY5S&~77JlptC#c>Q=GZ0qW9j92krIn;ZS^RY{>9rH->d_%V&i}}QK$@8QF>ULT~yjR)=M_M;-FJfH@E}6?<B+#15V!K3`oPfH>gX*j%sA1ra<+L(>`_eBhF^INcLym3PII@<87@mo=9{X!1BlHN>?djAg5xHj~2yo&AF6x~bLlZbfoP_J2aH?auJiOM=Q6l2xfT=q@Tpf=uk>IGgse?;jZYtJYSG)k86DpWEE7pTO8ht%TMViP0x^1w0G+-kth;eEzdb@?v-oTK2?no6T4$qIyo`TV1W`8U;3x?}<0^OR<0R#KM7-(Kd-Rvu}-~gLMGzbkr1EPu&E(uz(0XX@QaquJunA^}yL@>+j9;j9j=TiggxDc`7Dfbr-#+JunY9Qf;58MX@QotxJ>H@MUEej}T$b&=6mJ~k)hX*7gGLLt%Um}02__K)9sbh`P`fQ2%dRFBw{l6K&ebyWAi^_&noBo?;P0_fnj26cb!s)g2FP{q;ZvR=>2yx#+-ejhWtQUDJgYNF75dST%7wYKtK8)h~DjcMUvKW=yFVo`k+x4nuABQK#wuVC@+HM<#l%EvHdzg;KgEcotj7dBcMW18*4~wB(iBMra%T`KY>Zi`MsN48W0A4FxHmX7Df}TTo_d-^NIclO2Pt78Mr~2xt02Hileoq-E)%LiR^W>ww)HOs9bA6JVNXl=M&qBj9Z5Z2dfpqb>Tceuq&3KWqf&9M-U_ra7q1)#A|HxjXlXoo%U2%!9k=+?S&KCeu(tyOCIIEH2p}zSEpgEyct~r1GihW^D8YY?eM^vN{9RTEc9kCBIMEGJ(4^xukw9>5(cFH_p%^3UQ3NW<yWqG|0%mz1Kvo$K5z1a@MQI>pC#y=JeAdfJ|Xfmxi<M4fNwLy(c#<i?9jY612un8B257)>2z_OY0ZJSNr>Lk_E9tkvJ!X0pv*+Ht3cN+IJ%fa&7?6wcxR;moOn;eVKpzVZ^i;}Bs{3MrBqrL1J{*~ty-N<QQ?K}r_FA4{$yEBPoD-Dgb08T*UaBqOmBgz!{6aQ`K>t-%}5zCcaB*>T&E(CfHZitbG)PYFm8S9P}>wNgSWk`y2@@@cc(5ap?IRr1%(`n9+4LRQll>+^>w`w{JX{5rI@s6PP;8#wqxTp~96bUL<IwD{CBvk4C4m^QX!&5A?rt*254zM0Y4A`-=*96%}C?>7azJMf|{B3-q32_<xi^$yWj$5Q4Iv;Cx0tGnM4+vgYY{V4SmhDR#2qxeVLuz141yqQ{6`_(&+w#5QNy*>dM6@v${a^uVjQn*^?oiE9OBb?mpfd$8i3=3}9?kg@ZfgP<46<Q<H*jAbp%F1C;butNfFKQQn|jUFSs`V@;(^W7QX%9j3RayM!Q*K)5G_g<?{o`pP2WOM0h%7Fk!D#M#rFRwm3=`!!&Nt#&1dvz)CPR+3KLEsep&TnD6t<ST3#a_pp(e~B_jckFGj)@x{5cFIXRzOMp&rx>w}{$e4HQ!+Xmc6*I>!ED|)?Pt%rh&mRDHmOOP61Q-U|_55i-&JVnl|S>xcNF?d0@-|gW*b(W3Z0MJ3YVc`lDp3su&>S9d`-nb|~=3{soyFh{0zGpB%;*R4D_X+-*-C?(o*<x<-vvLY`3;184Iq6NYw^)PjVlRZQS+*I-|5>RKFJ!dYWD&&}LwXuIuYY;zF~%J~Q5dFony>xOik{@B<C){b`=2yin2b)&Xy4mSiLhL<5M=_jEoZ%(wmu*?Kt!tp6-eUueChs!ph9Yz_$+cLE-ZJ12-(Xw@r2C^yA*mH8ZIB<yGuneFQMqDbnNwL*am-a2iNh3nyF2H&%zy@NyTLQp1ypStZp2@N&!};FBXUA6|wo%Hc%>m@<M4yukf|Zr`#j>H+m*R%wgbUTlbQ)OIEwLQHmS&kV1Y5@2m1T`eyZmL*?1RT2Bw<kRQ{*eP1hk@31+F*z{}^po<2=%a91yuu9q_frLDF(DE>sMyUtfLR`$jlhb>r?>+Kml{{+-`p_eEMgV|l^vh4C<H_@EJaW)Hv(x*eKN~qpytFwHE?sLO-r<${&NE-wY<*6h4XSLDf0<ZpCPt1qlZR#)F73`^wQ1Z~be}tYNEx=fwslE@TfNxlaQ%7p&Z%k7+&qNi;o0Psu~-m8EGEHrNPDnp3l3LmvG9y3BO`#t1jR$p+?(C`xn5CFj2jWB!_LdirGBbCz9hC&4YVa$ijp&O5jOkSN#B%{7UJ3iIS9QQqfGS0*eZ&A$Is#_-SaMla*(WUF|gjXg1FE{G|*?UMum|vo5ib21vIf~dh*r+e0u7l28A|$^dLV&nK*a=C6er)Lk4j(U<9<6s(SCn;3@-a4(N+oAf*iu#hlS1Tfs@HXzZfENzWA)WBbp4YcK6ip4)l77wX0-lk@h$xH@qy+a6*T8N{swvrBjgEGR%L3S5xBgh9=|iFo{i0ZNDr<|}dtPkgt>;*vszUMPjK|Ha4MO}k7U!t;1#_skdHhbpI51+Tdw+R$Il_+Vo7c(y=5d#5lp;t5B}u~J>tSGrl9pE5MzSMN`G!)%oYUa%UL+%dyYfL2bCWNmPq^rs?e)XKR{Sws#<OLrYKu2v^#&Ev2RG0w2S5>f)HN<k_x$=o5Kg!T3^J#7P$R9z!6`TO8^JsV;F2c2CvmOToQ`Q^hF=ZHWJmYTDZib^~O8i$&W$XXge$U6W6G~mRcgM1Dm7Ra4xn>Y+%e7xCLc>^~G(z^OpOziYRdZeC3F-SaogeaSeNd$c}>XxrwDH~s+bugEXj4)^jnK=L&g2z0#;&}Lhy7qFORgs#QDoEPkVKr|e-raUTGg<bOPAF^>BjM!1Zdtw!!!Ui=qW8w5*wY0**y_~;+k5)?%^ir@<U6}hg?QWz%}d)bHF}*cT;#|w;y$xp1=576`_3P`NVAQmrX3c8<mkajsTRSu6~j>6hLb0aRO(eDMOr`*J=T$4fy2B{{-W}vfhoG9JbztgcchriRisoyYEEY^6jLc-)U$PcGWEoyA2ZZKX$~mQVsH_7xw8qSctOi)FhgSFg|^4T-patE%n&hUbm9kWS|W7PqV-41WhTBqxIzc78u^fJRvi*l>Hdv~T_pOef>eP72*~{KEJJCeH{}~cF?LC-9H`3>1z5%avr}NwTKWvNv|e+;dVnkBT}N!jDE68&hy%P)HiKs+F<g=={kRa}UKd$&%*$pHkDAkj@W>yAnP|6TKJQ|So-2u+j-m{Mqkh0&P=Z!3k~MtnV%E9+z89k;9Cu}M65Pd)nIB`Cei~KIDkbbX@a4k7kfqV+3r$Qmk#qYoqR~}ki2J&99JeQYi{_gz3vbVtsQ6i`ue83(VK~b(@ekS`5H?qw7m^}ro%bNSwx=34T-3U%uAwvsZkHZ1#^;2LRy5x3Q^5>zceJJnmv9pdJ>e%mv;j_!$QgX(Zv(!Sagg}zl&4QQv&SgO)XjdxA=@O7x?+<MBO!4Yj99v%ORvGKXXEc$N#}yan73Cu+aLi^C2~deo=DqX`T_|IWSsQzEXI#Lxu|Dr+tuSG?e-=NGzsm8hz@xPefV2~f^wD^*FpLFB_?@L>NQyS_ca}v5panU9z1F<fr&8Q;D?;>9l(|ySWsOl1Quc6X&^DM0PUI&&wJNKcUj^41P)h#VT)ph{}Xfa!2+y76<{MW*#|LXG{ZAPx<mfshyLoSj1oD}Me+rIJk~-Gp#at&ZdfnslE-ode++4t?n61k%NAY2POl!v?RFuP{;%1i)_gViip}t&!XgNOBakPeX{`2n&u9{w`L{R-V7ljV*VmL1J|)JY!=2K^8MB^f2F-lIzTfkdc4p{BolJg8$=RDSw7nXnOM|NRzY3;`GC2WzTTeLcYhq1NU%U1Nq{x1nxD#NdI0(O3mtouRxybnoQF23IKohMJG&4RGMU+vjX+yH+FA`iOUb*A~Kpo&&&F7d960)Qv(2)>v!I*5^UKiHGfh1`5Df=7rP1@4bu(pUg7-~KKJJ3|{oD}vm-S%D0`ep_Uqq-F^WpaP-#LIZ`*xM`6Z1yS9(UMmO1Je|JH;ebsfYEQUGD}^sUUB&L*z11*c;_G3VEWSOU2)2`iYVjbarNv#Mb3&9vVK(e%1bnOo*dl!<P`)N3sk+K#XV?1uEF1{sRz4!ryyy#MR`itefr7k&nw;yTdgI&vJEJpsiz(%v{KsP)f1pv#b7Ca{#=Avl)69fHhdk+_n#@SURXQi>(8A?;!R?`(L4_tk=I5~n=f{yNT-aFpjotUwD3&=pxknY-@oQu2QuK8cY)fTLb7}@VY0c0x|#~WgzV^2p{4T))F+P<QQV_M5UY}oMBghCn<CjwOZFb9<oyZhY3xyy!o1i49`*K+ZAS`CYuizD8i9pFueO$=N*&|LXBEEdaDx6TwN+^lYtWufYzTO+N@0ojYD60oR?m^<{5?qmhL01Z2Phm~@)jcUJ(IU~a|f3prr@|Tk&C0K!NC&eCDHD|s?aI||0~cHgx8W($(ut)xPHF@;dY@y@NUNn96JXN1`tdF*Y^ii>NTIZJ(3}wdZ)i=i5z8USNy6FqKwtzN7ddjXg11&|M3uSV$FGyl_N}ww1s4egIxI2jISx*DNU<w_eowN58j+fd&0edjum9V;yI9fa?R_0zD?-W-HR23-L6^%IxGmy2Gi&{ijGN4LuogDPo)J_xfG>)M@>AaLxRR=VhorQG$Y~(jX-*<n0YHRi@%CQ7{5@KTuLYn;pg`Wep$zLGlA4l%+k-+Lhn$Grv<1Vb(Vy(&v2@Y^Tc8t9(?GI$<^784Mh;OMGS#ypc{`zQA^7mhj&8;UBcUhJQ~vsZT>v$v%@Ifg5_SXa`au>6E#TRr<2$%yYQ|A*HEbE=1%P$<AvOvf2lxM`1}0!j5UhyQ{zi5R!qg~-VQ`g$J=C*!S>WJ*A-DoPUqJH4LVN$wIS6uWi;ae)y|@95n|K};;6@pbtP&MpEmatb)Jl`o2Rk|EFMrFk7b*OT3>U_y3*D0^SqP&TzARUH-oeTH=rSGl1IDVOSOy=gu8&oou@$I_Do)3)~;Y0$xBzf-G5>7np!?0Ad%>wGT@`eI3W4d#*P$1^BU!Gp^-^8l~4=8DpiDwK=^|bFr^Z7xPgWM8g*Jk-eK@^<mCCp4GH4$mLTY}hCs3<$)`&z<y$qwj`k=lZP5T$r}VY$9MB?5Q=6^{6C<OFYBqEYW1r+#0fvypgb(rS9|+j+K@Lg4MGGZkoMpP_qEALH`+A*{oFVt&E<1{H`h=xd%(uUt#u!CTzpP#*E5boeJ-Rm$>tf&;6QNX7iyzpxvP~AWu-UEGnaV>oJcW)0NlfhOy_5|Sh{g2XHjw3j$<O~jHx`~ishRu$Zxvs^AIm;XK;U9Ia@!H%8@+8HKW)lhzOLv2IZFD^QlD&7o5lkd*a|DSB<Bp{aqv_ODWc2e&CAhI4&2vMR{uN;<GGo1@v6bSd5<Hb%t!rOG2m{%349=6{{R&Povy*l%C`wzYSx9i`cB1FkcFjhoF}>vXhXkBS(ve*G+pS#Yfo`FvfaQ&w8*FEt|)<fFSS3d;OYbz6(TNf!_PL1M!4n;QD7IJ_RXu;0lh?GUCe~fEnIAr9go#*PUgDIoxefZsUr#VPd$PbZ1|bH`8DjvT%HXqKSv;sRJ?*qgs0MA?Ap(&O)l{R>SVM2n-^NHs=f#q&xgXY14r&^3pTnV1y0#&;r`VV{DvOZ*<-<M9G+mg{7YFCn!@t97*HI};8&u74RT^aGfK=-tm5gN>E4GCb%wW%(*m_z7gobG_KL)C(46Uwf&3@r@f{t&GvO8>hZ1x!Yb2>M7oWm2?r4~%F2zD!%7DzK`Rn0}C}r97ZZOpE%LGS>d6i+UsK6C$Zvonfs2D$>6cy!C^A>**zXHHK_bR|YL*`d#)S)f#5C5qdw3LC%HQc-$J<LO^f(A~xDJdz5<kLz{0SVxBcpa>lqh?P5kpW}@&C0-B4ty9<6;)y+fRL2X6|zJ)J|w*m$Z)*3B4_{V{^2Sg|FQPC=*R#AnF3f?JP$mkv-dUi=a#+MsJz);@4Ua2`}Q}nHGI<{I4~R$C=l88u4U`?zRwUh_whW}aU%!DL-kJfZT)Q9=_coIuk-1*cHO*jQ?K!6dNo)_jL2vv0VWR;oedEYiR$KFH*BrjzwP;B>%TjHt3E#CZ^yi^?aZm{o1f_!O~TNkncm-OGi&S3dFsp)ukmT)RmH|MnRyHcADj-%M~Ds-kV)?T;<s*`cet3_*R0yw-99p3W3KCt=jVx;x&O|~*S@!S8_ljp1v6|A$Rxn&fNVOxyqSo&_v-8ajp%>wiix|rtH_!Y|60F#c4NA)+W*>}ugH=+eOViOW>0U!WYB<Wxv)T+>tda--i&P4GEcmliauDmHm)#NrJ4es-O2gb9>4K7MZSid`>Dvy<M^A%nUCAr=5piHMd{z~WzNG)<lXF&&}KvA{mgT3|B3jByXlK*j3o}o0U<1p%K}lUlsYhWU8n#@goe|ZSWGKa)jnbdSj+`8F+ssrDzz}G4ooJ1S-E6pMpc<CV1ZyQKf10L85z5ke=tF^w$P`&%ok!@=-`wkW@bipe^nfNi;Y=v;cc1MuMs8>6T7IE@3N!hM8(4426mPOA38ud9FPqO5gJhgq6Vyq9kYFF<T(;?E~?rHahXPoqY*m_f)pOd(@e}trCeQJu4^X|(qzJQpsMR4jTp)DsF0Of0KgcHE|O`wm}uLtJ$P7U4KtCYZgkmxPHe;%qXRq4J<0N*Xb6FY2_6oP+~8OdPo)5f44WvuVX|OJ3>&kmm}@eZT_O`{#G1Wusg)_Usz4Lo#41phNI)so<)ZS!<3i;^wOn_I$rOsI0P!hRBqE*xLLk;?0tfJTRCqof05Vbn@LZmYt3*hJDx?hC4!j<gNQ#S5rdk357Ta`gOGFz)G+V>J1{M*CcY~WxwAVGhkC~TI7ie7D;A2rzU`oQs_X7naCnzA1yBta=`Fy)$Dqz^o=5~4zN<sQX0e52n!ADY_A?75-QshJd3Z+inm)YB51rQ}Coq@@S2@uZa0+VB*h3_ikbUc`Zx{gO@B85oooi9u*Kscd7((U*sX7X`Y)`G=|cFnkg^P#%y7_0{=A}HPR@dOPre#_mu7K~98z>q;vl7XUZpg=%iF^zCix=d|vZP;ErF@0Ot|D5j-_4^x@v%4)`<ELY5#(hj)%}h@9Yn<E7y(c{FGa2#Uf46CV)4tQYPJG<VmVL*mN%eDk-=bn`c-gq>`IwvC&>8j3x$n%&-@AtnJeN!@mx#><$KzrwHTJ4--nYhbl8bxEhxq#kVo8zrot$l1)46@~d2!zvZ>l$Mtp9OQJ%8uk+3>Yh6%(@r#QvHwTg&#|&J!LMq?Bufl)|b@1ed9VnV6=})K+!rT$A;IEYnh>Ew7qqb^XaE6jkNzu8eA0-%Nv?naUIw8!l=j>mQ{Fg)lzdSWHx~6%|Y+lfsxY&CxP@8mGCg++dnZW1*~gQbZo8ctj|QqJg3?AE8i*kcnNGMPehQ6rqt37Ei~5Ktx9e)k!gcI#0@#j*TY1JS8v}js#bw0l}&dMh7FqoAqIu5G#Zo^DtmtFc%z;bxl}VBkE!$k%yVMD$aPeFfv3L&gOb`^6~)Dz_>0H6c5AevP5jUE*X}0w_KYAHX)e2Uh5k1;g+UZOf8?Tld5xp*X0QTF&1T6kt;wTk<x2pY^zsdXKQl+_o0Q+%R39LwD>X_(G|K*T<ewxj0<ChI#HoCTPu^ba=}(E5%uBZ!?`{cUNBHTu2l=sLPUnma%+>oC^SM@iTm<rEfp&<5*?};MP=B?<de~qD2k#e3M2#vMYUWcI*jx&kw_sWjZNLeoRGPx;V2p#8unm>1QKz~<fdiFR*j1?-Wt~oHzo&(O^anzgj6e4a2BD%kIblKxB0Om5&!@K0YL)8PyiSj4hg98crcnpL68da1EeB~7mJT1)F>T~LNsF>p@tx1U;qGM1Q-Ab0CS2tc41(~1PfA<8v!iP<@g+Lp3R}k{=LEf-&~<kW0+<0rTwoebxxnrc^~(&W9{ncpSXTkfkp$Wr7EdsU<IYVDgCq|Bn?`l7}KhpVf_;9?!Dy4<lY;D=nh>5S7psHLDWl9Z7E%HKhA!&JOQgmgjVY!ZBTk%+NaL#X)zN!?8|q+Ez;|?Aap#ZJ(wV{dRPd}whN8b2o9HR&&Y+y!IE~<a0Ie}m5*IpBxQ#1F5RBD6Rh$UzN|>vE~G~=&6OGYyuf=Q)6RwC7jbHN>=%-}5w2!PgNv2_t2S3%(Gc!=cl?cp&@^F=%dV{yif)Yyf&RoaJDHv=lrTy#0I4Woo!M2-9JYM4GTe!l*>{4MoLv?;uFgd6)-s+j!$hytM;`J&_V??>D9fcc5@O30p-3p*)!*O%L^|DPPil=N{F{Ua+hS#YRrm|uQB(w<(g0B)jr1y^OFECv=MqsDmXh)YFV+`7FF7*)!VgUhO43U2;V0R<n=HoM#X<qR78p!mMHvdkVewmf6$?E7rT-fcM4%WT{+Qi{;v(I2Rp%mor*EYXOO+<3GhZ@fS_Kr?Xyl;dtu{Yh(JCK9rTZ-cCtS1cnEYmzup?Ypc$A7BN0vsZWFNvvn7adk8#aoJ+;_FO<QrEKNNG5Ve_Lf`96+(>*BUNiyq*ahI)p*CQmDM_cHje|Eegmzcn7$4^9QB?z~hVc$QIV35799<DR983IA)xPBRF7wx+K%@MvW=CMdV|8z^MUFH~TnGuUv3{RiyAK<ExzP34`l-_HW7|PLz5wB3Fi5z6Bur!Kx7dLou#W%zmx^jhk|12FD@=;s*_~mVXWQMl+*y5D~;pYJW8mqb`U!9axv|#1LQ^G+<e9JY%ot(;WoY%FR6+h$l=glp%!$eFk-lQEN>o{$V?uFFF0qCNgE(!aJ7)n3``JIDX5J661~IT)+km$$2$w%f=1v7b1iY;m$UbLJEt@-JH}C0U0Rb@5;O+lwljNX|Zl?(*o|7>{rPgbX1v)L}>U+%Wiq+8`jOL<D6OXEDdv5-PaBRa|w+XmGx@mNlU+=BFQE4W)-<P#n1s*HUcM7(v!Xy<I)_si|ioMA-i1=#gK<_Yb;-569=V!v6nWTD4#puzB-Pv*A%@fvIg{o7Y+zHvnyFU*nE9;4UuAmQ)1WgUUlv=`OzI{7hL9Xdc`688aUq>_m)OmAPQ)+6$)zgR{EZay<g1R2KG1hs&Di^rLZd&P0bBX9|*I#6OR89MZ#o|x}%a%v9XI9v6i!aR^Snq4u_cKfzO9?O3}cyhZqVsa2OD|o?pl=Ke{<$)RC_|L@}Dukb)Y;%(RyYte-v!--1Ed<n-pvE~A@j7a<J9lm^-wVFz2-=x$rjKJ*Pju4<1k`UTUVoSr!xjPZ!-OV4nG4gH_g&n<Wm^ij-p%$)_-Dfo4k@yT~myrT`aQTWYNktvezAx|FuiPT>97zttpZEyT_dj&+*k&g+x?P7m8*a)_!6;bb7DnFHzime+u^EK@gg6KdJ<@415@t6f=U<bI5WU*n(APo=7@VfKoUPv){hPla8*7onF4S8%mZ+gD==p#{1O*%#j*=90M5*xJKuAyd+CXfMX4$Kkr2VFazsr+9u4GhXCfJ;O2Ts3+@cbko)h%JsquD9qk)EuHcvGgBz1{lt(K-7d+u8M47J)4N9pnSgC1p<QqQWy#h9FL_i9Ds^I)%}82Bm)xcNdi(uTV-o>sHpSRDRL~tpj}jh%19My2oWf9<ouJk)*6~!z!&sBWy~ML@6SSz-m+-5!09f3h6B1ALz0b{;4U^hQIJLs&-OpM_>DW){onGSZ-Uoz=d277_&fp(Mjgkr7m_T{Dk*2TlegQMg4*j=dt1xy1d7{v40k(4@aW#mSV8To7kQ@hT<F4_@QgOcA__ea{2Q1H&2p4FGEj}i<lwsj<U`S+nhEr$%;n*&_Ce6uOY$zwV&r;#r$t-RS!xg4+73%$AQsx)M7~CVmJ|x2*_BAmo+CXz8<UNp5u658*p`VqaTr~0uxiBU<ZyoC&aMF8#pny<RfZ7$9%#(^^~ZIg8p|ge44#=>nOUZU&H;^T8Ihqz&Pd5!M^Jao73E{1eGJhYb&>MRJCHr|iyqjF4a9d3>@ajS^q_a#`$DfW0qY`2B4{#^Sr)HT7BK)Xc`%X#<Hz=WsLC<8JAa$3A!zIiF_Jdc5KO%ZqTrs_(p;l9lV+{KrRcx+gPFC3Xcmq~3rE5VvUi0ST!LuguMg?F(+D?%BAYPQsFDbEei@?+-M8%4;Q8%wg86Q))p&R|k}?#qXAYg0r>93cM4FK`00FQ^$Eqv~?({Dsr8IGWg!KJ`ePeMYd4c)~8?N`hz%@Q&G|VVt7m3K>FoV`4gg-=`0oMP9<2FO*@R?aCukklRynr(z7=@IXc-}%z*`tO6Xj^pIV{3X7I;hQD$Qi|6j<H}-Wr|{oyg;1N${&2IA1HR+@ZguKx;3qHg@Pm5T5+mdbK2RQRX=)Yu+)IWV9oG#QJ0ce7U9}j$W6h07`o~x26Q5%=~>3AsP3*FQCX?d8yV?r6fKq3{kx17MMKiZEa7#wB!R+UNO|)_+|Trl`@Q$D(c)$1AuUabtNsV(M!#CW_eA8`d1)ckGC#GIF2NdCw4${EJOJb)M{Dz5P3>CZ?s+F$UJNNV?w|nIY(b`;Hik-?%g6S_vI>;!;V3Vz#=pEGDX69tEw<&3Qw+upTwRtY#BRyka1f1qfk?m-4ZRfIUPAkvpsa0f7(;p1AA*P84Nsx{Y6l>}E#6srT-4&73EF=q1yWdR))D?|PH{+{CyMF-`a_L6(8I^^=bG9DFPy^IoM?Fc2h?21^GQp0tw<}+_A`t12_nJLP(j<>&8l=g<(Ax&m#)bsniEmD))ri`<Iv5WoRZ_TOV=~luNo#gK4Dj~f1p}PK&-Wj0@*8sE98as368g>_3~@Jw&=+VEHl#>K}3L4!}AAccwo*^T$5h_nJE_-eo+T>11^cM20G>p8Eg;WT$}n%-nfLiSj^#`Txhc+Y{enzI;&<W58eW^IL8s0HFJ;LnXH|v=IvoB!N?4`idi9^cw%Fa`F#r<fE<&N0qweFLKabOiqeP!Fj$un*l3BPH;c{w_(#2bmtlEbj)#RGp+KH4oQqky1#uE0I`-x{w!vopDMfOhqQMY+f+B{NQk+zTWz%4)6$*H4+e~NF-8HaWsrNUCLP%#!Gso1TRZzqXHEWktTfEI$V&S+<{~u$4Gk2;_6CSK4LJ5pm>BS;+o(L+w-=yq@@oq|Yc#jKXI{VpTsf*t|mwrO=+A8{&gK36v!w&Lvn@7I9hzs$&WgY1?v%Y24_VKGTT_!=UZlom1Y#^|!nOOjhO`bBM31U|o>qNiaQjZxg8_;_q3`XLYBu;6OI96E>k#9N7|4yFHJ|u8>NiOwWxE*G*#iMrHF<<8ll+=w`aqX#C{-c!76s6=Gm59U3!9{KT<v1Pz+7si14of{%Q<Cy!^E}aU<9X@+idoiPkd0==xgl5i9x_OQu}3f|0*X;rM*$x17z09g+4n@_Q*7gd%Qr(8lPpLpQ^aZmrA)*GhM4Q?&A{ziw`*f5kRW~m&cDSpk|Z2>d`^N!Aaeu%U|Wjcg)<!8u(?Cown-^4*f<I643R5EJ(A)UV6$13F!-8EAkM+~7lrMH&-k%Jz!-H3ZXlG>g7_P8g?LzzZkX>_Hnu$e&D+Qv=~i0r&P&f6#~{Me9YV-NMU!x@r;QXJ6HjMDbv@drT~JOm8%)RClch>Rq0I^IKGn1B?Jzr{Q96aM4CA#xD<&HKGljD_K~>~NQJE_kRcUEy?NI-36w*TEt8$<g_csj*dG*ad#QUWbgMMl$sRm<VV6$vR<HSJ|<*3p>kNG~v1*)y&5sT1O<^h?5n<iU0{jS6u3_R<g?&9WqG%SF+mdccK!tXtw2w8!sqVjXYtHA++GxBx>){l4TvNDaz#-L5KRv~(*gu+gjAjJ0J!%eh+*i7YffR~8?S}&5H<CZh-Xw6djk{d4qutAYx<?|Q?92^s{MaQ-{7~iRSaAlbTs%R7BeeCrk{w2-T1D?E8P1%9gL2kL6xf_G+%7KUUg8*w?xqMr{l;F$+Lj<^N_yOJ#0fKAwfTnea?L^qs;IvUNZ+N&juOaUb1+Y}VK>;-$4Q?jpXG<(}@W2I?S5ZF_a!3fhwj^<DWq_jdF_|7DhS6}vs4WOhpPZ523e>O-g=gIf%U`eq*=N6B&LZlWf@two=5b+;jKZy5d%ngHY3+g4@c2Am&+ID3*#SA=W*};SpTYC5HJ><)gOLPFQc$ztfd256_Gu}T1sNB?fwf^Q=Gtv;5IY}uY2WHIwna>k!beAh_+Q(WHY>gYlQ988yfwk(ERsv~tDY<+C`x=kLt2gknU&KXlyrI41gxRJj=5%`CG?MIJ+&XN1sx?)G=R>vF>1E1S{IIc8E)rb`mwkslE&=X<c*r!GH{#$jhQhLM<E-I!b5Z#xp@$``!rpB^~!+e0)ph?(wm0$U<p8i@V|uKJ^YY9DErt4+BrQK;zDFk@?A6;ukoQWJ}*Gps@v;OC)eD^O?W|8W<ItATsS2e>4`wu^AyU1sM#3ndqGQB46=*Mj|qqSv|zL!Z=PmHk(U$${rq@TfM-8qoRV{{6Zi5^?Vkh`BgC(=JQo0Y;Ot<#=vum4g%i7Fq!I}fXYai$x>dOs-_w7f6S(i6HFv>2x^Sw%5Pgr3IDi)M9k$2rm8hfgzU2cg0Ek@T!Ya~1$E`_T8<yNw_)xNF?@Geb|7-&E&4Uc<C^xGsXo3+;96Z2o>MH3vGLy!sMwk8Y`F@K5+$AuaE==uel)Z)?T`xEN!ji&3dvTq*Ot~P^n@xLINk9$$s$F^RSmD*QndQS0JI9ecT2da`E5^rKIZlFxt7%PPQ^*G)bJ_X`%qOs4dC0;!PoMZa+cv#fUHC+>Fd%*grHdz94QP)TpK~t@qnCN+A#i(0Qxk6lHIPvMMM9=p%IQed0oa|}xVfEXViNFW-b7YK=v(hycT6QUsqqPG52A`g9#B!(rW+;`SYP|zyT#2<I~b!+J(u-hhYm2GczWBoboj^TCEQ;Jgv}t8Ug<omN1@+nusS;R0%(EFB__Ze3@``Rj_=O{1d%i?Elux!m-_hd*|#lz#No0p0H-Eby<IH;n*%ikd<oA`uH;vWQb{g+bWy$?SV)&^ot+B*&8v+KGDuCAN^%Cy0leeTOLh;c5(6b7W&O=v;tZ2D31k2FupsuK-+i{~-)@iPi!46CULN*;grx>K(iBydh4wJ`YQewqBK8G~Mn%C#mP;#FvaLsvxXm~)Su&~OD2uTW+$7aBy^LT+<NuXqPN1x=_EeRFfg#OyYp~?0{9T+?2`}Ch#xtgiXBJ5yFWSS+iFXGUSegt`r3dlZdO5>cEJ8W`_Wq~e<=VK6Fw1_dI+?NJ>0rmC$vm5)rA4EJInnQ(gyOSLpI`KD?7|^^rQVmdLZf8@NytEYFPN^|nA`G#|0Cy>?ty!PM79ya*zwdjosshB=3DPm2Wa3<otZWZH6pkw>_JPZUZsw{hp846+&1ie`za1RS<<dYxJI>04o+-Fn+@Y?2{~ECWgKJ-X*T^YV#WxK^lU{ZpJ!X~{{Wv9SyCqQkLf-%FN703#BMZ=xEZYmJINUY;8Wui@q~irg*ZnN*CvV}Ayaw=;xegp$bQG<gg%?##Y8|`lte!l<C76OgCJpfDXn*f&>=Gi!Hni;e)^ba74=HT5z!Wx1AabG<)qI2sBz52D*#9@AF&(u&Z?_d@XEW+%@xfK0CXdSV39&9dmXA2Odm-Y;7^FC3KMQ%oBuywKWUfP%$gLnbI4*NHR~~nxXVt_cYyx@3j0SS2=WiQP<6zXO2bZL?)wAXSfk^Kg6RRxVGO>~dMF8=J9ma^hx|#N^4ItXGD67=(*YtEIx>boUYqRh4dYydR1w=GCmE%kjW9j3c+5pCK3@ueB2L9m11*aA7XX4bnDi=S<r0z;P5veJMiuqK=Khd;WTr#W(DV<SMr|{Jh25V(Ld>^&NC5yH7<D)_!QGE;9;6S9!0Vv4w?&1!VD;rkr%I0gQQAe)6LxnC2~Z*TP2rBKh8*2A#_Aa^0T(zw;nK;b%qWQxcinURTvr+f%nDon_fC6qo~+?GvV~GOmk;#VwG+&}vF%QGoHAJu2+sioKi}$O|9Dhr+w-51%lJU(_Q~1k>`wF_isngi+I$)y{Vf^v?+w*{(~?2~ss(U}Xo#7xp@gR_-hpo)BUOJ4tXGmS2cP%&tS5%#&*U6*A^?0~Jyv>MNi6Qm9gHOBsC1kv-ME)Bu;nK@67&3vqeXc182_Us>r+NaB4bK3)a{ah=FT(W1j$s`zG$X71BwWmdtp)bL(aWqC5~2eDBD(*fL7ul$=iRlxJsgk*faxSzAB8V#)YLoA0Zs`6}k+KVkhK$o7(>jgmx8;b8<n`PKV*sG{>5AKBgvKIXI6|62mtG)>x+%bswM2?B#<3qR|WFV~FP=o#ecZ?6G0g$6xg7{(ch#Q^{yhxzeFOw;1_oTJy*De4Ya}e&ryDJyxT&2-`6QJ@UL-+pj?Z1MAno$-vRDAmkSGj5A^Ir^5AMsyv>;h#dBoUGC9iQx(lJmM$mMNZZ=fz6L*6bDeP?KNIbqBLt0@#<Rjg0W`)w<5Lduc0C^LP1Re_n{3`Ha>;JuG_<i$iJ?Pgya~fUWGw!&jbz4nk)<*F(^OiJ&G4?DM`}$(z=9cwIuaT=-sJajS3Dg5w~=#}-ZlW5YxJhXqy>OP0IcSRWlNHCYop%-zeAZvb16Dy-%E4y=1m1xX-w}j-|%Y)3ti$bX4ToR)^lJAhS#;3G8$NhGcYLI+y_^I2;A0jk(x;Vrnxl{GP>PrAGHM%6NF`+0Twjg)rc3Tnl|xJId{X#^DghAKk)z30A;T@psU>(jH?oXy#)2M==*`w6NQ}&#mBr5=uMz~7_VLUB!P&SqP7oDNE2zH&VraVP?ar59kB1>sdd`|fA$+Tdl=S?7)|ba{`CJQ5Eiix)1oBB>pB-AN5&+fq2q?L2%?`|*ARmaW5>n43Y{rPAH3T4m7%#{@*=!m+zriZ79<5y1J3mdy{r6w?ODU%bLnzK600C39BudfI!EID8Wca2zU;P9d<lm2yLad?yP8i$!OWl^I&H!LV>B6zS9P3zS88y5vr0#rskFu}mYxLJ!pMVBI)b;0*!}Vb*o+NL>k_6s4c!R1tbqmA;jBu#I@{UpJe=_BilhZYQj~Ii(iR^D&IWr)bxJ9|P*?)SJCQb77_Dxc=4@rQDtV*mXuw|bL<X4GLBcEuMV~MNdlVdGD}0_RFgYTI|CdY8@VWl}FD4NgjmBEbx$QYw<F#-SK<7>C+Pe&Pu>x{G#8)2_8|^J{colykK?RI`VQsaL!!;}gDW#Cy(|3E@5Nli%<ke!PLzc5zO9K_T@xaZ=1Iu|H2sCgun9N<<Q8FXQ`!#l?36yO5Pj3L2A2zx=!xSDdrBt0>;4(3B&g7`FU&u}h6jNavXr9%jE2q;7x?yIDG0<vYmnfS>ur<XB+z^Li;faZDQ&o*FYd6zE7k=LQrKx#&n}{w1{E_OXYnsO$yE8ARgs%qklC>0ryzL~{RRVbUvX6~w6EZv7S&}g2+uG<H$qmIq$seQEdtdT`JmkZi7J_oYF<MThX~dR=Wqn0^lu7WL8Q25PLk0YHl`@tjD1egjl1?pJk!DDu<v`DAazTA{z0u-`!+>JznLV+mXvcBOf~#2=T%A&g+#*}1p@zmnN*>Rt6*nImWGpNC%UdLcp?jsZ#S{qgD_hr(J#`s%U3%G4h$*{>Br5-aeG!?w={iw+Bhn=tekd@WMqa4C%=LFgHBdr8j;G%Ysc6b0e0*>Ex1E$S+Vua?b%f6HO)KwP7Y$f!Xqa3twR&}W!~m+{QmeW-cg%5CAv;VUq$;7-J~ooIoe2<#&yP4V^nQ3^Gv}FhtU+n6hxhN$9k1}1wMbtVbwZ7kOal2UI$0b-BHC6^pxZdSU1}@sTwJawW6n=Sg>QQHz0IoU7D`j>x}kKM>zBz1LoFe`Q3COrio%^|)C@#VJU|uD(2qPMuCD&CPof~rvKt4XpBJ&^^EqKvXfOK2=#t37(fTZL1&Op>3`xpob}G1TZIg7;N71QZ=<eeHFr=2<pfOS%Oh5PZ%=Qa#$WD<Mzq=Pta{)duUpr7o`a`yt2%zuGhcY5iwF*-~IR7b@AyeTJe9SFs&;{J5l~yXB104zK(9!Es@fq|#P9$5@K+@u#az@=Fvma^?nUQ#2LpiEHb8!}+eJEEL<=Lv%J}wYRQc7O{AnPIsE*rl}Wdp7C^j9`J<^p^fc#^LB#6qN}%R7<6;E;Tv!PjyHT)zPqv$JTxZ1Vv`%uQp%01Ao^E(X^|<nNC8ybxxPxhX|Qr+48Xh|9Os@L^7{%=Ox{pl^!vjGZHgch4nlQKRQ=kB8`1t*<_ZUdYx;t70#hzP`tDrQ4FbON=t5%9tZvu}ZH(v0<_3`P807r_lb;lI$chi&)R3%0?0boe5DcJx^*D9j=51E%TS^90GDTg@ONae-ivXxb4_0v#_o}gfHt8Aw$Qs&Z@*_g)Aei)d!PJ2w;eUD*9qe3fFXTmGkzJE<8>M?>8Iua~0(nC~7!|W%1E-pD>+@rIN9h3KW*hjPJx}AyZTS7r^I8p4_=SBFod=)tJ=$j~Xt*#doPW$edmP7y;`R0Aotq)qIb%rYdz=Ym;<=R;GltAis-&wz)M1on$Dp7xAo#CR%(EqK7-}uB=QS1;K_m*%!XOr!O`^tzqS^AxynDHdmkQjhlX<vQYMOl;znjOM(F4eP;7kcX+7PGl4sizB#CwDcm<0D4`2AMbc2uK}cVlQES^fm=fSG7FIaS#Ep&Cfh!4MDAjsfB5*5DPdafQ^(ug$)y&q-P~P1YDg(JRD_$NlT3GmKa{f?{Bu<PGn@nOY41zDZbfBd=S}X(Y<~Uh$mze;*psrE1RMe=PxjraJJ^PqpbclKmX4C*q?etThvxvMRU#?E9+<9<htFxL7y0|?#GH7}akACVbJzkQa^7#7i1@=$jCHLsWu$MAF4bYtWUyqwiKb4_-R&*x>Oei9W=W;0gYXy3h_~**$O^kV;W&!8^rigplB&h)Lik&RSf^5va<eY(-X>8~$-2M!Cr(NHxf{>R{g;z?8#+;yxq&HT`-HauU+$ac2auE-ZFLJiT7qt*5pUb~73DQ3_2|(;JJLkJ+n1d}<z&$cutM>^~OYaYk3GRUa?KsJ@EcbbGmu<HvS$r{~5?W)F{gW)6KBUgdY#n%%ri&2g69^cmbF5CME3fUBkwg6Jw47R99<t<AiE1LDWob^c2Quc%$_`Cei7OZcpSt?<zav;Bdj^#**k(l0(Jrr$X}C4akbADZ;H@*P2%S=~*DI%(RY`BQQYTd7Y{!Y<KhX7DoX9+a$Grf!#GQ!%!OIvHDE)@G-@AnfAstti#Y}j^sePkyG#lgI_mBaXZ<JpDQhj@CI@cJk{lgl^2PqWtH#WoqLC77To%BUh*|2SoCmk$X_DXs)ZjR<~g=`EAK+XRhGV3*3hu!5tkLJn1)TdxmUpUO2MI-?7v~ly37Lsf8&W#)cwvWm1D4kn2#pM4GCV58?_Nh*4<>Gd{C2p#w--`_>b4fn0KTeZ;I832Ud>9vJ-qKK%GgjoF0y}SBMP5mb<fihEckdMAYUCcMCC|%~sfKl?ME@+70s7PK;$_3rSKiPd+VQ<MFi)af-4^FVUI#z;@`<9amQ;ZM5>9?V7tIhtrg#sJz0V<GAdc^1V#^(mPug5|4r!n$#56}eG^%-R1bfvO)!)0rS=e$Wx%D8H_n2RHW|OH=X9vlUI02_9;LODke9fbVM;L9Ko$}TtqJv7Rx&{0u&baYRJL$RVZ(L>ABss|CS>3qpJj=GC<h$1=T9W34UdF`oj0t3>i-@<eTFNPj+^RDK;#m}Bfm&200zcL)GkyLqZlO^HSm<BC4gEp(Df(d3UOYV(L6+q8o!Sj>+|Hd7<|f1{*KB+pi+WlT!?)@HS?@8qpCKP1e9rbqgg@H}+4t!0!ZUdQr4$T+Mtu@Z+}A%-de7>gYiJ^;$)fU*TMs~?exz@%J5$gl;<U$g<26MXOH7WFu6hOI7k4<S%#bzh4QMzAG>vgKCJ_8wu8nKxc9X$9{bH}M@Ort<1q#YFhhAjm7!Ov_TFT@!F;nrXhPB@!1s5_2)p^icwrL)hyPuf0P}d(N$tVgNVax(dPQk<n3y>v_F?U=f46vijO%(ZO2IoaGHF1+sDI-e%<Y`DC6(8-QBZ1@|I(gmfA(B?@%T$;ba3w*9uBhT6LXKk=6_ts#WZ8$z=gS)8^XR#!E|FgxG$EwbXR_3C>Q<!*_1f(I>|?LE7ySW<T1(Ai!}V@sg$?$8UCu<QD`#d&UoZG6FBTjKH-1-HzN3PeF4d{|VsqxW#aQb%-7nG(8oKtidJ!Gw=f=;|UL2rwh)j{#n6jTRyejIZ1lQ(lA(oz#)v(`YD>el|C&bY7*eG8TU=n6+JMAfJ0EwSy%dr)zaZ&Ok2c{b{&nFr(79~oXu9dBE7O6hXegroKJ>_no?l0~K_wwp&{*tbgb{m2GPfAm>&u#nOpK2?}po4QCD|+FkemS;v0pg}^XN!l~y8-`%%cC%mOyd^9GViu-Mgy03E0L?)riOQfj}Fpj0U~Oxgj|NZwLI!D_*5B-jDGP`VP#9mH_zPNLC@c*>4tdf)PKVbSzazlS{P_Z6p`i|oYKafD#af30iODLubztcv!_lW-cxNYpkSmxI0+{776TpX#cqo0@;C7^Z($A9UA{42nkV!Jh%?z!Q7?u##V+4Q6E_CBl*^%Ci{bdTx2Aqa3;$ljo?y+`<%IS6q0+Z~x5yMq`syO{Yssxt3ZeHg&O2@tw)E16{663_Ln}riGax~skQu2g?ax#sxwdu4@4VtNA_z&yRE?9N<@WWuZG>j+7C}2}XFPAH*EnA&_snLlT({k*s*%<``3ojEBrSO+Tqe~5+K;cj4g)yNrA&#1(<5Lse}Gk>Nw)mpG2ERu>NSQpH5tp>kFb5v&T$Tq5uOAd2i&(D<i2nfG(0r_fatVqfVoundhQSsR9Y%5u<4w7qi6BTiPET3X=@$JC$Q^D-Hrog{vj6cBYIk}u5G0UE1G<Z(nK?`6!^@Ck=B){8<maJLas<R#m_8U5-ddoPDFsCZO)uB!~WoQ{lx=D_X#_(vaN|LA8U-BBbSn`d&wU%pXFfL=Qb421P}5+bk#UiI@`?WH{K`F1YHJrG>iMmN1Qf*VWsGbr!=((r7MpZTuG%%M$xk>cqafXrOd%wq7)W<j8O3*=KFsvMTTp@SS+}utXNcLHx`@|dxH2`TkJtzhr=R8YTw2^79)`NxEV&}EQ4eaDb4u)=l8zg1v4dwq6*KmDBSjtBX`mWC71lfC_T(wXab@2v@b0_Ba%2i$><%Brt(-|IO(dR>GxMOnWA7IWBtHwRkyW){`M!-7Sh7aBQRX$cITlVkD2s=2r#b98?rtGZu)=QjUbVyu`ME&&s$v30<Pvm3}E2J;XO5HG8@CL3P#J*<3#hTeCwXOZA8_T%a%7Gg#u|%t%neXBqci{po<dDFYtiV&UGw(Uu>m#pY<SIXFLXKcb_SA@yWXZ!C5XM@Rl#x!BO9bOQ5mp!Dq&rLdhBk-qA&kK^V*lPZ%iv8d5yqMQ~><*sdy<_#B+S0xD<__^+xrFIzYJbd>ezi<L0GD)WW#&Eoeaw9oPtHi&rS#(hL<wV5)2<dMJD$<t{T6t`0t0-4*+Q&xnm#kD38rAW*7%>udT7)TA6@V=N&Q8~86W@1lD^|B5g&9i7z#fWq=nABVrZBXJ>DNrei$^wj6d8ajz^fM>8)<SLLQY};h-6H-;2cMy&_-wn<rs0Ma628Kyi8h{siq1rkQ9ZNZ0OsGbBTc9x2<7~XP+n94Ul~AJ!~%0^Sp>dm5O6J&3Qzh4fF)dXEpAEGgO7U|u9U{dw8_%|)(O%RNkk>Kos7)Qa^SsCYsnG(hiZf(0P0$oEjk>T04M~=iPe-v+KhIbQiSnnj~rXtc5b4UktYFOHPutRLFGp&qaRG*loEs<(fN88vi`H$(h8pt)20pX*&xUfRv~Rq=z*0L&+*OzGj&*aAXmu5eWGdVS@S7Q5?lVdcC})bLPkH-5iaPP4w<S{xzk2b<kWbbszhQIP5$o79>v~SKJ{_2xw26{_&+-=8ZD+APN|pa-jeVc#9yy5@6Y8alyCZiQndfYJ-m9DXDKWa6i$eY0;Q1+VDA6wgAn+>azUSfy=?|Bx2`FbVldo(eFzDXXA7i2Mt$!`wkJ)rJ7hQ6cL5*J%r4b<(Uk!nt<%D*{3DegGq8OH42v33D>QYkqp`j8R&W|?nK!YBq1aw*Y9;O1SluL7v*j>L^&TDmc`M94>3`@_G|Yw*lgRuX4C%cqdbmC*0Y<uBG!3?sgW!_4y#L$k8A6Y_e~ksrxpLvAze+^V+eJ;~U~5&9u3~_K_v$}Oc0ovHXUA}QEU!MZC$gHu1KRvBU%$?h-v5i~61{GXjx!4U*i<e?VS@hE8K)zWD&$UN!sR9~(>v_;)k%|Oyfk3T2cK9)%#Iy@IMf(1?>vp&+1F0a_6z6yNlRPD`booWX)tqYQWnHE=z@PA0q!-Oob!X}%elJvk5z8oeQkfNMj*KF7_5?-I02(UL27=&S{$eqqDeClk%g9x8opjtKAE7(eSt6AQ5nc2%mi(~T32k7;0Ao#0F=_LWwaHs&h1YC|Bh7~&sWRGHL0mynkS7E+>|bzP|7k3(*T5XuKT9I%MP3=p5e<iQ)J-tXxc6H-*QYvCThJk{x*OsRFm;+^Z*sx=r6WK_#gH7<7z%A3)7rOl7;nT8X(jGWx<WB62FB`N80|T@`U79t~l^Z{pIfr8z}4wdL=ef`p++m6aB)6C0D&gH+3?9vB<}fjK*i{^;Gh^2^|qMRs^acF*QZtOoq4(fP-fqt_K0wp&)?|0Cj>mqz_aclCk!iApWs8J*gI<t@mhMxr(Y<zL_}+>RsuTy}5#0vQeX=m>9+wi!k#7E(1*iMFVuwAn9LNKiUQuLR;UX;?wJ^&9fvGbnWX&uo3nWM&qQoQvWKc4mDcVA5JW@m1DxL{#(;X%h#OD$+a}EQuahrWTq{jox!lak!l|2%Zi4e0$X;RQ${N%yi&qxA&s-TZ#kW~#`+V-3A2i&e)tk<7`Kc+C#s^-5w^!l&3?3Ssyw^jxN%NyrK{6QT1}~G&jx$ZS~><N1EFPPu~gzKpgL8j<17Z_U<S+>J^NdO)7;rGy7o6vCf6^kfoaJ^QY||_Le~*Sk+zi$H8#A%o%XN)g{}3J)q1r(Ez80$X$cidw_NQRy&tzf9v(iDvb`e(QH(}Uj@C-O(kCx<7j!Wk%LAM=j|9dM@l>OcJ%1fLmaH|-ZmB@d7o}KTP|n5lQ-qq3;pLMGEb6y6x9TAom1Wf1eyijL*)(sXFzFOhzvU^n{7wVGG^o!K+s8~8ThhL*@><biYNfTPl-H}3k=7gU#M8q65?l7=U#r%?wBBm18F8Gm-YG|qDXX22|H^AGw$f>3ocO6_qpbBlFs1TdIV}p3MA8md4tp4BYRwttoV#O^NItTecvyVNkwD6rDY{E{7>R=waz|vs->asH*Gj7^+i3Fyg_ojt+c+mW#i=>0r?+`kHO;OtQxZHJSYf+H8X7KZNS_fi?t8=%B$!AL@aQ<dwBG5h8|k#uH}V5r9cvYB21yD$rmQLjQ|@>G1QjOWcxMK$L>~2a>Xmd_VJfSp)tw%sKgw!yYjNvcOmivvHY{4D0at*VWSzc&d7idD5VlcmU{s(6fk2LeK-Dd%FYf=>tv}W#`VaJ~dzwKRefb`*eAD9ap&w`0YV(<FefCmI^Co{RFky1WI5TIa3Ym(YAZQ!dMiS0n?vcyq%Af11Xutwl<B&AuFMt8{{jF1JA78(dgy_HTQhObf9<ePvJ7R0IaUrs~Ffrj3%No{MLqba=4DiPT9xi*J<Z;nx8A>n}Ah<M|kOWj3e|l7Fia>nGlaOewDIpNqk;(`k5Khq1l8}dtY)lo(ypaJtZzNDsZ9)@o0wdJkF4}|~BlM7TxPDX!Qlu$`R5yI{&N&-l4}U}|hWv4i2?}lD*$8^FO19x3K?DPiJi1)EKO{lkJwu|A-H1flMJSYE7CdC(u~(60ScQ^79j9DWqEN>{m@EQOLNA9zm+UeiIU?J#`G2G8&#fi(LLH;Uu|`_^g*K>JQ5X!yy2PbRRQaZ8z6F;dEj*>UAi7dou0R+`Q)SZx2xziYu0k4$szMt|LtRgVkszjr5+Y|F)lUSG>6exFq&j(8@VDU7g3Y0gkMu(i_Jj*U)PE(U$)S)15QX2EP7uxHL=xT>iv^^iKoTAS>FG^?OjMK*jR%@U6c14xM9GpUq=5hei9d)!o<$f-1aF=R-+S{3>R|AIKzZ`aD@s`9%hs0O*dNuE%kFnc+nw8-wo-n<&5bC0_`^ptYi|Oji84q;HyN^dpma+}Ihjm@K%fRiOOkS5Sp0j_%dnDF-ncUS&MJ@Q(KLr;?>%{>%+9=#qeBLeE3lDUvd4m9MANj1Uh&GPN$yIs%(ds`cf7B6by^gfvMQ@jWmEO~W8va+@A!#zLJcC3Ujt`>iioH*A|fi0dlM6d7x9u#3*|$GIyWzO+$R74*iewEUdT>LD{HMmtd|kbD$g)?Wa@At(dGF?bm=$@b@k=f^GoAVS?g}lAXgVK4LaPTda5)k4NGM&J|SJMZU_=&P&aB!Y*ZIs=xLl*7|dEkK`}8gQ55pFZB6C3alM9Aq7bw|Bt@pMp}caK#syj~wI;4qTDaDDKe6AZYowUUVg|LyFOS-AQOGY)o=eqJraYqvJ#|tz$f5}c6a@zncIGv$Jkx7zL5rE>d;Cn{z$Y9y1qbf2hq8E2c0);TO{`z}Cc8)L;z?L9oWP^ecmx$oz8+TS_3w3R9kpzIxm}suL7TE<9x`89OQ*t41Y$s_xzq{yd#A#dn26E9V4RGYiux*jJ98)W{34DnIHp%AJ<A&N4E;9lVR$#>xtxK}AG|Y1(lM#xS`{iK%$03#Yow2@lwRq~@O?gB(x(=s71tOYBza0bC;duNi^@t`s-lpV5=vZQSXfZ)naqT;%-R(06r^0e7@@^k5VF0I^_2Q+S8}D~Hq2Zs=ueWQ*eiT&Jr(U2hK7@{&n7fo7k5n$e3Y#z-}^E`?&#arGrXzoSCE+=wF)>qpX_OmXVla?vWB^~{E*1|<ZO8WuZeffz#blt$Bi(D%jk>@J(bS5^EuDsA$i2bWm%RT!)c8IBC8B$SvFPP8I?YA7nwt%cESrWj;0C&qs{mP|H-3>j1-gM{(#fjT7n37sVjUk-?%qo>1Z(yekKcyrPjY3=Gip?%(JW#XQbmIt6*8G)O8}+%UO3aC@3Z-T+SD!2@fGHn=)v5#}y^HyTkD;(v^&U1|Q^&OO|C>mW?D-ZpK_ioF_le>j~qY!Sz)2hJoa*BQ2eZmv)pTrrfy^5EwvANI-bt5MhE#NU+F)wB${{sdroTzuUDaRK4SDi`A-#HYh}aCoHd4a-7c0UsmpMxgCFttWfO+eSAKaKPR;rmsX0XP9-^|!C?V|=NA_g#8D7y)@rkr4BScyVpXGb@?pK&bk1!T4d-0F7E3Lha}E*q<D7ZHWTFAWf#NSS#R7Pl^28v~cQR*AUyQ*;i;7b<tB3c+`Z&UD<-;+6%IgxsTe<@t-to9Ed~<@AxoU5JRh+7ZNz(MR2|(iDaz_M*)-;{z4!s<rCWa6dnwaPpX_dnRP+SA-zy~Do0Sj2bs?^4LUt0b3EuE^Sa{lX!uT#=0+1rs~TcO615%?)LnxO_dOizsEc1p;pRF+cH%Sqn@HTLt+C2<n}BdN4<LL2|jhKcQMim!#g;r}NR-xxRE%Iag+zE@Ie*>9kfYGH}LmEe1)TQW|E8LiX#_QrT)*NU;^I@~BRAgH(u2g*~d34J{|8ZFW*wQBP8p-#(kdad=h`b$b|h?dtmad1m9t|=u9^msf_12tLW5}<`M0GHE(Yk^4gm{<mMsi&kxO<TOL%w;V<&)~pS{FR}j{r7lU%n_U;uPbGkT%x*)L<|8lNWXp^A>y?4S}$KNZnzdJDiVk@{@Yohg;HjXQVAS+lRukH-W<l3F+3TQTz5yK>Wa!_>wJnVLWKNqqL<v~u8|6n>=EUdIWl7K;GG%xgJ%rstyeG}fhAJfbM57BS#?(;8p@k?EX&BYJo2<;$xt0$;Q<~A7N6=;O0xF8os&*W9Rw=yk4ddh{jue5`6I@90n3PCSVLnJ+<<#>?9zB79^O=F!a*CvrH5ruKcuIL2S*rlo<t##DCem;@`C_KNCcpw!jVU=(Nr|KqcyL2OD>N(yg9b3FB;7hL5?7~h8+?IrnS~o%s|3G0)qiSNq5LW{(v63w#g@qKi~TyaYkE5Bwq}V?tDk?_$lRCdAMw4gySO)_ejvt9%g2s_zROe=2(L^i67vR;jz%Thd0z{S$5QD+LqP7aLoDlA!f-rp`6yjYU2dk$B^PXE$i#8_Re`(Jj_e|tBmj=mGq+T^L2g1&C|Pq;XqW>k`DB7?Z;PdIVo?&7Jf(^X^&(C6d$Qq6lna1MkB(tq=iSqR_h<uiCq&b`eu9UFNwv4iRn1d7q68U5QZ+vrg3TfpP0&zPHpCzTZ^qpoc?cVmGZ?a<FzP<1nRO_F($={Wxa33|A`wso&FE<3_^$o$<X`!A%AQyq?@G=9|^>``atMtw4}@H5Lu=`rAx2)qlIxjo%TYkapQffb~+5~l@Q}V(7zR8yiZAyR9f=Fd1r@Xfx(ebEu0SlPWT=&-!^|tmP*!qP9)XAvaCpHpuB_R=aiIAi&i@y|HE4=!Pr4Exsn<m>SWS7D}_#Iv?vhO0b=BmLyjq1IzEAdLgx<Ik!4e^s8Dk52>MMqXXv^c#)#v{6UPLhT?;Oij!MR^>AJ4#$`p%@1{o&x*A{^=S{`MN3dG!_dg|$+0!Pjjj|%5wVd;RJoEcn(Au@Q@DDf?5Nh^my926??AOc6<U0DE^(LKN(&8N-_C?JC~@c;%K#>6qO7id5zf^)zC5f1WrJlu$W#n@U}DYjKw*WySm#g)b=ajcJ_MRDeUuuXcg{KwJGzmmS4Ray&Mm)5`kQ(pMAH%^POopRon7Ajb1I1~sF8Y)bXR(xFRo%Lc`v3z<f#x;Jd7gKwq#MmDdrj_<u>t-Yk-j)Xw(+>i)r7?ZUcm}>o^U>fI$A1%bCuWG&U6ZSxuW7%jNB;102gFFOduBNHbJxnb2Of{7dzvzX1f>@v&c(__dC_<BjYgK-D?G5EsD${bsSyAO06+t?KmZsV5sBpSa5xxBqAbsZKQw~KQwk6z#84q1Oc52uGL%6I8RG~H0D)j62mouwV3qYGl(S0fx<UDEEp;(q(#B1zPLT9;pG^$opr4fkZy$$taB(hp86v%riI*R&?(O!@g7Y)ek`V*y2SeiTo7U-w%Xwe`!#8{E&nYn7?V>0W+(FihuW{WqBxyTw3oJdn8b93senxsFbVVi@@BDBH%CBy`zRKchcI9U)a1F<*4Ruy@T&mN&s&S;yT9w`<bR@1R0PH2efj<V}eJ47f^>*iAFx4|OuQ@XIvv?3Mm)5;a1#P?^E80Z)p}>O?0N{4%W1_TzIeJ)Bf+BTJy4Nz$mvk0Q_zkC(Gkwb@QAQ|Ke;L8P(bxSnJBQCx_@brzK|d6ZmVIBb?pF79z+$eaFcoEEcahEw|M1*hfi<Cx$dtE~J47_-@}8aRCh9bioN#H*b~CbQ*n*IaJkhW>oYzt`tiaqZ{BRXZO8oE#HE@w^VLk&%goVTSa|LRcJ^u#n`SDwIX1TCF#~m)@NzEJ-b<vrtK2si+j-I)kB9uYo7yY*7<!fo?ry>pV{Qpl)ZLBnHF(>~O**z9R;&VUr(PM_=74Lw;7OHk+ony|qgQx!vGQglEW^RkT-d{fxZErtV8jJBd=!?A0)HvY47X{$#s_w;o?Y0FT&hpkH&qzc(NTOK|nK6@W_qA59EnXsYMFN$%)Oq-H-~UibF2sNRJkYKt1DkC@-j2c+EG{U*yjdWgJ{&mXAbQ7R(@_ho<PRGx9*h2PWU&ACKiWo2MbfnEc?zUevE*H|HEjw<s*CX;hqa^=*XlHlg0ryhwDpA=<^X0ab==eTV94{)p!BIlK(r&kG|G_qS~yxMe8dX?J_F4tkz$@->8@Zo`#EXFI93!cA7Ccl=1jPu1{!z8WdLjlLWB@MjXbN%@4|I9Fh{pGvbs_wE?p4f|6BgOaxiWD4N@8TU>gj!4s|H?Y-c?(Y|r3>!rnD^Obvd&wIj2L<@6kK(h*?QCS|GGG;+SACli|7mM_cYS#GU+*{cxSMWraZh5ic}^#+<;-RUkR)x!#G0^h^uC&Hl^zvC7H*-BJjVC)*2xvCEwehpo{ucC`}G?CtTX>P?Uo88>Nd2cns+3GA#2;OW+_Mdf^e(lb*{D=MnfgA~txxad-ojIYHs7LM@?IVit*{)ePX!<?V^O+4Sun(S+fk-)a!giBpb*GWjlV3t{v5<8R%I=uMs8(RGe7Dsi+cY-SYw)N`APY$wx`DYSSTr?kvTv3R)R||FT)6jmbBbs!Uh5nMtpl<{3LYGo0Tb}dEs^704pbG5oddIu7#Lu?#o$vqFl;SxH?T%|cEU35hmZYnXGWBq9I+5A;eeA_P1|lkgS-6qgCF27+)F%mh8_UDW<Zetc%#lISfQP>!-WwxrG(cym!YDP#POZHJk4BVI0Vy7l64R!>*j}Mt7zut@%QCF_1|A$_e%0RjrQ{x@0WrTTed4PzVDc~=e0Z_kham%@Xq6DTFh{>xW=H<z@y|(d`{X$|2dc1`{uh!2t-T{U~#Z1u4St+Sm-PmlIHID&L>xWsPE`oX1g=?SAURk2+)K?XpRqe7MElO+Uj#@Hcw(qiKQGm8ULjA3T1yc$^Y|-7GrGcoka*nLK;lb-E&Rf)^Kou@c-g25WYiLMgFUu(Enp8W3pb|iG`HfC)4}6?wQ+IjX16CURRmfq%QGzDJ}+R87{mtSgO-CVYD)76zG{S6u6&mh7v}Oj7UyI^#iVe7#p1!z!kzV`0mT&)7X)a2bB8ctFU`H*N6fP<mp)oj*?zECZsd#>lk_Vuj_GAE*maTHtQN|uUpslB`<JT=LQ!~+)s9C4+=z;LXU_YU>6wwF$c#vXmHQ4dtH1So-DNRUdB<PU1mQ^E<Yi<tiL5dhEu%=cdRhz^5D2Ed0jGA-K<OGhmIZ_pATATG$IfNw;jcx;Dj>>ISj81*o1(<@rBir5S$>H_#Q?Jex@aNSvtS1Bi8oLkuHqjKycDdz)|K+^ETZv%zh5$7Zx9g+vh_#6J!E$&7VCV&MJ=2?;&d4L(dc?A}wvZ^Gy{FmdXsEalr1CSAn$n?19ALM*+2&tl4b4g+F2OXaf|hD)82U{oCNXOgXt}+_$iEr|Yq(^~JCqv+(Y@S0AVnXdm>H*ahR3GpPB!H_<+z)eT;)zl+USnFQBjEovC#Ny!p<4$P$b#lev?14pB5rAf>KwdH3LmU0%MRjFA%wQSF-sWE11ar>Oip`y)4S^F-WQ}5;!pYsJt*PH)#O0i!`n7;d@c%pWn-iT%)gk_{R;l5R|lA%jSHko&$<<PnkT)pO%D2NRz?tCrUp~_^sr4?*OtFd62aNi(6_`an31c_rCnTvVtC@q#PB@4&K(2nPWL3{x@IQS{EpsK@7YCQrXp@5_4k54q9=~iEcARq4_IV!hdI~P1X7#=#AS_$-5n?6Ncv^1N2I&sSQ-BKt80DcR@3&5L{(teQug7PMuMHW;cC%J~u7lSnA>UE4M4yM<bP3W)#r3u<G8`O4tYWqqA-93I(IF;jX)Ch!cvM5zgMAJa~AxxgVW)A>t_2%`y(8v<K#v})lDE7tOU?A2KD`$p<kgXmt))4^~&v5SK5S(3H{o_%5&{xoT5VV2;{B)FC7ofGrf3S8vgy&Upw%;|w(2^}^z|#p1Sn&A=(-qh)C(a=ut(1e5$u6K8yTHG<=<COy7S@ewe;Qkn9)~yi;A8)T&>AfOh!=yEqagoHL;-MkYxy>^KsVOY&c@CsDHD0@Y~i{)OZBAdI`}ZostX<+Tk*x`BQ{`IPcFOH-8JA5Z3%Avr4K(a=}Eq(b?r}9#m>-c;T8wsqZH{+L8Ho3^D}M4K>CIypa6OwyO0WJR5~4&+U|u~{IpHp1*kfunBCVDhmeU7t}zCd9&U{H)2~nwz>~xPi287GXv&MaQL0}A0yI_^6m>!6V3WsXWT|CQ*VBTyuqAv4-aJdp(^>bq;Uq9mQDWq(unBQkS09q@7q0~h&IFNWS17b^a7UB}M8Qouc|x&3!mPGvrtqeB)uISiAA+|}ZpYA%_CQz728`(v4I_L#MdYeQ#B*-CXeDE}*jx|Fb$=rmi3E6R_HZv<d0f&bnld!=PLAXGZ+5Y^<hhF7nKfEvkL%#Jxpi|}nH#qf-R*|1V}wPN{7}<?be&I1mT$tt=RSxB=~S+%+_CRD5a{BVSb7u5rH(2MEbbL_A8wz4=|RaPK?^{tGqSHl@x%$7RX93vSG%n^8{C0`8vf?4&%Zsu8SYF>vAwATI7f(&*L#dM7T+}|F13jRbs0V-S5zP?l_fq&|1;iNZJ>`m6@Fh~!0?9moU{xtzB@Ly!pr!viO+&g77v7@bQW|E&RO)1gczI-r_<{P%Ck(#BtSZn=tK51z9vr6t7X!)1sk&O&N5iV>MIyX9tRprlXYy$W}Vs1F_PK^Pj`${9`xut_6pB^#~8Mf>~Aj<toQ~$CWC^td-li7p@T<e3vraR3043l&52E@Ul_HS69}ed_W`S*fbx^V(-64(s~H>EAOKEXSI3xN5%QFBM-2Eg@TElO+k;0kB0c&qKet)1qxU7L;%joR9Nra`w{PV^tV|wA2Do)wTV+DmGv;n0@(Itz(1tO1-Ve0*OGzL2Os`favT|{AtH@QzWvXaAuK!cm!N;8q0GW@6lzk<J*oE9^05Q}Xgzfdz4LD$n(WKfSB5VOxVGXrmK+njOGsZM0bFpL$f(N4pwl9b?1s1<J7wue~HZbO(sct8fGQK%{x_V*e?bUEh%wsHx92b(L3H>J@D>VDW3c=iC#i@BZ7_yKbrAzkhqJmH2WA0^l<<Y?v<}{ZI(uv_qK=ncr${o!Ww9QJ;Z2YYQ6CA(D1*rDAJwVX~1M&K-a_s?K=jf*z9DG~dIQa)xmR)G7=>ZaHTajIMI0xY^r;S`-+LxllX<Cm#CwLv2E;&7>%iWoDNb0&-7(G*%SzN;3LhWjCPS9cNi6xrC`uJbREl8G9-;s1qgaj4$!6xt2%f4{<GYIAA#}yX8YeKAx@|hE;k;n3^%k5)nAqNU#wI2Q>e+%K1`HMralpY}7C%&^yIZCzn1=~z+s%;emo&%vmEP8&XMDW$SOtpw=A8D=LMA1a6E{jSdC@k)Uw4n9WKqI<NTwzID&C)8f)(_j{#}lY&c9SnHQycYcKQh8bP?Yt}2?TA?(HETawL=?x9lJC;meo7VEdIA@bnB83GGY@HaU%%dN8gIKb+^Af9B{}$CY3m`oaFPdM`y>XSQf~Zy<hkqu|hI73`VWgM$23N6Qof`FWbE_b+?6Q&k40g#focALHsKRQR`F3vs*bfxh2F*opWmmx9vi|8e;6GV)zE1KfAdSY*c|xusp4_Zsr5a7p3(nca-Zf{0s~9U-~{oO*`{hpu-Mv(}dG#Uak>#S1v<OYGzj-Fw*Mw4Ix$k69E&-)l|Kt1XLECOR(`DJSKE%nutNeRlvpJ6JAuv5yDYczyTo)Weeko`D|7d%05JEaqCD1)vsV>LGiKe4x@xFw918iPI#ToHW~Wh$b>z<+N|dR;}B~sON^EF@I@FT4kX=P`5<QPXREY*Iof&C?l%v<O>T+!sY#og2z{$Bwwjz#UW$+?Z`RXcT?$7!tXz*HQ%6DJKn2NoWP!4ryhe`5A$lK^_#8ICV}Zha_h@y5J;5<EEhWVm|ALviO{#MN*=X5F1hm2_kd`9lU2E@rP0r(uc^Dnb)yG~DasgU21>h|H;)5ovWoMgF{CC}6V$dBu?}B&jP(QqvjH+pNP#o%E1kecsqrK$uIdFl<iZCd%(-U)};lTCuYT#jMrzCNiHhY^cGVj`Bzw^DrbPdg-eK4!$<>|9RvootOo6txmmxay}#!s>#+Bt7jl27Q6u&{!<35GeIpOH5znv(XJ%N^dv;OSy7vmDb74G)~RRkiUbN)Zf~q<f@Pi+jesSB@Fi^x3L}IsDCL@38Yaqhh1`*HNX(M#1JVj<Qd5Y=+w-7k*5Zm69tlA<{Q|Eh)hae_ND(Mf;k*XkhLxb)x`j>YeBn3G8?$pj7J+;QFvO65M?GNcBrBr`YHToR_?TK_m-r%XHynrTj596kJo_+Ku%_C_np2;5NcuDF`}FOUx*g872w5{pI102&NoJ*3JBhcHX}G{1=?0{sGgzKHkqmg)--q$*6&^q~K?ta?=W!NCCnR_W?XwxQa@lNS8;tGiR+J@B|nLVqd@_r_%ARc^At4FF?lDr4$1;wMdJaOTnIow4+#y?G5duwApHqIim~3Ove0Opr@jhh6iS|d(u0|ip&8;CL3MB1ffpr(HsQjTlS3U(ygTf2xKE@;_lyw<^^KNgmTkCB417Yg>-Gps({Y&ProjI@d@3|n<)?M96J?bT^IOUS<dJi{6?LsQ@}T;minKJ=Uwp(08IW3VI^@Kf^C>e@Pl%rE{C?`y=og07SdFiTJb~9rSJV{3DRgvYHjfm=_`|xPv_@`kpe82r{kS*^^Nu$15=ZJWeRwXZz&sARebVRXACoS?q=GN(wtTf07aHG6vx~XvZ*)P1z2WWRqex)fq+bUIt4X7kT*#{BL983yk{seGkCyBdpJ6Hpbn0yg<O=NN0S4e2U-1VZJngk&xfT+6_T*@sjh!^T^0KMOa(y-?Jv|_>ibGnVDbMfN3E4jsd5p3txJ$sU<GmkhTZlZ%pe$%$02xC@oB2Js`w1?ly*|}F~dXZ5jJPb6LkB!@+cbJg^4O#0>yG{(&YQSx#{}}uBGQ_p*zW1wqcF(@T0pLF!HR7(Cz>H1WJDil!A1G)$$FT0i`!`(4{j-*;b*TEc10V`e$Y>qzq)axayP+vG9Z#)4%~zgr>O|RtdJgCrlpAsYPN^-b{pvI<Bvn|3cxMSRYtus8gLD)N&&hxI99R&d(ri;kc!29<?RJw*l-X7;2B@O;5f(a@)1LeBby>H^k-zOeeB-C3y+Dkz4-I85(pV*PN-s6i@cN^5{6(fv!fyxVd7b>zOaC)B)jLecXX$7vGH2WwD<2&CGgeaL!LNj<alMk06NK@y1-aV@n<9G~#L`Qfw8eBx@kG)AB+S_sFK*`*19yN`@n)XGK3$bR3qfH!N@;zy+F=!B~D(3d3gjEahIpNQ@cbFh*XtM1-Pl#MS6!AA{{tb&wH5C>~0SQH@D(zZ6=VqEl0BmDL35o+hFwsdeGvvNP&#;U%hCbwlXnO#I#kr}FW~Iz(YT=C>3QxbQ=VE-c0J;D^QHO0Bc8zOGCf<6VZq-Q6PK58_tnn31r?sTUIRraVD4kLl2nA=7*VwT!&3N0}!W5MOw2GUZxQ<2ghK$hNIs_&P}cPHsR)MiT%u8S{jcI5FLftltf2%$&#YS%y{gGQ7`PlDUu>PS9-fn_Zc=&GbafT|-WQ>oUGO6em++XQzw!C#K9#J}g8k22V%{nPrXSZRH)>y_*;^45T)f)ut%kP&^66US}CN%guU^4mc@wM)8Xn7T_q)TbX;E&OEGhm%FRY%KNZupcuF^)KGIj6l)TKwtTRduGXD>8W`Bhar;te8Au0+edVQCeF|K(Q-%EjCOs!ZUBuUrZKYpzz%b2N7_PL_m97LY!EFDK|3_NtZf@jiX_JOp*QytVD(*E{vl3NS7HOxw+&&?dAZ>v^$x4nv{x7z-A*+S2N(6NP1ja;%E5U)skPf9K_23|Yqlz_%T0~t$s`hymc5OzvWBP&yxiu6gMQSU{`XV};K=Cy1+3_J|6*0qf9HDp2f1UtrPvqV>p8dk9-i;g7^0f2m#d7G&HJGBFar5a4-^$8olK+7J$Nx9rKOoJ!&^P(U+88v+@l_sm!x)%C0IyAQ&C(WS?EcXhSc8$4w7!hvyq(N4F;@)`AWs`M#UaeWM`oV4<^*X`1hs3gTIJ_ept>oX(!+O)Pud;A`}Zm(z-tRZ-z`xQM3#Dc9GyL@Om~pn^a+;CwnxBo%}Z|I@2-j{TD}BAIC&&sj<7OL=9P*mY*cz2g8+(e+dE9wYf9FN@U%uYU?~#bf^N_Z@;=o!wmDw3y>YWQJmvAlu*G&jXng@3Kng@}N7XGC(56V(w(;@*(ZFxCHP<hV)g)+ivl%G*W(VEHw_pGB!xs0hI+|~FN5`@Gr!xV^ftGj-#2-&S!FUPM64%lm>1J4R?ZpSXuESA<a4*`+9ccpt2wXz*Fw7DzxAGMixu+X#V+3DXAPa95%q+mbS=4*xK_enbI5Od88|p89?y}D1dt#grGt96hh=?l*L2$K8bE9L7dA(&HcQ@elYWkIeun|Luqd@e}7_F;tbrS)I?fAX)ITC9kuY=W41vA-1G&UO8|Jx1j0!u@DpJ%;dM%<-O(rBU->e?VKAom4nrc<}mXzNxz^7biIrsP~&cDJA{8hH3(&#WwQ+6d(1?7mIZ0_}E0BG=OSvjQWg8>5Vwy!dpEo7T^i6AXnEY9)?;*2Np6$I481@$win`<9Dg^BcM-(lPVW3c3?B7pSth$~3|<RyqPg0w!(L9wQ`KzR<wvPLMQX$d#XO#9_c9=Et_eZ-*>j@^#=xxd>zfG|dvy@UHE+V+bue>aukHd7YM)XH*b{?6`8VldW?VVFAZQ7byvN!eY=Yo=K!#Q1T5Yr3Nf5mm7iXS8&Xr+o1*x2o^jTB4OaJH(&Lw9*unalt9y68|tHeTEQW&4A;^OBoM3#YMsImEa0$3Y`<UvKKPEIU9qq|M6fztdYjENEv62|V+&xB<~%N^NKs@t%KV@|>g5-|nvOVG;Q2D$&Ej5#Btwf`ibvKziZL>%J@PVScyCmi-Y0e~YI+@53ON8x*0zknVxszo!jps}VAti)#>)wikJN#}Mw7*-<1e@8_MLu28jknS+*inAo;zONHa~;~H!B-@+$cPqVZ0}vmANsYuA<^IEF_jf2&cWAD&rkqAA!;V)^<+WL`?BZYp8!cpK1y=$00%k3IfFO)AbBh>2syl8v}u-S>?IcpHNJMrXY(2;<?(Wa~cf*e8N+%sRk5X`aWVr7&PJ2Ux!4a8FTba5M#@pJo*|wQ&TWo!@PY9OLi+ASm0pqB`F0(o%j6oM;9R?O)py9`xh0(ku`EFs`T070{7#-y(^QEg=N8%yeOAXk<^yz7I?C%Wt4NL5GC5DP-<wFXa<prN1EcAG@60St<8ro@$;?7cEk9b2~=zY2U<(|$(Rd@7W%xNA&5T*J>fbyMDwpDCPD9}#hqeHJ%8o1qZ);80<(bj9u&~K3?!^QuJR(-LoUBoF%;VznY|td0ghmB1m6ac?4Oh<z@*|AuC4BI+|d=!Dlt?`b&It)wHf0Nqv2%b$gZaPTRtjcR<9CckcYIVGPnSYXR-~Fb_NeU47$>c4Cxr8rvyu(!dgSwC8$THuF;6;nSmNmzXjPriK|jh3^s#kLpgYMFu2|jShUG#DY8RTk2x;%#ESGw#&S}rS7dssZj}LK;#dr$6<Ojevu5!&XUUWnz5Hw^m~XxA)3Hm4TX11(m+(7-(_=tVsT~Y(2`U2_D)+lnoI?k|D_eo3Ei2l&J_hhtpZx)xe5n;Fv=c{<ec?B{(XPaJOSzzpb)T)GFhZ$?HFrc`sRGO;+dKa!t~lUi-p5Y34u;1&d`*h9Lzh#|5lFbZ_wgi+{_**Ni2@+e>~=T>kIpH0GA+2rFvot0%MQ^GmYRvGOb)|2LFA`#HCTvN-6^7d-)p7N2^3PA(Fo|3#=c^a_e1eG4UQJPMGpPz9CZC1Pn^W~6jW&GAzA_g@6Z_pGyT*(G8~Xs-Ix<~@Vl}erZUqu8TNDAFbS?9HkV`#2W_q0b;~1Rh`1VHVPFjZu<*`yc3MLltUr?pX2234lL-2dloI3>4mrcXXiNr8lcTT85n)J<@#7ZxN^t-od%S!NE||JnH-;DW@0y8uUi0RM+l>`Ag%hHYV*jwhvjLg!!!9l5Q!HFTl{I$ZTnOVkf-X!6=-{hQM#f$g7@O7J&B_oO#J~-$7Z1C$)O35YdC^V-THtCM3(dfB^7%BqFzsmn8Egs`!xdsWSSzK59e6%pl8i}ekmjtfyk{3jf`L^bW!G~())e<QoPd8`i=ngYV?rleE~RCLK%C!sdz>KJ15xmMIabA;Mtebf`%gj}GKUS73VleO>bu=xwiQGy`VJdBpLMw3AxhHAq`3|cccUVddFkb(hY3npCl*WhwO;hf-j?S@W(E3(MYMXYgX!hV$_mFhM%VsB1YjtyV3YQbG2|BpO`o3Hl04hY^?LxruP?GS1$&`wpC5pN5hKS~x`3fJ%%?=xzU*yX2S#N9|CveIjiEIOuA$rdUhuvC1dyyXuJdUPFe<6e6Ff;?G<<vqTwZl3v;bMn7+PuR+}np+Rt_{}Zl3`y_~7*$Iza@C5yW`i%Wm5`v^*Qe&MC2US>Ia@D?mnPF=peqR5T@t{*3Fx|85|I+UXKf>%Hq#R{&#~#rH0Pd<){9`geF$7~wPe@T#{p=cEZBf}xv2A3Xc<Td>v}Rq9CbIX{z(<(Tvn^x`82ymR*I&04oiF8Ec}kz^Ys%cGS(J_po!_hH-|&$#4bg-k3SFs&&kF2%y@<_rTaU;EsR#-v&NlS3}}P{U3wQHbUdn`wX+4VI!sJNJVwH?}ofd$XLYAopr35QI(e`DX9EIOu`)eKj^VIQ3pd@=q#_hidP~FF5Y1?INsQ@4s6FDVN1ki=t9Xu7D!Sl?L1fn9vxHpVsG`YNEDvjTuTd-EB5}m(g}6Blj1mPsBRgx%W@ca3x$Ec>i02U@ylxSBFZCcfV~zRVPqA$%+d9_D@<$hgS#xr&kK-^X5%xzF)m0<2lHR2m_g0caIl^u|KqSX5y2xNJChp<9x&!8KjMBtVqb>>1ly1g0O_n=FNrFe1{;ac>>%|@d5Nk3@apCeF!T~dNXa3lGxzH90jvy8G&jozs2rUro+B8^<%x*<2?kqxoy;(7jrO@@7*@Oe^IxcX%VSc%4LmX^J4mfIL?7@ywBAB4&_gUP$K#Uk&aIdh>^Wv%P}wsd;`mO)^!p=HPF{dM=|%3Ks!;lk3mxCb4TE;`;`L}b@mblEPDQ8Bf?M|f?}&5B%opn-V-2^HDl`Q6h$}<{-oUVch#5`9vO8vO;(Bwr(0&Jbogp6ulTk+QJQ;K6@E=Ej-6;%qOm#d;TrvdtmXJA5b&{aPUxA|t9Scf03;Gjh$V`9wy5d-ZTNTi^cR5ce=Y<jPyBZB26WZ#5!fXs8SeKy5tVU?tGIL8An38uzX9x!q2~+j3vv#mp_+yve>!9@_xTp)cK1XAI{qW}ywPrbod37e^!$mwKUUANyK6*s&x7WWb{g%2Tnw65HjX=V5qSeo-&VQA-fY`3vE!C@WHO&Os|8&(y_$+6(IDpQL_ImKBPk+cCBP~5!1iIbQv}9tavuf$_=`@VMF<^}$U|`yI4foJ|I0$Pedr{%aflenkL&-;N%Z;03|g@QSCl!pFDv6(eMxyEMoQdH+x$YBHXI54I?X5bjlms2M*Pbx=jdmD3>~r=&e1Xg+Gm44Hh!F)XgQ3Bbw}8w@U{n*Y@Kp)hewcFGW0J@P%()#En#`sO78V)<v~Y3WdAcc5-o03D|F}p<?|}}qd(~r|3cZ%VWR?Q00on1<=Z7>prqbQPw2h;FE)||nM83TG_ajm2uhI4s{)XmYotNR+A)=-Z}$D0)Z+rov`$_^Nxx`u`U;CWcJv+G{N9J?@LnqK7+HJI0bweaQ`4{q{NOQ^0ViNG5x5Qm5^QJ3&-i-?jAmIDBf;#(7J<*U2o>jTu8<<s_j1#g1`f=P68h=VK8YWSzBPyNL*jsbdwiv^ffD%;E+xgybu4D;Mnv6<iO`xET$`m-QG!YFv?CjcCbXgjHadl#>=tN=dIJ2p*)R&9bvbaDhO9>^7U)z0BslJR4uI7qI%{0}UdDFh^&24@zfC$_Q8QqA!RzmI&H|VZwo<uuLs6&JnC{~z!?^m*8-5w*abls;?L<Jb3BJ49Aw+z|Z3z1;F~Af>Lct-gPyklLMXOT?(8!VkbHoNe;xcIBr8qt6jLBhpJ;-JAf%K&?iuYgpP72$hbfS0G66x|)b!Hg;10BIz(`KDKFEuh%QQB8ChQHc}4d^sD@Gx2-npkjDAPVJb@OAC5R<?&exAzTIDQ-Tn0pKlf&@cQS$vC%$3vf}{OKs8wpAMq>gs`(JI>NnldfoNPxL3-7CEm^2PHv+r=YXJ^1GsPWV~1k^wrwa8TxFcV&!_YoQgSveu^Jk}t8=1zFZPW<7*dpE|M#?wWL`3uU}Ab^-yKOoK|JKm9w5d^&{8TqBcRYZ<<Rc_b26s1aSBREZw<fb4*?_nx6QPxY})&vqrinD>rOnHtM@I+5UD`5W2Gf-mtD-R;v}nNn%iBx>vFs~LhFk8#s!xcr})k{7cJgTZ4C1-=WipzsN3P!Eb)UxrqjSL83nPHn=Em>VOFLqmD01Az%uJw$>dECb-BSyW~V8a+Dy1+`DKXuk*x$cLr6Q`&R4bInhSzmYF4|bT(i+QyqRbmfV&&ff1XH!Zq*W4(ji}TR7|PA6YJaL&e}8=*gbpPlgNRIX4;10<V~YUu8@{{`))sXeqnB&<#pd_>vlL&<v}Ruj;>S4>tMz(MBpV9g=JWfHn5Q(UCLBvP}U^5VzxN9dha|bd{vfU#Yv}jOt7QLF5+%+SwEIov}AuKng3E%2XQT@dO!R?rW}zLdYbzkmdO#a(yt>FzK8mYu}&$=pNlkPj<NeG-uR}$gw#nhcJ^Cu9qc9qzNc}KO2)i^#r9Vh)&hM4=^Sv`k^eg2(qHo{<I>f|G6NtyG_rMV;(<!p;fzpl*Jg%Gc7_Uo1?V}E#n6=DMS&%IuMYqnjmTFay81Bf16%NOVVjCzO(#PrWw@Unn(KHY!-952%yftT8x^I1(JbYxCR!21a}r}8jZB@-HwAM^!(yEU&q1$L5!_J_7xYq;|6nQWjMwh@@s`*bYD}hsIXOY@DNRY2w1T>}Ime&eu+!bsaa`Ztw#m}-thnfDQ~z^Z?%~@b{_1(!dHxakrdI9Eib7J6M^)otIN)6WLt`w!btHb8n1~A(MUsYKmQ?4s!WQID22xZG;HhR|nkG96hF5m$Z@@VE7Hm|7%fRloHceF#98O>Su;k@<R0<}#RiRtux{b=OwJh&8%XK3c(j|jg{1DC##O(ttO-M$>WBGi>U~oVy1Oe?N95|edWOX3Sje#5leX+0bjaN+XgQxsq4ooytVURgONQ5-jIi=`9l;`)4BU}NdiXdjf0_ys|H4H|s{UQfHT4@{m!~${hKH=m@@<#ykYTuOx?oGi}1ehV5QSo*XqN>vdh;HU4L>Xav82>lM2KYHKdLKFR%R$dA?Ktws-aXJv&Z*??%kN45y<>+QLpbxOrReC@660Zs5_}RZzep;V0-q{Rm-zS;T6gJ)dDtv)YksmG>i}IoVPbe}sYwQ5lwo=$7SlL+xr2)M9zmMe?!A@DidIKl211>xCPpyL`H9-yv9f+Y;TJGr6iQ=7c8(QKgvk%Osjox14%0W%=Vvsbn3Egk>E72(2QMu^lkoWvR0(@)x35~4#=CTOqPe>+zTBN7T(#s)fcJm4!av{=C!0Iy3T%Ulv{JYZ8o(>OqI72^c#Bw!_D9PAk<9r9nyEezFb`TyaV$O8tT(bD+*HFBtBJFYvxNpWL7sNo4iSm<ahX@;PB-XEx8rD(^-g{h8fEQQjG~L2HWj=u`C!Nk$s;I{8u|oz5nyx%(eHb^lLS1`id$$8*|1IW!G0b<Q^*~uEz*Y^fLbZc?<s(5RY&yr-&7ZwZ3>W($p<1wE1JHTMANv&bMP=IG#_~%i~v0@ht@oFkaSLbwwK=wy6O9(JhB#TL$VPJKt8e>g*?VOt#bc2V{vPRX<Hu(3<fLXFltTEEoxHtt>;s6@*p+h1UauBL%W1>hWMnvYx}*a|J%(NFP$zJ%FjxPgvp0br*hpeepXhbhm8~80aefq67noKXP00v;VM_nF=nj}fdKXVuR>x*(rlLyMztKJ^ug;4T~HW5oiT>a#uSFTKBsSqitCp{fGSU|7X9xd_B$47p2Y;^msgi|1x-Q~in5Ea3i|*Y0NJD~yc@f4VX&xo;r%_!<mEa0Q8p9l&A%-GK^&bCCoOM+9K?)EmM@lbH4QjU?H6KjYM>fGMf`>_fr`U{Nm6xXALq*ckhbqWwefaxgK_(udNZ0^xutjuG<Oy5o?q3ewJhzwP6-Qzg9*j~E$_UfQ}j+WB*9|M`ut>{G@5-K5Kv-6f2yh_j|YjhEtACvw1VG`;VZ9)Z$cm@hN-(^cj<`b0p;FjUWEbbW=FicE?`1Tbh!mzMBfL4^h<wW#Vkxmmewpj<O9%v>OL1*{4rRu`gR}$tHPwqRNlsUw=DRkp?7Q2>%ZVO{(?O5PqXx4j-s|v3soFXiC*e)TGSTps|Rz$r*jay!fp2eqDtG2>s0a_#9*NYys;P(i>p>(C>)N*;1oC~itu$$OZ&j3PJ6eK%iL_aWj6r)hHxW6w)3Tqi~yd^e_k7O3x0_kK#bd#Yj<M<UO$;1#Jae_(BnCL0p2Of-9%K|94#*6_jX#Z7i-SrZS&kvflgK4BloVB|FfDcKA`FMghCVnLr$h8AavCXdCqW7G$8@qmLPq8)w8;k(Pc{~OJKch)o7{sPNVd58db_MLo~@dL}6mw^M~%B9^&lVB-WBk#?7t-s-x!NvAr?TRVso<4$$gl`VN91eUds*5IYi<4>G8}ZsK1YeC#mP-LgxG6jJ@G)KlXVi5XD$$5&0kj=UmZ290&oF?RKKK0x0q##63~FB2B;JeL38Pd0Y&@t|%|U!K$szECf=h$GAadmYe1)>fnT9T3rK$VTL}kCOiLvSH7HX~rOg-d`EZUQ-+<gh9*;m@+95NRvKROHfA)VKCB{D|%>pS4t<^4NtVxbgU>ctV5DS68FBkElmXLaeZkjWkw2=DHnvHiK&&r3<r2@u{vr$v7Nej-p+eM#Sqf)|GZH!9+YQ}d8IAl0wQYlQaB_|Nc_zvKLbb%W$);(yN&;Wk7azGkFItFINikFtad-*z9J!P;Wu^s{3%D=?j?8y47dzco;P)jhF^^*2`}x4h$v;E9KgT?ghM-gc!!uLfBD$h%C1z%o*`p0O2V+k|3?2nD3Oj~uZq<ZaK(*1E1)p9=U?Kc{<}UkCYb3yy<e*a5Id~o+M8nNMc+AOD5&vN4*vLhw+z!q2Y`4JO7DMU@rv|?Ht>3@LR$EzZlq9p50^xP1L9s?c`83}0UhURx`__#sI>`aJV>R^7&(yrZJnpxiOmXeMCegHe#Cvk!fC{&YnM@Ah;bNE?bCK{Jd!Q;O?@|+#BVqVt5IixVTNZ)pkmjoy{Rg{qZq<62p9U%J}j!qAW*7&8!--zgJRx8qAOM%C<~)3?R5#V9x>By0~hy)XcIXQMtnjqb5l)ijC;>}_OvUusxK}Tx#3d6_X^m%yr*P%^3-yU|E6WVW?hH0Uq2sE8mJHr1OdWaXr%5JAA9Q4O1Xs6Wb@8QA2KwCG^wb_1E}?-jz<Z+NFES9lL0NfQe)F6Km8*yILkAi?WZ#2Dq+=3!SDMYSb=8uEoq}iA#l$L|AQj*{W@b3nC99Z3atOf0oGX<@F=11TpuOuW&s$4=|^i1?3c@6aGz=V!QQ1n+yo4^D<A1EHtl3Tjs*Ops2WxYjtYaA-p;!z$BcBE*GE#E@k;bH<wSoy@|%Tn)a6tvp)PZ{s=_Y9$ZJQ{h3kRBLn;RIwR!MSa+p~E9m0c{x2P1hw6f0D^U6ZBjxN5bdZ222YmLw0GX)Of#=Iob&c~(u))<H?n)HQ{G53X|w@PYo{dSM}jBZLkl4N)o)=>vTwOKd0KsRIJ)Ita*uWxA~KapV7hWyoevME{J63E@Sz}N(%I053(?0MWo)+<BPM`B6&;AhrKxW{5Fn0v*{gIj`oxW5xOBsU-~Z&Jy}S(3_uK;$RZT(%^|?Il>1|Kb86*ujHWR;alKT#&_XCMPH{Nl?yZ8vUJ0RC5;mUKH{K4mw^_#xnsufmj*V#SSEf<rA1P=%!;CUJ9+G74oil&>!s`^#e%ZiaeB}-<o!NhXN3%dMgPF2S~k+Ts0a)m$%@Y5qdT52Od|JNk3=ntAY-C5;rF#u|t?>5y;mKYyi*ctOmqCFyFeSTILH{f=xD+!dPb+lYcVs!h8)K#_u!>3iO3!!-t@dC!;ubKnhc0i%ti}LK57q@)uy)F!6RRnKR3<;p!uam3pUBbFN)sWqfMGTT4bGEW}2fqbpV~0V{mk<!>oe2t|Ns0i`PQ<u|s7WrtmSkk`w)1D9SvWs%%YuSEpw#Qof+OUm7FA%5Lpl<?q!7(PTG?g^Ql#{w?V?S4+AIo|^#!-2q#qjds=nx-bit4Es4RLh4Cg>x{taiK}l0|E$HnuR6?r`rMMX!S%fbZVTR=j?$5p?6lu_BSv5<;K=4SN09SCf}7@A%aE8%^i-cIF#RG`otwOVVaN@JfL2#YKb^5j3=awUZBQ~q{0YLj>_AE_Mvc}v}ADB*^MbN_U>f>J1}^q?qp#kQAStMb*5i<z8wlz8izPDEVT7K5vw4LZ|<f*^h276LnDY%6`{Yg0HP%xH&SQg=i1W}arwU}VXDX8lO=FzobtCm^?U%EQ9(@DeH_?P>xe`m_F>*p43rMJ0b@*Bgs^@CBs?1Nm^S3nkSWBz5;j@f!9%(8qp1IN9F3P;sZQ@rLhs8P`5l!Si%m8X{Rr2f>|+OKq{JLz>Fza`*l12Eo4Db<0rlt+_i5geAYryNm&GMxCTq9t3=>5+Fv{K<s_yQqjAl1GYZRTL9$F^1qu5l<s!csatIUs?i$bJd(4{2{NDp;s?JlJX2cSB11e9KF)5^^9I$Qfjw-))f35HHwImZd%Ea#knmX8@9@l5dKa`u90cGTdrVWAe+7jO%YHO`d-(~ET)-xiDdZJ{+%E{#`7H;GzqrFf8(_?_NyyfKhSFQ5SAI^uV-hDh&F3M`<pKZ19+mZ?Q6`yPxZ71Y(?8DZo{r=N@?HjHACf8ieb8)jP9JzNMR%z<=_%dd|7ahx{SfLmZFxcfWaslD(zX+-DseE0C1$j2KBIcf-gkbx{lDVQT0_sQiX$%p;~&{zwQm@{vg2B5iJ<4UWD)lg*Xpbmx0A%+n|dofjKsntHQ@6D($#rv-6gv64a>8n6e`fcj0J_8Lcj98cFtfZWkfSRZHuVQeM0(t^MSdctz39nag|0scHX9?s(+r#G#mPVzTsXP2iI0V|Gu;CW$#6l{b=T01m*AF0~#?UUM>!BJD0#ZevKi{){##r?DerPM=)YIQs(@PYqB*oqsmX2p;`{T^demoXZK*mtNwqjpGVpY0at2~)mVAfBBBRbJ%bL{ZLpH2-h%=XnvJ5}gxn2vCbJv$PY@I2BcKC1OKcwJI5%8wwl`1p^B`eYIy23_vwOlVz+g_vObf&{`XM?uV+@w<EGhJ)t89EFdEAjbgU0dRya>>wdO<f;zv!8K%6!5n6#H*!iC&5IN(q2W5tm96=#47OSl*NR$5>N>%dZlx`wafjp$fFv^T=<L_oS%&(NiS-xzv`NXda6vVrN0?!>4ZQ6@39xnRl%CK~AL<>UZ`yk&7ib8RN5cbBRD|a?KV~=eYA1wh!W=-9H#|u(6@qdGDL4v-Cs1Eybjl*M&Qk;`<!T+D(v9UP&W?(d1(wSOn1`h{;+qxI1MOK<ob?_8l6U01iXj-^bd*mf9k`*X{7M6H4Dd8pu)0IDY9+@q^&w1^3K8W=2cJs`XoUR^W_yk#Ub#=ix_{r4gW!(LQO4#EO@5Ft|3VZ%jDZN*`|ZVUKQN!cvSKwfM(pjdJYd6&r9|J;^A!)lwJkoH&hg|&6K>d1&5=@jauk_hU2zcMT;tthrNJn70rGk$0zCi}+8^wYH`GwE#DGq2KZH5JZPliwQP+ZGD;+dWh*#g)VF7V5yam>8nM%bi*N++{$kVMk4l=hDF(kQr6$#fxWt+t7NgqQf{0Dy!+#DqJpMx-pX^$7Q%R)rswV(kCuJmLuD)mmRbP!%^EJPi@uP4bOl66}(1{=6SLAcqK8+yt%sr=?)mv=sL=3k{zLSju{Xo8;$--Ph)mTI_R6A=E$J%x7*&u*Z4${~U}Aw^zZBw^Gh!)I%Z&1P(U<s^-3_A|Lcw{oc>ErO+_A+BXCb<w~zq!k;Ht)1nFiuPMFS2d`5E3pJL*q_<Yk4?3?0PkgP!B*UkngRbCow&r~B{T3ke)Voxc_+xsVC`h3TBVS<T*P8UT2SU9XG5b@VDS<J!Sn~IyXzungrmLTbByc)#m{e0<U+4`@@Q#$kJNSo-*Y+eGi<i>4<8X_{0bt&;wdu77{Jhs9m7P{Jcjj+U-9EXm6I4OY369du`73owm&za{d^-+@1!-W+Z^sy)(l!M_}+W-pgc*a2Y~i4MGrJH?E8ex6dq}~YKnmGa1K5gsM`s!BEdG$VmJhXf~0_B8(eyPSOO`>xtE*fA0gt6)@!qTh=lTYv=dAhrBYxp2LdXllbr?bUi8}5Xn3}P)ur%4pydEfsE-4HTR1w@sJ-cXMn{CX6N?kDHNd~XIP8s_Mf`(P?GtqNH02W|+wR29w+T6j=$2<9(b%zy(*SKe|5RuJ*TWv+PrhHUV>-ja4+7B^_8mRuYb*+q&f@r++>Nh2oeeJ{8sw*cf8gar>d7mF<P9-bpJ7te2Z-F+H`I%Uj|e=GwP$&nLxvu}(nbz*y@z0T8-;YPg!OzC`Sp>BHMBaKC{p>58s_{7WW<&K=xZK|iN|GhiRUy_;X|`%0K~>IeW`YH6{q5hcHxAtRWvNQ2mon9yYwd&qxhPN;K<HXk^>_n2X3u0)sv^T<lxTyGvWK93r6qFJaOep$k_z&tS1IdKJ8d-XME-E$~tM3!&mkh?o{ko)MZ^=R_gr89g4{*?rp@lUiQ=}<#VSm^o0ccTrm8n#@GcOMUE%TYT^Q3aTSWN8hd$8_MC0yDn;tzKdcaU?|Yqh;;6(IAeSPT@^Ff8YRdSYd2db#3GgQ?ZS~rN-nw)cHnE~DJvQMzjV-tf{5tldA19f^ahnt!12-;;!HG!rslW|{Og$M?MIl^^cF7d5#nlW^rCL-Dk-(6%Pf55tb4{rT;;jNv!RR>5>H&>dZWg*Mq!j|(beok2Gp_>FnnEcKoL-vBKf;s9f(NIFXbi3dI(WIEr?cY}ad<wk64Rm^<eiS!6V3?WJwPXuP~b2vieQjQeBqBBlMpCuhYx!?I}P#oV4EqZ1!XHmkOFD4!71YjYUqHVG;c8s8?=mm2sSk;3VDvUBcEl({eh!=M69Hei=R^(dM1{XJjbAeRl$LYoIP84KWklF`JRl%8ysr2AUaKLQ`MIu1xoykonvdT`-3Z);;~~Hc5r2&I_p|Mlqnzw)4AJ7)CUp}{(xEFV-;2sJ#=%dDqd$-NpwF(b@F?lCzz{JF@=;=(i5TuHF;S1m_})U65?wP1N#BOTRa6g^o@AEofVLE3^2(AO&5lXZ<f+~26`f}2IuC?tD*PalZ3{=`a_E5exKJuSa6P~7(~s1*`hN;&}*la7X0@&g_=*JqJq|z%1$Yuu|%w+nyNr$?{C_mTri&}Swr*@Fq*94vT}ya^yh4vVX{9l{P}?AmKTKd%p9(E2^mC6`Uh5}tYNfag`PAZ9QdKq&}Cj5S8@<(^yRG57(Xc=&nId75nQLzC=`zu)j>X{oN$LU3#V@i6A;YuQ*ak2aj)}uO>Qt8q2y_y*lyNmm2EEwLE#&NKdnu6fIdFM=}@+xhpTi@zO3^#07b{kI4_1loP3mn2nLkWsy;&>8F#;2`SK<(9#nYEzW}r=PJA`}?M{Z)u<QgC%l-S<fAvXmFjfbmKe!0ZlgMqHQTdpIuJ|tG!$J+JL7QMtDx?eyS^i)`pliyXGRzC)NUE7w{C5UIB$vww^Dq<N#a|RZh$*}>jLKXkW%<XZi58|>`B*{MFM)hrl?Zg<!YOD&3cqIdg2Lm#GROv8QI-fZyYgg%2!0M+xE}(YOn(kspZFZ~8=nJ8<{}Uqgu;vWJ_i>jF+n=;o^^wCkPQKaay$py^@%2&6527=@bkoeHcPF!C5+K*BYf#nEEd=S2qX1<$*8fNPjP*8aQA;7)<K()fX<eGa~l8V=3%2L1{lv25)NZgL=RbT|LkuojIMj<J_)ZUAo6H;1qoGLR{32nr<d9-nH;DbWN0`?=&5PvvF0ZSTfiy`uC~^OlyJ|hF~wnDU}e9!t>*#!_aZ@B1NvoXdsx2VqcPw{+U#xN$6&>V#er<z{fd1#8zOBNHa33d?<Dd>(O;2Bung^&2xg*s_&kt25j!y=M~AUNvjVFo7z%iT_ZM6oo<n0DgK0nP9F9kJ+R}{$G<MHVdwI?IdiQLX2R^d<;xh356kQrm%kZTxq1>05?vWu+25XByK26HH@-FVSGd<b%6$f(!Bc}FXgXymqb`4i(OU9kguni8RTW=e{E7Al9O65lyz>~8m&V4{31i(=j8wP}g<{#5GK2(gNA9e9U)`D)klC970;35!0WY?d&<S+y7zAJ4BoTzqUq27O0jW4Q1<u{1TJMUh$(WwsSp$D3Lq@+$=c?uOd3Emp{DndsI$B^FdyaW6EQAlyomAIqy$9$=?MM)BO@c~?c6A*MOTpnO~cibR<`RH<zNy#4F@7`J#OL}z7STs#S*uxRlW(gwfw5l;M3x}NR)Osx;{#*(Nd;5_{yzT<vp2Nk%%DTj=C&8p>y)zWZ-TGPsfOH$wvfF<ea5r{FPfA|OERj=~&9S<P)+@x}Qw04i>2PvRw&IV^Mi6zi8|nDi_}JqT3A%+Q>u2C?CR=Ycdpsj@+vVN!RR*^6Q1~@VUbOA+u#qo^k{6fr&9bGda%v#d^;mZrlLsmzRX1I1SDD%~W@vyE&T^}O8q6gJiitMnqlvat92K<s^if9K74<?rig`$JDe_}*2R)O`oX<!|&wqJxISC1>SlSI)$;>eQUd_&W*IWNL-v(Lvf7Rn>M+kzfdMM-8_}|Ffvegk}pTs0i1%oD67iBO>eGwNh8$#+5ZrkhnA5z)WfLcTxM{?{iNYy@?o{!@7o#^i*eOfqJdFYg*!g)Vcz*86p=VZSVK<;!*@C1~E8aTejks-y=O2Iga(RTyMs)Rskd5Opa;Xl^UY^(4NO<Fad+vCqzy4MfVH}<rAGs*M~Dk#Ij3R4z4r5?YcY-a>;SqHfwGm!|8<&W`5UUShbN=!3!4ZxRySx$72I`5tT*mHBZk+~F#XKF8HOS@erg)Ve$fm{}{a1z*)ogQVFXR@#hJL1cMCf4)$<iywK>JZ;#m1I%uN}J_C$Nn1fkwZzKQ1qbvFE6|nKK$^P2A<9<zBfD9OEfuX{qlty;$#f^04)q}T#<hfjpc2Tf5h{fl@e?X650AeCl5-nVVND`J7oi$WDKsA#IqdD`#GryHP0o8Pyu6<@PRwMp^DlG^;YmQcY)&i<N}4y*ub&?;PwQQQ20rGfm57-?*1Q^I(fP~$6Cfy5+F;t{X?IrAgayfemjEkFWYa#nR9jtCz@?JepGar+BZB*+RuJkzGO+Smg24a-*GeR>Gm}Z=Y2|GE~5i8q(So?(HI?QPE?EzyMLtSfA$#CVWIx=THsd+gXKIv9<E~>7yr12@j+})_;gbxUNRHE<8@^K$IO_o*Z|O*YGR8m$zPWQ_z-EkONQ|)AKCz@0NZdRhc%Ea{_nPkofRSfso)R{6{#h}W1z?q-5W~KNPR(+_pcqf0=ftmN0-~8P`;qo52tpZy{_6}5nU(FvQrQ`{;_l!R4<W7){|O@JaYMS8veHR`yVIXq4Kx~sgH3C!Sw_ly5C?niro-^PlrJoR6TLO7SwI&W~U5L1d71vpoY;?^6v!2$OorI$fS*942G6V&p{rsu>vD&fxK9d_%Xk|f?+Ot^5}0w^RLNxl<04!rQLX{szEXbmAx1><BTM*6Czp0fRD7+12!6ffjQ%RcD1r>N^OBeKSebKtXW?uC^E*+A=uQKQ3b#mh^50D9KqZ1+_7V`r)*5Jgx7V<H9vn(wT-OX_=${CW)g6DzXf}_&_abqBBn+O{kujA8o?Ank;{*e`Ks34y$X0!#qSMvwkL!Nyh#eZdX>BLS-8XX0?EXQd}zsaS_<j3+cXx`qo8bYu@i4<udhRxV8L#vF_+)cl{Os0j(9WKDfwepwtZwkmya|p-J?nZFILV7*bSK~6nDqxnci4r%M0Q})@g}_-(?v<hgj+h$8qqEpcX4{5b1-JNIu2nkXAD5wLht@aAHdu+#7%&mjI`XdiKnGh<{?aGz&~84Pu@2*k`5X+KfHmtju@4s-rGr$GViJnDKGJ@=>VoWhA;##OKP7DisMoN(;6nx{MWiN6EgEif;(oFt=;HVO8)D3FoVVYjbNufg#8W@gzExc^c?8m10<axkQ;@tbFZ4#c##h(9-lW(t`SgIi=py;roc2rbbROPYS^y{NZaucpqgQgp}mn;5Qw?Ai$NLdfu8*Nduld>mh+&B<Wlr1T)*gt2%#=h{F@n01`P=Kg#EQuSu8B?l)5kCK1&s#G5Kx3{s%($|CUfclJgsG5jW@dmAJL=o86@_`m5LfQ<ZxeZDS(_=LYyo`UxW<<C}Q2{GxGKrL<ycJo7yu&;8ws3&Jjk~LC!DbOq<*?8uR6%XssOWD&O%qO>;DKHD=PSujp>J27*?ufkbjM_YG=+G6{PEjxWNUK`DPX$?~w0*N7AXkFH;C39`5uXnj1qLAn$e5-xZKStR`|(D76G0uDJhu%LpFUzS%_@lH%rgh9coD3~P-;r_ekMfL<3&w=>zR>9JH#xobN8;?;;cTjut}WgEM82tHUftL0#Dw>a-J||#pma@ugJED^u_?pTE&w#WxHJiV?Hb^J?21T2nh?-ehaSosthJI^`YNAEh&7D!}GuF9`85}$>N-kH7v3KK<0CJ|A8>wdlBJ-dD!s>GG8GC58R@Pi+wOk7aY(%z$+i<(;eRNFR<mEKu!p4HuQHT*ee}GkAtT$DF@UiU?$1thWIT0ac~yU3usSe$B@#&|79mQ(WnG#H8wzhb0OH^`$kw&$qK#fRu!~#ll5K$U+$h59T75d`>FL}$2)>-i+(O#yT4_`fTFEjvVIU@op^Oj<N0Jb1cpo6z?w^HypfBoq<0N<74k=V>5`(9+$Du;UefH??8E6LWmlT9aqojztKXdeM-!zcK)_5g7L)VF5`+$6#1x6hfJ;(v^MXcqDwV$mNL3eGp?whJG7LXyz)BT7e+bdLkZff+*Ik~}c2FplJ6IbJP%CWW4vI#>mj#J-RUB=SZ<s16c!)}EkSx}6o*O%n`OEm{#SZ0DPnzLlCy};BEOaj4p`X7Y<}o~#k7uZ3^-$hUv-Hm0^2Gs38&ri03i&cM&FE5@P^uEv^-~AMxONNmc4fb5d4qpHfcQ@6u&wumf=*)E%1Mv7QZ44B&TF;Iu3D9`R`8SUXYIyOb%-kq9SA&pvUDpX+vf8&p}a-57S)Nf#ilFK750YxK%`i@>0$3_7NB)V45K6W0OyHVxeDLOIboK}FLsq#0F<~{JU@XAdeLi^hAls5Eru2+&_dF!%eV>FxwaSF-+Q*%+_4dS({5_j`3;f;(n$$uWhAO2kn&<Z%vKt7+CT#lu64UwWW$(o4bj6lck!`&TpyRMoH!r$g|ba5Mx!cBo%p3)U>N-#qse^!x45v*9P7FBWb?7&^g;J&sI6EuemX^o3XTg^n3^S+U(wo1bFCSp5B`+DcP2w3p)Bo*2V;In$ZQTaIqRmsPNiicDkMNu&r><E2fi+J@=a_7>Ou|N0Fy3Pbmh+~F@T4^#?T9}gJU-IkF4;jYOtiJWd&GHIGmz$b%%V1TB|^9>b8@Q>GjQxr>%VG7Rqs2RCO@GD~?LdQdmA1op43}Os$7+odfZ*vJ5U8QeVJ^zr-GH!DL+fR*X-%`zQ3e67SxXtSvZ<d#K{f`xMP?L3?OYY#;v2(pG5#3Un?+H>=h+!dTp#>gP@Q@{$Lm6rNTRN(1n5p?v(c+fxYLgf0Z5#bW_b2I2=XghKCZibg+GTH-7}Cpj0>34p^<VV4nOW5^$v(q#MUqsABL2+N)DDPhLzQ{CVb9)f_^?r6rw#m6f%XY5BF{Aa&i*?p|Hvzu@M<0JFx1N;2t{ftP)Eo2kUvpZy1gTfq6QiG^FU0P^;(3oJxPMpmFI(>HW^eK}6;^}jzjd4%3jEXaN(#nWBY`Y~UWStnJ6tuY^2VQj3l2Tk5%&bQ4*B`zDPZXhI%xY;<j0b^2K&Z!8dCFkbMD_HZV7U|@EiJ8}5E~p3OnEcP+yP4{0Gn4}&I|ipo;KpnNIGylj)jQ}L3noU!asqaGja;;p6#+Fz0PJAC}!=ssdv`Ka`ta40HvHI1S2bI-zI8BkZ?@LP6NcqQ&(V3Lp1T)s)_l)+`yr@?Uilo^tuD<cy(D{JH6YE0A2L5!R99dR6-8u8E=)}4q%{SeH$3eJ_5wfjyyh3wZB1gk;3;9)`iA%)v(bDw?T^7&mtw=V`O!xIg++g#B@iiVH|dYC2zof-g$kzcjJl^{vuxGv^d88UhMUxKWOEdd4_iOASAqjZLc3eapgd+vc#A<3m1E^xdRV)J1;<*^QyBX$93o_I@P?1uu6zT_99#t+zd+m?R3^!c4GPELjobVN3F3|rZ!|1K1?9bhpfUn3}!VJptg~w%kvF4It89T^dnu!aPs6<ZJ}Ico>jL}P+s-IEAhLBXCs<)$d&w{S?`oIXepO0M1-V1ObNz)Rkh}xXa%5WFz*<qfowh#&<sWVc7`gE)Z<19wmom^m&J|1Bdxa~Nio;LAGHu5-8&x`I~QW8@+1fT`r??zUhtrcuR(QQ&j^9QV#2L^m|+sFJR;?skmm30t!Lyky^RS=P*~A}AB}Y^i~l?^Xr@1c7a-HyK;sRKtVgpfV4Olt>tX8Uv|j8U`Y;v!dA=GpQt*CQ%s5=0nU$s|CVk7d)y`?Lrdu%a+fdoOSUI^3!}$8daA84=L=h2B(^G7N&8*S_i{1KzCIKk^aA+m=Hz7MdZKTWZ`>6I-$xZ+7#|J)T@f4wi=k|&eF2GIsO5t4%$Rg-fuqaQWqjt>T1QF#00nwevKE%GrEy#^APSrm_;6-9Qb{w#*U@kF~Gm^Vb+);;ZF|sjXkna^pl@sg$!uS8LB!&!f#Y|-i_h_it?}5vya_vYZz|g&q+1DzU^^N>oc6Ro{ojPhMogq7b&N`3>%Qf7*)Cf&myS^CWOm@_qK?CrYVGHP|9?;^>_7x!BCf#>YNW{a59qv!%J*Z)RnF#%b!x6;SLDY|7^#EehT`AxXuzv@9luglKoyc*CFtbz7@w9YQsbB&bsQT;dfadRF7AYV!)u&U{Ab6qflz6ih5MC5eTB%IG4?P<Q8QTr^Ic)R9+bl40ajdnOOhSW6bpg7jW9ZO2+n2G!L5soY9H<<GM&s?ylk$c%&!$Z^{X3pW#0q7AsodNj9=$RSr}cWaZ)Of?QX$SA%HvNS2NF813*nE6EgX;)yhik-W%MLZ(YH^#BSo^uvj(%z>Oz4dCtPo1YwOjy*dqyAQNk-dut#vI5KURFqIH7}6Ajc$st^>Qe@(i{I!e7R0raa`2|plZ7}rnwt78`}8<Mx+$eFT_3S))la=!_e*mJcd!SJ@X8XxtjM3~TQ-}9>$TrwOM*So%zV?n8#jxvoXlGBkWk9)hK7|OI$2K7@TOZbK~b|BOhW%qFnz_Cw7HRgwxD%6VuZIbBRp0DY$c3{NkYZ`jDDYEcLMoXIVZ1$<Y%q{V$<G>?OZ(bx7eIq3;l=aik-ZpJsvo?1h$f{I!w>5xj8VqLRNiU5?y}u4Z#p4MLYZzSP4<u1mmLb3&U+D+sA-Qm7B$Lb(9Y8J{SiDgNH94=)G!B%v9)EUy{R+Bk;q4j_d~$Q)F0wd_8D|J|GYZt*P&QDFX!rRRM*~H^VEi|LV|Q#>mY<w<2TZwH0n&BhF1&s4VItEYp0_^|!2xnwIDCU)oh#ohj$Nn$C_!=g2O+4^LFy$o3+1-$tQn!RokF}T6egU<QwiJaAzb#x3AX@C{N%X_NezSmSAT2pzpJr-Ja+d}z2Md@Pp-f0IWr*MQ;HtRP(Ss@C<S?5q3(v5_KR!E%uM4y*;7keSfQ%~nIIY5gD`>Bt)>KE+4-7THpBxMqqVc_1px(wYds`C-D3Q}GME@KNbN|TJI}uAz{BG?jgvd?SaxJRProyd8eX%3UMyS#p`XKl+zhK3Z-UO>4`Ixu5M_q0-p?c%huH|aM+9KZUMxu&Wvqi5E_QDIuMLFv0^P#z_?gG>$3&_CkaXIhyi?<Q;A3<CR)y;?-t=0`wD(8_q~rn%W@U1i4g|<D-aZ-)_ER%dE_mTkzMNC6>PaH%VBNoRaYmF!<(*$Lj7K-fQ)>fv8I;!G+2BBt0>iXeA7m6n@GjesAat(~Z5-^ihR~DDA1~mxC`i~2@dq36c2qEl)Nnng>!c*I>etL{!egnOSD1^gf<e;EH89E;@2>%%POx(3t*(N?Qbwq7vEzmtS@(^5jg$@SEghwK(I3x9xC#hRm+X=a6WaT)>dHXgWq0QwJK6i$mA=UEh~ZJZwDz&d*u3g!7X7v+8zPO8)D*lV8ukHJm^kHS11SAi76}e06P>m%5cwWF`=%xyeB{9^xFsx?#Kz4g({_8w^nJicUJqU#o_N3J!)f-Dc0H^zmqrrQYov}F&S*)6*pzK^lAB25omBE~D_q?huFTVr(g*YIZM}9O4tK*S^}QR`j)g;~G;92fZB2x}&^M#xgUlpKmYRh?RLf=g9p4X5qY5$&ipL2HOB}YjP^)`mPpn-#4G<}-D0kGEMnBK`++YBbTA@Y|OcpaE?uXDBwL+O+vKWFL6Q<f5{8!(wxf%4a6^DCLg{EFFMAhHFDAEgEb)cHeF3J~MNOdA%sa-1n+RG+az)i|O5{vEXlJ!N8tAhFYT19a5St7f_0bjth<Br{!gWFZvCj5!kGKn0tEQ`=82s>d<42smCXz<)VgFIokbOB`7){MnR8&L*tF3?e4KSTGTgN~#94Lo&-?dD>j8AAyI{lo+6Wo2N^YHG=GMM({yn?zA)ZalR7zZM@70&q62e{y4}1G7tHu42|ffz6%{U;?D-H#p8{)J^<d{E;!f9}wmFUQ41{zSz9FXEHD(`v;Ad(iBUHW~Kw7GJlkyFY^sl-a~S*d=t$(JUOpA?+DQbVv?Ka%3(Q{f|Y#JI388i1nVA^j%cGk&<S#@e7yrzWV1bXk|9=TH<<a?E<sF!b5%BcEkD`>?0q-FiU<0nnrI+^V9%Tfhv)5%MCr;vV}qMEZTD=bTuKOa6X^Z!-C9dqlev9<Jn70n!%ku>&(%+W5|T0EMJjEFu*i)$Q?^vi#B&p#4rXi~y0#<>_9jFxj1FFV0fo;wgRwRzy~Y8pmNx;;*r{n;0j#I=w9qAFR+_Y%W^rOVnEDECYZqoryx8jU){7yIqL=--faVS6f3y_rLse64iH&>46PId&qo=C46XuCd%CGcLfi0obW80BCh1&1I@4QL(Py{_dR3S9h(2tr7`eXwJiy|;}>3)7c>t|&UJM$Dwp%zsrm|gBg!wbAGLcg*b+nC^uH&NZj^w^dMAM>?r#y18_&|&pET8R!MbV(P4R&f_}KJ$W%8&R!I>t_X-HA#<Z_v9sbQ1iV*j##PSBJnhcvD_5!1PP3MZE-OKz|c$e-QkHmZU4b(ZWp#bP*NbGj-}d8jJByYjsR#317QnjcxfV;`<Q7~4QQNRAyES60PfCG_K#q!c0UkXW3O+dO{L{Qr(5s+4rTji8Hk2JN=*3x9G!Tw(trW4Cuo;-QrB>b0A+B!G0s4@CI%CsT(iKh|9vmZYPt*_jx|6NL&&ocHAf?IO)>s7F|5Ui^v*wUtnbbE<ose@F0CLun>Rb+6O7%Zz65`fj`^Jz11HeSElA5dBBbSQdN8~4R;8y@z<Yc-ZdtBiFZyco19saD*6~^Cjh3-Ga_xX_Ge%^gDk?HF1e_?DeAw5k;ZunL?36=&={>sSo@sb_VYwsxkY*hYD|-tbrsH+-)pc9W#BaM-F_x$LledL=TPkzNqp~>uGyDpet(g@z*dNG7vvQct)FJdHyg2U<#o{*nd^I7kiW;uckN3f#_5|Iy*Lh<q{L08C!`OJaA7TL&l9Ldd$~2Us0hG<?dl<fdU5Cp<hG+O-z2zq*(Ive*UmK1uh6gpq<X{&7#t9}5R~c1ByrjBqrrLNhk=_cd3Q2QYKE8UcjSZyq2(1Z+EHVy!;dyokr)_<NC3+fkf~LLh&pL7#ESbXFh#)_DKwH2Ok#`Zq!W*;8?rB@)=1wnf+8goA5H9f7W)0QdjoEkaZ>@mUVIIL`Ghx_9tpuv#a?9IQEU-&iUaD$Ht=Q6F``u`U(Qufm!FI00sc6*!wN}q`h5-Da=k79QQ7v0{i+~pqYHc1;WBaV71(Xg$(4S0?GH+A5HX3;oiDd9^E2{?J;{W)qwaWf)t+HX>owjKuagmpb?It8?>}nHSszfFbjnbz;gN_F(s{eogch6>Ju+#)L%-ZKua*PBm)v{rO+HenvL>2yVJB>cl;G#<zv6jv(ncw|%&CR*#Z6r`i09Olsj@<9gyO4Dd0|io!<-PByvrlE49WKRsaH+t7HjmCW>>c6VZh9f)Uy*X|sdO#BP%K;|*I9L2708E0&?tQ%GMQnLJ!K#>;A!8@^0Zx^<%`dI8{KNQ0#Qr<`e_Ba22$;>cIgzuF2HR3vy1l}OJ719CWzGQ7~}j7&A}$j&m0bXs3#P~97$C4oDr=xhjjCVW+K6sDPt@x<GP&8cLmI>MavRoFfI~WM*+B*@EI#Qu#~Ie>u}W%f*+>$%l4B5_}V;Pcs*VULiAPVvA<oW?iSCPT9M%B5JUgY#~AVZHO4^800p*FTmwtSr+<Tf6JRWeRwv}Z@`S4#w_P$K`v8FiA^|l32Tlv+Z4<riM(``P@urVSQ6`1t*I5?frbr_p&^VDnV00Xpzf(|*CqZNosT)=qx@rsMbu&*v{E*B$4F9JLcUEnmCXef^%?#gb3p%;H0!F>31gMg`_PJeW2Luu<&f-ceK|PqTdGh-2AoA-3AmCwh$p7Kc5Tw6uQ>(D3E|E$^q87UMo+jA2K=ema;89#WEeqhK66|9_)r;jA>|{JzV7M?xOwF&U-z{4%S7*}m%}^@EWP{P@1FX6)IW%StG2q@;?e5+U^27Wl%Tb-@q^E~*^t54t(?tIWQB}vzf+sgwLFeO)Sk(c7(lr0+Ev*hRY}d?qsmrF_|EWzhwiJ58WnT1JcBDPcPghUw`c>GwT~mBDX<9}vY<q{r5^glWta~Ga8+k)<;T+`{@?>G%XbzS!b0D_8c$<E!nsKa+qXc9aBEiY!4(aEfCq*hjP}v1Qd0(rj3bGUJr5eBfn{#F6QeQaN6}_Mh;9xm8x3orybV%E6U=#hn)NkmKFICcELd3xJg^f1&sfA6HBm+%5j8UQTPEk}C=={Sg!JD<6@dpJkbghtOAk8I*)QbVz_R;s0xgNb>BWL8Vn>hph`_X|W9`8fS<BS7v$@7%&^D-(&${G~L5Ez~jTG`le<A|f}?und}Oa>a5{ScsKz5wkcsA-ZBW@)eO#d2p@UG8%H@i(BjbyVy=)N9thH#Xf{n2@+Oxp4Wr^rNTV&|N9|B8bcQx24(hy0QnUCtr-u@#g@rq3`gDiKc_Y{RUuVHDf6JJK49!qd892bW%oc!HNRr=o*m=N<9)Fr$XsmP+`khFNzutvPMC%hfNHaiMGI)1Mp0rIW?-r84JM{TUpNsBqn?}*5qQ~>5bq~2$I&iF45)PR9&`?;OtRukeVz0C&VCfEMV{ukNNK8$c~VzOJ6-IKz-Sx^xJJwK<B#N>)rE;vu%vX-;gXXMAA@OVXz9mYjp6h%I2{hwf+a$z7MrGM@H*d^q!iPlS#WJ(u)y|NSsI?!mGlDw}2_c1eG`p99%06uhBbm#=uHx$3u|H7Ao&&iKUIYttgnL&B0-<XVkguR6KxFCF(VhGcM!T4kUn6z759_K>f~7VQV63OEp{P$G9bpHUl^7*VNQ)>Xd|Nj#ex59~Q|$hKPv>@mae$H8xv{Km?4s9@TasMSD`UQ52!blsUDfKUXc#2*r2xjM#p&Yd6HLD5cz71UGniwT+bq03WNo`qc~<B=!9W56;H({vTn$-hLYJ=AC*+AhGpf5;#@hUJuk3r;i*~Lyi#s=Zw{IZ-bX^Ln|gcACHGR`|mO9CPvryg{+I{;(-0~+CT;#J(-pm#_eMv%gZnTd5osFj5K)YE=P{y3YJ1elb2riZ2bg08-|gUK`hJXJ0d~fKkAAP-H0gU5G0b0f4pjE#atytbuESu1tim%E>NB&=3+z~UzffC<}Z-3e4En9xAJM(`kAu_+0u!c%sjRuzh^^pQ*MB8M*CY%haflk^Od%!3AQD7fKjGod-YD-x)KcpRXDAVpq~lQ4=XUCbv_VTRD=;t)R{bBWEv62j4?-~U>!?!!2--S-q<Z>1@~6=Rvv-^mGM{)UEKp+M_m1ZkPa6%)r?4%;f?-K?&8<t5J}w`hM@Fo=*SEr(ZCr$*^Js=7mYgqSLbiUD%A_i+fZQQlMQMk^tI}#o(U(irS^)J*34NoK&Ms;#B6>G=tfiZK<@^(dZdTzD012Or7zP=u|c*7*s~-9A}OADC2sC-W~Y3?yp%*G1M=kqlzo@kq6*;9x37_~=J;}ofP}dmH!A9{p|qFsDWSMYEhKt~ph;09K9P%)f+36+ZtqO|Ar}jhwb@^8wV}LcrYwuYh_%=kFPbZeC#V+tSUL1Q)^!yK7#nM4cZ!lt-bw)8@JcW<e#LZ`^sUjbUNF|UhhqH-bm+-1PaCq>o9s}eHzqHQhzT3p2j1;4@q<zWAyN=iCpAsGfPhPSG62nk*b0K!M6JB0)r%b@4ORL^PSp%MYObc1Wh**k5X&X~CR}W;a$>{35+-w`oRs!Uha2kqYtPhl3p~W6_D#F{srgZSW+dKv>Jx=lV?(|?nN}yM1#HUIc7!bjSY4ylBq#OYM^(yqI!aQq%tOr6k4-o{$bk&i!s%ouv?l`=9lYm5NiJ0R);qA<!S*`kFpO?l*YL2Q`6l?GYgZDAsI4yWSn;o{g|xw$ho4yrV(rjFwoz!_RHR5M!Vh{2$sHWpka0In^yOU(Oae#EL)R)zt<bv6deHUh#XUXI!%}G3K%!}aJSggeHaX-^%*V^H%4B+G9~hq*h}gdLT`*pU#~7lk`lstOekU6|q$I(6sf|zL#}0xzMJNliL5Twbu@88zC!hR5jtQmiMj9cvPn`}LV+jRCJQ*`mP7cAWk(Dum&F}a&@Si>hgswAXXOKopB+#_Z^!{#ywC7QTxuTmfaL$B4M_tf98B<e^e?Yk$1s%({f`U_r##xaBvG@<Ym!p14ew8CeqH)JxD^#B;o30ske2w3Fj(*;mbco|%ts1m|{BaQRt%3)?jvZbw11NyKf5Gm!`MRKCX#^fmmantM`wHn0B)ra<{Wj&OhnNAy#Q|YBv_7r3s8v1^GK2TuF3Jd81Ln`af?^a^Q5cL#@3U0kz6X_T_g?J<mw!ZdsVWjk_ey2s)UcIq!RY%qXmz8Lz>3;_Q3O^S^xo)gx)NZo_TxFd^^%i!8>~qoY)EZkmIXX2@37hG&X<QDO-BKaW6SX08S-X&@df{GK@2vYvq0Tht9Yq<nnwMWX$5J3k`GlUYJ5OzT)G8vLYs9Bh}pttBo77|5iCJsK!(K{;vZ`A;P(qfJ{VzC)T|8BqFFzS6d~|v3+oK{+0n*cNCLlFFszXG0EfMnP1B@-4UrK{=TTaHq1JmsEd_(fy|z5Gl>8O@1Y(6aqQ&p|s07F=&}-Q%&9PZ?@LN!5+8UOT8ECUYI6TCDz2?$Uw!&2r%(7>yPQR#NWd&nRS!{%=>}^@9<tU3KGpOw4f?g6#bEoVGazAZpUh_{W>mN*1w%b5fh%$~&7_`O0cu+*Tm4=$l1Z1n9+@TG|cZzT<nEjt$Hz3SH<hmXHkQC!;GelL=4ufz3{Gd|u5vB8c!U!3PzH6YPx?*A!12`n-h$0aww=94?W})?5=dZlD6#8UtEvhb0l|Joc6gjz>#537oDCI1th0jr0D%>X9^&FU{H4_)DxE+ELV#9yUz0EEbOGUNKYFtDZr%?|dIp;H5Yx6l;*qT5;82&p?1qdyq?o6}OHF$};q(kmOfv1+d2tAI4Qtz@Ch~2qbsWeS^i%TD<uDapRNFH1#3dKfeq;lp?AM5ufGp2Se%cZ*zQ77olNHpnGWQB|(>ssExmAWrk1I^p9^)lswx}qoRqkrsFFUfIW2&gX5di35OBV*!13cVb94tp&~bdC3?Ly8@KJH-<ZyxqB-*LleNS%MQf2HuSs#a)E2h<`XatA<t7flv}j)N7n>Fy%K+`}dv6S!^M9%fK9hZ~t0z0{6XZAlN$yBICB=MNEJqrtYyG31tFhEfqap0DHpDA{Jj=CvmW*B0@p|bA-!cFI5I?0fcAY=nd3O=y3G<pkOfcPq6o+$Asb5GBWLauO>%bxW#DWc+Qw3T5a3{s+#8&MGn}YUsn)IgmT1yi(nze{wy<gvK<ha)L4%_&$|CW`_jlpz37_&Z1@ZGQgVF?YjzV7A3@MOF&Z{K$Nc7#0k29h@U7OUyA;jyeAjyzJbj15G*2LAQ66{!Y7wjyB&B)Q0KMaYN!H~pHFB^Q)k;nmgaD<?k6o=#095_mMhdvnj{yb&Qt%_cg+Ny#B~&@H1Qjm_|9CH?VC(8ZHj^18v#&x;NJC1&yHC3F`W8V-XSQ0!QUln^VJyDY4Pvr;tf8e~_ASK&0+$aZEl{?p0!UxK*%9?4Gz!ak1BWBnYd$M8MP1~h89N@N&()u4>Pm1>|K*1aW_W<LzZSZL-3%@p@DS^=$1?O+R_-YKWJM(e)kTSJTu-DnEg~W0bFl{3==esdmev`1!T%S<*qNSc{Ro&3`S6sCU0gOSaQ&yOUeL~#S?FGK0urhEt0<JzH<IkIFZKtLRbbBr0sD=n-@P2X%V4=mK4f|@%JfDDCD-1TCdzz)1d%@AP7ktNNvZ+UDvwhPV}zsH1^R}jlarrD9ZFRNhn>%8Fu71UAVAF{=$x_IfF+Tb*PCMj9I0R+5FCDaFrje<rz;Y&`g%-|0rIk{XbEf|EUjcMJNg+ugxkGUJONcW>^x4S3$EC2=?h|*b<(1E1EXo|1L2!4=h~;bMVK^rq8C8~aP){9NKA}&^K2Ob>s}d1G;(ps%VAUAWR8QN)(3YkaN!v*)$cMq=rn!t9~S-p6)bQzS@3+f5#QWp9hrz;ArcvUCg7-cg~2lH!O--S#=5LHHxv}>f_vMZrFRdoyjIdOsJPkN<t^b%@f;K#B}sY96m!jtpZ6b$vLic11iYCQTWBY;Ceyl>|6^{ODL4COLHaH^QSxOWrKFfrKv0uZ_Qiw1Gcsuoh`0^J%Dm*net<{gB^e_4PTWz8$)hSwNRb!Hi6tO*aEC%P1{n&Z9GB0yz-Ai&ypcgg9qv<U9E8wKl50-a|3DljTQ9_1tnOaxY`)wiHWBn&TpRwO7c)rfGx_|4RMRA=764B3c<dOj#NrqA$KEX8_w?2V)F29HQ~PeN2T}CL1R)CA4QWJ%g($p_JJBVWxrOE9Zg$^I`KV{~YJM&_3&EJq6z{3I{H&TeI!fHYEtq@{bQQ_hoopy4X^Txda7Vdn)-ZwNm*NrtkqRnVGh40%0iPKu9@0A?eX>Su$DH~b{oBb-X13=iQMvnKoA;z}UJf6h2jy@76(?Z*s+~<l4`aNreh3n)a-*=$lCtn2)W)oD$m?$>xQ^u7WdGZoa7)^dx;Y83m9#kbV7k~7;H9upP}TmxiVSgi__b0*4u))ceX%p5o*a}@TA1=jac|m`B6?)gAY_EqQ4+B`(>0JVw%OeX3bMFBD`b_Rhlio5G}GqTiimS`qf+cvregu7o(j+HOWy*}*&i<GTy`2H9hdF8c}*XU<nQ^3a+Ckz5`caHZEJl+&=OR6A}8+|Ir*+b>13Vi`y7i`%kk5dFt&fR6&vQ~SWb~<p}C~VubI2^OxB%%wTwa-=GOR+IY0a;2<DkF&|p(=ykvo>NiN~2b=OD*ch2w~^Sb=rox!wNG>Pd97#mpX$_8LYRFmln%j|_1<ot}~80#rYn^=S8O(+r=8HQ;w_v?wrh#N{Hg(Q`#LUuZtAo{z|@08`sv%-ebN`hstkTE^mj;-M<l0ospVH`zki3R`uxDQ>BSJlutYJ&!OAi)5w+dC8qiy&@}w~$!9a1|>|HP+JhyP8=^SSofxOaW~KJ#!M=kCyPINFl(tzu*WnX?(@IC)9w6O5XVnr|*norb~qF+g3i5_aCy{%%#lX6s*YwI@o-c$<Gm7v0Jx4L5$$F8<8o@5eLOLLVCz$)ehU#|6PG?q~B>^l;F>Lp#xydeiaKIp>SDCP6-U^!-CuR^=<tof<7Q>$)aN6`F`z%a(hC5Cr?Iz`fk5q9eRd|46)4cKKw-ZH%nc2VY)lLqysIdDDRH2dzsIVx>|v*XfYI;txkgTL?t~uKgWl;AV8B<gsg!reZQ;4{6iDChRfQ&W(Mc*xTM1+GeYs_on9f=k$(!~t6jz4yv+Up3ZT(RggsI-g%SgJc=>ZK)`FN&dQNOlQ7t;>31(*&8CyGhB|A&PTEAaNER-YdLaF?(@)!=$n6h4fXeyHqV$c$x<5y3BBv~57=QyNQKx^KMia5MO!qI(zONc+9vW2+pON|OeNQaLzeJv{O><`mc<>iWRC$N~P&=&l!(q6QUx$=j0S-}A!?uW){<a2!id3iJaLjRUkcQgEchoXc!K@7G|2Kf-%KH8v<Ozrl|NQm<pY;qdjOWmq>%JD-V4Z-^r|Cm10nOBrM(04S>YwQPCDjo&Lbn{`$N}u-o26|XuTaX{25ETRS-q(I=ilaW0JqmaN%Id~-1R$hqgWE)krq`_$oFvD==t^>N4#HT|#Q+3)$`SIZnTZp7A%7Pyvzg_?K>L?;b<k9pYwSWp-J$E@O+a^r45q>YI9N-B@={j}1J5hD8gukL@|n(s%%NmrD>Md^_jq6bjEM^uMm<BRi~#@%pU`jiK3KXYy_NwK9cTVO|8#jgL59hsKQb1hqNXFJHltwJ&QyxXC2x%}0EMg+9$#PfYm(vJ%co8sV>K*`{ImU+!u?5e;&BYjf#PqD%-C8b6Y3Pg$mFCo5k+_1gAfp?8Z;|s(Xn0qKKwPz*e2~n;fY{Td?k!Obdt;Q`BEre@xs}yaqTKv<V19jKWFzXBnKnqWOMeF;@C7gn6$4FyU|IWex)1WbZc`-w{C{QwMxD*QZ4#DQkA33DIlKXC4v$D#$q?{&-c>Y={GM@$P|XH?RS1I*&X_Xx5#kHcvN-m$^1*RY4LKKUpWluMuH@zWj{Uv5TYey_qF3UbE^%3j%t6&J0vO{?~rc->qTmBU}IkRgef%uLQCZ3*c_mbGwg&fOpngR*8zjG%lL;x=rS*mzZHS`PeSLw_zFY+P{+!k1f)iu$Mra0E(Z&q|FYPSJH@xvE~Tl>zHVDGdhG|h?gcArUHI#DrDvFd;A$4ruCRP|$#p+3P7NI()$9FR0z3`LtnB21A5d)tE2ODXc%+#eqK}F!$;9g!?1xAgCTu{-3VrN`;%1&!m#;*k^7YoZ6+QhT%mEz|VV1*<5W{FJ4j0o#`~nI|#DZxNJjB++*mkeprrsw)P-Ak~c1@3$3c#dUz2qpI@fj`!ul3B7jh!xd&1CI!gD<XrT2LsJkFp3IbTyz(auzxM$j8cg5Z9_+>T_oZ7i-hQwMS_P^qqV=yZ`;XMe!6;gWL>xnvp#0=cu?CXRkUZAe;-*0BH`M22YLyo{G#h^#9I74yTo=y6Pw{H!iR!=hcu9ESS+@X-elRw8-!E2}|SOJQlAfg!B|VMS*5Q1Fw<2y|zL$w<BOoNT#l@f&JUMz*?*}9NXHscHzX|vnIS;x{E11H7QEhB*-=p7TENE{|oM!TH#m*XEC~feKJL(k9dlo?2B*zHuB@r6nJfj0A)A@j3Xz!r1ykM#dmKt)0@cBEhs%b%mkjq$F#re55hv2(~ecJVM?XmXxEu;4{OFMm#7WT57E9|b9hyGmSfjBgz4L08DLxcuGdi1L5_H1cyyjX4?<#GQP*!$L!<FqqyH9l1ctqeteKQ}B=6N%;RC79wsDJ!!C&PA%=yrSV5u8p6~}^!6bQrH)j=rfRINs5&q(N4iktf~*y;(&8C}gWaxYp$zVDdvSS)6LW?v^qDl37NT0t5yi9IHwa!9MFpO@#EI%R0%Ky;mipDy4<9$G11|E)bD=eb62ICf|{$yB7Ll0V_#S`P%e>k^$|EMdV*8)V1pP;dCgS`w8NjHPWT)~$`@$gTgH1zkSoC%@naV9>w>?0RHW-gVOBOxf&j@-KhA^w_O_Ua#NVp8(BRMEu3tEcgV^I}7K;vxvMMAqw57<P6&fmB@!C!+uA*3=?vCAg@|-4}tVJmOeD!N63eo1&e_ecwXxEcU3ID?!2$B68jok0Ik(NJcrdmm!rn*HAsk=p6~X#H_fRwUV{9O54wYdnAQ|IG7vCrqaAFS^l3^rhAt_+Tg}8hzQ{`Gv@N`{DN?Hdkc%Ag_I>Yb;r?GrOt5sSprgV3!+@q0K!^C<SE4%%sQbO1j4df+d+t8s=Awy4OwBj8r>~bHoIZ19ugP8;`)$9n^g48)FHuP?_T4xAc?D%kG$fYW1L+$0CmUg*)7`&f=9`+@?$eKGAUSYgeE~79Lu1E39#dN#0N&+i!^okDQA;Fwt4q00y(v`lF3g`>qO~qN%m}CNiYnTMwy*xl7X$^lA-Q33PgM=ne^^r4^98F-0BB5PT)vsnR6V@V%eSxb^huY35HB2JHN8u*j#1P)9?YG4*^c0@HCLxjC*(9SG$mW90)rhp!qR^W?6caNKq4bzsSF@iQCiT~2#T+wyt0Z;+Uc^f>+&50%0CIIiTp>4Rb(T{gT&oDdqO!U2<1Ob#^SBkA7&Z}N=)_6s?|ZYL7`%m{uR3zXW=2-Cde(;old+OJ9Lxzi3dw@V)otg#r2qJxIJFHuJ<eG2=Y;OiF)r7#RfRm$x?9^Kn`&!WUHGsR_pAwS^^yiLH9hLrzdM>nx6QVsUg1VkeulDEzrd1Ng4pF!Kk6%QaN=r`#2akPu-ixAqnMRU~-#8t#tXBx`H)rp8n(I4p|<W3Z81w21<2>BV<AF&zjIt$$H`kg4ZObkl+b~{ymX-GFYL&w^7`W0G^IPwk`o_kgBBY3V5&0${8Ab7!7EK(HL6_r8%WM#`fXBfi;ms8n6i`4V1d|Lix>t`fzO#JS&v@snv|AsWRXevH*P?xte&Z@C(X>6J@1%t-0P+peVm!YNIS+BO!0s+O3V_?@|cO8XaBJpvAS3MK5he3FnKqNkuoN8Z3{X=?%d88xI)+ioz^=&Cy>0#s|zwuxXB;I&X4G4O`tfbIu=a(fq>P4r)D!(%}2Jz`_POhTMqdDJ+}piJVwh!tx88(gc^*XVn5MaT_SiB;8fhF6MaNOQ@>t<ndEUmjkZ<D0G&6pudb)?3LZ%Z&LU!JVO>S#o~6x1US%7eopS03KU6*4(_?>vok*1p;mM{2g-3}o}k)oynrFhqf!4hUZ8K|rOuEXKWhD0&T}Q&bf<@S#Pl~FB++>N6XM242<GQg5^1ZPvxisl*ElCyyYWSRX5MjgAsovrhL<5uGO`eyU4Ug5t@PpE*3lMu#Mygco~E48#F)~RCzB7iHF1yg<v<)LH<g+BnYfiP*^x=c;;0VstQzTrSsrXHU<abmu3#l4j&(AOE4J0_tb15ClAvnns8B2^NBbw8GDs_&GL<8gbx?>|PJ_D>-dGXbS|-M0m~mxt-P_Oy&5OgmBJGNqx6RIySrGcCB5F}Me7-`th-%A5^9sJ-7FICYKCf(nY@ZSXP&Y@5m0CwMQI~jK4ov}1g)Ssq1GbzpTE!KS6EZ<-vZ|IuL%h7Q*$=k&2inSSa(;8_d2qEv+<Np3yT>~H&In=!R-uv!1m0p1#=yYye%|0JLkS?7QOJ-Ej(^f&J)n2aQ5>R&`>v7+red&5+PBf3u1cbo;^9ApOgg&aDp7;1_eZ1g`Mt@~?@jki#b{t@eB~PF(yPamnEx!?sI4Ww%DMEQhoP7{IKV@@r3!A1wy>!&oIx8<r#^7ZEQ|z~;Sp1w3>|;2xlw*%QvjfR%3;kentC0ep2bh2mcA`*qmV{zWlgoq_-c)N|0^3Ds5r%@f3;Jn2weZrk~0}3gQM^>uYqx8EU5UyBP24X?oyzieM~hS=MO~9L;rvRHbax%5Nu%{HT3va#CzNmKDhwTQa#xC$L)k1JKFGD+)Fe$2?UD?B{EY*KF<l^6o(jMt!f69ywnlvPFQY|-F5B(K*0pSk%L0VCR|dDo*7hkc&3kb-UK_#{)vY}L(U_fLSXv`)kJI@kIOcKzT`Dk#&Fm^64m6+{%QM06CbH?OXa;@+XMcZ*nb*(aD+Zo_Z%QH(s3`Ig?-UAa+ZLc<r|Q>vggBb4Vd5V03ypN<Ny~dF4)t&+05DY*xClwV;k=VpXe0QQj0DDj`}n$$g5&i9O8^z5f(<Q|FT<2d&zdBWoIh7TOmW`g{6iEG*j_T$H46r_|LrZ9L-o^bQGcFG1OwXXw_l>Yn{A>?L(dX2T6GUGrZ?Rafg}ab7~O`Cup4!{sqs6@89@8Hh1l3ok&<1?67)E@(f!LihyMPnnJ-&trute(T#^4ohBm-d1y6qK0`Q-Jc-mu%5mh-mLA=tc*85-n>83s#dEu3`8I%5TLiOcL>PSDbRIG1=T@vj$z8oy;)3er^#LUcM%vUIY?XY;DsvG%bx#Q^Q@oSD+X%ms#bjAWc5yX5>$4Zz5?@H=S`e_IWM>5dne0>-@DixdSzXhpr?<NVDTr5$odoJ<g<ep{a$((POhEo{q9q0PJ8Bj<0gYSjU(Nhjup}dFP7fINkn~z_M3=*U250t*q)H7I{%QD7zVO$6l`|0QGY=&s6v&M;AB!_InGpbb>8Z;Qq`H?0$8lJP*|KXl0b$4hK&cW^N((0i^6Wgr?~*;p8_>e8^PF;N1>!5V?0QoMUI2SUZ|qXRWts<7hAqETmLFE-aQSrtE2$wR=P(kU6NgOa>dSVD$GA^7Dood=;=E7))MpaT4U}qy@1FfEcDGx?rHw7_mC3P<hAD`kK>@@mznx1e0EQdGf*TNCif1#KP$q6e=m+}|DY0ZPO_ZiKR(LI|k3`a^$ycBQ!L76|a>9#~h*2v<jL6;UAqBI@T0(GWWVl{ygIb|0mxGhpwU>rT(9EAf4dUa%mBKx++4b|zS}6UTQ_bkkXCr;2@ExN7!yfh4b-c3A0tOpFTJClX?5xU6<6-LG?AGdC-NPM)!Dnf+*W5lhT;}V?dnetOo*H)CZ7ALgqA0Kx3&&l5j*D!SYuHBK$OkX<c9VKt!e?jI(*Lv&^UI!~kt1_C<`0gUQOY1g_FXBDmbheSMbPkf?HF{zkv9$AArMc}$`49grC#xvxA&{5zYw^P)+(e{vOKS%4GrTyK9;o+#tp>j!i#8J;b1JUa0RxcR(C@Hb+V!<6&&uQ2K>WyqN?amz2E|lV{4*9;^8us^ATD7iHqz*y)9bV1(H?V&^3frMB5%Wga}l^7T}P2{0{_B6XHv<kgt?rFv8?&tXFa-<~k|OKd|+RRvx=QLRGg=SJ&={OaF=nTKgV|#7hx@OD608<pAnRh(@o8KDKYR-ZiAi0Cy6k8X7?2^$iFy_qqnEI@pF{D{95p>r@kKAHb9VP^>_ETSA~$w^VT-jw*eFrxOZOD)41minMz`6V2g?Q%k@!R)?7-s83pRP>bAsk^Rzp;I!_@YIP1_rh_9~sJ<ktz~&o(h+`gg1d%qX)iE=EbK!zvskG>*_(%roz~n_8tgC9USWGz?cA7m<y__`*id<qZ{!_9&p@*^<Ku}go1~T|6a$yqLO_+j_wK64)*kik!H#Geb@6S-Dm;e(|O`&MG`6O+o8j#%v?M`qPTAS1XE!f)_VWjaXnRY$Aa+=O*;gF&L^WSquEF;-j@93icpb_i|j1OFHsCI$ignv8<Ibts;29GJdf`Gy~1!xhuksP4aUf4G03-ZsB+&7ORG%~8}-`-$~W7%)L|67+B*04hS>q<@acocaQyW($NMW-^j5NtsQhjs^8MKwbutiic}6q0a(;&{Rs{nZyQwyi@C784FWM=A!Xf0zJ775d{Sr=z=Smw$uTCTwYoZmTf-;1bOOCo(CC9}jfN80L|93C$yu$Blp<jP+*!{f5`QDIeGJ(FBqGR%EFXn2z}v3H)GiFyLZyEe2>0ikwF#vXom7YJmmp=c1teyJ0Zrr=hzyZqDz!Ay+7?0ZzLR47wf=IAf5tQxh=U0bCq@-u+AdTZy#y+zSkvk`sI%i-2YiiL|X4LKS@JELNCc?cE^)??L23Fs$fD*`J&ng}c_97kUAmMevV?dlUqM*P^>pS57kOZ4y$4YdPlXHJGhFU<d~f*0Nm1CZ@Nx)$wo4=c2?Ye$kgP=RWm&Gw&&zA$e2rl+C2fFs^~7iPXzpM);bk(gmP~8nA#%gjeND53{N=X4CXL!jK_v%nF+ld@6P#;jS&|*z>c(w11YX#U`2)W|Bv!VJ`(w`727`Yp<}&R)=kY!q$AUcE~?rr72W2`$8<%o@g~9>0{pQhIBu8UyK&HRXKpVNak56REZf$0oV*=7Z5hWA0RXxkcworgnAXGDAzTMnI9AGDaDb~STv!(DYVhJm!ckXp@8%o-tfLPPKink;Zx%296%+4ib(r=jb~eYi9Xve{K}F(a;z{+7&B)>9<(`~VXB@?TNRU{CrV-@#%7r-u2kv);tl<?nYgo#6H6?kc2bXc{YhPQKv`cnu8gMw)!juk_uvBgDMG{6je^R#=B;=D9^=F9?x@G#HfRppou%qd*N>XzpWz>FilF%syQ?f-cK=ib{ob3^>fbFnuYB@cC5wZn#jI<mmk2dql>C%wEO3@dCHTD@f10c{z5s>-ffoRaWcuY=y~`NH^i__5IiWri2Ql)f*3J6CF0H8rJMA6wulqei7czyyL(D)=BFgDRO>tJ4S6V~aug2Ju7-!z8dOt0`gOke+tfA(~aRcUf+`exhIS2*Mb?8ID&Ii}9ho_z%x;zBwLk5W_M>WQmu;M?rOR{(`1cgEqr8W|pQE#vT_j|gj+4F^>l@Sj&fP`5vbvJZMcv*UE*`<ANm#d;}WvA?X(BWv#iPuhAh#<DLUGxSJpBk_X%?&Ks<Zn`n9vSo#upuPEujP4bJEq{2m?ZETq~fI1inShFqpIsh@h}h?)ZDXNK`HkTF~buF%&poN6~6AuzH>~jbDjcNV2jq%lwUwc&X_uqiYdt)I)V^lM8lMPINeX^$J&!@M}eX8=49g-LXr8&C0jVCFl~%q$!l0r`|*YWE#6^q)hq=gb#w-B;rUa?1k<qmGkY?Vt(MO#ZaywrclwPorO92z{a++6!56pjmXgCF%!n{lnBlwivdWnC8bp<DnDD#;<nP(6rFKLoK(bHDQ1keLw5$hFbOI7d;1Sky4m(wysgYnB8M$O?hs)jt)g<l>$T(%>2)*o6xoq);U93M4beQQ`3cBJ|rps$@Ru88ZurEAq2V+PHvh6cu>n2MS_~xU(p~cHhTI4C-;SXD3sd3#ww+^9Q!mYiqeV^DL-#^}tHG5mjy)~Zv@jUq~LKkdFM70tcD-Cj>fi`_hSho8P5dqO~gBVd8x-<X*SOB>Y+3#8qG8gbsK*{%y-AcgX2w-ui6Cao|Rz~jd7y}G>PN&JG5vPW&#6g1yB)iqRXaIhS2BCC9@JYXoFBTIOm43MB%ik0%MYm_~s}|-icbklKPad|xr?{va9s%+kK|Di%%&;|V;DHER*oY&Ff{ff-<ZIv)*fxT54vp5EGr>$yJVPc)pAP??LF58(Z}~iKITHM5M_;H-SdZ?Ka`z}wv(BHtj65`ovx$2lZqn9uvMo_LDrnNaNkGw?u-8LREoc4zc=GVmUXH8@m`{2hG`2nm&G_kDA?ompQX$1Rt1;4-r<Z=rQDqNzb0GF|^UPiE49JCPId<H{=tMA<z6{=N2tP2D@$a4PHdc``=l|I7Sastob|7vo>6P*P@HC<0vWrC2!pYs5BHr=9sSxv2X5Zn$%r68=5%DlW;7W+N4VY^Krh-xt7@+|njLqd|Wt&x@3j7ax8$#(f#iV@xOTvrHhdS+tv4c8ycX#iUeA!8;>9Z-s7-RIvhXeWo00Z^{6?I+MQ(YJm7tc#KV|-kAGbT*J>a<Q#D<<<*77LkzLdsczSpX5C9Rjup5rl|uH~9FV!$vs2z4xz;&Z;K${%Y7(=Bm-Ks3nATj>7mC6bba`kM(mXBpzGRnEdCKEFbiRZ$|LBhwkc1d;I9*a4Hqp{w{sOSS|RX(hnf}(Lu;JoV8Y7LgM9{?jU`~6RuO9KjEX&`&IUf9hmjs#w=xD3LQ$eSg2bbM_ixjFZq5VPq!z-;e53aQlPUIy6SwNQcPu^pTc>>TYi+yr@sk`y<9FA38S2QCO=0#9#3~=)rUI=LWX78v#?qy)KW}UEo!bD2`N59*(gNQQhULXE|)0b9Et>#I-*c!XXmRQhP=k!;k_c%9T<s`hQ(&Xi4ctrkaF*9Cz51H-nVu%;qw}(q0fgyUo+HT7-@ZYPyk_qK^VeAg9c`x00IOJ5?~8rbS>edF**r5^jyp58ou{4I+gAcl94)eG0rC)olrt|IwgOkAKxEPu%H2i^Qnwew$G;y<BU&#Iyb3{A7Q_X(?RN9_JjW5Px}9+gtX)Po>V?b<+~SOQ-3i^f9Ft6`dmhlC|prDmO^G>sZIXdWHai5RVmx7vz)4-FrjrSrgd7>6|-S>P_Td@NFonWBqIw&DgD%q$pct}CYz5D7kThWp0#Vo;u#iAhB;tl4BE5`)n+nmDl})+=Tn=TauHk-(A~$l)LYzycZ-EXvf+f$pFY^Ly<_RoHI0Y^CZQ}yNoyrVEvyb|sj6l)6=t501qv_-4444~5BPxxOaL)Lel^3-(ETfLpz*)~2%(IUp-j^>@ib}F7CnR`VAnu(nCsThgtSrJrOSr2)cd1p=X-Pl6eet_0tToXQHXMlYNbHsiG6ZL_pnhKGblUGtg--*s0L(M>;|Qj=s73exYj+%{pJOtl#kiFAro!_%+)Ogxp3$g#KWx|@8ON>PVAQhTnXu^DSYsqgP$_*0vHQSn4PcTC3WyM#tZH-AUrU^TFD{0|3`d_g;?pR=3}rH&St@>9IA0Fq^d*NgqDh^HKH<^=~5X$5EmH;h|2LyfR5)3iRERmGWEI`B-L#Y9AUGDL1<WO6bh%pP2DiKq+2SqUg7AkRyH0YqFPB*#gYfp<e-3~2<Yqn!S|qnDxvMSI20G<d_k1^&~f#P@iD5EZyh0PEh@hr9Edh9d=xj76}tqjr_h43uz(a^zU^jgxzQ(}3QLCO__T!uzuupcUtd8uU01u5C`w3Sd|7+(r@dV;R_K~j=L)5I5QD1BqG|?fHa^*W?)YjF(e-n|{uQdCsc7n_!h5j<@`39BPv+@iI`_j~OZqn9i@wq3D8&4MTq7j@*$b>eGdobAnYQCE1-BHQKQ!1eD7)?!{j*Q`ZbB$~rFyXu{+Vn|v0EHSzw+9}yxG2&Slq`KE-*0RLP&%8!%ZC!cBB@=S~2@ix~Nz`G}C&!@hR%9u2teWCx_s>#n3&5@7Jv9)q=2TNKB8kk<q>dx8#2b3wG=_PghBB%`P3*gg_e!%ek`Db~3zJ1anvdx|&hdvrbz0EOxS47N}#v;&skDy*n0uCyy!YQ`<}*tjNI5Ob&MHSm20Pvwkr@CJ}q#W&Q^nmF<*C>oSOD@pRNet4eT$v!~O>(T4Mcv#~HwZIf>k^F?jZMVg7tMMUHwvY@ghaX_0YL4jmMFl(=@KAyyD3>gLjK~#p8g?1yv7)n2!)3q|nA9v-&{`mRLW?`e8ac+{kpKP&AQ0nJ?%$1{FnOAGJDmugCl09_n^7CTAmMQ}iqS_|WM{27p>_u4%r-Odg4gt{>tVjX`OSk|5g1A_$d>e_)G+9U%885pD|76q0&Ch2-Mu8$U&h?HfqY>b;SSqzvEO447+E-?ugFM&e!njB*ze{>nWOa1&5<OTk<U_h3-uH|8Ygc^t(|V`g(Wh5W1yATnv|G@*Czoo6P{#^-FXQ>geTq8-dlrH-nGH{^7c%u?C0b`emM7mRgg)Al`TBjjrynJ7LY|~){P-T6P2>C7Pa%ZPiAf@{VPlZlGJ?IxgU!h%8zAnR%J;B2`%#IzgHPFz*%Xsc!uaxMiyd+B9i$Qr5~cj7Gq%TW5K17=MM&pIrypNr#&#!ZcocJ>v17~k_~3l^zWo~>n=}G>Ex{VTr}F1h33PxF>e`Ghy0`1@_7Jv-K_WIGErB#f;LDco(TJQ9gAXC}_$@}T+25_-w{$c{2yB2*in+^%uN$x#nf>%l_%GtR`Ezi-*B*zk`kBvNyRR5yu0a|Y0v$G6ec1J)k-;#?<tu@D01ioY+Wo07m%f1w^M;wDjROl$9;qd+(#B5MQtI8M>Za~<v!kBe^rEc2Bt=E<YN_UE!68bwcsa$p@Lx7}y(TH9C_Ai$f2mw8la2)G<%2X1+T5|1rad%Oa^Nd|1_d?=8_a^*CZJ5ETd8XKMO_thxt7wYUX!4z2_*><C+f8*$K@X?;!_&~1rhhVxTvgsuN5?@>{tGH=j|6kaaCT8px9_l_;t-_DrU{Vo<2<zwouF!ycL$pG%YnX1Uz;(6MNi<YOzrGZsgj<pT~#c^Wj}??nFpffUwh9_kGpIYR6ui2j*R4kgb8b4x}gn&ai$J;PI-o5_qX;0loDp?38^`;swO!rm<hOs1`f%G(Q^v1vo%*w8~c?;4X3S;QIWss5s=U@HB-gwc`NpSg5R(HLN3N6AU~O8rRNAQ5-K*DAy<As3pggr<{{Aq=*!?Hfc2)=IJj}$HK%s!TGU$RY?Sp>QyOR31FeYsUg--1PJ|Xo?z*0kVgAhQW0s3AXUY?8LDbX-IGzp$WZ;8@e5TquHd@6c20|8iiIh7KVsNxH5kY9h>|MvauRgpAW|W1%3$K<BDl4zYX%cL>#9Y$qzkGi70N+fUV$jIc}KPmM)gp|Sc^+yHKGGSra8k_m-gdP1QDFn0J$E#L5lF;;USP{Xb&v)p*Vpb%&QzpHTt~Xb$N5&Wx|?`fpUCn$`O<U%CoPVg9q%!!r^c-8Hx&r^WJ3Y6x~nZ?;Sb=+{D1w{AG*Z(nI?$Y9xR|3+UKyz9qx*oO=_8`C%PZ(Z;|8H{mdvCeueQ%W0|Ltv0K^_g|&Q@MDY>v5Ja{>T(TMHPpKduwM-I;TWb&ybFK9Vt7am*py&PscTu*LKfA6feAjdUF_Stf%o6JEXy*f0<oypRdr*l46b(nyPM_Sm6Y*CTNPJDTdU}_5NsZ1rz#@nYQ=`D31y?M`0XJDrbF%3q_H`gUln-MD!l1ul<%qS$8fQjI(1LA+iorNYodx&wM#*YIa##4)rA#R7uHf3SGAV~iWrZls>`d4Z_nC{Wo>(xuPsGMtGalit*XDiITxMMZyHs`8bC!^5xgu1<2zb%^{HBBudUYQQ*%*V<3<=SiJ`L4YhPB@C!=u|gWy&%y1Ux1%d+O<dUe-b9V?CWxb|HeHJZon1#7oys4JspG7f~#M!dWq3Le#J+hbBe6lZX6Nc$U>MS(b+w!i@e0%O4eW5Hp<7_|3y7+)iyZ0@nSPx$v%A0iQOCLJqpU_B9NuwFLrD+$~ccDjG<FCG|oO0S|zT~eIy;Cy#F^@FMs)aZ5NV~g&Vf)sj_q-B>jk|IgUvgoo=Hy%`}HY8w)L^9z=pKbNC)rz+@T-V-d1?Ba7&H0HWjG$$~wQzP_tsV)YI%yMTpGd0ozJW?r4+f(q4V!oOgRV)vljD0R0%((OFSU~k6F4As`(zWHg){N#4cwG1YsQ(7s7!+lRilnkY7<ce)RZ=9j_l@IYs6<0NzfdJvtZ-UfuKFGJY*Uqk}AnW1@iR-0|~y*BrS?84IXSPOd28(UXG?-P)KX-R}BwcwkkoRGHl_>Vu@O1*{#dt@=zbBj1qZ+{<u&Swkj3B>TH&ymiw3O)%8oJ%Gitw7Ai0`<miJP`(r!#oSU;_fxlf->Y|Gfy1V3k?4Od^4xv8?antpi4G#&gnyf^)xvc>J0005AKmZ&Z8%YG>Xfzh3X&wpU2W|xC)*vjAukKfdrQnaOI(>)wANisv6&TGJM8T#fLfC@VRf^Xe>n_-!c;hqgLoXy<{sAr}bj2uQE(D~_SBqFURaa|k^gBcc4#^q+P++4K_eEM(K|R$E2}cS>ve$2*k}ybC7#?~qVt2};BB+QarS)tyIG6(Rk(ypUV~)cJ^Hj2rlo$OQe`56s6<d3c-oS}zplm7r|4n28IGEt1r4!!<!^0aa@`b)^MtdfUZOJ(oo@SFY3edlMmuA<D-isynZD$qNIr*b<<vRvL%ut=RWhMd)@6JEnk8|1A+BQm+5rv=dlxzF&6N(JivfjgCTJO3;#K+7iPia5l$8#SDC2gvvN|!+ri%FqfxehXR4f>}hn>_d^V3`{tIY-#03S_FbV|2z?9U7L!WEo>!47aVi19mXaeR_6y+>Fyg#BVbuk4VN+<BDtl+nBb}SLx4lLWdSEc=vw|v(`rjBxa53w!6|SZY7=N8Xbk%rW6Mfw%@R=jfjrYo~%ziLy|5N^68sf{JN)O4-+Lvy3IZKQO8*Nsru!xL(7H)-=0+<l`10?K2k1FMsAK;p-8pnm-aEf5TkMnM|ZD&I6x{>pK?T3uhX2*0ExtgLM=>`8<>VdCc1Vs_B?sA@pb<OgZ49^Y<mL=cuT%8A(%YxItzz$1{^`BVIW+*PtiWgPn5;!QxA&uIrz{>d?(5q-~xuRhl)Jq?*zk;x;cse0NT6$9V|l~OPp0N%odk`4S}(LcrdbtW_qA7C(0X{X?-@+J8iP81h1xo%M9Wk+E0^z2MePjt(GN3(bvNUWi|7Ss<meHiD`@z6huwaOl@p~?zs$OL-QMJhD1sRK#$;?OE$TcN}FY<7z8YP<7B_;Ho|e5eANpPXkYc;x5uPos2SZs(@j254GinK7tsyTD3o|GkXy<uQn<6K*v_WzHzAr4VcaKAb1Lm%FJ(o<KVOEzk0m!{{ob>(SDc|txA5W>D*vwrB)PpS>>YtQLqi*&THaSS7}POR8+;iNeSiPn1_IH|AScNXK=GWmpWo4S*j#v?GsMfL`JA=<p(_jfPgi$CTF09M){0S1Dwk(0bs_nZG+Q)ecJDM5C55<8JJ1dFb_0X9Ca1rrtYk{OC}2#WipGlR&Tob?$<Ts)h1PMjAH_gmQLdo1eBg1M|Kxs)0xMegV?6zb0aVQLR4@O>d}S~~DI8bv+Zk7-5Vt??n)yI`?I96Jjyo9Bci~GE(1frqY)Ore;~}nw98U@sW6goRtt3=^It1GxVN8ZEf4tuR_7WSwH|17Q?n+O9NdQmiMdknNO(@fTR7U*68ASnr>!wt=Yvo{7zKUM;SXSPd@>t;=v`PvI=4N@}bbmUK-;ey!o$fKZh{uTC2R`i(<<_)`HC6HQ@Dde<<-u!=MqLiX(Aq5rq>jq!yeVzP25uVXZ2k_GJ9B*{j;SPD>Lh5W`cMEgG>*6~P^-<naA%<y4eh8&;CTuq+2MevMwSAWaKI%LnB0XpU5dnnM~-`1072NAKLZJ+=!x2Sl>c}AJuP5r8v5S}re=<Q7BZcgSKOw&LISmt-U9y+i5rdHf-7IGi44+P@qA|7F0D7*s+QsGMH@uGL*p_^b^Icm+bLP!<^J^5(au`(fGKgG*)?SqA`}}E@&YHA3!)5Va%heVs*q{-EGC!*&l4B*3Hc?D-iUjxn?vc$%$f4h8^=4Lq0ds_%lJxJTZ^5yj-H!|-Q<ZzkGE|e<%X`FjO5qTsBHmPlE40FQ!d}HGb<h%Q5G?vJ<K7@Lgt+K6R##9fr=4W7E?F9Um@kJ$<Kpw`<>W~@mZKP52>~UT5&e;iZO_C@V@R;go!HTy4k0|JX!-4C?*=naQ&><lu)Ih?>p{jfk$x8a#~>Qhx2U{p5&hOx%SVST-EUmDD@ntEasDPeL_2Lx;LFZVl8Avzv%_tIF+a{({Z#Au@ua|wztl_LTU04%GyATzY^9Gl~8+mb!NJG$~dBE#rE%0{}>_*MHDy2|7D6v=$>j8+t^DoY+JXpS=R-#R%1a=hP{j##tQf{m@~Bfpe6o`k*1|h=tH^Ymjrte1y`zEv|>)FT9|tLD@?0BKcHyJf|&zD!`UfG0L}KI$#7X~di~V1y{rH>iMpk<an>ZFhUHi|Bae>{x%<tD6ypqY$)5UO1O?3who=2YH3P$>2Go8|f@6rT*o97Bn|gP&93rg^YL(YgLUBNFQe!V?vntnRwlM7+lG<%MYq(7t&}q2d3rMSxO}J|<EZlYdjipeg$amu-*LXfA;t<z_NqEsm_}$viOcjwsWGf)ae>xIt7Kj6a^3PV9kRT(^tQ>`rQ`ylk<<!h+qrSg9sIugZzlP1Q_DU&>n@nDhoNBo-C>D!y60d8Rtg_@}xuoo@PTkma-L(8<YD`&86DBBR9%rFW>9kk=9de@{0!AN-CT5g}7mna%3lq^?w1Fz{4U||9c?k<tYgLmE$qxK7wErZw9~-aT!y3mpLLC!r4lmAafHHZ&KVU+<a*y=Iu7H9h9KvHkPC}*#24CVk1Z@WYlGv+jPV^fLtw7N$XTs-*eo*RQk>zzJugD*@m%@+8R!x{?g4w$5Hd2|@5D~s~J~b763RN)S!6)e=sj;UuPzTf-uqkOeQzj3n>B!g&67+Q!tvL8$6<Zu@bEn<5X2$q}lFV`7x~gy#pRNoBu$$A>4))uK)3VE6M>jKkHIjhRW7fm~4$A8mKM_Z={Ht2MoggibUiM5h@vV}gUno0KG)k>KH5orMHQHsA9PKa@THNQYLq1@oicPoIjWx>0|5>Xq;W1X=rUId=S(0lq&H|O4$;~+RcKWR|Vx)%`p0HI+i9QZy<0STvg<X28?D7hU2i#sy(ZWiA<Qi9^V8HLHA*?<{7_VF{tFib>UFO+Q+Ft|7l8T!OfpGjdB1}R^<K{+~_)t-`p(9ky(5g{@UFKoM$3LmCq$XJv-?EZ3I(Q4=mETMf=2~;x8s9^L_zCRazj@*dKsvXP5(ftoHzl1Ma-M@`K@+fG{(6G!M}#w8JvbfaaOm_+O-?dEsIa;H1r&#N1KqQ@oDQXSB--84*XKg-DP1NC5v+!Yj-ui+R+`ple*!S&j*GS44CJj{sift?oX(5jtK|%<`OTTf9BMe}grdxIJ0M#=pdFe=j7qK*aL%wwS#aTdV<uqmojAuqhLzPxPlvum+fT&GPtI+8G6WpkHQIXCqtxI;@b54ysaLnh`9<Bgt@*;pKN}<!FbD~wEY@uD&EOAawr2zU7x{a=NP-BA5dI|3_{KJRUG(Z(r`ExcR7V}d)&`j@JC8f><wg4){R!es#&}c2qHGbV(PCKZRs`tV=^F&dzIuB%dhwOy)pG`xnJ_$tD(N9`)}bMx3y@=sC4utMKW)f=pi(Wfx>q^;OffZchj9@Nb1O!ejW>bAWCiO@g(EYmidW~FzAYwhvRw>4U8-tu2IdkP<3ofBrxx)8?_}tnQ|o>g(`_B30O5&lPMRJ2nuz~>A4zzmvxyW>(?W9n6*|C-Db<<~TtKvA;Y`RPG~wDU^uh^rPAzb)1Tp6jD0A_U7#N+j=Y=5%>>+ntqUYSOM+n=q_Axk9lB-eqmv=mCAr%7?^F}7>%{1YU!a099#uRHp%`FtME*29-r$I0Vl*jjkk^tTJty`(|5L%{&F(P>6Ugmx2lL<%~`Ntq~f+Vh^*geSnDI&Qz9zd}e1f=Vw$b(#a<J6k2bBFFCbt(LIyV<|#tTCs!lLO2X@%~z$#MXR19pa%LTH~%mstCXuP3ps5p{DEhYs9FfTeTwMf+k?4kVLxxn{ELzK(pUT1+|<tWyJuOha4?u`5JGXRBV0;ff`jcQs?>GKs+jnvtT&B;-Sv$B$<TEwyTW+&(gAlh}56v<fb?jzJ5hxBeNqWrOFg0GT7MR6(klJh~e%lm77NV=2j$#wp$u}2=)`6JCDs`0HwD^^k9PYHR7vZ3)c}QLN{0Z#9~>e1kpgF$lr@LCrczDlIKYCUJYb6?{(+g&DPv9Sagb*@u>Dl1DR%Z!}40>DNZYp4kls0+=cWU^gzX9+y^!PLfNYi3Y)wsVUun_e~^p#QO|9Dr_-H2yv8>T^%d1;HhyHoxKkI<Dbl;4XmLl8I~fa~!_=IeCu$C!y|@q;k|V0lm;)a#uVA_lygT9h3M7<jZ2fkWIZf3p{lDv|?h6r@1Zg{E86J6UH%mSdMot=!`D+=K2;^zrIa;{|4x)ofksTHRC;E|V2JekZ!#hJ;&aaSSrmc|5-SPXVEdMxjN#qP*Myte7tchBz3rZ<IUJaCH4|#P3${YKTJ}R0Lq23>-CQO$@<Cd}?wb~>7-dN?~_c^DWsJBpm7FnmcCfhg?hY1@{136ttOLY_|PJISL5U2?#1>+97jY*O*ExFHPpa>3qB!oupE5`6{u|&`Zdx-RtVsYYj;i1Qi$9a-eUE)g814}#H;Qjl?z9krK3WFr9_pzYL!}&o~3P#9U#e!QCEU^UVdqf$8vL22BsPX^IU?ZY-h}o!ZfUpF|ik4YyBLM6035q@MQy%8Qg4hU~X@?_bo&1psxu5v3)7j-^u4$UNLRdB3v&0b_7L51f5cV)T?VE<M{OdfJnqOazJ!te3?7L?HlBbL~BcJSzsb56;5KEhZcgcY4`v4cE1vaRRJRJNUBmX8Kh@0nalnhNPEn8smW(@U0b3n?*W8J6BSvhF)X)M|6kLh!kxI++2DVZX<K|J`=c7QNz%(Lb$EHfqVoYWO3=U{PAm=)hujkGi#f<W;Mhn{FW)yCdG_$psp^BW<R+2of)-vvk><uP8KcI~x_g|<tUCmXAj;p1IQg<Las*ViFK>hln{#oxg!U8i469e0O?CPm507KQ@in4pa~aEQ)PF)^7&%v#zI8V+WiZ&)6V$`jST2#Bi|r+Nfezru{*269ebT;064(k)3X+^j8OIX7rXutcd4)2{}IshWW8S6aRLK~8ul&ZtFRlVt{-5zc~kg}79q;IfjiVRFcgi0Mf^bdW3vx`ji0RzPY1HR!v*(})E&P8`B+4ma+E{DU9Ex7S9rTE|3HK<J-`0P<bh#JMiVN5zkB3iMtFh2QB+*e72WSlsBv#1oOD`1sQJB_`?w8D(zVP0$uMZL|=vV6VDNU1AU>`z6_IRtX`m^d)85YM=5~1{1>t18;>v2&7y=wQqYBz1Qf=!OMyF>~vsHrdAjwsWP+JLanUr$!|*nvMvM*L#eMUx8;>5=1^4XU&9hOA%6FkRFLlnlfvZtiS6i9wo8cSr(o&fP&%x#V^@}F+ZgfMKx>q@dmEl}`+Go%OK+V=nm*|4q^2wy{$KnbVwJK;jVo7Bm8Ufm3ilksU<AuU1P(@uE@32aCnJBxokd=rLZ$a@MeKgqTi%bxD&G&v7W31tnk9`Y=i4w_rhsBYj4cO=5PDOzJTpcXQf8Q@jhKDqlML^+L`C4H>8O;z1H4^+>mI>cqZ|i8D4Z%jZOk_V5}G#ONd87yVQ9GhQ42If3{<Z?<!Uu7mq`=#k9D1Gy3#eicuyTMu0IRDf$a2RpK|FXT|CKTrYZVmqA60Qu^G&SZi0E=?`Ji2=hdJeMQ*{Gu{sqCc%W_eLwf2<?0jzLq$zw^8{21g>w|4?m|ItU|KXo-<GX+0@4t*-F%RU2;FCE_to-?ZJUJ}DK8}@U48|Yr?J=pxS59n84uDND1>M^X;=n-%QR+obD%G`6GJhk|f#^e~4H(|malmHU%AqGZltki2GV+M4QMJj!-6a$+Dj4n3$(~kTH0&{b{3vvS8TAi|WBej7G~1wE&1+PWijykyqQOJViY|_Vg_da8!O?e_GvT$6Z+EidEt<3?C%E_F-nk;GBXpj1po6MQebAFrt=g&j(NIo|UlKD>e0(+awja;o+d9-}pvf@mkm1Jz$r-DsL`Oji^#RZy%DU3t#W@54Z^^lFGts?^aLV9Kb<GW_cBD4!?|{jLPL33kA9+wvRuRcD!9p;;bm^<ILv%kjTD)E%bGtzt-fBs%J@RQDg!9>4E9|3JC1?}Pw{d9-FmNbHc%^uVkVmlc1Wpv>S%UOg$zE!|Ft<y1VLZnXB4j^^&{xX<gqu@^@o$)Q2-Q#Zk{F&;eti8doa921ygc@bD5-Jb$0#mbW}b8n$d6>oZGv$_Y2wXdPK(5x1x&t~v1lpYr_$Au==7&n`GecwN35Q&MNtQ-G(H@`7>BqKIoN?pI@JQTrnk$q`endz9?c>VC}p4C{!1Y?&9}2C9!$d0S5lJe?6RkWu0mDfq1__Yrt;!dWA(nrxUUK`WVc7n{j7sOyaH9A%l4frMSm+r(H(XjBE^773?u5rk*Z1Y<4zc5kRUt6<o~VlsuxvtrO>Cm`jnQSIgMSa=(!*U{mhY?izd8ptARzgZyQUs;)`9qbh0#>r&AD@pGVL&#l2OOD-oGGIS4A7Livu*IM!5<*okHMr#fOwK-kap>Y$50do65bi(P4S>(oEMOg2MP1$tBg2ZATIH0KZ%z3?z)ccOLxp8R1NbsfQ+c(bTS+v}<KAp@n`nwWfarvrK@BZ#ARcxdlws?=j)8}KW?4b;%dVFVkW0lk}wS=Zn!6p4#!xZ?>oqJQKT>SbK*&e?sr-%w*Uzvj06IDBodgtaT+KV-BeM8An@m22Qk1#h|YOY}(C!ZpB_3joAEUxAl68bd-gP=-UAlYKC3*jB!@-Ef*VKx%!lezBv&K7H6CB};U%q%)8%ZQf_Y%V!oH{b)p*ynVG@Y#N-E+<rUcOVp{0$L1zmku7&^QJT1}(#7M<54598`W14o*$NYADgpT=r_BdH<n87RwV#Hv$}5r(uxP-PFozoDU=+UbR5Th~o6$f2W_rNfW#I@W=2B{qhjhTkh4Jm}F?HDEHoxM@^EPn?f-qT;W$-=uB8OI8j*Qk}82i~O&YC=IK=eE*G{b#c?sobtY~v==EqwCy2M)xy(eaA6mV5~ZLd18NJ<K4#TSzhFTmbgupvU0w+%o&6BDrChWXo!Xo+uZeF<oAAS}}Ra9ED$Kg9p$m$WBog>?dI1Z7C3@VQcXs%i!bozfD8r-FzX=$L{V3rmN^+K*beXa8w0?3ikGGKm9TfF3XEeU#J{bD=mQXJkc}R;)PguZsLjcOf_lmQLf7Y!}%mt8FO<vuwlb_oaDGrP%@ZK1&zSKD{-DEl!Vw*Y3wx-i?p%4^eWVGOWUW0FQZQLw#&yCp6fv#QA`wpA1_PMJm<H+3_Jy8{~_E-uLvM;9pMqRLA0<{n2~70CdSa1G!_baS!G$wI74!8K#KUT-k&J$i{9jys8lGNqLDc}5+#_EC{8Ngk3(($Xv%L7j=T67qeWyp2w;|6Rj(P#e>fs-x#6y6ZG^zurA!FSmD9SHy*JY1fiqsta<E;1A&y-GoG4#djZa)*&A&4tZTYxenz!fU{z-OeSK`=t&ueJbCmhbE)eJF<v)*Ci{1J&eq2lgq5+7e(0tzynp%)bMoszCgtF%pazl=oA2@p#_&<+@Jm1dy`?0(P@Z77IHYyMj5Pi{n6B?u&6T8r$89p2q&?NZ=0TCU*aE5#xi`Pq!sv$b5ASm54hEaV5IfbN<ruMF<Z%y#NiH#k3g$dz?0k_XVd{O+&TkkKJ3SiKU@XFIsQtAo*)13&jP72il$`}kp;5?mj3h|9RXCzca4(;5%z1-m@hhSAnZR%|Os;O)%~C5b>qMmuYRM9n#5t={g{V7z8O$O2cK4^;Z{f(Cz2+gn#x`mHoZxX%1KoSIsq=@v1bYg1W(y65zf_f_l4-X!FF28uS@xy%!ZheE_jDl<<p@)L7vk^aKbS<g(yg5a|j-U5M-A&#BtE7R9$kXmIrlCbGm!jTG&*%yubXbHYX6oQ&E(o1`M?jgPQaBEx<x``Z$BD5}?9CUI5bt{?SiP=|$F^G)u5Dhe5{5{`-2!4oGrWLpW|5T#@y<~qSu5HNDx%FJt83k2CB{r_uSw|ttK!}IR;r}(0R~5IR6+BU`qr=QpIYGl65nx|ZqfNUMQ&ZovGc(*C=Hm8bT_qKSMq%)ZlV`A#i@EiD9JQJ~b#gx-D~GB0o6+1FVbbe_+D!&nAYDndQ6f7dah%2+l(P4#v}i7ZFhIr~#j2gL{ms_Dfuex&7G8xljD1Ct<5^Q5hpbmcSe91`Kk*i_y7&#HTWe)bS)gm!6PX>rNXOjf8$Izyvm5!GM+kRNSmzq{eh&0n)+?+#6j+b}+{QGhLtY11=))XV8fsUBEwh`>bN*y`uq1hZN}z`L^3$>e-w}$-*0xJUsIY&CK9Z7Xcr9)ki=fkIVIC`Hp^E>SvF=xoDI)+!y98x=1T`0g;NQX-ABgS;p<+g4rZI0X5<qeq&(Iqd{NS?^Aa90&uwmh+yV@(Id)+PY2c-`ckGaHzMd%k+?lUvyOxK+yD-qJ2g3W8ihfIr4i95#~a%5iVI8#j#jnr2u=~}sK-D!$aHUBw!oZxd#NVrSDY!KDteX!xlr-#{5|DLbua^83XJ8+ss07z83qCll4r-`G~u^6^O@Va)^+y!nDO%AwWnd70hI^S82k!VOct67&&H{xJza)nOQhLj%o-XvTXW{xVGbAxH<w~_v8n;1gR8ck^aWU7zh*MAdA?QjNqedEo5ey@k14sNX0qts~A#yD~E`I&D5!Ja5)NYGgW{*#{F6$koSN!u{D6ku)u*-lO-bL9`p0j0|2SD2Mri?p#4?S*my?@*rzV58C|>kwImy-wI92qO~1efF?>62>+>+$Ob&t2O8C$6TAWDXmL()6G8RdxW^bSYui@_&Ws{bC{n*m4^5^=u}S?a#0_&)t=V<EbW9l7{aWSm>+Yw2w46B^VjIVSkm7M)YU-9A`Ks8J#ILGvE<1fc%yQ6Vd*VAm7hi}=;$jT8;fkdo+I5U^3Acgcfh=*{goMCE_;%#@eygrp&z9MydDWbG6W~cx)776%P|N*ztmFnB8LM1+r^P*&C+fYi-R6U<QNEu2225-&p6GD|M)*+eu52ac*OtIF4^$l6m<9r(2zWMZ;Wn<-jUQ=6vv%rWHm_h6>hIV8|__iO+^GISkf}8#qyU@-rCy}rX0pzQG9{o!<wD_(DL9KqQ~ACMMw`;V?aFpzWqEFiO32Tg6PxYEj5rq&Plz_8WTrJ9sBb8pP(mj>urTw4DtKlQ44$xpP|Bxn<ox>J*sQiCGe7FE5OIdUbM<QIcZO8Jfe3*BE^L>LXme`#zFS?iG1N~E@~d{soC&{XDCfDU`!4)2&N$5%Re^Wz>6BvPgiBcchAJ#I|%GaY0pOEb(o5A|EBD2`jMAMrg9T-9KRp~i8j%zN%I5Y*fByO86V@n=?C_h_5WU)(39)o@05mY<U@w=L+#4=^@Mdt%y@CuJg#;HO4rjdkk>{Y&4bY#YHb-jXOTqj&D;6D6Wi-UOH~Ya)a;`r5Hb7A5eAb&Ypq*?rnBZEEz3Z6(2KqdXxzy*(S!%<Y}lQ?t}M545%zQ+OyQSSTf0+zpxIencf!vkA9Q0DNoBvsPi@O?sJi?>oIsDVK2x;(be>1z58+4Pr+mib5r9%b3+AHUefCbe_C`qQcsPuU!ci9#<Pua?25<O@TU;3?59_Gd=SfD^!l%g;Zyl9X#i$zNMfNlihOwCk2||}m?B|hagPudIzU*eQoZMfruv|8=Yij42Wfz`xG^rD)(hxT(#Quz1mU`92T!v>{48FPoUzu6)d@;1^R<BVHg3W@(mo8nwgiF+V-y8!Ku;AG_L*hHwDWF~hh=>MMFRcj5{_(^JjK5uq5iakuEj`7LWXJUB4Z|z*+<3wKSxZ^tS7skZJ7W35<g*A9|BNyh2ru$LwnvsH6ojf(y99%&WqtQ>Z>_I2bU9;VmT``Zq}e8#3zmcWyD`}D5V8l}aP0D!?YtTAi4OG3WLr;nj2zx1+%SEUfV{2-9aJjZ2b<mji@3ZyMeM;yQvqxQnEKE)oaZ$R24|3Oz|Difj7<HwpCt6UUR;S9EX!e_a=+E)B9cAD+9daRlJZTvlJeu2k|0R54y^?!nuU1|8309c3lg*iLP;g{*ug_)%siT=GZn#}dH;_|MnZs+)c6c*vieu+C8*^9b9cuaHA`c)?%=5FkGlmS_#RFvnxqBB@EmPSOIl$U?!%zcLTF$m5Intvfx9iW<|45Q;jX9~XoWj)ZN2EuHp10IH<_1*4$;<rK_v1Zbf7yuj}xxzGcd{YDC<|;K@Pspz_BJ|2`*oO0)aDH-hrB8EgtGIz#f5|qppjtSAmEdY>BY**rmSWsynM4hDd&|2Ixl>3opU49sCVt9@W5q1E6V>@{yt!l(h9}-@C+{#hq*WRxXr#-AVe_`IUyN(TybGNAYbtrGIMyUiSDfIV{Xy!@g%nzCk+X_jWUzG>;u+HS+(-wT{pnO?`ZO!%GKj&)p7*xx!!1E8s)kzzGuFcGJhvOW=nMJM(}(+H-_yxKkpm9XUF%7QTDOas9jVfU;KSX>v8D#=;07SV_OvXJPhf0kxdw1A(ZnZ(lfKC{SdFyKqjU9~FAcJ$i~KQoKpbnVLc9X&rpjK(pXe&yy*2>XM6;nQ>G(9WIGnbMu{u@%z>SMhYbX3CSihkuLv<s`OgkzIo4MlIL`Nu(6RJ&pFJ=-7ShaSTPp8<fCL4;~--+_^$j;C-HP0o4G(qR7pUsqIl^}bW;zJzBe*3=}}dov;}Z<GB|IIRahJ%A2&=M8&DU<YBj*{aw>fNDPHQ#e_NIhrpVD!x`^ZStet`^M-dvO@5Ni=7Jw%*aFrE5RY~{1G;fOI+(=XN6qbi#i3pHFi$Ww8!c=ijBri-iiUV0ZpWQIDsh%wTS@Xi*IO*nsnqHE)YPvCj<NIXT;327|?&aU{q^1&ZsK3ET&H?BINWz=5WqM|cd_-e!A(x;2NX-ZZy9+fe84{5Lc`iT*JZl*0Tcsa-=zL5{ZrnL$rq34-5PWVRqO;It;C3>W_Sh7|xq16dON4aj-X0pst+m*!hW2Y5Cyx@tmjy-Wm|T<;Ol0~lgb6-L$MbfNC>Cd!v4Le6V-y;OTwm7M`!9<?>P|uweG3?4<uBki*keHt^qsU}Aj~Pj4jHZi`%<4XI?X+DbU*<=v&-V18%f0oje1bz-+)FVYWQn#ogFo$YKXr2^eB>AFbE~^@4V1fv6ldFOxwY`IZSF-76wT=Ja7C5_vekkmV?BxLnv(lCJ(2+HzFt(-UEhGv6T(BrllYtu40N>n`Jrr)Mic9nxbsr<lC6^6MmJnq-ml+V-LUN_(YBFU~AwZ3%wg|n1P<CY3oEB*swx+s8kGuf6{XcNY_UbblrXikM5*EH-Ul{J#F5>y43N4DW-<*lOM*XwuDTA6=U!@RCzlhfQk<wxwQ}%HNq5-MdWf7&nv8BB#;HrpTKJc&rmAwYG?AgPA!T!ou*TCG&JE8umigb4<DC^k|Z+R!!KBZC#7^BPrhFqIQ);3)D`AoC&mUe{}H3tB-fbQn6&==$6F8^I<;l<igoF?4^m=E*~!EUyuNIMXsD^#BPln8geittD#haAWJ$H4s>q>yS05a}U+xCxy{14!f?yUkU7cj2a&u{5*Z3rt<{6%Fe4t_mh`7pAotcuTIYUJguDJMgD5oY)(*1H-D_NL;y#2<cRPC1N5!t%{={%3_>gW%WJ!O&uC^4*N|Hn7o<UMd0fC#V$ZC*(zX(gh$K-K^{?9kwrPfM!Ci6}|i6<ODuf)!B<{ZkY~(fx0L%b5N}lOpLbsPj%ekzh_hXm}qW4#w5fo9}vDw1s!S-E%9K)f}jktFNrvQZ?9bh+-S0k(ef*kdFD($R2@~uafCG+#;O`If*jsO^t_+P_}3Lf`fMmC1N<uOT2%{!+`{{on*G`yHI`b1S7nHw#pY16p-#!$>6~_%`DkUX>IrqXa%BLS$Nf;45HlB4mZ$fWUYk4^4V7r-?efi6<}5<URx!r7!J3XA|-@H!r;-|;8D?uKiPt)S=bfJQn+;$cv(i3z0)b49{QWi9|6v~dqvSVo8dnPY|_KeyNbX&ly`h{h*ECDaE)G#>o5^%LWn@6b#k)dTIBlY`%^I`)H!Z9LYjV71S^Bl(2fG!2#kim0ej5ReO2;6{g5F$ZU%Rrfm@dzT~PkTTn$6|{scmlDoSCRXhjJl*(l=MmYLf435F89(EK$XklYX#yN*$j3|UW}{cz0;5wst0Pzvf)m=zU}5ogC~(iNmAWOm8;r*WG*<i&n3ac5$#O`C(SMQZQdnCAk8sVWpXpMZ%G0e#|rWgJWdI|l`g`gqaKxS>hKKm1iV)sp&koY?wwLwP&p3_5mugsrolPQ5!ZH^%WVhgOCQXMOQ|Xw_j2M;gX9FnI`&)RVX%)}lgGmjU^|rM(OHb&>l>`(aDce+X;+APfi<VUJx7Ym9NABWCAu@oqFuiPADh&a@Ir%j1ZX0>yiCyO38;i#Vmg)z|1uy~6r#bPfoPy^OFQh+G>jJd&V9F}8~4<ZPRW-^CHUti}L9{{LYjVf)X-ra@8NQ@Ttv-y=Nia|N;cAc=P<l$6Zbl-lC1&98G%#+?KGvq_GdgL~NHRlhCOM9-K>8hO^7ckgPLHOT3LSD8>qwHQ_m=B*WfrLX*X&RQUV>klO~5Hs~>>)gn;Gd`O1)@<6P|1~m$7d7(q4PFAU)&bMc7QZSmYL{@_1WiVLz_x`z2HN&k2Ss77^me$dw++yMHH(5|ujuX6%3$K0Eq4b210Mm9kM0p(shA2_+ch<`nHQI!`Ma2seh<WBS_$bxIBeupARv-#{3uXvIjQGx2sdcR3ot9x<ObC0tugVXg|3ivA|fLf!r80L#xA9*{E_WOrNX@P9M9H~pheGw*#<;23bsUawN}@Hu6V^-g+og_R!%Ome404FGN{JEgcjBklmMGi=v$)SLuFpmD_<XcPrZ7VsQWZ*6`=c#1MILM1~h>cN&!+2f`-{_LD9dHDj)p}xTRRp3sdG&tHC?orEM(T9g(xlI0l#eLDjT#SNNT6EXjc7XW2ZO;b?|CfNXS_q6;(UJYgb&FY;w;A;}-%n5-?%0#F`b+KejkS`)w&^!x@oRuR7ng5qb`@h1)vy%Q@)I-k+1jW!3^?E9U7ZW+0RWz+ciidPj_s<-v$shP6blqwN%(9y@N(jQ6*^VsUHAF!ucA5W76bUSgCd`3E!P<F9K5&@b2Xj$HU#qRSnh|doM(LYkwTHI6BSHkz|;J5wV68hi~KoOu%2ykBkkN7!wps;G7#=GHGLU&oK)uc>?U`(eQM@UV?T8(eDoI7F=vOP{857lxMo9J|Qzz0VuvU>_c;CqxvxR`{sxpV?UGd5V0W;~sI+1j{5cMm8^R7!Z*L8s+UoFNs1f2suUt)-P+SQK#6B)*Hk?R)l(_U!`69Sjhd8g{8%+z%uFGPC>q)=0&yCmID;Z0@iG@rL!JJsTOK3=V(2caW{Nk)pQg7{s|DE<jH5ho1?>8{y$*w%OX8&stYm3B6trfIt9&lR_d<k=r!g2S%qV&hJE$Hch^-`plyM^*l>`LFe>RfYNh=KNX2&gT&bQq}&0GqMy_@*67QftSv3JR_Mzai7>gS-)faY8#4`IGTll<)N8%s9%0?3)_M)PoPN&g+yjWL6`COlt&$b*9KtM~k_<u8uA|LM?cD1hOvSdOnO0<b!{J<8)BIE%M!cwiu9IVOw0`iW!k{MZS{xxy&ZJ~w(=^|66?~K3*4PmH1hp+)=f8i$RF{xWI*2XyXb_7p<MX9?WcA5<!^$F0F1<Vc?W-*p98iMM<bLDI9!E^|KWk(+1(R%fa<5|rTR)OYo!-;b9R)_+`mnt==}_lTyeA2C*W@LaBKm78rY8L}iUPYzi14M44qA#nJd*ZpP*k*yV8XBgZ#i!<zg%}lnBexX#q%mMfZTr`z5&kPC=Fm<=zx%SK49&iruJ+(T}QF94HBHTUJgtWqq9PIgOET?`%pNv%_nB8OW?LyW_Q#yCvC84a&@^Ep9Q|FHl|vKLs<^M%_+Cj20ypKW)`RqpBz@>*|TK_PNi8{Lco4%rK$UcK=12{ssuUrs&43;hqGiyG+|!iyvtgiN#fLJ(7$ZIB=wquhA6jq_}B<12SEN*;}|5&a>wW1jMBIQBZmZ-7|PM72^6st^i7|cah=0tnu^&2<OG$#^a0E-89O;+aU{cDe{+lThk?{DE^ht?-G1O|UkdOtZ_WLm<N*Brec5{#fqR{RS$%HH%y*l%T3e#USOZu5c@i(MYMTne)h%JpIbI;u>d;SkWywp<HNFdRzT`C$QYIaUz6VRr7#m575ijV*?xRRgb48g#g{RnG3AAe5Q|0k0-J$FaizsbxFNOXS;^`ZL9%y2MEqwz>rD6dE(+TL|IT)=vk&4*6(&hNoSk14H?35ne`%FOIi{DeWPr86b0ZPmU5Li&L%e7PrFy%49=ge^sV>az*V7&&b()BKa1BXBo9K8dyrD>!nooZ3DGq694jA5H37}<Sg+C<(DrVZ!j@(3Mg6RIN(iHI75EdM0q#uHh1y0qYF_qGonL}wnBE2&E}3r<KaYOWmM7fS;)(-!VFQfIp_1&Y9xz+9Kg+^UskGF*TiEsxE!n%mIyWw}EZYz>k_5juP!Z(y$Z4|H#1LVd^sb$9~ZMNRhR!dB64jpo3>Eo%tkgOieqK&dHi5olrX^-cAyf;2m(x%q~{D)%c^CxP+diGm;UWPMnT4pXvkuKP>hHi&%Uc-EV<0K?C+#$^k`&q_HjYV2*WK%}w@9!I;J%6bf`%ZzdSsfYZ^zjod-6{#+>b`VS^vbz-ZQ?=d(f+%`O%@L0lS)+Lofe)>TMIa>=FukL7d(LfIBg8XYCiuB2FbH0Buh{Ie_LW@}SQcP_Xab#5(3wS}xUR6SH?*mL=%uIF{X!vn8w$q?*<I?Q;BBE(NC+kCy{rWp{AvN7;i`cN5j+-BWo+U4v3m@934F-96Nnz+rfcP*6d+A=1cr-|r6vovG};$Y3eHDeFM8Qa%7BWdo>OeKD?5&nhowti=i>&?_(6a=e7_V4G5G*WjIvFCIE?%a!L3JT@r?INq`<`$S3@1a(#g-1g&Q;Dh?|Y7QwW##TgY3$?B06>>bg?S>{q=}6l{RPXbY^}2{-Fh&Hmx7*ap$>DH^Qlpl!s14qV^)Q1Wc7)<UN)E$;Ts*WzML#xN>K-WJy{t%0=9Eed$nm6Dse2~kgt$TIM{k>M{p7>&K1;Vv8QF`v=$qO`DPsJp}&vaXoRoRt-y<ijS$Vz)xI&~h=3fwGE*YQ%N<S8-y1rAGXTxiP;+Wk@#fFCfr%G|ubbU)gdb)_mz*_QB{cIwe^^(txq*+{m)^V){h?rX5`0JP0wK6W9@FBG5Oa6>%qUS%we*t;<#qNOf*d)_+$IUR^*9eZaGA@nPK5m~~z`Dsz-elwOeDp>u&oSqZvOzqYW>EvhVXkO&M(g9wW<L=})~^c;^K{*r2v?7%w>>=0kdJLC!@6pcVF!28TlP$(;auy@<{h`}2DcRCi{wBy^lp0#;_i=8y1TGD!V7HY2A$w+W&b6Hs%zC@8nNF;wAenVFy?>K6h?3W)=h)mv1j}RS%_;F*Lc|nV8-+`;J^Q{u$AEymdmo6kaMiHSiTHW=`nciP)rnhl}8z5_}9Wr6|$1YXIUQHp*1!nStH%vv;xo<7WXcsX+b{H#U2Dnt9uErmX9F8r0F7)$BjNwJ$urVHR9;k<LHTR_xqt#vgUtN8p$KI|>8bCz!Fb!GvyeH?snmii5s~5htK^UBj<A|k=hf!r-zRoVA#`~CtKiP?cTWWGn#vL~M7)sIB7hT&dIbas4Q$^lb_86EhZTyRQ>7ffQ+unKWa=|6mi?2tu9LtR)2R4Yd#^s8jozZKUA=byk{3Joj7zJ*G<||<a8L&beao;fjkb6E#Gzq~GvoaHOo&y_b{2FT>CPCKvjpe*!$hv!DRLMqPz9jfQozB4L^Hi@Nmm9{!l{p$1Cv#7KoUw)iY(R#5+F&vFh?ivBC{adb+9U0ITg#QudS4~1Ny#V~Zlem^67x~}(Jmt%$fZL1oA8Mseq0zQNHP;zVY(1j5YEsOXbI2(EkSV~Km$a|EYjsZ6|ps%(;-6xDCeo`+<_8;$tqprgVvtgXH40Ha4+P}z;1&=a+Oxv+Z$*le()tW7s#ola8&RFHO$S1YQ@8DFaew5D1sJ{Kv-hIC&3V5@N@Ah?#Bs@_%sS4de_nX__65+vxCRX+4sBlN#d6<+X8Jo82Dh6qobn}VJ%!sZ4N>eR8R<Zn6p2K-e0e1v&IV_6t{XLP!AlX^93u%8E(?}jHBW9PYq_$qV>~8EW!U!zf*$n3?o(Jt~4zc$*9taSwdjW33sf^O3v^QTRBXHKIN=kuQ{`uaw%t0?y@;T0_e*oHt{6e$&pGH0>fjInSBD?m$0*u6zub25r3O_GVqJN5zov$Sx@UxDz(r)YqHi8i6=o?Wh+OV_Gc(u;UF~mlBX!cce!jW4`}AlFd(eAv4ib<I!6$LToGjG8}p!vL)I60vJB(P6u^R3i?hA-JJXew+bSfE$f>9zSJuG%#x!zMR><GZk>V-Mda@^#a5aK=$~^lJQ*!~IK&lti$1~X4c|r#m;;dVhZYr0pZksu&M-D)1-?m7a1IZOH2_3*&6I_b*keV!mK-Z3uFX|Gn>HobWT~B4or;Q6?it9wu$ofrpE7=w0R9WK22Z0f^0-}Nf+p?Ony31-u%s4v&r!f;jJImd{2Ct-ooMDDl;pS!M>p^sIWnMtMJG)SB(fl2^B+dn2`0mmVLY^eLw*rHw1;7O#k?rL;xR6X~EZK={knj!5ynC56lQ9UT^h53|j=M;zM>KRZyZ}BEuptIbk9=DmfH9pwCdH6^|N71}bhFOHb;KR#T^_LhLMK(gUj`d*^Ete!aUxg^kURw;=P7Va%dRQ3o-jtx<9hM}#G+>+=97^iN&H=_BU4dz>o}wv<(Y3)d_YV6B)e9OM9H{W+)0Yufo`z1LNaj3B+Oi6#kgMl$+$8j1p}Ah`j*3z%af49(J!v-X~`p@ahV-AiOxW1>hd{cmw(#*(xOFB^23-gNw8>nNtx53$!CV9<lGE9mbzX2dHncQX^->va!rlj5Hg?A^Ic@d(0FZD>^4-%6u6pPhy({ikbo&$lBA`{#f}dvH&m|{sL*-@5EXxi%#9cx0@JC&Xeb@RvzZSk`**4KFU2xCs8|Yfz{z9D@2EkrlV6&Kcu><#r0QA$Zoj`=+{JSD$uQ#QTcb;w8)dBt?@ICSS3HgcCa&Coi4*BO35>4m-$ZU&lrRfXIR`)4R^6soZ~<~ZNDU~OhSnFdy*suQ*4I<6(Il{MRP-KC(m>Z!L8=KSokr~9V^;@E$*W}Yg``>6@s$-q@z@K5`^M?EB$nLGx%GZDw;8qOls{w%0|__QZNqs9Pa>dJFC7F2VYyiO{zoxlQ_o7!jtpl$B3a>oSo-x)*8x^1#asEMX$zTO6d@vbBkMj?>oU3ty4sD9%unKc3s=>eAhc)?)^0P|1jl3R7DN51FSo2vH3zty4{=<gbgG`hj%uio3$81&sm5I?^d`H~n)d|@eQq7(DCkY4Sx2G^P0y500u1GWEEM>4nsf^~gvPk%j2f}hBsSQUSxxYb$Rq3L`iwtwbOin1J}~WW8WJguO1$-B@(7r~X_m3K^Z&D>cLq930IuOJsK$*q?3=$nLjr|X<sZ(%2CK9eRZm7<2Dw(@AQ==MB@Z%%^#pObu6qz0bCGi3YhC*&hI6!QgySuQ0g&Wq+sy7))vg&oP%EHxIb|8bA8GQZ3o`=8gsFTE9r9j*Lx*J!79wTSp^XZvOq^;ijP7>ozI+P}*}-JlT`+ADxgoT{-D<9{u8^5oB+HxzkhHAxozT&+X_P#(9R;lh@w0yd3S?&x*NfvpWS7Q$bQ$)zeE+a{clshagFQi9N6b--pZN*ZOqT$>HocFqc{f@^(@*)0s8g9gA}bEOTkuK0Jq<>DSv7(W;u&W@h2UABWDXEy?ErKN<fB7&xlg`_RRn8D{tGvNwvvMisX;iwCluzQrO!bPjVkRjau=KU6xTaADZH+IjDUOFd!B|Ul^+uuR|SSNMi*K};THK|Ep*6S5-~gj9lCfpfmT2(`y%FwM^w0{C*7l_0WL=E0wT$T!Z6JaI}dD6$5boQLf}(DhVr}QIVJp$_WJb2&OqeJmk`xUeU1r%^>yqh*B~J)W}CoT0(d7_a1LCcwsNR#c)B#-wBC;#=(QijcAqK!l?|@UD{U32`SRYWYMZ?FrmuAv$e3p7H7Ezl4<?l<mZxn_-{l1hV_I|q-0(DRT|DaW^Ksq2Op^c$W2-~fk7SIh4z3vZKAwFD`l%{qG(mGIw+ovt9pd-#vf)dp$ifyW+1p&_<Oz>Y_ITG<2X6Tf^;g38Fbs!U@H+EBo^A?+SToOjwI>t;%})gc)64z}ew}1;{gOc-e!v;OtO+Hrr~`Fe;SJamRSEnoV*fmS$6VbL<i<rQmVg^@p=4z2v4FD$M>v^~J1HaV8IYbqPl;L!;jEucX!%iUfhX~aT7yMA&3d$_;t0dIF)2lUjsm(Ax)D^5cu|@1cH#tA@qjYXw48@m4#!=(p+x}hp|ik^u>u|a`meK<0Hu@3zX+E_qBU~`JeF<U?oJb6-aWYcO@e*)*PDxx<E<`rLVCaXHx=+64*Rp2uiGuE%$uP3C*lC5DMdAFqCc3sS!gp#_^(<930dmz-3uDGM>-L?98x^x)L3Vr6qU<@`MIJOJyTVsUZi33=6EvzW9QG8nJ_l7=i(=wm;!Md7{%`T0cO;0MYFE%MjXh|!qaMjMwhd*UP7DMvfE|9<f_z)%@hWux~`0OF<f)&5RX^kN^_dTnc~XMrtSWx89H;@ga;W8VwgxNQa@0KC3G%uzybk|5l$nhaZ&B<09+dpbD~!Wp>VQHi@~UVg{S*#ztD28u3cKrLEHn|9?%l+JU*<5wojQ+Ok{r|LLh2xL^Yao_V*^-F7Zuv9;!K~@Ohe!&DK~8*o(zt{jsw(-iv4fp>%;c^YUNs75A1HoL~HE^k>iu#`gwfC@*cG#%{bAc&kf38H3e5Tu*(rdDUEz8Oxp+zWR5vqEsct#r}5``Mv3!xO_*XW?D!_rL;OCy0QptU?CX}Fb%RnHL4ot_?AY`YYw}%$hE#=DD(<7+;X*qA2gR$E<{~`iQrKaR7>KOcLy!rE5xr58hXf}azuL!@h}@Cf<hG!@RO*<_Ufb83viHu@7!1Zsp0ccggCuRF)yk#cS^y|`!mX)VzYRz1ZUvvgl$yS_Zfg<3j_?n(}~4CDKu&8&$jnPtt9n<uSk~e&Bj*@0wSHF#deAn-3&q3HY~oEBWK?%0JW2Q)@Qyaz%4XZJ83XN$da0G<pEoNLYIP)O3)-Cl6DnR*ekgAc~E~KnpT#*M>h0bFqHy9RkS#wqeTZB0viTEHxs7PY{FC=>#^qOs3E=^Edlq#bg_?6#`<dLn0v)10SImVO@l@E=icVkw9>JxarhaGb#qs9ss~i6eJoxo*SjDM;SeR%^>WF5r`|M{G6%>YX?*>@q`2h84A?{bR2F)hOVF-w4zDcS&1$3JUW_mWrI+*%=~!=}lB|JxE3xuapUfjm%o6KU!dIm2sSTSwkXhJn9LnL7h3UbXU~rm(o->{2$}j|!hvyc43spLvG*;1C*fq3dQE@Ng(Y_}fFHMq|^?2a$TM@ekLM69uI8P5C00>djH?X|a#K3%*u|0n(UAaTFN6m(oVg5=~iUxufqQD7V9{(mDak>96F|q-3+C0*VoNB+8nnCj2M>m>Y;@fMl(a}&Ds`!9UUWh}C6l&({310W|&;MJnhTm!_M9i;0O-tDL8xV%3VO<Njl+_&G{X3qxBikO68pZM~D^ZXkm;3SC#<AazzqMW-4#5Ia<X|6$sSHVl1C>Hj+Xqh@Y@dds-iT>YO$?C#1{&xm9Nv^UU0#YVqmfig)uFW4P<Sj~YtO2W_ukl0k1!>0HxD4PppcQ&9`a(8w}0bY|GR;k+{RFuj+oliADxq-dC$a<xl{w$mVuh3xunt*Sm+fW3L*moX-CwPDI^SH2wxZ$UVNt$%M=@sgdg&uZ6Q<<oQgC_^6zFrOtN7x{9as`OHN4@9{j5k=Qu`L(~f^3zFzs?jRePxhB%kPxWHW*NNr@ps?@fj`WSr<Nl=)-3{o2mE3b8I7!+zkLpe=Zc`x3_az(i-dT$OeyN!xejmx)MUPGK7c%nS7wqG8_jb&CB74Hj}3#acls}qROAb>%~)79*RVk`k64`UbN%jIOJ@xVUh0eC9k%iVxXgbXfoZchhLk8wc}o<W7gIMZh!{PDNx7l|PMw+^_pFzyuk@JO@?{kPHF%fKJjAunRog@${PTWG=$u`|vIi9~l6fkxZ`8H4FOgR2EvWYL>D^vcVs8u04J>V3@>S#_iZH+X6avqqYgt~4_yuQW@vvMn^u)il@*m2WNa3wE-$g^#1yw~2jPu$U-!))EZepAB&9?UEgNc?F*yv^dGBrMV@bk|=KU98{b<1_{#I<aL0uqD*)rWX&gqX1z<`iKyG<5TuYwxm|*V{;-DM@uawo$aT#?`v1kTB_gkFRSG$X<Y1?o3ThF}Gn-v*+7w>2O&==MoNg1tv{2%l%*jBmU?#D0f&y)tBKGndj}+tQm6@+YbvYdgfYuqpLh7_9Zm)aHpdTcdp>h7;As5XF)UVy+A{^`kFFGRsK@5VsvhVG?<6{fnhkv4mw^D|htdmNHUIx&z9qnEokM!|Qe0?KKwX#rI$|nGc?NY&dgC>HX9e%Ho`*`iA+zjR?cRaG^AhlV&BgpcfWLJBSUySnSkG^Wgje(%a5z0s8FFQK^$dv&u?vt~%RS1Y;V-1lQh_2NpTiK|oxN%BES*s$Qn#q}LK|zaS4B7&1J|WjY3oXcJ<2i$<IOW>;T<uJjVbljj`M|LJb9Qu3jpjJYiWUuR{AL|Wxi(oS@Kn}022A(&!N2cuHVI*wjBK9{Os+1KMp4I}Nq^@2J50Utfr~w*_N?a-q@I<=pAQhInk>#!W~s|*$vyHwi|FQbg}t|&Ff3(|4S`4Z{}kD>um^ekB>l^b7zd?KO<i+KyoI#>A-ye&qsVi5O`4f)O1M6^e5ULCbQLi|c?A32rA$LMZo`Fdv}<>qqUl`<rB$z4q&SFny>>>Mb#y2J6&S|VsGRF8ZDzlU0P4Nbp{p44o-L<9lg16RZd_DIu&<BLdp2M#y-uyP-mXCtSD_&1=Cma>;PCZ@CB&|DE^=JwdvMS<ZNGCYjDK`;C4A=e)al`_5okB>P~uc+C>4=e`1_Fnxra1WFUr$Jb6Dsv`aC1)rqgk_$0Qak`s`WIX`*K16)1CZY_OizpB&QQMWyNeu?poJ7fWJHp_9odq-79>kM_M4x<NGiWb9c!#FI0X`m7}M>cx*P@Q|zvLAbE>`&Kc7zcyp}Efd8FG-ygvBI%pN+^>KohfJr48AuOjKv$>`80Z%x^xeLzTb}5k;C|8#h<emwF$2svq@w|n8*3_S*Wz$*dEW{r9w?vv-Br8%bLl%FCI0xL|3R56ab_&75ywl^DS${q3Fv*9GZNzY;oLOZ-c?&AkpF}^0O*mdad{;t?=QeDIWI1M!%}VV4+yIAU&7J@lFHQ@N;f(_CR*81g;eDj>F=JF%|Lgl05y{e`$Iq_88I@2z)3$$z)h0qzA?l|8}cdCS*HPN>OqzufI)f>?@+94i*rygFEIuLvgJTUG0yr<s$>GvXJq;xeXo~@@KhNlEeskWED>O-8g}-q{3^1vuB+#TgN;CbJS_QOB>jeTRVN}h3b!g7N+B5}LlT?Yqch2xfAi(Ix#X=^1+8FlT<4hae;fre^99v)M7^DJDR~=}<HTBm2AQ8Q5-4Oli@o&YK0zHEBN6USQ!>a~BK+WHpDJUisE|$i4p+zLq~Sx4^*Reaf9-;VXV0T>kaG>AnBXcYGc&cp_>i~&uL?P}R9?G5;G9ntwTLPJRbeRcX;(@nkav-kAcN;v{!-u~7EF}oa}xwS9fl)|c};0Q%#E*6spt<YGtoRHUOi4VPXe>VRIq+dB(cP+45VElQr`9?n8p`vRZn-T!iN#+MK{!n1Q{`KG}-+)H(-#${pSgtKt(2DFR?xGSxYxX$mR@b*!lI7-O+Bev1BaLT}%!{;BkYmIutToU>7MI*l(d7BQZ4ocbh|<PM5FxUW73S+V@6yRtVE%ti&E2uol5`B<AX{FZ5n-vViEdxU3D#dQJ7#>jK83OT~ZfS1st#?aH<F_W=+eXp%@3oNK}!#~G_RLM%vK8=OfOA?PNn$ts|Ev8qn_){(I&#Wye$gf@T|vir8%l9oM>WI=}udeD?N;C^^Vz=dCA&2hjrm)mNST>!33aOahjv7EV&jL}iVCnw>=z$A@>?6z-dBz_Cc(U<4W2{!K-_<37lm5wFFg>f0O)*@&VYr!!Qy*GjoEy+*X`;71~2M3N2BJF7G?jD_ASRFnCcbFDnq~Yjis$Urc1GPOd!e>64v3*C0#nE(`t#JWW=Zy7-^STYE|LK5sf#oZuOu1!!kkSGFAyHXX$uZ9^9?8e<b$rv|tg+DvQ2|~=G6V(Hv$xjbIeFvKAIfm+uyE@b74YA-0u3exG9W<0t;m&r{IG5$U1^%`San-7l{{6`%~U<xi8~tNX|`ZC0FwstKy@3PzALjR(i>HT<lYlX>Vm0_be=coZJ1kbvx!dCRQzMNJJIkL>OoSeWdnMw*HN*ibGNn3Z>jnLn=OlgzToFt76VpL3=<oStvQ6x2yhEf^3_tt3E?^ctai+feF_Tlc<}5yX*?S**&6W`5^D6ZLl;c=A=9}SQvPLScNk1J4u!oC)zG8_g4TRsp-l{0g0-fD>}D~vT(Y^zEc&$J&(Iz~`m-suy~svU=|D0ilJu+aMiN96Yh424>XasnT#IfRJCHkvLu@%VVyQ8vIjF#X-57K$9D6<Bzypafd0B+1^^lrFxMw=EsCW`OXLO={R4PU^Ko5R<tu%si;8S-{J>+il&hGYNHvL=#IyNC_(R{yt*<8J8S9TaZs~SDJ^kWuZ)A@abammQoq>vdC4-L;#N5HM;7Pm9Y6{W>b++H7?imBM8TcP5nr0zIBXDU<@eb5;67K$l%Q~-h`cqn-?j2higJN1x^{c>WoF-9@%t8;Kgtgo`5z>;d7jF?Jm#88Y<=#_l!7;<iFQL#yR2kodyC7e*fk$E&v3y72@+Zf9b$`IAEXOpy08aajt{Lsu=Nlrpm3?GnH=y+#uWwQ%X-Ag<zdRBQl91n%IoSiJNRWWmONLM8Sjqb`+wYWE-F_YV^vaQ|-L-X!{k~?<!L(`s$8qUc9<8L>1c^4S6ec-vf=rWB6-R-(o9ZfTOFsj>xwZS?G>kF%6?&UU=i*$rOBiR3*lma3qP}NGyU~(A5Pn8z<mTN(a8gUxDR>3)kC<HKXJkj7{JYxf4OoKLGI1>xd`c@sa5<@*ks`0>pPr_h1AGM<}CIjnki%?<ytxbSTbufh9^lFaSmfj;j<h!GJ3=j%%n*yF^N2nNUNDJ?^XD{T%Fc?^++{cbCi(L{-##+v3GJ^^-DD8<}x=J;XSC7lMjF#<I&Kk75_1JOc-`QVj<fySJlv<id1X9=H!W8{vj_3*!A+l!}ixs*j^TKeFN#s-#ERd|sdno1)zotj8(k$hF>i#hC%8^S!KZ~$vvfZjk%xuawtUOhAL#fad-l0i_7hEz*hpyG|1ZshPHy8*^WZ?SC242i431apW{?5CS&pXLga2`W|;Y`48)1rYlw{FWSnx~GjTj4KmNUQix_h+KE<s0AnB<7iAa#v=I6i%W=%t9sbDp7Cm+46-yumCBNKy*ZF%G%&0+hU?8$J23$!WpYSnU43Pi7QliPXw%4LuaHI&iUQwLPx@(e2<)cV{MhoETs9?u5SyTQQbPeiZVnfvRLg%q{JIG{-Gf-oqz-X<8p{1qm=Xx-f~0&>1TI3?Dg!%TXy-7v04w-;7xQBD8r-~jtXqdMG%ztQ^UqnvT~#r-_FO|{V;<vEq*L0>jR&Xq*TSKLb!+ZHw4D(5<i;Y!aNFEKEw!Ph--Ty4_W|NbM%BE9QTbU75xOs%w^Tp)=XK$zt1X7e^Al-oaOAy0SEp+MypfXVU`&24Yx0p&2pU#mvtI6k8ZT=T<)^$CVE8yu!GbTf0@DEZ@AgTQK`@;GVBWrD9tYdW-rR&3?(@{GsLn9_#9rpDe|<$R^zC7Okm>%C!!e@DK;^92@~*BmlsJBmOzy8e!c)`OGz?C%J_|*o@YpntPG1}AL3L6?T=t$?8sj^$N1$r8lBwNW5w66`>H6!LB?|lcKRB=3~8a+v@6F6*uyq7eBEh!Y3~1gw)S~kwryFpO8zz-nb3m<0^oq*>i*v{nH<(yxo6>T&kE|&zakEd!Z+);(4B^5ws~e`k%OKk!=-XXsP>67PC5+H7Q%#}0NJ$}_KA#JapDpJbUlH`DE@(J_vvw><;WdZ0oT}DUmnk*f~HZ0aY&mR-c-m(Zc<Fo1p(hXD^i&SRdejjvp`KH@?L+kl%yJvFF-%`uhN%*GGC&_EEmxHY~j93bPF8<F@ks$>e<ks*syEPVt(jGkNkmlaO>WKn=si$bSsz+Z*B@(M_vkM-u4Dcqv+EhWVuYDKYtM^d(Cgt@(pyYWe_Y!n*B;??;Yntax@C9KW>}DKM4;wH1KmpUZ0wWf0-`(S9nkOs0DCx63E~V?X=?PrOy!qgmIiq!c~jo-HgnDPHFS_N4|{gh&mI?{0@ORwQ#kZoUF~+jAoCqhkP5+Y@_9`zkG2Fewf04TtDvqs<{$0IoKS|QM-h9*%6u{xPsra8ms%G;<%>5JkB}#$uk@Zs|5KqPFbrG%BX(<uBLedv(^H$<U7j_?jzYj@jk>0qury`O*5B~djj8F{wtC5*9(l`xT9ZYBtnQr{OC!#1bdTmg2R@>xPzjW|DYg5U4UR`pY6(&E4G)mnmC8{c8l**pi+`B#@oo@U0@rj$vTlHjXAN&bmdwB|D1u0{jq1|tzOCv_es>%-v0#L1z5*a4V;6S&Wx)1d%j*%ge;9O@lz%4S_K~w=((v)bR)INFe*PKAOk#QMEyoJEYML2W4D^J^A`{a(|a1SK!H=BcW|%~d(JocIu}&YhK<`B;-%+KF<N`EX$sD@#`J)OUm;Gykct3v>xp?W3?CGGh!uZP(@uWfEK(I+&Luny5~CY*03x*t)-6orN;*DGmcHDJ7r{%s!G)7c*xFvia8WstD6-ExNNQ762%24BjBAArx=JCUE5&#lVsp^IV5}Th0nFFC-w*MgnKPEcQ42>d+O(L}p_h;?LJ)Ss+EBW7gB81lCH&w7R=Gr#L4znkspJ+)cvT&U3;8eGX(W|h9@uPMk<6P8F|sXkAH>xOAPhoJ=<cEL0~-^hm;Gw`&0sOej;Ld&Tce*rFj#&Y@D~YC!3r^|w1EXq)H7?+CGAL*gC^HMX%#{=iZ+y@2tp^^O37>SAFo3=LvJyR*7h?A@w%L~e<>uFwFaZ=sP^m!0!?aMr{zM4%OcLqon4Z3-#QA&1zf9uU`<t=d{?;XRp5a`)zzHPBo<2AjeOTk5-ac!M*XBk+Gs^T{1H|w=-a^l=B$8(<oo(;yw&e$D?49o=p5P>`(zct?{om~xDG^)>nXmXDZ3AD!aLovg$$@omnr84KsIq$lG94frZHg($3Y_*d^ce}pRv_EpA?G7o~CQRFDS|;gq2t`!sJ$Yk;pTft>ex#Gg2vve<oXk0PI&+MPey98C5`!S%7Sen$WJsez}2$+2V1#HH6r%mUBiuLd?pro~|+~ug~jg;c!D?9keEK)8am6!<975K<4FEpQ=Hpj)Y~{;2u2E>LswI9UQ2}R)xRV!PN#r!Z-RJ?O0O9$5sPf8KNsrk8u%v%^s@0&uz^)P{maIzJ4v~ZRMI^BIRXm`z+JUlab_T`$3sUSv5is`{vFz0|kZz+m<mL(F%&~F__Q}e*9WXN+(Szg(Bx<QPc9k!{ZR3?TYIuY?NYn2RaJ;n9C!v<)oSBaAM)a@**TRBQ<KYg^8y25w<*X{z5U3s_YA0>EEYaKR8=9NTM!HiZ60+7#qvBR<v?Io9uCEmCcp#NOI(R;tT%H#2-uIM7F8Cxh4zVj)aA*p`6L87!@mvf*~x(q1e>wH@qv~eqcch5AM81&|Al@VY`l&+C=y`lhg_kG#Xct7R^!P41|b$BaJ(rE)WYoi|{w~8eA6W2u8+@MO@1k>lKGE5U!2q8JGcd^RW^vCzEm$8wm~VPyo*Afu{I+L%Il#SdN(HrTYie@jBZb4auP^(i}g!f!Y=D$x^QMc4>6${&$sB0TsBd$DiHYG_A<|QFraf|Na1;G+8{K#(cwtuW?$@G`QhBpN+da;Ye=r>4K`TM1#unVQY!XF&jZYRV;$Dp4;?3$)nL#(SK&a>qh83b$^m*r~gQYX)8+Cap`%mr736DEfWx{2#y_nA(T`vA^To)gzOixsH|aLBWPUZeotLLVxma21r<xjfGE!Te^45LBg{J#R=<CMlA0m_y~5tgk1Ou(C}xfFyCLC!M-+~3e;RuRi}r5mW+@CEuE}`g!J?p^k_}G7mrc0F{>7ZSMr<fBd-75*d~g55%qKNh2QERL#0FHLQ0!K{gWH92g#xdjWoUfbh3uIUNhDX9^`DXXCb2uU?cP!nR02A_rZaMm1H1jtsI?`Is`@+IiD0Bpg@8%_Cth}V$-)279>~!Cbpz4^;klU)Q93?cpnXSRX?5|(7J^$4Ieic<v!~z(f&*xeQS5Ky{xTFFH%lwc(3XW1NNvmG<6gc%J3k6oE>wAQp&9hXR|<i*Fkq7}N!n40UpRk-fvMvHl8Z3I&C)f0nCi`nD5Q=dvbrry{zZ?zky>>CT-{|neMG@YH_6HfOu`Wt*hmmj8@-6eN##d)8miM%bfc0d^CVu8lLtyl0}Xc366g^U)WFxsk7*=)q3*}oHxUYTIW6N}#ss_f^0cmzg8_q_(O~^@)6l|rI{A||msB(KxY(nEPd<~K8*lko5E=zFahOu?N|{%*7KU)8?^YLaaFy3>kcZthM~_Bu3huSU5J}XGN=)M_i}Y)+2uM(3yP2pSOA~KL5{DK3G3S@02*#$`Z4-&D8A+Z1M?mgNHwN!R;lg2Ylqr(qO?{lK^<16q?!YEz@{IfOFwG7-+tR!bTexP=2|UzL17M+qt_f-{G_sMR=_xK%vyMtS_?NRyNQ)J*Hk?#v6(`f2!v$kbjycDGD6bgHN$^*gmz^bN`LY3w^)#K?qIgWCuHtP2<z6PV=|Z3SnCwuWXKWGv1kRpBxqb}U*ORV06z1B17L5GIen&b<|0Y@F!0QC|Tm#NwXe$PHi>pMiqhT62_Oyi0^^+G@7s3UUnq0Jp0jGURdRvDd1Lx$@b0H2O?w%ZAMrvgp7G2C@IAD41Qd2MOr{s~#r}pG`o><6>y34_ii>U}UT0NLh!ow^BtGKsPmp5iA#IPUbdh=bjx9je3MJH6txO|)OBVa?-3D6~>il@#^=pJigOD-?bLfs^;u`p}sx`#n-vlK-VTRl)Jf+_$R#gMPbe2pP3yq363eFp$SM`h4`pTCj6oRS)bh#!?V_4%2qtx*VDR#v2ynwzE$C)**7N>!P=1NM;7OFC$87Zs>|i&1q<->A>T5iU#CSXx5F5CYq!eU_w*oFZYC@B91Az~TV|7?z;s+30Cj9HYPUg^t0MDF6#<;reGra=`<`C0%=tL|!1x8yt8VQk*Y1Q(YC{wntlQ8MFNSBO?x0lSS$rcDCR*LB*fJfs6b2-J(xF@>t&cAXHQMDm(UY>qEOcKuU~?$@F1}V*2j-+XIeZ^Ix&SvhghmV@+y<ZV$8l9M}KtQWuxLG)T{uyA92j4*ihJ3ZZ{BCy;{&TT}t^L!0(2VG^|JEps_OW1Tb<+7>L{nu~KuwaiV>EE*kV7Ryvnut2+hpADqbA>)`1!2{hNef=j5A=snW11vB*n5Cq321K;S`(kB8?!M9YN1<v48E|!<0r{3xA0q+qmdR>-%&h69pG2vynm)<c$N2=4uyhr;KBG%*wYk#rC(7<_h7C>BLfJg+N+c#q&CY9~tuJ-Q`KW-C=Bw1k2%6}M+l<Z?jHkkX;rY(~`Z^`mHGtvaN=eWLAcdd4Bfv|41Qin_x+GWE?vYR<*}ME+BQk)Af+QF9x_yD`rz~10JpSVx0Z>d%0iP&c5-J0fq5pps=Hzr(GP($katM)=OE})zLAo6WBSY3abHHbSt1B6eqb{@NA;#mxh$jV}Vph)d=ti?sr~5=<$e~byTo^)<D6j<N6ouH_9s$BgJ%%pHVbv6=IR59y6s0~{y))JrGSEx0Rk7bruq42{|CnKcH26Et%Yijj%G_46XGgrU!VdBqXz7JgE+4eh=xS(4_Iv^wUl1Q=bgArBW(QOOw&O;TH@~0b85=t>DE1ZXH!Pt_G#H4;gbI3Ej!z=+ryB`FFF)^J4>S)h?{~le@XRLbi@JONTx#zlyBV1)Ehl>3Ikdo~PTD!fbz}H?NM)3eW4-(vK#L#gI^BNPVd%&jHKWKeLcp=$0I{s+^Mu-dxk}&8;RBWe!&*dGKtT(KGv~!#%!Jc~G`YS-#)QRtXokZnkO#N-YTN5)&VmUy_lcNbF&x=V{T+fytQ{0_(jBGTKG<n1a+t&mf600rKsRCk69AZ6><xU)b1owLVhAScQEFDiFSVPQ>W6R!f!wb5@C5b}9hCwkeMk|z7cEiO6=*C?C45Qxc{)|cMI!8&{`s);ipjwv(dBVA(a6l-OH&lmly55dd;w&fgG6lJAmFndPB?F(l+4ii>MMxp^5)P4kp1!+ju({7PUXV}wmpq~rB>BSU`r7=FX=HaHN~qb4fZ3f=$2^TqbcqlDK5QS`Y4>S9u5et+J|Of2rSj3f;=o<Z!OkYyb_T-AA`6i!bAaxa=a802tm<t{ycRI1ToO3W5y3$&pD)~pm6)=X5V@MZ3awoD5j}y?9dKGjl_z>$!^uvMrT77lSqGnS(?_cpiM^Hl8p%CbD~AP&~?Zd>Cb|#`h>_nh1T&w6I}0w@cw^so0ekU5ZZ?b=8)@@UNp&2?^u1Wy8pLWLd6&WsFh4>`bx8hn8KPZxgiBxsj#yPMb5C2!<pc+8SBpkSxO{|G=qLSX7Z4aV&EYlpOzwUtY$#~7K>h4vMi=4j0?U&bzj||B(6>LZf66nZu#q*T<X4fEtNu~0+Dqp$Gq`?KES~Sa<o#1;MmPcc}So-I<hmbuV43iF%~j6P}k<CUbMg8QsT*xgOxznxD%6`Tz@W}l{6K>k1UuOq*GfF)8hXSp^68%w_Qt8m~GsG!)+)V8_XtwxjL8|HViUo1fXH0<{Z{A;3fjDXdmOnJr>FWAEe0~b-HWF)7+?Mof`VFmw`fgXDZcah|d|BCxvkyC<6CA5VmuanlPR_*l9e!E2Je?ivuz{fqueLZ-vP&>B1P6W|eK&8f__5DTd`sdoiy|hVask+&ckgbY?Xvx)p^izWi@A6|wEWlmVQ2%Zn7o6+A=NlgU37r_xrQcFqTGxlU%Yq#qqA2UAi}{TkXfP&2l{6VMv2Gp`Li2y$c0({JdifDQCGNUss2IPX6$1K^dQ$UOou1MyVO&>MYO`CwTj3)(p<!134)KTeA9O^Fu1I_`Y-@!w*iT}*oQk^m&s^r1vmJpsejJWJ*Z&d8A0o8W-{IhOs6b^|zniU&H;M5_!w<OP;TuXNuIoMI@>>t6Hyj`-IYxoMtJ#Kn=p=e`_UGnBUc^mk+so|IUFHM*qUvHtu?q=|_#%C~$DJx@{N#U2uU7JCf4J2y1|w47+!Ep?gj{yWCL5UB{uwmI;#JeWVo$zA8}e2{lDd@GojFChA1d|gp1uVnYS3|W9tI1-=uUhR?DToGK>Xh2;iLdozG3C{URq)`ag2^B9Q3dand`0S2+<UHD=#Bs{ViNP5pX=)tMg&NjsZa4|$YVRjWI60>8oe)=*1dLtT*!cDt&`3WC{Wfx}0FapI-m_foNT`Xa6&uJc8BIF?R8oLEl5gjlf$4Y0d|u_(yC3<}1nx{6eCko%Pix~0R11^RgV71xO4dG;20m-+<R=6s(P_Of0FV3iF|FxQh+rh`-l+8vKhX$)m!<?@XS`eBfQ^va{f3Ed{5Un#GB-W&52OJ<8uF$odqt=CX#YUC*iJqnI0cbt$V&+$EHUS^wpaX)QN87jc<d1p4z|W|Azf@A1rL*o`;(D%P2Z6~xMPC@mxV$@uH6JjCQv3&-+y!JnsvT1;K=SHQ-OF2@37)@?bZ1WyQB6cL;JM9{%5z4d*;VQ@AzHp%@&Kk0RsD*!W@)vJSBz`02wmXayOaOALt|;!us3*Wz42TaEaFg?iq<F!|+EF^&!{7k>dp($!a;1bw4M2YOT$k38Wc;#0#X0e@IJTz~zX6yP*c{FauU5bxtiuvq2;#v_>a=RpVpZKPg>6>X@%d@%PLB1d?(#0)vHYB5z`HU<GCfGUt{@RM^a%(VI?XA~M(Yui2k0?KqlwTaQRH!15E&mFeqb9dSn~+RjoJ=726GFPBizo!=}wWCYcOHKUn{zhp<teVT<+mk);ul8OVwUDNvuR{JDTXjhh0x!4#qJz{GRQrG@85XRTziQp@Yxbx`fQs~(i=HI5^DFV&IWLMcbBlF~^AiXmKwamC}ZOj~e!H~>M${1WdjFoe6!GiT--m-m5BRX({5B>cY#8%zh406c!o2!R$C@7fNxoIJEFhvsJRd_ieI&*R^?w+9eTAK5noq|b7bUqG$=86)Xz1EY^qm`sZON2XmVV1{KfLYHCh)(d;VDq)Oy&41X`XV=kb_2ilsg%dV|I`HJ8Gbm6YopNc_%iV$vi?yFzK3D3(9<bl@D_4v^U>LYHtX=Cf3=rDQsaCtMW10BMo72SS3ZW*sQJ(0{5zvBWkt;_AyPBMeYWum_@(tL{<2~G5ab+WaaujSg}AIgt2$xR$ScHC5D+O>H&yM!(cqWjWko7XBT^utV7)DXx)EI>n-n31KH)`-=;%(mN<7j?z~($BjcjK(B8s}@%(H(JBopgcCsz)p$ZbknqC!<F42DkMRg}8XWvg}k%ZF*Z7_W{b*2$RAkN02=HEmK*42jSQSc|Q$FnQEo)G0r<aSc|&G@MMfl)d3CI*0(Y5TfmYS>=9SjPpnL3w}nTPN#g6kl4rBk}MVY(H&Yx0{d!HLR#aWg1~(l(LB+K!fgu?IJz<cLKF`1Xm(SpfFI$RWCBt-T0>ZZL9`#wiK8&G7US>f+mKK%g9Hsde%$VzDx{tHmI{I%6YKD!Kv`IL2#)j7*KdtS8NyQ;6xLY-IkirW*$Z7UUR=t?Zo@Q`1z?P%-M%hFZorQ3z6%witdjgF1w-Fqb2Y*ujI~baqr>0G!YdNVa9)sFJDUZ&u3^-pNV^rnjcUcJMS!2mfl1O-YvxtT$ns)8$MHqrgrq<2AXnanvB0^BEIe|O+OpgFy@ujb(8JXAZH;Qn6LwLr32rEgn>wy8mO0G8+@xdE2__$JzsWYZ7j1+H3Sr*zM_MY7VcrO1HlkGQBf2FGS&~<wQKGPjeTZ}<(vA%uB7cZtS{-!Hp2BN0Z>lmfk&_Ov#Rx08$nXxeMt7&PH42B0i;BadYr)Q^<5Dgx4I_5hf!8kBsjl)8Y9Ns!Uh~E8S=Jb*-+zllyJmI{<l$QizLSIH@jDDt(1Hex_NPy02MbzBgN?SsD;}Z!nQ|-T0O~VvcL5;q;o#Q~w=Uxybnb(2eaT>fPl_+VTkawkgl%N#L2^_<yhQ4Z)6o$%Tl{gztmYa@t$(7?T&auFXmGGEaFQ<CB}>Vi$Uz&yDKsI<D}%jc6_P7Ry^cPO6n>&0`i0%PS%sM3N3$UPSs|N71zxWz-vl%^==xRF<YkOw1O{o1*FwR|5U1qe0-Ru!&tw1$ecQiCR-UQaJ#K)Q8K_@OS1(q5d7J%-wa&e-sbrsA;Txf(7uNy8`qUMIyy=0pKJM6wk@zf-gP64Kh$hn*3CniTT`n7kh!oP4v?Iw`oQ7I$CP|sQLsHDij%FVahH~qN(*uIEUmNA?3L+G+bnuIWUXbm-FhC#vI~S=yG<4xszbt>Tyi}J7$L{%x-RFVXamWDC2xxqzd$F@=Qnmf0ADum#HXO{UO@Zg07;>M@7EE(aTbd@>0$_%ufT84z2j}MUkHBP29S=B>Sd91fS^L63dWT8wZx<?J5>UcWMx$j`F)mS?30GOC$=)iSuff=0u~c!y=ESo4K^`V5J(3#jmI+|~SGXE|%H9ghQqEVZH$dUmL~Qgyr^*KX_7wZA6eRD5oe>j5Fx#AtEIaJ&6(NVK6wZ;p^T(87<OP|E;w=gJTPFaf1qZsMzRZ6iXx9zeW*6zi6eZqBbq`8k4}MD%0b1=sH)gkkb~iO-0sZI)!HYYTl9c35$4`PCm$#zu^Jo|lU)6O&5s6>1K$H>TK_5DG@lfs&$z<kkyTW6gY<kkXNhp-pu=oC>Y3FeeN~jzHwzvtx1FhXmW0sUs&Gq7%0;%3)oM`O2;hNmEB8K@$BN35_FLkyuqzuAJYR<Pm5x`qsZoPeykg^!kRzwW2uW^K81!486lNu{C))IiGy*T4(gJ75dR=f3s!mFH6-l#onqtv<*T2+1vqNpTTbs=iU4VdHfp=h9YRe@h*zaxaLCL}P!HNF;<KZ;KtOr`lJ?^Tv%73AAQq|yHiAc9QN3b!;Nl-J^D5rfCaNb>5mcvdF@URYL7?qs{J`z4FtRXF>AgW5K(z;$Djfml&VMr$D(7sS3JRr)sgXyaSv$*S%mI@aKBl!d@m4wsIpC8c@$%!fld^W#Pmf;nT!2TOTF`5UBax|W*5ktBM>SabAK>e^m?gIb{)z59I$7vst}f27+%Tml1mm+dCQ)k#B{pj~b9^@o<V>Lh=DDZ02N9`4YuxIad&?OZc6G_NL{9*$`b>ay2q?X|ZAGz?k70^g08{^vGRL?EtrUZ5v<u2kIm9Q|y}(<2Jz#U04sjDw2=;XaaYAJyIew@RCs8)&znZimC$Vxa__FeHm2#f7Nm`X2(INCZR}?CT#537<w@Py|f^0I?(;tt->qZUW@5gq8|S6qI~(e{x+)lfE9>)ZT9XFd=`*^uKAE`Jc1-+soF?&MiIqrA?hNn1%f+B4d>j`45_YJWaWV`)z->Rv+De*qvTUPBz1tHb9-!634mB-cr<~p#A1}6J*658W^`?1F(bljGTe8{WYGVfW_}GN6vhss%DOk(&w)Y{xpkal_CCr4n{DM^T{m4y2c<KE6UpQZW0!i#)z6zpYnjCfvjS{fEq7p!3ejDcGa`XEolv5nNY!yLXT%X4*p9<NY&jdSdILwIY{|y&#eV{=<e*;Qtd6?iJ38yq}-zPp4~@-m=at;<gT_R7~-dcJ!)ceNL$YM<`}=lf+`dfd-BL+MqYrBILQE_N=vDHSbNCrg6ut`3v~V1cC>h@+P(Rs`c#KH+?Rb5X!f#An?oBJn4sA@W^qLqoQouB5dB=UHS980rC30aWeTM8!FdRNxS-jzgEYp5hAVliB#W38xFz?|oF)Z9#QPp;7>bg6LJJ#&kM|2B(n|cci=aY;f<tYvLeBBENE^qh@a1;m{Xj4XJ<hvGIc<jCkNz>5Se12kGWY%9%p#2Ei&hg`)Y0H<o!v=>;BEPB$XXBa`RCEOrO{O^d*BdFAna$x=F)K?=G<Y5=f(=s-}kS}8%*r$PQ8j|V!LwP;z<LJ9dUR70r(Dl8=th$&GeL&V%pFxFlq+<Y2^E$))fwhX)qis@b?iY`x<~x79@(>80lAOd)O1Rqzh1LIZ+=%Rz<gR{9z7!f!^=hu|f7T=xw(_8RPDntIZlzr7G&+VUK(v&YUPRpi(O)-Q}gU^qs_igYdINo<5@K2hl#l!Lu7eWis)eG1)?I=o392GAzPd7fl!hPh<Z$a)Ir_j_%BEAIWo8oByIe*tglVTpy!`VQrt|uJ?Du1zu9@G^mKV_LYG8QwFM3k0H@aSohEqm(d28*&u2Pk2;=-L_i}?(mH3pv|fmU^vp0cRYv1xbBvUu0bEZ%c`c_NV~JIk>8slnL&h=&z%2|7)bh^+_ywx2_WhKP;CE>a<Zp9|=DnBs7{EF@eJJHU49!#`T+!}pXOR^8Djko{-bc|^1s&tX&2k~LC3j04z!AL$rf~FRdvW8D=&SCL5sMR9+(R9YpX}?sMVl(vho>L@xeEutTqk(S)JH&z_Gy)(Lj|S|h`i%d{QX6GSGn&a^c+`^Op^}cxo=p_MTs#Bt@iN_TmT_d-$mLLwT9fruQ#ugknL|-V^pc*FMB|}70-G0YAEzolgOi>+74;T<YcePYxt#Gd*~ZCQDP8uA)7nWS~t#og;PY)(sX*%H**3&E|d<#tu^|cmUc2Y6K~-?J9*UrFaj-$zJJ43EkBVtjeK`Fdy8GiNvB#s6@Kb{pt#bG=bc`4PYu>W@$KCt;W1!SR@1$-XJ=M1yXgD%@875}@eFv47R;Q2tpVA!en3`6N{|kZy{9l%zhNfxfJ<wP?-gl84j4YFm5Q@nw!5BEbU|Y-Anej&08OUQrs>n7v6sD&UX>2gw?9I856qb3aKJV!N7e#CMF#A#AhZgr2FGc&xT`2vc5Q03D+~<;-Tp!T8Q!B5w$-Ec{=W`^d%{iS&$kbNM-Fbq-0!c>haCMb7?xDV(D-=@YD0>Gv(8B**ucC?UZaT1py^Y{${u3tJjqMEWNc(VsWZVZ=U%jx>xj3aZr)D=sEeSc9eurxqUo?-Z>c3OQ%i%jIY>l~B@^|OTkBl--(|(d(5v@QssMG%$ls0Ns+9FecX_6zK6WAAg7WXYkS2O=A7~u1BK|)!xUSS74mj`+_tMiAVefCDDK3-yU-N?Pf9e13e{f*;+A#8_J47dBlko#D%1ya<DT(~TM^`g^n<OKwAHfWhGfL?Hji(zhYBQWiro$V_^yizNCnX2sHk`j0^(OC`C|YCDKd!<z%C;>~7JD6|5^o>m1gxdtEli0K2=G&3%Ll%(>zYd1zl7Glc!>1D+Y@x_7-K$p%nC>V&Pq=Q@Ic_tX1#lgKq{jlH<JUdTf`dz^L<t4gu($j4Q>vN=Cf#hl6l3QK3OL6tuYHw1jACmb<=j|mR6aeq&<&=1x#*zjh5EEOV~fbNpyahwTMK1jD8a+w%u#-4Gi?QQi*b)Vq|c~`O)<!Pjq7SHd?OuA!5gg2Y5Yx7<<DusRc5L^034QxXrU$(2D6-O0$4e*Fqh^(HjI|PH$vDy+cNE@*6v)zLiq^Q`7Kqg`dwYU4PHDDVST`|MKD{3#ypaGPyy6yd)xeq)fD-=HM@CQ~cA(snH0tXhpfSjmDPNw!yZ*q7AzSn^dB86{;v_CEZISFMreRscL#+q@jAF8vNZpA`8AhIC&$gH{Ci*Qc#&HMJL!Sc>}4VU`48u7hjdaRa#t7swA|By-y?*r<}wV35cyXDje_*Yd$Zi5;w+<=)y0!Z#ZO6W-PL{+ueG0j3p#eXjqF9VsoF!$ddqo?CM?2DB!B+Ji42D;-N45YlkDedS^jJafhUT5Lb~{D{6z)7Ws1ez+>oBd(8T=P!4$)10N{25Ipsr5o%7f^J^~dWamp}K|f^_(Utjl3@mACh5Iwg@)pCmoQmJ+u00ADQukZ8G3C=eJ2n2-pf2{x{>ov%InJJ@3MrH>&#z|akc>~roNaA@3o$}A9h|HdOhIe*8<HIxiq6-6`pi3V#(_Wq6II8#ePs4qKM&1wIL<gz3M+7`fElEWBeC-6+*p*3eL^Kh@Pc%w`B-Auc|d&;UuS{IA|=S*BmtRdp|z{-3xZO*QYiq|W)s?yQT@t&oW5PD@>_KZ*-3qYp@mOJ)sN<$+;EU)1@4?HwV|a-z15&_>6iAjChm&^!WgX0c+4dTT#;QZdaP_a6e<{f$KX}HP(f4c?Nruq7(+#N;OduQ-Q)h8p|H>(f{Y!T_p9hE$iYaDu-M}K9C!>WF@tAUZ`*5SOkxvIq!t*jV<h#uHqc*EmV#B?AixnCz0!%KkCa9^aR1Mco4y)GB1dz@A<%L*1(So=Up^8UFzLDE!2I!Mz1FNV>Sy@2G55S}Ofn<z_DKutgB=Jqq|t!d>mxsg-e~!$JEWdx-<xk_!1Aym&cAquy(JMLE{Xn5v%}^2zTh$XU4J&JeR6ews0I=wVRfC8=D>Dim_IDuvY|WNCHWC;m7h|}!0o)@39LnV)T4U6Y@jj%mC~^soX8enAd7$+iBu&^{R_m68^+~x3Q%3*o*$k6pt8XPo1}lRlBi#A_a_kP;}E&%rXxQDI+WfMn~AdbCQ=M-rU><b5Jh=NwIL5lyo0jRX7I^9E`w*S<e^>-p4l5b?+KObciZAK_%UZHxvHM$<5DZx3h#po{e0Pt7hsASdL|N@cegcoZ1h#>B;q-3a~^eqneW%<aBzLdStQ*f?ji#F*do7mS9u{+_M`g>5d4Bksx`eF8~a!1RJE)32lrDl394a6x3BF~#gB@#xR`wn$VWmX{uUf4-?1*hHYVJ_5o;`Mxlu&nB#1U<5Rra!A`;mOylp5b|Ff<=y^yCvuak|}j4Uc)FpsHcOz&=86mgb*brkSaP7_!q$ZdHz&QF5DTT~^)x}Bo+Iy7#BGy*WFthgdH#Rn+z)rmmh?Qhb}^!>=#-F>Ey_&AOss%U1Pb!9ynis)evpc$kGyCz2rbzgC<-Vtkm^m%p@pX3h1`1@|RFqb8h&$xfW2XX_NgW6XNqo2X`aF{^$lI+1SptXp1@E2I}GLoneTE>F}VYkwRWQi37JF${fp;@Lc?TWH-tw4ave1P4?Le%hhsmzPeD9P>lwd6c9Ah-_J!E#kBNpvr5bo_}vBp)-wGC&B_J>n&@n8M(rQb`g<TweQqozw;*`27><EQmGtDb%<o`Se@7%+Ym*M6^*n;HCzmP7N+f$YzRx<((s^Ck$}!CswcFGbL(oI@^w*y(0dXslrg(B1TF1GE6(;Fzy5w0#)TV=;k*HDpWjI@OXj?x)HxD*c0N@28z{M=)XmV4!RJ9v%ke}ULvHoAq8mQFm1uxa#3D10ma2X1{d#Wku73&rsSSn(h;3uSI$(na{92MjvLEJY`1C4Q6RB0<GR?FEMim1w-;oG4+{haahw*BZhOz-1y4Aqxf3!LTv40@;nNOvWrx@h0rf={mvAIBg<Geg?xUcP>+2$&HCi4ZZJFlCzTnbba(meCBhJ<~wzZL+A1jt$^6(zwD-;N|l-Lu{-}fL~iOPP>iiqCChH3HP&F_<tc%EM=maL7-U<M~M5I?VnIsdBXt3_rZNIFi9p72b8gGO(WEUf{%5%PBM%SFI@O}PBN>?_Zoy1ZUhT$$FPXY^w}!?w)I_n8%3Vjfb={vrh>a@ZMgK0*Bj<#(Tuo$rIjzGfvmNLj}@YrM5VUc6SR4tuvW$ilB=OO5ll;a{-vswM!GAL>kNC-_1BG0N1gdPq%nxFtBw@zdS_y6mJGA)m}?^1s?Pn+1@gk>mY0DsM@8a=snZP(hGXjx2b_N9f#wX<XME=WZ?M-fw6)44C7R#T*=LoTCkZjg{EERpf`7BTCsEq2~*!&W2ILeO7Rnyp=}U5!NM|MCFt`dW&`%bw`LMT|YksAP63@jyLU<+f{UI3g1$vdE47@apKEHn%8Bp!`&b43;6uAD*#dl#a~ij<5e><n`tbZa9vtPB(R1-W<cP`fOF{yX`Norktx~f5uL%7EoM_GOIeDE?J+IYs%(`&EaNXGYvbaxv3A9<wYa{xLI+qTo^Dh0YojNq#5S(5<^7hj36Z{vJo@vHMk+M?k$3vlj+3&%Ue{n{TfS+<SNG#w{Rcjx_@=xAEV*waYpc?9<lq2;3z_U3NIEK2<+=JlLjV3t`I7{C#7iq=Qza*lRW&i$#j8)9<6QQnoKFp>DvTMioFxFBe!{DM%5}G*5T+jK<QAGj8z#8`1O*V-LZ)RDi`g`dFq||N$q07a!OAwG%}O_%N*=L2<}^VtIZzRx*YQs7ZWuX{iO5QI#EQ5A$6lAlCdCH>3SOJr!8n+==HDI2@p2qY6clID;3j}8YgGjED%KM;LQ^**Ed-uOJ)`R=7etn6WE@~>qyd$nFC*f$zI7_?FijXgH3<aP#F3(7nP|lH^TAbOgI?~oC@p+EP6*mRyNmq}8W7nT;rjxKbV(lbXRIL?K4t)aD`{4<0mqae2Cj5sSK6ZRxnfF;E<08o(0;^Eju8d+MkFdfhD{~(5WmOq^DgQ`vCuY<;ncH;2Y}KY?6ex6$Pgs`Oh&MoDYOP0at~+g5u;4tzDtRL0~I$w_a)+QyX@5#2%Aj?%j~cQ!gy)#Fr!5j4@C!uAfef0hdQ%@e5DK(GS%c-#=kqEbM62dN;hX1A}3NFM=i^|?kscEeK_hUM=S!m?p{*brH}RwPzv}4Vubmkvw_~jym4)#YTg&?i<di4&#J9v3oTbv4C}ST9y;|jJhh^lsZ>tY3#f%Tw!Xl;ME<zYvRv>Wp%ZJh-a&F>sW2zf856(KuzVUp1R;Z>g#b)wBAS;ZJ(g&0j2^_z{HK7t8Iw4#sio1a;I@5qKX!Yy04lr_vX5XSSu_fl$5alREV{nbth0d;5?DJLDwUXvKtBj3HK66W0t%#041Y@?+k6q!+jXSDZer@s8k4~tBts7=XlA;L#M4qsL(iB6-+C_^e9stXq)as!e0&(F3PXFPy2Kq4##LZMK<dB)+HeU#`LNBZ*5=4cQ9Kf!=N!LyDu$WfC>9fu0z2t(2UEOgt&}(Ts2p&Fqz9Ghwv+3RIUSHPPA4!^eNGmwonW-@Ejtn|4f2MjpZYotAUfh@x&nJg?MSBu6H7TOW7-XPW3<I?^A5$Mfj$V{;TR;p9+4u-TKMp6a6tWlX(CAd@wWm{o8W4v&dZz)8;mCxHQK9XIzr)e^Xid&L?w%qHyx?Ebm`jx?X==zifoIUl$!^f(=Ta>(jG9{>CaKYGnB$usj#bYHlpp2I^PXZUD~TX70(p(w<?LLj(I1Lm`W3UBeP;F-*AkKgi3y?rnJx4Loy-*M>XhMMBEWr?Ugx}vqhJ!z29LOIsbJPko*aY0L!G2Y%ebcb7I2qh^U4~qd3@fTeCKzuYXwf_PWU_(zJn07$^9q^dNu0n@6hZm(F?#^TTFrkCziuu1}gc0b;_OpX`V8ms?~o0KiK(@&FQ6r(P{K(vHc^$#*<A--n@WwgCTv2FXN<EFv&9He)Squo~j^{VFXG$I7jBf8EZOP=zZ>NE>~wvP)gJHOs<^A^Je_RXhWd5vKo-`eN7pbhkcv#$cPhm8CW|OvCD`V#7_Wq@4u;BOAK0uQlzalw<`Z8*lN-B;#U13V8#F!HBMdfr$Y6+sJg5YVT>sum`>o$f#NMBzW>bk3o~ZhC%tOAlm#yPxLl^4*Kj$>z~aTZ4&rE4s@vfZrl+r`{e1pI9QUi>IG5r42G3)iWi$Mk%pd+gzlg)>dSi~Ct?tn2_oC1yJ;SA$%c@EJRu#2(@fjErf%m0uZ7V3;yF9hM?7X%HuZT{Bl~BRjupN}#c~JzI^X>C06yZIgN*#r*fjO<%@mq*=#zJ}lY6D6l<wUm+z-ixt4?A_f7}oOK@(IiPz{pHq>jIA39-6u$#lrswVO(cABJv|AbebWC6tjw7){U+;4rk@a8k*PHETrqT(BUpu+N+*lQ<S}J0Es_V!&?$3N6<;m7y!pTsb2T;2q>9P`1oA*U~F+?n&Pd`ln~bCjnwIfA5lreV2#;+AK3!vqXQmS?+mdp)5e%xxj8aTe7In<PD6_IO!uo0T-e<b8Rf%8Gx5KS>{Y4KPoI((7F_jd=k9CKuaq13^P*_*AqX7P9!&`_+3*eXs+$;9q1KjKY}*h+hZHq-n-0!MGJw}tenF*WK}k3@KrZwCG6pnM|bqhrXtv{+c182;Q}WGo8aV92O@Nf{cK1+F?=1Lca~_;LmYIVf7?@g`~cW!Vdk&fh2$;PI5Bhr8ovNxM{V(&f#-1sjJa$iN)|E%)YAc4fnXOt0Bwlc-09y*lU|EUKoHCmlG!=z%k!*h@kcWLL|6Fm5TO9o&mRJ_MWZFE-J3S;jQrjqKYdAZ>HpGyC;@8$XaR5m4c$Awe$368>qquKW*HxJ&pr6=oO=;A%N7-)nIe{HFAbS}n^77|vg$&Fa3<B!Uf;Jm+UZ1%+s;n1g@v<NEPV0!sJ7*A{LtTBTvn+~I*2^@KmzrQ3=jm1*0Pa8ilL~W4bb{31(FoN1<D0Unjk!oN)uq9)U<#GWqwrqTt<+lK$QBRAOM+{3DHGKE2;ZXsQIw5s9<b8%nyoA646@_?FJd_P9~LQBAO-=mfO>{lmR}NL3Bk3Vw7ov;cPGyqBMoFD7x-E+j_m%v2#(ARmvui!oZl7%E!bQIw+ee!fq5p#)pA9F&u2NG&-`pS7RHpbfa$6(ok*N%N8n7?R(k=BU7BJ*GG5!4!)QD@7DH$-kTeAZM{7B*jv<S(mChyz?m9svXF(FW&@yu!A05+Ix)j04izd(JDsUR$*guoU7vJOn=8zs(}aiuaj0mIX>)c=A2(P0U3>R<_jz=zttI6#eynJ$sK4iL%M@_V2)6eScHx9D0U@!@3|yeieKkMHMXW&4Ey;(0?d=u&fJjf&>e9dsdo8$E+M!dZ-cS1Sh!|7_1=ZmPV|xmX?i8D?G*bH(%WH^O&2SLR#7uZh%5LVb9~UDeL!|7ndSO#o7$JfJETJ_tHs08jv|0(uSgT=!TH6o}91e>zk!6<RiZk3<%HpxC49j}fSCyi8t-A?RfW>1Sf<gVlNIV`E42!1%Qy3P@wnx-gRY|87<&o(ST^`xs22fD<7-W}`OC&GmEZZ%M)VxI)E{`T^Z-Zuo=2z_2QnZ$8%q>3i1}bRJFWGv441UEbjjSQEGbfo+(6<$zD9P)-lM`eEt8Ck;&8E5|$qz5-G}v5YIn=Z3ad5^Eqyk0fnw_7I&q~~{s_L1ORNp_<Ih={T2oV2Lf^P(f0p^6BV-~0f<qO6Ds~J|~lOiWKHa0feTzd4kF@zmY;)U)Rw!VFja39Bitv}A$a|R;x@{Iknfm&~by+p2gMl8i@CSqJCr-j5;NW_Hz(Imt~37|bI0U)jJy?;M<#}d9-cxwGyGB1wWNZ?|6Y)gQ;h;*iiAIJB4AtJ{HU5x(@K{}U!?NNfeN>fyax_^i#;hKB*5k=}AMQKM+UI?yTbcZD6=5ew3VsXXvk>RJs>DFY;Ya)7jj<*fLxb&{Jy{yH}3`4c=Yw8_kfnb(DeXS&&%tJEDLT6Q-$XcBY<yq6Ck;f9SJ&6$K|J^HNGb<R;X&=-e2!mM)27_rAmyawA?jj5tnIt2k7gAbO4izTP7H<|yI3SJ<4U^}LUt^O88)T5RFc>WA*x2w(w2d##tM01OKs1^tqf9dsN3y3J@;Yo(fTTI+G(Xf$9x9(XGry*ZW;<rbN75jIl{j!<r3WCG*a+rEKu8n9LYfvk(PZYN9s<a0STr;9Vg7!wQnhWbQn@i6-Glz#x9^uOx$)bU9JcEX2)yWEj2~aK<9_#-%P;mv*!tyjYxmCY9{ag$**-?^=pg(DUq5b+Ww(=(yFG4BlAu3xl5~-sd)?meTXw&9@JR^YIh3$Hx7ZIx*&Mzo`8kfv&T&I#44*sco`W)eYfrY8-jJh|k$qjd(9*$&&nsp4N9pfnZ06O+qx-lJI?3(*qm&NcgoE-Qwr?*V<mIxt3C%r@4tk8su$fo3d}sF7SeqK0_@0jZcduKVaQtLt0f+1c<na^{A+eBH6ci7d3C)Bgq7@Qr!n9L4=0^u(7>RU#@IXl?1LPdeW<DO8hmJm=;r<8Qi;Y7Cwz*6c94@W^g$#EHR}M<2i!w6Q#f|ZOlvpN+cGjF=I3VQ_d5zgd6`IiMXk|e#mafL2==D+vUCwf-%2Zhyn#pVhyQrYB?)tH=YbX(vBdkO?={*BL0JBg492^r0r14-V5Q$}BqUw8TlL}xb7ERmx1-Aq$iVZ<KbvRmFOo|9sNp|9rQ(GyQ7t(fqL~Gm33<TwrDnD#n+qZtQfL^PCJy~e<ZKtJ=9`^#Z1^9v%)X+-RRU5*($T90~b4yiK8>8a?q9MkIouw4X#{h~_p8htv$M5wye7B~yRXP#)@byTvg*a%e%V<(XO`pn@u$k41L4Ei%8cZ0u_T6$*wed8$kb=0Jzk`1qzuYZte^iQ@4H6$?&T7yF=V3onJ)MP|Zi0#{ojRyH2`KWlYv(^>(XWf6@r4l&*a`RTWDcfP(w4oEqaUV8((PP^sxegGgEVA5v%!0iLsxDOsle7;AEkqVmfC7Y&2Q*~=E)CL71+UgsbwkO7mGn$iymjoW~))OwOH~`bH~J*jPyvq5C{Mwqhv(<qf-UzX<W+hy5P6~u@Ri7s5`8j5DEv_O3n0fc}0pw-PNxLpW3OiNhvUmSj&)lh5W0Sep;)dO3I^h_+PE$a<~iJOpljFWM6o~jH2%HPoCOi&mgL$gN+UWW+*t^rig1aT_x{iA*_(!Fu<KRG4>eKPH<HI1ClZ%vgOj7`4-qQcL1wbKmAQA*E7oajUA0)7cJlkQ@fDQFG{J|pWz^{*sl*sw&tJUo!W~g!q{I#aIPj_=S|o0Yav&^Y9$P(L3=UnbfN^*G^#_3VEULFk&>PxY%L}EDcPGRgFb){tg7&<G3O+PI{V3-?UtHjP?x%u%xq(V*SCiaA~-86f!sVAYH0q3Y-urq^iDxdE{jwKvfz7mV<Rk?2zwZq+2A!r>L0f}8pib1@g7K3O=Y_B#@zG$*h6h|VEOBY+<_mZ|3LFLh0g4F+QbV$6Gexas@#zvNvur^@rw|}OH(bN_!3IzN?sS1H@=7sDj{g;%(Ie{LSAqYlSmM1=0Zu56iIO+u~%#~-a%)Y$RJCRwJJ_L)^@Ual)710k^%3Tg$fU9TI8AK@7^u@V4NSLW-L3PN)Hdf${qzOQ>7Ph#UnRqeuI!aBe|-6JC$d-T5)~C{7}B2Dt#{L6?TxNilF9!Ntl`XkVKB<wh5kD-n$Z5A$pW9SZ;SWjW2BGN$3UHrfksxZp|RX>ZEFCR>KGnL&#RQF2DuYy`inu`YeQ|Qy<19uY=N(SpGCghGBFdf=n);)ge_KfNgQf(VMFdbm&>EQPhiKhpej<SRKsreE^szST_kAcyAS{mN>qEttqrf6UgTz7k|P{R1si8Lw3pua7)K%ZIaOKngBa{N?tm0A&F^!b+*JBKm1!~(wlji+Rlwz1`RxVpccJI(m{A_$}U1|@4rp+OIv^*GF8AI-COi<*x2V9B1MZ25|v;c&uy}7vFxeAw3U7dY=9b|c=5GdS(yPKAC(#IJ6d62NeRGK(t*P0YY3w9?hw38o5k>G%OW|ml8w*B1(aD9rV*s&MT0hLSu9#JFyQVPDagHJFKe8V!iCO(Vq>(h<Hm&b_%%Fp5~#6sFimQnp!gitB8B0fg&QtVQ<Fd##hO7n1bu=v>2e@&gOt<Ea}dCYSDH2gqLYc!ZiYhHFxH7NuZ!QmmT|+FI3e$ag^9s8h_ZHMB$w8wHvF(f_sogZ_77?I07Vg+B2Z@0ZM(iy1jpu#g&Oj21vBXnMfCf)ARnFx{J9;h6d_QYD%Y&gB_nfq%KPOtIeiSP_nTCNtNo-PvLC-*rJuze;~e9i)-{?;@F{Z0Y|}}TmV{R5L8CXOd6ZwH7TU@ne%nx!P<+R?E?`RtwVlY|Z-@Z?6f}&Jy^>38x5+Qw@agAK_9f3$nA~PF<IVaFM(4pyAklK^r7)2BUlc$W{Xk4>J8w<#YATuMF@5OMsaKW|Y5V^cJZ_!36z==SGM>xXo7)wSWbQx#%m>22XRo%nDTaXRF+fq5+y|SKm|3V=7^2GPtyEy(LBuBey<nULn$3=<MRU2TvzUyg+t#e?tm^VJ|8oO;t`bt&hbWsyl*U20WWEr8mY6;VP;`cGz%3JhMnMr{){1eRI9(QZC|P-f1z4{W`uPdSKT0rtyUmT&RT~Ydou;;8O{wRLi$mb|HwOY)*lp=xD<wL#vl(k@LUS3lCAHFJJgO8C$G5bX399Z)sXnOv1l>jf2@&Z)7505+2($IVJkf{{uiPYr*>`{WS*5hHjc72roB#f)JKUesrRV(qkooxf27h}*F?(g~lXWdk>Gd-1r$x^-vo?7HN0gu>`*(}&Q*xG02I@9dXSs}c+{_kB)^dX|>+1Vj2rqRYvo;2Omh6!cG0$*Q0#r8*xaFCdP~!(xj%8*Ff5~UI(J!?TZl%SE`Z;b7=WFoa;J*2ckY3gRI@3@83qX;9Inr!H>-^9sIVRp#8$jI_U_$;F%nc%ppp8DGQeIDEj=d@7sUB*D#qrgOiUt6LZ7ScEIj>@(b0Kz23Muzp5Y*2{2~aR=dM9N#J8X;XFSfh}lUm?lJ@O}&c&LyFMQtbG>25Qq7+03pJOao3&AwxIRf-=A2~EAPaL9uQK_ilid`zU$Uarzm6fFpBbZE=n+o}`)kCr5G<QrfvK!u7hwf-t)oJ|#rW*HY*+Wb^{86PI-GI5KxfEQaB%AYeaAOv&@2ZR8RVRBRh?1&{ksh-F2`ohVq=b{GrpGyDIC&uPbl-Nkaz#2ug`Y>EX2bzt9c=%C~Hs_DqT<<fuJXP|+ZCRG{79lS`o$6iKA@MJw1$jtOidW0Y8C!mX)UYQ$w8`mo0u5Uq8zE1D_f+};9GcW<lYhxd$GL@TQR_mPIc?}-#7kjpt(#LiBa~@fTrBq@ScSqXmOU2Xo=>4%ZV2>NBdo>=TAbUU2SBW;uq18!L!2iti*>d$f#ei<PFpbTRE+Mx8es~RXN6gAn*T25XpA1!4nCxke*2ik!#SKARh`iuMKntlZe^sG_}tV??3X@%s-olOPP3j=9N#0G^T*DMgw46$P3eykY*-q3Yp28lg?_TWnsP$+7}!D(ioa0Msj6Uv=P%7k1450hJ`4;++Z)U(qnIz;{+_+_FIa%y;)SY~Vm&)!$N%LQvHmbdtVlX^wOsuU*2-MHNr<TLtjd7r2}1;O@}7;&u=XR<Q+goC1C`$IJVx|)R*?igvFbMom-+w+;R+yeyN4gG)RJX$(k`%Uti+v6#mmQ&I7x~uj18()_b{sVktAHwz5#a(p<qsXJ?~!*bBSH&l=m)46k9btlkC-D+h!x%;LZ9+u@fdOdasTkDga;_bjm(^yfw{)Pib?i7TgOipw@-Sc6&bni+erRqtA%{{maU{4o)c&LuBr8?8-XjqZ!9TIj)S2rlC)ljsvZbLE@T3O1-O*O|M+}m>?q5{1<{W`Zvp2i3owoqb*#wjBL~O1p5+5+wtQ;+TA1y43IB4rW3nHIoG*?!XTgPLByWS?eT5+$42Iq8^_-%Xa7e0j8W@I>=fEpf#lc;tIstfzD~!;DbaD(X7tkFXPL3iHX^L^RZe0hpuRJUV>MR#DX1w6N9a+Cf3_aO9<de)>0EVd5XP(obOTKIJu=^Tp1VPGO5Tmr%2#)S(DQ*ak!veRhH=4^E-oNM52u+}gCuw=RMm&dujq&rwh<CxAV9riS*B-p=}3i&M`91xyepvGZ%i}b&`+Bv0V&)RqKdgcA3~pxL-`J>BEOTmQ~LFvDijZ@T;4!jz)_y~pt=wGprZ5sU)GbH9mv|ZXDjWke4X|P3Dl<`ODZu|8!Fdrts>z|dBbe?@p3UA5XoADm$cnMJq}_FEp(+pcN3+MR*K8606+bSiuGA&IRW(+1y?LVCnjx6l?U3YF3G)-b|V>LlEoQ$eXzua*OrD5lCS|9xa|db4d*uNA{w_%Gi@cIK+iLX*Ce1~=_Q7#rVYAivhJk9*g<fv88_wfbb~>-k4&nM!H{4DW7mMij_QQSsF{qv`BH;x;D;@3lVVtQR5b<AT+$PwA9F@Zg6pY#Do{8W6P2BdJ0=3~`3J7T_!>s$74(;y{Tf#?RZ?<hkRkKP-p73TKT3Pbs8y^jSvZ%QK8vHR;((tHpsBPA9D*s$SxVrevxY{`;{gXr=`w6SFtf!}!ga_-AtuoTz>f&%XV-i09~}a*tC4yUYvekEiHuf#a>n5KYQx8aVaMsk)42*Znxv28LkDp%{^V{ug`C5-juE>bmDc}7sREq<MG{PK)IDlxp$472UJT^5SNlzk#6$}Mgxrv0?)f{f`KG<##cJjP2cI3N(IC#X&7Nz`jCz;LtOCo?iAO=-CSfZB(UU|>a!a3>J@%~i=z9{TmKCcK&Kp8sU~Yub8*mTNbKqrqH#&yP3p}3cfN>QtUPW3^Ems;{D<8UCXTV65&QXlsoKivETonIK#J9|202N4A#2u{)#RjBvszw-b21=DrFhQvpsw}+a1o$iaXm#kAnNU1{b-ek?Q<e)#ctDm+55rs(g5GK;Ao_h#x->ch@)6hlOJL}(h1w~H0<jl^i5z+Z+6n^sN_nCIM_4btvyLz4SNt$DB@Fi+05FKX28#~fS_c5fnXhW4m?>t({<|{@sTt$zf}H*?TC*%BYR&;<Y$O5Vs(0Z+o**pKM*|vE0@iX;ENJ#gMlOzF8!E~ym6JS4EUN5RNL1#5A~L-m3tikx=J3dbIt-xpVSDac-`ata#u)aZr-@A5uqa5Q@6EW(*UVRP(Y7+C`)MH_Pvh2s3Knfg|Mwdsj^HLjHWtKkeFaol<`Jn#7u;y@7Bxb#jT{;p&@jn1=hcb?<7lbGwrB;&IJ-&{t67|cdO9@xd}^96$a^ypIwAo@dwZRGJ9~0YcH&e*D5wVAOPg&h-ndev9a!ca2)g@z%wo`nk~{SI@$bM%5MY*#?Nb<UafYmv@ypwM1NB+^ZElX=Dl@1Dk0||i{A~Uq9eox|Ab769ZpDUym|!`Bh>|WP*v!lvSlI0`Jj80&mREl8kr$l7tSt@AM7_t$8q#;H!uxa|s|+e(=hNHZNVrFD_c$$9OIB~0D`|~*(-#7@kI)Q{a1qQqHbu5yb&>$s({MI#)lGqw*@m^)%y=sc^}~i_XNlu(vPdL}7ixKmWdG2d^FR3Ek{(;qn|bp+7qISK%bAYv&XkjmXjmo+x=YDKN{_~u#9ce(^IHzus=(LpQkgo+$`M?wu540SLrdsQ_CbUUVPK_9VzMMM!k)bTptHFjE#*xiOKbDoh&8B@p%ev)@;O1F=Av3rh^nY7=34pwpg*!3N$bBI=1`vca4dGyjr9%QY3OmTI=Z-3yUtex(LXN7J}rcboWo5+wW{s@f+eA+knMa`Sk^PLY3h|5)*$G`mdJXQAP#G`$SN{BHr2?EpKSEviX!y{1<UY_>|8@6pY>*~r3pGG_k(<8yoi&-1h(h_3PxQ103e|#0@&bAZD1EQwS|EzRCKh?l#ofOXrwkV%;~AnO)d+}2Ckf_gXDou-)(qb4SGTMG2!vs_hGw-AtT9)C-I0tfBT118h8!<l$M%{e)n#$)f0ug28Z0gVIy0oxu1BZ7pUM#FZYIF{QI?<p?d8Q>vtPHLYd-)rWZqUD!EH_V91{?A(1S)0>Snu$<F>+3%*g*@h1{3Mfo7dC<Vr^qo;AAK2Q%0?*qb*_JcW=QfAq&^5!q7TNY)7_M9aJWm1qNJcF{LQ-f^i^B5uT)Mr>`1VASKc0~}Tg#L~t9Os2XYuE8di_<3@>OPE*eyIXgNl2DxwUxe`CW_LXgAU&KO_<AQPxpvL+})fIejA9aVPG;ySSq4)r1m5+=gB_lmBEuYGDznQlCZ`=qKcoi<ILp`B%G?q`Md%xJnQD7%!6DG3#Vf;s1Fb(K6*!P<$)8cl;Hmp2IN7{wW9P*Ze>9!KXh(dxBRUEgJ@WJ7OX%8(|V;hIj_M8kvjq}Gu$eI#*Qm94?4QeR>mcYmUCNQL_6WPRiOwnyqnfZwXVWV|IWF#yQnCBrj=$6l1xIR>wSP{0Rstu+bOG6X~ViRUWKf6JZDkY6e1gf?C>R6JN9Jh_;?g?GR>Gs%RF+$J_EEn*7X$=U{L2X5h0>XJmAD)s_LWbc2$Fn;tZNaYtvbzIiI@p&vx7VM{A3*l<s+VML(rzi7?)}TU9hZz>H-(KLY7%$DEqKb3cDd;+Veh9U#jSN@Z!r3YZSI^H#|jJIh{<>fwe7hbl-)&?sP9#c(Q{_DdubaCg=Vm^^gHSY<BgG$~J$C_YiQN~;JVhq~)?GJs6Upz6RW+ik20mckrR?F0DDJjT5rN`<pjd+OqbK&HsU!_329-8PDSFn2JgPnuck^1T*XvV&RDT}ohR4yN&Tc!vIRmR)RM)65Ph^KBryJN8sir7^C&n>gR2&(6DFnhMF0onjfRHLE-Xx)v$qQh*aZ^Z{f!CamiB9ct(PrqVN78dD_`9|6tsoIEL35e<5a0|1?m6e-s;{+^S3;D@r5Doe84_!nsH+90e|{F`eMY?AI37<PxAnZF!}d>5Kvn;NJ|Q;%v;)@?S%RT}D5O97H|N<s#}!g=ga!Vg(d=@ZWKa6ErLRymK3tU(%C0ZJSjpdA(9wE??{M$B8Hfk2c;8yKXg0K>$XZ!K5bPs>IhwuubhgKsi>@#B;hU{P2=Tc5tXdIZb@pfD(<Un}?Ra6~xwFF=ZtSuFm5*gS&%pQFskKI=BQnlOnGXQYA5jvDVTsP={T_YJiM`OjyIOEp-kpdHnHL@z_tphgc1!1PTTDd|T0XmJ1hhLZ9h!6&V2BtTO>Dh)0i1_@!vua~a}FIq%W&9}Pqq2qNlh(^XQe`<n=b5+U&si`Cw$ZXv)Awxh5@IuiUYQ?PVKTcc*>j;duJdHC@ftgX|n2MWh<(Xi~^|EHy-o%Sd3^8{}?<$uNyx9k7D8<e~-Cb2~p;GQ4lDV7JWNj{HLUIb-Ae|!)?x=Tt-`uUFUn<}*k0=9QTEI*c!{A^+>O;Hox23+V5~#!?;8I*sSd=Ub*QfifEV!KmM-5I0$eBszL^s&K^ZKqnN<f&GHg^qouid=@Y1o@jwH{&L>O5Tn=oo)u2!uskbQA&sCo<>w`ta3nN=QPO6+p`{CISv?j(0asAWHQs5Jod%9%t&>QvziAZPKb0TPtHY%hvj0P}eM_J~=&VL_;8A1~|J;j|0Mr5{p*_{e+=x(ALC__gGXxcYv{TQ3u5q6I}YaWp4Af&?#ucnA9#$5l)Xfa|>AG9tJ|b1><!fgBqEDvIq>x3c~wr&?idWYN(Q&hYP3n0t@@|B$WhK?Vg@Fw2pvg^5pV5(o?NnPiK}y{V>$N5Wq8Cy3Y;-(LYD<JU-A;bJ6V%qEGCupHc!W)fIu}@iJ3ciRBmGu{zWi6zni=S;!qzxF6+*^q@}I5rLIVaxZK1bfhX6OUptU57&^4Zu1$ZFty}9)=Z?*RANnsmDu2F=z5MCT)cvc1QA-+bdFa5V~#fhLiFl!u)uDHj=2r$0EK6kBqCyWwWJ3UprX3GA77T^z32AD;=^*)1(yZSwD3*w$G3yB$2kxxQfuJD@0!Z4eu2fx?XbmOQetR8>p0@oBr4gt3XgP1Y0nnF2LpT3QqmZzA#ah}BUI2~kn>%CM2!x6-qP%r2ZLN__0J>Wn+e07NxvVT+&$p*=ZuGHDo<m;&@Ph3DC(~~tKMK392QY}?DL;*S}}1>sfYV?nlt-1#3SznlOiQOfd*CIg8*OrFBHektgf<X0}=az5k-$lO0qaq7vV6{QerB}v$(4rRn5fl{x4VetxAZPCTIdS97_<B=wvl>L=G47m8oh#vrn#G7`bXw_4uaL5P*`KtHR3qBF1Z)eF%dCH_A%IMa8~||M)4sEs{b?%!+NYB8L*&P(CZ_w`T%UHX5W;FBLYNEfT!(P^7UhLaj|A`wE=guwkp=an6zls`V0nRq^weE=$D2WidIh;2DW+S7l}3qR>DAR1GvqYWWK;%Diw&-bZKe9Ni2tK4(=H;TYn6`Apmlnt`}P;ZA<76OVqw>2MbD7ZaVUTdb}%>tr+f>8>5AKCQ!#u}mQ1LWVTZ;8K6WnZwZ!Fb2cOz1Yb~4GykpUj`@O!~`ULR7k9IL`Y$M%y6myn5sGA9$6+oNb*+2DgRaRbc}1r_71n@cewQjy<W0NPusCz`n17j@B$lJ8rTU;G(Ko`XWRq>on&Xx<>--ERbw_ys27&MKlK|nPmX36j|}A6`^ogTdw-7=G$}i09(4Haq5sH+r^^4pKbk-9vfQShMIP{yR1pKgjSSsvK;bTt#$o>M=8N&K2@FCL%C|}Co7?rvC(Lv)NCNyICi;XwDk1D|iSg4o6B#Zm*0KN*90C|8YAEMr#-W!Z-^|ZbeenwdYJ9$NmE3O8!#kA=9tB#w*5|=F=a1#)Y}$tml~_yIAe$&+drNKqm@tw(?9H(w^2&<FS6wr@U?D+R5R5Dt=?dL`ss-wi7KmS2PBO{cyGaRDxIy6s_+r16-pUdzZ--v9AC~iO@Xgk*js4$oZl@`UupvvE^q=Y=G900%qRD&SiJpJ=Dx^9P3&oxoZYx^PMW$HCj`;b+1m%V+kmmEs<AkZ`p*V13j&n5H>J2X4C=h@1sztvPRnc|w$9F?e{8F~e$zoMh1WD`egw%S@z~k#&y7B?az9t9D;WfV$W@<>k?g@HrU=asJ$fEj8+=`GQqqopQ?aRSHkfs~Mk%>~|hf;K`hv+pV2Ns<(1&+#tPwc*d<&G6^-}2(@qMu2<mmSi#7^j9}&jYEkrgHaaL@&Gjn4}`;vtWRH?PKL%0S`NDlvAfK9QZ_}P#P#d^LhhgxU9C!*(gMIJJ%!L>-ns$ySdnyQ4^WwB#A5rw!-MmWPU0~=p+%k`wye*;XO0>Rfr?J+}y#x3HHIcp<o=McYN`t-UBPRLJu*dJ(E$4!T|@GdLoZ|6b+ZRJT-Xu+&#FfnDlZtmv>!!T28q8i@7+)5sU<6?mn;*9fnk(H_^H-hW{q43}w{!L?TKIHTWPYj;@lo@+{oTfH!lxN<zmez)Rp(h<2vN1iZWnc_QDbIqv*mToQ#5Ih)e5ewf@N!fjKV((PYxRm^ThLQ%;<MqC*nLnJ47Y5O&Ybv+7e-Uxe<5zf<Ru$*kos$+5UR?*N5YN{$4UR{wZ=j95Cy(sh#{q@34V(7a8Rdd%8j-I{H_Y<--{(Y*-!->xvdE?#UB>v)15gd+}?dR1WJquOGDW=4Ut$+|lH!AQ8=tRaiML*f@DNfR(tOX`z62~82<0P$p$&O>>%QuE~$23tbsbu~{z6i5ix|2({vT$->+*6AN*9Ha%xv85$oFq<M|28E}a}7f*MR2O2NX^Aiz~m$2d7os9#pC*qd&UV%=x!0M?N}V{&;U+RlCyGANG8O7F_KWEjV``-d%<K<xX+2tT~t#xa74%sb#vJQErjZ{@+~u6`;4hkK=~(_-$p12)J{x&fEhym1w$K2x~uv_&VW2B({2{H!Fb5_px$A<GmJvyh|w~A$l(YLeqrxH>FDUUpxk?SjPZrkk&`qAgtP9$t=v}y(OtVZSN2m3*P}DGffvSsCom0TKdsr3OUscl?v^8lD;QJk;_jXjG<;UDGtGFK5@^Osgqk{!MnfOS+ewy7FDk>5-X$dzUTGdwO1q$^H#aF=1qmtlw7p{!K7{l{>FGj$V+K6V6WIA(1h$CQq`u8&0UGrLWiNh`O{fs9Ruev(mbTx74M+v^W5JH1^}5vI&I!AMw(f`2Lv|BcViC<vm$^J=(5mx~y(uxLq1HU;7k%C|-{)kOqui}<@&SzWy(mOks01Jlb(0t;|F>RgqP@;47F_!S=>F_yk66_MQ|umHHM<932wAPR!0_MD9NCi1;w#?)w1ZS<k___9+_2Z|VAc_CRoYG}C;IpW`C~dcg301Q7YRQ^Rfv{-OZy7rv3YdO?4T!^l$+VnEC0iimwQ|>_tzY~tAJ%9Of@{sEv(rb;;oEppvP}{|CVV+)BP|2h|&NX<<D%Yg1j+uJX`bDo>Gs_9idS~x1dE3OCV?FubSm|+txBOo^e;H#U6{D6gDZz<RvrlCOpu3g5dgKc$mFsFd!p<GvF-<;5CZeqS$IA-aY{D>joJ;aVH!m#KQN#6JZ;wW|bXD#vKP`ZZ_pon9Oykf8<Et@+dY6i@yIFd~sO0ZG448(H7rEWcLl6aag#yT42bA{8GG2sozi9o|Z>BGaDL%M28=(`(RArNWplH=!Jc)Hc`@ppwjN<w0ReS$giYSF&}!?vDYa#i|HRv;9p54Rl@fz{s;b>(x6xwLv+`bNF4)s?{{j?R*L00>R&jmtYXNWs1rsH5`4+x4f3?RIuOW+UnX~CIhbtG(}7g~j!-RFqqk<I`(U!&LuICE^JM3P(xkOO=Bv8{TwoK_uvhx7u4rm#=bMnAE(2Vsye%WztW5^>x>po?D<C8&nY<qV+1(Tw5^{e4dxi4B6xIWj@1bC?aXhlIsX&+mF*MR2hI>yF7nsnm22FRCQQx$sO)5@qQM_}58J3tQAkGNuH>|}`G&NA$hm>3XUD{=%jUcF0jxTKB_<K>pSrmtH%i=I-f6qcLowcT;godTzZu1%ew)+)0j3ALziUrh136Ser3FY8Q7-#+WG>=&#Z&F7#c-sK(+OH2nOxH#wpE2R8Bg7XP{%Lh@XZD(EZCSTJjZ~YsccBE;YbZNw_4y~8&&cg%Z`BN@p(Ok@Ovd8Yme5t5Af#!P4+WDs{Ly%mu=!9%`u`%2A^HT{bEB$fGX3H&xG5l~R8dI4v{FoX(Of4zPS|@BY|^IP!TA0bC9fcElRz>l5KmKvT2wTKbkTq)jArl{q&#xP<PE!Fp*I%R?Z4AMZ|+dvpvO7T`gM#0q4YhqP{e2`^w^7KcJwX03)1QIG}$nl2>%)BlKPrE0o%HLRj)tkVLg35e?p_-^oy4zv1S4GCi<WSV5v<C?r0ucWwJAz+6O_Qo|y}pLypWFDRUoA9_&6(R~`K*c~nX>P2Ryuixopdp$sTzWsZ4U{81^>uY`P6GCz|cog@`NB*w9}W7t{ojXlkTT6tSDkxV9`?RP7&Qa*;2J4vnw9(3Kc5P^`y*dGL<q^={u+D{a7SIJL~xB8zmharhL#u8WFA7ap>P?kSnnZtPx9E!wYKn!^xR!iR{eE=CX83H5%H5n%u&E+q6BxGl+ctjbbOqeGdAW?>;3DT8wD}0>wf5%oUjS*)!$8;#K>#eSVo~>SW1_(f1l)-z8&YWVrAC+ZtG3^fznh+K6z!wuGdMG7phHwf#`$y5-0hk(Wv%&N;N9_rbD%n5V8UP4qO|<atL93P{E=V!n<X@q=$5omUs1GuPVtw05WtqZyn|ce%>9Hb25T>qnoOakOopF<#;B+k+Ffs&cI)*lvvwf1MIoLR%R5{Sh{W!%kN_>{UrSDPL+M$)`Hm{(-oH=5gjN#!{k_Vltw5Kv{FovB|h4hE6a8a!WMpxRZdwu98J)5^7W^%TRfIhAbJZUr3hqC?2se_qVna4Td&rH;Su5n1cf)=*zwp2n>xa-`>N&om8LB(52gO)E~k(Hh|(&fghR@1kAyq>LO34BU^N6QgNx%u^XuBj`*a(2*|;r@9B7}NOSVuKXAU`#}y+IPsF_VyoE%};W94Z@r-eY3R$E2u-Cg!uK})SGKFT^{&6Gy$4a5EP4CTHIHb)HFG6N!^R8Hw{@3c<kfRv&jF2LiYQ`V_;Nezy&sy8$Mb_8#1CjtPWi7`bSZkOQ7`(O7akEYGeyQd{NlvuYrp6ITtF&o`p?L#K2;T6sb2Z;}cc*FB(b&9x~V2r7YSQ${db@++X-pQe?_1H*Z-jeOSC=;kR3aWa0{J2lhF%B)eG!E%HwyZ;U$0X&4}txN}y`r9!(jk)gh!Dv=9Pt))UmhN#hENBb^><X5*Og{6WCgIP{<WNg`ga$YYyHDpndnNHP`Zye+rFftg};Y2XKE|Cm3$--7sMR&FUy(oZR2a&an+P=K&vd@Ou0nKGMx^36Hy0Z<IJzC<LGBK`?4$o7qdeEn^Q>)Y2kqhv(to%mEza*G_yvlkyVbm{Qc!BIF$^HoGpUoqxQy&_td()5TIh>&l1cC>f@(>O$MSu5WI^KWVez^jcRe8)e!r#M?X!B{=nPen988O(vOH6s(G81)y3p7X;jI8DtAwkNE=z^4eO@p|}iw`P+JF}Oto=6GKZnjLz8W^#=eo6v6gy@=@(%m|1CYIOR)R^`dwYS7-32d}1#&al=TY<9Z3Q<k^jqm$Wh_+K-5<1Oz%0%XU*#%qmS3`6Onnu1wgD?frO_4I`g9`2q*}<XrWra|v2KGhnZu3+`ii5A=&3<UZ;k$D8>41fB-mF<NN=f8u!E%g%!uvElbmdGkhCAqKen;Zat5$&z7>8BifCjg$v-=9`Sbmt);dBayoGVOk3%ub<3U2Lbs`<52hBTB2Kj~xaKHXSzJ(Apc1+Rovxy*|_)yJD_<On}ly=(Gd*`Fx+&Wss;jMz!@JIX9U>bjmpFHA%@G(od&F(W5x&NsQT(`1asX=)WFHMD?6yd*1q+C9Bw7^|H+J$RF4(2sz^+5}5v!Ji%>*q|aDBn$~8t1Lly#5rqPZ9bqx{V}}~*#=VfHOAbpaLUP!#8Pe^5_wXlIgS9Ur~zS^jjVJgh8bq@5Ly(jb`>0b&~VZBgdY3ind2|W23F1S+vbuQkp1g~x?lAe8h!R3I8bc;@Ja3l*8yiXM@jt5bZ2SJARk12E8^jN%@bK)9qh~a8`LEn$m@9om&%?UJ>~=43qE=?7Pm;)+f|ZxgcirW(Xbl?V)j0f2!7<;%wRgEphj?mg`pBK9~PKYJ5<!XeJ-HiR8Sv~(g=jNY|>dV{SJ|gVZIs>({rE+Mjvh?Y!Vx~zSg-r11?@Ab;uQ7+I@8jm$-{sM%kal>;5ciLPdz*v9Y00D`a2WxbOmww9!|<++;aRgv2*z>kHzWtLpZno9%wz2{*)zOMpoMK;>zLNzd(DhrTXc**dg193nEE_0iFM!@X6`A*XKlI`SpHF3PwRO!r6_nQ3Mrz|%iTl9>y;6oaQxaw4Mxcz$M;g($px4EIy7DmkrV%uhZKs4X0}Pssd$3^7C`FHlb8YQPbd^~t6hai6NRJ%jaMVQ-CWnqv6Rga<5KJ%}Q&-)_z#h$8K(lJR<}r+JWekEv(hZZCNi^1F1CgXV?3<o9Vws!NW1#C1#fSDKt<(&GW0iRW$$PJ|Z}xnu~^kQ;)xVCNvH&E{`pkom+y4I+{1^VO^fXwVBO33N6>wg`0nLM{n9h9S)~vzrgS1n&blyD)sW4XY)>J^cwK)_j6E*&onx^@j|-LZP5=KlZ>*WUg@oE>dkD=bq?vB*Em!3d9$^IpKodapfZboRlGGg+l}!6aLP~HH5%P0Z@VB{29o>7KfOvQ2W9eutC75NGn!ZL+mUvulCz~rX44Tf4){Ro}>)6c~aTWT6k7J>FVpvWz8{J)N%cJiI;MAQ1mLKMf4zSXo=iv_>^L?shsc$L02r~TQ@VYZW9-4OX@$wM!QqD#mlri{)r#uoSrs?pzl#ivkq0T7M?go=tT(Y$ypT+&uw7j?I-eE!a2mvRI6QSm}2WLVFitO_r_cArb+C61}f0rTT3tKw|IrzhN7=e#E_E>w5@f>oS0|E4qH7{8pv`XaFWKWjb>{}EET>XT(knxyG`^u3Q3r47V7{Kk*T%Kc-{zM+mQ6bLF|OadQe*fzQSUT@1+{B5QX5nb6kfSSuLE6Q3BpB6(|Y7VAVn^3R~`F6v04uNZbzdCg=+a5MbQ`t27bBbU${YG0yg|MRhTrj}M8F%y)GOV3A@;+d>(#(;Zo+LcA5W7I`Sfe?b0kJ}Lg?YSo_Xo6y{|CPkQ&*|7iZF>4hiWT0)~Y*3F9#-r~Oj{&%++ab!t>WtApI9CK`-gUmtEyrE${_sHZpc`tpjV)ztw5sa46#a3z2>Z2pI7MIqxB${qbpB6K!9i1zU)seHr?Jw1hIQD5tPBj^tmG?Cm;q#`WX=IHUdnUs4XKYs_XLT}Mwz4i)k$r?5h?^x*|Yh5T&(0w_^ZbvYZ(;*7ei=dgCz}&@&QLvVC-mx6mUfsKY`OqQ9Yv05W}F<_ul$|e5Su;N5|<Q)p@*mA=!5_aYRCSL~^oU*utrld~<?3wd|ND6VcRwcG<W<`pvR>Ia@d)Iu~VJ2VXBN4P?4`SE7h*Aqp*Td0bgOajaPEJ%(jCUxL+_VX1<>IY6B0<};75SgN}1cvO(=<6#p-B2Gl-tbf|({4dpspq2=xJRr-A0dOk8ZxWo9uc~@QnisOv=R!%+<HcSGSv}O_$=YF&w|nOiNq1-wqExfqrYtw@j3u%dD|%hVDO`ti-~L5!W31;OidCojskiO+0EJpQGpmv1)fSA94^n51<!;qqGyam)-Iq#$6)Vf1*LggO&-wRQVHLTx=~l1QNb%=OlwZ@#TX#s1CLLlpuwjW_PA)Y68Abg|z88zxMm?T;^V;;xStpq%Xu~4<OzzP{rhe9rN-D=CQjY-zDe!_Bx<g%HAK^?-#hyl-b)CtfbfW$`nSF2ics=C#0kSJG`g*Y9yl<090fCPg4(Vw^W<di9PH4D53@a+W;?zlCC7E@hdEK!=oNPPEUAlT#>mM)IRma<K^awzKv>HAaUvbkM(55Q0k9;}@*#!1Xvs;&-ANopNMWL#X#n8Bkm<$)O$&v-?E%sGa|Ar~)(NL6NqRYcJ@!Fb92dr1@yn#v!L!*O*GLbb16}edEy$N(t4Gy86+uezomo#FFv3%SHJKOEsy2}Uo`YL5$Un01ZrlhEs2_HogC{IMh80|k6i=+fLW#5>U>Hoiq2Ba^ba^b+5D(6F}mP2wl4nGpK5SfbKRqxa*OL(t=ae(0WM8%1ar;c&%ijV!VbKaHBt<!(n_b}~kuE8(AyxI@B>%*faz4IC_N01(uN%U`!^Vom<p~UuIiq973**Ma;OYZ>x#4mr{1v}jr`l>`KO+5KhkM_E7Z&vMzb*o?2ECYeM>tzHy3pRa}xLprhcQzx+s1^cfnVh}&4$5>QVFZP`mQ*bxOy?YZ1S^gLpdK8;sTKpwqVJiV%UKAwzSu0Kh)5~3v(@gmk~G7FugvbmrtV#4w}5Dqu{>zx(uR~P1B!Uqjs_>gIhK3dYAR{tR0BLHGr!EGV;u4Gzzv*iJ4!5L><XkPyZHD#f+PgrI>gRe!1$iamW2B2p$Nxe4#kJBq=J$T840fMqHN(nv>0xG(gpwO$j0^)X$*VAm)dX2BiFf6wAB%!E9c9q>=}XHNRw)p3X}`ukYa#<8cbGx)>Vu_+F7;qiM2j7tFd>$5UL<hE?+G1EQ=mQS}dVpOKw<hX<I(&>?9&7Bu4*AtmY(USNl%+AK-;FyX(Pyf;tq*(#Sra;bqbg?OS88bW(%4)s>BEFFz_v!t;=T{YW)4!9RG?AZb?v!Q=EAyp!Eu?r~XY<G@G+4~6dnw*Q}$hlRI7lqI53fQ1P$wcW<3Ekz-&jp1CUKI6%T3c3YN?hmMjX))t{NFBiEHh!4sR*-kAvf58nbMp1KlR+X1g%nO$OSEH<1bMsYPGEt^;danSyNPVT=Q!A4+_6+LZaoliQlc8fP`$W9>`;rdjWG2*2TDcSK|Yey)S~XqTB9QsnCYrN(E(c*+eZJ_M+qY!s~5rvQy8sE+tFO^toqWgFCbZ(o45(F%oZ2~uhSq#bZ%-JQUdDwowwYn%jlz%pG5I6j)U<Q#RNGSc^>b^31|Hz;0{Q9d*(qiUUgs-v_n+Q6I+F@*3Yht?=N8TrBE5J>fWg~Sr!z~lrEiaF2$~%{en<s`)@VL?3#!I>;&^C38Slm7p7uUwSW~%sg7%90l~1SJr<}CCr$*$L)_?z*QIq6Y#=FHronjOZ%Nha5At#WpN3Hyy#pj{>zL@YcyF+^v6ZrkOIWi3fjbc8sEKUz<0y&#QH76&`>_h^rIx9-d7begD?R>6M~Bb{Hl!Qef|(hq$XU$PKjCe?Ntj!8qEw(qmeQfds3D<Q!+DCcT%8lr712|N-)KRDphd)z17NaHko10b{PH|O8xLyMB&#IBL{1he><D9@#Z@kCjDJ$)teTVU_B%?QFYSX^-&95o=*C7;C^;-l%?*^6m|@7484#LA$4s#Bwxqg33A4s6tNxEkh=w5a!=r#_H@(WB8|iquv^&=gm9a@N)aqs!!HL)ee|8dpTsfZ2ES*bYU=q`1>Y&ashI^|@a00MfY`CG+x6C-Ko5UsK!iG3{B}gVy=KO2O55^x|mWA<frfuC#lwy!k*@U`uBOOy2^=4Q-eqXS?cpmx2g<{1nK~8dN$ij5S$Pc!-wiYL<n`lMeV`~p!$^Df^vC8w|fG_F)wEmFjC4JV)D|rCvyElw27E1T4i;UC%xtkv8@Um3dcR?P<HiY9)z8(%X<WUMta78F>w%LH3ML@~uK8s&oN`iYD6LMDWm`hk9nmym@1h3KxUaFe8NL-BD^GH@eT9F2&6+_1BC>)pqIDmi}E?85>-r6zqguDv9J5@agzQFS52=u3|n;MAnDLAW3`rd&jKG-a5Ng>6@apBL^mi>WZR%~N$izN%@i40HRSA%<c7H@Id*(hWaeiDUoz>)bLF8#cHXswdlB%$T<5>e9cis22g&6WYdO`C??5hQ(SG3Rd#luqK3C%}v3N7)uY7U<e{#~;*&wKhA*;*jznljB!?e~uWf&*Gv8KV_yr_|@kXc5mWj5X6vrLN3TT2zQl_7pVMzvJ!~|T=Ytz4t#|rFHHDt2Yi!uR~jA?_&CBtYi=e~5Zdk2M-Aj#on61c=sLH0Oje$AxG8i#j;p6`ei|4rr*y)v4g3zkWEW%U>+wX-SKL6xdO`)Vp{&u9XiXG;ON7oi3xUF8#&KZxEx(bwRt~F^0WBgmCxa{q2haDea1&|3i4V;~{WON~1?Sd`$g~=fTr{as?^Ru}6;)StZx=(4PgiV(#O%&JZ)TS~HTVQ9`z{@o#~Qi+8<Ljf!0Ix=oauT=<FLG&`vlnE&#{+qAENtqHe1K0reUU1B}pqplMYHZQ#|GJyYS3uBg)_;;0p|);j%o^eI<Y^eYA^k6a9wL@85k?iV?<-FDi#%^1pomMDoG@CL<m2=Jb&65|*Re@V!hKYdQtL3U{h~bn===OT1tAznG_}qHT=RK!fiFuSrpM@r_AB&24{1RV;5^>_dz|=!(km_N)Koh7mu-*+doF`K}sMy-IW(HDk0`GiJl%U#U6Zat4S}lo{3`kNNwk^=Gs>Lj$b>G$28fDWti%cfj%|X=nA)sGjYdNc1UGyi&qg=rdcHRwYFoTT7sO34I$LxFz&h#USUPYE-QI-OE*J&v>d$uh<)qi5?m``ULIe;E^jOQ#gBh&3+PrCfUy_HxDx70$lI_n(UYw9bie4LJkn!=*SgFQ>sBq1?GEKL_{LSzN`v@1PrPHpaGo$BB{P?shF6DTw1?&nkJ=3mYy1Z#DN62poV>c9S9y)&=Ij}9-N8MeE7CtySwhhf9o?6hv^efh!BE73=Uq9!2XU8j<6@IrLtUl33JgfI+Ph4Va@VQM*^k6t4En`MwccGP4>d#HJ(8WNIizITA~P#=$?TMG-1PNteGy5F{i^+TZag~#a$p!0Ijn9Fs^*|H`X0Ep)ppy;2BZ04+|rajHID`1y~V>&q!xZZ5vn&n+YG7GynpNh9V-^DtHjF2a)mkA}cDzK-B|9&nL_TKkP~+WYGqh5K468FosajfYoYs?;Ywjx<#h?Od)n*95f8c9F3&ngA4=*1YpeXA_JTScQQ4D*BAYVGO0zRZYCjoRIkAjV}4eWb9m9qPlV|J00<NpK?5G_h5&Ai?06L4A-qZ|votgGg^Oc&*w#fJ=|mLbfg@;8*FuB6KSG&sgyDZnBlN|aIn92i2vKtE-a~4w%o9e0F_~Y&!g-a-6YXUS)H#h<7R;$5J&+Bte2~R0C@$I(LV|ZHAOQ$aUC$1E;6v6f-E+$8%$)1j=hFIO(TA$}&mfe~$H60Jgu*HM%diGqh7W8(yfME*8k<CfYs>5f%8U#v;!}$>bSkDH9geQYtkPiUK?dO&;0Q!24du8Kb69<Ef6Km**e*9kng87!>1UpMzcsiJ6e)1ch^PZc-tgBE*JyNSAT8Kl7U;`1F~|FiFY$;_!H<Ptca;f4&{}aelO_6yAPLXwPkbCYauGHtFs&zW8iyB{xC!byq4J4t3s$HIV|*cERwqLF-E1Lm`rYEs)PwRc`7hfC)KnaqAT6Sb><yeFKE4y^5Giz?FwTH97HMG^oh~HsA$2@I-|?gs2W?uy=9tsN8X<B8IIYE)%h8#sVQWGmq&w)1nV|B(M;O-;dY0zdsa{Cxh;b|;9HAQ~n+W0<Xe3nVCva{V;1oC`|KdpyO|ReLOUikW&ebI1A?K*Ii`lr=#0lwX{ds~o<cO&|WJ4n=9}iSOrLfyCdc?;cjisYB)Wytz1o)9BdsSIf42iWDxgk)*^eo(kY*{H|)!KW>Ug4UDgF<2yn|J_|AaYnJap?Tec|IFS_8OD$>6)q{e-Y+E;P6EVa$zE$SF!q*Fm>Rl8C7A*SuoRxj#P5FJDGpmGEk#Kjbor%9@sDrLs}m-*95aLRpr@b57N;*>$#ESN96J$t|3X#E|?fSG^wT~M^WPy4v9_3I9PL-^Ee^|C1YQCa5(%_MKJ+GVCbaF?CfcBqDT44si0>gXBN1q)==MzIlgBsl4br>F}$emtprP5xmG};sc=EPNLV<mLF8VH8kb(JKfAAreZ^QEOBgcY!4T1rYNZ9IAkl+xfOQ1z^QfO74x@~-T8LQeSW^5qxt}q?MVM(MU9-M&2#nChEDYEp0FPnTc}|7!=Vsi#C!t9v%<jvG$i!--oRJARQjI6rp*lbUf<xZ(h>>|nBJO8<WF(qUN`yGmD4%Hy5O<>YaztG2h-@A!Ogf23ikMY)P?)gtMx!v$8^(;)jbK54JAEg@c^wLmW3*#`)oT6BEw*dnpw|gzHiQ*PpewBe1ttCw%UQW660Gj>iAde)m@1e-L=tfCM{hjF^*9OPUP}nV#@9x?h!=E=*A^NUdJ0;o3*E32!O%+Mcrn57UGsV3ucLG*c}eDetP;Vks(R+s2)TkPgl|2MA=zJZ;d{=M7hV%$YG9ZgQO9Al@M0pY7?a<u44)aGKooQBgm;leCB1@q=Hg517=`dF3SlhXc{FAe(FnuT&}S}VHB|AKcns^=I2dB@qgSxGFbRivA?BB9CB%1$$h;G7ghd<^iWWKp)d*r{+txt0kC1+rY>w&lbAEo|)LK+7!oL@Zgl!2~p+eqK%R)5;!6m%5XdY4qEaFF&knlvp=Y&v@-FZV~`HVy`ETN<r<6uu^-d!AFF@~@5w5vJr!Gp+NM3zGpBSz&8cOnAC=SZMJ(0wf-+G%{7sr0-mBU0I95)GCm-q^9L1(~rJw-}rm+XTf);~^bg8AhkA9zs(Rq9M2rLBu)|)Yo_@r=m(ot#DySl%F^sv`5g6)gc~4qL_{MgBnpy9K~LkMf1vc%^7Ofb9q7UrKyR?RCEMqY)Rz_35q=g)w+oDpUX&$FSdg-ZG%Z-rm#zH5q*nMsAMed%=-cJ)CnL^6efnDVIm2t0kj7c;Rh5U83@gTVvslrmclrUXdoU#fC4}OAOHZs*ia8<lwso0i+a5rwVA?&)t}%s5e`u!rI(&7<*T+WjfFahSMILF1)$VX9A@it@*Jc>I!1fh6A2!GM=7)0?Tf5WF(zq!52UU%ApahZq(h70Ks%H4y{O_xM>a}I1H<(SSiP0S3|SA~&+ey$wOODKU=*GXq~VZI(Z7jkB+cM}K{=knSGYq|cxWYn;-jGx2f@S%sr%)sCfi!Q4(j|my0Iq@95oRVhwpeIE|@t^*h3S&K==eE<euNM2P|>Nf>{`Iz)z2OCX!>o&u9Td=H!i_ZGuB*=WO(mm_G<+K~(vR#lgCABnSJ1ii+=()S473#?Tmv+4Ea(GIX2$y$388%s-Inx|!kwmEq-7@sIJAi9j4uu_~mv^`6}p-~+kU)(I8q(OEzUpB))Hp76^U%Pu{)eICPN!1^J6C79BU-=9aW?=A5fMGxBb*v-p@c=K?N-pHit3J83)XP^*esvLpVBPaZt@A;E;nn9Z*PzO6kZ&+`qPF#rehTEql<&(Fs<<_cpT_lU@Fq4sh{4H+<Y568j|C_E!Usmuur%naKKO3YQC3z^~6k~-Q_T>z;Y8@MQjG+dOcQA*;tNUm+GA0o>e;>({wAMTS#MXNvD6*3`O32TT2@M-?0wX<%SLZ^9es~duW7YJH(ydT<N!7puYfQsY$ZLqH1_-ozO%GjprSmbr{)=upDsKtJcwpK6LHm|p2M8pWMQrp)7W5#_p)geL5KH7zHq|MU?xbtsmeSc!-9VD+T#XF@EkrxBdO@!Xw58zYry;KlVa7RoBSwdOAM+Do^FC<S(QSEtbQnHFRVoGL{0jxRR8UitSi$?PZ#>g5etaV0hkcAVpicpQa`<g3!{!0F*`)mll0<8@+AzV;Tp-|#GH4GtCxq*C=LqG7@UK}2U7Qyu#Nh?l_MwGVh{vzyJ{vAqZN<W+Em3{@e(E7q>A5JcVp@Pk{1xSM_pA#!)6|rTtqtkG1Ym%0zPW`W1b@8=H!Cp+B%2#T$}<J3HVE{E9|JUU6+$@2I`0&eu;P{#dBh13*<u-B3|@Xk(sPks!~CvoyeyEm<5S;Z+ZpM6(JA9;TKRhb6A44<#z1g6c?v0`uCS41yJo1s4afE~>Su`&tx0XVB-!&z03gvGKbOF8TA6hv;RR{pbo;G*Fhp;9KtA!3o0&oo^E$Wk5hG)JgS=SaHdd@TEg$m%4vh*X!}DHH6_35_>*AChq68i)9|fN@BUV-Ryf};J>xt80;eihz1YD)3>JFolr)uE!tqKTywfyh+ZkREzhAXh%;p2*zb=)_2@D(tL`T>kWH5l6fScMIOZJ6A1dsYwU<b)DN5#sVRlG+dE5tHiOpb!&K>EQ5v0sTW8q3`H)WECXmUYyJ5f3!Cj*f}1I;#Ay7Tg4bUd(O(;)$07VVi@AlDA54ou5iwW62|UpBez{T>_Kq5^HpLB_;xR0Kn>x4(Ow+HgL&kT)y+_&46n!1_NDJ788M3B55ojuxo{ScJwIb+@}<NcLDYzc1POx(NL&ah<ALOfk_q)X$g0jgwwWVETf=bERR@83JAZWGfMNrB$XS|v*$1N+rGUacB03hM$(dlk7txNw5AzD*TR3Mx6S@s<5VvTT1NRd!mwymEQC)m0J;t7c_p1aspaUV8R6KP$xo;E<JdK0*oF89H>91A&#i?WHetfBizCit@4YZ{yp|ua?NAj)8xg7LhJnz^;v450j5oD7SM)l8f482u*t0XBB1b-L(yCu+XKUeskgjlY^88X@k(*wZ_Q1FCn+x+T%f=N$7;L&VtDqn9Zp!78nK}FVX*3Rg!I)P^W92?)^OVoE4)fh8RHSFtUH{%EN!`JdL@8%w%Nh%nH;WG8ZqRh&&*dY6YE>#b$#7`-+#d~_AeS8WoYU#32A_^5UAvCLc=EjkiG_Tt;n+`5hb*TwVAO`ak4bIE<H3IT(M#uy4MEboMS3km@6-|e)$t6Mvz`$2;ALCxmxDL>$^f1>w7_IVAp;wXs*-VrVK}ny>@2%S;$^9PO=D2!EbMS`cSzrY8;2@={bcsrUL}3C{#I97eW_sU0U2T9+1%PUYJQ=L!PLV)h!)Q}aRRQuVfS@!?!nKdg_St7Xn!&a9>uB0NQ7E^T`IjOR&}tl&>IBx6>Zu<Z<VSkZBHu1}%Tca_Jy-b@lXrYiNj&#@SQCect&t(7%6nCR<TLt4c-A)0`Ul)EfrKVnr$!7ADpRY(RaDL1<Zhk!pPjLM{&0f_T@fVTcQ&+-*Hw8}H4y7`U4LG{AUCYMcU8j<F7v)RZYo6TzROnkY`GV@MW@eB`+V0@Vt#Y0r*2EUP%bb}G53T2MGawn?qUAn<aBv>T#=NtZ!Ru1kM#Vn^=&5==H+~Zab`!vz%k5%2dM!PG3xzm00cR=VSi3Z-Hdb}_|^6~J~kus*Y~gl!nr`ewTF)cb<DHZINA~C))6O;eVr#Io%8KEdicQ%^5Er8<FV|~MS+6Auo1_#C1HeXDHhAzC|4oqNmvTG#A{zWw_vHeM{azV6~d>lSLv=Eg%2<^h40Dczi=~saTFTJhqV#mR+)O#PHsLkRHmmSq64f)wU>;sJPN2iV*U-rM7YO;+eR!S&u2cn5>kojMF+DS)>(8tch+AzxVhRK0#c)nY*_sBsbni5%Z;N<{Zxk4Up$KYt}e*s&V3yZ>WDm*!9Nd(QaEpKv3DD6ts6OWEoY9Fakb+E#<3ZFj)D4Sjn*5-jN}^oLY@W2tvw2*e`-#C)-ZLvIl?L7F^xqQD5`=~-b&5$D@$21k3uRr6E0#V?ex?h91*1EAy6|+;fT9buiF2BL5F}0f3G*{Q{UApJ7c5Tb4T6fWC~ttPFEuRQYWM$U~4_T(FRr(H$rN*5w3oXBpwvkd>Ez1M|Qvq(<)6H#^+gL4ZKgHa$|7W-`19E8M820c{5lMD`-czL2B&mM)_3-1V^?UY(OOR%?O+ZUomJ2t@NDbFDG40{L!kXy#~6rXRI^dUka|s^WOa`X|*i9xLn4*VuM#X5g8ZNm_V!F%XZ_%J|Fjw^fiZiWY3s9ebICxCBo<{g$pTJ(v@6R*SzjI*g2WKej*lW71iNNP&Dy1YwSKu!HH_o_fy$_LPj^(jhU^uu@=|NGuGFZxYzeqNkoS>yr7@F$D>G@(j~-MoTpT{EK%GNL)LHKOO=y-ajqpS2iFKrmQ?r11S8NHdjN|+7+U$Pkm<t)ArKWN$A_*J6r^ARH|(R$177#hG?6|V0YWM5ru8R^Kw5pG;;*MlgD9|{X?4G8rI>PPgNRVA&k>8Io@i|!)1Uw6wS$RB1Gj4o1b_XboeG-G4IO$+L{@T)+WTaegOsIvASbSLFaBdTklE1wIu;_-W1*M}9AXwXB%=5jS6xkC$mftJhXZ0vSm-ohoh2{RzZUqbe(G}|>ULlBCk|uvB3Z2=QV+|RVxw+53Mx#Z>_l*1;{(u;Af9JaDu^I>!NGp?A}KeV+JM(}PcjH7pbc)TdK3}Z7Qo2Cg|9&x6!BV=q6%wM016&kSx%J+6d(HRk5mnOGd*RXUop9K71(JwkrdFo3UcOeNR*kty!{=l)yh(!ybVMaCi37rqYW9LR$fgXr4Kk5y{t-60PQ|_z=3SZ7<CvWVgL;Fr3iKG(8E=+-?Q;{Vi6@i@nj71sI+R4Q0^+Nx<-)AvCO^0&DnP)`j{Mn!<3vL-;+9Pe6VV&vuTYA3Lik7rZOnsu_ErOCR_+K=`ysD3SlakNquUKF*L)LGx?V(+f`Q?J*x|`bEK>rNOBh+pqy;9(h7uf%o>}#LlY6y^sP$QRgl=Kf2D{9SJCVsknLdm_L@N$fV~Yj><sO23I14VlXm%?Yfh<at(gb_)G}hAOYzXL1+AqI-Qq<z_bXUfT_<EmSA<_p^wM#q%|3zHh0l%_-_X2VPXt)>42(Q-{Qh4A0`Z3(<0R)24G0JKxNw32r?9;h8xgLH8^?83<ZG`h;nu5;iNI>Lp1rDr&^`h<{@zX;gF$SLwJ>Wm=5UcNy1xN5S9#z9f54GukOEi#&=@%Fo*Q?N1#%=VuoH~_)AbocQcFaFM&$X*7(6U+b`C~1f0VBX2~9uSXme8Pec*+EroIS7G(U@{P(DF(ysTqH%qC;C%PuO*18$aalGi_Vbjb&(vxh<Tr5$~~5m?D~!o`S_B2*i9&a2%Z9{fKG=HX%n1f@hI)(Tz9nIDaV+LA){Bf~={Vl;VHGFyF%n2>huH~Eo+Bo|M|YN|bu@Rgq46fET*(A}ILLgVjCA$HE*E>@<Tu}FMq2j;<3mtKY*yTX}41T(H1UNJba=c8i-*1C|8fjp74XmVrj8}LjTViwBzaHsm=e1yiyHLuB1U4meGslNfY7X5aC_9z)F1OPJwfJAZfB(cK*!91PkU<rgrbWQ;{yMJbp<B!Xww=kvAL!y;RTF-L05QK_U&Cp6FFx+L+7cz?}Q(Fe2cCoN;CF5lLenTF<$D%Z+x%KQoekF3$ft`{9jiJ^5EV|&Yqi<;n%?03TuO(2W?xkWwmX!1RIJ0&JdnBdVj_=ftjpVw~&oZul&i4f1?ysQhd;~CG(1bCtl9zNd;Ey>7pF1U=E6JZ(0N3GURdX?~5~KwLDs84963V};BsL&Zj3@|OMdp8`ngjmkB~F0VO(m0Pe$WZtKotvttLXP8H2f;V_XhBo3_VNy{VTuftql~1!d%p?JpfB{Wydmv6b!K?CGz9J_uIgqeJrp72e3{d0!Q)(SF0s1E3OfK($A03v_C|vkQa$fL=lQIJrb=_Yr<dROZdQYfVy9YW68!K92=(_JUC}`9q(i%5cmFc>!Rvnu>Gf^1c4_D{&?e7vm%%qUV>ZLBYrPigPM(P!5tUjg!;(*esJIX;(PD#)q(~&)u-pC+0M@YHHYb?yi>OR-Z!LXS^yEuYk04QaRbUa&FL0x(|2G~<mE?2?l#*CM$|-n-R~X!tP|*n^x_STuiu<}Kqr%ULwjFg@+^O&GiWlJ_IhBJPLk?{<XJOQcA`Z~y=J0R8{rrDzUUTt2|fCZu02U<3#}W~U|KI*`ovEAcd+V$YrwAsS(l>f&(9Uf4m;4mL7EZ8tP2osx<VI?tl@pqo~%McZ54Tt<4cl+T>PKA96#m~nI~>}Qptog6{r@Or4Jl_A09e|Ar<SLKo{Q7BY5WnvYi7Zz_5R38y;)MN=SKyuYaYMy(PUseA@(|egmBQ`L0_P?mT^ib^2;@`**UY2Lv+&r9PP)w*9+P4`pebktSvdoZ4ZOX}e6k+LJAlik5{t7d{WnW;0A%vVf}0uLI-gW8)yjj9&H3rZQdT(JoMj>{9izw;y=!g!3=!i1wSpRgx)9*Lv`&{;s!5D{0;!y*Iq@rFJlryirlos^KPhpcme!K$~~@yS;3QlAy-bz9h#SJ){%6J7hOC2uu_!{+cb*iKwYt8Ek<fBV|m90S?vS=4+b<{x^L2763(ckH{G~uGWzQqv0p*n*5@HgmWzQf4fmQE7liVVOJXitAQrZ5w!Iz=cFb~5V0BX4aGM#x8S6;byhm?^SqxMbyLY8cPmP?LEum=f2EAlo+FbE*~@ustOCapm9yEcq`a?(9i^3>$|L$Hm27ww884)TkFYRGdwiU7g1CPqkgAhvO8mv!Ouqb<6>H!@Hpu+kfCjE{FrZ-$bC|0_B~@+@T|(LRNJT18ZacfT1J0aX7wDg87(0(7m&LIjY0lPrl^(`I$unLdXmqc#{ppX(!A?Ckkyt&CXTn0{s4e#`>uANd@_bX-xYr-e($&@q$4SIZ!;AQf2!MY56Mid#3mB2otu&&Yx$1?_*A=(l2WnVPss|%xCzI1vqPiqs>gZjE%hJ+%o>{zm>jMhLL`;*D*0OAa`=w($wnvyKOd>u9lY#hmV)fPr6Rq=O7Z<$58eNYCoZqGWJWPK-gL`%rV3EK{6Q6M)af~k<gYe}DwJ+jEy9=+|TS&;9)0JPobJT~$whby6S>DAYdssxQzR8MffZ|+4Wem=m{`z-G>>zF?JU@ppvw1ByWOR(2jN7KOCSKVE{d3K~A}5ztQ>Sms*<%n0Un|cS!-t$XUZiRCh^6&Cl}DzALDcNWdI{uML!P-oCroNWD?Bn^-}dO~$<x9Kehc#Az`aXG71-7txkncCAk)JDF|5l~0BG1i=4dUzlcgr{NefDFE>=Kc@ZyuWhgz`+ig3U}=nP9ol({xQ^1-4U{Rtgz@C#g;XP5|{l+>ptq}`r$Sd_dej`RWhj?8^}xIbepz1!GdT{^Cr!R5<voB%YAP>QA-bn_<`{qNcrN4u{fL&eYzx1E?|toOuJR8ntGYg5o#`@2&#r<V&y5<6_4Kk6J+TW;f}m)Z%A`kO>>)ia`Jbe>}|Q>B9YG=}dkL$!getHE6;6cPyb!3J8V*UH7WdZu^U>}d`v`cXmMo*-Wj6}RNB7A|23Q2ioROM`MU3$h#hrnY^`<+d2hwYkl&UxyzqU>cM3Q=r39H)`O`pR3=dEWkzbLRO!`U|PP)V#}I8+wS9FwqF-Xq>{GttL$V5S#8Pb_wD68j$neZTT`VOdKs2n&e-}MTC=LbS7E6mMrb(%`eold`0EhlqgYYdT6~xsaj;9bRgQZ$V7c)?Tff1dumq$*a@#&r2;!2plEfX5gSR+x|B3cVfX-xO=p*AcL9&+U2mdM2lRtahLI@JM;rTAB%48r2v7GL?e4?v&%O{#KYBLi-P(%K*1C$_)kZr@LKp^-a9?lx-B12x99tp`5LqlF(grVUic9#|RmvPkuo-V72$%Zo55}Esewm9X=#j8JTwnjKc9Zh`*<4W`7LBmiH71U<CaK8wKv}TQ|A}hr4>l^@tm|?At?=R^W)J98OKyse{8}Lc<Xly6!Cs`qh{JTUPrh`=p)wO+Bm_dj-8M#{mDaZRY2KvXy(uM7mis^&-!qGHl5~;f-qQWr#zhF~(Ij|2oyu^y)$+F>r=e4MlhN1hE!f(!<{qnUxUm|Cn2>?TZHV@nD4>Yoo+Oo2#FROZ(^Fi8?;e05HM9EB#kW4S3k^UkA{sC^4ank2wOJ5sGh^r%dKYfMYXVYj`AMV}Z*?*m4hT?ey(7!}PE2#dF2A{pOL(0f+qx~$dU!Y_|0BtmKSS27u)l_2I2Ys3o7Y!R6Vy#6DyUPkUwQG6y4OC|>9NruLikqgi$`G_9mi<8AX<Ot(<F-cM8hf>1k?YH_y*82|=@za|T<z^CHC+Ge42jmnCQv35iR+Gy7@l~yzHoLl%0Yul!ev(tw>g-~b6L6e8wmN}4J}v_<4bQ8qi)oOD_D{j7PF^HY$fOjH+%~ZRj@`s0U^>~EeMxZq3?Edz4OkHHqsoI6%BC(-MQS%7DAtbG8NdwNmALbuMkv*Sk50~tbds^CBd>K<5vPuIQBAC%B00A87JhG;73(uY;2-*aQAMbmczfJx|CJ?@3@+K^uUg$3uK?^UAC<3HA+}O0A@BuUZ^+Z5D9`4C0%OqbXv3DQ1DU2nV+zgT%yZa*=LYJi?U@iXbpZgJ7iU6h0{K?DY2SKuXMx_(!WPxtu^)R8tegk?Lpv4wNO__!C=(96do?c(0XiN=z?0c0N#2nqqp6N0rdY@(nX)N##Wu@4l`M+P-3jqyy9zZF+m8HmlKaNyit?3BJztg1_63_FcT`!(k5-A#Ne8JL#D{6)l^Vb&Gvp8ffH|9+1;CyOiWPoD9%N$W>AIm1sDM}0WJZF7E{q+AXEs(IZ8(5EMs#3CIkb;v8AnXNuQxYx(&ZHt)|>>UZw*nQB*Ye_^|l+`1shkbP0nT8=y%Mw)sq$DDt*(_8mZ=P!J^>7c3Su8W_m6!F^#_*urXPh6iS;bR)-15@twp(#xhYnT-hri^Qo5*Yesz(?6H_x%iu3xeG7T8ui!K`ZUJtwQJo^`}D4-xf+-9F3YDjUn1+~O>*zDSMIWE?{DR8SFZc6Q`NP7nwR}uS7znQ-qq7<b8h$I{ThE{+b92@toFh~JX_37>rLidoYuK^&3(INrn{yt(_~@ddyUV!_oaM$Z{JG%a;_;ZTh`n>PQABfb|NYp-cb+JOL<r7+I6qK+g-X=b|Pxn#>Q9D$I55BTer8G)>f0HJsDa&UQ$JgsU&4OKNkfqmrKf|Y+aiRkW8!?2qx`%v_}X619vcJa+3-kiWr(>XetvJI1eU8D2pY9+*+&Jw40N4&(^xro&i@6HBDwXMRB_O(m@+C5PO*GHhG_u4Vg~k<@^n=k`^s2c6d8W+Rc3Pk;U?1YTUy|U34II5dh-?0;T=#6<u4_>s-rd5=$y0NlgM%(ogn0&*p7N5y)dCub#WqNGW6!F`*(TbFn-hE@(aKa(ONk6DcK$iL|T4Bkt4dGd@;4%v^?cm-sJQOaM$4^<7zJh<-)sd+Imc1>#5<4v!4VK*?|t2*g1dvJr)YSssg`n?hfk%E=5tzv?igIFjmSm-Y*tUZFY(OuC?V>YOBzND0+EC`i##w$G5igXjqjgr=RVK$IY6T28x?{mYw2gerC$%SNPf5gQSOj8Tc~H7X>|B>)COdBKk7WuZmVQ9&J){LdOBGSczCc=c$|kUBb&#`&nA(<DR3gAXBA=TML)LdY4p`|a1;YhRPrsz$;#6??27Q{?PV(-wI+ZTh>aWgb`0D%KM3cw;Vp@fH*nU9ll^^gI}~<4V5E1);HNY0A8s86!U&8oi8367Nx6dN9rRVsfS~qe@S<_D@MUq}8Z+$X^a23+z_LKm`H=6%8n8O!A=&cpjA4R03>GG^+<$>QYP?=mU~LM-zmSlQb6ostg@Z^Y)HG@=`X_wYx{_O>K(S%nKYM7Z9>^B$~I?2UQi;&9;1hZ%4VitZ+Tlkdu9tUjkXnJT^=I`x%r~MYdb`lW<A(IFCo+plo1p+}X|!WfQRhGZ2;ydjfpZfn@V^xZ1FEr~*FEf#*q}P()cU9H1wa^SaTxL`ET+->)-sRnzL!smqe$pL&gP5gQPwIB<!&yvOXjZvDEhzAwYYx9=}y)WtQnTW4$U=Gs*r%UG&^+Qi#Ya-Or(j=Gw>Q@n*>Vu1p_OSWJAv2p!!ay&Jq_@6c-&QK7@0}$n>?UmiwE@>XF>l^d)8cbOF{_U{si%<8|5SLjq@9Fm1rO6AmJM$daujF?}T~=$CQQx^Xm55w2A};)c2$PBGxy`Ii*EWTNjC65HmuK^-5{;{TG9S{-pv?wlG8?KgGGOCu6vzghI*S6CP{j_&17czGd5wuUZ3c@{s1$TeS9w4HGlBpZ7LE!eQh_|nQWy+l?*a7T2N;~2$R-j(KpdhWiiA)AL4^PWA^-#e(k1|7GQ<>JpkS!HxcnD5vPQZT&NGX-WD>F@mu%n@;J2@N^JJ4Mfx!K0^i^RVVCam18#t}V(sPKj)5hcqRLS(TB2{a^A$A_V==!Ksnc9)EbJ>0Yj@5-2o$jIilVNYk3f1t_C{0`&oE#oLyYQJEW<){FERqRhs*)DBkS1VCMFg~Pa&x?sJ>-5rzcyZtwsZKTfq4TIbIF_tFW8NcixuF_lH%9w7V83-Ic$!so{z*s+9NI}yUd!WnHmY>w15R91#qRh!1;D(R*aD;7I@;vT*59i8OL-}lr^jYHdIJy1zb_hTovubvwx)&iTCm>g8)bYYk96fMMIyG5P%Hk%ag0q0fHhnVcupRjz(7R;XX^cRoG}%bW)_d>Wje?6+EB~8tbdeE|x_;4Sb<-6~!aE#R!i);dMUBfv_W2R*xF#y@XtIsK7Hq**M|qyfBTR8?5n@W|>sRf&^i@OlYdgcksa;i}_*Opfu6Qb|gky^q2%;+FEy1ygiwTixtyBS~)Nj>vk~K7{(*Ac)i7J;C*)Mr4V_x_y#qt+gj3##i)z3i0@urmr-Zv!qenzI$WELE(`3uR$+@fYw5nqArIouQKiP^qo!@`3W(xVS6Loo_9hT34mbSaU<|(Tx;<c0=kkzF9BZOB3&VQY3b(N}QG9%Cf@DupN6HbFmLrhv!HacQfKWqrb;*@;WvK8dxS*jj7Scsn2zvEo+KtK3gJ59B=fM%2k;x(|ABmp(y~1Q`t^ov_z={;>HGVbQhzJwb4U`g2Y|uyVKOu1fl}lWusE-I*b8C0KR)n0WB1jN^t{fTP>T54(u6hK>0cgju(){I(C=_g+_^LV<#eMd>TlN?NyQ}!&&bDn1E>N-m%WW9i>Gh{(R~yPH9-(tBYOVx_(F?cL-Kh&9H~`q$hsLPJ9dLGxp$=r|sM+syO39cb3t<be40!;1VJnqoeQ^PmGLx>2g@~H#9A^u>|9@8j7ixKiUpewpP$`1tnc%$uc*>Msht|zJ>7b%v?ox%)g~1Th1Gc1$ku=Njhel&i5nEGDT(H!jqU?KBnUH!0QmOTGOlMZsik9C<nguAU_k&7GE|-=K?uQcTrdr2WYYOxHb7NU)!3kpo3+J=%kMX}9Oon_8xPvK{#j?e-Pd)O?<c@yS%pbKGcFpW0lgl^_P=5J1WH;T}qpAc%ti%k$Y!gY1wT_YCN)@MfArL$aYEQi|-D?dnk4I)|6SxFZu54`eBQxukPT<6V2Sp_UCA{YFKPVA<7~ukm3;HE3XqE=K)-1n7Xts?lT(#g_FH9LZpDk4pFBXm#=&U-0@r#ijA={xq7LBu<kybirt&zU0;{eDT-{y8YzBPdnoVCz?(RJSts)(%L1052ooFD^+O1Ahk#%mY9KaEUFq-Gq!uj|ZXU-S~!v6a$7_FSvBx~GI&HIo=u>tShjj~V>3lV1Hl_p-N@LoPwqxs<z3&X=0^Ezad65@MxnN~dfl*&FHCg^8C;x_5EWuFJzK7CAzS8Y@P5i_KL*$|NQxC?icA;snytN6C$TJSek|-rD|8XQMaw{$X_BB%5b3LEc7zKM6D^%bjiQ)MT_!O;Dv`9(T2fgOTLTeqgq9gpQA>xZM}|f&lI|h$q0Q2BDrxEZHfam=}R{DTIzCmg?GDltx(wt~3d~G>`SIqH8~4uu}eO>oB<3WcPpDh1kiZ^n_w-f~-QFd&+&<_~B}J3KVB;Pe#T}YYQwkTj{<33vQ)(uNp8A&hHF1rd46*jQL4bpDdnT`2SIJR!^gpVr4%pCuU|vp!1R5YeH7|&qAa}Caw$SQ6v^NfmFh&tcKwMS2_1W+V6VUngzF-LNAUvn`W&*)-R2xx=tR<xY!Kr+79reQ1GuWB#ZP*y)^#L$k8tpGVjVwB&au^gp-6AslUlq&pDi=o`#O>@Rs}^B*Wm)8v7-X<q+zVFZ^KoUdkr>))X&A2pC9WP><%&8u~`JUy}^D{}EHNIm#^YP94K{e4ug2mHJkv;kfwgk*ZEcCdudeCxb0JvktN~LOr^Vn{i&PjNk%wGP4NJoO28Ci5D*-@SditjM-{{Xu2NKiN5n<p}|ke_kLSk!hWN78uh{ukB%0*90?~LP=1A^3z=%%@IBtcumur9T}GeK-q9`^rk$#@0nni)Db1Q7dr*)eQy9lnDK@LwL9t{ciZ-N37$vX@c4}q8g)#s1QsFyJCv^=m0yZqNqE#qJTVxlav49M~*#TL>59T2)JZ6|f;Eq+l$ls*D4knU2P}ey1X3?+3%Q`G`A7A7JJ-_4f3_JJ}YLByh5T@6>sf<JlYZ|J)-Rl7p(H+3Ub)t%zq%(UW2wp177Md_f4(pm$=^2!D1m-)VB#(R&4j6kIs8&!nCyt#*!h`5wODxv~8-IYJcoPpyN9Vh_Ws$se|5Y|HD^cp&)zk--a}P%YMh>KNi~-r=T=9_D2fh0pYPBl>PbnI5f~uXMh+;a#bG%9hX5^i($a3IuV&Dw(`N`X2Bl?12gD%}U#8%})b+~AT|6&QhcmSmF_B$e%J)}WX99Uq83b@ga`fouyg!9^~@bYrLU@J;a#L88Ktx}upWqOJ@K8IXEi&1aGN2lxRHHc0wa90KLEZG6GDCxAdRSioS_+EcZ+Ef+Qv2ySFw~~`qU=;vH%)C_OPykJrj)V!ZyHEtQu6?>Y3PI$H_8W}=7?6P_h#gI=`jm#^vZB`hTC!ES^;Zs@o%D26WnSpeAIKQSH*@s;a{%PRxXTS~(6dNC!+gtjj9AsISb@evdQL!dr&1Vri-NEA?4#(K&0$m2@5Ui&;&|ao6Q>qavIx0pf4AWF|Ah=smy1Vc|0(pJ?TvG<eo87E#obU^hB|1hc8<6kF4r6<tYdsqq15ur(@%^GK|?r>r_vlRorWUZ&gX904}Fjw!7)0hc3+7gI}$W&<X#_^%LBXIwh4%9Ze?Due@ro&_3^WOc}sn!l2{ztt<TWCn2-UL=!ffHZ(I+h3#U0AU`yDip-ZTg%u-%ZKqz#Kw52bCiPuk@LhIJ{h{4xVRkjYTrAjK{niY8`c*aHMYfE}6=7t__Q8y|rVya=ttc-mV1J3ijV~ZXVdm41`5`ohrRMkIzhVY`(KvfSpq}8R-sk}E3E8t;fqYi(dTbvR!6rc~{c%BWcg6Wa4+#NoS*~Vi6!~9P3G<y=M^$=l@bz?smMom)Q1;De(-C{w1G^Dwu0Q6bvxZmTrK|6k=lKYq~eBb3vOyQK>=3--@t1(%}v~r(BiAfO%lCX%HBhkon5O$ELRJ8~%A^C<)v8yshjAmg4WRNghMknKml`mrcFW%JTx@!PioX2|s=XZ>e!a`dCnqVW)eptfq_=w2P>=t?z7yJcxlPYJT34xs{Lw)tSUl&RT?E6~mX+N(A-<_9$)}tq28NVB{Ch&70UiGex`ymU>|4|`Lqt#9v1EF!Z*cxRyetZ|n{_+?(?t-31#E8lextp9%TqkI&xiptjl?H}FNkA_O<M`;K^aB<FNN8;Ximy3)350{ZBKbHWq09}1jo7;|7B7$fm`PUibrXW-%GV09=*v?93;GBJM<RJo+>l(fq-Np$O{ZJcF(_-cv_MdElH_w_TcFu;2{W)jPvAnG1l)*qT)!f-aba17G~ruZ8gpd%Z{gQ>kkOGWg1<7Sq4xf9Qn4osuziR+b5sw=wW-m;6MbXVw5dqh-()dMcO%T2E<SPOrmn$I&dYH}KNf62*5A`j4eb^|PgBewZ|6#kA;~L5-b@Y^XE0<Ej)0=K*}j;aLq018t+~#?9(<TYaf+W$f;eC_+`cuuVMDSv2kfe!)DPMiH^+a_%h;|nx+zJC<R>jI8vLfJ)Mq^~sTvQH2-XUa0w5yse!}UJCaOCGZoBSPsx`XZa3B&v!a;)ov8Y;<Bk*|$D0r&cBBO*<6FO6Y=3+V<zEtsd4Jt^}iHo8AKQ+tOB|6DJ0_w>jhT7dcNH)l^lW6oOiXMz|8=E9%(&6);gtn|PV)5uD*`)J-J}o@ylu;h<L9g$G?eHX^qHWEt=)A4JnH^Wxz&H~eZjJ0P_J|vM8I{GCs^s^BSTp981-gs_krZfSFFIb)y|C0OX6V)em;ePMplG0{>%;Z!#Cx{>!^Y`%mp9r@)Omv^s#d*oc=_1-4H}L{CEnk<g+(4zyD(EH)}{6z-fDluW-g`OvRV|=Z<2!KnDR{7)|sD=5HROejl1Yf6=WH!wED7_87tb`!;2>MBs3L;_v<~f0fH&xe_&2Frsli{S)JmgsyCD>JO~Ox=`~Z}1)WP_QjO9*;syb<%1|&U%~`dac=swvFga9$?x4<EpG9;47VTCkYiqosdyVoa&<mF$)*rX*B$8fKz~-&0m$smcPENXEMD<y&?fPxD&K;ouFtHuaOXSd2N1teHS%A#H$4!Xu<IFSzC<fgY&=WDbe1E)IF}6x&91OjSu0e)yl(gP==L6BTAbV$o8qgk!J_2-ITBh=9H<l}&bZgm;5=4X;%5V(;`UYf5n>TE=0w${GP{4*+q~KAU6yKA0Jf;^V@p*>4+5HZ4P>4PE+hSc`y|H6P46PyPGG3xDRMV$*u+ZMvGd`>%2X=V{=3qa|iLYt5kmDfLoK2S~`Je+Qewb1@eo>X(@g13pZ*oF^L>brrFdTtiOJ*1b3e4;N_NGE!An;~^=8HNlL9tgGOYTOHe)j0JIW0;uc1*`Jf{rRSwvBEZ1a4fhNf%Ybzc3T_!*&cPh+=ibv96kIPokrliL4D4fZ>FqojTYIevy!091-bkH)jBrpLAo+kuIU-{7RyZ9b$hz=IKRqnZr2&1vldvT}&EV%TZ1hbK~VkABd&5JZ-qCS1ou#k}!CLF;~F^-{XmOW?NJw-BAl+`cJ8@EK)vKzT(C3Oo5D?`H+7^B;DTGJpe*HF?JBtf#Ic(B#h>90oOXJ#Bf&rYlt6;5^JdWB$Xca&k6-NM4V3XW}bPa3$x7>M*>BrpQ~9j{64N<VTgj#_nxX5$@j{J2rrdc8wuHoO+86f)4*(7E@hWV06Q96-FT{}vjdxt)4znX$sw&9cQ}L~VJ87)54Ti2{8m^**{IyhU;|#lYL=8qiKeWmL|=X{<TeT@JgXmySOh&%rZmCVpzIZ*zP4bCEg~F<&_JF|82ceop*VWG-kkw*`apbDgRk%4Yn}vf_Lp7&RRUaOuXkrALZrs$wOc1lNiuo*uRoX-oFy`#@#a%%Nd*kq?F0X38-G7aOOEyY&QvZ=!Gv16Mb<i=9m~AD%F6*KN1@OJai6<A%6AYYqCU-qJ+K!(5fqgn8kL?xy0PyxTZH};eSX%+n;2zSqwCeiLb`<j9sr8-2=R{rfr~KF8#OuVWH>oVwF$-aZ|Fu-0}aP%fOIUvJyIL@o@zUFwu!*ynh4FZRyZa2au%ik6|rH_wirlHmE!&>gF_HmCP;GTyH93VUa<G2Rt~M<gMCF%A?A65nKRg07ss8&HbqZ)ApHLu_M`&5Lsq7h2lC;;`IdcwWPaJVC>=U)WHu=yk1r#!?WHf<P*YRBWwfizkxSbY*|F8)uEWhq?N*Zh$5$rOG6~g!4ic_0KSS63;1-yrk!Q4VYO8Va*xxapB83rzFH_S}-W6<XMse~z#2)_h3qg0?Q0F%!DJQ3K|MCO??)68wwyi3@W6R6CngSpw<ZudH($*|!<(<gMny1lM4sR0o3B4W>1&rRcDiw^5pRvXT+NHL4%`Q4s&x4eCc8hCikt;E#aF`5iGMfNK!jSx>GAfv2PQe*BEa45P#!{R;GwRX_+J0y&1%(e#(4;ybL!fs)4TKz9_=)%Q6pLH{w2BoFbj9`5u`CE`9b_QhI}%V^?hUK`a^`7qr-ZP2BT=pF=y&p9W+}ottd5&&1RS+P%x2p45J9?+Hr2qV(%wZpxQ_z9MU1wgoViHt+o930j<c)3+5X>z^q~(Xuzo2yDeze?L%qYT(&#lhQBnXqbuIhV&6`2_kHTHjC()OLz-LhwJ*=B*Jvp|YcB8@p0>qkE)m}zO0hiflTOpNoC94fMHozr-Yun9O!HH6Ak2+IG;$;I5`#2@=2_>R|wiWqjGUc_=*|E>QESW#(+QNInoqv8S93~6;H@D@c)#91dp_*Y0;&GiNnq{ChNQF+h?&m~gbi3^#P%O<UhkZYf%rwoomaesTc7P3ID`3+vmjsK{;K}=IGf-XCq(<5Gj`?s)r`?Lw&X$@VSs!VpoZ=7YaO7(nY&UNi2n4kq=823+Pj5SbLuov3)E74VM};$tIFN&7UzLFHk~Qt}|3V^R1Mw1B1(xG=(x1#uzr+*bT*y|hs@xAl232}FMZ5*K;gtL){gaEXFrKu_3SpTmShpAVA3_#x8|9bsjuQpSkIB<-6r~+*@>z3x1+LrQyJuuG1#xJ#m&Dp-)jqTn$d6$~`s%+jqFiUbUegQ9{80px2eHYjS*NwL3R?p;sAw9L2II3-taQ~g|D1>$NPy^g&bF6fD9uR9`Fp?!vm{D^*;33$_zn|nVclgn3RK68>&aqk)U1UlP-hQxxumx%6M6H~GDxWFlJHfnxEMy?7Gyp*T^AuRf7QXvgh5*@*PlBr=2JuH*%33bhu1r^3CI!%VY+K;^|S9u)W6Wk-LQ(pD05eF&ZfwW7Qtu9H5DK-G;A?+vcjUM%VUj?tgsmSjTM0XMl;FBywr4~xu@dkzykyRTrV~ZN?XX+GdqUR@MhL5THaL%6#e?<t}E0#=n!<o3t;`OwscEIb2mmz2j`y+Llez^wlJ?bPi+~TNj-L6LNM76gb-)A87wJ(ViBqsZJP8sJL<VWAr6F7^peh-bI?TYjjpRbjs-0WsFjN<!Q9L0MU|7#4?q4sONBv@#DOanH?c%wEE8h4=}f!O6Jpeq=xR^)sfgeJzUKFSO(q!=PD@stcx0qBx^8u}-TsqUT}IBQi4Mch@)_B<_i6)XS02k8<YNs2hWX8ZvUg{2abt&;?03FG`y`wo*h60=5uQmg-V0WW;)>w(Gf=`WR4878sU9H8JYKX3KeO$@@Y(JXdQG#y=dz_P&Ia+CC<=$%5S$>*nTtlME|9`7&>Or$p-N-y!!yN8eK?1pYc_=_L)fWjmA^DXKhKa4J^!grslpT~{gJXcBto|nzy#rftu8X3wA9}Rxq-l%4Od7e(8^u2yccNAL_BwwjPwd@a(~8@;wfUnPt&9l>7q;sI#NnbP)lR>VwwT?gA?>t^=)9B9krh92q}%bu%z+)8Y9r$qs4<cJqkSP3#Pva%Br|WFPOucTE26hxpCp%X;+!?N*zlkrG0uI78Hk=5AsVY9$xIAnB&6_@|hqj&(GKRoj_O|gG$~7w$KT|n~Twh`CLwEbwUF8c4Iu!tbpB^gvY!zu|}kc<mJEeX2G}=L&f(0E+mSHv{(r{^kn#v8q8jP<Q7k;bsa&2-fP$Ce&GrwM146fs?ERF^i*9m^W#&}__-mABwSzY0xq2Hd^O;>0lN#9S0e-OY^sXFGChU4TMATwdf20tC`JMbMN<n^V%D0m>@LKI<o}<b+(Och{Uy3gVh?bKAc5bwI|3v}hrTRk>Du6zkF0=d<fxH~N@m%lO^FfF0rL<}%#|Lkw9gI;0a63?pTZs1&Ent&b_qE1ll@yH{U+oP!J|kc%Lx!CwbxyB3`x#+!4I>bv%x|19?*C^Lmm;&k}MT!wW^S;5rmxFd!@l_E7nHT6aPfSLbzweaGlEHfx(T)>+haUY1UGlZzYH5lVO4_(kp62PC|UM8CWAOb1H|hDcl2DMV$56l282W19e%%hir}&cjRD|`f#i6F~<u`iOkgcokbEeM5B^6t2WYw7gITn&-3q%*cH#3w(G1JELnyB=_)cTL%(C@cxGz1qTiH0>gTmbHCe@4x&Bf}1z%FwkER{|$FN8h=2GR&WWzQKHzZplMY{x?3og>k)A;u%MW`vhx#?q<CP#Z2kkTM@XV`rv`N=f?J60uzu|Yor-SD4T0cdU6zl@)TQpd(}3sim6yFZG|(*4!3pU|_DKooX6Y0uop+I3@;;eg$&ZLP++$~XS_jUi3?DM6ql6)Hd99sFOoLJV`Er*}>xtUb#~h|BJjVa{8384yWk!Wo|&`r++djFR_yY>cmCpTF!=LS`2A!OVwm-zeeuwY{4Oa##_V;(XJ<gl7K->W4LhlhpWT5M?C6<eo2m{E0jhk%85l>&>ReKKhrO56X+_eeY<&URYv`VD0DQIO1hI_v4@k(JJ!4q-{Q$zI4!I78-zE2b4OUhGSl4DG>Xa0`n;W#K@xqw7&ufxxwR7_=Rs#OL{!_KyWIe{ti@6F=!CWRC$EhJzG+f<}WVRtWpR2_gU*#k5&<W*2i}g@<n&*oV7jTL^WwaoNva#tn**s)5p-eoa>Jro!8|2i-5(swjtntWSUAJwCeEKe5S>ZobTn9BY5NQqp-0OFYBG>B*VA0H_zWzZa!m}8pH%B;<zbwcU*R{!IukyUgvv#h2iTWlyDGoiuLvJZ8)ePGh%D?Ee1kBc_l5n@06JzMFWjQ(_Q8GD#a^E`<;ba)Xbrg%Q75>^}fMOZ4=#w=?~Ing<nwrFzc%(J?sZZ+>QfU(+u3(Ueq2hzHP!vVxpz>E2Utjy(#gN2*Fgx%OrjGTq7lsdex+#P$$%C<!6q0zoGa*ejk^mMwG0qC`bu)KZ;o1VB3hWVdRxja3MEYE;U>Tln+c?5`7iSRkQ5blk0;g@$4KwHpG=FNpE?$yCVowc@M7ciJu7JO9|5d!<h<6Hg2<%3#{I{#1^@0m2T5x)Son=UO+7S9l(2wfP9~u1Qa4RN8T@RB#Va|&Vypj%|6Q~#kk=_@cmgA#rZ~&MvHPYrf`gFf}&hTwUDh2S}?Yp|6!v@`;+fjh|nU(jii|8)=J2(j5@lB$<{ZMvzOK{cyloxTc#%o4gpb1*ao!pPn;Xy9@XG5R=f=cvu*1&CQA+)U~UgLJX^egS@=GG(oIDDB<><7qJeZUyoW#K2aW(BQh&n3rqlb)4B0Toq=on3OT{p!D0mnM8MFv5J@{fYkoQ+4`YYASO>UZ6a4SHTsYlTgq1g|D1~QKKiDb8V<69L(ZMoDtw-Zc^h*@~``nA4pp9v09Y;awwd3;BN2ug$y6#lVaRk3$nV<tKufc&vgaLmbhm0>^+lrjQZk!Tt<5RJwS0000$007YcENBpDAj7X7Lic_2bMS3|eD^nY`jci{zl$cjd-LVy#_X{L03cM|4XOc|0fzxJZWL~ba$&CbYy-U4h$wu(D?_2kWV(`>GTqiwNsIr85_w*syTwLZY??6>XJV$a&oYjI-*v1-bK58;X0vG6uzkaciOVzrfTO2F)WpOD_H4ej)n9c_NarLmjMf&obzN_n1~JXrq(usoO<BZfhkny~%d&=WrnxKv_@57kRZYBIw!S>cX2QqT>9X<ejdQ?FQzXvj>IWccm-Y`xF99JD-8ZlR0)n(P<sNaDq)=A|MFu1vUF0A-RYdOMPU+tvZ<SD$(Jz6B0EHaF3s|QZV-e!im9fF+!D4ZdmnVSvUH^V~*bqEan*XTTw)s9}tdUC}_dRr@LsZ%aN3hiXHLgKYG_`-}*KA-aFGRdawi`uP1Ag%ECKy1#V1sA}9De~o#jVXz`x9u0s$vWmB<CFWaNMQ=;Th_ASv+6zl03)axwvR%=3B905|dTSiqaa_Q*0{q1!rC0$`?^U0ztunh>E@%!DFs#NH73lBMwNH`vXDFlI5yk-h^pKHz>!^^gxXO6(S_>J9}Kt@8DVcfxCTE@h$mm(x!FFYvlt04qWGvIYCs1VRl|FFUFd2`>Z(|uQfuwOY_?yj@M`=ui1E(-pGWgJB2pSIa1s#6$q%Zd=lY8uc=J_Id<hPo?Mzdbx;@!Ok<ecX?I=3IE6lGU%ImBdV}0|SaZ}iBrlH(UoOh^{J=mV>N7Hx=8D8&f0v}MXn@I}P@WF+%{P0*X`CWALUt;|*lJ~+EQCrZ@-=ylm727OkroJf8fl3Z3@d4k6J%SX_JCBN1|`bOsyS_MbGBPHD1ABp8%@*xx-N~K-sf>u59cPG%F_PLX8Q@fR~q?2@i7r|J&Q$KJcRIhaf=l^y(_kcT~kyfzS0jiH;v5A5R9$L>WD%*yKZ8jbJF503FkG2WSGQv|IYPuNMH#Px*0}PLY!<7MokjIFUHQYAb&&!0|pBgCbn$VG>y(!TO$BSA~?xYLqxY<FhT+h7Q8z`C)o6cgHBBBD457mo~C)^9l`ggZR;$?vdp^nF=nf)D$2#q;;cvPI&yW!rs$42L5u}O(^`8i%N(n+CW_xIYC@rOlo%<6zI7CLBYp8&|MH~esTy6UiLtlmHo&KJ!Ztj*4G-=kwBzaah*A*6U7Wa#=XM^{zSk-uk4Spw;=;Ljj=$gt!WP1o33ry{?$&x7H#88nEVlk9X<FW!WTo*t;coUw<l2(2t&^1~esRV}x)UTq)9F(vMmwpFWIyQkDi{oRSE;25A&U_^Li%oB?{Sx!z0wVp3%<Cdv{)XZ_`1-98?{Z_S1f%+=2dZYW$X$^anfdPTeU-(O6*T$suY4KxA8roV<)!uvCq_-l3yFIEZ&J@B%>?mybaN*K02bZ{wC^dy0T|dE2UVYmF5HTrElWRw%7K^ogGy=<Kz?0ctsEto!S|<2?V`L*0MAmnq1nVwGZkp#mcpvgFE(>`Q)+F>6EiY4O!eW%WY_OoIRrnA00s*>&8*{MdfQ0YSX&iv3mr;b~atRM;;m=P$NShpV^vvY*4fhH}~6=x>eW?>FxfO$^3<3-+_VQ^(9+RR@loVqJ#uz^z8pQXM0yTed~+E0l%><OIod|z_9M#(C9uw<N^7%ee|`tFn-_hI?En&DyNzf1g;xn4i6Ju>x0v#V4*8r>eo)EBk%r(x&VX;hqDpums&15WrV){C9lmobt8j54!eyo{0E`H!`q0uU}1xu{<ywrB^upHnbI2|;z5BSLP!QQ81P`g^PYL34aaqkPzqVv9eM*v2@*n9kh5wuR#qCB@js)Gr9PS6)+_SOXHI76L*>nTYeSY+cY5JPCG_V|NG$1WES025ty^2|eRy<ISE9{R&NrEuF5#V)LXM`5P?xkIJ8>KSe<Ek;9+~<!)Dc_ft&+bw*XO(->|rPX3eE5CiNQkVPRGA?4CBZCB=>nt#n7Z<{{2e>$VtY_U~9BC?Ke_k5(Y*D!n1;2Sq<N>tWzU4d$ktQT+$>;gQN!Wl@s!a*B4Rrx(~xJ?W>KKrz;&5$z?LHoKeH9CJohWudqgsK0R9>cN<PymSyQvk=-M&!7ACN-?MFJ)BQ$oVE<ZA3d1UkC%%bCr1*mH>o6xHgT`7|1eoWj#5lUK0%!oUFaRJVAQA`U@o+qxggBZA{=`AY6HU#9iUgIYJcUFQ2~k3rLBIeEz(5cn0PPiOuA$m@osmk-*A6FRfp}YURISH&bBjOQ-DiMv?3gl-dGIS?6i(BwM>qd4MN)?oEG`U+=fA@vm`^T&&$iCOpgo2H7nOGCWtrf+An+FTyXT@)09i{J&dbgB-u)V~zUvH$r}&PG3g=D`A>#p%B_IkszBGjjj*klD4u4e5gj1W%QW8S*<fTLt$r1to5j|3#-KmP^=kZ%fB3H%Wm@{*H5H+-eKCc(arE47^)EMeZjdzXtIRd^>;SeVqGK7R;eXWrZ3dYb}p=S7tu~9dV7@l>rU*Lo<5&b@0=|?|d^O?0qw$je#+&Bhn#nalKX6yJF?zADdv%{sfWS$$!46z#IT0^xkX3_cS(b#ff(~3Y6=S(rV=~}+N27O?nt`FeO-oxlk_Yk)ehd+UD{W0lhhzQVj*P+XWC9;X8uuNjV>SB5hajfR`cXg%jvge5S*o*$*)|7hCuDa-M3+T=wBfc{%439t~t_wEZPD7vaKOrBxYrQc1TPHw4V71~f23;Lk?wS?&j}c5>A$hANrCq1KHOREcU!Y91O7R(0LXE>dBn<HLg<QGZ5VhlY(ORwyH-=I&OYjDpTG&&=_<BFsn8u7^v}yz<C&x#}goYV^_O`w{!Lu00THCB0g}c`M3TbEx(n?N^JBI-5Nmw-x6E`%anPScBmz!BYdZ#wE>Vm)QYwJGwfL!;9YB3WFf}|KUZLbGt=0za$`#+O=!e-T(+=~)WkdcZQukBVZZCBpn=sL&{gXT66G-RO2T|IqXD10C<SMMnM<n0ZWuO<^t0uRTO;yMiN`L}A`I+<bKN23d<IrW@Tl{M;)hi|HATm~vg3k*leJSu|Bdl3QBaL@4J<q70yufa<7$VfVcAh%4I!cz@mOOA?P^vQsj?OSG~r^>2qidSI1Mur5Hv|f!8aHw$^hp9GwLjhL_ON<xwj<K4vwxo>m1yR=*UKRvkApi!&(%;O9kND;391e&P5x2DJ2S}Ju<B!F%4CN|fYhjF|nC6h;o+P@G4C=9q<eT|?6B3S^kTRc3aDk|dIc(U`b>VB(Oou(C14c&C{!c3i$)Votv*ATnT?S6IRBbUy?zFnRQ%GO_{g#I+QNN}9@jFSMcxYBt-ds-0g9UV%Sw)jct_qO@koEbxYW2S0gelN_yzrlBRWCt6dzcUkKJaCOAVuyGd6_1irwAr^G=o9@5~9}~*fU2^@j%29X(so8xBii=paH~;GfkH%<{d=-9U67RfvySZ#byo6i1?|L{PlYTCyHQ2)JgvK=Z|pHJA_-x`7snncjIYQh5L}IgVSBG0J6YU=9YIN&~c2;lqAT+g|ZeCexiNcFU2`-A?X~unhxE$w19l;#Box~i)UAuxKZJ~GW>g2b9_xB;%~YUuu@ift`YGMf-$I1AmK|#`QE4$Y<UR<jN5N&Q5TkMW6^BMmFnfX;T0BE!vBC7tu?)VEWQv$=CR$~z$h5|IhEna#yr);`PfFCAwA3ny)*S^Qyb`oSM|A5^;t93|Gt-im@Xcq1`mAd0eWCsHNRBEEpwTCann6JeL}f99g_1D+(j~BMcBorj`MPwL#`R=-8$`kp4;k}Q1W&hFC^cseYp~p-|6K@RK{SYuONSkU}4WR3}jTHt;bgq1>|f(@)crjmb#KxT&<a&j1oRGxL<%FEq<}u6EE!g>xaVwa&FB8%djYRnUcuHh`)A){+OiM?xvfJ6ZlkSk+Ri+i@rFas|gh;>G8FPHz430^uBy^va@e&A~2s3l<2|4uOp*I`|HWQqfO#@GE`4pQ?i*|rKC%2vk~7l@y{R(9TpHip=W|ahxa$mqNr;s%kon}F#01+J=wrsSUU6S3VoEDB8pr`i>3ac`hv+9Aep(BEcMlYBNARM@?X77%ze-u?pwP9+w++0<5;y2!S0%E8h;hfPxj9Ra6ZFDE2m0ZQ1B#=k#i|LbjX}MUGVads3ON$&c4^L5<iQr0<kR0hrlOaXrdFnq!pVyZR5$h004LAf)DfnKrLc<9VlF9>^+L31Oagd;lO|f9Sonn)l>!e#rCc}zlJGXNErW5_mgXh1Jtp&e)V`{gmnMQ59PHtcw`u-JwFr7{JV;>M-3Sp=mAXIxV~vI1iv|dQ*FFlS3+@$w-|phhxOqU1E%F~VuMAB-aWfr?lZ4{H&lB0RA}CwpqwehVg6CLQzwpo2w!bkHV^VfUcM;tYJ3{l-n`{zF`{O#On850t$t4&R+ydYFI;`;w)_|iMmXmeP(LmR{JUzw1Vl{43CgINX~zIpU1J|}&eaG|Shv-raMMo_P@bn?vP6_Y^`@koL_8emZNj)#FJJ<zl&-aft2qn@DXR!jZuLCdy@15<2<M53*oxU4B0NhXB=`zCp+GRxC>TUYt@vK2?~TVgebEG<3}H=0SBMV_h@ruzss%;thwTgDBwoM52_(5gx@;0KvH_&x3x!nW5uoAOg}49-MNO}cf>(eXeF|Co)l1@<pb&TVhbx;1Jt_&3#uon^flaGv6uteHsW1gUW>rH`S5>JqHS$t_lGyK=ZX)55p1U8DQ!y^S#HjYfod_=k2ppQoy+OFdMcr@#Wt25W14s%>b<D!~v<GJ$(}WjcOpbjBRnWn7v>;na)n)1)>&+GO%c@3N=?*96M`S{!VWONv4F=0MjmgJg@<p1~Zx=*2DA6VvoHGS1p-<dXUXoN>@Bu&rVvV1Ii#M6kB?E|e0EXw<5tPXkn187KVywlizp}<5XHL*IoEL%|x}w`BIaSh(!A<rk?fL9U)CWSA4De?E922P_)%f0#IR>H!1;HNPjhnk2du%i`2~%w3B5m-m$iuX$8+;^;l*|Y5ztH4DWkv)l&X-+~a$=J}1GI=5(0yHijAU<DenQzv-k<rgEFv8V#s90%pTiIwuO`JKpE<dA%?%A$ylH^`gAQjWc4zp9dd!eIxZpjRvUNX7-}!tZhYVBwZwsHvuO`@y@T?8*MUJtl780CIMGEQx16e(S%55A`6V|qu+uNL+QW%g+56xNRZH*KN@N^0oyLIo=l@NL#2S`bvKD{B>CEmy7|Dav5|5MV<!WNv84&)T=AZ}T3#jfrKOkGmbaLZYz1zEQWPfr}RZ&R9X71e^KA~-!rK^jN=E(Ya1T10fNuB+TPv7}<Sl-AJ7tr#wwCXCF(mQhC3)iBYrUH<oyn>_(W5;-D~3p4mkjX<|wbNf~m{V8Gl+F=CS-<~*1L)C(tHez^w|DTD-g<h>?Qp%8eGc8$pbvv4^LP=5|J?&Hylxj6QuR%;~rw%yQ3|snKb=3g^FKYmFqQv4XipKIf&(~J>ScCkcGubNKko@(#vqVtT_DpmUV2F19-3mYXfkvpCl3*m(ve)Ta;&XAnu5|eEJRnV>A^eo<<YMpmT05Xt5{V$e(&83WqcqWbP|jNM*WgIJIotOphQgtl0;Lz=6wGG6>2Qw}R6xO#g?h$F2xt^msZ77jK@ItdvPmqvB=<fFD(AY}!&!_JcLI<YF&oV(dg1TwYRm(uTw>7n;xR>Do7&YS8~%!x7Law_(ZhMo>`Tvbf%tuwKg~ilH?=@~1;pcFDKp9Aibd3vtH`kXj$(T!a$&WQO=BRhRszq<LDRKso}<#;!x#m>knlB~{@xLg&o>#R=a`*GV)OT!!MA-fT=?;<l4yBttLPMw_t@?pUv}e1&1BM+<I|<i(AnKHmruJ1_P)X}LY_RVb-)E~m(5q+oVvzRkJMouVwg!TMk5)cu{%a?4cO`8yaw&R4I}B)Q=~!<+!Rb3-=;iB_di-_N4GznaZrX(1T*;pD*{1<!J(41-0ldP;*3eO93zFk5CxmlKO!Va4#CClTu1|K*NupH6!E}vin8)%<(vvw8_0@7P(DU<)|YY$(%^#JL9to?O<tpK7ymNMnSCi+<t2WHMz1!ejD8DCY5*(k!(x9mB>H)DQk@ZHP2JStO640kZE}pb5dGO%UCVd<^b#Bn^LpMP<&mDlJNp#gUPO8#tg948GTeU?_%y0}tgLd)F7rg89pi%lAhU*`CG)eHpKz6ymh?UBDe>_UMjv^g<C~6Bv3?Dxx|=!aoQro|Mm|)J0j+egf0K*7j?bApwAm)D+)9g@EU$TSM|_05898B-F+tciC(i6o2R)iXZ4fnD@jfP34!<?st$5+2>}nu~a;iC!yMl>Kb)@OLAQ0Igz}v0$<NCR&FYWXbQcyB@U(b{n7L|dpGn(MdycKC}`kKi5Ag~L)ZYmJcF)D>cVf7l)NO`^8rt}Be?(S^6;Y04U@?022*KK7QG(SVCiwS&PkfM@y(zEsCWxj!i`#&eNMC8V_b<o^*6#I}-aSpzZ3m&4?A5Hi1rwo7^A%ru(WE|%^p_tX0paIopy4wQQbDD%7Gn(AnQw-~xSL{F9-m%AGlUyL2hn#ya5Il_$T>Y3(-vE6?=}vI{G;Gvd=d>hcLp!x62HvfU!tJ|3BhMvE49i#T5gyG#Q<3mV384?Op|2ALUD?jK^Dk-JeJB|v05r;?lqI(~ghth6=dH8n5n+#j6sqIWv7M02Z%|sH+7hVln2+JS3;hWro|80XYqcVuI*GYkj$3*iZPh}<3sneaR%lx9x(c3hg}$+ixq13(6qVraO7H*##SWyBu9g8`>0Y{tQI4fhAdaCCiS)9Nvy4nsN#5+xP+&aBEUe7k+eiKh#1h(;L}p2l&}5u&XZG1fl7Z@6Va)Y#Wi5Wk2rdv`sdM&MYTRL-2oS!TN8m7cc@OL|xji38K;_|s>4$Z8mZpapei7x|R=Z*^)fnvMov(l#7kf(z19sHTvOs1%C(|b94cFrk4gnDmJm<Osr}G2wj&9s}W5@4`Az8nb8_F>o0j05njy|YDBrzyo%Y3!6ii=<Cc-GOi5)W9gS*P~P)=FUf!Z`{Mi!BlN^f<6j2J}~US=9#LG-S(c$7<jz)yE6jRU!Oy+Qi_kfb_DCf6g-`z-LF)sI*9_&2A&vIBTO!H3B*X+r$Sk-bv>3frc@ZDhVxT;{(rvP|dQL*S7OvHv-=T+j785W<e-s+fOkInp4O^Y{vz&pwdOA054lmzOJ#d1+|cWX_3OBwO~l-JOpgD6dFL{8zgR8ThI#AWw5HO1f*gKrH=wQxKjm`zwJX(Z{}lF^?^ucBco1}N+o9e{AI<EW<@uYXR6{H%)JbjR5#@tb{dGf^ra?42EgS8>>rm-XvoWyHqLtz7cB%rti$)bZ6wyUvxualQapl=)*mbRi@LP77bp{r+K73PylfeJ+#u`WZW2}1(9ClVlJU`^eM2kvZvTrvGfhwrtB9kuy>s^r{vi?pN1Tq9rssH6BsI@`<)~XQSzfNP{gO6X%~&a{-QGwbCx_tO@9j*zpzd5b%*+R2&z@y7xd)Ov@ZS&QKrxGpXZvz^s}X7~tE0ncI>Ka#-I_8$oQE`Tp+fPSC6{BTyvonm<#5eGIP{wy&@I^K#|<kudQ%4jv-i#vgSiZt4FjTzo|Q0W?5_8!ef}?Qlr51aE&YJsHabK2#qC)K;iuJmeC3H(D;+_SS8GrM2MVmdA7w7m!suGMvvE(4FT_K_y55iVs-JMrAS>f#Z56jwJyX<UZHNc2_U=`Ox1b^#eYsUt)3pcqY{0<>=93FUe(pgOur~^_d^;*dP}8~{?5@b{8Wj^l>K<e3M|0b3eemzM1XrWNbIFBKnm8$o!aJi#v>NyH|7=|qmQ<alv)=W{%G3ksm7x!9Wn^|Q1a#ooG#|tFmcnlr6YTj0j<>+(DQ`LyO4+HLRTT%nxAmY%uuM**F~?t-lx=vCqV;@!s=Ajlp;eck;^TWff@D16_4W#@^St9w1X+3Wdj}S+1_a98a9*>PfCc6~YJBYhmKg6)OymW}xi|~$7FDhzQo@FJCPoO6MAy5_HQPvY#N10z-;r2)-%03IN5Nqvu6fU5SQmk4;hb<*Ta$!2zGKAS^jeJqwWS5~;db&s2-Zq$ZUV1B4Uk;=&LaCeb3+JNCc}kl3zjn(I7R72>34>)L05y)Qf(B1P}gotCn$(<?su!szp@VTVz+QX6{>*C^ehzpOx39o#-<Dq(Vqax$hYUl>U|LI9YZR!39HlAT7d`YFItw>vJ=u|IlebgdnnZCrX)V?TD)l+FoN1KTZO;3RZQ0WD}iAG-!K;v<?Kknn0SvS1ER%4j+;m)sn@%L(@d0l+((i%UN=afNg3kKwNz}F5|S^g?2Bx9uAZ$BuR?*x#Fm$Pi%9CrQVnXXv&^s&CNc!DszCjQywKCp&MARrE<*sTIHRLOR6+L1ZKjde`T`<r>uw&)uqnz8F|~NJS;m_ib9@wZ#78hAJ&M+NN;q-?5ep*C26{({LOH#D40h?a;}j3kWl(yrtJ-nu<cR;uIdMj?n@vb(0?~s;c~Ck|wIuKz=OmPP$H^upCn)7OwG7H7(c`w;asK2TXU~B-<*+*n*junhmIsOd|Aw65NnAU!^|nXI$xET*+)ev9*Xtms_?G(Dpu$=IHx;bszjX?pa*eC$)7qTUjWMw5J8`6>T~zyfWOZ8wcd!#cyE2wIKfdxDO=<)rk*9b;*K;;Vk`frf3-;bqS*zIXb*kvmFMohTu%v||4P&Juuf1(LNMXtVZ>yi8h8`}mVpDWj7ZWnA>Cm!j3<Y(m1cH8Q|4KMVUPOrD!w!ep@ss94w$g%-XpPadJKUloIzjR4?=hMjZ}%2fM2ytC1L>)R#Dum35xS6CBw1^867|tlpU)W`sR*gZ2N-^EtPgfcbc=Ea4Zs2|i~_iw2zMw>xy~0TV9iWi>|9rT&JfF67g*Uw1N=KzwmN?T(ZSiAKzWSsGJ3%HYcMfc`Nsz08I}Mc?4Ut>;^bgxM6Jx`U&ERpPhuMjmq)>~Sy~?C4bn^y;9|l0lNSAa)`bIAJNbS!Q>69&sWo-8Qft?W<xCVyU|u!mO7<rXtdNm)W;-k2mHL!c==<K+Y1k|bz-je5A8$Tk{N4mEmKJEWoR(4jXwla^YySKZJUYUUXaJ-yk#a$H&hEr>iq5@;Ps(?Ft}Ux{C|BkGf|P6jzu$Rh;F`F9DmwWd=Xev=77F!;@$gbc$F?)!G4^i5p>m}ot-T{{fV`LI$db%Sg8&g0b2K+;tv{JwwG80X&8xdAw0M&5n32h3d-J&rN(hWkgS+m7e$emf6De^Lb@HhRk7mi227ER+9y4#V7-3dGDA!dr+bmIRts(6PsN2ObWpQTfU<*Beghg4_ENt!cMua_g0T2f^cOVTlu#IXl!-Bo66_i(l<B%&kp-LS>P>EAYNX&t8K}cy0u-w@&r0ohRh8y(qCe!rzDI>D^hpe~)%2)*}!5j0m@>ZLw<Jug6_;XMV{rG#&+QNr3qBNKnElMqZ&^?Ioj~`ZAdh(EY-?3)%$Aa#X{1<^>l;!ae5(jVHl#~5%#Gnikllo9k1=5n9g|bldt~pR*k~3Di#*xZr+LY;1ma(Kj@h6V(JUQ{82MvV&AC)Z6+!(z`gcC(MoEe3%hD9_9u1Ybbco5h4{X^CUx7nCLr0=DjPie!std+AfzNSaX2OMkDWGb>cbV)a%rdF<cNStBGlU6<HvRWR^ORAzw-4G{tsjh)%Ji~8xS1*zn_r<=Rp~Jzu4FYwA;woZs)c&}7I8H4L857yItV#iUxgP`nNQxpaLTZWyxAF#xI`X!M)dFbHe+)y1QNkj76mIvy?K-TFXz4dUQP@-ju9o+@KJR7@MLf{+RW+tnc<k8(Xh8qhCZ-&8fXMFIJFM%!ZS(ZQo&1WtUhSZ-7*xcHc;SL7O3QkVcI~zv8gM{<E&7cnP4KiHVU!szXG6?JwjQp6o#n1CS0Qv{(I3$(b=f9r5fZ}n2&Mxvg22*eB~e5|@!3Wja~f%L*1{$es0~01=7VtSPd$N#%AE*W`}nQ>pzf8iG(C9cz)6785r*6IO+#1^EDJ@EyCpVL)y4ZA^Wyd2H(uGx#8-3wH$)9B8kzq11gDk~ag!B$r1K8$Q5Yu}%w0-tHbaHYQ<_j<R0h(%K}GRY(frIr?0Rhn*%HrXiucu~-e(6pzs-jdVQ#g*9_lrtNE@Z<cbeeE?ALX5<HwY~!({2k#fr0Xsj+1x`kFuL*%X0-LqL9is$U22erPO2u%TpL$4!JPs3LXc1h25IdVdc(6z|qMA6+X?Ytb+O+Ku>KD^%cijE#ExzVWOVo1lMuruQMYccTV&k|tV*<a_^rXJNnz!AdmsWSLox1VG4gv;Um%Y3bI9C!sCz*<g5+Wxy5S;aeqI*I7~R3@Qj@;v6{O?)$srTZ#CgI31yTDZn&l9wK<xp#&rUX253>)X0$9TKh4-N8z~!rD6fFvn~PhC8nVYKrt+B_T^YvNA3xx&td?36b68R@T#x-=(+om=h^q$_Mj((<QAoE%$^0rU*iA}?1}*fLgUhi6G$g{gHVbV&DfeR);z*{`Q8I+!~YZ%RWdBfxHZlZwc16eYZoCD8Ud@6BdXZ(>nq5;)4&}ORL9~vBq(S}N2}%KvI=W>V|8Z$S<w~_m>GE+*0ffG#a6-M-9dVrINHNX%rAVvZACcK2oJhcQZO{^6$H=#nj3WaCug%(e1RXh2uLy={yC}sJXSEnqI1#UX*vK{bG5pb+oc`qfLmv1bw+a<)NaH|EVL%h|1ze-%3$4CL4}hRO7elt>?q8g)9m0r&=?ILyh41eakv<u@bsHCw0)lEr*aA{B%UAxi(yQd0UJ~Ak^vQ5Q}kzzBa|Z(Vy!6BV=WT#PjOvjd+SHN_RBNedZ8#2%f%@n?OO>)zza1ivS<^cWQQv*Y5ii!l!?3Ba1VBE)3?-q7aophY|~1&Q@M!EWgoLl0sm7+0YZG7Ff&y)yaBeB*&q(VbpU;XO;T(t^Rq!gL|iE3hrFzhrOjP9ChxRezz*;%(H5@chx9CmVY~jwfg!6K^_?V8H`qtSg!U-_b+Oh|_DAE`Ze|_=k@840f>jK9dI<{dW2AczTS_t?Af2cxsr3_FnYpUzdjND6VWapYKw9@_qUvBUIc6|)$zQ_narZ0`J;DADV`SEHtez|ip^^C-S*p<(5jlEfASQ9{rhC%772er~SZ%!UF<;Hv<AwLkXYsNgTH1jHMCKbDQmnftV7c!LdaHmEeA2J*&H?Cxj(xlzUvFeX>}|8-{3xi7O&dJVbjZ4f03_n+;S%&6aNei$3t;>iO5eo;=meZavUkpKi%RH&xu548$btLDDmXWJY$K4fxIh?9-r8&8h2k1n!qH*sMPp(zE3=>go~I58*qE}G+qxB~KO7n<Dn_>nEiLO6!U3UOt{K(vQ3@4RI+33np}ds*Quoi;YCsCytfhLoQ?F`#9&-C5ByX58AN03;$GCn3{xs8if%ZJo#yze`MKC;#krDr;9`k(~J(m(^-_VZ~f8^cduzF%Qrf3u>zGQ5fER1ZYXC%6*3+b|t`k=p|^)DwcqWc9b998`tCo=-nUqJl<`0^K|(M9ANC*G05AT04Kwz+)sg`1R>jR&U~V(p`mMPVtL;+aB3DC=Z8f~A23Z9eZsn3xwp?;YyP)4L;WbivtHI@VEN3&U5+$;|E%xS%<n39vEg7*pyoZ+MwxuWR|VTKeVDHRkXjivqP)Y}m~R$FV8_Wyxw$6AJp!R6>5beY;CWuyDI_FU{Cd7Fs&p)$9@2{MqeEq^xzS?!6U>xyp;#J)R4SzJKoo#bD07bK&GCC_sYlvSmlRcS*kN>6&<7)J$;IaMV)F2&g3mA*-Gq$$BryJSc9w7_rE7M%w<hUU;&E-38wRAdce7Qi>9Bf>v*c4d)`eO>44?zpUq9?mY_kAlbI+Ybrn6$I{DX541}1=JTKFIO!b<4S%@r;ts}(_34)sGoS$1Q@~sV+m$2mMfey_E}OZ2(^aSTe;{6;NdwgOQQlAUeHK>jTOtD)`JeH-Fqtv?-MfV4ce@1OiqxCOJ@0Jn_$!Smr86BRbcFYAIP`F&;@5CQLQ=%S;V{Vi&NXo6K}RO+94v1WO~|Dq&A(26ARO(8@PvxsxjhWqT%>Ah@RLR#mhe9=^L~P}#%LQvhBUL9EJ=n#0x}<;Q5tu-7e^2?p3k0fjJs8WVUcD9bq!`(9cL`df(i0+sbLt>{tK?VxZ}~-nUwt_he;t8^Hu`@8G;)o@O-D{x74&eGtuTB_f>#1;I`leM)FMyS}Ot){S1VE!Q#GZ@fH_0WY-v;uMavY*5^SLa!@xQ0P~)|lTa8LLBpCo>?v1Eap=Mj{9E*QudCGj7lJkEj~o%VL`yKTzNMJR#i@r;zpM2}uwY7Yz7P(l;$DIeL{YQ|@qf%cOe##tD(EYJPA%dW>gD7@snRg#vRO78j><>J8n&v<rcgtJ7}jZW3&j<PmV;W|zHIT+tXv2bF)oeA$W{Ze(9v&MSaZ$iOOB5<n~LRbRU9G>Zg%B@WAlK<NrcC#^cZeAM_Q4h<;4>&hY1B%AhK)}OE}{hxvb8!y?tu%AM&1K_WCAQC@r)gGR-_Ryt0qg7r8iFFZqS|?7l>OJ{Y@N{%b;Ub5r^f0kL$9`2IVgi$K@-1?oWj^IeJ@D`t+8+2TisMO1%@iARn}$9sIQcjgdHnbzZTj#?({7NlHvberFkG)Og7R^vz<YhA0C#rvnRWRr&=07ZvRC_*frd#2G#%}a|`<yO#>9cFF$JE)R2hNqM&JwH+MRWOz!FF|RD*`Z@X`nShME&K`4v`_st@uD9o9|<ceS+*r?0T8w2N24@!n3$;xG-?vIdEP$){!7l#GFO61p@=C`Pq%a_>s_&B$cRnK-<aX)mxz4>irXaaug<N9i3bib>YhxP+Fs-wX;6jh?Vs*Qyg5dD`E>xVsds!W*>Wn~0%r+kI0&dp=RkI<9zdQ3J_Ms0zn7@}$j`u!6aBD~8DU}@9oq|Tu|8f&5j_B;NMW#XsAVDs)r-$?5Bf9)T$LctaBPMB@K$=evfWnk1dDPqV6H7zpn@5Lm@~Jwjc$cZ$BzSeu2F^7QNz5XC^G#){*k-9sH!8gf=_l7jZaa;x8<v9Ur~^}wL^czJ*+c=d`2$C27itPQ0~Iz_a4_Ebj#dWmgo^vE4=f&(5|OO3O%?eB74hI5HEiKInxp$y@pyE@um$<s<#wvBMW96QhrFTmx^p41q&Lc{HCx>zzzC;YkYR(64f;LoM<1U>3~d*|1ZVonB}}42tTmtRM-zQa!<HNjpgdFtn6?-#%+JC$h48!-Cc+&X1!wxTD#r*;WqL`RM?aoL!Q}|%jXhO<tX2FuS)Ie+SNx>NCO`<Dmf&y#J8%WYXBQmCtHd#3e$(&q+35RgO}*Ld^^EC5YRc|^S)N>y8wWtQZ|w+`o}P&+AdPU{e}!<IWS5H2ECm23_K{nO-X?yy&d4`ulc4O{}4QZs|RlgOvA+N`1Rjbd|gJe7^o`nwHB1$gK0CGkF!$SbhwcVfe#a&uf1X8m+{XusU{w|O**gv_5i475^_Vp#Fv>Np_VaS86N3+*Ny8w`lXQ2JU=>~xcn->y@4#lrDcXC#J2g8S%A)&j+S!VW6wHK*<0nD$_M<!mzgi2)bbm%v#zG63}1<}L0n0xsw6WY73YG-F?b4597PU}e%vYTRKzS_Cz+M{!^XI2yWdx__nKHdzfRVBJe!5oVUaqifOl)Ey#wv5JbCthlnha|I~zUpMpn(Z<FAZuoA0_@V+cdsT__kqvzEYlgH^V!I5d2DqAP!vd_Jng{&)+6?S7&-fKfZ&3#dk0{GZAC(R+8^Iyd_3%Hbr@fdAa|(|z2G)BZ9@@FJC{1S#0u8J6ss3$B&dq$DuEcMNx}J1QHfaz9Dk|3O>OHbAe`T;|fL2UgF3PQTkNGqeqVdVP()yv{=<$QKSM$ku0S{{}d&#VY*J3spLBdUP?hFPPS2h_4Vcl@(gzcZZu9VGX_{=N?1*dbrZ}XXq1q%yFa{YL=(f<Kc>i;&L<;qnA<>9xoM-8C9LZDH@Y3tnmlSRqY^arB}Qya@qi%buV#_{!lXnqHIr7Xq*t}nv~7qGa!!3d6lKq%<H;oU^rf~o(5<DERZTbLU1~Zg2zepk@S$jNgv0j_xN4Zejqwqcx2<rzebNp;HZ5sfzgV`)+js<$T0)Rs=>E$+uUjEKSMZs_gV$YcVai_ziMj$-MddUkw@<IhQ2bSFiO;~WQi*h!?!}^877~vK=0HMH|R<dK5F3Avt%eqqYUGSzMyzvjNc$u{ih``?Hzvevk+YJyLr-1ZmKHyQcQD*T&Py$j616Gh%0ggNL5-ag8&)jTl&4bO89S;iBK2r>4X}1wrs}U!0<WDDIhM@Y_3VWMrAba6^M+JEb&$`eT2;^HDOu?jpK;@NQ27L>cr<xo>biiic2@y(46`6j6uMbzCH9^dDNBsAdd^FCp;3%IhD*5u1e7X4E{*$I>~=~=0_1uDJMQzRM^W{`=8xHLZ4MLPt<yZ{&yM%MSGI!HnXEmqcUdu+sz2_PAwrzCVA7lGc~DbV%sbh<r|1M+JmByqo*BX)j)(}O5=+Dane!M9Y(13L&{p+vpsO3r>L)7pcSmNql>UE?-G1Th8uTH<iHeFxIu%Lazf67TWbqW6x@^yTqeWltYkn9gG28Wf3cCGDD~mCkU-YJ$BKLHP)|?2>`Pi868`COZ=vUXfY{IL<mNgAf%TGZh#exWnX#QJ-}3wjX=Xa22vq*dVncv!^*ztb%JuLXIOs#jJ~#Ofb?2}OQ4>JN(<~;WSBEufA)e&ETx750jQUK)n(4}ha^isd+z0HT6`?ww&i+f>P6WiH6gseS^K79a>z&)3G2mU+koVlXUn;zvZ`S5|yv^)(VPg3_i#z??6(acO=v%K+^KW-*?4k{xvrxV%I|hw&$jJ6E<b$OoON36!-}&V7IWtA!5@J}EFOhU=zlp=ess>3u1K$lo0U0niRleaiqgcC<PjbOtycvPj`F`+o17C{>$mLmc*Gc~=g*j1*F@>3D8QrMPJvE!5WmzX@4Rm>Q)BUXxq36DJG!^~x4{Fta0ICG0e?)B9<~8(DPsF(w9aUM{!^GU1l4O~u`w$&;d@c^YG;0V{L7si}I<sF*@k(UGIO4nZc8uvl{@Pp8bFb5H@T$3yJttk)(!VHa<z%cwBx}N!07DKDbD@@TiST&k3Ns@I_Xd7s%=Vn;3d5>lL{FCWF&vUs#<X!{9;hveb1rkiTfnt`v61m@SGu6tVz1*~@0gutU!;Q*=>0N<$YeKsLZyKwR54Is*rN;Nj)730GJjO(?e6r2q3?F4zS*7Aso=+_&gB&fX{^nuMXx&ZZJuG&-oH%G#v9EhVR{+>1qD77lY9-pK7D*;yGw{|SRLXN3LV&^RaZFNBtv7eY!CXkXiyThfej=+7hYS1Y*Ofg%brpj$3>)66Ci$4O3{b;?6PUDhOxj8DPc;A|LPh+SO-^eT+_sXnbRIDrkxO?0}xSB`g$7X1>OfB#-*k1{r}#HR)h`bEml{z2?8BbnF!7_#(Qjsn{z&Ee!O1)hu5)C#3pHc+7@zl+xN78Q816QZXmhI3lS&z<_fZaf6-0AE3Flt`(@xOI==(fd{f{)H>YH<>^gHyHTsw;q@HG|b~shR$lo@e5%VZE{F~J9#XL0@&QyyigCa}@GjRB55?{H*w%_^#R>AK)OyNf%g9y29Bg$9e1?RLOc-A2g7nyLhOkiF!q$WVWH?~b79NLPmdO|%Mc&G<c=kpZ7mAr(r>)qNjwh0PHpVVJ;@b47Dzi}xVAjNe?YN9a2k1|dU^J{x9#uNnHRi(|N=(N_9RK+_Bd;g51TB6#p&-2bQydf?1bubLRE9nYtE7;#SMO1zWZd*`P!94_@FE7#q9YWV<ak@e~@}Tl>P%D^Np_M`Jlf;lwZ)?lLFmFYzyw{UA@{$s3uNaFs<qebf#83D$4zl>)W)y2P0CYDq<ltgYUUI}wxBGVMS-0WnU3nt-o_#=M8`BO$o!VE6eJK8AG${oyb{MsP4z;@*2o)-ln%kg+042iOHxbew8qEoZ%u+zh&y03VLOaMBQpB@fU0r<625|5q>Z5WyWtjPs3T$y~A39GjqLe}Ij4~a$JoHEy2>j%0BByX3C9NpWXy9+<PWRB(80M9=nQF<C5^W8gO**9XhtZP%yk8WQuoU}0B7X=(P>^CQLFt`{T@td%!i8D0IM+cd)jJQcta4UW4xF~C2o008D`enm6t`_6S2wk4gl}gv0sfPOmD|)x)H(A^7wtpaUQ0Wm8<)S(5T-JE*QY{mfG6g8I>8W)Qz02aJV>Z?8j|H*_k-o(%fN-iLy?ETt{NCU=WnJckedz(xUpgb|N99Rw>sA+uEfeJ)!D6WYxMa;fgA=~wm_)p%DT#-o6<}cQ;?{zf5NV?U$Jm<?${?uliJ!}Q4MLgk2>`Tr<(J;6P%#)eoNx~73X9}0wRJS{-VE9)R!sa8{;r{LuZudz0aqXRfp%r3dCTC1Dbs~qBK&Pw2VQB4=Lua-Q|S}cpZ5g=3Kv<Q;C3%zY3dee<Q<IcU$|csV?A2S`W1UuW2oNAQswV+r&?nz`yfj7t@ckn?Jhq`0h<v;NCg3d4uW|1eRR3q?q2=5|aR!$f-PFqt9ZXIj|)19PN2t1Ej!4FlNH-R?LLkGa}?{VaK-Z<e5KY^U5v&#3Z^qpYF8asj5;gau2jRZ+wwia!EAOb$NG-hOnk|TcTtnzvFTyRaNSa@ga^=+K-(<YBEmC0UbqDh5s){6@i3vhbao<d1v#+eV-!PTFK$*YnJ{2EYg3xff+ddzx<Vy{OTog9F-0mr4RDu9`%BON({1b)(CxFd_CmZF+r3JKC$?kF#o&bUwk;ik_T!8Jw`*TU3Js7nMlc1C=N8}QeOg8l2p|!etW@ZkkmRP{kLlJN%ObYSUi$ccNijmIRDp;rRQ#idxYYqcNTZbw)JS$ji{uiTWz8a4hrbR;EkR}oB+Ab)Ha1e_=@-y`aV!MzzL^Hp3tw0q8VO^lAa@_hA0SI*o|zYU!za4_QQB{G_^+BAh{2A;n}fP>clTe9H7gTTEBLsgzAHI8gl!pDUI!PUhv%Sm<O`4(4+i_a)r`FqMh0zHekLCND}|fTE7F;>U1DnBC*CKbzKfNNUX)JBe_UoRjd^8D{&>P|7vtq1vr8c&pmW|ukJM-e2l?29Va1!W`HIWHHr}>p{-aN2!el#04~H@H?l{f0OQ8CfMb>i12IhC>d*CCG8QFtk&b*Sm}FhRSk&3CC&@rrinbuat9%{qi{scm&aSBSi!wi<j_hfA@zCjs<26i=Xs!A((Q)l<A(^<ikmoo`o&p#+yfx-b!1@3v>{4%sO#C~^(9@&6MyW~tv^|~+#pP*J{LL_%uMHG^u+CnH`H3F?7@P;->NRC;!cA?rlc&B8zNWk!%^B+YDrN3lXHT2gJ>psWN0crAZ?X<Q$k+VCV#<B2b3DQA=RzCy7_bB@^XgWVH>TB0E};5lL&I(4kQ@GLN#qm_d0<HXsQDea!5GQI^>(|vd;~9#{!#~MIz*531Kjf@fV(mO+pIzcfDoSi!iL99e=i%0V!af8dsWly)0c+n@VqlfLm~#BK(7zaG^9({YHl9;(~yo)4$FD>a#DW&*%3JbOoA@(6)e)XXWUW&Di4Z>Qijk4%gs#R?ei$2Q?DB4&#!nY)={Eycle_3NvanAOUB32lB6Oc^qNdAgQDA|L^hU33dU=^pcT!j4}`*N(jSmX@8A~TrE<`jfsbc5>7YZH%}oR)AY%z(JMH=^6aeT=7p+5G*gWF)qD@p_xN32{Y?E+1Td=%-^R$(Fu<voWYNAjQb7<~=1}rLW0yV4<7Bw8tPbYJy<aKPTvA}A4lwlIVnxY{?&=l;2yD$<Z3?r?n4de06a|wxj6pit&C^Wl)mslr%la!aNAr>I9{ld~d3g6VU9BHZ~_W#ID5N^`NhzY7<5s|}9!Dz#!cqCzY)E}aay6KeYOS2<HJ$%qkYw5Ln4D%8Xu4GB%!WXd$lJ4a!$5d%DMOguoeVkFX{_@MLqm<C6UU&P2=BK@y2|tNYBvVHX$vcOcSf9GWH3BHX(fO5q8qZ#Rp?+jw>$C=NX6!kY${|k7&_pzoRFP>%i%IDDCpslug%4zMYM^E*>D~%fr1d=2x<`zEtCm>)JiN6`3<<y3u6}Gb1$Qkze90o{&PLvF_NxfJ*WxXtyB}4kr<*O!ub3t|tiXFOxm<xX%+&nG8poImpN>(?Jktypg?dE{+_^QD2*5c%QF_)>McTU&H0T-+X%(PDM@wc!(ys$!>`}Yq_SoQ38x_?_Vo1q$A#%%7qEY0q)W+#jSiGBDJQyJZm$I@iv_dDDzU8Po2;FB8l&or?R+=q>9S-osY6g=b(7bK1cZlUXi9>RhWH~?Roc0`@u8r}FllG~RXuB<VBWx0x9Z3Q;c-~OsvSOoj_%!hVZxY3Sa|mhJ1jpbI)dL^a4)n$xi^s^*!J?tYkQl_*bv9IXpuyVxK%Vd{zM?t=K{@h8Qc{MsfjH-RkU%ZYsJ|p1Gnh{b=S}@R+I<WhI-biB_`Vx0)Sy05T@-!zU`4}xjq3b2Qr$mr1BMeo<%P1(E7rN8liMMm-wRk-mL~RvxAp!Pmi-ViR`Y;4<tbRcz5_Rxd`90ED}uHzy-2M;mhZPMP>WgY*uxo2NQ0Z6{qrT?QQqAo$Sf^dZs{b1I*VKn<Xyd{jqvHk&}}#lPUGnugr|~J9T?Zm_O7#H7*uM)-aU0(FQvm~4Bb;DKv;%!pgrcyi~<$uvCVG<oX{B7e1Q$CtgPRA7OsKe2+0CJ$JG9ce{D^my|Xel={385>S^Nf17Ky_7goY!J9^DLY-MRW-{gdweQ{BYL~2^*X=pZizJT<)9DJnh)o^^ST8F|YU6fu3p8xqAb`aFsNN{;LSh|fd$sUjWe^~+YWHpTdQq~5^;|f{%hEdh5#9WkLqiaBCgg&8BRrp8Ifp9RSa6gEW3hdo{&@>|$KuG52e=k!`V5!6?=J^o{#5!P2Gk%;(e0s2t|G)`AotiIB>CVALdD9l(!e?@cRfJa=C7<(F{R=EgSM4d8+30boGlyB_PRvcV<&gyCE_`<p!0ag5<2`|s7ZDi8e)AS!R#G0|_1Ksn2Jh2_kL>qNa4DjSZi2f&V|A%$aLthhLeW~FeEAX(xihceynlL#TE|=IB6?U>N86xalf@awO3S44OZBPHiT&{>)5eUrQE<j(6S0yK8XMMomeDi6vfggS?H|Rp4nBd=*>K~gy9dY?I87N8W5?p0t!j^v>to~jHa2|-j<ZUkB<winTfv`lGJiUJhJMQn?z>dJKPzSYNy4Ksc^ehjsJ4~$J}DeAxaJSh?0n_Dc1E-<@w-V2n^Nx$JTw95gU{==dQt)M8z(J#REt`<*!JDn1pRra9+Qx*m}qB?x_*|0xG6^UPkfmBgy3-H_17A>=OpyLlM}<biv19mVr_-bhoaJtMDIkY3S@D=ZtAfoc|d_)Z97t}q^z%;XakYn%eQA(pbOGC^bWYeyEcSauBjNBPTr`!)5{kvLA_`NrA%xW$>FT)E$86vF5p@PfJII<klY{v<N+>n$DkFc+07)1$ujmt+qqw4qu=>-ADdscGZAp~inmo#;mZsigLy{v7}y?l7U@JjvSPp&iT(?oKC^P9oE;Na>aexJESPr@?@c~}*-6{}u2A$!!J`ztJ2+HGY1Hyhcv*@7kUYV8ub}TfF<CaDRiQGld}k2F%Rv~eoKElE?x1ufawbP>h3uaj!#!n9#Yk}A(%t}DX@#F4gG7UCz<Fg9i)Ku$C;&9wA_#+{b(bU?iU1|r@gkw?ZniVnuq~PgG^b=muvsJ?hrY?i-!RQ)&V5tB$E(8S#Rh~`S$#U(@aX?5@Z;hK7AvE`<Mq?C=BN&hd7t<@@w<cPq>&L}wVZ6(?!Wl1&x|d0ZR5h)s!Y+(IvBlWM8Lx7q(bB?w+=Cp$!wzsYL)srX3MPTu6ax;wCxO7x8!Zc<I<}7=8Z{<)A!fIMzUbYU=cUX(KNeurSW2o1NW0bvxc6vjB<^DLQt1rh}|y$IX=+oTsA<(FO>NLIgm=f0BzJAH_<Pg*3zs$zrav15y>bH*4!LDwXG|gRT4v6OHLrd@q>)3N)pqHBBe_9p^6H&zVro3E0I(?eg1-2sf0fKU{gE%8H)g3&?g#uM!CFl5_W)z+UT@jz0Za=-zniLDncu5P9~^c$fFy-Uxa>5`7AbMl^P}jU4#YnZVT<*%zIDTL{`x5KR5x5zE>fFJgWiGGy=*Ha-p}hK#f=^-jIU!DgJrX_|L5*JqbdBQle03F+JS(KUDV)Q`I*|*+aR0=xNh>1f@}uE(0z~h0>b8?13x)K2k|2k?{d~<K=cxW>kyjDBXO2iiBve1@Z>Y<g!79Np!|P9G-={_;Sz@7i*#H$1)=D-wk#N46y7&YoW+^6A^BThY`VPb(-we2?|i9J_<jjlE+6x&7n?CT~0{DAMFets8Aakz(e_OaC5Wh!nkE;9^yU9Q27`&X^CiNxu_WPDJ`>Ij0oHI{@kC0d}6v_M#XL*iY+ag^6bRO7eTSgz9%CT7I!ie?}~C7HZw8SQ1-c*3rpAbrD&Tr7y7l|j<x$c$7EqK2hE!IZs}}vF6#+y1-Tu`KZn-n`o*DS%sVqwJ9!G4W(l})KY#CaKhIq+AYtrhsDnk(g|$i~%wvmeX6gm1D&piIyA%{A5ZiEy(a!b9fwU3Ts(YN@k`NZiKQ=0!+n)eVHd|nVP;ee~$C_|6Vz06LaFd*7D4+Y>hFiUBTh`Dz@tcxHJC6y402KsNN@tQNS@{En0JBW+ep>Q(>H<+{>cT#mm15W*A`*Z1dY*SZY`KJX)khMCMSUKc#Sz39DLo13f=lsudxXWT@@x+vg_Y$f@eCXpUyMgic_Eni&x4n7jGYx`LYQns|K@~q_;Y3)cc?}f&r<O+Ux43rx}L!~2RnRD#kIbd@xpz6tTaK<Fmu}?gE@_jobko@*@zA5DipEOX4@3x4!8PXh+t#*D<E8m*a$V{A=E9sl>kMXXe;9L(e_-3a%t8A$KoL_wO*L0Utt0jB{mB=k5wy+)kfMY5zfuss_C~0`x|SPRLOVJqQ{h&p1QMawvfu(*dURlQ`g8i!pq0>(fhhb0Nc<VefWN(5!2O>n`ix&smQfu<lPZTazKfh|M(h$1J-lTw|o9qw^!w=4n(iOx(s1)(H^d#V{q{Tko=*^x-R7wXPB>`4r?tutD{M>K3&{Ir$5d0P13^?z0U?CUm(%16QkA6($ZsnzPb9D`kvA#!C#hnLM_36uS!QC;0<1(r_h7kR#3ynz(_i{+yr=`*UA^PV_ENiQcIVJx5aI6&3oa8eqIaP06C6^QV^l#V>rvow@Pv|Bkl$R+>b+i5h{+;4RrV?#QpJpLNi5?)3SRvI-3bLs!>E7A^A575QN*Bt{Qo1m}R;aRb8;z_tqMpm6C<!Bv;(M1hY;}kWpTVvL@i`zU1&E>J&|}8L&M67q_j)?8pp>nrEqFwtIq{c%nxelZGwhL}>U3_m7?HM-lGI!Cln7;OfpHhrzM2!MWF9N3SU83Qg7K#m!W3Y>cfsseRwIJFKz98_<Xy1q}P(B^PXDy0F_;HJt{o6@^z0ktBS3tUX8J6b{f;9vP7amOoq_9$Q)tQAOd#xf?ao2!Mq)e1t(PgmbB+9}k9maAAf?Ns9|kFqxzUGkoWp#L%P~ScXk2g_vHs5Yq+tqU6zF5@aOpTu$hV6+bFFZU^EEgUUQ8>c=hS{ersi<XF%F)IG-@rG|*@pzydf($zk7+AF3OBHhHHV~}8iZQ`0&Tj8x@5&nt9ggb=aZrM*H>LqA_b5%QV8~t-+yNT^r<E+WbLA4^NpzK|Q#rknT3|K(qsRFSvLDk{q*omFdz(AS)RmAY59mC0Oik)5f3xOk&+_iK0eGwcR#b7i`vSZ<gNMsj!5PDN~BloY9+=fSr@g${WBSd(JSAMB9a0Tj0z-ATTE^ZnJk^i8`-L%B-#n>W*@f5;&k1z>g?W-H0U_6=V!bn7TXeI`a{10w!zu_V|?{EQ&R=Uk|E-lV@_Cs9@aK^&>AxDS_!{#>MI(m6$e=%DDtcD?p30z^hDn`Ics76@XBBQzrX!^=b+6QwF%yPa21yuF{8tTSjR02N)og}2Q@ks<(1)qLMdgh#jUM!_`o2xvbJEn3B?g#t@wnw?|)kr9Y$`_vQ6C+06z93(oq1l(y`t{$(t2bVTGXNXAu<(Wh8GC_d$@z$%6xF|9{$M|#hnNs3683m1#-8Y;+)1=mL}0DuANNv15(yzEXjX!<rbwAgZ!p^yuP$Oomw%Fsg@x?K4---RBV|e#^P}s%augD~+$;2|-`mZtgvEklVO9sbr<~|hUhSrb3i-XfIwEdp7R)hb0@O+IrC#~zxvB)<`WT=c`99sq`HRB0Xz&+eq4Pf6X?FgS_{3vB?ZtKnix76M?C>if90L^c0tdsM@V(ZniYx}OSVD21TN(7AMXbY63#r@~jMk)rkF(J|ks|gX#fPsPG>B>y3uBSw&x7pn#>}1txZLW=SQW>9{Amb~3wn%QSNu5cwO4zFbW5&TKRkTQDl|IcW87WaO{Pf+R;?|;s^r|F82wa_(eq#b7}NOe+}E)K7;;ct<OggZ_z1wk%YemlkZgUbfw}NE9-VRwap6{y?zdk)lzBnpmn0$8m{+zLLU6RwSr{~Gb)sc-j$=ufP@1I#5{7yrbj~0bfYmUgdI{Dk%JT&7!mMyCC){!b;r)!*3d+pQn|$<-xeH_&&5=mUyUv@S8CRDe>K$<BkCBGWqopl%e(+K^pw6Z_hq%EveM#DLG%$;ggnm(nR-69Sme%XOj*)<;(~@+pW*<5W`hsMh`^MzkM0Byj$C4Lch6j>NGnnP0xtq|twtCi4kAYJcR2m=_F<{ohtNtAr)<B`{);PZccP-U_D^Jo%gL&B41w>r}`fc<TK+sfC8vtLj5|Tnf7P2IT;-7S!xTi&eK^o%MC}D{GW5fS~aLZJP_l7`y)lr^ScK4>GmW<(JN*VCQL)^o}0ZIW}0ZIX0Kj-z14AcHTCV_!>s^3xxmuLx7lFFIj6B@&QeM^G5QVE0;o|05TVki9)J*gzu1`H}f_rT;Ytt5V8OWu+=)v7e-wHBL@=1hW>*yP{pV0l5AP+9tu$=wo*OWeuBn3nW9aU55|m!$P^y<Xc2<z;r#bQ9~8#ODP+!H>P<e!^l>jhW@JR#qx>@X_i4qPgtVmej_bHa1#wugSN0G;my6BUj+AG+N6LuOD)+5V{4n<x$Islp6~uq~4HMx#IP60-ftVb*pL2AzcLu(e+%e4z>vB^no&l%pbv0ia_`Ivem+=39o#Yi>Xma4#kRN-BKYMx6~#AL0xZ4q>CpgW1srt)}3_MRT?vO*)SAQJ{?~v5C-UzX==$j<3_nCV+S=YCKORnyla{AJD?ES=C#*ym4-f+PygFa6DwvkCs@Q!2N=AgFKWkKDV0@d0r~sDPEN`fIru*JH5gi^P<5?RN-R0rkFkuVQ!lmKR%vb6>h<$$IUG!zo85{>os(U;{um6Us8kSO0>wPjr>IOFN@aSKDT}mbQDY;EQ51P1ee>n4M2Ifoqvvh-PG#fOMSU8VQKtf6VUytoM^u7`hX+7wQKc|!WL+bZ(~rt#*w9($%f&_n(4xC>cu3IrQ#+g4tgtu?=otZEfQ#pO`_|<)g62ni=vXrVL~I+2$&q2Ikde5dLW53=V)UHg`5HJP`By$%WAd?mpZ{d^tVKH`R=Cd)wo(i_V%(sx?vH_{6Xm?vv6&s2D(cV!WcCKMusE-$pNtBfo9;#C^~_9PP{ll#ty{LqJ_MOn*)hz$%$*Zwk%I_>$Vbn-{MJgyYFY!(F5-`OBjQB&ObnSIvJN8b(r>@mI=0@2sa)v|)ay=ni5#BzI@<%KPK`g_AinybSAJY><=owpedJ{eB=UnU-VB=)uSWYoSjR*a6;!J<97(N&vgre9o%n)AE}42RFt3;Ak}a${)PWUMi%CfV7?Q3NP=A^7oHnOuN+iUT0|-blbulIw5|@?Eu4C`ztYX}OrplXn@6%qwcsYTEVq!vI!32)V&Hg`)kMS0hjptLBsq6Z6sxVh_Zb8tUS}X$ERG(EPdBeH{pXbl(R7r3$eRe$V*WwTJ>5TaDC69`Wz53Vq_Eqe~vhnq6v8dijXFgTTsFYcW<;z>`rh)!b`J0G3GjRB4y`Sn#>rzggp0@9^V`J)bhNniQ+zW-C9eZ!PoGvdr(oPY6+e5G2SS~FXr_Z5>3BNQZW{9et_i;vObb@e6xmq1lxrz`2+n7CmniM?KS{@>L!+?RTS1J(w{?ZgWJwyR2mIn`Ft5!K?1VT+>8}ll!^0SfDv5c@lcllARP#T5GpqxMLQt-+!7<9FPPIcQScXuZ^#r#BSe+ac&Sy(KYxzHTlkoz*jez5|yT3S~yb;EYKxjQINVC7It)tWSKQ05WH<@O_@%F*R6DZ&B@p`Smi24xm0`;>Erph~+@ArPg#AgMD7)HNbtaPz2NC}n;qMZVywHLYbHg+8yR@_{2Cp<)-yC2&L~Ppg+lMiJV6hS`FP>Om<{OKGNlE*A_!m<1?9tlThGYdO@x7*{M;W_9;o?mUvxK@{pVf>nf-yPi;uYS{uqg-$K77MP1B^Gk!!O?aBttyb$5VZ;`e{8+1(yvh)QSh{n5aj9Kwe%lzA7N-x&*bsF}b@Fz(>rCB?b@!meVK5b}g}TenT^|7hcZw_icdzYKx~<PZ=9}}Vv|1N$00MI$02CA$4#~tqp-?1+APnhy6d?)JjL<|TAuBLR5fNel5`c_>0ssI306+i$zWtzJn5CT+&WA&a>_FVPGmOqW%X|B1PkaQxsC1&Yu)5pE+dpd-1z}d6dlK)j>Ulj8MNZEM0Fc-wX}{?Ea=KmeX%o@w&pq7k*UWOk&~i`%sT##qEAImHuz$F@1TtLf{@rfi;3CzA)$6Ce@j7Dt?#(MdCcFV4syt@JGy;PNtpx4|B%tfJ!BmrHeL<7c*1hdQt-k#hO_<>v9u_UA%i*%t;ux3*0Z8a}`L#DWy@Rj-f>fFF>h8=K2m0E(UQnF@?<=R>m)P;U0D^sm$f!&@!Y8bs@iYA@nz9Y^@C^}=+C%*k)};BkMnqB+=FXJTs;ze;hxz)k$ee<tGYR)`^^Ilx{cNteiuk7ZCR`!(l6ovi;vwZ6H?7@EH^h%4zW&t2{rWhRB;>|_<yQG@E3m0U9S740=c#LhcW|lLB%eKw4;A%>rn-6<-mqySfD(W^_S7Jf+s1<K0Q)yLaj%r8SRLN|BofZIG3k!hnL$^Knp<Pgfwo%|gGR2oaxYPrmQ;yKX_F$@-6wsqE9o-$f?#uSYKU#?9)aZKoo1i}H-PbN<3+u^k;2^pJ(JbN1^c5RyUc@CNEgGEm#1hHu5qAg<52sbft>oYqa65O!tQ1hRp?Krdbshlg{%OsCR*F}3xmz9o(>2v%30<Fg$tCJL))Okp9hDk7aZ3e`e&RFVrW7y8k$W>j#K&^>=qa$%+Vx>sydhyj6yw=L;?<*y*V7h2^P@#Pg$745!w7;JzzMPNH-uaOtJ#&aIAluEfNk3h!c>iUAr+;|2g5Tu<~7Rr_en>JW52mxPc-Ofzt9>@kwy_lvW15d@a)?$m;X(8nOYCyaxUWOI#v9=pQY-!WxB2eA=Ys(7-%vBGZzTY?->~x0}cgpp$&$fuzqjwok_gC=TR`BEO4g3%dyHnq*vd1uR8{%tINa_e>^@J5G-zV*FMhH*&4YCs)gJ@qb(ypD+PUX-3`*0GnrOx88r2g3wIQ2Q(QtGN%xdds@CwAaAS0KLwL@c2L@S{d{C!C87S-aiv<B)TA*!kT6(>so6v@m#L+k^=p_y#1&6fi$r!D7P3^b@ch0W%#lD5Ss?fvk_Z0zQD9B#=Z*dNn;Yl49L)xR?Js{2l>U>!`2Ls61i;L-cRq_%=lLKrTH}4J`>zaN7M}gOQV^@OjwOrUkEuLhDl5YY-aJAsKir*8CzZGA=qsd|GyQc)Q3U~VJHb@Sg9}<OJ)nFt?W5-RfQajp$pCe$otoed^u1ZNqv3N0M9kReaxqS8w`y}Y*jNf5ZoA5~h<cQ1m<s^>I$?`(P6XhQ*YCVcP?~1o_sFRE-yOItlnf-~F*ZE90)IzILEVtTSq8*nTG`c^TP+va61A0A;0vh2EkxnwGRAcg^;eY<*InD#PUb&v7jnLN2-pajZ|ZX$wGs$Xajfq#7Ui0>TpIB)1;R^ajIss|jY}RfJT)@FLw13jJ<vlpzkc;mZi7qVc1K1M!M?ED8t|NBU~_toC9-avCLWcj9NgQ%AkHrHZiRMU|MnE^j)D%<23Yi3HlLD{!6D_ZAZl<^lC^J?WCO<5lqBkh{C9a!_3_xAIa@nQQ|iWkv;j2lqAk3Ht6?u}3KY%B0)1OmV>X<)aD{^#K<N*A0L0carAdzsQZ=7CO4!n4Z2)5|D?VsK=Qcb$pQ|PYJM*iblbbm_tA!F|7AZW@5HF7A0sXHfwl|jiC!@4N@(DI)-;zRUUtMzaINN6uDXBnDS>O!NT~l7rw&X1JUakGhg>@_ySk)&%<_>F^|E72=OgOeJa7k}fHC!U1JBmW;Tf%Dg6D_{iHa~P?y{^bLFcLMLMAUB|fZp>vhp@)t>54y?$;a}1^Hh0S*6N!(z!i(LQcrILs}xZongiFsAz}#6X^ZQri(cs_F_6S>%-ccxaLBR%Ld)6fO(G)fq8j`Be_z%K)U%6~FO}2_i#BX<>>|-&GC$!XImk;{H|%+&^8698D+W#%`R^?*&3}u#o*Dk5Pz=+d&zYsL-hB3K1`lSPpeagV2~c*SE}2UynbrtF*0C2h*6wUW6S1~FzS9PfFV}mCAFC%|I@}@MF#3C}wV%QZYhNqu+D&grcGkQ#4&)+`3lgNVmJl{TR?1%GllL6UjGv2k3Feg27=*Xgi+eJo<^Z#o3OFt0MKvmUaC<INw=+x-5&<|AfZGbb2yeEls}&F>MIFpf0}AL^(SS8*=+6KQQ=t(gTr1*Y1Eh#(W$wNrjMHh{J{O#B?LN$#Cg!tr+sEGc^Z~x&f`lSE&mE3Q*9R(mCZU5AAqpCLbf$AX388RwhW?V^HZ+{rvER1E845{kqk$alsXh2}&CkC7$#hMwX0tQ5VwxsW(_Ub<k*?#3riFBy(bI+Ygyw?EvS_+VA-kl#TFBDPHNEX~0%FE_!baL?>4)C?UbqSL_yyDmjFatw^ejw?N5qO+@I|Br+aRq_nFyR<2~MdXDx(}~!9Ajq=>sf1J$wohczFVuHsz6vaOeD1u}RUfV>UtVE9KugK**V+5dR_-hL1uDGG({ixywnWh6l=ZIe(!5;u(m59whGp<&NPXv%QnuxniNa1Z!>|uWX7*r;%y7{>{q(P?o@ajM6%*ReOI#B?@){<ui1`^&sK4AKG^}#7q53&vtJ-U}sCloi~}Ro(n*|75h?C64@GO7e5B8{uPZtIfbuevuZLf0M4>)?p<V}<99J3S62J}71LX{;SL-5%LM1a5PggpvR*$Pxu>AbSAl+Hx;_jv|N4Xne2sPsT7v6joZ#{ZEUQ6Jsa`SS)9;sQKw{A|DBN3PBYWnkxHD@;RrsI`j8aX26HvXOw1r`G2F?~XNP~r<<%;N?fU>I&kXIpYuD1t$SCza7(Pmy1v!8^&P;DJkbQ7to`twGGJ-Jy_1Y6O0!q$5&?+FGkPDAdGA8aJFKS1tGa2CQ9NRuOwO!bMX)sR1`!#q6(NFCqi>H$@0!h60}ZDi}7lHiKH?62hmOzR-r5rZahYdh=>HeevSzp$9rh3Xq?9*s-O=RW9na1{vsif6ClhdE^59AgbDFEp-0pKa+E6Re2@rHe;QxjN4#qQ_YaJ>l@K-#g`^57vDUGZP0uXf59;7TEkxiJ_|vlWI_<kYg;uEOOj4sYe%jz&!dx7!c5%?bR?oj@|`3FQoQtN6<KuI3#8;+G_#@@T1V{w=jb|!aK3(pHKd%q(&A<ONBm_&2C`==*CB+Wii1ewEx9Lv(@kN@8RDsnWKh3_gN}j<=YZ6)WD#m=gRyvdJK++gsm{6Fu&%{SoDF8ZW;A04rZVP?6^ex`9kk6h=A!US}qrOX|wDk{h)-h*6pL-T?mL{^DpRqAt==2yK8=&g_$uGSS2D21k`mCtI-|`!`@a@KG!OhKINf^#|6F6i{GKfr?VT{FcXEf0s~=rC1V&zMF8!IqQ6AJab%wU(V=d<p<#<Ja1IN@UT8fJi3G}!Hw0?<EB4GuUdIrtmyC>eJPHyzil>Tw(U8{YVL^c=1A&lHpGk?>UfzkE?P*jlHFPfGAp%px6IAdGr&{Z&rbXf!VD+66Ir`KOz6n8vxLHIbyB|NQ`!$U_L@4kDj0{}-7$PJch$ehW5tK4Z5?&~7<`>5=wUf1;FLKLm006kS7O)DFD7MI~*^#H+ZB-F$EVt52OaCBmCw<TJzBrZ65%~5(ru}QYpw7ZR(}q(NTjpB!x}yPXdAic;tNB%Wsq<(G4U#bZc2DO!W#Cwvk`G<35v<X&?JY26p9qrKD<w%!79gfrxE7Gg`G`!aYoK`ksi*qx7Z7O?2_6{_SqOXla|<b-SbUnql1aASyMI1^20uG~r@6-!E1w_?A07gG>vZ_Eo!XS-&x6~Rw3B&@6R!AY9JRhg+r?902QD*6#FQ9ZLeZ%eXOk`{Zd$GNUQhGLgqiakmZVpdS{N>fB@LAL^1-m~2JDt7RrB<3z=*uZ;>n#EOh`iond95k#$FnP&u_=}UGP7NE(e_I%--nka5|1P(zUh@M5*}7^j<0A?ckPnFJSG`JQO^IjK#ECQK5Q}g111b2ipbYITt0I*S2jvt#E^|`N}U@EdnpTQ1J%Y07sZiW*s(z=|5`?s<2*Fz77421P5-SqYbIy*0gPy;lz#It3c;y0TlhQ(}Njxu0v#PMRGXa`&22sD^eV2g|sObu@1CaB_z5PDoqD{TOyz=KWi5m+|@6*81BXah_`zZ@^9U08O$yESKgSZ^d;}u0#uT7MUqLAmMN~C8su^dQj7jtS4hANjlunu-@S6Xj6r(v`M4JyCEqF&G)eEmI(=a8u+8DHrcVw0_<fWUuJ&`mSXFSkRy{n7<G9kcpyqRu!1`4L(~8nY(Jyh1Dv=f6O+x&tRExyXdu>`66m&2)-#h9Gw5}pboVH(#n^Cu>Fdk0E#V>LG)c-Xsq}S6qgJb_ugXyR#@ZhU|y;>@!tP~YPL#F}iDk{JX9l??(C>w>EV7#ww6c|rDyf8qjPlhD(5G#`+)M}6wHX1{>L&yq!4E_{jiAFCax|4VnQR@AX*U#A3V-<sp7~(d5?;RmzXA}-T7&kdEYi+PfzkyQjYE7QtWO6<aZ7)!|wyV|#*2Dx9mUzf*$!c4kl>|&|!QpVamaT<-8$!XyQ|7ODb5uIBG@Q7XP7s9}HI$WbG`>4z{(oH9h3YMcGdUBy4P9!7-o2LzFYuJ$+2|%SrvbEG9)QmAkwk%fAi1QZi=<ph`OS|O8JcWL-frt3X4<pO5#n*gXk5kP<-`L_v=Bvzv3l}KkqW4|9HGLY3e#$m8UF$Jm(jL<v6Ff+iopdM!TQfnbZ{7>UjLt>TZ>pQpiAgBVHZAAv;&RBUzz>H%x;@P`IZVB7SS+Y7c%DM((5ElK;26YpqW*mfdTUIVAurG7X-l-!=At(SmtUG9ywX#!B7!83r(m)mlTCA4Fbn3Ihqj*+BQXYo+SSO;y%I4NVFn^38@bT1T!Tw*>}DbMB^@5cf-GzdzFYgpff6988##=vG!f$4tAlzYwoPuo%GQ8Pr;G?=1D>YBCXmsW~6ihYAl9S$>H9&X5rp0X9xVJVFFF36mqN8LTUA-7hph~^DX1^p&&o@lG8=&bwrq&+a(xUk)GQ{^-P2aHFCFwN<t8Wo%<EsJ0hry*CJ7@MbJ_mM@|Ml57u;*f!Ka)6~?sZ90;v!cyE@pDAE(hNx)(^Xp5rp>1?d)L<NiBpNovH*h;sgl(f?JKrmpSs4^PF`KF+L4&N)vLBKsYRPYtRQA=P`c-7Tm>|qI*ZO-wf2=1&lw|p~y>L{K1!;#!1Y=RFX1s5mb27iB(g&R<dLF96JX-qC4U4;Z@vYe@K55L^4OJ#x6HrBgZ%Gy?lzoG_%Bu#~75js&RJiFV{HudR(dCB6~>-<zBQPAIbBq-dukO0f|hvgsK{od)Ub1|MmkRrXRe;U?hme|fe$Z@}$uJWCP`~_;a4&%wS5XLOR6w?&1ES0A3q7#h-8pOV$P2Vk~xU^oR;w_~AG-gT@-L;Y()`}yxY-Fw0=0F(WSn8hyITQB{1$=%40^@r^!Ll0||D(_JkslFtW8Piis%ZH$yIQI!%Ocn)OMzu0Yh<gNmVlrzQk_=V)Xfdp?6y07y03S(Kz;kk>NJtD+25p%bF~%?$?1-fUmB<jrsPITD7=fcce=CnpWH;#+nCjh<=7H|9x;scV%2co6sqZkk4tv~)qU_0WbPPD>N_}gI+gvMmp>JJO{<cXIy|mmlTvYFau7i%9=J>E;o`;#2+}RX-?kz_7-6VO&|DCrW->FXl=bG=>on=fvZb4V!bgkEg6F`8XCUHZH>BrL!)@*+I?|;<Gz<st8Eea%tRob&6~7q1F1ywe!MUA8sN9+P<-_s}r~q4#uJ;YmHyk;-5cKtx=$rzKjX_+*E>#GN^Kk=t4_J+fpcr>6Nw!bBQwoq}C%YAY=k{keEzRR~mt%7zU1^t>!!W2oz0-yhLsfSLP~@OjMeR&5HtaCd`h6&%>;LX!B164Z4!M$q1zogO0Xpvt26U%cO9BAUfUl9V>c=+>)y9){?9!L*(pA3}$G%N$0>q<Oq0SETxR?_7UJ9vM6fY>EW$@w<5z{c+xaJP7nh>6s7t`cdN5q)g%r!xOfb0&B5GV=29kdt9claV7s_Ts!B?^e^vpwjAi5b)9*=BR+YyTbTJ54eEGB8JwE+>v*6NRx&%&)O*&cu?3LQ#0?*HW~}0xoPEt0EuH7vhx1RU|@*drBg3*G$OQNEZJeMQv4sL5ZQh+H#!p<mwoerb1zH;B9qvL_-wEZY}Jp7O^^zg=e9_iG<FSiZ(ty9JpZSD!>~YX)F;Sj7t=>$RQy#wHWFg-OuWo@#-j2I*vlFAW<JoVaJW)VOpTnjRhBdC=(kxjGTNdyf>M)6={*(8(o5T{Ux*}vFx%sQB3D=lb4J3xIzkBAIwtoT7}-l>hBB0Wr-O=cneYn==<5P%B)mlV;~s0DLmzqKo4RY3$sTQ%=dOFk|!&%(p^gsHRr7KCY^<B_f*^vfR0Rae+&)He00?0D_s3$#Ufe^R&+?Uh0h*rF5ucK?W-`zko}<_)beoNwhzpB39i1DAOZ-yl50q-KRD~C{j{_~Is!zZTk}45p^C!)nLWw{^C4mtx`G0MEkym$h%1SF6F@kl!ZatW%-s#Uy>N`DfP$BjeXXk8iLrGz?47iY0mXA&TtS;7r;NIFAO`f26Wi1(5TeK63y83_Lti^>BzArIqb63=svTA|md2qR(%6G-pn?Z)J`7@O5nU3DP`apKe`(^`+C$v+`*Co41;{Fup{lM0L_!zHb)SO=Ng#TP=#2MP>TfLiCHwX2GbAWH+1ZN~{ToE`?Yi5(l@Uz<=MI%PU+A=x03L7@TEjc*<<J6NEOBbbkurjmQg%%7_OZm_r3x9PTL_*QCvJPBb9IzgD<tx4Dx6G|EWpnHrHbIVQP|Q<b2TXdX|2T2uITau&2;zRrsaedp9;EsgFOa2ybSWW^5tm}78Ge2-j;jaNrORa7GKD<RMJ)m&-ll%UenOTT#1!fY+~ds_ZZo(({znp6R%?~WT>Hm<R8y;s?H5gre1n!G0RVMJ%B*Jru;%zq$L^DaMlBHAI`P!S!*A%ZzzG@@%o5I4aHMx#ZWXzIq+x$6_9JF1V(7Ii3zNj9uJLflF`kNVAsSOPM=x4QSi9YDPZwpM8k<vG%IKw(Q1%%mvW>ve`JOeNr3hOs9Z=U&ur)nCa2{xlM?8=ZoTph2l;T_Mx%f8y6YXjXZX>efVbZ1rU;?JHfj7d%njftV1J2%cBPa5)uNDNn>JQZU3S)5ty>U}R)@weKC*KA4<Rw+cUQk=5^nd4X3u*`iu-qjMztIJ2L%`+2SS^%h~4%C*X4>kb{|vqzcRg_dE0J5_a345%fCH5iL9FLq1+wzvuH>`ZEX@J&jV<AiAo?92Oxzflab1lBSd@Nl$_@UBjK?9!KT`D7q9~YWHVWO5y`kg8fMX6!4)xZ60O3nAQ1>60G%ParPWZSw<0>+of$Y-2qw=RUX-c0nHyAbAU77a!-_W0G)2wWdi-&k5ia;^*8_X-%>xaoopW|x8*dv>k6Jm$9HL9#lH+_-s$Q&|KK=DZD2?c*Gv&znJK<^JH&dkLXD+2I;b`dK5DFo{T*T|#Bo@k`N@&0KK^W>8Cbro<<!Nj4%__K|i<VOtgj#K9#-qOj(PA0;xjXRDP&w&dIt*yapfnH1kQ{3>hKWV1bh?a?GXHLyTo~X*`<Dj-7^o>ii^FcyzAD|AXE8ysYq1pMu>&5gs1AD-mjn^5PJ>y^R*1m?2=e4c`467}p_F7<N=JfsTN33mXW1I9X|chFb6{&BC-r`{U@A*bkA~apJhSKE2Mu^w%BO@;0zLwMp8~zUbz3K@<sjHVLWTui>znlhu-9Avk`(TlZwR`Qt%q#EmBP5clS({7%8A@S4h?r4`{I_(-ip22V2w9{TtXh95DRkPnF7cJVqfocofLL)<Y6*N%`h&#32ACtSUVT4;VL<!q}Iiv(7~64ixuqAk*cxOoXHZO1HJ<uX6G|b%f;q!06Of{aRoU!nW9c`;lLW5Q*P39X)R{Ft(i^jg-U<0etxI7S{-B78NGFcO6)!OUpb4k;<sD>mv3$-ld&L`hNPB_v&rUf_UVpu<3ZG#C^c+4;wijrkL<6w^Pc`dEOkS1WY{Jo;->z}287i@kq&oRgSiFh))8=;B3d&{Z?SyRhslCu&5t|<tT*QLkH##gRI3f!me1NkD)}FBx5^yqfF_oG*GoO{VVH)+Vo-QIoCsfoZaZKr%EU%x9;Ph&>I(FP0CA2oAbX)hS>}|MDprwDOY20iOhx32FiRzp@BqeKsgNh<Y@2uiwp|dFf5RLO$)aGhO9L(^)i(@mg=M{l&ki-<)Z1bbJ`ki`E!)!DKYK%S%pUpO?2Q?9_7H+v&e{vthLKqBk*)7rTMsul3f-kpp<JyPk0J!D&b6$spMVQ>FAoN2xw2-PKv79qH6MO=S|wJ8v(H-^hgP$m$=^$}ZdOAe?T?w5tJP%}4zECERgp%H+^i>|g~PYV2|s+^N8br}Kds+YMut4in;F!TQDS;Hb;4LzS&r5_{7k&3om~vQtYp7a%#&*$XEAOa|9wZVNeA^W@ZI=B;$FW^QbJ{ig2CU{OSw~hh~&5$69_#KC0CTl@t;e)J2^vBSWP1SM2q%b-ys5&2H_C+yTSoEn7qF~?2RsB^WVqmA0ktxc_Tj<pr_MsLdD!L8g=C?IO9JyLxw<<a2N7y>BYJFLGWsz^uc~K#E3Lut_!LJk&$ceyj;VQwD}bf(*h?P)Rz2;vI5NpkV(nhdooC<1M{^?2z+<g$3v}0l42AABw%5H!y>)eQk!gpyQp+<hZ`G?0XpIVmUF#f72l_}G{|Bs725viE-n9{lw+z1PKaF{Y&`Uq0`c)<Kd(dW=^AR*`IpU1L2I9nwi_x$KPW6`Zq}#zC9+=7rJqd{o8YX2A55o2>U$~%lo9c1#~3-&al7c_A+F<C{*2f<eL}9!Vi_@bF*+q1z^2eC?Q9`9OFXASdr8rwMvRE%()Uesj*0hot<x9;(d?WAg(soLAsy@BJPDc6DZig>JWe`ZcCkZ6_Q2oww57Jc<3jCB%>wqR;6k2vXCm?VMpDjyf67#4ZI?YxO}9TbZCrnFF9;V$>G@D-)C-ShWieXiR#ym9pjS<MZ!ub5aMk$DzPSB2Gs>DG)!xe{rtmzV9H8A2o2Js=jmp_xoZ0N7fx;XM0gquX0*TPt7Q0C+xazw1W2*2ZK6Fk|v56YA*Y%FX(sESF?A(WwF64e{_=!JMc}jc+djI3p`zUuCj7i0z5aqdT9F`o|!1s|GRFLMzP|d@xnJJ^~V{~IB4-U9467OS7fbAtVlXd2#%bIIOK-E1h>;OF|n#$JW`?8v-Z`G**eTYI7+-R-#8a}Tv0Kw(Zk5rdslTt@5qmV*cyrTqe1gBP&ALLfBRbxXy0;H7wm40qAAsh_*j7bC(VaxU0cJoy(9UY?vO_7J^E+Ze;^u^8<>1cR_kg#>;eHOf&Aw+#(Emq(PZ@h&tY5SI8dY>bI6qy_2c!@(Q!?o!#JMyHpK2BR9i?GOLSWnd&nNk!VRyKr}Dl7f9yHP}`j-YwZ##SwuV2GC5PhC1k<;kC~)edrvh4y_D^1p;}8^HJxOz{fi*NT^nUwB@_KhS=nTe5YFPY(+r;y#^<el}>w#k4Qqv$n%mf)5`!%)h{0$L4q}vz!|@*}+mbI+%QCWhrDbHNRE-zOrR=CX-!RRN_9yQjyxqzoZ^4gJ5;SSee3qlxsXOc;O^OOLI3s`Fs~@QLE}ylU(W~MY@wL8L5GQ#ihpd+HA9|V!gk2a_A8<fFKpv5^P_j9U`?fph#vAx6k6AW-b^5U@w19T>zn4yG6hwVHx48|EA$lQ9Tm|`a{DDk(QM-EWU0!ms_&SJGzZ|ld(ckGuItvypn>yMVc%;;h&NHTQw`)4TtG^o#btSUdrT|LlYQvxB6CQ_T$^)lMFH$*2AsPN`VP%CIN&k5`{ylz4XyipNM`m_p%gGjIzFy$z1Wp3i+FoRB;aNfzlsU4LRqBdZ}}j{9i5<-BpbZ<g>8Xt_k6yP!H>_@#2dM2pQ8S;q1A;*zuA#-j!HNFnu<Lhhn=4L6$fJ-n{jgyIBy;eBiH!AZ>=;-K%>pswXGkG!;putXg|$g*RRqLU@-$08$KHB}*es`wf@gs(cbvf{~J&x*!8Vhe)abep=vvlU1BrQ32%jJX8Jym^2~Om<M6Wbm~`^4E=?mJ{-|cjSR=m_+)SLS8^bf_KEK^eT#m5RzM4<p0(m|!uDlO)}_aU36gtlJd>QB@)f~3lVCvV#MQEdd`h*-ZrphYPCG~Bzeab#U^uon$%wE3xNeN&K!@H3QXWOah9hS4AdLwuFDE(zou9^ZuL}$cpKC>mbEUDz?KdEzBZW7j_6qF;=W~?C@&#sw{VBzcVewi5!W6kq0@5djyjmK0L=2hD#EmL8s>*5B@k&fK-nvf&DoaS;bO!t80gO`QigN+MVdE5xV25c{G(rLS&%|LC5d3;@q$NiSE!x#gA9Q;RG!VWFNHclq4n(T2>8=;wj3MKF^pUpgK;~JsC`b4>_QK?nOYP`vVN)F}7YZE}H3yag&T%LxT(_@sgJr}eQ7(UvSa?1Oj<2KQo$?TY#J|V3a4>%}3(rqFuY0b&N$#U_<30x1VioY&F|F#G&`%CG-_(i3KmTF-(1g;2jKynaZb6vZ#M#6C$zz6#vLxI;)}prSE}dh)d`prvuELj>DpJX)ud*yAP}@X!Z7;3V9}G;tp{f5hXk6@rQ<5OW?f)~fe_4ZbVTMKI?uS*NL@?s#!1aDF%QC_d=+9E;<kiW+yzUi(B_)I4k$_}!J7qtrTh5H>be;yXUbb5U@IpqQiB-Q>g*T?<?;e{HiQu9?DNJrdY+n~CY~=h_W9D79!CcrAeC7u5;B;hD4cwrWif<D}85omt7XYyn?Xj#}^`MxUiyc=c2iU)~k}(Qo#wx2rtraAfxPaQmM6M=v!%w0IjnCJOiDB-Ea|{u0q+ZPf`+j_S+~Vyx<VNN%;-s>MeYQGxy|(^EX<NwLdtl?}B0-p0MiFSxY`D^H&M9kGB?(J~O(@uF$1Ss}Qm7%qc~WB_up@MBT>9&a1iTd07>3wXF41_NKtpK4>;*@xkl-R<|2o(s9DR_0l>(E_d~z;9bnQ`Bmb6vGO>me%8r`x?)HQk3s;dL!v3Qhu<MK*WLs7w#$Pi%|bCi!vrk}I&G9xt~LcC-){bKL&nSs@oiVEJ+o?z!Ko%4$iSMEgk?TDO5EyG}W31>?*E|t90t#)<8UQyY(%W8L2lXw=X>1fZccVR4{n#GryMwUju)9He9dZvTY2e$zBCW=K?pmtdA-W_!sj)phOY*K@B{PrH0nIDLm)HGkgzm#uk2*)*x?cVrR%K=T!yXCK@U(f`QKs;ag`s-q62ZH<o=fe1+`3-rfO(lqLC?#l>xu4a!*mMg?cdq4FcC{+O+o<m&!?wlQWv0<Q<lHCPiA0}D_hJ~!S6Ham2bi+qHv$b1>%rc9em)TwfJhp75T*&HE_6}1lKt`P1i<}7wtaxhXL!3_tn=zeD-yMhW<6Bbj}`()$S;lahk<gQ^sxO1Ig#$t+P8pt)M#GL?(cO52PDSIFU>oztDsPOD#OT!a3a!#jDTB)!*3Hrj?+YHmr5^QgJ_EqQNukeiFU3bdr3-P*iXr#ebn2~$1wj(@Q#29sJ=GeTo0Wc?=~a#tqM5+ytspM6i2G5Z;7{oA>@YsDf6J8Cr5GljhYU&<U?go3N8#Zb#_?bZV*Z4|FDPQk;8_;A0U`+iMz|nH?P63hG`0p`0EWEOQB1=2XO^$l)@vph8S?CL?E$_*~0w#I&J~lfdm6vFdOjO9mMAC(U@8Lqgl&<_-rJ7VFhE^#$=gYZ2Q$3P96FuWG^vF+4^C^l*5J5+&4uA8^(FXT@H!QN2+ww^4tPeMRF9$8ar0cCu(5ij*4Q_zM;%e8tGs+$RR0&`p@y@ZO#XvxB$zE$ILAO5Y3XP7kxk}>nHUrx6(GOd?Q53-Duozj$iq2!nZU0Uevie3j}H`M$20Qj$%i}u^INCSkc&D<epn)^9NRCLoedtHnL*gibzw%0Ke;RccV)^r*b&hSGT6$y6VXvSR8YmK^V|7O+0B3;Y28nExm?X$#Jl05t@lK*=T=lNB#fDgVh_3MZ5Tki?QuiLg~8Zv1(5oKJ(jI&M_XS1`YyKb35{ES8mO2!zdvk{6}fK(ENn-Q+C{O@^kOe_AswufkEzgZtFZiEk6L8IqFaGwa1StK<^<|;DNi{iQdtolm1_F_pHs7<)q#g7*f?l#tr=wtFRN~`?&xPYt~wk>xor-+*}1hi2$sDraJ1CPaOUJGPA36K4n_FAF)ks*5&mt;%Q2<Skq*Al~P_!`o;e2#iKPFMumL2xmvxI!oA5d__9@oG*YVkqcG`-^(M3(rKG_d+%z?%1Jpp9sNeG-G~XK=LD%Y4d_o&|w1FX=vq1A!oC{r~Isyq*syzp_&$R$1fsgJPES;>WNZKLLtwi>1P))ZZQT-Sss008Xgv5ztqJ6#hnTuUS)j~7oIbl?fM^@(niOO1LDDrMmrhNLSH0Qz=OT|*3WnoY*fQ~rJs&gpju%M{0WHZH{Ps$G%!XBx&h}VRb67j@?!zWIf7G%w0)%f2rQ&`Lkq^Gz;aV?%O=c~s0sSZ2(E-kOT!mL?g`%wkq%8yo&0CH2YUu(KY!n{tRgmjR<q*zpq6j+&RM2V7ZY6NNal|-#w!l<31%&xC`GP6Pe(6nzf!=V_dYbKKW3OYk!JD57@=Ama7(whtD5l0JDa4)02OmdDiq!>op3wowj-gfCr_p^}8tQ?MhS-{K^skd4&-1TZq8j>&q-l<T(=tl-DBA#UOhLY>9kcS4~=z21|K7hTG7In0KlFSyXKg_Y`vN$Orw`1MVLJHtm+oO!;p}<JskW2o;efH9{C(d}+o^wIS&D!O!Tt7;Y#kS2|Ej^)Zeg^(GZ}q}9SBfSOm;R>Y>Xo>E15my&^n5Y4iDJBAd{erfIU_|xY=uJ`iSH<k^2~K6hG58KX#MO}t!<`oAk2gKq+64%PqMQ*OpquPq?|q3KNILnRMZIXM}2N+hygmRs)pxZ9(vEkW#-ZwD|~Cl%{X2Xh~=Z^2`@Ii)Hc;IJN<QRY9wuS3XJ^c7gH+4#-p_#Bkv<4KpyLK#-2J?#x2YzLP{v?BMCy^bXfdBY}zIk4hii5lRCz<AGZj6vZtBXn8HGtS~HR$(IX6v*5Bq9jZdz^OjtrQ%xX^jl>b5zFe&^I2Cd+I1U#S{OGE(|_cnWd?F$<aBI89>7$^l0=_I_EL}va<I?vdm;orZCq{t6gfRyjmE^s#T)sYmj8D1-?wi608o=KSC(+<3Ye2r+U4HiXqyWom;U4(_IHjJl*5u->xediT|$LwrSkmp)nRR$02Gl#5@RK^1(QlF$#Ymb@g{JyoHOGG09YWXDcUBPw{8`UiCEPkag%EsFQg{xfbb+X91!J-$a&cMCn3V#OUkdAP!sGI*xaALjJZ9*p}LJ9?d68bj)B1wd-sK6daX2<(!)GM&wjSmLl#3qM>CAszOOE5yeo1TjkjpK+>3R5;EB66N#LeXxHhBp#M;@RAa9A^&pJ7%oq1)GWOo(x%3`A8!M{ueb?iUzF`MSOcLS7#*?O;sp7<vG;&h|`!w2--7xX(BRVz)sUpz?K6tgwG=q1~#`@POt&XB?~}q#Q@y^TO3g6icfko3KM>=-jXJ4)NYc{zyAF*{@=!&xfcO#`ezrVTHrqDcpaRIiXXHF3~&%`blMFPam(So2vc};m1_5LE5<X-j0HVxt6G`Qsi=-nt(R?OMJAmR$a0U`-b^qP<R&ZI%v?8<9^Vm11#KE|GAG`v#HZjiq-)P7W2?be1&)h`7(3Ny6A3X1M!WGsONZdi;$#V=z=V6e)Q76du`%G0pa|M%_0($??mys~*G3%&CjMmoo3}Kr%WE^-lV<a^L6&e5owM8luQ;IjBX8wVkYOUy<w!Gqt=6TpWXmHoXaWuS-u$Z2`s&#PmN`#U1n9^218pA$njksz%@pZ4(%@}b=I{F<pZIASzaZ=^5uZhZgog7NgqG5{P;KV>7{cg*$&88Zzkfxjjc#xTSZC+lUF2z5Y%205ot<6fHhP5U#RosVp=v3?qTpsY448r@d)yKm@*w8r^$sp_%FI(VZ@2J}m-rH|h><_~P(@vVOd|f~v9*s!3uKw7-`&|PvPOXs%(Vh}K-aCQK5Vt$-wV~YO5C$ZGYg(A+K><=MGLNVF|>J8QX{>ICSrukQ-N<N%@n*Sp`P^wC{~6EugEd{rN+V}v|9GeJZn3DLk=I9$`6+(Nm3V&pcfI%?~5`5cR5V*@1_3$T9Hn#FVQs#To|q&hUMq(Tj-6(CGp4lJ_owPjAzEXzz2>{J`R_vfv>vws!lT+PQm-jm%aPMfUfhH-k5}%bw33av`*}jw{_vKCCzIPiQ_p0L3Mkd&jy)!aa40bwU<WXoxVRYFN$=fV-5?>cTffjg9D$^>BeTV5uK-Z;7x0TlRqwe)e+f$@c-2&8*=~z;K7nxAScpO?cVka4lMJHn{|Pl_V6d_uQgdk`Y^$qkm|{q`Mr}%)gm=gRtmpuMY${lIfQ+im~gOIXBw6A7~Unr3(3nx2?o{mONnSye&|(YW89`S4H>o6`*;(pkPdzq7?cJqh|6U{oFZ!?8ca?YKh|8feL4^qmse<j-Cyu>mAM}wn#<Z`-cct=4wqnAuuj4{x(uh(Wj390eL*{nj2nK+*Gb$v5(a!b^_|)~Y$jvj5nLjkcXvUZj9^M7kZPQ6uyx_+CEH`P4}q+~O8IqnV{@u<?$YgV4krXN`o?Py6~|#Gw}D9!HlZ`FdO-1_v4#16vyy8x`u8MdcAPLb0g8O8=Hu4kF3zVtK=EZq_)4FgKdYaiS3g<)dh6p5XPYOA3-xu$!YCr*l=Vt(oRaG7w%T%E2Jw9(Ux!}`=DNOs>zI|)g$MGGS__Xt(r_cedLA33*@=9B4m_s)Vdu?pedQ<(w^ZkbED{D<F1NGy8e)E&o)go<rMqr=Wr8iktqm_ZAEnUt+9V#xgT0b7y&6tDOXH>GP{SOJSaSb_8y_}q>=Eh&;gUf;b|dP}X*{+CMutt#mJBGsDrEXoCsg+wVhcq1FRDuRGxfgogaiNdO;)9H#76k(^P}*MA8@_uCvg~+JA*)UIsNyfPlW3zf*s$iUV)9(`kmGApO@lxk?y=7*u~&gX(yIzl<_Y_(<7OB@;D4fM87<a3#!{12T+HhQbb)N&NFowLxu_iYX*y#cjTdF)@1`h|Njh6a@k}WrBCJDOij`bPS}{e+J}S+ev27&Z0q(JGiLc!&Agef)u{hMXiB{Mn8ufP@a}eQXqH0*a~9%Y4j5$}*PTDacqwI>f{gAEG;Z_eUkJL46WX|zzcws8{x19B@2G8oK{rFF?>g04NPlqkVnzK_(<md@a1?9j5D5U|R(qrk^a#J{v93s+kGAo(I?Y-zFgd^9IcRV&#1Q$S*=L93)&vx@y)2$fOHN{Oh)2mk_E=2`?>2!Yz$*hF#Cp9@(grYxd97M*bNId>g+Ph7fx6uEA!GbQe06fb7E|peJ1Wmx@)93ZvH2_GUo>`ws>1Pvi0t(8qT4;~y-r7ob(I{kV<O0(3>q4(M?m|<e9#HpE+4|KLV<3iyw;@756!8JVA#MmUIl#e!K27C$O1%2E^=|52-Xy`BFF$zKK5$$ZpgTvwqKC~e0#cx1z|3p^^^hf6)c1=TfqJ|%EIG<kx4I9&rGQr#w4cF8GdVK{Ofc~jk2DMQj8f=l`s_HvfCwSwF~GF;7DU9^4Cl&gJ4Aq7_`_CKO+_w0TZg&GDrd}h3;5BPJ0<&?;23EA_Kjb2u}|kz{{)-s<q8p1Byb#iCPI(z#~BQ6ETwcF=)ha7l<8!qxH?(!WzRDge_%ejpQ`UAnpNjQFnGxUr3=pdJrT{w6-ZvATXicx1>oL9u<zM6c=jMaczf{K1J02gsb-87ojEPk@eAgDkr>2>V7qVse&vT#Oao#x|iRi&y1FcWn}@XUmUFXAwv6&kClpsI{_+5k2)%h`-!;Oj8JTf!ro%xo)$U9l*Iwk^uhXX6QIV3;L$8XNZXb7bYiKN{VsUrMXm|3?Ab}Ii(%rdBwV$q1>g~en5!C3O6U6abZ~ZE)}n89^uAaB^q*tLgH|3$H6r}~n|-1ZcTAqCS==&IJRvL-lPNRP<t{>>+f}u8^<BzvfE0w`IA>EP=p(5#TH6;d`IEupU9)uFv8QJ2?n}Z{@!UPbV|Y5e%!RBPV|Axi+X7As#QU9T4){rHI9Ml&sVum`3+hrdbQ$X9&TF;(uY!^>c(M(0!*wxku&u;EK!)Im9x~rd-`n02(gM4!zf~gOMLTM}wz0VeS0DE9<HwMVelQl#n#iF;U>67R-82Z5`u2ouo8F01^kb4BJBwU3f=r{g);iBMon3pJSy38(Ra<rQd4EUZHbf!L7YYf$H=zUn9koj+gL4zY?d*chQw(6Ne1Q9-voufF8F|2xAtgP%-fjql$w}a*iK(j1Te~W)%JVC7a<y+D9>%hperc*)<7?wyFGLg-H$bn;)rjm>dzYwCfo%TLGzQD>dhJH=?P9pUaNFLsICW(&v=x*CvXs!^$)1HsaC#-c!<%uDq+ohF<<PUCF+W(>0UOhFyZRX@MYY*EL2qk7M&A2Zyd)=T*T9$^w{t-#ahuuagE*$MG;_TKmhr|uy!{q}#Z~L~PY#~smqHTIj^2uW<f_@C26WQJiun~OSzDq`GAKb8pv|!r)L<^f{d?ca1E`SOBCgdKifK;t#`Yd|P5UD!p|F|sapa6B7zqg^;h{<6)G$l|x2(<5QOaYRzg9=%hNe)8tS*(;52>9&oCzobk7w2=`p~A&l@R4RmSt1c;x4D~gq!h1lYz*71CKHn?tY0s+7n3z2?MhuyPPuUx=}kD9W7`+440KF%!YIY@d1Q57(VpCi>${hiHjXH>Th;|j5I`QI7uQ)TS$0|S&FGgTtm`p!H&(gNoZ8*u(AWOxAW1Kp&nV@qg+iLdA?glb5H^%G?KgaxcodJB)^U^g~|_r|E=<eeTkFUnb>RW?zM-GcN}u;iX$F@;)XwnEj2<Hd@A)}$tOsAyiwlqt6e+pAC{+S?b#`-Q&G2CgU96kwlmN1zrH6cIbA51il%a^qP!l$R3vhAQWxR~(ULi@jF|O9nS8w7eo>M{<DYuF!rsP;l0e@xZli%m`$I;;_;`!MAFt-zC5F-yxCFG;0(_Ja>8&p@X-F^U7FNg8e{d3vxKdONLCUdxy)|?t7;ZeVu!nO}x$-*+0b9ik^mn8dcpPsak#si^vDdk7y+%AGYEqO;?ndRrJ5@Ygp<BGem?647q8hu^O5^Nb9P4hMRK$kmr8*#@5KO7JIwZ9}`yEzsmtlGr6-86&g#OXO@77O&fjFqRdmHOwK+32InQr2b=#&#^A?(g)Y8At4gRwRxHiD$Ll^WB0|J_Kf0&bf}qUQ$`QHWCP)I5PKt%x&%4*sBGv%Bb<!~TP!3!U`THYfyWB$YVF^ASkW8f#Pnhp{|LL@&ApGFKP)ZmYoVVI({0cZj?$HR$f>fRxQUu*#AH8P38v1npL_s54*@YYuayGi<a{2SVZyY5I6$Xd`*8p6BWeJPDL72xmZTjb!N2YnGB42<mGlVL|G^jwKgCnlNpqwwSxsC?fqD^j_JV&aWc;UO`;uF#5}Q6n6{^uZsWE&3KCpurVr|L>bU{Se^(N($JfkQAuqbDC2#087jgsm`504{w|MTIMl>T5b@d{vx-cAK*&+f;@vXnSiJM#BUWSKud_0ao7p6c14O}=$NcXuU_@HQN}XudACq6#9bifn?S-SN%*iBaL_jrch&pel2#Gl|!4~;#ugi1B=V<ujF9`{E3wRmS(9hPw`yvMt6l2~bs7NL@<!uB0ONm30v8~XA$9eA6{ey|h7{>32yIC!0?H~ObFa`%ywP+CP4HCIPNhzvRyanS^7s*C|%`1X`y1q}>)irDbQn4?0nd)PEQy0DIN<r|Rjf1gx(@AI%$N9A+sbxl>8eeVFl%wEICX1Y&_!%_wA?h2rKtx`tO*+Yur$H##iMA7UqCdLBxm<ep=m^8mx6_*zPT``kanym0EaW2)G^{C7g1R0kKA|>B18~ogFo8BHTpd%dprIIJ^N0HM!_i&d4pa<SI)GGji~y-Vos$pm7#mIkS*53<6F7x0=|ly`&qj;kS6Go54L^1iYEIQ5*BQoJjlDY&Poq#!N-D>OVJu9js`4$MF`%5SCfZ+w|0-8nU|l<4F;M?7>UzfZPzgsA#^h5E!#-&RN@&slXY<9CuONUWtEh?6*Yb3RL<WX05Z1_m-8r3D^WetAmrA$q&jsDHMz1L=*epYfsPkzCxjAiv?}~3~C3xZF@y0XDS4mdZ8N&#WnWe5K(WqFJ$6Z{s<_ss7#~7?Yk=hA%v5!Eh37D*NE4>Db@R>#H5seuZJRHSc&319rifKB7+?bx^7-#A-qa)F7n&ngJm2*6Toa4Mv9^{vf+CBwJbEO}B+Ngw{zjj{=mcZQ1*kbaUk-vzCauOR#xydWJ0M>w~A9-qV+#UHkbQ-XT3E6y@QF8!~x3kXXl;-RpN%&J}o_xYOE%3#N)VV8wh!N1%mW9g?*Wx_KpZ{v?fd)xu6-Q|uwDy&K@I+1P9G@kFPrDq=tNbfWv_(d!1L;CokPl7e$gGU7$Kb<tSUdaMIQj_Ml=B<An{061{WSMo!**>3!#wets5@T4WU%Ylh@rE4#a%P(@xNT|SZonf7UM0}bWPs$qFtQyT|QugZ=U4+dW{=}KkE+Z)dF_ZS11A}1M%6CgV-EEWxqyZlomYPihkr3)3c?x57<!dyuOKI^7Cjf>n+=J2#qb+Dk&PewXi?F8G#_1m48<c5nicLS=pPr`Fb}l@DC4YpA~}0j1e4||BV9njE0KKrY$`j#4?0_wfV=G&l*ksx`DAhHTM+{tWHk+E#%pGu&M1YFqFfG+s{|eY#utQ9V|7|Q-AiH!@28#da-ttoYbKiIUFAaDX$YbZ%BZisUpo#K>Doa+4YPn7}<qk-6^D1HlrQ;%2`ydmBJ2;&#Y><0xRVjLL!s}wrgA8X(EHyJ5|0vnc76qG%aOn(KW<Mm4A-EY!+uK)LQOq11u?U7SzxsrN}0mG>{@FmC4~io)S#cH7gD*bVg+_3AWkyV-_KXWAU;rgQ1vSU|ZKd3=S6Gduw8g(wWg&4U6g6=!BI(MU@F5FsJ*VTgZ|~v}VaS&kO=U1mw|YqkW+KxTBE4sshljLJOo&JI@?Cg(mUAUs?f!`D`-GmKUbqL*g%Zxv{$9#*E;*4m=}31I%jUTi465SN!W{3GGn$yGOoEqI`Fur5=4wJizVjmM-<ilCrdSG^=e#B)QPO1zs^`8!}xf$Sczy&daPWvFNOV7CJG-&sGV6d;k65X45)WU~j<9Ozh4cVrvB&4jcg3+hz*DuyIKL{cRAiIp00J?pJ{!0e?7Rd#I^Io+0_x3=`k3_(&H-$J04$AQYAj(sX)}?k`9M@6!7Ly6PaRDZ4(}7?R;e%c!*NEqn@7Go&*hg~lA|IiVtf3HBLX0JG@oI2DMY{>L>B1+7Z<Lo<``8$$t5E=wYO-q+VaO4vF33J=vExQQ)%bgip_jzp}&RrXKUtWheY)(a1Hf1JW?zAQ}+6oOJap`ZTYb3H=6s6~fRwwkakkoD=ZEw7z5{?1NFp~t-uUd|*biER_FI)WC&dcJSe<+<sR(YvIwoBvCdbq03s+m@2T#5I$_0Ca^cmqG3J>E0zH_}l!pG}1qU1zz~^O`LDK2rL>upC6Ro=}e#v@bw^~HH_vWU{4fu)*|GEu|s37A)a7l3U-106VLXRr9#gz^CSdabVgwkX687t73Qy77|W5I<n|QHLdo5fKu}vrSK+GOf)^85pkRL51nd$4sVLokl`|PT*}jtg6?OVz_4*~_trV;kjf*uvkQ`)Eky4QiRP_L=A-q%@OJ8sb;i*A-;miha?zX>>Z@12r6o~uQa3X-05**oG7(ck00Nz~)4rjLYXm@f%LA4ait!zsMwYob-+;ve2b)kF`j%kQ{=xQ^(4D*jK3&g`B8xeE57?$dSF-LPt+B_zNGA9rP{xXKi`NSmb_3e@dE36V+9vG_>0Bq%R-uMIx!dIEwi`T;H1$&^klk6XFHd5h%!$xJw-a3}d%9c%W<2Kr&dPA+u&;Jlk`Z4O6z9R;bSFhk{oE_;$tjSBydi`E*o$OH6tsC@Ry|YI)4#pMc{&fjDG?t8Frm~88V238M0vr{qNbjxQ%&@>r%6BFFg@s{AQ(O&F4LmMO-B8KI(5Zo8A?M*y|30{S^C%rt$N$r3V9Vm3t``8T865DC4X;<6Yf3t2nR>)wP_EO8d?5L|e<3GX7Um#_PgO4ppUsA}Uy8x6GE?YP^w)*atm>pXq}NmQf6CCW*su$7km(F?{<KWj%A$V9?a>Yt=M}~-RT;rxmMQb(7YRKgcXB#DCwy?ygq)JiEnoqE7a%)d^M?#ViN`IlRwD%S4rk8VsVD<msWy4IIaVs4KU~3|_sX3Vqk%=QQA-=~hb|T0+FE-rOEsxU3+7cm6@faiNcSr^lbLVS>X3}4pq}OHA9?T|yB6%QdoiA}7@18e&NIS(6~#$uNR0kKg;<a+0tM6?<ME3APZzp<)l`15Xa_zvL0*LMm0(PDh0Fe9cPK90U;x*@`jYvEckN5&@%<NaOQ7NWAUKHD(ym8j$<FCGi{-^m_$u5-sCl4;q9#rw;qbIrfPOkXolziDhn-MJ3-Ws9E8yc<=sO5a(BH>ywF+tO1ujn94>OOO#JK+w%JoX<Ua$3BXj7PGcVicq_KhXS;w<959$Rb}9T0b*yd0+&_}Evj&b6b0f@mNlo<3&hkKb}Gc%y}QyW)Qu)?z*qg(C7>df;_$GWfSrx?iio8cP0%?klRM2sK6J_rJW1I*p?F?Q~%<b~h*tztAZG=UB1>8Nq=`^_c7Xmjq_uk6KDUROn~%`Tut#8+oVjZIeej0AN|2NiK5>7=SZ|3EeYZGAB#15iA-TTNRbgvAzBQg<C6%AxsASY~7wUTecYG<~T4-hbZ1rV@$-;k%;jfXt-lZ?fgyZXdR^~2P$M?8PvS!n*diM@n_+cdX+A_GbUJ(VB+FvNG0;nsB=JNi5yMB<eIMU7h8YcJu7%?TGBgq7ZGQ0V4O#N#Px4ZQ_fBPiG(M{)KS>@q5x>Xt6Sa>lc=Bnq+s<9m+}CbSV;pAC5`4YAz~#?I)d@t2+pkuQ?tAy1(4Nm1{3k!D=|++F-MuIoD<dir1*GL!B7-dArp5Ys3%@EvF=1BT{{Rdyn;mf9Dx{mLrMaQT5H+Y&_snSbaXoP-Gjrflga7D+@fK38_9A`3{KrFg)}jR8WFzvAH%H#xW9F+1C<Ihu(&3XFlWn%2I=VBI^!Sog&^>ZZGo%a*=5J$J^=zb72^j$YE4R1(HgDm6bbDr%6R9;DNwzFCQ9>5Dv|l-<H-|ufQpAtfk^>JL^IiNYC}W`%MNr)1%fuD<uINdaC`@&=Cy*MK83af^$=q&mJ;s26`Zjq+ego&BA%uX1$PU%&^Nm+&_W1@Md;uhR>V^w>;LpW#NT{w0WVS@<(WquItE5TI}%Z7VN@weXLiRe&l;iwhE1SOQ;Be$Ta1fF9~MEhK=>#sCw8)}`Rq5&pL{8fKY>4mtKzJcG`d=HOa*<*u7W@>RW{|rs#)aAj18Lepf+%mzu9E$ilD<rY?}$n7fzsxHQy2C9LKa>1jEDXf{(9`)dBw(q2CbW_}~3hrry!1+-9pE5R)U{9Bio5ToL795WgMQJU(3{iV0Si3^Q*lK6CNVe-vZTp7b5omRB_?R+Tqh-mc;61^dy~ANP_-arBzS`!XQ|`vZzr9+E|nT=8W=V*r&Sptj(zVpsr0IvWfodo&>c#Pod2BS6xOSXTQYYOIF(E1HF@i++W{FP7KrN-KbnCQW%g?Ne&Za5W{|8}m>n3W(533GePVP#0+Q-Kw+G!(Ly?vFRT<e$UZ_asz`{01>b?1~HWkYbop?M+8M0U=u(e&$%;?-p(TC*3oqcszZ%<Q~Bswh8cG;C!g~bmN^%iHf=1Y7}-I?O?fede10i5EJ!6^p7N;=p3o3D-#Og}7$T!fBze}r<8^6@SJAH#Uz)#P9g;}In3!fNrg55St=s7&JO{>LZ4C%EMTe~<s+)J<Qr$Vcb!F_U(4@+44JN?xf#2{XCa2>$y8kYI@2D&W#bh52g)&JgWD*z9E58eJE>}e(_GdIy$}MESMrjl_f<eK+v=456<R%DOh3rkXHcsc@Kd8_g=`)njuEmyD9r8(44O9CA)M^QhzzHX)igX%GHCkSR*|9_(V-JNUAxI)Z6nDOLUY}Fwi%=hs_PAG+`La7`Zwqkx(vNemmLnu=NMk+I>zmudMFt)&A5b^(`I4@r+;0WiA?jQpZ$QD*^8-oCvr4yS;F4~pq7oAncST*qL_^d>tB2yZbzfbW9{t#0ih*h7qdj29NfX^u<<74X>0RC6QG77WSkvUbdserOlg6WDv5Iy~Qc4TLtzJie+$IYwUavFE+$jP;Dn5=c``@W$J^jCxC1kGAs)JC*{yp->gu_fw)uA&51kYWqE+^GOSz|awokhMjjz+a%q7z_%_cUiI=0B+oCPI`U?8hz&l>w+RG8wu<N)|_}tlIFnEVag)<C;z;?QhzLvE@@Xz`z@O$Z&}uAQY<;qewm>G!pP%&ZnxwuNR|IWvQS8tt%}8j1?G7?}o{PP*wjdPC4>L;`A5Aor$Asf0Ts=xqWU}i)O=d31zm#ejhzKqC=9{96R=5*U(H-CA=9{^D9isj$29*FZK=iz_~wFbhZ6-HKkVwYpa-TqUlTmw0;8mg18q$5OLES000001?qd(%kba=kUF?NSh*H)qr;`A$G5)r^J%TMzdb5>euCRGh`{KU-jzGaBvZ;Jlt@Rs6bAr+3UC~00bc=L0We4|#EYRe$-1GIKp53#DB+~dlzZ-BN0hn-5h${8aro`-j@tug9SD|HP*#CV(%HDY-+Lo_E)|V~B~}#-57&qDWUi>K#TG|sB|?=0hX&qXTv#QwRd`UR;yf|aBUMK*M==b;nv7-~rj03MaRl-^=Z!@Q5Xx(ib^e;mJuQS2Jf-Q}<2$+bNh;<;1!qt)t`zj@P=A9|ly#8&^o@;RPG>XZ;D{j99Z+Vy(YgIV&^-z25S<<Oi%>iC<b!!;_!CJ!q+Y~ykn9Vgfcw=3)SG*H50yhAcrRktPKV9<lso)$SC5+A^M^VAA)*3N(Fya0d-3gW_%NM4RAhqQoiD^=J$@tDxtDJpXP(?FWz*A<aa1&;s7uPoOjG3IY?9kf);I>?)uXIF&xcM60+JyzL*$4M80pKgNqt_-P7Nu^``4u(*~Iu<qUA#2cncY!M7m7z+_FHlxYUuvhK2+q5d`ZR+NPei3lu<~lz9Z_T8~tf<IT;?;a`k8-tXh!eIGk??w1kw_wOb}Z{3~aK?O0iOXs~Wtbl>WKY!cV8~)uFb`!7Hz3y?VE*Tm|%az?>fj0A(9b2Rc2#)k%1Si=3Vrxy3?6lh%V9D1G%X`kQnT*x6V)b`h7PQh;n>r!na|(kNd}=S?JD^9QyZ3Yal{;?;Hgsjqn~3$7m{fzd>knc{f`DDP4q+1lrTLJ=hnDTh{;n`T4PRq@dY>qv-mK3j_U@OETdk+9S3k-6r5_pPY#TG5NUBJO_$L9pn<P|*97lSzqjm2(fG9#e(FYmZbgXbYqqsC-l1MtL^&<?1vq|07tlw!E8xj+3oLt0C+eI1-1eq09P>Bj7G)a<z1&VnnVnG7K9W$Y)_ROv=yZ4m3)O#v){eg#m(4Djp5e&rs53rN>O`tw>-uo)qhR7d;!9ZJpAs_N6$-(DHAt926`_K$lktPv;q)@Cs?|IiH+MbtrBeW(uAVATj@<iff2@1z$0@AnP5hH<(41YM;WJbfn%uLhK$k_J`DNU+_vwN2Nzh$efeE%-}v>Yuf`*pg5y$&6((|)bX+3<;UYNx-74Iyyh;i4Udz_Y%7p&l+W6o9ernOno{^TWz9#goUr=X<xSC^C^kdAo+tWwdP|!p1dX1Ejrs%w$SrM<NR~y*X;@-u7E6FAV{78lrx`#YD8|msm_Nrz34o{yj5_6mN@(2W41%U_i3y)a^U1sgq*ekE{%*&{BW<BVOVzThmrO7cDy52^n^~)Khao1}L<@>m`Aeg@5|`ST|_h+6*HH9DnB=$oq~v3wCQi_}o5x64=fiSW!5ZWvTnAx!`~jzV$@X?F>ZB+HJdju<Y8o>HYtv{r+FV-7S&}xwp^?_1cix4*8S(`ac*RFxon%-u_MyP8&EJz`z0qWR&t6;-It+0k%D60$2iImxv6QhD8&BP)SRrEU^hlW9Cin{e#6yuhf=hwOf{DX>bU+UoUS+6$J>T(s+p?n2L{?MZbLR{Epqa<oI!VAHp;c86=smvV*JmBq;iSCRbxIM1;k~!hzsPYf-_TI|tt@oTRv+vH6MlFBe^shMx{$)LD|8pvkf%R<tG_PdOTWtZUA^B<`U0=ppL5Je0%9L~%q0TR1R|2(F5Fsj50xtcV*~5#Pj}CN{4x63B|I94QdwYPnmpszgsi0jUQx0=Wm$BYG&&quHmLd@d9SR4Ut1!gLUPaN;N=voQ~4j~#mG&?t!*MYIztkJG`+Xet_&jHRl?iHuxT=R6@JAQKrN4v7JrC81GORi<$or*b64DzrJ))*7e9o%k=DjKn>;5FN4lz5!DK(4hwI4H-DR)j(XjH8RraKHAWefM~{@`k}DI=3kmzHy;4Bxc%|*0pfY40h`&V<e9hOAP5SBFaQt~kq4ylXh0ee$Y~B~ek6eh(us~li{i$hNsNnOEQ3Rc8ABj|0T~z!G$8;?1k8s!>a-W`FZK>Srdg)w?;^%4Aeyq*wpeEcukl7Am!;!TW7sDX212h%G@ye;f>d7~>}b-MxOyW9JbT}g57wqijXt(ZNZq4TK^dmF8T?h0m((QCWc8g!cN764-;BjfSttE&v#|`l&An%M0M+!0G-kILWNV&c{w#DNuu(#-107D1;GSeN9zt2#%G5g0wY!+r=%ZPqQ-0k25AhC<9HmjcBN#VT>W1i0zIGzNHeh=FQV!Z05}@5#ux}8}dE>3J8sSfWw7#Y@z!>+whM;@zt^A3Ei?mnT(fiMjrJm+Wr6g-W%8mCgbIQ?uStN{`YCerePmD0Le~!TYp%{K#RrT2BBYfRWEX@0(FbaZsO*4Ac4j~9F(AI5Zl>DCI;&X>?1gJ2Y9w6!csyazs5$J3eYf|8@seYM0_9k()Cfd2Zw1Y6YDCe$fA`?KlAwrslm>GXA93LasPD>Ni7`svp!=8S%Y(Cx{v3Hsq6pgq@;XGjL&;WR|k6q*w&j+Mhw@dt>AUP3tQvgTD6Hd6f8U(8vloeVaS#%%4+6o?g7-|Qo%fu0y#~>Z8HXI2rh^63Xq{h@JuuYnZY(pS25-z2M=#QFX8X7osX@s+p;xZ;!W!V1ZJ{u|!Z%Fld^TfflG^+HloEK|!&*vaXrlaEbJkA3<2UgZ|@F`7A*mMFb&SL&-?L`ft11hJjuw#dy<&5qR0pE8=-9YsWU0q8lgkQ7&tW?R)jp!hy%p&1E4m#8UAuVe2_8k5Rso#_U%T)XWSS4`H6=7K8rN+jvlneie2qOvg((wK?{k7>-Pez~ZX?@VB91$YRbMD3It|?l`UQYo7fB?9R!rsMfdkV=IyOQ;WJ&JtCL_HjjYYz@>9z^xTOu9-@3Fs=Q!SJrWpTS(;)?`T~gm5!ANsfO49maN3S?a%mv1c=7b5Luxznqa9X_P-YH4&{PQFL4|&~i#v(28}{wZ%%yFSp#ECA#eO9?2Q9-LM2qW1^P?nZ6f8OJS-<9r7fPKJ7;7Q-vr9f*#)rcz!!gy%1ohPW#T{*^Bz@27uJ6i537??uN~DR0Qz3l}9F{Lc3mmLs@=W;(FgmxdJ!0k$EbkQ3QL||3NLijs%|h!dU}ynB=de_cV!7a*K;9(grp&mH`RCDD256cLWy=st{uzIp)TftEcSSq^EjKc2~#e!NXN^T9ATY%-oc+xhd54m!~lhN{$dll|u~zjJU=BB&}U*)i3u?Df81p#PnGHV)e&!E1VP*Jrn^6A>u~7JYo1t1uPG#bL)dGr+)6qFl@lcWuypagZvdmbcZt+EXveJ9Agi2#J03S`{`Wp5F}>XnC6`#tD`zgvoM<~Z6q!m2+jT~r(YGrG!!3Nywnzpb^d@|vyIHTDI-+)sljROt~7KwLk&Tvf~4aM+5;p<j>_3M<|-Gwea>ePWzU+SS8rhXB8ZY#e3h3;3?#5NGn=I8zzz*W4vIUW8YHKL!nb{&EW^SRWiCNC$;_Y<)hBbWY)p+4(Evp;(1R=4(fLP7XD3G=AH5vvvY#K<2gCbPI?J|r4#J)IkADZ@Q$Ph<$i_cX3MI)r_CQrs>kC5X;I(%x_v*jM5W^DI0zwoJw{War;`}Bbfd_5#b=m_8y0k?kd4RTyY^!^Rm`gm3D!GgIK*O)Me@>V1Ksvvbe4{Yl^oErV1zqef`<gcL@5dUFoVDF0i1T^oJnPEkG_v%bqcy~5(jq%p{;b|LByKa!(m-MhhLN==elg&Y?RCAIFINAt0}5|IGN!zD4l0EN+mjzV?Ed^8obd#j=fQicV`*QS7*3e6^ZET+cqoc!J73al9dsa)b!o_gT{Fa1Y}-D^^$Of<Ecpf43G5Hlb>a6-pUx!3>GR!hf4U^whv4)HV#|2?{DyNqeGC6F)%OU3;hY|(nkC4Vzf{xtD)+gu9yBgu-<2*WxF8%K(Pe!WetdAiWW2xI@LS{k?JZzYx7+<yRnyqh?$2-7yT9fBPX?%ZFNGmgj9C?MBm&vvm|my%$7K1tVp|r!2p_$XiRx89b$b4-1L*m8vZ?_TjTB@SRqIf*q32&f8@i6c<N3#V@%+;vK({~7O#Ak?nfQrL2nd3NkJcDjvJvt$Ym1U|rrpi`6*@#{gn7Fp&2GYa<uy&UiQt~Nc@w?KiO!}!#b1XqA?^MSQ$kitY`U&b)*!<U|2W#pU@X;n#;bMXO5k|-MxH$!O3(G$f`9sLM;tuz(c$aAzAt`g)c=ZS5^vUrV4>J{*GllRI_#=jr?syf3<`)az`9rIX6e>GC_dhiO_7TR(*1zdRG$ykmi+NWC_u+~fanBjnr9Qor#}N|!Ovpu|LnhFXgc!=&-1l@PI!A;+qH-y>o;ibf3q&>ve`x5MaV@}b>!|aSW6)!Jk{ObMESFZcn?G_txKD2Ai9W@kRW?CpNE7!mV=qHKE%Cz+(CYoV6GNZ&Z{7=4H0Ki{3lM{p4|6opuI-_j&yE{C{=P18Vp6rcR_gaf8mE4+C2+?71VI$8Uxgbb0(47x5L74!bVh-c^*@UI=)`cxjYr2m8(F#mg%BuRVbH7t4qzE2n}g^9-)IbC(1pg8_|{V9UrMFu_b6AbaElf)*!#)q|>x$X~GMl%y%q3A1uiq{DUfK>$sWTijpaW<otk#(-8dIDKE%ti(F{@i1NG(LKDb}^0DcNX}KXa0iT|TlwZKO)h85V{RJBKb0X;y^z=~2WAx{?2B3S*b8!O80BZCTX$H{c_dypL769zPA8-p<R-D9Q4L(#ly5o|jJ7Jl=G4R-LdOu~^{tLF(M9Y;TN98m>-*3cRk7Ol?@h1jMi><+Zbdqw~phPM$SO>W<JIX7GB}$TgA!06+gba%llv8w(XwA1V^MF8!MkWLTUo*OT&4}h^4MFhulgV&XEz>9ehSo4-R_&PT#$042cU392i^tuhX$1GEbjuY;qEEAV9{_-qh&<8O)e-@PKATPn=TjLHYchJef5+y(f`r@o;cvUH10B%DB!J(k-ce63)o|{(5*UYe%3#JW473S(?f1s|5wr~N9x;$SbM)f6YMA<L#SGSiM5m0vmD`0{HN<*=FGsamZJg*Zu5ld5hhMy{B{<g2(42LAZj)J+{Zk{OT5)IEks+x;W%#OGZtJ-|-E|V}kHLU((e-jjm5!=)gs5zfh#2GPW{2BDA}Lbj!g^;X+D_LCr1SjQf!>XF_pXj9zdv^OO=dE^ynm$t<3(_K?Qpz3X;uRjw0usm{#BF`DgpL`N`puyo!Y_bj_=Zw64BrTl=>YoE%>N)pE^_)h5{d@_HfKspcz5{F+vMpleT!GC{9Mj<g}{6DjSVZ&ZB>dksNx>UJ`Zq!I0jN;tcQ(EJg^(R0@i}0azR3cXBoXJMm;|OqogV^0==k|AS_grD_)7&VRZW?v0KcBewkk)nI#+#FV?n3eZv`+F1kN7hU+@6J-Jf3d7I36#X=rm>paTg%l)CtC}2VEHdb;MfgJ*Ai6?#huV(azro}^RRHEWoT5<RxC4WkB<Y6Pot4X@h~59ONqUND#krSb`*j7%K()DWDyD=thx*QDB}uAVxQUQn{Ds`TcJ>N_=qsM7I?E?JNum|x!;dCfY{*sOR1?52kDZy*wdD}3cCd<~6_>B(^Z&&h668ZlyT1ziIW1Ui4(d>vpD_xi9;Qg(BrG3*E=y05NZWs&Xq(>FqMBI4l;*ODeGDh*ZBEgJKQL;;mUF0i3Z>e!GzkacM)D;FTn&@?fx`&L0JtvzzDJq^zwQ7ry8~Pe*rL2B3MlezL@bQ}z|q}=$DKT5fiIaKGiK|DnGnBE3#W=vqH13r;82#d6e<ulN5^(EeVQF@q0>{)t&x4wZ1_>485zXYMGMgWMQN_8EJs;3C4)LbKk-<N5DZI5wVwU(aGX%db0Cj~g|PGJ&b`XCl-P1=@{Jcq%RLPvffiO_Bu<s&2P@Ad9;}TrgKpvxXH7+l?WnFI6M<9$(A9%Dwr<<LO6+)Bc4XPK`KNI6@VdBbYGbfYciw+UoQ-ZRQ#{ZTvicV~YGBq@;=55VVmp1N3AoY#%#o8wFMVvDAHcSiB=9%`93b`Ga1Cg~(4cvo(S}xy^U!--J&aL+av!5dH@F36_imgTypj5^$G-6{WkR~yY#f4WeYB&<^gY@HFh!C;;~lNcQ1;+}$z&B(=FkfLBN(dLG#GiMb3o}5Yr)SG<n1N28xN#R;808qi~Eg4(El_ZV>c=(R;ukJKZI>|uA=6Vs&NwVoG8dSNm^1rk}Jgs{OI^%Re|aX!Q)h>d}b17#Pm^4dK>L7X+-^R3%SCqJc%$cgXU}X)X=^q69(c%n3=r(8L}hTP<6KFMe{HbC3+_2fvwuHV@=;O*j&xyDo-zv*bG8ga~DeahZoB*8m<2Bx0;jY@RSh36QxslEDRnw5H*e<48=`RWUas~FIKL0LC5g%mg@S24Tvb)SqT%?`>V!Bvd}9UOL!9%Wluf@HvT6SV-y}-Ok0Ld1Jr@0bT7apGk133<0u7V(d51f8@}FClC6IURLT_rn$S&As`%`&_XqHcGOgrMh>48c6C?~EdoqT?P;v7s>=&SZeEwM|gB0Ir$BMt95Mq6?ijl^jVSOgzNA5kEbavu2_gUIPn1coCb4-Z~IF-F_491KKd(`{RqRQIHNv05N37VR8Hk_}b>IlWZ04A`??}br%xD-xT?4?-OP7jj-(lGb<N>FR*A1U}#x%xaAC`&sSdj?RQhFOCv8q6cLVcDXOL5!gjZQl*<9XCe|q^F}bCKBrskygS!pe$^`RL#9V-xq1dd5r}hT@Hdu03GN!kJaRhVu`Sl3a`TdC&`+2WR%kG40eQ}fo88Gy}-aWx*g=>ONm<ZJv-34x0=M&@1E6-<%nB^z7#AneW8_+*TdKtAU$1fDgrG0k)wNY-4c0Gru8^xS~x6kvp%PBl7wn5EVXyo18`(TzvijDv2s9JnTAkx8Rc<g2RhmCoSeM1gOZs|yVL|avym7RTlh4N!fh0ZZEHucBZD390_*Fn6SnPn?_}mBp8%fz1EzfEMMLYPC=#=ulc$KPo5tx-jZhE0wjqt|>#anhwSt*zuW43Rp75Kjtdx~m3hHNS_o4V{gsaFrJ?Hya^8e|`T9BzOQDp(8S<hUXOMcZw1Q?1~p=C}UHOsgQIj$u%+NOtS!JX>P&Nm^Q(pP77p<753<^`-wXDpuYZ*#$*%{*#}H#)#e@i0LkTr><7iGnHxMaeU7tdAi+D}3ZK{9k}oohD{#HZtqZ-k9Q$RD1?uy~uzT8t{cA?K9M7eR@tKhHm-$e2E-X+M_n(t`x?<b;d>)NjzV(Tm6s>r{#^LLLJHTeY+W@p2(twDw)Q@$aqbg)rOiZHwz7#+#gq9qdkW=ZavPxBSH%JaK`h=CI*Q-zeeAJP)ZcE5-h7gMDmAb1C33@ICn?3bl9(O1Eww>hiGPXu!uz<`h(W2C&i)#F^3uu(5<MMlD#%HzO>+I4mjDw!4`;%WU=^?<szr<M&5`8iVfx=+vuNndFnFLpU^j@)_w}Lw%ztjhm&1ZHo3++3qTC{M-<PH9_xDflXsF=@@PHOU|9}-KwInj^UO7SEpT{<-3|zgF~!9Eef)wP&Ku%EU~n4vQPpDO!bQwV*gMEA9F$2=2kr^2xSm8_x3IEfA=jfS$1Ut9qd<wk_yrbV<9aA@Ve$QoNba&vFhe;;li0?GLlbq_G`Xn(joj46oU9H{DRkV2a3-4!WAH<?Mw@tb9>`%oq>>Qtu0$k0G<tTeV#s5Jnc}N4+wrHtv{?r-jPs=EaCbjHp^0$^S<)V&HHiR&VTe|%V%blZP>2Hqxw1gLj`<qN?3-!BV{_~t65?q(di$YVoYATm`zg?|H5?Gd3{o=?CN2kv8#a8A&TB<FaV;oo%=pZ5I;Bem_k2lWDVKl29Fx}TqtA#JR}(#jw}#!A@;}rRM*=pUNeyH-w-VfAq1)D7M3{e$M9hWl3hur!;r$0`?(Xp&29U5fKlLi_CMWEX5&(##ReF}T^tH!DG{qqM|NcUr*kUs95PW^0Cp&2dZ<wSimYmNyFk^<Y=Rne}TQ<|GVVqxpSn9KCu{qFKQ0I918)3}_I-^Ku8sJXbHh`s0^+k&f7!dziIUKnoD==+<&to>gysoSo30II^P!jtHsQr&~CS>IyQ?jnod=!kdm(+rCRIWyIY~wM_pJZws)*Ks1dRR#@p}=U4lkx>jj%Vhmg)V=XXBN;6*UK+g9`Q^(C3AeNjOLCym!bOR3&BYmYrbTng-M!<8CmgP)JilUnKM5j)<83O&BW&|c=pU3QgJPB=+fkZNbcbk;)4eqF}kGk5qH1V&K-O`fGMCN>R9j{w!x<Y!Iy?%`|8Q0aX25Mp&3)`lK8VvvBf*1;AmgL0gX8gvpc@^LEdSGmi~bDishZAE_#S-qF^_^fqeab7N)Rc+X7faw!PdSj#@Zgtq5+zZeCw6>v)xHD{A6&gW~&PkQwWK@$&3+%@;>TV>rs}lY&J1VR6xe*{`rq=cJ|+(#7P~mpiud6dY*Szfmo)1zP?$Tf(sJgD5S@T?x*l91czfR89y$hP8H(6&`ep6A|rJ;Cbhl;{MOJf@1s(tCkaN5Df;Mn@ynO(NA)*7<9UNBYpFPZBK?e(o*z|719u$v0q*3p%?(`rzwF$ze?z#rZiTNnW_%(>}{470yY|#wMa)dMU4``YWu{a!ZffqAG@z6Z*EZTd^<bmVU)_8v4uJVIX~b|jAngI;~FHL%7}5Yj<Grp`hko|%9+RiPuyQr(d|;Vgj_<AOUh-c)?^uj<iQL(mQ_;WVVG_IF(hP|^@r=lGqm`Wh;Hn+?`|Or)#~{NC_3nZXWUd|h^>X6v(#SzWX*@irb%!P*8QIsV`U$JJy4tZC?fiLvpQ_X-xCVwD@~I@ue7Kajk+=|dhrQ{OX>^407JWrxJhD40ZlX~<h}62;R^q7mXs8<li_A7H{>Fk$hCvNC}*>x8$PU&cyMir>~qrIoGT)KZ;?{p8Dh?K7|m2iP;oZB(Q0#)*p&k{rfppqdn0(9mGl|ku(?tjBe!{YD(htvbPVby*&Qp=V=*5rI8c@t8v>Po4YUf}eiKhmS^%p7F3gFZsID7gcH>d7{lc3rms&3Wa4G~+iJH6w=BQ;`mkWU4VADoB(m4Z!kqzeu;xr&cG(&p3vIrL)9MsOcxaFdFYK^VE$a{n-!eg?2yfXxW`FIDaau0|aHz0VW8&GP%m<-Mn`y(HORuX|a&S4u;um5fcst!o?!~)(41<|2jOv;9*77+ySM%=(w04On=kMf9_(L^bE?)2ZW<FFzl_bKMYt0fJ30Bl;!8qb7ILK7wJTR`bgCh<fcZN-V%+bToziVl(s(Ae0a&<Cq~hB3hFM_uBEweo2t2@@vnPq+(?JZ=`(fNpWYHU4!Pdp;mFr{%-4P(4Gbll?39!Hu(uyyM6aQ{<DGs}~^eo1*KFY+0!Z0TJUZi+4PGDsK|V>6FxHxB_ez!Tp{wKLL73E<^5pXYCb7qR(dw6u1z9Ba<ygnk{Ed+g7#l_|4P5G*PaI%1)aR00NjB^{xC3VPE%>s1X#z%Wk3`rYl30Q@tI7&7+<K@Miz%`-CXd=8XG35%h5O#4}?#Wa*iM;OA5qcl;nld_vuoOTY}8-Td@RYLZd%q#n0AxEG8%*JWVIws_!J=XW`thw)iX+^wEB1CSQ(nn4M<<Rh%FzbmHD7|$=1u6Wo^T~{>>v#OK<`ou6M4@!>*8-(NQ4LT0T0w~s}ZZ(Rw-SoWUl$k677kekvvhq{ihcs^F&(k3{mgf2lOBEG${XT}Opo+&_L%47DN+PYvKKMqYtE|ol%=<VBzv@QmEyoIFEieBM7VS>cXmGG7K}YS|rMi@N$8qIkYc?ox5MQNy2(FXocgFPV2#Qwy*@lkJ_6#el-+LygScC!Nj_KaoZf4PxqdQw*h4_#oL?N^9P~Fv!llBOo)fUog0EXy}(E&077de}Q*BQH6*Ia_hsPR3VAW6&jxFcLVUo0f$oM_mw@xuFFv`Nz!y2=r0luY_;P}+mWTKLWCRu(n({*`KgR&^wX{{WXR!OSBIS_IW+qcf6b6_5kq+GY;4o;`ZYVXgAwF(&EUFxR<|R8kGWG+7fa2JMClUMi$;&+`<6Zjj=*K^sNBbe;UOE2<v<B99Zb8uk1A#|{xSI0tXFJ6}43X56Ziu4V;dN<0?N7Yy*LxLcg?#hm$UFN73nS^K)uxlJ*W(r}~2F6o0h8v`(?MPpj4o+a1aGAn0-5N9E5ROTkWZSzO?Q4>#ze!-JU4;V0q4658A;u0@BSNh;Qo;WV!A%dLpOe<lqKsMR5p{yk*hIA=?A?W1LN&IYW&kE&Fb=GXiD^FSyF)p6OQ>stY1a^xxP)HvfOkF3O7Kj6w!Lu1MWz&#RMyO!b4Ne)rC1fh^ML$<^mTH+qI8!&i0_8EYCC7xbQs$zeVJx|P;@ABZv`VGPb$jz3R_LkikA46^-h1ieU1&0$D_ay|k@R^);L}C_4mYeS?W$hIY8Q8RFaGtntrH?jmq_hnWiG(>nuAh#IS*nIY3Lo>CPo;6ZU$Fvm-y;tl;z=HV!kkQ_tm8fBDE@z6mxV)FX2<(duJifIv8QdJ6`a0eVx!qgzBpp1MKhu>!u}8fFa(?*dfgUXOY(;h7AM_6c02hN+Za3@Jy1W%Uiz0XO!>`#uLWscA=DGCv9gz8uuniZp4lyd6&X_p%J>7H@5^HCq+#VU(G%40-fAh)_3!*;ri~PNKeO?o%|hBdqc&GvMJMXkMDboshRxzG{4hanv06rdD;GG3lEe)$RTutkg(x$o6&<aYYmwj*&gt4|Fh3U!208V!gtMhKSwT}$shrtXwNIAx0Os-?X7nUVSOU3-Nl0?9Dx#>0cNE#AflJ@5hEq;)@tp+=Z4N#av1s0s;=ZCLL<BgD=lIn32RFBRu+>0z#O%|v9+5U-?k#sN0Ulf->NgAir5s~#w>1`Q}dxFSoOO=U<bZ>!-OERD4WB2{aHjqewlYxBfuB{S83Iyh(RIYB^?Qdr%8mao2vjzo|`ZHVZ^_~2j@D-elHnQxF!~(k;`lVg~M@|?)=<Bj2}$EdVOhAN{%F;pB>R}xpEQid11P7FagUkt|=lL0)cbs2QqXAuWT8^!U=)iOB?dRCAtW@S(7+vzgTo|=YX3qVrVG^)R#Z63Xj_MS4OakK@SHwCRv`u=@YUx;DPvv0ToP)3ri<`hmP~OdvKOIEV7x84<U4KdJu==^#h2a+<@iD5w8xer=#Hehi%L<KZ08uK?Z@J!ik#fYS?S+GJ`AAr88NNicW>LS~&MF=HT!?fT~TNQ78|jdd#prg#J>T6)->qGImECw>ggAy1`+%8{IDCxu1VkU9q^nUjjoi*mJskBR2mY!_&fIp`+fbc-Ef8T7(#Y9qH$lGdwPDRF+)ZQ%o&0qM|kxqecOa3MO6r!gxg>ytf;iaUl0_uaMA}n)-@zSDynFh729T4D1U-G;6lwRbh5ku~V6Lg+9xKif|`ivc{`hcURcEIYb*3vW6c>M0g*lYP$)yGYl!BDe>~zy4H#+?e-LDQ3<rSZX2I{VD%u8B?4qk)?5F`Z$ld972(WD)KKe2xv<3q4t}P!=`o?TeR#F%l6qmt@~C1~G;WDJ=`&tycCiIrfx0ZQ@aEy1Ibp7Za9$r|fBF9hHy)8FB2_>-PUJr$mv0lxn(hdIxb9g|Kq&91D<ZrwZnzID1KBbZZ3JWKr|xTTVa-TVZyI7y%lkFzhy7T^zv0G1xeL{gL1i(@XJvEnWh&9z-BKBaJ3h|KXAC#d6Exc@X$3Xj6MmD?ta5RA+kN+G>W7r9o#gXYVS_+(zp7c>sfXdmYVFn4AS<DP@b>*PF14eUT7S9k0ZOLosW1OJqS)ILDjfvOK;98mSKAbN@t#N}Ge3J75_<|5JCi6X@2@BQtC9@sAGr@e|BuGx<i^Y->%?bt6mTL2kwB*yiv4B>*8h|UEEjxErmArCNA@KLDZskBoF_+84Q8N8!GR93!PQTlfe#BgO7%Qj!<;`~2)t0QjYyocDsRidvpOY-H;w$EHoe!!C_BJMDOq5$fXu|Ebd63rImAzvra>4~_(fn@jDj)03zN<lGqF!{;db)60UXr6Q~pwMP3}iv*sXrD@Z^U5=8D`I)xBV0`!>{&K)FIADy8*lAf>6I71P9g=-D#AaqBw_GxI-pkmb2`9?BeJu-m+drx?vRR}`V)(TSJM9RaKy`i-p#T<Th-K7s~>5{?RVgU@xZ8Sj;KjgW*{rpVx9eZT97ZIR36xDE_=ARooc%72_ozpHAdnM;%&m%oZ<mwQHiOP<$JrHKh=1TL`3R7nG!aW)Y%?=P3yYxb)ucoZph=xABQWKXSkJX*q&J@=WbK#&Uo8Fd|3kIcsb2dLW|g}K+0L4;oH@8nh<!RWN%3U`CtU(7~U*@Ul1!H!4uxhlKeIM{%$gMPr5L;H^|{O1t3`0fdH>nBhAM<nAvjZ~L9;kiS_5r)*%)B`$eZ)k1QY5?F_O2|F(fl>E56U?veK{aR0WmO-sbg6req8ga_HTX2l4bo0GtU1{<t}T%5qn6CsgPly~WCP+!?klJF)35L`<8Q04$!nw#^pffVHHebQT|&}k(lpRAw_N1<^7R^XIyMutg(fHTG$ERkjG%KTPNDx~1xM!-^E)<U)O-@z0;_un9ag?h(3}P_u$R4V=R6PL?tp@upqD~*+4^E|PN#f~Sc@YySWgZQACsJb3W~)FXkljjQYw4Wtv@08>n@h4Eqi3Hl~7TkKS^ru+g4n!t!!pxX0$v}uRdO)V?-0c6rTT{w=94WO?9w`W2sAhTlKi0tDusHk|}?Md8@nghS6qaInGNzHXPY)8t=52LzCdvXQi9FWT_0&MHSg%BNf%o)PY@oH<b{D@*`;2k>#oF@fkJv5=Ru2Jb(x9aSKj04Q0?Dh5;%0HRZx~hW-@vs=BBI;3M%6L9j3YZ7W08Jk*sPXbUCh@DH%EpWv18spfL-n?wb*9ZZr%sLF10vVQ2o=1$r3ejNm)Mk?0TVe3#tkvfSWkRHG~T>la?Z4vZ4**Tab-g;1%Nfg*L;1-vNbySqQsRO}-PUJG4{n_!FDC#j=EioUsesojw23eACX$=T-V;C>C-|HJz6^<Z?47?<uiH7sRLu>AQ6L8z4Z?<8O8`><wH>~WHZG$Y^nTbS7+`*j4pv$AX&4vQ|Mg2}p4NAE5f7tGs{^qrRJ2d3S5D1(bW%qN$=>^~VyCq*7ny5#kz%6shbjvy?L=bLzq)Ca0d^9S6z~i~_WpUq4f&vj8ja2l6bt4X-W`eIcY@+kVyM!_vmz-jc+EOv`uM>oXh-2X&q8)L|=f!YmYXp+j`J<$0Th&5Ep^5;C!%x$Qwq~mDFt%K^oGh@dcWb}pC62XxW!jz#KiXnRk)I&;D5#-X{5<?;ycf&0^9tIBMk1YP>7G6R{`Z5nL(ouG73U8p%@}HZu+3Jy$1+(!#y7<tjD!_pXn-Jub`R(;?Vbjk>m(fqcO4zT)tyDN<}w`aLe@d{tMH7i8coz2i`^y7;)jQ-$4z?+)?M$hwKqNQhioIkopUDIKX$-~z<hsf+lPqr){_@6RWv|&6)l)HlOPvghHLsn$nCk>82J8bhY#lhJ2|x4IKmEeo(6t6tDmYPw{c=P@cSub8&uzieISI}!VGuUU~co(2YVT%GQ}(~La`Jt0tZY3vf*0{wy9-g#?;Y|*}y0*rm5TYDoINlpMO|XHX>g?-{etH(#jtE)6?<j)!QM2LaDczCK2f#0#1`29cPWM@Qbp|AJQ<}H9y!%&+7rX=E|2w+hBl1_=165jVM#KXR;Xvbo2j8EJQCi037Y>6(1L8_Vt6~3xzAxI9BUIqGoYTPADIyREJ-!Z630$L!Ns113BMRa$l9SWe97_>Tv<rY&1>0fl51)Co!w|g46$TMEq6)OxEJ6tQQ=_qwB&@@Mp_Ce}8dzDJ)G*$?Z}%^%Uv7n=&8_j6qRyBd$n>Od;cCyKE^-$00jr1ElhI;Ip8bY;Ty`I(_n4Q?N<e7R_uc*N-GVehh^qZMn%t397wOV^W8Jq1kw6H45Q|<e7`p*RaA-kX_scNcf2e-SKsOOBkie?XBsShxYhH8KK^eyUS5hh!vv9A^F>ce-a@x@e;_eQ?NO&J0GP3a_r8=;BkF$t42bIZ3>o!Oh$qiyugBYtdX*%m~3LqBSk|<lx9KtEh_HgCFBAaKlUNXZ;9=T=r}T$gCM<;{}>KaUypgme2=@e#)3x`by{42;<upVJBdlvR^g)BxyKxwQWNES$fiHyS5As0&LHPhE-$a+DO2{)8uy}CF7*y4UOQp~iU`q`QUn_%H+JDsD)@Rx^H>2w$w{x&SLzZzWg?xZ*7Oy(Eq$P;@GfrNNrujz_mbtd|6_^pwNVO-!3E~?S2XhA1n8c@Ng#EHJj@9p^;=?Ih1IQNNH|TqS@QAt2~69|X6hYVRyP5VcBSk5ZlyQ@g*PLYWkZ<f(K2Kp%Y}KN0|#ga{nRRUmUwJHc?xr%yn}gO6*2RjE#!<EstH>cav+XmK}VVLWGo>ReT2^`jUe3gHIX#{BzwYE9LJn*u!_wxagDaZqY%IWM<DKx@#xLiQpjBVuJ?xVvr(I8L$AZnh?7g=)*ZSg-6sJOYK3y}>b%@2-Duu9G>*BYLR2R6wE;5rvlB7%-epG(ucyw+h6TOcPviV#xeIf@U>{BOi?;K$k-@htRqJlNnc+IgW@L|F%uaI(LT{k{z8Oplb&|m;n2o$_enj_Vw|)uBKaNO1V4}6ctj$;*33#!HzsOR^>tDkr$hHZN7ItCPI;2cO0F<+R*{t{J=}x!b;DGDht{6((GbUIEZ*nh1ZiN(=Pju9S1{Ly<KVpKEkxa^}vf_<{2~Uv9lA7W-6-*xd8eHctjzZQn0)J4V^$l29W3-g+@pmK-Fs%CahL?*epP(DlTQ%7;iOYyd=UwmFl4z{{;S;)SizR?z+ZU8l!^AUpWBY`jxwE5@8E7d4ZE(c;M-3Xp&X0rlvgP0vF0skd(%~14pN3AfszB=Ov#2^aEuu*#45TiF5_Y|@ab=2W|3Z5<m;+v?0aq%(#zGW{4gY^#e$vv>XbI`6nEb(m*aUgu^3*1w!WKI=2QU3+yl|;g{1Aw!(h7niH}#{}R_9LgrBNu)8|3;1e1`WNM^RBL8}^(Bk_~bop`F#K+Q21Cbl8B4Ig5-&nj;SF$Se8t9c>&<3P2G_q&d?NL#azbp05jYiQw^&%-FK5F^5Rsc@$;=mXCNt#Z(r(b%WRd$s+AYiD?+fJPyRa8AzYUrlZAd(2^pxF>d?LubK5WhV^NFHxph!MKM^{h37hDa(?2+4*^R+j0Sg(eufWt-Hg_^K^J%K9U>noyx;)<u&{p{#*8WGg_#@}`(A1I3>)+FU_kbYu(2ZhOLo>~Upe|EB?~42`5rxDLm|S$B?8g^=YU2*1P4+GYi6+%^X@sZ${hG1vTGEIgRA-=q&lu8!0OkR)){8bQiSsQ=>a4aJxK+407|%9LDLXF$iFmn{W>zF&)&W{To9^w72&+Fb=;cN(oT)y1KG%(M3~?EI_olG&{CtV-xmmM<)|saBCD5=6qOnGL0N#&O*i}WlIW7SV3oDX0J<3jd&f`#R*($~Q(%N9I>$WD{A7*>`SmU4(F>8Pp7NSAzslH?9(!<?HDo7oXHpa*N!}2eke8(VQus-rR|#NR5s7s7*8bVy9}sBUaa)YVQE{d<{TgrP32Ic5J4OYeV>r1@GUA#iDn^k<P)r6;U{D%90->X}PZYFj`-%-3F=LgN|4zb+Ku#lK=&Txpp*SHYHKLUd8>C(=FyIEHsUak}2yJaj7Xr^sp;pn=-VnPI_ieH{hH40c{5gnIDrXZP3`CBu%_>m^Z>VA%XpT>k6PI8f#~q<jkw`4N-kWY@_mWs+nV@tn)W0fw&aKX3+{>u!Xrai9N!lKXfYl~)lwzTLNdazL@mSdV-t1tB@}@fWRf2wKFVU;Sz)R@m1F8Q3<Z_Ow30fm|Ax~vqap3TcThu)Orxlkjh}_)mt9Q|rkM1~JAT$ot&rTb1A1OE<n~0?>OoCKm1P8-BKevOZ5mZ~bmr;O681HNM{*Os7R;#|?wA_v^R7fLl0O;n#M*7|%i~TZyr$c)Q-Mhc`;yf2DF(}V?C(Ne10Hn2mNKLUoPd(&(9!*z0kAmqQJ|`bx-~>ZzqKrLiR3ua4nN)HoF-{D?nnwy}I(n=K%z+>eE8K-*vHKb5s4!O0L0a%6l3FX4eolh&i}vS$caV&|hnr5s9M=*|0`VL?@>^RQXoCPcWIN%$wf1oXDtVl0CewvR`wxxj)9HpYa%}X5eSW#L-LR*6t|P6f%VDMMYIqbRh%GUQ0Y8Szwcvk2VEuUGTu}<+1vqw(H|jkaJ7J!ak9&FbYQc^#k4k-xDd~TpK<q_^Wwb_t-@XsgNlcA1>>Y_#8&Wm>Mn`8*dmGp;XD{WTi`?G%^B?);+R%As^`cR^LNcK&zDZ@f8g^@EF1{GcBOh^;OGuv?h{R!2qpcTntXW82Q~@n?$d%~6I#{n$GGV-1K~|!iHSypNqYZlwSw;i8Lf0qhcy5#gQ4Oe%{k*<7MDfyquA@vmsATs|s!M3SNp8s8pk+K44Posefeg1)c1D^<Q9;{y0?TFkjYkM%%2Ry6h{pKbi~vD{-%h}zg?Uh~(w9{rO1v>T-wKvLX9GBy&RgY`pJcHY(kvL@E-a_iz^P2q;RT<-rQ>iXM?C+MrtDJt2SHcE0Kbj}<!S+3!J%7s+h$8k6;zH5u_tuimx$`YLSu6(ZsZttY8#CSnO)>HuvtZ!0wD_@e5H}#i3P<AcXQd*ZG_&mThN?IpUZ$USV8{C>^4gt-(L<~(H^KzHNcyRF9OrT2r;%-Wk9qYEF}q^DGvW;Ivaa@<y;`H#*#RuBi_YY31x%WL{!D3bK$7`{AbhBBSN2%)+8Zpto|8dt^0F%Rihp@K^$s=WoMT=mOoI~Jx8OZIdRZ?lDBALQ#t_&P8Y@9n|oWkL4{C|qL_*yx`)&DL2PIVv}RCfxY3f|It#-)L1yi6@!_J#|7XzVr+E`0V;e{IY#x+`s^y_I#tN{?O~KQ&cO^btW?{Akod><9S!}dx?E?^gydsICycj+nz{ESAsxgSQgq$+6Ru@l1o<(5+XTNH~+91CtIUNE@GSl?&W&uRi)#mRJzAW%T9d?o_Ci3_3aBEGWL`K7K49S9bOb|w7ZNz(gN~O57P6mzroS1t4nbU^2SzSPsQ<R~<qIJQQ-I3#mLn-C=Fb`%&$pg_H>_<5xzam9y5Q0Y|y0j2#6b;HwGOK-L->|MR`b&+zg;LS<Mm5Lh7R*x#2LE0(nQHZE<9k!6w&jvt_y96m431UOhCWWRQHg|pBTURtzz%{+u<P3G%R{X|@g7iN<r7#K>EbfFdfXQdyWxy^>J(Mvvh4M|;teuh`{k1Gerj}vN}lyzFVK}nc)DJ1q--Yk`~MLX$0+Np2N7T2%6oT4*}sF>MjCIH3qG*f>{sg<Z}G<-A(WNjgu#f5aW2hqW1TKycGtFWHY9%==D`h-6(CujZ%{U(R9OAyi$`=?aieXdGn+g;V8P5`KrD$VzG~Ik$#iu`ucrS1zQdzd|A?y%D3Z#*WXh$#)2w5#n1>^&#CiInfg#ciCZX^T5^}m#@#;}gqWQK(-KiLT+B8^NzG#T(k>4F~*qo$(5n08<#rwHpxf#pcoUGIcz0(m|!frBxk?bRz(S-<^vuIJ_5)kr6&;Q40MTNi!i8I$_%!>nuhcoCq<sXLe{3JI$)QgzG1#WVDKPOYEhl0_~zp*3Uj_nmcHH6i1tvg@R#3SLg8TR0zWi(mNMrN6AI#^IDINXMv^?o*j4?aoFJmMa3O$X#kK`;39T_D_{6E2M1nULZ!PN!o&S2`y6ztRk+P0em7m!)dJ%8wLhEV7R(m{=C}--|+?u=|kOn(`7M;I$jEHE7|r@fCQY5<M{}sJ@OAN5wY}u%)&Lt2rQ@`8R~ZGqEc~^X0HPif2HYqTSNE9FP(UhwD=K;9T{87h5pz`9CxAbwp<hoH9=I5GD*mNJKf!|Fi7S9{vT{;>Iwqfk1=t93l5G-`OQ#?)AgWe<xc4J$e^W2Bw|v;P7eGf0~rHqDlac5bj&9f|6rvICs_H)qHjP{6R*B0juhTV=&cTe??=*v>6PCS$Y!*OKjn2;63rXZD0K%n)P`bgFv$loa}|K#zxCvt2WD~lWq6MR~9~&I^gaCLjKFUXxDyes#HQ=oc*w$IC`rZKi>YAhYGvp^-y=_5B=8D_J=<p$Gd&yuHI3pgyit~=ct5QJiWZe*m7Z+he;|<Id;&P1jq<nm$KGXW?jOZ<(d(@Kns9Rxc}IyO8K;kN5KkSAz(8;Ne;0n?jFN$7~%R2L&+M1+l$mJ$!E6klMt?bIX*=U1*V1sxo1#Z2(ywDqbGnXwNeSERns3nL53dWAB$1SfXx$+_-m~fgwF6@%#4M7iTq3aVee8q*89PIRJbLPF*#>QPYF`0xndO_&q1l765f2Gx6CcvX08OX>D66#db!1rHQbVYB(9Ad56g#(CXf%(5^*OI@$fvFQ#3=_i|0A-2W~xY`@lm$gt;|*UJ>CUxm2a&5f?f@*8u(u$uvafb{i&RAh3owOZ<!U%z1=yej?VVR2t^#31TI$2bkwPeFBj=dZOH);043ST7K$^FUSnhQ=N|Fqy3gmSOLSBMa59(BKUF=%m-9a*U*ME96E!ctANyWa9$dQO|S~4Acak`F~xnjjO)>a*D69OKJTV-1Ov5W8Y)T}{50j6+p4w=UkMIkFZf4<&l4I{=<R&s??Eas^4j+Da8bpGo9t+$QSw<?s+)GZ*x*?zv@EI*tcsUPO1gxlDtZh@!~L9(W|52X!Z!s-W5gO_g3(5eFEm)wgA<5USX-P_F&kXgkybn*gmKVOcNWiOY<4bVXhw@mP;$zSn=wXn_^{D6s}wmjksuKAE-0FJ)(}qGHVE~^*L5F-bICy1@Dx;p*%D&A$PP3lC=)ne@PVi>Ep@1j1(-Tf=>!<HT1>UNytxja5=&_FCFhxyuEB`+x(^!Ir;*5Bj7++8=p<=F$KIFM!d}DXr`i1Z-EWW<Exa+6WMWD}IWq^3v@M=ieuTv<v-;*t4L+=mWhekf(3*A+C4U({pDL-0F|&d44^k6cLMP;9R)4LIcl`w~lbhUUxn-+>maq(OA)L_}LDYMt8d%L$n@^j5>NGQTqW>E@Ufo7V1#*dFj3Imte2Zp5#o_euK`4<q`)bRgts>EaT_sQc2GJr*Ddur$2q6=OD6*6;XyZDzmZ#5xoiI5!uamM`ny3VTRD!DRIE7dQ3gvV&EUX0N38x&gA*v6HdvFe=M6;S^H^aImZpfG}ZF}S2^s$7B`3wCXM#Sa;VWO1)Mcg69AO!4jfi~5Ex!$rukbrbDiWf#uxKLaa!~7dC_Rj1Di&Es_<8$*&$HmMmBeR`l2cnoyMk4%#@XIIy|MF#)r=_T%Qb6!m!WChThMVSC-Y7jSV5C4(S2uhvB47(OI(`b_T8>txZbGwXIJg<gFr1DYL_11`Y`2=zq@@}iz@>XZ+ZFW8S1OVjluN>}SBICB;xaYBc!EA_|5;G@5CA9et4L0$%UAR#wD{sSUgtT&++V*OkW}xFEwHWIDNS1=W2zuqGT)Mx&&tAOP~7lY1XE_L@vuM(;gKlIHmo?h-;5flLhYmRH-~{oAel!35IinS*2YQKi3!QeTQcFM;ahwLRD2gk!M_<i5XSR<k$HauDA4Mp=OeY!K}iGt3ex1GUW}7v<q}2#?8NmEn;l2v22{JD!wGpvTYji6HuSec3RED+nmJMCag>K2QEDp|Ow-zwWW}4s7<|IyZx<X3c?s%i`M}T_1I=7$TtOj`BAh#M8Hu8gHwCE}CwU9at3eh>96~{`FX60hGo}K5iTY2$<uTiZYrqzV$d7{`7-YW~V!UM*Jy(wj27KF3A!W~aosJ@8*_d)i6&B&fM*Vp;KP9HY{uo3XDq4r!#YC}l4^5QtT1{?(!9i}K5z*m){yjnK(aD|cBLj+6+>ZO3rf+#YKH*6V8Wt!_IG~U8%;H#3n5`}f{vdV1>o73f8MnHEROxXk`#RgvCBU(DXWCyQhv#DodN->O(KAn2cRmP^gU&oHF*Dtz&!I7)=(#7Iez;A~Wf<_iXsp6z<Fp<BW~*;ofXwy1bQLhQhZin3r@fm$YB|iN1_E5XDL_jT8f%Wm;Pc+5l1FUe@(hQ(JlL?oslqiP3J$8@+Y7+~p{fph3fut-zw}5FU`xDCx34zzqBM_hyt8Gy_6XijpQc}^Zqs(;I4x2~EJxI+iEI#IM<W7IJzauZXM{PEJBv2X{!Vfv1t#0PuVK;yqria<rihVvr4@Y(Ae_{o&9l~Aq5l3b=HRr}Q_K}K6VAF84jyvF)l8-5F7lKMb`ZWpM=CH-Lu+a_Ztb7XOas&m_T|C|pgD3sbQneWA`t`~my{)*q6|`6qUR(w+&(Y0^OYs@Lx2vd6q<<&k|*H5CF_*SZn>NN+~ESq7)dZ}yqRn;yO1~fV^twEK6z0NQ3KXw7(B5zE>(dE-{wY0jHE9=PzC=mgO+o97*Q19`y^f@TRW&Mm^FunM=!RZa7HP}_alVDd1eF#6E1lu9a-^=O5Ft+x{)9nM$aGvX(QO6;ZTWG68-|bfR=H{;Lw2=1ULK_>t<d+JdiqDLG<z;KBbUL_n5#$^yZ--R#=7gW<5Hv`LDoMAV1W7j)#7*U0V`@cc4BLU(er41a^UlN6!yTjRH4u>lL5@gU5Ru3yhD7mxf^)8NKO+$4UgIF`yL)d%U6*e02$tn*B^Gs|Yt5SrNyBQ$4y9h*Z_kzVv&9iQ@5{nytWx%2x@aOX*Hj1yhtLdsgm`zU~KdXalCkQ`ADC&PBb(;_AU7b;bLNMZD#x=CBtSj$a$=W2UK+<~ic30C|uLA)1UlSZiPX^79H6CX)zYIpkwE9e+&7IQk5g3o_&YeNvZ_zT{E7c39sAgdKc6_A2mG74qxW-kjKR#07J6*LVYd;PjTStl(fnH>#1R$YjPLWp0ruVJ+&xxTK}%ClUO5t*Z|;@fJl*4?7pJGz-jsBmsr6JOKmQy;;dH)VYsnd^W3RLxkETnMB4dhEac}Ju#d&8k~C?D|%e|Hu0u|j3}GS+}|jo2$_BRqP==cOuj%Nn8K(xIg$P|CP`ZULMDaDDk|Bc&S{R90($nO2Mtn?Fws}D3skQKFG6QMjqHFEOI&aYi&v+JHRNV`{Bh=D9!R8r)MB6?5q;$*Buk^8RGIf&+&rX8p#!2IBx4aM7$hsR#*V1{CWNGk144v^QbCJkusTW{Xh|O=hK{O2mXF$dEup~(laA(8Mmg?cGw>)C4$_cCS~j@CBPBYnmI<1xj*Dq^sj5}owkNFV*F`3y%)tEPP8Uu=5Gsl2@RzOeM0M6SPvE1l#BRLC4?c%^P~){VWJI2YXiTl-xd6wZJjOdF8lah<;(Vx;fvjKEZ6L{WnGaTr%R&@S2{tJnblfl4`O&ekP^Ql`BtNxEED0vBu~1L7DO39P_VT|A39wqLX{c~|X}9%NM479&YPG4VdNp90jD{F5rvoAgs&3#30+l{HZ^{qVWPqSvSoTwPT>w*skBQ6V$#69WF)wX(ZCFC!eV9d!Wn2*)W8#)Ked+XP_QZy2@%U=)_~>y-0;f<yE&JxLW<2{7`KyIdP(EY8?w*_Y>U0?uLBo6U<LD60<azT_k?4ReBA|hZem54z5A`kuvDx?)zsbQfPXVf&ER=#TFfkwm2N=DziPo@zu~ZLD-b5Ub_`RuN60(}aS@cIx!q!)S9C2Swt;8;HtCpB&gbtkX2`PgUmIMz$NuA(TgJsQ*%R5DBE*C~Wt)gP#<V(Op%ps?jrE9irubkasD+1>!$r&38x(2+9Cd^k9wW%n<IHt^-pB%3!%D>aDh#w2KjI(FP0_4h$Ff($k0!#>{%1$IK)r)|FsQ($OZ`j?Xh|I^ccLH<&l)}fR@XS&p-ORDi=29R!uJ>>yJg~VEbI(>XCQA*R&$Li89MLrKmDNxH+vtL4<o-w;=-@V3Iv@0$zhPAtUQ14nbwYLvd(~8N2%Wsh!2AL^tcx;aMuy60bN0QsJ-@{%Zpq5dM6`UU*dP$&;4j7D1Z-vz9sf;^dzMAgli23~7uSn%W^5DJ^3FwEnGC`ZT(P*o)zSd2ZV|y+mbE1k2ZVyDe67TaSSJMxpa54l<zWtT(4jr)eQTFxfGWJK4JQ@9=jf8HnTJ+z@(TdkOFQ%N;3OoVDBT_#Bg1M?n7o&lex3b>!obhJ8W^`=i3|>@5*9kki2oqU+(v;D*z15qKbEhA7&juzd?SMNib7=$kaVPznADhhlpqHxQ$@lY5yb(BpMUtv|FnxID=MfKE^s9_fRcdka(!o$k65z61a`n}9a$pRONX~_cQJL6Y-k-N4q>TzGujH#+E2Dh0dMmWOENDRpgKO^k^_sunGb*~=5mkFc~&aM)1-&Fne%G^0;sRhdHd#k0C9mqSpIWqzPAHg_Xs;aT^!FERIVB}fSFC!1u`&egFIZIZR85|svm9DJ*=7k);$8PCsYDf7O=>b?@s}8;3v)_WXNJd7ZUgJt@a|j0AStuUx4#3Pr0`@2-3GE5J5+rztx&UiAi;~NjE(U6?#omn;JC>KggnRllsOTtz-bD0clTJ?5Lvrz2+#mq9|OfX}g*ndpUpVJh`V^GdwdKZ2Ai-0+%7-a4~&X!o{Y>R=A7X53B)!YUtrwP@73;-n|tzcG9vuOk;HGCMYylG&w4Vh-GZryb_mS)e4>jzK?$haU|d&IiS~f{E39h9MJ7j6hDc96o-Xh!g+}A13{|%K|LNFQ23^Vft(cHnxCrC;X=h-XYftzC7(`3S#LbaDZMju2n95!Jpp3d72=Wl9VKgMlOlSOhL-#2IOR8{YT^h16wJ(N^qsZ^@~>{M!Aw!rQ#`C!IQw}=%!J%rk@ydEng*)`Gd3`KCb_@gtjmn=S~ao&sHCq(@fy0Z{2$k<{>T?_17)k(36dSPo@L{~`!m9`P}0cE!bUhzhg8ifaa~Um_x&upNoDb>g+K)~y#;knd)WI_DR<Ro6HDo6wHft(Nw(3X8j0u@@1_E^cwHH(ZX6mwB)5k@0RyNV!#JoGv}eM@M|yv2$)TvBv5j0o+~@Cq-v|m@KxMW(r-lH_kDSBHRf~|-XtDopm2V9T<0^M4#Mls+ylc&<9=Ak!_>BbYQg4JE1xtt_g`>+JDTlT``0v4Y4cG)N_Twj{$TDwmO3?Vs+f{e2q{l$>f8Q=0c64Gd>EUw1Yg#yE`vI=b&^oOsaW1M=i|~Fh5D=@QB{#FNhkmOe`h&dyoT>O?OB^ZWl^<m&(b~QX!$Q!~UJwAx`0a%{uSL}4=KT3LIhkpO*lYP&r-_h`MPUo@Mki%qJSbKEnCnx*VuL#H0*HPM&PcSxzS2%pr@9fn00mE`2bxw}<}1&p#h((IZHDNk8~;S09Eqr$@3Iz(lF8)<eMK5--cWo^so#6A!b(dcBX?LIiL(c8qin2lrxT5!c3YIDxNEgwGO~%vCn?M27T(4bwwf2LYS-F60#Ep;`P041QaMogzA+f_jrC}$$?@_#DU8weY|VZy7Kk*eDjJ4x`TU^+T)vDo$p;cyrJWY!ytVo?2b7-f+Fynr79px{g#34~$F??zcm<1Gx@X`7W##ASHlko#E<3W4&d8jH$n-&NjGJbhG~w+Za8<Nu&P+tlXLjXp8^q|(!}lNe2Pa{R!TtuOL3_0op)L(h>~FLW=wEGK>vl#i=z!)+r+xaewO~qD6i{k`rf@Xbty!$aZ@^p_j$(>GUm$B__fLXJ>&EvQ9-_ZhA}i6Sa(J2Qi1W^o)i=F@S?>&o)7*ZNPUZWFP{LXQ;M>0&dT(axbRHUP3mS-5>>+HRvm=QlG8;WwSJboC8J*r=x+CE2HMfb26xaOP@b-aIX!*%d{5@O<7T-X>P?M0w*)0W*8$xul`Y%cT6^sl#7_Nsa*b+kLNvJ^}&AQTs*A+t_A&Y~B2b91lT8b7hyRK*`bnIIJu|e~5EU*_>h&NpM-Qn~%00TtTkG#kTZlJQW|2R1Yu7d~zyO%nF(Zw)|A^`<4P<K29Hg{h;8?^i3cnLi2?arwMPJ>p*-Z980J26*PCD6YL50jXQ%#vh*F(;d}5XAZ(R6_Fx?-;Ro@+_8!A{ro8UP0T)_2U23S}-rqEF=TSDu!O;VpubGm{~0iSk9;GXNlN;^Qnj!CE*`JQ{*%Neqr`6NQ-MLxDPpJA<*WME51xko{Cs<fy{=MoUSg{$Z31v5j&M@2D_Fg_;OahRz53=C*Mf-c?+T^R=$lQJ&Nl~brx0O-UpP<nT&p*_dJWmgr|i--R5V$@uY`kTR6Nzwl7hpuFo3_eu>3SCEn047!sq$8Web#>2ooqzsKamE7)E2K$>2-SKmr6#{F{(hV_|$Io3BCvc4fswM$IbgER5%=Lyo{&(n<>jP>n49bICIX?~|C0Xqm?^@0_fdzTk@LevmdY(Y!Tj_B^}1fbcljfFN7v^A3;gsOxjem~BTvjl#~aElR6#?^=@YVgdffXk=eRk(LIqR>9vulD9yKf_5$tP0ReLoA90Ya73ohi3w%0xpJFl!z9Yo3Ge)JBI71uut`x!q!7-f%EmCG`MPVBej$N&_hT-0ldk1!ogoj4fGL+zIe^csDQ!xijG)ra!2BW&vV{is#q)}8V_XefZJTT33Y7r&vPtN_awLxT=K}e=|Uj|L59m$5n@6E0g;`R&1W%yU*3d&N`21<E^wI;PQSmex+*?#9-yL_kjBcbXWvrw&l5qgoGE8n6Rl0{I^-}?Fe<Ky)!&q>KsU4`v=43L5E@)Shf^uEn?@cCW<Sim$8+Gu`0G43+1r4b##ck>532_-mZeszJw5Ky90^!Xbu&l{TpR)~fX=Icp16E*7llD-bbp%|3O5(R-*iA7-Q?!E;6Xw%dLF~h?l(B|AWnA~cAv~83-EmwUDr<f!L{H|PG=}jUduqRGiAA!#DTi}E099!P|SHrVw!c)B!H2@g4mANYH=j;$O%bIL2e2$Fv-zPefK1wc||$04f4_I%dI>SNGM*!<Gw1A&@Z>=MEW9T#3<~-8il3t(J#XE24Iy;wY~}Suo^7NyI?W<$eFe0tKo>K5f^JX8l#xa`@=FxQAiMMyIg-FS#-^N>f9RQRA7T54gno0T@W3PNWp>T+LM3QQWO+rO@R^495F3}NMp)HU84Na30VelTCQ|p?gHHiUhfXTNrb%*S%jrH^DM$vRyq8dh=eC)63~`C;ZcB<k7aV9UDA)%tg>N(CBl)+;k`X5Y~1O5$Mr((coVyX6Tcf~m6B{K0}CJVlWB#Oo+lvlT&Fz6xa>TeMX4fSxq1#6{!<Xv!<D{3BT3)yHjvGPd~<{ZJ0cOOn3>#?0_Hi#V_1=D4y$r5a`>u{Kx6g{NB?@B6R)w=vYx2(Uh9Sz#ueErqWi5;%Pn=m#V}B#GppR)4Kc@MB6n5%Bq{Z>&|vf6t5;eRluo=Da07|w>aNLi3^D^$9L5-S*#<7O4oDw4>TNA4k+6lTC9HNX?v!=?;k*+=S3Adp7U}g>&-<f1OyjHiyV#FAEZ`_mBrM)uHx;S`U_Zx#Q-R0FSc5Uus#&K_V2L>W0M$hD=mQt=2KLD{b}j}dgvHGPb9W>E?m{5e&pr+uyRb9tdPuK{u;bTTWteIRNjJoqHoPH<$h9-VB@@81@^@DY%GS(3L_+PqLgU@C8VHFTQlw9tAaReZ{2lDF=sLnYV{eEF&;P9B2E!UeZn`NCydq+xYQ|XcS!_x>Nvht{PS+`r?8FE56GiTnW(|W`zFRhLB-e#pF8?3Fq}&gz&LO)Q%=7MNzQs3;!8TpyLkI6F22~=_wiRn8OkwR!!iR=n*E7(+?$-T#q~$(h#|A~CB@!w22FJWC0nxcziQl9PI6FyWu+r;*s_G=&6nkDsK-T|n%xME~z<?SdEksm1)_87F*z(10Y0HCY&O8{oKj;L!r>amjEV3oat_rlez~a$bWYX%#D;`t2Yjv7CPn;kK028Fei2Blj*L+e!EN37C$&@7yuCgY_UT=+{@?lnBNe*!~-~fJgs-pa@&;=O$=Mlq#7{k_3me2DOYYDS$kw^nO^@dnq4>WxN>OuSrJMfS?2PlUcuGB->D27-J+6PBsp#R2?EeMTkP|X{}OjTFQ3i5GBNKmZYQYM)qC7)jr+9wW+9|Iu-zW}`ev;Y`xW5LMG9D_0&28BGGSt*@#uD(x))4_anjy?!L|2*$>cjxXl$p`^%jH2?bwhlWfcc~6NNJO5<(;FQkj|fH8&kiXbROgXMI=HU~MPIgC$=d2O@6V=lude4CU}8nB6*gE|DLeo{U&<LFqyAyi34P)M^^8jP&}kfKr8bjQqm(gd;Lx>3ZwD7gs3htH%kwW-3#GJ0@PrKSS?mxJ{AYES()RVyG6MUm*=lQRnbk6{bH1fhT3M}yMJ#EBb3U}vr$z`?`4M#`p5?(Iz%+!3C=85@49X{RK<|3nB$i5{(Y%zdIv>sDWk0*rsLWh`Wsf$0NJD^no%OAKwjBS;HmjXA458T^p^Q*6DKn2WyWRcx`q2U@E@Pe1!V)sEsGmiTX>1047X*C)r7a}LEb$PnE;brzLLg3OfXBcn0p{|3%grap!I3nQoE*Nrt#A4JdrIomIVXMg)MQPQtK2tjZlfDXt1r3g8FqPaPTOjA3j~?w4TMi7kUj5O)}6E^o!!-G*V(LPtE_uco|c)q^zZLy2=i^wpBw(Q&+q3u<^P(^?*sMpe(F4ubyt7OowqjKouswP%yx=w&X3uYE6HoAxq}2TO;&%6yIB|h<XeHVzQ?fwOJqU6=!92Wu0&ZM3~_A1f=lFz93PnHUDU{BfhfM<m5Qm<WKyEKA7%sUU{a>7yOsyTZ|f|+_ugA_reyeMPNhEvWAbhzMa9svf*KHGO9R>C505n`634pNy%2-tg@s&bVu%H!29_=t#wD)H7-Ju<5bQDq3mQ7MEZ6;D!0~%WRsfC8reciSfS}lNHDHYngYSBb!Ach&Bq4Y=u&P~P-04>0#d7(UlyIdJVa7U6S4dPO8!C}1W6EseC8kuLt`si-phZBu_yvJRY;UH3CWPSfF_4k6ujhiHna%2Q2NDoYY_uS0`}kUX;>&dEENC)a$oE54x{fCu_O6^%SQCiFD4^Xw6cL#t2Ovy=fTZ~104D*Fe5}MeH%kB%K>?#c5EK{_NrlpYIFtlQnr4X~zHT=KjFU*HExAyLmXK?g^8CRrt2EKuIPjraw{NBZqTK;BJj=5TY7M&x)36F2!eJfCH7D;Wv;Dbgbo=o&%&p{{Rbp`V(Wg)aJtcCPQywfqzn$+xL7tF1DkcugnsCPfc61OJCSZl`JHu>E`!QQfk?-TcvsgqW>T?@&8_io#c@*d(b1X#T#DMR*XsB=~%IejNh^%al=ct}5HbmA$#7%tS|Fr0<+W4*Suo1q@0rrgs@`6EMD93=E%hN`{QkIk3JfVaPh#U_5*={NbR9OjXWcgw#Oe^?*;v&q}y=~-1;&7gP1s?tltht*;>3*PG!9g=aR<7@T<jjnM<c4#iy19+x;|(1~px7J-C4d7BmqnW_%I7JE3grWg3cATHO9K50(;_c)K}e`|+?s^qAb&|?9Y$|^Gwjbv)~l(vq01D<Q+oFughr)(n}-Ak>-NZ547oRQi6@>IuR-*wgkixLH_A}?BbvW9EfOAA(q^F}zu7co6?N#AhRuL1+Ml<frT#YsW5twkH%el{1tLE*FLGL@+;K@}*Bcd|4&bx1XvF_fhwkX{_*fsfg)?8l`q}jw13aDV%DqCiO5-AwypA)e0kB>e5H~0Q%h0BRm#0kV&Y4T!)Qnk-H(!Xmhs@LCdl9@gO`jjalVN5=9@BK~hcq4ZDte>V-&R?LMuh8a6fjU+{Cz3~_l+Cbz09Nl+Jop5CcF!bzwp;lneqqe^$9i-kL6R|_JSbC(G(i?;%fHQ-W1U<v`|~ZJ(o!Fq~a0sOf}@2j1E`tUG{dXcA%z39>=h0`U{t^K4p8E8V$#W7k;HUKoF>;joI))N48D_?P^a4%>>Gel#r<|{e>Q@QCCQ-f;LeOQ;FLcX@6j>Q^Ac^s#K^Xw-Hl%B7wWQDrTn0Z|M4$KDA`XEW0!|aY(X<w)RKxI|+mFE*mqkicIzC43?GbkW_rj*B{~VU?vDV_rb}le0Ut?Pq)n#kBYC^e!L6Se?;0U+>|l*i3#A54kVRgRRv%KaXtD7C{T;v%uyz4!@tG$ZU!g0)@$1A%L2Q($3Mdf)!=d%x8yiRG6~T&kHpf(-7#h6a00U0LGOMb!nq5T?sQ(=P_R$1(5Kpv+LH@yMub_DFBn#4N2VI9-<X@P?)pH9#S#qepocQFhsxh7S^`m~pZ410+KzbyxeB$f;z(^>yG&5)MO`oXqt2iG_@<p&FSU7cs7{$14u8F4kmZ7%vX=i+t3anGr}jH3sz#|48B9mkog!l#H?JdNuh}to(S*|%;kHhBdrCB}5zU0KfN`kO;U5VjBt2ChNdS3vW6^pQI!lsEzRrx~Og$cJr|qnT4NcF?=6p@~92LgbNincR#N%3DKNvs7iR@6HGSim6sf6zjxKXaSUycV0$i`*BkaK-Ms@<Z96$ExP1TEYI_)r9V_^}Ov??)pLJM}`MF%3BaDk{UGEPl%f&o+24X+>HByD_>y&{*+by+Be=bvzU6uH(1{C<incFW!%=N^k_COBoyjSc!RJV1<e@oMeoCBu9{?T-ziidbhT1H2!|61iG4*XeJYwat5%2r>ux9T^FR0T7_x(OgFV3_K3m9u9{yMZbGkk_UDucmm8M;>R%rTKYvm2Axmz{$q9r{$C?Yy#qd-SR9Ng;L>518A)VUiAs-Vlx!za`r%qHx3nYS9AM+qGjC3;m5pOI8^n<x>W6Tx=+r7(43z5EJKv!1Oia8VWEWeocIDL4+h6_qGv&aCS6%Fg+0fp!~b0uR)(40B|K{xX;xsY#oQ{9KkLb+#~FaC~NhWj09MS%7pO-ZMbvN3Y8bf?p2b-BlSq`xoFoKx~b1;KP?$^8|6LFH?fV1@UDp1zYpz9gbbi9z$TcdpurVhI{UwJd#a(n(S4S>rQe1Y?Wy0OP`V0oyTIav?c})V0pw@Yb0;&f2<Z7aP{}M5$)ltoCEz@sLWKFhkunkpev5x)eSz-ofQej)|@hK~LOXo!-7=g=UGF)cIFAr5u94%dhqIZZ9j}MJVc!Q(yQGBBsKOrz30T3xgYU7%QfluvNe@jIzl$=UEJ*Q<5lt2R{}NXve_}Ca1x$5V!D6`yyPV0syHC!6JN&a9O_|u()}(l-dxo8R1@jWMH?EtuWHHBC<~YMLRw?QlP<UF2ADR3=sZ**GD;Mdg2~1OX%Vo1eG8&eheN<5jG8bu|A7^G|vf{-x+yf(2}|(Ra7tOmkM$&g}y?)r#GHMo^(+$GchXzZi}F2fyXUBR5b;{W?S}Zvz}m$C<bXxz3}jm!5ADe{fy|0>cE8K67dT|P2I~RBl_jLR_iz6qV3Y{GBU<G<Y4|uY{#;2AvN!+eJj3rt+^TFgT<jh0QARUXJO|id+FS<O3)Pu!it=H#?y1zsBNw<RSa1snwUYPdyrA=H=(fz@&L{=;aJQfZ9Z5m>|Up%P>&2C$d7Ah*K@$%CNr7FdiRH4uE=cb+S@}uz90kjxO$4uaiG8&H6C;SUJ8SN@kVog)}tSv$U-K@^HZ<o?O;8{CdC#Brm&J=L@Wy}9sP5^^kZP?uT^SduiX5GKq`Prs6Vf2jujXV_fWWdx304Q&-p`XBTK~$PJsc@J5M#sV`I4HmWNh1CfKE@mgo3ErT*W*?0(v>U8t@V^v6zh_!rr4$KGf40DH{}&u$OxgwSb&o&+~CETPV9MJtJF-nx?~I96b=Q-l*qd)*w`Pp}omt_6fpy(&Y=btjFK0-!N0_a#p0uSWLh_n{Gt2PlM*$&mwdMx}>nASFS8qO$>bvqW&^MperjzT<23@0sdlIP(ivekcZ(Fwv5%Cu^b)O@yMX^Zeav857DGAOHn7zV2U&8364wm<6t@vj=4r2^?g%<4TPDn?(s4;ihi#uj^L}s2m7;;D6|~{1_2Kq1d8nB~gtJN+@cIO8Uny^BWIhIx2hq4B^jW#Pu+3{3Kv8`fROX-ItdT1)?L1#DMe_t|U-i_DPP!D&%E*2h1PZ<r`rWC`#4n@jl+ggGZ!*9zC)0%nQRFkb1TD31cunt^Q&A2w&ex^S>B1Ay-;cx8dEc-x14dI3USiR*V`e61(Qy+O4)mz^7eR_afoN$sXGbIPS^c@X!Q?ucED2E8Mb}N#$YI2(mrS*>Z?Pq{^P#P`-B^0*uJZ&FQg0pk(wWubV7)73(zOu#K7e3LglKW8i2ET6f9bvt&6fl59lYE^K$@eNcu!KG${Cfi>SIn!=r-6$+578*dfV8AKJj3+;{+RHv*3w_pU`hMTqAd%7DI#!;%Bnq-~FJ0pTT3;y1o%3xrlr2?cd-j0CkKB~rNKI@E01T|qQ11Em_*sO(iuv){%2H?L41+zEmU`@_(&Ywm_DsB-O@K8fLJx2KYPd)Z5EGDOZm1h4G?GvaW{#QjfB!V+ddG37Ql;1WvAU>!xcHepY0#JgrkF}+QlvqucI9ZPe8RMP-DW$aWuQyuf8m5Xbk>>3YZ*2<x#4V9|mj}Q)jZx(Cq3e8sw@l}CUn`PeFRZz`mn=@J15o1NYTy7i@HRnm^6$ja$xg<jUBTh`Y13cL=(5s^k7?sVdG7$bwbEp68)z8iS?CYYU|ujb(igh<mVN__6NK~1tmsFzlHqPci|lFyU)J{HC1l9n4#gPa!A&k9@$R@v##yr}SO4Z$t|ioDl}T$he#8@F1vO!Gl?_wqN87_W@O@FuqBM#r?1Ai7>jHdtY#REtRPS^=D|h`rjVJ*F2*X%VXwl)c|GP2{yPjKcrx6NpETQ%Mib7&)!U9fsq2d;BqFIunO)j{;Ugoht*Bo0gedtiD1KcCdG<_|EsuI;ZByw!7)<q}K-aoHYV<+Cg;?ieu!$Ia@BEDTax=dU`C!D-g_=75;<;n#4k@c(JQPu&p|3t)eZ|o5Du3wf#((aAXt@Kh^(T_U-)*ZICg1|7ih1W!U<m1o9cRD92X4p_+n`E3(AE>Dwz`Pch#WdWlUq|L^jPIVYQRGkVJ%9MzUe0I-nodMXEUWcD4X%We5H9d8l=;_@B7iXXzsW>tef2^~#e#a=cm2```if?YAGH)<u4^P}vQ9$jJQ$eI-;oCWly8GHDFiye*lz|{%PSs2C-%Z%{-{)?A(3(l6v#BYTJ<^jy+$Z1%$*N|Lw7I41C%F8H)dL{5#aZauBds-2Jfunq;_2o^JT<3Aa5r(kT?6LFK^0V8t?<HB%o>iB3G2K@LM%x&RO)qOw54(iHg|PTu*NcvWgb0y2&nZ_!CHVV3gA#XE71}Q*TYY2rL3vJm}SCEXX`z5}1HqdXeMvWU3!o*2JF-s+Y1$k@>h$##|qK<MFR()Wi#R)7zeBAiolMQaU(v(<CpJQG2I5JTn8{eclQw77Vimu!Rb+iAJ~PDBDxPNV=IponaPT-q1!u`-(~lyM4v%W1U(stEUBVMK3#86JhYnSGuydL=^*`sy`?#9gR36uqC5O7>@aSLqP3&QlZ;60)(-jM6WIEKDBUt&~lhTXyuG-VgC!p!qjUfOyR1k0|t02Sov=<@GKN4r<y^vfG|F<Gl%Ma%#eTuFEU*5W49hMJE3K~^VwNBZU(@9wcC3J^cT+22%Gb3XKwJ5#ZBm)J9?ZxkYx?wWi2x5ptH4E&tDXE*dAdEek|ny!w8s#fqGb$2hamglW`k#^{O$lmlZH(*jOG+1N*HQ=4Zy_!eXrkUPXU>PARc>UC=qgZZj_i=a!ljqZ$qM;i-7O9Y`1g`SlXez5*O9+M|J)+Z;SL5)CfiH!Y<g=Bwm{tXpf-GUW+OZLGcJJ-xOXeHw=|>7Qpj7z=U0g}|U-4}luWZn4b$EuMP-7j7Z8FVDDWSp4Oq{sHVISEyLcGvJqchaeG-hR!4+h4Ujr8f>Y*yKmP6mRs;_)*IsKO|1Y>z<@h|Gu@iA&J41}Hkhp%+O>F4le8!X6cYL1=%R6jA2Ardmc2ln3DPX5sk6$~e<SWU;F|)>f0f@rxCV8;7yydERuweL7g3<6GlVh)i7e|H!j0*N07jytYo#Q7(!$t3m?1zd-uNSFgXd<B+r-Gp-&s%_cW_e8DvR)XE53Lcbp5P$%6$?dS;y4|1mbe5Tt%AE5-?X(!?MrB<a>vS;WGD4I9d(Zv25b4b#XsUWjd+DUrKGCrN><xq~Qo?^(E_wHM~U@k41PW{7L0(kafQCElwcFf)vb=YB~&<CJ=O};H+S&3wVxR0fnX$XkAaN1pJRVCKHe2&MJ#NP!#>WFdrtwhdD+t<D5o+78gzVH>;!8nCzSz&dS7l)mH7Mx_o|3`M{!_^9geM9P23to@c-WoF+7>u3b{;vMEu07j3Ij?e9?w3(6;3r&u}^Rz6O)FI$-z{;q^Nr&i#KnMI%|OzOvv7Le7HaBuva0!0x*^L+6@7y@biS)qi(DJW}cDU|LeQS2#BD|JvKt8O$#Q)Hc6Y9Axv`82p_N8(pTmWPSdxsFFCmNdF2XDDl233uvVJ40-(t=mu!m$CrwDdwGUNmT$Og26pVk~+xowC<QZWGQ@mA)4P8|N2B$4M;qER?b^kNgd#(B|2<b?8aG4kEf?V$5>T*iY=O!W5+S7oL(frp@DM@;pS}=R6NN6;h#fwWx@oN+mEg8$VoZc1ZS9dYcJQHZAcJ9k(AZpeHv>lh%N2E<3;rz<P?`EX=3cU@W@_B))PUag(o{j*Dw-)MFBt$Hz4sd1_r@=z<<@C;3gE9>h#*|C_o_2L!YTAvg`xtPcVX)B^$Il;Pq*Jgxyx&QmpUICEVZa)Pk%YOH5Ac10qYhwm=b)3A5W@T}hz$kIybxx^h*?PxN)GTXke-WV+j#TKoO+>#)fDvS!+J;`YhP2rjnJq#|h#D~K5h@U*2qBKq3^<<r4ms<)70mDgeA8cRa)?Qoysv>Hnnyny!ho~QToaZIO-SK=%Ebh%73!1GL4!n%`Cl4W&=IATd&i2K~xutZ8zNa%f)y84>(@2715+7td+4mz(>*Fbb0>_G)j1p`0SSyU!aK^-`%5!UVI|9M_W7=!mKikelx946MgizPk=(m8^pn+vTO)2BN$?@Gc9F7OnX2HL7nOwL(gksG_7#}(_)knVugP~>cN%35wb2OmJ(qMXX}y;??k904)Xxdh|e`oR+l>#kwI+^jd}z`P6U%gdb>oprx+P4ni7X<5CzifweU4P(9B=VBk9bQJGkGPrxzXFIskc6|P$$(Jdt4y!fY78z$sX`c$D@{p-=K8^Plo(oz|jys|(KSHv5q$p23e(g7tk&gaLL9|fm!4x&h3>;DDFk;!%N|JvVHBtqtm#i7ck--hxZR<I^#BL=2C)~>=|IrW@fd%!!-|a7AO7|VoKYI(}a)uX{HUAMbEw2s6y=5Z>hz?f0b|++;sNW@vk$w)~-#>@X$l81u9LySMU-==l1N!6dJC5Mem^Hgk5ov9r#i?LTNRLFiw)3K@`ny!DT~tseSEyTvKt7UJF8=-vlrTuo=lqnEVk<-HP@Ce_91Bzam+&KcpGk%w7YQU+NlXUkd3sIl@STc=Q(Ksn>U(iW?f1MrH5L;F-=Vs!VW0O$1p0bYl&ev9O)?mLwAJq~R1(ccjZ$26F9Ygnt6=ZsxmQX#0UA6z0tD$_-`gvp+Y)JEXB~}(b|#2wsYERH{-WjdW*I21JTIHU^!h9G9bS`I)ILR4KT}nDBEI+HE%b$YJ;D*ZZndDl%24Nor*mLbr~oPn;_arQ18t{?jvWAr#YbK^B)KA~oS)AsT`M|{nYvkFjF|a1>9eDAGnq)fag@`SXNbzD@Prn(WGmM#idW+%WGmM!EK0(Z8K)*+3<1+rf2&lGDcPSV;)M8?^7BNpvo%}Se+Nl2<3oVumu0m~<GW-MXkec*XRdrQYj%c(dEmmkTQ>u7qJ$>?Q7}@oNgoLPKGDOv05R)A3>8NReV}aF398{$ym9U+<@K`&YmkPsL}-(4ZEc3k-r59J1q0W1F2PwVs7`$jG_3^835m%U6}e7mN@ZkZ_q~%^%3Jp+myOe{$Vp)bE51_@d3+orIw@rsG*na1iiemSc&JZ3=T9k$nSsyE9alS+tlkmH$CuMHtA&$PH5`djUM!aDQj<kxG&0;G$CF(z*gM{_<bx`5MMwB$(y2sZH!R?og7wc*$&8vMor`rD;-O+%$`)g16U{|xR9oOOsYE^FY;_1xUf}L-Qy>94hK|h_PWGUL(t4_@@vr86=VzPCCT^x;P%wD@O=e2Z_MWT-c$`~yus*RUPlT!iQWk9VxJis_x}WI2nMg9uPXxWPqXE6rJHax{?aa=D<VTRnr$g{;RGXG^)3%A&Svad@ndr`tQl06$Bf_>^&;*6pPyV217eWIg9cJG-a`N7*O0}z#r=?%&TkKQpMXRzR619|j=~UAsVEE#R!oXbuavre+8{Lv?6ZTCYj6GP|Gzeh9^Q;OK2qRMYhs}QAfCJTET(e=Zy!r}`RW>(&C)$VwJzx_^YK_m0p`h#Ut<8qlnLS*UA=ORP(pubDxt5KMbA~gERa1k{gJj9M3LZNa@7%-^-dZ5yS;T`WQ06rKC@5#~bc{~*81m|G!%7JHTq*_3q$RkY_gvA3ZD=`1tA6svsl?9$WZ6{ubLT3Lk-vUX|CW*<)11Lc={d^IQv!q%4p*d(#L9^07KDlPV?Av8qLS3jD(oBE1R@Jci112T4nCQXx`zdQUWLBv9Dt5ZyaWeCG^~i#OGCpxD^%}iUqM>Q?lT2~F~pkYB7M*cyd$Rwo@)qJN0gE7HTuUbL1Uuu`23`?1jDgmu_cSKCZNl^NyIT@uCY;o97AFtLVPNgv#?%100Bv~Us&LqiJoe#L}RD)mKfWg)=#qDe;)*M4QqREBybHZ=4<+iVX+r|(4DfW`0P5-9+%d}>Z@@L9RQo#G5v>3F0FH3p%w`X0TD#un6k$~LHD{`+}LcHy*|A-tv;3@&#MUaiNE2^LiO;DlttSN^H}$!on5+VG9<$RK)$wROJ*Cx2RS#aHq_&=#<K$bVSTIMZUJ4pJGJoX*Pc=eevdj8?RRoIH7LKmW~P^{>{BYaCj=!(hL;1lw%kS&KB~wY#rg6YLBw$RS+*4=TNH)S0Fnwn;KKLB;3pJbg)6gB0w(Xnie)>~6DVP)*ZlF%LnP5KE#6K89$C8U_K|RN!W%PVmck%^(kq#~xeC&dcT!UQpoX9opbQm{u*#qi0NE~tiKXN()<ooba2SgId+PyRi_;kvr4&Fm_*`$qm|BCqeV$Tr>%0o_fbg#>mI?q<Ai#2`!J|f-kI0J9=8N&BCU0J@)!P;bXd|ZQ0Fz-FH%j^ZhZ+vb?M+nX*r2q2vOzY0y%>5Bh!aZ=O0#c?h30N(Ki!l9Djq=<(YNcv<M{=6CQTnVMt(CSIOKw7xvmg31}tsUF<bFwf$*lVZ;`=?$C8$`=sui;j}1?&QF`?Jr1}DcNEi>glp*8}t0utAgI&H{Yc7zV*p;lS&X+U$5_lumj3l={FVGwoJU2Mm<R+ibc%u{nIk$vnaZa(`IZQ^Sr8*V2oL_x;1-&Bp8byoR(0Zb2@@MXbP9QRDYuFRoMAK!ry0WPYCJBJhs#6LKtyF09j|A%!Zr@ExX5#jcBydcL(yKFQSq(+I?mJafjOG*sC%)N4(YR6<L*F8gk;4tTU6>i+W<tv`2{$c4wN}zy`mq!P(F)a&%lSmH5s4fuHhW=w<;3K#vc4KKbVpx3vTS%&r=_Q`7!b>5vgV@U7Q~52`0Fo8mU~)LZjM-QH$2ClB!UsW+jdF{VacZylWcFU4HG`1;TMdHWjPHKFfWXh4WU3(+($UjKptG#2C!I0FC@&0Rd0aEP!&8w)5oBHTt;HrIQ9)Ph&72hMnFS_ac%}sQ|^2d=u{6$(q8+6uK;2ZS+&418#3inGgZ|M;NqFMjy`j?z_EtVTbYq1c4D&Wbjp&tz+>2wG?<G))gP2|1|b{_BmapVh(dh^^}$d#Rx=Rf^l2V0x?Ng7Z>WIHQ7o=_dQya1FbitaxFlXs;7A@SH5{_=#Gq^<?6@7nBbH~LOw|bti@p$^8UXVUwx#oJO3FlMPU`0Q?4e>4j;iX%MfOY}o0+Yyu+vHBKqn*z9b%5OUrgk^`;*4R&~fte=VqJq)G0v~iB#q#+p-Ru0kkJq2=0~$#TT<XLTCb+>64m)EsW$Yd(BG5aFfi@6&QTlS8}#K>3lKQgGFaoozk{Fh$Ae*weEp?m+e7Wo&{U2x5pA^9H+z`(dC}{x@2LyAxtcPP;-MGjgHN_1`t`F1$;*SmI~dqVv|Kv{R%{IVLM7Uon8Cb6x+Gmb2do&MlclsyeULPwVMMNffpfAh85)INfkrUEK9j|+Woac5R1>Wky+`y{`vWTVE0KCS}8Oh8d|qU(?bYz+u^4k6Fa@Qk=1x%OkW@t#&Nf82Vf}!L9~<?olS*UjUq(UR-5cgPkSVc><TCCKI>2%zinylyK3!0V>r&ToDdX{A`o~I^niY_9cteIiqCapM*0NISP2<2-enW6XomII102YsZfuM|h6zAtTLw0RERk>V@NRn_rmDX0iMASMD2;;{2xy!2?ra)&RSZ9ozIs9$|Jmk=3{9@*yn?!cCuxw^&>0XxJH5ZjET)#Yh6I3E`qKJDm0`wJ$uXH5sDVM(RorB^e!)VPM=cP%m}MGZSIJZ*_iU<R)x8BU=qul!?h2REshYOwf>`5q+>(%aX^4zZg(POPLu3}AE2i)qwP|@c?hpN|;f0HxZKbyHotN!Nk`bdrHN^>H=w5?{WhUS{WsVdv0b<aw<4i*a2U(resOHBb+b@jR=)ZuFzwR{1Kp5a`L<-CO{G~0Z4CxB!eJ;HIQ56NbTy`FM<^Zd8s)IJBcK(Sd&5mm>O$Cgy#>X;|#Pb;?R`x>?Z3b)@&z7KlCR<JLj3VapQAi{Kb8o0eZ1WilE3i(vjcGF*A^t$+(2v0pL!O_gUGCM!7fHn(Vm{eBG&1~2_>>EDw%tW9P=(~-?ore`B-@#H9L64rALq3hu&h?L-XiLW7qG<41p^GItwY~4Y_vpL9*zm8x#@=(J@6?5QG_{06?MW#n9j8eILB^3c`|?7d;<F<{Hpq<ATmbd_|ivD5$ogNfQUHoBb=5GKMc!bQRx}wfRem~7`?fH7#Je*-x*UEhcT0@($M5h*W>%Qf9zDlWqjoZ2knKDV#Su0V^~Gm6u21&7(4;TT4Mro`MUqyiRnr+1urhmq9h3rno)qScS(7f@-f4mi;0QDZw@y&lN4KqZe~0BLmd3!!E<Vaj+a}{E7jN}Df8Onw5Ri1f9O4Z4yf8==E7^J7=BUN<_+v;YbY3K7j?a}dt8!u5#v0D1<6gyIm;_E0&ld%Shug05duCqt15U!K8Y}CVQIu)3+YXLYrI&LF_fxJG=T>rBf!}@SmaJD5W7Heg8VXb`?|pJL^@1q@GX&CNl&%8R?}V98tAnvkGnj-`6gP?@(M6P4mac9&%box1cJVT3(l0n;3YE79E9Q9^<_&@(+Ew>e$}wXUa!7;fRlYLNk@|phGrdeH*KsvFN&cPA?|UiCqxM{l>?ES_zNj%yoSqg59ykro0{8rjOFg)yll>yULU4^jO(w>hu|2+o~DU`SIdPp!5hMtvcRMx>!bL-JJuJX_+=#TF<H}FHbG#+=3sMRhEkYr4ufe;h!&E*Q~HK=b@#au>?XGi4TYMGvhgl9Ka(-&Bb1~8Q9RhXUWpntgO6e{FS!Z`w|Ja;wC9L=?tQH}ZNV`>biu}QG~X*3e-4Qu0_@XEBGWcz4Ou7bFxvx+cNE8Nn8rOdZ4@utQ$TIW_(;9f2&4nwqk|v3M*apIwn061s2rdvl=&tXgdWwE87*SIp-<<dRmP#8ZfA@kKHtJI$ifN|fQ-wjRjvSs+Gr}nC8y_Y(l4G73E{t>cPHjCI(1=_B{L?qly;%P2w6}bizU%fj-kg7G@*>S-UAJqSFRQF;;*Pw25<JMEgmmrf4TJ2P9v)p>-|kGfe;2@)TNcGkg4E`nPsb9!&w#U|5vmwviZqkEs&sBMQO;LjnW=#KNYe%{jO`!#ynj#2U#?xiWwGl_T){^!|Khwy>pxBG2Na2)xW-Q{tD92OH2lujpz+5ksdSwu9A)Uh*}tm4v}Eqgd*?hdtAFliw=(!@CU@7vwl?xk7HaemSVu1rQO?g0g&@c*D@?-!KV+QJkt{V8z~SP74mc*#Hl9vi*m*0c6td5Q(GyV+MS~uBmti2&nlp0N><TFv#6BqOt!#Mkv@i4hJ+JN%zP{M;)AWh&k9F?KDdI4`H6O)P1gEs=!wDVqszr?P5hDXz={WHvG~6ZqW2E@!r9-=!ZPR(R)HBkAmGVRlGAHv8%96X1SUST%+m_xlGJ16VybRlqYx+iz8tTLTujz~Qvt++w-DDgol=AO=8waNRQhu03_R~O>Xdw>CL%EvtX@~ao`QgP`$r@usnU8@iMH<~X_LemA^TVvPbQdy3G=h~$|bCNXoZwD0ic&tL%=3R8AcE^3h9o+gX<o{v;r-AT^#~fDceEgm$=E!=GQ$>G0y|uRnU6fcq&#k>>!PSnQusfRCJxb15;H8BQvJVLqUhx9Pst$h5wWIyuOB9%>ot%g$ET>@CitR<smWkRFY36%-*S52v$5hEOikXUo~tB_7b}>N4sGaZHWoXeOng_)KNrY5r`?I+C~$Ywnjp=VQ#{w47*(M0`fws0CbZqZK&Cp)FOni)8vEl-S1Ud!??oQn4y+SfEx^zK!u8kWn{5Ws*0cSh*r7>a#&t<0ufH^5-rk4<s3k7WIIXhD&#X^h_UzWVj))45JjL>T^M%~tdKNBCWHjqk$28*tY{v#01(=(66}pd@z7!aI@*8`rN`Lgh!;z%X&oq{Yl}!NMAXVB+|HQfb=FAevw8or2%VV$HlEq@?1nT$0SzT+OVLm8KUyl|6~h1FW%@Cd3gXOCyLnf0=yM{^s?Z7<dg7w~=*X&N2n>pb*F6ff8msAG`!fwcCP&D>Fqy!dn}iQgBXe|E`=VsL#%|@DR5;WIL%%M~qFiqq$Ml%YYrz6-N|jX`q`7<gj0yV6VELYE@FZS&pZ}2G#_xXA+#{p9G_=1;@O@9dsbZ?Hrq>ySM>Nt3jIC%tL1eTP=G<FUOask+#J}PuRqOquh+PIoObOqM_^s!8<a>w6o)I8zEfK<;(y#a{Mi4uC&&hLWJ+cLa@DDPI*gl-Sr+Z4lOM$XJlpNAJsn<tkLr2z%g^;lD7)qak(6}5NS{81nXRg|!dD@34s2zeQj|XFtDGqOb=P=kO`>pqaY&yiK1TBdt8)FLMYX}DJOLZZL8JuMT7nSKDVRD{)>g07SrJ}k&hO~Mm6eki6`eXc>#0{?1bb@f&E8*IAqPu~<=!y3VRztAlXiRE7#*2D1F1NQYja81G4x=<nk|_ejD8YspC1F=Ukeo%7=?DeRtDaimP0ce9xU+)6q}T31eG)@fg2UH>-sTS4S|Kd_F!==EX9v(PY$3Qk)?WgHg4avr*oj93>hF<`5hCT!w1da#T*5!EK<a@d7FB2Ze3u9Jt}w3*1R6;x0*<o+DssBL_Ryp;@W>pQ@>N_ycRfq6{uuB(Ks{v*CyzBXn(TrF!;5uSEL@!(seiL6!O&e+45V<30a~_DZ78)Fbm{lt5B(^AtVW+9#~1Domadx4rA1pGR;A|Q#zJP#b>GcD9`{1{Twly?wZ|;D8^l3FP}epwbUL!d=q(ACQ3ZQFu-piz6Gn^*WRt{!b~N{rQ?&bYemv9%g_w6f!@B@?pVfe9h3oq4r@A$JQF$3Z%vn>DVy_^oc@p6xrD0i9)^3fn|E(<#TH#9C&~c3`iFpIkwb?1rIB<+UQJ@xfNdY1c8Nn0$JX|5Rizfs0ciut_b$PMzk+j`MZWz7MkH=Pz2Vl<HDCxvX&_bgv#p?D}auZve`6_WcUb9rY(kKNLVF1%91m&FjOg$S2lAeuE*%-IseBq0WBK!ULH99I{*g`I3h-%=9<A>j4rWk-27P}p1XdJA<46NJ;AdR1)&hkh$eFxwaN~LW75alUd!t6L4c@n5BhIQvVKFU`9qw;9zlS#<B_1b$gR5tdykm2|x`D1n6$9V9`KM`f`kCAr*iAp#m9hfzh^Ns{FfXe$ZJs86PhQ;(JuMIA~!f6xYspR6C1-M6?{Sy$^00H4B4VdOgF4vC%dubX8F|Hn5Jd~HpBD!fAuMt!81mJay^J`c9{D{?0$2G@zVKNmhCdMf8=z;6J$qjHAxwXYzM`*EoElyRZ%(W+s#4UnJ@nn^vEP$_aKMou3QR8T9vc>{2g8{8%kCASkdUZ?76N_u;i-%5cmbC7^uQsL9IZ#>{#^PPRoee`a<W=i@+!W3IE8D;rp5NhsbQRQK4ViAfCZsSf>Fo)E5C|ReB5ftMcR$lk=qro40K^=su;dO7W4>P8)9;<r_lWUn)phvh>c#Ep5s9(!`6gzN7Wwze$IGfU1FZv-+SPb1`o!AA*kOG+IV;BAAZ=5JVz!6As_*gfgKpd+`8*uTDZz?*5ui*;^DRa*P(eU7OwJV(Y3oD{XdU|b#qxWO%6rw$SO}{t`q)g_<bg2Gmer;|8h3AV#ArjP`}{?}J%dsakQ*}LH1Iv^KpaFW_zi{)PD$6+DW9o~WeSy<RiV!eZzq4z4}8<fhyqk8EqsXF8i7&CK40~|fbUn1h9ZL7!A<P9tb=@g&GOajifD=`MuadZ+3{|e`T;pGZ<J&BMJgWTrKiu0h{RVJSHp0i|2yGRHoZJSVb?8L`g|I#PReifgE3CD>AI<OdbM?N*iNL?QViX<qBOA$Xi9)n`_S8V9I@33EB-CSOLsrw=3){QR299&3m_QlV`7Q^DIxBbW%^_#<O5YHb2$W9Vp}Eje4YF=bbf(EM@rs+Jd6pIfTQX?n>U~zKbA&w1Jio?G_#&mi7CG*5j?C_2z0iL<2Sosx+nsuaHyT8Ul-JEY#}$z_aLKi`zfDY-U)7OJN;20keQcDd@Y3a)N74HGK~He+(IkQlf$tsTqoPrV&}3}=jA^<liVEI1rw^l7!J>h3Cg%<o?%XAjX4$Exk+|R?qp_J>*yOk$2pdr-(7}m>0t;3ro_(!_`-&u?F^b>>I=OM`W>hZ*#4HZh3rYfQZ&4l9;3+@V}Kj!;Sj*lncbf)UN?vC{ah3t%^{|OMKY1JAt&FlriLx)?=!3v+5n4x=#ZwEZU<iNhN61mEdnsALTz}L^r#>6&`(qnh5<ah6d!+C!y9^rI|T5<7Z{M-bOa<S0LVfAc`JVcCH{25ar^e{k$(r?Z7X@3krg_`2I#+NDTm(*y}#QKW~v85Wu9l^VXcP102fKf@2+GGfi>OFi}2v~CThFj(hL#CkN|sW5k|FB(13NI=4{jE4~xQnOWHF&`Tfpqcx>eKfSJzihr`kdqXz%X5WIW&2Mky#J#C5Gc?JC9>q~#dfmmmZ)OG8K)Pv&08~?iA`Z=e0YWxc^e|xJUyi**zeuQzkJp;3s>s-bx^{GLEhNPT=45NbjOSWrwb793l(1XI$P?D_(?wwVywh2a3RC^pGKq_km7Yd>4i?{JH4nJmFNSJ^T4Wm;>B57$+fuL!HR>#~W{jm}a2u3Ddb+2h$mp?Ub0Cv_zByd>=bXCm%CV9d_8M_gmGaP*6#iN=`GRc$@Id(<EzYCZUI6MG505t&a`=eXd2UunU<nc##?{}kiKOb;7uCw5WqEQK`lH+06Cvz3`P9MZT8RBL0GgXPbXD(is7AjQ@NHG^9e*73hed+D)&v1g^FfgZ|5q40@Ie?=w6@VcWIl1a85ky<bRFMwf4LS1ndkEW^clY7@7~^F5vpK!(yO#AXdB&9=r~HlVJSCJ6daq?YxRxulTE=}{-F}}xJw}y87&5fBFNi&5YHP2##rN_XLPt~aP^v(rb+ymu!%@gaGGBUZ-8Q#jC<zQiGz{@TBrX^^nP~Cm{nldfc+L2gx9wZB)-07bS+4u`wo43z?Ytu$Cv|VNYF|oXxcg71^SU7^wlp5M?+nAY1d{lO6oK7wB>^>_^#x>Po^Jo!-I`|_poq-6+{WzHPl#xdB^sm#axU`hhM^b@%#0@NbTvOHSCppM4Jt;hZlPu;tk7q=IlIQAIY#CZ9nnU5p0hT`C9P%~WyJa3+NiS(@z9O3mEno$8+zq@K)8s0Ocxnsm3vxaGNo&rOErXt-IStQ(^`89&Mv}=`Z5}rHPlzX;M@@&03KZ7^PyuCE3J$;5j;{8P;ZR5+exeCV0R6yWF4?vxSN$!T;Q?GH_394ABBV|wLjho{yPu*=tWEu_Hu#9jAZt6;#@ADC<>mtjL@~z&s}^CVPk%5wT1$D!8oDp<DMZneYKT;!RAij4h@59M51@KeUazX*Yl*Pqz}4t%Gp7zvRv5fJU>s=n@|6P(WdJ6ua&8(LK*(1)jiu-X+hd*EA7k*>org#_%9;x_5<={phn;WI0cpz-#+SEAs)cg#7+rn>(+*vA~{P%Un3qC?MWG`ocDr8aImyvOW=QN81))Ls{+-2InVyU6h%;mpm~x8=~wZ(So7TLIyuzWr;g9hLCqS(kY0bK(_R6s_3ulNxVG9S4@rgKdH#!(t5WG8V$*ngFR5w5@5o;D*k2{PiggvA2%!X-B@<vGbbgkDT#~E8^+ZdidDxaa=nm8M8|KNZG%=ml(&(JG80<>Ic!hPgrl`F98cIH)`$s;I+U)z7Rq-oBW$iSM=U&OZT|8drXT!TdRy$x=Ti~B)yKzGlAhz`s5yiW~m3Bds1{L9e_)yyYgzEX!GIdA87O-)<EP7Rk@hODr`;FI89xzd0rm#mAFr@}mMv~^NAE8y=FdCbe-X0vwtZ_T&m4}Fh@O(6SiEgUkFMk;8e>>w16Uj{*00$A!jU$7S{oBsUXIb5aZQpW8&LZSpnUjyMVYHYKeofa|k1V?EhF>6FiKI?xs?fW_Wt(0pu0K~(=$NBmiGRES#XjQ*x+qK<97IGG&Sr=PrJgJ}aTvRD0&;xa3pwJkgaQpZnU-q&&=Zf?#VSdx1<?=A<I2;Ch}^CM75`h5$`7;DdvBr-Z$)+e9pfT4$yA@9%`#tm4dptck}Mn!Cc~i;zv_o9eaE=uPzT9Q`f9`+LJ2S;)2G-jmI{-+WBg}`j^@8_GUsIjFhe27$>TK9Jrgp0y*FST%s7_AZ`s8V{xGdoE{!tMH%`sFKcU%Ar?eOe05xgwQgAW5^nZeZ9+nR4m=E<RMu_pf?H&STNAg##ci@?MA^Q|m*T0cbTa7&gW%+kzqiAEojkS{)nqF7}N(M0LRa@^Q{<%DF2jv#X;VgyUne7565=+EMx9`xu>T%MT8e?(0g&}EV5h4-Z6lkMK;s(;>R?N^B0sBQ@NM<&cX9N|p+~}&_j>OWC|7rzVYQLY^ra$*&A{tK2R^A#y@kNEyBJ}e@xn%H=AG-Rvk49SARbI-!R(+ToBF}}+56gsQ)j$T^wBdM!4n44zVD;%>22=XJV_1b5aYEhOgabitDiXHxKFpsSHWd+qodX@3bQEtvV}T%a4RDp#N`*?^6>xl(5A8hZRKoj8$Ueqb7x*lMUoCl`;;+VFp>K;$7>bHlIg#aQrFkHrG@o{P`WD7Iy8#3<VJiPu>0wO^zZx|*97cq|QX5NgMFw#dIS?_%7otVObR$N*Yt*QyaWwOm-B|054~m5;h}_6kRDVa@;)~hfCujtU^-=t<!<st6`N9Yf5r_}JFCp=RAQfq5>1ffA<ySe+!^zG9VXC1=H>UdcNGc(!jm7XRucE#v_=Je8)FO;UTlW0k+oaMQ6d_y)!L?T~{*%R{jHb#9%e_({0`QFn?o>ebRQA^F#HS7ZUUMZ{gaa3>IlsGsibWTsSkOYo!wcynrIl;rWcC(j;94c)kKw=_5KJy?Hac7YC7@^!{)3_@vo{$827u3>b2KxvJP0q%P9S)p_B_o2;b(z^@L>sL(n6!c&>@<r6Q3){;heb?gw+T61|3HMKnhaW8&i|>uT;^$29q#lA?3s@6<FolhvQ@gQhj}{H19Ca%I!?DyOhOSTxB0TfPL;hPn-j6GX<GUSy1mPi+wP#{L>}wy{pB1d|GnqyCJpPBMvcyRx+vKlwxOOfLGC7@Qr_-YKfM+iNkj(3f#f|&?N61ZE`IOm)5xI^vehu?Kxd&-)p}ah<1>C*CnS43JnNrR5_orJw1NdSI;=L_g3&Gl7jJ~lw2&vZ_9EDdnuuRvGbu!@t6q?u>bE!?wEk^w@liD85y+jQ_)_1_w^)EE5Dl_Evcz59doC2iVl!~<&?e9Lul#2q9k>dftIfXLUoos_V5Oz5f?em?9C66P2(V!m<lWBD$`8cAcy|=uE=O>C&ME#M7>GtdPpWig>)M#wq-d?>A|HeXkpPplR0<2I%C_V)UA9YE9#)QG#FQwvyxRwA6SNQEiw9ECQ=<F*Ol$@E4Q?M$}CUVF~v?Oqq(BFy<C3BHNZ6j`2~}`YWGi{{JgQ+8up|H{z`k!*)lEnb7u%_)b)^PYl?r(m@nlc62~!WBSR^Aq0Sc@1pgDos{!>^fd1PkzKoAgwwhm&BTWspMC>^#0W5=<wINW5nAT_K<>T5R=Xkm~XG)&+PCR>0?B=rcc=u?l`fBK>VR=czDW1wknVK*6Et?b3Rq35LvJ3)Fw=Ao&N~x?%C<$<Yc8_eCD}}eD6;VOF!q&j&lZNdt8;`PI0YydA(<(cz^`L(6D*oU72%xvb8B5lk9Q0{8WVad>&1#J|vQ~f8C!6F=GcY#3JRI(Om>FeHPXxv~t6M6ACGdA)r0<M`5$EQkMHUEXABuIr=2=#V2%u@VNmwhe`cFIA-izH*-d!w&)321rSwjSTsaYi@VcPe-Kr#-8AotkR&#)(0{`k2rCl*KaKgY=9m_GpwSOOg!24o!z3-bxiiD6;*=_R6PiEP2OEKC|F979o|_dw(|^s6i~!3F8qws%s<Ha9t4S6a&cS-A4Nw8)nczAd7~Xo=?q(7Q=A2JOo5!gs0SMDnYWj(F;IKa@%N?_T<Ne5!Z`k6Z2r<<U3m&xT=&(q+hL+c<{U*!A6XXxiz?osK$Tv2l)Ul1rU=g8Elud@1-(yPY;C>Bf0u7UpP@4*N{Qd9U7{x*?{mA6YWtN&%ZDVC}4`C}e=E@S(x4XU*pZV@KtD2)Yp6Zq3+2vW&~=fegO{9O{prIWQqQHdT1|UsrOsi8mvQ&_bu$Ot8_yC-ABHo<|r$XEAOmSth77rU3P*1^C!Z=(_6%>~e)O21M*+Dvp{#K^zdJAzmoO)`VrRu<{HhiR4;T;4Z`DGpLw=#1}QLh?9mm1p=+k0Q^R2rO?Ny1Dp`vZ8{?;*K}ief@$BZtN=M8)ny65^??gIF?tFh+f#RIVx8^kpR5mMz^6@&Co)q$gv!#Xq?i;a*jvp&r6M_7p541AW3=fn;r{`hSkdv-3&Iid84_|h94jqd!b=TIzNbCwG-XwY<QOXi9#a)(dP@G3oIP<}7Q)4Gj5F{#7W4*Q7H{)XPM?<uCLWhKdC0BNGd-UI2-EncCg`AqJ>9gB=wOq=D5A{aeZ61Ffo`SBKIGeL4s<4`I>e<nngq>hO9_Zc(}8#CKum^8^uKl`&GdcoGraF2qwS^jZSvkVSv&n~+gos<h%r{(zUj{aet~Y^T<(o~xr=89jaz**R(L_~GQw*dDoio#29iP@aQEE-mw@BI#M=&ddZB?kZ$!4*tA;o9CEdnb8EwlusfH;!*0os3cR@=YPgyr;JX*=Nc6Pn|5kA#B#$B}Y38}2}^Z~8hr~b2-y@#|Hrd1fpl3Mo^W>-ojdw_+}swGBPl!9=(<3u+;^y_S)ap;qh@9MHJ(q?-cAITy|)SN%CgMQyLdN6y?cojy#wJ>_*P%Zf!gGz|91(!|r<EC1WCD>k`e30K>9F{DVU93-<;>%H*i=jVEwwgk?ra~`pY7Jy+`ez^+*M$au@u5ZKv2o43T6oMxduK8h62P7=&>-O}qU2&0uoJ`b;567j0op3A{obl_x80`GgadU%`Mak@CB-(WA<<`w&9<sHfY3|GfL*+!o2JIHm6$VlSBw>2`w&X0$;U62$#<g!MFFx47k&~;{eo<mD6;rNBc`d7LlngEYuSV?V}@gA>SM>^@);QT4~;ccjVN@rbqG|lF}f81",510587),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49468},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",42831},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",2626},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_zhiga",125367391851866},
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
A.styles={}
for slot,items in ipairs({
{{"Штормовка • Арктика",650,0xc0ced9},{"Куртка • Бордо",850,0x842f43},{"Куртка • Хвойная",750,0x26554c},{"Бомбер • Ночь",1150,0x222432}},
{{"Карго • Песок",450,0xaf9268},{"Брюки • Графит",350,0x323640},{"Деним • Индиго",550,0x324666}},
{{"Кепка • Коралл",240,0xe36151},{"Кепка • Молоко",240,0xece7da},{"Кепка • Тень",300,0x191c24}},
{{"Очки • Дым",320,0x272b35},{"Очки • Янтарь",420,0x9b5736}}
})do
for i,r in ipairs(items)do
local id="look_"..slot.."_"..i
PRICES[id]=r[2]
table.insert(A.styles,{id=id,slot="style"..slot,title=r[1],price=r[2],color=r[3],group=({"Куртки","Брюки","Кепки","Очки"})[slot]})
end
end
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
function Atelier.attach(t,b,n,dim,cf,color,shape,mat)
local p=Instance.new("Part")
p.Name=n p.Size=dim p.Color=Color3.fromHex(string.format("%06x",color))p.Material=mat or Enum.Material.Metal
p.Massless=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
p.CFrame=b.CFrame*cf
if shape then p.Shape=shape end
local weld=Instance.new("WeldConstraint")weld.Part0=b weld.Part1=p weld.Parent=p
p.Parent=t return p
end
function Atelier.style(pr,c,p,appearance)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
local function wear(b,x,y,z,w,h,d,col,sh)
if not b then return end
local dim=Vector3.new(w*b.Size.X,h*b.Size.Y,d*b.Size.Z)
Atelier.attach(bag,b,"Atelier",dim,CFrame.new(x*b.Size.X,y*b.Size.Y,z*b.Size.Z),col,sh,Enum.Material.Fabric)
end
for _,r in ipairs(Atelier.styles)do
if pr.owned[r.id]and pr.gear[r.slot]==r.id and not(r.slot=="style1"and Boutique.equipped(pr,"shirt"))and not(r.slot=="style2"and Boutique.equipped(pr,"pants"))then
local col=r.color local head=c:FindFirstChild("Head")
if r.slot=="style1"then
local b=c:FindFirstChild("UpperTorso")or c:FindFirstChild("Torso")
for _,n in ipairs({"UpperTorso","LowerTorso","Torso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","Left Arm","Right Arm"})do
wear(c:FindFirstChild(n),0,0,0,1.06,1.025,1.09,col)
end
wear(b,0,0,-.556,.025,1,.028,0xc2b7a3)
wear(b,.25,.135,-.557,.235,.145,.035,0x171f2e)
wear(b,.25,.16,-.58,.18,.03,.02,0xf5c777)
elseif r.slot=="style2"then
for _,n in ipairs({"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","Left Leg","Right Leg"})do
wear(c:FindFirstChild(n),0,0,0,1.055,1.015,1.075,col)
end
elseif r.slot=="style3"then
wear(head,0,.41,0,1.04,.68,1.18,col,Enum.PartType.Ball)
wear(head,0,.32,-.48,.89,.075,.68,col)
else
for _,q in ipairs({-1,1})do wear(head,q*.19,.035,-.493,.35,.195,.065,col)end
wear(head,0,.05,-.51,.13,.035,.038,0xab9a73)
end
end
end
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
Boutique.server({store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p)Atelier.style(profile[p],p.Character,p)end})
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
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or p:GetAttribute("Ride")or not root or not((root.Position-arg).Magnitude<=20)then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("Stolen",type(car0)=="number"or nil)
toCar(p)
Wanted.changed(p,.5)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0,how)else Atelier.hustle.drop(p)end end
if how=="police"then Wanted.add(p,1,"police_car")end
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
function Atelier.hurtCar(v,amount,by)
if parked(v)or amount<=0 then return end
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
store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,auction=Atelier.auction,players=function()return Players:GetPlayers()end,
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
do
local front=CFrame.new(-10256,0,1126)
local function stage(x,y,z,w,h,d,c,mat,ghost)
return part(front*CFrame.new(x,y,z),Vector3.new(w,h,d),c,mat,{ghost=ghost})
end
local ink=rgb(24,28,40)local gold=rgb(244,194,111)
stage(0,5,.65,19,10,.4,ink,M.Slate)
stage(0,10.6,-1.7,20,.32,5,ink,M.Metal)
sign(stage(0,9,.2,18,2,.4,ink,M.Metal),Enum.NormalId.Front,"O R V E L L E   /   О Д Е Ж Д А",gold)
local kiosk=stage(0,3.8,0,4.6,7.6,.6,rgb(53,61,73),M.Glass)
sign(stage(0,4,-.37,4,1.3,.1,ink,M.Metal),Enum.NormalId.Front,"ПРИМЕРКА",gold)
for _,q in ipairs({-1,1})do
stage(q*5.8,1,-.38,6.1,2,2,rgb(184,173,149),M.Marble)
stage(q*5.8,7.7,-.6,6,.1,.25,gold,M.Metal,true)
for i=-1,1 do
local x=q*5.8+i*1.93
local col=Color3.fromHex(string.format("%06x",Atelier.styles[i+2+(q==1 and 1 or 0)].color))
stage(x,4.85,-.54,1.25,2.1,.69,col,M.Fabric,true)
for _,j in ipairs({-1,1})do
stage(x+j*.78,4.92,-.54,.32,1.8,.51,col,M.Fabric,true)
stage(x+j*.33,3,-.54,.58,1.9,.61,ink,M.Fabric,true)
end
stage(x,6.39,-.54,.87,1,.85,gold,M.SmoothPlastic,true)
end
end
prompt(kiosk,"Купить или переодеться","ORVELLE • Ателье").Triggered:Connect(function(p)
local r,h=rootOf(p)
if r and h and h.Health>0 and p:GetAttribute("OnFoot")and(r.Position-kiosk.Position).Magnitude<=10 then
h:UnequipTools()FIRE(armsRemote,p,"catalog")
end
end)
end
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
if(r.Position-Vector3.new(-10256,4,1126)).Magnitude<=11 then return "look",h end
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
if mode=="look"then
for _,s in ipairs(A.styles)do
local item=table.clone(s)
item.owned=pr.owned[s.id]==true item.active=pr.gear[s.slot]==s.id
table.insert(out.items,item)
end
return out
end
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
if mode=="look"then
for _,s in ipairs(A.styles)do
if s.id==id then
if not buy(p,pr,id)then return "cash"end
if pr.gear[s.slot]==id then pr.gear[s.slot]=nil else pr.gear[s.slot]=id end
A.changed(p,pr)A.style(pr,p.Character,p)return true
end
end
return "error"
end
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
for _,s in ipairs(R.boutiques)do room(s.frame,-23.4,23.4,-14,34.4,12.4)end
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
if R.byLot[i]and i~=R.bank.lot then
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
r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(300,19)r.BackgroundColor3=Color3.fromRGB(16,20,27)r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
local bar=Instance.new("Frame")bar.Name="Bar"bar.Size=UDim2.fromOffset(3,19)bar.BorderSizePixel=0 bar.Parent=r
local a=Instance.new("TextLabel")
a.Name="Part"a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0)a.Size=UDim2.fromOffset(172,19)a.TextTruncate=Enum.TextTruncate.AtEnd
a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245)a.Parent=r
local b=Instance.new("TextLabel")
b.Name="State"b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(182,0)b.Size=UDim2.fromOffset(112,19)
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
elseif key=="hop"then if spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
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
versionTag.Text="NYD R86"versionTag.Parent=hud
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
local chase=module("Chase").client({G=G,R=R,D=D,Motors=Motors,flow=flow,street=street,player=player,ui=ui,scene=scene,ny=ny,vehicles=vehicles,sound=sound,foot=footRemote,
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
rig.bar=module("Chase").bar(rig.body,kit.name,rig.body.PrimaryPart.CFrame)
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
local pr=street.copPrompt
if not best then if pr and pr.Enabled then pr.Enabled=false end street.copBest=nil return end
if not pr or not pr.Parent then
pr=Instance.new("ProximityPrompt")pr.Name="HijackPolice"pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=.8
pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.ActionText="Угнать"pr.Enabled=false
pr.Triggered:Connect(function()if street.copBest then street.takeCop(street.copBest)end end)
street.copPrompt=pr
end
if pr.Parent~=best.model.PrimaryPart then pr.Parent=best.model.PrimaryPart end
pr.ObjectText=best.unit=="army"and "Машина армии"or "Полицейская машина"
street.copBest=best
if not pr.Enabled then pr.Enabled=true end
end
function street.copCar(k)
local kit=k.model:GetAttribute("Kit")or ""
local want=k.unit=="army"and "street_garmy"or kit:find("^gclass")and "street_gpolice"or kit=="police97_t3"and "street_police97"or kit=="police_t3"and "street_police"or nil
if not want then return end
for i,m in ipairs(Motors)do if m.id==want then return i end end
end
function street.takeCop(k)
local _,hrp=character()
if not street.on or street.menu or not hrp then return end
local ok,far=chase.takable(k,hrp.Position.X,hrp.Position.Z)
local pick=ok and far<16^2 and street.copCar(k)
if not pick then return end
local model=k.model
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local at=chase.steal(k)if not at then return end
G.sirenOn=true
street.seize(at,model,pick,"police")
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
local style=data.mode=="look"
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
label(frame,18,8,w-200,32,style and "ORVELLE   /   СТИЛЬ"or "LIBERTY   /   АРСЕНАЛ",mint,18)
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
if style then stats=item.group.."   /   Сохраняется в гардеробе"end
label(frame,dx,dy+27,dw,24,stats,stone,14)
local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000)or ""
if item.clip then
a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
end
label(frame,dx,dy+50,dw,21,a,mint,13)
local entries=item.mods or{}
if style or not item.owned then entries={item}end
local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
if#entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14)end
for j,b in ipairs(entries)do
local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel)row.Text=""
local cost,col=price(b)
if style and b.owned and not b.active then cost="Надеть"end
local title=b==item and(style and "Примерочная"or "Купить")or b.title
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
label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены"or notice or(style and "Выберите вещь, затем купите или снимите её"or "Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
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
if data.mode=="look"and player:GetAttribute("InStore")then return end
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
if not r or not street.on or(data.mode=="arms"and not player:GetAttribute("InStore"))or
(data.mode=="look"and(r.Position-Vector3.new(-10256,4,1126)).Magnitude>11)then close()break end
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
ui:hopButton(spec.police or G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0,spec.police and(G.sirenOn and "СИРЕНА: ВКЛЮЧЕНА"or "СИРЕНА")or nil)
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
do local ok,res=pcall(function()return module("Showroom").client({G=G,R=R,Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,net=function()return G.estateNet end})end)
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
guard("foot",function()
local ORDER=module("Arms").ORDER
index=1 spawn()place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi})frames(5)
local ch=player.Character
if not ch then report("no character: foot skipped")return end
ch:PivotTo(CFrame.new(v.x+7,4,v.z))player:SetAttribute("OnFoot",true)frames(20)
report("on foot",street.on)
local hull=0 for _,p in ipairs(workspace:GetChildren())do if p.Name=="CarHull"then hull+=1 end end
local shots={}
for _,k in ipairs(ORDER)do
H.profile[me].owned[k]=true
local ok,e=pcall(H.giveWeapon,me,k)if not ok then note("giveWeapon "..k.." "..tostring(e))end
local tool for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end
if tool then
for _,t in ipairs(ch:GetChildren())do if t:IsA("Tool")then t.Parent=bp end end
tool.Parent=ch frames(3)street.shotAt=0 street.fire()frames(2)
armsRemote.OnClientEvent:Fire("volley",me.UserId,ch.Head.Position,{{ch.Head.Position+Vector3.new(40,0,0),true,false}},false,k)
street.aiming=true frames(3)street.aiming=false tool.Parent=bp frames(1)shots[#shots+1]=k
else note("no tool "..k)end
end
report("weapons handled",#shots,"of",#ORDER,"car hull parts",hull,"fire messages",armsRemote.sent and armsRemote.sent.fire)
for i=1,30 do ch:PivotTo(CFrame.new(R.origin-640+22,4,1200+i*20))frames(3)end
player:SetAttribute("Wanted",3)frames(90)player:SetAttribute("Wanted",0)frames(10)
player:SetAttribute("OnFoot",false)frames(10)
report("back in the car",street.on)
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
local function marcher(ch)
local group=workspace:FindFirstChild("MidtownPatrol")local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch}rp.FilterType=Enum.RaycastFilterType.Exclude
return function(dt)for _,m in ipairs(group:GetChildren())do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")if h and r and h.Health>0 then
local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z)local way=math.min(d.Magnitude,h.WalkSpeed*dt)
if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
local f=r:FindFirstChildOfClass("AlignOrientation")local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))end end end
end
guard("todayearning64",function()
local K,L,C,ctl=assert(G.career),assert(G.life),module("Career"),assert(H.career)
assert(K.todayTab and K.openEarning and L.filterMap,"Today/map real entry points missing")
local pr=H.profile[me]local s=ctl.book(me)local oldDaily=pr.daily pr.daily=C.day()
local oldFinds,oldBeen=s.finds,s.been local finds,been={},{}for _,w in ipairs(C.places)do finds[w[1]]=1 been[w[1]]=1 end
s.finds,s.been=finds,been
s.welcome=nil s.skip=true s.step=#C.first.steps+1 s.run=nil s.day=C.day()s.days=3 s.prog={2,4,0}s.paid={0,1,0}
local goal for _,f in ipairs(R.flats)do if f.price>0 and not pr.owned[f.id]then goal=f.id break end end s.goal=goal
local before=pr.cash local oldProgress=table.clone(s.prog)local oldPaid=table.clone(s.paid)
local oldFrame=table.clone(s.frames.seen)local oldCount=s.patrol.count local oldDuty=K.patrol.duty
local oldNav,oldManual=L.nav,L.manual local oldFilter=L.mapFilter local oldJob,oldJobNav=L.job,L.jobNav
local oldFoot,oldApartment,oldNoCar,oldParking=player:GetAttribute("OnFoot"),player:GetAttribute("InApartment"),player:GetAttribute("NoCar"),player:GetAttribute("InParking")
local oldView,oldLimbo=VIEW,G.limbo
local function sync()ctl.poke(me,true)task.wait(.2)end
local function openToday(default)
if K.isOpen()then K.close()end if L.isOpen()then L.close()end
if default then K.open()else K.open("today")end task.wait(.12)
return assert(K.test.view()and K.test.view().box,"actual Today phone did not open")
end
local function root()return assert(K.test.view()and K.test.view().box)end
local function named(r,n)local o=assert(r:FindFirstChild(n,true),"missing "..n)return o end
local function rect(f)
local chain={}local o=f while o and o:IsA("GuiObject")do table.insert(chain,1,o)o=o.Parent end
local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
for _,n in ipairs(chain)do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
if ns then ss*=ns.Scale end w,h=fw,fh
end return{x,y,x+w,y+h}
end
local function overlap(a,b)return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
local function bound(a,why)assert(a[1]>=-.6 and a[2]>=-.6 and a[3]<=VIEW.X+.6 and a[4]<=VIEW.Y+.6,"Today outside screen "..why)end
local function same(t,u)for k,v in pairs(t)do assert(u[k]==v,"state changed "..tostring(k))end for k,v in pairs(u)do assert(t[k]==v,"state added "..tostring(k))end end
local function hasText(f,msg)for _,v in ipairs(f:GetDescendants())do if v:IsA("TextLabel")and v.Text==msg then return true end end return false end
local shot,pics=shooter()
sync()K.unread=2
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
VIEW=q[2]frames(4)local r=openToday(true)
assert(r:FindFirstChild("TodayEarn_work",true)and not r:FindFirstChild("TodayDailyTasks",true),"Returning Today didn't default to free earnings")
assert(K.unread==2 and r:FindFirstChild("StoriesUnread",true),"opening Today silently cleared unread letters")
local buttons={named(r,"TodayTab_earn"),named(r,"TodayTab_daily"),named(r,"TodayEarn_work"),named(r,"TodayEarn_frames"),named(r,"TodayEarn_patrol"),named(r,"TodayEarn_leisure"),named(r,"GoalSelect")}
local min=1e9
for i,f in ipairs(buttons)do local a=rect(f)bound(a,q[1]..":"..f.Name)min=math.min(min,a[4]-a[2]);assert(a[4]-a[2]>=35.8 and a[3]-a[1]>=36,"small Today target");for j=i+1,#buttons do assert(not overlap(a,rect(buttons[j])),"Today target overlap "..f.Name)end end
local service=REAL:GetService("TextService")
for i=1,2 do local b=buttons[i]local z=service:GetTextSize(b.Text,b.TextSize,b.Font,Vector2.new(10000,10000));assert(z.X<=b.Size.X.Offset+1,"Today tab label clipped "..q[1]..":"..b.Text)end
for i=3,6 do for _,t in ipairs(buttons[i]:GetChildren())do if t:IsA("TextLabel")then
local dims=service:GetTextSize(t.Text,t.TextSize,t.Font,Vector2.new(t.TextWrapped and t.Size.X.Offset or 10000,10000))
assert(dims.X<=t.Size.X.Offset+2 and dims.Y<=t.Size.Y.Offset+2,"earning card copy clipped "..q[1]..":"..t.Text)
end end end
report("Today earnings",q[1],"seven targets",math.floor(min),"no overlap; actual free cards visible")shot("today_earn_"..q[1],true)
K.todayTab("daily")r=root()
local daily=named(r,"TodayDailyTasks")local footer=named(r,"TodayDailyFooter")
assert(not r:FindFirstChild("TodayEarn_work",true),"daily page retained hidden earning cards")
bound(rect(daily),q[1]..":daily viewport")local tasks=C.tasks(s.day)
for i,t in ipairs(tasks)do
local row=named(r,"TodayDaily_"..i)local amount=s.paid[i]==1 and "ГОТОВО"or "$"..tostring(t.cash):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
assert(hasText(row,t.text)and hasText(row,amount),"existing daily task/reward text missing "..i)
assert(row.Position.Y.Offset+row.Size.Y.Offset<=daily.CanvasSize.Y.Offset,"daily row not reachable")
end
assert(footer.Position.Y.Offset+footer.Size.Y.Offset<=daily.CanvasSize.Y.Offset and footer.Text:find("Новые через",1,true),"daily footer/reset not reachable")
local max=math.max(0,daily.CanvasSize.Y.Offset-daily.Size.Y.Offset)
if max>5 then daily.CanvasPosition=Vector2.new(0,max)task.wait(.08)local where=daily.CanvasPosition.Y K.todayTab("daily")daily=named(root(),"TodayDailyTasks")assert(math.abs(daily.CanvasPosition.Y-where)<2,"daily scroll position lost on redraw")end
report("Today daily",q[1],"3 original tasks, amount/progress/reset, scroll",max)shot("today_daily_"..q[1],true)
K.todayTab("earn")K.close()
end
local points=R.extra local by={}for _,p in ipairs(points)do by[p.id]=p end
local guardGui=pg:FindFirstChild("NYDLife")
local function mapRoot()return assert(guardGui:FindFirstChild("CityMap",true),"map shortcut did not open real map")end
local target=assert(by.taxi2)
L.job={id=9901,kind="taxi",phase="ride",pick="taxi1",drop="taxi2",fare=1337}L.jobNav=target L.go(target,false)
local r=openToday(false)K.todayTab("earn")K.openEarning("work")
assert(not K.isOpen()and L.isOpen()and L.mapFilter=="ПОДРАБОТКИ"and L.nav==target and L.job.id==9901,"work map lost active paid route")
local map=mapRoot()assert(map:FindFirstChild("MapRow_taxi1",true)and map:FindFirstChild("MapIcon_taxi2",true).Visible and not map:FindFirstChild("MapRow_race1",true),"work map category not actual")
L.close()L.job,L.jobNav=oldJob,oldJobNav L.go(nil)
local custom={kind="frame",name="MANUAL FRAME",icon="📷",p=Vector3.new(R.origin+2930,0,365)}L.go(custom,true)
openToday(false)K.todayTab("earn")K.openEarning("leisure")
assert(not K.isOpen()and L.isOpen()and L.mapFilter=="АКТИВНОСТИ"and L.nav==custom,"leisure map overwrote existing custom route")
map=mapRoot()assert(map:FindFirstChild("MapRow_race1",true)and not map:FindFirstChild("MapRow_taxi1",true)and map:FindFirstChild("MapRoutePin",true).Visible,"leisure map/category/custom pin missing")
L.close()
openToday(false)K.todayTab("earn")K.openEarning("frames")r=root()
assert(r:FindFirstChild("CityFrameCard",true)and r:FindFirstChild("CityFrameRoute",true)and r:FindFirstChild("CityFrameList",true),"Frames shortcut did not open actual album")
local framesCount=0 for _,v in ipairs(r:FindFirstChild("CityFrameList",true):GetChildren())do if v:IsA("TextButton")then framesCount+=1 end end
assert(framesCount==#C.frames,"real Frames album entries missing")same(oldFrame,s.frames.seen)K.close()
openToday(false)K.todayTab("earn")K.openEarning("patrol")task.wait(.2)r=root()
assert(r:FindFirstChild("PatrolCard",true)and r:FindFirstChild("PatrolDuty",true)and K.patrol.duty==oldDuty and s.patrol.count==oldCount,"patrol shortcut automatically enlisted/paid")K.close()
openToday(false)K.openWish()r=root()assert(hasText(r,"НА ЧТО КОПИМ"),"savings goal removed")K.close()
assert(K.unread==2,"shortcuts cleared unrelated correspondence")K.open("stories")assert(K.unread==0,"opening actual correspondence did not clear badge")K.close()
assert(pr.cash==before and s.goal==goal,"Today changed wallet or goal")same(oldProgress,s.prog)same(oldPaid,s.paid)
report("Today actual shortcuts","work category, paid route, leisure category/custom pin, Frames, patrol duty unchanged, goal, unread preserved, zero cash/progress changes")
s.welcome="free"s.step=1 s.skip=true sync()r=openToday(true)
assert(r:FindFirstChild("TodayEarn_work",true)and not r:FindFirstChild("Welcome_free",true),"fresh free mode not earning default")K.close()
s.welcome="pending"s.skip=true sync()r=openToday(true)assert(r:FindFirstChild("Welcome_free",true)and not r:FindFirstChild("TodayEarn_work",true),"pending first-session choice overwritten")K.close()
player:SetAttribute("OnFoot",true)player:SetAttribute("InApartment","studio")player:SetAttribute("NoCar",true)player:SetAttribute("InParking",false)
s.welcome="story"s.step=4 s.skip=nil sync()r=openToday(true)
assert(not r:FindFirstChild("TodayEarn_work",true)and hasText(r,"ПЕРВЫЕ СУТКИ   4 / "..#C.first.steps),"explicit active story no longer opens guide")K.close()
s.welcome=nil s.step=#C.first.steps+1 s.skip=true s.finds,s.been=oldFinds,oldBeen pr.daily=oldDaily
L.mapFilter=oldFilter L.job,L.jobNav=oldJob,oldJobNav L.go(oldNav,oldManual)
player:SetAttribute("OnFoot",oldFoot)player:SetAttribute("InApartment",oldApartment)player:SetAttribute("NoCar",oldNoCar)player:SetAttribute("InParking",oldParking)
G.limbo=oldLimbo VIEW=oldView frames(4)
_G.DUMP=table.concat(pics,"\n")
report("todayearning64 PASS","3 layouts, all original daily tasks, real shortcuts, returning/fresh/active story, no rewards/route override/schema change")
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
