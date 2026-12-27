local PART={start=true,boutiques87=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpuJ!m0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se6|6)pe!Ft;I24rFwEc>;~JnZ$nqeqIZ}TqZw{t!%@MsZzshh{BWp&)O&cxH+Blqi@Pr@AzHb!p&m-_1iO|a4Txn@1BGmgSk}$)DVBQPk0ptPe0rEYWI(2SYFGej5XV+HxAW%M>7*N1S2M!_|2nfjl^5N0J5i)`zlHr<0aO4drt)K03F$c|nP#D`r9!}FyC+$!OVvIn61}eOUpw><{?TnvA?c-;U!L;g5`oFhPmppCqjNrvUeA$R^$%J8_Upyx2!WWKZ!;yd>0_3{RlyDvQHuzd2fC0nbiP}{Ib(v}f6m3-W&pBhuY%<XbKDSXKDJsQq$+cp%=okGm-g6Y!#>RC<Q`|&+dV#8|s_HC*>Ah1U`_}m#I3sFG@yDB5PRoN*(7=<n{>zYf-uaDf?9Z}&_*Z_0t4&1rZ@4<6rJIPW#STIFFR-firK>jS><Wbz+yx2{T9}x=dZDb{hEoZ9ajiKdt+qO(w-S|+)bs429Lga~A*HIz0@JEfL4ny6q4wXB)itXrJkTq&)Mifr<9=5hOP^udn8J$xKM1&JfU`?ft)*NesYzF}_1=b?jRxBJmvTJ*eyujn$a!zew;|5Qg&TE+zzPco(~b0o4h<q5wYzztX5?Afyk2R~rZYKvx)za0Boc{UK%fl5$XhX>PJ`;V8F3#K4s3k`boY=Di4=e-Q!}=k0|`=Z(TLP8n(k;g5mJx15!KByX}#s+!qWM)KnQ=v+U@WmiMY(*Byp9h>va48PzckJK0cXS+b>vP!NEJJ5Xq25JfG@=uC~103RE<-0)UVaLcX!9hd~Heqch4IPMwZP^EB0)z=fw`lLC8R4b)grb4mftiOV4FaaTetWj2MKrcS!>MXE^6Ws=9#Mi#WTj&2>?y3ZW<GBW3*(Torgi5?5bjcgpt6dH~2eB3&nL`V_3URQ`g-Fl-ICw2^brPxDh{l7%Ejw=A(X87KxO?z7Tm=-nvKA~7aPq1Pin@0QY*9wJpg6@W(>#dF1Y|w>uXFQO-*V5YltXA7u2BTXv;KGZ)*w&|gz4qyZLJ22QXyFXRkidG0613sp*jm?`tA4)^PL_rcf_n2TJy|Tz97HsL<ZC_XwKh|;jHbegjTbMYMcsI<qRQ0NkWHa&h&wud1^zdj8NAWT81*kxLgGFd%H{0B-M<s#+M9dmY^hZIN`ED@JXd<kP5)!FO{RA7ngkX~s8ZPMB(L27rG1AW79{)N&@#<ArOTN_1U6%i8<|9TG_$%M=$;5SAjUwSGZw%>(Lq+_$w1nW%`)l3!Ovyo<?$VqiLgo>Y<r4Ylv6~65Q%`9h7K9IL`FF($YYhln7vFR9OaA4RpMj`FUON*l@+4}UCte~sMahLmsbijVW|UP2!H<;<t`MhPS@_)Mh0y}o29bB?McXjv965G&KfKoxq%^fEQm!VD|Q5d#ZYT9jok$`NrI=*3A}8jTrxI`Zz(%z2S{mkEGu0t-Ez^<rpvrWd$h4MRtCC^Hr*}#aigKFa>2-Xto+i2@b2Z#(&#d_a$pbI@gB27rMtLE^ur5cr8m~xwtNiAW8w)z2>3RVNvHtM<0>S*mG+KuQKzFBS^1TfI#)h8XWm+GZJE8N>#kpjl5=ywBoqpHk2JZZZ=amEQ$>=Yn#}xX>7Ca3(`{y{^cnkW3F=j&lFozMM#2dj_*QiQQ$7x{<7<OEIT{NvtuR+7fVWsJok~mgon7~n9h7g)9zC;s(y-Gc-ocH*JKZ_Q`fw7C`y3hV0DzGK121x~c#a~5X%zBD#c*+f1TLU}QFR>`Sb;)<6E9<g2dDvF3ci4g${zqON@NlbCmU+BL2*qRV0~k5G#aHBL0FNbk@B({6mKs1;NT&|`sa@h8IhM=zcYuJjC^?X$cIUZmt+$m3T9Dtk|tF0Di@6bEiL^X1PO~mmyc{hlr4^mM+Xlj1Z3oFqNM46f0x(&^~}4<{<TzU+DnTmofPAiS#3Gz{eQ1fWdzc7*8X=N>+jgU|KAV#;n7sP^QjgwY4{E|lE&mFCfL2#2fJUN{W~W{sd;N>6!*P9E1gwRTRnsGZ^RzYt@fpZ(SGSl6E{}HUOpd9&Pn^Pb#)laSuMTMVid!y8JmQA+S2%#l6&Hdd$5;R(wj|hEvt<w^$BZVOh+n7shqgq*2dNCd(D`XV0rDd)W(+8Vy>T9^-Etm*2?KLt4nNgpJu$S&D)jB$Abrs)7M;TsnO3QTFSRiw#;f3p*kMZ2_o_yAWlBW4BJ94bT{6N+-pvERau@vg~UD7jgyg5l|qo-(-?6bEQ4Ujg4Tm@%O*S?Pmeft4a%UGx2-`FbJ05$HTAgMaUHjLo?YQ+9uhm7eqk4s*JmcFct)DHZY>7k^}kRWUKi$Fr`QMVvaWv^f|1`415Ylgd7oIFt~F~K0TdL@QW;^uCwx|o%virG6B2mA_O;l@l$q7IvWOle@WP4_`V*QqqP#(2JL1#6;haC#NhB{dh8b2OVXiDzDH$w0*l;XJ+h&vWU+0`xbStjzKgIagtg75OOr0ZVztv(5WgP3q5c&13g;kAi?=uQ=?ww@r04U}A5>jOwrd%ooZUK{0sN{A!x+8+1AOM3v02mx75lQ3$c}OPk;s=!D%aO;A1hfb#2}CdmK?)*ckU?NT1PA~GAOHY|sICWfJ~h|4k_GVG8k?FLu5@xClWEOaotONVK-gsV92Yw`p+5<vV4K*+YSp#Qces!#SN6054(~f&7+?$ho}QYAD^@T*uWs@wriz{I+7MR;dego8=ErLoEKonG`+OobWjea&!er5c{}%L^H(aWJ=ewop@IX^Tcb!-)Yf9ib0Zmg^&_bev|MV9pRA^mO+#W-#GgL`hprUBe@*qXV5EWTSx}=WHi)Ax24kYRDR7UGruzS>p^0bq_QyO=vO*usW*;=uLdUU$;A5s=r$@|;d`o@Tk@P`wPKR;^cxLlyAhAHM9LFnx$r7!HF6Yixnxsi!Sc|bns(Lqt$Up^{#2@Pgt5QLCj*=K|;TnJKf8^Pakuyl+zqy`}7@H@!tg=&8de8zFh#yVfi9%6F(e0gqj5Gm=B7vt~WjKHTNJ@W!L1%SzY`DEvier;xv2v&Tc;TJ*HzDneGT|J<lW_ikwtB|=R?U>2MN`pI518xJv^go3Bw+dR32(~3Z8@k1`M7lQbDWwc6xGk-4R!H<vb9L3~c}5eV|8>=%^$W$sRV^{SOG?k<g5^s9@DSYUkVmAk02E#M*>Sae#QzZ+77%}qY+;r<vxHW0+bO)E46cLU|D7D6pTne)g;f%m8*9CEV30PArAfu*?I%Z*oR_d^mV<aHl`QQr3VHdpgf?i+o0~Va>uMm~tWP~F;Ubcbo0EU5uVnpNxsqPD`Q~!!2J(dcO8XT4VRgQ!Rtk$8hF(}%3RH*7F9A4Kw>wE4wJu*HP^FfR=&?>M?0o;qctO~87uo28%!T%IxsWwJjod}Y-La*D{STQKoEK7pE8xXm|3*d<Mw2I37AAa=N9`pg9-77hrux390zOS9z%Qi|lUWccMDx>C{ZHngf_LD~Y^Vw9Km*%TS4z8Mxcn7<4xy0Q(Rzz+5C5_F_;R#FPi8qx+9=4S`j7*?xsd~0GLes*wy7SVJos`HFa!<7y&8<XmcTk-%h_Xj6pA&G{D_F^8e-GAt8MawQ*todh<VRukUzx)3y2+J-X3lkbs_ZU3xXYf^FF*;JWeuY=ciWnwumqD!J`Pq9D}$&s*lXoFJ`Vna!hP1Ef3jAI=8aS(-gaXeEp5u;i}iv%UXioRBQ~%rwLo#D4EwP2#oZdBXiam0b6Myz(t^@dvq_^p%gnKoRwYNnt#x>;{fE~ai4eHx<sv9TdlqFO3i*_?qqBG!I8JBy7QQ}7eHUBf-&`8Am8#h?B~h8pf&Q8Uz8n0H-&}7F(rU>-K_=xo_naxxa@ny{UNgO>b!M3caqmQ3)V%(e7utBw@Gt#eE=x*W6LW@LyiND@aK5ulo0~q%xTpC<mM||xkS;0E5t!JN9$})u!$nKztcq1<mOY|DMt<Tires|Y<Gc<WL3Y>ljp5u^-y6UGmHcEX<;qF27EN5`1|pe-vk~-N&aRP&3PPtWf=Fjg8VnB*W>IH`>xs{v36p}bVnex#1s1*Xswi6+GDm{zX0o4G${wPHNCRiOfk_%3xT#K2ZPHhiEr~*oGM0qAi$^1dVGmHN0ESc(2w_j`mrt66MKR~!7`KwSHxD^Xc7s*IRJm=p95jL&tm&f$dq9jVhaTN?f+V|9Pj2tdmr1iiMBsBc*IbhFu&xVXsdd%Rdbk*=H@9Bp+G@5kOE-(w8gWY^MHJTE}jr3Mi0^DsNWZgey-k8+h6I3CwgE?xtIBk8+zf{B-+)t8ANlAvL+u62@V{~fh~2>3O@LAVS@i*Q;%LGmd+I9(kirTYGTB__h;~7C+)40vM7y|Ru=fT@J)Jiv)tnXPj<JZWzo9UrObE=Vit)ph;DWw7f3VgxC20)f3;!^p>y8}k6!PVKPpo#v>^%Ci5d?_EU$q?A+Vq@(AJdNd!WMXTkktcD0x$i)A9L{`~~h=PN{z$Y`&F3Y{t}5g$!B{vwq7T)^qR<lw`Hbmw_!F&|?n9DAC`jTN^AUgBXfyVh-A-B6im(-1SE6d}>yI?Rksoa*J~5f03V3RD2KlJVMBv<6WEbzrR+N24*(6A!`jMHBRUCP-~&y2tn0(=MPEu&E~mW**g|34tHQ0$U%=s=f4mWg)T^9>_Bh_I>Y<z`Jx^E!bYuYMWaO-0A>OVp!(R8@*R_;hjr_bX!nl9$hVGhowi3R0t@V%fS<{X7y`6c_UlEAJlafR3&9X#XmFv7T6ci|@z`uO@?Ij{U{y{<2cib)b`%LZ>;B|P${BwSdekRm+y)nYVd%jy!0t@|dXj`<7}iF`B;d+~hzcerBxD{eV*8ezWe27nho)owN&lP`Eg0;>bLWd0kThDYZhLSN*3-$Jw>P5`-~_WoJmdbTboFqa$39MkCS8XPxA&ELeUrNY%XZZ&Zqd_6#}2N;O~t)S2BN#L{*>cjPRt{u4rXjy+uL<35{Qj)kR5HOfmsr)ik@N=ddj{0c+`ob7^E>yc-&_HUz?IN578F+!@B*kz{&xZLgZ&pi%*JBGij7?-rE<%245{bztkR!ZL^a|5i5Zs=GWb5`Ia2dB7ePq#D#lyLhVTKxJpc;s^HSjEEk130IZ)9w^s?;@7PPz&Mo8q2zSE@Q~3&Hu9GUb;0CVKc`F04KS#$KmcP#fix?2l>_KrJq<y$``2)LHjex-c&MO3^ImT-;7fJA}4;1g4gR*y&BdW=Q7x|sSw2R<5iR~kFNEDrxN$^D3gH_Py-}sQO#87lD)&w6&%)xqdZKwUiTrrvrRlV@@t@~CZg;CWojO?HNtlf;Wmpx{gsgyWRET>PpC_nHdKx5l<)0Y}axO;hD`9gi-xEvm>&e6jseT!ohcaWWCRX3SrtjW%_ww429*2jQDNKvjO{pm54>njFP|2v~ZtnX%aK^JpWJXmqg>{wFB71V?x$13yK%5|S(A?6cA4MNlunkE~J0Qr5qW}p%gC-4Ux2+NYe*!qlV*4eT&wBHCP+Cb~_txAWu%R6Bvri1LW4_T5BX{s}W?oZ?OHHGB(WmrRwIg$P}qI*J}=!cxqXDUa=2mrf^IF|s|NyEMB6uAGyW=^VhbmH*`MFSjDKBCb!<8^3&Yn6WwJXMj_;W>ON`Urv*CB<Ev+F3bf=8T6CJ7oY!2%cvmGeE&CXc+*E;tOw&dj7m0BaL|Apu7Mi1Q=0-XKe6*KS%|Cjk?i<TIDNRnb*LFSa6hnWuK5PxK~L59Vn2Bnj|o<#EUMAm=}PFxQyaU#$o6n$T0vjH7I;v1(pV7^_e-_h>+>4-nrC@RnI-tOls8c%s52;E`S9gSzzf=+BT`JsPm&Zj0RLe`z$FI_MX=3G>oq*ouyGZHOuKZWdD%kwpT)ArCU7?t-r@f%qJcb@?JAd-28{m6N^8`p>FV~Q$Ts9h~sSg*4h+?fGMa$`14`$Utz?<F|`0{lWAzIPQU4251OWV*i7SO`gB!0QZsZS_lfAIZH9@E@25JzRw>ZdX}c~YsW7=nQ|ATpSl0FUjFuNqx+=gbr~e{B`}4S1VWn1X41m0JP|{P3me0u%GQ_P9@MPd=%<w+&3J;NJ#S%2;VFc)wNet_Rok#-bbl}IZ&g*9Mtv-_axao0{lm2}jDQK2xu}dbuI%Xug+e;iMwm{A<e=#A;yk#C36kRldQY#!6K(0Cy5;=J>SnLcD;PeCo=+yb`;WG(hqz4<lOl+Q!s!aG^*ST(q1OwX6Q<_(^Tzcg9b+QvvUY=JAiDlPtfa4LU7L|xugm~$XGw2_P*fx(?D#?3zjOZ`98DRk7fbE`Daw(vxsHf%t`;}`@1gSVb4~`1+o@{}uQ{}@4!~4-Rmt+N3cC~c2I-irkfbR4h!&DVWC_%@!h?}La3R~@!xub4@!?I}r0|lxHg-(NST=~2Rrie?r#9xVZu-y7+ssP^Q%|VB(BT6LEv8}^h%ZA!6>ZS}3r`8Fs2P9yG!1H|eXv_8+s7<RWhtBvLWwsg*F6E5DXql#WowDyf8YL&s)pGy5*1=#|DbY%1IBPw7FEqzl!dgs=L37e$1*%~jnB4_(WRIvqm~&q?1`e8{iKo*j6XBz&bfFSJJAC}8`P)UYo?QnQti^83P)uD>K;RlG1^kJ=!}`;Xc+*V+k;=~ib{5zp{0$m8JnSREDpj*;O7-HUbzB#1Vqi>Bw9n2#r7DSkz^UCgz5oKq=E2~&L)%Byh{$yN!DB+faYmdP8_kmR<WQ-LtJcQ5A#G^!ji>%qO43ve)6tyA<;Vyk`(1AQ%ozu4EhqsILovrwd+s6It!qg<L(L!sjdV4=mTlVbdk+adsM~il>Dc3dBOwN)mUMkjN#5^bNi-XpLyo4-6}hmn^5E&HaYZ+8Ap<Qf10r*OjH;HcSfu)B(mdT1XqKClm_<C(gg`-9ol}8qTySS2x!0Rsb=iDaBUIe%UQ2`5<Xf=RH+*NInn^m=s$9a?wez(~H+@&+P<_@cqVqEY%2OhG(4`UG;siAdCX|d3=20v_z&_N{47k))#zO<<4$UXi^9?!T;eUXb#7;2FsvMEo`iUiNW_-SelvC3NmPj<gXWpMaHuSpj4f=TMyf9ti0q}i`BgT}{Sh2Pbz+wQ?3Nw-HzdFEIQDuwLQEBEf3h-Ozh6v9tC0%-Zb^$(3={^(fZEEYDBO<z$THcnzCcoA55=uw>CI@Q*g3D6G7yya6<$9yKj|9@1lWjETr4xcVWTj5RIv0$KCZA>|ZlAh$z2x0ML*7VN67q+wLm5xz%C2q;>q3Up6oMfZj8#Zfa@W{kpvODLt~lL98_WGw=k3QsIow$-XVBU56HYEPybBluYPZ@Lv>4zwX0MSHk9PzoDbnV)wSDrHT}h)y=(sd+c9E(9jG^LEUZZ^jk}ltwf@o01l^9c(3Ug}S#|vspVi*9Vb+w_sVgK5~ky58Bj~)l`v<W_N=t}TfR?D5hiDboGZ3ijoCnFajMCWbYM&`%@;qw|R$T(Raav9T+bJhc7Opq8pdP!#(lsXNdu)G9VHV;w#x^uBPL!vW87NzHgYc}S)_b19pc~gSy?JW9ji-L$;hPmjVL%$g~r_J4%ZZy|j4NN_!pKc}d$(e!7R9I4ry1*N^IHd#2^;s6h@-c{Pvx&=35S#AW!v16pZ2!=74aYD3^e`j$+v9ZJ-Nl4a%mEBo|DTuT3l$f!_vpa2U;L_Yb`7wWz~J47w+@!FN&x>~8V~k$4ENM=5NAqKX|oD%g;2gFzYS>AUU228L~{;*8{Dy6COpVfN`v~lyLG4;4Q~P;X#Y$!@O&RT8KvC8=BIFJIzsp=>j?Mh))`+-3D!FW^vS7Wu&2UX5hSZd&I)Ci0%u<tk%4WcnjZqafa;e*HN^-9WGM!2+C$wJuS4vW*1=yMHU0in*7wsncQHW{WBfq1&mjMU4O9jDWvFs0Fz9KVN|<J2NwGiyP^4r;CpTowl2@_4Ae?)sYC&{{3pUNxNTU8t5KI&~q!ansb_m-9%0!L-HZ^pSg*YL)wul95U*5trDMy5y`ejg!33nwAhzM0xh*|i&M-6!P_glkeykbMclgbf*95;>}k(@0vPtA4N&=)|{{eV}POyU@IVe5Em<5mz`sWOWgr83)IKoEqT97QiE1i;7HH>49OORmIb`xfW?HVOPbFHM~Xe|4Rm-<k!?<lliQx%Sw??FynA-r74=3y*I*)b_ABE+;ESILVPXrA3hMs3$1>zGDtu*9+6p+1nYyiIlD13`u1e2_b6fzeS#}j7Y?`c?o8={Gz^Z5@#f4wFo|Ej=NF;H)}x2ga?9Au}qL&r&*=cr~@+B5NY@?P`ijeORhMZ3`=@@E@n-;Yxz}%{?k0-2$7H}rfok=N|Qk!DiS9r5iBncZHW^&tl}Qn-17-?VDiHcB4rML!{V|(b04%WI33&tb5I$nOaB@QV!`sWVf@ARX7*YxNNAWPYKn1|@dW3AAN%*~w}{^2hsQ6DIfZ$cAQ?urv|bMYqVN@5_biy6?R03$zo_HnxhjuK_+AdC!VqFDXny1OPFj#g&G4Dq1z9Wy*|VX?Wit9xxKk0r{s6(j;7C}hHHNWI5)=V=5(Vu9TqpH303lBz4yGHfmT=fXSd<dh9zjJCOCoQ7AcSnGQ<IiGf3s{(t!gZX0~I#+c6c$Gw^-)3l-YKVn~o4Ny;nw40)!oRZlRCJqLmhjkmu<Z@HwAuKK$vnK-KLDDr9|HIlSOOr65jH_1%_4<yQ#fqe#bK<$;;s`JgaYNC&uRQ$K?-@kC&TZocU?;Y<bMYKO`UHzwFAPhHdM@!*|%)2r~NXX3rN!S4=#3w<(fvBMWMg{ofV2F7ZlbB+ETgni9h(${K`2EuI(gp{yZ(Wun56M*ivJd756Fg$7l;8KKYJ7_5fm>shL*ze(_sY(-XHN*0IfXGM;ygKW&$PU~M7MSIb=%8=FfdYC3Vhr<FOU>aTfU#8*C-~PrR@vva6_$5rz*>Rm1X*mF{p{)fQ@4EGtt8(#O11EJH!+ms@>v5`h@s{FV-5&H(RCYr-`20AksQ-!Wef7qNA6Wz8wQanC?Jg%Jx>*=Jklkz3vx9|B0R+l$}HWrCXt@BmWLaQSmT0<*+BTw$!mDmaaAgdj<aNG&L7NR3TNqP<_ea!De6F$6h=jRC1L2K>%?Cbi|HKRI2QwU2Yr@w5CuBSGh%GQ*blj_eSI<7A~w1bZm(DPCQqqyh4nbWij4K9T6*eY>>Vr>76l!i{ZB|DRRo51KB@>8gF04@qQ0>}ZnUw&OR$D#kR+ato3>v8-%Kq>32%$=ma&m2vwC;J-TAs>cLQB|lFPGvm>*D!%d_`<z;#)C=lXI&)W=3sp`o_oDl%R13}!oB=L1UKqsYtsz(s4scWzsXkw0YU#0Y1-pZa5JCjC#g2<12{G4Y3X0}w}B?<CPd8Mz@K>GR~@QoCOA?@s;wc5w={i$d4&Mi>?w6TF4bBQ1j9^Q@yzB4F9dfD=V;#(kQmFk?nv!5G$+#kR4ME{uo^EFsuWyAw@AkI7hM9|1#gq(SpGMx_9>9XJvu1<(k9Z<q8+%~n+)zmhC-3Q?@^4gb&Ma)lAOzW9GIs=v(8@wI{}Bh`asaI_-asGnW)49+t1Hx2^feaK6yoI53+za;d)GW}MTu~u4A#l1Ur+1Uvw!DwO#O()3gl=)Z<BV{$*AA%YolUE`dfLF{Rj4(YBq%71dyx9lQ6B%H_@5??*{Yo-oA@i^yQ;4s!M?(vXw3I4?vmu^uTDXg<18+O{-!COx+!}TihUyp`N%&d`)8NX~%O@+0gjv~|d9@$|_ig{=Q(;%8A$1nFhd26zSzg%;l>J-$BR;zDnS$8$bfiJcV^l4tx+xWOOZ&T}Vj3@O;(d$%`^m1f(}dd)Ao3K}g$TZEbYNq%qBm+T%zUiBV>4f7KXNYh!Z*Glmne}O0__6wK*k-s5g&|xW`KgSEIkqwH)J^uNuw}Ib)bsoI?Y9_Olb*S*X%5u)KsJX0!`ie2vMg8vdb7}?<jn%zc$i;tN|SMZ!DS)lUJN{zT);GM~EX(f)bq-pFKU51FQ8qXJEowKs>7D#A3H40GyM*l{#8for4?ck%e*VlBYqdH4Et#f1@Nsdr*JT9$uQXOQk>Cpp%IkrFheSI4<HJH2eqnl}FqO#$5RkP%SUKvW9?<OW-Ri-DU!RN0kB>v5u$v`@&5YLyY*bGGd-YpaUm|f=wW`@t#TW-JxZq;3_8Y#!^zOp`^ph39`}I?Au5%n^w|uMY@(Vzu8n+38H1tBB6jp1`5N8$6$xCB>G9RvnvN1yc?H}jH8DokH{p&p8*)R4ONlNh8I3hlGoDU3C$}J(p0rzp~kob336wF!uo|dmDMP2uERcjjNv~BVw(utF9rTR<P@M55q*-=LxKl*J;rB^^3f;j>uEUlpCNkKqusG5l<EeHirK-OUW)&0vM|d%fkoyP(i6~R7(Fi)xM(y)sF=)lYMP%1a*Twi3kiRmux@wW%G=X~Zl#FKMKg;$f5}#ta07wuoQZAr47KlT!$cEwV7^vbP>++FB*p*f(jf6{11D@wmq>p8+HJo9NZciD5#lZ-wsJG>@@I`PaTol_SLo)1*fBWP#}{mlf{ipvg35b4$2HBMl3BL1XIaA?MSm6-%uF)8%$G0~c@i}4xKF^Bp4K$NSXT>R?y``DAJXFuN1G=0Bl3?~HZt_;{;T`LC)$;b`pWW__qo5T%c7hG(*3F#%+v!$y3nkE1*2Lg)M{H9$5mU5H?uD?kH4at98`i}(~7Nva<H+cApF}yxj`YmFrG|7Sf;u`FU;JPWK}%E_~8E?g$_7#-wXDP{AdI`N0;1FDR(f<oUOfhG_JH{B}8(DzFq>=vG0Y`S{l3SX3m%`J!(K^oEvr`ff6C6A=V4@(F$I|*lh&-ZMvNtj0N-UEu+|qD_ni`WVK{)3~*uz6c#;To=W)je-8y(;L~7YJD#K@X0u2gxEdD^GjOko;*Ue0H-OOVhYQ{}y(m<w+_S~IT{`T)%0xKN{w8|d%Xi69OpTIElKY%p!ay5F5()6U^nfkij|KP29-ppX(Q;mPIx2S$QfdJ<79$*9*Ai81eW*t0EYMb?jDJDU{?;OddbVB))TK*idRYNi0vMiO(Ug1VlIYB`k`MTw*2NltX(!e_A9pgc%6lbu+>wm>VA3U*O<skRSqfL1B~!)?4hQP~W-I`tG<0a|dM;a30lDY}bga^W{p5w74iYVPvuy_Si_&Zn-O>b+<z;j@x+@7*m%TnEck#Ie)c;U(<9lX@F&nusz`yBXPzzXwvf%MQY;tAgJ^lGq{Jf86G*4h4pABVnYJ)l;;Y(Bv*xT(R)JC{zmN74Ju8H1>BOK?(dOncG?IhA<G9r7hQp#Z6N!07u_rn>IUbpN9OgE)*5NMMWH4>|m9YFFHA6^)SQZwlKV!{ka2ZGHxgVB-%u<@N6I$w3el9Zef#|g=zG_qKU!B=Cm`2Hgqo?m)a2=bWj%HnB8k${_E2;}&_9`~dWN}??unDcqxtXB@;_7`0_z&>N^B{ck|N-rtWp&L92fZU;2iwW41$f;i!T!ND;i|4#aVo)copV*X`V8u<u=Nx4?uGH)BFyO3%3XaTYK*<k$Ee@MKJSZPk{s}m$nR=cwtpi#}&mV2KMpB>A3umB0Rt1QvE3~!Jo9dNfbzlNyas*_SF_#dt0hn?>YqFKVFP;t?@}c>LrBq0OCudgGbkC5WFe@DFW9m^2cvC)7E?X`nyu~;_E!sL1;~FVd9QqK$RGnhYvZsY$LKIY$v8%`>xGDkE_W&7&1w5bk=iaFj^s+xq*v6muCO(OphZ`p)%<3v@eCP0!AYde?H&vQA)tEU|V>29CSu4xPEM8Q2>3Mz;dj&FCO4`-TFg=ZG=*Rtm?})Wa;Sn~=0#82+u@8h$XH3ea+KRyI2`n`wL*-WmLNh#b90b}$Efw?2soDxDF)myMV8`03!T2OQi*cV<1L;?+wgz{J2z;R5w*i(Fd9$>^F>_9CgRv3RK4o0!za^xF{kPXxQ_xB;mVnnlRVN9o?Hl?|uLf&*b_3^nTuU861a?l$JHK-o{>Cx@YQ;*}ERq&?fGfw$#S|4GeVRHRrS5}}V~uun`V<Jk7!+(Pxcy~|;OW6`jFV-&9RM0V*eY|$kT%#n4<ESroWrw$V~XsibaROujj;vTr};<#0)In*;tlff894}Ks%&_cZhzSyQ|+h{*3o<ls9~UecgyaP176WSVx&VSVVI~k{`7>X6Q%r-_TelUtpH2Qk+iyqqln*WHYTSb6A1^v7p2lX4Mjnzh==LMgJoMSOUMi)U4IoP9*P)&UDKMyXKZ?MQY|Wdr6fshE{<upy=Fa3^Ke>Nw5IPxg)Gp55U?Xt&Qg@XzZ5PT%6++ko^B%B#)5~tyx}|-kw2XSQI;|^20xB``)2I)+PT8v5L3kYZp(8>4>En0GHgU921jh8+YKHbwng!4y(yy6v7$n4h}bhzUBo-GBP(H%1Fyr)wlt3$kCDemoo+HF<)R8-yurc%|8u{Tc3k<Kj=kQ^QV!h@R~b2MD2HP+<?C)5mIvWbnLlopDs;_4TH?j$F_S{;NbNlscj18Yv8AD30$<JxA}q;+{hh+D6^p(hf5dGd!ft^#-)wTkTp<8<@}@=e5dV=LcEt2`rdEskZi6ueurr&#Sk`4lcl%ZOpHkVGg%RO^3x^J7Rw|SKv`skD5C?$zg2EFKh-#R{U&uwdhJvrWkPVtADU!87p^WbRAVzdnD<*0zuS^{lHI%XPp;4%5^n^S|O-t{NI9{|K;49+T6IH$Y;xdnKV8{h=I+)xlWu9Pt6oVq=8||4i^#VRDhJ*-}%Qv=P?{;H{)|jq7OL5Z6mt<0h@01IntqV=mtgv0_8r*Pu6d~CR?9hpO7#H(GmhQ4OL=#2Epy#%@a5wA=1GofW94%Z-#N8b7bP)nW)~KAsXbX2KHCiRmQ2*df_d{Se2>Vi!IGl(9=p6l*kreI+UcuZIij*kLEbB2EL02ym9=wb{qKMOF$(s(qm<?kKqP7mOq0L0pWTLJ^Zn-^D(c>HXHdiS|qpsaVGD3RB)`vfAB(uETFO+thIEU6uuvzQ-mgg<b0Bv2{4ageFyJ6djlFp5`$wTvK<vk*0^S{`aKp~noEZyR}NP<-{SJe{G<D3~6;PuC-g=8De3>z{`yoBnaU5rJno))_Vk29u2l7hZ*J^>2c9Jaz_Co#sO2rdK!T5(?xHDH5Cl7U<q1^M0C;A{Y`UA~Z;y+-?DD+6k|=E|twghKVR)077(Gbj<ra5Nxu-el66IJby&07gOp`?FpTLp$Vz9A3zXH^V9ItxfX5ypJ+XX3Bmw5M0aOR!*Q9El)I*oG*<V;-|Wk{<3h<8;_1GuB3gAT16ojx3$87U2j7(xhDXR7PH){Ww}T6Jm?G*@xs~7=MSaxPF6|Vc!T{U#85kqdr1iI$|~w>g9^;gar<7Bm${9@lIK66-!J<d!scaa)-$O*$>^|EnqDXX`E<M=mgAgmUR_OW*~aUIvf+unkQMgw+R1(K@zOqA9&t<(qYfS+iGi#tbRQ9H{S?kw8T(kck_G!mlN3jBxvh8PEq;jE;z5)Ze2Zc~Bur=w1L?2}<}ud+ksNm4?g$2UH1HA#bwf3F<s48W;!ip!7#}OtvB)o0S7DJ7CQwOX1U-a>QO_wHH8$EAotF5C6|^m{lBC%fhT^FwkZp?0O{$aLL4!B-DY=Mf9y&6hCOxjWvfV};2X8G&c|`3wT_+aU#B1LaqH@e?C760l!U9=3lYo8GzOo3yx*>eLwjOP^^AcM~Y?~9RL`#MW%W<l#al6=|gdG0z14`Q0VQ+cCFL!?}ba~<w+`lkE>~JMhlI0k^7fv#O*OL4*%sb=CQIZ+4K88qjb`=&L*fEd@1XXwsVXW2AVeBx4%HfBD6w}7A=TtGUnCU`LHqMN9Btye?Tv}-x6eaD-eUNiLfI%n2whi-R;p3DqW&oF(lzFtt@3=8v=Kw9&xW~D-sZHwgj_R~AI(KC?cX?>pw=i?K9w%u7UTJB1E<kuPk}4|!n90)U<dIFX=npNNg!MFT0cDJNfbazp<%6-Uq#c{tIE)ycUhm6ZC$q2^Lu3@=ZhhRjNB_W7_0<%7;}O;Y(1|xZf94EwX7j({;3N!Za)pt1OrDg(v*#DbMnX!`KO)#{R&zXo*o`M6?ZOgN?lAS<+SF;CfOvTv<%(<z5U5C|>N(`ZtL7?^12b%rFIkK!A??TsPfZ5*HWwm*Y$Gkh-XcV^MQ=^dtT+nf#St-HH#^F`@TWwLuL>M!)a~SqOoMHf>K$Beh$YjIMWRL|je+*rCy>vOl+XeGp`nV-zNt_&6YwVPyL41xC|j#N))Xwm4=zqw8mxR6y}LiDZAX!^r)R=8XIP=0zRY=P5y&ih(O?-4p^b`GupqbZWY<AWI*um<ntBPuYv+cZPv659K=PwdMYV6T$$QZuHqc>Jmp|?;0Zud^LeLIn?Jc&5k2?B~hB3=fP6(2t;MWdw+3czNBh?Rn<n5eJ1s(%-C@o$u3(<q{rf{Vr!S*o0==2OxVu%EflKofF8&fBtLr1+G0mD~!SXKTOT(JdG5@BY0ig{7;`D-)z-;<0l(ycR#5jvPnOhgmUNkUdCE?A8BD&RFXB%|^#jY(4?P}%F~uqe12JM1$PGxR1A{XK5u8hAP~9wDYe2#iO-6y`IhGjJjCLwT?d$fZ(dYJy6=BT|&YnnhcuHC{B`M!yvLo65RsEx-_F6c+WKbzmfq`q)2>($kf)9lvRWGKLDlWg@}F(*!XS<Npo_z%P)e3;IR^&cOg9#7YLOVB$m^hZ0h)MRQ6tAdqY@)frLW_`#rJn~qO)tRgT^>2T{`d@sq58p9Hvd7o}!FwXFy>~_`>`sn_Ry?F-l(I_4lJaCkgcv$Ww@T2Uvuaq*XI6zN;<&ij`-k4h&Y9o>+%?<&hb=dJJm=u1j5d*E8;jT-+bf%UCX|!WBbZ24(Wn1P66{<}AZ4i!`^T-REZ0&<|Q9t@PqX!5pvTxBc?&jMbe0TM5rxhN4*%Ul+V}SylQqIUiRr6vbmswR_{Dr1DIiEVVKEo?Q$?}i%G-u!2JV22L*o=Jbx;jFBP(K2IX|4kEH}odZ;t$&O?{r{}?uSGG;CPUhiHmWZM6{Gen6(QR=<Y;x&u9}QAIdfyf!0CImmt_fSl-<kkzIN|P>L%Q(`>@@7srS$o_UK!s55Hx_^QCyywPGMsv~*7nDt>fZTt$8?>ued1Vkl)E2$Hbn`G#8q+&2!4hD6-Yy8?EYw**UMr?^QY%jX+nt|H!fo7V&bHw~iIKes}oII4$9vy7l8B}sT{!R#27hs8yjAtddP#N%a<c0B!IhOtNS)d2h1m>vk-tSjw({SZk*&@&sHVW`&Y7Ip_9bO@^r;G|`TJWh3jtWs+(*9EJHed}`tb8oHA(OEOn8_`uRZvbn_E>Hv9dY}Aj^7VyXfxH-RN1r#Yo^8H%riwF^h!1p#$GuhR&g*9@f$Y~7q-wU*(hz7w{_6EGn9WDqCv2Nn+AsD#tx8E!z|m6`pihK$?v*E119O{9LP$@n5~j(<(mtR5tv2CGB`fnb!?R6mnkDE^9*A&7KbiomCr}lu~PX$X1C%jNI5aAvT@k48e(UP=rGbdg~!@f<Nvxpjwy<7UTIrb;Q@I}Xmnh}j~FO?an+z??ip@^;L>ASz*N}H;Ma%QOTChKyeQ})npx7F;=EqEfkWXYC3OW~h;M|Nb-8>dTBOGE!=qRYo?Ym5C%tAH%tBMH(Z?}goA#Y%-6g4H&GT73#p2(UFZTS&JF$WTh)zUsDz8wwaDVfy6a&F%1w`Q^PaH6J)~-ih7ks8a1mNF!4HVf#yB`EyaWSk6d9c<fqnE;3e6}8iiQ<ow02yfGxDllwwnC+ubII)PHw;tdHs^NK#sjwz^g>Kk>zFoEDv>2n!8)84Y=gl>U8mgdB`#u(m?_q6-MNVN92p2T<^0&h3=`1m(a|(5@{V^A3es+TiB)om)&h1IAl6U)NrYkuV4#qYpFv~_z29qB9<^T&4u1)=S55eAomCDIAsjm=>=POJ;LuQY&xkg_!p!zg5Do5`U;NS#Upu4T%c$)T6}@p-$Qy5Ez@i#;2q&b`b!2?J`vV%tbPG9Y<?RO}Q!Te|QKqgNe~z?`I~+s9c=~qAcLu^Wp!_E%Z6qP2WvwJp${j1rrGe0Ch-K8vm1iVi2eMR^trPUYQ4>`?eZ7!iX0Y|-W`rgNI16ui2-X^S=WTE=jSI0VM-sut4$^vVMsv@n5pfokGbL70l*9jjnd>;>OwQ6v>W{Gq98P|Q2|@B<2OZlFJa`o2kvkjOV(kYu(Am|um{}OL5c-MpRY*{9AoegE14G^vYb~4Ds6h-|DO=!oe^6vm4i|LvQtP?29}z04XVy=-!GchH60geD_zZVr7%6<{SGsArkG1Abvp0iIzkEw|CTQ)g2jlQK1suVoX*zDD!olQ}a@8H4GjnI|klfI3tYj0D`~VbN8-U+;1ShCcQD@l>lTH;cLUO>sp*&8c>w{^2t<*kvRcN6TyJ&EDXhlp6Pn`K_ii?YVJd^}4K_{AZ!-piQxA|eOFF!jz2gob-^+FK>TM?T(5pYh*{&F|}Hjg2?Fm9jk@gGgmIqGR$W3m2E0MEX&KboR@aXT>5MW%ySXb-e3K&m*C0aw?o26PsSMr(h!nujpN-_ZS{9oqQ&fr%OX4R&Vm7fgn~O`!u8kH|e3rHog?pV=)F6l#n9=M97QWRIrUo)W1`Y5#SICy^1uFHuJ;ZKK<wY1+%E&qh<@BeI*r2^f`$-#*{eH=&dab}b|&SVH8nj2a#aQ{8r+#O&KbZn*8QlcG4|Qeho{kctn}Q|-K9vYSLdjX~21Q2jQ@pVoU8zQb)6b@Y&tud&`i7+un7N1VWU$iqjD@rvk?^v*?9+;W=o2FLPOoFxRlUwzRU0(me_=5Efp{xB56a*)nhogAiiKx_4dD`OxbFw|Rzdo<TU_13xJCfkF<JTILqqFp>B1)6c0@u4yd%w2|uIH66FE=l@7T!A0_LJ}c#o>C4~64p?++5lVyqx(-x!=yP~Hvg&U0zj2Mx5UfbIwCaAtYbQq+z^C<IMCGlyk8bgo9=pc`}G;n&$!`Ter4a&fmV$%zU`<rH+5&K+ip@Af@z8^my4A;KBs9(F&JUiy;hKlG_n=h>RyYIrQXt4$EO%dE}Txhl3`!mTd8|KZ>1#Rt&ObCHf3;9>+Gbe=ec{dPu*}3cmSbQ5>`i3@p4;7+E{TUbxd!jw~;-{mt8@(&c0!fbtp+)&!(}bCyKsVrV7Bgal{$aZ#<;vz{djt!Gk@uAKu+@BgxpgB|lkSgC5zRpL=Oj7)-EbNEydb{FPKj1)NiK$y@f{vE*mj%L2`tXBOZbN8^IJwRW!84JCjlc=9NVQm6|Y@C+Mq%B}Syq*nJKp@PJ`Z~I9jv>U*kWG+rxtnWH|6r5p#LEROBF-D2P@Y^h<O9&$yptwxnu`hSVw0n3ip$z}Z74keuM4K`Qoq^r_r7)ET_CyUDNu)D2)E-D9&xSgkJ%>@!fPNdW5ePyO@-CAMBNbR~*}`}>5KC`?a>&t7EWo_l3Bzwv1|VqoxgKvd7o6s_`LgLdCQ_f(;M?>4S-;S$>L6vViB99CvodAN0}V*B5~AFjF1l!LYdDmOy^;!OHfc{%xp{)oet`5`wE&_7W%QKY6BRv~@f*O2p29UyP#Pkxa}oyZ(VjY<e@^YeH~ifEgF){)^0@bR!k8_`UZ*FaE{ZIiHx0Z??4ur#7Gnmbw)$dob_GVTC(Jlt(qDxmu6N2N<rp8bjc!2L{WVtD?P9^6GP?c9@PUBY%{3(u&)rT|fM`DlLk8fa#Zxn|o`<>~Y^AcT%?5_0BPN8V!(I#@l~}9X^g<e4{YC|~ei+sz75T%qMI)pJIC?DNG|ME90lKLq9zyVtMjgz+6NdUHt2r@w>13Nar&_@1?_-t}WSDjgAJcH2IEDZ7(!IzDHG?uN@KVZ@Qc5XN+7N5BZqFHbo_Oj7wgJci>;W&mRcf!X`(N8mId6O&{};!UHH-1aG|Z#4su<e{N|&cH!kag)-FvZ@wrdx5yw;&r$Kw6WMK-Qqwmzmsg2JI}tP@Bg#4UgG%<Wbc>&+0-p5LkS-HQuUUfs66SX0?@Z=E9b_|~m^o~CJ-7YN5*<*Q-Im%dQm-q-#78@h@vwacahQE9fGVW)~`VqlH1CbP_s@m-8-QcP8^>;AX6j(t^OCV0`NuGzBvlliin)?By0Y%z?RS)JkARfM2;LQqX|7Z<MaHLJli6#{W_9IoehUqjNatt)HF6&z7<I<ZZrZa3TYy;o{AT&kMQHfzRfUFXwdD?BR862&Yl#5cRiXd2};zu?UO#of~r$XSUb>7V;m=Wc_^#I4Sz=@r!w_d*_%RL-mV>Q?iwrH|h=Hm<o$<6JMp>8`UYIu&TGSB^gKr-`52ur2e=CiB!eQ91Md9BNWF!x~ZPOq-LxOw5qqBd8G<8BNA*y0@_{m)rMpx@3PMJpAm8CtFA5W(udW>6DGP+0wmjpLv*;tn~xUrPf5Eq!A<y0Uo3b2?I0v$JCd+B={MpVRcn07}9LvY4LnWEo<7)ttM=_qb#095;CGB602oR6c7*&q-1ST$|5pa{GKc!L`GD|XiXNBQ6*AB8evGs1Z!#`!rr8Ph+q{4lL;j*7dB*Uoj$7(R-BDdHB#@2hU$YOEl!D$sKeP#rBIv%f!0zKPjWaRDU=#QoRm}A8bP6#UdIq(6$o~8bfmzbL1IB6flWzB9~I7}<E5+Ob6bKi1gSt$tVw7sOipq*6A4Dp{xZ=92qZ}(jQuKt;9DRdB=3qX>rsr=qT_*2r|MWE6VIe_z=5fRuM<=+g<fg<Z$;8k`J28scjvzB*gE<)ee4_G>vYX=t)!P(E7jjgCXhh2mPkcJ%bT)eR$jlj%3A3RoeO4nOtTDc6uEWFVAA{U$;wz)u|1xCPc3_@voLQ`FYdgliKhNqY6rWzNIB->GwW~D9GmMis&86qUuZIpdw;1;<E9o0)~?k_Be0qI@iiOF=GkR_akXDn_Ik6=vpLr=%~#7AP&`HyD6OkdJY>!`f4jAGaG%t^uitjD%WlbeHo)Av4Hsl&!qoBG4EtkzqL&H&cZyZlR(Ug;A{T7jTL0advBP(on`@)}ter398d_|UHrPU$uvm0J5YLle`H4ajlZeQ(XlY3S-U4yLBL^m#`4Rcp@Fa*$cRGC_U^rD04blopl4D_KeWvE|G4W6p$*cEPvZ^>H3Hx;5r-K6|`E+pf(*Xg;2Xf$N;y{l4V1A?$i{3icsy-$}NJgMhHR@>eXGq?@IzyfGr0ueQ`*<v{JIVa&N2dh4MC5@&!~;=CQZ9Xu%X~+i<7TLtS^m?eUg~nE@~c?u(q^-JI?w*jr|r6e5>4!KpIgWEDxV4wuIJj)-@Wqb&+4z3y25sZbL!Z)>;GPi4m2Syc1K2erHCp{5mDQmF(%NeAPNgck&p;ws6teEGAbwwqLnA3LImRZh%hinK*9tnP~ZVS_q#Whf|L>pCwRK`Z<H^x{j@;B2^yD~HpSY#{q8RTPoN@rVFjs$5&!mYMQ7{kLN1_$0stYriH`{rof56@J*Mm*?sHbkWmDFeHMft>1r|sFl)yp-DCi?o>?z0R+Q*Z(U7H0HG?+lbVAJ21b;25eXK!;ySc*4k-?rK|b1C3}uP_wwj3`U-<e5640vP+?fwDl96Caj`Re7j@FkET`Qk_@;M77khTf^s^Tkdg5p;*O2A~kRM64xXmA~LEzl&CyQ$S%tg0d>%<96%9J%{gzY>~~u~L~w9CAfoz0pV3H-0|r9@=`SS462@i&hXXde-*(&>JLcLybIf0JtiS)fkGc1Lm$`GVFPqnR^G)A>+|2u|<uki8?u+Cy32gqp0v8$%nhqO06!35Ppa1T=cDL60Ub}sMPTe{Gt2(84mw7kW%g@)j9b-1y+_i?z+uCt_JU$-SXc3FRCIRU&oQA}*F){=&fCI)w<ATW`0E5Ay0);An)%0dw-{<R=CAYeL-kNL5+P`+I>^<*PZqC`g=Jwg{?zi)w>1!<;E2m=&^Q<_M4%xu|Tx6;vtGW-Ji`Wm=PJ)i5hOlvkPPgjd1U<t5$u$dHWN2teO@Q>NlUM1IK|p3web~TZfD1;(M#F$g1VXC{%MS^rYmuMT09F<q2_>v1YZ8)-R3;vfDv89T&q$@8l@mzXkW3^Utg5DVN@wLiaj60r5{C^E02(kjc#sy@Y>-Sqz`#HSL1RD>B9SZ(Nrz+)1gmFKf5wjG>qLV`8!i3xm(3VsoWJYREv|2hc_8EU-qf;!Bae}XvoQ5^i%N-479j{E5@Co62tg>3T-mP=lg8R~?d;-#qRYGU)e``^QY^OE`k@21#4{nsS|VzaYzC3ftYlT}lxT#Y0rOA*ARLm(Lt=?YAgAHt1NIaPq53Wr89jzNi$s@`yMMl9Aoqi9cPztyh}HhyjBnlLDn<X?9fjd@le?Fi1k@tElf0K7Mv;b!Or-q8j~6$yJ8Qzu;iGWg{ObuX6?y9yM&f_yKdv4pJh2Y1yYYr2F*J4WZT8{cs^*|AHbe_VT0?^IF6k3~O6%#)sWg~%4pW(<R`{46Q-rp+99++b0Nd1_^f~qJ5heESUrB-xSVtb_FbmCM8eM*F-ymZ_Zs@xSUcK3RK^FYKH*mjF>KdrpB+&yu)7bGt!_fRM=XN(uEauo4){E3)R_S9HvZ4(8(VOls2da|Hg*->mTTK}XLiaU2HRCPBx`ioSNaak*N0M!5dK~(G65NFJKzI!2rToFA-=vO3`K@}uMJ@L&5{-g@^jOc>;(Ev5W0nDV<_*BlW)pnn3LoPkp)@)TvD9@f#0<PW;&35rsbP?y#4Q`rXlP&_)48A*gCNcqcGNt~bDmB~mo-Kl-4fuDvOPzkHkY+U--NeO=#ndnd~ir4%~~eZnSbMycoe(xiIY{NFjt52l^i;(d$lYqGKT7v=bl`M<A|;L`HLbEoj4Rz{eTy$Yl}NMWT_mj!w2i;E4=%22w~iOi{VR*!=!;&;(WxOuf1t4cwt8DY72*~_%U${)Yr2uTupF$<{3MIsvqk69hyz?06%x6crSy)9y*k>Rw_i*AZf6AP@5?fqn#{P?*wJ*F9_vXfNzf2WIp+#s2gd$O@JMD2HP9}?O8)M@M$kFsqs|B6}(<E`jj7|Rh&`}!=3`Sg(gI?1OFXI=J(*?4`@k}pbKfE$)^s%+fMJjp}$(uL1PZoNg$>iyN*cgm$vQ<V+5K_E(Es^W>Bm4sm{y^3TljZgF;_o0v`f+ghyGWa$>Aa7V-~=SYfV@!$K_q%<viQ4^m+!PwRwZx~9*aQk*tx)GKLwM|h~fioZqu*wzc_#;O>851eJGUy%lLDam;^n;3_Zv(R6oVQ`DgBX}Jk20!`Hx|Ih^9*b#>*D=98Soy9*u=FCq()cIhXosl{3%AS1Vz5TZOQ&Hhk4#>`wbYSbmklmMAN4$W>Q6_=%w5oJ40rV6`~M7VuS9Eeq-9t4IJGvAhlm+Ds7Zg0TSSYg9HEF&JBp`QCD(ACwCXvDfBK+3_pWFlVGp8c=h8_~7Lk?A9%_K;DN~L0Ciw(KBMTrXwGtU*9IR>9SXvvg4C_@L2=;qlSl+2Jy(Cf>E*!JjXvXhI54qV;zT>4qSS7(XlBlQ4spSfk7sONFk4Lb6HQ@K6ZJ~-t(bB5qlT&v=UhA|iSL~8zY>2v7cS4P&N}A(CR6CWDm+AI7+5Uu3s%W}7zl0Df3pIy2JC%e5uLW85#~)m_N}7K8DCEbG0;WP@EM&^X!cLg$)(W`lwYcC*x%8#JN@f#wpe=TF`=;O$!62YHg!wQX(GrEI1hF!5xC8Z?y-)2nP`8je<J;MjytE4=W{&p~URf^(g*9X0M2SMTs<uuGJ>Rxdd^b;x%UbI{%r=0`d#^OH53~-yqftvt1ASnD*bfXsn)o9zK5`w5Y5*`P7MO-+l_-{VGTv%w=FvR(5m>1K>F%0*P+A^{rLe3NglI@=fp&2-Nmz3yI=G_im@p{AHw>=N-W&Ai#2z9eOM-6*IhG!cE>OWB)R7Cc$CUy$WOEd>D_RDoHp<%5Xj4JHTL!tVR&z;}uwNRtSL&+Ogd+QWCf}E{N_{5#nwO@YYcPIk3Y|qU{GSY1MP~3fd7qOPz=%L@oY*JKyApQ%BP8wpdHit8y%NNVOvvBKQ!J+TiDxlNJxM^?O-<OEwWa#UZGAOFpeQIgub}#oT>`-055+MylUhaZ5G!SYkASaE-zpQojL3K2qdN9dgxyI{%FoaPjpg~xqGnb5>lCpo{<Z0)3c+xm8xnj_AowD{fC^=s_5gd2EV?F_J>Gq7@cvDsoi}N%r6xO+bdsG7IqQ=odjjIndn%YK&81nAz&xv=l#4LiY{693BMcYi_Q>8PQ9K)vgo7AFwfXyj*NYSDnm~?Pts($sMK2w0Vxg(j|ClR0uLB=Jj{HqkIm{m%`rzYfg-}p))?b>_#~<(MR^RdbmqEt%O$S4NMCUJPnko~NJDT|tIU!aU6o4W*Hlw&v5dTGQQpS)Lp9<Axki)%I9qk5NxfVu+*l7Sc51B(b5X!bk*Z&y%AvkLFKq&|0CNH3bucth_UQLvmJQh@vre{`jmk`#_rVk2$SU@(tH@tQri>xcuy6zHyAPjip0A89BAdaprNoIgJArF<58o~3t3$}||m;-3lci3x~_Dc+a(f-*}xuLF2KaU>V?L7C7>NB4@`&}8uB5EgnCtBC5jSEjgmf!e~tLoZZ_y^F#(y_kVL{;^gNS~1p-%V!{w7uW5?lHly1L@{_sBY&zr?KBs0KKtFFmwuq13)OQh^o#m%7X$zFmyH26dxEdm0d>6MjaPo6>UP15e01Z?8m`f_LHCkBAed_g?Nw?{9>e?-;EHwxj(WVt5)`Zr_SoLP8bdAubO#<Zz=EQTU3b0J+}uX)ej)i@_^mg#+GgA6|e}-Qc=-IxHK#EZJt#W$Sy?a?TzT=kU{q=^0iXDb>r9DW&f}>S!=;}jVSS#&0D^0nj&8s8dpHRWgcHh>A5d>y<?{oA)Q<R^DYwtD39H++I)|M?c}?_W1)oXk~S+=Pp(__m$jmrqy)yhP(-L3?~a4fos2`^2oK>{SGgXY^?YXkZbGHrYmsuT+P_@3K_%J+iytK}_@g-3vlHPL;@8<Y<QqZ<nYDB}vVc%YWP#dKQB_Hgp`L6_lr-pHN}cla3(OuhC%ABPSUUEptKub^4#*)&YXf?l?zwAldlsQY<5_ILOLS4!3@9I>m4+It*Nzn_FpFLbJ^-(UGBt+;0R}SBf~RKH{pUfB7my6lD34*HChKmTS;eyc;4wn!2oVUvFv~ts2gExN!-N{Uph?H}?QY+fjZOo{vyV<G7pm@AB9_81c2c%A_!$nSd%CORlCY#gfNLztb04G?j4iArxsyO$8inuHq?#~*xEBtr39<6(VoSb{BUz={<KCl3Fli-r=_R5Uq{m0oPvaah&#yY=Dz#*}Q3cqtoj2gfu*`6P*F`>Kwy01DYs>QgLBv>IW>ivval`Z<7TsAr)4w_PUvohLY`0kKLE<$fAZFcI514&I0^v^;lh$N16f&K&lrzB!H$uZGmnk;D3^O;G8Lj96k(u2$ed{Tq?Kn0Bq3eXx+hLU9R6ney;4eyTERTs88hFnYlW?<tAP;JBuD+_k)FO$qvgZZ@8UY%k%(@(b<K|O0GL-z+z|hA-yUIG@9_Mqr;E8<bKQEf7^k6)(<x0Q^o&b*m5veYHNA_;4O}e&oqFXD3DH&BFoDx5+PG%i;Y<`jhu))~+mvUo<GdpPLfe_(}Z|i9(tU;_Z%eDN&zJVkK%5=YEZwc?`_W;ensecvr3jzF)3)nOl>RH7lnVm5zlued`a<oxBC(Mlkr(7`~V;LuQeho_W0qC})0*WoP&*!T)U0E=HwAg?>se{w>No$`6IBjE=N6)sVktK7EFAX;G`6wH!1!A1<hj27Rri<-kPvE@OBzeLX0OOpQTx$svosOm<OS3=&$V=Xc$F-71Nl+1x`fcq>k(=PDQ-G#XfCek!bbU>|5AKOf@W-*io$XO!k!o=paQ`t<e6K0+#Gbq_kPsV|Al!GtTgq|~icyqxh$OI!$L>LlB>-oH5#?kf9%q024B52S`yoKDlWrCCQ=NqLT*eJisszy8g@Bf1XH=*{vLW6Kozc9&w(&$|UzOZ6tzzEIEFw^e!#-WRtVFz7B+RBu6w~*wX!VGNJ`zUVgBP!2&5j%T)X<*p-G!u4aH=bnLya`m777|7V#P#=?C2{<ip4S(v@zA^FCb8%r#0!vg6#HRX6Y<s&qA0prO7`1V#%^$!PzQt?Lxu7t{pnZ5o8?^WEnf_c4#?^W918x#If>taX2PD1s#K90hINDV;R}8Gm?8u#2&+njN^GMq4n75m@g?apR5mGx~-PUPHK>x$#wc429M(qut?xpV`$l1TsxvCBH5!D5)U~MsBahkxWI)$;f$T%6QAf$MY#;0E?}DeA@Gz8(^Ep7-QbT@M~c1;qo8xrg6+mvYipIAEZ8nNH#M?OyWMh=9R*S5FNWL7tWq>uknXd&jpT|k`ZKqvg~ePvs}gBODPnzy(J<h@(I&{LME`>hcE!eGX0R%pg!WR8?KVQtB=IO+0X6&5RCB6~-D;V(r+4A{T`zw=G_X>6p`k5Bz-o-kJqE-3aTfjK8wv;<WuWq?uWI#ha*>3R#rb^ffOBlJS3vIlp0)yD#46?%X~sGJqpV*VHZX8lN_IGtD8x=P!Z;>il&@(H+U!TIBV#J`*I@A4@KvA!;}c!$Cuok|qD~`WQKv)vVv6r8?-U2@KFg;i6r?wRcdj1z(A^J5*k_Ula|S~ja@7LygUE7KJ9=oJ=pz<Nt_w)n;EAyeS;HcRM$DjrH}ct8Tgh@Ed8JAjW8|nlfxsG*QV4t*E&V%IL^BCRr<rnHQ8@8-NR%06g6_AWZfW?dh!8cYIZX&fWX%yRRqA*a(F|#d4Rn%lTb2gFzmonxk-WOH3QVeWw@=)e3w!)6C`!nJe(_e(Uq8?kh|C6?+#pW?Jz^DEflyF$GONL)xmR40AU+E`nTG)_mX+Z%U6H!5V8q{J2L)m$0s=@*cABKrSw(!9mhp5y12(^u5@}VT{@Km=Pr_28)EyYf3`5~7JR+F8C}c`$PFoJG>a}!NE@V!eczEY9W?ZPw_oIS~3lQ)u5)ruOB5|Q*Je3S24#&lDOjo@%95Px87^UzX@dG^wMhOzf%&0?lsuhH5>0(2^xA9fW0aM3Z4u3jzmh(MWCV3dmVh_X$)>}5aS+Xjqa4SWNI(GYGvfFLV!*0T{EdIDF;iAE^5<35eA`#S}-!N-SH-nWA@&#*GcAv8=@N}!rT`_LK-PN8WMld<te=xxdgIc^J%XOi*;#zhKFmOck#0eqYEGh7<CULNWu%W{&oa55jp2y<$^w#W$2d$-3$$ve{Uc6dn$j)zWKZ<cejVc3gVXnzBr@>j4xM*^LmCeA==YSJHzC4_d<L8ej0rlv?aD)h`SLMS3?L~P!u-Z__G?8dx0D?Uz2bTjH^ElyLJp1nBB^y5splY*q5s6WhFTNgvg$K#-IuPlPystCa-X#?pz{^`|9`xc}IZp=x1WO>-kCICZioF-Xhr|ivZdP|7B0%|<l6aSXVm)vVKiTy@=wBR6MVw4Ip{?BIM^tp~l$+ShAwX;7cFRxhAh+HDq;;`1HL=L)Z7w&YtU#G@Ho46f&VYF6j(V=k`cJ^ycL>ye9_=U2^;_*Zu(=|pFWUexhm&F37}}eePu;zMNW9cUD7kpiK%g@&`?rhp$echK#nI^vyO}hDyFf#qT>S@Ez13ix0i&JV2B_LgWgi+Dc!=BxOT1>J=V+@Lk3IiC>rXm-lpWQ4@?(w;!pZO)Alw%526gH$(Glh7V1<d)Al>BbO9wD;fMIJ`i;~DWnSjYG9o&LO-Uq!lTIc8;^RbI$jcf@CLc5|gT;{Eb57a=ZU=oHNuI^WR9<&6Hc_6=Zj<=*t0%|pFh?tk0!@9QrTKcYqZa|FXP3GPszN^>6^QS-61i1=OO19LKOhHx%y0Ps2eyonCRR>ca=g*h7_fw&4hjw3PAmzjWvLNpT5??dR9M1#yOsBW*l4JJr5CRqAXoYU9a%+mK;2Go@;hbom0is5f#3h7ryGRl%(Bgzb^s=L6DiLc)n+j1(6?87=g>WLQjc%x3%P}@s=+#mg@a-|7MqX#N>+x^FzjN4_?6xu{g?=HbVaTKqScB0(l<|0wSA_iGK9n5QutNn?rE6zu02|_x<7k(SBp!5SY@&8N;Uy>l!;lPEK|0{BOcmowTAE(gl*9cCCbN&jWYsJAR49Ya7+#euimIrm9E%UI7izWVXTM1SCC=HUjt-4CJ77){dzM5UWv4ml;`E*H&S8*zqC#(|#;|o<C@O>LjP!J3oz0Qgj*I|oXg8*|;@8?7Lz!G09&;cx`lLt#*RWq|*ZpPv<7y2>9hxpBY)Nx4l_AMA0w9IV`#(m6Y*a)jy7f^Qf>nEYY)c65ADybN2qKu3>e_#s{*+y!M#f*V!a3sMuTzZG=q0)mwTenzf;D)<)9cE<rF*uq2D<n9jG@yphH>?>L=amx0!7XQ;ffltnF-0na~Y4Egra*ppv0s(xv?9^7jO-lnurt~OIOj<))orNRjh-;Vz@l``f;5D)mvaod<sFxQeatV%gj1gB^L}IpyolW&h{j-!VcB>)0u!Sva7MB3GdH&#AsGPuR<t{7c#fnd=?+45~4I*tY*ziB55C&3Rj>^HH#NcDZ^V~H5$#?V!kAL*Oj70d9>F~5_;8%%tl>5n%95fG-wCVG2)7)QgF+P|N9V%<T0@EOx4z6-Fk7MIQzd?n=cXuJ&S;gq%D4@pu-A&Eqa|=RJwUa0V)$)l;qN&Ud=a}|BlS_<o#^kYmXayfXQSo0&D6o!&o4tQ)3pK1iU(_h0Rg37`aPyS)>hpX{LM%7a1iqQKcQNf(KW<FXbsP`Lok-@gba0Z9iR&I;GH=P9k5WOqkW4N5%X}r57)#q%pu6wNm}buzK5APaR+I_v6G6Ub@SS1{%WjB~j$ovs^Z#u@d(SAgg?JES~RS*1YTZiJ9f;p9&clCRWc2oQ+sOqiY+UqLO=8$brCLr>90d9&|P13nVD}HOkCNk^{`{))G~0axixuxxVqHL4eteUUZLennNJ$ePr<bm8XM&!84x`3J#iY>K1Ap?(?0m1=QL<iC9I4Y;pRbzWW!G0aYfCRD{Y6X2zvX#yoRTUO!<LTV6zDSyA>$9``kTyr${<N=5_`znKG4{_U6(S=g*#-rs!v8+TF!2hwv{D9rrJ;|A!FIx9p3rLt2Z^t_QFRB3}NOyd$``Kn=tmuA2X=3s|`i#Onlv+4gM70m^^j#ac+1Mh$pWTM58&ML9v1~~!$>v9A}zLCnqq0dWQs?Ll^c1Qv#s7s;tBp{8{&~9!ERL&8TJ|d&Zy9JC+d3U?kvzcPIa-3DmVK*b`7>Lvu(&cvCjf|!krBuV3q(pw~wO_iia`t1ZqCQ7|_1-Dc;u?55nPR~z*q7yhK?Dd;9v}v6!$lYC4?^MvNM4HYr(02XQVvMX0-8=1eCA&zA<Wl>AYRUq=gQdGWjJ(X+Gq(W+DeZQLMF&zsf$G*X{&SQIozb-=99`(h#l!=PHPNh{wO*~AgIW7V9+Q0-@blZ7&@RKFRCyCA{LTgamADYJ9Hh;1%q-letEsax??bEStG}#>pqNww~8rz@`b^oa;p>zI0PeW9QiHb_$DXv=I{b^oPA(WDkXU5>rtl;D-HtPeKUoV9I)NSTe`(cLtvWROn>T)T0rnb0Rpi=J2Ex!X#85o*pgstoaP3(RupuP_2&AqgGD(iWWH(bJ%7M=UMBo@ar}RSGhXyf{(wxWA~2d};_W0?e-QK!wY^Q5PYcM<1I{=|=7=ALFlsJu8;Hc^1|jg^R&|L5D^8Id%kZCrBo_K7K>W=%kX@jpm|zEslCu!wMAe+lzN6pcS^|o}DJkeZ{DM0BQeR*ND1FJ08Sz0(j`YYjzRR57jGD3hp#Vs<(n4H<Y9*8w`W?StSq|6{tvq!H2dsQ~uPk;aXuH{jG?iz<!!2VG`&v-5{K4ZMGqE2)LxIgG#@vP=aXN$>b%zf=Vry_+z85VFMe}dsDcJor%7;E~c|~`H&c^@wGPvUf0yQE0(R}6M<F#p87~pQd__wA(jxmntWX%PBY*d1Iz>dWP69FqwSubJNHO)1{KI^X_A9{bJ6-4R+r?@rjV?)mJpaIhH52j>=WiHkA+zGPAmk&CQ`d$YwmB@rT+B|3sr|>nA^Ce1lo_Rc~36>o&VTocUzC!G|gLKl%9Fl(;;I)CKgzZY4!v;-~XqsSi`@bUh<CiupaQb8;xw5}DI$+*^8cA?CJ=f2Y8AEY25_}2On%wyhbR9zXxXS;KORx7rC;+HGO*!(R^W}BaTf|-~ZDPJWiTcooM3@ZB*jgWS8Ui94vv<MS_ZPO6e#flaB`d2~z=S3Tend2`B{3OAi}Hft2x|R$qFBtjYh4eaNOXR{A*eA(pPcnmtS_jF)Muh(1Ht}Uc!eRZ)tA2Wvg456d$FDgzC+zlvO#2MsTso&kul{D#_D7+R|wiXQU)Md3=WE@RNTqQ+=+fvErf0yP^*>sz?n1}Z3=^}nrm%NirU`r-4{b}|9*hM&<VM}tg;UpV`>=ktSYHdUaHVT9xw(|`{Nv25E5w^gmGp5fk=XNAQ1u;>t>RNEe1}>FuKkt1rP+~HG*zVg!GWa)xL+p7^|a#EY<&@{+sB3>8I-K3Q6k0R=(R?XSs>Xl%?qxA>qVZ$k1Z48E?8m_6umKCZ*@y^seq{0Pg){2D;U2PQ(Ez6zJ63IHms)QGzDVUk{|-=cynLQcAjQL%+Sjn`KQsWE2|u#rMQ|1#p$r4a{K`kWwL%08rta1D}AZ6{-1q575gZ{kEh_n!M%aBIg#~bINM+$CGBV`(0EbNVm!1W27;7TsAXE8;Etn3hu*AHD{IJW`9jq)H>0CH3*k&`U{hXa?OlaDa8}9WsihT=%f>yp|{3!opGt<1OE52?UEaHd3pk!a67hofr*5*8S3zx!=PgOG(i&b%AT_)9|DEhcMAma$k5{AMK_n?D9Ivi6%B+>*0DlUN2-~pym0a%|MaPTHt-10m$yO3@8&Wjt#qrq#HZyQ9+p<ztqqkC_?JV{QPGaQ(>n78%^TdhL-}#WFZ*ylF#UKFSMpYcvOb{SZh-B76<-$_;ksDziSq`ZHE+7@ap!{x+38RZ9NNI1`B~K)hw|58vrqbTL+lQ<OFq)B%@*$(TNf^=r`M5OI2+6}4a}k4k6LL+olFCV66RW(Lr@asmTYgrWD13k9<ZLT2jC__7s#peQUB_o`@8bsG5nC+N>W0`O$ynr3B{TzPJzv$3$uR$nY%|NbRTzxTRvo^T-!S8ZR!u3x{}32Qh?pEoP0=x@77%&jN9(LmciJtV{O(a(~YD#KU0lQ?;gcLJBlAldC59PT6%tJg<-0`;UOHB2}9C=$pQ1`TnHew!JFgs(`!YWUnzqT7ht@rQj+y6;0|~P<dakzIF*{+i2<hVPV)X1hXQ__w#xn77$IGEovJO7G0kFj!=o^xn6TWj<gL%+Sbu@M?6F~=r6a=h7w1vt+(5LE_k4wJic291oOl-eQUAuViZE8&h?hcj6uK0$t=t^QjJX~;Mp@u?3-vBwr)i_NLN)5w1H<fbN|jGN{_@xVP`S;;N~cHjPW0onU!_+y*?|))+P6}s3;Zx2d-35|?28IVa&y62nvb0%MtkI=#gqCN15!;SuZ%wDwK{TWNM4H5Q<vT`JB8(OaBxfNGKg>tRkNU?t`sEdW^i$l6^RG<dZzy1y;qi39E(TYMk<0Etkxb5di?nZUaS3$0i?v(43xiV>>8Zv9<kjBJL$GT(t7usaDOIUV>7(G75+N;pItVXZEi68RK{$&@Oj!c&Wd%flVTtn3n5Z6OC&??2_ho2Rp`{nFeP~bYj&wa;v~}yx-1G`$yE1Sj19d1xG>s&R;pKoQ-oV170xGsTr6RFeDiv8JJUiISgJsz>*A=`&7uQFut7etrzo-m=m;6uC;6&B%V_*Bgih_RJ0i{O^=w^Dq(biohjC_lUQ^+rmr3Zpmvah#Ethia9WJ*y*M~(|aGB3U)%*Z^ve<?y+H@Kp^#K?Y`ie>UxG0q5q)#y}O@0Mt$pK7Wgn1ZBK*Z`WLsBsFLxj7d%?@RG#3Q)g(^S7y!z2<SyNDwjNm(&nl(b!u#7*9ysi-1Ky&+>RllNy)H6$i-tlh;dIWL=$3#<*wG?Ya)=-o`}yZw9L{#zqSd9AqP;<JFaj@YZbHEK<mdVLKBM@W0T&@cukD8?wY(A>BR{Hjqb`H~S~ftEPTSIB%<<if3@I8o^*Lj*IYP1#BN$w_$%wj1k7n-8j+nN~RZ6v+W{Fa{BtiRsKm$*@0{3cO9;LM@*#BZSJ^3=2R-@J1#ugm|JdC@p0^)H!3=<>mJ?rFszbOU7f3Ra8sdXQ|<io?h63E&kNZe5>)ui*mff$8?@NFot2;gJW$`Fc`{<tmcF@AhsADB;}oH8y1)DJ9W(uWWYsm`^8AvdxvMJcUu1||H?(iC6ZYXF^<lmR$%Na?oB%)&7%txTHSjO6~mv*a|PEB7zU9BG`hdPHNO58X-cKkyoA?Q91*m`iX_=%UeBAmG_uTAP~|E&%fr-OCi@VPOV$u`haT2aMot}*)$;vf_cK^;c{g8+`;4oul_rmBhWP?T-?hhUp!T)Q0zTfgt+f%NkUoCkxB$+F`CbUkNKMA4>L1<J|A<Rr9V`8)B6Nn=k1IQds~t3j*CSPlemi}_)}EaF$O`w^#3ejS{dz$K^ZEOmI3LhV$sAsevDZiO7Hy)C*pkV*X6qT%3hT>%1z?{j9R!FPZ3hX#xv88Ci4I?Q_^(M586cY+|G)&OB8aOwH=r-;;<bTxNTQd4Mvf2FH%mg>)Ty$?87%!+C;%omXO5Jd9^$b*hV%&&495LyUE#(OG#0e=J9b)LIj)U6eX-w!!709?CLl`Os6}~V3ELjMivkp=#V{f21rxerCdY0_zGc8|Iv#0>Oxa`zs}GTnl(28aHJjj}%HfL&=SrMx1eUnV3wYibn8w5#A_=G6=$v<CCz1(OX*m!deU!Ygq^gTT0s$P&YzO*ji<Un#y^po)gY!*+oka9&l{h0)lg}yT2_+x0;Zz25-Kd9JBgQ(PmPJ#LJbjPE2>!IT`DE#9Y+bn1kJopZH3gG8y$|!tz4|o_=SrKXL-nZRS8jJNG1B@(MeN#0>W)LOy<sz~%6MJ8aJi*oj24;d`T(`E3-oJ-6C^_9Xuw%LqDvViK%GN4ldi_i&1%V8eY_Pqg8^-M1vj&{a(W;W_si1aS|woe>mjsMmb-V<nmG=A!~uJ&V#~^(k86C~LbQ1I7YVZYorw0pfR&2vxy{wvGmI+^G{ljXN297}ZAp?9)-A`cEE+F*EH&1XP-k4$xQJA19RFF$PQ(t|;!ksXqGi`vxyL|UamYw0O!+TjbVs)YUdmh_0}S1LPuZg5tt2hlSj1b4?nHBVSDkM;@lw}~3#TlwPB&{<NABqolL4{SH4SEli@AdA_8?&dc@?!^e|G-{z>t-wmMZmwZ2(Q?tHoF@^kD4wqgg!NcwIW`2}K;phK!u{qayvovIuB9iyga5xxlcxI0ruv9hh`Av<?fe1TPdZ#Y)83v?EchVPe*vk)(;MAaqeRNdLhgVn+^{G${zIYbq4bzt>lIdS)=olwoj>a_I$eXhJR;uu1+?E5iR$KcylHXQy*YXx27bWQQwFXzrJvxIBt~Y|bnIlPk1PauNNHQ@~ucAXS&SF47}|G3PeNbJC&uXoT2L26CLDCIO(mk~F(&<xjgjbSg*9=<$dbl`ZiS|D(<bj!U0<<aD6ZS5+VtOIr`$N|xtLEuk7HVP!^iZs^=S-&~Nq>ap}(L>y6ndX?6D(sg;mB}R{m^tTXzQCu>EBGnyZCeu#uFJZq?eoTu015Q!3E-Z9q4sht*((sr;(&=|}$Ih>pH-a|lUUn*j;R6{TKDDkCO%g3?YP978rO345jKXwD!a(IlUdeIlQW)g?KPC~~yglv0EOR;g2#b*J&H6Mvp9YE)R*Rf}Wo0qnO^^r+&T_|744VOa(_azMC{r>BONy#y1{S{5OY`y^Y#7CNT|s=8n@;7fd~tVgkq#&?`2zK|CN|e=fY&KS2O|j=OlHU1%CfbP2kc&)6}ua|%Mx_~baiDstjfq4q{2%i#&aQtbpa=9p|yo1?w=9OBSI{|at#Q@mD@o7VvqeG6k+_F7B)jp<@n3Wo}6e|nIL3+I^jC3Z@oru(2KGF>A;v)H&<{UgqW&_Ok3*m7DXYQD6x;ID$$(YamB?~aMnVpCVq8sDje28KZO~Y&~mfoJ_!ItkN5vtJA9rDOm*od3@mJCr#!qzUCbsew<DL-2)GsvO3~%A(lzr1k!WDrAV%=3oHju|u10J13oB-3eiP&gPJr~5?0ko3IzfwA&h*d-Rq^CKVpw-L+}fUfZ%SVLdxQkE-bFjC`=6!nI7K1-5g^;DmI_Xb&LTTwN_M|G9&W?_rEUOg@dTy50(E$3_fbZ48&i)cKKPdwb<XpGy<T$JV5SSX#B5LLvrjH<7+DyHGnj-&DbDz3+z)}20`@9HRa1Bd(YJj|quMEqvDj<Tb%0N6ka^nWBDyQfMQsKxEC)NAJBhL-6Y?e{VH=gJGyzxFdlx|18Ee=ock6HF;hTN825`N#WvX@|4cWm^XYzrR5AC&&g#E9|8QmLyS*=KI8zkZ3d?>wDQHB0b5#F#M?7ryZo>qbbNCp*AG(W=?^k<Z(izyOoPDTK~nR-qex;%6^adS3uc#gA78(m5y$puL<dv{3wWa$}m1Zt4CK#n4r`RB=#ag!DAgO$~4cRe>2c60j8Kh{0sedtAD^SVfFKPnO5?vL!31}>Z~+ki!=0lMpyGYBxyG!czJ9l7Z%O~3^1F7~wGYH(d?%1HYBE-D&Pb)}q6gjrFTIKc^^+<9=}z!yps_R@al;*rw#tv6I^Q&hR5=_N}g!poRQ+lG3sNgY0yE^&fLK(*JTR_?3oB7wJB@Zxsf%2{7txs&+^=^+-|JN=m!qssnaZf|$TdNjrI?IS&o8>MQ|ewnB&a+3u@@}5PvLn5nvwzq_yBV66Gg&0<4MSnq_)Qe<_1qIU8jLb`So*#;H6I1$PFV64%s$!3HAbT=g7xf1{REio`(j)Q|KSOx&O_#`7v~UhJn>g+Q-)E0HaAm&Z3hzgP*dubAZ!v#ilE_iX4<2RE&?$gbq}DqC)0r*-%C|6N51_pO76Wu1;I4~=q=1gk&HoJ~u{f9~0I}h6+7eCee_IiF8Z)|?c1+%v5G(J1%(}+XfWUX<bgcq_Q_ntJuBtcnQLnhVNU6m>;Q74R=Ge|xt`_)%pel0u3VgNmBn_lNftn;S>Y6sF$tfg6e@X$xe=6E!wL<lYa8EE{x%E8f0<)T@RaQu=C*B|C=6DRg>2Av4;mZXI$8rWxDciBn8cDD@&kT`<jG^1?HF>F`OH(a9J*fxRQC^VnVYXzdM@K(4G8m4+^ZG0P5;UiLfXzIqh$DaX5A>w*yq73QbK&Lqb)5!@ihehoXKPpf;9?i#?Q}E00}??EZ5tnQkNU;5y06+uKxsl{MoFA|bh1f~zj3(qJ1%{KtQ^ogi98g5%9eM9j0-J%b_Nj1SQ9)J<oAijF&DYkCRH!?g5lQ+x)V<ViETw~E%eJ0!X)E@=CT55-R!yAYq3mAkt-?N%<DPe{}yHgIhj5#=uh>Y+chz2<D>)IJ7cg_fMfWjZevSU9d8?OJJ3+D;z!D;HYE;}t3M*oUv&Gzkk|)xA27X}BVb!x&+exFiOb+X2q*7Vm#P|F!Pks;StJKhC(sC<J#8sYZtRkd)9WEj>F8en73Js;RU*Lg2M5OgP{9LMWlMDjHqV+0?j1$~{1yh9YyIYXTtgF)?o5x0uq<JT!4~#tIO`;{YI(4ai2x-HN^r73A$IM*a2&m&_Yo!R8#Amz^-!mWBSW1IA;7haw!!KdN>M;Jc|COLUs>c-0D2TWi5(-Z1raMw7YJ-Aa1lAn^AC<5C-pWIq&ZtIy*A|&OY?|7%#P}xOeZKv_D5W(^-_I6f<)Cq9hl)J+5|@Q=6L`bfwMfkd@n3)DJZ)=n^EdV_GP0pP(<%#;L>6tT={`}&m&fZ+)oXU7uVoi75_`pIJO+=MAS(qnkF!1jsO2JuVHL%>ki0Ze$>$b`iI~cKoDz+IsiZs0KnZi^pwAP289!%sO(C%5h@r!#thsaJfLKR=#s9QwQBBeKD)WfBvVQ$rQEJU%JJU-0Ehrk0bc=P0eAuX+P-u5FXuxj!u==-4QGPFA`>so2whg}?{y!tGdoxQ_kJ27(Y~selAy`>`d;<_UYOaho{v>QA`pi~D;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow<%mfQI82tbD_F=N!6!&sSZgmI$gcap6ovWlM6!{pm|>`?BR`gWt5@H><0@Hg#(vsBXSwFipfJrc$)sHht=z>Ner)ce-{mIwSVz8bS~$kvBf?fBl~4^Yf>?mG3WT`9X(?VPeIl+>bRYJAcmyyWK79ub}>y;%F*jcG*y9F2ykTT)Ku3{x)~_cCAo%1M~@vo@Pain4mD1iOWJ$nM_==ECX@DGOR)~A(4z|rE>k{4Z_ve&dsfUw|;iqpx@`S@nBr17Qi5b6@XPRh_+3_sz@Om7a<a)1{!HF;?g&B-&s2~chlQG|Md5|?`6I!L;rqXy?^ZsRW<qu__ziIZ4ByB4|^!2!&oR07&gt1A>7t~*L{hq?D32!th?-VN^@PQmrM5b-hB7ue)j(;xoW9s5hbu}L!o<BD3FryxpsZd>Yw=>oq>R{bM=QX8IJrqb>D5x?O3?Ph<_hpg{z74Q|H*9bFHCKl;8oUGVJ44AlB97G34jRuGR6|$FBRINT;I$3Ijn^Fj0a<lz<afh3V<sooli?{c!2PC5sofi5;OORee==dEslmU+4j<(78NwvBV7f=ew`Y@4fL6LFZ&J2#k`HTuSP)dj4v<a=%z{9{(xB*X!)i-yck!pe86XjYPz>Ury*4w&ptcJXhZ(=|V>%psEQnsGLHKdJYDw$gs$lR@xu3!gY6c-evU=DU&l%fk9*%P9|1-h4L15ZP(AeUAwQ``+j|900Sx$vrCMs`;_MvK3{#_;HvVv+W=WOy{8R8Tp|icu2}wMx;8&&>eLmXvTLVn$H${EiA{{)ZSS2F+W2_H#uAe;#0y6Qfo0nDH7}Du7o=cu-K2tZ$-ILQR!$XksoSQ!W8$S1X1i}oTax>+zo$^d!iT8T!O$>IUxie}CZmwhbqcpfpb+Te!+ZkfqQP8VyVsvvHZG(%&NuZr)KONa|0s+mHgwNHe+|MErZyBC28sw74g3h#d#)+;{)}tgYCpvj*rKALaQZ0_x=!}LT%{aV1e*D&j0Pe~kl@cQ-IFdbG}V|`yQd-+kzJyNgGu)`*p*=zO~#3vZ}^=0UTV+4p}4RK*hL~jXxejz3qzvP$0K|cu9UK<a4Hy0!~_jR`E}JTy_2CUh>HL9^$vyMtE4iR1O<kn!VSK3rY=fHWwBZ?t>&Pnl@<qsC9&2DiI%OjM5sz)WUaQ==!$=_cEV+sJ)shju9^SIu=hos?#pI^qNt;E<tENuI#+!NyL+K~J(6J|^dXT(7fNlU0)+P!nfuNQ&54{q)`~QVo*F7xCds71VKp4sp(hU7nKU?%9J+dV;8ZOEKn)Khsu`08OY_0fXr4x`mO>`#P?`V$TFc@XX-FEW;}mi@g&s^H2UAERO-hnaNcC|jO-!H8Po6xQ$)mLcP7kI|ll+@VObs6ZE~<>fLO>!Sa<Wbu?SaWMX?z?`4<-lG=~QJ*OdF>M2Z{51U<$y(q-BUgql}mj{z(T67Luss251(VM%GXfeJ*r76le_}6xnE$3A4j7vZxC#pa6mi7%Z41U}X|(08Ex)sLWFN$n+6;SRWtp!|F8HY%ns+g{Bli6nfBbP;xMFL80V8f`Q2{Ffz+Ug9HOC&n2yg1{E?>Sq<Z&qoZS_BNKTviRA%_C@N0_NHpqnJ~|*E9UveTNCon%O<@a>ktKhFxA)s&^WJvq@7soeFd7w1oC(Z?PpN}(IMs&&dqO-UQer#|$M|*_u3<C=yJYTlyS~5KASsy5J*Smc`?S((R!g7(V?CY<4j=sP2VlSpkEda4ZqL^TFBr|H^N~D%LAWR=%)*7LZZG|qVVM61wPLtX%II(r7z&Dn=6Yrfi07;{(T>M4gaZHs0OO(nC>V>!;xegFRaz?_OdW4Ma_T}Vc0P?eCuNZ36+>4p(ScYvU<{iTGMUCG4_|(Zp>_=>>++Xbfp6&SQACe;Df@~Y@f!9t6S5maD4lfN%?&p7C=WE*cwk=wTaiNT144x2N6BRU!U9FVfJ&OcumUD$Lrhyk3?n3$tZ8_%o+=oeAViQI{EAY|kWPR#W!W@8@u(#@iHR$$cfu$OUJJi*Sfo<n-q2tQY9RDd!lN=nsf1;L8HjPkA1Ek4WYAbnoxQ`<s{+h`WDr~pQkEO>!d5h824#q(fhf$0Z-xX;j1j@KIAEy!L5k<-ndIgNpU1~^LXD6CK!dmYE*C`0k~Cb~rubB8$@SXeWi)%~?tvAH08CKRctFtT$tWt;(+Y-cQV(mexzICj&5GZwIEZ1Q!J)b2&<Vvn>2#eDQd|!z>Ytvcnl6wP0@j2Bj!6zt>H&c6cH%Q*;JD*?G7y^tw=9Yg`FS^V*<(yjmyjI|8Ajmasjtfx2=K3*=YZ|h=^az{qY{>AU3(b~U_E<(D*H(RAvkMdL>N7xY(SBU_kgQabR!gJb{^pvb@Ak$HS-cwvS$ZrDmI$>XRF8X=ml7zk`XbCmdM{~uM_4Z7k@?p9%0bv*6zh7El%$>+9*q0otP6>8)$Tm1_6Mx5Iv{8n%(HqvM%!ydfg&pM|EU#3*${CnxG=Zry$o&wRNs8tZN^D$=xEa&$MyIBnCYwr3l6F(v5QM7zUNCded-_qtz?2L^SOtH3T$T5;9*KoX*r+*wRUYMd~Mc+<VqF8muc6Kfo4JM7)xg(No!qK$D0deQ?NV=^DK(m6vj|HNBTLN(DZS8IyKj!7YpsJO;=blmfH8zqlnuJOxjO^q#09h0jTMh9(TUP6_6veP`_3_J(31_lRh<-j+#{L_`TPa1kZuadaTb6zUYznd(40QIlPfwSm<4SJmu%$+9kq2!yPn8+t5|F01Rc^%517RI%2^Bmka=zEmdaEdXs@5s@`D+~VE)E>mhw&hQu_<<Io~Q;sBwL&FN!p~_cGj2(}s9urcM5)P@M2^Sr4pV{CVq(?cqyYR%x0~Vm9YDGtnTx{b*Y+4EBzgF#>_tUskiI#C(Fv#s|H|g1m#f|(pTIovpC+=K^gDRCWffbbxl1tHcPF%5p!o|qUvpl!-*KLX&<4Wo3?ZttS={+^@pW9KkFt^43wxIGB&O<^|n!)5t*fKvIUZiK6i3W$N8Z7C2eud#}n_MYoy_xEnPPI(L**PD8SXSf~JO3wpqeYWB6Vfn<a0%?P*Rw`m&))C`B<9(1WUhe9+)&i@RY7j5<@H&i<=i6WpQa<15kgHpe&oaVdr0jD8;Ce$0f3#)=aXe)UO3ErFTzH>G!%dbbzR*ySJt;yXv=8G@D|sJtE>IKeAM6eS4AH3Ac^gj^||mu%)aEjFpLaAE2B*vxD#lEtm(P)akD!}tz`xtMc!ZZFGs_v>~#d+1nym#xg>DisY5bvmW2#eWv#UeW@vSqH8TC5Ij6r1Wx<5feK#l&vyk0X*%ySjRm(Iy%jrFoEk}zmFPzn<alBVyI~ylH-=jDRGhbzbZ%o$pzQ#cJVyD|5@O1qgp(j0sbT)^mgSqP3w!$Yd_Q#=ZSQ40mEt|>Ss-Aozg6<ewEPm?W4|sb^x{U{ig>Kj22|9Y{>Ivb+7a+S~VQy{5y37Q3%`5ZuhRgHHMLh?I9JaTImh>!`!>YSCO^EX_U&%{vFG!M=S0JDA2fmCMzc~e77-f>+)dSwNcs?vAbYJF#nQ`Gdt)M{#;*15`^3HD&#QW2`ydlTt3eHZfD%<je!LU}F5n-l5Tkk;pY;0~h5B5m3z10{gTv{tLK$<z#7&U}M1sBxgSul`XGIu8m#xm!PO{eFe1RD5IE;+ah!?jCC{3#!{C?1h@A(Fk)<fn>=0DS*R65OF#HLtLnO9z#)rN85Q;nz6o#n#oI(xS-Nl0(9{&Xmyp?dTBUs&V8|m`~LvEE??kmVB}v$ig&rls^{6P%OMG7Z!PvYdWxq?TBsi6WpgnAbi`;_{EQWnR~L}TvbBz$<+8@P{N1<gY^FANN}LDX@mpzI<xmmj8OU<Nd+fH;TC2}4m4rFNx{1HvDyu>IsMZaS0eV=3iqoXGV0{RJE(IPZiR0#DNs`k_tFf?A=cP!*5q?1N7|izuWRS91jsL%O@{Vm?(XS#3=1X+Jq;IvV3m@xTA|T|DR32`OD(shStc1!pvD+7^hWJ6$B#a9I0DLZVD6MgMTE%`IO{sP4BkG1d+S8z_KcC+?{HNMTZQIhp+s03&R93!5d&QMmI`RUF_ojYZYo&(0{2rVY2Ww<hZy_O>otH|!~Es*%y(U;>^NZDY7)}f;_}i25}Bzbd9i}4GoncD7}w^vmy3_79jLY9C^+|8O~4$=ay(!LwHKq>%<@z@-V}<L^{Ce{fZ=qYA4YK`B!~T7um5R*&?^d#^3J@q;3v1Ze~X5%17{2{H)~<tA=a01>CS7Z?SgmUrHL4+rx47u9+AZf;F=I(rC8LROx?*QUl8=>Ij8S<%zvn(#J5`w9EZwmeVnmjmt-KtKdenZkDcZq(~S-WeMAzo<~heR4p1%;&`&(d<u{aFPp$LolU7hJPAUWI@JPUtQ+%FOUd5T>b}Yx#ARCk0@Af^}kW8cMwQRSl(;_zo`SAU(DVs_e1#<iHP#&`y_@w+1!;3jW25R#{78a|c#|Py*=;RjXPch-txV{&;JK-8Jyb9^rRA_?+iVUMOa&bR24E|JS-}b*GPG#mPPzknHoa=Fg<+Cf*fyQn(XkMEXAPUJy70c4>ZNtX7F2{<PmfGuBgP8{f6`$#JBms+;m5(CP!k!Xq=N2t*`ZvKkfEl1@(ASRc8o4X3nt?_O9rxFEvd^!>!}9CkzC7lAbQ8Ccv<CWe2X;{g>4tL+_nULNG&*Wk<rF3Pq4d!{Kniemp{l>}r9@d5%V~g@OVNv@?j^3oUtSySM!Fjqb0i}oRaQzhUb%Twf}-gFptA53G9f*OUyLh$y_`rH$j?`gK}pUftj$B*6{69Y4oOxmrfC#Bt3M=vvGq9x{RHEay0S=Q@+o-?=S?PTfrJ?^+6)r8Zrb-9suX_AF~_lLzLYiuEe9PZEh$V`?p90KfQt`SX7E1A?oJk&k|~9zMv5u!))wg|_}(pxP4CEVpHn0=_8UGiCFe|STOLj^2RsISb^!J!wPNM*wg%WubS$@}#cnn1<F;x0-;VynNe(<$hFI3I!5=?snope;Q{D~!EoW3yY~Y_AQ${WrM&amhYtS|2W)yThD@R|}R3*fr;#pP+3CE@)unbhTNymI)<WFOmFPB(Ce?hm2lVVaJ@8$%^X)#edb2J8KdFz3DaAJ+*EViga(7X_f%U2X<pg~}d#*R79zu-s}n`sbHGr~HlsoViO9?-#g0C?AR0gzlK<!RopKm^wvW+EL_O^|io{7C|AnlLAPOFpZi*W7~YiTubo17Q(zXsidEMq35yW}Qbe3RXRZ)FLQ2X02c>?or4;`C`W$;1h^~{yk;Hq}#G#>wzHRuOO}0)SvnKF(?pUcVcfQjT{F|pn%H9ssL~NbwGn^`9y`ql1mo~Iqy<9x+mfON-p#P3PkmeTbmyL4#OocF9kBC#BJE13*lSeznMt7-DYM?!_GT1?*$osmZN=;{BT(BbmT{MG-iN<NlTsi7cn`+_m*Ufl(=<g6<`803$;j&b2a;u(Q*5Q{#3i9TV`RLNv@@l>Q{;YM4)zku4OeXoS+b5j&v474{X%_85QR>E*DbgBBh7q3x(X+`Gp3nHfd9-I4o~i>u{MLe9IM|r3YtBvM`AMv`HtN%#$BP-I1;Ly6~|}=mtVwxR5lHi&E)s6>1?^AlFf(`kiaKSXs0RWxpa-Q~5>RMNJB#09%G#D@%7#k)B?Co24|4GdYyaeo=|jtrQ<a-tJ7;LZJO!e{7krEJcfn9(iWTb#fW#Fiw&)ZcBRPpZl4Z4+r8u--19!U6c<M2sE{E7h!<y<K1EWLsq5ACV-JJ(bS_%U64_0IFj$5{sZ98g;MTg{FJu#{O?Hm?si(Q8}pnk^w5%2M8}~JwV!Dg^yOI;H2j-MCNq_@7l<}^8~2+y$Je1ue@IiN`bz#;1z5i35q5(`cA}Phc|+A@pa<;G%=a!f5c(zdkztHy&6Kp3`fhXyG*J7%w)U!}--=iriYq>W>1OyC)6G|yZh}eHz2e(s9Won<NB}h9CyM=PPx<q>mb4{C#88vg`p;7%$?nTvbC>sx!%-4G+;Aw{05Nph^%j#A$WozY{tJcW+0;V6Ix`443l)bYW$0A4C;r_4wi8p)zu}=fn#-xAu0bkBMdFC}-We`P{N<%d6O|T9)2D=R3N(VoF5UCh;7^>jOz=DO>kuJ^G&=cXsBoWgZ>N|iS&o!eX^c+&b(vc?AdAP-fuukkg5TNB)Q*ro;B9}uVCafBj#~BaRHlcUG%!3G>;OagGSCpT`Az)Ov=P)ZaN8<3ZXVYsq{R%_3Nvmu;%_icTm%Ujb_AA7q%s*f7{hDZx=&8gu|L%pAd}sLWZzLY>~|A>9Y0LsDZLoGJVA+}`z^q7`O9+JSc`JWYgW=>FJsv-hlXQ>om$0kvuD{w)g%oKje3z`hy}@7N*D?ZLEK)gBZg&Xx|a@Ov$|>E1hQWE#)M%4NCA;){G&f`6Z0{=I$m!S-gpj8>)Ws>Ls^6i3r%7JFFHL4D#B7}B<^W4q{DJklGL!Rp?Fjfi<pOY&clCWh0#mRs5Wd^f|E)96mB+YJ#lt{76ZQ74nXK*S?sdd7dMcJai^_=vxI5f^jlRbuH`1%+LAt<1~T_Y<7avu!z_rbvJMtaJ_7hQj<H+=c}HTb>1EETCa@yyY&-`3K~~}+>mN@y0jaGDN(c-3TviC9OE|PZIzyLZwKUK<J1LeH3a3sdPwo$3bmRM*V76V>*PTHBs2y-xM7IuV8+7rY)?ribR8<3{!w_P)B<_jMp8h|-p`G``<b@pQH*oB`Lm7<^%NXAC_p~@{hLp9f3a8peMS_l>v$5qqN{eWx@e`GH$D#O%Z0Z)bf|!@SB?>ABlDL~7!;muK)a}0vne``}c$A2Yy{D1qhs#_Q00~>-l1?GxD6)bVQ>=#n<)e>X!eZjG=W<^uw^{%WW!LE#bp4v;%+xw?MvH9qVRfw>R9>2XR){?-Z{Vs=o`taM@%mK*`^m||wBB99S_?0EpW?1!Mv#uBH_hF5E4?7UEE|1NbuCJmzfiz^|JsfKJq$El@MRiBpsZAfShZgItWJ5A=hj7)76#71^nd&6(Xy=ummF*|@mM%qio6Nea`@Y{a$wD3^i`V#`%(iCD^x22wkA=LR96<p_RwH`VtAlo5W7?g!{ARMa7BVAW79Vvr0Cj*Hkqb~tm|R~+I{&{&M`X+aj$yj>)Cv`Cl7B_Xs}LSt$3Q=l1B21B7gv2-E;X%;TQ+|oeREqy0o%yYu2kFROMuAtp1*)h!SGG?t`0&)r8!(Tu#=9V8}kNrJshdSoMmd6&(ghvd6EG%xVZEARvGf3laLbrMTZDbnNMh1w9x;z}H8J6E;T<qR`%Hg`JydPYqk{2bFy+c26NeG<(W})nA0ji$7qmtAsj0KPR0jFTfV6WB-*_Qz;z2t!B8_0!-4XZ-KL~%I{U0Ai=H<$8pt9lM^Rz3ll4fRaN)50G5@NpS|ftcWQMexGd#MaG4ic7+}_M$!;;WIA1xNxnUJi3m0hH5M?Wu`vM5}BJCwubT(z<J#kPW^8Q)z=ok3N^f<J5YLm1G&V{Oty#xC<mCl*OA)182g2Ugg3r)_)m^XMy(8kkyujB(?aN3Av{dYRf@%Fv2LPD>`jNWPPOFg0;Xb<mvGsFJOJhY?Q$rMp`Xek(yzZoiT5U^qM$i(6N8NPlg)dL0j`b6l#=q%Y44=D-?+`sgs#3GGh4uLtuJ^FaAhc3?VH|_ildQ&yj^Sq+DSWFxQE(pF-;u#(^MBftV0=$mAzeEyUB_P@Ax;><|yrVCMjk-Qqh!~JZv0zNpbwMjTm9uPk>48aeQ_zAehrvZI0rddb<*@LM?em&W$&(vKb1qM!h|@}$ekh3za(Z@P^m<IK!*8kCNc!|e`YhkbipZw{tkiz5)ugMc?|lh3F63@yb4Rp)p4^1F9Y#E%-)#oZhlkTp)-Dh2yoCi}zF7^HIp4aKV9Sh%#fS9oy(ICECXO_(me0<W$FyHpCql;3$o%AstzY}5msY7Nk;h_1N2)uFSt{7Sz@8|7c|K995th}E4O^@G$-?-~b3PE|r`NMkoFlE`A%Q%`;IMwhYmAJDzQBfOiI6wnW2X%X1a9KflTb$4*NG9#YsLsH>Wz4l)dV!h)qwbqe#u(7iVPYOL5%NcyE|QAX!ol%uoF(<>H|xklolP+&<j;YValFlsw*hY0Oz{a9wv<_M8G8?`U-aIqzQ!(1iROe`1&9e>>7HD*s_z|LA<GWm5v&90#F0^P^;1K?}*MFezyedC+14(Srmd9((=Uc=L@bp_?iOSUDYKUqIwF&ZHe7l4YkXD+y|Zozi>0&_4m8<1#c5LfS24c0Jd6ICNOmyAOk~L7*qh_3f~cW%B!lWePV>}$?oo*GBIc}2}EF^!4d*a07C#$0QX}0fNHI5O55FQS4!tf%89+)%8~0>tU&a5fsVyGak$ff^D<G+1d~7%>O>(zDCTVP<W5w=oY(Eu-*RR}6=?HvjGaw_6)R_zppXNf<6-d6-tG5uJ{oN~_330fWwey`MsAqYN6qII>E~Zdz3H^wcveX#erX-Ilyi1pjGy9uS}nl4FYd4Y?$Q5#cN>0X&6)B+8i@It<f}vwjRpNO2?XQtm^p)zg@SUm1^6}YMa$M_3dN-&ijz{a*so*?N@5{@l0hVgt6?mPEVH}=G|D9NNdXs)3T6^8(Va~KRle6c>2!;|ug_~Grt?xsIT=R<wm*+@A$&r($!iIoEmG@+ZoROh@?*$(yyyv|bXDvQ=8C;u*2!7t`lE*VEa3N$7($)T4T3uC!YG6zT9gDy*eRxv9&073P4(Fnm2!OYsNQ`J40lEZ;FcPoEtaHFS8QCZQ<j9kw;`eWBETpGeK9r>8=4jAJMiF~VUtYSH+Hi=>Mq($N-A`Y6DgS3ce#kICdR|9A+O2dElDo}hFyebs%Bsk;HTPcS!=ppph8!`8k`!v_bygo<7$Cg@{yAK&!2`4<)5qfg!5b#e!u~Gi!pm-oK;+gZkMEljp6x&(h$W(!=|CYwpbK!M%7b|is49W+4NOqq*Fi}*t8^nksd(V^QxGgICL6uIo|@j>q5W<Vz1vXvp<#zJsKNpO64fSKY%89xx(0L56r~ZDW=B@l>;O~K%u6PKmOE6^9g35W)*dW?V5=Z{^b0*y84Q{>q;QVj^tCOz*NT&b?Dj)DFKINGW+gXMcVF$7<S8b<HP(DkfefgeXwl;R<{xmo-DQ1ZY#EK-4Zubp$Tmeach%ZbVWN#vfjQ^S6{r}7L+Oz_&~=jzL5!oLO3N!k4Q2~a{mTTiYX+FZFd2RX-u?tK+G^z%UT0NPT2z0s(K}Hj;{mjcs6*gj+;#`Gp*IDMKCANm|^B`w^t&-+)8HmPmO9-<wm2K&RE2>pcup)Jx}DSdIW#lQe0Utn_8T9vA`GJdzzZyqq{AXy-RhfAYbL6T@0BPm6%vvgj>s)*Ct4I^F-|@tiJ$~LuA`UAh=yjOX#l#8LAQutl4fw{Niq14d(n2kJ4VJO_*f3hP%YN#frf}WxW9$`hee$x#a3R!6n7nO-=ALaYt1$hi{fx=}ML;zod?s-&2^3Mv)agMwd%cu!e#hH>@VRcW+s@waCJg?0Tx5R0+?@Qu-z+HvmqHR2U}0C2>9Nyn?LWq$kU2ep|@qmf(~yJS~iZt5;{#Nm=uA6V#ATfX_LW>QD!^Zh2;*XaIJHEVmV;=;PHLnF;~rK9F!9u51{Hk-&KO{1D)?Ze-jryh^XP1kT>Fx=tw4PMc47$H8vRJ2RXFi1GA6FS0ROU+%bP`=OMA<|5lsII7nuYzVX$q!_z5><h@j@a{IiTTj}$Rk2HQb95;YRpjUQB8LiRc`@=BKce884JE!SfOxzt)C&oURjwAfVJux81w-rYduITS0`Pkhd7hnzUgYZnj|v`qh)MDVkb5xYqK-)DA%azev@Ysleb%XD_9?*fW-@*$xl>SOQiJYsHVEo{85TI+$WQI{mQUs4bb=E8EH)n=Ji@H+|Bk}3^sk#uh(!24cw6=q#Y|j*NJt=mV}=qP)(Nz}vmeQhKO?O*OmONpNd;efG-IV?Wg4TrVjUJxQo|8V4*CV&KeI*Isu7}v2gFZ6O61UrY(}iBWs>R(!-b~WpCE-^qS|cJG*AX#-W){Zg$uKw!CK9_czzUE8y&#GKU2`>0(E9~@t<jkt6K|ZZJ<ga4K#lnh{N<HuUn-%7Ig-Zn>bDe6;DB*)jxE~CQsTV*cC#Hp+&Yx*U)RP76ftI(|wVC5Zuvu^JYxvf}yw2<tcX|FRgArIz6{^oD$}}Fj@md3$^YRtppkRJ(Xd{_8mpepxp)5#oh1|$2cQZv8l7n430wRG7Ubc+~i!RU@_!v?}v&oIw?eXL?N+~xjrBvd<vHYG$a7V5+n<-6?UOzWSh-N+zB86AOIf#mEc;8u**W+jNh#_;&h*vBBoO(OR&ovxW%Vhh{qk#a@Vr3Zlt{KB`=3I!n5~<3Z?>;2Gi3x1%pHQzmaSj{23T#(w4j}ZR4CiCg$YAa(hTCMcXdl+<nHW#uIlJ8;j29t1gE;sfsQHd2!9HeO7u5X_{xrSS!k?La>55sFJOYbJ8#Z22Y}~l(Mwxg6Kd+RVI^b3~fZ~J+Ri{Vz5*6!4w`?#%=%Ke8eRNb%oXRZQb2axK%SM0p~eM0h%?miN}76a!pl~)szc`U_qgOCH7vZ0<?NB4iMhgYVve+Dmcw~(12#Q8ie*l=0O#<SbuU31b*{`aO;M|grk1;Mcbg7AC!@~5DDh3O_6-EMv_&1?$1ZDM`IvBcD#hVmCsIZ^A~tdM|ouz<MoGCNvxzSBt$k)IB@uDCZ0mEKBv=lW4h;(aH!_sPS;t`^Ir{L<mg;+9-`-xz9CnL6FwOgl_n{}k(r}0f0Ne@1pnm}+1itA7JzuV*f{@)vs|K@<H8Hy!4HfPq!fi%HcD*XSybO}xulc&fLaCnN~sHdlc&Dteee2%(5S$;uF?M>gN@%iI%QZWG)(8-lguq)Ti5GShb=Rj!s~g_22vW?yw$Mf3e^Z^#XWz&q+EksDbLc|^{vdO_0hDzhQJa!Qiir_fqDv@zZKLsVjBWvnJBRI(#;3{A{mX8Vt^omV95G)4`eMNc?I(t()GUI>b$*cwG53I1*A7=1n})IoLN+~#A|;0c~iS^K^xr^TvjO~tazd(8JgY0cv}mi_$NSMHVycz&f3mQr@yH#hirL2tV6^X`-`=25Y6t7+rpdk4r{=q?m<95nBlnaBr)rNF)i+fZ$6{k`BYdLKU9#e&2p{3N&^CIZAKSefzJ|;7W;d+rK-5AhA1fyCO-qCVLvIh!kvqJnVF9WhOZZ@Hr%C!--Fpl^w<}N4jN=Y;nr<u(}2Gk^j%LNM}`RxT<OjnhXuI3^;O{|OROwP16^%ye_MsSp}m|=0Sc6R(v@km1_01ofd&Em8sm8C$xF8Fv_dHAV&VZU`u#P+O;1%|{o_j`fivKPtSaIe2;52F0o}2f*i1Op%1BnZx44{hb+V(;jw68T;lNnUjA8l|Lhh5T34#T+w{spgu0Vvs1OpUF;QtUD;;jd^8v;yr&FI3_kOdDEi{i@t4I~~=Ub?YRz@x1&if(Shdm_GosZfoiDq9jZzzxCZVD}r}vM;@NWwsg%Vmyl0JraQ4Bg4o)J(@O9yJTHk3X;i850xd3-};NbObVSfHpE1u3*;llnB-Z!y)=quH=!xB;o}*z0Ct`bk^ttnlb5?gAFOReTd8OIXgbjEEFQ&hMi|lTN_ENd&#g4G1SoK=kjDkk4GS;r7^K8Y+^Z1|0)hqCs?zF#0Q#OOzij)mx{Z(b;`q|)beZd{jRJcs?e8hXt~E<Gj0}kq=V7h>&+T|D<F(896~0+^F~A!X0W?Jb24p}Au(bo>N_v@2a$GzBJpeiYVpznZq$#uCz~L#*uW+(+9P&bhc$3<05p54qFKx`q$~VxgYm&T1JQ7csgJI&E@~Dr6iKfWwDNpztW=w%%t09xQmwP+IX>($xuR!v$@27;@gdtHvpMQ)W3<k77h4cxJ2T?o2aDJhDjagyjLrB5e3_t5lJv(RFj@c#B;*Sn<Ygu^V6*XyOey-UHb@ScyJY!ocx9rMNEGO(N?W#6c(I)Dt!jn?kmyM?Fv7iNe)O<Zt1kFnl!3E9YGtEwf=B|+~NWqt!Atc1I36#0zI2)ct!Qv49w{;(VOppJLTkba1%|#<p?rm}hgmkE5OWHn@!U$l%32mZgfmEJ!lR$G~02`0Uk&=-}G)Wo*d=xmu)1T@X7$5{x_=P#@rGg+l9exP7`+W#mME%tiF&vVJ{!TzdpILH;xX5>mv);b~l>eeT{nvkF|ASsM|5t=n6PT#<gvleSBe6z7K#j(DsKL`6=JN8$euF0jy=aPO!>Nc@(dQ|^0rb)ip(n!;y)Gy#?~E&qbVRQ%2J&8QYsY85<y*pU9=K%RQe&ZSwdc>bk_xE<eTMmekr)SUu=@>`V|Q#Y1iLJ)z{<MV3ujrcMBRGPTf1J^KfPYN|J4Y%PldC69Z;ctMXB@2_6j}3RuOs_L<HApoo~|2EgIh8w@%|7Kd>TG-9+D7M_n(iQyIOpChQhvo#(e!BUcjfzMYv_Q(J;DV8MR0Wi;-F*>cXD{|%V7%h`D8$fbj6EwMcSh*A#CtpnoNjTtRtSm#lgQtTvHCFVgC3F)l|E^?G7+<{mO?i8dl_yxX`lDN@4v*&InQE+il#)m^c^Gt^#y;yOPUQ9QB67cfzp<WgIfA31$R~Re^3}?2#)C!y!6~1K2?Yeu5wy5jao=}_u;_t`iUQNdu&FXOu_+s>p+fOQTjvf@J-FO=N{&QqQp|{?J6S5_rVvL<7x%vSjv#)Td=Lp8|hiQOO<jBssa|HBq+*#IuQZR3-vhy)tEIgfntTTdt)Y!J0fpQlfuT&PPz{Q3Wsnn5^GG&_wq*^4R1(EjaSOyk8H>*5kVp11XJViOd*8P--35OMPeh3!yg}@Y&U|&3myES+nPqT!g32SX$=W{gWTQ{~yfk@J+;`L6Hmg=IFlkuGv=4{G(;SNr1hAr5}Hq9$RxbTnT9$cV&(ur#mheO5!H0QJLFjFW_C$3HNIvCRzD>V~|2sz)@X`Q2y4r$#k^K7Zs`WQB_&r{MRVt5(->X-_b9hi(4Kcqfe_M>voB4XAQwf{*2^gbNLnx#6n4}}&gGjd-(t&4^tCsVj2d1^bmYfm@zA(@h!vFabaktwEU=gjcB4zJ!JVu^-w9^9^-B*40znFvZ>;L%r9l=JIcQ+c7HB_REz$6JDjWf%w-%i)_|dJ2zPSqdf)V5vM2xuXv@#2KHO5f(z&z!P-`5lJP)?aYJ45m!(ZAo|qC&(ep<1L@By7~TXM-yZs<+Rsj8ppz`jrBy@%g4TYWI_vBZtR4-bc0IKugZ~YyS9z69MC9aIihGKpa&kkR&-Kxu=eor@JM%F>IUos>+QoCk$U=8^r`O#=syPSFCWi(nlE4$!(%;pxmjg3xGNiKj8Ya%)B|&B#GsY;i+P>(cJGIN%g;cW+gbx8PN~ov$apTWGV5f`r(V^DRynDm^%ejz<P6wp8@|+0@*qmUsnrzSoS<2Na;Wq3I2telb1iMugA(A2Bien2KJq39MV{docTXH&vE`fKVb<3B$P3TIvI{N0DSpjJ_pIM8Uid%yjrrwP77>g=L;o~+c{Hh<8Irl}i8xz~OEO8-ESlg;^r{{Ot$OyM>B$jN=3ev{8f#t#VHb!)>p1d~Ybg)Uv&C=g-y<Xq{vU9<D+iXP{TOL<|?CFS{(|uC8T8Jn*#<cz6B^TQZbO2-J6z_E%``nHK$7Y8j3RkMKFNKm22KP5c6ki`#(@X$ek>mMVIr&M+SXzuuD6p4-OO3?58k5EbQ0^<;e@BKXBmOZhe^G`Zrj>aSPL}{pi=z`^Ml|qBQruaQc(q$(I^L@JO<Eg^c&i#0D+sgprT-*zPd3eyViO1(lXlFLc5WLykn(4Yeo24W*5+IX%$J^F;B70SDcs1wg%?~Y)*`(0SpPlrSrzlKKH)_Bj`<$CY<`LRv$B{zJ2wM=%^D+?S%HY2oMrcX&39^q*q={YQv$T;%T;wAEhcR}+-sNKTuT|R>o|LV_uMzUE5DlEbpZ{%HXu)@Ufr;?xES|xWtU6W0W)0a6e2(ZO46aVplgOIw5=t&Y6lC$8mazIFOXy7k6B;UF=S?*-xp@e4Oh847#Omd%|b+`xELqYk*3{3F>7LP?C{u(j^Sq35f90%)!o&T;8=;!b_wK)*MR1NBW+tR6;!1ES%)-sNKa$thnP!y;HPwPbiA_hBc*U8ZwPrahsLvl_cXCmc}yXkmM&Z$6(8UHyRdvSB}1!*3|KkNtGi1l$A2`_$Q2jJ<*GVAXaVo1I<y4VxTqt_0D|UUN@neveyG}<O(ecMCH7KEHH%Hx=(21#J)ylbR-;Iv{pm8MG>$g66;``2MeTDSPE5Q%)r5ZAxK3lGx?qhNB1;D$<@TFyTd@T{n@8U1K2joPW}_Caga<kG2$YRqWa+++j-2Ig@YVfZ2i2J1I1nX3TbwJ<6f4$P;^!APVlga(sY${i>`FKwxHM9bg*HnBp$S$=@+p-RzMQ&FUG%AeRaK*LRyr|<ZKm8kKS!0C*}(U@p=<j!L#ETSR~7^V)N5A*vi{n{YqR<Mg6z2^(p|M8U5WlvTF3_!Wr`#_DJb=2wkec4sY1PJaq{@)_<FW^l$Q+yvZc(90J>#>3k;y89VB678?^%f=LEL^vH-FGmwADz9!MIYh%(5&OojB)X6OPY;$9<xXp@nVgrN~LP2#Cik~VxSp5LFzQez0P9YUi}CRHxf=?95KG$X$VDYOxE5Fo)&k`6IJ<u}NyNI_~On_1FYctY%1`#6pDMiz36#GmDjf#Z=r?AQc;*Ec#w5!F}}%gs^I5fu7VCEWf4rBPFu)I_GF(gYy|08I#*`N0jvT2)soiiM6k{;HvEnCiv}BoF(;U*wS#>eI6WN_7cA6D4I-J!8&;ydB2&$>uIO5`s>?R4>zs{IShJ7?v0+A@_JWvQ;#!#)lD3%+ID;wesqO<e)OmW-IvD&(SK0$$?`wdBo&4W(If!(QrfexHd+oh(^X1u3_4199aS8Nl_wUa=}wm#UV*!|FhRo0j9{j)<2%-v#HoGlbN)0o;9IxGdkaCp3qUSSu=>E8J236)9|0$DH(g1j@snA$R^dBB(zcyq%R|>NAB29!^4oez48!Gz;4<8ubwaHpyX6V<7VfuFU~~y<Ql4>><-e1(EQSpdSt<By{KrE{hx*reVdY^<jx40<czK$GYI3-OQ2xqVi9N6n9!6Xq_Ie*n0s``>9T2fERxcbhNxkV8`W;&Fx(Dp3Mx$YQvJy5Fxp9JvkD@oBl?h|sT>tEmi#7$nA|2sUN+o>%1r1a<?*om)NGx|YZF%WiXyC1c@}vIYfg}lyK#NYlne<$x#fHnT^_s7_$GrA9;-u_4sm=N;D%NJEkL}&Xk20hl)Ck#OQ~Tp#d;y>J<A?ifs1(Ynnkdz>1i{{bi9_|4`(Jt#(?)A@GJ?l&R&mE5F)*}ZYrxwn3*l9*z*NAj+19`rTNcggytG4(IfMR-w6RLpp|cCAuLTx2-S;DGLxzEaH$b7$~<pK87+4S5vq_Tr%7l|bx9t6C83UrsPvd}J}hxXTu@khYs4GR2!~XtgQz2~>4Sn03@{5xg%jecnAHK(0P}*tj)-_nNdui3F-ekP4SW%ya0EeY-(AIVpzwK4z4fN9qJpgkFUn0grYXZ*@Eu`8Fji2FMv?YY5=kQGeO*-NB98{q4ciiNbR8lTiQK@)v<p3^&$KLor8Ox+%rOOlb80Vy#CXQ{Yub;2H+$SRDw^QlC?clHLB1hlj?Y?4`!sPft^8c#a#cSnKWg~!bob4`NJdF}!GekP-V_abrp1hxJPI+HYB~PsfZGoE>;(Wa+g?{jKS~E!SZZpX(u6n;a=WLA()E$WifE1fzx`K*9Pd%_6>Ff~n!Q9n(9^ns?=ql+ho)WY5DI!&+iBWS!4D3da?8L<P7a!D1z5U%w=xO?(VNxWYo4<}qtnm$Ias=x$0)f(AOkUA)c=p_wze+Ky5IH9dCV^<O#59z0~CEN>5Lk0!Z$x-VCnG&Ac}EHUd0?hf{1N$D8oNC#7)2$x^)Iq#1}G=LiV1vU3AUBt0}v3?x{g}bWeOePnGu?sf9H6mO&!+&|X)h*ovZpu3wi6sHn~Bv@WkDMDDQ1!DdWv4}ORPLCvrMw~uD*M;!#$KM;YcH}*^~BLoQ)Yw5wH7}f*au4`SfWed+}6xsck0v8KYrFC_NBd^VV{hk!e4@dgPUJnFva*Qv|pG{zF7vSN>x5j3m0%Fe#f(|oM%Zvso&=q9_R|Gf5UK!~rBKqf!!h&<J650$rgC~8*Tv8?el_p`yPY8c7Dkgc2;rS7Rl==tdZHqqEir@k~md_`?Ig0iSDu63S+kDWULP~pN<1dq5gTTN8m&JKxq*g>Ne(EKiJbfsJ*Ll1^38TFx<R$nl#X8ADFOt2V(a~R5>~4WTQZSbq=1hlpj$L~GX?shZ(MF2W-qodhvMND&m1eM#cQeM{B&&XldpjbO;N8X_v0zKx7?3e@kM2^-D<(bjY5z}sT)_3Qjsj(Uh|MU1iGo=WDIB@Bi%{)~??CC)uJ7tvH`qSdEiq3tZi*#%<k(s)lbC}r$GM=OcI-rW?B+ByW!_);sbhTWh|I%>0_H%EsKu@yk0&n3qy+k7V3WYY<EWOB1OT=nOXX&$Qki=SbMCGK9*n@XZ6RZT{rId4af}+@Vnr|eXQgmzZf!r@4xHN5148E;J8Z|rg8qzEFYDBx=nT_JeSd<@#)?`7<7v>%OmR#R85gYdd6!@sjU|%Np#aM9&t{`U9-w$HC37MFfL|IqUC@8hRD{=Oha{olJQ_8BFl#ECZ%j0H`ySt-efNfBx_st>eI+^dw9e)-W?8aA%eKY#H}AJvi@gHpoGhjAdaMiGPRru+DNJS&0+hAF%#59$g}*itj*%Xn7Tct5Rk~KjUKSsGsI-G!r^t=@kdC3(*=u5!;F!`d!0?Y!m8-sm4jT1(w>TZu?)o{rNDXS=fPnze`^z92jXMnAc&0;U^UR9x`DNRtnfen638m#3#Gu$z=0NiLMjx~d121zq8S}-YdbN8unv&Z<cn{Dd0?PPrc8eCpEY7L25qb9(lAKMEaCMbiA%VCc0V$*K^bLwe=WlNV;uX!f{&!bf<aw<kK>p7crk1hSVVH)KA-bK&1EshCd|J;F#V>MUTTEN!J?WWtg!Gv7&<}gb*9tcy(|0sgV0jwpfj~rkE6AQdrFL4l++?~$0K`pbF5o8M;u%=B)Cq^3L}XV4vH-XVt&3C$qom81Zz)DDLZaysWM4awBc>4pftub2tHvj{I#_sU+T_p%uz-3}CaLi)Ai^aRbcE*(CP;ehEZPyP0PkV`iA6OKxsclDKb#~G3-3mt<$f6ZZ%g$rv1MirUQZJ1=tS_wk|CAd&Ltah-6evpGjJVa3AV=|zBW9dL7yzUboyT3>>V;F6JfDDjCe4~(KjLK%4qd)ntkRb#)-w0YA6E-A}!F_;KLpR=6)N5n=zT1;fs9d3Io=1>6((%{&$W-vOiaR9dtz}S?BT?hce=A*q?YFPfK6`w6GGo{vJDEsAx|BP1T|Ff;oEI9J65{jJMkkxZQkydxwK7fot1KYz619C&)lq#Pgm)iI>3~n6+RA8$i3)@bgW`i>IZJhl5E?*)d!i167p^;Kwf*Tk#Z0&8qRRXF8S7N+6ZxE-=8n%*Wacpc`4`IgHiiSA24AyfP3{o=1Z&&@CPYYnu3lU{>1BaYk|m2Z%WY<1!;1#I>C;v`d5cUL}J(?P*;0-D-#)C(hMaVDKz(O<4QHyt74d?#QF~zFm}Gbjp;K3nSfML>&_-+Wk(-1f9%wZHq(z#1EkhKGbs)H`TU68qG-elKF5@Rpo~%&9XpZSC&=7mEfG~h9#>SDHTo3230HNE#=|=mY4YVDoH7Vb{uTf8v0@tZQvDl#{%A92DV69Rag@}8c@;{!LLfQdI0t*3E`b=XGRTETp$&QO?Oh5!6DW#Y@6C8I(btK-5XQ=l?_B@N7gcopi1n-pNT`ZW=kl95i14RB(P1n2Z+5#5#F5b{o|X}6$@2+pUr2C%TUY!4s`1n)Sc85SvmgVZ9(?=yCZ|%wBBh5aPv)`K~WHw$O+stk{#Q*80vnUw}uEi!O*?RB}o~5K$3M(WB`<jfbn!o5(4#Y)6NGW=-PBjp>z#w`g9NK8>NoEr2z4UBKoCtL9Yami__xwl!nc@3l^A;S^(mTUt-vz&5i}<-W>oE81c6FLCs@bsN-NEioRh8uqd2nPG(&cY@vY$ZtDx7<3UG^E)z=~;%Iiv+2Pdk8pAA`Gz^P+jhO|onhb!w6BfNZE;jO)2K)7gKMr63ik@cBHdKT!PNL(Mz@krI8b;q@1t8*E-|}HEPT&=}w`ZkpLBm_m$-Ey0OD>3^w!MYxgS2r5AoTe9dSJrIP6+Vhj=Rd?vgSGtO(eSd1-}-nm~|2=%!Jxs(V;<IurI8~;XCL<hhG8|eF^fnpqF_1O`P>|?VX<U(Eh0eF6Ss#8-XY8q}~6Thnw>>fXVusyP1#G(PF<Z?4s>^2OM=^$`lErYQYo0eb}I0^6J78W(aTz3dW5GhvQUnplR=)h)|0cvzp}OXHR|zN9Zynx35JfyY~Dw%B=p(BOLpjM*uxQWfNVwmbB<yAnrW0?P^Dh7eGh_<Fd9H{mP{Nvs^IF++{6s&wz?`F=R;biB%BQv@nU*?nkVXl@gP<^GK19krXAweSz6nDwkpjF2+j%1l<zxd;d{7)wR+|JEtybT#<l1HY#;Hl7RPtie@?%sO@yJrck$-JYxEe#?9aiYOn@vs~V0)t%6@j8S#o$w9mQUFr1PAF8?Lun|u{hbg$pD>+)Gsxh}=HEcElr9i7Q$@hWC;zD7a4ugA)o+AC*JoLI+Xi;LmWua&XXH{-DKcPpbH*!r$eh4(nad=Y`Il-{_jmbq%);6My&bc~w=8>#A>Zve<Pz@%W=!d+B}fOWv}JAmMRs!d9)XZ;81i5i(|jzOR9BP4xxnsPu)abzU*Mrqa}W7&aufowBd9pqRnjCia(s!aN7leGPawYd91Hwa1;O#m{<mJxC>+W?_)mE{JsA0Mxb^mo99=7%LnD3m%yEM$;K!7`eBpd6JImQwyxz~&lz*>c&cH9>R3ZTA7^okAK}74~XYg|(4xxoaSfDU+@th%J9JjE{84WH#DikS`rPO>;lTtpTL@594Rra3xQsu$)(`eNxCG^FSZ!HRLIRA&VmO`ty)$d|e&;miA~Y64iLq2F$djo>;T2B#Gv(2LXxR%4?a+yIaLX4%0t#=tIi*l%2szqA&ypEMM0@GNXj=)N0ADfVzJW(NX7WwUC6V^%)(GSm^itb2Pn;*A2x^mh`o{*sN|vms607&xLm1D8d)gUvEF&hJ;EI9M{u_l1EW<N8fm+#}n>Ix>{1O#6woViWDf_*v)$P#LIh^EL*X=oDYN`0HnNf1%G%!mDE>2;&<pxd!iBRjz2Bi-IwOZm#^|$^Pxetv<2!i#xRIwil6#Jl94w2BQ~3|;tK@8C^Mvi!_IM3bt`B8KZ&rR^<i*7!luTIZ)C%Td4@g_nrdS6VDg^+P~K+)Wvd}I>2AvmGGgf${0G=~82!1sN)@>?Cb?UJEuZL;R;viv{}vqJv6#SyWV!tyLLNw@hV8a^=Gs3fF!qcm^AEp<;#iT?-11>>N0Q~CsscXDWIWwj8~Bs4oZ5#3WB|0oE?~$61;+~bpV0Xpsu@l;1#{;Cg^Kh>1o>(fS!M}~Xq%HK+~9`w3fc-$o`QlU8yWgNT-;YHHu|mDZ<iU-C~;ai?w5h7l_Zq-j)TEC18Ecwy1z6cSx}*I_loOYCa4m#j&_?sw`{fs?Vd_TCI?J^v$K$)=ZDLEkon0I`V(_d#@Ur`&jsKpKZGr-&*`VO%bfu?Pzzv_y8p!UJIrqpWOy<}wUU{^k<0!IQ}GV-C@BIEFG)WE<(l0)q<*hm?x9Kw2CB^R{OKt%*Zc?mSjG%<;4>i9b1S>hZvsZK!a@R^t4h(83>8<B-#b%0FdeO{w#j9;ZZibF?GCHc75nalW1PVb@iu6lIQhs*`e9fODMe2Wa+TosF6k|3fgcc9`&af0UyYmfIYQ2!w3gtc{3b}TCrcovGs87R@6Y7etnbDzB`V26hN_go*Vyik;~e|c)nVD;58N9EQeh4Yp%*7VfNdKP=F_5FOqL{CI|QO6H*!EAsqoOUu;>85as%*T_r*|_r`9AIk8FFIb|g&w+j&u&GxMxG%<ABUWxM_W@>u;O{s@nd!i0>3O8M@GZOVJW9)#WPOoS=kANL>lg+c&?27(X2`4UQq64c_!n99b_=Kc-kA*nTg_7)4sVj{ePu0oEXogX$P?VFHiQkt2RI}g=T*|P(%4|I;GdBUCu7oMP*lw{QOHL3$O3z8eTatpD*+i;vRI4nBL`Av5~RkyDg+Oh(|AFkUKqPGy^M#B&5L^kNK#JGFI4p?JnQL>9I)R-@Nl>*co0&4agEkp23hNulhWoV9nUE${%7i>?b76u1-)_#drt6Jz6udRVc8Z>oO5i0!TwVN%1c0tD5LMwY`<oD*vL(b)A;Q7Geh0OxT0;B>EKh$l$>JJ!59GW|3B(tV1nh%CT^WJNU$I-EZ{zrM%-}5|cLV+LXf!3rc5AjeDSFBY0)%v<Rq<8kWONr@?xHhiRIy_9Y8M(ChYZU+K!@~mxHo8+er%am_|CEwi>3C?6;DLoQ|L4D~J|VJLegg>*=;WaheanZ00W>)L;c#qZe+ugEPtG~#EUoo?GW}@})$GF%eQVf`uB{N2y2QM1BL`XWZ5#gJFnLhF5tWhq+sF@*v|aAXr75}MRB+im{yI1iCET0AGfYXP5aH@T8B_*OVE_#d4-6clmP8UNftWz@AaQ_ctrx-}0s=^S-|xKjT98a=TV*$ROdBF#Afa%ldox%ZMZN$EBoKb5#f`s#P6!SXG;mmG|BKt&OMPbGK>`W<o>NwgC0rZHJ0l4F2ZRa|BDDQWmZ<+Y@VMZ}IcI+mxD9ha__#K$g_Win8AqE>27`PJJop6<aBw`h_K|>&q;hFspIX4-5aEXn$Z+tlfC&f(1*aaUJoMuNhXy17;mBwY7}W@p2h&E*S)(IGF$)pgqnOcO!@E4tA*p>^UxKy>2FDZsdaNH){8US)`%gfdVhfUoD}8?L_XrXwP_PrcMt-F-su-U48lZ?wh8nul>U}vk($eU3T<upmzuMd1<ZOy-?$RoLh_oJ?3~Oo5RwJV<wU>BGktu!2F;mRxfeShS0S7=}0vT|Ca8QUKfdCNX|9_wY7mz>z2L%ojB=4JtBT5MXhX5XcfeAD~0*T{tCVAgKsy^peET770Fa5ugT1xShw_3MRME~CC?TlR7=+=vU`n&Y{b6TetKc&-FDeraqc>b0DH=>U1-<Nn^kNz!&)UA8H7)M|It*qBEt@I;0y<++E=fD5OmfC3kWB=(duYIrcFU3*xxLRB3onEiSPcfZQtzV~mB<H0b;rp0Mm($;8Q^x!}zlLcl{@iHvPU``vrVG`w<0VgWZ1{XWLM=<u$g?+oYP8tJJR(ZeM_rBdq`^fKY8FV-Fo-(|Ivj;TFc9WA4l%Deb1za-gJ4+ZG}J^&J1p*L95Sc-7R{U)B*SHRrb<_dKeBdR#aXyk<aLNc6P30m*%2w`5#mvFm_3bahgg>3ARB3oQi)9&4|&+A1;l8K3V*FimzGmTHvX)(n??ij2SLWLchYW-KR$C+s_@$~UVWif(v{kdsC@rWrp*?O$z7o!lc?x8spt!)>d6GzSz3EEJXFYZdi&`pb0|S2=A`Sxepu;rjj`uwv)RaG(~ly(5z>go<<Gmj&WC~?A<WW)J`X<@Koz7pSMp<FuwBlsL2UF(LODYWPJ47WM`wK2MtAN`86TZ6p)#>UKeCE(jJ$3Q8&c18I3J;=JnOYQ@bXlXe0iR;JTF5H(jv&^?GVfA_VnR?+ZUIQ6<)8JxO)MSwR-+^rgnKemu2x>YZw@9yS+@Yz9w?Snt<0tTQ$=axdUT0VS8w>;Y?tJ73|_dkuJT{iLp~zdZL5LT$Xfo+|_aILwzVnOBh(AgrQIrMRmiT9*4nAHNmKudzkv6IKB^cdD`-Ht1J~q15u%ACXC2rXPzL501+!t)K%kqcSe{k<cRju@tO<N7Rh3pg=-L^C<bE&GF|Lh6pc|-q{TYn(1M)qT#pm4n1NPjm<0+XB>qB`VHs+oWiqYN5}6B7o^UEI?|QuvaZ$8}1G7Z|b?#2)bOhyE=S{BV2nyn~k)x5IA2<#pQnIcLv@#J63tF@95oyx={1{=b9wnA|LPy4h;t&+g8AYXsOYLKpa`t2k5nWZt*1Z*=i3ujbl|h3BENN)K0Em>f*iz<CqS=TxFrXb8L=ww@0=7LG*oqrCNE%#T&<8-k1{@$k=WBcv8A1@XPBYuv$k?kmPS@yTS`?+XhHXtiuQISwvAD<Hef_R0t`&1mQmF2^QIBFXccn)MwYL78OUJp$ZQ7piHTGie+*yNV4*kECjjPxDEB2^H<}~d-ggxvUjXS7K86)nZWZ2%dwvn?`+0mN%)n+%wacCJ#08JV|<|umgDADGCP;ZQQJTpq0neB~|h7+}Hebv~OcLa=dM#(y4T^}173v3lONL_jlww|CNZ#>$J6IveYQYMN~Gif2t@+RUVbj^YRAo#9qfz_IY1q!xyU9WX48fum=7{`rILEWmm;im7gt+V9#%>t_q#$^M;B7(|RzO06_q*{jR20NV#%5=Ub-pAkcm935jgHog+Lss>T5khm>v<pI&JgcPfBaC?Rv$z{^hRtFlwV3jxku4-o<$|+$T%~t96ilWfa?0d_1zMhkQ5yQwX}i>|p>RYrPjJvE`<1XgB%BVB?x>m8c%O7lOks{_kQoLNG-oiPe)eAI4uuWs6FUPQ?fy76y^jbudgC8;w)}t0)&5F%pTEqaJnCv}FkA0Fm%H8|!wuK?{>J=i&e@M|-dEk`a^F-R%gy^3O^wjri#dsjp;#QNt1@zVsD+_oL*&ujzJHJ6Ll;3eQup39IvJHuUw!w9KT8$YDCbE}B-*Nt&T?+|-?Q|5#&;{Qf;~=Dz~rwnOR#r=($Esq6~jh@y3&=LbM=q7`ir%CtheE4MogomF|l;fM+o;t(b3rwwl;|ixq`0J=vsFC@o15R)k3KPAMGbUzG~(BJK>y{#?HXFkFty0yJURM=t`-iABqWfp}NUehqUQZ1*+s3Gm&;-jW#6a;*pzbLt{f}nLDF1;W1xms0`GyFBuAIK3!99&Q2_4d>+M(ny5)nsNVFXy@um?f|R8%G|)qKYmXOMlP?;pKu~Kk1Q&A7Fo00eDEaf4E64)Pj5Gv64+lA8WF{HiuYwT~nvBU3nSvxJ2rf|BQSmI6)LpXUWmJGM^+?1*6p47z!3BaUC^<9j7hzdymr|1+CHxUafk1Ls8XKWFSe3H{lj7(KAPQhHRh4EsfGiB7ksUO&%d2f%8Kcdo4AEbsv90FPM2<eBxp%GkjZ8C<Ffb;tg0yPV$rRNXWFj+YWC_GNOP4S0iIr)ZrdH{U?jvCC;(|?=rWhUr0|V5ois!08s{(WPRe2SyD_rHMs)8I2hg0>$$rLAp+Bj<SF4M+M8wQBKiztCObL~0H71Wfef5^vYa|GjA7|^obbxo2-IZr1t<ck4D31nyqqk0q3n+AdK0D=LLQl|s`rFs7%FOre*7tClYqASom3NX4IQjR!uk|Igx6euZ>CMnP{r$DD<naSSibUK}>aeG#xKoO7v_|`SKYMOK|I<ESw-|C*GPN#e7PG^ZiX&2^M7^qPcMNMFZnO>_VcX8fia+dQ<O@UC9nv)53_0^O)ZE+~<n&1R2ikhgdsGdw+O;FUt^d_eEWQdxWD3+0_xXHV^(qOJkx^lcj8iWV$Dm-8;e*_e)ufjTtl!?+41?G(I%3e=Vj37Md3J+$iGfxnSJkE7-Jg$Px(nyd?6M<Z=IixgJ@Aht-%uSV@;N*dv=6F0)SE)^#e)s0Iyy<1gpI*rF6x}_Ju35_-)A!g%De;W{ru)mt`n@OJK^wW&7e^WRWq0si*I=X7T9%`Ry}2NpkTjdtNJ$|U77IvwwAA9cHr-t$F)O5_hT6gAn6u=_b6KBGpY%mDIyWPJk-uhVlhONQ%`tNkqcltS^JIfB^z3{}4og@?jCwUAhY^?jSqX{@RRuvLm@TN}6pU4=ng9yZKmaHpl1^nZsX$GWu-OOnLrYc4Q3bTvEXhJr8D$t4000mG000mG0F2mcIv8syv~YY2NJ_K%l^Bv+Be#SWT3tM3Hh76HLmOv>)+?V1x;SKIE`tFrXFaPi<}NICu!wIN5n>_SWk?&B&J5o<^1iW&f+U^e$M;Q#X2K>g9LZX^h;Xu3yFerY5b+G#-lc_AE?T5TLmPr!XyXmNO0>kvL#92=zDxoSivu%+f-jL~>L8iJ$$Xi_>J=USS@SHacZdc~6SJ=mqGwQ6J-o&FMX50(%6d*2pRBN0JX$Ck(ZbdDu5y>7h>f!&1Yso4Vd0fBdrElZ1Z~Di4RU-n$!LM=n@+`Aw^KGNLFj>k5^qbDd3-sLo8%ozbM2lQ6$;&55b@;X;kh4Af4~s?50l$SKB@)nqwMwU)ET+Go_!*tC_yxC4||YI2P23ov;jjH>9`F9zJP!hvCFY-zI1SDrxE)Ar7fVBh??nJ6-g%@(^-gc<<>?JX^6<GKsSkK3LJ6que0wwG;xRriUXm@2={AwpAj*$SCEynx|@)HjEbe$7NuVu>>A{R5aAg8fQe}Xq!3hxx*;x;*I`?vix%vzVYt`a9&uvDrHIlb90J0}L)W>|B*xZQ-nHPTvSHf6Rbo?yOvYj{9u1-8#+}%AgZbP}GG3U}cD<6bM%!{-UNRx(jz=*gMHZ4S7UT99CTgpKyigVGvquPVP{QzbDZ|@oX?VR$V7N2T&;kQ4M7i9g*@(ySDNJZ(xdQJc5^4$;6aL2TjPY5F6nEJf4o#jnw1~I1u|F`mQ;9W_6-`+cfoO5<M)w&~5b``;6e5+)@$`uONT||x$W}BOjya?8clPvLnzX&68UiYg1QoC<GWeTJd0W7qx0rmRp-jVt9(=_;09i-h<mo$f;1X0w=8|8Vln?UwjwY%4c1HsnvAJF!<h)N?MOg&<%Ar?K+!@lmKbO{VMqw@c1CMVM;~u2}Z(!47q^&>6NQ&YqDlAJFhXsJLxDlGbE0uNy?c)L$=U?k3n}hS$u?HR~^l|CrhFegYr`#4Cv0GL$(%U1_a12NJUEUNGUDO)ZH8w7s7QbUO^5(v<1w3$EvClxq@@r##jjsnZ=d4Ln#oV_5ME`S$y8{y@pbLSg-1H1{NgGpTjml(PDK)>O=8ngiL?>30Lxb&(4@~a)OS_cwh>!a?MR`p|xK1W>U4p&NmG)RagK}i&hz9aUrs0}xqh<Qy#5S@U(}9wTpKcaSr_(<U%mi%^hDF!UVmKW7u^>^zTWp!&(NpL0H9jz1x%V*4kjxx2?qlZsK%RGSp{Hh1AJhbsyG#$6NqrN+*?>-D5Xoitm4Q35WqmtPR>k>r3M@J+dAh9zh}1hGrpdtM2BTKlqyq5*R4R)|`ruwt-*Z&oOs{PVS{V^FO!tZ@EJ?YTi?!?|yfP{|P`G#-x;msoSWqYqLb?;}21xRTn~Ck~JCp(nOLo$Liz4>6MB_iL?9_9f`G3a76K*;23VmaU`S|(y1yhV28Qp8ewzjN@mwt-VAY`L?LfE3A$JK18hGCjgc|4ZRx6w|o(t^u39I284qXLQWZiO==j@W7mf^jV3i(?7IiSM_t9d_s<#t$LD<LmfNTs*E9CG8D?>s+qUzz7<+5d<;5cYCMEBIM8<LdLTR85x!d<L+Gw*Q5O{dO$V<bs`~gnnh6Yo^!#J1h5hlcd|(7al<pmIroj2eUP!wA{4_dF3Jm&1j-J>UG|B?wOuwuVlHPwIr=V2IMT8OexZqr0H&)8$CB?;`_D#Iaz}<BwLEwztI(vVz$vNnB&SeHkO?S~4`pdj=0-asccqvX*IaH()Cglj&^@V;yb1gtH*UeCT8hXbWF{xkK*xxLG$Z?auEaq*9NVoO6FSvs^)4aDfj++T6GJ&Tk=66EACYME!KnUCc|@e5Z;|fg9Bg{;;UiiQkdQ?HWU=PK81Ib4%YXup1J|tpvHBV*w2Sg=r7T96I!TN-)IUTGMuzS1jOI{IqI(@UBDTvA3ezir5;iZE(eZ;aF<(fg=>{i0x0m+9hiynK3grOY<~Y(ovxjm?v+{a|WM+!~ds*MHX+>384bn4i<9k!Oe*=Mth@J+u?o*2|Q<&cNcfaNwq=<P~Xmbb^>{S^?!|DR)g&wQzY)tRggT9M>I`RAgC8YMNw_tBf#OZhfJe$MI*eF)OW}eo*ndWEMU8#*8;;3@d-stINOdCf$r8^rvpW(%#iaz%4p<9bN0l`Cyw@edNX086nt<yTCmp|Nl`{%+AYp9TaKX=zs^rWE}0orQ98Sf{uB6k)<JRcW~wBpjBz?D%YNaR9cV^DEv76>52Hr74AwZUIqn}{+&#3r5fQfg{p1HsDy>sXW2CVAAY3{|OG3?NKDbAz1;%VnwU^jS?x{?CcG0Vc%`(m?3%^^=TtqE;dsvO_&1tUujJxrF>@5?`?kw%UwXt3AOxX`&@d*H5S9=7CS0#ixS;x0whqtGcm5-yGwDF%&tb)N8(d2BNt3))jPku;~)u96jz*(Q7P{^416O2j2}(!y%-XFO;PbdfLM^FwCT^(1?>I5lfd}6ptBRJP$kREg~rBbkODULt^)P&)uw2TcTcW08EJKAff|x>wjfAHTmJREsed7ls0bgZpqQtj~y@85lGPe)yIO7KdF6=@h_j#;AXw2dlRdR&Ey$Q>!&$B8AdYsAV@kpI(zQ?UaX%Gt1y8wpPzph-Xouj8$r}nEe8q&j3ha2Vn`nuR~jpHU!zdMcZb^aEbpGnka|Zopag9&ByGo5V8);;bHvzlOXJDsWLV(%RI{=9{l&GL00BcXr&#kk&U&Snt0FdTWbHapA++vEgkry956k+uicPFE4x8CeRe<A(-^ir+*q%VIM6ndY{TjVK==(J#Eo1uA<=onov5Fd7FnaT<y{u!Y^Nd^I^Nt&e?{_VB(PjT0^4t2?tC<>5t*?C+ZYoYH*}kq0@%h;S(8ELoV{r|h=I%ExBSTFs!!Ch~H`gcKH*yTWb=Ee=Y#vn1D5o6tf{3?mF-6`4?!?c6pB4gJF|&89>^7{}#->=!Tg-|W8}D^cG#C#ooTfbYdt+%P56l=(C6!L<ZAwiGmGshTQ}LOcp9yjYlJ-n;j`GQY)bo%pIoiX{mOz#{2{AoW$9iT?8<Cr_9G23MVpO5doQM}{4C8B2Vi9F`dgz@~<X`9LVGfP?okMS}gPnVkKUI%?iju9Mg*D!vz-A;tQ+cKkVpsY-z8m#}tOWGOn}iqQAOqS7{I8wZdWce_ZupeqAf(3aE$u!6=n-b}7(rZEoPROXNx<Ecc13ORDj~-D<MPW5rg>5G+Wh+Bxm&h4>MH_+)I@{e9*)4cEy&YNwE@Y)M!}0ubS~2)d*Pt(95?(WsiIjw$*958w5Ath41es_yKo#blY8eBh55y=VV&hvX7D_X31{Pv7ciDVv@jiQkJ3B`HJ2_s89SRZOtSfpfl5T^_o|wCc){q=??m?u6p;Cc5Z%AF&j%UUw5s;xi9AOP5jjw-v#x!^?s<_aoG<NJXy^`t<@V6m+zaa8PqqxcEJvL*fkLrZ$Sl7BEEle9MJ!trJ&^#)!my97c!H#1c+#-*K|^1G{)uDzQli4YUiXG;u!>RgYa>PXmxl0TJXA4B(<eSK#b-@z3kRoze|8oEqF-Z#YFBm1u9-<g<17szz25{}!t>-^Dxa4ghR+t{>~}P?c`;9DnW9B4?raYCbXKZ--ev=vv9lvr%~94mgLBJ-(#E8qMMN~!EVSo)cOR5MkZq55%L1$>@TB`cEJUbzkc`4+2@WPL5S*MybA9z-w;b5+Cff#6e^0N@#1;`l@2}Q(tg9y_MCPKi)`OnooK0~1<vf}%vNEXJnkF8YYw|d1648l(x*3NCeLh%DulfQR`4%TZZcsOmUPk=34{80zBun7BRDJ_4$8|mzsSr~|aA9?Y7g;|TXk087!P7RRxECNEh(}MV+k*EXy_RDjXh|WHDu5k&<#wtqRN+xNE&QW&R0j>2%m84Mg#@UbeU`pXdNa7YNL~X}HC+WP_yT^X5cV}_lPcr6pQlo@^#p5`;>g>unpfa3bQWvp446USS*QRCxHPzU(zQlK2A)>coew5q#l``t3Iwg4ifm%KA?jC<>6<iQ>3c5bwe}tiRs9{Z1`8h?42Q&6I!qx^gUg2eF$w<iCe}g(4n9vHNdzdUtWIeGpa5Q-^QUT^KqKY%Lot5<K7EddNueo@wJhstrw+U#c_Jq4Kt{%aYIL=e`Os)7W=}Ucd-_0SKM6!8X1J+>iauwye>9@UBL)Q3F+HOL8f%75LUxegm(0N&4H%BN<|IA}tZi20{rlmG*)6-Qigf-AIVcZnyPZ52!C=$X%nGiQmqie{XT^H!TJT6pm4{QZ(l;{{?x@vhIix|fiPhb57Y3i8zDZX$iL^H%8n}&<6><kFm_9}I8x<qF$hRcXqh_$8Q`+JUuI~OQU<oI0RuhtGWhpNg`f7WEBu+QAFFrej$)X)BgHC*ZV9eSY^*PN@$-_`qoL~l#)UCA@t%PDk55q;282ve#`eX0{|1EfeMi`+6ZmR5;@*sQN^Y}3ESf_bxD=Qgl&t&U6I8qUpz;MKh4MiKKea!r=lC$&0*mu+lgbTHv!VZR^!L!F)a?f0qa-BuS9F{<d%Op*ZswF3Ja>uPpsFyb+lY&Q06W#h?7Tld}VT90J;q~2RWMQV54F<JIAdBVl93q%*kkbf)xPIMIY&})UNQU;K<ph<=R0f<i(6q;t<ODD3W2&5Jm`U+IS|wJo!|ol&R{DcxL7UJ3crGr$+GzmT4^nU}OloWxuRvQ!;`j6*yJ}S6J+rKjU4#X@V6*z0J7aC}DHR`pToJ_!FzXIBY}F59;v*Y;LYG2<Z#qB@8B5^0ng$6gEhs^}6d@d42^bG$PvOQV>y$BrFaZo(1Fb-5W0a%$`VawTJNpLnVmf)4^e!JDtyeqzb0>cYL#;6rc^nUkj-hJ0lEK1B7R9oXWT%kSA;vr37U`f2=7ba-z``z!^EtU!UPOKCP&(!NLYcTb$NNMR2wA*3=LSK!->ORBa2~vAL7aAz?=1j;>qrZhAUm1kFFAIS*cMDwBN)kFF6grc%!cC^uneLS0TclKPCi>jFsuav1{FN2dZkTx-$R8FCt6@2HZs*O99ZB$N>q>FZ!Sf{p8>75l(~7R%hjGQyZ|p=ne(v>^1a~`3@3uLS818H>e{9z9>pU^$}vLaQq+dn9eTUSLIlKeVmvfsFHM6XrShrAQtu7JSNyFa6Mj9)^90(*p<5HBcr!z&a!J;>pc72K9yGKbp$Q9r!Hdas%d|Z3*U@7|9RAkoI5>EOsakRYaGW1)9GUY6xG(%n1n*CcpJbnV5tar5lu<K^x8=dxuME);bjZDI#j8U1+YrcRB|NqZv{K7lh{ut6P?$J)WsfBc>Q(#R@mH+*)g3A)@uAV!kVXCgOmwFS$WsaUHT;V1Jp=a2PEIox<T*eM)KN=#mrl$Rj*S0gZg8^tsgQ@Fr08ZB1MahMF(TsVo=guK20)TC1iq|%KaJP#BCul*ETBZs>C}qN7e9~8)07ATaGuRF2Zpp)Nu8-UC(2ZcrSJd<Ot>Ce^TR97@Rktj*j`hZ;1a4EdP3Ft@g@C>5<q=GR0|>ln;4HhSk=VIgn~bQycKQ6`kGfSBE{H3gXGRlkYB|-i#W%0otVb$Xr=-1D+zm{T4G_(7Gc1BkHq1^+_5AZR9XKkF_i-1kLjKIh(JhKQUN<29K14)rS+c@oLO6$kBDYKfdF5-a>2(?#X8Zv$9aXQ&H7Ad{MFMjgli#3s2@qKC)@;QM$&USVkY4Rtbux>;8EY^pn)ZHwV#a`*rR;g7m-gASXo|Y`Ar#l8%DmYOC1N@ILz8x=~iA?!||u9NPYq##qoNE8>EEe{i=r~NuoOwtt(^vWzTV83%GfJOxKkg#nW*<MF1Jq``I5g&x9%a1DCkkaw5G*uN1UGjY^JHmZKfhw@=l5OerC_kCDFjW&Lh(kwM6sMy9&L76Y$&W6S~yn@!v&tnsj6!ssAKUg;9h%#X*SC<+YCgzA29QmLjGOAzp9N6U7nPw6zbyOr$rP+%H^`>`KqpQU&&Y4?;ikBdcu1Z5|0PlHiQbv7#)SAm`AODf!pRAYpH1_eG3KrfA;2`^iJ2U%!<407jpZ;AmDjWJ}Akz0)TF2k_|YolVP?}iay3bNk%BrWsD$MSKP`2}TDg0iQz#W^1-o*Row(4q$c@xfqch!nB00_?)H21v%2yEM6dsV9yfISrTXDh5F9K~9|LF-!d^HI{%#gtWxqyRxZ<@=2K#>n`C0M5{29F@pxSn=k7Autgtdn<}D5TWfX<eWBspFA9NZGpl>aOst+uEl9=mVt%HN73EiL$nBPddy1s;K*P&f`PIy%9~<$roS-@Uszvp_n&!mG(DUaD-!*PGhea`XY_v?$g9pI};ON;%m`C#olELV%Sn2QvTpc|in3)-i?4gKh`UoxjX<7x*C(zZRLJ)rz4FZEjNYP72-3+AxN-=xg)5=?>u4BkI=7O(qr|V(rZsaZAt;CokHY0-`5RP^IuGWmc)NAPrj!xr_6ZT-2Blga1P#wYWR69Mk6==626jWUxqY>XvdDyU8W5&~AlYfk(x|0VyY5`e|IWkhC9{yroLRtc-TpF3o#ciugb^p)AL#HxeT~2`Pk!QK4VB(n@C5FXv*Awt7pb`hpq;|1nn;_K|MT9Q&>l$7HD%T?VGjQ8QM|+<f(p&!O*0bW$0;dmu<g~8pTEQX8nu3iC(BEtUmPS(;6^wCbgZOpxs?zP_T2$W>m+?d`396TXay4m232Xwq?aNkIlnKU0e;U)DWV`rO^=nW9F%FtGvdmf}t^Keq^oY9YHqhaU-5GuatK640>3o9@@-f>}i^a{D2`?r^Hk5hrxo0mBvUI$JkBX_24tr!6G(FS4^_?(KL?y*^=%njE<)wr!8kf2Fm>No^Jrhn}7D26A{Z+7jzBMjNiSn+sp(_h}6oo?I5v~GCNkpXz<u50~8CT?Wn@8V#5Mj1tO(DW5qCzz^*oxB)Bk)afLdmp}Oswv!&0cJW+!Vn(P}=g>$N4ZW;z<=(9MBbqY(`q?w_HRmywKo%<UhvR8hO@qw+fEv4=J_-b}%fDuKnD>R<ll!t`CPNpe>g1@cL%#R&FECRq2KhrQ#TdiC<OU+?UTF{;haz6*{!yPXQ8BXW?=p2Y_3nKoljNLOdoV!wg%G01NxPzA(G6^qIi-oPfgyT!}}Rsg&}RMZPk1)XEY-fqdyEQKl=c&Z4^^-=z29$km+|<VkEt97j+2QF~U-EAiRV6sjb!ENy7BR<pI1#P46OI5$i&I*65htNBDd?)JvjveM-2<#BE(Qd=|;9K0Fldyda4J93weK8P7>7`eFprro=JDHCR6Hfy$(8;{bRe8$!Z6w**s+Q>~$>GLN%VSott1T`s+4`LL%YC8SEmR9_n#%tXPgJL^9{JUjL*v7_;hS&jgg1iMh#c?voumu<Habj}@Q7@IhoCB`pzfn5!(N>%fGqQK$3`2QM&sCV=6G&!Us(y=QsNxHkE78cRNAAOE&5@@)vc=o)^4c2m(}~{3{7<98#8NDLV}lmM1}MJ1aSAcw^GX|7!k(1kb3$SrcLsOxambygcq)knk>k<P+|(R(_h{U|vAqV&vqCzo<eQt+!n7kS`0tGgT>wjjY9f04R#ilIvnh+nWZHovGCvQKbTZXCkqn}LJzt#vJtgl>wu6|56ABj^SekBk4|yscV3Ag4V-&CkvmoAbjQb$M1L-%V#@o_0sTJDj>Nm6uPG<HgWU)G*1`KHsW^Vtd{?_efdsa}s#d50dd?;ybDc$<{N?-2<?e2g42Lr{cT_Pz2&2TZGBNnS_xG%~dv#e}#sDW~}C}c!+C*P~}%nz<|4r1W+)Z*ndoMRnQWN6a93F8d8Vnk6CWN3g*`;abSR&+Zs`-l$b?!+oZ%}31Z=OCnlo7EovFoM03;|`K073GyM0H)!?tZY5!;$tE7AQrLultv1NL$+fFvjz`TJ|(|PveS3#0B&D-HXt04EOL_h6+UR{ak9%aR49Z!DWblYRTaVAD%3w$++miS@FrCSBmL0E;ru|e8lH6zUPMj@?0&`07uQX?7n5a3(a%S2;pjNJ`MZ~1Hn+mgm!w8%^%es)xB0%s4aUWmI`-Hv0q{~aGp)lm%<AZ4N6vj{Wj(I1Eli!FJ~-Qwvc(6PX5ll~oO1>#4|$0!2yB5<Tm}ci<W*@U1WEl!poO>%w4O@v_;H|bLCv%mUf(sXb?(-MdX;8Y+<~umEXY_H{*Q{Z*wQ%S>5C&2lbyR0WP@=ckF&#+F%5=_t@%)!Z<{ZJRw-TR=RZqLhh<N&!k51%To}g=ara#x!i1@RLMgtN*y<Ab)lp57S8r(-PaA38T>8V<3k2#onr+~OK=XN{OwrCxXP3RfYNuJ&5Ht}L3LYt$QLBxfxoKQsKrGp^0T)PosBOC6zV56t*rTdOxmu;wpTihqyAszrMEgNd)O39NFg3O8gL6@(5@~*Z+9M1*^$-q|n@VSlGlU)vI81wSmv|I@-tnj!dT=(oI<t6L6>-xSv3CJ~-8HazT>?h48o|jRsm5UQki&ZA#<j{B;V67PoCn{J8=R0hr)(GLUP+(<?f!^-MNGkNTcx@kbj?SBY4Cs4#DpY%1S(vAa1KMtn?XHY0Nx8>M_^TbyLk~m``#`O*$!c=7UJ{hP?DW;gaS}ZOgQ94zBj-Chgyfj5_jo<9yK>MXJ>C&eL#i?ZTd&YTPA|ccqAY3jCVzj#$fQWqRH9DKqQrN-Afa|J&aM1n1FM6Ix@9{iaIq|j!x{uKKG8c9a-Z+Ovz0e$$01hx2xQxXkh^~g>L4pNlOKhDqcmsIw-n3Ho6p_Ny?)%D%vaudm@^~T3OGn3=LH5S^1&3<;Jjji%1Qs3RlL0>d(;r890^Ig{w?PaHF<xmSjZjjVtS#S7?{i$9r~mEl}M;U4^#_S_{F|L`lap)W9lB1ni!kI~Fu_eG;+Y;w^0Ui<}o^-WW!Hz7-<1ANN*`*s&}(o;PBFes}34#5Gy1WiPv%4qb~=>R<>8^sSb`w=!+U0ln=WBiu1kzdu5{;1~e;;j!9V5wFQ&NAZ;d(DV$L!B6D_e*J0=RBZ-iTE%K)7H;QzHS9|clmzjE$~Mxj5K*}~y*$j6w0<`3IYKFCN~JOC=T`#khjC<k_JiF4cc*%pe}l|PbVI{)?eC>XBNtl)9+-~Wer{-Nt6e>Db<rT`KlPDXa2p^oxJHbNLh*Nb%OK=>#`*M1a7QZTXsRBa?WqnoF&en+3O>jPJdEWD#V55Ez<kdg!<a&#CRsC&#$v=P%(4w~TuLM)E90#Hbn7>}!18btmytW|JEuIj1wS^*D}R%D&FlX1Qbd~>^3pDIhz|zi>Sn9;75uWCpn)fh*Q$Q;)^el>q|s${;21hqHrEtW4Pq=#x^)_x+g;aR3SHw><mJ2WypE?I*pRwOF9H7>rcO{4Jiu6Z^gTwkags<#_;wGIu9z=LLkr>C^J~M+?QG)bDe_05My_!fbUOKtmtsAY^LmNBH3rLs%|_wKYRxnFiWq1_O-pZ-(OE&lWj7~78{LD*T@`m0E#Z8)c5=s>{(I`{a(i_~MZ_M6Kc4hZZ&oTEu@fclI!jV159@6kdw!dFn=3-)eL>LNC?hiDzoSA@mhTObh5m7dMJ=F3F_#63UzYBvil*tera=(5ozT>5+mnAu>I!!MJ<7<pI^CD|Se5a%%8izTz^DH|&p<#Vn5agH=i4MJlmJhSKfv(Q2)3%kS~pfWZ|wTKgHBzYb?bs;#Qw+z%n+i8E?i4!kWC;=wRIYlgu-dFS!5bK*!*PS8Rza`G<34Vb4y<s+8vKDiS+Q}gv&y`JCDj!X|&BA4ySRP3Y`-|*)bUlRA_}Z!cfvzru#4f(Ev83&Y%`OJVYvJ-@S<PHq-OT%3y_#q=3I+;xUASF9RvS%RK>*LEby!!lf0dJ3xO)Zu{pfX=qr?NHz~>AI(@>l9210f!rC`3cnrMV<EFvezj9-l7~8Fx*dSfMzzx#vEuZ8Gq`G5ZQr{Tuw_4O(f037pVy0&h)QZ9m{PnQz+AE~7wOGq+VRcRIZx=GX<4tsUB-Mz%9{#;$WKN141hD2Gnm@F9+5Av+Q~1+3LXf&A0g2#vZ7B8Qcq&RZ2&oH0d5s6hg%CCT742wNQ$*suw!=sB?174|LWpi=lgTWnB$`c8>wjOJljNcUYk9LeHRxhsVJhQ>P_b)Q0u~<RYGbId?}~gqq*$~7IVDEQ8-I-kq^RR4z)Q+HxQUE*4WTIV+Db*>cIg)I9E<mQ1ZUaB!K2{&O};~S3YRS&H~{S^*S5VqPAcc4*cPnu8pWc4}e5q2&xw-1@}1qYtxTUJG@}k2{m0(V}4Zz+Q5YXn@f|?$d?6KJ=Nx#Vx2MaEVCzAruJrJJ_beUg<lt;@Rhn7k1~c>5}7C->2nN}o=SV%{+r2TA*#3U!oLTZhn!+Y<0nHp2*duib!9Ly2s!WQorjzZ>r}a$qdV3`tFssnk4rzN8*3#D$7$A@`pE5_LXO~z8RhL7G2&HYN&qk*F~~XzbJ{`<LLpjc&&wuKD`Z3S+7^(2YD+X27&&KT4E$#h*3hoyd_vVr19V*2KnMo$1l!Sc+ppbl-21rWf(#I8+G5=IB3{X>MEQjsUMvDcHdSSY8yo{z#o0-Bak|sZ9)e!-`8z-zs`7Rq@n>k!qgI(E?ZpE2@Fjlc923atM{HoUmL|vgTXBY4w=3l0Ll_TY*VU7efUR3kMk{W`$GDUm@Ryb(R<!E$VU8SeyOXGhN2LMEz)&h%%6*V7gEm6~yg@CXoVM!XLAq-#^~H+yakIrfar%4c#kFn0`#|45(G-J8<g7LK0lFtlKE@^iS0Q=~Cp~XN+qAZ}EszY^oV&S|>cPIB3c{xOkjV=Bjd%$<b8vd)tO3I=3gAdvuZI`u<TBERtm!G0+s1)cQ;QaXLr^BH2Rvn3JiD)a&y41;J%HyS={+@lZv~7pbcXXd;1cMCp5VoHIWWI5>0o0a7f#r`UmwCGD;Nk&;X$yo#@#86It>0!ZJIv;Y3q;5-TGINivh%*akSn*m8K(<6w-j!c$NnZxV~p2Vyz)vQ|Ppq`vL8!tgLmOod%$Wps-IA`m>Y73>NKS1z}%Q_ySjiezv5`_Nt7j^g)}{`xGi$mlY8Z6xDGjtsEv>7}Z1Tu494Hno1{+<>BF!NY9~hB5>l=BFD_iLME2%?qj$}GjI}X2PgQpkr7NIky{uk2Df8<dHR0rQ>;V1ki#rE>Xr~x3Y}kATx6V5DGN+m-cZQih6uOeXk>E@i@z?@VLF7i_bIy(PH<2groH^2!?3AuDo1>Bn7S)a&l<*LlfN}6tdL!)fDDAm@ay4^J1lV$-sqVH3q2e<9q@)VVx3I;;kD&}@|v>7bP7wQG0vCMPM3%38A6d04K-|)SU85U>(_YM>RTP{k3NBgpwvqypiR$5<?=(SEP-0r)27>UPMnKfj_Pifie&(t)ZaXF;l@O2s~@l%rTxnE%Cq=|ly0DQ%~c1%A3yAALj>9WxK5FPbg!TY@a$N>3Ky>Nw1rE4`;wAluJjdZyDdt*ZQRu%hwUseiaQ*lcNFA151)R}?DI0q(1rXFx>e5&Cg|O>h3%Ck6N(9&tn)x(0@ZENk27o}1H)*WY%4$xyWq+|6bTf?AJ8wXcKm!*fnWvNHSp$B;N$NUOv{FCTpu2xfw>TCtrjA{B#tC4r5-!{RirJ?=b4Sd|4A+YD~_GSpuQXAn%=S$4+8UM_;7WfUj4$MHPi^+CvC0|_6ZLt*<1ae;&yMP9WK->9cLlr_{JmMEVz9LkUNm3=buu$1NC&F-@KID%^8V6mhfTGFqV><;kID3bliyh-`U<6l24&f$ts+kWi|k2H|zYv<a)UpyApgAoUT}o#pI_48Nx~fpjI@4+1t9)&TbBAU}*UPO(YFmrvo@5&K)TC{og>)cPgl$)^esl%6WbdLd0{ewVtpIyg?YlkP}67v4A7>@*<yPSQUeocqgbZE5|G-iWptO%$v7HK|pdUb#!ngi(gy`y18s+84FSgMtts=>@m3MjO>1J-GFg1m3|S-F>6|TPgW0o9PSe)4*h5j{87rgfy5fnt^5Xg($DG^oJ)UMEzJWH2~&;oM-(rhJE_rT%QOH5iGsEf=pP5p99<rJ>i4F@VECkQMhkr~Gx4=1BhMX(6bC(-m*DbqtUZv@oCJpg<{Gm#NGhc{OMu<{?Hz0KtP2Ij+@Qe~=N{5Ba>0xhs?tdl!ksFXR_Qo%=FAcHqHck@Rp(YnJs!HLfH{i6&n;;B;lFarfJyMBCfYwxCZKicLj*1%_*pIjfP3prFs@Q>Qb$4T$p8Zj2deZOVAyHItkQjj;$`?moY&u0{eXW&uj~`Q;>z?$0iuI@>9C{kG5U@1qGK!AqxXSqCOoB)rS=-VZ&NrUU?3*}+QMdw$wS}V>IN6ooDu@(Mo~12SOX^35F*eXhu#287L1@GmcAf@Qd&lZ?#Kg2wjh-i(pL)57Ay8qD?3U{pKMGlhjnb{6PDpfkmgXl5osQRPA!SvE1^WqpRk+1MxO_tOEWmdw>N|Ro5&8Z+sJ8bqr)&!YJcVM<zi#=n+>;#R)XXeqCC~=N<==gR54FtO1^|0{njYwK9HdqDwJgicF)W0`?)B=cNLkP(Fqs305663x9lk_c9xO9={fWqZYC-h^SK%~zJAhlJp-Uf<AdUU8y};PDfWQ8qOCZX)Woe47*2ntuRR2>*<2tV6SMXc2oiZEE?(Q(_O^Y{j{CKMgQ>v6x6r3cY?9lGQSYP#J=D-1u$ye}?Xk>QU0WKyraO1UXUf3c4(2+l7h71dD8*Bu<Y!INfGU9+*&61zUMuaV0q(1x#PzqdT#O%ejoKeIKUZq_fRQCtxw00aIPGf^S&6uIctM<djD8p21_AenZifWD$D8xq+=GnS43hO47XfqRfTPA_B_(=+LeMTd-FZQQn8;xBA%+_E%R>yTN6%XXX~0Jy1I4~^b{CZPp15NZ{&4fbi6kZsvto92IGG`GIM=JhR;R&OSpz)=+b+9vH;G+&d>64EaRty=91|#R!@)<>N-Hz>eKd$)z+_@MK2#O+E{$$bLYtb{*PKXj&l*s2UrKnO5K%hjlZRxQ%i$P;5YKvnHPs6xl+9q-j+ZpVP|SDugSYc~;8o4)s0Wgbb@=P#ZZK65!y_AvvQ|08JWZwwL@aYN`|#DulV4nCW&xDgU`v_|$@Ub4sR7%>22|K=#RV$yZHfoJih2SAVcyY+QRMMcxK+@`6AD$<RV(H3Rx?w$kJ+g(W&EVMQNWe&u8^qc869Yxe{pIcEd0bxNw;DRehG%m!A^jmc>6bIKo9Q4x1Mf@DFCjD!8ESEnq^wTC+@YJ7;Wyr4PU+~K*)slF|knzh+rGHp1@oq9VD(c0?D|Mi-U!m=nxE++Qr%F8^3-_wtuV+PdfrO2N>`XyLOv53uK=u2$m+V=O!!-I%BKF-Q6m|B#DmSrNk7KBfbDYNL%V!^0hAn1*ETJuc#7}$fae_XUS(LWpax2ZC^7Kr70+dULg02BA8yoZ5LUAzxd3&W|Xu@(cA!g=XnQn<SZJAtQ6m^{LO;Qpp)bC^dTtBOl#Y#e+dVi2+P$*e#;$3lpIxD$qBqZ+qub2KijGdxvJG>XhOm}0fdG(>Eg6Ij(PY7sn8Utzmmx<)-8^Nw@HJGmC=I9#RR62JchGxF{y}CWud#-2Xt6hvdqEM^sgsy6RaR{1_pr%xs;<O&zn>et?P`?E^RupE@7n+#<0vCB4ui=8ocAeK&jKe?5EZr)lT_aaIFa)|JI}gCtvNeAV)?)ir0w?)J$bl@3kbm>L%%kGL^CKi!KbmxgkzyBOxOqev6^KEdv&I*NvJm0;^-@mR?HE4mZ5>PosWc8CEQc6R1y=b-(;%M8ZGd@khpzBt3qyB0U(PMPtGg10PuU`?;nqA`MxS*leyf10=<86i`Cx-Iv)SN6Drrg8A#cU0tg)jB<TeFoIcQ*2-qlI&w3<ohIovOv-~X4ceYiB&x+S@r`0!cPH9;#W&5Bh%*zdM;4HIlrW*wG1`UFS_e>>MK|48>=JfDYox7fLy8{Ur-HRgjDtcq?mLsf#-podMV{u0^gpq6Pf%Mat%y5<Q+{G-{h*S;fY5H=6xnYK%{nYYlNM4ts59NblcD&!%V<B#G16ch;7se#?^-VC@3Du2IQL@Pb7W}p>l#N0nvg*|Laf8JW9-7LEG2HZqSU96_~D^q9}(kC@fJBl*GN@)Ua#&=dA`*$!ay86|2bjL59IQ2bC_+Mqp--n2Y`$RAz42LGwP)0pot|97hTSc5fMwT#gR-E1@FB$D!qvWkys=pZ%ncwm-4FX`HXA|0YP?#hr`f=vV%83X*8MS#{4;+;E0_pb)|(y<Y%#OBpo5NEl-07)A~OE@O=W&%^yD}e=lkT?~pQ<OM!b546kZ!0)CH~Dho$!ls>xuo~`n^qLPg}NkK$G!8j!fI)AbPu7%~xMK$xB;$`3S6C!K@%~S097%`zSv<@i{xBUfj0w5pEz<@WmngaeuNhgIrM{wP9R1kPBZf(iePyQ0v3W#KojJ>NQxoG-nWnnY2uq7<K2y+3}G~1zDpZ2GUCykfD$AEb)NO=#;rgCh|U7`)1petuDL$xSdWc&vA*&R&n6jNw7tKx9FT8=E(va)g*vbii&XBV{Qnqi@ALcs0IiITtDgR~%vfn1T=z!;U2F}~|8!w;XcJ$RM)2QJQ;^@$#@F=ZlF@(?uo;n5Of?NsJUlE&h!{$KDYX*yrIO@F|pSDsMcus9#wX`TS40D~)P1HLq0HyT<2sL*!%U$yt_5TaihM*x({Rv`_PR?R9Cqla1_CQ>hgWP(jsCM*0PC0^qfw;LP0rd#M%&hSId@VEuI7-!DXwQg18q6p50^OYuq0ln#B!=a&D78Lr_M%0o5CF$W_(r|5N8fGI1TeoZK<lN%OV+}Ja-`n6cFWE?{l`!?njyFMb`<d^|-rA(_9lEh)eSHGLNw8-(w;TLuT?_|o*H!u4s{8?PF!VI4YKBN)n}GTxC72vyLj$v6cXWvM`-QA8TSJB4*1~IOa)lLvuE_1V&3+Oxw$YMmPOr{Ij~J>{$J|Qm76XO%RJTq7^1$Sd1Z&;g;9;ujQ}0JW*BLA#I_j^_^!jch-R%YN(kYxtNDs*f^t)-ot<=EOPq@uM&~=t%59V(rwk@pB3Jc!>o<eA(GZ<cS?VsBFxbPS~g0-}mWm(~f#&_>}svNIqGfd;omjb=5sq`9sLc5LzswfgWb<Z%67DEaL2~%C>?8m4<m(nLriOaTALNKJ}+NvsiC4RD{z(Xj)-IafJ#S+eGOHX~H((HUff_?l?*b~-vmArj@fcwAFA>VGpQqnKIJi@?c6P%BIaX!;|N-=C(Z%lVbjG@1c5U%~2f$`;x$@2|CsoVTCTm&Q5vDv%NYxbq@c1BMr{fc(OnbA`J;Yod9PWGqWNCHefpgE%Qe9uQ0CGhK)mB&^e$CQd_bjp2TmhrD5?}iX4Xt58Q!nUA%Esw{J7KPPt=lVXc%M<B(tEqznrv&5i>p-dkuQ(ax+F+yjsO+Lm8>Aq~3T0g|_w6jLhV)hzv0Vl;J*rPSIWRJ+Qv@K(B&3e2N*-2~nA!Q$y<iWfB8cG96!`B4{9}P>k!;|XTkn0O7ic)wS)5Re#gk@ODXKS^)t(E&gF&l)c&#)V&IsC_(RxFwc-?p+^NWN|MWm9tvP8Lt5a*F3nceIlPwR^v$vpLuP!X>AAtVft>67|kQSssCk?WqUIy1JY%UXz%4E=((rt(gjwnpURh|U0+X{1!v1c6!broBiV6g%ZT!kn2IbRpXBkG5_6Z(DDVCrJF3`%+xJNfRGx(A8d`z_!Xxm3y|7z~n4shs1o8rkZ8C_mS5(>Y410pd9xz4+?I32jA($%@G&4{zgbe%>8ma`bNTjAOx7sCxb2Q&li1jM#VY@*@PEQ*<H7}n-E#I1F%4F=CP^~h{a)~sOC&C^q8i2ZAZ7xg^?khAg5FkbLx|b{}kY?K9HOMi5DMmnH-0J`h;|aKZ)PC3D9l^L<ofZ%&EQvHPTUJ!G(`)cRchsZXmS0`3XMmtLCxi__KjNV8WbLJFn0-mMNI?Y3oxfA=;1vp$iGYDky!=0REHGY0l@AkUM@sMjBAj3nO6=vP12vxd^dI!4l3+X3#68mD(#2T`WUl#(*o7m&y+0k{VQH(Fd~gcub4w4^Uj-6HBY(6X6=I09YTV=sKCD<q?+NaV`>MDS&91YxGlZDZhq(%M?J!v+8NHkr^4hwH07MI))KzrB81DH8&iypt5evj46J&ZAmPpfyigdxu)!iVLute2@^<?yTn!|;W4N!cC^RA5~*3Cgz=7N!=U_H8exN)H8EmHvP2-&&<Bgz&Eau2npO_dQGy|z9T^B`#(1VT@;M)XUZ0<dcc3jc*)h|kc<Jvyl8LRbo#6kf+1vj*RC}2PDqD0^=Gsa6bK@pA3Hf0+B_;CALpTCsu?*of-V6@OXYAB8*Xe~nf@dZmg-n5>R<EDcDTN5PWioy(p{U5-<JnGIe(t;nRiEF`Kf8_MaiBJ<%^s7>zPrMxAlQFy3A{H)DX7GL7AF+Zd^<uj>!@<L*Z4WzY|zy*pKYNqN6g6~2_IPPTCo@AZfP8e-Q{F!|K66tp&gF=3zF}=^zFWBn0XMH6_tejN2S6#2)WG|0=8Kt+k(jy_{N8n1k^c1>CdED2Ya(JMUBTpd(q@4!C)l!k}N!v;S}0?{^+`Uk!5C8V}oH`h^SdJf6A0TF0g`@e|a}0EKfK_eu%wY17RkVL{sm*n6x$WU(6~(Zq?^YEE0-E!n4*h>;RLD-H!(zQTFTLAwyIisWQ+*)|Z_`wBBUM3k=2$)>wbSh94nD;SUm3nsK05wmb|GQ(0h?Xlw&tZ9&PF+zVB53_%%G;6_4RsPTn|5Pz@I!z2s{Rqe<Qx?eOT(PPp&Slf|j8J}<o4dx`aXsr_8r0^CWI_s5%4!Pz_qrE|Bbqm|Zj6~qMu?b<A+X+6w2U*ig%t*CkD$4V2aBV(_*1^{P36(>7GU7v^tzAtoTiAa*fdAg9l<dQ=z<%&6cVP{D5%0YEs6ywXg}G1R89p?*R()wTis6!Wi|;&I;{-bo8E&Qgbgvn`BwQzhj0wdRKtOl<b6J+KetYR5Y_1XM8cAQ^#S?;4Wt3Qgfv3sG-zggY>e967QR-X_lxM)CTXq6QPHI_|^L01TtcnxLI5+4ZH=$uC$x!RP#gjv@Ij~?CC{udlahq<$X+3@lFmMoXrKI*EAz}t#6`igX1b43($>B&F8L#ik%kmKY8pAj$AJEe$SVEdBoBBM@==n{z!vFy{aG;jD{DzW14=@6n%8bh5(Sx2Me1oin>ekSO8<>S-0smefRSsQ2Qga_1mYYsk3P2D@!lBS%Ct!n#fyyAO^p9a*G?x=;J&3iUi83Yor9iV<IZ1RLnd~t0<<oflAvW(vFC7;9Xm-~wIkNRts@y<tw}vdx{6K|TEP{1X9$4-fFMcEgEm~8UvU>&o-R9ur9vHm-a6fJPX<1O^6oa?%LkU(A)h9wK_MgY1&lQ#4+Fbk+%SCzDH)(sb@agdvgsGsg$LGP1lHy=3aHonoFAhs2X}CJ-Q?2+2`a`*u2WCUcDe-Mws}}xAL7Ka28!fN<tz>kvgnBFcEC$Fk`{v|P2*dieH2k{+;G4@$(42QBU-4p>pi+H;O#r&V>U$5X>aRT(YU`a2Mt!NF<BX^_%8H<sy$P|}%&1|m=0v$|M?BHcE)+ye;f5|_bGkKqjO=`7Ea<h8&>;gcmgnP$2b>R}=$~Hvc&c~sm0dC^$~dbcHwuhro^>SO&(xGC!@6(rfouvT5f&WJLU3YC-rfRFVqgAXkNLsUD!-nQJZ7LdyDQ)w6UYVfQICvIV;FaiLvzr9FcEbON6Z=gnDgzrkVtVPfXiRu_iq-+4z-yLy^us4rJj|QfJqub3%>nyExf}-YPhzh-qW~g@C%7BcGE2Eh4wTiBht~^mkbrtZquI2QP{iLX40Tr%t|odGMe!Lf&h*j$oH6HGVcWxQ-~C`4MnFGAgiK2`~ZA!yF?r@$S_*X<^S)zO2wgW!x`_6GOy<6DLTJx8a*?f&Z1;fAL~h+#%hEg89gBIsa#f`u!~f~0BEdqrR~KF$-f^7{P5=OLG3fZb<by(oI=V!JtX#|epFQ6mQ7&-pP0?+M8sOagMV#RPLie5#09IzIOBEiZXo~>%VonF__r7bvg)2uIsWi6fCCyG=D&*nCT~p)a*ju*bZzDcY+RRlw*4N+sqIe^fjV*%#jybl>nq@0Rs;@FZst7^-<<iyP*q0Qd2t^i{t7v*>7yqPLF4|H0~1?!U?~HX9Rk|v+$bx+DoY#lZ#M%}L+Sr}YN*_@%WG50>E31-(UOp)B;3gCnJlZTD2h&^=s<A-ssgG4d6~E{0;P>r5`fB;RmzcwS?P2n96AmWgwl7C9P1<iwJ{n|CoAx^V{fmJy}brKK_MUi-nsqt{eE`u!RKH%_4RI!-NAQ-+t59Cr~41CJNVr`yV+a1X4ZD0FK_$%YybV#5C_|j^?G}I>hJsgaQ9cAe>>fC?HY9N?VOn|duxt8$m`$Wy62v~X0BU%Zu_w_Z3mN`I<r3QR^9jZ8{{oBm#c4`=5{mHBy{eqX_EQbyOehpQT8$2R)Xj}Ktw!j2BYwCAuf0<s+^$~UOrD}c2pEu`&M~#r7|fulNlW(9g>iV0tT{-D~rs&n1{*mxX|<|u)^w!$-#%hYAj<jqX1KErZlBdh-ze7LL!l<2L#Lwm7U);|L(VYfMNqdf(8T+8~pG2e!us2hK~8$!EFBa6tcT)?-{oJf9^3*P|1hMCsi=bv3!tWO^Eu0<pQjRfv{OK;>`MyR9zsCOtW=t<#Jx7<Poa!1rL}PL{{Xpxiw8&T|K5Xj$UIpqNjV6{x~qpGIQnsTA9nKlS-mS1_#Cg2S&p+ni(VV9MRVbZ2#Wc_4|8tVBk_EjMD%R0MwD$jF=md1o`$5J_m+Pp|gAqKDTj)_FM_HJAU}uw$*nKy1(D%?;AsR?=dt#hh2m2oinudx;cd14XwFjPQbl~-3|6@j??h{*+)sq5<fIHu8@z+2}R^FqNs|h=uAeKYr#p%1<HvAZzi53YeEM)Kn+VpgRx7+B?Gi2ONax}G_}6RNEscFG-Vje9^~NQK$IR3sM2UEUMp9gbd2oE2@^%xSV5_3eMYg0qY?-a!b0^~RjVz9Nl3p;R8?zqEa{5Mv=l2Z>rzp|!C9q@uoEXlOPn;47s<$|WF<M_VoF}jN|Q{4prTLXRaJ>DsWMHCZ6qaTd3b1gc*KRV8ckFvl}ecip##*E1Qat<9xgP@BPR<h<sy|(ER4pe3kMGKU>+;39PcFvtVC20D4-G@7&a<$U=|_4Bw-naa6qOK5f4R2goPDit-PpC-jJ<>5)a$35fb+LVWc9WLP0t@2U?GCaH_=%pNxY{<Bv}|NQejv7OS-^ij?5Fg65l@cot4W+S;y5v<HFoLoL+0zuDj8)t-RN+gzP<-U#>R&+B+O&V7GC9=L5ouW3K;R>A6<H@j}&H1DoAZX64XcL|MHecWxc0aX>O)<s+G=bQR#+gx{_)2t*FPrPmH3LY*5z1G(bUBWr!Y}~CAeRDYM?i=rZ!>3!X<86!0<y9nN*jStQMl|=zzis2dUJj?Rl5Fq`!S%2cxi>fH&Up_thVER#@i%OqayXp4fLhhO`&wUHSXeYzG^jGS1cjw_`}3$L1Ye(Z;<e+=X6kf05uFOpsz2z7T)Vezf8FkaT3J^&4n#;eFtB`EP*}DVv<^=!)K>@!i?;^lP((yj5Gc@@n2?CzOhiC%ItnHtI1&jg3Q@7Zz=O)fL`Oip@~4EuEd$X{NvFa)vlbpaIpQ!K;7}LRB@%!jDYIw^g)-u3g)}Nij}WP`!XhKm4@8biM9|PsfWo4oVj&1@P*7|n9zY8|Du@$^1S)l8k`i2?q<G@O$wkH#kEp8Hx6kprJJ`Aar-DNNbzRd}_}E>RwJH0z=A6IHMu&4*$O_wQu;I5dB#>Ze77%X_toBCtF?1Xp+7zL!5;^M)Z^2|~>|kJeyxD%J*kpS2C8Gj>i^V7u3>K@vELiptT1UaKPnxjL<+A`}SU@BkIu4z@NOT<X(vfgbp;$%dA|k>vFatIkgjiNs1xQAaic(w{p*q;Vy0(0f`D0JNd7Y`dn3Njh$ULUxvldZQqI+yPn_IS<-po3AA%iM0FTc?Z|9cG#)30vBb4~*TWKjN5$wS*-eg=>dhLz>1$plGQD^r7Uff3`yVLv=EMHt7#A;Ls5qDU!nl-5$sBqYToA|irW8VWNpP-tObTwJ6_azdO&0y;R>0RbW_tBz1Cg_s@0&&Xjk8b#8`gPEADsAMVOKW?Q7Az4#v)|f^``4}g&#yCdH&t_RwnZ-J}e7kg7(D<Q|@z_>XRXt0unxhspGMX!@7c>>~@M!K)wm=^Yvk{F7Kmf71N-0mXR!W&27Q%!kIygo?r06MK3UrW^O1dGiQpdV{lvqkDAR!fykb>yY%Qjk8PAmC|DxbBQ6qFMXYXAc&DVc(Tk|-zago4DQxvsV&9T{iQqKnm)WtOXZ+9ibIw-%?q<uVoiiclC0H(L-b3PLKdc(ZBc)0yegFfpuHsYcDr&>~SVfI>(>F1g9+Bp*UOe7vZDAW18hr(x*SDqNBoMzfxZB#ubZIAfFfDNu2tK^7ONDY964jM>7_M!V%C3vp$&5@Msth8d^Fv20$CL+)Sbmbo4FgZoC-NC^W*vz!^}Ma2whBuTjzLpdl8<`E+^(a3lhK_PjZpXuMa=#=4H$yLcJB!+}o-imbJnihjn$H@jITf>(M<pE_yNdKinw#>HIS#GMzXLtV8ruH~hr|B}0^ygY{SK~I5S@{_fkBAvhk9W1?)ny%Vb!I_xp+I>syO7x^OvWh`ssviitEy5BCulg;7Y3Xx7^O5F6mPXwV>CE(1so@#Tw!hRU32fjbx`?jYf#&LziPkZ_ibOtkKyC@T(9>weP)=hoolZ-H^{Knaclaz_31i$ZHKM@`#q?yDJyK~zVEUAw|?9WxplX{|MqVA*_-?O!PfonTld-NzruDJ_^sEyD!1;k$L;)f-T5nf*WCYW<!(>kYlCjNsngf03!C$N-cCfiuDYHm1t+BL___VLhT7l$ntppLbl$$u-}QMRx4*X!zg@R|=-Rh`uDg9--#t`s?^`$L+IwC19QH1+LI@$;e-JudhyAb5DOBg2-R?TJZ&}}4Ww`o~<;&N9$I!c<#{)egQ4_Jq-}8Y_9fjj%(I@nw=K4UP?#<u(wbrbyJ@}k?{S(6ff84ye{kb)F_Fms@=NvwFYkuF%-P_#Qz1#agZBGAjGvv2Vo1MG!e*flPyVqTIb%i3&>b_6s!#AX%x3MGH8Yehrl6J{SQY!IqoP?TFxUVC1+A6V9Y3`qUNaDJ^$IS4(|8}kpUk9>|i;}zhm_|iOR*jpIkbhHhos&>mS#jvh<+fJ#$?x34W!i6@+wX_U+W%wc+JldsZF37@qZgF&0OmqLF?K0sTuFVR|K!-OgREC-DL118X|gsQiIta&1!j>Z@8vcd2sIilDt<uB(oiuoC757FE?8uf1QXUw7LyTG(hiLlDr$_Tj}H&YSEeay0Qe}0R!7G8;fW(8j|s(cpot))B27R@8jMJcq6tJ)Dw(iYLLj-;gN_kWwkLGJvCUvGjF>K{gjLI|4iNwZ00IExVHhAB5r{-Gi8v3lJncS2V~Y{U&x4}~EfkRfCB#9PK?nf@2+RP%U;+dLrd<RKw-k_iZ%_0QIC06^q$B_tFM+BRfalEM83Bvimdy(ZJaG{`;%oq|x;H2Y0QR*1f#U?s7IAWVYEDWG^89lgp7S8lIm$H6|5uez_)KvhETS}c=NT}%?xdYjz6I<Rj%m{GZ8p$y#?Syxki{yboBx!_fT4C27St-f{Ja-CZNWQgO*C|;GGK!LQ~Pvh!_-FLi^M7#1jIm30&spiT+Y9A$We#%dZQYYXwCnsNdE@%g2Rp;INce7hW%d%{X^{!j0HS`ttdkPATkS%Jp)MWMo&<I-^Zod?DMK}t`B2pX%0vXMXGuj|9^N|YVS0RoN(GG{oVUwsh>gqp$!)rORunOQ=WEz?_ABKK5(WDcW1O*^(v+3#)&_|NzGmi4Q(Wsczx4p#*^^ma@xe9Xcch`C8E*Yk?{T=nfZ*@@AhQs5h$=YW<@hnqj?#=-3&h@OY2y^$Rrf!h@sTJUK6C7@fl{=6OVM6v=z;bzD*?Ne}YE~W7Dz2ty;0Q)s6;1(=#TNYg+3SUzE_h<?#{>;BmH(MAB^AMei8Gx@tB2;|->?Or}Y*{0<EUe+c}Xil!%dizj!PY8w73wJ7nzB{q+OZ1LKJrQT|r>XZOV046Yu^e-rKn*c(2rnjRcVWkMN5pAL4nl@Q8fa8)xWE_Or@O}1dko3r&k^pwx5H5t39q#jIL?WbcC3@eL<r_b@|F7}j0u1ZJTHd4Yvx7sZlurkHJsiyR2CGvw>?DAr;Gy?M85KF;^KYd$hr6ql$cyO?L|U5I(BfZ+XOG@vnXfeoeYNlzY9Jk{K1g({&L}cd#%Y1Zk-{;1dVX*%6n@E!N0-Tq;wb_bKQsJ1h5JfwVs&Pof!+gyHOJyc;TyW@h=TE!lDI@EA3!mxacv)ZcYq_>T}Os8<AH_D6m)mb13a|E2^L%;%_K?DKk#W5_Yuj)LrV1HmZHq%aqK{N^q2eIP=uilCRLHGb{;5ES&coyK!=T1z5taNzsR~Z3pa2Oy1Yl3DTy36k^|_ZiOvtTFU83H%#xYZ?FAzu?;V)Q40o$xr+kvP>B>=nVa1;OI6>k<o-}^dso`GiuNUMm>;wL-<q)fnw|UP**;s$mmboAoH>Nnk(O$dOlhRXCh{yPUO`#A*iqVGiM-bt|$YNjytz_k3qT~oyat-ALqot5Q*PN4J(h6b%;zJG5gadH5J|!6j1hDcp-<YVG08B88QinlEFB{^&fKHG*Wbr!$)du$-t5NFaMZij_R&yAL@XBGukdE0=BT1!G6`5`Bs!xhezW=DT&ih==b6R+4DWkGVdTTdWdmDa*l_*@9ESjJAjE!+b@j5qbW?WY9<ZRibqw-h}@z8V^ns?HTcMaPG*gyi7gHy^0W<lC7{S_qNlbcn7RBT-y(+AIUh$LPO+ec3RmHW~SQ;USqkcbXwN)-l1c7>!+OR4qw+mqCU2qmZbol+{Wj7MS~Y|WvJn6g03>D<K-n?WNToa+?)kC*z7opbvq#{VukV=&PBr)vyp4(-@gR8#&m8#-w8I7=4Ar!J;ad$@$Df<~IkL7k*Z8grmKCX+M`SHAoUK5({@5*4KrY@A#^t?qC{a6)LUW+)Q_jlMA}vk{T}8dE&n=xQsU$pw56Tvuwl>>#=xzAVZ#nZXVJSRF(&UT}QoG|`tdXVkmk+%>?m3EuDveX%6&gX+-KcAbNxP5P&!49mw!N9B(`sia=54~q{^^mbgE?7=Aek?g841>Fi{MxT3Lqy6FthHT?S2@6%C9<JERHIcF|TFyba0wy7(S#UA#9=wZ{vV1Skrp{>t9ayyHGp4G!B<Et&0AF)Y(LsFV@1!I^5tztHuZ1+ZlvV2ONyoDz!Z5WW4+WB1t{NQ#D0eKYAs;yaG{bUl1N4+0VP#(qAoYezU66%kb$SwBH9!~*UBD0@&_QZ0Z4k5u_Xa){!JwKp)_i4Q0+OS}{cxHxmKbDZuwYE&i@aqNunVAX1SZQW50QQK%gZ*BXXJ<H4V)h2Mbq<A*(9+HR9LZ1da~MRn@d0p<3BuTCE660?-8tLqj7q!a0H0*VZq)S9l|(|xaRTxC;01XQwynD;tdNo#uA#wzl!Nc=`1eLm@FLehpBml+%66O?eXw5=tqvt?MD-z&fVtgXh7W&e?oP|BUQ?=ftZ~)MV5i;uwCSQD%MfmYz>Jq>bQHgjT1dhBEYh+wmXP@W4#wPDN6&2A21{GwXsQRz669i0kA+V)JV?}e?^ob8=#7@H$cNp1q@%)T&FJq74kek$~bfqux3rZ#aBzab{BQps5kh(2r9s~EY!Fl$t`)K`xKi;k{FHQ;ps*oxGLbp5uh%l+-#}I{8oz!KOhx2;e;8Ld+D|$MA}!0XkkiV`53rC+Y<YHUui)b^|qzbLnb$iRi@@41xKK7BI@C}s!Cg*gfOzR2hsP$vTNiHp=XCW$-aIoLj!;E)A#6WzuKIS;mf65wl?bU5(>KEw4jD;)T+w)*o!d(i0+UoGQ@<j4*UvL#!$++h`j-;RjR_j5acxfY(nct^2}|4pf4aGj6X3b@TeHaf(d@=c9w9TX2KN4?(x0M-ldwmeo2mh3jlEh?Nk;0i$QjQJivW^r5;6(a<iROrd-7k8iT0fqC8UGv!z^AXP=RUaZz!v7e_<f+Cn<X`Qi|4*Kh`hrKCMWWc`bSZ{L=+GV&dta+QIrO_|(ZNIn_Cqsj=LV}xzmxuP$-c$2E#HLJ?0ErT`{nVM$;XKYc%b0MxI!9Z?81Pv(5Pn=>Pn_D!#j#ech=K@iAfu5h<8i_EX3W+E{NIu^q7_swZa9-i9Ww^_h`Dw2rpZTEz%swcREGccW&m;Zxfj(Xd?2^{_UXrA!gi&~>KlSFwJ_6zXP{1Xq({>endCKrBYm@-)h&>Qsa#%ltfva{bFK}=+*`<Q7xe=On4sq=qgW`nV&GkrIzEfulV_RZvsrBg<$<T<fSADQ%qDKvNP5C+*fFK*Dxlb$|oKDESRri#+Xx1Y-dBG<fSxa%_BUVL3bv95&%@0*kaG_vGCJqre9nFm0FNgDcia|O(c(!3itpP%oK`T|^B7`orJ|Z}TN(JjMah_XV9hehYqeB!{PaZPx1#*!|Te)*tkFHJ<^ZvM`AjS-`JsJReafe6YY^`2VCiBdt0U<~>vDil&CZ02+8p^NNXSXUQ0#{7R2$-f{`4<nZD@a_Y6q@4FU_OD(rPAQW8R2*++qw6Ab~^Nw=rO?~|AB*X!jZiYT#-gKy_8O5X=E@dceiItzqez_U+78(r9~Dv1szJ^9{BGO$h(sL{|zfL6|K7u1G8hr`vY3ho<aZd)|n|I#_IQY9rgjD)qfB*0As}m_FA<@>D7_bbVNF6R%OAdR^D8&mGcFE`WK|C3wnw?cEG8!-m08#cY*jTY(V$)A4v@&RaFZ8Eue8B8FZzXC*GFwETY=7pBT#=_e5+Yvy%KmFOy^FHWbY+Z7|i1@8)&)jGqWarCn+SyJAtX38Mbn5kjhX2Qn?O6R#5i%AoD=lC<Q(lH<CmE=tM>Ru_iVJ-8dFpo1z<XC_L+j!}s)BYkM5sx>)fcbT{$A;1B?q89B1q>JZ;U}<@1HnmJVqp}sh8$2in>K%@D7^DjnL9OBX*zB^pakkFr>4ZoWez#zv4maxin8)mXA-7B>!@{8Tr<B$z)Aw9i%li~@Ww3Z-n1OLw_N9z$%T0_rA{M15eD%rC@&E^zLv1QOkpOM7V#B4OqVzf$E@-E_j-ZqS9#(>wxoA9WDD2D|%cb!&8jcJl+q5^oP81z-sQY@VX_?O5yY#v%JbK0Z0KsV0N?d_3JwctD*t#uYbp(dj0NscBdbPt7D?PT0T%L2U22F&HN+oLR5>l435=C`deAjU_LwHsVVs<o+g2}0(Dmyd_)q?FofiY-pm&KJS#JV%ahKi-xj=)-LM|#Z<j(n^>S3}*6nkSM=B_ZPBfj!}mDlla9lY6Su?_9c5D7CcjIbJdO%tKATvk9dnDkorwN-MvE0{oOhD>oy8iz`0cj<}o=sPhb&R6(hE-%@~Tt@fvVY~#nN3j{^<y%l8zVn9+^JrvjsTUYg5ZCq#$X&2M_ubj4E(DY*Qis(QyXka&-@;9bKIZXSH8|U?W$g&6;w}Ixnr!M0l&>^ES4T?z?5HV!1>G{srt<Xj&WQeSvNn?h{YH~WRC-23j+5yQO%65IAdKZ!X69eJ@L*7zn0=B^?g@48J;0Lgd<qK-X2-7^5)k%Vi4S`sfS=Iw}Ki+?OK-C7<12e~b>T0IC6Kz2OPq?2LNrQ^cP!QL(TFhIxWm@1x@}jgwBNQEy_HzJOP#0y(356Q;#W&q?n{U1Rba<G)j>s2z5hKS4n@}fJrCZWnC2G5p6-y)z%-jQVi$wR+8gd5)(5HxmP<>2di|q29;XjB+G7nl>i*oPBR~uTp_mnTUz^$)N`oIgWXy)X>?#5}Q9iS{^Cf=j62i!w~W^<ybKoO<b{)))x_fYx`_Dq^lRAGF*2*FXsmCyTe;s?mBrBZ%<rDuvT<*HnuYhfM4{liL4LF{g?cotIS4<8HM(cne#vhe9<2M=@48x&Jk((kVDiXVRAjKS(Nz1S5{b13!el)-QOYL%Q+r}yB0<S@8zdj8n>o;V%o%Sg|t{`a^#(LM!FEiy8L6wbRYO}YxB$9<eF!e~I}6Tl_l^NSbO_;&Hlj2Yp^I)7fOv|g27N+6?RnIc($jV35;a-Zoz7v6fSEZ4fwr+Eq~dP|bC!6sas%6ZaNEVGg*7TTHHRQ`4_9Z?ijn6JOjij09U=nphmqMPK%U>^v9k@>X0c)oeCKUcXR$xAp|$1UisE=?(1&ip*^@;&i_uiGrUHSGC;xHg2vO(vUmep;nxWC7PHAocnz7O`pB2E0cMPsz?f^x~xzJIL;ZMp^yK89L|(H;h?LfB>kXQWBDuHw{~sxQ%ESkhvHa*`Ff%$x#0)Q%qB4$+XA<>4t;5BR<F>&B-eEW0JKlZaC~sj#AIC68}-*eEoJlNnwm4GRq=zUNWy^zPNw1-#BJHR#`FQZGocrqM~6I9g71`K#uyFH8UND&JY^PXKlXY_X}dNnW`mX_?+&pAK^&Zh?Xsov5}WbNmS9d!uE1BC@P;oq^5C2o@(W=7bZ_3q)W&1A_))ku?SxCQ)fMF6ZwmP@C=PFVxLhWI;<R%Ik~vwe2Pg4CSHrE6w*_R1ce=-sACcBQ9Hd%IgMV-fwy98=NDrw7!oNsdO0<YtaMRVAE3pTxL6P-Twj;|eetG6#!a1vF5nt4`*3`X%M^iPgB`^Vv4OT#vjpJ0#o|(<&fLC&F(Da!;j#MQ5_x8B;Q_;)o(k<}2Q9-OQH}z%p4QY{!Np^MILUEHg`VfhCh3KF`8L2Yd)Io94c3FaKe}f>rte9^F(_?LctR$oL32c_>stc73H61Okm(3ryeUp#$J~I5FT15VGFR(M9OVdTR+<eSgf1C17%GpyLO5UUUPU4KOMQ)Ls;3W?+f1_h?GBeUVfo<FfdDyD_zw0e)C7#G9-}^wVOM1vTyYSv8_|vM(O^X-VF<e*DYd0e&9sYg$ReLJm&013yj8o)Bl;%jO$7b7)1#14y|z^41467M5{YjzeqgVHCbQKwztN$ik89uXpensRO4g!L5q=gB7{$BF_!F&ul3+KIEU(~ty(oQYybPv71y|H^mT>jT_wf5QG2Ak}4+%{E)Mf3)?2tvJCx>|2Ey{o$));dtN;O;cyB@WD48NDueI`9KVo{HzvQ<$GCygN2Zt|w5U4m*^zFgBNVUUoQbry07bomU6l~YD{?(2e7Swj`+E%aQR%}qIJg#|?+Vmh)fJ(7$)LSI@%cTmUyA4CB#hG^bbmmo}42=HT6gf@TkCjsw?xM>n4-cUXlQ}cl5XZUhufa1pvM8mAa>7e30Y3at;4pkbl6-faAlQCxSmfR`*{@h@ScsMmR<9poe!6YW33&a>CKI_qv?DiN+qC11^pJl-xPKDe+R8fm3@)zl+8K=#AWbxFTAkbm3DWOHO4N-!*F)Ss-HOLYvz(A?=_^GH$`u$?==Bbj<MwcjumaK9<nsbXJn$;};zL6n`T*P+pqMptUe0M>XROLt`)PEwe1=r)=5KJh?X>cVO%HR<~RzT!}Yji?zkzJbpA$vOj<g<u(e#BMYEt}Dw4a1^&yOL1}GmEAqWi;55TUh(gY=_Do9iU{#IpCpB6TH&nW}(+4c8F_k`By3yOmyJ>TWVc+>7)$gf5ikqG#+IzCiMA#d)F*)LxSQL*ve8#H_7w3;hER_pNoeZV^ZoWrz<X6XXA~Q7R9w3bdyyhK#8$WeX#6{%Z|`mVt{w@buTUWvUu?BN__90Yf*x?aRtBNAcFU;c`cW7GhkM>B>-T>uzF4`IbZR563bD|pSXsfEZwgmM>I};DADQUMP>aNssOpad1XD2YQ#XU764Z30P2V^2|WjNA@QN^CQxrX+)^e=s9HdCW9+E{eIj#4K*ndYd4=QMSRoCP<M8)Pe2sd*yulGl=;+cEUVu3j9Cq~<0MN4opyXYFaNiCrz^t|zapfBMt^nJKN-Ig@*7rMwdZawz0ElylYpZL~?@U+OWl(g)rf_iJ4K65?+`SeAq{BAfU<Mi(dAy4z3Ob^hbFMXghHQV7`A7+9jwjOss6_mw83A0RUAKi1fYY|sGUUnOJf<~QCQ<I;%{H68V{;f#0O`R}l~bLDOUwHSH~Gip7Uko2y2P&lo<9U<Orrh*aV^rBi@SIk8+xX=?d|Skl<^<k;8h*&LNIqyhR>aap_7MvH4}`FNw*=L_$LZ3U`sp3O$^x8NcV57Q1MXMZw2Pq8I%<IJX=J?57C;W?eR6bp)N@J9X`G>BM+a{l_8AQJ*cTUUX$ZMS4H$Oh8L;>%h2S6$AX}bn?83RxJ~6~@i_T~kFG{ji@YiAF>t>2fI1Q`dX?pz52`LE#G$>$6$TpkVe>*=j7yVVh=Hvd`^B*c+*;QT_`f^EVC@uaMTL?^ToY;g3$LX~;~=xm;!3!it0jb<T{t-j^Ve|a7Zb9@5hxh_X~A$BW@V0E6Mw;i_D_`3%vKl;onF_LjgXtG4}hXjUGlR@W%T4UG!bwDN&56Ima-j~WkG=DD$1=+rm*@|+YGqK4^Sk2sYj(iT8pr3vlG4S-Kw9s0@!oJsnFyq({li-7B>&<VA*VN9&la*H*Sc4?ImdF{7u=*9`>A}QzeDCY4>F)KLkBZR<oX=WJ`EgZ%_s+Mg{R<c$1#6eEtr1E(n|sxG&4t7v56m<W1M^(i$;HYJdqvL7Sp=3)<)u*Ncv=QsT2dNe3%hlYDUxjOXjUi#Q6I;)2n#HWTelBZur)VC=L7n$M?QcwiZKXZ`xc{N{|c#$TbtjBJa)9#Z4fygUH~Y(6YdLfzaqWxNsrk7Js8Rg*oTC`{RHDaKFiNyn6w2K57-cfeoB*(ss3n{XY1EO?{z;<&~|42K6l)wO`ToaLl<q8|9AlEoS4hrp%94~LhA2qJE}fOBaz3HZ9Te~V|$DEVI0U7scJ{+BqK%1%bic=ntPjujn)&To8ZqQ3|u)kze7hWrz@skPqpc<%eWY}rs-`gP^9AZYitE;q6gxerT}5N_DoR1d-Uyx4Tpw;D6f-5*VXn+KqG!xMl+FO+#iX+g=thXdbmFfQu@50VdYu(R>CC471Gq(TY)BK{?dGMRI|c?0Q|XhSJtdmwv>2$Z;+g3moDKGNnx^mrUDD&Wr3JVw+5(@5+9R@8=q0l@@3V;8_%j(k@X!tGb?S1V>i#KZa8B6`fGLBRQOIu*>rMe8Ek$D_GrLHfoS4`kT-e;G2aE`AxiGjh*)i4*|8bcmN_98rBg>>3s-A^lN-*B2J3G9U#IZU3@}X}|$1b_Ptt!=X=2EDhRd&4D<H=OUROI#{inh2kgon$dJe?*RbO-;1rTX6{)25DB{lSvhyDn6ZhQs5EP(c(`<zpKYv&XElE&%8M=%4!;}f30C<Oaz!?SZv(+}O6?Ys$?k4=kHYW@H<pxFzLto{rO&U4PodD?=7&%CN{X4Lk1eOAlan80E#VvFbPga8D=k3Z>qBlgKzAzmPV5DdgyYZaIRuvuNM=P$MIf23jE_-O`Dl34c2es62AaYNL?+M6*kz8PN7BqOML5&9&LH1HIt@*427@jN8z*6xd{O92H+yj{*zE*_nS{VyB@q|^Dsqt=v%%Z)wF>c9c&iI3<;Qairh^Rg1;t9#gDZ-aDmaomQyDSh8j?a(rO4ihrPHt`b}1BpF)VRlG$6l&#8b-a$CFy!6HHALy}{kK2(g%7uZ8pkX?Ed2-Ck0f1F!3t|8nn>{C#<C%C><8NXv8cJb8}Ao+A4Wyllk?9)<THdLN=h4CB+3Rg)McA!%)vyv<vqof(j%`$iw1XFg%(!#wRBam)7$GYO?FQ>(-)605e6h<m0%Kq?p8=ZODLUndR7#JkMwNLXZP61E76AT2Q^l_6b@6lt1~WU8cxmB}M0Ld?akX5+Uz=pSd=HcFPU4?QnXTKH9F4dnGB>tB9((^Sm~$O3b<)zCaVaJ<PhCKI<v43We+<Vno^x+-<5T05*Frk;ta#4ow*^3SmeyiKK~sxfUqj6aCv+7xLdJ+m?7vwamzo(m4N|GAN93kROV;-CwNqm4GiEPsJ!yl)%I<gUFOQLaqv4}dUyprK2$@bYsQ1FU0Vh7cz;C_m7=EJ(P3vWp4VLt5voy}A;r-Zmxiu76+6eGj{}y}))-(AXu_-mauA)*klKMAt#d)-b<c1Qg3>d}OQO?(NU4d}L}Oc<~K%ItCK+KK7#6gI99)q2+R#>3F&6A|9_Y4m(Hl84@aAD^~&F7)b4)i{76mK%yal`=4+S`_T*>(@16ongH=P8flyCdwhc&e|IJC=Dow}JT>?-#cleCYI2AcVZ!vC<Pd7=5r~#JQZU+<131@KS1`b#r`Xw~Hbi|3#%vO|KFvs~#IXxUbRZ)%q{k?U<5yM(jRn$6QMzXSYEb^;X_&USgUlh;Ho}Y9NhNojR$oBks)F*=ubVQ_PvoungX8p&dv{flcbXs!ya4-uXfNDm*mG=h3zd$Figbnt3_cz_zR+?bqS)_GLxEy^#Y6O(?1tiU2}bnz$M9$crs7J4)=Rj5;w1xStXN8uIcDx>Jvn!iPgMh6l_xA-h^O@^v#WZ`qbo<R=qo%JTRm;mjaOri0z%&Sxz)bx-j$W^r(~sWp{)XnYkB)nI`*cV-_Mtejg;1342A*3HyP3FUv8({rUBYsAc1(F!P7Mb@gKxDoMccF^nn3fylyn!sRexX5;(8Vi7R?!jsq%-HUB+#Sz|7MAGA}AN}DAgq(ne-9lJskD3gj%#nVW@!BLM=a-<$UM5zZ%B=*-yJyLT^;yfht$9YJ)z05{xO(%9>wQ$_Nkr1AT+*sdv6k1GTMur;G<2l}XE0JNkdB6gah0_%|^dB?i%%oLf1i1>I5Ps#XS{dDti{myH+9(PuU>Sf0y}Y5{TUa#<U54#wl{t@gKRt00^C2?#e`~lM;qrdJhkeb9Ar5*7y_6Uq-K!Ccq&RS#Ws8Tch5VGXarZ@@ok{!}f1kVc-N;{~qR~0eMh5M{i4s+t25l8)5epStk_~&J&P8hn&nm_S8&xOk9QJlj0CMg$@to>y?7a~HQ$bQeutn1n&DH+61muAtU}6p29L8en^DIJhKs{E`b3oa+MhkllTSoP$beSYrk%z&OXLjFzAUB5h$f!m2*g*1)&C-%vXsLY?mA4HzAaHrTGq@<EJ=!(j@6+Ogl2-hsU*-fCpj4^=RH?H^g0AIXjHJajWAFON8Bg0SBvU6?gC0b{#`%krkHs^y%8z?6O{%8>4TX&vtv0tJ9q_25Z6FV?`>l%{|JJ^!sT%z^*QX>&a;5q0e^Dh*F2-#`KO<{CyzDeA(_uBog3@%OcZrnqxw>h!fCIhm%h6+Au%P32;$fJPrE2n^iRT3Jj>;&S(FeB7$8wb#whr!7#A3BXL%`?+v-dD_y$X_bslOk<k+a>ozUGFU5WntPv<_d#Mm>j`^+*OI0Y+mmDV4(EHW%e;^f~$hM2qx^@;ausBSJpq>kyLNcU*L?rubQ!=Cypg&nM{6N<Che9%<`2?%Aq-=FR#wF(tg!B^aR%)9*gul;{x}0~PTzYTrjsRr629=Z9!2t6!GP*$CWYR)#~_FM7%dI&wlRDUZ;JY`+7*?LuS(Y-_h2{Os&yvlqA3xOzuLXUub`if5ozrBx8zOCMzfiGR(oBrESSNe@E8IF?=sq1ii0ouTFx1oqGh<~=jvWD59CL6T;Lp(z4P9d!42VI$c|lsREMkL1k3);*AYLo$nO?(h0ZheP{3hXP7v^oY-`IND?z74}8SijhRlEKqBfSwZ<LGfyrybVk?qt~9tgEkSsWN7w5OS&mqR&w7hTtk5J0FlT-vQFWckKrtO&Q&&;f4&f2xo`hhX=f8l#bmShJHTyHRB~%A=^E2{0&P-5&^CQd&BxQn7-X-kRKhOiCEBj?l54@N#cxmpB7cGs@1_OkeRBDLmcnUVc*TQOVMNg8Rbr$yGutVeH-AJ~Xg%6~&0T^YqLjvM@*QsB)s2j!h##`_xR($|yq_1Wi&gg@=pRhcAVH<F!?-G@rW${A6I5>irsKk=>Ca%K+HpVeQS@@_*g9jM7P;VO(J?v|CtRXj!p;THa6b|sf3JL{nNhs)kV_CNY7p={rZ%8k8kadeDX~tBp1{=%u*vq}7ri$xI4RC|zM66wp@MztY8KGIp(w8ak<)J;Z46;<Jv#RQxPIo&2*-SDg$T)~6SRCWpIr<$(ptA_uh25kH0jm4gfjs;HOvP-O5sovtbduE^s_jaa_D4wV+NolQ1-uTrfAg#nZ8$a5j|_$)DGa+%q%V`yx-3W5CBhCaodvFM-kG$(JOOlGPR%!6JHcuN93yF9Di4-&I<;Bca9GXt3vdh8R3>$83!>rK%$B)M6o;k#uzaBK`Tekhk`qMuy77pL=#&6(-QFk7Pe-L}8i(MwSQw(@u;c>?$F0lnw-Sf|mapYvX;^DA0{mR}CsQmnim02|T!F|bPM7d}ue47s$P~TdYLoj~3slRKqdTt~EA1y1j^(<b!y!AS&3S8V-)WS>t~Dd`$A|2bkjb|+2(G92P6oJr6WSQF!P=mSula<)<ES(!H;zK;z?wY&E*-Ke$>AlRk_$$}!ES6eqWRR@ZRY#Jvx9liq$5RqSQF?`ZA44vM3FgzAiUC>uC(2dypWN&NSe%ob1KQEzDi6Y!%-lU6vV8iK(&IsHkCYqmp#>M0j;uInI6N>NY?gloH!Dx?#SBRflq=!p}DFU9h)}6RaujRAq)CZ+@db^gs&+~ck3aHAcPpGAs<a)nfgX+Q0Kq?0gEvTACmM&9nt#62kW>FON~Ge%0k7t3Exz9{GlsQp|pQT{7yCw(UhnoQBu)^nj1kxl~?GHM?0zcpmO2j!`)?uor$&Fk!&~3*$Jd29!pIdA)_<Ntdnk1bsV8{DLR`S27fVPx5~Dj?`)4emBCQgF<nX`ZazlkA%z_TQV;9UZAeygOw<Y+8YZ>7?n`J?F(^DA@|~MukTzeC+B<Yr{opH{{B+h)1Mswo<Rv0G8_J6Hg-se}RYV|BHoiimPV!>n7w5$+fY!fv&au{Be`&;VMuQnG=?TUT<cHX4;nKvFXPCBFKjA?o(duW2mW9;Pw}#rh#Mz77%x8Vco|!m8)(N~7trE7(U*b9$_JTB=u1=2=a7Gx*wt#EG=@(o7h?WRRg&M&fiNkJ!`piSCz}!m(69jm;mTG2HUU?$1v<O2qA1SzX?~icfBU_xna+Ww#X@xc2Y88`9_DjChW2h8f6*8w92PuBjNPpBF+O+jy(b73a@pjd$|MKFFY8>3@*?hyo^f28COS^+j3xvTc2}n1Or#a?WLL<_X98?Q;u`(;&C~yYy7mDhR;&COp2oNzrkKCPON@SE}ZG@~;q2gW7;h?DAUs9@C7pIq`OI_c4?(ayV>@-h8Svhfxg$%@?+WFHV`$Zy1{WqjBeVVf7b%xvAu7V5Mra?h*mD6ihyrMzGS0Qpy5Zk`$GSm&U!A2@`*qh5VV+>4MmCl}^XM*T#n3tUi8#*r$g1=Qa20}x?x`sFIxx(R{uHO|6miDP9a1-eIQqQ2=PBiHD%t4w;7ofSLy61Qso2XzQP@)Ea11>_7z;qsBjBBfRy&9u@<E{)9{dEVrBjW8{N9mjKzJBWi$G7#J88hPo+)M;Xee27*cZN#^xiv3TZ_f`Pc)UDpu8tkZuask@d1ne1oLH-i)YV~|S7|TuAh`_=;wihvB6(#{GVxVK`=sRW)Rh!2J;e7S7LDYP62<Xw6alv#86FHAv_R&d-0Qd*I7@_^cneb>qay8K7;FY-OW1>s!natq!OWau3XU}B%Icg^1iaVzNQBjk(%+XgLQOt%Zy!z%|A!bzEvcQ6c7^SBJ|ey!D5$)_^}Rr;p-Cr5%BHjd4~nzz(qOG5P|%Tg>9Lg&;00giL;o6rfOy)R%FG!f5;REQ#rnu5WG<dFsPtw*N=t*$n`7c%eN$zhbEtozRwXQ@G|6lFE)t#M%$pjN16=G$dHA#eW<hMGIm`ulHcW_9NO<O}@a7V%6gB>#6{IDgD>Tpo>@q7s%9R6bsLpccKxy}Ax<2#l{N6Us90;35f#yrZdVJb4(xYfMa4Y{2E4y3FM&Dm*G8|%~%1tq!%ROy+b-hyhsSW&1O2XR)jS(R{3LJjJRV#xcuxs-3+9Eh;+`Id>)Oz#nx@2IbOj_gnHaYVSB!CvpX7?Lv5cxK*$y3HujUPa9#l++|t(+aWTnOuB%!n>~Sn>gIhFD}OfGXfhuGWZ97ox0Y<tm;tXf$rOjU{-__JP@Ys<smY#fE~}0!?ST*!_?oGe_QcRZBFT%Craiml%SxHc+bD0$-wM6*Fjf&U8+qV|tr=CnOmRm{ahF5n3lcBMG@{Jad~$#H8XIqX4`Kr5}%-i7zr3iGG|hBk)`r<TLt(U@J{-P3nF6A_7?6RE?|9%?ELZ<g&u__g4Q#ILO2i@W|08picDZ8O#h_!aw0^fFqh>3+M9soDx1)T%f(j8z`L;Ck<HEwqZ>h`duG6HUVNoB@W_Ul-7$NBNok3mJr3-mMFz7X4npWm1dN}5FexI9_b43WUnEyDZbZ`DyiSfo~EoSBsoXFvt?*|2fmuGV&xRQyu>z#ufaU&QaVNo&C|Ki6&E|1QVL(Sg6Z&oe*-CZ$Es<?9#8H-x{__MZ?hUG(~l`bNZQ&rS=yJ-GWXOe3p-HK$%eX70AG^9tP62OP`yVHl?0UEbN9#nT>HXmO^^#+Af*gpK!K_CT;nT2@RWoRLLrJ)B|K&Q5ABP7Vh;NQW3YvjYU|As(hnNDAn?dzGK>%}B7IDdoN>v?*+8fj9?7Nx3ATLC`GHYCDx>t2DN9|D-~&@Yr0X3mr$2bvk|yG6gMqh-`(Y=AtnvhT^yfkN{^BFZPCBJXaB^)-@|SPxCNpU08|pI)ra80q>7H{%=DHL2H*b%vOaVdltUB_vJw)22^woSt>9UZ|xby#vF(2;z(MTI6rH8Nv?ip>F5wU?;4mVXdexE#+kji9*=Ch{fe1+4SoOm?o@GOPO{7buZlGmPCXZ>gJC6vVJ7-<mh(oE?k#d<_&&6W@5$s{Hua90zA7+?VEVPLNV4?JT)88E&F^F|nwVR|F|Bd*e{NJP~Ly#jm`v{fGr!&kOI*@!IZPjzW)>zt3}&bhEdpO92Sft@Ne9pZ@!*AMfiaWnlVd7;vNpYxGQVA}LkP1EBUqqQ}U<77G1Scj|leeEWxojmnOJT^iT9;l$l>MgyKuGAr?MJc>biDD;syMCA`z0Dl4;#!=>ySjaHI$Vd_lmKvjIVB=Km&vZB06h2iu#*h|7D7LReTEWu5LdPn?nn==2k+)M{2$cHc%#chJ6s_cxjk6<Hn{wX$!{?>XnHX(;LZufaAa#%0WudK=)f8U0(suoE7an^vRy@{UbIW$0)DyGTMJlz^`3Ore(<O1#7P|?Ak@4VmmpQeO;Yr#WqIw9gQI_^ikj^5$z?(yGOvqdN2XC|65JyHuFRn)h-0#l+?X(HC9yQTBH<7A<BO5b_|hT2n@gB?%DW*V^dy0%s^3FzDOTj(vT(01lXTZywTOu*q96n~Y#6tqtpn_GZSRpMpb;omLbTFn-ne-b&{TQciNIZ0i9}$VASAgEju2dSm5Msk$TSffuJ`*%OIr?$MA(<m%!g{?$gP(E7>Q9$sD^3ygB!vPLZXS9B%r6`C=!ii7^Va{H&L!r0Q$Iru5m5CMf6JX&1<dFYWp)ae(gTIzX}pYxQkhkG~=>eJ$ne+RuV~7AX%rMTrG7++{Q%7q}=~t-G?q9zq`m*IAry5<b;ipNQxz=ptcp#58d#HbQKMQ@Ri+Hh87K*F>JWi2NX6tp4%yrvc~~apX{gpBir>h4hRO>N0xyBmFs@m8920YLU}a?Yi>HrAm>6Ul&yyKH{vC#gEYq-p4S4GW{4nP>#?PQ{b-ZUAsW(V1msu-m^|lPty@PYQB!zL6L+6Z0*DI<6#@bxfPS4L5=)20p~;)z+}`3&wnonr9rUBO5eyZcwLMNA(hf~1Q?j4j_8z!I0o|O4O!RQ9?xl_y<Rm3Y(pYN%40Tr&*`=22UTX#syzpy7$={d%rYIk(k5N_>(PW4HqIcpsYH2kjYBw6wwXRnj2~bevzksD{HQHP3OCuy2Y2#kY<Mgy-X?tl}WNADq#_-*rx2W&!RX=P4N%uT4y-AE%`N~_}#n!__tyr4-Q^V&^TfTNU!!cv$Q!)T_>-g~!%(>6I%8L*m(*u#A=jj$Qme?8Gb<Q)8<}(|W9;rPz6u_c#t}X=@#ab6AtfvJ2657FGW%dCQ#$8M+XRZR}jdDk_Ye5*?2<Q$fr*dAgosg|Yp3f~D;{(OOc13&}>PY2rSjTI{E`Ea;0fHh5s}**=URkcYG?FwmmvsH-RRVH0O<;r2RH-S$0&pNmkn>ST2L#Pbrw#C2jmI$;iImkUJ$XtzLQYNPXj^5L(rQO*`{jq_8SvhM<3XSMkH*-N3F4Qv!4yKGlW%FI4tS#h79p&dKW@c|7mH1xIYR0;2Gr5HH9mm5G+urDufl0iQ2q?{2vmKpIGn=>y-12`^FP96f)h+o<>>Yj7_~!x?Yvizr<c@5_g_e)f}HF>$LBt^u*_q#Z3RzkR_GZM9QO(JPDaq8S;%#oUoyCCA_sNlHn|YYb<lz+vCSUfi5`la&c-R%?%cdDZ1n%f{FL3((qU}Hd-Eut<tnV%cvd{%8=UIh@%rGDo`rIzpJHq|HRU3)AB#{Gkk<QcIKf8=NI%9gpML4ys2>&fesM1>LONQZ;OZN(K^zoh_YFRU4{Q3#AqwM5H}j+PM?>|7Cga2iW6fVafr5%CHMt-)Dc|555x}IHl|UsP+1`~RlWXFD@uuuPSw+5ws72a$fNyaI-kr{$0OwIE>pu<PPY`|xXc63wh$IO-?EaAT?UebKp<yR8gK8{4ZpGz8U^uku4dTx_2L5B#F+AqF1t#nQARdo9o41ebVOsgP*d%&czDNa{UD+<n?J^5MYalk*O!R^6zMBE0q`(b~1tBnqjR~GU_T2bHXgSP(MxA=x>AR(k>fVS&lHzIuPPGJ))f-~voiRp%ot}*jzS-HGFmmLS$3cE2%MmjEjO!lUR6e&qNwo^Y)nRN>k3AAF2En{C*~1_QeAW{Hf7V!NZ7EuWI`WTXGWJE(4aDuPrrpQ@kNo|UQ;0!yQ-Y1IP^H)0rZDo96ZHs$#rdJ{c~y7cNxnY#o)}ISZCDPK_%L~fj#W3P2cQozM#u5MdH|Y}jMCulE~X%TYlA+qAxNZw$soAt6kNyiKy)aQTy7F8hhEAD_#RcCqGx=ZF%Zx|A2xY#AMBMPsK!fWx_s`EwGTI{6Na5$ECVPbF#*AiQq16WLo9#Zi5MqcA)gNC@ms%$eLhPUTJfoy1oLr$bqY{{%!ZPlhmnz#i)I_S#-Wr1_ySw+J(8jbVN#)>1xxcnDhy=$o|6y&VmdfLV-EbFT`a_ogSJEgCt~FU<&Gm#g+8kws7d>3M6tlf+5co%Ui`pv_l6v3?1V)eKK)%bg~|E4ams!eQr<FiE2j0W#ob%>oQjrBM2YlQU>A{_(XZ6}I_t;R+IA`oQxGLt2*Z@#r4AVo=0=BBnFH&%#VmxJfr`mtn$<0sb4Eoq`*%&Z=^e+f^%^(~4t}U@4tZwb`X;=fe<$L}4?zW&8*x+;d;)vjqeyw<^Uq3SmbBpmu4#bED@4p2VLdRcS>_un&3u_@PFa0EEY%ZAAZUC6!pc<ybvKuOLOJGXD+H<$uFNG-+iaA+`we_mwXoC(+csnI$@;3x$obJv0C6e*oc7ew81+-QVJeG06;)Zw%0+xeD^u@lQDnoA0f|AU{)ZZKf&|S#zCcM9s4O1H`=Ie~f8D-W`^<FvwbfZ}CxwO)thU+D!8wBt#`R2!=0Z5;0aA?xBeZ1|Fkwd~DTf69xPNCrh26gn6bjUbV)*!;gmF~l=zQhlTz&C&?9ryQqRuCN)l?j#?XvT~CNnylzWU+el&)+Eo4qynHQ2YNwM@Girm`+u7IgQyn`#=PGh6aSj)VZSs|(<PiXW>XhjH2J72=nElqn@(IHHa12e6}72-PzODJ|KZ20fcN{)qY$W$Y@{Nwy5*s*q1K*QXfU;*R+pVW#fP7cm)wZ>`lRW1@JCcg_eOKJ^y%uH8Ff$rTb0v#;*>1k-mGXY{bYD7haAvqof{*eu!uy^ti(A1t~9k{sboCpj<w*$Grod(`AJh?rPUSnEYB?Lcq9h>ZcBpbkEBNvpc7LF5~&ZW)CJ1d|27lyu!&S>WpWqS@pAn~^jBtS69r2$|SCaj>)J7vJJ^_igP<E~Dv@)Cw3M&7~D>GXlWx>4V1(BBCbl;N{oY!RzGPZej)Uc~mfhqT1hcY_ojZu}$ezJ#>27@TlnpisAz=b=dx2#077DwlDPZSN|@1gj(Fl{IsCae<H1KqmH7*f<(8Nx&oXdi5mrD7mZu>$Vj|suUuJ9<pZMLX8lV-m3PxFi*T(nVb-DQQ1k+>tb+<_k}+$z^~qB`p*DIfm!Mz$>hiPheggyC#IE~vny>M9J;`bs9#Cx8sZl{_0VaX9-NPrw5TG9ezeuJl2XnCvXYgDqgc<a|%0<(Cm-Az1<8a~-W8pKw<ANX*Ldg{pl!jmDQo;%q!O2gy|Lb;*bt2NP0*V8?RuS%agwozcJ~%ni@6b8!l3cSHtMjeza=3<I!DM!7z(pKtR)iz&xjwAtaisaXD+a8kL^8$qd*w^v3+a`Yp@ch&<o#105{Q1lok?Ag(q~FUun`(zu=we`rzoU16Ej~A7ImM`ymBfu#<{J#j$_IxKtj++(&A=li?fl-Ek!*EDJ?wV2ywyLG-R2YE1nbI2c?K2yW%T3l~)x^aL-bWH$33`Nl{D}1TR8lzpC}5D21=?qu{;qaClIto3{0Hv>K#(>w%G-N_45o0;5-H8FvV@>S{j)TZMM+8pAc_5M01$HUWuq<a&r95UAs3NXuesO$87IM?zQz1Q!I%4T&fZCP1W6(pig514GC!XHo6hR?zsbz97!zJeM8ZsRR*yb%mT*Njv*Bv25o7Cx3E~VvCNL>n1Qw74izJShFcp<Zj0x-I;rzRAyu>Q52Mn#Ek0~_}2+$o>2$wgS&4o>^QMN(F1m~bb6voKC^&A9gVY*8@uT$D$pzlZ;7L0<4;NMG94pstVoK~johK1j=*+??Zfj8&?4d&5U|e39sI$_H}HpMW4%rkk&LL&r5-Irazssb`YWUqD;Xu0)scZL)tiowJYNDT4V$tIr$KJ})M@RD(S)TAD^(fQfH+nm)@^jYn~fIG+*psa(;)MSVe0e}7!F)SG^al>MG*Pnv5_wNJDNr6RNnI9B`=eddpt?Io$*P(K$4EPZ}WKQ{QB?Z7%sP(fcR;cIX3M@XPfq}c)v%8x+FSgz9GoDThm-7w8`P!c7%0zH3YPt%Z!)p#hAH}Vv#bl8eteI?o$xHoN03%#NjmGYAgvO(7QJQxU8a9=FLe~`if`0c(bHmZZtzs@^pvvSH>dJ#^_m04#|I`9(*xx2!>fSCs{>xfSW!GXlUZ24=0{P7?l&p;6ky<;Q!#^rOYSL@mJPD)g)Tr-i+yf1j=vOR)J8w-BM*92|Pe14qxMT&fcyFRi``FB4WX&{E8`x>|SeujnG+QUE7|65N8j8e-WZnxe`MNoXjTLY`}DIN>=$K)uQA9T|1+A%c<N^u2rzadbHf*umm3WpKhxr{I>Hm+nxe&7_@mm^Ij1n__|1;Y8*#?ljbzk{Y7=?GjyWSXDIb<f~<0_1cov9`}%j^$wUwV_K*wb>%pZ{(TZyuUgmkS%a;m0SWs%FxYwv?xa1BP#LhuoRnIe2s}x0il~?Ex3evFEstQ_MyB4lObB%}Q5Q=WW`zg<}0}wms%z{y@dCG0d^s%#5FAJC%^;Jav)N$^&pPrmFZ^(S1;>#>ldF_k;XWux2d0Is?c$^*r$l~4kanO9ijMi0*DOkwLaJLN$DKI>CXldEfl$_2xz@&)euS9oSp*87waXb>A89xTXD3uPr#l2IRixGG&zfQnY3Y|3~7$N}k^R`5HEhqvt11ZMrIlCIZK4cM4M&WPPs$+#>{Y1!ZCF@}*7eCG7M@ZC`Yw)g`uouf=yO;(!89ZBJ8H#=wR3bJL#rLns2^Y1N4hu8vQ~~DRVU<sXrG47P$9p(K-XR_oOw8vgdm{=J=kc=@u?xM47?oC<(`R+@11R@}_Bw1u9NOq0G8<iHXph+gEU^Hpv_upafGbK4D26v100Rt*xU+XfL?ohOV5T%h0XhLW0i!r2ti|*XA<|0C&CI9V3O1{56A#YDewb&80*0fCNf@mS0-#lx^3^?lTj*jT7fSLlnxHG-;*)J%VxEyj*c~dSfvg5#11NxiYh*x3fM`^KB0x>T5J4<UXjFJTbVksp(5A1)cJyI3Aa4HzJN8b|@aA%hw@My785!--Xh?ht{aj>3p>G#ve8<HO{R{^J@CQ+l1QEiBmVB|tY+RvxPji1Nwwr6G*g<>|>CK}7fKh@9g`gfjwP1&J^&>2@Sj6`kZ*mEwU4*uw;2F*e3;v5ihL14Cq`gcd%n+l_!Oo*g3Bhe1<Jsj{kOR;V+>kpC*SkPRjk!OnYy%exp~?d>EW#YY8XH;xz=5K(h2dkpCiI-1lo>8Tv?7RnSu|Al=wcm*ekM9n%3Y9PGxz}mt(9&TBGz#-g1(DKQQgxhKiR=nL#R+h<aS3!B!qj7{Efg#Cxk3^IPId(oNwm1gTrhKP7`?ujdvuB4NX1L=KjLO#5bZcXXJV{yy0}S+pHgE+hBE>73$~^BrK~eXRCrVMvsNL1crJ<StAkU5RHv5f()}}gr=QBP#lJZabnjm{@TYzbB!bvCka7I2&GpLlmv=l{s)DHGZ%>+B*ASTcM!;#I*A$>rEQV*z5@(+-Vw?ic!kPrI03k<{cUNuL7Dn+LUS20EZ9Za5DC)<fY2gauYa1Ove3j#URF2?VJz<M;tdCea44`3F2W9_BFvS2<zmv}r3;;39yZQ9K+Xlq#lAW#Z0n&&8q{zG@tX*hF!E95=6Wa#)?zH7RNF;JIIp3EYeX^Vbi4L7kt_b-mk&LJUL`B*#$CeI9$_c}^f<wRH8F&p${{ZKj-br$bEPwi#D5?aa~~54mP$DjLR4sjL>v=jMq<*Wa%`d)+hfFp2&2VoUZhDvh=nyFBPWEFms1w%96iI!a4U>7E<*bysCH0e!EgAv=NdYwo1x`~GRP_XCdAFBS<Ep^c=1p@h|pw6dW9mmtV0peaIX(XSzSVDO_*{NlEs2De27zF3fnOl)L{9Gc<G8XZrZbHP#!e;+k}~g8{|e%q=`W0!tq^>A}DiS{2L3il}nh5j*BZV;vx|}DQ1X>hG`!4(%w{_f`aYf79;r*^qUI}PATeVKfJryR5_**6Kp+GRHkc-*6>W{8F?(s9HKP@#jFyo1cg&wC^-Fuav_~tLOuI6Yls9z%2tLB3C-uh0?9>tXfO#vB_oWq3GY7B5{@3FG?s}V;$lK**Q|yZ&ukQ?Va+=%1;a#WfukeBBJiGsyLfW}cn~J^8>Dg~HXdJbf#h?cd5R?bmhS|ja)t6d2fbX(1M={0!u*^@CpO!JX3|D6a=lqMJz>}deiw<xe8li2qEN#FA5=7uoPBs}uG|n6vm-MN4GF=Z$v1PySWSdzgPeW7|9m?Vi4bPuZXQNph_Du9pMUC4*hz<iDM4|{D7EG7w%HB~L0MeF=S+uKh<fI@i)iXUek=%WjfC|MQeh`JeE2BDgAKiJ$|me(M4vNL30Ex5oy6>KA8~Ll46+=#Z2w0yX8?pe7WVkzw-ApQhYV?Lg@_+S`mrreoCZ!3m7(&FrVl+bjKv%(!y!TOV0J3u*^>vM9;2+!<Z#%yQV4+&p@p*}`yV0<w-6jkJp`>!i6N-OtFG>D1OYRq2{1??h{ACqi)v&#R0B;?iHk+!h!hTuLIWj9Ndy2e1Rwx|p$ZHH1Oeub5{bjC0lU4iNzjFvcHiow=QQ7_Ywm=}1Yyl}p_h%oEtM_5EsBzLX?Cx2rWLPR0CQdAT37&!*?_C9AIGUzhnq{sr&wzcd4BjujOFNexz{Fne(|X1YyQbsYTN{b3$j5@21S3ECYn>V7vrT`gGiTE+bdh=9|5`8$;dNjK8LG^h7oh-s!hv}0TOQZvu7TIh7j|a=4ca1sXH{;x!F5W!9GBzgD3XNTNv2D#)TdbQD_1N(KB-1*;-BilAf^QmKt=J`2zi9((w<heXFuE0z~t=jpv?gb!`KFohpoqfqrAPC=kj8UeY9Bcbq!n2-oc+S010O7wr}M>p0f*SaI-dtnz5DDfnHaf_XsXa<-u?<yB%<hDdpccsC22yq#WFRm~$l)n(UY6hN`CmuD(k{ZXd;ewT&-NDNa5GN^6@qRf3Yj0M@kGK6u{O$l`A#Wue`vaX%f!&^C;=$pq_F65?w+U3@os>pWXLwITm9n~AW+YSq~|1DQws7q79<R^UYZn{UAUNb-hLPBuxX3IfH;h7p+EJ@ADFxb&*G^Ng(_+(y-olm3;$uW2V`gG*HhW!(&mE=t5&aAUG%jSqDe>h|f>trT6nYM{s{+^HPQHrQw5_WF+WHx_15>xN)+z0K_^Vr*zb<>5cJKAX(n{-$RV~GF1XEP+IgbY&fiXC`4VYvz`qnmyNpr&QDTg?Jn{5vN%^G;3<jwP*}F{l-#a3`!U@X|25rGX#|&?ubBuoQi#e$!L3?A#KwkT7sa4rW6lj0p5+aav<%c>-x`F3F}7TRwO>^cgE49$9l&C;l>Y*e~p!I=tI1oNEF2FX4Upu=9=V`qa_bcV`%HCSH>|cp3YcB#T{sKQo6d?KcAM=*5}2oHbZl*SX-f$`iHCmSxvu`I)~9(TXgBGuGeBe^q$RXwn^AfOTnY@8ft6kA-qCfIFksOPds}0pRi;dqnG6tpGs!gizjkET0Rf^Tqyz--#-Tk_m{JT>$N|=!`Ry6RO6rn)cd(rc7<Q=(vwgZtzk}l?LZPbUv8>=RI-X&*KqU610wqPCaWuPVU4e9_wHa>r*Nlj#VJn-kAn=0UFXl3gSD7yv|kbM#!0_mCjt593XJk%Cc9^$tCGBfSm?4p7cKlN%)xMJA82WgDP>`lM;j^p#ky$Q>c7aUQI_PU`lCr|Lj6s&-cphN&xJ$8}Nh2DDn83+Yguc3B03A>J4WX@d)roXpc?s;LO!^Z$_c?dv!g5q281Z@u7b2i|2|fxESN>?IcdFkLN1cX7j?ACS;S^0Pp!y_9?oLWK5UKuW|m|9&l(+sz;Db|1e-}n8f`QZO4Rt_ACB*l~Q4$w9T3N0IzQmg5sywT%u41hMHUsp2<O;Bc6T_UY|oO$3G&yJyjnZM56EZ<Z(Jgnz*Kjg8$wDMLPU*NI~A_04kYU68G4dDckNW%ewijd1oaRtB1QbX=#ynZ~+tV&S-Zb@=||?-2g~jEJX#|))Brivy6`+2QW3S1qGv-e&2fsx@jH1iDsvNd!_Mexwz%WVvuMV5lGi%sPplGO_i=C+Y0UrB{w~1g9&7aK5Fo;XoR#9e14ey-(aR8`y;gr_*<|S7yY?mP5!T9-N|}O*{_7K+!Fi{ad%uz=-=f3Z0p79o!_45P%BToDm??#kR+3ojsWw~sdH-0rSm)K%SJXw`L4dJ_4_v*Odw@bPSM@6_InVY8Vi$Ol6ii{@h{uDaoC$1RH#U;d*gA4ypGoCgl6-LUu&sij;ZgDDI6iO^^u2mp9x5;F4TjWq(sr4rFnW33+JxJ(n#7r(-oTC_FAhGuM%{>L?lM`I#@(teG)oZrmGqb6y@rVI`~(p!E@)V@dHQG;VX`rE))9<nB!w@1m^!<urg{|1^6J`(M!vxAMDtdW6to=#Y3of_70Ys3nTqstNUF0IX+8SWM#G|x4?gIBY65{Oy5`T6gSi;i;pH@R-#EWA??I{tc#{b{Wfdr#qfRAmCjQ%t%6z8zTb}|X0eEWNpYq>9-&?*QELE(k9SDEX&spCerF1(dlQ~5Fp>S+?G2(b{2-sFq|qXzWbh@J$n_cif8xTG6_`^%#^1`vuOk6dK~Hbo39Oei=j(c_uHQ9J`BVk}I+z4apgB9~YTp)x;6~i=NP<tKdA{UT^F#;m7bp_t-y_CX=Joq0!rv(Vbk>r114s9R$gu!GBY?HQwW##-Sv)IH#)tOGvf?^59eDknw5PT#7*4TrrfM(e%t>@`)^&h(HZ}pi0cO_6eGE}Md#TF)v3Rfza~}yX!vbja`qJ!!85UgP_vI27@c@w3sJ4N`{WT0~2ySSAW2XkZi1V;I=m3)8mKuSOcCBYI>KiDeCb&>Q>tFcmo)QZqM|B`aczUQ71bAn_`{z4aR4k<T$#0+bI7YGjLw{HS9`c8k2nZ1;vmoXvP+t?t%)<uG6Lx|D27n$Fh89R0HW|(}w~zrdsou<$pdBZLbJ`8tzVj}mYsW|kFvbdC!HEWvG-o^;FOoGLTm_cxNkxT_A-Y8he%b?JGP)2ZPs58&nhxPla28guPiyVH-j^lFtI=mQ0sePSbAT(}DjmOCb&}ByTJya<eFw9jUKU8mjJDs*C9rmv@cZdzb@@AlNLhdC)0ia1)&db=kUKe@_ud<Zqb7BbQ7!7&IZ~Yh!`2mQ6HS^G61&@A)B#F+E!4a`ujwm{QTGl_e8*(~JHQtz1l;4^sfAe{9?51~SOEX<mWNw0?uBz<dGYZ7nf?)hsx^emN>?=yGaFLfB5drMR<CAjXSVhi4Rcm)tz_)U7H(qQ`xpz51HA*lr6>L?&X}6I-B#%!f8(miET=o)6P@JE4yQod{~nieI+n?rXj#qwzdQ6{8Vc-*JOC_eg3&B(P=?lVy^hhsfAxUqO*oe{e`WcrlVwvS!j%p?jIva3{s+r8%LlGf{KMec0)E!XHQAGd$^XC06zVM~lsr<xJK;Lxi}8%wbR{8rl8OIGD+UaQWDWa-;cfj)$VQxQ3KXX|R_?|+{Pz*N*K0RSRiO$pyYX-WM95Fg6@CweiAjxa*pQ@VU)ULQG1&-@^I_r#m^lPm!OIXJF{U)dV-~`h++W*53IPaY;2@VzTV2B9O5@W9kwSI$^TvB?qZM``alSk8tQdo2dUH4`F=0R=Oy_;i(gd!$nME%!N#^~SE*+n~UUbl8cTzLA6z`z8S$;VMZ4{z5_O#501fAqORFSxd%l{WHPVbk!i@YD0m&*@`5dGV@Mjo?TAF@Oer>YhMiMO90ZX<7<Pq*?m${<^O1;VjIzcod%@S~2#q|aTd8Pu6$!u3Fh2hy<^vqfPKy5LSheI(Z5pYm%I1Ty^^u>b(Bc;;K%NEE@lrvLQ<{ouF6YE0++|MYllaIET?9f3-N<xJb*Y3}tw%+KhjCYF(-r+1KfFwIVLf3WQWyvKL%gqeJ8py$mH^4%R&f;&zFhB_33CWHHU5QbRnshJ@NQaajtW|m1t$<F5aLpr-tR=)+W8hQe-upPiEiWf9^Ffs3&Ri<i;k8(;N`cIfJA?i<9(aR5(3=NgaBkbJ&MwpvC1*n;5{Bq?8t3(xr_DkjS%XebV!XF=%K%i@6>9cK_<_qkHpz>|`LZWg#Dm2Hsv;t$cqC~sZ<s@*ggbC+*XoL&XB4@jzD8xm7b;lmRYHu^)xwMsCV6qK-nrttjxw&!lQKU9O@JudBS8;QAYvTNcrAYf133iP{-6Ze8xkW1|TsE^WR$bL3S8XGHt{+o{KnB!t;nEPR5_;(4ZJXCOKr*rQdE3D!*m%OnEt8tk_H<lw1{TN6aMQW8IO}70JT2Y9SC?m(=q9E#6Hdee2s(h(Fl;@`;_IeU>rv$H62MoTKgHu|DNzvE{2&qRJjr6ypSYKqOwlytr1OKUY@%E82S8Pj2`n#>q*z@5ipujey16W*W!=shYtab8YlYuT4cdnlAS~;@Sw#L=XA$W#s2LSLF_<0G5cPx@PM2%GbJ1xtG77YzFTjepEQb848>4@=H1pLbQ5H5NAmL9`Y1JS)6=K&y(@UA4;WoMOF1k`^=vx;Pf2!pzb7qoV+add%HJ7a%rt~jtfX_sFx%~KCwT!l3352T`jL7YyQiO%K%u-2vViU7la@B!`5WnHH&;D>Z_5=K7m*JT50I0N{A?MrM*)VE|h^771D^Zu{sa=31a&ZYYB_4OlXIyf(CnlDF9j7p-su75On2i{-n_853xShy-(tau}QJx4qy(bauiv~ioZXR`T@uL50r-exgGH?!E`h`*L#zYT2U&a7cghh3|NSp!U9%BGXubxx}cBmA!^mK&W5xK&|UZhyfLl4un*89c1Sj-OzX}#w?`<H&{jVWszLph|R^C^p?@`1bOPLvI}#HRjNo8A6S#rk(_Vy?5Z-~4<}w(=&;mH^n`#puo~h!a^cu)q3EBVoZz9_>n@GMid#&yz3q>r_obi3a?xF@*QBzRP!)sWasvtIW*MMQ~>NI2{xhy=jY_!DLmGdC-J!tR$UdvW^V5hGsM`$88m=sJ&XG_np~?3ScK75X=P7=CmWocnpxiYUgPQp$|g?%qYTkr;J=bvqVjxSq);~F;e_=O-lPT2y!!`Yi7{^i7zb%U{m?p6daUgfLJ1^FcDGUaX`JIR6u$lSW75D;qsFm^1>iATQXqQn~1JU>9?Vzo2|W559FX3!mZm`4wWxd?+{a9#Y(NgAf=VOTgeaL9I*FCztvZ}n@)xQs+y(0q5QS~@ty?v)Mfd)M<FoY3r^gp=C6fQ;q0soRl!?Nb2o2i72y2G=bd35k>RA0PTZbk<>KtEY5oD8lqjQZzn;miY$kM1`mT5YfQZH2YZjJoXl`QT`uOe-3|In#4m<Mf_44lTFDu?mN+ABmkU2OM9J50nvu5eustOOz2Ja7JBbLobo8rj{$548C`~F}1fCF~xW&BScx$jm|A~|9xyOdC_w4!q!Guk&k^VNw$9{x^KqU`&%WZrRIEdT1Yar8Q-m8)x^7^GtRI3%Fn;VS}8Yy$8j8o1TbKha=i5q1q;oPOk}6vfRMI{0yzHvR3dHT?Fj5go=DLS!S<RB6N~Bi=SoO7lzYkD&P3hoUgPevYN1=`MN%E3p{wT)NMWAGH|ISJdXLKFF&81ox;a&D;;-Uk(pZu5MDFW*O+0mxkWoXVM8LhVe&lWL^1_#Il*DqA3LO7eSE3aIjFU@KNHDKMsIC5g^kIaudOn4nI~aq@@Pp-mJKh{r_R(og#Eb){>|8cN0?qsbnp&ysK<3Szc9csf{eSkA8#0z*6dafNN<4z(%F#HION4j;Ptq#H|_Q5X+frCScfR^!s*!bi8B&<DUGKF<{8DzyvB0>bJOe9L&N$p#G)(FKlvm$YBV)tr}t+v6+R!M2`$4gRuODVHBaY05^bNJ?A)?`{od7_LNIbJoOd#QNLxNZl^N@1q$Y;KoeJfnioZCJu`g0@kRVbz%l{IRp1#xL@=Yv1r4fvO^D0Ke==xzxrGz9bnco{lT$;b1d{UB61g3~G=oiOx{0JufWssOZ%&xw($VD*YR{<_l=0e5!eAZX^mqeGK<zg+;AoE9@HE2=Ga^`l4t?_HzWRj~r@oQt>RwAQ<h1+kPi7AhxoM}AiSAA!+Q<lCj4^uT!vT>4Rs%l+YDEZqMAQ<bpuaJy;*Mc-c82<C$S##7CG(mL7^C0~#RLP23C(D+F*k}sSbME1&23`(Pz#!DbdqK4=G`c|8rUOfGLe};&`lY|l@}XpCwra7{e=qJyf9O4Q`L?uLgRpZFF+tjufQ+Vum~JdUG_xn>QB`K#-j}cN}xnj%7&SgeN+qRjcRW%GWXzPAO21<NDSAcK;}icjeJIU4hac)Zry9I>xvxnsN5HHU0h8VK(E1&kHl=rwAxRG_!c7QNH?=DW&yO+^8ww=kB{qW8J;MT7hN}mjpNWYOMaIQdv~(?uU|&EZ>0eV8kAy!Ip2oI%yHe@225XENuu!Y*o{4M<R+^-Tz!2UMc$zEuNxrpwg=C3EEgZfR_};0v#ta=AYh<qAq9lY$wXCip+UexS;&P&C1EtCS}41)fTCsZ1q-BkaZyc+dC{8JtV=ndI^Y0_(j2hhfK}$vSWron^K^J2p|c)}Mn+<CE+Zor5fMw0rmIyh6bGeZp*AQLOJY(Nbg@_-j&fLZMs#C}RJxVNLS{!aDxtF>(8xoCB`|TW1f&Ew91dqDFjavwF|RNyaWWdm(`gopgaiX7@c~b!lOf4i7^`?P6i-Jf9#5x3l8NT#;=*HL(b2i_=%%9^l1u`Hja({;#AQgVkH=%7n3d7%x}*UvE-WnO!leRX`Y5I@*99@<Q0=H?B{01XC|n0H6qDZSvY-Wu329b5c%T^>GQyu0%%nV2NDmqJoFb!ODJrT&6$cAY7ML^QP?Q5P1~Dl_WI_N?Ot49V0i;N!sTPzBMw^$@jrK_E2JPNT3EMH;%Cqmw7vW3x3Pn1%Pp<nH<Gc6&&OI6XJ)~4(bkI2$*>$s9O6B!BZ(N3uotM(EzyR%lKI%aMX#z#IW}u=41NCheE+|c8F(DBMkpdT0!i=z!QqV9RlO1vJJfsM%_+&65{0HK_VarBTD2QH0_#nrX&OrzP93W5-;b5X7KF61H5HV5lxkM|%wrsOo)Dn3!6BHCMwr;Z%;CW;Aa`2$ZFld;Na1imJ8VNMiwIu^u`2f}l<>4VUW@GVr(mn3W-TvK=FQb2K_y4@FWBkV)W7G(F<%7=8>yX*KLCMm0AO1TjW9-PxuzwxGh3*}{i`);&*eo@2jFG*W-7S=lm!0M7_P6ZH?L10;cPyd9w(s3<{C3d0U;cdKU;1|MvUKb3_4#rJs)PTm{J5nzzjcn=pY^kq5<a>AVng2tx%pi`_ucSSD?d6*lJ_F~9mb6k%I58b`@hP%5H6kLw%fE-8x!@BYWlLRJA+-Vw~Nw244E`9rb-qO1{iMtx6MA4mNZzHQwFi6HYAPnC!176xbOM5``OEOfM{rK(#*c!k=;MPhSHlKd#iD~$@sj#-O=NAl<w}|EsL<_^PUPY`D90s|ApQ3<3@fR6~fMot`h~$P1Je&>zxnVMrIvfj8UI-PMykz4Z4_}=bu<|WBeS)|L2^Y;d>1(Pa)Is>i2pb!q{{whf11emK?s*q7F8u7{5_6f?$|CM8lK3?$Y%;+xU82POhxOqa6h-_-OBl+_U4O>}A~U^tFYRBVm6U9$n`=T}Q*?J=a<F9w~|SdsP=bUyn-n6fzT&uj%eG``Bz^ZD#ScN`gKgQ$NZvLiunD9{tcc*@T5`q?RP9B~WIFZe{}0NOx(Q&}U8-(%7db)M07ofm$xD_;vf>JVLk8?WPUZj`Nr^QbXj-;=jmHLT>Bwm-nH;fi1K2=wN$qN68q<B!uy`j|n4cfM|$@hjws|4h<5|#g}j21AK4~81@u4Cf=TH6IWuDIde1k>@F9&j13_^zQ<R|A>9`??BC{oU>PIi(C5bwQVsmfOwx;CdGNXIxXVmBZk0MVv65USMr8MGGri$TL_k37Z?A+h`a^d=N38UPaMGd=I+u<{j7>l+1k+t(zilaQ%fb2oH3-NA(a_Kbia=6`Ih~Njpl<s&CBZQC4s7eHl_-xVF3AN|qK=MF!qkm=HCua1`rvW$wjm|TE-L~8hKB$uRWO(#90nB(B8&?|=9(uB(51RykLse32TM<zXp%mbc<AQ8K$+O&mTCwyVS|WmnUx`EHFE3d4YK#E^1+sJm#Vr=h6x2UB@Br~w*~zKBNB6NCxeK{6cL$3W{3iVkipqZcU8+s8>><X%to5i!l4PdsA)L@7_<z@RT32WH-*iZ8LFW!EG#~%L0vSe%Tx_r;7TTBi7pyf6s($P8V!m*CLakD)oD>6KtnLKL4`tDJfZ~dx~C=j=*KyTB0(omA}X}vViOJusBkQnW+qoDif|y32Dw<Tkjc!BKItS&iL|jcDy>9CUaj6%FofSW{21*4%AJ=d>UpBzZp*0ydl&ivKS06<SchWH*`PjKqAkODPU+#oP)HLBX>POvMR~jwrDY^!Oz5+j6bL9B5?Ii&AVMmd_tF}rHI+7(__SR$T@$xnP*pK%!wjD5+GuBz>(}+Tv0eQynXxDJ-6q9}lmj^&#{MtVDF>=p<8Yv*SbPTA7#KE6AC^nuOYx59ggWM_-kjjyv{0=Nm<@yo=k%D<W80ZZ9K77#<l7$jWWgTB*CvWhQIaN1#l&=?yfFr=JeP~hz$}TXEM^UcG?`{ZHJVT~IUq(wWgwMCguU%b0cv9II_BjNN>t<%Gg&THpjZafGNg=51C0ff#{$NBs-{RK3q!g$Z)CR=Q+AbB-mr-)X?m|EZ>}t*0ce<Jr-uPM7d#+LSRJ+d!1AD~CEA*GC1EfR92oL5JAbP@C=5kiKBlFi9v&Kzjt7@arQfIpi)b>9vWRK7#b$)2VP}`#uUg(`UdMXnb9|0+Cma52jNP%hdpqcwIr>Hjqx7gS!q&bFn<3-pr&6|Djei@Wp-g_e*qDZ{wBvq|9hP?^{-u0zzq`e6m2UUTjq$yQ&Mbf5JC^;C`#Jo`&+qRge6sCwJPHz(z3&I;)SW%Pe)kAtg#5ko!FC+EV{iP&p5w?i`uH*Qk06xppt6SBw%Vvx{EOxJi~G<e<nO4@2z@&nE2I35@;!8L2c<h+fA5&Ri*MZ}6r*g>+p=dN-OEt6Txz>b7D|4b7A`+#k*G&K*c6SXvXr{AGGr(r0r3yId&&LV&)fAs2fb#Hn<NrO=OkR$sOw^}7{|viJHr2O*&C&^bnj;fA>96#&RO>M``EH2l-$g6W9qjX_c`V-9r{X-kC~gFS^a~;kj{7l0qOUT@E<yMUVr>tAtO=kZu)k->#Okk>dJ6m<ZV6^c-d^RuWbShgsPbti+uOiaeK?KU#t4LNxp!{#Op*RsE~mQ<3=Rp`nSzpJNDk#j?B9;UX|Po^y_Y3y}rJ^${r$`wL)ZWzKy$4P}2ayjp0HHw!9Ca><$>{^1xJXRVm8pR85gfW}<kiDBVgcW*|+T%cM!FXl2qGWn*%*ZA5I6nA_+WtO>zlP0du?<e<r66{l$%bECqR?QWZ!Sz$h_6DWc{s)3w~I5VoOG7e`MLaYr3hvw4Z+%8xyYE5V9S}afp0UH4<YjM_Gi#nZask5Tb?&YGp8l8^fD03sH;1jtSp=n4Ple@GHXhZry6aDDq^MJ7+kgO^4QRy=^W@T<LrWAk$MVRdIdn-4-W$aQzrKhuIlSDSIh5#N{Y({9-oE1ugpwT>j4qN5eSJTch#LvEunJw715w_OtqrMP&h=6E2xRKvIp3f0Nj()chD++*7noNSGk%2TbBtip%T;w1o|G`gu{m{9u^2Y9uGWO%xvt5jR*8Mv3t7=J$kv%7UOE7o8cGn39AU2t7B8^7#A5o>%opbX0Co0kLHAHkbu*1Y9JM`$2h}Vbcpu~sAguSJh#2CLP3AAg>y@r0^49r9ah{tb`57q`I(hIXF7?^9awt#6sMjludBu(Q|F)KJ%b-+XN*kndF8l46WOvZ90*la%W9pp#&@b*18yodI62lwKG?GO*{<4^bV7rz@C8Xh#F{mB>~B0@yzkO6Hl3wkMtVK$IvXu?vEH7$0rG(aF?A4`c!n~Oy&Rwk2afWU~zh*W7Vl&NErXrh{-7!H_ap|fCt)<FjdgbbT75V56Hp@xybAk7Td6a+==07IydiJ};0rlr|b_AxMbeh=k#H;T!3jL2<)HA8TFLyR&)dgz99k(YW-Voj^y@#>wFDm|8(j3tIj0}+HFmCU_Ln8Zs}rZh1sPs6bE!kUPhtdb--t*T=2JWs@xXHw>_fvR4xuo#PAHT303)mC6+JP2Tt8%6RM3L8)E&nwQwJ%K1N#bHo-z^OP>Bol14DjB9amG(Zyt{&E~eUog}OER_h)Nz;1n*1m00p;=ucI$T)iDDAlibW3QOq_2kN&h4j$O8#OxgO`@#mUiRC<arePJv1R5gid3nU+hMBUg2yG?k^&{C-i+HM`u{Cb!sXJrC-j48>D5Ee}Oej$}O-9%wrj9mt}#qps3IC>R(R5<86TZR2kLk@Y?K9Kz@y7$O@68EntBepheYjhQ#z?tqj{IwaLJbRdD?A;3#W4+tI@1@t2_5ZbV=ztVkcbKG4LSGgvT`)CP+m`V-_1i;$<m_1yVVgaY8sFZd(Mw<Zu008qq0303@2}A;UKpuy2I{9>>%8^M<WYjP<8d5PO#Edn_7=p+E3=9ke2?78BwQvlRTO96jsMwXA))l-iSw)r9Y^+ehau+MpG$j^;Ved`h$Z+i_c(UvqLGVL1KjF`i->^8HtEXEGuz;}F^FZp7#1D!wad?+&<Ni&2wb6L8GzDT{vFQJ*T#<^#m8|7t6p>jZf#P>|blod~J><NAE2r1F^+)ahhohP{GMw&7(jnWVuY7Q-Kj1ciZHc!9A;0EO_L#6vXvpHkRb9&DxcFqHLy+Gy4%)-HDX{kP$^AZ`Hn~23U5~n06@xXm9e0;LGr?Va<1pNWVF1WJLg6nDY&4-`hZpOv^fPFD^588wUg}vn`no%TKs-lzDJEwEqPO;!)~=~x{>6ajr1Xz-N9&(s-37?&FcVL9GAt#8SZ*|p+ktzZxb>iI2r2xm#g4_*XyY_f#4-&xjQVAH4YjU6^vP{aH53Bmu0Jp^k~0Muet?rSdy>|}B<@+;YT8H-?|KXVt%QHFBnL|FQ&!2EsbZHP>CR;b!cl?wkaSH)>ClOH<S%&KL`w%ONQ|jZT9Qu#{KvpIf74kHAD_^c%3<)U>OTJBt>Gm|uE(K`>qKIMJ!S-+c@J&l*=&RFy5w#Yb<u&^^|+)vt8?_C&|2Q3{G#F#Cgsh+IAs<P-Lf2uB4jf#2#Dy6T|I->a{x9A>r0BRLQsib)?O_Nn%{ANvQG7i0=^+D0yZs}BDR--kEzb^N`QyO;s+F)WYA?Pc|gH-eYpfD1+L~`C@qTl&fP&J1|2gq^LriU7cS>$Efp=D3Eh%=p%rN^5P!g=Id79WW|yB7)Nm)+GN%RsrUZh5R?u1A6BU5z@MuMYM_ei`bU;g#h|fklmER&pHT(f?<zsF){0s0rn!o`StHfT6<l-)Uz4*5{2~pVnV}*9srPAUZ<SVsydH$F$OqRauL7|jKQvdG71B2qEVtt?aMRraR`p-5ybE%N-^KYZJPyEi}Qd2RC%|G_rY}69EP!(FeBmB!SPa;DjW{a(utjCgDUpwc^Hon>`C+YSeu4P-J?WKsKYI6+>@zfgEQ(8a}!!~+q$tq^MR|HaMG$u5O@(r)|wx&H0bQI3{bM7VB4d6F|8zcvKM~v^?W$QhK(i}!dv#2S~;yqwnL{_>FlKlM@uzsH*Tk0x7hj~#M^9rskvX=eGBwb|Ny#~Rz4)V&l<Wk3&8h<fNxfd8>pRrEZHT^w>afS-z-osQhxFjh4ZSl3j_5-WA6BNNT;VRs*dWNG)tw$o>V77X?OARnKhwTlk?GS5k&sA5!D?q7sKB|aorsr*OO(!N#tw+LlArf}#f(yi9CL2xB5LX+MMoGAx%@uRkatb*nl9mi~(0->7sjie079bpHzqh!bWhp{5j?i^8ccvuM^M9#41m|RHwDvKPGmyF(gq?%;j`e^+6G1^saofi@!N2Qfm0F{(6+fzF`D;@{WwKMhS-N)|C2KORTo4b)t2JPGF#|v3GP}}5uN?S>`Y#n)i;eLLJBe}=8{~C)V<b;&RgkA;mNJ+bPEj8vm*2w(De8<8{_s5GB_o}`Qm9Cgn|j)%%h<RgF6P)JKY5??G0Iq>t+|y#FyVsYxNT}lCv#rP-}W@O)Y7Vs0v?C3kkA{m1zu02n<VTbLg@IcRRS=b(AoEcn=AU}_Zi$r!R_~pc_ijCU8Phg=><+V;3nj8fIK!L6F?1`GLYc<TUN0<9;>17wzC^K<|*WGrDgKl4H9r^=bgf%&M~xzC)}g1K8rXo=fqQFUa#J<3c+h}UDrC+5-~nGFatMeJ`Dvy(O+fc(YY1`%qqcH#W@#kaF0Z)WQh=nfKW_;+zs!-f=YeshbMKats7mgw1s9h2^poua6u|<?$PXB(7C4vRD^V<AuEEO?3LjG^ntc=MIRlw*x8mHjAz?7(;Ar7XY^X0rcb6zoJG%FV-D8TEzD*w7HTwC$$-n<Qn*e(N)vEB;XP`Ezf)4|4xrU0#`SHE$(@yzG?KFNvI2r(sK$6PWLMaEuW3<XSfwtrR8O_Zdk@*i6u@~J7{SNg+L+#`TRCYDm6)HU7T`*Voep_pPOz|9CvyhB_C2Ir>YhZ`6Uf0nYTIh}rc-bxikygNeVl~DN2e)-r){=o^7+M~z6!OL;pyY9WL8rAZBWRd#)uA|iX~6NZoBw)MOZXFsO1=bb<#K(6{3UsW`NyCpckCGFg~fk)@AwTV^+*p@w3V4FFt#NkB)WgdArERmdiFlh+9x1Sh>L0Pl-ZoZTkvs4XYH(QzttfO64QNjL7*ZOJm&1vWm-HS(zsGo9>egkc*&5?S@QPI$Ey@ZDr=#ttJr$`Q_>*$!VJT6WW7Du%8lO2kP#@P8UPnWhaq}FU^uW=Cr#_zpWhFWb~Wa#a9CeMhD+Om+z=`Dnz?A=egZww^x^*$@HHXT<<4@*TuIIo+}d~-hLZd=29Osyd{R9gi`#iEq?bBm1SAN6WaysUF)@_4Xv!M_*MzSQvc96{I5I2f6AcUS7E!=jYm(?Ro;ptZ3i2G`m^_}L2B))Sw30Yihn<7=}*Zvg*tuPn09yGNiv}T{#LFvx(XuK&wa>QkfP?vm5e>Px4951>nvlbJyM%{<y6|VU1OxEU{nP|Yaw)z9fB^xJkSc&PN=|m#I26GWF3`N$e~g<{5qmg46f5fbRZu`>Q6tSLuX@!^X&Q>6?ZNiB1sXaDEF@<E15YYuV>1CG;_*GTzfk+*Y=zjh)9~~u4d_Y&<+>9DBv!UNO1|c(?rsOg*wSg#j~#nA_O%=&~#ZL0LPPYs!G|}uqLIsxNyL}6VlMFLe3vP9XGzx<3X|LKnf3zho{@gN-UWo9gWJIr12It<AHZZPV+cyL|XQEav{c;cfZOI;!zgExfP8{x|j&^<5reFxt(U(z-Y8P?80r{a~8{feMx?2=)2}+4}Awue*TnFn^TqtG0FD=cxp<0@i}Ppd_G^eOZg@ci+XPquNUT-0lMGUy(7b^O4wKOy7w*+^e|c82QeMErqrSBN`llKKUvkUdB?D>qe*5roG*jhy)YY^f+nVgYZ~8fNgPoYiq}e5Pn2}>jYR(fxH7?_mU)E4U+?+NOBJ=XxK`Y9hcA^~9{OcP*vkA*%wmbx;o6zYs=DQp1cUPDmH<L;^4c-?KS{xyulG*;C!1HJp1XLkokzoWn_&Iw2jjr4ko}YX^FVSco1oAxS%^+paq%bjbt1K*VNu;>7qKoA#p48J`MWodtaUbHj$F-qF19P^IN3{0ZUZ;|452sM)nm*8`v0lhG{QFa0J;xZNnQThDpUqtlYdYC+aw1u2k=Cj2ym|t@y?s@2vvf!k=l`$$AHxWezkQ%>TQ9YIT{(OC;=4gR$#WirJDT?B4Z8G@%Dm1XY#Tuafz$g_Mo3dnl9QS-3YLyEQy$9Ggy%VT70JH{`_dRooad@H&#>xkKdK9E(5cmTO)yp=^}M{b&j`<)qyuTKSo47PDg8XL%-DVt9%ccopqtu1RPt1>KO|ALzQS-gafPOQ|ic7Q*=@+TJ*1a6cFTT)Bt!#rWR>2C$Dxvko5)H1%C1u5{Ln-2C4HSg&)X$at5;arYFUlCTt$;*(eW?If`a@Qt+ql;b=q1iS$@Gxg^AjX|qTxKA<{U%g>J<%+EsNlAn;54wWIAy>YsHwfzRf)#DT1M%I&WYXYl=ph#MAP<cJ4n<tkTr4_|Zpp6Zy6sKRJlz5d;VGh6mC{6QF+#e#I;OzN1b?XU`+ig96^9d66r&5~N^2+!u2cA{n#95k`)m~lIm8b-uWqn!DO<YKOgMnHSC$s~!^%Kfp9TH~Q$&`<4<N2?qa^`@*`k_GEdn^~(#89ydBLf`uYZh`ZuYK<v)dLdqG9{Fd9LIILOuiS3?`2)d>ww21WN-NYC`FLSD}z(QfFz);l$?I`=rvqPa!Jzp^DHiQMw243I+Q5Mr5glRXfKMs>;v?^Z>4jAL|G(|6<q>?U#`7^jS-Y;>{Voo`Q$=N#4~KxZJJNMAk7?f4K(*}9shhILW|MmS5O)aP$f(35~Y^<XJA)DMJG-2$+PKHtW}$BryDvV#z9QdLJ4~*UCcFdnBgEeaIy*=;b`voWKG1a-Op*fcug<5#ho?b5J!Wf9M*ZfO^$b<CW5Soz^EzirBl`LN$7U#OipByTp!?RqMB9^F%h#Ex0)uMt`)}dq~K-kmRuWrj$5u-ELN_9K`W%H0IE^CqU3&Dq$fImirGtvz~(fiMee&`uJ$5JNRdy}MoAma6J?JF>w#utrPvFnR9tG%!Bd~PTEdHHvRQaU&Ia3zCMGuykx_D@CYM|?L5;01g2X*2dDF`5so;g5Rklm_yxV(!={bd9o25BQXrkEVgi6hfN+pHKmeb45;GvL8t&8ODU}QaQuxzj(KVA>Gx3tKB*<1sY)OkKJ=TmRs2<JIZ=Bpr_QHEww3kA?O)mi$VH3ZN51^e({O*?`yflZ&IW$LN-I9MI-y9tLYdDe)-f3tD#9Y&5AO4fNZ?Ql8!khWvRBwVuccIb(TNXldesIf~EvOfLzks^v*l`8uz6Cs?fXug2OZIIvpBD@K$2Y^2i)3W;~Z15G<V*^Bvi3A?HPy|TJ=>Jk87Z44q12+?ZD`BnPxQ6ffW(-0+DOyTt#4=6^x8t(uH^j6N!<LbYVdVm{jbRM^?bfhEX`Ny{{Yb%6YR4La)dkDcPK?=cThNpL_0;dRObYhdbFY8`x#(XKIJ;>pi4wE323@7VGaC6ZQDzs29ZC}sfzSd=h+8?6A`lo+ToVzK==EM5d~?PX*g*nP+Pr|E-eP*oM?iQ2=H~U10X!u=V!`Kt9OiC9<%I#u0ZbV4{}K<r=;)o~<OHE_;<~m@z+ic1Ix=l3hnazRZT5!j+V~O&+qy}v+_pMzypIqvj48S0@u=m5X^NF?YbrYnQj%55o>k(*Lqb7@^eadA=TCm^d94uA)a0RCm&m5S@JY?9t5)*^h+2Gc)IJk8bZl>JKu_CE-fVm$?nOCA(AcvIQBBmUc%ngXxD}+UxfPH7Z>wo$cE?CYiac7IJq2XTZ>n-5y#mCqWnHfX;j3^(Rq4Sj+*P9Aw(HK+mn{UW#+1SO4XH)4U#NX;WStUKz=Zd?{8z4}AZ+L7qh8*v5kr;{$Dq*HF;@FpR(sT!+BOC>r=0d^QC!h5C4!BG^{EoZB}w;n5*qvJ0kH%@!sJc47+<{@<A|(;sgM{&eMpx9KKatick*qk6WKDDXH!XNn1iyf3ezfsCJ}jankJR<6e5=Ojage_7n+(cq&yihm@gWBC9{`8;nQ9+VS0NFrZ;`Dj1UVMs1hbhm_++6fLJ7?IKTRA;Y|?i<9@u(s{>%sPg6RpIn?+5-qV*yjHxNCEHa37w<Qu_ALcwj@n_aS5(=UDZt;X-%fg?aaaWe%U`JC_S%jTpo3-cHim~J?^=u9T{xJ~vyEUZsv35AyAT^HpTZGF^vzr>4;on+hWrTWNjI|F8$i?cJsko0Bg=CDU3|{2JV6Q>ZODD4u7Y2>(AQ;vcMNMHhAW6kJ%1B~E^StE!L&03(wU*4p2!yMkVVj_06RM6HzfOE*?j}aIoWs7zqf1(iojAbUR+R*n4vmO6R23Y7`n3i>RCE>-@e~Bg?ev~y+FEqciOocn+ByVFt^`pGv~-?aA_Bk=bc&0vasITHX6Ucx5pzIZz6;uNUshZc0QH3NL@{Oi;s=&<wCuV>DUGci83D6NUJygIQ{nEP#%}=2_{6RFdP5=XSo&b82^|&~5oNQn;FuWtr#Qt#18;pn{EfL>IAn-9eYT44%I1muvneg7TC{%MDyK?>;?(gc?d6n|GAE@BS?KfB%NMG+iy_s@&|5WXXG$h9H1aT}t2-P>Utq+WgVJlnaP;$zs+s?-lu{tHOT#J7tDi!POZYAfY{A@O)ZR35-;y^H;Tzr|*^@nvZvWmM0Sn;9>&RkMH4sVD+}3G+Msx9?xVR;ZK`S?a?~8ZmjB1aF1MMwENAM;m@@BaE)CjCZfW}4mE+r<_FEwCA?J}KTBBAiigbp2W+M=XN8e04nDaZW38Y74xdq{d!HP*z<M*y`Ma&~fqhJL`vW$ctvU{6&(7jOQ<Y|)G4hP2Gw?}dAxaYC`28Wp&hRopS(NHjYV1X}^b-`6N#hxgO<25|W9$pE!CJ&zLqdBw#yiJjkUFPn3X333;KN?Pk#Q+c(oo>i)qe04o<px-%h_^MD##-u$Uac;GW!dvpFTyRv<=rRHSp|v|wNq&-|%2^P=um-;I012NtcP#rYEd10UZRi{NJNE5i2y-rByqk%(ic#05;!kGVOw1V$prPm^wqX(6*|rZ+-T+>WKrg>N`@BQ^wk&9UssZo|0Y1$}4|jQXMuGw5=Znu1^CO{M_J8@e98w4LzxXedrp=OXo_L5-?nuo1D|F+L)#8{%yrx<*Cb*y)ZJ)X8(bIz^m%+DLZ882WNlBGOC?6{Yci^T%=b=3Sx7`@eSVff*#<jLt75KB&!nHpdqquum`jK;bU;mz`eag@-`eiBahCA-nD}`g;YEzCL6ZS~X4N~)_e1<l8X_&`_YF^pG<(uS~`pSq_xQNrq1}HickKN8a6IKePk@Ex>ccIYjx9!2&R>M)qmX#sjIlyX23@T_8|19hRRoBxoyc#U`O5!#MuGZ-q{&3Exb#MFF#6H>%m}!&CeA&lQh+K>@$#bVGS-(!|7rKNOLaC$%sX#XaQd^iFxnZOI)PgJJ8>|e}uEk(-tiI>GN^L6DO8nPAH5=HHRGt_58@E^ixh3WVdHlOi&EqMxH$QX3E8LHiu6^40y4S@vAjZnWRQf_%1eZP%3l$=M_m54C0f9i+?_5DsjX}G3Ld6&uK^7~VFG{a7mc4CEdAIP|O*1i{)q@;Nl5@(ypLN5#R%OfD|5&IiCw=ilf!1m+)tbl2r%eU_@RCL0lf{aUL1>9bRJhqw@J$0sJ$g)?cs?k+NF-qLZ+<~zMzRA^1yjUeF9Q`Pr)fD|hLs9$Y%Z3P`o)l&Tc?%JFZV9OymDTbwXD!5l8I;xa1d>kOF+}$02B_C6hUEqZG@QM_efSCgJBq9?|X7FI?5-dU1~)i-J>L(%kgn(kYMQmmW(;HC|aJ6F{()L#%0&;Qne%>a2(g-Vy%=rym<W{fwHJOBhb%`fq4=st0tt0{L_v3pqoyQzzQ_A;2*41HZnL)GV|h*(GITU>7jmAwMNoinE~&&$hFXTO&T&YPo^)*iu#W_EnywYvP6B--O$V6rhX58!s+`G<3b!Z#*+OA;5m2~4fasL;x&Tb4iGyFEpesXONLc?mpAwX8Wd(qn_+*cWMFaa$EZ~gyg38Z)c(STEn*mrW-7llWl=@oVp$iXt|B!OOa_;#WFI1mibTi{yC;xzu`IWi$XES*)lG07s%sVzOW;KYcGHXk>l&qiU6)|BG=LRU7?>4wyk^_nbiYrYmjy%<>Bg@%>pj!_koH0|`2-h`d2_KP(RkVJB7lw!I_xl>zsNNeo_f^!Rw_KRYJ!O_&2&`vzKhG!EX$?X@AW8~X>ig57)lI2L=rXr3~S9nY|&{(!Che!EB``?y+=Oz+#W9FNt~1#0c&eP3;IN<HKZ=&vQP6>A116+PFW{r4h7LOgW?hFTrUML!!$=GrdD{SaQazKdXsTdTAlxk!xn%}26!IOdDu@E;SW1T;jd|O<%MdU1v2Lf25K+oZ8&6HpW{O<EG0{EKB~b;xQAyNf+UZ#LlVhAUI@x0{SBDj_aG2dFTBcvf{A10SHa^^9e|#D@En|C$O$_DY+#{S;gY1>PvapX>pl+TNLa)Fq7D1wUU4)g6J`j!hW8tRX;rX5<q`x>K+bOlf)eMuOD6W=(?LQhR&eAb8vQ}pcW6^0#_y9G)y<J;WCObEaU7@<nh=eL93MS~xfH{hsiWv$3mv}SPvxwJ23CtXE_`*d%uXy~w&Wt=_7x8vCE6RI&HO{tGlWf_V83F{B>jp>)Mv7AY1Y6@l3~+;{W$@4p4CadthycT6%acpTHZ6X2go+u#MAX^sTKe)PHO4tXyREH00HG55{2}XH#6nl`LqE~vOn-)!RPK0G{WmLk)Etv_D%fay95E+TYfEL(_FwOz|9qvziFIdEE2?2JiFDOlaZwwKCS@;N_o3890}DPoW#m4eLZ@a5!M$^$V7<V?gg?mj_%${HQyN&_*R@%PzW<s0A2v=Skz0CD%s53wk4p<BlX%Us)(=CUOYKhs^a07i^`RLSS4#yhfzld4D4I@cS%4l+Tu7V!Ec@ReANaiea(VZzY(}Jq%ufX*$vpOt6JYW{Kh^zS+h#@>}uew^nVJvlgo`vxNavh60(8Z4=`xKsFl_dJSx((eBf%GMk>LK6A~>ARgBJ6JoYQeZ!)}5GsE{>O9FiMN>LVRb^82O4SZioYPeoI_I?Bi_-Z5--j-qog>j!WH5av!COTi(U31O}GR-7%oaui`9eY)OM$rsyj2tE&E{o#m-hfdn_T|P!0S8Ps)T?-9!r?}hJ*^;kOWmzRs7pXWi^Uew=3wvi(4tfZ1WQ;P7ipa*<Yu}|9CNY?HC9Hqq`ZBL;6XEd-~+!ixamqIFQPZKLeDFhT5B?XT%GSM*7sYZS6VQ2nnYy_2Uz`fP+HpVHcOT+X?IkRWvsFVB_-=bMPvrQ1J`&311w4WuRCx*2Ut8J6WCk2#XT52i-o<~iJD@pRF}UvbCqrp7olznBf!NR2PK(wo$DFjXqV6N8%(FwQNeVU!h#u)nuca*yatTTG_WChOng>t0Dl~xHUq4rA<55Ev(5TlgJCfDFkj;d#91pfie8{gZ;L1%q26njU*EWU7<)z<Btd7biu2I#yC&Z|jzQ014uk$B=DLK<=2#`61J^Q8YR9{VtIO@=(HWW%SwAhDTa7278G;kvkdX*a)^=66RtXi(CQQ02=vOT`Tv4rr`&=zVtZW(vjsyQHv&H2Q9UpC)z5)$|bql_r8}xZ{94WuE$hq;51yz_^)d?2f)j;Ji)>%U=Ni<qlsrjic#c?$tJOrb*UUi*5d}#ZLEgdowHZ91vLW!~hP**kPGT^RxN4J&8|4-ETodL5XVB$qIMDf2;%N2s25kGC8_xit3@StHJCPXCnh&SqOEdYCSP86Ya?ug6XD?yLeJ&4{WJ)i&M#&EtUvA$x$4_Lw8VSQdSh!NJG9^55Z|6?D5DRiheKHz2?^=+tFs27*U^{$5M5%I3RL-b^$DQSnjWI_uoD|O-q)r~B$!W_CUFRX0Ov>?x_MY7NhojQ*p>3w_U{Ze2LbMMWSf~dembnVc@(--T5w!CKAC=<>-h*=dtwm6Z>7#p@2VJ@_W3;i{E_@6jX7V=S&$NTQ<SR#&E@a*#Eo-tXeVw|oC2hVG3tA?V9DVm6bx5`O(QDY$RW(^)!m3u=!zMiyTGoURPx;J9U7WU%z${^6R7V0l%eX6{H7HW8zS1(EW4t0P+UMQ^)-+@WC^g7?0aR392Z4@)h$mmkcx}}Mlg33d-r>H<98V@qs_>Lhv`}!^-aAmbQky2{a>k4hdRx*ylE7Wt;$+&&5bw^&{)m62I=>&x!+hQX*ayq-|_2^=!9^;onoOz@cxfJ5a=L})@!rt!+yW>P)E5f}tama2?;MT1qGkb&dyP>o4akbc;1M}kVM<f29-2d-sb0qRwD5BHK`vMSXwPyuWKcD*>SS`6u<nGg8s3LG^)8^n_#gd27Lr~LoQnc-p6ZPbf)%PRO0u-FIr#LWG^2{C0eSrkQFFI%D_s;8jBuZIRr$#m^2@5KA%Op4He~t?#^e9i!4tI0M*r2U2VZ9G}hI6AvKq%;xAM*5htIocV_0nqnSiml`_zK0wC@W>l5L(~0{Nbah-G%s26Q|N4zO)k~wvIHA+o%dM(6#*-ylZ>wI>AMYiJ^;7Lq{liR@~aredL2qaFg5(CJF-U#07(%PnEG+wgI%*(e2GgHAL?zU5SD@=Szvj94Jhi-`_TNWlY}H5}*t6gD!3;hX)p&!UPvtGrDp=x#_a(^#}QJj4B)+kCDpOxe)o|*8qT_=xuB9nv`Vq7<N^11=PUMkKc25rE$|EKa$XEtS&0FlCQPPtS>pAG^rxP=_(hUc}JtYAdh$gTLo}MT8t$XUw2ENMN~#32^b1n7B^M{R1{}{A<MM&3=Wv}HXX{ED+pf?43w+jKoRS6GP{z`-62h;_ri3*QL7+F<Umku6BSJFD{C?q3xL5+YOjUKnV(JlegDl4@oY?Fb!Oporw_XrZ8J4X^nm@8HaBw$kuF)59sIfj5kqe!byM%LWyS!}oM%9{z{_r!6b5vG1`!LvgMVtn5jY^S^c-Iw&Z!laHHnj^V1d6ubxf5uC2a;?VSh4&(D*#E$7k<w1nX8fy8&6o<)^$aqMc@mL1263kl|hx=FM+fc1U$c&#-i9LKlW-4PaVt5M+!<4_K*gERpk~hd4qz-c~+pclipLzGc*2hxix}x9~F35m#k7Rkd}A3b7PZGrVr)cySaq{#w>!F1e_`%fl^wai@;hOD&!L+INNsgIw3K>sa87kA<5V2qDH8T%YkO6R0Z{P<Hg|2;s3t`y)|S)11sDvu-z(-(3@F@cUt2pZK@v8p<SyIFqCh-c1371qYodoh(RX7Vhb~Q{uUi`SQtXLFYmF;YF<C!4qSQ{7xzYUUUmA7mm;`j}@WiP$DCp5>ddMP>3R4u>L&`>-;Pl;EGBmbn*2f7;cJMurG3(mj^#aW%lV@zD)#&>$*zCfpX~})=nc?Dn!_@!?Hwb=z{t;<E1`by4k9(QgC-b-Y`}vNLIeeXGzB=NH{>CH@JVy&c6D+0sE)~5A%T_UpY=ExBU!V#gs>AwO~b)-UGIpasYS8Ug*75JS5vC=|n;dp~ih45|s#11ln5R;vmKDdOF(M8*y(BA6#P3zJSs~e{74SA{=?RYUtwH4r`W+x?F}Bn7Pq>v*~iO_J~P?sTNVWAH+NWEV1_efz3wy3!n;l;&E4V3Pdpv`?O*hYc6ESv9W+2|G75=%5|s>POOEef3+(BjhGjyuW>ZeE^jP-wqEK=D><vF#^I?kHsikW?nN?Tw^8ZjzN@gG<By6gT#gtU98q`a#^J$^q3+F%9%H|hZy);0{F;Ga>4Oqztpd5USE!_ST%!%Jb4D-Q#LwTUqgzDA61|4#GkTd%0%)Jy?s&(aZt`cVE2I-38<MC_7^!i=T8gORQl)`2Y8ujR@s4oF;-$H8F(}brccA)~&TTlWL2$1h$6bZDXNd_hSmzj~)m6Y4=Rle<Z)=98jkgZ2Oe%T7&n@%`Km$tm5aW0@htqxPmPe=7ED5yN-O}i&DmH|LCf|)l_@=>`g<vC30*k*?W1Q4z4~nvfh-I1K6sBa%kBnji2!*N^P$rI6eQ93Nc_?Wu$CL&ePfA0oRtWk?8m+YK-n0eY`fFY11bi#nOX=ZEq*v5c(J}T|xQ0B8XUE7p{Bx`TzqUyY2<oQKWK5}Ti7U-9g9?%?go8TRdPI;m9x9h{KoD}yhezjU3R5<gxzkJV{CPPtaD%SL3R!?>dXyz$wUxJw@W@(hL|}ZJGeWXT8B`fy_npgY1dE^QFBPg4Nf#f)DIEI2P4WmPR6n-Rq&KoT88W0_O>;$PdeThl{hQ$@g#LizYr!)Ng!Y|#f6$WZa>o*#CgloWfw^&syI+J6QMTS}3xyNP3+33lZzWe*(U~<umcZ69z0WeagI2NI{oJ98vm-Be5Z^pN1p+4WYGMcY*c4vCsW@{c0SLg46=Y0{Ot$<$SI{2_Iw&98a(17PNN?<hWvMg9CT{_(IHh^!M}w@1#$Z3v<=c#}C*v9;irN_vx3{l4q*E<l;@a?ng&e=b16f09V*an4k8&A>VjUQtX$bpqJq^QEjf$!(HBj!=g@Pfsv22~Wj66A~nXPE9B}xjpZTRTa;5u?BJ?_%SFVdghbt-FQrt_K(J^bz*?GJe<-Cpt#mm!{qx`{s-JTBZ96A(-0C%OtsW~}w1f@?x*$sj`rLiW@4aVsVrJeEu6zK0rYD`{Q+xtyEL+5OX=Z_CcSGLFI!l=H{}y381}7=#D&R;|FNHE9%sjWXJ;EXk3~=(Zn{C4b!j7}r3js_%C!h`oHks+h+Y5|5%Qpd!HJrj#>4KW_`uf1zN1;P+f(jeVFd%k6Xp{9uy^=2c#{$I#K5xCnv(0pX703#w{~kIs?vNo=r8ek$QfS=JzZ>$qZJr!JAaIj|OfYbq52t98WzfCYs&2DZC_U{&8gGSeBck$@X;Gg@ecj{qW++|}==z}!gS#*)Qs7TzzPl{_tb3k6@VI?t1wsWq4;1GYLGBV#9w9r-Q$(kNy%GO;}VdJVkiD(c^Z`LqcHvQSyVE$*$I!K7pzQas-EFTb&sjjS!--$2b}2Tn)t(^0RO0nFznYN1AZF@}jY^3m%@xbEW>3R%Wj@v|iXC*i#BVA+<sm?qpnM8Hg%@pMZ^j&#%L$60QF>+MyaD|;xuwtPL`4#YP`Ws?y;h45f^>-zV^JL${@z)}wGs~WsVXybC)XLH8;EqPlbKrm^kw>IbI)oi*@7uXet4rTmik8aaL`;6>ZHO&%d!8HaKk1;=WIQl4D789uY25DbFYMOC1%R7KV_JNaox1tWrv7vK+);DjE5)4{@=`9=;7&Y|#Hm#hv2@RmA737T3=OACTZWd-n2o~MmMK*ECX%8xFI|!G+b<Se1_*v60cww28ams=zSY`JUPPR}4##5f(Uh2RHjvr4;_XiVL&Ii;7It|0i)qmP?X%<qilR8f=;j-vE=F}GGkMl)&(qGvH{+8-&ru!FdlE&P1;6zY5AW+tE$Sj%A#lWaV6wUBxZ!|~1iW2+u=#<YuYZ8Vv8$~q2BMgM?Gyn3pzI1l1Cb`g5r68rWK2Ey}nP))kNQ6x@cYo*RFxJCqLQV$cvnl9_5TW(3G9VsLEAy&mvHELNq>7EN{oBTAK(o<xt}}10Ta?pQ7gdTWjgic*loPuOtY2j=yjG7ThAauN<=K;{e<_xgS}`as{gMx+z80>p^z|>nDDFTF?fEK})KU)LmJ_x)8gC|OzIHlHHyvZWmP*(K*U#odjyoZZv#K<x6+iPIS^bP<J+&VOHN8@2tcog)7Km1<2I>X%TG6UtbM9=C+`13^n5r-mCrh88_Hl!=(@rpxDBd7TeW9*gsqBhY@UBDV8GW5=b7l<U6&r^?6ZL|ZgRspXYTsmC*%wG+n^lvS0^XmyDv~hDtxe!S?br={y(xTq;|QWr0c{TpmMj18EHT<kT1+@i9}i0~t~F$pY*3{JE`VFVp$6a!AijeEEKN9aP?hGWZAUa8KO^j8T<`lL{vTdP`(+QaZ%>6N9r0FgD>Y|)Up^sZ;(}ZWG_;_TfUwd1R*G>)&qD@RT-;}@hJF;TWpk=*wH@>_{d$76Z2+Kr3;+)j_^;=K>zKYEy|*2iWm;`a|J8$J8!GZZ;i=1SOWjFscDSaHZkx?)Df$75t&sS9MAC~l8e|?Eh5Eh_HJl`Pk*6{X_BnGrAM0TII-;dKst!3l$2_DRK6cbG()?O8n>2E`|NYLJ=sff4F8QE(CPdK(09#Du$5Cpk!Ix1nivCBbV&Y*iP485E)$&*VZPQY*U3w`gAXcwN(e89w0&)EFp)MoD<vz2|;ZdpbHX9YBWls>R_=GBzfKxTOUzw&w3|a=GsL48e%lhhTm<7mRK;d9=7S9^;pM11k)+r;EumuV;eO=TwdpO~g7X?~*V1lo}l%QZYA%-oENG-v7MCoAwtoN8Ek&tJ8yl+w(_$ABK2Mardr*|ysx<19xLQV`ZEd)wh-A*&R#5NNi%-R**dTa|2jB~V2IN)*N({u*KMrJCwfvTI}g%NZcy0M1_q4$+88hHP}Bo<I;4iz7<Gu<A|3G$K$OkY$$fkIp|9YcgU=AlR%<0@sn0;t5O?7ox@ReQHfFN}LE2{Sy&AbiLi@aoHvWjR#q3g)81oJbdXV0dPnlujwj1<<@)A2#y1pQ|bOYhb?)+wAxncB+HqAu2(>>#~3-Eb1_u7!1__DC>m}^ovq2;NDbG^i{OlLO|yrZk1isRXQrlvdGS8yX?2$45;?T16e1c3%xj=dLcbhVVWor$mqAqy)8wurfKh4qcTljBRgeWz_^D*KzG5BJQ=3fXlwXDlLw#dgUSu1+6yl$cQ$z6#?Aq;Jh=4;s{IZBwu1+tiRUNx-+t3Z6_l)m1EX)Q0raJ|B<!EZxZk$L2gEona7{Lo4pA5QKUlL(z9);mJzmhuKcmb9(6k5Gf{0TfolV!twkjiSQ;X$(-{xa#WyMQbMg%7wuIAe+Xov?49h?PV`$$I%C&S+;uiw$xo`OxKU@y5*hO=Pw{iq~V$jJO`3Ko7_4}@xtd*X>2L+%`qa55~Ri#b~+uC5A-EE-YUf6$bCk$|t+1xNS6PHtO!Oa@d(Q;Lm`^x17ngmTW72Mvom;H&gz5s%J1&~6eXDrW#>QY89zP}(}M2|Lg<ckgH`;Vn9qE!j-5Tv!A=UWj<VtTsQq$hjiL1e9ZtpcymrG!jl1(8;sFyDi{ScSlTVY&E1Yl1A)Xln}B2^HJB^0ls#h?GuSJcq>?Jz+*2Xg_p*Q@W%$TV4u2sTVojZ5zu?NT#_#Is_O~Pbp`bHU*rt3EzJs$wSzaDPs_PVk(Q!lN3xW_yX3bJO}9X{+pE|@=T!*XVUVz?we<dX4LlAdu0@$yZRE0x^D);2w(_g{@VQeC8136k)qT3Gp(=6e0Y3QG-X>oll7gD$lJr)X*f5kG5yFGKM1g%U%86(NBc9Wj*FBL7bug^{j`g{`*&aVi#V_bxR0~I73L_T{O+W2jO`_nU;cNb^PW@$sBunGzk3@6dXp~<{lMV3yt)0cPx68p%izD-MdO+~n91)g9yYM3+dlbNXQ1>86ukXPx1*G^~NE{is_%ebjS|v&%P(TE=BK+>y?lSR%-Q6ybE~{-pch-6Dac0K1XgDD<jm3+(l(!p<UI?1kK8BYe{dac1(bUe;d{~eTE~@x8RF1dxQ;f-1zspwgunXlc;5ybN`%3(S$F|3@<QglNE&wVkf!NAbxo~<`muoH)w}`NJ`G-e+;zGUJK&#ai1U#$ahFD4!kx`I2HsGl@4MLFFP#^F@yInU4Rn`)`71QlL_<n{50N07RI~!S^tOh4{E|Mv?KD(J=A%!<w3w3kEUh2s0<%rjk0iPKyW4^T=ozvgr`k`YtT=>Pb?J9pHx#V1EKTRCAngT@R!I|Pq5{jQcL_haC|7G1N_M(<s*0;vaiwheW>Q{5xf590CI=8U+W<Ve$o4z&aJP%wHLqQ87Q6k}x!O(H}3E~7M=b|w@<k6y{ZvhOG3j(UK)EDnhCUk}&fO7C2bCL^D&+l$fHtYfuEc!8@{roeF<Gf9Io@*#12VmfZ#E^^#`$9_DoP+!PgcO!SE0?<8t+k?ql?C%5D~h(n)wcCX3P*H4P<Igi(Cz5=c>%$qc~tU9rXngY<Ep@vi;B(Eno!eE6uc$pKa#ZRV5~B+BeKx1QC;9B^%O__>`G0td%zGwQQFL;ykdG!aQqfYryr_;kz6H7Oi@(i!2tfsUioSg{Su;J6e$plD!WAq__IdLIADGTmL#)&n)sm=o#HR^{-5>VRBn)eXlY9)=RU$(j{{{N+!^nhzt@0RUf0f;t@{K@wgN(aES&_w98xzIC#1kocPf4_pv(WOGR7D&s2+=g0z?u5#E?r6$mPH98NkC>Mhz;;DN#U3e*)lP`5QimaKDJ6LA!so5MY#<LTk>fG^(T3^}H};px_y%$9vcd1k5q)m}1!vE$wynQS_Y<x@aEQ^(QUj&b|s)YD1WkJu#qAl57sJZJ})z$L%=nrXk5+CeikNB&J(F%UAcSY7!c3YZC-uQ|slJs_3eNE+Xo;iUR03Pxse+6Vn>Jc=8G=#^j5|r8}T^mlzF8=o2Tls1*S{H6)(Y)Y@R@ZrA3Tk1rT6ba|)u%-oV{(=7$nMCGRv5}SnR;)a740+@<-2e#2fV}X%lH|675ML-?+`M#q{f<JC39EAUwfJI?5R?RM_dCOfqBfHjb%ZG3WDY2N_mOL=2m5U21{wuJXUBEyd6d}_OlSjQSxg^>NT6LwFx8n;{QqtPmq{@j>m&EG5cCtYy!vs05+QG?s)Pd0S9HorMnc93XHesZBU*viO3y)fmWRVN+jJaR>CVcu(XAMn-p8H*Xd>aDo>FB7Pcc!+fm+8yA!Ihe{EpLo@h#JRX`7I-H*pX1cfuIz=UQkHV@Qxi+Bke1*k@9h@ZT2Gs)hI4zS4dWoIf?h>b(D@`37W;vRudYz0&F@FPa6Pn8V|xr@$@>^DQa5$-L;MsAz|rg;3Vy?E+qif&3CM2yYB82cAY`}I_XB57Qmj!mvy5Ql~k+qkx8(P@b;+TB5}HlVput>spVW1ivSfhmcKq2cmsbM=JL)<bZuzCg?p2Vq>v_{TL~Js6!i>VwHbjbWXI-0*=Y!Ul!V;w{6PVfa0uXCGl25m2jvC=<iuIUlee$4B6oy-rpTz!8e`fkavdzn_D;CI(t1vkLLiL%pO3zZac@E=I0@ZWuW~#1en+O)JiI@={nKAf*Z1O?*(AQZCfZE;oABcJhqLX1XY@&B+gqPgTPsv>xPHs*Oq%9M#^>cXp<1$Ne+fur@1d|3bfD#Z%2$p`#Wf_XMz&tJ20n?pIr5vlU(rrRnKEW^rZ<q7y0-mP$shtq$!Xm&^gVuZoP|4e-N3(;2QLJKT7&tvFY|FPIFW22_(1Nmqb8u96|Kv>okZjjmuET|{l51F0d8Oh(<jBOSZjg!8FLy<pX4wp5C&eBA?vZaTR+r>cQh?<OJlD_Dp>-6gXld)5?vtd7B+h2-!c8Y#v%98-?gT8wsdtYD)N`r$;*qE->7~oyc3PQe8S@0yV!*;A}j>kig<KjY*eq&d5uNfH;T9h^3U+dPggqY(5--n5cP4&EZ<{sFfF8t2Ghq%2EtY@_-R?s|KcoCP|!q_{7$ym{#^EbX=Acf$O}uw)q)!Wiji?UDDkX36CERR-}iacMm=6$Z5RZD_9iR#?_((sm?+WGmnl#$5RpF5L{(ZK7n|)=rGvRk(oh~puL{w_U@<?E09M(Iql6Jzt6l`L+Enk7p0=mIDztUXt%wxq-(G*Q*k7=52yp}?7*w_p+=v)L_1>Z^)+mAK2A5~)IZtV^sH|kRn}fD;Ldc2Qn4wLLl15fgZZo^gnw%f6LId{`CaHF1c-OgH56x|S7LaWA+PUh4E8)>ar<cn<#5#7P*nnJ9&U*WZ*(D~M7kaDlyH<#$>YQU6B4pvfLZqpm?J|th3IJ1sJjg_Z60C{Ybm@HS#2(4BVZ|7FVQWk1pvr;lZp*dfxP;R<!`E=xLC=dGzxYw*R0vKB4#9j0k5t)~HVDms341{A(P_}~>OX2=Nd4?L$TYoYB(&OnSi>E8gfsaoNnjfZz5s2M$3OUCwX{`j5mI8asU|3D0feSnq{Ma9Gf_&DZB|XQs&}|Uo4Ycsz_43C%|sOFH(W18(Ykj!;He-?$sL?8aIg5uHiIT5A4=C`G*J`(e2zF|nK_7HR3R6FI*r`0inv{vt<nJ}Y6O&B1aWlSuVKGn?$N)6ruLf(lbB<4E`vsV080a%n)6-Krr^^K?atom#yn7GvjLaOye00a^rB<Wm2mERle<h<-ysl{3?Jg{3Ak3c|9o1M{b~S00?_{{8bkHFg5hWcT@dS%u*uyBRvgkJGDrGbLVtszN;Y^P<#4g?u5&n9=~HQ?IPc844>^2@HYR;)Gq<=O;J%%P`ZVn<iJ<U=Yj9fv0F*4OTaH3go*Q!mxUf1o_F9c7Gs5}(OWmO`sBe|!efKkkNc;d9>?IWdAna2XcZuHy><ogsYfmC)<p3}`>w<p2<NB(=eQwI+tBiaBWo_dK?h-Zi@r?72_bNR#8nAO07Z_2|%%VCf$}ecMx4AFQMZ*p?K9obOU)VOE0dqy{^FZ`agQ;4VC#6iZKTKue;=dFtRA(cUk8{=n&i`(y-WW^<VZFaAQ)R*7o>S1!<%E`J5Jz<vVlj^Qa7T)x{DGg%d0s?lG$TlPQ5DfgSeU>4B_Ho3o#?TIv9Vx#7#G<$3J{UY|8Uh`gC1#lTt|TxRfYes5`h})olzT0qj44?b%tkxfGSw+aVNWJ%@S2TeIPS&n!%-nCth)w(i#E_0FVqnNgi@S6x=CeV5O7;#KikMAXVJN|NR-H0-M$@8B3<;Zrj9rD=c3>>OhHS^m0_dC-nJIZCHiGwj8twYsRfzhy=x2IK>w@wU?ky*U&=sMs5_pftFBkD-Y|)r*Ea`cj00v>-r#{e1z2wLc*y%m(~IfBwyk@Mcb0gpPul}bqWDcDsPVm`<s$g1KuZmBfgr9oJz!T9X;BKYjPT!LvIhBA*bY5U?V;FSiV*)xl~t2Gm#aS+en(WqBBB#gia8irk*8~w?5AUo&2v;olj5WIf;$c7TXCH=5msWrK5e(KYbr&!Qe@~>=`Eq;{6aoG|ACzRXK&%fxA9W6E8!_DZNhiFu_5dL$H-IPu3$&B>-6k44-5^@{hZ{i;Af<bE{Fq2LhH>-=dW*TcT1j+YR`c%c}5U&z0!;3ppN?4dilZ3VDC-4F}-}*=fM5(brIp6b|v6S@k5b^`$!WygJIjj{*jn{ddwEES;?<a(qC`%MfU?A{V=Wa7(M6lr@gEH*k#pGVBO6Y%-WWh*5((k}T}uZ3J2xn|1VVpO|tnq4WhJPUQ#|F|ux3jTQ1drgHU$xGnfLg#{uHmC1-vVB(1R5UJT(6ylB{CXSHw7QFIR!lfciuRg|&&!J~YZn|p$top=p!=Z%M4nY`UBORD=;BI)S)J#+_xbn0TUo|GUi58kDQF|hK)KleLZK!vdQdkEA(Q?P-HFLhSOwdFtow=ecFd!0g5NPrrg=T4`8@0M>xHQePE21o;@9zVnp8N>c7cGkzJaV}M#nj_uRd&LBV0t5R?loSq75?_+B0+{-C;e>M1W?l20cA!1=U)*|LwUpW2L=2Dml6k#wE?%H2pA<)F6j8<12k&pN)gTZ^1W<#hweDC?cHBQGL}Ii8$oQ7SAG2xOelRkKEaC*TL?@}!SstH01d|z@BYkwwaBq}@H;R6ChiU;=XPwtLi2XvJhzCtv5+Lj!}WXI9R#{~JmK6t7fijQ>PvB@khP1ACxSeGm@^Zz%)(SFfJ@a$Qz#md`dd~U<IPJ0UV`CIUn9wgprOl$fouScPu>FL^6Yf^^32S0%4?aoMREbsmo!wSk$Unk>=ArAA&_PdQ?$j<Tb4+n@to;Z%e+yGNdz{SNZR}7oxZZOkz4+uEvM0|VLW*0_8yOL%u>xW43ykKS%ZTcg$puX{dHuAH{IL{0TD{>Q0)Yp`h6Xg<iwdR2D{Sl{N_mB4UYRhGBO32Ymc@PgxBqvz0qRl#K$C{HtEZ$;_PDymy6-`7rMB{cS=<3Uu7CIa_s~4L$e2&7p821=<6QP3KDp?_@r?$MI&Jf9jyB|r0435C8kU9KPFc(f0W$fl>wMoOJC5N)h;l<t9@XAM3KWL>7;rdKsxZw4?hH{QE560(?lsMZ7k%#r`dR05CW@ol&1f%*f+G)sdD0yFx7^Y5dhpP7mJc5Ujam*tCiUK+0sAj4W1ElrO;*Tv$)pCHxV=M9T&##y=eZ-%f&W77;18Omoo~*bFz<Ck1Q_&K-BmRhZf5e%E6FrCf;~kPc#Mz;R-sIv;NcIoB$d?2CiO@#1@2}tl$w6pMjo0_X5Q?TAaajEaPCWmmu>ZgODf%FBS3i_dD5J6u5L*jyN_<?|Zw#VafC`A=Rmsys3~ecjZi`>8_v98Q)3iZ^tVKN4_Lrz~(Gz2!M#SnjNs2P-NbMz@!j@`J%_^3SLyp#ksTO|C9+bSD>sM1ZM5cmb8S}(2NqP-uzEQFO9BY^pxIsl$Vj)oG9#Xy=r@~)O3!-*iv_R8%RTJx;PTJ{?5C&?T)@Y$>F!={VNNjasNAr2$Xo;?$_mr@QRFVvH+8;Gs3@x;f&zGIon16(9(^KWQObGdoYGuTOuau{x}#le)XC+&U6<Nk1tEhKZsTtBy<>_=HP+aJ>t?87^O|hD*+AL%K}s;IBf{klL=;fQV**@!6Fo?+MW=&&WSVnXP1MZdi1w^V3Z;^Hsg&@JH+5NE<F_H{OHNy*=^hTZUmZn8_Z@HjL2;AVU4_Cm8<gfmkcrk94L~`m?ZHLOBE&t`ABdGvhI=nINwp@1QeO*<0jl0Lh|d0*wK{pOW`XkCZ1TPU7p1YY0z|eX7KBa6KIxa1^hn2of|D^m1l2=gFBS#PXhG$>ko6J6m0NAo+L5zPE7*XTbYw^*I~N#IQQwHkqTy#_?+`1z=wi1DO~N<byP9n8?@`8kt07CVsh_#-^Z`)1OsR(YK=_dZ8z}6&_mg51d2<^oa`$)2y|NHOwKoHkpl=C?41z*h#_cuSR)ib7txd0dnHx{9tv0vYz!Lg5O|LZtTB=;4zev~Crh4dGVer^KgAxF;mKDii}!0lZOG4H#wLyIStbg+a*{y!4i~uiqu|ZbkW_=*Dyb1S)$+v+BPJ%mMyqjz^Iv*9>Mz4@nx@wfjwenh$OJk61-nt=Zw(Deiode}<XMNZ;}^O}faV4KT1ya+K27Z5yeGp<BY>{|{|Y_%FZy`kJS7^1&b$Hv;5IeX#po<K_`ifSvlbXuB-__hSg60uQQgOf%RvmHWpQU@5i*97Y?0CL3WRepE<I2&K>rx>$udo75FPpgaI1|JGQL>iXwNWWYkT2F`lIv07)~9tJPc%j89+&k<F<i+RLi}U(lAgzoPOvUOZgg=WJ*bK4Jbw%!)qA%Snv|s<i{ZMZk7rcmkI=8xRihxP6qg<qC$U^+2GoS`~}nOMjZQMlhnjJN`H`=k6$$3v76q_LKi~AER)R^JZoV2fkVUU!4hSH8LdDR`+zWHea#0qJ0{LZHfdbzB4Ivtok!`;#cO0K1()klDY`3AvkMVKfhuJM1lwl6o$K|ygxuU{x@7@NzXNr%=xVd-Zi+)WB-8{?`v0qe1G}FDy*p{!xxuzULJ4!{iV`anF7Fb$J4BO!FIHOd!zNG5DVc!NL95p_6)Gs~Fzu?+fX7I-=KGoIyEC0;A}%#ubDN*|i4Or+?<ediCc+i9l7pvbOXDM-V)uVgF~1nQKo?`!!o@g}F{oEQS>j%OlyBJsxymxkT1=FrkZj{TDwOjo!Ko*wRoqxh{L`gUsBAKw)3tO<8Blra6p<4Zrq?!;>X{R;eB;FXiytPIU3&J4Hr6edAc4{ye0cvvIG$#RQXMIrvF<VAWL*+6F{Vd?eIH67n)i9g2^B^qy<(UVmVFqe(mBT^9wPc8*6~H$NcFk2d>%lB6&Iv&rdIH%qHZGk9K}RfB}@bpD=q9g$(DPdna7OFWSW_EU<<bND)OAJ$T;>5ntVSbRmf1W>hnOL!+<lKy`+#V5;IgPQld7{&)5mpq-VGeokNi#xZv$yz@0Upr891lG%}s?b!;6&JF^Wd$8~I%M!F@T7NMN91b`FCN3)-TNLk&?GSNW}lp3M_h{g|+`Z%$ZVWIo;hmc}VdbBo;j+ZOHzqp4?Bm^a4B?@3Z%zhNICy`P~g}ltHwaqc(rd}5Lc&a{e?>3$V-kDqs3|va4dM|K)ro3CFRC=VIf+M_1L4Z=UuV<XO?C3DirS1Xl?Z&JrO?^B&ay89N-ro>-IRjH{9>^#FJPJPfW&uZvSiqt8bk!YcFKReVoJHU=M{U_eOjve4k|!l&j^s0V8=}0`Ik>uvEhb~2oP59;dclqB_rdg<0>eUQQg_dx_N1x#n>(=uP19xiA6JQdd9oJ%DYI}zqcv;cAUF-WL%o9Vstez?KsnG1cR9s4R0MA6^A5er)w~(Ns_y4_95p)GbQnp6?H*F(+A&hFv2z_l^vgSn*LXCQc5vN8+G6oo6Cv=UBSuI7O+K@ib+n;l=l+IRe-wr{SS9S<w8}F)x!07<XsdcK<eI>HuV{sJ2=y6(p7)vIzd0pk$mvmZ=pRamB;$9jN~XD#nHD##4WfSnE%s8Tr5j#04W*)m&EQH3XjIyU7wQnW-6aiEu}n>_A88(*qR?|z#GuJmKzxn&&blU^LW>FzfqGiFAtK&LuAPQ`E97NQ2-?eJGL=;vH%_pq<nK)gN=(`kb(lR#k+AKmZ&Ghc?rrNcz?h9dws=^c;z=u|!1k@=WQi_V8;*!crYjE0Xt`5FR%6^&TiM4TdGKsN6`bHu2}pd-cm4F@b(W2tjP2qqO01VlKPj<Pv-lwo_y}j$O=fE=zlXvPh<7$<k*V&fQ(yB~g`Yp;LY=bvSDS^W@o;Vp?j<k&k3w0b?ksg{rg2e`%H<A|Wsq;<l{OJ25&SqiVJ-LjfDE(rf|I;Ze}vYYJVs$1MmC7PS0L@HVz3YExHXLtU>wEy<OkAw>tGj79z3Cy*v%HERRQQ_rzKd$+_U`$j_2hzf=@lwTzx4pnrc+(Gui$`-yJGTDX8=l0MnNk2~)pGEai&2v0NR1;`F{cyooB0IA9n*VUP@gMkJ{`Zy-{WCY(lZk1=VIbW>h>gzf&XgN4c}B5}dS$hm_-R{(72S#nr=b&gzuwgYzNQvo->VHjyo9x<=L=G=k>$eV>B1l$W`IRO%D0ir&J0DjKq4BU&ufx(ILrb@>d--qM6rdi!5{DEJv6V!_Lg{OtImQcvRNDt8n*-i^vt*RY$i@P9doPR>0ib?!Sa9nlIiBF_IB4(Uuny`MmTAML|gPRer>r#gle+firS_y!NKH68%K{8YWJ{=N;DDsI-md=Vr=|+Ui&;0Uv1DIe`>O^@rj98RXo&oy~${~KE0I+)kMJR`4Z~A6z74U^yGMnDtA4X*|*iD3o87M;6`8EL3Bu<j<KUmymFRnjtV#1T=2so0*KYyK_Roa^~vCP?LhFMsAzC0I88Vr3Jzi22q@Gg5ThdDY+v81R*i7jS+5P41z^2m#RFYrT~HN1HP9O6-Zo+0c~8RIMaAPpl_Yp^Ru7sp#eRZyV6ouFR06=1veQ_h1m>YRg|70tK4#NT=lKs`-6(grf3xkx+VL*L;W$4us>Ne3;WS7a$LJPuM&N5DL_x~b3MMF*<AdxHMKf(*E?f^uVokk(+;pmFX7${k>{3xC{)N{b>{gk_Ii_|-oGYq!5mLx<Dz<JH};&6ZgJTfyh331eV<UoOmcZC+(e3cOdgYsv;sm6<UEYLu}q<&F#*qv}crX_YmmtE5N)X|CRja$n4;)jumoY%u+b@}z=3NvNrbR=}iKSXnM3m@=vAP#H9Td|*$61~2c}(7edh*NE|hm^^VACT3z{t`J+8O``4!T&nCw<qp2<!l5_?MJz+>@BVI<atz%h2l6W4{NNyP9?EguS0}&L+AjsUCI5K?wdC-n@uP;7cF$DoU8`TE2~1?x<|=i_Bv*rt9bAChP!C{-GP8>AA7$RdZnK4^W0Ad>keJGCw(~1l$V&w(*rsSj{E>frp(vP-lce->q5Ug7Bp{p?wL0WR=>F&IS-7En5yrH?7GGE0+1)46N4?+yr#*|@k?3i%>NXR7YxNID72`Erv>2dK4<;f3XqHRDwW~r(R)j(5<izV%Bu>ZEiJqVJDn$6Ld+nWg4euD?VH6}(aEP<D+6&ZFOcZbUO8Nk;3wYjvKM`gQ5akN?xrUK3g(cw_fDf+du+qF}p0)cVsxvD|&?oJhW`i*DL@dc*8XAu1RQ`++P}(mr?BVl*5dXc9ZK_}P!yL`}SE>PwcsrAHL4UcDn-uC~C;-KA`%x5FUxJ-mv`abGHIj@MN@sfOY@2R_g9rK*KzAQ$G_jEjV4ew5Y$Y!A(W=b^@hNFSG4P2L{!E$+Fu8*Cr=keENQqzA^kz62l1PPdBuNej0J1tzo9==>1VQKMX1PO5qA}xym2BDBbI!go51OPvz*AW@CF41B%17lqSB_ycqPfDXun}az1QARh;PsfDRDK<W7p3LqCwmW$kyzK*ei&k=kB-?JTsF{uM2_W-oIXZ|1U1P=@FR{!a8Ld2A-XaYW0vsMk86u0{j1q$7oVMH!}gb2$c2ehLb^uL2KX(Tt?*`6h5+G6BZwo5rL;6g+4$mnS=W7wZzEaqhs!C#5$+G8tB0k-bE8P7JF8jpbn=6auMS-}EDb!zvv4QCjk{mYhC#+-8nyVWJ_HC9K}BLeL@5d-3I@RhH=HOyXPrp$TEMSA73G;I0vI;w&A4m#)#Ad)Ehu#+w*b7%f7!29HZdmG5b!H=jz{^C;C2YpdxvZ_&SpsH!Tp;BdVRJUTeRf?^2F#nkUogIH(URvR-?6C8PDme3}K-Q4Inon4zX@y!=SL$r~@*>W->WEtRN%mJo3OcPlU-f0i6{k@dlBFIR?#}*k6NXS>?9Y>Vq*Nx9NSW@n20fuW8bDV()pR?pC7tK?lKCMYE!Qo;LdHDc}^iYsEIDzT$e#(OZJ}k(tST;f?PC8feM64WE8B&cMs*nbq-E(NYCq9BZ_XJ^Ut9Xx+exo%?4Hx{4U(*fK<MMnQ}EtZ_f%r4+TW<1FAUm-jVA9S%6N;S9!xQxmof0yf-D*taVCUCKI(ZRO_U-iN-<`U<{YIy@1B+Mg7=;?B6J^)c3XiE`(Cym-vjiO<<^CS$?^!k*#(muSYJ-;UrjbiL~c=(@|HXAGu5Y_@e@?;v1Vw%iY6e25QB#CZmld{+W){)ukilzst=Qwm=?nrk5Xb8*77FbF&AE7Fu%M}DK9Z9e%=kYqkcafPXY=9vZNV02#du^CL!QCFg8v=ntQ8>pDUjwlUIc5PxjeoQ#*9DKpbgKz@uk$u#Fwai+fM0O&JpQI2jdM9&D=YRNjs}UH0OC$9m36=L*%ozbI77JG?`mMFO+b9YOb%j|UWhj_2H&s2{9Ck_V&+6xGg=PNZ{GOj@+yL}c@^7*gsz^a0%`Rn=VpQ?>3U6o#+_`Zs)n|L5M$p6GD!|ooM!(`*&7ZtpJ2QyDDwLnBAEQ?x>#I9EAxVBRZ$wsQL1mb#pc%QNJ#&{+?p#9T{=HpQ+&$*9G(92GY7P$1(_}m7cSX6Wn~s)~Sc$Rur^&b|idbtPTGt0~(AcGRG3SC+koc?4DwZe{yvol(8K~Nd37XEXJqaz@z*Cv;-CxVc5=91Xc)8AD)AoTl;fRvo!z0m@EW(8+nSNwWGOpIexpickt>(J{Cy<QOfFwTnr*xH`fxK=n%wJ^oj|`I8k~(N-SrNF{?8JaG@0AN^PV81Xv$kFl`c%6GAK?=Ob8n#Kll9TwB;#Kk!Gfel(>nm)1&s+1xFh-tB!yqlAIOKnV?KY`I2e{Rv{?gzNLc77Q&nQb!zK_j-{O`e;USF{ci9Pys|QCx;V?1!T8I^5X+a_&r^p}-APRuG1iYa&thRAriKAb<?!T(q1>vQBC!H#U0NjvjW%D1NV}C%uXotEjTbe=;Fex1*Zy3-*P!LFuw_;Pp4!EU|`zarbmvU4!jc(r0CV_Yl3?W@g4s=1|sEW>t3{Z{0q&$XfbcYc|Tm;;!NNN_O$x!TrX9g*|O3)>;cL#X08Bea`Ap&tR;3``YBuhpZpnnDMMctP1r5+<G-*08Iab-k0q;~TFCrM5m2x$p7MgMZS5cIiLX;{Pb;Oz*lMArJ*<77G^(#5N^=-GH_y*iMzUOh|Tfc!SXAleek!5zauR7FDHTZV*URjEvYl5R_}U*GdR*T<GfSa0t~mqTZ{oNF{0W~x)kGHhd3+?2saziS*nI7(TTWWPaMDB3B(E47=g+(ybT(t<u~4<9p1^S;k~DRwNBHeZ0PR}y>8ZDn=a<IA0qe`A^7;rF({ifDIQ!5(w0YYkHHyLBtC&-Mb8S%N$uJM1rJIBR;;Pla-rSC5aKGuFM)aM@bSQrD`w^v&|BxhCdV1{6q<@V_QK0PasbVL5T(n*e8n_qFSu!+SsJi~H>-p=l40%~*>0H*8Ri49}7EU@ui8{AyUxbqC+LFL%cs_1W;xqVyvIrWt%fh+N~!$8f9mhtbRssxh>8%r>SJ5)j<YJqkNSh8jyZ9}31X7ef?gK7Cx9j}#Fk`fyvP3nEL47g@D{Q+MyD<sGXg0awkYKm@o^lf}d2tbQKAtCBIlonc8#JIDBBlImm<Pth}abdl@-A2C(fRz3g`HZJ7Kr0k>RMrJG@*f9Dhe`7t;%|4vX#aqyxEIJzZw>-G$odl9+c67YPw3m-0?NA6UsU)04&<m*D({oNIQWzhpNLGnNt^YL;4wM>l0(Xe+Avw__jB;Z8m=hy7>pFqgTb4+;oi{NYn0FHxG_2PBhPrju&q;<JVllL?C^n4b==y?h(P7f;Lq=dz0+SxS6zQWEyvpiW!O(83TVB(pY>{)}EqzEdB<Di{XKAH;IxDX0i3|%@X)De^u23m?SvO-rJi_e|@Pkua6%|z;L0C~bi7v2oCrY^t&K;fv2>4iyVre2qy`dJ5O&@_0U=a+rq6nUObntGvi1{RDkD$jNw|Cbv0<-Kvkw%Cf&*Ob?C`lxz1!Lq6z*O`1!7{L0OG{Je#A<Hzd@TWM(qMl*IN7XWdQeqBJ3~xrM2lPS5xmOsf+pfZL@tKPn?j8I11WOaA3gtIR6ihndA~Cwbvh|LUDruFqQ{AGNfDnZvG}$qn@J9`DZ-;vf@**Eg2=070&FdkvC@b`4es<Je)d&b73$LF;r>LQ&Hr$os<?&)2((FB<AF%E<E45k2MTV^B%%zrX*vhOGW<%S12L!gc1nGB9>3p&e;Hv9YidR;UM2Xh0C>Or9T0iYDVZsGJxRagQ13*F@4m7tg+q^at?_2j#KARFE#}SYV7yR7svhc~0{!6SARJjunx_T{kW-6XQsU9D)De}}$5OG}sFu+hZG9>juQ4qXPYIl^>Z0X6<6)rI9WCp;%{NPi#2fp*3Yi7%^E|PI485FKg_xI}c&x$#uHc%%{IP51x!1ylH=I3}i`Q~qm|L%Cx$R`iO=%*AuRqLdDnpY)dtNenOA-NfK*hl+s)Us61U(8qQES{$YdB6EZ1gx0$(7)|3`Ig?e-}|)s61h9I#T){V?3HnVY(U1xoDNvkWJ5-LzP?7kax|??hA93NU=#YlTnq6iRYB*zGP)f+~&+=(GaY1#HwRn_3uBa_G$dF*jfIhG}~Hdl>T}FF#$JE=ombxMvfXoiGj$35@O|L<iF?|l*fkay87G5JghftB^KIrI{|{upP-!%8yoy3+<cjPCdW#1Hq`)g;Z@?G<~j>7P=4Nj=!cNFp?90mPjqx*a3Idd@i9ps*1cp~vLU!{aYjKnldR`+qR4bn@A_-KF5B~a7uR+0D8FnzM5e4WT3VAczr!oFnRda(X}lrOwJSDEucW%F8DmeQOT=x2JS8o>Zofjyz1~+Hp95<@<v-7%48K?)w1YcGoQwi<CyAv!vws}32gjb_kgcICg#RD$7UQZ1yrc2r4r1;!vGTzj(=4jDJeGYDQ9zq^GETJxiHpv_+)AnC_Z;w-ao)YQOxxY3gNqw#cCsde-j&*ZAJXd?qyZhCho5J_B7ye+2HOPzpj8v7XfS{`VEghbl+<u<$!QtqqbmC-;B<YZMv+4uNB$b9^^&8a*lgIJQd`ON6gxMO^t3%TI1vfLUCzj(^56z!2i$*y0xmltj;DFfFWf~G2ZU5~T8t~QK;L*4(o7ZIah0$)-r{%Z8Xjof%|9cqM>DuanoP6PriMK<5)DPl3`AvSH86exhce8R>22Fd6o=Vi#I97n3_f@KG=&Snwq=g;1Q2WV?oanOgM>@_oG=MTD9HNgHTup>;d$IFR$}qGj0uVUD#^aB5R}#7?JmOSb!_`qH#026pV)E%qg8%S&paIxAd#?3Q$H&n4K#y_Tq7G9V+j!$ja^PPC~!`KIHm$oXC6Wu!lGf0`ZqNq_qrIA7mt5B96&4J3S*^2$fLU37D<#r9dj8MUTQB6z8wzrEITB=#lO`KZCFcbmD(j@2P#%3sGBs9Gki*4IiRut3#jAB5XyU`Nk|6e-91`r#fW@-jq8#-t#RT`7TlO~;@4!hj+JTmuEoc8ps>2BMQ|F^9^=cgnRuiE3+ZqE{A6Sbh{v^k{-dP}22c#0(ecO!$XQFk2L#)BieMpCL5T<Xp{)n@W^4>d+K>bOEPoZmTfVb1(wcB-F;`bJ>s!qLSaGlgpkE)d;BnwQ|5B=w_5c+So&smthViWW=~mYoVDs+2u=z+K17DA(eBf=&mtcdZzwZ_f522JraN4v1W&PnAZpozCkN|28K^+>mk<b^Og>%{Dyw2X}nZ2o5@T6n!S<jzSC>k||f$?DR09A=oZOtHaRqw)SGEqNbS|qi1jeZ!b<iv?}JDqB3$J|K(G2zShn>JTVyKfO+YAGO{7OB4Vq%6mDXOeWzrR2#U)5-6AT6cgYVrh2bs!B?vi4?u^Lt1vjMK~-8@;%!IgZ;}c1?g#8ta&{v^x?4v8#CY4@|$+YvqiH<G$2SGjsJievzlWKgV@Qqyy-cWjsXJmW%kz8=gF&qiT!F=|E{@)!~w-Tt4wKC%-4hW+TY;(fiuO#jwd^4bW^#GJo$wdF#0Q^k(T2=b!!<qpkMQ0CPz(n#hCWu8*!k+!d`74N-EcT+Z)OU+)~*4%-L6;l4qB{?T{zH7TowI9;i4@9E#r-saJP4$}rVEO~*RDggR<9zVUr6bvP8t#v;(SFu282%N*myFowpli+ALlli>yij+|v2{`x+S=T^P~7}AOQZ(G1sEnK_G7H>UNu`M(mzTIkIBWc<f0iFttBR|ns5Rj^~8NYvIW=4n*S~-%d@5OW9x4rp7MIevp0}JGw!wdvC7$phRHV4-V)e2sN{<#{#0QKduJGJot;2O>L*6xKzzcF%LFqz@lIY_nA$Tn^6(R<V*peqSKeLttP>>QJ26Ey%#y|o{<(Iq`X^uscC2^`2Ajm#6CsBq5ksZBnxpcL51F}6FmTqH->BU|>JOdUw42IIB}z-Xm0EIG_+iwn}fAN-sQpn%?-!Z3B1W&;U5TyRg30u-I=My-rOE~f;RtembF$8Al-833d)%l){rb)*ZqtF&^QzB8vQfMYETJsuYD106C->2F8`AjIgCpUAFoq9!E#!_M7h8ww!M!W)xNueAf{SRw<)8AfiFz;msvIoSo*ZVTVyI@CF|vVJP$gMgL?MbQ5Z_unctzp!28tSLz7-ToR4)nS8mx1#56eNas^wiVYlMo-?>`b-kYy0=coRA)enDpO-^+SpRRJFo|R#T*~>t?9U}>)Y#_`o1rH2ZTxIS@UiS(V(`tZ-2>x7*E?j_Ok}t_OW^UH&Ki0#gl9yf`I-O|8j~+sogeqe`7Tg%VGl`r@^iU3~5jIng(Lq<8}e*qnTGrmmM{(fCr8+3Q42XE^)0^XGZr<=j6&qZiOq2AuI>kvs`O8xNRXSM{)GNR5O-YV_-N8larTdibThrKzQ?(LC2#*UB4Z!`tndhQnvlJ6l#1(-uvE18)N;`py$J%GAaH?Am7L;ToA7%i?FDDfuH>d<Rw7#pyXwYFR!GX9M<+6B(0lTbOT`K&g(84ZqWXr=|EXF@ONwXH2vx7TdYUj_1mJ%B_)io7BSSJbFx~VTOEdsN(>UkGy~*5vr_t$iQMSGqSd&gvi8wancv&z!Wnp$6XvX_JXz$$RmtGycS48eXv=aiDqqNUcAZo!>^ipj6?_BfE#JKD#rtp8`d|nPW^CiCCF_QCTnW@)+3#-?$CY-3&X@`*#JU3#wbB<ODF6&^C7I&ilpLL;MUK!DnB@-B0(&KiB)=twLW5e4aTI`aINqrnWg|jD#ek_{3T=AD^TuNvF>WJyu4@_qVSv!FqoZv_hiMs=ZqPJ9^fpJJh@@b_@F)_^KJLgN375=XQxjRW4NWHU^lw1@vJe{tEVWbE2|O8|;en(u5Ve_B^e)#l`v!GR>U*qA&Pf@f%e(K<BQ#ctSFMsU%kPqJ)o%o<>y<zsP~t)cWK}P&68VOl!F~KE_jl=J9D4(ds1eY=-N7!#%1u%#-%_s}?cHfOZc*XkDaY1G;|bxwGcLdv*HN0WFsXrZAj(51@CFq1ggD<%6~!e~^^QrCz&0?#@r^VkZ}2=4lG+rhvm5lFjJftIT_aGzuy;yd!bY7Gu~k1mIDCLO`{B)|Cug6U#UF8ckT)L)UXsc9^a2^jT0tuN?odF$AzuADxV%;gcBD8RdZmb>kb>NqD=O56??>i-+*HnzypHFhG;p$QyTG2-e?4t&?CHA^qE8@)|8a%A;1bRG{99z6h;#^*8iVQMP}n5$-UOj0kXU>H<PWMpicS;k4-kpc>&Kh%O-W=RC*Y|9A++7eAgbA;Qp>AL2+7BU6~rW6gYz0+o>xU6_Q^P^shD;+bY)O#JYaifKcg>ASQJe+O~NP7VZnza4D)WAXddit(z>Q7rxYc7Wgznoz{IpBgW5#eHC!@gfs%>^d~YRjD6LyI)EU5WelW+Ba)1qjn*Oe|C$`u!{U=RZ^Ct4iL-?q;D};z>qZ<;A>r_tL187?GX&&}zBJ%H#?q`X+{VZ6JrO|q@aW<bS)^10rh9}F&{)~4XRy0zcj6jYKNQ}lRm<%eY838F)KM3Rg;k!RY-9-=9^r)Zw^J|bY>zk0_g2Z<u0~(aXa=Sh~2kPf_d(?df2*w%I)QzsO82=Fz5CKLfuw3^c^hahH6(Yjyw4j4!-4RfY6@NSWay#NpsFd%BHrc)*Pv$P-c-y!AdmtZBtb){=$30^lb_yRZAQp??-!FcOH#Gq^f~li%Qv}JVBuYhnyDq2<%g-z6_u7q*cM1SUI%k(Ol?4D4s-M_sjWD@XiG`k+nvY;)Fky{2YsM(U%gXy0(I<ISV^gsbTI;B2bM<hfOy-KM6$n7CSY`&Nc>tofdL{@>RRfaXxe`JVWBvydm|!+a;o`q7_Z?q`2!X((dN>UH8F5%y3tqg{08+VII<@qaSgugCSRe%YZT%1c$50XNZ*qn`M`Pgm-oFoe%VidjXC9EPQJ|>P4n6ZV7v9kX=B!|T8!8+#oO4_%KL;E6YNUOHA5zMrTB-&>1NF_2P3SzM_f07FF)FOz6xxdHQO~?|le;0$?1;&3hQ>JX4cV<uX>>kTE*n1K@{hRj=eC*{o=@8-oe@zut8}7N*{V9zt(D`?VeV4Y%yR>MB1&<mO^`4lC;;Sp<d<Y|6n*C8Tf@wP7#Enxp?@~|2n4@fd>`Eu^&_+AHbu<jP`F-OH9$Ozs@F*(E|7Dyrd|>&cACYmL^SsyXZi)SAH2&(h0G#>Rx1*=5idrxXwc{2_PiCKypXL)QAhiH)M(Jx?E1&FrWZz6Y%PjoBWI!k3X;Tn_T_soCs#R&q*K_JpQ7uW5==Ex!;sTd3Fk$)9|Uy-BxHcqNJZ1#nQl@1?f}Q@n<;Q5-tp?&lpE4j>bJ76-UIeu4nqI$qFQwbfiRfKsH7GpcaYarmc=NVEZx3?66D9z0a&Pxt^a8kZKuE|p=yI9hru{goz1-qo}A)8BBS;yhXI>dr)Ro9vqpPS7Kj3$`e&|ooltZ#BP2wd?3ZJJN5k%{EEpYe_4P_VmCJxu#|h*FaUu~|?2v(QjTgWW&0|ZIP_#*op$T2dV4|Lup20Y@Jl3+#a={D|q6qnNG6|r@VEB-c0i6K`5gK$et!a?K`MeQr8g{yDDz8Wfl-1icyvVp|^_Q7_EnF(Vdb9Y5{xBA12k4=^Uo^It;euP&_HkJ~3p6bV<m-;sE^IF303<y0+)H|?G#n%`<f-T!PC_x6d@SOKjR3Mcz`cZUP(j%x=BajKGA_d9xCc68QXgc2Z<1I0TU$h~YBxqlYeLO>G2b{ECkN1IcxDO@rcu+=((EEE$2QI5s(tRjdM<z@V@*7!d6-~9yElO!%hUE<@r)jir8GY*T*I;@7-F7B^N>TmW(t%F=2+0<|LYCA?@sHj3T9G4bTPtlXM8}&3pCaQ8VyocMIcK==>QA>Hb596g#j)IIDw#1?9l(>Kf%z^X-i^5JYG)l1t*vW(1G@dF&ZJn;!PiuDW#NBiu`h?y|sc=qYwhn5hAt)Wd%J2s~HTSNsw73xy+{w=rMKTM1~{Ok*=eST)X6a(^kg8b!4n>=8;>#kQJwA=R|RhESkvFhMia{d?{6FFY|QBhr2);f-oyxsC>D0I_BE^h5*KA8xM!3E`78)P+cv(4X59eQ!$pAtPB(8Z|-p~r9z=(ciMC*0WF(6f5n$S%4iZjH*>|ADJTEjsGBB}$g&Dix00QR5t$EQKn8k66$l)N97rNk9X*ARvBTAGg>l%^x{4i>dqnXGD#>A--^In_kWj^7nunQ96w}u-#WXMP*_9$9Dt2sFi3)R7ULMv@RO*jE`MB&!G!mKZLt7?0)uv*}CKbx(ak8ZkJ*nEH`EWi*%rA|_wFW{L2bDp(G|f7rT1q8RUHY%ah3THmv+`0Z{L~F28udRnB|=}H>~h80)y*c9+<yq3RIuzxG|~4k!YWN+UzvEwq}2a;oNJv+)5_O5Zc#mpA~vb8?@Fuda<h!g1Q;gB+~q0AP$FR#ajWNzd9D8U*m~R@<7_Y*tJYn0%ydR!iq4FzcwMb$K5bQ8#eBarS@rc3;z!QRW2uWhom=lTkCl@m9#|kiAR*CXyU|y072EUkL`ChqwVXOiU+%s9#B8<L|3oc(mCy&SMEZR`Fjyhh2P1Q_UeZZH!pX&sDo9xpY-A=-qz?@>?J`yPl^S9UVyS7KOq-Ds0xlZ~t52VPOcVQr1_7njC>B;|Cj3HZ!$OK?Vi(#~49aM7FL`7_i41OKL2@l!GodAB;LXE~IKe1ZgA)_i91ATW)U<0K7DaR`ABYMPsc9IV=5ejk1FyNXC=`$yic=LJ2uTLld30#Fb_*;TMM@PG1W6>QIf-i?6Hxk~c!0q|hs9wmu;5(fcIBi3Hl*vI?I5MSDhM-9>LGhriHJ~3Y)>nRBq9QlI<(K`Gjw=7Z^5E%w1`L5XkZ*7bS1B+AzFSL;StRRh7kuuAV38qFaZD@03;F$P=Ej&E-(fqNi#u8(DOX0*-K=JhH=p-l}w5V!W~3UWHw3jWF(OaYEg_-0P#R+5D^BYUGvZ+F4wHYNl-_}Y7sIn?E?ghT<8#BAp~MQa1iM*J`Uq?(L69Ptzj;$T^<k-kjEeagK?OP%Yay5(J&V6au>D0qNS8i(=>-fLa15o(wi+KNu;$o!HS}z(evmI=v8iLy9%F)gn$NtG!vQ3=H`Qe0e$4Er?HTqs)@Ony>y!@)i8);Hs_>gqoMSZ8g1$1Wg<OmF$xjYKx$?IAJ^P}O_mQc-6n#c>ax%~C(H(d*gk;pTIH2&zkL&R6IX6(Ya&hiAi@wQMB358AVRLnkB85-)+C$`$Rh*vu<DQy5rM!qJ+?$!-K?6GHYFrdBDBfiVH6&c_WXp$lNJ*@9?;s`$dKtOI~9eKkSRwa87CZu(7A07l}OOiTgo7<b9pWsGMB9y=RpZG(74b+0fu8w)3~+XXRwi)kq=7Zu|dOyi-a*q0S5&SJUt-^Y%>mYXejZ3xWEn`66}ESfH({WgIQ_;`(#8#h6EDUC^8y6Fr?<<k`j)17y+q3L4klsIGP7Zx=1oyNb3@&OuGs&T7)N|U005TwRxZ?`C6^xVnQ>KS+&LRgC<t%K+Pk$q(+f0uBFVUp{T$jJ1!)cwo<C(RU2vJQo5*C=-_cp#$lBz*HuUh!RJ{NFdT-Ku5iMmNiq;4ysr}ZAT$-OONk1b#eo9}o#L8@i)Mj^B(v@kk6qvX0}n<F@S%P9aLq|gM8vv?3<uaAY*1RTk2_Ceqev~`MFT;>hE_2l+K^!v&BXu`#>4`PCXuk=7FbMhBOY#XLqwpV0c;l+G&D)NLja{^An1X3kZ(1Xy)LD6P_OoU==ryBaTg7Z2|OmaNYFGKbb#iuC``&YmvNGDHwwp6g>4lfVW#8nJOLUe`u)uyd|XAlI+L=`*|;1`<6el1xZX1tm-A)Ft?0jvd}5if#Yy9DV(gQ7dqg}D0=jhT43ZZPW2jD4unur>@R8gt&8+NW#9hCXly^0=KQX)qI;O3?jNjSdl(K0VEH)@xDk>=v)8Yh{nOv-`YF)WfRi3KWG5_QWRhHSBk!6yLuFAs3o`sCXNc%_X5VD7;=;7G9fN`-S%-*a&D;1Tb@NY#g4oE1NAX8e48P=0-MeoN|%#)3W$N=+TUP^Qb873{;+YQ!v*|G3JNRuf%*;3q(D3hh+gKU{>Wh=N=b7Q7kd)+une4K~)QiS|w9CJ5QExqC^AaydB$5mw#I{VzNnpefAh>RN<+nJ$TCW{yvlSOGtZfxXU!i|k(7M8J4vgm61GEYw)PTw7yHOF;*7EA9u`b(KktffeCadPFedRbyKzOyfMyI*-!%?SJ6xj-$$hVL@#b<<FJX3y4QpU)Aq+g3Nx)JDbh_4?rwb@xKInxS)nV3o<73frG1()V!+g`5US!nllV6K%vpGxx&ZhzU@{$|#kozyqRLSWu+HG>F0iLKw``FcTB~%0j!$MP3+@Y-X-k7zq`&wX8A`NESp&^*|I5F#^L{5}x2hwa~bWV2;b2>d4+8a3E@M5-N0|Vur&Sm!N-tGTlNuG!QUF-YJ!CMux|Rk!u)QhM6Tg?nHAj#l*}2^TF>gErXr{nJ;xKTnUl7*(XwBhTdgk^5DTm9XhlL$-~)ZfDRqn1c^rk`ucTE_TN_!X+fs*J9J<Nm96G?SnAPeR<kXKyNm>EdnGb;AQg@iU(#aL>X-PiOGM6$dwf=9TE4ZL0iEB6rc|q%eeKJ>=e+dmN~OYuiV9b;R3Q#$s*`wLA6C6CEiPOud^jjOn!BryuN#FQd&ilB94aV><j|~6P^geeIb3o$<Zu`m7#L|8#BxB&%j(&6oy5?UtF!T_rh0coo@ZEr!fn6_I5M<WVFAQ~2skM4(4?dx@!>4iD78~{fOL#Z7TtLkB{C!USV#{UnsF+)y9Zh!xlqQ3$^bPO0ws+HLz)$mkj6?#gJPeFkd_Ha9IbKS0HJ-jvoNBO9#~)jG2$V0(8%V+2@y1C8Y$$0!=oE3Dj?W!Q3q%s$z)PGw<JLXi~G#LFmb_XBkkkk(%SY+eO4kaWe`YnA|jUz5Djm3AmqbE<1(_kfvD7E92jXuXUyk(T>sz4MP;0cEBAjLYh0S^`I+K>=31D}&^gyKY+QY0eztu1zFD93|I$s>MBVpZ>zxcS*}ML)RF>SYxOhEV%^LqZ7xSfZy6$qb-%nSz*4c8+)%1nA&3bvN{wF%qf5xBc?T!ArtJglRrefx2E9P>xnz=LCb803-MO1B;sK5T*x=Z)<F*_6U-`QsO=3;Nf=EX~!y)O07%ayPB%&5zpvEEO0?bLQ$)LzE6U(>T+6A>{V_cJ@S^B1?X?&A2M!6SnLhzMfyS9>`k#H9%3^<7-<+1MaFAOtOFZ2^W#8!#?&>F5Oa|Kj{*T<e(#2o)V0844~LI8ZE?Ndpj#O&Db>xJ<t_h)W+8D1b1@G?ZP+c~t7qTx3XvtyOr{*eGyZ9%vAOg9i>O7GSAFl&C^ccmNSOqNT#ZyclCpaDl>uq>`k+R#Q+=3uqK6bwh{Mr`0=aJp$T>2GKOo1dxdkz(F8I<icOAw|=372=GQ&U>}lDtTs_0`3}mEA!Sapg8~B7tk!UVNUODuj9rSuN*E9+LR%*Rh6*EueoGi>EsG&RjD)J$t1}Sk;&JU!WlHNjdC@$N6G=jy6w0KP<%7?XX3hrmFL~a^)2E{sl(-5#+Fa7Z3!juo_Z?7&2E|S^9m^U?;(OymBelDN{Pp;Hua+GQGxh{pn;a$XmtwBg6?rmTNXO1@R%gr$avLmHCdRBQcp&guy16!+DXJ<$yql6YBm$zy_>QdC{z`;Wab>=CKdQJ~b@4S*sY_uQX|L+BJj_P6q4_+C5i$J}PvG%ex*3BW!XTmUvXI3GbL$iHF#a4vZRT8Tp0s%D_=C^qIu#s0yI0&;9{u@s^Rr7??jK_&&Q$724N47!AtxXTk&FwG`1s}_AuTIq)`<$fayiRie)Y)7{&1w7nh%|CyV~zxmd}~AJ>7peoSKux29nXJJ?Z6poQbvlos#fELLg>*LK=rwt?plJQ`zFiA?rk?zR?`s!^hMaPBK%k>`q*nu*zE0qh^zUJ7QkOWxli`)l;!t#g;vFRhJVgUCnngFkDexPL;ea24V|$(_?h%Wy{6J%$l9j6&POlY7u=glrWBCqq2M?$PNSp!rtwzT>Z06y1u{RAUp22>n>i=R-9db8Tz!cmwB80f3lT+yd*|n#>vc4HJm9P#?#YRv-|aC13fo0(>52@6=q&|yiLd~+Xto*dsL~2D8Vit^X|ee`YQM0Iwv!)>pscB5E=LEKcvP-XNR&|cP*zvrW>i7ac!fqIn-l!NR@^Ml?J6Dodpjz2%2Dm1?X%)Ik!jpi;F9Z*W7%~7k6=@WnAlM7>)==!;6;zAyUC%3nx+{twVem^BDVkWgxaH2FCL*tKw<eM@`Slu--!Yeg1S7SVTOK96$nrM8X3WNku}$S@7m&VHYhtG-+>D<L73kMrz55)K14#*6)mRw*t#o{93g2JfBZojKClgC1hqih3?ZtbwGF@ao9kQM$>X-+-k|~G$0Ty(1Ha62yH=YmZo$+N4sCq>)luXq=G`(XiYw1ZuyLm;bgT|sHG!k){CN(joz{rX12g$xlS;J$jS)`gg^6V-BOcDEGLyn9~oMrryQ@my=RZ|W_o@6GK-&>oH%90m`XJ>kN0>vQ)s-VlqevAsYFVK5*pHdojw^$w%l_m?u~0#qWSHopQ&p1c^6CTFwSZ#MTV25ui98??cC5z*)6E<ggJL}qRVqFOS!ySoH|ZQ%{uDjqfL`?+XAZG6h#tHkSXnL66i)zS~Oy|iZ>UZW{{LuN=!VLZA66>_O58<a9m<ntyGduB;xgsdMD2)TzLyetd$-aiJnC~v8?WA$tsvrd_`=c5v46rcf@ond{r>}oiO$uMUxGErI6z4qwzGymU4gUFFwtBOmj7uGhg2OO`gx3k47&(q^y%6^r`>b+0L(V8MhW0A;vJXU*Y57IvA=;>?_Qb!$brm<B~Lwp>5bQ6B!iDo%Fp<BPlhazpS#%mbaO|J7?}UpgeF;VTpj^zySvlL>5bg2qHwVNT4{75FtVX2n{F=z(4~MNo1MepaCU9Q~(Gdm^`pF5JiX@h;Yy#f&x5n5J3_-m>{7r!GVMb5d})r078TVSSSvnO7wulBH=7>fd>vAM1TN-$paLL0~Q4VMG}CBNa7#@NhGmISjK9Z|7Z7J#@?>;I+)eUj=3w^m$fo;E{K1q{)_jG{L9`ekydwdh8FQjNWz}oK(^&W%Mlq*6W#rll|`(Q*$`%EMVl8suei>ss-Ck$hj!~JjPW|0<AzLr`c>~f`CQI?U0)!?beP1Yfi_!+T3+w9Xu8t~-IAoV8kA=T+Y#<kl@d*Z!S=L?hT;4qG#t!DQcMxQ;yg!It6%Z*VrKr_2U^P1D+L6ndWA~^Vk)taxv^)$&@e2Jz&N_7I!V{YMD^svq%dP<-L=m$TGbM^4E5QGu1aKZG(JO8q+C6jV1=%NQYU|EYac8zT_}tPRXV&r5s(xU&qoIYBI1CET&T^a$W7D0xM&=ZM<nD4Q5%lK3Av}iSRco|Do=53SEwcAR*xS(=2{l>lVvY%MZb9=aH9U|B3|N3)(SHQnCCGOPb?p?6>XgVvPCF^lCA6aRXznhnVxDiX5`7t5flgvaEZ;!$Sfc8*s9H3c&rtg-l~5+k5{y-Q}LnX+CDrVi}~X)*P%Qc4vvJ4llZ(cM_tv95QQUFeq_pQIiKri6GtQAa2yBJFesHQ+_*alCRI?_Iv2*4Gl{-pH!h*l#D}GRgvg@B-UuYlk^@BWMQUzdXTn@<$^Qyfnwr%_EFd-)r1y7rsejL%?|QtFh2}PQL0VACenWiHCGD;J-_J&0T#G4Ok_ie#Zcl8om?qyZ)T?2opPhDR#Vw3AYn9lrWcmCMGG%`7RafCE;$1SXq|Z{W_iA_UZzhblT0Hj1o%iUO+N!RTTpW+;(48OSSas}3edTzVmzPon$I-GW1CBe5#Fk?{^TbEwxokHiVUFp{k7?0=G1d^pOHeT>a(L8nm4WhMr{qmSq+i5izxUqSu1ql@(v>OO*0jths9Ql2L1-Y6fPRT>L}84t7xL#}&&M)G21-PEU*}$z_A%-8CW4`ZkEPDU*YtHv%*C3x=X{SEoZp8RH9#6B6RlJbPnkRV_OktUWf=~3V}^1rtNR6`-#hmG(mi66q-5wMHyeBTxda)Og$?l>36Q{%01HO~CU7Lc0Y?HhT4pWkxXRhTr-_hC4g&txI|<cch{gpLn6x1Q2IP&al~lZ3l}1WiD$iI?7+ZF^71h_5*H*Gy0*s^iG$=ujLyEYfN#yE&RdxSo;$x#lI@dkq>`ULI9X4>WE$qF>bUDLen2{QvOUv1xn4Egq=&Dh`*&B}HgPW|KwJMTwn_smLEs?fSmjxN^)C(+{Q{oc&$&?)7oy^nowRtV5!`U|!3Kb7X9B4oyc>n<f5hyf(V5#6h0|^rYI6#p|3J`$-DiR`yB1j|=1=of1OqmlZDxTMmTiFK=9*|T#Da^tc!hG77Qlj@$&Ffz1mvbMpJC_UljPgA>KYM+`7u-!p_OScsKkJEeLdCn-kv2IWZB~n-$qA@?2q}8@!s}Fg4;~;`tB3Cyv9)h+_fs3aV9b*Wq(Fia<^9*FViIvfs}~N2<a^mBc8R%%RYaFAVI0l}*~P_mIGaz0lUjnIg1&L~!H$;LXrHjWY?=M7XCY(TRJJ6F*xD75Ql8SwxT8x%z3#_$P0H)<?WEK7m{+t;&#{>*<EQ_7w5Z<MNQ*JbPLP6~5hMnXSR%;-$l9UR5VGb4Vrie(#X<gkcFFlH>bT(dRE<AKcW&x0zuv`WR;*TYlB_pM{_Y4@F4f>vOoMrPDHXXib+INZ)4<_zpV8TzzTY7}AfAvG@)N8yUoy_oSgR4GQfX((M%&6-S;P+en;C>WO}et>5XSz$Lh;LH%PZ86IcZAjD@_TA)q@a+uB&Gz?yp|y3O%Y!9#u|42EqYh*0XU-*^06}h1?&dfFKP`i7RL-sNgV(afA%heluYoefP&+^i-xRH6itnxMGz9LL4vwwKJ&1HF{df2mk^C5G12O02msRi3AdXI35rLHO>#@Aqo~tPvo;WEuM*x5ORhBgA5P|fB+Bx00G;I5J(vpW0@E0+*ec^o6M$2pY?yN5>nh|4%fZnZSxa&wg`}O^zXOMtuecl5Y7Xq*hI+e;XFBp{sThaXhZm^tH%wTM!MV-6+tSE>@L?l7ENW_9%sJw{?BcJ7Oa(2G@`r;J~BU^k^km3Zr6{{V3&)C<2(j&n>ezB+a@e0C6%e<gm4|kUXYhbFepgD)!|0Adm_-N?2u7Oc|0yk1lKd|5LPRYh#eQ78&2h%!bLz3!u40aw6R%=EYXb$Eot}X`3ivRXKrP*gMSxOBs_NlIGC~U&V+;5U($Y(vQy}H$<9xu-%IJ8%vaTD4-1H~mz+!DFvoG#jWj`VcrRXk5yQY4Y0U>R0eL1>D{KLmBZv!0DC`&^3xkl{3Q4|roqEvmJ^Y307OkP{DTQf#=2hCFMaSuc6uZR&*Msx)jGP(S<<6>?{v#aR7=0cbAcCm4ky>0G#O&JSU4nI_*V<OqWY{INBH%$1`h&ua&?~5!F{ji9&D~#~t?s<NCJd9`dXJ~^FV1;&>D7G<94s?T*FO!+$GPQrgYaHqh+US?6DO01a6)N$LmQCJtVC9cZLjw!n3)c-%GpTgan@m7CuZg=9cdTVT=o9(YVB$H#o56iU4l(?s%^K6eE`h-IoPDKrvRL%G{Il(T6Le9#Msa5Q6+i;&uUjk(_C9t$H=-{)gEv#Hh6)-+SVLSx@WpmP(L9EsFvEi1%benNbe}87+dBV4WOH<#)M1b`Unm9UK6}8E|5}ck00SUv!?s$7gb)I1U@{|P%KbDKQAjN;CO+D<~uEoYq?D#F-m=pnLz+eD58<IFVY$wOd={l3(_l=I2NF^H7f)PMN3zX4w&wGzrw*7)#jeua}u0PvKt9piCT|l5FDkA{Fx&*AZB>fwMg8DuTOF2HgpEJo}!H_d8Yvjz~_$$*-Og&0IEiWV8q?-pcU3cAwovvKm_<2dW^V&*hfdQ#M;HoKM-ZN;Rizb$7=Iq@jYJTZ(1URq%ls(Onknm$ozWnpj){n&6KDj^Y?;(c$~f4CZGFZunv6ymra*3Okx$i^xE=fc{4XCRy_S;7=TjM`x(cI?xo3?q?Kf2t~Y|v=CPEUsV4->dteD}pkQm7sl20rk_Emc@br;}Kw7hlQ9(o#IBS%N+?cEWB!eRg(~(02Hh6e>G4(gvb3u48><YI2r$B?<8DB={J?1DP&a#HWo^JjB5M=+AQkvjbW27ry_?s04S?u*=V8{c^M(X97q5EW2PEmH$Cw$Z{v@*T@h@{yhlyDRJU7{Huq_5G1jvgS(SVs2t{VSQ*ybw5*_vQw6p1b|N4Z!W!6PmH9V{P8XSoTqTAFbtVRz#~ej4`H)>zZ7r`-6!F>nPLL9#z~Uk-PIvE{ezoRs;9knodZ3rZFFCy$19%RJh7;a&9d;Q=qZJf!Fc>4~XoJ(G<Y~h~_<V-#2f*<>URG*;kdiyRlm-RnG#0!L8{Wmr{uM;!l^@s$AkdKV4=Zh6wUjnrgm99G<&=EXTF!U$wMSHwaw)tqY-re#WH2pKpK}I(cazi@@lY-O*>VLQ#IO%iEl4W=|)=_8@~3?~-ZPwZMcs0+1}RC0W!EBv1_c6fjQjaN!~!K)%_wj)$%YHmLFmb2{b&p3N#fg;;sjXLE^j?N5dGWbotQ_8fp|in)7Ta7~BOZy~4*Eyp)4%l$GsZkm|tfH>vHJHqQP#)trhSJbf37))N!FAms!rXW3o(i=6!paQrNS_Dlx`8y}u@OhBI1MLLG7TsxIl;?wAz5LHtrZuDKO<6m`{cuVkP>O2Lpkbh?L=0$P2<~z#^XkETS!siR6-0sygGhHZS6g;*s3y~d`x5T9&0<nVX1f3j)nZ`vDS0_~06mkL%CSZj(a^I=@>{oHvxA;a^JA!fa4C0z50IwXVyxRh@e#A{5ce405yhQIm|gBlYBspY(s&Bo7Ag?EYZZ-)nqw{yM4&B6g~-3ctCu5y*5H(h>orW_bA{$TF8O~b(Lqg&Oq(30e|M@m%@>ibQM_%z5ntpJBBy<8mOK0<^VyhX<;~db_grZe*B78z1KxN4ODg9Eabe)9(pfi$jROBzyiqwNOv@?WoleeaoYb-riL`pf$MsG_<*b|}G81k+%xLM}q|><-sSsSJYt!XG51*b5Q)3QDE_~g7AB3Wqb7Qb7;8;!-;`%uDSEO464W(!%QPPXG#{g!hrI-ZZPY))6qBt%^lF-C`WCx&biY#6pu<fD*fWu1GeuVUYyTK&xE!Bpd;=a$t`6h<z1Nht53mkOvYtVaIu%)<F=E#ZujEhrK<Hw0{?fgiY*o(~C!m!3ttI)2N9p7T1T#hE4O17a!GBGHgS#`dne$*-M8bBBb@+|q0#Uk<Z7{pco`MEg$q2)Dys}G|6{2-+vVHN%m3XnaQ*<4OxkM^mM+2kiA7{{AxpE5_2^#RI9%a3u^!3Vl=?tR>DDdC9WNj)|`|6dZ!<n3mByL)}?3r<@G8DZajjahoW6%xlqB{E2oMC_q?(NzQTr@;CU#B{pA0V(_pWGDL;)cy&BpN=QjlARmt*^{{p<^@i5k4YMx2ncr1GT*{+B@$3)xY8Mx#;BvEghT~F3?eDu!^wOd=AH6Y=a~3bbH>&&9Y*^Q9Z}A%$AUNl91dU2i|F5IdU#h@CQq)b*gVwXDZxR+-*TTDr)4A%u>8e>dalffgs88Y4AHI6)lazrhHn-7LLbb}3OD+BNlHcJdLCjUuDG|Az2H>=+mz6&U?^-<Y8!uB=`ROCvT~l4r%eAmp=uIwWQ|hSP!s5SLzq!o8Z!mM#Q&0wCI+M9P-Q<Q!se`BoNsC)Dp1&^DrtlKQ~KM{+Em9wNDoB)VJBX9^=BVg<t08iJZun&+7?t}!pVShlob$ifPY_{<I8#&+hJJQv-}|v7;~R3UE?IX+=G4qjgPak`^J(L)9l?01Ui|%pKAXMMa|#2NT4(t_)_h8jJG5hfz{JzxlYlfWsn14i(-lLT9m_3KsT-Ie2#_!!Vb&%*^cOteJYH-I_eqdc2XxsmNR=akz*ahHs&g2YjAxQqgNZc8D8%T6KiT;eK7&+z%x<6b4%u@%<Z9mtad7^HZB5HnZoYmgd;H@M$zeasf_YKG2-h--DYq|P6JzhP1?{IKvhMz=bUpS`tAME6hp+-Fc7gvz=l@huiH@zEn=*{AlT<>(Ylu6AlDaa;a3)`U}3HGa%I1jps;%O&}SIsARVhZ6@sg3!I;w5GfhD^KUca!wpUnjMuFp8+P29+VLH!rF1ipSSz>#wY}QK^N^5;@^vOA~`yc5I$<H1`g>=O~MCzN_KU_yF<zlQO08$VDzt6PL$N(|6;zbP<nS~y#X^!%4&yQTvI525mVJCfV<~6$1x?@(Ikb6BQw5iRLUN&WP)mKrUSLlrBPJAT1%bvE3RgJt)=`;$7P!1#%k-S}QRe@_wT~JowW-NrJYrDV<_{9@$M}dtShy^~g<JBpTo{n~I_EaB|Twr4QnC470O~{_Xb=>=^tA~Cz8|QQRBuOGG=M}810W)BUt=uKw=??fUyF6cmE9vW)VG<xi(X)`mnV4Cdw{*prgQb4_f?54L)A^|n!0d0+?7H9ffVeE9lZ~7aqw_?)c>nr@^zokY@-(U*$OxpJ&)g;Jv>XKPCK4GpLEc7TFPDCLbSe0$MV@@_*E1$Q6xhgn`ZZ-JuoqN<7V#~-xKEO(9em9-w-jqWjcu(<jXZZr)RzD*s!rYS(H{^l4P{CqO{3b8Vs}M96;=NrWj7gU5JIl&rZ;mnCop}i0kL;=)s1}wIAIZM{~-AU4EE0W?6MPO*3Kz?5%|eNl&w&jmor_d?DPE#vmd*J(s=nGJomDcI~4d(=-8V+q$I#ip5(h3q>$OG<PL84`e`~9yxfy^5KXus$T8wU25$ziO?$ldY08%+pgttK>scuw@*7Xl>%&G=Zm64cF0q&H<))FWQqmdICE1hcs@RnC!bVT}F^e@aK7THlnpgRt3|3Ir1W<F*$DT+BdEp~4ZAyS<2Qn^EBZi1K{D!Q<#G*V?iVmIzQ!DV|4%~Rv{n+SP!miwT^<WXVe^nic479MGnZqTtr0?u{@ABuDI5-jozg`1Dp$AqET#oxHWNu;%9OBXZ*B*#pgsiy+`LBT}3T?H#cN{1LcZ5<};FY-jaD}KnnQnSGfosWiwagAixMRcubwE%#4qrLBb2WH(?o$NFXNFE8FsQ$D;>V~K00!X+<u?-m5A%_Vc8B4UTCUrn>A|X!LiWB38=va^7dbnzY&oSDvd=@JCf{KAHa;B3?Z+nga@nSf|E|1V9YmA8gq||QDo<7Eq6dky^B}k#x)?zmbYrr}_E=0BXD}1UuneWuI7F8t(}IPxf1XHMRRgk0IQ+nE;%H<~t`;%N?9MUbIiRWw<>fPmFT?3e(l7<y=UQYef^~CC9G+uLyG)5P@{24KpKg{nu!SjI;Tj$NL&xR68z${@=tc%?S&Vop5`Ztd#f!e-D~9P~7UH+9GKhfSRY0JyOymqyW;SQc&#U7X91<KAf!fR=bJ|9RPu0Vk+XdDj3UW|tg$Mz}Umj`l8KQ=>MaC@(+t;XtTay4)$=BkSt57}(<foc+0WmDNQ8X*2YPYsGE_8Z9SQtJ(_%T3)t+<jJ*pahnLWcd?StY|e%U0t8%vglq5ZFnS3zI0JZB{%I@dRaj7d9dQK~<7jVQoTz_GfT<=Th$~(r?}^I>?Al+Wju}Ca(YiVA<ZvoxvPby1%%j`_#Clv)dLJ{oehxreC9;n=!g@bwCaffI2u3U>(hjJeWY<OSgoE$SUt(4S1sOY{n{0E}Dc)rN=an2&Xy7z@mh@uY6}1aHf-Bz9l#?Dz3BE(84R7Cr?b$<DzH$0Vb`X{!lcZ>&yTIlCEA6Q|wY<5$n6Q42|i7?fco{8li;JTfGpn`Frf<Q01Fm$h_lr&eE6;>HuNCBX3Y|D&v73MLlH1q6d~6bOW_&E^#kF2`<e#0&?gkX+u}9al+|LY1PV@_|{XjD)!DvGwmP25LG==RU_Pp7sx>|JBZnp_Q_GT<p*-dqy+V8|LirKHdGJ!Ha#f*jE4T;exSWIKPIsa!0_|P+lyQ;yXCfS`G`q)=1^rg4=lVyjy$sKDxHE2KL1=8$1+((23k(oKpzQsB9uubif?>R96e5@B;@}F<+2`$@qkn?_Uir5#pp?7341iuQE`}#{6WgT4UZE15f;h@k(~!NyIBI4rk%!lH?`T+@|B~7lp1WBEBtwHA2>H`6%?dP!4{k3l;T>KrBto_bZ*e`(9)bX4Kld6=HL2u6fUk=0UMDbn6wjX{>XpP5`jN4j9@u(>?^9L?;of*$Pn@byC9d2-gq!|H6uT$nmrsH8WfwvY$h}8A7INGD}(@6&G*+d{SN+?R`B3OG1Wk~2CmRMv+9}{iWIn#?*ag6)<cTW0|qBM<rNU&EGOWvfe*W|6;f@5N!r+Bi9vOHC;ebE!l^m<QHGWJZ**lp>&i}4ex5N-o~9yfP<K_gICU9Myv1Csif9MxNwJ%XNmsw#plH7?<#1X8FZhv?1-;)+MVd_*y~^!`zFUQZkJ7BwzAx0{?E1lRSm<uX)|2xQvI^;TSDPmdx?n_WE&F0C${^@7mKTZP7cK8wJ&0gRgkuPh7Gr2nObCWnWONBgT-MWyu!)|c7@`$~(_@P8a=5YzwGnz;@`@#qx66{!lU92^9qo`q$?&;=y-l0iAsZQ4YJh7_Y*4(4`#iqw0|#n(*H+}3=r#VgP*17l`qA=YI>54_`cW()tI0%?ei)3{{QPpXWQi+d-8D^#G=Bw&+0y;vWCWeyY?VI#5BqHd*tg&!eAdJxK_;lBH5;@ZqE81_Nv*tPk6y{#c<ErrwDr`?OKvlx^G02c+(8bVkq)3e7KcvBLQBtrWjSkzQ*8}TG?-OW0((N&N@O0o{79mrm=`2ogeK${8o|F1kO&j}HPh$mCbH0Vke%gcL)jCmOY~Po7HT?;?Xd<@K2zd9(R3wXAIc?>%deT5B?yR6%h|R|z{G)h`0(w1Nl<u^PUIGH;-rwA`YrsF9+T`q)79W!>a8<Y%AGgbtjWU@LJEt)us{YHr|c;Tt&fwepfuR$z_4WsB3kt$K>iW~DGN*O56Cp>?s`iL-IymN40{4J_UGO&C1UC64n&tb|Jqc(+o+DPo3@S%9Y+H!M0J>cU0JgnTcq7e{DsL|u|&kLBA9prA_26R1wdTZ=bWe{b0YQb9nizn`=I$pQ(=Aa6$f<|hX#+5npNY&m&>CamKh^542Q59HHM=r1U5;p#(QyA3F<_E8!grmZ2?be8;L8%sdZIL-LnJE<0S$jwIC(xGrh2VjnZgZg|k5PTGa;#_<;y_-tAypUB5tIvF>7k9E5B2{d-87p?ZLHWScGisLgmHNtA_@NuX_8o(z;mnH<dpizyCO_!tA>nCLjL44v+_B$UGOrbFKqT(&04?OQ-N4=O`xvNEY@3Snv>@6At!Apn*4TA%*{JUa!i5EO9+CN|`OSn)JwKFF}LnOR4&fNH{#D;sV4AVez)7^xwjo13o^uR!1A9Np$mKk3yR`M!qZb346*Oc=){%>7V}kVTB>PRA8}!6m=wlb(p9elf?KOELPS(r`2NkQrh5qQ2oLZK>iC#0QGGQ~tgON9L`U$7=<i3>-Ue`apFSbmJqBz+Zekn*2cRH%igqNeb>cu@m8J@irLA+w+IP+$V!+FoQ*HQX03hc~_QSQ<q-TpKDRhTm&11_0Fh7v_;Tj#es>ryN^T78kYH;_#8mR*N)<sZ$*!D;f#4lz=RIgTBi=;GQRBY5C?Z|G95l^SfLDzW{V9H(%J)7rV|acZNY4-`4$s63%3@=GisH5G;AQ;Wz_)TC3J%;1aB$+wh#xsewZ#OcATHkz^R$mEzp=U6mMcEBZVV8DEL^gbF|T@>YMOlrf1zUJ)a<(4RN|QVt4{pJ)K0S>z>fC!}MstUfj}2KjO|YK#R!EfiaY3r<oBsL>Rpoi2zG2EH*L<aoGWT{>8X3m_h#NSld$($0sv{s*YNTKty!+r~sSbHt|p;#-kC_2s@+VtVcHf{5qU{F&=FgHgOW6ck6K$GQNg}R&A_-z>+$`h???-v7b?oOEZHW1U}zJ%Tb9Q^Be9RAo4F8^RmHN8*B!4VXR|;d+bC!U!R`4fpUVz&UQ(P!L>l~Cj{&B7Esjr!U{5WqUkGu9e3Nv%N1()05px;gT=Mh&TT8J!gR^C_41P?t^wmbE;gWjrjbPaSR7U!<OueKavcDWULQcJjLC@xIK3wXI~BUH*<V29Il9vW#8}Mmz@-Ie1knH8zX@M(qrc5QY8r_VM>w~c?*@XdoH+ZXw!wRZ>L0zND=V5%3kiT=-l?Fa6n*HE8kjmD)p?1W4qZcYr%Sx^9*w3|B^t+h<3)n$2n|Mp^&YQn>o5C$h2p0{M0kFf4XsvN5VPOtUYeshv6X|LXfv@2T`2CK6E(_M7+=w+(AK*ICVB)>H|3~Ao9Dhx<@ZZiNcLUh6HI5QX=FlIsVRs%M9di_ku7Sw0wxY}bV1^>8`&8CTxMzVxlnHm7)mx(xeKgiU~bs->275K5ZRMs8-@$?sEia_yt(Zo_hIs++e)vao@G6cre(vY9uPL`c8o#Y??r8!o@TG1C^NC4^gS$nj9!`^u4!n8DO}Gq3@~EgNKViJ;a0a^jfI}V9Eh;M;k!sr`qEhMse&WohItz=*_#+DAd#n3NAIj76L<H=?`ieDRyORYLII<6aFs&U+?dG+5S%R<(<OQT00McySk&zA)}S$GbS&7K-Y81RnsT!lC~{sI*bm7o*n3d^mD!LvLZJ(Z>ZN|C_>uY{Hy5)^)~!mzm2dTqs+{yu`l$?QH9;*9^x2Qq>M$cUv|y_wHz?iJ!`U%DO*9A9Gan;vy1w={z{nY`z*@6xxzIFWt1T3`fU$Z=JpRGm{d9+LGD2gIdY~~|Qq-@hI2m5*>%11l(Dcy-zOa+eU_fgmO=yFUA~8rk=9P_+mlfc{-)tW-<h>Y~d)?PAp~mw;^;{P0*Q5ZwRjW`N>7uHIof|$4u5&#HBBeWlJ#F3I>bssPjJ5k0e2{W`_<-ARrWaf?rC&EHzroF?A&kTh8wyJyB?Myhvaa$-BMZ6dZp;*Tg%)9Cmp0noy#bU69w?48p!@$gY(y}^^*gIK=e9BESTd4&SPjfSm;<8LcF|(Q)|smnA_G!5;S5tmp;(}L{ckjp_#lE;>lb#BsT*l<etMNQvkG0|xJseL;L4!1<;BhiC2(~+Kve28Tb3O2&SZ~HC}F!en8Q+}l$}4rq7rQRQWun!Efu2B;+U>5<x2`gM<;~CeD%LWrWOm5<y;{{N3MAQBq8n)&y8!jcMp(Yk@HIXP3Mw{u1H8yW}0RejtK`y_=Q8fzHl<!Px5zPi5@Xu8`g%!vc)qtjR61Wr;xR4C|c`~zjs3Rbkc_d3;I+tjt^>ZLw&Wx%1*=Y#(971WV0#@%y|RQTU#BM`brJ*rE|$H6S+zkRcFszWXJ(wqnJD0o7bxSM1Gb*?7#ht$5eS7ynT7mt}7L4D3B_bJ&DY3mT@&_L`E0brVc#@z`SG#MnvqQb8<mfg2e-10-9{!ma)w|$D@YRGYrgLzJx|GF<ZgPPZn-y1V10@K`!IBU#@<?KKrOZe)%V;<;@s=C0C)*qj39>+eu+5{V*c7x{`Q_!TE6)aWptsG?dEI+%1LZZemdifzyG|K!NpNHfPtOQ}M(G?ebr+8RwxDq#UJ*RuT?5*cuL%8+?=;6|~+uQB^4_p}P;zgQ6*3-@^JDF?Sm{?ZM-ZA&~&^57Ler3&?-J+~ZCDDG#)ZhtORT_*S^9mk28dhl48_!}K0=#fBqZ^>e{Wm#P{?N&eKLpTKd)Q5XMBxd7jKXzw+6p(Zf$*i0x3_qjB?t~?Sc>%+=gh!f#BHj!_>`T7S?i7vS2nzeHR=p(E3W1ZC_(L4k`(`fu3T?!)}yVJHOlU0G!Z^x36X-=BZTm=6Cm-eGz*sG$3bPoWKG|pN1tVl$-J*Pok-9n9W*ZCVrEUeWS7W80>`npm>XreZ1DPKk|0j_8^^cyn8bTKltILMy;C50-)AF$$J<4{!LpFJ#njq~NA^|v`|=U9G<tHAb^sCa=l%^j7T0)Tkwrnb%UA;8ZQx_|Zyg56&<0VT6gO85j<A1AtU=WltrrP}@q6h*l)5Yn>H^h%is2ux9`o4REgP)bOGL@KRU+vL%og>6Uc>nB1afecfVfeOPT(~rHDwTVbU<MLEYNVBhg2nE4gt^Kgl9@m_(pp05vI+YGhI^!go1CvBaP+7FpRuS>DkTgrFypF^>fAM@-?jn`T7x}O1F=|hQj2qMf^xbls4^`+@<gQOY#|pRDF?Y(Fjr^aAg4mU=fbH3W{C}9rACiN#5FR?Ap+79l0SDX1|5YtTqwns`IfQo-Xqi^?9I%rK_+s~X5k~`UKm{^Ca&!<UT?6GU+^B#?`y~GUYH+~LRe{ZhA6CLUcEr|w3<e>ehnV~`%Fc2IFQyi>!l(p!!hZ?oV49T4IaIEW#Nb=7|BgLSRquR8E$Jv$Te`{Q)po-#n1@E_AR6T#8YZHD!)O<61EXH-tpbWvqY+A36W|tj`nuIi&b*PT43^;5`HZ8$9rrSkGqeQ_2Z~UdC98JKRWo0tcg~klJLBGbdS66zHg7|225tc#WY1BZq9<vhn>5aPTos7dqG8{So*2CdlmU4lmx)2H)wg{9s>VFy`ae<R=Jc2dXY#JNQq`<i%a>0Ny4Q046|eE8Dyyy2-;%zq9ptkj%;7Id@6YGuOtAeAp!|*6bZ<mhEtB)qG#pJR<U`TdMw@IR2)R8z*U3iW?G|$LLJ=H4{Zz*tY3dz#A*%$kcBO#W2pWjpRr9DaCsrSIN>;N|Wy%pq;PDkl;oF!pLk#!s?5uAQPx1gn?T`Yf5#o{+VJ0CMA87m?pLrI{A6A=N#kRII+$%D&0@A+N)1;<9Jm`zrSxF+i_ZG>_$%pYVmH09nP4@f8lg(`mtEuJ4Y$BknFTF^UX`L4)+sDhv@J@TL$ccT`X-;-a@ec`f;gk6^Ns)LIKE2b|Cx-)RFhtNRUvjdPQydOGc%(3Id1-+!rO9*wXa$c;Z6^%{BUvGW!Kg{%g*%)Yv%*<Av|Z@o-?W|qbw{^abl;aHXDh~{4&Z`U)Q}|o6)+b`+v%B(8=I1~>SWl2J==0Wn|cC)VTPJE@{#~($1V@_FucOi=hCC6?ollWg0u06>QPPITFMq-JKoYa^n}Q}p{BFQY<`w+4urWKP5C>fGy>l?uc)>G?y^fznbP-}ztY2UK!s#<5<YP+hui!J(k{)LHvF>xco8xMG)fex#8ixYe)3wn6&|Jeb8=vTMB--d;n;Y_r{F!|*i8W47B#sA@MeJ7M3bvV!8HzJ-_D5&D31KvZcAMsXg`Ww?yNCzLA*7de%)HI_(hC&sT7sof#_7xNNgpG2*PP`8?bH`MW0`wQobAnRkeW4;#GqWe>0t3T4<d$l`m=5n9O&ZR4r<Cg;&5mo^2Xpt_<V}zM()9mcpfj0Pu+jSHl%0uPqKptZmW8p8sC&HR2Uv;-&Miy6Jsr)zyYbM_mq`lW$uxTp%Icg<w=YP2r^<@e=U}c&(c?Sshb;%yqB!dalQc4Zne(5+*fl_CHERH6{Rh_Ii^hK7wcZCQW1>M75$6P}}s?P-^%t-xVC2v|qkE#*igip=_Xz81jZRcEnd<TiKFcqQ<?LnpPtD+;l7&sc{piSR$aTnttfo{3t_+$Cd@~fMpXZLs)VIU@X#2$%n;~ukru0ha2*5&ms~c%^+UcFpGhRwdmqXwiqM`#PoI`3G7hXLJw_~!|?b=FGfOV4AD^>iZt|Z^hqh6>sy&ZTbzALm2{R~sdpH@VS_3dS5Mp4vd~3KmA5G4Ux;k9NUMC>e|0)c$!zMMIDPP_#ZA3ga?|6&t>`dY17X&zJ&3@Dia_AmE%Y({6e`D&2TAJ<TCNMe5cCAa3Hf-!Mi;`H%f&HZXbV+_!Syiz#s|>%CuM@~6d>`J<_goxoUwbRM*y+zVk;H?NZg`OjfNr)mwYs$?CS-C8k}sUox-}6U5F3n39V4A#DfDFP3m_s6zzEmU7@|Z`~sBtNvDx$!1u`ubew?|Veqnifos}XRvPdz*?jvAkapfo>vKvoe14B;<gf@)Hf4MPZo~=f_8{KG<i~|a$B2QEt(RXD+JtzHJiyVAng|v6Bs4~IMdnd066pUW!JzODykBVr2GJi}RK{X!PZ{+o!*?ZLV4X{SA#KwO3zh<bbzRyc8+PgaT#MpHBe#A@&c-f&Y(Lq;HTJ1Y>)gOw!#t4vAJdXIv<=cw1gVy7mdYttqCUR<Xz|k;d)TGSnjLf;JeqHME#YqHdH;oERHu!3N+QM2JOUs66bbx+lXH_qs=MGi$IYlvaQ)5&OX6{=TLIac$HkBI>Ri97n#>f|F0hkpdWoS)8Bw0<rfjw8_GE#uf$<Ei0zw|1V#dY|$U9*|>PnPpc-R{K(sp!U)?A5|Vt0auvsR;Ddy#fO_XP)(n)pG?V=62=^?IoH({NhTr2s2xvrJ#&G_Se#a3_bO+Z>9LP)s4Rd<u*^EDXM2CQ)J2OlPaVm)#@5GwNl`UXtaACUF=;Eq{Q%tsTiDEw>GVH53{MW@$`S;RwXYM=%`#cA8k~*HtVyv~g8&@GNeUf8g93<R~CGlv@ZiWV=##Ik3)@@G-qfC=90x8pQ-efOpOdfjY;Dk1}qzGN=FXG4?nfu_g=lZl3}G1%AwX9|nhFj-<5ON>!A}&Pe<|y@st+A8A0@q|>l05wGP)l#lvuRuh{?HbHt6YP@%s0siTyeyFTv-j`Oh7sK^UwrXAEZ$<v1A~)14G~#9q@A8h-7}veu;vBl8b<IqSf3Uwqdtj&s(Z%|qV>JB4|BVa7Arl~K2?}{;O_qH)17^o(pxC%~WY#@l1bx%$T*2fOY)YK^k>f|fcbDWDaWahkaer@SA=7iPgHRfAW}B-7@*`1XLvN9-zTK4K%_I4eZ&Kg&0Yik5AG8C!D}7)VUtppAPs)I*e}F=SIH3YaSQLtQv&Y+Wb-JyHt?YKV(@PW!umObzVNMeUMZHhaAx$Yz`6n`BKveQg+P_di(+AdIj)2m_g>G*+&3=M@NFNm89EBf3-^>4kcw^L{oQ*baLGu$IalXl<M`zbg`rqiy;!c@xa(i4GbVqoC9?lOep*>Jm>rIKTu<s%}icW3THOc5rsN=|i7_stLmc!PM<`ejcq7O#2<@Na>pVN6kXO!FgY^Sr79A>Rpn{AaEHMlh>VLt#9G@rT91S0GIwQ-iftGHr530ozsN#bWTXg|5`DO-`=tB)>Cxc||nFT@$c1#A9am4CrQ3Yvw@jifU$0IQ1&Q~D?i^}Ly9hcI*)!IG`~P~`v0ojX-7)bn$ksroFakN&;WJMtKKJU!2fKB@P<02#1uI5?+IM|sLSN-r2fc^B?O^~yI#uBZqVroW)wZLX917Ezv09sx~aFd;YH8R}x^dY$)?T^hknN>FcOXrtTQLDq!5vfEA3gZKsq-gboLEDdmPch{(vC`MJ@P!EFY_=56|L7(X;bb`iMP^l<58JeQ!m=uAX=DsgT35_rJNc5vFXsi7H-67`KDTfu_bM88Gh;XIj;RKmudEyp>W4@?d?O*iGMU(m{%F?5@b3R>McT}s8Z)P+Aq>U?1>dWd3Z><HE{i@ETN_IJRS_Ce_|I<q{Js1{7v^kp#z}|!?mX2z1ia-f88Jc?I@7k<5z#MYKzG|%pGNWfh6Nt%EJE+H4uSXP;;~omUoiRf@gb!vy$-xdQ2&dMB6z*fkE0>er0Q;IYu$Pe<#uQw?_h|`wvZIk#%>y|5P9R`zE>YGmbzGXT29`sYODG0;OYUE@>K=yB=q9NiTb@5HS+~-Xh;1s#Xr7?V!WR*fpe4rVK`5^bJ7NJBrGknk5#nwWRD@)G^j>pDbKk_FMr40+>UHqwB^B4No5}N^kh<=|BAh<<W*W`UonXdG%NT_@ck+phMi|XQ@Z|PF>e+-1l&S=X4W39W!f>3Vo23FQ5DYkbJe9=%ztxn_Mawirf3<fgwxEwV_=X7o4tn7JgqnSqqtVVorB~RvCf$+9b*>m5g|4l0&&r)Zkw3DiSRJjeUvgcCn4Tr^J2>OT?PQ~VH`(NmS-*`K=7;8XXb-3UX8!y4@l7OY5-!h0SR7mWM}xHz;GQ_nqqrW>+divK@5aOFy{T!QR;35B+3^>lUCLh4JuhseAuvU`dr@+F9z6Q)1>8VPTP0;0L4Yd>HT_n|gO;4d|I~qakJ=KIJ`dl`kx;l!YmG!YGom>iL543YYWIayc8QjWK<Ogf@uCNGWjtdC9U#%*2?)){d-SUQ$<0!=;CtXfW@&3%mD-;Mvpo|9gXfTdRl&bxxkcYXxiJ`U3I-_7BDHS^_ql%-k}yU(L=^)KTajq9Zp)PZ7eI#d6QpTy`WDVLgfSXd=|^{-1I61bNItW?j+bs9-kFACA7vW}Cthg9oUUXW3lm97E?^VTi11`%X0`qo#|}KUc}-95xBG~VNvO4wsyD9nYfSy0SY#oY2We46d6>#}aJqv6?}O7X2$&+kGA%tz{g{<MBbX_L*UJ6G2V@W{I6qoHr|~ws+re{H7A5OL^gS%eN-z+!-($$1r;wqh;A5O=XsC;YmW?%E3kC2HRViQVd~V1>zE6WT2&1%KgoyvgfFUdTW3YHIAGV0ApA1fLJT;!wkD*t|h3tH-R#B6Y@tlVX|Hc7iA{v?jf;3Q=8w5pWS8C#AFlAeQzbH8y>4t7+Luv>BqnYfbewpAk=73r8rRu2{k02mRC{(P}x~lc&HE$c<FX+qO!Ek}-cC|tQgyactDn+Zfc;_tuw7~0oTcaFkkysKQbGz)oHf0R(q<G+x-yon>V7Z*w2t*G)up*S@ZyH97i!<UahQ9KrGERVwf{kK0iCKvbe2BV7immm8Ge<Kgh~8OHT8qma3hTGdO{`RI5N7jPE0vR#dKvLNSr%kG=H{pm1T{u_K?F!0(c|{h-3wvqz^sZ+prFk6IcT14{ABK36e~%e$LyzRN9umt+bg*HRcd@6kV#(MaP9jKa6LYD$Ia<8A7p<jAEqfxt{i<jYu{=*nrlx*IKGg#eiQUky8RW$`T{xGA_YnLvt`2BBW_RwzWOiPx9X7Iq(mDoXF^o79P*<RJZ~@#Sx|K#!F9Uh@=0nK5idc!Tzr&UhI;~y0Ix*Np}!A3r5u_!OwFs<-|>hHJXF&B+s2m>S{x(eHeL`GWC8*cL%!5U=%oa8IZ8!^YI}+~+^Ugk9O6yFl$;M2K_HDlVtm~(CwskX@^VY;PlNM_)szjzPajsJ$n;f7Y=?&}4GBG{kkbrc3k+tpryi@$IfBDD181%Mw9Mthx*RAWEhplI!BxpTs>3UA0m!P$n{4qQM6JnWv?4$nyA<YKLJMy%_1gk~Wnl5eG|L}S1TXEjy(SYo;OmC)eV!y*j+tC}uO!5=o}bQGP#Oo1X8m5T1c|gL?_B!Q4%OBL=O&hOMyx#QN^fy)6LUnzPG+#5*ab?dsWHgMau~db9vF2TDJF$-@oXKIkQ_i-lJgkh5gWjDTB-%)<8oT2djZLavz8oG6EMj1wOX*67ypR8QQsVwK0;!y%h`awFf9`d<7}td#>Sct!qR{R_`I!jPw~9~p<p=|0BU&?;`i9LfE;xbe>_rV{RoLbm$rI=i=9Y@$xPMQgCxnOQ44w15QIRi!}9!%qt@k4gXUTI7o7xv`a3Ydsi`Q_%vrVNpr$qf`h+Z&b;kU)hEWWcse-`Wd*d#<9J7kKf5KCwubH)sgAd1R4D6)D5M#(PO04+%E(utJc2!mJ+XE5Ew}ws^Z{Zj$?II8b&(dmYT@ENNd_m@7VS%xB*n7!dsuyR|ykrq10W0x=WhAm^AOv6N`=S)$m)#R5$k2=FV}Ty0+iq&wuY=#XrLl@z>xh8|{caToGmVfyB`~BaXuLKje`SY?VTU4K<R{3b<rtpwl$CaO7LGuB)OT0!XlxQ4-y`fUd0uOMd&^dRNoNZZHH4z*5XvzI2u|yw@(1*5`H|*)1l_>!wnivPR4CDrfARlYRb&4+w~-KBS#H&c2cR($-sq|B4-Yg){T?elO11X#a`sLatl%}`<MnrJDPTTTw_I|_!c>G1DZ($fwcy#1z|jUNV*OtM6R{@dQqsslRNo;%OL?pN)On=I!fv_3w!yWkFm*zVW<~WxxY-8X5y&8{PydRRk)m{`&)&^OV2yuQ9a9Y%3S1tXAL)OgfN}S)IANfGgnV;jlPbJz2W`FL>38<0pm{;P-<NOa`|qgj&~!Um3nyACO(hCLZUxs7UL)w6Hq(%|oe-)j*VSMo;{ei_&_ysFAd6MzQnMfmr%>(MX{VJy%BE-vWb26vitHBnAI$DI1P4I^W9j9;G6IiUav|I6q@XnvQm<RwE#^6;N_gV+G9DSDGkKT3s;sC%M$9&DXuAGIS!i?vvX-d{iMDZKQ@gojqPI#v+`A~;J1qqLr{2c{PtJdvwELkoT6`1XGsd*lWnUs>Zx;ABx`E2wtm4TNYb(>8*dK*>wpa&(5P1)-fgeAC6`D1Qv0loyIW{(nj`ggfE}93af=xP$zAd)GWT!7APl0Q(PUd^to&`juCakq|xMoK=PuvXjL&Q^Kq#Bt>li@`+iO_%{$&Z+#?Q{SNq`B!gpEf9T2Nj<;0r4d(59mu2_90ql>!zV5;AsW##u|*(V~&1dFqjH!CW(U*pT-Kcdj^7D52|~X+JeG9Hdg^hZPE9^ejf?FOV_5Mg*9AAd#2z)Yd&MN`dXb#t=NbW$<4mKPF{==HQ(K*$wI=f;Rc{CAku&8e?1VD$_!+<^*($5b`|FoQSRtQ)s$gt^sDbb&GMxJ&^r0~mY}UI=nRyF;H`0NGWW|4&8C%Yc5!KVI+mTQGD)7s5UjRJYmJEeE%D&DI<mhQ+fO|qpE;;8+>Fo@@M|P;nQ(^;@)`;<xr`u~oJuVSyRvMmw3y2}eJ5aw2H=uZ|9|6F&G`fKQAxAF-vOn#sfHRAKG$ZBZ{!$5S<DD9Nwgmew2cQFw1Jol!eM=2^M(uD>|u^>nAsO6{~OI(0`e-k-8MYgB)}a1VZ?EqA04ob<3)W}JJ2E;ci22*6d#18T2qUU;Z{L=`7=qz;df1*9AKCg0{oKn$}o{UYyj5;2{>!}hyp{i1g7T%W{asW@g&vq|3L7{Rh0letR6=mq5H;*<V%}&H9V}uY_Nu>wUcRG$>?YN+W`<>Lvd^C4F_1JTzg(RNV9jr!oZ;~wkw_Beci;~ZK<$gEgXN?J()(NB~DlV#?HSM-?hzV!{n0mUo!uq2PqucqQwdc*7TpTSGgz&v{Fc=YaVwyRrAY{t13vkoLVYLZHW5ak<hE4lJ;k9v1=Rpb;#33>##J}%kr(=gUA$t{8d5p`TGTKO}l_o-~#X+22mytA0|UOS5M3!gOEr-%A!%oG*9(9t_Lw<u9Tp=wym9|g^1Dc&j2RUj4^R6`Kf!&b>GU=F@!@8K*}aB$XTs<N=DO3j;2#BO@hw~LnvcJDgct6#%N%RSv>q{yu%3rH_m>$v61D|lzfk8h#Xos|03DQge;3zO8yu%I3mi)pR!{qYD^g-R)fTL8=mhb6C0>sn+WI4ekl`&yVx9^35VsG4sht0pzh9&xECR8EgepdPV(yqlv;NDfSB?G^fxi1cp8O|H^XcT<;P<J-x9{>{YwoB1O<GF?sc@oa=aBRq`4KOf(vMw_8vO(hmk~(9|JfaXmMDdi^gxqw(HCb4>ystKt?@gX@1q^u#`j8YUku(_gu$VS3H;0t-hf_L)&VT<}=Kf@CtNSi=x*i4euGveIFG-aG1#{Uqk$;jAuyhF!x3D#TU+e>m9BbUL{L1#*%=VM8!bF(L8M$0!Jhbzs9oSmYZ~BTU<c6<}JnVO?a(!?SxBT2}o<0fR<IK6QG737Z$ZR(Bp$*GE$?{Lr4p579oHL%VR`3(+CY<^Qr;#sR3RIgP_%%|1>}dD?H*d8=Jte0hC_@rr4(q7RlY*;7*nUWc;l94OQc|4vmoRxJuRhP3~Se;C2PNW`0UY4=hHN5Fg3;*j`vG!GW3WEov8s?o=ad;R6rlEQuERdph~wHtkpE(5^0?isFNS&Ae4mwau_M#M|FNH?<DxtgKu^Wy&<SESjWML2!lQqgp`8<RgYjB#kp5Wb4(1psmE`J(voazAwn|0K)-cR8CfOvP1_tXm1@=8xBj|hUc=zU<c<y$H^elTwG?2Fef{v6^2mAQoCR)k%vKn_0cAQRYv@DUu)1_rj<0J0z=n06*oIxKnr<v>exn~=o~xsAYGWP&E#}6mf-OTK*9fXv%u3Ra6vrwO|}||IIF9xpK5zr)p66DSs9o*_?3Lrx&avEol?S_Ze<B%d9NujdHrl+I~Re>t;6L@2urw*btd{PAN|Av*7)wZ8#n}P37avc>AOn|l>tJYuV*E`{9=xkc?htOAkN|0TFQPSV<_@m4H}sbd0wzCiDkHqg`1c9pkpF{7KQ>X7ZFrtTbr@&GjbO1K4|YN1gluhQG?jW)>E@44k;`|Xltq4L`{sQoUbF{6-QJp4wM{!^B7vVJCm+~!MJvWQ%vj2fkdqux4dK$s?bO%gzm6<pu0-Z-O(iCGFQY7dd#u-<gA!cc#fKmHxx7djf&U9tPNF9UW$5XVuBhb`#L&Oq$o+Dh%l>}N?se0-nyI!CH3EPK;*_5f$9`8KcKBv)&E4!i%LsU;H!VUh?H<IMh9l&*iOY6?6%oEx@;(<NHm7{9HI```xE2jjo_0y@$_pZE%~BxSz(k36%;-LUKQxfe+Ju>5rC&>SzUpw7@ZAlGqN0}Nd&W;oaHbw(yh=NAN|Fl$L;F+vR?P43SA5E-g_%}=BOCg3*Rhs6~e+W;^Og~goYHq5?cd@YRx!BMfV!WRS@EEjd2qeMeu}&O9_3K$Tv}YOh9}7*>5Dn4H_*=vl6rdWdNX;^3!-Ekw$EmOxXt(GB^Ppg6)IDVUh;=JfIQj{&#<auMhYWYPs`(3+TdA{eW_vvG5pO4gwLvI<1`eTjcY@?GgozQJe$M0d9YLM*2*6L$uCJSSO@b20qX<3&h>+tyKWUYGy|?+Gjt<^cACC_WXayzJD37mDt<;Qq)W7l#YrlBEXqv+zOmIT40%#Y&y7tM+Rt^xZoP@29=ew%&!~+e}C}u%4r)lfEtFi4_!R?tcj1gRaj#J&K$eY?<Z{WdGhCwh_La%?!mUk7^CH`Gi(nNN-04U-myluRzeMiDeJ{KEKCzo)|Eq&pd>8xw5j~hvtLpPrvw7*#3(d0ov!+A7^Fj{;9B-)A^}&chxW*2uK6d;9USqxt|^Co5W+4-lHb9T)zh?*zf@LTyesp`&KTL;2=J>cJS60UG0=I6jY<5?tZidLiQnCHg1#hR&B6O_8||cBaf#*Mpy^GEF8TtV1MepGHqugH1{OfpziC8;)*F|t`7&7%GMQ?vOim6@i&0@vVJQj^i^78mvI#2FNCn@}0@kGh8G;M7!$Un0u(au2CDl*+5HvLdQ)%#|O~}2QweTYer&?9fq7^G{3C5=>k3|M?fWzP)!PXtC$)7Z3xKGNP`AM%H>bEnO015Xc1V{VvNPs&~%vA#oL%gjEqmV^Njj>h^8w$)I<UvsnP}qPHU512>k$1<oz50t&JI1M@UDAg+v&STKpGM{Db||pvLsji|#!9|P&Q1hqjz$`{D>0wZJISo8@U{EX>^cBQ`$j<83{ckh7|W7y>$SCbYQyXcX@`0S%B5beWA=TDuOQ!WV&wcSnXHw&orm_|yGS+@E^Gc?IiQ9O;3+96Ensr>I}~Z_7|F|ch9OKufNm$iMvidu_cE!%U&I;%%ZWgWmE=ZoUKWg`U>k6h(2Kws8oK*6x=ajO1>()>tv;dmZU|%}R`kw&wJ_gbSQhuIPnRwDN)TMY@v?uPZ{iiUzSfPCTp&{d<`{zWLrmTu@^3*p_3tw9gb}XaBP_7`z;tnM^p8QJYqovhx1$oyiMspV#DkrP9fS|W=xKV0S7f*`DdNUUbMwzn8{)f&xe6Z5E|I~hJlrgP@Ec7--L?+d(qMS;c&h<MF5DIeIX)xYM*^=31S6*!5>KYT7Zb&~v_p3ty40Fx)SJbvZR89G)T&<MEj{#c^=W<lGazVo7bS4KyYRA=eBwW}{z`{Uj?4}6v%C`G;whgk8hx1z!Oit-!B|aOm-FSqGGSKnvxTw^jUUb_b<H#gert{<(WaqYkQo)-7F@nPO#nvL7kkOwM`eCA))=6wA#kLqoTE82he+d^dgiS#?%NOz3FW+UEK+g#=P1T$)o5C2Q-kkC4HQNvGH;=GJW+0+_WcCPhO2mX0fWUGKD@6dYFXe4<ooM|brmjjMm+>1%#K{?eH!P+5z%mY;$l%_ZT{I>@d%=N>7Of(jYu=DP|RfAztR)^+j6MH45C1?w@U<OS$o(Zm|VStC5oG9O{-fDglk-Zoe^0IN5(`~wKsQMko<9^BEt&gBOhP3^a{0}YkeznHaw)n+7*gNf)c>RaCq0W?U+|QT*GTV5^ts~-4B6c?fIWkMS=WL)B-4EEW5<L8{1D;Vme`3t+F)2U{HEYgAWNRemhoWvwzUT5lk-vs>o2OFR%lFc&P_G$4_*L8wkba5KVQL;jgJ&P8~1rRLjY|?$A#=5~)HoFTU7|40Z0V%$gE3Qta%9fC$@J?Y%HBz3%DI&`6~%c+4=+<f{DBsDnv`hkHv&scM8BE-_NkaZ!&(zQ+n6RQe423)l0~lExBX+~40ZB;hP6`Mu9Iw4ubKnHH9sRqPrj?6E}w=tR~uGm-?0&3_xPdxFo-$e~Ny^bxeZGt594;DKO*Jz?gk9OV_^s6Cy$Ohw1-G9PV2;pFc7@?~QL1>hliFTm<vqP5G3wrS9lSV|_H1fiTc5Y-!W>Jdl76P^bb0|J2Qq&avKH;|YSXiZ^{5g4<nnQ`kJ{v9c$%@BD<)b}l*MAV8H-`oVGj|R})MD{BRE0Ufvot1z%XLDVtrvq1wSUEWjyL!^!fS`Pj+d~k($GxyTsX2e4oNu)JOwdBIB~9`XOQ#eL!zcDDFtZzQq!G^iIY{K&BRh-lbG=s)M-hUD*S+MJ3*Nj7>W&Uw)zbs6b}3cE9N;zDp3K1f8RS|95RY^R7~ECVZB+-f*@wY#*GS_`4w*UHgTJpa3Y-(d=Eq2vT^h8$nu}9+JrR~eK|JzgsVs<iwB_cYPH<o}$~N~cB%annkWrn8AGAI7f?(jSkpk8l{|P>V2Pgpf{#0sY2cq0IT`yE)ccy0yO-&V&^3fZvOGuu<O+GZG8S+;;8X7}x{?WCojh~$6fu3!{F{SIEnJ}q|t9vFL!};i~<WE&KTSfFmV?vr5M^}-nh?X&#IWh;MYUY)95zDjrA-;hQc+c@AbwF6GF%N@K%@`0bw!L&F-t0IB?R(}Wu~0{a+MjZ_QMdG{3|m89QM9FRljy`8xdisnK9eW+gza6S6gpkrl7p<FHz4&n&IWfPcC6tH%BcjI7(yLz29iLo8t*U(j?A<@Dfr$!%kSEnDY+CH?JWaEfD*ejd4%+#aB29d58?Fl>Ifg>YE7cHEM%p^SJ*l!onTMzkwQdERup;}CN3smxw5yCfl3ZCL@=A-BTPQE=}7ZISy{ryrHqfV0Du<nnl_!GX*8+61}-y78+A`-XAt?b&NDWb?!Tb{=@xSzW|JN{&6L@b_ey@Nr0~eX+ly0MaDasNQj~<xqFCnRUlkts-Tgy!N07UJh%v5F%=~>UJ8#TYITQ>SB?{XOJLAI_+9j@5?(`RBq_W$h&DnCOr}npFbP8CF#q}EWA!Hp|6sfG8IFE~_Zd^_2$*|n#8M6f-)!Ziw&Xx^H`@8v6^F&6+2~uU0A-3m~II6)}V{Z51Q$4FYoYIuYf}9>g9M||xgr!qaX#;1cA`d&r@xo1JHl-==w&fXS2mH^ec%oBD2llKIr(8e65jRvyyX2`$>K<|jX3!>-au_xD1nQV6Z2sc%OL7KhgKBKLwP}ehzrG1Kxuo@NcXb-dk%EIHPtkD(yrSsHV_7iY<>t>ycL8lX1fjwBOH2?^|EYrwhwZAb)KfLT4OBz3Hn)m9SAtg)kFcFj!;DV`tP~+tW74mq#%r7UiZ3=MBt&JRQ^@3D)Sea#F`%pA4!MfTgnD{dz^gKOX;I4rhOA^GhMw~Tdw03K^yJ?sy(+{?F_aM}(OE>VrPsNLlA{jX!QV$GY!E!>60=-O(zXMoMkz&Bj6s{0brN~E$CNO+P&oj-UV847u#$6RW5ep+Hjf1;$@uH+3_An*(DSwgtU7A7_NAX6@<jOxalBIW7q;kP#p2b)V!MJrY`%JU>usk3L7;^T`Oj{k3t#XZ31Xg3a7yp--Vz3&UR9U%@dvFY+4m_?I9DnB30a6`x+%OiMOaF<O49!7*QU8SZIX>vJIJ$smb$#vKl7uqw(93CRp4Yqe6$TAe2;Nq-mPOjp&EatV&&>{mK8!fa(w-l9Yo@p{d8hE7yU2SBqDgMIGYZ|%qDgtez9#AS*6dGqlD<8%u@vhmde)w`@vMcf`AN7@Q_>rXRQ3({g8g<Vq!aox6q75(4{pN<^ILzPBy}qk_dFoY~)l_I3mN$5|;g`Z>s$9!eP0o(#1qhixl|!UkRimq$w|*Y4XycpNa8pPJ8+)m4g6KGjGf-l^C>=$?VS#$FVt2sAIH0j94Aqc76Two{m?V2bd2Hs2SlHE~GXEd7s!ePS{63c*X)ZSiLk?C8xA65Ve|kA%vvDFQl))H*p;=yMGHgZIfc+<QF$6e==@3p{~TU6;KSfk<RK->9*Cduhh@wJNeX^6RS+29V<ua>KX70B0^3=5{B8#+xQh=0z_^=3y47v81oF-@RLAX#|EdD9QJK0ycyA^_>u8W#GC~Dhyo*j)E4eW_Q+BtCtp;>dwr`e@Y&#k6lT8w@|8gjag#hd_DM$4QBvZbOm~s4m3mwSm+nAMSWE17EmuNcl(Ne&tMIkVz2_Z9kBK)K7Nev+fq7?<V0*YOs_ZuYAK}Y~3=ha8u<9580K2W{p{B$GryMvwVDz4F<DQ51p0DslGt>4PF)73%8a7tq(n`-i8?YDz88p#GZ;3tk$kVT7(z6cUbmD0%Q_N(?->KjxWAT?w<CLMXgRaj5$+%6fLk|?ubB_8txjUmkP35!3?DE5N1pX=~4gpb9Hpe+Tkv)H0FIiHi9G9dPA@G@MRACbgIunQhSB;puzn+w)fW-A$y&V=`vdiXcZ>s~u{%hwX6B+8dEfUtdfT5WH#YThQu!>?vx<D|_4~*NQq9xMxU3imf*oP#0g>j1w8uf8rE*O%WgCV#$)L5KPf&qF#&UK^&eYQG`v~ezBb%VbfIemA+7?KBXWnhHziR+QHBJDNh@Gee1i;(&@|5TJLn>OTt)>49juto?jVlb#x#SSyr`V#m1@DPYy8d-1RhmUIJopXNbpERTc{y~@#g49P~-*S%u&Szbv2%ES$iOCOJ-N^5+N@o1(a@`GmO!~;4_@aR4<c8$+=mGqi_mI-pO9>7b|HcL;Poz=fqSK{rHdnV1NR|b{=7kj6`+&1Z?-^*T@3Ad>(Z^h0@^=dPaVQp?LQsl5drubceN~M^zOBFzniYG)`z}goj>+L`LnoOO?i+qgb^V=hVY`-%%koa~0oW9Ia^{UXPiKYWy|C7ifRucbNkwudgvP;OM3G@?!jZtJmWs)Je&V?~#HA)=%u-wRApek9kmEKkqTb81bG$l$q`x!uXH;pIf<|rJvP>W=S&m{7AQ8s{sdkkf=Q~s4+lk0d+W<nx31Msd7+)C{ewN2ItPSwD1cja7=Y^CpT=M6A;35AYF@#3MMlyu_#0&VvWz;=>a*2!ep~Y1!Gajclq6nv8D*#~7ycPsb`X}UF9E<X}2r_k6(31;SPuG#TE6#!0x~9PIsl?BUkE?H|B6gBW<L}HbZwJL4t)|5~s3S_mo@q|3ej<k<(kqQdc#!+S2NIt|g~{RTD#^!HeV22~tUA!aprN^4ZFDQ*V;Q>v6-P`3GGefx>Y?QMb4H?YRxf4p^aVr=d4}>8fvE(N=SE8mL`&G0>=3c<0p1gB?@Z|wn-26`b*ij^GwIbN98M;#bB~Qi6d{V;3X<|Jx@`J;-tni?qhhC9Z`TP!uNX63f|R${%NS=0b^=h?eP~KGC1PE!d|$5)$L`w;F(vs_LHZmvampo-yJ({4LU2Qa-P$LFlOOFGcMacK#pN*V@UF)UWHxyN7Jyrhh{q>4DZTNOP}v`ic&}1p&w4pslf+M9ZNE35<@tWo#zw_qe2ia@Hw`pYji1y12fu<@3!e-Sa83b%Wey17W;6(Ju0n<{C*j}ipAoZr=b`RQHuEKygW<>>(v>3N(&Wb62-3@v;1a0l_X7JE$k2_vq2KZnkyfs_2zsT)Rt$JFEPypv%Wl1K<)x^2Bzj$rB#EfuO_HH($!Ubsd`e}Mu%4t7@@u}xOgPS#imx(DnO~ulT+&Y?WPQ)LjSh1u&%GYKxHvJLeSt@Fy%32BouwCks5E0S;OgmumFQ*?lyLjO7HT^<<FciHJ+`Gezby<`MH-e8p`h89JHa`W76?P%v~}-PZ)#3zFZAY6J*?MAIiLSNTY6{Z*|;>Nxhwu*$8xUt`b@-{uL{e-Fs1Iv>=-h85d-@hHwqK5^aU}1BDNFg!ZaU?12m7}^aB6&LeT=g&;?>J$R3@t%cWR4$71unjb5s>2rL-My7SOdGd!L>9qU;M)3mXRdWJ(R8~hrn{qotejyE}~v@n+$6cp{gnhDfr<Zf|-Jt8mbPCX&Dku`|<W~NB5(frKlC^uslkh`*tnPslqM{y-VXVjmmYoW;jP*X$Qq#mKI(t5l9wya5=C{zkQs)Q!s4BuRGo=tlG{!Az(p}|5#if>Dcn(s3N#Q$K?tNrJPf<aDiTX@xl#JWROvUr9F=oNW+FbG1OLS|&}?g&+vC{L)1BIizgEJpYOZIlJ!I7Y@*t|p-{gex-VOiMNqWH-CCFV&EXFlF}f7BL#2#<qY`GF!XmGEvKFqHO&fgJmAQ+m)YS5?E-(pJs!0I09u>LQB4&N#g*C@oUU|p1QD7Z~q01l;W)zOwYt9+i5PJ`q;sbFh87Vhh1>M&$UExAE+=PyIC;CnvyV&0ZTQ%UcaOu^PFXKqF%beT90j`mNvfRg@8pUToe3Om%30b0Lk3&R^6rF7OESBd8yJKJ)F;nb6{OE;1|+BbSb~VIZ~`eB%9v*g>-X6Ix7FaEVvi|cE-EvoPitzL>8SjN4}BFARGX}zbfAJn_5T_fPA*t#83B&>Qf~`h0xpQsx%!A)x&Jr;bU464kCOr+%m#7=mp~u@ypfRopU_@b|utG3xKlbPHT%h!%=!+c-V3u*k-D8joOay{`mA~wM7EYZlSS|y1TjKecOQsGdhfj%g6MAVtb_V4c1rp8o>&}qkOSp{*P5Jwuacj)ORHzwGzJhrvwS%K@JCmy$txvX>i!*#$G*26AAacj}Y*6c%yTkMlmi5c+WkvN!`?G9&mlM4cG=CP@KysbuQ?~npTx#3apZH?GRE>4aYE3OK42fn_3+gl8)S{Jc+~b=jKscpLYgY;~!2RU7kMH^bpz`cw<I{sNg#Jcq1OEb>fTy)=(SW;XEvkA7CVJq0X^65LM;Q`Rl=na*o=Tq|~X(OGZF95H-Rqp<=Vaa-X7P;~foJ&CbIycFAhnyfWE0Pr#+7cq3P|$04I>3YV&kz9iNFtAb?y$pK7xGz~<G?@2&BUg5m9EJ^n8g=y$(|1S*h@XjO|ZJ!VrvTqWmn}^OnL@^!`Bd*w{)NqGUYkl;>0h!33XGT{>ajDV?idz9z69!@BK3uWF;9Mx4eTn*p#yMs+a+A<ZDKJ;6t%IbKaZVQs_));fEl0FJ!Ea3{Qa0vGBsQhZUW6nuC+`K$6!%idlzuDa;^UZU@{y%2Kmzc4II?|#lB(-z1gEi+x&KY%aN~tvzfxs6Pl*00n?FgNHlxDPB(*P~;K-|ehKyYL8#Bii2e7Tx)aYrw5OGd0vwL0fN(jCft6TPC@;M})OgBuj_L$%_WNrMU?hS&8V0Zqd0T6cDje7#ZXm0y=Kx4Ka`|3SMyo5m@OiSmiFJ;42;TAS`D*&8+SrlTRSxZ6yM4^FZ<<BffG)JF`QjNTue{Ztw3SY6N<>@!|QqB-KR;zC!r6g<$xA*L$Q|wya;8AC8=__b{rskG_JuU)bJ72vpH)r&oFT3T0pJOM4{uUET;I#2>m_BGJ&j=I2x|mxz)f1n8a(o3c2guOXA;k3|#4kCS@D;MwrvdJH1`u6s51Y?U%B%%GQMs%)6Ge1zCK!P+6BP3}hpyi`V?vT@NZAlg&?Msm&Q3cdFy2IDU0N|NL&^<@H$+fj0bT3>7m~%G#B4tlM<0*|>k#SXOod%WSnw1LCqF}tuqa6l-%jHmd7GGOUdq6>7c{Es#+Uur@?ykrQ&_Mf1wf?#*o;qEzaO^Wl?NWTgX>a1{x9;xIYh&q&(r(sE<QVhi}+<~o?!N+J21(o?KasmY77cMa<rrPqVh^8B<KU}DDX84;E5$H_6y;c9YxbG6)|$=BAiK-50`0^v##%uYI$`W0I&fBJQ3<Q)*zV}*zJsk1$iZ&VMdI%rd|({6&EmZk%r0<{FUj@IDk8(fsthkc1h|`E?R^qix3r4mXNc=nv?m@M_I(^k8uPDByhbblS_lUVvankB6ANrmtZ3Xxs5nPpAS!b17tQDiN})n!o{BtOKiTh4$zY^L{8eBA>%Y$qhZH|J@i*AB_Le%Bl|$cEebUi4P>lvze^tv%0HhusoE$X!|U{O4rDf&>n5+x6={K}BX}~M=)wYZ&PUn2bSix&h)_V!_U{EJL|`BVX&FWcf7aB19GmZjNfj{XJN_9sDkoyKh_y`qR$NC>>MVLF@X#1w=S57jiZ5}izrD@g#V{)5*cJ!M#3wzKggJ(Wa>=5Dw}|&b-Z_r}aBp~qD9E?i02labN{bkcC5IqH=Mo(bv2p9dr+Ffom6(JwB2iNT`SyYa)~5r#lAo}&m)Eaf>^HN&5a}a-{GMRwxpe%#G$v>nd`IVTwvd5~YZ`9LeI;*_)wxtHjo|uR8b^GHHmRQ5aFW7mkjrWYy=WGVK@V{Lg5fA+L%F5w#PTNj341y@gdXIRpmYvC#Ab+B&FeO)x()>Bx{-)+L(?{YLa;Swq2R9RE9}VlSW=n{7BY`huAEJ<dq^gdaSoR1aE-xM@33j@V7Wd^wHU#4vMwIjD#P93nbD>|c}^o-Kl1JT(jc1svPCB-uSJa$W@JnZa__pxnH$G+U1i-GRJFgCkzP2Y4!iLTE2r=4W45t_2I4pbyz87u#=h@Exg-9lkAql^yv&z07vm%AiMGVHyczP(S_R}~nuK%cVvW6<=N1hnALqF&xERKdqX0UAf=Yo%@`E=5;9`k3zs!N}Mjt$-jEg;a>QqZs+boztP0y|y=;IL~c5`s|Ij^-YeBv$5OdOGdcm%?(`K$-mZG$a`JZ`ZsXtK6w%wLroQW$&|V1DN2i2k8MxKr+EXN(U_zZ#@|b`{A^W-p|Q!;D04=ABybRNcN7Tz$nU1^9<G`sGeppd&o_4I+Qp-Py|`KYsk^a?_N3Ml10M0Z`&YQ+F&BV?N(Xp|Ip2zg8{8?;dHNZdFROF6p5iVU~&eJ-Kp$6y8pV>hX}%<)i2Qf&y8KV;%B#$%z8HU?6e2K>L&)QNPk2;jGPTPqG^6w2X)tgVh^*u|fmns{u1Xl1)5=;`x%kzB`<Wx}lM<E&)(eb#Mnqihl+tJX0AyPo-h_A{PU19$lye(G{Wm9kTyb1cXA3Jz>~yP(Z#|EpNEK?wVax#>OLa9Hv?BFr`XzTgwoN{i-pxi~j;o7+dQ#nvxlB@UJoH(0vC3gstx{L@Zk9elSkb%+iA3@XBxSpY?L5&WZIvJXc>>lj)zmtRSW{GaZe#%>^?Un){Wy6VzI=($`Axs1!q41RB#br@XE3>V-QQ7+Q`|%prv@i%XKSOI-r}5G?dqa_IrK>d@Vd?A&^Y;i4iWsi~f7(7fz&r$K#&R+jZAhVXN2+)RgjAlpAzW?bZYR~s=<Y?VJ<{Fz87{AG|}hWNcYNdZw!-%4m)X((d2oT_bp-vO$zvxJ!%3p^e2Td)?87-A(DURYNTXjyM>d}+O2vF$Yp=jur2ElP&fx}V9n@75AchEb12!`lr{>uIN=82G4V^G-sdAuW*=7svf^#l&zIhQ18r&<5K@k2J|yFtpb4mn`}UZOw}S^M+O*QSS~;WRhsLmD||~TCrVIkQFuDW>7`)bfcEMuBu_kJ1sm;9t~2J6!WH<*NSW}#PxMjWaX%on(1c@w$3$K6TLx+7aF)kat9W4h#BAOXAbO8$AL$twZQK-a^{lkSdjIC-nj6ADmm2@!NgM_4W{ItUe?6JM}@r&f=BJ+%tsZjMSyZh?}H{55G;Ms)Su+QIPZpeGol@8%N;M^C#AO)8V4NKf+(MCG+quQiNJ|tkcPd6Rt8i?0M|m`3Ta%M@oL{*ccnQh$N)ImwQPx7OhdG`e+Q#WuTq)<^pUe@33Q&wHzf?=${S6&msA#wIT`fAHkz9;Y2FEKtXVdWP;~k^34+Ozq4Ed_foMU!?mVz;mAR-vfBG{)AN@nHgq?r4k*}Br6wgOy0ik1BMVN-S=iwJlFv<a%AkRPmDQfL`r|?aSEGp9e9JGsQ15YZz0?_EUGaaIsWu4c~Fw)crQ~O9zp&uTE0Mpi!l-il}fqBg|0{xCFQ?drg8rI(kNJWg}U_B#abHX*?-TbR}0<+D5a-*EVg1)ik6<{UFf<pBtk8{A_C8$@Lf`Z7{5=1uy2L>IFk(fq1>1Jwqe5iFScK7^;#8vO5w`yDat18BLI~55GRDj|;rv6XtWoK2agH$MQ;%7FXXtIJu05pFJRGNx#-<0mE*pmBxcLDVzR3i?91qs~&MEqVqN4wQ<kh#1KaU!+PAjkB2&w|csk7cNCI}?reeogeDf~z7N1k9``Q6Vo?)pAJ|&kJ)su*!aGBJYir>R3Dg%)%jptw`(K-hzBi#cvqLTeT6KJX?XiaV%7}D{ZSxfqtPGt!-jJo(=ZFi>?o^F(3_RAz|A<F4tfg&zP<b^50Wk6H;<MGi}>ij|dF;5u|5mZ`96ydBsnP{yDCoAH>LYNTLe&K_Ui1kP`gzps+J2=lc{?2)gz_UoVr2U4wPI1H*PH+dbJeF?AeR%0=D0%;=r=qxZ#=s8vgR)mzAXqNmnO@>EvdP%w3nSO4=Jzkp#G%L+kglfzD{8zmG9AVKKzyXm0s->%3K>o@(%<goLSF97=o9-Q1&!AjR|x)Si?rwB`050%$`|5nWeEGo!QuN{q4ih3?)Y*?Cue7>GrXtgrZt-yRbHTsI~j3iQT1~kChec#q~k8&XDeLJ-*DOarqD|-Omu^j<3H(~W%5Kbz56HGo%9?0}Aq}|T|i`^|%lN~$*t5n@eUVM~u<>980)*m9CzSrM!Cn*~}6#_?!8COUjvai(=MH=~5UaaVIG_BY^Slc2l1>iWMnwF!7$|Tk95!54J<puseWC}bGW9>A2)NnCBWH3~1Hd;syR5w!Fg3MoYDF;bWX#P5{3%U^rj=@JtX-^!;Ls{)!4Rvnn%s>1wCw2;C{6xv<I#q{l>kpMLRE6k>U-1wkPQAr^+LDXe5a6y8Q1@IA!;Om#FV1QdtpMktHqCG>B&Nyj0uq9+ZBw<3ZuLOxVZ|36wl_Z)qbxAAJW0(fkc`rP3mS|;tqpCBJtv4~-X5XUn&xK6DEa7N8+;vp{Yq=f-Ue5XynP!Wp{|1{qrMs?d=ji_Et7Nw$%3ZF1{3p_A)(A2st^p73S682H26Xq4X65y0GPkTa=HUhHT%uUUD<+IUU_9<I$~p-zFUv0>VZWWEZ|K&@*WsBQSe?1HWloLc#r~Vd7;(XZJ`%Ayz1s39EWugll?Jwc7-Rhbw4ji7~1c6o*#YYX6r1NjRgR7kt)z4r|JTvxpntmSQB3k&&Lp+=ljuhi3(${rEIE6R7p7nlGngHzg}MAD&6b>vM&`jw`<l|KoOQ%c-p98p8$VnYT@c@-^#k*j@$`n?@bZ}+vwXgB)%?SrpytP)<W*ZtQur~Oq14kkNa6c0CI9kT`wCg@haU<=FHS_Ft$@yOlfRraY*wOkjy_*R)PIO(PLh6aCg(S#&>}2XD2c4P~oueIYt{HVxFryRdSV_o<K4&7My6uT=$}32Vl+!(F7CU^RU2ksd{9vouWP6@FvKJo8Gxe2P1hIG4=nzEf)HisGWxFM{(P$tyas6XM0-dx=7knH>0;pvvRP{VVx1$lrf(mJFM0rb9pLJHoKcWEE~Y3u;GX)1<KEGbiT>_X;R65Bqq&*-EgFSyD$H2D34%E>q^8mqtsd0OmNZ>`HAI6@<;(~*@8quKtSHuN`^M7v^nX{DjQEZ#d$4>GIDGM^IZN^Q3}?Tj17Q$cWqnkx$h{jC-NUB$idfDD(XlS=?DacPa*xFVK-1tNtZxtfSsx5=k~abCB{a5SV;}HT?+(opE}54={PjU3F}fl^=-iT6_tx^>kh}WU4-3OtA7miiEO<_s5o@&SH&V&MR!7kc>HYT1U-^XN)!hVDIOXqjw87)8wf6HKxkWN1C=O%;$<LG^*A^3*}Tcc$@TC{boYg8(?;d#C&GmD7`v-g$6B6kvX>@Dy?MeB4Z*@a>6=>8{bQK@`-{L|M_)4k&88({qDvo^TpwG!YIc6?o7{Q>BLLf>P)f>GoL7-$69`I3jvG8IZ+>1%c1k!?yE^R1xZw9cKCmVJq2ct(=g^xNqX&Iw>{q<DmJ$)PurI3CAf(q&NNSu~PSKH^<WOs-`<|acolStdN$b~Lg_)8gZRi4~wEa)S>kr&V5I#Sqmvc2PMSi&+D&9^FF1lUlEX7D@c^<u~2n-^aW)MTWnU>1h2?b6-)`uWPNYYF+17m|9@SuC)Hvj~pZ42>T38yB3{TJWn6z;(cH#Y@@E*w*-b)3Fa_7F@1tq;*>kXeX%AaM%pzody7mnX)FjzL-~Xz;3J(M?3v@(n$Whjec(L8yC=dz@DvWf=L7YPz8V$VgSi5><r3WR?5#W3k<<N8BQ7uEWKI3w86v%}loHt=AjslPumK_)MYEgxZ*k>3=6*kw_*GV5Goe6`Ii3ND1$P7okWsV?w)LL;lmT8}LvuO%%+{tjqyl&jCR*D6xSlLB_hL#g!X~piq*CWB~zb8u}pI+(wa+z3@y}As)OH^3G#LY)e`Lx3=*68M^k>B?73DNaZ!7*t$D_4KAV)>y&jWNSfsYe;%Ng;h6!)97y3Kusv3i9`3ckFsANh(2?*~lpZovI?da#FA`Or{QQviCdE*X<2xS0b)Gt(2m)Eyr66>L9072#kdM&7C)+0<I7ojx_gQ9yLbotzB2gu2OZZOV4(%+%nxUG0$?eZPTJ43D0SR+$p6is)DODqA<XJ0+E>WE}1qB3k1O?MJ!r##C5d)%9zd~;NVI0rP=nv+2M#$}!BL=ZH>O=P<u?Uv2c|yCbdZrJmxk7#?q0Hs+?Bf4@PaG)iDihg2Cc^-B;%d<7+o>Hr^TSsaE2!L;p(C<8kEnB)m=>1LQl(L!Z%9c9oHoaCAK2wsp#$T?*1al#T&SN!gE{a`fm&H=+53h-92bjhpR}}v0&#cjl3E42L0p@KwS>VhK!~>e{G&bpE&W=^8z+(i*P?CeaNI@D+{r<LZ)h7*yva6K&W>R31anP9Sppd4bd7oOi3&*Y;QYif%Sy`}OsyPVVmVT#fl6W{uv&vvqTVkLj$B;C(G?vBE`o>}DhQBrj5}md7}*-sLd>cb9QlF*&Wzbr=q+O?L<^leZEz^emp8IF3F{YU4iC{mh}+JdD(4xG%|2)H3Si%4n@DPs6X8sC6xTz2gtvZot2t&ww{{>}p&4saoCCH75fQGz$fyZrpZu!s9V=@UG$i>^q^MdvRoe><#p*9BmV_YANEtzFB2B@;6FI%$&Kd?fjobTdZ=Pqbc%R?4iuchb@FI4^<Dwk@KZL+UdCN8jy5g!Z@FfWjgE<2lc89~%<V)qE5-kRDB`P<7rZWWBn<=aMUId5#`@G3xEtUf=3x%63BC-0zwBN4#U-c&4aaN4Qd;T-j$#RI*9|1wRIsx{GoXIxtn%dX?qGA>0T!$urS-=U<U}8EN>_0&udno$4i(u1Kfi}!KgfJ=QsGu4kUT3qz-+#BGQ2t|89Rj*n5W1HtD$q=4%i?1!)|+vO1#b<iKw1H$;ADcI0jtPM1^i+QAWKk!f7<yq4pSmI=p8~>01UMDS_*X!EvP;?z$=q9&zeo-juhA}kitjdnvYPJM(`oa<!$70_IEZGXNc?T4+&D6`a!Q@kTy6IU#<PteR6B2h>|;!nX=r`Oi^ME&&MaBH3aXi715*3;Q8MBHa%=DU}g&aH&-cU+%IpkX?!1gQ^Rc!)-HuPJah;g4>c@YG<(cn1-!jUUe1cAgnL2rLj)OgP&LL6NILyoC_A-5+=!7cyV2fjzwMTgN@g7f`c1)-i}sqaUCqm3Uw%n<x|yxkVh>J|sx;o9<fG|}d9O;N9fNXMxQp6c!GZuZ1g^hQt#0&#OKG4vSDFD%fP=b3xJpP#Lpw4_-ca8{g>5QhX211S(41BL50hwtX_;kP--!9;Cs-sOiqx;q`uDYiLvrrnX)JrJ2+}pD{@r>Bi_PrgOsoO^%T4yEm~3`W1rv|2xk-0D7CP+DvYE1pue}$VbjbUC4Pe>l=;%&{*loUb)(a3lM_T<k;UqRY8@G4y)WKRRW>LWTbfB|6gBixR=KXb<hHtcL!htW=2O`YBiJul8q}q6&CO7Yn3<Ptkn&$74YVh8=FtPXn2c({Ce!n0A5FwC3!XkbT5B-VtB-qWCm_VC>GunA_algY*CEp2(s6>T~$M=bH`LCf8I$TKRZ!KdCOHtLc)Yxsv1dl^bivac*1{XpLY830q4;g;!PnJPOI3A~FJO+U{r(w0>(Uktaw?1m}=P?Ys1=8Ya0up|{viI4nUf$(3tsf62o5y)4?VV?9DPYfl>R4I^8xFzqo5u#1cr7O|6`2On>7kGo2m3L%+<X$-M)||dCKGc#)qZm3WGm0_ZNydlOdr=04L|TE676eL*q^HzW-G?5Aq)eRYA3x?i5*i4mI-}(s~uB<s#)$b8g^h)*fol|8`Gg2(3W5ipMaKbk(EFGia5;^*c#;A`Kdr|xl^EMa*bAxsc@@!G6eVDLe8>b!1=d0@Mf$+YpxDi?nqiknoip&h6=VCO1@^UWVRhvh1Of@X_>4OQr6*Bq2vKv#A$hB3p>B1@7LPtm~Kbhwld<+WT@qM0<0&YIb90!Nl=5@6{k+lq@u)QU{HPLp0ZI7uuqV+U_^x4Rj`Y=^Ij5k;Uo@2y@BC}<2VcBCk#=>5urG;jDf8KB(mTfs@-AT!+szazo9`>QSIh#NMjXj7czU1e90Qk%uH8Mh{Qpui(q^xkoJJ(1>1qn&Kg}?gF1U}PuzuONs`QJte=I0zWgHpHJ`fp^%hLSwaO#s8$i~Tv0YGxi}aMR7_dCy<7j3<h1+7XV-(CAbuR^q(;%JS3r=HqE0MZr_1~NTfz*-#sPqFUJIl)_rE?Ma%oO8!agHwjngNec-7>9q=}M%=z~zF>>g8an&O?E>hr6Z1iof;t`9bsVHegB>seHfBggHn%Qe^h?w$(}GCfOs{^I%iK?6uQvQ%dFyD0`}^O!Z2@it`i<XuKgy3UT&)Lzno!j4aA#*Dxk;2MLXwGw)hF7v!DU^gT*Y7{<`an79G=Rzg@n*)if)g=AJ|0R;}?S6Sr+$wqepyiDl>8=8pVzML!%1|i$Yh3ejSIXMazu{eWqpkyqwj@%eZVoJke2RqDSJ_TQqG*pb{qVlV5HlO?owg{HBxk%06Cmo_)xxZx&@JLreU%YrpF))6h>b{jk1OQxd5#wV&B<^kcWElaxQyC+BjPR9t)=djL=qfmw3tS$gZ`|y3JWqXG>HZ!huyhN?#V;!~&BX6-*XME)6BZv&r9Q|2BYDAgf|r&X0hGV$=s~5Pj!vZm{gRToqM3P>oG%_78o9^Uzp{M=JTSJ|;o2h9_gFISv?7Bvhm$HsA%=@$IrZVUNIK1*a(1)L8Nd7+bQmI(#|EU(eLoT(lZS)lhyS?`Q&$IxX!ur<#^=mp`eyf^*Jild4n$C@6);T5EF%4+Qr|`#-d99pjChT~il>gLVHJ)X+eua(4<iWY!4$`wn({OuNGsQJeXU6hwD=Q}B1GV_R2f71zTAT<f#gzMAv1O9KwS_^4@ZSZZC6`3i+D1rnMG%7RtW_Ig*Z0LB0nXj3d@nT3A|SzSFWC*rrnre!%f{V8F>#W#RG1*6?7pL!31uT0#Mr-qwF2R_wpZV9@|lsk<6Jh+{JXD13iyVEZziY!wtfQ4hiO1wDuCw#FuCc*U(c+M0H2tFT$YgK{d}7lV<347C05e!@D@xJRa;sIvfj&Pg*x`BjzdH=rD&h+Bq6(>q{Xr_8?hXHo@K^o6E1gqT|cJ^jq8wdY~eNa8pcXjY?>=X2=AljglgruM&X+pxRb=y06$n?6b?Mg3B9vn&9-GCdmi4H&`EPMm;l)vGwt1R6xUzCn-gE$?J=x9h}B@Y3Kz~c8bibsaQ<SM`1XD_@+E{Z%0qW|H}-)J##1?nQ<$Gv9Cl1@dkE+CwpNLqV|QYoXU)-5Nd;t<(5KnI|PlsJ!qyx+?DnP%}h!9ca%K2$`&Ibg=2=vv2PynZDPY>hU%uo088aA1m>(ns`2^k)sc9<e1BJ#^aUOY$9J8%YY;Ga!#Lc8U`sf)_nt9Zr6Ql$`3Dg6LG*!0WzywV<bUWvSQAk+Iy^QGq2_D99yy-qBv}}SNX}E3fyl_`!no#~a{y)~r}lY#5?RI;6;2-#j@F4QPTQ(Q9`E-#2I*q{hM{*8*thS=y$~F#SSJGp)g1M5d$lm^LWW?(XP18TjXrU%?!-qdDMl4T>JV0SkDK-qL0##+vp}k-;{1dm{^Xy%NO<0_&%vIFW6O=wDK?YnVnyWK@7WtL@FP^{!_Q2021Sc}5=qV1a>;iF+TPyl-bUIoomzz0tBmLinTsVgxKzNToZ3Mo_{T!63uK*4wE7;FL?uNoA{@KF=OgoglCc;WCmy@fEFt;iiao#p1uwWWXE6D`rAU^b`zok(7xSg&B>Y~{Voz?L!=gg1_oKIxiQ{J<(NFZc8h3@=HQ4Q@mkZK0?r6;*NS^|otBgEaDOMdOh3TCdg64z3NF4k>mK*H~ryONGpyRLFgfXQR0Oa=0ye+$*nltJeua5xi(NZlpphFy<o}t_@&bu^zWnyu`8iuR2<NKypc5;!9tKnFEILtb|fg;_Y`k-!G%cT~uzsr7yqh{%dsiMq_3TQdqeC7lUt8ygL9Ta#td0!!Re5TYp6dHoy&_LQ7)<cGSD-=ouXzi+TbG|k29E<k|MC==|vc>2{IvwJZxSErXirSmGxsg*ljf-b%B88BV2~59uJI|mjMb0Rpm(WsY**B8d!rZQhN$V?qSWI|^U}{byR=drSb-+ulz+y)`cnO9w&<mxvOvH472+@{<b{SL|B?Q-WlKk<zIHL}u)e!u=Mgq+;_fP&bgHBCcE~~}KeV7g{b=GsXvZYpjqSdHn0mzl(s)6?|N6prK!TE)aCFdzE#TipYGOgDP{qrZk_!NWeq`T>7OIlMfnap_!U%C?`87ZDa0Ex#OJoq&lDePp%X$$y-zzE0v-MHHf>4UKq_25O3O;x0(*gBfFVlkgAQ9_MKZS4;;A0;-*2MzHh+Tg;NWH0F)$Ev2>;7%>*#tU)>2+gP0PU{Kpf@WlC>h&i%PJ!~!IAZiw)o-`6JM{ce=ZqgPa>~`i`%GKO_B;=sKYwC>;$+zAj!Kp>>3Ig3J?y=?7guLttf*P#{B3yp?k-^3K}Pk3OepZIC0Yq{7@_d2bW{NqV<KEc9+VC=?-}W8drSp+?>NKpY*-_Gn|s3zK_~gd0Ad+<Ej`H4%2a(OXnhpJqEKzx@%NvXg(<*!g;^`OTn`HD8i|y3`Wbo&mMnq&G`8f_uD#fVdBc(|{2p9!Vf+9`jP})qcO3NN&v?T+uk~8x1}!fyXx^O{Z1b{h%XW+8B*;3KY%GB9ix=d*1bh6a-RUF=$M`D6){`LDRMF<n)>_Wi_C^T+isqtDrkfvA&Wqwv-_-C!Rgl~!dE#x9XHU6{v1*Re0Qwl`p?9Kqa~Wt@2|aG}O;SxuOc-w)Ip5ei<QIw;s*h7fU?~^Ff&C|j#tl#{^}HzW7MJ#2xvis1$t-Y*NGu|F)jOtjX3DnHkZF{fZg|v1Iu#qvfEg)G!A5gK`OPneKA-UkQ?5|2$q)wdQ#g>UFW$sv5G@AuZl#TO=@xKl4foe4^2Zf6U*Lq+fG%tb2Nx+~(B>L8<?2^YLHCc+dfoCk#s8&Ry~xxFG`_@o1y75E7s0!Z@LcX?1X@{B=3qJjU`PX!^|g8@ye)4la^dcYX2(D{d*i5$NmGoWvm?{sGXn80MQtC81zN3EC;jM5Vt+=j#E2P<abCdx0>n9EC>H*SaO^@VrRt_H&zbF~?}6c33+amXAQ);DuAFmQKNkmZ0(t=W5;5Yek4;2o<cV$+<p1BkiC9!9V9X)PaaPnMmOxvOeGa!3+LtpEbyglp7W|mnv2EWOPDAzmE;L~NnS1kbpZ~+`5UPl=6j|KMdtl04l+3#5SJV_}7lzcNKR6x?r!aDKU`@$RW;%f9dBKtWj2=|r9F2ZU(v-_QF3S0&SCjGqV<utL4h_r&l1{#ZqdK3vFs4@%29@gaiH8i*oCpa?@vuVmfJdgj64m<3sOt;Q;KHgpQ}GhvT_nTUc}^a84tajNEV4c*8br>Q+Op`4EkP)iUZY#pu3wrL&=VF3It-Pjxfh<O&Nz}@cyskf2M<L(Is1cXKDTUnh8}-xI}{U0scM^^F~`mYX7%y@W-&ycc_z?cCVn}_(6*0A4tID->DDgJBFL#A{ME{iFS6YGpzzIh`VAO24*(q4#l|qhr<y<R50_7krSts31E9c;bTNZXfsJ#9yYXGC)&bSEft);_c0DA37cmTB47>pb(h-9sphxZ%B3W*ijkCqg)80|jXv$(5O63`nA2u4vgs+1t^p}fZ1eMr5UqC5`7dOn6O^=5nN)CY%khqk$_At<TH6H#snhj3x=B0a94tyBc#A5_z-9+X;K=l`o<Cy{T45&C4>qJR1+Eyomit4CGXwE28bv2@nmMZe2HHSfSWdU?*5z7cwxZGDErjXP@tH^QO#T=izNToU(@KqdvSob4az5_p~fLBf3N>_SOXPa549PwM&#3fTNhZdYAJ{w1@rXoB$QR#Vdl68x<%LD>UImGYut$9-O6JrwlHi%lGw}Qcx&byacmMd<I4VYg{x(LYvnPlP!Uc~a_n{xS|f5TiKTZ!p#Ho6V2A2@xN2L_C4|7SdzqqefJitTAI8v|J(CK0ttZD|#34PiSJT4AM=1|L`u(Fdqq3_9U9`cX8+Hnh<+C~{2%E74{gxNFHM;hz2x0(!4#0*U1w$ftY}bqWt`2U<Ox?4J{&DFo3{py$whCNFpiv7vBLUUGk<=Y{z~xW-df$G(LUJ~a+5kB69-y8oiflIZzr0K*TMFX410^)vP#<X~n*s=sT{jAYr?6__43Hycwon?-vuoO}A};2%o%hcYRD6)YkLamf!4RXidq<8SGsXPDSihE`0>7^8-6nIR)3vE$J4U?lsU0*Vk6IZ4Y;wm{f;kJT$6+tkcbH>JXk(g$!`ipEJN|K1!fCfTF{=+uss8i{Yd)`d8LdSMDeD~KSz6S#MASN&LO-C2d}Tzx-4?TrqLr}CHh8Q=y-`l^ftEx}><)YdA?U4VSrx?_=4|00mAL>^ia`vUZ#qQI4ngj}kE-`#qhXTgUzE4S3&2ouLile&Slp5J&Z-Ga&hnU&(>(BM!fq0t{!5geA{pBrFQ|6G34X&E(Q#<1#9s(yL1*Zc9zlr}ULh0P7m8=-DOVqGE~vj%_iEA`IqOGTNizkD!^y>YwvUW-G})4X@bS5B1>gHY($p4m6R+a<LM5Yr2EfFNpVp|p{52WoSm`yz6vI8pA<HuMPKwPz2C-PJNbInAxRlp#zyN`+SEaY9-F3lLb9<Rd+@LxYGH;jeLu%}d)kmPC5G1Q4;D4<j0VUEu953rW@B$BS${kZ_u5+9r||Fk(aO2J5*p-u3C?5USV4<(uf+F~x{bxU`%SUQA2c%sX{GRYWI5Rsj;-IkuyE!*k>rE@_ew?rtt@&->ANsSZo~Otw-a&smsfEwB}!!eooPxDg9!s315u)--^@A+!9Uh6McaoNzpj!SI?ZENm0&VZCqWTo1&pt{Y%*BaH{ustTNK>}@uEIv0B*`H1@QJe_P#d7;M3?YK&m(@|qc=2|-iFDngrBW)hvM`1gGpc|v4!b;UWH_3Tr=1r$q`!=KV_$7Jgc-Mj9rQ$P5kABX(kz#1k#<JgEPa?zkP7@WKprvLDx*;Q@>_AyMsj2cpX8ZJHL8dKB=ivfZa8TPbcDnjH2j}N!$Cf)V7#gKj1w2*01)E6Jxx?jsbQZR{YW)OqSYn*M0-E%eVqP^Req6*qx;Ae7hAEO_nNbXDe~PG-`@;kjmP%*ZC6H`n`fPpL4b9mfO!5BV&OlNmPC1RjM<(S=?8O#o2g0G&Y!=<>C4Y+M4szYtQ5$tsWp43}mR9r>)%fc_;3;DPr1;Lqz*@m&tv+F}9cIy>Z!pPl;RpXq4v_z^qZTrGaUvb|QYOM8`2Y?TZN+)`)s3Nq!`kU=CU8J!<*ZuWGE;Lv&L<nfou$ii>->oKQyr`Q3qb@^2zI)|S!+X5A*f`L7A)Jmkc!G2y;nRud2HEe9t#Rrbz}@}a8FAeVXxMZ<es4;&~0to)I$YAjI%&I_q({(ZKuQdZ+W!Y)S1FWFJ3k1bcD+uCL4PqZ~mb-WxN>ywiOh!m4*|;7ot_ftQVF>(NPw@#178W+Rp<Mt4JsGwsUas_8&f5(pB$0A-hzTHGJHa{n(#N%s}h-nNR@1e*4Rb;4}XKlji*|(5nL`4vV<QcuQ?XQJL7Rb+6bilj)X2VZfLp_Gy(+Y<zHlE~r7(1n!wzQ8y}u`sIO~4KdXU)=^+R%h%b6unnMuXBgY}D(ZRYjU&za90NH2M|Ew4IKyPR?K&1bn#N-WzJQdhdPROBAfdQ>c6IIe;v6PzBgpD5!waIN32o3Ap(S`gGjQg^1x9&(=}38Uv-A!OO<M@X`;q7O>N~qI$09)m=XMYfA?!mtHT_>j>9Ru(X3!t1L2j^`b8ch0qrX?uY>?}djX?+}DR~P?T?44Ill3rceagtU_(|9wmxU5M<1XQS^|_uqt=GK!oyI12<9;p!ri|8e+~IYyNy74h^uUDRO~H~&SVO~gn57U&4y!`iNiIE-bbJgA>Ukq0y<KlTe%~f?5#vOr9HCiqX{wjU2HH2{y+Vn$$Z0E|$l+8BdYAh`$H#aVhPTTM2uQifh<uO>Ac}(Y`wsmoyl+IFtpE_WiplPyJw&RP%#6%}JC`YY7~U{s&GM-zvep&}+y|vHHY>nfJT>kAq*{=oWf$P@RtG6*SYsg$LZ4({PDLz>WkUo)MP4qP7}1R+1c}0-1;ZskuNMP{;>NgjVBfpzlwz7QM4}4d^4S_x1C8|R5M{-TkXUG(VtIc~A$j<n0X@BW_1BuVBs`2-m<}(y3P|CE(ilZ6Y9^SyQ9G4Rp~meWbX;}~;y7q<hkc)Wv7J|tq&${_sq9Zgb;R4M0U?+wBnhmBM84J)eU32bnIn`y$K68@>+uKx+5srDzK)fNXZ*%&qs=|vKWMSk-Aq7?_JK{{H7beFpdhq<7N$h9-ZEYX0+rx2bM2b_@9lf-`3vGKTo_rg>Rtjf=#_Gvfb%<B1H%Na2HqK=cof#@4l%D@>oTjT^T2W>$Eu;7($pY|JzG*E7$6Ayctm2&!s`;lllL3SXcOU7s0ZBW08T7kQhJpLoz8_lfqq<9=;%|Y%VOb5MMp1MhS5Xn3)MM%i{<)QiM*Q`gd$w}W<~Zvu9fp2)QN(#eI9u<6*XuEJm!V+F6!VG0#9SB<)}Js(Y!_z3tK)2R%N5p?tB86WwrSqKu5Bd{KFpTC&|6{#8%d7v@`tiGwH>T-WqS%OBWuLtNs-k*#w&$hRZ|-MOzao8gJoVDEY$!CE+dsV>Y9f0M}WBzYV=;-^b#Vb|*=i7E#0jaYBzgo#5Zo&TIH#4^4P%=u~^FN3H<dRCI4{+S9i-Ym*{a<`|yUgTe3;egM#Wq$Q=`*&Ya;C#eG#E~`#TOJib#^^8YuBcS#{{GuBEwK7QVG5a$eN&f{x%ZCOcc)^zJs7;xKOd6h6{7PP#ZZLsf=PPaE6Xw`(<$SMa-a(J^oW1GbHCLAxW?^pxN!M!%@%c=x8Sy3W@~coq{13Q_y(U<<6C45TFZUKXc6s)v+jNdeKb@eAdh2dG6+1#aXQlN(RZd38DghJcTHy?Y_jLM_YwS}<dga^?)tXxp@bEOcxn^!|j|pw{acoCeH6^Oj3-cG(E_`=c)<A7`+|q;d@yZRlQsP5CQ2Rtum?{Bxx%4j4HLMthd;FEJ)lGT<C#sdf*f^1HH0V7f%pQbC_ze?(b7KNI6%+S0KZ|+FP>(0I=FBWZsib}m)f6g#Pf3nN^?>haQ`$<HVNNx8Gs{OTRI6<@nf#H#N`xN-z)A{31RTvWTP=fr`rQ!~ogbcXY=Zj~o>iucE{;>3Czb}dh}awE+nYBY$2>g-GtT)t4AxBsQw<t}+x@vvbL~xh;vV*_z+>BCfis{*vi2dM5EMQ|h=B!ilIp2nld~gzlmN5d!^6^^dCE9u7Nyl<^bn|~TY|P{V-S3xqGGU#TOnovP?nMEZMI!!GAyRTipso{9jUOc%@izI`b=x1f1=(toW#pLOQV+aa))pDZQDAJ>QW^FYu5mH@M01wJ#o@d82>MvrVYst=F1;P1YOOQR}=fxg+bVGVjW^s%y?lSD_?Z{x*}Q#)mjMkV$qyR>a;l`Gla0~L2gP44s)ref0nx}_-2Pr7077BzfsUuVtgTmr}`o6C-yZk`SPEVd}+VV2wuYHvM%V$b(886VF=i>J5AW@gL|r=V;9WH*FFD29kTon4xI)^Oc1r5ziW_iO(hNTIpX;6xvgnl_+|1P{>~gu*MG&{b8O|z<1hdd6I0|4JY=k-Zaq)Dh{8O(A8Az<A=m=;KUR4r-lJ~&nn_NZ%RCfz0Nqk+^D^_uWx-_<YVmjO*8?Qas*p+&rATp>2Z@=lo&|=^;ONk;B-wrjVsT{y`D^%5qz#|u&;oggu{Vw^L2&F2yXL*kEt>JmOz`)<8`Ni{p;?zGQdej>QG%ty=gfKy?d5{d%N*JDyz&yyznTm_ePJ%Hi$<FVSS()tgMPB4M^B;v*m^(wUI@3%c=Y{uF9y;SYWJ|h@^=d1=37@%yvkWd|2JkHkkrLqf$oKnKg*x0*tDz+>97=%{r5%-o>Gs;{AqC__}Q}T*cEV(1~May<ra}r@17g=FqH{2(>tvdW0BB)u@pvZDfwSoP{)^0a*sQM94M+#CGpV%%nvp!Ycwd%c-O6DE3ucc{mzILo%4`ZorU$qf#rzyN2BQ)w>Y9DF+}rb$p9>9v<}lz<)aYq&b0Ke>vi<k7%}+rV3UB10k$Af6Zc9XQ27^HS2ol15bE4G*@3uAi~r~+U<lkt`=2xzOK&h}$CrD-*~Jh5<MXy9_@V_Dd{oqR^O<FN1OO7}0&Lp(DFM5DW&TujrqHyYH_X256xk=GLVz#$wiOi#50wVH9()`)V2I`U9%IQ#k098cT^fiZ&xI&W#(p<~+fedNUfk_kW*TC-Vl*y01DmC2eDoERv+{ao>ewn65yyoYOkg46gd5t&Fiw{VrmBA!4^ab4<%l6SN7c152*wBGnPb1LM4^wiyi|DL`mut3b<T)D1uT<7+1^1yA3_Obk*^of^SqC6bn2b?kRuAG(P?#^ktso-;9Fp_kL1LjN1Z61-VV|{rW%6hqc2})M&RDb%Cp~heCSBEc!@|Z^ymssYe1Y{X`o-!&<Zn!;m?xz0B|{jSoV)KxMUZVFfD$G4jT_e1Y4F1)uZsDfv>PsPdS{c{8&#kB?Cl^#jJP2P3#PRros&iaU;J#oz>pe>Cj@H985UoJC-M!n-&bZHpGWf(KChu+RXw<WdgR2nF}kafkw@_WJKTdfL55@=S?;Ba7dR_By|pzlSR@+Hw@q%=0F6|fz|44l$^vCE+nW`qt@qO6je`BnuMgB0pWD&7Pi3e1{ZUNk#2g1(ft_kjE$Rp5ZvC~F?TOH>{nRZf)+c29I1)6fBhn0+yDq8Vb%{wJ7Cyq2v=;Md}R2rc`DP4NpPqzE%Fw(i<~Zs471>?r`$%}Gu#m=z7l8jSaQlmjGnH{q(w>)I{>%0xkhf-v;X(YC>`Tr-=^X<2;lmJFp>rCo;gL~v6lCj#2oOcz-sw?UO>~C5~Sh=Nf_0yT!*9IchHJ$zM>5z{Eg3%LIeD5UB2#IW2S-ZUT=0b&z#t&CiX=MFR1X(dIr}ZFsqAm36!%tUD@2e4VJyV!^35;%mw$SO^WYc^V}-AJQxB_Xp-9?HA=QgALi5Mg%z$5h*%fn!E8Rk48tDrN;=`mb-naVs1?R?N<jCquxHXlpFMedfIPvNjY*F}gpoPZW;10Bf^w;a_g{domdGTzXLGj|-3P9EI&=`QH*S{SAe3#WOjBb+R0Y7|+v!CBvu(+ghUSDj@tER}O85Q4pBPK^4cBjFs*K?5$@@nBe9hyI{LSb?$X&ZW#DBw7wKjO9;7ELm`_xz){Vh1hy`a{JTn>|IxT2C3nxC@@j64K(4{f#9@QY%Vgu2yIAuSbm)lbGsgxgs>?7>Y8s9@z_&HX59pBI|-HI66+bgpX5MHHLms$bH8{xpq?*984V3AX;2IaqUi>77OLL2?~nz$sXhj)Dp!)Z&@Jpn(ycY<Ln3eCjmuP*UQjRpN-wvG^c$RgSy<4{^qBX(H+7_$Cge1yB@Tv9)LPQU}}Pgn@uR%~b_!d7<t0)skXU@ugvY#uf>m>aFk>pv8!C53usD%u1c|Ed?a`mBI_pHu{mJvr|u`NrU?WSlCYSS>yi&FXY3R${43)W8yN&k;E7(L`KcD3(HZh1mt|ML&6bIG&nzLB6JuVhQ@N^!?e-+@kp@-wa8f=Tb6RcZN&_S2P&he;E-N8>`O!cTIy4o^)0bB6%QozYkKi*ey?`cXewJSG;mpz@=1_?m5Tlmo?21hL=c~CC;{-OFNadolbyWuK!sz!bD@CwO4YMyXZbE)UHlN6oQO<*^4FmNCay-}t|q@~XrsYa1p{GO7w(tR<vNZACkz)NgO9V>?|u$_A5V33lGnbqE<=wA3c0r>A~iu63g&a<DS3dAIuI&JCUteXGgq|Xvmj^(!H@G-r|;xSvH@9BA=Z5Nx7$1l3&1;iV0deF{^|2z`j@^=>9{X%gNeSnLaM5mAbz%B5vpORkd|Nr1UiX-_HF0NGUvS}&2Yg7II0HIzXghCLM1Li`mOl2k=^I@`Z@El8SC=v7Nwn1;@TKGWo)c>U(+M>y5u^=XSD_q@@|S=zrU#Pz;W@YmP6;lCgmt##VOoQ`tfQkC=A7aqmy6v1s-l;SZ#--Hw92qfUIes`)pn^bz2L^<+XSMf+U?NY>sQJC~(>afRkZ}q6kJsEC@;1U|q}=e9b1*c?&aVqTnfqp_lP7eA$knyZ=VdfmBpNrO1$Re+>E*&0&+O;E<=oB%{D;jhsaG)_X^SC>IpOHkAc50qhi9K>&`{%I8|%&;6u`NR-BcDU3rrDBvO=PM<fjhO6t8O^9US1Z(I6YX_!`=*;<q(8LFJlDA#^moH2w#q!s6{3&x={`H`^aW#>xt+CDZRQ&@2IZBd0O@pZRK3v$_t7+THB}x-235z^(8bN>z>C|W25^9^5Q_TTfMO^ajm)AcDv_m9Q(kH*@puIX4l5JC=E)qzH{H*Nr8W56WEpia#;hL<Z7aB~Y=urA~!=~(Zb`mGLZgz@2c_gzFNT>%B7<`Wx73p|{{j3s-;-eG)eE*3RiBbEfH%D7+-%8x!q>JZGY6dB7K->-b_^;>~GRkRrRe%zi&NJ9eoiz}`YPK~K7<bM-b7QXOOy%*W9`k|n*2#Tu=m+q@{igy57D9X0Hf6P-_%s|#gQf^Ex*v;f?)C$~nHT@`k>*J?kn-*XEoZLw14KBiVdbv>8{htNR&yqbSPmv%w`bcezS5v<3+d}@2?f7FErbTlgwhZZ_;!Y@<ka|L%SDTW5)PxlmHipR_XC*~O@r$G0KGu7K@l(914<V<0AK_BgT6tn?izZS6(=UAPbIzohz<Xhq!OWHdzjRPHN297QxDzp7B^_<y^E~K;9itf2x#|n3DGDYKYVOlI22JqW_@CPk^0XyCAR(YGsF{Xm6}H6*-d*aX~eTD1J>i<)=SM`0E=U4y!58kr`syEVA9T-z>9-^0}eJ?Evc}`F@-h5ziA1o<~$y9jb5cKD+0t@1Zr3PJ3l~2;<N$7u*27J>)0V3!=5MfAFb#K{WsVj;#<<Q>+2Z`Pvv387&0B=4d(<Yi|p>+nbKR*rh+OxGK_J69JK?F1I+_hIt{BvKg?Wo99ytCv{GU|>`AN!3v-5d5ym67Je0xpxVw`pbj!fNfPi@n#mxR0VMk0?$6yR19^cvs{RF2F>`K1=%cqcsUKvh_<PoZL-sD8s+yxra5(X65VzI2~8w5n<YEbUGw{+(zzbEBQ?aqXP;#J<)6N?1wZ=XbYH<E_bGroNPC>IEK$!tatsy<zQYan>tOJfe&Bb|T~_$O%1I^sMFT*dQnVLYyspd(khF5OM<JwiH3lew@Ul$5~}V^&)i!|>|wT?Zs0Yug;Zn7>d(-FB>%Njt5iPK1yDq;)-}Tj3u}NW>;oi9?UTpLqAf_fcXHkzi1HXvcAQO%r^F;;?C8;EjVuUx&W+IbSZ#@<=R3MJxenkt@+ogh6gc8p6=lI#fjf+{<Meeq}O&pK%<D`yNGes!=q>2rcnOqb(5ZPAHS5P0(84I?llYgNH-Bl>j)rxfg*I;e=yckRl!!b0(9SDyE9n5)$nZZQY1zJ-AvAKTZ1a{Pb8@I9!$z4JkLKa8R`Mmo!}I6_NtRO_Ryx7kjcWFmFN)&F?k%Vyv&@L{0?3zZZ%o6=*s`o8(U^=~L%m!D%;v1rNXK(7n;6cr{K0Sa~lZg8YkVi>*!gD2c$A7b4;va?3tD-=pZjsib?qd77FX+<cvNFN3N_Y(cRDW)OhB+!O6IPn$kixZKl~aJn&Ml?ue9O4?woTFks88Pl}jI9PZjqzI}!f*k%9JO*0RUbSo1bTw7;qiUxjF)=hu`FG=PI84N}5I`xQ-~bqoR{neW@ZTFuUERJKiTr&3iSQH3D1kLn=ZDYsz4{mkf>$}+d@kSGhZ0h!(gJxHADvGfK3O4+?_veILlhvKvVXqV;2<%G2q8tFU*A4wOBHHutPqJ*uNKnz6xLZeLPs&`X>`_^Yz2?zf7<EZjP9tvJJB(;^h@BIFw)x7$efHR;3>Il!}pd$l)wb6M@|K=pf5uL`bHSDLaL<334urm!h4Jmh^$dYc)A&Dduy`7XkirrLk5S8!U>^M*^oe`^D#`wM=VFD03W^6f7*{fr?jps$Ljvoy+<Nc;#NZU4_;oWw9?ra+5_Y~L=Q8%=2Te5%9zLsp+2E?Dxt7K>9flBmDZ16t4pUJ-9J+K)TjGDe+3jlManrVjLwdAI{X-;ODLtwS-Wy2M(of*%6CNaV|>UZi<B*x)FWVcn5F_!XkQIwqe2d78B+V(@m|&ll|&=~5AA!~@t<NDql1>ZL-9a&jjh?W#nvyKoD)u4-Mh8%QSKAEH^&72<Tco#Ym&vfV>8C-=6m?>wsq6s=n#ICHO43(_{x1@;gpWj=W3>6GF0vp00RaJKoX$a4O}x`iDm2ExEFynqk*IV5QXVJPUi>|zyMX_N*cdE!lt%1K&k(>(rG8s7n~^T1Rn$AzF=T*CvPDkAx2yQD!i3Y2%M3^7$pc2Ap!DULK~}7_@b<DK6jj9$u&t5Ol5laF;<`UIcVXNU#s&e>2nX28WC^<1cRUMw$k|)&idToCWvs8ON;FJ?_tmSHA3k9u_2tc=cV9$Qo4fxulbDf9|8hMKyWB9fMfyIA)W5jKCRLLYlUBZHW{U*GP;x`M4p82e7cVG<$C;Uoz$^QS7Y@k<%DiAD=lSa3(>rxRyHI;B#cznW{8haKIq;2s+9311-8a2DxS4HEBL|a56r!+fP}K`Pqwmc$J!62LVQ%#Isf6y_^hjpPEIQm+`!=gN5`&Bu^3DHTr^)q(e@`@5{kCcL1~(>eX8h$1g7v}J@Y+ad_YSTe7?5`5-Nf6FT|WKA(7f~GWL@ngnpM(?Wy%(u=?&kKgFDyr2AAm_1qtd(ZSSDQ`0)<+X$mKDl6;gjB1S*!e;4g44GQ{rb}tsHYEkc^O4o~m3m9}n4n-SjPl_p!1*KvOK7`#ARt(THDVPMyzN`rw!#MMV_DE)zf6<#)aT4Tw+}|f@xS3@?_QkpoNQ%;S_mD4i2kTgt5ECHy!Z^_)%aB2t#@>Pc=+&uh){^b>Mxx)khfMsBQW9+e)X}3wTDP6tuRXYF+Q!ZA$<=$I%*x85jsUg;0*qzMkbXpCfI0W-5?;if`qe1ATI$TNvKrXDLwwQ6G9^GSRbVugLefC3=ome;j+GIqeIzmCGBdddxY<i_D={aY!%8{r-UpkZAqcz7eQFb&)<{}1XSQBmPVj(N~beUE2lH+lX|o{RD!7Je@*4W?;T--==iNG&xDbP2n*ju%92_M<@{!d=&(Bf|L^%wGz+~kkHg0FMVt_~(M=c^8l$%9%WxaPBH}LwBV`t(g&4=7^5v6Qg{NTO&T1oUxVZPaE%?X{tOc0mbnVT?GMPAeQVXh35p&dyn)361;c%@?>#LPI_k#*QA&YO3Yer|6vRw2?+n*y89*%Rdb@cHHrkie(k)z>me1tO5BQS!*AUT_Q8HO=rGSIb*Y+YkmP6{zJj_xs?)%fTNx!pUYBXUy3t8U<!YkVGLy(k$Wo^C~V!}a7~5zYy{RTnkXD@_$4#2_DTPo3ubQQmt`-paxv13j0xth*JPW-<1jwg<zaC$Je$?J`kQtIfhqQv>BV-tBaDUFsrc?!Kc?1raeghvQ+x;aKPwUxa$X?ikzWO!}|uv}6zfZ!A9D&~h9nx=5W}%%`LB-RwA7a1wB?b0;=vJCG|O5+f60ZGtO!rBK0Ihu`MxE@%cMD%AUdjg}uVD$RxS8^vcB4GRHm;5agsiKR$aBQ#lGb43>ow)La$S?DKxuyA8b1n=&0Gxu}L&@Enu2aSh1;m+#Q<VSum@Ct}8X%a9GYdoB4bD{dE+I4U=8jY4{SZqEYmS#&=s($ZJMKuv$=@%FMY^;rjMMVP}Tm_uYbfz_XUX3jB%E-7#`QTT~&fF?<Y1JD0z@5-ztdWMIDf(5_qghPT4|Z5U7)Lp9xP?ViD)%C=$Vdn#2MZNuVNckj)S>nJTuSKS>1cppP`34%amlzmey0*)ky#FAe{QuGxkkB-QM!TBGB>i|b#W7u16Wm6)ll=miM{6eiMi(S>3Ng$Rr{*qXY88x&tN-{d0<<>sefu-{b9KdRDT%^!Us*&;L|h+*L{GQOa^8&tQubS+RK0z<K}jGSRRMI^TC=;+{D4=Hl|_@l?+dwpY<?&riJo}P%eiy@O3P1!}Z%H77Y>-uO%E44FSVo*5vy#k&#-WXqtzw24jQKEg`M*$7JE1yUWn|w+2-gIatG1yBLXf@5IG~0?ARC)>x_#VA{b<-`vFi28{Ktl*dGC+QdVda8wK*C&AjZ@z)0n_eu>77x(VHZ{7Z-8$NAsjfM_q9Bn^<F}U|&p~40h43DTnHPw=KDy^BNi6?2XcQ%RN8jT}qWpHldw`R6r2=ao?DQDr}Zct5ibq};w<Pf)and8X|xHyV#LDun(Ayrj<F5~j#mq}30)3CGNM^>qjs8vazr*)Z_rpX;?(0~UpfSroQ>Aqhr_;<~{x2mf4$7|X(6@DH)=x$WC!K2FZ1>erVyA=W?c+(}FK%}Aom-n0ocdb9nK-`)nqwb|!^}JU~>Y#S8&=LTElZ(uP0|veBf`kMHfh%EX2?(a4n<A(+QczHoL|ODZx1IIH2)|*R)H&_%w(cC613rSsSlu5&bclb|&e_8#ACdrHLK*3ED@;S)A7b69q^|G*cT!p7^R;UCy&J#o#euw-B@{u9^Ds)_toMpyRaH@p*H`<|*L75QA8)O@CF<;Is(YU2|N2k!=h4P2?}HxOnw$D`ay_o-iq?*X@BQoY^Rw1DTQh#1!<T0^`u7sGsFG-!XYDtv_2Tr1YHCuH>%3dN1SSi&9UMZEbjzXKNZ|wLIvzqx4{V&D6ciNF1%K@K)Y)iUik2?Ld-k?-F&*@t1CsP;Ur;F0A5wJa!eMvLG~(%^<v35J!(zN{GmN)8iQTm%RVelJQ}j*MvGLRmY1SPa9QnMT)%u`6Vthz!t=}u}Q8w`(2?vMjvLq_U1Jm@wb2-BJyl2ZHio#I%VNaxCr-9Z^ThQ8JgWfE7v_Hw2@X@!VbbT4Xg1g|h`vcPYcdK_bEHUHDGFrx*6%`frsi=5HJ?+t_t;-t0p)a>(>dA7a*RMC0mK@KumucwUoo8<36BALxgC{Bv(L@A9dB5wKei_FaBLbsoOw)$a8jz%_wWiHAt^2M{^CNCEMhi4+!ca_c#A5sqXJkZJG%S|8VcA$57K_FC1zk2&cSTXm4WhyRys_kl-gLv2I!NJQ>S41SV9A<N8m3W{^RA#S?s`sZH2(2ePo#|*JBk-H21|F&;a1nd=!?+~SCzxMn#<&3;k@&FZEC!?9mlkN&JH#fi}MT&dOhnp1f4UDC3LNM0jJ;eOFcOJ?O=u;o$B#9^pW$bL-{?2kev&1cMiHzv|c~@kFG^dtI&zjQHXy&=)HCSSNF_W%4l9EL6tPJjt6;x#<fF-9M0uOAAHcmZ9UZM^!cESUQTz>Q<`#NY5HwF)3I40>9jGk?B|ZzYOy|^))m7<SR0PRcJ&jhKlBH)%uXjd8DnJMS+{#U)h9YQYwU*<Vp$<>6gKFAsd07EpRdMn9|z{$kT&K+p<HJ=e~%chTi0@TvMoBB6oS4YWYC3qN_M#p4Ig4h<*+!s9=s}AgG2chp>!u*ztJN{gQLL}GA{kry)s@%5_^xN^)BpD(ME&g0!mcvki?QiOg|qojud&|d6wQTE}r{cBaWVQ=8RcB6z^4sFdSXPJ)`I*$J4~tb2F@(YU?&tlnFC2v&AN4n0_df)|e}s61~lZqfk;eMO}(RQ54m>V$d*5_wZ)YR16jd!LDUfbnqT5ME6qiJB#+Jr{TLAU);S_1#`e~xS1VVWj*uZ;dz%?tY(Ym*P$qiaxl8zp^1VUv8Sl?clkNnfF7eT03aTciR9sUI2_FrJ(E6^fryhzP=)95Qb49+LI!3mF~|TT0wOR10D=Hu(kOA<k#d(Lpp~26^~Ye<RL4n?OSxjEP>NW8MC%-tNA30i%#s71j5hB>t8qZGqbM%vHhOJxksfjr4*GPWc-5dJQK3mMdD5gf^^8GozMzGa`sdW?sFeqq7L~--!bue(Dw+UK_eIGnq|&!(!EKvD-+BdVY)uo9%LOL3pA~R9PP%Pa@#R5P#87#5O&E&>rEe=^vdHjA)$j(&)gGq-2h2TlFEQys9deL&_tkcqz)ObOCX7wc`KSL&{xn2v$*?XGoICc1Vyin8Tj0;KK@7GZ08uVgJ)S?{l;UJM7uqo}yAKpd8WNc^u|_pB{6i*)B>8raeZu*iIY2ux<y1m43%z+mib#G!xw95!g2fnWx>VG!upcjeFFR1eKn)T^$|-PKPgtGR2|X4{mAznpA(%mDKsNndemjy3h*@mU>RB3%pwR0QXhs>}YtHVncTGIgXiDB?+w(GQdsv_e+IZcHuQRbRJOtH(N8fOuNhE$jp;D#jDe!G$cymwV6|9U!hiitx-r4F%FZi+H!Qe7qVAarWI+sAf<Ycg#fy5|kWzRU2n4u>H`9w8oo=_e0W?G?L;vB}~XTjX5(}6*oif$A4u#GzQc0Y<cFkSM`A_>$%ez_MUIkC~x(>X{1OBl)fX8jf3F;XPVUa{!Hqa;iwt_c$A$zotQ2-OduP$hI5!u*X~dC268mj<aRVe5>Fpu29(u?-c^N|^%JR8_S@V+DjgQTqTl3#zCR=u#2yYG)#j0DA)l#xMk86EP+WP9yg7%(nkQ#aV2s8<d^1;~z|H=twvI8K@9I`F&YyJqGPQ(>%y&mC<v?TEO=F$`#he?TK(T5mp<ffGCXUnGpTJx)g@pSlml($BZk=n1j29L8!lysdS|+F4-J(80Ou+@%9%%TDm>4D2Q}7UM&c&ekF@uIK6ekmyw}(iaJX|irnKk)_6$YSdniYn*u?AZ6H#KOLEYHzlBwUd&LDXya&XqtjX|rY0s`^6}kry=TVN?bOC|ypJ@P0;{l343P1&zKWeaGpl}3rW{qM9N3Kwm;7Sc@VIuh^-h$_<*YCFi($f_e76JpUPdT`jE$GB~L1sJjGL&so24qHfga{^tHQ*=0D~PO7W@Sp{Q$jd-UDjlNs~6N(p>bEtR4j3IT+9To^-Hr5>A1k)V*#bjTB4BGjm>ncb~;CQC0HSDO|sfe4S?k1On#{2Mm-t0%Gn{x+$j)<a_V=K-{=cIn_@0Sj80ZZLRhdCYI)!Z00h_Iv}e<TBA6G8x!Q!%Zu<LjxB8NS*=e{>9gES_sUea!W}`2ws49lg!qUR*7lg?cxBZ(hr+<*Z?sRt`;>PV!Ey#6b`5eMvkAe+eiE2j^6Sv=!{LvvBXIobhXf6fkKtP3nA?(b@Q%cR~EmW+ZyUUeC90n{pHte)3=X>~QPcPlOuTFXtAy^A2ENw@bJ&WF(Gy3n>dX3886?T*2fY1mc_R@SWf$5X9gL`nbIme_GF0h(j@5>nZqd^^%Nkv<>-iuSik9i7UR~dQ9z0<S?0y9=Sv`wAJu)1EHX3_v{N_-{YWzT+j%fZK0|AMF#+mjJ@5*_zXv75H`>ds*gUvKhi0eBaOKQ0oz^(-!qQVs!JvQu7a$0($JRCDe?rSb`u_sa(PQVt`j@;6swT<5UBK_n>GmMqYB0$}~jgwq*FI0!A;xa`mkGSZl{kFC~4C)#}4e2{)-5uRL*MA6aK!NP_+Z+ZlmO<H1At|F7nmXOWvJA%=5j|LJWGE`;4yWSDFX#LT7;}J^R?pW|nd{?(NDs}1f6NpH&f+gR$9#ZF`lRh&USs6lSGy!qn<@chH>mGvMYV>X>zvvt+3{Y!&)cBwW(1<TAyciGxJK%&mmM#iZ@24jLcEQu;Pd3LS1VhAtHAzo6{okX^i2oFWlxlA<rKZDO3^jOG74EqXR&CYdF+^N;ut8?_09jqn5$_(WMq&Y{K83yugepUrpM|%85nfDDeWSlFEq<@ld&{w@3#11pUTjeZZ3-QT>8fn(#wO;KVnJeu1gt1(wS{b^az>P@vP>72mM_8xx%ERgpxo3a6G`_f5nLU4DnUO`i)d4JNBq(c8cz-#I8!UDNyTtPA70BbEy@GYSX`CC@=J7RvPjKF!uH;Ist#Ft9@{0o;e|RJrfIE<kiuM%DI{k_w|B6}YcVBfM5-2ZboZN_y#qs?<vLM8FJ3xNFlE$(G)#K{WWWSny_dhWWjfB7_nTe&EYR@8dVdM6{KELTvM74R1Q-<xunE3bEP^PZA%?7Lj|ZY|(it`;(Sd$4_{u=Q7AcMX+9ins{iM%9k>Ohe(@M$UJa&8^urfN>wl{~E&2M}q{0QNmm+Jk_k1e*cWr?5HNCHkTndGkDX)S4pin^~bl-E0SKy^;AA-P+8Z2m)6O)JWWp%Cd;M(Rr=p4%SuxT&^I)&Qj1O8wsVZ#}%qwEt;G<8C56BJE;UrKWp=H*KdSg=6fqps#^>24&7&5=L?RBFnDWQ@2Y!g_F)MYzSC{vO<*(fQa0|9@K%6CN<04&a0NhnAPUKEL>)h(Eeez7jm7rY-TF+ewrOQIM3V&!V6Y@M}0Rd7KBt<%8^Pbjdh5<Ko(jD8+v7pdZzHJauYX|ah&nE>x=I}X{rQio2c+ctB|3JVR(lODv*RQ%c@;h9H4@r(}^k_HSCqK?~}XjY)3n+O!--&OTZr6iB3jv#O47S*2Q>WO&{oi1@bSuoysE&`cX6Y2+_4TbBB9ZUaUQFd=NCKz?ibL>CQKQi5L_eq_>GXMT942xs<$s)sVPv_`pQ6YY_5gsMu-X=L|)$OwoOQ1tiheq$<lTzL-!GoWPQ`vq+2>ly_vwY4T&##V!d!nkE7gMJjoZx!(G4VwG_71PtjJNA=jd@#M%7D*#txL0bqIKz+qrq++DlhU;nrU`$atT7kW)9qs@xnP$t!N_zN92I`!!0I_DTq>`?3V|x7kbVvuu#P%epxhsgTn)|_R=(eG3KH)^F_5v4h=opb(ny|QPOZxbTe#KDK{DwH|ef=#%{c6jm$=n<fv1MGZ3RujJ(fb+7u-X3hYkta^|0#gq&g6{RwW1*zz-j(ZOa?3|h(n!VPH?L`q>y?6DqS5aSxLg5xI;SuDZrG<Z3;y7^MfC0L~jwy!g+?`)lk`&=w;_lgALUmrHs%WG2&-3+CZ(8IRMOv$~yqcal|7%rDrPKs+*rU=#v(Yi3tmccM@}miZ;a3|F&_t@MlI$qY+dOR=9hdf>?%`2o<tdY22`n4@Gl&<551Fo=hCq@!3=n)=8izRPp;zw5JfZO*Dcumk}if&l~@*;?N)zK8jI9*Nx<fHUxuu?ZbQB_FT@VcBcMq>WJ@bq=!=sjJ{2Ynl;FYj$dEnOIxp$|DI$o=Xi@#!}A6JwW1Fb`~^!(J<DV_YXL}!mICz;7dFIE+@SgzMs*1)B3N%X9A?XgO4-|&ZbPxRwy3A#-b2GX?Vfb2gSc&|?35#{P2T>GAcAn0;Iuk*q(9;M0RCWCws<P0YED6&5)0#O5qHt9`!2Zsd{DA=@q5s9K4POf$Oo$~`iyGT)63ISOH7eEfw*;P?z=Fo_rv1U-Aiu^zxlS&qc0Y&oK>)Bs|id=8{9%fXkhL&VM$=#aDk}(V?z(sWOUo*<US7Kp7Iv@_F#;FVZrXO-GW<6P&Nk8c&i1Ko>`9~s!U2T`?rhY_^mbW13J*%QP#XU2HdfN4Ck#330zZ$9Kyq?fUmM(@u0&}<5TWfgs_L4{j$wWRqXflX?U|@3des+GA*WlmogTD3I;A|9%B+Q7I7OOdvf$mcZ`@TDERPN9q~X~njc5tD+PxspI}IC6ubQKHhaUI)$5k~OHFV`5C~<C1nnPT8q|Ql+gultLhVJyBn*hWo#FB3k7C>9=kRker_&ZU$U7REF1W<>3GiXO@bkIIg>(riZTd5D6WYtHhM_Wg!h-BMie*z6cj~`~XCtr#bN`u~z;xS)@R5Ar-u2WPqcxpcPZC}3V6}06JD4#LvmGo$p^3d7l~UyK<II>>2LE-A5=Z1%b0BwE=hody-j++l6WhDA+sh2Q8x-laqYA?GYZW2CH*fM1Lj{Tm-)NOs)^77WoxCkI$m`fZ72F|dN+NMUcKXd`0*%!tLs?hg*K+6wSfa;>R=J~TEd3)(sT(|1j_d&f=$>j_B*=Y{RB14ca(&xiHORr{$92|tvKnQpq@%?n&B}Xlbpi1q`A?<@dmZV>BJ9TFEe20H44Up6$z?X22n)@l1~t;pwZhXT7-K_t+Snbr;-^QOjI;+_L4p5U@6@LiPmUkKY#V{BlY}*ki5cuwlPJhSU8#udR&V7{Zo9%_^@N_f!p}{vS#-zfb*g0O&+6NFEJXV6xMT%xksmk66`=+uP@)TV>j~>fK9d_&A41!^vssIVWWj4d4ppIuA{Z4E(lOT^2{o{1NYE#}zYt*xl#mAzld7%=zn!F0)$Tz}AawH%T&8W+4{*2d0f>O@V55D#Pc@A>{cyjcC+dEMKffMhZ|1-$Ne%KUzl36a$-I%Zgq&$%*niBbyW7~wp&%ivHL>P#uc-5saUx|Nsy>|o*X6GG4SGQj+$|EOU_@vq1!Y1J>>GSyTXfzCq&fhKjc%CNo@8jVDa>HFEXic&8SQ6yOxz)-pIT0?#dj)_#gP3;!AGoLnE;1mZf!nTmaw1$iY8_^(ZXI1S28`h0%`!5AB%Np#D;h2`y-&)z^n2fgICQXMYq-fFm`3Z$m^1n?IE-Y5e;fJ0WHMJ0R~Mst;Hw&{sH0+@8JQYBXwXgtb=lD|18{2tk&-+Z_#SVyFp~i%BX<R{#SM_M!}e-3Fuakzp}@CxD%+-g8v?f=;PE`pvBv3LNY=Jx{p#CtxRs4Fx?i1Egs{lVm+JG`Rb0$)5Y>f3_>%)FD%Rdsw6jUYz#CJVCSjVO{9IaZ0W4pE!$T#R9CFI96Kq%EXNfh4*l6gL4u%)4A7{R2znGd!C`FnRffOnAbcAVK^V3;d#JOh+R-)vH+D)vE-aoG!4~W$@k#SG<?j*Hev5@gCv8U(39w%9f(yFx7hN>rZn^AI4FNh#0AkWqu1@Dr+)Jz`0{Fb+*jkb3Me@L78WV9zW*J95cEO0Hg;3<Ex{zNsz-pRbT78yaEjO6~z&Md+RWW{DaM^|3d@~;U+-W!*lK+5ok&BxTSF1kFXT~Ccc3+EKOV7Pz>ROD1mN2geIeLoW*${YVS;g+=4S@(aYNdCc*MdYh=oVw10Nf%7(|DvXa3%7UThwFwr=TSB;L?!GaZ;2Q6^(IvM?AM5g`!Un+YmOf(4Xp8N(2H)fF+Mm%FvVu(Yg&WEmAmmCH5!XjB~0KC$$94h64ypGW1PO4yewiM+EkO0grrrRr~U9BtCbgCJ|LBgiP=cMME=o;v~SEAq{yuI+=PkOX}G7!Ol!CPlSu2Y{{N$Y#hrP(-zA{bR}7U%y+6v#VJnVG4J<Mn}uy$YKML2)_Q=9r`AG{v6E$QXCtxOHxE4GKvU30&%^p^Wn$*ULD_hz_^9R^EyDJUr%09DN!kGjBD8dJq)!NAe!-+oG4`~-;oi*D1`h#{8yfsbN(+GGj8+`{Iypy%|1DvH+pj$7TpnsU_eIJB87mjiXTp{s!mrcb756;cqs5xUc0ww0W+5q?NW{LPirq0aGST64URIR+6wq2C@%zhKg66gZUy;=T#}IIQL!B}%89kyb+MVVLTHy!(9s2B^#sk|J<}I+q%I!@%r~fQPd_`4v9Sg9mh)X*miUG$doz(FqUEpI`Itk?os>cSDr}+K^`a718IEf~0*&b7Oj%HFvzcqUz#2;ELK%}f%QiP}gSrW@S03XMgVL`%6J&g&a#gzs!&U&VU#mj+v%S#cnsL5yI>Yz<ULy>W)CG+W60%G&OE~HsO+0k^ti>vY;Q|Q7YFvb|^CFZH{%Lf2oF2)lwnb+5^=V=x5bCK7^hYiXtxru&{&%O`M*WFG)#WX7X@kY!OtuZ5@9L~gC{NM+$VsqI+PXM-)d(+A%M*#HXj%LTiRgQMa-lG)+Tx@|}{%1Q|bP+QlozDW^+mWK9p1mlr9vdMaR0nsn1e)<ca@oj=61aXRr~zTA9ZY&j5xuY|KqCb8*61S8C^p>>Rak4+VJhGAVZgfrB5?|3p)b&**gzx}MLz)|r2zGrM9C;8QWD=PS#=}6#b!&^mhW<_v%^;mB@Z9`gM0UL4E0+pYO&S1ayd1sG*(o0=*$Pf$h~_ac3PV3Gm1f(<rEK_6sX5ZgRe)8jJDXgl?6vE3N-<VIxV$PV03wsEqTVnT{2Wwp$0PrwPW@vY;~}u=pUR0Kz4I@J6l(=8C9FwLH)Pa%O_XqM{V2374BmeGy_@OJG>7{on>+Q_3|Y<uZ(LOE&X~>(t!zu0H>_i*;;sOgI`&Ai{+PIZ|s||K|d<lUSjGQ;}cPz#?(f1;k|&>oM#TqpJLRh%f>BrSsn#F2-3$;`@kA!*6zTwqpK74$}S*G<SU0C{W^Vr!;)!=kxNja;F-^zgKVgs0E<jcR7=7%Mwn(65`&N0j1!&R-poteK+~sI`>5lb%0yDk`kE`6#afy>vuZ8OdUUn|DfbcMpR*Ko4;wwihq||5tV02}7AuGSUIn7^5zAuFGGZjB6me+CufC`B@WC>$yFI*NotGo$Ius^y!s?V1>|51Nesi)Qur|}eEeFP~FJahpQ2S;K4rb|dQwLXf*Z5!=^rQIUWTwvTW|MNpp8PD*M|^;97%>dq!P9NrF35on+GF)B25IEa;AgJ$HhZ9>fg5^Zc|p#yGB}7PSL0EjZ1}gxc%k63lB>|twc+G5PvhaD*Elac5+hlcb*%B_1&0)S3fTg(SIK7^O?mS+0VuSWQxN<@sGZ;&2NNk@@2%CS#TtP4-aw$j?0h7l+AZM58%5gz_H31ba+<@yS*~sIqW-y#$T#Ue^)_biY}yuih0&PNwN(2&R|{Y%f@u8AVII7SnVoF7b!hPSDrI=I1xO%T-lo%@woGDuLla6#n0z?wxiN2p_z(3;C)g<5Fmz_rw4;qRO0h)#M<qz+aFlx_`F%$^$e6$sL<Yt=P3h7!k=@@}VHk%KyCSf9DG@=#ItltJHiIz)^ooL;IYeYnlqRF%mjg+?7{^E8klm9?(B0B1lb{jc5&fkcfA*t-w8=txa7<k-NW%l(O<aH~P*XpH!qrhcfgW+8<^QOM*ypSyZEpZQkTf~uU$3H%rZ^6vFLG#InxkkNz?l|sq6uBH8q?5^mUQHU?cxJ9%fDcW7K1FMa5B{Hj{1=5Rm?xtr-$^-=mTD*a?T%fb)!qNLOJIqQA$p{w126PxLT{!Ux-#;MS5?Zq@G$*r<ujK%d|x*h2pU0QHOeoH^{p^PF=D7d-{#6`*%NKs{9h}zo@+9idBqx@NL7Rx8#;Oibe?TP9$D|ubu~_uz<C#Gtn^IswpNR4#E@@&}<W%>yOQ$R5#^K)0vR<QE-`>SjT-Tj~&BjxS$z28LDl6z@RFVqQ$l1fIc8Wx=^H@x^pdro*H6zzR*}%m@&#ze!(s$l|zQNATUp?)V~MyPT-t-JMB+p2~HlPl=J-;!Cz8GZ<Jg0@2_`7jNo7=pl*xM4e6`aif#UOeQ5?4-lPH!r~}!=#-|y^|G0xb4VD*|E98ujaG}0<cg!t|pjHbzSu+E^2Fb{vEA;Om`EGT9`4uD#baAToll>q%7oYridLeP0XX}{(<of=+jxw|`vtw&O?3pm(qaBVZ-%{u8BPN;(TZ}Upl4?u`8oG<M^4dZcMds;&Qz8dz=Z0fM_z2e#oC^s2<NO$%!WUiPo~#V|^U-Z<&E%Tg5j8=_S~+iSXXq4Z%c4@58Mo%lb>glwXj!8T=pV9cAVk)?f0;62Ryh`c3;>$sz<st8?3nrSS*f=4kRHpzX!Rk5oR>V&7GH6wI>|bnDITwnfV~q0#O<CyIA*PoccB)}eE_@iVD03So6@<b!yM5ZECA~5s6|x4T^`3%Bx}L6yQ-?Czjy?FDz(IO9o$Q}3BELm2-ogMs^FhfXyq?aTYz*Ob%G7WPl>j2NMG5@1}<`p$?KL#8MQOp8#sSxCoN4`liq?t4~UYe1B8>+#41P;(YahezAg+O**{EP;mnU^5!IF>A>(P0(;i{Ss<89cejLk-7=)7qBTnAzyO@iyID7R<U3s!0dd{Wmh#)~^SZQW;00U;ihd?Pp1MP;KN=R;ikr{M3<Yg}ucSA{)=gyf392kDXENzm(c@B93UagQFkgj2SOgF-Tn!T_b<r=AT^AVe7{fQo0H;5LH_@v){-VH1`E1r`7!*0yx-ni6*-W}17rZq2oFY9aKI<|nYmoA+Z^I9h+tA>i!j!YdO4R;2p`W!oJwcFDwyP3AcEFGqxS@PNdAC1&{b)gw=r?giYIydML8VM>-JE^OpurpCbKmDgAt+SmiIAiHxk*eeHZ<g~B(`5exqPA>G$IkV3g)fJk;t49NkU21!QZTV_A;GDc^jR(!Ve0yXZ`~}^zhs>Vw2j+lX1xkwIvuB!H}P@OFQ-U(Yn956L}`S{QAs_p1MN@oa)RE+b+d4Wxo;T}&%>v<--(H8w#&>EOHU}Scr+YL@u6bIN5LU3KrVxJ#JUQ9@<V0;THC=iLju07N6s2v%HD}v`i&rVB~(jQvcJ|^y=-2L>PgF=N{PdUG(ff@i{;MAfGtNwY&mibqB(Q#^>_pZ#k(KE<dJHaSN&o)yI}u>N!d$o`!j715Ga8gCuqZS=o!E1lT{(l&M9#^R=7#W{B#8`)NU{7ZGw{{ef3fJeMC~D>kmFPj-0GFh00#pRdb8HnX}jWa{V4KEl^T|2wl1$h4N{r7!u=l@|Hp5T*55RxNrGkW%J=(k>^5eQ0+K|R?m3L${lez7A)vhftOb*97mR?bW(-{ykT(Cy~cej{rRO{NV-FAf1CauvygKpIx(&_6BY|T&Yi;=|728BMtZoZGdLjrM@F$bg+K>zDf&=9QenW1Q#81Hdu%mcB6v{`FfZ;@9M$KEnkp9yC(yuwlO9lGIdR7=n^*#(mGJ638RVL%I)VprUw<yT02`)8MFWYwkV@;yXl{nglZcEZMG@bOvL`r`Thz4pvKFpzC74JNK+Q7w;;aO4dHr<yGE8be-h&$Ze8)Ll1{coB3Wij{cNg=bV{Mup?gjazj0}h3(hw?k*P$u&&624ZblWuR6^NVQ)O2r7v<*t#NLew$urWlb5kS$Oa>FBa`WH<&!anM?+!r{xZ4${Z@qEBKhEZmPO^OZSd7zX|6>fiRMXE~?)<>~l<-{kxjn^*kzu4djQ<K4YU}Z#TZV>#P<>^>e<R-vE^bXY_*UX1ytGyAe1?#O#8l56k5WpH7gbh;Z7*29T#`#Z|S=H-a+)={SYyKpw%1~|fWp=a-E=i%J_+l-hpo(afIO<W+Z@JPuo3wD{Y0VU76xT_BYKn<<Qp$caD922M(SZi)gvnjzyjB~(&L_P-f9CE5Y&X7c$4n1vXwnrZby~zTOB$5=@qnI3eWJMKr)yEG8rtmi$|XzRnan_>C%b`+t=+4Xkv4I-8lPu<kg2b(U*s;mqIK!#Wf`Ck)8WcEtaVjf3TVEtMat8wnmu5wmxR%+@gikw&H7JJP9NcMnG^j3Q)aXYX>HpqHOGlom<_|5fKv*O2+}tNtV|(|@7u9@X_zfgra=&FyPSV>%9Wsu+KAZO?~$gDkdAiJCaAY>V#P!b8iJ303fT?4sKwkoi`zk4-I$Z)G01{)<zri1Z|{>kuCu5I#EuJCCRdEhCkC(bA-|Epfwe}VV1Hh1%Sr5x<^2hr4)~lD8l^`u#IglkYei@?<?nM3FjmFC6w{%I4G$FHvhrtV{;5ua>PC~6owSZp3%H#DAiPI7dYb!2BS`d8e672{TXZNaaO&Y`Rl==$xG~)4mIc)ZHuh163rl`*HYi~=-csGy_4gbI7LPkjV(KL1J9p4tYB+1akDgT=jc+szT#4rfJeuj1!1ib8?=Mbki^)A;k7?rp0#DjprV1+}i8e6&1i5@+ivSCRZ$xYS7hxlOAPws@s3S;7RCOnzD!0VqO3x<;e4N+Ao$OKBN7p&)JeeF6r^FAXzWFttg@>1K2BGd`A}4m4t>f8x_i}+zlasM*ex|;5sQeLvGO*y$q+Li+72j5S`MQ*yaJiu~1I7l;^y0gxu8;zh3{8~l69FTa-+y#7!Wq>kUmv?k=sQ$03N~DvD7XLl?7gcB#Hrlv?*@jEj<o_7f_Tz7&_?Xz02sQgUOC;9(r;H^Fk4VI!G!NW^7zQT9RkjFbiFF_Z8iKK39jz&;jS$>2%1B^BV(GznPU|-V||w$qWI%N*%<IeLkEsGD&>*68@k}~1>I&*L{+qHpj*iP5DlA>+=+mOOo!G19Rt%tLCXEAez{M_6VQh8CE6|q2~pIy3s0iE|14;^!D6;&6v<|!+AIRxGjtU!bmS9gPi-~laKtJoK8%f>7Uo1Labc^#KgALT(euj9G^7O=4uV66#yU*WK7GGNa^A}^%jEK2@B3PyoGiERF8wwT2+$|sPr^Z~m*;co<5~a@`Ag!QDOBY|ApQpOQV%JFWu*AhhDxIe1ouILBYx%rlXFiS5Rih)aa1vZ3f2AXwy<-(_J5^Lg5qJO|7EcZN`4yhSa8%He`(}gDp^IZfso4Ug-5Uk*m>|t?%pUp)te-Ke?$X8Lnr%Rv7D)I3AjY}??-nG?*|8wW(u((f0?v`4Fh4tKt3t2^_Lh5;`~9eR-bR?+yKo*y^)eo$R{yQK!AuO5-w}sx&7f<SEC+yQjq&ziBP2J9f7ep<FbvC$)F-A70Vh;lqGR{c_nkf`}*j)Cf1YL+VgD)x{Q#q;O?EE1+)o63oZ!%0TJW#Xz`&C)ckep4A`(02+>%p2gFsz8%t!$kbf4GoZ7%KMz%Rz0{o>+|5lFH5+Egu<qkt-L=@|3Pv*$Uh#`;DAztRle$xFJZcGNTXg!qhg5Ir1aVO1hSxa)&tHv1#$kRV@_amnyAprd$PsVP<OST(J8Kses6!bUB7Dc_aInnLQy4mpqwuZ{VplE{0qLs;w;?_O40iM?&N;yv}fxCAuez!Ku2Q&X~>KZWZDic{4*vk96(2-b5akQccz<+l55Z6!?UA44V@90*Jw1kI+x>>4LZ$#gwOdm6a>T@hYhjDcJz>`4REN#I|o>>MqHbEx$57;;3<t+a>e^%Iu3<(xAq;In8tU9Vm{jofwq*cl^DDBJWnw|1;{~5!;$Hd)z#`Ywsox+ZKgQ8Q1mW(r!e97>X7)P;6dgx4$!-L2tzSx^PY)u1@%20IjagA!LH@|Kh)-u(Qmh>q{?3;;SOI~y%vEATx(Q=ZcMjy-Az;{cN897@3Ea3A+p9?14)ld0Psv#w#Qgr05xU(aSEPgpmvSDh*07GeJzE?>%h!O#i<Iowa1vPY8x~QO%#6)`+H1`r7C-i!!!Oi;yv-`Z(lS*6x+Znplu@`qfJuKmfd&Lu9vpTw3Q+<vKM!vj<=8-OcVynk`lEI`qUvAi%yv)tQpLNPfoWwL~wUGg--4ntzyQ~}+{GmCk`GWWd3(mqee0S0smd`M*i%Bg3$~Z{XBfc<a^)t@!xsX}SJNq41pOz8ZVP0&-^9)v1u$KYJc=pWzEj`*h@N-p{02EN*pPlQM)P{egv>BdT^!ZTA-NH~z$PF9Mcn^Wo*wR<cqyD?#tE(%ot*R1v@0We1qr$Y&EeZtp`zsdr0UFV+Dee|u5Xj0B@qffL^ApcVb8;RfO~|~H5uEHV5xJ}Pz`ijSrLHGG{O8VvI7=dj-$f`1v85>LeHv}Mq%c6Sk1*aqKzHYmzngoYtja<cT5b{;a;I>WL5w?9B@1ICR4q2Yv(XRFOg-n4y1EdfaEO1k)CIIACSn{*%v;<TnS*xh^11koV3{V(fKiw)R#4ATkFxmU!PAsFKa&rDKwaXyNjb#91EA7D&)V_{tHS2?PdzcmVho+_D6oP4fb}WR>)jQSw5oq^Kp8vDQM5xd9M(O+YqBsU0YAoif>WOOEIshtcqRb)jsO!J*ja+31MN%ltptZeb@GTAcaQE=aL{|S+=Pj{J@h_wY>}eLH847U=RM&n%J!yZd5-dPXVYNu43ugFfx}<KwjD`Ct$U)}-MduFA$zSBg%bW3**p>}nwO4#j?d%w`41s&OmlB4VumhXyMQ*ragBZ=CTI+uC_d3A&xl+kpeP9jMSoiR{%H`fH|_7r-byA(M%RHcZj5M|BiOzyEuVKPP`(*_7u@^ivO~N}=k2$Ua7CBOG>K3Sd_>$LkWiOQbab^zu!%yDJ3dZ5?~5-p{<3~qkTC>$aD|!-V0c})N1!ypzuVJ8el?SADDY>p3J9(G`V8rW*^2<hkaAFZLy%7;u@u+uiq6<;9<z~uL)lpr8uqY_&wz<EZnENGfliBs#!?l8K2@FcQ~sa^ldK@Q^&$k4mHn`aL11V){5K3@Q?ehY$fT)87r4YD=m5WvEQ0QuOO$7<X7vw~75*Ev{^nv)z`cr&oQ<rI@b$J2(=I4#{N>dn_2J@!;9)&!1PcWWHk@|kD3x3XWxV-wAaP=US_$^vOcB|T=tS+QY&0iAEfQwBAb~$PXq<?znBmb9z^7Vz50vq>`H|7bknmk0gOdk-2MS5w%k_QB)!ffUw>6kJZu_X5g)68h)8;T$OkT0Vjb#L}XpoPhN&Z(HKPvVh0D+0Ai4MuxgL0ZRLAthbj-bgwN(Z0=c~!$uj_7mj-I95ghBxCUvn@RX(TEKk(S`Gz1&TFwr(6?IdWsm&MvOV_CrAz4DD=dL3li|~pBZb^FDJ0|)-_DO2}%8}^MMAf@`F<dh{wSHYvNbRO?m|$Nn1(xmJl0k__AiO79(zUe(w!FBZ3qfPsFfw)JO^{-2TFa5u~yv#C(tp=sOxEGLk0O`7uG3us|CZaqE|THa@Z#2%u?h;?71L9|gCjF3igRjw*nIX#^ptRGqu(rn12;lhPAJU^DNal?W~sVE#?yV%bYS2eE0w7XwxeD6cc1=0T%*>#FT7xvMVmw`O-e>9si)uhG&DSb4Hy)96$(7~}P>Z#k&+1X!Pii)l`KI4n;wXJ=15-!*n$V6*}5NOLDz`SA}N-a8*k)(_`#qI3M$FM9c?!XL5A2aERqT=)JtpBOfIly@{6><qVx=*8q|rj-T*pn&K~@zq$SdcyZB__fQBB7iC#42tfa-j$o3|3Kl56+V2_gu`;?8$(?xBef4dzFFvtnOvVN=_ial0}NZG^*PF1-lIVR0P3&}EWc|Sw&#nXNAuA-1n$9SCEa^9@c{1^2$-Qtci;~JyX!a-fL~OYPb4SgMZp6Ac+CJA4wCYAEct_g>umC>g#PKH&+TG8lHZ{KGH+9R$Y;+#PeY11aV4A1iw&bbafB?c|9$p6usCF;yN7juH^$?0#v=JrGk*e|W?xb&?=2^}m9KF;qVAjeptxBT7%0icA(t7o0TZhLu^*2JRM!YNJ)>+%@Ies+k>KjUqB$JhK130X(W+>3(E7+>DT2KWLdB!nBsllG54*#g7}`bI+trDZ?UJeB7w?Ye%B}Yeh4G1jesH2rS;=@?h%-xvf3o;RtyZ0m4FJr~Yk)=QAA8EXo})EdE-hOUwSDQ`|I>3GCt7!Yeu0`%sCngkz?TlY?6?wBpB3gBxe#mllXqT<OZGzHJhJ&Me}F`qj0^<Kc79dd|4(<vOn8Aj=d$M|&eP-C#*Wf#w)*t(%9D!tUao;X*>b!4Ii5~pvFN(YEXfV1bfM29ji!>FA`YT0=MlLJ_!>Q86S`YYPnbH(Sq73mvueXA+_eU}019a;L#R2a3c1Pi5$q$o5KcGY(2qJZ&$N(Vz{hpM$cZ_&{B%zfATw;AaE&R~&-G&-B67|m)s;d>v0%7fR+(@(gIY1&%!AY5O?oM0%m<`cVf`5Bx4m%?A9Pou;{HFB-e1huV2&0Vb|MXsT*0eO>pQSe=+?acTv1G{Jj=eif)FrMuKJN!kXGuHsyOmgmG5?voa*57Ip{*GP;Me4qLMb6B%dZqQ_~UjOf*%BhOcVmGXLnP-$Q2}_@pDL<SHzN>C-Wh+67DcW(|f};8}+iP?ybDx4L1tCIYFsV|2gf3Nb^V(MJ=>7?k|I<Aw>j8V3{$f?2!j!84flvng?d|0f)m1X&iAEa6fk<FpY(IqGFKRSTIJ0sT_0sVv$k5+-xT6pSRv=;C<5$79R!8COXg*Ay*9j^3qqLXOg!ua(E57o<QJBp1sMyNQIX_3svd&Sj~m$HPjCpFbm*0#()=CfJQYhv7;)HEP=MKj{^Ko*c;nyiu6P#&X<PI>4^e?zZ?Mqp<92r1G`q#bHW{#$f#zY(zJ557SrH;gXb8R)NxVF9-^}PE0H7<@wcY@E5~lSbN2Tt}PH=FOZz!zvR}*EvS%Y)sN?kHMT}dut0-NPV@~J&bxeJDe<eSYE-t&xA{?(63U!nJMqdIJTOpS&iq6wJT132-iYt{qC4Yp7=~Se#!5Ml`IR&LVcqxk(tBwMpywnE`Y35bb=M2-lpO!>Wk$c-wNo{nH?JMi&bF$(mZ>B6pMp4u6hB*`dzB_LM%qfl<q|3Yfg&^2w?x8{q7dkUM1W^F>NF)P)B%V91PECx%@|`BW=v~>16g_Che%~vKzYXj&nkqlcB1{6sy0Q>BiAWUdIt%@Q?=@Hy`aN@H*Yuq&x~tgm+*BbQ8s=Oaqf`9EQE#Ff^+8dLBW}<g~*g!jMsxzlvL^BKxyF@p0s)@o26ufGGMqm$e_!HS{^!3Njd5k6c9_0#`y`2v4k5gIt)h#7MR_;(Dr{z8uRu@N*WbRfdN91(4TtCR5u(iAyU$1vM#L@whMYr=9cKyW8%I8g009YoK6#fX{=Bqqt{>rC}Wi*kd}{Ry+q=5U-quyRZL8RbHA%<a2ciu<%5Npzkk;Hz!gaqJ;B8C8-0g;1&^Y@H=|@1UU>G$%#U1BRyH_%CCE&@jpj3fY`|c|unxX*IyMpcYafny7nRPkBXQq<%f^^ERYb9-AYTL%5{#6m7PpC?(mJl=oq}WnOJi5iAvN^<5U&o@iqyE|LrPP!gPvJ3ibjR?LTgKDAzUXq$`-*>&|x`@Sn*oj=+(m0jG%|N|B#RQWW)-Gd}X&%3yk{SzzE3Sb<ZH(W#EJOsgU&TC4Zu&7V<fc^6w*SwOZUiGl*qD`A9egOU^%A*m}i%beZ5nH*}s9M<yr}_GQovQcckWQyFl)^QJ#XKg_T5?l>cENLa8H;8YfuD%uGZJ|(<rc;_!3ZP%=5W{_N3EFfRp#wqUpA1NU8C=toLyne2}<jUL$`};hF7jAmgt+t_fk-&LQs8{S^YdL#$pGkr>Qd;8w6AV*h|26k{WQ>90n<!7qVg{ys;)K+5KG~%`Qy{fX1eY~aQ0+rp*F-t$^U`-0cPD6z3BbBXRO)Zh532fw{Dn?H0cwfiarjI}r+7tOI5*2_9?Okvj|zK8@Uw@dt3@`-xv9;X=<%@J@>^MJefy(xZB53GxAsi{!n*gF%UL3xFIptG@aV4=hW-uy<<ycL(W#AtotJ(rWFBXP<cy{kG?`(UZX^I>x*aB|Wjn|wswIe-#yS9_3bSm`60I$|!h-~X9s-Z5yHwNTR#*ES1D+<f=;XX^8g6kzJgX?;2&u~=fAO6I)A^-UQ2s|G0j~}pEsjhSWC+kf^+8)3cy8JaK@M={w2tW=z^vGtn6nO6<UvK`%xC!eP@aKEb(K$m06W2BX7or|U&laimDfbAzz2+SVDvvz!vLfF-L<OSAL-r{KYE`wuyh*S!KZc~b?J=HFJoxb04kM^ei!YdDF|C|WmiWtR=ie@kLy%A+a89R>nMn7AQlZK``3zl`)FruVQYAy_&-1~=M5n_aA3Kfq})Q0(tb4$HuY?tyO5`gFgB!?SY6jLoP-8wHX!|{?|)4k1cE}h{`cq$+!*Ez>&e|m|D%N+y^dCs`zkKKUt0ipi90Z?*k3ZhEAUh9K)EVGCmYK8(r_(nqQh7ptIiNCCs;|dCmIzIC0SPEi%DVb(lyj-eE#X^m4>=a+7Okdf{*|lvQ+*;j(R*tkLcCHq*)@+c5%JS8_OTsRT~FX_1ZCq1Ww98@87Y<(ARFvMyXIauHH|XOK0T1``_-rwCv{T@76yL4$T36${y<<#q#8YqVf9LfRRIjnuXQ_ZH6E8fm?#~FO6|KsP=63WMwzR8fFLtLh{Nt8;_^qs%(B+gj#I%$1+IY2rN%9zv$8r-2PBDhIPEJ@xN<{ey9n`qf>V@+LIML!#>x|LZc?gI^$`?lG&o6WfW~$0DH1<^kz_rfr1}pt8!Drvgz%Z9zYr`oZVsb$(Vk~;0&YBG{PG#5}%b;$c7xXf3mKGAd|LNI2D3ObDA67i!mYyQko~a8zZUXhy4;hye|t(9dtg<675HfQDRSmi7dw{8hhfF_N?%ddwTJ4sJ$v{O$k4@_fz6Oy0MkLkQ1J(-WSan3``9<mno)(5xL-0c?LCo#G)+YBVRlMrkNeXj@vq4iPlUeT7jEDtpxUcMWVI;A8+VEw}bZ~G;ZHp9Jf1(Hz`bJp{OQuQn!n|w41zZS@wf(nHZ(8uw<Z$=+%g`P@xfh0NAp(%5f4qaMdw_Kj+U5F`<IyCoVJ@7E?A8<ut8GP6Aa%wEkEn%<+}Pny|nDLohYuEKGzP-6SovmTJW~2yD*&txuI9j3mA~iZLBZXNvJC;wvhIk47Cu#-qDFQO+h1+CEskj080PnK1lRit?e0h)|)2cm1Bq&r_Kt4?|<)D}-jm<EJE%d{NOQuJPr*MJDmjUd;}8h&hHjQ>~SJ#i9y~fR<Q~LSqc~bFT(i8fEcRGpoXt5MBeIS-B+|x!_Ua=bz>ULE;of_(4f!1H^yM$3=ax`ce3NZ~J>qz}-$v(IsAjWJR`mS{LS)UZufh&^fG?fsn{d6qBTF;ksX(c_pX$lXtv`bn@Ke-1g6W9n-IeY;+I;Ouzva?UleW_c7p2Hdlpx#kVz1XSX6(<L-jSF#v?Q&rAc*g(}b%2mI1t9b)DvgwpefOsicvve|LjVEXJAhU6UB$qY?n^498*TOk~eF07#Imm(?9Jk7sSjdCVIwML`bTeHMaJf&8(SRMW;KHz*Bh}gl^5w{kBR!e6Nn19g?dZ~<tCbvfn*!+?Vc(rHRIgI(zrfHTUykuHy29Y)yA%T4&5l$dy%y%&9APl8{u+M=*p2EVKtmI?FN)0$13JnNhHo1zb$u2FH_&N=PjAK*I@~j`r!j>auJWi^KLyKJ0$od+9XpriXoYfL^8tfGHcm}eH$3>D3)52b|iqKJaX))&inUJlJ&xK$e8vKVP1o>p+x_>iLsmRZA0Lf&emyek^LlJ%{5QthsaX~*VM9St$wqIR0Qte*lx-DLCUOU0pel5w?h{<KaF!EGy)Wb|jDn_bZxIhn#7s9OslnTz`*O}3>VM3k?;OyR!@HR<;B)#ol<DrPvMou{d`FCpU!!_~19&K;e5v=|IcKVnF6kP*(UZ0&ON8**VrxINnY(*!&>;i<hcr`5t>c}KZPFdI<&5HDdqM}(UR|HvRa1T?SVD&84Yy=B$Z=6~6OVx|_hlU0i<7xE5CtFNi746AD!^DPy!2VAqNHz($1SQ!J@z~e`=1PDfVROAX8Q+kBf&y@S{0nCt#G^tDNi`GpgIIpGiIlV$qF+C1MFd!j1EW{w#6syr7O;h;=mWStJa*zD2}mAym=C7PF5r|nT85F#MXeC^VuUj)`nM**!3pmZ^SOc!(Azg)o37ZCB*yX=EQTeObo2@AW6_K?s+F10DoN#+#@S#Li6^oxhgPT7P#D3UEVq<`F>FLfq;MFYu&pu@%w8VZUE2jx7z^d_X<?vH&tH)TiPLrp4p)uS>xs+pL|Y{WfpMmrJF&l@Pp2@zaxes<QvInc<pks$Lg^LUfRSXBmI=D@Zd1a1V~X)J;0y(uRWRtGa}vM4ZoumQuFCcd&UPoR1s0eNO&p)Mj|-igba{D@XPb1n9oiRBxZ;r3F*Yr9!qWl|m^yT`vC7)aF~rXkT-L{ZLO=e|*(GL@V1fp)XV~s;<tVh3<FHMa83P8*u!Q#3D}7TURFvLG#V5c7_)fst`t1~LF|QdT25f$+id%MFbdf$_1yu$?&Hkh@&{{o296dcOd7mPeQvIKfKL?U-j~<m~XclF+-X5OhDcZ$I4bG+CeN*Vm1U8A%FoUUMhyCcAtmrv$4BpPi%L<#|lk!w6hsNRb>^Uhtp-4Swd_WcuA1K11V+YWV>@No=s~$~o@0Qf9Mih*q@Q!E8v<(rD4YoLY<ONu8`ptNZ6#g|_0)ac-Rq9Q%$}do$^IDq)>2Ls?djAC4hQ5?mVdQ<bReuY|7mWG@1%iCJn3PH9NG<KPw<XRiqrElz*$MkbO8CaU&K8@Z+akLnNFlU+)63&F^hn?d84vUiAaPG57gcHZO*Kc77wV~>FBa-*+JhyLT|j1D()%x**Ro{Wal1534AG(sJ9@L?A<NZ?0Q!bA<Z?VEH#IT;4O}}sDp&8vudZ<)MN};mSti($w%D>fo#QeWQPOzI58tbglUXsVR!`tIw+g)3RX}&&g&?e8grF%k%pl}?o7M45!J4_;>;MY%?pj$%3U)v{05PSS>*1xsbX*$sODp!51PcY#iMs~6pFCjhr%{&dk8ZNX{kT~zMrzy;A$hm0SGOOBr2#7OR*d)u+#kfFk<6}?F(>lP0{_lE`i$9=m&kiMoOr@6V=DTTYC?K)tHBX&2}V#2_v&rIRe5IG5>2pAad&H!p(M=MAG43#`(p9DLv>axM@%f_7bvu=tPn|yzF@~kX;Ieo)u3{(k4`hVF%Wd+6rqM%aTp{OAW;#y(<@8dTZJj3ZJ7MA+0%L6xF&-9*D@2*z<S$%=ln!gr2^*Y-vH%6ccONBuSTXoLHLu)Q+tsPO<5Ng?PozxWb(dAp0$r!{?N^c8Z|G&bSXdMQpVl_!#`CUvn$?OwVIYEO<R9SDs4{@f~grQ#&SzH=Aip_8NbENXN_v_j(Fr~$KE`z;;lZjOH5V{|8UXq1S#YrWrozo;*}mz_{l2aT~q1dAKv>g!&TdgOjUlSaTd6J>w-7bA`x|dbO?8^yN}V`hNrz)lw=9fU(11y^@F5)5R{3kUFDy<{PooQc30i5WEH&7^0lGf1Xg&G+i<Zrqd*KZ1&_x!{u?TTuP@=iQ60<NUxp^O{FPa@Ae4afJ3JayhG9m~h$#7|j=*m-E_{6ZGv^z=k0JSs#DQ#=woNjy_!t1tscotbFjfZDbYMX6X7Y9J>R3+oqjf1DRytr$<gRrgj(HvNnPxZp%!2k}nL4cvNFw_zlhn7QD{re7{fWfPt$N_tsl<Ba0<+VAS}4hxQ9GMCI6_>#?-Hd}<7(0>EAfn~hP)8_GqTmJf`nXjHAr%goAH<>u5{i(k?3lht43djUrzqJL)@jo|Kj63gCK9lf4fhew-qC8FC|D^plVo2ni0$XG^QNE^3lZr!G+0+S#q+7EDs**pOW5pa)y)jO9<HjD|}`cbsJtcp}vPH4FbBjy6regkb06$WaGjmOS0Rob+%(kT7oT{>i}V3l)J*jhiXxl{T%iPg3j`u>Jk;BoY)g^C5Ata(;kKGCX6#lA3q{4303t=-UjLjj#u^l{miWzNFfU0VzOM=upuWtfqEl_fPS)6P+5dMZgDIWIy<q`dY5@=GzP7=pNEz|=Y63vMx~)V2lByWPppEWkFJD(cYLuO3T!*)=F~yAqu<*&$^kZE8cmQ@uIK=7E+|I5_LDZ325t>DETTz(0$lS+ZPr4e8<F@TdipC`kx*Wpm4Av?fk`9%W3OS8=<B)P6{LVdX<zbl@s5NDGu*)*tynU{FRdQcQB%)M7mPWpUcz+l&Hco1z;HY*5I}&r)*pgRVyD-)FbdaK2$0#2XBR-eCvr#=H}oz|)2w+!V+ig)+B(@N3(-z}R(qbZm_hw7+wzD2z<jvS;lh$(*>NT8?D$Xo7xLhyX}`1~8k>|wI*jT`p9`#M;R3<<t7I6!=F@=TF7j%1+{<kgu>1~CN_?pq2>RJm)sFsoiU)9xIhd%vxt;{VbcK%D<Rhd^)izfAC^Y(kNP7I^UbgYro++e%l_Ys(r3q%MU4BHe3MR^tIyn?49sV4d35Fb?USVG6NIc2zyf+U5IS@OsGyK)2VZjgedSCcLH>_^Z7|`=@oZZoJE;$`x4)W#lw6(g&L<;Nl>iE`{qh$Ae`KU1(?7EpJR)88z`ATIR$zG<u<^`gijsOgVntTP!9GfFhI6YCVYUc*ySH?`S>r??dsEOd~Hqiv4pZWG~gK31N3D}+tACpZ!YB~g2l_hFpb!8j7n$M6V$(FA&L_g)#%WuxzAWd|H7|=*_WLu*re3{!=tdv95V;jMz>MP;5EDQVf5-7y|)bD>kYyoS!EqshPo)YfYJ>HbbWe76>cs-%O!+$*{J~_`Qy37L7RS|dW>y(?O|94uE6kdJ8!;=f!#z2I>TbX~gPcv%Wo2k*dxARb&Fw^7zQJoq?)Fj%xjDg}Q?ghu44Xmuyyr<kY)N&+|8blPZY<asVds2aZ-tws@B;#R^=HQ*q{!KE9PQ?5Ji~)-JW3KD4<3UkZbCcS*D<f2$%Y+6O&rvQ(wkwSJ(ucqRgEMus`F>o*);LB~?Sh^2`Yh+IU_=fUlePYK)_T8YosMSxl-U7Z(JTuRRHl}mpQ5#Rd$#gIY7c$lwbu(mS8_x*t%0u8_&{^MHZTIy$S09ApG+}wxr$g&n;@KZzh>habnGkW=QvW};HWl2W#Mzos!sXIIi#E!Q-3;|9^@^i>kqb%HDfM>QOWi-CNoq;(ZW4HpT<229=^y9`0gIlwxj-H%k*w&zx1i81xM|nZ!YepRcck*EE1gj1O=R61@&-GHvyNeilicYN%e1RXtry7L64&iNjeHM!pw%yHdmbhi()i0OqIdpV5+1odI2V7ekM~bGu34V!A%Epj{<i8b}~zaR`3iv_-9(9MUxZ99+H#6Xb1=<#RFsICyY=}i2$?Yo`gx)47{y*1=Z6T6)k-)l<0$K&lnNcI##MG_0lP?+rQIKK#R*ztffGhErL!FgrBgf)k<u!Shpq(9a4;Mx3dNE_538ltQ3>Edvqk!WaO1qLuz2LD4#u1lK}k60+Lty^?@m2#Ki4leT%md3S0jWw@!0n)G|4NWX1ZB{BW2xoFO^uxYUlGXwJ?7B>LCQo{r1<F;5`HfQ&ydRw}4|xJ+2==*nq|;E{H<>mw3}#ox#DG<*UTe5shCmjp(Fv&PX>ozAiG2iJpmVwFkk*0Hr1BCT%h$+U@<zRL^Yg)cd=o>%3+Hvg1TFTB(rUQ8RG61=1VaWAMA+l?LcnFeH#hN@fRyZh!G%fSYC+5!(l%I$y^u#3tmrx<xLKm<`<t>v)$@?em(*F5u@0ZR+yefgF?aQu0c{|hkpgx&FCdWZz*0^=DX(E=zfVFi(bi{waV35H8#4CRXs^R$tvz(Ar5Kqd@~sTrG^#Ja+Q0ua(n5)%a?)Sp8!tA5BGXo0r))AmL+3crjt{sG``A{51e`A_{1IWl<QePVVICT`K(!$j;m;T4EDtV?jU_=g6LUbr~J?g7xM6BUWuVM{V4WcXl!6~#CZtYRBUI(k#w2o5ZhI)OGWAl`!|5!Y5T5vSN{{x+WEs8ha|t07aiEj67#6Mda3L=)$9)2Wu^1p9*)qQ`#siqD@Q4?E;G(UyEmsPeW|`#h^36rM2w?AhhddJ{_yS>i%?X+8TuI$etes-Oi0R0}7{fK&yp>$_Vw%yJ_DDW8a~Kf4|D1U_+7u@QzC_p3KK{E=9>%CMzHs13+axSLVdQsXgx=dIjzy;`O5%UjB`K>2<990~dt=8v=rcT_(-)qXoBR#u~3Y5tE+7~1FQQF6bz-Ypt(`<(@~&X%qq8xeXJg@<BkYl%3y6<GBzCQ^JMLp)l$h8no8Wd0wWdTqsA7%;UpJwBdiA8@16pO_P3U5Ymi%`^}rOAlJ2h^FBcU4M4Qkb<9S&<x2^6flnk_j*2|QdoCTsK6@w6Q8xJ)LCsI;cA!1FI2#OYE(lqN1s_c`WS{KH;&)=n~l&cEo3D8oqY%97Q#4Y!v4jT+9&oK<UnmXkSldj7AI)%@2QT<B?7)D&2okkSmfS^GOHdgF+QcgM+4{+GCX9pJnII*$~~KWfTcDOAk~?~x+fhKQajIXTHu6qk81KxKy{$i{`T*F0v86)&hY`Fh;wzUI29au`v6(+TL2O5wHIgek1-TdFPdO{?}17`2aGUBE{n;|2j$GI-Wl!f_IwD>3zm_~vNYkCCT5$7$fw47jk&*#{`UP7!#rBitncHf9z?i28GR?y0GdjY?)BP~4Xro!opAoo9as7j3EeZ%P<=;0=!6knv+n3YAUcfUxw|muq`s=k@ya#~BaO*XpgtV>r`kGwY}SS&6qt}DpfktRHPqgK&@T!DA)O4sFFTtnu*%7Og3cCyKq5?;4KeiH+j3>9ur1J)C}GM9K{xJ^6LGYtNkCh*Q)&R%l%38$Xc;q5@AutRZG)^|tN&OUDqG$V`7L=f8U1OKa)xZ(jwuV(Pf$y0y&vb=3F8f(!)oL0?xbFzG+f;{uTzbM(U;dAe?wk5EgOsj1rka#Wrz-IC5GJ#>XRG_g>NIu?rmFNjZGzU{kj5lN*|8>Zytfq)y-236PSw(v%Z<uEeiy6FL+<o*jg=E`swZt-ZwxHC437?f82xo=jV}L9rxEAmw!|C#-=Os4N#9ARI|-;^15w;N;af{0CVR#td<>tpu429-6)Vm-ZfDnYWA+t&>V?*sGf@0anC}Q=<m)Vq8k1zBIUdwctCoKCS$dRlMBF8(!~}KNjx5IaqBuHZx7`aA~FFLD!5xF6%nG@&&Oq$>PnA>Y{d-C8%Ig^mS7~Fw>3Bb?qR0U+gohbNvi&>lSiU9?1{mA^5Zz!<eAR9@99<Js`KEW<w;30jK#|()G*lkyo7r@Qx@v?ei+Q%8udREri3I`h2w|ozrPEYgDzW3A<ZNSSvkc^jxDW!fHx_4ncv<^>pf)FpvNe7`pVl56mYh`o{2>d7o((sxauh^L(?Bj_)-5Ri>4rueG1%i4M81Xr94+d$w9L<!zw1U(W7?v3sjEe9y*aw8p5JhZJ<^xF(cL-6!R>b;)am*_fDtZLib}&%<4K$jIE}@B7i!3{0)>x8#xv<hj(Ttb90Jm#P>})nb^4j7Emmlp9>wZyTJ0RdaBp{Wg-lcu&oQ1>kF2>K)a}f0&7=K^|=AjsjsTHs|)^f=*pom4<bSyIFvXo_QXe*t^Ryj$mn7+%&(s;-QOaZ7TxhqUQkN_1KjH`WG17PeJhERB!7Qb#B7Pvd5MAH<^t^{PEouks%iT;HEFX;72J{p^^}wFa=EoWD}P>NwDa<=kTBC@QYOp7NtiuK=Eb6iVNs{{<%4CzOyaMlC>>$L7O0+^l4y&61}ht)0u4@GDnnyi3Tpxnex-PDtO=!M@qOeeUQ%TTEAX&w;0=&*_UjSxHNO$m%*e~FEE%7JPsC^B=mW`iSH{}7R^j=;^q69;rC-xFp-%=d3G8#e#vj{$KRKg#CJr{k1`5x9G|^bhDERGu>JnwBl~7q}`4Z>@ivBtnXTJ^bCbVqjF=4Md-x1Q<KF0ab&7m5T9MK>(pg4PZV%a5z%KlTEUSPW`)7U-~*DO8#=~;U@MiO$mFTVm3gMQhmGODUPe%YacxF#WWIx{L2h?)`eiJVt@k8doXU<JsW&DP@1w5M3;P^oZ|&kRW(6L9`HSLBwDe|<g#JqW?aU%I2cp0LD{GdU5swa<RFX8p&ntBUZy528>63u+3|LxcY^MR13I7hn%&>CCIL|M}5f)Lt+$lqV}xprCp5chVyO$)0{eLbs<!c@z5|jEdF|t7|1-``G84E8_tANfXg98)br9t!C-9(jR33sD5DoRVn&25zX#UmrNzCCJ(GAdDZ|X{FoD}G-@Nh?Hc-+syfQcisxpfp*9a#A?4S}qA+RD0HL&w(FfLNKjV;2$j&Us_E(m!CZlQqF3yNG#^5vU5}cEB1>Xb~L7P??t3#95C|GOugAB;R*9Rgl(57J+#)i>@YkQ-%D9-Np=XIbWTdXw}hWb%yHbyxlKTtI8d_9N7k9=0jRlL?bpy;5pZVu{gS}_UnY%vCfRcp2?8#aaWj@8h$)Z7}VJOKYFV9e#^bitTECyf(L8{I~^$47#-T+5KC!uxuSsx6@_4lvsks}6r9lx7h}Zu-QN>9&9qB+cvm4Q-E*#UT=TM7_U+50>$>hkY`T4F+|<+4<Q+t|>NhV{=ZHr=oL0(!@EayoeNWlL1)LJ;(QZT_3B9`)~M?wI$AwiC(~6dq`4@LCQMcz_il%8&HgiGa(x3VYz<vm5yjs!@wy6SxDBZX~~CNc`yl#k+Qtc@pv{?0WxZ5k9%Zo0xm^0@C%NP8MPR(?@+pqAW5TV=DJseyGOhuHbyA=(Tm<*dJFW#n0GYZMiYjZl34R>v6wcY?d7chZR`~(Xa{ZcbEKO2unEq(XYU>?-80TiHluSq#P_A4mZ<Mym_d&S_jSsow?j4HeWDco0Ce#BGBNxENz6F!?Vr>XWqLkbC4OT=kr)w4ZhDilM*xQqYWeQacF_2@nL(Gi8kQtC%x!>`ichx9AH54n6Hw*C8qE%U>YI#3+}^Y>d8mS=JH>xWY-ayOe!2<?_H}aC>rsFNI#)1jSL_U<<!4~>P5dB>gpdA!K!SsOjks@7dKBcS@Bx{6oc~+_ZPSv4k-EGg_C}qf2#~sR)X4{G48pRob}`*{1pwE6Ni=gV0);~zlPN$=IjsfQENF$O9YgP0;^BkoL_JD3$H2Qgh)Mfwgep;m|40y%C%C4q3X-MxV9JJ2Yz`K6$5oa`>JY2FCuNYe?2ybzu0dXwMOAyZRzj9coAu)`M_YNKM<@C;n}J1Sg(kNuP(Czt&8cU*l3kadAr#vilVu$#HZs`1;0RydV;@hhPm$$b`62Kjce)ydS%8Sr6ym6P7h+|9Zg$9W4fdMJ9si9o*e&GDD`IV3NL>x^<Zw813%-JKWJp$&akQA>RAnuR{EQmPlFnxuxwMo`sx=0iEa-h`BkRjnsO*NZrc=Hm`9qhoJ#q{wQU(`0ox{NIB&8K^=8i72;#@Mm@HMrDLg1>2!`glaM%gLNf+Cl-ppW?z)oksAnp>7^jNn!k?t5nCbpBcU#5)m)aR_qE<?rveo@o%a@)7S7{SQ12%5-w`KK_Snb7?-%y?v6TqnD=qgup@JUT1V8ub`sdw62H^me+(L3TWav^VN#PW~QnE7(%Q%ePI%v@xo!RB2CYt04^YpOAX;uC4ib(immIjL}15xqeUbo$@dx?Cu$cSC=C%XqEybpVHrUopOGGJAReWO^~mO7Y9yr&J<h^-ZOPu{hg1B$FPeL}XWf%bcrHXC*0TlACV&orryv+J2xzVOVKe{Xp5$h_mL-ymjwBkosez}BYEAf9tLfzRoQ=?VkeeP<v@s=zTX=d75l6w>97y~H(0e$5TuMj^r1l+>i;uYtAFP>-zOXiF{QfiTK)v_3mz(jvHNhx;+);;wT`hO<VNT153+zNNeAuY^XegBQ0$%>+7<lNd+IW<}YUmawIfd3_XpPF<xnV0}r}M%?$-<R*mR|9OV0r~1rxWy4ULoN0H!=Y2^wNf0{*Mhjt#}N~{fl}HHvR<pBkezZ)w(pgY&I+e3kbi{NdH-eTF{ofDcW0on<ojEQ`8KdOvrxDec1hIuji3(6CQqGFGAo$$TOjDz)({5)h1F>RR`SNr0*NyU+t|jD}1}(KOWUldOHy7B**)1?lqaY++#l;^x(<fQdH)`aEGS!OD-8{0^Jq3jXe@Y^iQl(vx;RZjngabxS-Nm6JmE6{DpvUe0Wd}S*)q&=OU0~!UF-Kk1H7y^Sai`sj9vvqCy}9(K@g1e?Z&)S}z3@G`w%)4N|Scjf|$BgSA=HvGQpkPlimmv>bQ`XLkkWHg&%SwKA~r!z?}r>pWtpDNa+g<Ixc+cp?N{L373D%#npiM_=eJL}Ev_^ZE4-sJ<MF4WN)nv@<v(dh9N$PM>0)8#*Zcq{nt%TRbIi!Z<zwB1kj02gd1TP!ycyq-aiNtDc$zf2fil7#|%3yTB?dmnTG<8uQ7c2=r@brAxbKdzs|Ej)OBITug~dPv}0e<E;RK*a34RkD0$1<QYeIc~+t`JbE>4v{hZ}Xz{k#j=caW77*44Nz{Ny`hC1XMjo;P<}&`r3%ZgM27RAtQlkLg>}X21Dd@i+kE(=bI}ejAa*Vbe##H}usy7nWc+y;wUwS731=1Em`=x<^8P%(u7>wh)mHvRw($)T`9YKx)6Hp~LUUZz*461nM^P2+9DX!OmXb@?IaI;+WmI>g63do$4IcuT{QL%WKVGyhS@3c#vkq}2tK<Lp(p|45xIIpKn9w<6|R1pa?EF`W=JjI%;?#dS9;oW__vGM2SY!)sI@j@&_trc@tF4qvbX=(zHL<nD1voOT^@UnK|;lN<iZId<uI3_|9@9Qmp0gsnO45Ft?RY_c>*Gon5*M&*oin8fA9CY3hV`Kv|W~egW_)5^8K_<B=y>0cvx8<W&QMax~jcd)u8xVq?`AZRbDo8VW&OrvdU;m%C04gInThVmA5w&$UJbR+pUS3%?D8II)i%?C^XXMHUWkoL;qtz5H7|AY-=zdiVCVi^L8ug;)g6i2Mn*Uic_(F>Ow8GuoUs)o%0Qw-74^F`Q|3Z;|7$O*G3(6D8y&FNV)mCa<POd{vW@PU{XMSDbg|GAZiL|bzh3}i;hKL)S^l->{)Gwnh|2ELNiX~)?s6-5KBvUUUGk^X5!z3)OP{u=kJ%m^d!1}nL(WMTybOwe(hJ0>A7jygFPyCV@@ROXBCdL$6Bs1p!VupYJ(wE08k(Q*2wXI3dd9a*4EW+4b;_4*AdXY7qnvG%4k^?}r4S_jkF2Vwlo7puw)KlUq;4g47bqqFhE+NAtJOpGk>_DA32~*w&#yRYU{Buq_h*Ss1h1trGZ6N!Hm04vV_I%1sO|FuYG)k)kUj8u=&^qYU0#@-rFJY_bh%v|38wM}YCx#f<=+03kCHk^Xg=)nSldunrcG5zl*xRfijimkxba7R`tda4uWN8$Hy4dM&aZS49kIe4dV&ImR0l`_-B%JXYA-Hw)vq7y9*Ee|wZS@nQkSB@fI(l+PTq3HSb4!J9MtFnN*U+c8yK6i74v$B6nKQhAMj(Yi(?(rwA<dQap!W@2j^wkiahk^|v2it%QJx`EzsD;qZO1ZDt^j~si+i&_qt9~p>Is(H3l|ut=A=9>>X$C&8X2Ib{mNB`W<eO@X#WA6NA&D1ctF*{JJ#DwL2pmsa6e4rx-~Z;$fY!X>~G~<;f!k7&Cq_ht1Tf6+>fDnx#>%;Lc+7m0!&fg^uS3%7|7VbA+ymR^f#KGU7q|b#Xvl`CzagEQ*~2Vq|fkzo!3H7jkrqt@J=m@XFM+$`e^YsI8T-(k_H)o3bDXHAsBDQtoeZ44k{auEl=?2<y&>~M%eAz2+aTA?jkU|PJ|hH98NKgrz{l+t;xSpBoL}YQ4HIKe7$nofk^c+^NIZqtYl=Q=Ec=_kr+0A2Z<T~D!6oAophDBgyt*sU7$J{_Ef3-7U*OI|AHrHIqS~~Cn~h8F~#Gy1uTl=jZ+(gq{6ZPWh<>_Qh%!fPcEvMMSP6@3gQvoXVUJlvAkOHHyHL%o!$l$@mTBv>SfK_Z|s7`c*B?8P~iKDp-rWk@^Q|Yi|`4t!ApB2G(~>8dwB+*q4ULO33SGC34|9E8{a}^xm?L5Z$%<8a!=&^&51j$I&~2hgwA`{V0b5v8KR9~G`iI+>fchK*LEOG>wJ%U{|3K~a;WG+Q_zl}rkl5UY6D)OlkiJ=O^^ja28k!;PoKC{6;@W%puok!$NKRkyXJ5F<Wpy}weNPu+vwEQdn%{g4Hf`Ri|+$dYWMteU_0GyuIX3uzsohER$@LkPY--yWNpzsit7}v`Xd1esuO8YC$Bf#w?L`?6TUGlr@*XS!k7h~F?2!k#RGS2U6}tN91U`T#q03^w}Pa1u{l8G)qkfne>ohpeEADvksWp556{Sq5&1`2W6v`$?HGg%sV0-;R>Mt;Rq4w*v3))T8;ur3mRQKO3EMb|GfdW#c{bj6jeZXm4%bbPuPM@$r}&I$!r=gZ*<UlAle>A|5|(@y?z;4S>V|OF_{pxOZKuo)y;>OVIwyu{g&$Vq1<qN&wpPlp)><hAL4q>L3gF)2&MqcI%-ab1B31&VZ9J)Y<LfnAv?TWJeJ#xW@UsLs%3V;-N>IbI{StBl57iBAoAh_ws`!EoTWw@z{sJ4vp@qKP0c8%CJvzY4(~p8rjMZL^l=}4&H_LO{vD;QX$X$hi7l!n!V7W%kF+CVUMGvlB5!4D-8upT3GI%XF?v-S}qlN?HG6XsXk`_HG`-3mKz^zl*d!>mkW~7cTvV)+%0?3B_FEhoJBu)d!5!2i4`O5>Fz?@0x<`x0J>Wx=B<}=Rc+jtY2vjL9X*MBP|<WM-(7G5C@jmn@GuLkfRKW*qgjChXFra3zm0Y8*&)(woJmR16E^mlUNj_B>^5uQBmOSXJG7yZGl22qxIL%v0pcxdn#%PX|88>MHNq5WW;EtD*Du^l~PPp4{QgSl8+vK*@N>iDLQg4k=XkDk?pwYqdSea<<mp~(#^2|n$0hAR8^RxVE7vU+_7H9sbgxYz5pQzG)mPaT8#r)d$88K|!xzQ2M6-5%3za?DSGrnA|QN@RoN8^#C--Z@+#9Fa_ED(M#-1t&yuB)y(`nGLXU@CTmWlMlc`Khw?@5cEQ!dCo6`#nsI<+h_pLkzdNqf$zb1%uYZuTHq1A@+DzzK)9^i?h3bioN0sk<tA061gykUQVIdVIrAwDUjQ}$mILwdi9k3VJmFbD9VMyvPDgCu-L_}DgiHInjSHYF7;AScfJm^nbltL#0N2sQ8NQY;)_HPinc6O=SR3e!{a|6YU7IvN8nuy=W+|=LVpedCoOg0H8p(s%`m<*z&tP=mIpo7M5{`Thc=oC+dlBe%wr|23up+A7>hFeNh#rQSwr<`KPV0S-aRUk-MeaYKC6J~Jk($x)3hc|Q+T0bCJ%_T{{^?;q!I4spM6=QQ${yS}TmT%Yp1bZ60oPGimFh^>R%O_Sj#0d`2C7eZvqk6g5E%9SHkpFm#kAFvJ<a`1B#^Osx?!;ef@FN}%d`tKv6XK<o_LWU)RSsH|Ecv*bMy+>3N8lW<c?_r!O)fvg81ffd(cPDkn54NMN_QpQZK0(j(|}TZ`5umuw~>@2-cyKLi-kn1N0((M9)=GK5K#U8v?UkcaXK-x`sD9EeHmrkcXfLRn(Lp7%XSh``oaaIRDQnVDXWr$6QWlZVfJp8HFAwA0nICki#V8{5O3JK?w7dIFuEfe2OXs!AUw>LQz&EEO5F=AiptJld^No*mO=df$9})#jAUk^2Lqj4o?E|M2n)zc8UZ7Z&?jdDhL!zQsPL4#9r)PXX1!d6(GyIwh*p$=pt*GI;EQu*+?<Z-5~NJg)CbUt`-*k_AX(ELV?%>T|7l5$nA$<%>FdWA!upZUYL_|ur|y@QAJP6vfWP*tZLZFz9c1^l#d5ABc1srdsd8gSydR0h4J0D3H$6H-CO?Al(EwueNKO?*?0BRq_hfvi-7%Ra*Tgt90rOsu>7_Oxj;aw58S=QASql@>gcLxl1JK}3ET~0IfjcIPa9PjL`eXtZ<r=mir#1BrtqkPaK=ixN{Rsr2ybYQ+Ccc#30*<Z2K>;*%<bp@c;-Z*JM3&7YHWC#Rz-tX|5|(+F*@(r6W}?5oU4WmUO@Zfc4UdwwX=WnAO@q)b2pZ5;PXYHrrJtJm3+M72uBm&@)K*6R3maPB;ckH>v7kOw7g^JqDsznj4$fqu3EDTevKtf1Ui#wc~AiLVeSp+(ZB?^iq1L>IlqOIEg$3Iu#U~Fh^WC8pzR9q>!((sKr%#s9OLbg0JXO=%8hvU*|5^>j>cPoxv>eUL?43!iL6(gwZf#eLIXm`!(?XGpK0-IIFq`Ad5oTX<`x!XuX0M;EENt1KeeJJjmMT$1kutEZ!-m046VMoyPFSu$-yr%m0u8)4x6ZBFLvgGd1a1@i?7_$WCuM@25@sqqUx4@W?g_7$6j3wPdVYHCSF<vZxK{fLb$}*=FHjaSE0DGYm^JdkRS2|TxAu#<J6Tp{D%ovVd&b1QKpW{rLkZa6NtpRAfS<%#~x*Ig8Yklj)P1ySUhY=0m0NOwObXSyr4WFz#SlWUUVew>Q7#=RPcH>X=Sjkocg3V$xW-}=g(+m4zEsNJJHl5rL|g<TW-05u|!z5ayJ29Bh%ja{2{q+`8o?a9N}yLggy+Z)YXXC(_Giwit-F7ye86fDJg3hj|kI&q*&pa%nKV>;^dlY9F(j?t=G!6;h2lF?S|d|8rc)^*t{YYnDYS5#((DhstuNkB;H*peC6!pAy&?iLLU|&-u}E-$3+2o4#m78(@QWOVtO7vw_)s5rv6g*veZj?Y|CpStN0;Gt}}A&37|_=JfPP?Et-{3<J^XJla$-*S@Tw+pW0_VvoQLrE(;FGB@*`*;ZwL3=7uNxB!W=XXrj!c;>Lr4?MQpfevj+7eOAm56x8_59#&IEwhpOaGr3TQRc+%N5<CVMapE}U3%PQ_fp24}x0jmBwzL!!D$ra&EDlBDu!Xu|Miir>W9O<CuHj6^_T$HzRP3xT7a8}ZSubTBAtilt`%8vJLi(3&FheJkU%P;oAmbuHAW&LjhJInSBFn91FUEBX+C?-e4Ot#1(dwH!!_~prEXeRN)ck&z1k9te=y1w8x2#l0PV!b?nlcc}!%a;8T3EohApFr>+&C*747COC&G^Vz$>JeeAEGk)215o7x7f@)Ej5=DWz|Ek)=I+Q*PH44pTcd=XNb#0sF<P@K0v6{L8)wIg@Zu6*5;_~Q)WHC;_k{L4D8|5+2xIzt|E3X+%{41J4|bv`A@iq#oPT=B_gLdE@-1Hg@vnE2c500(T+{#SdJ0VE>kl#JHrFF%Y3*Tx;Er7mD_77)~;p`iyG3+;v(ux6h_C1w0(m&Y1uMU^7zpyjRhmMe#Jf-&#W}N`rFd|Mc>g<EbJ~uXgy+%t$Bg*XM!Vp_|D~QboCwtLSffv1&4@l{K`~pt1=FHW4(P_^l;6+vVrTz{X4t(^28_as}Kt3@R_~DCL|%&3U<iXfcANL)<dlHLWc4|eCeTs53w8lX+xzC)JEVWpf1S%q_2eeRX4jq9*up$;Xy<_lZSW^B{P@&kAt<b=9)ZrAfX%sQJ5fC<x7JZqDhdrYPQ}{fH7dJwm7%iys>h!3h$EbA{#v-P@VP|c~yeZu+V`%RlVSj;GdXeBtHdd^LWwaTZeEbTj6AIFGKd4^LOr!;10g!$0)@I^>@M)!WE?*I5&X`Tm6zCJGJ8QB;h?cJpfmT2{j1ZvWR;ssq7C9lVTGeH#`@2V=ku4e1X109Lrx<4G*GVS&(ZXq%Tzx>hc=Tq(BJ;S>tAE2g3<r{k{F%4Vm~^w&8c?MUb6CAL@l~tD~<M+NNymZy2@0?_R4YiYtLFun*}(Nr{ox={ATHbTGq$p}yOJ4JoUJYNpBDTM>PV50?oFo@)eo-zSF4{_llCz@1GcbjR09`NV)^bl+=8ShM@BxYY+&RlUMC2n^qFeQaq&On@v5OyDKHjlfAa4EA;ad*Z?pg1tOC<+u(&C}wcAB#=yYgjk0xGK<C|S0B<xPbwEiR^_FPE8~E_hX__|{PJ%c(XX)vu5>5N9BJH-C3QbsWB7sBPQuH0{HltEpMMMvu~u%Z+~+zBngF<4ToAY3aIAYn9D_;b55vo(G${GJ;k$w{;ZYy0Np2h?<<lxMdVg4R57Qfi*bJ}?o6ZJT@03VF@@=N4Z@o=ctKJ7o@fR(EE4tb>{|9b^z#3=O%MhTK4cshoI6hjK`a6&N!HjT|XD$b1@$m82-qOk;)s`Zg8`sVf8x&PaMVxMh5WVVy_32tXM%nP0o2woRa(HsU_HJF9-Voe8i|wqUC2f^J7$dZ#_Jwa8_895fX1r*`5i*Vh4HqCi-k$S@`F|`?;5EBf1J()I2V@hJ<x=~E+`F^Qm|W<mzG)v8wmy5!$W5uoHgOkgWo_|3)Za*ZSBexN;B@WK6uj&>dmx291r1%QJ9;(VLEd)je<=Mi%EnZ>JK(JdKW6c3NUw$~1dX5`wb(ZmR`UAmfTt`+4yFpe5$%}H-BpzmYMuaZL3XwxJ+v2d;d#ucxRE|)LcvMBIBrXSuLcAsDC?uBrXRYVTzY){mu1A-pNvopuwro%=@ImV7du{f2fK#TYw7X?p}_B>`E@o|G@$yhC@2U7!D@H^+!uoumA#3$#cP@+lRnm`LlpVrD^qfZt6c$?K{BU$wk2GDZ%`9Q-VLobyMvD<vM6G=k-3c@yqKgEr5?_jR1d@F=6=DITQSd8G~lxHIG4KjedKJZc>Uj#7%2`ds<CuH?^ak^h78fm|2oHlqMy8(9UqBRnuecjz(PfE3r6dg{B0_^TwKS&Nngd7O+0<jF(jng5I9dAp|_U+K1Y!1b`v{oQ(RNM$5QA`aJxAPu3AixY;~ihK-(?|AEKT-)chNF3p-b>MP?0-%bPV;Tv^G5^t|?XGDK1f?FIY6g9*7OpY{HCZ4|0Ih%&dK8&qcnp6%kFo0VH0<I-7Z4@8o5=L?o$M!WNaG}D0)sBS|XUWWr;>&{-Ojq?aZ#n3~EL+_$9y>N@aC%i&P9a4j;wpY-vb4u<Mx^zXrfP0`zt>5KuK;h7M({VLXp4k*DQZXL;r6J~@rMj`cko7l1TQG9Qe5VMb`;%n~hFy$OQn9MC^D(t4pUYy^ToWTSl3my^r51~=*p6D;;Uil&w$R0|*Ev>P7-?9Zt%qh8QH$8}wbc4v4B)Pon&F@}+8Sf=fWGG`XT4%CjHn~DUcHaHK%nG9n@t-BF@0d2-*1TZt~BMCh5>}tbETqMn7KnKS({_rCNoI2rq?O-wRI93GLG3qw0!>;_yw4Kw4K-LJT%DMv)punK*Z09lp}c%KsURjY|8suCk1(nRQBAPB=&h*;Ns>dHC8w&BESgjD9oEfv|YI_v?^3qQ<qP>?q(!=XbRL7PF~JMo=~JM3Z1LD=h$m<Y|nMzO}H50Sm?Edj$R6W3ySqT+5D<daj$PDMl&KZC&|TW3P-N+jWR+~SSeAS3DlR`;05F#HjN{hLdptN@iS3LMbAR}?U$puWt5V$Bua{VTblU%DR@B(D+Nk*jr7~X{O?&3!Ep1T3YPkhe>hi6t`$Z|z2f@SG!QLgOW1)XsccZKUns%RbmuTJG_FoL1eifPh6-%dk03(B7*tM2<XR(Wq;+DJ;{;-?{)9p3d9|MN8aN(6OvN_9i7wE?s+qch8r2uiba7z~A5l(I%pHRpqZ$r(g{{7u8FtDqeUW=zU4}EvYz4s3aG&Y7rYy&MCDSaVt3;jC(L|ra;t<1CDs(u^COV(W41y+W%GM@Ee9kJ2T|NiZEKl_C(|d2StTb6!Ez++qu_@AJ%*(U%K}}Z48>R+P2t?8v$+`|%LXapjDIu*Nv@EGnPjp_2Aao-U(P>hp3u*425%29OB4fd37m+iE{+24wA-#xEI(@hPj8aBrdn`37I{zwWPJV@x%?F|&suP3UQIYs`-}HDQI;_@Fd5<Abp_-yC5Nknl4pj+pM66j-!4{lqz>)$joy^Wn_c1oCNcionwn7YrUHH&m9L5A$B;eYCvQ{w@`TfB&SK})_CA(caxfU}`-xg3*mIf=bP{zOy8IZt+sXG>M01ANp+<RZ<y7<s+4{xJ1Gf-`0mZhq56KB(MJ0xSp6&HJQB-_NWat5Ig4G|8-=7ED=T27NRE#UppbAT$Y>V8|;NW{2pt;C*xE<N%ne-koEuf#_Tz&cT->5lFGL|sQH>i0xZp&Ui&Qrf<ga1m$tX5cWqf6{oeiOQn?W@}Oe8|#k`$W1>|yRsDav;Ivj=2s+z)qGgH%?^z^*kjCaHK}iibEnJnk`!oh6~pupg=hdhbf()B({P;FPc8bt`W*$%yi~J&#VV=*rO*CM&eN>J`GPR0DIy4DYN-r4V>m!x?KJB0*>F53iBwCoN-AUnA*f>qn54^;iWPrFn<<=9R&N-?t+)n>(z{Z{8(7(?ags<BO%l&N>{7v#R&$g_=-bH@+R)qFQL~{V9wIpJXu6^fWUj-jE;~_-4oQP^d@To*?1;Y$6BomJyFyg51Q9Z*5`1Hl4~7jHtG1qit}9=d{-VWmj${Q#P*_=C^jWPEDbt$NP3<L5SsEGXG})VK3P>jD3|V+U;!8D2Q}S%4#^J9_&Fk`F8;Ahx6rtH}kSV>k)CfhNlSfmGb9(uu2<V<Y8{QVkcnwt`XZReE9b;RGo}a|j3;x%;6~{sR+DlXTIg(Q0=RTU5zkn3}&m*9!xo}o&PjYMlcWl7aQ*-1wkGrKptLHz3SbHDtq$@evG>vcH)`SX|e#&W$g^N$S8Q(ibBCrX0k{OJVp9y32m_4pwos7zUGIw>0)`hd$e(~`-g_Gus`t|6hW@PWmY*#bzq*{exFtwIu?q8M@Uo&|ZNlP%2X34pCmlyO=oZhA8;3fSU8rN!kw686Q2cp9(X;lQ2I3P^Xh*keVGM$WcmeTG}6FJpkO{Dkm4Qs)H62bJN2po`URYoezaL~m%()m7vGZW8Yu9vq7oKQJfcRs-o$EeltVkn<N%9%smVB$W7;V3V9cK2O{UxT2?hL(A;D%qa)2a+#yZfok3h_&Q@T~6(Cr2j9Rh14o=qWqg9i|wi;o_Ibf4!CA`cyb>CN8`9$71Hjfq&x%pQ>V)PYW7FMWZr0yfZd1_vzIwgDu*Xi4)p{yk|}=_-FrrL*ah@L13o#aEhSLp=doFd7^V5Q@mRvU6gLGa{}rQ$5@e^d-2qw+S*tp?=SNCi%oH!}Rev5j7e6`oK0QRF9zXgr%`S5}zI2r@)ND=Gp9ZO!!M4me80%JgTb$@ABV@~bvn?Stb%hthd3AAu05Y72SgC|bosLe%X)rs?t*uolfE6ic-i9yckM4E7DY6+updw68YnZ4*!`D_DcdOTi<}RUG&;&H4`Cz+OCvDp(M1$Pb*pRv4Y-kX8`EdsJ+J=0!bl5EQ17u1FxLAzuFwxm6yj6ZOM=P$k4hc~tr1>6Z8MQZvriDEn=5+c34{Z9`fbUp!$TRyVk}(j^(4Nyz{1J*@Oh~}jNJeyd%zcd|VyPXm@Z)0vU}XzLHWkABL2Y?F{aUkPXw{g7|2JzsD*UkrsENUNEBV`WhbDPadGX*CMWhf3>W@w&6R1m696`RyGIs<x-jNczOH&ik>b;IiCD888Q}OJ|%bclCYy`;@jb|W=-nL0c5Gw;8DQ4uF23&fBSfum|D_g0A2eLGTN%X(ii|yI7gCz|hWrsQ1M*;%88JN^AM{o8lxy7%eb(%UyCrs=~=<E$$_62nf9s83v!!w#i!j~#F08rDP5sOWdu-uyuJX2tQP`(w@)*%YGX)2vBycawtGNeWY=AvP0PK3i*jr+gCgx>3tPaman$H3KJu2=&@<eC2hOBP&OG&vN&<<&4u_}~EvvS~342}d0R$#ohEn5s}}V3#-GFjxNDUnTj$HGc#(F7tpBN0+_3;HlFyC(W9!72%lx9dF3T%i`EPvhc4~9udGBr>5iMiVYRatw4^v3`=?2<H!4|rwa=pX8#vyD7Kem2-;U$;SPiBs$sSE9jSwPXM~y^q-(SAwxT7WLL3QB7$CaTP-}M=?pB9S_qDz8I9Etnpg4PmPSzA`>U^PaGdN1@O}D{d+!}1?jll;AEsuc`Ej-EKr8CfqXxNU2pD>S@tzNQ)=?ZKhwXd&sNQkCbeJ4Vw4l12BM3q7?H4qOi2eLWFN5mRUj#-%E&?1XhY92NTu3pe}o?hmkZXk!avj=pKCqfj1*zOT?!lkiIKhOH-sIx^I!rh9Dp)msMIAaOQJ6HOe5TTyFC;XKD>t&f}bTd(C#k%$@@;gN{MHd$8nW`Fx2*>rmZ@+P9Ya^hv9{F&ku>*c+K)r@LI(6@;(H(J>VqgrzdBM_iD1(GI2f-o_5U;^uh5kCQ><bM*J<lLjkcfwq<Xj*UzvlH|IxG1xWWN>ERREPfV3YWXTHq7YceG8PI_NKHv7HfGH6*npy2{hGv%<)`XG2${XM-!!|6l!spWCq0o(iw@LpM-)6)g1ZHd?V#!-&Z|lDPn?2bvQMP!!53!#Rsn-hvE3H@{Na0k_X(w%!F)D^$^x8GmKv&Y4EHZxklT@&Y1_f(t4^rQp)XB;$vsXy$&c4+<4ar61T)TMJzbC30jccD#0x+m+#zd3#8fM0+p~i-()GCFtJA(l3!R{Q`v+4Bcf&g|IoG0MGN`2OzAWYiV<lThLzixGaxpO5?J0#$x>kbkrfhB3)~PNJ!3RR~dD9SVk(8SmyC!D61f=kDX_#6$li^vUq4_;A^*R!-&&X%X|q<E~(KE^~1#D+E-4xYSVMt{Op&M)0Xq#uW))gI9lC=qJ7cvJ2#}eXp=bmu6KE;7s;xmJ#GsWuJvt#9uVHRWV-i^B;ks&hB3EU3+hP4E^(NIUIv%2Xp#;|9D?I3I?a(e3_`!-CLIz3ZG^3kN+M$wyIdV0PT|zTGDFoQ@(PU0p}(Ac8Q9?@a`IBV(~mp3Gl@+F5+HblM~iAca;b+$x}foKb58GdKQAB|HiE|sV)qNApo4dCh1Ch8aNRc&U9A7tnKyRZ!jyB*>Ss1NI}%>jM<D)B87X<V9pXV5M~^$a=E6+gPnK@UeAQ&4Jm9Pnv12ND%*>laET;4)D!bch-Gz$EMbLohJq${_8Y2Z%q!FOrb128DsY;I`o8Fj&^)79lP`tV*BBD_N`B|&oS(k*B+yF>Hp3%z+%8fuFpI``ab#yq|Ud<mXLn?Ne3_EhG0}xXEu}9Z(Lr>}#!aGTS6~T-`ip&Ko{0V6gW!;`t^ERS4dc2)eJ+KW{!DsnfFbPaO*twc>{nY6C#W|K<!E~P=tlM({jI`;}#8axb3CV`lt3ONk6ekkold4s5Gtrj;HkrfOW)b!gD#<Zi0>1Coee(+yV?RD@w3w>f#1uYWJBAZi{R!{+_~5clj=*uI>N5r)su7zDi#j8;fTX0uQMGx|(0g=qJrcr&pc;X=x$h||iB%cl)F*)WauMix9m+n*%cp4oIhjO3CytbJu0bhGc%c|C#aJzhaR3g9qZ95voYB(DY0F)(nX*&iHJ2aIB<c8J3&k2$yGZ?tdnAcDVC7lMz6q;-T)WJ=<*rR6-cx2=MJ{b`f&_`&4!cx}HOML%TwSUGnutB}0_ZOy_RHGxOk6g*KL)G$wuS9V<3Ykh<HGn#5n1qdnyE#TTsxkxo94Pg`LUexk)O}`Js5XDwC54Pi!LNdQj!lFwG%@l*d$GmZzEeXf6#V7zKu!AW00A*bpJBm!uf~;2lLwoFP~u)Wd;zc`$GRz)p#?1_>;o~6_wKUg7Y3y1fcCJ!KwhvpzwtEkJurw3aww_eF4A!T)L}Fy1x~P{mfdR?kL!JkwT*7f=TKUWrBG^TrVR#>LN;wi&-MEM|;F_y<*MjCRuat$0HQn-v8af3-E~X4<Rwi6fjh@454AZ-GQ-(h-oC>wNK7Z`^T~*9G0|UGMptuKv5HNTv*uqp*S=p_}I>iyHiFJQc{~oWsIXcKj6X}h5>RqBV>R9B^Z>By$wfJIaH-WY7@CB!@%-IM)nw$JerN>%|3DErN^oxe_c|aS(9C#o1zThx29Wd`dSioT0L*BaxOpimLg0h2cY?QXATX=5b_?3D%%UlHfr8JAz>o9j@gC{kkPoH<+=VqtD~hI9?eL)GFoB*5{DdBoO3mr!`xo5ITipS38R_%T5v?Typb;EpYX!7c{~q@AX}mcYldc35o~)U(kG^5%p0BNOpiu}Ply<AC0yb{L8|a~ax<mbE?840ysBd2!w+|y7Xd5cWu(SH#JiuKef(kTC^Mega$ZrM3P1r#QW}fV9S?O@{#T;<!b^7sb~K`?0`UiehEN5-^z;;)?*Z9=PRAzbstLlAQI4l&aDySQwx0%-LGs3eoV%~yaeA>YbfCN4Eqw22o<XmANo}NP$lv!*B5?U?6i1~Qq+|bFeym5hcqZH7@7`rxi009;csr3xCbmVrKjrfRjEECKqGe8QLAr5p{ke-uF-u4;w=`*vNs0Ax>_0Z8&!N(jwV5jhl%D^GIhnt$=NsSf0z3dM;ecdZ=_;No6@Vi-`jCLs^drkhQjzZs`5*7Q&+CPlUtA-HhA%8LhdVc?Xy0*Xn|8($c|7oAFeF}4kqu&|YL1!%Oa28rXfQfta$)4k#40A`koFC2_Z*xF1XzjSuxFkn@pVDSVyrqRdf&EdQyh`eZ3MN-^ayH`k&^T;EzCf`Uo&cJQ1k0`5-MdM93r^U!YnMa-Ny<}_5Z%U=|y(~aq3a~5nO`5%lTr|YHzlCK-Zbi;(=jQ!o*YPll53^NFcW{=W_KW8La%u^3Jcb;gAuAov~k>%bD?=7TAPemgIR}DX0#~!8sZc9d;1Jz0zHKXxr8Tmuv!_Lop*=#VIJ`Fg|minu2XVDR<rCqXj;*|50wWlm-85HY&0fR%01xn=;lU-vz~S53c`sc)=w#h|F&Pt=&X^gABu`vxK4?oy&Ok2MIj?|2;gk;-&AEAF!q^sI$ol$Kj_BYp#w9=XW{-aF-SSF*4`Bfdym<eplCrWMu+_2ai{7Hk1$Uq!E9zFg$w~fCwh0l7vMXD9a@jKHG}(o7S~!%)u3V6i-`Xj7)1NG^(t$@Jk>T7|(uZRSua_G@4$5`S4UON4;-=)Cl1&La7WC+nJBkmsw7u<8r9hj;Yke{!&_UG1sB&?Oz#o&s>&W+>655d}QjLmc6ra)&IpLoJbwi=YZ|QGx{}jq0uYaLD}%OcM}mQGWK8O%Z}5(_qXu-ulVs%+3x0sT|rC&-x(L5i@`4FJAWF0Kd~nU6Yxcotc!SDSW1l8dKgPOcM?QCykzZDHRiXD9M1>?jkrx7og*jkz<^eZ_6S1MiGjl(K#ogf+ZRuztL>tUCNM(`xE%Ua!<HsOLM2JO#_37-GT4nlE8*02jpxH4!(eedl>kq25AYn+Q?z}vmE4j*>#HGG{m_^^ep)#QLhM;vsGap|eM(I*ymDi|{L^f?kvtWea&Blq9~q@*b?ShiDo})~%!fhuOBSo@@-bD8rFFy#IQpkjy(T6kwM~dRFX%*j0D=_p0l|jxjxp)hL;(s&BiRI4vxHg!vXZs@9O|eQK{UzIkgs|Q=rjCJwF8m(F$D659+;1(0FVav`_C4&Xaey!2K<ET%4Eo@6#ttlW-0|6)B7hp8zVb4f(tz7{e&T4N#|>xNN4V)N<QmMUZIVSf?8z#VZ;5<eB?3=x$=W)o#`%s+kRG&qr!0sxON-gWK7@GWsei|AFptO04OeL+kpS>u1u~`84H!GZA0$dQlJ_m3^@53{svHYr}L{uQDi9<%U|~w$A3Qqrj>YdrFr?+Vgp;)_`o}qh$}}%#YQ+W7NQ*9_7;4;m4Bnc%Qm@qN{3~}A$Egv5Pg?S;ZKmQePOH)d@Lwq3whreGJW#Xv^2+daSQi~__;`jFI9L@T1gh!D)^S<wVFRDn4li!>9BWU-q*y)f2FBToP#hbvm!p?K52S#o*)pB!tbC3Xl8n0%fP(j=0t9mge9Ov<=9C=Z^v>9;SklrbJXZ7-1v9Nq$#7eF6TSo&WfL~gsCO;aXTc{foue!4sNm`i_z6#&S&bF%sO*`SbO%EA=*Cj&u`$XNIV65fk+|)!U_}+Aij?3Vd3{4-}^rlykenGm>&l~L=k(~0`=PB$=K^pmG^_XJ|TN0&^ybRQ||TeUCM$+y9Iqu`jFSsr-5~0!1i3vlmdRqae_(!UqMx>y8<sy>+vc52_N(1W%Rk<&R4-oDBtscI2GD0C6^`AcY*b-=Es!hGwHjROURS?ty}htN$>U`U8>GBj2pAv_T-+qJlnu$>URay{k=?gj&mTpC+u^K81L(mXXWmEQS>HtgBkw7<~<+Avd7&nhC-QsB6&iZ)D;1r)9x#JJdehGVa>Dmxf#qoB6-5cK7|Ooh2EZbi<^1)<l(sz`ITfctKE1*n}VJw!_+`NU2;;y>5gzie|;ybf@H&WeP*+Y?vs)&NfV!C@^I99s^$c!`|eIWZsK{O5?^nx*kI<_UMeq?2HDj&XP>QCJR%xZ@BEv`wND-v9vb<c?&x|}@5sc3#hvAHG-!I2V|R4fnfQWKl{(YBuKoVxv1I&U-<Nj_97}c;N*qUoUC#1C^yTe)z8M)l_FQ|z%cQm(KT$p5CoTjoc;l5!*^24Mut$1+L>T$uM$afQ!$38;W*!O_3r1=|ehrRUZP=o5ZUmMekbqivbx~Wv1L91iZ$fd@^0*N`pPOP~Q5_bNp*lQ9q6Pmcx>X)pS0=|~u78&_ssp8wY#ac3(78&&bF<E_R`){f`ab}by#Ticd1ptCk?M`Hj>Hn(aUSe8x0~@Rwzg6rFewt)M3|X+_{^;0e3?vfYB>TtGs>vFhRokb8HM1>wnU7R-q(HM*5q476I?ZWt_lt4Hd11txf1Eiwy`U(oU-*K@&Vv;86#y=4!6SJ>FsbzHPifATC9w{Z}lNy5aAD}qIl~WR*Rp)@p8oZa8fAFM(>;9fu?N)t0Y)nJp`img?WvnN9d{-4HJyIgZEFiJ{8;DAaxE@H*Fdp2h9AZ5Jno_;C$A(24w!;_3GMf7|jk#;Ch^E4Z04G>2d;)2<(|HYnee<g3VFgpz%1kIH1h8^z~Xg`&@_B7q+wX0i<sP3Q`?BN6=8HrUMXCh-W3eg=7o;2Y8NTjw7rzhDM_%F$u(IEqlMVwG6E|<?)fysw~}rfk%<Glv1XYQe>1n?d^!G-CsPwUweUPhy&XLvI7fan;~X}$W>G%?6jzn&J1BOVMGIF%&G5Ob*Z>f5mi~P>S5&TVZE@)LMP4J#Ui31sbbr=?SfxXmd4vl;~7`htk{NQ8ju+oS{)8stQwgZ^>B3X%#8~B(Ha`3;$3ST&Bo=z@ur2&n8(<3q-t-LWr{#(9Hhw+X;a3946JoyV<XB`D}CF@yeWhq|HggZn9J7K)Iqr4<Lc{|96e)RR^2TB03+$ecJ9G6gmHepY*n{xl0WR!F(o|Ha*EPgL<WeFi8(Sc(2!~{#iBZXw$u^|J#HAe)gf%MBYbXf<#V!|OXlsjFI$A&c-y^iGP?HV_s}`yS+;gEHB2WljR;+ks)n58IubWKUMHjXgU&^F|IYG3hq~@C%D5X@<xA+CJzC&>>7cvR2w%hZc4dWy4I%jK@}D>AlW^a2|L#F{ZTQc*^M;j+3e3hvy8yv$T*xQnM5Enb58ISL?PAKbCTV1N_WJNagMr6uYTnaIesP%{%I9PT*Di>_0cp_C$>m~Bj40#aV8CQXA~G&K*w|3LxHNcz0)@^53q{-bM4>q+2#z^1nF<m}KtSMdm_Q(z5=?><X=YlPiJcJ{Q#llS$5wR8Ip{uaINFK8+!6qSY}8s24k9#Igsqd|aj*E1C6xT6**vy??cNw$ujqIsE>@kpAK{R$BOKXx?w-HQzIWD8cO?0J$iFX-|KBYex9zF9g!aXz(=>S|nsA~2#rNE?bN$>(ZFOS^c0NLv%|G|QwMSm|#v9syZ5ZQ&`_kXS<>rr2w^^?HF8P2&3H4b<cTc~cd&~a#v9t8|@jbcSZ{3TKcVs2EQ}5`aZaa7Fo`dhfmyzAyJFoA{FuybO*OkowJhDf3Z=-XNAv-8bG93t+_x-o`eoj98x6e8F?Cvr?e;Q?!-~HCLxAyvTklnGu_|Ta>KDg{$E_9NeL&}xgV#|)d?J>7oUxyGzT?pHqs6ULbd;2})*!i4Hj^6Ka?}jnxL?Eo8hXIBVH@~>v+pS-6Y^$N@vtx=#6$;t>EIT^4Y$?G9|9LmNjtgf=#xkeQ3q+~JBr*9=Ix(G?PK|_-P?!!7XKp^d7MH+CE%B&{$WcDbqg2N18KP>9O_3&nWW)rN;U1(cCi79JCKw<Om7BlHIGhc$fI2`@MTe?JBqSh^iHXIo5(gV=l59Yh1rwJ}&4B~w7Gp&kTwsDasud*0!Lu1VNiw#Mie0o5ts`O?7)OYzWMP;I&f)@v3knP(1?V^!={Ub&4HlxXp~8j=5)wLPzz|{XS`$N+Xeu3LNm-!H1PEl6Y)Uqh;sHciB^@3e5+J22ls~io?RHSEV~;KEx3hE1n6_+%TmiDgq-6cN&lj~pI+tC6TxQ3fOZgasao^>RsyaBxkYAMR<mDKASOL3^G-4XPhHuv+J_(YEsS|U0kjzPvu|zG}cTtPFw6eu2lE_#@hN||)Wge_U!hK4s0a++83JM8fQosTnz$TFbOd3+a2vk30C>~&f5=a7IPC`a4Atn|`fe44Af)AvCgXHy2hZBH9Bc%jThYBo+@DUR7@hH()EFFx9MgvF#0uCTGz%3vjG?xyh!UDzv(;y!SZ6rnzj?a65FdlgAR=UiHX5#_^`IuNfGWY-?@o+967S0EU1<U5Mv0ykSLo^?p4$KGSk)goh$z<>#C)45nJuD#{9~zNQ#)AQ3VWQax(Oe>!c-k_&<j3OinG7!7%^407b`~5To=F3#NooRpKmu1$Au$gWQbh$Nx#l4f3ZxMzAUg5zQoKAgIzM#}?DjgA9w2$EI?DO=UIzF<oBDu6)t&e<N8NtvG#^+LX>{bAb#j0Ddf~>N9H3B70C(BHO3C@c*19NkIoW_N8_{FpayYoPUn7jLnb#Ng!dG7Tw)Ock_mlCG?rp34^Pb39QlIrY%j~AdI<dm2f%S>sdm1@nmEPzaEJ|dgGGsX~pc45%DH&a9b!Jx4*_t0XFziKe-*&&)S_bx#Y*x9kc-&40Bo08Jo1t@D-v0jRtq(tX^zS{WYO!!V9hS@vf`OkVI2R?@+#F9w@<OgyKR8Gl?)pv?=qOh@-;d9hBt@WkBR0L=hkb1z?lQpbvg&)68f*aaLf_}Fuen{sL!pvBK+@=30|reMxQJ~`t=>A<RZ2MbN@^#h9GJ)L2(KHryH}m}0!1MBtoyz03{^^~eCa#4x;HskNCS{AqzjS<Ns>BDx~=|LpFuMEEbCbezE`Qyp|^EWFN~N*;j(om9T5-PNaIn}Xf`N~W)rc<MUe%)Pzi0q1_$mrU=38F8&rdZ3lS*%p+5wR3JVH~2o?QM(J=OiWx|G%|BF$PliWMuT;!#6TK~pv6gPd0RjL8EdKG02AZoXFHz$6ADT|^%$n7OF`)ife`_mgsz}7Zc<M(RHlIVExNfIiepd{GUK}l9-qGLOnMnuM>bUZaXW;C%GB1DLJQPzwkgI;x`0+*$JMRBR$h*cD0pZQp;d8r3#MxX2Ai?z?^@ta^5C?ey+Fac>vbMf;TQ47_I={9x_*Evd${4ofdvwky;F4}y1-2OF((do8rktw_GYjl5d*?aA%4^AQ5(a`+Zt|5%;+(W3*zxMWtn6k}B`shv{a}=3B?gd8g9LG*bq|-rspg2U*PKWX9W0%<%WmA+Pjm(wUh{7EiVb3FxPSrW73T>$n>c0(R`rqM(usd8na3*CJR7E7s=weRQ3(e>-&xd{VGea6p^D}ue%Z#QzGe%K7(<#Pd;R<&`tr{uQ(ytiBoH2@B7!iAEMGlswk~x3rc1pU;!@tF-T)Wp5qdY1jCsUah<)Pm#qFhOIqI@Q$^O~rvd4Y74f6#;BRO+1Pv{0PtO)whEWn&Tf-D_U6WKv4h!KeS4J%wSExYm5A=^j!j91~QDayE*wrbfo3=tt+ogH&Z%lv%F!`Fu=Dvp%0sW1B`*)J5?*K{@TOEUXhpcP(qhYho-^=W(paB;l}-p6KL~vZ9KE#Kh32I8Z#CP?d_K9v*saPINQEK$ppKg*1BU_S!@qQJR~bmWG^T(I-WDrb?aJnV5<=sOY8pph6mxfm2adG($XPaVBgQ#m$OZiQl)F>N%qtF$$wPSteqi_Ms6|4M)Sd=qqC{bm#J)i&64Ie^UNS=jd^zVh|sE{400)`^6~bTgPv=nc}(k?iF?r!dCPK9^os$UGetV`xNfH;@`iH;1!pk>6Jqv1cu*k8%Hk;M=dI&G0$us<;)O=S>{JZYa*NsN+fdl9)t{6M&6SdEg%FBH2BHVTfWD(Fh&iP4jH5b7{K+#j_^hQ2ScFk@-gI&4!*{4x3wj|$C2B&4F5IPJUcogjj>%NeXvvGDbmnM#6rD};j&Bi<^~e!>&kBYE~;w>{Uo%GcWMUPyv=uOfj*v@k2=+#7}3B2NdgB+vdB>BKp|ZqX{cPpB0JZ?jcEY$Fqi<vnK2U+j}&<_I?}J@Z%!~LEB3KMgJ;S>v2HCuVHb)Dw~(=7v5tbh!fnCPVWX6|m#8XWh?s?)_|OhSJCC6ZW3$m<WQ>?pjwH`)CWUZNo7N<>kj$@7y_xJ{im1jTA_GL|<ie8dUSE$b=0V-NyTn|C66NC5G?)ZDR3r#e2Qm;DK;k7x4v;qB&9E@=fr$YV09iEHfph!Ofj@qYW#-IiqH5!gjKpfve+dP_22%jqBP7OLtk}igMM(shXojGyxc@V=dC^2<&e(0}L={erA=5E)EIBE$$w^hqiRAc-W@h6eYz|}WFP}f>?Qq^<!jVGnL<0c7+k7p)ez0}szaLZ!3j5q``Trqomyb}LH~rU4qg?qI_7-_3hCN?@&AaWfjZPH|?$ZDy3sOZp{;K2(gm59uz+&BXPy4ez98($Jzsi4=CoTGEgC2bu%2m0Kw<Fk(NlHHH(XorH&Z~EpDmS{@RsPGQ9Ng#LpgP*(Wkr5V5esNzBU9;6dZLQK&V820eY>;YSb=8IwSo{D9+N?~G9PST#BzJf(7U=-92y9X=`f7{VrPAp5gD<`23hpox60r8phpBl%kW{+h)v2jmXNYB3XUNG=4lagTumED64*eD^qQC~O>Whq8&x(#R3u3kWno~h$j@At>9m=8>1Y`m!a+$4zg-NnM{aXO5kcL_)Yhg9)`=ufrGvqqz^D)ZB)WbK@riSN(g{7lOp3%ySS}P(Bs?ArWpzx79lAn(*U7AK2(8Aw<SUHu#og_E;HuQO`<&;-Gs6Z87bqrZs9>mw&?2W{Gtr6A=tM*~?XcAjKjoS*rbr|~%Ecs-$s{Bmf`}N1IazhVcr6WaZF{ba!?YZ?-?oV&NpcMGs9bVVI;xjPRW};;ZQYfutgTpVUhf!*#19y$y!w;}|KE9n8$XSa5;5(#nA~Q?Z&Vej=-(ojLiy&GW9DY*M2yYv5&h>Zp^Ww=aol~lU?+Vk6iLCDvlHnB9S=3Bis?EbH!T~ne<M>ztPu=`;i#&lV^Y$IP@}_bz1c_(V}Yx|>Q1s;jSNWyih>H5-~a$PvA9qW4FUvpSs*4}Y<!VOjCop=hGDo115>dJBClFyQOgq532j_E(fjA%%XaM|bhjP9zhg5)>3%nE@9OF=yLMU`^OK>49%SjD7F15ABr#@UGAZ)yw%0t$C@i8(4U=8$T^;p&Ivk3_=}1zi8UoUQY*_1Sw}#iNm{acyFraQc6%pNpEV5CQDWh~^6LU*R{6%Am$((FtIv@`W4<c99ga?ylDscXPi7uC2-sojFfBn7A8ftXO?5tfiayvbw5ZT@vHTq<lXqw!z<Idbn3dMGYm?2c7u=2)K$=lWw6XfmjQqv@&a79@b3S&K%Sy|fexq53&%H7z%30o_^Mgg(COiHMB`D<?-faowYqx9PhiI{0D^oXNjRK}bk?CGjfE#xCZM8h4jI;bT0=(Q370001!KmZsXCKL(8@n|@jC0U&62jrnh6wJ>g)L11VPw^N9GtekxNPz(m7zly@04#FF#8+16X3%3F41rKxU#zv3KTJ`m52Bg*BkL&xcYf7+HTuc%%$coX`<5>BZ$<YWw(@|FGzv~v2rCN<9Ex_ZA3GUk<UG}vT)!3~e#u|~PX7pPo@PmJG;Fqg&lfCI9E@Q!`?J(z!W{p;rq-e_uaI1`kc#Btgu){%5d<h`p1@#;JekgD6(OTqeuf26+qN8(5&~vHW8=HGkf{eeLH}gXb_K$5WoBtf-AY(Un5krj7Xuu$xzr?;5$ao1No{<<TP>sBp{>eo@gk?mndZ^-L(|Bc_X3iWj<*;xh&<h~03(PX*LF>Oe7>h9b1A?*aK&29ecRkpt)6i0<5zAM>%r{45u*fm&BA3xvNFZFB3EK_POv}}EpWtMhp>`uXoFZRRclf~6k$B+Zo&KH&ow%3e0zrIX>7cn)zv9_<1+nCj58s;4zc1Wdn(8fuRL4M_tNU*N@vn~ahay<r;2jfLj=<A(bo~Xl;-Qu#kbEL&$1O~{r&?6zGK-_ZLCv*To$Dv>AbPVIB#(yucHAK8+z@*f`Vx==%*MuA6oTZQLuHs4}1cExWB?Si4IT^RO$UFR$I+=KX^eBSi!gB!dnn(S|A%bCvv1N#wW#9B68bt#Z#TCET#Qpg3m;CJ6BuJ$TP*M{Y802kb?2EaXLS;Q~p@I4$;6Ga>V13aTtc2B}8oS`%^+2!c<I37>V;<OI=|dE<Z!F_<zX{dcMIz*F<q8;?0DtgdHrUbZ1Hx*F56CR{x<x_g*A`*@OT+F*tMxs;GVH!=%iUsT;Oi@RVPl-0lH(GD_Vf1=*}Uwy3V8uEFNzAA^s}W<oD70p8SZ3$(<w37kq}pU$%BTJ6L8*gv+xu&byO2@Wc-4JuyVDuaj@?*us!lys_(1FO!aUC+Zmv521zd;N0Jt;`{bH5M7TzG56}(EDHG03r{Rvs0pW)MB8Xx9cw?p$&C`Z~~Tov(FU+IE_T&6Ll?j20Tb?vEC>%Vn}3WN=HzM8{s3fLWlP&>84%{aK2f#@!BVWorpZUKBS4HqJOb?PY&Ko%_wceK8+&30vt1qBCdBasDL0UP4VKJ@L8Bj=}qz(bn^;CTp3%xbJka7%7G6u`WB!AaM$YQ=%|_X8rkR-t~gmfilqbblF^(Noe9Y<SY)jMT-RJe<}mOI`H%)-n6>j&_Rqd`u`$I}`*pgx{XCTBtPrb^6uJn_qk$L_wul<6GP%kC(}ErGBq?(%Rc_zRlzi!WC>fWW+>OKB@NPmp)L+K0F@^-im8Pjf7h$DkK76H{DQvh9Y(%|R;rda);GIq*2B|{sX(v}RV9ldHDZ0*5Fs1Zg17%qkw~1}A`0lj99wi7?bO>n478<=;RF?SDbYs*aLZuU`7b-Y)(6m}C|DS;qOce02X}fVqO`Hbr1=D&nm2`EGqVk<VTRx*O@Ys_IQ0OIUig&4V->U7>d%_l(nno#lV~QmUNHTqC>SJs}Pp*3NT0u7ZDw(+7DA10lTp=KN2OtEPZQU!GV*{-ro>Q*!4tR>ZH|m)1sUc9@Lf>=fz;mKmWyuRrnN$fCOh!q;3z~|h)^(=T1gH_kbtVWC>Wa*%x?xKW10v&9FXA~n(8NTQxPr=@#BP8DL7~H@t)ZaKgW1F8RcM`sjS|`UR>Ns-9YAyMVpps24Ke9-TS3KrZUNMyNOSOA^Pl%vREfRv4K;VvxmD4W$boj}H2=DXQ63hWWmb;5vBC@SLO~rJ8>Rw^C?5g@8aXyZmE0-1ne;$G8$)JdfaUSdf4HyC5ZsO}q^1iEV0-%I&l7ncBh!>E^aFOHFbJcP2f$<;$tyZf=l`Ri)Y+V=&>-R#YR1)ZfPw>$;nQ;<{fgV)H-Z)m0v|F6rVRf%c3AZYc4+gp_0J_B6rVR61opL~?7kTFx@rxq3&nli3J*Dm=8a*$(KNm&GvPthR#}(MzZkRQotE~kcjleB@|m6;%@7khP`%L%z%%6}DivY{)|uEFtP{vm<BTiXD$w`hCZ3PaWWTmAv&yAp|K(cP<zE_GLOdVO1X^n?FPBnGCden%%SqJel4Pd?6G#8Qq|-L>;WIxa;ekGr+=*>KrWH)SzvWGiV|HNli;Q&A4+Us{9h}(123Jfw)loZfVa@Uv<k#v$zpYSO;QXnCweyQNcst|s-86jH+$v(5d%+n#-|p~ey$qk6C?6t7CI?o_i1xeRxJjR8lXO4g?1@GpXMp#E#V7%U9XX|P*o}7ybl}i#aiU<_fNCp}kh=^)J7GC9(9;A;Aw64xQqd6Pjko6OGV=CE?qZ@Nbk!fa4hGhl-kAWDCyjl(OlEQd0G>vo%+tjny?j)Cih@>Ub6GJ89uCG?DfGI1sUhX}X=j|tln953DXbmIZ&}vn<z~-fRwCcB+?lgZy9_0MPz_DB*LfQ0pf0uycl;QZ$_-?=XID5O;H@>4BU<+5=QdokhT6&{Q2#e`a9SHW3S52D9zcl?s*7k3wPf*%<Z&e}Xbq@+?4E41l#zL|aU?^$ldW5ek>I}0Kb8QsuYHh2lr1dO8tJy%=l65mcAT!^n~TQ)t9>FE0~m>m6(Us6P5U4gFVc{I(6%9^DzC9>GFY+E{aCa1<fYTb*u0Q!T|MH#+u^_BrR0H277BY#JjJUMN;ij>hYWDK5kLO$69>UoO&(W~29Y>5lHb<gNT4-eTyHg$hgXPoz)SRsi()h*e^rSu0cGrO7mIWr8Ed|geWmHWkxEE??Bg{P+5Mb$y}GVO`+J|gvVCY$p0=!(TM$lveyo=yEH67z=>wXgc_X-(sK_Cg)>Xgykg}Ce7DTT`Ycbk&J9VKtMy2zkP^A8O{eC5PlH5K{;&+M8Ixx_TZhGoDy87V+;a9fyW+4w1C=k?6h%``aN{6_CYV})^?hiXTiSGpJdBgcT!~z;R9!;X<DIe}dy^;2jxa3_CBkzC~=uN-u?;3Fp6^6=GzHJ~f^vTTbPT3in9W?}c$+aPW4qoqFpLDBi@b41CZok2Fv~=tVm=M8V^7)Yf<;ucH6ZtI&Ek7aVGE{yimC+$RD+weE8)XE}#xO`a3`FGk7)q7|Y_X?iL2Nk*&v>yLZLYdB1$G_o^G|srQmg*?ZdoAhGX)xV`>bXSJdcJ#MMdW2Lb0CVMGzy8+5`lJ79gJg;!faRa83+1bZO#JRW14Xn3<tu0|8J_90JG6`}r+h^)>)|nFuNXW0XG4OUw9`*+}3QWYfy!N>zd&Fk)+1wthhBt>1Ko(xkmE82I3lpjL>D4BJP}+FnrJHG)x=Dpi7u<Q%McB|uR8>GzcD1U<Z~+C2=i;Avyju0kWkWcR0bw&1c9FY54sKrFerp0}FS0*~-@+yGM31TD1t{`qql8GiE6PA`rSFs!_|Nv7O;5YZ(a+tEPXOtE-U+t72IDr9NN0v^J?XdN72R^UOrZ~mGx&<0i@OZg<Kn`8hz1rOj=5#(0eW#v0)R6${kHO^@@r?^dSYbbtlCczA1B`I-riIwP}j}6=p$Sas?Q^f!|{@vz_l6`hw&Gl})gTt8ed2AS=#$N6yiE;gVhUR;!@}YC9O=(oaK$Xu<4<IVsfUj>WTHECZDo(qbtL<aRvvz>WXRG2ov+lAKSe&0AHdNg1k6F3vPk+M`sgWJxd5cGCi6bNl-~RvsZc$c<RaIU~(wyTaIa4Iv_>=}%2tt6*j`7(ErK9gzuTD3?0{c(qHkb0qPc{W1KLyiOKUy$h{xb-1-)x2|O9_yw=D#pOUb=;G7OIPw(9P+e^qZ<&3Eir*1U$P$I0Rnbgwb&R!sE|sdSe}9=`}7(z%t=VHGjTRc(YAE+EUh64(ja8()!+4hl2yjM|9K5FGxroBInC*o8s4%;l>s+5wQh!wV$j&3!TjB)Dv7t)<j2)eZ(5{sljU|eSDOKO9bBA6noRzb|kNc%$3FI7>k*&&oAS6vd}4amHA*#1@T)P-MPRYGYxQV{*9?-zD8NgJ~CalSIc2(2~N+gla4|Zta4-xc>zvseHxYK{+DM<>J$+P!3v8ib6xL|%|7m?VNu_$$9vQ4)W4<Ak8!1nplb~+5rAR2>shWL4Y!<1SVA#HO%BA&HAPZ+Gfh!A*=J28Pws;f5yNrDL13Q7evpkp52Z{nXW|2<A|hCuEa8cR^{&}I0S~I#8G0_mqev)7uvmhzb`g^pL!bAZFTfvM1|lp*ctL{d6nxg06P}I~GEzCMsSpX;FZskN5?I2?q|Q;51-hatjhJG;nPIR-atH?fbi?a7jHN4)*TFYic^J-W58uRdJQHMLMIuRmbKnVXiaN3Pp=4OVFpjn^g(;&wI;6wxfq-=)Zl4?zN!WVmP2vFNLp!6()}^BI$s4~X^Orti+JgHBbN95g9A;l`r%1Gscmr+BrFA|rf+3Q69|LVb?C+PPC3(o4KGw|sDB6LQY|22n=>vcUzE>yR9g=Vau+DxDgMU!TWJxO|m*0Y;QaqYNMQHbFzPJ5t>fEbS8ou%L-u&gShO)0ZvNX@CKVTF)_Q)Q+cplh?{?^Xk^uF#GOOtdb#%-&A6AFUHL<GvEOvnf?X<jE|!h>!&jRy!CV08|hAPEbN$P_2(P*dG;0Wa<yjT=!!%C;1RVxA+U>DMuG0wzUlIDQ)}M?QPo0fwK2oIrSNEA^^l6Z+PPQLIw-c++*(Bn#CUHckQ}GnC5EwZsA*$P3CYL7Px!H3Cujbr%A!V{K;C=1{qIC=5rhL?>hfb=shtp_vmr8E&3Bb`Jr_14yIK8l$V&O#=cD>O~)rgecrv^6byE8*AAzh%d#dp5TJr=+n$h7$jO;3A(U@#~r971B1aD`9}R<nj~Xj5bKKI!4+GOny1$*2V2DOsSYh3^?Rto9N(RBZk@Sm(Nfx>4o~1YgFuiui!OxJTA@i+Ef~qVBNm2H{{%PN87qcBb`fNQb1y7PO#)wzKyMs_b-w*g5wVb$g4Qd9NLFzv9P;LSaX+B2EtAqY{cEW1u-h0F!N6=TVIOW}DSb1}9Q^s~0#GLojXHlNs%6J)RiLT&CN%M~lX$68EathCVvUx7YupLyn^2vlrSrEmY0n#4j>fgy!wlu<qx4{wZ&4|DMh=#Pe|BnUw}>#JV{6jJ-SisWptPdWwp*>VqH`LEsu=<+n?y+=Aj0ivMUJgHG&WjM25>J<l8jb_xBpLE9*AR4vTtCLQa}K9Y0XwWBZzD}t5{@b!#zOb8I^>SFZs!`$5P4%g>sP|)u6Q#P~tJFAB;qLksZ~3AiY$B!~Yij0OrTvvB#nL*5Rp^X2oH^V#vjw*OVf)3WmGIYR%w~&|i$3Bd9kvVUGmV8$Hoj9V`CISOS0W#((A7Euh_0aTyF>>_MD1G}(Rs0ejw_f`N54iwrXx@&|-nGbkAcfU%{abT1+{Nw!H*EHsONO-&_$Z$i>Bm^!1$)x$d>0X=eTxrw_ul_Qa%EAg0SnLK|u{YrAPen)J1k%izQ;)pAk#mGGdStobK>+vNPpW4`-3XMHq!0B9bmz3F4hkrB{jYz8`n1TUr8Y(iW7pt^Q?Q&bCssaDpi~O{Ka}C*A>Qyrj<`W2yBID5h+SP+yEeHtGKdtk_5YQQnf%bvMSXhlZGN+0Suz+#&ezV}BO&-9&dI57)z7)pt{Sgi=evTfb-lyCdU23X>JBr*!nIjLHE*aP0W6oBU-J1Bg8>;~wE``TtNNolq!UJyN9Ba5_BvV552hCrsf=+a0LEc?d&LrH7N#FI)80vlbHwm@y84`_cBTZIX4=fG)GT@1Z8p3g8TgfYJaXNkv1pr~c3*RHzXrqFZ>z&K-#@JgwxQs1p)Lth>-s2WvBX7})UYw$b_>&C@mxLf2k*#$|vBjx!vP7V{nKUDZfA4~xe8zZN`rW7&h!@sB@rDyaQUpiUAy^x0U`#2;^jY#9@eE5ZDw5T*a<h`Q`lx9I2)|d_C51-A;p42<#L=8)9N?RL`}9R0{2&dUyw-B;!PPHC7%w456hzm-nr81GSvG0shJ$t0rPP@6*$rc9_=Ph!WMT6n{8K2+Ow5ry@%|Blx&b(X*Kn6nQ!@NL>neM;z_;+gC65W<4{q8_9_%F-O9Co`RI!w7e9kZK^h0j=DXXZ&AEj_DcbhvRmn9k=_tyMyq{C|16k|5~9CRPGRnbdXmYam$B?qeW20!H2Q8X3bSiv5dbEKvrNK8_9@QK4+b-%ghrl(TV>J3T}^CtpD5IGjeJ3Pm9F==;^ag)xf0Br63{{6Lt*bj)_<~0ykmKg_K^0j7cO1ab0?5(dS4H4CELZ#!;vH06`p~=fH4&EWUp&VL%&o7fm7)iCR$EITFQW}P+qbv6D@c%NiQsrY1KIMl5@@gYs%`50qfHf%As|2!Xu2npvl`59WBz%`sgm`1F@Tb-?GF^0YjPIJ!X2srhQ5@q1ljtJ3lIVc)#DQXr)&Z;~$j^H|jOLx>LX@b3DY|73vymnhmLxon;ri|t$A>^BX_9bF4OYP=k;9MMnj}OMZ#1PQ>5FozXt6X&YRRO6Rk5ot?P@szULGI2#84XDr&{r)r>bbX$Vt}4*?Arj?y3c5>LO}((QV2>UJ0Nwh3=$^X7xO~E3;FOMA)%by^o7y-EgZi>K7uk(!P@vqbTfrpUtVOcw9a>gH(A^7SfmKQd;Xz)ZWI`j()@@de6pR?Cq@(cLa%ef>zOhWhRliv_#B6)d$?HWt?BudFp(D2xhGMkTEIKgt60aSTX9X%n4-)4G5ZAb}bzmV$#sr)nvh60Fr$nkBtY~qEJ*NKul_yPBWSmytyKCbW55rpwNoMaC3yd{{zpHp;FW&Yb$-=C0SZ?i0}V*)g|gBw=}S>v#K@V1TLoum)#PO!Y{oBjC}-xH*2wn<_*@|_LdvOI<39So(zo%+n1aM0i6&K(G25J|7JooWE=88D>d(&$7k~i1?;3>K<~JPR}Y@gl{|q8IQFVZsm0}Vl|;|3lCJ4JQB0N(1t3GKLU>?=*mLu}^f}_9W+kR#T4=Ft1WLW%&We$qK~zt!i4!Pi3W!0ZKsh&&3cU&32jI-<LyHovIv-pYLbtd&Xp<z8)KI=3rs?<9El?EGY~oVtQ5_d~l~ay3S&-|9AO)v{H$zM48;FTq$op4y{v76>G|SAOkfKO%Dv@QRKHKJwyLKCNwUdCHiVsL#G@Kt_^lsPE2{G0cuM!~&RhE^HKI%!`jcOEjVt1^ZKz+`~ak|Aqn53l$<+a$T9Mw2n)G4O_T;^-)gdIUbT|lMum_YG-ylSA+wbFY=k`n*FKyR4Vqu_0F7$yCnD{!W*YSCx^U_wze+XlN9)&5QThv>eYrf0}Lv@Pqy?ck>PL@6=5S=GTMBNtPj+8WdWb`z1?FsF$bH5fWvTnJ?2?Z4w^rzK~GfYhp9F)T04?ERXQ6@K_K%F8ENBMv3>tctiF0*@zx+aN<=DH>uOL3QXET6+EP{fsP>;*Z>FtSK&JRmyha>geYE9Jv`4xX1<5^O4^EUZ3D)m(=L;-ZoIJ0yDyCWthbP!Gxq$(|&K>H?#tv9mG8y82k%}NY*BVax7<Q247L*Z`n><CX4s<Oomnuc&<FAA#0jqPE#6Ep=mGXWOl0ciPt#;umESBAy#0soaP)%5;Qnz>KMb}L$MK==)d>+TF*Mo&xZFvFx*nuGLgjBThX?2JvBR97wu2gH{y0P`U}<XbTo#73E?QkpHC32?{#t9MDvSW*N1c4zSAipK##Ffg_8|7UPwEO-GacOXa0Vn(KweE@oKBt_t*Jh`8W!oVN1uy+pLJotFA2w$<s#iaYF!M5@5|CeSsgt^$L;JemiUUs98r_->yP`+tSPAXA`c2$=N<+#Umdpds>$PS>=vFSGxcVck^jDHA{Fs+}$me=?nt;8u!#E?bZgd0C=HE4R|cT&g8RAFop84v6GM}XLOO}E($Yp=E`<ieTv+#UID=K8(^CvpD}RXW=6LmKdcW;(Q7PWNRg|fsdB;LLxJu!65%vqH?KvI_l<o9zpAKXo_&J1FTU_WO1wA+_PW!TUMwHC@av&#)ALXwbzsVY@Ii)PQ7s>Ueu>keo$ij#*(D@e1S8FQPvU)4kJVmn#M1{m;q6lB;wZ6OV*AKymtLcI2T4rfO40Fl3gSfRa%f-E9g!xFP{!~}CUGCoGA1?oO}oxl=Xh4`Hx#k4Zlz)JG1F8@6Bylz|MU4vM(!l<%Y(hcGNd#cPaBw~OYK$fggTyjtSE70o*h3UmSTOSzS@S(x4x^^U=-G*#1?>wib^^_kR)+RD6gB{P4m>`y}gP*U}>WYm7heVO<a3&J<Q#^IGMSbZY%hph|eOro#~{7G}eO^g(#~bqi888ScHIW3#YnWktJT7nE1a+A3D!#zur{9IW&6FRGoBTjNvyHkQvZ$=4OO}fN!QJAUASa;A`NBG$qG4OjmX&l&n-@B^J}WC?9}2tz-l&sT;^9))^Hgh$k@y+$|!}3KHnmBZB`VA(t?5zN|kO)P5RVA6}hM)?jDWkxXLj2IR3pqN_>)5r=VD{soQ|?o~(u$hu_UE6D*!XTKJb6&>Emlh=SLtZhMqxK<!uP$Y2n@_~c*5_;<?G$gPMta=~02c!d;w~hCup)h7{f_ons)&lW-N*e*+UsW^_jFxyvj);PnV)shKq?yhgs^&k(BvN}@PiisICix(U08}WyA!-019+%%q6Rj|_y+bOmVP^?Xi=4NJ8A*@qr(J9{6I+^^O}b31$Rcei>t1-afog&%1<EvRbKbwyn1Hg8l%BYgZg!B6cEbAQM=D&uz3L4Gl6~(uKI>OFQ}7lBkko6h;0~T)YE2_NBOB>+)mc)K=gb>2QtNK&t3PxQFIoaPOb+^*OaJ8MzF<EQ-$0)6j<WLrABK%2s;?dD-qAcSp1)Cw4c9ryD){1djFM}P0&8&HcSPy|K+?;p%E2||Y5eA`^uGii@~58z*Q0sBOV?~WEntPjEKp}KI-MO2HJ$%Ulo33Rxs<Zt&#`guk=Pd)Hmhg_4TfJsj`NKp8ES!nF|1u(Ea_COE+G~pk=-gI-Ei9?f1Wo2LFM1f4h*`CU^{(k^`n7>Vv1r&kSuOO$KhBLE0aX(cMbxaP`r*y$pI2iE{MJ<4jEN5%hN%zI{<zo1Ieyq!cb(cHK5%E2QminIcglRbAuEa>Xw2x4Q>+CN!6*<lYn&2-vmlDj4o!dg(AepX7p<iaxucl7PYXGwf03=oJjVt#pJ;tG%eT3!NKcY=isb14NouiYEYrtJ(J$~&%7qZl{#yE>j-l&0aDr(!^TW(c_1p-=@ObP9-q2@Q1lrkF>rTjFMN@@e%)8gKOjiUVYZK)AV{Q7VYvWBc9GY)LPNo#yT4!aynOLEV5eWLMgBxdlfrM<PJJ_q<-)*DlvrX6v}9)`z;9%*H1kpKnTC7AP=OwxO!DrkeK-dbyr+%y0SNXu(1O+ln9Q~z0S-bFvXI%(5}<%tiD0;)gR(?0=|9iCW%Bat$^!{{74Qu0b0yJdcC|b>CL_q0fx|iseaydmNhYO|#-d+<4`8+(NHQDZ^o0T898N1KYG#`Vx}5OkOzAQYkmjG5A`a!snvel98`jC409fNxEn-<x>5~9I6A)+0kIFNw_Rml2P&!%y@i#h9O&7TVFN}CZ^@x<djC0;SM>ZAB{j@ZZqu;zWA)Uda(KpmOwveBH8>Eaxx*A=406{5fyDOb4O3=!da6)lQ)9O#^p?e5BV2NptzUSplbO+;P()r}V1rJ+1qIzDEg|hO7au<Jx7#UIwODLuP_;=8%J`?mVkSgwr#__9n#CV5sSj}qIq;9cw^RpNs54Y;_*;+fuyY1hA%V9OZ9H%)!VK*ygi$Our=q+!+u+Qj+nBeQ8MeB2)mHXUj39+ojPZn_$XFgBvk3Ce1Dw%Yxw5DKKbDP(2_c~i-Oxv?21~Pu-AEzvg;Sq>*7-Z^4Muj?IC<ddpoPCoQ?Zfb>l;nWgvTb`dB`xg^WQBr(6*K^fj=IcPPWd-p3$G2j<kjM_{m$p&j#OPK(zJ#cAEe+#6hX;BafEaw_W<Alew9cB=F788!;COd0E5rL%<@T5BUa(QT!@$34LAcLz07pMm{0H(R~j12+oP3H)pzCFCE6e$xvpm(XC>MMwbNZ=N)@NGR!A8A;`Yw^efseWh?!c=-9EtrE8nuzl(R7hb|^7T)^vd=mpH4Pa>G8gJrQt-7@#C_!zq;EbYhb`_CB~F`f^b)h*V=~nDK4f!tv8Ogj>k$A$=M!Tj*O)QWrBrXne(j7W|TY-P$FaEqyVLe(!2W=C@0gsYflHp<-C6FK|lI=#1g{Wh(LkmZRzS6pRriLi$CPY)0P23DfeEFp7zTo;>!O;_2)?7T%Bd%i|F=sbX0KME5ZY;{%2*WW+y1Ldn*T{1X<>pTuNF|3~ElLI$=F(e(K;9N$kxPSy<S?E|7NdB{{ca`ZTo{&WT{t=t#-un>K{>V(O|x{6Zh_vby_yyx59sssZ^OpTE*4~vD8Y3EzM&I&=5bM5us<DLNJXB#_Z<57nb8wW>T#j0|n*TUfyDX^#vFe^Cd)}5~iwY?QD6ot)BOkO`2dv*otzkyj9f+2@7lt6ze3BQYY^~qCQF}Irn=aL#VEhsd~QnWpF+Q9@MUr_w!%HB{M_lAJmaio3aYxKmr?$JukIsLtCFGmg5wZRZ~2;?PyJ_i~II0}B>^ko<v>oD_$SeCIrv~t=<alhyrW1ogNBDTN~M<fuy0wOyZB<XV5zcJO!6yr8vm5`4U$K5<}lzJ1RR)i4BK8|}kONNA<RJUQv+C<GIWgQ4*)AvPkyae+h-|8j?c`?Y_*xYR+0?_Z}B>eU^NSyjkk=I!PA-ZNA8yT#NI7}Slw)p8|txz;|&^i@1UEVSORisvkZS#0Fj~U4Gn2_xxKJz=Xoe3y~#H13;<3Z8frpb;a(JyHj1L*KVYdJ>!C3Y3~3upKdx4)C;$&v@KvwEA6{gH8!je`iTdAkdH>oymLde;a|*gcWgv(R@t=Xc3v&iU{PTHjzR$i;OEYn_wksjGDQ+Xc$LsRQoKD>uOSAqi|0L5iM74ha(Dpj=&Dn{u1ZIz@nCy)YtyX06Y|jzcGb;m0}?IqDc=Hxj-km|F=639(U1*v{CPL+(7-`73wG%z}oYo?D$A;~Wp|@^*7BJ|=BozxfPMMjSaZK2`#W21wmWJyy9?&wK-M6=kXsB!wBOA!9_3nhh?(*S`thhn?Du+4tlmTq2^r^Fv|ZAK=|ve!;G^4u&QF95?fydk%=5I&8cx7W=b<`oys(#gW}L^VmFed%m~VkCUT|KThNSSZ2KN$7Iu-#*ygH5CCcwAC#b%o%vM6Lsg;h+oe!jnlAMW%KpD|l6m4w*jQbvsKL%>CvQp(ip8~4sCm3GWe%`@>80PBxI_QdE<?0?!pYYBWjjx8WKU#);m6D_l&L!Sh)9$w_K^wT0m2H_LTaxTM7^r&Nj;nSb!7zMzW(Vz<2>bBd)8P{5RpyF!zP-__e&4BJWN*`9g%)!RtF2~fodj+b%uQQ%B|{vCcUw&%C<UIQMMB!x8_Em+gxq3M`NnO?Ne|{*ap4e6?dt{xN?HDGw4*J!P96?A@}wUIrO`9J|+!fv4;^%F0l(Fl1sSihK18eVw~i$NCg$0Y+jU2#3od~N=*A$EU|LqrllKMFMvk&>35{(#4V(QDfMM9VOVSkjx`Muw)t(9fgbbNjLL$my1`F$P}B!fOMDp%ClH!8Wglz$c&;tOJ{)Q$y_7tyG;ENV@SZ!8qcs5A!DY=QvldcWah(j}G9+b9cj(i8>)tZS%^PbG6b5C-*Lqo)sR=a^Oig;bna(%U^kxFTsc)G{CoOcrnSA+sia<$xim5~6Oyy2PD&E;45)o907A8~qJ6xMdtJa}{UO?v6)tPj^&QwdKfq_mVfOUCZq2&*YUChjnUg__D#vzhNUaS*}lHJxcNH8BZ!$xd{e@$MCN)<YQoCt9mPG8}~CTXY4LS~B->-401gLi0We!7Biw@USM*yti`VAB;Kb~w8<0exs_NOY&)qubdIgGTS;H6lgo+lN~^`qO+pc5Jk0r|bxt7R&L0EzowRt9-T$bnti9bLbDhjI<JiR|*+XpEOQw22Urb+$(4btzO$vPeW+~K6<tWx|<3eZ8J*YMSwh}uK+&tG3znFU#!Ms2TCCjJ792`l%O*+12yfzefKr8<1?;W5<!<Zn+4-Vxn&%)Ae2J*ngI5af~q${IWS`g4yhUw%Z7yG(A!8x89kP)Ybsdge3yjQV~RP~>Q!gk28m4{GcMS+9uM)-bG5;fl=lrr&dQ559*a)o-XaKe5wg$^kDA#@;)#%mr{doUq~%XhpI|=!fQcmh3^$eVoCnqN!(CI%#*V~rDAYCJ#M&W<UX7@~3#S4=hx3@~eyhBWCW=6+2Lt`kktAn9P^=+<rIqgybsx#xNuYC!`9=smHtw)(>(Rt^0mD>fXhc`Cbx6NUV(TxWj9pQWom~!r>g{!$w1q?1kc8*|6XStx4sNn@eq!Lf-71PiGT6#22K<2}`RX@cyjkuz>@cxpEg%e`tqBu*C5L(M-ts=0kgKn)lH7!-V3o|5Zf#i6HXXx7a@qoGv5g9R6bKjOstjUaO!r({krhh;IwAUC0nm^VUlYlFXr^i?71G6*U_$p96YC*1syMx&W%oc^V33YrcGO<6w(PJ1_>J^bK}fe%91A@8DrS>g509Fg0&mb5PzzFeeptu}wyd4w1Bv)CWOzIchJLs?_T#W${PpzOpi`PdgtTx{Wvncfd3_jI_6HZ}p9(D*JYAZHo3{F!+Z0-y{O0JPoyXd;G?T>6ms7}=>ylb>Jo0EOdE$by=v9~7BQ*cE8ds#Qn~R0M><_7XGicmSETjq<*~O$;Vpb;b^PQxPNyL4CK`0-i!DQBAV1OWEJRiNB+wNt%Q6h~aJ=8%L*6G+mF!`=w=M=;<GhFCqk$^8K4&<aF7RM{@j(>@3MX`eKN%Ao@KU^6VKxYprjfI2|_fo=#CB`E-n3v%QiF~q3<Rt*^BHnnVw+mGMCg5GSi=_IU$j5WmM{PtTSxml9Uxg2`Ri7y6xReUyWS5V$Y`)FXh#F}c_pli9w`$$9u;?^s{NVNa+yW)?sS8`6T5uY)>0qrg@B~BQ!o_)FBXG|Ji6o+99*?3qJ&5PoKpXb7>=XGqCYSM(#%yF~Y7o(lq~yv(-OSLe@0;#|tfnak(OW>a4F_GqrW#vo#JCpQnWs#o0R5oH2d{}c7W4$zFsSJNCqmpMS(HLJJM{!lWw6*NLr#R?0Uwnq(>N-yFCD<RJO@CY)yjEiiv2)faCmAIx2KWJJV)+Xd;W#^+km34Q37D$GRrZKC`W&|OhR77q+hm)$#3C(t~cWYQjr&G4_I<ClOzatePquA@`qD<kQTe&c!dqC=ual$`8EcT!2+7pUlCpH1(?3`(O(Gm?T}z19B-n^yb=&vCho6e`T;ao_TQf9?j17wg%H%}S8=g&dDu_FGXQ|j=oB|ef5N7qj{G?s2q593m6EW>({cb|QTc^7acO5i<reCja$UMjhha|c7@;v<2e1bd8YPQ>`f9jP)pE?Oh3!m_7VWM{O~0L>`a*~Kd&GZ=p+mXWFO>MfcRA&h<W5BR?3rFWzZ2IpKL&DyvTYy7x>=;=5?K-MG!atWh3LBLr~t|%DNT&?g{kD3jA55Us)RGW7p#*(L2e=I8_1Un>Rl#_#j13Mu8LDBQ-h44-%8&f$Q-(#Y~3Gy5__vl6d}lF*!qKJi!Bj`D(2?7#q5ys-vECec+!@HFlUELBw^9P!EpwKy!2lVJb5)+%NEmc!{EXoRW$l<TryizgwX%`3r1F@_!d5fWnmp$Af^+`%rVL^oTsqloAcFnRb1T^e*b=_qC|JvtWp>1t!(i=ci+fRkkzRm*ubXnUBC|`X&=`mwXm!^`&_is6qS^>%m{#GPa2zK@*<dHZ6$u|X@8|(5I%>q6mz6tN^xgntO=IB<y&?T_lXiu{Tb1OkQ8+4%8Xn(BWk+PDGFU!SMd^M#a~j>VSO+j3m5cb!FLtv&|jX7y8$+udA9qk^8oO@D!0_la%xfjF&*D@ZdCAK++-^t43tu@Vz|mXWT2VlN@PRaA?|waerO{0Ct>X|$UDYoU9zi(|IK+qo?p1%#O|-A-0Hv3_leL9sG70zo4$OmOfI~o(PT_6FUEH1INNb2qQsS)VQ1hGdedMVc}BbT-o;7z7g8;?t#(Rj7SrvuRTI;`aam65Z8PH<ux<98J&sqlPr#JH9Ams+PL)RG=U)y({~|PL^b;QIC-ze`K~`yZ8vmbsXDG2Slehh`LU4cSsGtD_*pv|&CI>*@g@l_$G|BTv$6r#0pZJ&GON4EBY0j593+Nrk<oQ5_Q=c04QFg#yV_k`1&4!I8ZG9x<m=Oyhg~fzYU#77@9le1EvI{ca>RB?w0rnvjF!BrmzbX%2)WrG7mWEJJ${0HriFXD>HgW8I6*O(J7T*n_!Ax1Kqh+Zu1=Ebjw^a044DH$_*5sJ(X(RIm<%mMk+xp9CrBFtfg>YrNYGM?5NMOp715r|B$>V^{us!VWbIN|+%BZ`d%B#R{bFd|s-U%EUL0GyoXqW!rPAxlq9z|Rw9*93XNry&P!JhLDWVdvEkT}^u)=|pKDP@A#hY)w1iU5sT88^&a45+s#E8g-BWT0k(l_g)y#l(HQ8YD6K+snsLe4&3@C$4Z82ud{?4r1oFPN!;V?vVZZD)bWc6Tg5uWFe$!YMBg(?*tnf#&&^1V1hEFxe=5CoebMo=?@h)1K|8rC)L>emMzHN+%cqKwUUUP5oY!zUr&~Z6KSDssP(A$4vd{0->5S7+bxwR#();Oak+b?>C78N80xVyHOrvF?gltld~>9#VmnELQU7#fx*oR<cPgVl=vS(3g-DfPew`^E;FBrJghAA}eJ>{VJwaX%)vrr9SaV0;oFybu70N>%@yM_$ob8|>pfH07BQauTfYrJFx78l-^8qda!lWvRp~C!n@?~f8SFvpm%*}2*H_^9ZR|d0Y&&}^R`u(y8z{OQzF1_laI6WmSXckXt<8!?u@Tk$J=`rWugiflB#&B=FE$x{xb=pSWJig5VFh>ff2PF^DkEwG7*}7G!jEabOiHr&hb0EpL+&=|xW4<QqrCRS+*{JZl((x5EO@s;%c%i;4Eyn8^*>79RHrg)hUFkObuAEqK0WiS&sp<;`fp@$5`R;>ORXK^(K$l!2YEP0lSISm<NcC+*kz-oy;Zqi*+b1;z{aKFtSu?1L*H4U@gAHww(xj@=gy$^yOvA2>$$pMKC+z8p-L@_GQ-0v5*HnYH7K9mQ^6=UY+TbAqWkUJJ_k0i<ae4x~^F32h-xEMolp5H%5{-r*1o_j9W6vr5+QV#CdKeiT1^qr!CBnDm$E=#fQSCdZD1xim?eA=$E5jE@%Hlt~bPg}z;<WH~HC{L?E`K-Yb`&DWra!Ait2AY2iDY{kFyomAduO}z<mx5qNR6jtzt3Xa1zm(Q1pVL}qD9ubW00*ho2?^5I*BO#D$N2-BHqbYS`>dWvml@Z4zqwF1`&_Z@;N2JmB4=KH-6m{f6#`A7rXl#<19_)1As=E$~@V&#+i@ZZjf}65uCUZL<Q+EnA7RcF7-2X>;rSeP$8p*P81u>_Mw;-Sg9sCu6{Z<7#6@S5P?Mry*dqOIhD8$?O3k<k*7;9ewH@@a4ZX&YJs*cwg*=fns!#sK^*-Tz-a9-rKXHjA4D38)wANX5j<Gs5d7@oB|7USxoj^ppUul%hf@6$3mI^8k?RzjlNU{Fy+s1a<)@D{fiOQ!67m`(7%9|#Wf5Iz<#Np2HNbLhLeJe_sfx1(k&tIVq4H}#9bJz`s{@jtbg&7V4I;-=VP1$u%<DLc6NJ+g0aR5;!Nz;3RR%4a@?J_YYqX*!X@wa(ySdyjN2J0pt)FQ4*y4FDvr_J(APjwbfus?Jf0A8eIO7Bn3;dxHOX}NTH;8~bDa!b1sS!pvkA2h@t*^>dj%qo@)%&Y)sp`{Wu81)jB(LbX%xA&sCX*ftSe-j>TuCGd@f^o08l)YyPQEw;ayfA2nt0v7qUCNwub2}RYd|g@*X6uXO-JJ$Be3g1D{KIhsc%QwTO^VQb4j$-C)Glrxsibf)N^RzA!|*UOX&ti2ozl-CN;1%46jwyCXdda12q`f%c)Cnr1VbH^bPrS3y~}IU>{cD>}g~#rvW~|B?x64ho-7%W(JQ&22=?Dx<Mk#APc$)>O2E~Myzf<KkbOl4FuLyWMI04O#>HP8ct$F;^cGeI+Z6V_&=2wm@hw)JE^z11g`a*3Afb+bZ=Wq5!`oJC()=Uq1dYJObECoCj$&1vECx^@{IVmn50!st}@uxkLen57Q{iYGV$X{;o>r4aOT*yG@@HG91?z?Y9-?M51Hy9ZLL|?is+A3wFt1`Z!|fWrP4!!sG-UrAD;_*1y)HpE=gyT2G<jm0WQrN$8#^f*E3}J1TXs8pgnOo49kK)Hq~4yQjvV3A)MV%{~L?`nhK5ky^$It3%y>du(ZtdW0t{^R=^RrCr4S*1HYVPQ^d{oxc3p%iAh1hx1BCW<%~E%%-@UaTlRd+r)On5oORmgBM>17#}VlkpUU_Q6XS_<m}RX0)wht$n@4x<MN5d{^xkmIe|g^n!7Y*?9~F-hF-8#wiDDgqC0Q?w&Oi0{cw?z&W+;)`y(wf{3tU`aOwR;FR$aXXZv+>1VSQn)qv5)$+c$iNbKP_VsE^$9S|h*~W~#?QYw!cP2^+msz%=pQCNRkef|w^tK?5w#TM|?Kp7x!FeAT14Oh=34OleR+S#&{wS!LP2Ylt_P6v1%nmW@i4ug%AuAmN<&04KWWfu&IT2yz{@8{HhwnS_YH+bA?QgBo)BxHF=v@4<*!%5HiG6)2ZTfJ}0wdFdo7(Uh4tIBfQ^Z=0-g-AP~!s;3o}eh8qZ&<-8MdBd-ymo~r%(d$Gsc#aLA!LOa>dH~|rk(%FjszYV0$CG%w+i;`+?q4D8@&L`WyFyWD3kT5wCn$C|09nbj9v+%muxe|F*<zay%7qcwMwGH~9?)d=I<$BI;%scvd{&j++AV__N<S!3+xZ_q(7`Sag@(opE>f-)F=akNwTs~AKqqpVl^O)MRM^!1eCCc3pvxr4Gy|jr!^KKUvh}rTJdU8`e0@Mf#M}Q~v5{mKUJ~g82^VgS@>PpaimWO|5}xobMtO;D3+lnY5s)Wq6Y$|a7MR$jFm$+oFiQ@&VkrShQhHK<G{muQ`{4yl?m~?ZeM4}aPMvi2&Z4}w&3N#0B)8G}Pa5>*tggxLNBO}q=uL4E=rGZgH6^olPw?JJc6q@d0NU~VYTvBPo&vH_L6UMIJxK~Vw*^J*>e*c{>wYCrg`;M+K#%Y|Fi=QEx<$I{lIaO}vWky_lzUr2$1W&0)(@w|>vn9pn4Eu7f(tFGQ#zR47afFosKDKuTNB4mi(*?qvRX&7Up??ly)Q31<CMkXDFZZs2EMrw#AbQIA@kd2@KJyD3a()dPkWBkrCDWeLb-X+b@Z5{cvr~jA>w--c~NqQ_Q4ZnXTPDNGy*r$+&)d|E;gw4z!+B?91k@SOQMDav>9n(0sY6nvBS;mKX~guzJN36T)TU`$Z)sbfa|6K)!U~SbV3lA_!3)T;ce`%zHpAmyh-S3WrP;?Uqis&!)#a#ELDQF6o*&R_LvFo`-A|A$04qp1c``1c532a<2Yx(nv!|!n5d8wC@o&TB(~-9o|k}~X4GGINU#`}apXIM*vghyJPCHIzbab?-<&G}0MPt7lEyaPp;-YhZp79~r`cWjYfbp;JP2<`p3`-$>|rZfaWE!hWRODDyj4@(Ci+rCiihV3j^Fa*fl%A5+(I>tvi?gL%AJ)<MpIHU-CDr`C5A*iqeRn+f`QX3bi#nRPXi-ObO}ovJwVx;Wbs6uC9QPg%q1w*U;@|fLp1Vf5KV}Oq$h=WT~}2sDNTfSK1jo~*kN$|-$EM+6bxFx9^IP6$ohQ@sfGfP{@X2Iw8Dp)vZy5PVbG`d?#k#jOQ-=#DOotKfi{iy*o0&usx^AWOi0D8R=J*bp_#-1{30_HvwN%1GbZcuQ6hoS;c<j>P~8;?S3a7IV&I;++z}9>`ihzL2*rc|Fa=I)e@%8z;0((Ql&i=p`uLJ8WGINWwOP0n-3_p0v(-}{Ajz_;8e<(*51cGKfOZ3WDO{l@cL2X6Ns*qgy=x9<ch(<|jXsYU6BuPN4Q$nnqF5x&UVk_VDQE?1`3t6Pv6;WzL5UdgwHBqmV%%-y7rhqondw0Uo;aMOjU-zguV8N^vai9W3E)6Zr#h)KBCV2|TVUZ;<U=u&5aNok+8l;jqyISqn{a5m#km{eo#bBp263x3AcH=$TL*MWK?9_OW(EO~DlrrBML>1ttLpWT+mnv#3>z_=gl+z)1?*N%B2CjYP&0ZenFuMYbmf$dO(F=xtClGi`U>ENcQzDDG6*TC#!;6;1X)y4v-fNwCYXc{2UQUG0nOjNun3t+?y<`wPRRv=x_sFXT4k9Xxg4(<(j@(8(0x%@f-^6`BM75|=S}<J2e^rI7{IeK27a%KAbM?`S9f<h{Xb7gam02{?|H_r7sqqL{0g#RWkO#Wro});0rBa9^p3;WclI3*px%qR9uHCqT@*+d@V9~BN~=ND>wG+7K+zL&r9^A0X>lsG@vy6%-^p@cVfjPe0ZiWSOG_^Mt6}E-btRUiMk6>UzVNL)S5SQZ1-vjP86<7l8-EJd!fDsnks%uvvK8bkfN~X-^3`1hh)+@j`^+`GIbiEM%V9s9B^O+4M8iG+Qwz)pt(nE+%<p2(agtIy%>cQbRN~F;B_<<fcV(MpKh?a@nL0N<@lmaO>F7u*G6{22A83(dqOmb(Zj$`m^u^(augBRrVau^m(4T=7{2m9c6Dr%`)3yT<a(d*opCB+qj6V^S?!rwD5Sj;aV}h<XwWAp*;W23o1dFZL++tmQxs9PnvKJx<K-2|{vfoY<Qw#h$<Y0&gMS^Tc-REm|qb5jU)Pf3Z=eaHYe5)~x?NDkibz4eg%FWpiKf&0Sxfldp{^(ekxaaMsKK9rmeze)HS_!)fm>s-e5aw-#3MN=3j5A9~Of2LKbqTf~C7n6Z0ZP4>4TO-5)29*}PLq8deM}r~5UFZp4waz`Q`0!SW7O)C`0VydtZwMlHj%k95hM{FWQ8{F{QyEqZfTiEap@YwetLY|8E;l%bTW=aG}m&cZE}jtr4_+*ZPGr7$mlgYH=d6Yl~9qNz>T4o<w~)aRBnN_W3Y;+z?d^$EOc=ybt%cLYvL&-Gb5CgS^ZZg$vW@yuPl5;v3wr3Sh=wrrcm=>BE5H-!%{g;a7jbja09dtxi$a{uR(E{&sMkqhgy&115R~m_q1^M3C?yYwa3*gY)}4HXM3>Q2+MID(-&3ChQzdi<{px+6=vqGXjq)){En=Q<NOLGy$cI<E?er%a^kBR=VL#;+G;7wX<y~ve=U<kaS1`}l5rRSUFl9AIcnO$BuC?00%oysF*x&lB>a=|*y`BvuH&IihC>rfl5EU!XLzs2ze=K#nmkBNba8p1AnA!}RA8Y1R<CA8IBUF4GE_7Spp{*WV`M8F*OP1d6#Gpk11#`v6q1qO3;+qv*mw@+6@OMc6IYP;2^l8Hm$GEInp#VvfdoP>y_f_#e$1FI*4ki0c*LI-Za^q9#`&lBxmpvB_4*%&-`;xcIURdnL86rns~;h$DoPTx_XLo>;%BsLC|qkMfTHdDxY8-kS5C^<vIH85NNbB=fz^^>a-}cEO9Hj5Nnh1e9U2HH6@d9h@+)ZfBzqkRB9>=1k=ERezmAXx<PBdud>Y$?h}s=MFWXkhr{va|t*jT68Ts9i4fLlpVDrSC4r@7NQw%w^I`R!dNJPZLK_&<)7C1L}uFj-ufK>0%;)p>FVzg9Ee-yHg|M^U?R2edpz}52(K^DYsvppN8xOzve_Hc=GLRF$bmjZdmAS?D8eCt_U(`m5WM5m+?q7Cl1&x0_{WjAG>IPRFbVZ-GDMHI1H(gk%Y{k}42l1T7X*diB8|9xQgzXtX|SPgNHK@OQM*>K1Q4q1g!SR8y9+t(~(PFi<k9I*3Qf#ZS{s(?oH?yrG{lQY#6_7wZJ>hAMO7wz%Lrq>HSAcyI@4<Ovk`C2Q}^6IeDP#zPj!CpTg><T%z!VNCVnOlELDTVM<W&q%i0G$XZdAlU07)7^cmVs}dtjYUX{gLlQ$}IHNAMaX+?{HCkMA;t(FFsVl0`Ahyz|2fN`p*E`$BGy`huEwqpu&Lwughc1C*Uc-sw-Wr#c9A037Vo2x!&ZC=0RkEfkd>24>qDLHXMD}C=J27ge032k0GK~DD7tqQ3<J5TqY}gQ=9K)D#`Wsdym4060l^LsjPVFBD)<?MEuQ1Uk~cq!si(uiK`yA&&wc#PR5^SE9G@e;p^1n9_So7;p+f7voXl{TlqeSPOR3~$LBL331fUdzv5D0EGqcq#_B%s73UYED#BFxujV`ipP1(ajJ3RIE*N-W9y}7<(fRB5H;!1_^D%pw;*h0>o)2d?C`r}E(TwIenU8*wNgO0Gk>5ZQ9OzL&?#MBz5iJ{HKTrKiF3h;i!?|QU_3MX~J(mH+K67{ba#`$|O{t48i>n4X-8&%FsN&bur9wGVsuMJ_X-Mw^B_fGU@mVvQBrxZ-rWT}{6K|*n%82L^I>=-kkY%;E0~ozdf@D>1#QVFHb&{Dr)GRCaE_=}q0Y7KhiCCVY8@x=wCru}RfbyV?Fi`0KX&bkWF*TngpJ@qmghd`4{ikS$S^Dmb&yY&*3Yh}H-bUsSa1$XNHmSkAe(UJ3bwt`h{#D(~(N%I?<b)<rVkbxs*8H#Dr6%jQHfU-!voU*$j=j52ZmT5djXbRrVQ;W7dL`3_BW9#tisxJ~6M6GN4JR6ByvDcvI8od$x(rL#ev4|&(3@b8-ASxD7A3DFpf|W~8xZTD6c*QJ?1HYhv9M0@U(hY3`1`;O015UmCF2AjOF)AhvnoeSQz8o&=gC9*>5XCIH-u*h;UW*%ss>V20RA&v-Pld>HXi@I3Xz%th*r=tHNp$0va^qgIX;|5NL++^DC2+0iy|)sI`<HfBF$fbO-7uD@q2zW%#A5wbw=PFLN1RH9%!&5TPA!MZx3WwaU_PtJ*of?2Kq+=N-}i{RDK0*Aq)3~&U4A@sv`8!DpQ{kH5jxORZyrB)j&QgQ*3kH9?|7>*ZtFy@KTrDLIyshc1^nc`#|QdU6MiiIs>?W^&!S1lKKM7DgS<}N4koA5~1RFnk#8Q(jfpM?h7F|%Pp<Hnhi-x92^s;^@g`wGpX|yWE0k#O0TqfCFzy6NuolEA=i#TtSHX>r69xYk)2q{GUSKW3+rHDP8=BY#)nce4UU04cle1TDH>Edhm%O;F@1~=De-Srrw|9EI+G`%;7N8lQjll5!l|+(l1!&j_|!#yWvpOtsaZGTJO|dT!Wp;i6@*Y{@=0x-Ui@vvO>RqSX>mD_?AnZh8FtH-+@WyIauo^WvIV6<N9V2;x+(*6h-pIXwsxL#nuFvFxz-NZ%#FrC{ZcA@45JrL!CU^xFg%h?p0utZe74X*l<ZQ(0aPg(sJbM}+}5jsAtFmPUiP`mLMbntccZTsWab_JuuaDU`CySXr_bn9>dB0L83`b{tocYM11w&e@%?{hx$8G%mo^m|W9b5L7{0tA=gc}ZVZdi02WkMt7Z-C*myflwEA!oqvxEVR6?}YaLr^?l(^b7G$2z94wz3|;@S|8{)<q5IzN}75I-Z)v>Ok|HX$}bg;wxRm!|M|vzlRV(Ywp3TwY4LS1-Xc{HBSm+qu&t`>W1vN7?!|7Y~vHV5(t;_VH}EXmDeNUpd`WBg#`_W8vn~D(ekL)Srj~L$c29Zwy|9MH7wSwEy1%XC5uHdv*wJJQIbG4xXVN(L>ODltJ%D~f)Zq1#%T<`CWeJkZ+eZ<7_D@0qLOPrE3(#WT$9z*l9o)FUP+?sfnQHg)d5&wL?S=sld!^p3R8G@80+Cgg`FoNzdZVY7^&#ZK;8(TBkdy)u9h&JAYRQNM49z5(ih!P{9bV3Eb_#J4`$`TWH>?@oYoRT@qwvinzXM&RPmy}j^2`Rkho|hXF!67g4zAZ*#kp|nAgDavy>F6i`O|2)<r`b(MqG9tMJ)Q;I%qEGyYbDDUP9#PP>jD&hje|M}iJyA3{ox8W77jhBM79n(+|>AL}FITDE?QPSGAR^u76wPb43qrC(3s=TiVqcSu7M;#iVuu00}319YMXTfLnWF#(e2SwD`|WixQm+Xz_?Yhe``2;K;Djb3~l_I#gANf8y4!m0=Mj{vc!E^EEXl^(T_0|rfNR0q}76kZj1BN=>idC=e;)+EvH8L$Wj`Z8Y}0Ke|aP!K7|m&$nZso4y9QPn<`SwHh9OjKU~nLkE^_1I{$fKw{Cl1es5zPz*q(LRj<b}Pf7M3Buz^CH{f;b=l*Q)gFj((|5puGsDHGiSwZk-!7D$`TDYM+YUS`{C^OMynG}gdl8*r6UYlYHgt)t#R-shnx;u=CD@1B0;#q-aUb%n>CmMAc4&x9j|fqe4^ZxR3JL8!jNpqv*18zW+b*vzAU(XcS~0(YD|>}X`+DQjQVcVVs=!q9l54z9gi^h`{F&G0mO8)3ST**th9H@iJn?L)G5LbG0AD_h75)T$>V7$AQ_dx&K@duqP|^YiPfYvFn~cB&*&wweW!!QJ#0eoRgj8&zekwxBER3lVnp4*hsf0As$dsXwnk$}$D4P-z)V4ZO(yUH&y%Qx2$4$;Q^+D-q-|Sh-`0Ve>?W++ay@w#n*M@v%>|Pq)WfWh`GQQJ0ebn8X#`fAZ!U*(FDsLh!E1)0B{e|F=J*<&i$6ExuOQ2|G(cI1@d#Ln?m1Alv+mn?Hk4}7HX_Y}AK0Tw3jogH)(u2i(nv;KyxfIPR{;dbx5VT+=W>qvgc}_=<)K@HNXx#)Qh?ogcmf9m&?8=OS?0blz@F3Krhbs0>OWnH-JbIlBNtSaRwLi)D(x4;2G49HpS_!@-VY>gG$2OhzQv4BwsaGkz4r^amh!9l8#Vsx*(OwdlK+E1Unx=_PwGT)7^N@B1&2HYO0Tl<&#Z+(FN{<ebN|^+q6wH=585d0_rQ`RyGUL=?0e#t<;l9)344Y58%6df8>zA+ix1^J{1E!;ff>II{4}8H><~hzow?LnFo#mlmUHlXl2Ry0^$D(yfS@GK@rsVeIo;yf`hG1m@L-qZ1sGyTmoiq`Z^{u1iH}mCHr{jga`eANPMPr%>SOOaOV#wW|3a^DH~=U-aY{4OjnaOQY{MaH%G53;-lI@}V#%lJZfY>~eJ8J(E4lY|eg&=#iTaD~f5%<gXBRsk+~5GDSRUN_Cbw4oHtlV#kabXU-n=Y^3Rz799uh}*CS3;P_4HZ9d%I?_Kskhj7`}*cB*Bx_l5WT$DZXhFc%l7=Hy8%25$8{ULX^j)9IEI5Xd9+@|9grLZeDZHk;a5JzZ(H!-z=$B*<0!(QTGXFcmnGLQ3HvFw#b4YmAqff#I4{x#m<(db?NiDXkr8KTCZ$nGRUp?_J>0dSG)H&I3?CKSE@M76S`KY?d`y3ND~#wxFq!-z3zJ<Hg>uOD<t2v7{3_4A|IG;(8=Egq<oeTv!x5@tXvD^<wt<0No0FcB>^8^rcM^~T^QIpl;ntSm~(=P553Kp9g%Hu9T{LRC!&vM;*%9~lW4xi6UkWJ&*aB7H>nUG=#82tOgg)G6!#Ak0;>2~p4eGISq!uNjm2V7s*Wr*en%r3ex262b_ER|3BuELn@iCDoafSkHN9cN@F`+&2vm^@LWY%LDL8O*R1i?aO2YI9D!@$kr=5X&XQ?{hOEZ`ioDDi0T>LxU(wc=@*$wA%O6|x2^?Y8`urGt*;BB7x!@=ocU=_A)d2z`*+j*2#h&q@sv~xfWaY)m)wiHpxh-(hW#^F?>z+{Z1r0gC{+HkT|{MAiFj?TslR^)~v)5IP_@Bt%Wi$TmSP~v|uHsV1vQ5e1llEv#Ho095h%4X<`C7w44BtC9g*N*g^Ny*DcjId(^iNp|F8v#Q~{$3zS;ttY4`Ky|~IvcRKDnW@eH$=5>!=C!2>^ON$#HrR|K}%R@(hO11rQVWTOZagWNC<qYiok~%Q`Wic4D;!@P?Wq~3<}(piX|U1<6MISjlB2(0xH-L6%>34#-^Xn@J6=6G1Ofwva1#W0lfNeq|(H|{>irqwDMTbbs)|x30Tb}m*(FcD<@8nbun9Q8NR<iCqf`_2?0wE8+t)LE~&_2TdO;EmZU-YDI#{`riWMN^t%k;vs%~9WdgN+I<kbZtUFt-=)#$Ga|As-R(Bg_pp1LPJ~_|*qZ2|tq4GOlfVHnXFsL5nKk`k@u5KmLWe-)Dis47Zz^{w`&~%>#S1uw|;tELRRjb*Z7nn`tMmYY^*(sd#@P{+(+CAn1A%PRK1eHnrMB}x_(*P^f9Plal^6(P`%R?+y;7%;}fsA4%$xaj3S+^awkCpmtZuNBpm2u#Y!p~QMlSJO}DiHRXVv~de=W<?ZqgG}D+C{<aJ4pYY?UjMt(M0=z=$V(qe+P$l%usMcsw53pQs~|q-X^hN`MPXKK$FQRyLXvE1U?ARC}0>6)-e%j`x1yzSQ~4B-yppyT`u<QUrD403lI!QYk>ahouj-T|HhFk9b8ZpS(j5d9h~Umabgv~><)9a`i#ACLiSb&gyPE%GXNa!%!jVzI%?0Tz+=Va20_7Nx(<Dse=BAuPbboF#H<Pt1`Zr>ZOs~MQUeLwiCXtqq%XLij@Ptu{Cs&md8~(fQ5^yyMnD>?4m1rdr8C99f>T^;(&s*x7XTg$n?+^g)iGF9NctDL=DY2B6IlEfowkgjSmRdG8Y4I-BK|BM07t_&7MG)HElx>I!0{~SA)qjkeuF~e*__JMaJ;eApqvpEVEirn5-OM;JO6-{;+@Z9jO~Zj&x=jyZU2;nQ_0*js2@f#1kKPq>UFWz3(XH^@HQ6bew|$|&fJ`P<?_FW=NvPx*q|UX2oEj517C$)m4s&O-ZQDMF(;7TqLbORlpkKJRVU&5Czj0=j7{gzw@My+n^b(CE~b$1V0`FPEm(@I){WdC5dF!`A2e$%Me;EZsQ72hPO}pcR}hP%@b{miCV|fY9v39g2$KwyfcNskzPx7?#?oq!aOTnHo72H*G8)~oz!rM<%N_#nKO~3<>!1!2V(TDNW{*OvRs!dVjh=i6APazGfj4-vP1omz8!lXPbxWyy<p!10i@j_f#vPh;8V95AI;wh3-oHp<OgcukHsTkuX^ePS1Ow%`y|nwKl`B^G8G`G+v1o2mK^+HVy#20a`XsP3kk@=aK3KMvBX5JvT&yEaUa_~>d9&+7tPiG5(<I}Rk}<d*VXDS1y=9#&96#BRKSs56HNhn1euwXpUg)lihd#XPnd>tU>nqc`$Qc=c=Q)&Mf~a~$Xp16@nQ<!oO7!N@Wi$9_>hWHEZI46`fhg7m`m8yCe&M)dr2=o9P$)ORbYI#+P0Zn-(@*eEOj2+3IHsm-*uSSn1TL)GRxDxM%6jq<`~v{Gko`Q4^J)Mu=xI`O_?|mM`Zlxq)!<YH(>_-(tm~cRgg{OTp43Ms`%72PdlYa9e+_0$>5^#=`}hPlw+xuf0S{5vXL0xv089iw&t?!STF%?na+0(he(+&2q7{&#Q&SNPCwhmF4Z(D)An}cjLICVL%;9~iTrdJCx+yM{e+rzkM<YcKmmyYSXTZZm(|dG2qu9(%G@TLqD1I`(NT$JWKA|CS7&HgOM}Ltg>sj^UhtN)bkeC36c=8I7Y(Z<SKiLcUgkosP45*DB+wq{CDkx8m{_B#{xqm<|<p+l565N7;19T<JdM5~6po8wG{P)m|lIj({sch@~<Cn>4=Jlb=LFkZzkWPs(MwY}~4Ao{QqO!!PgHTvl*ViDl#F=0T39VELJ7Z`IqiGlW#&?o-5KihFS_-;Wya`?;X2X*oK@RAM5A-Z7vNMY_GGHOlgD!+tGgn$VH^efh!l{Tft>mC_G4bGH7?`pGklkie%IFT8iSstcyXNM!)cYD`;n<2Ip`rpw4Y0{<&ZLc^>79_!X@_bWWF8q!0C=a7;u@1phzs%LW~(IW=9_QJ7A$JJ__}~P>I&L7J#!B-b#=EoR!LAy`0l|rP!?M)Svw<;b|ZLmfu|9;NMp6nhD?pEVLb%}tcVvo<-*2ztJ;A3@wekX?d>&sHZ1=Eb^R}04n>j4jH*Zs9HM>CqP5kIpK2dp4(d?43ve=EeeR-dm!x=BEk>Gm&(}+X9RV#4VFO}-(R(DX>OfdEqceoc69Lp)Tqo_DXr#Q!X#B)B+ZREa;xc&OrT#zulAxy0)t2R{t9%8Uh3r=ck~pux)gVUN8zK;m?YLB~@F9_0Xyr7YB~ekweU=keGUr~%>8KrH6gE^!wOMjWEAty3R^zncmxI=V2yrNdL{nrLm7;Zex*KYWL^@|eqF4;3)F86%%t_M-#V56`oUtLkX}khU1`w7oUETdcJXmpc@+^K{CECu?;YJINl9ZpFyvfcAy>Fl^+GsADKZ}nl7aaOPhIWFWrb(D;qGa!n{$*z6ggCdeFRn>*^MEg8VwsPLpjm*Cp9QjwJ=hHLY(}@lAJAD$L|e|P7ARH~@^Xgw7y`+@SRN4L?1_9?M6HqvhQmVjY3dO@5v6BY6*Ea71YI@%c5!7)o2}x)C9B3<6{%#CCG8es$GdvSY!IWP6DxiAG<@?hGVx0vkVXth$V8h3d&=9i`$o_f^=IeHRHAZ?k2@v*?>`7xeF#(>Jn3Wjjrz}`G$f512x7K!e<~};5N5_4m*I-Evsp|Ra8tV9#;el}F=jG<ffmm6H`M6DMmq9~In}d>^FX>;l*gaV4z}Y_aF9*7m(a0RD^nVh`2HX)dJeGVNJ!I=<-Z}kO<sN=JTM7L^-Nb;!=W!OqcQK4lP#b^^8c_B&d7hsw$aD-S@4k<WsV+BAkuJgE~8cKBnQ2y0oO6k7T%m7Ajj3ZVb7e*1kh%EM^EZDOsCk0VE^_S0^7;tt`M3FuExw|*uNBUs`IqSu!|7C$YOt)_M3T5oSa97v0vibG?O6{jK0e@1tNp$Rx3MV13zqoO^zHgi40MXc@=2r$&nGaQw2goeBtJgRdnmt>u)Scxgk|hgoiBTQ)~!;qHaF_*3F`1W+tKXR;^Tpc_@_7f(Fv4sE&X34rPnxb5vY~ZNT3NYe9jkK84s`DBNfbe!%$9bwPm+$y{KDS8sX2O8$IO3KY4eSkDKrH%<!37lAFX3FwDF6p|7mE`lfrnA3m!fWSPrLKN{b6?`X#E}Uf>?=1-cD`WEBM<JTj$bN#LoeRlV_g`F8y-vIAC=01)QosZV`uQs9X$VV`iYNXw`a?4^&(5i*Nk9-a5&SK%n~Sgyc$i>7nL$7@Q?NqBz-hbpQR_K-0%yoc$X8~+CkNCSqV211VWb!@7c$hRrr*<z1^y<*+<^!k^EB64uT0U^P2L#~(L+Q(64is`)!IZEY`t#3^!vTMLdfF<EIq?~B=7%n0dzd?+Evvm;i&5UaZmc;qMz0M>Xp&`1beL?l`rY-+eFxf7lPPQ@1mzZA15`sH(30{;s_-6#2Faehw&!$gVljF5o@FHR4*6#Z#SY;&fRaY<*auFA~3C@NuUFaX`xk5)=S`++7x){Q1O=yN9RlLW!+UoZF{wZnbZ7bRj9~XFLn$F3V>o<h=0KUpk?ASF-IQFvJT4eByi;-W*`T8Y!r-AB!`-CX0d3gl1p?psOcsPyc7&@KqY=%Xb)?TLV3q3&ZHThEibwV*f?gri240Qxf+fn5gVTox!i#5tqJ#Pi!v!V+1)Wv(lE8kbHX4NY)E$ObbN5uIi{OMy-#hVlGo-#KO_Fdpx{8R%AB87SwA#eicKy#cu7y*w}cPeXMo2ZJwU{N8i@9mrOJx_VmbW)pKb`BGd0mkA{Ik_FeR+YJEN@uB>vnoL;)VVo4fMw^93G?$s`Zy(W%Dmofy0?U!r)P0LbmOxJ{-be~0(QnL7F*u?c1G!+LPeB$3tom_k8K*$?3F0p#S={Kx-)o!S3SX%Ox!2=9Z7VUrHhw5dum?F6qBJ5i(9D;7nH_@86&E>i*g)|4yZJ~_;gd?sI#u!zxxiq4phGMABq$faPl%X|3(<!22m#bs%4%(adNLx*OiF~n4md)eO)Qvw>FCOG1=aVV%96$zI-4P-`>_r#hntQ#K<>&B`0b6ox2W(fvKErSQb-3Xzn<+22D%`DDXl<8~`KkV_TtZ7><lUQ77E!m&5zo;t0cWOBQHh9BD$X*gvusd(a)TRD~VSmve11C9HcR5cLv<nqz2F6YjNIVnx?M#a#H4m@>`R7)Hk-@D*vH8AEmdfBajU=kZS)9>t!u~=fFJGdN%O^c9&PB5&QcDsakGm`E9nzIBX|Oxu!AS|ROqeEK5HWRjU@tKTn8a3v+&ls;Bth=mHqGrp7E~~*ZiYJ$7E2K7K!;rbPs4ILY>HFjERr~gH#H8{p*<wrgMr>@P$a_YMF)CZp6=Iv(bdGQC>W;&7V1SJXU(SjbSM%l7Ce2(9}X%wn-6Wu>JSRlwu>uR7sn<G8qZ0;cJk!a5&Pmns4>xyfo3EeQ-&(3{cV_LtU{ZrGvsFmRv`VeHD`vorz1`Kx1XW*N3Ha1Jti3VapkL+umF0%5@Ag6O0iiBe-7Vb8`U$uZb5-^|FocRcg!KUVJPN)sO3*2%?F-2kD621%)5i+9j+K;p&q8JI2kgT1mP-75mBd(=`N#(+vVm~%X-egCQ;uH1!f*IwvKB-R#iA{!8fMHgghj!j^l>F;+9@BPAyx|j7!C`FGR`_nnu&X=8(}9fM>9D0z0!+M$?jTSXrEFx3gg1D7p_Cyk?4TdCIW+XHsmiZjXofF(e809st^(7`&#s4qMQ+7KUY2o(JHu=3Il3b1PCbYhkFjipYab;DoJMe!-#iuGQqSTd}P&93&On>{6JY6_BP9SG!~*b_Epe1W>iq5S%0x?vID<rp{=B8*wh}F<U_NM_ku2j(7YF1w$>M0ndns-l8T~!u6{!;Gt;$d;*|~_L<q32R56_9!{dHvXJ8G;wAF9Z-%zsc_E)Nv<l^C<|L%_w1(RCTqE@yl@)X1rl#MTVqx((cDKfhS*>;Z!vH+7VAjNnCdZmt8L(urYB|f+Awdhyr&!hH9iaOwd_f*$Ly*e4J7#D@*<=Bi-eWAQhH}nd6>O7|5O;sLtbD`=jb-h*1wlbv9?AE=kpFL0=pSQ>LitXpzigb*IgDIn$G_qYc%KBY)x6(3rf1$(`XuH}k6P~DTuLH<8MDNj%WGyGv(#U)?e^xH+f}HrQqu=OBHU&G8z~+0j9+Fy{kysw2HrIfR%o?Rg&dXP?>EfPb$XNT&@5Mo;tLv?dT6n*G?jFx5DjuZvE;Hl)5U~cUIqyet^sQQt7zMhNSj<7IGSj8UY`Rl*@K653cv%k*VtogUVA}eAU{bppoa>dASG@YQr??ZP(MRQ-h;P3EPAls1}gdKwq}RU&?N5odv7e^GztW^o^_$QZ3xng7(Sy&{oQAV(?Dsd7I|eqi5Va`LXIQ0`&3dGIbu2}yEX-@e|!R%_jyu{muJbsT=6rqy<{=_(PW!Unc`h&{pbv{hJ?i!wHYq253aE|b_JRjqbAHNc^ymvw6GQqH4{Lu3WHt>T3$Elf?xX=W&}Zp+U>#A9bev*M~?xx4-$n>oalpE#=CJ!G;*}SPUSpoM!@mEBZ=Z^>Xs&wS$d74W<#u7tHh(>CHldFNLfTx3=x0VCYxJV49t}T27_nO*^vU03<0hZldN|xm`L;Wb~*7}nv<;!F%StjGAR6>V+Y7LlD+I%3i<zeU!Ed~o43W7p&{GY#Jyu*><D@tYbyU%t8Ri&DVeM^&;$?GIT1Z+bxyC__l0$Gpf45D3~5jt)V*0V<0G%Vo0<mvOQ0aBB@GbXL8rOqLRHrGWvE(F)BUJWhpe)$%4DPtUG=)cCJ0nAe2h3KAtRU7@(YGc)TyI4_6>ISs&yomB`$RL@)07eik!L>Czu+#kWt=MA5$XB-59iFYm<{)exG~B(Qt-jq<yd!JB1g4z~=4H91f#lN*j>w|B&m&<iYfhw6}boC6|$6vW-m#|0)D`fb@tNm#1iw@ixv}&vK0PAKNNMg97$n!k!k(P2x_)$1>T|31C2z&G>vZaq$R~yBQvGqn@@x$=nfTB8~ewe8<|K9dL6DK4ea3PYUy?n-;x=-|K}YJ;}-$pXb?=q`~VXFbK$YN{}W*9qR?Ki1WiJ^x+$G3r^J|E7ZOTkzor&^Cf3vc6A2%wu3Q2l<u>Ef<9=}HwPr)dE<K+*;qgUIl@vgGlfGa$aNr(fuvwBm5FJ0<5Fcb+~i9(?PDv=n;<gan8$9eQK)`F-U?QGFDf9Sv37TTR=Yal$;FWqkK6dPA{}ooxfd?p)wJepyXqtk5_<>A46QJ2;^WN)1s3Vrp6P7#?2p5vloSW5=XVtQdD!I&%m#sPu}@I_(A+&ldRm0Ts!6T$Ur%Zxbnw0@eJ0g;)Y#pFVozl#%{V)vQaoP2_4u4qKZ%r2b+&C27*`&|dnNXf(1lcYs2?;rD~*s?s@lTJ!`=#n<y(lIJA`Ms`0-|=y&LQRBWFDyU^FS%^VACk6zB`BLPl;g<#o*OkXeIA>`QbuP$9@gn=^;d<{0`=ZK5L>;Y1^~Nt;&Y>9rNp)4VR-00s7CGep={3lhoCf?-D^LwhPT%z`aKA~iSy#H4LmO<6KxY<ND+7bkvcn7BNc^-m&Lo7PccBslxaSi_DGd6LB8L*X_;7*#mr7bLh#+RHc54yy4ZNcmww-(Ky~fx44uLLurW2vLwx$l5(a=e0nA3>9*cO`JLnl~#oNtVqdaEtZN#DOnfzA}z6MJS?*#rVgUSN+#i$BLUHLeGgp$k>x~(%tatC4@Xh373-h3aBFr7aaYO?b_srk0!30+7HmuZdyySwIu*{c!p+$^`qDHgXTPtAr*^FR24XM+0Zo@rcG`L1R@c^CFsi33(U(kOy=<^~7zas7lEErq5mnR@(@}12fDH6{Jfi-#a-e(9MJ_4~F=c1fu!gQRBwD;Q1ti84Szke*mXU{4%Z};$?wDAPImuxZ_}0&ufTS~bobpQN54OM@wMcFfu3SLvj^sxh0?fEEyf_$%^%NYF<<liPEjbqP^(m8iKow!B;jFKshY_f#uA<&j+if(AAuZY6`Dh>X2rm_`FrQRB_J`y0XYjWck;~Sg3tuLK&Ep0)X6&fSPNLtEAZKA<vTsz{yH=o6vJP@NO;fW-IDe=fy5sJL8q0qk$O4F%JXF2ZB$1Da)o%e_{5yz8DWG*T?mBY<Xn$bjAP&J?xYMYRsJP~+h!|-_i(9y2*;>GO3!$V`+zJ@ug=+G81`}ZQtP$T!j(d3m1jvzyaE(5wGx+F#kipbhE!V}>L)5;90Te`u0(X(HF#CV;1J>CiGNqhdRc!8PL`y8XmV6%`F6i6PiGN^8p!Du+BIqPkd579QMoKw~jWR#dzVta6vbtY}zdcjmCL0@w^jxQLix2pCf#=JXD<)H3$IKNc<hr5I5DafAJP6w8;t2i|yA$&T6cj|Y2O>xUf>wTlpanG$_F#1SN*s8r35*v;Ie)EIl9<RbX}`FYexVC?LwZDz_@?N#G>cl7Bn40(Y#1}ijwJf*XB@Q5bu&bDIoVK?nF1fBGsMI?Bv1VYSgdIQAW2Ln_6qr(U3#^Xf1_RD?A_K%t}bqsQ|6qtE<1s|-?5iw`=z?MNJ34sItV#qwrWh2uPs~WJ1akg5LKdMlvm%hSy`R_yn{5FTyklx)=)gK6H$1or)YY7F*CQ7r9>aSs7&leP!G+=!yCxpm1>P23G+Sfc6&3nxJL|m#70mY3!w<tBu&;cMamiaS2Kk%pf*Dq@V|$=$@XsAb;28d^Jk<es)fAT$ilEM_^Gp7jXFh3`cGIXhLkX^I8L+(BVj-Qj5ols!3-Nl3e_c;!eH^~Qn0^{9pkJG(BeU`%{mWG%(X0l??gKSWt_9ZGK2<hAMT5)EURn8?qpMZCvnkt9(ty`Sbi&qxJdh>>f39uUqQMG&V-e{h2u;k_7FpL)H7D>ed6ppK_^6594OL|JMD#<eMh$_xa>QR>f3h;%E5z%F6!6PF6RvVj!r%RAd*N&Srj4?=m*I=lL8q|;K1~fz)+FYr8F8?^APYm_XiuLjNYPlSlTybl2J;K8m#L%Sh0x6^*wzjywETh{|&boXY=xIVF*+1)dPjPeL0XPTUr+<-TkO;&=XX(wQbefdJxpsPzmxlu=vPWpd0)BUVTPDh;zDQdXg;ZiyEsjaj8lYcb)U@-4?f3d>NVe(~?!SBMO#fFaDg)B-a(W&dtVlY(`%kHGgASD8HHxZ_^cwC`C}*vJkEZbjG>e+T0jybZa{myH*~Tz^~ZRwUolEs{*02&fqP$5ElK=Y}MCGm^DCmyrut!cPz_nMrrkg=*iLfC;n`oA4$>u`{YV}<wJ&f1u?1(Nk^DH(8$TPb(|~OeHoUN!Q~y{;f=9MafN~v*Fb#v%GtZy3C}0~IH)OqtZF1U4_Ey>FWc?2rMR_3t)w}6w#8e`MK-PZLKP9U!znUy%oTLgCywbqM53~{rSvMTbFTwLWZlj-dClT{hofSC(rzS(v!29w&IG;R2~8WcLM7zW=^_Smb-3RAAsv)hIFy8<^qY30&QTzNv`B(T8M&5;RZ7E|0G?5lDj&pV3M4%gKKw51_+!9ejzQ&5rc;O>4G1<3e4WA^UWh}AuHJea1ug70A&N(3tCyaRM#FloR8fz#6#0(>^lD_jJ897TgU(8H^VMH-m&R}eyB#}T7Uh)-ViK`HtjY(io<DMp7;jiD{sxnP5FR_m{?!f!Cc-zZ(1STGxM{*xllfG=>|(u#aX4Q^=9NY<HIc+uw^Im0FK)$d7QP`rJ}*=TNLV-mY<4cznT$sIIuf~^CykbeGc-!05)O%mB{(p10E9w9vRXT&B!oh6Wd?b^#^*p<7XZCU$+Z9A5t6i{OsSdgj}8J1L^$jzJb>PPpSb8(EI2osYx>m|_+>Q09ngB_lIAk5M@ooy$yPV-CpM<?hleEB_A5|)(i8|rkwg^ANq!W{>S7BvWwBlb@*pyUy!daPYPzU(i&Dxcrcl-d9v;n~bpYI>Y{$qc)f6_c(XfNLf;SXO1Ls2LpYa|>vLwKL=8%&O4KNEsm=1rx1;iGBJ}U!(g86GN2Pw!G(vDy+sJYR_9$Hno4&otr164NodD1gQ1|T@>e2Pk-#pr5Uet`aX16sE*TENr)yAt-#EPt($TfBk<H~B8khu2lQx58}%7qo?-cC4M<*JkU;==%r$HG;m2u76k)obaTp{e_rDo;xjPL9UO_bd+0Lp8*wI#Uj@r>PkS^(|Fc;G|*+4vQHQzfL&S<PZzuO2Ev@J{SphZ?Kph67~y<ZFnsiD#|Ojsb~2FoRtmv)vk159b)@cLDQ(Tty#k5oh%?D(w0Cv3l_s+|-Qf$rSUQJCX;}`<L;!2krY4L;fOxW|MWRtXPI?H6q;lGe+I#gapc5xhdNYx+*TV`2864<mR2oC?K_j}92u8uSQRo6Ce%Y2v#RvUxf}d_-;YMimNIn1N@c7)+UVtf^VNh6~3NbE2`)Ds#vJ*}j=Bxu^GtQ%!;5?e!+#g7F)J_rD3$^5)U?KaUDzP`FS}f&VZ_WF7`<Q5YJ5=@lQjafMbG^84oiO2JHINL7YMC8?9p0M$8^KAeJ(7MS7GH|x|6MII)uO_$Oz_0Ii!Vn%YKP0-&wt0p-u|2z1(@(N6*x%NEB(Yx78`T^)}7#vo0tJq9Hp8Z_Wcyv$>p6a)W3lCy!o%A$(MoUje5j9V#lJ60J;K?kYWddYv?B3H#w&V8@P!$BO}o|^(k!13Y#b<TYnlZuD+G>1~<g=G>gMiv{Kx$Trw~6Y-cWMlL=MHtjTmBE0?2bIjd&<AyAj?(hu_ZkG*z(WU29D9oqD~ydYo<$*+G)UoCI1-=M;8_&LD)^6w&zEF1z{cNKISn>kM_*$_4a+O>d}muKJw&>Z@CIQP(?+)kU+DNMqZZ=qK=KT;4)b@hOI5IWgV&h{LWRDI_OBcjtXQq@Azrq$!An+LOIO7^aYKxK``Lr3lqQ7-p|;ws5QhN9;te4V*2I@kBClyCx<U^u4M5KoycT#a3|NoaQbGz*3m^>q*0H3`j`B6Y4TPZ;dw01JCRL$ZcWFRh>@*8j*hXJfUEw!>wJO=f><<MB6*RMVj)XpZg71j#tZ1B4x@2`nvqd-k6jm-3qEFdGhw2q%v>sK%A7SwoFPgjE|aZOt7gEuIxlk*gH?7(v19vr+iGy?fA_fee5h1KJJ*w<{r|EsbUY?=#CtT`S~6Ne+hKo@m?nZO;A{ZEPxAsx`dq-H@gcQBxX-*wK08qZPcaFm=UFtU*hNuO2L*4~DqGRo)`30~gxSWjTwzt`I<4G}0LmtI>hl4hBGU^2rJx3$@SF90tgk+ENeb6Xd)NUD&ARwA|gBSq?ap?Dv+`Y!XvL7%<M{7mKcWz&1v;J+z7!GW~g=%jirjNr47HNeE9E553)rhB7+ur{F#6Na#sjE$U=g1QXmfmY`jCy0}Saqy)A6%Pl*xgqw4=lid7NOzG9`sf`tfl`d`O7<styFJcs=UB}g^91l;V3UZYwqah=OD?om;qa5@N#)wfIARgWBhO4F^ci7V;h=Eyr96=-9LdXYLt=YP(i)&iGtq_)dA~v^W9wUT&WjKsKncr5k+xqkq<l3}+ze9;EuwA<>&mH^%RWa!OA(<axVeKOM026NLwC4BV{{+#P=q|1SkYfYY5^a-lKLB8bRAm#tQ{Eg!BPG-1dnv(on3@BJ2aw917_5|GJzqhJJ$#&j6X^;9NW+f+;>RAyz&mX*c;I(4u5QrPK9HMvaneo;)sRfH@kahB+KSO~Ky_iTw}fXYEXd^Rd*Ii`{c<1J-E&gg{99Jl9WTYA0j#n8!~vtWc!LrHcmuXCTJx2@Yy7qCCwf)1g%ziC<L;iCrZ#qN+5AKlw?92iJ`gpjMfucocTic&HbZ3eS?eMqc+OPy!oBEax9OAOw@0P)y=?59Mie5d8`@COWfu~!87^e;4Kv-BiOR$R&M%#>qFXK9IZEy#71;oWZOZR|HDimB5&S<h6VxgYO<A*!au~0c056nAWGOd75H0vRg*v|RJfmLgLN<lTIT2;ypbwt%biKi`F?m*bLQ{><*hxg58%a_LY9~OW5|I!%cQB!Xi^QZxLX932c70b+0}HX5XcY@9P$(!oG&l-s#Y-&sl6hyEMjov5icIp910~(;U>Hr_+g&<PU5;4@<<iN)veu#L`a~#aHi6|$Qqc5+mI^B&>`1~}^JI_tw6@b0YKou*#+y{T`WAc^&gP3gU%^2te5$2f2}Gx0(B%c_aB4CFf108*EGhMO;?<oKTF$;ms+@XN{}OrtN7-J8*lP3H6%H9VGeU;(aSeSBrodrjd(f*iQuV@M<0#43$-mQTkO~g}fvMe`_+Vl3L_HvHMxMHF^&8?<m>FBTOy3nIJOr;M7t5Z%70ZY`ag1I5t4o6^5`Q<q@|a1q$dL|qSO@e6<didtVK?osBXba{zR9-OFp?gky^HCxJ}c`6|3WIn6Eq<SAHs=-88A~15)ia4|N8KFnTS9ohWZ+lNw0SS{42i5)tIzh^F<V0XmD?s*wzsX#0>#s2FvGMrUa`<c$k!)5l);Wn0{@CzZ<Fz`U~ttHxe9o6{Pp)5|R=&+ZNqXjbI^!!#9EM<e^ZBxI<Od#kE7Gyz3xrOn7h48Wp>rI{(?Ow^$82KEsDtSE_U&>2L&zkp!rR08KR}$3-wKr>M#!2D&6sM0XAuVgy3`SO*reCWtPi`ia{FPdH~HT_n_NiD&Vh{9{-_OxV`_R1|~W!@QmncXV1sB}o-1H`<tlAWAQTSbIC1JPQ&!Kwtc7LrJ73WnWt8y#o^FZH+=hL0k}{<VVd6qA9+Go7Pg$Wu-RkFq%O1=(nQH$K6nJG#ivnWi-J?3Wgr*Q8p$J9wqok;|YfA!DDweyb@2(-6ARjM?E2Aer@dCdu6gtk?b*kov;*jJ0ndaVtx;d6T-*C(v#DXP&`S*h16Zo@|Y{yl?1E}A}y3^AJt`(F;?Wbs^Yk4o$aJ&S_yQut7+^H2i!y~P+w_rkiX7M06psNWt4t?4TfH(=&*SCqL5rt7wtByv$8TpAGpk^d_N6)>bd=sAcf<F*;r)4CY`^(qd?xY^0D`4Z!fb=f~eQ*ZKk-tZW@J&y8>3%i?&vn4}+)+DJ&33$+qXIhgYWlH1$z?!lv(WH6?5ZH+jin(4kxH%Gf3FKvnC;BG&uq8U<iPZXL&A$OP;v10{#E+&U4%EG^oYwxOud0k&Uk)7MBnfzI}ZR!RPp#J!|K>v5?2xl(h&`{C_fX9>=w0yERZ$u_Uf<#}BsFa<KZc^ycdd&p2FP<m_FEh6Qj3M0&*X*LY+0^8bA)E>jZQA2+z6gr$p^h))#%Ca-VbcJ7~U0MT*xpwbNG&sgSk=ce|+*_T)2!Ak#h0WCD@S+vnahQ(lPaLi~b2za%Y?ZL+ZpaueE@3Bc^*?-7QH8UGJydNMi%ybg(c#&LWAg=j?_>1?)enkd{rErDA(!j&@TR`(bhbKY=*8Alt@Jle;XiyOOLr8_WyB8{fFP<%h0afqZ*>EtO*uoT&<3*`0!f4zPs^Z0wynY`8(tm%Bqirv|K!w$94+MM7BZ@6iTiM?M2NwKw>R3Q0{F3oB^nhsQbRxv1pMRf7m^N*$8rk8ArG@r?(q=W1PVm_t0R}^lZOshraL;*{y*#A<XH3_BlcXHfua^RVVU8@`CyOzV?i+8ov#MZ*2rz=d>Q7VA)!V<G8KAma0F@@6WjJOw8!-xjO8UJ9{NHQ0>wsHlW!HnfWv<0@vocwy}$@p_#Y!1DWwJL7@C8WOAyeQVV4ufFeA4*W)isP3b8=hAUqLzWA{Z~NCpHOl&4D<trn<w&hI24nl90E>TLQo8hN@M1FYLHMu%D4Lx(-JOr5TJ@KaMfLQEh7KL`^om1hRQ_4}vK)etDk*>vujn3Uc`D!(HwmQ`XxRNl&@=dmD@jWo?z6m*`T52)XkwO_ar?Z%1TNZoNJmYIunpmj3x4*zz>nSHaX{!%G2JTe38q}gV+FsK!i?U-pr=o7#(mCaUHAHsgwZ9V}JC7B1p<Jx?4JgHHA7#ak98fo%a#bPRDpFIkDc2-O46F3W;H7uYbr4}<jjTU7J^vJE?(ruw!lr-65AfUoLKO-N~T^(9dBD8hrB3B5hZ!`7}G|+qMvjR3F9g<VC%;F{Hay?{s-(nDyE|EqL!Cetw{vJTJk)m`QxXva|UYa%IJEwndt^I`)!~~xfOtjZm%;#cn$B>x`X9;@qD$<76V$iyw{AcbTM#2WaK3-FI`w+^$G?19j_r*fx8XO~dCLnm5XX$n?q=m-H$u||yBuKK`J6ibEH-u4;^%2is@2pW;5FU1eNndUX7r~%_nD%Hunf?$vz))m=sCmMKcnnQkV6dk}>6w4{=Pj2J_sk#sR?l+>V1kni3f-1^a*%>0KB%Og6M;k~-et1P&9jFRkh_R5w`Nr5m&rQSKOA)GJ@@qI8#jH&#-<X2T{0iK$PrGIq-9u@e<YvBu$`S>qXJWS$)8Oi6n}F`{X#0vW51)~DskFq+HPioa<P*7wU|d0C#(o;w5;%te|E4Ci7^Si1r<N*_$4am<JD^9J6__Q)^hZtBOc>62w5vJ^RpW5bh@zAzxBC3<J<9rfsvW`%-oj`aZ^<XqIs(n;rqA@u*eP6o-^$qE~wFDG+A{`{2y!Zj3GJDMdL<IjQ1dF$e&@<FQU0O3naev^A2z@PkE@Oi#ig<qzX$|a$yJgBN)((?au5c<2M>F@uY|Z8!+wQC{vN!HTrG@!tjPJR<kfCu>jsJiL{I}rsMVM6Z(RaVQoU9b)dU>Mh)Y!C{tX|2;9<m5v6SY+6?Y<%|nBWrUE7omyruqG)`FQN^Ogpo)j93DE`L-?)AXB(IZOV9f-*^@?m3Z-4%$=!A~B91$RkXgkA=D{}Cn@lF~W(cIMV$sF^>uSNaF0vc;;{HB)0n&L2E;lPqh1c6SGQZEd=RWSRr37^wh11z7WKG{}#D5+j14s6Et6i>2aTKa>H1L>^O%8>5imH<2API*^$x<)au75IiEOIkDl!yYm5esWt@Ju^<$^U$S}NJ68A=t6SY&1t0pl)ZrxbpJ0l^1zkf#eW!KmT?<t!_AWV*UZDfZ#>;K-u$sLPqTK*{p?Q>Ru&k)>+@+V@ahM6^dr{!ve;QZc$d6`(Z-I9`pVbrXmsbNDs6;!yDQyygAzJ`A{y&vtTc$Q{3h8S3e1^B$3elYUU45BE*rw98&3PJ<KXV+yq>PwHxA{S^2F|KAMTX+jSoEAx;9MT2u6W9A#%^hL;?8Eh8!Q@`i<0Diiu0`3i!gGmaX7%Me8jEHM*O=9$vuwX#)C$J0v6iG$zl0Sr{M>=#y>^y-o16Yu!XEZqd<Xj=Tc>rOcT&{DH4f}MWb&-Li1Q-MkusE<9N973$gB;^9*85!zBBfoN(!#@X7A<$)U-U&mo5d$}J`gWkzR1Pkf3;q8cdTTq*oJYTVe~Kl$ka=I;ZSMghzIJadWokmVfbM!EBIkMJ%ts<iaLaihnzK441^c(2g~pbeiZXYk~k%5nO)m(uzq!A)^w7}0bE_(r|V=pKA}F6EFy?yYNOBkBO)fv<z_It6U)PGoJ#yR`C`jxjGpA23(P`S^y7fFnExW98lu9%1v`W)#b*TZ92A67t}*rb~Y^RTSpIVBKqH(8Y-I!9YS8k06x5O1IShp)()QWFyTAM1qXX`lx9?zi$6u>Ue74VjTxqKxc?<a?6t2*r;`BI2Y<H>Io?L?j2BW!7XPc|ESsGsFe^MFqLwusI34t5xp|czBlTDxB)*(jKzf(!QMi5*7-=C$0qIkJWgC8^4+*=wm`x4u`g;|Cj{kYIexH1Jj2t4V!J)us+<_zT-dL>cnPq?gIr%PxLgN`{D@}NKmpm>q+`Uw?AkUT`ZuYzB=V+1k8w%)E~6GAY;VvwX!)410+5R_N5DWyxB!Ombq2vL0~K%?Q7?41@+KQS@V=DIlz3*T_*EThtx(t<DUBQO`Is*lDQe3iC@b*o!PKNx#G~t>CZV6<QEA}{9ey@k_peY4yH6(_qSiXu!BR|u<4DXvj{k|RrC0Seel=f8=KmN%uzh4hm^}<S5P-M;qEq?UBn=^4-NjirQ5yv+s1-{#t%Y3GG6IoA2H4?gsHsC3&RA+Q)s#PJMOt}pwck8lun^ZOh{6!cSs#*vjCvIvW6Leo+EReeDcf8KKAyIpF&NQmjm)_cTL>F*2BdAwb?m?#3e5(7SwY~@h{yAD`rTeBOL)7?pTMVtm?|anQ)I0X!<;o_U6j#6TA_D4$VhTA{!moCcELrd@&nmIY56hULf^%k4-pPfg0eV(Z+qLVt>7pcXwjLy?0O(H5US7!VN}D#7rNjB3U%g9fhVD$frhFsGBqFfkVXb}xOhJC`NW0R>!4lv<Z}QMq-{g4P4#)dC;{U6sc|%FM=&~vJS0&TGL8#`@Dl&*ZLulV=ucuKi7i0nzpokrFRZ7ho~ZoremI@vP4sj&m_0)yaCiY&<N~AeyIQRkvmoZd159nettSi1M-#B@Wh%gXOxwzogBL2MUZ`|g{N^^)v}}kCUM|B>r$&pN5~QPghH$~q=Ev=B@9ao=p>?9V^ER+5xyH!X=?R$-hRF*=?339GP&9FGc&^=8h6?aHktWjR*h+;)_m?~IQvfsy_xv#JeK--9<0(oc0P?9W#2s><8<Ps+FD;qwVf`<L6bdi=VGwY>c6`9n<JFDz{~e3g=bb%}j{@O0Knw^LRbq3*v3Gn+KYd2MaNm>f8FHZMsE5-}Nw-QjdC_Q;z-^OGWl6Y~t-Ub&)T&Jd$-+e$)*SPV>gHns%z_X|@O0BP*5acQ{pJqcA><uA3?>`tO6A~!F)E|^)o(MkO}<z3aGy3j{RlkkK@VR=+ehE~F7MOe*R^uFa=3M&P3eyU#gqj@(V2uH6l>bzB$G#&5YtA}Z;T890hxf+P&G?tsMr59Ailk2N?##4`)t2plnNeMv`VpBe&Lq}dZsQKd2bXRZF10943DMUh}dF1Vw|)FPBN=P5R2!XD#42nr^sikuN7-&0Wz{8p;QY#u#APO7i{3cMuC@#ESj6pU<}k3+qIB|Nm!DeD~$ccgCD-}0^PSf+c;2`fb@5Vi-#f7vod;y3T7-?wyI`akMBezjXWa)+`mrFWT%0rcpB4rQo3Fg=I;m!gPBu7PsJq)V!i4gX>(lN7MrAOm8)w4+nfr=m}<e2Tgi-=6QhJ@0S3Y+2KJ5JvlESJHCX`SKo;Ra<hei)p1R@1p7~?OXlQOJDxY4eSh0x(0knOf_K<3t=!vbwI(Kf(_(6@kXC5?-*t0XjTG&K!@PwCEmO`VXsUc_yG{nwD*+g@zpT*7M;AM-I6>zWpZ9ub=I(H!RF(MY<t&>E<pj9DL7HQWkvCOjaDD3~>BvBffh)PdAoo?O`*kmE{cAIv;n2mRoqHHWh9N8Vk+=8`cYy*K+bgGxu(hoXZi;?Hd^_G<n_q?8B=!YNENddl;ocVO?(?;6e1t8g_=^2Dd%x-!ct>*W2Vo66Era|YBrCE(QLgAEXJi*ErTlZTidP-^I$qTKCQ8P#<&qk5I&Ve14E#h<=<q6Db8Edmt%;|z;F-J`^A406;C12sRbyQf><+UxNS~Ty3AUE4vK+OM6Rxo15AVcj8>NF494f<~O`*?-$UC@SGo|jtm(Z16P&IKUeoK?&pVzAgqdkFWxtag|K{TIG_%%Dr<pG%*Rsa}Am^diBvITZ0S`gNHK7$mH?J052i2qdlGU>%JNkU9eO9a$waDyFbHAEn~_HyoQpm4g~*U^QgJi^OzH!oHOu7Wb`yHJH5Zsr($XY5}nq@1nwr8Vcmn*E(d_`!s9bT1)iGgYK2R2+o{7BFHmw(D^6RTt8<O*Bap6_Ufy4M1|9lR6lOXWQDONxp5ERrpCp{rU!j*w(DTMg#R&E&hK*y-bRPDbh+dAMFv@0;xEdIOPD_z66wAR*V}8V0uNlV4>JR6RSTm}+!5UsyrPiZ4(kIzp^iN#zg!p9&R{JKjjfoBA9)Ifg=D!!@AVEHM8mN4A5sZ449P-RXw0*Kr6JN(sZSIU?PgF#0@suv6ZMcRIyVdWz^{GgaxV%xybi|~RJK+fe!jpcFh$9<*oE`y%WrrIpkpp(j*|a`+&pz$3Uixts%%%%rwxciVO&4Y?Rjl@`f<uj3-r)E(khNGZwe?Z_1OKRJ)v~8b4C-Vb|XYdwfh3g-=z=uD5OVlHl;swyc0mpkLHI$44tK$yj$I`99WP{<xQ#>gj7qX+9+w3*uI>tssP4Gac`g=w0#g+HmL3(AA!ahxzvhg0JZ0RPfb)&O<M6vQ8mC5ewn9Xu1@3XqF@s8)*@Ys@%(z3l;V9q6*pA#a=A|5spdec2w??A<-xMI`_eNStQcizxYQAaenAw6%i=7G9kU*fbAX5y0ZW5w@jY#dzXQGs!klk=uRa{ZrU51jiJx*j1Q#@Y6i7J%OuPcRuB0JO(2$7Q0AHEl3NN?<t0`oENc0~ia-05vw@+&p#(8jf2I#LDVZVl=|7gnk)Mf<dVFguqZ}Di4n9W6&R`%vfZ<&ZlK1j-dFCGdno**Cs^Z@|^BiuLkE?{Lr%LE0%lg~N82qNNeZ*LS!(#|Qt3K}j9wJ(+DBZA01za&#osP9vGh;>Erv&9-)knUSOW}In7@pS0Q<)0e_ynlV`uGH;1t+vvS{#@o<nScD;b!q;u?Em&&ryqDfZdswwi51%PUKt-7vHF|>Tmrag<txt{rS^#dKrp3fATCoh59Kae>R;DeL!%3#HEm-#WlW_sV4>~*a~${eB?s7UD3Vcyz=ahqicM;G)UhV-JSIU(ajgURR<3G~y>8UCy&%00bJmV^{Kp&#e~eoH!WGeD$ZWC2_PG{U9C`dY0f6qhe%J|bb!Xz7J&`T+tKyAX6|}}MW^fXEMc~&9FgiDOtm@nNkN`)<rt8HC!NGw6;Qz|ezyTUQLWKBf^%uk8j4ybQ0mD`n2I%1h3Xf6xKr?OA46VEa#(2S5xI&iKu@Bm&?Rh5x!x<VGRA-=FRA3(<!TP}A3<oH<8yFXS$Qj!O8@yQIV7nn?fT9EpR9LXl;7)AdK@E9RH<}4p(2!ZACPzGuSUN<{t#7qIXMgHgbgk58mKaZ`4qr+nkt{LPX&#4B3JmeS6cbvEBD7jaOjuMW6-ml+l8UJmiRm<=()=x&e<U18#MNIDcM*TH$Fh>tv<@Q@)H&R&ZN-1<SFNkA)xU46G{67GzdbZoJ7cry;Nbo7krC0s*@$pT@5Z&8t6@E6lwp|`G1EBB^~wCyCuzOf64vp~*iDmX{*$NL^$~|P4V&_Ht@&_Yf3B<JY^i*1q$PH1tMv`XtY70by5f58#g9K)`Y2Dew8~Ezbx~s)ys<XJZJJGUKWgCp%>Re_@k*;*v{<>?eo`F%pnu!8h`l#&G8!3J+vjxUtoDfMtQlLa{$8VN?yVihWtf|>^!7dD-yYq{_RQ8!jJGcl!qTo^X+}T4dmxtQbVS#Qr&dRwEKd!~U-7;eIc;xj(Ov1L^>b|oXLO|>HD)?pT?rB1MG|sn+$x+NWmKk!&Xeq~Mr#R?Y)hHBT(fAUXJP>m34)m@=~Pp+O_bmWqPGjp7-RloEa{wkT$d?6{1g8Z@jJC2t71AOXT6%>_$Ix1jl6m861fQ|o_KMsFsnMga_{KPi^<Mlp7~BW(XfAQf?XT1-YRyQxW`M-P5iEBw0-(StxP_56DvB%`YI{SV#M|>)M_1%1bopZZkSU9VT=?O-56X~iOF-82Z0#@^308`>ie_e_s1A|=wRzWGmMyuJXv7qaJINBwuNt@0tjcl>{}0oLRnjn7{YjcUK+)?+HsW~Cumz6I30nGczIkTCvCW6`y)NlT3&}l8ad41MZ_}PmXUAfYM%voP{oU-QP-gqKWxKt_wBwdcL%WpCmT|12yHn-p>2I{LzkFu>BY*<^0taQU+&UjkW3<dxB6QQ+$!I%e5(*&i|J%6ZA@unqGzMU`AaGHMebOdA-FM&ycZI&Q?0dJw#qgM(d>`|6JouHV*Tip=IufS3X17pP$)R87cY9G(Y*tso1(Tcms<4+xPonx)9qWukKdy2%sPtkTWp{7Q!7`o1c<>4>@os}x;4~(c_HmO^S)49EnC|w@M1P;1QjbDZl&>~%kZ`Szg;^ezjiTu?8abD)i&QGk(|TP`1r6&DpUy&-pHrCBInc{XY5kXxBDKgD8`nIF_2|3TjK4|VHwnMATe?*1HBJLVaK(CTK5yz^QOPv>ejK&DQwsOa_681{S8}AKX!US8X!S=sSWpy-CZ8M!h<(Y4C!Eat~om(ctD;j0{r<i<w02}4{F+v=RZD#CLF~b!qP55$il-46jpQ)vLZr`%e$Zm@$$G_+<)xkr%m#xfimqBElRjj&^VEc4I5IhtbM_4{rkv><uXc-!GkU!x9bIlkfLAIy2Y;vG>*H(I5msKa2xR}hM~X`7_m#m3MK`%^CDtJxX1U>?cYAl*ixE366NE;k1ft}qR&TBrdWcw_g;Eml<m!)W7aQG;;mRqihb4m-p}^+{T#Bm@4Z!a2f|0_Ox7B#=dIhsUgNe|5A&V6&9~b8+ZV0GYKQCGHe2=OV&~sh9YjSSetDyF#__`|*L>!z=hdf~RG2jVXJhT;4!S2So=zm%Ni$tclA@ewAGoE*@_2%wnVf6p-fVwfDsmEu*CL`_l?aK4OBR)!TAq8GnT?gA6j!NKqWFm@h>Bzdi8g2fkyDXlj`D~(j3&A95zfJJPKF{m*@<XQkLls_fYdx7Q>@wWSNh><GBytqg5!V;hiCXE1jok101(%+Ij3_UB_$>0&PUlEW93EUoGo&_btI7I7Qw->p~2alX~DZW9}ZsQYbH~tZf%=NvXYV#j_dle0;`EVhT6;T2l<-%xy`MzX&sr_amFl^ZrRpZN}zlM)*5}|W=3}e`3LkFfj)nNK4X-bW?7bXFat4aI?F5x42iV2TCnZib{S>YdBjqM`MST(Ppf+o(Rw<GGPc>r^mHi`{ai8bRrr~SrP(=S<S=r2*;mR~&qua;qII7>G0TfyOUl<6ON;Gmr<-r`{o0%_$AhDTb8$A;%-u^L<KHswQ2>@5oSqd;U^b<$%cE(B-DXZ&+2+4!_aQFiJsWpl+y8_@?<bqxKKXx!LN+9{T~}9geOqh2F6e$joV_#SpP&B+)obeRWZ4-{(E5`VVs(7(SP4^!ub8RYDoCpZXS@NXlTS`gq-A9Rp0~WzxSAymC=xlgt$-VLGZ$=MRXt}vM?pMCl(W=RuNcxh;bnRmOhdQ4cx5*GW3n4WTyS$+>q<R}+T|WTPN#Dyg8@mVb;6ltR3m!IdQ?6Yo&bD+l?Gf6C`}*P2hezE{H2io2SJ%g$N!nz=D85}_Aiw<(4y0Zcf`yN??uqHd+d2aIy$MzjF#w2Z4NA2T#dFhqk?wPGdbaXft0@&=gLPG#cc4^U7}#1iS8&pt?^_SJDLT%B#SN-kSr@mnKi6ed#<!Zk-{qq?pRova}=ERFMhEV&&I<QNI{nm_0N*-KqB^ncrbkUMPesNM>PWx;1>wYCo;tTI87lXS-gxnAzQM+iWRdEAfpJf)(TTz`L%}Q{NR!hj0zg^(UzDM9UXI9|E~w%{Jj;iK{D}5u9jzaQpaBb)>_?#?=lBQOR|c}+0lI+0)YiEkDF|9&ZWVeDNjOS8*px#Vg$$4*PPbh>ZZ!oVR|=~=+WomR2tP)rzD>2XtHojZwkwj<G(+&8;npl6RS<z{0Cf@PpNF3oi998!Q9K}OgJ=CcqWP`zgqMrLKf9=wB`DcN|>a1sXpk%Mbngo<d!edpQk{NM$0ZmrVDXa4Cq_|^jDSmoi<z?csb;S+5lWpFy-@$v#U_`6n^h=E@ZGYUj)G_jTjVTe;0GjSMeHjLj7g&rxeqLeQ<1W#HwmFe013Z)Uc9GsZ5Cn{KC{hLV~14t+l|&pq<{K1EO;<{zOrZ+!DDlbocJ3ag)i`ZFsl@vjD^j`?`R9-HUCnr|iQiw{&2=I*6ach_j^{qeuy=$jY6I&L&dxGO&h^Ktn$kB|wNu@5(zUk3RR(QC68VAWN9Y!|lRFMT7tkZZevn49bE%+;^Az#GEkruU0IaaVrf=_?8+FTkYXFF=yK`dXX-!hYVI$4gF^3vTLleY*Uo^rqsx$cRF$g&EgeE+{#hJ?0)=j%DMpI8CdlqtNv-8%M&pc%CL<MjyOsONR)tl%trb2FW&0mNZp(o;^30i3q;!V`CnVznzB3Sfd$La2J+9xR1w5fIUnP(f4P?~_|jbu=c|ywtZ1!uG9F#FO7?3}o@G$sm_Duuk9JN-yrtz?fdaDky8tSiHF=RHPMDBo&D50gA87xz&9$pwp1G&6Q@U$uywQpncP*j_DL+W0f1Pi*jzA}`ef8cruB#QHffjavvKB`(HbyXFPx#hffh3SX2okNZzwh3~7*$phrFuBL?wvSFdFao9^cYs_*p08u#SF5M$mg_6v<nMGvWUJbghPR+3H$^F0aIq9i3O{}Qe3D8-jYZuT$YWGAOR7-lz4<?t)1@mgQ(+ao}Tw?JS#Th%z^Is!p4sj5Qj9WFQd5}jZZvF@g;`aTt)g6i2t6Bi^sH8FfEYmu&sk2l*~eXQ+Tp$+86~y)c_zw(5im>=wT{J+wWt`N_nW#&B1}NnU2AK=h&u$31-m!e25d=J~f?4*LOCr2+4%(mr|HK)nsk(Uw9XF_1r#!@FUTlEtok`x@sbzKV-9JySm#Hp=vAi@_afND`O5}FNv4>sR5U~4bA08PzGSe$*UrKuQ*~D{YyoGZ&O)`t^Ni#s8?lzdgW@f=qKCR(>Hvc)s&lzWvftE@Op^sNWAd-D9kJVT`mKREK0%^2a2_&I+a6U%@Xm9Hfa_#3d5Vlg!`{HTvQR5t003PA`GM~NWHd&*AmC<_w!9_5GCz>M2~cZJzBA5T?aoc>H{$129i|C-T98V<{pOx(Nq=H==pVG#uHVQf-#JPa2#b~PYPID3fpWO(-82-Y9)Byh)HB1@>v36wW%=nG2;~U_umR0#avvCjs^u4-vA&Xitqtdr}liwCe-T72o$qnjFi+A^LL<w3-3z!N@*NIj=@BDCJcAuu93*29Cis-)oI(&Y4L^KtYo<khCiN$%W{H;O$CPjufZ5ctcu0KEz(0_oY|X@#?~T*Z7|COIdR%a>NqzoawnoVzRNWX`q9Rh9Co$<09}AdIcUg|h07yh>&-p+>n1orzgQKj#A}FBy7+XbRpe>Mb983-xws4Ky9R_taz0iPtCX#pYg{>ks8RIJ;A^Z%)L1XBU|%ECNU*o0o3n1Skp8&ushFI1qfKT_MCiXSh)=PibcJ#!rQG)MtGp%dIvnzEm^wzqP$Q!1t7XtK&NyY6^pbUbbwj<q2o7369xqs>0F6X?$*`@|GdbC#CT^KjqyAwAI~6<smzq!Ryttrg15r)gGr-5ubO-P*+A=T^77u8|c7*Es4xM)H(^1?$gm^v|hBtJ2x&EaE1VuH$MT5Hzn_%M3tq~o=lGH3fiHxnIaO9|qlw0T2Fh$k8_z^Z)(jBK%-6o<jeE(gIttLFoMO%i-fva$2D_)S43_VoJEYR>9br6HLySBG}pQ~sCqIsd}zd0KYj9x+d-FjMtE-cP5%?6m~r2ij-jGy{`k+4r%`z-BVryiRwmc<^-2w-x~nR9CKKO)GNCW&vjvmk&SQ>(e^4OA{4s_eR6su(tD5NTUF>f1vgYA}@Dq}}WiNDG|+Fq}bMXa~K{n$EsRH!9xFZblA7ZKjJnl5EeVB{n5RwmyH;<|WiB0k$bOV}lHAqr!R(6jW$`4Jhjp1YiOAc9#rPD%z>8X{h6&0|3HCXEjG?JpST*8;K!pLQ!pDs-ecOWbUcqbB=sQsx1y9zv2Pt%6~CwiSH|`t}hG&c*1Lq6QX15E`}hWhB2pI+&4Jhz(fHjIW495TvDa;g5I14u;Q1%78oW8j5kA}o=mKyp}<i8J?)M*7)J~dxXs?tU=)wk8j!YM-!;I{Tw({57$$6TN;zUMv;k2WNR%|vq?ijXXO5M>A}ydvBQmUEjhGT&99wl3!*#~stgW)aL|fQam6-3dTOD#Q%=S8p3V`3PUa{J6)VqiI1awU^j`=0+rM1i8!L=?Jlg$WyTj(pTwMWqh3q%<lD>NabYHggLQd!?@{m>1zLPeGS-g)8H%(g0PzG6emqVpL_i*#VG?DQu}1#Q;Blg`m1i6O+>ulk`F;^YWE*eiHq7B_477*Nz^ChH&z*n4Vx0Wwd7kRNYG76fGq8T9MvwxO<+?!bWg0MJOlLQ06Yw6_v%yysMSTk<mXz2{=nE4{z+BXV!;=5r8FRXpO1zHfOIPIJ@!yOU46dF0PJs&*U)qrTJxUWGsR6f2xoisf_)LXhbJjivcarxe&=ivdZvwd_jk`T^E0#*$A~K$Ih{ag8iVEO5~U(G9G|!p&Ag#aZr4Di|FZH{4iT(-cedgY+Nvf@n1|O~4+*1<hotjSHUV0giEr93gj$ipzlbf`)Tpr`9gKCL*Z=IcJy=*2%1Cuo9%DSz#FWSc(B77Wtcm<stH&Evfn2W+JNTXHdvj39X^SQIm4=W6~)Nob;#3=pt1Ol-rA1FC@Y1%TTP2n0u;C+7x5(@&ztAV1dSRNj`#9w&wA^$;ky~F>pD7Gr@)#*!^)Vwe2G`D;w>(W4L{nAuLqm+F`eF4^^?JTm-?Uu1C0;8|07nAyA4D3{eLZpzVuqQ8rbL*EP5q(IRE>G~<oNMCfhOL`?J#TG?)Pm6`V^XUhXu(2}9B@{b-Lk_qbO6OU8<`lAGeWpoj*zY^sEKSw<~_&NDX;pavHF({Y;6NJyk=BLf55;0mtJ@xx9j_?_rY-k={*y+EG(ND5}Dp4Rr{U`t7FKIphX{~&L+<&gu2WI#6%gCSy{%hjsCTSB|p|(P>{zQ;&Ailu-Vg48U=u_{W=GTx~esmR7@0g0HKbEI<QL-{n;$y?fU*M*H3n6(M8)TH*qzE&B5#909yzA9cqwZ{oU&RjO?=p1a3i7JTEVH7IjDIs>g!o;MnixXdW5X%^pq{6V#t(p5p1!c*C}&9!7@!fzHmp7<tUZ}6<w&b*R0_rVdv+d1ts#VDp!Ho<C2m!$s=`9hZg5;-Fx8vxCdQ9EI0m8<WY03b!8lh?J4Z4=s~V43Y9Y$2*FI0gEVN9Cdga8hCvF8%rSU^k20bAiY*udUzhf1vS6*O}AIx=|@L1*c6p``vRy;E0k*bdSv#BoWN4BoxPb^2fIeh4mZ*hQ(qXHSMCd+)*lp!Er`EV&(A~q$pTyh`=Ee_N>b-Es;I6-m3r@os}cHP;?JlSDYuO-&~Bs(B9my}3fY)q=o;8+8LBe~VdL5D=}e{53!V8}6Qj<Qc4S)?W+XeB4E5(p?FQXYR!#30|oK=Tg6i*@LskrJ}+m_B9Ez%H{slV?qanRt-Nf)+^-L3!i}wo^_DHcPHJPvs%0nPBJk=r&&JJnHQQhH2}T8=;fvy!L8(a&mzo*JGbH+jiFn@XbrtD>o|PLsFtHK5aGE`&r~H4$4n{YNOL_T0jXlb1}4iVm&P)Av-vnxIh@hNAwpz{SB{Z2fQT^{x73b)mdo`=+@o@*RKEfEyOvf2)QUzm}Zj-ZF^A-PvFrkdCdCS79qyflmha<_C#?XwUUI6Uy7ceqja!iL?#+9WC<MA4Gs*j3z)BROf<7kym0uFUpT!27>+V@b#&T&h;e~0AD{H<%=7LxStu<hcfcTc4it7!T7Gen2203E(|)zoO|g$6+(kkD$dnZBUfUwV$XAdSvL?TtD9`vBzrxvNjfDO$_G$>4*`uHAB<qv?`5D|(_h%H^&COYp*JYUE=eHH2Jqxq)*p%Y<To$$L=e)!1VCt^&TBYL}R)p;x*Xcvk#P3hVzXhoZF)>rRN=j90He}Lt88(gS2%FhOAa0|!10jTsd~Z)vrxQLxRdtU3ijp-(_~la?k{|~OISs2;r3UGtCCmV+6#8ss0wtXN5TbDJB;lLfJBQEMo&Q&S<^Htx`w;-ogBqGJrZ}_9*30#C9m%=!@VhxW8*m&EPGAs_TBbN2Oa;tN8RdL9;`-OuLmRW&YAg<+Ai(+(1~FSyTC%h{#fs|^kHZU##D&wAuqeS##_f2tLXawdDZqJ>+C&ui0g&ejZ{Wh0Z<IGQ(O5iM<kZUOQmq~rQell#>Agu)cutb-1(FybL#SSd6B<AnM5o4_>J-GWj@;p+`(53;2qUPKz)7tXg7ST5y*=mK>1tj;N%;2<6C;fOk*fZ1l<o-wIS75cn?@^Zy6)HA9h!iHoBxpnDcoz0Dfqk#qx5}EfnctY|12Sva7VD*1kki9R2G1#yb+<JT>@sUWvfB}S+!k8A#qHRTK=yJvjda-z<5y-<4d;p9kEEf`jnt}78#9lB^vkJSxju?TQ>S^VMO>6qBG0BIxjQ$C^mu#R8SWUa<MA3B`|qKNESCAp2`Kl9{{Pe;zw&~KDzhz!R;pIIKTiN?Ypbr3<4h)X&#a`A=Ff>6^}kR&NvvPn4m`J07!?xzWOx3XV``{`p}%z{FesP7`-+!$Td{tX;`bb#|@m!Z;jez4=v)r`71s_kUNX|N%_;m{A5U3mRyFy$0$_0rjO>{_&g8iPB6FBY0M9rKAQQfM!py?q$qtKkf^U?Cw(!}BJU=(s35*%)KBD#<+Pxzg^){mf8Kpz`o>uWk)u?&0tCoC_U{bo&OmS2XLrcV;mb&OKzo*-6$JCk#m<qdG$AIXm3>DE#&YR{<FDstc`ChW5MH@M>4JnM0*1-*PX@Q=k-8S+l|0O0B0S1W-~)C8R>5l;W?fU3XT(VP_WCtW*$~-?@GcXx*}aZI;j=|IRzBlS*Ef%CpjXg`u&aIYU4*iBb%3KD%NC1KjQt#WsZJzqOeQf`G>M3s^FFbTe>}L$+qX&=faV&0#UVg7_gUU8M)Id<B#Mp~LnG!GU2ZP4L{u~0Yr4~#tIpDOdnnzIGyw^%l@PgsgY9b&$%CznluXsg`HRXJLQdnL<68V=pW`xtq&edoLCi-)Z^NeQ)ivBN`-lL%PiH6iVlR_QP&XKVQF4!@zh;7`p@3Ja{YE2z#98`-iRs|$QPjz7C#b<O7iZ-pciJFXbn1U@3F&RxuKvW8Oq|yyLPYNQ<R|b6N=IqjRK5?D6R#?#{f3r!_*j_#CMF-g&5n{?Ao;;c0(XAhV$)#!J$nbT%!3{8`(KJS_oYy760>?i6X>z%9wvfnwh2q6`P4^h8gf&t(TYyFf8V^_CMuPIb%F#{z<SDke`iEK1j#ycyzZS`%^uLYk+hVffMKL~4t1RDoBX5x;LU%lH28X{Tz?*C4z!y+_k3L$#Fo$1k7dE=QysX&5q8lR3<<3v%YM0krG~pPWO=~?2S3VgwhQcL31G*a6-hNHB@KxYF5{VKx;V`5(WPSI7?v+V)oDs8x4tv2RY>LPwt(PqMNfcfVOc1O=mzmbL|QX~tcwD`emUQvXlY(!+F>?J33Qa8*opD_Lo};g<_cdFFp$AodpX98o#8JX;bJ52VV%^v2v>{2pTkL9e5ai;7G}6xlmv3G9GQA+Qlv=$y_^?~WH5GWV0tN6Yn)kr5qmD2XT9c;9sr0~8Hk9C=FAy~bNNZeaEf}w=O~ON6U|1i(qIK(uRB6tgkex9x_gt@5lHA=dpp7KlRNn&633QphpX6{v75`SfzOlvR7oyXbuRkxw=jkp*VD$(n>A}3e3%?rMKNJ&jtO*Uk#DDw2?F3JCe;4T_LKNvX5_igt~(~7gW;p88x^o~q0p}zMrezUmjbeH1PJBv7~K202c)T85Qy^}tT8w$&nomgwBL!M;6p8;!t<!Z+;$cPEygo4M3ZIpnhyJvOfNx$7R<@>R-Ms5>+=kNCxT&39l;$8XnyWmp)0T5&dv@Pu+llU#y66FjUF9>l+tWhm7F4}dV*MUoC5887y*e_DGXW(faKv=-FljPW*Z#O!u@F{N?XP$(>On**M$a?TACdozf=jtgiK+}9U|l15Qx@_s&6$NOb#lb^7|yIEP^ExDMIhguYeg$++7+^Uja2@cPe5REYYc0t6A~5jPJl|Dh#y4hHY&j_*{U9(Rbr7kh%&Y!kNRdSI7t-hHkD&?L{b1%X|_YrkcwSZ!RlVC|%BvbMzG<2O8VR;cE_Z9N;~q?QTVP1~Mk~E!QfV?;VA=qy)p<qd-bG9;4zD+jazFJGpwk)whlIx?hDs*#}Zi>^u=+ABn1k7|+eUOO-P2a@^)9loT+q`LTK5U3}dwN@5qvF{i}JtJ)=I;iYRBuhfBKeRL;O)ep;+5(_YmUa`#~=B&EZX0X#>T~!%Q4Q3nvo%$3G`jQL*Ogrv=B<4d`W|O$r=<ZM}#Eltes2(T_;hftMF9H4IRJ1$CElS*c2--4mTyV%-sV6v!-Rclwhy}_X!bY_BHj=v#{U$lG$|sRF-1hyHH<D(7*b#`r8}hQnM;d_Af+AD<`6C3^_Gso*jF&`@GE?Xa#92EKPGrcGqEa~?RYp=2b^zcI0tydLX}&mi<0Qf*Y(!KEh9|={z<iYX`HNeW>xw%+1g>sa_A^22$V1wE0yTtL!+p~OH(-l%_u<$d@H!l(NrA7&J<@;uWD-5}juKiCYaJA6#BYR66X;tw=7uzA1F);w`SPCr;e1fH0mBvX5xflT<oTV1VW;Z9e6QAcYXEo66WD5(brwm}Mf>y2h85t`Tj84KgUdbbf+k?{8D)J%k6VDvmTgds$r!BhT{^^IX6M7#65-0piMm4}M&<JX(}~{J<k<Qhl5-I@;W6kF-Ne)AniNg|;A-#I7;WHY%lo^uMr;8ck2Dsj|BgC>g<wh{U)BlXw2D7#P~?Vc4Kqr<E%=YizM7&xt10hfQ6Gs>Fsx0!C5$A=lsTPt3`wt8GUY9=^PtYf#{Zd$yd8iR1W8iIg%dWk_LVri{6YYKq9^D7ibnVpcqt*Jlw|s<Nf{rprct;7b4q!Y?=_BAsZ@ldvm1ND4T-#-^W&t3+YH)}jX1nBq4lYX1z<F6xLm`IxB|Q}f-a_5(|N<AEMl|J=OU5MGwNhu{@_4g=s^Vl;O(PYM;bB9F4|t*^zTJ%7NM4d+qZcKJ6!YecZO&vQM93qVt`9lE3-FR)7^OMUqA7*mdKe9Fim4uSs>Yo-!#q0<g#P|-I`T!1d!ASs(f<{>weX$E*PS9e(=zVCC(ik4YKhFpZ3>p=iH7NPqW(w7uIRPPc+B{?ul2#8RN&Vh&Kjm|L!wOZHQ*1Ty?wZYB_jj`vKG8L`268*;S~jK}l*$FW}=z4l|6}gPcxRQq9>fbYAFOD51PNG0q|_NLcwW{l{KWE2He4O`cQbX>FCer7%}%3FMEVC!fEI$@#XL1<voS*TEKBGwn;MX#v`@#UHY~lG|GEYtS%#PgR)^2vTMdfeIPezH~r@TENh%qe?{@I%9gEqS;F!BXEuJD%M|o!!YL+Tc8ir4nm|Q$OAQLJOgXsG5(K1Kc-cyzt6&D5O58^)8D{#d&XItk|0ya@DMVL^Z=0sGI?<_c49j>b!-FA?+~IvCubv}rM|(p%LWeZs6t#qoEin#0)xhw%=oF>T*6;fl5-rPB(~OnUCFDgoC<BE{=4s`Q_-_-zG@<@8Em7tMTiT|)U!{`3Mar*#zduGL2#Q-f!C71fHLw$<zuU?YLCxE5BA!_n#mv}TzoI;MLFPcYxHw1F~~3i?W-R!VLiCn`+xjTXdo*9!NCJ^3aP;uxW-S_J_!`>Ycn4m04RHW_IDqgX3+&{BZAH6Vb-FwlK1_>$s*<!$mt+qo_D+TK)~T}`n1|G0P8idEBOnq9_eA5Vb{VP$2y@axqd#jVjb~Fkhqth2Zx%INQQhS?<Pr=F@JE|tZwci1&L26TRvlX-_vO_^!xL;hS!y4b~Z8{f@NM2sX19g31m-E`od{FPGy68U;ChFh>CGjsD-JX(Y#Qu<TD$rt<&7n)iS;Bs6Z72o=SfV=HjF(%+vsg-&u;moET2e1<)$|<^{iIx2~!zn;!WGNaqQO!m?)lFGvyG&@_n-B+v%&b=dL%7j`z_xv8ZMm4h0g338<(vm;a)jJ-K%PGzlp%*=r8I=Z)b+f9vjKou`TD5&EV`yD;LHhKQO{bvr;+VYW{TL}SZs|rE;rNUsg(N6nlMWMwiSwDjannbks4rl5MwU1VLenZ~H6xbOE$3y@?_7#QY&xZUzjj5WTu#&@0)PgDY;aVC~_msTVh6@8?UcU%LXD~x;Blnrm`&D7kAddmofxb7MYH<}mV_bDX*a4XM8`}H;XS7=O(;vbwM`CC20Uj2EiYHmHz}QnP@0TQ-LV`R{qtF;prWaxe54Vma3$&SuU?o5}gJid*9gEDwgH+X$A_#u?lHlNjh@3;T^ZP>XxO`If_#?c#HMt!=U!5ou6@%QVn?Otyo9-}W;gY#(JW>(_HxEAyZU)uzJOgXRAWrK(E_aXrD;~zig3f-!WIa3+L)uy=_&Az5u<t46sMgcLv)|Kd7dy#s6i|%ARf>Yh_*sT!E#~?d1tWdN`m}jvhFf#x(J%6K(<#uJWSiu^GKh%I0=tq2XEzv%%*jA-Q}QGU-W3tDA^~bXQ}eanQVGaL{ghwDbTic-_Jmcz-?R<R34eZ<8#L7oCZxKx*5e#1PA87%6`-~SD8vgFX!<b+%xnQO%%}@s*Zi4}s6R61q1VjYw7=48ZhAu>%^mU&xtkjYR6yQs5;1xf6i|}G78g0ZW&|ANC1N+J985i995(wiP@O&!lxT}?R}GD=0cAg54MWrd4TQlZJjOeDu<4zr`=vieBo(LItsxzE5Nlj>stlfX_1q3ob*J|nhS}<MGXoePxQEV9+s(ERw>S&w5qeiB&SZM)VQWblrahl%oo7hSoDh1B0+0=6X3mhLBs)9w!~Fl#QtC^xyPjjXeato6rHN<BAmGhJoFSL5?AHLqLl-k|gzkwEaA%`lh#e|xTtSr3T%!y4sDJ6XpQl`2BLQL>OvgkGHB6<hTCt8Ww3dU{3m7`5zaJ7y1v$hXlUR>%;_6umX4B*a1Wq76gtI{g?K@`Gu$nK5(Yky@dx}CM<$?geHO|)wIu)@pIm+v0dksLZweUT>n*y<eb$e2_v*eKd>!R5w&KvaG^T`rxRG4a2Q^hZS!%KnXtx!dXXJ2I3au(ac5&jtO;IBW>6+kurcG-J=o`OvfU1ksIX}H_$dGi+noO#!FhF-6je*eGN_LMF402ILTW7lT%a$g9z=*8?xMe`V~$sz~WJc^+wO;45#>_v=~F{tZ{Z;2o_N&qNNa!Kg=0vy4XhZz&F3)5kNNU(7+)e2P2I>J7hCkpwx-hRPMC8lY9svp7WaV7<dmKm&fSqAhna9-AX>>L{Od9^r8YMW5!HfGWv2&TH~M=s2m@;9ylfpQB=r>Pe8C*lI@G`N3KPKG>R2&!|&efxTCBM)cAvf=Na^Z)-eq<eEV>GvHoqYJ*>9_JBBaMp0+rt~fuKz#gr+<$iAv7^W>jYG+PC+Zt$Ouf@b`=h58zX!KQun|tv-&^^_aa$LvU&bm=ImG$#GiM>WPwuWfc)CymDB5K%L&#@mx7nc=Ft|8+SjdKHs>UP*%)33JbJG(W`0W+510(Nk7HIv4HPuBNTAQE0GcNHF5?K?>accV3HW%KQ)VDDidC$x?QQzSrL*bA#p9$YntZBEIndg4T!GQ&!3dP+2b(!s48)cg=uf0fh;zI&o2CO=F8S8Aztj?~m^Yy$NZD?m)My4$wG%U<wWuj}C3<=fXAO6pX&@G`!0R`tr2z;_hQP@30LJf|HZQargc_cQ?Y&8#B5+FBiYTm>wRdV>;UGdNtfEcHGX}lWPtKv%IX_Cn%yrQ6@+{-+83mPvf(4~CBs7#jQXl82^5WOJur2Tm17Q}WN8-GEHilqa(3|=;{Owe4r7-VPy&&escA2eA<lWhc>j3R21i=nip;0oHj`3TNV<kj7KBC;noBLMu>$2pB`%q>5O-9m>FD`}OK!FLsEcr?<-y)=91LjH>R7@?o}Y0xm!-==NVK<z*4OCwN$H<I6#9#9OD+AreMN3OCPz(p60D=Yclz$;A5p<dTCS|1Io3t+n?GivQcGfq3x6aOchFT8$gbgYx=?qg;*bnd#w;ngb!MaU5;!GBQx)dUUK#Bf>y{_gNgG#U7d9Df#CRja>_8z#eDR`Ns&86KH^$}YFUARy5gd=PtE*_lTsmW+!`6DLVGUhTBxw=v8nB}oIW%qWZM1-I7-{9%OS3)D<D6w_S~!PhWQzNk$24T}epzfyOt*iaPFPd2xV1kCJb;F?H+#2vr6jsPPPHM|^?BAP=*&#E^fX>ijh=k46qA@4S1(Ucl~aolLSp1f;-2its=Lv4cXuG|qw$9v_2i%XhIla|^rmf3B8AS*B<I~Q0X1HN};(uXyDIr&&e=2y@~EHX_Np0TLbf@c~z)FwVs66KVmk)ad%w~*xlFojV3nhSTMXHtOWLv07=EY#+=q%YNCA$BpN`cR>f%y&ugndbX{YB5QD^2>`PE5iadX|~=9u<f&Foj*YGhN(r+#x3Ba#N(4997`Ic?Lwav%Siv348(z_cs88OwA<TjBplk9ZCZO@<P9-1UgRR|Q1^n_ldnAA2Gp;a9-jL}oFw>W2YOe48-%5sQo5b6wRJp;M4voJr0zv<VR=9}g-=uoJQ)S7V^tC^a4~oKK<LH{meI$+A|&rCYzC&xH|-qJwKz2XQO+53L=M9!sZ%fg+^2w6Cg~BA8E+-O#h|ofXmD7kSRng<2hu5IF{_%=inB{c<t5|=$?><bRm-cu0lvaXLEA&FN?Gd933N*$h3>1Ztoh_KWd6$3p}1JYQIUqqbkps;;T=#&u6=!xJKDWaBbXznD=iu$P32`q*{9|AS;)Om&M%7D=!Tr<K+?`4QnZ&kvmdd$-{iV#di64J!jJtxc8><-FI`tV-qK%&9Nb<x+Txn*;x_PQ5iFNa77W6+0_(VK^{o<C>JMn(nNWWxk5Pp2a(7Y*jAgoAl#Y#(tkjr2r<x3O(I{r6tF6j|HY}mtg(<#NiJk*kb)zUBTfAzcA(T^v)N`!0n?OuRa{j^-(%+`3`RmVmWmVI|B3?T7x_>*Or~|^V@M$iIK~hvDzZSO77hc4nIQV2!%Z&WUT<jVerzx_1W^F!+YQe24_X2wMB2zqc=8I^Xgay!3sj7MG-nIY~Tp_#*m1t9(GCTv{QrGY|C@k103&-?=3u(WdJ)>i68>KbALC?#JCaK&msz}A<@6o<_sW<<m`nur<+7=v0W4uG{u~<&Hcl23ey$rG1rkICRi2vZ0yIYbov~aX|Qhtbn!RTu!Cghjq<}JO}DfbT6-rSJZ>L*j|3=0ige*ijOM~%}Z+KIjSI%#Nz72w--Q+a8bMiq%**7sY0?a#4K4mMrP@^6wARu1}}N}wMnzDg5NEbP4VeK2&qHzt>RXna`D^sagnE=8q*$yWS%9rY9Uwb_%D@!V%kE&brJC8XmeR1ie>Hdx2!x*scPntc@#?UD~5#6eYqu&zN{Kn;YzIO`HzWD_!iPaKi{1-uTKPzO}(!EPfHoai8P6Te{HYkmYiqAy%+u94}`yBZ>R9-*?~BP(^+#0sztm~FYWiF3IP^8r8&-tJ)o=&2TkF@_A667BXj%yHJ9^zyhycBE*TE`0>DJS*$ge}tCwm(7t{m=}zTf_W<l-JYhmE$!@SqCJ|#2~Q2-eA}M$c_U~H#{>kFq>9<bk0kTSm#EF*Gp~LeZyV0+Iv@R*ZX0>v5TS#M(m3axJ^?UGIh%QQ74YleJoxk8;ccx>nUM4FHqx7ll6_uPVZ#)Lfm?s=0&K3npp`HMC(jqxIx5SqC@F(BlUc-Gj1x*Rkf{B~*~QxX7Z;M>%W3Gq_#0&fK^H%d6l<o&7L=lPkMCojm4Zt~8Rp4k+0J;&>v3j~n6#pbYp@I$Ox!I3_*&<*NkwUrcm8m}?Lv59VDc)2tDN+7!WN#h)%6C?)HC7M$=MkxN06n_Qp9Enq#u&eMP`aZ<IiOk1>UA<)FMe)s+wAm>sF%O)a`{`Dd$cLWkF;%|E3{r_#_nH17Yx<G~HO=D~Wbpk89n~Higa}!Txo(P%Vm>Em|IE`&?zfe#r_Mn*bH@xj$3=oj*my05Ngy7g4r~04)LmlDA|irpqR+f^>Zj?3SDEMey+~RY&sqV|A0Fwoi^U-kZ!(?pZHn43{p{D5sr<xiaZv459SO2Jde1t4G@sMbZZl1D=bK$2O^mdU<sa1XDJFzhjUGUZ4+04*X@TN*_|Z1MkQpm#vC8W!({3o1z&ypD1s;<0i-4$b1l?+>}&J7FV0#V-8dtrR@7UYYeLgi-IME9Ld={u+F}($v~=kDazcC(thyO`Tdus%fh1l5>eD2oi2jTH1#m3MDHFXG*9PR?9bob0UpLs|Ku2OzYS*RlX$~15{tdTNZ@_eO;HY7=Bc+;8kLB^xAPO}pvznJirYE<y5+X+k^B}Fn##RXp(D%AA>eu~yo1oVbfqtVGDBuiYB{NUo846J7cdB%HsHT+EJ0g}`V0fZRK`QgcjPZHp7&8;UrGnM*M;H{6m`^Yq5X6NH?2DCmG_(FMN;d2fB578P$85t0U{U+ShT$6w8cDLE<qAjFW}D<B_bG63t&1*h&ls?JgK>u#SCf@BA0+KSW`^nl(O4&nX4%(mRg4ORNE*Xt->y$@`p@r^A0q`zEKpqZg$Z;r)+cYh%&r&O;|yym&#ir^tr%sKPH5R83+E(<>-HehHN8d-6LzK;H2^<a&UxZTRf}(USiddn5B5vc{Ri|D~~c_{Vz|RjEf%Ay|F=mq@embR!!O7{@@KN9;GM4h5ZD&IGNUga;U)5^s&VEwp<1*e9|Ovxbe^6>O~-gDWszZjiV$EPi&~BdCe0W|F>Y9?CcBp5YFtk(*W2f5Xtqg>!Ns5KjVb{5AA)&r_)?3^95Um?&F8sm#qRI@f(+Cz)U3+TaT&%{mhTa_L-sUXt2Z6c6MqNG?Axbr<$E3kps|j{a~%4PtA6NUaJQ_wnvi0$EGvmw@I#rH}L|sm<TYb+ghdNj1wvA=V_Aj;y_5ss2j?D|0w~XSM4CO&o32`6*dR(=q05efyUZFe9L-}>}(Ic<b_L7cmk1bpUS#ch+8V(F0*i{O){PTvDHx6e^77bpc`<qP{i{s==-(^VZBrj_cLlyA$1V<qTW5`i&LSZSG?2X%OC)E26(wXQu0&yw!IO0dG_IZDM+i&4(;d*D|W^K2RkF925abnwEZ2@<HcR5(Ry9{t`9SonEt2Gt#YZyi0GY16M8)TTRmSWC^o5_dNfECEi^InfQT;J;MQRuA%AimjceHLGFwKB&rU~|X6Z!Qm=b<}B6c#cGfUKG-4Y%*5UsM}9*cfk?=|73oKx+(4gWZMag4!furn0N{KFxq4F6058+yERTOaf9QPK&>tN@W7z|DnX1QbATS0CH9@|}_P=ihNO8}I5JdNWW1(M!@m)_{I`#$OImHIxNVJp`S$ing*aiB`C_Y}mWX*t(WF^b+lWF<+i^*3oeK9&`lXU(7IEhMKnzq8IB|K|Rr%nR@MXrZ%13;c$+n=CRNiZ~POZa~02=020I>30bEx8SOvcMb?>(L?e$kFIaBF-szk*>vR?ZqalZqM+V8Jm$$2z*dbx<;6v@g4RZ7y>vXG>z8MyVQ!p%CC7D(Q3pa=0jEAyXj+KRU&&%F?2f)_ZLu{s&!3W}bYod{VsGghZ0p<!R5yG)PJiATDl+>4qp{)QoHvrVc-3KVqNX3P3#WPxSMOFn%Prq%Kh0|Ny95dT<Bzgi*alA)*-Wg+BTebA%5&>Em`}4bfZ_C*K)$CSyoJXiL_2&GcpKZc@J4ai30(RfLE0FaD>u*kApF3IM@N`?0R}JCFx!j8KJDIQx42Nf`?k%ku(Q3Xbilk=Pf76+#E8JYJlbSV%&`HC1U2DKFQ`SsY7+15^-7u5GJ<#X6<Ab4=VYEXCa>K)RP`GG=55LJhRP4DsJ2LA7mFsq(?fFRM2(9W?l?Y7~QWDS+nLscU;SQg&@dQngkJv;itF#3zkS(E!CPRLa6-b#<OaZV*lA#sDx63&!6;e<*ZmBPIwhc;sNh0?3l19G;1ohV?rWT~%i!CDnej~ramR45`WRCRqBuQ>`)8()?<`A0Kpqc$O_BT4OKnEi^OdT!bXbF@|D83v$!U2aoPB@Q9dk79!Q)A7(ynIMuE?8c_vDbEvZPaw&3Ze!fF)}viA<AOfbM#kt#zlZif7*Y>6muB4Xzo`s7BIKQ1X)b3OenSW+o)vfQ>x+VF|!4#=`0|B2~3oW$)F^9S<}h83W0bC;^KDMp!aHRw2}P+rc2_{R+Vd9`YQH}-fEPGop(%MF7aAz^g$5kmtS`{o)5bj2h^r9MG`?H*TBE^SoG`7N$IQ-FvE5*PqRWQD|AKHwhFly&Y-42_@dIAe6ynG3+Ur3%3yvg6(Q7O^Ti@94afbNCjv%;{{vfz$EZw7dckHj_g*GqhJFhsVr%Oh+)`O@@9FB?!!1UhnlJ;@OIfo|KFY*K0r8}|>|n*bDnUJ(9aB*Ege;B1{h$im#}d$4g<U*%7Wh^urNMnQ4fom28m$2#gnTD~&jqi_v*|@3C>GknDiqs~(rIkj6I98Q>v}h&oI!j>n@ki7W4km;&pI+)^BG485vUClt(ryfNSu~&ba6}yh_Uoy+E_z0_K?{J`(oxG#!p?q#f<ceq@{~(NU0K9$S|_o=`GI%tx5Mz5CMSJuDpdrNfyspijjE5|1ql`LD1`^#qRqW>eMT@lVh@f99)kW(Awk~wpjR42?a+Au#!Z8tpkbp(4<~PYwY02&bJ!t%11VvO5)YS^)HLISZ4BDao21=#0>e5bs_-b!WFwrP+!2!467Z5>tBbe2`kKvt`YbQ_BikdP9wFd28Z&PVdg*6kLk9H8SXT)5eBQ?U=tK~&ES)r-P{o+9>A(kOmbExZ-TUC<p;oQ1yie`e1p~g?2371QiA@+2BAf8g9KZLL@uK_Z+qc<rfJwq5~~2A3*}nbFfPMQ=vl?6E_5gM*bQO;(nHmze4hRz)XfUQfj194(P4?s32iE#$})$C1Jd%X#Y3?(lgw%pe@sAioC=odhiCX`yh)sRNe6kfP39dsN!jjOKLm|vz!IHzM?AK812+1j`teaot4ynfKKflB-&hl1Q!C8(apW)0-YShFy)8H%;NGZDz*|mI{k4fA%3WUjocTP$0!P|gmdq$14{g3B_O93$QrT%%CcjAq+)Nv1wdPZ2``Z4ZERkRLbPVv>VnLl){GC~a{Kn~3Zt|=};bn%~OOOUj9b^HBfS*@wpFaWELH4>wOS5{#y6@*yunX^D*~+PBjbVw&I+0*f@{!quTU+tWEsM(IkpGd$h_<!UJ21WAJ<4xuwe&~P;`S$UC<bSn<ZJzIN&{%=Y(Ua9lSrpGkxqEoe-)z2Fd&O69!V)9=h~v-t6tx84=6cGt2TeK@%-mo-tKm8=8RwG?X}GyRqLcpGp?6l2J-Rq9hx^NdDvFKskR)XXR)9=Y?Xh|OdjlffJNoGLjPe<d==a^8_NvFRL#n2_bU8RiM_YMqQjzBO+n)!7vuf2T7^zFP;yG;V&T}^kT40a8Rk8r&e)tQXe(4o65no?R!zYdA*`W$C)a>5W26_Np%Sw~SYH}jM0{RyJ4?Vm1LF_Q342t|<O~d#^u1z{sxdK}GlVg>fFVB;-Y&?8>B4>fXMn1<<VU~jT;D}c0R8ua1Ijnz4u+0v0;DZ?ob82<p7jmPn!#@d^$L=`syo<x9_aWIB2Xe?XGk3TvYUaii*E&z?L9&OP)8$>!fk&CMb0{n7dg9fZI_gBCI$&BUzU}6k5WtXWc?8ZaU-BCdOfMcVwPzf7cVGQN^BL%;*|2~W4_W(luAK6;#I4^slf$6fkDIzEwvTMv=Z`(>kq%eR-ds}`X7O%Y3P3y@?9U)wX0!rch#7jHK@J1vYGWy6iSQxktkq1@T&Z;l?~vzF*ps%`47=@QXFXH1Z>5}#~b$ma<V1c!b0WDV*wz}4dltAl86_;Q)AJdC#=6nr7)+;n1-mL$?cXZ*>y0UjPVk)Re}?B(tkmnA$s?n0_r0<U^wb)j6PFWd7Tfe@B7{wZ`>Xc(V?yum2+Ubl_;0ZeKNWiWV<;ZX4jGJf5n`4oC5SITCt;02eU<{a%Q$?q%XStzww#h!eee=;0(TGJ0B@@F{NZr$|Gh13L=XC{7E|l5S37+F;Vi)xzkxl`VZ(R9~}ao!CiGu#YeDY4D5o9sH0&87c<f_+v*n9p*>iD-%7q!jxgZi<tnc4L3~0<l*Mjgap)Z!-6PX2EWCh>``%(qJq6b*8%q0=WRqjKwi$F@aEU`aAH0hi&=tj>QGa?Vkaiv$8=@!_qL@NGYcP(tX9uM|mxqH3_<3OGpo|b)iv<gGQ0W9#jgsTQ1p0!1W*2*egofH-8IhzoMnxq-qFAYi_*lgSSXhn`P7Q&S^H$pvV=1RT)Y48I>jb?dWJ9+u^J(fS?<eux?nln}#L|<dXM^RXvkG6CE{TtYDg{N?vy$=}%9d`DrwVSF7?vkOzQ!m_Vf8aZzaIt@sl@Wheko8U%|Ry}r&2pMst7@@+HYV5XLJ)Zu(DtlQ^MO6Ay3R$bWI6tX-NC4K{TSEn)!<POnE4QaSWRlH(rD8c{U@CHIrYI;EpUo-B*3+=RKq7;klC)+c!<8ObK);naIWrjq{X-gJpMI)kr#W_%^K+_Any-Aqf`tqrJ9b!x9opDuAh&uf>x=Ui9bDfCsQAll;&;6>s1P*@Ky&xUN+1aP{@Z>v^PyzJY!AjOnxS7?efdc0$8csf_HA7aWzuU3<Xd^@h_>i*gnDmIG@pJUYI+5@}o^ah>cth%VsGa7U1zDK-lMHr%7rN$g^)vnGGlM8}h?>TuA?#L+oxfDI5mV7)Q^QVMiIp#aq6aK#!?a+MIF6c&!%WXwDUdqa`;r8!nOkr{i(LpFOWYS(9(!*Ire4%WkO8UvUzSf4qCRC3H!);=9G@nji;==~7PX`Q=3R!|b%&rDsRbq3{zAxl@B)f5T_X+T_ZxstD{pweNOFUWK80j#nBJ{P<!27m5lO7(RIUo_W|J~nv}5bBqnuKFPREoC9S>#+jM#PC%?BAkRP_$@dc*FmqOE!e1_PFCY{Mi>l0IWtr&$69+zeVRT1fvS|rILnu!oU8^-(YNAF^mXt=g>oUf&s)CM33pj-z@tY@W=x^R*IGiF2GnGnS`$9SkGGmR{iEX>Eiy)l--58N$(t&ETa{of@!o6-bcnX0v}2<M6N+>PoeJ;cTNpO=y#}|vHSXO2s(DWj)>EXEWvKjR`Hl)94bCRDD}HV~8(+fdcWZuiBU}o}0BE)DRK8MPUdPuc!ncZ1$JRzpK!v!#ydx5UtPp{~euCT>;4^&$7{<C>1;QAC^t_YdzThSCF?MKaqdY23TsTZ5YagcZ<hBh4E>#q^i|Fe{d!d1;ZEwuF*b@Z21C#@Cn5Nj~kjS84;`(~YWd@eUtX90#==%Sz2GZAr*27%VYv#^eAA9)fE}}TiFWQ+R{3-pqKGoy=@=XN!zeI$N2LrE3K%-^Pg=lP;iwp$r{ouM9#7IgQTk**UJ!n02amVlv4J=DUGX?V#P+=)F`}i}@3}U{Sv>y5~Do;+QufqrS9-2Ku)bbMd6`Xwo{VuBZt%q-$yV?6*$o%ihN^6mNTQ-XB^I8Mnx=$jf=1b!ba7D<|d#{n{u;Q>HSAa~f{$w%zIyTj}_suAI*NkS}xX3xB*!UMjZ(Wb`8#lJ^_){GmFxBEP&~+AeHiwRP$BJ$0qR=%n$_?0LO^x>O@n7b)9BcdLopDmWZpR#avlx}xZ^uwg_J&qR7(rE}Yc<6x@^j~}OouqYzKTUch&1qD-$(@H6#>XONsrg@kWm+E&b?fLIV3Kn?7?@{tj=Uyfl5pEc&UBb+a2W<Hf}`ctQVr+UQ3fJHQ9acTCLjYBw$HPEo)!KYVd#z$nxg$JxHq0e+^u$b*)n%WU8;D1UWG`syU6r7QTIXYU>k=t1G_UdU(7(G3(On1}yYtVgI-%QcCMG0#WAd`uyWV4k-sk2*f06!l?j=j+FUB<hhsqg^qLdG?D`b`n<GhF$sJN1|vVc1XJH*TVy6%LQi?)3)+V2QG(84Z=%3YF|Z}Af_k5^bV5Sx0dasbEh6c%7DQQ2&nbf|X2~(&@P!N&d)GCEbLf3kPE-jPF#y781*@4sC}0D>V<VbRxTU9`&Fa9W`1uuc8%wZSi(?uHilxdvnR_Iw5*BUjFwxq*pH=R(|C%T|3N9K0qlc>rJb>b`Q`d*ORARuS>aNi7;Mghp9~nmSR*%wkvNA<KmB*fV_mP&&^L~(0S7jG%ClqZazK3q3BKx#l{J&QI-tjH+_F}xVTL2jok8($c*AP0Of8L{{5NQHd0|6HHU-j`%Gy^0$>w#z7T}<n#kJqWvi3=YvBuy=VLQKtLJwb50Wrko<zP4bGK_EoC<h{+#eKm`=Kb+0B4LB)WwKoo)G@mG_vk)GG2NOM#Z9Lh+y&pYCn%H9qh0JLZvxG+4JbXx(>BG!mGkl+0(QY*s2@{Vt%;B6acd2uV;t<8tKr+jtlYQ24mH=FsM6b-H9I)naBtuRzN1N$A*ENV2yCVttysD#Tb<Sraz508GK40$Hn-X2ox~;IX!QhKmPLLo>eCFU{@UD`=f%tqQq*yHvURLYFCbt0Ey<Wu@i6$Yu+p*6fo7?yi&qX2TG@s$^*{=x9l^trlU4mNz`RZq~n45g~d=_{4o1Z(cb|?`dhDWAWHRozwLzyh?y&R8?h=pZoH0{-feDu)VNv>WMS&)v3spbu(Un~tUjM;l6?<=Az9e_p!j77eU>SjiW)bq=xRbL>%R}~jb5<VBEM#*ELtw3fygqM<tC_F+32proj&IT<Z4>ku;qQGoFLo}bdF?`7!5upQD<k0LYW=NFB1Gdn>WwTU>cf~`MKA7cH6VoO-LYC{S0_AW+vZw%e&twx3+mk~i_&mN1b^!=gUZ(yXoeEUF?-C<C7!R92$qKm(2*>edBv4U&=}NKUOLRZ`e8kkHJn2ywcwMP*N6t_$-87Q$8fl@gs63X!uGS8_${3PaPOf%8l`CG_X7wZJ6XY+119|RWi&Q_s!8#$B!_%6&J&?asH7&ADzMf3jeq?=Oq>+szV258s`mx`j|JECsKw4p%R+(a1r363rkSP>)j9QpYHwN5nAF2(*qM%YS$Xel6D>Nce!&sD0$@&&$Dey2q8a1Q8y{GB#X+Bze7Ead17$4UuSV_ID>Cj6Xqb-u-Q60=-RJJvRNzqy9w&uB^0wocK^}}E&PkZ$mBs4m>44Cp#J}`#ejSc+SSziu#NH1VPO}PN=@1GA$nSAImjH?o)pdzpL<I-mlmaD^133bP6edZ=UMt(_Xx+<rNAB0~IaR_Ya2SO|`+Wk39ku~5OD#Eh}C;Xes6h_Y~PuLltOzQxVYRK`V$F@!0+-j}8XYlH>lXbSSrwL{m<6N#(#TXI)S&NzhzS)v`Lzr!7!|_Rt{a{vbehj{s)Y-%Hi^SJc`!yembl!O|tpNvjnlL(;Q`4Ki#O?gb;^Tzg9UbO_aCCN8IKRviX<6kA`;q?J#*uZz3Z@pBQp^v}k=9*Q!%~|o51<)?SJM-IuhLIMSFJ@-VA{6`9c|V1#xr^>qSx@8o7j?%cH|=!<ZpPw&}LQI@vhcll*-wrGtb0Ilm}6p6ro`uUZ*;=W<_&!9cz_CCGcV0WBz%mM>z_Tz<lD{^IaS_o5$y~OXG|jR<lSyQyy`;g|C?bVFhx$Ac&<v{>GP`9wpG>X{a2fj6@pWkqTtViusm)Lz;_(-ERIcf(dAp`?(H|n+-)!$D`EFKu-dJj2}6Pz#5Hi0?1jOXG1~P9cdCQ#(s}5J0&ZEpwB7SgUzbWN#oLseTth+z0gwp^*tLR0od#GXbkIRemVRUSPu-7!MCx0EVl#-d!1&R|9O35tmExC1So-@mYa~ynTR4`<;+Ni``5c3bW`dXyhfm5W3IcDm(tTDT;AE~&Pi)HdOg^5{@`t!PM5P*^y-F4j@4ZO^7de!0whIW5%0Fw)7@P>y?GKi`SNYtK!e97>IG|qF@afB(hO<`uv`RN*%4754@wbC8Tr;oKN+P*Qq}7}(&$wMcTPWeKv&)Z-T%Mh;Vn3`10CfVlfKJ?MYM?STo|9rj<56?`1&k9!47iw3n)c{7U%*m!&>>dBDbWZm$V42s}X8~CNvXgAcT()j#XAW8SmF&^W`t8VxT_>H7j!Ymt-pjuMxSYhIWVTIj1-<kIOW|K9OVyOdGnYuhWn;@x-&M?br#8vPo!n%tY)yL92wh;ZOu3z`my-q}@gS913Yj&$_4PMgmb)iqNtWB0ee?-a>ETUP&f8jz<T?QeXU=Z^2jV0Rq<uU8cXAVI<Y7*UH4Kj?&W0I##C9giWNf>(4DmJ#(r;5iVuV^1@1N5{*1>8NbpNiY-YvBf@BJ=*aG!8<L95ZIXDc3SRrH%kDYy%o0jeby>oh$8*=KUqzUU?JkZ$qH@QQ@eLRb5aj(JbQ|kb&wPTSd9%7AtY2DjBd9C!o>aQg;T4*&hYP4TXo>Ywl}i%iDaICi+q>3Nv?{f3j7-5%IRH~>T=ya?=HJ@Vu&V5O7?HviV}@S9Ilwg7%r;OTBD?1nXgBcbv}x_U>XSCFS|98;pBqu1r*g0x6h<#W;?DMo_Y)%hYG`4!P>;hnWFK_2BoGf_LT9kZJ2y#9yV5Y8)4ir)g7{UaEqD&~6+HLI%1lO*z;nBQQ?eXsZ2itn2<*>XPn7krXE*}9aY>)Pa}Y{>6`|MZKX5gGNn_w@ciubwpSp8?Un>?izZna;4_s4tr_`Opd|Cg&yq8SAeoOwr#G)bP3%ZvL-$7A^2iKQTX0G*01CX|17_J%AsHo)GD3go$-dxsmDG;dJrEcs$IaHnt0l(YwCI`Ro(&(b^9=4+nFw5_fxa;x=4QIE;&VSODHZ`l-URoZ?&Fn;q*@<DCfO6?EsHwGglvb&mUJA@ny_%)2ZqfZnSmz^hXQ$2u0BOu%J-)P-!Tjs+%7AX03}zoSw~EYNoB~)i47zK=kHM&_y4McI-GKPII@SLOCEL)4YSoW%$YJdK24@uapiktpMq(hD>VtUa9M6#mFrzQf&9xp@<fW9U1AA}eVMexgi!)k*>~})21(XaHvPG?n9*6_<Um^lD;iKS2Xk28AYKl!9#DLf*`iDd3apjEJlgPVrR2>YlofGV1^q7IIY(*)JT+a3k7_sLjAT=Pdl+;MiT9+d=*gX<St{@hyQZnNJR%*Y8NCGihSo#)Vcs|3WXk&iD;)|gX4l+_WtM0`6y%!#Wd!{}R>86nsu{+Z@AKw>zl@K80XPmV+Ug9z2zyvY#{{*fQ#1}Br7+Vi)W0Ele!PNx7({asO4$vNj@071d%|&kStg7xIZBbqfGI&h^K_255JA1_hcf*y*jRH}#TQj;-C=@#4hl!Cf7G>cR>8|So6d(kLZR>a^siNWreXJmQ{Wos&VnyaK`x`>sF<QQKS)&Y^&>}bLE%;<dmWF1rVX*l^f0OreRV$KM(ewS<$``L+bf`Znbd!ZE%HiEW4z~@67D723!4ov_m{lV(99j_Ob#1{r<lUw%5ze^Vu66$7VOyd>{x<FuvP5pm-r{St3{xtMaU?(p<RM>R!V+e`ft4@-u$+gUbcX&pHEe>#Sb`yJ@bfvwUZXzDZjliAgaI^3H5yD|&I#8;(TA;Jh*cOM;M@m^k%4eC3=2@^@mA-YmndWctofsDS{TWA*)V4l5&9dA(;z(uMLz1)8CTRmRJWu-Q+k6~rp2GWUTD=XRZmYGF0d6qz%?PBnVtkL(6tQ%D1OgOEk6H%mV0GmE)KzZ#T1_I6RXzI(A*mDp=eaXM-gxfW=jMHf@x6#a#2%&rbA#?r7F5JO2K4eDH)+kF>FDVsU9u{he9}RXiL0!8TZ`ZkkpY7JA(-0iT-}V8R3V_N;>L#1bp4l@{O@B8A<UB0CidGUp0J_4YoxnQT6|jLEvC2${L6kkoFYXEH{NzeIbXtj_t~IbyFpnhduWswS2;0Mpkcl0U%Ryt^zZ`uF)AT0fCeRrU7kN7=$tOIin;pl&w1-#7wz~O3d9|R2EM~(L5CRnO|sVEywd);#v8x^1O=jJ<7^GVG~j6Fcu~TX$`UI15On!L|iWC1oP2YyI#N+^8QL_Y|=AR)$UO6dtuKdKDX$7jZS#zKOTW}MVU<(x#wd?{<=ME4tY{w#C$6>(+65JpRiP-<u9aO)XWipQ~GzhN>Hk)tWHm@ZdyoEh8K0mcy6jJ2UGlEDb+yh#u$fdZ`^HqJgkbAY`SeKY&BMZy+w@BMpzEB3eA>fx3-f@=p|}Nys%fj!H4^IeaY>t@JJ4oM|D5ws4@a2A&P^cW6v>I7({h@&Zoyv?x&q{4y+)kg<P_raXVgT>@Gz2hE5By2Mq8rWoJTp7dofiz&kSYqFBsoE79z4B~e<qBr5Dw(c^&2lm|F&+81(mzqO=yGJWczWY(m`rT3C16f}s!H^6?ZfO?Sb2k)hUJgQ+hbig)F-L>pSgx%z~C5Y-@Ix;`>IwCtT9!F0=unX}C55stJlSI<aZe6;4!-W5$l|~PJ?y)rTC<u@J`+<fS-)S2|o@V%>Jq3M-CA~wXwF!%+!^bhnTD}zQwM)OAKA#rhQ8u^Hor2VqO(<3NL4~o~L;h<9Rz2^nipUZS(jDv4cgzge;o#5AMIZD-#$7PAYT5eVb`Am;r&<kYl}B@(-r~SZN+l7@9?v+m1);*Z0t9upq+PD4%vqh$pFKrVbOdM`Yn(<K+E&9VPV4ket;-7ks&r!&)ZVA=_(m@|WG9{$o7e_KXw_ZjJP^LiS|NuP!@bdd4owr6s+^}Dka&jlcO<nLP=Z0Qy~_CBz@{tBJEL8iY#$^@7ZUP9J`ahio@V?PHE#jEZs#7&$%8cViGc)z<5R{I0=1+{{vfvm|H3R)x>-fu8e7X{fAO&;;oaIL#dD)yKJ-6!RfUgY2(?xO<0=uLj&l-oPXcY9<2}XHkXYdec=f<!shlQ0e_cM}4}2#$UY<uFr$h>xG>&CsB1u%RnVZZhL?Rw7Dqh4LMDn^OpRmrmD`@N*<GLsQiqYBQ;LR}q=nD7I@mY=(y~{mF)-?@|8yg)wF8`A9l_rS;0#5spZ`pIM)S>rX=0bc5Gp?nj_qB#qJ+%Jmy|JCs)~t=T1?e1)Pe9ArYqiuE`ztL(^;3Q0Qi^p=(R{hA86CVPN|-BA9and^;+pySjJXwStfkD~NC;g#GVv&z)(lj9XPv}jT#47b;S{513Zafwt~P8x2}Bp@^K9gwh`EvDV9*jj<-IgY=faJYB9$BE#%7}afFTd^R~^h6Y|iBb+k`o7I3jG{5S~`nN-d+M{|51kO&;Aa<`9tJdKQg?j4Di{K&_G61Qypg7C#><Ut1EVg?#6vk$%;?eeJfls>`|E;gHyUhgh;zEN26b04wF}D6_u}tD|~zCS&90TDsu`8Y0<7j^?}`>QqUxNS^&w+fBWuDF_MD-ekI(W!$F`MKTOPStwkQ>)6#Cej$AbN{z!jpNek8R69?X36Btb9)Y-AF=sRH?~aaEzdCcQ3c-M1UWqI7ko&v@RihVzS>>@(iry8kvvf*1EHObW3$KwTr?`asUq^AIiASH^He)r~BvWfH!-Csx7!J7cs>~~)0hG4u=I51Ie+u09D{i~2^cRv<5o!fMDY=*pHsLr{RSFBVeLd9V@Rw7n40mH&sVR6}{tf8GK!C#sy4s2oFCYB|zqPsIc{1em(OFP!S8ANOX+HFduAjSvumXkJiZc<P`83w(cp^i(phG{6dzgC_g50vJX;v=hePodiEOW`QYIZW)D%G)?X3|$GsoFh|4#8LfKcFoSmeCKVc`IEBAZvXqA9O@LFU#mA+?N{MmujpL#kGneI&s^BmAmvJj(2sA4LEv*d_4|qFGdMO9KO$MD&1u~4;shdAb4WG$CReoT=+Pfwih2Xc-SGl-0&?Yoy@DqY>PCRmpE_Ndj;scMm9>#b+}C-YY8H&c-Sdn?<_gWZl8_DMzDs{-J~y<$_g;<M*X9;{{+BqoAeF8Dg;n;I4*9&Ql>KQe5$WxK88oGD3KYy!_U$<t*X3DH7>__#svJefVK$ljv7sjT63ob$ln8w-U9zFR!egAls0;)FjfLst|fg(CNu+QtcC?h!mV;db+?8j&SPaD{tYDvYffc2iL~mKhT?UQ!aIsEG)t#*or9)BH5S+(<Pa<jKOD}i5gomf2I5Ll;kSh;S(yXSIsq<xmH<ooBQ*uGuPiA^@v=3&3p>By?}$My1@gkhhix(;RwCdBPXV`j6t6k=i93th!av4Fc&SOfxg(E!40+o=p6Plcnr6`Tu}Ewx=CR|KLGU1C;R|w6o<v9?w(xy3eQT<MA1oz2U458cApTVbdpn}=3h+lvrIO(deoNi%ugBnomX^gj%R0@nBUE9&g6!!fA(qbQU?!v?j+dE)nW&mDay9}To6YlgC&v+s_%IFq@wQt-aJ!C}7Muk_YzfkPWh@zC`jkHWuZ<ShI&e=UmA@wX{3p>W%mwSzv)-TvOU}@knL{C@T+97gxlXvH<MC5bI4*06Xyu;EFop7dwxynx+F=D92=bEuKhCZ}>?-OF1i8<qykPxX(c2#j$^}KNW{5m#a+h+Y+$QY%<t*0vv&f8nze^JSXb;Gp!$gaq0v_rOd)e#Cig<o5HWiT`bo&{h;Kww2HElvCFSi>avz%)An2xTB1_q`a^dQt5WLbin&9@gSd6bl60oa9cmU4|hexj(!L|v*xS1>s;?e9bu_-UW262Mi2l$=5MV9iA?T)=Ei5o?C!Qkw-)Tl&z^1g4k@zL1J-<dVdeIIDl8-<E|hqkd2ySVL_OZ|H!d?sWkv9DD&d)txSM^#(vJ052(CD~~QcvcOVQ3zF)nm*cEP!!2`@1SYq>TR*3tAOTH)q-u4)83P#hQ~A|9H3C(LkE!^%w60Y<Da?h{Dm)qY*KZ~fF%#=%0<i^8;+1b-#}NoN1YgmU<Gzc*NB}v8=X0O*jy92<aPW%iDDzS&B$*&M)Fijx=O!X8$!e~Nl5mL^P13fV81O+RDe<M_X}|2XlI_bzTM?2{qLx939><C|Df#xtUKdx;S^pFx?b1>NG_V2cr(hg3K#kJ@Gvg=?!|?VBLMRLL1DzuNi0LQw75g*(v|jhJY4~u-BvVQ$MSdxB6EW0vbmPtiy8*fZtpSyH*&dUP2{M2Rc)>yk8|I(nwA@Lmw;}>Ku1g}p7Rk$JVh~`Au_%MK<b8U&CqW_|>Hvs@(4UpFx>O3<Wavdb>ayA3B|}|gba-_((Pe`gvB_AS47|w5)qx3RB2X>6o7YsXjpk-~nLnEg7c1ICnsjLthm_L5%+&DUU?++?n@uZTi@w*WcoOkjG8ZAh_AlZ~ALF6*AavhCYeBA$@_)=Z5-)jSjxLk?ue3f_lEiMI>SSQX!yuB~*;qD%6ry)fbMd@;=QB|%#hDKlwMYa+wCNzGv-+SwgyEn$z{ViLT18Y5wF-sl-)(&(j~{c1@)UR31!ltl22OPV*V#uHn6)d*3HJ)@*sF{;UcL}TRhGMxO8VX{Bjlk3C9FbKp!$hD@=B|?e$<5fIQQgEb)MMfTFGD)j|!w&Rxncx@m2qpt=fRVm5q0C7^GmLYqIfVMyy6O(}+#=?9bN2to*U1{~nrvKK>(@*>WpuYMG^{YtP?Hc5l0_)#ZD-$@GJBAx?&pxnup3vUa<4&XYSTw{*4?f(4wtK9cPv1m5n=*RN%E>wD-S?zw#Wx}`U}4iJ8DpbIDBaKVW#Ab8>6g=eehgtUn(>1<bGU8Y;==-yI`=ce0eTT*xobtvGXpqIw2BkkZfr<u<w5>K-1<2JVZA-B6|Xd0NmN}$xuJulwn$!7XO08snQ0Z`CCO{jMxq6^cBI?zO^r4**4%U6U$N<DV`MgL(a3=CHc41R4(ad%PQ(IuiD&7+lnm$CA)qfpST;e$H)JFmH2DHOPuDwh*djug*E*{LO*WNBRzATl;sHA1sC9Br0eXs{n;cW>EZvzxdv7EsbSk|@e3H(*5u;~3(FzHW&Un}bNU2$u+~5E<GIT9AePn*ug8VK$IIQy*)qtEAc}l=Tg@dP`H(P45l^0kzIVf`EvFw|P5?!Ng#M2ohK=SWu}RR#f(a-!ot2)mBiAU#I8HH2haX+e-WrjWLxQyGBI0vSPX1P9pFB5;taQ%VgJ$F{j9>jBi&{o<vJHi)*913~GYFz^>`rkDF-)W<te6vAE_|t5hnS>TzH|$Sc#nvx9-j$>0O9lL{HADb(~eyKL;(_nT^eKSR#Sl4`#sxuzqH^rU{)>K=9YPAffyeX^lK1Z;G<A!1WVXOj?vTzDUh5Ti|E?>e=;tIemE+RWS<<=Oi;RXS%bw>xEA*42Nu4i7NS2VMHB{6mYMB0#!p3&@o*>!(>J`t%Gt`9Qbp&ycb3fk|x6Z9ER=J68EncBnPn$yYghm{I%T-^TJ$uKy(}{3w>tWBw@W%bOYu6A*Z7W}XFRPf5r8s*`JtVrgfF4t29~l-INKNp5Y2*{H_XjXkr6w#P0?Ab2llg;lLW;q;z)d~2C*FTvSUl^M}=bg0%~sAH+Y$h5SnJ*H-RI+H4sH3(~Jz5?6ns4SX>3{P@pJK1xlT7YkE|8Y%k`5IFexRwFvk9M}BW6y88#+JS7jVR4)7-o&eGda||FEVK0HnXP8A~ZPN#wmyZfvg1rMai)Y_-CQ~Vo-wKP0~<L++&@~balhnYf*h~tnAXB68>?<bz&%-i#|=S>CpvctPIjktIdYa3zX<bMpeKJ6Ed0$NF#cijZkCO{6La9^bGoE_R^hsF@!^HmipN8J6nc~9d`K;hoLA!0|&^fVLD1N&s24LG!ye|^OU-PTyWM!aV|gt)2_rXeT-RJZ>Hoj$5ujpn=UJR&C*8DxtF!MSCy0})wRA0L7;rhTbf+)rFZYx{9k*`-^$A(x#hZ)q}Q<~ASjtGv96K^*ygLigMpMiKc;P)bbK=7*3Y%MRvojCCMXDFc;4&n=9Pv`yDg4iD@|E9+o@yQFjW#^@I>XsWNQ;BcN}PuWJt>o9+1NuZ$=i%qii>KM<ls*ldsgC3!Rl?sTKv%`Oi;FO;?xb#_THJnr?Tql8pVbfPhMY#0iBIf+kc5goU6A&_W|D)<qLc0fYw%Ff4mOnkW=bvS?Gar0eHgc}mOsB;k|9o}1jJbcr$*@XG!)C2M9OsjFMjuTXR)r#mS{d7Y)#WQ-x)rdOs+uHq;z<h{q<d_xqal&h1&G&jlW%+fKXC{vF~MpTAwRemO+A(te_aFN+s*G$uaA>y;yN|u_(T%Rba6rgx0oT7q4IdrWYna44s8mh*DA(3Q0CKwnvkR!t~QAO0@5}-wq2PL9DpQmXwf%=qlA}3JtdNdcv(U2qJ5P(?_5N16%fikNDsm002P)Z>ZKs+y}mB?a4#G?vEEJB<&Bd-RN6s$D0Eq%5@0rOA*7!VSVBodKGrl?7%yboFx!Mf+$Y1jmdqw=wgUy~mRD=a``w+}C~zPmlf2Awl8xffzJb-8RAuG1lp!G^u44nuc%h|?PBrXu>0i&>=#N=uu;Hii=BGp4AHHDErL6!JI1fNE)ham{!6zJINQ8Tw6hW)u5*66JA`=94~15=7(pyQL-Vrf$BttN%mx3uo+kb`pAAb%P=<c)Za!tOdt?-aWJPlLJWephc97KD+AU^h(tlLCSy@1Y6K$jYQVgdr0$iHc1l;;>U4w!u2!+F915?oNQ0L7m<$ly2~{^{bGYEtFo)pwIiv3ACzO6i({SlgMNMjC~#d@){u~+?<NofdR$pGxv@vm0$uig2~<Mxc?S#)xKB*7uN${l5G3zAdw>nf?8BGbLIFpk-wpF#GYz7$+@k!ai*ApXS^^%Fb<55oc=~GZpd1s4p3z7qQV-4h5GiO-i;mvl=Mp#t;@<C{>_}NgNSr^4CF7yDqf>uJBb3Zg*<hecN)IYm?*CGyLzryoJY89#FHNOI?(5lS4{a*hwm%36Hz0rLEpim;X@~{9mHZ5e2JH`?XcPLx4$48Wd+S)6GkT3-{m;6UVBy<OEZ!e7HOZe?V4X}n8l67xkUh7W8FaIk8Xzu=TjZ|~6n1vv0J?MiaW{>*3^Kmm3>zi-#>0&z1-oP7$s^H-qFWh0K=lDSx~&JkbR+&h!c3-UK78T<*@xJ>e|%~!6yi{Dw&nvCFL`w0`w|&HpLPofmHT@$YTxd9dU(sW(95u7eM`jQS_Bjs18qHg6vso>nn?h!e_8{Rn5|MZ0zHvDx(ketSL{Iefcap`Cl)6S6kHYXIEC$Kmx{zbpInbh4^~yGVxU2nJmQFbt^Nu#w!%)Bs(i2POBlBWrou@<@o3#JF29vEv>s|}kG-1%<2eE&kaq%f%dwk~)fEK&15^-FD|v055}V@!CDrd-FhpmzjCUv%HR54Gx^VI4Gq*SuB?U~ka-Zm*q^7IVxoaptL@<BHT#fkV>Y~>@oY4)@l(dFka0`J{^3LjOxPvCxh|*i3P!rf~U=>S|lQb=i%?W8NrJDQqtoz##!bVH*pn7TYSb9#sq$b5Y!`_corim~6^MdeKAt3(9dp1a5H=LRrvUO~}-Z3zuY3Id~iS`y)E6YzQQvVq;`^_LY%lcKd0uTAX1p#!VL_sc?ZTJ&*=hdpz=*lw@=F_&kWskWMM)sxTh=iIsDPSo)F<A-z^tg_4;PJoxW1mk09_QvV9tL<le|`iCL~z%1bm`hLvorjnoTRJm@mj2Y8H4(PSt<!#@umh~L6u#r?(M1cqHBvfMyP8LaK|-4KLKjrqABIOdwM9{1?PXBoy?Z=f5r~%OmU8cJrFeiygL|DbzEoZbjrOmJ~_OI>IEB~z7E7t@}K>EG*b9c5Q-#1e&;+G3CLCLLd%RFy4h%z7{-0l8<&+{dXp94;+F3uDUZ}W0U1aTRDNk;zIeSM%n+^Go$#c(<fu{rs7a!KRs!6DYa6dd;L_hrEd~E6IFr-;*zCfPhP}PKPD|SpW@n3Mj<))(XP#V|@qdK*8RGB7)%F3z7-m#FDI#|jKJzCEEwJ_r=L#tDDIdUE4p*lw*TXX$tX<2RbBTGR{y*aoK3kw(&VwWY{U4=vvsF%;5aFz_@1^U6wp4#}yu_iMxN#YDcUs0|pv`NliHsKD?e0@U(5!q35m}a2!HAB{JFV@l;!5WkDDD7STpki9-scnK^2m7=@07#Tx)bRxWW<_pMMn|pgy9Ce_IS%#{M(rp#$$}2N9GHVatCva_$on3vc=#Fpe%UufIb-XNHwdRCHCAh|7;kh-r4-jDc50eB^UULh`pe@tw$>Pi=J<;Af45#B42^hd9GH~u%@7gBFI^>_DC^*E(`gna-@Vhhvg^x7j<}(cQMS|ppYDvDy<0|YUfBOSauG}H{=AziZJ%gG~HlrU6?_`q=pk&qFKXZd6g_@3zuhn!#_Ebea~Q6f@UP$DY;&sPe&2BnU?^;I<XPgE40os7UK=vqZ?vtG!X`f%TtO+YdutAwL#4uV~SB=n!d31TllE~Ic$i=Yf9HFMU{~$MVJX}1RCTzBJPah21fTli`o{xu^OmJa;*#pVXxQNxZy1hu7elZV@&79&WManTzB}oYm9FIrUB+yGephNIc5zq#*^NRW3(9_qg$M?bS<IZm5Y)Nl`FF$|2y{H(O&KNSq7)}iDEE6=mz^4iCf)SjdbT!+Yq2SI|@j(i14AjOm|GVL5l9VX%;4Sb)WBr@q|j07#hh&MouY5pJK(ybEfd6sDpdh$rggWl23muYbFLDBM?E3(N79ChZH505HL>4LQN|*a|1=?Um{cVrsm98V%?h$GuEj=rO@8tE2wfUy}eY_j_GDH9kggY=SKn4n+I3(XM*x^y+Ipo6By?k@|5ZQixlT8;G%Uv6<Cmmnwk#mM>m9y2iTXM*gbT$DwwIeg2Ge|&{h%2e6kz*nYFfyusdz~;}B2|Z5qWrta9LnEvNe{a$w~6PC*y7I8nG6i$7M!WdNjoH(QGJec*v~a4aS;R-b7n40^o!@Mv@3uT*W;8#YP$BhrdC8;gYOfkkqOT)$IM?FVC>Ej2CL&s#Y;>W}UTxjq3tmQ!U|lnBR4KI}`<HgQswFhA(Z3(;2b*<$MHKJr}})f;=`-3SVrgk_M}N0oC7`4UPT1HUAR=wweyZY1fLMk$o*ehQa3NS_Ocu8WRe3Q$Oi41KW?n^R%{<~K#7NMCbM85?B{IGb%SJkY~J0$e3yNT3+mmB5}Lz?G1%+Ih}~U}cZ*4n3yyYHJ`7Bp?{LQVF7GTv-BGkyc1r6XO~?UNAT6a7?ur8SeYj4VPn5fR2dKhtK6ldM#P@?#CVqW8j|}u;%5ZO6hIQIE*-i6-VH&@}%?g2F5Xi!{N*-%HxoJ<K`YYDfAHBpPPYKZ+ha8wDXWi8Do~t*R~dJHxUSwx_3vsmBUE3>0GE*&*T$kPjh5;k?j;hTEhR6JC<cMrLxNy3d#DGmb7U~IQ$nnqVm}l_^*}=7!&;TP=<w@M@A!gpPAAWMX?-`^}OK5WVxcIiBm_^&wIE<pCj|ZzalyQOeeuz=LD?oUL7J)&WMO?IXOfx@z$L%iJi4^{4+N3Ev6(<p+K7zBGC8!H(U$zJJl*Qo^Q~XwG*YcE62hEXoHH1c`FNm&I?z4h&jPxhb`@J&NqaT$+qGUp5fv!_j;h4*r%i>;O>REx-RH-?F;ax^@9fEyM-)1x$0_>IXYxFlQdoAs;y)+x#NiA$v?)xJ$Y<<@?cDW%gXZ{0n7`4CvDyFq%FB<ibY{Z1AU)FMS!k7tdeIJft!DvGJqIQe`=o)gJyDRJNs1XrSj9_sEuFM(TULJ0HmcB_%A`5D_`~Gdy4&z$Df~)RH3Kua?W7=e+e)-C=Q&Qp8g-qsldF+hJiTYg&E<e$<$xDI5Hit=QH~i1VKVIBX&Vlv1Yo}=&Y)}bH%NJFqduCzk7uocXbJ$FEBqajywT!YimiM|M1@}5%L})r=AJ=Rsi0%u+}k$F=5grmuBvnYA}ihM;V+L*Nz1FlpoJ}tp!k<VMg902z;z3J9e?u6FOBesfx?u2+Bw$Avi+>3P0YYz|7eMf!hCCZc&*zq~28i%20U0@)qh^nbu?y^TyisEw&xFW}elx&n{DNZ5aFEQ@qE4{L(DJ>GVF61A^%g7MIkX)#5T=F7#>y=KLmgp+&48JoIQ1Jq-QhM2k%x$VRqLnwsv&wgfiWnE%&d&NPkYeAkDzW51a;=1i84cZ)WyjEo2@-n&Cq{6H3E`KbKvqXs&L(&zar{2;u(1FfsEswu4{jzJsm^H{n6HHDImln26zM7g!^>wkpK6k4-A%~B3fMl-|Z`F#TvtCKi%bK8HQSj;6RjfwQuzX9CpS|$b4%1cYUIE;zjYk+<<M)1xe&2#azl5xnV={DyBpGqh+)7d3aT0J=P<o+L0^-=zCC7#nw*E=K{FOb%c_BUETq3JZ3nXCpZOI(FFBpDH^Rks5{>-7GwX#eMkOZu<NvTWJ!1!4tIjg+cetCC5vK%s|Q))K^+<P0{7&ZRBXw+X->TKhH(`3h!poaP!Y$?xPT9U<B^I$D_PRdl*Llyr1*hF>lsAg=HN0luQ;$5CDpTPrDL3bG2!SuUN~MR*<7Gk!~LuIblb*^>Q4E|p;$WW6@LL3xQ?&jjkUehYhXLcn)yA^`coFSU#w&mW*RgU|N5K8Hhx=4+!Ro3W)`czz^69X^wa9z_$bAmVH=Q4o`Ck`@xA;IK>}M+pPU^2>j16GhI}m+(fq<&c>r%Mg|WT__665?7p>qQeZ|-pc3OuhN3vw|61;+pCZM?M~1D_bViDH-ZQ57CL1}p@0Upf|U71=U91xQXhUaGHdf|`jB7Wv=T;`E~#@$WYYKj>9M}GG7-;lNtWAdHlnGQVe^x`8V9rrn@OerR(W$J#VXXmU3l?k%Aumj`Naw|)>>>Z`Y77<J))}V#TjOJ>a%>jPu&qR^Xr+?19yae@^KT!AFtWQ#29TKzQw{;I8w~G-VB*Y!B3}hJB6V1n@$>(FS}g$BMPQ$f*4u_Lx`|=2D+mPeDdh5L)=WoYrlt8g-58vHoZd>Kty+;G=U}#$#bta(@#p32``yGOuKvGj$AX?x2ml$7&SjOVSE!DgLZc@)*%dM<~g_xnUf6j_$xSU<nvnGQ}cg8-}P4Lgz45f@N~B}sT|*Qj;*|n9<GXWHWF#Si<bfcbmda<QqR2pot>dOK@bX$6OR$##W15UaN$wRX$it8s&|Q*UmfK(nPa5dSL%w}HUmh#*89!H00$@eE4S|~aqQ5eMNgK1QoFzIJ7EE}v+d2s0nA-7<p=cW2AzF0lLJC!6G~nMryg-USq?W<z9Quo>R4(rb1s>|)pBt#ke4}YJF$ktqO(SXXG=p7HWSLUJahda!D%6H!4U1ooXAMKL7xC>MmSsL;#-hO7Y!apP-}G#O)n6le0v2DuDzB-K&vM?4Mfq=hGoZ0FWx%#t*Y>tC(R4R+v895h{t;D*9Iu^EDzX~N_AD6WEss>v`A!^x4a{63aiAFFsp8m+kBtLsaM@S4IC{xcWNSKbC8qtZvRYjaQPrXXsJ<n?uMSxwl^Mz8E3oap77O2x*hi)`CmOq1eaEA4cue02T(?b*N;a8;ASGCk6r+<%}a^P{^gLpqXy551BmB;kqd0e7YRrp<d0w}(Ha<dKl|@uXM>}z%gh6s|53d^B`MNRSbp*$eX*?{zvI(iU?H3*5cg;zwcHuWC7BuP<NY@(XOxL}a<i*{Pt{E+gY7lm_MZ~aw)xN4GJHlpA%+YPY@DPS3^))9-;Jz_!N6$a_4$Rs%X8Jc>5>+Zn~pI>U3rTYrR-zq%Epc=;ZC*LrtnI!|4FfMhyxf`nTS`Znn-3AF@@OrLx8+Gw{R8EQ<1xn4<6`7$x>bK+$BE{fhXx5;4zC;^<xB4F5QF92W1d+^zl;g7zM~+pn+}y?%s2ti82wu@+qiA?cK1#z=owgC&YWQNz<h07>FWkEwH0DeZuHdDzt%oxrGZ$pX|Ja_!?0-!qap)<Rd`9;zbkDJGFmKbMFRZ*e|9+;5)3427>H_`fE+n8`Pi^sBG)dpl97yZuPpOn&Y|1CSz(V1mEAY3pw%et5{#GvrB>Em>`8sxVDF~t`P_yu9Np8D&Smo_g;>~SZ*1}r&vVM(W(&LM3;I(Q3*@$fAOKQ4(}CW_G5ni1<`flKt4Y(KR&b$@uP@!C+Mk+Mjj4~C^$Z2DmQOIS>8DbIp)HWHA^MV+k$7MCAmR8^n`&OL>!(mIV8-`o_E|Mv7KP3<!^VPQ;iM*(O`W&xO^#=->THYZ8#mtsH2txmdRbusF-D%mUJ?xAJmJKX!%Zy%OYo0+3a3P1OY)GmMdhuK-@+WlX#IZU77VE%Hk+_+-H9Op973X+CSU_?4ivo6*di#Fd{O9o(eDbdWk$~fA~}PoKe7E93ZdP_0_buScCZq&85f|!Hkxln9&rE7y-Bu#L?&~eYL^=Hhw3&#&e0Bc=^N$y3lD|jpkMT^6KAhU9gnKwFSZljZG`il5X4XD5~L41(lx8t1#n5t&ve6_6v9*ubjL0KpIhE#8)a#Dm{}G{uNqRBoKn*oS*{+$T%%8Kh8-i&42t~=mn@PKvG9;n`GS;M&PzAGv2HbEv{5lS>)n^#Z4yU=t6}U%K;-?5x?tTq^1YN*9OCoLLkz^m%fBh3;QYAF+GqA{^XoH&@WXp^*S;SmiXvV#YFUo`%rFKabpGM%aBIo-<t&3c(kq3n#d{?V<D8t0Q~{yX<+!)=QeB63SxXS%zfS}#pT3L6e1PCLO86hVxB$7-5rD>#zFDo#KVb$f^&C$so@5k);0?{*^wHlHxRXOr2j8AsVxW_K*_GA{7W5~DV&jMq=WM!XmN=sK^I3Nuz>msEixw#-x_<zShXqnSIF6d17!n0*+%o&w0Nxg2uY>Ft`?#TnTYVE1(F?}QY4BQ8G=U&9Qyg%xR$+Yyw*sPH=uj)EaYTICl;4Zza@~=^32UlsULrVfdGqsZtHivfSp3`esU=^wu2APDi8ApYuYWzH|8l{APN{;&~z`%Ig27&tT~{yW8cX_arw?sp<z4h$*MT)WCbS;R&qKWfHh+??Qx^>l<8E0gQqKuX%sQ4#w5dIZ<JF~OQ~4*hnq>2<+>dHKl`bMVw}=rFd&$DG%UjaSnAexoXToL7=|K*J(S(*N~-@lfg_0;GDX!^3%vfJ5k`tDa!=#J5Q&)-^<fsRbWBIo7y4%M#~P5cF4wM>AxhE1_M<O7UC9tv*o4R$-!g&COhwL*(yP>xQV4q-#b-KV!B~p}O=cfNZowC=nH}ifUpeCu!y(q=qElrofQlSODRW259@N^}b7QomNUyhSR;NFb1s*}jM*lK0wBvk`!K}&_lfuJwcu|v<-KZucB%l)XOp^bPR<M;dJMn=ky3k9LB!d4&YWxEv_PB5}R~w31SB55{=1(x^UIf5Q0K2+9<tDUXHbDR=Wf+z=m??MXNC0IN)9r@i|1=dlX&Y)}XPU<T1+28bF&7TFeaHJh4fo?y{chfpDnlhD0n3@Y0Xv>E)121#5<nTr!uiO#Rc6g18=)@$*Mp@uU`hv7xlVe<f%VgB{1q<VF)jv8>(FMS8e2G_0N8l;l_MZ-cJW7%`~xK72$5;zCRI!e{Y+iC0wUfvT)v1N&C2Xwflj6x@q{@09i>i?rZMQuy^l6Y!iUCb__)qGA+*CWwiP9H!2H<Xh$hN?_DG3WSdt}=fwE!wjRrLD$#|&wufoZ8BzKsSu*804Qld6YHE^hiZ`uf(iU~!4SOZ@LWG;;L`E*+3BN7BFhzEYr0mR4UBQ<bvD*V0g)Fh`!FY?;FyqIOr`5s}+Y-7@p&Y^>sYbD)g$1d_TG#mh^T)`}2!Iybe1~3y~oOJ5FFVm$=5xlSgyKR?b#EThYBl5Z4CYwtC*Rxm5O+FurtOp8#09yhY0nL#QJDNyE*X1;WvCwdhIxu(#_FmDEw{ALZEV4P8?^APh(Lga)Nv$$m7Gz{ccI7}C(;&K;>mQ4PgJ3JJM;MVj(#oSG+4zz|m3~OIdeWas_;RbfEzx1G<j4Cc2nY-Z!IO8NVLv@2G*MeT5N%s&K~+Hj<sLUXMMVX!o%=Xal3)EFv#Ne!^1bF~(9}%hnsqSdEV^vuOa+J&2bG}I=+#vVEVSGYC_F;bC^xg$N+xxk9`g+&y~qXKwy`;axW-Atd>|6AM!y88ffN$fR?Zk;#50M4PL#A|5T5mW+&~&+2ob=vt9x^sVALeQ;{N+!B%SAcfm1_(l*yLlYian@V#;EjBL`JFhNIZql&Yg8V~)^~h8aXXt@vg#Dv4tukyi|!8H!b0nhF~}F$!w2X0Yg}azyXscB#Y~nP^MQH{^iJTi;;^ma!Nt>Z6QA>1=NJyaQu9q~G8DV0I(%kg5fYHAz(BqX^)juy6w?44Fa_{y7Fw{K#*NEBRRu5MuSkk178Jyj_*zsq8(9*Yn@{N0uh%znAFeCwheqctiX-q%LNFTCWe-%}^v}XV#s^3j8TmQ0%AzeDLskXBXoTv3@Faa^iT8&+V=xh?e^DyN(egATn2qcS@AI7pA<4N4j*ID87n)p!Ad}gXoAmUh%{H5sg;iD}Y2NERoUaR<>7{4jfu3#9+Y2x|Ks!^ezFYkmA`41Gy`gc8aeFg;3x0UbA#SXPSuKu;^_HOPj8e^fo1l;BV``b6^zY7h5097H+h;fe-_-QH@E{5-sbVDo(;2Uf6N&&HCDzYKqEHQUumQ<9=GKTl18RUOR)9*yjHQ=WI%tcf#(Sm(>bi*F}k{?zh}L7nV=(4Xg+WSEyUt!erDO7T9BqU9)=jBrR+%+G)vT2~Ego+f3~&D*!X^OjRcACw~>;Qp9;}skCui1q=-oA%OE$3~!htzEH5BRBS;x+x3E>idD>hj*U>j^lHotN=<Vu)J%M7R~q;?unP%NM0-A$?aM*2_mG7pKS3<aXlbiw(EsWWhZ|ebcA12s_mA-ffb>->C3`*kL33iCW%h;nDL|mYGx(aAv2p{~F_c}bzq^I9Y7tM#+~W-d1rh)kE+O~VJ^t0ckmVC!(1t-Fe1yA5Z+;p;{PBw4r5i@@d{I=Izm+uQCjUwhuRo-Q7!(PZqQTIhBFfD2^?ahvu`&jSX4tENqx_=#YkgTo;(g)=TBAJC>PjI`P1s{_4q`VTz1vPjIj+xWD<KS;>~##yJawW+!X3RIE<s-_4rJFl<_**Vnd+ebkpW__`*TjsPzq{?T<ZBL91(#<d%jlu9EL!1TVzv$U0|?f3`nSF)g<9E#AL_8y<L`L1QMwGWOZ{V`c*B`zgq1+Hq~VwM;S6fNH`ChdjnU<Ty~T-2f_6r+98Fw;j}ccXcns`oc;H~09PP3nb2?0piDcw5J;ES&vd-<(mv1Qm)eiYO1Sg+R*V!`Bl~wD+g;uPj5pXC^*vlqM~Fb(F6uR2>9%R;{!$sv1*<pdY*Kh_+leKbT6U{=j#i|JueUVCY8eS(K=+*6PJf)GUpXFu5c~DH3O?!jeYWQZs(;<*IscR#y|1?QSO=v(SSZ5b5r}+~N6_c1+#5giI~`Wr5+k)Ia#<i^R&rjKc8rsgXH>*(ftKK+zkg>~OhzEM@2%e2eIRO}98Wso46+}48~E=>-F91_?7PER#6l3`|8Hkm)jLt3-yqUSbuIunG97yiPM@U@He3RPhZkw%rW|81P>1_EQH3_)bVn5Z_@lCZ=l)ba0(oZ_W)l7B9e12)Ke@jT%NO*r1}4N}i1bE34hu&6-Wp6DZhM*cNamnojLI8jx1saYnQ+25sBsS|Y>bCHUcGjVUEzw047tYK5Hlpn@}98Q=wRvF+_!6z@5wTO7!r6C*k)uTuVLKOXEG}$-?ZPEW9rFGl>Q=gVlkJc)Ndb0H5s+K$4bN5R)G{jrhdENHM$;w0Q7ci{k;^`2<Q4|u(=y=ETCHmR#7M||M;VruiQLoc0|K#AMQu-Cgg?nYzb^V0wT|eH##*@KA)anyiv+)cHae;=r(8p!d(e}b1C`Mamrc%3MdBcPkTdpUV2tP2g33|112!0Zno}HBRDgXoEi4+7^e)F$C-|?6iKlWvR`|PK@KNzM#c)~x~+g}RINoO!CS)uw4#!JlD`;$#{%6}COG|(IR*eZ5!i0b-b1-!&ve5&w?OiEFLS>FSB&Y!!9oQ(2<EGO+NMvUjnWDGuAhr!I5TJ48E^x=N?L`Z1`gofEO9+toloL9!Y(YmCgxUc8=5}TeAUcnFn4bQl(Of$KGD}VO@o&Z;wEOZVW=HMKLShvyJ6^Lh^2KY7HzzfxZv}}+FdQOYD9+7Nm?dlbeWd^M;&T@&S>!o%!sWa-~HrE-`avZB!B~5A@X?3g&>(!@isWm#cU@z!`#y#OI{?fxCaDf{#8Rx`GdMa8ha5#ql|J;fz%p3klFPHT2Oj({-6%3k)wbE?3TG;VA2`7M%1fy1L48u)P#pSl=Gi1=HT>wtXw6%(19xQIZRLi;uNPz7P(!qBlVH<Lo`Kmj2n?exMY)l^pcedXM{JwhE%|71^-B)1hw=3+UEthg~kW~ceug#{;cBY0?vgYx0e3<f~0zev!VQhLJ~%H^RXdR{7J$7X68&<mI@;UXowuS<1>hQ32yVphz;Ilyy>-op4J9Z--?{)5uzz0ys@Djw>)fG6Bkr>-iUCj37K(z&xxrTcx@WJhQTTt*ssKs8e!`+mxih$L=g;zS{PhqF-V`$1MvoY`~_STiQb@8CO7hwe#BM8l?P%u45~Vap>1IuzzAHv$GSiuT;_QBFq7v~`X%tnVU_qA$r(<A1A4aL6SW1<JIDzP0>9h3Fx44JX6QbB>gg8KN5giX*Sec6IGG-MvluCxWJZBu2|^TVG3@wiQ@C=_4VZpT*E;m!edygsOc0=aPzXqT!=Q@aUL>17wREs1Z<;~O#nQD6`W;AO_xfQFIo8M%;cUGp;CrDMm0^)bTOV^!V)MwIW2>yz)4xZ-FZ<!;Y`x0HHF9ITP;uu<pv?<QeJX8^j~xnznUv;4`Ig3_nX=;s@+Z`6`Uv8&nXUx3$T2RjtHO!M=NHej*q&O1(;qYft{rCfQ9SKp)&FuIk)(t;j%KLQtS2aG{z7B~9SS^mC#r{U0AS3`1M5h@0&Z)76hlw-?(hDVPK*=c3uVlB!tTr{)t3)S?KvGnVdpj6+Wgj=325vFLm*I?L*9lsU&d!dI^19c-l&u!hMY|hr0;0k_(`bMw*F}N$a&n_>U`4^No5sCJNxM0RNBQ)wIAx<;mm8pnG1tuD3kHdT{u>x-tv3X(ArlG=Ud@R49Hh5b*{x(Q0@T}*9gfN08<rK&OpM%Bk5`4Pl^bjJ+=Y)G+>|g{6D@Mwd&YSqqrwxh_Hj^0L}(T<QKz0b#i5BW5!zflE*4gV@xO9>tzJ-`O2Hgr1=8dLL>?s^L|UrF=8r@&h!8e9hf1uM<b0fsvvj;Cyt>!yDG=%Fz{wTLwOoK-T{MI9W>-3=YiqY&zd}=JH{r1vmU=1a6gI+_(`}{=8%v@kXbRI(<HWS%Rlh0-&S6(Dr{Xad&Q)$sCDv#77^7ivdrq703ZCqRZ!F<FKAB7qA0SoG8sDo6hFVukQnB$OrZ;vDY`^eI_g7vrsqFk+G3%x$<pX+#z9UE)L=MIvc|UlLVLj1P|TEq&s(C!QqZfUixRte&8T)q>Pf4bL2g?qG86n%)|%G)<KsqDv6l0>FSBCVHkimqy?r6hg%<d)7O@Ma2PpCN#(Fz*3nVu}ss>p=r4FQ2oM&;{Bp(Ckfz47(OO%Un*cnBN{Jju7GpJ;ct|!9~B}q!3&nL6$&D(E$sH8CfquwSK%Nd8QV#9cBzdv53oYtB*-+CqL(6G&P;%G);uQ!#bh!k&mN+RlANKRBLe5k^MRF?38poHnQt`W0_tLx?~Q$YB}vBDcK?!b+7UYZ49^uKOGhx_<3yE~_WVf6jn!Qo?(F7P~q<CK7PI~8w3M3w$0-IN|2WurP0Y`$bQR7Qng8qrKTe#+Mq)*4p#X8V0Hh>gV4X!=>c1UEVZMdp@Hg!sA97-!5G>@!oD?N_7su7e=~+Ae{sFo6$XccB&L@SHi-3e2A%0^tE^BEmKv{*V}a@N2%9PHzBME;See?)p!`s-0aEd7&yG20*nfj|$oHjXIbHUa3Ge!Tq7X(85)@67cUuZOtWSy?A;8$T4<IGc%;G+&KTdAA&ZI3xDa*b@gzzmja<}z+m%JY8CBjYQ7`(T|~{V1pZ^CC_@MscbA94eI*<~TtO*oh?7s4Ipz0=7vzZinIm=3fe$Vf%Ay~um-I4|+b9dfzvB==Ac$`$zP$5>uR3BH1?JokQvs`17(K~$E$kRkm%nWr#b(&G1E9lOFChbhwegfjv3)(F#O#J2pOf&7zfb4o8>8sN87GS3)TvJ}y0xl)>w{c|LfS=Y%Y<&(5YeM5LN!y^SruI#-5YpdlH)$k<)_@BB?mVLsoLGc=I4d;azbO$t=73qJpF`*uK|nji>gHF`am|2f}w8DFstVk)&IU$94?`tiD@HW#j>~7o7T~ICJKn3vYckP*iH52!IIPpxj&8LyCb=z$6#VJacuL`?|qf~X+gsS|At7>Zg-Z-%xTe+gJ!Q53!4mxI+d5A7dCQ$G43l<$QeMM)qwU?vj|!d8)InG|8$#um4c)ePz?4hN^G}Y0AsXj7J4i1?g5?L)EWGC(Ho7@+Hw~u!^X^y+KVc0R2Ybh$K{qnX6}(w_;s`BglEF^4%pCy=L9&^V=dqL9SVw(XvBVethj132w&sT<2oVmq>yI3d0NtnAkHsrs0QPdtO<-J1^0mzWpB&Fz5|3OVW&^_IlmZ@4{X8@Qz`#%xc%PQ$|O%n(D#jAvxlRB&*a0;Ac5cF?ng&pJqE93lu+1R?OYMLz}=u%ZXZkO4(WPnKy_}5&<|2pN&Llzq>5D(i)*43tj!d*bj`wQorSGI<s&K>jIR~OcbZ&cyFosW(NB#-e$_7<Ni3<W_q!$GwT(n>ElU4!_h;pl$XSr&L(U_*L`446YW4RMqi@$j$D+8hWnZ7y&qPxh8nEhW*t)+G28Jw;5oMDmxp9?7p=4?)BQb{12AOPwr-F)g=Y8E*PS5sCG)g(6(qd<h<X{+Wfqre%C*3-i)!Ueait$XByPOF;LI==%DLo%N(rEMqSYm7{Xk#XXG6yY>#-!?LtD1k-BI1iNr0kG(D7^<VQ`-+pGQk9!{xq_%Gblok8#~q6t#AA&6Fk04&%CO#nf-7Ky;9{jlR189FH4V8REEO@X7PNwd*3fx{VWXUO{mbSHEn11!p#9&hzJ&K5c7ekOGHO8{3Ep-3JxRaKcI>cq1)H2P^zeu+7Dd}l9$6mYHvR0pAXOgZ(n;7kdP%u64(Ys(;*U3r>X`p&-=5DLv%zxPPuX!>B@wWXhIfhBCks7pwCur#1K1$!V7o*XPa9S+DXbG2w3A#eBXYNuPzH?DtS)86VCtK-}p*-I4jEyPO}vUw7`VQNg|X|RNwLKz;2&_*|*UQ%h8VeN*gn`TXu?&<i5g>PZ`?FlbP&5Zr*oK5E5S50tvjuQJhxhATXJYr&sd2Si=D{4IhohW$e{qm9SI5y0YJmrBJp<iDU#qh8RErD@A3A;@?9XR5@_LR|YkK@tgbtlm|&|htn~hB3Fr8!kD6mf1bLeSG&Zu3b4ha9D&|>WkT6&2<4E2*yHpSta82GN5GpvytgSK+kg?$2-uMGMNGGzpQlZW{zlJ0EnY}SJMkd75jwny>C~Ele*>GZUeZpNjiJLDAH*L9q&f}QlsGl&b~?}6PmBd9g>+nsY&;^F7nCHlA3Ww%a1%Jf6Rr|Nm$cv>9IU;5tcNo$F}2b3a2IAAvt){c;SQr{q(vYlp+-`e$YmqI_Fvdz_C&~9suF|D9J@cb0iime*9W}_GMALOi(sWUfgUW&GzBHO5XNA&{=Y^2b^bYntqe)<=VE(20TWz%B_L(m-&+jWIudmy9+T)Y1;%}cD|V;RId$b{)YwFN2{eyt;$I-1bktBa8+-kbbpYHHNDnNKv&uZ%sJq$kPkBAX8zu|Sbg=?+C+mqx5=5r0bhT;Vl8bJ4n4I{g#)7@~sOw+Y#)VrBpV=Xc1Pkez9W<DLEx5-h3?#3sd6^-g1!>4FD~AY`_<frr)60F;w*DZ;Lf+c{q^XQOc(8}md1(>8H`{a0Iw1-e6l~pZCKD)%6GfdRkM&tl>~bjR+mD0&$3@o2;xTekvhgE?+}wDPHP~hOL{riP3K4a4>3Wl)r*<)Cg7~)j{-(+xcPzv1>c89Pl){@xX##2Hu$k4?L~;E;K0F=EEhZp55sN+Drl!3r6@*F|3nvhv{6@#2HdiTja^H991juFrFzMG@S`=lJ2`RRWa8oIY0`Z?T5C&{Enr;=xaidYG<hB)E5Nf7mD`1GG#v5+w?PSF~@s;HylZNl!h76~EOUk&zT=9>6n)C?m|NlA?RVQP-MU8=5pDJ;Cu?Ko)ww+#y7!^*@@;H7*YbZz{1)Ysp)Bps<g*DfpOPuO1DMxxYqC626xx5*{5D-olZ}apWuv*o6uI{W%bx<e(tbmFTe|WcE0e`I)DV%`>qmBzJkQC>)PH^WEHQT6YoT3gppzugQYzDuVIszFe8x-o}=I`HfmtQ8P_EFL=6&vU24Sz8uWyC9({7}hMlY(r}R@^mdSComex9W!5^?Z$UHcSTV5bh`v3*_HaDH0Tr5PiI`D+&;6(H`bTaui*(<JY!-ws9aqmOH4ERd?eWU^g+1siO79#VJpS7S(p*6y6d@U`VmCl>U|U5bnLB%pO4x9j|Rzh~7Ncd#*N&9%c>#x4<7XLj-gS6*_MLz>+_4XF*bP0dxsc78&^N$%?uksY2rVtRq^4kNN`r&`C8lmhr0&CE9;y{3!;8r&S=}jeLfU+_Qc>0z{*rTl0mttsMvTAOVNiYw?eOTh#I9&xmqZsk7`=QUSk&#ucA5%9!yRIkD<No9Vsas4!G4FQenjP7nd-??Z$jz2fnHN7aVOYzcNFUaY}4TIa*rUSHIcs4*@>A|5K;nEob9@>5jhw(T`>QlQ6p&C-XI?&KL7!h*i%Io<^`8fL>c^L9oGNF>6W(QRr2E&e_Dv56esV;WDodIXcmwBlX2Wi_>x*E-Xv;m!n_66Lh6O%ryb#tKoE2C#Bg?E_#sJLUNtNx-lUDH%nwV*rRCPpelPPTKI6xOxxZb2WPiW;Q}3I`e9x{m(#fEHqJhM1mUbG`=8>&9PyLXZgU=4Hck<U#KwiLTIUL11^bW*joEZr&FMRM5+=D*pah^q4e-X!`!Vg-3eK3;(SwL&m$7iZF)t1LSUv_;VTF*`2Sq4v_1B=rqnq`4uR~&CAJoapp{Xv9nJwvRIA@S&9?j2+XEHr-S=zri*p{0uGpn2FrCpZ`hQ5TjCvM~WzRuE#NKc3j&@OzA(0m(AvLz63KEOowh(b16Upl%$~HyaIBmR^&&dr0>#j0AS)F2fY2;^}1(F1zW;~2j&$j$8TztDrkBav4E=ua9@AyR<_<ZiKfun#=!Cujmaf#+puS?s*o)W_n3sQh|C4$;>h6B{6eITfyD}0k<P~|(q-i<VrP>7*q-_X08MmpbI^@#pMlD*FeRB=8kOpPD480bG_Np?bzEDXNoS34%R=r1Kyf{!sS4@i035XRh2bko~Bd=SLpa5dVfjSOW@JaC@z!F2@ywb3mN&}#Sm^Fh+SsU6d>*vU*?1oSwRsNeeAskvoGg?>_JL@D-$SKHg`qG`_3UIc(}na*lp-I5jg1-w>^uAXji2#VdvE?CvZWi2`RSkWI@X;P$r2q9`v%oy~yV=fT#)Ij4Xob~D^y7ZUF1SvNz5gixfevD25>U_`?E&#DK2mE(cRiKR}DE-e}yiNr54<h+}*saq<M1|#6L_|coDSKqq8v&@QfNEAX0Z;)l0qZn&Ys_1xwXx}_z--n&LTsybFB%wJ28dvM(a?yPP(+gq&L*KUBgy2{e3<8)jIX^QuD1<H=BeU3p07?us8T!CulGum+btC`IrA2dKMsyR)K-dXWP3%drX)+QmOc}6q9ESuefa5XoDcfALi+88hL8^x-w2UOOwm(<Fk9Mg{OxRYc0Ef^JKdQ&eFXIcLC>F?`wpuEu_;}7RU~ICzZ@P(;H<Tnl`duU3(OwJwUI$Flj<3Z3SF52nhl2UO#dhc*oMyfJaGr}1LYkjLO->{@KkATCWqsWGl?Q6i~M;KQHmPW@Ojs&pGfy$7K&W5QS)1d%C;@t7YT9L$tc=CR9?juvY^9Kw(MlYTZkuCRkgBweaL@RrJFOA8fsW3I-7xaF|ng<SbXW#%owN7*wz)7P8tspE|8&&FvY(2pd^=mGMh_r^f)Rb+63geQ9iq&K)$;j+L`ya|CBCz79<t^4Ptd(7f`?QCKg>pOrYvTHS--wPZm&SE2K8+sf6;gJzYDK`?loy@^ONG?GSIV*X57wj3#?fd^upTP!(LdAW0$#<6^tE8;b=JEp{20Hkhf~zt^4}8wxvDyl=yS(-72=v!5o$=#5o%(!}KDWp)tSUEJ49=XoHgq1Wjdt3NqG5lfELK22@X*Hy@!&TgiUO3R$;e1lj+|Ib6O-HsCH()P^==y9lt=+Z?^P;lVDfrAS10itj`8W|ZH8BAgUB)~jrZ2Pb>E+)&eXkaunGBPHXMg|DRY7B^h0x=XyqbLGMC~6rAP_Z#lHYy$h*issbqM&$C8YP0kfd_~}0`$nv*^Vr?6`KobgH4mkq`~9j!~wZTU}w`sM&w;*>dRg})cKRMT~b%^Qci2;v7cfxo()oRp<yz*;81#t;X|xhmL!%N>1KaAQj?%aqn;w2Xe<$7hG{U#Fbrnlg=s9A48tsmh_Nt?iismGTuXx*i)k#xSV~H^L8X?Fj707gXr1VS;poF;n#f^mbN#os`<mP0Vx!}l{{Gv}jCt`z29*cH71AnMmR4F~O}iCYe49(NfmpJTT-abG86unrigcT~qa&rwb8nViu`==hn!9tNV|TOXC0nL>U#IHGV)}f&470h_gs~&>zWexEJ5&N4ApCM-!DI{>k_-7yKhrz1T-;?kmnPG@nC$JR6N%w+SIPXL&)m#*--<ESt7h|k!wM6S$%pMyoir*tWIpxj^%g|*r8r+#djCc0sn@P;6UqmMNyvu|RcR(TAs->if}?3vNCg50s?u0YSZFRJ#KQVmK%tI9q|zZ93`YSr3nVaL05PV`MS}@z6Jf!Djf)2o1Os`xa-Hd+XVh+yBt6kO?bk_``fM_|GJ74#zh#B%jqn;_d%xJ8W@dKcdh2T4SWE3Vl%DG#OZLuBW$ivZb#`?n_AP_`aI<QZPWmG9G2-TCHij3++k9k_|8{q!h&5&rTo@D8b|Nk(<`gkDQRZI8kim$TcIa=WSO*-j7R60Ud@$>2H{)SZFaQ%2Gk=1aN7F#anwh1y%#8K>2Zep5m{6?Mo^7q2OE|S^sSDGkpzqGbTP_5HN%L(p7JaMz@pCT!jK{CEQ6IA_VE`_<dRb;6-#Q9Ohz=Ifl5iL;l%UpfV8ObdN%DwUk|sx!Vdkw2?delX$)L(k>_J6sj&7_(mTNjI5_AM3aR3kwjY_1!a6lZB?^1|4CRrFkU|DCNuvJI@$&bSnrgFBeAki=)goThpOOm)lA6cPiU4iWjSu4O|bb&2*7yOf7v2(z=iL+fg1%>m(xYsCZ=@D%@aR#PfEkwiRC&#>3ma4LtaCs0!R4~z3Q8IrIKYpl5aLdQ_<`=2#b<6t`#;}hrHr&5P5AdP=k(-GB=Mw!#E^nyab=`pf6=pH4cKo#7gaQQU$w1ciEk;*IbmyJApM!!_VzZ9@K7$o8%MXwSaK#1NEsF3FdO>IS2Im;t4O`ksLjN7y0nr&~2~JL)@>Y~`)p8v<mGRi2h$+cy*(*m`a--IE)|GZ|-s+~>yBeD=3vs^0lIY`gg{kLJ&zVHC`Qf4YF=`jNkrb`?$K%jYLS3SxoOe(9E<f;$b#B_Drn4h)(A}F=GwNH#ODY%ZUH@g8Nay(#(O1n+I1nO;$PQXqJQO~v2;wl5?W9z<yh|3P#0~iCot4)GojPKFWbo;ndoeN>LIzM;a`XiHhrnKlpzwdxwDklT6ZvV{WSDF*o+q&9mSQwy0mPI;826vZcmf$`3=!$#1r#y7F2+kd0_>~gg+cLbJxZ=<P%vz?y#A}^2+i@4Wfs2YOSR*CP$aN+*Ubn(-9O%4B@=>hz}5#>DHPYKt<gk)HkEpxxY_c*avNyY=5eI6JuP-6{ts-ufDgk_$Kk}nB6DVY84!3703jB$&<ozJ1gwF18=WU629Jw`FIQ95vOvw9aMfGZ7k8`Q0YC%O0_7R7VoeYe$YUAH*#G(!y<z?!X-MWQAUhWM-Q<)`v!6AB&K5LvL63xrmW=eaq05M&3j*Y*k)bXiz!4JqhZsv+qN}o(-bjocZxJdQSiEd{I)~0W8v%h1ydK=fcrKM%4&1|aeJT$VAcHM3YBJp{)ej4IJ!BPEU+-M~;?qKj_W4vAUy5lFFSO3?LPzGs7TA*%Gf4(Qge<s`t*cU7534a0-L`?mw%j)Q0==&w;|xwPItbp2x5glK1sI`!hlw}38Nhy3@ou(PjHowTmFvp0=-xlTdwExXqa!LKem|qAB(t8odbvN(eTFEMgQCjshMV@w)d{8Xuivr!8rj4+k8@jR6SCHQ4ZiK-V6YuGi-vY&3@l>L_+>9?>t{*0ia@E&;Chte1!=`mf>LajZ<6D9N20H`ZAi0W!s8bQ+2L@-Qkf|ew3D{2waEez9GIi2&7a@ega5PGj^JU1CdVhMZpvk~N|(Wn;CgRi18CXCT98#j)Slt?eN=+}%vE4SPIPByUM`gLT$c*y$B8WS<B0Cp>y7czK<ZkdPughZy{-8RErQXj7w1j`eQ^|`9}f#4m$^-8xNLbilEunkoV}s^k3AfT_bX&aht@XVY*cBDQZ%^JTrbw4WPZGi-^}PIY(WlpplB;>-<k_lsi^ag{kJj|gktH%0NJ2^H%>pKT-@T&SfE<i(NauA>*?|@(;y9#)LW(jB6_+uMlSTyU(3a-%!K;ypzw%bAzjtP7~UnU6onG|bNnS<W4OT_d$7`9zIrpkjn-bqu!jTN)j|u~;X2!!^-|xP`BWx<0V*+1dmLr^`RMQ8ioOF`V&XTe@Ce63J*{b#!A{#k=IhhGD3H{ZvY5<KGf0&?v<x(LO-Qfk!9pA7U!?lvySTphWwM??XtCxKq=XABEf-Fvd?9-hSs8@zoAHA@ppp$@?YNyQieu;W%_&FzF|5$MJVSG$XGw_8HO+1#{;*{3A0*P-e@l7k5IHh)q)f8>c4-<wno_bDw+a9qrUD1lC8s~B-F$nrTy<4vpfjRN?kG?Z%9VXhISU!XiA^dDR}!MWC!oW!s|<;0m1B3?r-PMYJeRcD-s?ZQcUVhY0TezK5}pN+Y#7GRY{|EzeyLL%KGks%IM|TAOU%z!>VB@L|H05*h6b5TAWqBt+#(;3XDZB{RnejmZPSy$sSIsx?XAr;@-p{RvJaiY?}|_Wr2+6E2o}*KA!79Npwtj4kKZxYN@UJiiu}3a7K+(eT4XT<DcP(D{<-t0kOvVa6jn6DP_6&GX8w9C8<0uoIW!A?S7iar*=vP}o+>Y<D0JW*xY;5a{kh7B9t=NRte->cuegfe-t!c@nbh<OQ|zW2zP-XMhlb5YqXgY%{0GrVv>$HHrX~~12;6Dg-|bn&{cKzXw-E6St}SfMkRPEBD=_8wyfFw02oU+-5a1#OyWvbtM9&b6l|s$S6FqlB(VEYrt~e~(>SlN1xSL_#47>NaFzO;v^^lwJdxro^z0i+?vuu*wSxx-{ssO?^R1jhA*Dwmeak`o`#!*Z*)l$N%EmCE(WF)XkE>PR9yLSAq(djJ!Y<g+NLv-E~+QbQ@j#qW)&Xj%=x~l~C{_1r1SwqU^ygxBcngkwp6Dw{A$2kF^fMd{*tj2j7`4a7d2=a2aAnPZk!jGu(T>=6Th@K7aAeUbt<nn@s5a)l|j=%a0@QstmwS}t7ZUY!;DvM5l2r)7RJ}WeUnw^-BUP4wAhB^}Eeth-G(;Zyk1lB52fTA_K|E*xe00RbXh0u)_`wg0+M3cX{`=)8B+$Idr?UG$RG}p+qq3@Rj+`3UFw`cvr48VV0>*2Ha&P8M(6+C6~HR9Ad6%7io1Oxr5FnQWxY(-SI4LP6uD1vB46B<0U$moIee%+%&fz?BvZV@@GO{ESY`+@9ee`f%DN9MnPe3!Ae9^cTzg{YtG;a;)r_e3Ezl-93|2^B6dS|`F<zYEsuSYphLYt6*=_KD}(;?NVkeuI_vd@kY}=6c`kBTj@n7gPGfARKTDR?W2+luF(Juuj(g^6kUiX8g%H|BtGWV}d(hVq5=BipBn?5|AE>6oq?iL1!=htP~l)qrpq%!&Lqw$+fZZ5-b+ZzZA9v<24xe=e^G}|Aq`OsPj=7H(1s<`M=gW)NiVH-H*`Rz*j#O70@Ybi-C(8ZO<iRhL_L~ZR;0Dyp=gj6WnYV$5k$;<&aBZ;r%YC&LEj_&4SQlhI`OZsSyy-AgCVboDzUNL!Sa(fla+}M92`5m*FS*7HY0_X@~>^FU)tsev2FfhG6$%JkbeXd)2iuZ?IThtK^?6-<gf39w25%M@3N6vT1vfS<%@=gaSWk;96zGhSX)a*z~AxuKd^0a@j)<b+|<O8J{}^+?eGf1&J1|<VRcNlENfrcBr^$*Fno5Y#92MYZ-Rfyk)_KS=#lou>pkoWu%W5a{2sW^nTQOqN->_u{t<yA-u}dXY#cjz$_S=)bOYd6gvrDA}sq2nVfkKV@iHz8OOLce9dle&I&KnE)ZzFoj_K92S@^0xm)oaxVIuZ5H!3d=YTfeH11-jn5K9<X<=i=obM{28FBH9a-TuG3Ov6oCf*WczeZ+MdyG|Z4~z4!`0MAq*CMd5Gn4Y8kK~|UCROVIW!Lzif}hZ7U8LY&rWZn$zl#p}Kay`8*93qkF<Jtx5LR1@0~~QV*D&<Hh{XG5b+MMa(?N%s%c2;;$b^J%`&q28%D=Gcm$|{o@(Y|;M>j4ag(gQu3N=M${nyX`SMa}SepVLvfBuROP?j`hKC&%al&hx*EH7=#$x^(>Mm0ce+Z)oa{LB;XwMKCr;I}klqz-rd?T*ZLz)#8H@=Cicz@@C`yf!TFoPrxa%|ze1y1|T4nGk{z1gq;HCQKc%{EdnfV+MUJZ10OI63ZVPn|?!hWp+6?P+p`hbUeTV)Px}w?hb2_>bhz1K{^pXf{Jr4a_PxYlcF!*tU6p@5-QfMY`dO=J{zRodKg%{BXl8F_^NiC7)IQ%Y9eb6qFcj15nnPM79hI@EB{v_KqJ2%UdZsGqw!~B7R3^~z$`nRnVu12<lZC?V~Mr4OFi;AFZuJgoIu)?=sl>WcT*pMlJOg35Z1j1<D-d8fr3EQTI1_E5<e-PmQQrG-tt%@C>VZP<c<~EhVx`b{y5AB^oX<6=XNg(B7c+p#3p3PCm78JvFMrQg?gV^P?J>smEa%6U^WSS4H(9faHlueE4B+#qC;-3tX}CiWjxchBmTS~6LzuB42qJ*p5Q|h8TuA_Q;Q}5#jVY&f3Esv^pB4CMC4&lCxXfqdvW@`x8PeJsFCdudL(%y13_O%1<b??XShpGZRZFwKjZ7ph4clWz^Z>$tk4W1#DUN)D<y0CY?}R3_`mNdo1dPxXqP**wTn{Nxe=38&s@#v<GD~W$9lXEWsKD(qWl)<Z5_HVA&V!Qmux5oZHf>xT*tJYS>9{S1-}{lz2S3IOjb1ptPRW$t+)%wbh(ajZ4dW)0OQsX5zG2@_+;EAS`Vy}_Y1^KDwG<YWv%%<;5r`5m9qPMoAmv*4zNt{(J{rC4>0s{UDO$cOHo^VO!S^t%p5^?R#PZp*hH$KC0+t`Mt|$w38If9z(r~M^5g@_aRLL$cl8&S)e;1l4L6=&n(?o(LmS_2bT<;rb@vlC3IhG!BkV{8B{h{(bmn!><+xsyOTdttSsHRR8oqHUaHu%kPO8(zuofvykBx&34VcKcj}(VR4-TM4F$}RGkEa1zfFvO}%_Vu{(J{g&I#b6Vtlw#TutOKjKDo{R3bI~#Fld0jk2kF$sodH7;UYyh`a1XnWw>~ym=BPAGU;YzdQm_L<H{zLj!VGrND>qI_2c0*;Pyt1W()`=-Dp3Jq~cAN9D+RIe{+hz`J$XZMh<Z!mds{EMQf^#)YxBkfsn}~_23T`|9o92inbvID-Cz~_O`fuu3P1kwb(fxJ{Y`EqJAylfgqo2?#CkIW$z8t7BJmas<>#=%DvY1Si*(1^7YK`G`fCpnDsf7e_X}=K{4Du$1~{_=WzkAp1);7TxzNcfM~aNxPm3_^@#TJ;-762lkv{m1#jSaeluCOnXA~=5}KU`EG$JzuONJS26oODXdW58g3CvI8uYbp0JRou@2c}ravt0Y)R~`AIa{D???n0u_b;kP{lj<f)^e{VG$8g6wZ4Jpb#4@PqIB17h}38h;la(xb|+?{E*Z}HAvv`$z>*Q~#N}M(9K-0K1@;e*A)k0yR+Ct#;z}1rXpSW;<#M{NY}RICvsfY0Wm5{6I#ygDhH|OBvGy~*)SP8?qT3!%U=YS=15)aL1EOLSr<xwOsMel)E=!o8&>J?Bcws%?c76k41nO9>f(z6pZwuJ2Fd$Sb{yD4@-{QK?j(2%Z<Edlra_eH;=t9)c&mPGb0dM3CoD}#iVo0y$(t~aG8e@+EX~2yeb^6{UuMDp8JcxqmgvwTeYU)IIWh#k`u?YsefXNigSj7Dao~6~qrfNG1^}NULU}e_4B(&kSp8)M&p91um*nVlNTaF$=_Ii4eoQ0CbPIm*M#|IXDjQVXPIKg+*o-h!>)Kg?~-gIy^mbtVaWVJ#$E4MR85P@xS=O9*tE}ww_Mkc<DN!fz-<wr-+weDGW!oue<!7irg$60D<<|2vjAdGvhsKosqPq;`V?OSU*9p5x-m0Z#}bVwX}mD^QU=G#PtQx9UOf3ei?rhhu}{onHWUS(7imr7tAqM0g3?3wu{mOVS<@`m*4QZPvJ>a~0BWbT)ShG#CsN+KD+{wcF&{UtT#`vG6hX}H!B9a<Uv=jfJF%WG`;?g$Bx1dj47aWtYku8U=JwD}*O!=;r3_zg(-+<)$fVSof!{~yf>kQ_KN7$ETqA+csi;(P2)chQ411BpUtV)WBW7H+7Ek2cgB-61K;>1xNOD^;7;@A3!s$nZvvY`U5dvX!u!7JSJ?Jg5GIhC(|mK@E>bWw7`K(Ow_(n44WFkCu_kS5hR9g`RnBUli4F_vXvkaM5QH>u`%8uVm`AW?E@{_Ic{wFeh1CVXc#?Di9-`3<e}%RBJd&N)?Af#yA2fqdbEpH)pQCcwojjG(~e}njI8Y&c}=xPgX<lK37xjko)tlyvNl{1Gs$)wMfc?ZHylCgV<OU3|!D>C}TsS7jo1pqke!#{}&aOtI6+M-E6@+eM-s9Kc|?OZkT)eBAY|!$^&_^2>>PTllepm!j_h~5|b$fEGR>Uvw_H=iHg)h$3EkqXF{9h<~3buiVKT1xfGjN>vHTO_hWD({cA=!L+08uqRcs_RLBEq-z)%wH*bGhjFxdXx_7a7V5{)zd*n&mthR*JKgn~voBfji9GH^IQh9gAcBmXa-_fpWC@H!whCyP(pjnZof)`UObUDMnyFY-eF=)?C3wgOJ$OH)#muJS=#2rs@xMp4)018AcE)dJpE?(uw+Ls+tg~b^7&CsqG7I$ZXgo<<53qdU!(-ov?Ei?Q#?r=g;fY|0oLo*!K<!PD)KPmzMbpizZeHL7hCDsK%Y+O~qw{qC4eOx5fu%n|G2V2x^JOf{Wl%tGlwOl;ilIT!bSKLrHA=Wx*yU8V9D3O8nK~5<U!%Hqd33tPbp{y0JY+8A7KZzYApi#adrdNsMM<sIYO~$NMi5H8%u>qQzi!4zaMe)D;$rq4SwYZwqp+Vk22W9AR2WVT##~q6BNl3F}qcCL=iLdhJ7j_^@ef{8X30jA++B7LisKIuI424T0tP>s#<*?G79>d5rr5F#r0hCuIZaUN=l=J-d!h8Vvr`f&4QNo-noyQdza@4oJbLMhd44z|r=zTQ$JhuiYDL)ihFyZs8i!f6D27Qu(MRcsCFA!!u3u+Gmb9cYzGq+qH-;As75>cr<d~GM85)!$epW|W?5UY`>1Kn^`X;mkKI0q@5wyYTEn8kcp&7_BuqA)X(h|haO-WY^<lB??-JCNChv&sP79NT?i<^Q!irqk<CDU@Go0-|YHjED1)ooh9{LVX`fTufenVpwUoI$fFP$PsH_R0OQ{ttgR0?#u+A`iZJ8l~ZI7TZY;R22QC{E-}W!SfSa-i;dWjEUYKBbW#+s7G14dSCMW%fE76;93=qww5Qn1o6~snCTj02qBa1`@Ni@tdozP1&06iivcH0?i1#3A!Gy=GO?3Cy2ZB|w<u=B~w-xjvNmEr2&UZ8T!OEgRdlpJ)n)od4gmro*)O!TG$4J_3ZfEviIIh+rHn9iRP()HhQyw{qyR6gPwwf1{EBysKJ1bbzJ$3Iu<ow`0DxH3&FAYp+fk-X5d;93>WGAIngd8j5#geEI=&mAXO5jq5xxtEgN?J5{Yqa4QJJ1?@?Et{SA-%PJD@;Dw5$xVIM`=DK*>txk@!cw}Q^37u>9E*Ycw$|<cPR}s%?wr&Msxl?S>si77!FaZxn9M707_(>Dm@|%^yu(=rvTcE!thS0Lu}-e9AKxv-`XNx8)6>v2yT3#@Lu_aM?ov6hV^G}JVG3SF<gvKBYLS<|8?Bod|(;&a*$|hfto_6-~Y3Wc;1DuftQN*00|y8#o7VGPXp81{3kL%76`*t@j-<F=;!A>)D#N5VIAvC!Pp&+W3|)U{vC)_ep<?20+P8_($P+ygPf%}0`X<-L%b=-j|;tq5cZ!E0TtYBp=e6bZGRlL+BG?>Le8oXY}-TN0<n79x}g&(kRX0ds|mQQ5iOHBAwvq8$Zud~<e?qA?gH1Qnrz%9fdbO$@yRlCZcs;vuvr|vgp>4zY@GP^*gBxjezH_~aw-1>cE(+L1Jp%tic9wYLYTcrt&z76x~ZwE$EYtQ5z<w~Rq5;xj}dn9N*c7nrb&-jSN-E+T%fp$l#EHdRpFZl9Zvh4y5~1^b)6Uhj}LawCheE(^QX%3&QL(!4paU6%r~I3_rmR&uQ%!vd{t#^NDf>U185?zps;Qt1J!a29`zU`rb2}|_t>h%3pJ(^thMBHWq{BiV;eKfc<>jL$N_V48vCn;7&N<cUuRGlLw+N!4S(B{M>NipaK_52OIh-T@`WTmL`48GBECBk!gU>y>xYPRUh)K}M!@2e1#7XZ>>6qh%czFD32`aBW;?3!6O9OXU$3IB?s_OoWGOpUm8(ea^H>`yL<d1aH84=;h5DUwMTGu163hwU)Z(c@`Mnx-94};^6oJI0!X3DZ>8cMzj3>1m9za$wxwX~hnB_Fgt76O9W&ofvcZ$vP!fUYyCd~Obh21MbrL^d@MnAX`n5U0YRf#QHv}HF7e;3QB@=WU5=JrP8!iZ?VMB@bTbs5SaoV;~UC{lk%1&ykykwKBQ#3lsQ=bqH8Pwql|mg^9@>QFjKNinT?v&i%!sf7~aUYsupAskCOkwzI-!3d~eKQoHM;C34I^=8`(&n(2s5*mbt`foO4fnA94wiTO2Qd|FN()i@3kv*LrOx;Lt>}S4EwHceqWQ_gVnWdOZ>X3SSLJ^CC`?G(F1(uxz;8!_+8Oh!=+=k!?K#<lxMe}|={D`(`wIRu(DpH>jzk-D9RAQ@KJ_oC@TqlRp)Q((P=;8LoNH4_YcZl-P-g2SaxHtCO(QbEPg|j@jPzJlZNweNn)e6Zk)&jSJ7z?{ScFFvI88Jt%KpjzXd3@hd?H-{v;HCCAp=)WPl^Vavd$CgLM&L7YYpxJb@j-#P=)}s*akSh3hXdjZ%kwOj#-e@Nwlc;AU?uI#Z6X)Y*`juX<o%oazhZH0CdG_Ngne=7UDG}W1E?-AHzE!{rDQY$fW{kFW5^&VkIQu#gA9n0Skyq>u1R@U0=hV?)qL*0r^7U)R+)3a%I>gG$aLvVOnR7I%?|pW6;DImsZTSJ48AN~a56)@ENnV}Y>UKgkNDMzw@A7Mb4?W~hA8*%n~-GYifMXECp(z~G!%q+F35M&t1|5D80^Y<$eNrQetZ?m#)8J{i|yZO!n6rHvn*9E7RJ+g_z>j2X(Cl8xX8u><_=el2Mg)}h{l7iHRHipkY_m3PgX4Rz$4hd=+E4~bpLt(rWFeAA(Ft|3{wXxT>BANT?-$j9{~lBgd!v1&AB6mL<;<o*I~;Nwi##x;xF}dB`55Es;QHw)x(n#k94e7wt13siVvK|>*w-sjF@6y(dzqnzMo*%!6EXdJ<r%Mu(bvA9O){F-w{a}5iBX=uSC3L&|1?$w^f8Un_`DQQNNL*Wwd5_fd-U9;`50$>Snnm|633g(IXfzMR>>Z^}HHjoEahAV#(?SDg5}Pv1#^Mf!&DIlTu*|TChTPTLRt<^~4JRtX95jO3VvB)Plk4yk3cC>YATAwp_nAA~Dg=!60eDBKMv8JASYa?sP=2&7y0cpXG49HSCx&bi2mehRLT{auXd3-!=TA@hlLM`tvZuFil9ZY<}%TovK24LZw1SGXKR?brWJFpVri~R-G?hbMZUjRNw>Ji4WTLw80^21}rt+@$1Bew4UYq{g0?IZ^^z2WBb<8S-?|3nfeGrZ35LeAXRM*C$iFMXi1gY?y|(r@kBkw?==I}+QY-@ZX*4bfGs=#i#2q!&59hu?Pd}84`3>h>l#D31Agd5GyA<`c?dP{dR^3??T>e93IqmQz`Dr~fPAu=;k#u`YphQb<;qrVD`W5gDaI~C<`M_6mrjdGsmISL_=5<=OieCLXp2(Xpi~EFobYFT<<8gzeKJvr#!{N)lX9;7UDKOGyqOv0dq+;BN|5>k55bcHHo-h~=Jd0-M~s&THesM;aT&<4b-!H-crp|IZnkc={?x(Bg1L3q$E{Oez#<r}b$4$k=mhoiD|#c&78=QcHCeedi*D5R>NK~e!r%)PweU^Y5;fDX$~4>Ir2-JO?>w7yUOZ3>t=t$FK&{1|L8iHvcul|f?ICceAu#iMYoVIz*opu%;!t)9`br?h?$1xjjW2Ws7qQ5y({ML6fV)Z;=s;k?4h$?HrE*FutAP=}U^%3Ocw8fqY{jw$>1x&tD^Ld@-2zq7y>IwYdk%8)e77oMSz4N8a~MM6V3%>$ZVk~a)06rRTrv%O&EB!uCJY>uBc&43^}{c$C3KI}g<v)zMPS5V1)$V0r}EwyhohMrYD*sOkj?Xwe={Uv-_f|KE8HI-VgIA-5mh745ZEEE9TlbGcPqk!eDfa$h<DZMY#>$vH_C12?O60J(C>n_9<iYW<BuK>Dzkux{2MyS6%Oi!FzrW-aoM_rBJkQ2v;O^yC`K*G7R<-_2{2M>561sT!!;=}B7+Q}qH+~2z|r1Pp6asJ1M>>mbJizhUjy_EpyJ8o-RQQ{f_IUWF#Xz$xlz5B+^{<&;_Pdl{TdF#N4N9WiS7J~8rX%XPD(9YbZo}XS050=j5FU-ABWK_?HM3NH3;k%Yh0Ml_O|XxBXLyQ5XsyDU9@Txdl5rf(sLndIMeIa#&5>bI4Gy;j$BDiQMqbXTJVWRhTQd~WfL{PpSR+f5%+#rd8i{5vRvanyGJnfHGGfnI|d;$OQP7H)X?<pjf5&>k5-4~faQ$o@nvF)Cl`aPuvRVV!XK#E5+nOyr&tQTv-J1X?JO$}6&bf(cSi~%obwN9V-6;f&(Ulj`{#8mQ`}dE%vdi{Y2PdBAi7sM$|&kpc^Pqu*}I(Eg&7(*C2xM5B#DNo@}L(~f{mLsQzqZb;fJL(;s|y}gxjg|xQVu`fUn<j{<HYIEK1%}x+z9+B{AS>LklV<#eJp@HqWvjpB4(M0SzH;-|)pG>>OD%qH<+?{+4e-s%F%SgSm8Dlj=)VXVoGjtp}mHYBH}aP29|f&4Bwr76IA8#&50#yLuSaaj(qO<hx$JLxl;Feb-jcxYx6m6uhBMy>a$kr?W!yJ6O}q>(z|r(Et-|xjaA1(?h;I!jCp0aSxu-D!EyzGRSh?Y5m(nf0)gNK&z0%?@l07EV3%E8?0|O8`l<w1BmqIh6_Fnjc5>b!})z1uvCWUB%2s*atMcV)U1{gNa!#?H^ZH+y>797#Pq6?FmT~o^D@coQRcbl$vl}IF*BIyFpJysmPt@FKn~voTJpEBl!Lb`#Mqy5){b++y_;mSeg?&zB#&4O$>enPT31Ce*aZqJb5~6;tLb<}(n)9JrxN88loyF8%Pf8=vnu9!TDbZK->~EYGT1_GBwRR+HK5aWeGBbS6`8Gx9z;SLCr_?@VPid;Z9cy>1KlQr!E2c<_Ak`DTn%LSj7pUpr3e2s@V^0^t<sNimNseb2!v+}_ycT8Q>&Ltx9sXh-NsM(X-g3QFAP`i*PXPsn4(|I5@~E01N5PPlo)al+bb*FuLnDKs})SW<tBY)T+41GMaho>&CTkvQepblqwt2-lPLjU=>XGdnf}?!h~F^yHR$X{8<M#I<6d0F(~iy)K7nyyT7#GSf`mJCu!ohim-_UrW(Fkfk2`(SDk))a_T8=;g|N+{e3>w?0G>PSnM$BJ$g<5~29M4pM6M9>T-1VxQ(<u2?My6yC^^KJk?6fU(bZK=4snN1Bn3WvstELo2(kzg#P(W|;%T2m&30%c3`sp22@qc#xk0=J{);w*;-^f_ofl-#!5ZmODT<S_>eqAKW$np%9Z7P%sw7@Hqq6ju9R;qa$2f*>(hr3#D%+hV=EuBG>k7@zIngnKGI|>5nF%%vqAXfVfPj@s_t!91(*$gvP-4qmu{GQ$zbF*V<WL}kJ8jr`q(`|dk>_6*8i`^pAPwc4r3_^cGmq{Lxi@3aW}gKsyf%%B0=)CK&Hai~?29@lyAJRQa4H_ky8>TyLj3Dgayn~oT#G@03|gX$sQuE4zg%U5+LLff{RErF!KKgcH=!K`sif#C6)^@C39?*pD^~d9xgfD=;UBs;{yG#|!liOpK(6XrIJa@n!~lM_(WPP!?1>w%^fG&r8>I;rhTE{>2As4ZVpOF7u~N!<J$j<;iVkxiX?iiK)!T-O87?7V@D^v42aR^y6h-(u1%;j}NFZGu9;RP_-m;dzZqd^j(BZrT_EH%n!hz1(nJvI8U{K22v+>+gfaVHWvly)mf1WLdL7i0(Jb$!EWiT!Yw_6LiE-AADSwj1V_PW49l)QeFLF0*8*X1@=cE2u=MsBaT)qnh%?EDdpioaV$g~0I56x*vchh!v8h^fFhj%>xqh~kc@8#qHxq=~0RwFufeYENYKiiN|(%MML>L-Mh;C3z5?J-J^z64&lk1oJrbbNns%-zb3s<tsA4&JWvtWIlN?ZJtFk&^z4zZx2s4j(C#w-aUni7T@ax7<h^Rl9OkO8gM5#Ckl~x2R6cAb4JSJb~>CK#SVIaw2)f{MR$vBukbC|&rRejw2;D~x5pa+<7LtJ_q@wE0rXn|wl}afAd_<dOo1DSYCy@NXu`@2sTAe0-~Qob%d*b3GS!{Uzj+pY-MW#GE%xPkR9__p1P+A-0-pe+0HOdFbHYdY$8t={Z{)c|42My;+peX*zrXZ@1&M?NhkagkU6tg#_(9Lz|JJnYc}?Ry=i-l_wVmVd>A`mGnRQ2Yy#jwAYnG#8IQ{+IAJ$D}Q*;F>{SW~)Y6aPyg8!V=l0@$!AUxqC#Q;XXYFW9IK)irXmoE?lbYn&TW8GdecF~&Fzjq~hOo@uh{E#;=LelCA3W&L;3QP*=6T~G_%@{F7T}dyBf%tU<6p#8szcia9`y2GpVLv+fFOTpKrS$I0@ACjoNKzoSpZb&+z$RQO$LJ0`8l&y47MDYw4yoj;j1NmJ@6-+wBgfY84YlXW*9b$fB?KwWm_+h=`g!s~Mc;}1Gkjs7tl8FgzIUYx>j&e8E(k*uIam5X?<xBwADzQL%27MYQoJ}?sTf3-BBin{*3{^)sCHFO#XzrDziNXi1VK_5ejchh07ha>i6BH(W;;8YbY(PUu}#w^gfrFl=Cs~iIROLM4@zofoW`W)=M42e<aL_c(cK-|sjIsw?P~LPMd)<4tbOp!DU|xp&$DfL>wG%C&(x8-?40J^8GJPQq-ki`wi(=fxea4{=lqYkjA$*ZMzv;$1=&;TnY)9lDE%#CoMD+cvd^>~fM4tvh5C&VrqFc(RL=ey;bEMy0LST1Nc`(<kRUm-xzNWv!=7dEZrp>bZpa)<e$BXnug1DJVa~5uXGRHc8m@K}Evr3VSsO-UF6&sF#*MS}^%|`OLr;HPIKW8u2Wo?yZD@4Y1GPB2vx2gZ&k^<<xwR?EQ8sRQOMcmxH}8ntuylL06zb&K$)lma+Njy6DN*kSt=8x+z1xmrqPJT0pk*OO_pddN%c%5vXKes;FaR7lJRT2<1OjP5OVV_%4`d+*&&ZO5$U^2IaTqeh@d(bK3^S4-qJShAC}C8RQ3ON2VTX$Yzv}?MHGE$*Wi9nl5*DZp%w>VFFfBe#QJ8h$n0!T@Z3y&!jy!V5u9k=~=a%)ckNOa|{u()1&f9~h968p39C8Dlm+S@_$+<+syYpf~?hUEHj)6QlU~pC`#%2a{K_xT~909DgkU%#k<jE1O3Scb+P24e(%KP9d%YyzoYbMRE&Ud^Yh0`nzt2vHtU#my~Z5W_`e0sO`P{-Z;az++1f{KuUzV^EB;)MK+gB&PZvl6==_?J&67e}AZse<XumiT%wUVI@yI;)QLRpK?61&>qCW1~6*1?ZrNBP^zBu3g;&!G}EuND>t&56A5zbY{z|0^XCdfvZ^xc^U7NQWyVNwQGV^(_xSu7KxxM1=XTNM51w1N_9friZT!w205Jdf?81Ns*`oD_U#}@n=`T$Q_N<WT@+!?Qi_$CgOL+|{kB<HwLulUJE#Wciri7i#QOs{P9F06yowt-6d9jtqd2-X6f+SFoRN3S;Xj_9*85+?x6zGI@fxMUjKMxen)5Gey{ZRt*?Ci6^i9FmYX-fAmh5Irn`flgM7YRuWA9}r!Gg{Q*4I4hZepw0U&85FrUONjy}ZQnb9w#PERnkfE6$>2!y|}E6_CF7s_SrQHLo|JQKVXQ7}b)-m~YxbZK(EP7B1C3$KOgO(N2Rd93B?)zZrwF=KLO)xkKC8$6#9M7+=$Ex0es=et$lhgSD0?<QoEM>!Q<`21Y80u%bw{%0>b6-42{{c6cB>%{%!al*J(acQ8<wMwLk$|L!MOlcQm9pCS+fM=b(q5ZlfFjzA8AF?*y@;PtRj&CHuxrsKojUOz-BlAb{yq#1Un@-~bc+Q72<qMfFj?^US&PaRE@0#!&1tL7TX;gzGf$Ey4iXYL$O75Dy`(asCHl*;0HVCAcjXeUy+4Tl0OA$YUY88k>LQD5w=7Z;gzujAZl)<U+yGOvy<M1$^-QC19a7)3qg#lfv-b^i&GSb&>&BzEyX-kkWeM`{K(jzJ48SuA^>5qR->BWxGd@2MR2vb*#|l6*W!76gSlw>50rEjgJF_(za|43J#-!LQs~4w1aNh5r*c5d7`HTxM3>slZJl^T;EP=W29!^MG}vyJ&pGF%fn{f@<L;bHpZ*ZL&T4{#FZ9`p)5-NUz%MfZEa6qqT7T>E||R+lsWY7-&@-7(dch_q5dDC#ES4bQqx^!Wt{`(GYhbM=F+ASy_`QiZcaR1p=&Pphy;Av`4bnMQ8r+(lnq@0-?)ko6iq`grumFx&N3W1bNogr-?w747ITx7EHt6Is1l2=pXq>Y4H3yr;&1aJ7#1qzfv^c+MFf-)F+yuIUgged&a(88nr3cHG_R#^nZaR)Nfj{Kb&o)`UioLaVo@oMt1s#D0Ud~OT=FacbLt!hh4L?Xq$70Dtl|30Wo3mG~j}K|4YHQf60Hi3-JL1E?Q;1;A#V0W`FsC)Za;U4N8Fx^YMUv%slRct+d^nH{rJg=SUW5F6)Ll;B*#@LL?x#_)(mA=f#m(%KNZ0?tsYAz+ocsKsI8VsA?{!PXS&;^AP$^07xLGoJH)nSKwJo+zqs>$_J{0+$*6s0yG^^M2zf4J06HW!c7`NhAzWYsnu}m)L$CXS2cuv(e}c5S{iN3*;L<Xt3SsGc!Hm6yZ(U4mh`X#uZoo0GvYwF#tJxtgJgf|lxlFMwVN8l0$bpqaH*pHU&rD!mj(SHQxrb?3A?0Q@`t4?lxP}J)~t0_Gum1u8fvDP7w<v*EFK3gH4(9^@()>79Ynq}BF`(`{>*z>3eitHe;ce=KvPhrX7K1s7iU{bo!?H&B6i<*V^4CNqY)zd3mE3Hvi~Wjg6?xd<n=8UA2VObo8X!REBalAy+bV)wEYf4i+y6)S36aa3>o&sza(VjTlfa&Yb&&MGP;sswq4z4WvfW($Y8abGE&@R7RTJ~QV!F6zBhO9FMb{txRT{WQsm>CJWEpkJq$O!+#U`cWr*X$)HKkQ5JhYcq1w>}&NJ8ZER8Rk&`PW*K^FFpYx?1FLzlevQS#O-V?-ku0-;P2Egzl*=;*P=?3Ez9y*)<(2{2;xp}`M%|4Al$`EacBy~*k<L6V%Mgfib?#=?BwM3wpT*vb5P_($w=E|h!u<nf%MGs6c7f>aseG>U<^N&b>Wf6|2GCZax$-k5e`>q5GBH(W5oPWhS(-<vpPqiP&x@@ncWAaGSW^cjm4GQP<4rXYcP{0c%s$P}LJ;IgQEHEEj<5(GHE?N)Q9x+x@M`yP}6RZ2E2D7GfFjYrTLqqUd_*rny2RumP@fp^Z=B0qw_7??;`A<F%>aG{?-eIadhyDwt^-OXZ*(e@Bg8r5v<&xyqUX4F-M2}Vyzk3pFM)_86AUKJHlmJ?<psgn^=u3l#i6cfKsH_Rjp+RErGP7G|5W1?z4h1hfh(3}~bW73&!<;f@UOm-urFI9ktHl6)xX*5L6WUNl^TK}^2rMvIGwTRz2()vQsgW@eZAzbShL?YNO?`8~8*bVr1+Q3UPn`i^jM_gJMKF|{9hGf}j(g0?`Jj|$CnV4g&c(+Cq1SlEJTDd71H`<~@7t|wN*p3x^mT)~1(yuRzO?mP!8;bwJrt0wC(cKW)AfXVFS}?x+koKTJ9-4|n$UE50XKJoRN|S5;5?XR^8$cIw0$FuJ9W|^p@<p97p#lg^M}wbRuK+sULk1<Vq;sjXqLr#ed}Re_mB@t4VMm7kbs<-rpd2iXo5-U9N5NgHndMxykOe9YWhsD|Z6_GvPN-~Blm~QuL&xz`IG5x+KocDSCefOm&9Fu}IW)*n)qdsfHgc_Ia=2}*$zVV#IJP$%-A=<HuIhC7OMksta(sl3zoZO-YW&*Sxo|`e`oGy6l6--}nEx|X;N|~vlwR5QXJdJJ9(tt)(rOkz0?PbpD1xo4#fj+3rVbH-8`dEr+yqi503+{`2*ZF`;_~6jo<pS3PTM&KFft`hfL0_L63EamgRvx|VFkZvlsH5i0?3sG0R(!Bn(P21^*l|7uF8n0Q|h8g^$pDbP~V^|YKUKMz82SP28OmWt!6ukV}g9$5m~yLK_@c?=SFh~C8M#oon~GzLYBBB9-5aDi{_z3$Yklx$&64>Ine;-3?-?WwCxTHZhC<Z;~p?nQzCpx?=<<&GOAvx$r!vS?67Nm(A|$zip_{}d7Fh^xJ2%}z`^%;m&w6(U4Mwy4M-cEgvIiHPy$bbs(33{HUHEgA&Yf`9R3;gl%d3{lFm~xKs;i<T7z9`%kV>`52(X>9o<aoc|HCtp+1Hq|EKERxxN(da85gEG{l9<8VyH5;uy-WYJQLNu&0n3(7*dJn}}97&;*b1Sni2HS-|H50{z&C!BAQ{+j@XmgN&^=?KG<+3U=Jep67wZU%ZYVmd}TCNdZf(Pw5eh_2hM~mZeAsg47nG`6K*n{d@jGj84yOL#Le)fGVjMWrc7kLsG^9a(?F*3L~Q6ySyDX<1jB4b6uHiFz+TKGEks^$H+j5=Q+P~5)T@G#An_y1>w@Mp~wA7`@UoKvch4Kdh8;{io=qhAxBHraDrhu($*Ga{Ov?OXr+q0J@>c7V~rP_5aDQMQ9l^0`20X~t|APJBX=bqao?Q^=(2V$O&H@$m}fN3%rJ#$p@sDp-t16=9!Yy>S?=gU5MRfUDt^eqZK?~gYuHOlXI=9jQNG0~##G6Vy(c4icsPV+grg*9!%XQ}h~H(Wm@F2w&$Yn*R0N}BQSS+^u(_CPH9Suf9ColaF~_)#*Q9-Y7JEGl@Wd?yMH@XTLUgO?F$D^m#kC&?9eFoiL1*bIx5^db3PVl~WD)PY8=)ofO^IoTo`E-+C}-ShkRgp#Mcp>hCr{nhQlF0?>N3%}DkvR`RgAKrdvB9mln!8)h{r@^;6hT5-klp#c;RXTcvpnHOaH``g|M*ejfW;(!LLyW-d+uiM<U-zW5MQ-VZlg<QM5NkAj+e5L)_IMpv$;}=g|R52YeT^(WzF53Nd6Fj=(BWP7%&><Iv1tW=b#ANh`o4Bc>WdIA&O>9Hs-xowAV|&EqfKS-%!yZdbdz3vRLeucg2wxEL66UNyEw<Ts9<<y8Uu@s(}su9POsqzKu(pe*u__Q_1FFFDdPDS)(DI)JFp%eX9H8H0@N{|9u`v3~2qqZNl#U=%jpc-_OW<Pkc+=4b5<y!pYg#?cs%r>V>UlnRS5wE3K2%W)jOF4xYNR3Ye8S>@Cf+jofG9IV>SOM!zu=t4nE^%~$FN!x>m8^YXF^rpw-=;vw7ZaZPf^j$hvL3P@m{V`J*3(UH5$mw)Ii}M0kxt?`$lu*V<+?gnhhN65LyaQ$_?N}(4L8-K+MJa!T)M^GK3I7CFoL>W!`=veCO)^mAUpkZ<+fWb707pB&Lw$M1kM<!#3GgNXUFsRpA95IWQgs99aKcrrK^5=<`$ycqtzEfyiu*)%N<nrF8xq00+OAOFQ6fmp9wGCnv!N^wuB-~xhbxxbFSVPUfU(v@t*dkS;I*G(r5GQmF*uMzi-8x$a+Pl9?5+KN(|47@kC&t`b@_LL%*07i0gIw=vdhgf;2Ohey8swP5fv!9%PUom%`4EHM7{TAjhu#OJ4Tj)DPb^BQ^%V6A?>_)vjBTM_C2D<t|eHR7UK*$V(5ZhJe$Ze>;ewO;Fa=lbU#A(2p8ovE6NIL2I`hDpl@lOF}J|dIQ;|1xC{czGtYYkWm@{kG^e0bW4gm*1;uPKIykR6Ok-406GOr=&l=`;BqqnS^1)Ozgc*W{mm*;spE&OS*^A%aEgDhqi)xBb%mn}<U4Hlgo&{tQ#vOPEyiqTAWM}#gQLW?frG^vla^pD8)x(RP0!u?<cpT8TW2#=bKBr8IJ~)v`Z%s|KaukJ2?^!849L6rYj%5tNGO^g|L7PgkwGe)-XwZR1rA1ejs$hFTCkL#fh`HDS_!4%)1BiS?0N-DHEhj%Au&Ir%e#qRclAtkAq4!oI@f>Q@&dRq3oE+qOM`ZfrAAu-YV`Z*T{$F`nw_aFd>fQToJ8@|T2dglWgdyR%9wxFYVVurMHDb}YRzH<m$4i*Zc2{m%T&zCfPc~t)DX7JgD#io~k)@Et5Nw-QH6Tw-k~@TCjWT#TOf*3;sf&H%lldQIhP-U5{~)(+?hMDiuu{^6rpLqLkc-;W&`cI-8y>QPiwrs!LuncOp-sr6cGx*h$qLL{L)~MODW;#7tfmnKVY(SFUE*!u!<Br`kAakuub`Mpm<420*-Z@wfW(=VJ1YowT!a^vbB^a4(lFn`3N}8tJAf4&%N4mGD=;aum@h*uhuHBrM-=4MI446KqyYBiFhH8Ymih(F!Y^O_g1%I>oxoK|ZpaQb`I1^jC}iYbM)l}3xo^Cj5@%1slWO2szjk)7^w%<<)Ig3mx-F_svC+NC|8rWmCxRpz;z)~&0g5C9kZ1zziU(w2YGijdCmmHlj6}#&X1Qv-#0ewhgSx>XZ$)k}YvFbEI&5;?uiNZV<H>?6=^cifG8h^JGXETc2<%1`u>K?1+0J*=lvD%}d(Fe(QOnjYB=zz_SY>Jb<C-oAJcplz(!M<r3OEA~^O?!6z^Pkmo=5i(whrb_ci+G4LTO((7-y6rN?-;|rzADS=Z<c{#WEs3cb{<*!_R1eqZT9{rlcOrxk0NU!3?33!eaDUwHkGYHt14I<P8~@9Mb!HFX`}Bv%cw4zXpin|8C3y0B&e^>=@SFf&+x9{AoH<rBf)H#8)QR=b=T?)<J&{R0?`e1h_CF;2sTWm5m?8$=V9lY{BT&>4sYryC57UFS2MKkjF6d5rGBu$w!YaHJX#fLkcOjs0Z}yfPHo?JD2NDQL+wp(NGAg8&WCAqAqh#m#TEn9mq>5!n~pcGn|eF<#%x(^1#V4Q)(5UOq<P|kYb2`k`JC5T8@psHdyo(MVZA(%pvrwcu0f?xvy`;RxEU43LCgAWJhOR-dGmP#ReF6OFMA2?35o|vYXpVoh~Xdegi@4Sc~IEwOk>3qe~6{dj4q;%{I<(<Uw&nPnltl3>?>|O(lV*--_(O%F8^rE;+FE!l0%hD_mBN7%tw%F{bU$TQ^=uTd{ArdI>m)4%4pWE(bK4CD^x<#zjH9A}3m=kHi!VD}}p__eK}iWbX>(pm391LwkeFv*cR^2g-{GgFj&!A$5D;xDs4Y<Q2%9qG;P=DJv`M(<!gDl)0+4jLTF?Cwdn~q^?Y)**6!--?h3iBy1mtQzXmuWnF!oL!4A9mZIxMA_i7mLKNlr%HTe1B*N+mz(OM~IJhk@xaMHSalm~OvCZ{$FA&bUN8*|0!zG4v1XXdy&+gUkhRNDWE(a@K+B%3d<P0V==)cMH>d7pISa;5J$L_=+?r%X&6WW1@44(537*p;Dm!rTbG2%zVz0uoUq`v|zPp*Kt9Uf(N3^fJ*6m+!^=++cdx=&^v?wlb7A#8uO->B1MglenyuntIQV?q6U5q|(|z+C_*K=WRwe@~6;v%*y@yNH-$!F@U@CitZnfGAckI!Gae{r@^Eo7I~K+;`yNmo1<#L|wT%e#i=Zqcsdjj>GBQTKqqeKtYIZ+OB54_tyBYuLMCl1gHvy@S$#fhAJ0aaQ1666Ja~h(tUFa7AD`Kic=2@y<Len3jDqf!@DBreQvFw)p;4J@0X27@U!Z;gsElI5By{r(EpRlvp|8!rP~z{4*aWXD8!mco@bje@WP+$CLWNFmdHmFO8!h^%-z=pp|W=?;k|Yov_N^*tRtOXISf2yiT%7;_{1S-(oo|i(*WvNEq}xA+QX<2+Cbxtb8`$ZaCNC~8?c6x0uRm=o7Gd#k+}#1^3sChm0)v3%MGk6l?Q%yJk>kd2}%XXoN<9lKlL!i>i^?F6!;xYh&@&F%zPeu=e<M?A8!QEHeScI9EIvxNOpsS){3g@0m!CE>Sx()5_}-<lAaO`tJ`0Y>WSbQp)0RaP5y+{#t0FiHV=Qo+Tn>M$rt=nU0*=;kzd%XUOzH%FMsVgk)H9R^LA^wku9wu^ICGP64?kEJmN-oE4p?G+ZPeqkc(233JQe#hfFR2Q%#jq&aw^xesZoCvIDv7Sq({=((7_fBm0)jAxqZ^Cdh5e))Vx&Lqqbk_n@PV$-`tHWQt6i{+rzzy`nXhU7uAH>5&|Y`(tHuA<L<+xrfCG5eC@d3S_g$2W6mDlnIA%i0%_20P0480_|@)$JxO2hM@1cV1q5)^A0?$>4Fr(H!OAWnpA6IB4FGnfzdMl^S_oh3mqK(>g2d?BQHugEg0;6xU!4uC~?<U$zM6%yOQ(qORq>3rFe5iry{HQ#AM0yhyv<-TEk6e+5sWbK%?A<152om%pEWiw&v?@yR=JBKv?84Gi#@781Q2`P#8=9lZ%2lKwD~%!^t-8R@-_EXQZ@ZXeRIHOA{`suqUul%jBMo5zue~*NB}N;}bYVtc2@NxYc>Nth$<HDcN#zAnbV~&c)+>*od2Jc5wNCT}6=VXA7e_ECuUr7(Fh5M$h=F$fhdjs&LPvfkdK$DrR#j`j$$216JgV;;NV(Ajv<w_NIp^`!AtcoV0Fkt~2f&B(+1xujYk#PN^cNb=q{d#y^4&BjT2DVWZN%zylu(jv_g*-$soI53`K)xV2hyz5=j%3UL8X;ppO7m6#kl0BPRT;NmQhYK#(EUBFQ3p<ool7_Vq0q+rl+U_=5z<{<<A68Kw+KO=cE9M!;%eO66CJp*#v`v4foeU@YITg8XWO+T7vWz)Fk47zSm!l<@%51%Q+?U!BHgi+tN-6YviuaE3*%>Z%Th;oZNCF)G_KZNJ|Eu51PwL_KL+e$Y4t$LNW$FqYmRokHvt+!1;3Qo$^K}^5n!Frn`#snS)r;jl@!)9nf;;2xFMX4n)<)<^f>lyrF1g{ks9~ED_puix23qUKwu9`FAty!ewoyPjY1FGH0$B(;lg85!a^D)QmrH~<lK~gJo-$}U$`7~)5WWxj-E>Yyi0&A4~rOOuqniT(YC@gfGrgbYx|DWweBD<uesU=9!8rcQlV}t_WIg^nT6TE8-VCpwy0Ob?H$l3Bg!sEApYVjl!`Vkd0q8UJ5q{GbvHH4SU>AsvKfWF!)WOpJD`0Bw#5!8eB?&()ff!RFM*Tid^GX>)zR(q2vQ|QKGelTQJA7yqg=dg+2YMvU-0M~NaG|4c@Sr_ivd@z9fp?EW0j)a?v_mjNj_ejXA33v4-hl6xaUQyhWK{fravnLa}iBuU!H-ao?7;XEdmQqC7SX?f>jy5INm{*>HbR(hu(#ttWyHFjdlFWpFt!+rl1v`Maox;IkkEGG|Ck<@qV{9(_qL6DSBt^?h&<QjQpduCp8U2woGS=$WL*Myw&#GW!0tX2)4PMhOC#UO$>N-v3*vuYvLUc+0^sCCokcMd3B;JuXJorOy7|#&`IYmN`n9d1IpGZ-<$BL_2HCPNy*5Cj+$+NSO#7OL~zC)3%^I}q>UR;(W1N`a}_@N9#5mCgAk_s37i7UsNZz#a-J&Yht1yc-QZDG7g(}6z@F)C2CR3-+J$TxWCX)gH3OiG^C91j~~D-X6SG4ieZ*GktMf69=B1D&Z@Q5=Z)+iKv>ahngp@T42&UjYYeBX|+xAGkSL8xVhituNO^9c!7Iuw}62EJZ`E2*K)mLGWd*E235CDoeNE*Mzj$7oho}8qJsGQ8fSIrSb_HIIg;LuFo<$#<c-^yF!E~&0ivQ3<KTApq4)w59(raJz*q3>&5tR#R&0+btWe-+X#Q@WP5S+w2%9wFjauH>l&EMeMOHIoQk0!R#gmVdI=5$T%6!VcMy(#%Nl#;=xdB`G_DBf4QqD}y2~>1y&4@lEj(Au@Pxam4kXql0M$kLx<1Bf>=dQ2|DNSrQ0@iZprG}dX_>t;v$x#y<8%txyYydh`{|9XHy4BMZ!ZMEtR)#7KCM897oxXoWyVEH!`~pNH@v){Fjjni@<sqNj?nhyTN%|R@`L9Y;=_9eS*6e-Cucw3JD?H~x@2K+0^K?XlA8vu06B+X3m!Bli6Zi)JMxhV3Tfh3;!%`U>=D{zPnfVLBy&h9^tDwtJ5YSvbc1{O)<tFYU2i|T=Fc>^nm?49n)JsP&gv|<nCz0%XLrdG;{ZkqpfX0W6nK(|&#AVdKltMdWkY(!*Rnq4p6CDZ?4x$b0QGI{Q1=(1c7LLjZR+WS@Cy%Bi7*<rdO4is`qFl%Z}ng~r(1ttbG>)Q@QQQyY$(u)2g={7g}2y7nq}}He~zFD%Us(9JmBuS01MGhZ$7^_l`q5ua8nq4Ai<yn;G^BI6R;h7qr0()tGSS-=aYXnDwJ?(b4EbA)*`dRBjTawxp2Mf)2%vGhbRBi#D6A^95WM!XBe*8ony5*-q^Dao<33P>Ro!XWWl{&>_@=<?7MVoKClWK8gS>kzh0b0ml`6G1i7ttx=jW^xdzDgvSyk86P7q=ok!_z?TSwi=z%h&MZ`)wvl~;5SCf6g*|=?>&8P%QzKD&Go7c`P6HBHL$_f~t6kastF<#8Fz$F*_{HVyxYZA(_W!)5ol|%{=twF7U4vX3gBaGQJUeyxNzNqP4S_{C_gGK#{Z2YW({KV7bU<Zl}nS3q{DvogpC@xj!y&LN)gT)+Tv$cq&B1FV+hMsIXoYv78;S^3SmOsX%&s<yUGdvlzmo#6z8z(5Y-iNU^1Ge0Mh|S>$w=~SI@3_36ph0AKK_U|m>SAZa<9`mXpx&xnL<jqQK^qHmVhZ!9f2{y+jJuomC%c5t_n@5)FTN>C9IqnUX~PCX|DW*zoa*o>o&gcx7&USqj<{x}f~~JGXEiKk=-{8;-|dEB7+$a-C@j0i)WHE7oTBym2RKQgBEqWOycx8JoJmW39d@r4&MP}V@fu^Su#_6IafMI8IwQ?IpJcLz?m3#afrD6m2swGmd#jiI@*%?h`=A|=)+(speBfaVSrE;>mFn0BZ6#hy5`>yb5-km$;U0hj8sK}-K}Lm`(B=-kO&oYvJ|`GeUhZauw64D1j-6ddkJ4jN3JHcEMA<YjiJWm}MEPo(!t~4d4sG(08wQPpQU`8Dp5_Nhhlj7F7GE-wjx@z|A8L~g>*6L3?e^lC+cMd7_^eJG0Vz*=OLR0$%~aJ!?_X3!`VQ=a)m|pp=;`PC>OmBLz9)UE*5jdQ{;>@ch$?kyBPxS&F3Nn3k+Mt`c4)?ybZ<0e!q*tLOqolXU0P3S3{@~U$j-r}hFQ{-)3!hd;!Mim6?0tj=THVTOwk>k_;tqtP5SmpBLyy|#y_*0ze-_I7lreankQ!AO#Wk~;h`}4ao}~$5-XLug{S+2#NHg+J)=GH2am+ch^gx*=3oOU(@DFmf3#mF5t7$J@2;AhAPrO<f>x9N4YFNn^g)?bK?4W~@bLAe(irT@zquG|q}A5cr4R+!#Q?KiV8&W%3AMCdbHRFmE941RY{oJ6n(L8+piw%(6a5%&OBMTEl;9wUto!qGra3U(X*~Suhb<;@rQ?%a?5F2Gk<(Ww|8bNRcoRy1s(G^Q#;zrGKG`?sQSNa?X1?fM`!I7jZu4ojaNboy$<Z#49YZROC~9CLvDtEN-w}<bVnW;=cjdS&gtuwV>*aVm5Gaw)Kyf_QqxQVqJUi{f0s(gM#i5Z@RMIUE@(J=)n}&<vQq@xW%isd?kl{Y3m*|EDf<FjmZ@;6B%;t7Ep~MsV_@N|l`hU*AM*dpxDHI2Z&%iwG!x<){1XBt0qiLg*@au|EA>tR(wHU<md0l!vX049Di$9$UmS*0&T5gL2BAiGH>G$+V&GaCWv4flf{l_EUIzOmqciXkaOXhZB3^Wn%haWStgz2NKLj{5PF0LWTUyD?8UETm#`1ff#kP$u?C;a)(GA}gIkPUK3tKZ?;GQmQ`Rb5~O?E3?WtRiYhVz8laW#unR&nqyc{uzcO0tY`axt5N>GS?XFEgyVn+>B=SGo%5?ihd{u7k8B0P8TU6__H^bKB5RN{S$>%L0#aFuTX>|&CGpRKp@(RL>Luu<jikTX3}+$6{#<uDqrLotEjySO5O?FBN{!;KKAuFp;(_*(EtMUJOub!H{Vqv9jds!x}Fg$l$^1RFNpVkzA1?_cF_!z9|PI2qjC;h?NFux${Ju~Q)e~>Q{ROnPEr|66X;K)eK9N;pQh~uP-`24>GfrPH+&Rh{qZW9BjBM->#k-rr-Fqvx?!qx?EISKZ^Vl%xwtIPht`@nCNo`@Sb~W}o48me61U*M`Xmq<%@AbAfCh`WR1UN4sS|mK_5YEXhUY-sFW~xjCF@%*4a4tBU~@@Qz05D;X%L?l=%!jnUq^~B-V8h_`W9Zil?Ks0#^Q^-;I4M!IcBdL0Kj9Iu+Zt^Pw%i(E-G(?k(aI~2?BElS0Lq4-HsI0fYp(>o0C`eWGqYdP&j*_LFXEDUmYBTah{r|u@fadp+eeVlfa#&1s3n6T={gUsHvxev#FGa;2DNc{lzfJpKDj_Eb_QN{~E#^%NU=vC@02s81|=3bbThV8f%_^8t}Clrp-mV(oScjB-5<K$y-!Z>_E9?3*UcjS_o3WG4VmQiNZs^m@~S$pIS|wc@bH*wZcf}AJ+GdyQc0L4v1Bxk-!*0A_x(>qE&kjSM&b7@Km{|kNOzL#N&IQW$#K<rnOa*j{5y@h}72VKB?nZF<K8k;!vP_rJfixVyxOjbOnJwU#gMlSO3<TATe$+xcXcbpxsW89-wS(<q;C0^-S)u#11a3oTBr}282oB(y5j#lEkte?n6sThqa(zK|)Jq0O;I+a9!ID1lD;Ff?u-bINBUIj)7eg#F!6e*EvD9TT2Xa=pBmTCC*m1{UlbX!x<~b166ZJY1Wnp|H4DO&l)3RD+`mfumzeWaB|_NAMaDNQyNIy_LJ-g2zY@ftrvOcj<w^#;vpcQjOBHj9}qHn_tM#6w_*|&jaMjqm_{p7bg0@tbeiM$w2!Gy<S1M3NaH~lEGW8`XO=`kJK|3;0&TS#glCyq{H94X0=;F)QesI6AN~OGDLO8i<&mvo=zg}|dWVia#!vm-jjJgi^QsCjPjp4%$$_2%xq3EsT?Bo?CdR;dapuP!tflpiGwfCd6EU+U?_J%1o<H}TEPNCga?7v7Jo?t{i6PSW;z{g(yPQ>m`xJG!x#xSwY?lWOHB2B~pf@52QRDlJeW_3sQ@!7t4disEOeW<QpOQpf;gregK|M-4PVW-wRacSGn*&tEmX6+tQK!ODhtBlMX%~#zoKw`<MRj*!!5*+dzkR%y?HdYxjdknFRmacqPS4H3t0}V?Ha)n9Z(<WL+U34PMHEB01`O`}2}Ews=M}ZyRWgyh1n}1Dqmx(DG6r6N^sY{M5Z`bCB$L|MWsX2zqdX=wk;rB&Y7tnab`y>iw6XzoRDyVJ-EgkKMT^MC316-}dCJ`IuzKHxUPH?%sBNx%x(HHx*0>#MEc}w7F_TUQiMIhj5?PvI`6lRzXeg>p?`x`kBDx9`ga{@C2fzL+;K4^6Bta}%_==G->29PxHo0uHT03%{+=uISosje1rNGS3d<~iyl^S1GjJa0!Yfkdyn=5tKhZ!p(Nx8)=SryrFEvT&9ZPuChkn2Asw~@pTezkOJ08+v_|8Cro&4C@{3?J>=PoP>RQ@C2i)$gwfI(rl{=N=i5hzo>1c%a#dGB38y?!X>J(w^y0wxUeWgbSTHE6#|{jq$h+RWz;$*!eh<(NU(^*Mp?~1rkQpOuFl9aK+z`LsCr8{#P+DH6RyYBLLi>BLw%P!La0Wxfdj^mAXVH`BYei$b9EhxZrF9SZY~Jv9UbZbRym!Cpfp=fJxi?B$T2M>@QH8p%wfu0R}uoD{KJR_M+o!UddPNl-0f+CF_W%^I2apA!Q5N>akH;ng0x^%kQ@bDm&^(<@|$>pbv0B3p&37`!Sbigmr@ngf%W6;S!OlH1A#8R<(ty{yitF){Da{>*~{wfb`sG=%3ouSgSBkJW|w@{TlaAo`6&6;g5L?;)>Aj%ANhn>faQ$$Bgde05v}mO%`w^#y0yg1B6$+{7lb1jGi;R51b$(Ec?Qyn8v~pHyi{rX)~R8KEC4z@GRT{VN!z5%)&_~{o-4A+&daEuj_Q7E^E=VtNtqb`c0WX*&CqxW!VJXqTZUh^GBN1iV8a);o{FT+NH*-`kzljJ^j^$TvBUR-j04ZH2)mD!-pa-!`%gv$grbM)Y_}}p*}>xk=rc3bo9T7swaGY_4*%U<K`ef%h>8!`;33bf{vBLQm_FgH+enP2FDJ9$1cM03|lQ&D@{K>LRjHKjQ2Qp$P$ZJ)8WAx>*u(~_nk|k^PF%d3_usCt0!q4tjo-!3_dr=jH=Hhy4KU@TUX(R#$CZ4Y59BsT-jxP!2*150V;@e7(cKS)#O444NyrYoH;!F`>>9-FY6^%)H>2X<1<uMut)@IR!g1h^Zqu2%Q@wyq@<)FUA&2CGT~3@Po*E63rPW#0bv0uCe5V!aDYVG5WsM}w<2f%>i*#>AO9`(xai0L1DFC@T09UurnC1k^=Fp7*{Hn9UhllWmHYNLu{FMF5F8gyh!cqHddHGAd*5G(oBMd4>$q_P<Dq&d`?CJE>~xd!x7Ydf8M|iQxT(i@F})gA5h5@dNdU=XL}%l3GNQV<*9;l!_Gf$k*!u6z->Q$l_}MY<Yddo)`{rjlCX+6-=%x3!+Pv6$bDsM0#AAHQcvX?DOk)1B!3U?~@&TeFrGzARfALu}&O2Pp?Q2$L>~0^Kk1f}A$Mf^V%-nzH<!j$tyiI0TLqQB11TYD3Iv|^lFK;Fy?!Ef@e<S*zyJF(5?kcY4#6Q-rp3Ro-tM<Qk=PRz{PG45Wj@i@OEEqDFR$Npin}$)LtX_@m#WGR6nVx`<a%KGaP?)<yN!}XF8qFw?&lLF>a_*-hGmqnMB4<7>W1Gv2PdBB1zn3`=Gm&?*OPFjjMBdLlclMu%kGPw@7sfc^a2x=l@@UluYGuS>t=3QhPKXSrBe9TDps0Pk46v7rMM837u~1rNP#u>{;KG8DnHm&DvOx7=u>|S5UTA3SQpvhPpY}30ys*H*=}OE@4eGv89D9p>QE}mHnb%tgQU_^WP|J7OQ37S9vZ01`RRtb8KsX$b&4>`0lLk&2sHAng_N$O*=!DZIY6Ap@6j}_0)=d$h@Hn1kURWq)>Jp>1l|CX8j>AN?CJHT4<w4;ZtpFe+6lx=q)Yi$iUw7!Rx)^5SO5NzL{gjr7Zw7~TA}W`AQROko@Bs@FJRBUk!Lc6?rN9Wxk|wP|s$fM68<V1zXYOhrNfhGDHr$CtN~Ne02~S#7NsdNJR49x#<%P$^3dXde-Qguwrj_CYXhe;CJOh}Nti}g$0FNhy2jl@jLnQ!D^IS9%Ar!8NFl#yRdQ=}27a<I_1h7iu(j4#*ny86{NB|)LKSRrjh<AgVQMA`J-*@7}%)2HFG#rx#ADeQ*QV~MF9wrz;Nh$f<-7rE4(6hUh!iDW@Zf6H3C`7*|;O+|^xQNOxyr8I5ikv4(Oj4!p%j|8D!iN$ljRA?s10bA@1th0J3*Xhn>3HzSbRCb5Br*}PceWt0@W8~%NVDUY7755*R|^&**fpaH&WGx*U$7mhd{Ua_V+k2t{FQrkE!LVaCq^(#6AcrH2P~uzP)3)j?X3*iYbT~}>-wMb9io1JqjGk$#cTX@WX-sb$*Y;kseX)eySdkdhkYg^{`>DT&1c$ode@1Mo5`~8I5nq!Ztq)EWDGAGS3Mtdvl;rDzB%`udHH+y(1GU?(ux*hv%&FbjHAZh70!FcT2ONFk`M9sucQS<-gk1cWliVy&F95^U%aW#oUQ)HMfLohdnd!!R#i;Q5+&=e8I!SW@9i|<S)Sd=`N$rhagqd*x}q>TO{zX{VOVOqa*BCU*Plx|K~c`GX*Ma%>U(97GgFu1BEv;Zvfh+2$pAHLAxW`VQmhq>%3{Ve2gB@XF4J0WtW2v?PC8iee5PrVVVW)<CMG08q=m66(Gn4%FcA@H@pP&PLUeRYoso(G(|J^GbSorr^N_e;a3p9{=EI^u8J!FbXBB8=LaLB;%fmp0ak=1lswN>-g{HPfC!X~{qgdm)%Fxg%;{?OWTw5ob2Z$!4wUiXk!q%#jC1Ge(-o2u27TAPb@>;})R~c3<tz2p-RObR)^MsVF7Hv_HDoRQ|qgTerR&T`4)#d>1!|I}!cNJDy@nJG2&7_%V>s5!0mccTapi-JE7O7&nSS;;i@_+*3G!TUt87UuawL+{AaUrX`+9VJ%5ut0u-Tc=IYK_*2&eUs~Fe^j?!emC%G)>b40)k_jR<seFCHjy=qL7hhQ#UUqWNvCaMYECN4n#yHA4g1X8is7m_zA{4<BH+N<QTD8EsTPYS|tk3!sM`8o6cp4NW(|7H6D-5sARYKu_6)x00IF)0>e-M7#a>qsPcF$jj|v}1^EG_g31+(&m`0+9Zy0yV;qr&0R##F2*8M703-lZ;5W1++SE5-!b-12EZfnxE9p5Wc4Y=DN3dQBXu}P8MV(q67Zyx~gsU0S=TheXYRxr%N`&tmnRBT`=uKF^w`;FL5x2&L6pv#1OeWu}5{43tKyHqxlXlfJhtH2%jAQ#qyOIDiXQ%le7io~P+(uM*;c9T3$V2`^|9-s`Wx4bmBDPEojD(_HcT5g|ZBb_Sq`#JxzsXqFEoZ{7nqCkDMa7OOP!I(*^am3zD=C^Cp9sgYV2nGsn~wkU(vb02aFxfPB(3yVqo}=?$zu=!779>zcRUA+vrs68AvYXrv04*gRBw<SfdX!Xx$t(?i*#-432_=vzi+KBwVFjued&;h6i|4g5uT1WMfoEY-PRbYTGyfpf@)cjX`N;XA;*O!N0s(C5`1(O{}6;sZ+8<|(2s$AS1%;rh$Ys$;izNUm(}ZlYoA}6x`dH>JaFhj1av~6GN9YRdthGlCHDXwGT+VTMG6pwFBTGlScE=8$K0gEVXMNAkzO3Zk-6_Wy1yGW2EdD`k0}FAZ8+WR)p&Z%1@}`$3YQ+==LAL?T$7VzcjCh_(YwirLPLPLeLxBzfcYxS0pOe^l44e*c;HyimBnlpDG>jG$cj>d1RQd<G#d{%v6q!K5u+|dw;j-^@5BJ*GiYR4a2krQ=SP$Xj+d)V8^|Y2&MQO841ES=i%p8?P?|AmI3INSl}}{iXbUWt#78yXIN*3!F(m>!$J4`$8dCNgY=uWnc<`Sap5LAA(18`U7JD<RN(2X>h)=2WT3v>1h4Z$)+NL##myE;eb#P5*a&^`4m)4!-C5Y+GHpEynwc>^}Ok#C_odLKp>wcP7(#ZKOAHj-fkjNn_as`T^5U}jd$ew2|)^nw2W8A9)_p%nEmuI)-jCw;rwZ_f6Z|d;v7pamNJM+czEfL2-`AR|0A`3X2%Y~aaa<(dw2b%+~QbD9);grJlwO38yVt&*E?VQU!PD42QyoN1sY~PY7E+_<a+h_%Ke=B92i8^1*`zHGz_9AU`W=f$*?va{yyQ?8gpG<E1%Owf3PU?I|Lp9D^Ys75Nw*LW-Z@3(4suDgK&QgkYQ6FNVaDT%fV3{FuyNtUn5u>uB_K>mBlr$+IR!n!jOv?JHXaFu^JXa2ryxHpmRoN4wZb={T(g@G)%|`Ebdp4%;U*wqlXUQk{4&@ZZ;b167RA0OKsoBu}q`q%~kwzb3u1@bP7)uFNXOmCTNimMTYNPU-Swd4}-h(|c{3o2ex@Z%`9kji%rS%oCRY^`Ee76Vu0cX?bnpPCOA5ng`3Vh;j<jh4i>j*~iP?Xl!I>hr8<`Fx<_Q)11wnobEFof47cJPB0qh}a>PFX9_s?GQD+<@u^V&I%f;<vfvJ$RfNY>7f+qsg9aNCQ~cp(FPn)NwjRIWXBY0w`Vq;ja4m&gg~1ZMI`^xj5XpUgR|Va9DVf<3Vl?aKvjbsR_?k6`6~kP4P%U?0hv(2uP>3FcBDdp=x131l6^wyW7l2<iJ#c0#czbE!gO&D3JePb6ki4SoQ`z2?yE`CSP+5{;v)OHtt*u67>2t+#j;vpJN)oMbm1vsC<9W0=oOmv5lDEXEs|eRY|6rEghZi8+Se&kPJf5B&~NkSqUOwd4wB`dXH%@fOw!aR?2P&Z(ZjHH6vGhnU~E27PkftcRDrm=-$j&ecDw=#q-Fy(7g5_^ag*ZDu(oLI4+=(q{MBJY77ROKMDX-(E)WQ=!dd~hi6y_!G+iHd3)WE!+l3v1AAvFjOQFXEXadc&T<qPXxMRJ73APzk}98<6QQlAjbZB21w7l$BqkX8pc@*E5IfoEPu#03KyWe2f_9ZDblwXZBU%D-CDg|9%f^`}rZR69Dxq@-qgqC0s1Y<$c+(NgkLQN}(bFzs1dr}Z`BfOqJ@bnTY{QM$cYExRX-W48JJTJ#*H6=R4*n7Mo5(E7yR}6Ori=wK8i9lc_jN|)n3bKs&Gitp^@WH?8*2xqUgxuM`^z<#sg0CQ*Wh~e|Mr99T0<xbk7C}DPz=`X!t*KNaTx4f^nEq|8?neO#@e@J%e-H*twpc1>{btI`IwgtX^3mI_BK)#c-nIgoi~Wx<9UQlp*6_ew8y~8Cksx{ue?&SxIYf||6%X`aaDT(fP@;Z8UDRFer7aal)^raNcymcj|X@>M419s^UiUbBIo(cB#>A8r6x|_iL8u5%4|KaA*bw9Lj~F<x-HQ)oe9O`W)8?11&GHuw5YP9L0MiPO6jpx-wFnz{ca5K4^`co>s&;^@obGO)hz+qSx~AU2sBvlfW$IQ^DJAJ#q)~rcj<BiseMSQI-&=3bfk+~#ww_;t)7orQP6vXcJ|gSmGL&WjrO4-lvhl&Bp?_pQl3*D@7E3U{vzEUV7*Mx;nIt^L33g*DysF_KtxrXmvVPvW)fQ&c(D5Ad*mAcCjcuqw~o}?->#*G3npf(kKsq_j+8<07PRh3Y$(OKd^*oqt3XK|hw|cTd<rbmf-;3|{#$aJ(qP;WA+$VC?3UMt6KC9;lBT0H`l9I;6WT8gPPg^H8A_2g5<K)$d<xyG9bgia_de4zBIXrMfc^t1kUCAbj^IysibL`|QB(&YM2)&?&nlEZcSMeEKC|mvUY6IjpypbUPujba!&-T@pB2_8APJ6&3W9YvtNeRbf<``h=9_HNoFv4xTC!r-ji16UVEM#HS4yx<l?a-uvCGweQ=bwt)=h_kfg%KL<Q0qrKetWu|EsT-=+z4>rKT}K#G6x;`F~@1K<y|PCBHH<VJ?teqYml@=o94%EzE=+j16eK=6KhCLoj!-c;Pj2fqF++euNZdN3+a-xG=07KP~Pn0%HTC=}fTQ+8n|OonSsgE(EF&ay&s|kg@p|g})pJi3M%CWyUNh*Wpsn@io}YJmzQyPj6Og?s(6=R+nLQE{C_JA7QewE}ZyVx&VOzB0_r;JIYXCzO~~<Ptjlz{DL9^moh_Ggk>CHrxh}N;AN)#$lrBZzU%$nOCcm~{LTbQr)i0EPMI}9Qp?fyEU{!i#}yP~p)z+W0Mk2=3SkNiQ~}ZyYmR~tzPD2Lj}dPr@bLZ-(=>v)<x>~io@qZ}o>~|EONs@{P%tF|y1yr1u80e9-m;kVnnmAwYWw)9GmpoR^R2cd2X7!Sq?vgDttJl{qA|j*lrYgtZ&hPG%LcMPvG*o%kwjqGBz~+c8`@va4Zf>pWIvcO)SpYR|IQW5&$j5hbK}GzS${-|EA;naSk_fa4w6xFvWXPLOKwr!{*sMHz|xIztmmY@*GZt9J3J>~++tihuwtW`3*^U7IY7w9e6tKv__0SnDL%uf4^^PXyS0JVyR7y^Ba0*W;LM2O10yP|;#Fc^fYKOdLP=c89A^UHT-V=(70ALb=J2m7jlm0taC}=ZBp|rJfAD$ocU&`~ZrG6UuI&fP1Z)ZdDWfEZ=plQ5GLzZ3s3a^o5-2<fG!^67K|X%Ai7`!!@B)OcW3hWHln@UsvOml>%Azd~zv;G^pKwdtYkkQw|F|xhI*X8+a8XK#%YsIVPvW-I=ekA<v<nKzW`oV3d&W{FQgCy^wovtOdwa-^ID$^$D-+u;(2I#i{M`Rp%u^MmQ5fb5Mpar;+Eu9k35C#**|CbOz57i=zWjFcJ@I}i4Wpl0MyP>Wc-Tx-G3bTc#HXvM%{Sk4FX+mu_sI%f1xk4xXw#v>Y3$0FgMq56(2FkjNV)+owQNe#$$md@BxJOryOp1VuLkGpCj;Rete-`jq46{bjR7yw_(JqoNegRIf^g1<C#a$Ysg;)J0bV`=AbpXn9R+6G?$tmIl-w8zz!`*!DSOPQ2;isCAKf~OgEYAHLEmMLj$%rXC$*1{xRIpo9^PbuHRXc!2UXpr!gCBGD+l74Ap`*Gq$J#4(Sm!DFD<|o!w+Cb4iH@5Q$p)rXdz+LmeJOSd1LY(Z%1dp3&54Y4bV1K(V&|^IhL^KkjE0=`=%a9$XP;AJDo(o3jn2u#`-kK69!x>vi9zW`ie$65JB#3Oh1ZBSYW}PW#@VRN{pz#6hv35%w4KEN`;${_AHNqs^PP)!*=sLaAyCEvng^#J43VqKZAy~HHSFt4I>H0NI_x2`UK+3?9+B84^l3&<7u<8*s8ZVK`=frq;;!zu@+B2N{^06-?`Sd6iX2bbfyFdab6P>$|5sSUbS*5_)+5f8M^Wi$e5fqP)L_w6KoqfcC<DBsi1%P^#uR8eCcR(_5)ngvZ8+VGHAmg$nYEotqzoHn$rA8o7PZsYz8*;3}R+a;`qz2Q9X!W;kLjy+Na&|YtRjh3(-&Bm0o&SyK?{+#Ms(;=0QbTU$DpCpB>hqRxXIWW_2Uvq%{C4)(K&0yt>`gM{?#~%A{V1%;w`uz;{w;l0FiYw0ZJ*)5{pc3zx7Ihe>on_Z4tBVioN6<H^(U4HD90z~7JW0$lr1aYp`Fy|tGUWLFSi5TQo>a%}<pftrKT#c1geRro9;D@bGvoTltUaa4)C3Ozj}os=7WtN9k}vjuDdX4Utg{6VRRx623?Rp4lq_sS2nkRb9B7pX|C9jE!c@=$W|AVj^QT`ieG|1ks5CqEplQ`@XxK~n(}au6QuW>-n9BeOJ|YP9T!Z}wRb;C{g2G-+yAMcFI#=(2LtujfDp$`{wyWl9JlU2S596*krSSK%rzY$aZd&8(u*v5Skq(c<%%-hX_oQTStMteRt}3D!OcKI_)qz+3`LpDRnCf%?t!B53M0>eMGZc?H56G+fBpa)OM+IHG$}SYMg*4#C^gF*U8xgn@+06Jaye!lq-i)P>zeL_PsEab}Qad6{H;#`0QGU7?F5QK{Jiw%<=Jk@u)*vFU~;5MN)!@7+r1mmG}gCzZ=WxI+hsO+3ACO#1)h`x5St1HuN7Dz9|j>QUBzC_ojRdLd-MIu{dQ3I>?NYX|k`L4r)0k}XBLPb5?McI{IaKNh^(7qC;4iH59nfcgNRI=+M}2wl>ZqO?>ld{HRuuCmdQwSG+HeRGwK4OJA{r2;==_zRvm^ng&#D1$>y;p42U{=UbsRFigh1-}S{J}liQwEp1Nwfs{Dcp3k@*2Zg~NScJIvR>4M_b>PpGh#P@(FiX1P`<QMCHsC9dN3voTuz24jt{X8f}7}*Mm`(NXym_624O|k(;kI#P#9CsxP~nOmAi{eDyYGnV$qE0xy(ull30e=Gts(+1x^zcbe%!8S{u&bi&-OtzxCtO43cdsBdGF%l}-ktc-nDdo-&Ucw6w%%3{D8WD;qe%)4M+X2D>GHU<vtUZQf|zg7C;vy)#;vHuPJx!Ecg7OsCg9nI)T;Fe&krPaC0(&UxGWpaB$US_di4qKt^d3M0l+3%aUP?{gd0{4J-wte;Au=TzGAkvvp8<B^TcXduHtEHOxFv7ZxxAuUh6i<n`ATL$KuiKw%!`ai5sC`-zG{bPC`YzraR9@Y(+My5xrndFKGL4Na|dd*PQcy;D@#uI}PcqB-lf)Z3JV`JdkbMnX5x@aSy%D!L1#c?g7%OpvlT}t=6LRgSthG5<~nmIG(*;#!yP(-I~_ZPnqs!*pnP;4AS{m1~Ut~l*bdyneMDlqd^=46URhbMHyzf_b0#9rqHT~Z%G#Vrqj;J1W&ASC}h-=4IQ*v!R?+C0pQIrW;+#H-5=(|3zY0Dk@zBv|CH9m6m&l=8n*p4<8Z9Yrege!=nJm;(Y|X%Z-nm^+s^x5JW1DIjbN1OcaPgwcSg3#VqJzot!g^M++fL|4JyByWt8JR281vL%=)6Mv-RoC1ZSwZRoi|LaWx8_aqYvgrA8M2+}zu~F7?!=^NwFv+WfWyqZaU8T19!0NG|(2gXrOYANHJum{Ceu9f1wRv<O7}x8dejh_+=0fNr+or1K1SG&0iOodstrqYi?^v5Vtm+pXfR3FNumMLPb4gBTp3W#RO2plB;ha*UBBND%p5Hqybe=4ZYq4!hS(mQSW3M2Z>r~sP?$^o$LEt+F1U{cC<oz$G8@6X@23Kqe;qF`5U}t>zKkhWw!fGScsQ33W(*8GGxK^b-3g8yBLPQHQVGAczvm6d=e4wgeV_@f!nw*5I1hA;#$x)LhG(B$eK`U5Y#6wx!mnR!Zh9?3fGGWH7zr2=<s4eEXLHvwxpp5%pOISu5CFwhUGz4Kq>0op>lO}glxhF<5<ziDrq5?z~?T=&cC9C5MNCtJ=iU|>{QH&w(A8}s=QL1d3&r`WdgVg=QD(Hqe8s3Ye8LG4sl6)=UfhIF-84XB!LFb$f<EN=EHRnKUDW-C87E}_4m0{XggDGk{K3o6ggYrwG7xFP^_$-}1zng!oyrBQb4_yxZFBAx7l@Yz*r!#qaFf!5%<Y-#@JX8RAi{lh~+(v7$W5*79<WjW?ubTvn-LIPyeWk%gh+NP{PKLpi^X=hPdF%@#PV6mnxyQ22Dgo~?tu?F>aBJ;-4f$NnGxte8C7KpT2tIL+XXS%p*22NXr|@K^iae_~uD2jE0k~Eq(T>Gw(8lCtk`B3hlLJSQv7AXa3K-)}md4pFV`)(~!)tvXsWlG)3w|JKk<h4klYhqD@o@j&hR#_k+aNV}*T0F;6<`*DsG1)s8&6IjEqf1ShJYWn9(u~=lt!8ZH|1WXJ>JKB8?PZax;B5z0<&M-p5YYozpfQZUVsnhZqSsu4=e>DxNqa4G?Chy)@mYTh{n}*G%y+_u$6fN$Z4Fb@h@XFZQ`K%?p~4)Ts}m9;2)#`s$X$HSGy{h@=6r;^3;$0_rts=W;#iPFT8;Jn^=1vul@DM0!cCjgAcz<6Nti)1u->Hl@*2^FyGDdL$?KA{u?GWF|3UkP283E>VGE?wqgm>f=SBNbuLVfC>LM@$4w#;#2C9KLktv-cNeE6^t&K4>D7r>hR%Y6B8UMM5JRKQLUaj(0k^(-(6L=#*U%vQF}vL3i#5$bLIOQn-Atl?eKrGyUFOdz8iWx1g&9&{zsacbGLz#&Z9uquG5BsFS84nVSK_&<SqMYTnp=SjR8J~yIplpP?N)+3%;jJKxg5^YVhEG>4Q<wHR<r`4fK~xqg?4ah&P@B|M99sM7ph%Xwl$Z6xrccmQl!jO2s42@>ZI)hbGO^m%&-=z+QO*uGQ2-}cmeumBe{i@)h9!M2F1Oi5+5z(P|i>5U(#hX+^B~MCm@1KL`2vsXg7utNmjy3aA9aY^iC`ttw8r5g4GzsK!YR?LB&ImFap@3u*xfRb+JJD6n{vUP)p%PD9brYj(Rbj-sLi@MIn_MV<E&8KTCEG)G-!Aa_5e?@m}X7{fHf0fF*1AzXE{q51Wenz@8bQTcZwJfEF<`M>>Dmzp~1pVurIso2B*mQR(!3-E0{-I5NXgKorhwnWXQ)Bg93Ic~ZwX7p+E?-N>|H8bALjNHq`MaH1sz{zzP}I?bDyT^5%c!S9E7%G$+1&OX6+wP(b<V8SYG(=ePhl^sy!NNa7!#+Jgpq@XBI-o&0=w(?<f%ct_1cO630G&!Ym3%}MeXNL491S}G#k3Mia$R<lV*30zx7^gtwNn3%a`T*IvRQbMm?r5|~U_edl$Ay@0q;cG`#n~(rE=wvzOO`FqP(yE_C6DKfl$-YyGB!2+<t)*{us!tKGlc><Z?$W;o>+xl7kN3sn<-mF5-tD!v=Y&^>l*SIe9|mieneCpMqZXZFZcV3Y9GR84v*h*64uNE<MA2vFFOgzDCfmT7Zv8nZ@N_9dIVsR<U84RYUI_!5u<m8>s@sd-1)~@wd^n<>8kWw``Sphb`ZcIwm1-wlvm*?$%Mf)UIe9|LD7s*op^=EEJFg`McptssU#48(@C5lB%&>X0=>uK@6p4w<KlAuSvo)cX)V;Z?`@2pTQ-|A>xQOnuG>sbg|&q3jlz!yHXLq714JPD=mGjbL#O3oL$&dzH>p6%%x=g+Ki6W*g3k#HOMB5Yc5y_OS`}yo3M73em~|<)<5UE*w~eGLzYkA^M|TiM%8&x?28|->V8Yhhd%=I5Lw1->{_V7QnhW58S=s@2(&w?g$N_x~A1WP@tkso@y!=tIK*@&l)W_V%<66Ld1Zbu59_UEob=ABs6_(-k<3YN-1{5sV6MfWH<NM=w`XSQA>%dVJS}=|PG#<GkRi0gi_Hl<2M5R~-08myzz}U{KR5m)$-%nZc>jmIv)=AoW%>T#q#Jm$74GsVcG^jbY0PcoPLv}a^Og$JubcIAV7Z9xYAbcPg##i?}pFP67DmMkfX_E^F$#I#YMh|luNCUq;iG5R$V(ol$IG|n9ZCUhu>En3=s`a_g;fdFoX+`dercdaxoWQovP6(rvR2j5LS5VTc*fuiuM4ui_A|}2cv?SY!%;K+SQnZOYfxZJM;hrZ1MaN%4_sRSj<ir7a5QQPvNF1R1Y~lnUt7(_=<xx2W5@W%cq8ZvDIwQsI3K>F_SRt05kb4sa@#yO(>Bm!3D*o*IvhX@Cye(|BN@dh%NYvPp_{RIp{T+0+-blu6Do~QIfqW-sgiP(ke*mA5d~zp!M3#@cD`X1rzp1zg5Z|TlAal9_JOkGIH;vh{%h4ujm8upOu8k-IEt&Gmg36`>v~AZIYm&IkUa+zzdT8;*h#v2>yJBT(6$A<5#3cLPJ$>#3wZ=QQ4DtEi*v8+pQ)m1oALz3ep)BvXd~V4CCz~xW9mTu#Ck6V%*X9;YG~#|>9)%9CktW+b2dc#CjQY~v)L)A~qOc;y%sp%v9JqQ1Lw&8!5`p`F`ozTd-M$O{sAeWNQyFqsC?4dNS@EKc(h}N7lp{kilXIes*l-Z54G6ycGC<zdr^cMz?$C)b$4o9j3M)oCrL50#<aMh}uiWnp-!=6apLqc|($h~md?WJke7PU7Fz3P1t$5Ys?c%oLIH>8Py84L*^>`|0mhZ3s4%k0!lHKzxhP5yALcq%D-g+5v{Rjo`NvAvPk*Ly<!2=2hTY>&K3EK9?$zfcmq2YqRDdk=wNh(Y{o-I3WkOgw5mNSfixeYyqn>Pc>F4}jm5aOjB;pNtTF-IvQiN-r}H{%K0Kne<wTr?x(i<~I&MfHS<>*7yTg5>X10^p|1K4aZ8=U^)l`ji|j-F*U><@tlNggqcf-$}Cm%YDAzWwqOr5MK;Yd8|QY|0F)E4^?M1TUI<u3_*!=nr4j;9P6RK$?IlPa>~C(msP4ehb(QC<VGB}jGI&UK<0f}+o1`Sdj-?M_f~(tbObAA&!F-P_KYZcw96~J8ZL(!VgYThdFzZSLa0=e^{PK-)x4Xnf|TkKbn`@{Ug&NpPsEQt8i)XzaVI%8I1Td(O6xz}Pu{9WNH>XPG0hte(Hl)-voYa)gABN_M(M%d-}hFwbJO(Y-~O2BAp1i8R0C8X{JR4z*#T;meUy<rVSw3!sin73nlvX?2*w}*RD72tv)-`|b(aST%`<@>o@UB@DKU52NeQUiPW+^+62xN5!!fxM&J&X^+MPq=`aK_RniN-r{hUtf;@Gga1fhoYXJDh8-^t_j#|{Yrhw11hgp7;tTZV+*w<|dpft@p5$&<dEe60L;_fF^IF!{O-<qiB~YMPv>v1W?^zzS)>c$qxtdp9%)=(tD?Y$Q=mY;WggKEjW)9GBsPN-D^|>?c2dMYG$JDY}EH?R!WX=;Mu;7;?wQC;yu^hqOEjl?u0>HPuWgg1v2K@b_BNG;B7L=pDoeR?%;sYtt0DvlC>9M8Fyfj<+EM;}ZkKsY*u933>BIbmoez{#-4LWAtNezkCS(m#Ye!CRcNL7BYyPXWRCbMDBG&OWSz?lNGS!W0IKMQtUVWEF~xfPW%}r&Z4LkXrU^(`eDq1+~<GlmIf=5rTPUz$shG@s*iWtkA=^oXi3s|+8(3k+v+)CK0>TAY#-S1QBTWb_*R`FfgZi{G-MG*5(a-lc(|=Kt*8P{Wa|;2OG^=GWP74A?)qm=17$sYy<+c_QgnyhqV;y`6Y%IdheA0^WIJ6qL{p4hVvI;>gxk(IMECK<v7Md;XF!uK&c<ZH&$Vl#hEq4uuB)Hi3Ty6{NnAj>`7stJr;PEO7_CKJPX9NRjcNe=Y)5dlh)~VL+llw|s2YEB8YpFdi6rAUHv&KlAQcL;FYJRXVUCfCkuac$GKZ-0lNp?^WLTwCMw9%G-kx71@#&}SMG^wZi|A(L<{3)b-X~XKS|DnIuDhbeLt#0A8B0`DsipEhWaKJqM4bgpKCKqNIJ<?A7CgsN<ELB65GQoAn`Kpd#R=yR!)vX7k6EqV#-O*YOS|N=K(BDWO!_+NGea=ACEVD^d-F{c#H{y!^L3juMHXYl_jGNf9bS;?YdU3gq{uu@%-rJu2q7}dVq>EF1YcETo)X74XV+VLtE^$acG<BZ2^tii*5jZwt^hNLms{tjtlmiEq-`QwA@xNmlN>J`nZuh1B$#)+O;oK!Y&WO+^y?AuDb%!a12xxpJg|mW4-Hp3u*awFhn_*-G<N&k5-07JZ-pXy;%=U93*1!w6kIb_+|+ND@K}+z@t?3`6fTz;?#pl=Z-stg&#3a!lYu(0VKm_bJ^XAgL=&1SXVA2keHsRzN@kI%Q2f+EZwYzkTa9<o^E*|m#8Ykm8ZNWur59;2k|oho_f0r~9(QWs=JgNoROx;7RJ+ff`g`L&RilK0vx34QBG#KX=#Z*bDh4l+#W`L-Yp5!G-1#w2Xc|CYvZtb68sg-pe4CfJ@!h4|ojJCc!MA+N^>?%Y_%(R&H-j;c*6Rrm`|Z0$mMGa$7rF0}!=_poTIsuYqA1RiywB~$?I~r_A?a^GR_Jt)^33?DqiEM&0M;h6IE=jE)j?IhqF+wy(r)i@UQ<M5wRWDJtKc=e7wn#<nFX#1wW?xOi&ZWF$%kNK&xYCLUO?-JU$6Whr)!kWOK50>a5F4ed5G8EyUdll%SL^p_@=hud3z>oAJjL62V_)9V7&piOF^z4T?H7A-y=}1b`6mE>t5y#Apos~=|ncUCO9%HUO6Q+$X0F5!1D=qK`lV(K-Pb26a08j8RTemx?qJCY@-wn7A*zd`7mM^e(JU`l3I`};HLRA&;6mL-XT8-c*D)*>E{wdTG?L!z$BkQDOP@TVo~6YsdLDsWTCIuLx$HJtem;U;)8)g4@Cb_h+1Hr8GGYbWR)P<VBC`NAo%oI1GueRbn8}{fJg1h^D&4@rBR@RSrw{tEGz}(;7_LP;v<7eQPcSzVl0Je(O@h%xaC-Eetb6-&ii|Uh^;O4L8(W@8AodC;~X9%FndNRMkSWOOc*JRoBwln1bM;n(L=o(^O@9cyG%h#d#EA2_h@pyJ})%kJFVK6TznRiNUY1~CC{dE-_~%Vp{42dEorhHJSAh@f%~l6=BWObCu;k`!p$QXE*HBW)rf+bJVjJUu1q9NAA&3W+wCS#kw4jX5zEb6ENFp2G(_xb;Dv6V8h<j3!>$UO=jroA@vEjf(ycS1YTGi;H?c-}At<#6)nbyOJ0d7TCG-&C#c1csDU~jI;3=RPLD<N643naOu2J^sG5~@@Rz?6kUlMtwk{I2B#tO>BjI~!n*4%KLE-D^Gb)3wHfnsY&hprdF`LW=373Yc1U;PRUpi$m`mAlN*x*6J0fTg}jg7H;}7XoY+rZ!znbBkeKhzBx09<8<0)Bz;_;%jY%PE$Z}-C@WIR}H?G4EZr#dn~+)G|Nvdkn$r2aDjRHVnNBu@#MjY1<|StdGL@!)+R0%m6yR;A3@fJgIA4ssFF2v?D#f2?RBWXxZpr7ct5U1MH6((zP~)FkRsS}8(o{qX!@||Rj7ou@eowV4nm$^*afecuVs%kSIIj#=POe3L<IbX1_?>9#4WBe@XwLwS}Tg))2~^}xzx49$-71$=TE>=fce*kvjOx*kp7a0s>JOoHaC|8&l9O7zsnzLClvuuX<at+I5J(22oPFUQ+BpVnhB){D+4}q7W3@{;fj$bM89gPr+5R#kK#Ok7>QE~gdUCa^(th!JH@2~KB3#*Gq|TLNLbhd{GM>@#A!UjHw>J%VIhrNmArj|_o*kjLT^eO`0L7QL0QTT9Z<)oprM+x)>6Pm9fcZm<DskK6>~TFK|_YrqkVbU$HnH#dVXYoCbK|V%yxLIou(&C@@WuXy~eiR@24=nX$Ok#{?7L9)hnK*he%N7ATkP<Mz{gJ|2q#t)P0);{eFAf8oZ2Hvmym#c=~!5B*GpONP+%%-vjNbluiN>#{|y_d`W|0twx8g3@Wyz1+P*@qB>^W`|2DPDWcY+6sL|xZS}3zG?p-L3KK(Rd&RVs-Lay&$+9NOVbbe88vOHCh<kE>=rlCQ1}7%r^LH>@7g$tq7h(cnbmC~LZ07+HlXrXn*V1!9k3IgHcQmJ?jhkdDg+dt@8RV8NXvwJ}3H97lewJVa@61lp4R!at`UhX+nul|=NoKxJoh5Idh^GGIZuvS|DFm^ZUdX}(!>eLWCm<D)E0qb`P4Lr6*fF4$CQq1YfR_&=cC2H^4y_z&xflrd#<ba-QKsw{Nc<^N+v)nr*xh_Eq-s*Wg+Qnq54-@~zoOju!L+1vb-KuE*hjxZi>v`i&aY9Zle(5ew1uJue5AE9fE<=hGmsGrEhKfkNK)3Ac%1u4EVZN3rBs*+x`DO6*d{r+eEkAAgj>s~1!^6@n*mN8YBnCImJe)3Q@zF~6)CtmFFjmRW%{Ng3anp`3JaaBI8zM6mutGnP$Yx3qxsKrj6o)Bp(1}96;r6Di8ARvA=o1S%pB!Q!POj5*6Cb3WyJM3D4*0ZTg44IE&fSo+n)hf=E3qS$Jf-GI>mPekLxfN4n3Q}d3nm>+{?KB<g!=M&G(tVsBvIqrtw);+U@+kGsbdH;i4(3D3AX1n{8~_GkuB)_&7@yst%FQnP(U}#Ej<*7I`xy)n={?&LC@6)@Zm<%&aE4j{U+OtKb^XIPQC1DL&SAtPB+agRBymXjXG`h&EIfu^P)n;ra!l6NteUVzt?6@0vX%SP!#;c6*!lLQH`1PyGC?O1GR?i_emQ>_4^CKx|M(N9I@iF*H2&qEWzsRCj68;8cA=9u@qcek4sCMjM28`k50l7OXhkXvI$!b^NpjOi}}y=Y%Ri@QjGsEXw4&<E?m?SsPZ?lAj9I{tp=`-wM^izKs@3dcX@GSuSIs%2xmzFu+2DR`%vfZ%LanMSJ3~_+lW0kpheYq5_o)hWrPU=4mwTURR49v10`9dm_AMjfbOcf5e0YcI)bi#KcmUzKpFcjHK;5Bdm;g3QX@~e;hk&I_-6Pn^F{2{iHA0IGt*?sr3G;9RdO3quFMA%L=NON4r+7t!^uvxHb&JmqrCbblC<2=Yz#pj0XlCw$xD5T1mU-gGr&3<lCqk8}6NCq7mXJoDZn!J&=0dN3aRQCg^$3o1TaV13eRGdX3Y2GM%3M4HMybOrK|U|8iAD&HL9*Ovzi-J1<q|#BT4D)nbWhMXBn4R@D9Zn6mb9wb)*Y%1TmdF`Xj_o%YhN9#4EN*H(I`q}5mI%4sczRJBfwC#5t<lS#MgH4eNanzhC#=iDD|GI>dc0y*-hMg}QgPP$KT*QCV_`9nf+2%nR1YwNS}l{Zr~yd=H*O6sbUG;5r8FazInv~A4Og^fns;IT#?9xZ!F-yu8jyR0r`keDz4(KN@^V)qo5m0s$f3_(^)`{d1_c>#pZ_a3<XF#!M@5YX_>5RM^%)!VDT>Gf50zOD~D80nYuIlmRBAm(83RN<$RJq_G}=BB0o;drLkLJ;TkJ{%9!AP}fk5XkxkwZ;7(`}MCfS093)ZC^78t3Tf*o{&~3I`t)O`!XGOExfqinlrhBfxB|%XwZCd8!j2`Dr6gYMiY&<+$ENdl{=P&p#cUt`yhGDe*gme{@3fgUtz~?R`g?t>&4EIAhM~7wydbk$Acu}fkJW1$r-1!$Az9uAaKY8kd`+P3nt5Pa&4&K(uhVHuvNZ;Sjtf#<&+<RGa@fVXCyLP)+r+-Mg&??GXj~CkF#;+Pe=5enZ(J<geZ{05o&K2WkSvof=oVILpFE<u3<czENh(ib{h%1G=H-6hygi+GxAE_RH`V+GFPoCEo_p=Z7YVg-u!%xw*@Ut$YBq&KVj~{?r>-ly0`2|OJf$nkl_HW!(?IcJS;4ps6mR;04;u2dgJ^EVQB_tP3sU4KxT?K>%rTcRL(k!P(LM(J<l<>#C<f8$O7FWvS`{hS#7xm-SU7_&bkK}AU_Y+01Zy<p2zd3ylZiaWU;y{WayZ%^ziU}o(C9$7_W~Lu@+riP$+KFkUbtxPZ@qJ*pVj+#Y$veWDS|gU*mXKVg*-<R<=&6vR2}bY}jclYc*jqgIeSkIDK3cau3tS^4jHTGm@5GOvob2gh|5$8T$gezKw%jQSn}GzRS-S6Pz-^HB4w<ZKjI1yP0Wvy9p!hKhI=$No~LxEsh9mFc=pAqmr$UHoAR`z1~)-YkzvIOa7=mRW1-N|87NNqec=rV$599g#2A&W6w)o9@o{TyfQ4b^)Jnu5cCZ>+W0`-&gmG|*F!YSG|1uI5!mu2Mu*@}N7Fe{2Bt9Tlr9VN{I#-vb?0<jX^!s{^0R)WYPFS>l46pn)RfkLvr=`wd8bz+J!hQN<KVzyYQJ10rV6!v;jTf-4@wy;jfxQu98tCUXBnR0Il&z-77q2DG;8HHes#S{M9lg)+Lw2LD#mLeoaEPk9?#Nz(6%i&;fy$6C9RdM{&r$1tfa1gq#W$p53XwVpK_xtTU3HdU@CJvr*+yAb7Eeaa@rRTr?IS=OZqdT0l<hoTT(jZoiyS(BfYUo`tVa;X=SB-T1gr)TS@)#XUwXqr+n(B42+hsH+N?D<&ExnZvVlOI={0~yrp;6N2RV!Bd#Uu=^PrD7%QWbf~V6{bHv1UHN7ambVdz~ckASS()yc-xt)(bkrMJdv(7suYFGa>f>sxItuR%6#Q#go3QPI<JKxK;jq$9Nx*t&|ELBbX@1(+*IyEJwpz?a9f3cKUwzX9?!4z0d4gfG(2gSrsP!bh3)xc!3;+Z{(uMjMyD6jZZkFEclkP(t{OC>1$Rt}3!>57}pCSoEcWBfv_Xc*wrMX(}>L=ej9h%PmiGE7&zEv(JXLriG4dJEC=K7_zbW=WMLux*8KE=~O;vZ{z!q+!FB6_Q?yDVVJ$Kc2}9j0z-`|Cic$<D5CG^}>go$(>9ldm4u)b8Iq4YTX)-*BKb@TKX551q&I{L@%|^Z6z6^*`xY_X30nb1n(@tA$aDH{yN6x0#po`GUyr1-Sc%nQ4QrxI|u8)JbAR?v{boFAD-cor0a!bKko6)85?mR4v{>F+;I+yhUVbdC~hze>_d^kLc)hU^0rvIKQuw!O+%v5&4@%8XCoBCI2}CH;W;n^!#Efd8Km)vjVB6e9CT$7Xd(o2NMy;aBa$Vvshj^jlYQ#xIl)j%c`IpUwGBg`iN5K&uIm$@j=@eyMf5wgj@jWSj8)Ng%JKtU66Rs<fC$LlDZdbAnqDX~VI~WTE~&zOoE7;3r-q`6OaFY{bkbzn!M}sg4mXEBFYAY3Y#JkkrhkkOCWk^DKsA0>)kQF_i7<FqDisiB0%35ANIQ5y#7%NWJRr!4COkCZpouJrLKpx5m^cJc$g}9GNGi{U#`pF(1${tlK%ne4)RHs4Y+c*ayK*@7^Vtn8$%Cnf(rYKTqNj~&ggC@UG-vRDDHCOosAh5`17V_j#;S3-GzbK0kfbCj_XdZD(7_zveEDPL_>H|y7C2^+*IUVYYh|mH_N$mhUa4DQT<PPA+L<L-sNkuHkTB6kqb5HaDBQu+oRs{^T1+jjs;%Z%Y^%!3mljv`VmYhIAsgtO7heirCJ|17UJX&8D-rb7mWyZbR-%vyzm<IGCQK^`dEGJjHHBRpx*qw*&mZxUS~tCD+|O-aYZNw{O*@w%q$oitX-z&kHyS(7cx1_)f@ic_93D;LbTT1lS(@c2_$X5@WBk)X{%G9SJG|@de{gZI-UlBxoxJJIX4KU`a&}ps{1FN4<XoW;EeUVi!GUZxn>MOGw2tn`af8tvn8LP!KqR-YGz`PCUmBfVMCQY=9$D^rV|DtdZR8J9y)=4|a^&6><-Irp-^nA%l=bRxr=X$nbOsA|sW)^m|6nYsw7ge~9mnCSSo>DvIA&SEaSX$dRPwQbVQ{k4maR=A!C=N(({XV@p|qSmbhrn10EAG6IV@8CVaZAE)@V2;X$-7B7AfS91;a258(nyf%KRj4li>!oyV^svcCS5GBzrWoqRIGqM;U|58f;NPLInjw1qu`v4sZ;UN<>9k@~+?2yD9tM-C7i~-ja6ZW>!=i6uPJ=l-oNsyi&}6KHs$5UVV$GknIL_oPIT*(t0mG?-Wg%C;3DKMFa`ZH#Vk7n<5mo_U1b!_?;Q#vvRii(c+A@);t!E)|$nYTRF7WC@k(vN^=AWN<;<4g#XMJ5u(Lq2O-sOGiQy)5KU5(bdSD|7)tw<jQLJTgP>0Av%-721Q7rDs&RxAfuH%cx5Fphi*ORAou_~aMav%+C_2ORr8@+3XmSvtDMX?4i?Zi&fr%CoIq0B*4luxgvh_-ee^UMSZ*{Nhqz`-JEuGa$7q_g{wGl%Fq|m4&n7Jt$00;m860<M>92^oz<nd@Y7)!D!4~0K;;>eQ9Pes&7As$N+5ye7~Frx@F0|P)H7yu9eZQ<k%aK2#bSHj1LUn1TzG{fJiU4WT@%CmRHk((e@h4?e~*)Un{%Kfvu75+iZ=~}~Zte!R^L-`Xhf%Kc8?jVXSN;E9MdiCVex1u)dwZXIRpIjg0Z)oQ%voT#U=Cnaw#lo;#V7VNfAG9y19LRodnlJ)2=e%4^EzIW26A9q<QL%iZw+iIoh)&aEB{GM{>f?x9UsQL$IoO{3FwK-9mx=aPEJJ|1(7b`y*C?0V1*-$GB;wXJG65khfpD^YubYbVMirAk=^#gxktBw21~|zzpmvyND)QM)g{8oM`l5xjhQcw)9uyaoS>ud;VX{yyA*jT14uO&M(K_L$1hvGQu@4*diZTN3a9v<4IBDOAkw5Lho8O+M4JAQPr>&$KH@Nc@qhgsYTK)VUhk|StJzAzg`z)uwj~};@E#LAmr6@OnzU@&X+vS|`@WOdv2EB{wP;qRT$-_2quk%(O2=YUwP%M+U6T4cifew(6S4mU!CjsDTh%tv46+qpdQ9=vfF0i8`>b+1y@5LjrvE{Ex{0)GC?UX!GqHA6ijO6^c1`VYEsnWA%-!qeXF2hXY%uDF#7cHu9s!+$)P3)7@AG9(pssxIXbv}t|RMDO)m1OpZc%uwRhRH+|KMVk^p6y%4N(aC4o5d{@j0|4{xB4Og3wQG~5~2E>o9;AVmaUYSMVGeY8&OnQbAlBTg9o^URtgi8XoT<w;l^Co%u}-<+BpePscG@rj8#RY%q35&*+BH5Ra+Y9ob{|&z!cpCxV+|ItYg~c^&<xv76nb9vv&}m-j`|s!AW%C(ZGAT43XL22x<5-Q|y48!Q2X7b|*25>3ncW<+dM+swn1kGoDP-Rp?`U12~T=he{b50@66XJC7sh@b<9be4gwqQxuLu&fFt!S<PH^Iw`=zvKP!L2fvpqXkx9BI_gYH&Gz>o%JPAH5@FUxlkHw&wtI9+>#QX;;cMnf@aYUF!IxTR9Y(fqWU^A)kd_{Q^$%?j++bRDw6SPnDXgt1A*+DvB+Ob#0{Rs0F<lX{JFtP;+YF&)|DPuF85kY}MCCtfOpg0>kmM7>x)o#)?j>{Qu6g2aAO}`=-DaNXMwW^Lq&2<fzELnc+#77eUMO(ka00v~^#fHRXf$B88pW%B<e^?n8nqm{Sh70Dw2j_{AAZ4DH?^<XlE@&A`Q8T|5lNuTR4_n5Aw$NYo%&C4Oli(5D4}l+DWX5HBhlNJbQe+HyQxP(5$^9!yfB-+V<<yB-Xf2~1?H~9-!90LOe|@_niZIH)aifQl6n3C4mM87k8f3(yqg1#c|`KJK6I!X@~bxSb3_iOFRyY2vD~AHKWS%*)rP+mZHp*St8d9n-ZoLI4Z>vhzFZDq!?nF%rmHI4I6yfeb?x@?JO$SVAQ*VFA~g(~)yDnJP~+h7=!jBtr4n?xmcWt@UD?r%mD-&{-zRtIr@55S@v)aijw+hVv=lejG&GV%T8`gW{#fJ}X7eoQe5ZnLD-J7{KtUI~syMH+!Z1gNmzWfmrC6B2-HUWFy}G9i3CZc%Vp!FC<~j1^ummekI@mEFc1>0>wkgQ^PGXT0`$mb4FXeX=2S1nh#t)>0BSFx!<!>!&ZcQtv9RXE*s52UC?q_*n5j&qY=}D7(BVJDyQ8(N8k8j;-B{v}^Ph%uJ_waMf+h5&Z3w#FYAYZeC=XGezVRI|vQ}x9>13o-^vO2Y)xt{VlqNZS4)rjlG87ia&c!(nlIxWMU0Bf#ZACw)9XiPb~`f%n|<@77XHr24^r-o1p=YE}<GvnKuliP)8jeY-@K2cO@$rNABS4EnflZg0eD`C9f6#E?>SDY=l4tfPLxFgV5%1cq(gVC?EgtX^JCUR%~W0Ept<z%@>DoMIh2GqrZD1N@hPNP6E&jR;IesR4yAJjVjx=G*MdXf+It2$3x^N-*Yz3Nh|C^S{l-)l4k*LxCxM%x9Lv++aL#HVsmbjTfA_HqswU(KJI$D?|9soI9=aO_C_Ug_#@y>av<>Qn`g!R@wSnyRANrjdL!=D~PW!V$SdqZ{|6ZAH}@+`l#3IwM2rK5$)p=G6}U_P>@^Nw$x-`bc81S%7*l0kM=2ZP<XA<U%;8ft+G}F{kjoOHR*b%=yDTFwv#L{E~#!1!<6TO3evT9@rm8VH*q;Jk4YQ>YDo20T`uTIS%Gq=`r_-v1;;O-Q_5^BLS;wM<|UNnj&)u(8A(O$=ku2s;VAJT_ZOkK*CyJ{0zq2oRTr(KICYWBbeJ$#<BRC_f{931NBQ=^d$ZN4pZcWvddGRB7v`L7LBF9<CBsEBZw{qRO@Md#LcJB(xpYt*KvWT`RRL%2|8d2#t>xXSF$#vf{9GA04A--&7es9acp8d?{V0Kw#VW^2?A8LKf*tACa~<m+34j4z@VfvQ7I<6a%^}an0D#zFTKh2TKsZ9KLdr<k0BTVbiY=8_+tDu$)2A~l_0lvJGko7=;*ASRqhf?S#IHmTON5Uq0&D|;TUk~V?Pfr1-?U7UkSSo67mXP5$Rb8Mn(R_`y)D&BqL1&?bU|>b0Z7*98}MB@{Rckj8rg?MboSs(BOe(kmt{BCxR1x=*mas&h2+)6%2orJI*{hKT4lD9)$?GITgH7`7<Oqk_Ri1MfHj36JP{V(XSB8lkhw-g^RU^5J{`*#l8)I!N^*vEl5M$U#+g|gDG`rw4>1PU#gqyy98Rj-v=k7y=LES=p(KjM^cP4%twR|nIE;wZ7CC-h@BG_y7^i9<aDek->*d*Hadc+V@Lu-p?%K(tF-@@vY20W*Y<~kGuymhjC5?b!<iJVwfTf34-!M1!1C&qw~I*55FwCw+20$K&$;R5ljyQQ*<J0B#NYVoB5oc&oG6~|!F7@!P{g{eAkU&P3==#Rt|GLl$AQ%0&Z%C|sv$rr4Rc8nsa`6j4~gL0#km0L=7{0kn8K}VM>&@mdHn_mAeq!^c`AOy`oscd@|Xzy@}g!+q5Z1@rA#80i8TOvAadUlZxvp+4a{Oryot^pc^Tan%jQVESjH_tR`_T1rDdn2ModL%UyG$$ss>7_{V?^ahMxHW18|^Dpv^m&(C_m05t1MywUxcMHnL9c_zayBWJcYq6BTb^%%8&D)01-Q#a8~gQi@^?@e4*JE%$uss=bVJBw<`Le?OZ~I#yo?I4D7`zh!#KdxIo13S}k4t&HA?;~PN_frLP84pU#nUl54|1_s_+cOXT!gbi&DyW~Mst?E{~NUINS(QnoRAG0uOTv|W*ki$Sj+4o86HpgU(8Mgy-)*us?k$JR&-cs!QKIkpnJ|n?x=>>VsPcvpQABECJ`BEImiXYa)T9gc$&5?M7K9$wj6*Ax*5N)*WfSu@hpcADURR7E*8mU^z&~W%R04fL)c!c|&meV0^3?$_(S$~b{Hr)*P4N$*=Y*Q|EKn4!WfNnW-3qXk*0${go+HQCnjea*hh}Go=h0k*)1$fgacRW#T$+)-{hhe9c!daIeFCUMe3Q)E3@<jBt<j-Ew;)7W4-yNdrK62ZZ$k5d_B*@}9Qwa^|x&*ZORW_>&hAtZfVFEZ<t;XGi#Tt(d)`&8e8PZ7JEfgk>dH%RxAraK-O;RoSCxUiWLNh+k8QUBZUBw`HuK`-EY2QJa)hGD?1^FYaJ-eeG`RePG_?Ox~c6fDj?NXwJRNGW4$M|HAuhjj)S5r{lgGQ5p9pfs0=Nb9B!g#u?*n?m4K7YCWou%Oij|M^(^|cq4@bmQgKpY{buh~JHB*~gG@Sp~<h8{#ti74r39f}F9^=2d?^o+>(_cr7(p%~76z;vu+ad~=?EkWHg+$E>q3Fe}CszQb+^>_ht)2)P&i3;HoNksPnvq<U0mw3}8lN#w4gPIYBF$^Y#W)R@Y1<Gjq2`&2KxUJtK5<_U@{|R)8@kzdY%xf{UAqYLImsQz-LZ)vz{tR2hvHYVe+_nD)&XR#^Li(N+kmpeQ#oB#q_qE|@3!LWqnU~yfyU*YiDBuHJdBW5&Mf~)=B-~XqBJ#>y0g2EARzttuIz*h3zoa&{$W|&&&tPeslJ#%#r%)OalnB%Js|+;^F0Qd%6~xEynN8f1|G7_%l{2+WGpf}%!;bQ~_ByS4QS*5}3Tg-ykCSxhEocd(U#jC|6<#6Ho#%fM1ztb1kQR&g8)Fahu}-4Fs^mu3@X!0(Kqt9+ZlXg3)T&Ai52@5^j9b$Bmdw-K$7c162w|=snc_|~a9X2w?eZ2nItn3H`}EGqK(ocNY1l~S&bI}!R@8xFm^ln3u(PjgZ{C{UxeNjS3>P|?J{HxQZO*DR9x-YFcySAk(^aTRDD)~zv%C^FlvrrD@rwH)wb)D>#vjO+zN(gO8227V><JTgXHPEgwc`@Q+$(&$yboZ0{?x)i31^&-U|kPyzg}IyEKp%8h603|(8$#<F!lsopYrpUlQW&sR$gjMJ`J)$2)I5CfJX`L8bUzNCj&@(B|=S~K>9~uIJdTx*iXF4RobX8BzNCiU|gCNWl66dEP*o`NK6zL-=MRcz<AR3P%!J?6JVu<K}RhL5A|5WUiQmEcuQ&R@#At}4X!;qyx4<O2$-O{?J5WUTC&aeW3}`jsi|Q`!BH@X>DYO9<e18*DS0G?A+AJwQe*gQM2OjR$LUW8%hrY0t}4|<n!FZjUARV|P)Nlfv|a{4%03hS@DBVThHq3#ER(J?Z@n^5t)usEY7f-s=d1C3_)OVBJeijStMt)*zcmAVMU&nzGGBIA^@eh_n=ne(e3EXW9?3YA2-c$LP&cEU+*^NQoTG)>6UDc*$uDCwnIRuDTWm^-<`T#~T+Z0Uy8Q#<glrG(A|nq2^%G3Ad=@jpDy^r9ELh93uLrLL=Ws21Xh@EYmnl!mcTke@Lm(nbtRu-U#nuh8Di!Ji;p)K&7u(}pAzZq9yBRC+Xp#&#V>euzp{;%^u)Va@V4PxJij8OLxdPEP@>v=$3_~ZdWKc~9&%C8tWLC*t@{p5#M>mj_!rjK1qScy2bq_T~ly$S@IUFEuI&x#^+gygknM}B`xF3#wS!SpCjJFD9XzqPHvDKO|fkiOCm)LSV)@b!OOkf)8%GIJ?P?l)278O=@xWnY*4xF>@<V47?xBeE1+Yk2|MN$wQK{_wJp52&}<r3Ii`xR{2@b((Bo5;wpLGzKseZ5_vfy!E9mH5;~3QMM6EyTuYM~5Oe0f_iaQvw-(Rw|G?&|Fo<ldfzD&FZiVraa?9A1XNsd-Phsl+JE5XfM9pjcps;4JL>ObHwnG84Mzj+vx%>nBV^NM4D5EGctArB5|}55}{_dgjDO1lzDA=VMB4wJNI*F5(q*7F-x;h?%;Ij06JS)Q5;Vj&d(1skf1jk7Bc?E=VyT~_JYMs0c-*~u2)R3=zZe@$N4s5{V{z*$#7^+$gc<FR#)a2kW2OnL7>mLg@d&)LfKvCzW`vY-1C>*FpGO*;D@y$!;BsXq169a7>VeDRydC77v}L9g%^zrf?q5YCbftq2>JKAra(|?u!zoxT&eP*zY~J!IFB2h*!U6tX$hzLzYx9Zk^N+e1T^k`t-HEQz-FK&=4u~@U}_zuBN1&_<|qaS!l1Am6YxUbx&fs}BUqpfnHw?%sJ;?H7I&&G^?pR;KO9FRdahIl_r~E#^-T$27$fv18$o>ZGAO&*#xt^GuHt;|t(Vv!$3;%u^WK2>=w9?`dcC8tv0u(Yn1Py=cH8M$MK`>&w}t|CafF`Q-Rv60X1Iqg2<|`%ss-0Z5Yka|;pRfMK^Pph<o4M^8m4*|x}*cp8ah&@??}+K1HNCd&Y<`0F`Hnp92GSxJ~NP(rPF~nj2T?<Or@mi42$INsBt)an=SNl3>Pu1abnh`7rUS>T-^PI3#atIWPKn?hie%n#zTh0uklVJ8v{|js2GrV5x?U%#PkkLfh8NFw{*p|pBh>L@nD=OLtTeFeI__MHJeDbAr{;CFI=m84%k`<0>3~)2w2BhEcuv_<BoF;>;$GJ-A@Ca`~hCcBf7-RcOkzaT)fYaqn7SxFi=XAvpIv~K5I{U`q7kvVzxPmD`~1}Gcd+AfoX|Z%?;W5#fV%EQ8@CW8<T&JTJ;lyUU3Rj*51`EMeNU={`}UYmZgs1`OyGj#CmwnIt9%fD83y$i*Y|GK-r*xh3S2q@JhZtiw-9{8?rUF9bj^GNhy_<y6s29;R4wT&uzh4Rba>SeCr3|T?s_=8{8>f^H&2ZK&o{5=d0#vEW=E`DUMlBE!2&*R(V^Qq?{YWF7?c?Z5;0Pi&sPnwj8R(sQ3~XhO5g}?q_BpOV=WF(Rm!sajYLObehKIC|HwH5TUcqaLOef^0vOiOQ2MIRL<)&bxFCEorBPR@gH~k^(3SX8n_=efx8MKgw)mzNfTQ_2_grLOGBymV#fdCC%z3qXuxy$<A~HuFA3f?Om$#{f61ycKOiu3<j<M<7pc319_j=@h(=i%{A_uxwO$BU>O^8?E8k)KAdE2px~aj+S;%Df9O}>6-=DJ1O{DwS1(qQ_iw!eB@bm@(h@H8Pazdc@S?{!&)82Zy@F(ItRz)60g_YgB3A+hNKcR2&5rXgCKuX?J2v`TyX_SdPfzT?;mW9hYPdTX(mmWT)#oAFCJ0()qP*&SS9(yQ>YkR{gTCq`aem?|Y?0~3>AvxbBlus54HNWwDOXExoXlk79DQ8L*=#GENMOa%EV5Ke{GM7G)5Vm_;WtahZTF=9}|5nmLV~jjB=9>RStS5cPiz*cqrpOaA?{znQ(0}-NMS^Uc?}c@Qz=|77#8oTQH%Wr)hWO}>WBQLK(Xcx;N22y5<;a9j%|Qv_^LLBy2A18`#qB*c^#B*OCr2n_#~8N|QkuNFh#_yeRURPmuFJw=W}!g|pH9cd0%EzW7O@|-N##;5fC?qRjDmBLX}BeQ5ZyhSDA(&^n=JOE&mszv2NL9RZW{Gx1p$U-9>15Zg(%}S&j1Cb^siu4U}7u;5dLl~Se<{@vChIpq$D*q4U{jzUgtOv4G5alVe>GTKObrKHQFR0u{sxRjGs#|1n1q|YB;cFl7vK)!h6_r%uxM(6hV64=P}opFm-k2OE6Ni85q7YJ?9#<%C4YiX6j-l!5NT<_A-{NIk?!-niyoO|Fh!V{T9Ae4UL}X5&`kw*KCc)riW$08;x7=O5BbvegK}-d-05922#hbNH?rh39{6+-Q!iO@Y^?+W~@jPFmv(HB$Ub{U_yXUJ#(o*xyX&n(GHE0Mm&K&^Sk!x>WF@ltBc<qSFONxtp^4+n=RDJM_U<=0Lf4!NrsjI3=;S;Kv)c9xY{Uh8xUH~n8C0N9R;1N+*z;vSy}Dp&76=={#)Ie$+;<K&<1<q_jexDl7wciZx53ZF@eLlPV`aXk({fhEb<QLc)=|N$^iH32oBuC$sQ@F+^686KgUNyOgY{?{4~=DdEek(n$pQg2*M9L!E{kuDug!>kujZwv%K#`m*!}WXS7+}3oj47HqgX=9AKf<)FILDq`m?=7Mqj3I5b-iLPQueqJgw^K<ud<j*d4C%tXmc;pDltm*g#fW8SM`a+pGDz!9GR+4iDx_}DY=MEDo%m@r+qIBwb$zWa{(T1Y|EFgZ>px%lcwXXWLC-st#mFt|1mGxG8^go8%vvm_~wA$;y^pSBIdCj*{HevmwE@dFN!u8pX<zVu?J4#jA$M7h3h`F+rd8MHc3l=OYb*x~#M6e3e%>X#42lw$<p#4=k|V5<W(#$Dw&q=;^=_@-Whxy}LDhK8la0zmrdFP%VDQ#Ga{eA%>=Bq=uXK3glFdg5=335+_}CPJbp`Up@n&+vUG<e~ru*HcYX4HB)=7hu_9Wqm5jfq;F+5*7QLcUh+ys}267o#H2g_s#k^Z))z8nVh08G(oZthZsnw#t5xl5o#x_p15#XTt%wmIz)e1X3VxwRf=x$|7j>m@2{M9=%~jRkW5KRc^JVsB^dIcxup{l1b%-j?dk17Cqm5_v{=zpIX0n!$`&k9P{$ti#|q{ExeOc~b8hZq=vXBCaljBbryhV*MWGdn_A&)QVNHgp>?@$do<n45PpQnvvnfqLygehf8T6J}vw$&X!E%L#gd)JAZkuv24W>Iyq)=-5{m&`?^Eioyb#f{Tjrm`ogF_rzGdtcFhbIrtVp@Sg?(LX=!ubc@Rf;`H-v~?v?~tCvDgN1c61u~7`mnpR(@_2%`I$1Tz<i}NBy|2Z_*Q%&eL5ga^9+UoBZtvhz+SG3K$W95>&L3XQRpa%#ELDs=rg6qXJTb+%nYdfHVy+T+e;hwlLPfA^4U*$BSw`7L<c%Ip}7T8Y=#mzINCDp{^p6M(0$DL9gz&mx-}XgOGUdO9qBe|;%EX|kFf=Q>xWHpg>Lqx;u-;)#NCWkokG2FYv!uSsb2$X&6BzX)p%H)F@8u(iU0K*18oDXzIdt^I)#{5oE0#63{uIYMn@f2UY68*dhAKYhKSx)vEkmMWfIT8-XX2eo(Jhd7~5Q~7!jI1v$5igxz$d$7VzISVl<zcKy}xa%AeG1d5M@uC8dMX={J3=T&l4<WW(NZQ%PjQl5$4M^v~bG@Sgt&`J*30>}s&|p)9U!0viN`@dt#ZEd7$%3cWP2)B)mx$jj9XTQZ+Cdc;;~DVUXS2uTt739ePD)y2g{btD^867KTN!aR&&3It<E+Grk1c6CN2<%0Z9s0*@+>B;J&WSc!{6pSeIx3I=;Ln>)l3^Dd|Pn8bf{`K4hq3C$D^I}W6(MJQdU^FTBZ_?n&xTm5k-;8|pOa+bMW`K5e%C9D9MVY}2%MPz%`A8qzr+reOu{w?TgUPHxNdfbWX^r{M_18sStlxduXkz*lLO6lh(G%tay2kKG!@Q!29-5Jp|8hDBbGd@EL`>Vs4@Ok_4+<T|@YrIcjDyjAf`5s#{5F6*B_QUv`b&<BIPt7VRTTWb2ze7=6|a$?0Heap3_RJ+tF?nhuX`Sq`n7|;cxnf<QSD&y=Ltd|p|HMa?cl6Qgdm;YqohGPwnIR*WVD0X0!1=V0u%IQhy!B3rlru_4a#WT5gpA{7E3w+*T7(3P0V3C3Aw-PKue%{HLpDJwj9ZM?@;_VcU6@38Hhhqh<4~x5b?8M)n{MF{B*G}`H6j-0ukX&7kqq4TIH9yyk6?}&YQq&8>b-}rBc(9Bj!*YI09J|ylt)BT*7U(#+1CJft68kqtB=RYej-88qi0e^+J4fuf|M{v{}`{<1=m>mWQ3az!i1NL5p<5Z0zh=A~k^LKun8Rf(dB9-j#``R%L<=5i3$7S|N<BBg<WwkW|zN-ou3p{TwZ8jZe#9C!X=FLN4(+pz(KpS|n`fOUYxjeCS8LubP3vN>PdNv?E_85@>xHjXjCmGtjC0BeYV+Dm<foGSer^zT!sCpoO)3NL>^5J-dbzZkfF2DQttF(5<&ZAH|R9z((_92Y3=HCvzDooQZ3+riSe;L9W33j2|#V-H-ZnA<M1xuawZ|*Jm+?l-PH4w-=gicU8<ofdDm59M+pw_3|C7vz$MX`Q<fc8wK8}yfB3JkF>O~6HcLQO*&gKzKRH@957DuJIi37Q;P6mI=XZe`k;wAbE`G+J0E}*cm{B%&E;X*{*DQR&r!NP5G>uJW#G-0yC;nsGsdKO6mD_!+N8kaos}@)&jO9VG-WM85k^SENw&u%bQWGPJnj(ez{9FogL0TMf(4BzX-Pji0AAbx;%>X4=CjGZ?@`}NS2+=LvB{fqq7E7&;aMgFDw%MDBw6B{&)pGq=8dFA**4bW6vAB}Otxeqf-!r2HGe#%a$U>A_Em;-15xanCE?ZDm#|^6yC~0{Gs$XjL4CD>Q2mVEX=EMFk#wv?-hMT;r^U()={RL=^);9uj%_H~-A5Dsp*ZT^l-{FC_bcK+XUYypakT%ppvHP$H5;D@r}uw<a_f;2M7etmS?QlG;k%!lIfxtm_qq+zw~1ARpqdCj*;AB-t0!$Vyk#o@v`>GIt_9zat9vtsNNpMuzA~X6=>rYBqz?gSYybj*oRb%OIMm<tbI-)}`smHznNVUl#ypObqhcdJRivC42LK!2N$mUNPw@0t1docX#?dFmkvm`<wdlK%WMM@gYH2g%fnz_`a5Nk=O3lc|0o`xUSbDY>(kzTX4~P6^{VgcO0UnygHm=97!|jZC9R46?keR3#y}Wlkl4>b3OVra0xd8IlFxvti%nmmFe}^?4E~GCB#WVO`+49h@k%BwAc9|R#NpOC!N2*5|&6&UK5{NB2{Jul_J~QzhbRdW?25YY<wqG!G=(1lS1j${JlTq|6|G5^gh2B0OVuP-e?Xfre$&ckZ^nB$DUp0{oW`GuKJ6Aw^g~W2bz5m=G&OW5_ZxcD6?vp(vSj)^pdCc-qI3&aRN}@%7&U2j9pPI#`w!q<Il+376eRoCeA$qHpAAm!lkA6cDIXdWW03x#FN>~Y4?_+l;xPX5TOSwF~ms16XM{=H}+~5Jj=pY`?z+pRL`+wDNls<EIi6@#f96zc#OyV6r8|`O5v(j%#UoGX0{2xk`^z?`|4T`-g>V#Z}+aIBQZo9Y+cNtP#2iG6m_;2q=uY<e4{2}wdkHJwJ9@V!v&zz5y9L7uZd%{<JmH1aCez(`vJ(0~|TERPj%czwVTk@~V`1hfFR*1wPQ9l$AP?5!Nlfxar%A{~{#F9>|eEElhOF3$`mLMvDlfUWS+(PI=3}`P%d}IyOAXqqEHH&Hw13Et@;9=e4fCsI0eVa?MLg@Abgl5pZ(~qnsg_?fk!q4f*ZEFX8P<Y2;)1D^s8V3c4BW&otpV<oFh7`US1_>VP$@(WeZnOWKx<Pp;3WqQ?j1rN5c4S$7I7I_Z8Xg}R8ep;qpNLp%9kD3zOa(t5d)Bpzme7-}e`lNXOd&@ZbK_Ae9Q#xs$sDXTePloWEdfi2>~jeovZfk<sPSF+8D3|;6_qKq3j~cTsx6^leGQ@Th1CwhplQOYab(azad6NJn}wl|9ibdFBVq}(Zfw=$eg{-7blt|s5|lEv(`9`w82qM%B194~T$J|j8Uxop({fRUeuUgmb?@%kz?(nJY8**>;wrdca@DJMZN1N!xCR&=CQkHvOqR}6=#6%pWyv%O%JPhzKvSC?eZm9_aZ|`#-juG?atIT~o2PETes)Qyk%4zUaz^nUU`V`>iV-kMp;ag~iO`d{aj>2jvN#3QgoWRv85lmX)am1~=4-+bD{qbngf&V&#W)<UB>uqPT(|wi)(sjk8jee_q>M^<W`EcOY%Wj;KqC#UdFjdL%W}nzH*!{MoToQa7i7l{_{FkOr~vtaSl>%b;-H9|hc0`Ml|6(Cwso+|E9j4sYm$nu5VYZAGT%T#FA;I%t3uS~c7g+A#)|MHvQ*Ga&^K_zu#9qv0KiznNQnBuie<SV^~m!vb(1+oChFGvxK2~kOOn1R!H?_D(a^sQrw2_hnlku(Xc#0+?J3foJt|>^2LL`K?viB73kmAX>tMMB;T!W2($!xg!RjXvEcmo_8H4*7#nmNIszNYR1)e~=b)T>Zq<?F?kqyKBGE8m*uK?_b{Eh!hdJnqqZ^*~H92%eTFO_4I{vq_lY6QbCoil)mlU+EU&ymloFdy|xwphCB6JC;;1-^~Z{Nov8O*bji-HUnd7R(9ELeNudX<L=U<m?V=Cj3&Hae5yr!&<1(OVGEi%A8LHFs502TO?qS?Zo?z+1(LRs~A;>nNuJOq%(ki1yZ3=kSZ402z>IVwkWFoq{LR$#2T3I2Rv9|Sk*!bCQ)inXwc&mo62fkB0o>o|HVl64yrj<@Mx|{#Kc{^TDA879RVhuyou$0!t{!V&)XW@HU;So;Tc=;(l+69yLK*qIBjSKVq*jYF?8@2Oy(;VA~tnH%=hvR0^b@R!P$F^ZyFqF2mIlXo&`mkFYa7lJM*4jfe%!N^?rc-l_5A|sZ=MhGpqc>L8C($`(V26_|@((Extf^LLk#<zdp=fa8L^lD&n|vFdzjp6JBhJvp}1oXT>dNds{mk79o7-PRt2)CE$JIEB&^Gpg-StsG>?pda129Q2tGL?KO9~+g^0goQT7{uUEeJ2#SU1QNn#*iq-*LZe`Lq2&?P5)%hDw#lhKuzDad};H3Q<)uSe*-!35xK8Z*;soXemQqdhJ-BHla2y)WZly)8!exyb1M}(h8rxX$pf=Q;ua^6^iP!^Ebcn}$Jkz??V(|Awi;%fq_>Y_J&f{?yEb5F{TsxmTPgrqMDYFQ4+E{)hdcrM_B$$kRjFW&cHf>EGa@YJsQAx?saVfbPmrV|J8Wv!06v7OCdYpDmrp}gTFh<s)&QiB-_>hofLOyEEqT2Bk^4aL14I`e6kwR*R_@+s+GRlx=YV_Z#{UFu%khKW_u(1ROSkD<;|*}-gYc##<(suL=<1@)@n=e3g<N~v6RgoaYJ)@lJ`WED}XP5}60wK3D`P(7nLOM2vFAe(x1^UYnM&HP^r?uiqUAXkN}CaL>zODyts{qL<8QPw0%g)8^JDn{(M3f+`AVFS~zq?NE>#AI2_djcqWl?ZafZ=JIegN_q|A>9qsxK-3-?1g>btKLHI*gJf~GpW%3?g0#`;7DkNBzeD(7Kue>jp;s3dCv$v-7qP$p_D)X?ZL2wd}}`5h|5;aKv#63vPvtKOvM@`K0p_+hJcTHMtp`_TqrY_{peM<SyFK)ocxr1U}I00ouc%E<CY^#dLo%GvG$?4c7xG8e^T~4@Jpnwr5*Oz$`5Im&4DyeOZUf++e|b>qM_AWcRG8gR2Rwl+O#6yc@8`WliH;%*+ZvsdZ_M?UYZ@Op<+*qg+xk(C52cN01Ji#bro?Qo>Xi7`fD?@9iNyK-|Rd#<^%4c5buiz?_iv|Q)w)PVSLhQc;O#(IDE|<i17-Z_-4a*0b8VjeFzE)Q0_NSd}>ZvM{m&3(3R1);M(s)zt!L;-0bt(hj+01g3*{;VUtf_yKrbTpe7Z5#mzq6jxpchc^cgDWR>7a3tuou&hAp%Ix|oB9vZFtF@PdKj3T-z^zsSO=+sJqoMo0tPG9o^P(BrQ**7*u&4DRxVPAb5`Mo9~YhgZn3}yPNGkxLd{rB3+!q^DifMs}(J@a9$72M5kZ9TLP@0dG(#C5Q@E#7aH)W5|<!a2tl89@*shf{7)GWAO}S)ZN^W{kSq++5u!{JKwJ@fk0M+ccl>x!P!P2Df+_kB7r8@orX1T+b9_a>xMO;$brpwhT=e184g$6^o~Vs4-^cvnj5Cp!h?0y?%KIpVh$g^lWdrBj1&VM?4Yp{Pl8qRLY!!)dUEeYv8fd{bElW`7pAkJ<g8B`yN5YaqYA36~QSv%p{;yvn6I6XDccCb}rI`)sl5~_69P!J6qh6rJ1G_eP5g&4`HW$!zj@exX2Vuwl?E@h9IqjD4Kf#+syp#P$-^P9)aD;ZKpyvy=Y`}6AIKDr=q9i%5euUvBf}58*Cpt;AaOKK347DLCZ)1WeJ}`<4<VTP?_7x{n}(AZLYS->JXYsTghI&<8~N_`hz7#U{Zlz)p@+txC@`dmF5J^6aOyvdet8|FmT?hcJ^@z@32Yk2eY_?PPJ@V9GykTe%1j&G8NDxmF5=|S|)G`dW(W--k2EG5mBP3)dd%d3L~-3(#^U*zYCCHHttb;eD!BrSxJQna@3U-u?~pFk5$t)qMLcz$&LQR^J9L};V>t(ZSSV#-pR9VD|Jz6uNRG9sR`r);SQyc9~8lkUxRjBGSae2`i)T-%9TlT_9T@PJ?43T&IPi|&iqmor`s7HVX5<tSCK+5=@deaa7Ws6Z%IGG#-FSqKyf%9YAY_()@Jesf2|=vV=Tzm#aDbkk8^}RV6cV!8PU+TZT|s171sC0*E8grZxzDKimQ<DN1{6x7N4Gs_w>8P1E3i=74Mmuq4Xl_qqWYbH9Pg=bOXCR^)Yp6UQkUsQpDfom^B>TneEdPZC!@%{LbO9)@3k}?@-y!txUF#;exF*{LSA>ou0$--c_A!uF|Q8IE(8$G71GEMvAqYAtP!|2(x67mufO9C;B(EJ<dw9;d08K`K{1!S2xuh4KHRu7Qn0gV|EgO(ldh?h$v41#AS!>1An(9G`IVlsu~FbVKaM-vd^qIF)?HzkvpBZbBB!`*{m#7_P2=mNyz|V$xmHUK%8_#W|6`$+7kAAYVbq3c6Eg}v^mFYY7vj+9z&M_J9`0z9tDBY&^<us1yhM-!9cG!LesZidJLVY1p~*Ujrua+1u9UFXz{<Dw-Ga&?m-sv;Nja3QBt`BWHY}QLa@RGhxn!<>atC+nIj20$NUY$zx<-ILu>rblyEJWWz>@=E!(Tqn6eCIk#ugM**q~L0LVl2>1J#Rj#1wtzQ3A<%M&PoT&6vNpIsM$@5bLbbQ|?O8JM0qR-{Z`&={nO1O31;7xenD_o49W1@kxueh&Vnxxe$Yydkz}(~gw#T^`BWn6e5WF87DWUhpBDtw-(6j4RhKqywcqE#*O>4YIlp{4tTm0a<~Ml3ql@Joc1=`?S(B5`rUZ)OS`34>+=!d7FtWw$6n)NxTCkJZZol@0SYk$6KWk0J8bGr<YV4BSQZP@g~tIe4P`}kHZo*{*lpH|MHK>VznovpudyTFrQF`FO1}VabdTo+Rg`4tZ&&{f>}v9;Mr=el^$Gr6hrmh1FalYxd5WFjVMy)NcGP>yP~n|&`D<Xb0e$xhIDq&(-jFffJ=w-!FF}W2T4Vy8OLDK(&U~G(a}0UmGAo+@Utn})<~cw|K)IY+@H_QngZmd5wu`ylM2_7QXu5&>33+GVAa?-mkS1ESeE^Dn&zGt%qB=rk4BO21JaHs2@N{ov*rz?gySt!+#hGxN9AFeaL55n_B1*YZtHe@Tn05tK3G%^&~H7CcAcAw3~Pni^&z-$GpAi-ae_8yNL?L;YziskP|ZsB`JZP&!K9+-HzG!NtVNc0O*;mYcNR0!6>S&Zi}*m;-sLXuj|4lwdK-?{Ae+{e$%|u$M*t;-to<+KRXT{vbu*-IwVkykG!#Iq_q=pM$pB24QDlVjj+`tMK!`t)n^-1-fTQ}e`vBY|_SY5;a&o?J-7-&x<vqpz$9rtfBsu9Af6bB~&#P>=$Fx~%#>^;t|7h<(WP^1|n2?`mG<@7AU?nU0*w)IEouvqhfICP#Coc#H2Ds@#&C^Ze2`tBI#IPYzGUw0n%K$tu=0rcaEXOj?;dv^Zxvb+=P3XSTHA)C5{Kd^whVk{Y{u&m>d?%^5p9}vz$#!Os=*%45PQGwS%9C+)H%zzF<UcqNhz2?rekW#L<<B#z1|W@Ti@5=f?@@y7_~ROsUoX>baMO;H_DN|4#^w5RXdKv^WrW3O)SJ#KDa7@{J-MCZNZAw631R<V=;DkFkIDngG%SE#kVh~E4;{2e@C>wpA|-~oSRafQh{-S8U?QhpAzmGY>$T7`7>(J&aVSXJ4l%(-q)H*ch}58%>FpL0S=G@jqVzFlJuXbZg91v@>@ZZNI4-cs-xTaN^|p|tFyII(<+Yf@I&0I;y->=A{N{($eBj6D$XEr0`L^r;4J$AB=ebM3>au4n$d1^l{ra3VY+!g~Tqc6HX$)s|G^JXuL57H&Kx+CdN%8^#QAk|swgEl=kVOImG+R1d7D!w+o^tnziKGSLimeIrOXB3li*0+j=+>mbMX$#J7f<$I^B2+n{BS*Zn@fZB(`$rc4x?+;f_bpFFgXC^<LxH;?_|o~YgXn-M<57a^tKj$CHT%^yK#CBXTRy8pftOE=3Y^R9q5}+;z8a5fjPZOAf@86)GF5zj*tp6QN?4Qh1m&v+fXYtb5F!pX3<m1c5Ix0DKya+`rLq=uDYV!j+#tkV%`t?jp~Z0(qu0L`wEz_5&f^mw0XsJO%{u4k_tRsFNE~p%~t3O?Q{@|&=zeH+on2^ZBo;T|Jut=D~L|Y1>8%vaUAPA9zezOHMWYFX?T)$7X!ZFsvRHOVtjB%-8NwluSIHd5YF_3N+w>wMl&e0gHzzSO$}0(UCw2Z-Ay@*ZET7RzKuX1e0_*+r$Zh`+Y0FC65FzgVK+kwjCzTS%+1PzZZ$^9H&sb)0rtW{u>bhR5#aNGnit>})qh4~sIb}VqG~bqf`VfI#IFJT^r!P^*y!m#c-JHQ^1>lXwg1|>3S8KE<(|n<a14-ET1Y6C4B)2&K_34}(0At>FYZH|SpGE{KzMp^fL?i`DOi-7!`;Sd&4U$uNGgv^3<kp<fsP1RUp6GUOSs?RMc8Ipa*{bgq~EU+TLg&c;4?{wC*enW3VXjlFRfVCRl5WP80|5)7xHA?@hX-KIoPDu#>yUjmRCZUWC|rS!85-d52qA1dd4V~I?%imGnQKQlWqcbjFy;+st6X<Khv~~uG#F|B$kI6)PuJzslnc4=>@%gbuaFGbiy#8=9HkZk=4@d0BH&}Z9)k46iz0(oa~KoyC*ZOm{1dfFzfBIYmpb$E?BiTfGDE4KlRY6KLcoH)f?(HLJyI4&)CbN3vMv*6*FMwRe65X|FGEZs@}(ry!8P7Rr;M`d=E(U;Gzn#%2q!Z$Rs8o4VI01tIONx_b~m$3SwIemMKPfg*L=`FWzqORu}pewg1LrZ@kG698Zqze(;*FMOePERs<cpe#altf!<CR<mhDvQP6N;UJ$ww?Y?OZ51Lt9`d;lGOoA&lTl=pPu{2!LLKZP-o5CLf5@gsOig*ARrYSXdxJIJcU(kkYn=QyA+(#X2W9t}GQwwnf@Gwkz$)KUqL=-MF<9%q*{JKNJA1DF19aY0W!qMjX$;KLE-$<k@eGIyRPRct(d+##Dz>3r!<%5eQ<IANv8OOfzDeN>(qcH;Xu<OD&gQ=<*(1QG$g+u(|!EA@|GJiN$<x~uavo**b?XsqL^r&JGgb|6vK@g<xviLOBRbp<2C_K(L`|1;n>fTogR&h!59S{Vk`{iCh%i9mrBJz&ku3lE(Qzu{_)4W8aBSfwG8vLOHTliDlw~~jJ(Jy{^(8FPHr4Q;ksJ{L1v{h31uoHK~<s1XJD2JM^_Xx;7)39;FGNAkbIB^{oyv5?W$@};P>9^a7Kh9T56{t!fsU_Z)u>261ve@{?kP6_|7%`a8At-XQbpvS9IA~BW68E18#`XAI+caa9z^+19_rbL7$=&$>ym9+U%c^FeY>e6uy+?&4;M1m#wMroYWsSQwhWlU6<+6<7q4i;}FiB}rre3Cd!@P^3&W*ts*agDll=(B5;Z-RRTwR~wH?~Yu1p^mxtT~PqUoC56zjAwKH<&{fk{5A<UfRLPG(Regju!f{=3Y8yMHvRyLGkJ-h>r%WE$T(gO9W!xMw4aNE%LdQ(dWhahIJGIhx|#d@o#q{DYmVx6+@-&M?e%43fe(0fizUzN`g8THe5C@Rkf-}*(zYG%Q3@yEKt?K8`nuxF{-n$R^)U%0pNrlO*3YJmfcm0hL;I$tp%yE&a5R=nGRX0JkyKa+sqp4v%IxLGPv4`RSk^u{he!VxA|PVNu9UPI&JI8^8T#dsFn0uog!N0)=&sx`bzrXM1Z6HJ53W_$oUR7G64(oK>9e`YZJNJ1CvlM+a*!1!aogw)(1P#=prK4)7dKXJAkgtoRxc90_O|jTJf(Y=ed5DN~hmIfrhc(Q8{Yr6U?UJN?{yau;47sW7IYcD)DwUz0km~2$XyBvY0;^%VUw@<GY;(po9h2D6tT6o8k7JLm)G>`FER&+AePS;_HwNfdK>q@ksxU0t4^-s@6{{<rE49(1UJp#p?>a)PxfgMBeMBQF(~QDQ4#9%@#h+N{d1jNf7j$5u!IoS8KFpBII^a#>fQgIz<|IO_+hj_7bilT_i_G!3CL~G**x})z$F*VCjbscdpOKt8;PiH4BGyKmIK@dN9L%e+Pr!W#ugOk?>~`yZse&jCjZzi9nm*6t<ZG64t$?*Fq;GKw}WW`q1X@IaVveUNGX$!HVSY1TbKABJ<3NR#eBN=Oa7F!&V?gnE(twimc5|z(zuvP(|jg<Ag4SoPxrH1A=EH*O@kSxPT+CFiJ42c*xT3)4~s!Qr7u>S`gPpy9~bR3t4ixOffoL32^4_mT<e~A3z^ke49!vsCqE(^HlNQ0ixFl7r@Tu8~nAQfl2>sR69vnR}+=YMGACdn<nhCfsliyfV{bQEC~}!XxN8~5ynU{xYAErnw@tJZ+)UO-#K$so@K~$2~bZ;pNP<=0_@$CT$;n_8F0(6)@<I5_EGpf#Z#Ss0#grT{7_-xSK{cYP*td%(I)plpj5|sqU^vqY1&SZmj?gGb`K*yE-Q>wIQSoaSv13C%8y%WrMZ}&CQ0uKWZ1h@ID|EST1F^qcf;Z!)HFb-dt1Y0c|&p$t+5P&Xu2+Z4wlh#ppe2?`FgARpTdpn1Y{DC(&dsT($Bt3+IJ|Zzz28>UaNdE%*WDKt&IK~)Fb=1_$Q-^UdVCtU{k;-Vxw7pY%e8PRSsYd8mNCv=~zS|aWM1520pT6Vgo>uL10CHvd~6;5z@E<{S*}a&D#2YP{8+HE95LuM~!fp9dN-ydQv3RvkMM#rhnZ`(D7el97bUBKBK%{Ab>DCFXWMz0W7ZUr`8_f@m$f$Aj6H<@#C&&B!y&(+rX@f0F6}(&{TLx&8%RXy1`<sf6wZ2ulT=yLz-JDiXBY7KkX};)K%1Qk88siVzLVqtxyGSSMn|bNH%O+3RPqG=OCK$#bA#A9e^478m~s|GDL750|u9#aW;2Pf9|GejyH-Xp<O0GGOx0oPxynPlI8(cvE|EbuCo3pp@u)!DF2$+<iQxhi<>a~c<wV+l+~nZ8tk@p@Yg^>b3MnDuMC}T5mMztQoIfdIpgiJi{hH0jr#GdIs6$xL?p+eDju4d?@oL02y<N;=tl_*DDz7<x-D98u6exPbzO?s7LHI1$>jn`GV$xu(W7mnbA2N=KY`0gKd{&X(X%=BvH{`m?XA470}w^-6wSwVigY2oxpVQplS1UAL`=_vXKwK>!I?And`hT21hr|Qs-LBJgzCf)xJ0qT#_`tL9`fAAR6LN_BzsA-j?1v?y%J#8XyK*=Xwdt~PgSH;&}M}A@W!NZci?vYnhf2hX-Nou(Q5Jk{~~b$NHLD^uC>}fP1<$}#9W-j&$d`#+w&u>q5wqY%-xp$EHAW;oWFaC+IG_jce`oj6ZGad+|<0<)>DGNg>10ZuS2pR-R^2U-5bx-e}or?J7WQFe9t`syP*%0Kv4zL96_vi`u@Y>lC#tbow8c?YVh(8&{Bcs<AwSTrtcZKHM>K8iRmH=yZ?UaF_1h)wNqZ=4Oq+*WSr#Dm|n+f!lFCjIEuS0g_2EPm=3$S3Q;#WM!14lYxZ~Og2vmei!t=H(55CxxMqLCx_@JH=lJYuxpxX&O_xP5GbQRG7>=)JzM1kDa`e9G*5;epylnK$Sw>gWNlNlQHfFzPzp_(`KsW>2EN2qDHzC_fTYwbX96CT5^khqVW8GhABnT>;@fbn&6Wb4f%b`tfAhHD{dYY&`Qeh!ANFJowoC0Ruwd&{sl7!xjE@oHBD<4ae#D<H<+kNP1f@?N)_0K0AE}p7(ld!^@F-=wxhr}T;)n$l-(hpvrH;9QwRQ%Y9$i3%k)Ct)*z%{E{FD&Lj!HF*$)Sb}W%D8%E9Qo$$(b>5J_n-xd8m|$Fb}pc;*{b7;8(j8n4p*bd#&bZ!O*3zUY!T<_-UAd#Wa3p_RlvoeT#osrq(RK!%l9w)1F$<<;NZ4j6=_X-a*7raW*j#*=xu|r*LM}6xWMN)J%RvGYW_pyDu%%jL*YK0S$N3>Z^$+zthf3o^^u9o;&9w7d)A9K1KD=0HGzT-i^rNJ4FbGHTj45|+om@<z+1b(n7ynRebx9jZ&+cCrKhV{U<2K7@<gVwS7I0mjK@tymgc~OfrpC&I;{A()pU_zh%uA8OkEOy?JyC%<RLE)Az(r`-c8b%YaoVC{dk!?KX>X}1It{BgT@5Ob^UVMY>wuLr+=jycO>VO0M-s0?fdJWiMLhA)uiO?_HNGxB$voM-+Ff>it5H@8$8iTCjceP%hmRTEeTkCp*311^)+Wzg?@I}=;_Lb_?AZ-eh?u+8mcA8%MQtI1}r*Y8zd?Y-}B9K5N=1x>!2YG-6BVWUlsCAKtuPkA{0>^mFHu)Z><H{1}8dyW<k~Ux@WV&Yu<FYNGd)K`W8}!FIvubH_iOzT?i)urRJeum8Lc_FC)=ACw0OuHc{YGx@;ihG(o~C4Wn&V<wQ)m&#-Dz^n4xkoHaYg{St{*U986#(xrmT*CBl;i$7#U!L1<MV&ccf0A@*)^4YqB1%jdv5HBHb{@5H#pm)uh8jgcHxEua#gCeYH8UZgJ!7-pKLl*e)5TBMOm;;pR52!WB8%!i<^rm_%ZiHIoQ9xd|+A-k9gpfy?XrF#lO^ttmtV{?xmS>=hsX@kBTnQWe2a?s%&t$*m&^PdLrLL9jpDB0O=x}_EV}D2gu9<Ypu^v_pnneCEbO6`DjD97-I2b&XG`(+NheH{=L|Yn@$1c6Ed&GAod>(bIbJ7{Baxi1e5ZvTI6Amr9{;lpR>jPQl<u#0A{I7x7`>!WkJ6ROBF^M586-@6z+0x=`W-#%)$jVkFgwl^v);Ki+rFJlSQVv>K=$VkJwqL-2RTA<heN5LS>{W4irtQ5{ac|Q#DKZSHiO;fbkIIWUOWWoZa((GE!*QYvntCShNfW=|bCtvZm*;G#J1eAp>SohG(=x3e4b|kDR3m*LaL4twz{JpIksvbX?;80>QASG1O?K0D%^EQYHW?)Fgd!_k78d1g25Hq$K}%ZE@Mv|{flArY-hCm7N42*{A#eK++e?Jh?1En+Lsi(LhWf($_rxXz1BQEPd1!z96}S?JMQ}uW?~S#Fkj={1vb^Hhtk@h4QQUkDqmfDU3L^L)J`j4X(b2cV6%kyaXR7C4^I&B~+?uk8K2_OcS*piT7Q<vv*{gyMBsj;Nvg3L`O=({1OeyQ=O;ol|16jc`o>>^QL85yq5$T35)hzOGD}O>93Ljri2g1PYM1S3M(#L&rF@GTmjjQ_tRSD480BG^AcTpb=ocsep$WWMFBdb0utl=nt10EWTgwx!znCvkx))SGxBqApENil2DD^OJwZzltFa({u*q!f^-b@_ZfM+{(k+n=td-ZU*4?`aJr5(IY<|CjeR+f^*}(>Ciq!eE@Pdwk^IXEvD4W1nIp5S_XBR*nSjWJujAxU;+u6Wc+DK&Aq>mTQf8bb-3ZZnKCva_3Y!wm3IM!Clv}7ib>`851QK6I^I{5)CA-dJ|lyHtEWxW{7yi_s!nXb&AU&qsD3@FLtGFca}Ktt+aiTG@)+5m-XZII+#l$4H%-OE?NSDZ#E-iVS#jJ4gzw;7EQYT{C#2HiJEPlr(AqX?v&SA)BJIQ^Q0Bn4cH|XWl+V>n9qb}HSs`bizMn!-WhQAj&uKgn`;>R+HTDHL{QZ?*W4mJcx4#&CW08?!??o4`^2>WDw6CPQnnh=TM#(C+G%$2mFtj*&=e9$C~WR=x%y?1-zs78ZP;Foc!jP-?-Mi&14%aaC;BL6ZcigK`}x)6mom4LH|`erb6QrXo2jZ1{<+A3`TG@hS#x}+TRaXnL$Q0a#+Yr?5<s=%v4p()>~G(ZB-D#O^S=%Ij+avG(-&s9Z2$>VedEy>)pI;CpX2MU1Rme|HQlArJkP+qhuy+=_%ZtglNRMID^M@Nj!#me(&P6XXqjZ?lfMzIbW!I9p6VP>n&jA`3I%HTFFK5eVSc1wG!KI}^({nuRVATBXO_tMzwmc^A=Bnu`O1Q}KQ6md2^jFYXo}B$@>j<PC{s)85lamSsD}anbqyf4t7i=@5MypBe!y`_L$iE(5)=UO=yFGZ5S~$3EA8kuf-SnK%y8B<6V0G4Ah)jmHe*)|lhiLK&tO&qtlE><rA;$9vw)|!2t97YwX$c$*;i0h`b=kmb=y6W%4tdXknM_<E|*T3qgohfkPZAw7GsbHpL!$Ujv${*$$0kiB1JoFWzY$Fe6`{36B!_^CZ7w1BGQQb=<MPCK;jJSDOO=W&FEg2ahL>==96zuk7`-(->BqxXlbToeURMk1MKv`mMa+nU{d>`irI~{hd-ci#dN0Ns3ESYo{Gb6YYna}lqL`$p9SR~&LLo7C8&FI?!XaTjsb#c6AykmXPCPpfh)c$1R1cqEQu{$ZDLC+Jp~8-%!uH$xoX@X#yif#d}!*TB}Ba>OI+_PihnRdIyhuK<I<jcXbKlqrNJNF1Tl!wBgQ0wB;JjD%TN`*D*E|!(VUk<O5W1)mLN?Jvs}QB3z%8~9}Z(_h=M1q_5Y{Ga1OTM9NQ>$M(TAmKbj_TX+bFvXR->8FZLC9dM<Na5OQwxlk1{M+uphNH(YwHL{*P*1G%9k>6zs`C|XLAR8BKyy#dMeFBA2}?QGk{GmDbd&R90nEiS)IyF0UVg441MFE~w!0I*V)ti0~GNeAvL2M3-3-yD~5+mDqoIbrOp9~j6VEJ;UTsG+FLkTcay%$Q|BCltbMh=n3ltal288<*6$papaQ`V8U#9p00WtcA!X$u(GWqd){ETN!Dt@^>##ZN6Yu%rNvXP9Hu#Rx=>-nS5JEs>0i-HvsW^ys+Z6VnZMG2c$IL(R(YFej9~0seSxq+$f?=EH{e#hTyOhZxs5TJC~E1d7R5f+pOJ9`KD+6)%<ZiD?K~i10Guv{byq&bu1IY_0druuD7fHo#H6R%nh5!L91Mq`!FHQFZB@sJpn2?WEL3`M)zK5{LURFe6m`zBjx!e_-|1s83M~slyaYnopQdZt=RU$-)inS3C2`ARfwMFcwvE|Emnv9YTYXZh!2CUyS^c8(kRev;I(bwZ;Qw+>GSHAG{9KXBL3ijV;6~+;vr~NgMbxPr0roerKqC}Y4hd9PU1r41f>bYr2m8Y)+{k1UfKrLMA$y0M8Yz?0jbRJVhF*vco^`5t->uE`km@++6i0pagG4A%HG{{EONlp;+<0I+kZN<e+@drPJ(n*s9*Q4NogbHJ^!%8;eYrD=ubvlrm<)rgDO?x<S`|OzjNn$SqHyCAHCXgeVW_k?ePf4CVYtSo}^i^OQiB^rfofIOegY8qtu3(iu~p0ogd7CF~=Avt|<;LFd(5MR|2)BHBy0ReK_j8X0`7IGaWoMQ*@rPRF?Ln1F#hIGF=O1w!aJzKd&4b+ec~h!eE{gHWJtb>s>We_Sj9#4Y|k$$=0brY@H9HKf~^;c=-zSv*Bw=*6g)u%xEMkuC0>E&~jN|s^Ztgu77ddU>Ad`O3*oCL#H|1W;7QC362EY{BllE_P(m%JvNv+ApiC=HLFXQ9dlTS5j_aka1QK8!T2#qaTnR&Tm%?#eDk|8>d3lE-svAskH<0picT$W1DvP*_d;&6pyukz)a1gqHlKs!M`*67!sh?cjNk>t$?WEI>=2HuJhU*h6Uo%yS0K-Xc#iRf`LjmoNEowkVaZP@T<~&327|?rFhT@-alP65kNR4&?pjciUz1ZlQmkL%$w;}7?t?5kILe3&Z@Uy0Zy1COQ`c2c_>QKegX=*!zGJq{%wF5H=%Opy!Hy=glO8+?k^a}u9iT42$Yd40iC&ZUJBuB)Gyz(;@cj42;B121Iph%|w14C{LUL*NFFxMDRovv|f2T%)#H>UT6!4Ih7*NL}8{x4Qc!{#7z~(BZ(HY*qav9Xo+L=oBYzS7`h9SC9ZfF%H(|^^)UPMFxy-cZGCPfgnAtT;sK$6f4@mUXP6}&a?hnhWi0YP&_zyYEbP&Gm-yIPIPc<6+W=VdKKhW4XwSHa|p#}nf*Z!r%3<EIt1;eYu9d>QHiBkl*ww0V<#Q)+o6{9=Oas!cPzXn&)GGC&N9mJI#bm@;Z3zeGeF>qwON3|4l>wo5IM86^orzYt;gtEiE91j)RB`Y_(n7^uw;9zs6K1=r1Ui;TV$E*vPeKDMAR7=_Iln2%TcU8FcgQo<r&0EG-eTS#CgirbVh5`bP85cH%64*e@hPC3f3Y8h|Q(7TLyLBA$w*^AY?_-oZH{1WXf>35i`(2>~idUuCaPhir}74Q!o7Bl=Ug@RSxw!uX&Ejn{1I1-1QO9y8?Cs-f=gY!sP|I`WbO^h;y;ucE*7XGdu=Y7I-4Y^|jq6mu}IZWy#Er5*Gvi>X=)1R6ordC10FgiY#BuCWBX8?+B0X~+I?3X2u_k=xlf&sUg$wp|8{uF|c=A@TnHVG7Ti@dkKMolzTn2tD;)+7}v>K;@euvXrU&+5JBdW(Q+;ANZKiHZ=ZMIp5?0<9<Sz~_5cyeRvxT$9+ZSmb1Nj~68FXDh_v%4OE{E9{X!dUMpT{#Medn|~GV$*Jk^rSt3z1pvFzF@r7oc%ROZ3I!y=aRh^sgu|U1I1G7d4*$(j3Mm}paCn|4m+X#p!dGNCaURt^%3l9JMlA$o^IK<t97!M_YWABZNI+W&*~{(N_qo+#p@Xshl5ZNaxV*LW-w-Totu2F^^Ue^aw*e3$FYj-;f{y2~EPTOmvWKsc22Wi^9xI{C{6YRLW&;zY6#}E@jr2`Bt^`COEqMlr$6~ojSa3Pvi$&cTI1T5c!jL)5Z2R_5c6QhciU8gV_M}UCFx}t<ETac@BkeLhJGDYh47Ap3hFb>S?PXRrbCDj%LB-0lsw`U2R1h*|MfPLnLOJ#bK?q0cM9C_U*pcF9o+g*qKh5N2*6dKHU*u~-hdRvra3cUS#z)abiV-(_g+0Qq8nX_uVJv>MSf5eIObCWd4jcA{{<r{y$gnpUW%>9vq!_WD>B!Ka1bG<f_IW=7>lF%(tmYGU0*S7s0#6DClm0<v`#h{y2S4@JGL}bZ(<1@~RtVZkzCC*XJGw<tQAoYG86cbaPg+#9pYR-xp6eqVecu4}V7kE*`~Z83|E>u?Lo8DQS6y{fFh2||<-A%Y1j|e5@KXudiUs*Ss)W;cl*!_8U{EgzHl9H<TwtTY+apnk#_<Ty2$HD>YhYItA((=7@|s-Rk2u_b$=1l}nc|rJQ^at(q=IaNtrM;LHQ~6O)hmu8I7{LMY{CN>eRL~ky2f~=e<S>@O)0_}2~c9O!A5ezt9uvJeH@y-W|>6hqJfe@*UaKed?-!m{&zJE6WJku_C=}GG_-4OAe*%ym5ow|f1hByT?f3XD6V7IQ-$d`undB|{6dtW2;4~V3?SlcgdXSSToGtzc6>qM=<?(((j6G;D6+P4;*ngfz8nTphx0yMtf7DTgCpw$7J{X|#;UJ^iCGaB+*y}UGAF$nL4_lsNU9+B<!IH@EPHgdN#ruRY`5=3b}U9lqWN0$lq%hMRISprF{Kt0X?$3#sN?0qMxAp0apSsJ;paAZ1|C$DuS2X$q)!ejR~+9onq(>}NRFbQb*)FAv~-EO7)yAVqz<+DI=hYfs+i=%LT`Zr2t(GUM(oyy%!0<w`LSDa0(3f11J*WVnen>iapo@jef-~>E<JY1Qm^E<`#(K!EPCv-mJe!zA2<sK&U1=<{JaW{RdOCAg+lE^li}BCSZ+!=y``5rxyP4Ea;XpBOFnYBX0dO8{G}IW{<w-Y>>We3g~aZI7UDI=Kjjcdb2&KN%7TQ*3CnITan?{(;1VP+LMZ$q#gtmoQR9xpjeOyb=+mslo*YtoXP=3yx5~=EX|ufxU{hPVDHp}#+c(?T(q?l?5nu&KK}Xa0hXEz@W`|ncS7<pHP@lb?d!Lk%Hg}(Fb<s{HZqGMNhA-lXz0W)-ULUWGr?%f>Y78Ant!-@!MEB);_MuFLw{^J(5c=aKWqd4jKJ+by17lO>efsqQ903Q~91xS{2E+D(L$j>}0B^b2FkaEb))En(>99PSHz$(33p3@G_A1OiG{W^=QCzE`?bSaS0X;!(sNA!7f>p!wAM8}D`6ne)0Pz+XGi_$<>t`?YGVE*4Xi`B)+KbLub>AYPb`;x%2P^-cXC(CM!F8(Bm7GSIrfie4;U8lpbbPl!d#gnYSUe)CgaBE~(Sq%WK<qBcE?e!S{XZMKr{609{K+Iu(EDf+F**`ENT=qtO-Lt#fd4~itg+SlWu{?CVm#d;9d#f9Wm7>($YL79Fg!b`2{MUQn2axShv(Fn@pDsLVc-29^@z}o8OamZ+qnh3^1)&(Ef+rlX@E(eEXC~t1Yfd9wpu}qRSRFMyVHS?b<exJs*cht^|t@coVd6{nqh9=UKgWprpK)Y+79hk<<!tVkb^Znb-TXiBvh6`qU%~}F)!w*%c!P>;6I+EA<Oer_^FmRQ2ggmAPc-C!-<YMp(i*JY#cKsC!S~@><L(s!LUlOjcPnX1Ud#bXcI6aRek>z5Ou9m&fxKJaiJOdW6Z{u<_v#Kkzxo3ccKWrL=$Sax9Ubg`8^Fa{R)Y<R#=WSyBRm8jRLn|CG>IrN-2%$FS93{r7p#T&b?8BV*i3ES|tiIiM*lqZf%{v%LZ#G)6SJ22oxIG^3qaE;JmnOD!&0toIC<WuU94vdF~j)fU(gv7kxPx@z<5OT_Ue3=wyP5#}tlhacX3Z=9hOnsOv#gneStC9-D4sK!~VAw&&R$a<00jkY7AXV-&52TLNJTAJDszbcf4=lgI-up;;S;AEJ<5URV#d+qq?=KcNTNknI*BQ^dW1Lc_!q(T(H?u&n<iCto})iovi#T&3B>KAyy(@H(X#DVNVYaT5^oHAA3=ln_E*=|RYMb~QxaH$>J+c$wyOr$jvBAOwLMVDS1`iI6YI?n6)#My}2uep%7XJSYAW@&tQ?Kyz0j)MS>vcWs>1+aSie3?$<gd2uJzQJy?N?1z?~#HmPP%&nRS4<k3V(~vL1gE*_pNtU^qP?WLe!AOQ<w2r8)8kPPr5B7+LV=N?Au)z~djUDCy->QtP`wTYHrfOPBC|Z%DjY~T1Ohqtd?)S5GgoueqBhLx1U=cjCiSfdFbT)|@A^ivc+jy@AOEz;%%~lXu2yRuxM^d<qd_`C5Ya?j9BI~yW`w_J{R<`)%r^G<0&LOdivboS`mq=OiOevv4*F~;8Q%-4IA%l@aMxtx73L1@uPM~FW@7W`<VY#jW$GKl~xl%+>R{2csBR}cM2x1AVP@4&KDcvFjm6yl9Zs0D#E<m)Bpp_18{wQEQpaSP8l<>phUCE4rV$cxr8}m<?nBzy|Q#=GF9bFeIk%z3nquCh{z6e72VtQu8XtOl_Z;gxAD+bijUtf2`UI$<0Tzap=2p!@c(3#!b3XV!!c+?o9pmmsgr~hY`RYFO4#G+59j(=$JGaqIX2{16_uxA$)y$-TR@l&z&YexHhr*S*e=J9{N=3s69dWPr~PhKp)+Iy-&*Oyv=Tn1&uQTXZ_xKQej8b3FJVdl0jjr!@nskY$!#ZvQFIiNy2wEdYhhRno<V)??nS2WD0o#36v2^(*Gt&ka_{X`zV+$JaQU@=ceW{NcXIaCO<sQ=n(@qph;dADPQZGEya=l%eMM*z+sD70+um)7VBS#`f{`Yz;6OC9kr<4I`ES<0jc7)_ym=#b+P(ncwl{-&ETJm@o{unyQiak=r-CzY(^Y_G9<z#mfk@5UZfi9R%T4iHB=+lyboF9VE>BviA!0Wz)ZX>nWw?yEa^$?_#~j>W{`@XT+|$!o)mwh{lBe!9Vbo<h2)wVz<4KEx{X`WTX<Fr!u+vXFJ<Y<p5?5*?N75{jU<@({ML6xIRFMZAX=vOB=Uoc}RN(;~zricpIywG=E`!2w{Einp*5k0%!)3D<Ilr{V!4FcTfJYN3F`tPh2MBQIa~$N$=yyUe^!87hi9>~B*&!z2=FA=_V5bXcpF{cL-Cn{h|blaW#${=-?%ut%fiM{1n%f}8`=Lu<?qPtHA=8HPh8kocI%%pl1aK_L>-hT*o#&&>JJ7S=*ZR^=3EL3Pr4{1OEttvg>+g;TQ1L5L>JQx2*$K1lx>#jBD<Tv;!=n3*2@*bp*|w^uz@5)fLl%ZcD6JJpqcNvCjG7h~j8G+BcDiz{a{1~s*Ixvj&Mur2^5AV8gHngTl;vI6k(<G%B+g8nTk$=I6v0|Vj-V(lE!d+^r6q59F_$DlDk{U6E(m)f2?@UlAdusuT|EITm9f=s^`0nvMty3&GFHz+B3kk(=P@^@1;jExg0St3tqQ6Z>2$Y%^(w;p63Bxbier_94kyq{UN%9K$k%f8;*EVXBu##oh^svwoah*hUfb)Aqx5=hDLjFRWmq3m3J*oN|$)YFaj`L&&K;ivzP%!qSMOBL(8Pn*R;F~jg2V<Ww?6a^!Q1(8B101@Z6Ye)sKWM>$D1LCRTX^IPlX>TZS@_!6UVk-ih(kR9XLC-2aC7hak6R5_3FIP)Fe65_Al!~YkNNYWNz?{+~1e+5^d22TDYIJE#mUJ0iMo)sO^bEoVBUh#r$s`KsCpP6mi|U*MqkF-|c<6^mg+c<Rp|@z|KVA#K*$CLU+d?a?TA3c))E^kPVDCN;cPs`zbIo4I^<fY-Uw_p*xrw0DSSxK;@l`NG!Bc2B%6kc1WWZd*Kru%SexVnRmGEgZJ4o;TDug_<?g`_ZA?q=d!Di-_K{l*+DL=e%$!S%+@2A=^_=F&D8oWcGpKP@sEbYqSFt=~GtBqcmZmF%+-d1uYuj2U{CON)>YeVLS0+iwF*SM;+_*kF?TL!DU2f%EywwDSX?4$;DhU=9z?$5q(1D3xvfg$l2F^J2EjHxbH{Gpi^N_K&7wN7>o`78pWQ4@jgn9~9dkwpOUQ#B#(l7(Psf=@n7;MRIIXX02%X|I7Tyl92Qz{dl0>$2*29Z|;L%s{K42bg$IByf#M`ad9$KOzK|*N%^k;n{cmC^D!$lv1f0Q111)4>9DrMyl?=q3{N8rS^E$^w0-jO1DzFz}%K)&`Tp#Tp$jRCg9Hru_?jx`Iw@M9&i)pQ0hs#)3k{Ll_i}g4b`Al>wVE?(o1$)IViO1c44MnBV2lT3sWV@H^dmn4A%9++IT8OX8gB8|8yzOY*J;A3{m{#6{)OiU}S4CrFGkBK0(HE8W|M%#aj4Nj&MS&W}#V7N=wF|`Wos$B$6t$0wbF;1&qklrWrUS^2gWDz@M5R6J?A-vA7K-Z3{Ob7Xt0o;O<$Qj0IZMG&0Jlc`0$`0C?rm>eG}aWm*Q&=8QNa*;w!B3I2mN*e@_9xZJGvC&A%<gCnG9FK`JiOnaqn3g;Kl(o9w#;L%=4FX_v`*AlEZkD3}81?=BHU<$PCkK3YImjuzQpx(NY*YtSWcodEC6I(@eGPnfT!kG3i8qvXmfw(T=Yb1qKs5No?0>%pJiwj#Q&Idaw2QeTOoUlY}h^TZWIVE|XU9}W%@aRBXid?sG3@vbp0D^&;Y-EW~yHqt(e!PU&5l3xIfDS@xBaME;`ZpyO*OE3Rs)nnRs)UvEd<F!56W9#6kgK-=Q3plr!^kYD)`OnwA@`GeD8DHT=72hMc!ZrZd&2_@&lANdCIq9r3j(Gw5_T%MhCA&GTA#-yJbyu=GirCCLG#85KH4PE&f$j^3qz0r@0~Fbrj6Zr=*OEL-2)73*eF|a=ds|b)lQpfKt~b$LBl-)fqcZ#Tq!Ci8TU2`ufyezx%v)f(Z}Zm*BpkkTsbDgxAwO98(q>ZfGF}C%a~iAin+;q$_kOZ>F_|zBn-j0&CL@jT)m9ZH6zRmKxQH^lS_nG<wg%JRT%(l><5NLypGJQo7Q<N79QbFB<0w&N71x4I<q#?9|Yg#M^k$%#ZKT?6zpp^n9Cmu+!D&xd}QsfJ8_eysA%@3Sio-7`uM}gJiwlDKj1}>mV%2un7TOU*(s<J`A`8J2I>_M?lGc4=o*kJWVJDK708vFm&HYj(?Cr@k<-i)f-qD#V{S8}QsoMO`3-NH7A2>|W`lf6;G7ju2{uK<^=2cMEn1@Q<QKj})<;eXC?=VZv+)?TxtB0KAyW}Vj_7faUAWo|f)!UlT7cyC{tPDUS)Yj|S~f$eEIT1nmyA%>V8<=SQ(N6#@y*R%ActpY*aD`YdTR!s6u`+SoY6bsaa)7t#kFT))9Lyd6Q%cxh)|)^SjFy!h?7lyvY=P@(P|~InsbIP+g0#U<H={7+ien|j*F75G9~cBWd*@+(qT}mXX6X{D-g^MP~1$9U#rtbK}^%)*jf`CQ*oRj8F2kBJa*I?6zueJBZXb;4!spqC_d5#_Yxr0OMr^I>I#Jo^uOBs9?dv=!S;R~>ASI9CQwf3C*2#Q<1w7RHQ}|el-IbLi#_>V!#+zr;os#dtN;dEBu521U#iK!ZkG}8)(E;9O%zNdH1Xv5@5G3|Q>gQWzkAO^=WZz1n7S$HRQj@%x9n03-Y(J5wh3i{Uijf?yoqklun}QtYnxdMh{Tz6Ek6fH+2m7GYEQ-k6mJz0!Q~_L6Fa7*OH4)B7?0wlLW*4nc~(`YMzJvvrrWt^O(7{~2o#1B2fncyIytiLvb<MJt_1Jc25iwYJ`PQ}VGuJV4pCCMMpBB7K?$+yFePV=_m}dqf+m}~%22r_*+@sI>Z!Jpk2t6p8RMtwH54TNVbhVf_v^T7U%}WBIs+g)Kkq(Z8me$+56#4^MeU2ro{I`r=|Y(@<92b|T0~2H@w;(P>Bb@qC=69?c(p}WXG{YPq8B%gkU{}w!=Q|_c0>{&xlhVfbAJIntj8L<4gxQjdRCf48>45YMlc)8T<);@YCp3rCF(KWIC+F;X7&)d+-<&$ABt<>TPhobt6Y=VZlf1pEbm^JZ3knKVY2PrB6+ck5Sg3vzboaHLmK8OKKu_WVJ(K}!A%`PXcDTuSZj{#7m<fNSeSfolYE;k4te~7GUAdtl<-&yy)BJgAcQx4znr}J4pECje}keKHk>plKv)QKL)i~!LD($dW8p*aQM;Ae#gS7^tdj@W>sTpV^N6Y|dAz1c&Kginm=XjL8Pa<zeTe|(6b-g({NQuJK0fUl6+XgqaogXZEJb0QJ*F05E{mHq=JE92Ao;i`javeY96^sE0dd&+GYBmaF8hh&2MIC+Ymu+Ppoumh=e#t^U``A(`MM05o^B-m<~Z>mptO9J->M_9JZ)dw=Ca&v{^zd9stFoDMT|Va6=$Dt>D8nSd{US7Iq)=Tv&TTuf$-I(C;jpK|BEJc>B>ja2pCFYB{asr!~nb-{16e>O35q58fxtDm)xQs+p4nkyZMy8wmmb5J9l$oaa;y&@(Lmt5MRc08^W)f%7EIPZsO5MnfCwKD80JzQS5*VY|bpB{qUJ6bR~)i)I!MJA|gKN^HfcAE0bWd`3!ULGq95h;48@&Sr5QYS`KGtCE7Ss_D|gY|IIak8btgvUs{g3QaN-gx;fy!M6Ky}`e(4*ZPIAGXqmy(g0KSfUy^=W2dUAmQH)*Q0JDA(a`*DNRJoUhk=Ag!jP1(iH$mMmtJ=~9dq-!#s*Xd35=m-Zm>ML?OB1hi>?mh~)xK;UxQY|cSqQ!7w2ld4dk^F45w1L}2GhY9_lRGJ<dwA1CPN@&Y$V&YvGz0w#Qgwv?Uyp}c6AifScAvJ%USDs%;U|^!ynAzJw8RC&SAO5_I>+e-9@&RR?^rR0pE~JWJ@NW3XA}a0EYl6HTLo`{6bB_;&7kkw{>Dh;&vcT`{gj@gcV8YY!bn7RUVOz<3h^turT-I(Ba-gU_C;Mb4t<6y5613$S1xwlczZcAXh3Mq1`rO5qC;`n5Z$_?opN`YA0&<biy0+2zDGeir*f6-1jh1+B_YOMj<EWP^3FGi}oG?HP92O9M*ex9jCe7>CFocSVqbQSdD;?kjo$hq{uQ8`3nvV9*z{C#D^*VtYsN1McjS;FEy;|aJ@wMA9|}1(n2n(>5E{OJq>Q|25XMn8O5_m^hTi!b`@`W>mWSqoy^T_U#`JEC@@%Wn~2+%#`{)suwM{1>yE`+Y&M*8b~Hf>s?nXclgg;^<`a~I!R3<|0dKIS1|4C)q3d+lUvaiRllHr<0Oe}>o~_nFNF(Uze)@S;DMzoEEl5bT=M&a~;{Lj=A=sNp@g7_O?CpQ{_THP>^sy9UKud%RawY#Pv9c`7?;wd8B?_hqk_Yx)8>bK5{?uuBTWRftVO^~6N`>L*tDpX7=V=9Qz{RYKji>bAbX{3SqC~QFq*w?VJNEq2G)=NM?L1G>Jx>?6Xp0~&=4WYwlrFykCKawq4Y(z6zUpEj$ksCLA6uEIR*zwS(@($Qp;US>k?E^$n&hw7#OSr`t802M$O{z7G_iw^$W|-GK(DEH0+>Kbkhu3+7|PZ3URHML9m2HEHN3f>8(ip#?>DpFH{2~(Q)|JO0gG*{l=|#!Kp%5J5WoNtnNTDU$77)+Nfbr;0UzH$(QLGyU$hiOhVTqJU`F6d2bnl+_LS~F#$Oe+ll@w})EDMOR9Gydu6)}^n_Xp4u6jE{uh*|jZSeexPyany3-$UTi8cNEN_Ho9{}I^Ibr7^D^zs;S)4QSPoZ0{w?IUJD4Bh8MTQ2<hB!`Q-O!~HBI@kt`E^7EFv~3MFoEq_fh#H(kEer{9+A^N>6oNd#8L?vcTsTZ+xY9o@ptRugWq|tO@A|XlK7ByGxj-bX;73S}HhVu`zkDtC#2iQ{J@S=3UgrW81fL%u3T6WU<7%$7a@`8!YV_lMfD9h+d*8Wd=%w!+wBMoX+K5MF-~G<V*#j31x6&WCMEAlz?`>&+FfSJ3TM&nTo$=VfdBX+J@shK;dM>&J$llfZG(v5oJVMgQg~r$nEBYF)d+U-gUjd;aCM;$j_*Gm@sjo8ZJ2&kMT{Nn3<Qa#(1==4)RGtf<b`ZzO&|Qgoj5v1z1dLep^FP)bGw^vhLL-gb$-rI}oRHG0lcyYr$sCS=A7Jss1(-XrluogOIKy6DTcak%OdFV`CIq!}CV7xUFfkkn;CFQW-sw(;VSKS2ealQaI&&I5iL~RDhefx2ko>vm$8O_72AJ%bnu(}k&mb>y@#<NC;=0FAF29%f`%!5H=Gx^!S#1#$4lZ*{qL=>n<G4logQa$k#WwB{JDgDU2W?0-8dtZS=8KvuzJMKJ?B82P5)bV3CybIOSaO>p9=Dl|7L#IWXr5tT8qg#Hy1hRQBHnGFB9#`P+3-*uaL*TM-5L@z%=#JlaZEp%9?1pXw>zHe3E-%6*MQ?y)Ec1J+}jANG*L>^^}kL-0a<eyMh7~X&Nw`gpal}nd%0Zyr{{K9Ov~$(GD$FYj81cCgTm7Cn$%Ni)#RpFnMugf`SfNbn`Z<6NkSWVA#8Zm2i}E%G`rOFiV0#J2Ui_))vt+nAvcoKOW+{82o^h^3t*O~GN!NB$F~IwZ<v-|B};w;srZM*%mW@=Rf12XM`-hFg-{3yCXD&lfwC^hO_%r{ZoYWh<;o{3jhaqSiH`F?fZ2rqTpuxM_`ps1e?IW!kz6W5wxNxzsYW~{E)UMvDo|KU{}35+(428=r*ah17S0C3)<oN_>=Mue{{M$O3eXbkZX1UqQ3u?iziL$V#H45|e{cabN~r{T(hVw-eIno0<#&d8!-Xtv`Fln<xk^s5O^d>p#1}}sC+&ZyOu2uRUnLsgF_KscfT(OXgG0!pb;(Y7#**B|oA9D=2NN^V>`r5t4&{+!Bwqa1MY^1C4fPg11jUw!KP*`kz2RD<TA78?g7LlVp6K}nh1d9wK?21fJ0JBbH<BKsn}(LTGa5i96KJbyOUoDA+mv(VSY$x*Zm&gUVvqdaEn^YmSL$t52~+>NrgW}yP9+eotq@YVSiV2sTU1eK6`trnTV=1-8-`eiphk77%01%dRQr-UZO-d=WR|RRp83RW1KJCOw<b%ux-v$W$?&G`8{7l6if(eSqjMTg4(hTCTpaHOdxC&xmB%Q(--x%s0|5~z_t`Uq@5NjL38o;>cc1spt5nu^C)T0sWxNrwXP2yyYyt1NQ8;ofEOaZ6&dN(V-Q16b|5$0JZiI%RYB5?wjw3I`Z{)zy3?eL0t@|h{1|EKx_g>W@FSDpw)Vj=One!{cUeE(p2qj`xMZ^N5XTIYuAfE_Jx8bu%R?zfFVkRn%kSTagp+e%}Gyry{4=6{g7J>poBq*Oh1n~VVJzZJL8|tEnbI2G8T-<0vP+lReqa93}vcn_D(Hz7Vy$_V^*$Q^^??5#3By-EKhvWF8p4J80>zl+8WwkBeOa(Tn`ut2kHkiBtI*X1TI}RO{q+haTvww?a=u>cFJ8pq6?%=f&QXN_Qd75&Xu%p=P5otsXPhG}$8njV<YC#x?wN~s8ZgS>3FW0sJM?Qn+6()EIU%V1x`pO6c3WlXAiKGrn2K&Xz6-ig?rz|4eG*C6#R{~81%=7O5$`Y^b&t5iWv{`hY`#dRX;~{I!Fz2?kIfUz^E=mui7w%Y6eqUVzd6YXv`;afyY_A>b37+zMxwm2Y)0uk>nhqv7#<VzMaKN9P4tU6fcl~2=vI2dif0bwP8G&9H*r?Rbr{Hs&#gz+aEH6hEG12ANd@>U3hL)PZOjrWKc-A|wRv-Ls8=|d4?|=zK$Z5)dVgqTEiI3Z*Ou|F$cjmx*A5_94TEXCMP8ZKrqx`s;MvnPaC`1XPN>ZXS5&FIgVKiwLBn>F)377^61hP4>CN%DsB8>xzB$1lb34xeT$*BoPGyx+Hxda<Qv-7j+kP|9Uza4mdkZai|@AG9fpsoGQp%%^Jj)HYUHd56zj)9t)0}P#n0OZ0ic(Qm=GkA&VRZJg|s*Hij$MhSN)LY!mzu$L5@RTRQnk6>8k03oR%YE^W*hM@oA@h|5`)J(88~%zcs8rT01FiS@*85<emQEeE5@Vf)YVi=P=l+l3mWj=Se>WbP&_pRaYlp_f<lWP-b)aFbEpW^h11Uk|L;S$IVt*1F$G<@UVqU<Us35`(O%V<?gAl>ZW}V$Naf};WhGp{vo^YcRL5*c!2qQ%>`;Ne{l(Bow(~0+E4nQPt@fb>Ec9TCOYRMKo^ne~zuk}J*JRQ$9y|r)4QV-V-5oF~2GJ#@<1A`YCH2zZu4d0)W6Jc9Cts*C4)-aKAQ&ht5x^?7=b2TgX#h4G&_Ax+4?Rj<s2!}9Y-LT<|9{&q#r~8>Nv|p28{|}(uusb{m0tKyJ1dFwGxz%ZV2epVASRAmLqRjrEN6B=u^b>Rs6&45??RTcAN_;QIGA|o@YdU?gi6+y>@9d1HYULF&&5NSMjxvOB2KOOm47^4wE*{S*8=-+!YTEE1*cik#?u&TYy*5}?3DQ#!Lt64eYA)@3oJVmi!H*g};ajIG-hd3kd4wqa?Wf)_2x#;Jl7aK-N3dnU6yQ<D5h&Pv42X<Mc6<<$dPOF+Mkk^6F05@0ZYhthSDVtvp_82$Iih%S5*h1CCyN~aHbU2QXkFB$dyobQlg@9+DK1UCkqi`Y$;^tOKlniM^ic=_0kjLZ`Y-Tm?g<KiTlnfR<;8KT*AFIc!fCORdtt<W3xYI-{%H8d^Qr0AV3I{ioZJSjmpOu?sJwp$GL#EgUAWK#_875^bMUbJ=S>|KMk;CGLH#VO*3bf37AD7zuOicwqT-SS21(JH;XaRHXvpv0nu<~s)WG}sC2fifq-Pb#PW@ThDBTc-+E&FbTrMW;IyspZqMzp)MC9u~vJ^m>z*Du|5k@M7!+86R73jnBUJX#=v!6<I9K}F-9v|)E)r>^aC!k&zzrG&L+Lpf{cGb53UT*uqDE4dM@1iuT#BWx(@%4<<4SYiedrM$?KcZG9X-gJxTTca#W-s|$Q{|1w)oKjh$dC%6b9rR-D;`vh!UpwuA^KKCSc@EcE0{9R+Y}#%nexLwyja{Exs8?11;M%4nEX_39^0;@GE`=*MGRkA2kCM{9fhpYGBsAzW>1X*RC`#)BxBjLhFfg<EG3ydA#tT7m?zj<OkuUrFoqM%pwDWiE3x7po~?Dit9n6&@x4LgV{3*_)w*z46YG+@;V?tv&25mj8M^+(u=PVcxUYQetdcbXS_l$k;ty(Qtjs$gtlYt<0DOX`J*{bb=7k^Y%$cyHk1I(>9(7DoDV~0IzH^f*c9<Wt&h}v$9DYMB8C}_OD}&tj*8Limrhj}_vDfGYLfyx<HqM;iBpWrVBB?|*Nk$g(s2Qz>qhh>LR&-gbe_A-Q9t(v}V%_Vq3(M!2j{OWH4qcRXtO@&q2(O9Ukp{hiaC4ITRdPF`!R0=xiuSf$$Z?9QLgQkK5~C92@bb}gl{c1+RBYg1_lsKTdSj5?Jn68{Ny~sUzZSBr0rE`B$R8Ge6<iRP-X=@1?d<Z9s4uU&8c&m)&G4xJmwMsx=}>%$IWrTf!t*G%982`L3<(+x8Y_8|tI^>+19S6(DMtik-m<@fW12&mGh_~*PZ_;R*q`KE+GuWDm+$`dY|RrV08LG$NA7Qm9_B<e_1!aRB?^&aU^>B;H2;FZz+K*=2=Zz9%w~&1cYtJ41t1k+{JY~F{N<65IMc$OQu6tZ%S(Fc3VY#pRLd%&uxp_!*_E$%QMzOJW%oYi;Zs(=BxtD{e0j1$ZBYBo&pjyb)Wl^c!<f^ezN|Npig2?f*Q9`z^LrP=EY`N~D}6uou~NNW%a{mf-_2=0Q{62Qx<N^|L8A}YT+*V$K`Kk}gS_ua*ixA^Er<?>IQ@V(2==6BE5jbokVV|>F&5YyQU@|14Oj|KanVguUfpfVm{dzS$nME)8X5@L1NBXIA4en+hDCHBLqt3v7w9Z-2h6E43G=dF0qrFO(k~zl)|BQcu!Sf3Uw)mI@&8Km9=wEDQ8YjEHSI&n)qq_{K}e}|NtC?qS70bql%{U+w|Bd)6z(CJpEn#f?^C9{2hbJgKs#}g$^%QiC%B3@X4g1%JK*_F?~S{OU&-Cq*Y94l9X?9_?K)~auwvJHX8AB!ds<%gb(|OLx*Yy=8`nCN+=x%iI{LQ~K64f-Wtr5KeLzSDZ|3+A;o+B!QS(K+m9|+YkHNd6mWLo?X?8a@mS2Fwq~Vh=_=>;JhIa&d&_tgsYvZ0y;=@)m@pBZ9D?qkXwKx5y$;Twm*oB@nMW{3|{bPuky}BaNG7aVL_6qdBf??5}Vwf_RbeWYFgce*7DT=^0Ryj&Yaf@49rr$VJJMfg&UbAkAe+J^81wag2P{+grWP1$O(|CDZ1*1Q+LkajN5Hyc|<V<mzoZukE-D{~XHE3BHoly*BfPg?m2C7#{z-799kgZ8`<hlN=qtK1AE!4CNcydE3EhN=M;zgH$dbg}*nT_UH6cKt*zy|@<O+w|jOgXIIQ*UlQ<e<CDP`LM*mhVN0WhK}DJ++OyBr`)<&?JrKJZQpCh9gndador6Y&+cgfe)Iqy!t9P$&QGN9ey3BuQKd-VC2Qz0-pOx$vU!s!fCbVB3M}BJ&eyGTne@CO*LLQch#HIx?wm)M4^Gnf#KDRbk@S)T0^rH$&nhxJJ>mmFnml107L<;x~T~5;mS^V-N6pEk&K;jXpL^JG&+e`C1_B~WCz37Nd(QjL(@^8IM`DVNU7dqV#rKRpN56W=|ks$hU3p`n|EdU0^yuL;QV~B9<G4_AnKEVhagG3>8q*Q!ikHjLdL7m&IPHsX!U#JuUplyu+*~WN{&G>NwiI(gH!ryA*_*#*g~^>ErfX7TgbdVF0@kIt&QWLa=r8_Yv-_#rE8a(Ziu-j%L@8rT8MSUW(G9VxY6!JRKXq8P8mA$L8O-yzbB_aKf4hG_uZUcBFI`oS{EdCUs6wJNOZvSerU2m;|j_srpS`&pV3l0&v+czQ5P0S-NO8%#1O%_GsO!<CvZVHO*v(wGvG_|^9CFW)?;AclZFWx@)Dr?alxYiG%`&C2S*n{DUhJbMJY%8*5NCY3q?Sn#dkGTrdqdJRqJio15v%w@IbZG>y&gHLJV<ce5{}S6HjoJZfvmFP~sv_gRG9HZs8Ik*vR~ZzvELJ9PbM!DX<l0&HP11_Kx2?mr@cHLBY-$Ja@WW{fu-~-yspKiA#NjeZ>JqLrI!iE=~a5DP!|BrSrSZh6rsUeW>@K(};fFhSR@)a;monCvy_iwJ_6}Z`OM>HhnGGM^T_|$Aob~zfj!NAR3&@E>m6r$wou8@~YNL$yYKm0gId99DUbqHs$8f1+!2ax<<amw5f9OUBOX`Xo^?OrwS`CVh6qYYx^(~%7Q~W4IaM*2D}#A##ZGbs<&gC+N@rZVf8c%N=ECaWP!L#C7`gd??M4Q&G-NpBN32xOxHN)cf{a(7~Ew`=inDyFry)a7|V*(P`GHYH<PKr*5{qQO*R}sF!BV-OZ|c#4C}yGdWI!+B0a7kNI-}3&C`4ndSzd_U!-LbWU$ld)x02tgbhDG-C>?vptL^-J)GdT2IWv&PSTa%pRbF1%nyOLk&T9$l>yk`ibid?_m_bXE2X}WiCL7{LYE_2b&;cU8gLz&{6#}cZuim(v7elOyu6G%4BeAKPy-O_h!~R%RLb{-E$|TxP}`1wo!_B%v=VF^cX>FPtr0s5yT3`tjI@id%s{ZR;J;K1e~=isBCVk?)b$E}(}=sf8TxJV4Td<w%_k}qoe!ru0qMt3A>x(1-ZGuRO+Hwwg|ZygumKkZ5*)AV@^j*$G@K0U86MsnW~k%@XGwt?y2=01wI5;AyLvFGY^WXR1y+5g=&~dSlWQ3+Ef8!P38yhOhO_$t&YngmBcA6N%3F$EsA(8+gzheFi5hlVVMYAnGZgOH!7{?VB*#ILcht;`c$LvBOseVE7Wn=J|9y3-C4{zGe+O#-!&GSX8m3VFRS;&-Fu5Kc7hsWtw27WMNBLJ=-&R`TlO}IN4J9jmJLk>i8q$m=G+B^R-j&E==6!jW_a!h*cL<nRJ?5J9W(jA6suZA6WHsi*nTWTc4~;M9B#UKA;sX$4%K;<>qMb=-1=Oa3hujC3%4Zi!N5NGf^n#3(NpSstngSuEvA}#`|5zQo1}c?-lr0)WtWJeJrQu@mmC;wpdq6i8Mx9-uk;lPg!z<cW*KO^k-!#;djdIG*<Quh?42ikvbYYKpoe4kZezy4ctPj8VN5P3CD*afO{_a|QtIDk{mVX@uPU3)91U>mQCgA$I`T2ZxRYh!AWg$1re`-ZZj3`za-(+54>E0NvS9vQ@;zn>F%Ltno%Bh={WeV-Yt%f#ieH6KS##>2iJO3A&`o$&1A3C3sA#mhSP|QVgWvtAYCyeu0>bOQ#lyM~}o;px<gf;4%9Qgt3<g1i51G7Wc8{w(giTuZDEoFmTb6|-XJed(054odLYwf$NB33lU2pWQZ+59Y=x9)5LQBYFB0$L9|&%~ZO=wMS%10I7Mm8_ruqBoUC@~R)Pm6$mRSwD!x(WvW3@L0*J0z4~a0<r7HV?z*iMkh^~iK8uyInOuJ-!&-z2A;d<^B}@@ZcqvKR&$;B>rKUb<A+O?gcd~1D^3g)4<6N}1c(FgCKXcNvv@!s^KngEVEyO|QUU-;hcW#;|L;I)hzdE!i=(QdqYCHsK@V!zU9KZou!|^I8J!IFhQ-nW#f>eB=%Xb1oqO*3yXE@%BZu~u>n^?#xVOwL^yUIC`-Yn|57g=C&D9IT4ggJYrF`o`=}vm3*jHD>u^%B)x!(?xCnxMf9X^EU)bpZKvzRrf^<9w2J)BfNNH&={Y+U*W9Y54BkfjxSF>U`hZ^X_C3bM;r`Chjx;rClD-{1}!N(xkP?nM&>A?YNY-^Nr<qhF}m)5*z@x5gTu-=mS)s|hU0{_q$Zvm;t~NWQkaSj4aPAtdMcB<zz((HT@A&r<AU&7QI-1|3CkN%3gLG5U}ennk-m&b>9u<b05B0J*Qm`f->2px4>f7dy@sF;*ZuMcuOCurRt%5^_}FhYSZwXPwO>xvAj8&$QTsqB*gj+AgIp<rM5)j%Fq9_}vGf6(}dG8z9Su2n9_yS_6{$33ywJ0jJncw*)jDidL9zWF!_uA&j(W#k-OQqUF=PW8^i9MuH$Kbp)+($gyhlCW2X0!uCKl27=F&xms5XwnH=4C#|(wq*}0Z55==!{kT4~y8H#S-(1c4hCZmv*4ku0xOyacPgb(8|NGe6!ArJ#ym-m_1et~Y_Jq+@MmbVRuj;lM1UWILI+HQCfIbu?t7g*ySv27!8g{&9hK<T5?GwrthU&h*#V_7cNQW@cnfUckDUo2xM<Y+jI4QR_GpDZB)@EEOeWG~cQ1i2QNq~g(zPgZ;Yh$fLlFeOMDt@oZ0Wlg2Hp0bk(@<u@$|3haJv~OT5;j+A<jW#<=fkNCfmvqU8x%v&91Uu8tk!15Yx9vj!KFoP0=|idnW<K13X{*M5I-?Zw!tk0`<-k7!Q5^7NSVLyBpCS*wM=WvtPG}k>T(0G31u*)I1wC2r$*3CCe03?)Jl?fGQtsd8_1@Ar5HW>g=jp`8X&Mtu3Ris*-`}$J2&URM4BP_hTroMXdtkT0GiN3HD#MX$)PnS;ZIJaiMZ%kx2hdU`T@a-i1|4esd7cwQ;(cPY*B+(E|in&&QzUT`t*W4p3@v>2!WQ6Izm{E7X`oR1eBC@l!X31tH<6Mun?1phK%PD*RQB9qL4b-{SM5Z%|$8NG6h%3HsS`MAouYJ(L}GJb9m*u*)Wp{=i@yu@t<nj<o*80X<&Dq8+<gTT>PWjq2e+SELuK86`(^sn+YF1KQ9kP(Pl66f>jXgf9Mcd@4)W#Zu?+znz@kC{cI=hbnf*{&}?_}9y7d=ODO+55Sh|;&UiW?e&~$1NfC**ER(}!r<uN>|1J1Q(TI0a;PX!>{1$ofuk0LyhgNCw&)q_OmN;o8Dsb4zqvGqiR>W+w>WsC44x*)}@qwg-PY=wWY48mY&V0bCO@-dKZ-Bah*q1bLLTNe@cAF^p6O_pvrI<9@&Yuz>nV@IpV6}WabHN<x;b1+2$qd&VPF=<mk+m}XVZ>DI!a|_fKRYp8FUK5TK4TFokzougr-Adv^Ht)!7I>TSI0RwI8}YtoVj3K^cN?=Uk}wl?QPjUL<mPBXbzjW-LUT{XlC?Ay8b}9QWTxJ<=UjBl^S_S-4_eR=g9C>5HE<5p|6}0yETo7y4^_k@oW0GDK3#DQqQ=cp@i<|vHB8}5Suvneow?>v@q%$}ouMrG9cgbs34cE}Q#RDB5VjfW;gKYop%?q+S7kd##U<Pl|6=#rC+(^fTDUPS*>J3~c0E9mHC*@U`h1;f8&^hIPFjQOt^wXliojX5yiYp`qN64e?@ORo=W2#oXwPl(xG*k)ZzDKh3R^~TODGp{mp}Ub5Up^|>%c-*3C_pyjAeFIEFJM(YR0<xbP@3cL0FEswm2uz0P?8J0$~Jv{Bt2P%ze4S6Js4^yPkYB94@`Ddo3>V8-FnIdrU1`^sI=06|rVSNVYXDHP0$$6-`0mH%hQRvq$!#z*RiJo->aP4#dh~x|IpH`1lZQMsX0=RtB8MPWp294M>ZqTY+Jz=f%tB70j$7aHQ0ua9j}Mm{{7)L>}hWt^*YwW+Sm!y1v9fNlkiHOB!5?L?le`7kX_VkuUyDUqL|pVzT6n8KYrTKLaI_jjp-k&}wHny`m|n*JswW;2d03eoMKAl9XS@6I|@3loz5jS|+TQ$69#e_=^NrXyCmEC~{T{5kZ)mw?(X5nwh-4GxemjL%B{Bpm~6QtmyGHFWT}D_l|uz!;7HzDdBRe&4FB@sY=gPrR6lZ-RRE<N1UK(6KvU3YbC?T#H6t*zKKl={adS~Yh!L*QcQ~+)YMcp5XZ19&8!UUv_{qxeTdv{1C4?sFumuFoPiJsjN{#xj^x}-cIc+RPxtYKTaCG8aAF%xK|P)4bpvU?PjbixVVRZ2$71NY5hQ0&52ds&kDTEnhnJR3FPX~N?#Zr-gMtX6D;y{PCpJ)UuQF2wr03sPV~t;Jt{6sCJP}jLe5HOe7&Ob=mCE=1hUHgQsdbBkQUAYj?5d9CiP<Hs5vP99;oy$HvOc|6<SVF|HK+)y14O^da-PjB(Umzry<mJVkFnY+P*Fqa|I-N@RL@%-j3gU3jaup)<0Xhl63Us+zb0V`qJn?CF$CHV$uLCVYKFKCm_UdG5a0*^z9*0f8)3*%$=5;hW3b2kVTyVB4Q9GL-Am0BOOJXP_Veuo$nNgmDfzOKP-9;yV1^moVS@wo0ssT|0x#W+vEjn2F<}x`r}c_zA(^kbSjZI>Qcep@0|^P(B#0tFeEY%22Ol=V`R%=bZFE*OsrOgIwldcX4U1YvSm!8=(4#-r&#8!b>_}tspIfqg&=<ZL!RMg6stayPd;I9*a3~bm{w{sOST7iZ(hwf|(ZR<zoV8NEQhE6tr0;mbb;|Q6d{jF3tIQ6}`fo2~UuuC4C0i`iEsrOz&-9mkKar=~lYt!0R}0|;I%}b;5a;`pVkrCk70w|(A1y!1=8vLcFPF<j!YJpS$<I-b$J1R|wZWYeLBq1_Sy(L-YAL3w7+Z^)E2nZQQhbK8O^B$);7FHCtT<;<ffeZ=?shbp%+AhNKm2(8ZV~DZghYtLVzVK|Ldw0bohYIadEeTe2qb)712y#daOi7>7Z^rbAs`q;kYEpv0P(<q9WaOh!Gi@@gBV@Q4n5cMxrXokj83Jygk+=+U5xWdM<<lfoleOg>Bsj67&LeQ;e0CNl<o7W!#Ly9pUy$(;z!u;;&hO@m;InW_>=y>DIx9nz9*GWQu*%1*VJE((%(6hlRlSCqzPNpjh&EXSZb1g$z~K*r7Y_#r)nlhXq}2_ofdV)Y?vPyG~fsk2t*Xg$g&oSQraRubwl#N2WyaI^AX}84?fAWMqnL_YgjZH_K=Y^3e{#ZY$!Bm)#p>2n{p9c73l6`T<R@O!n?)7A^Ec5gp}V!fBI%9ws$N&x^^K#K}uRHDQaPLP+O~-(NLIqJ{mB<B1EtQ2q5qS5SRdBg#2oTpB=h?1`!t^I1nL}O)`^dnkJs63$;c6;0V|`P#xyF^|KT<s=IXAkhVXXcD_e1FhRnGC{Td95rrt%sMZNorr0NEbPpS)5z3A;Yi$7_Q47eh*iBY?&WW$L?n&-9EfA%A%-;Q=a1!9%>J}4WIP^>6;Z~04jq6VA*8^Pn=&31u@Lj}DnP-6tOqiX|;i-eKGhP+NI6pe~Tzt|3BJk4#!XM15oQV632oFfGR(go;zajp`O00BL^D$TpXS?834%IjpQq`GkLQ7558c~_dbg2v=35<+H<#;4O$FoLdc^Rxsy)Fhxb(;iBuvx<*G_1ABgj3<BZZ7GT3hg(AD`f*>BC3@{RUCmZO`it_98Ex9_uzxjK$OtF#i_U`=MAFVhmNaXjGs}heCr5Vdr|oX;Xt%;DQ+k$c4<QEDZHRAE+B=MZ@U>=ZgdHV!jhpmK7Db)ulJ|q*H;iu*VXPMiV{-TqxrJ-;!k_KV1%wYb*4<J2QjG1EUId-24neT^SR?I$wb!=2K!SeiiV=89}4fqk;ezF1Cx1zn9lvM*OI<XIHPa0ISMg<AlHeAe-;CK(997GG}Ctc-3iYdF0g0N?iT&C?3F6UPWWfCHM_-u^eL}h%$x0diN$?v!2$ykEQBsFf0#NT>_{z!wPN<4gi$fgwBBxfih8SSm3Yp{A^2`FbdTZtHETlHE;trmmFbaWw12@Z`M+|(j-|GFx~jqsYIf<cCIs44EN9A6+sW|6ViU~a3UoE2s%M?F@L4RIWq~>sEMDil)4NmQSMqqmKDEvC!Og(VOc6VEDsaTBS-+SYBolk#W&Q^nmF<*C>oSRE@pRNet5!I|NgGES&JxbX!aTJ}zD>*+HM&UCFpLQZ1f)S_OX7ewwK92VKrm~stTw#LYYZ6%0!dVcmW6gB#F$ApIHzl6ls|6Di~aHQo6W*TIpf?UcR$%;nV{6q{g^99y|US==nM^)?4e_qpEm=xR2h&k5!EJ%KGL?;6!xO5h0{U5YL}2`3RX0M1W#Z=0wi(im9Mgyri+Z19fg0g>Eq_-BO#+e5;V^Bj!UCaa9J#rS}7Gc%@XY^v(G`E>vCmWDs}l?(z7C~qnnrL!I~i-(gpFpU(~Po?x*!mz2A`$eR}m!@PuBa-Ga_NSy`$dLLDpUJ&ord_b2WW?8&SIXEGa}S}kNM##UNqL6)bYt_yprE2DDp1k>Rk-{^xr+K~DBeY&R~BXB-mq-p&49-K|%``J(7gU*RXAhBU%kJ%D}J;;O2$tE2h?)&9?*qr@n#Qnji?8j`1$tPia`Lo4_IQR}aU^Id~qLlx1#`f3^!pP&f2<iOj^y7of*zO_@k75rrc5L|`Uqd+mefv8+HYwzRJv`)f1Z()7%AZdo@Bu=oYcsm&-mbgbL)a$vh}e8|1kwnBFI&1tA#zF#K7`QYw+O*zf46?$($N?n(BVNT<}Mq)cEBcN_R}}vKZxt*&%ya#dmO^*XFhlBzG95I_Hfu#;0JUV?0UJ7!LY~W3xR3?4oP*|{i!dPzJU$%hMA*Hghi5C;wo+Ige|4sU8-*CJ~un+$xScH+DlSY^sbg_ju#x7bh^dMDc*(uvbpOuNijv)VJ-Yi<!X_1CXgPaanN{aT7#xa4}8Vfn7}r{2GgK62`E$PR;pTlQCG!WuAOwM*D6#sp)`TSiFz%{aruXu_|)crLA2Zt1EaF`y;hKfvR^g4^Y)vlxG1kqRBW^){JLf|7PDqxPoE|UTPS7=UJDClnwFZ{0UCBU6MNi=YOz%KZsgj<pN0>^=fk_)yc3lQ5OzAvtBvK@Ytw*v*BE4Lpl*Z|A;1~dF9JlM;Z<oT;H9Ptdh1WvC;Otr6~yMIv0uHY7d!DZuMI!~7$7ac(J1c#k3?{NeqB%;@=|!3LX_HJ0Cy@-*2)^zkuwShp2~%5=cFc%mnW0!6LHj%W6D#`Nf}neidvhr8V&RGm#I@>;t9@=?IR$lsv1cYNcE}{t`uBwYKS!y1)-nK7c89((r6z?EFx{uquPphGgQ@(x+kNI43+8Mj9aL>aRt}iwR2h&Pb^%)`w_!ltHC&)N0d}~ISV?9fYe8uGMIR|32rUxn!&`*x@t`>34>}0g>q1rSD*=P-jS`7Q6oH5Gxp+=Se@uVkZI1a)usJ-6oCXza(G-2?jT730pcO3IJ5_r`cRa>6c!T-5(;ZJ2FmfRDNj(8XJ5C72JFVd;czk;iNkqsGWCk?ukiN{T>)-l;A{S}#c%1MeHSkvfI}5@>^I+{VR_EIN#Za=tfMO07?9v797dC5lFM>hD0r*Qs_*?*=`s8mV@1ru!lJrdgH;XnE(7crLv3)(gyLCv3l>9z<bcfxwv@V-Wi513FBp*EGuy?!y&ZV}oy)Q;%XX3|kBe$uRX4WM;A;23yIJmCNf~3bWpP!sHH%IQ!RBFh$|7>ET5PzQP&Vp{-yT+AI@DfG8k?i}MS(Ys!kd0Z`JUQ-3>S;3Q}<N6?bbrSD5^+RyA-6DlSRv0VOUXxVJ($$ReM>Wn9=Z5b$O-n?OB_#tZnb|wWTO&RTodRRrObNO21vGGS&bp%8KA+IT#%+x%yNsv)5MZ@~OF~$~A7>OJb-j^xBt|^~q?Q#UQv<jP9=X>$0rbaJ{<gu8x&PYPj}Y8#S7ST?^K3(@>X2&19SipN)8VKNCEv)wTvnjTS_)2KR=vzhPMvh{I_OA|?`;3J;hH4-@8~y}!fw8VP0lZtk(UOZfLzAs`WOBpoYnU_B3LuwFLrD{cxq-M{u14~#pdSJ9;|Db9CrzB`?|fvOf%uNxm*bhi|w(3>PJyR?xMNm7<YmyNnnrRuPNBaz62AAPpf&sHnm)=hfDb?u#2P+q^+oS#U-2!2~|Eu39fs|8V&GzqgyB2{|dK&7e&gHe)(&Aa<S*QDOb@tfq^OYP*s1rA8vE@{zOI1-=!z_qLyheDz<4>DAfP}Hbnlo~|@0rjLwnj^cp);jUoKo&H|;WXGhbRcLDED#xoNTfzGQ)D1tQ#g>|`z+F;$npTfrh>!)^5ErYDn^C0YwcGK4_&ruL8CHk;mTr(8fDq7OTz`CLQvTx@&>)(LQUABQ2eTJHp@}V{Y(1l`Xy6otOkV&6K0xf$k7Ko_Q!VeIX7pg0)M-v)I}E|boa>n*gqq)9YTNb;il^sub`+@_^GJ@00001vp@hG9vle-;$SourD+}s;s^ABNKy(<1xaI-kTeBV5X?w~8D$tCFdzkk(EtGODfysmK>WX*$j}^2oPebYya=Pg60GDQLrSCY%!sy<vyoP2r!vUsKc6SF!=BZPWcTgmo2{qxQ6=U3p1$&q&Q^j6CquGcpu)wuycMl`Qb}aQPtd_tke3SeyW3cgiQ<4J`+~d2>>%%CpZJa!zY7W@N>^3$p~8Af(TQ^H5_LWHr@EOiY7}6IXVjh+X`GTonD2@VY>KhpR@93-mdnm<W9onz!*iFO;s2U(ssMM_46P$lxo~~p`sWg+O?0s3=cdpdg-Ja2U*jpV$RbF-p{VVtq>3MjCa>UX_=Z6JY!@M3WNaN7b(HC?K6&<Lx_&|@qPfMX_jJ4xXF4LfNfkyN*+T2Z(Zku~s38N8KMc(j%HZNVoC_GqaI^_^PcgqFY4Ig@RGv68?S)4H3he4i4$AdscJs3xOg8>HqlIFFeYi4(YUHp>a}PA0?r$(Gt^&$$0DOS?(+k5N+}7nROq?p<|D1*ymED5s>Jxsb5uAhr!=rOlKqE2uC~pluzcBWPyDISm0~lsE;v}{MXz!|Zu!D0v@G!hE{2(eeG=BaeLBtyD6l&I-sA~w6^=V77Sd=XwczqGvN|1|^{_gy{>TN}fSrm=*uF;!%>&KC*HX7U~)*j9^IAZgVeh9GfuuUu*$8U*Q%qtm0eZhA`Hcv=O8^lm?;0k+VeZLwe!m)OIHG-(Aud2MNV<_ymGsrK~<3A1!?B#hB;#8uslrUhC$CaJ@16o!%v?keeel&<MuxDRtstt)}OF^W6zFswyq>LK*y~ALy#IW^l$uR;#>MtFTioL7d`G5@pLo|L|4qt*Js5@dCm=qBec>g_b0#OG;tu}Fhyg6+=yra)BBt1B1*zTA%cZ^azsUvJSUF{7tiZ=j=%0~G@Tw0#gEhA0RV&0Indt+C06UAQ1f^Ob>40>7-a;`mpCG&L}fFXz~xb;ylycuQ$Li_FvTEkI4W{AMJT>Z9uyxBNgNw)F?7PRhvJpH;^pqO1!1^AD7FkpnTIIhs8GoC6%ra<qWXQWf~kO-6GwiNS+;7i1c8Za)}15}RDp>PekCx42uT0jCo$>n%DxY@+OnA|tsCA<IY3e|mYW@%BTRu6!S08flXW&hu=Q10}GOwFg160uRugVRML2Q%(fxE04Tvoi&J@&X}}DWu#~>BZsxyq&y2I!AZGa&++>Bjz92eTQgB(<Wf5_?yj392+hJ>a(&c1P?>y3pEgzcGWJTv>_1iJ=$;myD@kE!<E=GNRG})yg}7OQ8%tSqJ10@pIPUQu~4+WlLT+)Zj?j^2Y4P?%A|14O(^KPLqJ}Ngu^2%d+Gqf*#dtCTqe=ufb%H-tNwcuUusIWy%T6Q-})?M9+g+zg1jOOnh)jzw_2K*0&~G-Ru>;VdPh8;f!n3AjS^~O*vXPSNIjr&SW0CW0J+<zRNvwJJ=tj2tp4yRaS2jQDIq*SRb19>pB(8ime4pQq{IawlBsLgS`Ogt$;DZ6{6eQUs?X{+OG%<#R5?{Q@z#Clw=2kte5LuVDXdx#&8?ek^2C$jZF?TIhObE`;78NAYym6DAMI#UEs(D>`yU!`^fI8I)e$C9cv}A%sxFg2b+k+t_x3(mI&s#l>tLKlOEm6xHpwa>^^J<Ghz&df3``!xs7psMk$DP`eLToYYv2Pgqv4t^fo{H4luM{x#@#6JC>F2W6eQkM0?x*ZYYcL#Z=T3~a_oUZRgF{T{B>NP#a>RwDyI*neC!uAsGzt-C6bGzabiRy7i_rXE$^IA8ng)A+57|WGMg$87_UgGhi-m&3;_XB_V+1q41JZ_iQByYwZtSzz@cj!QznSbtkM})b<vhGV`&G5Ct*gl-1;(n6&kQ(>EOk1v=kgVFS%|C;jA@5QdMqMF-xhinAZChcCQy#qj>!Srtw1c*tz6@hI^h#d0D%9O{<Y!%mKSmH>gy&m`P;GV5}^uWkcdm5nh-`Dlx+h;qJc{9H1&G+O)r|I!>4rQffbfT^rKnAiO3oYyD^W4*67)TEe50YWNSL$l}Ywqe_5{H%xR6NyD1VdVfO(WChpbeBahdd3Fsbdv?vSs1$(I@NLwjHPbuCEzlY$36JaczOpW|gCTNFwgQ*frzo-J(zFvOt85$z36AlMhE*793aFJ>xE@ZM=KG7Asyf~KwQF=WQaD+XP2}Q{Q?L?)dM2$DFNb?%e|ijFjBc{BCKJ`^6ZwX+2|k`sv1gp?B^A?V_;<*SdI*?46zFtOUaD{e;a!-BdC>;g_-~+OJ%s-b$Tg~(EJ=3s_t5?(`+jU>RSx?~Z^STyY?8b<u>fVd0RKcfcx4;X4m(p3#Bj)u1*x$zMIC$z*nQN@#Y=9}Z7#q!G*DUzQO4{uygv=(Ft?@6A+%`iHT|OVNvo=minf_i+nuEHtbtDWB7r1ToC<%S2@ev}6|BboU+@~1H!`B6A*&#HR6I!T3lgDfGOAqYhi{xd)<Zk3qb<<l%Z63w0E-pFE%LPze(-Ltq8;on4=BqHdlcQw^VJ9ilpe(<4HPI{TRMn15;RY1^_)OynYrVccv)|C<x)D!U(pl0?bH<aGgF-uRMKfzOwcYXx;n}q)>BY*i~CshI{-jG`syFW3Q#@}8Z}FN5{)xI*qPj!qHl+g;RPCcIP@e^#gy*DKa@0p|5q%4l}an0O*}xU`4oXw0u+z9k_8jLtJb9i6>*&2YB@#4*Zz7QC5rwUeU?-_5)6d<V}~#ap~lS#(P3y3YG;m6Rk5jIgO`{Ofv<09U}=BP=xwQzQ)%$F+ADOk<jGY7fj15SxZ-A*yKj(~4FFJFBXkbhUEB<F(yW+>Ccpw<d)s<~{Qn0ZLOnDb{-7l7J@b6KMyY7^mJ3D$=?3bFClwvS;pLmu0kh|#)s&vj(?yVI5$#Z=Wh|hs&piY$<$9~Pq6O*Jo<h>XvZ3=Lz^mO28}%WCV;cC1BtqNsTx~G54;Z#QBOXewp>f=>SXpq;yb%##2n;wMEW^Il9GyPC#R7*m4JdtN{(%GvbZHbC);p=e7qaiWDyjX-9#{MtmD>C$k$-|nR4gDQoD{6t?0djJ@NCak_ZIondXWUfO$dL6kLV3(SQj1aTRYZG;`yT}i2be{V)8?wszuR$MEgWMD=^FyFDNT{X{#8}^+r5>6>J89kgq<h3B998@{l=$(M{5iNldyQChJ`wkq-ciad?3A$bdt@Km9Vz4AO&IAUBv=ZNa#>3Az<<n8P<yvSqEHnhN_&Th*&GpJ-dKZZbivoO)TvalUs?C<fDb6z&x9vx~_%JKwbbeuCQ?HvuwZe4UVq_G23VnZA?oNHRMqj!iqsjaTTM9#fK)54eC5$55OQL1=M_w<muX=teD23szzOAy8Y+Lo_qGL1#K+3{ZtET#VJ+MlTtb%tGlm3uH;-?k{`$ETc#kOz#^R6TCH{KMKdyq4iFzl~sZvUPV|;U`~UWd?zEoC-euCns0|m)%CZTZh8^XCb#$OYngH*Y44SVh#pHw4d0(bg62<B#^WbC>A)3@mZA;N==o9WgU))^N~*2j++}=Uv14Jj$WGHSAIkdyKMAM(Jl*V$5V*qy0eKMsG@7cN&!Aq$TNj~GOR%a%#0^cr-a$aJ0NbzuWI1N6lX;_@HP`BmDGwo0&hWD>b<*3a6818xMtq%SOX&ouOJ}fl+`==Gfx6@imrJf5Bq~dV5F#kqG-s6}6`;K6jUmkT^Csm?xKCW8<5o~wWFUrHt5gm>!JeBy9@;?1DEbpnIPUb^^uX}z;7C*xj>8deiobB?h$6I^04R2(IwkZDq<j1|(jX*-8^qPzkUcMf_td=+9JhHw?j0-&nQi>4J#tBAyxL>AUZl(<INh_>axn1#VHYxQRR2_-{eT+kud%*bqc9S0aIE(&=Erdxd8B86-)X|;@x5`hz<+hfV~##D>$`J%hZQw%D5kliE=C)f`26Gb?9{1=@Y(%_2<Rdb>g)~#-rwe>N5K0JACN9W9ZJ?m|Co_f&BQ;G&eeSqdrgP7d<erMmgHu^2XN$cQ!#%D0}`3M*E>QT%HMb$0g8moqQ*p+dL*5dQE62zxrLgmAkG{t+y-4L?tHBkbIHi*VuAjQp%R+IEwXY{Tv#wHSq^z3WwfCna_0D<?nIn>q0)ryJ7^p;*EOwk@V@sLdG$U=h~{z@Zq842+KaLQw&C27hT5=Ad(ufAFjWW7B9kU+l9gbZMHkmNGe#~~Pz-p0NFPa{5wr?t-c?W{!Z9A=`J_tC*N%6@@g?(^WKNd_f%V|k!QSr{_+B5%@n?&HF8AeF5boi)VB5|cvU2gmRt82a(DQ>IgP?=Q+X2|ypFbEu*bZhk`W$E;L2O0uFUIbD9pXb(pJUqtSl}TH!V>SaYgkvtM)&NE-CC6Go->0rp<QjloB~=#NWp>;cq9#b9%o^uA&pPg(*kX$Z?K*Q^n~OtO@f$T1~ot^3pN1qAAJnc=RI9ymfw5`A!&gSVE!G>h_y%%5fF6ed8?;w<4=|dMO2Jv{r4Q++ISTE!!t_`RQ?$&d(BtU6d|sWuS-3mlBtgeI##5Te@#`bxr1e<fd3>_*U7ak&KBl4xT^aJjb|<>Q$~K+8BbxOpZj|?tF85okV0tk+oA7>jYpFhn&-Cmw#3Nog3D9KDs|2AT&%*c3A>Z)+*k0}er|_@u$G!YFDCw|!@`uJQe<FwAmZMjp|p31T}?5?nMOv3(jji3%ivvh9_YLxRRzk0dsq`Y0$8blL!J#}M_?+s606awr1-d5U(q<9HKaj)RL#X#O`WM~M(c;LwEAIN?v5W#3qzB&2$YfKeS0OoREU_e%3(wQmiq$qm|i+h7CO1YIKC<%V}Ke~CI&(PBfuf31;ULW!4$oZ8SC0uQ;UnJ1QsBlAq=@oi&Cxo-beLO*C^fVRQT=es(h%7{1r~(ViJ?4DAHU4eNBnFDWl9-cZ+I^o4<x3f*7wFt1fFC>nexv7VB%at9#{VTG}V%<bp{_ufY1lH1Q~>3+-E^iot7PWrO9!basl5*IV(7VpDlsU?P#D?Xj~h>ybEbFKj7KmK&<j#~gI3?5<S;m&Y%fB^Av5$DpwI_@ul0w96Et@l-QaoIr<F^UsyF+BOHeHnLUX33eNvVfj5YLdRRDCQZUOV(kPL?cnY04-t^Eus4+}nu6104f(SgLUUr|L7sz=_DUF8$;n6!;ASD0ho`Ez{qMOS`ndZM>Q3(mx<xZxVa-L0N*6XN%gipZf$!Epl7|k6whhP4svtX!YC{K~8!tl<*3lv`?=>o@7ja^*jb#l^F&^+Bd)3Y~^4y$Vs37GVHPMrm1%>O6Xn|(bV8xZE%&dkbqG)3Nw63#3s&oYw?+E{kRek*4pgp~)Di=+q%YK>6&Jp`eC`HQDk@}gq3gOvz;zV)1cs0dG(Ho#GGHGJa4^TaR<frOA*5?#@G(`zpQt8a?HL%MKb7$42%Us@Se2dSF{Q;jC)dLUzdxE14ln-JbPk0L`j$`$w!C*&wyQ9>DnQNAk!@fC7LCjXS(-vpU{W9yUa3+(Z+s5R`kwEu<X){Q(b*Q|VhHT7p0x^*|H;6pq017uXxM>tx>=Z*dcXFpKitrxG7F@1VGo#oeJpx<gUIN!_t4*V9)R$DcOZA4B(`D}_2_|nSgs=C?bb4!}pLw(5jWkV5C%Ejxmmd#Rj`5(i%s5pDb5M`dtExxRj(wcIzq2GvC^R*-HcLL?n+zg*mq`q4h=|9d;fw@AQ%3=W+RV}2LtRPHz8ruFZ^64eGhz!6oU-mwU2~%}3oaWra=^%i4m%gikE|!CV(}}?0~@_pEWs4lLAdg=)YIg$723gJNkew&`Au!XX-ai)4GL)0Jz%2wH*QU@Bn|~opA+v0@(2-}z=4ANN{bpRqDzez=2i$VgXefdg!BFo>S`GXY;#0m)UCCWAhc245yO#68RNYRJQ*9w%i3NM#kOC?+&YSj88dr&9QMZXFivp20T+9-%Q<3+i}I0g05%R~wWoBa#63=7RZe^xyhw|~Yr@k(DoI9%hQ=Wv2aJ9&nG{K(Zq3J;R*Np+Xcs_8;W^n?-hX*ZOH;-y7G7~!t(968J0sb6P}87lIn*2?)ixo<E3taCht^kNGGxR@4f|}GKO_MauggF=6@&g{Md2Pcn<EvT$w@{u%+X+z#^W*=$smE)#dO+R17a7I?Mm^dJi{riLwn=9RMm5N4f>%YV}_>lZmU70n=d4mmIE|EytKFUE1^@JmLCVw6`%Xel&i?okyb6JJ%z$bKI4O?^4ZCA7*3V=))yh33Bxf?$u?S8lvcUGXwaa4kR{bYb1iXHkq3gXv{c9ol{Qc7O9}${2=&BhX()BP;lz7Uj~=eqj}NJp>~13F=)M&99ZYbKs9{ITPg5u)h28bX{KidJUhi<P`2pzRN?SUCYp6(5(S*AI+#~v=w;&>e4Oev2Yab1HtTJkDPaxi_{Yoh51pF3*wj}Jga-EnIyi`&*6~6=li7?y(XtMBn%=wBP#K8^ZU%xVB(p-oihK)w$gV^b;0tDZqs#c!D28?Wx%6Km(?gONlfHyzz4(9tpKZXUD7hi2Un?6_o+P#MJl2+=H$M9>*9#*o379ws@y2!$0M07Moyh54lRAC)j^&qU|vr+!n+@FI%@~5LHc|`?kmSLC@;bEe6j7li3h7LgYf2EJKNk}7iF^ziCE!E8}kO*{KDC^S?FJX^$K*~dI+$axnWU|7`AbRpdLZj*eAEg6xPG_qk`*#Ef?QqgQ4)<~2^6SCV#zBva@RRBHBzL<;H7eeVW+fa*R+Mm$J<NjNEm#bhZ8nfTB3YyA&dob6$C3#~CUUHP_5hrT%s=3gQxX#r%u)VA8XSN&9d-)8JYNkKUR5D84a<%f83rD=`EfQf-u>(BbL=iaFi`~!^N(EbVy!ArRj^p!HqNtIc2Hh)`cCXy9ksww&ymk$hWBY*4T(m@Gqsq#NV!}_jVwv33F4;Opu05HafIUrSY&jI3O@Y&v*hqZ3J1i#T5qq3avIIxBJ5C!Z6iO~h>p66UpryC@U9o~h*qoEf4nS3^Nw#lT6hXK{!h6RUJ)cPF5wlmL6p$FC*vPBGw>eN8yW{=nxKhVmTkv7Lit97sK^!lNyP2yO|pwR4}4QfW|u;uD3iF4qk#FbBJ;Ob_S-pe7r*^%2-&Xe-;!5N)r@61=*V`S!qqzyZ>M(Q{Q&d0G{R-S5xSbD5{_O-*i*oe>8@c<Xc|@{mx=@l{~B|&C0SEChR!hbm*mpOmE-3tuc6VVa5zh=If!Y_djG`vNIZ(70^CO>pCV!th%ucJAzZA{XN1xtI;A$*xG)lJMSxg5g6&{5!I=fluxm$0v->~*srlzp|0Gk3aDq&GDH5?OEb&^5W48}ZK;sH{U#%>PhM&!w)UV5xp$Xh;Vj)|A6sxW*&dNZuP1TMadqnW&5{V=)NnL*Rq0kmI8O^JX;dys%`tIrj8gm+)ug;0t6m~9tpi>DpWib+GQtr{j*26UTvogOf)osJgbvlpQisSJn2PTuy6&|B0w}HJZ67oiGfNHQ3vtM4RFHRi#tUS-ahxG0D)ye<Xf)UOcS{>v`EurTYLFfKf%}(u{K1lf^T?u0EaZZ{t&354O#NlxmB8AeOr=a`9Y!s-U(&(&DIarYUqyle&*KLR+s`172^*LiwA}uv)rVrrI0q5#otA9z_T8$JUn^J5;z6y6EiGpxlT^2eMP9bHmZf*uTIaQh|2e;+eUx-19@bnOMwOKrw*N&;ph#J!hr;dMm)4fcx*Wrr1eP?0Cw(cWK;qkF?rGf;63WVsYo%3IVn5t+Sx?w4*JqB~FkP{$ogaFOCcJ0D}<`(oV?V925FtH|2Qdd$zY1jvEc=B9Qa&fURdLw%hXiiRJa{b3pe_5I>Ay%zLD5uH5PozGnHh5$^SNzf#t&+~GN*lyI4`W(p#i|_+6E~`V15H0PB<WZUQ#jt_c%rEXhpbK!Hp_>Co$wZ5Q?!QewOP@pdi?s@lg$!D@+Y^+MH&2)wT-s(2%R1R*0N{3CzD(6v@N{w6Bw@m-0a2afUf@)Q0RsqakMLGjp}A|wtq4Y3_yNXL!d@n_-U<y;n7RUhPz99Q~<+7A9WznAS~`ELC^)X>WvJuE5!f1*t}O!O$X3`0^&C`0)PqaAlrfsA1HxFL?|N~7&))n%0B}AW_Wfi;KOIXjn}Y1&#+LMT`iqLCGHmW8Zi#VZ)%BFjieV=sweo6rXruzmU!18h5c)DgUsDUJdhT`n8T~uWU5?_!MVzg+T^|uLvSbs@dcyDF}|E&gx(970g*-O592uSY0i$)ftNbhi9Swj1K_&|5EJ!K6jVgy1aXvF1j9yvyRN-8cgam+#sN23COXvC=i8R!WrdXEU2_Tb9uB5OR_G>MNQsc<P11Ft&PZjm5==v=jr3s2#PE2sXyWEiuJtig{E|?1$20f~7PrCiyLk9{1R=GakbpLEfC?wy{nXfbkZNF3tz*_X2c%tBpu7F+;l-D5a5Iu8d(Ifu+n}7iOZokZ3I%WR7On)WQ0~_JbX)~&>;Op`BCE8;35)>ILt?nk@a!IWb{oPoo1_9wt+`M?b8WazX+i#1Zs?UaAm9Z<s?$<J-ibywWj?+RP+aHT3q9dMSUm_=OSA8fkP~XUXS0&MPlwDU062(XUil%3`NqA9n?blN2JpewM}*TDL7vQk7goAMO;1L>GDWE!{(HrPbj8mHmDHUlUmU0RPDz^oSY=>-WPhBo5|3bL^oAVCHE{7Mg%E?l9uIj9YcT+r7lK;7<Xru~-30PZR<v7waR4EX0*yZt!^sfmb=u(D&%wGz^T#(V&<<Y}8A1~66QqRjMqDF?_eQPB=AB4LaI41F9h*d;JZax$R-0w^oH4=7|62aZUk72}BY>k|OYF_Y_dkDf|Cd}@yT*7|7zIELuUUs0;)d*B8|#e7lYG&`KJD7d<`0}1tRE;R;3z@9Prq*ndUCMdSBl>ZzFU+?fv?<4rH<i*pdVv})0LKjXMRj&>s0wid8;CW1b`z|k%A%h1^Jk!hd%0iX+G35Co+$+(riQqIPeS%z9E~*@aKqh<ws)X^}#XJmkjT{7(meZ`w$y!x}J>;@<1&E{temPG~z7(F~ObRIG)1CC89(R;mrCfl36oCy=nJ<gAdiC?6-UA15A*QNADZ5kq9}$52;<&uMz0`@5bLC=B;K=mGm%ujlA^3(=3m6A*?OR!z|#`-Sq$5hngCG=n=#4fY^PsL=dyQ9AQXNXbo{oQ2fzc+cFJM6mgM*_>6nnC-ULJJRA1YiAl?CSA;!sgL$x})sF7eG|=p3kDZXTr2t!8zlg_Z3*M(XHDHdLN2MH6^oV&LpjvmcU7;IyEaiiOpk6Mm6*N~f>1%faxAzE3$Nca@7oc5GF+mtwncVQC^<4u)9)zP}olA^t0h2IOygCM{dcJD=`_jq;I%6|-BnUN|n1M%v6ZIUhzRbtOmb_>YdUGk6YaY*&Oc#N5H&2I2X#u`a%>L(Fl)UQ3ATl$q?7X^#xiY8m*wh;KXjQWVipPiLDpdMx0xYTZyBq@#$mHx)*zo;mDUiLpNJ<AoUM3I@-tnY%)?co~os#$Mf+M9a%Z??-4TD~DOPyfTnx)s{EE^xj;Y0XB=d+j(5}G{<5TNBkweOZo6NG$JACx}VLhgG?ZLKdFzKXFyRvkq`$!uEThs8<#IWXA33fU2ExXJUF6yA&<XBXCGvX9f<BMxs9h}fY?a#dFY6EB6Y!S)=1x;#)$k@7OUQvj3R%{~hn&Or|QH?wzc58{1i##NlxorYf87p0<B4>=4@?jkT@fsdZoZIW&_r#$bT<nB01>xaA6Av^zxyyH1o%ha36Gm9bdwKiptVaN6#N@itVZMsVk3j-x`FAETJh3jWV$?$&@mLLEIIP-UG$SlpMH4m4qK0p+N<9Q&PA}TF#h3Dw?7$w8E3!TiMk`_Xy1cDh`!a!|`+C)gK3g1OphEr_^B{4zWfsMoUPypxUq1W14NBDP32vl^Z?(xyOL<NqJ9zXFa9OV1@41zRazM%gVRa!WYsyfI*thLl0!`G1y7IigroxH!e{ge{MP)+t#Ro(q?!VrbC+SUI_EOdC5sqQzUc_h8(H?3*k^pV9EDxoc>-<v)*>#45ov0Ug>b!UpN^GF&Uql=kjtkBy!&-#{7@O}Aka$J}qz<p2PLV}d`${o%W6^tEEYqao5Tpe*cO8O4<hCB!7=MEbQDd8_MSKv)v>X3+T_|un-OR&Oro_W<ins0=7a*rZth&cLNi+#Gt@%bC`TxYBE_nR40VqxSKtfZg+voQIzfH0>y_93e4TMmwx4UFR95nIt%B0?|QBTtw_irPj4Q!s?``@yI4T|*1(c`2+;<y@qTGul*+>XKjAEXO4x;jFb>r8p+Q6SB#7lIuUYl)5FsnO8gmdHB+2Asg)RdFh*W-eMgAbHVawt}F91d=fU2?}5v7aL<(Es)&{pZwcZm0+!mWn?xtlO(SDwYpO4#+PFrcd&z6|Wc7&r!E8CUb{BbSg&4!FKKJ@I-W;R;NgF&^tKWokf#X!Ionj$JrJK~xop;bJphsj7EGv3aNe_NC-_$m_k(tetT@QtgKah+T#XAJT13`i$ULNv|gRab;-CFuoPf_~mQiXq&bP<AzCh06T-DHRHc#=}w!F8kYnxS~oun0K0K0hhV0eu3b8_n4@J#Ty;@!&1w3y_^C*`Z)R(S{{QVQ`ukqL09{f1$ov`T>H@2fsSm&oMFmCmXDdZUykHTiK-z!qWbc-q57pYoiz;V|I0RQc~Yq6j*b?G>(QxFPC!#;JK>oNtiX_dRfARP0|UwgO8|VLzoIdBA8<oa5-F`9|`*}|3Ip5LKHaw#{NbW-!^(Js0aU@4rV|DFTsKouDN|do->lh9XU0ifCw08@y~tGU<6{p*!o>c4|yEu8fxc%n$Fs*?>#+=tOmy-3;fI08Kv$LXcW`_=r(hV+Vy2kq+@mx|Di8$q?a=#ICdG@%`2yHI>p|bE@INfTvx|!<#=1uF9;~9*jH;~Ek0kKZIV={-1s&b8k4fauaGUN<BY~`vsc6nCeA)_E!f)L$>O4f8-T!iYPy~X68BYQeh7epC`EcEoDlapzpj_h%;1XU*-gzLoSw~>tP6jf^TM>Feonvmv`Y*VSTPwshc<7A0+={kxUR*zsG*qxx{2PbLP=pIaDnWOZv-|{Py{t64?BaeYgth!q|;?e9YfQKpenF+^6(MxuaW_=y{TR$)9P`6A?%&Ufs23SNnHsz>_i4b=MVXMji^Y|M%DTU!nu{1&dF8Y*LcT62jc&slyRDzzxCzNK|@JpBoY*dP_Z%ezfwdw9FA0LD#8#IarN;BzR`Z~*{cR3(xP_#((Xw{Ol9sbrsk92X`T{+<6BeA2vS+))k|KHsExj&AyZu5JCw~6_ueV5#85R*z)ycv(gPVUaRkL(Xn%S&chw08SU*@016ZCb`TX%swbc$h10ZI!Z+nI$FhrQ>3XoME9hNn;#nR%e!9kRvc161DTVO?biT)II5R?AbaTzT>+oT9SjK`s=Cvub%%6#tcZ9}>G_cp#B3)~{nZ^y97Wg-XaO!aSYTY?Sd8v@A&2^RBC6VgX28UY7rNl`L3ew(bLA}4mrqD`%yuF1Cv`&N;+;v!-!#!GnrqGCLPv8!a(h+U}Cf7%*eD_iB>5)@4L`fKoNPBSVbr4Ak{1Dyi#i^P4^Gz9Ui)DC}>W)xFGsXTKggs)Heq5zm(v&B}DD*1<7MNts4BF<+t*Lze<<WDXWbtrblM^R%P3SK5r6%cfaL=WrD<Dd8D*`;FQ%{2H=%39Jl=d~Y@6%shU6+|t!VYtz&RUI@ULqQ|Z4JW6+xE6bUzF+}UCb1)1Mrh#9icm8c0ot*F8;7Cr;|q@*-FHqNI06}R#5>^5ins%%_65bNk1Hi0;%^~SS!fD#Qmx3sXdPKf+rmd1kIc|e7uu@ELxvlRWg`O&$*z{^>{qy%`9b@&2j!nSb*yMeGU6wGC|xla)n}Kajc{&#4tWjkC5$`f7_>Pnv?!OVjdO>ZFb$x{mkmt9BA~<jE6B%02uFmiQ7;QEk6YbTJoCE>m&-fXF^-*?DoTsfW0zy^qAs14Ju$q9soBK0->s?vaaOb61G^nHif9J3VeJu3(wf8tf{F^kTt)?hTUsyNS4rAO)DJBE{zE9s2Js!#8Uu3qEEdKIY?>Xw>8?LD4-}7iJ=K=bHXi4bJeb|1vkL+HV2v)Lx4%XYcLy)rkvXXH#WIWgBBFh?=17SWWqTD3&)E$TA0^LyS!Du1gY-j2!cI668);EpYP#6cpd(x`7ra09f!!U#q!MnN5}LVdn$bC6Zs#Bbn}B$8VD|HP5ztZ$-x;fa10c*fy_Xu|#=u(e#(9KHX<$80^A`A5nk74(vtR>om7#=S`k4AkiiO$W;^TaJ3va1(RU^l5QKMepKp%kBIsp3Ao>xU7cA7iqWSTP|<ygdIVA-_#+zL~N-XxQHIVcFQ<SaOQHJF{+XC^$@U-yUT?+^f~{vaScRe>C^z%>cB%%kHGN=Gxg=@rOS^Aqv_4x3Laz^5cYe-tiTj{OP_@GaBQ0c`li^9Co?)ws$b(3O+D5HXA5Q0ygVW6P*213z}7mSO%4$MbP)@61zh)(jDM!Imm6#OkTNE1t1dBS>M#%8iROpC-Vs3{G-B(!vTwT!2ji)|NQ;2r{p!@YDz0Dq%cJ+<lsX3P5!A0WetX#(x5fqyYce0o~JRK+%m!6*XOVxFsL&1(<Vb!k{+Z1q#f|jjLIfk^|BF_j=mX6@I%K%fDb#FPkf7ESjMQkauoMbkS;V4@?y2MUJs{YLR3J5~1bTfGqPRA5@QbxZI_U!#75=QfXD_4u0kze>{++Wvn3XJiA*PVH9lUqRx-pGWmq1OL22bRh8+Z_hiq3`J&mPl{jvQ^kW9nPjZ<#8r9d!+cT|?f=S}@%XLpSYD)MRKK4c;@RuL0(79J)S$;;l`anYbL&6%yJqY;Xf7=JY^S_Iu<1hmFx%q^J`&z*G^N<h<3xNuT!=(w`^HxHW@&bY}bT^hQl?tVeZzVZ->=LpqMIT>O%O!5p=}5*0Q7K~fda~cgD3OStyxj=l<guBOSaUlVogvuTK0vz~un_ge_(3~P@!!n=ET%Q8gss+6;r&$<Bhx&&3la8v288x8Msg<v=}hmt-Iwi$m2H{9`_mWnVss@!f|qU9&uZ|7H`ktF7%kEpevLbb)Yj;HwdsJw=MYaICrpM12qn634q*ZqS)4+(XIa6NT@VaI72;$pNl|4|nr<SDDiw|H#QSYi${_ZPi~u(=O94Qa^-?gvbAz`KiNFSl9Py;5<BUWftjVa+2N<XgMkZXL?>BN{UZH-2R(cz=+k`W_m92QH_1f?RyMM0r_I3mHpTl(z2(wmzMH1?fWosCMyGTt1aHLCvmzS!plM4uiP@<VeQ+uP*xdzjSD$dS(Q9swI(z#V1qw--;IUX&JAkWUE46$hh-*y#jQ$I&+zV>*$EkWl$yn76n;9mSdExHNB0<H4%ZF^+3rF!GYDkPWw96#)<Egu}vf{Af==E{0U4CNmO1h|4jZwTaG!3D=UdI^-?E7ctfqfSrQ>BfE3U}pEb0Qog}-9<#dTNSiQ|B|A@u4vJ<^ie_TQHEz>-_A=sTX|40(BLgVFXmP2oe{s__OktF6{#ZaKNh|L=WmpXD=)Nfkat*M?Qc_iLWIJjh_WpS&bD3_CJCZzL3krbUlm|HoW(B3X6TlnbTf!T{4^~x*f4Q*7lF_E?wE}zOt(@$_?%9hPg85~-5XD{@c6LgppVlr-3GuvJu9m??5FUh?h6E(Eml;v$+<69L*D?LB?RIm@)G+l`-3LQg_tyxu>Duku`_7c=oSses%$vF`BSNhL82;m*t+#71Sc>mMPJ3}D!2oCb&2r=HJweLYP5AUV_M;|hvG<;RQ&@OTylB&W6>+a#`v9!a}Ds+Z$r3Q1l=;AZJ&Vava6;4Kjinc{iBlgY`7Jj^pN~anwcF_ws^Ee0W<=R*Li@hE8?5t!&NR}wMbsrBhjG^c4g^Hjy1l^INzl+5<(#&h*}TUg%}$p#fT5B#O|6Er}={3A%v&wRRTTQ+tcOo?WR!nhDCt32e_2=69DORK+9!f$t-k(BV}%ZfXQ%ZOVo=hJ1ZjWEysm|t6}CBm%M0rbR@g_JUPEd)F)k*i_#eB8c>Saz83hsmp)83ISVJKzt!#Zv#!aiKE2z$z@aR`J$9$wo~2Q&Q>{BG48-w4c1a{9=1qN>?8u&j31@D`H-c8&XY$eZ8j)d8p+5yCJWm{+80VclQ1SsmG}6PkvTS%}?1c1ca^(T+p)?aTEn<=wbxQyIr3mQhj<{5CT9tt9GyhfpKW@(|EDXI)<xX|5y%6AN&tVF10~*gCmc9)W*i;Y7<O#Y@nmXk_QYrqG6kG*n)6mZ2B6W*&sA*Qjwj99fOZ!#}YXnomYD23x?$=6lsnqZ<oew3jF02}T{s1^F?51aKM1CUF@J;de%+F2jr~k~4NBI#oJg`%s`O1zm^Ib?~r3>jCVs!tsBB$YBHgAtWs&!p!2-8g2M-|ajt$BYSG9G!%k%h^v@%RYsM5|NnN4)}k?>O>j9Y%0OXMM{DSDRV|p^2ui>RlqUyvq^G9|mYNuDG+C2pTAL(d~MymiNOfeUe?$fauw@ovc9DwJ!<?5}ddx2utsPnv%hj6yRvC7*sv+v7oS`^z@HqV{l90C$&zJb_9%92F9R3BFzyzF3*vg^lj;8U#1kCX?nf*a+MTq6`QT5G-(gGU`8!+F2kKmNj<ZG08{XTQ9O9$!!RF8nEqlgA{P?ciY&<(@2I2zE-OTaI*jTjKZ6IiaB?JWOdC#VF5+8=ihv2PAOzG0s$8$G`aT5Mz(3KJC)o*eovLGO+>jGL%w+I$Sj(Ypc|-bH-)<wX*jSLgq_np<*LSac#hMHwIY_?6^=+Jjw4TWjBG#2U^@c{(SX;Bv7B`&c%f0}2uQAWB3*zSGsW`0Wq`TG(VNeVhIG2f!O<@ycgN-L-@#L;be-c0f-$-~Fmo<qcmbBgf9ue#H%0{-`{;=G3M4h(-du8RM)ikO1&cUc#WM;hbI<AI|I8f1;OMZX2gPm?6LLleHND+ts`x`2TxN|v{Ap&63Ween@I&xs>ze|kAg;~Rjz#|%Zh;6E39S=^NXP(PZ|A8&i@kCoxV#v~?Hy`4z<H?KoBytAOATUKyQ2b+<Gxs5D1&lb59g@Moe$1D}{J6N4QUnwq|J_$+Mxm^M+jh6z62Un*U&YmWLnYq}@vMt^7W=l0gv7zJv$%n`(+9!n;rhs)7uO6$xu}fH%#ni*1;k^^5hb1eI00e;BP&AaAOxn2aX!N^(h~=83LIbm&jE6sVUBAn(LwYZl+oQNO}+H){9Ss}pj|}woB|{TssiM$9qiF5=q|vhejbs0M6~v;I50vR*(SVWWo>{9F4T>^UgY^_sS!dy=ENBO)rXCO0ZvBQ8y7t*-6@*RtN+qfo9Nin<w|1`5t^YPKOFAK_84zRb?$nhSsT>A$#5M{+L$x$jmg(MIMjVUh|DL=Q*TR1oYSwvZu>%MT7A)S%aRL1k?K?tgk?{LsU*R_&@VkV<FfRWx021c#G3kgR?9KmNK#>85xZOt!$kABgBfDlc<mmEe+Q!%R?%4H=llYg#1W|T1%Q3eXW~xU(!FD5qT8*g8`db0g~Og-twl%9!$8*KH%2x#I;WQe@Y88g)O>(f&RinUOYB;qff}Rlab{_2ns^3;NKZTU!}{<lwhbrBxTWpdwKt%ygjky;!k$TI$qMHt5S47s@E?`Y@D;9njDHjS@53J<rgmmB6G<{%+!Z7<4(hUO&0LnoyARMCk$e_mbe}@mdN(MN(E`%o%XQaFLIB(**Dat`dCRP+5tMNM;T%9=V<mr#Rtm{Q2n;{_mNl1iFiqjW>jd>yn+;)wp%s@vqbU@REg<o3#DX<p_%QpZdA;KYgf=`_3gWl((EQlg&cf`{VrR(v-N#Pi8$q=ddVG@K!8oL6qZ36iTxv`XLQO!c5NxxX{ve>^p8rP;1U{(V%1PuMj7kdxt4n7%-tpl?!wt_g%v?e12aZ@0x1m0y1Obgjs;+BST5KDwO4E{qz&Qzb_{&Oe!9y%EQH6HpEXl4ptDEvDXK?PaIYQ#7R=sTELAH~RK^6j|XOoAF0<D&4kdYLY^CEA*H1XugD_arIJkhMDWjS$KXrDE8ttWCPL28mEAe)tEC^F$7@L0)1bl|%jw3Y)mb7&Y4*c;u!Hawjp_8qP$viECwu&E#G%sg3^G&4n+Qq$s2UwR}rwGw4>#Kx9X)MqN|5r3oY#;6syM|Q|sNqdY(4QYeg3l^$&w9%_`jo36&ehI~!Zn<;y4KP;HvTAf8mt1O_K~s-tH*51HF2q5*E8^mDplz6$6F(v~i35RbJ04%upRY;t{UfWMw9Q8w7tS(9O4BI2OV?a>E8eNH%5A@Z0c%CSf-<>f+EaCB((cqaeiBaO8R28gOkE9rW+g9$46Mb?3*u-*6p^I&W;%hF31yy{zX{dFx$uQo+WbM~S&Bg{CU{x`E_jY(FWZeXIh0POPNe;9FM=w*7hFi@056Faa!ZbO5#g`0>X6I=YED4Y2Q`KK?WGIA+`c&AeR-D--LQ6&E#i-3?F?8@g#!)13=C!;>@`|eRYLxfr`X6m1z51`!iCmr#t0y;CsTk}e<rd$FcLg~zgH<Um8V=CFFHoP<#xgc{4WLBp>{cz(>4o+G{jYQL$wwB1o=C|G#x9h^kQd57c(L?XUWH|9Qt;7em@-T!)4BuJeZ72cE`=X{$Nd-9q5N_-7f)dE{f+P@4k7GG?Grk#SEX7{AF-X&P|lH)KRgY$8%1W_Pc5?*=hWer+!La?IQ9%<JA)CHkjQ~0DWm86aeG*xl)L^ky1>L9r09dsCy=)P<nI_R{sqN5HS@ZremDYkT|oO=^jzDcdeGgGz$ha$_jguiDc<!O@rugVH!oWQ1LCJYC-{SnZ8_H$8z^%T+z>4x>FkCV6DOCq%>${c&rORd%0FYjMP*F1}pU&Mpjtxn<cXxVm}#W-5e_e0J%m;y^4=<qzhTL9Xm+Y*HF;tM%Yv6wU7PKfZ9`?YTw|RCcOBbj{||LsuXxpo>_r@Wm%pzfG{X5TDRF0<S6HM<D*VyGHQzb+b&yAxP5N#&6|3%6SW}d;1IZ$qm^0z-V=TF)C3K{aIYhh72Xd^ArE&YV9pA>QGYURpRqBb#vNf~J&J0VpKem4c6$*HC{4Y~R5b-ofF`-M8ySWuOmn<jTCJz*+_DXY2Ds3&%dszkQ%Mx2K0!k6fUe+IYFsZj$dxDF44&xRO1Hb#oAk2QN4YCK+b<Fz*F;(9<aM3tc0mZGRnKWO`b(p4w3VqyxNt;j#n2W0ymb^4`qwj@+Qrf$q*Q@;al`dd*qpB{qZ^m^&r)3#2#){<hqpR4?rzu*O?-w(3)e~6i-xVCkQWs^RbFIq{Gjp)b@a~}Bowj&;caYp@m6yYP~U5~_7M%|2(3NG;}FIpl7X<9YhG0$Gk#;OE$Ol?GMp;Hwok^xgF=&|><l^oy;cquydBh%U`;n<@l)KGu6V)R1uOgVUoB+kQ)8FrOO<g6Y3Y|$_P+{xGhY#UIi5?>QlA=8rirJ~=FA!wwEFtl{{jlE&LAQR2_mbRI_@t5L#oTS5u2x_3!*b=6VT`gjv~pJhc#wy9e{hMfA^YC4b~X*l=C8@Lgwpb#li0eKFKFfW2~jDaPNcoeA!PCY!)b);|Q{Muuj4G*ig&B56odc(y2rKl^Zk|rJylkLA1wr4nv^@4_^)8P8t|-7ry+Fop?Z01zn^0|5n?3s0KWuI_5Vm1>I>x7d*0j?Hck(Xr-Y@WS_wmT{%bxJ);%pn#==_f8A>l;zw%$+M|;MkdqS&5X~!O9<sHI3$0{wz*j)7pmmvk_vawh;30)!p?$WsFle2U4_Mu?A#Id{F)WJN)?h6G-a#rbffBe$Icp5hB3_&_s1b5;?Vs@kGQ|yCgPVS(bOGEv(=yd4lSjH)vHl1$;x>BChX7ANT(U@c+UK-cO7`poi?RUPJjkur92$O>uiJ#v)D$PgIGFPzpJQfy4*lbY)<-%%RU%6hj7-W|r<<-T96m1Xdr6dGF(6%fld<{E<8gs|oa5EGI{nl1!{I|8h65P0&U~W7K83!~%p+FqQH($nQvu1qWq$>~piHQKbU+}S&~m>}a*{{XfjY1F-t|PK1Rjpqf1bY4Gxr46D62e6fSWC-`;0yFXST>EoHWjzJjwM*(`L}~9V3mfwP#a}>Zqf@^TkK4ThUAtJ+Xy2DE@iGr^t)MtS&|D|CA|AR0J=b`1&FKZb&pS(eld2ahF)M2t#@3e7Ie#K(1eZF|-nhQZo4$?x09q9<Bh#vW>I5lL%b7Yf-;R(yMNIgD|pY&ZUu1_nY{pBLBnjd^WdjyTz34O>F)INT5W9r(R981!_0zoJ`4Ys^z(Bq(^ikPPiXCM7nSf@1*51RDV*6D2vWRTykLMkZ7YSR@ZB0Gk{p<u9lfKHu2-|lSoW~M2xE(d;JW~sNKq%tD_f$bhOU2+KlXS*0WxKscc#7vKR4CYQ>_20UgK6`&7(-Wt|gXDtyMAzIdJZklA#iUvh@7CO73ELr4sh$0GGIYBfP;N9xzWWn;ET163>3w<rMLNyJQIi%DphESusJ)d692d;UMSO{*&<l5>#tz-Cu#iMhtdGeGv~!zw0vpNM!=4b7+q$lOWZgry1bjh_S2v?_e~O_#1gkOlmtY-#@3YmN8uP(a9Epw7Jb*GqA48Uxpzy4v>_dZGCqG=_4b0BT^#^8>G_lmlb%`@>C9pTN#Ezxju(=3znSUN%wHEXvN`pyc1rbH3%<O-*Lo*Pz#Q65TBeLIG=%VFK0%8@K_D=6qPv@Oi!9YuC7z1ct(HVZ~T3m+}+2Ct^huML0W_O;EFoW6pQbMV~|bR@Y1k$qgpjThK#PfCCE6{k>PmgrrwrPCLTA=zEyHdZ~4m6MpfhOFbG<(RIrIRrg`2x59SOxw7Hu?Bvm~uCD-qR?CP1fWM~^TO)`N?Vqcnm!OjDj4xvxxDTnXv;)F7MPR%85;1|Gv26%0mutOpP=-Ry9r~;M0KjH^4)(4@5QLTrQh7k-H=&uJBvmhth=8^VDf%Vo6+CG-Alg=zHPbc5QXrB7*ut4iqV^;PLx(YJi;O2ZyRyS*HU?$D=r|#$2`$^zAykf!1a3-e?wq^k6A8~&ALRJHnS%sFYv||{&=`%G4Lta)Y1N}uszzunh38#lf<O=zaoKXizjLr@a+!l~dT3~WUtn>`76x3;yi#U$n^kBx5Jy#J?`F+uFslEhaO(9WM7P#gh$D-rcRyCq>XZD)GFWnSN=jbbJ@pa1D`JK9W=VmFKw*qI8w_rxE^}s?xih?e=i$ADU!y8YgTM;B7BXDRFDhFFp5#3l@@_PVc#k^`zmizc3dI|BBly+-(MJxI^}v2i$Aipoi0$fm#g%IYc{H_Y8PLzTO4AQ$F*!~u=5ZeJIjH*q)0r_~`>7+S-l+y`sVNw~Wx8`HwWMA2s?JE2G06vP_^usd^pqx<o#5J+4`m7wnTy6s9o+o-)wFaM|9}8!+UxmTONfPG0c6{gJ+UokQsZwnWhEXmUcOJYZ3g7K-&+FZ*(}!AMeNvz@5%s8p(Z)DY5Q#2_U+T4^+xO#)r5rj53oyj;`Qce&d#x*UmwX#84RUc%^DB<k@kM|de?>xJ98;PzApkIp8_&Mqz5fV?fW+x^iMa;lK~9->&#S}o1?T5HV=guL`pUAlQK|Gc1tQXm4)6fqacawpc+vvE+A1Mwz$y#Uf>!z^#wMd%6N#>+d?Hp5h_w*<lh4Yab-6cPS#f#nVd2Z55B8KoH|BH)9-vKwqE(amjuUE_cvRIag|CLXimt6mQ=jq@feknB;A?6AG8Gv`%zgr47vcJ;TuhH`VsWQ-J%>dBFzbO<eq{=-HN^~udGiGm?#gGq~DXKaTU)>CHjIyaqatkx<0wxAdu~N=82sEkVc@TVU#do<sRB;e)ws5&?b7Xa($2)(GM=^YbOF=fN@FA%ut9#8P_wwdi)dji<gi;5f8Y4TbvcTOQ^B^$dxqSWe!1f<mDK3q1t2QDgxm*ZN{m9Bhj)oqfvLz(l4D<!POGIGvp1ho$=DH1|XQ6T(7xns}x|tf}jh!!D%LT@hi<{duy6zD-?>x*>~x6C-SXC6NP8Qwh<E(``ofm9u{-d-P){=yY>Va^|qv_syvvhgDWICxM^;#sATj#Pf^uLP8>mLDE7L!Y({%*M4|blJy7okKd1MwGz1k<DFSX3Q8ZMb@wg~z6z^ae2*)2dHjL$rR)q~Ekz;hK*lguRJI$u+R~yemwgHC<gQD9Ehb2nY@j98=7EJ5vop4CgeA!;)XEKhxx^nwfwU=%=fRLCW<fzkb(0g5Cf^-021}xWuCoc+0elisvm(5@wZ_*Lp4`S`P(!RH|JU&c)A5y@|PoxalWSzuczso>$>}ZpFQ5Xh2QIq#z-&dB~dj14BlU$0tH>mRZY!mMp`SR92-OWH{*~g=t2Py8x9sibRtG1fUan_SRbR<$U^gC#+9EE&TY1Yw^4!QR5<^CZ&LrDUmZA>T<9BHSvWQ3iI7B`1~GOrLsagBD#6X`?YD54E&{A)g3Yd8%pPQCF@Q>r*M-uXf;X69l%kD{Dl<hXGTaDN!JIZC$|jYs$}97=2(E`@h;HPaN;{TJlloz@(>!b~oaPlueVm%4emT2He7rT&f`-t6PzkqUbP;Ze8#Ip8-2D54G)e<`z=$!SD6@&s{oV|<0#TTV4BNstXmqx-9cY?;k-uCK)*%ETxjoNPd0l1*J!^LOuUSsqo-5AA5?+^Tg)zxrs}`B5WcoMH3h@0BUdU~YqhZxq<>FhS8}Da1X1Vn2IO=&j3)20?Qu=qrGO)0m!%OuG7hi3TX!&{<M(wR;v11=PU};JV4QhoE*n%GY@~ExMeVP#)4jBTZp~=uv49G~o4zmVu735)UNq!2WB{J8qA2><oB(;YzrAdh6y<!U&Ko?<ZNRG$U1LSNQYDqPRnfOfSlE7Y)uY=nElJG669(fRTd{eblqjX}ad16R3I;ZLq@DpYVq8LZoT<v8tII7k^Mp@yQht(k}=ak7jp!m_S^8xA!auL_?TLW1!6R>cS2p@boMo;=YLC_jAMyUu{n3xg=Z@u+vtr>_Mm}W*uK3b{m3xA?A>bhJcP!A&jD5?A0}VI87)ql^JvYR|0f6wNT6$%$U@nfaLpumSwYmhBvWpg$o|Q&OBX-U7Wh&m41@)V8wYrDJwCfj1Cl&l<9O-8zCc;-TyOkjP=9P1jK$}+oe(eA{_n%N$7EBOJna-{Iz6~)Bd)p_VQd<h4EkJ(nEy`{~GBqI!U}k=A&X=<#NCcpL3fnnWLgilTh|gKxG)AX1d@6J~Cbt&`0Gp#9R#di-xs+qbp;EOe#4I6SE!`hhFs;g85@kz3~`ODd!Z$o~4}DlSR8v!PMIEUJnbwxuT!^`&Nhf0xb9qGw=j#6@x8h)pf<|Mr445yA2RQUq|jN4Pqy@H<e9!A^y!F&(BRHqmqgGcI2-)wJSchmbU1k#j)JIDn;xp1%*1IkVj8_SDRLjHEje{GL;?@xfE^Xy?xeIfjY`1KG?0=k<MFr7{#bQRmO6oLN@RnMn=zxp{4)VtLZ%VfeZ56juCN?sv4d;wJ4H`%7lXH;j^IJa(SvmUXMU3IZr4OFN!3pb>Y>Et^jgBUT0F`4*Z$8slajpB+;aro7&)F29DUClck+u?)gEbX8h93Wc(@d(zvQ=5|{&)0F`n&2@8VCx9^H0^S9@wSA4RmdNQ{TEQ~NOx*<{|*sy`}km|R!;YlgHKHtz9RMZvbCr$vLB{osytGOWzI~;!UKJA8BFvak_atT@l95>)qwt-#}mW+Y@+U_KmH4=B1q0Z!&rTRsL8P~Co1o&(N%p8cs!An&e0yjy8>rnI8%f$Q)mLJ8<H!wxs>iu5=keB;(`fDf4&yB7+*XZUC!_b}X`Kkelc(m~&C)+a%SXI#rYQ8TB-zHNdYYc6`zMB!J<F!tqH_s+!Z2;C}Zz#3JQTu(*aE?CohI2XK(pE{pBjZS7ZNL>=#wv5W@Om&Y;|C~TSgd_~td1h?I0+y7OVStQm3>R1>|5j<eYr4auzAzKyVn7$^pX@%SkMqDD}wE?7LbX^cq59C!_Tb<`Zk^5fC@r5AB`YL`$bIQl$wFZ(gM`eu+=lQXwzSCZzqOlnSvQR>9-njW0%=_7xS~vSb8{@$#4og9njTV`Jj|3x2y>!3kX0xmsPbv!r28P`M|v{Z!w%@Hd^u%;6fxHLE(JyUM<d#L=?NE#I|z7ws60rd}*uMuoWtB+6CJJl+yAaE&$MVXz0vVy+lkUicPwTN`cX{Rs#hM0K<k&k_71-rpoCNF-w1Xi$%!OdooD6V58~f`Nq)@=H+%Zc~l*g`*wRUfNDbhSSponP;B(tE!M={ZCUai4L=62CIPS(6jV)mjFa@tU5HuD3I41n@dso2d}Xe@G$r!T=EkUxBa<@<*53pSZShjnhy;g(03R>wg7Ll?$^{V0Q;Y15gsF?eu$OVwMFK~jm5x*B1bP;-rhM#7EP|?{>?wyub2|PRHoyS<8Dw_<#3(o&Zw;6P`xW_-(D>c8rbj7tl#s>uqA`LI^v<19V-5`tGzMsH5M;j)28o65PdM;G196+28p71!NKK*791mbrd+3`Z1JTw_5nDPyeOh~*G=x*%Q$SNa*e3H1@AiUhW+(`7@*Y^!Jb8S{O})iBikR41v{5MImk~bT=lwa+61*Wvt%GWnE1n;2e;0j%+YbvejLZkzO!rZwx9pOmXW$m7?(~W8DpVr)%NVp4ikEj(C_yTCk~~>DX>J%!HA%*P86nsh(**k}7`GxAS2+}boC+t?W<vZI3aAviJYRc-V6_&N`DgH;95o5l02Lg?u;#guM!TCktqcV?o}#)XNz4YwZVZ8C$*iebDbUF7|1+vQ-c8(F=;F{8a-N#bD&KvhLm_vvlP0pNh~ON$t3*hn(@Yf~+#6sl^0KSA_ZyL<sdB*d9sB12yJy?RJUKx5;Ei40LX~XiyK*<MGCHC=zJ^g}&WsL>P@5oYzfZz6x#|e$xDA}oj|gQ1_B#oiBc}U!GgOcE!DVs)eE3@2x7-xkn8X=DV@04LA`PI$@r3%tPGQ@!rv}&T;9$_5rLDZwszklORpVEK&odYCISL#YtM$5@U!O3_P{biYoe)6)y`OVzOaHVEdADe;c|rkvQ&9O31vJK@(!#6e>=d|b3<j7}c4LRbf;5GhDh@Ql0znDMM+4uNE~&T3E9Mv%p5N|iaNx(=caJl(&R(*RQ%2LpurwVX2vULz!E2kj&I}}owjLJ<R;E6YnH@5*wa8TR20u1sGbq&QzJ}yn3s96TPcJ3re`Y01p(Be}O~!8JGiJtSCsqJ4yWzLfl%JuANcUPA2ZwS+@NjH_3=U_A(aj*{Wn&K?lmtu@-o2H+4vUf!SXL6Ulk5%7v%(N(Vi-y#8u!%JIAYR(I7Sy<v^Jiv;%>>{h)`>t_+BOb<p&d*OtPxD0Tw(3HO{N8w!)|TOJ`tFNhE=GB4(E<z)@$%L=567tm_T+gg=uWo6`8pDV$wGlS?%_5W_{kTP)BKUnJj2L*Gab**uHteRb=bzGtvz9TuXDoIn;cCVNzdzjXg0|1X`=f&b^z5cQj*^d8<6{=<rm-OE9fv16(18<EjsU2$KxuuX7*j%H?5;9@=rQ17n-E#B42m4@CjFxUN1<YT`5oRkaWb`zvzrK^&|9h%M%SYUO2)?x|+7>4<%qYyD%TnRO3L3*wjGHf-R`}a<heu9me+nB4ZLs@B)pA}7iM=e!M<!q7z4E%qFM5iXlEHT12OubP0!8!?iY8pjHZVK4Ju4_L|w3jHcv&B;U3}3qfpk!C4rOG<Qum$x|s=ZK*n@FKEoNx-r5UUgLH*x(^<dG$I8+bMI#ce@3v9fcVTT($LOm9;MVQ?s%Lniale*y3-+nFNO`;C68Go%)+jCy6CFh$whA9G@FkiT*cw&gj9LAkHyl-IAsHc{Xp<7f`-eoVhaR<~^YR2~i3QyUuSvD1JwN6?zKB=KA>c2G519yI4CtA`$RzrEoWw%@#Hasa{^&qDbP4AT9d;suPt581a+oufmzd1_>x1AQdJrj|!6RU<N}7=~~QVIovQW32?cLRM0oxZWo0?M-}-<3BIi$E*}vNDfHxZ+7VgD3dP^Nn@3bL(nF8H9|IW(^Nel2<pq3mr5a270G6v5idH8=hr67Bo(>%!mMMz34BSbIO|!k!2-jbR&JO?|FR*V6YNJJtBq$Uwt?pSJr7-Sh!1E7S@(J{@npQXUj@6vljk~i#I!nO+jxUXRrIj{s3)0({(c$Zdb=*sVk9tC!xJnefhk?k-U0;tn0pioev;e`xy~UFSpMe+sx~D3wq=m=Um*}7i`v<@NvyziWah^a5IRQ(Anbke16P%Wcb#Gee5FnC9~WgCx6`ARIg11H2m+^tQjRu+j0Oc`UwK<VlShWV{<cyW<eM;%2!9sNu4NK{Z<a)Qn09H#u_M_v?r5{kHP*hhq34<*8til8lSc#;ToPQjH~Cb>lTkm3vwGw6&59W2%S+&ONp>-!cCWu{#66br$k@|daAafr&4s-ZwS8xRp(5UXVMcsBXoO(Aq^n(iQr7vk9NirwmD&ddLFy2K-Kw>&3ar>1Nj0fXRqYm+34cl;VT^T;!*OvtqzU)TCa+RZ6GA!8O78Y-NcM*(tMGdH?gE~8uJ-8>(38N1q!wTf{y3FU^~q1Vc!^H5b@9Iwr^oyrDd^YPhPIJgW8l@Z5_rp-GUlC7Q3@6+jgYO%8j$9P#NwVeEf~@%qJ=Zqgk9&G{9OyABf-Y^jsZt>Fc{5wM~#v5svkWn<8K*92c^QxJTozShmj7j6T9M)Q7n|F-SSjTdM<Ob!NoYl8Za1EW%jg-<dPy<BokBaHG%=e!V;0Ke{vcp?A5bl<&a1qi;>u<V8n!obm18|D=vst5HPx!e%m7Q1WnTc%efRlcd;JHq|flkM7<wbIMaf@qnwa6f(T5(T2HtZ1UGkE$?4!^Qn-XNdIlbY65<W2YD1mog~%|{$<)h^HEc{*k=1t&IZF1o)27s^0enH1(IueBUK$hL%RZVe1cOD-4rBXtR^qeOwW9h4C?NRh(u5ehD4_PT{A?6mQXSEfN09wHJS#-C(}pP|f*2!w7rER0{W^q$eiz2v+OWMF6(7e1`xkL?K{gm6j%v&fERadjIx|#CZSrvX++`*i#KcjZT)?;r*l<+5NqG;qbp?qW-d!1oHfh1p1n?ipv|~jgg6BONP5cb^#}HvQg032<+MpDW-1)wkjau~+ZIj}Q&3(>jA3F&}u#^tqAJ<jL`+AC0?8t6{n|<fawGj1c&zSPx<w#Aj7sE6{swo*J_dBTYfbXN~*^Km?C%#ZSZ9UT<=aNiK2pyvtS#_&0MC6NP>pd^cHpGb{edbxh;!j+wm)s-L#YNCJEMO6%E|Oh5kyn7muVP@THYBW-%%P&vLRM!;&$MNvx!>DcoN$9>L$M~h?8V7$!!b1CKxV*KC)FvFjnvDq@&F!c(GqH=coVWli%J#r=Sz{I8+lKED>>rWDw&msh=NCB{0SQ~7PZ?2TW8$4Oe?&vy-R#si9Ik^XBoLYGgG8Mq-)Op2$>spwHJqd4QJbQ0_d6D%JL@K|51EACbWs44UHt_NO~z`$O)CGnW*nD@N;LoV}SUNzK8d=(=|PIJR%SoH**?J6p&cH<;Y!;y(G1emZ^h;Eg;TxC=Ldd{ehMBuW3oYW(n|fr;91&Jnp$e$+9a$s}<Lh{Y$+gxqe5QfPC+F@ysav*8!X|p!bH@G)C!2Ov+mEvtQ%7Sojp$RZGsYP5r-Nu0-Hx9qcyH>}!YAJ9oErRACe0<{TxhfW)nNiW0CJJwqU5mW@QRcDj+H^LeYG6x?73e52GBH>g<~TZu#*vQDoyx*uT1wQ+tmf#tE3n=t5TDB}Vd%W`z(>kZmPu3<UaoQ3W$pbpq<cgS#?rO5u>=gM(N>&#N9<?GU*uKYJl5r)?=x*j~c$q}unfT8X-#{aDb{55YqNMm}+f@B%wryX3|0MFK`gMn0T_IV&7ERldl>#%Lw#Fq`prV5DQ%%3(L^+9Qr={h*+;%y)_PYs<Uo)EsGqiwa;Ixc$Nd0+}E>xKd%eR*R8sSqX_mr%ynOj2uwcv)(8XC!RPOzscd6;Fr4jkaL6Qw)e4*54`AUpOb+p|$$$XGIN}0rV9jjr&;7rfp$T_kE`jp52JT%<WGMPYBVT3+=uXR);GxeyCRz1f(1U2exB#dSg7bQ?HUYM=(L<H9CBc?8(fhno9sKfmA~RBCZgI7NdhVLIFO3_oZdLciIKsnbPscRb&m$$UIQiozHgXpb4r29j_+b0mp%J|1;X!lA@|UJ8~jeSX04ZI(Lef9Nz8wKlJ7^v}dor^iZQVvqXXpKnpaaL@d3Z{h)*lM<O>qh(hQo?7&+9+V92vEtFqo#D7n-yE3%APynf=BOiCV(&*8mS{N*6)m>d4cDxCk!r}l7-tCLDWE7My+-qT=D=}^;qA=W;u8)DMx1yqY9jj2mAz}a0jJ}1hIv7{IH=cx|&?z=4&<J!*k}dEkh%Orv@{2<VMqV_e>M4f(QqXzQx!5%i<fnlV$g>0_A|%-6*EDNs#8P<palD%zg)UDEm@fm{m3z}O*BoOOL&j)M-*NLTUu1srAD4bg0eU>D&w*vgX@|5Yd_V<Cf|?~dDGgE%eys^1MA`T0MWkOXbq?fZ`sVnmk)VQ~oETCGsgZXz4#nb{_JV}_B(zV8>a#Obbfo#M@RaBLLx|v2qT3sh_`yr=CUAs+z7%4l&w^tP@Yx!&<OD|+$H024`gTWL^h{nnt{pzVV`@7vg#(7yjOTQGEoA_h4MLZR==zOZnRj~TlWLCCL<jbAk`h_4qPM<=YEmD7X`JEU%}+3Aq##NiV<F4=6+)!W>RCQ)K&n0gMzv@Xla94`+uEm&NoXSP(_o`Lbn%S$h4X;}C)uwbH!{?u>tI5?cA^D!7+=3RC7^#<A2|Fw85-BX+hE>``@F?S5qKzN4WfHZp68NBC^Hv<1@uQQ!oz?IK4o~T!)O0GIpn#}0uXjc2Uq~KGKWRCvKRzdhP$L|mG(JzB<1LP`<+Ke^5Rt|Sf*ndfsI)HCY;JA%TO=wztbgjdkNL|<J{iO5qXmjT(7ugX+g`^1AdfhV0i#9%UwKO-3hH<^jmWIrj{-ualL$5gKio|cdSPqiTdgVQXG{cWR^n@C!;BwMLt-Qu(nLy5&-v(N}KvVA|wCLM2#0^j+Bq;%`=3rPlc^0E7ByTHp5b!XG5*Z!HD-o>`@cXyUpH<R-o1Lq9~S5s81XsD%z~Eq=e`Lfg(%$m}E_wB4QT7`+asmb)W?>%vAFNC|@!hz~3no31kH+L>1VeYtIay*x6o7a`zleydax5bXFQL8!H%*j%?6oXiIDHM)~-Wt^)T6MQRFjnBaAwnw`NX!My{wn0P-<SRQ}ST2l;>efF&uY^4<<loDb>eSrKhy>|Zg7D@LvK56A8pp+&&?5K@Wc2fRmqyP4?i?|`hWzSYntD}VPC#+Wd`xkO5feO~U9>c#u8z4?F`W5w-WI6DInsh4KKO$(EtF!EOW@~7k_#3WhWFjjVE=;zs>(A-uv22InChnIG;-!QTbBpbPD~BEoXj3|qgvjH)v@%2E8>P}Hbk`uqoE0IU1C;tPq5!&{><kaNHO<K;k&#o=EE)T8zGo7aHGu1L(yGlS(hqnl?(QZ@@rha~o2pcaGJ}p<IX!j6Ctc<~2h5}SGFqIKqr7spo&yErd-&7y8oo@uMM?DtVEA}Y64b!0Y1_AKvCyBE+RS0D|KS=W?rGHgp5Kdz0WkR;;36$=FD3&iCF+FFTby(NMPd~2D@wN_gb+$D|FQZwsRLC;FJGe^JOci@ju$(iZbz=%kk!sY;LdGDX^-Vlhe}f*#+P7V+XQ~FCPyZ*kx-~pubefcQ@8MJ4Ox&V9tQwuL`*#%t-<ADP88>G?4T+B*9tO4px>akOf?1ry~J!)xTgu0Jb3qv87&^`|DO0&Agju*Y-RQANLMxNP_+SIT_|BP>R6^+5Xi<p<(<|7#KAxm+FZ+=Ar4pDODMA3?~8lDHqHc<UD^FL+1+e|!Te>XI8Dp_NdzgnWC!3i_I;F5%meECr5J#tWn>Rmw{`cHtp3OhT6U#{OshL57Wmi6I>&G&h7SO<j0$P2_kY84{E-S@+uxLij#{HeDKbU~EDMe^2lafOP@0#c!83D6z#ho3GKdPODIbS>=fzx1!;KGV`@Ts51*?>BK@LYk9`x>N+tgz}G$(+~6T@OLyxDvGt^G;l5tL-o`BQF7*lBw?F!oU|`Pl~mLfDH3z%4Cyb6)c>4v__}1{3foH!Gt3+Rd!`AuxkLX7^Wk;(dv>N&!z<NO@t4hWP0!-AL0HP7;6KFxA4F<T|Lo*L7|qa1c5we4HsXPNwaJbi!z+nu0zB09o+CT<&goox!di-VJi48af~M3NX5?rZWMwT6xXig0i<$xxfatOk<y^Rb>I#QUtJd_Lxmg8EQ(!el%BfOmgkfBxR4(Coflh6xo=xR)p5<p&2FwNcCXB&WQK8#_=PbPb6o=AlzRweXt!4ilPWP5Fn18)<*fD4W@L|`%2fO2hFS$i~i%)tTWUAH3Ki1J_KYc6^=O}E6A>VoeQYgC3M<s%wBc>%dBaA3~eI$TI!D)J_;>jG#>{z<6YUS)v|x=vsN7^no#v#pZ6d3wP`5k4WmtnV8*yk>77o7{*KjQ)&1ke5>A5wuv*D5Pon^0>NQ)ciWDSJVW-U}s=!LbX2KOSR^0^Gmf*@^2JB=^#=+jko(jl}5!Q6AW}W~ffUN>zaho$tOE^JMJp7-~t|w^OE&*Dx;IFD&zD?7$EQ0t4VbxTV%ZLN7>f!(bywo1p`Ep*Q16ilf0N`Q1qH-gmLYb<f+QihO=C51Onmjc?vunX2nCW5t6P;Pf5s^d&d+EGR!VZ{E!N>FnARziGUB_rPt|e<GLs3;|b`vx{ORFcwPDAivTY$<e{(Hb8|F3ZA7#qs5OO`$$qs6BO%e@W$J>BHatYae`C^2-}h(lM-G<*{#9y*ifJUK93vYI@lLzhaWc3GieawQr*v&?D<3%BT@oxBivd9q+t5W+T<fl%1O$`=$~UR@NzAT%#Og4uM%?9!xfwh82ORDYer5EDIyD&Q&~t_UV<pdR{ODF3VX4X5%n^J*L(=E=N}^n)X1U`hteuerwy6u=8E0flL91`xo3@H)md+lG!-a)I*sc}@Agyx(O7;8KDr_XvOtBsa~_Fj`LKgJ+Kj4_9oQ@fhqtPJBS-M?>B`dHV4Y3=PrJjcvUkaR|ryr%?STpf#3f##6zG81iZosL(&J+23e4fb*wlQYRX;%DzQjV0m;}_wB$b20kqA_1y1(KOd8uA9<blcn<hLmV>_i(o&vU8yTx_k}i-1Q_8!a?{HWwU_t`zm}(B>6qQP`$7r5~KXu-<k*olD5pB#wIVLCTnm;+_qR+A&f<FKs^Jks>IrnJ{QdX63D_Z!nC>uuc73C31PS;t<C>R4!fry{J9%q_c!zC94D3%gRBwrx`&VG_93h^Jm;%DQL$(G3=yO#{q!0Bl$N*Nhn6oYOa*aCFbn9l^AD0FUXKY(<dFnwEuxY|I#*vQ82+ox9}8yxy%ky8nv_<(&Mcs0_XiTRKgND*0*cC@Oe9XWH&&aH>j`}FxR^XIr9*h&F2C>(5pPu=uJ#*M4qBXzeOw1_If`HTyF08?*&zMrI13kD<l7?~d%=bnX#YSPxmZ6B%gya0HqSAgJ*cLE&NlUz@7oqhlFpLva{Y+T!TbMe7pi#t=Sy-ub2v;z>eN$IEoNfL3&Vc;gFT~@u-((#2Ryg7r*pm;(4xE798_ao%7Y5`^hXTj5V5U@T*LA<iLV95P=-&lFcgx>pOPF<kR&ITMubYx;45B>YFIKXms{D$2{{&j?Xz)k;KZXq4>#-JBrU2Oc$iXat%-5rb^m|Hv-H^G0@xz-Z<*svZjN;rV^-MDMau>5cLcx@FeqC)YvpQu@;hwvN@enV!NTxMTQp8K`#b*2UD0n-*V8vocVUWViN;dMhZ>@bQK0Cdi~Msp%1HV7J3?1gC`6E{*0|J3GBpVqd?9~0YhZp4s1Z2COGl)wtrkm~049H#K!6I?f4k%`zVog-%dHtqgv7Dhet*nnJOuOhR?n@sQEXlqK8b^|&n;HS~~c7D0+nEz7~7KUpkoNgU0_fiW0%{{ImBz57!r3>wk5&1mwP@yj|apNV34e=N*H57W63e(SH^WdBKwX<MUQg{>Qx0mD;alz|FGubu~^F(XNb?JdNX0)^lkaP7VI5U7`R{xj;%pq@nMLUZjb@_x&B=3eh_`6B|8n|jRSP<S%bnt;m?}G`cn-oH4WdH%lg%=(KqZgOM-D5d72XlVS_DaGf?@?a?<tZ)9{pt}Sv@9CNgLUUX%p*28wk0!0NDZsTd%lBnRip1&Uyz4TVJ5x)#(@0dUpyBN+yhazHpF7b0i-z6>L0ShdicEx-GG8e202EF5BS5`!2TY67LN#kn#5f_`fT-yV9;ki&%wi<CaJ~mp^V;y@ierYKMmE_Y(!PSBhs&=ke&G>GUp)2X@Iy4>4H8S>cpl2UI9;`gIrvrXS0sA;y!276{nz#0D_|iby#pi!KWnUC=gP{zIV+eLuI&DWg^9Z+wA86*g`uYgj4s%rTXU}*vOnUEMu^f+!nMYN;ITG;c(Sl>3Kj~HCAV~9Guq0Fm<%EE<ZwVMm|WV5hS@vkch70X}RknOig=1nDT<gzhh<jc5=X_ygl&ULBmmyAX<ROTFap^(LcIA_+~<5B;}HXl8@s~f>9uGqX6CsEKM6bxV(Qsx)PWruoBfw4HhdcD(1-Y1fn5fh)nyKKDvDdW`jvnIckH9fbmgXo?VAUWVL~b^hI2BJO$Y>+`Dn~Z=;Y|;xpw6I#guC&VaIZ!6@&*qaWLHJ{iJHWl@;127mHj7_$;7V!U7K?QX+0lm+07@mzoCL2mL!@BRVBD4QPmC=s3S@N-pRA&j*$WCQbSWX=PLS#df@?XP7~`xP?s7U|ED`$h%uLL&g5V}nVv1a<SuKdIbPec~u9IE7Xl7vT*10+Zk%%mYSmptdwvA1f)oD}A79O}p`Gc{q#u2Ekq8gQ#P`65)^+=8kh4MF1e<4Nvw40*OZAQE2^*e@Ed0L7t5|YZ2MSD`#1P&61?Y7bUWs&&ThM<TYx@Jm<p#PUz-#{Q_RA^R@;fQw(%KS}a-JMJRWu_h0W`tpyIg<|+10cOzV2qotm)yt!Lpw@153u;<D1S<^xKcs2CBx2>6;{^1tf5{JILiH8Cfoa_$9;eQ>%)?y!k@ANNecY#kxb4F!_=M+KvD&>uy4C9&IS@8z^C-`@-tCUd#mH;6_Upi0V)A<Dy%N=C;=$VW{@EpA-FC{#|I+mz$9fYzD;Vzk{S;VDQa;<3jYI#?*06+npQuj2;5}6acV<T`1O^C9}V4Z07WXk8*(Sp&$&&Z5EXV-j0AvSo>BZwVV){0R{%=6E2&1T_dU)|!w`{7t|Ak}isUoZmVTwFW1$u{yOjBejIwR;)m84lf}1;jXg`hj#}P}Mgkv!AMU-hVL_HKEhKNyNRx9$>dmbpgo1$E$&CpxwKPw~jZcpL&n<HjPsFKo>D^S9=IXO`-Jgk(}yj&`C03&C^}k9-O3Z+PE(PO<y=0K;|cI!(3bm0|lK9`EK?aS#AIWRPWijTm$7pm-GU1fY_b9q|1zN_lZT{2mRpjTz;gnu|==II@#M&5+5Crrekx=!xPrNC!f@2p9Q;s=N7G#6ak#2QaF-~-rzjGOf3N1D~|_BNld}p?V9}%NY87Mv#>7_9|;sNOtEKmSFxAfXF@{6X#uw8mb)-itBhEfazoNI^r8BxOpo-9E)~2+|2mvBpR#rUGnXp~!y8woHHR8?$EiYbe%p;TEcKS|gJ`6$7>xX$BOm*T`wX0L8ig~e=KKd`IC()*Pk2jM{)!2bZUNRVxv1`6OzXP!trR0JXhW$s(t)?pr-I*lM)vi)bPLMu;7v`<Y_1l@l`+K$rS~AY`6nsCHahvx8g(=jNU-Wk6G_51+Fr}hThD7urRFDhg>*CXw|($<_MV<?A|w=`+ShyG(ZbR<Kp8>~tSxSc@Q^Jv(~>1EN(o=QGapq-#sQ6s8x9~ZD&k2W3y^qc<*$x1q?B2GMa}sxC*EVb!WDbdaHncbV#+Zu)PMcWC=U^&313dEROTm204VpxxzifBFq5xs>jw%~Ib*s}d#sHRbtPoN`!<MIWwHJ3N5^ev-}Ft;76VoFrCU}aM6V_+4#Nk$7M6Ivj=)!!k;AnpGxI6VZSHO~TLmDQI?@!&nV|MBy+XTS^fAT{`x@DNVj;q2tI2G(h<!ef@wh_EM?b>$cywAf{TcL%CPdK|NiZW$I;9d-gE?b{%QNMYP)P-yvJo*hPgqr^lZMfLio8iy!;w9o;RXPN{$b*is3d^<(Iqv7<=5dFsl8e3y`Gu7Abzo^d?*G*-sfL}Jg$_T`dD@Vb-$3*W!vjpU2aDvP_0c%{q3a-E#S{3NNsN!VHxX+U1tR8Iu{!TXDVf0Zxd7qU9oqxcDuL84a4#nDpwKmF^D5A5br&1#0lQ)su6pmpGkLmNl_c`U{(rol&1v2RPrfDEwKI@(FV<g-z`+NLk(;((IP4sB8%|V3Zb1VHV6P2%}l7+AAA8s92!1dBFNZ1#W>K>HJN*|Nr1k(SS&SBqGHXRPwz5#`r~PfGII0d0|$`i=F&9O|BB70e2tpHwAl5%Jhf_YC(U=_#{P($4hMalVWz6b+t6x1zEZdFa(bbBf~#Q40Ao@^4g;6H!(~Uo{)wYW5HC0GK&%Z7o+0$tE)3*bpQ8oETsV%ia|RpLQGQL_jK9|OgD#}iRPX;048e??Pxc|jH5TTW6ocf++)t@oC+wRFOaBdDeic)MmLAa3;Mrcz)rgH}K+E0IzX~Q7t&Xf3w3mxexeHEkJNZ#_kl_`%NsIQO-C-RAWH}wQ3~7Cddx~3iA5Fp3p$bH-Xluj}EuGPC^9q5v<;X6_)EgF%LU)ZP2i`I=4l>c^0T6YxU1h}LArY6^I)8+{xkiBbEKDlr0{+np)#04!n}qi>?J}Ir;kczHIN3Tpr=v3^MN*AJzvx&NMod%b!F>oS1u_#IenB063`pk={ZueX<18)<WY$rD)5r3s=<-d=d(uFsKq6vLJq@J(_KP9{OE}p@P$8oGAwH}ipn6us2FE&TG&vD;AQ<d^W?7_M$LQrFe`s+VvYbxl%9prW(S1v_I?*{JgG()Ti?obXo?rW{Er_FCJe}p5ielL>{Ahyoen#_@Zi7J3oiq>KNkQE1*u#E=OYGS#ziW2bw-a2oDgpuy$?&iMfBVNx3`yxe_MMeGxzb%QY8oVF+gqf~)e!H@3Z~EZdln=n9e{LJjbfehldK$hc$3-G1seLAl!Q}>p&=*!(2cop_uDqqAQKt3X4z?b7<OXS`o~fQGwO<HN4O!%P5hV{0xkCHvH-MPFX5+yP_~o}AJ0_u(Waol(+qJntN7k9@g8r=-8OJPQ5;z}0T=`spZ`{J$?d{{?rd(K2xexi{M9Yj$85G!AE$P3Z7=E9`+PY0E@{w-+=!v%ae(d%20j|cpx4xndhq0w(dRvEd|F>#6wf0F5K291ZM(Q>$9DUj43p8a^C(8aF=(s@mb_M`URYv@W#+N%>LK$o25<{w#b^0XApAmA*Y}RYYtXv10Kzx6MSEn*@<u7uoKooLRkR#cXk1xhbEh2;3ST;J*X{@B9X3Ac%Z2jB*@Sy1ir+N{JzJ0cX7-Qup1VhS&L%PhUv=E~*f)8L9;)CqAN=t09UK6cI<Zf+J`%KONvl*kR5EoC^Ntz+@GsLnmHRo?ptb_eC6G(_a{~$%WPaBJN5j)jREE;0w~%XE);QM^4z`+&4sxC~j`24i9CMHw=A7HF&a+-Mn;$u980vpB0R&xKlL5=xNj}rW$Mc_97E_b9UJ><5SVRdr(&=m8GzowXpLAqf8`e|WkhtM&I0=t!5UQD96Iu~;|9Z3v@pMn@@%f?s7A75MkwF6L@QnLpaqS{+tGr5k&Lf86;V_Z3OMFc@mhRJ)opEWbbj{W~f1~om+fX$+FzorZM&I6gzFMgYKswdsp0c3+)=WmBCu_|5ldAtX$b?qZvV~a&JEd4FO`~^^+O-2j?uhnWpYj96tf{l8beh`vp5+Z9P>z#*eAsN8Du~bx1K9`Ygj=vUooRb+{r4i=#SKN*7X2gnXRXI~u-c=0{aYR4^1V$5n{S_@B8O><yVtLH4mrv%6eE$t8~HN~%ZC0HcQQ<(It+Xp@bVJpB~K#-t~`b<+j<UPiFL$f+j3D|@$($>pqZi&Z)%u$7YoqhM%3-xEnI%HU~5l_BrncNhiy4@AdHF=>{JpXSOV^Y)w7jwd~fVN8m32GYtHwZ3zgCa(lK3U>5lNjyutl1CP4ho)#4eaqsjg^>8%?TMhAEO!4`Vj{;vK8?8Mbl{%fr|`7hkA{0GNXT|Y*jm=4Sk;%4)}UYRIIL<#t>9$0EZYDzLB_aj6h`9VYfH}c$oKh@VGNQb9y>9389Cmar>-#7mZs=18mD3(5=KNN#+@MtK=7t=XL{dXOO1I!S=TUbL42ypypR>*l{4oE2}m!j65u~iAX63igI*p!vCh9cIl3hMWLocxt{@4g}s`e4z`<c#kP@k(6CPU~C=I6%9&&F!sxZX8cCdrzlNnfbXHWdX`$XfN>LwZ<u{g~}ySvmwDfhCKbAmifDj?Vs0#Mt*@Ygyb;Deg`SYwQH_1Vw1s-^=cA(ujJN2#>BB^`gi-&G_-?yW@%ZlL3B)o2Ly%He0UA<3JXjSxMTwf*vz3@5Rw8GC(X((U27w7Bg7*@CA|?3dWu=V$v*0oJyJ^fEKIA(6F)*)x||)>vLDi-{()a?xKVjh%Q^>P0!tpaLCT_yFo(}_7V6*O&S04^<r>S4Z#%PPVbl1cziZ!K-;)Y~dV(s1-#2p3Xu-c$dn&087@Zj2oCFnrALl~tH&~vCikDm+(5X30#d#C>cDotP@hXuD`NSu5xJnQ^lxmjfVIu$u#p09ret+0LjVdj(!(OZls`>q}<CpLo%^McU$&9Mk8oukRC_$q{3hi85LTv7n8I>OZ&_%rojshfU&I4BqFIDKW`?-Rot83#`oK<MJ1J*OdT2Zuxx9pbO0V88M%=6v)1v7-X7{W!>KUZvZ7MdT8`YNA0A{dvAps%s}nK9EnH-t3ELL(Wys0JfxUjkcN>mE<_(<#<%|6jR33>yD9VckPJYY2wX96G^NQ4>Lz@GJW}#Qf&WscFxCp$EONLrkk}_-Ji+f@G<F;77K9{KI>E#!`cVR;uZ7ectTdI{2_pf(lqIQ9O9`f;jGaMy17KDD8<Vv2-p7IxTofgIUXUk?%S!Iu^em|02br&;-`5@FFOr^p|3|SKCeKLtFaQYLmVdqsreXh3sa1K?#Jr6$-~kPatg^T{0zdQafSE-5E3;r1x~wX1BwU#t35gBd{Q|R`;AtICBh!0f&vlrmqFIRR@K&ytz(A0gg$XwLh)Y_;M32Ev{Fv=`pA@QphGZ9@+~s!W9d!;9Q`^8*@w8<Mou;7DX9z<|q~^;+}JiMm?&npO=GRWOdgAaPX_w1ODjX${)wjyBEUgQ~xOAfSB+D<}9Yraa?`jQzb)wo;ePVFY<dz5(cw=!=;V0&(g*vqa7SepDt1$RzrUQO&-|x5%i<n2dslSt-s#4Enq6oW4XU?Mz9|iff%A+8>tTI`MUGQ5Z!vts%z4^zp`-~JjRxW$&8$KIn5swpXH>B*Cm5R8nq_hJ%Ow1v4HZhhT&CSJOv7X(v<Nx+1rMATm*b1BA6^c=MQmbBBJ4ANle`3M^`_nq;bO(@DH#gYB8ynfkO0=A{U52;r)PVD)ZzPE%smvf|yNXeVz!d7LRf5!(;TYT=rKoc(#;d@ZBaJMTiDZGje3UoC0jlc3B2LO6nk$m>x-AQmYN*yAPi}u>I@96doMXztwfFwVu}K4{{lVM=SyTCFLPY$((Ik0Mf3FhEwoBz{1q8#ZttW5D;q7iS=p<=dS&cCdVFnVx8s?b^Nn(N~S_Jo^kZKou;UVhl@Z%)q0{v@P)WigUwUpz-MS;{eLx3zuTCvZOA3y#K#<C?2vN%4k<pGPa0~#_WbePE2LA9QL@6<;zmjs!wq!@dzxDRs*9$V40;|0rwBxeDMm65_c!p>1XYx<-q^2B9)`047y*Tl)o{Q}sR`P9H~|89y7%T@9z8Nt@2ZwX9KOU5IP$Q!cD6oVGxUJRY-SMqUC#iBs;}rO)e$>?gj#hgF>4*EsrTs)Daa}Zo}IghkH-ZxjA*YIM=xIMq2~DY4@Yr_OgGr`eiIlVq$LTELZXAT*tZgdG)W8gRZ%53!YWNnqLp&1+<Xuy0~n7R!^p#nFOV*!DuwMis@t4yK&lQI19>Q>&&3wnkOsu9abG23<!D^%rt@c%54?dz1$sCPDjfBpJNW`6@AKTznbKzN_tkI^;4^^w%_07Q%)ikb@C^eIBIzxJvnP*{W92Qa8(Q-dORpiCi?BB{wi(a@4g002t@4*3We!5o-s)$4yDyfh-{kl%3g;<(SYh_%Edv&NuHZ~al=df%%Yf|`FZR|#ls&uUX@<m#EscsHRbL?smQ{%|q4N~)yU<%y7)>_ynbs+#fN{11I%#J1x<=!ZAIF3;YJ5@In8`K))C5qG8CA{tGAfRl?7uYii!Mmup#{_;qRZ@xzx)v1^x$M*u@%YW-0az@zQ_=B5~{yTaS4kx1G+`&bT0}wmcTAoTt%Y=@)$xKA)&Jb0k>y?xx`r{jqPhV(<*7_hdT}NsU!2$63P?-;>p8|0A|!9EE3QrZ(cV{!+s!(nt6h{u*~%<GfFvuFZ>Mm%Q;n?uaJ6#aKM0S(Fhj>TT^yaU}-VAj1byEAru6VY=rZhd#3~r(f#SI-Ib$*I0FgK8TTDlj(=FW6ssqQL`M5xg6-N~;S|(s=zQUcP57A67)Pw+1TK4cXOFkG*CE+K4Rmfy(ELx%3Z>1H7W2F&t*UX=B%q3@fWjW6dL)zZ6$}1}OjJ_E!6W32nM-JP5k)SC8||hxMX~@C>~SPNS<|h%jGXM7_$cUd$uSB(tP#5UJQ`!v#hE+G8Lu09-E!rq;w(pn7Dv@}<zD50uF5S4b8haKbBJmog-I}~vrnioM=qrv?X-hpO&a(jw??9!VABHDB+{RWxC2ig<?$IkxKUol;Wb;~1lHAFNKZUTe<IlwIlI06)N7;3D_OEs28{AO8<)sPc;Aed&9ogL&l@}NLug;1>Uie{7@2YijMAH+nu9g{)PSr_Pn+nvGhhCAClZMJW>)4$k@kzU*j?Tpi&%s~7WsKABV1*6h1yU*o~#5(CvkbVcXy?R5IR;DMrHNTNYaf*u}r_qgJML*kP`1%qu@s9)&6l;Zv&EnW8<#p;-HC$t*B=q2kaLYTH@kB=|(n`r`E0L+l($ub80!gABnr!u=DV1jDlXAM2(>&)O_LvPdMi}#I01Z$9ep72#-%0aE~B}P7gah#pzIhH!d}qakH$K=|ia4F7^abTp`qO?ht|;ZP+020$LdP(f7v*Pae6^%4beFC3m;uP?3mDE~pp6g_-iYR%}wrkTCC>><pp<tusuYAkiB`-%-nIc2He@zD{1bF(Zb{YQCUofbutMUcbRF)Wr&5j+%7qYwUXyh(~!Wn>Fi51rTzopp<tD*or@?V?gI^u${&}7a9}&%rT@^RL*fQNIv|x?IA}451<;ZG??>%JE~0Jui#>LnO(R8#RNl_Q&!{Re$P+RDB|8Ii`?Utsh}L1r%He<i-iaUjssM@Aqy1+P#(%o(YW^NWq;3P4x9P*hQJvYhjovT%H(@qN*@?6$w9U+A%45d{8>m~vo|nmjMhw_FkOb}h!*n1Egou02ArJZ^Yaw25UQ|TEz*+qEBravx8Muk^>T_NOPLo%e2k((riP9KbX2cc0zmLidTDc019m2)F9>YrW!r1O*D;fQaKoG*6uVB`-R$#kxU)CP;YN&gG`oA$J}r}asoH7wDVgV~V*f%><Qx4>2rX1*7S7QzS21`jEO9C+nCg6fCSAUN%Fvc1p;SolV@;%S^rSl((pmGz8FT(1q+gPwhz@EUYT3dz6d#cJU;d!A?2Bwn9ZAPC=yEGnFpNJJ@Z+U1bV(9z)5Is`V}{5Fvm`voIm&<&@k6C_;bOIaBH;GnGuX#5A!h~1G><#!LwO4`)tiJbXz8^x6GB`m0vF#X<Flw$LyIq;6BVvKKF|_MCS)K+9>S9xAi&)wML5)oy`jj?y({hENsFNC_z5sGwDaA<7z?}D)5ir__22x*zV>xF=_pO-r0ZtlU0`bqgp%|Lv9HdPK9kquw)kMAY;$I`wUNM$9V*yn_;3K7y)rJT$f5#Uo)OG}9Ay;YG1?!aO?IPCd#{EC>C?yXMOoqD-w2CHXw?8$;w4RDb#aV$xn+y~>|EfH#`%iU+VLCBe(ki38<G^ti)98NkW@@z`tHDUZWT(-Z6d?xb^v05ioRjolU@Oz-6)t#EJB^S#cH%2%OjFhQ14)A4icV<eYXKQXM0j(dFwG0M<^fJfyK(I*jA(?d&|93Zr^Al(TILgz3MuDN+6K8<4i;vEx3(Nv9gc-9<8v_Ln46yoa)xW3^U}X)h9y4f-Wu55sx-J+rm1W;C*k7reD!DNCaXuEWdsu@C@|kn^nIT>{!Mtc1$<Aco-GnavcK}h_wasig;(?iAfGX?8K`RD#H2drm|zR$=sEsu){lKERj_B2ARg2*i>;w%B+cC2|NO^d?>2}JFDUUrieQw8%KZQkyKDc07{gJvmyk&RLEd{uPs~43@=F5M2x?lCrw>e!3ZEEl*eWJY&YNY?{y5;03SxCw_zO>#^^R&!yXuHvb5#MTZ0?dNx>Y9FAMDv>xXC8t4$%^4y*zL4GGLkSJS!Fo;r^q9I!^1%At$|o$9|E0J_iD$N__Jf77hsJ=S$ObYplc_R$?U<J(MH5DkXfoT=81eg{hSL8@V*QrJ%_46f#x5jJy*J&u==m@gkq({VrXmq|)aOx7+NL%wjmsV1>OXdy?rilzc7QFGq<m}P`2NWkuSe5s>2j5qGqDWccrlrU*4$%*9_JAnG@<L3TE^AQUsG+jnv46`;kQ`4M6$Goe3-)jhD=^jnOxsZPB>Lk+ej~gNwFox&?xl+LG^fjcr1z+7)l1+KGBR?zUDnpk;5PEW+IUq+u-e#pCEi+^vbdu5G%)uii>;l$+1w`g3m;?^Qv1?&LiNg~IxG#eZR938z;R^Fn2P}v{UD^CA&7?0lx5=49dbH5uOrW1K&woz@)yq5#K^&m)OcH-Q!0x$ip`ZxwOn`1_ykxf)03C@<W1t>s5;-K=na|63=y)%2Vwr2B{GgD>LikcIq=MiC2579rz%Y>#SjS7J=%D0LiZg4ngD|mLpaTeO``x14dqE6GROg61hHnM$VU9!{UQy!9*wl;NUdP!F(UeZhYEA`=Y&S1EcFn~NmBH2uQadO^A1wEO=i~PEah#JAMe8(hlub~lknAi1^sJQ({ge*L<oL;{CQZ=bWPx4VveJ6$5f?J^zw0!FUL;LaT{fw#cu%<-G;5vm4^rwEkZ2n(9i8%0>%MnHtxbL(Yi}BdTNUXv5;w?rV_A59M!N4$9idL6%3K+~5KB`H<QBMIF;3LOtl2+08yrr^x+5rSB-5bXiXr0g-bgBXy33ZXcp-PYSDYIOj93?$ZhSz}CH`e;BZ!c6-mx2ec1&%U^y1jf3cak({;Re|+SEE0(0)c7wE;kl1pxa&43-Jf|FmAHdM6M@V3TDe=g@=5<w0qS-{MK9VVu+fI)4ZkJ^*cq+T7{iNs~e?E?E%F6O!38#9OC)L-oud*sDd)@gl?_!XG?J4W^HmsCIAKv@`O1hy3&<$)*2G|DgnC0bl`Z0Uz1_m}Pv>J@??dbM8ghEL&8_W{O;<#WZC0ZAN7*$tnyH(wUS;dwt*XM2{zG+;(=7D=M7h%jLotkB@3w{>Bge-9?oe<%1{!Ap{E4F`x;H_Og*eDnN#!f_$|CNeTc%1%o6_lMYCw43wH0$f(SZYM;vp(iMnOAC&|k6Eh*YC}|~ip9(b}I2CL?%#Vsr5z$|;L9`ucuuGv-mx*YiNLX%9*H#GlU<T0@A&6BbPNu`jOsLY8%BrZlj%~f(<Jh^V$tp&H)WyZLSfY=KGjLQmmBey11IA~=oS6+qSs5K!-kY%vS-Rb*m7&|q^MVDceNWq9WU5p3`sj||!S}NN-CF3q!FAZKt(XTNdy5%OI`3c}Ix~Y&7OHU5YyfyNz(^Z{Cu$hQ!GdL}$1`~}t8G!&CtcKL3%lqvA*w(eDzwM6IXkA0J#K5Z_`CM*@$U2JSX)c;IWAur9x3(TmL&=}X9U~(2)l4bn3zPY^9BsGxj%_Tv_R1<$!Ej%_KJ-_q$g^1Y2b#v7u+rF&?!{!Cw+NDssaV&;Rj=TjqVhjtu#{mm&<E_SjBLV%*;%9Ov-NNuOAm9M1e@zWA(zOuuwvR0gmX5430N8C9PJ1FxG0&pw>1-L#M+cO<amA*05)(OUGqlT()C<RVj+sx|=cvTs+nx7u2teq{HKKap|zY)Wzkp?Gg1=Rnn<Nd1N|7mq#4%11P9_46@6}C6X6&mhIL>YThCYSH~u5&w-5tn_sb8OVL`YF}L{4AF!Z3zhvv-D^_V_4UwHW$&`Y=wfICyUiY1xAlr6ov#IV#^219!4K~l%4ei+FI5=YnVu7Ob&CbuqrzP%JRrSm@C#k-Fs&_gQdlHj>DZy7_Lcp95L_H{DE(lmvU^PA|awj!3G&tH^cIa<o2)m(s$JdX!IdctgAIE>KKhD|n4G@ZX#?FCSuf$>^*E}JXVmA{pu9LGOVk<<%)d-U&ClfV*_N)egw7U2H{oEZ(_;%r`^>4|<I7(vyi|Mg#0m>rcnIeww^-dzk23?H*%_B(X5wJZ<aA#?X;!yWLc@eI;cOOxt?opJsgz`pk?V>v*DK`&`#TJVzOdlD3TAXf8-aJH4zwx#q7nt7FwwSfJnPsT<eNDZiE|ARfr>~WylX*x+UGS{R6Isinp*q&=(8yy8*rr5?^Z)LJ!I>3|=(G=N5R}PmC6mcC3(QAW26s^gjZA_OQ41+694t_tE#@qiY(N_t8Ys^hza{{qJlG(Etd+T75r>9`W1?-`yy~v1Y6ID9B8@WDOdZLda>(nTVF8lnoYVYJM|rS(=G6R}D4XTrm>eI8g9%ph0D_ewkYHjbm<utH=A=TJ6-(J@=A<41&_rye=EMB`pygF6H^%tUqS2!Mo&#-W?7P2Qez8Bo)-Ru1yLW!~*w1Cl_Az=#2jM^XB=_UySav%px!dFBBnkR6CrKCCx!3LezGe4&2cLxSokI!RbBq08l+EFblAq(q>>M{_#_+k5?m76nH5tFPCtFKz$WhA3zAj;C>EOfXl`#CH^!GA0^XlW#eOw5g<o5niN{4U4LHQ5cx0es{a@pL3<{n1}J;r6&%qv^IGka^S&5Ta`4v+kIuUnjO{OOKQS{iU~)*P}LkjE1Qgrp*3QBXW=CN>k2h*pSL6Q-TIF+VsM%Rrta()pnSN<0cc-s!C7<FR?*XapMWf55fiI9OmD%tXNf;|x&1aG$ttP&!?NfuSyLjPIl5GC|a{CMB~0DUZl&%s8shgqBAw3v#h^H3mhmmris$+o3FzWnrjBQ-N7jps?=xv94<v@g!d8o?+|T_ZXBjtc1A9H3L8ZvrqsW91{wp@mMGjiDhA+YJT0yXV5gR@U6o);|)b4<G?=AwGjAv@VL5nuM%1VHPfNZ*f!d&F!ekit&UQ-tu;Il!ZH6{wCyi^F?m9TN2#34ciy8ivFeN>r!!j7(6e(=DS<AZiSCRdl>WLn+Wg$h175<ZT^nIMC5@&Pkn~G3`PH3^&OC<d_m_rDW*(LgGU>{}KNWbJ>mMayps%*dB@rBYLbHfpuEGx3v1&8Q_dFwi*FM8}&}^uR1T7}|sYzU{WwNHjI|gm4ErNHSpYBxAcp6^ByAC^B0Piq{Kk7E8E`*W=y`%>HxRW8@qwca_X`k3>8IwBr4mRT>^?*DNF@0I9he{HlGWEY&$#pbGaKaxi;YhuRg*ipt!Hy?S2C1c0jZm4kkTQ*|m@{D4ClW!3R_K2K5yh6I&6G+{$S9Y9n`K}j%UyjJ7Z7Hy?o+Qy{f&eA86w!m1E1Jo;rt}0U5NA-O`*^qNRL-j>O<{Yj-Oz&mNK63(Z}LCQy1TsPe!|eW~kj}g)~e^`*hpAxE@GCD!Pk6kg5S~l33$f+mZ8)XfTGGu7Gf+3idr>LLUj&sZ(hDN!%YN`N^$)E*ks1`|{W*+p`1-HLIoJFkWyVLn}$=?_8B7WRZUG6QpIGH`QfFq;tcOC00{UU3g19VMPowpCrM~y3^Pm9Hevy`BK{)kZ#^UGoVFD20Ul%Mz;&bHn{@4skg)281GO>5{uZrdRkE8GmkB(aR8+!<)w?qm|;}JWg%pPZCS}kO<qugl1Px|H1MLG9R#t^geo`S!-Jv|lOd2qR=>b?R<8Y-Y^8`XdlnAm0sVYDM)fYG%RXlBW6XVY2O0G6PEcf05a*Jupp+}hZxEVHML|r&%fTyG^R7=JC}lfnRO6C>uY)$Khzbr&h0LUnBy2=rn>NjI?aJPT&{KBQG6dN)wq_Frp`p{7G9~J7YX%@<ld79pQ`_O0KwI6>efQ!0RM;x3H%Lee`PH039bh)cniWa150L{<$xH$j4yoK&Y>R~-9j@wZL!ax~L7f#7YW>E16+tNfdWZP{ze#X}sHjLajY9+28eWU^N&c3&_)*qTMFB(T*;CE{b4naqI!?L?gny5X<Q0<nkeJr?>iCCm79CuB$kdCRtYr{=J`aSEH-HT|Q5%Sh0^56V)7Y{V5E_}Pp^r`-J+B)3@rGcmya%n_m)laB{Cp$$!eCUB-!EGo3s5rtS{t?-00?;<hS81|SzA&_*z!DG7=6=#=&v#ah|*@Rl5bfaXO>fM!FXwL%pw+JG%kDDXDu?KwO0k)4+8~V?;vAMbELS?J&<0EmU3}(c|Cz=E;@!BY%ol-%Z-X})>^VKoNwXA24-Or=~iCzhYmp)Sa)5R1KcE{5c3}Iiz%RnGr|+$<kZwtRCvL4VsPtX>DRI=1}7&q4KC~&6uXtR^CG$2Dud1p>vRuaNM!%u>>l8ga$5x2si)D_ml>V0JXk0${jC}^yG}&852@0_Q^KF;)j<(JKLXaEs0Vcj;^B!4uW`lFR~=7LVR`M>i;L026IMl8f-#N)@A_P$?*#uZhs-^_Wumg_z&U8{1_e&VUDW)CqK7XAYA2b!3)TgYgHVtX8Eoti0P-P+p=%>)i50H$%MN^Qn_yr0hYF8Zk<0_A-ovhaFo7gmCNe4f>G`*QKt)dw|F#{8rZ|eFGk8ovaqM&=OSs(Oun$kX4&DX#aRP*MxkTH$*+w$dt^hhhxam==MPh}o!EkLLsyFwkC1n9-st%8+VtkXDBR3S-WTR*>&eXhT*LD$`uW}J<(BQU3Pj)$6eoB4>Ufov}=Ilc@BNVlA5b~OD=3a^F<|7f^YYn)M#Pk*@9-Wb>u1hSIB{q}_;D!SP=qW9~8RV4-*2`{(BYsUsMp&m_wxXsmwZo-hS|X%i><hb_1yH3zb#``QO{5yLVQ5n8&MQc9IO1rMvok@F$Aaqc+D~_tP%sb=<EehPuZA$oFU-^L3zN!n{4j^zFb^xWU)#tSCO4h$pGe*Q_*lAu?~e$MuV(O<Bns8W#ads}>4m2+<612;W;1J1b8tivCHXhE)ISAB*W^O{GIdrnh(`@evqYI2M2s4E>xBp~27+~C%#z+7c@pzXKB7X!6>wNGMkY6PL`7|xS;9ZHqtiq!t?_JyZOi#NJ`JY?-{7En_v}G04M4c*C-w`#e~tKP0K0YG0BJfVK2)1E-PRI978+4TF{`VMtJwvwhd2GbNj{?^ii_pw)smqB2!L$|Zp%3rWTK}*YEY#v_g7RhZ%9#7FoQHu%9tHsi#&Ygy)q%qqrl47PAX+nAq$FN9d|-^0i0q?IbEX!GUu;Mi(aa9dQ=mPJYU?A1s|K@571*V0ru8$x>lj|DNuMvVMTabLLy4E<c-Jq0GR|TuCROc_shlEXOUNnZqLhXP@$K|!o-k(Ti^<?qJ&{sIa8tzV5cCP5U?Jcynaw$Ojao1bB`nQ7|&NHfRF}K26aaoY&u0rjU?gK$OKg%^F@c?^e}&C5DaPNQ@Og)K2OA0<<7M&EjUjWQ1R2j-G%uiB_3Mrgmg^t%9NZc^6g0tX<~!+oK72Pn6IG|@)T$<r60hdLXD>T`LA@ATThD`d&&rnxtOs6mcj&D>q)DO&;+`;Skzgto`6@7cu+HZpo)mxu-B|ca*b2<Ik!;^K=9+RB(M81oY$wt>ZQ<tw3R%KIxp2PMyp}UaS9c&!a72lrV8fEfhbiOoJ?im_AxZWIc(EZ%g~;nHcPB-EY~GoZ^|zA%QC0YNmDzGM@7ZC71?wird1@gtMv{-KT6QYqDTR8O8l)bigi9y(8wO;i>E?46AFH%3NHBkZ94KNRJYWJ$4~~n!KIr6^Ch?6a|wUJ`GkF55Y?BxlJ!gf558#6x3H@{h@orE%<pJV-l~}dbQsT@eLNEzVic!uc0t3tt}L$5L&c_&%p1?xj^o)qN#LTDuz_lf2gDmDN%;PD_(6Uwfhs3mXp8tt`fe&-ES~5CNtu1vVAa@z{bJoF_p&I8x|7Zcrq9{=Jax?d$vWqol}W039cd=1<PM>d4N2?Y%sq<#n6y>DI-*2j%Bhn+HTE2F%s(kKC7Y9Lg_&~xony7Zv9+h%Uc=<k@5A<fsG4j8YQ+*$apd7Jb#NN-l+MF)JdBM?L!a)219c>mV;_l>oJAu$a%tO_fabjv6G45XfUk#?2yNxv7t|Uf8wjny@)(F*G2kWD;-m}YHjNuo22`W;jT{Xzz1{37V#%J{Yn3k5NI7LRVt2~G%@RKsDsf~td^U{?40g!t^Q?!jqfz8KG?=v+d22BH17x#@!s2{|4xS~{-%5)}7%K-0Ueo|VNHB?i3>w4Q5k*3KSKS?)Vpao!0p@<+&c~keZdf_bz45AovO7WZe4tw7+Bkq=dzjMG1%$52Y07Ji*(60(_)rDX9FbL3AQ2G=pmkr$G^8#?RkiUbR=+j;3K{!duMF7a$s?*V(W9wR_0yks(q{@mxQJ@O^W=4=hbB~YUqqGV4S)$e=G}-2WyTQ|*YW?~UdhXWEWbUQue~)C(;lXr`u5>V)w=Vd(sPrmNYGGTDuIq(R?G(`Q0t9c$sL@(K#X1rT@_HJs1%ZY;IeDqbML4`x6rat_&<3mIKj9ZFgdKVJOHYONURM@j?WPADP-g&L=Jnb9xsIO>=vNaY_HDs-`fm&Qnc+e%GSiac@8xg4R1QLukxJg7|?AoYZO#i1_tL0b9Y{z0T`l|15@EJE`qljyBkLAv^<DSIHUNxFEzZ}ENodOsRqjq>HQ%(IuR$!vsbYcaM=}f4i5*{M^oqWj=l#zqdBYezD8g*30-Am?}(bFqMn>tH)J-o?(q|+HEHTGVGL{Cg>Sg&bFXd{GQdI!G}U&&C)o7ZOLcIxAkdI`4B%*^WQH9Criq41VaFyEdlHM__z@3!c6s*xq2bNCnslIPjr`7d%xKk2&Tl`ww)J=d6geGu0!6{bNc#9bbTbY{tZf(Ij(^zJF=FPUIjX%V6`(V!NWx7VE|1y<)Sxx5CxE=ZD2HC_hiI`3u`}fH{X5Sgd1qgL)E>Ds$DO}vydmYPhRZc8M?IL;Re5qXyQA3OlF-aR{6Zp$+#^d2t5Mc^@;wP<L8Yk#@P^Pyn;T)~2i!xk52{ShR>$7qfJd!5K!*aotH=^m%PWmem5;F53~v&pyeOt`P9dNUBQk#{B3fqHf=bvWaA!q@l8)%8tFb|xYo!Vo%$XF2DmHCt0fJR~v?6uP5&#bij(2`}8gt>+9uQ}8#0WYHK}*{N;Cn5~d=0b_c*JG55(sxO(LaixK$(kS`5Y1f@&SQwls)0HXIQUIS;qk9I{vkX5=+(`z#M=c+L;3)i36OY%okfJJ;$u3|7{FXYL)o9j_GgCV>Y2gZ6DsPjU>igW#C)L(-4;NF-C*x%UTx4dFBW?!$tM6!CYpkHpxYaMaBINl7~D{cBVyXp?S-Z`2<KPzwgrwZO^sJTANYQ0K#7Ann=8pJq00%yBV4JTA@3|OIF_8{cIw-O$m2@26K1c|C>_N5o?);hJm!PuV5b*5+Xg)pBwF~z(%^Okwg6g8Xz0TXSMQR9Icd?3cLVW%C7R`{f3i>PKO4{@}~U)x;K+W2NRI6uGjqzc_&10C$=Sg!FkX<>e)uL4G~4E4a?LnLHCWum<&9Utg;2j0Vj2W24ADUiNbbs=VoGoM|$cTMc3?)0x(0()DkJV#0)*a4`Up2)+{K%c)p)*r36P1W#tEAWXle&2^=-BcpDIS$V05Hr~GgNFF1pFFAY^edN+_YY|dAe`gZ%OU@G@Tqc>`oXeb>Qz&h`|N1tTAS8E8(v<E1|7&nD_Md0AENtAvS*bBO&#<AHVn}YjWB^FPafm0TYhYdSE5>Me|ks9tUVB~pZe~LM+et5qn<-O1n^JZZ)SgSe9!5)9i)Fo}v)Q2a!*9s>oj>e-~xpqL$Zyan@Wk<iuH`OwWM{w~~Sz~35g;3zx2Q5+vt<toF$!<2RJ!@TE&So=OxHol{)=qE(*&tzt_$WxK<pe!Mi)s<usUrTxYbCh>ePjhn)_K%0$7$-5qe)HAo;K!PIi-W>!NslGe6^xL_PC_A`$9R#IqXwZOGV&0*nswgtm0LLh*d^bpI+IX#<(v@BAWpxvXRCj8&=%(LL<BVNa2wp3XR_<D0FRPn+B155NWMXPLN342SuRKA^uuF@|Da(Tzvp3p(qj9>5gb%=WNr3hbts>aD_dg$}Z9LTo%Ug`O){69fVD>oOmnpfPT?!NT(KZ@${IW_{p2t2nuf^{DLQmM57<Om)#Y(7LTOV=Hf^*H%u4^Op?{1jF+&zsMGvU2=NG1aAKRg!Z1d<SPjs)wmR#VfILEW@q*B3kiMl{UmfA{Cjdx9)K?%xdW3}r0BJ_-7Ue7D@ue1r$T4OM<HvSUN9y|shGuihfixs5FsGhm7T&08{+Y358LF?RloXVuJR~7BwrZdDW2JxkA|~Ad*<&&Sls*2QD|k}EakUa6cb>v<?fB!O@@X%1U*{R{Qbj1A<-UD8RFErXMbV>!L*7~?3}oF?RKy}uHz$;STb-sKnB0HMN9fq0dz`p4v%6wtWHP>tAbG<Bh%w5w8cW)X&l!Q7gDVpMte_Ilkn;{Zm32etfA$6U0Rnk|?R%|E?8K@j*gw66JoH>8O5e{dDtL+yoLfq_l4}t9GprE{H6TD|UF;3<HRxlu9nr%U4o%F2HySYyy127(;}R^*C&U-QFZXR8QA81uops8ty!f?$cXh4BL=?wq;W7u|QY`5fKQJJ_K)Jw)h|DTjgB-A6b<ip&XYp}rj}0#}eDJaI@>uwJJo=}1Xk5gyCs!Pjv3YrM_*w#-Yf(>VM%3*dh_v$C?$Hff*C7|2L1%7l!i_XN!j`UbZoB?ykT53A1#O<hr*ftY#<AT2_KSBlWBJ8TAGfmuy`Jw(jW#7jOJ7X~ynzZD^yRJ`<G?|;g>>^~vESi1+y=o<HK7E(F(|7-OOaK6frLWs&N{l1#|W53&Hg*3<y*?c%hii%=@4=Vy1t$R$Qc<_2%NH=fQoG?yfGVnfPR(71olI5J5wa567AP!iY$0o-}_poQDly=gDoZz0a2IVV1X<<BqP2h@4I@iyz1de^h7J|o&z&Co;Yz<2cnnKl?r-5qLqHvhEG)Pyo(g6Ab+q^Wzt%+oP|I;FIl&ad+MQlg)EOf9bxd|d10zTqa{kAWH#23DsRo_4;7tZ05kyb`fN-At>SO^jZbhuMyb0+d5fO~QF|t&bBLdOO@eLFz5Zd3MK}FJ`0n)41Y6fY+c0IU24yC*ZSuiU_bdg_rju5L8BB=RgPQ+16$w79j7!n^BXooFvPk8i6$m)s*wyVs0EN{5P5#Es?hMcnyWL;7%2sO<gLQ+j+SV-_fv`>I@qTBM8I2$3ae)+tb)eewjnpH}EI4Bj#YOEGc5_F^hI1V{q!<%F@dwb)BUtr0>W!RPbjQ`)=0!6h4bT~<!oKE{F?>k}QI5#}&$qZLpiwpNJ*|k=tC&HUJ}iLg14e2~c@Ij1Pb9n?&=5bgM}%Xm7)eeTk5D}>OdmqRJXg7|63Df<(#bb`N3r8}V2MWh#&0#-igW8?Mb^|~tbcYDn~+gsRDJ>BCR%4vW{%#~!Xk%!b*3Q)9u*v=A0K^9f;1ECuKvO7dNvEPV<@0({w>Vq+}WH#Jxj5tsQX5hUR5fV&@(4-O_qmZ<{C$!n;>+=kref>zn!~x?3Z*7^HTa6lomi!0T~>;B6Zj<{pkj4V}WpQ5m1vN3geRFzS`8i|1sP?8a|C-BOv3S%!#a7|1N=BeUb+Oo+^QjcCX#%x@e5Wm0C8iZxcS*06J262?wwu%ry!jKNDFAeC_{rG$o`f%x*U{gNeL_iUaM37>K>f3xqKgG5-$gy2t)8%W=|b=Uc-ZnXQZ3PuCK=d?N9vv=0#N1jvY|#}QA4au%zCPGKk}Zfm#(*$H1z9~g=*&7jB31fHH-eJXhiGrers7uMx%W`vY3w*V*J!a(5AM7s`KV3Cbd7Qq5oVP-#w-2$Eu#VgT#xbT@Twy-}vP)R`4F624dqX=XsPcC0Idb+jsltfe24@2z&fe_QB6YoHfuyaz*V=pf?!)_0Od?LEOm(r4YUD0YDp)OT*EI;KP@1S`d!C;$~$=@+8+fW{xp~S-SBS6cn_EeZB=v7gRAOWkTAUs?s87Qu1tTrOaL0AjOlTu=9pOe_Aw0-ONGPo?(g9xIfi0OW=^gSJ$8zIm$;n9KJ+=;UU>T$L0S$K)KQndupOKZewc^rCKbUV#$OMQpgQWx9_h|_{*;g9N0WRIf)Dqf#C4>M~j5p7G&w#i|yIY%izl+E!$=TtPdZ&Y}{Lwb2zJbM`2lisFLKOJm~+!>)Pr9m!U`r|Y@={dJ?S#B<rU827Qg#}C)%P9J@mz)L*p1*Ygsm}5>1`KtPGlrRd&a<j7w$%}d(#n1}`K6VL^OY*Or&A0jdm}n3c(4#s(t?mw)en=umqtS7*o5k;WgEz|FEQfg!KEb2R}v$fA`K<tauAMwH9uoC@6*8JbPsBRXq3b-;CpQeau6N&1&@f~0$iEu+%fxf_l3h(ZJI4#xf*IvyaTm<lo&^P9I7(=mV;Xua)RU{xxetI@Cncs{flar6{jL1hc4UhIV<L{M*yT&>_;=$A#AV|2`TLwz}OdV6$R%kU>{9xh>FUOHfNm))jAS(tHjBdZXbV#8%JPZ@-`ABRb@-Li19A~wZ2S}PyBV4oELqN_YKRt*%v~L2T+v-D0H~i{16ug%{N?8xQbt+z=PiKOE}1Jhgs~_7OTx1aWXzFRObe$&qd_E*a+-!<-h`W=u;KX%nbSg*`LA5*evPXgGaQs|I8CSWQuEilq)t?#1&SbXu5n_OjY!7mu19$usu=n{4Xj#d51%&+~M@q9Zq?0G!-l75jkvt%@(X5c*MrFM!^!3l8?OHjHuS&iWn!HIsFX2VN7Ge^a647r=U^uq(ye|ivgMRLRtK_<rlc1No;c_hJU{O`q!3xs`dN#t=01Y%p37p@&SGQ2w@=R$fTPG64@nbW=8LZd^Ii{3x!a8`CyU~lG{n=g#8r^LW4^(6T!ouRS45tWOp!53uDU)X+MDl-dGtUHK$88lcleb-pu)zzC#N)HU8c4TV=Pw{!af+{lZiv*Z<C(TR(G~FD-UVo4q9t!bZJVy;18h@{g!bv7O|9Jaa|sivX*KE3^g+b|Z5}K;cVIwTwLr2T`i3lOTEXE>I$cA1JZ{U!=Fvjafd;m#k|Dc{%SdzUTTSvH$y-+c+f=cErd3eRFR}8{@-6utbf0D2Mo?uVD_vqI{UX?NME%q!f!|iQ}>xkoimnnE2$M_i(J|lzB`|nMb3o(7-h|Qp9E6ZqbmZDymNQ@we;~zm(;N$>IVptna!8*^{1Aujohzt~7uSttr8wESrA_vo$1M*XFftxWqr==1e_4z9i|>Y)I%)zi{v{IH;@P-$yC(BPiPD!uoA)18wID_^`%^I~cM14itB-_?S)?xAyxCs=G`j8)Gay6nHL`#u}TcN4+$D?JFlKg5M|z+7&hdj#qjB!?RB6>|q0=h?e5`_~B|baF9zOuupr`<j^?-M7-h8Y^5j{g4riQoxf4BMm{TS-k#!z@BqDE;RpLLR*~8BS-%Pvw$+Wm?3=&?oJ$Ggy!?eP_s2ajw+Hk?%GL9C#S|mgz<8gW-~-XnB0JAJ-=L#cmgFgY%f_&7XHGYhVDB*J(Ky!m^m6V_tVF?(3TUQKmy^D~E-QnK^gYyQ6nd*JIE|x+<*jHGeDChe1YKnzY8h~cyA^5_Q=<bwPlSY(%hX(Xe()}p!ia`VdC5LZZh_zuQFqd^?`&gd{Ybj2f<xw`q|#8><#oB}b&2L0MFWr>PCs29e@_@U*><YFv&~HXz6=hi4rO?CBJq?r7AmVKln3Z*PZNpLmjNeNuKk5(FPWnY^^QFER4v2kXD)i<-TFYt#6fyF#!u}t>5qncR8I?~^p~4}DUI&J;9uxNrfZ7Mn(V2qq(>J5Op>d(AD+g6qV}bm5|Eeg#Oh9^i5N*?xDojhgmO(@d|PFyS%z|tDK@y)3=n98ZU%IT_<Gsf`I_1~4B-a2sd15Rq9N9kPaS_B28$6OARqU>#J$j69@Xwx%&5*_D_A_!<RZU>wEaRMK#@jN{5tkhkx4_J6V&&pro8Bgz}aha!SEImK3X{}ko7V;tWnsVPe?h95Gt^INgkUA!p=dTjUIBX{UNJ?5LBR@1h{qL5j%YBDDB2<!p~umGgTl53`+9_V}mNu5xXF-dw6BdE~X7t5d+$-6QL|Onu2IEyLcgcDMr<`GuxmF)WBRY^{}6%+Hr#Ah)^xdk=+U?DR+UorxXZ*&Fc_<B%K73B_l#L4M!u>2YF*AxYmnGElF=Dz>Xt#2Q{G!p3{4Xl(j+zDdDrd9TGaTdET_xLh~^kQk)5Fd0hmWiPnz%X7drS_Jn0c`s7Jy0kr-lL>QLVGZS{L5KJN>9<AtgIpNO9a4kvQkE4w2+Tn{u_B35t@|*^%&X9Ifvh72y@nBkXeiKKZnpuvSx5Dv&fmUML=*29tK_}{bsI$a)`M<?V6ODaVY2(^f07d=3=)<Zq31Yw2hS_sZhHz-Lg<buIv`j78><={u5MhvXCh3r8QNqq`2eZ1jRk?OjgXrPE@{j4s5loH)^CsL-Tj596=hat;51Y4A+0|1rL2L#+ujDe}E!=}?xQEd9-4-l-tfLq;s9+6$h|eILfx&$X7JG39Qtn3rpp(Yg2$xJ=6{ORM6f7dI{*+{5?o}F}-GXk7SmLf=v!q!=w>`1Xj9WEEZ3Qr`a9)ZO5Gg(K*k=McD$q%STlK+@u)Pg7U?8v};q4aJHB4=x*lHilKC|y)1{v#OUi&3vANF?VKNYV=FdGQO9RSTtZ2G1s*r`K(lcUm>yU!>D`rI{!;IRIr@dbdQExrYjts5B4A#l&Nzz6&PP3V?N{~l@Kv@+$)Fz7_2M?YHI1!JCZfzdbuDf^m)q9i6kMdQYg^KNO7-=8#@59jVkG%2UH>OVe@rlf)r$M@aYGx~d&LGghLp6W`<*#=n2JC(nZij!B;S*V+=BKDo<%Ai+}+Y1m&kf(KZP#_aOpgGrakU=6(2g>?$P%T1l-TExu@4-e5m4nXaCAly%&Bfs{t-u|?Eq9=jU&-=!q_iNJugQV>18~WI5=N9UGP$@zRZ(26zz<H+!f5<iciG60&DR5xB#Mt5TMxt;fr95B$Gweh41{5UH9w9Rq@9rdfx0#|NW5Z<HWn=v;_G<}>UkSXj>bHRIwP7(je@Y#ARBK|^v8FBXB+MCpQ&_SK;qHwWf*Y|Acjx{h~Z3!R(|OWCLP5iSej(3su7?GQeDGXQOr_>G>24VX<c)-6s}-#R_mwv$0hR3>Btzi?Z93Abs*Gq9aQp1(yJPK_d<-FR*CM+W~bJwYwI_W(|(0lOi(ZTWcO8*_GF7~+vckiHOGaZq?9vE{FJpVbQJ_&rLn|*f^k6n(PEdXheSp?eI8Hj<-qRAX<}zSblz_igpV6(pzxgBQilZ5V3MBC*_$EQtS;F>-TpRiS5R+(Kpz(n$x{YdR5XBh(dZ%=4ehZ}9t+*%4ZE?>n+CG&Hm`r)n9=Eg(=bp?V~k^4FH0R1VKi7>@-n_QT8!O=L-pVg*@R8_|Gc?mu+&ahl)hbDFJHjJ<uv|4TrfIqCjIR$lXXJlnuq1f%9lA$B5-sr!8X|~oGydVV4T@d8h~-i8=J{2Cl8vCr>l$nsA(akArtQ)risANa1jKwol*yNdx;4t^9dvGvD-e%uzn&f1%NSh+cNCh@Tg*rLM<(=nJH7PWBWZ>tREkv;!g4lAqbW4TCOZ4YQ}>=SkP%iuo8$u*_DcuL#>{27EVa=S^&;?^M@FE6w2v;Sf*y)i$#&ZJ0M192}tVtJq0pQlLGt@%sAM=<SpMq@L=nN1{hXmsiD@Df5Xb4gkZJ;YYMND{STi;rS&(%eOmIYzCMiY&*P*qXJ!PvSsAh$az+v3U8*cYh-s62(0mC25BYQ`tpOof`>OOWy>=8ZIFwS8Y|4w3olPFZjGOk)5C<sWv=b716p;62D3=9HcCuIqp5ZD7GG7O!rx<WM?kxBaxfN+zaC(e$2!eB|9Sa?fw-0V;mp8pN1&rxHCy7DXN|^IytUz`@=&<B8-Zq@F_a+X5N~S4D$nr_!$Ul-8gI+nQc{E0W-?4iHs`i{N8V3xFC;a7~N@#AkG2m8pP2F=r1N9Evh6q90dPds=&;Y@f;U0!(Dr_AJM45S)ley4D1?d_G=oPeJduvOjHhJ03+c@d(ej_MX%LHiP1sf8d=8eIe0@Z5GEkjhch1kSLtM2Gh@==;Id&;%MU{&~?ld9bFl%4J(e$Q%9Lzj`kFlg-im8ZQ_fwjL!F5fVx69rXhtxg5S(kGXq5}dwriRQk;^g-BlZKXkB($aLZ${tWAM>^?V>U`6<08)m1B>pT2S18!NUt%yYo&wy496JpcxoFcPw5O8;=w0|S6nc5^o&lRozotfP0K~_IeFT60y|pkGatJv~hn$F-WOx*#AD4lAs+t!KyyzmCQ*kbfDvL5lQLym~f4(ldta5Xb_0q%Q$QJ&tPe?|tz(#>hX-k@$Ro0Mko$<z?qmT#?*1Mf6sxFndJTV#01-TNmAXO>TWiqS`EgkJuL4;mi69`K?0SqS06B+QIX}9FCUU*t*fgzLirsZoK*eo70eNR0OfZkU|1~Xxjt0_cxwq_l1;ERJOaHFbeyz3IqMr=ac$c_%UYlFIY<jGz*!1bdVTxSZKo|e+5knxijB_kL7+tc(75Z(?h+d~rgbj_$OKgR>7qlD10q;H!)`BT@~?JZJHOB9k>Rl^xkz*9!xFh}d}6SnI8yS2KmfW8=y1xxRHfFuI^D!aW#kduFf9Xx!h-DhTi8BC&vSivmHbP>W)Ua++##aWwzo9*#mDRBAFNJze;go@;`42>>E8%<*goWr}<Gz+>)vPQ8wds;2iL|5T0$*gdTEb~|m6?Q8`7v-W}vwUlKKb*qgQkR6bW(b$aL|-<$BLC`VFhLKMLJ7$AWXeuy3ZWAVR7`BpQis}0)`PlXAm%D}*Ghc>94y5<+q__W?rZneEwlkYFp<_w=1|!{)q*1e3hddH;qz62gvaK`-Q@Qs9B{BIP%q<>IsoAC`#Jl1VI!a)Ml_sGCXjQE>1KiDVx%CCJ%pL>iQGto65+5|jG=?tG|3|fdS14bFrCB5*aKbKxmrv3QRr@Q9x&q*t#<C6;nRrRX#QB)W=P$tCqaP;5)Q3Z)+$NFiQ)MUu53IIqhXp-XGq;WpaCe(N>8$<7azuIr;>MWvLDnvps;em+DGumET%UcI0xB40^tQqkk@;3da}(27FH#KS4iA<2wv0}^eaB(C_*tMf``ONT54Vvs8u#T82TeC&t+lE8pQ}L<rZXu0~9Nq{8U2ka3_)j4l=rO$pK|^dl)$^*=E?EDTaQZSp&{2t$q`dJE_aT8L<cvHZw#j_R+C4A5VO!FyYf`Ao2|k>}IJqFqUwG*EtZ7>SJ~Qn2%T&B-CZxY>`l5-%j4Ot@?a33iUf^?de1k{E%~_?^MS^xZrl92Q^JSEdFWi5UE%6xd5hxpln&{n?TqHn?Q}=cPq)Kxu7qbJ~K_E`p}usmxw^@)VjSMzy(86=RBpQQK{2PBnF9OH2Wkb-#MZttrRpIn+%F^9rx;uD~iC85Pfw|#g>=18iC<7ydd6lRZcv**~RZUaD(NzWLOe_8Kxt-e_DC#Oy6|R))~-Q29a5WADufl9E);Jcq&#8j+K~L1?N&+hetx+Own5cGX80n%rMwX(Q&sWXYCGM`O#E0io&xo^!yB~5Tg|X^rXCiI?1W8A-5pNNFd@FqUAVK11M0|CYzLrSqP}@x%YnrduwFV6vKZeJYeCw`yFTfq&N#+tk5p1{FO=l={Q<-yz@49Q}m1w7p7YqD=(|1qNjyPU5w)zZvG^Oy6&6`jYr&#dG3qg1b;z6NQMXmxe<t#`dmYj+e}0T(KxXvLnMMNU-^i@ZM`re!QDm}iQs}?7?W_JVHlNWUgd+9;0M5BhY+k=Xx2}-2WNH?6dgls_y@GT`s3VrSQhBsXSZM{9@kjJrCZxhb2E3kOEG)50+I7Z5ae9Z1uaZt0Kk=#Zbcjf3=wwcjvG+O32dl{Cc@Qjh)6>eTc{86jDIBH3Yu1Pvc_^&xo7qp{#3h64vk$`u{=o`1oNb^pSAF;ew(SUHJ6da0#VX>q7$#fnTgR$Cnxl1u>mY)ssUZ9mWKk*CsM35!46l=#6l--r7bCcXceVS2`Vn*=GZ1ql2c+O3RTvlV6zUW!y1_Aia3kFu#<Bp+(~a>%D11qTfz~DCs6_1_wbtjUAN2`*lyiRt)vOFH^Y@<ue{6l@mpeG+-AL<Ph-P}F61a=2*R1?!&d1827+z~yrSP~TU}NX#PSUj^Ho4tZPWFRf)GYfi!C0BWK?o95;Qh!;{!9rVLstaGEl1sUr9B`mz*RloCvO;J5EtMRXgV~s=#x(0#yX!s#*>^YfE+3fH35R=j{;HbeTPIGOQcEI1}Ny?nj$wtOQ?Mb|uEs^R*hu1Y6?)%b<}oAofCjvtAY$dgpFp5zx!&_2aO1ZVF)cE!`)ymd+V#qAEJg3-*8en3cPP?8psqv|~OAqs#i_-v=%NvaQ5mb@cQPt`P#Kb-`cf*tn}68y@s{&~4pqy@fL#Ry{kHia#!YLTzncaghlHmoCXn=g(#;xD?ml_xBXyCR_FAwhuem+F|f6I$t5_0ni3b{RD_?DNoat;%<vL0}>Z~tB&@blS*>qVF+4f&pGySX$NMKs<Vo$3{=D}g3yQ#mNW_F<DG_(X={Z9aCy7v2xEvu^?1%N7RiM&J?jGsaeoW=#p%&nd+7f{Qgbr-LgIKt5)N4$0g@^5&1Ej#vSWTG;!_{mv2ndBk~Qk(jN)jx_G3&Jwce%-^t<J*JjBu?GPFGWSJ~n?WU=6Q&1DL|^qIb-3I%Vo2XXM4ruo8SiJ-P)-;1oRhfS9toF;}@9klCwE0qd?ED}s<U@Malz!L|}2BsASs{%zNTF5mHgJMvRAG?sV@=%X=vB1Kd-Bmooe9$7VRI^A|jth1cDVi*+dtIz4oRYeEe^JgD3ug+->Y{!syMgYY>{@z?)%$3+Wktvnj9Hh+n|gUU4U$^T^)$d5%kqZ_j~(rE4jwDSLAU0&H60kK%=2Z<H(Juu9Y&K%SN0irkmzNb3lMrnnf8(oB&dKR4$Zw?ZJL{`6OR)#&=3_Xt<XfeE^Jpz>g5voF@S<P4CV}d5iU?2;jBl+l0ckKok<pSqUJi8wKuhRJ;eJ6NiH#XJ&Dk~Z<9%#z(;sv^x`8-L4*2YG!!Zzt8BfJ=_CM<sq0$Z!-^`1Q>AC_!__lU|G1EmI^L9{M=%O=qTw^#12@QjHr6n^jCsyMKLC3+lGY{64Snf5WvJr;GaYFshUl&A7|BAz7EPVj2V-1mG$b*G=;JWUNo-9h^z_x~t)Zfyq47IHg+W<`nx&n&Qsy~SV++%B&F@<CI5cc=N{<`<&fZQ*cWf}fCZ}xThXiya7E<G7<)e7y;EB8%qc42L@+^T(4K@_X^b4+{CD8w4x4>9aAL1mcM(4qV@gbO`kW<1yD^8_X7T?bT!$*S1BgN^ZN*%Pht3K&t+jv)=TSxxWzJI1Ak%RrbzgL^d-8p<Ul`62|b_vYUGD&}f_>cX-A4;}8Q+&2?Y>XrO%<4g=5;M7T2M>wA5Q!0~G4bL{{MTFHdy}aimUV5iUU%fv?Ij@~%+p7v-}QjKvnf$JM*V+~L)FWapiCPEBZ8@eMAb4wv(H&1uiE1K>ERMi`3GShytA`g#U8qet7xPYRFtwD9CqixOEavu$m~Qm`BE~wTM%s?=BkkZHDt9L@Y+*5zElj+SFWK=vJx4bFTm>rvy(BLT8P1uZM@0SqZFBtr9cYa#b%!oAR!p*5Z%(k`e`ng66)PM_9+e)EF4}X(I6cnfxy-UjS8Eh#r^dp7yP*+8#)$nQy&fAk$qE$-2IKnR>v-#9=?36o{<WTG!`les;sMrl%Wf#skibStvbf-4$7G!ita?&d~^JT&2?nl`Lh&t8ImAURfrKb&U<nNrhKBoNz90(m}={Pb;zV$?GDm^Fdotv+j{%jT2TD8BKAdwn29UivI@jfk{awwSGHC^e^fei=P`%&k+`D3Bf>~~vZcxaALTUw__)6S`LWQ#u^0s2s3!_I{{NEzi?!>?ELEZaqmmdYV%v$fR9O5O!<7z_XeY5M0Sz<}I3V27V#w8D>RO-Pela4>A>l2^SU(z=w^#f?hP_Z~Btc;<6^T<aUhSe>VgZ7KJHSTTnz8{nqrv(kLesAO;6T_!5Y<M8I&>MeLsiVO7zya1W6G6lA%GG|P(JY`YdDh%d3F^dv_k8uvC($uqdWv;5pp<Tc}8>CHj<{}oPPy~FVLm=eoMS;eK{fX9M=ro=PzywH>9ju`sKFY8Jkh2COoNFVVryL7AV1S9@}{o-z3btM<B=mIgxr=GXOm>ZPp4vEqATr66u%M0J94a{?fWcS>?>B2`tYF$Q75jnoGCbKB6Eh(Ej`NW}=>m<>>@VO$o@U!Sh!Mh+3$KTvY0n%YwjC6cT<^s1xIf<DqW!1kpn)5-pInwtR!K*v&Ns5Du=t04~8OCw|)#hKHEAU-T5$D#w-Zh8hfIMuIyKE1|aAmd;&4|9u5w<7qJo+usq(hZ!*A%ql&>B}bp4=PX8N2g{nJpqS`m8l6;_-lWp4dazXBphoFLW3(+Ht^w@ASrUR1@(_(K21k2qoeZi(m~#S<GfeQ&WpF;bN^r%4r_7l3?hD5Z9F9@gF>JBX6va1H<yP&n&HWvP@}+%|gPU?!1N^XEE`l6LQ>5RdMflJ;kj)6`24;-V^R^@)q5m%9mev2qU`m=7bmpUgMQ3r9A^Yg$b|u>04XNW9Fsyd7zrl&MftM)>@JtDk=~y~5=+_6`Wir9$Xvf7@#xnu%EbrXV;8NyE)|Ks&abQDyoeGi@B{S|d<N-!+IhIR!_>OJUy^vyz)U|{<Ln9sh(exgxHoljuy~y15CP=-+o^_|55i*}p#$tc95Lv*>)Xgi4?Q3lZOcC8ogC>;E=fD`~|GGOPagjd%l&2X0*SlpHTQ*AitLq$|e||QH{J`2&-FHE_j?f6rA!fZyHWd5^L-3<q+iZ6|poL<v(Lsyf6qKCm!4Y!)-O-j|iSYT0t5XuCl}xJCbCF7MqVh<<J6frDNh_7%bs-sy9dDokH82=aCfj0)yG40d^nNM<2jZ6H?-uA!sFIpz<<m!2m#DA<A%2fpn36&UpT~`VSla}5iCyT8ye(0wASkjzf>I5r-DA9*XgB^K+v}+)r-4P*_VD?W-G{K1T(1OeLn`rWzez@0fJFwl2yXg)#4PB5NsGkRm<@TvFi(Ixk{=HmKsBJlQ^&`w4TZL$!{U6!Ko-GYk4-wfTAwnDzdoUvT3D;YE9mb;TM+zBomVcneGFBUHx&>j`)Q>}?{EW^qVRWxl`a6hv}471y1a`830xeZp|t`gR58i+f+P%dRFvH)4CFAkYMN;FWOLJYKE|}3E?gQ=E+@sqFL?_b@PVB>g|4?d;z2V57<RT5Xa?a%&$IQN`xX}(!WsnGd>Kb%ceT7+=A-;UOa`JrD&KCkfE~Zo`{O321SbwO56RM)@Grn~YQ(bd$m(#Dy4tHvg0LK2^^J5f?tD7@wwP$!8F2Fr3a17##b963fjE{<t$yPWjAg<-)8n$DvGNl83^%*qxd3q&Zfc>&)(M_w!crNGvlXfV2R#&095?q}y2|MirRHRm5yAZT^wH8I1Hh~e?Sc~$-}w0PWgle4M_}Uzu19Qg6uy6}pn-i?M%r=WGz8ow8|b#mdYLTy`~v^zFRB63HJS>vX1~HOVkW4fZC<AlgYSbEr6@b)+9Xk$+hm4&bldvu=Z8S7M~Qg*o%+CyCeKByqsr%e=O5EOCEB{o7~7i}b2d3WYW%pIU!zoChIQ6s);@UsAX)^WL0@qR2u@^*WNv~LAk~vpAiFfkHyI~#_Y^^1rLa79$|k1C5^^KMB}{EXU%>~gL?c$Aib+U~%FMoexm)seJk`dl_!j^~c1DifVvad@s#Sq0C?8<6pGu%y_H*09CIoA@OTrRcW53NJy?#J$(Z|U@$QMhXz>tiADkVKJC>WZHQV?FGyQm?G^M{QeVg2YpzFW%n;#UM#2uQ=LMP8fARwFg)-SL5w<cvy9qtVXIN-aGg?^WAJNaBP0^-ZW9o}e#0Ff8I;id{t!1u3=OgBK1Og7G7@CwvAePXBp~rkRuneeOTKw}i^;1&#p*)F1@J@Bm8Y{23i!Ns>Yi6WuU$0R~wyOsT+p?}~^>#MqZrL6Cp}q5+fvkpTk<Zb1$E0y_{qte_)e)jT*8qrWZK?yfuW-};QiVfw@qf<X)pUXZ~4jt`EoC#x)%UcxXslo=dh&GJo00;R#L$LVHtX~NKCFDzc;8MJ`ZV+gAyitxzgZlDPpMq|x%6Ufc!FxA!}f^Tsb2Mj=~Y(I=EpZ$$>2To{=RWEo(6z#*pNF*a^XkP(V#Njj2nN!;a7Q<%32PO${Kqw-Dt%3&;dk`6qFS4Ri3{*W(^nAih@WbvV?L!uAkO^Us=*D3Tp`Zb))#~0m)N6E$O!b*U?83*=ggF{X#RnM(3<$uO-$e#E3+`lU2Cpyr4`ot|NZm|A_^4ikCC2=$B<Jv=m!Ale0RRvvE`kL-*o^>8c07vj5MCvfS(+L8!o@K>Z0jPAbRr7zz!5a4YoWp3AE8V*!tlSP8H|O#cr&Nj&lDj_j@^4mt(AEglldhqoL8wl(O$MdozsYA!JInM1KAME2U%2HXxb7&f_EOk00mH8&klXyL)I?cbIR+?oa@);(h425AHGjVK^{!d7<T{!EDVv0Cu$oAF~33@n?!_b%j^Zpj0`K{Q;RfoDyAVFj;_b7QZw`*gYXP+CJ?DKl;cj!VfDTJE&D=ZyWA9I{&#bvpLy>6*5E==q`);Jq7EE+!(T^SqtTs#v|xK#pfB6R9Pcx}#3MolKNf=BRVEBUYxS9Vvr8@E5kV53*Pr+}bmSszP+(e5;4}^|FmV&q36)Q5!AgWNz7U~+!K_Y%^1InW-t@c0pQ#7sVe((L52&d)GC^8I71<j&M|^xI&>>RjJYk#xX)MyhFgjiEA$2@I-|?gs2W?uy=9tsN8ZqPwa9WEom!mUN!`6gCNO#a1Gl4wtt|Rm;&9hUzkkk?5SVTBNH%umufkr}wegfx~0ZxH4@-LnQ(e(N)zNDN7>0C`B9&(OayO@n@O`MRP_Om$Th^aedLnA654^%*<aQj7%`1qr-bd-j=m=llyKk{U+DvOFCvGyW21d5oRg}aa~D`l)&dv7nsU>*(%iBW7~1SUb`uu$UA`Js!X`m&{BVjgm7{n}}olpa}nYWNWYRhV)X%rv4Sm0a#l=HIpq)aX#-7^s#9HjKlN)<?}X!7NNwd3M=@bTrR;ZY22;xqOIgND{OQCPoiUs%gnl)OdwMViPhB)*R+MjtD`?*jFAL4nI{<Ou!HrI_WYydzzf+QND62=-J4b1um*J)c0bJ?-`3^nLkwwFRFVbSnA5P0uoJy3+hF}!eI>}_hQtz^lJUteO2r$#_CwYkO>clh>lb%EjR_qgK&U#1nu*vpCAsSjI&yZSnOC*{5QFuu?RDbq-)k!4uKK6n1ulgJce24ITga6n{oS|geILZyDuXm6RVMOMkeG)HJ)IH3W7u4^N5joNFwfMdt@Y<P)dY2(<q;52oQIo_i{vB?ucw2D@;0xNQ#(Mc2JnG(kKk{hB0GxBUsSiPTz$H=XEGNj?s?&Rjc(gx7e<QgI*_?*$`GFfv&U?6qNW!ENA7ONU*xgCn9yHW2z8jA_=(nqc<ModYpuCuO$TG+Rzt^K2*(r2BCaD4jwTh6i(4!hBe?ad|(UW4G!fcnftLy1h=Z{nNuU=3aSvk^*n}Tf6awIXUYq&2{AR0BkDMe7G6vQzgZbRGeChT=Guvci!3VX70fdiUs}f~gkMnz<1Ixr!Z0;-8LOd+$HZe;&&I(Jdmp`m&4oI|3o*Y;D<Qs1MCP4vBP`;WP_)n)s74So+qMQe2GY-x%`u&R&d)ELT8qj>`1c}_uq`1gRLDDOS*WHUxP;dh%|pt7Mf}JT5}ru-oDd4KJ8y_ApOFZLC6p9n9PFvgyNe?%#_(01b~Oh+co2ILg<32QRdmCs+~H0HhhmOI2r<xoEg{-zd>aTe?Riy3q_W8*8Z1k^v13;YGGj4rF*q}}35t`(Lpr)Lj80pH(3FH|2(CjAv5o}wH6F^Ts1i~uT-XuiC(Z}$5wv4<hzF4<X5;;!MpP3=u@`31yz*UhhT8R9UeJ4KY9cZf9l;q}Qh7pxVh=&J&JpK7mysA>YzJrB29v~0VVB$@`i&%ejY;@)O;wS<2=gFt_#y;3k<Y7GeM^`+aMTP(1&c|jq->20+yS%12>?(OC<a5*L=#*C5PAfmhZLY1h>e3{a5M@V!$6E>aE@doFaQ8R004lop&oq!KzJ4?9Ac;t4Ue3SWPV&vl$<=MPLFei+fxF3up2se0549I8!nHQXhP|ACs&No4GVeLtce;^kXcVOz%28GQfT7DzfUkAf31=|Fh_MPcwo#;JXwUG<IxN_)E6*J85aopYVRT%XESKUeA9vi`<eBDiUa7wSPnXi<rr6X_L3B~#-K60*|W*NnT>v)Y`^z_<pcBaW2QT&_yG30oVLxvER^`+<Q8P<2?jWLz^&V*RRJHENAgba-{Z#u27k8S%X(rf<N94%vE}m^^8nTx_*Jk<H|F;p&vZ|@YZS(4mmxQg)(}t0(9s)aw;_xblyABdYE}w^wpvaUnFjvJ(q?E%GEl3oqc?0Y<4#<H^oH4|8u7^$QRCKVca@Grb#9fB*WcN<LOOa)k^Mx#bcn3L`Ai+C;6nqtPEb8`sr6W4BKLpKX*Ps}!r^Kx)dxcjUETpLdqe0xLx|;ce=6qZeU6o+Veb6npv@E!s9br=B0rm4Xpo8X&h=Ql$`LC5&yDwvRq?5aZiO5uRU^=?vBC5puY?i|!)x^}KJ;<rY6AZLXBN<<j>2V%1ggSH2wU1?tY{iYB0_8(u?Z+jMCLFw^LUhGA>)}=!qEDz@s{E<nsY-U&$$}4`N9y#XB8#Z7cfeZ=cg^64S|M}#>cD<kpw?dAt+mKuKB(iM)!?4)?wIM7EBcM^e-I1vq2ppVuj+YyWy4=vhH(1KK8LoFmbH#6XS0eG|UD-?U&%3B@w;V3IYVKqknT*%7VUquR_GlpN?B@kQNC;P~lvy0Jbkc*_RzOMZ9n7X4&v-O<>Jt3F0UQN~bOx{f_Y+?`Q!8^XatDjn*<|8be`nS7R86>j4J9$LlQ=K>CH%7F6kAY)H`XyF+3Y@j>|T#TcLkBuWSqtP)R63hOReYd@<HeHP1l<>1BlND9i|@C5#@dB(<0ooEmwjHf={XAR2FUnTvu22`y{_2Ff6kK|hTgDdOd3{|E$HZkoFo&M9B5cDO9=r4JP-1-;<iIG);Y#d`3NZF?wP5H3o-pHfu#LM|r3z3zJ-1?MH8LJ`4lYzCuB<|9h+oZ1Y*hQAmJzf>>FwiT*mmOISJS;U4J{eY1RYDFPi)TcKjl;s#=YtOzx2Ko_qY4-e2<olk-}CC}ll*RsW8Nw&uv&EAu6X{z%{U%d0wy;-gj5u)apyEa2{zdCFnK=WS>4Bzljun%1X*ZQXg`HUOtwybg)l&Mp^@+fwR}(ndoL%_q@ElCaxMh=S=?OO-5E#-V!k5n)-e=I^n;nVFO1uI<)${dM(=WVg`eS>Fm|mMxk-S)O;mgs@Fio&R(DUlX$ZUprvXCn+j20nMtL+!`f;p?HGMC!h*8yFxDup+3k`#89wkYkPe5}B0*w<UsGdI{Ny7tf4^+_hFx2}`R@d=Z=R=BahT$bq4FdJn?&t#tS{LZSa7hzH7%)ymdAq1>ACMuM`~vfPW6DuDglGow;%QQ7!Zw}{!UnCrz_k<z=bsx8RX?!cX6y@1eq9^^I?#e46CI#Aw?-YzFFrKwxoBE)xmJ-foUVxYbGRN-&ht?lB%en4-u~f#?i3>Ca!~&%-cdT!{w4n+FiZn5nw{s>V3oUEBHHhWJT1ECR;%AW>`=W@bFykcVl)s769i&FnG<fb`QPrd{8$XaOjA&)d|~oHk!Vp2+D*H9xmUyeRS`R3e+KD0)LFCZq9SSLDSFp?maymn4P7b1+M)7a=-LQIeYu=`SfC>`i;!nuX2R+j8~-U?QoLuH{h{34^(zulMUa%HS&=ihfW2ge6*I8uOogfoLOl&c5Kpb)T&S<HBJbpKOAsfdL7s#9LC^ssVdI*ZX=wqtAPsv@(aQ(KvnG{}qwZmA6R+WV<!O-3iuy=Rm}BL=Ma950z6UlouHNz;yn$S!jDS2+id0FOQLRlnIY6q?NL5&__hvUVIUooHP%+55h*b>I3<P3E`QoY0LY{I4rJEkEy9P25zU3pL(YkvbM)_os+Ir!C%zY6!<8aZau}&`o{ZQ;b8W|1qt<f#l&K>q$C1R>b<Jm~!0jh_cOIg}h5D_O#13EuqIl8SmYnvbe1fp_4dP3`*&IW|8sb{&;#b&R})){fL^O3KMk+MK!0r^+UCiR}SfWfL}3(^gc$d^``9?F~8*yS+_m9AzqtfbC0aCI$|B0%>hJbV9;8WJdOYje|favccDbwiHZ^@rifZ?OKP9{|C1`g=dFX$7bcJ|Z`de4Guswi5(qAHNqnvj({>e_8NQdXGeqp?*#PNa$_g!>=f+NlF~}6{R_rIV0rjiyea69VOuE$ww+j$M9Vm4<llu5$4D7qIF4q`EMJJr60&4e@Jd@kL^nig<S52*Bu8V2_rw2HeBXwxQf`u%u={6U*}7@1?97Qo8|AGP-ecoim~ZYUPaSX;r@XST}thXcYvw{M_~}*X(05d5py-OkYSRNh#Iy?wHye>B1KT+h~X_K6RxDHZyTYCh@AQG{L_hgM2F!%&{^SBY!$q87!BfcXr@NVY^cri!H1NPcJL_r`)Qfg8(zQ^KXLqU=Tc5pij6-Nv;XfErK;<DP4D)Ztj%ZU@|HQ`HZTKptohA2XaUrLR%o3!6-)lvALsisI@t3h|5Nt!v+k*<Hb-a`ALD??o?6U{QF+Rm=K?QfKQmscA;!N5QR(i~OE`jjJVR(enZgXtT(2tl_2c;@BZZY=RKVV*s_au=XV1aB%UQ7{sV};9^8ElI{lI38vE^&=3SsqN_z<%VdiZPPdr-vu|C7dzofw8rE2>Y`psd8Yi1JAgH3nFC&f2+UY#)QwPUI}2MLP-`q|km<A>J1eP}Lkb%7S1cmXOjWaAf`G0W~wEU%%YObn#+3>%jyu=qgKtL<|1NydvjU=JTf2iUhH88T$2^UMb#nTu@?intsl<|3$PA>>o|dH2EX@=OoreGulo{A44gXw0fz9Tspbt<)W{1`Z(ki;n1p(!#zUL?13&t^pi!jG8OT5F)!C<|9Ltb($#pr5!7+<jj@JF#fjJZWoVRjI|fS7N3FFhsOVmW#0nMkEwm)$*u4S8%AJUVeHR<Igko@c&E!2aLo}5Uy{-hXse|#npA~8UTu?%G!Q@A+)dht+K<kDjDVW0h7uSRIEsiLZI=iXfry>Z}XZNMbIMN^_2r{imU|Ipgoo^5h<n_T~u_QiL*T+@#KXL7*84_^2e}N$8|HvGn*&OI#4ER$b*7p#RT_;xw5<BieNNL}l_~CN>X@eO@pb>#nGR6Mr5GSTE5&y?=<VY@}z0xlb8xWkqLW&Dk!{sXLRKEsM4F)2bQ-(jj9IG$MDt)F@*r|D0ia#h&K@_}61a2oj0C5BnaBEaSaPtM{)sqY1-r<xE%&OPOAkK1aaAZ!ah};j0Ee<Yp{L-MW*H42gEKC6$F1CU!eIif+(ZY2SYWkZgud;kgg4b2#Rl`Xp40e^&IRDQ5&ji_ef`#T%Yk}G^5Mlw*9gm`G$N*LNwF#(NJ!+~-R$LFDJw2Tr2xj0ZMjayd7@+!FE8>=<rKu9%vn^(E5gL4c%ov11Da#^#-BnIF!BNApKzfIXxU3}tC^=HibjABVs9r9RV0rLzX^nQf0Pt9v`pHGy+?gOA5IA%pAh63<Kw=0}f%Vm=IB`Wo!JWxrkj}oVTGX>GFbEW7`GJI#;@C!zowd<{C_Qgu1wn=)wmW~Tth+oa)(ku=!how%EC>VvunvA>)KQkxnGHLxjdbpQXbXb!S@fFQ?Rr=21L*Txvg}fvRpEkW<3pT}#ajgo))&_aYauP+cPg4*9K^Oypr&wv(Ta9(+U;oEq0T&_Rrs9__XMIHIz|SgLmJ2h+=ZP8!#wP51C<Cw;-2BUHe9sYlEMw#3>490RaALB#n3bz-~u|v2m^xv6>ICV(MQcsdNO_;RcNk+3$(RL+IT8jKTjRF3LHB$FjI{sh7o+JDaYGSn@BB@F3RlZE7$8`1@D~glCnkdcxj=9<hE{3E4_c{^yiBk5fO;&;szB#tU2=9ClQy))$6h=BJ+UGWL)n04;k5vJ_m)vK*G|ny3e^vgl@x?4M!2|iVG|R)FVFpry1rUG6RAuG?JhgU2Xti8b=w`g$y9WlTvv!dKPc=yG7t=7g-5@MFfR>I$BU|j)d_GkX*rhe?S1=3lSQ7{~WO|^>zsm<cy+uon3_j9xnwkJ@%G=0}^KtE4}~t%}pb}4VZ0VwE}q{V|fDv)uf9=mR~bS;{vj(U#Q;#9G9pNhLSfR9h*=ukmMu-O9Vhy@Gpv-r@_BEAk*J#?}E=kjrIZne(KMx@iB3^vKUkPV91Q0O7@Sa=uMGMKK6Nt9#)d$mccR0<bceIt0@gREtgobSjlHMb$^tFZ&Z{f2_^_rjE}l=3@KP|8}QY~OR8E}l%_wp03Un4%6r)REjC-86R_VkYo6aD-!#p##`D+&q)mSfV<d7W3dwhe7Nq4%0N@5qc!`x<L5v2z_Bq<*ehgbBy>u3^b(}0P4bLlMX#wJ=O+`f9{EIY!Jd%PugTTB<i;onY!ymMSB(Rb}GHEprI&%jVY${%+pPp9uRf_e77DItbEwTHr{OYeh*2)o-p(FR`vdx9|nXz{=NL2gzvK>l9K_~gokA)n>0i#o>kk<DhUDp!h3CR&Y>xX_U<{kozkS?<));fqXbPYi1u1ygP$n_!b0Cls@UnN^294${bQ8>M6&HwCgYVLh+Ydq=%UB<XmtWb~T-rnegzEkFsqZ||V&eqHB8g65A7z0Lxgu0P!Q4#pf7tg!+KR2#gFnXPU0?5#8rf7c8ac@{XC>x9Sf}I!wu!HfM*;OEsfGXYTbgL5Hr<&HA@<q%&+gDMrhgzVC>UQsO{Krlpu~~~ZGM)l+!U`QW@s{o98k29~jV_tVXyWUkAiaJn8vdZ2(e%k2`sg(jhu?^dz#mAr!8-Iv0c7n#Nn5zxC;{ey*;+<++8w)8-^2jNr<Zkgd&&Hc2<n#u4L!CQqWA|O<EAO7Xf!MSr}tPgG~iGXbqSxjd;=9@%Z~LIH7P#<Gc_f1MXE(}5$57ekDdI6J(MJ)PwAZoS9xf7d1qH-D_JwZ?tf<x9_wYL47^I(ziP{>e!W0UF#)LJ104Re_mX(H8-mEzDHoD;`%Z?k!w?Gb%1@@L08gjlhcXIhQHgn=HbywgD4!B9%2ms1Mca$c1(*A!`HX2lODHM%>q$9!_&A6-qd+uNaLeXYwBy`xHAdiMZ!-MXBKQ||M)FLd^T?EDBH2(JAM;x)XVT=5UJmhkqIQ!>k~lHx6x~OiM{l5~5H8R4yGgJdY@#L(bV>Xib#3s{ZwKH~bI(L?Vo-Y+Tc!Zf$1Q0%P$p1}Qxf}Xe{cf99Sd!k?zTV+$35<5K%3gm!AXNJtzfrF!^WIru>S2x!49!~7GW0;8e8p7O^(>9XVJBpaKp!D&958}P~GC4RjpxK)5q5R%&bjyMCn`MS|2)`GrMk-_5({yd&lnIWDi;im(1_Osl02q4y7hA-0^6xQy!6~v*e9e^UWGAd_?P`^oMX-01r4wJWq#8o%Q0CCH#7lRW9&&bdWHi5DoQa4x%CA=B%Q^CaqWwUFB@kxFVfV?gzWy<L{iEnclumd~He?E*r3>7jwPZiJyTB<Y}pPD0Bx%PMTog|1fP}LS&z2>^7d>Fv+1!xsooQRn9BFP35A!Rx7g?mn%3S5ix5lVvUhV_?kBSK86>J$ZtQXx1}i*#>f}$Uu*kvekg&;QXw&700mB$I8|riOCfiwAxn$yewl@dCm3;Me91Hkc8#_*I22>|gbzI?B__^BzUyGKsp5vkzZPqOHdu&^kGi;21{W4`C}23<w;!5&vN2e3SK$nHKg8k)T#`@h`2yG@F_4?>3mu%@#mIIt3^&J%%kL)i?ZZ}MRTYdZRWO+{><KILWFrTzITvXe-_HTy{x6A@GIK)pdmbxbQp*jyI_4l_mg^&kw^yC-P=~LU=fl=ihTArMG{&Ke$G1WMFK4da@BldgT7L=Q$Vf6!ny9fJM(E3LhC{hATq3t$RNCG!II8#LyA0>DyB@_+9Q+huHxnk2aMVDZlUCxvm%$gn^aGe9Oab=du^Pu(=y8^=w_(t%2b&%$uLuVGfK{4(m+m!l(U-@9l}{aCK7b_HWNGltL?AWAKDCi<|LvkGy-f+FPhhpa`b3mI+X!>oCgA1LEM~@Sanip92xx=~GWw3@_tBv7@p#?ld;t)u9PGf{X(7b=NlY@3dU6z>0`}V1aIu-9+%l3lTsNSj##*(#HeN&OF6^2j$$8~!qOa^^XE79RLiYg$-+Dl`RTf(VW)^A$5Td{apiet!hi|b>i*EkJK}7?V*rpTmTTgN8*+u-)i2$NWq{g5prx1@JD?$dp#B;a_xK-$K?tk+;n)-7Aph!=&c8Tn$LBVhH4e#T;ECS7dO(7q}U{)i`VoUv~+g@~T(TD9MQdfVs3$ik}zO4lsPu;#qszrC(i?X;7Wm3s(D-LB^mDE76OgISA98PxG@8CH*VECv(sBF=eCQFAo=e8t3&K7fWvq=3iKVd#FFv(#&nJ8RFYe^87q%z)u$<4{gX9Vz&4Ossh_czI{xsLL$g!AGd!y@_($@Rc5R;Bp<Q)qNXurpmyS6!hl|K^(BOnGx3%0fyoVZr*)Gz60~$`uGa1&V{lb(ugmrU%b3rHuxM0kP4*xOU$V*XR(|xSMX)iAk!IYtiS5M|*d<RQ{^1%j&I#QD2k)vDl+>6G0PaUMg6%Ew%5Fj$^7qsbXw9-@=*zkC=5KA8W`a*4B-T?5F9!z!#t=4Z+xk6r747$q&9n+@phy<N#`yt`sL`J-MVj14+^y)*L8UMy3FeDiw`*`h|$m*!fl<B@RUM+kqjXv{PX-vSGv%x@lYByA!fhO<Fy7l1JS<cf0LtUB3jBITH#5KpUT3F-ZOsK?Ay0+lQKtV$~CizG^%AVaG(J)j#y8dFqibhvyxDBOyzn@d<3zpb`wnimxN|pSHi@vv0Ja4<~uy**~3%2=X@q>$i}MHvWF?1U~C_2V~@6&}M@5-8Sh{pcNx|RH+Z7nlh1AmcMe!+fY3Z)~Ynzs;$7J_6Jtr5Fc9W!CT4S<A#TJsspXUvRZ;LE%@B^xP9|B&wm)l3Vjj6qK#s}!G$X!E^vD?4ObFEgGEaQdu`kB#cjpLBfq%YEUg_V=_0rcKEu@)GRfQ}lY#^JKIkF^OMPQOffhL%wQ_Zq!e8L?zmg?oDhhY{xkD9HqZ@!ABCi$&by&e;?<n25BS<Sgh0E&TxIUG~*p`{XY}m$AFd2)@(|eT7`J|((Z0dx5P3kTK3&~ryef(#jfMa)@OyI?<5{z@#Uiu0x9s4PiN_FSlL?K>TB4}l={<ng}?s8ab6ec^Q@3K(JRvnCmwq~~KE<r8?E-YwGC~VX&iT>N9-)39%kvQ(cb0=V*O(`PD5LMQ|<gUSZvjSBW9d_ErJBfw8dKKo2kj!Sj7OlZ0s6lGw`x`q=RHvdiI)=XG)jBv%i<Ue3yCcpCnzZW08G4m-3h?-kpe|^n?Yvq%cMVB*xQjS8n%7b5YzdyIn4EGB=?!g2dos51=puXX`~<4)5Xw)>2W^YVoE0cbod{iRX}MUC2lE?K+ZHf)bbN}R2PIis`?k$O*R`@hZ5A}P?ICHO;_i2Cr(sYFDrn!UOBBN5qc6Libf@YVAdjz$g|h@l^7H^CEy|O#wi;L3O9d1K0cv?P6Dh!wQQD(&><4~@AaX59DTb(<Dy@jP1`yfZy*U{T{KnuMAP9nB8HBqD0Y?EX0UZ?`9UUDSmMmcqr3Pq{L@7QKBzdb`i~I)>D4d894Gb9<FdP)X)>y{S8GAu7@`3}?PBIV2NYZ6QP{O+9WHK5O3KeNFJFhkCtJT+)KkDwW_lj@SK0_?Nym4_JYtOh-yX}@~me{%4g~#MIyiG-upqe2!s%|Fht?{LeZP&KUY-LL{<ZC~7a}8NFEuXxo%zAd?`)^B+`(L8TeRgN1hl<6DyV#4xsAatTvaU+iatxEC5A{wr)!w<Uv$8ebbx|v?OE*!`7Sqm!$at4qXTLNIcdj<3mN7S*sdjcF<6WLI=gTzh)c(RvzPy!v4PW>^?A<FwvtQ?Xuk>oI&t6r`#S53q<ub`6<m`=w2jW@E1CvxanBxOMfm1L@Vv@WHnpe<RCN!Wtm?Yt3d|0<ST*+IhO|{Zu#(D-kD;!xG++fax!pw#g1d@qRJ8V;2JxV|_jJ3M>*O?{hRb-Ui%QBKG;!%aJUE))_$FbNzjzxe977+;RX1Ao4ZW^OjMuR6|AQ`cENLdxk2tU>HJc{-SkR*XPJm8(j3_ms!6B&Xsmy9RGb3y$$m&<dZm`EvACa~_{9W7fLTdi%L9b(s&8Q!l~Aps!K%d@4c4*kxA?U<RAOu_<XNSO>A7Ab=^Og2~rc~H;>WHjke8BaOrt>{n?KhW=N6w32}&MPhH8(H2t$10eFA<Z14phzX9%i@@zyh?}^W6@wDoDU4eCKnc~3&jDL4-FGabuxyf{Dt!YGGVTJXVOflSHpB5B?<!$0%*3$*n~)ILQw5FA$kmp2;~x>0z!DXjpL<Ji)>iX#svQ_hss5={q^oV95|$njijM;SdeK_9fe~Jp>>QhL5T<<iU+g5{xp5^HK{c<mD*V9DSj#uMQ@3vh=anFw`UgOPt(d$T=~ZNQ15!Lpa97nJr5@9*SKcb5g3{}6XLU~_V&qu!CfnoR)3Bmh)O)`;UcE)Iq9id|CF*rYR<FUYln{oWt}Nt06_r*4k%zq@R<yFo~tN20;(r?od*@BQb-!)<B>r}5`+>ZVW7T0okBlLG&O60+qqTQs(MyTrr<=xkRb#ELWPtHud)*&9m}R77oM-LBUIIOPC2p=1=%dO<e`OVTZQ}c@wm2jgl%)bW!9#qnY1)hVLcVn`w?CmNtnKm1%VmtTVKj#BLQ-mhzyN-0(|p9Wb=Hu2y!$k8M1KCbKrRrI2Yn%RCs_M%td2HZFq}5ZZ}3m%}mXSF}qU!iM96h&hS!Kf5>Lc`F=LryRO&t{La19)7m<6vMOqs<*AF#{FCCnj=uOs#^PV92F>!U5lk#lV3ta+`5#~3Q1Y`ZC-1l9MVpx*kKAKvy|yeR+O@rQZw@AOp8vArdatFn)m>Ndu39R$b|NF%gSw5}?3cPutM26)ThmC0;oe=}AxMx&GQV6^T-nML4=$3$C0&lZ=8RxC7w+J3*HCH(Z8j*A(Qqst25cxB$76%cu?)v!BAumpJRTPmkH&{+lVa&N;LRd<LKC53idiB??kb;>ZqiQm>ni>bvZRYjsN~aZS6M&+bAkXE7LCdyVu3izQW(r)?g0b>NLEfwgd-6l98LidghCu35i=4H2mpbAv<U&5_v&$dc}Uy1a&r7x^FUE=PMk*S0ZF7^!1Ouq?U@yHzrcdS_~~-23(1`EE-SKzN<fnfTw0Ukslg@hUV5{hqasINp7{|_DTtG-R?z=Y1eO8Zg`2G8D)W&i>L5($*oXDV>LvZN-nStA6HAJU#8-VzP@+~1*oLF}YO@PrDNRE=XzYtZ;Y>3^lxO?uPH91em4o$2qb`qVt~ue~jd1&nxzfppBQygO`{^r8s&+v+eZdmGG~`=>V2@sZ=v!Ef>8Q)pqAj|2QM}b!2M0_O01xJAv;yHH7BIkA!;D9yd%e-wz#Dct6%ct--whfU+uF&AMI;wTq)5Fy#w(jDKh|_gIb7V>49n1xTe&TUtY7;olOFt)Bi<U!M@{=yw%bZo(q+H#_mV(ldtkuV1-AR5*1iYI^-n+4sjwz?M{z6_t#F&Ojv2;Bzmc^AcchM#Mms_*mb~cMC=lMWaFtxaN(u}2f}0mA+>p)*si3OIw6`bH9t6TG3IcoJ;m$>fvq-ePuL=Wew`LGR0INf+q=BJHhNPLWJ}gSOu_1KydgZ1Q#3*qMMd^ufize^XQW0gMWJe<Kvv#COD@nSb0rU}o3{W1&aqtJY+XxJ&zf}>5$SnKbt$7TAQStZzw6|?47gp@;uR%ga>-vMimFj2&kA|VPxhtK=<R#f^?9>GrJVoqmL}Lu&4tO#K5eG9w-0WjIlVsFprMd-}ZXTemD|ucpTwlDqm&~wL8@~l?V2<w&yhYwsE%3A){jYpqD5#jt@@Kr4P!?1E;5xJ^%#(2y-Lgw{kS=^fJP6pmC5nV;hrd!9!q#VvSmc7GgS=$R{1Q4}AB2Vm65l%NK=%{1h_wKcP6-A0`&W{ku#vKLb)*UHYZKt34TX8Wth6lM;0$Ggr80n9GA?=(m?0CCFTRC^s%#O!o*uAda+e%6;t!S{yB@dXNjtI%%LgxqR)0|WR9OYl)NID&ZShjGaknJMQsNX-NSq$%@4*w(HVzTw(08<h)C4Yr;X*bh?FO1v#7<aaxP#s^;zpR}<U%NMKQY4S6BmH1v|u6)e$*^=o6tQ0TY!4FIpaqe3zIihkuDajExz>J3S;qy`KbJb0^=i&HX|*EL17~mUdMnSb*jxx-F$;CM(|&u#B^OL2!QNU)Z-^2roYAloVB&=KSnQz-vSiT`9zZz@SDkq=~@`d6vx&|3)wpit$a@*+-#Z@U$&m5NmylXmydmQf7XD#aRil{>2i^LomMNA#`jq+ClnDY2=g$#*JLjS=L;rIt~>8?rCp$?SG;<J^ftzU^5mJTUY0pX40?>TaH<_7Z5PjJbPZsM-t@JZpUy7E+$)^XfmAkH#Kd<J1<Df$S}J!4@KY16g*`#Jjk%W9V#boloAsct<_H-Z4RCv)eL<ZRk<P?ne~_C9gsJ`5WW{`9BnTjcLI5twCoQ<Z88Mj6p^dLJ`PfXu1Kqs|Gla6F8*0DBc6BJ-E>wY>+#0*(A9<dw)JaX*G#fuu!&8CeyoSl1$FyddMfH~Hjq>1@)O%HhfV7RBW23%G+ln#CRGx(J*^mD}YL@oWDAl~O4@%C#nwoR6((9U#6aHrrFIi9-n4!=YK&%#!fiGe2&BGAlT35X~_BRoWbYZdv{Ofz1wO>OM^-GDV4z!0XQ*2gY&Fd9XT(Z~Ku=Vd!uhzeFbJB%Us=HDf$;X?I;Itt|gYdEuac-omr+!C1+%k_VkXZ0^M@tFFF~s`q2|t*7FAd3ZH7pB7$P|Pf)XQQB{Js&%H%YAA|Adq|kJ^Ybr&z{WJ~|#K?X}hMa$NlI5KkT>aPoPllktR$S*Pq8VQ22+Nwu*S8Mu&fS~P@bgY^a6x0)B)drzNL%1ay&UCa*YOlQ4V$L}Y_Pu(pJ2;S(O#(JTPU}s?`jYfYF6fz|VAEsih&wC{hC%Ko4J}u;EX9Y|<DQCGU;!WatA>qM5JQFUazkUgw?Wtp>qz*+Dq~L!gV4QU(Zo8K;H4RsIQk;%+jgNq>A+lm7C<rL#v|Jg0)RnLULXICWLliq^K1bkXRV#nLsb>celZB03&+3&$g|~QFw3+*={aqOQMOARv0m@Lcf9!*~Kk~*R<|w>(=-`bx4_Iwy1pU_U>1R?mGj~DYQ*yS@t%l^v*0ha|CyX(q*)z)U<db9~qMHqs&{Uo1;2b_Y!~$EjT^Gcbj8f!m_MCKXzncp!x?cDHyaTfhmacWR98n4F;h09rvF^bbuy~xSashZ~Y`+78cEzNYOo(-cs^)<B2#&2}c#qcAic$}jCWa1RFgtl$XheH3Y<|O?Lta(qpBNWK@Lw!pR}YL0-Zq|T+4E`uumcM_lM3hpSXe7b0|qs)2+Yb`k>%(^tB90{vo0m9ISplPCa>al@=(}!Sw<ZiLCPHc&dlp!hrl*CrFn2qVEsHLCDK+E>y!zh>5mCbRpE=3Yp&Y{IB9fNc`#zkPBnc6z+&k}n9$n;QK0MEhrhldIHhP6qY*&J7`O$odx+FNrHNNo6xCnr)sS27)5qD=!<{+v4DS2EjDfJ3>t~(=V_HCAxlD$tB4JCI^DV`QM$HT>7#OGL1Xy;O+`tnNeE4P`gV$^{n}B>bn$on`3$uU}CYGK>NEZFwz&Dwf>u0*0i6i?Aq5qKBAbRz~XUa<9O|&x9DPvgx3U9JpbDR*(oJ)aIyHrHK7#Ep^aO0g%j+f3r5oM=x71=sJXbPc5dJXNqg&_N$P{ha*d|0Fh4vdQvme-Zagg%}!>21~z$vWjN*_mEq($j8lg=k-n!HVej(7#?>LZ$2N6acU|?6N~w*p$3fUb=n3)ka#(7r~BKJ2=Id)^>@(r=?)Fu0A&=dw`o2lPd7cKkIAzbt;|;J&I8G>sqv`VZ<y8_9+aU$I}i;bY>LPxP$j(n4VHqFZ*X8Ll1&ddW=0Y09uj}dq3>kgCsXH{4cgRaL^xyK0x!lFtFg(M5=?`TMpaXt^y3oI_Z-Fix>?d<0R|SFTv0`skUojk2&}0g8s=$(-i{H$#$eH<8z4{^^|(~v8wUCq4O<@9qb;)hf25ffjTP7K}Lz~EieJXQe+*8%7rI5L821#BA~&@_eIt&rQK-6h823jw5%)oGZI$5S^l5AKu({I3ubaoZ=alBxkk!b*osAhjW+e+8=L%F5EEv%Xb=}H6QMp!G{r;$qiaLb(`&0P6i1x<TJ34}e*K^OCIO?29uvzTIAj38kCJ3k9Xt+{tZDvxX=obZ9ZCmsFCNqxXo39rE(-h0XykZ<9*Ky6D(k$9kU24u4p{5oTu``|t@=n{9))-0$VdL^5CB3LDDJ$re_%D|1%dDlSJW>~!zdn6IDy*R0;}qybCJNhecj|doBFB@6@B5U@WMVqzet3~6Bh!rEUmEE{?=)EcZ|uJ2`m(ph9LW#{}vvWQlfS&z#`~Srw(qDI{dHuY}{rxAgy_8AMGqz>Mhp#l`%TvpZ6<VG}PIjEESwn0Y(auvRKt|F>7jU@T}TcZ8j}X%x<bRlil1_arG+BCn=iQ_IcqO;vlOT5Y>B@&`_x(@-&67=Uq;YF`B>fshY`cafbMl+!H9?8>SZ<aQ<b*S}oUE&C`S-E7tb&X%F>_m+f1#(l@kwb1TL8QPrRweRJIg+V<cw)87(LWNq3eiP&zc?tB*Dj;irLiBOpW(g-^w1_qlBM54N(rnZ|@M-?OQ9|wXFxHssekI|ZAZUh#A&<&%iIcUl`H~6zZ%wVkhfK2JSYg&DfCSH6v%%*0xZh&m^4^lnX#QcA^@?a0zzK4<M<rC!$ZE`VOBE}4$=}&{UHZfwFp(WXj^W}V6ONf=x9AAT8oroe?O7Mhj86W7ZUVoe4RM%H<<~rQ*NMYoU68j64{|!{B4;b94=9Lk;hCl}SukK!&1U&b$y(ATYRCs0$=r*7#NYV8X-~EiZ?w@JpNqN@-woZ87I31~0%~Nw3Vg(1;V&exdW}VL>PZX*#;}gWC7ay|fL;Q<jq~2Kdy4N=v|8>j}rd>nNZ;Q~<d9}lx_)PWKORLIS*(=9tGL7Q(O5hUOn!@7OL{WKyDbJl??zgcXe1?g8<fQ;Nlp-EDjzZ~<VZ_UUIbq<9Ju2eX`gdi5U{IX1nsIOUVn%?{qk@P4j>H^DR0NC0tx|M<be?+|_CV=*g;LfZtvn5pUOs^JVyf42K}(&SreSLJ(QV86Ev(KpD<5DSj@vKAHlJ0S$-9;XAp3jt|FSQZ%QC<N8f`)0i1DrWkIHMg#VX@`(z|~R^n;^})V_-!vd+Bh#}QLpdnlR_prT|c+P|KNYeD+lZHLHCtvqF*BLJZxW(o=#zFoJ(@@@bq_%%8+YDV~^SMOsTaK!sz*fZwu&=7^3;eIpdTGnG0Ge%JH=55Be@dBUftqErJb~)oCe{ulSE0hg8kaxOXrI3Jv{5zYDvXKRJ%+n|_fUS&`sJeCZfIyAEazdv|8Cre}9BCd}a$Xqh<F7kb<p#Kiz{?7BA*zi8HhQ%|a<{<rvnQv8e8H2kV>g~L`<-IFE!J(2qwk6ZyQqTFwpLgp^)a9eu{tTN{1a$T){(}j)CLqlH!;>u4Qd7-&LU{e3b}kYJq4JV^zY})EYq0&j)Y^ax#x5|*Ncjrmpfy_;qiiBOl%BSV@~@dj;}FZAJC&kY=o^>P5J3<7&wH2sql4v<k4{E3)zq^ErZnCPu-;~Qa@K7@M4}Q5Rd$dkbhJq-7eWZr$an9cMz0~;ltt-fAhF`bRDY2a1H+j>O2(waHzpbDn%iJ3kKlWPpFFdkZh9%(M{(_fpY)nTc!_({+w1ALK^x4$_Hf27s!VAE|n1)Wpy)}0J&5<%ajr>8(hX2J947BF@~ojJ2Zz3frOorL!cOU6$tw<IzbQ~^d}y)64>=-R<@VHUSA4$OFsmY6f=~z9NUZfnTLXzVlSCR=p^YUQ`!W|UQ|Rz3bu}-83-b9%d=@>|M^p>DDTo-XE17y7he(ONg9-x-GWa25iY<^T?;}i+Sk;FiO;0!>EhORudJKA{$~k>9ES>-yjAll2T5JIcCCQ_U|hdfOiR>yzRuJQm0&zA-Jq##ybc?tc{LYW#}s0_2?V+K4gxpIwsBk!K+7kBXBpowxhJ=7IPJ!ke#g;oXoS4Je+-M3db_c?w>H3oD&m469&{jR1ty$H&1p6nPAMt(!?OGiwNam=p>oSX%K1!>IJLbu!%ojU5s}1AgfJi~BuVpz1?s<|D(`74sj%o&SYXaT8RV@95@GK0li9@!VqYG@&@_Ayt_&AqpF%JdjLozvpmW%!&*djb<o|6vY1G6XI5993gYr&J4ZpwhdHSH+O^LUBI?Z&ES^gRMzKr~Ct-52wB&_l+3$L=Z&DqxECRU5yzzt)D#9~v1^gnbR(mE7l3yUFKd;E-T_vKssA<aI+pHm6P#ba~FxD;s_-DR0wgzp`M)><{6<cDP7M;;X=xi-Y*Z3BYqB-VC$Dudbn+$957i_Z*_&W`}BMUITXC9pMdv?6p)u=!Sh8r>vb4zzS6pTs->>hPdGzQ|D0Xf6%0E2}7`o`x#(-C4ZRqRiTu_^|n~X?5CVT*#p%BXm<?D5&5@PQ1a=SZpV>j0$ansy^V7GAMo&Tnh)}&gGpk-XO;gKk@uLr6(6oV_4m4!nocaR&b!U>lTQyjYL079eZl?$ovV)0lQb<FRHmfKO+xjh9Xmi)uFj@aE~{cS*mpebD_hrL^Y}8^<=<<l@;iHVt66tvx=};hx*8UFr<FZ_S!)pl>STuPpZgIb)IEA>V4a~i(PXk>-o7;ccj2NY>x(5R!EUvjb0}NL_TGahb>f@CdZ{y+Eu(lK;){bP&EVxa5OdB8k(|lH?+~c0nr3Iw^7H+vy<Xnm6oDXmkr;r9Zv#lh=?F)+aEiVDIOV}3*^~1lKDfdEu1CX>7=((V2-Q5aSX{(Emnjb>M-<nJU+6Rv!u2GtFh45T_kElhGRVG;rT2yQv7XeFSmV!<8CR?LZ$)>#`c~~N-sGUd37h3*Knpfya+})9#h`ZEeE@6r=4v%0%blVuI`99qr(xed$3KhWkUqimigAR2dJEF1y14UyulpUXcg=sU^#)rmOW~Fx%b&)Dt!7PVHU(QX9X+=ld#1-qy0`|0{*J|?H4jn+J`UVF<hU{tTu7yTsVngNVu#_mbbxrrnuWdPT*F!#+eyhC@^~eR=T6aMd7BlnsXtj`re}ZAS-eZhgf?_GG11}hjudT7}l4&WJF1h`N|rTma#mdpC9r~Hpe>9yeg8ME3Pw51K+X2Kq1zm@Pi#G!nG1$_ixUUA;UV2Dh1&^*aNc!t%2EU{|M_ap^PakyWvOit+&n;T93M#Ye82IEIwCgzX?>l3Adms>PP_T!nLZ_4j%@57FdC=E&(C1fW#rkgt)hau)p=1uDyo)q`79K4`)1Lykl_(Fmu23>csEesekR8d#V-H!DjH`&AtROS|(N{7k_|kl@H8G0E;tJ9)qU?h7q)H48YiLbP6Bkb+4O$jkMMd3Yc=|8f3a49t6DpI$<=@-HgQs#5)JU>vxshb%%P{hQOM50i^GcRVK<OcwO{#;P@ZWXCl%}8Fo$0Q@jn3O^<ac2X^CY6Hge##s!c+G58cC<a_%3BlWqP5Ks8H{g=+0AZQ{fM%O+)j%kH;YITjyL(oN~!Z$1EwE**P)WRUUap0C0H_7oWrogZp7lK{73BhX0{cDAJ*-5YitNmBMGCKzoLaR6+yf#vDy0ANl+Tjbpu47<ShEJEj`SHd?Jzbx|7olY)^E3~A>p{-HEKF>00cTGwkoVi6<VaV7{lR0An5#g+--nWwqG!VC<xm_iI7<e{+_yWF5CF9_Hna8i;4|tav_gxIxwJxtrUlw0GB~6WG0_}z(TExgtR@U)gH$Y1X$)?7K4q>CGt6^M8vsq&mCD2XP{<ME)6M^$r{w2~`2C2x$&jF<24I44<5TySPg+RZhq^h!DveW8CKq*U7DfK71qzw$-jM48n{PhjS_-AT(9nti9xnd^qoYu=g~}K+6^j~tI`m18JhvZ=hN<O1HAru`SpynpuK`F=U9>oj)1%nXTJVrXP@!gf;DQ6zw9R);Hn;2So$zEBuidbO2knLD#7`WKWwB`qBj7_GZx0xm^YcUfOb|5B$}~O}+bhnAN**2?jS0b)i_wofms2!#cmv2qW4zim0WTOCRH13B`Dj9NtzZ0RjPWm~jO~9XWax?fu~Kp9t@wv}@CLa9%{E<<B!ad6_J*V@B(9H8+G}v^ZvI8Cry8P}{+*KLPn8iQ(ev6Dn8eAam1&FsP>o>Yy72JKGOALH--Ca-rNk$fr9B=*`4=!H+Pm<HX3O`=Zl`!I|5d}~b}uvR&(vj-$N(S-TJ`rN381zIILx{ffF1mPlHDRgj=ZF(OwA_E*ccJ?FhZfpTq%)C0N*VKAXTwe`3J;~UmWzoE)hLvw)u;s<%g^>Jjw}boUmz9MBG(#fXDDI+&we=82pi^0V#@S&7bO7iIYN|-3rOUz{80-Uf~!#mES1iY|u=x+*4UG-mb2*Fc2ZO)Vik}6}^<(tz;GY<cMaA?ur_bktDuZ3>pzG)50Ol8t8#ccMdkTDaZU*fDA3-kL;5)FoeXqe-W!eo8u{<M6%H)o<$xo)}oT0(zW6Nu7#Y2^YHIQT#5(dqFocR()`mQGA#PyWq9(;<aLDQJ$>}pYmX}b*0FQyFU_yu>y7=G;^)6JMf%1{s@$Axu;bju&~c<_QBrVGNxFR_yFa--LsL06I?~6^o4o90K#M`>@?n7;;3vDV@0eCG1hnJlo1>1J7|@%gN!0rUo;o&<EztE%0skl@XT4X);-lwJ-cV|G%Z9m+{phqP<bY$WSyqlC%g_GfmwB3WJ%B(d*i?Q58-qM^RfJe7rg#2~#(9>L2ri*0!z>l*bOgD&gxq}s_`_?dDCh3=SOj0kK7RS6gv=P~gMxnE2GI$}DSJ1i3e1YYlr7nIB{cj0i$AOx8~{G=f}lhaL;&Mv@n+$CL*88QT!U<S%&)=Z083*`iw!}Tx0)?gwVzb3jLfoK{g_`twB5OcYW_yc$~g#?{U30xelj6v@i>$(0Ae$jCY>??OY>z1?Khl;+#qYYXu`KeOwc^>#I1@tf9DU2F_fKUDlx;DdMyh{a|0K-tWvja)vWaguPEI=Yj3wOGMPGfs@k;aiu!1YAC<pu*7z?l>topCu-6-X&dc7|i@MsdHUZ!%)tLfZHgyJw_)Gyy4+vDt5!rnOuxzYkdaLt*j^W#8dh)lWyS*6r4cG;gjW(^)9k*8OZ|XtNfHFOD8hc%ws~m(Zar`|F8P*K4Cr1Bb;q}p-SJKyir<gut@Q#Jj<IXQg95|q8>EIJ&lI4+)?O#IFViVmi95|#)Tb~FT_El8PQg+o{x5ETl1NH9hNRvHYcq7056D{2}Tv1oVyf!xT{U&Wmb!dCN+shp4Az}-%YEmo_GYe|CGW%j1QP6`-*=2Jg%~Gh3QPPVaMZ`96CnC?R|6d5GU`~eW1*ZaK(}}CTpLQ&2XEyfa8yN3XW9wfkj*tR7mcl(RQ-vb$p#{)j+DKkX`CMKBz>sA5T$N;V_tq0?k^8Q6CCB+P$>Fhfv1}2JAX)?#6x?xw!WDBQ-~zX~c*EOTDEe;bh(0Nv%T5IBms`}Oj~H88YMZqRr*pF}av9<MJz3B~x^fnVjSKwG>{Ts7i<f&yf0kPjAk*AD2olfa-VBPpG)VAT3gH~o2SPi<St4N@xWPd2%zX1x1MFDP+pNd7&94!~HfVsY^e}nnMT>Jmb9J79rC)$MvPd+*2$*@{PyY}*0BhD)Mbvc4znO_X;%v6?+r9w_^MRd*ty2a?@Z3N?Mgz64KK`OSD{^+<iF)fBEK@hJ8$xRn0u7`K{3lW)@6xT5LTz=a%Go*Djks8N(qL+RlfOK=qxdde>WnS=^A1Wo5-|GvOj5B*u`%;uQ$UZkP_U+OZ3Ix^gh`XZ%;8*)x~2}S<_90A8yuq7R$|4^m7=}2+a3$eXQ+unRy5fu;f_|r@QM&>0$iGOP`9B^v^>xmqm;L7Us4r{grb!-NDnRYj#gr1H(HFR+?lXfFHCM1IsHIcv@Q+dfJH_yi0|iIA(V>_%t~vM;YV}ikpfD&SRz6IQQJ2B@5<3rG=z?SsJ>aCtKXOgg~k8(Q(IKjYVq;?s)V~<52mHR0|q9dVg`O)-6XQRH(zdU+aR#=|Nr|BB_RR^0{j8*6MS#NaoyFKrd`+Oto!OLi+W;rd9Fz8JbJ1|^b7x(72I4b+vZ!|G!43}tGejSU6YE%(ph4p6h7xPa+Y?=f^D#u+XC=1$3$TSVjRl_hvOJd#qo<@ktHuVPZsHYh5wfhzkIwmRdXW8wXAV|19R7P5B4@qj=Pwf$YnG>aM|I678aVy;(~|I#}f++i!9=v^UJg4J|Ufz%r={6AlG%yX&c-&-dnZB$wsTR=)oUnZgWo4T+$r(Xz@bM6IzqV!=<@ZHK*a6@|n<9srkJ7=RM%ZEfna3dA>mLmo`&SxdNhMx_QC?hzu0xlmE$sNy`M=xY)ol(nSxZ6-Mkb?v$TD<gF4{8UIF15fnefW3W%N&Z6We*ainjXd!}RE}G0GOU(<Q``ynDfp7z~MntKZ-(<S=z7ZL#bZG>>jBkwG`yNwiJ6NPM)N;$Y^BVHPsm&VCoexc=1JTqRnWJ!bnh<COATO#NxxmB#2XGLcfJb%!VuOYY7`J*){yD-SEUP;>AU*H#L>}qkI5OnMKCw$~Ok$J=U80N(@9w@B9EQ`IXEKwPOUvRMSibl)(3)qo<`^_rJ_!tz3<Xd~U^wOjbl%+O*f0TMB`7HDKf?H%8UVv=UZrVAJE*6pDuNsUG$28FS&LrI{L!;Iq}@CIAB^mjtWD~)PI;|_L~u0y@V!;~NmV)<n11h+EUoih9tOn{KGo_coDrKaj!*53Tm{3gl(kLG$JJ967p;v@=%0$UtG`EkbWHoo>!<T45EnJH$Z47DczT>ZrwJoIVULyT$sMCIZ}h=!Ue~++pD=Xj)A_#?(U3q64vl0E=aWd4F>^TDm?8In-BP&<{Uy%b%yBpw%d-68!Nb?=vB<ujw6dpF#EOdE@aZ|nIsLuD`J8JY8#`%Mc+zE=of^%Hv2xz#-k{IdDoyfJGy7wY-04(ur{h_ArHSc3#h>hfsK{k75ZJoDqTynhJD5t&9ld(6uAZ7*eM~l&jc<C>{ZGB?;^ry*NnPXCC3en1Pwq1JQ0rJ~BAV7<7A$w91I3fP!NGWADA4DpsEmQYX2W8My6ivM`=zI`l5T_zRk*R$%34_ol{hw5eT{WeZE+(rQ1Uu56EhyHq%~HsZH-$*f`J>PEK{@Qw9ZZcOozoW=<{dWwv1ue)=zH~!K@4?Cn3vH&z}#MC(d8>R~q}_m^X2Qy^G9T{E{Jr(TiNf==qMpIeeX8U@9`kAM|z_yS*h@U)JRlg>-gZH#hJ-^7332P~KXiWfil_UC!_E?6ILYY;bQl(G9V}MOe9*aid63H1vzHyDr#S0@I-b2M!vlzAo6hZ5+<Awn7pYC=wpoQ$xc2F{pun4jkTHgA?%aj|ZKb*jYBwV|m-Q{S;Kff6xWxlF-M}Nm7)=(xmpSt+vY@ZXu7($)%|Gl=D?A=1X{|rLd=Ir3of4Y%9+v=jdDhOI7CAu|Heqt+I1{(ET|voV^XbK=I7(K09#G9{R}7Kg;^{Kgx~r#%f&ofM&k=QUGLS<3V6+ygvR{vNFnp2T9V?f^S_8^IusfNA&(`E#98msL6)qhOeBs;^>#YzG*_S`?4(Ca<x$tIpzaH(NyM@Gipq$(y*p~g*AHo>e>3b>wx^aE=%(y_P>;`PKMDwm%rTBp--1Pyt|Gp=gsFN%QEW{#b*(Tlg1?dx(wQYpkptWiRVhLv3#vr^E#P{Do59KBGl2j9CaT&A7G}m%05K84-rqc^doZriB9mOyI6TPa=XSwTZSSLIw7?$Zx~W!qNa>wC?f;P$R0VPCrMjLXDZ!Y)c@P-b?oS1dR=|xTv0RgUL~#0-%7jpOR=lVnPFdBtM?|Bn)Hh^M%1k&5znWY;u!6m_#{0-xrf<o+PzXvO^B_B=n>L)9edF~<^7d@z-0J4)EStRnM}r$#x9<an{XAEF&W3CiCH~e86DG8oYcGBS`N{sRDUE@m0~=38(#!MwrXo5n|tym_18vBi?`}H$?3{DuVY%(h)-13{Fz*<FfE$YN-EZ9BQ+ziFMU;W(OdtT?+hHEfUguyc3L2ri%Vetrr;Hrpn{D2FEt_Z6S4<FB|1fPFr@(9$wpjiVxq7pfM9Vzm|jW(!^N8FguoDitECc_;zmd!bX*x6#srn@jd%)-fno>>!%WmFVLVMhR1Y-poF*v6C2Vl62|FbyMWrMRc#@zfXb08?Lu@RHq9i6MA_HxkO~h2tnIEG51b!RwHG-#@==2i*7~l!wdU%joEF2SXkXeBR$Y&5;pH`|QkN|OtLMA043Sk7velRtd{9XX@8Tm`$|Gl{8i5V<Uv}(?{@gi4(f2ZYd=3s#+`YCtIGj3&$a2y@EMcc+<&b3RP1@)AXN~>v3N&i<mGnuLKDz&8<NtCQiBGSv4p}dp4u>!4(l_=@wSIS5@Y4wzq7u|9yBPS`GlN8*wGTWctP*y-LHy7O(oT5@P^Hv!xC8y*X0`Y*dqT;y>CDR8wFt&sxOx+7CohG%EI<6LYZ~+DzNGN}<>yj7e9gHk<_YRIOYiJ4fbsKT)gJu2l$8$}~8Dv4$q%wFk_pB*^Sa_|F4vRVi7GLVpzji`Cy?b`-7&2Hu9xK_mG=tG8BYZCRJ0>yCLbYRqMo_<%8al2tzYG{4*-jG&K5+P8=fAFRT8d70(x&tRAQ8Ff5Fsc6ARvGO0z@yG7k@nNw?rwn)JgCUmK!95Y(UQ1=~!83%vqz@((6s#Z!0$aCu@*qDFpMTj8<}Qb!=(<rx#)YoVln(nAy1!Pz1v;03ad|i39R@I2w&Y9E}8jw4n#o4bH`i<dm2+#YB`u3^0OBfdBvu1OWm7cHd?le(AvUnok<JR7{0=17w{*wg?3u8`@b_q})2}vUA8a;@C2H$dS81QoZ+sy1+L#k#Sv8dP)Ko#_|F)`_8P*1t?;$KOjp=oHp>_-JR|G1%3!K`G#Ob4t{J3;<wTQ6^$i;i`^f-Hf|5Tco1dHnTAgwGx640k>7>I^Z}!YXF;7{e;Cl9vj=2F(>o#>YaoV>HcVn^&H|S*{8esfii}Fem0`A*DB6CbwfR*Po~bK1ZSt*4Fo8OOH4z&6mMM%EGG1iEJp@>=S&N0Tzl`9|vIg}l77s6Sd=dbrGF>Rpaj8LdBO7N~!4XiYLGY@&7Cbf@0GnpA^>0!vrdwAM1GbYuhVsHKBdj@I<%N1EX2U@Q$tTKOPAuNkA{k%iu8OAX+2(ekXi(JBNE<<{4ZaMUe-f+th6OZ&%jsFA+=bg*7i?<lb%N4qK)o%>F3E9{S9ASVUa=_~1pf<+VG0IX`LHU0LI%P)nUfT+t=0>WKyMNEk0?Z>GW?5;%9Or!Oi8q*vMJ2aP#evy@u-{nA9s_MY<ZT5Bk;tlYomm!Bg2uVc<|~w8@i!q2Nv5pM>pl22%vE|Q(<n_CE(In63iRA3c&(5h{yz;8CNl}H%#+-0{5BTHAhyNG^3T`AR*WJC)Y{Z!Ng?%Mh^6ebSJaN&|Q5Uy?K&GsaJms<O`elGC9LGiP-iyWW8V4GSf_KnFM58A>f1jX=G^6ax<>CSA@b>=|$n(8Mt{c1^6_X`F9oV^-qaam6ns8onpYrKw!yOm)${<m&$(ub*?dv3=8O63KTCZoVZjn!Wt}7kO_$r`apMbM{{`|Y}f-#35n)azzY$8GFL_+Vkl%DqbY8TWX!wdoa3S*C~P~%xxP786`nsEs7!w4s4>_tWE#~*;MBB6bL%JeiW=3hreZK{{<OeCN%7(CEFjAFp=?n|6gv~E_sJhK?1Exv%=2!SRmj{i&eOh)6%)WulX&BiFf0^-VgYKYJT`AnCmYChMi`6V?AR0v(p0=w4!vRqmoCEx#ct58;TD!)a=Xo~{VdCg0PJWt@yf~fBbr_xat1dq*o$%435&S<$ho~})iP+(h}fGJk%k{=&x@#eF<~c!Xh9xSz7jj0<p!8EDfm8W`>R27Cf%3#2i|`ChIkXqY|$%ea-F$Pp=E_aC0&JF-aAB&GiMcpcx-(k|A09I<#afCfI58TTKx$FnTPhmB<*9a|7w<VogMAJ7hB*TVI<~lVqMt$`1*G(tY+JKMDA-pERyvU)K{dO0-xf~)4!-jhnO_Ktyx$K*$o18Uy78_=ghMMR_4GIcnpI4C8sjNqeP`2Hf>q_2|jS_NS;$TYRTghkhB~b2kdfd`~ZxIB{W{|5<F@CE<sm}WN4f)_IwUTOswdiFj@QyVtXdGBvqbUk|UGm1m4k5l(l~Z<Rju*^%;CwQoCfQx`8iExgyyLuMp;SQ2=<OnOK8YlC>}yPhirj(GVANA1ZC7F=`I7IONF7%7YnG7Wb>DHgAywyiyL~Bu_C|$k;(GE!PcmT1RfSK!u%^Rp*@r#u~nWV3WLIy`cu~HU)ipU77&EXeA91Of;&!gjnisQV)zPBhb2<&`WAOMnQ|FxRZ$CUX48Yi79`i<!BH@C&h0b)erIG*fg<$FoP7VOsm1>Y;Ug9gzPkrNLnG#QGH#CAEn%88A{N^y%jo=RsJ#X>%yIrUO*`tqFp12*~8%Yn}3WZ?hr=QlDA_ho!)NNr4o2#Ve-fI5P3AT%xB0(=hiYW0O>yf!!`?70o=Vufb0Q0b1KXG|4<}R3~r4^)sfJUA^kf)CV@T|G(oQ}sbld?jgu#k0p^{bQ6>c}jK0HgDy!%gmTh!jG@yNoa)6&@oxUdOu+TE0E%qLrO!Wxh&O3f{VYK@oR<<)r14?kW42!dgZzUl&92RM_&e)*&TLOs5&6$F1aREur{N>P6Fc#a97^)WTD%=(CJ-F=B5FH?FP*s^K1n1m}UbK5i=FeiY!<O>LXuKw<zwr-Qqd3MnJR&T_S!5Ed-x38~==<-M2s)(dQ;M@nE|TQI2EOy(w%R6Eaml0>eH~(BTc4oFbet+)u#RYy7t<;ua2$v(*!jw+uJC{Pcz2Zk6Q9a-7oW<ut$uI_TfU4evuLi|<Nyc1<=Q;J2wlW{6=rV3duG+q)e2?4o}V2Ba98y&>wBj=<W_hJSPXX7x0hli-ha^YGAm|g0-7o`L=hx$zbq^OPz?pt$2%$pLdVjH$cOEroPY}D`F5HBk;`Zv+7~wmO_i@`vzYn1xz=hByK=sRbgL;LPb*A~vFn0_liD7li~^e)eZoNcjf43!NHzI%a>(LKuxxrUr|SeFl=2qDAK(NVy%z(;@P<x;9Dx@l05+D<md_y%{4VS08+_{eBX%Soea`^L<w`^pu+Z6=w-&Jhod(nfm4V=5`oF@n8#+cMzZ>O~XjDRlJ#Xr+0VuVx+LFA{?RZ&I;^p@%<xBIq)FH5w#l)Ja7{AlS%M$4%IL7%LtR3v+Zftebg;%OQ7~XDp4hsjRY^z`b|2+S<c*5kS9Y^=E%b7uC@tKo23;1MT^*b~3V;#91z!<SATcJ97!h;RUwA{dY41+VC-t)*Ez{{$5Zwh6mqTZjO(A?=!lnPeMIj@g=QWxn`XNJ#e8|u%Z6P!mH2&NijC5k$R>7;EbSWA*D(xpXgolR2|dVW+&LLNs^sYZ4OkZl3%mwudHEk`^-J{jwu5Z|1ii_F|5gbHr*QO70JUKVUY)LG>XsDSib4oUW`(ifJxG-WDE+=1e+V2GGHM>XB*A^f)Pn}x}$A3(S=FjY9(M;A`|oM+d-`5z55xCOY_As||v=Nf?NEhd!Usa9Usj+s(gjg753+Q2oL9Pv7VVZx+1ZCAl_d{OpJefZNaVl3fUjn+lsZ~W_nH@Xi8LFGtiie{(2RtOnp;nok%5yLE>yMIv?CORnrCeD180Q{rP*x9=oa)m5P^KBD7re=s(C5t*MtDZb+jarkMmrW-{_WQ<REGU(~e8%wp#bO{oXqXsaG##{p1kn5QvE}zAKvU|HzBz(YrzM|&fza#>Odi5^CR&1Y<P3>RE7H0SYOY}k7Q*C`al<y69o$2uwFTGuh<m>JG0-G7{d|1}ZQUDHatmfPPyn?t-Y7*E`(Cz<*QBZojXL$-LMw!`Rk)Q_SY;Nf>*J}zbNRZc$XNV-rbJb}7;nNuv|0-fJPvlu4No5Cl@`6RWp|^S1ssrsDGwI=f#OBE;W1Q`OZft(^EcyY;kKyKNG8h<-!*x*sNOvlUBZyHuu#0r?Cwq9SMyzI7z6QfQSRLNkq~L%C<w^nMy_l@0p_Cy`ND@+GmFt?E+w&Zo+XrM&9+3qKSB`Y$!XJ(`5AV*N<?%_{TK6>1yRKo=#zR;bavVS1p<I7)>y8WpTFT7aRFc7hhQZX?rV+wO(<#u2Gu7}$Vc6D$JeZz;v!J5#0f6Jm4YO3n$L}8zLi4U225;ND-v|_DPrSi7t@BM{$xMOJ>lw2V`5lsxYqCp7;7GBi8QBJ*fJ)JitA$3+^o+Veu;8mB1(T1;OZfChI$CZfJ5kk(fu(uRhI}+C$Ni_N9)!S&2sihe$~;&9D-cU%fGskfeR)hAF~&&=ypu%X<psYeFzadyH9Fo22Z*Y4WXgzbU=hY2Y&*>q^^~SMUhTGHUVoEhdJ;1=T6tafgc9Jq&G^pswk~`TU)!MXZ`}<s#RzYt`eHusz*W&N0G{x%P}lF&L+F%3jSlL7qbL-u-S#3E1IuW2UpaXF-)sQl{=aDT)|JA@lp@<)kk{8eBsDuwRfg#-d8Dx$RKVY)m(Ro1fPUTl$yAg1<hD!>c1i~@u&9?P5p`BFOBMpZ9c^0ey29f*n!7V3?JM2U>fs9u=yd&<R-<Cp-e7P5>QyBZnbK=W`wr;%;NNVq!1Ik4Gc15kZo7TC%eyW()HsgdwKhw%9A8hkyK}5ifhq?_LdE)-y)web04`2sM+7?QS)fj#FOi#=qK?Mf{%eCnLJn_$$PH?Shr`6+vSOeP{TpCapXvPe~?YKy4<PaV$(jw|M_Ha!8TLo?kQwFY3dQo-;*I>{H;Km1f;K04uPpQf1kkN5ffpfQP*ozt6EHjAZnBaQb9l+BJC)aQfE#E62I8pe?XK7a!a4y|HwIN{J$2{P-;aB7sjm8(7dX+cL7xrhaTWa{tG#8SPfA_DsxQtEe?q>XXJErN^!T^(6GN3`XNm_6%Qc@SH^v?#JX)(9uG-1!w$jqS!{KMQ>iaMd6I|sgx_lS_}zKSBuFc$+g$$oV1ZI9Tt!KmUWK`!wfam|wMs8rU<%<rUVJUHN~0`e155~i%2C)LLXmr1M5a&YDSikR&rqMQd!mEW*E6B+@zlq<=#o2cx2hyo$O%%454zlkR5tVN4*R>|a2<yIZDVpWBEC|Ja6K`36Lzpe`g6VgiwXYrqN6P3GYp02%Xo&$VmPVl9Q-bn!0_8Dr-M7$r98%XDi%~;Ic(yDpHCH6Oi?qnEno-obLS}d$5$N3NvXUzyL#eAeP5g5Uq_|r*R(KxQ&}-9#j$f65f>8-7xifgAI5_B_Bg?IO@gIuzn{grpr@@xv$a90SD72$7&rm9gTqAE^m1Q(39*uia=Jm3V7&8^;S$9>48>_`Mx8yq%nrRX^=3*N7KZ8Sxl`p9GtvLPH?d3K5vUF>cv1qpOIUTVtcXLhOb&8adUirXxiUHy?-cupWP%6QMH?IEOPfo-xwCzBKCjNjIQF_ENTUm}aO*XS1mB%r86=7qW|}U@KqBMzOqqvFMX>W@KoUO`Hc@c3{5CVQk|(IvVNXA>gpV~&>s_oa%nNt_#^Am%Jcv`F$yQOUcW}yvi9gjte*k;7zQ-t|#XcfAqHJy9qT_JKU`;I)quBEs_IC%p7rqgnp>O1KbkBaGbufw^Bg;MeBj~P)Ch;HX+e2M*lb9_!lS|yrl$AB{t{|5M3ll%Zw+26l?Tz3Oij$b!d8{D#{3%m!bYQReT4<evd|Z8jQm)gjaDTRWq4E(<Gx{J)H}c+y7Gf6pa9>KT40H#+67MYbAxzshhAqUQsb&XPuj24Q#<?<1!no+tQ)zGtxXVj&_=E=}N+(<1_dKw!zp*Hy@6pxBve-^X>{##+yT~-H=&W8SR+E=~yf`lSr0zK5K<_ugB6zO@=%b7UL~#uM4|g06dTh{v@Yxf!9Y|Q>E!;C>)XIhQ&Hu1IxpH=ZI-2X(f<8vs|8FQ2!@UKd#i+#inQ_nWdMnR;81u>lc-y$iX)#n^4O6e$_+ce&af%lMcClM~eu_cw@|Rq3MJRTLII`$C&nY!jg7}f-ys@AvCB&KfL#|3E{{9EPBU3w1bVgpVQ*!-$n%O#I!cDiylI1j+@W##ae<e;`m>t;{c6RC3TlNfw%J~JoUorwOlt#haS31PU;=!FaXMn5B&Tz~LQh=RyuKwKAe*}cL5^Mtz?V^4n2|pfRjp{(*BIpH}!RlITZJITQg@T|a0%WZuXS<<5f-~Zh8zOe*kPu;bk_g?4|4_&WW?HEF2r-5=*zte!wGKk~Eht0eDfJpAZs=QWzD1mY@{1lcuvmq29>_z!Hdk%U4KTzPDrS{O(56)vo^g>@NlEZKXasWPGu+**UIIyhf&!;WT(3ju3%QSs7%d1G&5(j_^!5<q!dUT`B^gDXPr{wKe3kmEfP#<7014Oh-2Is31T6JJ@m@2L2AM7lGC7f~1mWbTZb)!2%1)pDM;<{*%B^T|536-db{2$17z+rg00LoYAs-1IGGNz0$tQUFmfYcf4a$?o_dm`U8ZaQA*-JKr$rstC^_^m^Bl<a0L*w@e9IPdV#UOGH&}b0Eq^!V9CS}P8;vER3xpoC*11aYpO21g`V*jt~;;FgSvCW7>9!Jwb?Nd#aR1&u-NrLvKD~S?($dcn7+OcDjZn!qpcVw+@bi*LHsC46fCo(;92~Cm_8*%SX?G@v6HkEEZA|!>ncg>d|xqKc00u}bMd!hQU$<tgfA_mA0FCZtf7khrHtR#=kBq&STLMrRug7dde1ZS#1aZ_mS{ar(grWWrYAc8@Ovva+_{y}4ANGC2FPo`T(`lL@hJdpsybj{v&U6TcyAc*kv8s009F;T54IJH<U>H+JrdV~7fI93zVw#VDso}3*xAV&`cvxaT8I0#Vn6ll72@C~SX!h3bWq6A8*H<T`3+&UZ(gpWNpm6|MAGbw2!HE0KK%RVV)btjUkHB}9FdDaP+W2??lj&m)ysk__2wcwj0q&kiQp~q@V44O1rzB5;MTUjQtM02>5s6pj6<&sUuI`H8tpbRUij+K^;_`6F^f8v9U$RUed0FO_01owW;Io(uI5*4<k4<j&&?1{50RFs_b5#yKl>r#lE?x8M|8x{pg%_^Bjb)5Sqr6jXH8g?e7UA1)fvH?S!q_8=L3HS7!ne0IKi)%n9`G<8JijIlbd7QR7#(LzJD9IK>Lb9zwzyR;4ZnkgG$urc9^Y1Eh;D_0vCQ5RaSoB`EM2Rm^^L5Vfli~rb6>;I`sguv3#tRt+SE<1S2^<)(G>Vdr2IYE<ABY5<H*5PAN$5$MNn-VaP1$4S%MQ=+MFoC5SpuB_hyZM`{s!e2xzXs9<+fv?m)xqO$j7a9d*%@%{UrzqBf`)eju)&xlD%#K9VJIvjE`SzmDH{zY*Rj-B?_sop!5K%nZ)ZE0DQfa^gduOGSCp%f_3r0XPokQ!6MAdmG<qv$FL!ZTs|md(*R6Yi=6W$Aj$38<7_Y#U5v^a5{&7}+vol9Nw+Aimf2wyo7b=zG%Y8?sg7r)M5~&$ip4;@=XmPzQ7ed4FQaN4UzROC$J9MDH|<6i_tkuvSKDFz-7OGWD(>XXvJ+RIUk)o*xg<j09I4z`yrT<_fISA@H4y?$^hu|>AOrW}7H~HCrp9Bp|1U+Cy8YvfgAv4|n5hZuS;P-!oJynR@*rq-^OfjtEGab87i>uWU<f5yxK+FpL>i}E5kSNvLI+lRXv>=zHy^NehF2*BWgen4YLx{-hzrRM>&)^uRe*jW@F#yp(U;1qGlD%RdkUeHF;`e#4WOyuED^Yd#Jw%V*3^QlNnAJ1DvQJ^3x~y;(1$ydQWkoDPar!mFBT3dmGB(Q{ipCaMPx6cQiX8IPV`OSACULhy-GB@?1_q<j0^ZbZW#hc=BG#M!PPY_1HrGS>BnOXt;vCI-{`1^_2nRitImneoQJi<^3go9W>sgu87%f(ea_|-Fg8KTK3e2z0_HVCL=wu+$ithAxr4Mh+)O_mbk-CGAlj!D>!Whzs#~*<6(^1-T`#v#j#5H$KPr*8j+E~%v_!U5__?)@*!G6%OFDgp5GaX(eI@LvS!X^kTK4T^E6S;+uLXV$0?X))RDnbvKcldCAEc3tgr@^;NLiq*oQ?#SJqYtwfx%Jauzl*F86K!ECJ5|E3aHvS&Q`I@e6?@5=_jG-g&fY!LAo<r<RN1y<KTO{;33BRQId}c%K&7992`%7lRh5<#b(&|6=v8BF1Dn4@FVu~!zSZ;d|_pOMU%nmj*S(Y>;-~6<Zmeg!SfOkwvK6O4bTRg?)=wJPNU}QO-puO?M2-iyl7oy+`a)CRpnW}Q@%nWcvPE}3IUT6bbKHUUyd|rLwClCd`ZSWamn~N(3k-w-MqyR8s0BE51qZZgFP*zkey5G?SvQ)(4`ehUIMLQmx)Jqp-*9iP?V-Xt!BSMC{d#MxbChagIZ`Ls6uK@AJaNaBjH&T=G#_mgs1N>qmoZok~oqm9`BNLg&f1AYjitC9(zHVI0i==S->98vMceAxg=9V@qKJ_Sea69Z#sr)58Bc`>5@PSU~s~Bn!qn113g_~SkJ??Eq+A=@AX}&?W|X-2R$(n2$N%vfZy@**KnP$J)et!y1;^2_jPt~L=TJZ5T*T0cZn($7c4+K->V#-;+B65<<m}-0-2*GQ!38Wrl%epDh_<$QSS=S=12V<m3`hAVsKlWGV7Oe^ATnv8q+xUkp@-3i*!(Bt*qMnuVp-M=vsLPEa(K2UTqlyN=lUoY6!Nl(bGFZd$NnRvb%^i=-N=xu^n57t5hFvvqSvfpM54qi4v_>Xr4UJ`Us!pz@k#PMQui{WGpo$lrbLxF@KX8g4*gNFZlpw8JZyp7_%9Ac0n2UcJ~+9`RW_CZ!N4o6q>pq#*&RF>Vi;CauC~#K3$OLMOI1bUQne;IQN23lz-{2wrC*e>gpu|lqiKZKYY6x#NrD=bcqB+l~g&YXF<_N(RSTcas6+b7^xBSRjR&l!qafhrpa}Rb3bXfVhEt3UGmaHe)2;=MVDL22D1SWb@Qxb8Zs!RCt&|zYC<V5v#xOllNcT%C5}BD@g78O*9epjz3B2t3Hkw6yro*bZ7+BdxhfHJ&|7WoJZ@lNaJOWt>N3i6ZmRc4!}@*~V#a?Io0*EOXQ~Kaqu(jeoWB}1g(HWK`le@D;*knDU;R<nW>Tc8Z1a`2K>4ipR=a%{aB)G}-9O|^2cho#a>&egVo#nOW%3<JUbfxO%(-Xn1kY9|PJ>9S<T?s~rsEYFuG1>xG3P?_)-k@CM{)r!%ELW=U3sp#gY$1-0iCE^KXMc+=m{mfwtYvCfdB@~Is=M|4!f{~;V$ed8vmCxie4gJJL`b?mW0IdBka<I<45a7yAnuMYg|XFs#Z{=7zKQNUwbZ+YjpJ!r!!3tzKMs#b*)$HM4q`PHCCo_Y!#E8Ia9oG5RSSR^X@^wEZFL8lvA0m?fOg`{`J60avA66@YVuy8U_4sN3p<Zy3!)vK`{nB#axi-M`!(rz$w-T;_H@!v{AWSa#6e{(l3jF9VyaU0Zhg%cojz7ou)AEdM?Vo0~yMw8QKi1!WX7A-Z(gK@b{L5lZy@Ud=rG1LGnawev3)7Qz2B9KmX5q5>!GeP=q_jzf1~jIFW+&eEzFe($R#5y4)0BQR5NB-iY@NC#;?`9fu;)N|&D;sL(VZczwfx4&?+aPw%4<?*lA~ctLS=DmZ?^bF>Um?Kz@p8{X|RLOK%Ndu1iCtrH(6GnAntfkgXGKUW<BiZMU&o-MJucoGXojk6xwHs(@}5vfhDg)POFxtI@Mod<&NGGcM_l?8@@Fx7YV(%%^!d$2MYJgQ`9oN>_;rB7GCv*!kl2b31@K>Y``cZ0YxKj*%t>W;0}As(s}PDP;#xJ-eC5)8w1YJM{bYVadC5c%_ItV4guRYYcGJg|aTENAd6{Y(F9@lQK@TXCS;p+K-39r(Ur&6KHGveoN%z>3j!PzfvI?M+XPC_NtnW0HQ*l=xdb*kvNsM!jB;mu4Q#xQ~;Kb%;zJcFK@au3^RgJR!MWWlwJtU+Y<mcnujmZmqnmQ`EY?kZYl59pwy<FtH(kbp^_A$YP#uv`)d9xtsvDFoKMZ(;^##RY)UC^<6U7meo9d!=@b_j3MzR))a4w<lqSB*bi9P<mkDHYhVr*$Q77}mhYYG2$^`->DQgRjx#<Wt>Xl<p<*59qa0CL`6|vxYcqj#MIc&gbTK%`nN@PN<IF^IcAV+N>QY`DXE;!StxPP-b)2%Z<0QmmN1=<hMTs4cKjuPC&?WAU-1UYk8ss#3@^QXMLC$lzlh0O#g!JDWRL>u<M|jK{SHKU{Hl^!hV6N}?KS`*MSbyfHZYOdF!{D~7z7l7gFVA&J0eqxE&H)B{4uj+?fylmf%fF{;yJ$#ysD<9$5JVIJ#3R402wtt1gH+?w>0I`+#L)3YrVke5&wxTMb%0uSkB^|ZlHlp5cEtqta0Ck<d<u~wQv6uDpeYFu1X@FH+I6~5L<`J+9rTALlWkhU$`UusJJ~#yAtre959tiSN0O+fomd|(8}T`pMk<wbYJuU?(tL2051dAKieV+k!XJPVXL2XElxwJf4%U3)O6RzO&Y4)=%2#FcV1M9Qu~k)104Ny832bb9!9WkBy#_<L*+0b~+Qt$9&Cbu_^Pb3whWRn?VHK{7^d$Z^I_B~HrgWHx)gb=}GC;B5<)qR-hf_ETsfCW;;}q7teN{LDRVw7HSUyoe2IgaD#-DA)fyOMijxMJxyAnX98hw8wXvfEbghQ*<)9^MZj8iAr1lXcUi}M+gA2@8zbG@!V9-6-RDeHff5-EXO=Y$44XW-ne|C3y=&kAML3z}Dkzo1?FPqBA03@lRj&p#(I;$(9qDuu#HVL&>{Od#z{0%*O_z)P+q9<&!hr@ona_Ln3ncY}b0#Rt1ht!d1tmuCjp>E_}tKqh3W<(SuIvJLe?gf+&GkMEs~eLoO+f-^~+CVKMAgp08RZX|q$9P<xv(~dAJ@K1JDRc;mx%+io{rxNcPiorOGbqof24T43fBUPAWCL<!6`}Yt-H&-hSda*6JWZi<Ts0_-e!Eqpz{KutkAf?101|v3*!gwRV(!XK6yelMZxP73!2PhrcY(f?UfdW}wYvN6RT5_w)-?2*xc>G&bLlFGGXSeVn%mfW4QHzRJ*mut^oYLPJJUuOh;O~he{JNK3@cP9F9J6x$NO8eSI@!(s;UWbBrm0z{r&Dy{=b|jFz78HhR>=vJ+Bi7pOE<7|zYUNCQT({yKTnw;>23op{v))dS`4ih25cfuGiNXnKCu{#u(cFBDV~0fUn<F3b#)voedv4hnJ#S&m$eAC;7;n@cj#j=P4*$HgCj{JG+%~U&&4xL*jU!1;i_f0yd*S}i3Q?xm*FDt40!mUF!&c~`o6G@W|)5P6oWEXw7LoleA>HLj~t#Bsxes`w3QKWFUw<qpM@xBMR=@O4BNcnk|REOR3m_Zbi(jo;Ye6GkKzd*NTja#i1mK+0`fH#G;4Vs&STyCho%SiUwz253dbHyU=HYi-7>0)4j8xFjjM3|snR^vZnR$+sH-1iGlrE}^Y(F2UTE3M5oot{dGQS<uSMNxOA|Wpk#I4?tTq&v+v^daU<cVHKKKD0&HbZ?QJ2o0TEuyOJsgxpM$l&Iqe@i3P<*)B#)w|dVzvBc0-ypA1@rmR`qN6F%#}NSq<z-reh}zIV~Kil=Ke_}<dF<F@l7AFVD~KanY$(SrE0qc9&_=~KQ>;q1>&m4`x2ri64Wz2PXMRR1bb5td;IcD+<2IM2Af?<#WWKi%v0%8un7a{wF8M_aH9FmL|FA&7qBJXdSYFxO}WpGd?K0;2gI3T>qK)GomQ;+`SK}(J#(av)J-3O@f4<dH<QV&)}=C;uo8ZFHlv_^+K^wD;n!WfAIgRNG?a@+amz0SwY}~c|3|6#pJELK76Z;l&<aLTH0*_K<J(>N6)(HSqh1DYH1=Z4P9GnQf7IE#D}e<?6D^+5zh9;BR&nCG62FvWna>s<5DL)mKLk4;a&<~2*?0G>46|ferviL%Zc(mtPGdVY1%W<s9u9bcPVY#q#Nj8-p5b1oeH!yT5iI&6!N{DQ;lFh>GLVM({eAa>n=G*<fdF7<UxHjt%nLiF5-f-G*;rXG?Fn|w;wX?P3>c5_>aYLkxy6yE$M;*<m`|L^m8A`Eo}~$2;};PwpaBL{@?xCjqZyHYP@VwIx-=h6!h|Pwud=Go|AC4gGGc;pT=!mTZ6Ky=j0Xzw_^Q+!_1z)aL+-tyfQ-nfT5;?N`ff??&hs*X3Jc#z>23$|X<Hn4GbSuTv@GG@BEiO<Kl)0X?t!e~*Eskz9vm!$61WsI@H*v{6=;CQIl3gsZLt=AfvTbiY~T)wlcd2sGU!75xyXW=)A83mRIX*X^o6>8YYZwO)|?Kt1F;edt^N7m%H%W|n$;>OZplJ27T6RGe7WbGJ$45g2kXNtq>nX5LBYvh{AQ){F}XrDt#CwQv}6Dpc97YkN%!<!r$CsTGe;bqoKy~LF>!}U(yxCC;YGIZ|K~Ntd<5%-=59|e_B7JI+c*M5shPuz_D7N(A$MtL14~GV*xZtPXvFOmrP;m2D0s$Xt@Jmvv$<?-+$hNW2nrxsr4ukil~o+T!7{DlSgj68HZDli)?1u5x{A;Y?fK*(uVTTxi)G-Q#tWFAp5<#`^#wifhnVU=AN90)(hrwJvLVt6m1Y*=<?KeSf%tTz+~myCen{OUTEr<TdTu8I?!&W(8nzm9fYbt6M<pbMI>9-EUL$>dekX7C?<WnU<wu@124ja>2Canr)qx(LpZ4fcXb1pqX7@k!w2=^69IKH`l8teKQE~&dLc^BCE5c=AzisXnz8K%LTw(uYe3hS-ul49PI<S;qzEzTnC9ec*NKMe6ls(`NNuzhj6bB{5gOPW=<qiyZ8}I1?>hf;z_U7j98e*9vUi0Tn_sGM#1O-8xA;~-G-k#tpv2yof+#-XgVfPa_CpiG$Se(SSwKjq`YZ-c+$wRp&x>2~5C2Sq<yoeS<Y<0tR-+6Uh0LavGxlOd8`op?NnH+SR7R0r8F*&feYrCjFKWeDxBo#UE7s_1&U#i-Rt-z6jk~yh|=hV1<=b5!X7V`F^<wMn$e@xf2;!j&FQV8Qg+o0l#7ziU<6dAr>f?@98=zgiQ>}P*u^{41f4&P2JH_nX$`IU^*5q1&Q`Hag8b|I1X(Lwk(wEX4fMNn;kh5wnr!=Gt&7!0&Ld!Y*ku(62bb>h633&LrB1y?TfTjS;~C3JA2K&+}VvdElr3Z3agoU)ls$CfnkT;lUtPR2<9=nbj9@ZAT}<{X^OontlbwG;UYlFZDRz=eJ6nd*&s(KKcKc|*=fmZmvSs}U}bQ)3Q4vY7E|#m3!?sBKhfB5UpzHB-<pp!(;h3%R=}1PiMuY|xAqWnr|_9pybz@VoYq*Sej&_P&Y)pK>$9K<AQZ-=UwmF_<wCxls8DdbQ=;%L+%X=8{a><2P|Dt(o9tLqk9@9xjFyL>STZgzw%tF)*_5T4@Q}A8FpjdY@(maF^2q7I%wdrm!UVJX*aGbk3zVd(LEkw=9l+c{t9x*D|(M$|TKfcS`(7A=nk<{pDJjCete_^xMPj!yWu{tS1aBCJzNTvSOA9j#l=@7dwujM>Z>L)1^;U{{bpI-}_hFVY;6#KMU=pTVnDI?a%lw%*>eG<z0T#xm`qHlH||hZXlasd`@F^rPGVpIzl2c-1TtiLu)t+LK;@TaJI&QlMgz*z|Q1(dwN2ayJr7&l*hmhQ-x<Pg6DcHY(3KH)S%qjxV+wGW!g>yCoZQPtb{aFaW9DthbD-{klM-OFzJZ42YuX&W8PMYJQiu?Q0G6>`KXar#v?&?Tg}CgqI|)3iaXYf9mKeBQk@iHUrRMEks&zlfM;UVzX@mAnFwvBx-X?TD@Y5*WhB9}poMNA(K|r+;4E&97H1M$L;J(<A^kx;#Cohu0|)8O0&w5+eI*n^An2#*ht21b=?ncCuYbS%9dp6UKL}WR@zht#Eus=Vd#@?K<f7EWDBi{TBUrGnI7$cyRcJ4vS1l`wocRC2Mou8+YmMtGMW+7n+xp8%d=arPXCt%o4M)UB$xX8AuFV5OBMkOcAeS$$^libG)!m^jF3pO&APi%&<8N#=6cak`Ekz^B8eVdcAZB}-SX_}qkb|KeOi<HW;wUesIQCYD8zo0AkfL&h){zW|7@H8XSk%Jn@!Z*1SJ@h7U%mJIf7Z9{eFKO7MCQvKhL`zb?kv|8$0g+>#N93Gn_sc3Kle>AH8*%8tBp-(uJ7l(I|MYoU!Xo&aGp@))<ET`m@UrYun6Q!Od;gp-gx2nUiSdYnTa;O&Z$L&nL+C6j&JieNtaZm%6dm4tGHP`tC@Q`MX2&{0#Jm}2?K=DQ)U|R)EwmNBYXutI>P3cKZU9?#_&q1iKSzdeBHt_#(7MH#2R{z$p^o^FGrybfbzcb*N}=XkpGd(N2R>Cgn#!#rGB1P8&*!ti~&uC2$9aoKd2mvQ)B&_pw^S-6zQd#cT?6bRW-z(OhqZmkk#_RKG=xcsO|*B*n^4(qe;M51EB0e?KkZiLIU6Nr(0+;$JSfER-tN&RT4RtYu+u`Ng!l_a7#J{&(7$<-)RsdAg=LsiE63*UVP5zXDFG70^2ySG~h<n%?b%&0Wu3dOpBWvNHG;WekSvv9AhA?g!ioSS2(e^62_JFdKH=}larcr`KUnG&X~q%zjalJD+(Jwu1~r~Jx^y6Gk#kz#SfyIyTY+hb6{n(?5uS(MUmf@cHj02dhlq6>Jir<9#r|ReNajMd<8&RpUaDMTo>r_z*yeVgQo_c_npM9Cw5BrXi!8hlBW>CLh7bTOSF3hXbJQ)Z*Y3QQ6vEhrahGXkW?+7<2vCN>_k;l*r@>zy84ayT<i)s9(0sg)uSoQ8?gSDhjGjRd%fb?*=Qu%hk)D~vP_M1G(11i;TrH3eM&&u0N&ljf<9)wM~Pg!O>+fJ@Fk|OA&Cs0fsK2g5-M<iucls=>%!UUN0U(>4<2ee5}N6_^#?J4m0eda#TCu^i44?`8<@e-dK`}Y_2LO)js<v8tMXlN`4S%+SyGMNl5HK)0#RFN&Cp9ag+N<{Z4c$)!&$A0joj{_o32gQsN?Gq7g#>fg;r>oqz>DC|Ae&5DNjNb3BFny^i`WyS@S|yn-d*wx)8WY!oS-aR(cuZqD)Fe0i{V|8vqSkGA0!+1bm8_8S-k`@Rd=6uD9H{W<kG{63R%yx$M4QY}~0yCS20lo`h0}FDV76bmeFnk6Z4nDwO=DoQr$_OMDq3A(U3@#$4Amd9wJ*k{c34=W5sl4Oqv#;Qv@-O|p^5Z_(>HWhsgf=lLZ%Qh)R@M9J^p-nd^Mi{qnYS&wHrkg5c!6AECYR<@s`Nv%Asl#+RX-EYu?3xf5GgWk!Qw|tjoxmh29ZWzG`Kefc;470Lu#kgVCh_1`K<l%jC-%~Aov-?Rv0S0keF<_ju?XsErLT|0-?X0_zyex<!xPI<5b91pnSx*MZjGGdDM~W_Yf+bhx{?3;m2oe}^tA#tNjLImg%b^m7e^4vL>&+|0D!O#60G&W(jX|>A%A*qg49OZna-Hv=<`?lwmCY`6|9S3Xi^{OnYjrv>E#rvPzB#SeBAP>tE?#KF?GD4ey_zhA<sP^DouOAh(7dPbF(<^zP{C<lJ;uLZD82uMQlym1rti`cI8q52oWjAR2+2PPkLt!{ePqSkMNS)pvO<Za5mHHrU}^L;6~NgX*NATpQU(!&X<jw+w45&a46qzwF}I`~rZ=G4MsiMP!|OPCHY7bKNE62K=}k5lRS0D22G0a|`H$B`61d9VmcWnGW9#q3X)0d>X;*dRHg4dHwxZ`ACYr9Rdeu&B3(@s(#&X{Mb`xaV&MoMbgoV+7=$A!YvDLkma%wR7=b{cyUEHAU0`S?aS5Hcz<So)VCiBG}kB;#h5Y~S-1JlkP*#XUWN`6&Vw2P*yDv1<x7$W;+N{&cJRa(`QoCQ)<iDeK1MH!XUUzig5Uu6;0Wjmdi2FjM6v8OTo3DpX)zM9K5St5$eLA`%b#K{#N4htgJoYqZ8U~nAQu^$&QGi`mo*4s&iA#hyrlLbVf|48})YNy|WDV$MP!`FXYNX609SlX#~rf|Jh2WD_0v0I${w*x+UUP_tv98rbrU=8M03JE+^4UEX^Y5mpg3-;=KszGMWOAKWo_hdIa?_M>okxYK%@7}eeg3N6rlHi-Q-k=`@cWR#YVij@_R%7F1IT6z_sQX!{Zpn*o-LqHYJf=wJ`K#4aX&nw>?dZY{;S4v9ms*1<5+Gs%FKr^}!9Pa}uA0}BXU8SOYh+~jX~3bU6_vpm(M#muwj_`>Od?slc3|XFzu+`2nG=3)xp1NHy)^dqd~$q$C$KQ*sUZR#9hsTsl+>1iA|bWuh_r#qLl(~|Y(v?TY4%;x*FdJfT=qNXN2==&U5J+eN<7VSLXv`{h6nLL-<R5WC0W#iSDa0zYzQ(AH!VCs{#uwy@N|h=#IhzJFV&_gD;LT15?S-Z?vDYy^BM}7JLntM+fAz5d>LjlY%b>(LJx24O1#i5|3s_P!)bPQPxf52;M^RVo0@9SaD<G^3fK6IjI(~wiS&yfR+bf}ewTLtWcfcySIAXy9CfHc$y45U3=@zn!lsfpJT7>(cKySmc14>J96t9mIM<Moh;$v#T63N0PZ^*>sV?)(w#(=)IH}f`eov(K=WyiK`Km_Lhx?9ds=yx~lzsnep=w<J2!Ubi4?y2S5XZFXXmnr?{Bti*k~J^g2lpUwSX`r{SuYK$sHs;#k~w%aYUz!b*WO-cx^%yGne^P?^yA}d?#P}9+qL5_x>yYi!4SEauoZ)qLuQ_+r7y8R{!?Mz`@!A75gGNK(_Cq>YEJZ}vH`jwg32I1M!pACo|w3@tFaH9``6hUAGgvqm6kl6==Hv#=J<6uXpi1QRhUb9o)apYUqba4icM@U%$9%k;m`l&z{!1aD|(5v<2SL>@D%CzEF8E(A@d*gv?%9Jyv;N0&I^9i+rUP156nXIq@cjrV%ntvm(zo<M6Us{?W)O~j-X>5SycxoRAi`m7GOdDEyfPsHnfDq<ArIfH5-906wp(e<tWBGMGg@j4pa2apYmFoYo9Fe;7TDS@~_rF5KN#uj_WH3V-~ZAX5Mf{S^-5=M3X`TN(ugfg}<~Uz4u=}(W<c5yroigJHqg6%1FYwZ2ZS|sj>C5X4nh%f4U|VNL(j<WV@JUSNk6NM+L*2#Rf8%bRBVW<Efx?`<K@QT6=8|xsMb0B1sHB4EWdFAm*m&1T-<#!D6a?dd~3EZ>sfzx=nsY457-+^CZ6s{ZyIPQ?;Xbfshf*0JhN-C*>5|h74X%1qb!nJs(L8-6$N6Sg(!=&T)_6iQ{*;Rl;SNR71^>r~zHm9%l-{Wf{5(69VYqAr7WGUn2z!`zmprY3qWNCaAkhC-qAyQn+rArC399I3pciGZ7sJC$c74?a4+)6mVHNo5!g0fs#~(?lk583H?TiepnzUnlg?<TIz2<3_eTJVcM41uW?Eb^7ga=s70Yrc*CKW_^;lzUw#l^J?058@xTrSi6e<oqsEYw2W{Sejx?@^@A8ro`>)uDIKhR<_KC@BZ=7<m;avP+DgbgNGsNL|zFp$n2R!$78(O!)%UyXQ8Z7C6Dyzy4L>)tb3w{X#A({jQDE3|0KUcSN2E6(;YB)6hKPepSOXTQ}PQ`}9OBbNY8?@Rc@eJ}+Dfp~HSC^GcAviK8Dr>v3J1p>np#bKJue$`W6ggInl6Ko6bVW6wK&KW?X*5a*C>Nt4vy!{U!!yS6SJo%8l;@5p5ZZ)v-O`ChW_Wo=;3rk7*xZO5)rUcumk}>zbW-5L(^iBRTFv5F2ZLSjym<2<`Bfcu+NuN^&VE;DhN~#9+eG?oW7Vhxojr2*&!JatuNYDH6t9a~lx(lGv!@%kzwp6Q8A%_YLN>i89(D$K5Q$KsW(PV56c!C_=*|A2`^6pLb|FKNHeerLc*8j^Q&3Q*!w1}4vB3eJ0M@EHR}X*4cND4Fif!Zeeh{<rY?1{$L{~mj&V_6<DYt?~fgLEn6o194lgGwBIhfQ&@s;cl&V58vv&gHt)tw3i9UHRuBCyP>1q+B$3PQ{L6|ELdS!9f_-3<ppc^-L^Y;J9x=O{|Uj(s)TF`~wPF$p4rP>xZ|<Gaf{IcgjsG|YMPb*PF29ZMB<#ePMGHM?z%xh9~ACkZknbi1Zr8I4%Hjnh1SOqM?g{#?8#p0|SQ=g~%QO7u-;UE~mzV(eEEGoYB0nj7VbD-nqzgG3+AFy&uK**U_qw$|3OM>1wY8C1*!YR@t-&cHiWC(qZ9%@Ygg4U=-;`4q4M4^Wk&=X=O0Z~O=*tRvA}1($o97z8$@#<ghD2bV}c0##q4kIx{Ei}u52jASz0a*&0hCV~-{wM8J+yu%@-_&mgFV~0<HJZH;E_)4VLDA?3LUNRLp#zOf!hWw)u9gkd>#byA>bf0-4$RGwDI0K5lu7IZa`-Mp;aOe3oXFjivPtFGbTdhws&={@7?5d*1MMdbVP;Af;Q++|fNJ7CZ#@@USGOm?Q+Gf?9nxtxv%P}M=(lEsRaQ^SrPS16P!+YLM*p%utWb3Lb3{gogv+4?*yd$6=h$VX9C!u06sMQn-jEXH_=<sj4uL@30ea>-blp<kDgl&#|GW_wAVJ_s)ZH+F<$RCD#qN&`>3#l@&8qeKYsfzr{;t0p3RKnSnJyjpbn~`HdtI^n+@WKv%qk4djh4@%c6bUR65)rRYu>q%L$d?#G);J)jHb(bc0Esmwsas-@UScJF9p@nui?@1+ri<55{zuW@F~ISFIIw}-g-&_O0|6uQg5z-3piiP~B3fb)NZis+gIB>{YXDdg-2U~HD-dtM$Q63amSCZD^+Wi1QBkO)h-ZfZCZaCj7Pah0NiyIp#Y+%j-q+y<;6QBM1Q6AHQD$kV<4tOGJ@h!>ctiQX7ggU|q^&*VjfsaH^Bf_;Q-I=yw`I!&rw^dLO!X0D>b%pqdIF;#lbY0+(6hKu+?qD!*cfJ`-arKyEVc_V=|;yVU{^Cocult^;ucu!gs9)1*HpUy8w8}jO2>VZU1?KL5BO;LNY(}5*{y?!<Ll8-vfSNNji*P4xgG-_g8{*Gb9(C@jb+<wu~9?LkYg_V6&I6Jgc5-v*ikc*+@Rk4!}W8!yS8XEPay|g1sXzxw7s`yeptW3e+R1u12BY7s>M+a%+xWKx9T_Zc4yPor!V1#!Xvc}iR1yl^#K{wB9YFn)e1`)M<VH>8CGn&m#3U)vm;mm%okkb6JCF9&!|iVT22+vMj84_NL*$*nd2j8Og%7h{+sGkv7<1JoA3o(meix>Ux+_O`%6_2Z|DsH3+`_?Bvx35BOrqD64}TWIs)1xcVNr!;AixuvdJ0iYiG}Lu7e>fn=D8ft0n|x+90n22S7Kehy=vn=1E{VnskL-t(HE-JLv!)1P8n|PnWoZJ>tVvVquc_MRR)<@IG;mr(xB!poR(ZgLZBrcpcBu`0{f<Y9-IkPHyYSGyQr0RYwxt>PQ-D5_o)bA|R(nliw)p2hGM{FRPOS@2Zl?#1SMGDeU7D&rR*mC8kQE9!GAj;O2Q4;e1sa5HW9xiMC$~M-r4rD@EA1hqY9{L=j_CzXxvV@}7MUFO#u>P+kJ#A5#iR;Bv?@pIBI=tUwZ4&SqMF&oS$U+e9mNx&6xWvv`#TAZ3c2(8)m3y<vvwlTB`oJRCTBAhORJv6n&Y6B!9@C1JjqSWTsrh!ahn$P1J`4(${+x#ww7A-yp<4*>a;bpJ&$()y50&JZJLt1vr%rwq$ZyP#c!ZvfK?^H6WJh1qwHSAuX=E*~z&nJW8fa(a5zMEXInBgYB$;U#x35RgqHzwxKXT#tk__G?w<_p#|g`-sEd?3U^jfF><bE>KSeduz6`=fRMmD!R6bKwVTt>dgkmDx-ELn?!@l?kOryVu&a#Au=GOXM>Os)W*?H;h8nbcTiI%Fv_Z5$W+`4thqonV6dP5lZ@C9n>aLTI9Tzy(98pdK%-=^U=rku$3*gVK4CxFkL>}Bvef3q*{G?}>8ME<BFBWx_K86K6mF=86|vC?KFy)rZo=cgSLJB<Sc`C2=z)vX4tA;>!$joiV7*Uc0gMUPjTCZrpr+csKE5|Do}oH~c{xi1C`rxQK%1X=_#xck&tHf8JgO-L@PhuB?7r;~Iu7Fq_q7`(YM&3Nu4z7eup(hTkIM8L<?bKY0D}=g`$DPb_5C&0X$D9>+zVJzoJi~&zZG9EENJvlz|R9(sb#^WbsD(2)HC`7ToG*8(tB(DF73Y6)?60BPDAh&328v-8D75hI^bOhhRph+C9^Y~varZC0o>Jr*a$~`hpwyRwbYo-K|@k0)B)qVDbsb97lXA;*bhq`|EY8|hg$apcI=gX&i!NTlu>;lJ=3mR!2lZj%oo_O%1Y#`XX?7!i;zJ1IivQ`C`Bg%ZI&%;>d?;q(<F>%ObjU7SXc=&NZ;4kD_fa;l0NOf>x+`wv*`!PJfE#4Ulro6%Lxpyy*v)cRWs4RoQui;3F<#jz|Mo(URhdx7)wt!COP$((_hx*H(665$;xU&f{Q@bxuGLwmMRzZX#5UP288p{wW=@@#e-)sg~Nr3R0;HZ^I>I1=!cLb&aWMpbOMVIt(fP#707E!VKek`%IoO`9TD;;kX|ybTBf_8M0tI^c=Tt4C5Z4`g{GNawF)F*5je!30$Yq8_c?J%EytO;FSR@p?#qVn9sx8+$sV*xGcV$P%>2#!mRXOTB(F!nl8hX~uKur|IH@*@;<<Gd23oYGqAr^wXvjxkff|G_fz#={0xJE}rrbIXL>I-=vN~<0{HZKn)KfYOyI=UH`XdC4ubVbz1cx#;7tY7pme6>@-mHv)d6IQx$Kd)Xxh1f?3|qquC)B-BVS!jH0~scQBXw0{j9lx)cz%-Otioo=5WV>}|I<?pETGN6Z&{f&my&s}QoDbDJQ@yO>}7#!!>?H)xRwNB_F2n-az^CP-8b5`HqFf&D5n7E)Ax34*{TNR8E!4o7#0ODvF(Ow35NJbJ+z}hO!&+kHT+zGxaE%OllV{x2_@LdqpShA#7XG4llu(IIf@aS#~O?uhoVvrLEho2C>p`PxYlEadAWezZCg@}PFeR)bS#lBdu`9Spi8wm;SPAyyG8@CTu&394*5ZBrxzEt2K5r8z~|SZ;4HbEPfMu_c&h?dB9{y#w^#sj_C;=za0H3HhDsx|jGfGOs#y24bv_-N%`w}x2r&J^$tr1r%Sbx%N}L|M%A@9tj=m2;27H;Xfx)<oD|{)>%EbF{SRl{<g<TY}DxY<F*+#7^484-dQCjK_U?RFSs{I47Ed2z?DR7Pg$Gx8@S$2f0>JG3-F~#FNE*Nb?CuTpNQ1?n1b6snN(>6C_AESa|&~W(AmF2CpP8tV;P=orx^*17dCd3QW3p8ymP{7f`4UkP&0OuI<;?nig+hKXnmhD6|2w=@HS@a%ToXf`7FpFx=u~X{fTbc4gf@YO18Xa!)=zj`aaj^rBl}cdo`dMPly@$qlPkTF$-NCECKoFfm%gJ_dc?z(_UE6S2Ta_rfTL+`fGUD|)c~yuN=GGxfJei5WrfLoNdS}b5=WaDjDJni>FbJ|EjhutMB+>$^=C9akWC6%X5;y(aG&Ao?o5UI#Vnx!kCZN{R<(eU3prV2<sb50!UeJMFSy=?YVDk&49mxTPu~A#WXMn--mR5BE213J5k*xA_kIS)t+wwWlB{|$$Vgr%7AM~TSBpOXoq@-Ll+nwPr_^|gknWLRPSwYO%6CZ|Q19q4^N_bxI;Te#Fa(Qu+kOC8GW5Is?pM={CT7;{)2rUA0{B1<>5*_mUZ8Y2|gJMjr<bsJH*I}WgY@z(k@b{!9WNt<K!$)}Ndlezbwi*bUaJURaF1AaH)d;o5D=D%*y*rO={oFXv1HVU5Z3@NLOb<Q#ck14&se0omt3tW`h-vS61Vlzj>IJT>5K12IkN{Uf`ba)VWby#D@P6(ljWWzJ4B74ZlR;ezbM$ODJdYWNGKm7P4M$v&0B*)BAiPF{vd4!Jf#MnFBig`yV2g*M|0W`#DF8+U8`Wu5*q9VBCj>hJJ(XZKA_@m}n(E?Z8vg8h@IaW_&^QlO{)U^WEfgZ9Yy-g=q%a~cRg!<^FLxVJK5z)_f=}4C6`zhX%BPG=O{CZjX>6%Q(G{NPZ6FjwS&Sh=f!aN1Vp_F#!-{;*+8-7KQ#*QvQ3q`<MYZ22wC)X$Ilv+V%@UWp<zsYSxzuIxxPPs<IYf<)Ee>7B>N7*NiKhT-QiuCebiS|p^W0egiDJ*sI;@MXeWH=b9A~nb9$xTeCQf(QrDjYZf;m$se0H?C1~5ZZU)T0sO~SIkoH<Rg-nIr%aF*)g3k5k(h5c=?aXIboqa5jSpP=D(b!{CD=LXwUvuHx3FcaWJFi7^6L>!erJaw1Vn)e{ssA3ncG-4Ok1!f_T#9wV&7j?(1r7$yn#`v)4*+cJu+!=#DFtsnZtln(T6wG(V+3=*`A=D)1fR>Eg@s6jwDvF!v(KDDm)(Q+1imgSyIr%O*%*^}=ND&51D%%?3ztMGiaR!$MtNV|pwaPA6(f0X)-UP`#=FmsxS%Nuvm|Ek>BsLH)K3S#Rw&BO+XZ2Nx2*Z$9z=RNC8uj06cD6L8PDNkVcHr|-DZ0>ErCA$t#6uB9ddWM2=)fncefF{?rY}&DHcT$o*qg|zW^NN|3=~+8a_MPHjq;cqb&qb0CDAL6K~l-&uiiL<8)x;I`Z@=I_3n;tQFqat(bbp=XWg3#RO8F2{gF#K@Q<1F@O3~0tjC=1D&eo@`jl&XRRAq3Bf?_By_<rL`{F&2JcW~W-Q`xLIbW?hEIW8UQ<FqJEtHAQu*h{INT)M;pUu7R<WPKw(eG|)_pxl>9Oy&+Mrf1{UpBPS;eh_H9^H(}O9V%7y=KgTO%}M?2+%+;%Qx7@`qvM+lS>tE&(`3x*1;cVZ3}&jRm4ImSgKjfaQ1Sml@u}~;s*3Ltb#oy)C!&(Y;_&REQUl1TA3o(WnbMuw(n~+$q^|+cxx0Eq_Z_{$<);_i)>buRxo(oQ_O{S*|yM?UN1k_WtCr4okYn8OSua<v>=`I)0Bbe&VSo&kx(7Upd<6P8fFMzl%AfjElkpIDs~4A9Kx5e+-((+tHQbLIu5074wExDNX6FAJdlPIhZPc;%{#<Y5Mg?)ZK5`K8*W(RAKt(}cE>Q3MwPr~<jmS`Mb(7ztF27ErbOuTO{G|n0=;m{tRll$8`#7Ui|=ev4{ZCvZE|<ffEMf*!pKK-JRzJ_hdz9W?U9O+Hw?94z=_iewTOkErX>t_Rs%xVGN!<$(;d;70AEHn)lY&_ip`}Qbg}ZI(%g24H8Cj8gIaj_V~nA%3q~dZeL-DQ>rvlOHYGf~bt4DYXQwEl)&kv4+%*yjhQK<m9MumG+AXV~kbtv{!B75e6e;r>I^Qg|N8Bdi9C>hz^VQ6It87=Tl&X3)jNk(Qg^vL%m^)P(n_&n&SdN*oGbk9SOKuiXPKxI;zKyY}3zrn&MWUm2M8E&Rv0e<RX0dP<q_@PU=s_!zvb%GC-TiHNs2=ZGk&VEpS3HOsB#SSgtOUe10G{VsyZv_;3inOx@jk-xAaLg7TKfnu<Z2_B01EB3L?eg@hC=fbJo06Qn=$;=ZTF4~TC^B8I&Wz?%0usS-ME>3&4%3JBkWwa`NG62ah9)a1&b4gw+G&dCyf|EFCpV&<tEGPVzi+xGifW>LJZ4)k|n6@Fo>=jH;V&~4V~l+%*J;jpbF+~kObzOoS|3>Y&KVRhVF({7|inu2DPJn?bUXuE0t@WeG|i$q`n|Cp5efWoB8$AOx12MhVv9V?SlSx4H*gk%!2xehhac{zr<iaRtz!utw>~7EG9|x3b&JbstC^3TGM*2Hw}_Gp<T%yX-Zd#E9LOp5~(28Y#B_duCO$0{Fo5slxwDJk@tJOkfXrb<%6PEx!%oh#d0i^3KME*dxm14@&*<>R9Ej0{Xg)<xaY<`GbR=LH{tQqXjNJN`uK!(+xz4X1u)8Pas6K`hpYN<A-nk7|2u|pO^f3lR6rQABEygPcZ}Yg1%`z^4EV1HmN7&IuY~?xZB=7kXIR@sbr`vh;eM!6kaKJ<%P0~aqu8TRhek+Io?)OTdA=a~)tId{0UD>HY)5Epvl|UfEevGH-ohIFy*7_d2ydZeR5QaT(OfL<AY<%p-8^wPu((nVY%uICnuR|E86*GXkg*-VbbVDefN#l-OJ;ynf@@I@42D}Qwny3PNOIf1!kmUnh-|Jd@#FjE*_jt5a7iIj&1q#!f)K!3>AmcY>N(LQ9mq7+rlOT_+E5ph&dIpY#`a}k>j^{{AuX6xm^C66z;C&5?|vXmD=?%0Z)DK;T`yS4Xm60_bdz>9Gp<`v)62o^A0rLh$5UjfBh*{!JnImavjA43i<fBOi3XOqMo8e)4YlcO+S2~D^)a~g^oOKv>Z1X!q1#C2$>1a3?jslL|19j{H)z@%nt7Nrn!5x2QDbKjk{+WaOvD<a=A!Ug+@p5IL2=!!#JmCrCaC|Yr*uh!Ok)!GF-D7}p?OjK&jyr{>cTZfaV~jwmaNJKG$G%8edFa%DnbJO)#!S|JeklLrE3wrB6sHy54Q_X<TBzo)1x9)`9l(40lwxnDrLQxNZGD$KhVc2RT}GbKhB?2=a#kLeV95*4A<th;NgrldpG_92vT6P2nkeGc^C6Y=a_N{fr278J1dD527Ei(ND8%cn8KdC`N4vS6rq9L6mYT9-fSpdQM+m90L(e&jRFMs07j#CHW0JY0RVvX5l9g6j#La->E3PpIY2r}-^nzh;j`;jq;OSLb%x$eHrab`d52sr6+Hj|0B{^;0BZng0JHIJNgL(f^Nd7Fx^Zniy}VjPu9Q7HsYqECwVP5il+70*jTb*9Hx|Rk)kktb#ivpamEx%Lcb#sQQRCV93KQmfdJdy`nngZknWuX8IUk+t2%ERGnaC0Hzfd(@e8zIhE&egKWm_eu_Sp>!CJS3)S$2#FZahCHmY!`rfpso-#m{5yQec%@+AvztHYNXKpodC!y`Bd{Sg`nn9h*<9!M=Uv>_n|Y#UOf^ImWZ*`e<msrjiQ<U3DH3BbL?o{0c+BR*7Yp+1rfRngR)za;rH_VDQ#lcdpatNa)tiIq~G`8)FpbyWQ&TbZoU(XowKSN4Z@t$8bGINwG?9-g0k~z(9ck1OO<Y6hU1O0+9|vpgsV3GUqH;{J=WRMFX=2YITD4^kg3!|Bwk|MR%kSj3omfy>d?ag}<$9$5ql4sA4PU@DR@Kwp~s-a+u9aGwvI{#ISC+voK<ikhLvhK;)(ZNy+xotz#XWN;O!VwG!7UQh4DNuW_qJKzgq%*A@bT?xK*!V{i4#CrPTEFY#@y9RveSZvl(!sKlGr8bJYL000aOhs2~J+H5%30mP8p2h@NI77LVwcDNByLfQZ$0|Nj8001Ho07DnDv?}f8TslCVwpEotQev%VWH;!IB=z`d-+%RPdsY$Ne!*l@)&T^XARBWmEOBT2)#X9Q8m*5Nef-Efc9JJk%3t~bIqjohpD7ppoK(0LqG;C2d_wC*C+p}zM1laXnP<}FDN+PRnQ#N5iVJ2*9=u7-tT%W_O*_X_zqWM~VCe2ug7IH~LlegFpmXh4CO(Qt!)<8uL=_V=ujO(C;J-J9q%PPO{-u>O=W6La&(Fkl6qG9BMy&OU#0yht3?*>uz)vZ*4A0jZ5GHt?Gbof0yaF`xMA|P~2u@YZWtFqn@dKHPc;hqzPfPR(oyC6h2&1@MIROYneVhU#XfX}Y$Pe<+{0*~Cxa+x*)(|4Mn5)?*=vFXDCw#DzW@Tw<lGG2yE{lI-@OgLkCtIo@8P@l6#JzWLL5U1g{WRNVssqi18itArf<OWHIV6Rf`l>XrMYtsM<xgVs`5n%BhxVPKh(Po2lPweGi%xfb`trI;?X`0M%8h}TXAf1u%!a;I+(h>DyZKV*5dQ=XgN7zHWc^~5&rA&sQ(nv*c0dw6+?b`x{zpq_*DsyhzF#G26qnD(q)IMX^aaUcq1pq(_w|l}`g4Hu8=PdnR*`<DYl=7!BJ2OW>=9PJQ<{M`e)hu(DBX#8ak#UeVp)(m0>xPtPHs-z^HNsaQ&Pfik1?c1x0A!7x|hsondNEw5@uD6riU`ZD%NJNO5XT3e#7~-+v!4LzE2^x=pws~D5TXuRPQqEN$|{t7~m{LQtjBjEoE1m;4_$HQ@KE4C)7n*Ipw2o!HW>C+yoeZiDe8KnXJL;NNbnm@(XA^rmZz8lhWzI`^((|48tcrA7a?Zye2h!KejwNUhTM1BVWS9$!g-@dAHp46fQEV*FwJUiN{fhgd(%hB2d6=teoAHm}=LP#K^*87Ob};uvs$-M~Lu1YM27gp}mSrhklVH7K&;xiN;iV(PchpNKTkpu$UD97Z{d@gSF?;R|2d7n8NwyT=M4HxvOm20&znP6U&W4JQGD_km7Z9m=t^-J9H*WqOu4qcv7nfj5SyC@r9kvStOZ};D;D387uuS)jb!mI;kANYxV?|w{otCj}+a!<Bt)o7PTb7ss`9rPOB7s5Vacf4X>h2e=MubQT_7#uSsvuJh-qFKs76028%6e2b#x)K|B)&(xF=xFe&PCj6ZF+dG`URJ76l@B-sQ2XYck1)aQqyht!T=``^^lYKY+m3)@u!TeZ!o$)U5Xt?5`zzy-qfqUtZFoymfr1MVT?<9Qx=Oib0zTPbB?73fFi0^)BO>)N%5vwKz<hm88?%dqWig=Ud64>9`$St1cz(tTjYq7};2+X5y6ej_wQu^D^u{1GB{0Nsrk{Y&$vE^OmW$>Q;A128;Mx(|+gR@$}FJMUk%@~d~6AX7aaEhLQ)Cyh*{`P5Ovj78R@%Te1Hz$7)=<t+cU8Ss#lli!ioT-REqGzP;QL!^kzLN-dbbbXJv$h}RNyKG4DGeqwqiE`^1OWnC!_7w?aA)b=3eH>(F$8h*dQODi{pkM48Fwsck?HnP&g^V<S7Wa%e8X&dmo6$B9V)ss?%p*BePH=ffP3mCDWMz~B3Im1C_JH1Pk)-Jc`xqV(Z5Zf4GyNFX8Y^X96NUDrnd*r@+>2wWx!ib)D_Ex#o`UO(0iF_RV&}8v{`CqsVA{bF1Eio1_{q*=LwcN|YCmaK7ZCOh#|yhLTDCtZvzt8UTJ}Jb{~Xy%l@fYyn7|w+eYr1IaJarZ-g}be5Q*~<y2zJ%3uxr<Q5$QVtpp#&z!(_h2sMp4oi|h|y<i1zJk%+UubDG;>UdrbXuci^M35>;a?uY;+0&&Kqf{E14bl+;#ohMq_wlQ@oBwqRBa2qLvp{f8mKHezJ!+0hsO_Q!Tbc708RvG@{@|@l^xm<!O|qEz3~8bjV70ZtTGCyIXE`4>w9|EPOZ5dG2#&eZAPg6#jZQ)o;bN3#;Y){N=2+T#C4i+Y*|>bIqZ;^+a`lFdpIyDg{dl{<(5kKpS8a~Nr{6boPVo>AoT^N1cDy6BcS}iije-l$k6v~O=O@so+It8YI^Ii9`Wy*d3#A-$FUbQo=Lcgm=l{7fKN7s>J!>5d<@S<8=4j0&|H<54o~<&u)I$k#sW{KL)<2;XRzN<K3v^g7YbCj!)ZTW>CDJS+5VcXNbFN(O(FewWb)67z+S$A+)p8YHf0CVcB8y=svV5dG)O1+v=e-b+;V=a9HIlmZB+A#IOxc$?849H2?2p2`1J=oCo24Y>8__5~WfFAhHqqDftY|)rO}!iLD!x(MFj`{ZbM|1~V7ahIx+2hxpH168g=<kY2@~BrSR8B9#&$O7_RT&4)mpd|^~4}$C4d}5XbMEKQ2+NDbNRJX#c4vq6P9{pW@p|mROlT-!7Yh0i9wH<Il{Jh(ny`iLi*)DaST~uox?MSrKnKIB4Qs#iYIOeTY2Azr3sZXdg4LS7vc0R$Xc@s0(Qq_!Hk$BodaBp>pUB#UNzlM4ef|8<yRi>jafjut1@sUxK%uX94+?zM>|2g@)R}tBK<A;L}jL+$utWp3bUyQ(m-m8a$G{kPDZnPtCpTw;Q%1)n-VvM(SoL$#8(gv1wdGJ5zPZzV|zwBdo@fSYPc8jybS$`G~B+2w5t4xwrV@NMTI<BtsI53Ad@PRV)bIU;nhGi^cvBwjZh!x=YS`ON)mfRe%)0(yv7;*9<l3h*gM4&j`sD?+KQqc=Dhh7Co<#;ShsXY;l`Sv1fz8d<m@3i>MsP@%e2QL!Ch<31v$;g^2b|0zR1FEqclpt+c7^K$y97rgWaSRJ0M<MZ%SIPbpDN|tl+@Tz~U%w0qq-lyym|mqEooqXTF~pzcUw;7~+x1HuWA>b*Pyl5X?XM<VQQUp3H(fOv@+~Tp2(aFCl@>Q_<eJACFgt)*qm~suG-b`Q@In?iiOjR>sztoAE12(DF&M?_%i%wfSSl`&)NPBjKkgK>p7!r>YQ<to;3KZz-7rd3-vSd+Mx=8K&4uCEDi^3EupM!h#86Q@bYNkev=Nfg#>^%OnD3b){K1CWfF)yElgcQXXLrsPy05I^@aKO#~~!oEW+}@jmwp1-O&KKnuXW`3wRc`m+28#VIZ}`>x8LuYrM#*ChsnY8^2NhF2S-0$U}|M%3cxyMJ|1WgqVbjOBZ^1@kn%Xi6fAHm{WkmkmY5GmF0O>GN9pe2q(Lr&k2)?SfdVYmkgk6^?jX=Hn)U69;-Oz+*a>pkSX_c?9)4Y^fYFG?L1^P;T^pRh9!y%iloz$N{32LM=tYzl&@a=}~=k=h>CEDDTwP8m{GHrjwO|8_alb>SNtVlCF?L$Ca!7<{JSVtS1>K&^c)jp&%)7zww_WC8neDJ%vp4{t@aCSZw3xJ)CRuJ6NTy|G(t1d}_K@A?3I|MsZB}oyfEEgoNHMh=wDHK5;m=>%YvSe8;m|Zn%4571AO*%14D5ub<MWic+o0A|hTpepRAGvWnc3nFFE^1zK)|;7*KQCMu#;>`)jA0CKR30DB&6?!j`!CN7r_K)Yi2ZgyH0D7exjy&c7cAJ|*E5>5@iNB*<CUwr>t*f}Q@_kemo#0&EI#%sY_hx(xhzyP_i4XEAFm%ToM7a<6bMX72bH(sQ}%q{51wvsZPQ=*QhR?N2cMUGUd=u(B+H4~&9u*t86nLIU9xao-Yitc4jVpR!U5jAAB=M`nEt*hek*AVTe`fVZ#lPuc%g+K+CH#sM{Nu3+kjNv|LE62=WG$|oy_3ERpS&VPVu2mZ$9Ju}g^*oOzWnKQv7$$x51tB|oD9^d>Kv%>z55+A%3gVmyV3fxvw2sQsEziF}!y3YGvQV-5;_C$LbFEVmiPPT?U>`3u0XTCaMFvO9u+xz_Xg}f;zfD5`Ob+J62Qx@0aYh_;L9>P0i@pyx4Au&n0nz>&%R=SpRy9D9-Q@1-)1tnqZj)*_fGRkKNNwcd{Werxl1(1mjf0Abda?_aK;#*j7yb_Va!Sb)%sUgF{W`tGbz?NA4+(W`$b|VDg{?V{e#1Ahc6Z<Ghej0yQ>y|5pjT_^hArdW?}=KW6hDiId;yY+`{^ESmP8<-g*PQt>D^9*mP@aKuOXc&5K5z-^#df8VSFTaENZC<n#81bKQrA*&QHkcj7~XHCm_jjF%7+VXpSzfAuux>#FjP{;4eb=vWQ*?<#Ox6Fmiul-x@cA=;xODzz13%>1xKCxDVPjJ`PJN6`1SAtA6HJxV3lS%Q*YQc-KKAI@VM3_%l(#d4*j*wJy$DUA=}mcb^0Nvm16k1ybgtubSM`&LoMQdH9J{bPsACTP(Q9K?D@a0Gg#!WHSlTsU*a`QEiOn3&a-@k;ez`uT~W?y+DAFEwcrdNM~XX+DdR>!nbnG1!Orle~tfol?~Ge1{Me@L_Y9)7A|EWT|o<4&&{g@mzklBu-l3035#i_Wa-XY7bsr1)KVo3t1B)MZkSl;Rat|ZXpNE7q||LDSaM*+;WjqlfH;@M#2rObYj8oZ_`Dg<R&XG;TpOVQ+~3Nq)SS$}FiCpCyn{P9ay7wj+@ypMUD{L1nQa7d{m>qlak}q_*f^QHNy30-H-b~w!#XksNA`)Bw7m|n<cTTkAXS_)uqEWU$o3eWgj?3Ebn!sAXD)!f+%~a8oC-77jb9$tj@w0U>yQpMQ8O+90KafdU@p>(=$cI5l_UYd$=;MxWULy@twR&yCon)fWw&~YPlQjiX9(4=g6-bDacFO|?!$#=-Lf!*_a=U3IX9=IRu_H4<q&CEl-H3uIb4?nJc3z27uMu=wKk6e(2z*P&#Mada-vLt4kAo9v-1y|`ch7W+ytG903;HcB)6M;SkOO`=Y;$q#;IfOPJ(&Eoxp24-|DfQH3=4ZP#wovuZHAw-sVN+#^EBCn&llg%SIV{<~zY>$xw+Qp}Pq#brzsIY(86Sp#W71c%9I`=hPNU`8`z>`Wd$`FU`$=;3ti!tgVfBqh0qV*o!gIuEepFyN5toIequkiSU}|18>QB7sRp1?^F#BUdCz{f8@PncZXMB7qJjgR=<$Kj^sZ%o!>_zqFot9nCD7db)jkr)rkF>S`zz(s)Bk;i<j<6hr+DO6tVn=3<0^snMV4l+RbK6xP!ySidAR`*Xm%*yJINTY>bpmtvY!FSUae{4`{OQMy3JE<Gf?%MzS0Yn0tr=DPZL~%RM+E{y@s`1!>(PXk5_E3kdRz6R28G7Cx4lzY7}vbZtp62sY$=?o<l#`@!g?DE%CZC_8^cV6)}0$N!@0wj=qMN9>!H+!aar_>QmDiDuzu3g6G<pb21zt@PshvqQwz9E;gv4xMY0lSOezPy!u$u%+y}onZ>RmF)=e2!E3$Js}LzS~ds33Zfs1+J<hqb%u=WhctEj2nv&`CWXpa6Y^>V&|>8o<2sE!`J~}QA-Xc`=5#x>H^SfB#M&p<>H8F6%8%9vs8`I2PAu#4Q=lUhBqY%#NOwN*ipr3NX}iUX#3w6w44#A<K$gr!%Ul#exRCMW7vSKCw_3fH9>S;UcN1uB4;sYs&LuFKGCv>oHQ{Rl+VP&O^DT{tNkmicrPSQXB$P^Z2~tL;zAj^0W<3l_`DUDyaO~@{3nuul0_Y9k)z}&S#!M^YT`>To5-aoDv96I%K#T1`a#_l|W1XBPFkbH(e8`FnkY6~M9zTE)vuH?lTTw%d(^HaoB~-w}Z~iA^BvZjO!omftBU`jacH6OWzaYja+qOq8V&>l?siH2~6>=d3KL`*clvB4=4nUyHUFf9Q`l6|@w==i}V~(>O3i%Xr`_og+lud-DTw?2OUa8EQ^G}89x0WhW(PxflmsE*Xf^^CFB0|das6KPB)*+1do1axNO<V%3q=(E4WB)|VY|e^dQTQ)57*C5+@m^f9=`+WSgpl_PmPebBgsWW?%qiAuDfYrE1UVMKf}D0@ZiY!wNI*oQ&VzX{1iXq&3ZCot=@RTCYqMr`Y2W`pfpg380Lp`_k;wl|_IZfHBMDQp-@+@hvsc!ziDw?=0-;a4B5hk8lrlUZT@1%KTR1_PBz&|sDE{%M%VXZGxMl2vGwCkpVySq4#&A|W#oH?(3&&uwQ=@IYq;|a1P1}OsT76)dq1a$S53j(bHfT}R%Zvrv0AHmDaCs^R_i#`aH{P$rK*dvV)DP2d*<Ie`mKdIATNYM{Iw|eOacxs_(W{T?q5Sb-BWkAoS(i8?1en1eKBkXesiY?yYI^yJte>9*Jc~r)2r?cOtG0w#)9c!U4t~;;``YrF&wlr~f5iH&(p1Yx!4Q~ov@GEWXD38^_PPBjh9Pzn0QDo9H0SF~57;B5kq58u4Y{>U3O1#t>So?xwLsnHN0-xJ|CVnhm)+r|-*OGt)?Oz?fQlPMuW~h;eRXdOh4#w4uO(ryG}mw619!w^?1fBzS98h*B+y1b2Vg0J!IzQ6u;BE)0Dqd%k4-V%!sOW5AfRlpt`-}&=_2P}lzQ6?5AwQbkP+4XoA=C#6mEZ!2PlBOoZa;E{EbCanp5xG0&MH!&@VLLU5VcuIe?PiZqlqBJu4>4wX8ucG1AW|=9f~wr6@c3Q9>_3=hzN4=z$#li?<8_rH*S+JJcXW1WxpnPDj|a+DA}A`AADJj)Vtf@u3-W$}>8^6>F1q%j9)U_0>^tqY%oS)iC5GD7F8M&!M>GqjsW!)_(3mCYO@zKv@Uw@`h(JgVpx}fw}{GG8K1s;#ulFk`!TvwULddnteKIpwaV!j)bp{az$;(E8HI7;~@M{4bNK7h6Ixw6Y5`GpfU~i8ZMIj$NoKci(#SEQE`yqwci4?jU&{zm8>QL(ad~=ZRkj`@YdwYJ2Kxj(&WL*AvCThqg=y0A;6rNF=XYxT>nk_gQ~<2cJ^~lZBrULZ+=nIR@^iX6zlwBtJM7Gc~96rWIl1vJ%;_&?s#h=W|nF3?97H!@mMWA#zcLahv)aB_jH#W4dtciX{ydit1)eukCD?tYC=vGEt{h-lCPgN`Gk6Fr6fb+-wLVe#tKQm_so4O@Uj2UB8($%3H&cL+?^Q8g1|ulS@Zu;6x`dIm`^Qz!mY860KRc5MzknuT{_RvlDws^1hJ-hqcH9{L9W@|A)rtUL4OvtBAa*v&4+l~V!63?XXWuUxJ`d#k~4fx&8f1w!fo-~HVqw)c!(V*(a7d2M^v{p#Eu>2tki##TCuIpqV~EMSh>6U)6r-P^s5G|^%DHD^&(<Ggj#iJV`T@#ME%I<CYfQK;(c2P<?|V?Vo0*VSWM}#m-H~<#>^%kI8LkJ%N;2Z2Yc8kh@k8wpP=G;;%-6(p58G{$onvL4n~R|_aw!(LA6Ijl6p3tUqFItEcJ#S24<AXz4R7;t_SaKp#X8>s6D~q5V5J%0JLK?smVJ~%D#b&Bj5a{oh24G224$T7<W12N~=83jU$o8(c4d3>2-oU#%DYvAX}to-rFO|?&tw7C4e}JP+In22jf^)1mkA*<f!d`x1~ko&f>iJGN=4%V(-Jvr71?^Vwj4Z8DJ`W8`l1)@xaws8%ZJs=nkhu2q8heWk&V2bx?Zxi~~NxJeUoPFL{?SIfoj0VIp$&J$A*#9|$!RAzo4j1QcgH9kJZ4yjM~tjloUact8|<#be~$g@;HYTR{`u^(OgE-HEY8xff0}WPUMe69IzIPR6`dB8Bg{7#jbJO!veY4}%^boRVC4pTHZi-z9%a_uPH(Kr?-q0|a&3Vw)_%ck@#2He~Dz_4sk#A$9*<i>O5jHC79#{o1b)q~d_jl7?Y#4$EbhlvAB`3nX7IGROk9p$N!yg{w-ct0E0ZF<#xRM8^hG7k*P9f)F_yjo|ZkB#ejye(PSU{t>`BQFG;#znPWkL4KKqhPzypst9UHMH!~E9|;YDWG73v??k9&5m&xvN6-ur7(?4mgD9L8q1Xt|hHWT>FFvN65h-C_FN%+4BYOAkH8LvTlcKGgx}JSvSj{I)pMD%&)OL_*fTe3l3H>1e2S0K$^b}*nNdnWvQFMY+{nA17T*r-UR)=B3YLtA~!PMNZXw+voqb^$!q!lowAWI_WzHkU8siE>5(Ab(oB8B#};lF+*E0z=o9LDGWNevcA53@yVVI%X)L#==~{TH?L|I%5ylF$FwuDKiyJZScj!7HnTT^a5>>qMyn8uD>ay6=9nAduFmTDBfGH?)lTGR6{x&-$5N`jT2Cwr6s!@kh%%Nsv0<)c^wjQukOHajHVO%EfoYXY&8)1v^tjI`K00Ta=U_BXu5m|6okd?3SLQAH#J1jKbB#OjD@EY{o-InS>m}*Rfd3wj_H~k5468spl~}w`ijnk(MjWP=&p@(9Z_#RKnp;vggcF%ssQT7<-E|erZ`|hEkC7>L!6T-p8HCD^1)-mBr{<A{EoZd`BStoYrm+IWu8}woY!6#3=$#CSjgdN@6T;?#yt+bZE%3!u*)l+jE5d?_rM!(hr9jO2WbYH1c3<HKIAf3jsb&<!D}Yub`>T>p|V}X2M2%0hRw|K|PV72+m;&D{&LoCvNj^GqyO;V96(9xtE5e$(xCpeXY@s&Eav>En^vCyL<O`8IMn?<i4@JC|QiGSQ=W)>hw0dpQNf3&<CF-=RNKk{95L-8k5E?fKuNpEKcf(s|y@NTK!Y%+aqQZ2(I3W7I_oBUFx31A<Elp2Nz?UXL4Cm+xvqF(+WmQwuyy3uxq3v@=*S$9vOHIqXNsKaRaezoR)tj;ChyTB0CqDV5)D_>@BJ+E=>FIuz_XbdML~qLwX7|UDE4%itAehG@S(abMi!TwJE|@VC0GK5iMW6nDWpW%Dh(1wBqmP+`5+z;JpAHrI$KN$kXwqkXN0sc{SlZ(Qrt^i8RLxwc7^LV8Vq#x>L}K^`PCml8^JQ(PBpk%PjQzfq`-jN75q@%&{%3XCl$8w+P>rLv189nU)E)n;5ZFtDp9lowx#h))L<eV645(YKH!)wn(yd0)(JbCcp!2B_vG~luR&SM&el)47abq%n;*S^tb&OU}gwbUt6ND!A^B_&9<PFIT+Ef=MyDeR0$fDx2J)b?#FHMOxk+Q?#+c+HUUw~!w;?Hf%)OOC<C>C+OLtLONiXFHysL1HsyVZ26plpY?#5(&*rSi{B;#JJ}UsDh3{t?*)t-*!A4ToItNg*zmgPShm*hR$U}*<FKUK)pq!Yj+rgGM^%MijO4OLFFhs%0y?sHr!iP4bDuwONn5@4^$1D-Cc&(DJ&@~l_QbcI^{iR3TY%1^r>jnHA#k+(ju0bW?z;!8)fjb~xjE!^sJEursj#&3lHgg}?%7<q7u$5Ak4Nt!L#ts{95`cskFzb14=r4sE$c$a59qO<43gM!{16!g&BU7Kiu~HA@W_DC8=8Zb#Py@0LAW1%U((85y2d3?FtGF1qda()Fjhuut4_T{V_G37cy2dc8Q9^e^7<b>(vgz0@_SmCK5^O(ugqF?*Jw!B$OZJb`Tq$9xR$&&~A8$Bth8j&+UErzJ)c?RHMT`akb}yAMAaiwq*j4#q3B?g*#<Z1Rd3yUvQA|tB8w+menG6cGI$M)cO3Ck!z%vL6Kx`G7hyaTKhyYIUwYf{O(iN;}BAC9|ER$5F9x9cBKm`d9IB;nOtF_*%Y9-p5t=Bu`<lG{MH!?clST)@*rfI5-H+{Ikd(04%bm`c7AQG(G9OIs0+K8>U1?H+0CDR;x#aG3CY!8-cw6zSzGfX4EnY}A+QC2QJ!Kg+n%`lb$xwT$eGbGr4gj9)n*BiIJ<)l~7j{9Vq<<FUuWvR2pfsdm%j;=ec-?%<ZxL*xxwYFdC7_JlaGqU<{txZmGNn9)O<-m*nyGLJrBfq2M<xG(+E+&#?nqzZZ9#7Yvo|{jF^_+~0t(H|=NH-rz+7L55(sz8hbExn}2nP!r2Du@wi=4L>`_KJo1UL^6(BXJh=HP4?1P>G0Z!I;eW2@Dn;{2MTn*L@@qV!C2^R2sb=?~_{queKdvtcw=e|`tat2!6;p*StWaGZ1OnA8HlN3f~4^1QAO6h7El%J1KF^6WZpn^*&WW3KD2>1gaMZZwWY0un`^y2v0&Q7saQEUr+zRIX9zCHQ6h_j6WNsQW*IgmcN(#yChL51TnDs$tiE|GmVnf*jg}raPUyuc5o{tN&?s7$N>R&afG%{^ZQ`-Q5se$+?2|Iwys32m}W#yJZ4dr9WE)0YoCIH8|a~oo3v<dJy=Q$P?K+KQrlXRp{8H@%{=uq?%AAFz;7?`nviMrA=}FKP!B@JAv6z;w<Rzs?R;AZF~ib?5MPQS8oJ!FaQ`FAdpEU@`yyD#yAX#e&m41krSc_nMBQiffO5IBm)Tq#y~J20s}zUfB?ZSj0yFyzO95{-J4qg!?)j~$r{ep;R6A6!Iw31jsav0K$5o0KVUTV8Z$5r?J#pbV^zjF$)=?GMa(kb?T2k&ALr}@1dEqZPnl{W5Y~+OmG~;+9%f$Eh9HTyLx;&CQ6Fa^0*}I+wpm&*(7>_i0(-3HC`kGXVA(|8SmgiD;u?sEOD}wrAQVc}3;?C)nsY!Lxz}R-eO&(a$;Kh=+@qupPyhC<h_f^Uy9#x@g~nnlT@M+fQn8MF3^=|WnGR{Xs)sRwO(_9U0?arJ2T_=8OtS;bIyYr6=_)aranqB`IbTNWj<D;32KF>p<>f#VCyGJTYc8Ufs0%Vxh!dB+IC|4b#R^Kg$lePq>b?w-ZruYy6`U~<l&~~DxZ4!lAsH!n`0M0S7q|0gF1y^Ma7dRaWttR?=PU=B+#MkP8K<W|qufC`O4y1_RH0-#&B*PZE$j@qnow<%6b4(po{mbrXwEzdg#eV;uC_Oa-wgUyK|9gT_%o<d5j1g%2K6kGbC!03UFJrqIhwSiJ`JV^qtrG@ghyes0f)QnV6n}A?ZTI|NQVc@Fox#|gx-ypU8A4lv>%&I6Nkl^Q$W=<J3^++SHQ4B%l9Quq5pt{IQerS1~DT7SIec%Nst-@6GMxpWnu%_cNJb!)T{EoSiWz{mM{)FvcZcAd_xrrCrf!>VCS3UYbh97rmp)g6Zr!i&PNoGyWThx9pgbU7Nbk-U2L<k0$_|J<J7^#qCrS|@F>+Dtu&W8JvhPPw?cB{-liwl5?ji@OBtWO0j;bV4T%4R^0FJ!e?hy_OyI{c*;`~T0ittSjv9-|B3CJzY><Px<>^PstV(+OTQ8lSWpaQq{u5!?%=T<%%-L8=(eP`Lf_=q9sYR!89FnpST6o@*jOgg3h~@>KkMqPv9vaZ1e%{Gzzuiqyp=0TwV*9B_?b6?&0Pp{DnZTHt;hlG}{duOyI@2&8oBm2_4+@V!U0I5iP{%@`?qfj@Bw%Gyoh2cWutITJbTV10PW&OZoat7F=ww0kcGsFBKe(hgWq`uiv@fdPV<I<`$-Hzc#FF6F_1;#r<L2DK6GCiIa7)W=w-a+W=qip6EnVdVqLeg^egeSl6E=^-A?Qc)8kUy{)imEOM@H?x{lKMIvN*_#vH9N$WuL{bwh+8osAxf2jn&CqEyJ?CWy`N1=f0)A5S^XRj&mT8DFrSLzqa*E;lG*-vAnUG`Uf!v^_e>*<xaJzBi{Rsl)XlTT!;5D*Y+h-jEq1-^_M)`JT)%3n`eQZ80cB%r>ZvU?Pvt#?vIfWu5Zol0sJKlY_}L>iHutZ5~32kxV>$XI4hDZ3md(D(LuC$3d&RQW)Zd+J|#Q_mXvn|(Z{Cj<E~j!iZQks0k@pfUtyrg^4RWh$ve_knT;K`XPY;LDYPuAVMEvpb<Wj*j#d?QHk>S6*-!>h$`x_|!q%fhq(>d3m`<I1Na-~<Kw~T;J&2!kn{VE8VTPft`NiPm!;XP!Asb>i-A}lQ7hm%u|CLj=8<yr$Pg*0d3RZ}3X{fZxx&-CBO);V1VQ`ePKoEfa=~_^VsoC_p+Wh5;l~)UlT}i-etYJ2s;)C!c=vLrMT1}C8tB6?xd{lcWq_t192wwx-HqIsNO3<v4WZp>>dK7eJKPJxNs%oZdJGHmRP;k;yd4;UyK2IsG*v}mR$r)BDctA8Yv%ranAwORp*E90F(h`Zmb>5h7=j)@9Wp=pbtjW=ch;N=6pZJ-Tb&6JYac`iKaa*+27Iv|pBANftk>2yA)|(|gQaODP92LQd52H<Sm2Gin1lIqeeoN!fgJ*$Q|2Q)}1GQQCKPp~V0_HEQ2Fzs;NUJhzb!-V6SFdhpo{+DUU$n8p%T+7rW2pobz@6AlpI%(7qF?Yb*%u*QyNNaAo%xv_N4Xky&w?cI(Y+X;#g12n;Jsv-QOyM_oGBoUVedV~;;y#GIq;8{>N_nXQH>ZH1bzaj&k!c!i8OOyfa^DTk=(RUS1TMP{mpJp172iDGyn@<|HCe#Or&k78nI}A6c?H?cc!QiISoi32Jc(ThSyEQ<&19JFjYRCc~D_cVMGVU;g||9p~59mAC%8sAf)F8Ixk5G#iTQK0uWM<mWLVojS!q+Yr>3%<<QRWWj~jF_QxN5YjVf#Ix`m2yrV{)zf24Y`}3th-QDQPMH@yLLC{$~%q;IRDW6El0`X37|8=1wC7Y0!HeUKbv%J@r`8@7}nln#e3MOS?cdQ|1mEUWf7QY}Z7nlhB!J?wD|10A(D)@Rti}-&Odcu7Q;(Gx(Ohd+y%bGJcQLMM$*t0eP;K%#7KR}|){D6P43xh{xSEe{xZj0sAsksE@_|C8RQ#@7Cr<3s>vuGJL8S+lHf3Y5S>8KK4j&kmj(=@bP&*wiB(Q#l>BR8FOu=j`dhd{^}#244IMa|6_;-$_?e|LWvu(Rpcn>Qn?=XszWkE8@jBJIZep^wegZ-o(jYvJ>-8GDQCAiT2O-(A=e^j-RrE5*crQT62QtJ5VXP18S5M8mO6rmo`=>?wf#G0;Vau1|&zW`JxWjHWDT3Hr272zmrCt3gYtCSp#g-`}5%A;q&byip@3_UI_+G=I|$e0WU^AxnV4u3l?ed_z?ZY!h<3!D46;eexZ@60Rmy5&+uVO>aj>7`TY}hG`WO0E9o`Z3t8M1|6$<`=MKV09kW_Eyw&y*}WFj1_O&{BlmHhY$Sl!ABQFw!{FMN=8vhSdcM?ZM5pSY1|9>)jE}i`v?)#K-qu=sY^_x2a77pUYYYLVjes5yLo;V<9qd&!U_x{SflD|RDzCAOaV&5?w~Ky?t04GStoACK%OTa~cvY}MOXKRv*=i{=Vlspey2!*7nmij_V{WCs6H4y-CsQ#WEa8J_gE;0xIeeqYVdE_&SP?c%$pD2zj&UR0Bb{f-9`KN*dEl)vAg(*|RwMrmjTh|Qp{^%Bg8d`c=dlK9rw9~I*MwgDh&6aZY<5M@^W={KYA|ooQtVS1>lQUp?fJA>RvBF4&dom7X4=)iI&sM)O^tT$CsX0-VBa}V17H<BSMrldZC*5{-%5mq`S^Z3#d>siTdBLiHbaW5<A&N70=?G|0qC!2!MK1&l4Uj;RS88@w~#av`hVnD^~-xL#186Dr^`OhB0k2!SP7><KrM~1nM|cHGTUmCcv>Zm`5g)=_uC5+ecuM!+3oGiOk?AmKnz03n82vHqP@{^nz)1C-}oOc-R3<RwkR6ss3+{T{5-@PPzH=4%;B%Al9Q|-!_rVPvh_C#h6TLSb3Zc#9X(bPp2-&wvS=+XapBXQ04zm~s!Hw7RS$6o=_J7lzU|a(JqT$ryarfuHxNfZ_Ja-5(f?xIL%NUeQ|DUMh6n|J0l##WpWcMQaot2oDS{_AB>9Vxh52=wYVBl8_hH<s1oMDnV}MUhqWvPLOqM*6x1AyUab(SxR=b1ToJ2gcZR6BLj@Tp$!}f>q1w|{XPqRYN(`43i;2j76#}k&7ftor?wYsOtr$J^dzMaT>r&130CgaeZ?!?Dq?g@dC9Vd^>he|LR8xH9mu5^<#38EHtjhd@I#Zd|T0$epsoJ7VH3q#;brqJ|hqK+rwdSgq3^`BdQKd(C8uenDgR!)ByUKqFbmJ)|gnQf}>JSbl97sf`M|2Yt}0~PIPI~oP%K_YyR7}5uqcrxnBNkkWvBBa)N>S;EaaC+X{CFwkBF2gn9Xdv=~2Xj0Zus&TP`Q%-|guFYXlKTr@!Ue%=j#q0HuMP*~H+%~f%nqX40StA9Zgg_tRG|IqT7w2c?z@s;uMjvnnAq=yu+5n#gVQ0Ivs5cLs8V$HEn@0@cJ+DoiLUUX!q!71Hx-_*yO5P(;N{jQUMu^4%*;F-qYRkdzt$jX>ulAuA*PWy!zDW2xC;n2ThnE@Y;pH$Dmw|t(3N)bVMc=*2h>(@j_$NiZ-sXc4E|X}n{w0SpH(U$@ra_T6T`O=05-D>$jPv%Wx<i)HYRPHfs**;a;xP%tMcEc;hOZN(-;I4(wT+?7$PmD#GD!=&;+Cc{dJ0ufWCSsNxZxUU5b%S@a5i%!jq4X3Bx3}h4o~XM3r$MVqF6^oVa_`<*c^E%~{RnU8_X;#mjjO+(5mjBpAOYqeVq?rl=&sTcu8aYLXWdquNM_?KNK#oltO%8j3v)6dUJ?XXA9JTZhVqlaVk)oWj`uy3FQvc5raa<y@G$0f`&oN?EUwiUnJWN;yb9bX^4`H$z8D@&r?ZYX^q)Ya1=&j7Aj(G<~u<GgG`WDfXp7#&I<E8z5xjItFi;jYMJB4c(cliYVZ|<MnWCKCEI0Bd)lNU*ULu@oeFG#YoF|Str3Nj|Muq`y+XRDLsuQwqCS#tx~Pcuz(2*P}w1Z0fTI%wH25c$KfaR3Codm8;_u4lzF2bP05`RH0-(NC(KZd-YFZskbL6V{69b;9;#e$&IBgNIW#EL<@%KJEtHw)u#p%uXTh{~b5Pm%NPKemP<G&?ixm8;<bP_XaF|bySP38;wdbuPs%IoLD(-2ClMqZ?7Ny|Z>IrCd5YV8gl?vyI>S~ybwFB^th1>e~Z+el6Eh4L6t?VZ%&<Ra1-eBf-UM#%O7Nkv73hx|k@T{oEV-q*?%b5oUrbL5{XqT^}8dKwf*a`N4Dwm)@qbz|i2@uA>uvDWJ1Vti-6|W$eY_<3riL`a&>1NJ=66lPg7PBpIA|<>wBjMa;V(0l49zf^`E?_d_uu8}UJPTAxNZHr@770FH(rSag_r2<`%h?&VwG34f-L8G?@{O|45vI?qqopJCz7ixLe_xPr!AXl&!i<0}#;QS#>Tde<HCPz6%Zb1Ksi=miLZ!iK#W})$L3J0<ynVyQd?*kdd)9Q(Ff}3!#_gnxl9<V9v9XEpiCW#vP)R8G&D;-dpNOFATT6mz7D?d{a=04!9Ae3fjK8)c)g04aJWy%*%6bcAGxSLuqvMGUb5)ABLtx{t6GT{q3Kkic(3Y|^EJxC6VA&ohyo~3?c}?Lohi{8k7I5J2BUq6*VF~N-UCF^=0xN=Ph8w^F@vYi~@}KZi`10isoD*4~1Ru6|TtvbRxcMf}0&5G2k?YU!n7C2B3QS}1awic~f6^`8Wr67h;$05P+O{=c@rfPjYv&mQ%YyA6Sx`osnz~tW$s$;Fe${GnHGL`)aQs|IxMm09a==|kW0!Sk!_(<P^oss$tjn@TtNuXmez&jk&4~1i+$tLekYXWs1Yrt(Vj(Rhpe`{{d!P}SRn+RsLY%tlRSsq$&7bD3D^W@;*-vFSI+Ts9Wm$#Oh_ofiB#3+2ASj^pBd}fH69x)1VCv^F(?`NbDC2qG4p)cE52N8$Q8-A{qwMK*Hn>npVp;+)bCE$oh0U}9n*&JyhGTskKel0kR&<ZmVY6DZhq)Su0a_G3*pE?@QmN}5#6@dj(^Z*wx3d7Bs-o%L1fs?2R-M4I21dkXRe#<Tw&;dWfI5Nr`-UXQY#0pm9WvNSGxc}BeJcJ)tLsqjuyUOy!@)_+AQDyFhKv5;W6=co=(@sjwxYYrF{EX7E|aM7q8Sa!N<$QOhR|e*(M?8BqZQ3kc3|vh(5y!^M7F3QLU&W<TuV>&?Ta^}+LAf7L~!!q7j({Lr!5hj+X<eOJ2Q5CTs^~*z!u>Vz9A;T2}gmT?<_zkHc%!E;(%Ctu~TCmZV2!3L@_BFf+Jay$ph@N1N3&0{nOvs{MiFr_IS~9Y^KT^<#HMegB_@WZKW_SQCF}I2aAcVGEWUWVixL`lfX&;-Fjwld8^KEB^MWT88ZcFR%cwHl4hn7>Os@IhIdsOyli$G!`e|M4ck(i>SH?gZHgueJV`4G*!(=0Qv&x@uz*E*gd#--4A3FsMYAQ*-0D@+!n<)%lm68Rhsv7?Ca?(b&G2i0L^SR|y1;(NX@vsv2{lXy(C;;s#3N$HL_Fa(cMAKr^u8AtlUoLJ1hLKu%g060Yxkbl7@6Z}iFZO#_;6=wY6>tHHqup;5BP*A;b;}Jqr^>!$Tey{T63hc?ntq(Dm73^udf0a&53-qIi;y7Sqx%Zx%#02g^^mzbQQE%9?6ng8F0MOmGPp+pYjBf1BEerGn=NJ@q`g~WBN7q4pWz*-rW6cmycIRAO*%b>`Er~fi~>XC>~P7lgg<8vR+2ypn*}5W8ocT7TD-Bc8_rV!1bQc_$0lH*+inpej8iCv_BP~kossco7avki`6JEfRzEVpN|rxOw;!xT$L$918UG8xxseIi{iFH8tcm=)eU?;iuHk&JL%Tec`MGEe#u#SFinLV(|2U*560lF&Slu6)_aA+FDtj82jB%J)i#;E3m0(nD&rL-7?Ay;mLKMkyB){Ncq+IO+I<KMcqIa#tp3fci{;d!2<b}`zdeTg+!$39;ZL%n08kGhtzZeZ2pT{b$D_~6_*Q^V#@iw%zU1!4ay>extiY*<lO?1_85QGoH*8<p#>RszQ&%kUo>LYbEFgwuBPT*+l^e0JL2?se%Szva*En;3Nv77@(DXcP98;5?98%h2Hcr?>dA<T+D~%8c7}m9@Wxs-bXf14v^hHdVdmN-Hu}f7w13yAv2zj4F7Rfg~+jYhV3==q({E|gK_6&U#elpC(3e-W!@~*pZsf-_{se2;feD8<TFZ+SrV-3yL3n75KLZhi&NdZH;d1e6d_RCZ7Ql5;yvrsv4Qt0<cG3#@a4v8|G3PlKc6z%3lml!-Qy(DQmxhj-!G)qF8TpBkK?83EYx)ii%q|C}<>|^XOXOQLNUi$r4@F&Z#0>Nt*8jR!Y*toTS)UFkG@s9zyDL1ob#O|tNVl<Q480Ac9x@Vk;=awsm!Y%r<do$f}Ev-&ArCSrU6#cz`>}zU;bU9g)S?OkB0`230++RuZfu~It-#eR*cmUfsrHSuD<D3Ie&7T2_)5Ap2$kGrP%qkTccpsZ9C|>H_4aaWsZnT{ba%9+a(9pPm0?m5UYG@GzohG`tn<SXcB4<Ee;E@Z1q*XSkgn`G$9ItUaKE|^O$0EkqjTGzhI;<R;XS~=?P_o`>8w;TVo>Wc^6G^!7>%Y)os#M&+awybe+e#A@9+@>q;uhULx<d^Ye=0zK3PKLQtN!m&0_}CtoA?=^IGB#m$ic>>P=KMyIWyQ##2!GwjdU>`yT)?suNbaWH?y1a+XFhV{CfwFwyUO}*geE>7A?}zmh71918C8Rfnfy}AiXKdcJf5`N82QUF05c=6>P_|$uixMY6Aj}aau$XiQXWsb}_Ajt6ZSsSH+?Z5mX}r!W!L;Wl=4jHaephGl*Cmzn#0iW18ZyRr%&X{yW%wR<t>805z}lL}zJsL+M|&7}#{vT(6JXi?hwOec3=e=awtXYRvhzah$hOacSN5Y3jZGr4gNW+8nvTO?cM$VUqOz%ypF|{L30V6b6Cx!eG<QbD^D3LZ4S&GWVV-W1G@rs<!qiSp`4tqQwgY_0-mx=*W>l;Mj~BlpS~ktfqhpg#nK;7MepJB-iY`8+p-G>oVe*3+p!e;-@YQ7pIbIioO%r-RY~6?qQc@6myG3WR4w5@S{4=RXk@0vKkbRnk6O!8z9IDedIq;fs9g;$w@lYybDN_V$P~*wB>$l4=0eVNxH=Q+k(kadOEaHuXoNKcR%R&TPZ^lrWEiMygCJ<`<B?BsImt^6bT6&c*Q5y7lOTH^jD;C-#-p?MY0}b1s4RvWha%*BdjN|k2Ewo%tP8O4k%T@Z(zfl?zu(^p=b;8)tTDM1hKU5*qszO`Uvi1k{X}6bSG<Srd~e+t~r!!C>ZEkQDEas^NW=f(E-=^-<-2DK8M;@525hHNz1V~92f{THCjPtv6-qrxKP2xODw0(@HeB5x&MLdnkr0n$=;UVS+4fbm?0Q-G@>N`J%c@CmK3M8TNuh7ZimlU&XrbB%a*c<CLZqdkDT#9-4wxQ(+lD$jrOic^BxNWv3U&@VFCzD#CiQi5)g(;krHuXA4>{QE&>i_{L{X+SS(>p7OQ)>5YPGqa0>fsT22fGe*u+pJ4;&0kV@Vld#m_3l3Or9U*{@l1DHm;Wd&LuSYodMax!4v6yc+CE7Jyc!U{Ad{J%n(CwrMdS$@hFDnKKlO$(#pry-n+7)fPv?_l~|hLGnR+vX?W#SRJOUw0sqychAk<x_ca6}x>V?+VMu8qOVfuBoRp7&IUV-;Ue{UZ1@jD9j#&vf2CFa`sA~mQV7+#S9~HVq{^~F-i`1+F6)fZec8Qx*mBKuHIz=E~I*SAg`KbYi%+<Ng2UEYtdoJu+iD)uo@<bX4T~HnL9QMoelZtN;ryhVP(Q=TA_+ZV*)ly&q2bWJL4p2c-lun1~H%3M+<gV-FyoE`x{Cu!KoQ&b@kiPy5XORAX<G6L(59`$wGN@_v0**%=qt(l_s4pf68~$<5#{`A}Le#p<vtZ8%yC2h75XFV~$@&MEr^pY!>4Z<Btq*6_S~JK1Zd!R|G?V5+HV9zH6F~!=nEF_HQksM|u0De{xL1?nc&Dirxkv=!o~3h`MjA<;;_qiR=+2{0QttMC0!KAUF?}dGuvS#Cn>baK#2enB*Gh-vJ#ux7E5~lHIj6Z;QI3jPq>Z8%x@{C*y^EV7|nJfZSn$9tIFe?n4ne0jmJfO?nfBZB`5JJknvL+@Ls_(1BCbP0sZ)@wl}EP>n@}76Ny`;w7boQq9wZ-soV|smD8rtv}lG>TAy>L(SmK*(@Ja=yT?F6NONK!nn-E%qegQnJ-Z3*Czia0MrrD%~So`y~aMug!m-X6_YygF5>aD>bUfu8CvIA2)1T1Ukt?H%2PT;@>J1U2<1^ar#LgI+iblWBLZkS`=+Ynp7&#%{oxG4e0COs<ym8D7<V1$m6fnO)%CMWL`;Xst}mma1|YLLrBOS~xG0?1S&)8;x)ACanPBjE?-9(O`DLoJHvZgB>Dr&LHWoi@EOr*h<mXUm)C>1vXEBhs<nLZD$ad4dzL<+IP-^^I-EurR>w}u2?Du9Q2Jd;e8~|sHP1BCwEoHqImtpoAf#Q~hFk;ve0$J3SzH?F)DC-{k5m=ZLpEsunH8uPCUuPUYr3J{8<Jd@Cr;wM_dM7kl%DdvT`mKz8-+#G_Y)tNlVxi~0?69KP9Kb^hLEdVP<7)_Z^_w!ceRQ@L$%9$SPogNc46qxrn_W8tc3JtF*<p1LfH?&{e748u)-v(DRW}Os0h6d`qjTCDXuK8%Je1=Xq>NcMk_yxE9VsNpJ5XRra5hx2fZP@Ag4n>~fme#;l?gVP+};U$j7fxKFz-5n-Ha&rIUREZP31s#C(2#dw4`&1beun;gfMXC%_v^VA!NtsT3uZ$$a)L$)YeKM^%fNVs9@H{2@)p*hO5ytdRqR_nmRQDnHf7yV(L`Zk?EUmWW_6tDXhs~9vc;tsvHXPYzWnYH%xP&eeL3dtY7m}W_3-j;n4nU6Dq!h&JFB;l%~Hr^J`}!{|kH8xD>SSZ7Xiw$kR`lYq#&sK>q=>MZdYv=~;#0D+|vUIOx9+UE}+ma2z>zAlY$8{lwAY;>vB1(bQb7Vg<@t%{rO$m5CEsV^u5Cviz9Tvwx5%&9JQQ`j1F2cLrUd7A@sF1Panms6~pZgIsd&i=?tU<&vTr99Uc!l-DkseJNJ1pOSWZgiJhO2}}fRA8Ci+FAXT2nZiA=_`R7*i~)Er|ECzBtF8S;K##DX@a18_@Jdu~@`V29!@>+fE1njADjw#L+a-*{+B^|%qi8zUMKYdM!8ehHBs?XjU_U_(m~OkmWTZ}Zw9o-$@>i=S_;^RjerDCj-HHzvGC|eD)1mbOQ|3%!eLNDVLkWH<DWN_uD%RY1Dxv_g{-4RX^5s~_Hzn!9xvU3kJ*uLMH~&9NoiZZ<yHmKW3OCTwp!Rw+AuI|pux{UYv*JR94BeC1qVCio<IRQMHC!rWif9b2Zo3VF40y(bdCQVJc|l+ErGGL4s`0%0LfuYL%|7{{l$&x(Ri(_;n%~N1x5eC9pxOwB0vvt<DuSdJL;!ENIsE_szwXtYnEs;wONfH=-MK$B_0!nYU0c-RPkY20SolFw^W@PV*g$=1W^$?}NixZl*@TjGatajv|5yK^1ZV+Y0bT(tR59ZzqHNt$PbQ9P^OVri=8AjnVN(_Li4ELrWE_5naCgVu0kkgDwrkoh4J9E3ZDjAgu}K+<hyakx1rx8!1&1sIk~&$`D2h=e(d&aM0Smm(v`cD4!9k%5B*n}RRn;KXG);Rt+Hsn;rmV#g$nTuD79}*6*P3<yn#*l1gc5v3(>cl4a_y8<P6q{NSURqi>D8zH2v(>KWAfIwHljhDWwR>e;Gp2t9#d|;(YY;6(7kHHh|Z4t#i@OgIL{29GRcRP7daS{eI5{Szq)|7^&TpVba;>Ae##jC+|{XO`1EPehkUp|E^2Asa5KLB4IgInhi)wB-T6F7*yBgS&b@r=c=P10HcRr@I4-(XDp{40o8~6tjj|1Gk7E$OEZ4KFN>Yegx*AP-$n=mT8$4X3FUKeKc{yvXcR)+>ewJxSJ~2v}h{;GmE;3@FbXnp#CV`0Ys$<E91_T@&l}3`2U;hW!^|W1i+A2%{-BRWdoa>S6g1otz3HTQ&kN5jFc;CkkoqJ~F{X43thj9mWKtT)b(s}O+AuiDP_qMY&{JSsgCuXmE-Q(!WWM~*MS+)me+RR^ejHxIeK-Gg3v|#&-Q4~#*op!qd)C2RLvume=MS8)szZ=6KmaZBp1VTQqT#$lW?HJx;k`%goKgWN$^PXT&*%sfTo~ZSMurz~c*B{ifWPn|`4&ehrMe|`vN0gD2{e5AU8otK5^&SBt@@9Q*v3I|O+=@MI&H7E&Gwmp6v@uhnDvI=ppAx`3N<!rcf+|UyTKBF4pyJdNeUP<H#|pPMi&vIbZPHa*pW<*hy`R)=-TI;ELPK(>jh3U@HxK85P6(Zx5JFT<OsGIP4>uJh7w*~!ZAH)QqUDd&t-Pl~*B*Rmhb|=&`Jh1T?|_}Wj{^0f^Im_KO#|g`;#{C9un@0OIrv0GDh(H+9qm$4DE?@XSeM@Ou1_?Q_Pr3ICq@8$Fh!TjlnIm|EF75#k4fK#$BP3tIvfH$*_l|Fx#gt+jf{QIu%cPPaCQ%K|F?`amha!Ix0WM@Wxq~$u-BpEb=t3WIU7opTCEq<f5o0QSa7gtSJ@z~uUjYwizowzi*?W3yw49W#}&5rJ>R?CCDDl%OvT$Zgs!8}Mn<xsiQYYSIv}#C%|cCYrXp$G+kRWgOg{kKMAXj=RS^*@`X?0;%n4PxP5JjsDq6fNBHoly(V;+vQL7`ZKuyf*tg!A=ScX%GslR=apSa5?(&&;bq6lp#WZ3PSs;$QY3`%J46@e9nfBO1ZHHf;k8Bz>D{?0*=_aS!}?ACtpxqbL1u$@Ejl7KJ_Q}<Sg#{vUBYD%Ts8%W&RZM%BFd@Z|netQ2u(tiIx;qKn#PVOnRLd`T}wom>7n#)#ESR#)L+a9+I*aa>7kU`U^c&HC9iD|W^7BOk;Jj=azti?-j)fk4gV;F`_IE37<mp7_QLZi`GE{&PE;ZS_sD*8R|4$kk`tyhjEsP`w1G!cPhm~@)2_^OHeub7f3S=L$<`B0ImfF5|&Ry=nOzSp&?xS{cRi}^E0Ws`>BQyg{JB(2H9un871%EwnAr9##<XJ!+3Q#<ujCCe}zP^S|~G8n_5T^t=UikPXYLRqAU8%Yu0rUS*HCqAz;lL?Eg94!;%Yq?wVx=_+1G3m!NGC2qGgOV)q<Jqq~DP<%!TrS&G!gLdS&|*p?vpGL)kE25l7>}03_#q<UB3&R3UdD6LxO6brB}QcAs=6nyD?*aUh$bRK1C<B>ZHdNpU7ZJdpbM&0qtM8)M$rRBaV>reD78+-Z8;B3vHE@i76$m>1h<9^2}K~8ZjFp|x{~(vCK}DSR!b6?2jlx+S+1WD0HPQY60!k-{Cv|F37gZX^tq?yAP9pn01y<B2c+?6KpGIJVGe126u}45$WMfd;^t6k7#X8*24pBOMuGtu85j^IAplIqLpah_mezr|IF4ESN3%#b`EmDO;vGJ6RHAAlFjig-3!+0wMT!5~?9=N>d9ii9k9OBMzd<$UnJr~Cnm=vH`dT!AF^2zFgO<76<WJTv(#_J2pMKIxeRw3A(yIaW81H3l&r#!Jkr>{T_zsVzG{SKFIYRqGA$hy1+GCrKa7{Pi5bunIQO|F0OeR+C5NFT=S==_(f$xEJe17Ogpb8_=10>0>s<+ftfX=!&s<ets{-E{PZ<9lnXvgzj4?;dgF=9*;+5qQ<h-n7IEbnvSycoGUE!Cjrh?UkL>@CT{|8sR@>NIyr8*!<|c@x^9F?*)B35)B71g=Q83ouX+gv;VC9IDH0<g#w&gRn~DK!sb7ZF7*YR{p`n!Un*LWD_ACX4Rv?h9l7iu{6Alx|lKulcYg$ZMbqFAyO^uK9D)4CqeX|jKGw|v`$FDN$-T04KWgLa&?61QefJ#NcdrRDhqUv8@-fN{={!PGW2y0#E9ppUkoN*DDNw0A*<A0G!~UR;ItJC$PlbCqyDkr`!1;;gf~Oi)6&HAYleuVDq4FQI-08!CcMWJhdQ81qc-n2;-8S=o6>W~#y__!fg^44tubEe@5H7Q?MFm_+|zr({OO!<&Y+$TSM33_X;|R;9@Sztmq%sUKk`HTACg^05i&8GTR<{lsbuN3N4xHrh>OE<6`c|1;5^SF={gm?Kv$KA;r;6^2`PR331#&l<igzKb|4OP7}ib5Qt<}Xo~`T6*sR{J<FN*yiT>!sBU&j$Pve3lOFyTj)xlNQ9FdmOx7>#@y8393AdGG|+y|C)!e|<%@6~&e$CT5;_1WjcvTo_0uACqU8om`?vF$X#LO_c;TW9g^1L`w;^;_#QT1l+j3e0re62LE19s)+?^>O(<W%KmIc|RVdnr_U<v{Oc5hrQjOjh0R(jId2{b^=1V<QMhcQDfw-yhTcBGx9Q)J_n#D>;WZr#G&+5gcw-Tm^&(0hpyQq&#5!nK7VSgRa}K3!DPi3p~~iV4rvt08ar9!SVuxR=-a;tTFjA_wkXqne4@gjUwDY_hRa{D{&?<@lO{}$A|OFTjEL7H3=bH9Wt2MC>*Vk3cfW<f19-BG)J!$VN5MmvKXYTFOzjK}Im|QG(gsfDTv$eB&2~u5JN0rkbq>x+&Bg)j>fqo#V!tfb(ouY1No6tC()o#Y%@xDL=`uq2R&mqzUTL5ULk;oegCxcm^t{NCYdhJ<;am$soq=DIDVjBhlkz~PMUdH8{Z%(5F%V$|W;XTDz>YCQPQ{%J3z8+V{$JCWRdzB#=T5{M2`%F=Lva(M481W>>X?uPP!#kJiR35eAN`ytIQm5Fb$FCbeO#KA;8(1}w8aAw@WhAg`wQOyDj>s7{E^cf?94h*O?W{FHbkInIk1kf3>lV3Ek}r&K6AdKI=|tBJQf3e<@S_<0A>?O9>DD&+ki$P=6R=49DMPfE8!*H*i$VTozG`sw_B)M8`i^6P#b^Q+-bx1%BfMnS?5@Sm%TF!v#y;<Be!2QikEx_`0POqXEi884Q!_DB1oKR9I+PV7h@aQ_N{lTL@kf8qVU`Sj5+nrgi;9E_v9}JhB-eNFrHNNJmlW0UV4V6<N`JneSN>y9fhi|qR%X}4t0oRMKpAmU2w6L3~&3}_2TzzEU63ZGzALOwc*#VzBNGy)^}cOzg&`K%zyO>AJ>re`He$meG6aL>pSGXkntr^GhIpYA7eUS(0$HhgT_KERiw+K1>reDmzxRiVL)ls6G#z-U=-67^zQ%xx5@SV%dL82Zk~UAgP(tTwVw=sZ(cYdkod6*O_2!PlhYN6{?RjgK|tZMUPTbnq09xZ`jeXRUvHH0pMFsdaC@X+w&+}o4Xup-1lrJdd<Nsc%D?z8M^~1AE|c)`Z<F|m6au-x{y-`o5j3-%COb}Y&iv8lUp$8hi!d*2g!fHOZ((6mDp9e;&Eu2`Ds;a7ll9l(eVXT=a3jIBMDVAx!<zN;`X{KZK(X}d8SlA{E8(c2Eob&Z7CjFFRsG{{dycS;?|A<IIeYQrQvYiq)3aG=1U?0?yT-!9c5qhzp#fjH8Yqw|l$B90vt=-YtU%IGk&7^-`vGe5PmC3D6u6zBfI(RHf`|>&bZiq>wWlP|lE7l(;{d?g&|Kyhpy#w~PT+~HedDxZ-M8%Rf3wR{+e|;)MI1#{TjcIgtfk-##>(w49sJoud<{Tcf>&)8^v^|(1PSS@5grmtv2wxW{18__VBhj<LARO*;V^!@DodP2a7&!id$Om~D3&b$@o<-dDD6nOiVG#nc-PP5pUV$7G&>7^+2Oca_yH7>bEYTE+JSp}30q6;92!%XF==|~(vYDegaQHePNs`euQ0hT9WIsR$=Z<C&JjUAntuITH{!3vQ5;dz7XWGU=%iQ1SVK>7Qd3$K+0_Z6%Db|BKG=^xc$r$Mqqs?)h|=5;Qg;9zo<juV6|M+RqY6}jbbi`MBM&m<V?!0wVzTv=Q5g|IYl=0qCv?tE3xxl3%IQ+H^3a#Zh<I@gfc2W^MqQ}|m`fGL7NE=jgDyA>8vqA?fJ_l#MKM{d`68r)ptxi|60+Jheu0gqw^f!+B7*I)vs`mzM@IV5^o<xWNmk+{QOAJI!85qC6E<xMy+a8s>%cm*Q)NoxSxFr(L?{DC$f4qdK1DjARstAx51^H<C+S1rEk#$;7-7(?p9vn@Gl|?nVftd;P!dDB13P})_=~Ipxhi}!%W)Snh0{HLZqK2a>u$W%2a_WuNKdqxwdA~I&1NLI#Zwvfe=>Sb|0UwT0*SlvL0PtoXscP^cfRjjhp%e5Xz36*qFq~I#-_uwiG3|rWBn934DaVykX&<ggo+wM{A~RPYbDX=*QVMU(+lwNf52B<l(V#P@?%^HakCGMysd8FShqpL>v-HIZB_ESMvH2-o#~q)sg%m_R@qeRd5Eh%$tfJHH!fLyE2fUA8iNq3R<H<oc)AfY?Qu^Eq`0usvl9`_^#aiEHQCAP#%5O5nZ@=8iu;a5rm^+USKvk|zpfnwOHT^1Kt&Echpl!M6LU&{?m-1ZB>VXlu{OtdLrW3?ywi~SeFV+_sLc@FE(^m?ACmQOd{&DZ;+Gf!%1V<qGSO-0NKbOE73Gi(v`~?wpK+12_F5>ZI(#xAu^Y*m$PO%~5p=T@6d|ss8*`loI=~Kd5*<@Z(!1!>S0w*pv&zzO32<jQZ|A+TTVljU6reNMp2DWw5k-KOVW4|!zjV?4{vRzSgoXru-Zkr|+0W*AwMau@pR{V=!9kE=4lP_cU;y$8^&QmKf%|tO?;HLvm%%AI#l(F$hf2aLmOZ2#hdSZm4xH3VTPuQGj`gf7VDG)nt5s|YFF(|WrJ*GHEis7r6%xZ-9dhCcvcKX9TMytsIk}+K{^9*5S|`X&aB96!mp_pS7EzEEh~{P0!L00F<MZ_e^dmw3&b3QU-A~lO>fxXc-!>uB(&^!e1Ri)4f$6gJ7!NA_=XF3cy0xe`>W1UG^kJu}NhX>IT{tjCWw!+!YM(i&_8geRk#LdBhyiDu$^6A(N(_L(1whqDv)k(qS+hH&r~!@mMRA`Zza_&G35X4cO?V8G%N2Ns`7unkaGVL1`t&AM{0FKA`vDFmM~hj39L&<Kn{kUk#n*INKFb>WPO1n$Di=lu;kxJ;+BZm=zg(8%!<dq1j?g*cv4{~2^P_70XW`*_PsxWtUOWpS+|ixJYEUUlOthspBBz#nyvI74zQXjzN{k+{JeN5z+DP7@D^tW-lSr}d>VIS+u}CCcJ+Q}C8Q50|JKl~TS^gpXDfF;-!|&2-53Ww<?>{_t*{ux}-fB5H{X&Uyn6)1_aO~?4d^I!yVz-3FFo`Hks;ToO*tXvMb(}lwvAk`SF9YK-H0&H_RDo0@Rn|Q)$zW7U*~e(m8QcQ1S2s?5-AMh{bl-T%FonAnH;zF?KH5EG_8u)h4k(iR4BXL%1<Eq$U8c;)WjRvlpXN}RP0LItou6_>tOaG2Adn{!-8d*^YIlHQF5C|wg8Zks^mAi}Vy(8FmP1UlbN$r#42|oB=R`r?Nzzf(AGwi?fYUx0>lLV;6+8|#<+BATM!bzO<lE@fCC#t?c8e=a>_oS}<u_lOzlJuKXjU#T<!HuhpT!7*?W?mrJDL;|(WhrV9+qd<!<wdLu)CT!S2-p?;zJ2x8(m2CA08?lXf)Z$w~ZCw{0&dUNZ|=Kc-4U@76`&1ZVJ9@A)e(m=g0(|$H%Ft&hPCzMA6PlE>{mrHDVwO{b?M`n;4P|$tOp~uZd!5;Vp`DW$2oKI)noEIvX@|SKA(=rx@2H=K^6vDY_@A%U6MZ$08~XEfi(J=Z?KU2LF|5oR6BC65F1D#^BMD;3x!Yn!j(q@MQ?YpT$p0kr?gRwHpfa*4<4(@%S^(HBoy?ya$ZqaGWMfOEkn)yijYMDPjnm%G!-FJEO88>P=`-{WUlx6A7n;rjCIP=gPOJO6XsK)l+&XN1UOgrO=c{M8`mxFzc~OP^a%7nDD1>`N<qKO*??{yi%vZ(x4R$;Fj88YSAY#W}g!+^oHaPZI=U)s#5|cMs-QHDq*@&ma$-pCz?N>SehY=8jBCQV(}F&(C0YBYKEf-TCA{!*Gm7NvUWLIW@*=!c6<Ydy<TV+7!n)ZO!;^{w$^md4tU)|O#-dEXX(aH#VtNB1(i=wOU3Z@aAO8YI+q)jNW$MobbnK;BKcUk9H%`kCKki2PoG7S#GQ+ak~`!9IGWH6c?Gz!7O6UBSBQ8<T#xLS&+PG>Hg4?{r^Ss%>acDg%MFMP9O{Iw7Kp&)*3Ok9!wh!;qpPwLlJvaIBfTuE0X=`PDBn${m7Ek2H2b0Q6d7{a90;o}o{^qEBr5y*HzFCngQ;)tIaU@0;&-H3lAmUx>Sr>SP509*tU^nA&iP}B{?CZ4eOb+>%EOeVJVR{`XR9S5K(L7OTIQZ)JjUI~u^nu*aT}tA)vY@#zZ{(=S7(HUZV40Sh0(J!7RvXxC5}P!8nw{XGLgQM=b9$K(!dgtC^S-L;pEwu^})bj3Lklg?-wwt+Qdw_jjTYkw?s}#su)37;>dtn5%49G_zX49`xS#mOx?2j^JNJtEvh!-kSUC_btck9f}IcCiGL`=MW9WVTOH9}-hRNTXKvAgN~W<eV!Vc*^I0a#ib8`bcY`ZHm*(&sUl?adgpeA0sBl$506mdIw6Q2C6jmjz1lu7Hnm&$Q14R?D>D>`&9d;<V;r&;RLkMQ|Cqy2IzJzPHNiny8&Y^<+`2j3btJgNh7bhIeXeu_@w*?wP$>N)XU6E6(gWrg))fh~RZFGir`HM2siqJn&D;x^7kKMXbhm(=gIJty%Hn9t7h$w}b6zlR(%eD#hf2`^#gRmTnO^ws_gS$2BI^PhQww)=(n3l!-#wooxG_~O)%wlTdK~)R##Tz+;ICqfSH0UV75A-HnaUF-eUUub~Sf@(W*e&dkqQF~V{OYS&<N8Tl*r9rksOqvCU`7Q-<K^B%SV1}jo_wJJjrM9|cF`eU1l0RPo0UO^@QPR*L_5DaPyLJ^%1B4=E@KfN62k1lj3NIK7K<+w+wr~z(~jz6tjEdN;U4V##C_lnwMu*F)e!*-u@EQKv$9!TLWvFBDrEt39^y8F(l;uoqvq7z58^o;J&|=)pHcCPJs))V9S$yI23IpsSC>P_=^7f+d3Y2Pw_rhyt#FoS!?{Gg=R2gO+~gFDNm|p77NH$lP3bArns{Tmo2V(&0jHhWab`ESGPp-xxm(@j5A$za#N2LM!ArCuJmLm+yM4wOaKg0wgM68DK0*gvNXlV5OLqFYXdaplNRPI^kX7ula}EJ{0z4y=M%H4IY7Csu6TqGs%46bYx5V<TC`w)aB*adhCB^0lVL=V%>2JzD*U<4qDARCuGt>*vpHf^RRx%*Y<nvzSvP57yf;kUocX<HWA~(3gb@c)4OXK)&{4LsW3^GT@DuG*I<h@jj1?9T%mm?5Lr>TYNGH#3EBNMhx3FY?2LxxWt@{SA>zb;4ZaU}+vSr8Aem&5!ZoI(D&<tRoO4LKDMhKQOk+$KY6K4Y1MZQK-VWJN(#RVyIBDnD_wKa-D@j*oNl>{D(?1XSa&_v9ii?BT&;-|aRc#6It%+q@Faf$)_WUVsYfSnx$`i%$iHuZEHBw`Zg=IiE#CIi^^U_=7)fmI9*S2)cr&5ax7XcWCO9d*>OgLQvVI(>ujn^sHQi&dR=^@(esKM9mJ31=H0At8s&vv2dicBIXT{n7$q<1FRg>SQE;IlH7*@L4UX6V%*tnYmO*RY!nqq5Aw?U;lGJtzo~wd$G}ef7Yi)Y-BsnOQXm5UjUIq4T#Maop=8|$(Mw70BQKK^P%9`<tdRdGT<vU8cn}*W;_55#i1X`i_h(x`;ckW%s1wAA#*ognO`zB4$I6I7Kds(=emG$p<3b%_6}cZD4LyaFBwXnf1)k+sr4;k4^6xWcVHiQD7&WeihE@n&A;el7BsOIqrNV0aQe%YD*YCRRt5@cSJ;}VYb36>9%q6r?s)1}Mz_{lw(|8TorSgDCwyu4)gJ>WtB;}N4JD^-Hs<_`%x6m(CN|&Bx6z)?RBQm;cI9Zk3q(U5!gFQ2Jz%X|mF8O+BF^d#k&N^Rbg^(7WPZ?557cC4)APKe>-OqOX0w8H_JT@S~d3f&sZo-;A{^`Ng=A#JN_2$5^ZN79VoNRO@!_U&93uvTmTGaUo-A~kWMeotBB5rE7DFrcEwF`APdu=Yt9h;!du$Zmkkc)UmuIT=rMVpn&@IiFqL9$Dv?Md3Jb`AJ@TPt0dA%;ecQDisC3TM*~t~Ph+cIDS>C7QCMuk4+<8;Z7{KJ?Yb>NbyjSsyl^H-9%fu_ibb>E>XePFa$-5UBO1Mko-|2#I^r^;ivap&@$Wc->H~ZaikUU!>_WcgtlvUqc{?Qtp?)Z`xeya`_JqR^+>*$}>0zp1Ac7ryycM8lr7m7Mtj0gU0cgTV5G8s<AbZR3}VvT+Fu*!jA_09q;Cqd#1{A`hnvVjYW;&$zW^xJ~Fvl-4=-H+|rQJ@O=nW)`3J2i(My*jr4i(R${TzVn?7P*#?jc900SqZAQ#wCJ}OWhy6PH5vzB&J3uGSTEamOW0S=!^Gv938Wd@tA#{ByiG60Y6z6-qtv3`2If&MKM)Hp-e3Hr;&H*#G@e=gg(w>#?nA~Ezcfmn`%VI37ErJmKH6M&_FS}7QoV;TeDn69%*}oQja64C#t&R-ULvDt!dVcfPOSI(Z2rD%-;MB-qq3~xy^nMFD)k*G#-2he*+|W5H6QE1wGGymJwOuh8-CeZ+h6@o0nf#*C%yO2rZLy`;5xfXLX^J#=+N1>#AScxK;a@TP=6g+zh7f~x6Ln#_qEtDxCb(?+=?MdGB+TKbaG5p^H|g!AAB^W^(4i~|pE;s@&K<eqt0{yY8m`y^-qEP}$*iPiMiD=GbE^RPf>9`4<Sns_pIz&GO~>;H&2ps9_SqJ|zi{ykTAe~Z7P|iOGu24*)p5I9VG?Ytm2AzDVu{js17oScn;h4m>mKut<Bkib#`+9aBY;q2eO?4uWUMbKpq77s`h5ghOa6HwgnE;%_81zd_})(dFnXydc@06fIfCS>wT}C5MB1;_8Kud`Q7@`)j(X|Xl&j^S-(NAGG>ruO6&>iP)w&dD`8_nQ-17y5h96(0aKLg_Zco9CiB|}6tNLRI9T9s*8kTnVOrhX}4dsq$d2PJOq8T?+wwN37A@V<*+1KAItJg|%mPfRO^)>(lcTshK48TS1Cg63poAsJYVsbS;zbDA_QX!6xizy}+QdSzIbhzyWSua{Ta}9?I9%&>X2AjjKpiu`Sv>GIf8jG5hYK*Sx_zq(SPcHH4BTEZj>Y-FcQfeyTYDt~73N6DP^*F#&UKAV8Cw02%U6@!>fnd7JM3SNKhV(YQL%0HSie)!Qz8DZ1DC0KE7h^}w5uQSxo<wNW)5||jK{UuYz|`&lX$_j8u13ZoH(7~4hvzdAQYwxPPO#u-zRkLjY$~LE(a77Ty--txTWYb|e4w$7!8oI6%xmyj!qTm5(@ZSkEZ9b69pWoCe<Zr535Doi(W8<K228j?dGB7UN%I(7*T``hW6@NUXW9t|3$)3m3}r7l!K5qng}{?TcYM4RJu3xUs?*hwmo{mdh)wb2PbqYw2A{K7!G@#YT&_5wPQfUE51#!YQ#O5$LP7;r-QaXwmyol3J^GpJS!QD-UNWs*<3f&^y&MzR)Q^j~R&|o!Bz~#yo1R|Ut$oW|4$IT8t^R(X6utM7;1Ot&mD^iXNs(y1uy7(p{~wpEDn&`TVpPQ46D|G=o74#yNtcZC*>xA7{KB9}I_GJKBMZG_<<p4Spqodb{t}<jjhH<A-1FrRcmH4XLC&j!(U_w>*CmYmz4sL&B!m%;yyF62_v?&C5>#Kw7$5-$PdCYd0=eToiyhtyI2WQ8eLYps<hX%Q$LB&{4!tB<1boC7(~SMjxOiBt?iETokaV>d6y(e#)uY%E5$kh!X*9w)^WHg8;E5s})}Lv`jkn1S&#7*{qPW}b=+BeD!cJab>Yavpv1JN$xa092yGkeTpGNZZBef`BcS_r9U-+&OgdDsZM0nV68GKV76#@;}9;(m&$1)dzRL1|%?rrm*Bbc5Gkbn?4;}!GCN&u`cWq13szLuS1g+L@6%Mg_Trn|CNqnD=bB9Y+mYVCpUh7Ma2o_uvxS6HY*Bd!RGAY#b^YfAcc&XQPcj#^SdlAC*C4;1Nl!%h}o^>C;-Hf3^SX12^dJQ!<&E2N1F1oI86gUEWD*W&dX5v{J9ca{&pI3TWq=~DJVf#)R%Im9%OieFi;B9`cGxc_T_uiS^nI_mkoHo0(3aGufa7<mcw%EVoCXLE}iKbT<a?WKJwA4#xsc0|AB%SG>Isd_Sisc()ynj+Q^4V<iZltFih%GMD|oCx$*+92SAqE*q;m@K6IwRE7!Gu{AUgt46l)XTql6(~mAi5|hc40@m2m@#>s4@O8{I0r%?#;IUsTyQ$#J2W_t`@mV$VM&`lKHTZvoIza0>%|R41A^UeAYQ#&zeZu)4<o<z{}Hq{9~mF>6h=m}y<jc4%Pd?)myXK%DLPxURi50x=z<UThgM1QfTFyUDmBB#A0ASi6=Z;5WZ;E3Cd2!aZeRqr6}JmvZ4Ixg{1=$^OXz+K_CyQch{3qb@D#CF_GtGizPAUl79n8ZO`i2c_kn0Y6}X*(QZXa+ZK=pK%3hQe>0%Y06+uY%cE^bZGRD2)9;MXVKdrkY9w@GI=)m$ZS@fY{&6=$iW(SU)`)OC>k4*FkckPn33~OC0!`{vzT5r_`L=Zhf(Lhb^CYEFvVjWG{2W9IrXZ-B;<QA1wBza1#w+S*eY(VfbX?7qrvR+?|5H&VoUTJ4YqV`5hN^x6Ep8GT1e`Cn$D%S<oCBMLs^_F6|XxvzPG8(+rakGW}h`PMW;%gH+DZ>0H!l`_a&19fI*nLE>$mRigIg$E|jM-$CHSHh(BD!a*fOy`~D~j;Kp5gu>1Dj<iS`duopSs_Sg-0WjdasB<UEQx%zwJj2|Ar$Ticv^qgevn_KKGh~m#G9&K0cMPAdzw|&zR_mp5SiR7<tEdkMcoBQ~TnQW5?{%)P|H$DGC0qL7IT(`c<=7r=Eu&hqX^vu~p(#!Ta=qxD<t2L;c0RM<|)1r@q4zi9+6<9&r#X0;rB4&1^I6MN2SCqWo-GNE9nz<C#R$yp!=XFlhiCKCc1jyU-LkxdD-6(PfAE1WQInBrp|2@o#pUwKydL&4Q0)Dl8mbl6}b`1=!&(=RZeYgIU{TR`5e+aLH3+;Il%GUVY5gFy)6A0;|<)5{dJblDGWVS!J2TS0m0)n?CD9*`W@<^qj0A@~{y*qjO9SfG10%5C#DLjGkJ&H|BR?(s}O2?USHA2fS{?1+}T=J3-N;iU<tj>!&L|YwR~P$LOez4};jZaRekJSLkwHT9Y<Xnm5`dO`H!sGk1+!Ifh{x``m%gA_;tGEQa51=Ed8Ci5urgAl|&6<7K~ykyT2+<!pk*T3{(I;hZ2R^8$O~bE0Q@dF2x$Bx{x(ANUy1?@D1?jBvTr2c|wys`w)Pk3;KsRxI1?>Q#^9Y~x8}&p>Xk^SY~P5?1!01wxtXXP_&bO<Lw@<WdLAej5wENlFDenihQ&0*xKdituO8(dVi~fD0igx-O&Vw{L(<)NRYctkP#YLN9PTSc{Kfq}p)(W{@i&W^=1-HCGVocp$i|;>}CArSCefAMoJ<`Hz7~VFcw$2&;d%?4PjF{u!rW>g?a_6UP#y21Gr0TWdgTBc=v`{52uxxJNx4WiQNU8>^}=n#+xS#5z^?c}3Nm`Dy0U@E>H*h22OtvG>TwcCsZW??E-&PqM+$CRZj$6VPAynDMujt;u^*2zt|X!8H_Ra+i>_P>}|k%q=s%zHGb31dq++(n9k%J<W-TM@G0fCDcAAY6XYS5&s=4n`9-4Y=Nnpgbov5XD^;XhU_J?+X-I?>JG@V2|5*sE?XCfWIAQY+;8bor|U`6Lp{k!l#W=A0KJwOKbDGP?$+g!95)q<*|khMmwN~~^ovsq@C9Il>RZN}mHaU4uU>V$M6?jS|I&Q_WuB7%CC+8rr(-FX>Kls2rTma38IerI)={laJ?9uLbXM@Z&^GIlTT?7$V9x9fZh0=<R3++yL>H}Pi@B)?t5R2F?z<a8bm@=NVM@kRI?FQ>@a2psuKbP%0^<-)g(k`%JM^I;#a04K5n3r|v0|wb&_JRC%D{Fk2U-~}c_<n?3@oIcV?MyE{Uon+RLvchn_MUqPB4jGs4A1qNo%2$O;g$7bscEBAvNm~&emb2o;C?%AYOpbbp5Mk+Pe7bQ8gI+vHzfpi3ivq;dW2N5>@1O!)x@xCgie={fW6Ig!LFqPh$Re1#~;c404=rDHITLx;kD*zgPaRDnkB4Omj)C5;?2ED>8RugSf5Jgtvi|o5C#eY1k00ZC5SZ8WUMXd~N>7pmTqB!-k^wD;|C6){9iR1JlE{J@VI({X3VA-?f3jjiT&ZMch*OTI{C%;$VkDHY#(Oi`K2vkPu0|ixEv40r7Fj03o>NETb%zZ<4a9sAgoJCp3*X#Wk~g#W@k3J>DhdRJr7UA2slbv3oruB&_X*PenVgRxAHILtD*H0_Tsy(YA636>TOMhzUOg1HhWSba%7G#Bv~Dq3=-jmaMp3`3h7UKK%G%E+#*Wv%;W8;o@gue+H>oPG*3meO{yo(RSSIDf(;GULmKU9#tGqQL^~f9PWyD*jH9vBN<~)J7I-0lp^4F?t#|lOi#0OKTem26GjJ6cZQ-_C=6E$H0yBsReS@|jn)Qf7)X*9^26)&s3orjHO+fz?WMs5qI8sVpGTps=nWVj%*Sz?0mS0G;mM0j6^~H6ipH<aWO2lo3A3LFTwn3=gws~-Ey6ht4jGL%E^7@7w!qKy%cmDRaa9ce-A|uipfW$~Ga@{MxjlD5=C-{)m@+8EHNXaA1XK2+aDWF;TH7MEeUC<FocjAw85q08wDWdLNxIb2_{Wg4aog*sWFD0z??J;dPY3>7y<9@jOTE4Ej7YZ-26cMmpEdg8MT>3z;61jhXX4aJLh{Tt7oRk0`y)vB5Ny=d+%nz0#LbYDr~0pK*?C!$;b@bu`06}!P}kxxGq-{lj#Y06-z@IT3H6Mr=<pSu;lp@qFHF5~l5Mzo^+s(OY?88)Ea0>oP0jvS`A4!DX4|~rJUoslZ#NUuBe^P!1qY?pbzvy{S$5A~yY6`zg{D+ayI7if(&@cTVGtIKq$q)rt4Q{xOwgcRxXe;<NQ~LMp!^*>AgD?5hGSbn7d>kbY?9VRQ?`{0MiP%714EK#Zc>GTYH!qLt3$A?Y}~3E&5aF7n2VchOlTy?HXISgX^9xV<6*xgzS1PU)(Ta5h;sFSQ%|P*?kM@gV3pEg$hz#>5@k_%0a)0n!kptf-?sYkikm(C!To`*hJn!M2D0L?YWn;xUwa1^Q<RG>rDPK&yi&AWQkn#bZc!zVrgB_RHtf>}z6G)`q8G@31kwCP(qlNazQW;-$US~*eG8r`@{qXTeQ(j++zBLMkHKYDV1PS;X3au#UH#GHdgWkRV&pi7L!o)1fTf}ys&Q{wg(BZ!>I#ZYk3fjC77Ezlyw`<<!iTSCf5r-XN=_(c7^e&FWANu>u%>yqwzL5~ZXV9fi<Tk6^U|}d@uyj$tWrVPJxXA>eFf$TC&<>baqdd%If3EdOg1`gL9GM{uwXas`QUyMuzT4ZdM8)YjU}W;;5rOpvm)jv!3bp^4?Fj0C1fxz7d)SX^=SwEsa15AdTc;>%1ocQf_a)MVgLhM&3YQt2}cXFMjSCgN9E$lXbYhT0-sZYa=5!`V##UI%85^LplkXjSkR@3vt`a7jQ|dK(3pRhMYG42lEC7ZsyATHmT#WE<8{hYxlKrmN<k^o;U~b3R%jXbhszD0t>>LI<G8s=h$S-rmPl4(cIq-O(s0=@=;SV?h6VrJZ{qx9nF~X|U_Y9oFWTg3B14~Q;2gVgct(LIH<023F^A2m1A15X`<i0<%}EA~JT^+RZ7RB9y7k6bese^U0yEeOzcpihOCTvGE+EbzH+vOc!759DSe$#S9tLGE0wB)z1!ldQwmThui$mq+y7G~@&)jmI^wM7btA*5ye^%2&6&2Qye>{Q|nao5bIK^EKhC3s+<(k^uoH`!t(OtibcgQjr;6JFeem@r0G+Lte10G@j3(v5}A?o7tCve0(RxQLPaWP`fc~_jRA{whd_QW>rkiKBBii_8&VQreb0Z~FHjN79d4E`wu|B$f$;RSwj_T%AuF>>&SOXwVF`S_*%r{NQ=iV$^LS(I0trf!n5Syh+1n_chPkTQkJzb8E#8d20)?Ul;Mu}DK=qw>G>@6lo!&Ce*SA%7P^Y#x2VQE8LVGegGa?dAOtFY!9%j|HMe=_>H4%Kxa_=G+OlG<Na4kff%M&rmIgCR(VxVJ@d3&_VbT=E&;2D?rDxk_Ndw1If@yGe?~rvr5)whXtpN0^lOKsxy@{*y(*}ddN$dizSc8I%8L5y^aW`okz3<IC!cULbS3}tQ*`2U<qkA2c@B0uyLS{wjkFwHvP`BDZ-0X?6}Q3KQ(o$F(ym%9|U+g5=GmwF4gFe<ou~Pejr!^>}VC(=#Th-SC6!+1>KRjUlsY(+y(yu0L0zfT{8v(EsW@Z;Cl^*&p4K!R~lsR3>$pecWs+__LoL~U$TIM<*O;N8`cTJE>Sl9e?l=Lf4#Gnt&^=9=CZ>;m80Rj$gTwy?^TaQ{NXsbgVm`oAy1h$Lj>h@(=$l4*hvoMQ`$9t#EohNafbZSv+LRlFnuGXn`_;23`hx&Lk7LvWNJNwM!`oqlRIeu?=_wEC}Pklqpiua0=AG^Q-T+(7X>LQX7>kJz~4=03+AJ3d3C%}!qk9F4+vVE;Q-7T_Z5~32{m+%88Z*i9F5BBdpe^R-4h~(mNO6JV$VPIU_sW9Ix4TD2q=;~8Vg5Wy4a*}G$E`~#|R=){oUjKGcrFQfVU&581IbYOzQS)*u@j#bph@m6@-rA?3&~_dyXguMZ78|7x0?Qlx7T}cGQ3qwWk_UvE3l%KIJ7dhglJcGm98_)yDV<O=yILD40Wp)T0X&gojGw<0KbmyB?*BzY|cX$;xRTgk9Nvf!W-r8pwb!2VxWv|HTJ%$dSK=r7yudRiA}sLnL8s3FG10(KHna=Ve#E8P4vW0c%txNbM%Dt;!`UtAiQ;GP*tVP~>hT(nliHWg{4ESjfIo00UP%DE7VAbG&4EI~_X`RX^mHC{!ZgMS8hI>L&r_ILCp4)&N|{Qpr~wd-(P(Y7anQ#eoarICnd~g>>bkJ7fh2{k!!0Qq%lM3J%6rjg)DSpdm*1#Te|c9q2XULM!*G6yPw%(bm0B9{okFwlBCXx33G;Zse5!WI;28QONMZzl`ST*<M2R=GPv-%7y<1<+Rxe;9?gbeHJj+POQCIhaAgewx#T`sJZ8HA|DLAh@_5}`ACiGC?%!@dT|m(06;##NYBOFW7c851M*<T&7Z}d8hwt-#yStunnWVcwZiM?>Xu*B!5mN?lm@SG+iI6%V_*^~%fW+WYl|ywXx1UCAVjs+-ajCB<9N;_EjwE9&}ckaG@Q-MlHRxH7b4pY+o_&u2wJ!tl(qR79^3>WBK~2(hGAMQ`0qThZk%w=kiu9wM`-az)h7C)Fpn!nxjg!+kZvw-3Z}(``d?8%oW*V#?Vvz!-;XFuOg$R*UPKEUQUU$OL2OXr8`ucDmjaQCYR~!e|NU~_(7AH;>Zn{mQgj60`eVBWcI##?rWnhZkF58F^rw22H84=JSE@2i^EI)ik-RwrFt<alr+eMFdiG~;>$b*K!938!gJ&4+<L7WS`{#^XpCrd~VIhbbpjhl@^(7a@>jNqsW8y)d-It}Rgv3wcA#;<KVZ3NpYmbl0Fs8DjYTml?vT<wred4<Dm_w!*#dk+P#_vuFfFh9CVRN*Q1oK@j<#w#fG)8A$!OL@YyORxgD+uE!#dslk1_OSG&DkFKfl2DJ;O>_$^mH16=P!}<Ew!r<v;rJJDqlfMSOBo#AT)Q|m}OXnWTHeAV~*`5nDvOz*z{d7%uT6nbVbO$$ZP1anhFZcU7FFPk#Zy!Gz+);vdh$%Y|3sUIb)oEfP%E@?np*Ai-g|azOKkq)Xz7->n%Q&Y4PbAY||Y;1U0B72|P+1DcgD;_XxweaJlLMXiOiK#VQvHgV?aBd`Jh7sQmnA)6&yIU(nWM0c))P8A7f5s<<jej}q2|+HBd`qC1vATa3eKBxq3_G*|L^K-rXzf&}+OsJYEO-)=Ay@S~)sVsN~{X;%%Kxdd9PD6~`2a$)0#g;yi9|KWn*lGFdk(B_2pCh|=(j@h&MoQ9_5;V}kMVwLN_Q+IbFr&xBT*@6l;dc!qr@F}zp!u<GZBaSvP$ov3i*>|cby1EGuWdyA*1IS71vaoza{e%WDeoxIggk;R*2fQitjCB?G3x>G`hSv_?!x=MR9#1u{Nsq`O7>)s1@Z1o@i>&5&;Yuk~W!7m`jm?SiDiL$y61lE7MXii7z#+3PF4-L(d2lF2K^`VAN=gwCii1}urx>hAA`Rxt5l5E|A=}e{tR-f(k3AM_8$-%c>uaMzH2%TNq1%GvRHC@FiPj%X^fCJD+l@<R;e(ISVmCHP8_>A>LY3(G8__XCIxY~Th+Q9eRvr`siZ_9Z<30hBq|5W@s=u%3&vRtVTc=1O_sibq6+_6l`{g2dKLt7gA<t444RnSOo~hT%E8B_v_<sz=VP%~xRS{q9llN^5%71sUjaADmH~7G2vtL!5@dh6|+=NvcB@A}s#kmQN%g!W*+5Idf<pBPIKw%D%T3{1;Z@?qAlv(}b7mwa)VSjB5G9#@#fP$UE%;bncp{o7aNl6*TGo^X~I0j3tZsY0(ilp)?nKIDdWmX+5=IcnRUb4P;Vu+LgOeo@m<ezRWUOj4*vf8#dbE-z4ss@vmuO1?L&+iyGOnD(*#HM?=@WfZlow2uulMNir8|L~-7$hUalv#K4s}Ny#+AS)r1Tnl(27ioIO9($9vCcXJy)j;RW@O)i{V^GBPqMp*1nn{y=q6|WYBGDk%wV+r=Xk_-LVBe|9jiZ1uk#%+@%XYf4i69~9SwIW$>gu3gZh+e1GhCzT9-D#*H2OykLX>P_SbY7WDOtT7YOa<go{*nhLCuS5Yv&CD_02q5q*Xg7iMRb%i=cR?IUJ07NJCytaxj&z(AfL;E=JJ;s-*GwGyl~R<Kz6iZfC9lGr5}(*BYs%{Lq1hP5c5Ie;SbFNMM@F;9qQ?qPq_-GG~-_`td>pAth4_dxJvyQ=>*wqV|4cV;qpME)9tDNaT965JughjQAaXOq$%J|s+V<0!A8w!t_Bq&;NN*{#LgotX50ty==gmPK?gzt`>Hpp>Y;dnuo+O3hXM+fS|tReY`?SgQfADRujNaE!DkGS$DvX{m;Ph-Sw$CQlY@5Od?X<=BYPKut0t?JMjqnz8XVqCm4<oE4&|zoCYuF;QtCwOR<%E29iceQtN>lK<IWqswJ!idn(~RQ;HZIJ&OtsBbf550(CwJVUL>AKtAK*dKa;9MqfDXbpU&5;x;sI4a>;uTEb((TdTSH%TgHGNx*z!7l>ZK@Yp$UN4f)(!uC2&_d5Abeh-}uzec*qZkCQu-J^VlH<B4ipTK&jY|akptcCx_9kkYr!iaUNx<)38c5MYVY4A|?%4+y!mVVr=!u)8R%U`J)I=1Yz+}SxQwNUHQ%Xc?`GwcZ_A}J5#Eelbk$;FkBpgt7z8?}FA#O>SJdhbuTY{9+t=Rp?Q&8%ug!O!4TILY$HdiXy^6Kh4oo=<r(zhTV!NNw$!|KD1CfI|tOx%e<JeWoA6)iILqIJ&eMOlv(JfI7R9>gxb8X{c4m)Pkz0D%s;HyY0xnTE*7vfE?~M{5RWNvpVk41NgzFK~TorTn~JLTvJSfO*c-ArRLfD#{KHUNC&D<*2UslFSgj<LO8^KU?9#;%1<oDb{+Ijb9)^M!+6*4IoIv&$((V3K&Xl$)&-K^y>=}U`bY|xDOX2J(}?XKq$r8yH$>Opf*iIjZK4JrM#xKoqF+A=HTsu|3~;d;XpudPi`I%GJqMAl$oc3DrWU`J0pRL&y;=LwAjUnJxc+~BE*1IaaGBeK<KH1s*t=F4a;+il|?GwiciaphN9NU2ys#k6KLq%gPQqMXt6j+-#EC)kydUw2)A3K?xR-A2v;owYKCMk5#*GGU1Jg-;rpYrRUqUGB0-$tU2waz5;7_6?`19O3D}B1(&3T;w9zf72%8Y%YLOjjI4IL6X<HNVi4<#PV$3cOmBhk;M<c2={>^C;FMG<>Uta&CbWMDBuOy%ze;Vwh#jw$(2PDZNbo{>Dw)R?Lej19OZ+?SRp@lytNhU-|s5A3;q+Rf|LPuCUGOH(N>gS`XpA6?<gkRGpbl5LL$*HV>G3IojoQzaFo9H@lncccpbC14Y=WP>_Sz=BUu+x(veIqnd5xVML595$?Rn4PMHg(@jd8~i422;1dAO#Y@F%%KL6~2XFfoibw@ZpQdjKylhB&nj*x~bBa>J79rOAY05sb(QFhA6ryVQ9lTHnwk{hn@I2->(y4RZUdhcq&1)?l^^7fI_?2jK7z&;|T!wYe>=f#etne!9&`>*v+hNX)a{UceS17Z<tuJ0_qni4<qdJFe{?<e2P#YMK=WI<pQeJ7`UEFL*Vg=8R6$5AYFu>iP4nJ4eQ=`400$=@X@M(@WsW94kNh`NDdJ(FZ@F|5F#y_2)N~AQ$eL%f=cFs4^+6KtZ&6(jmpJb-NLmL=|=Tv$G5oH`=)XJK?qTEp=B~5G}X$(wn1=)qsxJN=g1JsU2>Xus!_-hmKPj*fF78YiW-k{-)z_`?4^&mzzrB9(W{w!FIag901W0;79?oqE3Xs!^lTd&^E^I!+b>POl=a7!j@IpnY3qrwNsukm-;&<5vgQ>KH>`>qlzEXMTc8W^_$bSpR@~cfx|U&}CjRlwP2fQ!z$1wgJdz=6|EBAta^n4#bW_rBEbf6x-vvkTTL+I@c-}Fk^4|b_tzz_iv{vlM->zwWwBxAb({!c0%upjcv37)|;}D|&tOwf3Lmu+W57)&K`gT+R6)3nSH_E(M<)Qs?ZBc@$RyQSV>ua%}A8PV9Z9=-@UxxFD&KdpAT)()UM`9J6J5e$cQ6Fy&sn|&J_O`#lu1Xw2f?z?yS$YSy0-lNbmx7}W+bMP=83%2{LG2h!1Q~QKWfo0W549iAcQ%DywBsQbia^UqWF2*Zd^a{F&8s=hF-qPrsJ%}#2Wc0FMaT@AKEi9S9FKkjpNd9=^M9T&LHpOqW$q(`i&dIN`=h0AVfzy%EsL~3c)=GW1QL**@q>eMy6Ixz4<aIXT>-<Tezg<?g#VV^yv`1z93NW}%*<Kj#xk&Air7}-&dgcM?L!+m6y|AfX21`8u4J-`vOF1b(znMhdqM5RkeXYzQcG+%xB4<2<Q2YmfCVn5p8TB%ew}XH{1M|Y*BA)o#+z1kGGQ~%e@)%n*X;;appx7n|A;qi3RPi05j%sbckM#J!%(5a3gC5Mye|Th?6QR>67Opcy=2Yf*LJoETzgD{9k%>fNz<0;I3=ZyI7iedpVS~y#sLICG#!MCZp1oMN)`Z~9R=jn4lcIIR}-XR$NPa!cHt25iY@w@LrBnmwwzIOP53v1F={fk=M^rf#53!vRebous<9;9qex=+>cH0>?l55V4|~;Y+|$2BnWp9%?B$OLK=5)u_KhN}NC*OUmx?9sMH#e02eiI1+@@hv^qsu(L&!3!l!GG&NpJAqe09nlZn=g1MB)Mnzzq!X#F&J{E<_lHUlQmr0eR6&)Syl>3@fpB0#$*vZ!^t93{YRby@F3D2JHiTn9^Qu{b)Twwz{n>m}w3Vj}DrkP!F#lH%ADC^vn(nVhHkxJ#y|DU%LywvKtAo<lQy$$E&Gf{8gdk`{TM`oimg{!(A7M&HRPB>n>P_d<zulG!RgRZvwg2))KHz_3qcdRCtVa+g5bU^ijaLm0$9{=No=Ru9XPsM^JFBua9q~_q#wa?1l&yK*=Hq_QKGBF(N&&0><Zrmxi!LHoo(sb0sd&NZ$$sOY9^f_=3B*&a@8^;RgTLzj5YNk30gA(ik+BazL1Zk8en|qLys_nkUpQTX!N=Fl9}9w|svzZ$yyGHEe1;^)D216m?UJs{$<I)!SFJzmp;~hYuiVscS=e_nP$RlEaP(P!l;6`pev<0mR~rdspaZ(h~szLO$lE;g5-?qt{SFX@(rpXLKp=OA5tcr}fEzPyp*OuA)EHkk4rH%?VscTr+pNiZ{m(>}`3<3T8G?qxw8aCNmsT<`#(t)>My)OJ0gLi6GLi7fGE-^00D=o^rwHBN9vske@3M&6@~)rNsdCtumtA8@g|oD_Ak=8%9KDme%pK-oeqySmnRc&&Vn|$dIxD%>B(GipH>SQ?yrCiOB;Lx&ot)WV!%XG2vqQF$E@=<e8E+dQM~h6d-sbJy4Q@D~P@yx&T?vaS`(IJ%A1n(8LAQj(9Z%Uh~XK8+??xBv@wMcnBh%pW^!acaVS#;OT(DWaTE6nvIT$UXZjwoIH@s&tN+&j2jG+34VnPlD(uYF2zPKaS(P{kQ_LQ_I5rx&$L7a5llvYMG`Yo;(~9mtPl?TRYTetxPr8H8P}q0o=cRA`PYSjInzhi`<yPK`IkA)aQ>yQE-;OtJ5gBhmyGa)bL)Z^=ReplHC}Oco)cG>@hVg_<WNP*R7yVus8*E6duM(D&ioYTL#@ok`c=j3r93y0-M6?bL~)v6l47G{tKI2G$HHQpK2x24?wnweS#-wgG1b<l=k0Cbe=837XssrC;hekMnoLA_thmnE)N*<?ke-wQJ6^Z?AwsKe02G_5{uM9dZ;C&yAY<5aE~`R-siMck-0)=28iRC{Hd7lGvU49w(Sz!(n8f%GQH-8^TAV${`?O%}G`C%J$ApVYD23Lv`63(->f{sEx)jpL9Z;s1O#BSGjB=pP>&mN36wS<6sCkz-cotEjfhp{68zaB&FI{E4{JP#`Y8DhjSCn~CBnV6`a^UDAx&DY<8vqoIL(>P56V&+55!h0r=1@hyE0wTC9v~fDwo@Zr0*7LzXGXHY2R@GuIKeu>L%h@pYHE(D*>R~`g61R{^aFs3X(L}ELj4}dxjQY>Y!P2MYe%a{+f$MxHq_&KJr+%vX}FYBRJ%8((wm>qgWOj-OjPnK!4zor9I%jF*-bO+T&to5LV4}vgvnVDkQMd6#q<rkyA;X!c-A3j@{Ce=bxIgHX{5~@+j;Pq4x2pxti*LptpwS}O2#zMz-(p^HIt5}(PJ#F2Q6|JTyKzT#I*}n($ZnlbLi1oBzx6za>`7|;D1tygS$X=^6kOgh~F@@GDIT_chCm#y=b0a^eL*Jrq1}n^5Nbvh;gJ_8N4+vYft(91yAz!;%rky&!}HqxpQVh6IVfPLtHf&Ob}daoWQk#0$d4-2nx@#uxz$s?@sxGG!n6{0~o;btrnB#HpoFLduaEwT{Z>k`!Z~JRCJz3(W!7Ah2W$t0O$zq%%Ou5Ta2O#lNJCLR)a#|y}5*l>{l5^{r;!G+=5>~a4?n>J0l|wKxp4v6wqKV2(<jM0VUpC)vwH#4M=Y*Lgso&hg^w*e$<PQJWzj7<mcE?yhZB#0CnMA^LUb!g2G&ZD_#Lu32s;S&n92E<bw(9AhRuGiCmYCYTxF@)CJhk6{QbhlGM#8FGRDSYy|_}<|mdkFFZiiKi}{UERQV~06*Pw;Lv&2UwmPt7jT>NY5;<cuV69zre%N{!1yHp$THuH%GTX&%T_LamBlIR4IAz}M%V%wngu}~HqiF7MEqu$w#pi|$bUZ+0n`)PRGSKDf%EM}fSmUURSlVkm(WGTeVEmr$1Z?$cZU~Xam!Qi?GZZkZ3v>$$jeu?-w+{Y$?R#TpM_ddQ>{(W8pc1V7Tg|n6D7G~4B$WjQ!Hz(=yk6>if5vmTr_E{m=t_C@9I2Hqg&gEbUN$w8!BRm1i|@lO2)E99K=>2E?YaS0S#}|;99p$3v?z9DctX*^{q>@?-IzvjB5gdtTZ;UdGn391g%zj60q=(4kI!C*ovOk@%u=ibFfU7V&0M%QaCI)2-kA*L(tEVKl0;&OyQd;7*Yx2E$C4gy%`evL&zM7J?hh8g!G0Ac1kzXhfoA_8YV!iR3YZS-;`wit5Zac(a?g9Qd!2vI1e1Ph{A`#Mt^Br82#!N3C!#{QAH7UzS$2tV)mrwiqJkV)O3qVn6cqw$dZKrH^bxrbf?``04r&#QMr9?R{f;3s{hCa+`w3cl<=aXVrnu#-u@c!EF@_J$_68B!y-ktN_Ab&^#1Pq&Do>^ch!QZDok%-B&R=$Y^%i3BC|<zWqhm|^^PT3&ZHVC=oaIq0+q_TGBRo$LfDaGmo@=TNJwAYyy7y`;gNFP|3q>qFm}_(fo1RW<G$}M0b79nwtPbv0-Wz)hm@6Sz^ft0mRz*23|7UJ<0wR&&=}dQbrKK$3HISPK*meGnRd7?#E_n%3&Sm!Y<=RtfY~*`3EH2qCiP~EAJOLxz8N;3dGqSLm7>^L?%y|_#=1;w^*sHY{CXM}Z9l`~4a=v6C5~}jfC!HU4+3^|G+vwk*g(HELKFhI02rs(la{Dd|0_QkD2dKK6^31)r9~hFsQ7h<OtTi5x6QjUCoMix5aQ1A^Kui}92?sL?1xUW8jJ^TqWdK&Y<K|vF|9fD@l#jJCid__mZ)l;nsn<d(F@Q8kL*YwRhF+`5v-WVXvPlFjS&6`-x3s2EqK&gSWNlLRDGJn@pPfs8cx6UD}@OzdPYbzAECA0CZntZ*;wZZIBnrGnc^VUmSfWZ>lDEs8Mm8zDVW(VfDBi8KGN{y!SZK&HK}rtGv65Y_>FaxsJHNxJ1IUR^$fy#F6KdGH`D+_TR!>W)6TP!($ELkR;8x}k#6~YRs?jU<Kainhno;#H-7#p-DB~-5$E+nhwcm<p!~8O-A5EW%Y8>6(pj0){+Q6{;ihR4feCM+fXl}=vp4x_K65C)B@ladd9eRzK6rvy4AgI63hm`qxpr+nQM~&!oqr;EEiYE(QXLu&y3_I_GO^IPVZd-|fu?XY*)1;C#BX?$3`cGhKVBejWVcU($#vs<4KGRH>aa-k#T=$i9oFW9SWQH)@WLI>vx3r3rPKaB3MG_V0LJ*UNiS5U?&0Af+X4p>V-G$KbVe+Z#BR|eF^hVJL`A2&OZU08*Bph6QwWZ&4T}X-T~#N;8E<h}r1;{xV@<+&TxaPdVhBNF>%XP?SLhG`jxc^!kdqKPLHZ2JY96Hv&#xTu2*V5?9#9fFp#{<ipxp%pRRQ`|C^n+KMHkqi!|(?B-yI822`~at#R5$->KM>>_EVC8ZtI}dCw$2zEcg`8fjPL0T_8*C6d>;B?QGcY$G;^Q+#3L=W}Nk`9;9OkOm-SswKBke6AnzuAu=<`G-D1SYz_JJMFO(&4!tm9zeG)zh$u5aG;HO!5#abAXe~6fJOdLhkW}oraR%ePJ_Hl*3K(0b8@lnYT>((h2|2tTLdWlP8~$bcYDkMyC-_3VSrpo<WC2`uCr?r~J07#y7W?gTEmFm%g-1-hTr(pHPl(G$`Lg(|;QsbT!se|J4UO^@iw)5zA@ZFGU-;z#uZB(L7(xBvEK-y>W&(B15B-fNH7+M&;<Y$=iAC7@cnI?nq(6*!F10*J06hjkU~eWVj;Z?kl2sn#?izu_TJfsBkKXk?mYImvH~ytoU+!%6>H3LWV!PIO#%n)MU@ZPTZ)l*^_xtGI5?2i1OEwd+oH17oIS@NsoDjXE7`7Tpv!kYtJAnWj_My-&hPF~Sc0pC*$?r!Tau!J+wrR2Q$hfMBObrL%RbaRb?<(Cp4iILa?pJ&Bq95I)9jn6l(j34ngSChs%EQY-sSNi)>?We+sPYxpHTK?d5cZW`Q+Q^O+F-06AcLze5~&5%q|6>cc916LiTH>mam7&}`iR%O7!~-cZ}y1gmOEl!YaPZ~SKGlq8jp>3z|P;?gphtg_JtmxdsJ?Ek>KQm(0D!yvKYrqMcA7LLX*H*+3>}{>fk0O7t|+uAO)ThqWAlOQ&&G=&ileb3E5Eq*{W|<@$*DTEH(8~tz~Lc^9{L|6oraAKK1u=m7yCm3GGAMbqLK%Kg6jB&886z2D2M;FRmOwHO6|L+wnp$(+<&4B51Ys#Ig#Oy(jrM5JytZDQ1VDz}g{D3+Oll&_T+VHc*(0w(Yk~qi|Cp>P-hqiF0!Q+~q-DGIfXH_+Ag3IU=WBL|Ra0kp)CQi>hnK`@y&1RYhmW8^4x`V5enyXrjYzmfdz(uJ8^B>CE~A5Wwi13gGcnEsj(kIhl!>*G(bG3|lv?-ID;ytL4ZZ<Ri$TTX7;y>01QitSUghLpS&cT?D=`3P((%@VhwHMRad{Sh>2^HztqtR9jxj3rB9LXebUxcA)l3)^H?N%x2cZQjRJlSharGJ<-2t!@KEq4N0ZID#u*`uha+-9p^~F5$jqYj<%#v*7nAHk(r2?D1odpC8fSC{SgFtg}7O+ycj+M4}({bhwu`@(r48Wmi-WG2&-5{@|7?oB$bIYMe+n;2P;T7xgbhpqm8Ycp8#Vx;`mT+4~!c9ofN!Y2qWG^4B;elBW7hS&MgDo79sw}yDL2-VDPy%^%Sh^?wW<BN)_cwFfyDi<f%tnnvNDm-`Ctg8dEUl$Ui%Bt4QB2$R!kG<{S^QBHSEi<vhvhRXKr;Sr`uc^-L#b##UrKQ5U(^T`$ZP*<y%ZTye`S<b!*_Kn+$_F}oX5+LTGwHIkEZ)ww`}w1cmWl9+&1VkiL@lz0qwJ&j|WGm}C$x@4CqaGCEQaOb0*_<D@KEC?=P@1et;^5Y*sH!--9dpt&?T_5%L=Xe<ESEJsAZadPzv8PCsZQql+QkqpFqr%0ooI6ns++tO`;5wNl2=oKG>1xdfcz6T-$u-UwLj=Ok%>nxdbN@s^xYti~2S`BZXjnSL(!{KpZMDjdYFJ1&Pz(s(KtbdwAED{xu1uBgo`K@mj2R+r`>*<VaRCK{P=$2kBM>BwN4Dl}N?BAM!PD3_Vdpeg5Gt<kFNLbq*nnI*LolH|wc_~L^fmcby_-%HDN5Yy2et@G!IZ{##^>C6*}QdM7ZQy;c&tacr&ggM+e4t`f62`k-);uOwahCHVhIgyj96|J>sBxY-Us22hDg^l+<NTRKFre6j<BNyWtsp*>evv&EQ>*OzFinKOa;!)-Kb9K)q|=^ku+*NH}Q~h{*N_n!1f(SBd*n>QQRgST1r=F*sbbxu*#wi277In-S6fVs-8uTMOhSqMju%Gt`(3p3V6k@N{_8h@0ceZ4+0o~w5Y8TI55`UZ)nbeW}uT2`UF2N#WAmUS4{a3pnXDJoLLyaug$9{w;+502CzJ0hCz(sHt>G;yjY`?Z8I(nw7hyCP+tm$v9MFi@NjkxAm}>xwec{|Vp}-QCWP3FO4oP`li)T+{9H{aPgb7uB#y4ybe;%urc(molax(TVbOQM`ncqil%)0NrhgZlMt*T}$yI}XH9l4=UqACVd<a)o>aO0~ZaDs{1s91nd3xdHAg?^Byr3C1$Ar@ebl9WKn1)_}v=XR3U~Y_|FSAEPegWD-I1M}SkU9q_hZ?Tb!(=!HJX9_x8kvTTM<VLkzxSB_Kg>{fKb48(|L@SaAW5W@G9@7$TM^nP4vQZHAq2$$!~nMdwaz+Q->1XrV7@v>9|a&vdH!^F=kAk?5+I3HRK6Ce<Ic)mtV53xktg!>Mu*4~LSZ#!hZIk$^GYKf-0w+MD%-E*twl9&s!iu^z2}=;07VOHGg$C&rNxj%5K*a=lY&-7R3T=)&?%~GRWgWfE2*|#P1<b&N9a(})<$m#7*nt&?Bz)}TuZIBN$>>@)V0_nDmayQT6ZaLV>DVyWYligUb|^-=cKnzd8NGxLYbVsRcWPmua?ndd^!X^zNlU~1s@TKcX_;LfNKa7Qy3T-8I(`tfZlr(Q)o25)>h}Exlq}ZU2ausE~#ad$V0JLn`ua6pt_xwUZ#9GPAy-}w$>1&YEy(FLeZquJXY;LsHM>YDK4X(F@ObR62MX|dR${O=z9?K29ypURjNtiK_Y5>HX3O{AWo-%2f=6o=JL^&B%d4ySK3N)ayW@zOE1%=J!SRkoR_FZ>*<~*XF1xnIZ`E+HcKUEUCS^J4vN%j{Q+)s!N|-UgEAWig*=^U10)hYnLzfuzpkIPWu4vDYunkpX)UdLR-TtX>9jvOLl`<Y{Oi_7C#6=K-v{dHO{=qr)@_|$?!2eFm$r7P-Cm*1`7yh)Ex9!{zt>TMo3u_fo^(B=lfMF`r5?u&F3|-Ys}qA*TVAHF4}y5spaB+wMUIb5<awVG!7MPv*eb48lL-myKg<Ty!K_Z-{l)O>NZrN%|8H`pWVq&4I>lg2sNYCoF}%#cvaA-)N#T_~HA2wJA0BH^CC>HOKg3{(Wgr)t=&60dsDY*nmhlPfIpZt@mOW$8(4phYg8hdBj{lFY7ogE0u{h&4suWwW2dvR?@V&>F%yjWF5`wQ<fox=UyT~}ySK`I;{3Ik?=|Y&Zj?<M9*2o4+#5#2{n|O&U7We5)^5X>nv<!$Be-LQI_cI4HAqAHYf{c{?o(raCHm&CmCLo;Lc)=3s<G&ciCscRA)9E4qm#TCfPde;fL9w_dFpF`(WZ4cwLZ(Op2v;iAic7E(ILR~zk$bGv8aGP-6akYk5EK{_NrlpYI1~wzGz|lP=~~<8MR)Q1I-(Mwb4#h0?Hjb40J=0gzN&G;XS@D198f2U>FOJT)NC#1P<`B{L#9r|Gk9XsIqgeqd_>k^$M7`(6pa?d1mkRp83TgvYfA--rA|V6stXYy3LW^%tyK6v9u_#z8W@qmr{G@&7h`SR^CCA!g7Xne;GUPjVs8evvxlF{3t9*SZGCUGW{DLM2c3s)+%X&<(dgI<l*~8^8SH1eY|-Rre_1(T9uI3Y&kavc;`r*LnO~5E+{-$mP1;+2zsj+uMi-nIwr7&zZW?~*%0&m1Uce3lPyxRUL4uHVFW@Y0-5ZJ2iT8qOf{0NHf&6@=UnclsR`|7Hk+3F`YtlOM80|)O*5$W4Z-#}U;&2-@H8@i6^BDW=M%@!G9I!)Ukfcakmm}6JaO24r1^z8K?OFQxqKJCj8><}d^URm1=5W2%3s2kD@?N>F(t6ZMTH}m0#8`cu3%8m6Gi-Z^@Bq40Ba^?+HD)cgoiC*8p`z6Hz38;2)9(n;lVQCekJ(wfclfY>7LZYE0;`Ndo0jV>6fo#IetxPB_f0$BWy&nL*#laJ35f$^_Ap1JOj$yD0T~+!q@q!t=z<`}Aqp*Yao+RQj4PrB(osvu^&|>CSMd>GQHk|UMFwZ=9b{sw_B+!e20S*+>JC-G8iR!>_Kleq+>a@MkS@s<v&3mvDU>sKZJrJa9g7zVK$^OAmwH>HE=Oqy+7mPV-EG6dZGq9AV!l<WSfTdbMkbJ-3RI0%!5K~CkeFQhlnex9nS5+wDn$-03?E)L5Ju7)z)VCYGS;Va*ikakP<zYQPxr(CB*H28fp(Mm>>c?lx9Js+iLViVybJB0+asIbl%@Mb7D<JUB9&sXH4Lh_&Ga8Epi<tPU#7$+d!yOA!G>mQIp5sE7-Vy~pR0;tVL2Fk<Tz673{fqQfTK~nW0aZWg3f9w-sxflK$o~^r*~zC0)Ns%Q?()6o-E`K8)nD9S6KOuOt)B%z+ClI>qSK|);EZR9{%1QP_9<d;(=tEXu%$2TaJf{Q)pxrhrV@%%?LG96i$*qI{cl-WDo?yrOlH{>Yj1opjQn)y+A;|mNQbT0;eZU@}0O9N!fiCW^Z+eC}W&DujAvY+4fzqjG`~eZ5`gWt!NziG?PsL#^I%7|51#PL{xnsx#L-4q3c!mEXg|ZKT}wln)=g@F%b(hB|S4=^EDjYRl;B2$G}F!<F3B`cKoRD*TFAk#-MmpQoc`gqbzm5u?Gv~jZbtdXK6nYyhS+y1a@BtPPhrpv}nB7v1x(tb=wbndAETu?IQxpA;U^4erpKNYIvX0T3R_)C~|x>XSJ)a08%1V<r!+?E#zKN&eGscv<7{agaZPm43cRfC{LVlprS~%j6sj{i1d_j7AuMTjowbjABdL$!loRpVrM2(21Ji3s~<D!wKVar?pyxYMcNNCVud4KZ95DzM-$%t87K1L<E5sm+n3U3Bg#BHyxR%L3Baaf2{KN_@B)Tf!+MGv+DeK*LTwU^kKtBaZwAV-PML9dYq~Nr-b9Sab}D~1jX!|@;E+3pvj}2u*@e_X)VrAOl@F|9O2zzTE=cw$9g46q1TD=kvboP*!z$#>pkJLY$Os?;rw&@VF^NfB`G)mX*-+WTS=u!J=hQON$B{M)h=lq=I{hh&h{q&6oj!xPJ+_gse1S@wi<c6NQ94WRR|>_~U8o86d<l92G?)hpmf}J4lh3ef=fx7VLTxM!Zc?8j?xXHA(hJ50<pG9ETf5yTSt%WI%q)E!kwT;IeB5vArf)HHp@|}9;j?mafX6$7I5!M+H%LnR{A{TO;C=@ZM0Cs+eDFSTvvhj%C(8jj%&t3LU~5r<Pf->gX%M-VeHYd6NS=xCU+as3O`P7>oC|}<=$I-_nhh)eF-Ojp-}GcLd}l~v_72)9PN5xxR17(7VF6SNea~&UzY4ruCxSILxZxK61Ym9O>O8d}ym7-dNc^VZglvVsYsJ9*aVy$f@<_poy1CPeRx-f410Kh6(3T)sz|cY$|0F8W(D=LZ0NQKn?|bzon7aAEF$pvBVl`>%5LFQ-(k}y%YX$W6`JUb;bvy~9a!ggM%*7Y6N-hpqKCsRMa%NlhY_pDGO#*|Soa&<R>tMPL<gOw*Tx?*{aYE|Cny4nk1p4>o%Lik1d|kDt%hD#8RVBt#N4SWX7fk=YXuLCh@`gZc=MIpGIPBr<<RCNMCsup9g50phz-N4Tejmr?`eJD1^3yb^5Dgv;B{~rrAOSqE@l14!V<d&&kJapT%3mlh*B~#bU7?<R{&tYbwDE5LA;OHzQMcSK`4NO2$i~&hejx+J)+iR3`{Sh&1dKPj@T)NT@uCb8As&|MW=;;qNSvrgfjwhQ1e;Z3Xv6WCd!Zi#p%I_ba(eI$Hab#mRAS0`s6m>*8m&N$+`G?k3@F(dr8_K@F}NhGL0mk`ERP!EmKzPURa;;;O?8{26{>D-23GVhHtjO~QHfo4l6$`}c?kA$s|ZAIRyf3Vt91xEHt3zPGy@N*>jtrsSHs^Orv>~9Jb2`AVtm}2<Nb+?q1Y#YyBk-f3b-z@e^PQahO51VFX`0zACArkA!Uf60A;dsPR@Yn2^)nZs0KPf0B`O{-`%KU1HpF`J^vP~9s_3{>N+IF05T>*#(FXu^r07M$|4u>ro%B|sZa|jtn>Btl`I2vpQBlnT^$Ti_V3()D?8?S=ils0s0cT$o(8+wTCl-^un1x>uSJ6q5$42ttb~q5vG_=WW~K;1lYXB=_Y~6U+Y81Jp7gjw9?e!%7Yl=JU*|T51V^|#I;7{9Uri^8dM{53C02~H+G{o+YAW9c2NEBuGKIIO7aBb(z4M5vm1hzRdxCdYYvaAo^3$b1C?LAa_v3#KM(vw6*VJ=)QrBfCszIkLcx>4b1#tq5U!9fpAz~%%O0gFLFOIA7g<@OGoW>3!FveAeUX5UsyiCj<=0cF|Wx!^DCJ{*>rUdD71W=EcyNjn+L6J3>+|^{cDTvdE^EYPmD|{d{Ap=LDXWb!b&r;>IHm=Ed!?)dqZ%LW@_ng*M2i6QVxC(m%S-AMIE?_SuHn<XY7upq`a#Lk3Psr%D4X4~G_w=?bY@}2$Bgy15-kHqjSzdlSm4|_iHU&r?I4S~G!;xwV`mAS6qNwFkF>-uBV^Rwl!fLn)OU!@Q7x~_j!2+27+`StWR@|Z>@1geZ^cX|+pJMF!8%ho~V>EkG)Q7XC`ClfUA#uzk70>pcZVKd<oVTCI8r$wHe({tX4S8*;U(!~Sjh&d{b?6G8T}lyb{GEd9P>iXfCer+|-7R+kFKA0a?<`nYr;rKclJ7cGZJ7x@+ZPN;aD-;Aw{ye^Um#Rsj%sn3hI|=1Y4iu;C}BV4(YkT?JZ{tfo0+`Ql8-6ia=G6T)dg!Z!W)2y<SF+j^I-NcHlChtz|wD4;xy;8GDZ4MMQ1(t)N;NWVa~Pv%m|s&+o4Q`7)h?aB#H~AC|P)=ByvS;R=d_QCYz76ruQR~7%NZ}7+2Y1LWyq=mw_)Wii+}5Ow|r#->@#=HGih*t}XDg{MnYf<Y}x33?RANNFi5;lk4xwp4s)R=T5+o#IZ!Y=Zj8>snr&6@(C5?g%hnniZ-p_`c9a~vby9$d-NfhT2F=P5iM^=0-+g1{T((Pn-q1xi8$?_WwF>PZg98s8T8^Hc`OmLREjP`OXwL+yT`sjrTkoJto+!2w)4p{!PuUN5)SMRaqAkKvRK^WSYhQlj1}&(1Muy@7Arv*>R*_Gc8_5GMf|R7lVS!65x3Vi83hh)-!D+tqOF*Ay^(X&`kGGNGsN}(HShUta<)Ga?K-71FL96+$Kadh|B~girV17QI;sH3p8q?Dl@?bCN;F*X!M$sEr=~tbU@@tdJ#$^pP?Ld41V&;YG|xF1^fA8;YEyXXme}9G5X;klxJ)3#T>Y^&mL?$O$SL4zYR#%X?B9QcqC)0;_<m^3vOh>_Nzw~5!Sx9ERMGVx-?AZ{b=<98KQO1Qju6O_<Ywt+U-k0lKAHxEqLmby)^FvCgDnhELvPM>KDZe(6h9#<wt4F5bwE}TNTwU11fF-2_f|%4I^>WO;h^%?1c<;gGmA&Kkc@`96BvOL)3X;Xm?tg!@nX%0U@*PZv=j@@9L?%_!fPPEiHy3i05<JsJagt(!aAi>6c{NvVKHf{t-3P=@X+@y*~CIK7@*Ho5J^C8YYx+%iZa(`aPJHiQ6Nqmsq8BfC35XmHqCVk#T=Lx;V6m7U`2DmkFMYmZwav&*jN3jH>QUvL^7IA;Zpxz3AlYvaD=rO3^thei5_fWfz-w0K@&5>W16E}3wxYnT%@R(Sc>yj9mHUiU?sH4;H_b&9BQVj1uWq6%N(2fF%tk5yp`c<U%?uaO9(AGooZ+0IQjwq>$@K`AOPV!M_8LLJ68oq3~oa2#Hs7FmswVFubcfvh3nbc=lMVti0#-J#1BK&WGDjqF?@z^@_>BKX}n{Nu1z)O?Xqgd%s4WrL<56F>c(a!#|cTRI0yxQ{YeP0cg?YLgk5GHd(JJXYuy^ey~k7C@BBb^1ZKlafbjl=U{Q}^GiTJ`(Iint@#3qLBAYi$PMEo&o7Sl_ff-Qkz3<T@t6{uxI%)5naX9R%11=DQ$UOwql--sx$GsQ>050?-MZadfMVt78N4+=LD;lD{%rg$^S<Hh(Kp8sYiO5e@24}Hl{zmb3-Rf6RLnClCpyZv3WNH1ZGda0KX9hmK4ce;fVl6hg^@(EWLzo{NX=q#lAPnNu53gP`X<A54`l`ghZ){luK8c|Et2`PA7bu-CAV86QOhJM9!WvXXA=GWE$g{30)=Ccn7@<45c9?`83}Yd|R=lVEi$4+_Joj_lIFH<v?FFab!O_n}S;WFC@ray(t_%cs^%L6343|B?5}8;n6wN(a>bi0W%br2WcQCBWl({E`&#L0WG7<RJs)geu!b$DuQkHyI@VGOEV~&6}6%6uWrMH;HF_5_+eD#9apjLIbKb1g}1&N9WZNd|9axix?a29i^Rq&d!1BLA7U|p}f#FodLVH1y&%&HdOixfq4VVX>c{Znr+W2qv4y5h#7pN@~3m4u%gAC(Ehs;xTRE8_X})q%yj&PT?fIld@1C!GOJwNF^4x>Qj~SwW(D7s<w?+Uh863(Edmr+Ib4>Tt5fWh<-UuL{&TTY&>+)&ZWd<v+)yAUh!8k1<<?@&})$=Tn3%J*0I?hJc6vQENd`DC<t508*TO>Y%1l1=1M#$h%uYf20KI)EW*rX;hJ%9_Byhx`dn;(s!QRRQYNpme%Fk*hTO<T+4K)Bg^)lGTsSi8k`%VQ_S7q>#2i$C+p74qo&~-K%)5}b=udxYN*BNXW(!3O3eYATfAY5+ZoQHLMlC*evGc-q}aNeYg1xha(c`Fhl@Bb13d3i<@6q%VF-Rx_0~aU!%1wk6PbQS*&Xfg0OLK~Ny?rLoH7iB(Nh!r>eopiw&4ed7q?xaQ!MXG6T|DmgF6}EJ`rD*%h*|EBs%jHVO1djbY=mGw83ByoCyG)tO~L~<KU*}W1SxY5gz)$j?ZPEp8hlnUbe77bBbA?dLV2M<q5@>-dw`p&&~xP1Y=3lNvH&5iT)N4A~F$A`|FYfhy3G)JF+X+BmBe-w;HsLthLP7Hd9mIpEZ-Z6!+9g+oQOVzb*oe7Hp|VPA~|vL@zaksb7kw?LT?);4j!M&-dl+HMxe+645tqQIl3~=^_gVx;4$+{TCn8HTp^<N<R(Wp_%M36PC8_B;d&#-3g9Z!XDzTRW>Ybv5^#NS%Y5fNEy9nTbS0spCiK0bJsbDR|L0K!9#h#5BbiN`Cd>5Vbus@xw&(m2??+=1V3lBtD*@^WSNR39)Wbq0qEwt&LDzXq>1j7WwCs@0#jUD<%h}Xy%o9f((^E79Y8SpPx$}46;{?>b9ExXY>U<^&$m5ubR~htSn3+dkJI{`P@Fl#?B%A}oWtu~0P<FM{$;OQ$u*7S6VtvjdEMUVVw-<@x%Xlpe~2mCp&D>E;%5t@-F7^bp~<xctjg7zCc()yeQ6I1q^f~bxrPYu4QnoF2|4bfEPsw<H%NJI(f76AOh&rgmV(Gar2tb@$qYJCk8XUj8I>d#+A<Om*GmpQ5Tbzx+HJIzXUBy6c}uzEJesLWV1e*9y)`2u{dPktXK%qP&G2hh^PerC>eV~ArEI1FDy+WOLxpVf<hvviIn06a!E<=ORGUiyIG9O4!}&lXFK!X|&X510G}e&aXOq^py|cJrRyL0&DZcaKsrtJvQoDFiCcmm%TtF7EMJ|YC1Lg3d=K=njk78Ssnifs*!v%&3cv1U^j!{){Wfu_=rAbT%)Oorj?C{Eo)`IC#O5LG2<M#WCeMxDb!S_{{60FY?iL^0q3h8dt{jdzJ60O_(CC1KtET{B@W(|OP5)|y2b?%rFWZVa~N8CY5>JwKbw6}y_Fs!H1(4HJbbyp(9;$ILsO}h+gC(m#0&VKtVmLJeWvzpE#tC_i$lEwET{f2#^t|y#=*YOqfd1NqBVUC>iDRetZ0;1ivbX3@B$3YLEf%vY0j-+pqJmcpztgAaiEmOc_2uG^EmGtgtXpRuc^O$fl@qE+tQ+UG1SlNnaIpCSQ`O3;N3#&B+Wc}2<mxy<1LDH@jWNP4eFTHAneffDx+1aYE>#qh8nlV1W=F75MrubblCK}iwg-2K89BXz*3v*6*cM*~*nI<$1B?<;AH0glQZx0^U=?}s#wNQZzWdUW=B~UeHz;)-IKQE3Ji4PLCNreLH))ryY?X3-0VG3LuV}U<fF>+=+(3CM?PDo6?5OSSj)a)bU;P+0-C~v6_GFzcrkt3OZNPMRqQRVRnMW^&8&QKOwSpj*I10~#!69^Hd$O!n{tti@ofz`VJdcL%qSyi5dt$~>U^TJ!MyOJ#EqmfYvId1MrLGpO7`|qe|G-}T8nZ_hiVYhOPX~s8}iex}pT)9|<fzcDnQbUS%ZD_6yquLZMlUyp~Hq;AKQ32v^wV@|;4^wPDVG=YGC4E$N30uwYX7x7L`jw`oP%xAHn@~&7e4Y$`e;i@m!HS3{PYPBC>eTo3dr6GWH9Zl5nW&|Io``TYb<kc9JHbffg~vM&hChP*ktBd;Gh688rXo(ny0KYZ$Piy2B{wFE9e3OEkD(&4w{rG+U3>&aDa`KV$anExsL-yyJgxsyKTMyJ1+A)zuv3TJ&*|Odj@TzX6d-pA$a};R*yx{J65}^muH^}c!a;-C9?nW%AOSMUKg8otSty`l$~C*V<<-_}EM?-ReWphAXoO9a9mpv!7(+VVy}OxVu~`GK-j5G;wH7xJMZ}WFIk!!9s;MUPAYpRO$KyfbozqYQ9s@+wm2WTtYAx-HTAgD))ZbKUA6{wQS1AzBC083w0)yk|&Q(7Uiq?6ws%WQ8HEl-1K~oW;%#}fme8WY(vXqQGXARzwp5tKR0}o1=u_C$+s|)eGkV~W!D`8V>m87PBVVAk4OR}I)gjdWG`DBb$4l8zEnR?Ws1|55>x(7rw9Eep*gF`y2_}oWc0Z7HOm%^y@VM%k566nRyQEvpFA7axH%|S<v{y~-zgQB!KO7c_kY-3nArDCYZ{_+lvJ{U`C7738ck`P3GLT%+oY?rr8K-z1C<uNk>iNz{>>=bSiV>hk56)<BCU}ElE+naDg)vjVR=_hW)UY|jC;??6b-C}#DeH+`a#vOI$*xcgqiXpnBV|s;JFsxX_o4GM$9tVV`>fpIC;LE(1#lqJ<)<K?Kk*Om7lA8tL;mt8C(OmEGOQIl~2CNxM-HGI6Vox<8+l+;ToC{cc`?y%+nMr?G%PRP$EnT}~y3V}Qo@}bPN3}}(-9tKMEf24C5O+vZqf}c~Gbrsb^l*&MT5dMgAre|g1ix($1O$%0%cfami$;v6krePRE}f?aUxV+;TA7Vvz+it<EE~$#>=Jff>mSrSL@iEQ96AknF{Habsc@^SG<?JE1yugF*4yB%6(l3xN%8dXH853x-qb3gt(Qe?C~^~nm?VD<CXtsphoL{XMHtnU!_KglCiKh(pLNpm9XAe~<I^LzS|P+<!oMdmJoifkfRQ;31~l4CO#p;8_s5%>-Wa-8-&!EjMofbPOonOPG3FCVHKZz6WuoS=fxz2jLvfgUN_w)^Bvv1k+WAJTPD%0oibM-2k%Ly&&4mw-#|D6v)cSA`^EW{9Apv-HbVaDKVCh8_lHzp@&Y6M(cm&4VPMY50`p^X*ekZ}B^zeA6`u9kVWCyy)A=C#8CYa7gZn|8ZUtqkftCFkImy_#wdm|qN>9;v=|D4n!9`QGsdBGVa32<_&JC|?@_s-#0m6oT9b~y=uc{Q+rK_|4{mVvy`s-|i3WbTHrATpFS?AdLiKhLu|vX=`o@Q5s`%S#wosR%zGsog0e;Ww$DiKswQJ31&zFElN2L(%HwJ8UX`af-DQ-!@xxoGSHDTjY!!I_T0di4j94upaw_(h^u}72QRir3gR(p)w@MCdv+?$-zpq7wc3?GyN6ptGACkfXk5O56^sPI_?w$(Aiklti*8Q#K9!M>o2h7JglKLCGR)7=eUz<MoMU%oF*m1hb6s_$$>ZF4zd_gL)V={xttmj2M;flwWT;HaE-8)K-@g<0T?Z#3JLGVs&hb8*$Q4j!z|D*C{ZzmT2y|ez$E4p0@^B!e;Pn1xszu>r>aO&ou<JP89*!|s~#M)fu?+FrYiXf68CiLXEs9v%+wHCfD_Qfd;*)UP8mQK<_w9_n6g9H33zeN(!$YVXr7z|as(eQeMnlyy6T^t2Ii&U7%$n>8~WnaDRyq2PAfVKX5DVu5^*f3E0T%IFPvt$8<f>EEUg`rF7|Ry7}Xgdi$V>a(*XAVZL9KRN;&8Z;^{>Py<XwqJylg3V`a}&ZJpT+Sv4+y&N3nS4aFSMJ|eVHu1_=(1My^JpPFsrsPh0-ajBdoQ?lST8laL~N$*x#h~=0ah0wGxxZN~^78!|f+3PnM_a~XR?jfeMZx-Zz%I(E$4i<o2Rm9rl{EZ9%uC?Y}P<l{eRHm#NwPVRr9H&x}C}x@}V#)e);|XkFM{}TLv>ls82u$aZ1<+SGF8!WLVn5!gex<Tux&6YMmR|d)gY8`XCmVusBUp$Lz!4l#&#uTQf-f#X*^2#1X9<D<(sGgL-Y~il%PM?i(Y=ZMIsETm=Yiz6lErUmYh6Ion@;AourQVrYyBIi-+v*&aTg0-a944MW&?(pcqjr&o(go0$V6bSHj|v7_w3p87JlBL*0DHeTgy!>>*WfX^oV7-HU)HGSYS31H1&N1IFN2Q#OD?>B>jXQTZuXdd6y_$0U1^%32;yzbroZTf(bx#g1>cNmK1lqZ&q(&YQPzvCaZy;((1$zK$NVhvpG~&8DI|RZ4+|spGLgMX#Q8+U_LjPl2&;QcR@6?z4y2C0wRfP5qJ=@FJPa*76Y5A=Oc3A>X7NmO18UDf*mrH(gG+4w1fc#D?y|rl)W1+)Pn-!x>x@+OF>k6uBj<C#5P}L=nNU#NRiD|NYblRip=40#SES!KU$vt&5!*1@auZCt)Om9&vW5{WTfM`DzF%0cdwBSB@0rWDn~vrP8pQkDW-vigRG=5s=e`m_sgs{D9fSbXJf%LO#+++NMV_Z8?}YFA^CW`KbF^bS0#*;l%2oNa$vRobkL5forf!>S*p$Dk(ANf_*hpzMju_Vvf3!($^h4R@`Kg`#N&!*9sweYa?K4jo`!lRH=pTf1Jo&}m^xEK{qHY_rV4%x=Q#^4P_AaaNP*lR^OU_qh{7KfAHl$3w%_sjRNZ)36Xga~vTgH@!`P8{G<t0+%c^B`E#i{502Z^SVB`P|_K?ppx&;lYbKzMy&5isJBg6}p843G%Rml=EVhrn`a*k;+?L@=$Gk%|VQ;?=AO-{9()5fjRrJf=(l7ll6A=Z6x+V=a{`ax5v7|OINd3iXI@qmVm9{KM8vj~1M${Q{;h)*XKoidQMyksNayuq(`iKG}2TI5w#5ey34xdU(q!11lv8(WUjm+o%*)68z7m)R<M1djG>;KE!|7H|2{U+BUqLohvy8Qk2(mbIJgj?NSZSH{4d8cpTpMga0k#jE$;Dj@npEA~0uMvrxhte9dPqOt`XCdSslcc5L>^sYNEx_ElyJPMqWvytVCW@bFzh=_96!<H?AxHt<jctv`Q&Sqi%<F5oliBi&da#S;vdPX$Ch9D!DSt2a*j+~Lkpg8y{a;nEl5b;diL`lF{BB=&X_4xYf{Amqjy3KRXJb$iYTJ`A!C{GSI{qN_xbil5IzC`kMN@C3t`6mv-bnW^Yqo^Z-sAs=+K*nBU?gqfgrk<qL$a>DZV|q;+i^En;q65tLI0Z$NAdc}5d18B%64Lci22V)WB)X~FSYj;KVQaI=n&}l~aV)o(NIpbl6nprac)gk-Y_G~*f*1ZuIyyh>_FuU8Lby%F;2x8x-m*)OY2XDmAIy}(=;bh+w1%i~=pCflSQ~V27)i=)%g~1!p?s=znv0Po$u{&J<!!)kHm)95(k4ZiV<OB;JNdztNY8EUIfo5vZfgWLa3ne|Y-1U)%atg6LPCWAcCnI3M~xZaOB7ni+XKxziftuKBP%u4X_<{xgS7-i!d|unE<O6lyACQRE`tw%8vqM>f*_l`yd;<GZS1On7BQFY)9h#!(CVl7gE8UDw`dHh-~wzQ<8k7ZEBT?8f;x9e)p>j21sqC3*es~86B~L?Ew#yAk(2uJy3p)E7ATL!jO-|TXv|^<WjBiVyc&revs12SN<sGKPC<)@m$IE)I&7yAQj2+ilYH2Nkpbz_=&1l|fMVvxi3f(P^bG_O+V?5?aagM`=*dOhY-gdA#|lf`M2h`(6>w1FCd`SX))>P~&fIwo^00Px=e)v9tT7$Kr}2-nV1MOmY$P@V%?^3<j#v+B0dUC1ghwr{BACx$zNKjPKpuWb8za*j1$qI}$dB1sfyL983mO<eC35c--EGQw|7*$4EKs0JDV4Oey^9n9i3*CY1LE`~YoJ_N)aYJ>z*K0eOS_mW2Ptq)^nFHXwLleJuEjucPL#(l)y7Z6#4DUIazwbQ=|Na4IV-%}j&Nv-wx2A0X1CUzLa!gJGE6TvYa;JfAFS&K7i0eQmEJYU|H*zv76PY(zZlFQ4FPvMlDuAZwoQG=CivjPmXx)dB_56qi-~-^e%6>QOMm<ob7Hclo2uc0K-jP~9bAKSWebOoi1bC$iFMv1s!aK$CbFI^tRkPEo&qDg{o}4KsWp1`iD~ZKvq=KaADeiMC*NcH39GXvs3(kVM1=&yfW4PSLxqJk8up){SF#@`mxp<V6^f1Qb+-Y^l<o9GO$^NL^y^M(f#w0P8nRF~KCLdpf|3=O`Gk^{`Y4%4d7JrQ<;Qh+DEye!48A@!`VSr-YEuYCcY{q>c>Uvs!yX)rHA1V$He@+rTAgFZ$FkAGdK9$ys+}`zo0xEOdNs@&HL<tUv~__!9Q`D&_?U{SCOkoGYb2zaX|(Xsux?Y}F|(C#0ELnQ2QS+}c<zul&2pT-tzYJDSaH}IGnxt!&-$SfHl8tJ+AMI#s>&KAb54<P9ma)`U=F7jVy3}Jr91kY2N%Gu3T!tgVhueaO2pVSROYpc!%RiN+EScII4~wJH*?(H?CQg8P#@*0PjBqS{vGx&R}FAp_}J$-Vq?-mSoMhLoFbZ{C93(%@{EbAoi$2*1n(v$EM{i7cP8!G4Rss@G`OH7ML)oMwA4jcfdAud$;VV(_%KUddU@o~AwH_9LfbX;#BTPZ9n&)0HwvMPuMo7iCg>^D`f1^Jat`&E^b)kvQ0~Ej1RdFNO_bJdfK*O&VMC!EEAvuQWb?XlA;j>r!Yz=El-{sGU^`gP=3p=xEZN%!Ndq>k<R7x9c(re?n>)&%-uVj+r|xNaDJJ7p*eHXvg)6N<dWv=(8KZ%R&b_C=G${3>tt9S{T7j;KNW`*YN}FCJ-0GbhJ9_BUheB_gi(J7VeMt^7CaU>+dpyDGkuoN%|EM$(t0qx=nxQP6j%Mte<ygg(f<8(#yvah6O(ZO^0pYVoH1ESp%j?=H(Cj-uPw52()oqeX!h-?Xj^{MLWH|fu|JHLsHYQ?tgLc-FjZp=0_kqFxB}EQmM)_sJ90lq@PHEJX%*km_O1->4zTAeDh)-ls(jT|j1fF(UQ;lA?*D6TiX+kS~J3;qCxE8A9=x(HzG49%<q{`lE8LRAt@{7`(NCr6mqJY_76!0E^fMM|>InUP)r=E;jIxq9=1=tMjpb0>`ftrLuKu`y5!Hv02wB;dyziYlPf3yamge~0P9wM&;Ea<x)_J8upfFeI~8R1CqGl@}gihb|TI8bF^)kTV#KH2l&vg=5e*^)+5H~{~wtUyl3qdla}82F<Ln!*t-k$aqF6@Lu%3!oaURl{R5s3Ln?>Bfxb;R?58M>#Lq6k_OQRC+0#9{ng=s0Pk9&rA9ZoL~JGcC02g<k%T%L;LHKIccGr4{ND8ZY*S$bKL;*`_Wz+KlksLM$`xixSN7M!|vK<xq6T+Dtb%aC5}9QZ<Ytd!3m?x0DmR#zmLYe<kYUdn;-A=!X#UU&wS^~-DhYfT4XXmo2hioo_y!x*E?%IQhJA^`b(^SWH{_-ii*n|+V{S}1FpD|lxSw7ATckVEHXRI8wZY|HxwwfE-9(zVRIOPpU*=mf#S)Ld*HPYbEwuBf7RLKhs85i3?m6wPbGjkVk5{Pm8LRAyQSqWapEVo7|)MzJ6f|;htep)HG~AAQ+Sq3$H97r36i>sp0a6NGWo*O6jk>6<5%dY7_fz8cmt{75XX;4V5TSoq1U(_w`(>Ssw%8>88m>?ke20<c=`@TcUH^z%^;Wp{`%PQ<GWx`850ufJ5GSD{BO&n#oDZ>tk?8rU?%Lf5`v?b<fZDm>f*uw_(XKxA2V-k5tSI4bO4u9jsQvPAu6-TbP<LDT^1ZmUPrkFg;OPn&&g%Y7L*<*`zK`Xc&ZC$VSqEIyxiwvu@`Ja<+%E~cxqhwwR6*D{7Ovi6@b^$3p^M9;gMLK)#~3vKNZc9F*EZBg6X`=hP{m3ASYdCzu3($PE|5=9TOwhgk|#NtWu&)quwC-rzhufL~*jl7%_thTFEXWeV*bK-zy{*-`5u?y-F-;#`{8S>Q3tnUf4FpHT_}`W^71CCi-eAn)6q)sWCLa!wKoCZ?J|-H@_27+$rf*1VLDbvT%_OeMHX~MciaDLqW`Gg<ak;CGcy<J-z<9pXh*}KCQ!xlR$BI+afV;JR8J0z#`qe8hPbu%@A3%N##7=Zl8vln33UE{*sjuGf20<p+N1S%f&k%Z?J0&C!YtXIVI?{UIbodpE*m<3}}#u`kr&;BaNG=7+S|zKC-;8TS8yO5>ig13|F+0#>uXB!N{Piv3@ju`ppp?4K?@qy?&ntwI(3qGF3KE4zUXnL~8gLjCY)(TzfHLOl9rKP&Q@(eMWdb_zQU;Vx7Jy!<EwWL*&O47<udiR__Zq<mBkvW0!AJ6TvNOhp#W6d^JcB(ITK}q6bP_+LflJZVvc{P7MFs1BK)^Vx173RwLFOInZAtKq`@5=0IVim!`6OIus_^U%lps6ZdvS&+J|~UmRLHQdMgZ{oG5dGr;o#d>B)(&-W+{+LIOk;_uSMN8Ch6PrXgKJFNu?CNS{HtV9z_SYX03v9b~pLG`Fz4$)$h0VT0~&HV2@zo5V7O8P`P%$Q1mtLmN28yOfxwoX?A(`0&^P)~eeiZ-MVUUn*ktS!dBH~ThSoCEj)Af%>01=LM!VeZX$k5M@L6gMyL(l<7F|0sY)%*#c-7J_u|)#MO~jQ;&^d3WY1{#GoEAlv0&cd%AZ_z(Bl(nRn2uA{+NHJ)H56h4kT!zlJ3HwOs5zMI8OMv*;@zH#6jD;EXyg`1%jJq$-+O03-g{?`yR-=GJkzOdAw4}fkD+n-KLNcBlr*_~@SGqU|+G`NxbXTBV*sr%#6x;b~=&oKUIPGeRql9{E@H2Ib{-DF8;KYOM8DOm4^J}=mH*!N;L%pz~)BEVgh39j}qA%gxq^bnYGVXhxW3Zh=t!-kC54t@5(;Q=yr9RYO(09DpEZ{<&-#K$g>q4XXPB_xD9*p<95goBRL06i003i~aU#F)e%*(Et;UVY**s)iuU6iM*@-rpMPnC{1ez+L{P6;p8A%n@dj0DAc%j6f;q@Ij#F!x}#iBM$p*v@ury`%T>N81D4Iea`KK!%_&N2K3G7zk693$WkfQZ#nI}QvTu}M_<VOSZ5&W61NbkA&S$5tWc4EU`K2GrI^29`|-J2J#&5pt>)f(FgX^ujG6P)U}S`(uyG8-C=7PLu3gY`6&F|soi9RZU;MXsV!iSPmgGfyoNjJZ<a!<of$EDV=VSa}%(hUNfaMCKm5oGz(xSqkY4<Y61bqJxET21At$@s4*VX0fgKX+O0lxXrV6C6mJ1C}E>bP5k*%i>kq1g6!+k)1FlF0d^<57dyrxyhX#S7_x=0gPWTguzf1SHq-23|0QUz!Jlp-SsJwv*)5U!(#i^RgM-E8`2rd_iP&m`0ft0fOJ`;w$Sq|89faMcn4%88ZMC)fI{LzeSo&;VCwjg>?f5{b?Q536g5isSbQg0CG$y9e~>b>ta=t4#$)TnYDto<L6egQpzN`0}@Cu2liQeZD$)Bdvxp8@2!9Ay!U>;jVCR%g5$!}pro__D2D;pNd==U#H}<1lA)jTb?u++-<!8P#`v#&tu^AuBiZTa*A#oT0Cra_>#v>K$5_{#?It{revwzuBn&}G*<}GADg?{ZYVQ(0jeU^c?$mlLzZ<Fzqb5SFU04??RDjm727_z7;%1x<6+=TPCof1XG(0bTOAjWjN7q>^48eODFGXWLerz^G{!yKuo(&7c0y%M4hvV@Pgkbg<pA;(lHu%0{fC@9B^tm?;2g3W2P}u5jF#j5CDn9Z$6+1LhTMQIhfpBPjZ?#mMV(48#RLBHLaGrE3;lD`8+!$P4;8~b)zofwwUm1f9zSX!~C=xvyXO^dj9v%qLapa|;EsP9y14w$pRL)-|OG*pBN=DhhMs(B4?v>(3R&x^^B=PST;zhwkqc{IV)S#6EG?^AntW@IiMgFNNH%^c02csurpl$Mr1*2Hq@n^TGIvVwbQ3xP$AAVm%<A;n?Ks?ext|94P<x0-Vb{4}+LuEFmBKVPrAbO3(*c7iKuu`g1bz~*Kup;f=Ik~sdMRR0=M4=kjKr{TC7LTu*@D`AJ<rSge8?Cu-!EI^Um)Qx8j{ec}L9_^DFIyANA_i3uT_v!f<r5DLq+cn4xAC#}7JGqWB|}FHYTOZLa>41-0RxnP?g`-(+Cd+^$viLsl$(3$eiP+gc+EP0;DvfKX9vX72E(6|9pcb}YCR2yAU`m^LQ6Y3>z3}T$M6kWjRL?9Qh+z6GTvX}et!WYVah?uG_zEI%C~A9C(B9oWiy0v!uVEB<BeT`EMCrPEZ+gxa|fQtB|Y({paEq;AgU}rgZkb-R&w`UEl!|MT>fA;CoO682s4sd4JVZ1y9P)V-R*eQpC=)|a*J@tlziZx{0CF*PTW>&xxmueCmMmtZ!siQa4)ag*d*Fndebt$-ev^^Y$U~eBJ}d`LxVy)?ijKasuRghyu2@F`Y9}#GnG%pYo2C`RXr*!=$R0M{a-{f#stg#q|x4m5nIa^6z!aMU*;0EpjQ=yM6>!rlz2+_?*OSoPC4m2M7<uYXj0cl2#%G&zRt4I9-a-2IP>Pr?)?zKq=Qmtib2lBOq09eJpGZfBIDPNlc&j$mL#papgD&6y-BFNPUQ$iFO0G%dNT{XeKqTCjID-J&;JHv*FlM?F;`X?$7)a?*g>N-G2vgdrt(QH=k`PsY$@545uC6l6zWi2bG3DQS)z<<?rQ|X3nsm4_n$s-pEqLYa1t5*3O~-7oR*7oqYG>o@SL31^u<~uUzo4uQ7~!@22=Ec%on=_^CXIY0Hulmox~_!OpOn%I=e*wnWD1f*>DsMEO^DN89@A)FVC~fA=)wKc*b!4BY9R5g6_S>b<z4$-D6X;qM=Xp-b;B;Xet}c<i6f1KNC^tY1|{5T)@#R%T$&q6~GcqnjN6^ku4L2?{=UfSCC!U>U@OVu+a;N<KQcRqPHn66_jhem>;}^{qMp6=q-`7jJwkxeHyvhtxTg?!SF^1Ry@X&>3I_Y#x^K_{sJE!L-F*b@24}nYceo>i&?YZoP@E@iKhi7aEm^aWA>z{vrrYtsimihR>1jB?qoohgQfgQv4m>B^TjTPu;j%hDm4-A+{XeLU1*2DM}d|Gcfd#)KZm)pIEdIsYOHvM$2`UcVjoWd-+%>Q`2?TDz~Mj(3pZ~&0@<!QWH<gc*yQ)B2cmpiUX_D}=a7zs?9~ckbCceeZI-fs|G#>(ndM8v*Fw}{RLt{&=@%y&8+9@W@m-3{L-JWl|DJj|c`dKGyL{<yd;^}rNnh>;8}-dn%ZA~BtYrv)(l|LbaJ_Cih&uA*djFho87NjZW+j{$fpo0ty%b!Q_E}q+blSWw3o~buPV7Xnc}MS&x}n!lKLXc;t2b<afVFw6BFF*w!v_|=c$So#TOF0cCFrvJcFAmpk>xX-o)Pg2S`OOinNJ3Zu&FgF{Ps!v)+*SY;pkLDrde)*oM)=J(4%d1_%JS4t|oF7rLgzb0{9X_ATV|L#!K+dfDl2DDK~n$1TiE?MI@pWpD@^78TkxUgUBUUft%apVN)@kh%YM45GRAM2s&C_H}M-~N#Vz+%X32bzmklXT<p!jhG_@bAAjb!DW4<&>jPKo#LH8N)Sl|CiOcQve?~i$fv7Vv2*}LILlHGPrItx21kd1tP%k8Xh|8;cZibBgm4gqsCRTKpxgcy6Jj3dY4d**I2=*!z)qT%0O;i;+xnqS0W{w+<osyGezNd`Kf-j-Vjk7k#g6t5~B2MPj96B#7DjrvG6Gv`cFcbTUO_+8(HK7fu*wfuOczjz*j3Q>n<n?|g22U$h@^Ef#I?&;o>QGZ}w0b$zW|bdS1hnfe_{UPHtp3-2D%g8F{4D$UXte#KJ|X5^joQ@AwjDSZ3aLHS4L1fH@D%7~p3A);FL$^d^sBFreuV}6F6mz5P=Eo4-K?p^0Y#s4z?^Vg3H-|etv3PU&YOaexN7)<%@e!>1cf}R!Em*@wu$tv%}&cxxq`+|^lxitsh2;(PrU<_qMdi7GUzK0c;!9~4ffJ>M()Dw2^y@a)``L#a440`ZoIEaJ<w|@sEHd*wCF=KCku^3pVWNkE(?=3>ACnw7<o*+@&j?m>3gWh45&?SVZ>qU*3%nhgS{~bMU*A9Z1W#S(1P?I^fJow`zGV?$WrNN1*0pk@6t?+&7sC>a@#eVdx57KnAed${bceN<ox2r78Q2m6neFo;f?Li#4lijy*EHV(K@04#q84t!?H4Ku(t-3E}Z(kjm$A@JG&i122uWWr$kC(ORS;8QDW<k>CF)Il374lvS=_<1F4pn2Hsc38Zdp7NTZBw?qB3{YJx?<(uIrsB%b<}&tbB;kcg7cCL7Uu0egNeC82oCWY`&L3Qt^qfuX<7SglnvVy-$}GhF#9X9^etl4o1#6apjUx>|WN#4a~YNN60m(p)$Drhs$Z0XLo<LIy*_>ccc-xewVP4po|xbTZp}+IK;loV*r0x(q)?3^+fkaK+$ol7Zut7u?VfzwhgmXXOq#j>~dQkSf3)9Nb_6L7<1M@5e|5MM?nnRXQ1PFLeBW!;1!%{abOlB9iPTw@7JktEzAUG5{|CF92nS#pbdux9IBp{=5z2HTL+g>_@jz{T~ii2Pb^i^gxJw&+PTFH48;vUZL8#f-~L(uDiv_oMnrR$+wiqW@0sT?7E{nkRnIpJ{vi$DkE08<uA7Hx8o+~_w}9WV@0ow)amh;YN?LM%87={8jEhJx9-X7cbd)pAz~Ts^JaNkH4*#1jU}HVd-Qt#n_7fHMbfY^948=9sKJ9K2vGnOlb9^tn^#RrgaiRBPM|;q1Hy1PmUuAzs;a6gllj-LtvB8EnCk<BYpkN}ZaU&P0t7-*kYjO>5n>QZdqLK6|E(z8;q^$D{1WgGvC7J=m@s_Mf<)woRcP(lOR$Ox-3(1Ib$L7M?y!VbNnndR*BMl;n#?ET>dNr78WcWM4i>SvRA64G^31(iWWl^b8Z1c9AOj-Q1RC~iD2MD}WYEipMpZY}%UZ7^lXNMGjVM>QbLoe2rOF}#qujeOtTJO4$va<gxu^gVU<&iFot{08IfJ+?M-o_$pf=K!tw~Z*GXg96`Ljr@W11HSo2LCDPL{fIM{19BQn3{vSvg#EoVeQQqAn-cc=9t>BFjeXUTM-tqnGcxTOuBWP;^P%{Xi*$yHK^@q+)xsQL}TSmmNZjZ6O-G2)B;>XyQ;m;jA*!@sEmC>Q5wpV8RJ8=3n`mQucGga$!rndxt*#<C(XEcxL8}K9+kAlU+~KAaYI;JPe#OArKMlPKkT@yslC5W2@|b^~?^-omW>H!bwPPW0m&bp^$?WDi=;+|3<{n7u;>=(j&`-`~FbyepEA{H06LNbHV<r<~=M+P)ygwi)#3m2=Z-4)$F1X+;o=`{n8jbwn^IdUR+cXDYX2N^rs@|l5OK83-M(hM+&P`7tH<PDf%nPJs#ZTk`UaS!xF)M1I-wI-`pMWJBobsFms0+rV!%w^bq;Oa;K2kc|!zw7D=*z0Nqmo7MCDML7UwhK9b)lFOkou@p+eu78n-Bn%f<a`kkbr;zwQoak7g-8<(iZl}{y?Q_^tV_?pqeB+IaiNyJWMZ7=Cv_`Q_zhH&Xz!~Hz>n*eZ+XQ4a2FvHDj?9`2L$ol@UFn~hBvv3xrBBCEOEn)#$I^Td40b;`&J*c1v?{Tcb0zZZZPt0?HV^5l2%sNP}BOd73`uTg{39a+L2|31~Oa#`w{fz4$Ta46)1V0gIoogSML)mfk=!BKS{gXv-a8gRvGxd%RlM+ddms$7(?lH{ws$HK)r%9`fS;oW(O7Il8NTj5ili{ldncb(KCU#5*!vm@jvdEs2^!R1yX9;U5DMRs2eptf%54qWHw6jmgWL0q^*_`e1A~^B50k^eV_A#K*V|`0C2{-)I;iDa9qC=9pI$~`FPe+BB-EZW%VRUYLY*VY(C|||6ob3}XN7rF;t1zTXaB>#VUC~3Oe0f^WWfaiciM2(I0n<-<J*cggNeQ3Q)NVuoZejwZZ)kc>c#uzlT-lO_;?AS|0!S_h-1A(5#HSfCi$4*yVZsWJBo|yP{sJ+Ti+$^7d-NNnUpN(sPiGhQc&zDMdI>qR_WDh>tkDwcAx2e4U+tG3PHCJce<TbiaR*{_DDK^*=}Z8WXS-&1fMa{0kzg4>9%H{P8HSFVYs_}33T^|}uV>9zF#?!}aus4<=O?HTNEFF#6@3BRqUEcO)#k*r{DA`)DfTL`76b;+54y;QH>kWJ^+K1R-9DlKGsoWRvGA}QWQ_>JTNYk%kXK(2pbS*I0EFw=A3!kBYv9TiBFV1@07V<&Ww?2ZtWOy1ZkIu!bmN{<dIbyjz4o=aOU7S!AL$`5$S2!`;z$6zUk_6q3y+2y;+-CG;|8`H)6NaT?hWzwO=KsJ{g75PuWaiDVOogDD;_ogqCvnQ4U3xx8<`1=U?biYn0iQ6MI|*HyWL}JbAk69fDtvjdHT%B2aq=+eG3E5gL=c@-PK~FTC%`33p#F!vnqPC!)^ePQ*emD2zgoRECid*&K&<QlKD8jgS_5+5mpNOr^l}^pgIxpX4q9P;*mRFE1Cew4sA!rz&3A3ttg{jeILA3lu8wWdJiDfF`c&Hql+H6RYcGVWT~4Qyl325Mjy$$rynBVmPHRd^+6vC0Z&4^fWZ~Ja@_ee*>Xr3n+mUHS`ERzpDM$s1F;_PdPp+k(g{x+@J6AfNUwOTYNqxvKmon|z1J5%pvF4{({EP(v{p}R_y`ury{81Ek}Qd(|Br5!L)ug>an!2g&1M>8AjEx*`{%hxnW&XfTNKDrzK$z+LgB(PVWV^4%y8Y5)!(RC_ItKF_w)cqaw3LAXA0Z8e#e*MN+*F?i;n!=nhUgcFF~XOD;E?{-{zAi;4vlIxG~x>(y+^4lq09yHA6{rASxJzUr(i7K>S&|PP1ZZIsX$V2}@2Kixm**$yTL6B}9vBUVLQL$b8`5mnuw_a;PFyV6;vvKg?3v1Ci3fn^19V*)O^=Q)!cCNbdEtJK*T*tKqyH4uy~Mbl*qo6unfIE!kd@Z{0JvWQRWJg_6QP(-;<#cLe^blIdB<4rQMwnCSZ(4g&l2j!SmU9M9*Qrx-!Ur@d!X>JA@q;%6`vzWdoz>LU%{PWq%p2J|*;p22NOb?xx9f_l&#mCeo~XrL`BU7^u5vpdsp|1DH#G@X8WE8in6%x@`$lYxCu{g+M<dqlw4`KG5FOOxMQru0{-)luTr=7XRLvSX#BAGbl~DDVKK2OYVAxCv1Rsh!JwQ^>N#j0~8k!hKbR@|Bj2mfF=$S3gh+9g2Tf^ke9u!E+JI{)qLwOgdyD;QYOsC6-Ki2wK>H%&pRmNJRU(&&r+ym@c4#{Tp9N6fk}xj|#QOjmevyJDEk4sJ;uys2nNm-F|b9^FTKEd(~T&QD{Qg9Dj1Itp{FK4vhJSs)u6{Zzr9x*XkXmq)p1UB|d6OGovPJqxHg#VlEG|2W2bdaA4wO+b#eDz!Gsu;W_nJBQ7l&VTk_*!*pa{?#yt&<q~a5LvB&VyC@Nez+l{E;}9XJT}~VIwb@84Z2qez%Tjw<W}CF`$xsbW`Q!2c",511747),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55701},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15795},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",42759},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11028},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("boutiques87",function() 
local V=Vector3.new local B,Ro=module("Boutique"),module("Rooms")local X=V(R.origin,0,0)local pr=H.profile[me]local f=invokes.BoutiqueNet
player:SetAttribute("Wanted",0)player:SetAttribute("InStore",false)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)
local t0=os.clock()while(B.texturesPending>0 or not B.wearSource()or not B.watchData("frost")or not B.watchData("marine_gold",true))and os.clock()-t0<120 do task.wait(.5)end
local miss={}for _,i in ipairs(B.ITEMS)do if not B.available(i)then miss[#miss+1]=i.id end end report("BOUTIQUES87 goods",#B.ITEMS,"ready after",math.floor(os.clock()-t0),"s, missing",#miss,table.concat(miss," "))
local own0,gear0,box0,cash0=table.clone(pr.owned),table.clone(pr.gear),pr.life.boutique,pr.cash local shot,pics=shooter()
for _,site in ipairs(R.salons)do local key=site.boutique
local m=workspace.NYDBoutiques:FindFirstChild("Boutique_"..key)assert(m,"no shop "..key)local function q_(n)local q=m:FindFirstChild(n.."Spot")return q and q:FindFirstChildOfClass("ProximityPrompt"),q end
local fr,rm=Ro.DATA["front_"..key],Ro.DATA["room_"..key]assert(fr and rm,"no data "..key)
local op=OverlapParams.new()op.FilterDescendantsInstances={m,player.Character}local seen={}for _,p in ipairs(workspace:GetPartBoundsInBox(site.front*CFrame.new(0,6.5,1.4),V(key=="palisade"and 25 or 110,11,4.6),op))do if p.Transparency<.95 and not p.Name:find("Boutique")then seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]=(seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]or 0)+1 end end
local list={}for k,n in pairs(seen)do list[#list+1]=k.." x"..n end report("BOUTIQUES87",key,"in the front:",table.concat(list,", "))
local out=Ro.mark("front_"..key,site.front,"out")local ch=onFoot(out.Position)live_(.6)
local enter,door=q_("BoutiqueDoor")assert((door.Position-ch.HumanoidRootPart.Position).Magnitude<13,"door too far "..(door.Position-ch.HumanoidRootPart.Position).Magnitude)assert(math.abs(ch.HumanoidRootPart.Position.Y-out.Position.Y)<2.5,"no floor at the door")
player:SetAttribute("Wanted",2)prompts[enter](me)assert(not player:GetAttribute("InStore"),"wanted people are let in")player:SetAttribute("Wanted",0)
prompts[enter](me)live_(.4)assert(player:GetAttribute("InStore")==true and player:GetAttribute("Room")==key and B.inside(player,site),"not in the room "..key)
ch=player.Character local at=ch.HumanoidRootPart.Position local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true local floor=workspace:Raycast(at,V(0,-8,0),rp)assert(floor and floor.Distance<4,"no floor in "..key)
local o=OverlapParams.new()o.FilterDescendantsInstances={ch}o.RespectCanCollide=true for _,q in ipairs({V(0,3.2,9),V(5.2,3.2,-4.8),V(-5.2,3.2,-4.8),V(0,3.2,-5.6)})do local hits=workspace:GetPartBoundsInBox(site.room*CFrame.new(q),V(1.8,4.6,1.8),o)assert(#hits==0,"way blocked in "..key.." at "..tostring(q).." by "..(hits[1]and hits[1]:GetFullName()or ""))end
for _,d in ipairs({V(1,0,0),V(-1,0,0),V(0,0,1),V(0,0,-1)})do local w=workspace:Raycast((site.room*CFrame.new(0,5.4,-5.4)).Position,site.room:VectorToWorldSpace(d)*60,rp)assert(w and w.Distance<26,"hole in the wall of "..key)end
local clerk,t=nil,os.clock()while not clerk and os.clock()-t<30 do clerk=m:FindFirstChild("Продавец")task.wait(.2)end assert(clerk,"nobody behind the counter "..key)
local figs=0 t=os.clock()while figs<#(B.LOOKS[key]or{})and os.clock()-t<40 do figs=0 for _,w in ipairs(m:GetChildren())do if w.Name:find("^Lookbook_")then figs+=1 end end task.wait(.3)end assert(figs==#(B.LOOKS[key]or{}),"figures "..figs)
ch:PivotTo(site.room*CFrame.new(0,3.2,-5.4))live_(.3)local count,spent=0,0 pr.cash=2000000 player:SetAttribute("Cash",2000000)task.wait(.4)
local shopItems={}for _,i in ipairs(B.ITEMS)do if i.shop==key then shopItems[#shopItems+1]=i if i.gear then pr.owned[i.id]=nil if pr.gear[i.gear]==i.id then pr.gear[i.gear]=nil end else local s=B.state(pr)s.owned[i.id]=nil if s.equipped[i.slot]==i.id then s.equipped[i.slot]=nil end end end end
for _,vw in ipairs({V(844,390),V(390,844)})do VIEW=Vector2.new(vw.X,vw.Y)frames(2)prompts[(q_("BoutiqueCounter"))](me)task.wait(.4)frames(2)local ui=pg:FindFirstChild("NYDBoutique")assert(ui,"no catalogue "..key)shot(key.."_"..vw.X)G.boutique.close()frames(2)task.wait(.35)end
local C0=pr.cash for _,i in ipairs(shopItems)do task.wait(.25)local a,token=f(me,"buy",key,i.id)assert(a=="confirm"and token,"no question before paying "..i.id.." "..tostring(a))task.wait(.25)local b=f(me,"buy",key,i.id,token)assert(type(b)=="table"and B.has(pr,i)and B.worn(pr,i),"not bought "..i.id.." "..tostring(b))spent+=i.price count+=1
local c=player.Character if i.slot=="shirt"or i.slot=="pants"then local x=c:FindFirstChildOfClass(i.slot=="shirt"and "Shirt"or "Pants")assert(x and x[(i.slot=="shirt"and "Shirt"or "Pants").."Template"]=="rbxassetid://"..B.TEXTURES[i.id],"not on the body "..i.id)
elseif i.slot=="watch"then local w=c:FindFirstChild("NYDWristwatch")assert(w and w:GetAttribute("BoutiqueItem")==i.id,"no watch on the wrist "..i.id)local pic=false for _,q in ipairs(w:GetChildren())do if q:IsA("MeshPart")and q.TextureID=="rbxassetid://"..B.DIALS[i.id][1]then pic=true end end assert(pic,"dial of another watch "..i.id)
else local bag=c:FindFirstChild("NYDStyle")local n,base=0,c:FindFirstChild(i.slot=="chain"and "UpperTorso"or "Head")for _,q in ipairs(bag:GetChildren())do if(q.Position-base.Position).Magnitude<base.Size.Magnitude then n+=1 end end assert(n>=2,"nothing worn "..i.id.." "..n)end end
assert(C0-pr.cash==spent,"paid "..(C0-pr.cash).." for "..spent)report("BOUTIQUES87",key,"bought and worn",count,"for",spent,"figures",figs,"clerk",clerk:FindFirstChildOfClass("Shirt")and clerk:FindFirstChildOfClass("Shirt").ShirtTemplate or "own suit")
ch:PivotTo(site.room*CFrame.new(0,3.2,site.inner[3]/2-4))live_(.2)prompts[(q_("BoutiqueOut"))](me)live_(.5)assert(not player:GetAttribute("InStore"),"no way out")local p=player.Character.HumanoidRootPart.Position assert((p-out.Position).Magnitude<4,"left somewhere else")assert(#workspace:GetPartBoundsInBox(CFrame.new(p+V(0,.4,0)),V(1.6,4,1.6),o)==0,"stuck at the door of "..key)
end
assert(B.state(pr).equipped.shirt==nil and pr.gear.style1=="look_1_4"and B.dressed(pr,"shirt")=="look_1_4")B.put(pr,B.byID.relic_jacket,true)assert(pr.gear.style1==nil and B.dressed(pr,"shirt")=="relic_jacket"and pr.owned.look_1_4)
pr.owned,pr.gear,pr.life.boutique,pr.cash=own0,gear0,box0,cash0 player:SetAttribute("Cash",cash0)H.atelier.style(pr,player.Character,me)_G.DUMP=table.concat(pics,"\n")live_(1)report("BOUTIQUES87 PASS")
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
