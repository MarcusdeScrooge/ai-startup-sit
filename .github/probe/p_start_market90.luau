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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpc<bY0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s9J2#jQ@KD?un-M#4*Z~hJwNCc7o|nfKOEIWz4C5KRkxn1J1#preKd59M<mj0+kf^S{jaIGTNLjB!zPA-p|pK7Rj~$<Qc5Y4NKBN3RFsf3{VDw^WoK6c{{!&@2LxAUQ`zXiA%F}ymndEO-(OUDZ~eMw)wgxVZTnd9oN{8^@zRb`+W&W|Z8{9ktM$J(yW#mXJYFb2_{Q=y8VC7|D7??&xn66x@PZULP@PO@aF8`P9_s^bb#li>z(m8kK?pL4AX}}iDgz?06`C$@IB7JdOLeiT2gsl@fhhrd+Y7v0aC6E4mlKyiT*cW4vk%!5YI^#IVeGTM=JHpOTX(^$<IRo-JKkrGt1{$_=W-FzAdxB%$9d>vF4L$J;duNyok~!`$U1ew3CdEdZJNZMVW%^D7_0x6<m%Yc;OoWK{_NSZ#?Llw^Y0T0C(IM1*=s$u`tDfBg!KX44L{h|s$JP1EbGo7!mX-~wf0|1Yv1cauYdp<wD1;J`m?RmKAl*Q0uWwU!4Gg^gz6<Fv*BB<x27~({cbBLK@B1NH0D7qL6>I^8X7RNt(9qOozOekS^$DY3sr^{s72K#tW3#@*b~-<m_qpw_}@@oXtgV6)K?RZkMm3>m$QhoZzaaGJI<LhWSRJoek<NALs~{m|7WsIre>jP6uck>Rtfc<qOBWXtnUz`VqD9`mS@f%Ud|szWKzqTMgAzxMOu~voufeuh_lb<j5qL)=AX;rXdu>6z4`NS(1X>8x%U3KBd$^g*OsIv<&O~}NF(6Yu#q8`+<8GUKBE-QDrV}i7D+@{DU&0#8BUHgQi?4;CsU`+9jVRcwc%?kogc#E0}vi`;9-M<#s&doaDZW{P%bh&cxZ57O(GZB0><lQi!8pF6ATJxosPp@C{#|(WWWg%n6QBsRLuZNHCI-t{nfVD{yqhsmItE$yVG@v(<V*_Ed|6_)vzs@vg|Vn$3$63!htZ{hY*wia$Zk3IFGAPcuE`Kf(u@OK$~tKZ(^MQNf;CTQcA63HkqacpX*Q>CD55+4tt$gp<C!GLsdBmwrY*3)J$4ugr`HW+On*^6FjYzm)Mrdr{D>x=fsvbb(B|Snt*^RR{B+jh^3X^xN7}3*N1Q8Uu<<obU%ipQmeBw!fslRV0;p2(Mr;ElT)_E0vI?8B!mD463>cS7^%16R8lRbG>_udS7&smL`@=9dG=8r<q@86QkG2tPs`hQz$;5Y`)%oJdg%)yv<o_JvLE1r{iawe{l&BKgcSdKMnoE*>=H$3DO2t1&u*1k+Yp1fz$)L)i^t!;(Z-V~t?l@Al<|nTuC0*}P=><u&>JWkG$^z^Y2l^ggkY);X%40*Idi-ai9{liNF<+6{!m0qDL!5W)fJ}WJevz#eFJp&jM4W2z%-$g+RfpE)0@<NExNSk!fAZnaUzzzH&zdML?DeP1R;E>1)JMgC1-+t(rX{%FXnBMO-{ekYPDj}3tHu0d%0M-8bt%}t`e4;&!=xEFY9lb^qRq^U`siv$Ln}b%S-t(*DX?u#UkaTnfwta?-=j6(`pn~s0vjHCP1L!_1mz6+Wf26uT&_O?Q7I@9R`grr%x%bWBRf0H+JmGmvd6@+hd;Ba8uJ-3vrZGYtWlavoR7`B!MLfk_*DWauOlEo=f5dWnw2F`I&BU`{^y6iYPqsDY7XkK=PttuIimq|4T`jr+L|Cy`jYvzLbisbklm96_dZ%B$mBZi;*O)%*mWD8_rV*SMqs>cQm|m2dq?@_PYDSMNcNicXBEJmCZ6gZ`jbFVe#mW=0NF+1>=j7KUgRm6Ux$-Hdo?|)Tzv02?64Rc(cx^8d-}<YFyQsZp*rygUtu;Ks%WXA67}kS5*}qr^)gMYA$$H5O#724u{hsC$B&GQ{_&lKQeRD`y@40aoOWMuEVKnNM`d4t*>+}!(g;7^S9x2m#<!H2BG!GJQ`vcMP+?vA7t2t{lg53_zfu_2rO>iATCW)nlC-#;lW*-4g+4nU(18k=(nYU0?eSct(ir}do`vhXdWoQ3{LPcUqTaxlr1P+MLg{toU^C;_j#!?yjkg^z^-O}WJtjSn9K!d*DJq&Dy6g}OR;7DC&rdu%W~)N^h}ifb<^nRW-hB`#HU}cjBc}2{hc4@DiE0ifiYIk@maOuhowGX$IIE97uDP4;Su|QB`O61Mfm$SDSIRB(s=EDE%FCL>Rg)+>{JngC@w5#vU3GU6D=@g%>^;3bZM=H$h1*k^3*&GZt;Vs4g|z1r9_i@wXal_a|6yvJ-a0=)FEtk7;p01><)8Xt_c)%nC?)&hPlk%U{K>YS0?d9xL0NGs_-V2Uf{~4d___=p2ba~A6kqWz47L?<5PG%g?7Rq0#==`W7I*W;wb#8kamx9l16j!5b_}*REB)u8EGlCwBvn_*Irj6D#}g*I!2?BcX!FrJD!|7C+ovxZt?od()*<HrPo_$bgA{z5~{K~4ow9+9Tcnp1@BlLfFB-**io=DbD03176s;Q;GrwzZ9@0^V%Z0b%ai?+EzOmd7lemrKs40!2iM@n;F|V4b6Nbuh5d^=Jq=uV;Q%e<KB00FPMErpSJVj>EHHu$NN~aOS_|O>5=H=_%3uN!r~p(icnB<5UTMHWN&e6Q1ct(3Jp9rgRJV|rOGT;DLToNC?YqR-@WQSZ^+&Ur!@{9MM)l8@jfqBety`HhIy_h^?ZMK);T*Zdh=Q3!{kx1fDob?nAQbBALy)*86j^c!QVt$W$MtuGE)AqFE96Cz#Ex<Uk>~<lI+4dTVlC4`x%C2Do^t8Mux(#{MN({~QW0^vT4Ek`<!_0lsZ{$WjUi@{2;%%90;8cf8aW3vVFCnKMM6;~Oa>taw$wTT$V-zL64RAQIg=nEon(Q4gt7+CQIVSCbX`Y54FeTj#{dO1hz2?-Ydp<~034B!m`wd7(6X#Pbx8#`T^@0rkmqDsCEaEtJ%7IL(<O4s8R~<1;{-3*RG_EBflP3M1z3#0g%A*6!ZTJbvB{N(5$SkFdW*Ociz6Yrd@K-&ROM05n^1pWCez<XB9SnNs76MzfBwPIhijNYJPqnDgSsSlq)Z}tZFyNF;}i;YM$|2;<i|S^@ar;1UoqPGGH0|87#+*r`h|Jg${dD%X~ALOnmbvai^!!zvhj4Z^npQyt*FRacc9Cs%bjyzxIjpo6Bn?612}L(1tzF~0v5!;0Wz3ukaT!9UOt&HnD!20C^I?J@%x$r^hH_JA|gHNjs*v*fVo3?lS_z<Jl=6#1-nb*$sZy<M8FWw$PFqOYEgzF7_Jk!ghHDOltErsnFDljj+Pt^EotgFfIyc>Eyl8k4=krpRmH5yj6@AF7Jk{#P}CqJRUYX}6p}$&6w)1Ryn`H^@<_gnXq*FblvJlJ=Th5_lWsA0Oso?jB%taSq6m})9IF&a&lcHMTDM3&S9Dh=10lpNkE){%_2?UM4WhlP^I<kq{a&MIiv=Uj%;7Qf2UMnWKK$sNknH>Hr%z9IC-C~%`XkB^Oul@K$fkEy=w%}^nrWNE5!ibsU0xwqR^bt~G%-^4fo0C#dp*h(9%V3MS7vtl=Zt3Wm)a;s9$=ae)8L&L+<a8AeVmttc2)g_@NiIckPM<JeH#osHH5c%NoJ)rZ8d&xmFU7@gAwVVAf&db1dT#S*>uVn+VUiY5~v_>0TiT5iZP{^&igT^M%_x2y!blt<mW%7)N`wy-*cn4YMCdias$t$ftVoWz*vd?wNl6bT710Cs*UIdARiH!9#ud%$|(3zfLtgA$bV2uZO^YQOJW8&;mNetmgH?}R!+|>h1RF|T0tD`w3gOdj5?`Zv>0O$k?p_NhSW_><JE5c7y)2K0|>#6k;oxEW&9~SdXVue2`Ug$g5A;)2^E^N_1`MxhLN(#tW=EONHmF8CLY?O;1vzPqeBD5J8;lE>q1^D>A(D_)V_;#dN1h~I!t_`#!f4JJHNtDWn%*4cib#BtBb9gv?)2NiiJb^x2;oy-zE_bJ`GF7cHmH1G$<P#SeMsY+Z=E2)HrP0hcy1r?JY;$R%x-MJ|*VSY^Cqgvfr>y{54LBy@V_C-Vm@Xe5EA88_5>yl(Jt+D<`DWLMXRss|OZ*G38E&8)Z_YV=AT)T1nA)<W}h>srA2oKURx{;+w2fPKu=)hS-SAbG={HEghkaz@Stp7;l%q{(mj~>9}qn*xEX!U`eaTuPx`qFxh2$zmB)Rma<)3k5o#34O*2}k)Wz*@Te{<Yk%`eZ^H}KmVzsjRw=9M@3_AIS9)&HUMrvK*63&mI~S98bjZ)FeOlGG@iUoCDx-Jew)Q2RlEz8>LJe~`lh*IgW|Oo<Gm<zrIs5H}c^F4Y>$F<UW|m!AlW-12$vGN{b21yJ-7alBA)Qg;{z@BreWy6uD*p*kDX^CrbvsEkSBQqB9&yEe(yXULhl|tGT&gam8WiR6lo%S>ez?lE#o5E-Ix=98iVd%J<?PB`qDT5t^{KNNY10Kx&sn5#k?%}x)Z&F<FoPsMn2PEI0AUx5m3~#g4EX~3RM_Ra9u<bDdL&w091ity1fRC7jVT9rRTca|aBtxFhE61RU8(3<WOd518sy<NEplX?;krv>rA)yq^NPnTa;<=yris2uE)nvaU_*#ySW8Vu?E*uaYuwt{Y5WqLU^+ocE${G&gYc5~VbbA3qrPQ}Mu-p{aG)C<G;C~i@S!7jbnrlfhxj#TP)=FOj@0H%cj+iUg_69{0S8WzC{;iW!Y1+HW2=DfSl1l}@w~L6Ls8oNh4I{YKY!xfWL(|G^WcZeqpd#}GYzt!*L{e{_&$!hz)J;~Eix=^mSr5Y_+4wfR_d;bq|4;e%p~22BwcxA<a8^=z;teNi%snsUDd2GL#ov76;*=1Y>?JU7y(GAs<^Q1dF8_q$8+J3{>$uTcSemHHwCeVwL7x3q7}k#YFQXzgsLrAN2<!cZ^06UCfzcjfEidL7{Hn`TB(&9{=>}*D1c4v+^DFC2*oz$H*KrP>Wr5=s%E^57pGPNMVXaA841YBJ3&~3mzL4VWErz@CUbW{T>^FPGQ6^%(6U}OM#W-@AuSuUS&8I>R+|)8-LRFVuTP;61uTpUFsMWrI_8k5G4d(;)6%e--kDKloU$#oB5=aBND-z`cO?{DNZWwAOELbV)j)K$G?NVKM5>hSsaQ=h1;6Df7nZ&iqof0WURa%>WgiTLRwtCQ5}U)K;?^*J?N5fZP70`9O(~ufqmj>JG}5ubqe!_#cXa%Y4ZrWR=E$jQzLavQOELxBGk$1k)iH&FDU^Z<S?wKNe`GwJLzj<ZDn1wtB3zR-d4p@XuFJ3iBf?;+ipt8{goJnpiAdD&3#sR*^p+~NqXB^c0+T=h7#fmDB=V3<AdnT_2Xv!Ll1C3@v<M{$L@)?Zm_!C4gTR0Y5C9A?004Qz^LT~Y6&1UU1lJ1`ricWl>A=+_SQpq1NU9V>W1DA>;UG-h`xFqFduKgMh;0~=fTx=OS2nMOP;;(e_t5}*Y~2Pgc44QPh9yTHx6(%!v=9h@j+jXafc01=K==zAe+H0%i&6#<_yGEg7rzz28WHzMZ_v4tYJ37JN*}K&5vKgNG{UF3p^<54yEEq#y91PU;ids9L>(^ey8BOm9$8Gm3fex|a*Q@&Z{y$Pw4Fq<2QRb7|L6lnlthg8ou|?$3JSn*#;pC1WN$FaD$$ElP_dmlY^GXa`ZVzq@UbL3KjZSR=9ME;c%jGq=ius>WPpBmf1bR-nH~iS9zFO6&Z5iCv#X^MVfZ(T20#)PEV|3g5{~;3xH#H(;F)RxEr`(t|3*Kj7a~{B((g?BeRaW^8(W@b?lpXsMn}U6w)W;9%%*UpAk59~=tq#TX0`3nLIH`FC{JtPbT&I|G|r3_(6bL$FoE?FTJ^Xc1UkKc2;RxQxPq4X!j+|FBOu2`xpzi>mI&ra3k8{cWKwC|qNgDKI{X&E?e=2dz!nf+>4EM^y^9C9H3LtXvQ40IVq$g!1>>|$V0@L(7Pf+@3`H(LhH6p{)zB!d);w_1y#|I1Py$Tzb(|ym-wOrM91JI7g!;}-t`I$`yj}L0U;Xxd3hc|o2l3F)K>`3@2xDjDBIb`LBI6)5#?9SD0eT0ED#{X5((53I{WMZwq;A}u!046E|20$XI6|Q;4p{miC|f8x>=7(d@l~f!o_d1ck*dW9U_V+bTAmi6eBg%}GI~4zTf|wm_terWEX^=b56pQB*}lnq4xNS*T!Q^>JUeKdCWg2BJR3HT8L-fcse_fHXPqPu{>1&H5^ln#uDrq`JiR1=-S$+%lSNDy_U~kpL~J1%q_z#~_7JD17<`>40y9!u(|ioqj$2c9e+QwG9DdOA%H_)pRIb*#eQJWOx1&9~D$}~O%y>XMCi4&)_P~b(4B3FDw(O#tdLa8$>wlFz2EtA1EHEa)>cA3At1uRK^p#_+|CH;T_)W7ne;2JHTr^svd6)blX_y~m|D1zeU(=d>U^lm&<6#!Ca)(~Kr3{kzP#Q-h@P?&D#&~GjJadTsP7<I5M3|iNg`J)308dyKc5HHGM@<{Iy`wLzyO7|kqN2>`4aUJI5rXCH(ys_D@RojauXP+V91DWPA?GMkANu#xFVszpf4LafDG0yxD<KTL{nBl;b^Z$&!;Xp6Ey^u9;(=Y-`i>c5Y^o(~h!Lu)mPV@-TIwct^oS>{Ntt!JvbWF3#!w8I)qWU?SQh#OCjXiyd$Yp{HdMO9%O*Ryyridy!*yFL@6VQiXq)c|bS1;Hp1^tek#xtxZ)Kh5JC^D0%tEL0MWTdnfSI{!)9pL`ca+uzQ!V!t=mcs;qyhp0>()CGEOo)M$;%{P$I;UD+E5x`pTqB1vxlg)bjXd4O&iFgDd3ET?8I$)d=P6w!mg;)d~WH@2hybIX_{+`_s|5cyvV@2WYPu_MVytk=tDx0Evp#eqF8;tZCXZNng*L=iRQo`<bmlj?1N)N+|5n6Pkus;-n{XUXD@Q%Z2Y}A=?}+Z^;vn{j0t+qos^?VnWP7dbN?vX)|4^$sWmA1LnVVr^UK4#E5sp?M;xQpbhz+&&MkQwu~%UtX#4s2=<qG2?C4mHLy5tUr-Lo=u1{4QP_%S52__Byh|osN`bYM#TN~mAY;meS#F7F`fZD?NTM%$1p4kCLaC|hz6W5Beul1a4+|HFEKCensf-ebL93sxM-Vj%LA667nCCgUViK6oM5UVwQ8%~1TD$N1x6z+@0z%4Ak<`69%iZALV9N{mF_PCmr_~QOYv&8)*hMO)XIq}~~!?R$gr{5YP7uMMtU1b|jEfj({bGpA4>lV6#zn}7CX8f@?-L#vbcT5eN>%)&ryq0@W4AZe*my&tGJyJ^UaDSBwjcdb9<KE4mahoUvf-Qu??<j_3&#h358eyyd)Nn#>o4s&2Z=70fimNM*b4(VocB~4lA}tr}iWqNvr3mX!iKnkVFPfU=N)~i3j+=>_LpQmr3AtlhWs65vK@!HPN+w%Q()!Jr@Wa4O5}83G^_pT2^N?@ADYgS-G$?N}A`h=ls`2CH>s^*!7j)mGM{jB~1~ppO1ShQwdFhdN{cb#8{`!pd61@vOBgmvrUW9{lp@cjR?Jhw38t}2;Xin0j@5G%lVLV7rh(PX*hTMw(-*?F3Kv<!QZxth|lcjt&Af*(e^&!n+XkHz1w#LJI+s)R;Fr`#uOIC7Ihj*K}|ASBoLcmG{eBP>_1^}dbp{Q1l^!d*f0;CW70$bNC)B#4!LuLo`eLIe_M<w#Oy&*#EMoT6e%iC*&Q1<~BN>PsS6oQ0(w11&gs%T6H@Ty~c1RJB#EWOnS-VYNPaJo?(9!RNwDyf&uXgd`yaw(DXo;c3XDTAwKZgXPp^N!bA2&9vYh*uFHg$^ax5TL~y`1#QBphtAy#0>8#!oQdUuD9Of3WanI&R+4cF}^WD!T4@G^L0?^2`&49+?e<x^I$ZP1*A784TO1Hkd<%aBpJH@JXgR&paW?&#?}093VsvEE>+gf($(TolR=ailjurmWl+JSy9c?lC*Jk4HSv|L%K{LL@|*U%+d51rV6LFxp+zX{jpur*1OEt}PX<!e_-ag#`^(n(joI3GOV{e2QY@EyU<TJKdhX=TMzkl8VR?AvgX@8EmOFh=)2Z?liOj6xMm3q!0X9K%@F>j2xP2udyO@M9eh=Wq(8(;NEQY5k&{`{ztbK6dOpFrRSSCWk8y}J1%e_&~j2}oBW;U!4rYS8x^_y{&L`Wnt$uqG94<L&WUKN*pf+`qSb~dwa2#WmOz|R~`QKEaa@yc_-a}e>dT8b_D3EipBkPc+u10W;JO@!ZEi!OzwvW#qE;EU4j6SP>;7+mTkS*=*AK_UEehaL(HY9&sS^p&0hYOq%jT<`nv=GaF)5}_<0#<o#CrpRwrX_2)Xinp3bwS(Q)=uJHRiz4LAE;`#jqFas}4Hk^}J@bZek};LnYhCdw4d8#!|0RafK#T(Oon&B(V;p(Tdz3t{$-3jmqfy0Z#?A{T2k25K<W@Iq{}Oq7Ef{I`ctPWwL%F+s@^-K$3Nb5;@iM|ZumuA}`B${yBS3hjyzmP10dov<B%S@1-$1&C8Wg;`l=f>-&vFUWos~egd#i+G|N8uZ2Ajh|W)VW)oVq$o$CLAjA2IJWB$DWvIksshduh!YunX&?3^NqD=3fip9LmLDL1dK#d$F8B7BZ|}56wNZ=9WICr(WEg%nsNQoW^$x2JRR6{%}0Qhlsq@ECE#%ddA%@1oQ?_h&evvT;zh<KF_`Z)P+tNUzG>>rkZFK{fOR}Z^*P41ud@7SPnWsP^|#Q{-$ifPsDK;8Je)O7(rnblGZnMMmSVsXCP+T@?WeOQ6718hj*bDaIN~ds5AcD6+)ZV^sTPEt<Rh-;<BM(El)<cWtIy6&IU(<azf;=V40WqYuD_yZQ}!uRSh~ohxK+~tO?MF;x)s|!7Ht~Be|^H_ZMMV=}@xLdJ6IT#DYsCk8U>QC+)<&suPbaacJhgRx+NA6|?w$e=A?fu((MW=z7RJvxDB(lMyuQ#{Xp%Rw5bf-FB2a+nh%0D9=nn;0jnkSxNJ8m{eRRV&pp9PMujoboVdtQ!$>5PSqnc?GtL$9A`Xo7+CI}#)Ie?I4YU+VjXwqCMEZw|3<HP9pRPGFPd~o2rNWXvjs}}!UsiAqHQjCa};fW^T{=G>DcR@3jNzHmk5<bts2K)Ny7VU<6J&-K6@qM$X%^k54X~`+zmtnKkKBA%2n5Y+OE!onc~a9QA=BxY7o!dO6e*GO3GF$Q$}S*qi(|7gI}C#yb{I2*IaOCEF@<iIW7R>e)l$NQ5x<VH}+w<{{Z0K{;5tIyY<t<E7?e7Zw^;(UTyQc-OFUm2o@DXGq$-U%t%?}CX4yPbz9qUqxp&v^ZMC-Lx4R+f6M-uZNz8TxR+c;R?-KXT7M`z`yh4DFt{BE^s^BFhj_hq_t&x-?}Mq&#q9Y&uRCP=$sZ9^K?sOI`p`J7vc2}3W%xi`l#C|?O>h&GfVw&M_YwIRY;qt8VQZX#`xdeOvMekL_L9uyh|}W6!-ND)_NS&?f_&8{2!6|X*a(fzxUImd#w#v=^WrdyHt1F}sckP<&>rrcbiq&|w<pvKN@nr}dbQ9|2Jiosnl5AJ#!tzfx;6#k_!8k<Npm^5r~y|6M{yevk#ql<z~6?l6SuV@OM<(e2f}?0fWVEINs61p1BtP%;nl@LXbc~(YtElJIqd*IY^nG-{@wE8an$yKfKViIlyR9)J&{I}Q)mihz-JNRQ_u1|)hm;PYdf}jQvp^zQp1^eAKEy_-6M6)l)ZZ#vN>@Y>liPM!qk1;W+q^I5AF%+RO3QqmUD6lhmJzL9*Oo;av<-1>xy@7e-7EGEEVPowkkA*4G_C53Oa|<jZpwg<${$<w5)*Ax1x1r_4WNM1D0A>&H*p!>RHt~4-10o%B6Wvp<2WSFGK;SI#_=hTo(!CC_46mgyo%urL^mEJBmj~0}Kdl^IYA(h;x!GWcfCW17gkc3*UWHY-Pnq56n*)0kB2rMP-71Mwc?h<{8Qa;AlCSqU8fg?xo|e;-Zkuo)l+<^MWy^L6VeI%1mtD;<dZ5@;*h;J#Ur3r&=`=dG8SD0^k&Ri2S>Cqs**_DJfI&-LM3COhq>X%zuhK@vyv=uYy`)nbGpd#>mAqN5Z@h;J~AbPIA+{>-}Jv{$%V@Te?bVi&^9kumb`>fa-4it;Q+4>Mf9Xr%H(}LP-6GO=ip>SJRxMFFU^6N}vfPoYyLe5kzY!`*5$KX6cT#hQhbR2HPi;Z!op9@i$fygYPlGFZw-i6mpW{`=rHHO=#O)noMeei5DB74$q9Ej1d!Pi4I^l4)>LvT@e>!Sqy`w1$Z;eQx;dV41!KFl+-{4*yHD;Nc={do)P3O&J`kEC$3d2_l(*ld|E{8V{3toAeU(@Two+(QAZkleYrL@RTqK3fNJ7=Pl4?(Y;7qrFQ!6(InA6U*~#G%`Gt8Bc!mR-4;bFosng&|o8%S@Mf3odgWT3@cQokm#NUpIOXwsFb;5&i1l#W5h;K&I;0q48k<mEdaYj<Psa)ILT8(OhmRmG~e0A(Kpq6YO$xznY8$7NAf@$E5rIK9ZFp~)NbY%s5*W*erUBZ}n{68X;V>rq^GT8i?22q_v5|4__j<Emg5}m!)VhTow`Bv)}dIrymkL*$vxI5NAoePrCQk#WY7S*LFCz8CIwqP9^UgwF0A@V07;4%+oSR%$mt$KZJ63afAoqxbd<NeAeX)(BNe626Bj9tw}5nOTV&c@d$$l;F?85#%uNQ}WIfIC0HX}K-D%qBLt6m_Ti4qwDr*%7k1JXfZwtX(H3DJ)l^I}O}}q7!^Gj3lw%3hQt4{RaSpR(<S$z@e-{5z9Nm^EUB^s2QuatdMu$y7M9|Pw*CUL*@Ez)5}fHT0qQ+krQe{w@8Cw`FGGQO()-h3wZz)GdpnhCZge{c*yOBEbuvEA4m?IR>u^Jpf(IG#A%yX{ZRt>{A$&j9E^3=M~K;0_1a%*hE)Ej2d8lqA(m;DZ9-k*?StV)EBa(aDHQhK{kNQTF<ShvS)W<PZfVqp?Kp1K)eW~H@e{9%v9>;qjn9VX`x|hBx2fU;LS<J-rwhni{dlS-z*;91?3ghNh;kW=`)JbOZX1c!{#q7Z(ja>KXWHJA1&9r{(tjC|gYuImDpO9<R0%Sv-*~{8IDG6nqA8#T69F$&J3ut(vY5L?L8LX7eyR_*VVm%;S^$S)<)&~?H>DtoMw^G8Vbv~zlN$0Q9-Aw-MX&KYEXk4Qq?rL|z3EI_B$3YVFEW3Ff!S}mV8QQQBC77=$t|qswX75~U7}Q<eS#4AtPSe#9^JQNW(go9>DghN8W37ykk=^okj;ds`ZcsG<$>DV`Ni3U<TJa+&*zi^eVq-;gRoC~!8t}eI1$Q%)x@T@W~NC3w-g@(<Us=&V~{zW)1v<t@OCyAR&9K$Nnl<S!$7lgkaQa`jVhbUh()aT$9sowl=&fwop@M=oDLIH;t|b#1>^_-`;4|;HwlI3<oItAniLa7Qu#K6PbUKU6(6aanSp)woliTlyE&)v3udr+?%MV9kM(>1@#<ujXRCZ~1)kKHDoR>o0!dm(j9N<lbDS?>jLY<fI%Ju|8E$U*IxbP1L~4a}=8B99-p4`2WPnlGSI4m_-^GJ*2`Xpt5zu)nv$F}}PfT0a^2`B^$xVP<q(^~D5F1*Tezy)P^UwDz5S)rRzO^rGeMMvphh0wU^(B3^;&L*??rAjzRy9@otaAGAsaOQ?FV2f%ZbQ)IPQ|4xSC&keGgw;<lX+#Q_$?P&GIx&su?@C@k%b3^_|Tn^{cXvIB23OSz289lbnUFPr!k$cs@mBJ^H3BLym}m6-g?{>G5u1%F&#+~Rfi00@>yWdVjWsYNsq)Q22Bc4T^>=Ak{p2}h4D?7BdF!<*ogFDe@0B=DiA?7{;nxErgj|F)4@}m0rjNj5h2`nysg{UpMhMYrYKDSiq)b-N7h1`>?G>&t6ztMW-i130Z2Q*dl3ari4&o>vxLv~D!y7-+s3dpY4@vxx>NxcmR1O`0#D|!1@}p2wcNwA#h7lZyuL(xvgBRqdmQ})x(<J9$bPAYH{82(Gu6Fb5WsWlPerC{W^P^@svlFg%B@w)aU4<2(0OVw@aFwTI9=}Ly{kC$6N3cIIcjy_Y30?wg9BgSY{9AhY~r2FH<{V<Xt5M}AGNO_T5Dx|Qu0A5UQVUx_w4A2Y)+IKTLNRXj|%}#=>|L5+95PA6dH0YLk-8G%Z&a#LQtzIx%wcCijhaUMd0$r+pr}`lLYvY?Kyc)V*iy(u_yHwD_8ouZ00?xg!sH5b7+TUh=h^M!Tz=uUc?~@?S+JBH371l*Ru&E{c|H^hy8R--G*3b?^6SJXxImv6UbOQ(;7Gx+*=a$U(YJStq(AwlbMgJ7L#VulI>MYL<#;>-wuveRHEhoLJh`^P;<gfy5MyUIsrCHpX!&T#gf4ba1#bWTmoB=KdbsA8uUATQx7Y)@^MfIK$$OxVcr&0`c9tR(r{tc&hp^gv%wZGQYtFkbNppTWhj01lS3|3?g|QlYU~A!{Scr#yjhFIE_enNQNRvdSd+@3iV$C>#v8myy5prNib@vaM_atkwCr|;C^rAWcLvk%Thu?mT)S(|-ZC>VF!B8}v{~DHff5ix9$<wI!xdBZM6G360Jsd<g-QY2uw0o;%+1^~#s*luk8da*957mKGQYfMMxI&~I<z8G#Gdu-iS$=8ivj}pny8zpBL#quaAhgfG&>V}DJ)5t<(9-$b{E51<q=9NE_mbu{!RNdL62DIal~0)Ms=ViwxvuL`Z?det2PXOrQeiLwZ7SHO>Tlm-*<TgwI`j#KHStdHHPDsRv}7}zM!q#lHh<L-T}hGB<@zCX_dg$y_)it_o_r2t8x-sYxExBd0%mdG_q2uBr3KQFp4}>c(-A0*YGfvg9m8&uo^3#d+?}WGmJpu$P^{81ML1!Yd~+QK+b0|zc*MVxN#y&!bMY8F*7e10TMNkp+4x0ApxX|wB}8=^2a_FZn=}FWqUO}<5l$rfw`(=T!f}hMC=pgFgTFRvS%73dyP%C939(KHlZ3sD%$Mz6OKLIrXazpP^R-dcw$1zGLh%-&mI6lirArZ9tS_vaE&mm%%g}}m)dR9dFH~6g6cBc&}CG0!TGwdh7O5uyLqB*>X$o1YV&(${o7C<Ttix>@H$Y1FYf{*U;Nl7iIl;jH;<Kx%-QJ=Nol<=SIqC8>VOS3J-+W==o-(mV7^hmiv0OYa<M{;->R1>XTp%eykvdRBCo-wGr>awAeOm{qCP!2n82#KI{GOgG;Rs+&c@XV`5@s|baNsEe1Jlxkj%+S9L_trry8JjmYm$tnWyR%TULMe(L=iJpj#L?v=DI-A-2Jqq@<A{c&L0IfVNjPiz}G7H!<tOK;oJ?^}eKC0E~s=!G%k2FE0rp7qP~6v?GTmyU)@frLu`_rg|D$JwF8I$PGtoBh(L6SC5uRrv*(S=(aQJp<RH|1&^F*m1-div^HH0HOSFxa^5ftT>Pjn>u+~nv+IVbk{XndQJ{=Sri8%(i^q!w<Jl!^3kn9)Ng`eLyQ>6lD7?a>6)fshLaCw@J8%_XnKZSj2p$|{X&q6>(2<8TlfQwlB{fs>pIr3DLI;tM24D#g&OHtQQy><cT<Tb2y>?jb??@@J>)>CiR|Ei_rvWI(i=_`>V^|Zb=2|N%<od8)x?us9Wnstz(B{J0k~SS%jnHR=57}GX0r!~WmKUh072*)>GZ5KcFq<PV0ZJtq&Ma5fp;i=ZWd7iHeFr{k%*!?eGXKcp3e+W}6?j6wOhPxjk6yv-1S_6C>={~~s?`9ptqB&P=q*|+fzuLuCyz@rA3^3U4<w}%`?xNA6r1J`FTy8N6RzB#Vid%*$Su8&A6WGdp@JcJOJJ07gEX8IT*E@(@$ZxqPwSA8#H=2s(a8x9OYbWG&`=%f{v@SfYM9WVR`u%qttcbh93VFl6?*OmE0hZ5mP0gxIX;bHCBWcY52Ox1sAubErUBKG6k0PN(JIj}G9}laIUq2Yndpaqw$3SX!10M=w9P+BB!psr&YMv-yD0V#?fLkv&3pf&!hcr9o;56go{R-HYyubg_^av1CA7kPr0tVg2^HRw|4RMhGD*(e;MB37x``AXoI<`_!&$jX*$2@Nl70f~>hS3=bWtks?cE`_=$1pM@1qSRU)(@!yc*)?Tsu!8KdfRUcrkl82yq9VljQ0nl;w_!j^WY+t6)(cn`J6i3c<#+++sA5sTc3Fst8vVo5V>IJ-^-7aXPX~_0L78?XW1_hJUim@<`wi#ot5I03;l2T_gr!(2Lp`Q;@JTMU<Bj5>9%ua*jLnwDunw6w|6=J*4)8a2T+;*HW?i&m0KdpX5h6IF?;{$mCb)OA(Ob93c7uIca^dKlrNcn87dozx?s20sg=b1J*64K4Edc(5J2OyX8R2>F2|gi05Za$gLqCKR**)*sk}@Xq@nz`<;h|O+e4>j(YM!Tf3;e10U4gVL%7cs_>GcxG#MF$?`6cI_z>Tm;P4lIYOvMP=R5@gE>*0|7sZb{E%;1p9N03`Rc3KC;`z*$9t8K7gi#4DDJaT0?}ofou-v2R>Kblz7!QC_2yE`f!tfx0t=m1{H3g7yjf2IY-@)OCs$hPUEFhA+!7Kqhx(HT%?(QR+0dqKC1S4=`Q0bik~wu6z(qMO<Ze*Sbe}@fWfR1wY^WH;h3HH#P5m>PN%qar7po)V&w0r-j}K#_kckpOXDySLk~hv2q`G-`H0V^+2Y<TV1`PE_XLTH#v-4%sFZqAUf--ZuhJ{-8<NUViXmjL)1>b;NDxp~*9gX0pRyI^&_y`?GAZ~jO2f^*e6!a(E8I%f}-GiT9LrO?~RvpJNYP(ICH)HD%%Kum|N|9Q1t*t#&X-1hVsYcmej`{_~EA7FJeKEng%$kNN6RV2M*k5yY5R0I%>tiO}Vw}d=05^f=9eXb5v_#LV7gMIaEq0<?2H%SjX8Gwf2y)$aCrx7SyJ^G>IBhl9i{fFBa1+-6Q$%sgD*J5}kx%FFs7sM4IZ18tf%ujM9^9YGlQfS3rm-lD9t-B5-r^`AzQb*Wv6~K&vjBek$0<$t#1-2YSWN+4dKFf3y(kWly69u`&i<`)2)fg6&V9JP9_I{zQVYm4*NAnX8WXP&@ao29RIt{kTb+Y7FB8LsGcwtY3co|iHtRwef*Bm{Hnz}%p_@iOy9S;jM=|<8U21KlQuejKRoe@nI~xq7Y|`r3t6Do$JVun^<XgpIJO6v-GyJXbQb)j$>ig9X8-I}!)+PjZB*{3j8zm~6f%qIb6k=z%&&h4xsosh6WQFPG2F+R?@nfRH>RNTAF{W1kxEHzWeAsHt+2AgIAuV!1j30bwc)b?vi;u2wDg?&l7Ulk_F!{-MoL9`i9)fP;Q#n5D=hur{?-*nO0Bo3Pu5CnM&fPMt^ukjSkM*Xyc3By)Rd{Pj+?;mS7FC%<7QL%v$|Vlc3!ne3#X}oUBLR<)D_6BPqUb)+Gij(G>#hly5&2sl?yFbcV7u49$^qTNjv39w)}~|Qnz-!_+=&(@*1|~kj+^9(hNh-fF}c4+ym*Q!_*?rp3o37g2Q0#IJx)}d(u_P>qvuNjTWH#co*+ykt|K?M5&9bG&|)^p3|erS9SlQAIcegaR?+SB9TdbPEv!D81)2ysdLHCwBde6r?V7oh&d&H$AA{Q3pD#(t%npSUtxn5H)a}|ds%G2|@-{xG<5|4Q@x;c018-cjsSg#TTXR#b(zF{sQQeS@FSUi98wp3qGF#i~x(XL*E7#H*bY;c!00e7R=}w}q!kt)fvP94QGL842q}g(=8KeLfurtUfTjeOi*Ec=Qtzp#HzLN8sP2f-V?lfqF(Nj`h0+46=LbofWU6irC0?f$XOemggXd}QvXqkTDhWP@S7N6;zI(HuRHx+l?IWWj@g$(vl$!gdZPy=J4J9HP27FBl`oxx4@;Y?5iNTTPBi2ShAL{E+|TYJ6LsO1;xd;skzecXF?6(OJ8KC|h@GON7(e*bjV$TNVLigbV4R&8oy&Q@vp$e5ZsVEn_XPaZD!(%21pA>xr#e>W~Wh0m&b;NIdCpG;(w_LEXF`iGLWqS97nLJEz$Gv`^t4;G1L&k?4=0gVUnX!pB~5P%ln^|^hjj#Pyt+;j@GRL#X~t_#BO{kNF8Ov7KTHZa0>v34B=wLyZFOF;yyb?C_HSc)r}^nt5RAINRLmx0eB=NtgeNC4XKuh=;LVNO%<;^n(}nc>LKqB&e~&09lXQNd0$P1>$~;HvXqvHuj=OVK^Y{oeXo68Lm5EROX-V{|n(Q!yIXne+pSF=&u~7LByb9nXcG^X*4B+MNqBrY$h$zmk*2!eeqYCk<!O`xMJAUl%84n}%iHFza|{XSUH$i)<|cPaZ(J;X7P2C^6r2vZm&Eo+bxDm6OPT<JO7jT${daib@h96icCh<AjfO<B?Ef>>tR)2maEL3P3H;4qWH<VBq4qxNtE@jHO}D9EfiUgzOwT2>iv9ZMBbDV9Yc;*a|W?Bv4Wr3LyV$OgdGq=vnUioE8)p-w5Z2J7(Iu(CzTd=lO-Bwna`(8e4*VQbkpFr#W_6FOQ{LlFX(V*N*OUJveB_x7u=@vz%gXOw%Y`Ta@Jh7ZgF*4@GzxC=*K@o|2Kk`dEkn)jYEOEx(}I>A$@*#)E5M;Ly%LY6r8BupfTN06~5v-bcZ{BD=m3vq-$3L>N9;f>K5E>M_6L3T5vkM=F9pQZY(VP&%1=rAj5s?5pB$Rk>t;yWlvs(N^zyH1h}<rI|q6LiN@&oZzw?!9~%#DkW}I=k=Lttlcp6B0*=@`f?h0)BeOqaB`9E0@Yy<61~+>)}Pj54eA3_N}<q$Sy1T4@~^QnaKen{KL@awiJuvduu9B0g^SDVxN0?uW*^rcs8#<b6U0!lq#5jUKS!kkM!)}EiLcDGCsEiy{kxa|UnF^vNvhWFp}<zLjpBDSb%buJS%6K{q3x>=1`il+2+3em(f!<2WONuXg?c+csnDyhB@y(4=^;BGjQSQoK4?TlN*j&dv+B>K|4^scP4=1Yvl9)b6RW?#h=+87w0$#HC`H`B5f~oefseB@8>*HJl_ng2`tmEaiLQtox}UcjdC*ZE{h?U`POJWq(X)nflD6xHs;Amh8(fjPtk>C<Lc;loXjq!!MV#)LXf3C*X|K3;o*w!+M0DyF4?d`715K|xIU#`Th85V=E$bvf5z@`w1op}pRZ}?*>GZc`efD9MDg%|cW`yu{E;)*8biEDC-H&yuf{aT|^k1&@TEVV0@A%~l*3+Y3<gsuRnm_MmQQW0oYk5RI3S!ehN5dgsI=K|p;WdHvY43`4=$JSM7Hqtiaf2ES<Y$;rKx`PKl<91qSG_r&EiI4#!`r@_V5~6VzG4>CC4m?NO*mf$r?dHa14ZVTb$-1+U8#ATyvjcI31GFPK+zq4I8QW?r)|axd+dA`O6-?{nZ@Ttv7`6CsfUdCX&9tH2o;0M9}g8so0?;V4*hX8=P{+e4I<fQIj?Gt6@8ql`ha&1?{i3T)Xk7tW4yZV@t|JfcO{+FOwy!8OUJ}q_5=1p+GC_O?j(@8hkYLEFE)jl;`g~Bw1AYA^-+I_iD$M4NZHNz?M04{$rtHJtf{o;AupjjtaC>CL>OLxkw-w8akx1-Bz*uS9?6=M;MNXg**but+X3?C)ZMN*)_!TkYJj;!|LT(Q4flo3G&g^81IR<mO>Y!O`3T}1?C}*>II)Edb(6x7Gdntt0sf}Q)@2AmE34O6P=ESf0K`cns`XYD4gDToEj0(b<V|MipQx*~@(P$SoTDCIyq;J*=q3<tk%z?=Pw|!yWZ6cJ2OaTH03dnh58S?Pd<Nt7YJ~){GjWVo>sR{fF)LOVjsU2)yGGQ;3GG5>1ia;enF*5!W2p<jR=>v(EO1(J5|HpWjE1CR{~M^Gx|SW6%r8DTP0~{zk2br`Mi3+7eP|~tFxkw$WNbDHqr7Ieb5Lc2<;g|cXyyCkwFev;eDWliONO63pYN?jlEPx?1t(n-if3O>J@kE`qj&+lC9I{nNNw{D1u`08aFfOD_z?XupO=UaT_p)_qG<#6MqgpH;IudU1?yy4eklB35DeCa#v!GnT@-^R{O{jKG0+YM(v<1~0COytEJ(yEP&k&gx@l#V09Ro-&UGW11EG*HNvJpwHS!@jrhWC08cR-iLkIz!=G`|6P!Tfwl98R}(TJn7X5cHnN`LWy@F!67MMH)od#SadufBf862BG$)a`cZ?YKnH>|rWEvP`nq_3TI~P@rGZw6J#(SmL!EIA%tcFsbhr;v<4<f!9$H5|6OMIKwh$@#_-g0RkM9tB3a7km@jh4y*dWo8P~R#AhD*Ch&bVcimS#TYz_6OwvQ?>`5h}v0WO*s{hB3eC1&UlzC9VoaFMpzw8EsuFlenD!7Qf-C2oa<Yi#|lFZ?P1hV`sSp*s+y#6-&aE`jm>mD1K?M)1|doXuEMgiTKnoS|MD>V%n33@`#(S})t#I1w?0~&O&NApSy8u{Thn3A>O3qDvw5>y{t-NBEU8hqQpPDzzb1SuCZ{{RU)Q)(*RN_I7;0+=x4ffs$O?Ur0EoP8^)x!B`IZ8gB4VAB93BFrKzM9X<0nt0@AUc0aQ7?B0_u-)<?2#!`s95W;sF>}iDTw@CyuthB}%1yC+U_R#H*lT&&@m%5*UJFwMS=Gmcr~qswbh_CHsVJw+wnjj!i0||eX%Q-tjpMD<2MkV`xNoy#By$%86#(If@=5E~M`XGg)SxhKkp-v1S`c=gr#L`(oMS!I=qE^e=*Lh1aTL)O;_VAp6gUcr2ICpAkFN<xLNcDwhURiaZOG!B?RHLZOy=dB`^F5vzcEf_PXp7xqWQsWf;NtUt-)$UQsM81eUml0WzJHfoRIqOVLU>DJQa+f>_`C>%Sk7NipluA%!Sw8JILUWS@e(%agGN%SNlLUn;I7PXq5*4I{Jt~``~`MkaP1i6(nG20CilRPnh1N(>Vife;9_zQA?n7GWrMj?6d>P@5m~3nz+7oN3D`!1k)XIV-*fb0m29v8LcARTPiwKWQ-sw0!cM2BY`wA9sf>pflo|{NU`6Xmmns}@(iplzireUlpz;kt!`(C9MJ!M5#v$91!S&}^^l=lrMc*3zs#8|K%|5|5z%sYP=;F}eFFdN^5FIQCIp?6a%jeXn}t94_DdnxC@aW)Xvng_K&&l~t`zPmp7AjhmcresHx>EPhl=3oJwBrGgSbomk{wzE<sG}rc{+fFW#%2!!VrUAToBJD*g2k`<-eI91KrkmMx2xQ*joOXXQ9Q=T6DnFZyrpHL1HDydNuKo8crk{Kdes#0T)LG|MNG7A{=F?@dKAlWt=Y@19ioLNH!Bturajz=m?s)Sh1R@p<1y3b4wj+%pe{30FVuYw|DyniJPR+zkuZrOdSS{YB);Wem@`1&Vrsb|76Dj^UKsU`1_1Crh=yp&cA`g+bJ(-)fDOo^!OztxPU!qxy}lf;#v+1|0i=?@azkRy)twAEN*-}A@?c8dkI^QQ#IFBj6rTN$0^mCHK*j)L==|S02v6ZcDr~uhQE1sDz?jzs3g5{oRf?NAfy_&Oo>S?RnAlQ%QF$x-2-z8-KWBVv<8ESXhG#YYh29sA?8X^KE>9x9l^GS0Aw*8Z|_M0+wrSO3r`&?)``>+B|8+_xRp287UDV<F`ul+gcI@$je+EG5w*mRTA^YEKdP3gV@RO7fOh}1CO%?QV2&Ko85iA-`G1L8YFufo$VJMA4_!)iLF?M2KFn2lFWg82Aw<u;$H}dO4eF)&or{xBXo-&wDW?E0TQqN|C+NKXStHL_7^j!AO@aRo8;r?8wdD87eOI4yiov+}(JLx3d2dCaOliTJSHcgC875m!)L!f3gvkQg5m&vI{%jPW7<B0l;U`DJefKY<EChp1Zn=3A;YoWOXWd%d$t-f1y6K>Gg=mVr8?>4JSh2C*yXam6g3+ogJY*bjP4pNsJ*Wt`SP0pRv8D)+k#n_?*%ySuiAHK!9TgOQr_f(0#`Say7S-U676U8FPc+>ilgg8o-d7_d<+50R^5lSBMj%wX`PCY|a3at7rm;ZQlqc<en30NgQL1Z-9DR{$acAfwWb;g)yiEna9JOrYpMli4k&H(c&qGyY+J@h_VY}7ee-7os4lNV<K^&&4Usd>NUm<pYD|m|_9qvIaLPl$Yx{DK~!;94E7(-UatWefY*Q*8846QoFdxUsgd`SK!Wg|B`#BmtN^o}81D23{VomvoDJtkmvN;00&a7~I932p=##0E0QzE3A`OYEb%|GRO9e3>np8|}%S`HuEyJd6XdLA>Me2RKi{mpTf25Ny8+m<hkH7!BHM*uP7=7=>`&d@Xp986>sN_eKk8wUt<#3yuonbawFpxQj@*&xalXg1aqoqpc&)f_|_W^ac)vUzI^{y?3XQBMN#0fcnr8s2D8xFuo4;#p^o?UH0(`!I^sjE#1|YXxzi7t#`wgbJ(cyRjD(p^7Zyps~SYP-*PvRKgLdplCbL_o}wF|OG!fUa_lm0_D#ap71Q;R1#q$}CagHD3gOI7Bi(G4F+T4eaIHi5yJb>u4i_$NqRP$1n<OtGg8m15glN(x``VXvsjCB7BTZ@9)6yOu9hWNIZiQUu`#GAyrQ5J!ruKG4Be^Tf^PXWSj;N1jBWrT#Xf7Ht#=tyOtbRXqgT7Gge-{Mnc(&@-JdBm+ihi0?n_&cH)WzVH{$sjG^+k^+tM<q4<_OMUi-lla{qHZ)0|j#i7chRKk&`vrZXdd!d$ShOEL4qNbk@;r@FbJ9%VA>qlsl#I-)F)y+(mf4xIK7ADeL#ujM3>SixvZr&JV6A-ey&$d=wMrEs>yC3h)xLxEv|Gw7ls?nb}bovkR{71OuC2?!vm|Wk32@^)yidy=1I3%y=s-GAN!xg}z;3VmH0|c^XQ1p$7vSgb7ii@7l#-JK(YRTo3M5oIa<R2$|en!s>(Z`6fK)=ZUv4Kr7=9AU0&lDv@1uy?I#)9k68itXaLSE8+1S0NLZ#+hVLc0qRYs2d%bDH>iROmsuTIjKXZ`@_&VCMvppsO?XHhw^kTfSi(kFE?IhMf_!LJ(nKP2|A=>}2e9%S<`kr}u1zbzi#B0)?aqD$<gG4Z_2^|#Gzel{QfCO7R4tCG9TalV^-Ty>1-fh|?;nxj%dAz62CPpRQ4T0DsC7`xZR!5917>1znd?7Ile8NjTZ62GT$zIl?nPUHA@fUXFBRplIfKAY9Ap&Ex&(aPl8I&aJL|_R@9AejI56>7J?Ane@bmMJcBK;)TotF@%*^2JrHF!C`Ahm~T*6WOep+vCel}-IdxD!`c0s-D)?o5x6tDq};_vOCa8i{BB}PnTx*bzrmNM5T`&$fhGv@7ZBmDNA(J7?BPQ`QPC|3%fRQ>ClCk=c2(Gb59&Ky8iqbU?4a69cxBS0R8+n7U-Ip!+LFtgqF!hk3DaRC_f(QA$I!ypqQ;?D{JVpj19vriOQcLR(f>_KsLd>s^m;?d&dEhBK85Wupg@co8uh62-CeoTM^4$k-B^}=Px*=SZT9tf2<pb$i1FOmo5;C4zSp!meOEOyw{UvC^hsb&)lfiv`1;@Sp@fRVa}9#Q(j9vgPPg$a$fDO6f}Bf-3ts=4tTQxT68Y)cZgRBk%GeZv44469NJr?=V~y;UDM8Oq<Pf<(KU+C&(1))VB67=!%|2OuIVmaQiUn_|Ysl&eW&otKsREkbk*jyZ*1A}jnxW2}v9?4U?G^1*o7R6Wd9`tCawdiNwfC3oB=l@;`GCboc#zy^b7a2_B2iyx%$-lL#h9~gE<0!+{V#6hZWLgZ|!$h8oPo8oXQI|U5N;80<Esnz|#F(&K@{Y2*|Rcuj}bPEP9RF>===Gbz^21YI+TzPbCy77U%SLjA{rMbJqaw5S#_3Hh};p-f@pCN>%`c*b44iveaAZF4c*Wo<Bs}A_fj!Y=^at8a0Ehd~e1&2E+IXB0suQ{UeiJI31hItYA7&3CfPWP2g3<t1y*9od<6HURMH?#R~qW8@&wjy<c$<04LNy<Dgx_V;LYCSADnASm!oVegR7^5}oKlql6DhX$vSMa%_vvEmA>Bwu8O_jx%9K|lm5sROo{6CAk_1H)eCjPH{Da{i{4en>xG>pe|Rdg@M$jCSzer6O;01oE(W!a*KRVvLP+H>J7-b**Nr8S^dOZzx{*QLIO*ceGs%oZ+bt$F2YKG9#ACu<q2zWDz2{+>swPuzw1RR0~ZRDIe`j~(>|s{j+VF#LnvfxKnF5M6eF&E`epyzBDj(C0pCOl}hNqr(fDVy!hxOJb5(DI#E0M>7XA++GEQNBGY<-X1GyPQ8>O!V&Im8gev<ohuaJ{F|@w<s7K8cKJeI!|y5m2a!10ts`ARf7)(8mbGasbo)Ra)7aOB#;36xae8=d|F8kB2A7}FlE9kyTgj?8<fgr2IYlPquFe3t)vDWOEW1|@xWP$MJ2Umg&~&c`cl({TfkDwGUPbz(**YVWnGA@dPI#*2wfA~?5(ymyk%h;y^5T`nlaA!$m^2&x)OF(+9Aex=S1gZx$45w7X}PtbI>D5u8rwGlU9Kx@r*78qX7P!UA+!FGkzmKpJ%CU(?$@#6`bMa2-5w>H`>1bLDDW54ER@fMHWMUT{UpDp{Jae!G-Do3f0`EQVS(y_DO3&1T8`!^Bzclt*rjRW2Y(OdpXD{FjZ#CE+^7rTls^Gk9sfqV`OgTmWQ;8zBB4~7*#sNv`mV}dh{Msd+ND25SnQUMdb50RxOzy(af6^rHP>Cw2Kw|a`ObGTC3Ij#H`H_4-_{-Uw(O#qf?NnOv|42R6+_wmLJ@nAw2h!X#9Rn<#{rM1N>@leQ4DUVs#W*pCBgqG>J`Buj0ez99JUW0MsX3}z53gjJ9a$I9^Q!Kj0hY24jFK<a}nT$R#Lifmxx{0V8y_tFueR-PUJ5g(9}X8TIk>``1JQBz@4?NPCN_F%wd#wxS$1HW|Txpb?Fbhj{I`&2@*><@2>j)*rFvk$peamB2eX)j3im_GQd=Is$CMld-TxkRbM?~CZuq~okodQayTWlECAN|5&?@xiuw_0-rZo6CXip)9(M~nK;C)lOB56^y7!BJ17f767TR^fRf2lg^k}hWD6?_4PkEP``p)F}Zioo>%Y^C+%81%CCENh?Xr%Fl2F3_dWGRJ-f@H3nB;NpUjdg!oqenNYZ`LwseNs-v!cJKQHsh3>@Z&S!Drm;%p=v3k!h%4|PM%izfV>K5cuI(iRtfRt<OH|JIsW{Px~}bU4q^>;2xkxXVwHvYPvYoOYGM8mQ%WOdl{v+tUB%9`uO=KQ&Zv0R!O2Tg7E3a9rafE(Q@#*lzp-{q-24h~iCe0L3a*v&V06_4!a-4VU}iV8&*`JQoF|A#FS@{L%+SeI=w4#_Rk=#S7;*Fdvax*u#B$kX`fwDg4TB5Hge>%}QS&gu8@->?{9WF2KjNR-wS)}iuLz208(3kPhks1+CHb-eO2x^}93Dh$T93rN%zTYV<~ULFgbuB-gnT1zW7-NRy&UjLp&;8>#`S2<rw2`)f1lIl@ovYt)fY1ZK0j$0aBL!vox^(iW$*uQ^5svj<Z{OKa;#?@nCBs4FE?x_`j-TvdwqAhHKatOxYar3rEr8_s;zlc`JWuQdmgB2e{NAQa$RfpE-I&0rGnAknMaaC$mNHyw}4obQYRoZ!vXMp3$}XGAO`j}eH11XDcFNOU}<n8P1*+k>d3q8zDv>}F(BTCDc2L-*i#P3uW`V~QOC{onAq*vtCyPcScD~exiO7^qjf9^N+6G<ahOx(=`hh^u`gJ~teFAiN>q$?u<MZlf`%ZG&4*I0)d)Ac(JsLR=+xFpvD`ttvp4Qi^zz*Qy6C#i)|x|2&a1cjSaF3l8iEZu2Q!iXq)MtAfQ0*iQD@_9zRgjH)rM~CM72{FuN~A4mdvOvttzY6(iy85J^{>)SN(>ovX)q@(!N*|#fVyiT1<>4^rvulAgHZ5Q~YbM2o6g09|_5XS|@a&b)%w6Val41AhzAitv2@5X`UA&`lE<t!3l-NQKDi0`urR@bP)pIzEWz@W#>{J%A)=B0lG^9o7-$a>8LTJ`lRtvRruw1l)b>Lv}0wN)ZA2%Q$3eK{E6+F<j&@#+|-a!IFJ9Ss6<pXJ5zMx1!{TwO`{-SCXGfBrkl9#@Kjr4mqF1nti|C=W((&DPd7>9G<%ZLPw3A<0{;%zmS2(Hr(=o`<u1&n_foieJQun=F>J*S3`2KO0IlmA{!n{WFI_r^&jju6ACTEJgN9xYoxYe)iDAl+MrRnFRz)iyUtzPkp-pwPr?EpcwS&gNL0rY3QbLP!U*~Aa$o)EErlO24;mW3HzyK=$>NmMg0(QX`Y`f&q&`lHlM=YxAM8)SjZrdKtkZZGz-g`rX-0UeR1L_bn>*3bM%R_&#(4Dhz{2fl!7t^dnKSd|MCHv{TaTKMIQ7-q0<dR0c$s`1m3p}@VA;L~#=yX<}rX1bJuQ#gl=iV>4#xliCrDsTZnsCNO33ZJF;3)ST<8++y(Mk*fKE1@7bk?$l7<-`^EtlLX^sh_c4xYi|KX+wziE_D$eR%eQ=yk{2WR&`a3AiqN1+wf5B)-y!G08j<yaRIBe<^P<?DRM%5G7>q6jBK=)zM+Qd;9)9JJg+GtM3)LM<fOh@Rt4D*{X3ASbrd<;>y!+*XAmU2T<@^TXrE|JdXb1@A1$nBWz-pTdU!a*Y6{`CUK9)Ob1?$=Cd_n(}>)jr<qLC+ovz?Cbi-u*Zo>qfCpZ~D%3J3KdX|mf8`-f8VWRyg~tTQ>!^W(_ygP)K~U^X0-Ke#5!txToWJ1``EOv4jkB5a5oT9|HI32J<3Z8VfoQFvR!g?z#q58r09F}oQcBQX{>qe@LUJ6fJlYam4c97h-6p#@d6{Spfi*S1xfUOVB02Bm8ZY{|VVvy)wj+muWm6t85px&mL<tc9fVu4-7#b0tg?A9l*402fmss?5-CT|&AB~OXK1_Cvo^Py1#rS-1{`uSJnR+3sZdiEcrY;nuBB+x|fkdln5nAtdfTT}1O^6X6Wa>`S=g^I|P-@fyte}N9dS!~-tHJ^f?cmxonkM!N<U7YAO8zFk18s1iV(ONJE%z>L;7$}(R6Y`2q2jo-hnlEJj3GA}47TG4zg67~OgE){F!&0dOIvP2{20KK%%+qsYSp@sBc8UHMQdy}AS+@4Jgc349Ekm|hLv@&t{?v6-`@2{b+43md0?KXc(?%K1$$A*2nr`zY*1r(R9FS;H(3ci51Vm`pJ%~n;8M-h`)|+Cr5MFxO^sA-(3Du~xBO{67k5Cp)>%F@fR6#43c!ex9LL|a!A~oozj!8c?lw1KD-X&=zly0fZ42kt`-l&@r<L9jIa9KV<B_+OE^=W!=0^P2pWo7)t_b(8^e|B4dF~r(XjIT;tyu4xe-f^QiEpCzZi-rtSrGd}qq@-yzT`xfiwqds9}I!Z@ZItlp@p5Y4f)E{z@iM$HKhwwc(kPTt|@y^-oxCw-;TsIT!)#ryNo0V3lwvLS(8Z)0;D|KR}aB)ZS{%lC9|M`Cs)hrmK*)Y)}oWi2U5lyy3(Nrfw~~2;}g(H>`yk1PRL71&vpdMX=@@MhS3a%WZ%7KD*@9Jvvmoabf7|cseN*f{LC80*uGU~(MGKc(fDUCv7aNAzCrPLZh0}7B#my_EhC(Wdg9V^XEK)poE;@dW!&b4k06>xYtIfo3$KL0jbLp~;1f-OWuR)qOZx245s~Y}ref@&G5Ic3pOSwtvzG*>!H9FQA$Adgf?(4a#Hg)gZ>Ej0oIz2lhPgAHNn!wzi*Wc)UAF=Muborc3~=w;#pn7sU;{x)Nwl}MqSrO4c{fTv{*_SS%Vvu%7s!uM%k2}SXi9_;o9*|g`GOsVBPBI}e#LV1fb^~d_DFG5kp-->CW@%z0Lc5~(>+g6FWaxf7Pj2`!|x5VNrxBM9@*4n!G#{HgWC-{{0we6-2aXVT3`?%>Y-v_5PIQuWPB9n5SeWU#MTtD#uzUx7n%EO9H=D_24$<0olBynUt}HC(MH3&tGzFyBZKQSleXunAd;Z&<|+?$B|!k|%1oGrq#f)><GU-DW{d%RRPln(q3%nKFa%lmOESUsgLQZKez7)lMu(z6akG8lMe_4c4BEG9dcZuIgg-B*8(>yVoSVbc>e*U8%(q}?yq{ljBI<^Tq|y7?k4qXd&chhU4teTY1#cIV*?mP2@h>q-<@LS9F4m<UA1x-#fh6_;GBoN}<gy0+QMoye<fs>gt_A~fMfe5hsUm;`CmQq;t0Yhvb|MZYB2asZY4#mwnbJ3J=Y1IVDLI$kLYM|&qWZaZ<cFk5hz+jL;BZ~s=AuDQAh~ZPtDQ{vA<>;sZuCPXu-=43qFn$3MKzTU*9n<koms{rV9O^Lce?Y74`U-eQ#i2^lQkMPDs*(836dg-Zt(m(E=oW_gs{S>ZP#~sW@cW8>zz>GB@^rEMihWxOb!Juqg+6{<Db9U%aK0*_E!Q3Fam}*f-p8<r{5d{t5rqc5Pe&X8a~ZImRh-#a)Un$8(d+eAeb+xHBNY;q{M)dL@e}y<*5xruasfvY>-oeA!@L5#wxiDqt##r<YYvK+=`gSRtRQqQN2<_-<kC;NvaQ)IVsm7P)dZP;BNOv@jM1B1^m+o7U(Lh^=WvoDIKMa2@KiEI%@x}qwH7mWW%Iu9a7(`YnaOiiWpb(P;CC8FU8`Y@-V#~?TRI@&pPZj-lR9#G1v<1xcK}NIG7Ldd`wpWy;b@Ktf}8@y@(r0liG}U52d+kYpLmV^8Cb*Y5NvLl(%dhwbm_I*4dk|W>f7$vnk3Wk|}Haeg@+$KthMNYOX<%1o?ltxNH_@w*`b>8b0HDj+UX`5gQWe2bHSu`^@$*=2eAQZp|7r-{S@v2c-;lB6R2hB+$XazfRCi@0Rgkzr3A3NmBo?jwH7Ev)E*4zF6iq<JgT3wOgR)mwQUM(&3g4Kt&f%ujIOqgpg~K3t3Js%uO2>-8(mB55(xq;4nv$bfniDJrdiEkuV}YYxNPftcI~n=U!eGta^F`fOYa=Q=I4JKxRkTEP-dy)J~Q_GK8=mBifKOh}_m1v9#3@`3$4Kbab)-EQ6a_SlLiWuquuqmv+EgQRjvsb-o}f$GcDpH`DI}A58DZv=hlw>TEc=e%*=_WPm(u9nf;!B~(X0>E#aSQKDF>eEo>oL6T9mKvM&ER)c237kD)t32a@EZq;SEv9Q6)NTGo7172zeG9$Dlp|MTin3$x>FN$|KC^GdB%o32p9RbgM?gOF^E~KJI)Eo-%ll3eZI84hY0_C!x_nPuGOlZ&?PLm7g^QfqVbHx_W5#m7=!}FmL&Dzv1EoPbffFy`L^TAfHmoxjN;(LyF*}`^AO)8q522BL|&7YSf0mXyMUYH+S^x;_}$M8XVHDeaS^1y*>a1##b{f_tFIog?~sV_+YX6$L8Am<A;RkO6`1<P0Us5mtf10BodYJycHG}0Do9nOj-;lYBo0?Pm(LN)_O#o6>+YNAEf^@mRr0&g`?sJr0Sd~FU%ovgg}uG!Vj7FmGGf2H_R2C!3JJ!FOqDfh3K<$c{4UfsqKW=O>b9k+`bGE`lYYxMvIH&Cau9B*pV8eDC(;t<_ljK_urhdG*Q%qoZN*GuyC9$RPKU^qDeWUrnCG}eHpFOpX#@eBOWMl~)e<m0w#`{e-DA<uT|Xh4IgN^?25GYbUN3hPr9*z;g@mXT|{MXOu)gEg|^4sT`+ZX~D8TB5L>eaS?~k)l$Md=;Gik#y-jV-D<-Y#?br5daNp1dcw{qD~Z{T;G&6eWE$@21%fYS{DHp=$csQp7~Cbua`+edf@TLK*V7g2y^>vis*W@q=>R(-*km@>IR;a^&;<BcJ<Zn*L`q=<2~}!buj|KddmrzTcvYpw<V&B1x?S)ESrBFh@J$Q(n>oL@^;geAEH}exa17=N6*_;aJ8Ws4H~Da>3WQ&sBJ3Dw?H)AbWa2<z5CaU)C@38i_C2RG$Qx>oVuqnpyj5hv!55x2u@_;dU%O2XdqmG^5pXca=$<&n}JHTN)kHp$8ZV(9GmC+bPX=vBAw9y%|<YwnNj%nMhZg8iIaAP;6!q*{`daQ|1Z#kT5*zJCpwRDOrfq_s0AQZ>jBZi$S;(=xdma&r9b&__|~@cgi4gnrDeEyd7<#0i3m1-rA2x8Yy>Fwyn6-pprtFqglZL8)R??Pm~Iz?4}@z-Vdcf><_?ZL_vy0s1&}}6IsV=2KChW9=bGyf9b;d2=zJgv-Qr?=xivO2PbJXCiL5_P;~24yoGv`4b`WG4Qu(xT(D*MqG8iR&Szw|b67=Rhx&KD8%~(K`0RhKtPVes`)uq4+lr12OC0poVLqhB|I;El;HCfkAH6SJ%djAM>*dV9gxP1`Tm@__>kdiOT1zgw~&d2)nNM<YhMWVXKnM};$yMSO6+zqy!s8X|jVEEahum1bYDM~RL%b}2h6R^TRix&i{U*PCei4(i<)9B0v^C|hkJ7l?;4`&1c<ag5nx!JuPBtS`=mzmOpwcbA6y#N0q(1@Af7*Z8Q`hPx<#!-p!K2Kr&>N3sPX)}7b7(5~cbXj2O^H|Y}B^T^&Mi(e6#L{4gjWo%->KhP-B^3(7)m3%RVu3~l%bSv;QFmd)2?!<n`#G!X10Wx;`e9V182!L30l^M?phFLPMrNDuJjPShRHsS-Mj8dLJXZqb|5TwONECQK)x?|;t^}1IR1T&g2HHqgJ1_zi0148?4Yx3~i*C<??sOtsAW35$Z=yDdQ5%Z{i4ur)biB~%IQj}Yk+tJgg<WlCpP0C$AF|9Wp<S_FoO!}zT<vq_(Y!VyW8n@@fO#hk-Vts^L%+U0W98LRm<te}jvPtudzh1*p*-jprFrwn1V%&Rj2Z6oXwv7YkL~M}1DSg^MeG&{td71%Gqi%opYV&*afT%#u?ctICco!_Jn&dFmDb_;+M4cK1%V{DC3RlU$b+gK!3gbof+E)qcT>0cAi-!Hw7fcv#ZiXyW85=8QOf&joWY*8l4Yas4ggObP5;)|Fsde#NL2q5c}t;0KK2Mr(d8@1r22_0GSR0a@uT9X(TcD;g^tHm`9^Eqf}%cDIESw)q0pe3_Xl+g7VUEUGgNG7-Ri?Ldg`oEYBuamLo-JJMzxl<y=5}KtZg`kh_aACOLmc(a0kmanh9p6zW@>>GN=G3zStd}2n4_h#~B;6cxHo)79D|*Mng*m&GC``9=2?j>TM5VLY~4|C9@;P7haGM2g<#I|1?1moEYws=v9Hw7NiAP{k82<Y7lG&tsf0)>_YX#_pcrxe5wuDfw21z%8X%j8suC7m|>+s&J@KXl?~GNf*_bJO`~)C+LX-cH$W1Z$M=PVUxf}>7;;BLW`G1~(1ec6J?_dtsTvD&CBohcVBS<<5TQ?*6pc4&LPUW!e)#ud4iWl;1JUEHMGr{qbs5#@p1QEpl9RUd3!#<B^fTICz%6U+%4$L<_$p+~B{$kMX-DVAD8|?)neKxb6J|!j^brOb<ih)a7Ad?)g-cIvJv;?en{PqIqELGqL;bBVE)dV#L#0s0Qt{5$ic0H{*`$<>4f6EQuY5^xZeIt*Q7L~67VuR33<<uFPlf3cnA#S~X4u$D=QZsauPTyv;!W$)h<=M#&HBPy_a_Ea-nBV|0xqmd%DLf|4O_64zazgd$R%-Ajiex~m4X<aY_4&tkrEFWQrpw2g`o{q;{&^4#Anl9Did-8ZCLCjj?z`prq_@W|Bd&Qbq(CQ$hMeUxKJ!`i#MigzFiW<iWT{4*d#HP;DrzC<t7N?`}-?u4`@FmFVI1I20s&tK;iZ;PA(6l^p$*37KbU-!oMz%kR2-u8;C=AEi3$@192#V>_%-C`)P7g%A`nJ4<86*sR~uZJlTrjr_lke=Yv!u_!3KmxVnX+#nj7BT`Gvp9F1sX4=R?7$OTffo$yj}Rih^4=FApjyCjXE57~w$JhMlAkZ@sD;SNZ%FkAFG2|4%GC-U{R!K5PqbU|Eru%Jm<(K(5|$`}(Ib9~m*xNfXl5))=Z$rB6jBuJ}N>|UmJQR0H;mil-Z`9r20mUR!W;81iRtSG?tbg-hDD~d`wg0;$m+PLK;-Vr_GJAU0PuA}^{7;*6&Azl_j8}C+f1+AAfpP?^o<*hTVr>?!_<p=_2*1X4{?=zcygfE*ege&mfgs(=K(*@gV)YC^(tpYwA#9TpZBPTSGL0Y;^S9&d@u<Z^#&he7!DXN(jLa>7hL8TneCl3G6uK{ogqIYUNd5hdgl=PYGZz;82VQ}~M{&r;@@1mf~-2)htWrDZRgOL_b_&kePR~eQq5^!JiCaj*Il;61V6)eKKvOjFB2p2|YVoWIXY5JmT=pzv;@W(JbM>+=&%c#VJQw$v5$<k@W?(KE2(6&`$&?HHAoKh5PkIni`ak;h;xzYILFse_?cFxz{03)Y@WTUhq^iW7#6WGpT!7mL8z<bC`P9~Qpp5FlNfo1)cb_Q7bsk*oi7;=XnP;zEsh)t&t>}3B)>?39Ui+_bmQKn8J5MTr5;ENEMsF9P@Eatmc(Gv;WgyfewD)km_#8}3mG^7wG$sU;&6Vg(YnbxK`eK+BbAZ4-bK=DfI0B|ejDEO*3b0qC+CGdhPcWqBs7+JQm<^5^_9^7yH$!El_=!O(2ZVwd_f!S!Xe^54QFOQJr3TA3-*He&2XpW=hIdx9?rd#FjW~8}R*d#A4Bp)riicb^pL55gYR4oedrA>jYY(-C{DVX_kKJLwY@qT1&>OEzAn9CfIe3y2?Cn1*xZ}tXZ?>4+p7QY_J&%aoX_t7YbrRr=&NuTZ_*2QVbdDnR<JX@-fP=TgyeT1shlT8!G^gBw=`j|%g=k<+*{S1p1gFzQ%H(zc%R#D@~+om!H*vD^A1zyzpT3}%64iFE!<+QO|9RQAk-%1rBR2`xljK~hSbrmzZRjn2CiuFZMM31U^(cpcav~^E^Zcb+;ZsL!i|L_{(pWgV-UrvuWksEWqiGU)0xhx;)MJ<6tP}688@GUC0xQunaI^{3iel5hrK310UB(ghjG9B3j?GFQ)1n8|>);GAK0{dG^-fJj(c&S1*N|JqB7|h-|X+lw=N|85jDouh2IcUK;0Xw0D;q+l3hp8pxNpj6Ar;R)zl~#=-TuF|RN!i%|45gW>g3X5I3nP-55{-#$w^K;tW5K-|?*s`nWr3;n3oI*5DQ+GFd+sr|KM0975l*i(e0<1}T8@Z#*p(itKCJ6;Ng^p9H`#=q2IZ1xhyV@P&3=_q-JGa6Hh7qqBBxCr;c|~-wAqOC9I{lSXQ0xR{X?uA`D|yrm2;e96o<Ni|Knk+yYqUqJzaMz;mK^lO!@O@wz3^=b!z8Kqs<np_K9q`$pn4P*Pmvu$7f}d;SW$UE1u1x6U6CK=gnWd+iw5~{Yu*)?$XFs&f_lOtPzX5x_zdE?nNQ?G{;(Z2YV}6LPkk6dCyZ^vleBUZO$IG8Sd)(5WS!=$?VE}hN)Ph<hZPTLQh&;X@r)p_Kdk_A<2J8$D0#nPr8rD9<#KO=vDn+-9KNnVm7Lf%R{}-$*(RK<!rX@;LU)69t=n~YXw6*ss&J5ZBI6}YKZY3@g?W@D`XSONDyonvCfo(eAX0kzkNY&0QxsEPbL(WnUJ8DICo*PDuj@3{(qZ82bSCSLQW%uKw^_aOYZn7_iSe0Ezmp~G;4lxkb$gYUINM3_oQhpzuonC&W7!1)PTh}_t}Y2CDKNd*9&CR3fRIwZUiB1gm&__ELeCihR4=qg$qRAp(Y035+_!p7}W!LTnS(QU$a0{ecDBA*GWpun?>&+z_{3#z58EN{4w-<16aL&tf2WOn?g0mJ^Q@77Ka^5nTqF`gNfe%@?8-WE2SjU*L|uZVIU7i5-g~?1nd@%j0MK1J^o$45}Wgy>CWA~0jUK}KaBA5x^7g=Z%_jPdVvz^D&B`6%9}?By=_%eU=UqW(90^l5?c4Sismvom-)>sZ}I`~)7n`Tn0Dm~$i|)PtWva>BNtUhZC}8Wizco@c3ARM8zxJ@4NgAl{^l$IVQ=WL)^$|2D43Mf3q)EaHuj?~^bSZg3Cgk&&^b%9Rk5X;h$=5v;^_WIusZM8P;&Y{w*=#dnlVl@I~-&q0R;Fb^w4er`>AY%_zyd|9P-Y6J_!!*6*HQ)7)YCpGInZ%!Y9Ecst?%P_Kjp?c>L9vIe5sNJFn69xv>Tw&~iNyX)25;eX#OtupUk9>&zd+88ctEBnud~OK}j;v`r0-RS_Q|^0qvDHU?#8(3`4bIMl9k6*V`gAp$n(CTnzIbsYtHIw1fhB(u^;-%2b&5u1hcAO1jpgR@rh7|T`2^BzUcH^J!U#DDSbNo}}A`*`5|fqb(rYk)hK?C_BFxxO7}C@H<Yyh;arFd;MfjA9cLu#iLouM059NmGl$yGib#PP-p$N@r!AO~f3JGITAqx>$$!*+IeV`3#)@x7W5~^Up)dqk8n8j(*_tc()D+p$7gyxixp|9lbCJ)!eEuK6Hi1RC?2TovaSb#YSQYnN`arOg3?*{%6g;5@5ws^$k_)DZ^4KBp@OohSfM`sJ1X8JN7Z<Pz`D;A7N6qU?jZbaq>l!G!)A<rBn;_D~72`#hSsNmQEUmpz3s2ky{{v1kl+7tQnRL;CUy~ooc6+{h{$T{+u82iL{x<NKrzGu7Z#G4L_M5Fy4Ao6%(hrnNx*1z>!wgs*8;47nS`e&(C46pqHei^~?;r(5S@z)*srASX~MpKv5Pr`x71eOc9D{(vd{22o*g^Q4{2-{D_clMia*IK(VM<b3*P^9Yad24p;eh3{N#TpM+$w?0MxYE!%1sV6ljlALth~z&S+&E*0T8o|9)V@C4bX78kO&Tx(%9_8NlfNTrvNfJdV`d;+DA5<09`!)-ikx#zO$&^p*1J74y;8@Y^Y#xf-8M3v(#LVJ2}RF3yzDu*FkU)|nIO^0wqM;khQ5(vQ-1h$vC{Id1niEg+1lV#uK6TLrdEsk1CTW7A?2Yz{OP1|4;Mbis<T8RwD*kG|w+eN^K*C0Ul4Yc`%I0$4OZSYH<c@B+1?wEvi_}>etfzrNL<Za{-R<ws3W#}Zx2dB$Fx<jN<=@L>daS}%PWGRCs<u3A6#6OxLQy<8PnuFy<VRjy<C>S8ZW!<=G*^p%kYzDaNn~I(Xc8maCUJZmZ_CIoBC@TKMmE`;n$5ppI?jG8fa#~7S$M3~L77~^SiX(TiN-cr667D#V2XYNPy`<~{3%Zciip#x-^l90N0?W8J_;hmTH$#!Fodg`7$3+Z{ZMlW?@arQe!xxzt5U~lk+2DRajea&OTM^a6m^sw8h%qzOGrXgCjC0aC@N3-kPKyZk^yIOwbC`^FxhTMwCRixJ>+KEGx2s#AUu$CvA&=Fm?Tj3zDTjKr_SIR9IuFuN@%{KDRYIDDI9ZL)kSB%RNbQd>?$v=d#Fp%S37(vHNlYb=dw0sU))4v@^&`50Hg*fO`PLgF=CS~IEN>F@4C1LUz=-HsXBKKv@KXq;0PD|UuZX(**WLC?{6AH8p<zUP-~#!BnQqF2n}Qw=w44FJe)#S*3PfGZ;!otFT(Q2XyzmH`A25>Dr%;yt{Qyc7Q7Z~+Eago7mbQ_x>_DTKr_nwV&1hQAA5lURe>hsi#uFcR_hny??<wGqIV(rq8fH#lq9{EgRf;wy$>;?-u(%5hs-MS6ezWa*GMYxZ3RH?Tkx!BdPu~nz6I&Nt6ce{ykvdp%I~6f+1^{TPdw3UfUMk)F(GV|>j0U}K@e#YB7sf^jfI_qYVWLuO$P-2gWLbll1PcpyD-~Kfps4=MZ>A1;ZqUM@B#(uO7$|dexsRj(UTOtvxj|E+(&vfCXiRjD813NIz{5iv<A&LEgoN3^F9?NqfPj)Ft<I#?b(F2<Bh?7L1z~f|VD$0I&N4%wC)8y0Ctos4*qe<~jwH_WY{nE;(tVY@MT)>#*UW=+bMijXR;Z+P(T05}@~pf@qzo+=I|L|%L5F2yG?r#yq|B09f<PRL#)WC+F_I<uMl($fF(xl*UD`!lgn88xH1IgXbVz8yH_j(OuUm($kk#pzQ7vkde9#JvWmE&EiWCe4%KVt$9UE>6aQ^ZIV(&G~i!I4f%TYT<%`Oz1nVq#Aq%=keoeUREnX3kM)a*GBNQVj%$S{f92r#r-1L)yZh<G!cGIG_<2ZVjJQbJQUtx@J$hPHPCakPx8;ce#ABoIHtWuY(Y<GtqZIO0k|a$r@QbA-7FAFG8RG}B@NIMQN7TZ6LP2R-j^h9<oH_q+KMe%>LfBs1PreiV8n7>D~M)RJZT^|kLR_2&qE7|ILV##)K=U+JIkK8KHaIh*yLC{LR*9FfQ_6p}tYSm@31VQ)HEO*pcR;0x9N5PLBzEDME{`@G|ef4KDG=n?ZAA0ZM0K~?DfBDnS`6lb;GW35Qm>W4Zcj-q<obCLJ!5R=6ND=S=9Z9g;<8dPmM7!C8>>p+|w4$e73fgKIKwCdeJj9rxJB#0Pc=fvS>1vnO&#i}|iK*vN9QdlmBu;}Y8hNH&!cCCxJoLF(U<z+o-7K43$nhS)RByx~)qC05wrWz+BHO+HJhQg%hs$7A!5!=CAFQlAS`#GFOHhqcTt|{ge%GF9T&!D6Pd8bWgi$eSOB8bR`K=ajh)NbdEvWOLJ&P+s0ekd%bRgKGya)<Iyznk|c>%MMi$|3x6|FyX0pP}GihdFx(R5JBej>DVeB#U`f`k&qHY@8h>2@&YWP!(raY2lL{lLRBED*4cHr4Mz)4mD~y{1}}Q-56#?Wd|(k+!)G6neiIQ5U^1$b=U@30e#`-Bj+E$KqN!M#uCQD&M6<Au_)&)^Uld{K)~G00kT-*&Wdk+b<X8`E4wj|?#kx-^7OKgn&z+!JEqOKE~bgC0Aa{rRwe`RsilpPM+`~-4efan{50-p8hCmr=L>Aqhk;#EZ<^U`Mht`8@9mx<vwIjL$tl)ueSC9>x&gJ}V=2_dBT@rAiMRHc>9hx#(Z8YoLpBG=6^7oSc~X*QM^GFa3MqkpfuPPA#qq?kyO4~0h$T|HLr9m|)c1Bm_ws0$E6x@WP?6N?IWQ$&;8mh-%t)NR1T&^J^o9p;#<|~nScrIF8*m8run>(W8fSXOiX&8ByaeL~v%}nL=@K=bs+d6eZf7wP9_&o6USG)#d1ow~NMuaX?4W)9guodR2;IRy3>#6%`x`~GH@r!4mkCvvZ0mN<YD&iNlZsQ81uJJpuj)@;x5K6E8kx|^IZ&u{m(3yRW|&PZ3RqS_XqN?kSkT^gUe!U(I!-AB0*3^`k>}>WPN#>hKgl0~6V<fICe@2Nv4JjD^^2%&HE^QNBZS9LmNQ_BK&jvU2M1;WniDeRnDT2iXlwRB{gG<&KJpq)Cx4FtHk1}&FH`7QdvkK7^RzuUVw66FxHDvlM@9VC&W#yND92G3S^)9Y9kG$C4OdiwJV2Ovo?=UsVE%F@|Id)2i_CSV-H8spCdN(^#3Ug=D!Q<g?$5z?Y*<3&Gc=}Oi9k-*AcLgXOV}Z2Cf~s{iR|y;8rRU*5idgC1R;#afhqqp<1i2+@ge#kVsT3)W@^$)(?z6gjWr6fk=A$<ber;}@NX(&sx<*at581bRd--WkNUEITCQhIX9Yew2%!Qhq!wVoxupqRCocbvFMuzRr(gAril3vwS+FYEyMnomIO-%M-jAqCq(ETFpXw;kH_l+F*t(8SK8_uj6ze4Nmklq|Mvcm)XXw%`5^)AslwHIDp%22pG1kc-af;$`#sf1sN$>@J0yo9pdZh}x+5@Bm6ds8=>PgtZY!ja_ly-;)tpnquK>qlfjWD8aVv;WXSZC^3kS=jdLwEA6pq!<SP+@QCzdgcvERQtBCeFS!o%~-r&e{N~isr2XjeA$xgJNAhM`@)EzYGaFzOnj#r<AQ^!N<IYNiLu&ugZn;pPYLgwzu&l;*w<=>FJPtf5w1f#j&0FdUWxJ7+-%^0OnoA>Tk|W;6ER<fZxG`Io=OR*ny*ow7gx6LnWdWEaGVw!rr?h(Ot7mraqr-s0OVzWnh9}8)1rf=fuvV=WA1pL<LC*sJ}oTxp)LyENIWDjXS9VfA4(-D_0#2{N)@U7CX-!VDd?G04I<s3A?13k=!Rk521=d_j2CW6<uSU@Q{H^!yhpT&R?tOzUzo<$8jQ<zY&P}r{dB+A3E_-O4C0WkuzI+eg2&gm5cYE5OuH;6e(l*MC7#!#stq^^jX`)&BTVU^Vrj_U1(_ctS%^M9vh|eW?&5kn>t(}akR`U&N6%x2E&BNNwnXQyUAHI6w?*U-^gS}0A@f6`Yb31*!I}xKu4VYKc#P$G%PgLvQx5Y5U)*(=FF3dH1x_hQ;+R)M3Lec6Y)b45EE=+EV5DBF2C;}erF{8ZSD<XEVx0EB{!D=dV6Pidu%g<QcWJJYei#HkIo@iLIOOdR6pmr*d2ixJMwIYbXj7fy1mF5+21pa&{!&JnDsTA-Jg{*6f(Uj&JidlVl^L!pQ|B*rl_AonN!%W?F{}e@}u;kAM*;fbtVar|AfX77%>!+iSu3Y$elaPO_03APK}w`-5mbvC%j};5)T(eszgJWbVq1j_iH4efG2Z}!Fch_O-E2JA4m|X`}4zFvl{d+^ny;xw_TYro?M3yyuLQ~ow>ScQVE#nyEw(Ozbj$vl9TsI2U`%G^x*Ei;y42F<~Jz@NTL-Og`Yf;-rQAKk9}RJLO-lTBztvS*~Df$2%qI*EHdQ9sZl{s*;-*1424?2AD;mko+fJ|3h%Z;q8Uob?BKUi<>Ul&yR()b_aF2sNbTw<!>uThg+sygpBAEkk*cm!?^n`AED<xs!fiMc(Owk;A(@<v8=oNrNV>?Hra<1YEb>R2jjz#8F7aBB9rB3v&upSXRSlSe5U4r&nd0h~q$>^Dua1bngxFUT3}0uJK1WDX=LCI0#vL3|SKX*+196*K--+YsJt2#48v<&7sJB;Yd!|J1UKRq!GcaH=M;-bNX<i*~p9?I3%rhs;oE+sX93#^$HyEPaUN@)?rftAECKblqx6|27%g|8NPg>eYO-OlINuoR^Rya$8+|!`WsPxr3PQV`BQh~BW@xdh$RiSykfWa)g_3)SxWX!}_4S7hU)^MEx2lqCxP^OTR2x>dr)^iWQlFzZ?1Y1sStSnH(uk{7HaZfWbrk9Bxa|jq5hKA9A<X?l%jt8Cs#CY7gjh@8X<8<V|)i={ws<m|e$$S;8DacaL7>>xSY>E|}O|htf1up6>5O#-BWX%k(cA0eVjJ6+pRg!)tk;aw<M11>R&ed2fcVmoh{s1^#p4`X2%Eqa;NvHF?rWPll_d*R|U^)eR;hAYV^hAZr<dh~Q^i0m+>byhpE#Ih>c})Fb8EpLt{7exXVM>+FvbmgePkS{W2Nn+Hvm$*S%nI(Lc7YcX7Yg4cBZpEeQQP1r^Cc_ZU99<#CB_63(Oe2XtXj?V2d=*Q?BE;-ZLxO?HK?^BX#PZSAX0V=ee-X55{HU0xAV0A5q>&BpCdIk#s4Jq**E&5MdDt<4y>=pWX2V8e3jElL{Tyz=QS%0oke-0g?+c~t}xbb7;zaHZCr6+0uMjcJF}l94*1{p>3_uIGykrX=dFLvfXciVEz$oWr$PImM-8>$L#k8S%Q<8ik->Fk)MU!o=s3|t?PU~XohhA&tm$xvMwI*a&o|-?W~+iA7m_Mg3Hhd@iHAC^ZXr+V`nF^nlYFG42$TU(1;H|s3R}~c?7VI=N28x?(SQhWo^9}&*4Zq?!|^N%>TM@qjJ)KiRGYL(oWNGdfDhMro8*y@=AtOms`Z$`)jSuu7aL_`@<lHRWa=WBYv-Ipa<~u%{*>P&IfOGYt+jkutOE(TncF(3Vz>^Rw+;z6Y!5ExdDHot?Bah?SfQ0<AChArcO0JQBx&-nJbnAaUHZWfj0oZLlxQdkAq-j8MjsUn*^gnGCe3AT!Jld_07L0>OT2`vD?;Op^-RZ+OM-CvFWP&b`O9Lo>E33Ky*}ykGjMvpwd^~$pp~tRFO+IcV(t`h+xZJanl~-ta*@)G&m1i&G!nLW3>Botl&mM?u-D~eDO>65@KYR4<3V?>gr^qwuKJ$OTPY{7wW-zFrWl-b6FaHeJlELm(=#0O8?bASfu*CVfVpknwlIDqC0<WcxSc(!%dSAT&PJZc|0+oZpG|<UCklkDbQRD-s>2yHGwx5(SH~SmxPv`edwBihp4#m*NPY^84SHDp{6NE|@UT^ZZi(Yq@GB{91zdyZk{970hYXn|zim2y&31uv+{Oju*4oUj8yf-~aGWm){7@H2GuLUvjach<NUi*Z<OmYecH1|NWNV;4DZMzMvcAr<CwqpW4cvDEN`Mk|j*MoZx_B9#Va8<wvm0D9W=MZ|31#)Kw2tOU5@1t4(3$ze!wO4nV7I72;v`7MhT?-*&TJ^7x98xUNKm3i0Roetz&g$(Gou2!TDH_@K4=(#pd4m=5Cp8NmNEPW$^aA%KlSof(ZGM1K~}c1V`KAK4bgjksde^yRc}&oZ=$6OIV%(BiqL>UL_(C+)8C8cI)p>%%1Ww2vw3@x_?xGm=m!+9LB~OqXc|4Kwtz)XQ~c(aL{GvMD1bx66`O>`G};r!bG}l0u?@dl{^99eg&y}%Cv1Gx+1ot{NkEb3^Cm04V*98UX(3`z%o1ilXV)i!z0iz{lm1dMalKcz0%9D5UC080_19iue^J4n9bMAMu&`{(n`=BE9%MV#f$YT&GXtH~;*l8GW)2k&DW$T>+b+QB5EF{i!ILrnNUX_qR>3P={ak#l-->nVB^TI+Ke*KR!x@VUgD_O;0E=J15Cj4G02u)j9ObP1MWq+_V$)>Kv+oE^!cR7$(rKxZ(#QDg;lt+q#*vu=r=?)bj~y=%hQThd)F7`juUm_a_&?`Je*=<hr^OQ2e+&%z^X1>Ca7Ku?$Feos+hfb5Uq4&rRwk@)-0Dl86N(|{)88ny^Fm*CbtmtSGZ~FvH-Io&cvtqhW`*)|+Kc)Zc!E(Yl0K$%`+gj4oi*o4y-ut3IUn1Pe=++hkZ$m43o(TT`)IU_F);9KTlvaG)O3g7h8v!5J)kH+@%<XFoFg(UulN%GJDpW-o0S@DC}qX+G}1WXV~_RDQ*^SQRjjC%zu0yw#-vzV@g_?>og#j&D!XC(5?35wVb{NMi<b7b$*oeyw>I1&p7JUBbIL5GeJexwk;oswdMBP!PH4YhP7lVMwO-IjnHJge((0P9=-XO-$~fiAQGYPHS^TrQ#L(rW;ySxH<^8%{mlODx-&(!Eu#~Tx<<`Dce#K6$Wwl(F6r)1HlYTYjom7LSNHLYT8qsvlY1>{{?8FrN4X^!arHmW3{8s(qT8R~#e{NvfW}CWtoK0I#%+qP<S9tpGM(bO9A5QF)R=E14@@15NvZBOulTVq|UQ|m?thV+gzAxufq?4HRotH{$Yn_j!ze9_pHd0*S+@^b_vbx*V`X{y)KCK$Av^S2m0XBc=U<7+@UZ2Y|(ufg;@EBpG5YPi=kBk)iwGmP-fyh8vo8EbQ!x&q@iXGEpW<gcAUf;ao1?@$G1c{LxB9v_vByjYB^bFD@MomIz^@@-6WCgq~^0O6T#hS%dL6MATR5fJ<yf6|e0+mN9wF(j=mR=Pa5+fSP2)w!*8_6U>)ku?MDqd+pB5v?zqD{;tSXWcAZ_lRk$|F58A}h@>jtP12sY^`5_z1p+eH?@FD$h4~TE#9r$qD`H#Y}1rhf{*V0t3lPM1is62_=M{^(Wz^*rZG<ftCkhI|hT9J$n1`y}!$-s!mZO+Lul0t%6ilnrEESLWJ{hGKZ=qjlR}3yKlEA;kD(oSK1nHt+>{oI0n}JpVeNj1LEJJ*q0(th(x72CK8oHx!L|$|AcG5dvs1q<0h%Lx%^38&W!?ot={RZ)p2!dsc({EN}+w%#Qq!JGLGVt*Q>2H<D7DkTJ54){1F&aOs%Ex;)b(U%u4LbBKB#2=Z9+q+eAfdGy1qk(LsSdDStXBKGKK#K41u;1PC}`foUhTwNgz5m8+mS;X-x%)!y3it&dPO0%-q?l4_CS?JcEtg?_;W%>XiZp>n~gT3RiYUE^1Yy%%(KB0~pk=Lu1{Z81_Rquu(qI;B=&zcSt#>AWJ(2vq=DpnwzdWP57SYPC0fx$5(2m6QYol<;0{{VA<TGuXKGDfVWaV5If$%lnjxhKK5{2Z~&*)D;YkR|nHT03a5T$%7)1Od_U{rVk{nTNxk#UhzLmq@`D&050K=g2mY4f))4?7lH-qi`;A|<%d}V_1Iw47$_~UBWel0I|X&Clf04_&_Ae)MxP&^z$JvZv{rawNEzYh8xrpELq?ugu?iuNGfih*NvrrrbUJbjKvr`T*`DqnZegh6qkC21Ps7)8Sxofl`DI1oq5zP-U~vR9>il<a1ih|kG)z}~v1QcdINI~(N1z60eBj3e^q)KkbZQLPfB`01iK4?5kuUX-*zYIs7j}=#wP;2z<a9X@E}=h9XdI|fEmXPD4d1)a3-^7`SrD7Tp3k@nR&kI~OdWAR1V5PdD4*CPQ7i-o)d$0Hj57$wUOMeo{DmUho#ZTO)*i}eO?)+{*)xsqH@;4v9<M>u3?~Kqe8@i*ao5=oTJwTOi!HKHSKInl7Xw$fLY?pBTS&)rq}3C^jI$!xRxtY=vT66vO2Id+DR%pdDctvo!S*Y2ODqS-7SCKh4#5eHDsA2ZfypsI_gQqfh*~Hsh|w{ju;-X1H-@uu`OMlwn3?nuwDP_p78VGHy2-$?sa8`%k9yu~(FlEk940V`6Ow*1@!nVR+QV?IHro{SheP?pjo@6E8=1L0Nb}#@mpio+tylvvzjG~zUhv3sv_5Jm2_XIvb!o3tUo&9Pgh%NH)j`FPmw$3xZ|Iccz7k@9!%wJt&+bcZDtgdB7u*$twE`{ZM@12&Tm{V*55l~SazMu2)H|THSGV>i+M>MI%gr%sx*5r4#5VSmP$XSP(PjkVpTPcxy*zo+>Ds3Gt@#iC@-CzIeL#W(M0!n~{5Awg2S$%Ol*sNBzR<sTUV+{-Vn~&4$b$%<oaoW%H0*}di0;B3pX}96Epe+?3%n6$PQ*sca_qZ&4*{MVxtQ0IN1SlYaM?Tm-~2?uM>MGBZ2e}A&S|fe#lQ%HC<SpFR~WXz;TU>)CA8{^64w;wn1O-QiY&^J6B_|*a~!x{Mx6V=&5f#YRD9O7iiSWFgp=Iwc|DpovWmy`fKuy1svb_7Q#OU_zsD+l7rhKA^9G`f<XKYr0d5ZE*awW#i!A+ayfj$e1124dM7}iiRv12A@R|bj-KnNdD5x8P{_K3RZ>;*csy-n&7tfapkOk;$2e%;)a{9&4RLL7#fZeoGm*xY~?!8)f2^)JILPHJUAiCcXa%&WW;29Mek(Fp}14IFo=_L+vSLloxMGG1S5!q20qL(VqCix6txQq3e_<5yHkhPiH?cB{lHt^@W>M{WB5rxihAGTh8``N!E>mCXhg1cum+Q9(?Lrw&<<(?m;iy+?;ZkBnkd7*-?O5$d8PEp>&F^kLA68B9qHc|gCGOzG*F(QRvzb3HTaf-1q;d01or@xZHf5P~qJHyqaY7AfmiYEyJl}a4|$@+m^uxptK>sKl0oq{Wxp_2%2LSoK7R;z?Tl#Lt`#3_^Ts=`Q~Y^)&1^q<6D^9%cCK+PB_$!ye|<&@66V5I=_-5Jj?6t}WGL9RQ#3!3>;L}7x$>hjo|7w)gy<0xj(h?GDJZG$Ha5#7jKDa^coA0oubBA$`<4_zl%tCa_Ugb4i@t3ECfA&O&+-#4a<t#F9W!s^WiIs62k2Wc6JhN3P6w?0P7Y|)k>Ig++F8<D64PUdQUk1;az>_v(3sI7|<iFydv!GH<o0lXzB!t6w9j;|AikE9@*>9|#a!_a;)hr-yiLZ^0q-kjXkEWw$>d73e}kp85;T?50X=X+inIZj4d)ObV8MSv-&dOHrYVYIbY@eOnWb^M9&E*059ThfDy#25usp?vf@0SY@ALt;qbuVAg)mvm^&os+~Z=9O4^O$CZRZ;wjjnseVR(GqP3u^Q#YXg>+HV|->-WC^_MpU-Ka0^l`z%VJdFssZ$J0eCg<DViq^G-_v6-o;vFL$JGP7|lu6l&<s>G}l`oME`oWcUl_j;Rf>0PeFO2mO{jA`sxy+*{lp|3Eq#Zj%ZmN0CYlt>z_^9W*8Mo?o=n<O@g&9vd}*mdYMy?u5hZcIaT<r8*@Da=z%;M_@i~t15-A-H@EzdV#Q|%@{9VWFlsu4+A`95ThI_@U<euT2)OC4Ch4>XS`B+C^l4tnF0eMVXs5F$suEs%4|;prJDnFP!{w-}pvjEGbl{PXhts45+4rEC7vG}yM6^*x8(GmG^O3yJQEtGs;fNep=R%Hgf7NbAZQMX)WqdR;6FS(;?jYQqG^C0Rj@Wy$k*g}+Vgl5mBi>JiQ!E0dZy6lySE2?6Ql0rQaK$vAUkY}Sj?Wj(<#o}wjX7R+=0Hv#`ELI)VQ3cQQN%zXNykxIn`v@h??CE;XOI?_w2~qPR^i7%3Aniulmb8Ij@%SETjV(|Y<1A|*O@zHGt=n^ios=(Np<EFmv_HDENv}TqzErUj~iJAm7KM~hPfon&4g)qnFct(L?bYe&jz~i(z$EUAFyy)YH1_ZDmo~F{9o=COnQAfDmSw9^(JhA3aNnM;Ymo!6htwaNTjmtS$Dk0ix@u4muCW1CJ|H1T07ybqsz!tR}(b@{Z>`q#?$J<?z42<)Ob`vgq&8zc{E%rONCoNvw5h>{<vAsP&h4z`U(1(zw~s9m1rGwJS*{FXPh51=&`OeKwt=j&RU!w?9*0rM42Ufx59Rs8-9~=%zYVr&;9`8%d9kg)Dl;5XEdqqgQhL(a;td6JY+8p+nTzFks3NW0l?1Mr4gxMh43O1%{dW+${&I-*@{B1Fomarm|Lh^3eycJ_u>yXl@1E+D8)@}b*VdHXQ>Og@HIz#k`+*pS@2ix8X=YL*9q?#BZdWKcSAuk3EF_iA3~0`KM%ZTWpXI_27LjJPB#o?D|S5G^-!tX3DQ+4zd3fu8>22FcescV4UuTli0>s^w~)e%6na^FcRX>#Q0kSH*z+PqHr~izui8Q~5Aj@kmA4{5Eh*msdpQvBY#@aT!$0<Sb0!yGBX1zv=@krO)4$#EmJ@^Mp*CvM^@&WNMe`bTI86?H7*7viIYcVu#s@7CkGgousJ-6f7yS3S5a8+r*hs=6S|(j3fF8sewrf!BgEXg5-|_YWOXOvA{^~tVa;xh26?K77pztFT<2-6I$;v4pLvvB{j=~2F?ecp5gXK+Jr0?ttDhmAwjPM0h8AKFa^ln;Y?LJog?g_1&YqCgw#wPxHD)=y|{~3kR_Lvfdn|cB^6Jkt1REYyygwb6Jivp|6-MS)Co_EBYVM(Rk0BIO>a0dVlD-zq*Qmq{uko1Y3pF>h&d`OV)3}ZR(eKGz+(ilb+oj!Bj$CFARFG@>x1f)!5g@D5@peff(mF_d#BjqV0nI4~vdRuEBHt0h{CzCDjB0K1FUC&NvSp0wJY^on*9D1``-S&RPxOXVYimPPBolT#5If!6(oKuu2aAv&hi5X)3K|JQ4X2(~!g8bSy%QkX+Qqmf6XLJ!F7`(?9m}y1F_3tn5Kg0UZQj&1QWaV*T<hsO0g7z2#|C!e^hkU~&aCM=FF}*ec8L7*?yRQeHRL<U78PYoxecWwyygZD0(uYEL_Nz)yrakR0U~nqQ90gj6G1iSYk+a=PP^;zu9Op5xY$8#x>`X?!MwzJ;vDQ}<IQM-TW4&FN#b58-&Kyna%JjI7puprZhNFG)<J~$(_%32JtY1v%!Ht)0P?J8%8@)7#B>9MpO>NxDQB50HAK}@`)mbP{-T(-BaG59c`*L3QK}_93ss=V%Cq>GCv9MsOu<6JnZ;_pj9b(YVjNQD~9;<?qS=6YdDj{}^M-4+^m6|pRVb#nRq-(ZBHtQ61mI(g_V}|+riL9=VN*`24Hys{$FtEDC$ZiHBfYeY!BXM&oLFd(1JA4erdL2cMDH2U6-`7xH?}0x%6>@U0Yu=ih1eov`<gD}$lyLYFi_y3W6zFEzZ@H!7YW<N+FJ(_BzgOg3N4_3e<3ty;g;7_N#u@2HrxMsXR_y`Vedrj3ni9!vJNlb5cwHSVM>d9aSEfyrq4ZrBxJqdo>wp2yRtQRfM<e2~51?w8EJ7^k^juZo(bLoh+NMzL^?yptYC=)4nb_1ARhj_~t@3}<YLt0w;zBZ|kyYaWisR5ZrBx0J{mJ{Ji=*iuWVTHTD#=4Pp0gMKY7nvKGFDe~a>4cxe_*%<8V~rNqHW{6k;~8mr4tozYdElz&<jXOz3({zAAuoBu=}ZZdh$Ar4kfcd0(pie6i+CHw+a2|vhlLhs&<!eA{xgO5W3dt#|LZeZ(kdv4!+FHjHvnfW6Ei`{|K9g8=|n;-SohoD}Zhz1+5~qz75;y=y={lw{{jZFS<EQ+ZqNdY*?|XoD==;HZtW4IlEi<Uh2>dzdCL>9JbhBQE_Yf@Z-n57ewLivOA%FMWucvTa`1M-Ioysn_UvVJvnfb8hFPTOHspXV00v1{v{jeLjDQ^YxXO-g=mfNjXoQw0X|5B@cRWJX*zbDCv|2umv@^h&FF+QBTYD`R7u}yQttKNkqgEhGu8{X=d|dyETH|C=da>G-jxE>>Db%Y`LCBNflaXNSp}RmQ%o$kT+9d_E|GSO?<S8amQqoQ_NNC(+!>};3#&hrBpxy>nTxg$mPr{ihC}9j2-k5ksmiVPC|qDBo2M)~3~Nq}3>o!{W|rW3OtT1-<I(+$sQYFyTW`N|jpU$h3{PYPW{6I^Va9?YO5q{zx?wq@@v}9rZAMwd0{P$~H|l;tggt1>IUYpLtsFFtxtn>^*W%bL49{x)MWv33E}hag*9QW_3}2gkDEn0S-lgrH#89XVlG=Q<HRG(l4?%9oul-Q{r7ze_k4k(}N<n{Rui61ukWV@*l-mU!nU4W=U?}Fxf;<7Zz=D7)jrU~Hcc!jy$Nf9~z_pro12ZJVOxscQK(N;3wSd2z9dYDw0#x5IV@Iwic0|C%Lsn!1zz3N7{y@L3yW(}rj)GB@#6g`7M5#b)bgTR%?`T$rGeo-SN|gCh;6fXBRAalhpd&Hizw<_94j1wW!I|A9Wb&Mulz{mxD0?b{by_$9Z5watl(zqufov>j1C(uI2H6w$Xx7G{jWz?u=5RLw`XE-RlQY;@6eyA<?pHpv<^H2H+R0hzToKur$mmqq&;YR*6w{;6!=c~kz-iHNDOHN;IO6QH!05;$*yNrlRfy~$Zw@}593tq9uf2g0x=?>z3*IKx!YYv>)q7VBCNz`BwZR{Hph8z&&Y|dQsVRrwalOqkZP+#imztTGP@h;-7Qc~M8;HSQAAm67ub5D3;(h?`P~MdeZUnkGh?6%cf%ZKLB{J|76lk#^6A+@MgN;1J2zGBg6`a*@a0#z!wn>dNQY<WLZZ|jolXq{eC(EH5R;D1Ae_FHzGG$yjl*qeZh-&1Xwc%=)X;BZ(?u{jc<{*a3fMk`{1*`bRFme*-!ete^=9+pZgsx=j9fme_j0!088q`8Z;;PA2H?i(ZPUf%)Uz6uUKrT%cWiLn{6A~_CY}x{Tt{3HLmw$^CzL~COBJDO2mL&(6Lp?-%W~TEjN}K+J%IR%v3$M7A7Z5IPb6LO#!5cE+72@5Mo~37pXkT^t`0_uSl0Sr*N=B!~HcY!DWT`t@k(0j~zy4DVZm&i{URL8cK4yB7l#ni4kCwF^zz&qJ*pS|8z*{l=B!zTS5M5B*N9|OM+d$GplnrO=C<E&I*4>mFawD;gi!av!1{w@<Ch<n{y8rnFdZq4g11Iw*w;afk3JgVr2F<fFZw=P}b!f_wvc9<8W{n7=!^(W@t={~bm$I+Vy>~(xD}?*g+B2{ZO1an@Vle||m{L(1I$2Y1G)DlPf^4fw7K~>Mb*-qpF*M|B=Y;6TAOp?4%Y4W8Cl>dL5b^qW41Yj!KFRY!rfzxXZK<DgH{Orvi8VBw=%`R#b0QTe*CrP<$?Hi~8oZrOyrJXi8IvEaa2wk`!a1pbgIa+$e{&OW9k^8VU>H}|cYKQyLr!epWBI35M>Qh0%A{(0hn9{EXo&VssmZxFPW}wtw8!SxOA{FA;Eg~aG*!`=D=#m|EsOTG(Xgej8`DNzABk@kL8IEqO2sxTZ@H)e3suq8mz>=JOnVH{6Wklb`@>$Rk1Jz^2pBJ{TrFK^I(<Zb6TGG<k`@gTqY|&VP1-T#QEF9ckssGwq{uMAD26q5RN<S$U(Ak&mB@2DhA@Q?x%LXXhB&tqFDg#H_@1lmm)Wp<y)4WK*`L$LzOgaf$o=QEBYR9)5S5-lyucJI=oLrQl7YOi;0Vd8xL~P1ht&hbCN`WqCUb;9p4Hyfa0E7$a;}oHA5Uet<VGiJ!ji@~pu|Ee<QaRW0&v+1)Bi<Zt<<2LuC)GVJrqb4_dZ8z_X;@}mOgFVOzg@5LWK9;Yh>!VrA6y;Cm#n4dv$&1tTK2PPhJkCV%1ik>b+1)o%U3LqRpV3#FHGYGOMizxg9CwImA2ZPuyhaYD4QIh|sePxVBeV@Y*EqL7TXhIUk_}0ZjhY2yKXRR~5Bof1O>tW}o}f_tR0Um#Glf?<S!SY?3Ep8#7p0zI(2{8pj4gH5epwq_NSMR`h8}AQU#Iz^@P*@p)`I)}vM>G?(>$qfvh;Zfd{mjK7`jn+r2@89fGOyw52HFy*)G$^D%ruu^7)x|J{Ty#W^Pw=W8jV5!T7+@^GgH|RXgX}@}Y+>K;mCw0@7b>v=`Ry&vC^=ZI9To|Th*MlLwl>%237e49!08l0?eU_ruC2R%&6JKLzIiV-d-t~$O?)7|BAKDU#w2Vv|6=fdGB%n`N><7^#gsj-wp7RYnZ%ne^P=@cALjfr^Kn$HYlEe(tV{L0aO}qu9i#znk?b87U+8ufESudNcx(4I~#2w~TA8D{Q;Y^Zd`r(@7N||TT2R8SA5Lk*CQfE~W)n2Ewl+d(RZ~#}o+uZ*)CTMc}aUf>p5e0`sNkz6Ao-*XBBB){qb(fD6$K1u-#z{}!N1(PEHBhA#Jq`dnN|rwv7)NXYgWokklnDkQb4@Hb{&QKBf_k5=FM&9wC#jSzHohKwR*I1`U&*-KX6bFlzYDPYU@m?g%VT{m;)SSWy}I+>)Vgh#N|lWcgIJbZ2T&ZB%t2FiP}Jsf-*h3k5$m*1idBH)sM>}GUb!G3<g`TMF@3=V^xdS0H`*<e=GMQ#sDMfj9dJ~NXA<?A`fK@L3P4NLp4nnXtUbWNd4j-pY+XLc<6#@SZd`eDbeKP`f5cYEaMM4q=YxkL8Py^sEBgic{B?F13!J>8DF!_R`$7A5dsC*!A+N@Mknk+9s+ZO)cxc`g$8-hFPsUk!RK8B#iy#AfCm$YmZdSPys4it-u+ibRWH!B3-){9!!0y3W*|4!BV581(gRATd*+90daDiO+oa|L7g0sC)$)Xzf8xcP-QLOp7QitNxHYDmHFC2sv_?W|kwR*ZX3U^kibrWrZFqC(KXjmf>^aOto{o8GbVnd!w%SspGkbO&i<*WB&qGx8r>A0%!RtVz+KFpfIRRn(z@LRwN+qUc{hRCe=oys?&>AE&CR-NIS3rsF>n{ZuF&F<xMrTCz`C%=A?^b#Sdi{UvgsGx_bQf`6^8S=xFk6_>@csc_YxEkW3FUT;;Ia82E61(KLil2@?2KqrK_HiN>*Wn%-ty5d^qFG+|^nai{`#P2tf9(;HUR_jnGxk6I4&oH5=&weGJ4p3E?agjvmoA6;offzKOH5)NR*NL39-smr?f5d6?|hbLZ^Hjtfbcy2?Zrv}O#v6OEZYjwN9Lk;T-ISrO)#l@6~X`W$cLbjLi#GTly9gO4WE4e;!u4FLf8pjkO4@`L7=b9Ms4(i=L5SMce2Zt%%yZbqW{(m9MsEOprgxexTzfV@6E$O_8rF0)ybALkAayA%b|BK6Qs`6vb7f$@G2`*@BdA;{#SMYJ`ZPtaqCybPzSf_Z<sGT9Qv{?mE{1ei*(ExzCHL`)`58@t<kvCoL$R-&8%{GkT*dGs+(>>F;UZf9?E^zwy>svSjR5b3+QFwrDoU`Q7Gcseje%KW+EkwQwxvPaCrz^E~WbI=j<MBdEcV&|FWdE{v{Ec?vGrW240}2FOwlSk?zHE##aVPI%3PI$%_wu%nr)wBEuJ!#>thc%$(2vP_bE6C*_=+u!J&$6JG!$orn4%$;rr7M>~Ya8;$nea)q_?xO13yk3Blx>Lo0|0BHNC2bu7`&v1#)NSvSs_QoqTG@&u}7Q9N_w5T`w0*v9gI>-{S+&aJf*?@<cbzEA?2a9FtI3IC03MKt5dZ4m&mn>%7d$u>FuFQV6rPqd!B$|~OV$GKF{$e<(K2|K27^K}M#aO5$L;z<}H#h(|05$-V+Yx=VjH>iA&pG6xVso635yf#ZvP6ieLz=rn+PQYF3f0SjkQy0{<Pnbt)OJwYTUldEi-QIo0^z4!)VqvV^_dk~S7GtNB_y-i%wAewBuH!)*DE-%7VVk$isi+Xh<#<stDr|w9s=6~xeEp(oskZ%h}Ek_7MeX8eP3&`QBzQ>Dx@!?g&{5v;5()@PCETf-d0>8y)sBx0^>K8A6V*h1r&pcgrZ;w^?^s5neubVYU9Mwt+Y0D?g*6D>*h4Z7^mBR?D!j6s>M#n3AgRKo^^vCyb`uX9ioydC$s|w!$8p~L`=<ghK(MfXhY#S6+X)#u?MD(up3;KODrms;<a6OG!DhvnQxE&{{roYD)m+`QaMyHdBJk&J>_wt*O;YdlHo0B0-J!FOCa0OiVw<&SZteKdAu4Ri`8|0NAEI&fL*-t`GiOS#1YiP`v+io*LX5c4e>ntD%@2F77?vb#ppHb`xOAdZU6pMbJY3sl%pfAvYzj;eCE&(7N`!rPoYQdJ`$rU{g4N8OMCohcTu3T`1jb0=oqfs#Eg2)Iild>yScxzZNa+i8*lV=N_y%g0BXmQXB0#(K(A8;&vde<2j`$vv2vWbi10X&K$fegrkHmWQQ$h_cy&j-tA4T%8S%zmD)d8j$8J2Rkj}O&gI06MG5li0ecy#7e7vtfk5MaNKLZBzHAb}K$Qn&{!c2|t=vxY)g=J6=Y8xmch?WlDMsKnbV$-KZtXL`leY`;PC^vPa0fFqcP0rb0&O(ww59SrBS78tl+Sl^3y|*Q<Rd!boP-6bN+8jE~ee5qqYh2N|hbJaIpA=p12uoB*#~W}R_mZK*up4Ig6Z36&&BUxd=vqfjtSIlVIy#Gl;y?)&uoy9BD3mP(Mn{x}z!^M5OE5z)WBk~N;+D)prTTN4PUm4NDA83|d?az9AJv7x?FGN+bi4QT_&|1?2c)wk3+PB<8H13*xLL15z8@|})@vR%eaQ0o1x82h5?olUlC*=ntO{2Pg2*A9T}iy{UC$we`CT|@UJQ#PoaSBXnhWAE@93y0Xu&k3ZWNes)T$ma!=0!TGbGpwWQ0unpT_;?Va^K<j5OJpno;q)Fpflpi+><vs!kKl$QN#jRMf`u9h6~8h+WX6V@G!f^yReD0KDvDZ!Z@|?;Yd7>IA!0_B{C8;GZOPljHifq$q()h}3YkZxN~&wSydk+%Aoe@3vEI86dcqh6xCvyi7}j$&P~FVBJga;fi1@Van-M7%WI=A6<D%NzC)ump#5jZHJ$vIdwWS$cB<(v;j>UvyI$(Ug*Hu+WWsEVhGhGlG;9I2LI9*#KEvk38-LMYxUpmx!4cwTpze%qCX=@uxIKre7*nSO5IG8Lfpj-kpy-dK_0ICv|__F!<r_ul+Jq(GINqeYzbwl_ImN~m9V};dKf?0zNSklc<P{tT-vn#U5oF6N!ZdBCobApQ`Z#k$FHulYT^dGA`lOO%<>-DW8QX?K3x4sz|hM>#?w0fHtQS)yqy7bke{SC9t_B7E7*d>d47~$;HBPo%7g*CmAHiw!z9X5jHwer=kO-b{?n-)dn`l%S}?*kH*}*TbkN2RWD~BA%Ms&376evjN#&v6H&~^lE(s~Vv_zh!fI;!ZsfsrlbOb~U#^Y?-MLh%Jx@IRpg{t)8Q&@t@iDJ$dIE}&NA6F$q!PJ0DcOsxyZK+tJ^6%!>29*d7M#=psw-z`BpF}xuyx%vQ67pX8S+x$F<1uBoDt#2-xo<HhbOnwMocRjFu>&~5ea2;_kbsY25wj)%PqHgYYDJBN=P~BJafzEEO<-<j4Km!`o<agWoe4Dg2MC~2a<H#S<3o4aLir;u$7nVx6v+e+BKF_0@vt?GP7KFX0*#m`1l3<Ojgu${p-WK|Ii!G}9nO-?YeL9_{!ZR_fKwUgh441w9Snzc5ZFjOS><*UO3PF-Xm<tRDk<_tDa0KDuF$6%2-t={QQfH$C{+$2?}Q@a&ArL^UUx`Dxr@DQbLHEj_jQ*&Vpq?F6ZatU4u?%PH&mr2!**16LzBmAT*-l&v8nqg=%0w$D&>VkFCl@F1t|x|)Tix0D8)l6&4mp1actu&?J$%HsL{k)$%>u`k_FZ1kYV!e^o5fObij|JiUTU_f9&Mx2*gY*3|k?GSeP1m92TyVm_T7+8#c~_g-3N3J|J5df6X#%;a+S~tA!r?S_muGApQvaWykHU+$o0N>bRVNngc_1jT*{IjU0G9xI!MZbDH#VPD!!xU^p05q&nEH`?%;3qurz~DM-H;V*HO*@TaC15$g0Wh{thnHyEyj4yPpbN-?&VGJ7;LGYmC+$Y8ah<YH}+OoSR#5|6X%J2lLdgIrc3sY7iv@FCq(ql)BKQ4lkiSV4-p3MgyV;VH9CdCxFteWQgq)KKNP_PQ<}B92f?1<sW%!pGJx5*=}3uml~Vv8MI8)N|}|5Aij}Zp~lfVVe&I%9LGbxWS2vZbM{#>wELhb^qWDLZ1z8r#$MqZ<%zBOGC-R{492yyVa~4k$Km*g0z=4HrpoZ)~t(}hOGW0YC+}lz)w0>n)=UdT@LxS)gj1Qx4E~&<K1%0VCrqkf)V^ewbQ7It~Giaf5<lYE1n!t)N6XxU3u@2H22H=&4GfLBwFtCZHB&%3IV}n?m{?*(3o6ofcVJ^U8@%Ru!loI)SBlP;IfS~TDuE#mkEtQV|{6-SGeeL>F<Q7v}NMqo%@{kAij^nk=JuTw4w%u{92=O-G(q~vdjw-<s!O7&sE(pQ-rTN9+ga91JBVHm8An%sLS&K40YEdcV4_C0MiR3)joA=qnvU&o)@ut#!!^x($xBQl&6>Sx5jnzqDV0%y}mOyma%IGhpJXUV03ukK}9uG)}>`-HR;emv2uuw4jGdV9TpEhnX~8|D9X2hADt~cRac!YXnEAB%2X9A?v!PQevPUNWl@}%^XH-!qn=so6i{+lG&=ZDb=asfZ1~W@qXJ>spez(Hh{z=Zfsd^5CP|WIJ0S=GL}5lDrj$Zd=L7c<te8&%rFEEBQN-Vlx+teL({9&1t=@&Oi-Y+$t9>#v^9zL<R~;erWlUgrfPlyIJV`mBOLByN_~M9+Y)D<_B6Tf&+8>Q_CjS#ge9<C#Ixqdrn!JEtkyFx&Lo^=iO@}iJ5}(|ZgZy2ErP<u`4nPG(x=k-`g!yGNku}h$aqiM6LBS>ry5jD;;7NZ(7I-X4USC2ImPWZahK#B94ls>>zJm{NB{YKF1&jS!xn51f2p)kvmTQZVs#mTq+m0q)Q}WY+&m4kcp@lp8(x1KqDySSTLZanbb{XIB)6{(&Iare(AFYbAq+Cl8dpjz>uF9!#w(2!Gef&gjId|-65VS*~XfEk9pdyiNorfC6=t;X3o=g%J)gcRTQ0f&jKmwGSrnDo*2?TbLx~T2fWD&OGC%z>4x{#pb_)<BNMtam{wfUe=x2Oij{L7-=H&DwE92G>;X6gX8WJT5i-c_k+tx!1H)xZVA)P*45J}pNcTf8QOiK<)u*_vT@#fQ|LQwhlQ`hi}0R4CmKy16U83n2<!!wsE+$7I2PungQDV?RlnUU+^5Ym5W@kRAvbgjl%UCM-Q2@wyf#m_aU}{O346f<4TNU5))JxRI7~oQ!}&8>00O5g@KyJiK`772c-`JW#oiN;iWG&;{j+(Q_m3MXPyjn{TyEn<=U6Qz(}sp@oDJaL*)-?;o<P&xX8z1L(K+a)f<Go|{t|={ya5SbGpyAaB4vgbL?RZ}Jh-V8jl99k9THU{-x~fS2I;3k`Y44DFr9sq!7))=)=U9v$c;@u9PTOB8O_5f)Dq=~0pLT4WT%I4qI9_d5IM(A--+Tf#HM9hN|i;zWTT>qvqW<8uNb_`2&$oyP#C`pQXQilX?+-Yw|R&&2-nu`IRYS2KD&pI+Xz9TXD`F-&dG|D5pX_EdC>67c^ZV2WY?Y<j=Q^OzIR<nsi>nAx5F8AxGroZ<kUdq}4Lh+H*L`?xUG1wf<$j8Pk+-E<->#;%HY*Usw$ffbVYR=z`a`2>DWC^=yCI`dvSpeXCOK9bZ!GegfDM5N3Ihx!E+VZu*P-XKLlbUc2eYMx|&(h;rjk9#jM7Q>l!5PN-9Xu#~E!h>DX0|*Aye`0H#zBblnoVO5G5DP?=nlNSIrzmzoCjQEvF1d40;^ImUGz$rE)LWhTBDgYJQ|3+_hC6aQoM>JUc_J4e1OyIIH=h_-y*QaJ0_2EfHA`Ub_j11idd?9aVJ_~xLwZ*6`pK+v4DLK&g(&nn`7aml<6igZgWPfbbA#NzkrW?)4CbGp)kc=6Y*t7C+#Uc{);k<vSFr&Q`tsMdH{^#GL*iYzySsa{1l1anB)|bT05SkG09d)h@OX4$$x{$c5X3^729f~*k|0cyK(i5~nn8(o&v%|*(4p}=cX_Q=8~Ik<x4d`Uc&iWw*T^A~q6ved(Ee$s{+foki`I>Ny=F_!Q#E5{3*29c%lPYj9`X?kw#mDIyf3mPa|zF6U`UN<k{FG3<l8zfUe)5tUOv;S-n+P4|4Qb@fkC6(y!PRp)<SxhS*JL7xbQfn0R<i4iBG%TnF4N=O_zVWX8dC-=Q6assn`FPIoC@6Lc?%6X1&ou^sGdfB99)Px`B|W@lmA?!I;1><rLCNlB5HnOwJsYB&`AZz^E(eJ~l$>T1G*YqHr+<Jq6h0+Ox>nO^R<R6g_C{xROU}LJ))+lA?#@**$edrVO#`N={d5aZ2<7DZs+mxyHQ<ogJ>#Qp0oPp2f3va>Fi91Kj%pOE~T+I^8u(;)M;Tz-@c)<_%$o{c2O)2>u09@Q%ITbu{qm3GL-t+KO-ylo4z^3($g|JF^-1^EnOZr6ZFf@98OwlwuN~Tt!X)aO51{`v0Ey7f?--g*>Rb?A4;70u9S1=%jd0vv-agg)Y0lj__O|%>?3PXhB@3!h2P|UV%4`#DB_Xq-e=QbF7PPMKeeZZTJrDg#T&x?h2}U*Et47Q{g-x4?nW&O$8?U*Z^7-WX9eBqTnBRWegHT$|DKmrfW=M;5kN_*!!{XhVwRNQ*{O3^d|jw3YDtpNe~Q7&-7DW0;t8)Ik}q*&72yeb2zoeJ2pM$ZdMc&G<pY$at9pD?amopD-pZE16>Yp;a|6K(>;#p14{naHcA{<QZu;c%Ok&axG?bdO}{BkU*mPbMRxlbl2=sHTRrm?>>b`CTEOUegZ#5s!h&*zWbNmzG^ACh`j(Mt&yaAYT7GgzoMsb}s0c|a+G1dF_<$w~?vE%WC2CGw#U$XVj6lr6Y{eU`J+=#36v7Dn)N~h?(u~`Jq}clt0vjo1F+n3Y7*Kn`f@`~fm9CN_a-5_7OmE1{Yl}OXKn?i1()L(Uyh^^P_qto&E=gABO>U!pH0M<w5>jc>1ef@l0bQH5<_4JwrOiahDsRbcuh?z-SfjD$$S5XI2SfM$jzpALb?vtCL=9R!3(9Yy`fEuVzz&FK3T2+F^$pqV8%Y!_sWweE>!-aCp&OxSo5+nr?{)zVuMe95sX;Q)9||O}s%AcAI5EYw=HR|Cwn~~7LX<lt<p9&kgK};%T9Uwx(8ihM)6)TYDyWos@B;)e0ZPMEB0vypiaG#55dgql^U_oP`YTvC2%s8dgu?UU1MyZ^`rvPH1FS7+C9l=UE%7p6J~GLaQc9V&tB`t5HUIz=06g{q3j#I*y1e=RHQn#yC|M9)yraon8TM7b^Y!0XXZ`l9?|p#;@;ubRBrr=_axJOL>iNH#uH5dzpkMElpX+t@=kM;Nf+!G0=HXnM_RIN@Uu!Nt=ehcrAsIyKKn1}C73#yN4{flD47>QEnD&3HZ{3}p*>#uIJ3=x;pbAVP^MpEA#bYd=Vb{iX?v1Suze4x@`iy`DROiYx*QL5|ak$U<s`K_%mDgW7UMOKWIj0hui3!P=%)3n2=I7jZ?q2`p)b~iZ9mVm4Kol08>!Nu*%!=K;?mu>B<$rItuIi;Ccrw0xue$&DzRZ60bgWteDQRRB<KbkP<^f_9d+v^RyZh0<A-?K9D|5%`)DhzTsLkb>Fu@b@%fo!XcSL{q&iN`<nwg+5AWaB#DQA)~?oOLaZR@h-W_#bX-8ZYNx*qBFOi<md>0q9T&y{M?#%=1<Jry_K>vy872t#CIzp!5emWwZYIq!GvoaeK1r@WQ#Z)w>*e~E3bii>hT)~t;F?*H8DcHGxrLH#ck@>E=z=0oARD26?UiT&RDZSL-ktxxwtiPT|onibash}vjC7Yh%j0@7qzM?!;TScL~fp_J%fyuG*T+PUGTez$%`c4$W;U2yMOrw*{7gH6CTm_*ygsjP|<(n=)`C78aM`yLJ1JuiopF3*Bpi<OFyrt|2{-+L9RmM)6hmiNu2X?@xFo#{++J9g*vkznuu5!skD%+psNHSx(PIJ&5B+f?c({pB#1u+exnn%C}i=j}u2oBG@#QdZP=)W&o5Lx;~@f3StA55;Ff0iol058>h*HhtcYaammLr&t18U_6#kzvVsbWd93R8e-kh{8YyyaYcv#@@Gu^kPMTidL`EQ)P+rCnky69FekbXcFC}fCktJl-}jvQF4BGyqPSoZFb(ID@Vq+bx32?4gyh$A77I)Wv++zw@K}^xSKZP(CtXQY{BORmi!76`lIma_ip>P$(wVwgHaO2}HRP98!>4JbWq`)SYK>y8)d8|>rA0zjoRYQLTBghO7uI%~zl_<A5-=0#n)#pndLKm8t@(f`i(&;G6J7P+>+XH%x&#A52Pq`PltHAGSa{&RBEuIsbpwz*qk^`Hj&#JM3W=MH1;XUh?D)NH{l{+2rOKm`slqyDr&FHGCG~>IzTTVf&Yj%P{vIM&Ep=I394z}#=w2}S9JZ@-R{zY`=*|O-(bfOG<X6)E{i3?>w&sd3Xs(HOe?1KQJG<u;k=-G-nyv>Ja4N(8TFk?`syKf9>=;{--8#nZcO;^X38;+(h1pyYEH2Kgu<A=sbVt`@NA<v5K$Be;>~r<?GO6mTy1VUBTO6$waEcfaHOj~X2>=RJreSTMkdU0LQ$}MjVvS^wAWjh@5F@8kg<-mIia_*aFd{&unJ_L3BqN-Z0Zc^DLBr6p>;VHp${^xs4;~cRhAH!<1`QKcK?M;s009M+Nr(YfMzI`hvTQ?TnabI6U;^Q=JUlKBOXTqRTx1&x9uWv29U=jMC{z#$fO4_PC|qP23J(zoutpR#X+=0#XemIupg`F$Ih1T<ARLVXz^DX5QGrGeB@h!u<RPMb?8Cm|s;^R=@l~Ggs^{{%1l`pDhqtf7Rdt#e*5_;b_T?qK1|&o+Ovht!xKQV!{<wJj;k-X6BAEKVTld$BkJ&Z#XVj)DFx(CeB(}J7zGrvu&a3vO9$*?I=Z}3ZKY!;cSzF6w-b{xg^Zn1itj-%ZUwvmPlfjx^{PK8pbNy}X+}sy+sZGYS<z0~5^`E<`vM;Vu9L}|Ibyp>?-&h;#^1e>qN*Q#u)xgqq^YM07;{IhOp9dRHdQd(-J~lo+s*mae|5w|>7N$)81>W9o$Nrl4HmbXCtD&^XurLw=Z6uJeP{`A%z#|PInGLL0<%PTOi*LNZ(FJ2N_u?+9`~IdwQZE}mr`6D1TJ6(Ht69x}3%%IU$O421zk30rQNPyQp0Dm<7tO}=X%{m3%YzF=ZT9U`#l7fX8MgUv@7^SX2*w6>u89qWg`>Hid8t#^Q+Dli-SBXZ!Z@F6g15PM635k8ZnDXx33(*2PP@9hovP~o{i@FTPS-uBbI17Ji2Kgo`jl07Ir)|KdH2(sR~@>hx?XMl<@fK+N|X7i`?{vCChjvjzxVv^UtP93=6=qei%-Ax;jjAQzcYKfT+R32&qQ>r$(roEEB#h~tJxIaY3jpgd`DzoZCqS+=Vo<JJzx19zUFUi3~DV6%Rz&W2YlBc<Ds>ye5l*XM?~Yc4@yR*WqdT$k(Ln>D3AaJ3oJTQoKkYz#Nvv8xjdN#!-(|SP9NQ}Lf40b@n#nV1dyh$2^s9c#ly|AM3_u75#mSHU@lI+gh|7+obm<{%7!LFL7YTzOF>P9G8$YE^~o-;77->WDg?qJtU63WAWAue(Qq6?WtdDR1-d#O%Sl(==2BEc<H6c6vYN5E?i68%g<q^i!m+&XvNfAs=3~d^x9IdGB6GHD{(IXmx7|5t=D%Fm)k^Q?s=EKT4(=RgcdDwVcQa>&gyU7L601?#NW|#`(K0F!5vNlK1|@_6r9zb~tAVL1VTdSUXn>(vmZ_OI46q_f9+XOE#rMIoPHn_O#cGzRA~{*sNaeuFxM)an%1|m<OVTKMdaz)PP$~})n*qTPU4c+hW%K|M0?}0jg90e1YBeZ5FrcVnR30qNh(^hZmC;6xDp?iLP*Dhx3IL_GEDcizrG;#qIv`FR5hEQCBN|#rMTA1qP>~=+DkCIpouoW*w2_Tis5EhI*ezrN00;o%q5vo)4T+-?i6%)QwR*JV%FsuV1~$=>0vQL5LJGjh3=9AS1Oy-mO#mcpC}RSB(hvChMzVeD$E!Dz+3fafTL+NYYmIOVW>4>S27o90AZ(5Nf`t@m;%4V~Xoc+gUEJs!sX%aI3|T?DEeoW%TG7M+_<gb+q!v(N2~9+WTD3QwD&aN^K}w+zhNZ=eAEZeTLS7v4%`}ef;>vSXns>gt$81@Azitv94HXu^rVX~?0*ICdI$Z~VTef57(1{;OE%)2(c@;4;ILy3efH_;TZ&eF=1BLGq(`rDPA7||C8yoPCb*kY4;%%5zT=&b*YzTYXsw8g_pur@<{U!tH+kd=LgBV;Ft|oH}$bTOOEC^?;&kUuSHO4J?`^Fn^4w0jQiOWX?yg#I{iP?(@<M9-XoBwtggm#FVI7O9a^9~af6Y1ZGXay{4?I^@_fGoEV&Zb!xWIKcoZ43pui~qkNAmaX;P0nE}U)$vh+R4zm@|si2RE`0($^v#IGnnn=N89?ajyLhl$J~W#7agJCI#mW}1KqDV0K)sq_S{;*Crf6vv=BKuESt-IFQi1~>7FgU5eJPAFwbE166Q-+qkV%(O18%zq6I;lDW`|e$b*6TXKm<Iw)AcHW(ydy$;wCv?-hQ)k;fimHUF}*CPCP+T7!OCpt&1gU>hA@R^Rlg#z;V|K#f(Ds<wmgJvqn6Zm03mgK~~x)+cr)?x`__z?;dYeNbZwl>2o2f+wbO42>oe=<yub??^@W?;V_}ZPz3?l*NSucv7qE-wisgF|u~c0E7{X*Hgxsl;cO!_Di=R;3<GX0ZbI>P(IXd@yC(tWnU&d1L=P^9k#o;Gz(He90z>jXvE7EZQzU6rB24ZlegR9hNM@E;j>clzBo)Cj#LC2()yh<L{_^VMa|-T+Ek0i3TIpqP`TLnj62NNhe=KE)GAb?e*_^89w9ZfdauqZK}5Gnp+cf3KbNa4GSTR32nD~J>;FsJAehEENJBSSSHX0u%_}xN<%iH~D0>NsJC$?1tjuO<JiYNbFa_A(F_p*los|-dh~;JDdI-7+65Ruz6Y(j~^xEUFlbBox>9eP*lC#2TEMEwM&7cLDz{;W=5<0oMA}ln{_GM>$ia$FI6jVlPz4jz%SSHf<lmlur3~}Q2Iu#-yl{OacfiAOJRaYs?eMb(o)5TJ(i}X!W?}paiEsXue+yjNByLy*S_nq9)Yoy*vpy1-Yu5{2(xk1rjNu`n$n<|8o9j6Y!q@=x+LfpI@fGESwZ3<k7)@%oM(=X2b8!T902RKvrmCKeji`9vXc$s{kVt`7jQ@y7n?*6M$oKZ;BG1C#-FRg+B3M2YAE;>ZvH{aAqN3S>8{*~K+UkvvYvJ%O;eed>)7od6ODyQ}ikdxQlS^gr!lywWDQ0Ru>I!Y)A1=1g~_KV)SeVF#`4+t`-G6LX`1&S={F7KK@cja@gce8}76(2ulU!^n%jl@#$umYL#6!Lz4-DnL(8G%jSG=`=Yr&?g)?LpSU@&R=;=s~skh3ic8jPsvXk7b9uNvGj?aeTS%zx%?t{pQj|l|ECJaGtCk13+nEA~?YdN$md_2Ci{O1^IMY#Z3V}w~U<%pLY&l2I@K(1%a%m1GB*}l*(F5;C>mBgGpDu7G?)LIt1QZ@|FD;ccc-V+Vqc;`><wXODt<DEBsBYP2W?_=*~0)rE;BS!`t6=a4a}|ewn_lp;;}%7aQ?QCAkR57QLRhldW}YDis1K%D{*n1AYWh8N`I5J8K!-SM2M#0C1DsaF-MXfH{1in8e%a^K!#2^B6ql3PH`^1EU3sX|!MdiHn_hRb(B7HEDnJZ>~o(H*7+-O!}{On0QG8PHijp83x=HAIz%ePVlX0sBmjO`*)71`|T`pc&${!NF)=!)BZ<;xFrT%qInT&sIgxHBAFe)qa)2J3V$%uftAa|p4-xH8;{#MS=_A~KuCx1RPgCKkP~!eatSd=drX?=i8Z0t_Yqd0wsj^zFLo9pHu(u{?n`4*Wvv)PyW%aZeiAYfdj}ze?w<l-XZs88zyszd-~a~try)b2pUvcXUGzmwb3aMFc8QAL*-xqPVf1_jbo@tJ*a+vWZL16BXJPHb0D?aw1@{$L&Qz1${dmNzoTE}s1J&Q+RK@g;uXo@v^*MuVy|O_CMW;Zp`d}~G09;)XHNOuFlBS^n^pGC$)ivZ6;JEOoFT`zBdNb<=o`KfW(bXjPFRzB%KNqzaQu>KR?9Mg*00<^E+byXiUs&sGLkrtkiV{GR3&esG`zadneWFUDI%S$2>ho=+fk4|}1TxVJInQIB84+@LiprCGVr=GwMhjt<u9!|h2<mYf|2RGfvi|L<%Z(kdhe6|x+>oUyS()m&_1OP)O>yK?@pzM+>Jw7pq!%l6x&bS5Nhp4d9iSOwyOk`l!TXAQ8xTEWMf-r%C}FiWW1f6bNlO?CUP<H8K3$tBD-5Cc-?z3I>5kSTIYHP;7r;$z293N3lJ&-n6}!dY2%^UK>Fm3lXko_j-mFTk#qmmBxOVFIV2D>@wa^;~i^rWP=BInGS>CtZxvonAfAkCujzD5_F^mG&XRXa+i2f18TWncP0xXO#FcsD?L5%+&byCcd#J@`R4H_^;D9`9ScUED(IArNf%^f8EQ=pgFga(#5qjy}upo*k}LwVt#8zmIc<rroW(5IEcSk2}%omu?}U{*_6Aqx%MX2DP?Kfh(6F%oz!PJ$MX89BGjivtMuhX9^oFN<cuH{sWgq93#WKA2+QY_eW4BdT;;cBRK*!15Pcm1PP7rBf+XO1P=-o#+eBXlm`gwu6|ktkr_cI7rld5>=132v|*7=p4q#YR|%z!29y^+j*@NbRQ?yrR91geUe1qGz<3x0yKA^C{Hn}*Q@9}xi+JabyyiLqPQ-XKyMRU6DVG`&(%X0ta>0Nd#4OK!n~~*QHu2Bq?51WA_+OCFNg_RqsI29C<k+Zf`nsPZ>gTsKd|yM<6R}lFyO9`|0Y3AwR1YTbXH72pwpzUwKl{yjzN=3lLA=M>Z^94(N75<E}Hm=k6~r49%!1J1PCCG*i}Wu@61_ZOY4+n>&inLl8NAv!6U771B0O`2QkuggmFa+8@NcpFe1#jYPw-gNTCke{H#+}#&=cTDa4mP9qk$`>AZ))kPPWS6yTz!0_f2amv|7<yHSPf5J?CYerqc+EYg+tow2CxV#;Aj1r|v6!HdD8R<={Ze!8rOenfPV?BUpz6YmNDThR~nMnMd@-||v4A4Z5B`pYaG(ul=k!@sibKI#&GtpsU}tCxY}QfkAO0i?<z)gh4%RtnsLip@khRZ5INEW}bgbJ|~#WbQDHUOpnE#dNvg2vdiBVVhnT*CUkX1K?@VHwu8uOHz~6BCfK6oK(J1nif=6GDFzB#bnlEF}nO~UaMi;59!Kb5Hu;^R2s>jiop3P9?OuUE>xNFO5KNYO=Sf7C>Bxps+{Rd>Q?!_23mmQ&WT&J@?p)?Kego_ZIi!-Yf;OF?{Xq?1K>h#j9ul|-AhBZcGKWl)wep9JoKC>{7km*h$kX`F4?*lT|nXv-k><4dSbS47{BX{7cGnBSOiLLTv*6f{e;q&rnYNAmM}Y*xu`4K$L*0GudN5i8R{ZJVhigpU&p~AWX=81$7lMd_by||2G&D60P=ZjKHFmqF|gFQZR}1f=)K?c&9|PqifDu^vesz>tjcg3u%%E}s@D<kZwIDQgWJT|&f^#DdNFg86JhB$#JfDVHP&e`&tucm`js9b;J+ZG-ww8=AUEB$Knz@(%XD|5r(qoe!jgl4vHj+^?uiTS%ses#&%A&yUennUN)E=%<13<Opqn{F&~sRAJ6Mtzrxy3tR$=Ul!V{HsxF1NOmQ5VTZ;5yDybG2{5@cZ}-h9dP-6@l8!9g(b=<~pH0e~I>Bj`v;LlbRB#1#j@aZ~~fqyrUX?|<<5lyK5`oQO|lbI7-D+0aZ*;&^MM$G;2nn-0X-+;AtE@29+IWIyE{-h~QMji?EjIs3<C+;5(ODVp`clWWp7y5h<}C;@5JugX=y6O`BXpMBy*S;H>#8YDJh5`E#8h%~2v^fS)t6UYe}mPMo6l&-qag_{D0sjeh967L|}Nx<MLTJWeqfLs=cDxNwHcr%q;$9MeJ)@$a4YGhWlVrZ6$WrdT{<;8)FjL0r%o|V%C+U>_Mp-kHTuQ2w5fr39!&wq83Hx$jchP!<$j!{e_Zl^5G-35lJ>1{e%Z_N*6Y0;p3%KTbgdUNOiL_7+8<PVKg<uzn_`b6T%Y*pOSenrabl1r1ZuFN#@Kf~1TcL0vG|75q5;mB#M)YZ}$-kRAikVNF%3PTkG;>MDqjToeuBVgtIcMDZNW!Fa<O>B1WuACAhP#L$0xAdGiL>pJLyao7mDb7|vC6{7US#V4y;{A-qFqsW1=<<z+eX>Ree9}OI!yahR;PnE*XZ-5{b$GP;vXJN%E$>b1CUmoL0Es=`8$}B44tK+2(NG0$96Ne(wZRj3c*AO9VhwnCS7VuV+56bBmfd(WrI*!!4SO~fJ3=^}b$_W#Vn$<Y>K$3lt$8_Ljo|@Ezp{fpQx@Ud{LOp@o12FN&^jZLN`;uvkS1KB3ZW0dePvJ#WJeHS%I3Z~b-@V}%qJg0n%{-UQX=2li9hFYe)vX~P;#aZw+;V07H5n_6Fn{VX2jqUvVhZNeC#Bs@DVED!K?TaS>D#tH!IG(6~V6q?NL2mBy23FpI}`jL2$)qT@pIfp*xs0lEU3YwnO-l3vUO&(})wI&u*he!bMRQL7kT^g_~WyD~H5B-X6^C5muo9^(hXhGL{<@wJGh^wC$w`_gtPM;14H7D<2<aW>N;8*T+R_*^=+CMf=`688bS?lAnV?k*^)UB%&c>PT8%2F*8?xbZDmN+5>Wi=TTmiHkMqW%Y}tMB36b^QHz75EhZd|vndU(5;v+BRBTF2JcWl5!4Cmqn?lL$bA2`{R|c*lTfxWG){Eav=#vNkIIrmjVQ%T$X7;$N1M~BAx4+kzrPi2HkVt_8C%o3TpcCtGhMQM8C(#43LL*I}AB7PUCSa{QH20RHuWoq{%OHeTp<m<_Cj$QQc{iw3+0Tv3fJkq-fnQOoSd3VhTrL80@Y{dj*c;#s#8O}zl`u%wab`qJ)}YTJ5Th!X8x4tlW!`=>cnKeJD}yA>Gin^B2(w_O-*^@cB=hG$1iAl9ncco+e6{%Nip9_cA&_=SOoQ@}Ekq#FI7G6vG{dQ;AOP6>q<oiWRwI7cZCPi|9Hj5z`=fmky|Kmh=jNbT`6VagalL<r%4q4TJ-t#`auww^8g!MGqrib=a$T&1vB0`w;oZVvftL{c0}IWLxKe&tR!UUGx0{e(49Yi(Cl8*h7DzIgSDyt&7<z}nr2k2VA?j@A!$Hc<46YIb%xEtA$#b?qOQbB~$dr=5^+9R3#%31~ga4^5?q|wgQSlKi;A0nd9fp%aT_P5Bn&B=4e$c|QKQi)OOSSJQ?@U<&j4s+oK(~Flw|Nf75W!GaBj&r-YWm1KLL*qfb<i6Ky%mwZ#a2*bB;2KP%+=v{%%crU+;vI?``8CZ<35$MW86IFfK<6d`4&<MjX8$WDVAE7(h+0Y$d>BBn`A25Pnzl?+W>chPI2Ejf_4G<?duJM8+CAW5v@ZmLzJm`J&frm`h6l2N|UEB_xtw69CtCIqwY4B_P6#aCUXlP1e|=u6Iu)vIcb;}?dGV8w0NpaZ+gS4I_iZJZ!HSwzwLEL_pos5v0olYsG=ay>YDc{_;ri-)h)0YKs{!T^>(pb)~7p@r9cWc)2lBcbe>1R)O?H`HwV`_#7?E5#D-4B--Dps*C~N``2Im?5}(`ShzgR2pTRK>yKtd2o%d$?!SrcP2i^N%2y*i5FcC98oa4-y<nsy$9Wct7H*_$bY6j{n!BDmaNePjv6!?=k>1u1(n65kKaSD>n3Ddv(;u)<As2VIAm0~o??N*-)e<@|)Eu*5h`aG1aq~VtoH#NC35c;FO;*bU5<BI^<U)q;SZa>8ZCeTlyXtTqaMuc>GYTsRRf(*(tlA@oTZ+|GhPuO3|sxr5YKo1AE6>o>YV2O#L%Rq^?3z^phg#qGS5<AkYt}ci384*^Hb=00?CCHwj;vL+RSLi$@0iw%rjsnxr#&`x!W`(a?82SJzgKltj2gjA-s*R}p>FvKZQVjBYo~Go)L%>J3=Qat~P!?I-7sXT9aE@a?eWs{*qMX+!U<nt>64*eXLRJ{c{5M9lCB3dT0}LoYUp#cLM<oD=ZEMR@Y!fk82_m|dGE3`ZNz&{^{s9DmMOR4t>p4(ptH`~Pkuroow9*OMs7@uDRAr*|5G8oiIcur2Xd*dg6%7Sk>~Gkj0md*_R{~`wWWPsn*JaWOB)ND`W?-1RtVO04<?dsyKF(c_WRR=1rEka1lJ}_Ps;Q+QkpIv+-}uRDcM{2zsv{3pQ(O()7B<9~FNv_&Orw0O%S1Bi*G0IW<lOr<IXFcQP6j-7b?!~1XT>064c2e{n6@QhUS-%mv2p#U3H?`snz7m{tV1^E^0QL-Sh_LaZs?EfK{e40yq;!C;Sa?5(>G|S>p|3xXBfRNeIhL~C*eK2q(Gw5=qW?W_EyZ-zWy}P_cEj|@D~6wQHp6lS@f9cOuxRQvrm{sPtqr>iQ|dbg*l6@bL>qEySPjwa<H0kw+Q|i-27|Rq1f<)sGE7;Fie&AB**%BvI}C$gCC95jyItf2>!a`CBlfR38^CRiDSLrs*Wb)&-X}26N(;RlAsIu$T+|Sus~>@16EC2hjd}a2AL_Vy`&f+8%ALOO>gqVrsGXMk0Hh<%Yx26Wh|w)7_^>ZMVu9+<(ks$u<pl%T(P%IBR2vj$AD^kK;rWNG{7j`sLRM~_;(lcX~m_-3sgnJqz~v~(susc5^D8|Yh7_v;}cXt*rM-uPGsrb<}s!Q<DGf+f=zu+w#!IP7_1j9@;y5mIl#dpq|W3;@DSp|OtS5g+*xPcY|J@I^yzheWeKYaQ=8B6!-I6o3XC)68YWVGQgk39TIzFc!VWt@Tg0Sw7N`!Kul=b(eb(3qOf>pje8zV21#jqH4;<NZrcI|kpl;Zm!$ony_xr%Z8PdHyaLSdEI8I)24uZRpvG=MMLp>oKgdj~J`ZyPzW^dhrLU0mTq)7F5?sGApOCj|G&KAZPGL!rQx+uFqRN1SGSibbu6>0j^(=-&foL`)5%Hx$d{Uvr=;LFEn3lR4A&=K+8unZR}J;K0}gUhL2hoM8xVI4Yg{oEf~8-6oC`xy|6htVG;jB0AU;IISRM~WH#QLaker2wxmq2ei$D#-iSaHrot{sB?_iBbY#?1CD3UWH2fWIC<wjd@xv=-iTWNjFsn!=LFZ==ka>=y5eOyl1MWW56(Yv!LR*@E0i~Mgfa5Eo4@m7#cj{{yNCq6*h<qrd?)Kz<$ttUDQCXXRr_P$jk~L!&218PF&`5Xyg8q03zB8-)J*haTWJ{Ld4COU`#t<VMztcy?c$ZNnp%ucaaEax}T`<rwQ!OQ%TYnVqC&Z?OKRD?Hg7Prhr-AyX<U95SwGfjjL%^w?GtVH%-g!f?0sG)kb`|rZ#f+Hx7<RhK^+W-&b(4{nJLz@XBvhp;<IO%cPI{#`CUSLE0>@a@Wa-QJPNPIt9rEGcL{K>zrf#N#F7OJB@otO0xjk`O~gYx8NSK$i7&H`S2gP<n1nR=$bLf9vwRmcW6lZcAa*_&;nlR*(8P*O5%V~KRT6*&?*Olqagwkly_(i;T+%O31~nJl^NWo-P8w<t4`Y60UNh5?uhO00$mXV#WPF~;X`O;l6^IGY8$4HPtgs2voF|5JmbLXg57NH5d69WFyS%1_-oz+ilGOVqCu;*=CDn_C<8BJ6*KImn1;_wIA%5pR#EcqP<C;()I)Pgy-*M0s_SgV5QfRHd)C0x2lOH)6>Vy6><SZhDIiRTO!|Wd@t$En;|&f93%j9F^k#t4ghkXLG(dxa*DH!Eg1nhS43HagPDx_k)>`tYtsv*xq$m!2qnAxqjeub?Cj<MByle(ab9Q|eQ^eQ~BFITN*u{Qs=Yx#n+7$+zbyDL~HdkqjrEKPs^jRU0K+DcB)591xm&l&fA;K<4MBhelmfKd`k+GJ0nOCb3T5&KN$&mkp%nuLn|6}VZpsEE0{#dYgS#NK+gwYoGM(7%=)miM>vGBBLxav6X<WaEc2KAe1wyUA9vts<CzQE}Ty49;~6vc~K7e{wdR0GzK1H>>LGZ|2We;<B}^>v3Cmz>it-q=G@8M8cGvKDQk)V!zRWo@bjX|}PMpaW_)<#Hc8i)gTDyi)y6zv3r#>XuQIXJdmU+LwPXZU%|C0cC9U)o<C%;vFvfLy?j1DVo`E&J`I@=n@~6p!$%3vtpI7)gbPonsyQ-J?H#da69IKC$*09g6_GQ%rg~OoB=XhURb#-hr@c=>k2ou%^t3Zc@~yV!RvNwpmu-#VeU#<Iq*W4SnrC~g$fHmd)g4p{=a~?%(XBcXfi0uv>yfJ`PZxhRB#e-3Cr|<l1rWjctOiGoOLt3QoU6xm6n~wz^}}{k`_K&nZ)5-_di@QtQ>2Zu4P&wz#dT4S2+nvtN|xB(7At(rlzpDTg7GJ_NF4NN}mR#V1KbeS<SnCV!*YFW6tB$9R%k3X>-{1VHBK%wg|NO>Z#zyY&dkek{a?c^FfJR-lz<sk=t6kkltvaKSgP<015Cv<(DD^2jd^9_J^;;TCHQN);d_K_OM{((9CTxO3F7{ELMHcNOBf6TAFLMt(-&l3NL-D6k@4&BsEJb`c1tuH4AqyHZcN}vk<u+ak^tiLMnY%sD2uVz_U*$PB14qsC&Lst8#8)rT`!_?&p21T>sh4J0iJ{<&LPCe42<|!NCEDd_v4z08!V`+tp1|+AQl<c>Zkx>a?V`*05?j)^Xl@VFuOfB6a0z?~4cU%NA2BQU+B&ZS^iIKz<sh7uD$Z9^tanW1v-DXw3j0xtiR9K|^1WZDufAMCZCdi-rgbaSbitoEIf?u&F7I(z^PAYIj;^t<o>}km<{4@s@}Jjyte$038sjRGCM?m;Q)>kwLsJa7_k`@dG$I=*N>9FUs=(a5|wAJvwpnc>5KsR?#ca=<76R2~)Hid|t-1Ic)mO)&J*H8$`K8+AoyZ5KFJ$(u<=w0Os#B^>@?*Px2TNfx`%t!HPJS+!XL}=_u?HM=^~+fOH<wKi7j?&Q-Y~@&@ay3ZXx*lZ_RH1HlFHS^<>7gDB~<1j;5}^S@u{Ai4rj-=cYeQAaSUSIj}TbXbgt3$dv_ra8r0b~5eDD-0~!gHeZ1069Eu4ty80&K)DxYvj-nw1<tL9)cuM#bi=OD4{-P`Rq2eGiO={jnUX#3G$+5mRc)!<d4GAY91FYf>l-QzK}L9BDXU0CtCiVZhl9?Js#^@+vaNFkt5)1(f@m(sLXAC;2LaxzW6IMkU_K%AHRR^k%Nzhxqm_ONKZa?_8uKmGG84kjAH?mnHFzQd)7;<sS1M_J}mk<hp$Q7OAOo7=iI}mi1%SB0mpE$?gbRK^N0hwAoVlO))dD=R^bUj7)3d(9<;nKLem<*hKnK`l&Y528WMuKZks?e9Y{cmR&$6pY%=7`fodPtljbvL-W}*>$6&<6ip(k`f*4hrb`9OHwA<%e3|P-N3RG_Zic44s4WOm41EHmGC13{t&Ix}2eE@v`-_*Mmc}Ix+LUM`YT7uF`s4IR$+_u+*N8vKw&lQ1Q1H*SE(<2AvW1uQpRySnID^K{PH78TP=tb0->dfw+A-d0+dEwTn3}L1u|K=V6?mldop^c;I38P-9A;!88F#bn~XqbAGwh^~wK&7o7)41pe%1wYN;b=6-YhweXMHcxhluA|UD7;eF7KvR-h%+%I(YL`MC2jJ-5k-CsqB|-yY{`N_cjL!RzTvIi8C_qY?Sp6kzKXXe8D1w<@%sHYJ{MrXVyLD`pWw&82e0Dmhv{^_N9j0av;y0QDOjB8hjLd}1Gi6FH)vl%r(dhmmnfs;JD$wYp`M5sARb)uA|pR>FCJ>EEB8`tWzd*AU02FzV^NpaNKXbS_=@o+XO}muT`atX1E;GWbIW^W4ig;;4hLTTNeVyuxE{B^j77@Zm2h5Gp-~%+n`GR4Y1!WJl3It)I?y5pa(qj{nc=;tqBL?(iz~uK<=(w;<XzuU5n{3y&tE<xwg@96RtJa}1jz;(J=771L*N4myKGYdn=(j*sU}C#&LS*-WH6+3d*#)5+6>(oa5@rpL#@Wi>ICXoI25D8AI3nbxLmNRDEEYr!0o@N14=0RNtnn4AD=+@_$JV2b<hX`!$OFK1&Y^#*rQgbUWgzff(hdU7YDNg`{5n=AOwc2s8c#xUmfG(5Ey6}jr2TEvL+qVpi)ZsmeN3F5D^lQlO`F~@Ni|t|0gur0OAkNBdF$-oY}~>{AJ%5p1P|ZQj)I0e5nX>RbXmlNY4u#$+T+()1at(Af+9aKXKQ37g5GP+=QSqo(Ldis*<SZid=$+bb<p&-{x7dgpa5E5EcJ~fgv^|f_1>rp}2xLQ#kxcwerlbvbK%Pcqdqv12YOP;RRvsU@{=82#*}={q4|^{m^oVi)TY8gDe#f7ZFrIOY3K^7m2lLJX~n+kK3BMAnPO-Nqv@TQeMri!*5p^Q8}VSgvPJ5r!FADz?;S}Ffh~w<+0zP8@a-O65KtZdn%O<^)7t?GBVIW%NBk!sZL7Hko{_LFGnPP^*(uCKiuO$V|=S=&l1Ck&@KHCsoy>x*X<eP2EGm$dEY*D3Sup%?$+T93v-rf$Y%i8&_9N$Fl+)O$&4nT(zt*G2|X0KAyym9bC6^)Xy;8ne>rPN1r}tZOlP_?rrF{g1RTZ00SOQXG)0GUC}B?eKD;+22c<i0Rj`yvVBN3+`MXJ@$CJ+?=l8+RoV^X+BT-8#{T2f$ix+C(k|UKa@YyI)7V4Mq1n4XKqrE!iSu<|P@i0_^TgErpLdPsYbBKmR#7CZ)qRk2_es5(ZEl`C@LGOCWJ&9+!Q%BJuzBEjd477I0pY|wDi-yXLKQ*ah6q9R@J_^p^NhmKX0j&GZVfX44NT(;1`o`2s!YEd^uOB2_UobDKGn;2SFz?_&>aOST)$0Ag0gr$MD~5z%u?B}N^1U5hWuXmRqR1E-I!iQA#&9HL_qPF@sB*!lvJu(Wf02jC-TkbNk6CPgT+j=6gmxremi9JagOmmrYx+=;D%*Gn{0?Lb5e^Cezx%qiDULX}z5YUKS|gVWDyL^Gu!`XrGPu?_OShXQu(aC)4P9D+p4Vf$#Ha}|;}d+?5S-9qA((Q*nyN9I4R&KI_uH5$97aylfra6Fz@{tlG}<z01H{8mVRn2U`-?c96-CUonTQ$l5m6f2&_l%dt=9_JKOu_${J;9|ect>p_XGW(57bSdoZc)JW1F$cV<>19M~v4ocouG??;BL{p2fEXR=ft^K)k#^PwJ0A&wV`fb`H^l1Y!k6#x))>(PL2qd1>C#?AmW4-N<h-X5+rGZd2bvpDf?nsgNQ@XBzm%0pZ}1i5v8T8QWkKp0YGCD@(qosLy)t&(^!oNY@LMMz2@h@rs<>Hz(LW3vi_NwNtPsyZH66v_)88KBCgAVfv*Ro<n$ZUyH_DgP~!knmu!^b<L!8lgWJ6-0o4<Rm)`*gPUx?w~3kEvE@(Wx>0B=Ca@E;g=o&u-iOpBhCDiPX%G3aj-~E^vr&I^u?eagAHc`so3y!OvC{tSEqsfmt3?QnsZ7Fd?kLDA;Y{+9l}0n^ncv&}OX>Z9oW)eganO4{ig>}4`VSddKAcb>hkWu5;~23Kzt3%R$-Vr-An}#6Q@SM<lkQ9>qK$K|n0p%C%VNi1dAP{q66biDtEXY%Pdy6>UHtG)xGB}+43>fYtA9sKy$#!cBuHPTXHd^XN#3w5F)#F<+PYP-Q$%piNwe-TltjU81`N5qc|3x)jLe13%A>=Qp~V*<Z6o6**fwOGnDmMj%09MvJA`v9EuP&IX(Sx+arfuJeM<yUi5saZR)}qi>TJz^DGDUReJ$^py~Q_{l*VCn^-k9mHK*F-?)PAL4u#fY2Ne|9Lj1Ut(kF<z|Jl_944i?rk&X&DEgw2tOqp_Tg0Zh#^d;C@J01iW@Fuk|kp&ZS*e<;sw2d~F8sVrKu0rHw3=bRAQ+gH#@TLRZH!Jc{2(mEp)>@uVxqKgcu}P*+_rXD<=?q}ErU68}@+nj0q~4r|jnrDFW0Qp4aUA%uTrv<j#;@tH^*DAK=uQNs6KwjS=L>+`v3GIP%`ddI;a3#41pk*F63g&e)&}7~R(1Y$rqHexr@U2wA}5L@cKO_g@J3DZdx4d<oSfa^nq(fZM&@;JJQmi8$ZZP<0eC3)vjxK-N#jF@a#fG!C4@vm-tlBqOaa-Ja2=lyr?m|<PHpR2GUL4B@M~=ws^SvWzS7M_!>?3ob-rR19tjF>b_@WYxkIFD;)!N3FL&<ZtvjV0djo=ZXj4^?&IfAQ9uUyWyg)GEiTAZ~#5zjn&pL68tT8oQxQ=WduVI(5nyDxB2sA0-F5AX~f7?V2I&?pVTC(<CwESP63ywH)Y^i~mDF6kQqptRmODJDUNw6yU8(akRD|6_HyUh^ck`ciP#|ku5o>`D4-2zVOycjA1hP=6C;kWU#GVhE+xbkMDNuPBVGxhTZ<4oP>=P@vI=^dU2Eld&}PIKXFZFh5&tc;t<b7@;>h|{Y)<xp@GBkYJ%SWj%MJ6ax!;<N=d0`iJgzX@xc;E?@wAJ;k0X3}i#vTHvM1pWSaDrdE*a%}{zrk80qmMr!;kaUdY*Y2+zt7xYugUY>S7Cx`SX-$I@<|Vd|__(H2`x}m*nPYzsGVeK2R!fKzVl=(k6LA;jPW-rm+KLKk!jamDc1@z9X5gIn;I<71OE*dy<z87)Tm^r;g55YBz^coQTc!n{RzX~TK)Cw?&wqB$D&w(5Hy|)*cd|d|;H!>#m{YOgCFRKqE%0>=pXPZ6*tS*#f-EJwB{CU6VT`q(_2`Z7DsetOQaJyAXB(CI5}fDADIDR<wXQa&zB~^Qc(yE^=O3@SGiCLw(bNE06m-Qela}~x4>z^6C8rYU_BYCh-pwADmy}+W*e&E9J%ZCo9rlWA^6+v=b!8nz1ij9LlmT3Nq3!6Cr>bvb5|rAK!N`4z?k5uDw(+A`-$V?Fj(PNeHKa*b={r9dYB3t*vAzHX;e_%k|4``j&KirIocHMNRR+MIkY!jIynR59xsdvP$?9MOx)`U*ZI2a7QTPWADL>MAvi(wHX$^{%J{{nt*LXk`jUvo9@21cITQH?|FYOLP*wYf?PwNJnv@QUC%rqkIK<rVTEh^wQ=VU=L-iae}UCKQ7Xko6W3AAV?c~Oj%;YjqqInBaX;-UWLkVT>zYW7#BPyHN0Io;N(6NthHxZ%^=R9&hmjw5Gz7^yCMsGeEWlbcMZm}u~Z=`GB|mC{-i7WfDW(_`w~3ZG%Hxf-2cAddt~V*=*`1n5!P*MPWn%kEeXy<6QY-B>#T?zohRnhaT*GMMhwLKzrrpaoKS*DiL4(OqglHKnvVx6-TFkxV+x$uKxY)~dEWF-C%{3)A9vf3AsvqnBpifZw_q2u7>hkCyE!CIo30D9Lx=Y5UG^2ZPZh<^rhSm7mQm0%#Ngq=H$L{bwpQ*<msA-)Z7SKI}m0e>4Zx=s{|8e|N*94(+>eMDKVtzhtfIE1*{mm+<s+J}-g^=Hf2Nd|`!8s3J59N_{E&jW>#f!Nc$^%G13KJ*QiRhEsTfLEtX34J2T@5-a*wxRmoP9cKSC<vyZrK#j~N*jyZf(QFg-xxzZjZRlKT9)f*qd_fM!83mb_>=6PE=^b8;3qrniRhd{}aXFD})Wosm0?Zs&sOTtDq3dTG&#X8E?%>W{{EMD5HPVq^He23F;5l&|{|Yl%oW_jGt5i}T6Vc7;w=%rjbDXnsU=NRGNfD1MmN`Yl+27-;F2VN0A1;D$#FgrevOLcV-ERX?BZ&k^dum^BbuIBk((g$%LSnEj%M>GA>&%L^iY}9*FmJC8mu?|L1Ssh$gsQveM|0hEwGhuPO>3gBY)KYF1q<61`vJ*y6H0o_wF~n-HnNETIOyD%M{;P`v;Z#^*q4%;5qVQV<npReq&M9hfV`&+K`ODFi2#K~z^wa2Zm*+Uu)P|l=f6*#9J(?FU4%qNaJ`xIfk~U!F+hal^^I#h$i7ZU=c#lUYMwn=gu@S_yVfGcPZUD(epzgV0BUI@3>dH_g%0Gju&{~?u7J_XB$G@s$+;Dg6eqa=xd6HVeQElN1Q87!@e|F_U21I%ul~|dE9Gz!@8=q6R)f;tqh_Kjxlk&qB9T0`_S(r_gK}n_luccUOrwg~vw4j+B4nDid2ks*o-ZqrQV_DGlyUA<CCY0ZpN94-LPEwI<tL<3+jyR;*`~z(1d*u-vYvgUbQz2rvrqJ_3$Jn@PxA;V<E@8ec*{q`%Ah~zqJJBj;EW%JTOwALr$?8O_Z^X7>Xhty<zOb4pbuI$=HqZSB_<at=qIhDa}v_<WAS~EySw3gMiL#1q$%d<mng^WHTNV&MTqSSDoXK`c<+Q5A{+T=oj6Id-$agmH7aPVv3ve8CAUqHo)JeuhBo)7N+k+SMVoBKH3}=~iZd*Eb)9hyrKB*XZd@aV5yC+vWK5i*Mi?P4DN#w{Fcu*O-H%tDkt-zKXID>&hvYMMY-<=sC+IaF_+)Sn3u(3r39Hex;imN3*Ggnuvf&%Ael4X6?1|Tql27!NwE+czW=)_8&5k|Hc^4-mnUyEdN*P#$FN$dykQye<;)JD59-6O3BQFivQOo9o)j(uCqQy{Hc4A(x`?J0ma#T#0h!|%jOL&AK!g*rmGW^CAQ$HtPDtyT#J^5Vr`sEH1l8JJz&IO0H(NZ+sXa+H++^$NeKbSk4?McZCwxGtZ`Z$_RqPR%JsQN8>5od1jG;^{?YNRv^mXz!Dab}w&?DsbkKI9dmc}ddPa=cu_BcAY}jL{Ds1R(-Ifdd8v1Rywp0dbBr6X8^_A%4k6-Im11Gg0{y-4ZQKpQ&-Np@`QPTk%BvD@*twPhFXR1f%35pL7*;-sV-r86ERgr=-fJ8WajS-ct)%BRR&+jc}9}5o_$}Wpfu>rV7n)WTTLGRA)67GEOeyj_E44I?7B`mkdsHETMaZN>bepIQnY9&LAwqknlA2fm}8*?~zONeM~&$EoQa!$-pyRxM&d+7KuL^hlDz*T1=#srf`Nj=p2Tvs6#howT%Izf(SsMC?=E+iL>6-bn^g1o2-(|q*Bt{X_^jR(-#7N%#?}FA|ndA(##cfL5{_Bt>-e`m%O>|y&j@l5S4JyD|x=?q0H%GQtKkrLFsa;FT(aIy4QV#?ub9>kXGknR)#-+f32o0hdsDugf}NAl7f#ctRtrLf=R2`s6UsO1Xy19l_ef^HIe8V-mO4Dhp8jecT5MJW4i-7go#Kn(C3tXJWTB2H;$wE)4%k0*MhAms9|YHLM)}ZSJnbZL_nir``Ij%W1=-=NIg^wj-(@kKjC4TXgT|BFEdG4XTB!sD^6|`&1Dqq_1jJmSR5qKZmk)u5p;IsmSicRnlD(_y9vZj_seUrc1|*|tL-}Bh`BV5)&5EU>ir680E+VVmB(s+d(k(yX^u1ALP~0?v{YhJs}_75dMLn0lNBTE6*bTd?Jk{58ZS(O{e;V>`rv{2+q-UvddY@zeECSgX6T1gd9G}d$%)S%bGQgQV7vdCKPP@_QDu$RolLB{**i`=+X!ew2>$(XOsc+)Xm<w(12oXO!~X^TpS_w<ae@E2qgSKTrObTaeymLL#0*Mx^qkHoj{?2I1;$hc;<b+do&yx3s&%#t^1fF5ig}#t;>=2QJ%k8Vhe>ye6siY7-IrZuI*@ohw}4I0e^hg;X+yaSdzvzMVlTnw#8{Fswju{78_Ac`cwO8{ub)7mgl#D<wc~<v<cI`-WC}gW4;fp9-M2Ck6B)sJo!Y1fu_?xjKKU_i%${`{l|vXXDmq5xaJnHpr+zIJ!k|2MN<c~+3-!I{M|~ff>>@KvC6UrP*qBHuSJI%NFYCJGEr`kYlB2JTML2+^9)K!scwM`El*L_Gg4Fb*j5ZE(eoqZgSHi`LB0{Ec>%XqQ3GL3BcmCS+doHRi>*+xukN#6q(}t4V0G)8{bondgy~Eg8H1C>deo2AQ3)sr+4#r-v<enCNFbzh1+{3}_4tFNyLsLl3Junjf&2i^kdz)Zxv$?rBF~YvyrOFekEL}k};gnw(*xGo<i0UdaT{*Q%!rIr-P=*?72+o0Ved!3sjSnQ5kOfy~CtYUXM9LN*=T*b}=w&=@8|AG@N=7PIJ0fxR&_WX_66H`qt6%mDDE`qku)d~MAQ!I3ImQ*@d;f6^1Q-Tz?LO`>$FQEuE)ZdzH%8DSBd7w2i|Sz30RI78^I8aPb$}-jC1<~P>0;w3pssFk03h4%_$P=tts`~E*29r(KNgGSXCnzqT!2k{!e)zrrswTI=YOaZjRumAj*^y(#x@7PjGm6T!8g=-9cWc}Gj>Tl>2i)JRcF35DCHhP2nAy?0@Zk=Br!-K^P|zE_7FS|&kkf-Z?4*J!x-4dh_esiQ`%^c)%g3Mj6r~S$>s38@8~NcU;cq5c(TL__Oma@#{^S@>Jl1DVGj8Midg(iH~g^0b~Jpc6-88$WX6Q&G|2NulX|M2wheKD9xR<>I}-$2H3X}Z-VBbIC9AsS)twW{hfU8MOJ9+0tVqY)ihD(B1Jaf>x&IRvE>HbQqOg6vGY=Hy61o|63V6*nT_Y-HBRPotx$7L1mZaGWxMq~YWh@a(_%&+_aVIeXg6_@*BQ;|u6k=C}#*{04B>}?u))Sb|4hmQSJt|ABADE{!WO@er5jaO+kp~|v^$CE#0YMdTs4CN8WoGBN^kB}ob}yt^V9$*<A&#@Quh{j=4p!Bgnm^`GuT0JO0TK5bN4G0uiPX<ZFDp2xXoe%D{tpDdh?NDi2q{mShBzu68Iiu{dAs0;$8tZ>QUPr~@!z5h$alO~khu^%sFVf)4)GtQSCXx-^W=nK&_y-pi8GZ+-koS%-uLzpZTbyI@#UFI*eh|`Aa}Ob@JGp_MAk*Nu~?v8P6-8gbJ8gV9f);bwzIY%$`saH1hs5hiJEyCkFEVm$W1yrv)f+YT5!#e9bkg2O6foMPR9_xm1(TSu*G5~n1<3fV)#9yO6%ywHD0^gxMW1n{`ztMdCl5e0FXS=3us<oBcSISjO$Qy4Olsy-xu37hs<`=Tr-0!j}6MeMqbb$qHh&un0;t6lEoz7YUR!XCB**o-oi;bl#zg`1g%1|_&;U6^BOKBF*RgD^J;-YPH`&&N{AwH4JM3k>)y7RS5*7;RqSt%=N=Tv_y1U!>%|_%fCi@v(k(_FgD|Y{B|IN*QRG+(<g=C6rl-H-3c|raoheHtxLG7^uIWeRaiwPgG4Cx-mavq9r$u+u)Fs~$*DP`gH)k;HcG-?39Gnvo%`4DIaTB~Q=tY>84h`R+8ObK1k?KWD`<{mw<rsm3U+7iaCN~XS$ji4a&$$x|5hZ2rn2#0$Txx<K_`U&(#O}*|IaWixQ~M$mRjqs>XForeP#~y05J*3yV7zpe26>4+WmdxAEU|!{2qapvNM%6_vLM%oX4sj<cCjU3kHPB-=YU29S=gduVd_oqB80NCET)F>P)eTq=B~kEHVp^DFW5B6n%Kx1oXCN?1=|hxvIoWJx1sYIkEvn3=(KZ2Yq!z#sq%l<T?q7T=5=?Ajt8BCARgj`pkZg?G1Qd+7idY{+tT-#ghQ2|rqZ;u<h97rPssHdwuhnZW&=N~%*Wc{{3h^RdjYMsdaenw*o)wA&*yRRn1iX7Siojw_Ypk1xL$OV;&|&!p4Zah*et7yTuQ&Qg6|X$<+P_38n)4CRTeO*EVqHZRg(F@W=PGGQ=fBJU24T9=LVJULbz8nPLYgw*q3RPU;MLvoDUz#dN~N@Fpo=A>e|=ygb_y?#P%}gsK;K5;eUlfNIO-oG6HAL(wqF$d7Hm$VRRlv6q6DDEb(P9j{No5VS&VMztK#fEb~4(-vmJQ2=d??KhFYF;+474TPl~ll>?s&te6_t{gcINDruan3OlZvm@0bC#;Re<2Flm}P0YVeByB|C0=pU&uYP2OJiKz;k;xmA!7V7O4+~5hE9FyPC8jj|U^ekXIG}W9Y{L|JLX5~x^k)!V4NJT!!|O>R)$gx1J6J`Dc!}_%ETISdP8_B<tZjCN1YrCn=%c_^HxKhCCbepCcG4ccUR{H$nn;tLJv^geMtfkcB&ZOiKxF+)6|Xvi;cuu7+{cxOU<le87cOmrX#vd6a4vMH|9&eMVG)>&7ycxTt@}y-9g;c#MHS$YZgt^IH6O8aArF0-T_}{QAx58Z_w}ii&6m?5VpGJq6d>pW0F>i+e}ik-U0ra!>97P;Wup|sUGC4=823a6;A2#<We&xPbpejU4ix8xOi)DunwdN6Q0;{k8pKxl8y-(o#2l8`Za8?d<Gp>Lmb(wLbfo#v(d!KqsL&mNg5<DX@=&mG99PWOoI_vP!m|~SwB6AfQ1~rQYO?}h0n^VAMxaF#5M~=fbB3Qd0f)J(Z&h_c8(+^-fF5TgID&)Q%ER3yZLkOG{78H~c0MYfF~-$!6{clt9k)&-S53_?At>gTgj6t@{7pZUpi8jGJI4_L^>N0tbDI(jw&X7}^e?zvz2e`)rlnGrM(MX<J)t=5e%2Uo*2e%o>&g0Na4dKhQ@aF5Tk*fG4kZsox>5}%18|2eEfU{Nv0F$=kOD4h@^PGoBRvg0iNId`*$T^P0Z%*$@7ysUl+FU3R^LNwe6;#U$Gq&5Ji_(#s<U)OmW<e2Bepv<i>t!L$AEx<#ARc%!7G$L{_<%YstZ1`grSPnF+8QXJ}RVUdMh#6y#W)lwne_<NZOOJ6lKi)@O(KH@UcYhj91Z~?v&`cpCFy=TE|H<Pc5!-g$3GelGNcwe9~P3My}ePBvT6|i*807UuYf--arjT+*{*vJ+%vdtjf${txi6j{cgB+Gln9Z5Pni82IK+$w<qK?pekO<I7#&D>OyYdW{zsd31999HR7+^3*=0!mrPu^a5Vz<>Ft*`Mp=J5=P0zWzU@?TTpU=w*t8u?^U#7FuX-BzX~G@P4H8o04Bs@6)bL87y2T946Vca6#s2_9`l*_fn%>hNNYn&GQzJe|;9eXOm;H2(eg#KE5@~qz5E9EzOl-2*%ygM!nVI9G=HWThdw_V9-G|U|f*K4aazko#O8mDC8~UzrTtw}sV=JR(sa-G@sEJUWaV!LcQ?QM%59R^%#Tw;d3R<rTE<;?-wkD|?a_J9*-j&m})!D9O<LXUu%OL^+Q~~HtwB$0`M-SvA4}BQSW<!hV$FHIF8>!3je<l-S^1~F9SwXFoLPBIt_VKp<i(;u{ky-v~9zp?M^K{=#ne9Stjh{k_(=hVK0gTm>(^3^;lE0M?GS`{6n28K?|LoqUG&?L~gFmCtK*tcEQ$L<Y37<1vNlF1gf6%-m;fiiS;2HH58Xl}PzkLTfa_zP?chL1_r^T!5<5RW8XD>iE>-fpu3kEos5=o9D=%a-l`T&g)TdcsO>x>$8JcuZD01I1<TlsdL*cI+e64I)02y7upk8$bUaD@oiLoz!A(C*wQUs}|&J59~G&%1I!=}`|V*Osb_;bHO1%#`xiB@;+kT9i`IS_-hh1_3wsuoL7~0%{4tFhkHxXlfhC3J;(Ff{_)&SQ2tq_Uxu@8WxrR=b!NNJtjN|TNUH^n$GHYvzUu&1qFymuk4+X*qbXaJaR>@X3#DkfG7jq0_Fl9P6UO<sWgzv&MZL$LPVrsSy_$mwL2rs7P3V9IXRf9FVw}h3)f&|SrU8#v`3Xm536X>#j+qRRtkq0^z<ito|wfA#CjuHs4$uQMCjT`md$2kZ76IyLr*pnQO+I<%*$S9NMsf5fl+_5rzI@cKCf~uOH_!{Mh~Su4keX649hkU+ekDjXwAMusEYIRV}zNi9zhaIJYfR^Q}Kw3=8{FJ%HdS|n5mpW*@8r077B%o-AjRjB7!S}1`-^RNH73mr7gBp@;7OAqLOxKFhwi_3E1XnU@LCm5Rtg-4nPJJFro7^Jj5UMWaq2iyfG)4Iep=TG8LTnUROYkju<-QU*%bU5A-lf1%@z6S1gGvS}gu*eO(>WJNw(E#Pmj78&_!^ASl|LTw45fivJV>;sFC2-Km__rp=0fN=dD}-++)z@ZeIJ|MOo~mteA3euD@Pl;X%ReM?6K0Z1C&Xk=u6E9&l0&N=5Stp$NXn+|owYAMt(eP@`qr)z6Or9PSWCkI*aZ5d9bKR`H89Mtbb<>dY{@;@YP*IaH3rYrgKV8C=7e;XKx6ZdBD4Kq?BCR`mTgUa9~2teWh!N6ha$P}TGhzSvhhyzS(y%7!&L>d|qJUGDjJ8!)jun>`;ZI#{NF_l2Tz`YwRo+dv)g-C?oX>sG1(An_dFhPTch4#O=t-aKz1t2Df!0$O_#kc?wuASta(}TX_fkFfbZ6A{-^&bWt6OEj6_P4-wI#S~yB)K-Ng_fonGOo50!f23x0SIS+L*v1<jskchjY|XjlmZQh2|r8#hJ$~Kh=v5G9I!xWpm6~RL^Loq0H+Ee^5CM#xua!C79hA+F{3}p%Ocp2)V{4hp$($(WKjI99Ti1H7DLt2X=gRTfi}e!A`n;l{MzpjB1n)hL4=*~9Ql<>4a}hTB#}g;Lfqs?(w|oEOL=K@I<EGsoL}wjZ*q3UHHT>x|D!YJ=wMh&bG95gWvcz;X+^FyCdX@njHVO^zyOn-lLHM{KmsCQ0f&f&1PBo#fN+pJ$p3G2U;-7W;2=Tdz2gWCX6#)kbJr!@@ZXq2%{e>otC@S}!rZ){;nWE2%_KLOnTo}+x+)<Vh+-KlN+!4O->3M{P0@|iy?2dHiOQ$1zWc<VsfzpFSf`vR4WUr9RU2K(x!r%y)bknNwLlB@NI@Z!zs5X~-b6*xGSgQ>MvFSPCFflIBd-2ptsd)bc$yK@NM)E<y6NM?eN%K7M@MH*Y;BW?d_h-fbS*y~-{EMJgw;aI0w3)sKfY?^`#a&Bm&V4(xSz6{+{0je#(1ZahAJqe>ONon(WX<D$dYH=K-z_M%8(fhNOrD_44O`*W$q7!$9#cfZK9Tq*;rBY>6&`86H6JNPjSkapXb*yZN;A%joxYN`vX^nv08S-WJ->bQ0O5P!z6_~d*kGsSEH0kE)gg7QCA^Nk+^9_?eb_G>ERS?xQg`1JT4^XahQ3{CHLARBV|uRPONm}ar`l-`!@Z|S$beN3{Yk1D)C3DU1y2j(_y$;<n@Q=h{DnsB{!laMeE^HbXa;E*Z!~)hKnquHA*Q7DOVW(c-ZI#)U?LJU#k?R<&=|+KdbG=$*>@6?47im<Bu=7ilHq0w!9c>BVDPTsC*Aqrp*_fX^T}&EILvw8k4!2LYa`=r8S2Hf<mT0z5R4layX%rN$L8qA67bDlcd*Zv)RXclw{MNBE1n($i?N*ySq=wvhgYC5kg#F6ly#SRS;1wNOQiV3|%DHE@#&sHhLzboT0|k9No=PYoj}Nr;LwE2`aEQ@k2jK72^nL@O5k0(0cCUd5BfzSuf{;7v-Yl4D=iZdO2#3Ha#+Le_&X*rw{krzJU2yVfHSHyB8jEM%OYBD8nwEYfYnR+wEnmGl~qsC}2j>SlzTm{=f#&pyQ#y2rZ<Fbm^Z@jGyb$6rao{!>H`zvX5&a>(NvO)<|V44zn!F>V{oCj|4jxMRQ5+Wim@~d?70XH3sT-QTlQPl`K8kKcCO%Q#EeSQk6&oR)CLX73Fi`<F3#8vF@t+e7dXtbfzkmmSrB6iJE0u76o3J>b0wKndea|hdEGJ9u~DGrGkC^Rb@|Oo{E%Ju!5LnRaR4~z9=k<qIwingK}h1RF;IXu{g@h+R|XQQ2J`TKib2CcN88-Qho?5Sf54eDORdVR~48sx~uf6u4tV3;XzY)Fk_v00tE6rS>^$`3rgydaUhS(HHVbmI3-tIwt^t&Y0m~!b){O>>346=%d1|F{ON^KuA;lg(KTzO$Mn7GlKdzop3&b#<#c};rGD>8XeZbD;t2ykcko`<V58MqDNnFF8I&j}j+FFqak+T3M@uiBYt!9LlUW}<b>v`klDp*RvOb+Y>2ovUH~DLJHaWdNsX3P1BvG0v{F&0h7kYL+DTgJzCaF@t=Hw9Kls`MEn7FP5kcteWh+4;)?QN8#R~!9Io1*mAurcV@23jl^_oR1Uzw3(Y<)nn_o*Q*2xhp-osI~RzIhW3JA-8FJzSpD|bLY+;*w@l=^?HBBKGi6>*zP~1hn>T57quxP#ATHX+q>3wa+fPNnrCfxlROR^2~AQU^Aw$;t?^KAgn&RZQk|LYjTFbHmaVfI8}pWcGe$ZiWgSXg9T}WfVT07E_h9P@lAPgaGfs$s7ED;DHdCBhlJ?<J?nr!uu34ZU%HYd#1z2kr7A)9Wmc7=j{zS<|M=fPcrg7s}Soi8~xaoUr>%LuJ?p&V+CPQ-}VP!05SVvh}ZDVzVpHCKTKHn7Y<99mC*e8PoDTpM)8zVTFPRpPr&njvB2qB>SE;z$>v5{U>xw@c0mJ6QF<0}1AY5l2WHWrgtC=(ZWc^Apz(4S7*scue1W1?At2A#5B37bPYIQ=2LQ8TUaJ}R4-!Ym<?8wL}aH=3!Ry%YVBkU@Q7M}Xs2cYt5V0~($24vH!NKa;h;(p~7UgjF7OH3m`#qo8n?@7-GdM{mw)uak_g^8^M2aX3CIV}9!Hx(S-8Dlg<AZAyqLGLXrHKg|PCo~?NaUYd=RHAm^;a5$0!2>%nyr*Ef9?VQ&=f(QyAL~wxMfP%O8Qn&M3I_cx--_8m5d|R)?Pp7WeKCW)<oh}7g@nk@Cif!>8Qb_jErUzPe7GpdgYW_8g(Nea`#hcNm*t*e|SHDD|6D<BI435F}{90j~6zitUnmgNFGHpsJP4C5d?C#dqw$^Qu)Z;FBGI4Pg7dN4k`R_2;OQtOYS8HjV)3nrHU>tVoa+8}Zc%XuLK9M_up)c5KF}@8RSBYutTk)MDv_ZX8N+zA&;#<ACv=hdZUh9=!TYtK@VZLSXKBtN&JJE((@2nK#IUQ=HQ>2pVT0CdP^VW&M#FpCF)5nbG%9)Ahw#jryA<KnEqDYweI^%8=u*^aTo4mh_^}`4%4y~HR=#b!;@T;+@utd?6_r|6;aynNmnCMg)CEQjTL=~2*LV=L-t#xaxiojb(uIs;)D9zGjr(})ilN+U36{syrQ>^YZr9H>v`O=)o5kYoqj~6m0Uucpgikg!bOys;_aM4Kl^O&Owq6z6JayZCYv!P&gzY9u8aB?P3vK39NY+Xz=ES|-ZI!wmUco-NkrVfEvm>?1_I>1Dcg(YXE{UB1N+9lPbM+!egsyrUKFOG#&8q$?>1+&s<3=spksIH4M9Yh(j14+BgT1J*NZ9Z*?{u+&KIT>ei^dGIkz27KtD3nG+f!Cv5lux#-COvXPh8&3`s<V__#`J|8Emc)jt<o9YLm;`nAXS*Q8eT&~L)0(}D6>G!0&{m}c^0iL+~ut6f*y~@b9HrLU|1bzbsnbbxT@3e@OL3b9xl0-EvzbA|BsK)W{Bot8i-*p%c{t;9Ox4pa@GK21U7U;vRa}$?eXy7p?OH^;q!?;<Gg>62f@Jj3}UoIW8l0Bn(hXbAr76aP|_<<Rvt}Opp(1;J({toBvmY(SQ8*20mDE5C?XRNMIxC%4wEbrKSU%8)d`V=#Ly_oLed#!7#IN%5C8xG5C8z;nHe$-m>Vu>mG2u5pG5&@h_W7-rZnsa9E=)z_P5T>)r`}lwIh<G5`Nn@jCjVlzM@@FY+KWm427E3U+E|Ve13JEDx}ooi<+~J9$x?_g;<(T-gt7LJ)6jWN@)<CmTr1+waYBkfG?I^x$>Yc^p8&fhjyA40hcl2lD<~nD5K(>uyR$at-{>D9k>hYyCLKBBBo!@mH!-|OBLPKPl<qSajhEJWsy-Xh#uL@!(5BZ8^a994SMY7$QJJ=CJAi$CSKStKjg2PcR)kkUS<WKFT2mU?wL(U>2XrHNBG?)f&}*tylNaiBI-owc^)9uUFf5H*@2P#862f1Aq<@TU8rbu(1BKfT3w78?`b1PJp>&CKGmf!K8e3`uNLZi@wY|AbUhmE{uOXL<)&YjJ)9cNmdBj4t*eIm)=;aGo3S=Ub9zB>AkufCG04+kUIZpqOLkrCn0o1o21P+VRZ)a!`9-B*0xRueB3YEM?VK$CEQf`opw9+&8{#-8h;SkzaY4k$iJ+Vd`DiE74<ZSHOE$_;kElL85tn0q`}U7SP|&&NH)q5PpKhh@X>7_Y=|bW$w);Y0Zd7L>j~358SMQ{mjX~CD0$WvV1WE{t`UOcz2xj8-C}XGj1r??yGua5i`W<1tNKc#fsu@u=;5pPmt}ZF*);30PqCP;rtuK?MJWjewU|D$S!t(UeB@rIajXc53R34LRTEltehhs@}t61w0%0OZy=mOV3GV4X}LIA-{`T%2wwJ`J@Sot+@@Zc+&-uit!@6rA7j_UYbQSVw0?ro7m+P$T(4T2r=Q)hgfsF9EV<l=u#Jem8LMFZQJ5=GS-GQG1%+>1#1ZL}u0^a#!5u&(HFfhj2Zx(J-A$G=}CC^|8NR(_qR-IjlW7VAw_i4Ooy7nEIK9Zi(SMBt;WLlo5F7?rqr<fR@*8_meJ(9gNLAgsIHpc5`@yX_}gHGU{&A3~9rUKeQvaRV>}tOb~^K!|YQ4B!h@Rt3zZjpHE3Af&K}1*aF`J!{U-W2ZSmh$Wg#(zu`oYBm$&B&V$`XcAi?5?qoed-Zi3OHa`3I-!UonN^t`&nwk?(-r?Geh<|V6pE-BmbxHETh?mGT(B>vc)&bFjX^j%71yVFet{IZd)onKv?YVTFQ&Y-Ree^OQOd}%A%fq2-<Yl4$fhn!%e<1!pNWhxsP=K7C(S(V;mUlnJJaWL^EeeC;@p|t_sF739kUi$iOLQ780U!#Tp#sxO0-ZMCnH7i$z@4LtA}2{u>MYwo#BTzy~_h$E>s+YAS1sj=!rp4AVe}%gZI}W(0Ki**Rm!YP7n2M%Rjl)pi!>}7}~x8`8#bhdKs7aE*DJsDo1^)(4Sr0)F}?Z!;)~5L@XuuH5dW_t?Om^5u)uW;32pa5oOr$9dSa0M)^%RG@Wbf*V18+k8z%)R<W(s%3gi*XCj+R5AH-t1pit)E!M|QTE8V5CtwPY$SJny^ZjnZ`>Dd4@7-+r5-H&D)En*klxIfdIYps0NDTXb!Cjn^=2;$Shtd0{E}(mi$a>j|^;y}Oh|XFO5?&*K5mw*e;sq%Ds}U5%k9m+$G-FAyQ3ranD>dRO^gN%~I2d#D&q0QW_;LjUs_C;|C$0Cn(l;)BG~CKu@X<+5bhVfIEA~CCY{YAD5tUi{uTt2=^9O)z*vwL!MxgELDVvMv!HSA2RhiWQrdY*Lw^5^QHV(46kxkgH#M`I1GhY$F_Hz+2oOU&G$mYWXkzMqEH0$D4`A$wK`RYvM<H<Gx#%I2fBu-q;lLt+m_S$6-_g51p_yZ@hvG8LAqFxgJius2FEdur&GCIf8G$4gGyqpWfOwCp*_?XL8KIyj1>{SSt5?&=*F4Z69hGS=y`Wduv-#4iSS_f1YQc6dzTa;{Gqa^4HU4j!S@>5dyQPPxLvP0^~B0x})UzEWiiI2wcMb?jCc-EYJM^v?yzuut|h2-Rl<|mhI{M<}K9>8F+E}-VsrHzw-5A1xHKG_Ix&vIx_BJwF4zO#xQeU&*c@c<xoS)8qNM(7I8I^EA&l!)XcF!`z?7kvm5#lB*4BP}cHy#WDpSa=n%2w}x6jONDmBZoAz^;)W%gaOKScJhId$x#lOU}@w?-BVZ|kAcz6p|jw@(rXb<Vd$RK+j@;)N^2R5&xNXxmsY1zA8Tok*KV&Mues@66SCv>9U8!V`|p`Zoz*VRHL?|XcF4p?D+FN-GtUF>T<VQvfo|fG<__7A1U%Tn=0J44u4{Um0!6ZsqOct-gjgVhF|;2$RJX&C;KaF|a^bI2mB-5b&LDtH%Z6gGwrw1!5xaW_7K{P$Tu%P0_F+8lAJY7r6BzTV2l2l+QUfkl$)0Bf^CUwb`nUxL5W&0Kam3~~bgk+!^=;t?L%bX6(1FpmLr;qc!iriG3vfC<_)D7EK5b1BIM!E*M5h@U>tKSm`&nEwm4ML))yl^eF!zxe91>BIOyN#%Yjn3%F{tTE1txd)G{k(!Ar>47zM)N!$GCpF*KL*a5R^+u8lA!Yc!tcNbAqrG&9c=;<A@BGU1CYr9QA6-4&g;V*a?@l^4^UacDg`($Fs^`<4QhF<l~|_m+o*sSU^e>3fn^qEY4DZR+vFf7K{$Nq|-;T_;n?`(0RtN`Uc~$EE;^c(n1lljWgX+3`vfsus~9>qJPKiY-`*ll*`q{f3v~$pEUY72~(2zwD-kUR)$fGu5#T2x?}K#MKjA<G<~uqgsx3Dh*`+6BPf==eqczb9YgFNm2W9hKZ}sHz_Q`w^zH(v3wl!7D(j>L3Qxo>TKLhY8DWxrg;Mm>Xk8bc;J@z6=)hEq=#5h00gO(h8Hnm-w<riwMi<yWQkv|TL;nCYf%W#`WP9n?!z|(hlP5NotmnSd!947ohlc`(>&qD9GzBAy-8=gv*hgXCS1zn%59vo*&|IByT#di)0Idv7(y3T$!fK^<$<uxcC5n;iH%=tbH(4J7r2=0{n+T;_C&K4c;io%Q{oQ$rylBwb?C_Hgvt_JjoX)WC2*80_S0X&FO-6{?MMXqi<}@OQOmDNvK~kv#EbK;P$^GM>@JS=j7q{U6W8wGDhm=(rn|3xtr4#E5X%!>K=`WqH3>*t%StiloRg;c*q&Nr|8OeW)rx;0R{4nr(yDY&$yVFdIyogk3b@*pDM_*_f-O*nZ5{M9V3cUd?6XRjb3D4jyy2-UWqFKaQFD|W0d0{{k{l1FjFf7ToX2iReF4v_dTr*EgtI1@UwrG0K$tAw`Qfe?ec9Lw~C?#}Pd9V@NqLvdzg9^mM%KnfskS@b8Sqx#dRj>M`X$#lnYz~RIV>QhkPaSo~;uFZDIB$VX!_#MpMQ0<pLRzTT)GGBaSNTH3q`j#={X9{8?oG;{MBs;spsb7vuV?HJnavE&Qe0EdvU|SH36FkEAXPQdpmkL7M1h($CR7q0vdQ#KyVmB#{EOubu_eC*BF9Xmpkh{021mIeZwqMi7V1EksdZTBF)8lREerjHZ|^Gx<q?QZ4*BJxPeC4&(exyjbG;7G3g`=hEaYh`CV8e5SqBc&aERz(wt4Ru5R;Jo!Q+|p8a;~+3WUAJk-8!s+Tj)-sirL{3M{3bALeQjsa&>eu6Y-XI6YeL1P;2t^f&Nuu761tff@>dhqmodV0X2|PZu(Ta^oD4N50=GO;j+9YT3*?tre$NXXNFu#V{at#R6dY`qi5G4etbSH-izsvT^GHu<=U}tpGSpkR$wbY3UeHloF+)B1x*iur%vZUf+E+xm1Ns6s@%}{s%Ge$LjJrBOgZ?)xnzV-F0Tkbwu#e>Xk>#42Pm=N0d!aQiSWDT}7sQrxl~%%ur%eh_BZVBAvo{U<RcL{ir_o>x<y$1f_!Er}oB9Ku>$3PT>P@CHIbHrYL67xbK<sC34W*DH_d!Ul8jGo1Pv3lNw3{eS}c8d<USb?_s^)DZeIt_VzZq%~CfV-MzhiEyq$s5wWtIU1b^Vg(_tQqGcfL#hOkcy(ZO@D%E9o+x9}TbZVH^7E=I8J<AsjSkGl)TOPoZGF0G@33-NE=pgP+Od3GY8@HKQH-kckR9s|i2aXh>{Uw^>N@cR2e3Ad58aw90r^07GOw0-7XSkX2cC2!*_gG)DA$;{y5rd!|y&FQ_8ak<FQ|$%Wluq$J(_zQaHDTIRzM)g44vaA*T)Gvo85h}V3y79u*&hXq3MUS2;s3BhAsA5?wJu)AhXeAsSSV>+2wdcHg$71s;D#a5@!8wkEsc;LF$npoCgdmVAdH)YkzLCB+gAZ>2G?~$vT5W;#kGVh({;d#o9^USVc~Ihz;m2+-)!vDVfu_WFx<!@A7NTiHchN3P&`~1eupL?kS1QD?^I%x45sHH-$nsmSC^nQqtEnDrK+4z8G_Za>7h2G$$P=(4ay^$LeG{71V|FVQhAYESH{9}VA@3U*xag-UP`N*NTI(;@{day7p+$cs3GLUlT$!zBF!@+U3=ivpjG_sJ;yw!QB=`$(!_6H-`glrGTmgCH}7|ex^*xv`q4zR*S7_Da#EIm?-&zp_DB#%r1N8J#+c`f$jJcffUEQop2)tIhoQwT>lAv0dF7-xS3L<)+X;qXdx+I4(WOo-5o-p-g=vRC$qR&{v~bQ5oR2JMy4(~D41cv=9B+tS1VI2eH6cj%d4lMh8%JKx1d~MHpLfK24=o(kzjWnhb92xC<-fVcP*Jq^6MU@WQ|hfR`)+@`5N<VH2<0q85xvlbaokq`grP@8JEJG-97TGXq!T@0EIMyLONDO+^PCRCruLqaCvQMEw%+bmpP^}ccH9+B&_nqkm+lP$y(G8MNclGW@)H*DBX~Mk(PpyOblWT^!1IjPmLd8QIq3EhvH%AH0YPGYlh0=%cc>iy-p1mxI87J<R0&-2{jV3EdM7pv@n6J^g2EQ~gF1sVNI)6mD?7zyE+B4(YcuA24(DlU&_py71X}{ETT?p>+bb`JEAI;GHjIagB7=a_vg7%ljaw#|gjG%l*XN`dKT(_wlxZ{|3BrGYpVG81T1m~2{oolr>W~WN5{x~~@tf|j-P-tA9SO9gi3M5UA$3ad9#qu{ARS@C)W8`zZ<TacyGa)=@lc<evb1KNBdcREXA5l(50u{+ShUBDHhSqrvc2&TiQ&7PYA1>`@_}Y$LYvsS%7#ExQLQG@9Fg*BK*DIo7v~+((*=V%Sst`Pekk4jma`k1mrL8Z81U+E9Xa}15jRwiTqovCSMk`xEyd35-&=D(W!R!fK^K7}Ja(3nMlQPcu^UhOJOvH@vX7e(u8>o@Ay_{-_#8_{8qxxpUg$8#*L&gmXJSPVK=Jzj>*qaUdC}YVy*~?4(0ioBDRn}s$bp0JyXWwQ5;pRCrsuZr35ztGR6{InUZRjYzVI2-tP~>7X2DxpW>V2`N4HMy?DsRXH@y)I0XfBp>x|bcNsTOPYGZE~rqYs`De-9g^*JooC|7vNcduA^Kj#YW1^xJvVlScuOdY$RqFait!IfT%ANzfDU7A&$(9KR6yJKSu&sAEied`Elo+u6YLC5UHmyE^EbJ|~nJY4-XJL#TO>y0-{mI~MxhOKMiE|2Zv{jdRoG3+3ZaX-bMA!u1w&`W48?xxf7jV#A8ls&w#l7OmFOHL7#&Y3=71lrjNAsq|}m>UZI$IO7S1Ff%Op=P(4w@egqHZFXiXfYmwgr?l|_d3%|)LMv^6?Qslpp-hjFZmxKvT|Z`Y$V7;vxrH>Z4zfl<;+N>=8#HOd3EqDfiWisu6h!Rlgv4KL^{TDUL{2_X)v|TR^Pc8a$1WiMT|J<fw{IJfAE|lb6U-B68N@{mMNUbpJA|1NU~Mc?{51O6*?uxRAMPK+mXG;bfbQil~D6|;qc<k$S{8r|7a&RZc$qD8z`SR2=U!5(ypt8{t~naL=YL4Xztam6021qq(fT_N{EL3#Ju1d>b!_(QcZnvp&;2m@|D&B_3~421&iRhmBN>er$OdOMf2xsDU@J(G>YS9^AHdk?h@q#3Owd74s)z@W=R8ykr`AxkFoyk<Ra^MrwWtI(^xzEf4q;y%<+Y_)YLvEJvdqVbdA_QGhCR%h$-C77*V0$t8?ZV8%{vmlj&2tfW#ldeE(vwA5Eey(v&Qoz;nD%kQ~K2>5ez-4-eJg$<iW0@OhFGFS!}Y`gEw|1;Otp7!AH4u1*(WS8SnF#7dX)wsB>>u-P2wnbA@f?l!vaB$BrIN!y=uqMM2Ssl(>4#Hhc{?v3if>YvrGO$l2QZAh~D0RfLSeP$^$MywOJpkO*h2J!n*uNxzz8Pxr_;8Zpn+cNO>CfU$T7%T4}`MehhcgE1!>r8`*O8|u1)IQQ89`Z0wX9dHTTQ<i2EnAQB94W1Pa&8b2@tA}}M5L1!Wv{t4*hLA%kG2QdKhnB2w#F?M`a2gSb8oZK!)J^6jM9q38fUlP-0n7~jk0#}6e+cUv%j<u8cT(nbjVD*_6J?}IKN<f%6UAdv)oKAHEKN+HAt?yQ{xD11g_0EE69t&N@&Fvc*#|D%6Wn!`ezx*%02;Z9!!D&+g2xMo!&%#o=K_jsdmU@`*<&MbTGtT%q3c;ZNl~^5Dx=`ONw8}dqdI-JO<5DQkYc*<U`YLYuEyEcm>kJhm(*y2aU|lK*xCx38b5Sh8B$w!T{?cNn4_FkNZUITQbW+sIO^>RK5G@!O%)2HM^Ju@KPMpn%0<gK@?>Mc0J&m@i$}zu<+Yp#F5T5O)~djq{e?yXes;-g_I6xJ%enr-#MgyjzGCdJu80?^Srk3!3x(uX4bKv^TS{nz_#Eeq^h@UXc&{sUw67IM3LY(0i<_J(Y5N-CIBE;jt0H0YGKnz;YdR<WB@FEw&~>36qnn~a%`s-uSg`3!q{n9=LaDrH4^hNX{lhZaB`mdOl3z7Y9Z%vTUbRCm~G~kbrXsh3V4V~oa>7eTQqXCgN(CeT5z<na44J;*%ZlKHqv>2D{yL3%I;H@sb3^#$8c`9CFiO#T68sBz!l|XzD4d+5ol5iaFU+o!7XWa<kJ6ll=E}YE<&~iQ7%Y!>zf{YH1$oouR4z2WY%IeZ>f;8*faQ3v_Gh*u*+CWN;sW_U39K3tmNwGkH#$Na)>GyBg&NIIigZoCX9r8-}W2N&OKQ*jU&2<|8b0=TKm3s!&w5wC|zf&Fe8;|mx?;U?zqB`k|oAZ994V_62l(_Z`J51)H0t{)^$SbUbVa&c0Ud^k0;AYt6G`tc_F@1?j;kBSdUv#E>j9KhO30me=)dshy{kxtV|CNrh~>Q{8gNGKVuXWO0djfEc8cbf}6~ALMNqsKtnC_#+$QVNwn623m+PsNrJ=YbExn_aapf6h<Ud_KhsW@1)z4MR12ih3d#O@Ui|7wIwK=Gi58OKT&CzaD^Syr(;`<~)D%@YwP7X*d$a>sK@M~K8e71eW>n!E!QA8xl*Ppl)>#1<dNAb1O43Bb2qD_CCVp-&@v2nd%Cp0Q+4foj1X9_RuQSuuBua%3qzlovPIv-Cg3aX%ly<VoVt(XH5ynLhKu0DcTyv!f!%AOD5W0{Mx(|lNW3?wy;}dWKw_r4Zxh(=KBeP+UqbueR{bs9qcIU-Dd366SSdd0iyDv9>_xp;&)`Di8$DtO{onp0kF<1!K*+o%CJRs7%+IHmICLQbq<B-w=$ZrZ`9!_SJbrGUDl%)5B;W=>Wy2bCO;Y5eL0PY6izwfR}I$$`;f)KLHx?_w0N%|MwCo`u#e@W~{F(E!AJgBkp%TI?tq}dSt>eC<~QE(T)fEDI&=uc{a(4cZb6&Jh-m;J5+qSHArx-s?Y{}1dMNHO3?kc*aP(a#X7D~;5==u4SrBQKU1-|eS=oR2v2J-pAZBZ82v61=ub?OM07w7<EO>p<m_sts{FR(Fwz2#Dn*vTVkIn+A7TWpsTiy|)Tb@i!k3#cL?fDqw}vTNA}DX9nig7x*xf;~n+2rUmqfL|Cs19stRf$;$&H`VotWx1O4g>&!<;>_%J%FZw`;BN_g@_JyWIkkHgbkf1ae;R+z&8DfBV>pr~GN)Qcfmymo{ysGk>4N=r&3CFdBRtA|%a2%Bg3Ze|A_89D9v1-w{-OX$MuR|S3EN!%hvWOFbNpPA#z0HVUj9>H*8PHmG>L6nc4*`CnZnVzR(t(`k2=gapBa_wNgtivVMK@ZpvCnov01-!+Bsj<xEJ%(U@a6NPV7#USfu%XHAS7d)&R}eITlG9Y%}+tt@41q><Z!(j>`XZjrc5nz{||s_2^Umro_@vYw}c0i+!c(=u0d^2g8#C5c<e<!7MKqRMqFg9#z^kPs$DJK6_`Ui-lTp}7I5{-aon=N=AO8NP2{&`&!YG-PfmOnVAWUe9)1?AFpyaIM~i$=0ls;j!-P3SNii_6(yI7Wbg(@PI>i<6Lsv-^c047yaD|swD}D`dDxXhBGo?a+QM;1jRMOkb(WSuoiztotxdZ*pCNzZUGW&>Dlv;XnVS*lsk>&%>)EoE<6-3<R$-jfj5(1tsT_%GfqmHnAq)Y;ymXTrD+f?2l+n1hJ$AY<irFpBtkQa6aVYMuhFo9fYHa)`%DFNHgGKXY<jRRg8GZgpZ8e8y~Kg(QjMXY#|OFaaT-TSKosMc8lWseeRL|ej2ul>P-Hm-hEVQn;8Y~uX(bx&Lf*7b4C_fodmJ#*mO5T>(Km#D>LV!Y@j&HXUgeCA%MI)M#Wf{YdInHITb<{y5GhQrY4SNCBKl^xNrQ0L8KRCD)q{sqmcFQ47~3Sc$(b@o{7Ulnf}+S`(p<Gx4$O<D6Tf#BAtqG?}4DPRY?rQ5w2u2pNFfoJ{!&lp2$M99``7={MRq1XIcQZZmfW4A3b3}_lh%blO|L&9!NV(Rd%UQd>p?@}zkd!Z@tXG*;Gz*{Wuvvj!Cm4~k6An*?cejZ5?4knvj`t_*EIMpXEw@!7)=_9Xj*(JputUdVAi=NI>JSDFZ6p{-q7_6Eu#lAjamqPxfJAt*z2$m8Zu(kN2<yFy)aVDu|Ajjp?V_yiIe~9`a3WjnI)QOCjrPg|4hRh@BFGl$49XBHs@U<~oXK4O$DtyJ^|HnuCV<$il_UvcX3C&${<i7k<!<Qqs8{8sbJc6|x?7^cx0Lt`LB#fc?oR`7Uu2`tR(L)iK_)c#&Fwbsn4NKD}XnTS}Ek%_0)6gJLTLj2nGN_aN4-6m4>)v(VHuWt0s4<syh0a|YR(ILoHtbWTFyaPEW#RkU?N=-H==;3pRB#|0d%#d@mL2gLw}EB);!hRyGxbog;-V#*wWU6boHF00t&z~v!GnJ?S3R-^gt35wi8&l8uAT&AT?bkM+RhM>%|&IazqL7MLQk$Tvf$4wn8;Zfp-AG%M2Q<>x!Du=3&@a*d-Qq>9qb@dBT^E22}BxhT*~a6rFJFU=3d{^HKDi?TLik%GaJ&vS083deC2<wXu!)Fv5f@iuVVs0*_i(rzBbdZ|EDTNq3uL5nvj7fYRRB#BT(cCdZT~^L}mM;!WGm1L*gGA6F~fSF??N3q6}jkg8gJjWq#HB1AizU>UJ7dmn(MitPQM^rKrGJHwj=3vvO*6+-xE7;!Uy-MGU5UCPfmN066xrn8xWC9q}Nq5u~@;GXn*kB#TaKUH#+jlul^8*~R(RXtyd%fbRViHThDpXc*|<H&aTHL&l;jP}toltih{y9Yyt1e^V%Za^%jGA}_j}{1gufdm_uyhNs9b@?cI@oNg+FZ~EU=rj_JkhhKGIAvki9=<h((a=t$LhcSaEW4R*qSA6hhbUTD=MAYF$bKbxEVl3I@CMD~o!WlhcXv75jNNBJGaY)h~pqRB234J)<p=L3O_t&?xH?IK`Jr(v45~?^NF!>YXCHKz_LJ_Dv92BFl;;R9v{|DfbF9#4>+fXSbhPxk=Bf<n;FANJ3y;ffKhxW4!KS5h(7#kA8o2lOJDSOx?qEus5+&+Oka4VQh-!J7h+!B4O$CDz{PMg|CSw@~l^YEis*6x+!d3hC%C6TOWID&|ge%yo0G0_TBv4U8Au=;{Ln7gGTu&mZMeYood!VgLE3{qSUp3144pBXphRv{`4V&gOnS6Kt=eSLiukWwMc!DP2J9}nNm(NE`F4Jk-;ZbR2oZTy5pFbG9dWll=2gBTkdB1?R0pIo1;huENSrdRv!Dg>Er|Dy*x9U>KHVCtBZ78zII0vIP&!^AaGxjTuU+x$0;E;Mpv`!4(TG@Ic(mM?N;GOYv>=}Oh{$2zO%(Q<W>vPuCSzA`zbEiAH+^<6+)&i!=6vr*R5s4$-t3&)teg&M&5ecz@+5|zCA2Y%SokN89wn#P?29URO^Y|;sd4U6OT*4(lKx*pMF_M?P#8Ffvn8j=rgl7O^BeqlqXOsD~6L|+wIV@y=V$j43b`6j{x4nlsxZjw@zxVy+83T{`Tk2%k4&Z6#A=fVcrc?>LihT}t@ijOs<71GcJtjTl`8#|C)@9;SK_MGrG?V43(>Ru6!EG0GceKJ`v&ZiQF6a$L4@2Sx$#g73Oihl9)*IO&p0=9guO6PN@#j&FACi%}9YCV35R0zg!ZGh?<a_$Zvuz%eWg$Z9>ZEa>W$Nvr~9UXLOz-MQrWa=-Fay@HJ8clM5KM31;+U!%7Y%bRzLQp>DJ&|`!lmMuF#Jss8gPN$=T>_(Ioqc8{$O7oLr>b;1e?H9EhhxKt`;U@3?pqL_bD#$UX{p0#Qn=G{rw?XA9SoT>-<JR?$5#Lwz9epnIOf<XOC~9X5XVD;%S11v9-9E7UO=lg1lOwJenc*;7pelWC$R?XL9^+^^fkP;8TVfQW>5q?NDlgJzrsTiRCm+fzOqbhblj!Qt~-u;o{7>6^BSac^(7W8*Ot(l^|8e*mM}ow06WA!0>GoHZE5AdVK`%;I}CUGZR%!yZA0ny_d)KKq&D=(qzHWG$%RT>@^F^OVuCHF#AW(KPfkiJ=_jdD0wIge`Zc@+_ZJMk1ZqNi#pkZjTn~L^R?ljtp?e;C2f2)u)&J;#9z%_*pT3}>ILh3ez7dzTg^4%U(3I^T%>UN>qo&!mdV>yVnavMrOT~w*Ibq6|bLYun5IPLZU7wxFXa9AWkCV0+OJvtGImx2l7Ch+9Q4n+aTC~jxjB!l0Ayx>$=a%LrDegkMCLg$si)zE&i6o==MnF<PjZOQ6;U7us)3^YTTD{p#^}4c^70(w|rPn{e48}p1d=@*c0$S8qaeu<N{gNNTX+&lJ)u$`$L2nP#AWl<>j0T2i$U%px|56YU!i&2en?NsMGu-o<m+LO>x+8FR5U+~^8_`PuIIBg`GJ4fmZMt@aC%GY66<5$7tY_oFtl-9BTI4Rji+ESk<bif!N3tWPV7Kj49V@!^qtG>YKT?ClC4bPX+W!ED0Sd#6JskjCWMNSqs`^3meEh`QUT~4s^H41=&SR`3#B#_upumud<PpBd!H^c!v4>T@iz8bAs@RB}y|cO<84{&wQXRLLs4-hezLhdQ8QB{HoMpu&-!g`^ylWA`i23blj>6!?`l{*1)afc=Q+IR2b13^cb#&1YiidwFSwbV6*A?Js3u!BkD4<M;^}I!Nsfdul%TzDs0YROOZXv)S;ji^HH_A~HLZ)erC~<3`ffswg{ElrYF-$KsqJ~$(F&Dt9%@aleJlU{WP#N_w#%V~pZ4d>g)IyWa$Dz~1E-*?VG)1=*+H6=?6X7GD#SN2`BpC0d9bM3k_4SNp=Lcf*MC7!vXyZWSRj&-LU2bn_6x21kQLYhzU%jnsLiEXi+~Kk%@yB5~I|8#Qpxpupe9uZV;ULk*vt#q7^}L%To_jQU=}4;<@qPF-Az$$ay*k4a{H#xuC|lP+r9XPRFE)rg!BcjxOz!*uQo#IJ{*E*X(eE^w3*JnV)(6QwUU=(KsBFgn>z<2kV;ncHX=rBv>9s6F3*X|Bu0{~4A-xpV$gLuZ8Z#U(uDyQNP^Dgpyr>1mS?ib=*9{~_&9KIcD4s^%eh~7Un)%Eim?J4=XrkVJ*HJDLM;FaeKNCp;y)W{1@RG%=<*~Ulpil_9S7qkQ?3{S=S)4%*I(6Uf&mVGqHZ1|->V`*(;Em|C)-t4XEWp^P3w==LS*GjWg9sW|$P0FvVISPNtIMlA6ais~k}({`*W~>ktx=)~P^~3{^cVuAD|Hl0mPw|2Ec__}-tLmVv_AzG#+N5Q$GSm3f+0mVy-t)g)Ty9q@kC?&wsV@yZX}U8|B`+vUD=25NVC*gKi9^e+uyIxn8Qa)4MC$!2t0Wt<0U;+asx^{2M1Ljn2ipLlvt2{S0u(I+LrdK=*-Fmmpx2|jhs57Rd!i44GALV5pk>`uojK=<rDQ3fYw|5VHpR5ucgv3Dx>NnU_79Q9(A*dJ=x|Q@;*^A_d7@0)HMa=TVF^%>P7*5Su$yhLPKFP7h$44o9<z<rs;$7YaAtVsJyh_O_>yggR48%sqB?i8Jr^`Q=|x+c&Z%7=fS+{yoiFI0NEPxqRHc|&`?LU{2}Omeh^Y6rn*7YdCrmfGIg8d^;@xl?Z%Jru%C${jB_bQ17I>R%v7g&R)W+=z#_c&vg%ap5(orManE-la&88=K@q2uC=35@OHDq#8K@k5n9eAD@aFCbt<HC4*IX=kL&>U-;Y0eOxep)`P4P}@6^^4%4V{8IbT4GtC2&LX0t};LhL!NpB@7ytqawDkr3M-8ClVKh+@~Y~+JU4GKp!qcoA}JT`OWc=_S?3FoF$B)P}dZ;m{uu2TBu&y*o9`Uk4DqYfG{?49<7OE)VFDxU)M~py~yBk^N)2WvuFHNAJB==jTYh|DJBWJB|~yCy|JVnepb`8JT9QKrOa7Hsd1!CsK5|Yzla_r;27kRX1A{Z^4JB%g3D_G5rOz4Zgj+@AoCtF53yexE;&{JE){Tx3kw!h@j$1fmi_}#X-DK>L^KHpV!L<=1pft=F+fJ`w>E~=DbOZb-eT4<+AhDST%!<nq8B*dtHB??&wmVj^-8%JbC(qe?`XwI`+ScpRujTHsMjSU;R98Al|kA}7J!7MhjIibD_dtbb`*EsLpiBk9-fbi4%b%<9fGq!e#4WTo%(39?tF*ecE+J2MFCNv^nl>;ONs-8P{zAXO*uZfF^-u|py1N`G`Dh*K3WIZ7@BCtcEgdQrgW}Zuwbs3rDcNpg;%6(<$U!HzercXwq_kwWr!vc!=gwk=7cEaWtToK=ce9Ebk0tN|Hr0ZecZ=Jjlj3;Jz-@W3I#b_Dctd_qmOjX)9M#(pG6&BWqcHqShF=;xlQS{C3kBI3Arz3ez#l2Axuon(4r8cHVYSXC=fYy7J|akNMwHrlB%|=R#tI%i_ZZ;M9MKc@*gU6Nqd|#wyMjd(V;U}ArIm%*r`VIe&^vB#z&Wni0EmtiSWLUc;)UT$rrZx;t?UN3oqE+C^7Ii&Md9j=5vqauOi-kP07B!tlQB(`eqhqCBBdYy!3bz3S#)W6a57UtU!}%fNjvB<tj9olhCGe98NvCFS@(5W$Ki*$rwlHi3p*GX^=KKea4Z)Ym*Tb#2{#Z2UwfvWVxb~XRT;)TxC#9NmTo&^%H$nnZB@M9i!FR@}ZKg)A)oS0JPTEm<5y@%{`@?_`&%Td?p4+Vt6{jHBM@%%?EW=U%{Jf*JMoK+&O6`6Y<wlcv{|}H_14=k%J(=2j8q*C16H)_*<^^_0+@N+ZC8K9erg!Kkd5E=^$N6(S*4I81GxA=CG@-!7qx+u^oI~j1F}$erSiA$j_M$zL02)EPDjzt@^;cZlxpGl2mRm`5lZj-QNlaVRU#9?DV)>@~BS7Ux!&%dI-ZCxbpkECxQU6>R~mGz>ORjIy%w~=5&<?q&8qEy7~ue2T5_N>wRB0;YxXTYHI*ePK59@(6ugDz#x7n72f+U$D>RHHioJ?S)|7p<-Xgx(lYjWK%3${pbFe_5EX+US{AskJpwPnX!WeqiWPX4(eir2TntWZBgmVyT8QsF^wK-F9AgkMsHB)yZYKbC^%`_FQ8L^95a-eO@kvOd(y%IP<*2@d`01CwY+nH~OF2^@YeR-ygmsF$4cqy4I%Ir)OyB8%ZCPenFHv5vwONXccBcmS+g^~#G1Mw~h=%P?KdD+fz-kd@O~*k93-5yj&tez*_eO|WhSu<N)j?>iA?Cr<4(~;>ngm&E&L_6iTH|gk+H~uoCL`Q-S~-U8$}(c8g|W+$t?dP*-DuBWHD<j)!wKklaxQ(S!bavOITyNRa-66df3j3C146H&|Cs|ZhP+mM@L@3+&Be}SO|AU}KihbBG#WgAyj4%962Si(>MIf_^-BbPhV?h%YTcv4<HaxXNr9_PkHX<@f(YJ>V|6IOrY3pCZ4Y4~O0=A(X@h9?d70f2k;{?kMdNAmtS4)~x&%Do*sx7K4@t<wkk^^nVVkn#W_6>wT%=bQycmc_H1q)?9xQ*kXdtjwpcMu-IP@=uZw=dJYZzC#N8o2JGNrbC1ke{fKbHJur9q((@c-~6q3{|84D<@8uNc%_gA}C)KuU1HfHtJLIz0Hq6Ux~O!6JiU;rl#cH+1T;`-k%K;S+(-$qOBf2zj{i?Qa&!ajJc_q|f|G>d1jMT|jPb=QarH3zunlwy4B$Qjxgr7{@wx^iJ8?0&E4<a8_CulFm{j9wvu%{>pRA<j*b4&lLJ=m*Xdl)1gcdrM*X~%{2Ldx<_+B$0K0-`8BOf!`0J9j5y-6%4HBr_kBY~zR-XQPVG(x@mTX}_T)j0%5|hmxbMXbkpYxS>i`ee+lq`O<J0_C_I3znF69UUHK?&K%*^|No&Xw7MXN(Nxb)&8(S^rWL#(=#t%$ngoW}-e`FJ^lI$m*1*Dr!PE1$00$$vvB1iA{X!I7AS=Tcs~t+NIZFl-}vM&ZS)L^vIOwTu@~NspR#6V)GN_vz8jqiA?-K<Mnm_MHMs1uZ|Axlik{9C*o{$qZ?j5b^Div1in3DRol}14dm5I5T@nq!Nw_kgLZ=e6&1ZAHfUf3-DGVvi4pS7MsTVxbfTsqx1%+kV!Y_5U#0Wm0ic!>7*PPECP!yIL*fiQiq2OtgZ9jlsGap74mO=`2R+`x{U2)Gw*3z{UNCP(KCH3!j)V04hC=fH`z~tGGs6Va|nTy3ut!6Vm3UQi}qz5Dn9Bjx4wgaSg!;v{Nc)Bk%X9XboA(eK%ndOuGQI1>=0DKW3{Bm%8QOg>YA1w%W`JcKrDerP!%NeMELpvvLZ$Lr6lYpi(<MFxgf|IHu4&ASOn}gk`qv(%YP%RrPxuR8erh?7I300Wlbra!C|!{gpNip;_W|ZOGZWzbV9Rii|2_5*NAHk{i&9K-z)D)%~sf*zfeB6$c#R#tG7c#Y)z=g?6zr2!-azXD7Db^4yEAOgl2^tPy=D{WKk0}=;G7G`xMq|i>B{qy5TARR~g3O239|jUM>u__dKi17B2qr)x&mw7I^PH-$sL{V!pY)UuUNkk)Ixs=fLKKa?l^w<Ms>(ax5i6LLVPS_cwe*$D)`E$%){aVDA$LyTEv!alXt~Uf*7QA4tp^WFVB$D^d~A*3gs2r$=1X1*oRpEYcSWyF@3>7MrLI9BU6J1QR49wtMTV4!fQ7lo%{@r$&5RO}y#+tX8YtWf=od+RA!<N|TaP*`=wiAsN=Up^XDSHn9dpp<Gr8n}|u;y2DNl^Dr?*u)?mzgTwxb#B_pb2at(%j|J>PkU<4_BQy(fVR}tz45$wxUNP|0`ne$HhYze2m^h|t;B$DhdUB4pP#}{T%KpTNl|Cho{lO`PxS$iT1O~Ur8{Wia!p6tC1AcuFm>zv#+edFJoUkwyAlLJv{(3$*ECsr(yS#Bb<Rmse)7_-?P#eIjo=j~-XluGYD3|BL_r)M;0qWyRlm*pYT}s{%GD3ECUreIXJq|#6qEpuc4b)9ppVAS3yRiH%{MwdIh^mw01L%q2s$TXIB@ez65hM=K+n|E0;|HujEZC>ZZQR&E3=f$+%2LWH%HU-Bu<Y?o@`>CYP9D#LN)QLrec7tqAwwTMVMMXHVSti0t&6b=Q%o7rbHgzL)3Dv42Cx|B)R=Wa`x%l&Lc;bxzOZ@)UwSVy{rGjb4M9-fSV$q!eeG)e^ael%<Y@IgEj6gKqhlurBLV)zfuE(%?$UcbCoEb;34q{ZvbaWj%d&al^Hl~`0BObLn{9n23`)tZ${?w75*TJ8^)#{eb)+oE5xj60z<<spv<4J`#kw(L2SJ1V_lzv7fuA0f2ABnZAQQuX)Zz%!DOpwAmwUTDCHZ%fDHGlUg(ZntX#FpHb?zDz*CvVDHB~R9O5$UpeL>x|(fojOq*wrNf|iy{;v>x6=71=owO1j!Yzh2px|v0Cj%|vI>wU+cr+v}6tdqd*#Rn_5S-3FXa|tFtmI`%7J--5;QUC)`binvFHKhgXEz=k&I%>1UtU~qikv+#mY+t49I`u(&2hxWQZ#1}t9RZG_35+w5%A}yUg(!~5Cc^5{+gVFw8O_g$tZ8uyZw5jldk9?Q8=27jtpaYHG4U9U37BBZu;%{IVbe`eOd=V1Y;QHmzmKS7(OqYB_Oj(IHW)X#m)IC=W!Wgf(OuS`?hm_DCd|$Tj8y1sJ7E`NJ6ggag9TSkj|*PyDsNKTTRj2s=wNad%fC)4MBku+pGR9~EW)u*A>TR&<o5Rs#xQ{_H|gO1x@ONeq$m6FxY2M|h`@yR|I0=yi$o$_fucZmVEu7Xky4GmML8kGfd&|Tu)Wh=p$vwWINu;PH<rqAbE2HG?AfuiQ*%QDKE|OauZPXqT3IQ&%&e8x?P)8Ew_eIlNa5bF4j;$#()?J9uGVJTmx(!Dl_(TUr<3S(0r)ZgGXOT|4m~<KLRzSwHBc^-dQ+vg7e9EK>ys^BQjZxahrgZ$YoXA&-<d#Z%8ZbZx`Tos?_4Fi(EK;jZ(%tExnH9u%zk0N2(JQIhdE6vp3}$*ZWq)xZeUms>|z?{f+h<D++YeD7*5b%ia7XDk<;#HeJ>UbfqYH!k47Uwof~Lyl3rYnjA={qIfRa@l=?oEA4?T`9b&O50O)V2k8+i_#??j2H*zh{24uqX847zOc9-vbs%W~H0^z2&48<%KBczradWin$nn$<f*Wk-p%_DB|8V1I6SUsyOyFe*c;Z&}uC~vH>)7J#my?y38OMoyt51&vERXyRIt#m^crSZ(10d+*xI=L^QTk`W1H*!aayvrlvPac2)0K~gsq51c3RvBwju-ft6bOdp^D)0#~MZlU4N7@px4L-C_DmnA>;1^W{?lcgOKv?h3Ucxo0!dNuphf}<4dw%SMt*O(}ZW<$MII}Jw3F7`UBeAOYvs@5(%z7r(Fl`zhel(n`<k35UYT{N#ewn|XHo;7s3=1u#FfAn=IEQd<U-%K(d`;#6LMVdw$2HQ|Cy-NBl9q1YW}vp!^@u0artBK~EK#~AgpJt;NVUpVHn+d~VTMhS$}Y68)u#xcG%(a^_SzV(YjZ~7d@X9aMoB1=n6O1~Zl>t{pkPlh<10+<?rd<f%=bpi(7!jE3cd^<4;Sw;5qmh5O)0d<K+yNYmJC&@ya|FLW)?{yu?x^*wrC<KTgG-a>Bx@bgxZyfNxk@wlFjp9NT@&vAHcc7H*vu54+@D}DHnT>79pZSyl+A6v@KjhdeyXN^7U}_VWXC8KmjqJ$UKQrNL`}%=N)PHuX&69|1^eu8cS^fHa*zke72kYAPUK{q5P?Y!0fjTGhw%Th6Rg`;6C;3!g=D!A!)ooY3$G<(AF*Jbz8255yFYNG~am;I=}Dy%CN9${U4_Yi18V+Hd4{Q6WLjPJ4P-Y*U3GEp6oMNxN#Y9HIT5LL0De}fN|n9x>Zm|X3`-L3GyZ=adPN3m>n2+5C39xw+UC<uU%`)yQ0vp6?uii`4YaF+|2QmQvs*Z5gU`540LI_mv-hz4bdM!ifyt-f@W_vg7WHl4n1@tW7Zm?9RBT;0!o)5>1Yt+g%anSjAVq4UWeuqyfz;nNSX$+wGHicmX9li7H3ew**G1j={XTMv5aWh+8k%_YyGq@Be)VPw<P==5j|xvoqFVjPL_p`gDcF1ZHmb425Mc23A&YFJG-YAe3d&nBqI|hgZDAjSU@T5BjsgVmqZDq@|x57zPbOpUBX%w2wjAFzUG$+w4|l}qoGwK9>;F?TnuuCqfNllRs<aSl~uZ~ZrWhBORtUINLn#-ABzCXhcB~&v>vn!8!>l(vsxS3Yo5l(8S}uUrc!~KYv`)Co7UM&=HhUcmWJy!OU}{uh#G}V7UiTanCAoHf0r%upym@%>9fx9M+pZ0JEP;#kHznUd8Ec!J^-`K0)-B6HM`-E`}i`e#ibxRd*kcf?*!*TX7CK<nh`L1Q-iTBwj&jl7e5)Zuwe7KR{2GnlccZ*IE9um2k7Rt4*D&LW9ttyJr_u7AXX$sPE#O*3C2$%{>p**$(FLOd3VIc0$e77{r4zqEUvVC0{DgBp#aKRIXAl8!KTUVNg2kD>>SL-#yWpBC}s_sERBE(3Vo5$(oL!w-N=zW8a5?}NJ8L&@liz;=YS>&eaJz+){cNs=@~;@$BX|KOVUn;zzfg{<bgNOLXt9)yR4~hRN<*35sJ|_B7M>zmm~IO;>%gKBrVR4d4z;(?8W3@qlWaTo7b5km-04N5Oqvg4br*9<bPONqQpzhu-d2;1lp?n*V5!zXpwXz;C43>R+4KsdTL{r344T*sGIXaafSf^J+1-H<CIBt=;51*6qEZ%(JPIW{mDqPk!)@ZQ}|xU2B#~Jj;`vVXPw(_i`5DEWfp|dA9;!m8J+uT(cG9xO;d&*cdlqWa~bvs9t!9)=XlbWX017_Hi!F8=<P9|BhoEkxi%b@$s)(ujHfkRK&2;h1$y*$nB0jNyElGoh>(FG<0hmWA_?`!n`6~o9e@cg)~|S-ff1|%_m8p9NC`mj{Eto&R((rD90ZU`TBbpllU(%M1_sKGTfgf7k>y-u7L#qx223jOVj@AuuONzR33ZtdsWd}oAil(EpnBJwR?v@m`RlRKcQ*IR>|b2bMCqAaAgd08<*BvKkZ(cxn0O~f9E&EkMs!wlaUc^t%czPt&N5{9#G1@e<cz^8$r^_2{wLiG<B$Q!gKWyQN=ZH~l~B{5r_Ltx??{JLFUy_f<Ie8_n|Qp6qT?A|t*)Eh(l;%{lPnkR(g~`1=h+70A;vHjp2ync{@)dvN<uwb*k?DKj{j%DfXqoIvtjH!k1mD>iBoWta0?Q-0Vu|kzzWK7)MhluZP+vcvXDE~DKp`NbhGb8?kciMD-pvM;=yh$3E^Iryo8C|F62lE2e2o$k`IVvU0gUN@Kbj38u~9va@u^ZB>{vj8)0)3cKY<u!)s-mA8&hi>`{gmKF3C|a>y|C0*rYu`+Z|M9^bJMZ7(yX(3jwh@`1;`Sc&XM_t4pEZZCcm8n`<+H0wS!n$sg<3V3JY*sRh~TP@Y=;+x5{&fQ8F11fWXDlSiXv14`Nrsn10HM!>u$6Nb^O!kn(h$v)pzq6)9@<ZtRZ3!BkO&Wre>3*s^&?Hqi9P9H(j*sj3!&jfhT{^_;>WBC&`hRV{wDzqcg)xSe1V6b&l^e{8$6&X-%0wI`tm3f+4t8s_a;8zDRh(pyEGGG@yhtT(QFEP)W4EQjGilAVwx(&C*NR|NwG;2-79yGqY)B76ePbjRyb+5q9~fw8!~zQip5-zeA9@sb!uULI=}_^xQLQOC#=;l10Lg~^WymO^ugof-gPaGNP8fm&a?=E|V2N%uBd3%n${>Bg<YYRro65j^rzIRPOL-`xN&u4S9el`Jzv(<?ZBZ_nIc!Ci?V^wL@Q~d^VEDxBn1Kd`-=*Z-LUZ8?#l{o7YrqC~SM6-7fvdq9-lXemxyb!B(w<R#pas9D2hR_R6<+q5bIyF2lE{?~%kb<a-8+|=0!UuhX63#X!ZWpVn1x*78;_HpgbSy7&#}Eivu+W0egx4I1$nVysA6wxsaM^_hhvuU*h#L63v5BB&hZ<rJJ!<DP<Oj!pa=sRhwWQX^=P)QE>hltSoU(VO+sFqB2IFYO?^@y(Qq#u3vw<=H39*Xn-fmO<vSHU8E6p9D@A6R2+JAp!+U29UXWyHbUal3jBL`E^8`s1A(<a?D~t=qAh8Yj#wFzKPSc!hq#44+PXC--#2&`=kCsR`;bEY>$&nwW^*~yxy}!}@1JR+#12V`U1_>OCBOA_p(3X?)laK%U9>~f@#h+cHc)bWstE^^GCQ5>(X~GIigt9kU)Lbb#6xW5Kht>JXNt*t}As=9&=(d2M+fG&rzxKbv)={Bp<-VGOfYaHb{-+vqaPCGl{(jKvKvqc?SIzA&pNbw+<dm6Jn^_yw)72EHqK(IM{-8N+L34uOGFIlV=6EVFDKrqH-`di$3VVo`l)DSwTD)j<&O@*0^}vIA4T$p^57IXT&C`mzrAc@eA6?tTV0TYid$vpZWeNlP1xk_Sf~S)Nz*-K8(0c*jF8|QW5rO8ESj1m>6*Jm485<v+Wl&7BWs5IIDA<&z-24q}j`ZXtvRXf#9I+!S;e;CV<OMEX%~?*BG+$}tsZ`<cJFHZSfg$uzT9Q?A8Sr5OkJb*g%Cm>-N+YTq1Oyp<gt=O-V$^PfS;Wo(s>h%rDzGd|8^GmmX6}-A?0sxo9Nw!ziqYeCMBChylr&2+aW1&~r}U?IKP9*$0y6?(0wd<tM#sF_IEz{xH|8`&Uxy0_hl$6{X0t9F9a_!&#a|2z3<wMeL=0Vy$I`p}AN+`%qbpYYHg#~Am^z&fMaSZk$j<Sjw(Yaivt=g7qGI9(0t!w91B)+)$C7)|9j!=*6dsG?gvY`Sfg2A6g+&1aor($$#ioK{V$->(pxAH}Sa8B(!2yYtilx|0I4TIGqvb;oO2>kCK{ZHxmMCIEu)$nNF0a4@2`YOQk*I+P-^F5xiG|MsV^J(d@HQ(i0R)5r4+exqDx4^=;qf?dBsdoMyLb}^2?xnzEfNJ86jVO1VM4}wDxXovB0s;WGdI_3U}NDycg)u4=w90;6&sbkyET4?jn3whPSN$ZTjz@p3OEmqG4Y8YaUC%Kp%W3&5gNgnC~#NaCK=)vXvBf()gf16`q;~Q04^9J>r!!H1xOnTB>-lX6v-r0>U1~}ors4KQUQZMVRfhp0WcdPCHL!1oxdHOa(_F{<`@C-_tw&r)7Q2AyKinAIeEJ&H|LBl*KOl`Zi<`!F1a=5+rCy;xmR0dor#>9>P~Ul`IkLCagp%|gxqJFyxfoMoWAZdJ<-*3SNpcDU2}eJtPE4RyRmng?Cr9BbN0*Hc7Mx#Wro|_(uS;xkGqKZpT4C}Wo;#XHe9*OP_tZPX3o5+tdcsjM`5*mT)!=wG|`cG9*YSIiCoAG@YnDfJ{Ck>z%;yS!@Lp|if&EhOL0)9>mzctO!LD|*VDCBU3U8}-$a?9JY+Pf3nr^DZ-K;Qkt~%O*n#O_AMd4nIA|a-Qt-M!lfS}AS83(S3XQyx5zFTY^Dpb8CdGi{F~NbtS_iD&hhtfY{1>OP++?<L;fk-_<x@}nZ6Qw6WfH9~r9M;Ba$!L&SEkczDmK+i6O(y7wF?cJi~*l)(8Z0(EHH*b2T3)5C=^1CGH7%mD-AbUGKdL<LKdaA8`HIv>cnIi7GEktp>?p2gr$`!J!)Ol#e&qaQKYG~D&(XL&+;Y*ODoigi3mz*DZ`{z%EFVdg0JCFC^WjPl}TiRP0jL=WYot8u8)tG8V!j=T6hvXI2unl-dZXW85;JnCJQ4iMS|i{8qF{n5gYcwK1z%dFz=iKB?^lI23B6gg9A>Z2xVD8!NjqMjBG-tkH>?;qBx<{x*$%xj`hC?0?LOuFq0GZD`8?mVSynY9R$6ij!h_}v;njLVWD+FxJ*!Buop^;!XO|~@O;tikQI-C(NKilnat@<$2mCAMJ?)GU*&&I+|7#$r<%>!8f#-xFgLqq)7-S?3*z{=>=b=t<34X!gj~pRqj|M0#AY=!xwSVN3=C&x4pJn(ZaX-1I6@&8N*-k>LEgyU*^HUKS;do(Rv>=1@`bx}9KZO>jya9phQlq}$ak|*ZhPUanGONk-fXP77!DW5(MVk@Hg8fibBMjOH*RyYX~mO`PDfwl@}n*5a>2+bl8INfTpfZD5mA^2;xg(jObjU*6HEqsn!=Exn#qzPl87Op2R;ktIS`pZNVqgj&p|E#03nT($9j+CnUH)^JSqfNf)R_A5<;TMl)N{ZLPjK%3X4S)vXqM8VM4MW5rW2YL4#>{6tl=ID3A<9luRMRKr4lTK&k|wfrS&%iRi2grxUR*9ZtjwhFNqjoXfhDluWEahQP*ykrJ~A30W`1V!Z|>;lbRIvDZ7s&we$TVY@Wb$DH+}u=3io)YYw2%3Qq4b}{><>6lx2>*5^;^?!(m$rBUeS7~_z@!%d%T?9p<b5lLFKt6<^JWMOEq<Cr83Q=omG%_^ayF?_&=dBXfF?E!@64L7+DTTPeusl;qNl8X&Fqw&Qh?Is#M#jQmA4?hDBqG40Lm?1QqLyfZ=#fOK5FSV*LPX?|h<vb=l+s!x2KN`zjGU;cmo?MiXgyP9n_-P!zLu>}2&c9_acaN^;-JB^4241=XNyDKFbxhGtcEb#pb0Vd@zMN2rZ_+uWhR;o6BLkOB9~$!lFDmTiL_RSi87*!se~RKCLogcxfmd!>`GuB>H>mdA(cWzD<Ptb7qQ9mNvs8WE1=Y<P?*4>7~p`4%2J^)flUBiJRi-SCLRmSo(U>NMz*jNBjcwpBZ!$$UnyPqs;!02Q=`ioMhYWgVJy6CDuJd8#6;oq@Ir_W*IFV);(6d0ISIL}T)NgWKJgKZ1jxSuFTo-ySyt1iV@wXXEM*yu@{ZTqAeT~o%xh@JUIS)&?2(=+ODEdcrufqE)C#HItK{n6x}V&P{ocC$yKD~iv)kb|Uq@VT>YU5j^wquow@uz`bXB+7w$|UQ?bIzc?Z)55$7JS+%dXdb{~dm#qFcwD|BCLtue(lrclq7hTdFIsuJ60v_4mbeZRn0}o5p!>Hb-=IT+C#z%letz*pYeb=KhPi-H-3suBA3M{6$RniQRa)W`|-iCNfSy&qjpY)OGpWI$U4=MqgfZjhEB0GrFeJ<^Oc&-?nY1yVl<RZFe~xy}3i~_ug);-!a>>+e}S#&N-L<&NWPS>yF>hVQZ`{GaJiK#s5TgiSF3?<>=nj@$P><?lT(oNJs1+kb7*Nrl}*4$VJU4;X&p`=l$+g?0)x}?8`ZKe{Eh}cI{?X-sI%Q+}7B+Zm+(t>Ta&KGH*NkV>k5I#a?y#`MBDc8?Uo>bKicOW2Q1Py3r>wAJhTi6rt!h(qwfjLsLE3m8%=NbQEcb4R=E;-Ta%oleYb@s_x%?8zZ~#q$0jlSx!AwR<_1jDV5l9FSeHLTr%9x*3#D<vUY!Mt>3*e%k_`lQo_bAAT0!$iwDElg|wbp7|>&%8uM&QEhH@m5d|wnIdnKGl%l9~b?dy22mk>9GjbRp8jwe1B8fB(qdaRqBx8!u2T=pW_$U?;15$`%V8}Q_6hMFo&B)Av0Rc*W+EV;{kQ5Cb3X29LCDA*igz3G709)i{$DzSsTy+w=WKVxw%e5DnD+2gDnl~e0>rB-P6ghW=s<5XHkk`FEQUM@$ju-lLKvj2soT3Zh`461nk2J^qY^d7(H+^f4GIyR|IDh6PHGq%mY*C?nX9o@J^al54QCfZiG#?<ymJdzrU!awpP$Y^L$rPXes5N$28SGR_Anqv`K*N7WyH)30{zzbn#6o}}Z|x=lsDC@W?tgK}TH$0aqt;Hedi$z#|0O>61YEy8`3#u>@IN^Jdi&os2h+izjodF?Pw!##OQax3h$8Wkb$9mBfImxHn6FDnF=ANE*N0aBHKo<!TNw9*)6nTpRJc%CN%}wCgdxK81IsMsZ1!KCtHtl<$7cmQ8vs`j*<y`s>PyUy45!)<FL)iJ<Bw;{<RrP{)3#Q8T1z-tchm5{dW`vVt`GMsJ|zHrvGa=hNoDnt(+`ttoJ@1G@@1BgA|lSX`}!!5ZpMpjWJfMi??mn8v2Oy&w9og^Fj;r(G*|29wm!^4(6n3$+uPwV#pi?c=CMI(Nq|igf6M|Ts!I&(3f!<RZIGcQ5lw|Ag9>06Ae2)1Vspu)J{@rYX`mcki!#+44SH6Pp`WO*6kQ*!U=cvk$AogP{$<7Wc|qWsNzI?695Mp;h`eZWO|Grqpz+8=*ax8kCqCgZ2*t>PB7mYXu`^X^$0qn2CXr?(CY*^UnRCVe6uz_o%YE2Z4DNc^VIuTNR)^^u4n*+=a-<q$Oai)eef+sph|KY2l%#jV-Ca)o#cU6vi<r1R@r|-)?caOk+;x2P742z+M`yBr5O-_MD=|<RXP7Sc-{WP}`RNm<P+vBl@g?7JQ%X?0@$eQe_AC4P>J(9i_7Cja{F%=sJ?J1V66`IoZJ<-Tfr1~5Vc(oz<Bqg)ErI$L53Cz{YQF)wHx!i<5^W*nCHbU(M57BbCHy9PhJV&A1)swM?6&YflzYa*n#1Q_LH@Xj27yH7oE7V~lr&3g0eU{k_!KNQi&=9}`rpSUDXHHFkE3?tln2(T8W}(L={Pe=9oUEl_-!QjX1hB2c9U(DyZf%V_Sh_+&g*?UfIj7HJ&g}#U*NYlpD6ue{Efd}q0#8WEmxy)tk#~^rk3ibq<A6n+rL_3Q^bzrj3e;&=Q0y8<Kll4HcdxFr*(n#ujvnks76fcH5l#kukj%;hQx^6EhXyJ0Rg-<w;s<5EU%^m{Zud>A$K^)tSL<JI%GvTz+DgSovKmN<wX#bQuT8fvhWI1MKU$Se}hA|$+O^6&<<It1N?a{{YTNYzfkNjqR@wyUn~1oUvz`-u-o8?W-w#?Ge0h8Y+R4Rdg^2PgWJ86*Rw?tee)h7fGN^s3hF$%csv^U1}H2fOesCxg5bRzD#%_cmu(3GZnwdky*$4=e#N>$5U-@}z($F<OG-lwf$3kumzF(6Nl2YC@j#<p@CEQ^pqD~Tmo9FPn%Q6bb&z!ZLP;R}PHB5ABWvalUZ_yUB?mzFHFxoVEvBe?mj5w9|IzJyW-<tr2LBigY`-#%>zLCUTN$cxJgry;D1u;!Wcl<8RYYHWa8GD+Q~lTNS4m?7bWX!0b3@w8zibR#RWL*)VF@-mj=R>xJEE`<v%P&NB>`8yaZ_d|B8fnzc+}|1=X|E|_#jAKsa@G2$36U<D4Qe}XOhS23mO2#6YK3pL*6-qjpgR9UrD~u8Jca9>chg&)Vt21ut^qDwG2DtBwN|j2~?71Elm+0&iSJ}Ai;zYKaf$Y@&%O&7DXR)w?+-0_3$`yL!l)WDpNhY+KSplTwF9ZR^^IY!j>lAVlvC%opZ`EK|GsZ(?)k;fuGL+tC5wL=cYlw=Bwg|FrL4IO8{12_LH8PG@(aUf!Y8aGC+j2*NRjMq(-)BbTB1%yrG8l<gla}^xp<eB|WNL_NBVKHel$2EG(<jrpKz`ph?jF%(a06V(z6aL2HmfK+*`Zl`Ug!Z3`1*c&zrrBPU}WLAiqkuZ4UuD#KyyLKF{YqpY$EsTU)?tW@zue$c#uV<0cuJulr}B+wsJQEV%y!Od<85fDM`4=t!fK3dP`2kV8?I3*PhN<;}?uy-d0@k@ue9-I6VHs7`}E>)}1hK0$o1UdCrap+Od;({i;08}8DT9%M9@bGUP&(DK?9ksc>ZsNbhZRSlw=8pJ;R98Q8jT~DS*{P;{87LUdMY!ic9SEDPdS;9)?uHuTgHM2nCoC+*eGcES?B#}(O9~3WnNj7%u?bebbdR_Ij-!?&Gv{d5A|ja$u+bDZ!1%^9M)+#3r9^C~=tBAEmBG^)$(pt7t1W72P4e3GNxNcYR``<C*>p+<FL}p(Q#S~bI|#!}=tfw&zOls-u3si)_9-Xxr;BPiAoak6Loh0rquYuk?VlZWLw|v_UEl`2)!650RwQj)gqBK7W+E;qZfdqt@aMj{UJs?JD7M`aLP9&+hMt;<dA4pu&luFI#S2fJ)d@-8LzR6>mBsM!_AI$a)M=NHqhu!(Fk}j?D%i(ZBp7XQXSKp0CVcKVS4eR~DgQ*^hNn$ftMx)rrup;4Og;iLcU1zLpvEv~V%l&iF%HTWc<IJw>HW_9GK_W5Zz_}369WCxQ~vb=h;+~!RahSlvKT}d+?%!iC_<#o7Nt^h6%(Yf0TL=vN`t|8iK7x7HHd5ul~{9lF%Lux3+d-a8jp1B<TE!6obA`2%82qn{o5*82D{_AP7Hk`Xk<dHc%&f(4_-QXj>*}yJ)^9eosz1pHLt~~q_<qgi_K%RXXGp+!)j-lpv!M81m%)=-WWx#pElh<Ly=%D2Qcu7-9-IsEMS@{$gMAN*ZJOT#LSk#egRZ1L*zA?v3vM12BOKZ{z*}Bl83W5FaGI6_ks#0XHDgMGRY|A$k#mQKGp>;@wNz4<(E?#{=1<>E05SL0qjTe5wN{#+3<o}&L;9HKwps1<a79Y=M*T;@oqYn4n~Bk0vJ_vWW#HRZXg-c5HBiE*1Y`)&!(WHPFBLE4Px$ENO!&yGA^q7V7aLIh<Ly96E1aC(D)2iCWz=ZP|y`WssehUYzRh+@SHfB+0ie~;`fV-bgK4jfk++Uh!cYp%=sb!EhQWk+b5%nbr?;|Ee{z^l4RWxbbG4G0Qy8&bWB^>xvWQ5L5W#?l#GZm`&&cx-GVNRCa|=OmN6ppto7*88T4YQhBhF1&JbuQtX`k<5?Wj=v_u4ihy1mdua?jilGo8VnjUR1hsEYtE_W-IaGce4I&}TOT!5<?9rIApgVlI{ky8j>nxOT86jo#nWRSBn$RCx<`Q8Rk=i<gPmKO2hQ0{%Q!E^IoTfpK$qCsP{t`OSDk;Qr>D(@%=|6%6L3~KZiAK_jTY0|?4a7Y+>3r)PZR9$ZK_X5HvKfP69dqQ;3+qg+-0tfm3Gg5{QGmjm$Ro1(C<5^)Ko+vhodP;RtV@UNvMt}SF{7nPhi+Q#W1ft69g^Wd#{WwaHNq3z{6s8>Lz8*atgT)`8!t0KyF0FD)yQEFv3SD|9hz(RAj9feJo6d?O-em$9g4*|zv}dS<_Fm1@h0rqAE<D4KE(>hi6mZOiL0VdSj7m5&N<cGx+~h>M%Txvl<s|Y+T-;utT)aV=x#Zz<qT12|+;u$Q1IZuu@Y#?qqy=@)Dzf>!+&G(_S?;ot=mk0-5|<z8j=I@Ri`+s%7TX5R|05Ono;RYVTi!{;{ykOfQynTE+hZ}Zp}{V+Od{i}$-bHg2(B3MTp1t%$!;Gf89A8?PA12X(+x_f%^?>n!JN712sV_S5*5ouWEu@^$wep{i8}Qg$y9}0=*AK6%AvE{E=5TT#$G#mfO}eLCa#Q{KA;X@VC%vjff~^OenMuw+JO_B5!>w$kT*DkW_e1PkjT-JSfnW=ZayXY?rusC;XMF&MuuZ;^2glTQ_o*IwkHT|DrdYhb|zrSO*EL(nk@<#N;_m~e(21{683^=Zf2fHRw@Zle-#tL>8gnO(U-X}XV<x8s!$?h$aBcu<leuv#4rhztSnQpujrGa9Lls$VjR0kF$%6>G@fSSg&UD7BUTMFV3sN<F<xaD&0?-9>L3U?$>hOeh`zV)WewK9Cir%Z(tR$k>^hxuU~4C{{jaPd!W2Y$QTlfqu$oSl8ncx-Oqheyd6hHd(U^_fee=&p6;&VTIMDzE#WZDz*eKX+{|;H24KY@`J%(N(`b-)#`D)T=!B6O-hTA`7iOTN|#CIdO{E3-+|J2E06MQ)M*V@YIKe;6z#1BRo6}i3)1yRNKSQnm=1Cf<KY#+w-z)S%j4@@(z7HzQ&@C4;lgRKhENvmb_2)7UbyzIO(wkVn67AF*80KL;iA#swfrpc_wTpaIP*PISFrsqb~L0*LKa>2{%q-Hk-_G6;dl_Xe#fo~&5TS?c26c2`(cP?A?6CNR4{E&?!J8n*W`~%X`6e``aaPMQR4dQk0wO$nnldp~dgBO5-n3EA)3#XNa;9gHBzC=wA;srvKO`oFrNt6;D718d$+u*l$4TupwVSHdX4@bpLT~H7r9iZh;mHzcj5FjB#l><HP<-(OPrqunDp{5$!-N<;he+w%{3!LiUb@H+}=Vp11oaZh0TfkCxH+V%?-fG4y{Y-pvV0sVn{la9pM!$~x9%E&Dun{@@sxz-4;@gYrKmsGZ!|}uWiXv?!gPNe|sHTwDb$NAFI<8fGPlOl)+9Mf~K!ML*xMtJ6+a+cm8iW0LanlM}dTD?I6{#jtRct6g2`7g_588^MUqy%iMS))&CM7d%u<No*V1qQhb)&#J7Mg(D+{_qorzp}3%<tZ3rGtTh{$4U!0yJ^PV1E>W`SC2ieST4Z!CcpZ7Tci|^pXs{r8lKS=FAX4olA)qha17NYr8#B?vl_4dl~5>snRMu*7_4J1@_m6xFkI+HlTGR>xk$WQvWWkh113#f{qk#JVqt@qMCnJ=O94nc_Dx|%L4)1(s&vT88~ui7iOu7Toe5MRc*xtGd4^kRz@LJZ#*3_0f!8hAk#KxWa|zCydU{s`HUhVGIl)1Z^>mjtPzdO0*S9{&vDFm@*g&}inA6AS4enUswfmxbOVY$#6f*P`jnc@7H;$j_^61p_TceH1%b7hzRJn<bJFd{36ip*FBVAc`6!Lwr^TKtJgZj%Id1_Wa4ISC3@FD+ff*!(KsuiIo1o0)N8C4`_j+7V@?MA%zSsCx<{2GCOv*6{C(k;>Qp}9jER)Gh6jGX#1chv%OtZ?zu2;TOj?9Zm<SpRasm0$G*h&hnUQR7jTDtpv5}@&A$}DU>*I%vwAxdb^yooZQ3y=paY)+iPWqK?tU`OF0rrT`VmVo27C;8vBo5?D;Tivz0h==>Z9rDZ?!e4}|1D+$&j?Wne!8lqoTbq!%f)0=2c2dzHYG$5ieW{W65}^Ros+H=r0jSQ+AN6HF{^Chv?kGVg=pe96qlNg();E;ggey8JkpibKj1}h@^GKEnM#WEV34)AR>)ilz1bkL&4VHi|8Cpa&`D=x2UCLWUao&@mLd?6KepmmZsP*pN9BViD;J|^PG1AE$$f!^wfYoN>(`>7%LEQM`py{B<+l7z%Q(T21Vg3hWm<4r_6$G0|o~KJ%TC%uR*Uux%o8XN|`fo>F$jA_zWXT8Ut|WAc_!(!iS7F&~^~tZop<{dm-yl?dxD5mA(P+_r76iu!u73FwU3-!sH{UAHa$Qgq`_kkQ*}>}#*I82LmG<)Y6Smylc|QqU{L}>6jl3Z%ksc25e6J`2Xjp^GsVLy7E!L{g_R%X|QfM>5nGs6(Na9+RhT#}wzw(ziz1t<G%JR=Q%~uSPpnzrzQM-$>V9|U^ot^tYAuFd{E2KJ|27Syh*RN1x6h1H=0dtK&r_xe-2SpU%2Z}^PX6Ly35@h*woJ~iCv=4`T!eC1aM-yM-)zv{$w+AEv?CUNIw)he2IGcmGPV_5enT%BG;zt^h5V;lr_HuCySHvkge8Y)?KQ}eC;(Pja_1WyvC&L&hKYh@WhW0c_c6aikpAx~1oXTM!ZBa%WaD%KVW&)e{=R(M4P8c^OU6GD2N@8iusD#29WVHn_$d{T=7iyuOR1BVZss^-?Ys#Vct2{4;$|5Pv>Mp!*;33I7t#?FGPqfF_7C`1#aHK)z(<4cWn@hIP9>ppLSDr#P9^so6WDvOaNJu;)5a$2jY>d@v4!XI5%+=npi_ssQ!lHb3I-!J#h884cI&5cISO{k(DrJvnP(HSEKzIffOr~#Up{Yr1ji{xHh1d>^`<A>U;+)nO`CrlSD^Eum>BMvXKdpNd%--%@@*^M<$nyxDba*W2{doq1me=#$yitXxxcJT{JBOMT*II3GR*fYkCNK2?#TO?qLbb#I<HR9c@n!k&-fq0;$~DnLJ7@(V7Xu>ugK*n&c<ckR$Tn-B1hla4#o|O3ES$vBqUNKyVIr2h8gc<C2Oo0x&SF|yf0Qg7(BGb@2Z|vD$Tb-N7Bs+&2$S{YfcPLjr06XAw$pRVL^{O*Rc$5`QpnCf90e+VHp{5$?&c0ngJ|lZ<;B+ska61_p>&Ndjp7ABREgqNZviNFCCW;6Rv^Ry0}C*HMkB6(X}>FgX41f(7<>^Q1VcTv0UQ8X4iwvJf%hZCRnbh*-+9|(fj811o>}vu1R$N99gE$7f20~>wO|u)y^^mlzQJK$y=OvZ1SFnHJxB8O7kC6Wdvc^&B{*s}OmzcK8V)jDVr8;&k9+gLx&i?{3`mGhkxSf|O2d)Gc2KPRBw2!$3kAF)g7yY67l6D@C5h&A#p%+#L)fe^h67}NAAL|}`bVR8s;XZU%#bYXlV&P2<SSnp0>Ck8bV!JoWTFCjr`wLyT=@vU4$een?fO@XDxUKXI)k`0{XVHl@e7Vg8tl8!v8vGp>Dr<3Ic6tXU@WI2!&Oj|$MG7?4PB}AFPeg>4xXV&c8^7yAZme!oO&eGpszT2!IopiQ=j*yp<{e(?Wss4qIngxIbWMDIve3en-yM81LqVzK9<VYiwU-x^^2|%m~V72AkXd)kz$ToB_Zg9G_myevm}{T1;+JstGF9lNC?PX*nN`Iu8V(whC&<x%m(*#W|C@RpC1orG0EROg~(Pk1$00rW*Sw-p+178*rX%_x6T#HIf{CmP#|Ia2TRu;I!InKl_*=%urfNC)TyDOW?YJFfO3-<9hCxVEkb3R{q(ZeSN%i*Sceh8h4xIf=743ggz{kiUz>&I0p|M4q4r$Gvc4kxq1m|X-?0@za0;p1fypXDGpSGyt2JYrQY-jSFH!~|$s64l-oLy7(EzOO^;f_XwcjZArw;BjT`Yv5Wij8eD5%avV68Sfn~IF?SLwwqoFuUo?SkC7yN&1Q>BU@JO*(=vwK@}BsOuw1%r#q7rC2}yDeaNZ9GoY_7jw7I7$rVLN@^We^oc-fOaSQzP;O?A1yZSZdQ*Os2moZPr&q-m35AoC{k=GOqCq-lQyPdLk+wU-1;m_~MsLctA+Q2kNH1}gm&kg!;5)8Gu*;cE`X&+$emOGT%=xjhw1C2)(h$0%g>-Z-k>(1%#>H>JqnVQLyG1}`i5>6~vpdz$4>PCdjQLnqFzB$shf4MrJxKN2;m6dUm_4=NjttM~pBu|o0@GaAdlq%OtJLMHE2;8f0VVDeh<kw{IN*ym>0MfNVL|k=$pij&Lk7TEFHm?ytVeNYcOO?fn0nQROfVmO!%XuvCH&jCV-F=PZ{1x{1e}M%rd#zbiNOcNhM>#Keo^9b3O@B-Y-9o-Uc=+iNlFC`?-8ZJn-`%3=Gv&u(C|B+b+6yDg42_r!5S*pSJ|;WjI?83IC_kyL7ww*5HU=sL<?u*VYP^}Aaq;8YMC!qilK7h_!yfOxj(s_792!2O9SdxL3)_vn%63!W~lJ?M*~&9Aq6n0(RC4lLj$-m10ur1iKnK(4ymV|51vHAgd-^E!?b=)L^#RTjN+VjuM3Bopm@f7WAeYZ7fV)-a=NN4m(Db{$R?U>t!So1edHH{E0OZYfEe;(K{dcntis1Ck3tHN>D!v>oA^+Bbuzo%WZ$E7Uhaq`l^*^Q>T-GUtJ^0z^xO646AF?(52waf2R)^7I_w+plqf-5;@U4BZ0xm;hZ_J$pnWL4lS?Md%c7MR6e6H*!Yei?nd=#=P>Ffh5Zk6&>Wl+$-~@eqO_L#Jj!f^(Op`=7jYwzE79w&rT5slz7KM#L!Y=lwcG8~PJ80^5*a!fHbh;|vz<|&b#2s-Ar{wGGpdUM`+Lv;bxV`Qm75ReBJ?h@o07_+D$sH;q2XQsKaHUcNUql@0vNlB4b{SyFgk80QQ@ZM})moJX6Mz`KI@?zFHw0|gLM{ZE>BE7qZ7DYg;Y!^9w7Wh0A!^c;Esc{Gp1XPb<=K_-#TNZ9v=t*{6kZQve~5S*86Q=*^z@`SCE(6V=JG<*QLx_NkU+Tn?!<1)Xs_6F*xL?+D$~Boh(vIjFu}s8Srd2wNSaXl{QQ5K_(J_B-X&>tdLwnxb7oMup$dVBcUgu`i@43Hiv)H1DIlqZ5Fq|)+<udT{sFn^=3-g((E12U%Q|Jw>v<l{`WIc^G}LwiBHE<l?rt8QeVp>p0F8x6%vo*`rULS<6H{H8z;adfOeaeepcj{i9h=;eRZ8eG*#^Y;gUBqNwZ^-XOna!I?9oCcIO-=PD=My#n$s@=0!Z@-fyEA^8Q*LpJGsjcInP$(yao`#2c4%VPGz5C9l+5G0~ikE4$5yK!~$g@9>8$IU5k|yZLh$oTFL~J=F_jF=EUaz+aBC@Im<XhwY^P}ErmU5X`;44Y0g{(4jo0XQXC&$B?@l#$txdDD0+r{1B-@1oJNUyRQm7d63)?Q&S^OCL}HqRxk|ekMa(h8N<L!@0)U8++CEqBM<pP=0xI_>M2r3SCSn>~@gc|{jz{UXrurVU&f$%%@lZOTo$n-w;Ui?0gT<&Frml&gkOEu+TPBVrjCwgxb-j$ka(w!#=JF`B{I_77HE|-R?NB9_z7yb!vme8>+ipS~cqkw*MesE<GlTLRo?7*8I&dA`G$S0ymWo>CyjcPgJ1VHHezzooev;k_@6@4q!tXULLe&JpIYoS=G86>dCNyXExwRihg-P_v14cfUGrr*RqGI>=v4H~5rQS$TO$I^n&9EdD{}>mo3e_4JqnHZ!kGy0c#)?^KGG|QctOx3DvPIQcRhd=hxTR)Csz}Oq9e(En@=ex-f5le+JF>CjSV%yKC4LOGuj0FMO8pd%Q4L*7KtnBW-}8<@upn8bkr^=&K>YI1@J_x_BL6>fL)x@JK-B9JsP;4XU)v@B3A~~KXH@Rj;80f{8^CArACh{7oHN<PlRh$20Hpdi{XX{DG1=hr*s1EP`chVMtBG6!T@mQ!0{D=l57X`{B9g|vL?lhyB9i-%KVU^9DzJzVBy?aBBwTJ6ODA1TEF)^+m~8A|43c%T!XRlfQz-%&Mq9{W91JI=@acghAtcN26`9Zaky<m;L=q#!L0Ar<-_Gio+yuaN-1ehQ)?<Y)5MG;<{^j2D>BGRnE5otM{G*+f-ZhDihkX9uH`h%nV@e-SM_>)AV0NIF^Ts)?Z)LxiNGvC6cL$<648G>4amHPlcXlqz)BpaQ+II_ojWI#zuxfmxr%RMLZAQ0MU}>1T*Z^GJt#W%OHE>(5pmzE?-~G7qj&biUcuq<;mNEjs?=V`^)}o0`&D9(Gh74BJL9F&$)>z$r<~eBYibo+BS2Ih#@yD9pswo1MQ0YdFTVXSw=7|1b=@=v<vzF@OiCeBe&F9EXaLfNE*?Y~w0fNiRbJ_A7fK9vhzCIzsmb7VK`cor#3(8;x&_|syJ<+x5#o}eLnVq|Ya>ng;i&+W|*4Bfh!Nvt0J9V+MhRVNpm<*_%yFCk9Mi=HjK?6Lrh&bUxLcB&$nY~8XLA|#au{Ux}$s|jV^T`*5-IHzHHW4#o<5}WPt2bD=h+0r37kiU<Jv!{C)dCLIWPg8O@&YY7UPvA+LN2Mvk4?PLk@rRBYepkDWuEcal#X;HBr10=;rBrhJYYC~0k0gXw3u|$H?v1qfe*LfUiQoCxogZ0agH4zNAy;$)rSr|ZBV3%{-Py~E4k7Y=nLpsB!T$zVZWgfcYauhFw5Z6(YfxL#?thZ#rK1*4`(#>7*=|)Th9v5TJ>*k)+;5Rhf;an(FB+r`+#A=PH0fuWPYf)k3v`I7oN|Wtu<6{Wu3FD?{|wE&Z%D-DGQLuVL(!H5Tudt2LRrM`0KFUvadp<b3kU-xYal}qgpcNNvZnfFxT8F1ooak&i;T#QkL&BnH%H-rYgN=pfT(uEQ59@5K`7wurpG`dC=iL1w)!W1x+k52IW~NZK0E?P&O}5k7P854tntY4gV}+zCQv)I&b?)SqkvMFz9@0alc6hDl!xKTu2hZ%z{yuX9cNWhz#;Np?^DJzbJj;LI(acyI!H1UBs$g*7HAnh2|-gIeVHV`l;K6g5XtQv`pbDkGS)w4Fkgbq6<t7@!qMj@5JH3OnWWhVgJ&<3A%Iq2y;Riy*IJDG$Z^By)n8Iz}YG6i+$jwVR*9qEFIAX;}yALn8?LKNoiNz*=Y-$0Xcfac^+b6i(3^4UA){ctzmf3D;qFFwjPZ1uQ#Up)&C}@#hdp8+ro#{pN}(JJA=7bTLjA80k&4$D_0X+Xgy+iL$-@=#}d}R+4BR3f^-m3MrW-hOv+(B!cbr7Z<KJ16G~-4a<+yeXS*r)QRMjAZ1_g~z6bHQ$fC@c$2C!7ksNzjAJkN_S6TwD=9!4K^azg$02P<yWsCGFX~{+SYJx+Mt(eWKQ)3o{+fI;8F}o)khxRgNH|{*=pW_OAih#YaCP_0uo&2JZ{y%uAn3b7PoEl4AV~gi(S9ZB<3U3!(6~o=n<3P7tu2Ox&DQDObYPV7;Dnz+{y2b9DBF%_)NYGi#zs-(r0Rzx2s$_7opxaN4d};;Han67t+e=Y7;jq|qsGcnf=>;_^ZgnOr`{ALinORQ|H_P#2%|)U3yA%awq#V>mHkz#q2&T-!755&<AGri&2@mm<faqK}J0>k8950vOc%MKCnEyh5Oku6bCSaG{M$gC0CP!^@bEPFmK6QjoxCu$JW2Q*ho7*nv3{fnBk8WkzZw2OsNYyiM6i48g7UHcJyz?o=?iSzdKK`>$5*uBn7gzi9w+~?XBbzM^9UFrtmOqpwJdS*1-Z;?rIg3<wLR_qhF~Jqd<bu7mx9ndwMFUjtOPg;nXQ%T7t)mmGu$D~!)`$psC`C3Q#yus!u46m7vR;-cMbe=KCnt3`GnE)#hBxU>DiAo?u7M(SZCdjSyhf_`EgTGmGW|V4P!Za97;%I*b;qo?15X$6FwK=}c`U~XuBVzjo;Y;FF~7Q$#0c3iE|x0@Z6By<K@wW7zEL!vbH6iTE6z7(T#ivkBmw^|y1K)zAyDg6$UkoEo2uD*FAFiy)ZcN)PPT%0YRP~CYAp>K(TL%7^?SsgRQaH_A_We=XBqZYS2;;+X_{*do0gC(LWd4fy7_THQRE@NU-V1y9_&#06-lw7FSFc+uKI<Yu7|4xzM|>z{y9vG;lYRZ?KW6;JSK{_&QU;WymO3mSTZOYpM##8t9%#y7u_R|xeBKs9W*Eic)msQ7V({&WChp)tu#z|O7MfJ&!G7;r!ZlJ@naTbQ~K}Fu>`M`Y_NBR6*HpiFtNjqL(Chv%;8ENOiQ7kfT@xM=x3){B8A{vuWeqgY>{&2M}E%^5}ZiXK!DQhjiraFZ1bi8ja+QQ6VXYafbw9xZR1*#=X^2JN0h)#!dC;($YQoM=r>!Q;Et`a;IqM>TB-(74cZf34fBqEd}k<Y{9uG!j!?vT>MWN{W!`Y;R!i8v3?caXT8B!Ee`zi+M5qq&`ka!^Q1JYB<j{3~cRBw)SO6o^>NUK#hpnDWw>zY`K<qO*@qhE|LJO2dHWK($ht|+t7i*>qG@b#kZAJG~Ja{C>12jx<26u;|5E&?0>n^x!7EeE~dIjN67j|e})D0xbovN2p)scXLLLS#)PGaUbc`Zo##QLx>i{HLN@-%V{nsSxSpl-Jq<np#@1rRoD4D>c^G5@l6_B@B_tIEama5wInGKW5M*|8IW^Oe>%13ioWwbjW`DNrEEWR?gS-vJxr)NcXC8W#670KpyE$21MLDwJA+Cz->aU8`<oQCxQonbtsvuent<bA0E{Y6MGA0zT*j8)*{CIuD>x-gT0_+ROMxm{yI`-NDUS`}UVgUP_F2(6P}Fi$vR?N@iR{sWK|?s!Imy43Hk~W?d1zJsUuP5_yJK9hoH`Uyea`o{2O#k##P-vpa`}O54k$?>2&o?{<ya^UClZ6MIyXlHDo4NGv@ZA9mC*B8e}$MQ&DPdjh=Rs~6ZU4!$GzKKy@<NJRNCHDhV<!3P-Icco>u+));ZMZ%fwBc`ZD1179aOwq7kTw|h6>(gcLtJZ}1bx-Anp+olIFD<}GV}&(5FBN|bl(K7ZogSc6QoG$Z%65(cD_UsSAl8zX;~gd@gKQZWp823(Lq9;B_NPjt4iU*836Ell&z727AsyZwu_D#oU?k3%@cXIX0{?eksD}wB^l-|xkV~9BXbO}XtWzeoL>_F~)LEcFR&!kGdsb^8XARH|D)8nDRt94H@DZpb;19H&1$Z_qwB||(w$+}sV&FzMV+(zbp!nqlFZe5)1!?mfNd%v4S<#DS80gBM(@NnHQ<%^KTRy_5KU56Mx&I^eE4S5~v&|oruqVXP3GTb}<^nulPV1tNkKg&Dhm3H~9?np39Yxnwr_3k(v0N7K01Ke!Y!&<FXGCrcp1PYnRkIh!xZ=?{OIl~0F&D1BoRSr{8Ww2*^#3dZ_mB$2C-+W7us+Hgn#2k)gF=s^g|US0Y!{VF-j=pMW<&0572at$))msE6KZ-_wO&K&Q2w=nV1*4vx~-m<3a?_CG=?%Aig66Pv3n0)2ltOtEfNeG-OdV--0jc__fPa##ozV6MKN%tXP<=uI7NvVzYNcP*<FfXAdr^GJ+Dq-DxwkDoA9<ur9J3Z$d*vBL*BZNkt&(k-c4Kj?W+?_znO!WOR%?A8bF9%yjgG*eS?G?6%(}U;W#QC*Ar7%R5*Coz|rrtVl2|3W)g@8+YgO!8RgbhmVwP$Mh<a3bEj0_Q5+>8;vW{>huRu=@(8JH#al{KWo-~^W)2RjK(6>L6_M?{_!_$EQzoLo9~;fD*CC7BjU}Au9$YNMCFe{<N4FZobnqX!*@T;U5w(IJ&-cJ($%L_|N)3?H|1LvgS|r%sj+W3IZg*mo1K^!3znc?7{0yi}Lk$Ee`#Diz7Wut*56M$ZUjSt&JHeG0w^4>2S+_QzBm&0Ng%M$whStPQS=oms_#-pNfq{K$RZ4{pH;Ob%X$}&eE4+jO=0y|-mn3JVO??_LREb8S@G1sAx2Jz&6cWooU;Dpwodj|<1xDQ$p2_|=HT)5gCUt}3DoX_3TiS{VgjTkL5b5GwXD3};NZ6z!Ow4bByXkbW)X%Hyj3n92-qStr6(G8?-f`Y7wlWNq^|Ni^@#F~JIK}fgcmZwk!P8KY1O46mV$OHk$_|SYp0%7=2b&tpP7H(p${tI<vP@w|%J1yxv}sP68Ys>!t!DmZYLw2~hP6Ref^#FzwVfJVjw4MKFC}jSEygh!Onf!K<4weiq5&XT>h)?ou)#=a0IMD_8G%CvwvF8!@h29ZoTd_@0!G%c705tcL##s?<7)4ky0nkK-hKq<$YbZXyhBhDylSbCct&&(4=Jv3aMnxmrc&@e^AQm-BKXLyNfsaj@O>Qk@1fsw++FNLbVl34Q<cZZY)u>^N1(56S>c{a8Paz}`#*g(7V@o}VTEjRbHKIAG_}vW>Sp>M@;f*ssKxt17G2Pb6QU~09yBCs)N-ouMo>qxOThy2kKJyhURmt7_diVw!Me^4&{d=T6QT>~674E_)b$gyA?o%?R07w|c82j-p&3t$-a7<^G{bA&u0De#NeqoIFCc7gj$i=`K!J<SN>(>JS9PO01rW?W0RE9kaU&DazZp7u<N~9RwCd`1Npq>j!qBCrBlaZJ|8GGC30>tAUGT_yVeqOQbh`{Khft19zxYZ?d6_<A%q1cWsLRYoAd^6u<m+d8)AC;Rl#Dwv0`B4}a+`>lE;Xs08D>^&aDYdt6g-mb8bPrVmDv!zpaV%PrpmIN2<DxFkqE&Av6E-v(B$&6(xRs7n~q{7hI7E+GMs~pxbiL9^P5>>y>&nUEQ&KraYKFe|Aw$a04nsNIJA>ER-#!NhF3mguOf6hpU-n}Fs|3OEZ0(u$+coDK_IVOYxB-e{HAcIgP66F8WOQhvq$L+JTb27Pvg6Y)l;L1R2UH1RW6UMGm!&G|CA~lQ&v?+`(ZN(^0p)pAGTufXSFnO(Vs&{OlX+OfawtPQw(XLN9vhfiAMiby&|<S@|1atqD^Fz!zPTxpuLf$bbw!`9(e{1*~ST4ALUZKnyy5p<g*$Xk`X&lNSU{xcQjWnrRfl4f*uELTA$d=<eX$>LxR*5yyo#|)}6O)8t8m~{p1wWN%%a&X@uMXAAqOs71h#l9g_E<>^4u2a2^QD6BP>o+f^6}tZ7b5f~1|ANZ90`^znB>fzYD#T||P@W!L|EV~`z7%SkhH`F+w|VRx4-+Px?aB1D3f4IO{K@SC2Phjt+fKgyULws;&-*Jb{-APQrx11u^Aio2OcV(CIgdk6hv{1PH90CcR>o!eO21IlVekH@1LJ`(w<Rrpq+R6k7V9($~_z+0;&dn-<CxG+&WOLKptc)Qu%uPyxP)si`&rapWg4_lUY>nSVJS@j4ifqbYt*+ItbJ-xX+W`$UBQ~}xI7R30hc<Du*&<UGz7#=L?T_~-CtS@8RS%3>}h3vfLMsQY&;hL*OFCF0?R<i5J1Q&pX{mo}IJomAbH9k!IMCy3Q^IOM2Vn{22J4@3<VM?d^;|y#)yLgkPykfVr4JRO%l?nJEATJrpFgJEZC*(Z(sSGz~!!$?cT%$V{MSHTUujxEDuO+AEwz;LU^i*xwkAI_q+R2n0McSZGwVfsoV~l4)w}FBqyqCL>@fo<hg0^+2{tp7<bb7IT(C8M6n+_s%tQjBvE?}?z{#V{KC}&_pxCdh&Mcl+88!?e&@zx*HRpxT}m~yLYgUkc?f4IL48&4M~0ZG6vN%^CWfH6OVYWFga5IOzaqtr&PXK?pRU`_^%(ah&6=QhG@$E`J}Yfq!HYOj98z;wwmKIa`u?VXLG<6RXwOfW+Wc=@Nmr`54ihpT8Fl`JJ<tHu-a0l-5#y*o>wBL~b+KU&xhY05y}-#xV{ptygqaRh%MMSm-JsQ%nOtiR~1e|wLp);>{soL^vwfiJ+m-ZwDONtX$X2%;+AT3JPitoFi_ZG8AX^{=@>0d~SiE(jgXw$6=}I|FyFdDtz3Z`13NfzD7|jq%oAa1!71XG@_+%HxcX8<LqUexV)g`v)RO&_C3$_-F?dkjN8u`nbB_E2az@X)+^O%_zr;T*?K0r1fJOg1%$su@iLR*#yf>LhTqJ$Eji?^`stXYfbk?rQhU>oJRw;>~e>>AUMCwHA92IShK`d1<07<K8kD13<5LJ3znI(=u8QdLj}UbriUb5v<ODJ>iD8$)448d=S!se4X0f0kVY(+nC&p7K{>>Xo-`w&|44Sk@of-xC~&Rj7MCzQzO5&SaQJY;(at0&(6*&|ta#p9V2EKwTtjwg<)k!wcNLw)H<nZI#@Us<(`^DYVct`S26}bR<5F5K>8Sc3Gg=v`kYjikN@5CBvNGp<;$;)4(&I!26IM+!JgEON`18(`#{*HE{!&KC)_E97&&CYN0IH;ER*_@gIdDDO*QEQD5l2l_!1aK9fETFxcz?!OTn`kHWbS_QuyGWOT_h96D^n8OcyqIf9|}qvTA<Q~4LhWm7j;89c%54^-pqpUo(3uHliX$^oKba?Z~!jOP04d0jG~P5)N#n<zF;${ah#H%EJ(?{-y|qLEOn^*!P2Xc9LA7<4demZ(cDLif%!u3ViR_F*jqW7;&e*~bj(i`g;}23n^uQ~4Z(1M>$a>z<0s{_HKYS$6gQyO_172_F5xTTl>2cjkA}HXv}c;f(O<Z727m?8_7upsfFbOBGfA!1g7?RdpZvC_@T`}TD`^)3-0%Q802v(}aBB*~0pTURGhJ{je8(0Jlv1XYQX;pp=Ax>K5Xu3;0m1<rh$h<BU;a_%DQ#*hNTZh}mPC|=ySsVE!5EJq!G5>~<5<*`VR+1yed%P<!c!NmpB@|MAwcJXqzl>UD`$yqT_mA~G|mvl7d26eqK{H;u8Xv=Y|0d+v>nN_h`vZMml6s)xn28GbeTW=@*|JvrDSQ{xYM{Ye>zd5w`5Kl%clCr5VcfuRr5)=gw0B~nh#(0W1fXX;CL!CijuV<Lo4xB`O3ZV+oGEdohU+&k_x#9+<anNPBT~0X6zPaszFu=U_$@{6kJLU7#W}pQ~^OK$YP2TFCRG{^2x}mugmuIV;%^%zrvoqlj(SMD*BknTZIFC3sa56!gM+mlbT*9Dk@Q;Z-t90-*d7@evX5~A0#0qL&8Lq&_dtrQ!AI~-jljt6}GF(PO^i164I+rV;E^DBQcbZPg&TpQmp=ri8h=0UgeFtlR)hzTJ1=<inGLo|H7c+Cnhs$Pt_SSrlj+*^XQUdxYegzyLf^=G{PNmD}o%CcR@=!brOG+vJGw|MoJfiv59%YGB#QoEXcIBD1O#UMb8q7o)j}qA+$`8_+pZxbf0e4a`aWxqEc$y1%=J<1q!lGsjCeM>p3|g0W-p%LTXEA!xdk5y&NN57151yF}j>zjd1nJOy(Fh-aIM~BAOhbUPdNd)+001xYv)Ttem2>R8(0qLYob#_?T11B(~!)q+#(l^U@{in63`#Asddr86>JUZiqWWk{TAh>csM0Rwag1=Vu_{xp%{sJ`{DK=TxrPqs^RXrawz&%uHi4j~(Tuy{dQ;61Ioil!#9uzq#nJN}>Ghi+5L>R6Nz08n&*<R7}?<S;tkKtLU?+c}Ug>nObRD3W-y?kzw@}<%TLAMP2))D6>q(8bc+d&uB=JsBEcB4~>+(gb6|?*`vZp7%4eXBCB}!nHFM6N$r%M*kMZ}N+cq>U8;*H#=Ve6-g?&Hs6{0fwz!z=G?$OY`f8p#9JOsY8POv;Z&8dLsk%f~_ZKx2zB3iGMy{7mtXN&`HtUDk>9BILut8%fTU$`4<g=(#FzOPDr9_4*C?1lr^UaWB)|`=QCovQjV=>lTzJ5xgE+woBQ8=NPp=pTJi!c-l3ZwpqjEPkzAv=V^Z9g{|WKB9DX>dy0MC*MA7`Wad(j2@*#cZ6zY3*-Q#~q3(FV;w%N*Eh<Q=T27m^?#B4ULFaQoJ=}%9C|vvX)gCqf~oiHJw5HxX>9>(x#dq;ih6_msuK9u3AY<iZ$=C$S`U~792ejo8Ubm?&QrKF2sm_L!>pc^7sn(px24!NkZ{kd@nE+mrn6KhrHZW1A4rxsPWJ0v}U!{NKIrVQ{sBF+;l~;3w|e>PQ8TV3z3X8K1lFGnFd*VnP+9LxG^QOMOBRs#V};_RoydIYGT?UYp?G=-<A+fM2+0d#R<lYWkGxWRli~<JrX8`%t<5FrnlQ>I~GG)1E0nl&UDOT>Y3wCBr{20QvPEWL|bY-*+C_?hQ-HAVm@s2zDXOgr<KrWQIQN&RT`HpGIunyzrD!AI&sLd=(PPWS!vdWq0h!1U;GyHnX$;B)*d21i2AZEoUj_42uT^Gzhv^Fi;A<EN6PU;eI6{IVi=3aK1C0rd`7XnCLYJi6^UrXBRDg%I9s&;F;Uzi9Hl&lmKQx%v@E30#v!&Uj=6~M8A?gY>^_%TBMJF`xgaHC=6*&LrczlIBa~=Eh&&ZkMKh66#j}x2*&b&qCQ3H1c@mjW#B3}zG_oRAo=)0G=jm6BmvKw@E|HH52^5e4L0AD35Fh}cfd&$A0fPh{cnzmRPlXp1fJ<DSx*R+}HB^-kO`}|@(U?Ogttye{Un`D}NJ$a)pc69L#L)aAk?yCRm4&FPdI!2GHvSYn<=Kjr`5mhW9`Wl@t&|!|#;oc8Nf?&JXy^`#h(^~S<%LXEBTVggkUAy)Fr=iCs*e^SQ-oP^1uY!PCCZoyZzlR}u&a5%8M));mD-~n>MYIew?3(!7^j(Q2y0BGC}Mp91BwV@v#hqRRLqFdMO@S>nOR49k*FLmOw}TWha`7tQyvOYtTMb*j8w8C><>H@Qd4LuCMe;dAfXRaWjchl#Wgi(i8+x>j5il$V@yf@lQ#|fjbbFdltLcyw%4FvC3a=etV$9^Bz$~HxkFykp^coPu0A*%dI?E4P1Y0LL=QF>mWY0AsH#UQr!LEg!4`w=qQ;~Uo!!*99my11obra7IufT6-6eifArboYeKnoTriqTRqW{#fj(L<PCau=Lm&$iA(xWw1WN>IH89XQXqr=f5auOO`hDV||ETtK7rIv}$)skE+!iUJ|GgMJe4E~>(ME6ES0?nj6-6x%`9i~<l`TS8uMA|mIbVeo~d(4MMPf-wY0gP;@BrA{Zek7xo2{1??1o1G<L^-P+qyr9;h)d<tfD{gjf&(4QI0OJN1VA7(Km`g25DI{lK=20OqMV8c$`=>;I`Jz>l#95iNei+I!|QIv?wPl!d@VS)yF<$1^c@9%q?Cbk<zK%Rw5Q=ysIQ)Wzj0-_G!9g8CarZIurLg#wzCpe8fUnuhk0DuY7PbsQJsHi^=In^YZWJpSEog-GeMhGA{8-p$(#y)BBlglK9guW)hnV({y;?OG`7=wV&5os?rhI$bGb2->|L*n%=)3Rv2F>*llVK-ne7Lzy~I?^vw-ra_RcCb1^W2;IT4Df5%SU;*UeJ<(2XrN8(P_N8Tn=37%{vrKMI57;z_<l>3VoPfpnQeU^ZJ$FV5?Um3JN;?D0AH3#^bVASVgX+9W3)>}pi*ik*<oMJ&a~dBwB4c=gjgDuS_9;zK$h0r?-`EzPPCSCRsb@E&lQ7hCKDmVtobTMCZSidqe2tTkfq+W3w5Ey~PXh|#+gX7*1!0G8m5ouUuD&W2{acTJ3mno}{2XGv(CJNdMNi+Z^eDXUuo3zoZPbqFiRe}a2MAa+lSwM~8ie5$GaTMdchU)9sRW4K^Qh%WdFhyHVL^fYEgW;$kgvs#EYfl6|oA@!Ec9tbC9P|DR_)}%ef(+NejdISz$YoRsOf%C4KFkd;3+TI`I%WX@d=nZ{pL+O7rllZ7OsLXlUd&R69kNZ}*_KXaqGn|432n>KoHDtUZipfCo4#Y)9@iYHuSrQV@*pFGRmGR@_0*~*{r~8j7=TXyzJ1hw3u(0!=>P5qmSln0zSx-({K3X7Bh3w`ll}FYGNK>nZ^+c^uzSS&Hnn@*tWZ|L5T0C&pHoLX)>R4-cT3!o)1@B`r>9FhH*|+85W(z2U5uwn6ro-NYDgx7x8n{5s(3(I)K)us~BY&EGmj>8QeA>bZ&L-rQ{v)8@=c7)-r!L5nlzY>o(Cu>L3JU9ryA$04?5hrWG}oq@ZS_qT5?rG0UIQP)nODSjiGC@5k<-{dGPsQE8+j;Mk*O5C`a$8~5Uk<n00y1LjoHOiE&+QjpkA853z(UUp$_1vLSFpSTW2-D!ZXaP<!R@!zFE3Y3EzUy+GhIsOiwda0GSKzRCo0O`ys8}U8>TNkFo#0wcg+akbf>eu0-12aOotlvw2pbt0%jgK9^oSMqrGfEBsDJR8iJsS6J*_Gmj4$opN;J5uKbXy!1K~1PX0XF|FS)=%Qsr%UU~tj8fj%v^Kam*tPocgJ$<K)3l&rpW0fiN}79j<O1_weXhPeH8;Q!d`UQ<sjcSZmgHP-%T7K!<2?$4rmshenb7x)GLR<p(+gT#b1{uc9PkODR*(7sgcw;8K3xDh!PplmbrAtnJaaSuHNIv9QZa{C2imSkH}F8uz}5^nt9BHl`sU?KOe9*bJ-)BLv#|9{_604N0FfiK0e}hHi8u%`s)%`Q2E2%Msr5)4-iH#V+xGH!JzfIDbC6Mfg|j!IN7&$HYfFVN&G?TOCa{y8B85d@;RxZE?!rtI<hlWZGi=v??Yt7)13Ga^G<)`IKMV(+QBP!4)KZrZUj<OW-p>F}uKLgA8iE9XHGDpH9Q&oR;icXd5H&yu7`nSh-#YJjCiFrGH`ww~<@2U)`F`|dwt4)?9;?x<yRxe@6G{th_XNa=M1MO+N8Y?!8Y4eB{x#GwQ8kn6SyVnx)@`DF<&bTNb%49+|1;n03Xtnh?Fj-CyUD%Gvgtqw&CN;{;-a|9dX+%ss-L*;EC<91scf-db0V&c-fajE1C%Tt(bYMLI#18}hnBe5vUU`UgTxmhnL4?ufEp{Kh>Qp5SYXhNfSPHo2AT5gjSAGTU@t>6r%qXME<o_aOe;L*F4cb27t(7X9x)xwnFoRP^q!`4X86`e+s$Q*+%)OvUw3;t$h$ZI=fmf=jF&2te(GJcV{j5KbL<~WzZliXep<lo%AsYR%Fnuscpmz-8OSnKLh=lhBA2)mA3X#S*K~J{G(jqahi|B1zN>S)WC}{pJXY`#3+vPZ=pJhVJzKn10zQ^m_1K<~p2sqc=2_H<P&K+_GM)$cA>+;tN|m*_8PDahcYe<?*pHx#Ie2%b;dag|usIw!fHgQ9B)XnMm|Gpa?P+iY&2eb5pS2UC2g~VU5N6)nl8KU|(`+Jspsk@=GE{S8HCX_<3=dZs5yuLk!$H?$QCX{sbw9kdjD^&@3=hYC!|mi+*U#lE(AR)0f`p|`R&D1QkxWz7NaOc2<f_Z8_Ea;GM*!4!J~(sW=6UQ94b#@*ifZ<U0l?iXbz>gGdr;Mv<`{dFQnP`+b6YS~B>NbE?n~IqqT;=QEu@}N3TpydAkS3kYz;#H5}&iuAvJu{F0jMur!&BsJyp&?YP5OV+PP1yuJICr^KVlVkZIAaZ2nOc0c{hfdYBsIVD-u`YDE^o4zX>@<{yC%#)N*gJq{0UXy4L25_hW!Qo?zan3ltphb2xji=S|^@FH^L;FI$hemTNhSWo4JagIgBfRuCIVX{LKv&IZWFa&dumOI_W-1Iw_-a#S%qea<5Jr)tWiAKJ~vQ;;&LC}&&P^k%!N@k<Ra8yO<-1bV)!)W=K<6@N7lVR{#zgZPRdL6JJkiNr^&0Yu5M`mg%T9TTPTZy{Sqo|KH7lGL=b`n=vpqKKZAnM2$g7pbWE18pAS5~&R7Jh1$xS7Zf=wz8G`PNj#OlhjtBZ#O_BrFpfiP{XNb>HIdHrF!fxzXEXSNju%08Gm?(}6}MQnrjk$?h@;l@!piqY<_YTwyJir1u3VeX_dARsmE0U6IZ6lcT=JT1(ChtfXb~uq?vd68eQ|BxIF3nC+OxlJAr*_h1}zvrA_AEQ5|OjzT!26-)&{u(M3#w>4)F2rXEI@$yO?E4mX|E3a;oWrApliek7$n*GyIuscv%j;ZIl?-J<bCaD5I@Y1T7faz_v-I+H{gNcO^D;4-!c5wW!ZuxK<nGFo4YI#4oJXI5|1H?OHCA%D@qIm{`cD<djN~@F^i+*JvcxB7cIeNVW5t$KyaRVxVTc>)s0?48h%Ce8;4UE-5h|B)&P$fA#QDA18rM()yaYo1}rFjsgeK10^Q`<84-?cuqE1o&}P&vI)hk0Y(d-464JA%6e9d+T<&wk{j!_>qRr^$?bO1K2Q<_^m{5qd8`Ob-?LPtr+vNQjr056W|c^`V~%xC9!4T=u`tV8)QvzrU-TZwE=PFudpPW}aKNhZYE7ege1vn;$y3jyBz3pFQMsf9isZYyk+s-suY-W5?q=;C?uF3gA6GsT*cd!~-=997yE_sBConOSTwJ|I63YD)vS93K~jmymayt2*sGzZ|861Jf4}#HZ$XALRt!*%@CaHBe&2c0P%yB+pEFGwLXHN+P}4}4Qt#_E;%MFWj{WjS0h7fGCc~s)({aS4If`@g%TTTD3S|14)P4tX-7cyebN^Aug)7p^%dYG;^937lW}fWYijN={qq=7xVJgSOU7H`9vc*33yh4Jr_~QrQl2vs?6oZw<{k1V;`JQuF1k|cKd0S*GAgw+u*D&54q$7g044xo<i+F@+AHtdvO%}UIW?CLq#j!7%kjs&d_y%Dsi|Ze<GT5Llwh#E<XPG5{ndBVbGu^#X6qvvJ!_GWHfn_0ZDCy3y0Ji{{+vG-?1hg%+RNj=Bi2q^FL?H&1WIz?hp%wQsSB+-Zhoz+w>a&z`4`8(ydPV-Bxz}eXxXVfcY+_Nov<%^$61-m?8~Q^o3nLcTx&6GjtnJiV^~;^^2g)5yRn}@U3V*IX+!s-v|;FXbflYac3pg0vnyuGV}GjSs7r(|k7fUe1xZFl0#>IJ6fIjCW~6Y_yBg^CN`Lk%G}A-1Rv@o(DGv}%j4V%JSx)ugAdH%>tO^ua*PpZS&vGW=&I`v+Vog(rT=No+>>xSc2kaI_|4YFN(`o78b8^RI{zyOg(-nc9;|GyM2=*gVO@5j(`@fF+9M*H3N_fjkEQ5+4f7gwK={HtLtsMPQXIG7;CLxCBJS73E<vwGJHgK@b%t6G?U-eGT!`;zHSwt795{JfW6ZD&y{u@HYvh<$;&|+~2<%|J7E`Z)R;n{Dd5S1NoH+!JSKha4^B2iPa=E_kKv#S1o+=VL(E2qG|f5(jgc|oHxmX=~?lG|HNm)A7mwZF7Yq6$cBLLvi2`j_Hq6v##-7UDyDFT9Gt#sCr%#=rEhr1;8%lwtp(;g4Z0wl{Dw)v@Tk0H{d_6%ed_e&0<QBkq;qhwJM1*!HKOn!vJbvZ8WL)ia%YJJIP%*Nw;raR(R!X7@hc08zd8Ivf4FJzyKoKazsQXK3}Yr5S*kHRKYv4K&fo03)j%Z-cRlXb@4u2POmPaT@?HO2ezG13;-;`VfRPqa%x>w{%Dqa-l-1-z`u&;{l04)y?Lo<8HMV0G<)jZ=YRJWjeK6pG@zX5P)_@e>m7o{(wpaw6c?#<L7B}Ukj6^c2nGhZD>DCqFht$Z)n5C0Cin{YQW0MeSti~6@q@oRWuuHTp?~==xObMxBUfevUP27w@+2tJ`z~T(TN}_UHF=(*oY1`4dG$sOaZX7wAO1jFUvrwQSh1^`HR)&Fa)`_+=yw5Jfk~(>*YIr&#0dQDiA2El_#5Hfk`i66SK?(l<^SqXZ`63=IPzLc0qtOIXS6j)hkRrzs5_QYgBt8TrT7@cBr2n1!CK>Nxjmo{Q*9Cz~8S+Y+ixV^koU!d&3iteVO_%Kr||3dh6a;`%5132p-&}$0;DQDKnLc2V4J~<~)v<ZtfYURRrVXH8X+yA>f}QjM_2-NwF=g#Ek!t7)o!th3bj_3U$WptAi8?uxr`Ed^r>8o<K?7QsXE<LY|XV&b2a$(?E`MGVg}@Fo6k*-+2JE%>UF-!ndb&RbGuoC#clKRY7uzudXcr%VhRc$=J-W1+Of5bKS!N%n|~l260$}CzAXuX-ppgNRv0{wV~TjP}t;=wcjZr9O;XvSf>Yl>7%Y2%Tr{<B;`pqn}nIxQ%G{yjaE(af*@p=oKBB0{L4;K#%n=5@9IUa$Fp9eFjc>^k@?%hEg~AaI#-&B+)U6!Kp387#`>DhfzZ}Q_?Qp&pLe&0kw|&cs@Mz*%=b9sVj~!&AcsKuAM!2V@ZT>kW}l^?4cy?K(}}zroy@<9P(M{X*2Z94wppA?5_6CY*Ss&_62i7_&7!<CCNtrtD?3jzavhpv$E%r~kN51*)bfLV&(^U>uk-_@Olg(EnYiok{D0Q&C01zrBB=}JEvg4ZCH)n+hF#)qAF_i>=+~j?_v+_!*oX<7uUmPWu{$h$UYOV`4=@g~T%wKvjn93vIqNfHrt7hZ2de!UW>;b7yCa@1<QdlCH)LTH5@Gr)oswUlsj|l;yh^Ik&H5s3v3qCulC$$;5<MI6h<JuDPS0RrJ97xzIa4C@KO9ms2M%Gu708Uue$zxb*eiev$J`BN4qqR`z<h!nc8`m_j?)N-n!JfhRUJozAyWM6#Abp(=vdFz<)5R-VbfMekGWI%-{YugJ?Z<fqvI<zP9b>E9kuZu!|0JhLy`T77YX7L_%3Js?n3=9R(Ur|=&u*%51t^dSxKmbPf&)gkshJxytVIq(Am;>H~IFefUyjczYYdh`Cdj8E7yk#9dVboppWg8=rX!o7H)K5Ksok<wmihS8Bz4qrtEU8BJ84IGl^Nz%I)dg<d#_$A#H>sKMu2$Ox|+Drf$WvxVNsHKU0c?eUWO_ND?M_KAZuhy23>_`zY%Y!hh8;#E<&1+YpFY5EU-<V`UEreUobQ4&(eLRxgiRSfd=-2p_MHq^AvPToUybN6YG$b!l;_j|l(_+SxVvC?apG=DvzJUqN%j>i#e<uztG<i|`Uz8$s~h7({WVbHn1U?PGLv`&qp16L=Xn7i}S4J9@^-X90%4NF-Y)uv}G=CxKl+o9A9kxmT7JT%~hri{9+tfcKwh>1}b+lL-HxF(~8wS~}0q3{bSu(B3mdh`Z@Y<{BoUT(ma|qKqO8U%>D<FOn7Vphg>Q$tuY|wk*^VFc4EzY3))pA2BV^i6FYIDMZ%AbqJRHUGSTbM{@?cyY>#_RoYxr<(Se?*e?|`EXs}g^Vt`){WC|XbHOq|Oh5;FW0^RmuRtYcS;?i-G^ENKP6JcnMs77}`!FuUYs>>WI6TXiZ{Fs@P@ohq<z4eCHE@L5fm$M$B=iRDac8&}=f;f=UIJ>I!wd?QKuUysWz4II-F5=u69cA-8|8j7JqdMG3N_dSq6TIg`Wv1ea!OE6)NQHk8FkfHdJz0&FrJ}uR}+-PQuyaF!A0r4lj3C+l(y+%y6QV(ku`@RQUK>6(saA>-tJ!L0z)Bvyzw>j1rXrekF`C?AkwRR;?vP~=NpP4T5T)DUXRuO41cL&nRTr7*x9lFT$m8f&WEHI;XK0+J2P*c$o`GVUY|^43(krpJt{A2PkL(c`b@qmuM2pBZ(K=R5vjH@lQv^0<V3#A`vIk^J72kCE4vzWHH$3)d}*qCk~fY{l0sz~X+Fx98tK(p2ZdTvGCF&X!4yghd$myR^Q8<W!2XDU{16a%ABP~_8NlJx&Qnr^esK-pY6+_+RWE-gmumunYRf>SwXBNDR8`ffw+t--to{bDT>2saQSzgrAmSq_yMjcByq^qmP<fhzphr>84c`Gj26d!=|3v8P@~}2A<cPDwIo%<MNY?(u2)kGL3N^PCpo*n%qLo^82FZS8Gw6Wvee7EypKc0gV{2ctV*Lw~QMFj5F6g<R6e8!nV0@w`{~g*ZT+F(rD!1Hv(scTSPmce+i+7jiC}L0cp<)NDX-NUnDB(ssU_D1K$V@~9Ar7elry}M|uUSyO06xQY{9}B73b6=4UDz?pXE(opO&JvCa{^8+DNclg20=^yirA&Uh9vNs0Mh=E8*_3oHs#L##L(gBqtSo#4@5Q~dKnk=*~hz5N;U(`JU}Fr%UtfA$EJXb-O_;|{sP&=3iq>4dB=Pa`7y1{`mbY37P{tOkSy8vuQN3ixBhYXHNnrN4e9@Lu$qOj{PR>xa#W90&-sUyYtzaW(&2Z|wX9);5Ly_aUgaWu6~$|~r4=UVl|jT$4it&0{VXkAY<B@tS&1>8c=A1A`0bHlydtTW>%(0IC%DyB0mc19y?XT3iu_yaJKVKC2vV*0-zFu%sSkdQ^%8RVtL@(Gn4+=1_U{tTi8$K8E9{saIt?RiF2;hCY$l6=u^xU7TKP*i;u^0wJp+@a{g@TN;IBhX0&0r|M{rlDq{p(2FXh{I{Z>C^e1W7IV0=UX#8lXhAtH4>hfBpVuS*lDt@7Pu1X|HF`sKX9YP|fx=uH0ZFwjt1cLJ3S^~=$-zrbPGlX={J+4mHNfG<_UBDV8pp_Akn17{#)-yj(c!J8KhY}CH}To%55Iy5@~lN-6`a}=YlVF2$}=VA(;%om3y(yp0NcS-us@EhYBP7VPe0_dusD}urS)2tjKCwgo8KS$d##t5&+KG{1rL01t_-dpP%MFKE0_yCd=w21_CYf``xDjN(M0oqrv5GcTw%>#%5a6?bVxL14UrGfw@jtRpXLuE-R(+cTy4hwD-MN#ay4nhC{4FT~0T;~y7Gz-%m9T~nhdq8<Zz*q>Ktn|`JK)<evQ*kylHjSLC)7B@@gYZF%RLU>lqQT0=gH^SaY0cJgd}5ZI>`_ls%=2Q(>REQD{OcV1)NNMrwb@h7mPzR~b7?EaR#t1Rlr_V%+PiTumRCxNU(Wf`H%^^S-?9I_Pv18Kiir++C@pe%oyA#jVGX7!xNLNS%_Y)Q`ISbhj12~mQzRlNq~fNHTCo%wgVJ%}YikLeqxZN1MxwGAzV$x#Ov)=gCpc^{NGNP*7+mFZ@+5C4Xc&|a?%+E;KA(EpgWo&ta=Cc6PZRmlq0$L*ZUaHoWel{14F!ZyL#S!bw(D0FjhDW4`S94|djzQx)sfg<Je$r6{(rmm4j2k9krY9yRC*(_fEx{FfkL@8t?3cctLFRD`5VPW(VGpHHF+~d^V_!ytfIoYDkv(vVJbv{S(i+qo&W&lDb5z^7V_z1GI>g+j%8W6$oX6!8^?2bY@E)*`*=F3Q-5esruN7stQ~Wcs24g%hOR_P5W{lfFf5FBI-O1#qX$kFNHLJRb?S(x6e@bQg@sJNK&nG^CY=XDPO95dsNPa36w0Kl@@TV3X*8(Lqg0PjJu>M4HfZ`_mWk{}7D_7RxnQSjE_0mqu-Rxdnc#z!z^>O{AC7ylKe|DUYVTkj0BAKQFu)0bE(4Y6Sn%?ri<Y@)B^>|b^&}W=W1RU>vyeQL?!1a)nf-jv@SN{nRh+@o>Q%H(W1urOyq;5Wgi~hIWn-7tuSCooC}$qKJA_M#ACLN`WW=%=)~^Vrd}K|tdAYZ>U>YdZvE%`4RnD>qvh>tk8m~!X#ZcB;AqllIE3gV`Ey<kpisqDPpF|?rpY5D;99Kz5asT8V$30fbyc#bFB?I|M?nIjla3x4-(-h5r>L7~emwkcGBqSUcyYIhDDwcEJ8&CAg`Po~V(L3EM?zT>w;p^42i3WqdXi!o&sQ-^$R=<E<v0K)KT0A5EO6EuD^$xj5O|d*@wi=;QY@yMgbkdOPD2#B3IJAYyWD+J*aeQX<E9X}X-Ur*f2=?hG(x1gE6}4z}{RM;>sU?scn*~~=Uo+pBfTRESzvqoVPE6yi)@k)Sv&=8dDyUpuwm>EeGZHkkB$EXpmeq4Xsgxfql`N%98h|6G(aTg~v9m@UtP?<^m$T<XMB=X8kr0{KVPV#*sEq^O5pze2u8l?$x;`Q7lRMND@+3b`wTX{iAg0Aod=*KB1Yqm-NH|1>+!vhf@`zLoRL+?zltz*AU0SxxQvuT$4r&__7}%Z4!ajv*J&BBIBfL0N{>Aj^-$t32<2pMz$z0CB7mRGEgjb8L5)cp&000v)02m;X$0PD+EEo*3(BcC`qREd(jfBVo)o@gbj58#JGlm)B2mvz#GB6m804IxQs+0ElALF9Eyj^wrkZRes?okn0uTn>Cp;q~P0pfTs74lIzxlS=9e~|$d&YccKqT;1&Gs1f&1dDCjydRH`bgjzsDzw3I85I(5&ys}m6Cs#1Q%rS8;S6`j2%*-6(8OFl5{vX9H=+eQ4@D@SCwezbZOjC#EG3>34)(^PO|58?jg*MeGJOkmo(w=DJhe6pV$vcO01|#|bnvmcD;5l!;xRvzM;5G>EQD1GU>0ZjWc~muG64H#<G&P|FJ!3r@blU1tEe)Z!@=5$_(6*Sa;^<AL7Nv#@}te^RR1!F3vK`W?0Jc{T;Q&!5upID0#HE0#pKGRD7N^owFX1|N&d_#flLY*ntTfTvO+YLX$e)P^pAly+om=;*&)Q1J7va-YSTyv^~97YUY3=J>k%?;tStITf`Ibh3XSo;M4lO)H(5w))sl<@?y^XZTkMG-7fc}jX)}fo@mYtFV2E!LQ?AC|fKRHa$?(BrBr^57yZmHFZJ<lL2g!OCX$MOaV!Nb4q?rL4s^J$KnCxcJF$zAk_|u3A|CBj}U#GogRYr#;f13Oe0gO&hDz{5xSf#~CWMZ($V}3;h-Rkdtnlvpg3=v#o0)Rgv&h;4x008J;6j4Ee^l{v2YO60_pMq+-3|tEzgik(MoA*;9E?11~8-?qxyP7L#QM$0iDp&T7iQQ`)5nJH?jv3M`R+Uu)BJXg|Q_)I<ZN$$!UMSpjFEk{xcnU(IY%tusFcjrJIP=g2&BDAAA*<<&vXBr*zLl3Ps<C9p-G<2i%ndlGoNmCk%E$9WNMo!eZ@2=@$&2@cE-Tcw&~QLVl6p|R2fw*f;@r$vM2N9-fFmh>Qy0{c2X&CK<1P;oxi&qh$)$P}*pbl3PNeKgU;US(c#9cA#LwfXgkJ&3HR8)1GM7C9X>4WNCP@Gu()#KIflZ-ojcTMrX<;iwoI$v@(g%Qt{uKso-qSdK1!4*lZ)?f|CalCXx9m5MF|Qx6O;L7$_EUWRwsru@zz8;rCz43<a3%?CpgCR{X(noOh;qpK!SQZqzKSw6Mk516^Oo>5^9C$M3<DtnJ?DI*pIBbXuIBE`o=l=7NZH*QB{elO8`3(np}5QTYA+PnaR5Gr+j=5nbx*D1ah8DwAF3`ip50>5=J8JBWC3-?;|+Hg3qJ3x<HTETv~}gbvh+x{uV+FNQ3>xKrvd$Er5`(Ccvr@c0L$23>JpXjP1goPi7IH!PkuGu)2gXZOFc906^FV#2ZR;mMp(xh1s}UiArK2k&*QWfD~jtt;&AjX(<Zq83ALxb<*Np&#F<EZf_8(IxdSTy1Viyl-Gs>g5=rJL+gJ$QGQ}x<#BEukJd%K=?u22&5PDK|<=F_LJITjs1nsoKuB3Y9MN0VTe_t$STq)5Dnn!@39h5F8hmvW@+8wjWV+KChmev<R|IUk%Udkip3~b;kSO$KxWJTumVth{e#JT_?3#0(7&$6?w*So`g69w0q_fL0Ukh!K|bYle1k_e5}iucu^8IA-fqacb<1RoKt5qHpSXWUTObP{?A1y|R&LZ|qHWk#f?>1`ih*gXy`E+dq#^E$K|U5?NjtK@?|Yp>uuW7q|s$YQdICgI3LXGIXxjb>t-btw*rcujLuXQy`)V<AZZ8Hex0QAfE*iM<CdnQ}@hN!N+R2Cp9+_0$f8SzXEC+C)&u%tf^3qc&<3wdC^sd5EQ>YI%1T6XMB*fUs})XYSd|m8?OGY;e{vvn#95&CkUo4K{D8S>)-*e~M_!Sqq(+B3K><F?2G4>)YJ~<s%>Z@d97ijKs06jl+V$&m9VTRVQ&&bhN27u9i=QwL@hsZ5b8%69&!wpnmOIWjh>T)cK)8t?cL4*Hq_E02AtFvVor6R6}>{%}FnfW1|TLR!F_QB3`oqoRGrWiH|RzErXA%9)XEw-(>O^S3xp3)or|jkp`=VmodUrkAW@Q=mgn?HWpM(5&QrBhIj_58p&yY)eWHl0}{yYj5J%S4#057<UyFo;~TYjylZ0(wDjw}x};`wa9I@{N<hv0odU{;SeJw!KiHtG?4qX^Ybt%acU0_xIUxLJQW0BBzo_%1zMmx4sSRJiaAZI=lo2GEv_RNpG@o>ncr*p?cGB6rP9p#@3P$>#9>XLPF_A`iE6gFGrXg3Z$VBBp7YZ^*aU~S7x7Nq{g}1YAS_B^eC|$lsB#8dnQSU2ceo@^oxX+d>=ex31t>~yx4I#99z{j2<{BlhPMP{Ub!o?zTiQYjZjA%nW8^N#kQ(IaYjS#z!u(&sg?4?HGRM?fQ-(XF?JaFu7QeZ|H{P{CP^;?*(^P)n_dp{(4`6cQyrX;i2|M~CgHZ58qmGVk;omRL>Hc#I@hb)|6hVi!n**!8p^XfM6zq!I#EbT7p1~aM$JR+&rEXRfG7Q<;60vL)Z=G9*kN&hp0U(Omk83B5K&0Vjd|Hz1LvVmf5IdiMkg8s>cj{Lqt97O8^k~`wxbiM{rj?gpLtBkUQC1^wiFGScY<*K$W)|qZQ^AGZ7LTj3_n|OjP)wXHu9kfu97wdY7eyHq`W~({;y@j2rp0ooKX$?@U17L-4i3j9Jy8KeioD7{nv7KiW1z;+fTMCZUy}Aa_<Y}Wm6oJ@57c4*SyuvVdCr6Xfa;@Z<w8XZ=T|HpdW@dg$7@-&qh?JBx@@be1C9jC(0JumED{Rs%IZc?RNy{Ng&Oj!y4!1w|J`o`bIt-+hUXT^OS@)(iyIf+(A`Zcuq^N=4pqj`35vH_la6aXDQzJkt%*-%yE|{u^;KKwxW_l_$r|w00xSieJ(`B?<Uc?A53(?q^?$nWlK!zlh4kyBYX>tLz$|HRt9$+yM<TD`b$|y!20fv6MHlFCYnsvK)?SDtozHB%uq`O?Hv9SS|mCdxDH;YM0q}CEC3`}mKrR1+L!lJIraD7Ph*F-={5~;oexpchf@a}jd@WbMiET7ce5s5=^g(-n!{$cKid;9BfvDyApxv)$upWBLy9f86`B+d&_jHE<iEtqhI^K@bm97*N@mk4=koQZq@MUvjME#Kz0mw_~NgeWW8NnPeS`=utEm_rQ>-s=t*r~H6TH$sfvs6yim90{%2zwZHXYg?^{_dH!=?WqPxBS8fWbo(BmTT4#HA%WH5D(EH#;EkLRNZJ^oO(eHU6BBuBTLV|1L)0AP0Wl|q=?~y;%!b43JhL!QK(Gn&0i+71)N;HJrs>><X@AUGO_5&5&4#w;$MM&PO!FB5E`+)8kk>m7|9Zx83MZ3ALgOn;&s^*hW^xOpc?P9$6<8l`$zu6KHg^R&2s*Y^<cAD4iwdNq98=_#S_d)KQFKu`8?6vWmItj$F*=U7`zZ5MVMn9~N+|Es1-}w|&MQ0Sm6<cYl7bB@6Yja!Uib!r>NYnH{6RtI$esYMTZtqUW3JpX#c?OgRs#zf<xSlKGaYDPwZl~UElnyc&`j^$Pox$A_7;+>;X%N2cZFa$^i~9>&^h%WaKBq%S))!r0O_!Ro{0V#&_RyzgZT$?+nFVBC+U)O&C{48ihryVF4%+UjNrTh`8p!}k?rIFN6vFTr7%$kFwLy0gQ4KsUhtu|j({pdw(7>#+?Elu)PT|fd17jhn8&n;CBaXymJ4Ua9s!QJ5&CPk2|-9S;wLKPx?VP16Z7vHde&kn9?DrcfsvINZ*jC>U5Le?#~@Jh)NM#Vg<7h*Uc}czX>PcCbT4ae5n$irkN*DbJgq-!08}J(@5qtoGuPS(^Qq3y^B&=7RK&d6vqXRv8T4paORQI5>X(12<}{dp^S~^kC2x(E=)&c-cfxa$Hi&pA%jhsc1uIpF_6e3LGZ{s}KoL1E)F)}7p-tfKQ-Zq-LGPZj^O>TqC`EJ=k%=3nM!g`^1hXg|<8OJ_bp&wSlk*YeTxt>!XzP^N<rODT4n|&uXgHZ*ceZ?!@Wlq+f2Kj~f5}JHdF!sdJm`=&^?^3TAyB`sK577*gihBLn2bTM?7coWk<^o<wJ)%puBHxJz=J<d_~|aQb~|SFT;U%XmS#SxcU9p+@MPeMkt{ou4sH<JhR#mpP>5x|O*#YDI%R+iq<i8&FgMx$)tEjF(pZ;KoGxk#DWV+F3r=^a5}OYT3_g(OKjjW4LmDv2%eXFJJ~7n^483^@5D$1_NK(b5f@Kk&6y>rEg2HL2eEbeGF#8KdOivLN(6Kx*+9h;>+QW(y2P*%jGIS_bRTVPq`w6M7!eK$2UG)rWT=j^6wPk<*19dXCI58(_X?k;Lv0<F78$v}^@d%&ObGUU-LnklFYE;Jkz!7MD05XD344_L83srOlgHmV_=U!1;Wog@RN=)+SXMW<jgeCj6Gec2b(-qF`yH(x^2JTcGG8s2GuD}#MrnE$2Z&X=ckFdaAT`*FL8z?B8KdlH!QaD-DLr%p}fZxc1Iig#w1vbNP-mauJcx~@DEE-v)8kd8p66H5$Dm9!pR@&OHol6SG5TQZ?8if?~V<)(a&-#@yC$iZa0;#kG0s94zyB(ucgSgZM4u<7W#peUIBy16W{$6%A)v<*cQ3#`D#X_bjQ%GVC)j|;=MT#<Yv-!56Dj=cnv&Han+=TA4iX4a?bEd5_^N+w}ClDYX1ZWX%I@7xi^Sdk4Pd0JQ$AGOh#~^tT<nER`f#CiZU|b0T#$*Q@ZWXephf^vv9cmQ0Baj;9$a1{rn1!h_8`J2v2=3(Zk|nbhsotX`^;)SH|DTRVH-v|D!LAUstg97gH^zGb%_1>&|AJD&SZanDW>k|!?&vz$3#zQ=p(y39gy<t%ps3@dJLy>zULk)qV+qwd&>c3Q_%J<P%QQpdj@g)4M#+MkMV`=sh)bA#@8`K|3^Btnm(wupVFr98!BTXbs1Vtb7}Na&JGF@ZSRO{z;s!WSMlpsLpu>@a;#sL4;0QVIgFCk+VeoG|<!;51Ni;=U>v2c!^M8l-MJm9F&O}oPo4bF}l9yX&#n;gJT_cKm+^fYdBH*ReZPqMD!*$C8;R<i$`)sD$G_-XjBE}9Cw29r=z_Toi_E3R5mBzM_Q)D-D)6ah_urI=U;@l3=g`hZiEKwZwo8k!I4=+yd3(VYX9^yzIxe(_Ljk$FkLqjv8RpTQV(o&RfRb=+34rBOB6(+$6UXU<`r4i9BJu**@Zy*(G^*$CSphlf4h2tRnSKugq@hY6%qo5K0*D4qB$O~L8BIG>w5&(9=zaBfl+kl*x{(_6EMALa2eHGieQ%V15gd1LJ+fiTCoQ{&)3P@s9jo*L&UIdYFhEU>Gc%X<!OLQZ2>^5(fqJYQs9SpQJtnd@_8Xg$1t0cJv5r8b~GPQ?cBamJoOVj0~(%ct(t$@F!!5JO;r0jaogOLOKF-;l^SKI=Pl;fm4I3GL+CrGHYmGYBBJ2elG9RxJKL^L@3^F6gyn(IY)o!9M}RJ*`k^0!;I{TW9cTd=JtH87WXLUtn2IjM_Rc`dtR#B~}29u!}VDZ4Mtp@)g95%~X)_QbvxzB6JgC#^FgquTN6iez3PuCt>k<04hFnK0giu^=FELcvgR&WctdF9T?4o4Y1JRIwQGb43960(9C&D&8z^JS73ASZz63ra1xIm7t9exVpEw9>Q|{_oInqEOZJ5hb=>V=KT-edpAcE)50i8L!O%YHx~Ri=X5G_an7cCbBl}4hAtKTM&$;sO%bDoj@x}gqd%2EZuGV<Yj#p;p!=c@H{*Y)WSt2^C*X9j{z+_cI=V#a+fCPxC5sirpw=0kog#_OI_S4a#h^|095y+1BCvFT-U_kRe5m?MKDs3hg91^hz$q3qCANPbZC%tngt}vnr-G{yV??ey*n%Op-Z%}3C>H7!P@Ddp{KpkfbPPe<Aabjr)4FEUF?WRKRwFW+d5LfZJY5Q?qUA>2P)w*(*7cXrPa>OL9_FG_iPg=1TJ3*UJ2oCzd{aItE?7I2>*+@ba4>VzfCgUV<5|21{(($f3Dsp=8!xXJ=wL%mT|HuCQ>=U#9u_98&x3-re2#ZI1UFQkaB~+mF1Eh$+eG!vouE<!g08DNgXrM>13!cm^z<|mV%bHblTMNGEvye+A(<JV;L?I=c$5w^KMlN|46gp7fEJq9g!kC*l2`}m^OwpFTf90C*<9xCAVH0wtNfiZIfPilWkdej?XGHKq0)6h@gbp50t@l&coL5J^rpl2!171=G4pW4A3HUS`xF0?1q3<=DiyE%r<f=l!wpF`G9?MW1&C&ie_q3EjrZ;VfKEQySnlw%M)j7V)JviiT1+P+oGs&@Jwc`mr{?YJ;jjP7ASE?Q2I<XK(DF0RB@su#)bV{uqK6kMZk-qH_~7e-iJ=nP;U0<+Y9Y};IDjxY)e+M!mA5l(k>^LX`cdF^{oyweuWnol+bLg(!+CYvm(1Q%N-6^8fQ(pgCF=UcQx^k9Rw<?KjjRO=-6v;7?7y&<z>#?ukr@y*?6X0x#0Pruep&NV(a0r?3S9k<Q=(*%-FJUmyE*5P&FmE%e<@>rm=eJOY*C3V<}5Ir)P-_-%H*4Lx1h2(GGD^xyFz$0!k+CbCIp>Hy<*S`-1SuJN!#9tr4Ew>VNQe#)arEL8g+I85Ln9nw$KbIPl*#cQP8Y>dm^X<A!K*q!+$c@C#h|iFNDzZo`o{|?KQjU(C1|;hL8qq@z_CgoSGgdy2?o~g5i^LGX`a>Bd}*GoOMPpngmD>Bq%nP2wfy5xiUY(E+Gf$IVK`UY1-6C@lleHoyJsq@PJhggi&*F9_fP#gYFu=SE;_!wV64{?}BeZovdYNxaUnlpx6$evM!2QD9WLtfbm6C$RPp-1xu!J6)FjlBQC@zH{A5r^J~_25rZ~&W*fj05T)A*KzE*NFT4~{ES^sW#pY=N@DZ~KuJ0@Rd>vnfVkoB02jU3NKbKWson2luQA(<a5<YT0w~5xkm@gppLJmT?tkoR7k!DA@lcSyeaK)9muh#R1nUz)o#zVJcjLlyy0E|-RYosh>MitSjv@rDOAq}aih5^)1Z&CM82PE)Mv*jV|I%f=0Mx38n&;}PM6(D#=dfPyl^6nX2!H{3h>{+5|n5n}ZDK6W>Lw7EQocDmaokMHtea77^GtBd`krG$gP$_(|cvz(llMs(pu67ry#EC@wk;3R6C-B1xGfa<a5PYrX=YdR}uMlN_cIGhJp@_)iIbH44t$O&2gJVr+9rXb|(iU(l8E(ETda_>jkGtk-ka4_cJxdwwwt}%;-7XFCKhVb1CosUnix#+g`RkKJp95Roc=PG0e`9w(O*BJcO$f&#I}WT8=X(F3{>5#}%bHMSKFo&zj{8&!k=I|5!upXtUb6<csFPJ;)QMeD&Nrv^>4Ouy4S^kDHtp20n^Z^_p1n{aTx71K`g?)L+#&)Ny6MsPj~Z^xiph(Jh)*$0(^wn5A~oz1D?ucOuQ=!LL-L17QUHqU_1i2ntQ+6|26|M{VN<gcWBSep83Oqo&<FD%50M`98|%tnFdTNdstEcm7&jY`-R%rHM$I{j{*IOXlL^A%c(x3xu207?bLCq%1FUF|KlEXO0;?UB(zcWj*&-(ID^<-JVrd_ieTpse=STSB1{@`9Fn(dR<B~<pt{jMqwx1_!$-BVUqcM*H@-0Jdos9Vup`>t!<xUWEq)}IvYy>?jo}YAT;XgGmON>?%2yZsT4-H9@MI1x(gOl^-FgcgmWF4p0n?%^Z@O|WnUF_qPD47OAL-Z}~2w5Clurq5#yDvN-VL65E(adFlQ?V<sqes8(@?39Q#3<$(C{vb6XHONLIf2oey4q)SvfE<hAL-5@b$B7)T&ZF1aj=o}R7n8XQ~2rn?~#=O;OM+ZB{7(~#bKkiA_PDlJKc{Y(%AQqLq?+r<LwMu=9r-A$CwP-P4KGp@4KLMhzJVi2tbYOBpDkedJGP7O;;_|E6L9nM=>!?6^i6QQv%ax@N0*XK%Fa^m)+pb^6&u)(0tf2pU7kF-x6<;`#^c;Su=qBcb7{ms&m%JfOL-mf6A;mAqy16Sf(QE1GiSl!oJSc)YWK{y38GJ+K5tfKg<NZ7JtBwS|)Mdukh!K+1AH0XRm4H<x~hbrV+q$Zg1pb_YOdw_L~RzRBL&+%fC=^yT{@ct;QfEcZ;n|wIs=|@Gl76mL?XlzKBmVSPfBbkL2>~OZrfWr)XI7E0#JMwN1r?BY3pZ=(RIjkk<jHds57DkYf*Ux1$8fVfN~t+6`3OA~x&1F5JN`Lu)5WG(K>01NDe`>;nd#6G|bRacDxN!_$~IhAg*qidn+#hZZm2<(n~VDs7z8u*)Z>|1#u*)ks+Y?Dzp&6pPSGkks%J{T{FkVYh`>jKnH?`6|i6uw$mk0egXt|Ej>A%|=r!?5pqZp1!9i(lH5rSG!}3xOo@1u$gBA!L<-~iSSsz)4J&diS=wI%)SbwtP*2ts?0qc9m7hUcg0%zh{vD%X9>mJ`3g_gZ(2`^1WqKnlqvvD*Rg((wb`8|_OOeYlP|yvG$Q<j-Cl%0j5ri8#)5X#dI;<r5?OYFc!h*vYZ(7#6t^*{NH21sQ6qb03~d1U-q_?6(&n_e6tVf5dU6_B4HB%CXZq&mCo0<PFUt0@JRZE>RQ_?JmNp<Ipn%Wf2|4q%I`(Dm@->lw%vlKWcP3jwFvvwE7w{S2njR!HB9<*!9$V6sCrL0Qo07vzlSHPq!FhU~j|OFrZu27WQah2I=5+<)29oLr^pRfC-3#)IZ{l;?eG)stC~8C|zfiGkGBc$XO{v%=yb`ynW-QSWmF_$!fx7`|cxFNgn2nCWaeBA3|8|lx_Q#Dk1_-`=OGj$uHz*aYv^j^ln>XAsR4}a#VvV#^s4jL!cyn(%PTN?Vp*l8*!4@jn@L)i-^NUj1aa}8<*HBX;)7KPU+T7x5d1va4wngf351dhr^Y-E>FLj4?7M9x3Yu4Eav7O=G3_wVqg<*c7*h(~!-?cnuY_nEhunAr*k2KCVVO5sqP>Q)BJ}?T7c}+nIP2gfxkZg)F5PN6cR5ap{rSpEpsdAAV0c7w}`Q&e1ZgjmiI`NI8Yuc;<6!_wQyxyq965a6$1weExq|{u)O!_z+8^9sum92~P7KwqZJuZlIH|dG6o9w>!+YIF?ITPVk=rENhI%zy5?|fTQ^&3KxHSrPdzW?)V2z+OJA~0$Yc0)QteVOgrH@q-0n=Z(X-h{dfm+KXeJjEu6JjXCwEVm!7%Te7g0el0?-g22<=!ZDjGPZIAeE^T&2$bXO82Wt`Brf=TV>AIP{2YY%9zcnyy}zF@^R74ap+;^-%C2hiU|EFp?~90x>BhkmJS7=>RGJpSHV-B7ANx1y{8{n^e^y3hNy>}}m77mlT>*=vDpN2c`_^o5xT491skpGw4T7u{FzeO~)dpMu#+th|h3fy5hm|A^EnDIFMH^}hGA%Ny^T`KWA`O3J48X2x3jZ`85w|<#aIJ1j0JvsIJek4=8=$!gD3oBMAyN+9z^mOKnK}pu*+6R3u#fGXk8Ob5ifl8mV#=_w(B|p();7{C6018&%0(m}cF@)Hf+43vAw3Kdd}kuwiL6=}Tl?^lq!Rm8$1M0-wU3n1z;^Z&)4;j|n;7}c#`gkr6)yir1^Jo;Bjs_cZt+ZN#)Q6W`8h#`>w#{yAbnubW6auild5}xs??IoXu-;*%{tfubE#Rko&=W#ka6>Bg3~lId~TMU#7wXy;d6qvt0l#ikO0P^sBNY3Sk6zDnU_Bhr`Z|o0T1B-mgz<x4yvhp-z!^p20=#&e=~GMshJva3HGdPnrhYSW0TPYoRtrT3|ON~MDwXPR)${gj!=-BKR@vFM#+TF;c-E-uo>D_&({kmljNGqslGr)(C&=Hw2MB{(t_K9KwNEqKt?!8aYsVIi-TBz{bz>ycSHPG$a3_sp!g=ikBJUV9Oc7x$h8e&*w(L3F^fYc+Zm-<|4lInLg!>kHu{Td=2o{lW?JJgKrJ!kZ~gC>4a$%vH}5eoo4V@t6jcV}FZ}aA`Y`uZ%q%^}xk*L(52}n~$E9mI0zieZSv#arePVaYRq_qUjfKng+8`vMU?l`L0(=@{kZyLu_<h_~V8!q3FY{|9R9x*Ukk@^{6<yP5o9<l;TJGEQQs8E=tVIQgR+8krUJmXKCi?JKu6BIi?6oN#iQGfz0*X>@lpq{D2UBikkB9C{k-^}#E}OwVjq)nW$&7#@F9MW`1Zt_NNJSuNMCt$x01V(k2@;@O8hJqi6k#KPOv#SnA^@|{CnISh5$d3NMxUPR!Hj8uI-cS&nPieFrARAx+FPDFpn(9Ey21n+1hxdW1P}Z3{bSs^kN2(hbqOIuop7g~3HTtx#+ow|hTyjB-coc`8{8puug=WgS(VD{Q2(9t*SipEwyX2Dko}ikKmYahb`GC|Ock_|7@x~IS6<8RckHkG-~U@@h3;|NUw+niw_Mv_opkH=wLjj2-QLs1PnlNwX?c&hxOT7p8oqUn?0>Bq8-)*@A3A@OZVz@_ZRc&5w|CkNqkqUUcKPx!>psX(DP=ZYDClfr`g9pG=hj7{9OWKAa5&kyxo;l>1`O_AH;2ov?3x?9Ymws>wU`0lw+5d!Mqwf@mbLHNIplxt&XDzCFYIRD_uf->hfUe}Gi3PS@-Ey=>{RvDwbc&$wZ3-!+Pcf@yV;MeQWCJ&P8b;M?f)P{_t&;p+pX(}Mxwae<lI)ZHR9>nxli4%vW^kBLf!}p9eYn5QwB2cB`0bw&|5cUPTMl4``EFHeVNn;_)M$qGrfrB<@<CW4`!XRZrrwcv$@K@tNM?rplTx5ZV|)U+RB=%(!h%&zsp+LGNT@ZGr?fTej~O|pM#~V{vKp**PD$yY-Ltm*tDIeYh6ued+wX-mSH+=ZMmI&DTJ@jL3Q{1THRY-Z|s^gKUYCt$n<+*hI0+={aznF$g8aDk3DtQ+*F2!tu0e!$*Rqy{?vxA4b|@TxYFkKutocp6dhtpmk$J)<#wmMLRE51F018=mQoujKYCn{2mjRhx-$E6$P|VNV-VhLb^dMc>-fRub;~I;h77*1x-x&i^26@t-gNzA=$fMh4)SBT>tn~1S^Dd*<Indr+;>7AXbqCBxgBft$MkpcyZ=uITl5^FhObWxm#uYe-`%zCeeWCu*I0y$X!tSg9BV(-+|*|olOiP!??Q^!c*zMi)4wwcK1ODBGfbAggR9-JvG>w<tPQ8mWwDVK1ZYqJx5Y0<3xCMEmb;~6`l`mZ-NZ&}<7V3%o5sXOGhSvFwU>L$Ro+iYE8jxK&a*4mx{<KCh-O;Qu~gMv%}o7y@h&L}RS+|j6cZ|F3maKMt{4|&c{&nH5>t4Ho|I5n9N3b@C=}!Jux<{;7+F|SqXLtai3hGtE3N;v4Rf0|iyO%8YNW}dcfGsc2j4Pn=(<{&P?qk({`R<8`Qb|Bg73X!6-<sLCJf9lsW7GYDH8^+J#^^QRbHi4G7}fsOsgDO=aqrx>Rn#Xw;Sqf`1~0Bz26g3z;1o~*p-(n3;!QQ`nq+Gnyl|`2CKxyJ=c_9b#=kEtje~g&5VdB@!Q-&6PuqhXkcJaS62AocZHdK8x*!OG<d1dh|tK#S`ZA&0<jxgu1u+A3#HfHF$P9O#F&`Kid;a-Xtk7LWLYnj+gWC0_O-@i+A5W(jg8j`;$dMCQkWo7AMJtAqs0z3A#J7>!8XxG3Pq3%C8UzMEFf9pCzMhsPDF?(5hVpIQAb>Eol~gq^c~x^ElnUeHp?b5>9fI16mVOu*ug9@LOd`EI2^Z+RZV?cIow*?XnkAVZUbfdk1=MUY<=(IgOS{x{(5s8eg8dBI<pCuhXRY@Xc%A<ny7;lJq;64)E+Hb(A~>^7kbD3TDRuvGyB75x6hGb)(UBJ?Oo4I4)*VmIWyR0cHE5>7DOu{kj{g{;rIiByR`<L9g+<AT?6xEDZ7wC8g9S-hU7kP@NADk=WzjX>HzZp&X5SWvDMs!D=Q)6fCWasPas29ESpS5EX#vL1``!ngT=v^P+@tH!6qUe#0MZuwcw(onJ}R-naF4^7zR3>&^rbCzlu{=p|}dSHl?|DkDI|gbsJ)K?cRAZnN+fY+rfWlc!r0RsFP{HN<}NviBdu;C>2?vWkp;d7~ru&7mk!V5toFpXfzrK2AJ@fAXOZPT-mZM$ODooAtfeQmj#W5OQaK6U{IjJEXV>LOQ~ELF$o2U6eTpKqUf=d=b=0k^-Zm2_%smeB&&O!Kd8)%TF^T~;+HKfUWVoVhq;06S1H#SmPsQUU3r5r;YD04Ngy5?@Q5U$(2^9xv7}WBB1%!B+R!iwCSl2l<vggkDoKLTvf(x!TWw6uiK?jaLIlfN9TtAAAgR&^5}JzvEVzuyaEWwokL}d$x&mRACydBap!K8*5JWGPF+ENTgk~v?Dp}py&W**7IcF%_NY%lbF>&*x(G8hpYM(3>56vDk_68wQOIlj3rvObL$vq=h7!^|H0pmap?juJ+O03mv5>yg=a>8fA1tY}?m@0zee0aSvRBOBq_1V-BG+Pv*p?0dGWrLz9-Ei25R3m~$WT7;&X)w=&goK2&{hm2x%gp^ZorA95`>sIZ(^)Sce9Se*-q~!K?P|8a$`(;Bh=r689DbAx3N9LO1~4N*dV_``C)()>n{)EMs%A8f2!Vk_EtDM5k|+@<u*vOqFFKW4mefq0(tj)%Bf{bljV5ZOgU_x~M8+d^ES;28qJA|ir`7YUQ-1yrT|jlO?nL=c)Kg_RX*^bay`UFl?1H61tp;tVka8rG&>N#v!DJjr5C>A+aD;krtJDLNpdcYeq3B=%2b2gJXjm9L51Lma7<*tWrB1}V<W^0XX*n@bRV`{I8yE~bQ>cwus_D)VpP4g@6zBnZAkbRw4xp%73<QdlTJI9bBocj<LJQSFs{?Nv9muvDvw0bC7b*6vWI7c5i}51H3*}x(vD(TidWx|8QEPfhn&PK|2h+-lYPQj<_9|HxiK;BS90`fy#KoDA`G_$SDWXMvE{uxvSx&i<fSOh}i-_s>9GFBs7)H!Y7tBVeB_U!GBncV_6Ah+|28*X^O35MtyLt7uDYbGN1m{j$Nt1IdH7|rxsQ_njG+q=SUO+Y*rCL$ROpau{xRNrN3d+9qZQfpI)diKIsE7)pWg;&wI3J6O2u+pFs7G9!T#uCtB(r734$k&+!)B_vRl4fC+7>JHeb=aNke}<m`)7XE-P~T|-EaN(0twwpm*|)~ck|QT2P=^EIj4@feyqK7$;{g8806o|{d1=3b~oX2OZWCU=S<#oY+8^98X6QJ^5BHs6Kw`NU$RwJ_RZFA`D^FRa({K5HTX|qO`mNA(vGZe3UqN?Ii@ZhOZ$g!gvhk5%R_OWG=uVIL#0We=s=LH4wvFChi}U(2rIZGiQ3hewIs;4(!;S|zmH1D%RLA&s#c2<2MNMAtvF33(n7a`tm<a4!bsb>KD#u6an2wf8J7ehF1O%Glyj;Jut~bGka2>DODn09v7<>Q*_MhNB1?)HDt^-0epJfUBnMcMB$-1MJv!R*<EhA)3J+1TmV-l8MOGzcB;#kHS|G^-83@lqUKAeO+h*sFO$%%fz*#wgebNV&_{=KpOv~vw+Nx?5S0m*tvNkrNHGzMnm+*Y3hj@q!C?W*pl`$zojMm3<R!rK<hCGO5$%GQ%00#nyKm#%Y34q7r0S^!WMg)Y_dPo*)t%{<kC3UX4NW55Lg<)4RX^<KD!ft#>6lQHWuqJV;8FHw^7)>sfn2{q!G}(`7RUQjZiw-~;I~qJ}S1AF5Mn;VQ8Lhm4a`Umo&t((ihRWE;Sf7DlbIFY*F_FSU+&n~0YM8=9Tx%&w@{7pQN@`K#y%Dn_tMx88Ch<t@m8W{PoY=d;lv-F4#41Bt=yZB}smrATZ8J)O*a-E#p<CwF?N)Exkr|7bja@0HMNvo<r<Sz9ai`TREUGmq*<cGShY(6V-u~x>OF76LH}scjy87pQY0OZK9T~1QbGqi*!hV0;t8IHZ#tkWUY(Uk84SzaqRIA7AUQ?-zF~-Q`sXh`F<%w);G=RNcJrWl_?vrCuTfLFUTCI8)P*C!DMCunl)rVTG%T1rE^^}nkyN|6elT3>tn<m!j!sIHQ{KJt|HO|HhR!<sA!|7zMGijpq;TB9pcrueviY`X)UqG>>PzQT_I293^hkI<4f{V9rD+pjaFd^#W6Qc*J6E>eHH=E6-u?d=jun-0q2@e=0or;f?$t77dYiWohl;IG8Wn?@qGB_S9F)W&gM8s;jbai50q62EH?#HHwV~MJ$^;(M_%L4DJb1XKf9XwSM_0X&+S(c1zmy#swu{<`ht!3+)Q7npF8fJ$HEAf0XrOB~n+mC5P4W+0SA(Nd<+{bj`6Ca%@<oemF%ZQh0u2rV7p#cY$K1oIni=^=I=(Nn$gz4F;>7D=&gbdITJ32B>OM*aJLNE<zq%>BmsW(xsQL^Gvixg47i3}iECY%nmNEQXwWkKN~J|N(vMRH_wlSdCK7SL#kh>w*iK_zywWmQoTr7qh772$fzwN_T%{OwoNKZGSU6B8C63yp+WkyQi|)xb8ZGi7I5=sZS9xE$J<gVf#W{X{j*q^Oot6+aQ0iQ1{6QmfQpTD1^JaicD2k{}WS!q~$mf|70WvDPHzYWi%UNi6YkNlUEcq``n_Q;Q;KK{O8A#0`Y52vudV6RVIWBzi=l<h1qx#Rr7u0)<rKv2-XR1t()6HC?zwq$M^>>g5ty44~7%MK8?~^^z^4TC!OlA=QY8ROMuB5A7ilE7N9hna1RHS%i9~9P^g@5RuN5!eBS?b~jI#9wjf~PY+Itu^bp<F{HLFX<mrnu)7!|7b6uTFPF<@HH=#OqGH#My?fl#g8JCwiGpHY_HWvt9;!ox<fz4kM2rp!k-`HE3x~AUL<BT7$CG7W=E?AcD6MazS|gp1QV`35;m%Y+W>Qttz<`)UC8<WWCMeaAn#M9$s+wq9O-Pzr(CBEaix@F58pMu-2u<W7fWku*;#d<V)*ZqF2I9ohuv~oHl>vhSa5O9e1|FTx+UMeu;NT&DF_{I;C59#<2$ZX}zg?!<sy2qXv7y0aOgwiEXmn^Mn#T;bq>ck2XMIlh-M;qw@7Gp_Zdcp(e@p1vc-y;&tpB^M={~5>ZR>ZauFbE`J#4RCzUw-E=>Ls-nOC|0dF$s3RTn<~Z_99<KWlUCVRPvE@7tWqWw(#Jox|_n$FTK-?eRA6Yr5^w+e_DOng3TG<bVC;=g;*$ck_m=zn?byTh`rQXWjN-bLV^)zFX#9sI1EDaFxH`yK^`0=hyXJ-Tw!BeVcpE>g}3?jvG6CZv1|8+dl6*r`+&C=>5x&ec7M3vNwe7&->P&S5<YF`N95OU-tdx{5j4L`-`~fsQ5&asP~(_J=G`|gk8UGZSSpXj5xHa6k=4ku*JD#CwJln=l{*^x6{_I18Km(L(!o?BY{zA&`=hLBBa1dGiXEp7^7Su2MQWcI#Q(@n<%y>NEV4@$`Bo%xyA?=8Uirzpn(S(V3<@U3|NE*qRCTjV9?-PgYH5>M1%(xKNf#$9w&&BwM;qtX|?te#7J5|iVz4u2NHl>kZt<SIomgdfB~){66miU5{Gq}Rg{oeo#gdM8dOq~Fg&Zp=)rVj7;Rk~#Fi2=3{E5dT$jsbbwfwWydEv@Jct(Llkt`9T0K!~k*L>&6+4<QPyi!|5<1Nu+4+U3UNy41fO%SZR(hgE3T4bSeQccu(u0ZZ-MLUIKy}Qmch9ZL<4FUrO5KzO2A69eGxmmWrMlE^8BsHwW89Rz_SpC7w%(5tIDJS#UGQ>aiv2>FH}-$)mO<$F?XF{}OZR&_op*(yQrY#@D>qWPY>@Kq8D6`e?1VCT=kPJNyO#3rlzUMo4b4=!8P-=7va0|DOu*ZOp#Tm{8hAjK(>b|P2veKi*=B;2b2ImJy*H^m%2W2p&Gg;c%6SoC-fSewIY?pM*BUa&o15?SF;-P&?x{bv%5<BphI0I?jNj{1K)E1IXQY`+k=+RT<=9zY*2~~R3d5#b*U;dpZ!zn|OSyeFflnhnq)%jPCglZ7BS{@6ly!w+mF2!~u1!}`9ja}vW%`ymA)ffZ^U6eDKT5Y_(7L%pN@e>$aufz|l`^65bA%v+SKu>HI67<j|E62k&R)N4We+D4NMV5Q49<_+ImC1<G8Uao%~upE<Q;@$Gga5k&QE5ux2TlXNm82u0000Dvp@hG9F&PfB8fzvhFKWc2P8rYQ_9X{)KD!RsE`nX1|pyc5C8}Oj6e_o08ufrtf0v?Dr}~M{yENSvR-DWNf-W4*?rS*V?}JpN@Jj(qB!*d6YAhJJ8F*)dt>KfMM}3>955n+{UDkB<J&tAA7S=acM6j$E}6><v<f&kPGb;M-{}$=#d0~NndVQGOGP1}_`M0lsz&1D^iGHOw9q4_#$yt*+EgM^=>|`9HV)Vi=@3PGY_YEXb_O@x&t-ZAa8>V!*9xqWad&ZCyJN?HUZF}7iiL6$U8-y|AerImbLQ!e+nwP48Y6jhj{G$Le6D--o#1EQhvQ#OyPIx0Us9CqwPWi@woghGexJxx9GH@icr@<75bdEUv|M-!fn6GFV>-fKw#iI<Xz%KmrUiMG2%A=JG`*RPQ2u(gM)Y?ZyVh&l6_)rJBCja2zd|two;0wx{CEdK@}|SN_ztRfS4IcTTCfyBfP@nSBvlZIoJ1i2ejKulyjHNa8?s3D4xU1&#SJ+F58Kw#MBDhoC3!QB8$I9n5$Mo7Ri;w3=$3DY_J@hcD+>XF!19S?Onf^mA43=FwEIIRU>Sy%w&98St%!mfwhT3g<c!$Or!GwipMyHVeY}}Wz9SYeeRI3j;+VJIy3=Kubq&VbAet%;-T%;wAX2;Ti;~RrUuQ>ni<AL>(+oktK@XD*6w`m_%`1xFwH>MEGTA@+*-Kr)Uf7h1M6O7Lpj97cf*lmN5t@DH>IUw06%K(bwE8e+tp*4y&M5jkd;j2>_L{<69}v4kSbYGba^%fdr)42F;&;XrT(QHpdSj`l<#S*!5olti8hM%W^RWW`eLJ8L7?70CfoQG)%m!WT4G6(*Oh<l1AT)}V>K0KNBV2P1mimWB^7%zRd50-4*VIpVP-LTQY!xEkFVnnzsw%xXITK@1yRjSr&xnYgPMjy@1?h0oQ_nB}nM}=!cq`ivA=Na)7!OgZY)rFq<qh0liPtlo_52RnNvGFTe{S<LYYDV8DFD~n=Fb7Dobo)S0mjv6KhM6CW81$L*jw^laHf2{{ABY@14g_d47=J`{UK3uF0}j0x|Zt!n=a;qyTI~_<q07KbcQ?@o_BLw9plPuP~=nWrT<zx@tsybhJkQnEXGDxc32Rw61C=(J66_W_qK*FSCh;xT4rZpNqifvyIIC^u5mR0CNS1t8(F&0i&%MTCy!2J=wPgqTo#c=jLxSXw4+KbS(+h7v9Y$`sW*cTOtd##fl=^_D7cdEpW4|$`7yuf>d{(Y;_q)paVU?N5Wp;Pe@(Xt$h?YT^AK=4k!4qBW2nw?$6*g$qeeHLmJK0mao&yC9WRMdWebUggk0B4f*ne@4EhqRU2E8yzXkw#$&fv#==ohbq|8VCYazVqhf6}9U$0B#|CWUdc6W2ft@;gc)quc&v<BOh)I0qEaQ#a-n=x#bhJZ}@;GQGB1;%;!P!aTY*3IxgLnTnIw0{>QbPxwq!!d`hfwdbCgJ0hHfGG#QuhT-JBEu<@bujmfVeln(8i*7kSY8{^OmXr1`X7Jd;i884>)$L~Qz}rj3f#77D7G8I<oUxVr~6=G=nlE09ujN|ziSp#%!lIh9~5gw9dTFk(6Gd~0;RGS9>zH~P0ZkDo(9K+uJvU`Rgg#qMkxjKDsLSJ)aX#7kl?w)Z7EP!4aX=-=78;1o#GHA>|8LYYWhe{f4)jOPa+sY8Fnb_Pti!i>t8E1Bs&Yi$`k3hx9CxI{|XHfy?+LApJa<Hr;bo%$&MNQMFqafaZ~YHXeY^=V6mXnDh#ktjWP?s6hf>vk10-5bHFauDA%s-)5?$%qZD>@o2SN>a;ruf$m%J<O1&3OfDY7z;ZZ)T*I>(Jy^eMN8}x>bw4WoRX3DatjFGN2zY(2p$_khm(596GQI`NZJLp0?Y9=+{4?}UU4$uh5#vvNLmq@I8CRU@sFCtFw>iQ2bR90TWH6SWwoWvNOoq4mgecBuzp=Wd=RWU+{6_3Zz0G+ugJg&UUin!}}!I7f9s#&@&3(2756FyzC91igfdt{C(YC1hPbJ0IpZ%arE^CT#=H^r@o#Rt7f`6}2O=RV2Q=2p7Ihp9XH+SwMR0N`g>f^C8#v+E-O)ng|we<M=30l~MUK*QsigZyptgHk)5&Y(?t^u-FUQ?zGfgjLs@pBt)y@>cVwp395X-~=At{E7D!`OjE)*)omXA@lJzWUI901Ae$~;wO5EN*sdS_)8NYP-zb=i^?dk@c95u7amK*dkjW^c>p}RPRW<wgegi3z`NxFW_}<SqSR~(LNrofpmq84Q5WsPOQd`=4=JN3AzM>uY*2n?TIQCM3?!+Rz|mrC6~%j1qJit$A~0DHvLqb1o|U>~B@ac0SjKM`CZ;)+%VM`7??)p0KXelbz|eTjF<pW}5nIX!F~(HxfW^Z;;EaT<1T<!KapIZ^YnP}`c!R+CsOdeMz@MuD;`_f8W+n_)s5H}Cxri(i*pd%&O)xHlEnL49iLsH?oB1k>??@&E@|@zFfXRvYZK*o2LuecRdx(%>4_)Md7Fvm;L|$}QrRPp#bok`WQvt3Kpgg_a$&R2T7A;AexqZPOlhZ_Hnm6Iq1u-j=@uh!SUR$v+g*#j1#jD((Wv(vuE?L35P+)F5+J5W{{$(|e<Tez|yb|AaL9}hSNLyx`35QX-6;FcjHlB^5#`pl^M`2z`D+7{34?WWkLtldunU1CMM~;G}e~1_?b7jtOEt>nPX{4*UNFuoUZ(Oh%0Y`}FC~K0LJh^v$ArM~QgBa2_=J`*rN?9cxlp`e+PQX!WG?fQ9LjC}32#Z3J>uao4{5yowiD#XXz1CRlPu_;-j=v=c<a*46OO5+(jxecmy7##)wlM;&8^V#-i6gKwcA7U~oqcc-#tSPnSIiFV&m2T59{z6Q2&-FXr{C_us#Or!I69!jDGo@czck=rrTRO}JPz(~UP$e~p%AmvOWl+eCZ?NLBWkD%rj8&P7)I`qdYr$%xzWevi-Lv%_-%6w+`tUWDdA#R^DVe81BUEBHq0f3oNsY_0Z7>hD<<}PvU<3(;?7ZDwcx>&jxAiOp?6U-sOIxFCoqx-+>;BGkSKvZ|M}wPIIs$dRErh|4}Xu)(2Qk5#Q)%8#o2~5KbRc7`Evkr<rphm(?;E;jb}~>DKUlq39fmA|F+?R@8|GftR!KmSNlp~F>J>E=Oc=xI0Vno+@+NE(u@F@@wdEJ0|lBI+@tLt>kZ9dKIF&R5>m{!nhp@ojm<=@|Fg9co(=&Fv>;?+hoetGGjM~)z{`fQ=SKq+MspP;WGD<yD9}#EFxo3zeG!3hJrl+V4zvX{2&CZ_%G#A$0UIry%}!IVEF?l_;S2<~%S=GbqhYzTm^!p#&|`TB=IBAW9^){^`N%^%4-8pG6DXtLsiY975k5c?k8IQMRE`EZSOs0q)Y#2Q1{4q_x6GSeQoU=A>!3kVdvY1u0wR>NnG&D#iP?|UKx&75>9|SmU9et}{QVkbF7frgUT_U~aSm$m#%JXz+%MZtGhpjl4e0z%f>_=~lLT*w=^8{IXTd4xq_XA6o7}Re7;?18@i&5meu-w6&EYwGi98LDEA;ggu5KN-F@}K2-wL;6%SVGOb<pOE=l>F7#GBfeI7_>DXu~q+;-2f8VlIcUx|mpy8FbOQ#ww^*A=a7y0}&@Ht>%b`rdBlmo>tYqn(7PfTckc&RN?T8u}r%Ip7y}f%jhj=%V7b}GYEVHy=iBl4|<|7kNj!9bCV=_^H)zLrcF6AX=`xVM5Wg2ysLDK^D(QwZN3f~u__mZcRzuqk165AR}WAKNqM<X1}qD!Naoh$jgObtd|eeVC?Kow>u}6wPLR!sffnxtFo=5WYnFy@%L~2XPjZbw=O-zvPmYpfTER5{OA6$<&9{xAE|jXz;>*r7vj0yQB9yBwO)dG+gK_S}hiq-@1%wzR01(;E(gkH%x~e*O5Y0EDp)D^2$qCc#9d_g&pF~N%*Gk)@qp>8i;gd1L5u-oMk8@8VCWu3%c>3pJ84{OY{fT9+3?!0PA-V+NWgi5@A{Iqk%P@o(jgSTxZX)=&40H+ZT{*)Ye1CnzqE9cmYz1sP>C+LU)tF&6zIj&(m{0BIK!jyI+4WMy7J&&!(5bOQtgu1392kO|RL__0$@ZDl?E-Z{zYCfkzb%*`Rwqrb;0Z+^@ZT}*h|~Rwf6wY2ndqkI%Z)@d3<Q$bMrRaO${ZJOC0DB-p+XziZ+@2w97x(L^4C6tLO%8^rR<rnk0+6ks-M2HT4kC^j2lp;72XLnZY;<`jo_URd;kt531oz{5@b~fl0tjKhtewnG?*>h_was;yz};x`i+|UxwA}hnxcCkbfbn?`%u5cYC}APMXub!f&7p*SQtvEvAsrg1JLr&uPj1o524qF`!H4V!brk^CjlUF;VhV^UHB!328p&BiM{hQu+R><xlUxbpp}4{+5DZT@PHa}W<ZmCx=|@!k3^X7PP`s~M^~+qqR`YM<1`NpY3xh$#kHx=RIr^Se?*RBIYZ;uMvyx|!3=TOd;QD-JybOZ((V@c+eWpy%})#5{5$Gd#scZ(3>Hm;A0V5fw;g(xmhnW{Y0p8{+kFW6q~HH2Tn>?XYa$l{p)8^LiyQ#!Jwf<TwPUvD@g9Csf|o*3g|l9eGRa2T#nL1#CmcaCd0k8x=zsvx76JsTu_$lVX0YypF`DqfJ7(8hC2mQDXlp_zAs2aGb#=z~Vvz&nS=-A?i07PyJumfl?pYywxY_P>|BC7c33Od^FrHV`<k2DsW^=`Q0Q9>2!K-dCIJDxQ`GZ;d>G6X8G1#8YPjci#U}1SFKK)P<t+SDI<f!v-@0?)p0008WAOccn_O7Rphs2LiwZEh6la9;@&w4>x#J$xbicvkl7&>9wc4JWcR%1|*Ck)k6XTM&Qmq!S7J6hyqhw4g5Sp%Vj$~S@yO<tgI28t6yb^_1Gm3Nc5?gPxa2MR*zz(##r=80n^&IN@wW*O(;AusUD$XyVnSlY@&;K+db;F1<{@P?VAM}93L(Y^<r4vni;N?EGy(O0&Z{q3v?%$Kf=IKi%$7`;bu_OIcHH{n?|zPhq@kl`KVu?(6DU~US9RjisFx4Q@eyfiQl8I|PO0mQ>zKlOIUaL|bJaR5?Et#JvI>pg?c${RLPQBBqrZMK^7VKG<55{TjI@pXkb>ZoOBi>Fq#)nmpmy$P51#-(X&2*9Fn$lb1_m5R665tsT4%4*rJm6Kmn@H@@{6>OzLv2&0^Xd>SxbL30K4+z)S@wX$|dlsg#z2pWL$?>Ua{%Hhr)it@1b3vw2SmNTGAwL>=hIOxYJ1?&}sp-%8f`0wR@aKs~KU*@lTbh^nS}hTtK_c(d=_h@!2y^MJ<JYx74~!5XH5bo8M3<}#83^cdE6EWjCzbZu7F&Ffw?eggOqnPrYt}$KE1Mf`rVhcz|Nim|XerP*rfhz4SikCrgE9FFLS;p+5|2LG71~(n>CFVNzs-Ds#|`GSlDmXJ?%l?k3v>G^8kVewI1Y~=nsFxhuONdil712>>g)|V97|k$=uFP{9%I@L$%(h(S7dcXBP5B|m}w122D6oE-Mcvu3E$58mh|k_(_Xw7`Ovip#B*nb?}Bc^(KktWsp-PjTQ%wTA%Dt#daNd!@eHtaw4C`UgO-ONMk*a5&Tfa`%sr=s<P7|lJ~Q0eUJ<|QOsF%4pl(^DuK~1Ddu?gtMhL(Wv}(7OKdqP-Ap(u-mFdbr##$~9lrPmd0ut4`dG;hG&uQaP&4GkHb<egd+k3_*60`>dZvz(MA_m(0H1vp+8W;}5kFx3S_sRB8BXp%O`s7@{Y9+Mc_f&f$^x;QXB^^`>L`rr|-fgEHzMFdTI|-<V85$t>Zl`ODeQ@6QOsGxAGwD~doDv%w&NHTE)W_BnM(}XOmjT;3?z<I%Kr2B~Gye!dY3~G0$WhnE;Lye`#GAE@G+ClKBjlibU74>G3m;vtJ0%ea;fL}?AmCKj4V95X8YOTRnCXT|!fdqzM~!U=)*S=pQ!qRL3~izeaL`W!cWC3UQ~f*O@2@VW`yy&5At}2*U;!g#F%m`?>vj4(SopqHM#Zu~clSs<VA;x{ey!Y8JQ3nS>l614bhFU24qv_br%_<tZ1M!mRlCAovY`vHT9)>Awv!(!`rLHdf|<2pKv$?d?i5m8K-6ua?<F#!;8Rg3yrzl1;CpFUVcu&2O*P_G%mg7V(LL4qDf9HZO4*o_VW=Fr&Ai6S8e!Lhhogud3*_%C=q7D+X|Kr7UE&i$zBd(+UZQXDfbuedjm!~^wK?0wK`JHjChhbdM`l4_2da`6ju3s4)uW#zo0;I?P^PZFLe|i35gjXtgny9g*&&OB(L%p)cTj4}1$jo8y`UWNV=7!Bakg;?t>C%3ppv`!>B&GQ2JkyB%yo~PI{?Q=Jgg~OM9&huOAUp=763cb4F`u@x;>qn_&1UuiYYP=9MH*NY`4={`_Xmqq^M2v;(Mm`ri=NO-LC3yo)5<cX6uZAtIZOE3=Ca`E0(9Qa@5@fW@i9njVLIC6%rH_wC7D;IqD-0IyRL9RTQ-2HOGo^=?FHj*>#7bEs1vVn&22oH&1L(k{@Np%P<XNL>{uED~W7`h314et1QR*mFKA?+QhMK&2zI;87UO5WMV_^NNd|mR~R6`?#q9iJO_WGxeT%>`Xhl0|3<&fXprZ4&5IK|PapGq?70-SQOUTi?|`Jn*sk;hl~Z}}u=E8b;hxU1PkqowDsOksCN)kYcM-;4&9Bpxc(TYEVVSODzx8++j_&9i@u;*?5!yy>N`OxOmhcQ`+7f3xK#T@dA>lDYOJDK|3KD_mDidy~v+>CV4KN#L^!tKD+asmvZ^eYWT6RmR8(Cs(fS(3OMR=5m7Qtkf{8B9x{a9)L*39Ft!#Mf<W>#3Uh2X3K(8u7dke|QxrqJHtP+)rmj!7A5Q%@w#1VJUF=`J5unx8EtrIcvaKy#WQQ<y*nW3A&;snnL7Z*h4OauX`ksPCM2#j$GnU)X?8s|xML6lylYEXUK4YWQ3>>t;`7pvoqh<E1qgubQ2bBWq|6HQJ&fLhu8hF$g~vi_7^sE;UuI=P}++DmgSRgkRE0sCXT{jUX84V4Ax^yD4@&ACYI138v@}VnXrER9~0``Fji?^L`cJk+uz%UrRXf2<-W}$ER=)+qjIv%CLlemD;?2Vr36|G0-|;aNCp)1a}JjSel8sPCL4$0@qqB_<NNr<yo#3LYHpFV<f$`;8Qe?yPd&;%o|aqZR+S}M5G#GDIa0YTmJkkSZx1FrZ12+hj6)xi*>Bq!$Y$DW&O_hpX7r<OlQhN6VZi4icV~uK_Zzz0FlBLPo+)6q21mKjD%3uln66=-SD4oY;^iz8U~n~N$>$5H^J?(H_?6-B=}qR^jqczhUW=2(*8cZxJ3^#%aw?Xa*DZxrO$)$LQXwa%XTP?-rB0o&(KAwOAv`vsQ>;+ts;Xl<XH__1XxyeAW19dm*qLY5PA>zwuV=20vTR8L%G+Wi<mme42nlvQ8WlxQN_1mUZh`q@ckJ04MDj&E=+j&qjT#6H4Xz;Cqd}S^~jTA&p7qK!zM#m;AUySbfRP;oUs`uVqfnL4)GLn(9TXQrdHD>xv_yqtGy7UA!V)sa+Ml_@`Ye;4kd=Zc%61XMIWPO6_cNAbm{rX5Yek&%-c2@!Sbr;4_tf3c)LnIMiVyb7uVt%4J?CKLiyEq&dpRCv47u$`;s5oZTtGhI#B&ZQnG=j21cWZGTmJMI=N@gzSE<=Dkp*H;_OBn?_U8X9LWLnw5U}ZDoI%T{yN7E!QmBVo1^d|k;3FJ`HScz245Nwk|h;Zv9YKPEb{Y|Om~$(2El&XDuRSpZKkV5vR~F+o0s^<%>H-i*FuWs5YACgvZ<BDe|oYf&<%9a8d9hx+Xqkk1c%*6Sv#J7U#MwUK%53=FpilYT3*Ac=jSE9l(d|7g0p-X%Eovo5~<1%Cn`F-x#$)#sH9HHF}Ls#*+`8-EvRa{aL^GHfU~m;a7L4&916sT&V_Hl6n@L=yf`NGi?m-2>M)I7%y=vRB_8aiaugV%$s>^zkyDLKCluF*8t*nyTd1^UM5Oi@MW&q4rg0;s1`!diL6hhXmKFaB<Q;QqC1pq=ph)p)c?)gx5fs&Bzy1gThOrm=uPfic^$?}KT<RJIMH&P9EOAQTUU6Q&Sru}RmO-1cob^8a8q;znV>A&fa%?Y_5eD9W5=ET8Js(z!YLjL8mmOgW<_h+*n_@fut(QgCazz2h|NFcNWNl(ap#S|%o&>S8!hPPa``p!^K76Jaejj|Ws3Cx@QU4Ld|CUnoT{GpK?n)&9z$?YNsdJ40qIa?rV6r)PH1>a*zLGD2AlO2~nu64ZS&&a&J{=XD-s-hUeE@oKsg4%D&`VuEI=v{(mYftA?PreQW60Lyb&2`54ph>u#CQRjY;GqrhL?)_MG_#ry-u&(`BjDKB{|U;rwAaH)((~85}z5sD5LspfHfoed-e<wcY|P8CpCy7osXjsLr6o0;Vn|2kDDvw^j7lM=2z%7T+wELh%c#rYfTLAnD~?XI2#q*B23Zk98IqV3awTAwpO$@+AQNQy>H)wjB5<8P!03fMFmQX*7h(ULt$bRi$S?EBZr5Ar2HTOyTu^J{3pAafUh&?5^wgSg7RMmW-G0o(Ff#9Raq#T&>$2M^OxQF9^9y%jLP0tkQnQ@V1+E&Q@34I_hDaHY{u&Ox_X@rkK}ip&IAKa)GQKtb=}EVNBskuqJI^|Api-1M_vWWOp<(#28!lsGSFr?8kdl(I)Wxg?Ks@+ey1ZITiVe!{Yi9!wv!eOeoY9^wZH)gUMp^_{iqY*lDp3>Vd!ck>|)iN3wgR=PYuB%n{`h@w8p4Fx3VbKuztBQ=GD@|+S3NBXwxE{B<6OYGW#+G4oQ5MKhct>?`r^UKF6SY03Nn`*jX!Jd-`|vox<^NmXh3z7t{{GQag(P=Tm{M>>*Fq^Pl$@U>av2+ig6)+ySIa{wzPugr1M>eb(J99bG=&jcuBrywYN<b@#*|0DIvQ&3<1&Y9<0VlYm8x%`g=3oBf3sfd2lx2F_$?JphGELKugf5V^694OAd|>7EppJ~d$B=M!ZPttA6;C9aw*%LTj;DXFFGQ^Oa03-YUvB)2l`um3JX#Bh0>B|H|5@R!CGbCSy9Ho-~RJ-C{6xCJ7@Fba72?5F(Pmb~~Tueo6?PRbrt4nSk))>1r}an&K*G7K`$CoT_iU*i8wykBh%BGHOl;VuTJpEAWc^Kii*zLM;etFAIYxu`7PsyOMFB&l4mDefCI+_JA!K^y(UF|P8Cx588l&=@iJKgpF!9L-Y<1NZ|i@t6|nbl%Ca&VdcvZoKpLXa}}{HZOY^w~qm51L{!`*mZzl<O1{P+sicdoeM?NhEdD@D0=2khG3**k+Ux>e2FLYz+8i<mBZoogDIa8V-o`krQ(}IPOq6=W7|&Xg?=}8E90T}PS)vS%WI`^YZ({Bn>N2S`APx;4Q)qQ9_-flm!V$E6A)`h`hf1_SyT}_dVUQzlah+ZI6`$c_e4!KfQ5N#V{u_(-qUVCIvDMB7M|)OWCWe~!%5E?a56(`V?L&^^HIeoSn>CsLs_^(F>WJT0HitR8hdHAk{d1gl3PBx3;C2j-`@$GlkpK2cf@W9TUpLd0<Wzbstj+F?xM2fTGpxh&k{>trR6`Gr;fk+4AYFOv@%-*$i>PS5-8y!F(m{BEX#R{m{|zshD{$D1<I8G%|KK0$Q^HhTd=MFwIW{^c%df1Rb8Nx<`NC@u`Kkp;#^{WFU29hG_kOSGhh*@{?ck&i6OlUxc9B2xjUGC^Uz@AAyug;!ryoMbPVcucMYW|x1qmh0$NC?6e-|--<k;-o@_++l;Kp=h}z*T?a#pxWzW>Wq23x;(V2qUphNP7AkH4}lnu>0QkZS&VIto8C&=+<ezmw++P_ZIz$igsXhzFUc>{E>B#nwV1jfmQjAU?!^bw+oUGw;(Va^0QTJ%{B^`p2i@5X~+XV+R&nfNZN$U{~sG{N{JMS&o`&k`mvJ}{*Nk}2A!&?QO?g<@ruw&}8gXUztVv}H&w=NAnC*&N?8JN70m24D2JKs#Xk5*Or>L}UP56%un`KS%BWee#<6z!n>jg~NuL64Yb~yY{LR`jb)Khg7N`v#jo{A06HO`PgZ(Y2p=JWkT}e?=M=<<slOy9nVl7v;bqjhjs#zHW~p2bBXjoU6&5H4b{67ByvS0^eVb9PP;V8m9Ki~5ned3;Mxh(;)VA}85|mcK_+`rd7}#9qNALd{ub$znx}AGNK?BnX9r0`)bz1I6gt9>#5m+3J>Z8+*N5$^vw{wM3$pS5vyi$qIH`s^&$WLbC><AFOvt!DxW{5`c%Xubr^LGthLt+^46BadvBlcTc<2>#9tLpCY@*CrNX5pLdu#pqRD_ljq6{STvJfkV1hlz_kc7#l_C-!|3B9^#lO93|kLg3U2!VJvsL7&(16Du<GncS0mPL)ykQA1{-A1+7h|AO`xZLQTzqWM>!pR7YA?0wuNDrqJeHHf!%y?7sr6X+F2cmKvukU61c|xf-870FIvZez%Xd681>8(^XCK|;|d&Hc_Q<=o4@?^Lcu2Q0?JLvu*78FaWr)x1$Lbu@phk{VPcMYoJVTVXHvwrf)y?Glka_L5eIn>zBPg8586yhn0D(A9@JDIawzFrlCFO%AD9XCCLDm8&uv6LF6(+G&6G*%xuicD4YEW4#{xmf6!WDjv|ryvENm-!S4-jsBv5nSPL9co684+iJ%$N!dqW*X0I6=4F_7b-e9PCwvrELYReE@R~<7NhG?7)yYoDG%S-Kkg<7(qxE{nM?4@jjIy=L?xPv1hCTtvX^uqDiv&HsC<MM!3jF1!BX6`!v*@zqS+$i?y0W}MoQTKqh!gnrW*+j84aV$+B`y-*@eXrhDiwy#)>-`m^1NEx$lE(2lPC*`a2`770@lAh&BB#7QkT8c(vI`OPFla*2ROQ8K2PQ2O9K2^k7JhBL{rph4~;ni#QpHJ&Z#Fc?Q1DJJy@3T82@^^Q2@jVdPryV6&%U5qg`|rZJ!VOOQo{_(8(+8|aF2Xf-7w`n_ZX;Gp=;Al-yc?Nejl2M&xiJiut06TJMeg<9Qw2u9p?NnY>kljZ6*b;L2IUQ0+aVJ`N#^Z7Zb`@Js~a4NdM&tl>iD$yG~=a^q4gBgKi02-w~^GsTNXHdDf8odGL2bxgfFI6>_qOH~>t^{o3O?P&Px%VS;r|&YgriFC{wH$}W#S$9M(?C~F{U<yY@)_E;SzT1u-usm(sK{|D$Ijh;r0sZnn<?c)s}*gD{pUq<6o?~u*_t`?lY1=7WC_Su0Wfz#d}=_)?@{dG?D%uqVrbKSdaISFJNpQJMeox9ZSBsZ-QHY!Bi%X2O@|;*A`Ph+Lrb(+6`U|k?9Ca*1+7Wq@c(SwXk$1fP5uF0`Krx3ZMIKMZo?*T)4WT*fgJnM2!Q=gs*Ui5#2N3I!G>M$(%35n+k)M|54-*Dn-Z~eA)Qc%<Mr@v>-qzA+a2|RowxQ)u~mPlei=ty`jON+$%{}J#_Sz*GQb$6vVnAq!8%AXCZ9#BgVB#B6&%t^yNY_K<X(JYMee|96K)kR)jC(`y#SHRCh@joj5J*{*$tP%@)1%qFJJU>C8sIdDHF_x4A61<ukGDTZxp{#LPtZ4>}5YHGYgen4?S(H`~Wc-6$E2;JG9y+j<f`PwVHw**6<=Ydmxq9XBEU8UINf|3GHN5kxGoJ=}Y?KPI1n_j(aaSe}xb<d)uoILw29KpkY}hp&%n2Lh2mkpq}4t)W)3|%YynV$M6>OPDV}C`^tLTjcDgdQ;I%QZ7@m68G5)Qzd*+zZ&KQe`opahnjsT7VUr%l2%;2EdVs{3g9j5Nx0dEJBTfkT{=j6%HD%nCo$+8E@kINk$S&2IPq7s$=8C<RXNep=$FO!##t2F<ln<eck9{N-hiT`yxsuNf8leT@y&x)pxVHD&*Pi}MYsT4h)wsxU(v=6~$iiOLN!RD4qisf=)BJ$(RQw*+x_>tp?uAzdb_jb*icWVqfo-2vL(h{K_HwX>oaxzZ-JV)c8K`~tAlTT!hw8UYsJK~Gv^H~+RCp$L)DV(lH@Ilx*^o5%%=p!IRCRUlW?=|ycz`}*z2R=4Q|4&`u|!ZyEOOzwXXGL%VY50fWVmCm)z3?D>Rw*KwiR>NgF3sTx`EhpD0Vm_OR9dF4D#6wdrY3ZVO6rCHpbLo`~ZMw2@uyijvDc2!Z0_l^$kE&=!^2x3t$V|nyR)Xb&Dh-@N_N>83o8o7mi;7Oy;BAc|Qqx1!6K=PomdUOe4nD`pw-j#}XxL%_UD(*$-{omrrelEfKD`I(K6K(QUN%!jzLDvGSxekRNJ{>{1mUD+8S*LL%^9*VSIC313Ge+8b&QRY!S7h2}X5=RkwUbSR<G9MmMMIE9<WCA(V+n%u|9d~hHvqJP!0rZs1#D^d~D$R=MAERy$aI8S7xR48qPioYH3B<-i%kGV^+a?Cn`L9G=4Wc}_H(>N75*h~4hz0oUbf9d`Z=uf*M*h<t8@^?uyvzE*a*H)0xG_&UU>s-?PzW!oap1|>cD63c4>x8;gvZmnKJpeCV6GH=Et?)x1^0KDGPQn^PntNUz)jOSSTU&jP1cx`Ng2#~7vpYs}VvHY-pal&t%;gi6>#at*&y}$q>6qg+ck)s(G2@GKfEaoR%o)EiNlMpY^{p4RoI+vIf$-hK!6jRy9<4Gp*G@#~m-G*64z!}^^p99z=t~cxTk=F&6p3(eUz@;2USJ^7B|0FKhjW3lS6|&}2kdKa)HS2<B(FWROTF564X361Br;?;_+d{JT0fuTWs}R>Q3@+g9nt_<vCD4jy~;r!=H5}@|Mu|SF~{vk4Laa=$zD%qhzaY#H4ta6rh{9S2B7^mwF;Vz<YBrR3C==-X_p9)%2(`=3BG%lXR9H6c-@z<l=fk(tkH8?kp(dtj9l~m4)*^jl)kg<Sprg+Ywnp}WikwW=d!x*kpF5k=rMvZWP<Geuwwt*U7?i9TcdYp)1T(e(sPXjR|!>RZk=!GOt#X4M_Oq~2gWxqr(`0U&n8=nug7QGGKdMjR6)-zVNN;jjVC>p+USR8Vh3hK2FHwTOn#EK^E4?fEWyD+NGeFCpjFmpWB?0_%C@NAkns2cKoh$^hMDld|8c^g`PBG2Pc^InDDs@Q9WYI7OvXUQgHvdorw1Bn$UlbI4+9(nSqsM3$!Fj)M#2QmI`B|yImT>|i=(H)QK{~dr7slHGvt7;J$(tEA|6ooMbO5TD3>oqgu`16{K+P7JuyHhv=a6&rM*2nG#ulpkoDPU|85p&xM#t)kBNl_13J<%|KwDEKaS@%n8#YBb|FL*o@hTS5>%L@Btzy#sjL4cioI0rAzD-BkM9J~Jl}6DX2Ml5)|y0CM?4Js<;4d7p-9O&EA!Q{oT4L#FuucDqJmY0-W<VnQSmnO?;H^o*r<{fsfSjbrS0~OQ;)MR2Ta73gp0Xi5thIjriS>v=hh5&6*C`i9}}W_^tS1>9A@`y%c{VIpsCsy`x{;s3TYU}t_7YSgDLJG@HZX%u!ZTv(R3*|(c!RI9<Ufi{YKhkF1EtLI@8lBYzDGIlT2u%wUsN_3e9esrD4qq4Yk4|1{=-nObG&z10~CIBY}o!p`S!T38Qw!-I)v}UiMoN5b#ReTR4dTd_ESzDLj*IipXIBVPQ<I3sRF(Ie_NFzsN64Cg@$>`TI-H%i#-QQBN7PKA_O~JR!J@DFhA1fva6B5yw|Q41cR$LfMs9&j|LA6E!0O{o|lVnt0vDY+&wgZgGroHeGr#j@;7&Q%D=-593k-Tu?M*2D_C~-mF=_LvHDT$d?yr%ccUoKs${-STf_{OUi~r-~qOxcPchQEaYTk`N`OhnFz6RfPjo%YMPB~LgWKjnUX)T^B_c9xRqqXwy;xCp)!*H<XaatSp1?W(yY)zs3(N);#K&u9CfV<*M-&lachfo*saRH;A-3(oUT=ulS83SW^Jw4au=3QEbdq%>SqC&TtqKR@+_D;RDP~vY&yc^VBuL3v*6G-oFTqZsby}G={P~q^ZTC=q0%`f+fX0_Lk$5YB>O`zg41yP1NpvqM;H7?p=J1u8L}FTQtu_rP7lE&Ep13gG{pH>sB<_I^6@2dF>7F&enoAu`$6%MGMRiCFpNF3AJWl+7&;A!oQ{6FB*a{q>%KJmhNwkLP2OKX>d->emOyD2ML8%7N$W+%RB?dYp}X{mWovH_zhvn39-nyE`D&bx!=x5>$#E)>KxYtlkn$ounuP|v7chM^1&x>9xyocW9TN~#4uKITB{uNZ6N_gxh{=mp9`u@CH%%&;02mn&8;#YjD0Mx&I3$Qsir7VtZ5bobwo{Jak_mMDtY4;IWxV34f=0L^9IzxfhKq9cx?nh$swKptn|k&=|8#y?*>!|zkqGJe#ue_Kt$-BXA|4qx9Y-4V5S(Rfp)lg`9W%5gxygJuwcsNZM)<ix?_tGN&n%d$0=U<T2Kbw|c&wJ{UbBt-X0xVqYbThGB_Frakz~pS8?RNz^;Rxb97BU^{W-2b4X&cek+OefPX_`h#z2KsRX5Hgla$46yqJ4iOxy7z^VnZk)P}sr^g7n3ntD5$7+P#t>UUO6@bOP-U0F(0>4^o~_#)#Gp;(mARc=%5N>!4PX*9TYpTsWsaog7<!J0Y;MdC+hJBTPL->lxer>d}E8x!^Xak8oy$6j5PeR>~W8WGo+4m~XAhaHlpP2(r7%?o2Bu#mFMgblY4EM-e~{>5~!IzL4ZBqLybwi4P|kqH@0DmMjyp5c}gIgNlkBjp^(7MV&1)S|#PDI50^`&401QQg>KjpldS9AE!vr4{AUpJe}%=m5i{F23Yr;@HB%!A8%{NFqacFsyK~!M|b)O5>Yv3z-gBs*+wZLD;oEu%@W&#lr_@V*qqm`DQbL0O6Oj2jna>Tw?58*-(QIuJ~(T6Z3d~3{GG!LJBdUJC;!GES01>7Ttp-uNM+b`JmU+K!a<<2;OXlci2YDYP2C?MWcl`&a`FsNwjF02GHV%%B4*hBY7?!pC^#3!+2RfX|sjee4_VU?Sauk#U5hW6o5L!F(Jv?jAdsIK<96-O9N2e!E%ZWxZ?IrBPFp1`h0=K=(bg)8W8|woH6_lo62;hdlPV;%G9kGfWIF*(gGb69oHrly21!T(KEf{A0V?0Lcr*gc2fadb4z8CB175C>)xSDfJxV(-e59UeXAoBIi5M>3rePjQ77%M$iEXqgUz7L)|yHK(=l80fJQ^-nK}h(a5HE$s6@FXh$TYi$x#&^V_`!e0jPfmb5M2M3L$s}e&DHu3LRodG8EXl6Y&e-yc_I0YS^?xX$l*(F0?fskP#p~+)nhPeoYaO+^ptY&J-4*_-jie18w)e;#e7@!oJN?L<p-x133MtPztic9kaea)ZrYbx^ccdow|M((^f%vluc4X<&>nuT3rL=vqbkW9K1$`r+I$%hv!6uB4dF67U#J>owgJ}L8-AxOl*|~YBL6pgu&}*Iu{uOq&FgjJcXLLguXT0Bzxgjz`nkO4f*>(LgJG%%I9Yp>BfhGQhaa7<#P~;J9M%foT)xP&rqis&$yat{h#=P0|ztl&<}PiIShlO1-dRWAQZ~EOXS1R0URDwQDFmHIFn*DqvP>n4(s9%(;kwkhmaXrE}cvG>mk!Hgv=sPxUrav1eVf*MFkbIz~QXt6~KajPG8EuQ4ZQ;ScKN)P>psA7^(;`H@K)K5Ji0rQs+iYCL9`+6o>7H$S`y6VzsVy>j~xM0m~P>F;Ug!@*!XONLRXNkYzBZAQrYyQA&ME5OLLuNPpk<_<zsH;EDPx)Wl|o9#Z(NG*-$xJ>}DGsY601kHWp%bi7)wttTDaVcPR`un#&fdH7(;w*Dt#sEBt}0>WZcNFctVe^Q^`)lB9Mkcpl-lgIE+s^<~#*0P~2A*rKk-}sGHD}T%YP5{qxJJ<z*M-{q~*PxQXgCa}oCq2ECy;+k#A>hF-<B6^V|D!YGU;AGsokR*Z5&zE;K8Rik-ATrNRx|uU4=mLjenyD?!n(&HlwIDh&#GV#(vBvqy4`5aPomh^k}#l!77D@R32PU>b~v7?-=IaCf$YRb;wD&dr0~A?dZaty6#fC{@!yEi>YdIuLgyX5FS3LYAlwTN=k17PkXT8)dmV%!K*&E9Th<5ugV#|IRZmr(ygCLA`ln6GaMi&Hp3lcV*><_D-n=$_IzG7)Se1sw1dca_*|b@1z&>&*{{6B3<MQ6`5gCiMO*2IQ|I<y=X8~`i_ctw+tGN}$?5>zZ%VkG2qD+KZzsZfGnRTF~;V$c#BxNVSHC}|PE*6oSn@A-j3I@ShHtwWlOBQgKX=eg%Vb~2A8-=TN^jxdZ@Pq2-t16AR<qgO<R>3jU^@U}G&=LUT+ma;>>RV$0EiOp~td`XaYN^Hq;d{mnTvniF_+Y3?|8-EKIJwS*KeMEuMUR-7pz&^K&P^LNXD*F7($kijnpdU?b`{gtp=wW0dc=l{&<??1r)Vtx`d6e6nvUr@HSCR)8!wvyuXk%$yqTZ;DuP%915A}3Gi=-GDgf9&ylosOH|kSJ$6SI4HBCRgbu|l|P0_&gYVfe#lL=%ng2{qf;ThVUPJ>P3m_CIrxuTfIVznkO-skX<7pyF`l$T4}wMUo@)v4lx`J-W@{Lx$1!jz82(<RP_YK!;x5+6>|mIm(P7p8&`eTnZb`7o?>3ir?iuq}=B$|<U4a?HEh-{#SKw9Fo<$Mt-_a$srmMYhZczUCb<yLR^R+}0cwG9r@HiJ^=_)A!KKF)cgrU3N;_Zd9j*5l7GR{{>sF<lS^q_VF5_4gyfff)N1<V_=$8_ddPvqN0t5CnL6&K3Qp%`=YC$ROe7jLnaZUhGBY>C<7r-=%8RmjO~VG+++xmLBn+$-chJ2dJ`WjGQ2VH=<!VAj#o{3ehAJ33QrN*-)24a7Z7fVj{H%|n;g`ErB~XN@z*pTNySnm5Q;ZvZERx@5>S!D12TcVp%s!8K*k2CL9v;1bnpuW7^!N(HpPQ&YbLv7S;L7&|5&|f7xC7#>t1y6x0`Om_ks5o%a0C$H4OuJP)$m4+t>N>yaj^x3&$QodKtL$k0YW56>6@;zJ*{iY<TVEklQ~mjMvzU&K|BX9YR^?tX{_`N2LO7PMI-;`1F#SQpPc@)UO{&GY-Dd!>J+|=_&*T&8);cuS58Y`#6E+otiJNfbD+_)QnK{5tl`cqFy&Uw=4|7rOd+ws6Hs1DoE$gkbGtEFZDtC@!-g5s6;%`UZ1;07Ve<bf%Aw)6h3Z`=H<H9U;Mw*!|CQq><!0u&R$IbV9M39O~r#`t8(mlLX{{ip!*rG${_`lD3EAJvx7#&Y=Y{hpuW%X!cypVl{R-X?_HXuZqT5}HGe%AvFf#BN%Abo!1C<H3tza!`Y7YYZY8nU&wv$|ZXk<B4H3tf1zxH-S28Q(5+!vm%wbLF(%iBczqEnhv%iM4S~SF>5=F7B@!2a_(0m58H-x=RV0!5w3!5wJo&Sl+@YEP)Sh8r=d636c=f5zrPh<8}G9Ys1h&Dev5YJ}kxTAoN7JE-uSd6%g*eRfJP@>Ve31%M9cEMYLRYT~FW*n-Rcs2*2GldMnd1(rY)uWJnmT)3Cc(jb)yWJNJnK6pJRpjpZxx)RB0&nW;OY5y-D!6S?Tby5W|Cj1j;DlZBBhmyc26=ts8hW_gvkgm70JISARx8<ByT}c0c486jJRGXdoc!V#b3}Q#MuXE_tI^UL({HmxG)!tF6w_h%nK0Meg7GiEarA8%u@HG^TtJ3{v8mMbu~P_){=%t!G)?nQHTO#ih}Zb|w|)Zb!JWGQRDhBCgHb=O)eBf%jH4I>-mZZ!YT@!$MLRd}S$+rrpm9E7^Xi`q**jGx)`~J0n(pW&?aTE>_L)?u&zJUjk(lsE@}Sm(3V;KUSd{O0mRji1W4kk^0XY(1P_aJzLl)e|09abtzdV_u&3xxWBhoqN2^2+kbPQ_YGk&c`L<>X_M+jY2p)D)WZbLqk_4=9ar208yN;P79rV4#?)?CwpQ^hhMIEdT!YVb5m>7#++EDFq2w*^zz@=S_od!yscN+*;l%3*Ne05TNURAp^eTlA074RmXtP640*<eBVG@+Z%t4jJ#IeKf0p3_<7UwN}-+cL-iy>5?z&2h&%hYH<f+DI~&et2Kh7S5k)2ZhB-9K7(x5J^=0|AU67=<d=-u6Q-k2#AH06A|^2;M5aQ42CTwry1b;tA%iFSiWYop7?=NqA^a=sNiO489GhxYd)NC=xcMqfLPMvQC$Llq2E#POm{E}yh60y53;fCi<GLyrGEhGm9p{qBzIS~lbcHL#rI>1XIOK9-NuM2BaF!I18?xaYM&-P3)5!IGXPBa7JKET)OOdm0yi!k1X^g(i04_Q;YUTUy)PlJ%(yaysdS7t~=lWxh3l4U7tRZwDk10HWqcLa5vyyY_zk&qnLr)k<&3dya28=PIkj+M`zlddo9A}Dd5*!B;DVa3=q9}_tLp$>7n%mfnb@)z9YWW73=xT!S*3)yDyoQtjOW{FE6840OMo-69l(4C|0TPw*hv3kfyX#I-gaYKFmBeN6sn?3}d_I8MX;bP;L6&Hn>PjXO3GX|$DmRLDC?kF2Q%j-818iMJ+_`|624S(@8pRwqF;gk&MrXpC;DN~&gG=EYtt7bwK)F#5cHDkY%uyENRAu1if>+XC9;(+~X+^js7*a!Mrfsm@4gvgOlI(c_<{GhatP6f%m%Hv^7*24FglNqFEW9U$!l-&1>=g~}nNIbQBLxqTD~x54CsD2#(I82HW6BgV9j$x!0zBRdOmh8foK{#&m2=ZmgMdv#mlYX8EykoE+bI-R0PS%lP6GPfEoE7|IhaXgKZaD&a|(Zo`O$|$A3OuuhKL#YAzk8>&!7v4h_kf>x@-V~h^(u%CFda;=u<3JBh`crBC7v_{2RsPLNZY+ARV%!&I)4Gtj_>bC$$!D6r~c1yp}v^t@1x#G8{uVVR4XunK)X=ov^k3qvT5M<nA-sqZIY41;qtXyvs4X<cUC%28ibXeXL4dr_4Cm%zQwcHUAK<3@}tE=8=Az3d7Lise1sxL7f&~00v$#O&ch={nHNd31<gBc(<K#LHloU##ykLg;2vc0X4)R`+miM{WrgOOvkby(%5kFi|{k)eBH;UVwalzq^AUiN*o#KLb-)fFBsG}XS14uO(Bn*d?7-!86Cwb&8a7Mq!D`o1Y1iO-}vK#u=y~kwBSTNc2=hMlGxLZN=um@$nwKh0+$cYPJs>-qsq^AgpT8nkU4H_l6Fo%`Vnh5pG?)kZI=acDK?6SOopi7;k97?OJl!w)Q<&^N2-}gKO~T+*T6O(t6ejiD3_}NoD%AHp32LoB3J|jRwgh}#<ERB5SDl6pjAA^E8C}TxE-B{E=a=jR?l`jYu)RLbvMMO03w?_qID>^f)tRrVIp63&}iVPU{G}+=Gdbg0gh}CWMf{W%yFjp-Hn0oQ$9f6Rke@Uao}SzF83;ld?%EWLjO5rNw#C~KGwz1<9FNLG=(;#3fFet`8XNsbkJQzcB*SCCy?*paH~XN3h)XZlW(b?SA8*<F1oK%c$~#}hj2R$PSXUDzJ-ZsJEXMJ62bt<NnG6Rn+Q~khHVl%7JL(<Dt!Jgay^qINeL2bg<E%sJ}!^&^AexBU|%=!85|6H((p&a;2!C`ngupUq=OW1{oX>tgWXk9pN1|in}`ApNYLSS^9xX8*D!U3F8aT&0%W)avT7TKyeZh`Valm}zGd@0Q@5%3{ZI<ZAPB&T!lYUYmo@_#3T%^nUp6r(AHsIARe({Kl2Y;^IBTZfSq<FEN#^i%8C-Wmj&250arqj;kPUw*3KUJz$biA2l*5or7iwj9ez#0tMl!QphQu~F7kUB`w622uO}yF5eeK2F7qQvLGplOj!8s_<ARii;OM=u~h#7UDq;LXD=&SaTm_V?TW@HHQ0Vnb<)c)y&0?O+Dn!pc4w?)66m7BXJD{Jq!k<+Q_CMrMQryZ-V|8TLlR#V%q%BEpc5&(HnwDy5d(%H<mDYgE~^vq!;4RPsZ0pm9bn0n-7hpQrJ@9{#3ZK{q(;_M+mA9)T1R#DKk!U2zms>(_Z>RQTAN8c|KHu+#x*dI|ZRanHCd8fiu!p=-Uz&&1Vq`M*PYP}(fpCo*id$d`4jFcMqIT-PYg^rMVIQP{3<tZBG=Ii@^ieu;~7wi=^l!(pGb#4mZq!3nK)|@xnIX`g2PtQ)|;q@N7K-pu<eIJGo0QZ7oZxU9=cHcJ1Mo_<ixxAT7K}B>Y5S?KANynuCABsh7p^lc)<5W>*F7^W?c?OVj7e7qjYV52#FOMh$CttJ#0898{xke7AE6NfQ=>)ZI3|MzcV<PyS8L}jC&Ra-fVF?&GjPg+Svlzbrhb-3oSsNbl6ulU{7#ft1#Ul(@<^aF^FV~8;XSXS3W_<eCMemmes<TQeVcWh4$@9WGCek7Cj1Kb#2%56qwKp=DCCUN>DE1sU(MXRoeM~DHj8(o_U(8*kS+M#N8{_$UK4GBalz9ke_oT<(RADy{Si26lqHYF{usE*Na9>Y-PFE?JNypY0Q5^I=;E?J+mP$a5_+d>VOx=kiEGM=DC=gobhn{(H+?fX)>~W;t1(aqwJS|y>Dp5A5YzuQK_8FTb#jM{GP`LD6lZ7(u?%NDTh>apF8ZsP~*}2+xivbkSZ37Sa+AYq#V$%;nyu#cS&W}I(D+{TBG!)B!a0;@i>bOEJ`t62HcETe5fK&Iq62u1V7Z6T_qwT_7^#2f}DW2?MPr@o>X+(>9j>RKD?_=3`0Ay_+ITUkX_)wzc{o)D?Y^g-NdIi#u!&yb``P}5ArspTe`<hAh3DGd`;)7J9`si8~f(d$4M5q!b3o|cf5J-RZV(f)a9fnh9QbM8M?XH|P+gN951U7>R1lKs?OOPBLK=iPG`KJ7V?OhDg33c$e4wUj7vo8o-r<{1`$@VBAeYssUx({4l;wnJt9(SHtyE2$wO|=L@+G*fsD`@^}JUT7WeXv>_C_Usl@ZJsQIs`D^MLXGBR6@_bo@sk?8!hD>ye!^^^iSipsg8Xrm9&DGb-Kn_LhJ-Nl6*cS=jo6fz}Ni6gKKCmg#|G)%(6-&3;D(}=~$*Cetg=u$YMjQ;(nxpvkWUye?5*qu4CZC`d0TVVN77-C8}FC)=+EMF7%<o*X$6NV=phtGbzVwU6+F}>DL@wA^VRwpgk`p3+&@7Ab7}N0oj7#03w#IS0!|nN$glh8LT^@ZC(KnztFHqGsc{72WXV<7QHwRtzvH;ydbPPAeEZvE+>{#f}zZpYdEQD@n$U2qNaCJU3}7}gv@Jx9D-wnMT6GLdLghdlH7}fAmu{x$3XJ)^vtnBQAt7lt|tCCqVZsAL9oDrGE$wW;G=7V6{YJDH@}6*w4{v?Kib*kEm~B=6Tll78R!g80Ht4()={y_gBQbEwB^@qH;{e-3_tkavw}FAfqBm+A}s@t>A}GIwgd`a9(DZS7ps6UlKpxWl|!y&5}<#z*(9a1ai32ebsO<Jmz287Jc&paEcQpS(5bFMD>(_j99NBPJ7R{_iaGaqI3F@L@dTaMt38~V-yTG@*sGPjl&V|a&_6@sdl)CCw7eq)ZTu7|u**#NsZwYN5D1m>4U*nlaC>wL=1}}|6iQNi0qhmrKy<)9(b&&mEktTgbDkWH6{i@T_mr|!3b?4f{E!P6wC0eVca^cjy~>FJfL>;BOFU(YQnC#vF<sSR<(Cn~q`v?wx5Hw{yS+f&{5W^6Dje`6#-9~aaAfXin9DWe7y2p<^~17RYct~P;gGmv8-b(T)~zCTGNXRFaR$(w8uzBJ?Zi(&FSF}Ot^nuvL&-s0BYwq;Yd%(i3_kA)nEc#fa$sON;=Bz)8kdc%M)_ycr;FaT{7jBDr*Z-v;eMxTsvFNV3-Fe-y<7BUkujmo^?6l3sAVxxD5}0fuuZlsZ0KNIOksywY7XW*)@wr{8@zph+bc%;=DSW+sS)>W@qo2#88$UaOm@XLL&I+AUUSZ_tWwdpTG(DJ9v+5f9cd*5UZkO__!0d<1t=?UCEAGC;OJ?egc`6A*AxHxRUOya(dkiQaiJ$e!-i23h6WHXF=&95ief>I;)*04WnNNRFJU5C`Bkhcvwnc9X3uIE!UYMqebQ3%0ta<*`>uJ+zV^c#NzH_vkj5|$Uhgh80cE(xutu*{&NEH$*_DHrieC16A@_Ab`}Y~n?exZzD;2Z7nC-^=6Y|y}`8gtkq0Yk@NE-bmu9yOkQiJY>Zg+QlF2pmY;qp@qiaFBfk8Dw#!<59r4vRXfEaZYY(x?*Pyqd?VfGNTS&^|cJ#`s8JCS9PpS`-My@0445{Wk)Cl>n&XcNWcMk1SDIM5t6ikWL_}O?KgZXQtbX$(9)4aF^GQ;@c)s#(4~PCoJGR)m0ZroAostnh9OP#t8B;n~&AtU7FzvLON_+XIrCz@odAP)q-mE3Cr^o`FrvbciD5dO%4{+R%PbajTeg@4C+AcD9?4%UYd~J6IviwfYV3;HzKXJ8L#h%CO7w19+oJ;dks7fL*?qlnqFb#UiQ<lhf2lGx=WR_elehjV1ScUU<8uUt&LqDbt_QXEs1$yshyk3@j<nJx`M@QZi%1rE5omm%lmxkdJ2EAmrUO)Ea{}S(#So$U%0qn?d&v$AtSesHFI3a(JFvN1%JqVLsGFLhN#S#V=oR^C6n)F`PMGqcx1DFeNE?<8uc=xnCS2|5MVG6ObsionRlp^2>Hin(ar4IJ(~xw;GJio>Si{h_vH~zPp-s{+y)Y{(*)LfSXIG^+*cP$tCD&TdM-S;s(j#PM9UvpvkGrm)QpO0(m>c_x{Dql`&gPWco5+(8&t8efP!+pSChPF`2`YKI-Z(27PL#lNI$J%;p*;S?jU`?jyBP9@0=ya%;{NFgPhl4lVJ<46XFBt#C*Qdh<EJ70l!dJbB-!q<cV+YOMO4e;JQ5_pl&=S;UbvOCq#aYxZl#Y=Wu9%=z$`i4z&i3pC<c;h;1hH4()Xf^?sLKe3dStO8;`4-q&65A7#+)9w&bp)GNsY-CufI+X2osLxiTc3Q|k7W_eS=E2L2Wm4qWVQDu+c)j5H2hXQeG{x07diHl$@bmyn%OsP5UJ%l|8=;q=pi(JK0+@&_)LZIqMzs3PnI9GN<o1^F=+M+>(e?%*dN9R;LW)PA5m2|RL1t=<Y&aQV0#YvF_Wd;)2NHP#^BG%bZInQ&uz~O!iFI%|A*Afv5V&j<E`+9MFnx;aTLuKIdTsv0IGLf)p@@84XpcO7ef&^Cvu|1FAvcWjUgzCu4!-RchK0=Kl8b@Eb4p*KGSCyqx)2sC2@Z<sYPE<pG1a&`u!fdPnQiuzPvlDn8|3SB}lvqPkU&zxsGU;uq#UkE<oQ9X7H`2H_i~};p_=Ur+anTJi;Z}5AS=c5RDsD}B)%#i70Lk*`s?p9_9xGKOxi^D~uHM@24yyfunUh4Ou8u<*_>rH2jEzqiAPN=4SqMoJh^*cP!Rv+B_9a4hZIK;$rSC9{<WKJyAZTk+qKj^3;L=71|2283u_RRQvuU5Z@{A_YZ+y%#ocAi*MwT*Ewdy!8YyD1B7TR1PtP2o)@{NRh(XRL)phoQDrq=Isd8zu7{2(Q6IlC|AU8aIut+X=26WVceleBiC5mlFJUsXZ+u_kx|dWSdk!`_RpdN1UCu&Cy7*Gppec@rtv#g|`FKLH1@LLOB5=mEo%G>)QKT%E~57Rb8XpZheOX4E-L1+ngpiXt<`620+@#4m>1XPn$Umr3t`oa9%NmibCkPcPV1yNE3D5=3&R5e{|_U=)A_iW3WMHD{!%Vfpt&yE;Xy74T%++wn;CAx51y!Gfv8Y9j>~3_VQk_G#g*6ViMT?4Jo;fr?<DAZdjr>w&7-SuR&-ASux=Nd3ur-I|fqm31UNTV`~Po?&yMmU6#DCHtfm3{Y6MrvFU}vb|sQK*d<mk#sk@_L`xxWLcv^&TB<jF-57iMe6YGoL^Q%ovowMb>j-D<0JW=13SZy*bX=b7*z@s_D+>p@M9}}^Qq{N4zvvfkw}Sh^(aA*CtCyT`?|jJodB?Ecgy<YE>t&dC1;d&Y^igM6n;?M$vR}cnn=)IOaR^b^foJe2BR4fDfmJ6C}TrN2_O5+NG`d2M{lh!e}Gv(`W#i6IFF4>)`woYhlU_*(bHv>=C_*mGSb6sE44CwN?@#^uT54{S)RpohR9i?G$<SgnwK%3BK9TF_E$*;=Ey6!(md_}_3*fE%41vK+PV$bE6f)lO**v8BwJpLfa_ok#UI2%D^l&1RA+?fV4~HRVQiw9+7krof!yW}_||d?^#LSkWv@+sfE)AON#&RW3RtjX)86A#Xj>{+*{khbW-Sak=VHEhyy>;s;79xt{NiwD4geUZ^!=!793A)=TjDAISFR)2_4WM;>y=>pJUNX9Lq)qQl3WrMN5U2-oYC@-cmU<Nx-=Z&vOsAtm;D|(|DRIz0b{4LZKJyc5PGoi3NwSb^_)*+uY!EeCOdN2OrF*QzJdVyiGHAIjhRUQk2kbY&_foNCXVH@O1DmGly8Z8HCGpX#00}^B8oMdWgB>dH=sU=jywe3bSY|T1oVmafs@e?2%NhkZsR3PLFZ{&7`jE2CeRIJ!a1(m+#ji!*pg^N#yveS#TxfY%rMD%2LAwhCdvJOpDL<pbB#>i=DN**^5hw7Vu$CHxKl(VFMAYKoyc6}f`(32snuh?kji6r`a1ek-WiISG&rdNb>B#Hpivrgggj1~k+k74BATyE3~4rkBY78V#)?bL+uRD@Z_Fj4;f=n+2tK*Q+z><=l+&VR1*(_qP_w>`AQ1<W!>hI(Q^AU#jch{q?7sJJsZq0Gk);WO(6QL769StPLcC8EG)OP!fd^P9D^Dax<0D>1V#+Z>9zARDT5Pids+bA_>gw|eEXqQaFWyf!aVq(slElqo9){4Tt+N6|tRX;+RwsjeIU!|iy4X8-6Tc_GHF2juAnX0C5uK3fgXX5-1oURhJP%+*7!D2afWLepC)u<f5~R3w(0&BS+?OV}`gHLrZh5pbmGD{qEL)s~zJRRT6o7>)^wVUM5nw=qk$op&GpLq56i5a|0z0};7`CVOe^NOQuAy~cMgiuMt<{aMP3<U*L2N9Bqm&L7V?--KVMRdsaaY3TGZ$ou)J52#0a3dh_I<5=uBY=+2t^-TTbl`zo5G1PF}LAy^1mzU_ac)5Z?fk=fr7i}10|?o+SZ|b+gU+`N`cNalIXe9)Yq?LA4Isr0$0FwIFllTKtfX!MHB56Ze6HZvK6>Y;#d;Zu7Q-|`j?OT{HV-LFhETd<-JXk3c}NNA3#NlkSPFDj*0gr9&FLkQnJWN4t*1JKs!h%V=H46j1bWlJr?T%m8FWr;Y~cug4@EUY(Y37o7S2Ep}(e1l*5VCRIf`@@~P%B$ct=_hk}0I^KtY)?=yMhwaPuuA@}pcrXrAN0fxa=HOg~H)Z*c&wto2<GQIjrdZAJP#@idI7lj>B{4$P>Y6e8$iP(G5(yp$A2R#0tUWxScq?(>f9=A!FL&_KLtX!qsG_nb<fAqR;CZHJ@eEwBBB*{dH`;DhIPrXf{V9l#CFoy`;#ixbft59`{;om+6GA_Sr9aS1%^!cbK@oPlz@{xEEcHy)ZTPvke`m(SW<2lM<8ZCY+eo<mrEbmM;Z7u<K_%XI$YJHC-7#9g&cCJZHUbr8!ilsuFQ3PSgF`~woaDJzHwmOYC1`?YRz=^fBAXS)?Ubd-k(k`0##8W0%b_-^=!Yr*h|3Jw%RSa1n>Q{EX6y-hbg$dKH_W-?I#d3+H+z{$Ql=2fTNdU2%kmi3i-a1SW{p0>b=cx{WhuffZaU2rF`$G~~AgY+A&~+q(+`4VI0H#{bLlw`uj=-c4{8u?VamBL^X*X`w<#6ylsw?ZODB;K2^Imlclv<c=5@8IJ7T43z6n9{qv&&My5zq~|pm=HRqbu6}hg67()*;y$(16xWf9mY#Ozqq(oGF8e`M`%(Fj?sYsXk%o+K$bX8YteT@D0c~TN33Y;mD1zX|Gneu27}Nj4hyqcTns~a<v&@M<1W|5jErvB^!VtC6cmBLe)-)WN!1z><AtT(!OR%6;nw6+frEdT1-%vnNqTN$an5YbWs)Cq7rDU0hY{*WBF)~JXu%-;L7P#?5^R$hHb($dQ(KqeR%ohkdS?uWKpkC&*ezeP`0OZ;1fr7WtHZ<u~mrKGLGVfXUAi<cfTANLRkJGZtHR&yRqZak;-m8Tw(%X2onhZ#Q>NHvr=HtuP^L`t&<A{hFGcN;^G^!S^fRj4l@e7pBIN2?Y)ADzHui#%xp2IOIF?0%51b&A$vc`P@6=nqN_|m21A1%KFvEpETl*nQAk0>8tXVmty8tlXvo~CSo>Buh5Zt(jQLU%U-#C%m-uSX$VZQPqa5E*+A{*L$4=~px5ubZDGwc$psGBgPzm@h_;UcoV+Af!A$~x)iIaPCu+;QriE?3%-xd7k1cHV;B{ag22&1+LTcxCeK4T^}-7bv!WgQ9&CQxW+&=xts`oXlX*uDe*Co$TC?3&W6YMU-@9-%9y_<XnVg8>-3vI9yZ^_`(-CW@z;%|nShKGkK@bYTUZaVD@_4Hd=Ajn?>kCHiS3dH)BH+BRfqhj+#G+FeP3KM-esq8l0U=ZO~IKz2RXxUGqUL68<A1xstwt0k}2P=lpf^)IpKeapxY32$7eO_}x&_)%`P|AjR2G&MLy;0^SHU5C~fNhL;s9>cL1XNI+GP@~B3)8mfQa7))ewRdshQ{w~KH($dLFL`|5O*%nrtjiMi%$fM%uc;m`kyAl%lkoN+JET09-!8wUKHqo&2$XU;k4~qByPNA0_Gd~DMLRoF-fI7bu<7A_BwPys(6}u?#sLj4{v2i<waGVWd}xXNk{@huqo~L-ad6M8waA!Nv0ZCUSJzmeSDee!2DRE+`~!>X-K-r=<+GstcnU7>rkl<qRRAuH$M`7~l{bu|%31Zn*s7G<{wRauG-l~Q&e3Zlkrmp%4D}I+_vv1L$A7+3SmO1hUIt-8j>)NAp?QIyA%CPa#CD-5RJJdElUu~vcE%kULB)J3zb#8=!dJHoXTr~snK(~yLwRzL{O5aMN@}=i*)e2@j}B;Q6=MmV;Kl_4=-rwuhAnL0+g<`ZY#D?Sp6`4fk8K;=L>kQt%vzHlzHIEsLasShZQp(D2O>oKg_y(3m11|pL;9-CoAb_t4+&*dE?V3HqV&q1N(Pgl=d2i_)MRR{#MJ7P*+VTXWmcgNyDcIhJs2J6$Dh+-7@|wdHNU9g8TUgPb}j045eFp9JT1%WAT4gQwCsiUh_v?)7-Qg#K)^az)=AKy9W1;L)pj+zO3UX<=}X5lS{n<#TR^U7jm~$wASaCE)C}pfw)7ob=28ki7L=x%A>E-s(w<qWH9yIxNd;-~lK0_L=0if`>`F&eDA`lKlJACgnQhMM17jB=k(18bnWzd?jv){a{1IEe48W?v=uV5$T`Cu22AwV`FaGY_=vKaMymtu9>v)k_pM=gxGFhWkeBY~J1KLg%#lEPdfC?GfOC_zp$D9=?A&~%Y85I<1zT<U4->jp&&H3@6TaaMVNi3Oi>|VBj6+xv_6q}zYuq9BC<Um|nAB#0{*4E<1_XNr`?mR+2!v<zZNtuXPPkgR>>;bhFdgR{;uW-Y@p0JT`>?D&ikIZurk$3R!SFx-SnCtX7g)cKL)LN4a%<_rp<=USq0`XtOPoj|!HBEUEouKn`OaDC;;mmj-2vFwO7&!YeRL{kVl#P2pm)BtLW1;m!wZuENIAU1e`x|_o^qyGI(|aBIREZkMX+K4`s?*!~KrQ4KuG~UmA`6Q{&LoQm#2B1Oj5-t9t*VmY(JOg4uc*koKH$JG+o-kFBR&J(er`lFyk?`#PL?zDoAwKA*P$Nla`XJy5m?6;hFJkMUW1mK^hi*^wFQKYbO5Y2Ks^(82-_L*i_?7}6X#-V>+!POi%=Y^bdV@D25!-$>Pfy<gAxsyHH|<i(&(c$Mvl0p>5)w9b0no~_~0Z&;7rWO3Pm=)SJu=4WYKI!<L-tMD-WfFW9dQyyUn4LFmc)#z-%ZjuxUmdLvL|gY5S`19xHi4mVlX~^bm`j;t@NzE)mOGO>-1eGxJPc{;V5%8*#Opd;iyu+u@2U`PK!ACM{j<FBC@Ap{8;30^T}{Tn-A1fftZ%)UpwuLPPCY%1MEH<Pd;xuT~l$VjlhuNfCk;A*dO29$>H!C%`ej*fI;sAnsdcHjW2qfXyr(a{d)VGp<Wvql8`ymn&r^jrE8_eM-bp@ESTr8%4(@MIuao7-B3Mz-A<3tLg$5*BK7s+<y)P1XU>*uy7wx26mK>g`<bZ$8Q>#f}l*58_ZP7I?*TtwC-{6;p(Kcw5Sl(20AIWW#~uQwO-rs9SoJj01ez5V@k#W6q!&q74Nb{!Z#}(#U|P<r`DW&g(fzH$v=Uy0?xz&PLs=X>wAx|1LG2Fy(_n?rd&D~os@Fb4a}E>cCoobfsT6su0hzq@7q$zftonESLR={XVDD=Bz*`+dg^#%Y<Ui}V{uM_;VOOeu!M8>D;lW@eFP_?f&Kpq2*3sc{4&o^KXoD2C(uOyipSPo7)wW|Vu%a*penM+;Im>t5y-rR5O(S%p?(PpX&<lbmEW*Fdg_Df*h>IF2o2}NE8%)9gaQfZn(Txy%m1sGt*~=Py<A=;4yNC}alC5O0D!Vd#Mfjmo?rhKnLTLD%#}y1V%j#qjN>W1=pSSzKBBp(ZyW;y_?>`$)md<H>5o<0sPNKoW@>n^kH7xSE&+F-8soV;A}iHQsDV6*v%~6#S#B`n0w`M^Y7}xW-Q9``bZdOtmSQd63VAq|Oe03Z91MwQ3soKySAiR*^#A6cjTrf!{@NDsyH|j+2#(VeZ*?I5O45VtYwXJhVla@e8COe@K%7B-7B#mhkt{kd&E0``9t7v92zl;FIUT!?|1T8ngY66r6TFC$(OCo<4gI&imYaqYaQcyhXY^et9FC}XYa79H?S?19g@S}Pg@lpC3hHXreO1=Au;TctRz`O0%O{c5$<k^p^DULT?c0wBD)ND!(2IEQE3;pIZE9JPS6Bf(`Rhl;p&uw({IU&a?8c+okx+*)s`<scf0Mxed|9&dQq+nLN2UT+30aOzRHA0Ei{Q5|)M43h|J;GHIiOTJ%Ez;2M=;H9VX#C%%}K1^m*1YjN@pW3LZO>jm5X97crt@H*Z96oET07@<3H6AZqwP7k{N|G8#Kcrx)(OsY(p%Vw5!_Q{P!^0Bmt6HlI0_03+}h=16(fs{M9$;XKibwFP9y@E#M4O1+O`<?8XSo*sZ33<nLq^#W<XPY4U8wSUVlmVZUEOlmpu=W~(Gr;@TBY{W{igd@-+~4GdyLlXPOE8n&Ss!rR{Ptq9*ZcGXyOQ{6dSlXTUnuUhbdA|NId<Z7|*%El5np5Fik6T2L7#?gk`U!Y-@p@-tc{Lh=Hq}f?5%yr~J6|Ppb0RRoIdi^lg!WZmFNL6!^r6IA#uU8-w0$N+X>e>rDmDkd2X2Jmlc{EX?bpUXo@x2PTadYuo68StOQ=km=-5KbLh()}31or+{b9O@zJWxm5=ZXGb@ORJwjr0+6qGn2nNOMlguXT<om;1MwK&0?63a0eT-3D(RXK2_Zlu7tg6@*)tfJejcbP1-xiP0r^@*${x9qQo*+{{FM?NA=%k4vL)S1a|1po{GgOd?=P%Hg~-Ax;E@I?Z4#R6A%jC+!=Awa#v0b}qCsgtMTk&if|)^YX<=YK_qWV!0A86&6C=+#3{zo~Dm)*=}b8mQ3z}z_F5v8pqYQreKs2CJ0P<VOs~@^-r6VoUoD^-NUY#5rT+IJDrr&3JQH!D%?&R`Bik`ZM$uLxq&9~wN^P|)EILYjoZ;ALs(B4v>Ct>`uJsu$00?TRwP3z8E-ALJDn)oZ16hN@Ctx{z)--OD-`mGKur@sz1p7j6ELL_J%ZXMqF0i^yP<bWQw$Zc>I;B4m3u_>Y*-(1Nab%YiHnHCtQPg>on*aMqG@j>j}ae}pI}br+~4ba=M-@2DyCg0M-j`mzDpkGiJ4woU9j*$ei4}SL4xq|5jQdw4ZDSYA?HN6!-%Y6ZFy@f>?U-z(kq!^SY(D9PLz+xf@qE&7T+pOG;9rUOA`O15qZKW@_zxyZMPG2^##)#pE0mlgItl7!jtdoD|u*Oz5|f6trDQJm_w(ULVj}CQ$j9&pE}+`VUl*Xfwh^~+)?hE7v}sbxc(&jeusxBwSqbY*oY=fsCX@-+obn@To54OR7^WeHtHCQ6<<@o9^y=nRceGrL2ZKEd(X2g0LJ+Tul186R3-{UM4ObX7^{QS2VRU1->;Pv@^EnKq$9r66(e8~Xh_;TDab%^i^pWvHeq*mE?VM796~X7tmH%75CuJxPlZ+{6%9Qqcrh+vd_5m<#>!~ps$x%zOP#6^?{Z$*1#?=L5)*SkPeIkcf{BF_bNEX6@$EmpV4x@kq?v*WuAF9+R(?va&o&0f_*aLF&&o%ovgzDVZTqVL$p*c2rJ&0u)p!h()9BxUJ80;ke($YrHWC<P(z{rffgrZFYE5V<lDjq?PCdJH%v(ooz&wIX77n2PBsN+rxVG5`Kmd)V4YU_lttIvYR6Jl~kY(TNjUCwdG~Lj;bU3)41<I8wAPws~HtVeYz9fsL_iA3WJXY~Bbzvygi3+{0QET$XR^h=8HPFJuyU$SmewUc^30FR{Izu?N(uWIFeE{eT(WCC+ywS$|95Wh}9h}|4iJ>VJjWei;)W|M{$r{jo;j-r<1$jYJHpG4K<ZDa%^M?Tk$8=C7rlP{7Fqx?mJW@cs#gwF@(PrpJ;Gc~Uyv~pe`0Vbq_+W;!-{Wk3^OP?t+9@(Ih>kWGpPgS}-kheTk1%!=Y)eB8%A2mFpktTIiA)Fe5R|gr5;`w(2rabB20^5H*Yl9Io22&U&c{|<IuC+gy9>+D@gT0JUy9-2mF3GD#1Wx+mfz(_x|qR3^DTXt{h!nxZT!EsOyF`~!^U+N&H1w8@zLCj8zCBCAkwn=__w&OY|4(CXZCQc&;Ce1Y8o(eXO<AG4Y?X@G6t&ZDjwfMH$xehNi*qteh5EJbYbNOV24Fm3s#w(dbY1)@yw`xOHsSvHgaM{75{v}2YX|CS4SWd-GJq?Blyb02&e{>m`3MAl%^9BM3oiz9y8wg@3*_<<WjjYzBa={H<=K)QY&io^0*Y0B4Roxf=z_V3o%P^|MDw{t=Gua$~<iF_(Et2HH+IzykNR`Bjc(|H8EJkMOQ2~>6+~-xs`g?3N{PD_iW1Os_3}K%X@qEun(SEg|-B9{GQ!*2$5gS8r8==zhciGaD+jV*`#y;5vAgZ@_CX`q^T3i@-|4)AX^czVnd6A2)loDXlxpStcia<#2)*u(vY?QJg4Hp(xBE*;(9r(lZraJOnvx!Gk&vGWMl2oT@I!#hjdE+0YH;2_jA*1{$ER>cd(=Hp^HcqFIDAL9@XYT#+SNoxWRwW?a@>k@s$btawV?@4=@xd?<%W1g7kM9*O-+^DbvDd_3)uSwWTvy*qQ2+3AQx^cmP^B*|Fe7mKjI&40fmq-RNPkzo>g*qemt$8`_5#0REx{nSE3VBwi)Cw6m$a`nv-@z!n-kc@v*TgI964a4hjHh!4ZX926j1ym!Yro^~@m#NPw@VPxwNfeIrB3*fC0>XJ{!WNaOT-{Ks-860!s>Bhq4Zvp}`O1jQsAk$qB0zmw6#8NPSmLw5nIMxyjcH341`2UQbX54MfI*RcY9+6Qm$@#Jb&>+&igE;@&1|hlxIs-`?lM&~FZ`};en02fRm;8bD`c3nwlkzuS5pacN3sm!^c$j5a5W_O#>7MfOD`Zqid5Spdn6?r17~yOc(U#yW;MkGU-Znfb776C0>`&GnS>C{;7C1PSfA1IIziObRhu=}4E?0$FP_u<f@`g50-Cln*v4>Ou7%D|dAi}8~mZ)u_D@{@c6)>5ug9Fg=yhu?ziZ#;k+_7k+a0M}ijitbgI96<3uMmO#!yl2g<H9pF3Q06|<qZRD6}4Ealf})1<YMGJfL*(W*T@Dxl`d3>Ur<wgqGra^4<k)0nEeRX7n3f}CS=H<&A)hH)}xRHr6);@aY8sX;5b~}2m>9yv-}SnBFuNFb<!!9{*LFrN%8$+M#PlGpash1xac>J^frhDCe?B#WXZCI-ZDL8?&nqPB%C`2$k}0sJ4iSE9MWJcFV{6R%occ8AzDbsX^Ji2hYA@tg29D<U{r7xgbSB{H97A=lZbQd)@u15PD{=Es~Dttg4BbPiKarFH1Pb4GMMq-5yS0_y_=D*n&8e<aH45=OM(o)cLRFEAhFG_3!z-~0t2k<N0YL8rW~KlQ7yWvOU~4ZHJ*Y2Lc?A7a4^4VB=yB=36w0{v0H@cT5h`?(qlP;jrmhpqezWR(s@l8hu;=Q=Ob@SnmHSqBl>=-n{3G7b9Y}|39&de(Ym0D1IYVowI+@h{|tSWWWR45M4as22tA#8I+U)BO0)g5G6R}(#v6=bH;H*EEeZo@=TUOfML`&g!FXYI)I|TZYL8+tvO!kHzO5rb$YDQN*JQ+C1>QwRtxtRs5lgFpJekLi!iJ((pjw5MCZ`#I)+Gx_0)u7$;D28&+(#ymnLDrm)Ta1O-BDgIFlo1jCW0VAKw!-HE~_^GgJcwZHXD`0AGjn@4f(|stGGA9PN`rTeL2|O>8=%m@9O;rC`_ncAK0)W%rT<=;rqIDc?+g0hIhCg5Eg<^N7uvU2)mIKwL`YL?cRl<hahmJ7REy9YI2#!)jWs|<bA+WhojBdIbkP(#4U^)dIDy79{heonIT&JaeRpJz{)y#T)4##@)&&)jt(@A2lUHRXw4^UgN#8q=(4*y)DQ2xeD{$&n0r&C!Z4bKmj9%c{SkwHmV{-9&6JGWKqP3q_m^L`iI+>PGujgI(m}&3^-PYrFUrzi?DxeV`CJ`%h3-i=Ko86Q4>+rYPiGHy+%)Pv#@;fsNo9+Jd%cFSt4?sv046wZyJR64nQ77rzO~WKYa<e*U0^ji@Pl!U%}mb-kXG9;)$ouw7uFaPdYmtLM%#mo>tM28->mM-W*uH!ZT%fea7Exi->px8s^C~sp-S*uzpLYMR0kRI%rg}+ED7nr;<Y$LzO^_1MU&8Zx|yCJhrXrtC7eGGKfF39E`$q&#isSb!l`V*GVPSuFchqnoe(D*V+8vtyKFB&;J=aY)8g=>L8#{g_c8xsc3s6j!a$v7clnY&2+*ahc*n4G!j;TpqC9}FFa-Yg%HLS?MLW{i(mE<JrVdyJJgdY_Ch&f$*dHaK7LR7I0LVm9_8l?PhZrbC0;}nej|KV&g=ll8-~9cT#!k@b6ji*qvZa)ekHfq}1`fa)iDc6pTm^r#s3pM(l#@|m@DyYsg0L*GGGnBiCZw)fv9Z>cq9R+2($R)O@pjkc-aE7MxM9N*eWx;z9*suUOi%1ua{bN(VS7Dt8d)X4E-jj<8ysps5!CeM*E>G-mAS>Iua4wYard)(oUbuLDCG!PPEIvPQDYPHRocOmD&s;lHNpqEeg{7f_zGf7s?rKO=n#}5le;_&G@AYJyn9{vv?_FIw8IH+y+W_!*NRH9Pe`AaI8?-d)T+WxMt&|LG{Jj5J8>{YofHZ`1t`?jiOH@}BJaw}cy@W`iia7aYQ^^d&s?$KrEyhS$nA4mujbO$ue_L}gwYA5T{UtTrKq&{6=P&u`WR674dXCGM*+_sR@bYl;W=Hjzox!8O(s07G0k-QD*2*v@G=7=3#@o~G=oa38Qwm^kw--um`|y2n|)u{Z=Kpsk@6E!c{GIgzy3k?_fsUKqx6++r7jxpu}%sxU!SJK2ce<YNwF;TTbXgG=kZhprW|z@@cVf+84py6-}LI7MtT%AhytMe7y$GW?1G+e(lG<})(ii;kFS+SA?*OkwrCMek>OeX^P=ue>88-wY(7#{Dk%1y^ykAkE`?7m+uc^i1*-^f5}&7r6{}#UWXJP09Bf~LX!)6<N4V(QJtVgu`zjc$43T7#)cJ6K{?0eid7>NS^@{2V07VxGw3^D~s+^U(&?=Q1>3>XDOpKM=FL)}#*2gt|!;VypZ{N;64V?;(lk_2%yep1F^|W}wa?sAG6CUkA8DgW_1VNc2qfd~GUUmvtzG<;S(__?ivb=A3L7jkEnY@Y=I$6%TbwlBkaofqd-JlYXSn<gB9$jgHp}5tqK!yj3Fb&cVa1<tCQ;k&19)KvDk_pxy&%;d0vlF|R<SUdU%j1Lf4?*f17VLQG+~y*c8A3G#hFdM9nH~N%s}7*=>e4-`D<6zC*rqP<2;$QpgW7avs&AmuC3JU$(1s4|<RUa<B>;v#9mt3U45(<;g;|-rs=3X))Toc>45<4d?xK#FXO7V?X)?ab(eEx)GL>f`Wj{jiX4=b?EO1p&i2NW|vs1lY-#TPjHEXwbb0YP#&>nhbET9R+Wt#yqJ0JN3fHwqaYyMl<;L{~L(!+w{U>pK7$Xb_Wh{8$=vyou<Z&2pJC#t$Am=7FD6@{!a$rf_iX9-gF?7i%$?8zc<<E^lt!7?DJ*9_!BMDKfXG4*=0IO}(?X-K1=vU^LN)Ql$n(6u{R_!^i{Ml;4w2o}1{M`mCk-rFrRAWt4$vyUb>mT#|?ubh^kpp7*MViT$4@pvW#O|~5Z5gR^pgPTOE(4I;H@V+SrNR-+JF*A=lzwPS>@hO(TeTz&QJKe<paLG3Lo~HiRdVz8MJRn`5X+*HaZD%Z1PA`$|?jt=?SK<Ek=7G^=NmaOv2=F{S<{O<>wU1aGJojY2P)FY;U>XvyTkLF&!B$-$m)=ps$;f|@sSg$2WBxP+q>43)g#_`#07eBM7mJZ_Fe5D8h0kTLtO`Ob3S!%VG+kzqIa{;DmHA-&kkcFN`Hl@A8=%s6z9|vPDN-JD7OTL|(HlM%wRsT9BtBaf2G}H|0z=6=D{LoBr)lcmVJf{z^l4k7vay~A1d>|_^e^(BpIS4nn8O5Q8(7VZwevJ^rVA~}i^Y3M;6k$^=J>W68e+6WJS<AZt&r=exZ7~%jlI*EP`L*yuit>#UbcZ-Ki*-2^<}Uh-Myn2q|7uVA@e=q%U;<u!Je+0-`>`ML2AFW9CXdO!E?Es&n#tMlnx}f38dd#+0o<+WVgGDdpfsb*at=k8;8qd|L)=OV50kL!N<sB6JN}Y5(7u{Rf(YV@C8Ks<Wp6UE?cT<o_dK7Cb3uEi}5K)lQ%(aWr_{>*}*RSJ}yy5218dwW*C#4M!9~QTuk7N`Ww#YYR+zhDd<J<-xv!=L6iy?3CF?y$0m_uVfh-Suio<IE*Yn(O^hTI_Aqnm^bG)m|7`92mOWQ`i`usnkP#0AZf%JmFmqF1B-9WERu96`2olJ9IFbS@UoxVK&(Y#b;2zPJ44{B^Y6W1%vE+T3pk5$at9d~y=={z&tNGjO5sb`*3YuJkJ}!AK#N@SU`Cs{77QCM>@%eW1!83-Fpk`GHvO>q{wo^oquRPDKT(SEKcp~sND_KG1_m4G~W9@9LDP0v*7J*p%R!L4qHQ6<17g|VIei@~s_Ap$pu4ifW=aQCH$-y>K{bkfA2PtQ2qd;hx4XhDIa9en@pi19in=oCY!B@xdE3l~M2ExcrWR1w~jg!o41?Bd_LhKLyT6pGYr}XReoo!P?GTbwxjq0Ofi#c!Pr+#Rp0vGN^+SZ#tdR$Vcx}(sJ<e~tHylg`HMup;$ZwBaU$0;ir#inQ-%iJ{vewwhEqQ0o7ZLB<MA@$6F1p$DDWUXFpog*J%_oARGu{1GHCrRepmLE=}QVJT#L*5!$Uxc}CGEYzhKKnT!YQ{R;xPuP<6Y7Z&I{vPZ4jKd_VbQDk?DU`QInG3iLtUdKxtay975qLvKm5fX$_5Zd@her>R9lqlbhoxV-6I0}0l<RL22Qn&J_*gCA{`?igdy}bMn0aAVrXtEd2>_Iwq=1TpW<b)8m&z$RYsRua;(Nqt&uR63&Gz1>!k(wOJ~hd_ZOhd_=KVT6#$s2f5lon-SOijoeHSNF}ce$;6!m>2UG0tiJr-}>=X=U5a!-{`c!Q23x=3JU|S6QBQyS+c-1TVqAx@Hi#5ko01#+sFHa}nK0@>!2S^`~$~S8eHIN9ezh`8{eKhfMrP}giMip<#`p35^SmB*oFEDhu_bRhEBZ?NpToJej;V9-@f^RQ>FOM>MV?i*eE{|^}QkN6%2n*Nn+12|^7mZ8*fj}@LJ<2=z6B0wE14repD|3MNC7s5jTOf;KSUd&8f5@`|TOmQ;Xz1RCSXZar!s$eAZEe3?*W{@jgRO}(a?WDcAJ-Kcs))<f-HYP07bpW9^aW_1LeqI|nSfi>{ywG>N@Nfa=AjydUi$5UgwMGK?@n%lOqo#y@rw}luu4K&O+9=%dZGxnQ!{xdQ^SL*cN;r_>3m3wvgMs-JR3-QPBQ^ii`tz^kJtba&!jvrW+hua&UqpqmLG=dNh!#)G@b2L+;7giglBFjCiaY){W*wX=4+f7kmYcnDSX>mgrnkwwy=J6NR|L&xNwCb3b_%3`s8s68Q>Wt;t;QHL_67AS9E<laWj|4NbN7T0ZO$d*52AT27R>&Qp>6hAJ!=Lncr|U{bS}A=CiVSm!x44WL33KXz-CmqN_9Do%G#Lrtjel?I_bzu8TH@KvO%?v|FuvyzphDr(BFv^A=Jrggk_Z<3Q-&vd|PvA!s?;sHCH@bQ-f>$yY`bQ8VM;8I+avAr~7fp;2VP&ii5&RL1~8bI#u*pCL&@rla)q1;nI56HX*fMYxVh)6r|(Iv0d=QU`%ka(8K}0F=GHx1Aj~vCr9s=sGgXTGVV8z9wYd2#QMOTnwzp{zf!BO5p+|-9<4FF|5LJ0*Wny1vu8mAIwyFo#?qFXAwo)7C`a$q~gS+k<*zCjSjn>f%G1fz$NA}1XHflgg&Vx!~=`&HKoP?Xx#j+u<+fSnvTIlt9ab@FIJF>D9{ugGPIKcl9U91@1F~oJ|R!i=AMK){22T{U$YK0n`A(BsMmLh-U|izt|rrZo|wPK{_6vQ*ZW4=0kmt+ex{Uy$`E0620(BUKWQ}`U|;G)B?^v~W`$^xbrhWO0;KTJFTu2*7bM_&m{-;gD(|QpMk%WbL)31l;9U#2C%k>?d(-zTOeT+0BdOS50}*c_M;}En2qRE(Y>#vtoHhd~WF57Cyf-g=f<gdumpS=fFIY;_2pu4op=c98uMDlbqN0a$#92&#jc&M1bxptxp<-WIo1du565bd|f}<P@*X9J3<1q@c`f3qYl@|I-V@V_REP>S^Vg!a=PMz!TsKHxf;g5e)hy2oC^NyEnnPuElM9W(D<>>_jglP&do<{B-9r3EW7^OE)i$95vNC}K!*Grb1!l{7eitG-Oe(I4quXOApHxK62rbt+U7mK^KeqIzyUl`4tT=By%v!2<DL&56U5a<7QLb#Q<p!w2^sG~DoSahr^_*xDa8Of1g^68>*yi$YP8SZQ(<LTB0e=&e#wxh5(mJ)ywOD&0o6*G^Byu!Ci-U7MRYzJN94CHkN0eJLECq|ybjZy^WW%W=x>~0Nb&ndFa#4bq!<bctj{bX+)hNR!P(`K=YAT0<_2}qh7l|r%+ZH2n9MTy=hfa&%mkG!dLBPE_}&*X6jk#m}u6Uik*o*HUU*eYproDA&qgIHnI{qm92u1wx;w%WtS2OKJ%&{321{Wua{OCkpPzyAUq+pKLW*Z9sH|MA&nE!fq*)!rM;$i8&~ZG0eE)I$w4l|EgOby|PJ)a(Mlh^&ge7;`i)FpbztEL&oXB^9zPU_smlom~~-6dxT<BSiBneh1Y^dF|r&D<@<)bu?&l>>gj)`fT);zsEgDkLX^Y3*hf*AO@ddSul_Bp6;z?#h7~5tO@do<Bz}^iIh>-EswYQU9xnA3R%*aba?Ah^Z`hCcua|O1X)tbI7?UclB#~YLuFhEl)=!A2Qm@U*f(^Pv*;Y1DmoR(DWUfi1%p-8cE>0JJciPi(ZXD-ncBAMBdh>gQRx6?Vwt8eto7SlW<2(vQ^F>~{f@a1J#wGh0fwQ-+4hhmcQLffxR(#SYXzy9xeINILE3?U*?8EPH|}f>G{MPD#9>M=>DXhB4x~5gg4wFwNJ!1$KfG9gWf)g`xr^mqCBT$`WqpcysO0ux=%Jv|#w}^*+&f{#A$=%wG2RsW5LAhhftq)_t60`Vhc|Ey=H^=82E`GuoC`Y*9~+0Y<8~JJygdxW(ZC}{-b0j_!o7I|J(R2}?#q*YQob7GeF(h3<?O}$!Ol_hgOa+qZ;)UW@wev(_nQ6|8S^3)0I<u+g1gFZ!+fS-Ew%@eGl9YKn~+MapISV8W2X34$fYv#1+8T*qx=?XrpIS5QBdBbhe0ucBqDCia8$d|%?U}RHj(1`HO#j%LfvA01KWBTV3~;34#WgCZ1E?P4uwfr-zloI2X9<PoZDEh1=hdXQUNi54Dw}vW2VYJ!~LYdpv&GZk716FE*db7@o+?njZI`}(ycSHu&-_3+VkvR-%sH?f?iMbB*?MN&fP>35pF<~VAcjvh=U@T|8g@(i`{C{FaU7a-Q>?|@d?0!-OS*SaKiIcpiWhL-3iFlUvjEm4CI73xo}y<#5*{QTN_}Z0wUn&*@K->BuDcYU=rgWu>Agr&>;82e<OxwU=rT#{3Z}}S2Qs^Im_3bK``^|MYj&8rXL2?Y%6r`7Mm=>Rot?>Na!t=(@IFG9|@#(%@ImSHHp`?YY9NNfVrwgJr`JpKU~C9UD5LKiMHK=g)MtQTJbwH@udS&5TOg1@bt9DbMHG<$)4qGYjjTF?ho-}G1vWaViC9O^zS*c63L=`1~)j1>^RsFi}a9Wi7TK_`%0cDk@Pl~6CVeG_y|6NuzFxBmCbYb%AFzUk=C4{s2``=VTPIB$u##-?d(_IyqPFa1-tCKc+wAuLuvV5@<BcnaH<38G-arp!#>Vyl2kB87F-eHWUWTOCH6Iia444|w+F6bQ78R)Gv$D*M5}O#Qp<X*RC5bHJ~cs&qf$&MJs%FyiO>)PmoWSCPgB+r>}H2Ai|$>-0>pV{dL~)q*TfjSq5P*Zg`Yx@J(tyq`j&cM(_xn)r=e82AobpFujwhIw8ZsESskaVt;Xnc!;S`q?HSXzBx(?xWD=&cGy-YHEgkI)CaV@BRaXTO`8l$SV4*q*fL;Z3wq{uBjo20}n!+L?55GIHs#cJSRZRY8D{F`?G^~aSZ*ci+d3CbXn1c2PvXUvD)A#9s0>Emv;~0Pwt?i3A&P6XcN8>&@oa$$Of7sREO7p5w^-TcLL{QojVTU+X&RW;JJPpGhF^tRS<^R{b0izH1vaHg~1<eAhk`SFhJ8-BpyNDpN_a)=fCP#CKs3Nfb{*M21wg_vnDKTNsYvV8JD@yjc>F<fF8<7(qyd!`;<l)a7nAmjypQ|REN@_eH6+%-EeToR%wi}XLazslMBekA1KzwRfFur?6X#B^I(rMKdfoO2^Ao|vYWSn*{a|H{Zm0Hvo&9^<SHuA|QlwF?RVCN461ezviI!2PE2y{&fNnL-71I<H!Ffacme9p}dIjmbDh+PN^ghjlmN*d#g20{l^gvVe!A>3dmn9U>X3wfos)dUrQ5)7DXS;`fT26$RrdMxQ8B1@vb>je+@7-&G{Q`;CUE*%g`=JF9iqEh03Z(&}ub{eP<&F*aAwcu<qxrkkK^Q6#`?)evs2tH4t4jzFJ(e6Yq6p+%@@6&6(3_}G>%ywf5Pv+>TcOV7a(>e1)W1vN4=;-62_TC=hsK0fsR7$?HpDvLm+*bX2vQeZ?&J;odC?Wi?6HNN6Kd8rv23s0+h3`znvD)J+XKh5o(9`h-Eq2ZFu0PlT8;)W8`Li5%PdVMkKJK}=4Ag#sM$x?EWCZ~$zw43Z9H>EtJs_`1+oG=TcJL)gpYE!pQH~VdStS%NecX7K%R+2ISJ_`7_jrD|cbn7)P({s0iq9l!&7Uyec>u!X&q<7&1Vfk}ty_&xhwPekt><ylFG?RP1<uTPGQ4q!%_?O9J5p(RRH<D17!;}vfdM<1!8R7-4EZHyy5fi(RFnQCZjSBXDP7IG%j+89fT@8`zSqF#ZEPwWfEi`oV=&v{UHmB+P0=4l4raoXC_Tk*2xtSQ#teo{lbH!4gNBSc&44yJmZSe+cZz`BKuWH7o@EOXo>1^88Q;S@0ZS5t4?@Ct=@^V7UWJ1`MxK_O8aVe<6hZDJQKI(Sw@$e?Bo5UA(ekp<;tAbr_xw<4jo~QwOTV`=nKF`?QtLGvP#j-vNkdm-Ok*ZQs!)fKLJ0otDuE8mM$F&Btd)GCnk_mzEy5u;f{p~-&|mtlIxWWtkws5Wq-OJ<5m&TZv*XE@Ev$K2#%))rzm?M-4Z0@1B<?{ir!0fY1K3>4A@V4E+L(;&=}8XO=o(l-nC1Jo%!jGuD--+8S^&c!HO>MURV1Xnt(p;%1DwA-q&c*32+WP)Xd#d+Ct1~UAH6A!%|1ZAgEvk^5UwA1EjJkPi$+BqLzND0BOmycPRlXq$so3!OaG3f7;oVM!p75zX|U!KTY*nS*i`NI3W9&71XUO>2T3rhaJFrtOw@>DeW~^k!`!YQV|@DRROU`>+vOAjC3xFqtprzMwj$6=K30{Rctj+bnSrB=BzcM?U8V18I|E{nU?pT{BO4;$ho@Q^Fmd%wJTrvmq$d)3)Jwk<=D4CwSmOY{Cl`t-|9z+M>x<{a_x()2&oqf^X$$Y0DMWJF=P;f?cw~Et*__s`((Kz6CV%x88EXQFsn^9cEg=ARFFNDF2o~5e^}vTE%|RIMC4Ou`U|OVn(C6qM41^rgG=6z0yLAA4`~^7+@dz6@we6vvHlo<|Bqz&E40hcr!#M{_TGYjRLe-nPzwo>wFL$f}k0L!2OH3ty9)|*&RQLeA9fI+=NI$dC;<~m4cG`fCaa9wL&^w0w;wK~0?n>Aq(2(mNy2$mi`h41iC}#kyc(|~LnWRTL$3S_J^O8DOJ#TX0rY9!sF>fp%nDbw~chvu|bbVK^L4hZZo*;~ST9LcN{|q3b6u+rJ4!aFH$8UTKfJTkXwMNFr?ULA|N>4^DMu3tul%i6SfAoR}z$u{-im`4&0GIZedMf*<miX`IyTvOEMc)6<3VXM(7*k!|CrToFTFNr0W)v<nl*o!abLY+CaSstYsm<|kC!ZQm6Bu$(U(DPOq$QEYf_r&gPh)M<^it<I*m{6c#Lr>RFu-)#ZE?taJRi4mpi_4}wTCGIYeh-E{vf@tqzEgnJ(|4Z`2Dd!1-jB7gUw{WWiM_|3B*UR6U&|q+NWaFeiRg(+NM|vrU5Poi_1!HU7L6f3<YxLN`A)!bZi!MNv<m0rGyYaD?xJV2X2k32P>3GZmbHT7y`nSQA9p)?RYvPYSLY64{HSD`C<M~;!%xE17qrRR50H4HXYA2QCcWv+XRCO-%go-0M7Pmqt$1@?i&+Zz8$TbBmAc9U>hkUL9EiFBFKS-J_)#&Y9lALwl|?9RPRK|Ae0r@B|t_HO^Ez6(@H%yX*b(xjBz4ShZ)jY&>|hv{$4V8jMi3tKU3to?<!eZv*bd#&Aj~N8Y1uQC+#Csl2B1fj+s5%%{mTrYWyp7qF;;|$ix^uxG<??3^l)#UspJ!*900H7Fa<LNs5vKMZjPLFaiKp1Oe_Of@fL)|JSr_do?Ix?l`~d9~R>sssCWLwMLLI5WXTJB2qS5A_>WW&Mp7|r2tj|d<8lMg#}Q>E>d`4)ZVVf51*U4Nx{`fCrL@|bWCOa&M0>`CQtdDXzO`8pSTE7;UiMW%y|0TD`|B+cn@*NJPrl}rOJqlV^A`57!X8?#0m-p3_uAWXwp-gzWX`awohsH?yO&;Ow&e8`l$KjGeSv2iM3L6(vfrPNu`Z`vJ>W(fP%S7@Wcm8i3r5M`L~7?!=YMAl1LvLPNJWVS>E0^M|rcoI^GKxKQAe9%8OAm^LUS$^907L%18nrnntK>7@-}wyRX$}YuT84?&RLcb|dMhtDmWB_jy@U>@LmfWiQ2s64O_0l(cqgbW`>U)s>iYHzj4B(@u7>yizpHD#dK0O*+ajDz__e<*F!pU}{Tyb)zUJ8gbjjn~P2>P|7SLBpk~&;=+l2HSDXGM$|{d>mBt<-zJv)gd>&ohY!)Wh@~l#Can8gHcIo!S=1zrrk+IIQJZur&M4e|rPkh~NXpP(`Y5hC7>;s(>ieS8tk*Obqj~e?y<g?|%;{kCI{u@rv*Gip|J&Klk8u~r78#$`D45y5(D85`4cDpmk|w!okUl&vEK2kES!faBkhqv=-l%U3wblpyZIb1-yxsiWIdgx(<bVNX5@BM{fI)<4GJy~Q0)&Z#iGc(N5Ed}7U}C@o6o^Ek$pi)qCJ5009z2j7OcaP9L<&GKSP-EA5h4Q^fCB~)A`ycLkp?C(kN_cSV2Tzn0Kov0i9sZZ7KltFTm&TG0Kx%;2M?qLrbvUydN4%-01-tPM2JL@iG*#u)_r~R|Loqo*xPm9=E7Qgbvx#!v~O$W)>sh#Q2iJ08~K;LH$t&)<@_w7lTU;_8}e8v|6z{Ec$(<$@2RXUYLd);@Iocp%+PtobxzgwoEtVk$9`&zx8WQ$IP%r+dUxrQd2@E1h}pDf6Y8***Lx?L-ZVbPB1-Lr_37D~?j9IPzrWjqxEx>6vd*0LIa`r67l@l7E+Tu+Tx8B?A(zsB8@V)*+M?9>tJ<~C=8*H@i4cf-PTe|t<R@De4X=u7IuaYq0G0-w$Q|okD^WRE_A%nFpHj-ZteO3a0f>g@JlC|fw|zvD!Aj+mkOhj<2}L4NiKrGQwB$&}+Pb!no3BGwUB0fRE_Tg7nWEa<TQizSx#+qoGB)EXI4C}}b5I*P<RPM>hii;N#bPg*y<2~xgd)j_e<h0FAhG}q_z;L<iyW<`Zbk3M)r*sjhp6D<V4h0!2irw$+troPIxjmII{0YvglA)ltS#<GleAMh$P;NLD?!GZ8&e(IYsN8x!+8hai4ME%;+T6qZ9(ajr##wlTpZWMp|IKK_Qkv|K1FQYe(A18#&&M#6KSy`v8kub$jCi~85!Fq?P8yaE^7KVPd~<#htqe*Zjj@;I;^R09DSxuB^Xnjur$fiVZAM}8Q<CWx!spMs%C_JpV6?!@<0|ce3x0Tp$n4d_KmUj`5bY(Z9Pd-8x_;pt0n60eU5d*#scA$+3r9eeH>1o4tF7Pk&p!R!9z1Q!(WIA4+Mia*4lso0#Q&*sJlSVL<K&VivwLGBr383Iu47Z@FB99$$lwZ2(e|32oVNRxtyl~M1-ioScD}wQ7JI)Ae!Scr#iAj4;n-ZP69<4Dqb{<aq9V&9dB`(lUd;ux`AN;mAA^Z5NI4!0peh8iH>X~m6kO{#q5|BTq5xMQ`?@OK;~233t2)`H+$lRI&k3Nq754woS-0R7AnAo4bX%L1Q6)#*EQLHe?e4&Mmaiv!v=0p+iLy>wj2y*HKEmT91pZ@me|&LIB=}kq8P7MzeJ~9B642bqq8g3^0D2E=lnRR%C(ExSAG6dzrI#3WEdAJ<z{0uKWEsG&wv0484xhZfPe`Z5WpY<0x}?uov7m~=i+t$o+du3Ilv$LMxizgX-q(2K_xCK<AKWKjjNJWykwHbsV9<et)<43U2aA7^<}n_?0(?VXgbjIs~<-_jz5aXA}Mm|esy*KXW}<fsB_&zUZoo{aIq)sz1VawnuZsu(K)r8z3cQ7lT$C-7qkG*&S(@J+-%*j)en{1{0oYpBh)TS0uF7}2`HK~;u6_Ol?>sX&C~O>nK5tAOq2y4JcvXbJa_=1fdvdq9B8mW0)$k622&(5fCvSUNQe+Yh(w|Z83pF4GAB?Zp4X4Ol6Amffr!L&YLmtfrqj-Jb4}6vspfU>^US%A*&B<ceMb47`Pu6dTXxg2Iqd%V-&%53xOf*k)F!8+&5KPiX~9fD-NQ$*pYvvTor>?F^>X;0y>D;#QyH~r%n}7Nf)VBY*N7rT+|Q~-Q;B?UTh%Tv=QN6Y^9YaA!DewC&8E}QsE%m3o@bhMu%ja~+9xb;TW){MVaNz=YGaXhOc7g~66y3)Z{v<G5%szs+cl@x-<4dCneFL0c2i~a_h@l_lc88^(@HpDCxl1=B9kbx0K~P!*8Z@5kToq&Q~S&;4f5|d#QYZFT7J*P_<L-0=cc}2?_x7AUaKi(>y47XJ3^LBF*x<YT%6vCl1x(>YqGYB`_5+d{SM&(ab7~nge{E{U0j3lY&lV*Nh0Z7i_=CsX=`h35%xDL=-@Ev+Lk+DYyU5q{IYrS{Pbf=J*EEAjCgoC_+-#^^~^-Pu+N&MFZ4(vIl3B!%_GBe*>Ey$r<G{S)5qP>34R_7Rf;#5jg7mg#t}AD`^<!O^xYqO(NmkU)O>c;KVr(N27EMJI;TnM)|L)FN4hl`&wu1OxAD~JX!azoK8`XL<uF4hBh=w{JRKMlOvf^YiulgpfYCBa?cT^|kFWP@xw$Z7OAlM+7;(=OleO-LV}U|Cc6LiIsW;~JxQv#_sT#N5a3JU~-DI2H6jk+Gd+_01rM#aHMwIYSWPHcgY@a1QsmL;4yB$?zJZ7%S_`0psomxiPt9mUDv$17pI*wvQOn=1^c)IxEpSaZB+$7Qky@LXUy2{P1!=iIJ_KA5Hcdnr}b1pKDTD)!CLFaRujpJ|9D`qf{{`|VxS*9)bk1-WzuH`7`QOr{zC7y|oi|Y`<;UNelsO6>1D&c^$WZv?Ze?4-tI~-}J=0E4#zV`dK<#Q@+SN9wmM(yO(lol@<TWaQeoQk!v`TL~sI&^rL(doeWvx{|STh7`}k|eb)W*oLoT<RIj;W>Owy`hw;nq{|QiPUh{qbBqKcf`Dm+nh<MlvK~vvMqb+sxG(f-L;zETwGY9x||w$-OJM$t{&sB`bwu>Lb(Vrw`QOE()>9y{I!VA_)(X}u~9Rc#g<M4+j(3(*xP&g`fsareLtf?cHD2*Wz3?LIJ^Gx^NM9}V>bK0B(0>qSspEl(YJAOb4<R)@TPbdPfuqreYd|~XEM;&W~N$(!urBY3Xiu6xg``q)2KbJR78wu`j5GuI||o}zRJD0&dJQ{x=v<b$i;p82vp;v^TW57-MVZ!7dFjE-HU@V8ui#w*98ajpLJnf$R>e<(DPuxkN~~yGgQv)k^Uk}7JIq*AYa@?3Frc<G#?d)7w-b{;Xu<EN@Rp$hv+coG4?mRKy1}Y<@uLY@l@@jDu-EM&sd>;pFf)f6b6Vqh)7sq5|K!NxC(C$xR7yGSmLTP#fn8mQ!tT+MF*w6t>)0*o^d$fH^>;I01RrKYYzk=j)WvW9NX=`!>t=TWVOL;e<q>=y=H=rq&E2p6(!9Iyh~-d6U2oHgazXu5Qt(b6-@{Q3m+<6s1FuA9Ap7{hAKmbC!@i@I2scQL-b%ch~z}jNf%vQYY+_!19i;mIL)ij?0{@QjBPxq@ob!ilAMJ)50`Oqpb83=jHe>OOn@K>9Ds<hu*)I<i249Q3NWh`YL~*|0*0ehM@L5oRx~h&0mI>ihk-6cs1F7sD-{>fWCH;N79hnKPF+1}BeHP~bE*I_g=1AJDj>!7Di{tN5*1D{Rsk8uIS2xofJ{heLXgBng+-$A;;C>pv!_EK55#~2jbe`y5Hta8u-}Hz7}~HB25~%$YHgA`Nt)2*LZZZSn8sQsPCOF{ARmx|@>HdADxyw75QQ9x#|Z_2lfZ!xz(ML3aFA0Ol@FJI0#a9rKo}tRD0M6r3CH5YA_B)zN-<N1N`)fQV6d2w_`nH?2r>uQ0nX!)sX!m6B0dgc!BA;VC;}*g#c`p+K+uTLfB+n78z)OnO_mUqdu;3_DLXM+lC7M&lm0rY)KrbJPmV}}&%K%<XKSgfj?NiT>N4+iRL1I?Yb}ZxQB<2Ro2_$MRhM{vHioJ><^NF>NqYRI-s$@NYISKi8tJQ{!wnjb%x=BdbIHB991|hClxAE`%37u8Nte1Er-5o#_os|87IsntFb#KuY;e$p0S=nr&>#Ku+fl@kByl&2_?IQsy?X!fdH8iRoX>E0^8(dzZS9U$(YXQx@69gME{ZaT8Z*1yt9``$mHK-qN$L|e*2Q2xm=o{s{aid45)h0DjNkP@EKUceLj`~2*xJx1*H^}VX8HcP`HzgAi<s-2j*XZMvw<tHFn4?3exv5@A}cd;|Gm<^RhFGls1}$rGQqi<63EWF<3MYqf{VuS(4Z9jSOhN-X)5~5i?HOEe3GW^2v^sIxgg{~5>SQni@<0uN>N4pi}M_LvHr!&jG6g!9j0x)PCz)<FJu@`(+Gyl5PPZ$P=y2$mqr&=rF3mfR8LM!d~V{#%(`s9Wwfg!Z5yhylHyv8u+U(<g`7~8tR)F4y6aJ${0#9)g&+<sQCX~tgDV?mp9jbZ35P?+<MGjWd|0eaNRb%`qhi4{9?nMxr$f`hVJeKnaWlzJuI>6L<X(;+KITpq^Rs0yu0+3i8Q?_y)kVBSmaGzP3NFrHGMYpzO+IQY$~gaRi_gWBt?c(#{)C=QPca%Z@?>U+sQ{PQ%q<`D+OExHc&rpn@72Ga$1Gabso4Heu22LH2gc0dF4wU<nG6{eGEJiM+8lLPJ3bRfto+!N+wP{*{@PiUfr)4ysKQc)8Fv@CD9Y5fv9!h-DSFCgoWiAvPD_2?ycR9?Mu<2^3;@9vskwQb3NzOv|0%k%sbU!PK>^uJpx)oxrT#s4zUwhl70hjJf~?SKA3|)k$MSza8-0<nwva_6CJ?!s#F{4G@6!xINq;--PKi%i>((ogY1#7mA8g9(;H&P!Rm8hwWJ<rOT<_KH+}~6e@3naCkvs3vldXJGTh&!cmf=wSx$|ooRvkN1e>ooJ<teps8K8tzL54dF)iwkB=84XSW7+N}(j3#7AJw8iYptJ&kD#J*4URglDo{Rbr8*(%7xCKfy|=b&Q%p#@Hf`IgmfM874n!gb7DObVpK2RTt?~6f?p&Paa9FNbn4;;|G1s}71>zv}I`mPYgRiO1#Mkt7Oiad_xaWM2jb3Pe9bUZfT#zJ{NDxn(JNovv{dR2^4R&8syim?%b+=Udy<^`m-J>Su6d2L4fC$TmEi>F{`r&yvji95p-2)sD5R`zzq97o+h?uZwoW@NDv1mM}lto2VEEp%z;ih8qJUk%m?`VJ6d`>9{l!Piq7ivH#5<n50#{H6Dm<g0n4}+Wt;|<EFiCv6DizI%0JX;+q2ssxB^H30m<vJD(8jOX3t1uZBP^nZ9!VnK|fU<Z%?x6f|AQL?x2>SRqj7X0|4~t?r!6cvvKE47@SQvC54-dc~%K{5n<8%y28XRO`3{qi14O5+HF%@=vr3LhH4MEK8OX5jDaToxg6&pGz6aaAyM4<pQMI06GT*3dwZft01SZF|SiRxNE+tobX_Jw|U*AUe@5lsp1J|fFVvKV20+(IXHIircLCM&OdYoHH~ixM+xh|Z3bOl>UNZE7gqUD_NW8;#<69H#G|eJ*)%w|4uL*xE7;#8$*7QlVLq9uz9-dMq-q;c|MnSF_Z$nb@9tJg7z0T>jnV2lCZzXv(~}dAYOoePMwZO9>eq03t#(QQY=HnMyB&foTs#06_{c4NMLqO0V2rsDOh9FYy4Sqv9j$o?hQ(0~J`kGuwMN$nsY-IdC9SKtMnhjAAlb2`Ng+HhHAIuDi-62}>psOV+lJu59^PGlby9VwkB|OdOU<uH1d>#+Ei^oc{}(oh=N@uL1}mfyhQ|@10Hi8A3n{F02Z2245#jz5e`F#mhZq4Ik}x9eHiWjFAP{gT0(g0R|IEq``x!0S(m~(Odd+ME^A(@mlMLmz(n<PZNo;{xQvky>303X)yoWmqK38B$RzT$9;~Mxpgs4<K{}KcJbD3X6@vNb)EmzC0Cg#-YNFXn@mBU$I+mHwRWvRF<p${fFKotm9J&1#@BBDQkk;M`MWbUdDFSyJjT1Y8&41-0)fcw{cSLg;>OlQU(0r8+PKC`Eh?>t6%F^3iE`b*G|eJ(BeXdMn`M(sJ}D=3=|+yEzir3KR!kKk1~s14U>Xk2=YmqDhJzXv3n(=XH5g(_@Y>yo(#T5X{JXQQGCj5Ucw6U>w!A0)(b=Z@G=FY*ijm=?RC#N7jcn2FY2Mgqa-H9N$795uP+HUF)YcZ|M4RzO<Gd7WyXJCnR$poq3SP^`*Iu7(sNZBTx)6mKDiw?789I$&W4eyo%+q!llmT6JtHzQy)uoq3=Gcw$&pg<sb78-YB^lzvhPQ|qsTdI#$s^RqWK<ubC~Dc-<dRAlsb@~(JQ(ZmugjdeoBn$0EERWoTTZXy#wtK3H9z$8OYOWnY1{TcNF+#M?Uy1piKfXrw`Sbz)*7wfK6C#7kr)Bufy69={H)ue@?~ScZ;rT{xPIBHug@$0H>=|JV^>ye;?h_#WX;V*BV<L!NnD%Jd%JO?<E_E`fw;v*LzC%Y$)FN%^|_p-X_YQqXqszXu{T!kJay4U{e_vC*UiS$SYA^+jt2EOZo_tjZC8bZ@5J-rpbO|E=fRN>2Zu!m1vlk@K%A4=)Fu>0p)93k>u;+SGA!1pU3QNHxvBxBxYxt_aXLD-AJrO+ghgY*SsKv9xoR>uK-9nTXaA1sm{PLU+00<37afQKvliFyR34_fKxx!AquTNYp=QYGd$>k9-@g#0RF}i(gW4EFHx9$VRLF4fBG&{5PGmIhDAVAATD@YsxVVsTB!_eKWv||H+#?4EgoK-|NuCq*ivvyhnVcS_;w$ZGN(nD~xFv{_s7L$&O}OZ$15i{(Mg}vH&*fr)JWzlV@fcAx=QRaZIfPVfP{3!1T}1{4y*#W~hCWz$u(;l2mh4w^L1g8yo=}O$M$YrNAafiE4y9Y57GN%T&N&IvIIuJ{sSJk*WwGES$O6i=zo?Woda~3N0Du4h!$1HW7!yv!;czq_&l5pVAJn0VRm_j%vnU}XP(d9e4K#oeAQ%7;2mk;C0OkKda6Woc*!b|wA7M#msI<!tS(GyjKgA3O^By2Ou10F*{1J*@#Dk!<&hGvN)wXF(@XJf`XB5&I$Qf-M>8s_?R+h5@(*O+`xmJA{YcV@VYU*?aUMi<svUi^RQJ*Bc%UFzkpq8_mWw*#>2=HHn772orK&+QKWCZ3lY7+3As#VKlCmhD{#pE~ws%GR_f;HO0qb_j+W)t~=4hZ)IB&P^c0av?mb-yg?I;u6g0E=}pUyxL_Frnr|=Rs9rmxszk5)&{HbX+6J;6!Q1O=&k$rTo@@&2@a*m|B0^Wpm$9BA+S%HQw&`T0n~1NM97kgp~R9ONQkJGsJ@e(%4a{;c)<y(mBf#9fOMSM40~Kh?R%X*9ErI4!lM#n^(e?8}k)^b^rX6JHJLUO;%)qz>WCa+yf8$7uDG{giO-sl{^&t;9lbowXLsf4dRsj4n%HQq!=TL%(kvwnx7Qizo`5{AlYOj(D)p}v!yw<1N8rjHb4pfJarB2xYQM^3Fm+`l<9e#Y9_&@?Pb>a<TV~O=|{~V40m<p`g|D``c)2f#R{LvcNP>%VVxW@G~0r(w!JWEQR_C9H<)(T=u(KzjlDYAZ96vE-u#wr-iYHi<@54t8qpdo%d3;Brw*@OCX#L>>KbQ_%&P<WBccoXqG;}ZTLHJpbJ|2KAr^s@y!Jyin;xupol=@};yQEr5K7BXu%DgcAIwqQ5oK>nB?N?~Z^K|+l9YY)j``enea*lwyyBRW>HY_n3BkI5H(0<HmA#(}Bp6s~UVKd*p@XwdP(ghEupZAXQ()r@U{nCTDE|##Tiaj|$%FSH<wj8`!h+$W&1k2ZRX_UWuTp5TLNbGG5>edWLDMWZ!{|Ce!r>lWqGA;jADNK|J^9Rc;5Ut$7i9(<R+XF#_;w-4sCYnbenRki;0OpV35Z}-{YOAGcUE<^v`&cnK8ffU(G;CUM8H^WDiNUQ(ux5F_++P54N5KO!j$sTF@#zqELyE2F1E8#fJ%hfTtR&1s0hB6M891z&1^`=-=FNLq8>Jla^p@5jeimY59|R1YP>QrWh61e7{gR`!`hc&8`fC;Ak!u{IekE~3_isDI5TVqma{xfodx(e@l11&xB-Fcd3R)PlNM6!Gx4WkUB~^024vnXigFPscyPY=3T5Ir@CTqXK=#0A(JX}Y&VW%0W-Ydj-0NdaUDywqopl_sPXO49i}Z#DDJx0zp)jARE_B{Zy6|fJ*FAd5;!$6)wL*5eT~=&;fq)81sVUBiQcdF*u$tP<`t@!z$C_aHZ?%TQFosJ@#Op$mm%~TS16b^q_tOexSN4V=(Z_!_$?o-C_l~}9KQ#V*l&b**Jr8%uQHXMeeq_$@4khv(^Hvs@1&Sz$`d}KgjC*_0FyC+78OTeFDd2+^O^7A;)@Mt`MM0C>CrY$zM4yS81cYeWZ|^t{>o}ZmwS%&nq*-^b_JEFS>W9jH^S}PTH8N1)5tjCTU~lKz<Lj`uy>e!9SWkz)=O-9AYua>=f_Bm@^p6rh1{zgSEBkB;W2S23@Y*U{U(!XJf{oz9BBK+i!36{zm~h0~*_kc1u?;8Up5&dGyHgGPb@ZBP#6OvVui;3bGhKJ|_IyISw{E8gey;z~=gjzM;w+afucD)no5m_WOA7Y<H345|L(huqKWTzPeR%12{Ek^s=NZ&QqqVXYAv^<s4;<;&N8IV~EeBG2VnhDJd|s37K&HYkY%=!gD5Yl}5y_2)4HW{jfJ*XD*h<<$g2PcI5LWkxEQ26Q!ku|SgTz0d!!m!8+###jt@m6h?E5q@Y8<uO!2h&^A+^~cN<gvY?Nq}Tzk9<r<*_v~$$aqM6$yBhHHJ@V#qpU)MHBi;QO37Dks2JXp!2D32!T~<W@UStvbMbjPSD%6U(OhNq1X>e#&QeoQ`T{(2FxugQSq~xOhUEGEsvpE7y!zhLS$KA@(!)zm!`=8_tUm)uY$AQd*<pY;1>u<mf)FiBnlS@DopfuGl<dPeH@0{+ZiEtBw?NG{0}SgmAgwaxpHv%B*kcsed9rMm%H${4sZBBwVND70LeuYHv<foJ?BGGRSys`hDz^i133&d7L<`u^SHC(nH_Dz@_}e56?7vDvCC`qW9NxshCPb3AvJC%!^r~M=9;{F#wD-WA3cmq1mtRLA_ahC0A(!<FXR^OW+Er>XLl3`*sVa&{22<7ZiL{6(aIDc4aMReTC_{FwLcUalgfx2Pc?P!CWK?r-w%xI2J=g33RLjF*p6sDW$PZ4&_=k)c|#l9CD*~ylwWljZxDOkU5;VU^XTLbOr}jvz?Jm?L>MATWX=kN2>HZ-j^O(0MAptP{iC-@V2m?Me%24<sj9g9AscWh2;ld~<|KN@K^>Tn5c0jlC?U^3!GChv>bA;m$0{AGYm3%BYi65;idT9tPi?p6=tW^6sSLu{;;eW<3zcLOwid0bf;Jx<B<LN01K15Pe6<Zn#;Du(vS`=LXhr$r(V6_3>U5okw`Cx+b;3wtw1G%RDybcQmf##|HeO@V=5JEudRG0Oa@nlkdVCm5(8=lu!;n(E{c|Q})V=5tTcU$vh;X5LDyjKS(N-_DY0uZGFMwZ)f$Tx^3!bO+x-m0DDGk=v%?!m_%+nPH{yqb+)xlsw*_ZP61HfbA`cSa~eoWs_;oJ*#JBoB6(?pjSyOxi<o7+pYL5-f+Jd8Fm-FAi2@T_hmF#+l~QrS~0Bn*XCIwD$FXcbFycteN=|HOi6cqC8*L@hRS53#_z@;DK=O83*q<w(3z0#L5cSaW|9`hvMbL^VSx(;~Xz5I1BI!p6}*5iwdUpD;{?m9;k8tv?J_#%BRdYM0uz5J_OT-Y_~d`rEZwF5{^ICRlkhtYHzd^|{CC)%d6>v0RhckTDC_4?n7>DdA&d=$*)@e!(yq<V19PI*Xx(|Jd*F)0<#4#Y8hUryLOMT)?8shwDfvotrLwS*Jqrp@q0al;SCDGwo|tUop?p*M6;Lq$T;I5SGMhyExC+3JXE4RG}`YgX15f-7im*3b74U;i1E!rQZcCccnia?7Bbv3iO5P9g6@nft6xb^+a*pvGj33Ok{VG2^$Q7@0cMEBY>;tTT2XLWlk75q7?Xd)}(=pK=SNmYA7EY=`KhPzV@ARB~najCK&0YV`mIxsQ`?h^97LNV%@Ofy>I=$By388ubH>{9mtlhJqe&7+PhO7?MgpoTs7dTag%0Qd8Pu1Ayi(vfrp!IZ8x)_JkK2hB|LfF@CQOSZQZY3`gpkekQIF!T<Pl%%;al}^f09+@eizioTAB4qGAl^<-K?-z4Wx4g5SxD=7Xhnv=m7(SA0SRB5f}ld&`|TPXrQ*$)YOB{&2>fOz8@4v^nhOzr(y<GIB|_QWabg;xN~#&%8M;W6zj3A<+}W?8=0;6<HKkk3d__ap<7(x40sthk7~HqapCMcl*s?0jL|K$_gR`<&-Bb0d>u&c8@md8@gq>3AB`2$B+D=-<^uITff57L6Zg{oEzvX#bY`j=y1D#3G9h&uze(fPXn1zBi}nu*JI(9-~_pUmB0#=%zyA%ziwVIB4|ye-5=W0NW5K}XdH|#gCd`_Z6iHb#of`Ub%^3Qv2|kX<$Bkj(DKij#@Piroocto=)$@S|7#&)Zp#rhsv<0M-}86?S(o*n#?vwzX_^WANvh6YGDC}fTLY}K-)c~2tqC}Q)GE9XxZQ_pfs%jHimLpPU%&Mc1XggDUtiU}k3q4pnbuM+SGyNzv%+KD07l^8!%iqPvX$-|fxQMzv3o}Fi`jwU>FE9Ne+Y=Dr&d@Q6_ci2LIsa>BHaU^r9Zp?8^I?>HH+EbL}h`mrE49^(qY;eL><D_lZIkiNlN*oJ508B!zWV!4R<ENg2i~+MI)y;v-sv#5TklvJ=1Fr!{I!sA0>-r20|LvGtSc}!R+O8+^j3KTu(Q&m4@DhOsT_tUgGhmO!c|4uBpwwa9%nC%MSypNBj9YS~nG__ge}rrLqals_LNA=zgU7dbt^vFwh9X%Aqu?$D$%b6Vs6f2h7|1v$Jl-tJZeDR^=e1ZBV9UxcfBFbcGzwMv1OM;UlgAlEkCuxDFbsK5A^|IlK`XsGj2hH!PMyU~mhKT~k^}`CR-%*D{Z<J!Q+xC&{XUz33f5cE3qPd?@tPczD41wkkb_Qed(>8CH<W6L%!?65^-guGohZ3?Pxv$)vc{#Lj5vEgJ$FY=1H}MlF|&x56BB2{g$*<xg3Z8+)yjb2ZPAf)oXU0E!I%cjBrNRQG(1R(T#^*%9D2u{piWgJLUg&zPfBTZ3YwW+mgI5M7SK1J8%EB&q&Q%HW%VvycQr?knF51V;Wgi8Zb?x=*tSHw*%Xu;FU#IY0^8vGoKoaL~w3t&Qc@t~&&wZ#{plQ&@VVjX%Yxd`D{?srk#30@X7n967fIVm?!<B*dvqK%12FP_0`Yn`B+aNvHG)V03I#Gg#r!-irRTV?5m_F%>&F{vOkb^;`wB-N3?Qu9El8I0~4SNcj&K4t2etz<>+!w=k+h*qmgYW(?Pl*jj~Ic=69mW3(;+;E~y19)8=EvZ(2A63tvz7H1^}S1wd!Nq0LwdJBstkd?b@<}UM7!^kg;+Xw2D;Zf^chDuJXYi`Y~Fb#z#Xu)E2l_)FWOxMJ$$%*ExMP!Q%dyBKk8Jbe$6nc;xPHtx3KxB7>!b&f9&%6LDx6KX(40_4xB9l9_U*fg4@({|X=Wc2NW2KT}4eTN*2ij!J7D$)Sj!WroHnnr#>=|opaT4;#lPBj1ECfn*mqz_tOHl8yn~P7*zy?5N0;uLUzRlPxhI+=>nDqwpll}}FWz05ij^|w}L3bqC=fZN1+_5YM;R(zb@d?;!))J<V{pM4>Or|EC8TldW?OKs`jApSMsU(3d4}db}Y8DQdUCT)2;g;4C=@^(mkzC0fQWkn_8n8Sdh-^Cak-24h;FZhGpx=r+TB((Y_W&4!#l=%;I_t$Ljw=j&Xaw=Ep-Uc<(I`ZG;(=@wjZktz0|(vIAHwrFwkNKnKJUP^v<RrJJ*ZE;xnulsyn>j1ZsTpei#t&e4xGq?%i-)=zjAj>q`2x1S<)hF70(g@8bLv=p>WrcDx8H52g!012a>Nyf`>ONFrS1q>FHmQ>Zc&ctV{6qhC#YBRb4<Uz}vVS-__HM=MzB1Oa06nJFKEm{^h=H+1VS&jIp5dWM7GBm5!se4gl=ttM)RPeg<-HyhM_JWPXcwff!mKr{cl`f%EG$Fms_ypa24h&H-f%t2`I7O?iKy6XPUV?X}`QA$3r?r0w2T)!{DA_B(9_OT2O-$}w?@Ky>$t;Zrdhauo8Q{(BM)@|xG4gn+&$fo_02uo`QR=>f$uq6Cy#UF<w<w9KSp^3`nPl<aZ^WiSDwnaWvfS;k$U2-5?vL`?ctFZIEyzNGfXa2Ea6mb~{haUw69N@x#v4)Y`y$%T<0E@k1BhTF}&4O*H8=_6w$Ic|QKL-JGBCOSE`#e8UA17`p%E`IiM_^k?NqtJP_Hy)TYOG<vB{hb~xsNv!qNo>ua2{@oaN{CV=(hn(+kNFHAcqb!fS)1Cm|1tL<z4uIH()sl@0T@4yP4^Hw8bIYtPs=?8cD89gYy|jd#(wo;E*o<jJoIhVV<~}egk?-pgVwP_>mzrg$4H1(^o4Jhg`0Sm?fr&e@d|=YC&*WM#fY<wB>>9LOAETJVS8=b4NUTz0}sh5{#gCx_n#cs&>CIs8Kj<tGFDqVJd4i-*yQeRI`3<foG;l>GmIi_{Tv@6{A(^3y|>*Tezck*)Tr|QoTMyQt5r#52JZGxBl}Cwh8SvRk9Rb1Cl^zC<Ghy3DFfT3CX+dPY>j{(OcqH+ad^bGo@)oWM$!ZXUT{11pp4Q#!KKkE79ScD%@DW{y0cK5eA(FxfvJ2jOZj6wQZ3M{;7nV9fSwx(=_V*ss``UPg+w8UwWve+`ffJ~%M`}m@K$5Ks@BU!rtRlIU7J8Q7?VL>Ep0p8UESTJIp?aX!5ucR@oglZ4?0gO)W}m*?0D#e3RZ+DDk%T>Xmg|y`Qi%=DW5^RBfc{r7Va9y3J)eH=641a#Yx;nGxrIwQNOpKpB!utZH?kZ9snXp!y_mYrlvtLI9yJYy?O!-T&qe~U_8S?@GY%En$nyQ(Mtq6zU$51lg|QX*liluEFl~e9u=zS9#Y4vj>XxHaFORG-N>wrxVZda(HYM9YC3AGkM>;gHWeJh1f+F9SbvhJwxnPgUmMZMXwG`-aUD`}(k$#V$7)=216P@nZG8IgEh$#qqv`4{itWap#h40`PZdD%AM?`11$B2KDv+v>dKa=PC{+=5VxW)j_xi)3hF050Nl|$e^nnV$vD=Q9W;8N1ue>RUptz_Bs63xmmNv^;TA9F*P(kTrR9O>mMMV%{Zrv^ZKX)^G#*0UmO(uwu+P?-l<Gj60BB6-#;YXx-ST>g|p%68fv@%=k<Y_P7$l=fP+bm2l1P53$)mB56`b>yrn%d6alkh!kmJG3;l;x~=dKqjDZMJ)$z#=q3wcdsbc-mjQLG%orsu?Q1b1BLPsSBgJV;$Gs$Gw(~D*2(3_r~`@`({iyQ*h^cQP}c1ysAXqTaByR;hhU(p3zH@rz%K|i4!J+v4#KBd<eO*PAr-d&rZFa8=l5jY=AS%NcV}ibdY!2ea1y}p}hW*;jEhU?k102p{LszoT>&5eF$YuWWg0dBiRJ3|BVdRMGAXbL7nx7m<TUJeGrg}6Jh@)bG3hrNE~fJd2qNhM$qZC<y(_IY82IsEFtJ3ju_*<*GY0RBF<R&Imya}jty3<96~qhy(y1>3ACn;l~axg7*oFNpxs~#P{03tiBKt&Oxhn`A$A59i#up^0rN|Yz+<?9&TTY#b-$LSgvKNMBs8FjO-IAY9QzN1bF1C|<;hAwq>8lOKI!!r%b9~k5ba`8Cz!1lH|f;G7?vw}6h!<?%Q4#{EV8?q;if~ASrV&QFhm9nHom!p!{mNQBcmb#IdEi1sTdd+U^f)cIrk%|931!D%HYpH)*nJNWeR#jC8A9(49{<LuVj<`!#O#6q1ka(kp%+BDyE|#bF29V4?{k&e_*oIqcX(wWlgzMD?zM7B^Wi$A`95tj7A#C^a?)Vsv=p#;3Z&bvE;p=<yu_*ZwN<L;u|vtW2+#7Gk74JT}?P}qutNOuFLj2$3YqWL?B6}S`8DAE}u&b&3Gv6GlCeB21Q>B-45~O>3H;zU9J2DEbLMSG_70QHg>#fkGA$)q><F=t59Qnx)@i<asC<R^-D#<l06n=<*EmK5-uKQzdJg2XP)4wy3omtQ<gh+Q=p4y?sv}*jf=p*X%7o<YSGgL;Q^IpbDm=}ifvCa!bM}pEn@BkkX$tFcc#QHT=0m2jKk>?De!^2Jv!Ar6gewiZa=@k)VOwJ>|wT%4d}OQyjb`C8MPxzxxBLa<mqQqc+e+#v9(<}_r~Q1aJ!qYzg%80ohZp$M4qggNSbZ{OhngzLT9|6SrgQEKGjkl2Q>xUuW1$CLY8*zXPE!J?vfGIm<S6k52v8PDgy<=1pMoLgs6(X;(=YrsFXi8MCyX6#^)7S38iAB&P~iZ-a(<^Uv;|lUAUwpCH>7(!<oEzuT;7SEXhdxqN@r%uF;B2Dzx{QqS<Y$S(Nb`N23_zf@96pR@%Fy`W{u_zNo@{@$vX82*Rz;!e2wp@*3d(F?=7nY8y<}SadPe+sWH=+XeM;!?(cT^L=UESkjmFai+*+i<WNi`ipT)QFuYUoOGX|*8<}biguWiCiVCtG0Pc(E_w12Da3msc{a&+!;?-qJ#TFEYcQ=7r5Ldq!PDqACYasIjpy;wn!eU%&+6vcjt&{=a;I4z!7D{?1GND^p_6IGbxwo@LHei^^MXFTRI5>$cu*qc;N#19(yjS(?fTUDt!ke?^N*dH%{~=;?rKzrN$`CHO6>&uIX#{BWv<;T85rQ2rIpx$DUbz!1g6$X54dLFs;Y)l96FIF>ZI#t+v}A2E*NGr=F9Bn+YUcV8Tkte288&^R)zWBiD(e(zxZ~FIdAxJm!AVVb^Rw=t%j9o_~j`Oi_Fmqz98ggjQBOTBt6d>vTYDLP|-}HEGjoG2rCJvQ^jYafo>#r=h`GQUUD{b*1(*V3jGWb3Ij`!6R2CIayltKJ9TO}bX*px4YTQP_FE-O=nlCq<4%?#oM3)^xoO>&xv`fF!$Qr8wM}ul8ZY{s9BOMVhGDIhh6#k0iA})<X<={78wqp~YdF%^PHK+$n)|CpL9M~xmu0SLo>d)3-UVf@#7nsEmjosnRrjIVq(tKu17DEI)E-vm?y*4*=+JjB-uPCsR{;n;{hIh}EzYZXHNF>w(LblwyJyvkn>q=2v4g%27Hp|}*@F@5X3*`508>%l$NnZ5S}7QAAW>$=Ojf~+ksJdoiyk5UCtsw%MHEH2mP9yaq;VB~5%X8TVVL!0rqvQbG+;%_cd<Qgc@Q5Me^MHsMIcl4M&cjy0r`v?Z}xIwz;Ru4zm+sOG>2--k&y6>>RI%{0DjU>JKQ6IGiz^p><kg`_ixL;ffUpdh5+cq_lVAKh48e){j71zbE+TT>SGi=FB9LvuJ-zjPhy4k<3`Ed2ejXzQ@P_>#dhcjtDSm-4W?}EavYp->VDH%@AsPFzGp&VEsE}jJwn=5SGi$Pf=|$z^3lF4)o>QM4r1T9C^G4}oos2_DY$)l_siw{ll2ek`qbAe++Pt$w+DZD`1aS%33@gqSaDE)!x#z(^Bj#IsCqoHBW(#x!2}n;O_gTJ)d#8%{&><8@KH&ytE5(;LXQOI+q@fKUOffDy^@&33dO0A@0&F8M9>i}I2XOTV8Y!~;IdGg$LI9u(*}zDJ|<H3DJl{?PoLl{T{9#TfD*t`iq(J%D9-0jAQwPKxzc&mXKL)%?b(m8rA}|oqHauV7~EPVlH^X=@HQimZuW30*A|F%pXzL~w+pg<20@ibjd!+di1ni(L7X&KX}t}z&4_j0&ehl>lejrY=;~e=3~GN4X7E7h2#PcAjb!2iPq*V=ku_*fOas~9V8sx99A<mnyumxI_d4Sqs@{$eo17(tQU)tGqZt&~#a0FLD-eJ~6Q~5#c7KH<MNs+T)#a7lwSfeI{{_IV>fv<PFEA&Nx>6mqwzZ#q)$!?_wF&)Sq_&X5To51i8w1Ta3u7+3iC4s86YL}#j~|R_3;cKTtsS%rC1NWV4Hh^otHTp7w^N>g_tPW7R>m+`m)Xk(f+1W&h~jrZErvDvgAI=aEw*BnmU{hWI0B73?yBxpfi1dApL4@SLi*bt&iljt#(S<%`9xTnbh`#4LwM^(H~a4s3=JTU5)aM{RX#!lzPfDsEMs`VpHo7?N212=P1joU3UQr6&)J7)%WSA~a^?LugA8p66aJsN3QqBjwjP2LMo)>m7%;QIsU<P>l({>Uo!m#+Ot}dZqEvFchLDy2Xf(m0O8{N8T2#&xTN2*f7s?Qg0Jp#;B|gNo4EptTC)H7VliE7hzMznunpSOsxOBgdYy?j<@hH10&@4y7gQ3K}%~JkQ=&wzX9X!SGq{9^1xXe8fYrjof9dp($4ThK~?C6my+t&ukGf7v(%d2E_@r}*CnFbh>JyDF6T)C6!gmJ0e1U~8?wP^m)qVcUB0i6D3V^aOAQUnCRbp!ita~S_NFbq6tVB_tAbphjR95};av#j))F$D5G<9bW6oZ>}pm^OMFM8|+sEKIWoMsF-~Q@DtO@UTkx!4#tu5I)u(wt=v&6Ka5<9j2j;R*%>JmzY!7-C-v%)FMJ`wW>aNdE1DwHR|48$(<-yEk-_l2gaFYiDl8V%jZFSVvsI)Zk_nOi&~j)D={nbp89x46HD&e8`4!faxV{bD1<Ca<#NO$EHs8LwB+gm1_)W>=2}Avx-3{~K02pvskZ@i{Cgv7sHdK{rA8uuEWC1N;^Lm`qP%qwBC^9zET4*`E1)eM#1*`{Krmd*!b3b_V1X(^=snZjv5}Py9GfHseN-ycvmTJxBCLH$v-5!SY((d$B6;Q=aPI&gqrv^VPhe{V<rFNYtTY9$-$i|UdZeC{#Fj>I^C-Y~gc>&PZsFBV$ov1POopI{yP_N-iKuAPS57Xi|10z4+QBqw)oz9)>LW=cW^WM?OR$dm*rlRJ6XU1?ArZ<bN1V6lc4n6U%W2#JH=2R(%b$Bz2Vs5f$YdpO{(~{A@cN;Kfm}nDOUrn-5D2=upcd2h#1koN7p$MbXcc5f0Ni1Vj0j7YsqLx&i99c=+X^OmDx+_n$|FJ7oX6Un4Z9i0D-ZtlAn%4<%fvI|P#|7%fkUFX{gh^GO^z?-#<7cGkmX>>@!A}sMlyWD@6E4Y)8W{&0cz{eXh6Ig8AH0-wT&o0$ktg;^0WlAhT##hH4tYOu2*5hMk&rcQaL4%b<w-mwAFCJbwFgr$AE41A@PQNBPQ|PfOa&1#-&%=JTa01_tEg<v+sj|bcS#Cp$+1NPjKPSc%thq7!tKUbmJkk=h3(sqe^9pBy}Q7UB}0hc^x*pvyP8zO8~l5S0A5kBGW9KI8K*dfs}KMp84TQ<EQ4XXKm(e)m7ktl%#a;H+F?HDZOFhKB*}R@=OfgQB7?y#~-!Ft8c)6TdQI|PK25a?O|eA+a@C&(k$w$!x^c{P{<hk`4g8r|B$PWs=~ab-WJz9>rzUS-jfmo;{2gIoNWpkaEm&5H_Kg>=V}&|5jjp<xk@u;dSl4_ZP&{Ht`?SlPG5^r8Yq2_GT1vZdDYBMyFl`Cy-+&xL_esuro7TyTCZ~QAD~cay$l621hhvd{$#MF5vd)Xc@l_?F-F>I+7`5d9XT(H8m=h=p%M7$v`@x@X$!1h)WxOM8MKABKz=iWjMYXwWc8t@(>DM*=xpoH%=6tmJCXK26ws0<3~{~L(QZ@-g)3y@W}+k7W0ZXWLsAE_vM448A-k+yfhM7H*cBFM$01=r54X>*Fj8H`E4)AoLD=V&)>iqSu$VG$Q`d4tfd9C_Mw$2ySMNtc@?xrPXGrFZm-YZoksG+2;J3D)gFx#qHy1&6d*v8wUscmZ$4L*u#aKJ7%#aglr5E0$O=@Ns!f+@kMnKm3-?h{DmC~#NzsdTS-Hz5SA-ou2g8?wU&q9;_r;lyaJPXdzz1|oL{kWqQ94w0CZ&Ue{G2^sHR)_X3qh%9`KhpYe`_3pQKyiroRWudB@LBqVf3FZn6&#oRi01JH5E0L&u!k+gIduXmB6gplwsG_kwdu|crj{)A^c9V}>L&W_cN<@jZA)txy*ajWOzWL9AfL2n1%Np^kk}9+$AAE<IxB)1CKnzFWjQN;p@+WH4h2Q+B3L=(4}Sy%rzm|y2qnQXGN1%|Eon$Ds~#VPk|QUXk&GLp)9@mWAFgn3wE||OOGBofqh`)Z;12Gk$*9%`EtQB%!iOq@{YjwW!@MwL2Xg`^2{YTN47frQR9bL<+!UVK*&moDRP7Ck&yctqp8ERF7x1srYxQ;6;6bHZ7PKjZ)ETU#5z`42oyeN7_CM%HxURZ)bT&&RlEn(&V_wYW9B@;;aIviTvtBs+o7Cb__<ClTWj3(Iw@fEmK#UmO+ZY?Ffd$q_5#GiUR91aanFf8?nCJ_>2<=1QzJ}#}2X?;N|H7dGAlp<_O@>zHpcrp<)a*5chnbv?++v1VRz1v46BD2HeN1XZ@_-y!On?pFeENb!C*@lK_Nj)&Q0(itEYEm=i(<Gd3dvxy9g!M%{7A#Tv=4ou`R9dkrP2t-O~rtt2K%kJW8pI<tY%|3UUfg!E(?$!Qg~3t#-0K4G;g@ZYF!+DwkY_;X7k20-gN}igaPQNfIj`kv6Js{>~UgQ7*>Z$8<Mwu-xV@0k7(DDE#(;UJ{^-w{k=4Ihrlu14J(!bc{VK7cN0knzJ=%f*4Zh(YVyG^ez2L~M3pzA)Cev_u(ENl-4KYN2ksx~a7JulvhDQb$0p%~$s7Ta;@O^cZOaFTMp_e0ZUk!#e{ilMD*|jQ<iuCd08KaZq{_PU+*khOk~^P6*^kp@?Jbo$Pr9A;YT#D!!Wc&D+3N7EhCL}A(##7?jxfrRkXB(%jdwjyo+o032I;iEI##cvKLGh4cm;3hzniEi$YiE|%A(C>Vaw#}U^k^Yc7q36m|c&#KpjO|B`lIc{nNFPRnTS^>4C_53gClOBlL>8BY9il@1kpBl;Ts5cYvKDr<uhhkzR~mcr}6w);e*^+8ZxlheBmM0y0(d29iT`(5`x&P?3V+Vvs8|D&_{ykx~8Te>Mq9PI5TzII!o#M%6?hnsP^!()2_3lTDA3|8ilh$=eFWWGjeCBtL4OQsj4hbToII?JGY)Y$6ZdA{A&?PoRajC`b(e)n?a!My-$*m4X>^i%iWzbbahk2Q~7CqNjA7s};pr2IZ(}<Wpw&U5gcNdpDChcb7qm>}406-O;1`Ag{8wOpl!6GMW@63e?RlgRD4O&{%Z%w(~ejU67099%8%<z9%s<tSDVss?j@XSTKW?=yiD=oe-iwy6M^DewF6+kq%I)aJRr~K$bsDg_;-ldvF*mNFyFtB07d2;0;mYSrM9)5klYyQim@8#Xm(SLw~GA9|Xr<L+1I!Xe(P4EsZr1oYn^~PHqAJ#u9}fRhcYiM(nsq6XleMq(bc^lc7S<wJGG+#wM~Jd)BbnwXuOaFfk*(ZXksfYT(6{MDo^yPDH=*CrP?|fed47cWCfDjT!-VM?~mKHByyoW}H$7PaP!=b;>!q5}gqhZkc(KD}>{i8C0YCHvNw&hEtJc1P5%!67&)ETmKE{x`1G{uclfujK+$5)MKw}kNmR^IhI-b08U!VNMD$-Q%z+4WYB_PALE2n9IFf_riAKZKV4O$iJ>CNf;PQc17bVk1n1bD+NL3e=`qCQ!a(umsdM~0kXjf!Uk~i_BKsz5X&O~?vetOCr~mskH|tGxRoMRc3<=<!KmhUSnN0wPm<Irw!&xD1+{c75jlOM$SHmjGhM7xVNyi)`9e;t;v!vJkt1yWU8IRdYX!ZS7_Y0kJ1$W+6&uHu!!NTl<4`J{qlAAz1fFA9V{8InjoT%R`Ts`HW1!<q$#X9a$Qd7I85YbiO5yDV&{Oy2)p{=S8m~_+Mbv?4}AX1=?AO3i8<oPKvrO>GlJr8+J#P%2wypfF&i3+>6-BC(GykeW52ZbMhRQ%Jo6Xo>%%nAF#OX18QPVj(86H;4cXEJCBsFqUmuwO^nggqCOa@fC;YMzDI?U%0^IlZO%NtC90TM1FSQNao=h7>4F8-CNOdH1n_<m+yODq`zDO3hu75VSDt@GDMSO*7Fl17-(%qOuvY0fsy(O$QGXBc|`!1gUAzoiK)tiWo%dHG@j+2v9=_`rdl{a-6tWsG>ka=$6FuJ{@?NPE2QV?nGni!Q)J)yleUXGv&_g18WOOA_9U<#?TLGC|Bps%`74EOQRBZJ<D)ibhhZ33f!NR0996MJ$HQ2;V!hE>u5r#Vv+Bm2nxj&vpl#@Ey&wU46_vpVtl3>AG^RiC_xHGk9^AXCXuZUEX%26`T?7!>QZ=9ENQ2k!t{osAQ6ISnkMzs;lg?ng(PL4>(`N`vh)Q1rS$}aBmzX5^K?Ff_&A8fJw+T54DBM?AdQdij#uk*Ts3sM(`g!YHLA5V*r?HCMC1SDR*VNoI0YZwCUZQ>=}qtqJ+bJYV|NtqM<^xqv}^?WTlCI-Dw#e4Ofab-2RGWjr0$p2yIZjNFy2>=7Y+ydfzjSUbsA}9%!tLUuay_AHAf_yf5d~;-kew>r(JtUEeZs26xAyYQ{=Z|2r-6&*z(k)aByY~_<CDQSAGAX8`t)B;eYkf_ezr)UJYy$N~V?O5Z4u2UOdQ=GIP2ep$L^KA^It{7-(6hwU&d^n$p*O!cg(5!Y<fG{%N?|G>fqG=%5XhqY0g=7ww}}(Lqs4r!crRih8!BD05zlBFZU>Ly`AUhto0xX$Fq0{-;7En`DXo5tH2##Id%005$zN+qFO;{5c0(bbdl|Qq60Ix6jn5j2?AIS5x~gdhP@VT5^j_EXZhj3@93N9v+py%pN~Zl3gv5*D7ihRMh_wze@YQQ0!+HozGJoVc#IU)U<Jp7K-a0vSE~u*$vv&R|?zf=zm37)NyGQ(LkWp5d*YSb)OZq&gE#kiPL_Cix@6CYfDjxE2UBdOBf!f#D^l2#AOWA;sSR@9W~3+7H0a1=s({PUv!o%mH2lZNVVvaDvnn@b~20v5FA|M-g40LS(w%^$pZ>@S36jirhg4pk^8+6z;H2>dWq!g#o(*ZU^H0H5rN<c(3DMU;uwSbxS3B<M@RGGGvx14f5EXOD|2*Ka2&wd_J@n)P$fqTP}%sECFJG2z;h9xPSTsrKI3wgEk#gVck)7DoYm?Om)M*tA;}>NCS5~D$XPT;#E`LFOkbqv<T?M;t_BA@mbj5A<8a(^*c&>C0Y6_}>J9Au5~~S@DyC0zy8v*Qm(<XY2{x<X0bqY{!5bM(9L}nX(QX<hw^uRAbY?&G<S>RKqp)dQvU3u|CK92{*z0*FSR*n6f5pl*s-^F_LT=GFKdVCZN02@_DYn@WUUxGt)4L+BQ^PhXG|VKXoL|sAxAoL(rv86xJpfk|<viO33;HP2wy8M<-mlq|yc#9}v^=0PTuQ5IaESvY9VFP;Cutygi>sieiTkNbPUEoD`mSbk6VOq{jeb~xv1QKeR<ozZU5jj|w^ni2JnOjoxn4S{z^&y?bZ6o1b+T@IZeSY=PB}B=YbNe{862gTl)C$Z!rLJz?Y(6lt4daI`*VY37EGHK&wZx2{NMKQW+nLlD=axVE^oOS=Rgqo;+`&^!mY79Qc66-jFv~6QsT=Dy+2^*OVM%QRBT?2OeD<pjmAQ-A_8kDGFXazF*h};=MycMLPy0zmURbvmDfG%C;K#-C3#u9VL>8b>8ou#2H`Em4XM<<lV}DBd(v6l;Z^+(tvX!iUw>(NDjsTD`2p%Yb^zX6=1?T{hV&I|_Ewjp<ZGSg*&5#dG=pZLwq@SoV6m-1IZhx-ZL(#w>;vqAs_<uME=`<df&ZPFn>x^>phs(AdSr*qV*{50=(DghXTuRzr@K<#N8F4Ftq23t8YI`DDYm=g-7;oFBTmw6JOnh)e6W_R(+b-txFI(-Zb(89GBg(Yf^Y^NwQPJP$YGQA0|P2CxEPFg7`W34r=@)EM=RQBH5sCju<d)eWiY7)O*QS~Ft5<r^k|YI-6B9+DkWswLXyKE-Ea*53X}W82nP~2Az?U5@*K-!g3GZ)@Ck{Z9Z$eJR%V-}U-{=JO-z=jn{8GGFL|@@_LhFGCe>BxoGtH#;NMPHHK)xSFaB>)L?&xg!c7SYUDZqqyvibZ95Jp%;oa446JcvmtEb#XTg_A1ao{8>l@Kp&q}vlsIl3C1*pt4YDuxtUk&|^FxSR&D`u>HrQQOr6S*7UN_P?A=+gq}ORT4ms0~t|wfaqujZtlwA!=A+_@Yhp2P45pGCkaX<`pmji0K%bkymGyH(r6Y?UzXAU=uLmBDY{95CvPJ1OriaO?anF$D^bwUKi5)XAY?!yGig+)ReM#DiE!kv#_gA@g4PJorz>E&$I;cF>|X;f^VHggCDUBGmK>9~%g<pP5q7l;GN?a>p_C#5{XJm>JcOHTdCOzq9_yFe#Y?_nmY<-C4Sfc}qX+IJ@|^IQo2xpL_2x54UU|qDpo`P-$VyYS3gn6Yn3}#1GBy-RV%okn6<A`nJ$HVo9ynjfY`*-WisElcdX4r~8g~TGjsvVtd?&3w@2!ap9ZQ%mY_3p_bFZKrvlmc4Dcsn1&oZlmPxEUN(xaCewQb-`E}h;f*r<H}go_-y*pu7Y>|za`o5tX|Ld!9rlmo9<e`!jzGa8hJ)K7VjnBHE>Ak$gcpl)BoizVOR>`ncIn3Qi_taR=Yi9p~ZfgrSWmDM9&6)V={mW4M(En4~d%)?|OFAJjc^l|>_I+Dnp8-VwC7E=FzgvT;@lD1$PY+tE~OfR}9F5Jk77&&m~46}fcb6?IA;?`5~oSh<Uy-11XG$@K0uulC7d0f%w`oa<tQ>exvlKuO0wcqG_x6v+b9v?@+Jzy5WQA4UncUc}~dQW%|Gcd(SyD5=psODsM9D)QE5OjlsLx1eUZP7>pbo7*_pKk{^34IJim}^#@=3pf&hU^s#bwNP;2UIUVQ5N_Fv^^TMs4mA#TD>!}Tn)KGjIJ(p8p-uU?%B}#sP*8=RevUZ882$E)9w;0(!DoOU{Nr@?8a2_rG^Q{Y>G04ypNG`14KOXs~}39zmyf}1Q0W?pBCf2e3`(L0X^{2NoW4AfaYvE=vy0F1X&0IoyLOGmT)h)JY|wO0ewPq8Lb3`ZX~}p7-&)fF8+&+&M`Z_@W^eG;WU5aO;-9V*gT9JZjvYH(W<4bA=RiC2wjA7m$3%n=769*&;RzR+KCO?T<N?&$4X-!5KdWOE`8)!|Nm)Gb6C`AZDd5;*>-icBFUGLh9m(!mIvu<?62u*Xax%5uq^sAGqAT?u48`FrdPg1C79G`AojyZbnUJndC=)gZ+@nh;L>L2p=UAW?a^Lwf}B@{<QHtngJ=_3_ALtYDBY&>Q;~3rK{2S6CRhWt#3lP=GqMO=vC9BRHtQ~_QgKG~lIcq)5Ekvja}$RG_=@K_vRs1D$J#W8;aK|~nA<@RTIKdwhbgCsYkf&=JSz_iaK$}w2%Tf#7FXn|Q^%?wxZD{@o604CAig|`Ril&3n_obvh9}M`yH^i`4$^HiTfN}!K9v+OJ_$F+Cp_}&x+6tm-oGc_h_@HU2=`=*-^#JO@lxSY;EgCT!VkApJi5j8;*J+q7|QE>=avdzflSN|NMj=KO!XTla!W+F%&24-yTs|C3+a)A(2(_f3|3zbkqRti11Ojr=HOIH(%Vx~4g@)>y$jS>)Y||V1ftb|GFc;Aty5t-w+REHR*35b-Hxy!MZsWkamR5qYPAq6!`tIB7Bq8zl`=;Cv45#$LQlxBMX-pxMKIWr*MM{nR)_=XIb}UPi`F+{;3ARjh<kwjvx?c0X2Ez^QL(dm&ZWgv*R#);^$Je+{bZg#Cy24EU>aO7c({~ofWb!qlRw2wVvtC~jkrM1_W@$gA>YUd8x562&`ed(@Cpum>2Z|jWkRd$Nm&IyOd1O94(l20Kk;efnm~7s6Q{cSt&7b*u+Dic98re2sA?`WD3IM;Ie}KzVy#+kc4&f?1Xf10*1tf)juEVB9SV1WU(;y-pqWJZN%FE@w1&el%8X)lDX12e`uUTZNVqvT7tOfS`n<FGvh_kVFBd?Qpz4RriZv=tN4+%$)If9*RvxZ$iL3gV+qvl0q)oKiJu|Ben<|U>6(lnMo@yA@W~-!8o(dIcV)RHgM}H{wFO8pLHMQBjAFO7i7Iq_)2NyhC52)1SAiK>@Pqm~kx*5-FQJ&CZ9p_U%WX&xKAGj|dMDx_Ai?01hqcR^}8Ye+VI7piK--f7Wu1mI)^Lb8c4djT|2JeNAqfMV<z}Y_GAZarUAZr64A-~`iRrxG*Uj4-<j7E^gIp|4-&jX}bowk!b^=i)i!aMt-4QIj+Xn)P24VZJ5d&A0J{H^%h^Jj-3k4lCYA0(i59`{6$iit8S%kbAr#-qL=`rXkan$#f5$1?2wXx&eLwDgcisOWo7kRM#!gTn6!fh-fD;Bq$<2fFqHiDzm~CdqKgE~R~g93H-rrVrV;1RMx3A+Ht|29k|JXR;gH`MC$4w6?aBe8ZQ(U9dPh!~$H10A+x<7Q;=TEH!~$%HOVB<#&b0QyT`WFt{)G^u5DQ>HQt3%5!MnE009ThW_jLeWp;mjwg&V0l(kfY8ThqsAFV#Mx%2|2vhlWGN~2KKXpE9I9`$WBvaYq;xGV>PHQbL)~cX~Gn?lpbBHczZ1c}o#X`LS-;8vqMk-HS;<PBm9Qe?j{#_$=j5|aUlS0*K!SRiGTRO-;p^;`Nd5#l;rit2unZc*?!8UhEZw-_2O?A3R{Z*7&YlXFys2Ue)r-C~}j45@yKt`E)J&1{)Vugte0`@|eCIN@40+<56C1dMbXgoC=ug4RzPzjTiGu!BnJ9T3HOQQ0zkV_UjxEKM-H-g|>r~yJS3)<<s{+y1M(m^K#xKY-6XRyzZU$?gAok6+A0^R*p@4Q^n3mrU;fvSA(IM1NSUXpSokudZ3S|Y&vvLI0Db#&~s%P$iVE^}=={On!AhG^ssY?_w(KDF=iGbn8@z&<J)oLXjcig<Snu9NTLG;G{UCPb#1m!M>hXZug3+E)vGfHt!}10D>NP%y!wt=BHzCIcQV0Z||sza)*P`U9Ylqr4;_s8?6HKoz;~5bX{H#v|)ykQcvkXmXF-q1d~TQmA#~(>3kXCi2+g$A^-5--~P!(&QY?AC|oQX3%zZ$lisK4#bj4%FRm5RNZq(Cpg1Af@41OR5@OkkIzxH9U#b4+tetb6OEyEQxY4M>GIbmi<0z;7j;HPuko!l0O)%C52Zu{hcq|Zki{~lWAWTnK<>wT%jkw7&d6#e!3*$v*Dr=!drP|yvNn1a9~eeIOss=G$;IOG9=T~c538>-@XD{!ogYSeLhcASVZY1+H)9bkZ~(va;dzKs_H|H~4q75S?L^7<s>=3I^A=ML-JHsytW0BrQ@k<)g8myGbN!@z=+?_tex@X~r_yHS+Wy5Yq^#A3vTU$TeGJK$u2d7u_nOYT-ozu;%5F((PbUd%#-yX~#ThL^@D_k~I=zQTD;n{=f(AO;4&9R6tsEZ8(9hMraz42-)HFLg&zL)uraRCfYr6&yX_E=0B0R>ina4i3Nl1FK2x9n|Blf{mVwj_`!E*JF53Eq%nyg)Kj{LMozuI6ivYy^(OuKE-ilACx9{Zg*IfRy?5i}BvA5YbH)OR0gbck$AC_Sgxxd6E<O4l_yjzYtCOl!H=Zl$e*xmL*D3PBiwXSdtUe^Hv`skW}tvR5#E+TWXcB6m?A5Vm`r(St*mYgdGe3iBrPCMpFou3wbEDek`^FMQEf{Blv*`pHd(f-gzYmR;Pid~|`3DX#%!fR))zfE&Ww6pGfuQcUlp!>Q|h?ZKkMdk>zfU%z!%JThQFjvID$K355#AfV+wuugK#L~;0q!tnvZK^nQS+N?5~7B$4+gp;a<Eu6fBazMN$!1MfNAk9E4tLVD6+yQBm7G)PI!SixY{~R)>p#5g^E^DAQ<&&#g(pZ3fTI&fhhWu@Y?X0H^e#E|VBeVR&w%oW+0gId)yP%I4_pC)aW$Frwy!%2Q^axu%1_}|l-Eg0c|8!`1V(z0hLE?vnhiLyS<P{&6*!XpTPgisb&}EGzq`{j1*P5BN<Ai+CTUUfXVbQBsr32)!Y!WgHlzl=IUmz#yfgn7!18F`#&S6o9E)X|1;HPz021C{?_}}be#ta6T-n@(F2|82t6ylkqrm)!nb&gH*=?v1cU<5mR_!iVr1d58ZO^9KHgEHa`Tek@+{no+FdVUGS;dpmk3%1VqBa}=BEyfAx<B!}RtJEchHJ~nEFt=`0PC+uYt(Tls6iH%);Z8o6-wO1*1pWRil0Zs*^Q`#d>p#H&PfNU>G++2NBw)*WKJXPK^2W)iU5G!7g_xtBz2${(#WjrzUNWC#Y(5t|oft%or@bekY+W3y>wvu=N-gAGX2^O?0N=|TTgfd{Di)@fZ;1w9+H43cB{?{01!?=0FBw8<1oi4qC%zvWbg^aYY45PEkQ=~!+)tPj&IuwKDU<~*h-Rn@TV&uJt)0loCo#bi|6<1me2zU=2tiaW&QV7Y#nQhEj-E2&b-7FccXh!==$`hS+1nw04EP5KHR)u7g`%r??tI>265qj=!n(T0%(1qQ(QV5|kqCC!3q(s95IYF%0z}nu56hF@V{!aL8L?RE2^aPq5oNE3Ei-G27-KJ#5inBQ`Xr&8KoeNVkx;mC?^)I(dY-rn*T)z`4Y#oJKWf5-<+|M=(s=D7%&kB&GGP77r@R*${W=c}mX>*n9H4E5Q&ku``!g~B&wsMzS{iz=8+;#P$djf~VD3^#vJZ2x%o2Do#Z$nsA8r_VW&=#a;m!q_11|Lnv{OGaKz?2>VkU*$eJA1wx;=G$0+ubhfK5Nw%!48sJRZIdlYnImYBnII<c+WC#{+Pw)1mQ*cQvvloJQDTmV*VKrC|2h_cj7AawlB3XpPvy^)T1ChxBp~0yx;1)o*aXnBw}vU6N5*`H@_zfGKcW1ykPqZJC+1=#Z3*qJj%|CQFJ`xUA_hq(i$C=MRFJ)(^ZB7I*Z%P00Bx%xnLu8xU|J%smQ$4#Hd;bs~rDERO{kChs^C6vBk*PKtoRi!S0G<Sg&K=)WM`(D(Ff&DxxLR?w=PEww`nmf!vUh5ABK;UAXZ(25sq-v1QDCJ8s&3Ar$}<>Ewz-oO7D-SHN%qR%d-G58mxXNoYf;Ex{u#0*(*^&0a|VOcPe9OU;PW-Wv*%{2m7_wUw_z}IE>RA0exoJlE~P;S=pOvSVL4Hwq4!|E~;gvU&4_z$YHwP<u@A||uhxuilk;8g*~@wJxh(_x(%k?xhu^@krS`wrY<-5t7Y^VJ*b9bp>XSv{B?Y&X+rX&pr21?fy+Lzp#xn4MX|Ed`n4W4S#%v(2cY#=%{PGPCF3Sc8*Ka&cdenf#}sNhz8ouRhx(?i3Kjyb{Tg1#wrLZ^{Nr00`j0GbUow1=7O(=<R5-Y6h>*l3W>ER^x~GScISCkz!FWthr_#iyczW*a)LI#P`0SBgJLG>vvX9u)yfyMLiQ{G?FMHt6!8QScDl$lCXR#igbe<bWok+8Ltkaqr7bO&-X5zcVc3Ip}qHST<&%^vm+WfPv@gSCBwT`PWY$=Cij+gEdvO_f>8CJ2B}{hE~ApZ(%`W7bu7b|ibl!`nq?Yl-HL7SXDhNP0tNn$9l;`hFn!Z&WugUDT;LQDF3OOPt}U`POotO9;$ZPNQJs1~FOLB~EYT-X$cDQ5PUEzr?52hZo(jq4vm|5@`nhdeGj3T)^Hl%BV5hHv!f_RR#Qcc5|7Nw^t_lHUmtIK6apU4PQL=>VH#ww~l!cNr=48}f{z?X)B1plAxJJ3kE@-rRfTEI8=X;dwe>bf&3@(uHji-OOg)?znzy*Scm?sRDZGfmLB)SHAgX*%NcPJqBD@QALXuVlXy<oW0epGS@`5YX?sHF9_%}$`tl8s}f`;Sr`G9SFrOWXxxSvgn3BaP#dG1AoO@U1xgVhQVQQENWf2?Uu`m#_uT9AR8Y&3BA`CJf&RTrBvaKJ_rj_Yi$+!zKw`pcGEy)4<XeijFf8Qrs_?3hCdfB~-|=D!EeE_dh}?@yaQY1M(ELD^l63GlgA6i<f{MDKgtiMVU$ovK#P@3H``V<K>z#S98i7LF0?@Ut~M4%Y;#uTi>o3|3X!-q~3k|7>LuQo#wN4ZfLv_y09?dEQ|Sx*(9RlQrcyp4Vs&E*GjwX`h6<ST!9#;vhQ>B>sqc88RU!1(m!kR?5S~NtzG#w=wN6|!L}&Xn#09$q#VN>{6)1>0AS5U!SCP6-!+=VFvxjSM`>zcg}VbZ6Oq*eaAOy^Pv=}>JDPIMA%%N^ItADTK@?@F(a{nsbC2HmQ!GrGr5bPuKR5p_jXDt;{!J4k7RS6dwY<PjLowfivlEr4oP<K3si9bCKz_<r;E;0xUK{aOjWTYNXcu!HM6L<js-5G|9eFUWNF9TsPb@*~SNog(QazL@T}IKtsB1hI4tr8<q2)ec*wv_BBe^fpqRY&KgRYTR#$gM@bQN{&I`@I`$4{0G_`yY|u)<Z1Yrq2V_eX@Fk}{`ZsS#le`L{cm$@*Q0VD}3|5Q_)L2zCnSQB0P*8+#c9b1RvFU?#K+T2E4zR(bM<CW5LoYABiA%=r<UUuRtrD|fv!)zvb8e|($HS;#gSq$URM?vQ@jF7@Gd!t@5$c1Fvau|cWx^!G9>l`2I*AvQ-Phko+L92C6<m-EmT<u+!@K}W({oA)3BH-OQak%8S&ErA15d}IpowF8}+eGXSshWEJRWu8l-`^PdkbS9x>KCn48fGSmgW6&jpm&dN$)c@Eum~8yAd?js_BI0(|Jde}exxbI>tyM}(@vDt=o##!En(KMiphXYz0LzT^C5Y$(Pz6&2PzK?@UI(ol?gx;*YZ9v)QfZN*!|@^Y8XcrC0<tr0B%{7BKl5r930ippHg3*yjrVQdZpnKRE%$24w$&JGVwBy{%D>I3rFzo^6;Sb`$#tmyKzFbZl)<#2i+j6!*RILPD{f#t;C@xpoe3U|zfh~F@P5YFWrvd+=0)d28mmZn9oqj!{5c1?@GrQpymxh*c-vc^?eCbZLYunFxs^uuEGLlP;orss1@te@y2RT{Ro+wnGHx+Mrf(%mTgo8KbAvY>%l-6g(I9Y=w=ViDWHu(7|9l?ItO=k2x(I+)b}&Bo7m6Z-O@roCJN=%>gA0HUeM>q%UwS4yIIy(LS-B{Fl0dKYsmzX~VsP;fAlyM*$FM7cjZ67FI~|XJrLzimC|2g`8M#DsTmR%;DE!FEo&zyWBX`d#t|=lrryE2!0Xlwt^77C{$Cyt{=Ab|M!$x?87b6zB;1z;c=!+z+z0#>34qrx)zKzmrIWeeaCJ1f7m~^ZAW43Y8L0|)|0&EuaQ@N<a!Q1Nj?@DFIfap#6+9B%08J&DFswE=;fTpr{AT@-aaVs{^gZZ*jde})2DGvsb(vJ`*BvsU8F!f%-m25K-){!+W!1uM7F+O#yT)03_MW?bJB8)opcmn;V1#I@x>$Gz>R6$+J$#@ykFv^UDnkznV{T<{eMifRtBqSnaccuM?_L^zj6mGW@2#B?c9Z?I21ws|jCVmX@uUPd82>_5PWxDAU0Rm_5nPq@MSI052-n7xR=?UECAEj$ie7NA$QZFY&?G0(RDnLp$)`*Pvf!XfEcKcUQ+R^F@6h?hW-u)1%9PyZiA+&O7-Gv(|^s#^g=M?VF=^t0s(P<E=ofC;Pu;Mebr!joiWGXeH-I|nX3GY{@&LgS)YNsoyGp7d|yD3v=t|h0nZh84=UCp_uyed>JXAg{hc<#@p>&F}F6&VlRkTvN53no*r0^qX+5P|Z*OCU*bG11yVzqrJUBNza`bpXieUP8Y<`cT~#(0i7{<X`Rwd2zfRpgacP%jXCj`{mar3b0^9R8cqo6WUNSr*_4UbLaB-3TR@_&DxZ(k=H7;Zf!fh%%X8Q0vwgcL({W&P^h!&K(2mlRs1jPhzR;megG|qTWx!J#I@e}$#DMda`(T5ANBpDqruQD75>T>fJ>L6Yfd4V_NCp-_GR5skpjF4TR>w{A4zM*sRw_~{U7`3c9dn~IL|b0JoA5@JrnUo<KheU!Jat%7-V8l*Eas>`MyYq$zo)X)E==fd0<zI<o|%9L*~%w6|qz2#uz<`(IzjNsQh<}JXS$}=|ZpA(qKxkGuA3P7<&lDqcPuXxDrS<M*8{;TXt$hL`m|%l8%WK;P_<j0YiEv%{ljqtHi|~Mi`yKQ8-Z!w#S0%H3>piB}URHwMHboune<YGmSu~lSqMQ#~IV*fs)ub3z0xX^OrKtxpF5Uq6x8`L*G3(gVlAxzg5r+y+lSUGNbiUx{AnHAjC!<ar18@LA_$<G{UR0FKimMIe#1KFEJ8dIS2L=l>gkOYO*e^Ua0`o6rCRG&1ja&4v(4Gv}B`c9&~M~D$2oVr&4%Z`rmHP3U1k@GH!#UC_mW|OHRkrp$BsP*#@th@MIsP;%gt=1Ew$%wb-c<<zy6lSrvGgkj7|i@vBl4+u^cmW)&{L5OZ5z%HiB}xvzE*8vj;6p!#KPG=8^%$bw8aYxEz1Nco+6b)~WNm*N#FX)OdJv-k9uyUCQafE^jO@K#~~i!K?8S!a-)fj|R0S<P~`w$T)_nF0-HUiC~mZu)s3UY5H}JX^2UN4{_c4NgB>>Q%bi_58mugWYi$T%o}_&L#>5ZXx`X(MPD$)$o^9!`XXPCfr4oa2l1vsF_YCmC-UNMsv+jw>%2|>B5!^KpVo<jH*cNIOi^<-)ue_rHr^@Luc&QfQ`K)8(KoVzaU8SGSQ7ozI>_FALvT43NfocFE`j*1vC4z*ZT|u3(|dyQ_;FA38rN#J-Zzw+0P~3V7qfy+_%!trDU6|@aep)&c)v_jwLpt%VrwCLIDq7qsRD(oxzb_>-E{YsgN%9OSit^|4?;AGRJK?0ssX8eE3WuLlz(sE#lEkHnVDA;c`@Fdmczjn&T#o)pzo+5<M%I;&;r-6ms|W1TuW{e3DIxj`~VT;jGIIyEl((w{XCgc__Z`OPa1jBESPtib#EyTjg7>DGqc6*2C(dIdT{H*0*3n|0n=)g;=1oK3@5tqlbx)#@D(=LKm3m8>czlPBY?Wa2I~x^;FX}JlU(d{Fx+)ne)P0S(_eVDSYmd+qCEZmOY-oUa<6CW-|nD=$wWYahnPN66cf-xjw9Eyr<W#KQg{n{p`)Ylww);zYat#46&;2xzf(l=*435=2)W;%}WkZl~6{YIA!^YZ=HcbAm~Ig{;CPyDD+~xtiSGU@^jrMU-GpJNgrw^Mb1r4ODQn)RN`NQ3rV;y_oy8!%r!5GH7&}vQcsO)MiS#lKz>!HIBVwzGnWR0DyC^goV0XTf<SfE+v$T>NS=m}U%2TAxxTO0@Aqc-b=AVg9B}#tYxh{x0tU;@XcpNX-)rwFeFykSL6p5vqL(vU#py%V=L>_I8CRTyS0#*bN6!%oNxkXXl?1TylSZZ&mD6%nOJ(x1pN1ud^T!sLxF%c+;(xIa!P~;s)1EIrZO@AYw1vKOot4s4e$yGfvfGFV2?^<(z1XXn-IP?TdXVcdC)pZt4>AQ#7$%aAn8m&t;v08Jjk0{u1|Rh8Cv?2@C6wBl$T<jyow_@-pYKc5o1n-IUzT;`x2>~vgBrX|fgf;i7pV2e`DY1pq4SDGA=NsrPbC@Mg!N_)Z_N^*vx|vK5`U@Gktp}#weAWHUv*V-+>!HeQ#?FEaI(K9Pn?*LbqvV<x?2HYtG#;%i$ah_FlXpkPp%}Zx#dj{DR5m@hs>^MggeF-C@dB#l7A(5pS%6L13g8+^~}!`0#c@>Q#M|r0S=faw2YacHq0*;ff<HB)L?FhY6lZ#d%O2#*tpZ>U+M_OPUSRa!wk%X%irLRqCOlq??;#TG8d)`_ixfE9fX+ok`u~MSISqV8#36C07OZ*_t2FT4p$hHSWW}Qq_jcPKvp-he2pJ<X`Coo$j+Qd(jN_Is9Q$Cnk^1(b-9{_S!N=Y5&HvLvrsm}7&s@V&*dT<cz*)5K+L6eZI1QrvWS_{II=KkbaN2{JQpA?Tx06*=s5qCOP97J=*x(g1$9PHKmR;Vi$QOLs*KmqUJ;+Fs(=VYR}_KNIgu$>ndsu0JaXb!FtV0M0xjflUD}KX5Yz(^w+q)Gl1Nr9P=yu5v$SabF?2WDa!V|VT(8lQThsv}$fX&Wvr;-~;in>8KqeL(0}Z=tj<fCUU$yW87Ky&}N7(U||G>_7ispS-xjj@eP3N)|01FN73ja{PlTZtuDWULIY!QVG-26=&k<dX^j5v2~x<F1?w`p1GOF;UUy2ao!;+XdJi#^7xTYxRy-u9ls=s|gi;4%}c^%qC)STW66=4(aJ9G;+2%6fGO36L6f=n&v!gH?n?`^SY(u7=2sR<Oo9(Ni&#GfgIGLL}K^W<~%foGM#I<-@ATH3?c-IRm^YL@Es(yl#2&-$@!oG}NqAm8;jEUlok?8i34c-d7kDdrJ*sQ{5>ROa~G|@HL(qB~-L}LHNz@-OaqpGq~V+mk^hKHxPsp>FpQvZMuymJy2vew#{>_#Xo5@;Nan)Msp?3$vB-lq6&!kW}=4f5^$o~OpvRUcBs}8dR2U_Ofx+Y!QfRr@>L_yh*!+Pbvwx0m9>zA?yo=cj(G{16`%JttZt|b`8bwPbc{ADNpyfeYs$kT+>^rRVYs(Oz3|IzFW!{2=H$?e<~&5Qi44y?6o!qJ{#+AjnIc5Syqw@be**BN%t__T%e_GyJ(5Z(qXB1jSv!I808%h}p?1-R(X-8xIMC2map*dZgOmU^JX!eT%gZJ=JFA<gWQluC6`k`Yv1e1Hm*Zb4`SNi<(w|GueY@dup;*Rsdam<$dre(zQ`@JXB8@O3v_xyNAOk;Z{;b(Yal<vV-YL-yCi%h8pIRL)k=uj61&aihzJhxC)`1GM3=x-LHpSBDn+a3*5c1nqGs!PU)3PxH&FqW~0LHV%gl529M|^w21QfdM8#>{fN;M2NF%Jwnf2NFzL2HF`*^U69&=^vvbgF=|Q$P#xiYyMUHNIho&`Odvc#>B5STb1I+>vc?MEFxqIm#rY+L%9n{Qh`=E1D!dRH8-_Y_R)r+-y*hPCVbb@GJZds$MQOS(Anfdo6j+du+#P+<Czt1zCYVzV(YSVMNGnnYq(cT1=uerS=yZ?(9-np)0f<(d#;&0|q@g!3dyy(3OI4YncPK;0u8UjC&z4UbLVGFc|iK@0rO#TI0YzOlTNd6znC6;9pM*!zMJHY>1ZVPmfZ<>ugO6wTJX`Hds}WH#zyXVr$=O<L+piJM<=>Yxy@m8dCJs3eqtr7}{7M))jY%l~Iww-L-`*t_-LDE$QDLi~DHF(asRcB5Gw>E~^nQlKg=jY&!em=wxZFV{J9m?aZPerQ>v;O&GyoIBQa`UvYvP3ih#H>1Q?8gymZ;EfApfFMYb5xc+6%x9PjgIWL`TOzXj#tjLYlcHZda$TP?>Gt>*(Kk?EDv(ggN0$(1dj2e+>kee_B#tPkVkpXyljz&~8FTm0Xz0I!?;kgi=EX-Hetin&%PoXP%_Qu~9C3Rx64a|&m)qF3x)f%{bCSHtFU4VQ3U?S;V@aCx*gro?y-h{_FAP%xeAMR1{iJ1YZFgTSHeD2j>{Z@WT+mq~k<7#kQN`3Xdl%M%mr8|bF2U1wU(}9dNPA5|o^*+&L1xCSs4ThbZ5Ng$NkNVRUNNri_w&2pFFvi2h&{cCnH0*iHv460|QaYAaUNC#PV_BO9@r@dm-Jf+_?xTxfajJ`{)HRjmTE*I}#7&r(6$?51)`5XSAX-5|v;eHjHn|hI(lU~i55{KDaVXb+<O(L%rO>FejKHdeU;b7IpGO$W!7qu1!)pCQ4Tot6Y}T*FNST}_%wWXU7<LhDuN}4x{l0J&pJuERs{W$`?npv9*fTwmef^76wi;(jR>7+I*yn+6?i|7(mN1SvfvU1@3631%YjsLNB-o+)E@5Q*hJQ4=xO$+zr&RpMenX6>O&1WfNVCUcJ_aSs*c(PBq6l`ODPJ=0!e^Z6kU-!2A|lGpbSbD04oWfNnOG1;RLu61my==4DSvWf@w)Q+&kYML9L`wihWxnPkOCfr>{hmmbx;?O6k>_8X%-<w&ruMS-18ayVCBJq2${2IkI&7zhWkGG$HPtMb|(j!0Y}$Vz@h5aB}a58H8c9{CGYl03UgFXbH|pYz?pZ2+^Tw%7y)Qas{yxIs@M#~b;Zo6{4ww&a~m&j&+^aqj^!FqQN1O)fq+HemLK=oKaiNMPc-<@g7PLHi7;$&{hdhO#(k1$pg91gA6ISPMyp*}kh+*WM*&)s{B`YUu3?RmbZ4yk^jL3ib8)~m^l|x6nt-Ku=PwT+=gM80F{GC=x)5UCG4}GsY}Mii)H41==n#i7U`mU>i!KytG&{Ee#;!d|lyOP}-z}KmO1XgtPSC1_Wkx+fzAaM_QnDC8KzZE&0^zw7Z?)wh{5~)R{vAg|KsBEty=5~7V&g4iGcs1eV}uU~JLoqWj(u~pv<G)TXAky@ak?^MhXjCrI)zV{)~x=bni4SIuXI8);wjSr&PRTPqd>D`%!t+nQ9z7@x}{bwHZ&!Yva>M%n%NA-=8r-&>Ie97i1832x}G2csm5y?+l|7;eep}>4x^E=2+O&K+707BmT0rzj&WSTu$3(`x31?-h#v5`M16`5LU%p-MTlav%%=ibUYKU?IS8PAr;?*Ka*VX${)Xd!8=n^+oUP5oPF<}s*4zVm>iG)LyE~gF5GxWFzD2I@7V&4{3PxWjMC#5peXnxju4VF$LoYtyt?~E3GLiwQZS5h<Cb?Ez*JX(kF!V=$1Dk^ynVOGfjVllH?s`QW^t~WG8vq#@-hl?7drv`@jutSy84!*++-WCbEYcrw>FbPGp8NOAaSU*yV4Gc&hEyq>Z~|lAUIfAAB<mL=k@sG!r@oSAJ&bA$lVBbaL8BEt<tGI_bugO;6RoPUP>ApR6aUq*AE2&8ah%;=Bu7WJVHUBc@!FRCvOS?tfgK{kT0_dMHfkZ5vPHLcIGXmY%+N#wI(rn0lK(jwql}611uGUheAgF=Nbq%2PC>L0Zql!Oo`iU0pE-V}As8wfCbVjrf_{haIb$iZm2FpmjDsi_&Rup)0^tK-mJNanZKHsZDpQ42fd%kQ0xbzYwwN7}JxjH{|D7XMdenA`9kZKu7)XdAJUUs(y4<qh@+c2DKBb=x+|Ev&*S&LmZQp2iA{0Usi+aB|NFP~hrL2!^HjUSqz4|i|1CSW^sIz}IdZ63&Xe@fgl8KK+-lHI6=Q~voA};ECKv(hG_KWVOq-g~MPnr*Y518-uPPF4)6cD<vc`U{Zd%Z0sa9an{FnK@wLq;{!%;_66eI7WWW|NYVvC7lTK+}0k_#XnL<+3Q!&vDtvgZAn|JbQ@@r)ci~D0ATp4N`X23ECIcWoAHC=|>xU%LFMv(6D~&yAEPiL%g<X*znW6AI{Vv0sI|Q{VIHFqk}`r%RQY@fm|2yo9esFW)7yQi?JdS52Y=9`)N>IR+4a!N}$oFBzdYab!FJx%SkO*Lrz8veB;hpov8WwJwA&3kM&sdH>TNHz~&l^so3j#nLlB6NnGN&Cz%6`muA0W0eZGuh2^B@t!6iGd)8bk^xW*alg4Y?VU3!zXMpk8%>sf+c>y1>0*bMcN>b45#$@jO^IHic;o}D3;Ea?15uqaYGu2e_+~h&bG`>Q!%DvGJ79`mLI3XT(k2B!+w`ADhX$0`Qvu_G+V+5#VFz7*OVCbh88_L@~5F@+AoJJ!IknIbnT6By!7iy0GO%$bv9=lpEVaA?fE{#5>x1>6&7)dyXRA_%(89CCtUJqxvc{GO@RjKydy;C;0y6o``rwA7Z3-#Lm_@%I#OMq2F1C+@vWo^|Wp({+i;)OZVdA^FT{xW34#e%iQD`e6q7p$WeBzA~j$h3TNx2-9iSCVWx&V#)omBf*Em|1v+4uF_uW~%6gix|mTe)sDZyH;q!ol3@|+Fs!V>@BiV)Lx6(=$WYI?q)wUeP9Ve$0VlsV96WSS<BI5I{r7V-dvStB?Ozb7J;%+IP&#4gT$`BWNQ;CrQ3LBGkeBx1q?^=b9AHDZ2KnsY(X-9FIw%RIel>J%WJ{9FsPwr34|akSHEi;49p`wwgujq&M?3s<aFZ)?8-gKuvbc#2QUpew&|8}Yo5@f`bE!xnY~8|PciMVLVkW1Zh#(qb<{(wJf(h_^8M9zma9Ns?@!3DHAB6WT-u8s9q6-WCs~yQ_6Yd1mIPS?(8tYJHP}RG#8DG-t1AT5L_aC?yqkgsim46eM9M`aWj%HPVGqv3g`~{f6D>pzDPjdm*bU4&9|WyfBNEFYrTO#$-DSFrBP{GZBc@~nBY3d;$3-M4_k;JN##;8j(EFpwCd*GR^N^wcuy2K;YQC^ib2z)nGMU~}px8R%?ciMa=#sxt{`a3k{FA`k=_18{Usiy-A?>9GCa8(~a*^Ql?G>12x+||m_&uyh7h+@wbIJMm=E`P6Brya!+yR76<vp^7`?#=kBsvCuGtCM5M_gdU3WMPNiR3YGn)lXpV;X9eZ5L_!fURgLIC@ppmF`&pNJ0xMBZ<0mx=^m}w|&)SG$AljFd6rKT@|K2Xx30-C;&M23Xw}ASG2+UjRi>QVsu*^rh9hTh?LNQvz3|=iu&z^W{NVSFCBaL+gZoQa{6Bd@2}Kj3jkv1*RpBO^6pJaoCSkaxfyD_o=6|HW65Sz36kpTr=_kE``bpYR_zjwpjcD;tyv^0k%J~G!a5ns!l9Jf2~H7PT3&*Uj>g-<zt}G)l4uN5nvHPwczl($Z;=A%^7NgM+A}}|C*YZj7_r`u3pBH!S9;OtP&&+gj1%w3?Zi((WhyAxBC6T4J4+#c9T}^?H@|#$4WG-c{BQ0Ubpb+lFn|Fxu#%fELiSaMxIUA_0-@NAxLam6^#5oUXID205@rkU_=iiIhoYdzhUgBzNLlCyoJt4(uT+ZAbD=MtgDIDQwj(<C5NmRpFVd)zIFd-4%@oTbj|g#AXrRgpcU#b?w1g$+P$MckU4PkBc|-Ij??Zg)8Jo-k122axfcU70H9<rP2F^5|p<q<5UlKzpSp3<F(%A{MY7b&}>423yrW?9G^H4|ExGATjq5b<eqjcmoF!4&-D#WBZnow_jfNj>(aU(Eu=1FQAu*5%|Pe}1o7w5#l)0Q(Fr9wt5%L$mhlyT@Hea@&6qttvYGh!ZF(Ix`}^TRQf5Nbowg9dROX*eENFv$d>QHMrPR$hd4fILXb#2^&(O=|v5V;<)JM@gVIB8G4V_sSVn(~>8A`SsAOmSel(P2Ut?v^qWUyE<2K(kWXx{3`waEna>j+r=N~qEVyu7zwj8;yg8gqXQASXZtE_6D|?(3?3hs-3XcOlH46ol!Q+YYIIeax&sf%3MErtxeGR+PgHlgJ*wkmiAmjV)NJug9SJ0UzEW9ev>ePR!@VGT&!fmQ!+<4r90L%AT(ZLVJ4zxX^8ckU6M@;o-{(pps_g=C7lp1sc35mYOD~91{%>{+O0;FOCX{mmK0;@5V7zm=UpUrmo*N5ODJ!#);U6fyzv-{exvuTg9c6eIzBe4Q-;D&3UF7^jTC3sn=`^YTJc^FqZXJ_DS~eKU>DAVde9h~LBPo9*0JpqT$T+RZ=^AMn9~W3BjSM3(OTi@9B#DJPO3G$Qfh~HA^ahvK&jFg)?Y+8BL&@P$V*v$F;YFuOlH(OXd>o^)rVaU~xU_IHEW1Z+nb=K9MPSZA&6m6+%*FS52Ra<B@b)93&{LqOmIT4!bVS)p4Z&I#6WR2F(gJ98<VMBm7|*Ocn2+HIJ0DG;;8OO1?*Us;D!}*iOOUbjEf%O|MN*^!c627(2wDz<=-q6WS2pkXEc}l{$RKD$Q(g%lO|OB;@CcDVWr2laGVV%5#}=VW()UEGMFH^UD+yW7t3Ye|%w?Z~nSil<<^%!6Lr$khQCCvpY=-ZkVQnB6tQ>~b&^x}mUo__~#G)=AsE#T_;wV|9DO_i6v(wGE=-dn{apmAJ^=sH{lGWhpeQ=b8lvB3y_0Ia6`NR>wIIOPMKHS^srXdr`AX4xpC}=3$aM=lTK9MOjTuEBmA4ImbEqClG(uzw1L=n@c5a8}F`C-ehl0ZV;0yfN{A@vYD62bW2`&Nkv0q41cK{h@a^YyyX29fLiw?R8_pu?bu%`3iYE5^iQkGU?Tsgv;DzDX!qGNNjl0`lX#>zx`F@^|$F9+tw(ktDentu7O&{}S?k8pH3aLagjnZxqJ8l}Z4j#<@v)G+N^(T38Zy;ifG&MDi6!ON(-~EGPwpC!^H}ONs-wFx~ikeC=v9e!s?W<L-7J!bYS?;x#Ge2oP}>iCn4sL86+N2M!F$=B6zsiIOj=I{&y|Aqlua9HyY?-RRS1eNL>5-e=$EtR?XzczWHx!~czORINE}+Nv&#vbR(%i*opdCZokz<-7AAJ7EaQrdW_pw_g4C<=pZ0J;^9?opazKVabsAOxvdnYIGv9uKVx9n5JsbC>J&%fOr=7@$sg0ybykKjPr|Ox>U0;xTx}P%|Rd7!)<+cgv@U#(3>8M8e80;N03!_c|jEbBrZWAp@w1sm#8|T;FrPUSwCCRFgm(bEsEsxgjrEl{=v|VT{Te#k&|)^-6btRiJvbV$-451ybSAr7Vrfx%_(p-IxA~DKE{i0XIt9Y+SxoOkA_2g26ZM05FIGbUXYB~0^NQvo6ztZ;n7*3J+k5qG@)BJT6Iu(NI8yO-Z`KeJ+_&Lt0dUzuNC#e*VKPaE3g8;cUT$m+n$B%vpT-hnXJD4+t-D=P61|JC=$v1T{?goM!_NAxv)tJuZ!1jNw(k~2UDi(-1t<(^mP7<Y3BE<4ep`9QA;sPvCJ#!ieKy5V&NK-XSe^*4$F?1G;@|xwO+w_v4rF{nu(+<NrF1VBQTC{qQf6(Id>hT$_v@%NH(P)*D)+23XH0n31HcI=<usohf}K{8dA!;U>ID7PYj_ToSxP1f2)nQg95@mX1TBm*l?C&=7t*>b@JG*E=jZDVQBOx+98Onaw-K1AIS#lR*NSuBAr-~tV}Pe;0Kn+XdCL(3#j*iS4ae#MfNIB<KM@JuQ{APqe@X+)eRBVnk3v|OYu#Z#9y1lIt%*y`aOz0qe)|CESVQZn8r@g77hrFmKOO2SzQ!5hQYGIOLYXi<byFCHV(VK`Zs$nI5hIASa_CmjeoqpH<BA5aHt`|KvUk2B%G<V$AlCAlHGZu+JHQGS9l56SqT9{#!-87`j(IB#xY%PdiVM?h%yQ#n0Ja8k|GxB*lO{txDIxY`F&C}EWJ$9RQaE^VL>CF-<T+R<m*mN?2gE~^ss5PW|v{8DQDNItWlqra_z;~|0ZiDFCt$e7*P<ns~38xGe+h-?bUHZzGtE!-9@{Mjm->vEs=N=b*_6T&{r<z9Pyla>SKba<`i<THKqP=XvwfY(~9~27>S%=#MQKlG~@HiO_x)fb#Bs44qAAIYlb18#-X=<RC|t<7fSnF3Mz&g_?<2?$8%&yx09sk-6tQ+o77XZ!1%)42NK?Q*%Gsj4=jZL2@HAoM+HR)FDjry=t50(=Sx}FD{U6|%4UZ<tfQ738zyOxG66Fv!F|d#iIM{OeG=^h%Hw0*URVV(w<rE^Ml7^&CG>j;XhdnWqN_wrhY&kJMgby@3MXe1h7hDV8jfDx^iogCenk4k(WFsNQT?X9&JEd)2nW6PKXTA!w5%3Qr>(G<E<xW;{H$AK6q-<A$k`OJC}UYrB!@LFd{)s1g9ds_e0V*6b+sB@xp`3qQs)n|MA2qdO3iyXER^6M>vSz25qbmhwf_=>lj((Xu~Uf)61IN_$Vv21hQHLURC~3pr4RQ<n7)9FMX4*7l+2&5Vl7a0Ij}s(I-kM-W;IYaqK_?Z+h)P57{YA`mgVIaj9HGul0>)z9dEC`_VuxVcWQ!k0*{2JxM81qvN<3Ctm6#EN!C#!c>B=X!%!YR_wl~+HIXZ20>X4E^mM!2$-zXTpt0a`pj`7o!M!tSMa6A7?-N@Z*-cQWcXMcix!tkHgekq-EA2rF4DN87Sic8xmHL)V8pZhbgzOF3f#9@FR4%Q7f-pg(iP;b$0g$25vQJZ-<MjW&yees&+#_LOyKow%?(aA;pK3WIzGrxAF}q;WuH#hAaY>3{q=@-q)u?=B(KmnTd!dMWv^nSWi|g9BiWTLUV?Zit@T6Y73K7tBhzARcj|LS3uQ%HY7m@fY0!=5u1rTjGNdZv55QUMWMV*F2`7||+a^o{YuQ(O8IS#T~mm$^MS;S!_PbGtT%=S9ba`yc2h}apcwCV8CAayy|>5f45C6QA6Xs7+ot?&g_SFGbv2oGa$cE4wK3CbpE$dLmAM872>n5zg;GLzyjs#*gX;?ticp#44fAFn>@YpL{ZAv;^LySspHJ4=L!^`Y22D(0~sk<xRQnCAf@e<5~E2G^EBeIT(sxk<m6WbOK1NuxQ(WT0j!A-$3}LB&eCUB7xz9$i9?G=$aU^Z}X+HUHY2)TyG3L9}xtOyqXLsN;Yqh8d}s3Pn<&O3ZBVm?vXMHI#IVRNw*V0b4dyb=v<=O*yz|?}q2ArIg6lFe7F&h_YJI;~|4k`Re+L;oMX>z(&y19do#j>){dAJ9zGi-wE*ev_+NtXzeuJ6Ymi7FLJ+w5X!iLMbvL9n<SZa&>|lEP+uH|#;KT@NB*636XD*C(R>lkVl2IR&sqX-Zy)z4ga`IM#Sw5L1D+g?e2zvvsyD|82{rPcQFq=(UrJ!0RUpJ`@AGhefe^UIT)$$<w4wkPoz%3gkiX3)y?R#%kb87XRM!>x-TZ~ZYhh~~jSy`Cx%Mz89u8k>_wJ*hvOHRx0s<FO(u?MyEA07WNvSyIR?<@8Wg~JNNycWPgu(7)>6C`jR_^zw(rj8WH`x3Vf-3kY82|)a$Tqgq1yb~BSf5XXmka4{Mrzl(01cGN+YH(=HZ>R^{QSbwT;;px>1wukBQ8IvnkY^vhr{Xsb*U7?^ijWX2FjC`ZNzi&h7x195=By&PEykT?}iY;j*WTW05GSW@z}DM9<txEV<slS>M>Wn3EHob=70LVC1D<fL=p0^o!h}!*J9oWkKY8C9RLf^+%5L*ls~P&TneVG|0yeAO{`%5<mn^hZ6>8N291Vf$#$sk1a+-+0Wmo|21Miu8fwz%j3>%A>SBws=k2SmD1~@A_VsHgcO7ydn&BYKnr4r1{(l50S)!u>oKKIEMXdNy1q4T|@vQ&Yk(yk*2H5HpwFi*LrN(ggI6zK>Xq+X|+J%ut;5OS#WA?z2vHew1u$I$JW2b=B+5ikeS&DwfR2rJWY-y>g-wR0)5WONQNU^SP@pKh!JIM<^q<8)tZ#ThA_rF|Bu#sf0oNat*!P?KyMw$HTqTa$Rmz)r+4P>xTDtIbjc`R47cHr?}IKd{AEw+FW`^6c&#lE&YK*$pwwBk?jH!)K-r=u<8BSOQT_sr!BsI-`?QX8bpP37jWP9&z33xs*-e4UDsC{>SmNvaRxac)fdEi+_<Efzqui5`?6#!)0ob(o_t0(IE@i(>idWKQPA1-(+88E!wp)R7*xy;*^~tHH)L2C~8{1s+JWJaB#7o;xHqh3&ziDd`wmc~Eid7COF5V9PST9DEnSv2+KDV-XO!szuTj`%_Xs9MAm59B{T8qxDor%`_!9a2Y5>g~K61eu5Vc##IqiPcpb#YDRsEAVy|P5ZIoxtIp@1#uXh<t@D<Gp%l#F!NX~W!dV_=$Us{qWosLN7@@&20^8<=Jx3-oyEf)O^?7M2L83<~;Go(O_rqN*(z-x|mQXfx8-z2EN|C-LFU<K4dyUxN7dQOiytmatLz&8lNl>KPI5(EUb1rT5J%A<i2kamiBIENX{Ni7naGV5MrKvQT?J)cfNYeU7paE6Yuvw~k3S1*u8_L@jJ{a3dZjhxSnuT4${Vv&oH=&-SU@IFat(XYqPd_m7?*iw6iQ^81{W}ezod|OkD>HpbfFxw5W}j|wj@X5WX5wEj1`>2}{9MA<4t1{E!cDSK6=havE47M41ix8?=VY=i1RkiCnwN^)kRkm=n1E6LNGS>V;%ksttaAWrNv8M_B5b<U=}*n%AIE71{Q*d-96)jin-@^Hz11#j>S<MN!GJU4e#At_uHyk6!L&yv#_&jUI+h6#BAEs`_at4(ozU|Fg9b~d4k&oP9AHnnMI^F5fn+!?1V%?QeR^pRJMo9fIMlix8Oac#7RWd>!Vy}B%d0nz+r?86+q2=mr0fUkuYqZQHCYVQT&T7jvT768kNvQWG^W}#Cfaa;D#+NGfJs@H<5-`=FdbrVq}!)8xPn_8Jq+4OvmwSvmO~$<d(c^f;;OpwX9j|m?S=zf0Qxb=5k`nV&z{Q^^BiCwN(JN$%<i#vc3+YGvX|0L)5{`#1PjFXW%k>eAe6m`?u$H#zf@4nkDzj=4{;o)%r3vAL4eNREbb*ErU^SmLKrYRLKM}*l3H`CJGGXLl{BUfF@I5pzGMAHdCF5(+|4>T!t6Ez6ul!>^;vueYS+j+0PX8N8|ky1y{k4faKwXCj%gtnBb8pr_=QAG`LW@Kv=&_|NuvA`NBLLOzr|4hqpUm<?3Wp&%KUg6|GZl=Hk|5^KjdIzrQfL5_+Ikv)D4@8o<1Jpovje&D(1`O99fv<oK_Kf23L69hIEeSI+4YB1rCUg8<>(If26vB1c%G(y3giFO&2V^3=8^PJA=z7<at)~6JMz}C=-EH2Kw|se_dXQhflrv)HTTd^+vT~yr}-b6yWot*^hPc{IM5KkQ5M<i*CAZs_Ez8&*XT*KmR;5udRo5fP3G6B8Fg0X{lbuDL~w*gpL5NFcHF2hWlor+!|Y=2;yhBRo6(Kz_C^$Us4Z%%PQZcKH(qKVve>!rSpJv^)<y09g+`SzHU1d|Fcj!bzHy!f(X(t7CAnU5pYi<7iFrXZuUZw?-nB&j0&lGI`QOFk7hVocb6=>DCm|JK7npM&OgW3%EFE;?31)f;H1<DY)(%sTjiPWPPvx*H@f!&r!xz^wTZ8*A<hynF13MW$vd1wm4i)n6U@7XLYJq|rd)T9AWGM4d146C^3FQVIbFrCN?{cEijmvBu=!hIv&^hV^Twj<NhoI$W{Zf|jvlMeAyZVes7wz1{M`{KVOeV(IItt0avo|1@)XfZQ@pOG-H<_eHeYKCsHt~=*AD>x+#K|a?}Qy1__6qPgSd(9!XFLlbV%2ccr(0>c>e_nV-0%MJqP7vFfbJQnQIpWKK2l5ryU5JJz&3QKm)4!*aQK<jEim$LVXN&XFDVfZ4$$U5(dvf%88No6>wT>%SK$&5&IrfX`xc2YDYL73aLI1mxj8q?Ej?e6+x6wL6BMU`_2sR#!;ol45a_+Hp9Ntv%08s_evE+=*s7NkG8gOnN!xd8s7%71je+nC(({o8l28!=L$@ckr<xLR*5@IV;yH<RJDa9FoyP9Pl#y_Vl{3i`vkxliLy+XdInvF5(Ah~!b}$p8bk`1?U*g9xlWF=MHN%;A*2CV$&NHbFnX25Bk;HPd$XQl9y2Gv<27-NFe_$!OcJbS6uZrXV{HPO3$UUvkX|MaGJ{+7oMTFRoM@*s@d$WW$zS7DuC-AB;BG;49Oq*P<?(psxc<*xFs~jS*cf%#!;-$X<I8VVe2;%7Y=ii)JC+w+AG`pSP70(<JPaF@>OlfL+TdJ3q%4~-L)F+`_LJ09yP+PdY&ixe#s_5LG$Tf}n38(a-8Q}=Q*j8A7SXH;)3mbDkNH~+AwVAy?=ZcBOiN#P&)kGw5ik~1Dv^X;-wsT-u#j)^d_ZiL`_sboE0K(Ve=UM>UYv%?FzJ`6l@{4#262ZiCS62#B_VLk#TV>K>+Z!V@g*v)Vj=sX5-F$pL@>Le?)i0EB?qW-qqY3CZNLK&#1(_6Votw&@=lybCU^N)hN4f~FJO1!1v&;7xqcWKGkMA|8TL9mF|!%^9|^spVyXgyud^8YTyfBy7g{_LGG;WFVu10KxlG)ky1I6AE^mcy9D*Q;k@6+wXI3S|CHaaPu!{SQReFukol+`%!j?Z7fSRCqz|&v@6FF|4LF_`3<svERo+o=b6!-i)+{l?(kV7dkWfE{86sDh2IR&zlX2_on=3uw@d}on1IQY2)CT|v{bRTXYa@0zAvJQLPp=*iyAWp=|39_K+P;qp9t}rBY(Z!E09SUf>?LD7&lxqVcE!)B09?$X?Dn5rijZok-{v|4Zq5_mv{S0Hvt;zwopc!rNCTA&3w{%oo0Z|3oC)RZc2teFy7h4CugA?7cM#*L=f9x`|Sq?(|>tA#s+SC=gC6zJXC`rR<?UDP;#3lTGHMj)j)xH2>)j2mL`cyeS6WLyaT_luenjA?BiD=e69GImfuE1EOyfW6ijrbH}uzcvIHI`tfj^XzsD?)VRj%+~%L<V@v<9kb9YtS}fuQ>rcuus6$s`(^F_Hn%e6(_TNbjhgsNTnZjoV%Lv!iQxZk!Oaz0ea9lz((Q#V+ks-ZH5vKAfF1>x(u>~s!#<K69J~3Le%<zH)OvP=0Jyk4-G)oo~;ulr2Dt(H2>L^7sfFS#e6zHnK-MOl1lvk<WLZ)7%Rc-)AkCaGfVIk1hz;6->Q~4j(pri{=YWmSB*kgrzu8BI|R^`cI~qLYH$48PoVHv2TfTykRF@oADdF<mX}DvR8W%75X)N#Px(&6Bra2Df_purLa3GOcrSls+V|jPT|k<kVXU9qoSb$*NY%TqRKZ~hx&gD0>$GXPG=DP40CdNNQkj!?V<6)|D9snO{7@$ceSLoKO<RlDd0!vw5_?~V@`|J8#+zM>yD@3Y6cJ12b#6#IoVD4Wj-3)bEdi7>pcbdV18aDcAEEMsH#n<}%SaM30mk!2IJ2T@>dTc(%?<A7)Ka8K*RcdF#}yXRE&uFfoA5wJlmmo23`@OIrxD?`JUn0&&39va1FkWbFu;gEi+68Z22X*YZYY;z=?(uGLm(ar*1?}m)ya(m)5Cr}b;vBsQ*?33p~eLhZXy(p5`+n~Ya$q6gjAJS?SA#!sI%xLTJvq85{}h4EJv}GzFCe73=06-_SJ26UPkcTS0rPLBjLqKMULTJiqE#xCw+jyW+TFxC-UWi#N3wIMh-C=bqddRI+C>-D;i9iLY(4?Sx=8PHf|^Q{>a@?U-*Bet9#JqftXZ~`E=Dt6)L8F;M8r$7(Ycrd_^2s^-|Km5xKTs3n7`@F@*V#>T-d8W!v7dKP9Rc6>`lXu7BJWsVQEp1%xxQH7gMvZPus@ra~2^>nNY=SqI|PC}xxtvM!~+rKBa|8wGVhmEk=Tam=rmSymJVdlxEzVQDFc0&#;5H0EXiR>6mXwj3*%gJ(D_bYK9<*N;v$_F?F**9ufk$O}O1-V3}1s%h#410ukD2#ehaHzQOlBWoj6tIa8<DcE3B#USqM*-Z$j4hI-r>aBN)-$df2084pcep4|Uwzn{0U&S@X=zyl`C#p&!q_9~Hb06$+aG*6p??Ylk4%IFr0O5!H#c5FWHGRUYaGn(fZFow19M{p0Jj?|LQH8))sE~UrRDL|UM2`l8(E&Xt_%&=h9il~>fNDs@`FVhA7Gu-#P;CI1RNFgZv1iO0ei<X;{o1D=((gyYYk>Q>1QW?WOCv@WDPjdQw8S~-9HOmcXF;$$vK+$vgA2}Xh*&w6X)4t6_Z3s6LT$bV$!J*d)yxN|()b8ERckWf2(j$nmoLy3$nz8L{@=7geXntrfw>WD`I)nilKv2ZLad1yw4q*mn3CnPyNk}+Qba10;(<CbW&e@%%P`@_K%hP`0V?Ya*F+m~c1YgFmVFot!_~Cx9)1jNPFHjCM=W2LQ?b{bv&;yw`_g22nqGja3l;7nI|FW$M^zchjYC#!pRlh-dx+23gS_Q~xUgUoaIlog9h42%wC`ME!WlvAa8X-dljo?wIWet@M87NBx8!vLeT8(S!Xs|<30uhgtew%E!rm8Ep=IH!%3BDIGl-c9Vlqp`tD!>IcY#wX>)FAnr)MT@iWFouSgV6BW?y0r!bopuN%L;mu~a~9tqx{Ig4_xH^*%C+Ljp{~K>&AiJo&A$>#^wC)6Z}9>`TvddkMKzzu*uTkCfekI`r!7uLvU>B9j#PGvye@=35ro=Tcxj>G{M=EJ{M2s=R|Du|D1{$}Towko1C_<v0oMPunuP<;FMtcvU+!q@l{vWV4`D+Cvxh?y+oIC1Xp3knrZ$fn~ps5!XL1rKTVQ+(Xh_SCZGZJyTIxslRnDNpYR5HeDkH$qgrt>mOt?GPXsFx_YU%3Eyk3y+9CTcwy2IDVoV^{ZN88BT}$EpBdf&@l8N<KJ&|C=Oh}AaB7TJC#Ve#RU;N>W`Ri-%mq%#n&{15(Muo0Wwn%5$h=v*_!E5KLtqpU9`SrSC-QN^d~?6gG(yssbmarbf&blh6Eo`d7UVc!5#9te+X&v+(Y)wb3W}fN-=Zh%u|8yBkrwRJ^>x!11j+2d?S$W!mS}}2yRV{H*dli_v62p-Hj=W%DIizE0ur&^Oc~ZC13Y57<&(loB&8^<fVSlz&(T-+Z9#tFFoRP21Pq5YF^-J-`y}I>KrG^!QR0C9sx?sx<toAJS5s%2hl&<jH?JKIbsRkEMd^Q!Q^WO61(%_L>r3GA?gHj6S%Cla^^-ho4<}~GtMYWq1*^)EX>~hfScGgWS#=pq29|ap>jW2qs9VHs7_Km2NeuHk@QFFHw>FK6iA)5#>o=}4>)H>}ZSjT5K9UJP!ocP`k(Xs|4u!miFd-xAjc?^szm#Y*B;Crop9-QE7^R@F*-F)#e3!D$bG#z+Lwkn?%JI-|crJgOk6jn;XL<w5er-I=QVb$L<y(NNFk#P#B7|o4luAe2I6e-xjZ1$n1`*dDTdzGuP|%SB(#5}@u4dp|Oh583_d4=LJgP(oQDy8cXoSJp-iL^JiE}`Sf=@s$te-guG!D+r6PBM!MoYQctvi1HY|GL*VG+nO`5sNAKjA{w?P$t*^6(P3*B&f)C0N2x?bqb*hyi?92d@PrK2J@MAfm?_j*CoFk@1K3!clEnHu82EO~Ogitt*>CSRe}=*^#{3!6}i`H$rnmaC}XwqQ2FzKo<mpOFi(~`DvDJF!<xeJY!3J(-d0aI>P-_CnV8|(9f78QYzAX!^MC^bzZx~T1DxzSWidb4%@iewDeYoVf0YHI%=C*-VBcnXZ6$0MJK)o2K1EZu?b85iIEBfHb0lz$Krj2TATYGuJ;BajZfXULB114ZN^$y1VjjmmW_D)&;q{0S9{3hlsFUxSNhvDS0>h>`F8>uPZ+Qh4s<ye#0{OZ(+yCBK)_DBcGUjL>&vOFp1ku#*X=GYZ9;*1_dm_7HsZkX(7{X2YpxjSN=cU!h2m2{X+MNO=0GsZL4rqB4F`NcxFSdo&X5ueC$S;@w$qwehtY^<9Ga)<1B1ud0jxcM2eS_<05{aCr8wsa+y?{qI&~HoHN&K*U1#la@XlW!>WPt)BFCd#c4+^E-qf(a$C&Z3$<1OVd5SrWzN2rib9y$wf|jz)B!-f)v4W3wTcBAF;cx~<|Itk<6D0G8-%qmsIhqB6-`Gvym}_qk1i8=_@9O#i$8#yO%6AYeF)&Mn;0gzEKJI|!U1g6gRzWv%m}D2aSn<c9pV_Pq&NkSDvn~vO{&fwd!KAGTnE~}E`n;erq)$W36vC4&bO-d38BC%Gw<qhxg;EHC)K?ZD+>2gl08APKENx3*qc?*20s#T~RDuWs8R(5wmV#o6b_=1=0|jcD6Yo!NTo(vLPmROz@aExF>Hgmup$Bx^)%^6RIiqKFaSY(=h)0-I(S;A!jv>s_Ss9%=fTzct&=8C4=h2<iW17@5Bgg1m)SP6Aro4;C>G|1wl@&N)8BF?t#@3N10;(1P6f^esblc2oc!Tyfb4@zbd9rq!w_7?|dQ^s^0a8NRB54!#i5|HXY@~f6-`A7weI=sike(N&?452n)#rkS*U8kQd1ruMh2J3)(YZ5-I~2Zo<5em^)8tRv67L_UCb5}yDPe0pFucS9>q`gG4a~Lrm_zef&HABs1UFvoDy6c8^p5!o*X}_lXr+!w!7*Nn0y^W6iy>Tr?LBQ^><|eN7&d&Xp--(Fk9;uHEKzcl7^DP%%m!S9(im|h`hBqhUl!BW=*jaaN`Kz-3~H91fUJe)lo8DK95<RE6JMSd>Q-%MmQ|n^<Zbs@6q@cR3Q}$CmafYC26kUT+Q*fg#Hfk^(4~NxYpyugGd6l=Yj<qNqBDgl(Jpbd)vK>H5sMvKZO+RBCpC&o$k&O5SR7{~2ZEtPaS&_U2@JSs@>Z-tnvC3CF|Uv*r8rAvq*TnDNP%lng-*opxghDbt<vb;j3GT|{V}}{swzN!I1iSJ3{fn^S7i%Ekg`=p;l>C_l~rhJt7D1@4$U}bQ?f1ApUjSI-KkRWJ5{JP{wd=z91&v&YbPp&r@===zzUh6!3PJu=RwCJpiLNdcmi+8GRS|^jhYrnFT#U<QSKchI{Xc^fDkEOC7CW?x34lv4*Sa@STZ;AtgtD<x}d`EU^+pdHZ)Y%Y&c`(zMyK=%zL0}A#2+z?q3s}0(cZ(yfpkw8Qe<&7#@@9AT_k@lM6z6OjJbqt7npl!%zZ3Dm1vRZjhX$Efd1&VNi|BM5RSz3*%)4j5He@_1T*=;7bpGP8v1B%n?=Dj93OuFgkX6&4^SG>Hs-^a^!r2(wtHTyi7Yu?AUJ=D9Eg+t;Kfx6qIi-oiO1wI^afxs_4^ly;VccqOiWTZEA8Qf!;j<3L~P89iApY)lqv%i0ib#CkpjR#j8vorhNtbj^&q*-u2`T)AwL$kj9J5rM@idKjFYH++`sN(SJGzY8i(TrDTBb;p$dH{P8I5`U)f}#3d~pSyjP&Z(7vgOO{TllDeOGkfd<nG}<f+^q|jsUix(Oi3);+V@PvMZw1H>;~TIq`$1{>%sb(%KdJHbsn~3N*0QH|M~0vOvQGk?t71>=qV$1nHUiyX-n|KHn(4)E7B7<PQYP?=)nFl@HZ!Swg+Z^_iDuh^1fq*^LGZNKBL~fzW^3wz&T_+g7@b*Ba}jKBQdWGoDPikc$jB~JK}}l5FmnVg-`nyh!kKx~^93QCmKFH&r`4q+VQMPJ<(28&LyLV>CBbafJ}v+{a5#nnCk9XHDf@jIP1Br5Svte)@qcxz_$b6VwofY7{5*MRhP1C+4o*$DZ8Bm%DLS6v@X@)iV^JGQF74C8P#PJmj1xzi;KcU}SXE$iuUpsmSs^prV8uys=7!);%?&9OF!AgH(dx6)J3eX(u?AzMsa}2sP}`ov?i!ky<%q)1FuG`4<iy~z8p2@w=Yt|(%myGFF&Kf4h%Xy>Y1m!auo}T(q0#I!l9(O^wx~Ad6`LIHYf@y;f{j_Kn&d_dy9cyPzMkv*O(gVQ$u2UtA<mIg)xKLRy$BG+HGtPSy0?N`?CB7SUv@o94)%+b5_jwfUISC#Bcu8Ggb#=%mxQol-V+i)9^OoqN#p-290>^3@FoL4f82j<w|zY^CDL}1x#J8$Ln%owVrYx&`m)fhri7-_#2TcbA-0>#9Rr<V#UO3w*E_l;Hs0fBzjk{%g`O}=j+QnH&n4Ah7(*w+rtXTUd;H6!>>5}k8Rq46s8SKF<OGR(-Fawst5;fC;jj1=@|*{M=_zIqqIyK913?mhd@of}(wI7_DF{=CsadNzO?o+p0Dnivx^UK%B>~Cob-iI0f6iqKy|*z#Lja`2#P2gCxgjI08-Zhb3iz8w_QMjx8Bu{0oC`AU3iX2`>tfYZl^-J6`IyVXNRih3Zt`0;UpndZ6vq++5d>U!&HqLew7lzBrj3@|g%2KTk55${>fx6rn6L7f^U|@xE;o|<1@UXvmb$n6(-UM_C&h~zmeLCZMIrQlBjJTBHqOw=blt7W!+Da9Kzf6Ge8kARs1u=o#3B3f?^9R=@zVOf(;okw%ex94ZG!0}A+LX|ZL?pwp8TFio7HJ@!2j|9;l^{iNjU`A&m2DBA$3u&1}-oDfdDoorEz_6E=x@|4Fn^wSqng$NLp`i>9blXC(~6bO>3=12VC#i-)-_!9WGdafK(j#hF!e>GLB=peGGhQ#qRy0yFs+ub!hFON+C6I48M94thUdGc;$h|?{2#io2GcOkqsoK_enJX5$lwXxqbVNqEj%j*+o=X>O(Lo2n2HtAg1sfK68`HC9%-iqT8x~jOr~3xjT`FgfDPAH!3MkIz992=^5fu&?XyU;UPP6bR>(-(R7je;_PwkGrrLJY$gR{uVeH)^pZ}bA79Bgf_vS^TU*>*VwSDlcMnNtW3sJ&#Un{vVyH)i0BDF!3PAXC6cYe)lBfN^=yRn~8_x<2K|u{Hbmx5?iIw<C=Oq6Nkd!V4%mNHM1G@g4EHS{0#^wP7>`Wa+N9DJ6JfnU8dUO%7X`*W#;JKL2WJ!@ECEJp$2Rz&=ilVroC;$P>0>1*40u16JE1C`t4t-l@G0Ql=Po?riFuyYjxCP8NUqepN<4$~(Fw;9=4ye^YJ)PPbFc|n)MrIl7#}_6il^Pt2Z!x{qxZnyIzlS6=J<8J66)$SocvWPS*nI0wJZ?ZO!a1S4`r?LqwW%VM8kn(`5pz%9=D8i+-7W8{QkBVIq-YYCZCrmVy3J~>pSma_!wkrcHQc08X}Ib#uhDo^9_Zc9XV;}~V(s0R;2)K$&D8K9$YBD47`S6ci5bjaqi;pbwm0d&?!%M<0Cz1$%+h+EC%#CZUCrmC^55jhV0aRE?sF*<)Gf&MfI(z17g+niA$X+_g0+xe=j}>h2pUjtW(pH5KSop=&GS3OZ<Q5+DIN$DVOWQJHA)TZYpzN2u#TH{Tj?2Wf#F7$3f|vk%ow-Z26pi_I7m2DihHY(lONdvf|nrvQ=13%`4dSjo~m=Dx~SZRJe!RKH`ui3d@dvrGYLoFqT+s!D!Q52ldjQlG_g7o(Ss@O0uN&t<G4j#V~cEYI1?!wzGX7zR+vjG-dGBELXWZjw1Hp<?y8D5t8I9}pp0~Rjs?gwnaI5gG8jq$BhoBnMq{Q;sYC0xT}mlp6J7|2vBhJ81|?gcoC#;r>?0L2m<2KB%k}h}<GSYHhr`_|!`9?c7z?nfs*2$zf{pf@=o`&9kvF1lJYTu5D)x=}#{D<Q6EG3v3~cZ>oL65+?u6>iX%ISWAcX5WKnw;0ISea?x3z1Iv>IdPCJRXf;X4<NU1LZdWubHVQZ+~f!x+z^6)_l13uP3cTn~M)`(*Cp`gM%V<KdzC0irks?Q&U+=LrQvF$Hlq5uFI;hsZu(^!$jy@Xwz!`23xd>YE_8Y0KTqgS(fap%g$p=cr1-g(1dh&-nkiSm)|kP<Z1gk%IzN3_>q@56v|?-n_tYFZFm#Uf+A0#{8|;hQ5gL7ewdyJ<{#y#E%{zkZQ6XD#)R2*de+s#ufFq<x-_`aj>XG)22T5MBw;w5*$BF!5s+;_NJZ*oA#3O@q_>gSHhjJI|XWW->UD1QLM4sIF2)?#bT+E#qzBZxu%g@x3L2VU&a#VhNQV8ftZ5&xyCSj@6R!JatdX7EEpx?Fi|Q<73aQ=;l{ki5fvhwM5EDhxCkh!a=dYqKDrv~{;Q4o6LT|85*n8ZtFQ{Iv6mQ!Q$Zpjk=zMMM*>MClINE+=~S4j3S;gqkYL{Kn1s$W>afZX0%8@1&YHkvW9oRe!(CjZ@|-Od&0YQQMgsm~v7$&FYwT5+1dd?R--F!hJ`sE)_+eEAS$8v;Wcc}~eRXQQmmg>Ng>8FVkaQ%Hrxglb(Yh`<!#F14bIcs*>9^wWuxE%d=<%r@Tl(qg`cT&GP_lEXmgN4Pbg5{){`4Q8n;uu;6XT;2``OaFWB#x2n=>h=c^?6)q?3gjG6|c<9-%v_A9^lp+OVaFxfM~b(`Q3Dy`280cd$bvVft=G^R-ze>C`dCB)31-mWy=}F~?QIbg&u|&%^BEC{};yi)NdhPkb`Q$-Xz{*Q`;a_~5LOpGr(ti8%`0Y7&KpWA#aIU#{Us6Xu<uCVoZ^$9?AW_ld!E>ss$Ntc%_zm7sieMcAZ?o3c$VgyBmJsvyb3)`BgIdpytaD?;gyx_+Zi&;xon1kQwe-7BMpYVXtPN$biq@qje&p<<UFR)Y$SpAMLZ+AyFHJ(KP<n&>{)iA^oNd1FjQ5Z%=!7T?5pPVqG!Yc$%5E~ZtD>ew|ZN8{39#@cEVwhKoNhvUnwBs-?=Xr7}&F;^<r@l-06isPzb(=cDeHdTY9P0(y>EHK3PQnG&;*Hv%WU5-U2@7~HG+E^MS;$h4J80gOV4qx(s58t7bwL1^*i}gv#5PGeUUG4Wp1m}(|H4odcQjN=wJ>!h{l<~O(;bVWwPL$BaDy4+bzJCrcrP1+OA1f4!7<mRj0LoeCjQ!mXJ!h{S8ZG>JUCIYzegF90J1!+dTI-}PZJbX1;mb<d;ahJBH<=36QkHKkOE`P_$NBT)+x95yoYo<n-m}tojoWXIuy$pK9UC^ClS*4Z#wp`_^cne=@oALo_Fv9eKi1gOYqj0<={L2T$c55>pHe;<DV%L3mD6W8l^<iYb;ilnRx2T#-Y`Oj9%s{!{Y<N*@juo{{X1HxZ9jH}{;*ZDTetoyw6IEl6ShZZkCf8NPAO~&j*?aip~ETZ*Gop?evR>8gmXUh%1^jF6`nhDLIRzKKdVRR@Ih(6KIcx27jh@i0tObod<$!QXrYDZq;f_GzhQNHHxcSyzK*kaaU-hCVg+LbW5tVL5vu{hvD``qIu#cU5M0b9Jw0U@h9AXXxbRLy@3A|H&{Q0To^-0uxw(?Si6H7Lotec_VH5|#ff_)V`H6_&aH^^?w^2}OH=<E@QdwjBT9xN>^Su+l?&N`NF(#!+dY*@q0MB}_Dy^!jN@JU^_M@*0Rd^$J?iMps)Z5+E7e(<s`>!84kEmlz-j*Wkm@)PF<Z5PNi(`o4JO8>Y`dRCojvI^mVUuV&`gbz9sd{jmw)P)ub(}s`xH2n_`}BRPsuN&bhB%Zc37@nc$BmAK=R)m(JI_xD2nb5UJ~9-aj>Lsv>Oyo|sev_wjy3a1-4iIPDQg@K=?f~lq<NS>XLMroP3w7{O2~Q|TbJ9#*&oIHF-0{hq`2`lK5s<tR2&^^FfVY{A&^J52UI@0gdXElwwCfcmhmC?ybd^k2!J9$2tW})5cGh89dew{@+(|;wl*81Q?lh6X?)%fbox-3I`ghB6Abf*f?=jm9E(D!JnZS`Ie;T@0B?W>6!cWU9%sW1Tm}w600M(3X_OBfG;qLx0fYrip#h{7YN!Dk*huNvdfGm8X}UZpz4}}Kcrq3-gL*Wh)d;8zpNxGaDKTbGjg$V9_WxspE^mCl@aK4jbO+~Z3&_7VXPx$8uolcg7StjV#3#sOEHK;&BG-l7N5SsI#C5CP$1)lt_?FZ9?sH6B1D<ZMAOOE@X&eloVNiy9J?f|t{aeq9C>KfkM31WD28-{qj>PMG8`Ojn5!L4_n*JPJjWOLZB>Sk{h&h^3D%|?CF(AXgu}E_p81r}la~%e_1Tyd}4P?J(p*R|ksc;$@i?u%1L@<i4t*fD+J9+RNfUafo6buL~z#uyujwcd1B%dQP6%RjOdi5C}ixzTy94kDOu{uvE?LYDx<VWzeNP#}ktgxd4;|FGuSK1drXrFxwu7KPH=C-(|_ZAo+G}6`F3EW}EFIKr<{)D|T)#=QK6mq2WSy*9Hx3evL(f&J}F72yS&NtzEhdt%9wPEz1lE#0KAMJY*mx0?5#26fA?ljaF=sWQHy={$f((W2t%J_EDNZDhg)mHcVY^9|gKh^`@rEMCc<w_@{bGq9G2Q<*3@}rgVz4Elw=WHo^(vJ+OoE<wtx*$S>28ZJz@SrRGka>_`z?M$ZcOlM;poqK&F&HrJC{UnGh}9`xgbKGmtN%x8XWIp$;|Bo*3x@&jNbr?3%pR5m8X}qn1_S_bIG7_i#!Ceha2bGNfXO_adoRS}-iC+)0YpGNuso^<5qH5BmWLy^MI^rq43{m7$^KU3>ZVc4$`=R<Jh1XDZwm?*7_8EFVQ^PvWq(WUPe^tRr5C8Qm+7^V0RR91qd)*49+Hg&0)aRn2x64857Z$D6U$EoNo2K{G=^mi%t%ET7!rX27y$qQ0PGGsqJd?_X`O^}#PuuCTo@5~1+2}nnS;!JA=$pYDD6hx;xps{)2dSAKC)1A0*Y{rm<d?O(;~k`@M*4~A;RUPpPHi;E1@5DrZfNXqkrhD8ZGRT>SWMYpha!66~qOj(?Fcn2HPBos+;{dJVDoWhfz@8y3D&1J#ilz0@l3zLw0VhHjBz}`?3$uCLegn=cAZ3uKk%-uJ?c2!;oK(jiRYrBWmDGT=VH;c4yvMCU=ukLm!?UF_vS1X0EEMbs)nV-#p^t;7kL|gWeJvcqOuSePmkPtP*pN!L1*6+)iWa)rT-=RO2KYtaxggG;LTXCrkoOPl=R~7!bZ8Gh&~GJ3-+1)Wl6fHesJ*dnvQaLq<X(gnbAUr3)Vb``Nrv%q@Wp1A3wQ#rY68(S0Zgx_oPaei<QR%t_SFi_~)B%lHC?!I2s6chtQ#Ot07{-HRi(NNX#YtM`)z(`6uQ6nvc4as}5Ln61=Uj(WbOf3uOaS?vXZ>gqEV?12Lob2Xj8(M^CpC1CdN)GOw?uE?cgt{aF9u7`rnz`cgOvA>rc$tRLimjMirNbYP6p+!pdRV4odKDH1Xkj*e|1c{BC3V099250t<o4#C^s!5$NxHh4gzW5EtGE*cq5DM0Ub01(Y<A)>130Q`u^M`pE!lV|<!D0v>t}@P+nF5TL|M)#|l;(o1RDHn)O$#;^LGGB}5AFh$x8KCL2us+a{KwUt+sS{O9;U+BNTeo@zMXDw?x<55|I*X>QCv&lo*7TAa0L;hLR7f8qxUcM(lo-FMq<gfa@4HPN?XRX?aZ0ZEH{0;Om1cyFWf(o^Xt%;fT-PdxG=+ON?~*_s3GvJC?)oVTS2vVvEj9M{EF5UeDENj;(MU~c#2o#?h}t5=K|(uyX1Qx>Z8zW=y$K6qi%S1gjoY?i=3xpVpo4GAdgIh_bd;bi~*k8{8+OG3XLmYxcQ!4KCQ-qPI<Me1;cq#&3aC6$M6>Mt!r6<b!4N(f6dmL81sichZ;;%#3Eh_Wabm9_<x2}^=K)5N{i=VPmHZ3Y>L;o@TdVQR*^=C1Tgi;#&{F2S+&5v1g!kRXKK}Pkf6hO<?qqY9GfEqdP|hkBeFS~u!h4)3FgpNnP4c5v1Cb%a#Z<sn@zLy(r*zEVn@O&BLIUfem0?yGc<70v<dDMn0bkS6hq&t9MZJJH;E;g%IRL9jx>$M+I&$qSuqk21G*4oScTRR{1cy{=nB;%=CX;Q2^wz9JO$+q7e*&)g_xI*Fz<oPj0jAbEf0v3fG*GPqd(=YRTCjjn-Xd0F7Rn_d$PT%Lb^Eg!zeiaiEN^#dAyQ@*LyuU(aBsOHrw8i*EBCby9Y`jd%L}e^&z9x4>JkE&NV8R=7>k}7(qZ7w(JHt7=SO_BW2pTHX-A>%ndMpmM`E~G1l!^V$Y{XJ_AD`0WMRvOp52>+zAm@o;44?cZU>b^a=~Qo9gd=$6C}Gf^dhZQF2LL4fyyCQJCz|#Q-G>HVBAU*u!mCQv2*EaD~E66#6Fb1v~cWVyuNBSp9Yql0A3uH@h_5E5lLbEFUAT{)>0i2ncO3_c$Bn5pRD1V*|?+JMb=sL%|ZsFL?if_s}<$MDJ(sN!m6@76x16wk;ss0@SlM98ho+cT<!Cj)Zr4*+NupWU+@%Blnj&glV8%gCm@DQt=E3p`F90QeQD-4$$d0!1z`^;s^S_D_`H4<=qOp#Q{h#k?$$WrmpM67f>J)pxp!obDbSxT&zoxGgf{s|5~5}p=%Nr9@Ra`)6@{85r@+TR>Jz3ne;M~dmT`Ys5lo1Vyp`22g+2hM`kX-l|49u4E9S!e0mG4x5pfTn_U-vmaVWCu6n+iW^m%C(I-B>XLwnBg9t~c%pAce6MJ)Z(xMeME!s-P!6cb!?|IymTjb)jhp$nAdJb1=_>M)&1V~MrI*o+2c%G+4{7~Euf2cA!?*IkbJ3EaS&Iz2~Khoayhk{22lmGao{reAbQ5#3FmOf134J{GCUX@P{G{P>1NSmb{(~uh4{v0OhlWiM-=>TQXsl$ZU-Kn2a5>~40=Pbe}2gEbyshVan8nbyeKmh74;22z_Ma+iGX8TMYZIAezmI^L}H6MWOW3Zd>DARi{J?tt65B^eQa-2VKAhMNaS}lMzych!HWKhatX@Z;FYw5kOd1Zl4NN-L(A((Wmd>MSys#5kh|H*F7Y@t90em(-{++GFN!m$7|zc@@Qe7VC6Qn=-{HnFBtm?sxFRnU$Fy7^SPj@(~RERWu!_6W-)>YSh`@!;A;APYmc>F%0y?bw)^C==-!{j*OYRz~8R@o4=Xxu~aR;tlE%DQy>&Cu|`*qFf5Rsq@*nbS&tqQZtgwkj*GZ+k93Y`6c9BH9H9d^qV~eFWAXJz7W51Z=rnBR>1Hx!~T%IBj4UY0j)nh1Of<N045gII`N!87c|rd34yzbL0BQQyTum$wE|uUqgX%uxdn(hJ5i-hix6FBmx{Bwq=F2wEe8DV(5a0$+c{k6Rfnt*In#prUZcuVSg&)sSz0u|vma$boP&8DExtp#bBPzos3Z*;kmB6%(Rp^=xZY<a<q`nL*6~9_c^q#2HB1)gRgK8Q4h$utE55L%OQ^nS>Yoz@oYxZ_dtpq@B!}=gq<6H){vXB`YiQ(ixGP;#5#5;ac!0($@eLZKjE%tL?>PGd90x=KBQAnn`cJl%kqj=A)rj=vF@$Q!l%X2lkVsWg@>S?|=j7r!!e*o{MVxmicxH|Chg+ZUgHjFet+olv1g@BO!bLTLgcc(<uqka}MJzku2iMZJzPHpilc~$s+^WjT@WCN>5)o$&w0oMrsS{Ro(3RZ8$y#z>Bg29}R_69v`J?NB*!Mv$+?E%!{YskB6ri*)Sj};(y)fbEDPvZZSlBjC+YIo!2{dE@9TwK%>cSw^)XLp`6J@~pp&pA~6*bAinW5`5v9jobRktYA5`5TE2tJVZx~9(0Jq0pkD$!!MyxA@l)y>AQqLh0~xBC-5uPSVqys=;U`u?o_Ebi4NrrxwQScYOfopZ{P9LB7wB(0m{%D=;=%SMAnUhgxU1P0OTxWgx@=nIA*S8=rJCn($k#7i~Gfgmt$jpFiB^2I2!Ojw7MXp*pjSzrT=R{RLlSBoA)WxI6FE_1Aw&OhUo9G=JAL!NsMQ$Ewa)hxGu92!YK9qBcoKFhKbSE8;3{z26Yy{3d4Czh6;1au(bmfQdh0+bL*WmCH<d{UO%yqhVPRT;<;E#a!<j(E(Q)BhvFGWq1X@y+BAf#MBN*$;xFGR$>f(&UrokUJ5*Adpo=8fOv7L<W_2836}cHmr4nzXgW;O3OiZ+MI?IXQ9`~8RV73myGJlT?yuzrw$oW^dj?nrr(zb%<>#v8}XKqba!f7Ae4ZtJ#o%<7Qwj0?%ojcRSOVQkUY-xeub$<*G!m25#yWFC;8o|Th*I{<2G<@nlIg>YUvy0=H5~kkDJjHeX+U?2*Wcwy)(&feeD#(|4eQ5y`uc^BBDSCz=2<5VmzY-y5aUrGiA1v*l7@@Qxe_E((NmEilkHrK(<jCN0w@{z;A9gh1xqJB3Cyi901i)p+Y4EcCMH};v2rEvSUakv=)jsy2)D3DM~iSLk<$q&<<8LhOeV5iq+6nsO0Gxi>DV+?PM^jtb`8N48sdt1a%KxsG$wOZm<f%&BDGWzOVoVg^}gqCn-pjm(lLaPu99dJ|=&~e)8-C8@)e*;KB1Ov)6#Hs$`j`*f@iwt3!rUM$Fw-aek8mXsAJs!cHJm4&|zOhBU@N+vytb;&@bfWYjKYPsQ6a(#t3@vGC8QB7Scut5bfet{@<sGVr2-U82*Elt)S8Oq~;)16_o&oFYU2>MDR^`b0#68(rLnDIt8UVg~ceYqUy;Di)KpgWe%<On#UOpgD1mdDf_gO5kA3%$eu74=nJXcmh+;_@=voyGmV%Gvh#bs)-f$B}7$I4Ke(0=dy7p63Z<;H{1ye>R$jL?rD=E@{DB4>Dc_xE{G;SOrh=Y$aL{rv7#v^T@FBGcae5b(tXY9Xo^A|p&hcq;F@rlQ7P3(!*JW0t)q_Lh$WRV)NxEgq<0D^Ubc%EfTeAVZ#HyXfIG%2Zk@CU^>c+EOgiU*C16DS!>l~>o6Jhk(i^Y$uD1U4*FK3zYq;$iMEr9z1Rq0aJMC5=7+grVobes&AiD(UIM;QUcBmBW4`O);@$3=yIQvx7eojZm8ukv>|Fcg8d|x1W&>)YNL4A3&=P{JK!~FnIg?AaWl`ut!OG5lWaM=IgF)?t0)#6Rwct)c_Qwfahs>L~_N8}_kV~8s<Tklg*2m%X}3Sf*l!;WsE78D@2jSqkI6S-nIeY(&V*;N;H_S%Mfl-!lJ2vE!KmhLx`QWE)dg-p6TH?xq?e~faP@WGNKtrm=Q-1bqwo%6|-3Vf5iIZqUTV1tF;JW}S4o%Wf8AqNiB;^gtbEaxs1Bz46QCBo5vh`GOX7mob}o6!jN9`SexFRFo&ml3IqlaUFkYsS@c=btv71a(--)MrA#GV!X!r&H{h7$sD%uusN52;nM<<EBAfz$bkK=4mshu^5iKge@Ra+;Gsn>LfsUq<I-(Kf4Cr7&{ymX}&L$i+-Vex9U-rzc>R&b`0;=W6F81@_WO0@Nrdop2#aj3wY4LYi(_Q`041A^|v4(m5R-9?+-RTGEv%r)p~)nSL~xAbqT!{#2DFl{r2Hlbe(?sARb4f5Z-+W*6J$@-3~D5%48dv?qOhRWlzDfR97kl4d1Pb_?wJ?uhO)!Tz&H`4AW_$#Fd8l0#4Y*7k_>rg>o-TRI-ll=Ze>)ZPP+bUD7!!9)guS1Dzov+XyU76HZm?b57f~!NZirXlbLm<e88_TTDslfn0RU<uS}mM-P1<?j+pZQB#i*6}e`2DK>RlB;HZwzN!+L;els=Tfkql7vEIO6`UF~a=C7g;c49j8N>U|V>~Hi-55_cLNdlP3{F52;cUW$CXY!779%APdLTM>B5TjXbHRWdMn>;w_tC~lf`cj}Y=E$ds{+9e_cP2&lx2Dc`9FyP>ZQ8iLKXM!)$6CJ#%RPG>fiFCm-LOF8_Ew4fd14i=h*M{w+{hINU=iZQDRRv?jwKEc4x0EIpkGpB8B!Rz7)hcO+A|g=?S>#D{+Xp$|dH=erG_+mRsd&X$mOC(mK@uyww^L$UjU6H?q7W`djYcMyw(%46xZdAOgXa{ta5RJa@isHs*KD&Zt0@0fWQY@rp}v@lZti7aEUS0yO)I&=-}yQ&l3^`t#ce2dTmf=cC;~bt4i+40eGV+qnHfDV_mpnApaItQm-eP-m1d0Z{Q4IO264tZw@7Ebt9IhD=1IC5geyHRyOrClHy@l_)2CVAGPTlxAQZ6oH@%L$VZG*zP%8*b$Ho)XJ=lgSx6v=e8y$O_R)Wlx(K8iq&+<00%bwxx>^%_L`hpuM-C!%x{Wiy9wlfUsKCA^ZZeNes0~gYx-y^adZYBXBGQI2vbh;%{041if`tmkynV1%{a}f=&Z6?li!xKuh(s#$u)FH(tW;^F}ofi<Rn>}C;M||dv-OvQObqW)nc76PbNrHe=u<8VT;W3fC;8z*y1!yJd~qL8EAAn`rJP+j+c&q86}OO9kAN*EC^|8rgZiKeHdh^XtjP!SHnf)K&ONB!g0jN#FXpNsShgn<xf4e4vLf3*)#(jEl6Vo*|bEu*GZ&gUmWIW`DX$^apPG8&ZONx&<%vkt7s%$B%k|9QsNZpDM2v@){8s+Y^bpd<-m+P9(q#MY!!Tm;ge?NR~>MEs%esz{DNQxUyELV-ZS-Vu-**7Bfv6x3_9TR%r-&2hRIhP>?omwPH7^xr0DrglvUV4zlF#zf^0*WF3F-kEZYP;^a0=2q{F;J`?pqWLxo@_^EiI!*3%v9p|LgOu&KYuIRc_U#HkR($*7egru1`k6vGbT=x|J`eQAZ>B;J2&;ls!ynfRWQ!NL!Q>U+!sHjjuS(-W4!#`iw|R?94VxNgS;SB2YG9<Lr$HscmGH4T?eZ2_lLcSzOfW7|!K!tTJ!lJP0k2wiCz%JfHriZY1cQ>)Mvd;x6OXm$t?Kafl?3U=fqJExyVh_;QHNiN>xy%x9-_JkY6H;queH3rPc7W%ONLN%cNXBmG))%dVdO<1R!%2#U>{}SXq9z)J+37iL&%#P1J+!Aca{5n7$q9~LI#K*=RGL9SPc%k82i8kNeGN>Y8P|L(L`M}YAH`MvH%cSvuu{bp)aSUqN#F0K-nhjoSN&VcNTy}ZH7e@jCHHJo>vk)n&np`e1)ZH(mvWY}F-Ds;D{utNPidA_k5_kb`hp(CbuH=YA$W)Zm?PgjA@KXvvvMh6#vDA2*_CLF?9+`<wQ0g8B$2?%nDTj1IK91Oz#VbPz_8?8bM#dR6WUA_t&|jw1W5Bq7rKGj@YR09R(4<p8$8w@W>WzpQ1z-QTnn~>Yk&m%(*o6sSL8YzDd`YQ5A^n=M=}A<hE8<+|jutx2^2O2V(iZ0I6tWrvm5C$sW?Q!8;Wb;Pvkter7b4RX_N7@vvIMaTjROa~Agzt)IJJ7snpiXfZoZ)_5ZZuFAR<rZf<_}FWhxNaC{<M~kSwSnC49Nz8r#ocp-mfA4qAwlMHuK0{0{Ao!6%!cr@bd4PbXL&{T~bmcZ1K1DX7ApWb#U->tsi0&-d!g@$&Mnq+x>hnBQit-D8CSq&+o5-}ysd=fjzcyXnu?PWkV4XCi3qvXQH1J59{Ycf;~m+rjcJxlX4P?!2@XWc2@2@w%duvDA>P>d)`-K;R&i_<Q8VAu_pCp{L@kng^y~E!gUj*Yos$HEN5pEoYY29)TpdEJdL6o4!&X;AdaA$RTDJCi2m;@~D_xpsEPvF*3Cy2(Fw%P&txFd~Z~lUvbn!1xGHiKpWD(nsh^Hp4^m4;_N1or0jx~w@DlD0!e~ExLR16Pf)puH7SBNtgj91jveF}LT(%=#*o!8&>o^*nVRp;XxhC@iD?S7its%`V?fDm6s$N>jHN<D6(W-epz<}DJ5mX)Sv$7enQX9E;z4Gy(VCZtjc25y!KKdeJo`on@cux#*~}eGN52D8Wy)2KF7Rm=BOG!RI?_oEq7A@Ww=g2Zs)OKXm9GJ(<7y;p!0cD%vsH%#dJvGDuBz}@xX4y?vd^3x2qv(SWI&&5k6d;HuR;ZvnL+S?Ba{f!*<;Hub>Kv;hyq9Y$u_yU$j>!EoC)hCR_Hhyzqg%(7_y?kkR3Zb6cR@fLMpWOCsL>;Dmjc{6gW;-^U!n{mtgjv_Y50F4PEBP1v?>>*U%wm5}5&CrwP$7j>S(nJTF9sN4})Jbn`IvVj-{S^B!y=blByvw7NDwhH#^5tCHccVUtqo_`Us(0y@={VWNL>Kn5Pdk8$1k;N^wEwW;EMFTUCH5I)deVX&pEHBUd+wG|EtS4af4r|V&9{gW0ShU5~64Rnu;bGNCb^DiOtGW9`<SeUTAB*Lt;8@MdFqB1r9hUfz2MYVyh0pHgt1aVLclbUPd*|$1I_ooWwEVZtM&8n_&=dS>SOK2dcfG@DP+!6lN*`1fFGt<_QZLok#JioX8&EBd^AG1c~(*z>U%#J|}f7*dEqxg=Uo43>8JJ<I*H<!3d=pgPZk22R7@kFsm4YZNSd^!=Yr?;(|s((EyOHyN9!kCp5`pz}W#ff)#Bw2t>Y5;&V_7WiaWV6{Neoty}u;{jYBxOJ~s94ZyGhS5YJrImaeGTK#f5pIlkc(<w;fd+ZsBC*5A1~OQ@T?ZEb{}US76}t(m_gfdQwrUO>vP5Au;8>OZ*#4`9qft(s1lWc?HFFNHRC;4Wvq^*@%o2h9JVX<Ez}i82M?gq&+F911w3yNyLy4Ka#6QjD*9ClKdnD<{`&t-V!DBc$$jdlIK#28!LZH4w2HK%w=LY9AuAGNYgmw56d?J;4k*-sD2(lH`P%mZHl}mgwxHp8a}3%MU~69H8+&ch0M2<@J~{!m9F3wPC1h61edeH<Nj(bhPOQXnwQM{RnXSdGv~FjSb4ES}?jsBID<0*6lH1`xo*c8bN!37|bReWZO|&1U2l+TsRwH=tekcPlfI?-{$G;xi_Vz#I4cQiIjhSp|bDeT=s?3FEv<mu)wZaZmz>WzxC(a;gvTEK3ah`GcF)m_p<j$`8JoAgxF<1!6_68P3oFL0^^$u<+`{Ln37ph{2VsZ0#_@Mk>{BQ``#RobRN=Q+nzYG#=r2stt&KU&&)t;VNg6G3C&RK)JAX1wS1I2UZF$Dgg1&iIRRL=##T#%Ij5rhXC+K0=KCA$S2o2>p819(~qth721TxAMp!%xcZ8AFyiQr1{%V80ADvyBisg&#*04PR2xKFj0IbJk_O@pYm<Q8>h=|Hh-G_k@)MwyR*TZ@*yUiGIcNN`KFA9q+p{9B2-qEC}lWE$SL4pix1VGiOv})m+(6?UC@1A7nwRm=C%sS8xWkrpt%=Fa9ZzLIb2vkv#U_1<>=j((eBni#**60B#=z+zDZ<_13}Nq*|Zrf7pLs21B5g-5aI3{C4p^MNk&^-QB%`@GM#Cg~69%KXSDiyeyq)Lm^Gv9G-gd1ekQ!tgG*Jib|L5Z1awkQ35eD1>jfx5?6)P3^27TI8<RM-;qT85QRa&iSl|Tfv<q~f=qv9?I7+(%*1l{Ra~bH`p*<bQ5{LijfxoxIa1t`%2^i{<E5$985+xg_cWT)vG@&WJzEN*(>Bx80BNQD?Fp08Mh}GM&MkA%#1A7>>~u7;ZS^tTInFAM+lgc`aZ1cO|D5N;QT8l!G%o8aL5+MeMHE{&p;3~ZlbM5*QCe2S^7v}3Xu->i3M{pCHD|k_G%zS?jsYc;MrktF9bdyqKlJm$=5a*-cpaP&JHeui-pJCd#KGh2jl`cl)~v67*DR^=aU>w;7eY=ZwV)l3C}Y^tU|QsoNYD;EXN8`HixJe%auYQm%Bn6FM>mOB(*sMs8S=vw1k$bRO02EXh@(J((3kZ6cK@_v9qL44fMZ3t;fcwU!Xih&&Kz8r=!R|W$_oYc%h(lP8iz6{SW5U_UJP7qxR}~eo(|^5T2G@P^gyE4kA)Q};bIPQUckSFxv;0;$Q?+#rVAN}V9*ZsRLWJcDF;<jz57(jM%_FotqNo~9Wb-G(Z_H+k*JRzXf6zMGDBrUgn*Nzx1CXB6c{v0#RW!L++JZjUl=Qck8F9zY@;von?Wj}<2Q0rye{hJ8?dy3X4zcX&U4je+tm;MK}-%|S9Qj>nqp_6?(vC_y<d=07|B2ksCwlb(6?3w`(`ZJ!A&L+Ja{zb6-9|l6MJr0pAUD_%fND}HS2lu6)feCl6bTt<wmz>#Y->g>Lw*AA}!ilK98xm@Y#a8Y3hdzniM4YL3>gvrSd@R*6aAcH$llQ!z(xR$Knh6<Gn<*dByq*y75D=xc-ReqLP4dNZno93XHG5CkU^Xkp!+_{<zBL^L|fI6@EC94q1rOkYX+rv*YYMW<;v>htnr4gAF4+$iQyeO1w<TS4~YAA`0%VOI{1Tf-Lwmq#~oJGn@1%)JH=d$*{^@T(O51Dovf7OU=`AK-~&UlFu9^>Iz^%<YNW=80<rZ>Ctj$bg}~jJpLl;iYltg*XIkV=MC(2K8B>o@=(KLrv;}*A10Jc33T>kwChK@a&RCJOhLU*N=WuZhw9laou@79hBuA?Fi>Hf*Y^NBu>C?_FK~|m?Jy4pK0Lvq8#<C++a22r^F=9M!n~#-X7^oNIlZPnJiLm1xD2dXEsRhXbWeYLuQmHo&`x8k!BEJ|9)j<rqqTFM3Je2EZW$u4V12tR2=pG_p&hG5F!n=IQ<ESq2}g~&7O=!3wk-7-4RXA8X_2}bDyXIAlYx+FAwKvu!dwXcW^bq?^>WXyW%ctyMS+k_a=%T#J{x|cm|Plj?K~=(LT;C07b!5EIm>15lFr)zVAOa^^fQm-Gpa{lUPPmZ#Uo2`O4C>XY^pc+Kk9;=S2{P5IM^Oxuj20c+kvOHL{q+J9y#?rbPO7x+#bP7tk{H0VS!meR*p9$Q;hJmc!fx%^H%JdKHgr>9=mSrwj6L&8YDfqDhsQ3knLgF)FVkyGaE4VQkuqxRnHy>_e-64k;}YNa@CGIO)4`Xku1`n(DLgCWRCZ|IlDWXLw6l3S99<hK-y$$qI8a=#oN8XGwMhTCNx2HBwxSa<K4{m{K@XIs>C@2&Wa#MgMNHZ@8eJRtDq7!vgYLBn0<kBqG)u=ks-L@4(S(YTxg;XP3q3@r+43bSXI@rq!cNqK6lj?^`}D}!{yQF9uUd%F_W=R+;%liB)jbQ5*b6Ush}Oiq*##}tRxlu)ilX?(<#+>J@T4!?r$Mw3=dU*l$ys(i+QHh;=?LL<dY`MYZ0CfsjFDja9gvt;ljuejl~z)bO_eiRG;FOgA4qEaG2MR5+{?r%WseyT>2(+nC0{ysTaS2O82-FS66L$ehT(IsCbPz7JqT4iH>5FwuyIx(fm{Vr8<oey)yqrJMH5$sNlLoVGAU^Y{1^u0uW)z*W>E0PEl^%V6{DFVK=-BBvBG}W|&dU|0p85Bs9yr{GYH!XWr2cpbslqWTAoY_+x^f@F;6Rb+C{|O~;BFTUyaJ-pgD{yoQ77k@5tm2gK6Z)6iqt4#*e%Lti*33HH;A$Zw;{06dFrV0sfq!>Z|Zw+W*RqBO`3_p^>?3h*LDx3S`763egv18w9(#n<D)4dbS}zIqf2HAy4CfL5tgc?wWBkr}wB_Z4`@qAnJPF>eXg5jpUqGxEwRUqDvV?<ZUWn#n0FFEmkBA!=c(DgUUB;|C#D1$d&)nD6-BFGH2_y<@>}%jtljjjh|lJ-&=u%FIV)59v$FSkyorv)}avrzXavb#Zc}W|%ON6<@E#c8puHs9w2rA<Kf3)%pbSeKG}%2SUMtEh@^l;hw+oVh<7Do7A8=B|n-`@udDORE$8yQ=&|PIcg^DaJS~eo`?l0t`G{V5~idghJc;vK4yEv4%`gH`z9iRDo7#A6{X+*SBjH*t{d(y{&6KH7<9>wUuslPe0kRzzhPbSPI-e+X9d{foM?eR?8+70#{C}wDiN%PpNA+E%9+p;#$5`D*eo1LZJeR+n9L_$!xY-8WKvv7AeT=7bSTBUz40U#VOP5M*liUlc`h#q_B;Yh?9<+A=*ww%IggKi_-5P*`AxSs!t_l5Oo4#gHV}!&1vo&%zlGYxYt;ng-UFaigp}ct(jMK<(BK{*$fJ~I_I(3`AF$5Gj0ZsfQ9yQ}->8AK2I@Pk^JEmmF644ViKj%c7X8UL(h3gUz3%c>P=c<!b0P4p>(fKF><rS*4QHZ50zl!IGLA99i4aMIus(ilHwq$YmUAZy8&nAQ))yulohzzpb&9(;znTZ)ZUrxMm(nMaAmSK(1=Or{8A47NNa%J5rcv1^SnaGe9JM1>1r*7dh!&B9&}4>`quD6)_aZ0CA-#iV6B4MrDF&1j^m!dF!h&&8%lpP3AV|UapUo6(Fz+ayZ9>I{7J|WuR~;tSEXlu5j$LZ%P7wUzX6G+Y*@}TcHEhw<%ff8PZQRYI(^m<iPpYm&E|e@X4!OQ9_ria+e^DS-qV=Lli18SeWYQrSXVi5JT9tyIfes*09*okBj;`5toB!{(+Hy4oYynzCn~P#DCw>TNahUF*)$wg(oM{Wdw(kxP%N`XmC-m>%_Zl|e6;P6bh&5vOZJM)Z<ffW~z&)?pk27hV3x?9`85{%SXqXzxBu--Y_Qe_IhZ6<(0o_o}7cxabOP_yhEvS>upmD`5Q+V25;-mrZ_wfr|cE6NB8KP=zHzV$VweiDhH)ZS9Rl>Er_Q9(ajp?~GagppTEx5Srcrf6S;`1jvKp}KdJ#%j>Vje7S2%F(cn~S8TZ?63up1Cg$@|P8Xwq)N3z^60Q8ImA_Ae3#x+@WOTd1D?w*B%n`X>+mpzWB^CdqXoNiS%WM#9&-U@DuzS{Svw2Dn_2!RI~iLU$A!fNS08$h)zd%rv~m*)9{?P-K4awoI>x$)8p2LSC@7D1Oz!N_44RMkti;DZ?V{si4Z#26A)so{(cl3@!`V4>f)ZCUOtCq1+|7pjRznAjmUM!i>wi+gL|kmWY>f0p|xnog)(Y3((9PyvaV}kfA!eu*E&kh@ZW796Zb}Wx*M)1+L^N|w}+LXXlrJhTXe7yf-K(#!0GC^c-Po-r2PT^x$wspsv5%DEWQTJNHK@{ruLf0@p~9=UXC3^B0V>Fk*p3XDHIj6F5R#@KJio{LSjb=G)5aCC$O1FGJ>0GX!=HlZiM>!0S+i+W78(2tC9Gj&MB3j1Fg+HT_(Kvq6dL8hXxJ`&{KE}4=^c1t8(lg{eXDsuE4`GShOf)kyH)G_P*Fz6?Q$p*(LAr$^p*54#6vzYAw_&BxQ?ksvrQXRZM3yRV_&9?)y1Y4h-kzx~+r$y|jt>G?YQQ278c+f#-Dfko=7h&Wa=N_t0*c>k5DW0FC?N|8%{|d&R;Sl?in-s5cWq8{sRwtZR=BQ5&Zx8`JDSQ(1M&z%eckB))d3zkz;8q@~Eb6TygrAhhoMMEC($=xSKJIW*kxRep}27cTcwd0skfrB$EB<9RC+aCJOPChktl<sojO`wBq0+M)NT&Q+Vx-r^ne550=CqW2gIsZz|?T^j9<(Lv_Juf0Wf?|f~P{oab$ddur-2MtHVyF|Da-o;eQ;qnB}xzi4mT<p_R8vyeGkvXf7Fc14`#a%I`&Ng+lCjEQZ(8(f{2C7u2e&s%Yc%{#C61>3MdG!+JtJ*we;eN_$b;W1aVROc*_<*{!r<u>edS-&)u3#nS4Df9cOM@e?rW8B`R`={3xQq4Y&@^kh*#57|T{wYSpR*Xd7^+Adg#<`DMb0-mZxFsa9FTmjH!azSqsrHZBTI1UaC)VqWSwi|`{X2^b{F0!0>%<u0kXJstV{xtF^@wS<2ec@KxC7Gbv8VapDPv#(PC83HDmB}sXbk~6Ohut81ig7AkJS8yrKi_n|LRpCt}ttl2^us#6jN_%z|B0uceEloRW~bxJt?t<ULvVC;AYolshaAZ3L9kfu*pD>dOBZd8Poyog4%8u`40CCW^3kkw61<F2p`WtOe|wqCk3-t^hD_jGWYE1?)H$%r5~W_^UUH21eXAT+<Cx4MpW<1=^~XxyO6Se&#+a+0nmbTIWP{6WjllP|$TbOz*KD`E^h+Ymbql@P!+zPM2<@ve(S!3r^I#7utZs@QBHw35!#0af~mcUqeM*HWtUAuj_K8uVz!9OvMip+t~Hm!R>Y|Tt5RDOIo&f<EL_#po089hck-Tijv3xtZftO6JQtZ@$m%5#!c8^D)bAm+^X4OCHZ~g1<gjnqVO#@FEIble{-boJy9^jbPPqK!-q&B1f9DKY&c4kf<%w=h&yHf1Id(a05+Y<;}GQ#sJi{S^i1I06qV)qmU|PEUl7)$$q=V0h}W-g<Ko4~E-;OvDTb`Dk#V}yoF5_-uDxm<Lr?oqB%(LI<FkuowOj|aO%*|%1Q~`Z-tm+6R7=}t5J75V1Pp`!g8!#~Xds2Jaul2E7JH&@V6aj9&{&s>E@!D7Sr?i*`@z|0#3@q-p-mahipVkH(${gX=@rhOCE2@&w}5WAP62k&<q1B9#b-6k+`1G7(%I}xPDx4W9#rQsx`0pzrV;ERF=;m2g9OLz|NRJ_Po)s|l^h=Tck@=lf?`}{$sA!Zx%|Jyy$0t*rxja4jBjvHz;9yluZ4Q3<{)TKVsRPG58l;vORn0_vf5D>9|m3iBetu9d`>H}&q&;#u0{_|HAQ9uL4ht!a|^@MIIP(3PI$x4=Jbu`j=p0beFb;7pTHut=q)Hg1E=qrB!Q>b1%BI)CJzOCu7Lj~Z$3Ua@hyZ|u=yc_MJdf(71$g>!LZdnaQ>*2-D;*$HYuQ&7F+@kH}m5j+@}MQXO-{j1wWH7DFlxO7%YFN6Hc!Yd~*dAcxVn2pWyDFFdx#QmqoDV@qWyo#-9~~ICfLHNnk37;OAAGVtDC!J0Z~!#JlnJIp)KeJZ!ENJ2j)~=oUn!^l=9OpyWvTH&Y$ObirsUPG_$xvU6QoYEl$I2g=kjw1dWUBHodG?79R-i{nxz;bby&8sl9F#Rfmp@tzA8o&MY~&}wL)mWZhtjw7=0fU&p>1{G3%4r&4u+KO2P!!moqJ?%MukW<3$wD<_mrcQzrQ0=U>aNFoc`f6bq)*RW?3UDjgth9V+IiR#$ia3<C-2K(Wuri@4qN#Rfv?7DKVa}@~uDQnFcSzN(LDK;(7ugd|cBw@#jO?Igp0DBYmSx{6I2&*}KTb6BQ4SmzRgkaUm27$PRvx<FjX;%G>sz({#xd<~j?LsMR$CUynv<_>qIY0P5+hP@$NFA2g(zy2<&ts~2M9qQaNsqH?h7|3mQ@rhDOpa<W?A?=6i`6{ji_D@X7MCp<qgexf%0JRx4v91IDW3Vd=^1_8$3%e==U4DWzSVE*W2T%5-L8wjeaLsQQ~sJ*eP&bp+_ogn4UZf)jo*+?<{2Q@{!xdz%Ae|6ChSBz4tEBeunyN5ouAzN>^A@n2&1LdZRE`MU@_c9i!{}Qc+2{8!)EG{nvYe2kz+GDRPBC%882oU$YX5I1;Kj9b(xGN8_orMD<zlj8OHnd|a*J3g+R~S2$#);~Dl^-)>ciCN>)>A#IunPgB&eNu<A7DTa~-FE8S<^Ol|f6nzg%1cU%X_j=>1Y5GCL8XRs=2vwB)+FOXE$a+%=rBXN&O8zBZoYp&e@B@zjn7Vk9{Ud5c3f*hk%mcI{##1Uqiak`iodLt3LYb%2?GfxeR&~3%*e3;of-&rSIq@J6Zv;|0fG^{2IM!{#O%qU<5kOg#!EP{`4m>Qq1LL1U_^^e_3<s(qC)B@>2){C6laKSk9jk-mZxV<{O*F*iIHZXu4_yOFa*4l6igH3MMM0zsqciY&Zj`~R?nsHXH4luHXQ8{ge7-xG(&o~EXQCEj$ybA>8m-mG-jqn(9#eY&NMvS>3_HJsmA_nQM_n6_7oD^j@`N{;l{2bW+8^ZLR^kw|Z~}r6@KMGmGE5w(GGr<rwCP_&97I-lY%?-I2g1syWI&m?oiJ95_7<0yzT(?iNc`#^Rr<w}N9;~BLRKxHZ(d0X>A3YsAw<tpwBYf+$gKET8;b28HM%Nx499{9Foi`<T?g)LHklxQkxxVP6-FtFZR#02;GGEZSMXBY-fq$HP*)difBU;&9jFUhqzK%vTVR>Q1Mb@t+@zoaRTh^OV05M6TryXd|H>b$qKWpFZ}&}O0AT_e-PAzb7hq)`m`~n$1eCmkds|WGLTT0HY39Wxk~5Cd*fpYG5<-2U+yRx@+Sk-&^zrCnN#2C9wswn2(G8LBfvYRze6tE#?P--bq!***#d$YnuI^c_1M%?!I{FRPrB)iegWq6$+n=C=+@8mJ_F&IwQMJ2CLi7R-&C>Iq;UHm?>K5zIg1E(3L;gq!)YZXDZc)q@6hcX!Elx8g=SfkMDH>VRJN3CV6d9lHV?%<(q6Y?|X1oZ@16WFL<tfcYyRD}ayO5iM4xtevn_1T@^(8eS%zgngq%HK#qe+ws=fgx~ilWyZhp6&PvnPD!lv+$wiHrQ%fT#^GV<#*Df{xU{!AB>hmu5-7xsPaOtUO&@94vXaeehSqdurRd-<el%{Uk$&s>(mTqUO~t?esN=Xq>)n0Q**C0U1KAMM?IuTHel3#7=J>)=L9Tr5n`*>sQJ|CMV~IIHuh{HQ8tpp0W=+tD;QO3qSxuONSs`y)dTaTyjIGr;QJ{R>qMw2+-T0;77VI0J|J%?BI{dX(9Y|UzYUB>`A*k1deuJa2cb^ynv!4EC?dJ>$G|mDVPyp8Gyv~w*Mp{7KDL;lA8xqa+9luaR*f2_KNvG1JGKCqK`1;=C){GF|5ErmvMXtow6+-JjxaA9n%Lb{NQni?ASeIC?n{JpT)`~H-zne|7Q_V-a3?(fz`4q&L)O<{05EQc=c4k-N<IK^)io9{d#4dbM+@4-}!@NRm8JpGpuz-p_5grZE?>}G{eP&4cO0B45aXh5w7KzeH<Z%1sPA+Nkus0Zwc&?Jrd28Cgmj^HDxg$LH$f191ZG$nt1;nee5%VbTu)0+!gPwy$bWPIZojsbQcTkIEyqnv$HVFS%6Q{&=VAS1TM8l<sXP9trG>Gs4)6$lA*V~TcK3^PK8r93VWj8XGA&^52_=uh(P8RAUhxcfPLX!wR{}EfIk13;rwtF@{WB%KVGjEo?Spj?&pRSQf@EMyNxM2ia6ggH`$0DBkDkd9Rf3+Om6sFQ9tW<0*UurV#iDGDdH9uU5|Tk&fq?Oh|ZS%(1!&;CuZoLha}`pLmsCT7b>ww%9MI%s{09$uM~KfagmsE-z<4tA;UEC_}VNy$;GZr-d{Xc$H0Rue%`&sxdqXd)Oz<cu3RFG4vm$<j(+f=k(*<*h+1X><|yjQtb;JWN&kAJ4!)`~GNEoH{6ugls8By3QN#TmP1KhtnS*C+?({@uC29m0V9d;zXEPe7werE)DpDl}?X!gwn^?6kB&|P6ZikX6{m5qfsG0lCV4CABE2_m6l`Gmf7b<??@gT(&j!M6fEjeVcCEh6bmFZ@&$bjma#hj9whHU!VM*3t1OUkoRj`0nO|CRKEF5F*$A>JCt1NIo{sci%Ix|>Jw#(?0_-#!$LuQUMX{poHJQ`tqp8wceCjHahAebA()54p000v`EXB*=zD@N#`J(`xCUv8=vl;VgXQ2D^S(K0p^YLx#~_0Km}6gKEmdMsCoL)`t@9%s3drEZuCS-n2;a@#9!IL6_a=^>?TT4aU9{#QUI}MPq-!SRE6)I4mm-Iex@V74ie{5yHzdzTG~#?K;gPCrv1wtE|na6znUeSl);}2DfOYU#U4TXfELseNfvBT*xdv_^*S5yI}ZWh<-GDbk=V?Rt{6n1Vny@>7$IN&TK%#;#xUrv>%p1NwUY1GX^bWR`A~lCZSYXYeQr#@0(c`2M2lzYWxJEfWJ+~8zL_2F%(+T8&0FwQzNU=C!ANp*OAd>b!dFq^+j3&@ZG8svhrdZ^}IR63lR2#Q1o>`oX{~O6B%6Z)oLuxA~^Zph)%+5J%Sr)w-h~Z6iWjHa{~tA=LQ20w6?`F^-sA+nc8vcXpF+yxFr&t89F2IQf+D%C;&@2QPJ*^Ilfh92Xu$`rosPKDVd2jorXSpOHQ(wH>%;rc~MFP<kMk)*mW~n9_oIV{88*-zG<T-iJsCZrzZVcKp}~9kLu#Uua#2-?EEmbmw}zgcj+xt?iy*eV`-d|YE@uON`P>Nolj_XxHF8*pf%sZ8JLpxzd%Q>V?A`dGq>Z&T_PDaK%v1-4}3!Rsz(G?0DlIBir6Mg=)qADB1Qub@_Q7ZS!%Yom2qfw@E+r*C0gzr^&lky)DU)#PM4%|k^D<kw2^F62yK5u>xSuyb|;+avXjp6NY%b|rVnbaeX!qspuO4{H%!R5Qy<Qrc6WOpsUG0`lYDw5e>NO&Ln<c~H`kLcPfB?)H?vcH_lNyUIf*GZiu^+FzIyGwK1rcjQeT<Hw9Ag&l^=0U%%jY`V555Tic`9;%xe7xca!iFrp5PgmVwIFS8Sx5eaG!ru(#fo>OdpY_j)Cs2VdpZQf<bXlQYR6+}J2Sg!rB*pwKKFpX+O9h5j6zEa}XZ-n#*mR<+MW>50z}H#4vss?+`uQB~%tAEm~de}IK_d#4>cgj>=s7{yNf(D2zS7&RonU@wW6$-)B!W^F58PjQYFI7ezP;8THulO-+XeE-7tOH$zcR_pnFocF@0-`fd9i$=O3F>B39DWcaeY2v~g6&Q2s#7`9X<UpDp1L!WWJj~^CveA?%e3waU__7*mWmqJe8Fj&z(L7zzy@TV@EoMO3xK9u;WTb><m({sw#K%($N#{I(W(E>94X9b<qG4pm)<4)aVJ_6pStiJ3g^zI*Aw{*uIU16Nn~o>DYr4GPQ5G|H^Z-{t9cgRIG9p3aI#HSn1UKbB9q#3;ML5nYTl)FtHgPk-6Yj7IL5NoAn<&RT#l0oIe8vnxGpZe_?<%dxXoHl7?A*P`^!_coCJ2FJ!DBTz5x}fLpJ4JBi?2(yaB`%FE*N|t68`eq5p7LtS9MQzhAr(n-~IMx$`HtS0vXLJC(sKaaH3S$z`<B1pKGXoPlrhfU@!-Co|Ub>3RmU<J%w2dTkqG?RQ)AC=nOd-FMi-J;plvCauE(`k5srhp2P`%X}AR_iKqp51o$a=Dl7W27+RSlH=ewZij-<SgWBlxcRXp+&@|~3uIK@uG#NnfyX&85)rb;t0hzooe6qi*c?E`#JTR&+BOyb^qAZ9oz^$U^l|62d7kGt}@lBir9(Pg15I8%0r37U<_S2WMbH&<-1X({5yr=;Yz=zyiY-;F+97HB=0LToaIK<jZ#J8b#<%y*kQe?q=(5@|spa1X)NV&rPK)Qw3V!BDr6zs)0isxdoUK{1WZr8eh)&h{=BAetd>4NiHdhpBdD4Vy>Qu8`rqH(4<x_q1XYhpAuj^CGF!*0A>k<J~4skOwZj46j(ftH~>W)I+{X-lrPZJ8zD!8U_g8}Or>ThG4QfH|eJ%IG-~hvF`wfW`?`WjF^!6{7H;5VFp!*usegfsv|i%D>gl$6Avy2l8ugM8~pvEBs4yPthW>DpS8Xv+Z^)7*$YXCY`j)<@dV2@U6>7{e|NbA*giYm{|dZ;!Vd6=}nY_vE-IDbvvW-K2h3Wl6tZibb$6$d>R7A<4_XpY`^Eah!3Eruv*X7FI!V)>U2*Cm3TxR3=+^5GkOz;C=+rYVMpkpsvXuE@X1s=xH1GpZ)4>Qj8fLOxE)gjG2Db|xf0cD)oN!Wzo;qo_Z0RV#+V4Q|GBj6S%=1Q6J2aMBNmxSRs8~ik>#CLVfv#Q=j4B<okxQ}Go-B4)c)yg54e4Sup&q{@(==R`nigkpL$B4j)2)DV>>+w;%~bAZtC2SWGb0@`ABi2QxASAZqJ}g9Z_B>s!1o%d9u*{lIp#TxjbA|gyM3BJ{acI7*cHQ6fHZ;DTi4SK-izdde+^$w&!yFt1q+|QXlD-y}Ec@797J>Q9G}+KO4i-p(%R+Z{-}-T@}o0eSXC+B!W=P|E4L+-*AfJNrbe9%VP1M+;7&_lQZO-X>wB<IKT>zOf2x+LCtV^{h{2Y0;)z%Ox(G>bTvLDoKFwl-eG=?D*nWV>Y0U!X-H+dzNn{4TxuIBe=($$U|Thfktt`zLIibQ%P+br4d+nNwPPzJ);h;NH}fw^jsQxjJ`WLl2%ODIn_4tpi*K$HFI*9;W*O3QA_>%c{e^o@FipOj02MmlfE{%PKjcIYh75n*#c67^-^Whjon*wb<k=K|f-vFQ6dJTQOXf9*-=@ATh;D>a?`34sVU&6=vSJm3E528xu;!mD!_%GrFQjnB_YbPo7bu3!9^PFK?vEj0R!F1Rq#FVX3{_#*v#lS!lVMd0@W+|N<y%wQEe9{QdqOYjLEB9;5NZAgehtfcSdenF{6fG(w8=ELX|k2;MQg2m_mUP*5g`H?F$bR@RSv^liO3KC8PBRDfkk+BxXMaD8HF-5WV+0-mIV?)D2Y_;4XIF37m25Nl=m%N8j)rruD8|zV&-v+-me;_)6c|?YR~|hXwQLQ6~W~0;JhG=x>zK=gP)1@!UmgZZ`a0yH3rF6lrxQ8AS2YIejsq-bjU$&`M;uA6`svL`dzX>oyk4^Ce|_!Z0#eYjIaO?M|Kk{={)hh{1kQRP3qFlmwi>~nT`bGUF)al5ODmGE6=-EPdva~EosWFArfn~CbSN3>%PG=GkNrJ*XTJDa<9NSH616lFdOPOiAX7UB1qnh3uQWZO~LZ%r3xlUnZ^Ka`yu~Enk!+Py)&d}zYtG+LAG`;2&%U`UNIpBl)<N)LKXlou9=T0U1eI8ai64(F<Z|yj%`cOduH76+`{uBJN~uATQOEoP+ln`Upv@JGzwrtOBK*<8O!dJYn7oOpoW+}M(G_AVnzX%9U!zL!tXN=82g(q#rF8dhN%R&()oine}b=pywT*#rmrL30?zzQ2saf+n_qu4T1D@jmmfRhLqJ9X&+A!_E8OmCl!y<SB32-5)u2vv(Eah-AW}F$sH4f6dp4VEkEcu`uv4PGJCe^G&T99gF%`$48+AIb#P6;iN1>su{aNYv=ce@x<{sc;BzS-)CT*1Z4;zt0?J-=9Tqe4*=N7&VS)&sOo2y0|;rXhL06me6KM8+<62q6C?^QhCuNpepP2ES27V7yjIh(T0uW%~)m1{DOHQ!)7&a)*a_-59Rg6b9Gx<jjza%@LT;q6e*Bc%4z3>=d6utL@OCU`lNVD50aXYv+|jgaXTeNTb@4hVj)sKX~Rgj^ozXm!OI=F(w@x<@{6buy}C%(F~xM~^$Li$)GmcaF)MJB;{StHplJIw)W7+&(sUtxj`4S9DV1ZSe@)1!?o4F#Oyd9}nyh%C<w2RY}xVgZ^ak*V+PiHG&HRk+m7~G&L~CC~L-6mwi#b<3dvmexhYwlgE^jRqr6Xa*<egs}E0=v|&(1vVV!p8%znPaG<uP*))KHLCT?UcTcxp2B#wvI&fKuxQd}cksRkeXs-+4pN-FOOt9&xq+Ld0<#r_b7(HO2T|R+tBC6R5=V(E(PEFex%?TkeEJzhJQ*3{1dG6dyV`JlD^g+aGBpfrbr*mi|UwQdxPA(#P{|`9wKjQxOcfSd*0$8^CQ)9DwIlf#P-WC8YztG0cYsu%V5L1Et*F$wMkQAx4N#!;1a63rI28vu{a`tJ&09{8Cqs~9jWLOs5B$!<P$#2vo2xbxc^)JSV<Y#9dOIOj3N=Cs_vCH-<2;*HZj)FC*;USmYkyH9mhc)=!&JBEq2>+*KK~qCYIul*^kM1H{00+{VDY+rDri+n~fe-M&s1#2`m~1b|{0GHOpTEz!36+cFP*^9Q<Q@Ql&XY)#U;8!o2Oq9RJ@9P2cWy*7lK(Ep5ai{;L}_Jn3d+J|RueCsm_M);@B;Pq+5A<k7jD|;o5!jiI$Usm`*-24W8ejJ#eZM`{QO%4)x6SQVb36frG1D-WT7Bu1$rB9<B9I4LFefQ97ABMK_<jrg7w4Z=pvW@=1Q(#RMtfCy?HWLPBuK3L-@!%hvSp}7sC-5T*>O8BubxRawWbwAJJMutX=`kNL-%&61R^W#H1wtkUCPlJ1l0WC}rTPcb$sl-{>w1Qfq6n-D||`$V6KcKFOf$gKt<n^?_87cWQ%<=t2_9wNQzG=yQ-;+4wsg{=dIBoN1hF(=iw>z-#+CTS^o~SaCZ5-sXcRqihqa6*ZcK`ajk?2DIw1qUTi*bcY(>Hgln#hd3HNz8MlEXl)D95wLrDNYIUT5MLh(_PO4u%jXYs$JJ^<sDwFGwCn^`r$@>Zi!`KL?M!!*ybJ*BRQUNI(+*8cT+6e*Rd#Vo?x?)2!#ZDQe5vF|p2BTYT<U5SIJoRO&3N_e<2z`j0rZ!C6{d5SYUe%ugdDa%Dmg7_C>5`-Qhs&$_vUC0;57~A<dYoSE$=!N7tdtyEV!^hD$t@@OP(L%OHWLJYPIO7aOQMg7-{ulm}Ftl++Q8K8;V}dWlS{IDmfpW$ezV&V(Gf6l6NZiF7ofC2PZtf(>wM1;@LG`45bpQi*52%LjK|=5IuQF#J$eRm{47CtwEooS(7j90rPt07ujmCW^%nir)3P&5?ER`YphMFBYtC=%-hH=wQY&)_3V}VkQ$m-b-oBuiKV2lLI2mEVOcSZ;bJlrAeO_f9%+U-VLuUu#|oK^?6kjkmT7&G8>nL|f@iR<{?`MlKqUW6%~HdY1K(OTJTQQQezv&ICvEs~D$j6ZG33JwaSMYoA-`<g>^%vU#>!uHZ2G4J)2q5d(NtJTd)HonjVb1Vb^_9d(79Q0*q}xGs&QSmLij4m`%6dDuuqcdW5KjONP+*IbmHVT$0Kl8K(YrDGj|NE=YX%&AqGt>AG^UzBuRf#2vD?Y=`MYS8SJSYcM8#|<v{O_8+^`NWC;7r64U1NuKIX1r@a#XfC^d70+L72hnGy<98A5X5HmVNz*-7)TvJ30fBgSAPL|4p$3gRF@i}0bX3ZwQzWa1R`S~L??jRtjDK4b0Z-6<6%Bb*IN@+uc#sKKN(b*=BA-{SJPDgKzYU-=%b`{h%o>w^`yzPBQwPbhHjXn{39ItQrl*1}(ea)?=#Pwq~>~Ok-p|yo@H|87YUr$SiqX*F80Iz&W7M{Z~qB;ejj&R}g@o?0>pZ6WJ5qsz|Zm>70P5_ZOp5Q$RwVJJ}%I?VXw`W_x5^?kFtOnue2fa;RD=MuV>qoD0FfXG;jV;7QV^7`G^90e)547IC&mp!S<7uxd&hpKl7T^<S#8aT3s0n<cC%+N7k3bQ!1Vu;fihpJV*i?2h_Fh4zjMH^s2pl6D<~W<i8_l0UHD11kH)qS?Tn_r@)qSf}NGzaBJTZv~M~;ZJ2pSs6L=mpx1e=K65zv6>lZ)axsP^UwqRQYy4-e42!IIYsFbdidG{4Py-|u4*u2X(7RzbFTA*u1@oV{F94ABls-xy@|bj!N?&0rcZ>2WscZxTC?LIXHL^%<(*hdS$ZZ|&5l;aF`!$XL~-ALI|Bvqmf&p=4EHyZC>S{Q|_GTusN*6b6B}lgI6%&sWg`Xa5Ky>YJxU5Gr#q@v#+GbHM7r|2>das!$ZlR}n1EDl3nClE)2?;ZZdE+tj1+Vdf+0u5~>TS&Dsls_)2qLbN6$mHD%J%FO<t65K&OHM$|)gxUifXim2_H)iUImOlol<cjaW)`Moj2NCsNhvOUbiRcp}E2cuOClC5)8%fW6@B@_V@>M6Va8n7o1tbKbE>f%4%rI5@24a~E$_SRwAaO;b`}aA1YWC1<0Tbi|n&c?Aa_Bcf0N*ezpC+XgmaYSV*=iu{kOz5_<W+fZw$Wz``am!O2}c(HJl6<Hue!sot&~4SOs)}op0>ERh9MMs!~{t&R4!wULNjQ|`JI74uIX{$3Az0183B!D)o({_!0@1WS3#~RTzxDUBrPE2w`gv#u|hcOHuE|N{w>VlfCx_!pyCG`M{Nor?q(JurJ{(*A<>}kEhSn@nndS^<6&W32^WD0u5jW&>Y7QtNrahGI6}QRK4x85<ETdJHpMC_#9OIz?vqW$PFtpC`Vc!b^A1&<q}0gyw;=_bmy8{)DZ}^k<{NmwbfD&9EhDTe^ta@LF0uJ2@$yX91}L_MrCmPnQB~8#RAgj~?~a@bRPq5Jo`o@KPHDK5r|!#+Lj2>}Y+rV!0B&`;nXmly^A2AmQ+V(<z=5Lk0_#V<e7vlQ*pP`w`$(>@P0nZcpUBW1oiTPs0Y$V>HPfLz3@D5a00fzJ@#P4IdP4s<_G`l@MIhB3RIBdv-W5B}H<)Y?-jjS=0)l+_CSR9xi1FdaDhoXxrp!*3fC<Uk0Ap%fUp<*a|1goTgeJCu*|{Dy`ScnF(Y#iNm@aS;?q=&r2>iTqFvIrdk%IH%!37zNg!Kj$?}^k&4biFqkVh?`!C|1hZAxmE!O=EXszrbQ=s(}a-qb5mw9K2&WJIn0Kd`~XK(HJ)?_p%7Pv9bp|9=}j4`Lj0!tSBi-$NptO~WPm4&H%cl4h4Fb?xPoT%+l7@*C$TEJ4jmFK`-BU?7R?<%Ws0G1`AQ0^M%}&!9@5CD@n@K=hs!!Ig7pgMEN4Iy+h=%3W%1yFe&E+wQ~pxclk=-WO;`W^a6*C>)`tN`9HRf);RnGzG?ITpNTC_2Izml!bg)9{j)Yi}Ks*X^XdH*u1{9iO$Z`t!+M$D}V<XIL|kTq+m$%$Z_zU%U=LyP?`sy9uU$`FXK_d%?Gvn1e@MXhr+l(8w%wS0^fR;qh?TKrh|Kk204^|!*|2sMLejW-(DiFUez`<Ta*+slzqEAsUnup2}psdZsj=Xic}0)%b=4_tOTY=>hpvZ^{i2&8OiBhM6NGjLrJl@?$-4QqhvX?fMj>cO3AYw#Rcflbg$H(%0BpkgAat(-N86%iL$>ENj2Jveu2+}3`4Cx{hbq$n#0}0HV;>;T+ObZ@(`JH7Ry$aNjZX1T2>&E?+iR)I$JK(K&`~)@w^Y%q42jD$cVi`I}NIpq^`k0m!5u@)$t##6`mnsBz1$NPCH?+baczP(!PGX_oWX?t>x`5+FVeQF{EX8UU6nKTjc{Qot$l^Q#u&D3a4)lhlo0Pnp{s4#l_Vz`k4rdu?Bx=lz*tEvwdaG4EO$Aq>?UcVJlCUmdd7<bY&DXT-v8KuXT5Qef5wHlQdf3(o3J2*k*cbn5sgOPVyF#--346L}JE4XF*&LutM;&qx{Vd2jS$B3x`QofiAUODsNc2CCb~PYJ!^)glXoVKt_+!@(X-W5lD6`u9tMLT_~D741JOqHMp0~k<_W3F9pixweqB_AT{hI$kqH|!CJnSaMv?%+T**9d|1=*V;(^qxXv6-hD`~C82+>qucoX2!LQip$z{xWuFbrE)+CJ;f9*BF-Kt-}1ZzYnl?AiUC`w6PsN2ryhH$%j(4;=UvjCiv#!*$#f@E}^Z~FYpv!Ol8U+{|o@d}Wx4FkNH2RYpTp4PxEqmZ6*kGYo5wAC~+cA%9ReFM39-}$kS=~p>=x%Km{dxT2~XK686RAIoLA(P9AkJWitQ7p$a@$Co3PR{*g!hj<g+W(yHH&)<1Z#eDR4ME#VL7}{Bf;(G1+NGNrO}BehO*(Gr9wg4T6MNHG=gFTpGzbfRGNJorO<6{3SL{;T9w3mQD6MaKhhw6jbWs<;BOGDiCso(7B4TVu<j^%Eh<(SHf(nk7QT3~qAXva2wgaS9h}(8T`!QG7l%B1gB2R^#C&4p=zUqREm4P>fakiaVHRUSp*AbC;Ob?%OX%1TGhlqjqChmjLOctH|RH_x~;UP*5>GYtC`z0celS*wVVNDqTt`uYd7fvk!9iJyno(1hN9TuEFi7|L_i^03$@W2AZdbizPGni({o^;9IfsF`NY&EgisYL5sMvm5$8^o-hJ%gmjzZt%TzO$WCi3A}sKP-Hwv3D9K)S&p1u&0vaNTSm4k=VXS1N3Ddz<J@033<+kM;oEGDfBdA5uNETG>0HXP*mSwVzWc+_mTxF_`&B>f`%7T_G7|QmvHO`hX`q!afwMI`c<}Ppew1v+)M|>C4Ddmhl+~|&2l7h*Z=hxwPZAcUty3q!U95`^339&dE2y3D^<E6JTTzcclTx|-bMCXd;-o+pFcku&klbglO8l3eijxj9t+92f%t7{KFcne!<Zqo{hmU=d>_B|Q2s+wLn<rRYRHq&l|nC6R}4&FqkiRXXu!t$z?up<Y47EyWfa1JdMWundm&i^_h|;7EI1Mg_cGWaZeFqh<)ilqE=0HKV%nY2PuPKi=8#`XCrl5L&pU6+Ipbm8d|jA0;)bO4TYF9gW2y3=_~KJC1dJDxpC_w~4KftT4OS2IROJYf2mrFN5UD6J;W;nKLzmp)LyFBCrQ${Z9%0K+Dfy8+pA+E~0m!xVGreyi0TWWj;Hw@CyBAX{wZ3?^Fuf*aa5HS~DYx5r@1no#8pdMo;*PV>Hv6sM;s25%S5#HvH<f59*kX5;wF)Ys68}L~HX<l^u%H69M6T$-?vC!8ia-p4w$P+ekV!_ytorKg(xvl@${g3W5PIP+mwOA;TF(AJJftQMu~2;zgs}g8Q-Up&^D`^;$~>aKh4Oy`^>TV+XV4U7c!U0*4GZuKk^!R$hoZP`1CN9l=CXq&wZMayD!>ZfPh$<4ry@NY7@`TYUE?5uYYzcIB3ufDTe%rPA4LF6uA55dS5s??H}TktB0Hp>qxA1_4rCUTJ3*lWkpwuOc&uqj)Z-x_f#QW;8_3>}-GUrw;Bf2HG;&a55+Y=DvDmf!i2OcdP|WcRt>_o{1c2=XIWt3$=>Xl_>#gxfg6<8!Mh=Gm3zT2LQuJLb)z(P+O6j9lG?t~S2D$juAHbl#8uGeAaR!~J^xS(vA00va!u4TW2$8Advq)Umr?cfS3@y(>uVJA`7?59|7?KV0w&j7BW7|KVC&vUK+2_DoK1r0qET#WV5BA&Jd~zYTN0{x5O!Rk4W;hECpKQbW+Y|vZ78mA*Zfo}>7r0JyZj|;PfvPk>hx=nc1^)7(!Cx!@WyT$8P#vJ*Z)Y<3yYux9FJf1<9Dx#-a^oJZ+t`k`!4?EGpON`eg*B3eGpv|I8<s9DtoZWJ(gZcFR&PTYZz_QNaL7sdYYz2TPmgGT!)&wM-*$=avtulaZDivf6pePr12RZl4*kZCDa018o@nN}p5Cr=O4zPPF?2tP&&!u>;O#+&5<)g}z++k1e>7N<#k7d(y4?a~7SvL{c^1%O30iq&6_=$cVApv)$|Jq<ez7K51VR$2tm5c7D=E#3ovj79UQz~urGU&5tn~EtFWw<j8&!1#qf>D6L;$$vPgZnx&!o_@_fPvG#^?-pGii2IgCJeo0AbANRkE_D9Y=|?N*Bc2(Y|V|8o;Rt7Uch=QOMc7{>)AD#|ldt8a_pg@kO4q0s$F-hzmHLEip)>?G6|e6Elk9&5mMR4wsb1V)Bj2)S0qh<qy6sjrJW3EMW_8oH3d~m@uZx;kuxGXw?E5@dEtd@L{i}E2}dJZ<_oa@jr4zAYeES&j9ynUPxeJjU!Hd!x|;IkXdDZ()6KdYKdUcIl^RslWiG0%jtSfj!93-F)<;~Q>bmFaeC7#94{+@ZjE3@BtvW}+Z%d<+MY^tV=YbpB%oYV1@olQ7Z(^$Wo6?j&oBAxSQHgy#)#h|(!fEF%EVG7HsD^{FakY+dm$6bIEeZb%;lepk6XeDM4}RytRI&jtA;6ND!CAL=<^AL{Rmeaj&yADNv&-ruEY#%0#3_T$-hWCDFIw5g(@z%@+cxF>c9q#d-#>Tc3ryMHZWj)$h{05wD|07RFD}Fs0+EUCNg-_Uj1jl#dt_WztcNxoFvYRQnmRy`k{D#qC3j&#7<0V_7*~j+#t;nf<IVIK(MyNqbxMRE992n1SMdv#{lHwICJAtEv!tQr-37ItWtpsR*4iCQQj`C1o}!91gip2tJU0F!oc^Y$uAomgJ!BFs5i2W{CYtY`YW(<>nwyUMxjT|*XAPm_yDx5Qu37?n@x^;p{DM3J|njItNpfq4;-#TuX92Ouxn2f$GpZNCO54rtmV+wpmhQb38s3A>d>x0h`RRQ0CQbYCE`q860(fA#g8y5*&=~Ei)VGEY95S~fs*zNi#R;32@DM|d0S)1+Vp$%je~4yMu<)nYr$0Al4stt#RJ+d_;?N8&Xj$Hs~NhwukNX41{;Ay0u3oQCMd51!7pT7dQ6H!+N~zO7*;jFUQ8(L0{@8?rSF19nEc$5560VM)q&Q$i@;RQ7BxWAd5oWDHtpb<TnnGALLbS9);AC?el-Zl-ANLTZ=yp57sOIx1QafnG-Z#q)fm%;EFL`2^F)!0Ovh-T6AcPo_F2shoxrB3m(2h<h`GaDM=*g*6e91aA4gpL?=Ix}xliba{Tn`xAcX|kxVLY%{#2KPIXGL4)McM3)l;Oj)HHj*4P8S2G}$qP2`5+A5UTM6b2ES!gw|XzuHQ>?+VgT@Qb!7PLE3Z1E(arZL>P37F<u}|I;_@N;s+UptOlC)t~%2>`rh7307%UKrJx7abY#vB*}u9b!Ep6Gs-vyjm6G)?081Yo;KVghYw2?>=4`%FeTw``Bd$2*G&_kfX3TRpf;!*4<k(0cmGu0Ff|jJ`0z0DAOd>bpV8JO?UBGQ`w$ZGTrSgf_u10=#=s6^Ms6^-b8by;=kBd|Ff%C&N67YX<BqhnB$&-@V){6n9YpSqfj^PktxrHvT1K7o?5|2(*ljpYWkGb}!B1pLP(AECnBqE9WAddKzF=7mz9&mP3d41p@$sR!uO43LMl+ib#%G%i_j$|{Gq@>pJdg&P(A^iKB;3NqTjQQ_D*VUVWb=x@Hrx3%PPoNCzVd>}{hvr2AI6x&?iBLu6zl^z|6=zQ*Acy6r4xf&+9xE9t#b$U^k7PLn8sa(`iQk?_w%qNu)Q%lC7^(;(QUG^ej`7oeZCJO*ti}a&6nTb;f=eV1Mtk<;+V5L)1Jn^XyQ!3X!d5vkVxBWI7cLh{YN0hie?#s+$yB6b<GmSTFkq3>vm}_j)aV@GOC_;NX~Cc90iQ_E+p;_L4cs&GV2A|nactVSp85Kuk<j5><p0ivWIS~lO=#(VGkY_jXI1Sv_w9b1nT}UpGlvnzDN#f8;+3p?Yz>EnMmVEJ(6meZv0izba+*~C4OV60Sb+Zm?z-DCijp<RO|gIz59&=U#LrCs4G}CP7=$f$>Bksdt8iZdphmt0$jztJDbow)0H*W6qmm1qy6jr^Fi{?SSd4TY;WSu-N_u7XPidMsm>x$2u!~Eu=hQX`)>9sk*o2;>P=z^yJe*FR(;O$1{6Sw*g9lrRqJ-Y<fOKTHJn#UsY26I&EJ?tq)50iasGd$9=3;8tm_@xuF7Wg9p9GJQ@Kc62kN~G&IF54&1V&NNNoRcaZ$m(!r=5&#vO?8j$OV7y>Zt|b3SK>dgJ2*R&@$v4FQvQ2x?Fmt=v}y<T)=On`)_L0Szi8h(d_NK6GQ9!wp6@oLC#YwJ#abT!2OooXI1)hZwi(dYpKB(Lkdy@h)E(<!Dk+_x612`Y9wUDxsK$eELlpCkb2(YDMGH}boQ%CB&YP0VxT6LHNwSsG~X5<Yqy4%Ji@}DY-N;{+?t?Om^iM~xRE|RgGfdH*)UcrWyFGUTMJy9^$N)PTL>EbqliW4-yXDIW2DBp;M{VT5O-L~61?jpm9id0ieU@Mvo&3qO6X3k#6%JQ3Vf{{B3w;rWy(CR6{s?Quz*fZRRfAO=|b|2^AM7!`Mp@PIDU;?>C7{{8Ne(Xj|4Q};nbOYl|2|+@MM(=>g43}9@Q{D=gJ5VFj6J1PD!gULdIZ}gJHpLJFdhtPf>JQhk83OMj<4TV@+l<tN0DA_+oXv`ihwNDf?BZQQ;fX&H6fhhF{C5)?WpETOWtkKj1i^(Rvgb#zgwi6%c&poL$yS(5*r;V@a5>v4QlTYS|<qc@M-1!=Ns)Yxv(Ao(9=GG>1wgDIh`LiS66WjexM0%g6PiO%4E@Xz-6gY%}_Q64Lcl?;pM<AV&>)_`1vY$}VG=fniCN*zD?Vt#9VjlMvULsYIJs)L@2(sXcvzbkfvHTjSuW`mceuQyNc#JDDJ!@)FlaHY?_y!*q0!HNgRMNFW1k#idnmGWg{l;_cT$-~WPqnDSLkh^${!J>zug-gE&7YK4j1dUV}(huoKm=mw*`+?NCZ<6et_vuWw2rwOry--`3GP<~WuyPeexEPV}Lkbh0HH$Y^*BRBj)qaXk_rQq)P0ssEk0FWe{b0EjU{h_1zmeMjw6mtpSc<aw7QCK;GQj0=?{}C{V?S-{Feqwy;_t6<&B1%8-A_OxcmYLBC^z@zTCSyx|MG6eAd6Kc;jl}3yRkT41@X0z86=GZ0P1D%t{Kx?Am{|n<uoACNhTILuyy_QJJtCs;#G`PKeg{V$p|N+}>0pUupNvqe(nhUAa!XCj+!wRT!jlmmOJ+j8;R}L&Sv5jd0o6HnKwe%Jt@#+22>)}+*<Sn_8(kdzH#-f@0k}4houoi0=B&Gq4%1*&!M&6yOvp-DP0m=$o*HVL0i@~r02K|BO%^KFCK(}>wY+NAKx2hR^k)X2=qubwn}5b$&7p!0C}qS@*msWQA>(@zvVTi>y0lcTnJo^A@zb7Lc-#TNz$kctDRQqB=@V$&<FiduHO>4pD#Dqllas+wa*U%Z47N(n7+DU|c1hSNijG^BBVc?yYq1xBEq+>qX?!e?rvQ)$K7r>0!GMO?7wlIA7q=WOlzIf_!fVf5cB2Us?JoP5z-+uOPzE~<`Z+ir?BawT41CB+U{|;6<N>Z7w)mVpC&8dfo6d6NC+!*EZOPf_Y>}hlXw2d$P{Z9@a1d&#4+jY0_)f~Qidu6wWfYzsts)g?=5?<6yYk`+7P#L^H41g%f8?Dfsi;q_pnjgDpd(%*aUe@%YkvMo35<5u_A&!!FxpBjQJr#Yv3w*kan}U;2pR~!Dz=mW2~)Gvs?D5vC1T!#jCPVGO}{-}DGaimA(|JYC9?P}BLhjQD4VXBl5Q^jC$tz3oY(qzO1MR9YuRy_Ftp?2_+!Ur%yxZgg=qULz;t-y!N-N!L^y>RBEA4Dz<5#!elPl@^muh}yv_0oG(!WEVIV;yUsb#N^SA<6+9&;@y3JMY8tTIZcN2HJGT;_r0`l3I3q*if2N0VU&;x`@0XlV<7DeEWh;uM3VIrpN!J7HZYk#1fXA(>x+DF;Y_IXCwH~4}5$w>`WEeO?(RDD5c72gT~tCUj8Bva&f^WWX(PX;s0LJYq*0fPZv0o}5rzZ35zbFAWDD7C;VSQnF2Fky})G;p`vl5&I;6+%++ohkp6sqETTQcOf1p?1SL`M!6KTRKuF4hd1m89~jCZ7y@ka<a8my7zaL-Iumx`t2_1wU--d^FMt_p;<0d3mvt4wA8uU3;HQeDP`*v%*eK%L5tBYd-codOn1(!LgT&`sa+NOZn;FV4x}1XZQ4>&Ygrs{zAK%t2z%Qj4PFKgNa^+6wzr&e+Lt`*v`<Y+X=UDYZPLiE`-3W&l#CedtI{P$8eQ)yzXHAD?D=FSvUYz{B#`#@?f5<Ibjy1WNN);KX!or0f`RQ`Aa*-5oqtPUP`&Fn{mE3id=ip|AD?(^<3G$R;m`GU6cZOB1xHXMzvQc*<E+4oiT{<$qZ50;w=FN`l+Evb>8P%Rl*5*aBiSvmVq)P05N4Kb8+u>}=KuB9VHuzXQW8+W1mqL5h^9I50)P=i<BtgEG1qa?2xT4-Xk$>;@fg%8!SJ#WpG-gk3C95m9u1T@&C{`lxXyHfX*7N|6Rh*$L>U<w17szU?1ObAnF!kuY0t>UWgr1Q*oG3P(V@e~g^sm7kg%=<8}a^8$al!Ldoj8X7cg9WLZOn!v|-q&L$Y;r9S9u2fR>F&0%-8iMB8H@ZsUwP8b*vdo{j{SFsu@5L0M^fy3PhB&1Ad%Imk`4WtcC*W5WWM!A>|$UeIPLg|L$CgOxNgxRR*Ub)*OhxA|zHjU#Eu*i_fp*l_VIHX<_536-&L)JnDyoDNhv!9F7&kO_(7fH3ZpX~0A!5e6d08`?fxNT<}9FpriYBWWYFav^a}4;IQk8%aqcfdFkzwh^I?b8$kl+Uw<(FwfLRI8sX2G82!R>_eiIc-CVPxIzfg!s5XX&9ktmUbH^+9taeP4}0;j<=-G3BnpS7V^2^4IU0-KT$|Z+)c9vyZrpygDok-=DjFOpsG%uDWCZbOg5ZltbS(uhJM~Bxe4(roSr&#B(z@ASiY~Zuk?`i308#*DxgM#!P`AJjj`RN?jJCciS}O#E;3M-aya=cUFcagMcpi9zSSp|_5J889pb%qEOW~<g3u+rxY1<_wwnE`KG2DR%6bOL)2@pnGffq<G73M;LLX6$9P$ek1x)HO+gC3*?Y0A6S3aNOcn!*a9AP3As%nyT|jJVm5VMD`#gn$u+l2QB(4*^dZJZN~(z+jld!QtX+%hjn&TW0jx*l%U&L=;_TF^No~tHSirRTfi-heI$OSDEUk!#P{ZSZ_yvD_>9f9-~9Z@=A^B58eyq<eq-1JlyzK-gZd;UJ7BgO)np-%7<9JI<>dsy+l}Nz2H$&OhKj~m6djTEX9~mT<q?-E|1A|nP?bAbtQa?5!%11igfWCU8fPnD=Mp~dE<u^k{u4NQdy|WfLU3%t6G+dcvY&#%%<I`Oy@49VAWy1phm%x^<fI~#)XK{e&71>@1)V%>rL;S^S;}+eYxAGq}JX`J38&w&`9Th#$&b67V=wWUcQw*H6Pz%(n;mTXa07S$r;x=Wo(P%ONZk+Y^gvj(q)mDyG|U$t`CT1k#Hatq`p#GtJl8Po5V$(6!@S*iFx^bdFNZJtF;}O4;=5AT4^i&Nh{00)T>JyE493KOP1Fubt*P(uajC)`bDv|@<sf(LQ^cKP<$exk>E*o^xFQ{`K4PRiYND#md|K8%2=PosiXHuTW?)6HU_4CX(f)#lcEH}!|-@-!;$%*c>}zTN~ECm7(?8G7j)<o5kbW}geNDYN0C5AZ?@&>MG<cWPHPd4EvRJIXhNg`pa7##02m;YisZp?Fd9vhBuw)Iq(Vy5OHXFhSS1caJfs{_2#|n`001BW00<B*$It@Vop@;LI@gNnbT*PP%^Pj56NmbRVX5ri+Mt4uGnO3ak5%9Cg4c=Geu_@dxhUAa1rOsZwv`7E=sK}9;tcfj#&x26YU44tgChDFsHZ_g&4xUEXs9*hNq7$djy$DPfH{g*XQ+NH1uxL_1cpRdfXKWF8vM6XHFQknpq@O=^dBY_<sfN9rm%cTA3ok2`e6KSDxUu(FS7lpQV0qZwDHI@``IH+aEy5~Dv7*l5Mr#<0kkk8V<$9_3Sqs9*iHbw7v)5m^{UejpT%L3JE)EXims_<5Ny6Wpp=TgrS6Av;*u+rA2o?z71fsKJ3C?dZR(J3vrY*}Bp+%;nP|Gfocy*C*)!(MZ4D%K{f2Ntn2hvSqFgExj_YAdBVBT$QCx~Xpr;xFbt=D1TB@cv{bA<u*)TMtM-M@~JFe6mCF6Q0D8&}^<1pU>JLKNve=&pD>xfVY07To)GlmQAd%TGiQu?jw^eta(Q<)R>0vhd!%T$q@n2Cq)9$fwZcIjNEcN1uEH8VMTCMEVJ2kLfMp^Z0H+3(UXhcO}ss~S-s1q<HUf=pj|mQfRr_Vx+)em@G)Nf@5_>iU5M#z@3W@c53EcIMy(HW5NUf^&-LG8@kC*niXeIoOy0*0D8t@uLBKa6<!6oWKdI6>{kRChZNxI73S2$I(3TNww861b9Fc1ryx)g6%c^1w4FTJ{n8MPvJ4Yfe<yh$0?=?R+X!nqT;JeFGuXeOX9%<SQ-5{xgc9mvYgq7wy^)JiZ__qd=yxq{M=MxA8lm55@As|ZSDo<L<$_VNM5?)6`H3Q(KiKY0N5WiQ<BkC`w%hFaEbs{brzvs>{kizQ`vMGF9zf8ftdD-eyH-fU|wcw>^9-6o=gh81z{$o)RSlRK^lp`iXx`Zz5bnexA0U;V}C=tDE-Y~`^y!{@wPJ{#&TG|aU=7}K(C+%GbueS8bkcSMV~`o)1u3_9_SvjFb4xf*)%w%YN#UTvgKHfDv7-#dMoulE1pzoF*fbmP-_MgA($!_N<jB#BZZ+%z;+hWc+dg*i#rc=TY@@E&zctjCdI8V7bJd9qL0thiKCymfa?64lveCM(*&OCT{0BBs$+m%RsktXNChB^G*m+~h@#@~N-Tm>ZZ$^(k7d;rmP~**{k6~TfOp=-9Gx(#1&5p1bpMvF9eGPgSC<8FNp*P{MbOyd746b<!;`q!k{tYK&Ua4gChz1Xcho@vrDipB5H@QVEyK9Zh!0ylIZ@*&Zvg{O@=}SzpHmB<uWFA2t;t+ZmZEGKr1S&8T$~+SBb%IY%7!eWQI1_3G4C6n(|g~W7f`aBcv0zY-lLNP7A0r#@sDYFw9&k2)n{TwjQ~O$F1P_hCYPEDGH0~`a|zo;zsaX-SNy4zd1;Pw`9^1Dx0nD4;^%9en7om#1Jil8#K5rWC?+3rsc3Q@m%%NXRmxPLtQ`<0E#@ww%!~SRY@tw0Yu>+r5xGUW&0x5Mq$h}RBTCz%^5isUFszw_>r_ifo#;cjfF6jgq^3(#R5uc@A~%q2%m9(}Prj^{L}@AmH!wV5$PbN4ob|l0wmaF%ne7Uhal}HZ7^Ez6XY%E`%ogm*@u6OsLmW?3_d=OE{-6b+F;MJSuNqGV3?%2UtIvZSwj^XUqpYspYB9?qm6W><f{5a(k}r|^L2BBbvx@RP7H1&27N1iu1A#7Ed!%`jT+rKif^tXJqAoUEasF9J*t<%}RaPY|{PNL<S4GCk@;PB!qJIJ&PIrOxwxma;U{q};Z7<W8Jq3&=+WehLR~O$SISCScvw8{2FCv*|gD($LQMLEE4o4UYpkW%-t*WZNj1++j+c?WH{)>&YpT2!tx0|4!vWe)YB5LAo`Q=+(h3FfTg68oPe|t>nY6#}Mn+{!BrW^o|AqDIIK;=*l?{lIxAEeVABGY0V5D(^s(Bqp&9&6jXq--@1U7p37v>m9zAi9q7_2BlwKt3k<Ro}il3L_d2PY__8RoRMKJQV<=sjg}bqx(=nI&>h~cYuO(eN{oI$NumQ$aJo*fyyEv2JI>@N{JZG6Y~gQQ?4t=8$1*)e^OC(r5WBmsvZ7#Bb=GV*l63mPz<F>dToelxvZ;llj7G<zzNLRgoWE1hZw;<7fl)2f}W;ljs3%Jxhkq|MM-bqcA9xo+~%klg{k31!1pEe0xduMexp4Mk$#t|3KY5*GYf&&06gq5ESlW%u#OrppTd&YpSCXA(6<)kH=dxB*E&7<(Bdi;yn16NLRr!-IFN@Kl5NWj0JlPEp_fI4q@ol}1xTE6y<oDMu8IMWt9hJKs{zl}w1NpS(^=bmRTBl|yesQQ9dO*pk{-b%D#_UfS2qdtX}=)Y?-P*ySlkAE8;@Dp$)eo?cQVd`r-JQILs-|{WblLCEk7T4#RT{o1cxl!(hs{QQ_ZRhpy0U8hd~#wl9~uC6_gRv_7Ik`nSUym201wEug%e+po3Ky_q#hnH<UejgqrOOlr-<1Qt(c`kgbF<eQ0W!Wyc&WKT}sm1i7Mw(-Ui6BS%fG>VS|&W6fVGIaw%_yj(8`(c*z!IWi}LZA$m(2$Ph>WRs$b!apmIRFp><-jjq_l}rOe{k}N(ObWvcActV`L1$~uz;d8Taf<R|{Hcxo8g7C6^MDaN6Cfh01K(2loi(ej!KVzzRX;*C6Prd24o5;zg(plIwu85o2peQ(lbb*0;UCa5+89DStJE;Bk22JuYI5Rsz*pyI>TlW~=4zY3bIL51Q~GdZ{~*2-R~(vPqAw0T6gpB3n|UHt7+l#)T`x|K`A+MAnLpIVx7G?vmIRM<rUk%REGtp_XX6CGvx;W89BP1$FE8SA)c4<=99(!!ZUY3fiBp(~0KMsyT4(Ce;V(c5sMIbczA1jzMGj+5(ig8j;sLfpU!w$eLrj_<J4I$ZDeXFEt;C<@C=Twb#;FE22;OOaQ7ANL)FjjqgP-Kow5NYj0w^&6be_UWC;&<=KUEsz<29Sv7K}>@e?e-k*$mng)}K$GYu=o3K4DkYCls_ds{3`kllGuI^${{3997K*2jRRFERWCPq+m6mL;Qki!;*hac)SivQA`0qXw=1AH^;h`3K@yTobIG4afXpD*~J^Bt2sMIPN3s#G_IkOpl+K#=qn`=y(dS|D#j;c<P^-s$2qw$4k+P0x4P&By?;g2N*HfdhN(LbF?^dRq`wg`2`txwNF~oNCT%O}dbIC+)9OKfDm9TbV76Kf-+77aa|@6H3HP-p8KAU1qpr4}YgB$dX*s)KtG9{iGK-Shh+cspSqTrvxFnN|OQafTTj@Lz-BK^44!qrPO8h7~@T>tar=eCIXjgXS#9QJhUDJCk<gJ1B8aWg%<U*Xrm_OURa6(??NbLRsYhSlKu@fy>k0jmj<T<e&q^nZ|Nk7qor{v<hKB38qX`>HG$&S+o<lraW$=N|!6Lb9y#l_atm;5k($?3dJIupcGb4!{j)YD{f#>3){#i{Z&Y^9P|DwgRGNRi58#69V7Il5gafGT*v%}DKx07=r4QwV>u5dLH1EzBA`IMIf})$*c%kW{rIk>hg;npXsX8xUY3N6xl9dbqIAzTM+cF9y9|#QzVR7{=m!QZI_g8Zf`%1F6Aso}_VVsQ7A#TP$|tplA$X@^GrnuT3*!{t72s(ND2LXyhgm5Pd)l5d*CglEfzF_Fxaj1L_q*)OI}PLX<Jorcz02-dugh<uybA*|9Kd(&fnHC#ew!p}IAXk_0)h2QcVl1i+Ud@A@KVma0z8t^yRR3eklqJ_L8X1Fa9jBU{xc=EJ=CFBB`N#A0knm*%NqZM`Z8A2#MQvD4yigpr$%IzGF?SGHI7R$`WX<ZwO-jfFN4mGnC!5<w$Qz_X|7v@n5)8v4xTNcCC0h1h4QUyOOUJ;>mnu(D8?wod238lb@~c3GO0%a=DeajnVy-;knT76|B#6D@$N0yYd;5`;utkq7O?(G;uqZB~_%exq)9nI-Dm0{kr&*S0><E~k`87?*{-<vZm+8p$KG9^Uy_p#XW@ihWw(Cx;Tq2@tHH!LiXqT?TGKjxV_b*d|IZQ)3V4_m+pf&oqggfaU|DLqb{tRniMQs}9!)MJ$Rka+4f91f8&g{jE49O1X~)!H_^~S;EO+h=TAsoTuRwY8CML5omRnXQ+sA8anhT6f^7r{77oFp&&FyEt49nX^~-4tbWuwLLn9O*3%e}lxwC;@(Y|or#Y%OWDvMg1^ICZ>N{6Mgbzh`#4)0vRxPaKEVF>8`y{A4kh`Q{*_`dU5_kAq8c47c!uNHzi{vwbq5#4%j7Zd;aFo`;1F^wc!hWfV!5u>vb%Ymw=O7iqo1JQnB3}J*toQG~0q?-g!3vV;#QC4+D{`rSFb2VPfPjzQ82k8;GZ&q7w02cB_;lyPZ}MDBC3TCsb~QId3pQDUVy7vx;?g{wjSM9=U&tAt%0aMStugWOsvs6M%7CL_L$Y+Z`k!Rs&Fjf9I*jFTHVTsjY>Yf`HZ)3SDJK=&%sIt;S?FH}F)!Q~zZ&zU#8m;m14&dF;Vhe^qHd*ZpNv?hh?tac{-4n>oFEs!)tJx-$J=oq#G``evu;fY-vr_tA&r=%U9*Yf!|+{NZoSagDN8&{s_Q~nTMqZaPXZb7@csLxu8H(Ctds1nL_lec8>1sdGZdV9v+VqG`#~fRGjoMq9I#nSa^fG&EdTpwHejm|P{=Vz0vQ|-RY<PZvMBk{v-YuTS>R()Trx>4Y47T)Kt$GxUL;egn?Q%&y47c1uS$Iki1P?(L!$Q0mYJV0zW0p<sgtz|*Odp9?oz#c3m4Ss+0v<LyCqo%R$7R9&L~+S@d2cRRnP*Hd}qbRPcWYIo-(#7ULXCL+s~&*M`meI%EXIf=w%SEli7dwpu6n^qZ8uv^-U&WWBGx6yxng5MtBB;8OFhdoaS`!<MgoRnreB^>?@PsudxQ<fAY(6)4FFy6JgW==M?=e_*g9v-)yzNgi=Q)Wzjw;7$~s6FN8VT)ymiu5dMhfOSiygAn5JV*0$||n?Zht5cWToZE{Q$n#X9=-BIG$b&bKhl)sFvI=oY<OqGCzx?VPLN794Ct_K?bbBKLLan}9gZ?gII<=(x9cP)b=f>4Z<KH4~JueZ?r46r}NAfxdK88ZTIz-DSLzRpdypVOTyP@}3+xJ%vKCE(&Q$j4YoNATbuG{)(Z+)fjmB8-8&AOW3s_No9U`shVW1&TEQZZb-D$@*U?E5$Vgy$xZaT#&bv=DGdx-Bm;ndi{foIa;dE4*&H>r!pE|rPps7u<GYD-h%eCBB2^KD`#}7#3ejqUMD5uG3Qzp__s+cBRPC{+?c70pT&?upnksAVoueP^esI2Fj^cE?-t`*0VOz+y2l2hLdYvNtWXrRZvb0ljF!W|q)*p^0T;yu@=NUZfx~PxM*5~RirMZBe!=qAPYSypthz!amDFG0ej-2oULp(xq7<B|lmXBdHr`K&`hS|xip#HL+ihELBcWzLW8WkhQr&&1wb^Gcft&pfIpx6vl{@-z)*@Zq2N5|z#x|GU!XA69#SAi>`9K~?7cAZ1$uqcM$_Stmhan){Oa}8`(a@QL!!Jy<Igcrls*ABvNl~xXy#$0tOEzr{PD7jtDFGH2m4Xx_P-IY4F@kP@s$c8PghHE2YmxrmSI~r>31pwo`t##|1AKco#PNHMp`{1#5Y)Ma@c^0_HfQ%z5uRivGvaZ~4#N?m)GQTdx?S5bY;^kB#(6OQP2qa|4sIECE?U(YFnSNG_cU|-GVTqV{TW@Ds$(8=tTHf1(A~A`y(ib&T%iRKQS=e?$c6ySO{Ngx#zspF6+jan!Orc13~<$=C?oe{HlT2P>*4?a!5*8gdtO_ly0S$|5`%UUiYx<;aH`JKjlYx>jsbfzFm$^8)2CDaY>0;}jF<)B@OD58=461$RU9guytc+#Cdb>Uk0u6DC*>zxFhGtuM*8Kqa!t%TX#mXiJ+{tkP!NdiLK@MRr**5=&ToY*epC>Ic!ip+=J)$7zb9on96r_odTIkox+yqYDQbmI78O7ha?4KqMXG{`@|3JHB;pOF(QjOlpom<wggqi#Y!MsE%pZfZ>=NV!->yv-AM5&oSVzS3j3ix1Vb5XdS-Ocz>ZB+ms&^$J@_pYM-5hUP`<<|h>NGjL*XKQ{CIW{_`VOIYVm<+-iOpui3ZGeUEdWof^iD!W)d{|>N;`p?1&TmZ=^AfRBc*BgN~-azW39mqJ%CRqy@wFk8+levf+v=c`TJ=1Zk87QbE7||PydqzBnThz4;mo`1&jk+$S~$`IVBVr;D8FU5c33$Pq2aAvSP?jXS%$`2>xaD5R+#_a!65T)gt(xP0wx)4&?D>M|>@I$CM=ZNWkbJ>2m2_D5)smQrBaB6j2C-n2ZaDD_jmV9$YWpyv2HL`hFhyeM&G4u^pR0e^xQNr1^)u-eS8)@@*v(w&Uz8s%?MVzWFo#N1AFh06c8l493T(NSv<WeceJD<+6u3FM@<DKNhHnS3#U&anM1zXuH6_C^z}ce77E#PnOv5(d83a;P*M1WuaUzw<U)^G)JURJG_WyHsQi^pNLvnuJgq4OFT+?-I91@V}mRy2?1Jnh*B^h9dY6{O>m~AmQBVoyA!emfD1|P3xRK(!lKuJMarY@HflcI>###`i4Fr%SytaO0#R^di2B=(lYwx>XP6}`?x2w#PP{z@7vO6j1f?`jruqV{xe#jDa3%OkS$RAKaz*5#LL8wSoU<x&BYw6itCf^U#d)9i5G%~`Wt#$_MKzbRBCdgIoB^BSaLAEN<K0T4pxKZkBpyyB;LfSSo0!6sDR7j1V9CDIxq>1A$LUN#PXg+&8T3DBdi_zh3RTWh=OeI{LN#b|JS{zl=AYxCHqfj^e7X^b?nUh|5(yQ~jJP_j4~-nysZr^Q=ekmYvjb#*9sDqHh~RBXQA)?3Pfkvwj^hTx;7aqSgFYfKLT-UDO-YVGIg#%h2uikb@)5!b+CMV-nj4akrP&R@>(#AqpqOH++Bb;fYA$1KO<ZX05F3+S)~j5au_K%<l-KGc3IFWeoDc62aoJ3Nbcos`ROM>0Ut@b|+9*fW#U8`lK^!(lmeRezP&uFBdNJsn2dTjk`_>ZRWH&;=0>_Y0cp6(UuewZ3wyC?-s@ed1UDMHm>5gHD)8Lf-xnbE7m;DDM+!OJ-dkq7vRnsITf7VC_Z$_#sr!u#6eim<k(YrRVaT^Q1K4kaMlAT7&98gC;eEl-&f%I#V!e!i9(nMe98jGk|7uJ@ZpTN|@=3MX_pNH_gOjz6B8#JZR?)E*$TWV|PE-GzLI*&mm3P2mQpsGn&&gsO=?~HIvF^>+RfOx706warV7~|$JFAFRJ_pr2FOw=pw6H80lN4s*L<aGtbw%^MZh!l$vWS^tP@Ddu~`VR=Et9I<;i<Y6*r30F|6E$GvilSI5IH(JHza02ts5CaX4|tvRZ>+1g)yAz=`&Y%`r?&#U6xv;eOfy044jtbZcghJa=d4n`ft-C2dAieS4(0NFFt6S*S+oYc*k6J|#?%35&}?d|11dxGA&~{o?%EaDgTPViZohKq9S91iY5?cl-|3j=D<ZP6KBf}x4F+u^GKoL6H(M+c^SA3{ieCj`Yw8-<V+3uPa)N_X41z@1q>Bl~uYmf+Gfn|MB~F7Fw$-p>j33bvHr(Vb35v=>mJlGoM95g+xPrui(R+5$jN-2ofA@r-Sc&{_(zg#rs$e|!6g9ExeZK^NL7hVj{AX%T@0Wc^4r*PvRxgl<cRNsrN)X-6+X$KGhul`Tu9b91=P7v_dfFpuav9^1#G?KbfZ9RUSZR44eI+L#nhT%-YC3?MRe8Fa0jT&-s~(-)!c1**rQv967TqWVLq_d7Uv=?k^1t5A-fGm(h?JZP{s0XEP(Y<7!QL?-s$1|5<;4BARY}P({)?q>+M{cY%+GTObW!M-87ql%M$+RmtcXd8*7bKe3d}a(N%zAFrW;!g_@aexHoCWL@Yh#8-V(qs)Qx-buCC%3#L&zLiBIE&804ZR5Kvmq4V-UgCToiPc@dUjg1xyZfEdkCLg`hX3!M1036?6_eYJO4jIq@0<<=TDP<{EP!Aj6%CET-Ct#$!7w8`D;2UPbd9dPpgW9ffM_J0Wv28Kwv`rztsumfrI$!g8}+X<8+f43JDhyyktX$x0zPfSV+_xqUPYsMQtVo@i4Kec9Ml<za8U-GB7Wy1b~243$|VS_Lnqt)HPP^DRoLrk9}8~cYkr8@X@0FaEvVTH5QA1HPWB$6fOwB~Ipz`2Iyali~BRA;;_0ld`mK&IqI5ZZDiFvx9YBZtdO??e0w(x-Z~ao598UbEu#e>85EClWfXoqq0*Akl*hRSzuU;hQ)jJkKnWQZEyODa!d&QlotE4UqeAkaD+)dY6k#>J9Ef*Dsp|lou0nmwbf+qWE}~Dj->tY}5{S3)!}Yo(nnp@~96<s!1u?DbzYtzW-PBVF?K)##yJ14ss~ZY;pKo4AAYaw7h4Sg!q(Lq9T2SAS2thmXSm_f;VfFdl%IXmG(e7mj{cVzbPa=5RbLCo9bbThL&4qcO0>Iv2MS`N^Ee4^Wg2vOJXM=u$mAR;W#P7dA+OUVP8mEXOEJ{p%f;A2y6v-zhvc>uj@*;h@YzzM5Z_4zK|OtEG<O2lD#9aiU%FSpp*<GP6S80s3egWGUc$GZwhbN$P6w<`qTy>`{bUPo&v#c<K9P2sA;`4-Ts>6D}$f~I+nOgQsqj%@r+X^O*C$>XF4?$C*ePY;y^rxL$E$X=@J1A%4qPH_5dk0q7aF@gY+G~-JoM&rdDHy?MxRcD7ex1q#gU)NKc~en`ABXbxt*B`(7TvdHk?-dWF28aM~{4bd4}qmdJmg4Iz+Y^{;W`Y{5~RD;BUVt&ldGroSyHmQw)1!J1AMt@!|MD&esFpm^pTH{Y=)ov?ziiEKkDYwWL}X3uqd>&3!B#D|&CXd?%yE}XSyTbBSlW#?fktzjLPQM(n?H*AMjajssOZg09&jJwZ~63)vpsM`x$#Ydz9D>K<<L|Jp|R@J`7!eyaEyAd^z1i^hcw|611jgQkz@Nt~mIcAHHrs?WB*p-n@FlDGuXaGCXtJa9b2X4%~lDa|n@%Ez`9j?4*&P#E?DOTAtCrU|cFGJRVoicWtA;?&Bd9B~pR(Wc0M0%<<Y}T?hBG=I-6jAKdk=sB(c|1#)zc_;rBUgV&2v6(~&Ct=*l{zc}%k))S7qyNQUT}?K!(l~%;jg$Bq%Rhm0#Ef#o?yAgCHxC$kD$EdtrIj46JqSoy2}^mP^ji72r*lb;t}XRHJtIv4#S69WV7Bf^;ZT5O?s{m<M&tCh4%ynYA9aAk9QWtN;911!;$RKxKA><Lo(PP8w0D;Ww7<EFyf5++|y*-Gc)%!jtJW}a79>-IoNLqk$x=k8_wF6-o#>c#|k-IhC4T`)N4fFO~NUlsK$G1#bnS%U<Eu3ra3oA2KANJu4xN_T`2=*QxV0spF6+%g^?1wEXAR&T~JL`f?pth?odJ_5QUnN*rb&!JO`FfT?6p5@H;AT!i@5cw;K4Cw)P-AZJyYaXwS3B|J)ib<3mHh9nE{Q0c9w#rV^3G%$^HEubP8zdYFEnPTv%kiCQsIw$X6`#53-=Dh*LA2;w80&WkHafi?1{Kl9QaBjeb!$AluL{fDc9OSTd~!IP6I)w?Fx@Oy~PhGsFEk`df1gfB0SuCR#1D4X+lTze}3&g_9}l8NPIID<09R9kuymhX{yaAnjF%v}$J?*8(EEP4p-)``@7jKEIJXW--;Y3+dkyY}}JpbArS`rZ+_co=g_Fl{e^U}iH~^R>z8Y4EO%w1Dj~c2#>3Cu>kV=_&zo#ggH6I&``e*b_t4Dly!8vnylJ8&1$pypYBZuSAtZ{hSaT?!?t;!y2r&_hT5N_dNkHU5Lj&eMiiYCClQz-Gg8s30wnhs;JcuY_e1?nG~yXQU{wj5%RRk(JS@6kd+e9_qcR>08D(~Zn;VF<oCBl^Oyf%6yRyr?<Ya9Z!Slu$^C)}tIl=$1QoiO%UoIBeyU`tT2_C85bVVNQdbFtJJn8pvynTLI*ftiKs39uC$JuJp)38tvUCbG%Ihw{z>wa@?BBNxOX&lr-=bGzornMpDtTy%G?beAha+5mJOUPQvQvff*jiKC+=2>Ziy71daCGUY@-tU1+g80T6+r(ZA;4McRU0i1ER?4yr=Cuk6(64|U%w3KaiO+5_)Tg~<+Mz&7Zf0Yroj05_HoIuVa{O+a)Vu2)(Og?E+CD&3bT#n7Y`TtEyHWhR;UY=rT!{93wiee?dU;IEV@gOO&0K)6j%VV^(R0HA<O*ZEKGR<%Dn)`^bMynqH0=SCo(+(Vc^mn$DDPojIF`EA!?i0_;ARyubW+xV0j1kT-w2hp^5-yGx^2C5V%_*-v{Yy_Z+(zzPGIb8cX@7skK-J%~6P0FcR6VYzbBNgPuZ!y-8|ANXZLRGS$}SNq+HBG;@_wZ+c?u(%^-CwL+|3p=SZ<lVcq~6`@rZS$tA1v%tt6yeH%NE?=&HZ3{4<n%$0s{|}*6$~g#TBKt(u?>F5cB-5UE*k0-v-v4<f0y&2`BEqMtrG}BP(B#x7)gI@FD~hN8?H{9%>2VS%1;u1dPP0bJ;AvGVOT!$YSY8D!!KIRhq_x#tte&;4;PBo;40C69<cReKU6H?81~6r6^ItwG-HVyXWfmIxA6Bs>$Fekr=ma68;oR&4CYK;2%`<KJ@U+<<?W#j;3A@&O)GPHVa&CHUHT};~69<sYU(X=Y>$FfM5)CYOu=IV8HsJ8I1%wid15MOMIOCO}LA(yb9eQa5xwg&vB+*(M<yCG-Bm4TX#B31bNd=A(=*~?Tovefik<)aDIy5*r{9jS|mqnl2c1Z`mQ&ln>eM;z1*sYK?{3v(O!k!G#$gdl*b(t#-h0ojYu!eAD%-$^t6r9{v5o!i4ODu-v|HMI7iQ%J>LsKioR$vr)b<V5^9dn9Q0t+o4QWJ#D{vrlS88F#=CWKC8n2^DG8G3cvn8e0(DKfVl=jgIFOROUaJi4Z0ryFB|nXah_gp6Z0t8GT__v~8lZK6?3VlCTXYYrXuRU`u(AQ+`HOZicH?r;Jm9T%dwwGp9o&#56tP>)90nt&lChefSy)_rMB-hLzImdumLCw8FIJpuDN#N7v>K-PyJ!ee&|<oCieC2aaRSkXle6kRDAO2E<D4_-G0oFk5cx}>g!G(^j)5?6__ds%NDRwZ#7h$?0%i;zYny82lP`&;uHB$WA`KYH*#dI`eb&#WS3e*qWA1_z*Lc~13R@X@mI@adhnN>oDjZ#gv0V9iuc@vaT-Scr9b5^0gQfdup`k*6W=01w`RfO+R>L!KqoS~N$e<{E`Qg|BAItj<h;F2Hd?Qtvq_KC)YcFz)#<5<rU3$Q`gW$hB;|#UN#23p|iTFM$6g4f?@kS*@}Eko7-N1V~6=pn#{alk7-*ScA=L7p&8L6b5KePeFOuOqUZ|Ue7wIip(G8rVZa6jpHDXXmg~mf=ihr_=<mL(v#dW0+Cp$E6+wv9}^M>N+X~HR9<p`MBwTzj&P0CA7`TgGQWt^n#TCFM^>G+dxK0L1!U!Yc85u%>toZHg1;6l5?1VDA{5FT2YSqvbc~+E49(eLvtoW35kxBl+U)QvOW<-iZ7|FkV=TuQqXXZ5_IIN!G8K6hs|Cq!`K|s#-x@6paW+x>t7+jvcy(9!hyWB6_|@t=XA7<DosqvuB9zNu1VoH6JTo{1lme3i*aDY@)4h6hZ?^naBR2%{M$-j*pb^lBt|T$PyxfeX?vK6<x6CzhEp{tw5av*XvXA?GVv`znuW(UO;fXyvw#%Xv!<G>Ok*hr*O?yVyzD)CcSF`JhCw8YXKVEY>q7$9W<)lQ2`V@6Qhz<!TH*K?Ve{a*qmNd@jlH+CnC3iRI_e5G@ql{izrA-rb_}TT`jAOqoZi`mwi<0kM3yqlTA|HKs_oZc?auw!89MssQs*ZF%MZM~e5A*WEURC-sF6`Dzi+h+y9mGoZ|Ll6cyP`dl_$Av%h26-#E10%-yA+j=R@GKxTHQ@=OgUx)uF9p)t?p}e$aS@lWxd5O6rvcmTrx&1kr$V4d9a33urx<E#qIB*yj*^@(jzHfk-Ng?q5md*vcmS~uX0Ojo#~|43eS3UXN@pkS9J*Ib@ilCzEI<4Pe_`r{?F>0t4#>MW-D4>xnkm|{|fFbn@!n+ZESAbG_SM~iRHS)EPXi(3(se1eY@{<8y#(5S5N90$&TD}W*@HyHYT5``NM5A>9&u1yFW&<5QjpeZqsG#w%hZWT?TYvb3oW@J{!gU)Xc3~PKq5%X2+ID<7unvKvlJ6IW6=nv2)0zE<(WwX{6YJ+SX4;b1iq$Grs1kW|0ZGz7~e6E(8{4CcQwM57kiqy_ow@(|X~kV4LY4vaWSoZl<N-MceYsut*DxDj|2_yqq&AFs`LPo~~}DLwzyya#V#iV^(~j&@_>}7rK{z=H1MzLZQ%O&vTTsGV)>^>^Ldxd-}9H=2f*W2XmRjfG7%2xhy^>-J+hPbycI90~%MPr*nWsIuim#4z}C)^vOwk9A$Y#?O~VA)G%w*ZCdD-r=5VRbOX{u#tu26eWp|07Otv3=k0iC!&H9gBT;+bt}8BlhA%-YF|^&7NP=&*+ws79#m|Q&&wV*9l~le%S@QCcMpV=RTr<8)U!{>=FLvgP^lA^E@%g_w=XJf!q>;N?x0CboT@F*}lE!y`ls!FZN=P{+AT1ziI@bA`>$?2<m!KGFl>&0xO6P1lsfJpPNc&x~`d`-DI(?t*ij=Lh)XEAURy*a}wq7Oljf0oZk0)G7<d{}tXS6Ap%ZU>mP3Bqz;&e;k*J%ZUGfK(Rs|isy36hh0ebq@pGyJ2Bc0{fCDEU@MF68h}>*e=+n=w+KeHT~hPQ8D|rWYus!~-#zy7A3SYae?^5fVVJF?@<AiG&tvYYTH<nxHq<o^HO^HA%8uCBm`lPnPZ6ljruP<c;(S6i)i9S$sXndi*A0M8n(fwTH7Nfi#%}F1l*ZYl^DuSw}B|Fp4tH&9KJQz&7qPt}40i<t6)iYKgAKfsuE0%g(;)MXS4KAuF;?-REci`wP;*0t|>az=Wp6#)#LT2@fXAAjvW^8q}~e_Rjcc#+pQKN|UaP#nNRBjd`s!Ub**!-Fww7JeEHyn;p0n{5So1T9YLBE+-nx-b~hQfx6qH^3q?7l%*=CxW;!GYfGsn9NX_#&kVihoboYGyVgwOF0t79tLl7?s;<q6S<htVlNS8{hus-jdQymuI&DcG2~9p8TIrdL&4}EawT2)Ax$8DA%tr8H-gr`$+bk7}2#Y{RwPg3DC979gdHIVTj|49#`IgYWb&?Uu1RN{?K*aIUD>tsJIICL0(E8qDA@TpMoQepvL^u>f&?NP!%K1w!8+kfwbW(Ut8)1a?lF(zFamE_|18s#6(i{E_&u<tv%_n@8jqRVwUpwAT>`wZ_jwxVa61nC*rFAc75A(Si*Hqt^mdgFtj|6T4VAk6rzE5KfJ0|6k#5%X%1BpJP?oZ=B(cUcxnP+?r7%P%&MEa8so&Y$JatNWpJ5BNPR^v%z9yozLkISq4=kxpLltP$rfq<0V3tGaIx&rB;AYH__VFO8eKE;n+Qc^;vB(bcZvrf`2F257ENv{<s!IOyzrBOV(-Q8H26<bDvg3@UT1Qyt7?8QN)M%I1?WKxTaI~@)KDVPF0@@U<CyKn1m68C{_k86OaNe!NmT1K5AiI}u>Z`R=yE53&T3?C*3x)Td5ghi~+eV<~zfIy=Wi$>Ap2|taq&L+Vty_rr5-32RQ=|7JGzTdw|zhpy?4xjri1^J(Er)guN{U4=lxRK<hm6WuS3+2QS;=$hU4KNMRC!!W*StoP}P{H$3iL~`nVbEf#(0_I5B^@bJtLjecSsa2L3Y`!`{C{ih`&%T;c!5-OJck-&2bWdN4oUPh$<Gm#5M-QSO1ED9Y`<XFI7v{xL}~3=`F~oJ`R*?z7~DBnG|o8VTNEblG{3(9r0(h?7sJQeHc~*N)RWH(MjC3JtpZLL^mGG>WRl2Y<RPK~1~{$>WB~?1Bmw5XgNQJJ4<QRI@GsVpsB>uP@eLt(a849k2NpW$loTq@^}G^MmymL}VJc}EN&M`3Zq}R+H#tUdzzRZ*u|cfhg(kvIjtMl79XNO(f^u9QjKG2m5<V&`fY1R9AH3k8V}zw(gcE+C8I<6IRaq&TQ)qzTtlLO*pHja<qEX#pq%@dURzQqi7zIUxOE^`Q(Rq<ZFE1<=vk3)VLj{Wlixn0sLK-b04u#&6f<;v|rXpkH)BW+1dPk*LRRy9m0z2d7eChACdUfy7=yFKE|IQJj%hAzM0%YEh5Y0ykkdBXrFfV$D!45Ge?9Y(i7%y6Y6LSJ8p|#|gjGG~MGl|6Q;p%2E?v(@zBp2?YG`xNJ{P`MHK8ge9bR>LN>ceP>7zXJB797Tf45yRfw*uX_Feuj_y%-o><5pLanTyhb3ol%RkPbP7Lrod`|C(;dat>20-pmB?s$=v}P#OgUWJE|vYafsbiLBGs#NCrR3A4W4w<CgcYETyeMKRT234-J32~NgHr=28aBM_8IOfX>Vra(5ms`QRME1ltzQ@52yz`tg+^=CsVB7q7}7V_x!xSR=_FtB-HjDmx`N1_6D0+TIB|NezAP-DSBZ-f2wOH#KarQ8%rDj`IJA%h7hV6cQDn_A$>#1upRyOmzKD9s~4o*M!RFie#_i2(orGqiRm>9+q)k)pN5R_~BWG3<4WgaU<og0VGv>dIOS^Q$ys#(MC(b1u>fiQV+VMJ9w9AI2n_*q>6u>pwoEGeSr)%VmSjpUp;lvUxtCa9Sj!loHCPCp1dhlxcm-g{9AGLHAy@luzSV`Lsmi-g{eI4$Jkhkmv`hhSrT)pY-d^cD^pFnX2r@w9)*lD^_fevFFvqYlA-e4=dRnJF9AXsO-8S;_IlZ_k`Bl&aBq#7(Mninbsfi8`Y;vDd*4U2p@!bgl_#yhpXF|9WiR`wQ+68=M71|=3j*6&(exD1_~}@jhm32BI;k)HHngTXhzH$-&VJ=Hao}F?c5tu%GVrcsc9d7{HF77b2sWf8sp1k7sHa2avf6e>9<JB8hUJsPW3mf4MkryEpC1ivJrFJ>fYJlb$Fp~WYkPeb@*JJXJz83d}Naf6!P(HVQWXz;+??PLcOe@iV1Zsi(1+$CQjX|akMfP2t+Iq$HE*I@8q(qs22v(IWsRa&9Wu}uSTeJ8H?ov6bXYc02~}55y<25U^p6$(lpZ#lpzQd%a4Qz1BRe9hEx;_K|~}m3XBK{4KNra0CZWxl2%R%kQ6CZ+qnKGqLIPdbhEy>*57n#4%lzcA-)3{q{P?icju9C%VK=(2n~KR1PkpOoq+fo+5+88T)b<8gLjjs=7s9L0PGNAMFIx3^r2dWB+O6*at_Bh<x*PWAm{6Po_WE;E&Y496H&+gmyAujX#zMEmH?9u8&!$KHfu&{GpaZWmZqMqgV*DBVr{MH9i_CL!Mpxjaod<&!Aq@h$n0qkN303$(s5oSbqx_nEob}$`cEoc><quMGmydzu0^*%b1O&SeW^q=*PxfnXlMgQrzV(QLT`;nCJ?{?3Z^jz^PRB<M0^BAFx!k!T1R~$z|~pBA<9Pap#iDo$7yM31Mm(D@^@j=qm&-rgn?p^H={&Tqn}|XpOHQ`wH>?6ai?}$!l&^+e2}-QITnqhTR5V|=pe?>yv?rbw$9N@6x&rHxl@PX@$Dos$prqY1n6IAzi}TtPQPOAe3|Gui7^^qP=SDjMt&WGgiL(AUy=bvE*_7sz`fvIzNYY>z`EyP^N?2gyO8kV$DJs&4@W+czq1qOEVJmk+-e>qT5iH?3j0&4yabE{yI}se8(E-JCsDw!@UZkcnmb7ARqi^btGt_EJ#P=N)=q34ZY1*qz6xqPrOj6XJH-d-&dtdqwZ2IbNEu>ikiR>!IyLMT&vqJ}CtM%*^cF3r<v5GT&_SBeHmRSp6XchY1UbnR#!CgW?S`3ats{IZM&R?H3Tn|O0n9R7{*WSU--6Tfnp^DBX><rAZRMvIyEuy0o0{1i7s_}6T)u74J1^XpK!VQ)2#n$Y)3<WpiCAaykJVg8xHe;R&E6N`n_=6p=&sas7g#113O3L3jeG?v!NWG3xHSiv2Z9YtbIYQ;Pl#3fwzb;wjgEp$(rcLKQ7q~vmqNuje$j@#x4&mtb@9=B>(|DhK9<c7JC{VL15ra!=ebE}FW+wZi`zDYb{ZI1<Kc+KheM*=b`foGO31vL?ZqtB$cE7g9pLMucZ#lld{;_BL^ygS^oL;EaekZSry+fPX1MQ|jpI9oFC5iN@?@BJxVr_-$Gpsi<6geIuhI}VW_<7Jw;2uRh(~+{`t%3UF2Y;7xOQN&D}vF6!?8-%rmI$~LxCY&lnomj(UsePcOi`fEV6kgS=Z2;`{^|j#)9k-$o2>EvdfR$i4uY$5Bsep1YUa-<y5_w?2OF*{Y4Yj4xAG?n352lM5DTs)PNlv;39>>gDfN#r`WinkcN#|ST;l0a5s1%$-H85ugm)q-cf<;O<3ZYlyzjmqtyZoVYY#YUjZ4wICHmFjIz8A0@|eT>x!C;wI28$Qu`+%oY`zmjkVzL=Rq4vn{A;IDj7kAybd1k0o4u&qak5vMVe9CI4*g1r4x2A`xxG<EqD#j1MXpkUu-)o4!@*%-QBRF;OU{ZCU7IIulOh;Y<)&bU18!L*la`F17i{g>3tUrVyKJ5!*N7Ka`H*t`G}#HL3Dj1a6dU!Vu#cO!e%sXMxqgY`mrWM2mqBg7U3lUZl-uYbL-130QOw4Kz$lezsz4puD<N}5UxS|?LiS30vMQ4f;JGGxLt~k{;-B<mqyW~NWsKil${O~$z&v*<_S5kSU#ebmx2y>qm3g}mUBJ5%a__EY#{9mb4c@rI>nA2g5s}hM5#cBl1NHPs?@ar%J=S6a}79Zq^A0<2eoQZ3^(>#%}C6Oc{s<rb06M#bXGfec)yZnrTPV6VB4Tx!wWcxycYsp49lkpgU6(q%{tsge4c0X%Yfh62x#E|6-<N|8I><-L@2u$&yKH4$`iW=DOa;^?{G#<@v-OA=pzJTwHL8KPGkqXcR~R@K9**$c&OS<EeNRTXct}xy_0U*+3UWSq6TZ|yoKBuK?6d!9-r@A?S!Ey=fe-_u!OA95t5AuhvuJmJKdug2}&H9#9-O`19yBEJ&0H5+1EN|b8oa{_`45^t?`>C<vPn-S9@?xZa)0Xi3o}}WJOTbN~4DxqJV!bw`ZQV2NfH^oZV4gLVlrdS3-fLcdu40NR{$lO3I#Jvroc2$DSg~+etL<Vz;}M5rDsdo~`*VCCu7tR+!)Wk3bjjOtKDcC~Iwv%%EYGmz+`g{9kdiM^lyaQ$XR|5fhP8VKXZbAq$u`b@Wq_n7mo{Rdmh8$Oyb~d`IXn6<~_J2rP&My$>N&OK=A@0G_G%@EG>Tpr6umEB|46J@7qeaPv0+K{%e)CQDZ99EK2R%<ljdH|=EZWSVGtO4UI(@OMa5gLW`uM@tcd>z56sX-63_e@Sa><`$%Wh5;J8D+Q)1$$ZG5-EZx(t^}~voiE$a;Pn)r+LU!Y;#D`nn!XzKgBP8KnL_ueZ8%swRYp{C3WCe^DF<q)KWvOx^8d>{>)WFOQ_dEX;dwq?#m5C<Z|ZUVtx?wMh>l@Iy*8rZnBivO{Ga~`j*xy?oI2EgdYaa$nn?wUu7%F-4$vw+{`{jsoLKUAH%W0#)Jneg3&P?;Yv<TSNpeX}hfO~N6TAi^HqqS8t29g*fcwp%>5y!7$LE7VY!;7lDarD_)YLIS(jgY|u1h%_Gb%2fj++})p!siP>u0Q4O@gL}ez`5zuo1zTmq(^*eKQG2>I49GdBAQ-qlMFsk+uhydL`V|sTkumLPw?^L-Q)+98}k4z(pO?impcazJ~;=4lu5XH~khTgECV{KqEI^z2T#mpAXQgrJASy8Zup#Mjt-Fj~4TgcY`uX_Kc;28!ndU-~(-dQHQZ^#4vgTE|prctsI_}CMF#fnT-(V!Ppm|)54uSWQGCT1^;f(yKCNe8&ttxg}OR)>>bnN-;w3_Ib&v~)|S>dV+RPp?I{GSDiw8Cl49FOs|hrglKL4WXcCrvp>XJ@uYGit2iD|WR*9_;j_(El3hZLc<2PhKMN>7Qii!|BRqjyQ>n(wPP*;4btwu_hz0On^8)O>VMwujswo!%YK&}I<1Nq+g+~V4D#wF_li-TT5cE`H~Tu8ON@I!FEbeh!o0C5&tJC<GDR`RJ>zP3oM(qST_M!7b^qKV+AhyQC~vziE%{*1@cvZeVxX5zUjw`BqZd-y*bboI*YY|A?gpTXV!;_r9m-jX_<5ZKxZNA4UU5OowIaG3gX=|O6||DK+A(AS=KzLu#ouy!dzkeTYvnfRHcYRmMa*&j~UKeh``u_GwS`V7u}&o@V%yNbVwAYzo?*eDnWf>RXGXO~?NcCam<g5h-zbbIsOMBN?n(fP>Z@^f%Si%yGmZj27rwx$-}*%)-~HIV3V6G{}NEV$a~g4Y62o@q&hsb3_GhdqH*;W}*-Yr)^&<+h3HRurjjMW^AkRm+LP?#eoVxd<Bz7qFh`Au(I13X{-I*cEi<1NcWqbnM+@n|L^T_ZeIC(YPRgMP10bCo*<%arvQsDwmxcKC1J$&IsyrA3@Bd8i;!48Rq*lA&uZ5+--|4pN58{0acSw!?0YS**&<d#-J$=E@xlrTr?G=nyU2Gv-#s*V%-K99Syqb%C(2)x=(q|exWO_3^=drc+|0=GEFU>8_%LhgFp@_6=Uz-ZN1>PXwQ+ROGf%M`$e~-qX;|GfiaS&tf+i=djTvVS*6#5<?lNy&flpr+vo}IlGT9!i`W;gIJSO=Wem2MNAvQY60(5w`gf03#KtwEgiEI0$(J0%cUH_e$*!0l5ONa$k?ZfnR0P#Zxk{w09He+7Qg%WE`bH{P6&6ZU5|HMOb#TQ7bszwN0iO@Sv516EhFL{+5Y`ZO?EDD2f`th?8fbK}LFe-<nUFR)X(bn?264k$pb>aCFk*+__M~nP?vUlyo!KYHEAn;t`I0p%4)&hk=&N$WyG0^<rNV@#DRLh=hhFhD9b-c9<3HFj2W9Z>0_-_O3LqeQ5_zah!`-sW%3ll{^L8T{YQ19YoHr!c>sji#QE=wBQX6d~{Znvq3$uL}{bQ_}MN*H2J)$S!lnj3CWo!y01?!7<A~=l_bR?HtR;^>->sI5oR|UI7I;?65wTjuP=qtZ3UD5oQa8Fm?7tBS>QbW*ts7G*unk3q>$#tD2o(;k;L-4Y?#LoXkcTJ14IB(>7&FfTuPh`$izxyylF6Bt>gCC@)pQd)yAB+EWj2=Jf@C>69j?U!q9qf8tE^aTOY`FSUEe1#*(!Cm|&G%8v*+@E4AMdfH``Ga5sZ%!-KzQ~B>%Zp1Cn2@rjpG-TDl-3Eao)+_{syT5*aPY0?+UFQ?@fQkx#<h`mocDIyX$$LFlT|vlMQf6buL5|il)tFsd=pI)a(rah8#yP9obAw6q+Q=EJ=^(Y<jMS-=1l9Z2g|Mr}ZhC&@bX3n)WnyjEN7J)0u-ES6AmcE5^t<z|!5!Q!`s-eV&U#g=1<CFnp_APHi{ZGAkp?%?tkX(%ONgz1Wo+WxJQxL``*46@hPjVjhhJ>ts**$;+^lb>8hByplF)rj0K&z0S5}D<;yeRWNB0R%hkrl4w$d1MwpoT)7Ecn3f@7ABu>r&e9Ao5;P*V8XgLkb!ghOuUnRSaQM1zzUmA980V5{GzK<P?+V~~Ns~UJqUaLM97)8x!=j~OwOC;51Au0{9X*2qqoRl{>)Uw~T7e=^8{W|bS-Y1`92tBz$b|54<P$T=MQ@dY_n@s6%_<OVCKXYCR}892ie%8HnUT1jII4!<LzltXX0k>EpVJy+uBIoEEQnClCE4QHsG=^2r~I?7wCpK_`~l&EP(Ryi(14~t8rwpk7Mca4k-!4!eBhD3s2E(fZ}164ZWtS&f;x;ts{Cw&Bok+RJF>44Zw)J2xVaC)2yt~cs(lrAzabkbo*>yh9=tlyV`j^k6S=|3e-bA`RGySz4ob#gL1VEocA9D8H*yy2S@CX<V++*W+k?P{$#Pwm2a&RfNA_^C+Z3(?!ohe2v1utJ(>1YRL1cxLXXE1){hvab!?-9(hj5apEFcSH&_oAcalFPmXa*=q`uhY?jbYGiQ6?@3-4aYR8F*&#T@>jL{%#SbYQqrePth2(J;d1DV1(Fy+Vd%56}PCK$5J%~H*xhms@q=VZ2>Hr=Hb^gMH9Kly91n^Ay+vrJ-qYU9rab=`v7Qdr1_duE0ocj-K7axkQwnkYzAvnKFZ`DmdA3PSo4oxr|zb?oqrt41i|Tep6PQq??9Qt*c_J)NtXKRjUNIU-2aCiJVDPJ0ha69m(N+N#RLS!=loDGJ}3_rnozz!mtZu%QQg*1>dU8PwA?c3u{nw5tL<%H*BspliMUQJtv0H`$rX;@h7h4y7N<fFa+Q&dVlor}PXqUGq)Bq`O}RBgV^((UdXbzhK#P&{g9F?QynMdNc{*U^n&shnaHL;?-aAl&V2ZJBebTv4*z|~tXRL#em|Pzb-2J{vI7Jb)=1=Yc>uf`k37nOko)8LVgVjkwU<yz16n61Y&WM;JvRvFQK8kM!o%UhGlX~XV&$$P*>(V0t&KQ~e*+B`6p&`GmdHnl-`Jz*^#AT(Y3eWDH`rQ;3<fuEZH*Hmc6Yv!d)oo9jDyr0<!jO1DioINIh0n#0r?alC`Nc(&0&83g-<H^U<LShZWc&K-?<iZK254g0K`DqfAoD=(u}|A_77kxn{OansZg~HLlC*!&9XU~FK%DvBO%5et-zS4EJku|v-SeQcrfWCz7Wq41gT+^VZt)^rJQIi)2$tKEp+NXvfkC&ey6h(g{(*Zhlks=jH!2<sx)Z9vSnH2m%<WOZjcdbI?b1MRXn5CMZPgFjk%ZO<roL0P;Tqt)+0}N8)aJx~C}&KmM3q*Z1ZSb6#1`SDzupY`D2W3jH|x0~9&uUwDv)Ub24OONWIMiC%DGna@5#pcg^1%93lQ0q!SN6#8oM@!G>Oi1TD{A|>oKk@Urw0)-4uWHzbe=!UBR@KDiw?;+m@PwV|DfrHtDPG3{UbcAT*W?9tE9e;UZmdq3cc6GYD-uF-`I1P1-CJN#)Rfh*Z9B6`SLwX!@tVubV5-wsWBNaSpo0VsYSJsI#PkWioM_(jHRz!JD1^KvYF&5p98<@+TIs)8DGt!Yi4ZZRvISzeia6B<l21pODbZaHu;w;9c`2(5QxQrwicgoY2fpz&BjhG_)zkC3pUk3*2D3cm(yVo6MC>(#Fb_v)(k8;{+XPg5`z1J$xUYj+fBn@*9my^{?LDo4BB;C75914|PyKPZueBq8QIQvJKV`Lnf?7o<xl{BcHGw*<4<t7+3AAkkc+f0zw*BHT3G5KL<?0aPRYU<03XDBjAK1YP@DQz6phZmi^i`V!acEGdF>x^~d=U3NUNi^;eao!QRJ~@b^ZsjgGFY8NMvrPiv^ss!g=%os`o6wf5W_3=*eW;Nd-DdP?L)i&*s3eA4_eP1i|;wOsnd7on_7SId!FlC5mcm@w~sT(tI<A(?ubsCJ-_NkcRziK9$0>U>)Qut95au#Q;>h+PYH8b1aAm-#u%NBG=zfqdKCb7n*JM!D^u;7}ui3pFv1e%=6(OXb|>)t65Q$Gz`I=RkHCozf#ZkZnq*qO{VhO58ZZunP4TK!F|p3l1HoSUKP^|MPdvf+!Ba`EO5o#|w#4@GQ9Jrr9x0i^n|hdrLIR<8@JXyz7_?YYf_oxxe4tW6mK5s1!IDWnPnEtc9Zw7ECa9V=4#L#DQg4_$;?@B0N7QM=Gwlq<X;xt3!AzhWS+irsZ@`C$;dmt(G<5Y>ap|F>zKeDD;@pZY?x;lHra#k0e@7!tQfPGlBPo80{RYv#Ko)@;{p@;&ysZ^`K5{OQa^p!AQ%<Bn-|6Vs;*4-IAXqiL{F4%G-oLK>@V#{<B-DMYZO?l%d+x*PO$Cb_le(p-_Fg|4~wk1U-k=$K02y01PUQ7DAQZlHi(SnQ9euPJ97?p}=cR-;J5T3TdBZI!UyBSFG8ylKirM^5>W!!wb*j2B*m!6Z_vBK|S##Jmw4cTyKeNS3}ca7a&{Uw<8fvR-8h?bfva<F(${GX%LO$#iI)8Lr>)RiKa7fRm6C0f>SXH$)Lzzc}p3~Il0ZC4=Tz_IcQP6#2~1}rBs0lV_$bhifYWFFvv|#i%YQ6AE?H|!vg<jJo^KhH&XnQFMU848|@h|U8>A9RAvSesC!s6Z@~2ipTC6xUIRl>4s1ZDh7$JMzu|Tb7n5a7yx>g8qBNq+cyFsuS19{$|LoG4OpJ8|w|o5!mkoUv%3!fZX6mPkA<N?lM7-F%!#plM)-UkQkS3IR8AxdZ+*IxhCJ0&$c+@xc-1VwyhJh-TN!B_z5(&mr)iDTyxPa~g%Ri%wP}?m8INdP2R-JU^$b{uFQtKeU@yWxeAcrx7AQ&B3G)2w9&#ThxLbBE`VAm<WLr|Qy#io={(F|Vmq>ktQXM#nX-USG-#-0Xy-?|7Znvp7&y=(Kd%2Ob+OPxi|5MSLBG1!C6qKI17y-L1t=G||HW1`hec2AO)YNH~IE*6ecDTL;e3I51(;y<eDY!b5=oA%}4gy2TrERh^hui&%JL6YIa(gS8dJ26c=5l(WJW_eFKoi;QbIvenjBCM|i)ds8GpW**1RAaO5_Nt<$HA7osCmP5M{odf2ikA$F5;X-JPXC$b9tnga3f1&Lca+}nq^oLzT1#f*)_X0Xz8V2P>pXF*!6+RTCohB67_t8*T0&^x(3R@=4o$Z5NXc+C*M#`H6YB$#ZRfH|nAeeBd#D<@pY+UaA5iN$mUb32kDcD;QX0^HqTM;JIRG)&XVNP1vr>`b8W+IFu9YOTq%##Gp*#@Ah!@dIqjFcx!6YJ0%#tpCR`EVp3rbQ(QBXGPKUyF-sU0{~|KwaQ<kcXl<LLm<__$dnuAv7(&u01vpjL|LCTVZ`Sl3HS1D5I^$+<18Ub+#0ovWeHf3vZigCSF|k%)WEwx28;$Inqc*oxC)+T9)M+x`wak5C$z2HE^m*X4mZW2wBlX8tjt+ujI0oqZhBR3xk@>q;wbncWb93p6801K#eZ(6)5a|N15_wI<X~HWgnu8T`}HZS0zs$*9_+T;ZXHI-q4JsCS%I)my!aJeqjDdPMNzu<esI9sTD0I3N0snT;t%!wM#|4PP4DNr}5t;;~`h^%M+e`VvSLOrEv0AZjy;vFaJkWAp5L8~&~1NpzTzaaSmi`+pr|y#WXlbbiop$K#olN2yNc%AyvvOQr`!mQhrv;Wew}D&O~MbiSk+&*fF`9%lw9p}-|ECoLm4{1=E9M=@K?eX=lSvHluV3h#Dr^wLzTZwsGJW|!RKuA>t-+d~7d_2>aLRKe37LGF@L1{4>g5{U2N!SI=3{Bu}5ATqmuCnh}@(7&}`rQ=TJ#XQ-EwqVEy6o|$@qJLm{EVrO@IxDI%gpLO8Kvx2D=6boey=qzlMh6n=mm9>akSy}8a$Y|*k5dpXC@V>$eyk-G#jOlwVxnRO$vqFdAPnw4#t-w=n(bn_U(2Ga{&_mn5k8Dmkou>_Jh=WgeJ`m4lc7lgnm1Zl#2Y(MHAt-mXNF6ReO+MXn#npEv#d^!3s#X?TgPk&e>v<Rk4N5FaJ7)=?s>Sr9YcZX&((0B4mAP7*{zCjnrU*>+rp385Epc;IAR(bP$8sWKv%i&b9#rp<z%5O-?K7-9KP@Eym+(yTnaQX99~x4Fa9>}Du^QejCCWa8GXHzoYA|xu6!F08HLxznyxj|zH}y_dtlLTC05r+u?}#sa4Gn!)O(#W@*x%3{=u>GPLV4~`3V*LcjkJB%nE=2F3|*B)2o8)KP?d|f*EDpQBNS)E5gW1xqWDPY4_x$<VtY+|J61oObai!k*=q><63F8mpy1j@2W=6@mWIVk>U#(yb}Vhjf@x9`TzDR2cRUXami06+pPdt!@`a55!>)8M;geJ<iD$vAhL~Q4wL*K@^?J9u?-;M7`~SJqAB_{Eoux+*~2MjF5sfo?I)V63FK()haFO+21xZAa^K>{Da0$lVet@p>dB<8es>mojs{Y{F&E(OA@^UQ4HEwsqNV^12r4j{7<hmQggUY&jItM&Djt*`uNt71V*xE|d!ig4gPUNoT29zixWrTox6tJ?y_eg@0GT<Uwq$!kR-)dgl=X5Hp*GbJe8-xXL*6vJA1{|QeaFYY^TBK$V4X=tr7=tAY7D$hvgnE}bk|uKAj5XxV$4nYGIZspxjsS?XHaG3{KC>3$t+Q3XQUH5mJN-IiK^9d^J!0uoLm4Y1c%q@e;_*XbXTS`H8*v@-g_HnNLer(v9@i3TV3|{kdN9{*<$!!M6(dRpkv0ng~)BA_%4n8EDT0UfJ9)LVkz*^PmXC@K<l#zOaZzau;|ZSL*Lq(G`MM9jKEX`C3|unQ84YCVZu~ho1Vxl<R}d<Fl379Q4vjsho*Dg{dOYdK(`zdMMJ*Fc8L#S>quATa(X2|qz$t`G>h9tVjo9#rA!K@tMZqFF&oN)&s-#J)XvcreMQ<rzgV>>&d{yGPBugKn9k-{$nue|g8{(iyps*7WKkqhKWB+2?j}{`tT3-a6O^7c?+NLRAGnrx?twVC9&upQlcKOMj8+v2URO|zTtT}I(C=_>R+X$jC!UTAi1JOrYchFtuX(lvfNXN#He$_2vKNUq)`<jAiptn62L&IRU4nMVb1mRdb(k^dT7#c6=;MGFxH>A{I=DbNh%ujO;NVLK&gUkIUK;Yt8Ry=^8w;XKHT8EX9DvoU1}q^X>0x78#qd$nZST^U&Uh-Ap!oz^GW(z308|KmC~fOHk>}BQ|1K0TqYHcbSR4c|>}MJDdIeR!@0C)8BC6Qyrr-&aUcr{>d57;2H*102t$7MP$^)Ixv#GEs2Mup2i&EK&hh)D)DaR&`ZY%68=PeSt)lNIub<g>Ct9&Ar?P*m!T^B_#X&v#MWtJ4A=<wJN1b(vDJ9R3zm5k6wc`1mtvhpyMfzxXW2`ZE8wz5fY4v8C%6}%iS%*U!-n;=$Bc5R0B^MWiRfcDmt842XIxtNOi)#Qb_I&Gh+WhS(76YZ=b_*53YHjv|}h+N7d%Ipk^a@>cYCW-rb&1(Rn+rl-^EVq}N4^}Ocg;`=vUJZ50B4h`mcZU<qD%aJ&=~F?>*yFI(f}XVj5EG}0MCp$w=Lol0;$efBn#Kc<R{99q#07JLmDv=TxED0}vrgcBo@iXY;^NoOa&eNXZt0A&q%D&mW3FIMcy)T^B?BxnncsxkWL#U~K9GX@zyn&&O@p;<GWh>x<?T?P&3$pMqxNDm$JR9Sc2aj5)du>x`VN&Dlo>2e&8gnVKzfzE{2^!ZT;k3Ab!p)?;j83VLzCreR;gKmckhQQE^~%O(05SStwM9U!^H?-lDxB}43rh6<PYQdgmZhalD_L%k~hPfzJgv+!#)RxplQ|gp3Y`)TlAlU9bSlTl#7KhTxdicugy?Qn1vl1OcZn;_KY~QmIYk|^uCHor^qB{OJkY=d-;)z?E)T5XNB_72dZi;V|t~z{>`2M26og05+;wkgW+-2hP2&|yoiOPm%QQJl%Y-jhDi@G>VwV6`*LFOyW|l&)nehxlJC=!rWMj~!G{2pmtxvA6yWpd-~EmXiePqG+$BMrWnaXl_{gOR)T---QhTBRXaqQ|Bxo5)QY+=SSTH!JQLE~ss6wAU;>vukRT{EeT#EIOja-lr3_@FI5p#j;Eg`o!{(>8b{QjxmAN*K6ivH=4lm2IWvZ9xyES1}@pk+!{{<!2s0bF!JqEMNqvXXpV5-wBKfO)V^!Y$5|J8Yr8v+;S4!Mqa5$-d@)%bc6Xf{8G6q$jUVVugo;jdOCIkpCi;=tnNyK}L??9jOT&(%()T028GIr-kVxxzZ>8v_Mm-$~xOR7*4&oDG9kR=j+M*jb2lP%6uS+20d4`Qa7ly5|bj;YV~@u2I?S~<pj%SyXE^s&?nf#j$+lFnKG9%B$F_~u%-VEK;k4kK63?E^Nr#8NX}wvq=!oWH`<inC@k|QB~?i<hN^;Z<voiY*B0C|*HL!%BH<a+s`HTUXp%8I$b%9Xh7|+Mz;L7^7S^#jaD?u;^A@%+u<)8wtl>ccLP;y@b%NuNx;spfX*}(UXpe_~B2g`M?o~ER8ac`S&eR%}OZw7>2$A_9OB{Z<a=r^)O=&rpXtVoshVziedMLjJlVLp@D9;ytd|k+&hb$7BYqy*6f=~x3KL&s*2M$bsUsv>ZLPtocG#wUPl61_d2rqSp?gK^iDv!nH?w$}C2U34qZTB#i(h?rH_oR9UJ~Q=-sT(_=Li&7zGE$d{<cve4J!ypvHbXjd@|md*(VQ?@;gI!=kaP<Zp+rGbEwsd}S`x#HBRHn0E$~trkiso1+xTR58Ymm-0Z=y7nrD8oc&%+6-5><N-UN=ZGS`dY!(obmCngDW6=Y%|r~P*nRXGt~@#&X`2@Gi4M9_G>z?0_rb}VjwIRx)y-PC>5&j5msL_h3KXSVG&o%<4ayJV_0W~q`m1r?TAJFO;q<oo4EDJ=Ai0r(|Y)Rp%7#0GR4E@6Ob@lY*m2V-F;kG3BXo?Ij4%}u<ap`9O81O=f|-KVP#4PWm`$kt&PxcArZ8dug*FPuw^of@gff{|-WE?Eq)x!nNi>c%aL+epHh7k<<<VN7XUBXOPo8;Z8%ZQUct%Tl;QR~ug2xg@yx-0Am}Yl34d<H&7DA0+O49he4)6<EJpmGP=|HW37&CbycWOv%yu$g0viPLp{8IZuzhygBArUWq(KcOJ3XZ>il89UoCMjAS;OL&?T_(!*BB8L4&-u#xSDViV6R=2P#dVnW#5)k38=DR*YNgUWHyZkTO$v9_kbHAEY&Cdn&0e7IS%c7MA*mpk<CD<LoCSq$CQwMI3rm4DF`p{X1yDj+Z+JwX*;=4LCTK&n{bX2Z*>5FO6#fiQwK9h1mzO&)DV{-AlMx0#JvP|iIn${b!{QXhd1z}HX~=#j>yXgKRmrf65Z`IS2Pqy@PU)pH8I#%0I7H1(mQ@fp*TCbV{!CUDdwqwa;T&(9rr9>?f5L3@Z%7+Rl*lo>{~RgKb;)0?rjZ;OEj3z!}RCFm<#a96h8#|va~!o0d{TlA95p(?dcPmB|SlvPGyWqHYM;Svv#p)Ohu{%nG5C-~;^b&b|4ByiBF8OeD`3IDO*q6kkCqrBEe7Xj6o%mpbnIF)1&f%N@UawFigqz;@_j){VwQo+UEN#TvNs(KMS?9$?_Cy$WODjV+CbB@iy;2hjBS}tV<PQUPh2MjweUHnvCW|9KZQjk!v-oS>=3kiH0@GDEjvGo6!*yu^sZl7CMeC7@c&Sv1#ujb|NzwE3e{uJvvP}QQl{q2DK>?8#o;D=Xgyu=sgf-p8nh|CSweo0{GfB*qBzy6j%41QzIBXIqLwZJ7ZYMVJQ8%PeCz17p!YwFd!CqkE-Ps2B|>+mM_?#lKQmdKTEe`;o`GB=&&a(uO8l;-eH4fx$xX^l3yuQk2Xou?QOB-lC(qx@@~k5<3;q{ygCjsbJZTL-6JkQkXZ4gZ~Sg1Md~Zat+N)e*`U$J7xAd);f*b~e5~hr&*^ZwAvLSh?Lo$J()Ckh*XagjQ|?HFc7X!l=cgzqoH$8^XL-4L{NFXxoG35l%9slCPo2XLdmo(zTc(*yLxLT#i&kLA6IO0s5XHA|MwC7o)akydH#bUu-&es|w6XxKp?gd~fPk0}V$}MfPy0eYNfW@0-(iBmtu$cE_|xa2#v3^DL1_S~3Lx(rb3K;m!H|M>Jv)wT5x4Y3G)3oTBWOa~U_PG8+eDC;!B7A!-*_6%b&~x}5$X>(b2ztaR6Db=;8qz!^3I=emE_`r}J1%nK&msS0>UV!qVo(OYVH?v(=_zT|H`m{d!|p7IQa5&9B%G*He>B^``!kJpg3wlTr1{}&_;)I(66gYu#%|Apf}c_Ou64@(sS#XzvTkzhU-9T^bee-A8!<g+ZYB;xB7s^xB#!gb?)09I6q49B3xC>TN+EgZ0+e#hpUk9kmxe<9U>RrdFbdBnAlzQnBzdf`$VAL#K&GYLaBMw@8u@8H$?v<I3tc7Q1wVdIReM7Tai!`7^c2T+Ni$;VREWaQY9_&@Nj31*Fo=H$*K2dRI%`u>O18MpjF(mG;PTtBY%G4VONq&NEmbglmG<9nvJBHxR#Vz(eO204Gc5->%U^u;|?NjXU}SsGuxc%+cJ-_ht$;O@{)rt#x3^rva3PI4#ud|;N?YN7kvHs|$p0H>OPhT-wGt-VTt0N7nvLwgWXvQg2m@@$7FiM3r*?2BjViJNq$p4Wq+N>37YAldC+hKBUk@~|S(I(1`~sHIKfq*OY6klp!*Xhs_cs{v`4__2*K$-N#+jdO@Y2%K2SENw~$9L5=FMWQtmI_G*Uj>AEQM9Lhutv@cQ#9<(gjXL|{KM9tdJu525-`iJjv(&K7>58Cjh0F~C-jxN@nZmqh4jWwdiWGj46JV_8dG>}i5!N6&LZDqaPu+Om4^5eo3_E;q+dY&dDQ16k>P&PvYs?j1WH>38kU^^}5WI#17c8F-#tnV*^Ujhol%Ae5XRFm-x%zKdlBx7IjK?U!DUOW@c(swvh{$-Jt03Sn;6T+?bJNlTOG8)$I`QOzTq}Jow(1G|hUFW@a7L)NTWT^hClJc3stR^79}}9_;!z0yK=clwmgEQu*Cz-F&g!0FgRNX*F8`E>KdVe>@`Ps$!-iNyf&e@@>{W^pY|*`d?Ki0Dyz1F`b6TbOP!4Hm@HWWzHlwsC=XHA)6^%4enM+)Ias^ljdHIE}4b#6wkAGC--DaO%kMMN&=(^fSC|v~B4CM}?G(ouqehkX3{<Fs>W;>(Wu(lDenFL=N+(|?>Hu0eps^XzpnjLJKKGO2c@c1#&$jpZn&%F{#Gm?d{Ft|RLC9$7(l)MvgsD2HTkui)W+ibjK<PeycOZC6HkkZ#E0U}T)5%gJ=d=U<p+fJTNZ0nyrj5dX_lb>GjSc;p-!A)m)PMoh844a+Vw02N6bdU?s)1{`Peh*`&(JsC74I&{r&7q1i1YuoFH#ne6vh^$8{YU7|(;|^e9KjrBUGWCS_l<zBcvlORt*h~L;GtxG)9$FrU5$><dXLJ84;_5srEn8-HrdSU5hxZfYRsX(PvbxZ$cKnwR42%?%6UDsOS`RDKn}+$?3v7nnOkpVze~k*fo|mv!u>p?!%1W{d_e{LxWR<iD@FnSYlVv?VJRHJBb3E>3~$h3BRto9&L=*=x`%MzuDmtVEW;<4r(E3R^`FHk3|FrwsWAxh)U;hER(arHF;R*Q<u`J}%U|^1C2^5OU|74hS5``t_?d^qdwd<wdXlp9Z!JEXNkQh6TPFS~Z{f_85@}H8&VQt1pN(T2#0uW=!1Tq3H8R~rHO@<aX2|kUW~3*uWZhfo500J7l4V--&L0LKKa(6kcIb0-IaKgoP&?2zgm#TTafqU7r*V~nam3|DrLbwzN@N9557KE|^L9tEQqEeAuB;kmsKBAPgGdD0_%uhs5@z~>M|?5jW+`@0k}1td4J|GkBlY%XXQgcw5E|q3c*7ivF4U~D%ykATd?2|EH7RgotDHsctYn?<Em?0Qxb5aiMKErvfYhyWTz*i5v2L`@3_LF}K>vd8JFIcxCa65ilOP0ReQr%cK|cENXtuOQ@O;b`Pi&Sc2?J~zHh*;{H1*a2Xq{fx<V&QI<KV290Oj!VAOaXBINt_+Y>fyM5lFUWf5J^i6^<|SP*{~T<3CF=!HEQ^`JW82?>l<XdWkl8g+Ry~!we)6{+&3uJnT+ePSWKN&}h#XU2@b-8{ZJrs}@8;egzmX+*mvXKM{R>9#LQG|A-3p*vVz`b-hCcZGy+33)c3*L?nB_vDzU71wGqJ9}xyzMO7al(Ay)QROR=atA3Ur9qcN7Q5`y`tm6!39n8P>;Un<GW?k8mT!qZXBG$D+^o%ERh3G*Bx?;9A!3eoE1(e`gn02g|S5|9+JNKhZA6iD%S4vOPLV${Mp@O6+=n0nGlU8)8dHZ+Q5%l1K`w^kRJ&QfW{Yu{9&@PUv(lAOO#Zb0}bZLSpL-;m8fWRX|Qp6K??pOz~+lpQxbYei_LlVr{Q6i4l3fu!5q~&+7I&mm4VH?&lFz*wX*-`{GifNb;*^O6nm>cL_BSrjpJV#8bZJ8MEpVD4iwwM$k_M}Par24MAk@@}|xNWTCZf-IqgH-+h#?ne(uf8nC=;hfQC>#IcorfzUv9zgRB?+JrXF3WU*Cl`xTLs+zpnM&02(A5*s`9+_=E=(wzuds7!h0}ltxA;M)*2<2uO`RbvL))T{4`^TY{q)CXFx$=Ui`Zb@Ko)xiPysRp_I1K6)@abZyCsJPzK`cQf^U<QjFVN=gfU?vbL3;FpE|Q$_153Ppt1{pX+bi=CHZhb%rHlwW68kc1ry0zL{KL6tV5-Efe>|r?VZqh0bjML^~@z;?mcE5K*x#44M|3@`vf(2YRODelpFE7HD^Nf~=(qxTC)wSVrx%DV3ybD)h@trS-TxH^dypi!{pwI{&#;Dh9Nv3fodCZNw^akz$UevPB?I;-R9fk=o)&H`Nz>U8$5)-vHiCAn!G1eorc^w>LO#{}E1I9^vP~PJ2?xeN6OcPVf6*=i~Xa{b-=%q7#OqQ>qEG_$=XlmKz=$mufiT5~pLLqDo_<>|-np7vlG(qAZYK0=XE`J$X>R5`k6Two#A>^o_}Su3rR(bJsQqojP@mP3ff5H}#{>z;GVQN!`j4YzLGMp0PKNXH>Tf@)^NhuB7;=h~I`dUvv${5c-QmuIwuixP;&{wzd<vY(?l(T9NM=Lf&+=;sk0OiGaz;dv>U*)4F=jU5L}wo%y3sLPj5w<x$?~MI-S0oJHQVcOp;iq{W-|xF}$8YazrD@d~a&-`tit?rg@oh)?52u#3+%W^sI{v4j)Kx1edbgi7?#86ax?2@s->R%#@`f;6hZm<WhPpieZiv~tO6p1oX->k3ts#*5LOxQ`J8u+X~Ew29@?3_<*gKn|nvAc{d5KziRQT;oAuA1tFtb){5%FimStxzoLLqg3Xq|Ar55m8nvSF%K4;$ILbp-DRAW$n3ot;UOx?)c3-8#<Nk&nWmY?0&H1Y(*M+sys8;>Fgy&Bn5_AKU8;Hi(q$TBYgYj9X-q&r{nutXG=a(i_b6gM%tgao)J*IO#C_KmFUbIq*BlV+hKp$!W~NzjvEXDB;+xICk@ve$s6KfpPs+=Y)gvBxh;nM+TZ=|HLZ+vRyw4HaK}1;P92i2Z4iN`Mi#V7to^5$2xB4NN8}}{UWygR93sW>)fQNXKJGiPC$&yCvVBMM~UIcXbJ>!%?%dFhWjV*VMm)fVu3iH#T(^7>o^4!5r!nVdUCD6<e)#)8?M}PJ64`~w(8pGq2lqI?;8-Htq4qe?U207=UL}U#DqjU*9-)M+1)CjsK#ez5S78*JWTW`k~8Su<hGS$&DV(*hMZ^8hR+G>QALhJ<fVeW=Wof-?ULRb?DLLEpno#goZIviOhP%(dGO|uz^hWcI{{bR-vNZ(MDkSS_7_Hjjoh!Tnkt)Dk+%EXNuY)ZQnSbvtp@hjWQ2!NvS(X`Tp_qK@Ro2mR0Ba8j6%;jFv@S?xb)z}D6o8ndbHK=ZO_$``qBS%p_HJ2oUKfy$lFj;_e(*NYUD_j*(bXZ{&+Yqk$GooxkGK1sZ+v5RYfeTURa9m^Ge=*r2DkQ^Fo+n!K1QOv}z0i&^>CyUib<1zUx<DkwvM4no=Qx7>n>^gmN9FPc*q^iKkif}d(^b<7QGRtprnC#8?^@hG*QJ_@G<Mi|k$QPzK*iB*kB1jGWVq)R;&_Hdj72mc&?ArvRzHTpusPnOmjr29(^vz5semzv`4@i5l3z46O(C|JPYu19c&a*lB&u9!NJseujdCBQ3G#1}ef3S6jM&V8(?*Je7l@H(r5x1W8vOf<MkA!>YZ6RDLGQvk%l>@Q``+dE6#am<dU3$5!nfB4rTis(JZ52Kgy}3Nfd(kF9?%M<qop!@T2wa(O;fsrc-vTNLs^HMO#54<EC?3WVC1F-(LQrA3x#$d5N0;QRZ+dBjyU?FRkdkN-7cn8FW3?-w2@b2x+WxSCWB+5d)8GT(z1b6(1u5n<IIvfvr_d@G>x4_s&REqLPXRQ0oXB>m<o{Y_TYma$v|9V3)<OM6C=C7AYi-FWCN8sDK6;fm@*84FlCg!nv`^2QRf{s<`t)y4l5CI#VFxhI5{dXQuOM9%Vq|oXu1ay<i9n>cZQVPYjM`>pktgR)hR!mP8z|k@{2Ac-8U{h6(XK>T+iDMu}7UOC);^&wmZuHmtUqny|%A*){0|8f|sH$XD)0f=SPHJ^)+tq(%6zo?cr54g-{Eb^DXJ^ALX_P3mVvG<!Rm*Gp2fXxYLVr5YEF3K=e3<<!;B>pW|YL1G3plvo71dI<wWL!em2wpcU+_O8=1^R_}3t?>f-pvMf~N_LEogBAohGw0c8F$@oqFt~Q>9Dr!(vd}=c*tdou|>3o=(Ia5{V_5KXwlBHWT9a?iXmE&%x)L9L=*geB1cF7YDauuS@IRzEzlX^~TUgC|OUL}ohdtJx@F_Ep<jBJpI8}LXyuf(T3rb{241UhB*(~o<^ZQC6;ge=;rSO2MPgU}3O?NyS&54(Ui>+m(&bbGuk&6bL$63IdfEabxPzoiB&pnoxKvN^cQCN1ccL9AuiikPP^nBt+?6F4`pFxNbJFeo)f?#TUOx4Qp`-75^o0zq=FS9_F^wbKIAqn$DU8>c~7WB+;PPX)ZGecq<b;BeNHP30&dHsit(6uHm#?4OTzRK4u#I_<4DUxuGpFujWtf<XL?C@q!!(FEBJ_pp+AsZV7)OLf<wO^a-gjyE{VUWrgyqXXr40fiRZfy<FyqtkR1M;e_O<cI!Hhkjr5p8~Gki^<I_rJtNmgX`=4M_Ap%(#Rh^em^%nZ}u%L*m<x{81n5YRVemu@<%~MpsJ;s6(U7+b!5kQ@PjCy24ZzE9+R3*qX;b4?d^(ES5Oq!Iye=Y3eD_DOQEw8#MADI$JBXi-IU@G&~f)FN$`FWEEK<z-H1Mk=yuJv{_XOK=DVp6OdicfD$~|<%|tJQ0uQ2Ybh-7W0)DufE?aF>E6b-PLR$9eG6HV>#`49$jBXFiyAZZZG>!*iBTVzV);88iNbN8iEEUVIE#qnN+&ypu=!j!x1@{bd6;3rUfd6X?89?*=%XL$U8mLW=L}-!c@du}h0cGId^o*XWA%dj<N!sl1t7=FV*&58kbF)mN{;|@gas}+HVtU$>NS;drcK6lRtiTTB@{>hC;*Oc~iE|^~+O)b1E^r4SyPoRWpJ@;!Z`A?nn0y;oYrOQoEAfwun9obSYI}+~AM8NODIwr{su7daS3FcD8gOhhBv7Kk1N%JbRPeH+G1i8*0M$$=>{L4qtb$8KG_l(e04v*P>syQ5SAo{#jSwep=R}!QRJ6yEMVHLX5Fx5g1B3-aEl^VA<yS5?G&PaTElJrs?F~ji1N|j3{HrS{uY8LbP>7Hn+7nJr2c1dZ)h+v#rc<pRWMB!X14Vh+3ZfeeL!A;*U2^m2+?c4tJP=14g<vi*omyANS0cQ@TM9*F_P)&A%6Y72s&KdNOfWSJ;v`*~Wb-E$hf0sCv39z>8P>Ta-B!=nSpN84hTuh@84dwu->y3GEszY77e!hL3j<0`qYRebX-gnAh99FvB94iw@3r~{hl^vY_*G+kNR^sR(vQ%_7ndAOKP(3_PV4o9MW&;%t(G*v%e%Mcy<+385v*@hKX0v&fd&>;J#4<P`Ya1YM&3GOiL-Ip>xqwJ&Y<*UvG_6jCr9wxggt>@u>n{U9k-f1S_T{xJ`t}#AKxaI*U0+4!&%(8P*udt7T)56iAVcqVTKV(B@U!87>kDUufNf~um!f^v&D5*seg>Bq5}|4IJorP7`h}#vD&*eBBzGiua(ynvsg<7qWFDk$LBWN$jI5=IAlIw3V$hmLz^@<w;*U@Mx9UU4?X~R#C?=(WMjGpD=c)8BEZK&;bdQAM>9;w^lO`eC)~(JkeUcjD@?+p+LMg*1?odo5shF5Ts~e_SHC_1gMlOXs&CEDxo?Ve3|2(I=i;R%r6I3mw&l}%H$1Jb_n}RLHnZ(yGZc@!vW!yJ3c&?-8mUzvd$tWS1yo3-zv7??mN7xFj?aD<KO?5KtpU8;2~g$0!v@&ztKA<jf%9A1ns+h;H2%&}#dIRV_YKlG>pnw4PMW#j4;v9FY+M6cXs~iV+>lA=P$*W$mnK|v_b#7yQf5wGu`W`?p4^;6YjHF-RC?1`grTz}sK`qtr_~s46R`?gLHWM%Z=m~~X+V8}%E&n)I(v6TI8Z0+qeI%h4l)s#(Tc==8Qw;adN{{fp2}T8Q(=?Tx7nbSZ?)8~DGXvAq$!xNYAj~^g(U+)5sZjOC$!;PxgIz40msN|!iPq3xDPg-@bBa&0rvvxB2CeND~;LAO%O~1A61M>K`V4SVRm6)ihYkZ+w%<EfflwbTa=nW3NVESrr1>nFfK&x`)R6tBSH!kfJslU#0K2lifEXhE~QDgG*h+I5+g-VJR<4_Josvz38=djg`cz2u60!8MP_RS9WbCS_ysEkP%0&#xC(XayQ#23R?nOgTGpG@sipg+e?jVhKxyxfC=EU8W+<V=Dkh+N1Vgr$sX&rtq|sPs!NIcG&yKc~dfa7P=JZWRbf=k^v>?CQy<|>_viow8*3vy<1NU@*^?&78?Y#+mJA90jXmF+hei}7*!l)Uh=~cg(gv31D%}lX{S1#<&M2klt&=Y{7`s+Gb+L7SkFeE)j)s=ZA?nFB+Rx_C=r4V8Qe^HaGKDL|aX-V#7X_>{lgAZl?cIZF^nWQI|#w#tC+%xxsCSbQDn-c3^J}SWZEbpNBGpR#(cLl8V_f%ILFo3IZyat6-CLjB_073~<fbDDr44DG<AjL<1vVMQy`mdV0Ch%}Pwz;l&K<c7EeX6sEt~|u^MnTsVh?T`~#{d)Q*oA6Qz@46#=xd<?LmSTRbVY(83cFr1`FWfo`h{~j7Gu!suA1!7n$s{%6=pPVDkQG5Wi=9Np@1a_SB?ufCv7nQ9yVw68Oo?Tnqh`Gv`Gi$Ucmg1jCSe*Qq(n6%n{vs+s#S!%7~@)dx~jnkyGhP^#~LF=8BR^JV=tJ%6vx!!+<%?hZgbPrWZ-s?=;h-ADK2&Uw{bUbeV`@U*!47yjolgBf1lNEFhfLgG)jBYHW&X;#)4G6<W027=1;rt`-)*1~Pka=P`eCRD1ravvVcR&dCm<_zMLOMqU+XqvZ&8XX_RPfrMAemkSnnf1XcPoJTT*sIgHDQlL-h4V>n0V)TSS&@)Je!&5`pdE{5=36BA)uGmIe;VVUy-CIE^g^A4gReiSDv(X?TU0iwA_f)A!)`x#9@Qqx3i+Wr-ma!<BO1O*#)S12aq>g6&*-&dg4Ag#$hXx+Oa8gx(1JX2n`S6MIaUU53<`*0pbvo)iCRP*vbtlJylCyf@&?#h>(=A0C3Ku!5Hw<Frr-)p1M0kp(DpDi=C7?9F-A>mQHuAWme1E}wMHU0}4Awi3?kV#uUIH|#4B6vsNedW;Ckf{r8|qUG&v-mkO64tJuVqwWjnt}Gv+^I$t(5jzd(Z;!({OgFRZDb@incc@3zA3drS;a(;U_OrOSouMPaOZDe4jd|czHtQ(z7&f;MX=PC(e>D=?avPz3RsXuB0u6wp`>wV@rD311RY$wl~FTV=Q4{zOyv8r(5=rt398OUBwKBhu}fQ9c!V`po+YhGr4$?6uzBVs#6&`^=USRe93*Hl=x})>X$aR^2UBxV@vh>A8`CT2*|4kKz{&er|4<%EI+l}UB43uAE-;l8HV&@FD#8fvq@BV2p7Q_aJl8WxtDGbBfcZqf<tyJ2OX&fbV!1e3D>K6n|{=KHfxH6QOifqY#SqK(_oyxpY);vH>EmO-_&j@VB@{1GFz+Z#Cb$!HPIG}44)^dKsGV+9KAZy20ioC$W7o@B(=;}6G=!4LLO@Mk22*!q()!H3|J@~Q57D@J21{I2TbrH(5h|SjM<bE{qLyLPJ|MK<pmQMo@lUELN>4UL5i39V{_Kt-hqiIoK>y^hm;GmqNOt#dL&{is~CS_K<rc>QIbIuv#JzMsF6Gj^vZ^CZi_4u;SR)1sz?o03Gpi!Bc4JmlIl<eA--ka?%i#9HcXf|65gwl`zSGZ)hC976m|qrlZeE#j?qVWcYo3$QUt5Pvg{?>L@{WMLb0*upcqo4BmVL<9eWNVFuj-Se%F#tB`bUxQW&bhI$J1zKJ4ekfX9hj@5to%sf4@XQGs`lPUT7me-BG^aSuQqNl5tX4v&^hBnq2IkxNX)13bajwG(EMAHFHyn^ss-hXidu?~7`Aa<x@X63cs2r2MNOMkkHlkd~<tLpV@?6-h#V1Dr+MZ8>Bc-3iZTZ>x?oUMcMg9O*-j7I?*cvK&Y@PMLLIjnCIuAYE#8$n4~3QUXyQi07T)j?p9=s4JKd2_6`aw|Y@EcmOXZIAoDJo10A@(AQ9^gSKa1INn3Z5NmYf5r%R(q-QLelAa^bkU7bntF|LindQ?RHE^oXqWaT|>6be1=ow$dfj^Quu{AGNHurO8z#>IbI0tB+7Bod(S<QguGGd)zM8O_vO=7}(+7a-&bKoY;dH-m$ryf5Jq-i+Q`V9f8vh+3*FB3!SE|CmuzIf@igd0=Ni`f-@x0=~1$`TxE_CG*m0tgqju+H;GrjxK9wHkvFoxEcyir0Px3SzgORnkBQho--2ze*Ow2Pnehtp6M%aP=T+k#E<tmVV%rxEwi%+_iFFGn~+5L0{H|&ptiE^E`@rV}x#|(-Ggh@GvXSBFp~8Af9*pV1BJK?~ur6Jm+YJRp_MXjhuZM<QPAzU20G#?$7NT9^uG3ijLt<^JwCu(xt^RR8z(PPSmP_byw3n)@WOv!Mp2jIX${CFU<rLN%ca5j}R<{I?&J4;=c&U9MbJ9m69&Pi6rr{ZBluH>4k;(8hx%jfssuQ=}cY)uy!41PL0=F5vEiSC~*le3k8s$)CZA7uYkcBdIQm`4Bd<`{ji-TwN;eu^3&H&xyGFfz-uQU33~VlE~jeCc;$C|wn<;?l6K$V*&~TU8H)ES$A~HjK?fFIM!(1)-(T)^n$83OReB_p2sWTEVI@%YTN+CFpREn4lN|EOt9ItdwGP_vV#W~~`}d^a2i{Dtl(3a2xDH=bGr8;mwLl_3(j`H9aMZYq!lw$>JYf`axFn@gsClTyFvu@**tA8qtPZRc7GA}}Rd4e=IM1>Vsl$zaXYzGU3`1W`hTUzH6GSBLckJ4QKSpD@h)mJ!0;bNx6t8$jYPkbwmp;m{fW8F$YqVG9nBfk%>rIO+#+^j(lQvw;q7_NoNf_IAQhEgjN5-@Y7aae@99VD^*79qMz$6czU_apFpw@%qm{mklIz*uL$4LCB$>Lug*H?hR53IFP>A(uYcr5&YRE|{g-F{Hl*aT=BRXFc7?PN#)@WsN**1Xit|NhHBS9x?)2YmWc;NWtE5*3MO>RUporC|Ez2=Zz~p#Ko0{2^77&Bs5|a6>+%BDYu^si@|w>aD8s_)we;x|T6jP=aQJ7c$~|LmA$7Z7rSIWAhrhDrt~5(h;f8;r=tx$#YuA-gULT7Q39eeW;<VgI9YKgk{b`1O#6rvAVCQN^xT$hgiWvZmX+5^&zK~uK|eeNNWi-a61K{S_YMnqtK=PNdiihXs9eN)VelkIUn3d!@F!bC<p<I1Y!kn%s3;msyz^dEs?g?x!B}^`P{9H7`f!IGvCgw<&qJtE)ffK7(lXKP>MC&GyFBj>=`?>3lBnq{Gw5pCc?EdCZegdtF5B}2FYqYusdX&DIwb$F2=D<{h`6b#Amg*D+2_tUF|X=)Qk3i4N>O_=T#&`^Q)C!@tqF0!Zi6AjwzuM9!Z1_=UGW2S(cRf_-s}|`Y;fK#uxD{$)UwQ&y&&${V|Ikj5J+kVu}KX-zSIcyXb}gPod@Z5ACEhZtnA%74ZDzPU?aH?<fU#CI?g+m<sR#7Fx(2x)~h=d<N%2<Z_!BmoC(Dc+<>`$nmv~s*bcfJgo;5A&Y8Xn1PAFAV{F}OL%F0uHHsx`XIJYsq%hI9J7*6*++K;cxUJ<QQ2{$4<Ir)1FicpsOeL1L*%^sKzTa^qXMc1W0$=$Ska!K18&sR)7uH^2L~e|o)r8uKRj6mMTm|2LpqzsQ;PS?N*IgfoUf<Sn9D#Pr;kejZuD=v*_H~B`;0mIv_YD*Bk_e&UNll<?N*RrI3d~5OE+ARY_hkZ>exGE|DS1nZntRtXMk7vOd_{e;A?)JUExmnbkohyfsV%mv{nRQtJx@?V;!{-vT)<(r8~v3l6XSeSfS87Z-sA}%Rti9C9b1$du(Waz_K9s3Cu2p3$Dj8N_w(8^I#s)4lX6)iN9e0x8&x=B?kP#ayN8MJf*N=_ZxLJG4WjKL8J<Xz^CT+VE8$Dh1+CKXMPOjmS0Fb#VYV;PB|Tm-X<E904jEhayl;k%evv~*9hToAwNNIoe0VK(Qm`Wy2TEG603%JkZO<HcqXlMWA_Hj69fahjZvW!WXFoZyJBv^0$G!()uj^h16o1F`ov)BH!hfY4Y<K{k<CEHQcq;8xh8D{UOE`#i$r>`QREQ*Nd(-`|Iqzks5|>c9l}E2bjd`0L=!ap)|-_Mdb$Z?I5C$3CeF~9q48$$84b$oOFO6w%>;$-WQ2yZ$p>^p&R0oDS_AV0w2iRWMQ~#?$cso0yYD$!d&?J@Ew4vIkc>opjkRKR`$z3HyEgIW!xGU6^;OMu^^O#`K6ozcbl8XFIq{p(c$Vmt)kdD=rb3vOVLRIS!`K0=H!I_onG>QcP}~Mz)k{-Ys!7^E8Xhkgu+gtmryc6Dt@=^Vworfeu2XL$R4bHu=AN68?R>n6VKeSl5_^l<_8-vab8w|x(Zz<y4Zx=h91K4Lsu<u7Uel?><Te<IrWDeeb0dnr{iz8zq%}l{SQ)1r1m$U_0@?7@P&o#(Fh1#L=!EkVH?DKgeJ@VI5#mFLqM>E-MFMn!kuw;57un)YG~f3N3uIVSr%#v{%i{i#sXfFrQhX%)yoP!&1hcdaPO-ugcBTqP1u5i-x;5fD`)LO4HQrM$aMPQ+j_@p9T_G=jf2A_$)wH|~&+!msoL{@U79L<wZtgnWFi|>ch#3E9RTERhL76N)`hjGsIQR@Xi?-W()osQ*x{KeZ5Y0hF^~4vbXwExAcKeR~PjBayz~wRpx$%&@Y4JvJ%;j!;(hZ_)LUjtIkU;eIENg+woY>d2gw#_HE76po+@t~P4ZxgE!VIB!p<u;-52#<rO~CLK;pN+cqb}Ow>__NYyxtrCPV3z2`wr!J-J3%)x<kpY&bP+5iaRnEHAA1JUj#R>gx({^AxD1x+?kY@L^ih7o(bhnV^(ci)1xq=F;lE_Q-nv>?!aLJEm`+C%CS=+2h*U|I5Z|Iap{X;qn}6Azhpaj9lAJ#MyRl?nSiM<7>=_l$PudjlK?)z$c}nhCQ}^q=|WF!2ujFO_UO>G#5Sj4R(y9YUEqP}MKhXM2W!i{mWtBd04N=6Mq$US!ToG{L(n8T{v)Rphj@m<K9OZup%3y&2M7~5OHZLFqRtW?f&w*9dR8Yy_@aM_LGb-uX3-!L6}NrDp1$;SA88FWE3R2O!HIA<=#~NDjVWi@Zf-_P5#$P8RX_N^*537-YvN$@$5VBv`uyFH=v>C`M0D$HyB2Mw+XxPQUZx4{O$NHoN^OPV(q7tAPUXzu;W#=FgHPgjOXv>42+kRzNaqRe<;cOtC+PR>5N(x(4oPh_`GnhCn*(|8{WCvEX8WU-(?gQyrgyk9<0BY0tYFxO5P6g@Hu{IReO;L2L_yaUlvFKr%p%=Skysh0$ZXjX&-|KkocZM({U5A1+O76}ZFnr^!=%k=%6N?n)u6G>=s@M>ru}~<C9#h8E`$D^DTn8%$eqEZ(?wGFd2pRr*NxnZomgK7EFCfw1mcp6K40j_n^>RQr_$>tR@wW(e2Q-qYvx|C(_s0W`&sWlNomCNTH-0v6i#mYI4oJ44Lp;22f+|;(l{|H#TFqfWiUP|^tf|6)=p?0VaYof>E4hX(H%&ss!7QIoqnLZ35xzW(Y({ymoI0J2R4Et)?l<$locXeUq;*%kNICbMGdrrZKw|veBD53y>)EbE9?1zUOF1fv&%v?sqSQ@7XMJh$-l9y#R0e8f<gczXQAA(kw7lrnD}h8$kr$T&{mrtPmqWo%QmkHv^W!kgRc~nQi?nL+^=EtMaED8pj$Zd+$Y3ab<OoaXl$uj+Uz_wUrB1~{J%3Dx$H)`xc*Yb;&gbR(h;R8c_<=G4+YrTI{1!7z;-!_R)!X*4)yUZOWA(z;QxI#q3L0!nlY`DwN>j-pBu+i_Wf0r#O*|0%bIIMl|-j-SMwf$%_511@QQ2>g3}Dad(F``8K-ecn3jFGK&8OQjD*Av{e)|y+QkAW;&kZO36S+FK%mS@X?o!E^ZI5zz|VZy$6;CYojF3d=}I~V9~-u+$#3E#=vXB@Tm~FRAt4P<6dpLWzaF(@u&9KtY_un?2yb-tp1docJ!NW+3DNZ@rb0bXs@iAhJ=mjxytU+A8l3s#M8g09RTKv_EOse<xbH_gLEaEPY>88({UGR_`*t<%!C$xx3fAB|87%4XfDd>bh99O%9pZB~<Shx?8WDhX2n}n$!npfDhuLF9j#=IXqIX7qgjR)70gM;iFImnSyZ#<SwTA}XSoLwW9FgSU@3=9%)h5!*L764h%qnoxYSaE+K9`ggPl4mC_&mdu1d!wJcuZ}+bbk<Ch#%T=nFC2*?q}Q{@=|B&Th*GYKXPpzoEu2uN*}1vChqIe(f}6D=#Vx0Vkor2o*8IAHA(W_Ex|ZPa1I%(32KHGD`F|uB3r7A@IVL01oHPcK_px4I}`f{>T0{Pb1b(tF}%Q{)curJ)C(|k;hH&GBl*h`tAg7>KD>+FY77<`vwtIMOeJk1R#-)rBZuCJZmW<0j?nL+XbQfMg8e<`*DYimX<0jf#!-ntu*BRTsZ@0e3@ybxK%hK`tN?b7GTkO=uTCg8DLi`o_;_chdldc-2#)g_2noyl=mYwBGt{TtLmIC6>(NG&E8!J%N_5PEtqGc3{Y8Z)MLe{Fmf!#35(z#nJ$m>l^juF~6ir!OTpm;(on=%$p3buRIVEp;3M@k%yc9}<dc6*$Y+_>pw+339O#ay9)IG1EYp|5I=}cjoh^L@&D6=Afx;}TZs>Hz}!x9%z36ue9?Bc80h+%nuS&*}sbb-vM!zRw_8D@l5ZI&eORD*Ty>IvOLnl(uzL=9cR3y~w`;`!`BjyI8JK6`><P!wVLtW$Cj*jOKaOI@{25HFXTU2-XnuhMM!(r8tZUhcDpa<&wY$Wc|}nfef!9kfjeC0hcBfx<Z`UMoJ2x9w9cFgWa#tA3~Zu@1jAf%-8JT0ZSkSQN!NpNBca5w6SU*bo$zA`4q_>mq%&tldU<Iyx8l`rXDIWYA)2%n`9XVX&g*m}$k>Y$SzI)E<29GE2Wy2$lXU1Z!WSFq+heh#ApMSR~Y`=RFjH8d#e$>)J+Wnn|mNSMvsc{h5|F9QGEp#bu~;fUzn(0aKXPp-qaulbZBlbN(xz;f?|=FkoKuhC0}$cbgakU&LY;8e)L_x9d*zAuVjIFW44^`{8mf$&WpQ75H`Y@OB>+_GXD~^}JCJYxeQ|zDy3}ve;>Ka2nDsFvR}L63u>l9=-{QZLryNb#>?IJCvB22!SE~%bv^8fZE_YxuTq);%*M(kh*@Z3N5#*(Bg*!-kC`s%8H?Dh43bXyu4ARk(}S6<qDx<+G$ywu-4DdZm~>HSyXM+<b}0(1vfM^tVKEzk#9cjqhq*sn4`qex{I!F(rsB$n%L(`l2h7WhhMBJEO3Nr&s<`9JQOLV<&-s=gmWDZq@a?Jb!eHf4z0;Bd7G_H&jHJ<X&(mBAc|;HiTKr^;5_ZPdm6V_J;C%;+(R}RmBV5p?>Zu#Twn$A@^#LDcQbjxqr)oYjQwXP*JEYJ)CWE{rs*u&bV!P@TAN1&FkABC7-Vy``D7Z}5nw4OQA%BtOW0|y3bb6W>aVkJ@YfOe!t{;`mdjzxs6(b;U7@Q3NEHwygoE5R{FSJ9x7w4{v`@-)p2s&dW4HP=JHW>$beEVsR{Q?0q`=fOTVq(n7bS-bh0`>n#$E@T_c;l#y*{V(fzB3)p}OiRx8+4iD1af(3WIUY!}7V;h;W8pqoVN-0nkSf4P^+x(GcVaZHGQ+MeApKV>UPrZx*pM@pT`o0*dxkpx2)wNy|uYk$vIcW`~T->cGp?K<VTe0D)qPy;)Tcj)o%`P1qAP>+DTCKpUNIg2xvy1Mp##jcY=z%?3-GMn)q2mI<XwyGhx1Fl>FmpmMW1dESL`n#qvb*WT*PRA!(HhI59YfJB}7sgSfe;T!Be8hmb4!^!XCb7@%Z+<WsX=sLpBvKv9@-BOG}B%A!!PFZ@rcRbt4_OI4AB6c6$50%poo1#<;%}~n3C$iSl>C1Tl>dPtt!a3Qi(}Cij$8}J#QxI0ZfO~e{dV%{VTED(j<?I?4_4t?;7}3KKaR=x_tqz`IT~#js-YiHW30DT_rXajW(BZ`Ng|HfogZHi=DCYrL4vMyLI5GXrT*>*CO(=pf;hn64Baf85GVPFO?G19dBhytENaSwx4R089|BJgtb(TAWp1vmXFXgf|p_2@Ln$(4kEv)G((MhRY=d?E?BszqbO?Ux;$QdQuVeqo-JO>N=?f0IOWli7^;95p!M{Zk6P1fr!LSosB(czPJ_NE?tvKrwu?J40=>H5Z`*y2s=|9qcN_kBknbiTvxZT9P~TF+RB3?^{*2c0mI$|@PM<Mg2$W62~R2zZG}6~eDw0Qi?s^Mo~R0Mm($2FmqdhsX5?%=)Y2;nNA3j@UAZt&TfUsvrr}nO=?FPWLiVCb$P+>5lrz5kEM(SeeQPw5Ck1zG)S+Fn~{X{{gu-*fyU-{i19}i2{fF%IUs;i5wvjw)~xUmQPCC;<?U~rM<DblL-77mOSDJKRXfPTR!_rW3_4Xq!kAk;w(-{676Z|6%JVn(MSy_RbGYN-Qj6cF?--oU<ssNEMJXE#^?YTc$mv~X|`?yyRCSI=($MYl`M5(hMWK(DJ`M{rf4B3L<{V#1<u_OBw@Ue$I=3uKF^-FX5=>!=6v^+P|Z@$;KLtSfM}or^I<we1mE-|AXjEX;gCf}#?q~iS>HMoEx*GUl=?I{<%7jWZfSrhb?>u}TEOBJQ6x=_heZ-RZsM6t#_G5)b_Ex%kM)P0O71Z6O{+y^0u0PlNVJS?Ku!i2btTm<IyWB4|G<%zBNloEid?e(N`3$|wO?D$3KEAr`3J}W)*8-1{6HW*3=#N<l>gwh7gpw)zRyAjI-Z*?qohOdBNo1+*g-Q_InT|euK=7+NviA%s|pbW(~=KlCGz05_c)QVHyFE4PV<v7DHGajXs}Q7B%k6S0F;2uf)oG<eEB}&>jG?MIAjuGfyi-Z(JwS0SAcD^Rl!S`ayZ!bhh0jLR7_g{?nSD8R{<bB=BJI?Owx4D@O7DuVir}L*}}u1it|sum|Up-DUvj{-5Z?GnjoCHvBd=%?D?y};_pVSqX;+3#+O~yEE%OaGck=6`%PUi3W`jlNq~bTx1X@0FVFi+|0iy?p?R#t>9fsXP)OeDqe7ZHzUM{qTMp$AokLs%ENI7N9H-_21un0tve#JRDeqT~-jwI_litea!?`<w{vtzq6bEOGp7E#Ro==bzSR7l<-yg%B^8-=p5!}~ZQVfm?*yl?YAQ%JzcKI4Kd<{cSb_`Q6go}ZSc6Ch}vj~q^>|SIyc|7o|ZBdk`PJv*7q2@AtcSI=j6SkVIfn+f?vKL5(s5Rtm$cUBNt!X@f0OdX$SV|p)bdl_Y$;P3mh6zORc0mL9GBUXFIuNZea}2|_HT*z!IzgcuhZ=5-@sui;mNHyyK%&c?N~B}#<-CRP!)DgigDtEi0yguHgBiO}kavL)c2J&BP$x(vdG=rwQVxTFDjSo_2TGGaAG01}rv%r{abz)_B0bP<W~y9A-B&lDqM$6?@z^RxVY63xz?G=ievRM=Anm{9K0{b(uDHlVCI@zU*MV8FK1u0*yRWcMDjEEB2PcxcyuJ&w8dZDs`zELCKu{@mBx(WiC)Dp3aH55!-1z(#Q}M*nNT~GA+v>VLLHi^hNy_PBpJMJ83KfLLpk(-laT0&x`ps)PWeA4@qf_UY*Euqz#Mt~($|G{DE=U6^Xviq86HQdEq<-6Cof7{$J)eZJ3Z$$DZK$TiVWhiTlOg(L{#nk&c$OXbL^M>Zr2`v9x|%i!lFlq)*T98vm{x!>nzIqXPD&uLx||1?^Y5*(q>rUkWPqIwB>J5o>T$m;MmnU<k^tEzkXJx16*KJhRZkJ&xLkt$8y(POX?qoe9(81ryebkoj`DSmc@{xC#nP0lMtPftgJEQcR;V4j9XS8Mk@iG-16>RZ&=xW*S68Z$pp#8Z!ipck**S6ch*0QhW`dbQ&-`iUtH;UK@yTNa7(N<!T?y$w1=|hPBT}<yx<TH|Jf(+_sc>fWTl@`JG9({g{6O%?c!7Wx-lE1TBUxRSx6q;9VXPwCTIR~L<KKMUN;WX>h*PBtczDc~ego;6U)~B(dg>f8QPo9o4TaBoJt-{!Lp-=2?)lmzeFpFc_xxZ1L}gtvQLES7(|x@5DzMLywiJINfZDr~ae4ZzJmFA>(J4MMw9K|1L7;CXWdPgDz>+qp2>n2tU`uai*`^NyS!+*Vt$;LXq>o%9lsEjfFu%bDxLU-qU;dn+BbSD{+T3vPK@^61MG5zu??~<<6N&I-r1-P?6<JbyWNE-am>0o-OJQeeaB~b)13en@7Qb$<oH20D+I=*lB?guTA>zpID5=+XdoR2w6rlBAw|G3IMEvuhT7nOyx+-!(CnLx5oz>fE_LLBywV%ug<pfrG%M4SBV-47mV+L5$7=%*dy#~t7`vmLd0#8~3GX4{T)e^;L??00G5w510uNqDR;|{~fyzK$ZOWgbL2|<6%LhR;^DEf)4OQ*=IZQ)6<M9M?A>dAAM7<VMwcje6d@7_YHrFhP6Ze1!R+>kV3xh0LMF@$(1<@MvYU1VH}E|F50frvOCEnRKT7^D`?N9m7w&YswU<&oo}N|d7?88!*6f7A<01Vsz=Ald;1ya*VgH?O8AA%xL;TQf;0-<d+zbYdHhBj=H1Y8YF)^5^^_R>)RDeT`$L0-jSEtVaTUdeIjeNHQwCR0j)Le@=zj)iSrss7jMH3(Z?`R^32U3Piru;VcwXd#=@3c*PTc{WPN4!sU%vw4u8>*;iDhdJUnCm5Qz91JwaXtulQep^`^7GR2qCSDZ|KFk?suA{F=94#-Ju>+*#UWx=^Hl}_j5Z!zbtn&8unn!*^m_Ih7ICE6h|L;!CIMa)Q4kxh$&bc_=oVzFjyv_d>iD?Ur*s3}?-^SC2T0xhO<fW_~%{eA8u!`ivSMSX~4**?6LJM_`z2luL;-1$nep`EXbN$CqYA#|<1*15-QHlycODyu7?ozd6(JNkN#d`;ODLcw)k$?bT#7qfdagD2Vq_o0R-s%#?K#ILC!r6Q~rxt;riyuX>t8WF{ZKc6Juo@P_wo}YSO6>u3*B^^$JFKk3zz1Z44{=&Qmu<=rLDsx=|$0}$^t#}Rnao(G*>~Fg0w<c^Qmb00O<ju?GWwYTyQPGFxd|oQ)9C=GmGKdzkgEwYXM-G&iD8Vn4m6k_n&YIpHX9zI34zuw9r~3j2PwAEfKxqT9Uh>_;;d;V=^dWq}W!r%m4ngBocUM`ud=Z;}H4hr4AtQ=7MY-yeNey!YL?03tqqw2gJ+hs^>@!{AQXkK&cbr@ZL_v)?v_b>YQ_dM21r8k3nFvogID(b%<H0m2$&nD<Qta(X!yIDSmh3ND)tM=DG=zm*XJZ_Y7`i-P_(ii683-r3h~Mh&6kN-cK*j?@cbegf{xt{K<LPfJQjHW+2cjA~#9)-fe^%~+%XDklGmnvi$Vq|)s>rV!mj8YWH^A}>bAk+hL-XSOmtc9`17thizAY{`u7lFnvFE-#U(?7)c!)6Hp?sz)#u}O`UR5rcKLiaeuPS$S-C|g{ij0F#x}`flCC*UQsW7_)+oaGX1%ZJ7*_=q0c#|q8yEZAjn3lblxF|cin#(w*5ac1CFE#8|@9E1UG$P{(v$m$*dOpSYeDOEQF?z)0Y<Q)$l*|G4_id0K&SrfVoA#xqS_8<pp=##vy#^5aMAK)Ca~FHwK4d0M?e5CM5QY~}mmUa3y=z2AjJKI32PD#b3L4Zg@ZqOKo~8~I{!}I$(-iFb5fhngIt$Tqv+(hBl--AkoSfq%tf)$Ui4a$)K$S>Cpc;uLri#fCk=Q##b$K%RC?LBGALAHg$lxScYV4}FGK@UP@UXYGXT>=L_;7r)ar9dut1gTSnb&bsfXJ+j>@hRdHuOF#An<IMHq%FItSJs^MIoWuJZ~_7e$3~CwSt>Y7A{;UDpc(@y0+^!yPYr=A#BB$-$iXF`w)HlGf;Y8$uO^&9CqH&feV4Qk(c$=cV2G0%!QkbxJz}OB>Ok3Pv`L25Dmgc<X2-JOm2kfq~afBe`S+dr)=#Cv`#6zD8diwq>xq>Y@L`q*`oba+2Rw@xK6M+SY}?$VNh9HRC$||_xldkDU}7ch_9)5paDCjUa(Wl5PODpjVr9nJkTxwv!xZUk4}4`Aj6?`6t%*_FUm7D0WMLuai=i?;TOrTk=BQbPq^BVBVivC1%F*R@5EULJ>rZP-6XXG%?^UlR_XjXP&X+Eh#iEJ?awSt#h;Ga9Nm6@^ug?&(dbgVhJt$bJu4|~;1%}TB8QSQI4OA6m$A5uji_Pgvb(K;t}9eCI)~Tc$4D!2AP*UjQ(YLsforpON`xA0y+&g7gdUJ-XeXeeXKFy!$f1PcBob}}2+t#&m%lw`5(b1Up7Pjc=k~KJTDlJtL<N1&Kz;sTiY~~kxb7gAo4~8aBSomy^&Qz-5L(jJNPaK5b~2UxSWpI}QI#_6*?=6^zDn|p(=rPs;0ZsNcDTb@2HY+!t=?ZDs0E=w^M!5e${FJXkjJ(2=(SOa9LMY1!*G_#6}h4f0^N`7>EV$uur={?3gXfKVM37ndFhml0;6D86JDO%O0~~jwOi$*nc}tkjgIh-#}~|iL&w&Lre63%02<}r%f?-SbaXLcaZ>v~(c@>e`Mw(xaJ&*#RdnRT%$yVW$7U=^i?K$BeG2;a`~{sR2B8s%601Y*Dv4ov<tpNeg1m!KsiLk2a>W*+7CfoeUa;negdN<6O1@5kXw0%)iKN@6vSX0$1QMK&coBVvvzZRO>;;6SgqK!KtWJmazlY3gY=~pQZ58h(w=G!?yWn^zWP08)21t(a$Z7{CLQH`WF^+Y`U$%3P?Re?3lvNTs6W&K~Ir6E<-nY)MT2&Bfgog+ZepC>&C{VfjDp>*aZVg4ImBDAviUC$3R6*Coq;x9=*T2JNlmE}7pN@k81<eio*Y8<e3p>44L4g~DGmVXjSA66?6Zujx#fBqf&vR=`kseU9bONWlBCo=`nk#a(<--6%e~?ADGGkUE0W^q+WAH0>L1Igval}%fyeWie<69rAiqlBbMJDSU`q74Dd3$>;sy5l9Xe@`gc1g9H$r9v@|HKobzT<6xZV|F;YzR|OpS%9q&oNH^B%nHJT)<M|B@!XzaT`>N;QP!1f!{CtM9~2q@Jt>0O+CcU3ReA!_u>IFzYdGA6gg?9YCtZ`n>jjndwxR^abA(=1yhc2EC)?QA`%hhd$#S(Lu$u!P#CU6B6iAT7509gWA6czpJQvzc%S2G<ie-yb8PG<lZX7J$6QJp42@4r4K93ujs_;7>*cam)WZGAluNm+IWziSa*=iIw`w6BvSwFWd06bf*TDyUu;)4$E7#++POLKn5`ih`D<3G5^IRLjRRzT{m7}0lZYrgAWzRj$`-B9?q~Dkt%#%qn<!p3#QA*9Mn|+v#`euy4M&rayVx@Anang23gJ3JjG5nG;qcjuR?4numpp*)*gUTWo2IZy>iqa~zZb{-LQ#JHh9t;{w2d6wR2FZpfK#oS(-v#I@&r*;hu|5`Q#XJCg{(b-oW~oYQ&&GTF9<>nBF#z>ZOF(wqNjX2${K`BSAbADi?hxmFEN6O|8&3F$sf9~$R!6*PlA*&YqII(<mBVvSPwVo%G}#8~wmwa4Jph9~z)t84I!0Hg1<pgfn{NOP;@5JwDp^$0I~!q3_x?(l27o4;w#Jm{-Z`>gFbg%BDz+=vt3)o4+OV!hq*R&Rs80%($X}6i@EJbV5T=x#_6HD?h`><asCyQg%L2lSURKRXz0Wn~rK8R|Tq{6X!C8xSAlk?=59`>V(Q*OM^=RQBp$I|k6P7QmlRs_#1MB3KBI^quFYrU0T})Joh$u@}SB`wg&#OHKT!cE?f2V?3RD3kB<aXK}Qn5_}2bt4}bw0b(#KG<`zP)4&(Qrt<XxsZ2*<QfHEwI=?x|&k0j^8RgIs??1ScW0IZ|9aM6$^Fslj(1XJ~_E%B%Js+ing*wvlU7_O_@=#;esP%e?@|54?gJvEt%p2Ckk7%a6q+KL>1bKe4gK0OtIB8q?F`9#ix!Pe|Vdg>OGjlECXXqDMNu#d8@m37mRK6wo?poFi=F^a_3aFT@@A=2Csebseom5x}tm7<*l-$KAqqE*f^_~b8A*Yhp@fAR6$tscKel_!)qFq^DOfPY&bIMM{{BjbR-z3fp+7(TQg?s$2PC4juet?mR)$uTJB)SdH(S1)So9DvrK(N-LALxYNAaA%+yk>)|=;<^{gEXpkNf~@}g%fT&}deH|CfTj+IArhweL&5@TPWS`l?kJ&Z)?f@7sSpk|iyZmM|G%qkD1ze8F#aYws(gt;nQ58IEp)cHeX8{3=^Ke29BtMC6zbAOV?5Z=V$ZxmV9*DwMkG&u+|W7apTUApyJ43nyF8$D{hv<Ir&h4ilZEjjQrC@MtPU?1{_?Y?>!0!j5m^`9=y6fwcnMD#oGba;;hP#%I7=K-DHQSlvGsj%suf=L18;CnFIWtuHZj#1X+7$NOzHlYP8c&3Pq!KHO_B)`BX5r&1bK^>Ia*g=h&utNc`oe@zW8bG=9iP}ilhJW$lZ?tn3`O90@h34?9l6*!kip|Fjo0>wV5VxYtie#aXv*bf$cg>_Y3wh&TAc<*vId+C)brV~V9ipvu>^iLMyQBAqRirEs1W=-jnshrhs}@R1@N%wCYK54YgNT105Hzz^*Snz)zV;=cJ)l+VQCtnSZPjYz`ar;4wWvIoNbaVUAZ`=y)MOeYKj(&|Aa+U9LN!KUZX{2H1ua8V$rM_Zf$aeD5Ee3ZA33+wyOQJ;;x^2%M|*i;BdZbCyHMRR?(!2x)LV|iy^9Cv=NBmAx~$jdtbpvBG9iewAj^YOU)`zjPM*2&OynET5c+*R%EcjmT|0kEj~GS=CRX~snEh~!yfP?YB+hX^T>JrjKcDu>yy&SYMTIWyiazlhxJ$;zzXyt9WeA8f1m2*+J)z*lo6+(hRZ2ZBFIqBGD1*Ebp;1c(-q0+zP*O91;?Mt%W+C22OBwR4S)J9gXrG$i6O??<m59?6Zmgd{`>bWwG~e~HZyv+8w`v&EPhzCBa5R_4p)^f?_Xve8+_L5iio&a6Ll!#7x5@#nV$$XVL{5v{Yt%5e?#~`vYjoF1misej#l!q$%xUT6HaI+}i5)PIIrA^9R1~YsQHDH2+=!}Z9yf0%c@>;hjs}SY1t2Gi5%UbF0zi;+Ee6H_*jI2S?ZT(5FqC^*b|IG#JNEY8EX9@;y)j>AijeK9`E7$JE+DOH{MIs)wk}x2+15otw%L}^$=J~>;QiFed5lfSzuE>Kz%SdS^><UB>s-g|7cfBBR^w{cKFnwNb_G7WXH#2^;~aKrB`iJ!`h3S!H}IHS>`OOaFwYumwOhB+v|fX&aQ4=(wsjj{8&RQ8`KfT8xz<{@M0D%6YQbr41SR;A!VLxnL{`{m&`Onq-8`6B{31^JN!Chb6}qg%UYk6cSUqHEv{avjKdDv6s0m&Rs>(_*KUha={mmp%)~NzfjaM0T3BF!u<CZ0uOu(Mt*CnK-N*;i)p#3lqXYdWsu9^G{;YXbgnE9Y}(+4zv9dNmJz<y1pp19^^f-rVyyl)`Vx0<Dk780Vx&L?R&XpSRARf5U=*x)1@ib6x5XJdtKjB#0Hsdl$77yb;T_u)l8PKTbE$M#p|P~xUaXPu){{q>dTQzLlxBFXb@Cj0ru#BS;#DKWd@MLKPQ^ocQB36}j-V6#H9S!|Cz9XjZ+5%1#7Udbr83N|loHKf7fq5^~;j)GDdhOZP;B43O;;#AL<Q1rZXKTV(nbVJ=L;;5@yVq$neIYN~QWT>q$A8nx6m1H`>nsmfXeP|N>rqOLo33ir4|2433qJSMN#&!EzMz*hxNdi}b4A!Qc8OR?<aSv0SmV#(_wY*c2RbVMSwi95^u7?3wnl7#kOYZ`-qEYd?4Ih2-!oYZ#pP5l62GN7Gfx@caz#U{H82*9940P3Pw5(}HS$Iv}TvRP5R#ST#Sg2MOlT3WQvK`I$%J3;-BzsX;0`b%muf#5#rLO+*@7?olxU(WD!OhHBDsF;95~MFE$82_w#d$}cVgok>ADn>}Lvt^?1u$Q%Fa2&>O7z1Rr~2Zs>B3>paoFOzY(W@brnU~f34G$Ya2}Ev!uEky9G7plRu0oB1UbgjrY{V*@pLW|X{>=|I<eXZZ92cfB~t?LREv(?f!saos6!`^WkoF&P%9r`px~wVuL!v+&Zd`7r4rGaaoYhp;(!xbH-T#|?T@QWK1i@`a+Z$2PNkE1)JyRNkVt%7hFG>7+jv{%5)3G~!;N^5FRI~#|Ddphjj^i-6-=G29(#u)W19~~-+j(I6vY!6W$-1kFr4Is{4Uj3KA|YZ8lTM&DDu-7Q5%!eMFx;|>Q^s&bVn#d1s8Q#)h$8{Jdkhu&MgOzEs@O#$T{HZeh`!@A9^KijHIcsTwzDEsH9=LY1m?in>iFb`}=Vsx^+6j-~KTq6RpHP6BVe1o`TxNHS4U=@;PO?D=@Nd)-Q65y9X}zoXuFQYbwQJCKJYdw=V|4R>%!DAe(Lu6X*%w`AX&#Q?QpXc%x<9%Ea9Qw|;e^1ySwmByHlEEQlC*gpTs~q=>J;$I$BE%U-0ppUQ~``qPce;h|h2yjPMVxlk)9IYs)!H`3Zy9>`<D!ViuH9esi(+Ro<|HA3$Kv)+O$*7$Ni*l`zU1+Sp0S1+^%PvsB<jNu<>Fer7QRlm2m??QHqtD+@}2=JE?U$8d+>F7KLMh{X9Cwh>C#AnXWD!^j#NC)r|;RyAyER@Q?dg~nCo?gnWxDFTUfNbTU8U-a3K(<gkX2i~^)9jYH;&iH68s4%_b<V(hYcTwW7h5347>`qbN+V8frr;s05Lo6l&P3|lRYh-Hz{rfH^u?w^7FNWC1jeG70LYZ9L%~Nt*d52fs)QO&%GGHfT)xS6(-~C%s)v`H*K8^~Fe~`lnIE?By+KmBiRi6Q+<}1RiJL8h&7Yh^szI#8L9^5><X9WoI5{jDoRybJ2sC;Tws#F>2OdkpdH;PGF(On=e2mk%ss_NUwa{m^nte2{qYR^a<c~)oB5E4|&E{x9g8tTw`wRonBr0`m{9t1(wu^v9a*w>uCd$y1r5Hq|7w?Hr`fe%30}K+|+AL`Z$Xi1D9We6-UP)}jhgIa$r`;hOdz@B+kKpx;&kig|e#X=l7m$}{8Z~zHDGd$UXOhlST%A3JtUx6^&cM&YpZ7ps#0jeytroSi*K6i7^}lsOL=bDl-SD&AR?+Jr{{bCm^HWk{6wr_Nf|)Kkz_`AiL+V5aCJ&wN#se<Bnimmo{$W**VCz5@@*!&-#8)cr)bZRY9ftuHNk(a2lhVhCm0j|1)`tH$?<9xe!!=`ly`NVbqS&QMVj0L>LKMv73I<VEYVjnofcF&2@9Ew$Bo*XFBeMedJD=qCtw0zM+#bw&JfvgE9GRz(dB~g4n(3$b9g_`H_%q*dTsWz!-n=y^ziTrB`~dN7<cup1y=A~PaAb-&*43Z1KtO+SX%*`qv_Z``rL<al6k+Hck4&hcrQN3#x7uDmjYj>dk#n(1loYE0deIiBqOm^IHUOB-R(F`dxmK(M*q~&40q0aDd%+8+U9)BtJ!$Ndr_5_AR%^`MZ$(17t)?k%DP)W;FMT8l!kQWeA+yI~5`d%>Rb}AhdUB63PDp_I&JqovMyz<>#hCZz`vg`NNLO~kOyT|<B(YNT5mFMQgq5D|!P4xbw=Ko1>@*V>Mkv_;%l!3(8&Ejkk+v*0HEu}LinNa09-&USj|%I?ASLiDqDE#ni|AXltBA0#{WG=>Nk<d{9bb1ximb%ei=n%<QGNUL0d<v+0a?m0h2o9J1do>Ek6WaLw1#}$TAmK+d6+=%k;7v9mQ=Aum(%S#lmu&;xT4`TLO2^<3cQO`>^Qp=ajWEkVT>apq1xr;eH3n;Z@aXrAo%{h^M-}YLO261gqpTv;<aga0@oCk4R)&%_B^G9@PVNC4J`A;GPe%vI?aN1?i@HVh6G^%ilKh7uPkJ1u2?XW4$@BvUS1!n+bK1ufyJ}-7{t#xq-Zcq!y6#eM9R$sIun#|1}3764PXU_NMk|ic&(&W0VAdonF$}7d%7_COlCC3D}e-?b=oH?pi9do7%3>Vk~^GA`r-WZ0f=afvLv6vbdv5>bSd?qcASvz=~<V-xpi=`wE!jC@Oad&N!nU-Vz5XkmSHqLJr{fU&MCrFI_M_$;qa$S)FKwkLBr&=i10uZxIRuUM){9+^FGOTGf=LeyU-d10x&S*g}%wFmMso(VMAn_=tL&MDE|Anvbc{hM$xiQlJt^!X9;3jJ=)N`0NdKSR%(*y->{oc_^Lul6vh%At)ZlBNoHNR$aisxCjIFGy(ErOZXwEHOK>Q_2Q>`<=NA$j2>}1eXo_>%JNfaSk>9wPiTpi!OZy0g$?z(HUn5_dxY56e(AX^S<ri?#x}LdmUn)Tx>4RZkh|C_h^&l;-%BDzy<(SxCm8w>UO0jpvZBl;o@EjB%xTiG=ePXTen~Q+aua)~TWg_R5GOJUjl}3<y7z~gkddp9ziZ981(e1^own;|XJ9q%-d6p2Igg{}|QC!y5O#DJ+#fy;EB3XSPrDG^x2NisFYMwBH^D1)bVd#bQF%;;GJPMO8s3$)zkI;QrnWUhBSK}1+h9DN{%(z!MqPmZaSI?9^=csgoGSC56Qs}^8u3iQf`Ah8ryVbv0hObl7+()cn#@YF4f6Y(@_p<vQoB<I<2@hA%%$KJN;p4>b-U%QsR3B_eP&w45H8p)zihQ%jYMTyx>_jmq2I}n|niI+kWBreWB<r6=ed#q#kp&-{9x6S9kzpoXFt!rZZ0Gjm;NSLODFV@)n_`rs6<jp!V8NH|_-;+d3O&pva5ZJnG+auVd#MD-Vx!6Dqz-uyZ?`hZ2&W~-MA>zbAIhnmZu8utT%ewTT&7(M|3oo@f-J&|mo$seXzYz}i%e6kE3`ma#xggYUBoSM1wO^h?!?h4)64Qbx&+T@WO6$PwLJQ{gfc&}SS6M5*s9R!nkGSqFQwbzoD7E*ZvwfYOw=m?)T_wfhbTQcqD|3)1&PZ!DnQQjpFihUqCG0y5G>o8oAwu!WWOR)-b9f>{X~(n${xz*RH>QI<{K+3&r=xo*`_8~+US;&PnOJQKN;g{K9Z#cD}N5kS}%X`aKjh|DOIHq+(5Zjv7-C`|AP<Thxy^wR^``P%+A1{=haD9q<kHWX)8D)f$5hEnj)1^J$fz@n4@HmWH_b9x)D4Hj-uQpQYq%=?;5X7HK3@Q>hs9D7VlxSA$+=o;7V4{a*63J<M8O{Q4c+0@x!#p$u3Alzbif8>sLj-=dJO3Vk)!__J6!i5^jFh*q;$IlP}<r49)SQL^qRuq_fQObuvZ($ZVn;tf5ERqJ)ny?xOP%P#^lDHz_$DEH3e0Lh&oYK>@TC=m~_dMZ8sLItJMxU^dkZ*+%7`SgX94p6{;z%+2~%jh7_5wXMNuKz3$W#VuO)C|qzu!=rGO-ND%sPAAW38!?<a%_|gZ#$oYqS}x>4dq$PS)2;UCDioOP1YQ|(mFtx~x7;Guj`gb^DnQOagoYP808T~!9a|3QLKra|{0dwn6XZ1*Q?}yQiq&JCl?qD>i;98&C}XXBtQ0S41j||^+HxTNnN9()LpZ=LcH5dc<fB^r{lGv!6OwJOc<#2ngLYPBDikPVig*Hv<H`lDM~pCvP3h!<!DtU)w<Y^}VMLIvQX`khLOThx{90jrfa`?nA1(s##tGt}+O`VGvdk~Yp90=B(n1=^_UBkh0a?4E=S6A*ey9#-pirdc+*w|Ho-}@FVPb0~67Cm)qOs>%-)Ona=#Mg|n4WN1BfkLajc5moLX?Z&OLgl3W{K<?f>se{`gt{r7a^s)BgExHp{II34!L0X2n;D)HlCSp?5vnKRK6rXNT+Q-g?_lx@-F5nm~Ujc^v1B}ZzRzu?h~;7^NSMG!ZiFMi8BTv5EtUKKiKZll#I0<V~o|jhD;4Nem|up8gn!dGFP<7C-BGO{AelRZ|5nYJPfqfuIdD8iXTv`QZ}Op+_KaY%ya?Ns^O(tQi#HjJ(xPWF7;kTmWl>o3f#P?Ix**-M23Rk1a6@9Jql?Zq#D|u7B4iajv|QTt;C>Ic1x9-+rvuaH9m+#O_ECb>^0fgm%Ldb*zKTU>qT*#=pOJ6L=zCIhJvgf^bCM*B@S#PoMg7HDd0)%>><^H7+^D76lf<1xe7g;<x=+DzI*dya7xMH(zme<JvL~#_8w{M!2#*?2)hI;CG?IZ)Tj&owyb;)bbxJAtm@Ix2D94eoTLKmuF2fI3X*HX2+9ScDpJ1O1?4nM{(q3RQ1m6Vg+<t)UO-4NHVBGlPsvIWum6V_Qc6-Iq~J075NsK|RNae%2}K(@MSO5B6a(W(UCzMih^D<M62{Hh=joGASOm#gk-6|XR0bL2l+Q==&uy$FBpb+JMkoVF*2O;qdvOToeBMpPMFLY$r4*%p0x$tko>4k+E_nHk@xer2dnkghox5rKgM!X2HB)U81*N{CvAn<88Q&}7D|n}qsd>}TAnc)U4A!9uCBf?3eAi5R=+hd6?aPxiJv1+%?^WWl<-$WGIQwkH9>!5L7NjV{j<^>RM2?9pexJcD$j0mm4WE-S#J(S2)F_k$tcCz*C2?{9X8>*hD^mNFhN6`ib-TynvXG!_Ogcx%kkFQv7OS-u073wu<XW$!<hIe*jwKkTk_C4udWrZ_X)&DnB481Uf-;icA2ZTzF-3j3G-b?iEKa$Zl$+r!a<l!GWnGMQIpvi|*JUh;8DSFFz}y!1Qv!OBwiMKwplp`)bxteJ_;p@=S(H-IWFvKIrG!7{Uz+wXU|JmMWsN@)^@OGgtB^B0wzV3K^e4#q5{u%o%gV3uHzg(CEmyoY^#7HVL=+|0G;y5zM|Yp(3Arh;^3nNk^ZzIORk+gP<J4(Dcu^NeLj}|+BzNx1!pkRmb7IpuvH2CLPh4h;LW-g&k{JPWRVgZtWK>vDx`w;Wxy=q+EDoo6S}Zc}cf{!xk;I%pUs*Y!lnQwmC**-oJ=2*>PkmYy-($8J>t)m^MH915arp}LyRzXR>!jObb@T(x07!#SE*1#&IeG0R@DiYKZd~&nijW%|9WSx~0|{stXbuKCOdLQ$VpoHZ$ai^pk?&ou&qNDz(jd355)IG?azS2`<OSLAR~`?E-|Bi+P%BofU|^a?)B(|RpMeqc_eDN>=w0u&xX@EP+B1d0yhDsOo3v-jx<<i+buB{L2f^&}1w?D*4q?}Knvt!fR)pcK(#=GtU$O#%<;?0Vp$zF8#R4JOQ-yt`9~(8?!sylaa0q=@rFB?T1e!!WVB;H^n?5s0f<$>^J?W;P)Tu{x*u{WD*Oc8A!>Y#Pz}LJvY^th<iamnlK>Vn0goUo3JJ1iJL#7*lt*`2NvQ(%8yPU=#|NA@c5qmK*k$LRDopw@8|Dw53Oo4c)Il^|Ej@OL|^spI_P-X5>X<Q|9F_8XfA-?Ggh{{(-h(sp@T;8L5K-aP7JZtp%`IrMWlxUAe#?rKmkc#eSG&mnRU$^fTZ%UVVD`rd;Av>ZJW`hb%8|)G9G9SPheR+wMb-@cgPL!C6xQrAtShM-Qa&^mIi=da6Kke~qwW7qszd%Y2ix1~0-zH&*4U-nPMf+aK7Q>LNg2&Y_Ji<sAR;pN~Xq07`Acel#ETSOVIPnb+Wi^wr^19`=+fe;3_lCT1Y(6nF{O&sd20Y?o)`7WtgifAzz3N9yM*Cf`k%{oJXPYfv`$I51L?bYd>>ziKhuB;Y7jFxnCXU4Krz@gCti*fVCrjXacEz{4j=L7kSxsUG5}Gl0;STZd-q{GUwjy9a+|$Vop2)2fKQ|t_b`%Pp6m-;5cC&564FN(>T6}X<{9J>MPZn^gnTIovE&uA*`G;t9$??sO%ra0pMgk;64j<4t7wQi`p@c2Q6d5rFp3Ns;{bD+}*{*j5m@h)OJD3#OLh>%$br2`&${xw8s%VcfEiSfiOSZ@5(}yI*vYe1)Qvt*Dv(VHamT>V;E7Btzy*IQC(tnY{*mpV4q^UBK%AY`r+?R+4uer1&)VJ=@l@+ikTn1%b=t+|<kM6BE2ut<7sO$aS9RWjX*kU?eU}LB5dD8V9y?gxaLxz>E020p(A08;y1sl&bww)r>sP-%t*SIHYY%k7QKkO7Jtoo!Yw5~TH4Y~A0e7L$HPUfq*DE2L=oLFLgbyO$66aA5M6&8jR!s;5`Bg5a|5mCkG@OU~7D^41fJ$#MLcpdOk?jb-dT~K;~K1157upHbolI#s?)EtgPZGh$ZR93r~)JGlb-#hpo=oD2y0~X@j`^vkudN%>!h`}-aQD9ki9fJ-?_Nm($dF0r9iou)f^zr_s7GfDS=^hR3{)^@c%dL?<FtjEFg-|IW!PxI3#5CJm6+w!UJzj^H;yyY+ipDlsW3Hp(H42D$V=vkym4jRTLD~X?6b}nzsO%jL4~gsz!0xSn`MSJXXAn)Xt5D&fUrMvrTc_*D$iWWmcdB{LaEu;7r`S=~1@cm6y3>d)vFj<*I-8qI1Cvv~R`(kJYXq6G2Xh1RQAM-U(Zuz<o%A8JyTGQgfS;sW+BiSzl!jj8WCdNJ?HM7k6FS)dt7e)|Jt&Vrdyk~uKT&W<HFXeDG)3ica(nJzcdU4t67NQY7-7RD^=9(U;Sg*?oMjI2#5QUU@+m)F&E}1E7q+P_V5z<osAC`w0Mbohot@%8-Nk7(VvFH?H=IjUL;I26*iu{f6nr**ZPzQmqC4n59L7_Z=q&-ZdoV`iQ@TwmNN#C(9U<`WS&_*)UBYcK<f)04Qf(nw$%Un8_5rLYzhDa@n*@f%P#}SbYuKR}^WxAL$F^Z5_$G@Zah`{p1G>h+?H9-!Ku?<31R4P8SQ{mOBv`|MZ3SjdpE9?&5RI=hhDAGCpi3zwbVCwRjW3W}l_gJ@$v-tq1;%&o@UAKoZLwReC)wtPJ2JJJr-@!+6pXLUVJI5znr4afi|f2)fI<<rF7SyP%nrWL7p%1ljPeUay&v&zuI+P?9dxD975CcK%NP(!E&N>bE?DE<s)l@+8hW<QkA)WE0lKo(pKSbM%UgB{6)k$HQ0!LA|69_k1V;LH3<!u6Dx2SaMcrhwO8SX0rXMkae&vNSjN_L#S4n}F`El69-TTtW8{B^277_@Pk|bLStrH$E^I*3vtwjMJz8k&L?8kZdyh{o4gk7n`?hWM8Tb>H3+$84id79(i|7RWG910HaCz`<ZUkGlA6$q{rgS-)LR2B+KQE#C4k~bK>2LZ%dc22APfzy_Xxvh7Xa&$0q%9mRqqIJO$15-eQJJxVG%Viz~BS{v7qg(Obg{7JxK?9aFT8&B-3}8UPI`}g8g6F$TH^xLZNYkPxKgdOz({mZl7!9+nN~#Z-@AwGoH4l%C$r^7~>^M9NM+eYNU9XsbG#W-rD)hFIj%xTBeDm9Iws72+HqpWxcDhn0{SC6@mRJL&s||OMO7OBp6swyI9}R!|;+_l5z|H|%zFIErT2#$i>h;%=_u}of(MiP6hymfSI_0pop3yYf3gwMR?Q0KB(B;kucAD;8D{jm4BG~rzw8XkV0us~Y@W;GKDT0DF*d6DEwpN9dB7zYEDIHhwZl|(G4hJsLqJO?RrrA|M-XD3Jz*qg(MkV6E#=|43Q4jHYOv;ZvLg?2*m+hiXNCxmDH?_f!jAVr$*(iXIBYb2CC(<`RD2|+z;^2Df-`{eK$l$bt__wYt4fM#cT78NnidvZl%0Jw<t<b=FMMvlwc<4Pa!`CktflfZd6S!`zP3Wp>hyn2@!r_MU2P_dr-#dvXxFce?gZuo*B%sC7ltkw#e3Jb;UkfVrDRfTIt5Jg`N&htfWCDpxR|aI!dk1Rb*hGu9y8c6QU7w>r7sK<=5ML#kF?QUMXm2uDzj6#j6Hgbg2i(6ucW2QRPRo|<1Z%0}4=yw`_=a6D-nJ4{Wx}M;mNP1dG^;PB+4uajK@TIu&C)&vnrA;ZQQ}$$MgVcGJ_Mz=5QV`!_D)>faeL3!nu9XS%Dc?F?r(Q8XauhgJOS52mPDV-PBJX$DCN`tVtx}XUQ~J<V><qi^9r+w#)^Ne;$e*fo9n^6TnkTLZjVqh24lr@F3Z_IqmQP#;Fl`y%ug&t_vX^{NLp2O?_Plnmrj;S=j%DCy40B<)|Rrxvl=;wfCl)bi9MuOTAVvEq^G{O3CHhjq@V1#;{U|@VDNGc&5=5ti&3dM)i+Y@bchOe&PfId&L3gwFP`d#FJ$&7Ce+bHL~(LrKQMwK0`qxBKHlw(0L@zqhi=2FFUXL6Qy7$$0*Mp?VLME`YtM^}8`vr7oKVd@S;48oi_Hqcd0O3Ws#sXDVn763>Rjp?k)tL>bv_~^jZ63|{KWnGhQhLadXSjk?%8{#Y-pA$;c!xFJw6>&*P9Ay7RTa)-+t_>CuUHB47`wSqamzC#F(=JYNs0ZKMhF=uWhi!(2rf`zH_;PTnVkI2PF-Xa&Ow!riJPU70?$Y&uKQ$we2J_#)a&-LwdPuTS_A?{tMafyB}Up9-e(%P!LN+1^SX>!4DZPPyjs012PS;3%O6pl~VO8UZ~vU7tU<}!$;8#*rXi_cMO=H`173e2#nn~fWEfo!&ebHsPq54c5xA!&A89ACrfab*rN!xD2Vl~lEUe!ZQ*q;8>7wp&c;<`Vc>O*L>36&ih~aK(a$GYwaR|{=K_x4M*-Rmw=3voG?dEoQgq6JIkvIsFd3rrK|9-Vdys!&)vHQp8#2rCt)*c@(+F*<_2O)!Dzsysv_zDuYgOR$aSR*pb%YOL7iqWAF9%}6M)z<}m*|A?t<W%sc}2@@j2V)ST9RNu2s!66J&T6)Lo%5GxYTVtpA9!|YbY>A@qfZMbvp;aSTz6BBP#K6kSPYl)T~!K3}T$_D&gg7z;kM&Jp8{QHcx~&G<UnqLj~<NX15T7UY_FyA0E5@IJt&Od*_a*UP}S)lyFk3h>t0^Kpa!J?eaLJStNd)wroe)LU@1gqm@FcBTK<RkklTci&1m?Ro*}~`>?^gft|)OXtDKH#+l;CxQR*)&PumIngVR9W-nmc&>07zbzmk3bQ(t72R2e_C_#{*`)9jP1cp?_LBj<^Jm32`TZad>(?z`SZt%yx4YD==6UYBhL-(jYhfSSSc-o>xH4$pe-EB0MgM0W}V<2BO$3S%6eM&!t$Wx)X^!>vPv1}fp#Qg&6EQ<02Jm*cw$GTg_$d+L`0u->;vv*m7u~SL@s-YWJ5^-};9=??E79>_FuSR`EK388*ZisRBtK1V>`j&&At>h7&oTgpktIp|s^^1)_1sbS32f5lyZHb}c6_cK7dig&MQZeL5HTE{Y{q`|-Z_jp%0Xp0lXTJvnAI>$u8*RSbRO=LnKX!+4|43P)Mg(sl9AL+Eg5Ml$6E(WBCbeHfgL#bJzYcN(ShO^Hb>Hg)^)V-B-$MM`dE)&YU(c6scYSC6G-kdLQYz)rIzeu225}h@&87269TJ_yK3S(@TQm)B{9jc$VZI<m^-eK|3hyIwaq}W?GPPhKu4WupfQrkxgtC_5n9}mRC1Hky^AILErTPX~sQRJvwx>J29>@kbRHk*VFFC<+zI+ft(qARmX&=4ola!XHJ5m|TDFYWirJCi@dXqy?Y*UqsEp~G4X39S$-7|gcAzv$bxQC^1;4|?U5DgdxuXBxcC0Sk`0A<CqTQf?BDkjKune2H9jtM&UV)|c&F!8;WDcladf(v2TD&G^26c$_k<M88bd5@yiQzNhFL?p&sCG;v+i>MXYCsyH)Uw65$!=+f!+yTD^5mY@9mUnpr`Xd^N5`RU<RLODpY;sv5>=;osk7*53sCxm>MU5tx01vJ8iJXoD4K?`0tgZP;mSircOc@Q2Pou75D}Ka2SG|FTS>+c{{EvvXE!dnHLI|nEKJr0?)7eiC@G_YNRodb&GWJL!YGxiCue_4qPc(v7yrMstfsVJ#aRnANf|?OSc2?HpKMf*5)93X>rSEckpeHWeIK;{$M9k-Nmx0Gn(v*Ux>^xLza#cCqIk5PG8ie=XYx3c4c0Abyogdf-+;QYI(AnZnho*Tjj0X8YmR~&-lGtps{m<<*sk(<gf{NvY$J2ZcBTa_fq8?yIcsXB;e3KHDn1PvL1QiHNm?d<%YB2;MH8@`9Cs+ULMvif|gr@^qJsCDY085C}0X)Yq*j@H4_6q>kcu$FDg?(YaMV0}t<bW#-)ZLM)s&dO?kiFY>Lc5eQrIb?Smpl8R+Xd<Whu4P?Qv*-~Gy~h<!9iWht<d_MUfaZ#OPn-WzL6zjap~QLOr+_kVMdWjf41L2W}M!xYOi1<q-`KEYSaq}fr&&;#WmDXKK~?YHi<`U8*LMmiQb6Cx`U$ZKxoqcdU^n=Dwpi1y0F*xSK4jU6g`K0y@^ljs`suEff|Rwq9A58doyP%sg<0Vu=HYJEL|`mp5jH(?^WUBEuOGizpdamyZFZ!+gR!+X`Q;=`Y#^qw-?jMF~eim`}d^wRCR`J?YuGOHe0t7a^w?~xP;y0*Yll)RY625^shcUY-bBmkw8tRiTg%TRO^Bn6;O7BX^|;DS58Ih29t0BW|)A1+Cpuix6{_HpI_Vc=dYn}X?Oie(q}woBq;e~zW-6<xnk)}{S24YQE+kUIrR;O3q$q-6Cw}=3{JMndvw#38Fazup<weHK_J;4N_nak0*DsYA#(_P`s$!XqAqtqM4|k*px5_0T?^7!EM+~5qR}M9Vo_LdI^t*|MU&g0v4}VpNnxRpMk<79*ln0FYhYU%X&y_h;dada(NLg>I+{eWXwyS$U8Jh+#wIy2a(*9Q&69=i0^-rk*Oa-~K(+@TAMLAnPy{2(FdsuvE{O>Gebzt7K0}kDl<r8W+<TO-Gx$rA+C{lI7HRP~c&NKJrp}<1`JBv9Jnx_LFj3cP3<ryCgK3*b)Nr!G;f25;R!B67Yz`Vkgoq7d{d*ceKVF)k)SJwVqH-BPg~dQ}Gymtt%k+Oje>yMg3sl(I+-16?eecbp0~3;v6|GnG$EO<QRXz}h``32eZwGF_6vWHb;Y^!tcAnRR><sG?$w-@{4TBySHe$Fustvr`;A|V3b-n(_qNiK(zyKkO_Q3}^Kpc-l+ZQ*}SJ&V}sQurVo3B#{mz6C?D?_afDSOBKN!#o0)O}a~x!v;hS+p7;K&waZp$)1#bZx8Zz7Xbj99-y4-`lw>|GLiND54fu<{ay5_`WRJaheV~fX-L%-&e;k<WKvM^DlHDj3yFcmJ$=v$gH$RWNBz%KpGGx0VZl48^}V8D4tv!1x@-_mb#ypb+gd0h%}L0-CzOrvcTBz3JscwLC><{=z^0Pjpm}_+C`+53kMh3E+P-P0{v*Z`ulFxF|$(I=};LcpcrU6EVK~husRVq!aiigHbg`Q>|%6a4-p_dR7{uwshS!%X|ip1qRye)u5|Lgl6)ogD{Hq(Uz#cgPw}fNW!|i#%gfY0YFd`ua<$Voe@kzbb#}Vt+ny>%xyf}Pg#GO=#Hf-+8@8&^-fyOk?X+w+81%6$xbOC37U&r=DM^kcXS0Z%XEZ3DI*XKP2D0BLMv6g$r@=RXXs}#5-waHAJ~6B1Y8e#}2!?~90)mXph+J66z&sHmI)IWO#*OK*o<7kb7jCP=qYRLC^kgV9qh&_SP*8~?P$hbj0m4KaXhj<fi?uf5K!o9S<d%vN7akv}d_;6yeoT+qycnq$BC9$ajY8c)X?`+hM$Mz?%x<wWZ~F@BdUv-ry?%eJOTSgQ9lqO6?&W=tu}cP6>yu6&QV)vW_1gvs^qogQzpR-*&h)Ft(zO|Icm6D3FgPlj&AAKQv_8iuj_rq9ORk>Rv!^@PpMKn!KFj%g5~`oY6oTyGw9n0&sUV?&_f-tUX!a&`-EX&YZJPMB7a|Y2_imbBT_5dLRW!>JKC7|Uy|Ek235oE|trK`Ph?Nz5Y~!_t@%Ajw;4aliMnhwHrov?^R41)!PgmQ6(WT0~qgNpVcKr*vA{qo1o~D>`W$@W*30`xML4MD#epA@kib$R;$bZ(=KOK7>t7GS!fvr1}dDV>lb*Hd!k?hTyHC(hhjeD4YI-;lpin^IBcyKbkN<#9zK^$@h2bn9g<<)dLPj=t8UPkd(%Y%){NN}!|Njbl&o_?gTtd~Kn@uj)oN|BJ|z^n;rK>{X20bNAM%AQbb<_$ZPJ=D;9&7l5wM;&pw&U7K;e$29y(@r0>X(&!SkjRc&g|oKu*e-96Ry1%eN(aRzqO1)?2b3Heh_Z<hP;4TlBPpAtm|lIoO{Y~&=`%|>+D`|g)!E4_D@Shn0Bnf!Kt>NNrFHYToP5o#D*Q<Tr3pt5v)w_^AYlJi;?2E|nz<QR^^)s3vcTfk+ycw-YYOe<u~CH+IS|8I(OMPGMjtgiwAM?FM}ZZqqT;urqTe>2-ci=`NZGh-xHGff=5`GpytRZ4xi<9n56ky)uKUL*cFPR1Tn(G?bA|0#lOK^n0U$K8Xxehu?18h%Z=>F}NL<OUbS}UL<~g*y{mFGV#<Pyjy<h)hi<voW+P&AvU-k;t%ViKl9gnVu)<^HDO0o(#>Ilos)=vBO-8%l=^?z7%p0j-kll7sFL8i*GJx=%3MZ8X7VVrFP<ghxL4C!Wd<C?9rKRP6a%El@hN8RQA*9<;)8ZGX;<DN}8ApJBw<=UG}nyZ7(%oAQ+Z*O-=r|#B%yemm0(@&2luQ@x(PA1ALsd_h=zzIKYo}Bdi-&n#`yDv)*PVJ}nByW2B@3itwhA&>2ByNHmoD8i8GGW4m35z3RvQ#7z4<1N7h%|xwM518^!~=q$i%3G^!Gk9y9$*~gOHc`xDY97NvQ%UkHkJix7KlttEE5-o)(|YwVp$N&#S+(s1c(C^CP>8e)Sd4;ZQIWpA*zQ5X`(U1gvsOaXy9q<#9MlO_`0m6=htWv(S22z@E^K}6l#bZbP+oq5bE*37goxVW}}_F`?@}UjEk6E#;h&5eJm}dTtT+}F?);GA%i09`YwYik5wv<DZi$r{ktRK2HO1U?dm?(<juY%E_nuhAD(%Hb*w8~#D`2q$2Fzes>bTJnsmSFe|`P?EOkDwBrpB%^5jv|Pp0Yl+unYXvoy8II`-^TQg>cTu3;c$X1Xs<c6AhQ5~n#)u{_%KB8Ld)GLI8YpM-sZR_FZOT{10WzB>7;DdV-hTbWcF8_D^G)wfYjB3adnf)mu|oxR?(?$R7sozoO_tebLcnA~q8Be_IT{g|>hYi1yos)hUOs;nn}nt469l|0sby*dwF<Lal_c2(*M@77fd_yFXf&v#d6$%_`UZi(M}Qf|l$a$9cbE%772oqL;mD{WW15kE)CwgZCfU8+8xln*xO{e0JJH)W@i1T`Xu$fWub{*^WXw~rV+6=>Ppe3izHK|`Ch@6(7i;&shll&~FL;epWE+fyyux=&ocrP}tgx?9J%r7k2^c+G82Wf42D-eu$jqMfD{pg?AP>&LOi$pj~MZ`X*DV^=*({u-@gx+1Rc1rjO?MFEKbvNDr-SMXfLl9&ncLa`1ofv2;0Rl$RCxl}x$0s`@^WaMH25r90z>LFuWy^z3}W#V#GOa_#o3N(R)jfaPP3njs-z@jBPx%?YD&$IDZ5gC!e1B=jj9vCae428uJi5@^2T`rMA#t1w!BB(siLxDg+!LcDBFGOUnCu7EpPlO5p0TwLC3(++J!>kC#^3aV5;%khHSzml2T~2&N7DkME(SWVU1G|W<M_cY`6_o`kLeE1sE{~WoV`jXt7UWqGD^dZ0#LI-ja(JqYY-Hs?1G#__L1q8|Az~hYfq*3?$RnQ!Gyp*?U?4F@uvSKVIWjTkid1p}3Sa;O9#H`Wgn$HO9tjqRfaAdc3B&~(85XM(D+_{@xnMG@664B51khl0qQgTGDY61&vC2jVV>L1m(V)T98b^o*3cx@BCLkUv0xVd@xh+lJ^j!HNRaFwICHPv})*ET=eoK{ma3hYH#x>1ewvKjpf3@9n!iVjvmt1RGXZQP-`M;I1)cvd@eTly_Q!A}&Rj0UWZ|^?#X|(=WcXvfK=n)ih-CzCMzPb~tHFp1QO(Uf|8ROr#)iBf(!X6E%;LeQyBMJb3K!J7lJ>D)cPTJn1WY+Gj{c{xz(2pSxNG6nIL&#jElV5NdYMg6&|J%wS_IPLg&k{c7&lh?xy1cHMdKPs@L>d&@e5j*TXSw0PaG)}RDU}-G(EcTp%2DoBB~=n{(_NMo@77Je+BS81(jGdiHxZz}kXv2V+ckF3^Xd0ZTx)2#*Q!+VT+;I{bH`XWa=wq@P-3(cL}f9{rf+JotExSE|E*NPYND9>3B}JVXTzf=5pC2QM36&G0@^5wpjCAMH3yN0Q%y}Mszf%4R0mNP#Nl+*wYqIIlyjY_B?=;{JkyOLCAIAB*Wdr_ePL_stK@jybFcqh^H<jz>AFN7sgeUFcfM*7vffB%y-=J`<v<(CMB{Ww)I@Q=Z(3~C%bfeRAIV*Pk3r|0uR8sIciTFG?%6N1=J9j(-E`l7JzOo;vG>oMLC6wVXgIbHq}$rFG}=)1NnSE}PTRJ2N59D%eYdW=cZ?rZ({yfab8mXPy$jj<<+|%J?>l=?BS6q-C9RYB@yd;<J7YI_%pg^D8L1DbWEMQSq5*;=0pm~r7!nYUB=U$rp2%qwavt;n2^Gmt#FSVaB1$n4MKT;_oG}V0GaxlH!z2XThE=g{`BG>#anFeJ<of=)JOsu%8p*V6fN>hu>sbVnqosbQ4wjgCoihb+(!KQTpJ1`{&Yei*{UaY^4TtX<ufT;f!1T@<r92?_k1(v{zjx1)=d7r1Bg+Md@FLClk%g=yq+<)*Z{P!g0^oS+kZBT8p=`j#rWk;50-_v1{@4Z?mrv0sp5!N6Q4s|V?pqzZ9%xH=vz#98GD(A0wz|8enFqKtMt6*XB7u+e6`1+jq~vP~bOQWUAR$i9T8}_O3KkW{khV*mf!?Y=BsW<5SmUvCEjy;c9VUmOT^#B7u(dEDgt%26!R=IupQMm8U&2v6yI*f|G{~al(aT4_okbt9KdCsMrW8iXXgae-4o{7y*UKf^XvK96=R*CfC29Rvb(w>r%PCMzznoxp+iH?gZomhKv~_v7>?2I6^pkx}?)P#+RU>~*a+1wfCWHjq(=)_|Lr}gixpBa+7EjwOwwqpZv!~wzZUZ0K_sNO#!h6pazAZZ;*RH?h6)LoUja?YBG)OD5?4Pf_Z#K`v(UY;asH2Q(7Epxo)!`zLa6k@+EL!;-C<@>HS&VCNZx0h>3&&zIM!i>C!Aw~ypHxE-g9M3?+%$h+H&xd`#xY&ry&^$d1xUQUz)dtu(EvXgziLxK1Di=%d;_}Hsoc7qe`G7qPit0*Z{0m6bzba(TjzJ3O36ahGId?9?Go`1L*uJ{?l`0whE1NUJ8(lb!i>iN9ZT&L*AT(L7Kzt<&EhB%)&n-ImR2BFf3RY41lLfjkZ6;24G22}BBl~brX+k1t&MEibTr)mWm2sLO)svRI%j_wy>;4vxW7mCCyjq`ykm$)K4v(1@$n!bm{m?R63Dj~Q+5TDMxGIyoWF4<K&5kiAW7wYyj2Pc0erA0LFbas^+&;kNGJ^RILd~@2@MBKQ3RE=ae1P*ygTzOpF_vHXpC31fe%Gs_&Ccgk6!3t)pokNr6*XcznfU21_08lpPY}eFm^*J43Jv9z2tAn8z7RbX4__O&TQkn0)l@Ej#k*e@czsjhCuiW+PKMQdo##qeMew_q-=Nc<s!qdPjq1nW}ZVO77}<y4ca@H!&jbXwV5l!YXA7T1c&gU@iWJNoK1=3<KYWrs`Qp)%p&(?1wMR-hK1oynau1{Z_6;XP+^tlbNGsMH#f1Z6k4T>a-|8DQZWBMM<fUZPU;pNCIKQUySd&R+ln7;us{BQnmXy7EHrOt`O(R%PuusLY#j__Q^u7kiZO%7iKxfo924b#z6c%HYkcu;Yd-k=vp>hRbsb3N;PU8Vk-GbFN*$%1oKSY*&DC0vJY)Bd&Xb3>DCBeoM}^TkAy?Uonmlr<=xjd@7g|dLs|;K*z>{~RMHm9|D-T+8%(dRhUw6WbjW~s(hXthL^c9KhxhcRYPS_2Abl@TEZ-OdeHLYxq2TpT$#gC@|a%dz1BY%$MWw2Y29d?elpjzRF^@;PESc@1G%z10!y*7^SCn2%EcS&tl+n{-!P3=uf&VLQs<_eDTvQ5JN^TEAT;U1A_B$A17cAcLL-jEvyhA!SYTT?k)T;zUvwvs&!YEc4Z3Tl7qE`Qcx1YHT7qu1;Jx;+;*YToyQ4XA|gd4tom2X%%yEGs@kmk-Hmgw4z}+(h}Oi-{_JSv+S;RhW8fX^m4idngoZrVWmCaVlQ;@fy5v{lLA=&Vm3)&o})*tYUteyL!S6u78}&{lmD~Lk1|1Q~!80sQW%<!uzGLR=pGNGXv)6n}#l9LK;L(XV}R$#7SF1|JwnjkFJj7^{c|xYz-+IEC{L$JZC!Rih4p;tq)#KAkyyMuvWVdi4xV_MM%@vpbz3GVr~;w@3CW1ii`zSs2#7i8x8Ca<*ICX+_C)7S=NECK7w1Ul4*^M+nhASq}2oa7+Z}EpyKxVRtwC5xSdyDGmol2H6n#;zQ2#xz?t`U@C=r$n9qTP0O(1ydQhGkP|@pZxox~jbIy9pJJvbYIEkf)QR$<xKrF!w3H~b=ZW}2%pC<yCuE3^U?=U^Xz5<}-0)MK1d&`408vsVO7k`C)$LL}n6Q$QD3btKpZ~xcA#B-s#q4p4VN*xgNDzGE|f%wljfDAFh6v;OemAD_HxXOFonIK?iJSxVz8&p^CjL3xiLTVJ{Et-+7tm(UI*Oub=Wl9d%ma8P?{y5$OU$AyfJWBX{zFMC-IKz|%nVKW(gyjZL3U>PkguBaf(^=w3#r;rwlDuxTnRxHW8l&LIvjP+K!BQ_1Ebqe7Cv5qM%jKIDPn~)^T;?>wbrN+`U)u<d!NwhN>1tG2rY1Z4LR8f(xhll?jIdn0sLC$sQSKT1V>!;@ld8#=cM1arf-(zKHCRqGmn@6TxT#5dM_~xh2oY7CZ`hMutjC&Y&9};4(un$@xTTa9ntY-)JY;noWBd8S7@A(l8c3zO(rj_%L(}_=_5@ap>W^fVtP{Dbj-T2RWZnDP@g(y2=BN(SM<Ipf9>ieuSE~IDlU-x<f%8=WJ}iWMcv!=x9k6kqX^F9{v^olPBcT8b9pH}@*w9)Y5^8Dw=tB4dz7SD=xh06$3+{zIw2XdlcDM_}{ZyqAU1VH+M|PUI!Ax56^0j1q1+XzqWWVE^@?xKU?oQ;i4dtRcsuZ|Rlu*^a$si}sq-=kd2hc`oAD1whuI}3pIuOMVdK$=Zo>daqQ!Y1o3>qknK7zS}iHODRNIBiLO6*N;sSCRaF|32(7uW9~T=swV$8%brJDfewY_@vS)p}zc`by9__Eo~<>8(-4O4s#WQxtasd@bab>vNh%!_l^It>V@qQ$C5MXsHuM!=g|?JX$!zA2I904-au>@EPSkFX0SGMqg9&{+6oaI#KQ^LJJ2W<Y0jfOEZ<R|HfP{{9W|v)-dlZ?N$0s0f6L4<k+x$0z~Lo4@K&qe>xExy^=NfniZL9Exh&TOGVqoFMMvyGmZiBQ8lyj>>5Pn_vIgmzfY5%(r$WC<RK!YRiQlnrJf2iReiOg*U8@iinIV^1I|ZcL2#Wea6I<a3>-=eYd4%A+H=adX6r;lQ1o<5EJiyXJWJ8xZQfDM&2M;{krf|&A#!bLO)5kr3s_mX`l2Kj*d_G|iQHhrAi6F)kbPL(igW71h44w%>RyUVgfCkkgwcYHj`Ws8yIyRrYt8h9;X}lXAHAl4>wF)G${~US`=q2c4h??#1OvEqy?Im`jLv9nVSwA{3O2OHxJEB~6@8B(0?S*YfJ#sN$CWg#w7e9ra7)|hsWn*4L~p)|J!?t^I%(A;nneHVM#f-KVHqL)N(F+-$C_>B`Z*Z9DSkjQQ1H69Mr|t(`lNu+;s@-=BpVLle43H4qFrtkVHbsg%c?h3Ct*ifnuZ}>={jJ^G$>UE6Kh0;LofQ%sW87?F%9eH@L)Sg36urTKXJ6h3;QC%Zv=koFB-R`)n30I=J|zGpM|d{{t))IGkxD~ggSM$LBCrWWl5GE=l#3+ZD>95EqCn0tDCFw`H{Dv7i!I1QRmUvodWTCnDw`i)n4uh&gu1Pe_Iq<-j%lGMC01o<qfTg_Kv-VR$OU|&kzmJNxX}5M-}357o*KEvDGu<yLngLb&480Xhd9t*;hXXJZE=8pT<^{bP~eb##hVn__2fxkxa_bR2!keGJ97_Sp|PD{AwnKsuXnKBGF<QT+qJ(!m;T4vqDwH5FPISgio~e0%9c~`g~%PU%Or5e7Y<CbS?{xX32b_>5DRluiJ~T?XRBkhOmxJ>IiR2n36AM3hBM?)l|U>(C%(n7&<?Heb{l<74Ny*mDSHeiPDplwGLGgK|@QF_8_aSls(B+l-w(OzJ^DjSl91>1d(;y+^6#-T#i$)*N!pqm~YXvQnb<M3cs$@i0=68g7)@dM#6<&%D>FEK8IRC2uE!QD0KxuDksPjzy>dRGzH-&8<cb16{g}s!j$|g+jrNw6rQ#?NrE2dpoN)jn}yF{+fr6Hlh?YtJ|9)Wh9$~_=UEk;m~e0?fdL7Bjt8AOV*t(9lOgW=Zlho=@~Qmeie^tbJlSaAQNQ=IMk9yta8`+PV@(TbuH2Tku$9O{i0tZfCPYSLr}SH!<tJ$l-|)gAEl~WY<2PXV;yLpNWjt464i+K%yBE=7-ZHnaw;-GzwrMn)qGL+>sLBL|4{%?xUT!9@wW@7QybM}K>u7tr!gHLSuo?+v^cXU*l3^hTDp4NL&h<d)qYbpS*eI3<LURMZo?&3tT|Bo2?hn1N>&TI@aOH_x0(>OtwCV(J6vr(LTOaguglVPg<CZo$KJ$GxG=!4xv}3!!cI<!~37bwX$V`9VD!pQ7yCA*}Hgs-opbtn0+tiop^Elhj#Wu%Tv!4eqg>=P~C+<z;|MY2Hle{>6B9yx72msW_-pS2By<>YHdoCQ+<N`yJp{etHQ@3kkmR|lE_l?2SZv<HXM8h6n>Rv{2N--Rvz7T5b+BeSchn?<_u9t*kGu(`YOH{ITHo&uKlY)+*2)^LPy`k`=+qXPe`g-$|{H_Yj;9W3+$t$&u1Fu0cw<)85&!BzqM%x=7JZt%z&|o2JY^ufeDvx2pWdWfLge?j_xm!aS&8V~F+YkDjOY%H6H{@%mKrr74{X*8VS>20Nq1TvogtD*+&~$z0h2CgAASOu7BkC2bMr2CVlG1Hv`XsxGg9#d#IOWCuB&dQ9a!4LRVGG1#<VrW0^g&3?R%>}Vb6L9*Vnw?H<~*pSmdv$(*9#c^4Zo~UsukIs6WZ%rDA#Q(Gv+p0@?rv*cCwWhT)PrZ>9hX_fB6)YvLvx~Y)z251WCk7`Q23^y9E~JH9qfGm_Q$zyk)kE!oNok@759A;*O+{5sycAbfDNu+^=i>v;nOs=x4w}z{l)#Z2UrSw*nFq^f)};XH?ix#O;FLCyi6iN86(e4nO-P@TjFXoelT>euHEiE%XN#0}BR@gewqe4o?d~0BVpi^6BoyIjiGcaaycmFP2<5C-GuX8>-pnGK~$jb4@47+V3777|8*itfVv-brj_1wU#C_7@9yZus|fwhNUeks&weRk4oR1wC{I(9V6%e_vbLdyaj@t*?d|Be~xsiVKb4kV}*3oKg|fb!e=}|=NH;fV)-BVVp0QM#pwxN*rAvPvulg0+Md$R&r8L7gW_7NC4sF80L5X?N!pER*hs-pc1_%0aRQni5L@T5C)|a;wA>ymYqh3S-mnws;Uv(BhCTSibIpV>rG1lpa;Ed$Fb<x04>+w(mT+N;o{bNYYB?~<w5iTHnS335;0NDwcv}JjCcctf*u{i!+B+n44~7q3-LJ0gSN~Q2WqwMdIlQ4uKVwZWZ^kYb58)AgwW7Ac?ZD(zCT*#B71`Ej`3CS_Teb+A+Rc%F%6CP&f&AW`6*5#=EuK8Md%dXevcZ)sU2N@4Z6*p*JKwz<#<BDJLv|KP<?r2sKdzJp7ccOzau^Gk7<8I+$bC@8bvw$M@T{UY|GAa2wS36Vg?XRe?T<tr<g$ATOm`+e$9ulf*(HYE{4<-uO@XI+#%|<&+l<5@UUu0T{(Rg4OBJ~wO>R-p<vY^avOsHDwrfpI1c7bJz)>p(`A0bpT9}&N9;8I-7q12DU6Hb~(j8f$8$Y1%;=68HbQG-j0&@QjmVi?b4|aA+fHTkBJrwsuNu#qj0&PsDy<vFZQ}6ESeO3o9qeH}bQ;|5xFnai-(n8sWgIpY%NyXIr-eKs*>eZ6}Yt{gW>o1mF{X}o{?%{bYcInDpZ5TLdwzYuikc0;eqAjcmDvJw|3L#eLaUJD@(&Sipf4|;rE6hL!$Pt)mAys|^J}93$vTit0__=NMjW)ge_y$<Z&``iZqYw%{$5c!26_~llmV{a#Rtv#YZz?57xZ2rGr}0xhag%?mX->bve&5Le>F8*IP6JX%LXdXo)xXYYa2HRcOD(Iub{H+Eo*GA4JSV-u!w%khe$yt3y3QyEt~?HUr?@mgo6BU43e@GOfeJg~G%=REuGm+L>4mb27hKeACtr13y(EqjC&NE&t=t=Q>JbY-nx8k_JC|7qWPmQI`<?)Dsi@_VC{P_WXghg&ko+`ltaga(;emn*`J~jhwEO@vxa|GCOk`{W!HQu=y3Y6#Gl7da7mta33Tfhq+ubS9kr0ZBN4ZeLY9rBTW35^6x$mkyFHl4dYIkTxJao@I3TyT3$U(I};3cA%ruMof$|i|*)rp(L_%C;q%{r`O3hsl3T?zgNTX#DVi@qIcE*4WXsZVO%>*GN}2r-dGFL=d6z<A!3e6BJvsJfec*)r9L1=^qRKtaKB7q`>z*~b<<`fh;rU2Ob|KrS*?H2JRp>EZJYN#oj{0g85!_awu}v=dn4u6jWtr|yxMR-6g2ZQwA1&;?Dh`p7T~-1~?zQ!oK^+Q)>Xm-c3U<RL|0?THmG2%GljFj@DMK>))=c^B@bzn0h$u-~VWLjWK4aMWYE8QH%fujY_dIu`qA@h?^iV(l;M-B}8!3opvKy1qV+A126lBW{-r+X(HPnEgMcb-^ITfa<nr%GD;@2*ntCWfW)VgAqco_1?-avn#L>{rmAo?sh%dmgba-XKMcD+r5EM<%U8Q{oEG#^zZlI$m4jqFtanei`r}by4<RDZ#fD@K!_KX8g95{*>1}sTegqCwrsmxFm~c*_mEs<ww7!>`SWeGzge;oC8C&&8D_SNwW6le#r2tO`uP@d<9LL$%yzaUpPp23GG(^gWk6-GX8S6A8rg>mZ+_rT-`mg1bQ9+fZI9V2{B*(Uek|EkaM>+P=4Upd76c(7GG~zbKJ<kh=K>cg=ils&mm6|eU`wEBax(v!9Ch*fgfKqtNUlBlNn=fUcbWKthhVnT<Jb@8^*EifPx+XmNwa5mQ5luT4kp{Qp;hkb`fr)g*=L&-GON={S7@-K*}qtaN2=y!9#0>Tv=b5jok&axTZ_4TsZ?OZj#+mq3QBeG;-k=vpEXW<mRne4+X_kjEbIy{O+fUNOfC~kLsLqYNrcFbDvi6sZJNf(#c30|7j}k6*n~8lO^om^I4PQcz{`tXD1#ggb~Gtg`h!{50W?0l+1PUw=&dC15Xe+rqD&Sce0f+ajhsNa=IL6FYV&-a>C=kYJ4;pkhSzumtUyw>wjeLtmM+Xb=N6@s&6R>b%!o5b0UmG-OlD1RuZU&gSvvm+>JzVmab2;VFm2O1X#Ns3u(VrDhDRZXj_GL#M+x%6evn%>__O0yH2H}gE0r+OWffx62E;t-*3CDjEL`mFf_wX`DJGY!laPZzC9B>B6a=&dCM!*>5csedP^`Z`f~8nw?oD#dH`ah5Xu0k_5dyW6Qcz11GAm*%DomMF7Q)xGqr$FczrvMa$2Ol%NQMEjWV)Fu{~6eSEluK3z!fGri-qj)j1M<nv#V6nxP4EuEW#8U5(<~O`V>wD9ASJdU6Tpw(zW9>qslEN{v-mM-r{Lx46Thq!<jPJ%&9H-o2|rM5Cvu$fIgfruj-_<rM0uG_2)uZcF3IALH;D-4oI}I#mS0=l*CyH<+(9YCxoa53R7%GuUL0}_h2l`5vZGUdT5sLj%7twvbNv@Q&&u23m3tHQrp%%jqVGvEEgLc^<%W+L?q7K6HZZ!MM*f<4PiPLwZbcb3{xYUaT`RliheXV*IJ8~F*3Ara;@9nN8oC+1#~qyURW)?-5ekCz?AUw9}v7-ApAcgz)~mYt(+2wrY#u!5NbYL>d6L0b9^4H@31ICx6WSUovO;26}^vU0*gv)8drpSN&rcm^c(z&wSl>_iT%^4!tdzNtmxLSUxI*}y{ZUkq}VovDoABJP-Xa%k;5t(P`gg=E&8ubr7uu=fA#PHnFnawdqIZQxnt+O>7CGwJni=9Y75siVQfE4;VA)p2~eyMBM#691k0wPx48IuI&1>zSwWoZ>ULT66GDZ{sd7aG1Vkf6Derf#vCv|9{zHiEf6$IU^qE%^C-H0xw#g0)Ffw%@o!|&D%oGS#XbPwq+6XfXQAZezNL>2yL?RE^;DQd0wYnhaW3xSfsxx03X}bjjS|s0K=`tEOW9}v`l*%|^z<e$l!$Wv9^63D7CIJi^<<F+f6O(~`X1yvh!!x^Dx~SkXb+!$pcB*I%iPav^&nq+9g|uDd8c*7!rEfy<4n_t#Nblty`4nUwZlxGG$n56&^tT^8xZQIG;OzQ>?eYSmDHFGsyv-B0jb5&oy>je7L80?N>=$*yuRKOKMS5ZN!sK+y8285cS;ybL3SZ4IOy<jV3!y!|74bBT%x}`D8p5q_u=FQy)9u!?YARQZR&sYBg?sw0-wKl!<8R2N|NM%_&hFCs8>le$A3^k<=DK$LRl(RUy&Z%E=;PB%B}-KPH_72`PzYAG^UvFAj5k519xdlxPYoVtTepF0Ap5`AtWdu?yYAN;7{}RDDrU#<5)9>T{a*1_-5F;$97Z-Omt8qbIxh6yA5;aDka5il2}VU6K0{EAfSU%J>H#;V4Q%L!r$7*3Yh(2MAA$#Cc}il0yld^QgV?gQF%&@V$SN=i*8D&&x`F|>kOosupVkf{|IPG*w(NGem^i9c1e$icjjYRxhA%`Yas(QjZ3^5Yb$K8*HId9*`9DWXVGr+~!v$ZVjY+5QFlH5}u<U=8yyXzN3~Wg=Jj7kJG9JvvlQKl%9A?Jxx@DF^v*BWyVME$QGc$jfji3r5<N@}coG~?d$gEBqs8`qfJaV`XWfq_(6|G@v_S40+A}nF(nP_|ut&*A1jbob*AA7f_zi-P73RGgcPh{%Lbtj=V?q>PU#T59$9n@b`E>XrCoXhY2pi3Q()>T+FZ^{(VBwWm-+*OG0;@ofW0dYXHn_=$jMx0^deDSmE&v^lhG!|)o<45TefAq50kQ1yZkB=4n#j@@~FwEoI7WqLce_;)?Kk|J9Y6?M=7`Z@scDAM+zWuVCVd$_CiQvs5e!MK24)`CQn>WJz2{GP6TgY&gf7j~~-bX^^GAq5HTWB6C0<?O7?nf_={}1J3=>e3F8y`yR6mUtKtY&X7%ap35hT6OKvQa5sAdGo{e(j}XUpJ1iJM%>3qQAICg3WpyKM|GNbwA~S%f}(#k~Y}dnpxix&MqtE^N~;&N4T01Y7s)8f+)KlW2YcaoVrok#YjURqwXadCh_kvU5($6R^}zB4uA{1Le~_Cl$sV+;nZR6Uc5?TAMA|sBHTDHBJVyqD5-WV+VjITdQ>qV0M7L+`|O%}dC<VfI>L-Jt>dIP>>G<4-y?F(z#muRUgGc>kG-{dMYU;NeO=|n%@|i{wrog3WCg##>N@{W|80!%3V=M=+~c(&^_8o7AwHiqa)3@V?wOi?a(yGUz%O@5q<bR9hh}7oWCyCwHJ*ecxkJUNu{9c_)SkN^1skW2*g-07I-6#ggTtiG4nd}l((O(lP%)v$1Sghs0tYPeioFaJhpdYSrV^ZxLI@{JFbfTQ0LD+Q@T+(63!w}ttNY)~OY~CgkntEDVE&?9CT09Stf0s;_N*-{vb9@m(+f;2>EF7Wzf@sm7>bT@a(b$Ji-^iKT^yrNU+&Bd=7xBHIWmJ$6iEooBq$Dp$C}tp)AZBL>`lVwquP6=bXCk}3<|h`P`E0k+4R{p`?Tj@yQlpA^n{Lf@y2e6k!m})L1*z<sySyoe@ey-jCVDRDaTcaZ!xx%k?sp^@sQ#ri2_rE5f2QP+P7y^>b2hC_x65ke~zuo>YeS>)2q&|`@@m-?&jwKKb#B%#u+0imKEEA+xLu9)Eqr!Q0<ihNV<WE1PA)+IE~A``?NgSccsR#4EtL#t=+IR^tOM;vm}io(};?qr@CTPg_Ln+nEcbIQ`E`bl!tO(BjQcD`oj@uYL;neX?N#1bNtL*<>Cr!32n2V#JexeNHmSm&bJ#>TQ%mo{aN)A!88{I`oDrE&CDr<<lxgWuKwj^DwL}&NzK*x!_8H1BgeI!(<hAyE5cwH8iZdqm`)bI*HmX8<Q|U3muU~oY6Hyxi6?M3mxRgF?I|3oGjY^}g;bp1Zj#~p6V&lvLHRf(tT3SG6Nnr8(3^fT2(+{lsz^9Pc6OvhX5cZOLhg%4t7|0_INDeyS`l!s2FU!j{1HeLf^lR7?mUE`{f+o&v;!Xz#vu?B{sTbq0|-&>2qQV%B!zC)!%^9B<h=j%1zqML&A|IiBd3|5s8$OpwA65~4Eh535#K6`gX~W2aTWZ99{s9=2OacWgBXi=WA?7SwgBrwC6;TCRxY@WKY|yg`-vdib=yAA!z>X(`FDW|puy$)T%-vZn(=~JT_|bOve~MBs%Q^3+>#|I#CO}v1OF!kPF9&WJ3Ue6xp%UTm8%&3I-LgG68C)H69oa@<E7?&_Rb@#S0j0ZB~Dx90d!;b&Z`7P$%MbvYiE8z%5ir0u9@}6ZQCdY`iFh*X5=0ZG)nD}S}msfTH*-1yQpM`6F@P9V8zX8yEBziJ$g8c1<AdU0mdEi+$86s$eDf6s`{v$dkG#k4mnyx0LQg9tPeWIE0`1GQt)*<p3Slpf^Rm3{beZ=Ja9A`w6{e5j9qGCLUz1ue^g-gjInZ%()$Lyioud<(z(TJ^<3R7A%A}FVCJkP5o58F5eS1=)8Q3VQ(xUWVSBfVMAl0KF<$&ht}7>e!*a?Mbqp+CUf{GB&c&t|O&d2-A19o6WCDfSatFa_>W~2<2E?x$|2gdl#FkNku7XG^MD#>uDM1Fs6*My>`7qLj0SW_?q4`(DgY;h`S$gxc9Y#G{;uoyU)*J35y5&S5^#{fW>TZj)(HTic$3B+qlH&kpu|N5Oh*Lp?4+4PZR?;7x4Nj52o(d*S=U{ByZfT3iY<W4V*iQN(`e!krV_6NwNDTt5QheK!vVrzoAE8u7-ZK@{!c#yChBJj8XGnx*bV*+N&$t4EO3$P5;V_ZrXbn_0xzj#XayN4WCi|i2xg9s}e4BLN>Hv&{R-sBD?PrrI{t)?;LuGL&E-J8$mS&0q@v_J_f!?$ASzcPNjs_RY)zegehtS^{9G=-1OD%!<>dWTb^*2T_UncnNoCb4^WD6prJDG0!3-hWijNP9E%Es$FODBxzhSs+boxLtTKblL6UqtUAiMYSA1HBHZ65NKA&LR1@M%N($hma6zB+0t^PSfF`c8F9=6c#yEd4yZM8Kj|lt8x2^(wN%HS4-8|%5>r3fwc2YO3o_Tg{;z8;qF&NbdnT<*dcqTLeTK|^%;}7;NI(fKib$DqNCM$c{?Z)xPna_nFk(GP2{~x7!z9*AW`yc@z-LR9dFI_CO)@&swSor@2#Monwc%Mk(zqo2<0HEcl4Ql8T)5=<SeswLzZChnb5}BXN)~wG&W=D;H|%I(!X(8G^BCWT3zSXpARy7)EXv$Gr5rPq<q{)+n5|;3rj(~f?$N&X2P){f~7Kg!SPhZ_0{@m@(WX!2hJxEDarKb<R_*aQh|MhS?IJLcoLHVutOi)6XnPyEhbAyFbdfNFBN(eWJrIN)fO5V>Hm4CwMpH))=H!0WI;$8$Rq)sm>m(COrc1>n~~a3=7DM=5(t@67i4yPa|Z^1ZpUh|Fjn1HZ=_;x&3pE5nkQ{KwUNjCSXS|*pqXUOT`H+cDGxvo4;c@iKgK0IBoN)b22~KQv788~(md}n4F3gw?2gB@pBfA7aOs8yMJYZ|KH4_JkMLYGOC3^#`=Cis^h+&X{Ez#bJ9`zDJ0J_Z`y?z@1_>IbIQP6Ht3@j-2gzES568e=7ps>*JNHqlJPPZ=lJbBb?YjXD1=_trH-Q%FU~@p0ttw(00b)e#<AzoLiyfOnicw4P)IPLE4h=OkT#VZ#Q9ZIQe?v3zpx32U3YXX-8H2?MG!xCC*GujtO++u(>1TRjw%BV9S?r+Wc727IBuE-!RN@R_Ge^HFac=QjJ&tC;BExta_3z)cF&nTLYq@AvP9QZ|4rQUwN}dnC&H3<LBds7t^;Cs@$9X~(9ycoadaCXPrVR;W)>J;WK`z6$;K~TIYIzWDtaNK%!^mM%5)Cx~ltoG0I;fSDoQG~NoC{z)t)?YT-<osZ^0?X!IpNmmF6eqP#GlL6d*|gE&@loOvmS~e8w~m=MM9LPpbt_wBRWdyABAbBNwrG=(?bjTAQ<<38a(-`dvdQ-68@mG3K&YR-Ot0a5JC1^hH+6^o|#Eibx{ysqQC;#s&vMf$cOTh<h0}jmpDBlDGUM(0IW%O?A)_H3RaAdb8saLj{m_<Go55NDn%r?O~xB|?1Sd>v+tndcZ%;*#6_^{&v-5!s=8}kQ#tDQ4^jZ54=I<tYC@AdtM*;23*{+-d|L*t1PPjE&SG4~OpHOJ8{?q?4prbVXL6@frC>K!JGhjO4{Vl03Sk1^V~6@`xroMUZUVIi0XG9SXLx`a0dIz*aCX)ZEIU{rM5_0IwIKFrOAT#~W`%MUh}<@|p{k;0B$}xl;TUe}52#la_v1s*qv`qg3LnnmGl8)aSusb_X6+<H`2vEpErJunc0`3Yg?q{)j<d@s8lruDF*?$7v$G|Ej~>>g2Ws&%_iSwhO(xAkfD3^w>3IXP)X9!>sv>lj(L6RmjVONgFx><Kb$tvJ=9!_X;b}&jZe!;|leQHBJh%SSrq~J#5v?}J+u2d7O8(5xT=NpOt)_PhlzY;;G3@N;Ha_w?oDNAd<x4+oo_dc)SauzTY1JxOu9Y2t4l#zK7aNBT93t<O;uahjbV*fQJo-T6^syKV(P<5354jsSARiI-FpGlnJG0gWdW;Co9?_6LAG#WsUwva-8-3XM5p$SmxrnYTzHk6r@}7$-Y&d?a2(PIYa$vD{z(ku;k&DOz!(J6{sW2R0-n?(g3k7jm2OwW!*ukM&-Dsch0H=CsDQ*z8(CY|YpYwF(>=q}4Z%8IGYBj!EXaj^2ghe4#&_+K|1LedYe%4>6ge&f|3WS~WBrZy;u<ff(dANkQYloVEX<cuv0xq<N%!#B8ZN_`LaIF?N-XJ?L?r948^CV8ml6^N;N8r{w?z)6II$|~+tUV$v)R{%OgdKosxK3EyglUu=UeKme&H4+BE8S>O?6j?%s-hPiQcj|MRb4d&<OhLdC$cgjQm8cn*y}1?F380wuKE)JU2j!!&4U-61nCLP<-uMz*aI&Q1vXL>$ujv<>Gwh@pl1$KUA+l&pxS$CT036@)V1-d3bG*;3R#SyG~aV!y+@d@mY;kmYa(+BEOS*-i*K$%+9Y(>k{9U$n+EwXY6O0XyPzd9WG(@W`j4Suje?G>2A0K;qlIY0lW_o&@!=IV%MRfz6p)4DBXA!&BXXvQ%K$1gR~)%2)l<pK*Z?XYfDY(_{S*EA)N5BJ!-Twt18*#A^Zx5HEsN=qt11derq5x-g6M#%;%M!CL=!>YhM*KAN-0W0de{(VCK7Qd@I<XL;8bMxps-kt&i7hC)+DYDLWRP(8q>uHMEF>!a=d`gK<t(#mID<p^P`fMRGWyM>2^WAj_$wADX}y<A9Z_Y$B3yY8(Je)+$QZI6s3wnY!TTl3o7*Aw2WHMBwcNGhd>V_np(kboIqa(M;YMG+a4uF<#$ZTnku8naGJGlG6dyRb}8<E??OTi-hs=S#M_fpq^1>QWAdp;s<)r$viZ6p2to*HODUU3ssO(8Pq=zmXs0K>9%SVENIzP!l(K6`9HknuyL2GwmTn_hP3K6ZY26i)k)O^`A*45mp=(zyV<UCO(yygk`czVf#FB%0FA9TP9fYsK%60-mDt9ZjoL3_7MMeUIYVE{mhROr+9!(90M9tl@8;tNDlKoUxSJ~5BI-2y!;ZyDKI)on1x47U!^t{7<Z_f{msAHcw<CZyE8MKfg+E8Q!fhJ9E`M|xVlvm~uy_2s2AK|C{B{HJabpRGoZZ;d!_;xyB;P%qGFHpDIBxnubxMJKycyyD}q(W5A73!Zlq=zyc-MnC`g+Fi_5CtryXKq3k4>Wa8nTv;&@|UBDV3g-7+0822oU|J9B5vl*OzY47spt(xCW8m6HK$ZW3c*S^3I~YuT(yWmuicufhJ!4NC^7o=@nr%?S3XLbw~~hIpa+nr!)QopLC+Dy_P)g}lU2Vwsq5^L4VOzR(x!1g3D!ucvsnso(u8=yX&yjPa#GskJpjLwlO}-3E+WB~a)7=WWYZj=mSK9MlX7d=D=I=BJz*YcBxl877kC5OU|d{JYWVn|CWbFP-))8wh0JAQm3$TsIu<9vv&}_1+MH&X0YU?Wivc2dT0nULf>kX*{BSN!9(@)}%dAIl5C?}}AAaBlVw6%9ArG-$(PyyjK-~<k04;0bhrkt}cT8w77Ti3M<xQfa6rSK<gI1E7#PP)wA7pLO`(G;V#vu0)SE6n67Gr}d6|yY?fAIc%`2`YFbVu4abF&Se0=wQHA}?Nj(zlsU@YOm{f1yh7u8zhw*wLUb5qaTy+7xJd72&?ESm7sNADIqQ+T7CJ0Jlbq9*81&b#8HcGzkpLYCrF&%7H9PQ=#d*RH5!i3i}tbrU{vAud*9Su!cpdY(bOH&Rlt`z>t><P?i{#f)|uMzk!I8%)*<o&80eqx8IG(m9jhf>M-0k-!V9Pb^W4Fv#vMZlzV5Us3sD0k)&$2p;1Fu6XYC2ujM;^X4F%8gwVgPU2j+w+ADil8+E6#E<~}Kh(7`lP~41yDf!q-3me3OcIz!Hg;rp2<JZ!)UD}4DV#Qf9-2i+D1c$AEXaH`W<XoWj3ViK|l`g$d#c`^im}r^YQDs!!#+9{(LD4HlwNsweRv^C#k*g|aaiQ&}(OO1GifslUP67iVivHHNG9J3`jiK?`StU0?W5FAmh~5D*3g7N}bo6J4#k;Tr2fti|+<&Q0*1C%CmhW1*g|4Ji29*C`tho$lXWY;c^CO(B_?RmN?_ziC+^eRvP7kQwmpYq<)hKM0n`D>xWKubnWpob87s`1(vp3tX^BWp{x5uO^-2Dy@bCbfwPP!sGg=BBl47Cq_A)RHIB4O~+Z+mwGKp%Li^$yv(nu;}7xiwy^8zvURNJG>Dd6(Dz%)Y<!kRJ`O?l=IfixrpFJEUq7Eyb+?C*(O(jdPo5Qti=WS^nblQk+LM4g7sRFVv}}Q*LMZrslrqMQO`YR|+uT)PhB|5T=6_TMA7ju%u;(cxc^Gk<3DOq{(S?x8%kPuepo)>FP0k^%`QX;skmM*xh-=VusXcX~h&wE)@CDesRA>lDJ~{uhUhl8I?FBfII=Q$E<U+@MH8Ge##y^9>f|@h%SpcgaU&B;tU8<ZD>}zSTabgX{K;!X9YUIz<xOlD}7zv{K}a^ms1xdv#BKl^?f^l4)s$<=bwD6W|o%2^>9YIo|hP#Aw3CIV^3FTe`&(}$G(lKBG2%~0N5;ssLU)aVg=1;Sq+e8wK*H$%+j(EY303b2c2JIF5&N@^jPA2f<34$XAEdL&~bRrb61m8Incf*l#(qvFA}YD`g%WwQQKOQrSBqTyN%4$CCkHRwNXn#O4Q2y5v*0=N$rnbYQo8#%{>@p&mQU5f_<HeHAIVN*}HexPQ<)cBJ!@f8N)?vFvUS!NTiUj`S$A<Lnvqg5RdJE$0=k-P|r%Ojp%R^JNvXiqMaPHDD_sBW?4PMF6vMCl5ia=Q_$WLo)p73RUkyN)Q5Hv8U>5@Q?2_Hh#C&Ayixh%vb2ZfRL_z5)RvU0Cf2H-N&<2%m(G=HRRpG$+(sJG#D1WDcF2?)3p*DHx8yi`+XIaXW*$z7p3}ho_Kt9sfk$IZ>%cs7<Gl>p*ytj~I1I|w#P$Q&T4J3~a{f|iF^h8FwUb-3C_zSheQYV))^I--z6nwR^JOXtx%G;3zK;@fLmtic7MX+(#=+cI8Dg|(##S0Pwa<QKzJ>uJD@}rt(Ipjw{v5+{M_^eqVal|7D*Ryif?PiG*g*T<`4~it3`AY=v$A0vKbewxAl=|Jf2A2PX=B^;l!G>?a&4YENk1*+<Aw+*Zi?s<6LG`Iln=98S+k$<CNTEprm)FnCkB?DSS>rkjBnjc)KxP1YiX=AA8jV|kc0(f{fFN|qKmM}sJ`dQxVyfU<hxPkp7-5+Jri5cy)Ag&PTj@(&d{a!{I2OVt5>guvj<G;@>(R1J-oa%9o?OCBA$vM<7VB>*D?mC^$bS}P=Gf8fSL!tvGS&(LAQAKW6iUf+;9~RwtZUocA&=q009`_?fhH};85UIB_(m`a0tHv627fYc3_P_)GLnFue?_cMojx}w;3*!9dFObW*phS^T40XD!LrZC8MM)zz50|0WLXo3bbQxgUe&yM$kS1b{!r6BA!J_$oj3|T}Aa{QS1;`)$Fd|#9$W`^2{BR*|@Jx$jPA20GCR{W!*1hmdzzvDqF+POHo7mM%dBf0@4!YYb3x0J{@QK)~t}K$N@o#AVTXP!_PcM3Shc(^Zm08C`}?c6#aS;!>bWqZIF|>LJA-~RNHFmzrp-<?`wEA($)MRxO*xHjbI3NTSs%XYZu(w4fB+(HaN6GUWMzwh5T|lijp#mu>l7RP=V2w`U^^#dsFAZ^W05M8pWDh(i}=-Co7gK3biP>$xO*9u|Dkn9St>swx9;^WG7j#YNfHxk)2-u8+n|nsZp)z$$#wqLc>3~asfqwun=w<d@{d*F?}8V4sI@&O+}5lUdkPCUy<waHzp3XoD^Xns(F}}`0|GspQK^1z<|h}fse-I6S(6(<Z(R->J=qE-nXF~ei6H1>+L)XQY^9YB}%Ms4|LV4_Jfk)yUWI^VO9-4VDFqPVu|>H6{%<Y3`3)$hFp0Mio1=Tzytprwm*dCD&TQfkWFY1h;%tc5lfkyFjunbR?6z=%Vp>$zXKQ%q)B$LqsW#S#c)f52zwU*;I!Hwgg#zJw4vvO$OwRxY2Zqjpt>Lg(ZmJ>qXU^0fk6UI;PSvSb*7E2nK>s!qL{g(03CP7-g(`4m6lk(FA}Y-Vt0;oNO8LRYY!+9-6XlIVNVX9RWNx!Ru~1D=e_5y*20*`b#mk#upjVIoWd7_U-bR`g?x-pT($%2P#}>l5h5zAs9S;`Dr?amL)REa)mFy|ef?gHGAM{)MdyGL$Gk`&<QOnz7T(k@_%^lh4^74;4#i25;M^u5w)Sla+hiMLxE`8n9he6Ja$_WV**wXm8IT1r8CGQuwWY+M7E^1)3Nh`W(*xW#)e8>t^@3M>+(nde*@zJDpKq&)ZnTk3M+tTnp_-}+!lLbnAwnbsabvr3>{LCWAVKF{w@i+ZrVAS?Y0tpVHfY@Gz%}REbLdNuNv&vQW+&)kQ024g#<O}wT7&RD>uy&7HIM--P+Z%8v~R#2)@8SmjAHyOtiHPe!u{MElp2+B?;q?_wFeY072v*Sb6%IR%6mu4@okd>Icx`wLnuz8!#H<{-@wFHT78?8s)bPN<N=Yb6x)kJPo>7aA>ALg(R2{&J&#|E6W7O86lNTK<oJ#mxc)Akj)M#$n|bacneUSY--A)BQB|4&T;o;tJgFw>Oa7EByKvr1;Lh3i2VI2;THs*(yj_VTD`BIMqGymCM*whzD7NnP(6DUTv0aNL2*F+HN;3rxuO)a7ttnol7?{f&S6mE?B@Sh!H8ch{$B1uq{5VxcJ?>7Lx1X1_v1pA)ew`Uj)>7jpHJ5OPU*)b>v|V15b)&oa!YIo$yOQ~l1=y@gr6tXvGKVtpSz%FCV}NP20_5*uV5}Vrd^6ek_XS@52d%@@k_DM$8ZwkD0)w0#kT~TimZUr_RQs-u5x8F#_&M(gsKeEzgVmIiIcPLRJMUO@eqTrZ4*+7oTdFcFNLKwDjfd<;QE8ghsBIwKV0rM~m1?MGG-<*GKgwI`){{1PkzNOTGEastVI5b}rWg9^%k*NVv$cL%1gB~xD1Bv4k98WyX$luWPHMucL|UaF_V{?5{>8YaWRwM5u!G>|0pncId|<Y}jAEO-eH120uyfzm?;-RMhvOy&LXJ59*8rM5%tT$*-%WS5fkbXvr)*YrmVqGaHG7ASXQbu<RgmJThql$80yM7pfeC(3zTrX82q@e+<7glJaagqL#6!EBuJn%I@dO@%mfT6HvUTfB*sW=w_3jXgTMpi<ZR=_5?nLg-cxiC>oyvRZ|IjcS=mpW6QqyWtN@fIiqyu+FLbLwWTeNW`vGr2~jklH;acBufy!U2JC0Ktf{Z&wnvKw^=F07vuJbM2>M|a7$S`4bPvvwK9G_K?8dSqr+D?poFH*dlb(IBI%n~_&jKQy|(acW5>rm}u;Dhw~f?lB+`P`7%(W8EYYkDylqXX{VUALk*u_HX@KqepB4IQRKTes8rpE82u7>C?7uF;kkpbYkEISc!p)@ydpUdRxlJb&-BT4Z`}DD8qxP@5j+mL`vkClr6)Wp*`XByAMY$F5s2cfu}r6bBiwwRDufSNY6V$Nx^BKRIgJbI9E+qjH2l3Bcgm?9afA16b3JbfBmIZF6Lvwxf?5bkCsYGdJX>J*Y!!;?b80~ndb@Mf$Yxft%mJMa<71fKL~q8k`h&1m|z{Z9k5DX_>kzalYt1DO2xw>(&xH2$G93TPAU$_l@ieh&YErAoKEHFi(sYxTtn)~Ri%Y`*j0*nl&}F4zF|R%JQ>$Ku%`*nhyxuJY6fNpr7HPzNhgJOKRu&ssb>F_(SjSv&RF3UqDX|El;=3fTE*8ItX`vXE<B2#yThMXfXb1#Y9I*>r)mtzCfgu>*`0~dJ3mRRX}4|7drmq=>C{7z-#qhH+PgPG1_T?(ix4bwC{QP`o#cd;v(k$ixvx%wz#g#PD#Vzs1SNamMAgALA+ZoWQ4fNvn;fL-Nv5|e>|?oy^SNoo&p=Yo34g>P%*6*zYGz&bX9f=`^%T1rZ-WJ>%~YTUY(he84s42~1!dgTdT*)yZsRFG^<4x4s-95Y?%I<{O0ms#n0Q^D^YfjZs5$!o9|`7OoSx3!A{yZy9R`Cs@4VS`diwb)IV-g4yB?m!8OS1P&}AP3QeYIs)1<;kcu0<NlOR1(EXw~eoB65l<gdh(8`8Vpd~QKr5gml+-w6co#W%to2j<<}<e2m@Da&jJZg>)F@@OK!&{i}Afq*R-|0c|U9Q$<!1s8ya>EE><J$sx)xV_r7S#X<RzGZR65ktT2HqcAI{EtBYhPau(`u0X7X3AJif$Lh~RlU?H10;LMkD$A*%<S9};#RmY^a+<BlMuEO-xB}Z<EjiU0bdS-B+&<e0Q>F@JCuOnjJeU%kb~4T=d<w%x>dnO7u4-=mn6eEZ^GuomQUPmw@E=OauGxm?6A5<MD|ZT<h5d}=rS;<dNf;k(4*b;`pvuk^WgdEWSlJozhnR{^D;*CK&v7w6YQ2pi|MkZzO}Z*Ktzw_9sDB&TWwUa>9Q=`Xw0xTiqIooVnS?`YIbK8T$H2&{jWGvYwpc6Ih`zo?lobtO^|z<wq>Gnze7a!iP@QS)h<Dlf6m*C4HgQ8FClazdlh1ArF6)7+*Y&h5$B$UCo54LK_(Wo!LJ;Q%r+5tCY6=kMfZqUjA=alYr!Is#Bca%#YKa&R#o0z^)#Z=M3XAD3H?W}=_<JHc>Y`NuW|tYWlt8|Bw_rNE}rWpdu^Q)E}&QEeqn;~u3wAen0G<h$+nXwm;qavnx^SAqrNQ>sEwZCVVjta`p6x4iJux!F&;I=3CLPho(z^#h@M7@z=Cd90MBmRdr;`mGM%$;Y<t$^;zk46^DCZ7<5=A7$no9lZWYR7<pS`A4ahJMJ7|HdB4pgjWixIj3Fa|H*d*9@ool(?t0<q%HDVd+@=*vx&t^k+N+XJ)`XE2%&oJI<M@Xdf4~T}~56USr)WZLV+ormO$_1n7nhQiAWKDg13sVhd5eL>t+PzInsr#Uc7e+c|^(JEGHQzC<+sb6sKO^cba_M2DhwUgu3ihYOBm^#4mlQxWA-~|EwmP&VL{Ovhl+PqBJD=(3P1DUnB>hWwF4U{|3K7=e4Op@$M0nWRfF;r=Pp@OjSu_485hJmKp}HA7w^+X9;r&zGy!=Y<1x}I{qXagd4YK&~?HwqRXI!lUb+TTPNdzatvB<DK>i1b^UEM{6(0WR!<Fv&#)*#ueTzlA=TLQ~7ZUjl#+nq`BOtv?>|I^Cr#|9jUu;$jSfMR<<!p~p}p*DFK?{fTB(8g1<eC_PbnnY?z(@NtTYw_%nz^Mt%+S3z|5d?kb3~0)<^}oV8n%aOXv>Ea**_$dc0qVH_^MW=xZ0Jd~0h_KDfcLgcKlZaH3Zz+Sak=p!tdzXbBuM~hZPom;Fg1bdXmAl76Y{cBAWl+}*Ayz?+>3=SkI1{IRb<pLabQhaC7ZXyk~jJ1KY*og6mb#=AF(zK0p%>4?|qCV5>W*Vias$>ra*=fC>hKf?L=qax3T^=P5MH#Zq*ME-V{7lP1Z?tvKRq-q}7TH?Bk)FUphB*7;dPLSwZ{TD`h7OfB@v*;h{;*hN4qO+E5e&$8S&vr%VAIjQt{v&~+B#;m=2<W0?<5Xv5OqWcsA!##`hBcGQ;ilh>vK?tvk(KDMDgc*4n$gZom{>MYT{Mah-UQON-DkcFui)vDQ9L$9fC=KR0Chg(=M8!GxrI<BPh+7GMg7j{}tk5f+Yg?<L<9^?g7FXVHKj83dlPHYi*%}DNI#5DUFF9Y#J?>`u9S0E?cI8q(b|84g<Lg54!Do2iEWiUilIL6)T5sk9-*rGUEM<^BV-~Ew<8cxnXc}iael0quS&sip5^jm+bODM~vj_%`u15uD$mh>p|n%*8aT31oFvi<G(Z>oBq2e8f1ExDbbUXb7k2`nC0u8ODH>_3ES_E0cn-AL6`1HX6Lt+ffQ<5Le5f6yF60=m-l4JyYgXg(YX&V7_jLm7MplqffoC^3vFiZY+e5&ROug)(~8P_l$aQG>mmu-8B7%>Y7yZ#|F+E6M?E-@N_9{xs>J$*QdWG%GOxivMXR;B%@@bVN6hcE11vq^1yfN21HOiv3DA*f1vKS{FainPcn#9zco@IU~AC0U&uC6K0%gDnu8Ly${PWQ)ht30aCU79o<j;3Ypvt<HD?BFt8zPa#fONt_}vETqfpy<dw@(@uk;nSn04c=feMHic&VWfbSsp$oCKkHS_kZ<K!95w$ZM)!#okXGZbjegQB9IhV#R<FtI$L=E1Jj+~FpHsGTzJPY>Xme%rAi8M#RY_ehSSD8o|tJru#M%d6#Fi~j;-9zB>3E1yEar>$4Q5Hk|!U(Xhj4PYO+wb_d8yswx{lQc_1G}d5UG2Er<5s}0xz=UGQiD?EGfGumqU+fdg`ov}qLEFh5c|F#_HE}{|;y10Y<>NQnkK$9*w00#XF&0POuqefhU_uF2JgUKDpJfba>V5oB&$X?V(chBM?#kegW-pgx*I6F9r*srr&+iGLctvzvnkl7LSbsM{t$>Mx<e;JoFgL^x))mPv4mAG<_hV~x?Wdrm2rgA9V%TaQ3Fj4OgOL9Hy4r51giO;{|1Hm?F!y<>^$WT&!z%}fO{4eu+5C|%4^M6mU}g5LN@NaaUb|<{HsfJpa7{RaX~@oxT<K>L&(*j+6`=(lU5zC$czrZw>IzXv=fJQS*c!b~n?%+cyHCBY<A|10qV;%v`iJXd`I!Ipx58I3Dm6N*c9T}1hleJ|%EhSjeK{&Pub2G??B)+byMl+pV@&(_=n*|t_h~9lh+}u0)&q?Y7li;Oww&7G=@tCZRXe9r#kAgO;$6Gdq|h_L%<t=qo7%3}jpv?+*Hd~G&}_?)^iLH;Ig3>$!d}?pV}@u9q_$|Tp2Qh*e6reuSqJ}8LtM4KHl*72j~KR<GcQk(L)<K?Gvg)jKRu;xeu3e%2;hKEf?b)%w#US3Qx-GnuAPCT{WUJj#r?893d2z_6}dOL%q}3PCOEX{IC5eI?Z{fjX+RZUJ#rj9D6ACU;?|m2zxTFAC4Asd@bG~jpBw6$LjgQAB9lAH@A_E9BUuSRgQra^O85ae96)`pKFl)~CW|1cyZ9_pC$BKakS{6-GaX=|BT;q3d>-KS$KC24tEgEA)`$R;%In>oawUa(walJTc{62iQ3TgTyJeNORL0*?B=URwR<Yk_nDgDXd<;X~q{@uavpoph`H(%vjbV%`?iwD9(W1d%+_+9jbjEc-r1C_5wQAi*LbSKBvuGE`UQFQIO%SA2#D$QlXJmBL$R}}~wZ=^$@ft~3)j@>t*|vcpDkdV`P>?~NLw<8lHiO-i${M~mVNBJoHCV_gvL|d6V=%ud)r2`saNF9QA+ZiUoSAQ0-4OF!+aXSo<KNQ{m<u;=G3X~+e;p^?5-<4gO_R#NrYWkG!w8gBQD=jYc9(bwHGno4UJNS4ug&Q!u$vRk#n!|t2!Jqj(-(;Fm>txEEJ~CxV&+(f{f#oPxc1)c3ZFJJIG*79jf>$0Cr?71z6bGHpqEyj00(gI^18PQ3vfFjZl(dI+!La*0})o(`Sd2Ag<>13Uj_O;b-rV{x2hP*$b4vo)Cf6PV(D#v9$)~KIRLwU5eL$oogvCBZJ@P*3)8TeD;E8n2G$nbqm7jl9%+yM6Ht&5h*mjt3tQ>zgRh!eZE}cd2_gB$d49NJkfbcFI&xZG*Lrn}HVAqWcVO&;O0GARc)R+kp7Pk5`T?v#o(cg&GYPr@O!Bvyt1-F%g&p9~YoC9Oj8#__pz#NfYKrdKXLD1}E}O{04zingHwu%&aAlCfX*o85xwoFN++Okn8Di}|J^<G)?lPqR$NwFJ7;t&G)+vwCAI>szeZ8p&K+sZbQon-)z+UrQarwI(WbdHj!{#7{^AB^;TjEA)5Ma$=_?BoF3|z`WnPq1$N0BjK03y?)u6i0(DnH@$llIb&wr2hbJG}}f<@~7Ft_fNv&zL$HX7m&9PCq|8B;v83o%VaAZkQQYu5n}k>(Xmo;*1S|#gs#cO9lbiNgg1d0})2MYt>i=#=Y0CTnJlitBZhMA^^Eu8*`k>yI+(e`q)+3l&(s)skYEWno_JKDgKXeYsPJ7?cw`IBz`BR)@SA-9$u~BMh4JJk$csH=Od%^q}MyIl37HOlk_Y3C)}=n{6&;g^q_c~GEge|LMyC^IK(ed#<sTH^a(Uk682dBHfrvu-4bDds+G6e#{1?6XHlUZ$eI;9u=O{Qgc+h#J_Fgf35P1ZiD?$<@`zeKJj}=;RRSOuLq8GVsbO-O3pc=v{c>^!=OE+OK=)3gWDb?y@C=57$_ftaJL|x4D?YR8rO)L_Nu#a6Yk$u!C;<Yn0&%hKBn1Xzs1;Umjb@Z}7eN`9&h|%CB)RhMO?UpWMr9zHSVTv)D#mFdeR`Hr6iX|9?X6fx5cEF#Hopvt=*T;YN`7yC=(i5GM^U3B!XDYLX8YmD*<MK*cyvn(8q1r2kg-LuWWT7yF94JZSkgUIAU*l|UZmUeVO|kAhdG0|M-X=QqUAxZ3p<UDMnr?>dH~?1fPZV?WZs7R5FB;GHDCm}9~$XE8QUct4fS-oJ|!*m9p}+45U?qwdu0)T0{%2tTp2IGZ+e9nWzm&eA3|A>rak;D{eM+}>XmkYdyqeby;3%<A$mtdrO<<<%XKReQwN`6HdQGZWe&;*lK*uzMg_+=);uqADTu{;p=A#<t^W}k!90RyV06XX1LwcB-zm{ZvMEFH9FnK5Pd!wlo~j>V`u|ZE{4(Qui{W=;7|+w#8G0uqmG6_IO6e0#X1qXa1Q7@(Xev0Dg7+Sfh!Qb#rGn(8r@g|V(&9=8!eg8XbbwB9XWQg&aZ;oCTmBrp03iZYcce0tY`Xf=&o5>snAO7KdX0LH+(hs$$&@;Bs4R?Pz{oYi&iXQ`Ns^dB7c{CYFv}^h;pA9r<WmHhq%c?H<m{-Rg}y$nxj0-iFTH@Hl*$zM5wo(QYeVA8I!C<mCfnUTjagfUf%gwT#o|^7G9X_~o(AKAdzYI9fP<Lf3}&B$JjH#)PZqQlz#zh~c1o1$pbQs#Ft(lOcH<v8(R=v0n``aG2E1%2qG+jlti}URMJ;5hkc$mttUq-;ph)5<Kg}6}l2qh1>FBKpmONaP=)~<NFjutzE$b6=-}-LHkZTY5ugLKf4#WihA@u#E7DFnKLc%G7tHrB@m=GjriJ4jlM@1^kgds2$1Nk<NE5ct+?|hRm0j4d@Lbe<Lu_8KQ@<CIKmbv|v;>k}ER9LNZ8@9_3cJglw#V18s5g$IRJhV<AH9VP8{wZ%Y3JJE-<}dUc7mXWDazJrn-wr^?@<1dl?7dLY>||kl8>~=tB7!ku!L;X&N+EwHC7v*#k{d9BRV_;`Kb7CkSly>&-LE$j+LPA!Atf-OYFO8(my8{R0#6dkSp1Z6U7IJddJ_&qq;QhLzLH4!XF`mYNDdT3)k*>={}2kb;^aJ;QE=Eqr_11wRu+o@P}J9cz<-gU3|MXmxVu(u86p<mtQ<Y)=?($s`w}7r`IbL6`ds9AmR_ZkOcC61gzt3Zm1q)8?6nUJc>MHiC@8V+EnWO`e1)7kJuXsK`3+#8hY@1pW!ZyRVZJm*5){ID%hfHgX$+X+M>bfOL0$IUwz_q+I0)Rn4zp^~I2n;mLWh)~F-UTJ5(7I#vsWL8*Tp4iszoqxNDY60F&G!<?1F+~&?>Kqy7{lp*}MQ0ykLwN1xmRcmXs#Qr;7Gqpur64op%A00OE4>hhL)!?7D5mhI8sPS1e$V`qsZ9+4hZ<5NM|#f9JZwmQ-|VDG9{RcAB;`DTAN1J}m&!N*3Bjh^``=D`qEZ-Tzu)J`v6U;kVeH2{8S%?B4l#C&7(l@cM=+LNOK&Rsj4l`)Zuwwha3hk#qr)Q=QW!xmgpl0e+^3y?{`*jW%9{Qged)c_)g+v>Q)!cG#}k3F0)Sh`ID=Lj!nb4h=)q*+7IE5$RG<a|ev_|4pMw9>*R%!3IkL<bg;w43_a>)Setn%@tMPZpZo#t7X@;n@os5?2{5W6nUF*#14uX1p=|Lue0lUsQUSMT103jVi?4!{(S+>k6WD@sP2Ehggf=q3DL{_KYBJ~fn~m%5VKT#-Hz(eIp|s$4eaP7PeZ-{0Oi7Gc~dx0H#WEc0j5|T+W9g&$W)9MZeX{ol9u8Xps-Pj@l8~g(tpuVLSwQI21TfVLTUk{gh2sKP7kY;NU7Jw+aF$NIEgYav<DunX!8eeI#pO?FPiRC19U(XF<w%JC~=7gSD{3A4Dy<+`=?OwQEegcKqHcMwd|6_JfEphxF3d8&(4`8oLeOd0=;UIhwj%62v7<J-@9{s`)L?v6})(a-5#X{)dU8ido1b{i7E&@_drRBz4|?7G5u~z+?roNQ!<TfSiqQO(dr=QHXsf)@Cy}cU|oqpm&*-~f<$PCbMr6%02S9c-21F)*<6<RHuDsTH#U{(?L7GanyFhHNJo_jr+)w=K8Y=Kj+?fG#{+PWB<zN+AObPJx}akd+?WIni@Lv;q<b-6;MXVwWq4DpmgYq*TG?H5^jM`^CB&s5fxLnkb6!T8#}Kt>^)#<&RUE58Uak9#G*;<`kGTKFD8I#;io|E-&@GwU<qc~RdM#ue1LCc`=?}1C>6pR#c(hFv36TO~Yh?AV@_Re0sm>UAs2Qq7{A^e8xghFbs&Fq)i%%hu6r={3{K$ulBlTG{6S_h~NR$5*-c$|hsgNES*Ew4MwIsv&Hy-+Mh#t+-t41^l(t_cj^D7>-V2GswGb<Hi8_<>uP$Q~SecyPUWDk9au6rt{KB5baM#!_0<TOMt?Q4QT0$Oo3y3?^txPT;qEP$78kWo9a36x+mwFMn(?<@PkzEPXC@D&Ee%ibfg`xeiAO<9&p78Nt#5Zwy4Dw+jn9g*Ghgb{OBI_^{@d>3SX+wtdk0m`Kk{-9KCQ$cNNO48aClW@292)x?`$U%PpeV}_@x@{5R`x&w!!xU>6Et5eN=c|Y93OV<r_}X1HIy*K2qOOGzeePa2_ms@KM#!<mg#T@$iz#8^v@UNmNiBS7!Kxgy=(#%h1acss$ag~FwOY*7CS*aZi;Gp4@e9T_PD$HPI+pMi*=?JfowFV=bKz89kNu3RqI+frVeSlg96bYrQ;K*cJ)g&5%|JZWZ9{&+=LF?#p784eOe)m*{rvMn;U=6LEk^k|hNKD#Z^R~lYf%2e`;(t;`!XT1v98bwCxISJaZ-fOu=`wSCnbul$f%LW8~%?$DIICPKg$U{TBZ47?`>9xUlQPi;b~qrF`(dvrei3qSf51;h3|zAdbks{Mhk>P-~uS`e@7Lp)IwITd_fC?f%pjYB1Piq_=P`QbC)>Xq0b*j)%(puQw*2qT>tt3(F{Sk3ZoMYU=yMM7X0@U59b}@OEadnDaA_0z?EN!Y!TQ*Bx;#B<JPW9v@G1~sY$;^&Oq!2;dGmc%hAGI(|zH#n_#DCCg{TDa0B>5e=u`#0@*ay=E6b;bk~6`M@GY1)StR+hDJ1L<yOiMS;T#X?fhC1c$iPk8Oo+S=Y3*@)g$503ixF@+540=gWS$;$22<AAbs^Wr|+nmBE8_6`xMn>UY_vuW=N12n>PoTnt0l@Qn%f3EkNIRUO8B-id7M31^b`}R<N~r2xMqb?eJe1w(#}OOtGajpWKbqAifdZt~+nVqsS);+26{sU1|=XSc7;`>I0iQLR$oSp{#dGw@GL)ya3LHcu!MK<(st)k0rNgIjV>po#{`qe@S7oAc4n##^RKF`aPHas_}^I@7E_5V4Ht2+RqOhel6aR8_IO_RHDYx&L|biLfcJ`z=E2@ix6ShL-(P!e$0h#OO4c$$uA)KtkX^%H?ln^-ciJvftElR579v(92(_-?}-Twq7gMn&wZpY53-iMZCyH*ZtL79*V_Li^3sTI{5NR^0G}v#ABYesmJ945b1FZB+-F%1f|uOk5k%gcQ)c7|r~~UdTl-(akstB+aTa9zoiok@k0VHT`r3V%?qIp&8204;b)<q#fMMBAFf~LzK|kLM**;axz7ALI|2^2qZkvx$ha!e9QfZyqF_}vl=O%^8{HyUo*&<s?q<HDiHHHqMLQz?Mg}oddEY{{Sc8&KPU=w5^|CeKXMv(kbjD)*jv)hvg#@J1%n~(FCtRRrZ;+A#P9|Vp!H`2QY{WVO06qiW}n&3~ZM}RhZx!MH1w2`st_0_Qr)jk5zaRdfYO)UR$lxN>;Fw^!kDsynyBmOtuaJ;0Rb<@@tQ0xO@HlT$lU&yCO-mLPPPOXWD;Wk-W-`$5Ft(5dE$kte0sTZsFr%m5I33`^_+r_d2F=oS<aTk)42@X$5Rt%SA3?l;yK@N`+iiNRZOohKGgN!m-N6r<_Hzakcotlr`26k(ZOe@~vCo~X4OjrO>WgewJk-~st&OO`bwD*fwfHD@dzE&Ygs)x$?082RdRfNTuJ5cefU1VDpNit+;bSh8t$ME5!xH2IEKbq+s4i<1&d$Z1U^#*JbFAlrd`C6o{Qqa(BKnBUycNgHKS=w}evi)qmxM|*dwIDt+8wSIFK$dlkqS+!tXNy!b>;5D02hEFAyjq^qz#|4PX$g?Y#kA<K>yXm9j(i{fjCdRJmrwrl)}GUH0RQbOq~|RMs%h&Sj@{*Rxo)!6Lf$A~!7@;SO~I-mCHaR=0%`U@44bOtkOic5>fz)NQ9w79-t32|1J9*!4mcJJ?REyfjC#~$07`;8MZ&`!I(VK7pPM;uM!{6Yh+O9!2DX$-&Jm}nCh{9xC2)~DDw<?-On{NOzK<!=^pXk+A%%C|hAzpreh`GhG-|c}JIjmd$TU0vOeziL`?(=JM8M2(kDI3dAtXT=eguUN5G`%Xu4WeB1VfIy|21beu@zzDZk5r4hd$HNOL#F%Lt^kH&TD|cegr#^O9yf(j|`Zy;l{4pvFVYywe?b69*6D$5wh921Q(^X@fy@v6v#q_%+gB8)d=oZG5Rhlf<x#Ys?tRk^dtQn6o?+1^%bB*B&G%&XUrlW68EmeSKNqIHw4r{XtrhG3M1V8h24#uaLKC6&yze8p<fhNPFbmL^*U8FAkYB{{--S}K0cfTMDT<se8!5MOf%gFs*-ktUbUI?N<`0Pq{rN>dP*Ca!G2gmKUZ8+%gh3mB3*?BTq}t;vFL+6rn`^xfr0W7Re<A5f+}vlNbU9}<iYxR)7UZB0Xa9!wuHo9(huu(XKOx@WYsHeUlGM<JQm4<wUm)5aW``HvnN=oX?jL+RPea|G|$O?W28CIBEelWfk-bt<EgYg9z7IL!W3-wBDXZh&6G&NPg1|4*aks7V&_U6jr@t^HCZ?U`ONy<I<}_(a2i4y0lmYTKMD_B9R7cCBcaI}+d#7m^aAcO&)>id>4t)ryBoZR7XZ2dvC3Swvo6sZM^ihGT?+R<x_g}vA0*oxm`bj5@Wf_(9tsJCzok^*;mkb~sP3kqK!BJ+ysb*UOjATVK41ic;GB_s&R!E-bTsMtnJkD~X*AqKO>7cRsP{yqTiS<c?-hHSihuFT^uw$=oRK%2hrwWVYA*-7H6uvw;(8KJoVL74_*R%SgoWW<^xD1(Dm@_l5=zD>S5+bID9nT+YvFQHkyvO@ZUc5nMxQnIpQIa74Zpn?xaV<-AfD!?%m&2EFT#hIa%Gu1W1U6~OERdbLg#;uw>AIdnz3#!g6$ooGK+biBxbS!HbQr~>m+O&ag#Q5N@DB4E0`WGLa}E|Vq)-ic3gyf&FqoQDdZbm+QZM7z34=!UB^GNI7dlN4}&H$&|WXsUJe_}Ib;%<(BMPP>d~IK4%BF=%T*X$0)4wkv+irdPgsQB_u$mdo~qFcH@8=20G??HC?<s>5$lGggaEd}?<*vRd03_vz^b)PC@+qZqrLV`cd$nQP~p!){hCo=PF2^diPfQBs3iylqB*7Rnf73@Z1gHq5@2p#!Bl7KO$AF^m!vk0X%u}}$BMO&M*@Jug*)xWFUZ~9Z!*zv>frwd0B#q5)l)U&%*=F!q->Q6bbj2Rld-et2DI@&tN}fXi%C9Pa!<CUxF%8V;jm%^*cK!Dn#`hR<hMnced!zVWR{{edR70Cv^xXm0^o&bi30{G(0G(TCtl;2)~3-Lnu2_1p(4|%${BV*4!Kl<v3NDNKB<BsGqzIUj|^(d3R)4Y2-A7HNz5`_FFBHo1_fRL3sJluYbgnMAtcMH{(J}>a^wftwx0$rpzrJDgp&&xi|09|+v4`um{>6p9s1uUKKlU@DUI2_S-cfhT@)Um9(J|)DYQKy8maxmwfqYZ*hr_tQGKeDC1>5@UDHjAO=FC4);n&Wl9bt~8@(>Oo#gtvbW~xue7K9tw=iR;?o<`xBYgz|6VmJw+gSQT0`Xy~<!O4l0Xhe9v>)!8Pr-`P*e1G6S!4`=)3#nJq+3^fFsu4XIC%(Lhd!Sz4UI+b-{IGyxc%1~(Gx7kFIPh=U;1jmIp}^2+kEzif>YNOz7t;x)HP=^n+7PY&#O`3JKKNMN>nBA$Ey1bLEQOz%0zdTNBr5wrL0j6fwJ{9lx?tag#EObn%?p4m!GHoA_{d{17@!jJ5)xD<#QH^y+g-0W-;5T$#vj*fq#%jY=K?YVhN~j=e7YWj>|3#h$-IPFA$JB8&hk9+qWVrkln}l#H4SW`<yQSXQVzc6Ae+E%<%=uD;HyL<sd$w!0qzdiqQQy)b*%_x!C11*hK9EY=dJ-@{vA@c^K|ODPt&wi0lr-GRzZs@O`oTt=`rpls~EFtL`FHk&{J2GnX-t0@T(T;p&~EKdbq+rk5hzWN4Ep*I6&=XYG`oDL!7wfYVqMORX;~W*>RMr$6nseV}cVV59PcpW^f$^;1m41Jj0hi`ecJ)o13S0R`>rTAV!DJ#{LO(VGcAbd2L1o}?`x4~f9+32M=?5F6((rhmt6HY<hbS|A#XRH>PWnl9C#D=hS~Uuin7vgQNG`z>#L!><kZoHF)I|9@p{%cDLaF5K_S5VCxa-18t$?IjG9q`p)3CTS;dT#uC%PuaB9$QDxl_*i_YwxK!IctxqzykW)z8j@D7a@J$x3cRZNPKh-hP?H*M8n+I1wt9Z4-HqGB`NM`dXD2v};;;myCgpd(EnVV(1Zw{`GR0?BBciawYn!yCEwF1tT8K^FDxh{AMNa&;6RV0f$y_p$duhbhsak|S&=#N6(1%P{$xK6PR$D3*mp1C=niXc9wKTD;CEwUi5}synTH>Aa>Wnc+yyS<ysq<yo-QQ0x;MWTFbo>1`&(NQ>r&X^?k}Ihwq6@^<@2xgB6xnjC5<1<SE9mO`-P0^lq#<vfp|6R}N(>3I9F&yJnq<o>jVn7&oG>Gqrud%Z9q@poCL{;YXSH;;=OLq%#8-+wU7*wq=`HxzW_ePIb6IQ~;!v;8BysmEfCq=qHMz^;9z4rv!Uh<4Y`Uh6J_zN9bqJ)QZAEUK&dm_9rW)e=5M`IS0dX|OiGbXkV3VSapmtM=4&{ye8VL2(j!D5Iag{KybGBwbctvyk`ZX|DW%}Xll?p8Y%AiN|{gtcM!Uo=M3%8Qy%BQ`McEG!c*w)MhvLLdJh}vRE9JTEJ97a+;V0d{&x7c?@byMjx9@<F=FGr@SAu8#|94G@`4oNFu)jySP)CR`Up$}EPsz#wbl(le3`{*JmBv%nvW;JPA({0l`olp(ay+SU=C9EU7o%=oO-<qa?<ji8K8i!5#%8UGz*OJA2P7oX>_*uMhP2c*g>bb0q47qDRH7d0bO^{0Xb#I?|OGNCVjlu}YR@ry=cy_zrL$x7{H~c_44`%wzR2Ia9wtE88;HPb+a4Gf&q@@}Hi1LGA#-taVI0isN=G^#$y}DT`a*9N|GQU}jfk;mA7(h@}iW<=E-$Tg(kl+Yc2E11D%MEU;J)*YI7<yzz=7e5mocaukPaXGFyFgtx+v1TkpeIxTYhPP&CVH^Z@wJr8TYG6B`?P||q1RjB9i<Ui00om-m!69o%PiF2Lansp8YCP+;Y~hHExf}*g;-W8j|OQ=ATFRL)r7#N>ePtz)0t~O#8{AC$kR#8cts?tf%;(fTaB5(SOeuyA{Q~8V8MtGE4i=U!{0;f&xVKS3`@_YZoK?I$nP*8Pg)FCJ}{D6L@t6rpRfvhs86G;Z5w0Wz_R;?8@%g)m<B<%3b{b&E|4vhCD-;fm#}FP&eY}!YYn3bH&W5-c%~Lp$tFFXvfD5M##Kj31ZB+MqZ!ye5`E}nq7}6%$V}-IUrQqwql(NJn5MZ>6Tt#ecA}=e7Avy8b62rkO<YZ|ayCJ3mX4c!4iwsd?(S3JO;HS50?D@cORmfGEL|-Oom1U5hY4N^QD*MFKe|qSf4mr!IHO6kNTQD!Evrch+>=>GU?3@7&4d}cQBa1~vr3fEA3u>WCd*?;^K%S(`1jU<lXwApaAO`)_l`z6-hF?6_lxL!P(0Sv4iqTD&Qv^k+~k6y+o8w4y|?VkyvCN(o`mt}anjcKnuMgX@lMu2mSs*&{1XmR)J>q&&Y_;#DK`_ubg1tw8b47Io@~tMZf{VUAomu}dh9IA_54I@qEG){f*zXX_67*ItRPs4=KF?ML7bJi1a7uwaL)k0Qi_MSEz5UWXMHXvJ-?L}SsCRc{V1c)6rxy;_?-<z#-J^<Tje`$iOLbVwM`dvn0N6{@R9ovT6mm|J5TIhIdRhP@iypCJ0!;JX2r}ESgOOlT#*$p3a_xMghJ_o=XyXA@wtpToiTSf@&=kU73JfXbCV*7c}h@QU@;o#pciRwC|%-Rmq^L$WgwD7$g!Qu33P}vS<^UyvVd|`ADBjkHS(ZY06+qIO8ny;wT1s$)TXfAAx1LkSK!e7SN6Dkb9ECaJK?Y!8lD0u#PE7)AH)U|gJb&`0bceP`Q>(M7nFYK&vBl-=AT7Ub9gnA9{`!rm;1Uj;eHOR`=>rgu%CuWhq_1{H57py8eod#5G+NWC!7jKXrNfb0Fj$Q1MMob6Fdi8F(DBR>RjuOZian@<m!Vt^n@bcWYO4JQ-%eWpq|BcP=>BVj{fht+yLU<ovdy|M6WfE_MjQ2anTi(pepPH4S-N*p~K#IM4IVO>b?jLFM*wfG}8=RqI3PZAHJ3`mk%I0K1v(_1*e)4-uU+qYeUC3>q!Jd23lu{hK<{^e&|W5-J|v5G&MpyTUBa;EMjZ^e{sBO8Q+jha>ZOtJzV+s$EKayVfGt#l8OOgrE!c})>TIH_%k?!uU;SjpYVBh`@K>dQGQS`2yrS6)?-!69O%B#C2?$wc_Ih(YNXqgZJH^X<F?(H##8*|$4VpzQv72&D-UkS!TYq?z6-A&20}CQl0{9kWi*JVBV>aL|2ufnL>;dq#wV>4q9Qdq#u*0vbk?iQPR*M}2_o45rl5${63C1F^|0BIrJz>MP}d=Vo>GpU5d;|5AuWi8>{S4S{J^W7PD^e3C1<@qM!_y05|Teaiq2?Hlz(mnwWZ%GPbW~LJ58<gV}0YJlmtznQ&R<ScfYV2b5Mx4dkN%@n{3nnEYoqUs73bP2hz%!(=F-&i_UCYgJ&lNZ9?v|iamFcwrrDO`H88uhtlU20Qdi9u7p3Ht*y~XmqYCKn#Uy<HpvMQZFh77Xb;T)xHOJ0Ki&estQ)%jo1f2l8O>CebbtwecG2kyK0fL#JO*B921)x~e^-MpI)|xX?3fxSnsizBZ~ln9kI7_b!UGswmqME}^LhACir^~4C*o;MFU{2~Nzs%BVP?b}&e=-;3-^56G@&)v1)g4>CVtWDRhawMXHo!xV587Oe8VZfgBt!MLEoi`0by)jY@+v5%K|m4=@AU*Gu}YknexA}zp=h08r@r%ZLGRqJl#jF9{)j1EWMu*d`Qc_e8f?wnox_n=r4u22z3TxLMv&t-MQ@-u)JM1EB404KT`E;x6qu?%xxUzAb0_M<viGi5i%9-6~67DwBo*6la_s2$$st}Hn|kE0|jI<4c6I#_d_YdS7W;!H!-M8p9G2skF799_LnzzTUmPB1CXD)FlXjg4EpzSiA$^%32XId9HOwo^UCc+%)VtPudwn_giU@rK@hSBou(kWPNN_=T|<ha>8q{%(U{mrl!!ynsq~>SL0bf|iM+|~nxHF(rDwqNw}?mQ<`9|;<haxl!QGf<!J+mpK0YD-nd}yk%RIL)RTQSErMCxuE>X{57-Y$}E}79!HOeX5p+Rbg8u*CHT66zJ34Q!`5aG?k-GxjZG&E8iYfsvU0S$F;<Epv=QBObb<e6RG1oaCh^T~z4xqy5pk5X!N5FHx(SCbK(7c%q2;1@|UPIeN!+@kx9w9{5Z3pB-M6c{q48nroS)Ljx-7cKaey-1)KR%#!XmS&_-ifgM3lX+nM9MBE`EF_-I1y@z3Muk`fMymoHW%=O%FZ07i;v4fyQ2_C~7Ff?G&kRPj2s;zfade~fSs}BMSgHWMi(nUd7|6Q?^XdvgCCzNo&4x(8fE<CF8-}L6N)UaC)Wu-a_x3^2mS<a}UiBlpgmf3~lo1>ElVmDmPS`qx46H7NAicy%4;eQ|6_7;Rkuz7KdANLEnzR((cPj@P(=pnA;*Al$($ua>PAd~FEWqTnPXcFg`tL8-rcUUeacGlDvZ3hG<0|V_aDtvMDEhKzZY5&4N;CV(9$GYhmJ7{s3R(o}LKv;<l^5+jwx!t}J;Degfjc$%>v*vbBJ@I7^Ip_k;QCiBe8+YzfTZc^b=w$U%VWOe7uQt`^)z8`tP9zsZ?K!=jm~ViA2g4g@w~b==zK<H>oBGG(F<Z%0$^HrP&<yUGHIgfLMO$BDhTsSB;lUz$qj{CfeGpBx-kdZ&OyWzeHzjw%wy<+cK6SlCMzEP0|}Z%Br7D$1w<j}@B&YC!zpbViLq|*I(Hz>Rx~QJBPvT>sl}th%_tP!fMyyNB_dcM?@HXFyuI{oj56SyIhUu;GuU}kg^AKU2;ZmxHyMhW{a6l4_{*sG8b|>(4*W}v-3se6jXjrOqg!w=IT>z$He#6xwtB-%KT}aEf+CJ?@E}Q=p;;7e`L2wCDASKWElPhR4hPMzjM5s`j`KTR%dm$Yce&w4gT?|&qw43>znoJKPt45|_YS~aflHydKK`%OW2E%{r@{emQ}%^5`b}i=7>9tK+=G-Wwc>?r37T1d%v`m2gxR(1H<CO*pz}-!6-WbRu0e?<q(s$4(UKs&J(bN#GQCp+2Hd#`?yXqybe-j->&}JH4jpXJqSFBsegTSUa1%TLmD2(I|L%VrCkMvLQDSF+p7u!!j}6D*IU$_c>i_`g2_1xL|CM{tBc+rnrIfr)kz<NzyZ-;-^(zEI0TBT!0W2qf*kv-Euumwq5EwM10@XYst>hmYIVp^VQ73j=T_R3ar<m#CTURCOL^UQUiDgnAkMq1M?8s;>wunWW1w`{)EmccJwM-J}q)Mr_hE)(zQWD7|gE2U%=`vlW3Nx9S={f<0KBA9GDCEgnnum}Iq6Q2~E)L_&6X;6~Q~@#ZKvz~(SXO0ocF+O}K5c%oNm-ckV9{e%RyId6PU}fk7c{kCT5FcoF6?K!IuQD|<b4>H&dL+r-=X~A0eyJR>uZw6DUlo+OLJ)FUb4T>nR%;fP7#?>DXssyHk3AQT9)d`In@Q~Vp-Fl*)jDVoUAZTh%W2Cw9J=N42Q$9R#a4aq<pG&smumc6H!A~J1;<7E3mmzH5IDO_R*8Z%#(iRil*ocQJH2dl*f~~m=Q#U=<|%tDbh_01Q?g>?!krdy(po(DEGCLF}{4=a;3h6?%!p<_|N^(Su)2B3FGMTw4HR`?-hD{&#t3JUdPfceD7YUB)pLt6bw)fXc!<k&>_Ua?$TGn2cMl=U-swTcSGo$%l&syV|$G2qKmxD>{7<}cQ3m0bsQ4+k`X#M5H=A|QXFtnqQ5imuDj?_%C{S3jJ>?>?cS^Jd8LC-cH{@OU3Nby`#qMu%Ktd}H~hG9*N&q(PFOJ%7UImSc`z4!p5dpE*(E;MqR+P2@Y}M#v?{*Lf9AoaVo_C_S4zgbfd@QIlOv_M+DZ&i8mf&<5$agof7Ty0+rJTYxtH-=A~+y^x}~eyu)^MaVeeGJMwe%3{9IEAB<zH0tEU(M14g4+Ra5;%_XrU1R=CVdYEHYl<Vsbd52#$@Bndm2A|Y!>ix)AnPKQl8?#Y^j2OF)dwt7@NDiW^ymRr+E!t6Rd)o3(&5})gqsp4*}g{pOxwh*6ILZx<1i>VXp<+5U?bF1N!r5+5N+KML=X$k4u3@egl9<omcAX5sE&5W8C+P;uB`r;w)CzuC@8u<vsGMb5@z{s*Ls064`YQa1tQcnn*j*PGO`AKh=ZoS{VbPDDA#-%`ElORNhOoLpGAD@FA<wJhXZ~L90Z0F*Wum3rhUJ^MEK}Un4fWz*`b`COpP)3)!>+Et}WRGj|<JWD+#~&R&sSaH`KTCfe-?fC$Js96Qw}bDS=Oy0_8f-`^0oBQa6cdkVrP~9btR)lzhMj!;4E>wqzvwLA*Jadq?g%5)C*}HfCY_7%F<jZNyO)<iA(ig^GKBo%^T!)9jr<-z%Y||!d<lEs!F_hgy$`dv(s`d*u0!bT58t(Sc+%zbe|F2<@6Hd@;tY4+C9{hWO3Ax&*PWwl;O`4cX8{82WMT%|%PB;4&Xs_ofCMF_dQs76&E;xDTq7}MX>33{pkZYKErP~$F>|IhmI;^vh5TucO=U9fjlXR?*U$gwYHp-(t-Q>fX$)evjyvC{0YOFR{~l*m5vY`E{+5DVUN9d#)L|q_6gc1j1;qj9fdUed1(5};QupfY*eLQygfgvWg5at~qtQs6^#LY}>zY|(YW>ae<y8z9a<w^0BMp#utQ7gDrI`T$AQ2EGlRy9%91n<O0%0^74hK2Frw;&FH30wSlA@DhCGzq_^ZGtIciP4BL<y9??3btT6D#!hVJLo<daM<>nY=ipTZBgylXw$(#Ty@#l|-&dED$Kt=xZ65hdbG2TPm+Y=^?}v@@@eTP`Ds@E#YAT&yWFHm*p<-yABHlmzH)kSiXJa<%X22A!fREJ$x$*3Lp(uH!qUXY@vPxoTcTha$pt@{7sl^sw%S>r3wOMfE?fgfZ^>q3-{FrjQ|@32KXqSlR6Ji1m%D3av3hSr-K(w1R+Hhk`}afipPwvRga}$ywtMq9YFkA-E=>^t9>b6nsxMID)5GsK_<5?77YvGTA*(|Wf+n*SRK%5V`)KgKvf3)a6J2K1xMwW0pcl}3(Fx2jFzZO1;HK1DM;@ojZd)yenrld|3LuI0{7;acrevQxWuY+FF2(bZ4T+Uu${?n{3k<|Wu<9Q-#&y+PfWLJW}sBNjs=Oxm`!I7fRQ{yBw7#(J$3{!Tp1a)j2sx!b~IcNj*GVvQ7nKnB*20E#-oZa*UOED-wp9R7Ow{JY&z7qN}~T(r(mUdj%JvRly7u%i)^7An>vMzNNY=N|LxeTGBY1)w^&O~onD*yn$3Hul%g2L>1Pspa|Av#4tPM*oAE#pOC<*ZLwtQwMPA+{Ihq@gdS*(2;-YREkv<tv!k#JBOgl!=Z?D@nEEWhzL=<sSxmv&uQ>)}yyqbt^B2Kf%W`B0b$74u6v(b@C5=n^!?Q@>>{%7xB=7&i2SXp_Uf47~Eu;0&?XSQ|r5n~_=B>$0@Kmu_6&@I(W6Vg2#exieQXJn9s5tFuhA)_TcA6=6$I@@$leaoA`Ap4x?Wl{C6R*9H=7_R5ljenPov)r-6#M`j`S$o<@zRnd$K|D7;CXrVR3odlUw8=r~g@-K>T7g&USZbupSGx>)a+yGKK_`55S6fr$E0`9~p9VGU)%NJjng5qc{L@&pN5i>px=J@?;fALA+=(V92VVkeqin}(rnNWX=tyk+J3uVrbgmw>SqXnpO&E}0?8f}WC^fb`Tk|a4g-0P9-Xlw1^|wkp#C+WuDk)=mD#E3K>!c$t)~OKS!p9*Q(uf^G<EH7%6Ll29{R5TA4#IQ~3@=_h0w8z@?ch=RXxsDfh}iO>La2MSN~t={-yD0D6>xf`;?bMsaQ0PRwP61Tm^w6s!)lETtsf53WEzZ(q$mDS1AO{J%U;>{^m1)dUpIJ?w}q}zu1LtHn9k1IQPY~QORC>l0c$@mp~h!pte#(G&4aQ47nAHr7jU}@^Feb_y2U?wD4Q@<90A3~Y{Nb31EvHwFaiSIjScXyS4buxf??DJ%V(c3FUC#r<0Jx)LM1K-)F+S~>=>uJk5Gdz$fJvPFq{x!v{2zZAACGe;%fcya|DB`TU^A8l=SriqZ86LsVg)J(ymdHr=?rzFyIY?Q|^zvNuIW`LR6Jjb!k2689yaSu0VHlDa+-vsze8$&;hduf;c1~&rlflHV{X&T5p!(<-VZZNk4q1C?L9v{%Ot7Pv|T!u~Q)`Py^}}OHN2_i9$5`-a(pk6Y5oXt7~?#1LyF9uo1hfeMf$%fgKar!wT*0cEaH*88SYsOiV^yJ2767l^x}=lZlT#RPfH)Mt3L8FZo|&7(Cc%&Rj50CIEFAcYyC@a@3`Ho%*c)e=q?;ne3^iT(=<7jJGzeHpV(hdVd&^DU0vo-_xRxt*JL&CSU@BmH1}g1fV&6(2mYFGIs)0!VT>`*feE=5-}>pALswm2UX-d76B(Vf0MuhGZGz*!ihr&+njFN3HNFqq3O7rRFe2}R0|+8s$lmPX6f+|rw_HwYzQ0E&sRM$G@$kSGlx^ApHt!v)Hz!MY)Tt89WuvWG*RS-?!Dn*xnTJq=X64uP(%@JY$l5J8uKvP1)GazKqNNKE-6ubIfF?7bkN^uA&6vmYMKlycpc(~kVkOM&L;|$T>S*sL>^JG+mBe0gkZx~Q8jD6;%+%?ny!URLD6L%C$C>Ti!k_|FtkjB9~a-uM&`$YV@~tdBVbez5s05L-AO~D%%}`UDI9ta?UVGHR5p~r*s(DHFu!q}`^=maIq_6KtDGSFaUWV|fV8T5T(@wW0J%RJ1S&YabVqnqGeFGTVoI{{ig(;^YDJ~8U&-~~Etj(MHt~pvK}!hx=?Y{Yb_IyL%)TGoGj<0ykyC}XD75>4)}pruWfPBq6&m}11-B5oewT_J=sms-QHft8R2X`SDA2Prd$y+6C)PNe15$XF0-aT%OV4;c5lctOudQ-obw@qxLM6bw^qEU@6mChfUqU<daV331yMO_?g=&7sqUvS{G=h8Y3ZpxQ?U9C;u?NSdIJDS3uOgh4noh59C9Eok=2aYQ4J;7d2z4#5i_eXyMkZmNOW{uKunHhD1BlWPasbe@KGo;_b6Jw|K&Q}XvuWwm<*|M11Mr_a_LLu9-*C0qeee+>+DC+gq;&oV=Frgw8E2=lE4*7z)Zl{lAI8|OyU~2EvtC15@f6<&G4|4cuVT8+%H=(g?0KnAzoWzKlYJs)F(~-<%TER<+-tjkh3#V^`N$emdf;A%c_y(y4b(S`HqT<Z5NwPv&<3LQhhMU|MXGfZhNwv6EdwZ=4YssX4;4OaxEtuzq}0jtOqrDxxd5n3>w%YFhrYa0gQ`c}qJc?6=!$Msg1)$@GU(lKeSJ%X_E$Ge0@|N;$aQ0Lc;vnhgaJHniV0tj(zFbCCnB)TL?QkA`mCgy%waT4GKB9f);#l!nB*|9?5{q;y+%(e+p}TB&@};jQ2+-GA@~iOdO)X^9QrG7{MMm;{G)2#2_0_Yx;?mR<{%VTESpW9`jSR9el}_StyzNMb<-B5-wVH-XYm`8SF7}%B{GIw#-{0M+R*d68hL?lb`xtqvRoAN{1=vGV%252>jjqf2eG%a4;k$*7UfZak0yE#C0-Dxzu1H&m&*EN^uBQyTqDWfv2Gx7c<3ymB5UDA=l+2(gVoEt1GqmxRQf@JTpE*T<n0p$nYr9_0!4uW*S>A7>J~MX+nV;j9LQgueMvzV?|7tMQE(d!nJ$fIq+aiLg>b^L{U@j;q@A4*)pZFiQfFmJpk{?eJq?b6jeWum<3kRg5Cpso<aD8_1X~TvUu^|fuIty7>#eT9kuv__nwD$%pH^`k6pbK6S-`!p<YcKg2H#%wKq;6G=(pegaRJFd6oL#nnL51`Z%snz^_wGk%AQYLCsjA)Ow!$2kqVC`k;>4)m5MxMmkT$iMP;~_E);cJa@U`L1X8W$7IXU`S@vJaeAm&f)*%G1+4Zo!dpW-H2MH5Q&SS$Xdt;?-ul8Qj970;EBXP%v_W4YWVPPZMBDbLl?Qq`n%r=`NvkMfwn`#gd#Qe1~Vms7lEuc3KRRlDpYW6K~o&$M66&O?MFjeiC`Cp!8*l)RNH$*`L#&CKZQXU|{S`|+30LaxV61UpE;1YQqqFL}9pC-<cPsF=)V04;5tsnzu{<hTCM_^E%rxtB$j$-0KJ9rgiCbU`VxoaCq^#$&JUDZa%`Q5FMQD@+mSkM@1HQWi>Fh#A}$Vx+s0ie+*n25sIGBvlDiv)mcys$E=Y<Pa4Z)%wAk#M-8T}EsWJ?oBJwXAG7;%eE8OoPbPnP>@F-KPiuz7o7uOjvIfIAl!bUJCY{kj@=dpKkTsDi!SB%LZ4|SGbDY|8Nx@mO;k<<+RUB%tO;?ZXrTCXh$Uw?Zr2{D#5=_esBisA&{bQ74&Y1Yo>e!Cvgw*s(DrSx+uUAzIo_W3t`!7D*rQ$e(vYGAH_P*YtNZPDcSis4|{*=;G*}R>7J`7iFD{Q{94l!7||dJ8;}*0qmlm8`O(`>*Cu{E9CHjn_YjVot3rZQCY$7460ob=BD4)1z0QyGnzWbhy|<YFuKQlPG7lE5Tmvf(iPD}S8z)Bs3dd)Ay~M>DjIvY|S`iTeGbUImMDfN>IW)f8Mx9FYr-mWG_te6F`4vE=q)zA}WIsGmkgI|M!G`BcD1^e4qgxMx2~tI9sNBM*44<y(BlRlc{2S>Qkbl?AhW@+CX4%2G?%yH)L7|rnPBl?_r<E?&L}?YJztj~-%0Q%@?w(^iR5Wr$xE=6mq8MYUcUWi#v$Z*XN)1#9U$PD!eDF!mX_I9`Yuk01F-LEN+xEpdWZ9hAg3fJMycjM6bo9oSlrKG;3vWCq?b2-nxZdUl^1=9BJdIHNAxZ;2r6V63K$MB?g7!;X)~2sCOR(CnN%{GkhD_0)Pd}mL1^*OgkRT89BUYsN{}IkL)<U<n1$vO^2gl+<Ww?PX1}W&<st1xeQ@go@Y6O}9=(~zrL;$8st%|QR`zF53seC{Qn#g~K4F4ceuI*@n_MI0W7Ku-5l|;@etP90fIRq#2Wc+J94O6VA5sLS|th{vZ_Dafle-2-=Cce_yJ%0+qcl|{Tkcm^@ju(mT92+BIfqAU|FL1Fol8g>4e8#I(PP&*rR<OuKVNQTH77Ni}b|I{vEm_}08m0KFHV{BGSuzvu!EqLZZtRk6p;uz5`2x4TUC)fL*Q@L@yj^>4ASy1g<DB*vC|gBK7q9M(uqyUys~Fhp99`{v@YgR&9K;+>Zl%M7)^I=d!q6IvmcFeIY1+u{x-thes$X6$lE>zr7iMz0LBn)Wyn1{=b+fR06YgH)l+WfPjd66AS#ncWkZplx!M%lZQry7O$z3icpR7Mwl&!%~Ahz2eeoUa}#*Jo|UbOj}luz16yP4RryMiMZ!0{WSSLHyeHy6P9+trmEYEmej-3cf1?}ppo!GWX}yfv=al04dr+!sCoo>HLJkF1TYw=WFys>2JwDS(P{oiIhaW1{;n(?=L*yO-iK0(2}n@dmqp`hlbp7tcj=fB4em!nHJulhThIEKg((<4fzmDPPw6(=I3k4nr(L!MirYi)Qggo3tBFQuc6Ds(RSG)%OhB9kG3L6@F(}{AAt|ZpzAC+CI%t6UkqH06b2}^#DWZKS;H|&FWgbkH1$Y<)@RFx=Nwnj;vk9F{=g->I$BnKY5^l*XdTTKQZ=8v|+;z-dntttLc)>c-<s5k4B(J^nRV>wd$7?Be_!@Qi47$S#4KaJj4}&zM?l+mE)ML@_n`>sx^Y9TAFkSs|=`Ep?C(Tuy#zz@X)b{owTHZqU8I32=pVrRokXC(mNdW=>OoTwffxVG`+_Pv$~`um57|ozKzeCA!uKruYOQ<-c!!<>CWI&AX?zm3q^v~vyDP<XuJGwu~w;7jl@p^70VYjcOAGviBiT0k~cKhN+eRDW=8*BeXfNNs0C5#U+c(Y<7=QY%XK$7phw;Q?{&87$Nr5bLuv4f7(l&F1|K8Vf__qRqXX04ZMQ`gry+_d)#@UG3l5+Fldg*<we2{8{IW+b`-}D`5Pi(qU*nf5=VD|Dmvn@o0g(|kvBg}PRHdP3y!W4pVmDY|c8I@!0g;daKr7|_I>h}=)AGqvTITwWWG&E|E=)!+CSJEyRe(GNvR8FmFyK>xi_4?H=@m%#vbxhhQJX6iY}4gQ$_}n)QX_I1ugS)?j&iPX$}u{B?}})G|1<%(tA6s(XGlzi8B0q_Z))qMHA3GSMw^Cu3Lf4jk+^nK)R=O_6`)TV=OtrT`(~H0rWoqabBhBh!0BIy2fJ>?D(TCqvLzD_6%my(78RlWKbf4Cr9YbRwk>W2VC%+COd%!n>~T35;|N0t%ncH|GmQ8npA@yx=~=qbYc+E|T|&y&4KC+L_fyFfarSYCPgY(`$^UHsS!wN<3f}(1JX(6Ng9B46pqAKNIVg<EjDp0Poo0ed${hVyW<MY;i9Ci?$XSZ-uhFrrKy*<a>Q{7E$cA=@nm*2$2^<<a@@dK<kMEQt`s47zx6|p|elb<f2x<0}mcRtGhnTDl$kH_4<oZjW{k%yY*(regLL$UeX8k$cc?Poy6X>1^=-ZSwiEli*;swcGe;i2j3>6p-d=dU$BY;6;gx~`vt1v3a&Z~fCbOo8%@vR#gC+)O)63cS1)FJO6UgsDY#<|lDK!wI_79R_|_et&9k~=vN2KlII*aN~v%K?*FVcWAggrLWf(8QNflBnA7`L_uj$$T@4Q^;Sd_<%%pPAU}7EzaUVPY6wLuylh8;IW{T46a}#HpuyNQbM6D-0Hu(nyNb}Qi!z?BY7=I49u`SWHC{9KPGpjdp?ASp6^!q=-x_@noHe!t8~rDaF26x%^L*xpU<bI_f>sCN4NXpFwfPs|9_e*uEY()EG8)G4Gs-=Ey;7&eXVMrj~oFRUBa<EJAMKw3GZt9g&z%3nTLnrEJ$j}Y%eWyQG=C5Q4uJzeYWfOuo^JVgHQrC&lfKr_J~qR7XowR9ukteQ<!}Bn?;aYC|jRepk^T>wkf)4@#glY5)69j1Qw2Y+k#;NtR1hf6!Aa~GY`5MHanuOpgV<>(2=U+XvrKqPbj<yQOBiewp5UXKJ=smfr7@`@ilNw!b6Sz7xYdDjPceCp&lQH$C!{ufmNZ(Bk#tnWaA_(OE7Ra%vVwlr7*<Pg0pK;TsBjJ>6JvlTz#8IF&7KWUy5es#10j^U+@OykDYC5>dW*2&WgaM3Gy6hoJ)Xw?0A)UtyVaLs@$SDnpWl~v+UddCr^O=Y$5&U)#Nwo9aW>vZfvAZYP>ji@nGKnsFQ_*QP~B1oQHitbI>u-yf_}e39@_;_g_y<rC@G|pXPXz2g|~i@FoHgQC|*DEC$pSGRVOF9MlE%7)=qs;V)wPC<?Hc$}FA=7xgB(4y<GMuKKi_#2R$g#ujg#y?E%8yi28Q#~UeV`*7*cWUysmV1f<2TPX#D8uWlT{K~HLM$u<jtwf6shg|15bxnb^4S!-y12$Eou%9kYD{RbtUyOGwcgDyRzZXLm&91-y9ej7}7@KzCzo)mMa{MNLVZ^FhN6`jqrh4G*@5m?>$Bje|2p^j2;pYSXD*NO0-!IgWN-oL=Yf66|0_9Wjz=Cp1Wq{LyeiRpUU!Q<0P+sI|gXSl57%S-cz8Mg<zbnihzpbkL_vgw{8;^*_CB0Q1JIdAxA~r{K8%q`kQf7ewh=wCK+GNyXFhs$Q$B2AKcN>x;C|DqHBo0lIBv#*`pG)Ne^d})bTqkfsWkftdtnZzCN>nA+<+_<n!9`r~BTo9w<s*`(&)16pzN<LR2nuY%A9Mr`Gn;`ljhlNrZ!dx`$TWfq>_B2UKM>{&)>4%@+{)UNFm8V3vT=5lc9XG)5$=zwmfuOi?whr=Ahm|u1ZgSK?n6-E&jB}#`*U3wX5Z`ZvBBXnMvBykyY<RlBHhr?YS|{{sA5%xC1x{sQ8!FlMNc=D^3L3N0-;?PxT;yYQ!>2>Iv0r$Qvj>9y&BEZsu(L+)I7uyVk;YsNdXPK<`nF50ssPo66X#0=*FC&3H2~{WJT$ls=v<_{#gNuPs&{ze`D#`;SFFY5JCbllKCtpe>oaHl;zd`k;)8?$LaV#wOTUDjEEKjo+fPI{zC;0QhMJV&RyW-kdEeBX*~E4^Aoz}JBg2$58)_fph=fHawhpoKcc(D-ya%NGkJQzDMB40kKNQK+r^MXeliNy=`x;>#By{t?Biw3Hw#Jzt^;NDn`@BtHp+YeNQ+k7#cye^C^BV>r(TxNJS>F?jX8K{TFq+`i%IO*j3@D-U24l*cUSEX^0i7JsYEk_))V|200U8dWcMe?8kn6yN$3Wfu7?S4mn`d2&~Yk(JBDZoW|0F!;~RJ!b5W_U1XCV>gHV1$tTds!6FQ(E8%A2<^nMP0xzjV1>_sdNsNPyQ3}gb~?F6t1F6+3H42K4Y&7^#Boz1>U-Pk>j9>#0xt|$nGjN(#-bosONtqic9TM>6f`(uJJ4!VfwdC@`_o_A`Q?X;oz!M2qdjlduYyj&qIFjz?&9e`|1ZTwBdV;rY!6_zFMvmU1XJ82K{5+e%UD}`G*ScpUBxXi_BKt83161+EL)nH5}S(7>oB%|MP{r8<3tCmSBDhyzAgp6sB-f`u@+oII(k)$l-)tFM}u+`0fu49L21Mzdy$+BLyLA@n}M_+BJ-7$pTf18dJfb;HGw}W$E#HpJ%ELG87z-p@Is}RxH2a@`vKR#!&Nly5(@zBj50L_txizSleN{F3h)gVV^suMcO`<X`}ICd0R@vife_8Le3=K)C5{K+GetUTF85U?_S7~KUL=CXWfx0#on3zlt43PeojUGYtDQxtoYej4Q@jyZl%vk>B#Cg0^_OWVY$o}o>3H~VA5<Cx~7(zOeeRmQ9n`yNgQ&)2Tb_wH`s$o{mDYFpaM@<x5g$I&()Yx9li2}&(-Cl-x{Fxp>EHRG$TS|<5k*hkZnwVSCyT6_%M3q`L}_wGFr%C@?A;(~e2^6x%CdxC^$I&^=aV=H+kZP(Dq3QKJ*x1Dk(M1<7uyY~&cUx?qA?-B#|2f6*GC*3Dp?;YN+rPlZ}o`Ay#AwVL*l~NCp?6wni7%_M~wnC8~+2a!|l!dY&^EKe$4GO0iQ|$f@IDa_v<EtgQ)&31R43Og7kh8(VLx_F>gK1Gr1E5~cg`GoNERrqAIg_ORq?|3vRkuCVwP~4UxEcGzIBR2cfgTRQsT#`u&iN+<HSH?Z1cM|?JwUtwIs95RyRnG&$qY6H(-rgx1@vlv%w!1rxh8{TJ$4msiW39JCd;%xbQc@Scx=vDUng_dy}esg-caoJ=+;N!$Ohu|p2$ZrGjYRQ2g5@#dlLf(ngfS5R0Z6(n4FQugG#sKfvbZD(5VbgcIaskiApVF!cjUeMSkmzWN=e9L6EPnMveyk<xs<B**c7J*I2_;<^Hh-)NLd5i%la&&7)ZynfQu7L{PcMnbb|B`2jc^I}Np{pdFG7@(t+AL+fTJ3BsxJSC{-f<zJ8F1(=<q7#+H@BPrsvM}b`37kkZC)_kKmbTFbZNj6@}s~B-zjCE*MqT!ajEwdpu&IpJR1=A{=uBdg8v?<c}3Frbyx!Bqp8?nSOWSV*y1xk1veZYvkLMaFqrPxK$0ZR}AdO)2RzOjzN5=VCpq={A}o*JqRLC4kkD5YI=KYCo1fQ~|RRON!_6RY=3V9Lg9NL1pl9b0#d{(cT6Wb8a==ARP2&{;Bb1P+DZZ(_7Z1i52EFmTN;AxKf=@UbA`F{vMjE(L+bB5DvEGKpxY6=mUuqAcGA>ms({(4%&_8pODOO1_rJ2@?#jLX^Pn_r{(&xuYyCX*FnY*Y6IdBs*cneu28grQRSxODs!On6=#19znT?R5j`rYJ{g~>QYK-ljTMCE~*?(IWS#(rJLq>gNC$sZR)}gXY$x1bReS(C9?vKuI4#=wLyZNk8-0O<)-^dn$yuM84^U<EVn(*rBW9S!=QueIc={!DYV`eQ9}l>Q85HKi4Z7S+!R)KapJ*+uYFzfAF=lPDfNHESCK3TBA@9ofAIhpe#GR|x`A{kF854wB)u66_z7i|dh%40C)v$-NNTZ;v;i%t-wl*nS!obuM##fNlx{{~@fgCZcB;Bx-y_JSYvKb77AJ0+;wdWXK&d~2!5-o!uSU!w%<2YDBRy<(J2)w6$Kr!7CEzr(O<fGzl$jb1x4XsfZfF6@?2Ujth=GQX)gXTE;De*K?PP@OJtR?i)|`CSVeE*0;Q{AVBx{U=V#v~>0%?rA2XA2+sVfZv9D}KUJX(9>K1BRqLArg>%s{o*<nweK)*Ky)u5me6O~%?zF<2r=k6|3+$Ij7wtViUvo%~L+YKDV+S!+XhmIq%?LEvfNgMH@_hH8@|SB3kcdV+}*DSr;cy2{`K?Rb{~{(6B?vt?kGbhBI)3&MkSrZ2pl=Qg=-kW(j6a9UiPmm3c!G8K4TS#Bj^N%C>vN0*3KtC=-;Y&6fzYNKgwYFnHB^jy^A4v!0aeg-!ow8ikFs}!bOTj2*oA5wFlOKDK_{{>1)EHt>4aO|(M;vwoW(0Iwk7ZyATX?OsQJz-g+aG$^kg#Z0@Owx3sG?M}tGFA&MY~;8rs~%H{NhhD2Gy}|uJ`CHuZDDUaT2&SKoPCDizt(Y+QPHjYg-R*ppI2^N6D<5TkmKirq0_KEKhtDcaqkjtjb8k3<#{3VUy8+j<UV>PBSW-%euBuE3EfrUcp$7|o`oxZV3h00L1OiDohSxd6RZAi$06Mi?lr(S<epo4P`SB?l(4|~&Nf|{Ps0(aAvaq7iTi?W2tc1-0)`SR-Tp8%F&{U8T46H*HjI4%pjBhZW4~bTczi8HY*aZ0N2cmh)Gb`+K-Z>$&mf6OPFgV}DX360RAaWEN@-SLF<&3)XkO_)p7l&2V%qVp)PrfX0O?$T+7>fH?CfX!i)gT}AEv21`+>+nPqh?Jn7~;Q_%cWwgzS=Xnst|Zo|%tKBW?%T^%2a_2h3p5!e0OwOq$lfnSpSjAVsA=pT^Sn2|n%91jqtN?v!5u8H0lC4#-k_8X|6GMmRB_<1pz^wg&GTJ;+qSv`?`LQR#5!OS8Go7m6Sr2vu)iMoH9xN1%>wdunPUG`AFdlWg(V#g3!2JE84+B@to}I;9<b)*0bAP`kP(C&2}+&{DOm6A}rT49S+)#hsz_1rG@dMlS!bCt0ebnw!Q`eo4}v8T>bY3%KV9OyKDWew->B?xQc$v1M#;^{6gLdcg?#r8&qT7o!mg%(R9!svGP7a%^@^RRj#-%vHZO(*eWmSG$B0tc0Ip^E2`(Avt#&PI$zdSsyGBPR*);Y^DB~@|9p!Q>vd}W&Vs+C%<z27RLRezIdHT+)rM2Gd9qXN;`lJE5o<HWyO&Px??Lshlczmq4sL%wM_yg7Dh2FcFt>5#!PJ&?O#BwSJ5$@bpg}psJ#b!HTx;>xj~0`)~1mXpjrlhxI4*Ezn#G+jCepHR{H>HweK33bmh{8J{apW7+WS1$T)2ailKCSWgmu$qa%l;swS<hP-9>}820~@8rK*mfYjuV!f;xKf2%ZtH5#2-+>w8$@T(cT(IYNC`x`pAk|yB>XT>LpmU_CKs_y6nMWNLjrf!YR5HM$2$%;I9?1xWEL`$+!rnA?s_VvQ^RirqGpH=wc1?V<3JaAC?iN4?go>cEnsUQ3=<a2_$ygBOreAu9`()z}8q*0Lmp#ocK@>125FmNCddg2<(iUWmZOsL7B<7Vyt<t&K=u!u!M7?R$O6brel73P&8wzR-^Dl77j;GFBKJHg!Hf!XqQAqW2bWw5E&^Qj@cu3(cLIef^FG|m#osa5jJN!4>eKszf>pYenp@c+n=r$DQs{ToY-TcW?`bKM|?&ER;~V%JX$E+I}T6jG-mQyvHt?20q)5`vRhOXuCc)YKlt0)#R!C~SH~|9qdb_LEtpU=C+Aoj|oA7r7uM{C#m_KLxa0XxPjyfv%eaVF#(h5Z&ls@4S4;sk(lKOp<vMJ74@$igR}zN&b&Bs}0P7!z?;$SjJ3$T->kFC0kmABq3SF8-We2SDGJ}a<*&lz-}+mp0FcwZ})t!)SJL}-WB7=G<Lh<Vj)Ze7W2(3ZEA3dN!%>%F8v4yqe%0``8P)7pkN+faEqbdc#PpNToFdT>P(pIu{fs&Cyw++*AhmmjZR85rPXYivpvmNmD)miv3i)=f=Y(HB~VuBZ~Vr1P|&$$CJV;=RH`<9rt8NTltAf8^rtbft#)knBmZGGNL9FyLGEK!g&j9vPjdB3Pn0A`CQ`naAr^@PsFx<nZc{+$hhju^B`d2R;wKO?OE3$@Sq%7!e9s#L`6;r4G2p-32k0jH{_uGBTF<1+GQOAKh7ZFIo$PE5Nt9iCk(z}TIoY$Hf+Qv+{i|^_$wi|<yfYOh<ZKl|=si+fGCw4W@d!N`Y7GdQ<6W#4R2>Y>lk*_d78rL5`Z8fhRN6!aNJb0d32a~rOUo}7%8?gpywBOkDXPh*7ePZ=w*)>@xq1}mT&<7<3WVwon&#1qYTbR=aWCT|85efTFwfWEiz>xQ)(krG0}ja%H33`z@c=}_Yt|jWWA%23HKv`kV^iLW-XI2C3ZCiJ7&AEr?*dCKZ&?APjL<ksi>x%xm`Y`<57h_jeOJNd(Aq<dryU8p2=={$$0I7X#f2ieNM;~DQzqcNndqYd&guaM++cCA95!}fTm^|hdNPAMol5RDzmf><#}!GRv<Ot@;aH3}76jTLc08!Knrut&&Ms+U)ZGhGpr9*<9)n3Fu*#AtN{p$(9HAc`A(-{Oh&{wz0MqP^=FoIq`K6DcPz)%5+q>7Di);h>&lS%czGSqPg3PMHyoG7|W3VzA>LKozG!fxv#)nb9;TrcEo=DRNLNSqu%XzrnlZ`;!f)UaiDxawq5qQrtHrkLe?l+D!&ef(YiY4QpH;(n|m44%1CH4sCldxE+8gdU65dX6Uq9I|K2-C?>gejO|=X>Snf4+>>7M5ag^3T9X5Dv%^FWb?aDdEb(bb=QT$?2ngLKJ<1XG&T8i<P-LdBgq_j6>TBYa%<4D_rQ|qP$#>`X(r#Ddt|z^Ws{p<%79)633za%e6;z#cQM}?s~(JTD~MKr^FM78|4%Cx8A!{13))F#RlZ!Cl>xET=%!qRzqIpF~Q*lt`1Pf{auouGz;*HSxNP*36+u3t_+`ZcioQ;#hy18MSb6s(3?iQJ!^#-_x?mZE;k6t{8d5aA~bekS-G5F`@qur(pUml>4+~5_XfSUjdTRT=CvCm*7rvtfFSJ#FS(bzZ$h_VrP83<`fbir2BisG==;ye?!*(Uvb@}`Gotz}9Oy^}4w=1oHKGN>6CoVvs66+_RujhJ;#Wb$cb!C~^gmqyPOMe*x42f=hqiAd!TL0M9T4-%bWjM1dLB7`&<V9M@-RpKrRcA|&8E&0s^j(B+n@OXx>5k6l7K3bHc+8LeTc8mR-22wvG=os!<N}L&!-V{;v27^p~Gaq-7B(cJ9Ik?z?JE}FEaY9PH02*Hymdj{A)fg!M5e}9QbX;T>Wv-Cy2r>7bR0bM&qw|q4?Cye;(2kGH>{k1>zClXvr6S1JAq0J*V>C9h}m(ey}>kM+3{01%89m?-~QYK2drmVLBn8r+*4n`$df)D=X)3Jf%H)6}cU4=5YrOCj+Z^r3=D#ICS95T#;Vw>$fl$Z-6#QN0AG>xsi+xo2nrW90#GQol1qljl+GN1q}G9t1-Gj5lNy9>u5Xd39Fg=yf$ayKLZ*X*D>ur9o+E}4B6qwf6Z2%hvOU5O8soznrsV%cc)LD8n$*{wAd4yJ3fKN)SR9HbDtAO*xIIfvD6MNLvuBNbppKb%*a1Qui}?l%!PIK3zZZ4Cqjb9n7g)R=*T=0bt*Rtnx5k3!&X!-)WlCmbf{bwmr_Xaa$l8+3}C`lIknN(weXsp*dhCy3oxsYr781n%D;BF127I*-a5xTyFF7sar<lyIGag~$JUtnTpq#d1e@=#IjpsIT6S3~#Cs-ek|l7xW-O<J;cebu5jaqU)5A@cPngMKc_urI5g0uo!oeJ_D8UJ^K6K{6F0tKPH0&fk4D?rSwrN4eDr`1jkD9bRsz}AW!;*oEf9vj644FJET}{hV-p1}ILCr0L(~re;z7qxkzgB-Gk5Zt{y+`x%a#tqmu=GZ=NSQ%HETzsuw_#VYwzfyoYXC{au!1>%GIPS_f>E=Hw99Ns4ls{F`jE9uB@djj+{+jZd-%mkFiK@gMj6pI&Qq&*4Ckq|T)o6H6h{rUQpTQMjml7mb`Qbp7juQ1Gs}YnZYJoo&7$hnxLgvhFV32b^N9csy0*)P$D254p_A|F#Rc3gI(H+n@FXWuuuR5PkBp(wB1cP)wgP1j5SZ5>#7u53tG7i+Hw1xV7rl|gS3q_(i-0&_f4w!!rRyFf`UpG>1GXQY^tYN@oQ3-k>=c?q7=BC=wG!^u!LxNyLBQ?9;RsFyN!-kvKti0EK6tG!=X(S@Y#}aUtTAIjH^qjB{WFlxWi(+wN-_5XA*Eqq3q$i0wf9oA4qzKC^uavjQgB;T{*3Fa?$KD>XF1}gXJmKUx2rMCYMHz*DnI1A$*`za4kWQhgM||ihJ_|<R(v+P^Zu&BCc^rbg-u?Hg6-n2*n|<o6xqt+UX40L=pt(IJr)jDL^14z-Yu4?8Ut}{wcnVG5vSmXFcjT}1<pAcV~#S*Nd_)9M}$c|{2jw%{0;+#W>cxc<66qD;QC0Nja5nf0*DeGjOzl*-ef64z|s)60dNts>#Re}{d6;xY_^cq=U|U|;IsCd;66}~;Dx3|S=A~isOsJ##2*Qe?UlVV@_VyUTu878f*_zQDiDtXd;(?yAd<_4lx;jwhYbR#4G#wjW*%6AJ<Xeaxaz}+%as9|GuDQ6RqSQD;_*BhcE_vS<U>}yJ2}6Nx?S32P2%!o_swPJv#$88O~rhy#=G(NfDjhey_%NY`!-W`y-I1x#o)m3a1SX6jruCs>-g$)IlM9Pdoz!a?%WP3l14uY39*!H#HM31!qTksVR)Dn`g0LJgwNl<2`eg_OL9f7tdC+{D@2K~M&}DnFEr`U-B1E>IGGQbn_<_uA{n3ibN6=a)rXP5Mgk&sY0_J5mvEO_#0Ev1qAGgRWGX5pilQir3Q<4?MU`9;8{N^EIvo!S`BA<b;a|Q*)hsS5utLM76Jn`e@fg&Fr?FBu6_r+MteDh4!?Gbl{_Bdk!N>O|)DB3Xzs8_1v3Hlj5}#UB8v|+6net-N2?8flSuHGub57Zm10q;tP!ecJt%QyqY*h--0EVN5SRkz71CWfxAZ!yX$PMX|z6B(pj+KxEm$HQnst6a4ZFd~ci#~rOgyiEyDg38$h7$$=;ZO)P7ZM>pU^t+GD9li$jQwHbfQg}C1RDozOdXQWtn^oyI><oegP|Clc4|$g*4Q(200M(_`sjm3j8fJIqy-*}MzOa(LdAR9SL=iHuhvaN2u)Rtlw6=Dpk$yzWY9qgoD%$xw9<$<W+VLxrGJ$)%4%Vq5V}W8E%i8`(uzrk)a_Tt=yYlQr;PuR+W7NntPq<oDV<b`WSIS*?$%a2p_EvB>+of@7K;?Z2qAs9F8{Ho5YCTJQ9Eg+P<nI>bNJL{tZ)70Q_O2q(7sD3qownut#it0sg%$cuoGk|xg9VrJ{)kTcd}QaPUUAlv=~O>NSF2}bhk1Vv;O1a=X%O!ZJXsj|GE4_`GB~OrFqL|{pUs+pXHzX69`2ES%2MH&@cL!s#J>6TFmLw=@d%uia}~6b&5&%+LJnzv%(r}#O%LYjJ|)x=KLyWofM1E!Wd_bUZSE;8sC2PN-uQENF7G|5~I-Ptdy0~YxOAUgxH8lrNWcFCe2|c(ZeC7doQ1;DwU_ua6qTQ_Ye`2i>Y9@_k^iTZ-IM)!nJc(WzloWE4viZ%Q52T`w47j3S%X!*q%w_%4ytnRgver76?wrTi}zGK%nV@CQkxM>Nm6?L|9ZPpf*!iIXBemu?l6Ru|wC1GKTYl^om>sD*AN=P~8(C0I+}pA<cI~mryv_+|pZKR{F*As+FVgL%*t~md0GwK&mBO$l{Tg2aUm0`HZbK{SIk;Bb`p9g(mqTk!X@4(WFpx>He=x`>m&v&(ZrsF(-0!dU-{geE){kU9|Ya=(MKO@}WlLd1*QoosL#X<<;EI3KiyFEhOGdwLs>BD-BN!pHd~{vu=t@C%c_2^LSx}>-m&SK<uwU3iGAYx3z2K9r&xOlGX{-CKP1MMy6<{2?`AdM^Ei~G`=7ZT&ZwCT@5M_sOeUyi|4)yW&w?!lp^JVDdAVt#3~ZtQ=C&E#iCOv&QLmhlmZMfr%+B2s^;?>B6)o^l~=hmBM!$gGU8_LXp&~sBO|JEVq$86W}uot`jVKY%tRko8+Upd-WAwe&{r9&&yd>hX@t3AP(H_hmUhMG|HqCl9dqdxKcj_Ig~ZBGjHEHqArt+nn6rXrU^2s2F8#`_JS~)YHWqv`O9d1K14TIv5|R&(sjGgSzH|cDq=7EaQY9Acl#basVeLS69iC8HYlBzBq`o*S)TB|HusD~Ct7~ye@Ns7B;BZMC9IO!>;Ny&Ad2uSo7JC#^`8WLA!J#=g^au{qTaIOEuBgWH=E?$r^RL$2ZfhYX;{46p&>sf`qzCY@-0a_cJ-^nLbdngI@1HDlPe`^bnT*U|)UugxL-9u5^Ymmh>hH~b>==jvVK9?J%*S+7K8<%XaxDT&A|<h>dv6<KHn7u7ZlswhZn~NGZf9hgH@%4^@5x8SJfu%B+4gxlp?pi-d&+p<cck9sOH9gXCxjT48z&s2{L3XK{c>tqZ{H;;?Ec(dBP2*z+?kApWr>qJx<^dz<sh7}NBOuCCS|{;R;pJj&zHH7kY7z)+Me$%ZD~>A^6Q%qX>|kadvrQy!I#-zpT3h0&Rj(+Y5&P4nuJl>Df?$-VoZq9{%N(1&hPh<%1-mG$Es50xmmP`78UF1K0C67UwDSGj-1gnu2Ay3eU+zSeE(noJRW;=zF>?F>5H$rzet~i@v4utjCR8L(Zcw)X(#;e{dufqhaW5JqXa^(m_yw|AJSJ{x9{|!3S-qWQlBt>M(Xm46P6q+=*7d{BO#ghEG3J@1AYM3=Gtr~ior~e<dKvd{Vk;Qsc3mOpAnw?6&Dt@GYZ0R#iBAX8XvxiH%d@4^@>>|{n}q2dpP=}Jt;>F!|YcW#C+b^G&#cNx7<_))g=-hpPZYa6v=9mbIP95d6iQYRZNH_<5eC`2(84!%MxgF?HFz_pA$xA55QvuC-4%HAtKdR6jpp2-kk?vJs*$bDK}I-u^8G8Z=<kd$FKv8bXLsWY=WWoe0Zb)BmAdvKKk6RM@kSSS93cW&E;HeGBIyJ7k_wEbjI)4Ha0Fbk$y7$<w@~DaxTe|cqvK+WHjFbI-~E%<f(gLdH@TwJgz<NUd$Isj;@AV+eo(0Epd2a$yg`)qbC%yV=_biX})*ca7r506vegSc6x+k1e55k^f;Tx7QztWp@5QGx?Grl<f3MdBT|WKNTf{@8I3lrM2||m=03Jf^SHQuA##yMn-*a%NpvxCcSO3}iG*?~oH2U;Ki2&CVYeKF)WQknWH$;~@v<-&4DCvLhj153@k>l3Ug9l~tOHLAGXc4_Dglb9qSn1eAeMEFG!}@JITB{lq59_?ZpK;cNF6f#el<sHb7P7A6741E9fcmsAGrtPBVc6xdyGKtXjDQZ-?Nn!1*Dot%@&JA1Y(Iov<C`TE&)nqL8pM6s3KkT=%PgzcS0J0002OxGf1PpB#ec^emL=c^QWWe#0HK?bgO$~2CtjZ$=<e|#h1$_pBg_g(rI-j-&0L>DPB(kmWOmjB&oR+O~wVYKN*tAh(sb5L2NR)EJEU)tK5B;Uv~>-_dRbM563fU-&}Df8;v(~VN(#eA6ls`mt(Py!sDrACSkT&7MG{owuw3KziG}~wi#91wavG->T=v6F+tbOumfj&9!iMo446t-9z0wi4<0Vk<T$Dk&cnNm|2E91ad$Jh?tBnHV^OMU;!fE0u!n-ZQ}lNAeN0iEm`J3H>kH|!nJ`wyS!b>@kjpG)0}QyA35)@gv$(oI7sztadufizC1chQL1I-10)0Z42{&>eEidhDOzP<1;Haz-_w)I%bzLZPOu0y-XQ6n<9ig#0pogfmSIQ}x0RRB>0K-5492^mdB=T@P7)z2MP?R5(0?L%iPes%)9Zym`#7M>=z>HC300aiWAOHY*B&z)Y@%nP22pJ9nG48di3T_#K2mO0^gg3CYV@F<QZx~oI7I$Pdwx6U3%=&lqSr(;SLNi*ji<*$)Lk<l_Oo0;4T_Y5irfHc1@G^hg<d;fach3iJt}(RX+wI9yK`hA`ubv~XiWXW&&!M}D!tuaojdDZBwcCal>!P55*|9&L+9>P(eY2PwYs}>!bR`grVsUiycFlOrYeE?rypWH43<!iDYz!0(G%Vsq70Ugod$ew>-HstZ_&%Gla5>-z<X-%`f4pu!iCsTR|Dyt<TWmeW^l@EkykZ4Bbb&~0`GKTC3_c3sOjKLX#6ob7;w2XWPHDVGxL0&eFBkvVBWLwQ^2xO}dv>gYz5ln7#aD;LX1`$4Ke+hCR{n#L^!WVWO%!;1!+n(OGpXo-nh>vDLJz_PMiIh%s|xiuK5H3DHkK#R3_T?zcOySzSf^Yf`=xTAjms`uvAC4*J#y+BKg66;EPC2L#;K{<lfeHA<9ftnYb@T9krc`!U4vi#lPXfs>J#DNJk`|HTd-8p4G&OxNX|Y<nhz)=f$ZSljO+XKGlXV+Ny<?_S~u(4ugf#{FDf7Tpl%8A!FjcS;7<2+5xD$YeIs}bPnB`JHAMk@0P+d`M|zhH0>#aVm{7TWZ@*Mz0{nv;&!`cGI`n%u5T`VMy$?sEuQHC*ecMvBRe*U3ZI<&kDB0;;CA;)M8Q*lQr`twP28M~1D)d*Z1SWLum>XemZT=wjQ)$)GxL)RhGi)wC6?r<9;yW+_#kPHzJ{c;G=yvbuGa!FaxvF%AAFg`WVeeh5BEM#yexl#vdB2nxUWJaMdB1=wNph>^q{<SFM}{zVyr>C4Jxk=j38ktGrS~$LhMGkiP9i4U=N;R)2c{eV@g$8{#1n>AJbrFdB)rK?Z&3L+TOH5|!|hrt^TXIL1%4cjvU;b!+rl_sR1mpPxpC9?Mr8G!yen1d3)j;?wa&no7>X?D)65sV{~Ye<qXP56B1pv#(jO%RFwha~Aa*_|CO9DQfW<!GtUIEg9k9UXPn=NYT<(DK_QMVkj02_^EeGmcbPngl251&^V$POh1DEgm4k2k@p07&;$Ac2Uzp-TcQ-w$d-<S4oOQ-3Ds7)}QO(u7y14m~CLWv}Z!<C6|W#kBwoaigzAbwML1f#dYLv4k5>(<n18V^yxnf1}CwUTMoS`Ga;R)w*b!{a|1^0X>qN40A7Wvz->$iBSRs`HlStC#(Wr36q5f5a@SE<it%4W^N^R}Uh;3}gC2WcVco`TL;plJ4NI3#9x7@|&zMy-cc4a$D3&I5!i~T^PNxoVG6gI+eoc5L1{FK2R29!4%F%!QTam?W$*DOb9STQv{^J7?Bxk0j^G)vi#Ne&twQ?8lRNsyE!6-7mY!*<c;^Kho1Jc)eoyt&D2A~4CNAQ(3$^fs%}>mA5f5r;-s@n1%z<>$W|IsSOe71Xq1b6Ql1CG+y)k$h|RWK`3KG1ruSEU=Sr*nSEbL1%k0Fh&bBgsD8O<X+FFP538#~rgip5Gp$|(JgF5{qLvh`nxHZ(i(ym6%4j{J0TImI<PXVEvp<>r?h8GtL#qw8?%+eF41>yx-VHC(7MHbVa013SkFIlqb=d6}k!U<)_T7xuh1huH`MbYntu5fYe2;at=8oa-URYWyT-dfO-fQhJX?JUnm57HWO#4Rkkp&PoxJ^?<|10bvWYJ5~*<EA>>9p;5P8E}kIg@ajq^IV{ms2{;Jd;}Q3aAmIL)KKemTyd0*B@|c36T$<g!~Ft|JBKi7B!NF@ZF_U=6r;KPNuqb)P9ix<JJf?1lOzXi4pW}77*O9>ob(5YhSeinTI9>_F829?Z>50%8B80K#zvy@WfkP_5l@8Nn{NlRVl=~Th)R7Dt2mkhkWx56{g8IVn66nYRh>JwGsc|sjn*SoK3vrOIdZj74E13+sUlPKSK104pDG;xCdlEt&6WtSIRC{B)=0B;d6Yy~U>LT<E#OlWU>Em91sdApz>63OlgK(=e`U=cc_ndzl)tFP?=0%13b-lSYKH4>LWH;>>4VS){+y>C7g9kJBh>y=L;gt>X}bikHT>vI({I7R0>pR(a|*rY6OGbQ+2<@1pX6}3Y5}5Qg}tU48~YxR>Oi>SFN29*FU-|QDUyj<g?5(xdWPH#7rHYx_!6)Axv?)k!1F+OmK&o!Yd0YfJU%j%kMW(z`^_+@TZLy^<iAW~4m5H&6%CR~`>F`*<6w0-eovL21zIUfw9;Cci*C-<2jnM(ew1;jn@>hSL#8cpgRHjETPfJ)3jwk-RJ#Ewa456ndH#R>JxH4ZhB1qiO)<+?1&=~4KI>6}#s<OD+t<n|`K+}3Y>+b1?>wwGpbRwFY2vnN2%JJk0cvbWu&GGL({U`5b{zbR*FO5?8x)p9%zbVOTcR5<mw@7Jf8#wtEh1$jH$abTu23nm3b;emVuCq?t0S8?#z?KMz+)dZ8f|A}wZTrXqzdH;YzsWy;YqygsU*9fx1B2;$XyDXUnQtM(ca!URBF2zrd3SQmSBu%kGc2q@ky%v8VUp{R7(J`O%9f3fiAl}0I1CniR_YLyoZQ!wUxHVW^cHAuyhDqvDyRG8(er(>z6~tqGGo;VC-IZ_=Av**i(7Hr(gaK!m9yvUtC;#jB6Dc&q8_MORB*xoZ2gw<_lbxr#K3|NFkaxn+#m6(Jy5j=dz&xoN6?rk_G+O4HD>OZEA708YocN*fBxd3Y8_*fq<H{R<*4pyPmMQ(e-=2h37g>g_EpWrnr9X^DN&=Ddh;5wBy%%0qt5aq9*x4HCkRZC^DC<kvmnH^4v%VR>2y=lPU1_%FVk<Igm}?d>?D^)Xq%VGyCDV?aKC|yiGF-%cS*|s_M7O4Kz6d#4P6n`EnsjRiBc;UrUq2|1>o&zBn`OfkucC%qS4+%|0{`_@F6Zwtu|$dOcGB+$%F&-@Sb1MLO<Sq`m=_uuT7gqP3EwR-B(JP#do7%<lqA%NuIK^hE3?bbU(2d8nEfqyRjXm<1V_nVqF4GL-<|(4Ajmt&3n{NIJBUw(^oFi^E(?G6Tl-%KL?jNLA*mTBY?3j`b(MM-!1i_9%Aw0V3H!#APd(UQeiF(7%}W;Z~9nRw!R)OLI0hGYdEG%zD0jbGE=<MI-o0)N>vV)TmO%8mPx7A;PypBe`$(aH=i~0_R-XEVLM8L1Z!bY@T_Y;I_jSAK5k@g7FH%bE5HpP~s1k%oi*6$PA}&e%7y1Umo5h*G8}44VCYheV>x755(@;?0{d>aO$D5Ali%p9e;Ovnp-bCBxt(d>cY^>HumIXo8i995@2(B*osrzg%ojyy2B^@-@^4UO@t*<sRa_6-&-MW;X(`X^%C{dHe(l;lxs8o?(<)@rJ2AQjDufXHcSrHvq8(mD7{S@1KzUE%xD%BQ>p>MGgyr?AjfQVh{V5EhVUzZmMd)X0&m=wVj4Q;a}?CRFM-aXyB_O6CJSg0sSrUIbWDF*U92GiUU$Ln&VlNX+M4!uH9ew8h~Bhr(!5WL6ews$6ekgS5b0U)G#6uN*3zS3Go#vmlhJ`wo<%uV=uA#s%ReT@nVPH^*xWOeOt`axcc0FLL#g6qjX%z+-~x`ET;IlCTdQ*sN)n3EB+qeR&ptnkEDf{@Hwvh(J(ZqR83vJG7$B76XmO1q(C_3D?~%&@x4!5P$PPClq(xxTGjg5elq0yv{o?4{FToZZ4BNAlell+f1Mj#%&{Y#$)?2?Mk1W|nSQbxd<`s%GI+CPEI7Mn`j5;B!{(mIL&PdY^<hUXMohmFieN<LszH=#p)^_|R&HEzQl1{t>+<fTO5d5b2LnEbH0(5n_bN;^WqM19hjKJOq<WwGy6pWBCPhTjuiC7~NksY7Fw$!qCUHie<+3uShdU`bK`ufm+EK67|h@Po`kVvTEj4b}RrymFpgThfegqbKhcDP$W@yHs~y#4?oC(v)bHSN0gRMyst+A%_4`R2LWWpNFb&Jdpiih`+umQ~G@kNfPWgaRAj=^O8bJGLOpbDTB?6WOc`(*?2P-b#Jo%rtVQnRkK=e99t+a*$pg%X25Vo3TC<+TH&v1hY1T7!TUDMA*(-5gJPA``9ZTL;H!-XfCyd1IwYX1)$-t&Q0tYmoQL$R<fUXE%uimmVYuw9Ke0BdgY|cZ_D@-AVhi4Dg5P3bUd%B-JZ}Uy$VQ^%=||ZOQj#yBJAUwe8&IfHUWEk>FD2f5!WzJy)iy=?W{$CBIt3O2h2~izXCs+!)nBsjkf1O_d9MVIGNKXxi7~uZuEJ&eCDL$m0jrha5yOBH2j2S1dzl6ACCxYl6(%#sAZhMaDo~yntjooG+ae|k0d3SIXo>n+@X|zH&7#i7(w)ggfq|gPn6ULNH}fd?9o@gq_7o#*#_{-c-oSw+Ysq3DTcsmt{8{h0U}vObR3Ot<bbUW7wp^mV<>OuVKg8G(fhLYFZAN<*%Rg)_meC@Dac=XHYW`_e(=n~KoLJf+9V)N7l`RZhC@uK+>4Mo&FcrD2OEraz!6Xg+74HXjd127+@^4-n{9V44!#O$9F9&I$Y+fl6vZ->q<J$Y$e~}eIm|wI5=3{qgkl~*RrFX)3gpl_IcHr>U?yz>d6#7)edsxlJ{k_Ozv3OYA?AhqxtAKuUiOH0@(8%Nul9J7{li1e<;(^>$wZsp?4qO*?u<Su1F6ZmBp0Lvo+)w9c?rb&F)R|WP(*ZkQ6R9RkPhXptnK@chfSOqD~Vn9EG_WTOU^Ehy}Tai8Uf|^lty9Z($njq=V7%eR<Dt3F<D!S6^KW;M-c#jl3ok6CN7}fhpRO6^g&o5N$#+7uQ?`Uvh<$FWaJk2DOR&ZXQ7Ty$ROjhNFtG)A;M>JW(eb&FD<aM%n=qrrYG?@XJJxcBo=@nRD_fe^uzhe%$0erGygu_$7gz=D^6pROS$=sV$8oE8X04g=a<iD2sU6aeJ&@k4yE+1=r3G$vq=*=TrYIR$u~I%qd3t4@=;r)EjAT{M&eQf<or3}(NUO{lvA@gyR#1K`yEQc=Cj`_BBvqm1ltFE{h{4D9Q})hSMF>=QzDl@$U$4boSKj*JsxaOVg^?;ck>!#GP{?n1iSm4Kpt%789X3?rsVoRol6JHjy4$}jKlWF6$6G2C3N}a&n!ch|4UtK2-`N{0~RDdg6QMhSQtyW$RWm%mjrI_r&4F%OiaiM28Dusk-r2?(zn*JRwHvr2vd&C;Ke|cG&@{Q4P#RFj4_!d7ZhR$S_(~o9fLnXPoztf#qxX67=x!SuYDsCEsLtU0(oE~HrtJ_&E(NN2{Fm(>xj$h*G0m&%QHa?NqPnson-inbe8!AuK?ma*e<~4L->)S!}aT=v!dH(;jIg73n2j69zV_+(#;)jwaAdfCLL}5+{4^A6#`PGXfDCL*IOfcmN#U$g;nf8^PHGjjGv`kIHxhnc`8W3UNj&hYi5RL$8*ze)y+H}Qd?4{_a*>dqz#dW$8yAIh4FVzQH}krmgE7VaZ=Mx!rD_Z)XD2+@G=&hl?v6o%_u6n1*R;5V>ow7D$>|R5zzjmLp$4QLCx*0P|ef^as~x5`{Ea@rn)WXF#9pef6+sG@CH;pvmN=0-6{~x?+m#N0fwHP>>?P=|L>HH%*i@~6*Tm}XrRT@>nHypwwv=&?IzhU;hqeG0(ut>*Dy{3z6`|1TWNb{eeBQ(-Sf4+%1mZi&{_67ptwvZ1jY+x9K=E|WC!hqsEw#JD(n>Gp7}{NUj48p2v$?J7nA7L+~x1m&N!qg6a*dG1zxIH1HfRL;@u(O0FC^?PTX3y{*3TX&a{|9lLVB0#1YbtVK!zktwc>^ukD!wP?+||*(Q{LIKVxu(*MK_?bweYYi8=(%-Jew(5>sl>@b8}!J*gprr0PSSlNy*Escqj{gQIWC$I+32vCRHo?aW)N7`^0Q3x;u!GHZ~83m$o!?8vnZ2&zRP2n`Y<!l@q(uM;uA~1Ufm-USupOgdz!0QW`=kv`Tc!HT+J6M8u+ukm%zU45#91Pp?c=}tiw*TRa=PFd{WVGbICxUm>?GP|L9-L;cy9ur?5oj6l6cRC<ddBgsRn=IN_%woTN?txRp$xe`!~k^VP@?o6qwO;-Je@2{G9skepvmFdqDFEQe*UgH;xh^_hgTnWuEHS7O1Ul7_K=^l$o*5f3LvY29za?<=uxxoE6OReXe?fA>|wy!ZTMW=ykwPdT!jekgYNBpy78j&Mm5))$xX)C2(%yCX%&)58Kv6tpHc#p2RmQP|9=Dr=T?TN|MZ3#l9IQ6hBL|+TV4!y8si#-quLfHkw4p3vXyOu?U1NDGj?(~Ef|mx>558xYp;zUlH)LM2tQl|d|h_?p$?W<7D@c*htM~GhkedE#xQ7ONSKg8Ff?s#r6Z!F4~PgGYb-mytocp+k@xzIx;2Cu`OCJ(kKJQ8-yl^kR+Z|Huw<B!YH?c!s6FbX$FVU~f>{`yYEcvM?qZ7?sD=YIgOzI3>rhst>ZGlOe>xq2JfnxD9kaBTozWu13*`mZmj`*-nrT#^!%zgu^cdr9>KLS{FuJaW<BW3E0w(_VMYww$G{Vi!Ej&c*7EP22kIZf$lR8)9!BVBkM1nJYn=7CkK>vk(iW)ZCu+Mj}k%=B=67q=$Mu5q7<;SDY-LayDQ2=Cg0wBjgqf4k*y=QdH?;+hGa~|yN0U%fY)tH|}?hHK`QD@mRsmQwIj(n8()AvoaOW7G*tmN#N=Yeg<^az*rlVN8R=VN1_JC>7><#_Ae1--+<+bB#B(a$h#Phngdp67f$r`oPHzwcX&jo5Z+!BXwtI?{p^cfK8_wVa}m0;I?HQ#{(IriQDob|9;71YdT^8WiLTqo>pYkw;f5dL+@1iS|)jJXQ^+J`)wUX);E)7Tjh0AIxK>D(IJxQne#*9R<u~BH37xVqaH-w&QBQJRE+#Smv4^quQFNgL3pcf=N~1q)(V8hJ%mgZ0eDq<cqz3%bCNNwT4unmF`8{qoW85+vx_OTMICo5M4Sa(#`;F;cLVik#fL5l4{)>MwY>-vV}y_b_Tw{w0!3sB)v&G_~*zDa#OD-U_#5-KN4LG@#r=3sVW$;!$?-UsA;Idke4=+h<zNya{os4-%UHlV4ubf7t)5RZ@2|07h-xxbRhu^Yw)6#u;u}GeN+zpxTSS<=K4Gh=0_+4*9qUkHp|!F9$G;<zP-1awRkD0L?UWJ7nn8ST4BU*(g!BggF*vl$pZVZ9s*`^3@#<9>-PoT;z8l)(0c(2lBbD!z5$d=F?WaB@BkF)5~K#3wNRMj?N;5pvwVc#bSm1poe--VbzLYd&QH#dt4dnIpWNVs(vFj}0R{O>)AVY+ij*?E2#yH8TzIp>L!I4mO&2c1wB|f1O?9yv)wNj7hwBBznzmtR8O*1>74}5vZGeb-n}m9K^WoCSR4&pYZs40UTZD6<<$$>qek-q2b}a4{kU2$Kl8eV`(QG*#TRNi1%&Q{4R!RQf2HOK0J-r-%VdL{(%;f=C&|&s*8NMXsQQ{vOWqDXnZ7{{nM8i?pGkXX%f<12&7F{TBbEx9rYF}D|C?32BtG@I<s!~96tEX@)FutP;-0!bxMR4sAY=_`FSDtm|A|LYHa^oNeBd{!vrVNA6DP!<sz;@@MmHcH4TE#7vzY&_A5n9<AJ!Ehu7+j7Rl1$GqFgpuOgKfbyvvUx%NZ3fXAV7;Yp$)qc_P5`lb8C;VOIt5Qd-N9q7a0`S;IN?Ye-EuT;=J!l#*6SfSKO8YY6u21$g&q7z9Z`b%@9*~A_C)K#R(~ZXwMOKVms&mQ-weRked(yxWGjR2)ltWEk#b~<xnA^8)m=!zZZrYzME2k&)0?rDv2!?jiYU5rNP)>!%|$fQLUWs1PRuBC);1M@6<x@3b`b*js~h4T(z4)E&~4GUM1c8D<Je$a6!aFTFiF~f+L9!y7c%%0QiuFq~*|&4nNnr!S$|DbZv`6#D=6<vL{Kv?l{*<@>0M)eKv3YA?Yvdi5}^0j>8WxNqvZ{oJ^Oz8Tv=sPRE&82w#d%!h)v|3o7}S_HjQ>!ln8DIpgM~S`R@VE!5@D5*(9uPAP~@8%NOHJ#6u+sCau%p#g?7jLV={#G8S((!y#p5Vk55ZM&o;A!v@V7WbSE;lMchO;;9A93Lch0k?zx>q9~^6@iTACAj|TFXUAoL|*J_!o2zC<-;k{PYEPOqXQNR>ZEwl9DbL&xo|by1#@f#5#i0XaI+*b@3*AN1l$yEvGi#{lI*ig?lxZ5|7i3aaqa-m4k#mqe4`JO<Uv(N+l0#ORAmpL)K9tCcdXU2#EncbLDjjonjX98ti9*^P3%WeEV$#*?&Bq9b|4QViHL5C`u?`w*Wc+~`1CSS<3e{hiAQ%(3UwcavAHMUIpSZah^z&%O&#T}1O@x+RX%hu5TEdn(*L@OEz)1I5vFB5iv>B;eHO^J39vvXe5GAlI+gef{u|;J03)syetUpSZ3f)z=p>U+k>gu}wxAmISs-9J#sAOKn7QCKbg|p912vQl_uCua!EY{upq+!65gasO{NVO*nzY27?Gf~wQccNLJ8;G2TnKhLQPz#BlM|pa2}gP{>*;!PQvnizC8W2mLnhcJ?GkE$ax~~tQT0+10&m6+Wm_C(9HOZMh7l0}ko5(FST#$>@4*k}OPT@?kH%M=u6q8$+F&G4e6>M;3Gr4z)e~@0Q<)FRKEXONjThB@fpDS?0TijFozQ>I4c@DvBFbqh&)}-Twi@U%r>uf;l*|pXBF8MQBFaC^uS_JiO)p<#*`Le4Zv#i&eu|Dcf3P(&CyZ&_n5+FA(O#gp=jd{P6MbZjgRaGek=tH_A*Tx$c1Hi2FVR)Pmw)ipO&Lli>aK`m9O!Q^+8U%T3@$>Q`_MSn6XF^ubs83&SzUU<p#Z!$MBv%P75iQGx0?=&#aO8O9}|#3=S?2SwExBNK|>7R+`jZ5CX6lNc%;Mh4}u<pC?<wQY6^9c02rB5AdN?zNJ7s9Dm)3Rr`A3g4E?;bSCi_Mxw0<{75K*Z$|e7flYsW+AkDurgVB?bDyw8M4#&^h_}2Q3&>@p(kaMtTUP*W%L*UlqjwrY^HhS{p8l7~M@?_ywGi+62<pQmt)aEbmtIGN9B$2?f9%7PjJmK|8M!s$9_r|*;Ru?Ghz-ye89;O?y?%=8&m+PE@F}fv6gZx6-SvW%1UWq4B6MQ&j$-kmSKijz!Lu^5EX5$&QQMrh^Y*%%(LEVK(8>K4%AF6pF!w=<2>fb!Pxdj!xglHOsq{bt4=0t~=BJ3PlSRP5BY_}B}E)wy}wZ&Vr+xt4uGsDq4|DPhryC_^qq(#HJcqbkNt^Wkb7=ML!dJ;L?!4mLjV$L=oWeFu8(BF`J>)Sed77jLTx?JaV5F37J1x1Pp2uVJb!!RX*MwMiLl%3qC&4EpI=a?rnBPA02&Vq!8H$vU@s03Y`)4GBRW;G01`z)oFNkb~cOL@e%=mScVf_u(VC0ge{R!))Z14?#>39IgFd#(Hg05h`Y!71LrG}Y+&o=J^4zUrz$8{`j$eFy8cNV0Z6BQ^$wyZ2VG!>|e%<5`-Tr{LFG3ZQE}d<qdI_56<7bJ?HKu%<XcWqj=+r>?y!OAqPrdnTch!~+7>j<6$hGC-xnn1r7#6~I7>W|M%dQlkF{N!(S1%FL*q<ZHF7(!4PGxu33d^i349D<2{|gOlKu5^lxOaII84SIcH<F~T{Y6dK%KTh6i)je70n_EliXbD4C0a2)0g{Yt1OgLV@{4znS@O|3YGu3@>^4L}2@W40$Wcx4A|R4OjW1sVg?G6ulx3ew4m?Kqk)?_}<P931Dms?yHW2}K;dXNwfvZrGL^mCL+8A#9uKQ1m<4j(kW06SWGWkpI|T+erpN58!Z-F+6lAUVWkZJ!!ACLFB!I>RLnn6?-*h7yquE_w-3A#x*qw9PP!5pSH-<Xi6?w!|0Mpx#u!k9{NnLRe1Oh02aZ;1HcOV>qsQpOEN=SD=kDzRhF2V&>r2CLt9mFFo`tDh8FejCvlqBrnJyr|E@z@=5v;E8DG37$}4Z2;5oo^oto9ys)JJg;Z5T^e3BxV)%{=hAk5;dF+4#?*0_4y&S07YW?5?S;39=!2ywJWRqex$y9V)zi(f;!@4*D7rQ||&wB(MO;;qk|zYbC8NeaHTNcEDiAcU*IZgS6#<|K~Ms!#@%o}+@N^TyZpY}kD3moT%MRSt53++Ud<)PgCN78cZ&QA`=9sXacjqci(sbF@j@L>gTb0Q9&JK$IZ0|Lmyw>08`@4gn#G&`irkj+%ze-;vrkhT<MlDKUBlEa}HymuP9=A5alBM}`%CcFUPHV)G`gOYLBkOT!@|ndaS~bu(mqSRl=tOy@zAInMS1rB`Drs4uX_o_>30bV*tQL%-@GNZAWF?~(}@ky-no5K>^EqHEP(CQ>Y4b_P!@@b+_qDrknecpXk*?uwgHVJ^C9-v4hV!X~i<c}4q&S6eWR0kFF{jop`%bhZUCxBo$Abo47V2Qm7^UVuF_K_scE8)KrFn8uc^O6-16Yhm;X1-SDZ6|qR^x*jt$1uznd3D;UadC_xmOFdIr!#CGZr@he&0nNbBbUZId&uK|-+Q_7&fTzr-r1z}GP0;~IYPH{bsp`^u>>@ayekBtS2X$Pz(_=D<ji^e-u4#xDP>RQn*YZ!BeJ^C*D)rpjyjUB(6y`qVklj8$DdcIvCri-ljdIg`R`#q427Rl()}1a?LyrPB27q_tIVl+wSX7eAsOkqxC`k>GWr#hBam7_M!O^%L?q(3ftZV^Fi;P{3dLRM*9Sb#Z!;jk-Hvs0RWEaV=l@bay&C*c627j7gh-!wkc)4u$Go3Nm0`mY1Q5^2mlhzM^PB}`gg!P%A*5r)Q!>&Q>vnMUIkc|Fud7t3or`|JY#ZG|wn<gBAWK<=L(%Ky(*pQo*8A?@*L^GZ$_QvYhd%@x}asTq!42BheRR`C{q-qBLDBy>ddXGC8QPwF>T53WCLBtRM7s83K((+~@moC<stvj+6)$)b`MDWYA7@<7=6cho1hkR=#LzBye7odhiixBkhWnjDC7Jw!Wc`hgv6&XoHRj-*jlN?!~Mich4PS<>SpS3};m>lr*5Yu{dF(o%+OW#xTF)5n9+?{^pxsr_!(`50Ym>c$=AqD#SOFG5Dol>=d%=@frFt1Q4ok2z^D5qFqfwhyc)SL4Jj`-BJ5X^x*_}n;yjFJk}@O4+if#|ZbXi2p7AhYll-}Ey@1nEqx)(q9&>pU*1OE$LF_$7o~9_dlMrflhLRrq?JbHSZnW9|U?#yKN6O=>0bC*eI24q(f^^`COp7YOCPDi70n8=n1y)*c|Z0Or^{<+oD0`e_Y?UKsEHZzK^-vml3UBY`>o>xdjGXJipmI1ytjGK!4Gts22fZG4YKfH{K*A;8#e()Z=v031>=$@|*gyY2?__9q%RNX1A}cmDOPGY4uC;wToaj+!o3f4U!BPZ-AyikBL^cF><n8Hhq+`wC!6suGDxpE)FjP|3F8vYI%fEX`q)+@g^jxp|tvQKDpomS!kR2ze%X6VeYz=EM$`)=DT!#nhxgyx=m83)o~O;z}%m)#1z+P^^RqsJ2neLo^UkX6p``t9#G@L%TlGmOpuI>_^CR560b7*1I@W9BF5i2roSzW{6i7;_@XyJ&S4Ot%NVWO6aHdEMWCj5((semAG#REHMLCa`w2h)|;O@PCoKxU8AAzdnQuK529yL?y+0IgZE6bKRPa&sPSC_G(qm`uJ}<+m2;iPCS+x>j}=;&c;S~)2!O;UDj7NJRf$9YhaX>iM>7m1Cz#_Pl7B1y#)QcLTYimHZnap5^X){$CffXsoDIb&S+#>f^kBd)Ogq%fs^R9hlcc8kfZ6sTZ>Tfq-#GKFZJ@qQQmd+4esjYB<E6!k2a}H-mK=*}<XW+!+o-stj1MRUe*in7v@dpENPZ3>dCn7VigY+Ex)d3{ppZ4f_=78omZ>EWI_3)_6Fe9Iigu(cNl0OrdaBkp0s|P(=e{;88h8Rcy|b3f^3EiSOY7K)EG3ZWdO>{lVC1&vqZY-MiFyZmZM5BG8P%!2Wj0P8mXVX}XyY5}Rmpevh|Gx^&640S-EFPgv7C}-;kvY-k`qlgn#!F(B%)Fu295*hJqP%J2}V9=gIv=qUSPJ?e-diVrvrl(R63`5?O5;DF*PJKi*@pS_Lv?W4w#Wf$G{5B?BE8#KQ9Dr*Qq!s*kI6v!2|}vDY0&KH2!i?I+{dMB-BV{lywFQ0G6x2!N}L3WE*lLiPc`&#)OHt%{CW$g9fO<xFW^Gng7kWe_d><YS8Ip<H8^LZm1Rz&zi!{8=Y=SiLF4e4=+rWMpnI8%@7gBXk6u+Os~R3IF<R)8NMe{OZE1D5fKKs?|Mg#I<Yb<dAjuM<IXYhs_wLTL(h->8+UG!gwl};9Yh1}H6J+04`Z%4tS~}2yqkxTl}{dL-jez#*h4U`9pj{a(Fz!Pg7hsf#Gl0-9TWHOA(kV|kvo<u-8!HM7r-{f#|AfD@lkGm_FM}WzxGq{(qU|mf9?8njDG-E)``v-M24d-1tVVzEmPYYMPzzZk`89hJ(?cWyhP7`zu3>Kwt!A{lCLL1>CgGOn~?+2O;$2^8@Ba+hkB#C2{wewdH<#j&L?r~hreZnKF`N|uRkz<{f^&uPx1=F>np$^uZUdYTbU9Ab~x%`M#@1d*<g}wZ^0xw6$3;liLjxgDKF>F{mm(fxDrYsY5x9;CUzzo+U;fBEo^!Ur8UIB=1qf%7zK$Ad1A?Oh6k(pakvS1DJFU$fq;rNq_&x4SA-(^wz(bFa!8VoB+Hd%6nPaQj;#s}c@Kn03I#<?gl(DU02@n0ep;A7!JM=lfPUQ9@v4~`9@JIAq8w2P$4|!OJYX)}x+^2Q;)xSWGKq)Xng3F>(Ithk&;u-*{z`oaAK}d_`Byg(li@YW!Ik@?lA+-IEpO1bpPHZ;>yLzW)=(Hl&+~$7zrl(#*Ay}ZBr9gZ@R0*s8QA?yD23>CQsgXYaST~W20Mo))=*G3{2nlZ^)M94#a`(_%r7Ky0U`FimgX^}4(l8{8Ikd_^)M#DT|tU6XgU5f6R(@v&9){CGpIBjMUH$|=hAa%0_-=aVa+^)*FR38$-EJApm^dH!0U7Mr@r5at{lgsxQp=IntVGu{FfnPtW#h^i{YlGU{j;pNerG1Y0d?2<=>3zT8WRJb1m#u-T0t_K{dIRIZ9aQ8q*xkR`X22F)#(H?p9)@orOq3SIEUutH!B|FfM~b;7ryO+6qxcFB}iw2Di59kvUdgut`R9Q0$s1fa!{tsDCbP>{m{Yc%lyH;mLgqNumV0UXYQ+Gg=uvr5RZvn%D89WC^9wn%z6tq1<vIONyTCEEb*Y)&MCW1*FcnJ5yWHqK`J7hX8{f|IKm=)5oYNYO{Y2gEv2cGi6*eI;t9Be}d>m{$f-%za<PbR)Up>kS{ku5E9klZnmRws$&}uopFXg4^ctqzC_9%OS#r2K_~NO5vIm53xSZ=zN?4UQRsAhGjrsIcew_`Uk)=iJeseDG*J-tc1tD)#%~z%(K+4=2Oya|Kk^~C+>Git%K6JD@66Z~u*1f1`A{~}0wi`q(`M(qfDhnA6<><<0OJih!0}h<H_Tnujb|d%qaeW?f8Jl#*Bg_VUwp9#iY|PmPvsHEZ;G*OP7x=VyVX2TQ3%gOs>QGF#(2qT=9zX;l~N47y8P|DC65@!@=(Kn4iAEVMzWAyycuywQXC;Zw6P6$Tj<8u6#Sgh{boYHN4EiOviA&t=JAH#p-kgzASLzSrXG!c2<m3F?Q{0_f!|+Ho8N}xbi9eTDYnU8#qK|Hav+b<<+JX4n;6qJ!T`~2A_l>C^>sH{#xHB#2ZfZ(I1cb;qS(?FCp$QXiqs*s1_+!w07$6?a78gh+eT%`Ijvz^REM;601CRCm%~tD!}^X>JN;MDwc5u|NE7|WxUf~m-=H8g<}_-7;GcU64XCSihg#tgFbE`bv_`SLR;t4k)~<(~Z60Ri)>_L(DWp_;7D{!0<~5Ydoyctr+dH*9u4kkcJ#dy13bvtVzZ2P1Y_zV>Lti2RIZy?pEH*&li4q6kgp>N@Qi1Rj?PsJVvT*|iAfcZnCh<{i%YIPW;_}>fbc(I<qT&(LUaoS;rmE5o5$9n=ur%$wKv*E`F6}>I+D?lD9wNo8YACX84?a<3<qU@&a8X>5tlvbT7vhvs<t-Wu42K9`ry1grlv7_W*}Jy70Z@d>30p35Jcub&y?%*RciK^aOrX}?4q8c73>;<6A|U{2kh;tfR&P`QbT$3R8EbvM@BF%Mg#Z_z$BLt8(<zB|A>`YH`<O`XGg(CsFV8vEDg7E}=#~<GQi8X5xFyzR_m)mNI8?<Gva-3T+=zJxjSZ*hK48efB{~AQ0>ykd45Ht~ZVH}}B@q@2%LXoNUv1S#l(%MK)JFs4QUU?2dcX(TI$&X_1!1Vsl>IaO$jdu$_RRiE;wSx=arU;2KC;!tTksdd$cH>>k*5a$QQnmtW%W@YJ99F8OnOUl7^lb16_9%nPLGEuNK_YHuj>t*1_K5wucqRF^w^qo2)J*+3He&#@ovx_aXCtE<A{Xm1l?|@Yvg4mbO|cXztL>v(UeIOY2GC_keL4``k$C}47Y7^x1GYPXQy2{KalUc2muL?`B^ThWou4IKUltHR-?3ig_*Gdm8jQquaz<quIM}Na15=8Rr3uWr6mlK*k|_Nd;Hp{(DrvqQV12Ys7Sk|>b`N#aVS&Wh=&eD<hQY%8B*`aT&g71IV`~Ofl1&%WfBk*VyM<UKKskN5wo}4Y?vKr;&6%HZ4hVw(wmbc@512emZ|Y?t2V;Ttf;@Up-t33i3%dbJCR|qxbLcwy&qYrvN>l$L=jyV85dyYSbUVC+_3%E^lnl}*isZttk&N#rS24D(1R8BA1r9lvBI&Y)2W<Fil+2SA*z@sX!QGU0e`D061a{CG;ajkiu(l;5JC1~N+@>Wue+zf-MsIE1N!MVP5c69<Z!qI1f)gt5E8<iAP4_!8cVfWZ_G3}C9#A%o2kx6=}t`I(n=)3xQF*gHo;0U0Ax0Sa)&Q=u{Pn7;!yXUNEs~*f<`kaoUH%p1zmLmZz!889&ZEg?#ZH{f`An9a%8I>FjhD9T1B~Z1itq?+-oHdiGK^GUw(6XnL|Pnw{JoBt>fchTMe%oI?&3gBfAd=E8(eg^?N3vY7D^cKvYsMK696;rj6x)yq=y+{-**}&DTILov4>A#NF;lPV}>$@E{lfWhxnX!cDR#BA5&ot6*$Y(Id#dW9Vw3z$U2*WmjPJT9=$bz=xcGW&j*x+ORZd-DA4vlQ}{Y2?$-8P`bfWH(Fp|NT{vX)j-bzbUk;dVVKhG;S9MCSRP!tf=wp|R>CO;z4XRhPKrmVuV9jfl3@>qyegiPH|~qfO|>hUQEL(~D;in!(zr?hxOg*_jWKdz@`(TbC)v0@;VNddNHOrzX0yMHks1mVJIJ4)YBF<=`l%7~)BHb1C;o4LDqNOO3fC$!<HnnEF%TlDBOaaT4RbnOvB)o0pt+CMN0%tD#2;ud7~{>G>fldsSwf#S5Uz<5x?KA<zd3dKmjJ@Vz(+PE%PmoRu?@!c7a1P-2#`X5MNV?MJs_#!2^;|vbjcGUIMh@p&xUlEJr#|98lMmu6&-tgg8Mr@fnIl~pAZ!VZoIf<?W<!~Jdy-ku%DAzU))DNfhqxRrzBdur6#{n<1A{Q^Esc;O<Z?ZAx}*p!%}#&kCVy+dFpx~S?aK6_^^)b$fL_Xwe}pKvJ<01CO*qszA5!_eU?gN>|ec1?rx%2#)Km*8QoDaaUVhwqgNixEoNsbJXJ6~61&L>vt+)NyeWMk8*QO#j3*TT<!E6KslrdsLzzYg(;ZHTsi0~6Z?B^WUO+_VA=Q{ksw5$I3_?Ldz#!|*%-PKTX_PV|RuN*NaFTq*`&cC|R^Sy&zbz^|9!?Om1ty>?&Om7oH>6ZGHsp4R*>cMiYT>$3azprXDy1uw7&*KX{wr5Gr8(5Zo1ym5oj$G?e$gAOgR4I*1%iniX+55qiT?f&E3isuDIvRLix5aIuKdXYhkPOc(bPhmba3nmDkWi|oulMhlDAbQPn^YIkGXN7eLAwI&)tOkhk#OgcYGzPkcDxy&Q=KlH*Z3KvS%+wqe|m?u5ntgY!Ci>aI!mKQ;%gam7eu5vOM~hAl7d01+S7V1ZWHjXwUDU1uHY#m0(~9V;e`AEo8j`m1eUDXk5ynz^+@xIv_rKsrB}2?>0hBV`rI74w-!A!-M=)1*IzfK*6)%|0>6>U$i_(2J_5OxcO_~M!8U{fB6VEbI&fN=;yepBz*pCoqq%k82p-ArdHphG+sju^xEh*4In74;Gqy#rRO)2NtbAk#}ne5M$0^rG-Ihu71U8(kO&t<jDm$6B<iJjTw7sznym2LVF8yHfTIoyK{hYR1AC^fx}!FIr1GXt$6vThFPdhqYzTs3_fa-P((!n<G1w)r>3R&;^)XRGC;F$eZp_@dN<vAoSM9oC%W?sPNE`NN95p!ylt+5-1)YpAt&GeN)3ekBa=z>yB(CYo9qzz*O<+0ftAGP_UEgeTV0%Puqk3#^9mq$RLSEEDNAv|gwe5JdTHBGzpjcetZ#%^7D5*GwkLt~RMGI?ghyqw51?MI>-hfYDWb9Gm;;LqelA@vTp&TmS;zxu9M*!Aq?TEp%7Bg;M@uI`_=7*IFGu(uGD^fU>ef9W%c+!4<%}?Ll<(PHKVF_c0+eOo7SdmaS2|3!zfX=;TKWwG9+=H~6jHu;d)&%Goj?gHKNR5+BASbu<;0OC{0Qh{yk<qJ^%#?Z74OEgX=%RUTaNi~z{Q{s<kr_(uic@LNwoBEY8$yV*-Z^=d!ul<jAu7gGV2%(33z3DU7#Vvn<GHMET)dcSTJ1!bH9^mM>O;Z$lD#d0n(o|g<t0%W)w-rplRAD0vSC&mHWt+C<<Grb?s$7&lLuYTiG~#5xwH}}_3pcme>MD2K}iN{#v2%hmWTswiXI%gnuAnD@l1oXewWW^2KZ~^n?semG7kjO7Ff{{AB#4MzX(h(^6J`vp1q(+lfS}2vz{k7PN0_GMRg}bYPm*!&jK@?FU^B|g?8*@0-XWIO_w~&ZksZq{RnCfNG|nZnWjXQms&ZMQ?sq;@AEoQqjJT{Tug}PpMmdOk=W+xu|SdzG}(9A@hs>7Vsova%u5x^m%eWnYjeWUiN;3u$||Xj3Js!GTm$0gw<*}9pm70#!v=&`#nVQV6b;)D;i`X3>2|+0ed+IGEr7O_Gb9)^nGY0lAbujFD9TVO?nW5B@%ez+(J>*cP#PJh%<w3AZ3})S(#H9F-k#Hsyp)X&r7*g!n0~^y7HS6P<TSdNHinO&B{)LyzPZ|4x8xQ6C)YpRZofOYwam2aQ-8RE{{H>+Accd^@MbT?6y9qC{-oW>NCE<bdcEz=X#o=jP#Wx5;5V|%FY1ZUH$<5{Qs0VHkC)!b`>#lYKbScT*)}0WX7(6c#*}xF4;X9AFp8k)Cv!7_NeA9EheHoIr|~3o$hw<hmTr%$4Zcur>08Ub1oN(K<A@rjc6^hy0mBVkLYoiTxT=W;f<t4#RxRTKd9sprbe#KZv!vp1J^4ZiRCH@XRpJrPpwSUoP!kuxhYq%Yu?w6PJ!Ezdi19D<THug<QxUVGCWOSYkVQ*^{TC)?tq0)D^<YxkW?)MIS}h&_xV3IYudbyd^8eXxx?ViE#A87Mw<EOw4FFUKCfL0e{Mh;tx(KydW4@m-mDa$7ULOb$XJ6Nh>Tfp`HIiAx-dQyX-I~EPi;@I<+FAvAeFu@Fa6Iu8cAua}DJLHyDFW>QO<fLuPF>-v8JrF*MV{2&dAQ)-7cZ8cEYoVAB2_n^e`-ScW#+3;^%&m(0vr>l$4SD`ue|l>RS5;_P{o72DoQdiZcJVbWnC3xMt(1Cn4P8+6g8(51w~TXD?cwcPv~h`j2D!qC8KiI@|>DP`W$Lt$Xf=05rJ(>bEffpQ1}^CLJKsanF@uK-)qv=p8;uJ(EbT`leEb`poJsbQD_{ek|F2ED=THRrfDfXGFmrhur!ip^^V8%ADqC@fz<++KQ(j<ZtiyoA^PkE=U_<WSUMF&2M1c*5zQs~?S-29geBfH$^7Q^N+UDPS=<SxT$TL*I#%nFGleYlQ&$l3j1QbPjj#BhtCUm*7tXdYq#eup)-UroFA+VyQlK1`K92vu7^A*E&N}HAqw9iU)<{L`vm4tkZplu^NdCj#wv3p)_1H|R>^7Pq*f=92P$tuvh~N|#BV$r;duVdR$@%;aIH!%neuIv`%Yd#$*EEfJusl==-6e0(PT<Rc0|6HbF{*?EtNLZ!Pz@wE**XIMQ_WBH;MoCa=+eU2r>7;xKYT9l=^PMDA;$^6V^rQLGXCkYU${Td<XwFUB<L@UY|tQ@$197+^n944m177LV6M*2!qnajApLlEqSujIrJ(bVbiNEfT2~}qN*pP|YUb_>2u}IPmI1^9CGtTfG<5)Uus6)$RDX0OaNY2w7)v|}ytPyK3NM0E@tt{nw#OKA<x_@Rp&Qye54kR0Zzd}o#vSN$BDKAjv1`qU<pSV|j#%g=qNHM?cL-D&1oiF10nAF42TjCe!mMPH6YejG#kM~zrX6yOyDOp*LdM)gZC>g7`>#Oc1+Qu@3t~nW6*FjCYq$HwR+`S!+-G7nySg>a_*;7Y8tVPPy>MHRRxC%5{SGA*7@z{&(PF>QQVvL<WVJoB3KT0>lJjPX&ZW5I%IR!m0`-@iX8!%UPUecjE!ywCmmQ}Bo}qh6_?+^f60Svb<i13;-Cd$T@k$;+fE_ti^d>U(*ZsmQWeZb!G6hr|5j}h<JS?LHSaA;11en><A7XK13qFXVBd(qD!Rt<4Wim}y3X9jLw8nki1?MlExW%@{`vo<Fu#9MCu-M|he+8%;=#V+KFzIwv%E{VeyEVVW*Ni6ho{Hkuj2NN)J5IF@<aBxln6FhX^7uXxE%bp_B2;EkqO43Odg4snKe)dF*nR=92E!Ey76Fc)>24%;s8jtWNIACgiT{e~s`?-8Y5k{;^zVRHb7%b)WW_ozrckAM(R+Eg<EshUI>y-sX70C-?=s~Q8$)cK+0#HJ9wYV5o_oW+doMbGad7V+;}ey7a@OT%RB{Y3Do3>;U&7|kZWp|G=L8wjg^D{>Hy5C@$M$>hQwqjI-2^Wn4!H_;==E0U)B@%-9DmGo4>G~Y=9UPxg3o)~YmhL~2L%E6etvNXER1?*At_Xy^#xJ^j}Fijbq~Om*q@9e4znvU0YD_y_$`CvW{L}~W{p3LPWZ5AsCR-?P7ysTPuvV%HXVUo-7UYTNuB^0*IWA<=Yrk@H4ay(RKh?cfpjc6-M;{;QpH#Qm_Akz$)>pILFY;~4j>dI!LMXD2NmT~_XBhdH3$FIwBrdy@NyOGf>GWUggo2)&_c@K_+ZZL&CF{p`Zc>UE{a&G{$iHtFPUAHMR18jq$k^yYmUgEO0I&1tG3*RNoKip6m+Wzu@PXj0ObtD+Hp;$Ts|qjPW6R{SP!vu6I6x(BvxUE3KOYG7{Mf-nwe<l1^V?r98rnW>f4bXti8kJa{24L#y=Kx00=iIkatwE?*tx6&y85hzFa&NW{}B@!@s27#)KdYn$ExR&dWsVdM=+HKI^bF%_IihbYVY1*<NUw2luBE!Ctlj&1V48ML+|48BC#wj)ymLeONSK8bY8t%)t%Fk^Aw5A-rzz+uM+~Q5?60h@+GJFvQ_VG9pC?fd)t1N@H<+^r#w@1WFn!=R>JvC1O2!Y0_uJj!jAlVu0}c+H1d>1lV^IqV@jZ^8vh{JOV4T)PmBfzws@_n9tr`3;37)n|yN_cKJf7HL54{148hGRmu#KtMzTjIwD-=6UPrF$PhI}{s8CLYz&_xZuDu6Ma+b97;-JW8T{A)f)A|K^3~ItC9rJAzpSmS=WRA{rcteV-9AjiA2)uv`*!L3b#pQ4mgM>5Sj?@8O5wX4Lc>nx|2=H(Rw}=YDPSErgfte$jC6Q(;T)gvbZI=r57rpN7b8(WMo?v`b`xZK)$mMJ?u^rgDY+?b9;8Ds#9s!LPiqx!D#PJxz<*VhXsrKZ!}ZpU*kcFEAd}3QRu9h;2v_apVlDLVRuu8Z(|-N1gEQXFnuM4m9tOskc)t>Sk(mJ4`Q>Q#Yt_yEEd@sW|KD6VpoW_HX=N*k`qVyMjt(N+=Ur=21Vf>&-K!c67cFC?S^_I@`4X+Py^$j1xY3cVmgyGb^xZ2=Aj`cX=E#<G70J{#X@cZl1eT~2&K|M-YCS`fFT$J1$Zs%#FYTtz$vZ@f3Hy?3&?~NmD`n`B)7DK8g!M3rZ*~=7HN*~2(kIA;sA@^`V#85d_HTFXKC2T6xBmkLd$QWJGK*6w_^tM^S-sN+G#gm`G3fdJgidR6ZdGUQenz|-O3n!9g<DMuxs>1fnpTXK@<|gjJAD0AXaYTX1dEVtq{)O-ri3jJ-ys2=NPP#i&Kxp-6gSXa?j4*Ge9r8rsq>n<wVbCVEOth_4<;h{4FdZ=zh*g~Iu~S{zp|7t^e$vE1|%+Op>T;!>yu|02Ia+Z?OS0NAd0lO78Jfl16PeYji^R!G@62hsJt|ZaePXD%+&1nA-+7@YqJ`YVXO%;T$=qD?;*7!yZakf%<5lh1uW!ToRG=B8m8_IxEEF&a}tDkZ-)17$lCr~OW-`AJ5<V3<2o1w!V<v>S2R+)77jH3m7>w1T(x9c#6%z)girsh^$@c3Sqaq4f+_7I=IGxWTh|0hfDd*y&><FCrH19uO02zGQ>^H$1(X4@3)dd`A|v#yhOP@7^vObH_H~3sO|RIJO@cS%tmWq(GGIZ9*_KOZjXwB!Ka>W?xDzlMw`B@>8I!JY_vuwf4|CKop4m?|hvjqNEOm6_T#Ml;>hF9rQ!==5`Q!kZ9zrKV)n9~xx7ry4^cgkSE#N;yn3Yc}t+Kbx!82C|k$_-Pen*y_{YmRte6w?5l0YAh*zQAE(hy~kV4m5DA6Q|q_%C9pe6?psI~Cpq`+5iRu~Y5JkgA40qiC^%PjQL_)cE#zPCv4AmwTFEXQY0CIhkvwp2+@^>mBopKfV`Xz7%Y`{D@vd^XXqd;7Zmswkt)|aOtOiiooMxYG5;CZ_}!uesX#jXaM!`@Ds+l*vi>g!(-a(mv@F1hYFwjI*Yq$Fkp2l+XGHvCjK^;s*%fBuH+l3mB{5(<iaAOLdP=2Zb?|C`xlH`{rL`_s|bhL&6iOa7ly47b3aW8T>FJuhQNOt;_|I{$3gOy6J3bxrJi0Ejum0<s$AiC&RjtYk$%GI+*jyTZl`42eW2{~?c;0;2m3Vyl{@s7+<n0)pvR^usOVa$_)JiJF*j$}nz2`LqyJS3(lJeHj>QX^F!^xe`d?-wOd6^4;A2$+|Gp9HJlj_VJTz!b<YQqSa6nUvtT3Y}pm2SML6~#BdUl!CllNVP4uzt@Xrh=Dh^LqY+@HYy$wW^WlH97Ju4=n9l@*^tv_c9EU}+%XMq%mu0h8SI&43&@UlP9=ybO$rjncn(#Lde`UM4I}*s9f*K3cL69al!dU_h2)Rwu~kt&_ZuhTR7L&Cl9Y;NLl{cqpOic&+sdk&4QJdx*Cz|H_SgOPJhV`s0<2Tahjz;J)YbQ<!o;%A?FF(OM8Qhg-_wYX{=t6tYCkFfX#1RV-c?9t{$C@eW`lGLHyTc7)lCdv|kq?0bN1IVfb6NY8qt1S0ne(s5)H;4HAX_Flt1px}9wd*P$y=^W;uN^9Jq&;X~Xpf{PK7vZ+qz)DDQ9IAi=(=fr|@#HiDx<|l8U#obtxUm|}_UhRzpn|&c)wCht)Cb1oTg2rC#^fKAr&TvUlqq?@t^nX%9cs2;A*wJS*?LiK&*0f@i5&<eMS?JTQF8xhgnp&x!ht0`J9p0nF}eg4yBt-^Yw{5EP@LYCxk~~CmSwY-zCvhb**u~9iR(78C9P{HV4Bw}POK~^A$cqUM??+^+)!=lcMY^N`R(n9T@B%-z^^j@e_w`+HdS&Nm@QWQ>DYnsoMckcmwUa-jWZ~p<oY*a7plZtqNpL;l4-|}2M~~=18Vr76=fJaWR*H%sl4ZT2|gtU_8kDtw9cq>h9T~-cmrZ_kMCpv0v^{BQCsPpQarosem4x5#5R!&$ft{wjO<PQ_I!XA?I-{IiCOQ8W+^7T0ITv7s_qaCrxjQx5{6hvWaaWFCLm%Kd2RG@3c`$|)FyAFK9;5stmfkK(Tu&N&Zf5PC}tb*#tiHqxWJ9kcf0JsM<G3~cFLTwS1I5+t;NzZM4W}d3zYs1pl3kv3Bk8GfQfBOSz+hD1sMzYsUQ&tl$jw@Z?(tcd{sEtw#}e)X1kE`58=Vfx<=3_?4<=qf)z>^if6Ede^bQ=^E=DPZjd1353J!OU8=&s3GAPiKdzaTSXq*#Gt(<d`jTwI;rqmh|I$XQoKfig!GYNKKHK%%@o~gI%ay`{E_r9Ch#5k6mCpj91Qpi?zshVrUNqJy$4-oh(!#7RJ;vc|53v_lpwJofkIqbQdBua`bYTzNks69i@u=TuGZYPEwAJbk{Oa^3%w(h08)t*Xol8Qc1rx>Pyg=v&p>xF<8hVV}Uor_8>eAPlpMnqAnt(!G6t}Z7SwFRzvw}b(ChZ>C>lMYVAlzaAxk=|fEHo&&0J>|^%8;=Js&mzYIV&A{vskeeKdG!bdofY9=rPqwcwlWQkJ{t=ANqd(0krIY<Yi6)tUkw`35Iozr00GBB1-Jv=~@|kZnl-7gVnCYpm_t(08rE*?<BolE?{WQXoVX?4Bd-*K!AR?AYq-72uWo2Z|Iq@bSMYDn6|r}Z(id!NT(2tJm-F?ySt0C9p{N}9JDsvGhpBk2rslk*drW_(SCO%Z&Y4ff)oc5xy{G3n>*`{5Qd3@eX8kZ@v@myxYy=6MBes#4EmI+0^uF94ujxk8Pgs0Fm-$0Zk<OvXFheHG}^%j4h{XNH5od7Nm!!nw=5+(IC6!|0wF)t@&?*cAC)L)xtPzJ69sauy-V`!q^7MD-aD1+G9AoN+=R|o+1=}(Rk#xO)+Rtf1`t9y<W=$s00&Mh@qDETk>CYkJ=ab_1l_6j`7@(YkaHBvl3x)Slnbn4tAl?5*@=<@<mR#%%nB%Xt$If`bDVLpBH?XZcz_dGriDz#eb4d&R19x*TxfA;6VlBXQD>4RLbW2tB*CBzIdQQ<(BcW#AdB!@?B6u`jik9ihYPZRx)PL@PQ+js1Bj!|)mtuL*73pgO1_MtbU92d*AYatUXDa|)e(e9hzZ7zcPqn$`ACZ}4qY21C<_)+F6EyX4a-DuS}PRzSm#WcQC+NHY4fUJGy)Q9BX1_wh*l<zlQgSZDYrOn28k8pIY8kvR)HZ?8IdHyS%h3+?3>7JhVd1me924MbB2SImcsj$M4<`H#L_NS_f+~5zJ}Ti;Ceu<4NQdRia&HJMg@sxVzo9A`lc`kbfwO8pK|$SG9|gpxZro1JpfI0@)SB6Gy{2(M9+AeFqT)GK=X;?C63jTC=H3@Y-RDlU3J9&UF2)_t^Xh}T*4ZCZ<uUjh^D~{k2*makI2?Ur(eaAmQs2leJ5unHxMr`7nS)-b~gpnT#=7@HuYHN1?6()Ic~@8uuE@N4Bsq(EIlY`5;B1AmO)w^+g&Hc5*c-V6mWUBX@Gr~@ov-zi<5nD+0C$seLXr+tNaE~*d$Ys7$@3>=2pCVnH!7(1>qM){KHGbb%bLVKPDCgaIW+Zwo{s(e#V;{b_<@iT|x1Ky^#zxBvBxeLik$%nN9dbfJfp4(hM4QId*0cjh_Jdq)`)74?;a5hHe89;y8+k4l|XqwdKqg#pLFH$F2=8Kaa6`{7u-pknouEk|LYyjlLISiJ(rD6rHne7leZ1-ohL3(WT1Js?AX#z}3t4HX}RYqSA)+`;gh<iisKhS*EkXUsXq=-OnYiLe#*bl~DigDX4}Z{4b|g(Zf4f$@`kM_4Rvhsb8F>1U0LL7B;h6JkorTG{h>0`Ey?nEWqE&-n4GI&T&r|r<7db^l^o6@c=bX5`~ugBIk&EEm2j0lHB=!55Xr9`wT+0JR#J6IDWB?P<2~U$Oe65FeaKwd!G+ovAbdgg+F|@1{PFQyaTEjnbH7+RU}1D?CkG#1*0PBL*^Jj=`6`gN_(V$U_wX(t?9O6(SVHMR{UY3;I8~?zTTBaz=MgL$=%E>ry;&vt-F(vfU!Xj*&(0nb+_RgWTgED;aFLhMraNwlJAHUJ1*EW+XlZFfN<q6*E%k`cJI)c+|LXkQRW6LnqX@{O&FcXS(M>H99ny&-ah0#At`K2!q%b+C91{%Jm@LxmMdnh7uWq88EHm@pxaRLP?@mUf(_EPM;t~RQ3LFaa5YZHFXk92+$`GjFARAG@VCjm<{4^cmpjf1$?Zs3lm<U9*mIVhI4rx61goT=XQeQpF_i7I2a^vd7ib4)!(b)S1xJS1@nMxxt(b?pcm`4j90@VQ6KoqN3P8xn3;?0!HD%K*K&RTOX_k^1C8s?jP(T8?$tf4^bd?YNc#6etv1W}r`d74`^N$~gj<eT2!uhs~ir(kTnFAriT{{Rp#9gyP^EPdYre>QAtlFxNnW~ASo&cjoLv%0q_>5VfPT#K-YoNKHd*nmw_X_K32>=X&VGy0r!Drfj{l{*A9iD?|TmbjH?v^Gy*8Zp<Pokum(CvoBlHBe;Cci=KZ$2RfoC=g<(t!bW&QovKR2eZ4=;BlIVg9>Reb+c#9~Z3pakHm00AxO6py$Wq3<mwEmrM?N{npEeWEUdPA0a?d=B@_B4yrk%Tw5)@rGh$(%e*BrYn+oct$0^yy^^1DQr*4oPO6I$?16;_2<TtmOTZ7%B3@NNF{aWnDxWFKK}+F!m)N`_+IHNj^2)sA;_H_>pxsn*qJJeSpx1sVtb=P-zd>U_!#Vhd9j&YAb#zJcr$*82hei7fCEzgp%t=7h#6~HSfYVzG)guXHE?h1~r+s1yGKVfy46CE6?N=!*PoNrLjaa0H186k>jEB)K{#LyQTVKanlxrM;ktouto)8#MxYuFI4{V_SmW|JKh+=6F6kfkis5J+ltwC9ARnoO?9GyE~nET8N3?Z`zHZ_1oYcUe4wB*=_i!B`yahTSt6tt$+(9B~V%ZsV1D>!>(t_aC1Nmld7cu#0uA%9eKi|WQvs;T3DTXmB9^}t~C$sI>m20>(Qc4O0}D}IcXFbvdB{LM)ivFFV_T>JS2syA;ZARMsZF&Z>sjrl=sOMmXl#7fh+3m@)38iw!9KK1aU-*_UGsTnzy|7subcd(55L}ES^w37AshyLAf&vJ%8ebG8@s@~1%&T>ST6IU&*ITpr8a-q*BKEgs5>dtk$fxG82+}9*Q&5>{>D~RAJE{<qj{VYkEN&_nFax{z~O_DUQ&U&Xsv|wICi?XX#o73Rq_0rm!x5-h!?xzuWn#_kdJ~6tSID46PHFKCz_5XaCBw?VzrDt6ZMGS8yv^FJ=avb6=Ra$B+d?QO8EHfg(c{VODCqWHcs5F7mcnqT7n(CaZSn_qyw}YSdiholWK}IgHg2@o?st)&<&&-1%lkIpkoD&?qLsNXL>A#p(h26fvTD}K!yD}Q*Fb4S|-kND_8{}Jn;D6+pqnqxY^N^iS*e5(ylRlyxj`RHe?*KpGxK44LMF%3%3Xz$mrd8}S?i**XJ8xTiOMi+<4_KQ25eCt`tVexkQcQ;7S>j^R#poOthU{_b|MUDNc=bt$l{m~co&TqOGIM+x>K|tN;pte?Jo1ih8ZlD9jbW*15YSB+({mWg4qn;I$A7dG>>;cE2^1cwuzW&7LrzZE#xHvasI<?LelhnJfihquF+^4atPmuSi9s-C)jC5)8QRl&w<Hk|+tUkZT|yNtSc~aC_1yqRFN*Etdq#D2B*5lj&&euE4r0;`xlnwCtXEzbD<t~}WFp-P1Y;smAF#>K<1Htp40*n`uP#2&55!GYQ38a^;?Yl)S_h2&S&*RBXS;B+WB%=Tr}mr(J9^n<px`D5Jpgh*(~24nCCjPX9bka~?RHs0?vEgBC`I8(0H_P{gzTrVfVO?Z=vE}Og1<@O8AW$CDpt>eV7@KBTYsAZa*ERikx}Pg5INVNjNFqUNjRXWu`ew*sxQMfdHEz^+;(t=Zg8NZH$Ag|)%+1^h=6u>0Er+5qo~{~JpDZ9jenrGq#A<vwx|Fvy!$2K2x}HdE|S+ciO_oin3q@T69lq4{^;$_*oo{UkOWeIYrViokKj#$TWM#Udz5`$m^GRA-L0kmErZ}T?0PA7%l+t41Qn0_8f~Y!AC;*Dfp`vB`}s}VGejq<+xEC;1dBWwq(1KK>74x}2uAa_+cz~DDSxXO_{$EhT(4q*0%{hwQl-(!$O01{vw9BLe2}OL)nkDnh2#j)f>MB?Nj{rAfS&6+5FcYz+YmZwUUqm_*{KAS9HNY`l-pX;MFJ*6uj0ZYd`*6PX_DfZrbLc%(B!|l<&U|0=6d2ag^S4a!5p(fNj0fCQSnI%#WEWlA;1aQR^QG2@q?@H-{^XUjzaA03}9?nYEnir$)Z2!1@^0+45fmNq;XS0pPFHw%9@#Lg)_j4hwoL(n3+1{Hq~>#!?}^c-&nVcIvn}8(ODwdb1Qv#EI<zP+WZf;j~?~-Rdh*+=nn+TW#qU!?+8BSj7-+NGRiIY+>pJy)nS>GjES}QZpZVC$_2G}T<!)84Zr4z3VwqiIRBGpfk7a^fQWBNb`2wVooKe(gNGh0LYk+Ig4z5dyhgct=MjGl1s~DxIYRU&dU{q~F4&DyUv)(%$I$KZ!Gb)u?w@%{<r@4>fnMte2Pt=3Hrb?sMWdICypa^f2n|aMBhic670_@@;izyK^xS195Xp4cyj05<#<_Udal0z!tc13~FOI4Ah~dXTCV~}85j&fdT%}7OFc4!1aWvd19equmQ#G}YpryLC_;PB72<ZlqMe|@Y-t#|20L-;)WgEzcWBmrYVi0!jAudO(Ju~g1NI2O;`*S3s8CTHW28?JtKU0HJG47U^&%AlD{u#d10Ey~(*spdq*hD3A;?k=>b-o`=o)FF>owM;`^w=})CrT~rM+EXF3X@Xaj3%UCg?6_fY<-M5O}%b^O&y3C4Lbong7aVA``4t9fANHgS5MJN99ih5hIMYlR}ekeb+{ND5o0SR#M9S<WJp}Sa%Jc-TSFFs_&B6h+^q0RgFiqCSNJ)6n@~;DOc@0F0MRZ+&`yS`4G8!^EJiSHksLvn!$|b3fV~V09D{A!s(KyY>Vmpsb)1#Yyi8UqNA3GQ7Y-}3yL+c3O-M-V_FdutUpxw~HXz~x>jKvT%$s_x!}cv^?TJ78+L2|bw(B&V_;umcn#AYxS<9*qR7PP9(OO^ao}CtRG*pUNf-fv*(9kH5h-0!Y7Z*!{PgPoV&i4sBH!=qAi%)^Z!d|3+<0Gn{{d`XQxT9t+r1}mJn5Z&FBD+X<A*lL%+KEa;U~J7kmc^J3YoDs37{Wyhg+i4xogG<l@GF#sLLuwo4LP5hr*cp)x~$ZFvaU?lQNsjyQ9VI;zYGSmL??r^7C>O8)<U#lP6*6)%(P5oVaQ-0{7VCI=yKVr+5m_{Axk@m4o}E(fv;sigs>Xg3=9hvDk@s7C96WkGzwXvOmfGiBXu{U!y$;Zgx-fTiMrt;6bgkxr-{pTy&&4BVjpa+O#6qn*0rRJLnUQ6CgZ|;JXH#-W=seYA|6ywNRXgRsK68vx*;8w;(fo5cP0GaZM$KDyzMY?1UKGlnAk1Q3c33t!{{A;?)~CVtB&dKhBU!l4H3Ji{?5IqVUND?$hat;Kqw6&F!p#J4(;I}9fYw)kKpJQ^ab0Se+K8swbn=%8d_^`V&cQlTBAUS-_BJ`_`O<akX=~SdZ6AnueGxi^w8OskG3v%eKxU%Pdls8s}_OhvuS{RohMLn$J3n|<_Pe<yo_CKT@Z`ftVMD#fC#14jtP_<ZC0~u!m8<EJ(wP*ii-V>5oePI$wp8D3_2j;i|yvS+=m~Zb?tNa*m@p1e~^lE`_TwD*+x1B-Z|;jtYy|^BuD32$8yE@u-@JKPqvAo&p6VOevv<qE_qA;9mLT%_dQcOC4I>MOPtQ`4IlmbUbu7mdon)cO`xO^{urTiI+os!;yUtkA7}UMg^<$7q|EjV6IdDs24(UO+m0SB*Ab2SO&?v7e--GY<Ts=I3Hc>MC!uhB&Z$iH`Rs<uHg&@j8Ky&l-D+@Y&|qVuav+S1sddz-H;W0i(7Na!95hHDK5WOwDs0phg4PaeNj|i*uGQKwX>3?lU5?68B_dEzM7Ut#s3+cRnx%H^=106#tM$~uu@{z$&ctS8RZu5n9TZ1qv>QkxA`uf26tc+fQdWmgTTxjB>4Vjg`<)rYoL5QYr1COnRAmk`#V1k+1g)3KVr%=_@s6s_QneZ#qQfVS%2`L_&xD3ig&D-4)gbX`C(c4wh*AkkuFx!8u(iWGLRP(CnQR4%S+&)g)wa7?<EWPPV03A4VYy&Yhox4~#kyQB)iW`{ut5NuO~g_`+lpf`M_w&rzi+^{$n3-2&~V7`sGcfE25JjmWBahEwJH`IwO**IEVFb(Sx4mp2M{a_r1of<M<`SUAap^NU9eOK5FW6kazTW`SJ#=dE+S^`sFg1oY9UmWf~3|5QEi%sewds%>Le1Kgc15U@bEqAFklCnNQ#64&!>0jQ35*%0{1H5(_P?4fPn)P0No*vHVep^fD9f=t|T-EV`E-G2K-$HAb<ckz(`Yp?;|Kd2ASs!&;X1j8ifR$(B=Uy&?>Gpg(jh(%cLKG0A)g%1P^k>mkP8&XPU655QwM;7%)NoV+fO31OR9mB+Ua{Ra8}(9|i~d%HiV)EE^h3iT)}TNt{6D3bNuVk@zB&$)uF|W`qh9E}?`%k-UkMKwvyM2&Mc~YKU}1LgJG%(uS|wX~Tam(o8<|8Zkiv2|oG}HudQv=da~+kKN8WC!YlgW5Xv29i_6J-@*A4`ZtD6XHxm?{ya|VI`Zi`_)VjuPazQ#*e^op@pX(XtDF9we2&(i63%ZJt91G(d_6nDkIs38@}IxxsL%RdbnZRp<aBpZHf`tgX~T{ae!GQRyg&aKA^q9z;`^KbUV8hB-5sIK@DJyt(7nqkCv+Sqoe{=wIb~0e1%(!Jil%gz{S?CK;G_>y|2H9}u)pD?FV1#Kxw3H4<BW1@A`o7Tgv%HJBZ1BAg@!YDNVy8ak@jQOV><fKG5h=*=M<lkmLFy255s0T91f>JEa#)i&(YCn)cv?Bg!_j=L$f?uSTz@GEw&!nQq5IVKbaPvq0BB&)`~uj!-*OHTr#jVb-7H?&R0t;dHtT@)F4QSl*mG6LkuSxC(v^5D~PISRNl8XWhp%h>Zw%v(AWIWAqT@q>w^ao6cZ2$Q#^<eVF(cv7DT83B5{hYWuKmF`CP;Ienu)C=OiO_=wh5tIy#|*?sUqJ?@~&Ku&09vi3kwRr!r32KA$>_Gd`XD(>VxT{0RG9oDNd=vLAI1{-pnJN=Q4t?@8s8RK9!hHT4&x^mh*Bq|c{IN4m5NLu$ufAbGfD6aN;ZHWFwv$fsgluw<ax$v_#^wUfb<2nnXBP##c}q%;<#G?P%O9TN^pkTy+Ze55$agHQ6T61svkuA#voK_;W@;*l{QGMY(`QmHk!<tSho=<Z`&>ov~u8V#Rh!wD(Bi~jUE*fV>_(xb~bD%J%pd9Ac8x3D@`TOZYffnnw;k%)j$NMHySOkf8OAQfVS{Hlkaq5F@Jz%ii##mRH2s;c6u;;0$*5~jfJ<gq}^b!%xaJ{{Ga({@R4!Lp|d)Q*ZeQLa?2l^Mf2$Ir60NRZ`fV&PvkGkNnth<3lENW|U#4%CEw&-1~~_Yjj{fb(Cey0s(}r{wTPo-uSgBc#;6drl%_t>+S`s`nJ*y)vsgbYT1MT0;#V8Qd;Z-E($WD?V()^IzY<y|(APGgQY+894A=rdGO4CCM?FOv@9@Bg_6rsJHtE@T@jIf3<*45#3vhqCv$}ixoCx*hj&=73SiC;&>kN@mI{pJkPnF?W6;DH+*DUVVJk7LV$pY2;{*Dr7i+16G)?zkV-@{Y08BD<ehu|@5xAn$bOLrd3V&mC)&mx2g8PoaAe{j6AFP92iZxYKd;50%jQE-?ZZ^T8YBm%Fwnz9sv7$NnT$*IpuuFW9!%$c*n73lCY;n~w3#|Fm$+I~ytE=n1cy;=$6trwVBbKyGwPpx%6Ah&8Qsy|Rz+*!e<FD%X<O{q2hzv93}fDXFClRsZ){9p**I}9m$<0|gdOR{u-48tQH3-F#=PEce9QW)Yi&H|<P&_q7`pfH{jzI9m~l8P#4>Z#B()#nmi(UyvBO&1Jl!M1mBcxjGBTGlW~~Kz*kU0T{NW6AkiJT?>S$eC_%3!byDk$*!^O^dr#DE$@5JK^`_?wo=Yj31By0uJz!WdWI>rn!VX@2n4`vo=D^goWs>m*$&RTfY3`aP7I?b5saGv;NT#!-CCO)f}MKwAKBZD{!A`8j`ibUm5`<OCn<|5IcK(56|^<`f6K!TV|74;z_ojOk3xio}xx|ct0%!~c8^cf2?${ug-ezHbW!PeZ5`QcD8(##&wA0QqN9d`M7H^6QaSS+ZTjV7p4>#Hvov#y2Hf&QbtqAxDWLIqpcs4!J<dgaT=WK>nCg-E>YFgU3yIcB+8+LDE2nXq@jG_nF<8V#majD}Bhqm6m?xoL!Punn9{U4B@57e#G+S4THF)Pr?{d`Q>C`;Jk^;=7;MJN1rU>*!*1dYSeMI`?ExP93Z1J&ordxBAP*3Lde?(=n=b!&61Orfc-DFb<C%*oF*e^wP~3AvnAm6{JCG)xN0{?-5$an~jt+Lr0<lW*1Nt6yJ{U@ioKAMmWE{_py!cn$~+PgKTBy$RJcpigk{{_@YY%di00%e>N45U1^B?=awuV^o4Iy@VSQ$dxRL1J%03kJ{Syaf0sUCtRWU*-s9~FlKtqQ<QvXfF;8VOFW+<r={ufqo$~w%AC=DiDzigp{kJ<y*_T3xk~JFYn)g^fTVSQ>-+W8dsC(r3eEzWzUfi|NRf^+%N;{aX_o(!EYN-(b0001kKmZsVIwX>agVA6VMR_7=J|x1&(g}}5$zqkDFp9}2n&BuQjbVTR5hxItnFatg*ZEBCcUAl0JR)&P=*eZ*-d}p6CPl6h0DkKj0P!-VMl=fvL4CZf3s!g~A2tdoFZGe$vP_K}$i6hI{t;#kSSXsI)j43VT9czl7O7URv%kM0<5XB_Xp3!hktch;8KY2l7~Cl(9Ihl9X^E`YI@HX83?_@xqRx~o0Cuj7GC9C5j}4*$;;DcYHMA_Ikp=Za55ey#l7c5Kjid_^N`%ozE$5{@e=Az*->q&9km_pSlSbD&g1#QA^EmmR{BB>$2E{FeZv!EI&5dPvK2~o8KMUzhPP+pC{a(TM7a|aJekG`x*qX`RO2_khe(dte79IIPcCe~d(dGT@bYs~i`@EvdN>KbYrzWUSxWG-4(n7K89py=Y3FswHP;XtjDaW8BBM3|kZ4C0$gDh#fSoTT-Y7;ytpuaP+p%~v%3e=Ua`yjqr3w$*aig1pa-6xfn2&qx?=CDKOHG%9G6+BGyu`5Xjv5w>H5!;4Y4~9|<)WUm#3LNkF>=ViktRFhCMkMp1oS8n!+bsnp=gBzrrWW1VS0!+bYRgo?aBq38v{$$)EWHtcW`qMGd+Y`Wu02~3!^v^saW(d#7yjA)+<9={8q9$10J^9S05i@ps5e2@x}Ah+I04D9K^{qrTye>?{>h2_gP1&db2J*&2g?V@rd8q@&;sP;rf8HT4hAT;IQ<ZRK&8YJA1{`U&D^Xh#AWma+68QJ391ze^>z+5-aq(~^}K{&`4&+Nl<S?5CrvjWr-9Cd3Y|FD%u8=*6887ed}Ig(jhh1FS<s`74AKJIjb_ht)H4_WQ}?k0iX}JzCZUY}SgDDD%UM_Cm#$E4$s4NyF)80JM;Tz)TLc&<GGcw>jT~8<-unR6GZ5eF8UQbSdxQ>5@V-NiSzPgbL@_(h*z9U5N%E#|_^fG6lVcqFY8udcnjR*lDu1SAm%<1ZDcAUO7Guoxvw^7aaCXCV#}sX$37~+D;-*89iwT`<fm-(k1kN%j?`30z*f#|}>Juh<C+RcJg9sJQMEE`*+Fn=CSZPm_;TRzmH;+y&Pw8L}9cr-c_?DdXIG;|2WHw6U;<3;v)IP6vfaoW|FG|1=BkRQP2pBEP1ETFo6XAuY<;R@7#y_7<h#95dP`MET5|`4;^p$UX7ddbyswm$DP3Fm$*41ZkUpn<|=^6dD4$-8HDy8a^`jA)SsZl7?TNm%ZFUT&1C2@vF&+BmvvIRAr@@he#%5D}i&a531wpXx;3oX{gL4{N-TGlT3M_KT9ZRLvQdoQC!LX9~~PkukjKY_1mQqm&4ixZRuFa$P$Jyfii(9m~bV^|EAxtuh?1uYDK`MhGHbV^dyXg`6$Ow^#|YCVcY9IAt+cUEb=o#pJx$v*zeqc)Z4VpffOgR2+f$3&2bahZluT@MR8LDpIM5*;L`*r5QbZy{{(KAYL4zf?Y+D{g-hpgxymM-}Ds3<n&G3=#bam_DT+Epk~RW<!m5%$=<RC-QVD<eV@|!t7@1P(^ITueCVr+ZSNASUZ^_^?sv?)(+(gtuC^m@AA||vOnCM)ySW~&{JfZWJ0-*^9<L&nGqu3AWu$gw(TjtJfUmZge!L(u(M|9QbzU1X;uN4`wm$lb*;5CQ%G0Ml8}sqsEb`MPA`j{|0ahvW#?J2L(i1%{}Zuc6lNW;tJx#+(mY8cTk;v<YSL8r2qY=3{9D{8*+O8EQV6QGtNPTw6xW(b9Ma)<XyRYCMsfKEWm(SUh3rV{ul!ToZrR`BjzcoZgttS&$W60)&J;M?GXRxiQMDP&y!;l^XLT%VoJoqSpyLTnq|!C?sw`m~XCi^hd4hX0(P#7!Xo#?*)?||i1yHY<+aSs)wAu^WvDUR7JSPMk++D$1c(!>19bxpCA;vT~?xK(NZ0TjPCjP@OX~u|bh6Yej%OqH~fmzgw#bd=$X~ihi_K_kdJ<<6=Ar-z4)JRCYv*a|1ze2bKDrz;eHi-ha*L*!lrOzPafUvR2D_r$3+{7EPgg2EoQvaZqo$<4GVww9xVE*OA8R>rWOd^_F$G(8{fAB<~ef>G~ZzwkTnm<wK9aQrW7M5NfxovsLw1FnuF96(}9%`(%u!ZZjU0<<F(aAG83abPeAhlkq^2n(3Zr^tKOS8HaUdTW8{OzO4Y2-UV7slTsFieyGk%9d;`F~}~_(BJUYTRpGIn(*3GrNYKTKnOrhLTjz^t)yx$vUirpiTwY)&8_~--^v#bLZ_ay1S)KLN4bLh6*D6;9KlQV^Zmo<?N7Wfn|y@ntsoUraxX-Y1E5ucYaP4YR{d3sRDL76$s-n&zYyy-@Cj8Ss)B{6hAX@K)6?vWCawFZj8K}u~H2wvFUIJM;T=>DCiliI-|<~k#IbmSlRQA1p}S}Lozpx(r~`Af4T7Q#a4NJ2<V7*5Tn&METHNxd4r&E@wdhGrBo^~7f#HM!^i{d?OAaa07>@V)+JSckxMk<myW&t2lfPFOo~V%D~UaqIO^r<QXPP(mo&99WRK!Xdr??*c6L^{YvEokzu?KKU0`!!jLa1=lZmb@1l@shu%Z1yd-?(>2CqjHHjj3mT4u-{oEBttY=!JUqAnLkE>G815Wick91c!GZkGsj8zN^=&PsGe3mXWu5YwgE3P;)H1)C`<f{{$|LM>2z9p*rMiL~ofx<eG6wlP8U*+0?yBUn%=vt^>q48=U`p>+eol5w#E5mHRgl&rwE+-_^<A)L~>0f87F7NULHyg$}R03ip6|H;3&4mmIh!eeXWt9~QK9iDgpVj&lb4Tcb^4zLpf0ioYB#ZE~V7|;8zDkK}Sow~LQ=urVqyS80+SGZwT(76MPD`jX|d$7(Ue&3pPR{RhcH0y>f%M?C}5ym{orSWEyrGOpcdsMcf>Xqn4!(9gNIq`OX+7)rse*p5hHbqADR9Z1M+bz!Kp2v1bpsF2a%Jw0xXCYfU)2I5ZcbE#`U~E3mX9ve;@@QUOg*rTD)`)Wfqkx2oL}0?cbu)*8Lz7o#`MqisMg@E(w9IzLScFSx4d9(g(4|{|ycpGN0whgx0}b!RHK?1YBH*-ijS7QcGr*jfWn9@O?};u7qPyQ%^KfV4a=+nkO->-Q@Rdom$7w__GHfk_=cGsm(^T{Q^HHpPf|!DF{iMeY$pb7(V%FHYF9uWGA>kP5gw_l}6Z_iM1x~|n`s3@PO1iBm;3BUUb|5((`z{kPBvmm<{zIGt>Z)*N|2JpLoC5xIM#uq9w10b(ghXiPA4|T+N=SiJ>&W>hY7}<%_%|wh{HK)x;tCG$RkuwHo#>IW&QjEEIB_(wyfz5lo4mi<LIP9cHd~q;_n;4$uk1gpyb--Sk)=Cd{MiGOSVg}c_~dhrPzRrLuofnD(4;kv#GCT{?xG+vS66RhZ7sZ{xCtOirg)aM*>i_B(#2vgURQJ_hBhz1u~ez*trOfBL?Nq^sCPvR`)I*avV{@tW^XZ38<l_fIJJKC$OAT#j;{HBlZVfEE}{;Gj%`kXwdFy%!1Tr$N)ig|;V}_rD~xUy!LxB&Qtql5>!F#bdCrGk{(9NF^w_j6-086%&fQl(H^sp5ISOED8q?I-QZlQNR-dIojl%$Y!Vt_ra6KI6=mtzkRie=|3;$m}fYdB?g^lMcg|i$doc^p=bNOsMvkh;`L?8rkVTlCBmYHG39Hkswm2II2URh{}H;K#WND+dQHZKHu>nYkvq9a*<I);tIPs^0^PE5ZXS~t3Y_|`OcPlceWVhIzxreG)5)ADJJo|)XnAopkKQfBPZMq8LN`3#6)tiJ?U1rYQE$=T}no)9SV)<B|2xOGxkM}t4<KmV>U5QB$ib3+sai;`=!_oUw~73weq2A1=;5|b3p;1(Hqgk%ghyHlrO0|h3UyjG9zB_CksXXd6dmw+Z`8kw%pAgj^Ab7L1u;=<5Uwgu)bbf#DD|7B)LpOM)xN&fk^&6)~j03A+~b9u+ffB&o5+8RhzeZZB4GFuib!Dc2=uN;0A_dnK)WN41ICeWjR&(OB4Mo0=Yx%vkA!CRU|a54fV#s}$7R-HO<1whL@ufXpcHjLtjCprKoU|48@)Y6xa+qu%J?bfzAEN9iEt{1%3O-cdrkPPzkg=>u$r5El~7zp;bph}U}a2s}gW?a41ANAcalj4%#|0@vsR-x)}OZpFYqENMH+0O_Rw$m!HeGs}f5N66F<s%O?6u?s~$kKB2BqL%c55!Far3>vBaGQ`ofUl{_h6!td+>gs`>J%FDw6wE~no3Q~qPk|6X9syj1F4ZN9})BF<TqtBQi1C66qrVklnG5bvQ<(oSP<0Y7Gu>%inh`^7X+ui$y`L`)j>|3JY;GPn;JnZxHl4GB3U!?sKz1|%hg^2NFf=9mZN%uX0wiz11r2@&Nqb!e!A#A5Q*!e+vl{7fY_IA40il{K@f4eRF_<YtBMu~b1dBMLOU&!-__fAlvQ*Jv<=4)hpbv;&lNXVSpX2c0^cn9NlKY1cKq3N6paWxAoI()31r`j2H07ua|I03oZyRbmSWCLA?hiNt-xPw=+4fbwfr^!;F)lj^yn(4$Sc{~*2N+u>Z#S|-LbOj>KSi^C4&=?L{L9&<m2SW(dZeM(1QOi>9~W3;^7-t8~U9veUtz*s9^=T+G3Ij9H_7c&^;o=cOT?c!j5<Wy(Jg+!vMBVLy-_<;MvHz;<@qxOmOf6yra2vghl);dIRjL+h;+21EX?|a)*21oyWbrGB!|KqcM?%jjB<6xCy4=*ihVC-=#Yk@HDs|6}?-ZkhlCXrqRi7#wXug`$v8=Yz(1uB#IXzIw3JFZ3|p_p@kPiUJp#T{f6SW!xW9ihBf+~l$$mKGR*M7$w;kyIdFSjrc409nMWlPeV<Pw|L+}~l+Z@8NA<OtpRERiZSql(y49aL2~Go{Hq|E;_EGHNZO=c6y|t`BzY(R%A|XkA8pKy}vBpjbeHsKeVLX6Tk^L*~Y@3Joeu4RbeZa7<n)jzj4vL)rPH#0zT@r%6AU;AQGmqJ?v^-g|=Q#1gle}S+X<&dMVUs$H>v*anYW=)Cu_FTjZcRe#KyGL7Q=mFMgPF|zDz^}8Klm*NrZh*6$o~C);YZ_^q&wCgg}jQNJwS-QJ4W&q^KZAhEK)iZ7vx-y`S7PGIz)aqYNO-FX`HjQEn`j9fw735LjMe%x}UoBHpg%=(8kty9t2Z6ceg`9`gPhwfY;5vT5e=!f@_YEsGRneN*By6U8Oh>DDIW`sza~=Zk&$!TcMz34o?JvVry8ae4W7*xB*{W86NK&J$DpJZcrrR_b{Lns<1H$09Kg93_~S~jA$cWBx7^VyPt%ASoZ&qb@kNVpDNwH81IhxvsNOMOfu5dK&QoalV#eJyzz*=$@}vj0hByxSlB~%G@=J1HTWaExJ?>6v{hV4YuJ&s0;7R`FTFY3&o$6@HIzeLs_eL1^2SlQ3%|D-Kkl@qy2m^vc;Eq<oT3vxw2FQNP<&IsDJb1dCWA}G`=cs!Q_SU#hOgorGm7aRNA`AYH-bsqOhxA-m~!co*-%A#lE~9ckMRXCuKA-EJN${vqA5hwso8?fh?nqYVKY4vh24OQSB`te<F&1{jtwA*tHx6C`$K^#F8w{d@z>}s&|_|^?RcDEKf$}?F~<UR3-1RM1c+Lz^Vzs(C%g{Fj=3A))v_WrqtZC;cDOa?6JwMYU`(J!F+xcq5g^(+|6s{1_j_laxmi0bg{H;-FQJK(1_LX*msx?9vq}VLx`X|J4e@=H1mpqu{VofDCs4aN*RAO6B%=Gsn0WL`bEdQ@z!u=wJ)C17P6<`&kZ8p*7y2(ZMwWzP0rc1uNe!(LPYQY?w1x#!A0~$|FVyzPxsjzgHoRJ3jBBE~q(OqAU8kIPR&f!|Po(+%=KMUbh!KQDE+G#;!g`D7)erCz?0lj}vzQ^<&HkQO5~~P`2<gr!w-wrHzjVl52{u7qt%SY8Y;pj~wG?gm&0`dm7#b6y%A@<N=n>Rz&#Px;H;7MjlIn+f2}2ErTaia}d5BDZAsD(Led{d4*rGpAr&^H1Cg^TJPmsmf9im3d#u=4H<EUmHURLL(Df?LmkTDP19l7V#2X>rJ?(tWub-r?t+^w6Q><KEc{-H%M1k+As92<BujU|{`ZCsKzMMi>5k{fFFRug0F2f8A8iC~jC3{DO}OOvP$D#Uv=pUT{aCh?GCsy`0_Z$FW15QO_>BRM1nkr^IS0~O#1Qg8$|lei&s`d9^sLVzyQf4z=tz|VAH{?AnG`)C?YYySU?Q0}3C@7NK9jIipKX{+*szBQvehnG&uXACE;ve3Trp_8E~<z=MB1YglGF$}~a)e;`O|C#ycJ0rT@8}hycM2}HoW-|zZ2$nSN>1kkyR(GuGR~>9E7T^Doh^m!XYKfmgOr>W_n~{Qgs4$B}kSVazvza93jO8}Lk0l=0onf@`5q}74adKD4Y&`~+tDztO<#Kz7Y_2y^s0!^+)b~R`{TA0miUzHW`3qVu?KWjCr6J^l5PB*X&3b`400V{{b+N`k$%V5<&<2?<_h%kH)^f)`k3>0ar%sVxm@b88@6^D8!un@~j{k&!78ym84a!K7Zps;C9duf=gqlLX80KLD4J2<kRKj~&a3nwdLnz^`p#u1eQ86PC{DskzOZiiZ-~!=KW_O`Ev^Q|fEQ3HKn9?5Y1~{gq{nbT3!Sypx7E-rchaEYypQY@!{RN*u!l1#t>=cbSzNGEfT8SN#D+(I1T_%yT{Cmy6qva_O3s0p!Y*}gAN-LIxR|d)KmLNPKeP=tdRS#$qzd*dwr%lZL8qA*6VeGlmvtG4_5D2$UQ{2B)Oje%Z2g4G)Cc9Wm)kylak@|2-fX1<f+UCrGXGj`)`RsB4jRcM{`bgvMap1u44Twt?BM;a5YJdz%;O8Fcl|g*qe<X}<LHR&gwSxqlfnh!~SFWFLz#;&4$g#Sp<FxR~dUlV^gaYovdK*&N7lYY;0;2|ojDjwloFT9N#u4b}fA*ua8`}BPLZ1_rtyktCikF8Lb-$FIqO&V^fc*Ww@e74_b1D-nh=%`<yBu=4A8wwBIWjf{W9o<0rqtFNc?Aa_6$@Hq*CwMu%cAlZd)WUhi2JPXVxD=F7SR$dE3%|+d;BG@)EAb`c<^IQn17AQvvXhLAoa$YSC`plC{=ETt*HB_WU0DAGQdPTdOzZG)03*XIb1#TPXU*N5}W=CP1H}aS0P}-NF8HW2$&#|V)qj9Z85m)j|N62fxn`KQ&q^n?%)gXQ6cpQ=RYOff$1w@pX>a!20t6&ygm6EaUP*3MGkZTqK&VA&Z}V%jy17~8D#A!ueu#F%;?;^5v%vs`P9uXLO)QdXO{N1xPFPk%Z=aBsG=jK>vwQCRzmSJ!tj^xX8tmLlBn$-#{al?eY`?S0m(~A&oo|r@J{Li<xvEn!<kE4_OMI3k>o((y*&7!HqWwSO~e->gG0NnCR2OWL(#SSSV5aExQFaRNW91t4$~5&$5kM7VeGgn=k45xDj|p9U<44VOYw2UX<s-Eh%9{i^#;<1#LPJN*cfu9vPUjFgn{?|kW)8AXK(_?66Bs(#N&PQTHG41F5T?T+c%f?HGch9Z6R>Xk3-K_wORn<F8L9G;Z4aoXmA`vOp-AUOkfM}W5NEw9^nilbEB{^aeeY}z0P{iqC{!H?>$j%As3olS{MXi(oC6{4Lz~e)$&J6F6N08K+7^B*bZxa1?UD<Fq-zKMB%LQki8mze7zuM@JdbolB<Z>1=K=VPK^vPI3CrDnN_gr8Af0yi)NUNDIWMPSc%A!GLip3=Fc@Y%b^~*Z9ra8DQ+oRleuWws#~ZeKrE!!ZojwQX*nS9IhHNO4>)@kFN*XBJW|t_cp+8d${#`!GFyF7bq&&rS0Ov}pVEu-2ZDki7PB38(vr!9w0l${_(a=mYND^|blCkjOU@Lr-HQkv;a;SW5_s?=z)JaNuv_7d&$}N!Q@}FACiCzFzO&>ik?bxPbCy#c)1uXG`0L-+IPowOKLU?ZVcsEiVYP~a3Avk8LWfUh1XscfAHnUTF!H#2Z0Bad-&0X7QHU#7PF1ogC2_VW86*A{P6NZvn(D*+&SMPmTV>kEnYuI0_X?u!94}Li)FD)x?5;bZm{0b*<SJx)Aj67>3T<=sl%Xm0k3T{eJ8@+<z&A@pQVUthL^E@PL5)wSXE$m`a+~l!O9}6YXJQ}!xPG)#MT=AG#a~%NJ6ZT?Cle`isTOeG5xZ2#KK#hfIbPxf*bTRh{f!O8nXSA!o?>19qtQQv<uTw<0(WkNJTIjg%-??nfGH&(s!D*)Q|Sbe8OlUT{oj&D4&`&}&Ve#XdiMCG{)0R1r$GC7CTrCVBgk^`WJ`j9tyMRoW69WDz{qKYfuP9pXIVru(b2@32tNGV_@K^CNcy|L!-m9-GfKMjM%#u}ryO(RJXkqfoqTF3s}6DPU>MLQL?><JijS@#o{!!D+^1lay3){q*vE^LP!%N5)*pxjM#_fEiw9?xpji1fFdj!_)31eg3z9n$vI5S;9!=9HrbU+`k8{X=G&xFvL5R^vp->{n8?xrXh4fXCGUS`M4cpat=Uq{V)qI=kgMhvR=nJ4U7sN^8X#G<!ek~Z$(sC4P*C<Q?UEgrUY>cBzZ+4r@iWfjS7+5GEjzEVsF!{ImiL#d@oOrjg&ns6pw%S++Asg8KXx7WZ7-4x~Jwh50fd3Ujk?N|5G%Aa2AcEzvGME%dbTF^;v&S>|9Fk8DXLc+<)Lh4lM~}-$W=9vlgE^vpw50e^`!T@!t3i?SN)z<};KD)=qh;!%j>9eH?j{?2KyL7Q$ay}S8OxM+6t-kwpy5@7o*+$&pODPLwS2z%Ad^0@w<=2fW64ZMf=$o3@gI(R469Rgi|@mt<a4l6-cpU4T8gsPMe6xbZ`|fyt@9lJx;b*uiBPy^8e1h|`>>2F;I7(*PxUJ=w$2lY^U49jKeUcG{n2WnbWi{%iRr_y7yMcWTfmPGY@CHJ(CwK2Z$}wKNY9MQ!sP|%zL7Ep0+1Iv53kBA{ZQv;vNJEQOU3C0CjDQI=^yTkUzR(_&B6?so<JhHo0lrpC|+2gW;K+IOyD`DQY%4!w-1#cz*|tJ0G!B|nPkJ5L-k-}H-+>BcV%o$a%eIe!e(-jk<mxgjRvvnohu~}TqL;3DXYF^P!a7t#jvGgmO5{N++d`Tq@h6?-!*CwBZy-h6PK2O<wJ}e(Kp-f^zYQF-3ullvT_Nith<8z&nXJU3-o5SE|yj!7hAztf-Vmb<WpC7$hVuj^)QEh1&PjSGeGh)Yg|kNAVkDP{k!!KQKWQ~Kw7EWY#K-2%{7Ad-A(4isRlSe1jfI^9S3AZ+P0ML7%3EFbeN$9J(J~6F+c;pI~PY_8oCl;qgCIKC)cH5wL7_@m&0G-nf`t~a$3eOW>3(zj2hAt67}9MF<+Z$?4BkwFMAdYY$^U6P67b<SffxRSv&+N%#xvCTw^#MQbyt}-UkE&2!Iq4X>!3)uJ=p8fuZ!#j9pc-#55Bwm)oYGW#Fpj5UNrY!;j5~zvTw%Osn(=X>^RI4*!S4A;T=YST<h1r>}e9^NjOsoDW`=nF$suHpo(87c56c@3~;~Q*P!@uj#MNPv2VMR7=}GLm3_~NGc@WGG9+A!JjRt?UFI%vIdr4r_BFMBMJ_vC;U!(Gksz5iCDO@*@peVZ_=!kd(=64JVqCx)D|7Q`KS}@t->?3n71$zWpzDY*$M2wjdyVK0N|(o{vLdS<dyl)PV%@dPT89TCA6@?`*px*m@hSaeYMEzE$%^hL5OBPaufQWAd28s;gvy@#+Vyk%pofxnTL52mnqj{>Mrqe(=3BB_`MSwc)QDGxsT!}CU!J|z;*0X9Uaa#ktwicP?V2P>1wDrIGpQ5fL0I$+E*z?CGGnVuG%?Po132GfY^r&REjSIp={h&+Q$C_QF?1`+DM_32cWC@g-Q4x*8=5#gJ<(kkjWTaEd@`S`Tn3Iij71S;4=PJJ%pI$3_s5^eG;G^V-wh~PO%xkF05JoAeFln&@&@t9rk>1uAWCFvby2Q_*67#PGI2}Ibya0m9#Vn*3>_9^3yygD{@d@M5?tAa^<4wJ(}bR^Lr<EhI3im#zlU2)V_QaK!XdRMonSqc({(_1osA#{^PFQ);C*Knt1!bFZmr;N@p0)M^1V_AaL21c=N8bUmfgfQ-6O&@Q&e-*e&*>{+Lh?aL3s&(pTq_AES)b<I~et&{IYBeAfQ+EnC769awDL2>oJmH<$!M^bW(45h(3%Y^(ma{akY>&ILPgF(^gAlR(^&9QG(zqW{LUL23={7RPqzjxBK1VRO%;P9e&<UcU;=A_<Au{_@X6yFxqm*$>s^lu%M!Js{(5VjAh|o8`R|RgG$1wqKfjpnpPJLAdt6g;1Ofe@bNQiS_KiddX<+)biGM*3_qi{S%94IFcoTco6x4lXA!wABi6<eCIw_0K+=2{D3AmWS&&hu?b@^7-T(&DQk`ilFda8B#o&7C_wRy5CeI8YP?6mf$*n+aHblS8g)8W#q9?9vsm<1LN8nh4#8;Ulhr+2m9;-U<wSX1=z#}4aVK@NK*P`lR51_&V49jav(>*?b+ac-%~o4#sKJ_}!FhcL2i7cM$bBmqf&4^&a1^gha*kOb*;O86(Ly<l48Qx)2d7k1B+^Sv4bC8<biRbZ6t%;qli67v{?KL^ft4tuDd_Fp8YA!r`2a*>+{cajZBym4UP!RZW_JN2n6b#i(yXfLsG4mwlIjTYEGrerZNE&CqM|Tm-dGgf(YovBkwn2FK-orcTkO&4N;yfX0)hWbrx#5pwV2=wyAW)p>1N#mvmkVEPMVYiDu$^Y6b&Q9Q6kR}JVS?Lf#V2aQ<RSpR*2x`zzi!02r5WnDYI(G`Zj(V2-e!OIa2lxiRu6S!?6ilHfS;{)nQUN@cAeDDF8Hw;>Se7f2`*83XB1(1fnu91XQU`+MziFf0!T^&)9avw<|1?Kg5#!FQg~GFWE;%Y7-a>Jw}`Dfbz1vrBQ#vg@;R^YqpUH2`u^2?N)fAEP23DGYAR&)`K8+P3z-r!KJhy7lQSc0eE8pqPXl3IFI;4ZcOejK(FpeX_P`iok+4089Nvozv|2vrGv?uCC}YZL05N8BO6seqpo3riWnlmM3?=c!(yLY5~k%ccLEoPHcP7EBSB^>+T~?_+e3(8KlWo?1FnAgm@S92G0@hX{xYFpTEUd8yIqygUDvGvRn4-Ke~p;+eO3TExQP6jxDN&PyB-a^q8K`Xe#DUc7NTcY2?sE6>@@3)R{ZM3YK34SIOa(yDr7^>$aEoTt!MD9WT+;mXSfWlYeiZ5SZ2P~IvX`+u~cd-DKg8mW_Tw|uGO9nZ2$auq)rDMTOGo?u{VI|QxGuNBo~d<H&Yx5>nMLhJ$Ifa@d&u0vMgwewDm?hmmCN%L%_`X&x?!lH_kTw9dl^kKIko&<>iqPJ)-sfWi4)oVq1;Lp;>-;Z_%U5gRtt-z)M3BoLon4egfp91=MLp(joY!CRpA<;HCxqbQI;L4mRA433IDu3k2LKD^6M7J#IA`-FXW*Is<$OTo-d53h`}HT}E&iz+1H;AIslAMtwBrf2(aDv@P03g0$#$>M49cZ}-@Qm=`o})I`#pT<{iQmgP-Z^2<0yox=R}+?z83(8Nqn^RC^Y6zrNfJ|+9`g%3y7^nKyB0@B0usve*6!=rzAc-{h##~~*8ulD|ea1UJ3WC*@Gc0Vg_q>vyWvYXDxp$+WCN99-6geApR0wiygGjX=16BNvun0fanFwaRVeRHHItoX8opkL!A(P_k-E_)b4;awPZ^8!kRuZ<B{6>>EE!61jkOTbx{+x>ictNdC@Xy5dZAN2j@jo^vA^DN%8kC~aG5;zKz!5=2x8Qw|0uD2?&=*_>>t!YkE6!kyJU+EgNq#<FP-cu>DSc2&HDZHEdQZ;Wf>-~m6AHP%d#Q~D^`PQyM^+mWT)OsWf5GF9IsoGFnur}cqw!aA+G)=L83?ZswYXB>FapH2gfo8g)kDF?;Iw@cz27_rTt1ef<Gx^@tqmOw<$|xiOCN;{PyrZsb=d-9@20#gGK%n<}0Pksj_`{Q$avP)z626q1NvRp_-~!3?6WY5qWp~(+Z9x*JeV1stpVxx8d6|uds0G2t=sIs0*qCI)!1%{uV7BwOWf=89E(C>;(A$L_*U!!%B_h8L01Z{cRAdP32L?T<MmYSx#{vdr?@eOJJT_+90mrLV5oD0?`U9Y%4#SEaqo_>>kWi{aB&l<HzeR&g@ojqJfi~GI3@?`?0V}Ez)LOc$tfPj}nc}@O@2`I(tr87nlwP^YuP=ynDG4RU|HJ)De|rxRkZnNvW~}wefH|A!36D&a^ENOAO>dch0n~}zl-!s6Pi5Lu1p0w_haA;wl+#^%>{Eh{slg0pHvNW{55DX5|7!+_eg(QY)sM6$C<Q!xeH7y!T4pk=sk|4|ipcPr!7N<@)I3h#qS308q~*SBO7apMf$i2nCKyVeYG9C{{N|lNUhg47xXS&wOQUw?E_%i^#VX-@h?(y*a))_k+h|YRUB88i^?)pY>DW^d_7kOx7Q8&w@=b+;TH+u`VVCTO9x12y>K{}sYu9{vu?Q1RBwqZ699wcX<W}Ub_TZYIRFlzHf#REwwThWQ{E?rh>PZ!o*z2C@;63{&VGt9oK~|?CUm@ses)?z7RRRdWJ-j=Ve5B$j=gS0KDZnzN;!)|ef*3;aw@IA(JZ);DGVkHECZ~c*KYw9`Z)k#J(p;=oYP&L$iC7>=K@oQvdbrQTC>Q|{w(3O>3QSs<G%;$aGlzy<_vh1Ay~e20X@`hEFo(0cb*K$wD_+9Z%PO3mFl+xIY(n+LK&m{i`YORDM&qK5U-P(=8QZwYf1L5bge>P<v)*b7MaU?VP8grI0RWsJ-vgcY9@cH$^!4$?Fu+kfK7!~k40Ab0QNDrkST)AftKbe{^c&_FtM0ha0ie!AmDS9D_j&*}wrO+@Kv5>`znrjo-;9|B1wvFgC=|omgLn!0J&}5!B|~e#Z<Z8k7E_iN10M|BlYHwQfzbH~k!&vB?&lxm5EjcyRPq?fLQm(scE7-&H>IM^+9IE90_^dkpo!lIv|PQ+2Te)=^}lBo=<O0d)_ZF4X<kw(Q6nBcCAOpm(s3%d6TXFl?2kQIF=A&K4>5tetw>=Jh_?ozOKkw+01;wz4Yd+l)KUq@6@9I|zmnb)S3A~sd-+9C6weh2ZmbEXKt^59*{ANbZ@}3R&3Lj^pFyekJQ;psDRV?LNckI`xAp4+gy4#ep*=9BR|?rvoxxoaf2$$beR-0$B2tfdLQ==nVv(_Rm0&Xd#Y-##^BaV{V3%dN!Jspw?>R$Q7M~d8WLF;QQ4`^%w1n2%{Fbzpfw+Wsbf{L4?|YRnJ+Uq92LZA#{4sD<?w_ttiPe78Vh+?p(Hj|Mwd}Xie1ntsi7D1QcmA0f$eN3i)g9$hIwE>Wh?2oU`b}JK_^{;bE)EUs4xXhs#YcJCz!^LcAS8N$S~!Xv?ph3JOu8ptl;y`FdD2U#3TH(_L`j@!>q<4aoc!sF(uMKzgrlt95?e0(jYan?kDbn>C00KYh6_i+sET|J9!XWfdMhG*)WCXFzja>?>$S#HaBem{LHeeH^&0jR=oK77?t+-LBA5=^uY2x12~xQMXM%xlw9u_d-;ONT<b)!X7$6&>8p3%FFTC3T@2jg*R`>Fb=QOMON!>CDT6@G3zfv!CAeFwgsQ=ufn#2hvho&lr*ec6HI+RiU^B9;fps}YTGDxrqu#|$KH|^%Edx3p=w}MjEm=aF1`=~4$=j<<ib^hf+(Vfktz_RGK?Jcd(0ym1Ez2;6bkcH=KKd}0cdD%5AezU;VylR!t#xQtgu`Q;=n{?qQPOf`F@4KPd8cY#1xzX~FlB=6Rr?N9xgV%ZQx7_Bwq3FHzG$uax5T*nR=&4Ts!<dkG3W!-UF8Hod*{Y>-KdB)zc@#)m$E6b;3QPo=dr;yeB%xcv%HL<D+kBVMvR^%86^ZaS1$ar40HW9I>%0~sL%ZK>K9LZAJlZyFLFh}e_Q>-=Ny=Y_$t9!0TLn0Zpfa$dzfn&fzPN!%j=Z&qr+)zF1qLMUa6I0!(W{w3Jsm1&C+zAxJ!jX2z^eOl|B(nL@>J~@lc;d<{Lj20RRJ4<_?%0Z_sQl8wb<gyD5&0&qry~xj6wm;z8jg>p_%JbJ{Wf1Ud@J}KdO5p__cmdu;x!`+n+Q-onrHntFl?Wcq^?`0qM2HE~AUEZ;4UEi@Nks5rKpo8ibiM^A+pcWE8tKorOjP--kF_x)mA>U=e{PMH-rkzV#ZaZSH~$R-(S9=g?rfUGUwRwq50Ea!gE(s%G`7G%colqu13y^teGbdWi2L?(Kz4)AD9Q+$XyNS1SZIUqG0u`E4Q{72o<L4jOH9p7N}yMHSAjGC%R4ae+i!RmV%9eRPa)1MBQX6d@0C-m_bZNMh1r>N_EJU%_${h{WURv^CQOH_|*XZv}=`a^at~Dz9?D901~(2k9bA%4b`aLt1~M@5ld;q>}0}gaecbHAGIZ=JZ={H1Mr-)J4ul5!?cLB681vd@L*){hqng<+Ut>ZAT1lA?zg4yFOs+t^iFp*p0fXv~w#!v<w202P`H@SWJduR1r-F4EdGZoeIE}g8DL|pKl@-J83i@V=>{G(J_;D&b;R`n2#Hqj=>u-Jo0n0*1CDPDahdosXkkGhEdnibLd6dl{^=;<iR$L2i}A^;wIiB;BxTs#aY&nzJTRk4h#w!ID7O%{jb0eM^^ip7-6^t=ikpCdAH@%)^Y@?2g6S_=1*~Js_ld8Pwlur6$^gq*)b!<#9xSsboEatfd9mGBB+D0WgY$bH5T!}ofRKqlMN?nfp}G*_;^xhYdBmyxU>cFsuQ)|nXKLc`pDCvmzuV^YBGusoo8_vS=rE0{!Ve4yrE4JZvnTg#s7kBl>tBVdE!QCxdp#>yS#%!3{q6hZ~*j`ZQM=(qnwPCrmxx_2g{6S9V=!48k30xPkYSjX^D;g$OSyagJWBsnaHyK(=7yb&8VDV?E_p#(H|?t{<iHwb|vJ<s+CdWL0PHMushvnSa8+Qs)mQTH`C)+s=b4Jw#iRoQbzuYO}-VCh_+f8iQ)M_^`AqHHPBAb()g~vk2q$GAM;`}K8PIr!ocv=W@sJbLP;tintNymPrvgDUG77L|G6^Vp&#vxi1qWt611SG^O>4yS4?VNfwUGry-Pcq7dS`jD0~Wiv5EHhfa)KoDI*`=OT9?-J|ezLBe8`1#CNyfD$cIhHc$0d8$vE*X<~k9@bZ!=GC3kHBpD_fIH2{4mL+q=WA_e90P?>j!^Ac7hfYQym#<q^`WsF}WWUZx-;8S@h4!-r#=!kql~y<Fz-s1!+3VBI(4xA^7}aOnB*#*$ku6z-`>sS28yY-%o6Sc1wkO*Mm3Y|drww9GiYltda*nAweyN!Y#DofFJ`Xnm5v)|X*oKND4zW3;xLT>hG0IuaKliRI`U)yRX7QN9H)%fy2w(1HW`3k68HOz3Z7|V#(WdS6O#R3`)C<&inP5f2quhY04^u*pF^&@LoXylLvIt7m1VQe19`l1RLm@&Jz8YgH?_J<rN40|#ARE%$BWp6(KVVC%`-CbE>FN}PgIHm*GR-6Gy%77Av>%zzfPZ;kkQ<>O?Ct%TVSg2EDqXdOYz0J$n2J<~3nKJ4^xSXHr~YgvSV$4us)fV3&{b8qBM#PX@?0?#RfGVg#V6lyZK`$?rE3{i{EJG6sibRn_e@)Mi}O-KOD;h!_eNo+J{-E@ta(r(2YEC<%}|^MaxXhsRYs(+5?ypa3fHi%YK}j1$7WAg7qjFf77qVFkVVI(PY}gJY9IS9*Fs0av`MsdbQpRFSP>*7JG4D$wxL#kCcLbn6lA0d;-I^69lO`xTBE^x>xTdg)wq>Nx;;0_#YmEbX8l8o5$#Y|eKv_?A4zN57&<X!_t>|dvLVYa=dZ)3_A_=#_oET6QMlL+2p+Q}D-Ev)R>I=>vOJFDd;d~I8T(hm^ke_qEGT#rWIS)V*?TE-X2B5n%DQ8OC3)nZI#Ab~u4JpaM3OiVxz>bp3v>FiMsl>-tR1~7Z<Li_n<B-rm|Pm#5k+;ED8a;Cp5^PN)us^!z8+Np<j5gm@xVB^+S7QYd{|ooda%4(A;9=7Xn0bMPw2W#T9t)(W(c#lNXee_5)q1HyEKf+xxg1Hs2hPoTE9xNIMeDayP7fVuXJF)K3MUW@NE>sgVaj~A}nBW@2H!a2g*~C3v+yugg257$v=f4&F^<Zb=r-#5{(Kezp9OrwoksC2DL@Jyqh+4yRouT4J)FA4JybgrewG}jv<xcYM}@@!#^QM8*+`9J(Xrx`W5BX0y}^O)5DO9G1VceT_+?@e|(83j%kN`YisPvr<AcHL_Vz<gINX7lLn@Kcm!g7>q^nX9+jMS_78hhw{;?y7vk0uw8NY9%%v-a03RGJ2xM2CN*ZUj9Ca|h$Hf|>LK$}dxf)KwoB%88A!ONM?ID`ybN0$&2nrYLf+UbKhF+W6bJnFSoEU;H?S4gMy&566$p^<^Cef2Jrnw&E+?06|kc4tn4fRNrvTEEF5YWHwq?^de8&agD@>RuB3I5w$D_s9%Kp3irs5Tm{E9@-`j$CaTpBg69f7A_i@t$4lWo1aZNTurBUKs3YDm2*saP_8Rd=mj3Y?i(&^u_9NfqEkk&bDd=0guR=R9>dRe>d%?VfJ06Y<t45vq1ja`%~)L5;00GuR*kPn$hrZ;mOh`+iJV#+wdFCTH9A=8}42L-p``B;FY&G&1C7J$xp_(Q%PrfrALV{zAim30x6eE4;7aX!C!FR(xVuR^We$Oy+@@7&5o~|(xYW0ii2_0Ov}>@IL!e-5mR(*^OVxmqK-y$U5M`My3Q=r*bK?i0ZSKjrFxl_kx1@$yDH&t!TLqCBPPd#&r$GoU?DwnRzGg`5sJhRIW}B$=&-#Y@pO<MORkNbo}G>crS%NnnO#EYpAzjRT)uQ<atzYo9y%Q5$A6&WBM9`4%@^W`z0r64)px$jKP(G5Yy7J&GBpe!-gm3aZ>c1pDep^}t+bK!%Q+S11}gO5bbX`M!FL#iE;S`U|KzLlE9QLiBrolqBw;2u7$d7gl-r+gj-U6Cb_d^M!TU2aNmChXxD)-bI_mLa$|;`>9;HdkP7L8LlDXAUTNQMlKs73Tap&=`XSO=dK#M`<)tf?YkPCGv3`qEO4BG7C=zF$0oSH>++F<hdX=C7j?fC_DUAF>FNKDL#0Dc^>nEhbgjh55}isXix*<|;#9Z6MJAx`7dt!Yfc9W_Vf{jc6jPTI|;qzjymT-MR0VvlaKQ*Rv1J$x1ml;wx3L#~<X&>oOXBtE;=LB|>!a1-%K5~D3zz;ob$I+%Sjh`$N?``T7|^E~i3u}=((f>M&xx2!$c={0QV52&)Fg7!w6IW=*e#$QFP2-<KL2ws$iqgHCQ#l3QGI<7m{7i;B2oni$gp|PHYs3b_~da8H|y+4@mBi$^XO(#o&*FIA0HF#k-u-S(L&FCUfIs?TXuZlwWr;eb<)*RA*J{1P-Wf9!mX(x6v0es$7F1!FcVlaw!tgk^MchOh=`vF$<WTCtDygN`vL(<0yYN+t=1F{wK$N?en<c|bkHHWHYbCvJvn(6I(LWQS5r*nM4CrR0e=17|4s5$s=RY#3w{~(!B4)jFIUFTusV83&D?&-^t{Ur%z@#^8Zr9NrC29Z%29Q_mk&pwVFdA^3?(tbNZ#w9ViJQt;Vvq}`TN89dCDC4H@?L?WsM%jOqT7d?jnowiqaykyW`B@*v+fBo=8^-(gPzssPt-Wd@FUaB0st+>E!-(#uO_PBsAmbgf>eHb>BnnBTqK9WSclzDPIKjsvyQ>TtJRAGi1#WyJh2|slCxL&@lx}5v?cV{#Mv2H8Isrr4WmbS4krEl|XcEc}*<P;%!@Wm8*Du9;K4d_xKq6!$4As7vTGP+oh236Zy3eJQok{5gV+9y#k*kgqmVZK4fR?oZ+6n6OSf4|Ig@;%GJD+&&Z{6=y;o*HYN71~I!ULT<k<#7>6u$5B&<1A*Z7B8)D|^iyrKoCfI@2LU(SVeQH(J7@!&MzNY@oVb!lxzpJ8BF*OA!4KoX>j_qM(+A$I(b~zXo&yiLuTN{0{|_t^~p5%*kVBC8*Sj=BK6vrv9^byuu@<6|Qd-um@Lqs4Ni!0t;S-ZnJ0)OhTeE^<sB&5mIaFE{1IL2yRML^44>|GhYj|^j8B7q)wEmfi9#8{=m6Umz0md9;P{EU4fiW+-kd`qqvH6oa$AfGO=k+HFU`7b{UpfEswG3P>r+@6QNpWIjn>8h}fqOpW~3nV!r7ooWHXebXP7m`i2D-*4iSyU{sNOdxxbjQ3!2rpG32+*r<4n>vG;=DpyMttsE(J5my1uKXb2v0*bt9$>~^+384A<42P0FtFZsEq<p$!{y<<kxY}$T-5c_;`(&X&?NLd5TZpD6tJxeYt!5(%W=KNsPgPSD2?Q^iYRsqeZ~YhH4;W+dyPL_9P(7YPoQjcNX*m=v%(EyE?l>==ZFBC|xIs*$*c}n2W-h{Z?L<g1lzs$V7{A?<KQwMvtkxjE4+y?BjJjGnWIy`eg5)glj3LQt)SzL<QJ6w7$h{nm*yP>g;C^cgF6`jLd}5C4r&0Gb+99~_XAQVVB~@fHN<$6}DyTR4POgX`f0bw~<Z8fT*FmTtF7-a_+2W+NeA{eDoj(q6utY(vja7SjD`Pbmh+=}>%TdL*h>yTy>xP~hO^C@~L9kzNdFhZ&fE)x&WK;HzuLggVS&9@IJX#_LN8;Fxmb#SjQoY%Lm=xmhjTH+mT+rPTd+W5S0nbVW4VOYgcn}|gIo2Q>NFbjm3{1-j1ZW&q*FA?Ow}bC$nlI9nW5f_;UzYJnHJze$gKxj#zgok%S^$iAgEBG5TxuZ*@ZlO>sD;-5@N>4Gm_tyx12;SWm4$UfW7;)$mD+ZH#=J}v0%KBH6gc}9LbaZ<JLo4~zb_<5_F|Y{pUgLxTxGdxIi0B1?~hKc`{+y(V#?&`Yj);h@X$m*T<kRyDO%4Eqm2b<8zGz<wC0L=d_yvZ;i4jTW&|kHN#oq3*A7jE0XW||X-~w~H+oS=rHT(LIyx8S(khHRlQqo#+rW8aL=gG~L(@@{6{{Ph&sA&DT1X8vwwOFUXFM$T!g}!9&f`BUbav2QX%gbJ?2}r_%>}^wK6j2$(H6bwhrsKB*jF&+1s2RYB;1n)mY;EU`7^Fl6qMmyBgwgX@xClC&%CXkBYT%HyrXqGxUFrd%T~iCun$yly$FolJHn=SS|M}E2D9aygGAlS{Rm^9Xn=Tu;&2t~RIMpw(u1gjrx+|8Tt#n6b}+G~t#%OVBunb$u@TQbu2`@jZ3nLf)*G@uO|*VECeC2u1cpMH8%`aa$ywH|OUZDcJ^T;R7GNX*9ReO!FQP!Ce+{D!Cy=nTrIj5`2*K$%NgNf=Xch43a(1SuhHFiCeIhQA3vlO}{cXVy3x`KG=N$;^?J01TUtcuF$GSEcq_)5Tu$khJ346-|RITD$di8e!x<o%S&CYC$fTu%lvEZ$U@Mw$k)!y-|pQtlYagTFGo1<x?TRXK->R`It@CV#{L9tufGh#l0V;WG0<<HW?j;yHp?u@SZt*N#Z1*OGy3D;R(PBM8V<n+xsQT)J<kSP$xUh7#8IhZTK*6FNEP6spGtb<VC;$x<KEGLc}t9yO_%P32<zE~3r9kp9r3wE-OtJUAME#`F;VRqd)o-@Qv0%)c5*Ck6=y6KKa6W9RxE!+p5r#s8lu{n@PE_I0!xQY2DJVC(&^BA-CMdLM?AS4E^`_xz8iK*4VL0S+Dxz7MtmXcI9DJz`6<;9fdBSqqHV8NkscV$x!u*nzRE}EAW#K0eg7ZmBS(k;59iu5`~zaEJ{e!IyJInb)nI&va55#B_Y|9!4eTLvL#SznlSoA+h8GLQ>0)ZoKvXjV{HmEYwS9OqwwNs3fX1+DL>f`~BXrV3O>r%6`f2LY$dEAXlom!@V-lA(D&-4)By{tVrgW+~b@XEsLEi~9#26eVPv=+e_%1q~TGYYy!T-e(s3te0afG)8Ei7bi7taIkLr-$ewShL_QzWTWwN#vn}E4)1ma+e3cg*Ad(kjMGJ#LWD+W4%kvP^qiLn9cx9HJ;1W!R`ZU2Q=K5v+YyfP@tg4ASs>h;1bfo2H9+Sgla_bW8=6LjH)=!eA$tDeoy0Kb^iTtDUr!1jFShCaj-rI_zDzpDKk1kZa3(vBEXcJeYRJvM+^sG|wyYI>174ajgCwcvxMG+Fhn&p-WxLzm&h~ZCk@_wVE$W$in*C7;zrFe*ElAaV5Ni^b@@M9Lx$))M`I>f8NV=W~W7E?yn0*l6+j|$RgEv)yHq&B)CtwMuXMDa9sjH@POq+#OPf063BU>>A$n81F3GVM`C(x)XK|QXce%PQEd_aDYvGA{G5fPU1U0~Nm4oUN&Sgm(n1i$GG0=*}AUK|GlyGvqGAv5-aLm4x?sq(<Njs9H3oLT%8=3>i%0f=oQ51+#LQ}UFx?o9^;j#s2psW5G1^RgLy@^foMsL{?P;<_9t6m`J*SPeNN!Ll3Xg*g<gzugOy)j|PdH%(OWq=$l|l-E(L6n6$`W<WPZ5M_=nU;@^;E7Rwdg`RvKp)M_J?#G!oVImN3im!YnMQFIFa@0Cm7~vBw-j@FOi7^Z-?7~hAJ~_)t)T7u$k<bJ}I-?a&sCCXl0+NP?Ps_YIHaUwh#adK~iYS@74^GYK6#`-$=#)3`1tq`tX}314ZH)fBE*VS+0yV^ayy2twqNSbbxWkIOgnNGsl8=yGw)9FO>^dj|zLe-G5`20ycg-N(JY^eB7r6-!6n-{{Lo}lod4F&IZ7sgxCrL`r*e0Wf*_bzha4itQ%y=KFrG`U7?xyq{>xzI%LJ+v%B_j6smtA79Y@kXuvP&X+E2R4JwXNGa(QxdOoLx{xfL%Q`X7($}6;kpu@wP37>JuQowI!BBQ)89{rR+511eE*5#JHaVog3283or1&TUAaH)3L3XZELVGiE@IV8wwF;00-|+iJ^tS`KbEP9igXKzG~!SWUpwO1GBavL<`h0&0HpPp)+LUg;@yjO$75CwX_ROGr)DX(bJn%M;dG*lGfzlKsd4tS|+-I#kMOYIN`3S3_3_2A}%`~2Z$br1u3!~0;*gC3J-oH<6<EnjNasjSM-zhD*ME`;woXm%(()BwI%h40je7Td&HqmH?7ux%l|r7TJMPO#V-e>tTHCOD(Go(9>-RX@lIx^C3nPe4b3GUfG!m2J0AtQWnSEk6!X&LTxbb($>_2m@RwldN6FrSRp=03bUq_DqY}@ILL4i!Se$jW<Gr~;oZ2tZta*$P2?y=0;iNw*-A3pE+i{pAw;b&UFe+&p-+j#VaWKm&7cO8bW1mr@6z0JU*TDl(W5I}2cx7n@l7?r1AJ3Qt8Rrij357F98!F*Oud;(Q$+dI4NV1hy1^JO01&}@3pwJb*?4>|==rtEmOz2PtZ3;hE*T6SlTauUnLW1PV$)FEQD_O@JX~_mOZuez1Qv-khj8%*$pnZJ)SjBT^NqRnDiCg;Lt3koZTJRPpxD&oNI5Sh$gY_;_Fz$-GhO5=nMS)Z}!hAnt&O;~-vw~>`%41zlu#!EcKM@sYV5EZOI-e<1V4CJ5t4;8r)h96g&KX415;a+8gjyP&{`?Z$`AXS9>%cl$X*xJg2#--@-B`N>aB&-{iQg~>6Jw(O3gG`R*JBpxEX`7!K<&O1DhcTvqoO!?K8tLM8=hWy6$v0NLB>K{iPNua(vwb`3!dH=v<+EFqLzU!<xpIM0M+;(27kiVzdqHOa$_k)T+Ze&XMRr4pmFoQCf-7RcU&MjzqjI(R%GK4)X0>oA_`Ld3Wy}S0~2%DHOzUDW_KqWG_RiyKTCKVB<bK#L=v-6S0MkAduiV-J!akU|6J&M4Ddbi`RdN&lI*>k+*pYVaA~42&=(<leQ<;QSeR}d4zwRw%1EtY33_ZyPkB$s4W1>M)wr6(34>fW>XhDH<h4~<7d6;2-Z5I!eAV?!G=RTu{u3e^2qE<WHZhA1=n2>B?M&9TZG;JFJCk*%G_6Fn&Oyyb>_2^cnnA2_$?lI{X}r-)MsZT&=Wy2w&MfJQ=^x~g&!2}ZLWcDcd=Nfsf-~=(pQHi1dJ^P@*chtOEIvXV`W_XMGk+2O>yY<Llqu}*jC5wq^gb838d+ZFK#>{YRvGE@LJ2${XeHjx&<K3s=FOi+0zD?QN6*_TY<J2C%H@uAAi}g=(*zzMP#x(_fleN{7ln9!XM`sEn*}=r$uSnORN|yF1GcZEL>VbsDX1Go9igA&UorxWls~52T^&hTIs~LVqRF(?=QGM<>>~9JvRx?#by*S`^<MI&k#Aybxl)QzoZ3WS=PR%RmW#Q|Hj_fkS9^O_)BqM6hGm{4>2>+?VEUXE>E>mkiPbXlJK;^DETfT~lO^Y%cJYVdM7L)~57-3OstFGMNa_*fiJr8Lq2jESoO&jtbMUwOp9&Vq>(3fev@k#~H-LlSA~eXR2h%50uZ^#lc6(v$UrP&Qx#hgI1|FQ7I*Ge)A#8{n1Unptv=UcQozDA>PpukJce9v~D{X^ditb>IJ`nSsDMfIl;Ob2N>+=dx1>%Ro`<cc<TQ*k;=RNn}s_8M9_qII%qoZ<H!k55G=D|x7HCj{a^xuqr3h%jKxuglYiT~6JAM7c>o@ug9T^sYv=R1{`qL?<zM3D{`(+iguG%HZBkA;zP3}JDo9_C<O=9T5jfcYjWl8r8$8r#*4=8d<K>+7V?`~ee|$wybm)yntnKdu9;^{&`I&<QWs9+3Fy2shjc4#F3MGtPFIWyg87QF5Vy_$Vd$D(-*Ues?B6=<cMM49`a|4;TRnKue4*K_3$`ujG|Fln0=gjM?cwjMnodM;{Xt&8M|j=0YhnjVYBz%iw*;B59gxNd@sv5ri;DKg2U`LAGV>H;uTT%6#nsS$l{7P52W9K;YTaUO9UO3SwMW(Btb~MF*eV?7*Kw^*zQ&ev0qpq)1ZYl+4at3?|v8PQ~a2ZUjaioqDMP_xxUt-RK(p*f10rC3}>Cpmusyn&e2$ha~<2xhM}12z%>VPNO-dK!gVr&`rSOmax^w4LF1WtBuf*Kf3hPGlyV(7jH$$0RQanJqb0Il#>p5P|T${Pd+p-y-=(SoTWnnRa*I<d_anOUG<c?i8lY$tTaB(*~(yWO|0I}EyQhN?AT1cxILqR)6(EeG>4KY<a<FX)kR`42yZuW=m6jd@Xe=VhJ{ZGSIY^<?*;p;Xbnl>!IIZUd}PU5BfK8psuZ9(C)NNM?VRKyBy*1RwtR((4vsl$myieQzJFQ+_o%{qIxU!gdGeELc=t;~b?^HzEC`1!V&8rTg*UK$Esuf9cz-^_AXM@BcNu_RDgHRZwNa&;5Ut?9>Df1AR()mHqr+jc-#1ojDJ22HBA=ad^oqB{JZ%b`LJ!1n-*P`80>3sv3@%1HSS0~Bt@4sOy>PblE<2j8wPDl#*=@ZXqOlnP>!zja5QiAi6&ji<5^X5;sa7PuEXFu;@GVK{0g0iLJrSZl<Jcf)XU#>T1X5Yg1G_URKG5dDb0>umSQ=1-ND|d|1-V2T9O?($PDso4s7cX5-Z0fAiPyS-;}W1dQ45zqyhp;ey*alSc7UlS4IMBj3WvVpP|t!O;*=UV8Bqyc{~U@dilN1Lz`ha&p)k}X`O6Y)itl|@#qY_U)M|*wt7)X#tjgg=h!8mhQ@&ns^7`Zbl0lk=LN1~Z23=OQj(X{#O@vQ;5zC4LBRq1Z10K|X^YYTpZuz}iVx_N$#lW}GQsDhm8cn}y3fY2s;>Lg+vaY>vd_VH)*>mjW62OHYkp(7WBU&}!qS}S7ZmxI5O_%hV(u?tXWghfO3Gb)=QtDM7FIF-UqsU>z--9BcGa;>se&l|fUz)`NDBj$oGRD#TtJdNg;#<PHbKP*cA?53~gR^)W;NcHPhp_g=z6h^0eS<yJa~+j~?7$*t`w0xI#qpVr2bS%k012dm`?OpX>#dJcTUL!cU6Y**C9nrHngM^xY8UF1C_|`tclr=;xJ)+|YJTphj5yGv@pm<v$NK?-E@-1si^U&ZBwGZsN90@n5rNS9EnJKwG3vw-wiJFAo!7MNB{VFd(vg`La^M9*o1Z}as+XJ*7(Q+`<#GQ6Gy}N95p#-B1U?$rEi9p-yP|hVK+B8hx-Fl-3lK-|tYb1FY3R36Fl=Q>OTu$_Rl1oLPgkxhQ-)m{_PJ-Vmim|=3CX0@&PtEKYXDi<7-0$T!JWOZCn9|2iHLe2EvmEg;hh6*8!+}DU_`d*`7`w~a)%DU?suQVM>8sI^6iF<zTn75yz0{hmp6HV{y{^<eM``uSXk@01(YU>pQCy3`*o}Ay^WAg5%rJxbCDqH6B(}|Bg$t*ov?^|R$bvNDH%?ns<=k`OSbR`m4M)DfPLuY=1m)u-sB`fGTDY0bc0B%s$KY~_Ha~ox-Em!AO%M=-YZ&c>_o6g`|b1bjUryO^w~<&H2^_&P35)=pl?ubf+vOv=dKGU9Wctt!uAHewK0*JrogA*A^BYXd6~tvBJuDU*M01f8v%yF!((~pkd(z}B*UVK)wi$BFh*1_P^XEw=+LT7UjhwKo#<L`h6|{<q&z|ZU;!S!n#jmyaSDPtksvaDky@AAe^cxa9AQ)luq0fUTW9H@&}R8N%CC_WjPST0!sCEx-9iA|H`DpvKI>itt$Wxs^?fqkd!_(ZzpvxDb5elqmuiA+40+GacsKZjG2h)n=yb^h?4u6`ucHJj5KHl}@e+|7*w{kK)EJU!?%zlUG-1}#Y-RC4<XvZ!o>xg}$czUZ$K8hLFIjEmr7~#=9?Dd@4R;NtG5zU70kbhaw)zyX>mQRLosvJnNZOf+AT3lcJ85$`1^FRVkpz!VQm?+|qP3QN!EMU0rdcKmM6duVsKK&o?>(IVrnR;7!m8ZvGdG}>JJ}wrB0Ncbl8I*+p}eU3TjMfB3Y3OTa7FJ;o6K>GyLTHKgAy!>wf;m&u8;x)ZX}FPilMbFF2A!tkPBq)C3k{Oueokq15<wkw$e9^0_aCTrf^nW3-mQHu7`+T%H&&zf0e>v)9#xl%e6ldNfBNZ$%<_j$eeQwER3e#f^aGHw)vuCin@Nk`GVY@@rN?eIH526RbL<XT42bNhIQa>I3*NV`3W`<<+9wbSHBcXj+rx)dnc*_z+OItnk!A8FKJ9xMgC457g5<EJSDZ)N3R&jIB$fnWJtZMjlL*ch!pL*fvXO<o|_p>x^zuA+|zjiFW>B0*1`%Xwzs2&3J07f4y2tYB}4mWe-yCa>-T>-WdPVEE0Zw)>>bP-l{&NVa(fnOm~tKu=;5H$mv<y7sDm#iO2^sWE0t|vMg!wefaM92CY%>1h-aRBUqaJWXEjYd6HhtRthf#d_Xcdv$aAQ@6c*M6Us6+H`?{vm&l@LRUg}%@;!C;L9gyDRn3y=O7*`|dNB<OO>zKG25#m-IdaOTgr%vEqIY7uHR|oh*3kDY3I0$sHnZPJCL=gDOil|pjvLJ@z8>Yefa;Jzp={zA4Df!L)Z(~YlIW|bxQ&Yo8Y(oJ)={hFIvhOh&Z-&|BO--0_oqWW*h=pI$Lut;1MVK=tI?e!qe1?LXoVqptH|TQ&r-=tPGVeqAXg<07H}v*FlM}VO0m6OMnI$vK6332)VRgZ)VyuYjlv0cRkO7`5lEG}^2M#AQov|&GTqnT5GS;Enl>z~ls;N{P^OMdyh0Xe_{m-9bE3%y|C%|$x8aLJ)(eh1dgRt0IL^$1;7?c!cd9=uPBaE;xqB{0uMc&2P=dD`y#2CR`GlTjptq5B7WLLeo(w8lOmhf%V*bK)vbGt4Twji1$hS_2^q)O9@c}UK}+voK|A<8c``eAE`!0t-x8d=*TY8MO%Z$n_vLhQcE-s5k!2Wa4C>41#=KlpdlI7a<aMz5-rWKc0NO4aP#Z}_k)C`r&I24tk*^cxOf1I-r^H>!_zwo-Wg2{z4mdtnTLoip+2oPDEU%J)M_gg}7M(@@_rwl<X}GxRfkT1Hvk#hHRMmAYO^{U<K2B*OPs%JOEZ6X_e@`qCGKUq;=ErCt~Ov2~bYA#6>_miLT&bv|e1zBAZW9Z~W^%N!K@zTHL_FIYtM37(3d1aa8YC7O|{Jya1L@{?0TxUVJG2PqMOglD+UDF<#WveSZE$7_493|V=?;s!<r%}>cbi97yDO-@%{Qw#WcEpE}wB96q^+z3=tW_Md-&6VpFAjBAB<qCn)Eht1BPP-f?RsWYUiIcu)YXmln!5LcErJN-QA#`UF`Q>ziF(}oCwT@%CA4xcQ7(dzzLP?KG`jC@co891)`;U|L&cHep?f3G4w;wvf6v8A?^!>5!6z!=3GAoJZD01QhSB+{Grv=O!qR%C)zvAg4z}8S*Ca8_+XOk0%I<W$y6c;^&5awCAJGhNkROh7k+f*1P<I~*)V0syBcF4EmmucGgon~{i0y(+Gx5F2WK!iz@UhkKVg7Jjl|8@XIDp)#%eFj{GUjLpBQR}^Jr(Q4-{lLoWf*3&RbV}E-rY6|5)w?M}Y;X~(WDcaOBx{z8H$Z&|7Q9<>+;Rr}ZiP%ny`mM@{aaFq=K-B`2_~FUdlAisJIWqnu1QdLhy1~>u)S0$$PViubIWcO&32`3j&(lNIX&(T_9g89dWTN4-%g=K%q(dV@@B^p2p)(&9vi)@<|bjVi3bEikX=a?!>66~2bBybDSlYUFQ?ZnSYod$FfBGY!p*_8m(?kHosRsq62*<7IiTP_OB=3wqb$U3lh8#~SakNWj;G#JcC4NGdL&v7;j|=XPoHnv8xZ;jrxB+UjyHULx}~gsH^vF;yl7sqKG6y#<A3Sm2HtTnnVMKPL`X04Oz(Tawiffn&;-N2v@wGpKMv0G(h{7jMLPb&@#K8;)AePL|3r_X$2Hbj!~C2P)COYp%4-|y$n-7+XBH(-Ez=78r@qi+L_e|+&qG@88A(4gZPCSiAMEESAnHu!Yq-Af+KIMtqNVJ3W}HaIn1_&54C6jWFWIi{(-l?Lu!<yk2~;WH*KkdrzEDM*CO3FZk)YAU9=7Zbo1ro~TzGVpREqJyuq1_wmwibQS{{DD&Y>RYDDA@VK^5L|AETvvs~Z4sUHuI#K8N5O=&rkumU@6lAyV?C1fO8;YpAg=@#xGBMLV#hdBI&I-{0e19I=1&t^AE_xiYfs0qE2}3UOh=sceo}$K*TDR6?FGAV<MpOm-zg!7=9%!4Ae1?Ri5N54dE(fDFMEU=2Gr#X!N(1bxvc=<rKC`4V+8K;ZCz&PKshIA+7i^vzj67lOhdJk(?hqN8>Fu^Gi`g?Tg8bsdw<5n|wbR=JztWz6joG$0I`Pjs2PwhUQ1KnnpiTDV={4yp>*q3hWyQNFZ`@Aq4GwRP(bKWCS%dg}+nBo%|Kscskdtc1k_boljs1=gm8Q;|eAayUyhU9_!+v&L15&0p)5swpBwekkDXeDl*wPnAd?0YsvJs}BmGROBmosZ!QYvx=6L#{37lq+ey7)|x<;vVM5#qw{I+m2)bzf%L^u_k$(>2v01z+Cp`FMNCAQRpqFpglILywMo*wFC~X*(1bwmuOqcaNCiUH)L2K5EtWeRJOPgGLfj!W$uaP2HpzTc%*QI-j&BKu1*@J9$-iR@P!mugKZB3#mqT}MO<i}i<~Y#F+SDNf_Ur6AnSJ<ce1Mv;d|M}(dAJ1a#gRoqPvKPBQDqhCaWBn8ACM$&uYFKeEUw7IIw;^8pmF@G+Qk~SZ~2OCO&9bXfFr7Ykp^3{ycPX=Vc+E9dOlYf90*SJDyfrdUn%)00lPLfdo+dfh<qrTaDy)qy*Cx_IH=|#NjBhH;C{DZXIy~Y#L<^;z@U7O^B*E%sGKVGU4qexLTlrbE`VYL_9+ae10WeUGab+moTVn1!8iHQR}OxoTD;GB?`@MIXkUtpx1b<+!1XN0|IOQ1?cp5SV=8srpCG0V7y3)th6`4`Y;xlKm3P%st{na#o%et)o&}5=|2S|=Zkm?&9?N6pHFzFvbaQs(c+~0*k%QeDAved%u@n5UVwep!@dObC&gBT&mvhQFM4J;%xDbD(R~n~mfk~RC*A?!E_@y=E#eVB5vVb<L#fP;_Hv2(2_CIgE78zY}Pe)r3h=<r1aOv30Z&nABgtI<qn+O92+=LSR{~*cL*qhKRcf&tNR8-xkuED!0Z($tEmf-HT!pOo~%y9&;A#ye|RstkpbaV|o)S=QoY>`|17Yd=YW_G-yz^~rbN9`R_GBMS-q<60};*CXRp>eWqgQs88FJ6#tEw-EyUd>k3Za`Z===MN2rX>@CFh>w!LN|DDhRO6o^_&NhEAb=FFMo&FeTtci6hiH?Ap@}u?GOCfV7BLg2!?7|{HwF=<(AySjA))nK;l;oFVbqG<?!52)3ZlZ>alv9d0b1X`=gqJf^Fgi<l1QM#;lbvl-muQzn*dlxeOA-T8x{I$YehRc;QO>V8k#-5c`=XlOuAJiiD6vG{D(%V48=yL6Nt+iPjXj%P-oSRuUqTG=$=_XK~hEO06tZnHo8Afdh8@KmID@NOm`}Ruz7*ORi`;xF`LFb=^(6+&v;``?dLDWpEf0x9hY{iklc%+|UT5%(_=U1B|1J(3tU@xww5E=@;;00;HfP9%dmxOt7GSNMvh1r+RpNleI%|;UiRRt*E(e@9s5ODvIYHG9jte2#-75N*Ou;UR6v|vZ4Utq|kslY%72%3crzJt1pA*1vY}gmk|v5Vq<T2I#Fnx=HU@}#S`Z0R;H5keKbhwNZ^h-n|-yJ`0S%%ZI71_abLQ&zM7zp9ru68r$Ls?_;wCVpG9`!{B|g()Zk_f5@?hGJtjYKyAK1ty12DvOmN^~p?m858AHVU1me+8pp3HgA&F2A%}qaP062-BNKKb+BPUoP$C~xekQdkU)>|n{prm*RE0i#EMRU3K6C$09#7)gTuFca`)D$`Ow3`jYA6jnlfDWhUq6I>1NPrt@KH{m@U<QxvkfSJd0-bh)yy{(wVPGSP?h;ww%LyQfr$)%o=SUqtTMrH?c<Db=vS{an$xd-uQPkxNjraG-tgc-k+MkZ|Se#I4yFftNf$u(pNblWQ8y>evoBF75Dio1Iw9jg8y8848%(7U)99QrY90yHoD@=kwhkX)G7^EpRAq|SKNKQsLH;;sK>4X<1Okc`Z_JttGO)f%a`I>dwZ1>1)d})&g8-La2ZQ$NuA9vK?iIr_Hd*)PEPp-QKYo%56NwTlK@{MX>Lx8t~pg!k6CnmBod@Q1}7j?@2eL7D62?0y1bud&W(Yx!WaCa&n3wCHl9MsXJa=@&b=086Ax5Kpsw%sdnTo^dP^l*QTmE@arV6`#xYD1FX#jnw3LW~kor`7Zb<YxH?u^V6KSG8nh5bJ!m$cY2spxddi=}bdnlS7U8&-oS9XcW|{+!~anKMWxa1lZ3G8GL;IjzSl%<pa4(cgO!JLzDsto6n(&!RH{pPEN8IrHyJ<n4Ck+_{wtD?;*H*ocs&lmW-;G%w+v+<nLdk)h++)9PuS$f2R*`NCB~v{w6p5za<O_oQ|T!AS7Jh%1NFq(ccZ4Z1(kB{!X9^;9o}6kVxS`iG{S{et1=bOPmqRqgjcEF3yBT<;|jTe>f#g;rY`9&0R}=(h-d~DP~1?htLPf9T<@pI`<8E_##IY&CWKIyEn}Qxlmeu)c1ej`9<8{mJfZW)@|Ie&wo+So87+db$(}<G4K*RVW}@V6Bq(Wmn*AtC(9$b0k+tydV@Wq96FXhiW7f3euni16H9Gf)*%v$ny|l=tS`+8CvM=rI;a7CT<hrd)9>J`qYuyWj<6Cu)UAg#9k9G!)a*l_^g#4=EN34)+Er#_TJ+Ycvp$O$dm498@rNHAoXbkB76?0}yMl9P=<5(K8cvHEr*1s<2^Zn@Bpb=*0JcGQK5>NQ{6F7x5LKol06#?*8&!ta0@ljzK`8i5BDJ#k4r26I)zR;|ZSuvM&}mm9%8mX(clsL@i?l0iWhzo&FrujbK^>trHHv^RCsBVilYKbpH0-U0wNM<LgI@7A6VerHTrh&<U^VM3CTRc_&IiqYOll6?ox*$igQROVpe};Q_32M``X@>m`QUl9W46r)ws!xI^~I$-?Si4-*q(;eKQepSuZ<$8sI6d|*)b9p4H^qn-7dgoj-RfPCQm4Q=zVuUboryp$yH+cUPm$|ZAU{bgk}T&8ylM!aZ6P&hj=$XQML-qICb=IoVRstsY9fgjc%K3+kRbZTi$7wMn<BNZesTN{zX9eZXb2YLNY&o!HYEp!vbx06QCPm)Udn)AqHZ3zjH$RV)x+-tIwX%7XVreOuVTu4bO=v0cln_rCQ9b=Mna!pIdgN$A_XygSwi$^$d(Qt|A9fu+l#Fi3L7+i$dkmbin~k)y}81XM74BBS4RVv*dX@236G#@Xh@z4VgmN0E~CRSUxe`lxRYZ);Y4dMLUi)U?!hTg6vRq-8)6nf7CG>IcyyB=B6O^m0oA{6lHwU>l8`DrNF!5cTa@f8xkEl@_p$N$jz^|$J9f&CtzX!)(<2@X4EV(66-S`Ozzo>T1W0AwsW6ep2nsxE?<I3RVN^1*&wk(BpzQ+tvd%zqmcVC>?ty1Gg3>4Eo6KSHl5W|^aKesjUe<iAz{8*rcKGZV}uhEER~w3EP=1x?#g8im&fgS<F2pb0;6EQQj&K!g#29!--Sz?(X<d#-~cM?)#|JesORL0<T)z=QUr!A1Z|vnk`dBCm-V573Ccn$4%l;5`$oIsO%<!Kay;ucS43fY$g^YHInsFkY6>bZu;Et#Y2I^+b&3M_95Gxx#~V4vRPZSBdC2u758_0!`4d<HMyoKQ<*iFf3!c!yy|jm3s$;EVzW{&@$i+b~fJ1ipuF~r*RQ00>By{LcsvF6#3?d~gi1<g-R=&`na9lmm%9J9`$4+Ko>2f7KJIjSSCui3A>*YY~CZl{*i&nG07I<{pq+b-$+!4PM6SscRWu<aY9|~WVKf*Q=X5!wMRG?Az8I(K#qBtS1swZd{12rQoPxp0rZ{oeoO_oDT*9nEX#zc|<GV2~(9Slsh5{;SbfZF^9Cv0m6^e^xgM}!a%m@vAe4$8palUYUmYpOlF6am#+Xs{ny6bvOFp0$nD{qc)fNOzrbMJRe%KMn#El5^XX+(#_bSj6cpiWGA|uBBtJp$ZkblQ4Q11RWqlOHOb>U$`b1CZ6Ek+sYM;bts#w^<G$8p!~e6EJn+`gyC2brSr?R(y)*Ot5JZMw@8Q8<1T#XAx$9A!s|qlWy4<@Ca9TiaK0)Bypwy|2Xiu<(Pkw!p)T$DuB>M6N=~iHVc>308N|VV5St(^3-w@E=!Il=2?sSp`I&T5DSaKBpkzsZ&U{;T9wchsLF-4fQodu3?@&+oguo09Q&7cb!W5eWn!LaG`w-b@9rdQXB!%z+QZHqZ9v+ORAI1ZxvM?!KS`+XgFM`ID`?S@nV{XN!Xa}`e<|fG4o{J`X&+Sifve#b^F~M!{f;=S$+QvUL<=sYOwKz`Sit{J8s2Um<w3eo$V->sN1kMr@E{Dg*l%am_V)6rAIS3U|s#dfk9Im>!XYlICg)e$qqCzq~@Fy>nH8GBQjeA7wKyDOdXSLLU8333Ls`m|u!C**-QtGy7wL8>+s2>gjXuY^$V4>cj01q+B{S(#phs6sx!FFEUD{J5JzIp&q!E%)s%?J0(>shqVA$atwLQW+1;~d+B61u2{BpJlhD7gYxmO$|Q^0K=A(PiC|b3m3zz%iN8S;x7?I!-Gd?iZ~gCT?XLbUq0YciJX#N)E?fyQ0yj%|n50q`_E^BUa0;DX`Eg3$E{z++&3#Utzr@^YwLG{OeyHJ1{>Wx|Fk!>T{){7@y23dA~mn1{f?eX--^CS_vIvFznN5^95i$U0nS1=Zqh_?EUUH%#BZif`$E*iLm}!8d7gqyp|%0Ad#H5c<Tc}%uWX~h@9?}^w)myV_OBjV2;p(mI3d*V<WjCvh4zvP%5TP{F*O8t(lC5vLBp%*Jf>XL82AR+XKT6+P|4#D7UQSXdep;C<FcwJvRl_Nlt>P#R$XaBhmOo0KVz8(r-Vh5Lb?xMtv!h3nA=<TD(|}kSFX4du~V*a=v<*_0C5T4{yYNh9eP1?AEQj!2So0%77PeJ(m^GT*Th+?cV6Vrae-IM>R?MMvig&NAS8BP?(qc|I{%tf0U~!c*ayoxG5c>q(=t=57ir;O6*SlQrg%GRjR8!L$rh^&FK5rSRwXM;zy9JTDB2i-;EV0uwMA+FXAr$UpX~?&P<s`8UaTW36HY!>zC<8JLavd)e%%a-sC8IQ{1CQdJZ_}J4X%O@*M>cydGaj>xwcxE+GM<@8+PgD3r^G<YSXmKVMBVuXF9x%1;e1j%jF&Q37~l<!RMOzru|Oom3BhaTh)~t@2&@f{Fy<hG^A37S4?W;ObnMwj|T^tqI}-)Y&l1e2x-$?XTJ!Rpxg)hnT8xp{wn~q8b~wM9cLN<3rFEGt7xz!K{<xds*7;!k#FVCv=-`+@D>ms=QL%j*-bpHFskle_+^C7z`g=VFF1LCUDv-kav#1%jWge@_b!q`xj+hr`)gCA5a)j0aWoW$R>};(cd%nyc2NHo%DU?dPd-q4>DI`K=3VK1U?CE$G5<ZlL0qg$*$=W*IiON&TcNn_9GrPOm=FmaO|rVSg~f~Bl(Mm8#r^Q^^{b6rA|BoL&8s}xZOV*V2OoKFH;JKYNCV}SrQ@qO0yqcxEuq6OD5p)z5hch5`=Ack-%SKi};Ug3Hwo^8k;M)<b#;6&U-Cq0(%-++e`=mhl(~J)`)Dg$ZkfWV^dC_mbzTmRg1fbKd*_U3%3p^>|h(H)E)DrV&B9U-k}<ZogbAlOV)L|sjn=g*71~^{D(C16Kam)OQUwUqOgfZJs+3%U6?C6JMj%8tM&y@Z*wzdeKAM-_}-LmBxlGUtaq6sRWD@cG<}Y_q84&a6n#tA`~ZWG8S;i;x`atcC6G(<Y`2Lm4-+G^EZd$^7I+NuPq)zb&+M*b4-m3oZmV>O#)SWHUB?XIxe+d*ONi@R^pOoF))f$J$@xlI6+ieHLDnGPO%B+uIhQBc&CmehAxX{|Ps6__lxi$t)yonl;&A5WHJ+K2X~@O6Ql+@SfRW%P!`O5X#rwbGmSpd94|Ra|s%vM-Mb&Q!?V1yKjCMmHX0(wSItUz1T`zijF7M+E6BMeb5b;%(Nk1Qs`2{63<>QhZLPIgbBE(-kY&4Hzw5kyC!2auiY8@*mVm4WNg>f84WO9cD9^GOFJ?Zzg&C+Q!)kytdJTSo$7c-=u5}T-bV-Jde-s;cJWrOFzlVr%Clmin06Z`a*T&+Pr-ij0u4iZZSFW+yooulikasqPsT%~szjD3lQ{1F7JG6eg63!4{tjXkwHDV*fz3M%uG5bG{ZMklXkINnL_=I6!Y22;8RXHM?340ouEcFqA8tZlcF9FsU^WF#NN$<Z2xP!ljAKYAo@_AZlqh{Iv!ZnTyFIB19fnuRD0P6-AWgw;L8<0*80eus4mA<wWP+i&0ah9Ai<{5)-pCyp<7(f*BsHeWcd;85Bg6A2{^!dH+(9?;6K3Qkkk=Myrhq1dZOp)lfh@i{XHov7{|OA^d#y)o*bS*0;;2Zk$km(NGUJJN(|re8{TtP&5+*;l9@(c6}YJ7`NA_b(xVj}i&IXh*8Ft$E%c+WH!Y5ST!-0XjkSZH(DgkJGT6Fs}wSd+TpgOne$3iK(#g(9+0bGZGPo4Nz}zScn{iVUjDv!y7;koJ0=V5C&3KJY7+E@{H%M5Qj*-KMkjv(|q8LsT+b9y*I;0k(@0FBH4c=a!`h~!ZXS-HBoE(!yTz`O+k`{x*SFiZgih!yo4!cEUtS9*=*THww;H|A4kqu-B`1WpZOr*$<`>?YNbdo5FbgTYKpa)g+*!%>3!*(LdOCvsg9H)2DkNEqa*?>`H^JlNdDs*voTB?Ftp?Tk9myA(6>D|qVwB4gcfUB%>0XI?g&#f1rEs8h6}EJPl}!WC;75DHSOSDHbDN9e4_uv9X&0}cN_;X9~1$89GCb-xLfBTp((|Q#88X)C2Sb(9rFS$X)KP<5V|qd^UBVHk(#>b9v;e@$sC;;En+R-i@4zn_veOUmV1r@4<La%z{0pwU>J$x3g#LF3rsq6uWx>eIlT6d=mMYbk$%Ig@qC1-LhXk{plFnvx#r_O%1p}qVJ!;k?4~19RXfU-@t9p>PfOd>@W|Gn50uN{F+`B-G<CqJMLjXf`qFv|v0bf56J2rVr_z^ctErQ`Ra)ZKF;UMMx9FxAWmTyc(1=e8Oh0sOL3ud|uS4HfQIcn8jS5lVcg(*m8Kiuv3;by~qIgu~<t<p=g{?eKiweXWU=Z<dJWlC~kOl<Hwo*BtFLN7Y3WR{OcyaeDo;TJCQe_7!nK&dn(le8panSTXJ_XVrG*wQ6OYkW~;&P??m|2!$E|EfX3=ZS*o*!{_ipNzP$eyt7JZd3vIR(D|7pH_zhP%f{EjByJC52J0K7_WN|7g5-AYp3ocKfCYeX9jR=xi~NRM1jW5P=#$k+EGm0Q3kJw68-DCt!fV#RSZpC^=0}Lv;YtF<w}sI~0pwQf?;rBGo^kfjTmuvwv0wM=h^xH7aCNoq%s^Wz6J*Acz6bj}5+@JwE%)P+vGf17i8{gb(n^;aE5y)?v;GUg<#bWLMT1oseUnk9T%r+8eExILIs$$2I}DLUk;CoZU2Ea^a$-sRx^O!;I{#5M%(v(NUr{gs>_*CQD#Cs}is2YoL8fE~irRy)IIA7pBcNPsWDIP5ZGk&9UT~70yGz@s2Z9G1&0!o+Zl1fxR^c8`waFVdomqAj++?3L0aaVi7*4lD9B}j_ZUXlgu*+y|NgKz&po39HB*xtQy1Y_s9~{ya%YqjIbgNjy+s^ABQ0KtQKO#BrRYY^!ye`kTD}H%O{DUSX{^Q(O8b<K3c)UhR_`S+Bg-N0LUr@(zrl+Mty^0ckQ4&9(dsZf#1VeAfngeA}3@oxuGDM@HrQm<!7xs!90~^8<6I-b#z!jXw*5O@bfs*e@jHzrUXuInyw=M^I9Eb+&$NVdq3JHmCyHi>4NHjr$DEhN&UM)fWWll=C#D(+;|PXS%EG+L>SfA3athZ{t=d3!k4#dcCu(#Pc{A;xb`3{01<oZvT0H;%!+r9^AUW$2<@P_6=<0?DZOZ5lXqun!}u3?D{6WZ-mN`fgX*872$J|3Blh$OQ|1bv-PDoInDv#j?6}FCpfKdZ_?kNAFyi2esTxZ)q;n<EYA49nO8CNe{4E1j4b?qsF9Dxk6K;S+sBW+?PlsD@3)YeN>?eLncF@BvGax#C)n{0_B}mAi;9+dF3Xx#EQpJjO*fYnX=7~}X!K<(dllPUX^b<K`Ja<8+L&F~UH$NjWS6+%LL7pJ@Amoo>H$WRc#XFbE=OY#wKFoK+%)%R{J!6ED=7tGGp&JHmr1ESpdVLGTmL8BCj(NF@)c&lG_A}BFYAP97-Onknc^Py-g7F^4gLWgKen{HG6t5RCc1BManBJy@!pBY%Uey%u(cv6D7$)tG;P`OApgf#1UW4YY-7olId~~xZ$Dn8HCNUw<z1Zu$93BZ<LIe|_FV4keup}W5(~F%2MlYIXGoOrh`Kt%;KIkEYrfR?j3{6vq9(uEV8PJI!XS_HlwnDR-lu>J56CFZaYA?~vrddyv{5dDA9Rzd`B?_xWFVd0J?*oW<{&QksruDt^os5gM913>m9|)CG(fD>ib%UJKnLJEB@inu~7V8mh2rFUv;D<yG^2>a{2ZHLObW$`xRqrg1VtV)x!;}5v%hNJpKmjY-&^A}}0Ny={BFL31M`Izra6n^!+RZ`~vip!;@-K=g;^&$VKs6M5#->gy&)%sb8#$nT^w8wRB6M@LntDlJO<RBKBrNGW0J8GAWDZqXEnSyT&5oxewLUHD+gklmPfl%tV13g?g1$uokF>`>{gp5w#|&V(p7xrW%S|lNVJ_#K?A1{Y%cV7#i`&EUlO4XV9`Yyi6pO5xZePZ|=t3$^a-zSG9=TX)I#3XrQ99Nc9ynpm8U2s!pM6}4NOtzNaFwDJ@gH)?viFgkcSER&7qCh-NO_vVq7u^YdDM`(?u1$a|B>AuZm#J#eATg$qGkks3b@&CAtHy?vCsI}g*gS+t<f>ibhnOdBiV!oiU1+?5a5^!Y#~ldrqC{!$`JK3$9-&^=bYpzt-OdfB_N2m_(c2@XG}{HNMkK*rG@05Wv2+5J_;4=KPj)dFO;h1a%eL0v7AKq{6*D)#zdF_!CnrnH9Llzpoa`tG2PQ3-#Z(gaIS*qU36Z9#$i;rpO)7!$1Y7?b2SWt52ul%KK1uloGD$w#S5Z<FRTYW1Rq*m8=*dzF$^+vGkOzj;wpN5j_Q;jKZROzN)05|Kgq?3Q_8D}MVV446sUpnkxXSk@8>w!UEQM$a-4x`6hvpVHwpb6QYOO{48AR&-JeS!7L6P`Yu8N%R;)Dy+M>6dV^3|Ps~K9r_f{-$oXzAKF1p!}s^KKLhPaJG9mBom2+Y-Un8KTSdY8H&Xb&q0b1-?>v|rmA7$K0H#glrW8pNIXtbm{xz{zBZP8L`AEQNNGTWp_47Q5c_aJ})?tQc55NdJ8NGhYZF%}vEfpxH26Q)M8kcB))`|7KH#`4oQC9c^jo6wHs0RFCSDdMekxX=CMr3=V=G-bcKUphv%)*<|{wZv<%mCt?18OQNe6YVXTKU{jjih+Xs#bVyl`h}5KC8t4sHVmG_de2?+vr337fxJrXc=zWGv5~;<w=rTZF2~||%A~9u1>}FLK-lAltLa<qKwF0nVtYhQ&oW7_<;kEv;{H$Ck+jGVOp`5D6+H%<VJ3MCL(Hd6m=hrG7*PH7_2a(Y6KH<nT^wN;~gK^4f1_y!Ru~>9z$d&I$+Trp^OyYE?0!F(6Y|c29b~|$6@7Nd1iT1HO^hx!(Z|8$QxDoPNlB|eh%*MRFo^%m}b!*hjn)<$j5C&mb_R9oD*HB(B%uB1Nkr|Nxk8TY_E*C(?&79FwCpW4&=|UZY5q9(_6OU&}*f0ahcMHa62^`~+p!fR^=R@~Wqfuy-ly?BvAPkq{^I&GF<;jNrR2VzhDFF>Xt1ucas4(;uDhz)LC}f?3*bGjEabObOSi;bh_70mufL$hqA%2um2v7n))HPg$*e|o>H2dl(4LX8+-RPvW4)AGG-w}bE%|g7Q^}{JO=!KQ{Xfk#-^0y1+Z_d3Xtvav>YuIt9E)XraV3%i~jezvp{xd0C8y|=S(3hZwG?&9z<!4jgUPc?*GJv>G@#vC^sp;+%+C3O9sEdNnj<}C3yIE$boGh(bxhigzJb-^I62$gdp9=a{<V(E1Okt!Az7{Xepn6~q;q6VYs6Hosq$IO3w9mr(avlx+7K;QM#f14zCKfV-FLFZsEVsy@F*Zb&fKU@@L8lJh2`*Z5xmf2o%?UeI#*;FfiKPWJK<1~x#=QIp^@x{WzTf*;XFyJhS~Z@A_9Y^rmM>G$vx~9|Swtd1FJ;`}Y1}C@jRgCOi#zeI4?)CLEANOt#z$_E+{|okg9_#B7b4lR_jRCaeozNIxtiGA1QY_mE&8zG<4xj@GI7SA+GM$~jz`oAYJru$T>}RfzmN@k3hpu?Aa1w)r!mM;2jY+3*{RoehNkPPiOg-@ezs9rNBx)zAsj0SzDquZqD<;r8{Zp&qVQuQ?{_vNrSk}4Ai527lzCuBT}5?|9A_vX2-eP(%L897kXxkN=<Dos7mcG|&gg>_q{WRH1Eo2|YMd*ZJRr4`5(B7Nn6jJG*7}5~TkE;DZAOCi5e-9v4vCMc2kEvficMC8Uxk5~)8`+6@5~S|w>6WeKi?ZY*1YuXB9cCq2C-<2${A$vxV14#o4J)pv-teyY(yQDMr-KXO7*}+uKU_aC@in4{HA-FA0A3>@A51_qH)*IDVQ}&gxqQkXQOy7mq**Pf(ebN@=5=wt(|K&iywN2G~M8*z7Cpi$V4<riX~|nW}B6V&WQHl1(1#vDcv_I`^a558x0{lWtw8SL-`@VThG{J@cHGV^Uo(jOYnsJ=Z;atv@sEWV;pCkTFU-i!3~M*-4%h#ND-ne6ofK4t&vrg>mVOM$)e9uC)oh2yxV!4MUz?vU7t9@0U}u|5IB&CJ%|y`TFc3^!wqOwjeW0=9|2H(7n`$b9;5+oYYK;j@r-eRHly#vJiC7bp-_!rUp-zTfsaIjuSz7C(k0O>O1z#{T`6qv9m);8Wt>xPWFX0=zjh_3)+I58VBTZyAWt8yq7M6*p&CLAX0Z*$5Qf_MBg`cnq?(hA){kHJps2)bg3a=J^FuGVz7R|UZ=<5K`u=zN;s=+BVTz>Ty(n8E`h`+BP1l~yZRim<33~$En&~sZ=X{S{1tZ^wDCQZ!1tz`_Ck*i=lmLlh&ntHyF7HzVYIr4~jG~A3zhmOH5b#3|Gf;98#ZT^?9#s1{`tyZ(DZvhwOc$x%ak2a|#PS2d#xQMyI!&s_*Gxry`ZJ{jo6qc=M=LiO2zKPX^sC@z;BaT_ywr;>%1e+vKgWT#tAkqnsV?P`QX*J|loJ2YsU{!Dk=vx<rEPvLmQ-QU{vDR=IlZ0pQ^qaHsZ-tPa4XXiIaBA~j%4^lnSCUra(1T^%}X6W4jirwvw5K|qd`u@RZGdR`G3?j($kqF9KL)oXNu~_r4+O_w5?M==rrQg4|G2e-2m&y^+R)id4%yN%Eh%l91+v8IxZf}VSHBl39nYD#81q`6M0?RP)8a5E4>Dc!*#OEDGw$EQ<m@&p?5_v<*Z;La-ia7YTr3G0-{iD|D+15)Bab%g%)+NB~1Ll*ZgjBjE9Sbi_4Eq)6jtn1PinGRZ)j<;q_7SA4`wRe;n$17A{Ss;qXNyRVW7LGzb!^FQ*amb24z-G6J5ZcYISp7i+KE(F@;6r_&G5Z1uQ-g+dI2EMR=p?kd!chJ;SHAQVc814Lb<f#m--0-ozmV%e02#$OEWob-WlM7Vw<fdz)XfXZX|cZEVg*0SSYd$WC0a}={TdP?gtql$2t2VL`wj^o261QQ}d=ELtbAOpNKv`beBoGn-yPe}rCrG)Pa%r^w8A5Aku@JxoN4J?vH0|}X<Euyg`_ysOm15ORQH&h?cUw}TLH(deG=PbUNdcE$fYVCMHS=qg5r=-fA2+6631jFL+U{N7E0~7-*1F*^WB+fx1WuzOjdv=IKh{!HKI)8}9tiQSV&wf9V*@@qco6pEbxG{-?MunBQ7I8c+E?_8;h-9^LU^ZYs(UeqO;?<Euu<CXf(ulZ39PNxgG&+V6tLij0rhbbIaa@*bs&v6=dd-whyic>A$_BHydRkTI4q02z;IxxmhDx1V%$*m?hJ?tWdt@-kw=x(cV@40Vo_i{eNzk~6U^0paW=fsYta?prURW%xY*5cACMvo}LX?46tBGNCXOiel1}#4ahf<Y#&*?$2s8bN{Rep(zW%(&lp|7Is^TcFe#EEenTaqYynRYQ&F)kKK(n(?ufT(InyWFi3b6qN0p~lvBAf1LzXH}P1B`7L5x3R$}jfz2+2IRsUYk&-bsSyzbfo{-V2!Q;IRKnC&Cy6(7dS$z!|Du(^<7N5yr)FwYS}ArE01>!AWB~?d@eFidB6fZ+jiueHWhLojnHv|_jS3d6I4r_%DG*>oabanUQ>CqLMXIb0v=B#a<wh8zTvzcb=46pZWb8_AA#GHUb|n}6F^`ylqM{0-3K)gCW@TpunhTlv*^H@zk4M%FR7U0`q`wo4CmAH6s8z*G6g$}-LbC%iu`8x6P|TKc+HGl!(^f89vFcERE{1Ptisr6TATeMl0%A&-gt>T4Vj1J`#9X`$ZL_MZh+|@kWn!3CQyvw`dIPeJjv3L=XLhJ&L5|3j*q8vrx<O}0+G(f&5L)CQSq<7Dg5aQmPe9?o2B4FF9>sMoer6`kJ01*RLZ#8eYwnQe8jYZkfr{TyDbr+TW?~slL~T?wJ~~Ov2~8M`WHB2&B5+_bYi2eR9D}ciLRT9q%v@_ZJff*A!a`6Ei#%Wv#wwMJ)0i3yHl04|Y}ucdj|LLZq@s!1i33S`5WqqbAJ^La-8*0(^(s@brq&TWsO}gR|9jp+DST!4RH~tRH3$HtPu)+;4pQ4ubd^h|nKT+FoonS5A47dj@vtmxU<@7BX!cn>M!lSJE;goAE6{^(itMU%ZHJq+d#<sTy_O2)9_vAIs%d&Q<D(P58Jwa>@a%AGyJfOuSTbhEvbuI6={Su7&djQArY2`OxWZVJWDH}2eH`2D_JjeoHZe4oiVm`AJ!kGJF8ISuMakTcF|b|}tHCDT<Ad*$@;6viD_i!4Qsu7H^`bz%iBg^1v>6Vhs})3XR62DmN>}CaIv_q#t0|AOuM|^N%Dmw-ohDdO78^(@%9pd&UQ6lh0)?p#Kus0oR@K~d28K&@D2CCcvsxW9)--oMeeSKOfx5`04z=oFGTM4LrQYkdxYw$x2w6W>+u}!MM3AMw^krl~R4r7hEMr=piQ!}(bQD@$?NHFrq?AE8CZrzIdX_&T^^dBWJTe&;K}03OMTLip3J((V_IA%Rpo7erbwAcU!M)jR08xO9@}n98-E4rlX`%5>Eo*H4%q=$VX@vV;^ly8gk~*#E#cs)viDEE&e)warn@&!;W>KWukwOs^MH~)f@i9MUG#wc1WHO1)A?GONkxgoqF@w!c8}pWwgUfZr*nyyfTvfToddaA^Nil#Xg;92!GMUjk1aq33i^xP_$C{bnH5Rc(XB1~1af9j@1R!FFo1*dBB}3`h60`^zPELkGG+`vbOpHQdLi}FDC_oS%TwxT>K<1ruN^~?J7_gSfM4<7oF#&UMX@GH<Oy&e5JpsUH3IvGUJ7>Zm=pumwjS3V82+3+DV{%kzrA|4xYse@D46~P|E*FSdbi1;ESTvXoCQb!v<{Dx#RkpHNdd<kHCaeDD4&~3bz)&9bNYY2Tkfix(@*O|+#|?gKF>X{?=f+aD*Pe6TJ$ZlZaT2+m>vxhC8-H|gi8CpYFBu{}d$Wt~(%&Q!B|qVbLwx!C{kzEWy+?NGBr?Xx1mdydh$J$Eh&;qQ)*yoplIASoe<VhJIq81r2w4(YM&LvD9C~DrA)52%93pZOkvu4YkkDPm$NiW&H<5gMPDXz%{XIl{+->6UGV&lFKZf4#*}3TN-0t9!C?O<~2Zwl`MA*Gc=+WiGJva#2SbXhub7N-a&aoJgyhxPr#K{NY95QS#Az*|N=gv9T&)I{B#7KN#XU6XwO`*O!`O89VtyB;mRGxM)^3(VaIJ?nU?VFf*7!IoxjmpeS1IMIvXaDrmVx%r2Z41j6`ofH!xP=AhnN10zSc`$F);fjJ(ZM23WSXsd)0*~dHQ_O_C??ipe^slh*M6Ha1(>j~PgSb7G7t|76O{>%30+ktCf1)pe{D7^zgpEZ%%^lcL+1^Up;U7W_RHuYvKRZ7-qwV~&kPNh2S>!N!_nb*D>}Ort*yA5<71D22k`4B*=l$jw$a$JpEaows9VcV73Ar@CMT-HEXzCbtlT5n4G-dB$ZxS4>apvw;8{bI1&ZxCc78rTEpgvwvw5s>gKVC^sj<JKV`2^>@}8XhLPR8(6LO6~6jTk`60BaVMkhtzBnE@wD8Ka3x7-lA!+(#?U3WWv_WF_jT(^u4HrE_{-&%7KdP|N<aZC&o(_WzNUuTuYl58Upsg7BB)c4n|7d@V+as4AiXsvm>EqqkBANPa*zQt{oIHCiQ2R_gMeF`YTqMg`CA!U$xuz`Nn0g?m&2?``3NmIl_B?{<N!GbbBHtSwSltYwO9~5d{CZ(&AR?_yNRI`B-fvtx5LD5MPJqTDJS`AcSHzH!fK{Q27w%O@giUc3cC|wbP7-iyQIyjjLQJg|q6#eG0?8~{0ovWH`!y;f+sZ5I{`k1<6gTmQBEJrISJ{RW9Xe<k7SZ}dTEnVkoS?KyU1rsWMKE<v&Hojhb4Z0`&y|z{vdhgBf)%D__>*r{}vVF&;p<`OGh=n4wX|jg`7imA>i4M@Phy@cYOFf>+qgi!}zB<{wEo?%k1`&l?0D&D-{%%aYE&m!vuesiJA6qNCG+)Q{%i^QH1%)cIhKa!$%axd>jXtvo45-E>lgVH(6_!lqKd$TwX0Pb?c3puMFWj?s$euIok9vC-Ag~_^@Z*nu@m#*Om!iyW18ox}*@6k%D71qliqwI+FkU8_O;%0w-+e}YvA-A9!@!_cWA4MM3$|Cog!IK$D7*!?P&Ggzhe(`6RLaIU9QM&n&4LLXIjRxoW`|Yx);JtaWRYmJQS(D755+u@VdPGQO}~5R&hbBP54LN6-OtI_+WAX&O}>7wpM3E@HV5Ci$NuEY=637SLvP-p5ZlEDV|>whxAyn{<hG0cB4mH^HG6yC??1YG>5^ZJ@3BGn9CWhXHMf@TP0D}Hu33`cKh`AKVz=hp-`#WR?p}jVLipN43HdcgcQ8tR=%Q@bI(E0#4x2S}-(+(Q%J`U_WS8%-qm;3KUy^Xy;DfJMqWBl(yC<Ww-+Vr{7Z<`No8P}E<wNJ7LHQo!$4@%g>m|1a++4>7KgMn7-Q6o)zVCi!#?zuBJ`az4uQ})FptX~h3jY*_ay>aXKq5%ig9i;94mcb@7!-nJHJEm)2FpO?cY_CncrKvt=vd9i0!PD!AHd<h54aLI3nnnmWr|?I<uf9n_>a75R7x>hL_wh~ZjA0l$izgcXU&L=2COWs<7OOHXhO@QmPJ*TE@n{Vd}&0tV>>F#WLXrd(Li7lAVjd=+_i3VC~;CRY_FlK+xOfZpJV^DXYMaJ=;g6~4#d6?dx@I&bl3;W;ULCsaz>CW1WDY72+PP+4M2Tv20*zs_x`#2Z#{WT!K?P4LuPbo6{Z3S)53BEl>`RQ6iL^vqjSEI*pXq2@x6bL?IqAZPQF>Zsy4K}7jcrt?X{06(&nm49pa&Ri~o?M%@&j;td_7E!t`Rp569WoY>vm_;M3D^>y+;*?`5s_W|_)=oma0_6I5os)2EV7W<j!w0?*ob7}oM=IF-km9+8EeU_ByI?cZ}>6r8zf-f11g5R}O*C6mdpgv(=C72l!?jSM0|$_NpUt>&zTXh0emj0pFv9W!7N4njt)m8r031B3ZXwA}m~_swR*L2+<sl&NOwknB|tdlz6PK+>FZnjhLC8Z4hVHE&H39J{eGH$Kt@7_ia?60nj27T|yZa~&emj6{%TgpJ^+8UUc-n3_-bbJrGjn;7GZ7LD&-XC7}$58#{;WcMBxO7{E01eE_BL_)Mcu`S5w!utA(egFntUaev*jCSZt!M{a5e;BWbtYnz!F#-TVkO0F_0303@3B>VWED}lMFi_MzsuOVqW^vUfA5D8yWDCTn*LM^Ni5&)4^kCYfYrV&q2Fg&MHbmA^W&Z7``(!1`D|@&OGg`jcM;_A!1=WE_ou=NcK<~c>O97tzrFD6nmQfA9xyznPg44<XWQ`H_=lxRaF2NUdQRgx%Km17hXpH-UqJ+JDXfJ_k5W<`9z+$#Pl!$VILT^gpfwmAXZltjDt6Ez@rbU5U^x#14+U85&LFrm~Mc<(lww;m&^SC={n_{1M(4dvPu6hXTJgDqK*qQ-w0$z(iedoV@^!NuQaBgS5A)q^c4C+>>hLl(WzQ|7dYfOw6yFRR{=C4lzv}ax)N~;N8sWed4Sis$WQ*rV<RE0ytI<y2I96Q{_Z9jMr6A^)VRnB?6^Zt^Fk<J;MF8PXq=NlUi4So3@VCRihg4bm|@-bTry~$>>8wnN4Um-S*X|B{X`Jw26h?zDI!FLL)Dxp7p8*}J>=h-p?M_;t{f(Yh_do<hZ=W}ob`#|lvd<PiLd#x)fuIx6gh^s|tJoSc;^#cG2yn2Mn?ml~T_$N-aho`Zd*&_nUes>3@5>eTf*hwfxB2sFm&pT*J+^Bl}AMJydv78`+0Bb-?rQ-2bwx={}?o-JVR2ctPEvSxh2fzvJ>+bN-;USl(r}*U6!e@&kBWiymZE6SIh%QsUga2J+&@GYDAv$Ixy7PpTtu|{zMfq{w4&q8JN1J(i(8^o@ywlqA?+5Vhh)!u%ndW^3>L-tOA@N@<L6n7<&!x3OeaNwG`~+!hwcZ|*{xdGKVEyu9680KYV0P(N$nj~XccL9w3Wr#u@`MNn2vF&Z>6E}&MOxo|t5|hj60p>&M*WnTaFVb(#T4#(60k>ZgLdng%f=3`;CBg>@2p4y*@lN;LeCNCqCIPIKvXn+StL8S1n61bjaaEAgeR=bde#&{H@W38nEtPyCyA_X5$WdVLB74sUA1jaiZs;-Q4tCU^d_WGSDQUM9fH*q>@ds9?qE+6OU5$)At*3JClAWQl%{qnr0c$FzFP4)7@X7tTLTv`FSsKDWsdvY(iAX?qnQ2|6*OsSp$;5I2rAoaNw8J!HiJ6LVh1>R!PfK-z9x7@?1MBBc465EU-lZ)hNut?JKm%K2nSRLg-MR4@-tK08w68tZx9jjy0QE$DXve@hw=@YVC#e%lZNV4M1oEyc+5;hk|>(7O;F4-hAX*+cctvca-=!~lB`7AD6}3~fTrd=dFcv5Q&P1l+f2H>ot##;Db*1`Ulm)S^c#W+3_jkqsRMwKSmhvgb~x8y2bpMqwL=O$ByI7cqc2pQj?f=o8}x2;?5vk>WY;JEM>3FZlWG!#(FBUrTeMTacG$JZEy%Px8n)&zX61khQ(3kSV3A`XQw-n~<ZOycz`L%J*NkkM#57;eS7OQ!|1|i(T3Dt6#fdG0cIYi(y1jPNfV?&zT-<N(J*TOBkbn#_)e|3`Gx`!Y_QQs7H@68j#GbA}vpIMy9oNVD;T6YhT>z-W=W8ih!u3N?fhALSwBSccfyFlKzH9W|J48}i3>2l!f0?CaP0g%;?bXZEcS&n*7fu6&$Mvich{8>}fxFV7puvu34EBxiE$Rolh|xj_H+`%p6B0<<XvYF!ns^&t@z>VO2*bb{H*|o%MS*7~Y{qv85`eYO5pN%dpo!)CW&H>@nq>3=wgj-%jJZOUtP`Wtq!4*8M$Ae8Yb%V4mB9E1vUW2hm)BK#cnGU|4CKOj$f|n)&<T7IsH9e@pvKs`-=<=rsDi_WOwMX1=zJVdnhyy6{O;nJ=%7=j%M`kFOP_BYuD8v=&2U#ndoVcGe$~Jc@qC6bdpO4F<{jQOdVFwM<&X(Z*G!GhK*>SVmD7C5pQt5*(m^*g)KsIiC)@=BN=)S>G9dPZp!GaB$GN5oLF?J&7pwRL#xerk!Zv(<CNll+by9Zz!K9LCDOK0dAVG{rH}pD+*vWR}IYj~}-;Bp3Ob`rNS;AHuuWW&I>fkF9usLv_%ZL=bYaYpvN(Imj!na3DZLo2X1BlK^r>)^W%Sjb3cQdvisy`*Z>iNtGn=D<7adv6$ceTD+*RvyH9*V!YsAQ)GOQ7h_a8=nernL`khy7ySgHV_G^lDxqkDMIQhE<n?CSG}gMFra0qx+GIT&+*Zo(&gZA)oK&Cm{cPf-!cxKcd%6T<~XA*U&XZQbsWuVYg2fD5$VI;ec<^jzJGuEO+k6ChSdWJ&^GjwGqbz`7RR_E_~-6to`H;G6--{kOp?O`!Wc#tA%-RM8cXHC6Z_U0n#T*v5sxz%jEXd`=|28gJ_qGq8^0e_!<`eYD59J;akeos5FY;S%!vMv^Fy<4h8;E7D|e=hsk)#L;%q7(rk1#@cGDW@2-?;ZV+GUDCJY){NhNcF<7Y{dZZ@i8G{y^Pd+w5McgW2R-#P4@b~HgZQ4wM-)AqIBR|KF!@2&VBQytEYob>I25kBn`vO3(kJ1}gXPw8ZK*z-DwMnDflqckfQKv!07PVnGa*_UUOgfw5%&^5|7(HVbj?}e`%jbVvg7Tb+UJm0iEiJhRQc2=^Y_);{)1XqC*wI`3fWgqJ!30qJ>z{N|sXm2rDJr@IPj@#nRHGO_j^dDrf5;QcOy=aVD%rn}u$VNK(aQH^b=K9|Wb)HnI|UqoxjWE1pxYu50-+^+Im-d~1yl=SFVx>2-fUZiDVDpPYG_?XU&Mq-q|kM}E<lb_hQZ@Z8%p3w!J`l)#rQng022jyzOqRgQ8DG%P@1W3T9Elux-C52?um)g6;TbJq<5)44;Ft(TO&2*dm5~pu8H!28g2cQE==>yRL6OZ(Bq%3eHZqW6d{N~7ebff^8`87nQxPt{InBsbGlKW@ed6l$W!KiN*4xBgc@!2t6PaBx87USev~<jZ8I+!Tngi|@=1jsVIRrGh2Y)fmaBc?^pSB}xr{ft;Ro*|)i=&A_uPgw03qtZl8oMeNj~c=)}~qq(k$}y5r<W4G5QKK5h>J?73SwOkGR<LRF|1FJh;k4?PDavIn{PyAJZO{n<b!bFw7}b+;%|hHz7Aw(cJ#16`l~f#Ta<*4IyraN$Jx&8XqNaX0v3ZIVECM_+g!6>c?b{TsUQ7PD4S>tAZZSU$0v~LYa7d*c!^q8$^%*0L0jYhYm5ka5~C{nVY(n+dP9e|3QAt`cpiDT1|_64)h<L=iC#M$Zvo2y#&%WLzu-WGka9S#(_RJ^<ZODd4>S#4mUu0PZBuG3bG;R7YfF8xE!s?;Rgg+Voy$*i&qF&GTW(GYj~oKq|jZF;WmsCF<jP+bc@p&5TLROn;I49ll_t2XX~7u<cQL;dxlcwEjmnTHj4f@H0@C=no0A_)e$la^=2Y^;wEEnV<a!{Cpmc}aB2z;8~Qa80{q;I`8+zD6%Wv@zG{Fxsj)I1dH`Fk4%ir`I84rIVg+gB)0<F@+R1`YEs+wvFKPiVPs%m$(K9cJpb23G{~Q>hVfpHUFcq~}<$Sg*0$;KC-jryolmYgqq(-V6oGz&qYgL#-6GH6RZFBo2dil*M^5y<Z(wCQi6F-0U)k=d9ILmA!bAsw~DQmL5M(A;AvestYX|Sy64uA&^`%iWdSZN47s1|AZhDj?@#;ib1x+V9r31Xo-YyGwzTD$7jXddGn7!4rx>tRZF>bpViX15#vS0ddhN1jh6i(KQNpez)o9CiWm2An3y8p<>q%qSP?w&aN1Rsa%-2LY&ixlG&bQq&b251!<;i>-jL-vP^j{GFOZk*4`<iJ8XxGYt9+QIrTUEAm?${X4uYJ_VRDy-g*+EXpHb#<)zt4E@9ZS|7>PfmFUdo3%HPCH-SFtIxpl%vg#u%up(@isS<2om_;)3^Mb9s!}`8%QuAdhvd<b(A5OBmZgxBnai#Lzc6Fgu~}$&zM7-pF382`mf0oc0cF))^34FL@fl*AH%4B74|}I;`$Gtuvsx{CdjYyodz;~-xVkOw#nMSD(S2&~-=Pib7xAPT74+w1Jy3<csQm}iWGe;xNG@O`^TTIG>qrScGj`g$y={*$x^PDQ?>4E)GC`)9)uc#Sc9a8KDf=0ptcL~Tx7hDjO4kn?G)f_@<8?v^_G96`<@7ZK;4bU3m;9Y4LYdp-%!wiM`!P6+Ka-`km~<wJT3Fbqn?8%jR(XKm`k<+=3j&7?FqVwIM=uPv&W{033^PIyIv^~1ZTjj6rcNixh%b+%hUiA~-fx%*?6zG(Z0S+!(4rVEugH1hyR6zBiF2{%j<!Xo`20zq??Z3K!Ki)bE$$_TZB0cmegsW<LVkJ-^eK{{$-(APYfTMm@_L?-*JX55TJQxizL3mA&Z}qLNiUN5k9UJdSR0Q64h8%ovgUIXwjiV4of>Z;;((8{;2Fxow1J42MEY`PRWurhto49936Vo#xQXP3kgCj$@bw1Vqho)Co)J&S$Vb3qyAH^kfyiC71wW<ISW@|5k^lrmqDG7I_U5JwTI|mFcft>L+y<ybyAbYBs!%ARoeeb@i4!YTK7$FMqfq6REwNx5U_)1!j(Jt^0M_w#Tb>jybRiF@89JrW!?LQ1Cga?+vYaz4`n`Q_T!mKWZA4U6JOZqXdBGfd0onn99?W^c;v=WG3d=~)h^>ELuodhlTwpgC-txE<-sTp_?U}D9rG$@JE&A0m1k}j$b=jo90*kqMdN$NBIoL?x&s9ZG8(D#{tK23ucz&(rn&W`NlN4N-02_Q|mh2NnOf35EyAV!1hDb5Zp@sTb+017hluCwib>#LOP{##ajH0j?wkOizpiMziQ}81IztH)M5Xd)maz93h>!-i+EXo!AsRcwqTUM}G340uIkG_IdSc(YEC<bmctR6WLRwH-A+iGXwyFBHlj&YPsx=-pNz$Ux8gj2(90&qI?qs8{h7u>zs97Vr?LM58bKL>kGr#o>Vu@WeQ?pe+@j&3L@(py;O69nCrHgq?jQ&MnOS0)_R2?F+#<EDkjt+VRFzayXWhQ}WR0H>~lFI16mBfk!#F^D55D!??<o!6~Go*Ca;%N+(hg2@N8knDy`XevH%+1{4&kkwGUQu9M*ydV?Qwlv&UD9**Kf!2JioO7g))wuFQ2#V`;l}F311pK1;O>`giO|7YKj^Io+L|`-IR0VR5O^hgG<txA{b1Kc0+!V;{LaCLQ8B%3IE^PQdk9k={7FmUDLqHzH_P;%+sK>Sc5|@ifiF3HtJxy?Ay2bJ1#5y;MYr1FTGl=eFOCS@Z@n0FS=luM3Jls{R`dyr+R$0n|iw~8RD{Bl21;jphuD2jrs9B;~0Ob*(+RlZuxrCOvHk74RF5E~M<iJpZf<&pDU>l*Rwwx<A=6<?Xo<BgOwzFM40ERh)Q=dW@&vveF^Xc3)9V(7X+$uwzL<%YaP4)1V$~m0F6GpX=pB9yCyt=2IyQ+qSSk$)bmAP?D%ODVHoyK0y^&e{2@uyTTYIzPFRBpS_F?)kmqEV~a63G`kGur}!a8R%yI~o$^*y)j8w<gSS3RWbK3<Fagvkk0}m$6p3qLPlqcA+BAh3yLHQV6H|LAO{IBBR0OL}%oIp`Y6@c%9+m^q2(jQ3P(^0R|%ZSly%$aeuqX854OqK1%VJi!QB)m|`e2{miNs=Y8|8PBWU2?LDY~Pr%=#VJvYjH+R_Hf7Wjvxenpu#X-S7nqM;T(~-!ZT#!g)eMXNC0RK=)7%F3Ne<4~j&H*{bZ!msx&19jzNu&5_Ob~v@1#@)bcLB;a&DVH^b=kdCG@2B|QjG2}qxxov;<a(}QVMjeUYkNjV86%TNdSj<2*<mkgeBf(A@2AiBRvI2-6!maFI6P>dXxa;qKTLJsi;O9z~>F|gw4OFu6D)3$!>nKeoKg~S(x-^FA351AqnliqhlxA%7)737#{M5e6w$aeMOtJN6+B_3A$J0D<r}pJrm`IV^S7}Fsc1m@CS%IM>v4CI{U-|%5ndR0Qt`OL6m-xldnC%>z@nKZBc9BHanYR(HUrYc`xv$z%{s#S5E}_hAT)0AxDbLgM_#f0OJyH#Q|(L0Sm`)22w-=^$JCiu9SGuzkj^ojcC>Nw3C^GddL;&)D8+0ry)GUp*}{|*icg$pXqBM$yqD{Rn~^w8UByT#d<9&J{~<JWlI*xrkE>KW^3(YI(?RalUf%OgAkR<0|P99+IMsnRt6+hW>EiIn~En*4FasUqT9G1?N`S3zuFze!u7`6+DPbb3h4U?GZy~%5#$+zgfxgB46khdWJ4_efL$8_gkDQbXACgVwFf)hEY~pZhnxG}!x}3=bK{Auzf-D{AC#_dyR+si0?7iKb~ArRsClI)^(J+6`V|N{pMCS02P}aMFazpr_p*wy6h?|LCv2h&Gz$DsaGk3)U@f*DnIa+{>3XmgYZPUCqJq;}V~wiI|5)@eJ3@?<ma++fCZ1H+SdG2~7~cy3P;x~NpCk}H5d_Jw`<~wfSDv3@VCOCIB7<Pqse8>@b2|xv1}{0?^VY>g;S5<WY&xUC>+MllqMVkvtYosob$$FAo-(V*2EHZ(05Olel-p=Pb*?bzP5GxtRfsSY0Q$;#S1=a`fSWf7T0r-jh15$g^$&%L?}{dv4e?&7Lk-*!3~u(UqkTvUK+V%IC@jn#j|AoZkSyvyfvkUkMaW!u_sS6)G(*x)02#;jwqFDEwd{U{6QN^M@Qj`o$%79?Uj+=(8)UV8ylk+;HmT!%_D!Y)e%#~3E)>>c%}gxSqZwI9VQ>Yc&jCT_x|dKHoU1!X(NTR2p+@Hs?A~)`7r9wlM7Atf=LrgFOxzu!`f|*_7*z_3`I7(Iwz!aaCRRjbvmhcJESTtZEC4bkeTi$HOpyjp1@jtO5zwUut89k*5@5H;o`$$^I(7;puQ0x6P;Bv(mMs)h$7eJXjhw!k+Ct*iw)JaYURLQeT9GQ71|(Rh-2(%jdK82>$~UGRNsTVgjR`hfzeRRUorl=66QR1x&F0b;Hwplgq*zVV9e5SkfE0enc`l+Rs{}Apk$-fXUyeAvP=#Bp<?e?4vW-8%OZOsLKpCCK;K*D`UpwTbw;m@4Ok4!qgAN9@<a#Fp_8vdnP6*E3Cha&81!VWjoDc-}??Nz7P+kzSn!~4~#kG5JR~-S;8eUlJ+Z&u;J+@NzM#?yf3^B)<#rV4QiZ&$_h1pM!<i(<3@4?x2fG2gYLIuLcBIXfHUGuv5ro5iC0({Xh&1CDzXD~KDz)}j23ND<9Rs&=K)8lGCs7WcPf)--vnzS`xBYV+i>U_j!x8)#BWkTrOyn^ZDn64uEuu#b2yWz}ZRkr{kaDagzvz}`qu6RFdqAW5wD#n`aA@u2yc<v~L_QO@;-c`eXGZZyxs9knv3ma9Scb;4@HdLM4^QG&O{xJFgFNS34Qef|NSsFSJgnzCE^El(B#_U$Caixo0Q%U`M&D)CRVflmg6U)1M$L%oH60*ZRX};YtArwfDBdHy8aUy`rboXR7PZ?E#2{X3FHW=`nD`Y@Anfx|>u>)Kw5ME}W4Lr%jh6K;?AEkSR7kPjh6==WbUUf>N3>tJrFOcIEcC!(1^S>T~7Q-wM>5S5oJCuMgg3Ev2y5M^Nxn^cpM!s_EUNB1wODC3;y1YG(s8G?axi`kHsYHhTG~a@i#ZIv%l;J?0Cz?~)kjYiC4i1PNs?q7-RZkiX8VP8NEwbTAv9KgLN++OHqj1kVO7wL-A@h@i!icdX;etql`#+Mqyf~*gYE8bG0Yh6P33>~FoLSX^y~ja~(vUvpq)7V^S1tQ+u+thdy@5I2$Y4HFQbtiI)h|rb7{Tg7S!1KCQyVz7Lty~!m`h2>tE)|TBTY`o<dz9b>^}QEn@ExJWx#W^uWBJ2EMZEyiD(Bwp19!*uS_Y4@c|O?LgT8|J)q!X4GkVFK2$zJvAC%D03!!CGj!*<Mp%c=@BS0p7OkSQu8mG%9|+2ApvN}KvS$sXt_(%Hg!Oyq6p4!RcKHU#xQbPH&AYCY+z_!8&wjS-arg;=5UZ-%e(7HE?_7g*KNh5sSm9Wk2p0+8ldDQTc<GwI;kv|&f$~0%@~#47$>WcWwIn5tSA+BMMm&>@7mwTH*R;LU4Py&O6q{wbxz)_-ca__Gpw-dYI|<Y#S*|vUHC}`uxj0L83^DWw`T<$S*yef$yN1DHgz{g&1a31SMIWV!{f!W9sXxpw=Va7Mf4E)&=R|0nlU&+$lJ|l;EFr#g<Is0*Ou~S%74j%MvBL`}S{1C?L#jq#?n#!8z{8L)siD{Tyc0f=1iq@Al2sCnDz&58jlJi*m5yW#u;}f`*SnWr-GU}hVmWi4c-QTJ+zM0aFaJM6x=-QU?9EaTFo=`|3R(?@R$L9$eUdm0?$*geG<@<Jgl@=JkQ97wAJQ2yExTb(_?DPxG5l$V@VA8rs_!`bDp_6Y0bno&-f&mnyMh_U{b>c|tj#E_w@^^y%O6KK9~a(tqH9k>0d3(=>BymJBfM$hETy%cAZNd%-`Ii`^@hm3j#DGHN4)Wtb3W|R!hbzcz)H*t%XH&;#*xx+Zf%@ACJkz+D#x`X(6gqzQglOAL-<};n+Rb^mDk}P$10E$z2Lpod(QqZ`rI?7B#NO)TPpE)zrh-kkvfNm6`-5_*S^0`8w4BBR)MnKb&0z0nB$m@Px&nG1S#aXK*Hzx!wqRMO}SQ=x!*yubuLU_zf!Kvq84}Go88wzI(lJuqozxHOmO5FoeNAykbPi(I=wt$P%{UhRcdW8$vtQ&VF(TB>pp&%kHg|pREd&b5Wh)P2;}$!iPLs?7TkMC@@G(rm?_OP^ZUAtJPRSGbb$ZQL*I7aXmWpxKUd^r*l4G3qD%8biX5JY;=r-rSaX}S5{vrMUb@RrxV)M`xxD-^(j^9Td;^95f>{VoG&8#rK@uekw{w9R&B4i;OgQt^rI+~0z3Or;V!|hGX<U*}n^VYc8)E!$9!_Uh;F&}ogSIt&#IM5t=Db5q;hO+9&g}~0>|In0nMM=d1@`uy!Zb}lV$|Kr!ZDtp@P%k7(ArbuL-byT-=kr_yFt{2VW)tJDKttSHqO+Vv;3{CE71_80+&S6^?MgU%*r4ov!5v{wFM>&*5l~Rd8?6PpaJ61R@Z=N0me9cx3Z^9a)<$;#8HB!j_p1@KfJ1=5<<<2-^3p#P2+q&Au_hvQ&z^aG%01PNFy^8YYHm%zjkJSEG+DH5{qaC(W{;(^h3S1w^G%DsL|T>EQBE{Sv|Zu8k^>$hq9YdRM8>cnW3FY@Ncfim5k|qgV6m(+JL1G+COsyjCYF}Ar}WC#u*&xe^P%`1GoJn=q9KaBs^|(b^Jeu4g`&-Akb};ib{I0)&mm=01)Y890(n;&`=1tyn?B3E=@m6^u)#X_vrywLIN+<IPT5p;;BXE4X)?|v@rp#5p{>&wu*Rd!~c_N8`J7WWWi*JIP&q?@8fSVL)7)S3!F?2-68Qzj|Dh96Z%o*r(z-blJ8QCaKOtFWFG(1UT87t^Et7((`w2qjtJbOZZ3~$A%L5evI5Y%1cOMSBc8B3H$pD(V6zn1H3Yx{^-7ZTviFC)05L>{J51n~;X&-;+Y$KEtUAh(oic^VaRPDb0w;qu(2<s)T6?&;Y@=xrWD+l=tkbkHmo^1atX*7NCQ{&b2}wJ`A?~0OfOYtwui786o8(H|-6YBtm?;@TYEP*Qmf-L)b8IRyWYZ-jY>kejy#ez6CNRy5idCdHHF@Cx`B+76Q#rj0Loq4Zl#)l=yM?fuFKMqsEVQ#?V*L|ljm1T9OSCpOY&L~JvnN|CY9}Y5cF__wp-8o~dL}HOwV7ReD66a2C67DTfCHE*FEbFkh_^g7j-2h0&haQ&HKx9z{;sW<kEi&e_&e=8Oz7nhxfPuU3?PZ=J};y(01a7c#n==3^ZyGgO?3UNB8zKR0V5B;g<fGD#Rk4ZVSkUe7(%ku77uMO$^(UG=2u~_3YoE`Gl>HE`%Q0mb}+G*avijjBZ(z~U$sss_8h?qI9^G@_LVBcFFW=33#J*BB=nA+r6dz<Gbz4OY{r(W-_xt#&#8SgU`coDfy^n7HBv+TvkexO^({5hQ&rdN?*gDHv1+3QOn()mxY1r1mUqaM^seLw8Xeq%ikeuW1;=KlSxL9uhnevhbVF|2T8T-KO=&H!4ikd-ppHwxs}F{Pf!7{GG$Nk~zcsdYC*!V)t+1ay82Row$S8|}q%uN19Lws?tR46qU)H1wc@e;MhyqB#NxD<#$YF5H24w05bk#My0otmf9yW_$EnXRsQ*12Sd%>J*f!}ufS4GTf`bH)3({3nd_M)XouK#F>2*zyZpAG29SnO*iiIVn$N{XAZw;vuvemCU&d>GM@*hLRq?SK3pm+T70fbZLC|CvvML9qhE57TXm!7+R_cM3?lAoquWz0il41y4J>kr&`fGfje2Gn?C05rHFqqjH_)Am0mw9zykFifS=<Io2iJ$C(WjD)Z)&Pa;u3IhTUXsS$SoHwrujk|k;H0?`GQ7@{1ElLZFNQ#B$H<Ik_2h(lxD3Z_?<A4dKwy2~I#c1ckH1L{8F!FqsC3JL}{j#D*u5(slZ%xI%HsO?n31M?M%5acE`N{wPF%wpYY92^^AiPQ5a?~F)(G?EyY2!%3eSvbB+4mVn_v}i{3LNd-A_9mq55C@feh~q?umLH)=K&HX4?N^Q)0p9kqsH~}aNX8cIF;o(ljry-R<E+<DgD0foa?zE$U{m4d|FRIcbYLs_jCCp-ong^OGOpcrW;#dQ670N>k<F&)x0Rr3GLt8)=5>2R<u{xZoD<!yv58QkKr!#vTR~UxaR@p(GC^oK!XMptxtskm(%uyP85NB$KJD9oJAJg<@b|y2dr%$m+b_vnLE}IrJxJ{B0oXiJqXL=zjlE}K4pfJPe<qrzjMJ~8vE`y+BN&a`2L^dL-Q<nCS?JB=06j&^KW~22P7pZ~=@hBjnJJK>Qk_N{G~7MIaDY8zZG%bmT4LXFO|^g0ToQc!QTCq=-@RUK(v7lm*9xh~Z3I}+a(+`b$kAN9v|6Bo-%(BpVv{|1!U;kO*wDae=5mV+$(xLM@}QHaQ+Xdjofd1j?pt<vXPX|yWuxo^QvXWr{P3l$H3#8}dIM{8aI;sUD(NU@{S9Z>4f1KxD2{^Vj8jM^_{JL;GO;o~M!cP*W)4q@*tN<L^2hK10tieuklvMmDD196O#WzfFy{qBl0E8ku<HKMy&gpy_#Kvc>%GoUB&-0$$SUbb#J`b%25QXEzmWPb+iB{{gv5lrJ0rDFZhAA<15~Os#!zlfyl``z2mBMJHJN3GqaOdPHvY(izrO>6Z9F&#D>r^`u1y5vU9c?M6w`=#(7wb19+VBi<N$-RKJg7W0v0S@;HW@7v*j_1JQMlW^C*#i78|G%$4NQh>7mFL_PNwy#>i$1;YKu)To{Ckq7mCI&vJ#e*7+WC{6n;XB2&SQ)OXPJ3!_v2Ty?>U?zkDK4H=p$V1$w@#cWeTtu?Iip}?xFROJgMa2jAk28OW?COL!v{Evec8DsK|OUi@Ts#wxWHw=UNv~(D?U52ik4J0WgjecZkDp)yJuOzwmjfNjiXh52fB1tIGnRycLdwm{5PBXYDV7kWQdIhan=4~k|=GHgbcutzi8$o`xcLy-OAVv5?8IqfupjutphFpTQolKNSkCv3gM%B~MmTETIsBoY<-2FixsjQw+5JXzTK6as)Oh9Sh)ppwZ16bxk2b$ntwTs%zG8Y9tCF_%pH78Gidcn2-j^~Hs>e?UztB$SrA8O0klOFTP4cq3M_9_UAQu1xGWcNa0_5A{8U~GshUE?x>j<bB18aXRqfHvLr-rN%jWm{5&XK;|cx~BGj0Af{zAMBqf)g4e*v@ioqs+?#a5_nXp8zPb_EL*P)SKTga2>RS94PqHs;;I)yhguasK)I}`hsFCW?nT)}`&D2?m?m%Qe6#A;<=SfuNpzIb7Q=>X+S#m2C7cT`2yY;tg&0Ux;`Ce)@<X?y-Bu9QtDEH+Y9GU3L|srd30Etg<O@$f(1B`-8^?qj2ST<{jlZ|a4nFp6)x0FyOEq<4XY1a>45(T)BHt)M$h)q8vXK-pL%!4wcO_OA&nDqxuh&NAzIO8A{jXKQ`xHE$j0qFDz`4oc*HPx}m35DHJYgHg?90nlz#PTgdnP@f`Ja61LVMmDkNwo0WFi`(h<j?v^gH|q{5{u@zW-Ufdj+8VFG<m4co9}22QzgeXta8AZ-Bs~OJzKCra^%`X*gN%K-nz9la<%$_*vLA`E#=n{~ZK2ZX$vD2Q3iw;A;sx{Yuu9N}xIfi<+G2Zk9C<>(+PAnf4OJvcy(miI)aiHmU<zAuZ}h!Y1tP=KWa2z(G?I+RaiAQklN&`)?K2U!w*T)>jpq>&eSH#T2{~h*E*wP=`1qtgH%(m4V~+HyoBalyDH3w=>d;ALZ&_LH8{K7T`2klg}UJ9#l(M1eCq_S1eamnTdm4A2FI=)o`eU96}=FmNgc@g^S|sQDOU19|j&ym%os6O=&KHM})e<?k1_Re|6)i9x1|S05RrSMoRD_c0W(#O4uaN7uYkJzr4L5{CM?<%>%6SgruFnGjJLK-OXn!>l#wY2qjD~5zL|4vvrfsQ8_r@`IXhJG)a`ET<u{`1=L*3|6$<1R7QsJtaCY+MOkBM2`Fq)u-2aksuYrqt{(?cHQ~Ech^w7VF_X;)15~fmUCb;AiK90*qgN>A96DCZ`a>cnf!X}Bv9mQZ99$zSO}A&n8)yhE5F2lTgJ-|piNu~SxfK0VQ1>7MiwO_yHWyAo_F4`MKav=MedaY7eop~5NbW3`CC;d$_omeL6A-FX3nO9psUilaD|V5=Qo(*=B4Tn0SG+EQFsxG85xM*&yI^Zl$^{k)9Xn(4E@9<GUunG-fqd<Tq=v0HH$F{!TOb|W^c`J|6j&rLMH!-XSHUt=kHVs()b~JGKr@0aZ0BQ=lxD3dFg*;KkpHm>5h+oHV!w6jbbSnIO?`DbOEXy~yb@2?oW%2!c;1GhCZ38Fj*Vn$u<m-5#^on)_>aCaF)h)PgGG=zvA-bNUsabL-3IP=_i#hOaf$tqfM8E6N%11zI{x%8Ve9PZ=uBi3*hfdIhI?u`=aK5$Z7me}SSFfF@gz%!h@)^EL9~BLBr~>fDSe!@<lNCgBtID{-YC2z86M)GvyGxK=$+sysJ}V_Amqh^`~xCFD~=^MHGmP-^o_+RkvNfw+McTCf3ToNHd8SiVPXaruLg5n>sOhxRK$pOQOZUJxsR%OOT}Im(3i7}S^`MBX=o4oTOt0m0@Vd)^!k=3D+(^o{zU#99lPhs2u?E#YC<x!h3eg4weK?|Jx}Pv$RO#7MJ|a%+U6^T5g5~pB?)M6L`4Ju_yslz8iuh9nmINfA_dRLjYGoJ-uxGiaF5`7DG6|KJo^VEvihUFHz03NxF0!SCzG!cg3E+9t>(sdx|?QqhyqdQhNxD>RxIAt3;;MP9ks#~0#YpD(!d_M2q*lb0$C>sd4oe6VzENq&u4re0oP($@v=tuZ25N#fam#I8M&)je`tP)u$=ir*)O(;s;<eak2jZb;HhZade#sx;1k{G1(1p94Y2`2?$)p_71F6_<O#@DmT<+3ClO#Kyl>0NA9@OD>uSZbvr3AYtL1z#2O|vjs2NztY*=GAK`JOBI0Swk4yQyku>SUwf-T`NViT$kt~ktk?wcljx3>G)o5TwR`fc@XmS;W}8BqcQ1i2iKq?zIhOj{LzKvTsUIu2VAXc3VMA#gl5cH^xGGQ%q0u%$f?revEGII2V#=q<(?5>cV#o3Yb)XxrhVrF7Z}oEU&DI(!|AIezBrw$Z%c`sX->`dH0S#;78ma}}r_9P4$t{77WDvmJlHC7f&rc+361iOwIS<L~lt)&0m4jZusf8LXi0c|Pk#GObodfF-(Poe)pRqm=R*1c6v#dkKzp%j)O%HnPQWrS_{Ukr83m;>4=_+A-`u#F$mAge=MpbcDmbA7gW9Dqe!!3B_);Vs)_UA2d|X4&=&S=a6()YYI$|>_HdaZJS<|OsI-~E=BXWEQcoByfu*71{ZqOTIYXkDp;8Us<?D!=xkQb&)|lACA;$AnJ-^yC*zQ`!kBdkW+@N6+dIo$T>ugrTV;;+x|2F}!&eAWY|kz9aVe6R;!@*^EMQbXTr-3b43?-4%7+d4tMoXu8bE?wEQ>8DQ9VrOa*NKtOds@snzg_6BXN2Z?H>AHNQ_RVPm=uLh=hF$HBd}JHiy46%k2YbB9bE078@6=VQiBxXADQwX3&x&_zK?mgG;y5^#HLKL=2W^bCf3A93hrkFWEAgmrC3hfH%e2StL%WNjZmfEJWcONr=Q&|6y~6oG4d{*&*7x)A}kF0XhUzH1@6`2k?5q71$ISk5xOw=oB*M&p^Sg$D6%#S*xhWCjhW$wtHlRhc~ncglbkQm8+;n9brg;c3T%eh1YX;>$gZW#*`<zfOe>#DsGwN(6E+9merY(%?%;s@L*|YP2&Ei%pyr$`mP07!m<3J%Ht0EoL$BWmBp<cZcVBhDcOAC;rm+s>JC$H*dt3!Y%S5tFBb|uqinL|W5*~j*8R-AHf_3<U{vP>&FMs|%K&I1NUXunlAhrb!Cl{A7)(1ukI4l>PB?p{Vk9KaWoL3uCkh0ejOxt?uLm~F0<jX2UoEs4SYa~JOW=cbT77r`zn}p=+z`uj|IEj)9#IL{(dXWvqkUF}II*57KA&o!<RP68QpdmI=qX2S#20^m$)cOGLymQ3=bdtckdFr-g{*Z6`9fc8xlru(lug~1tyyp@8<s5Kp~ZPk`eT^9P#D$Rb)9C|*@g!SwdFC*8{*3Z$k6y5LK$dhCid&C^zo#Llf!q~+AZDH<~4OM#;YK4R629gh1o-Z`<f(Wr7uHpB^#3Jmwh>k>Q#;;Y>Z(0pi8e9Hg(n@cIp4ViiW56x3}TnngSjLW-T%kOVISg?n3fq!D}R&8S_{wIOcr>)9d(9_m9Zi%v~LiI0NBb5xpIuKJCFV&CQX(J7F(PCU!#)r7FH+>~WP8t$vNzzcKX3RpAdv7HOpTe06cd5-*SeCi^D}(%ARt&Z0T}PpN0(@k<juY!3IP3$vH(6w=lxoVN#2LW~lokB;8;aNgNuPzbMsL$$h3W>=t0tq3EOQMaCIndhi3X|myB?uqr$38%OiJVSe(Sx??=+}O5xPYX{<*$J`70W{JK6Wm96HZ~CoQl2zK8yMUSYq^F*sRKs5YX|Wjqn615*~}_C$H@bDsWZoz3kL{sobw+s%03i*#xBW~u-(;#kOw9SgmoL1Y-mr(Sfqq{{T)yoqy;?>(MdN-hb9z;bSYtB;?ZIwo}2~$_Q*yq@xV}Q!`HQM%8WbNh;4Ojq7&fD$L|@j!br0_&W_5+a7ghepdP-J@3(rMPdjUtoLHc<X6@$zIpQd`NpO8G(Pg9tk(O*L+o^i|W$xt@b0^tV;2LGSY%-HjyV{9+p8y}yw0YI_g(=^NQ*``aL+K<%{5pdRQxr8ATvz^882(X-2GNHcz~}DLvmc)J7QSW7%|7yLAopSw%jc}Yf`y8ly}*_cNdEsVkQxWPpcs^m0_-IGi7#zAZK<mGB!&x}Gu^zbR`0tN#pr;lM2oq`QM*z&ZXq4|A@SiM&sOasx)~dS*J~kzSgCXJ$6zgg#+7WQDv~i#0b$h523^4k*#OMAWWmARX~FbjAk=}?R_Bk~cGtcgDvVi$E!!V;qzL3@iEh#>igbJhngLP~vaZ63R%>0aG&-L?N>zibqXJIYVnplRxY4wm9gTDO0$|GDZ*`1Kcz()GgjcEd6yHs~h13Id!u9@l1~VGeHYed5wUfR&hQBgUx_d|(eIh4nRuB>3oMr=-X2L$;O-btz^*GRCRGcuL7_2Zj^rd_ux9ZKQR#}z>)B%^rnoGIHe6)b**(>;#%op14S%0h}KP=%{M(|Q9ZdeN^kx8YRBf1dMiu$-n1@?$f8xQQJC-#l4Uki?CY;pVV97Y|5HEqO!_ADq2M3=wbAA~gy6XO@RnZ;VDl6W`~R+)w1ZW9YoTivq4(T{%03c}%!@eBttK>Lhya>hGWdW=6j4OX*-RxdvmE4GkQA0(^Xq|Edtm2cG+shr-2RQnnWP+Dp}bZmI(A5O@5P?k6CxpIR~BF_Ib05Xf%{RT46<P_26!2v#*6(?do$Jq)ywy&qyC#ul<bJv&Eq_EKW-3n_|-6Elz#;XA;coucl4?&YcG4(=RDcE#rv?6IXPHwy{?UP(8t8q&>|6@qffrQ=5C?JAx!6onlcO$wkY;i++cv=lRx@lx^qWSP6Gzy$X0`tzLQwYB@nY%2_0YC(B2`a&k1Td~7H*~rtG#BgEaLKi>A<8>Up_B-{{~Dsfm`6p<I36z7j(@`Io<Qn9q3+E{=d6@qSt|N>Q`?J~cXo(T;IU7{sXPU=i4SM0VrRr!G#BxlWIVGTKv2*GVk#c2Qhve#AW%FY-$4N?P<}iR{O^-^Y>_MJtgg#s0>pN6$_`;^Mtv6qV>Cm^3`OX(85u^?cO5T^n9a81h%}U~r1rA-QKBS!UOgcv?+*EvC1T>QuTIk;%i5@FoQo`uhf{b7wO5u67R$1*cwHX@S2>9+sDb+;*g&MpXoN+J`xo-`;Xqkf{_=qSdQ*x6seB4=b*WkHzyY2tt1pRl_IccJE@|S7S2SyFGj}Z8BOW4~ILz1J@Lt7>kao4Rw^u8RPzXEd?z}?mcmCmbB{$^(F2PDfpx-@)2VisS%7U9d-T4T5H`2narDj%T<?IvST*;4*{?rHR%zK{aYr{`A=>P2OoIi`er=0a5KCRDbi>N-untWKQ!zs6Ku-%<-0kvH&7<i=P#_ui=QQPrLCl5HKm4ZXJkV#!&s56Moq*i*+4GH)-h@q8r6DqkH{XEJdB34npuuw9eTe+4Ni%>^e?|h6lW?&FB;2);|;Ma0J16<2WNS_7H5p4qD0xmnn3KWOrjh??%977m_nyo_zQng37V&`KyOO8@G!GaV}Ldvq7W8pi9?QP>GCITlKHxF5GOsE&0sjXrWV^j!lQt9z3aBy;<t6G^>LpDzzYz9QPovLm|cOpGl#K5cHNX&EI52c-M;d~3Zz`#_w6qI&-;69<P5b(YDbCs;w5Xsib)y&XTYQtTIc2`9$StQdN6=TeE+z|<La@L5z5Q57CX2gr%;9LHRNhK_NIPxJKML=TNru<jskns6Ir$Mca+`(re4Y=R69|ROw=oTd}&QLaP2L3OYbNkVlH_3XB!Vx-!h^VaEG^aL$l?6viQEnsRwyv6+Y(|@)-+Ivb<B$l(O!0QIS5*&Ryrx(fv(x#GM@)4pQJSI9j42Au#t*$$bIRomk5UF_SnUtf{f?`!XqO8O{Yw=P0}NZxxM{;6K7yxUU~!lo%%2G5DWHDUVt?E*gGi5+D2?Ash(LtC**IJ$Zmj~!Q+YKC*?sp5kRc$R>W4S^x+ldvMvib|F>~<BYRVLWf4$jHFbK(hD%zuDi1aOTSt1(NaH<U0A}MHtZ~X`PVx0~e!DA4^%oVAJjaFO=%6s=N{DR^U%NlBV8J^kLTmfF+ijWTh#iIRX7fo%|eSLnX;{oDuCRv5{Xf7_{m~G&M)QpI=1Q55oM^HD+A?pD5%OXrfrKy;vOJsUIIEsT)h(_jZ8lREiM0uVn4<VyQfAdcd_hEV5<gsF&i3`g1&HpzNd6k1XL3)+W5;%%y;KF)h{e-2+#G@=ZTdQJsObs9X$#lf-KzdpOqrN?SxbYu9Dj<9ZFlkb*vp!$~%9!%}s(3h;S2bJAstgC=Clt6goiM86#~|KOX?T)aPx9KEIP#kIcdmGOyjmIdFwV9QgOD|hyUMi-qwT4mB4YAM&_EbGfkoSahM|n9+AJnh)x0z;EdNr~j>2s#!NC@L>lPgYliQf3fL+|Cs3X$3;2mEZcmCGN^a}WHMHOiA#3KOC`>$2i?ugW*o$>PZ(cK;)hp--z$hMl|RdFS>t4*frC|~VK=`~Efn$SGf++w^v9jDYm$f|A9wMQLM(XS^jhX!=pkWFYphosgx)bTye1tZ83DM%%!wq(YnA#;n$;2fp&&N2n!8|nL@x^DM4|1kXj2t5?_-3_Io>LIK{%^uUPvYxNs;D+fpG}DHg4flm<hMc*R)LEFreZyLJ8h*@=beT5u{r}LSIyN&g0%ZG*#Lc5T&W_VeUdXFu&3KxbUUCw{KGWWD=wNXXi!_?0nZEbkN4=o`IXTB2<3tMDlKv7~^N1QLAh_Dd1h4RdOAhjFJisCUs+yFmV=P7EE7#3dZw+FhRXrW<6H`iOasUNQ<rIRm0nRlBq{_F*3<i`8Y)s%=b2fpN0WN>2_-!M5<KKRj8N#t@eDwhFPhV}mPs9Mi=w?upT#tRq8d&%9JOcJaBTW*6wY*N&WcpnT!>~3Le0ZQ#5oZ3#eiuu4NqGU0u+LXr&De67w*6kKoVjcuMYpaI3##GQ4M;t`tLfv29U_B>w4x)G$P?5RWFtI?h{_B9Ude$d58`u@%pFvmwnN@g6-@I(<c-6CzXhCTSx*7C)uyX95i%+qVfeN&pNEe#mXNexTV;{vW8J4zQR+Fq&S$!wZp|Rjs*p3-b7e9^eghbxr~<3{b#!lrmnv|F?|`cmK|k(CptM|h+VWxM<GhnQh!!Z;x~=haj3!etL#HbAKOX723X<cvICZvB)%rnS-I8Ud3{YCymK+Z-rdP+86r+wXxoDDFDAFgrG-R#miWn;jG+ZUGiwS|VIj}KV?K~6M0a#0_H|ZdjqMWX_0+s^2nijRv54BKkcr!BdFCdD=IY&A%)6K!YzlsaM3ys>D!j(?&lrM$EAdR+hX@7Qd=`6a@jaFW7=`o`Fh|vyl0R~*+RB_KYUgAS&9Nv+ot9kb>!d$~aK~=EUfB~-T!KHaFw79C=!JJk?@#^_<Cczl0C<`lj%nHI$a`&^DJC)_#<WAX;t<O=CP7d63WC;O<^I}4QxceaWrD!-jdc+L|(3W}mGex|+esG;<`%Z0fi9&6vcQ={fr2lF#-t>iCL@jKhD3AG=u%IKci;oFgTnAe^*jDg-VYpqkH;fA6_|P&MRBJ)wsFczOP@djMarJ!uZN%j{Lmu>$IK!h;Z;uE8w2Bl^tENPBdiWLc;{sI6jOUi+%SPT<CRk%7Q=>Ol>=d4+<mI(N$CNk38xs0H3KC$xlBcy2r}4w&h7YWWAX6=QzDq;CCQ;%?-1x_;D9Jr{<cL)n*O?Cw6(6!yK=*$Xt4MS5{<Nx9pFocYUlyweE@5tP))eNTV_mv`E`;u-wTaXr&REGD_*pQJG03{^aL6Ni0_yBfKq{?)BUl}c^XMY7dW3?jgoW){ALm!#QP)vBg5cnBId2?ap(~Lay-L|{-=P5X3i>!D($B#4X`atoVGh6>M7Ydgz=Dzy?`Q=Q_rMV`Vq6ytqT>Qe^McTj&0f$cVVPc?LY1_h$f!u~n4>01_unV(F?t4dg}B1|%a#e50f&}tJnPwZ4$d|@)Rp8MYh_g>JH^bbLgZ!mS!kcPsGf__qNVH5Ez6ZRh^P7pOH{cTiYcesVd96+KnRWfhT?z)ogx}pVJFc74W)ewhh@$B3Q)v*`2g4%WFIcc;U^IlHSuNi+f3)k&7)W%f@hcshN=%{$0+w*H0>u>pQ)IPp!T0Y2}{K3kvhUw`n{T0b>|7VQ)6OclPn}wfCjrfnS1A|n$Cx$DW9dyioOzZ2CjF9BbYEDmbJ|h%l1Vy3yE~`;Y#*99nu8V_#JH|Jf$DPXB{XJ1$EIP$xjuYUa_XXT^m$0Y{(Z9EPO5(Sqw0ZNaKTpzX3=6{(_?_k!IVCPA4vxFfJ^<jCjPH<QQaUlT}qZ|F}n7fYKucU|hKlI=3mVYifo0d$v5PtvDnX=qQw4d8>Sf_{)byWFMLa9hLxUC#i}H6WCm|O`5_Hg;>vo;=~uUu`>+GqRt_-VY0X%o4~YbR~R+n4&*}PFHQr1vciCWm>*C-^^llg2eNP#C-qpE?wOa{!I$w4A2b7XximePOLY6^3sjvu?4R5C2bTvQW`tm)xUR%58@mn?6;>RVlByYR+oh(mrGY~D(xMYyE(-DCjt32=E9=G{FaU{X`FLPpo8t$4u-TW@2NJq<Z(0uJ#4Bbw7RXNP-HexpOw}6fV6#=t(Jz4W0x1p)Zocb3gyzY+KMXxPbv1y1QlzTMhyP3LzBD2ZsES9n<+AYBqr`MWwDqlGCEkT#6;0+%V5h{-OjjE>g>)yO&`Os?@Hq)<L^<H{5$jq;JV5MTR`p(HZ;8ZF&9ZTdxn^~j^PIu^?OcZ77)K94pSh}-p86;q*~-BIN=z!>rj4sJ@mMLVnz7Wt`xvq$0eHWw58hm+YaFxM(~RmrGa`?_mW9qUO9~V`Ke7JGUYG=7<K~9&a)hkGuSX~$KHT|$yv%cfFEN_1WT4VI>*Cb0?sz-zl{h1UNLH{(KmLH=;%!*EF8~V&fD?r#YX{9QZXTTMbxiys{&wEEDm_88)05|;9tIBG5Mb6XUp~qLE(p)x1qt!LfhOV5Yy=MdhOTg8_*`;6r4utu5gacO&5<^GwLa?-2q_0zLf2Ms9II`u3Q$;aUgUXI{IIT{-wB))w~;d_f1aBMrt<;7Y>-D*$+a;?F)Sww?qzS>2aL^B)F))vubH5y*0-4C0hy3RFTNz4K>DIHtuyNoHTWxtZrw}jF3@zzK}pX|Cye|Pw+_ZWLPE>Mnhnfg{^=pxvrYU({ysL6Fy14CKg^%+5yW*-@eX;@R>B=a{{EzEb-iG&5IBqWD;f>uIq2yxTBEFw(c3h2HQ)w=Inx2bfUiC@8Q{+zdkAv|Fiaee;g|F?8}E;nhz<ZQ#!cYWh$^!qj8YBvdDHJV@L)_$Ak0_Jo^N#!X7;U~o3Ci8WN<n2s3>(hQrZ@!o9qxfME}bFoB%irj*&_b8qY@jDoZk$=U)ll$LqGLC_uuc)+?^H-oWI)+MgsmO<A_(swpG6`3kuoW1`WR?KMQ`*p3ql5Ngy-7vHKFCa6W#)-wV;8d~Xi$bpM4=*D2a0eW)?sM@9F|2=sdVPckxk!X*EH3a?TLq5ywg{Gl<BLj#&F4m*)Fde?;zKwB>Z^SG5Vj|r%$Q}k7#-C6GcusiNlT=c=^b(82gt`2}PGd`AlqAIOK15V5>DJ(62C6mXN!%W9OhXoMR46OBpn84mYSpiE0Z5Q>mOx*1_JcYN%#7`nih1gJk8CEfh0mXy-C=@XIUGP=1VE#4_4W?frF+QLH){LVV-Z1uCO~VzBSwI&nsT$GQPD|i(Bx`#yXXP(WBF6~>5Nk6Y{NvR^ebFf=W>Fjcr4yoh8@S@sn2jKbHZg(t`=q~C&B^~W9@h@Q_SMIuZYGuv+)CC!78L;772}&;1&^x;ZqKnTAhgI3aI=Wq8S-;$QPG8t&!5$%j}=<v|IH*Inii~?gKc9EFQif6fzdo7)Z+e^`V7{C@hTAd8K=u0%iMw2Lc7^uN+sfD7c>d5%x$zW=A!a<!Y+ZF0Ud76Gdo5M`*t#zmkf2)ph+^F;{35`st1FcHEMv<~O)US)2b(7q-)cnR}|+wC<jbU}u=IqXp7&#n@2%en)kajAB0bjKS<M)%<yO10nvsTQ{ND0OH>z9M(+WU4<`RSH<XP-(1ns#T4qwze$klk`t%ndbk1{5r`GnUgoKIc`Q@uF6%tfC=c{n(j!DZlFl_nhOj7d(vKoCW<ONg&j*s>vAUx(#|s~TJjO2X5TZH3pK&<S4#iLoV@FHISdgKmyYg#8UP+-|e6FIV!mvaXr@1$kYh-8~rLkTxZ#cd;7P+E*&L^jpT6me*)alw}EB5O%1RJN@n=Q+Dd&v}ieHL|?P!o8O`L-GRN=(U9axZy+A4vL0#El54DB;~y5@~67qpnV>_WaNnYz2NIHYMrn0xdTtQ1r2zaa)nFZ`7#owK8a&WsU{85#AG&rdfw9-I%g<07o{m`NVliP{LD20Db%y02V2HUzm+P5^#kmv7(n16LW$R+=9U8z0rd{`XG>DBi+fkEpIZvT5e2!f&lM!Gm|yNx-Kp>leWmB1q(*tnG*JZX?Qt|qQ0nnBpP8~zdia84U%0705!=BR@E~<nJv{{LFLlAg)Xv`FFxWNYG?!aKH5Q__makdLN7dTO$omBsZC@PB@DPedK~B3czk@rlS2*&J(YEO4Q1j_>&|&j$?l+7-r^F~Ukg;cMnBcut!1W0%+cE9<jz@~7Xu@5Reyr>qwS=bTj+K3!_a7M`Cy5*QGFvs#j-hg=tJ!lnk`<O57hQx#ar7I(o^#))#~vIqQb73UFqxGNm*z|ZdW!Zx(J)g(}Bq@-J~cg+0+)4V+1Y7Whulm^5kb4X%Dkf+y+VW5A~NYtSYUW=IZ;$Q$Pi{mW#}hDMC&j=Wc$uKExIiH)}5**1tAH>SryGuU}EcR9!46Y-T1xJ>Aqt&;`p$lSMYTasVL@tDGWi=a*5~(2?XG96cRNH!jOph2#vr8lV_J&F}~V>tGqx6asU&F(c%)wAtCOjaO<t5|y-pE964Ecj>Mu`^tS(v~`2Wy$;)cKyaK7z7BbbIK3!i!b;)xCF!d`qV8jq?RMu`ZE?xlkb-G<*8|x_P-d@Rk_Gm6;@kCICZ?tG2~%pKD2tRhKg>wEy5nBT*;cq+yC^fuiDa`=lRTr+U=)&ysYN$MMF<qn7Fmz!^!XsJG%Pop!V+_!SEF3q5;z(@%$77z?Z<0*LGoG6@CE8Lipx`tN|+oS)?ATYplX|(;@nhrfG4+_c%sIO*ajDGosTr>*h6NGEZUt1h*vgR$WwR&NbQi*{3o=G-9q4TFj621BU|KTBwWH^^vb^}dTzVJJOriZAr@NcA*L2Tqwk5;1jL4ofy)p4bkIx`@GT)8VgxbAk{Ze6p|oM(r&WN^aT~KD(3F{V>O@rFOI$2&QDpNqj_!(>`h!p>4YC#CLCxB>EY=AHvMkW@84!Ly5vU$+rU%OWC)GOZrvKGmyfcYnwu4>p$aQ*ouUuM5mrgR7#S#fzID(Wps}{H@CIl(=YK%>n5stf~@C0F~g;s}xqr%`Nt5c@qBU;ijECaK=%o|#X%^Pf(BdHoBkw;3#_v!J!f4-2HJb?9`RPr`~@-yq>IkJHMIF|BcF#K$9dx?51<oYIpfSTAK@^2}9+H&VL88K%pZH8l27Q?aP1d8-oPWzRt5%^~MJ1wag0!8A~&GLv7(b*gNN&#poD?qWnaz;0c96bi@BU%TK5w9VEL|EllB0vedv5Q=+kyQtf@;14tw8HqS_i@x6J+A}r{$KE{c*7@}?F3hIxK|OnjnzKQT)XN3v*;KVNLK8gMdN+MGtr6HK}j|=c>t^e1lTLfr~xQZ84sE>`oOS`f)Lbjj$ZuSCdfdHunxTCxu4FlT>}(L(=+IrYfumWLimnDq+ICLCR$FM2LiZ7!NZIZEh-D8;KCz>Ju!5*{$ii85JGNmBHEeQnpWP?10T%C*_;xH4~dnti6+_%X}ae)6u0`h=uR7meF+F^3Q|Fe#uj5)+H+wSu5(>Hhkl5-H7Utf%k^VJzY6A^VOt)vY}>NpGO6}h?z==2y#XKEd&O|JEuSREow!(=dD0@WG3L$0hR0>ZY)O6n8ueU~)yaLZ`AJTh)JcV9GbIos)3-qsu~i{=bRFd8N-(Hs9AYEMOoJn7n8P(&JRQ?&9|6Y!MvGPecYr4QFI-QaA7>E{%A)44^pM+`&V~jp993x!U4v9t*OxyNtJEHgz3Rdcc^<XrXF&e&Bd8Kww(F^`^^;Rn;;=OlsY{uZI-;F9f;1^l+@Mh@5=@qudSGi#0ZCz9$?$0gnbI+6gt;!I^n6T%-t$O!7fsA0tAR-OV<apw<NK(*G+FvY(TRuUXZh(m%KeRyE9dE0$`;i4LUkFR(V!^`*a>hro;A`vH_|(kkt*Cwud=X~ZF1@Bopg`jN7#cVNIX=n4FvAD^gb_Q>)d0Otclt|W&3qfnCNK3iE~9gaIiKXAJU<8b`x(#_k4^PLu3oP2ZOerCP<kx?0j$XE3!&j8Y(q97xtjlz>EzpT#<IBK6hQXJM>fC0)>ok94~mEb~R905x==@K7ix7SHgD@=oLPjIkVqlRbP1~ziQ>MhbTKFuaFU_@50SkA6L#3M_`Z|8VIA6=59Gm*w|3M1-pJN_qVRHpU_`3q1{D#5jFBjVV2PpyZeE!>zqR?$+^zo$+himI-dHq?-_VYW2wtak03VhuyM7n`gl>(#ZM+2m!~{vFyvRZ6&Aj&0dytbw%UI_{5CR-b;=bnuUtgTf*htOc~A%#qaq8RLAfK)K}u6?crwXdj*I}krt-`%!eTeBF+WQ^{)RpGvtH`l8j0IrE0Ybr3~fGX*2t7TuntDJXX{xO!=V6m6;KNw?$6_7)18M&XPB_?X`~-$l9f8usdzJ0jh(QL&`{GJMuOjMwis5RQcClS^lw=!PV(LyiNei7T3JD&Z{yA~n0)_E4~DHVN7Wb9;0*dK_1WOd|Et16!aCcg;gRveqru~@zu#OdOz^^<o7?ITEToEzF)gu#g10JYD(F?;2GtAY1(ScN>78h-&aeQjXQj_%AOE)QloFT2V8z*PP>vV$%`cKvp>Pw+pbPZ->G9)i`*3P46}%MhLZ#%1SOADUy{1_cS5O(`QjJjjZ76?AEg5x@zun(ico!S;Drg+NKi<wv^OCnVhwuVqfaqP_{iH}j!~?>s-ypfr3SN>WHo%}L-VK_)vG|}5Q^`2TnTzm^cafye`@_dw=*?UcRcsJdnPkiTSg|`r#<3)L5>EPS{Zf2fT+GIOF{kFzcBArEhMF<O8HdE&0J)kXV(Mct+<E?yMjY8`aQrXztlM8V%LNRvb`4@ASAo?4<qG5aOT~p3<+4(T^i1ntLzhZU9PhSAM-2gsM<DGfh&6H64km`YJl1p+Ui)a~)A5Tz#nTxgHEjZ{^hV8~HfgCVB}f^N7*c}gV3dSQL#o)xqa#b6P4KY!>!$uhJCr1X`1vIiKrYGgbd6B=8JsL^2SQ&%StKPt8xI_^;*~iT+&jfW`U)vnU5g(I0U6CXkFgYSe`Pv~<OSs`fZuy7R_KbMyH3V)+B&-4)jep;>Cf465)C5E=lDTwC8!E0#Fqiz15d`?+FDP13~3&1LtEDgm+*@m@D^JHrQkoTu36h)lz@d?PHza+VAY;L0?Jw(4%%G#_JH4(?J25<e5+SRID@Mrl9F1I>lV40`?Ye2D(>`A?5og~Q~$(zUexMrH<#yZJOCk9D4ux=p-+qwdQ1Q%I;+3GH~>Ef!dndPVj|f1`FHx(EE08*zC=1PX-Xs#4%$DP?0?O89VjGf%2wCo;c+Jt!&flN)uZFf#Z&awZLwb`M+kXydc($kIZRFjdk@jEKGH#RYE2?yrBkdB4e?L^6q5Sr|8Agtw9bP0oJJ$U?!?%*+5#i~353XBNAtgEsKY`w5ZWt!d$LUZdK*xaP64V+Hh1!_Vq*}7l+CbA%&xwdXO&baHB5s|b@Jp<JdiI0;mFklvy;oPk_ym9VU}jGL?={^$}<_ji1b3L%@WyJIXFk7TABcW3&$1L1kydEy<*j#cI)cazwMLI9wZ4mlHqQ_a$MB}5Qp5kqBhGA3OVu?oGC<0#f2E-Q2h9s4#1{mn5I6rk&EX1Vh$(=okz6qt7PrUyPwvy4G_4P)6Cdh0B!&$`Ok9cGq^2I9<p(?3_Y~E&Sn2((^xtABP~z^=xw&Cn}<Y$4m<2B%m|{7R+DH17AKMw?3}iS*+FTwz5#Qv<X4ppE~rg+#5s`%rk7=4sKq-z5c7{TPjiHA@~@%iliP&=i9J|A7-tKZR}6t4VS!Fvtp-Ia+$}&9u^a+DiY5LqW=vSYpQo`)b(fT^6h~JJy{ioea!mYO+}WC8p4*mqnJT`mk?4MGXJwRQ45bAA0(zX>2TE3Pw1D|8GD-blaMGs4*->Qi#)r8PsEI+4JTKd+M^P&Z#P)%<I!a4VylK<|yJ5|J<0kUrfK0YWfHulJ=~8hW?GgnJJ9#AC4bq7#bY0ReQzHD?viP5@*;Fi-vF){y3Wxl${&e7trTObx9~*+NQR>`b41xtHt?YmZ+;_DYG4Q-vzGJnc{ZqxWXCYQk@FyuuR3cm3A5v<!&3OIdBCSl<m+{D$%w*{0eozhpa2>3I(#lylNm=qMl;g${eBBS&I7Os2A}e$54C(#~W6I0V4(y(L9vlMeP2S5%tvR)?xi-``X^{a(w=0w{A+iS}Nz<;V?;>IdU_O<02gK(nu1O^`roIiT%{lu%@eJ6ecB$kQK<s##2Ym|j4zb^Ra_xiST3lYWWqgVdv*fj(FThc~-W~c6SZW_R-8we*MC4x)@2;4iiNAT5f45CqS<W)q%MY*aoIJHaI#WkgE=_w2+ZUd=mUnc3L4c$AUGyR+-T&<hk(a{M?(d7UU=njwy}(w5FF()h7dEJB*FgG%4eK$DFXx!zfO?i0k@Ra7B6@Fr5Z>NJ-3a~uaD1saf{VBP!Iw70xKw+4+QV6HT0QD<E@3plo*Mk<!M~^~3CpT#L8>1RuRbW&XwYgn5q)yu##NHACpeO`pg3m<Vp2}M9>dU;FifTT`}d%y;`JJd5Uc#1jUf>DddS``X<iZfg263aYzz*b(USme_AklCDCEj$B_lcoz!|7}GVS01=<l8RrDx7$UOt~1!E`7g9h%--%Dr`8=1}AZH7?as9s+G2^`~P(1neCFhtmD>Y@}2>GSdEydv_D>JakG9oZ6SH8G1R45aUJy3jkM6#{XkKo1u76E#`$z%8Tznm$uQu4dF*X7v(cB%Dtko;k8-(+F>~QNjoAh+Y5nSBd47Q!?}4zGz_AS)-MsIr;k@q!UqldXz3uqGe2=N&6>jyDuxx#?$c&jc)o(^1-lOD!IQJ_fIb_%Q)Cxs%qzkW&|dx$5P=wAWS|)j%BZUG1q!UKg5>YZusAb#LjVQaQh|_=WH*_w7vAyEV`5hb6$#qX`sYXhU&tGEd$y{6Z*j*s50{35-328;1js6r6uuq?E+)ypJ1S`6j)@{Y`@Cw^kr!3dt2Q`v^JO^v*bIOKfoBu*@JP5v&oQnq`<uLz<EUb*UEZN)eV)W}k-RQ0bgYz`@Js>NuCfKkYif+6EoF^|UxRErV;aw1^83z8YASf(S{Rf>-=ij=kDC984FEu>X6N1a=E-P*W6nY{cR=@2BdAx$lVbmV6C-v98IWi)P_njn47xNmW||WwY3u!%+8JkBqH2_vjTvP=OV7TGTy9wiDJN{ZaQTNIB&MoaMhO}g-s7{iPQShQSL^!<<uLNF`#f!79H>7ogUz2In;Q+cV;&Rb&3Fv7h6yGcdFc{T?X?9Zu4xjlzN^6m{5FV?au#6_>Uq|cl9)3Wjf&ngvqL!zf(ACoGp%oN!OKg=Q~1^M7JAcLD2Up-=P>@bPGCZ?TThX{Nw~5(<*^eMy5sP;8klJvJbOM8!E;C_?r%BI%$&5`l2b9N=34O3SXL@f)?9+nGpD=iBzG2~G=a~2kjuaQEI|baIE3n$pjnz(s}?RkeV9TJe)n)QMXj^|?$6OogC(nb7iKbp3XV`6B@oC`5(ar2YmrJ~wccH`Hr5N_z*=*pJNOvj9;#rscxXmj>kF#yz_3bpa6KkiH(TIf(c=cM?1Nlyp8?k<EEF!j!drneMbie+#ad<b7<P^j<EZmR*E_d}+pB2cpT4xOcGTUP6NX5^SA%+jsD)^>Y+Zl*m`A~Uvmc9T`}YxVTv*dqyYHpA%>o41)>$r8^mV7l*SRGv9HX00QcU^YviZc95uBOw;UvB=0U!50Is^vk+NV2|Eova_&`pTmV9YwA>qzpS)Em+rR(kGANIVLEQMy9H@+vMybOV~cnq2~0*zhy&=cDzHke;eDh9+FIr}zC*TIu+&=J}^q=Z-XB4G#;~(y)@A-p>N_X+id!25Ez+?rz>b(G#$p!#3$`(!fFw8+BDxi4=dsnyE*HvijhI_>>_@_Ppd%r(n5Ah%;U(hvSlrYrbF*@#@grAEh8CAQRa{ei9-+NtInoA1P0H`ty|3rv%&6W84Ow9JWP34lUIZ2L6d`#?U0C3F1XM_L3fp$3{J}6;lb|?kHP!GGJ;&q&$rbXY<0|k}hpcbsYdbx|=a0@??xCu@!Oop;i_cin$ukkI3ae{lfg!#eq63VH)E&X|_{_$WeCl^*i!Hc?+-;891^cIIE=3-(og3U~YuFc>>)-p^XAaYm0(Jez9ktgdN#hv>(A=#LsRsI@L3rK8{R5fPT^y2IU}$W!H4O+4xTaho)j&1N%xR%XD@LIA@<j^>~060n)tY><2vG=p#mb3;Fw|DGEbFAsESqMI_)@kte%c;8}^GzHj=0SLb7_Odsc%uJ=*GyN7#JYTGrtv;V!c|1J&o@>*<;B82A7=+Gr@t;Kqp1z|*DJervlFWkb3V4qB|Ah`!kn1GdZX!q)f!cFNpKDZ7@j6xc=_9uel{>vSZnw3HnC<Bab_zNf*DfYxf!JRxZ0N|A{=ZKf9eZ9}wZctFM9Z-a<Eq&Va0&ptDehIa0`g(9cF%p`!vt&(iG+yWb^n`lNeuWAAJzYyRu9tu}rX9UN%_g<m;k7;;sv|3;9(kkfm_x_00XW(klMh~_4nAD%y1-SeY^CK}6GaeEl6XOD>oujpTORK+xfF@b6A+V9hF@PTX)6bfjef7_Y2e-Y;4RoXos&gk(;s3$L~8ni2po~Pj65kj1K~k>u4(IpIx}4@4U3)|i5D^o5C-JBFSoAJ+%KRMdwL!H2jX9NRO<yZe9nZt{SYwa$ch*DxJ8XV1q6tIxQb*7t7;R-%HM*-4F$8HzD@RM_PSOR1<`c6U1?-!5)#G)c6bk;iJw(CoedlSyAo+iX(MVr);N&)&#cr<y}Ku^If{LR*=u8PI5hCCe}%%9%+Bb{61*ll;N2P5d;!f$)95~#yNZS$D^`&#4<Yi6q0LI!c{oc_t#RM6nAhrqG5Cw!wp_DkM5OQ!K+?TQ2DAC^AO>ikq;sAW2FG`-m@%tlmG_?7AW;iV6^&bQS#&5Rnt0${n^HKK)_?;4{z#<NQYi{xcR}yu+e!-s2b!+1iVXNVrK<7AXT?xEaJc|t(sFHyBmvG9)Q|u!m6GtPVedqYutpeBDzqyCuPX;D(w6t1A~d4tf7f5e@S89x`i<#3<m!pkbAq$*0ctVaQ9an6UXL$Z9{TO5(u$S|P*-06uiJuV@T(y!8zf#a5lu*-b6TSSffk*T#FXeJ`cmXOr103(*3k+2_5)wp@^%$I1J^z5`<Fb$F_4){W-ri%O2<>Y;RUc&x@18?rPuccPu^+vKaQn`!*ft65DQ4@SIylZ(h0T0V|AHeN+^oY!7LC4EFZ7qXw=C)n@FX6xB(~*p>yP_1J#F)isJYa??rv{UD31XTStSJ5vruRPLa@iBKrG%5w&)Q!a~$I{^Ponesx~41h5Y|$7cXOCb#+K=+$3Gp^znA1S(dOlSkL0_n$99#+0wl5pg5b0cS;TX7CDaLx4NNc=_{)2Qa#?ArItJGTg-b;m*XkJ5r<z%A>*7ByjFSK{8+9Da<jg$jbN`0dU)Ty*A#?&>k+dlg4v2H=M?<4jL>=Y!YWbUo#U0?e`qiWp&C`MK8>VUGbZA<v6OCT_Pnrbh{q%9_}S3<d}Oun|r9m@T9Dq=Hv*|Iw<l%feAwbI*$BGeK8R_8qPIpkK!4|ttJ(J{|Mptg^|~B#tNCvW$+|xZSFsjUT3|S4g+$Q`xJ=NR>d>mtPXw;4tBZ`fu_F=BTs}Ry(BI`eNipZrGdDlWi!GZBy)v2eYz#`e@HpwCmabCja|3^Rtw`&Fmh+{1(uj?02-UkWC-Vkk%UI^IR2yw>Yv^&WYPzNxH7u>8fhtUNag;_!8=D;#zdzkWuqm6Y?UY|t)fkwITG=YbNerAHvteQe@HKE@G7z8$f(YjE*edt2vrtL1rhBluBC__W%5@k`*YXW);Un+odc_E^1f~kz*_?jY$<RbW^mo2B6HqrXo!i?9b%6^gp|=<vR*T9$@WTDX4E;0MgUg`O6X)`xkqGX5!(qqg`~HvkiLW13cs@Gg%~Xrw$O{y_koHR{M(I<F^Z|M(W-hqCIkJg)fZBjIrP@HIeby*pG{uDO0TKhsU2rxl+AX_UF1g!DApfH;R*@}0n3IatybQ^3st-_XUwIVh&G36({b2=r~vRtBJiVZq~&zvOeDE%vlk5mdAe2DKB-7=G=Xy=Q9coLEaflwG#eXgRryf7Nt%YafE>@|qbe@xlG&FmsxR2`&;MJUJzcpQYtumL>{w}BlI7Ezeq}Pi!4NIXl!5^^HIjPreh&@v8nvN5(yfHaSVHd86kh?tHxD4fQf%fXu!9r;Z*SHmEjcJUiBuiYsjORq`n~YNT!Jyc#k+il^?w(7mTAdgm;axYb|wqI8jYoDu!Jm|J+nTTu>g=afn>$RcE&eMr0PX3Sd&duA_S6sxq^T~@#Q9}ZgnUwtlBDkV#2B;;~)fnh8Ta2BT1&Qf|TG{!?jTdVY6t}iRG59C+s+neNr`5Wk!1kf3BLWo6V&XheuyNW>|g1uQ*pgDSHR@u=VvglJNd=wUNznZsY_J>!3t1)F16Xh+irzY-3IgBcuJpb?xXLx_p6t<^;dJ-!0Ka839gU!h$CEwQ9)gqdye30M&bkB@nvBEjmofumod?H~ueC6pL$om*wps7-VH;gTts6S-g6ua}yunOQE*!<l`4biKN4X^Ols8otsJCnkP*gt&pvS6N>MFC!+odPuW|mov#~5G4fMW5N|D2zNLy{VVab8QDJ}2j-h=@BDuqc5!1_VLFqsOt5~Psz5=P5q2h!L;J(cqS@6685VdD<16EGcllTszL1_B8O()F~dx-xaC(z+oLZMZ-e$01vPEK4ch^+N)qQr+#!f?uwJE#yOO*amsh>9+EV!gIa?)cvuO@Iz!mI6VTz4R>RC)xtN7+Nt`)?~+qL_biQvC$`o<osJ&y3iMX1k{kEetVXh2<H+*fV*3H7OAz~-A`b6iM8Ha_e0Nf6x;()tQ9kmgdeg`Yre3RF{wovs(x_rQfcT~2`JGAp-*lU>I^y8=xTzBQz0)()2@@RoU+QkB@UO5Y>U4!?M#XwHhtjVuWD?HGo~E$gk0y=bH3p>|2k^bwV-C}x*fy|f&Fv&cw{;s1wY6lCztF!uG^8e_BhPJ@WuVhm1G<-nt$|2vI<VxtIE9=6s+wL5~I04RCm-Ibz@<@TehIoeA|BsZr0?PS9<hEs4HChsf0Hl@f5L=J_BeQAocL=+ms5;ks|Y<ZN0_b#r!t9GuR1kF1EEl#;x@O9Kbj5@iz`;6gZ>>?6DuLz1h^pBMK<1qij^fR$I@ANj=cz2yZ`RvvPw*X%U%#9X<(vH&cUoYvea>oIO`}L3|dz42A^6bXT_BfT8BRTD=B;vhgDerXB`5(#D&!Wdfe%Vr3bh{ghvXC2cXQYtEIDIQN?&^bOuwLQ)7vUJ`}NzR4u1NlcpE(f}b8`+|n4Zs9RtUu>t3)0;naUNkAO+>wUbT4=R9s<KQBITu{YI~Jp?JI@2AFQpq_129En*+b;yl}GjgJT1{^SZ;A3!w&p#7U#Cj)bAs>NdevR!D&CZwX=xL{Qn3ixl$mLh}Xbz`D89v>6w`s-(DD<7AzW!*@--ljVtKxR1k6D@_V)WHTG&#B*}IGeMte0?<USQhfHdEF-vjiK?y8+OPXQ?hH%O!yIa6NV&_-eIZvnr-a+dBE02BA15-FGth6VflmaJ!()S5H$i&>J+7wEa=K`T7OQ4NI-4y5ChFkHYi=MB>C%^e*{_*HWe>M0Kevc%cbbS_m5dA0|V50@&YmtvUHN|8(X9<JO!ZfYYdZJcU>m4035L*;nbBAxMGR4s{)dHMgAiJKn#(ly%FvU0lC=%&cY0(~GU#?P>-s}?TU{Lr!sV5`7Wjt}I^aKr4Asvgx_RC$pVf~CD)P%TYA3%SU#wXLDehpH``u7Klpp+<vrG;(P{uxN!XMg+SsI!zc^ao`=4}t|lHf|#b#x2t{BE!ntXM*Z`T4SE*`hckwoRO-EUP(bvVtyFjKTf595rdl6775pDLWO<bDqg$HG~uLC6vX{XduoBnUFh)Q#<EtSMlXmr>5^ppqd1X|+O~Xi8hM90sTBx%hf=6qjvBCfN1(p!Y@HTJGgvW@{(6k7O%LQC_;>xST}Ac@Yx>m$f$RuHL8_L?YZ8iQnRDchbVu|nivy&E-}O^TflTjvh`2JGf8zGLW~`M}F@trW#3?M0{^1H#W+65;Vs!Kf$AuP1U0vy3Uum;HHj$pUd$R+5(Sf2BZe1lsA^7AfrG)q1d%o5*cuoa8fGd+25Nj-G=|V<Z(nIv~B?uFVP7H)2%x@(Hu3?ftN6=r&kW0a~WyZcNTX4qUdhvhMCpoHU&Hqx<E+06snz(ExboN*G%q#*t;BQGWgKtDT0?R<Z6c{NUUISH4K@)KvNdZbLyoNeyC6S+Tfg4rMB5pRYv#hKcw~!|RBd$&E+kH?uVN&_YR~KR4(VknQ3e4$Ls|)=mYJ-G!5QKGNv<-fM-f5g{2EsPBtv0Es7N;h;)>y15w!E6OWO3YMoJpO|Dj8#49W$q=PFXZ`Mml#$?{VGV&fV+Ai&liVp}g!a^^|t^3`2$$bFnj0`0j*F#yPe&n-oL8!QL-VHs?<~mR9YFR<M_!0;)l4e_QFw2zw`l+Fs=Iz=UTeIWjf->AiR`a)})|vG5q7Bb~s$Yv@VYq-;{}6{wJ=x!|aB9W<L%0}eRAyB)Luv|W~TBd!1jVjXcA;E^z|;SfB1%{OY8PFd%eqbR2Vs@9Vi0+{a5m6epq=-KCEvr7lHlS+v=2&F`=D0VGmS;3)DC6m(RA9@ID8o0Ij(z1l7qfp>Tcj&`0jFdt-1T?{Zqk*^{DKwXy%HlfCl*EH$Z6|o*@CdTg=HxpzyPf9*C)B+__ElU{ChksKwfGQDb)@=8U5BFMSrTC!3(ZdznSc<zz|kqt8s$X}qzm1AoA112v|+|Rnw2CPg^p8_;`L<|PpL7A=PEiOUHUHR^}kEf2Za7?qHF~)#!tNYjaBEq$xz~*g8_bYteiH$b%VOh&}|~0G8Jd&XX`TtZbieYr<n~#Z5elPC|(pA)vMnHRabIcz5LOjMI^MRIN#QydXFRPDe`W-Jodv8IQiVMq&8c|GpGw5L4>-%kJa|&2X)=o!zn{lG$>d4Rx%BkP?`ljc^RPUhgCOfc%5AQ=Y0`l_a8<|$@%O4Q@*3Db}c8!Mna3-Ok)6@An#9lzzorQJV~=kMf|31_Gr!>kOm6I;;_L11%$olwlsD|R&;r0qLD4|{|H^HqCkU9s;%~No*r4xqcL)`(fwKy%ulCLiW1t!PXwsVTVwW6h}3<3LLA_ZIv6QP@69{OL`?UA*)}zlaa4O@l=9VF2|M<=!cNGXk^|Q6phCi--I8&1{Qz!RWr`E^KgW^@leOCX#N6|B!J(i`!$wz5nd8cty!(I|5y@r&a`$PVtw=8bq6<JN3+%puUx}0kubTpBg>#F;)E$KTIX4oFHw_89&?f5MN=)+AD0X6Apv8edD-da?C&zt7CZfrZBFrH34@fB7(*Ub5Kr<z2$cB6wA!$C9g81uRH9t!16~gT9*gM9KZx)jHhjzY#4=2b19wTTubfUDU%X-^Ecmj(Qf;PtM57M<!?gtx5Uie^f&m`D87)luytSV<X*6|68h6|qq%zako7kb1ZYq|QR1jUtZSDglZy!c~oOUE6y`12Xyz{^Tn!b7aAhesskd;?b9rkes%mSfyi6@(PPw9;%MQrS*}S6{%s!{#(V85~;z@gu4Ec`-abHSt`+>w*!_ba2+w6k_~S>T#{F*3-$8;IvX35>9Amh$0-seyY#W;t$qcnH%6UGdB$A+xP5X>m;4C345)-Omw>%UMR);4o~*ZKTZXFq>1k4ONR*^^ppbU(Q&1sq$g>&{)UHq74)$FSVyRQZ`ee?b{nfHz)ibm7<z6lQBPZHmMQVJu%NO1i(QF;U7JynAw@NMbL#Q5uy=4m5o^%1LQCHoB*c7KpLmVtcKX&ZW>MGUn(Enpq3aon{8i(^e}Vdxq;a{FFQjBBC{|_3TqhxGX$7K!vb|-EeaZ`@-N`r;38%q0La9alE0bHS;7<v|V|MeRyaTKRUYRf@-fJwB-<E*mU#HaN>#I{la={ZbWKG%NseN2fh2O)K0?+xiTC`9J<n`aVLTIl%N}StME>jO2DcMK2J_bLhW()9C0Wo8kn)=(?7C@nM_n`Q|zHZpE&grZOY@AD6#8MKHfMo_?(DuTfL$w-5X*H0Irzm@#!k(=y#6qh;#;Dd^Z>Rvla3(Rc+f~|`QYzdELHeZw<YsIgKA^k|lijO*Au6jch$K}GL^tMIp#xA+rcG931z#@?WneNRZMm=9GvvK$mj|rF(L24YbjbszajAaX(E9sf=9TD>J^KwDiC0&g)l&dOmI2m4{9}XiS2Gx5$+;hoMAh&$|474YwLhl;V{z8+r_ZVjCpADAWj%ft?PeFN4$He=Oa`hcL9Q>_e^s*<K)-Z2akC;x6Mi0<6ycu_5P^`@K`I7|dS09rj?o-sR)k*<NKK)hRS)GIy98}HzQjf-@uN=N&+0VXYGEkA8zB0X<d!>A1}#2*OA1P3>W<ry#g|C3#Y0S>NX6x{KdrAoHD;@Sk6gAWqgkTmIM7M<>6TgP3y`ZJwW4^N6%uF0?^s*1zCK<fcd+-b04rCZ!LFweRP^`%n~~zBT?d?Xq?7T59A;_nE9*n?3<JWcMf(;rvmE_%oBdH0v#y#f|HEbe67FHQU*|nN;g4FLbnql7%es}>e~}t_b=?Gg){w<UWL0(__N4rSt15%NmwR`_ws%G)iGntY$l5llwG`d7rP{T#2j}$u-lD3NaYAT+Te~fd36J8Xi+bR#4O{lGdIz{%L807lZEIkKF)*Z%+d@~6Oyjce+;d&&f<R*Y%dJqjWxZ*ktUuIwL^WGj1_yq?LI<vwlx|^#P?&lSw2|yIpvJN?R|V}xr22l|FdG+Hg+Tv{pqf6Do+70wh!tnxj%Lo==r^2o&-~e3@EcVUAU5!Jmc|_q`%m>(VtJwXa&K*CsS5L=;Pmm=4vr|eZ^q-prFjs@`7C08*$)fJJ9na?zH6U0oZ~)_9G5|uQ%Q!m&765v{r2%&wEj<*k(VJgkr#UcXd>X7BxU7LXx{7Xyo0`j%o3>SBv&CVa3^ZM%3TMX4c-TJHXJ;+Y{;kOIopcs>Cw`+0KT$}%&aC0&kK{JRi95{PV=OZS($|qw4?Ode*%hkXV6v+azM}$<Gz<M+;{m7u=z|{-RKO_1j!vKrkGXcfh}Jy0x;in%ct%kzs6FY`V*1TGCvtB4zb_hlUCj;GvmwUuMc9>HA1jP7J6h>5H#5tI^FXHLb(hdQiZ9Cv`#^2P{i7U$`d#VDL#A{la_JPYDkpRQvhh-<TKT@u&B(t78lC=yY~PEj9?QS`NR}@Ok=+G5%_DDE{$8i%pW4XGo-F70tBFUv{H6+CW}N8_a)YuMJGUdG_K${`Bvy%Lp5XQ&V*ZooLW70(6_-?I~~r9z^M<Pq(Fa2__hY4AJxn)(8O#pm<2krX2mQStQE$05DR>v2*y{AT*Fh({HZX?0p6niUmWL|VgXNc{jbyrxYu7&%Qe*GO*R+S??FbG)Vf(Vuq4>ItRzoIIGtZ!tRc3h!T=EOa_i{pho4K=ZKG-0U%2Kq6#PiXuyWPR*@o)%O*RDU1Ze_$q`cmKr|Z*?kAM6{IW-p0NXy>jJttOp{H@0yeRbe<huZsps6&R~6uBdaGz%ffq2Vs|Z1sRtCy;0=&|)upU+@#kKx-=j1jiEy^-EX<zOW7iVuhgnRJKTXF3Fzk^o6uU6=maE8CP;RN>Kh8d-&hV$R?aD&Yc+81l+pZK+o=VMzNA-)1nDh^}w?lqSk!vv12`2u6<k~^r-(MZ$uQjRQl#usb;X!X_|R%+5Q}?e;OnqyY6xKRcMiGZtN3q@mN8>z|Kt>V~P%A@`KGLFXMN6(G-5`;_mJj_<XOz8;Y=VXeaYvWUa^>6_KXjESZYc!x81P`Hk(qTN9dq@Fylgc}8dpW1>`uwvokFX}eG^IdF(=)G|CJ{6|EQCS|z$>KK&|EKkb9NyIvJJea8$qAJiHQSK@Tw`-l`EE$`+ix8A~Oo2W|r2m>ftBjg(b=b`-9XXKI_+ihNI1uox#7cj=Jmbb`O*Fl8&eU}UDZL3G>!TAviBX!<D07UqC7b@vi_Xvse8UYgT%2JdT%`U*fx46CyyI;R9A(!xsLGDI0s7-}7%}UEEs$m<%Yd?<dw<&aQ1pLNI{wR?`v}YfzfRv0H!42F=v9bcsF+B5A~Hy8d!ZWYIS${1hhCFgn_1Uf6h7Lf)7Wg(0`8`4)ISj7#^qyXKnA%e%?R|bjN%>$1}KUNw<%`mneq)g4COx*s9`Fn4!nCME{wrR4~Ig1(yDO!n`e>j93J#1<;kknkvRTal>GN&4jK92N{#=J+}R+O6;WBN0I<Co&SH$QaWLiq=Ovo<kQb6%n~G~7zZNPN3y0-cq2GzOUW8S*+GCj81XcD^=aYjb={w>lpjvAPeTYSSAv@F!KtQ2*Vg#~>-O?)<S8GBB9f90^)nS{EQ>x;<E;S`lb=)cb@CRr_T{yNY&y_fDXD8=oq`uSuG_)MN0DNR`Z`MRcxAxEmT!xoqPWke+>3~J^RdPU#Q+#N5uOc1<eaD(k%j`lUTj8OabHSir01QwIyW1|pIfq(PrrZd#oE)tLHOeKkSV?4Gks-a_XKvooX2D9s1nqzXGNO$X|2u(HRy<;H_SD^HAci<;0hkK}H{Fh1MMn|pBm+xf@1mN1JaPm(I(hC!pE3;(0>m1yx&O}QI?|vcL!-_!*LbCMwC~ZBx_gM02J2lYK-3Z4IE&mfzuRv5rp$pm<1~VPUmjfYa0Y0A)VFrm<|$}Lke99*zgcNC=y)(PP;3NVwc1)~VKoitjn1m3K8cMi=u0Y035I(4<UhE(14iN7DkyK`Ax&cz3I?r|`<y8n6Z3oTB7(N?Ayg&6&RFGY;kIfqL1i<-6TBx^UTh>0_i=~e-x3SfP)>{+yay(uC1<Qe8`$~;`>B4U*bY3iu3VYn&5usYnEeJ+y8VX??Z63J9+M>ghThMWpdtXH+fO-Zr`jq@4L;)wK=%p3?$~l%5jU~9Fn++oSGO(w$qqor08>1#<s+z9O)B*CejDdk?WSp&tt6m)8tB@ZYt*GUarQG%xp!OKa@ORWmX+AnX!zdGZO>--A-+YFhi<TdRpe(MqAP<x3PVf7oAITlfyO@7TyF$>Q6*%)F96lBIbPp=bNFT(U{I0#l;oilPd~*&#5jMb*55(Rh7MGfz_=NK$hd$nA>&bwQG)#&S^D3Nos%<$2X$Ji&G}IeK-b42hL=*!578WI=5Z7NZ+D1d8VvrgCK)3t6;~=>V$LsIZC+gK#46$*$S*-*aa(Ai=(Qq6j{NIV5J$fq43|J8rzfY?-G|LviFFR6gy}%Oyw)pZ86hjqJW)ep{D$BWLZN^#p9<4ZJVpVSB>450i6ESrfP~QsgFZ}X@SrK&#=s!aVo|Od88-qdCDMkr`YFj;-n&l^*HIo#&Ek4J)9>U69{mOE#e?rRh3^EYK~R9>2`B-Bg&{%$hH=AA{k^)=Jm4?#<UN>3{gp$;9$9c{ul-fPCC0@mkBMs}GG|&r=keFmFM2}$t1sXpV2iHMt&9_!<A^d^D%1YEQJ%R`CuEi<PJ#f|7=UQ0=P0eW1l*NRz4ug!(X&?RMRRpM0fl6=Y5>!<$()$6D<JNePhLs0PV>Kll1BVU(g?*?uxsNC!aDp`<=cz0LJ8V)_j5h=X|zuXi-|la?rymLR05nB+ET3PpZhrj$0a!+X>PQrB%h?AClxy@2nhcc&Ue}}mQ1+Ov*wdYN&Y49Je|Af9=b)P)Ep5<-RS8*(y}Nq6t|iY(uZ+uu*^?dmAVut_2^XJ?FyM0Ju9z<HvBdhR;wq8o70M5E~f{|$%I)jn1u1dL2H_Q>}93!<B<NCKVP!G($f{bOHx7RPWx5%x&#C*4o?p-(A~$E1reynxyMy7*vD%f5u68+T5dJ@Ey<1#hq({;o7%3K2RE#fUc1tRgg>uo+0#Esl@k?`&NQzqbZh?vpg0~i(B9yI)w|>GG^Bc{|8q72PuLufY96EkVUWBir2x%MBoF^y?p9vf#HJhwP;ogH`3S7Aqk}rRc%aUGLkPnKCedx+7YX<24+!hGy`_sY#81$5{eV$7ke?l`0po7IO-=Gnkh3-9qZa_&_#)#~aeBP-l-gRx%194IiNm<7tzCbwID&H&>lcmv<AZi6G26(rT#5{mRTJH>BmWM-+2nCEc{`>a>8>8b&19;gaQ;L5J6d^n0~c$0D+-^--TEVUeI5W~wOU+FW{FEqEAjf#Ji7UD_1arjH!NF_&6?32@Dq61%v0jOV`6K$FEHQK<%IYz@n4Mc2kUK}czCN)kaaZ9UALZF=oz8&GrWl5q7C-%)O(%SxeYPj$hF<E7M-7^F!lg~Ce*1)mp?OFw+yW`D&RG7axoWNX{r4Z9@yD@PFck_-LnJ>5EyPa&@GqX5XJRQPt8<r(LXisbs!9yek_X^&qSAW5huQDTsamp@o3F8mA?wR=GHiG${>&YTnYTn6e&DH8G++UAs(hG(MT2=6aP9GHw9&3xkzDl(Gw|VeZT?)P$pnh8#&`yzO%eUbQ-O9E*`o%<2Fb!>#uwR{))8cek>$j^+i+>l+wu`2qZzMgvr_lBy${nK=mwLV#`b=8dA=Cb$kycc+PBqNLd8+`<^jFFKs6A2PdEr(4hIQ)VNXu<6j4?7|IJ&GLRIsAhkgVOmO}mUp(!YKT3AZFKFtfe;x*klUiVAT4$X0IfkT;HI*fDVbGhAZ-pivfy`1|_;yk5YD%3}+!B6QfkL}PGcejA0`nx4z&nh#g0plrqLA>z*Ce;Ce>RC>|CTzy6U1fjBBeR+Bpa-mdNhUYQjJbgNP}uIcIkmnrG8CpA02>bCah8QRpkQ4d}z?k5+TSCnaMN#9Z*0Rk(jKvJCCj#TG;7%HpKKB@`3g(FS0bjhn0|;#rqG_A+4Gg;yf^)kMTxOlw*&IcfLE_E9-~Piz)w$-98FoMx_He@=FpX46rmC_IZw>im5G@>ik9QMqu{LWF{z2hmE|tz{GwmOyk>SAz_#&m&om~4Kv!_!<g#sskk+!y;^(^@JuxxN#QL=VG<pwIRakt-RADNN`a!M4C$z1!A%?P_TuAeqIy(Krrf<}1Iqg-%vms>p~jw2At?S%66xE3!`lAc+ugklkqaWDeO|^vd^NnKuM-YOUpfv(0I34_)a0pG^126d<ZP&@UNp8{eTFik_)`CKz*|WP0(jri)C{g-n1rBTaxcJYULuX3D}<JY5nu@_b>(AXCi9`hv!;F_lfbc>8Q_)6(-1bOoU*-tq;h+*kqJ<Us($3|o9f~2MXMA?F%vP^;`#K6VQ3l!+7CAr1{Fz#u|#lAb1joCfi=ey!;aaX%%pZ>=q6y1Z|4Ltio_-9DhNR73d@n2rYrYgl`==;X}1B?ne=j_56CbN-2x&N+it-2I$OEBbU{?u7nz_s#G2lgnsFdV=AHcpCd5PaitB!m`3VQ>*UBK$XP8>C>jX}=?l@kest+uM3Zd>3suP;lPA%`ONx$&+duBnF4ONd7mR(SXh;@|jVKR|t1Mnxiosco`?dL{jMh2iEkH-Q*8wY~|hLP;{mqR!e=FCh%LRLl*zo39StI)ZN(NVmGlOW8;lcWO$v2TZ-&ZW-Lw{a#nHt!ucdYfexktLlbYZxvNq=e$jRW(s(Z=@j1*iXLugf@e&1>Oh&_Grx3I}U1CE(sG`XaS$Sezs)U3mh==m_8?gQ7pq5o9H2W`yeE<m0T6Lc|`m0q~vG3>m^JF6BVzN?Y68A_@{=W>NQpscfK<wPx7gIQF#}4K{iPIjBt#|KZ3>_^BJ|U&LdIM_jNWbZ8i*m$`74kOd7r>!K00ASno=S_+bupvS6VbY}H-hYbwp{*QixAfc-IM)v$Mk_#rVo7ZTZ>jzVVFNpB4#eU}ug%!O;sj%R-7ci%5Jo^zqfQtoWGVI$T0<113BLPPYOSst;*vfUPm-vGPB;jJmaCy8lVQ}f1eQU4<+tQY~x0o5EEU`tZS0mJrmt?5(*aDtrLxhZoK;xCjk2s$v%0mA{o0hT)!8abJ2iamy2---;&iC~}z@1YO?F&^CP%Oak7G(8umh?Dh!1Hz+@`%Li@D&#WKR~bV5jn1T;sQnmUP-HukR<If*myv950eiSAedrBbEwUm)G=mJuh_uq=c1A}%9hz_yTw)7im=}Tt14|`Q5g9d>n2|-jO@f@ua>RD!8NFfh-U$*x5h~%qY%Uxs((YqV^*;SDA)HVnRHRz(4d)@w(6Ni*W@Kp((K@NZnoa=$IJ*d8tS*tx<pS-&Fq&$H<3fatqtXx?B-DL5Apilbb(r#A>rLf`m_V6|UFgguq{G7K`sftR10eV}c;=jOXj?%QVKc#@5eg6>5)lbfp#>sy_@`4}l~9rbQ4XQ#c*0DmrR90~gbW{fT)1gi1W`~yP-DfJu87vi{fF{QqTs?bXhdp^MyJBz1p@&Fn1<(BDEDDQ!t#Xn#CP_WxY<MSh#f<v5TSI(gfBBZ5+(rx7)bm<1eV~&fJSh-c-<f!b$*rB5P89hMX<D$ug<w&K^$TRl#sPR3A&!gM=D{$cBOgL?`DGEpl6aGj7DhW*9r57>?3`w<Ef62{uV-xY2Gh1CXVC~K~XRqRK*q~R<r>g>Ap+)mlBfBq{JZ74e_Im;0Z4$s<7j@3*w9kQRt77eRq;G*%K5;-5XyW3jZ4~RLpE1%7rwDxYv@438N<4Qn;sIOd>LqSLpOEL<xu!hN7H@GQ&A!Z^d>{=;4#|BfO|;{z^hfO9x}tPJ{SFVrCJEPq9!T7d)Pl8A*@-h1X#>WyPWhW?Q)kJ&=%H;zF}wEHS=L2(dvb&f-2N7ST99{(Xd)gv!D>Gp5H^m_{?uS#e~R%jLX`x!8PL_i~Y`Vv`6G91O?&uzIFK4}*31sVvm|Kjg@AbzzPtD)Db7=r9KU<2tekk8FgHZZM-BpM$(j{HQ|TaUB*40EjQ%>e3>(YN!=L%kg`JK*}@gW<L91k)Th?F~tpwSiy(vgqWtm08Ft7;so9!n*=XmAzl!HpkUP=s=3Z2Otkv$>osJFJM6Z<xga!D%ts>ni~r0JtB4oogs5B!9IO)-nqFF%5Y8kl5~pK_Io-)uqK#hKn8xHVicG`+h#{+xu_~OID79203L@1F@@&96gv&~xgVAtsVkbH)vY7sld6Z$_D+Lb)dcwF*5K~a?cMsRlvin+RjKjH7yGSy2+e;!el>)JM2!?5xh{_9%wZXzrRQ=829CabzA|gCj85YH8k^V3bMn;zJWQ0NsOD-GAOtng5or(m}r=WR<N`u281|kHJNuGs2f)1I+F3-F}5}hq#W+8T=M08B(OfQwIhm{E{#F>0gh1}Y&;bWrzh6r<aGNSmj$a?0|uO(AGKEW~(dTA1q=yJFnypATsgfPTGP5vr4BFT-I9TJl;(@37tR6_^}lUYd6K||BAg4E-NxOI2Y&IvR3-uzQgbH>c~h&eT#&<4dsxMPv|Sfs!7+K#RXjEg8{THG_OftR~XOXL-+oWJW-K@#kjBr;R=c8}>1qMMMJikrbg$>DESB$cSl6sgf`Y_eIC3O88eE#*=lqCCkEd;Z|v{h{J~Pl}m2D#K7{XxAWSdM;B!BvW>=%VTCA!egY!lL;-N#&(3qJ)U;n@MSZkN>D~{K|2sr#+ID2U4-q|@n_RtmCFkm%41~7jHiUi;RVt$B>`tY17pg)F+q7I?aDm4Y`z<culC%S(`z`qQDQ+t5reWJA`Nph*qn(aEy`&{lORLX-}c6Io~gS!Cc+{6pP-cIGCx5M6hvStO$n<#kY_|Cgcj8TpNfZd&_9>#=?u?^hW{?eYgk*5J~{<W#074GBNBmBOeZoCJZn6g6-I*{VSQZ7cnKv%v1?2eQ8}P2;*jw~%=@sTepnM^VhCx(T%3l{DkBmzM(_+2Z;Tx2{O=<v#teh?^~uU8NX<(gGVxdzzvdApiag^_#XyOSSSHxnR3gYs(+X`Y>{59bWb6<5AfEMq%#l*0e`Swr)C^>1+r|(jEpmF*x5{wnad_;<u$u7x!=|ra+Fn!zKEf6D3)B<_Y_D~Cg-5+yx?k#;APQ<Zrd+*eE)voQMkr(&+Tq8XUkQ^%@Td;QlHs5T`d47zH&DV&2=7WcBJn!rl@KHenq>%w;u-2RKR>_yRrPMcX{m+JR3WZHVh!0wLa|dU=c4?Ca7fDXXy`#0X3EMyWSo#c${Z+RcvUVIQYK8I6^2I~4w^;uu|XWJYvDSGBGeR%cR{W(?^)vrY}v6oiO!6M_J63TNX)c4)d$Hel)@f=Wa_t-m}x7RE;C8Xh)smvNNPvfgC}b!UiBnA3>rKM60s3eGS<N(@pUv43sGSh8_ZB9oYUn3jYX(rO)U)E0kgCT08kVr1|!2r(ZmYS9t7bB6`q*~jmD+Wa2PPf@eo8YU}hXp003YBfB?)5^)hG*k3}DHpD)6DeljY>cPTAz9blQRi^URp&hG7#_w&r~h-84R0im{>)CSr~x{c_#@b=V%9N3;U3QDp0E|vWm23Sx+MOjYw8^v}?W7Zy80OQgYL8jKT4V_`K;fLeqay$Xh@bZIyC>)|ymF1e!d?IQadn|kz($ZH&sfPb0o&ebJ(~#)}=|F)-%$VwxFG}&JYBf?k#s8(XcaW%<U{`<Wf|0psDd?dPOT=FEbMLrPOg}lWzH=V^2GO7N`(?v}8Edn9Ujc+9!~CM7Qo%?%TV#z;X60=-!LSwXa|sXx&(Nt)aGY%SFDsoWjp%hOyqVE$y*z@g38++RyNsa1+-t&Hno!LkGZY}3J>30Rv0WqEF=iF%ApWKaR&w;nT~70bpztuvVW%$0NiEK@QH}f$@RR1enB^r1LJmGR$#!=Qc7yRh_Zt<s?0HC>$$h#n-%p<Z!byZ_SxUg4EWR`wLF{NJxSl!TW{>7pNO}^G=DmyKtu@M+`u$iEx-$M$Rp5Bf?e*ZTY?tAXkr9fLJoiYd-1&&f=2xbiQGxhuqx$amhN;0A(=Makyg-Qmtohqjx~e-NAJo225~o(=qlGCaT+Hjv36j%UR$0Z9TbOTGww|nvXO@4u-LP&y`Ed=q2GT`!Je83@-{Y+i!I3xD!gN1zOcE$7Os=V8s`(5)`8-1pRT#`zLBus8ekK^!Lp9d$5<`u~-hl$!@wpFNkpApa^nD0T(#GoilNz;K>_#KGkUsfAyU=hCoWl^wcr{C?jVBS@A8XBqxfg}B;Hm}-O6|xGcbTw0i92Xk58I*Ut@tF;KL6>Cj!NJ{JIpgl02ze!i?jwxU>mX1#3Nvas9Rv@gabLzRP|XaX-kQ&50)a7iH-D`<fW8cjYn+EBD`6pcqtj^OR@8Fc%^5th_k=vybcw*L0!M9HE7_`ohh1b^~1%+TtTG$mKvZN6j7Z-fml=mf(grM`n+2T`%q)>n;`fp_FH#`odY<fDlaaHJfb&;0>K{KfxyBj=*JP0MI_(oROALWSuqO>XU3?BJhQJ(s=2}9tA_&-&j9*7s$(oP%#f<(%sqG!I2W8cB8hfzq=B3k0EL&a^cjM0sE#K*Oq?DJmIXh+0Cg!#j#J3X)EIoBXjVt17!29j9L5QX@b?}A1Zin3)c@HMK=w?LSy@MyEU0EU#irn87f6~w+G0wMiG4_+jS@xe42@tPk2?<KC1Y&=c`l<&wXq8ZH=~FD$c3^uxhz@G4`!>(ay0KlWjZ#-9ru#7q)Os(tI;0=OUjc$r8$i|fTT3tUMwFxkjFq{(@GOB=eWwE1fFv%`aH>4Vvt7&oFpa{w4Eqk5s;bJ_+wqg%L%=tNrtr@P6=fP*YZ}JaXvXKBdV%(CoLXNif=b62^{_;K-z8Rt}wcVvVtvcl|lMf_5W_y)x3F+S%DP+FMh@IU*4K{Cc8($#77hg=8O&u*op?siKIY&?62b<a$*~qW1$g^y1{RspA^{0Kv|qXh4mx(LXeLeu|`;%!`cS;0MreF|Gmpa9!M}s77+A*T>oirH1TOGr}z)7ptq$aEy>dN{($+M<;*@JQ5d_>faUKzBtknG$e^%D90PoC4^dG=<6oc#u~^#sL$bPG2AeVTSRtHYYGgY`ZvMd{0|dJ8QhcH2Xnes3MQsEXAs-S1JsgnShc(Ivir0z&>aifJg6P<WeDPKd14kM{1nQx~@_Y5F@U7&u(nLEx#<~?j!#xsbe$fQFR)cAex^PDUZr;Fx%6u!(#5reEQwgGd&;5KB!z!%@&n3GLw5rJ13X1*fz!Il*p=?MmyFX!#U;dE(p;c?ihFX1xIJIfYPqgWw&5M3O1B6mvXYZr=FOAKGL=IXbly}6XxSz>$5%|>)qakZvPfrwzD<Rx00;ENs-5SJklY7{hqvly<$}lRu$zGuns5M-Fs-5NNGg~uYu}ZUrR=(;}ftILw2|AE=KPIup|5ao%fZwJ|0qgo#QN`<g*v`B~>uzsx@E*`{)Q7Xy)^y&I(DN<?Nl+ngwCAbkln|7t6fjj#KOF~3a|aL|5ygd!`kGZIb6fF}=Gq^Cf~|xisTH(USL_7M+6B|~wJGOa^1fbSM;cjwRX-F4XGt;F#I*q>3qnH^hqaHbyOdEn9^SD`T@)MuPy3_+q&5?Q-X}dI^X^^5yUT4p??LbU)zfPPZ@3-DBOn+kNR>1Z^}gip4^S@ms)jRqg^wWUt>_9sfI+5tRwcgE6$&wGg{LYC`Hn&yGNA&C>B06m$M~oshHR0l)`G`c6094f28`1w4R%<&2m-K;{g1Ao(SBRTP>-eUeXa(%fU|L6B=I!Z!|B+!)sX!l&up+rmGzSwt$Wf6^BF+O9j$GvyA|xIW^<)FCx34FBG43!h<g0!C%pb<s0h-CH&n2%M+gKpCWkqerCZL$>#<pY%nZs_Q;bt?QTO1-XX%nk6?9b*gv9S<HOi49P_@0`+r9Y*pb-mWg==Mt7z1WT)60X|XYBN-U+>yb=e@^lVN%soPbtEFK3W6v4E8-o8M`#K`J)D4prf~2z1FME9T5wDC1Q@*XEc{zqtyk9=0L!W)-sHJ8rMPog(G^$o21O~Fb(jaGglD?a$i@ay2orqE(Mjo;aVM!RKn=4rEN4d;anwaV}uxHeGTrr0sd2I_Y%6lGdCsHb0bM6kLj8&?EmuRvsxQ1!P=Z=I$@QhXmwN<DOK~+4|iicUp@52)DE{iK$6$C5ey`LQn_i^!^EniL(B*GETl*-0$4zn4mof+C?fyWNRdwYLbhUhbl5*d-s*xEj0&UI3<pi4_|-E;{A8+~{>6)vg`lR%m`f0qce!`K)66Z{fhB7*Xos3hLdgQC)gF3T)DD&~cS^EM2%9D8SLMLR2z#*F|CG2Mi<$Z}jtI0khO!92M+H*(`jR=3NpF1|G~Syz09Kw5|8a5f`J383M@Sq9Ccr1t9FJE|t=~(6uz>mX!?M*Hp#nlw`|lLB&%i0LLFN>npjlx4z3{OkBp|Dh>7^y22dgDiX<NR(sMC0jX}yn7_{j@n#-@a>rd1m6ml&FC7TTb1nCtu4OlvDz#^w~(rpkj0s@su4Aa%D_Unq}@$Es{_WKtoCg9$a>(`(hs4%(^qdZW}9Vv^0f1q<)nF)hP7x&?Bw_>%u3MV5xb^C?TKodjE2=%}wFy|OcPD>Z6DEi12O!Mf*oruJf(W_L3^o<yM*VZju&*sM^g9{F>~S?K3sZ~<87WHIY*(L4E)ayX30A}ps-0WBjaQ$dFKQqKx`Y6gA}rLorl&iZ1%s2?~x6Cd{PDcDWv?G3-a%EqlA6ExNL>pkVKl!2MB^~f~}Q|BsE?q3|+5-fw68cieO&f@EW#A0`Pac2#zB2V<-69~Lb<;iIyLHu2y-eZeV6E@#M3BTx32?nLSH-i<u#e$`Hw1}7sp_U#{D5kop5TdA_;<bA4gOvL4oV%ZS0YHX1D3q5ke)4364rG9oz_OZ|D+^Krtg$#qihmE8o!9OPHi4mDfPA_ZA`~fhb1N&_h_>i_oH=&W4WYt4%S&q+5cvPxTe5lr))9C?cXi@dcwm*g)eu_m^dFsLji0ROHMD{Lu6@n3q5?iR-oT>T#q#?S?p>@1B1XH*f-qF(Irdx{vHGwwbEV+=s6oKHsOMFMdy7{!5P?{;o}YN2C2)D2ULdh=6aYB|oOVkr34}VjC<UaNpB0~ZKkzYy>w;b`6w%^vzm8-cmSKy!-l!-^1!5=R!v%n^JjbaK;30TxpYu8p*EjXb1yo<bt2DImJ@)ny;hXj?S{4hkRSCI>2v$d2p!7L=AReO>nj)=+cDh#&?{&>Qe4YE`I+1{l*7D)L+F$?c!2)bg@x8MREI{R^*!KT-2H_T>2s4(-d!P&7AuArHHmeN?T#7WF^=l9iPPe~SRmE8xr0)eu<$T!-q(OHVx4(hxOr_ct)u$et<s7$IFR{(7)zL*;+{V82Ee>2|&h=e%2g}xf62N16>{g$s$UfMDzo3X3s|5?*->Jisr;oof?{u<&jJ<+@rGpyoFTY-V5^$N}fCdo27yn@Qqbnj@36{Fi-{SzIxp{XAPsmNdp(MEOTmb3C6+u|=`#AnyaveJ~!B@-rOp+y+x^M(jSc{#q1*WmgP+v|E81M?o5@$#o2Kw1*R_FUj=&AiowL7K=dme`HNyY-%SsylO=HjOfJagSc@4O+>l{8=RGcD2-o{3?{^v%Ya4_M+c?1hwsP>2c&Jg*Vr4{sckwic!g_c}$P<NXFif;FiP(ZFX###jq_U8@-db%SJ`2-%`IIcYpFAyg#qq4VyN^}B*tuX8hO^@scCpZh{lbCLlZf^32UX_rJd)vFfXpFG)Fp$_AhqaVV-XqgM_UMd~fZC0*Q!{0N;+R4z^&%vaf<iQiU_VOs1fb)gIg#60)qVV)k+T9dlwTOzZh3C*}n6%IWCo5hJp4}|9o;eV!T7)MT%vV&m7^N|Jf0Sp~8+}Ymv6L?%TfHUQ&d?`S%%3|z$|U;TVyh9`Z7T3rG!CF4(5NI`g9{GHK2A+=OsJd~BAwC6$#}%65=YHNjMVl^lZpx`rV#SlIkERpQy12Awnu{m;#C9C?{K7aaQ1CzY=py;`NRVnvX&QQQXFUbpK~XwN(%irC>T!`z*Q+oMZz|2+78e|+C&wKP_Fl;G#`d7Iysta&V(o?qk7ton5Ku?Df2}?+jN%rCAq;RWlU6aU#VI|B^C8f-FjpCb!fo@uHJbR_C>dNI39KlTF-Z<)bqjPBeb;COm{z==iuM(CYcuNRx7$nJf1!FU0!K$4;Xu>1QVlY6y6)_#*m(LkY4IQ>F5v}rOt<=gjN_zmkM}WkQ0PPM~ru=78dnnd>{(jX~MkdKaC9!!NboSa9}I}V5?luaj~K3UDW%(ddNDA7F}RgQTu-?7knvQ6`--9C64Or*yV|qmo;PRNlwUsMsyxKeyB{zEOGM%a{TSF9G^itycGf32$+Cers`*kQcjGJFKPl?@!-m6evLmB9V26TSlrpJp(~bVGM}OTJ;15mnxe+08{h<KIUS?SgY(e}KBIEv`xBL~a;azZ?R$>IGoZWy+W@~7H@t@S*Y_O2&fddy!0Wx#8MnJYF%zXZxAxk)n{YI+{!108@pwQu7n#V8t>UC<9uSm{S4WH0WA1)3fu@_ZAACSmkH=bqf#Xa1gI~Fgfq%NAh2HwpJhUbF@M~{r0GZ9O8XIfLWpk=}*;$eA(9!&RVTKbXZHZJPYp!VfJHKnM$~=oFv8Tc7c6<1y)>!gzm^rchl>BTxfajrgH{l272k0k*BcqlBn^%<l0OtBd5rYpO?Fh9bu-H&FvQR{f>?mt*TKSOw_Y(0qZ~%IV{4yOMs|<Yd=?ibL5Oo<<b8`4%2(D~NJ-uIgv)ac!i=d&6#pp3cY&29F<f8l#0R44_;FO0Cs{Ci`DpQfefF1&rR>4x4ZHaqkk%l6Ee<eoPK5eYT;<jP&g?1pd4EJLIU^iT-P3ng+O|W*TT;tHEnZ<$uFZ*vP1wQIE=45ni@;5S_&mU<CVD`9SJ+nLBPBFJ>#PmOPGE!NR4>3T0gUsn2%%JAf#5`<{+Sqp7hUy|ediXZV{NMcBYx0dicbbTF`A32Pknn9AwAokR#Wm1-#Zk+u5Vh+(vw;BJrM~lN1WOp?u>CjtE|3oRy^WK~<trZyH8*P|4upu<6B9V{soZ>gndXa@azumE|HaRVzyC1{gYKFve6$J+z)%?bySGIQktiRXAE4zS=fO$mGs%?{|G-(oSP2eZ7NNj<><aG<B*+l5c$U%4|D@^~@L+}H4DyOu$)$1(5JdiRdOreZkj4e1H~w;rrbjvwqxH4~fGYV0&~GW(l1su~ATyHLKFF^EKuK_S6z3#~eU}5Gw?%A&ZhV!|y8%EE{LDH>$S>Ck!Ib77lCe`sCfkbE76}|=>v=5FN{Xez{I8W3LuMhvbXj~gx)+XCQphqPz+B;{5K4Q8eeRUVqps|e0&|K;o`z=~t;8?DyM;l%cc3=hk@gJ$&p_AS&XM8y5?>T+@}@`DWZj5>=h)m^ZrK;cYR8Gh&+0x@5Go(!u%0vFIIbjiM+^AJknh0#lzkH1iv<WPCu5kwJisC?AVX<W6UjgS@SlVsL%C28cNQu8kysl14NHsyR&PiqJ<mb6H;?KY0w1EEFbrA+iW{O}XlRMaGjl4H4}RGJ@JDUI<k%j8x48)XYRe7?GwSom{2vWv`Dn5Er;mjIIdH)gVx8DLdJrt}>ChbEll1qd7MMer3IQ8pNd~l{%uzro{Uy%?BZoc+L8v>dwx+Y0!ZG-C%fbn6E=*@9`0n2QZcRX4DR+}*6e^LLnqNr_<D9uLDOH*RFZ)Bb->R|Al!z+6r_RFfV86{LzV`_qe>AMvs0CX&Bc$0BvHFXq{6YIuw*0+ks{C_+h>q9Du8KMY6loq@x8Pts8gFPX7mwVLy-GkEi9MfSZTB_9e|G{YNGp$yczlfKV~!Gp4kf<NMk@rA{LpVy%1lPvupUa$>!d~*4=$;hm5GFCQWn{3dVqN&v;;l?-R4N3M=r$L(_CAU-AEc{G_vJ(?6mtsRv+gBel5<rOHDpsW^mltfd>7qLlix7aJVVkE*dGd{{#E15gIU5Xk3AxDlqf@{2A3j`lnN1@x2@Y=t<4Rl?=^P3u@HO(hD2t>%8AhANptN1AE8c`Do~GyrYe5{l*Ni^WUMy<6N*(Fn9$iXQ0+?Ahs7EyiEYw4*+)T6z49(#W}ytI)$2yk)15SN3|0n(oeSLF3+9!hcZ8B4ihsjC_C9G`@H4BtgJ16C%T8~T<||on?0F!JcN=8ziyMG?#BT@GI~`}jH|_rMLUeX#X)4xVZ<*yq8R*(b>P9K@FR9gvo7BdlW)hj-cOp<h2B85DN{SuB)3VMgr-+ZucfDuQvjHc^4)K*5Z9wdm(G$EJ`zR!<5Lb{NR0*)l~SN~+P2I%#5}hcLxD0RrI?bq4)uTYkej(n8;0H%q|e$H$vp+n@Thhis1C6pZM#Yx;{G{i^uN(jSQLu{9t9@NbE~?>a>U$vmIJ5>ORd;Iz3d>ZfVO$$f|^pW@CV&bFVK>-yMHTW>p+KdPmWhwe`I`Vk1VB?>=`cg^$5Pyu##<vHI*aZtv6U$>{620(X7T&9%0<1M2y$8$sQnl+|7P5lctYTWq>mgsX<eq!eoSgMel=GE{k8_dFDYrE7TDGI(`}=^yZpXLAAvCx4&v_3sI5MQ?8xe2f2oy9g1+CakNYS7+gxiYKP`_&yl>p-;#$S<kz74co%IV$j^Z_1_&^yl+@vPexjP34CNa3O0&3Cj!7!Z?-dH$rzq9oAQLeF`XcIx4EeA0@Z&GO&4?@e0bnXEG;)6W(El|xI&vbY{E<Gxh_&h#fJsuVfL{u7mnFRB(5^~mLI3gt(gAB@npUvp4m6m2kTxm|jfue0x4^;QZNvzN|B9@i)?g--zSiRQBBbFhe*sgJYd>7+?Pl=QT}2ee-jQW+H2Ef#`JzLS3F=Sug%8s1%Bmf&fALv^^Lw_nH{nw;o`Ml%*)6GIldy7+EYwiOa}g3_``sq)kCIq@)5a7F#-6`D;EGC6ZiLw}v12@}p0apKF1DVlTto%y1)wRo+ctdMPG}CnHwm`3&RkhA6(aU%eG%{@t70&lzOY^uasZI`)CrVtXLAGesX%RDsCAsU$=73_utIShic9VfY$A@bkx??-apxz3dl{*KMDk#c@IwC)FSLO(j)x!4tULV&o(jvmRt1V+sRL$S_p&s{nW>C4AQqjVgwo=0*xpNjYbF9y;plhKz#{&cMJ4c?5>5Zmg$(s+x&5VJi?R)Pq|&#{jC#*m&<7Ct2=!KUiGW{KKyI8A(JuCVBVDm%2Qac;5Y{s_bsDL!&0KFmr8tU5X8rPbBqb@W8;@Fus=2eVcWMk#&fSTyE0-er5vLp$YZgp!AA#Tt@2Z(hzeLb)p{|}m6gDh9%|7?)Rc<<PvtbS@a;UDCPT+4%6mOv}f=fpN5MPn%oV=mDn1&o98oVuHY+>V;K+2tW&aYzf-*o^+B7uD6!ckl7|IxQr|EjW33z>`jdO*R%kSdFOcGYXEkn@s0UL}zN`W-6(4&t7+#VpQSm$L!ZgbZ$}D0%3`E?Hu1XAOm~>YI63-Vul_5)^RR8}B0}HsMh&s{9~VWDdqu3Gyl_I(x5NQZ`(_z)ctqoIr9T|70M-%UV~(C9=VreYwa9@&5th@B!(Tk6SFs;!yqhy9m$<Z6OwdUC9-|N2_X57Dv?JxI89ZX<4zhzqx<i+{JGy&)-Ire9(t9T#TX!gnxd~<CMDj$amA@d>YvsB0pt%LzuvBZgJi7e$Iub3yPRhWZACr+_2D^MDCEW`Zn3>X&L1P4MS5X@D)Pq;+`xtp<>Iyk?rL2@5dTzp_3{qId9(l3qTe#aQ`?dGNdBJ7(m$vQMcLpexlI>+k>OjBq@AsuG;J+;u0NfPps8u3`Go~bkac103_UNm>p<IMz;CHDiv5h+=uqj7<W{zmq<chEa`{v(v5}<e+TQGIE<bIKAj|mRnlABy*J<LoNfqTgXkrYbtb$$0WF7JJM#Q25lr;k+h)9J6IPJ``TXpN7FLUj+d8C2bwKZ42O6CLc4~AdUumW6LCPG*6-P&KKb`&cSsdCJ5ARCwtY4?}f%zLj+bo2mML>U8g3mg$!!6Pe+Gd*SYnW(=phZCLRJurHOcjx~gawS^)R6R#2(}>HiKoNaYMJlI5mdMKvG*wtj2n}n->JEz%GOiRw8H1m;--pkDS8aiIra6=qS(kqIC`KGaqm^1x8d@`*z#y?dt}_vBCakrO7S?mwbR_`h>RK-2A9@gxFf)H_ET<-=yPXt`*OrZ4AE)Ds8#G^Df8fgmWq2)^;U-I?wY9xF058-Rft9&146{I+ONu?gQs^C<2fowTWI-kIkQ|(^6@dVr@*Z+7fu^KzbcF8NrN4o!nxH+>GpJ6=I9i&?2P@<11gU2A&>xIT&17tC9&c=XZcvgpwy*1qT#JLS%)E%4gK#V$95EkCHGg!&iY*zxw6!D+o7RjmK7a!Hv~4yW(wtJHQ0r(NrJ+B^walU*gBS&^I11=!i1l)8`)e148Z~#<%}mVu&k=I0RYgX+I8%@NL1Z63%K%jhF#^m=Ckr2MqApH+*B6r)J?d-#Qj14!TyhNIs!)mwgUXDtor{QYfo`iP`_QgY4O^<PPHBL<8Du#y3SkYj-Bqp{e92ZcUDeS-?*u6*~w0J(P01#27`GVZX7JSms(`<pYkY{0vZ^~sK-9MJ!tqrBS8TuX41hVX(4>})SqkTzxw)KYmBf*6jx1GSmX}9_qHK*nHs;X;eP9LKQ7a2b?=&4+phf9K+<ijE9L)dtQx%AmaqM`$Q&pXb4c*u&`_<s%gbNi`M!RgG~GI@Lb^to&g0Y=<2N&0(xE67npxa!%f`Xr7;3^u@d8G{7%>YNGBaXmW!8<Ad+YmF-8ygEx}i4R?Z*7A!2^KDH|MvYYE#VYdCTonPUJeMiJT@V4mqjHQ`tyaK&sMDJr^oPWs2c9gSst>S(Ud6%~*Bw8LD+{Y@<v@_%2(hGosAqN_kY%Z1tI?$uyWH1MMSOtCH_X#zNtN6#AQNI!l=4^1P>wq33({^KT~sS<#@PqC#SGQ<DnPh$bES9VI-xxqs^VF$4w{utrBBLV}n)XlN+mUIdgJ#7|s8$v~D{fgjnXjDEa#%BD%;@j!!g?a&*1S9Y(kL3QS4|96fXI{s$Z58HO@YtH-hIk&pD4?cv;>%Qv^UxV%*YIFN@+s*m+KKgeb?0@I}-kle=^TUSA57*t{zx7^z$nKmw*w6oco&CAqfA8C}L${Ed)8}@~kM{@Lwzm4Mzx91P*U+`T{@=~Vx=_{sm2E#@>&EZZvGZSs?i}m;x3C+(>sN;woWUFQAdaX)01h-fJn`aCw()}6mJgK~I}$M;qJoVRE+@BT-s~~J^X|>*!p7^sru(|)eI_1>hlypU?4W1kxU{JuNoY*K8&1Y1a+pbIuA0zdBp^luSi@k_0|XV@UGIAeZa1eayu7cw-#y{W*A6wEIiI@rt!+1d_uTsJzUK_t;ai5<pxfui&|ULyuTHt2zyE&S6;%S=ne)4`vTE1t`n7WN*YvKpg#|D;IKb_uKEE@+26_9zZC#l+=Jn^4n;vBm!NMK4zOp*q^xg)S)j8e=5}@;A)@@H2x^-<0sy^p_{U3bj{kj)|@^*Nao4;f5-!=Hz!Ps`KHP|>p1CNJ0yQiv89sXMYL6Q#KuQOrR+|I4?pQcHItqPG1v|$z-wQMD3!Qjk67SRIYn|oht<?>s*^0x69G!4yzb~QS!sdMJLe3;7o?wgxZOLrq}FdQ2UrmiuJ=gG=|FbN)%YD}Zx#weIUu@uGA%<LkFo?OTLjagDqqz0;3n$!kS+&;=%DYeV2%)Zb5Sd;Kw6X|AY)ECti^t|5siUK`#cGqrh@2g8+#1#Bmf8%f5V8LZ#6=TMg8*I1Rurc|Bp55%K>Y9ralLyshr2B0P>do(4yKaBiSaK?S=1jjx_`Gd%{1+Anx^QY>P(TBN2M<gfFo^Kz_(WoC(Kib~A;WVlDsBG-4+T70Op4V*sf2O@8?!UjRNU5ke^-Ha(4DHo|L6DZZ^85KhzX1crL>{wxqs|}v*rBzY4Z!p3*vl5s?j1%w`O4WOGyxIt3@D~rD2u`LIw=WvQTKoZ9yW{ZDAk=N`#4E#9k!3J?*AiG9prHXzb{O!9+=tFiP1SkR*xGPOKqm&e-WpaX)I~rJi3=voz8(VVTH@7)6o8Vp<YvH6^BuI5~mh5GnaYsghSJm5QOFCXz`$j(9no)kL~slg-4T5iyG4QgK*L<ix0(j20rO2oW+>^f<zTm{znf4-M*Bi!+%-DmG9cfIxx-h?;c6V7gnQA;Ck#hN-P+$W$qUPyhrHG!sG=(8-PkUd`e}Xch*ePxD336PYH?L{%=AiFd3hHQ`7kyjh&dW&$lvu1(vO6Y|1BBF#hu29ubGxm+3($pkV%#c2|Oh;VQs)?$uyN?uchN*Ez&q$jEl;E5F;M^GePL`=B2NXiA|A}4a<kg$muUxa(KMXD1SInha_fvAghk(YS6P)!s$9EEv1O%ql#St=r!Vnz-eWFQU_Sjg3nIB?*g;+S;GNk&QLM!XPK(O}XNO&m^67fhr{g@IsJM00^$7KPN06DFt2B^lI3ZZ0c9jO(B<kwDaxnKJXx*~rlilIdt>M=eC1jCg2tq>Kq3Qd!3aFghr3cpe!Xpx^<VGNSr6Qbe+tVDSv%tj#k-VsR*ZnZ^su8~etV`T%bLepR3gTDhVsi$Noj#S}RnmWd3@JOU{7xW;@uCITFA;}hBJRL<CH&KZiH_`V?bN1s_^NRWz+2E{NjVrT`MkldM!7!fFD4?HzJO#Y+<)B=yk!2kmS5SSDwU?Dz`K*C$9ml_911rmvZ-~qPL&Bn3WJc#OZrHQB{COtfj2?qs5Dy5W96;@%AR1zsp=s1uR>XOc$h6N7~3~10Gkx~-yctnkBg$N83bVCCusXG2uL5oDuJP?XG0hGq1lj=@VffOh>2DOq%JCaF8QJuA|u(JCx3Sk8E4D-(R)oFWPge89}l?o=dUXG+RWciSRSZBK`RsyMzY-)?z%B7H}+oL!cjhsv-%`vi+s*4zx&ZLs6v(e$ijLgW5R4Nt8gkwDppcPRP!{SsL78pG-5!txQjJ6gt53@L01r7&et(@W}f+#XWDiJ`O2%t@Le8G{ak0T#ZoCVofM3oH);*GeUh>>v6gRwzD(V&RxF{oxx76`?eKvnI@qgDpS^JJnXF+$*4o(IAt7^)7TGL^ceS~BI`APpnxS-Tw2Aq?wRIr6X78_CBs3Gwt$G#ZuJV8V^QDXd%(Kc3R#P=%?qF-1dBNQ_x5@gqv|-)M?VkSS6uDY=y->N#6UQEx4$QrVJhuwv*SjsGLs>w%(1LsYk;ql!H1P`#IQSq@R_vFB{p^BK~he9T(xyu3i9i(|PNTx~U6C{oT3L`|LAQk`$U2GNanN$-Ct_pS-zBW<u-!PSQ-oK`o)s&KWIYC+{n>7q(`HPV<?#br$wi|22y&3zm3lkao2Nxe*oS;TOJSx=5qeII3`!%0;KRWL*qE*OdzQ%0caSI1~l^^9m!ix_h9I9*&ssZxm-C{WPG)Z}53%5!m84i3s9H)CA8soA2{MlX(A$VWJpN^d6ftmI%oENvIsQDGV#Rdtc5aAWFQh!_|U5hLSa&F+>}-#c;BfNQc)6ue}j5Dy5Cf5d=@QLStnNkJ5@f?SAbCN!zxaF#|n(&fygWFn_%6FHUKaOblOl!*`uf`C5~EiNdjC>j;QD3O51A|k@UsdQp0bpf9Ls6;nvz7r4t15p4V9uUm~5_vqF1|bs1(FX*=hm_1sg-Il(kURx65X>M%q%jH*fWSa7XaIwLhxUjq;R3TC>eyjs;W<ZP*dnC`R8w7*?v$$EF{v8TCY?S|&<<qm0k3u8<CZ>Xv@d1zMZ^{^IjPErTZ6_AhVzfP;j+^JJwsO`+C9mx3mP<XE!QZxQpz577ef%29RQt8`0#)Yz>py>t&|Jl6c6QO$bJx1J7yvFy@t}mpuR*pccQfydDRu|)L2MoKH^ej2nSq<67tUJ#`rW2LXs8rburnK&Co|B+`1AGkV63<wFd6}5R^RCycutBft=yE3Aji<%baC=i8<qYdqeS?p#!Et-rgQ0hE*!GRbeV60VpaW+4n&D&JbRlpszU$fOXt*7e5GsGm`b!F2DY2U;upyxU{SjSPGj*_^6x}g=?x8P#&K}1$fYwcA#fUY;4u&Qph-^k`MOl)yG4Q-@GMTgMu2;u|PIVZPq-_1JE;D9CEh@{QAuc1kI1@LTaUXqv)2801xXg$Y$DGGI-KR%F!FD%!M7L*HZbSyDZXI9M4N!3-W;3%@#3l4f6w9?Jjt~r)5sE)B7xQBkFbFW5eGVprKc0JF+HRBeguUyRm6A-5@cNmJYpY7eMB@Hs!MwEWJ9Z-k}VZOfr!?IPC~B1_s?Bh~)P3aX#Z8lYWo@cs6rWj3c|?E&cJXzPG038#r?h(c8t*jTk0K7f0Qe_dfoLa&d&Z$coe*N5n2oS-ImVhvc;+nv3Ry9HjH0bbhaRkI@iX;Tb)Sl9qnd^Uvjx>JUOd3g;-V7_M)(U68t)kGE>zK!MG=XJ#^P;QDdtrXglW^G+lZ;gW6gS5y=8w?ew3eaZ5bRh){qbkSxf6C||rGOZcsu*6e0QbftaS>9(z_Id+Sno0>D0i!WzC8wZe+5|%|(Zm^Mhndze6M8wMDkfczs_ywG1=gpo35R`GRocB6s0VshetWPK%Nm9|KQ8iFLfvrO=$L4FLM8N9LFelWb#5lrI1u%Nv_?sS72qb^wgCwf^x6H6&eUe7(t%rMwslO?TPmh&ck>4#6AL{gwlt`6$3OKtHe2DTqxC5)RT1`HN*U)k*dL8Chgtufpu~_m`$u2KZb{c1!_i=30o|zni}ZvQ`cY57gciMlToDE-1Az*rVVIM+yIm!a8w`wUL!|Mg<Kp7hOG-!X`wfzgwBx;4`M9a<hj=)Z4Wki4fqmb{_j<KcbTv*64`A7anj)Sx)^+UG=eyWFg~*J}N-Om&<WnI&lV4mv=DSDSx5hGTG=;5NM%Vhu(?iuVW?3#~<>#AX^m@$=(TjpD(O|s4ODTOt7Bk27X+Fb=%cG8d^loJGN3F-u^4zGF8P{M*6O)w1N6joI4R>4p(oTiV;#^Y{lRZ~uFLgo6Knv|x;Yp1<P#GPUUpeii`r4qQN^I1^dw84`F;z?T*~yE>iUoh$^}JN7s&t7}j`KJ9Z&)G;;F?s`A)lV1mu?Tt$D#9!wY&2}HeAN0$>#woLs)>s04UT2E+p7+^c1;SD$SotZiWQoReGhglWz+kWh(kAs?3ils($a;GeT7otzLTdvyJYL(HIpzC&|)-q_~bdax`PcGOXe5J`!LHcL-<gN;}LsH;y1uPXkx+$`7(N4<eRNT)?#@q;)3_1LL66%GupdXGb6a0R;ttYS4*tibd$EFOSYHaDz@|QJO}7ZjX%YHd2YgnR?H<>TXEzk06e;_is>pT=qY=R?s_HFBn7JKuCP-K&BrNjWuYBw+dDjP61Ysh5g+i)vtb^fD;2Aoy3LPfTTl#cQ+IGP^>-sQt<>eTQ&>*E2KDDwphY&_SVxN(wa!;3u=;1HPJmX5Bg`T;{Kb!zL^0vGM%}EZd%LKS4_%~!CcpiJr%uqKy#1JGQwfVPlRW7gC<<WlW-A>`+C$M`8op`mtg{s0Ol)b-)Oq3UT<?g$;>-FDTgd8I!Fo%sANqeKlC+VV@|kv;1in`Is{TjiIz-C)FlTMC^8rP#?nXj4Yk^KeaZmQ0Qd?F@=XZsEqN#49Rs7OqV)o!X*P5$FuIu|#40yxG|=5lA+rhOF-!{q1B?cif)9*BqG|_5!Nu^3UVqVpf+nntF#!ffZ|}fpfGkWY4i5$Nmarp%rN*CyiP2IejtA>{fHs5}ExHp%UE+sP?6WqBo(c<I6zwNVe*hQ<RW$CLFRDaJb&3H--w3{UT21gL+UL6K3_m~xnO(({_^V(-5+v5YIz7mVr)0==5Q!2{KRpOKbWp48?MG%TG$?z$B*{%PO)}wGk)gd}R*`VZB>RIR#te-S8N2VB&qk66)#}TvlY&I+1`f*3WQe3RAwO8cya5{{;|ww*%3J`dZV)Q9MrGP5s7-q<ne_F&kEJBIP4QOpBIXu!sjED|gf82Y$ssl*<<$i?MdX&C&nc-@$x5%f>Htps8WeWMuPBHXMIHk=1hA>q1UaFo2h3Bju_X?7;tMjjacY0cVsaBZcX4uCO??8sgP%@dGQ{s80>PT*w=%w0gaVMnArPe50Wk7}?!)V-g~z?8=4B+NL^^$GLax7|E)!}uNOc5h-7k1HY5vdiE*uKAMdf#wf_tw(tpl5-K*RZM-zek*vksj4XN_^tAe%}o>{O?&bhhMZ-v?o!R$FKoXtg_G^F;di^n~`9vH)ovSBClF=@ErQ9I7bN4s?l3WK=aWDT(5ZcA~yf%v|5#Nh8<ic(S^-H89LC0IfR6^G*>1pN;!xrxU1gL>r}8t3|Fbx--J*jc1^^o=qPeYQ<^1zr74iu<$0d-XwX54*~~R==8$6>BQI)SO!=jr`Rrr6f<p5&9g{o8}$haqbYo-zx%+#Oz7|wrdf-kdGeJLK4^&mqaC6-MyCa$^KB&Yv7X=3Y_nYPxB%Yy6NfC-j`^V6)`L_PyOl~l_-hYCKO&8C*MRtNb8*vfKDK=egJjsU>Z4qd^^xt8#RI7i$bBM_PqUH1cnc|v1B@CQ#jtCkPjm;Aw>fE#4Y>(83nM$Bz)x0u9(eqoNKR|lIr0C1p?_S}G={Y|&d37G8K({N(PEax88{>!8v9F;x6lk_=({4?w}e;~w_lP0BCGhL9u_=P6EFJ*MQ06&X&chG@@N5iN@eNy4LmS*CD*7l#*v%v+_lrmthEF~@wHe(g_z<%zaRMJAJHw@?G(yFe^dh9KSPVK4vTCF&r6Y2@kj^ZED6|%?8#l$4B=;=f70%c=)qa_+u|5U2NYXqGVRkO#z_jHT$d1r3_UTD?ZHs4aXK^K7epfc5$(N81~6JZD$I9mA&Zod2?LEGGUUj^4OLx{xk?_|m2=F!ay)VLhl$i=7Ai&5M2-V^QwkVW1h}R}CgqJf9}SnsKmy2tkqkqgoUrHW6e#t<*!s+!2**WFi+NzRgq?T2KG<yxNpjFr)hV=9@Yvf#g!=_IN*Eo21fJ|p;f0<5A5UC+I?G>qnyYmK_o0NAj#~nXyR>BHKw?t^x~U8l*FtVIL=*n^5G3hjcx~tjv}4F$KMA(G=dKhw^8BMV_U^2dVZ^6~4DG2~GIBi9*Gd$F(E=OZ#yD9ZYusGM1g;s-&h>!`0HR1B@b;YwD?ci1TgZFmFUcN*?udl=hcg^oJB3aMYu2HK7E7Zz^_jyimT#E-XXA-GAy75YPq5WAqBy2^p(a?UnK@-ckR;B>?GytCg9AahFwJYNd1@<)%xNd>3-}bVHC|vr1V7vM2aE^oQ=^ZE9^CEinf8O2M-W?{?Gwx9#Yg3wn8lQnK0y;*>#CbI(l7*@83UXuUf@zo(t{dq4tL3+71Wwi<mX2-UGeHi*5Vmq%|J2ZO|Gr0d0lEv>nh0Ka}k#StM?#XEB}*dOb0E-)m>{9h`WL!z?N)OM74+Z)u*gJIJ0;6z~+Cv+b{hTaJh+vJyq=}&Wm@dQ*nbWpyGA`Yxn!DLa|9-vWE7Mqyo%D0RQBbge>tIt{|w?DgzTgR0Vrd&|+_xP@r2>=@bmyM5UergPWb_8Rcq1_+m7O8dx{Oe(F8I&lw_B*l5c<5=b>M#Vm(9VX^5~UMgow7aa49Ngf^>q#5+qypp3a`k!Y^E*!~pCF01POxqxyl~ySLnFuK;_Y~x15t}+U$Jr@4vyioe=9!znkOtu$q!&+Z@SkBtSsAc1j_gjFS{=prnoHb=$ztDRgzEVO^Cfz(d*F*`$8oz%1dUnJaLaqC$B0R9e7o~OWVOQs+l&y27A;?(vJJqpMb9l++|ol76*WdsPV_xR5$<!T-r(}U>&Z$8mt*rXF9&oj$pVk45!xRe<dC%KJQT=Hm$+zIn$EmyQJw2P7x`J;Y>n|v1vJf}Ty1Qj(Bm)E9VY0^fFI(V_9+m_Xh4RB?`Ge?%UEA`)sOn?3L|KZkCkAn3)rk|Sw07;Vk}@J>Rtv_W`oQEO+c@3X$nDU{&I{7a$ck04IVYj4~eB8xrd=ntj2Q}<0k_g?73?-X4Pgg)-VD>@|$TqwW}$^r>R~xGGGaqjpo|Bhq<Y(m&P~N>Gq6oTdDSk3FI;3H%AH$KR*Fb4d=voYjXP&fNGhhaY$Up%{Ru$h%MwkJs3gsg+PDp<i%JX?&9%z=Y0W9+q0zFv-%u=vd2TK`m5#_RzJ{3lTg^84lz#JS(xoItcfMxDA)`$+cK+`WFLY@w?ab1NB*JPTmNn0%e3@4@{6QPK4@Ua2IP$o;c@5H6!cG6vbAr%s(6RITwov?z%u^nA%3Wco*<-UK+tpgV8|}Z)9`+Zns-z;bvep1fLXEcq<zXzu*u!ltl%Z`UqwjwH}Hk~tmxLm%Z_aU{8R_t6wCZiTbN9=%`2UP2V~C$5piyF(IX<Rs6!ZUf14XvmICUKF7kpVZ6))^ku48qJ7fMi^q`)^svtz<Mjw1aLZ}qA?#NADJfO-Nto`Cja#T{EVPeWkgwQfe0_=FQtD7grDMC9Fb{!F3lo#_^S6=d$es(m#=aeqh{W=0~MYKnkxL;LJoIU~BpOG768^gV3_aB|BsAv-T=@-g54_ZkQGHCgM!B%R(&@9y!dMYGue-!znzdAe@mbbU-Nsq_FZ4ij%0d7KTMU4VOMDQDkUt-8y+34z0SN20bGU5+QI4qH5Om8S@1F<TZO)%vuH*y`_7pO#}FVg(-AN2bxs7IE?+UQMrHRv?E1$HI0da~fT683ELQmG+Vo@0tjCYE|!MuT1+3&oWB)5GB)tY0uwO+ZJANkFngrsI_xSad+`2rFZ=;PgIiz}T(~a0||QFM_cKeC<j3+E>n6^nHor`Aln#NpG8S>W8DIC3{EfVAtp=4=^W|0nRucP{4$V1c|2p`5aauixxkmH>HY5!!|NsK;jEA)U5stTeZX;k)imK&`c+Z77go6)yQ6ak)SA#o}tq@{oz}AXTJ%l=Z%N@4B^3+X<n8_BtadMUnTb5#ju!#Csf;<GK$AI@JAo5!%#?q_mcz!@u3TGOWRgR$Cp+Zch)ky;2tPALg8IXP$o_=%PMT4UT<4CCcFN!aQ`xzy3wPp`LSlEm*-Ab5{<5vCMGX4D=`I4uawXR4!7%QX!K^+lKM893GYg!S09|I{P8b>V^qM{%&fauKk7#bsK;|tzTrlqvI=+W;zpJzsE|R}n%0GBclXcw1xU2-ix8+JSWXydWFsB_(iow1M`M7M(36H^j?P7>iViU$<qjP<1LGf<-#KpHX(jV;&0AhC658dru`?VIFtK=#3E4fHRqb9!S`QCmu5CgiPOVUP2OQtJ%Vk_oa};<<nN)N;vhgV;PM3kv4zcHXA00}QmP<I$r@?`Wn5W*FM!+(b64?ed*P;~5i5nZ<TXXP@h!2v){r_!AH5yFo%=kl+ddB16-6YQW+H;HoJK#*576`eRfDDk<TQ0Gzko!&}xuGQA^@+%xE|ho54sGbyu_`qVYQP4dHtVk^6i7x;OXGxD;ea7-o+<<z*HK=sGM#^wV<XX^gWeWjiIv6T6!?yDL1U=jX#ILEepWOlq^c8;8iglOEAsH#f%`U2ElpsJwph5P?$0kzjiSina5X<l&H5J|cs@#L7%Co{x<w5<V6U89KfHp)5|sWpLR&plbd&;Tj8Mnh48_slb$naq)F?KO@b=YHjj|Y9mly&$7~1)Qh7DKP*^m#3(w>a#IxMdvwJ6CBc+ihoGssm?1OCX^+QHQbRmEW+_kxB$2i)sWDG{5`EMu?!9{;gp1m}~(&ajJQcQx@lEHnoDKs4A-Z@w>}Er+<&{tw{U!Zzi@ANU}kEl1$3c{o!GlRR=4aYY(Wh2%lL@y_q{1T*YCDHrjHqi&I$glq%uc^l42)JpoAL8=nMOI_G|Ky0lch)F23y^Rp0utKtrDbr{K&s+hGVHO5B+sxAQ|5BxL6Z2s;c(RY6Z}2e}3`F6sTR7tc&~_&aw{Qg?-Cw!4=)yJ~-pTJrOx<@v9>egO-aT*{&i98Jgf~$M;`l&A`f0rr+ny~*1xr$I#8Pl^4qHF1Ub1`eD?B|ULb{<pkW;Zd;+yK8?Yj^$<gqmnD!+5cv_!_iZ%_-P^10q*w>hBXe(kU+*5OH_THlIdV4TTtJgK+`$?DVeS+sDYqxf=Ia`+Pof-I7cFhQIMJLR`lk6b?F239Sm80yb9);<^=lsUXcDsI9N&Cp?6c|@+57H;Qk@W){M2BO(Vj0Q2NY|X?CurL!h>(Yds%S$a_%2qhqKwhM-74c<0)jQrt6b7*K=$pc@c)XWx*K?y5^zFm^F(tf!2r`$mg)~KXHfkD)=gar+WrBMoj-frnsju2&Klj=z8X6u;|E|5eW$e>HU1TRkKU;>KR9~WjE^)t4nSNl?ikvhvPS$+K!|}0rBmzi{EF5mp+hh=AuYf(!_X#21kueX2w1m7&gJH46qw9T*`P<w3SZ6b?C%II{*8Tf>M7w3!?)2U5tLHoL-E_=5e>}vSNFXYfsy|-YwE{^^n;OH_G$6wH6p%i+F3;Lo<-6xMEY>8BMHm$~dky_ZjOc$0mo>k1+9H#?!lVW@KPqH+-+6C4JoL<!sFYj$^|Ed-qm49V3cyBMLd&Q@oi*A5IDiA1P8^v3a#Vs=LmB=bEV<EaBvlFO=5)@OW)=P&@<7RhIGkd`l;xn?H*uP{9<mVPrr;|Ft@rM<)iu9ir5>H_hKle%PWTF?@J5$`WEd(s5gSB>)&>v+B~qyJ>ulH|2!sK$jOxnZLf4BJFpnU9aVb?!!A0xST#<K4vI>_P+5<>c63jFiprLL5YJ;2dSxF=bIBsX~!IIc?%OJU`0>gBdF4|Kvsx-dg46dtW8PZ@**aZ`eAvb9uIGq(e`lnP-biqAQ3N-pdl(}4(1pN8umtgTy#bY<{Y(G-znqvb7Y}7XPAe5jyL)cNGWD~njh>%On>s9MjbO{t1=qbdYa3>JN9qaD>s28VNLIhgAVt=jPpg$#Q7k0_jCWLO^2$Bl#C%yqjm@;jGQ)$a~CJ99E+vjat=gAu_5`(OR<#R)S2Pho}^#NuSm2OlMQl@YxTGD7<@h&>ukiRS)3a>@E`f4qu>s86b**6F2qi~!=bS|Ch&|L;}g{p<M4<=KOGnq9Y{kI{->zosDyU>_IfQG4VvVdJ^jD{C_k)xH4>+m+aT91ub2yuT|(ZNy-x1-6raw{IOJnppvp5N}-eoE>;ly}!5r(XGig2JUm6fQn3rFG2^H9~PMl-0x{m^9Tv6FI0NpIK8Ot2)kZMQL^}aS_dYM;^4GHew}Y{VH~An}dlUn(M7(sct*bwblT_kxpr)focURN`%!>Ske2Gx4FO+!zG!uEG{`}P<eqIo7FR&E_g%Fkw7_Ps05bgwY=b|vj-_c<|j>6y5Zxqp#+zoKa^5l;p!7BXdR@nh0Y4@-Rn)ArchlfwP+Pa9a^U{xMIGmTv(<5Ehv_>IrZrVeK{vmTz&PJcgWl+#eV0s%l@y1942=;sgKfS51j7RuSr6taQFf7khLVmT!)B+wqA&sE@UCOUO4iFtR)&3Iw?!0;Zs8iM^?Voi$zS=s@bw>X6!D8CBk?ygQ5Cyg$P&66z_F1CQL5!09aKYY_x8=QDeq20QO{(lBt34eMs>u8@}R>+*Z?++CoxbuBsZ4i?hU-#QI{yf29vyHAoAw?GsHj@Zv>pWnj!tZbHrr)DIW>vdQs|dj<Dsor5@Nlblao9+)viiT{2B-IG;=na!qSITVVUUpM1*C^a9)HIsJ7%^pZ=?7VH%vxgpmH@Jen&*-d&u{^6XQ-*QG0J#wP>aH28Vb#JhYxHj%$rN2{s<rMZZ4Xyv%e&o?JFw)NIfO7pr<6Ng6pu+6u%!UmeK_`_0*#VU1#~287bR4GieH*%$x9PId3L|1SjI#xSv(e6Gj&zVAc^58mlG2z-+N*ohm!-Pfd>|s)DXOfP-ccWRr!`_KuAmJ2<}T|B#Y8>*yh`lH2Yk^Y9P+vP4?^a(ba`RFIr5%JDy!mP>Pb!h$Wt#`x1>&W(4)$6<L}60cjk5xpV-)wff5N^zWC(TPC1k1<(g8|Hw6&n0;)!w<Nq*8xqWY{c`*5A0%yFnnn(Ui(DC1=&IQZ259Jyoh3au%#_`AmYdsb&Vz!cHZW-L!UKiEyS^>aSx<B_%j%q!slxQBB~$1ue@4==t|gxodSVEFK7Eg7PD?!dyXH5Xk`%xO|JOqHM>$PMg;HdPBYovg_;GJmXPp9{I?Grp8s?R04Z!Yg!*}}(y?>m%U-~`b&gpwb#QA+SG*!Se9+YYS@=&D?bC4adUoWJec_xnT=qUAuimh|6lw<(hP><+<WBz-7Zp~^aQ~^19rO2<=@hUo1?IKTDot)`Xe@&pI2iPf+@cA(#3m~Wa|1dRf%X+jygr@j3FuNQM^F-~xBzxTOu{1ay5QnbFTkHYMA&XVTBvJ#`CWI63$}|>?tPDz%ShupV!S!J4SA&dyq_0Q47F9={_CAR%nd2MmLhpEJVU{c|*sgbJwQD>S9;{sgxhMujRGUBez|wv24(Xv+2zz)(<kao>U|?`iNQ0WPE0w1cY0fC1^*+S(3{Y2x2ov4}#$&jJc+(v#K3VxLI>K*!H*MkMfX?S!z-Vyd*g)-Np|PJsgDegrc0l4d7rl&}ZHF#&bAcM?u*HRX48%O6_!roFA}|CDiTe#CiYg`VUwuIkmchaU=2)0zhRj1|PPvBA0d^`9meEjM)IOmZmZsgaKXODnhL-0o_m9Lo2EFu~1e{RDb8Yt}MQ&5^y|Dko)~jOTjx;(}3(Ico3-$69Tyx|N%ssj9RqQ+nM={)gN7HtP?E<_HJ$%>cG=clgLsI8Sg7JE73p;EK*<q!7C!vA)uxE#KJGBwVP$#a*CvQ+BEgn<aqDDc5@bHBM>!azp%NDjB!QNs8C->a1NsSrKNc9jAT*ZjCkK=mxsw#e42{&UB6oN1{0CaEL_!NShYl&}8Vy-vna1iW#>sMK6$jDpv*2@i&)AH5V;f*EQpM9vM7>DF(BW#$A%N!a`G;>RP8)Mi3H=ptUDRo#M)36dd^?_%)**{MPSe&yi8HM;D#dybuuuYPRHq}__I7kgjrWOP76{?3LzL1N2Er)*{N1ph$BUn_h2Ss)*58G{!r+FuvRBeKeu;p!xO|$yEG=HO4ypqIOR6oq$Pn;b6`M8Ol-{ZA^T|mLn2LtYKR8}whO~@Ac6QZ7jq+`_ipM{II%WB7H9csWpYZY&^dLn}>wc+bbC2fa_4+=Woxc@jS+9&zi7XZk@Y_WwOnLMjHe{7oAQ_&z0F~x_q?$t#Y8nBP+iOMN%<%g+$X#x4iW~KA@W2Jy_*C_Q04w=a}Y7KZLibtWR>_!Pg6n8YFM{@W50FroqWtlG+2~owAL!(GvRr(>yzLeKRN~(#)=8Z_kEV^ZDxh#}>CMXvA4L3Akg4BE+Tp43T2JsY2Z@FZ*3=O(Q>8@0dSt!D7axg7WvYLs`UZ!}aL-eV;=Dpt52wg5AWM8{Zzw^-l3)%Zu+ve^g<_&q`4NJSOlQ<PlZ`qiNdOlLX-o$_4ey~S{@c|Uh4lKjM+!<AzeupW&piH+OxVB;i{vR9%h+MrSP8r83+YFO!bL*R+NUUUUwtx|r6c^=)@tBFp71TM{HCB846{*hFJoZ_G7{0StZ$owV>8H*jP;>Hk+!A!z(G(;#rZjC_An+MPH&45O+Bs#_#z^Sh(Da^t#d}Onbz|PWn1mhS_H33B=`?2&zy_g=Sw0Qvg&4m|Or9#Kdowe(bptxc6(*%Un+!YfR9wfJ$jT8c+=y@~mY!uX#Nr^PcKp)Oecz17ax8MJth`gG5985t%jHZ2rk3X=DbsTuZEJ0L%KH{j2t~wSfhnVwNtvSOn8sQ$Tek<@y3M`Lx`o;^mu`2rau;FK8kH7m9vYzZJbXr6siEMRw@N9%o>0}l!Bf*LMs82~<=8fsFi-$pHZ&7<+p<-yZU4QgN*UMww;5cMY_=SF`jjnL9ob-fYrY*$EidQ&q>Zck6rdVP?)29z`k!E7|FI_Fky44ve-PyFL<HstBNHAPNZq}a3nsirY?-rz!;`mamft)kNRWE_*Le8>JD!lw4@2fvM{zwj<u`6M!B0j6w+dw!I>zd^bwDZrW^qQ6>V4dnqRBkkgwCg^ZQ8liSX~sDKL5J^9=t7NdxiTp=%z;pIGJsotZFO{meO0HggWtl5$nmZkWUhIhMn4Bp}?#-ltXump_m?)U`-ubB!6XzX({=eBYlRrhNZ3pxh0`{C*<o7gEK6!>qNnc6tKeQF;b2PzeYGnQuQl-j&UYXA44vPoU$50BX7Wk-2Hud03QnqlOGpNWHAz%zfqlfUS&j296mdKUQq3!&c8?G#V{`!Y_KMYbx9rjuE-1i&LDyldrX>v8Tz`=t2D%G4(`6nE>B{^T>iWGXkgGJP=k1Cj2V(Ytq4&g_>UG4E>;E(B=id24U;RsLuhGClve-5LzX(ts0?|;`Dumd0>FiqT}zV6ML~st5bYaX$Gfn69$k(>G0X+Ef@7UXiQhvDyoTX4AI$KmcsUZ%z_J0-JyIlAU0fJp)`+jGGok1M(Aw+!cx1A^6AeAh)&-8>I7jmOxFBk#1+BN8**b5a0)s^yZKqZD_%?7w*7u@TRsqsrh@DGn-!*C_IE|_Dqb|dJ{;{LPBi{pK-hJd$+TE4bu{AR9@sNGFLB)qq^6^~0HZz85!Gsjq8^OkYTM_0vPVH(qg&ZSco7F%NDzym=KQTg~m?fzTwn_k9RB1=f<jFfx$PW_>B}CCmB|-65{2yR^GXRDVmad(>H&rw+WH9x21?A711{JLZI<e8KCXbUITx+L2r}Q`(_sx5~S?qBVjxLryinXKiD;rJ67a%PN^t2rNV6Cm2R7`TB@R`c+6e5xDtPC&L#EjHmsPp&hmTKk*Y19rs10$X`^|VIwi?uhYAR-#QJ!!$qt)7I5MP-f2otK&tpG)wo^i!k<P~z)v4F0ms&U8!4mt4d;5)!=0TY_g6A@HUp*KnT;uy0g^2HCs-+{brYVTG!t15<qJ<-Xt#M$UKx*_Bt+Dp_@zR5GJ!P|`B7_&WCF(r$aQ!TgY$Ti_xqlxqZSG@B@lFx%BynvPfUFT`0oZPU^zGc~up8i{z&@fbh@jS7bi2zpPW`S=7!Z$v0PVmXDS_{yV#8*&0kU~Z%ZqafS_6(d(CbODLzrZ64jk_D0gKME0OZC|#;zIYQ>6P5}w>9yW;Pmz~u;cRB78=O=AO@bH5+!sK_K(f|J#hkf#{cm}WhcZZ;H&{~m6hGVyaP-VBGQ`0{egeIAZl5-;G4=f|6Ao}M&1df=VKtD^(p-ofGb3ED!cLx!{6t7uj{P2}s+>GZpD0#`@+Y$O9C)S1BnL~(MFKY3!a5$W)_trfV9<q@rD#?ZjOvXz{aCX$qU&1(iyCoUk^&){UQ^`YAE4wqjH}{Hk<58=sZ{W&1u|ct$$JlZb?p#y<xSs!UEQ%Y;Xx@A#~yn-nb84nlefY=2TO>zlq>)3XeF=g+cSOXg`!Kkl+>1^JYVM;T+)kq4O9#{e<1SQlk{WhB95GZ*AfaXOky4Ym2sl1<_T{Ucdr%t1cKZhSl!P;hS!`jLfeDO&+Hk++n&v3YrHn&jh4vi7Ka8D6)xI?lsXp=x+n-+Ofp%EP=Z+Kn|ppu*PwmxD)r(qk$(?)tsuk)+^-_ZlMy*Wh=`HL5$%m!sbd^s%q}zvf;3+k*}I8**+8Yg1`pMLcZ-!Hr8<Net>x%U+*`qBp;Kg`#|3xdj*p+X-KF)r6D`|)dBOz<=?EHvkTLpjKZ3ERefVG%#k`Fw^&3U+AMyfz7GULt8qX`FQ=!ueMn3EdSd=iq+8l8!To<Ou+vj%kz?KZZV6q<QPh_=@{u1;*Ew=Q)T5sRz35UbzL5m6kA;&gMm7baMCD;vbgv7nMAX<K869o{6Ts5~CuZNAW(rwVyIHo2MF6$tkH|<10SvS*TDJ;VvABX*8QwQ8i2NehPs@<-oJ%MTKpfzGeMm;a->4a|u3uvr*Z3@LzCdfmQ3#~aGKOzG^SA!0ScT6wUmFF6pzUXj&1=M0}$8%*{*~v*l66Vfj-Wg1Z{3=emI?1-hia;xOQWn?t$HG;*kYv~p;1_ivBIeXgesaYE$*bwkl^t<v50kPSUzYAs1{RV>BfYG#b+VcwT*^91!sb9$+c2hv?2C&Mv@sOGOagwXnPjx4BA#n&NblcaP?WR%^fHtY$QKeo=g%)+I{f-##byL@3N(qdmR|Nab@=oek5KDeU@Gxm0;QXkjej$Jd`ZuI67bC|4yiov2+Rer=!NBc@kc-dLLB>MGmOIArbYV-1M%)#hyeR5J!a=g9;BB_c-mF_3A2K6UQ6qc0g#?<x2%nTbtaqvD)RiC4y8n6>=~OQAkyM3P=)175Ide%Ahv%JAbbJh)5U37mZP@znvzTbFG_!WUrp3gaR{Eq!=jC=hGT(_%d}W@uvInYM=YZP4q_bzgn{TfVJXZaGuUurL>i8-XkY?mPz5u};k&AFN3P<P5u)lwG~_|DRwb3=z`8S^uM7T2@Dx8lOgIge<g}`i{&V8d1n{OPJ5p`WRwV}BA6yd-apKUIK-+2RnzVYUA3$}s0MRV(`C_<pbsJ@6%)@+j+4<G_HpF^&u|1=WieD%@0*Hx=%u$tJj|}Jtq5_#L?IR(>NB>sK2cE2nir7hDh6M)&h?-(8)IZLn(%&qCu&bw?@#e1Tv7bbQf#O?gQhlwgH%~N}NYhj~+mwPXWgE9U(2;k=u41|FYDh$`Lo^#7#wdH^g9nsSYVm}Hr%(!v)$0Zh8!8wea-r|m2_qo4n_EYOFA%VP80m#V9yt%Gk9GGZacLj1y|bMb0TP#Y*<^-YnHCb+B5gfJ(?bYoB4VGz+Z9it>mj$l6+2RH*Tk1~7z<!AM!T3?`u|bxe^v;tNO7gkN6D`{$gOp01pCikS&|HpmcZFA#XSM+n9ysmx;-i;Jbw`%DG+RUboz2TZ)GZ#3<_E+(ya3s;py+*5laEDIS22-CrxmJ6PXO!3RlLMHtHBYl=Kh}B;bCewMP0KT>w0_9~V{E?b~Tye$_6UCgFQGp(XTitNM2=Mn9E)CNdMB5_0A-GpMf$S!cMkfB{)(j*AaD>n!2Y(iLUR)ky@BpA>fD8989VXcS$xn&$uywYqEvn^I9*TP7(6*7Z|e_EJoomQ;wJT*Y#Zn9NW(9k;@-hwwuq+dX#%=L5VMu6Jb1NawfzNJE*^)OZ)oyK=^P+>H6A0hQ%Y4{I!kWC_ZebX&^{*L2XV1q3f!q_&s406HVfKIo?h!Tnq5kf{e0jM@ffsR!O#TJxkH6fmJrLBuJ{_?XhRHMyy!g8J4-5{TG;kf_j7$!J88vjt!lS@uT{(Nu{z6*ip(G1v-yxCuk-aBP^T$HTd2SUTmBQpsX2^i~^J_PadMw<+JQwCYc2fy~*2fQK-eoA*oCA*a+3yIG-eW<msD?Q{00Fq?;sg>%T{eW)3+U^1DnM6lWF!f2ClnG6?IFFmUfOV^cOC_jyJp2d>U^+nGn8K<2o6vdYwl=a`$J>XP@;wX7R`TxL#!FUAMwIs;`mt%!exBP_<SGRnmiY1?v09o<y8^vmaKjtcLo6(Pve!U;F>_OdpJy+QPHbr5mJcSVL`DKJ)hwtz0st{2bVYo;;@THY6UbLy1DoEid|4HdOEvF|=0WW3eM5d`Uz0!(is8guR4MGz(j&$(hF()i(4>dcwn?v>rS+@2tbyJsHNuNtSI{~}OC2BhoGJDX9A0}ValYb2P{L_WJv-aT{s?VTB5*LE~+eLg9D-FDGSE69yT20(=z#Pt+(keCsSxIcSJ&H)xgQ51T$HZOtn87SzZ+8R0>kJs3z19obTxCuS+Z@73mxx0RF-n_m9m`X|HK)j(G(7grls3eVsOFS?yy@I3y6SqcB5|yl%{aaA1s$LH@4}f%ytFB&pxGf^Q;-Z%O}kGy-3r74$G0ue3HusA*0Y8he;1wiYuwskn^xmKNRu4cB$0dlhNlCociRZ9MDV(U@K$yJAQHg{V5=2q$m|hgvG+&bqtp74)ws&B8pR?<iEX%wls{H?Llhx=4y{WN*dzsPHMW(9egY$m!7!NLwU-jrfZ-BM_w}pvY#;`sCmmpW28N7Ply@SL-^TPz6u^&h-FUxaXnoiOn<~fQ5g>EIm`ky0>K}?OTFJF@RbYHys}oxA%R*BoPM}Q?)ox!kWOGM~E<Z&vo*!a^gOx<2U9veP-#1nt0MQDAssj3j2%}I3FHPIh?b;MQq?OU<#H>QoN~L4L&uBC8uq@>{+yESi)ZRkL@Jx%j3KP~wb`jOTd9Hd$Rn%lSVttgMS1bmMX7<$$wK<LA7;b~4dN#h!#*r^U9<tBZf&nb3-BApXzE7O42IIclwV8zcG6x@zM9G29X6(b)8$DpPpYQJduSUI<tM3p8(2bw4Xm~$Y&;`DDC`fKA$hxX?Iit?k4-VT7&)R*GuBSb$)T7%X{!ZFTZZ{j>+cokXG-9NmEUh}0#cz%-UcjIMH0_r)H3<z``Y|8?n<rJiftT0~&d9AHtm(!;-BUAOg!k!3@`86`=k?<;Fjm{PZZ`P*@D8YcUI$V*K3sjEP_L(}iUx=lR%S3G)*r@`3W_0=pcZ!BCl#`|d)cswl-)cy2gSNPk*jCuq^C+c#wPGn;vxh(wU#1UuT!(U*l$r2Z1qTj)o1Or#B@-MS}$#_XS)WM98m@dAic|Y)+|~1lbivJ=fCLNQs<S@g{YaQ`<Ng+6*h7)+Y(7bvbZ`l3540kWizE%KxmNS8g=HBqPvl^!O_=<))Lw!eT&-)Bexsw$5aq<3*2m0o4T_+4<{?$U~TLgFleFx9>0->mfi4Fqgz{uY4d6mL8mvzD(MUH!g*;G#xQMQ+o5}z&&=H*S+Ov#yAMW}U{NS+kBF?(^OidE@#Typ^q7VbpCKG4Tn?Y%3%+c6g^Z~Nc(9F56{e*UB71;eLk-=L0h2_`%|pUAOh-S(c0{sE*a-U~^!Ud_+O8VRbO7|PI`sX#njlF*2u9^29T1YL=#@aj%n=i5=1`U!;BL4DV{Ko9nIwT$WgIa5#RX;b?wdb0QOk3ix~;k0>DyP6Wx~}PYMoZijWvZX{b^%nM<C<WU>x=s?-@C}Vpo3uZLrRkVxIJ4c4A<lR{|YC02Rr!v@`ntD30McbehE}SV#sE54-&`&nBO?HR5ZiI)w4@FzVPym^@-cTlJ2u1XbT-lf2exZp(79Af8Q&_1=n6Z`e+8bYse5%Yci)RCVcTMdQtO$XT<azvji^hV$4oI{vk3&`%3v;~oew(w_88asHc0n0M2XyKCPuytwBt@z^y{Q4Tx|Qc;J;9z8~cEFn8!<+4V^v1;zo5DgkEm~eP;BJWP2j}Ga^8&0lAWeC=QI~pCpeucH|PW9JfDHd}?r=X6G&^<3s8`nXt1nQxr+;9RkoXTB2p(n<oM7<!1pW)HDC;9bF`}A!dh66jQ?1Jj81sU1r&ed{vKuWZjD|>wDq9>sSoFb7b12<Np_y6&!Kt)i|!)^YycXcw@Ig!9hJfJCUBthkNw&mjb-PNL=gq*O%t8>vHij!TYGy?pN{4*S7$SxNrdKKY~=2jSEkw}<6pj|3G-s3Ww9DJ59lz2#k0Y--jA3d~EMy*Kk(|T2zVOrj?aKwP^FQhhTU)P;BVnd5VcL9q~dGIqIj0P5m8~6<&{Pa6Ohd&%-JHY51_P^#!N1y&nMtuQ^Ho36x<`-z&8Pu~SI~@Iw%N;D|V0q7!(m7MU^k(bO@8os^f#gjG**3;Z!w9hTYVk}h-%Py}tHYF19J-_^$yBfXz~lwa^x3_F2XqT>Ww_$t{P#ij{mSk@n`JknMH<xU=P3@Ue|K?2#cwaUmIUCTyq+N$fJ*S}$AM{t#lEJ-o}Ofe@%P!L*}U#KNRo&4WeG4ZI(JENrt)$1hX@@a<$#O{M@>ugY=?EM_X&hImEpjLI!(^A>5mF`{##btcx>{uBK>Ku1}tyB<@mQN#IO}?Q#)@MXa(&gj5hkqNc*_%&0mdPQet#G7~-dqM(G=Gb$i`yw`Z&_dpRq5q17MEsTdZ-M3QDIboD<c{zoc2W;P`byLq}t(kwM);2au%P0^@ptj+7_EsEk3eZY>y9UBvA+2i}0)seZ@V=i?QCIw=U1EM^wUGZeDuU)K{&k#*hQS4NtROq<`X)wPrS$V>_GSsxZIPKXCN+T7*ekNGx+?*^4Wdj_+&3#?OPMB060$aWJIALC4t}~F^u)QK@!yzsgicIWg-7{K<0@)tO#9PBxXwa+LWCDZU#O>$HSQSbb8v|Yc$=z;=s1(A~D5+c<lkh{|FEIgpnu~aiH49InR+ST6jr5o)<0EhkX4JbTRcX~<vNk4!qd6>LnY;;OS71`0pWW1&Bi-M86c4Q3lycD%!p)h~Q~X#fX>iNQ0<w46RGqK-Cci_QSzn*cM?bX<9dhC>3sL<1g?%EyU6IXHk~Ot}PBw%-sfO1P8DP{%og0Wy;{Dm_CO|0uaKcz%H-w=q;8bD$fRQ~{9iMiE5pg#h0-Ns^ky-k!Ju4#xhET3mAEhv}MFUdu61zZqxh<FI$?(Ui6utbXQ#A9Mt)Ubq2)>-8bBWq|YD9vbu!TWU39BI(V;IiChkxZVY0VT^udZ4GL7b8aL-Kt1#}(_Vg+8>b1(as|To*z4CXK`!1OQ?Nn8(lxIatPQdQqmhRYvFaDg{3^v!mgYWi?0{e4kUi*b|GlFV1GN;lG`mHy;moim>frr0<P2cXevoMICDd(`<}~0Otr@ji^B4m4xND^3|p+Hl`>z9Y;@oc(|b2A848-=IF1Uv}3;}TD9mcP(i*}d*?gE$H0-|5i7+cE^<mmVTo%D{ILabnVDfpnMitpDYywk<rgxlNffwe!xlg48BDxZJO{YJ@-$501o+yg+BR>#0*V_}!72@FY4~dP;Le0SEBk`ye@)#;C5$w5pMLoU5@{eGR~7|mk$s}NkSP5eW8?vi@Ph9Ic?9ACPUH9pe>5mlV&&wbDws%qWG}u&DIsu+jURaTwuORg1K2~F@kWiD7e?c%En1LAB&f;Ul`9yVC|f}msUeQDU?=4?;vnv*@G*=!ZH5Drp=l!}W7sKlA;3C#fDB!^^gf)#<3FvI`5|cI1ONAT97_gXrS2+(hAqqcl@)KXt4dflL*Dy2&6L|T{WXbsB7D*FC4j`&g&2q@06U!RE{5CiuG5ffja+L=kqeD+P=f3P4H1H5qhT`x$!oo_(NU>d#d^vm<rWH@`=w9LlH!)F^KVC_$^dy(80^5No}c-bbvZa`iC~!_xu?&_)?QAAG&BKV6cCF_n$$Q`B)&6wNjxg(52^dQ{_ELOR%FFU%QrWNJgF}D=G9h(2-cWkdRk|aA{!h<f{aa^Fog`ngJt#@1e47|rnC*r0$MOFfl*@tgpF?=Kc1D-KY^D43W{;WOVj${PEcaAV}vj&E__&8Fp&loYL*V4&`OOha9e{P-;gpE;SG(#7Yp2WRBu~hRLO!kSu!Y)T;jr`8`c^mb)?9341$cFH8<7cTgWhidkden>kc9KeU^|^C@>PL7SsXUt+*v6V?c}eEiWk6j%p3$f}d+fbD#Sq;_#}pD0>HMm=%4!F~p=H^)^@<wD4@pWiYPX&n94Rh9NfP>7ID;zfP)@D*wIT%gF<=a+--Ld`k93;`W1yHIb5cDQcItkyi{nLaL29Q2x%js&JY2#D>R_=5GDy)N>aEx=RG~3wrF@3hko9n|t`V#Ud)3Ffjq!SizJ8(qd9j&p$P#mTVK$p%?_fBWuZB2QwSYxg8<tNSoVg-7koHw>dt=ol-}9OdMXu5+IQfk0}J?5;T}9jh0czV1k+Rmgb%*jI;c1Tfz)P`EEmLF&boNq+u6wAa|n%F6n(_k&&SDit<qfoSx=pLGsM46Rw_T311GVKhS%q;8xW4Djx;nwL4?POBGWmJOinM=F!=7|37Mc?4?m!)5n;SGnLg)ARQ;Ay{-vC=6@EUCc{bNcV;pZ?5qVws3*u=G(4`j(Oq72{dzF;FUV@1_c{h<wQIhUIK42{A^3py33aX3g0||yvWdzHOE)d`mhwBJ?_UTTXPm`Ip>96DPEIk(ENQlu8$v0^(e8cFynJ;97}&izHYN~_jnu*W6i2p@iC6dp$u-b&A0Y=t0_vGH<j8%ag-a%V*tjbXIh|0&^pz4`)l6d8;XZ*ipc1{J;VJ!OLzPHAN1Tj}$?(1X*9gmP{LtsDpZ3AU3v-8c(Am#SaER13%6ZQmt2|AwO&GCbN$KO)AQ{LONsNz1JU$ZChu)3n^%BvUI&j90TSs<I(@Kg-LO)ZHVKa<L(%B%P-~S;Z!MiALpHZqh>s~80$!`e=BMLAXphZ<jC`D#9;INlWsHjCsI#+^A0htR}))~V^s}T;s>1wVqpH9pwD|4bCRcC;UJP-Hk0!W*{T~E^ZVG95e!ZsxYK1)4rpy=Z}U@VR$<~r3Yi^{~<!BS`$-k^(^@C$@Dk}MYr?PJ7Fk&cXd*a=t)`4&bSPcDuVy9WnLe3x%`hG#|x1X)K*p?h19#It_`q1%_O1TJkOn}FF^KoaXapDG0tR0x^pN#UUdY-9DM5I`JwVq7!X>O|Z(iqs@3IkCe%05dRDUAv=SpEWb+tY4O+hUy$dARuOb;eSL|-qFV|7?_s$h+ly!KOjmod|=6RqNWa@K0|RPMw4OG+B4o}#L)jl@VZyWz*T)*{WqClD?rhB9vnz;n-bhMP{AN9w4NCo6@XsC=uZSy19rg!>KZchh?ird{nO?}2;OPf0+nV#Q^n){m44vxdZ=KGRux1)qx9lgok+2XT1XQ{)h0(u3heu@#gy41lFsv{s>zL&ch@C!z_)%Y%!|15N5$*~;KEWxm}v5qMF7{gsVO@=IJ{_FZbaO5V8AEDZX!Fm!FwPO7|UO~;cq-an~1Y9b6ks^=E(|!j2F$Es5=LQWAO*eWiwP1DM6UucrnyW)rS@ESi?}%U3ZG;fqyK)*D2Tv-c<3rDdyd%qBVVbVdli<;?^jlB3=q}#*)7nJtRGz;lLR9?9}20qaP;>+DTDC(bE{0jonyDRM6AVtPDw)x-7(MQUs-F048@rc&MooW@uDphaaH9(ga9zSMGzD)Yok}T@dd68>Ik+{645{f7nwVcwZF_OWL_I-GE=pKhVG4sUvT>&u%0}+isVI&2sy~yXYJCuYQiTbYVMb1x$@S9lGR9$+zT*zpob+>1%uuLA>tb6n0vBi=nF}&ur%b`iev6p?{D1v4Zn5mx&`U$2upGU7*Jf>IQU6JZpRmAlUZlkC%RTJZU4A>O|(D%z(xFUW}@S1kXT+o&>df=pn7`aA~pksa1Jc=O6|Dye&=%8ne%mHqTuKW_MnsCEi`{0@k#Lz%cO>obK(2YZkP=&AM|a7<`#z+?ATA#_dV1p_S7tQFQwlcbq7VClP2|HAViBFYh}OXX}(Qx9bZ|5a^biCzF$03J}0d1n@~%<fu!mFmh%B0qkK|^ryvs-%o|E22#>^2P*^ww`><-**y&4shbr_c<(uo9R?WY>bzyv`U@Q?4!#u?M6KE=58I#0eInYfsrKw~L719&i=MQR4}o_V!zb%?ur8)Y&-)haiIuNU!kv?VHbhU8vfnUdbNB%%T1YqNk7PamKjI^e%<dfWK=aAh{l4Ethh^m!`s-1iJPo>#h%+lYylclfvB%K#vuQ4hx1&tyv;%=C9N=6u3y;(RsJ-4HklMz?AXIBa`yad_L7a}D?2W=*_O5L^9!F>NrPhTm(ZF?G?%ke)MobgQOrpR@1lwj!gxQxe*r5MA<GhX$x|xGzLcvR>=R|E`wB{xFV}V1!sLt4Icpd#-h^W>%^6CzG>y0);mckY?U3j)wZQy8^riN1VM@pqD`(?clhg*v86#K4WP<5<t5p064)|)DuayL5*<YtNUB;_?%cV4U@?H#{>j@;AP4XqXN($oZ#w`x@zgVI+b;6QiL8Ei3$1%V>Ag}t~t$J8rUIS|>6Jb*CP@W~u{$&Iv3;>}z2vmu*rj&8VrKy}croO8Yqx>h304BTFNi9FL{(Iyi)nJS;p@}BH)!%3WS|DxQzr(~yv`tl|wM|GuL*ypLjGr)Kq*ca$?(Ah=rX1S9b0vkfimBz!>SCj!a!e>ToEw6Iu@q+DdGsCIK#jTosXA5<WY0R#Cda8ouq}}|0S)olALlT9$88zX`Zw$TeEGan!*w7XO0I&_@Q(HJy&!^kMwFAx&QhX(%VKo`1#<uX+a;CVyfuL5`RB=8J7fBXdQUfr6p~?ewf5t<D+Fb2yLS4_GkSlH|CqA*6Of(=z;ZWx?%`G#GdO$Rm9xu0>z*|18?bhaf4DTB>>*B(kZ_8k5MI472gL!G|Y|1U|#xBnJ=Y<VEYSnbKuWFrAVU;Q9gb*6uO*WGT8<HPHNML6&+}(PnhFYpsg@z>qV95n{7_U#fgr=zgzrM`P_nLF{UQ?)r0mWmePsB8xz%8ua1D7O}F5Ab_u&`dUG-BZz9fon?pktUOM5mLVCc{O%q5Vea2Ati=TB!sUw8}7o77Lrn&U$>%+ebI*4=sD+jw}Y43qF#;7v$H$Habw3KKhn?*zxMziUGD}FSaC=kIVQhC&EtiLD{JlNY(r!yUT#X5ZHo#5Mx;0Pnr|IXUQJ*>n(l_+{aOt(|wO0-ke#odn2SWq=t>icXc&swDNkl1lP56DBG4ye|YfIWyn52FT-X^pEi(Y7AVOa_W|&BXp+%_cZ+%6Ld|6RE(SET;X4da2)NZo&0N#^GGYdA#V|j;8GD`!!rZoAvwWT)z{Rg}aO)M;5^Rb8|M~xCg_I2PTJXSjBjwOxN2AU_rSdIN73er8ksDvf2-OSatYzVdBlBqqP!D4=_jRY`N`rwEcnyJ)jY=iKxRyl__grE)+S+N)RCLg>e9N<JKUXBSZO{gxUR^Q0xtuM1%+sCWj{%X!Od`NK2j)RqITG%-&<0yVcyQ593N?dm<ThY_jkLC#>;W~C9>_WG_R-@0GR?ez?H>=)UL@)BK#Vlwn|QE^i3Xd&L{1;D)ty=iK*ml_WxNeVFd`;VunGf>Fg_I_?^{NqGbg1f>Go#HnSTlrNlPhn1q5ECVfuQcD~5dTlBG*FyYCdlN1cKRMal4PB#590TLTd5z=~l-`EQSlGv#KenTRobAj@k907rJFb9?csp&Nh!=~m&@feQK0uO>RsBfRE{Aw$vks{F!(^6l7Alg6OC5fiW6eA$`0eCFVB*?XB5>}Ub$>T6FwkkI_pz$ct4hwxt9aUs;hwgfwPP$%)wd;#kXjuqk1I0Ki1hK1KMi=>uv38oQrHtR1Qme26quXh%qh9p!?SiSojf(W6fyznB~77<K>6~VVNiOY(@%f#Uf5WFYHS2Fxf4qS5~*vX&t1$crviNFB9mq$V=l|*N$Tkk>{J-OyzjWAmrF=Pk|PgVFN)dp+_3;ZDy|9y5^I<039Q#I~iGhW7c^6Lie+1v73aNSjar*P9@f`In*=^~ol`1AlZZYGx)hYQcxTpL#zyV-4^EqD*HzhtF@7C*@=w=U9Hu3LKGp`*A9#AhW0UBg8G)GU1GL0?HhbU(}c8{|e)NsZ$G2Z>D!Ny(v1kjYMWYa+avbBMN~RY4>>EG*=HS3HU}VC^SfKB*v3m;qG?(FA$MoC=d^xEF?fIXZ=A;6qb2=@3)=#zfj}-E~0EwJmfETXgXM_B@Hg{uwcOl_aEkvAFScKLB_8!tPM*U!~l={l#xwdqyh#fri^yeJt`)FW<8ADpOTTb81{}wU7>O05@c`HeC*4Zr!VBZ?T&bT6zjIcZa<sY@t$GJOdl&P%tihV|I+9=)s8jWnRv$?x*&3Q#nT-S`1(Ckd&&ep+0XUiF9$=T*j$bP`y8Y+f)nqJRNjf=OF<AB8T?lP%q7~R#-JBm0nkVh;kE>n-S}g9&_uRu6hUW;~zBXWA95p*cG+t$sWBbbLTDI)uI+;Ok9j=Y`&dLGdps`lhMUg#S}_$<ApaG8>{Q2Wz-cW7|93GQUv}V1p&R(vM9)EPpVxX43%1XqBj?;s|AZkN1@;li+_RxH>$GmNF=i0a(=la%%R2RmoKS4JgTWcUsN9Kg(A9OCfytqT#fBy*4Hf$%KGNIn%pO8&)YogM1jmoj5I@e(<1!ahcXitXfUR}uHE7wNJ-yxfh=nDBuG2@fYnc0?|(YllFN;!%8FUn>hG|cNeU6ABu6)aWI<~@YiO7%<7AY`lu#;0BcOGps?uH{R)d2tQ&?lln)jeBjvJsQYSL|*vDTY-xj&Lgq5R9HeON9r$8|tNM%t>a7i;s6(0}t&&KstNn6(|dQ(5Wb)*MV)o!`bN0C>b)Egi08s4gD=Sy7gjs3|@~k#v|>UAW<RqBrlArF3OlED=w4r&T!5t5_q%qxyeZt4##BL|x?MpDex>2h|Bq7Ueo7OLH?`c1tYv{&IY9Co-O@6|!4L7i&>$dABG<{*iaP`YG7eBy0<CxGbuti@}DOfZPm@4g{Y(*BTr)<fAUA`kRgS`-zvy8l@bK8cdi$_6s|~i=CR#Rl%-!YMHn1CB%Mk`%Z{AnQOTiTE?W>kJMZq1=eqIH$y?-26<w+x_X!ytL_;dUDR$jm8a&X62Q1q{6@*<$@@y;Vp!13=1y*<i<YIc)wh4ks2t9CYtmRoRYXL57;myB>ndf{gzF6L6ay<{#`Ij%t=GMUhe=_K1lXHC#d0$6(a@w6zNfK&G&l=&f6b4!x?wazE7ERtl*ZNe|G+)!N&;5^!~^`!q+kp_c{CYbTRc{hWV=X)1cRPoNW%g}=pOF01jxfXI8Rj4mf`+?C-2g00_F@c^En*Gf%uBdW`pTKPsWqJGe^6%He3Wqk*aF8%tbi{7+~t5J+VFj8F5pHffJvF#7(H_Dj9VNG)_xutg8XF<&HM58{P)1xd-+5bgpkoEyE1R_iF3}Fn)|wS90K37v3=>K)*ict_d99GZ0{7N9=rmR-z!acu-MIgVEmsLZvg%Quk|MmI*^34z+h4)+l={q1)IT*%~=!*KSGG4Q@m?>NX-)UikUm5nC0t8=$fk^(njpLF0s4{iCJ?>8#o{XH+mIZVo>ksxMxE{97s4>=UDo`$8ShuAJzENT0H{+BLqRK?yK0xPP&#`u^sD6_~-}A&^{jRkkCQk%Gn1Toz5-Q*c7Qn2#N1DcW#D_KW2*+kAroX6=Xh1G~ejX-o{#%JaqpXpt}yT%Kr%1hEb%-}hS)qOhAk7+@&K3+X3o#B^$LE3=%m5FzNDTfvQciHVUjz?W4?hOI%`RPWqKn{a`fV^9AtmU9?*4YvT6uR7l0359LqzXu0*#>qq6{qk9shicbmBx?WnODWqZg5D!tW&?w6J_5VK1+T985<F$vhmZWfIvqEuOgihyFGxd-6NfGDQV=Vk)`__~&J0Sru#dAmGF=e2OdUI=3xe91VzI3O#=$!DGB7?cU_h<IM@tdl-rkPJy2dGuC@4U3ao7lG#>{W{B;3L`Shs6pUn+RPm6IZ=f?ZpyJWHgb<$1<W`Mi_DuCYSFkAf}rQ_haGANK-ZBt0+Jc!BhoPybEvcXGF4dtVEHp-yQQN1$^VfKFTw&ULd`g!ysi^wnjc1Gr8gpa1^$iCGr&n#<n<YJ_ChSV(Kgk>vw9R7Yj`{N_nVZ3NrPP|5MqNn*e@6ZP^q-Z{H{>nT~Z_4sJ`{Ukse74-LF0Ugc^s|xUaz;+6T)FEcYyio;fo*v1F#8N+Q=15`^#XvyPXqh1cn;9;gZ=!f${r85-EkvsR|D34i<^WCvIYHL~ZXf~~(dJnfu1NKr$XqUt2(ipUFI#XhY?9WoVax)C(D0y2<Jb%GR4r4oGn{qZ&<edd9Xd1TZpHBiLqZb%uTf6i#>70SPQqI|a7!tTp2?pVVYgHUOC#dh_8NHx1{!O(o@{fVay90$t<sFsl5Z3{!>sc$p16-@!080Dgt}rh2FrDDYP`&?a$XxgA6vH2>mPz0N$~4$$XO*0$h-Z)z#YiQ9D%V54_&|sG%9zvW_PJ<IK=Az%&e-{TBd2t?9$S)dF?iby%VNs^J4*ugqS*@S<ax<lz*oCLCeWXvY%KyIJG8F48VG-*{gt$zzyy%QiGdCbhvv+PP>@BebsJxnb;I*CDI;3(Uk)FDim9}351Cq=$v8cV9aGq@_S*Z9BbarCkq_Q8ySuK-Yl%zcK}qj$x{`c>ImDR9LR7Us@f-F<=P+6>>sr*_ZxdZQt`Fj^w~+qEF22Gz*4<XabYH8SF5Ssz?&{=W>Xej7Gu1ZsTl`kZdFnm030@bcAG~yuXT7}R?CI#1<|YlL;T<_?|sj78hj|*!E*J;J)Z>Npq;nq5!N)YzsHWzc-b`k>Au9@AZ0{movDDkVn$W7Eb&d_U7eO5pZ}xGgo?p2$Co55&`+ZBFdBF93D5v1Cf|!O=b=hy2X9?5Iw@;cS9qz*fy-acd6(&zU4dO<M9C<k$0V2C;Bnd0?HyW@&jCVNZvcw3kM!`H$Pz9?=|Mr)Hh)V3M9-r5+h#HSSB|iY^kT4Ekm&Plh_xy>{r#tseem}_TxcQxu%RwWE2vM*9$aL*g_6)s)XKL*0<jzzLE82q<L^*hmtHAV5e;(9>E)VU`s~ZmB7bTMhxPpZu7LR8tw7)By6acGDPr=oO5uh3K{xzlbZ&?^U&#!mp!g5j{$1SkzPwnvOi1`N4g*-@j{P7beT2vZn{lC-LBBr{!p0<7{vKdheLkibrZ8lh7-2&KSmi5SN%+0%G5Df@MoLz^-BWsJi32BR1Oes#S(>1;d-SlxG@FP^m>!yRiR7E7`|RJnYA$BfH?-T4F|84s?yV&#j~BJhEG#V=lsHSSh%GRipq{yT6Z5I+C=Uf2u4Nt0*s`l8WdX^j=G4SzE;KsNu!Fo<m(|8?!#eDS-#xBcycTOvRFVh5FADH2HYF>kq1>IdX8SLOqk!mGDY2()m#RHl3f)hw_>;GWu<vjmXHtVv<-Hf!Fl?0>&M3VjiGlVY-x=BgqRe<$Mo{T24DX4JljCgwBbLcSYGM`v+>YvJGs-td!xY&5B{PD$IfI9rs68I2)t3`t$`@8t*AFAEmi%T(;c#Cly~r}G(*ylNq?}&P#Asu$s!m!EQzBAsZc*ui+`0g<5xYEQiQdc`VjLvYR8xy_Z(bcf8;3}eB9an!WX&l5e1oUKy=nvYw!0iUple)$;kQrZdzkpH=nf*Q><VNOJ#y|>xdWt^c;vBR)H=*w0MuaqGBZbUjb`STU>>LzUV;RA7Zpz)HokTuq=W#bU0fs}cN;MLgAjo8lDj4l(OZj^xhxF65RsI$S>7BCza=C9B>)~!08ju@0Qd8jb=JsfR64m^-#O{k@4&giUpTFD26$9XO1r*|yL(%&oibbP(po_rMv?~{*WBH;PDE78v1u5}C~34@KqhG<=CEqM`MO|oKr!={5boV7-LD`qxKs!T%fWGY900PnEoNIP{j}ayg5!5urKE2`kFN6j=85%Q+xXp5>X!q*P8zj~W#a@)r}u!Vt=_%)eG_-ppZ?pwFSqE`5V1v~9BLX(Q$NV5JCv=h(bjI%J1u#9zw7jV)!L)oxv>J$&`#g|WBMKfy-os0M;V;p=rxN1IY5(irNVS}gT~f#gebQBo`Ev?e5Fy^SpN(6XMQTV$<TU|E>Z@1VJ)G0?Iip+>m12#Q*o2Qpreo_JEp`DY==Ai-PgNU{oNZ|*D5x9!DLg*tIcLJH={0f!mzthrc{n}1FmKNpurUw#>@(Z$hd>NI!fCC!+=48@hB_`MKA|Z2uWiMDG>=qL}Y>_Nu>h>vQ7-&Ml7XDp!6s-z+VygYF&m%KMpF?x58Jn<{)g>VGp+MmFJX2w7tQzL}sxz1)U%o8nh#AS1V12F;_>fNQ85g3ttdcglTJPO3t%9^|4SRR)zb%N|!b{j^O&L=H8;X*&_jjg?5aW=>c(TUF6df9CW#X=wT;|`!?V~dXDY^y2^dTKOrSn4}SJFQMoIi2wJwBFCdADj8TgpWr(v~e>pZ{_X91AOO1Xe=)ILW_TYcY<II;Tvj~g6_)qv*_vA{c6JiIGi04akQM*#M3-1AtIMaJlJ4w)yH*1&{DM}rcPT`J$fnay7@5=n9sB3JOl;}R8oa7B{kAk2!6bw5}<5jEvQTZcHHq%^o14$*aXAx_x@jiIYOBR6rBYlW65F_osJ}%0ayy`d@37xlPhM36pc#ZOg`!L^{ham44<s_ILmADcOgdu9#xA2HVekIZbVMBr+9Xy*RB|p~$YfSY%OmZya@dTCJ_*;k0suX8nW^Uxn5|<I<x@`o*344A_C97oJbb@I*^O|9W8f#)0hX7iwgs?;u$a@S`D}Jk_ibDX(Wols2TWxojp!C%WTJty=rfMJ4TuC{zeIzb7%S`o-IH6wyq#g;Giz2s{M_8Xg(Wr~747jNY^Wp>8KPXlIG%RK4Y8WU;3T0VcaHC7gyHqOZqs~@;ccKk^>*X<Cse+lH&%cY<VZ7>jvgm9=q#?NuwV?{~v{T)xJ<}K?wh`7cjCzEy0k;PT;QhBDRE_0h2G_$Cs(FO8@!~FnI?rOABbPkqz(*0ol6D#l?3cc8*d<aT=67K>!Q`$p6)k1Dz|FB#p)vU0KaIAVUrKOfPz4a^`vR;Ch12UlF|#u3^gwB^6iURWzVJtVD&f+Qpv3$a`^rC+dCO9;WyDI=ZHmn8T8K-o><Q2J(%$41NRuUYVt2Z+sW_!ug=#<a&pwVx_+OzjY-~n0LRH+8XfV&P<Z+qMQ@)h-)Svi~NmqTO4Rnee6|#49dIgwX$kRr;YyMj+8-WrtwGZ-}#$JfD-F`=(b9Lc$gjo8->US&qWOh`Oc9$c(#_hS=xLDiIUW0f@Y`PNCQkcvC6ZUmlFiBBIpaA%K(ih^cu0&rqz|5%-A(!+6mk^ywF5J2zO-~vm6acw=Mn{e59vf;vSRE}tE|&nz?&{>dDxZ06Q7#6Z!WLF|TQ0&GgA4SqspWYp;5b40FLj8<NSw+I<)dWXrs1xL3y00u`K&s|Y>P*!b!0lk7wQ4jN+;Z~pW$q1>R*zX={<69Q}vwS=2n?MIgtx>zaum_ak!acvDk)x0A*gruHR|OUllBKQvS|A%Er4?W0yI22Pp?PdCQJd@R;}lzf?MrgD7tNxfpCamgVZ3v_`^S=yT{~DkNopV*M<uI5>ZVYs5OqXbnBsLg869(x@P262?Q8oE1m;KPXlonR@!Y!dA>8gQ5?$)sQGezJ`U%g<z&jbh<%585brSmJZvtj{oWB8a~*HHCIo8RL7=jH0Y%R;?~rPjZucxmC1rnRJBGmbW%rGP0lao<u->j6U84EXr6mC)G?)JeUn4PAzGNs7>t-vdJE!mv1!{r1~%(-`ZZB3&Oh5b4ZmOGYgTZl&FK!8qhsC7@u=<Kw%7tW(hs(cp8<MiiJ0Flt&@S~@CGIFc!I#OG57YWT)9SOyk5u4=DCkSmxWFvL-h4krO@s{&o(TzhlNIm<|-@;dS6f(J0-w<*|_63tO)pMP0QQ@c3D}JANX!lQGm%-fL4lv9S%-3B@5pW&C>G7Op(9fU?50ihT(jaicUGFt}c~R>7^`c6->XPHGYSU<%0A$mh^x$n+9FH9zs07BLnKgwP!`q@Y<zwy>fqyKCs*Rcu^IYO8m#8v+*v~v=KfjA2dL+nBtZQDfHg}A7qKXp`Rr}E*uf5hoJQ<-Y`;4zOupQ^dc~hBvF=3;TY0D!yqX9WHs&Jh26OtIDMV^81+UJCuGiCEJHa$ODP7<<5Bvd8Ui;_S@?l%LFNr;976I*W)eOv_61LU1H$z1csAcZ<;?;m#AA=$GS1elLrd&VD)JwEDipYYVP&WLx+%M}qoY};g5MH)p(;GHbizP`Xni=U0-Ua!HA<w@#mDXPY=@6Qp|>~HbuHM{Jbk%U#`U_v?x-=>A+>QF?7k2&L*;)NdSkVhx0+g-=WdRm4Co8g?zCP$qiL~tde*iRY?vwUIz37OKs_L-8267P<1=%%4csxQh4v0|SR3as?Y6Y(69i@}k<c^8E7}#fjd@i2J@9^4pSFIec>vTHHuiHZFFyGznBPVPHgp*FnSr4N1AM2$-&_R@QXsZi^gxbFe=aY~@>U6O|C{=-v(XI3?Nb#2L!U12sYkPQ^>k<qVTTiHZnd16ivN;A1Mb)1S3Xt}l33DQSdX8cY%FJKoeF0;W9Zc)MA(n{%{)MHxMHM!=4Osemt95X;g~wXjiz@lNxVN4XuM4JJ}ct`S95C0G;m)iJ<ucHeSxwmRSeC~ymtes{jkdF2G?mD@W_1KzEjZ8-U8a-wkPrI`&d6OL&=i}qM5>XH2el)<Ak0Smq5Ze8M{KInuk><Vd{0;5|L?0J;-X=HEElR60v5jY%NiTV)X+vp5+xT<w6Y_+>f}puUB~}3LZE7E<WNlNLIaKS?Z-+L-Ey0PdS0x*y2UojO<UfoR`M{#L*mzisVB22(w1gYN+&G__M|sK`~aggY-MCo?JduW5W$CuaUJMpVCXT0?GPpw{yod{i8OfUfP?>7DMqpiZgdEtT@0k<M=w*3@cFBf7l56YvOpmp|!@7h<9H2lebJ;9bE8u0Mm)^V8CZ2>bKyof{wr}Vp@yZs~0LAk_tq`QOhTa>Hl+qXt5$i#9Q{Z(w`t+EdrTVZyeqLZ9y7o;xgZKcRn%Wt|(kaqcEh(u9#&^;_k1GM6KHjg!X3sh^S%+*eb85;;$GE?b+ASq&f;jSmV7+&373ZED8~CN%3qXbIAsW!GwLF4j68_vWR3!YxS``W}pR+75-2GVZ4^{#2H4-iV1(??rwT3=R#aF`MCYI)Zb)e6@J;!hM!&S-kp#1mD5w|2hawwL!xDrowV$0Zt*8PQn_IjOPsf~B`6wNrvMMx$!_Yf5zSUp5v{`1Pjy!V^*ACry_u-TyEZjU8ZaIZX-V^*ML38@<E42GSy6ZhjVNcCiXq{5UhCd<0V7<2&Pe&h!8=Gn5g9iee8^7n^`OpdT&&d>gH#guC`7v(Up3Wk16y=xzKn7I<ph96mpb$d<J()ZOGepP32l2VgepT((f;B5i#-=hd}YpA=2QN7p7bOkv@a6*NC_)4xG4gZ0X()z3GdIsmi1f<8WWbG$0Xp$P-Ar3b;0QC#`vyLdmtE^a87e1z+C!Q>^l%_VSI#a3f}>>uRS@Qo2ddVz_Qz{sIXbr7#GnBbb$-=46;{leo_)i{yGy{R`Lr8<^OG(A5<eaVytUl`Z+J|ngRO0cojeb2Z?6qX21Ezk6TwtT-ZMuDpf0DP|~PM#0}FFwyluK<4<rbJk<_wcaO<Zc?q_<4h4Q-AX$;XP#cxhM7IrpyVxg;CSm04p&3><TUh`C)JnmiTdVm&wGHpL0qPPcbiG0JlI~pWYoQ9*!zh=`Vtbm$?#7-f8Kj;rIfD`Ic23RuXt-@#r=U&S3Q~X0Wo}bTx7ca{e6p<n^oL50w;pv`Mzn!&u5P)@PGSK&T!_9I<%Sjuv`xF#=9y6j<*H-RvK9JP;B`GwN85Lutqc0_8INGTtvOw9ld8tUHjLa0dCZ>Zay(0kgE(S{{C>J*-*tI}%cS{4L9C5X=1--Lux%>|<|E^-WKvTNlyoSh#LSn5W6S|eACa(C&}3T!-jX5~GZanE*ZELey`gFHYf7?}#ZCD<zjzHcDsR7??$6Mg^T%HEaTOX24U}?6LdJ$2+8IG_+}G6@e#!>~S~?Mao;x`+TWbp=(8tU8S&*<1Bo+gs)B-zQ?+9NR3aACq+IJ}n&7+ybMlV20{aQgMa1kLZfH7;9kQrM9w1PE3-7j!*O&qDPooP-=iyDQPbCK_%X`0j^K|DriL32cUf%vW5x8WENDaFMX7Sr%M7=kvW;|L|R{wzfgx;66>JrnlsN3i^bU$A;Zh1fIz91npEIwRUx1bVsJC#?SpHY$-bbnLB#1%vW?9N`Sa4PSda>i(6asVxbK$aK_qkE01HizT};vt!kqmsvU}TAmCTjoN%5TH}^1+W0}=MnEQ*vx;-eO|}G+*kT}@T$@=$yFu!{G8*-)$g;G<I%JgraV1*2y(@mzSayad7dhcaVlYY;W1eF*{=9O>G=N3^823I>*d+%VCkx-W9@YClwCI=HpSW=#g7}V^oWSZtaAA=Yc6zzJ)QO;HYND%{TIfIv*#v$uC4bTqOR`8n8jyBtJZH&z>MlQ_Sl)QfL2J_kd@KY_xpVAPQR5V*SpN<;%<12BmA;1X*TKx+mnPMZ8pww5_%2@ZiLg8Y@Tcf3P5=?ow8crr<Yntz!>(`@72*`e)$t<qB4=0fM16b&a3bx6=8$4f&!NP83L>_M)QN~x2`za(e-lC&!=c-iOLKspb@<%)*FT*}p%^odG~<YneND@2p~n^QF&{(T_|ajJjy7070m|-zoYc=@vo0+kVaK?wGVHJ6KVawQSlpy!6HP|fA~0jzyzC=df$${!u(qN02z%KODmy%CYC%x;w*Wpzt{~nT;99Z0NzBD%fpT~pBv+b=taYTDU9cds?ST%r))nD@rk22IM>K+x!hO{>IL57vp1|guZyQ<B1AOaY@W2~3=#FRv**iMJSiG#S2XvxBI|FB|t{m~YK>s_4$X4tIU%0*PHiBji&NGO_LB=m8vs-Ys4hvpDhv9@|xYYx>b6R+`GyBZ{%edYLnw0`tgxOG);v+Or9ta-3Ct`V6oIg&nNS-buEhC4rEr6c>7=B2#Y1JO-VHtBpq7ve~;R6b};37-lkZL+G%s>d^$#F|{78F)%gGTx}8p-t^63NYq;_#>yd)Z(Z5`jpwJ8W2YIItRn{hk0#*vXb#$|O@JvUhIcmf_Y6W|)N-egQ=SA_5TtA%IrO?xwx{I;9a*)r-`AVwilnsL<QT+T32y-z|3UdFz$idJ0}2ASVDk*2?qv2guWLAdhpN%BePE;i9F=GEN4Qy#vwPr2`DMgBfC;1m1yMuv8(Pg*$tZ97b>v(?Z6HVJUbV>Q>8<zrsb!qS*H>Cb;-0qp6fa#({+0eF3up3;RzO7Z)NT6fiu*Xu!dP3WxE@{4xz-SZJVNGZr2$$abbyTzDX+XxYGIg%mH#X%X`QjHB>^1LL)8{isZ})9D<&gmqa?3=x>)oAOV*&;o?X>?c?{P7H5T9K?{E7$%6R!R2|FFJ8>Pq<HC4-Y#h6l~l0Z7OW*k1va?I-W1)uVPq~DiW8g}mIH6!>O==EEVkmXDl!^g1|RIUXnD(_+^p@(_GL=#(QlEJ;917l4q(7!Z&f^&4&yBh6;-+BbYlgLk&*N_<kmqw{-wn!GhO=JpxXxyk`Ilo!Lc#p`-k_C8(In~TuC?5;o8d$_Lv+#HMSF=P)Cf~oU}tDI^eRvY}(;IU*I~vKe$KSG>%C>Y#zR1YV5XcAE>r5%8*PZEEK}KvPR^N$-lwT0rsFy`2+I@lWNEn7Z@TDk<$b!Mlm&1-16l1Ytcoun^)~F-U%#d-y%@SQf+Hk`o%0s76paX4oXHhc4BFycCl;`mKhJo+wN#TtD5e_Kt_5bQU`ZqeKN2!P4o=fy@AZpdo-dU5o-OkEeq*r>Xk{FNi5|03=6?F&|0aDHeL3Co$Y5m!#a=cx;!%*P|Zk8>dlFzd9Rt!THRZHYK8K5ISu406V%wsSt~OUB`U3U_R;Gj`t{K!7}~1ZuAM7mdLS9t;SQH|smcK}K>Z25n$aoQ=@phh)<;%_RGxh#6oe=furE<vlxVAZbui09B2pD?_g>wa@zFt!`*fh(i0aA@x7;=gin~52sE$*rx|%AI&g50qjz%L>wjw*JPZUb2p$egOvRi9PNp`8|J6BBn4|cYY`-F6@b+z+!FEuiCBOHtZp-`T=y{>c-C77Q|>dq{ezj;b8(G`2vXK98L$fR3a9o4#vQk^qiH6a443ZDrdJQh_3qIM+%0pS*8VMd6^RXr&$qt)q<r(#MeRTH6(D?kK<(!nu+%0_pxBc4s38sn@XAF|PSY6k#5Jl%>%WrJIO>^AkhT_mLwu*hy9YTB#3S9qI<1R!A|YHYguXHHYSH2RY~UALx>RMC2SJT17fFi<8WHF#0oh|FUdK}L8)jvWlMHfi)XA@fe5QI_m7^I1^~GBrxI7pzUnky?BgjwxKeTV~Vt*5t(A{oAn&WPAXHv%ksf{}Ly6$CsF$DmGjC965kNLH?G)KunCOY22}t5~FA2P@gd`=Cz55N+T71M<Ig;tg(1t0!PlMxdzx@!2O$)Ous`VEocfZPMswLm^fz)oNu8-iIxq4F4*VVzi>`)_s&_SEB{+gqZ(WrnQ`leK{el;#fj~nf$Q^C2XH_wV*c$~DN_QeN=WKuH8G%2Wf~YBidC7k6vD&-|0WkE>RL6sW5xX%oc~Lss}M<&O@)#&qWUDE4x8nM?xgWmuYDTxca|Rx?B%7hF*VeX)vm8<b8^32bEzz(+InwM#z`I9_CJ(p2_*D%`v1pv5FW?w#9b#FNU;afz0Y@$lNAC{b$}}OIiRW`5}nDjQeEAus#RTCE@ijF069f;83aLM-{)BsLXoxm)?_l7HWf|lrfpM2(Vj8Bn`*{MNBRlJp9{HNV@eyC+rk*FXD#|~;Hr>-Xiq2gyIpht@>$UhJ0YN%+H@1j^c;HAkr9kuUUHor#38$N(I~SEf%+ZWWxf0_OJ#P`x!Gh@K|sTDL_nOp2JCygCMVrS5s?z>Ux!b<S8gLP<v;bNa;51_lN4@&&uXT3%AseUPAT*jZAqi=a%7QY%ax8%LdmgD58E}X<TUcx)3$Y)2c8y|x;||n`#WV~FYp}4jaZh6#wRCm1mOs-2rxRJX5h|d71sDkXa_dWu3HnBsaB|hLK%;O>R`*0J3~IGfC~D|s|k<~1x7})1%>KL281nD)0x#!4b?X@jqW7l1TuF96biwy99ON(nkotfNeiOGGIe)Hd{X?;Sat|2DNjVAuG<wmnnv@ka805Pqfxad&%))#nAxf(qI!)$qxcnrT{{*j99R7kKm-X99yb9jetr>4Lc|Kk+3n4<C*@*qt%-O(obMjFj8yGx@6joZsjWb|6_Ar^{?}9rI#y!3@V&9h;wafAZ!qK`G=8W%eTL{zL-^E$=+F&cw(OfZA405l-a~YdmnQ_thzzuvSJNR$bGY^L#7LgFl(a8-u1w8GSXEnbmWZl8c1WALe<^b<Gr<Kg{GC-;m??KI2bKGJQ>?`M8RMhP^F4{WuS+U<QmLUH|4}aEkw~PCQ+ps2z^r_eE&FMKM?JFts^E_PopGLXR_k)kscCmFLH_GM#+Po#0ipl(QZxCdq#XTX-{krO^tJ6qAx1}W+<R~D?wGP-C32=xEc03R)A%1k&7WRnnB@QXK!D%|k1)RT3>JJ$DcPaVf2N+P-D)k}Im)iM&_>e=>Y$fEIJskkvW?5jB*myk{bj8x4eYq?5d`O!fTaAV{hLaWs{N3Bx|2wh1b;VEEtJ2#=C3hJE^F!kyNo@#kM9@tt2@QdRFlt^s6oa2@+r)CV5a<(W?F0uCpAG*!ODU@{nKqZo&4JT4lUJtuY9fFT|(OP*L_KHeLH{tZcVmfRUx#n3<UhE=LUcoH;`^$?`76H#&Jdm0IQd8R?;?c?4|6d&S#n_E5W$=PE19m;Rme(sDwIKZ2$s;FaQt|4o4(1iBKdGV;n{Ve-wd86ABYVi^5i9l42?dBS--UhF|~$27mwo0I~Q;6NEL%^z+N`F37zh<{7KXi)D3a=tHmXV&-5Wg|3d=iJed8sPaijFIf?D8lT_s8xOG#oiIrd@{L2xym#Fr0Yq3kBGxfWfTnyxp%*O)+*+29`8Ce7D%!Vi6usSF)s|4@Ys#uIUs>kQJW&%=`ymhr3*z#IDMDnW&A;>dMIxFGGIu+G@$9&Yr%S1WLZFxAL23Y!YF)cmDUeV%sr@H|Pr?VsIu2>TX5-VELzJ=a7{j{)s>Qdzgt-~MTJ)&(a>-ZxBgvP}uHm;=14k3{SkD`n3ZTQP^awW;25#$n&ip#uWm|^uRFB@FHWrLwdj<WpNxW&lO*)u6yaAE$u%_qOTYp)V4l?+*M=%Sje#Vs>QXa%76yi`f8m*2#6nhwVo38mzYCYyJIBgw9XXWF!jC3z*5G2K`OTP?lu~`~Iyy^gKHbaje)=m5TNT@a+*+CtR9ocaeY<u241|8F-hO9pd-U5!*mHQ`ZvB^D>^bkU0Q4XYHW^9k*pYggY2^fLwB!SNs;px~x064CXmlnG1a=u+fbTMH(XtsyN?%iGjNcA)A%3>NPYOhjm4t3!ndv5H^c>uNWn3Hz5RW%xN1zG}^I*qzf?4kk#F}~qJ5v)3SClz2zPN=ZnvIq<L{pl`e2Wlnc`vCKYPF37U$huR>+0kNWRN57|H4HGqo!iOUv~1nRu=h1YzobgpTDeA01yn6pimWjVn~$d6o+5ZNGRC{|DJr}K{-?E7<Shd;u&-n>Zmt3e#pw(Ect>N&elOU40juq81vSEClMl5$&HIgYWTbxjaVFA4oxcdSImo!BJqZkeu5e@vG-A|cBa3c&!Zsqzk))>pB|8lze-Pyn01<rzM8k<x8-chH%h==t0l4d)ssLNwp%&%)44jJa?J}^{P}sU%v9w)>g1g!K2waO-Vo+iBbJc0~otJ+jREiW=h>dJl+fY7PEEtANB{uR%RYsz`lZSG~2zQELl})C#$m6}bzg09=E-or|JEc_PkWzC=I^QZH3eYTO)!cRJu=)R3W4aqfRZ14#EkBD(6{+>sU&4BjlA%6zE=A>}T!0eysser>;z++Go<A?DJ(y|AX44^YU;!(h6NPy<;VEOXFgp8ukF!5PGt~<Rnn_miGqNlw90MY;wiqJ*W^BgsDbW)bj7X+JINsdP=N>7bLA%^jM^4e0{3Zp19<m09p3uMs7jn;)c(!IjKQDwYzFtz_xCXGi-`DReza(B7?L%$MSMOWd&-(rZI?0|n4V!SsqIl#0%+HF5Fr(ok7v1v?k{|uvo1={ioJ7wH<aI;RQR`(+68M_1KziYk{k+9Dl4B|zxaVhQg3TTmsRIcOk7=h>S_fsgp$a-aO;GPaTf9x-`u&P2@*N)3D3Yy*rZE<~13wr+j5^NIPE_$kkw5E*rmaZyo4*N&YKTk82e}<YeuK&zpWF5(t5;4cj`YK_Rpuje{kvJ{F3Mbv<-i69niUUk{Bbh+o%3c0Tv^fM9#rs*wr9|{aPqpVH0cMK{4e;(RL?-)Q#<*Y7t5st6BS<y?nFwbbd(KZ>`8mqo{#Wr&v|pz-OGja4qZnbrz3-dfYfci!fd*s0M*Mt=%?nxThkrGEm{X%ftanO%J$9`c{v`W=vCqC<uNPoI>-h1SSuDq#6Jl^iZ7ioPcJEeMJNtfBt+Y&GhPZ0AE1z$6ZN3AcBYBSh9e4K+)c=%_A7l(nnf@#Z#osXZZ12L4vVDj)gIMA4T$5N1AmZF*|6MX!?<rm!-ZS&G7pV;hZG9!GP%Rt%qc(d@#h9tyC!#%LMX_p1J<EiCWB`zy=Cl$LAzfr`i=Shomp_MCNhuBVk5YT#++`78uvg7-?whTA?p#nMdl)8&+*+7Q@0U1jeMO=CpsEMG=tqfQV9#YgO($V1_EVuvV)<%u)=S4Tdk?xL*>k4K)I7qj2jaJT48T+<ec65H2pTsCPki>y>mH$ybOI+;xykMo3YwPLclylcw_Y{^h;DixVW0g^Y6=R<Z7Vb12#RD?w~J7r!!pDWm@H;hF-zB)rlS4Xu~ro=Y_feEFGD0aBAkD#K0}pNjLapdwJ<1T<XS7D!jthLz!Zq3_`Sw4>89ag{LysXC&eah$!Pc5)TQ+eVvLwWk4559YKn<WIH?LC@7eUr*S|HNx1^g{Vd)}YCvC+%CN(2q5mA}01x}=uGHw7i+neMbSRCk67k+upVB8K4nb`(%5oSkrCO#dHs=v5an*&0;NhWeb`m(CIDoC@5NyM=y~!6z;5C-4<Ru^zHQ3PMmXu_=RZzMynD26tWM<g@wDp>x_ZZg1bq+#Ux@n%U>?Hv63ka=%=dXC?*J@r>nrd{S^O7S^gkZdn%G~M=<2HW7ZWEFloPZ=@STuaw9xvMiI_W9yZGKs_qgi(WhkE&irK}ao+P$5Xf7tX`e@!9@M}Iz8KfLg<#aUU8xOeeo-;J$h2Q(CJ)LNY{>TZErgb3!nT|d=TYbx6V2nC)SMOk?4CaIEsAzf0Q5SfxwuNnMO&W`BB#bQDgrgDyRqc%~@-0RTZP=YD^2HF{Jg#2|(ZOv;!U@S|nP_F6ra1F@;rNfWO5L+_?cYRw=ELRi^_>PdUT*Xm`uMpa+;fI45!Q{u31q^B&Li}9o&*+I|%4|5b&x`~kTC`?QaDQuqCTn6l%Os3)8T{{V;a}LXZ=OF{%x1yGo&+)#I?%GPqT(K`zb$*(oy)UwfN_y01W0!m4Whu=X-Bh8KXa8~EW>D>5)8jAX*BM7Z9NPJEr=v|FQUDPuWpuxAGgXz$t{bl$s^{2b%D7#owtgWt5<5uko}4_NFPcZ#8!>;=@aqw6F#1zlcyZYaNdo>K##`hh9=KD;0L}(2NRuyTMlubbeUJg8lPneL&9wPu2F7_)iMk>rRXFoFqSd}FZKp#K+@AK2JKbvGNbJ6$7x`EiYfl>^Cs!*qP8N75F1~tUwV0zFfob_a#81Di`Cl~x2M#*-T#%)6_&*q(3J)pxg55%oap(j<)puRYEB}s*Fz@cmTnQRlMDrGxEfa`GtOi)T<!MQv>=A1sRW?b4qNf_bmkN%8lr`OjUCih>mgwRa;`Yh3no>Ek0!7-1J;3gfB6CEj8tu}tXzUdwXG~^h^RiuB?`$(%q}eBxPFC1zI6l>-&I;_ICWV1`4>N8L@S^O5RqqA%hS}BB$|0s&zSz*WB~KQ3Pr^Yy#IDMMVG>eCh^$~j@o~lPIJXsD?WV%%S7G=>&s{NB9l_4qW8N+*>6(p$En^#%FX9XPYq0~A&f}G%7I)LNWJ0I#O2}wr-WQmA)<>50nZRQ%6I(w-h?=sTv}`OI72=ueL&PBaep->Pk2jWV<>BAnV{r9n&l8X70tQU`PMWTYi0J>kLrW9nkk{3+g-VER<D$!srelwQ?&`0@sQ1<GE%&afl@APxJBB(&F_bp9L=D~WixITFKx(d{~+x*Hc|eW_jSQLn(o|NJ6kYZ5uG_xsBGrzx-17N0)jJ=!jrYjak)<`b@gKp5XfPEi7L+R-h-}EeJAcA{RX&Kk)3y#aN)!zK}d+1ZUAhSI72g;dM>QzVE+qzi!NJA3JDtNG2@U$tER;|G82NHo_E6LZ89A7JSSLo{rO8g)@D|$Qq3BWUZGzFCzyH$e_!6B(w`Gp{Wl{9sI0W&frO!N9x*=FpA0o#_I~eJU*@qwn%@iPXD0Cj;GP*F_sap2M_-U>munmGgiEp$>QehVLqB#kP{pJ0iF6t5ha1M0=Y$f-goTBzlaMTCllsEWD2B8M)e5#Wdf|r71S0cApcB2~Z0hpcw@4`_&gPsxI?V_XI3|<bN5=eU)e2VesW(z*Gj5){d);*JIav8~6+#))O%tGSF;OHuEO8IYZs(mE<0x8rh;D$t5@WN|n0d9yz%;2&DS27OD%`JH4N8s+8<|6yngw5!;rUG_7PO`+ALLU8I8R!T7a%c)<^+Y_$^I0-FirK!4FKkuY-a<B?z{8$tmwVSh{Ow~4J*u>mQ|JjOi-MIcp}$w^@ZRgXfRfYfmM^1;Di7SX1mO+?Z5&*7VqFT^B{>yOWZz&ZQTpsG<%wbRDr*V_=o@%^4{O#Zz_*W&@qVOFb;NXBCEAL<=-?eL6+sNEsNh|<BzaEXtaLK!ZxEhDT3-p^q^#Poz;Y09C?C2rhL^RH3>Npk80e+?A*4j-as;vB>E@(jwM}q7m2y?0Y|=;_EdwrjdUO>CU5|@azJ7rOwKj>YA-o1ce!MgOqtd%?r%3>&}vOnXT_qfIL)a^A^_cR%0a|UXG@z^p#BAsy-`z<^p1&*V&D~mRA8IZf2nrwAt7=W4lhgoUdj`#wvd5aWZJ@{usbs@JT#<PMJ!Se#MILKL1Qs;6l&|pot`C|g%+M<b*5+!u{jO=-q7AjB^r{xgzGTR8U&zW$rpo!;-{$XfHb9Wpn#G!yhF<&g9Y@OG+k$cHpT=u5&9fI_Pa%F4|K+uvNj-u6V9W|0=#`zhSIMrn70+%6ObkCHTouDGVm8rDe$8rhfR3cJJ6y?A^p2D=f}eCjghvr0YU6&aHa^^35_W_>D9j<`$LqU19jR4Df$IH2PP`5F@ql9LI61`_gE$;@U)ToGGpAz*bEP+XkqQ}S+51`6+q#`U_&eW-t8P`AC72nAqxcB`9hUI%>qHM9EEuNr!Pi(vUj<X<=Yy>{B&%nvXg$i%e8>w3aS7I3diFptPWCXhJVAryP4OWK0tDKlbCQ+zmgb4HYyCnZ}Q(xT@T8v=_A+QJSqsdaTRaU5AgGF)X{i!<$*LT6g8IKo2}O~B@sdp-zq&iTo-vvsNhTfrAV;~s{1Gl=9ky~$&5d`Ant}`P8#62*h4WHD!@M6%HkqK2-Z2~GUktehLAX44Ba)*wPFe>)pOvAJ=M{J#wAkrkrrYlo<Q=v1(>}IF=|CJ!KhM^;Ug0J?%Divb9Nz|cajvAdr`lpLee6vLz1YzRu4wn!n`s1e)o)Gdl5mUNKnNdPw3i5X(D1|N5!5fDpXU&B953cm6xEsX+@Y!Hey~RW9ZuMkkh@a&^_32nR={&lJ;KN#2GmkP}`*W#ek>Cv^HG{Ff-y3@Vm1)w;D{tWDW+3r9%Zi)Sn#St#*<NUO%NSXl6tb)0Tja1tZBeHenHf+c#}=_q|vHH$m`?b}TS;Vq))p+{ozhtVS&7CJRFmgNnA^sGWsdLhBA-BVP5!bcQ^+WE}~|8_D38SQRty4SL}ql@IXT2c-boh?o}eRQOUB3?IDR+ye|*;dDXza@XQ*t!FWQjR=JH8Qkh#Rr7@@$U9~nT5TjjevG(^G2Y>eFl)p!?+Z>8;1$Nfm&yMUkDo<V`*64_?=V%>$g2Rha?<xSDD8Z|9N|T~Ugl!&*6sS-5CaB<aea)n<3ms;3;F47%Qi44IvMFpkNtqYXqV;w%t=sYc)pM-RQ7I9RNdkzMAp_xDC)7v+D5ME2S$~E`48`dB(6mw+ldB=02?cINn04evQjI`8n19GjY`Y`mO-Ih*SxX?L~crc3G}2ZQFp-Vq79`BmDLH*wrY_@Kq%uh92`Y2T6AdPPhAZ^`Mv4e*&|w);wX6drx9XHJ+umK$s&kvg0P5z7|3Gy4-NhIHrM`8CXWrQF%ulWD3V1UjZt1bcCdi_L94hFA%BK1LzLhDUVzAoQDsz1H@*Eyq@S2nJnZckS8a%qey!Zz(wPnLNmvGD&fRY_G4<H_!oJljzxscaWk{?;lj-Jc2SexDnM-q!Vf`kuQawe=;s<)hOKUSidgWLnki2;ZKs9u*dunEY_L91FY{P30-C>>u7~a`SgE9B4=G}5gmBy%yOb~v6XYBv=naU@B2c;TWo<$(Lml9Iqd7OqJt2tDIdC`I%K#Y{(*m#$vdDlwp#)}~C(@nPzd$QVA{C3o2d}-=|oPlRY_wfZV{HAp-PLfJTH|wTjtUc#woJ_-8h55`Jp=L?0D+sqXSa;wY=n^3c4ma~S*f~7*{~}-cycJ2R6>os<*ARbLKy`3pmPcIYVp#=LQaFh($GK!yk1$DbuxjW>wk@>CvO;#MZ;HZJr%8bjr75>t(lR9mkHRJT^eQ)?0FUl1&T8i<P~}%XapdZo1<rplNToCp>R~$M?IS)qA>){>ESD>`u}J_d7knc_H2d=Wdi3*LDqLM%fPmll#p;DpA=VBmCh4^FKYsCdp(;yg%io#|exjj26VcXw*{(|2qYoac;<HEOo{9ovs)qN0^TMgov*cyPLs(jYHwaq9RdbWDav^IH>u;P3$?ilv0a&+}uz}fBPGQ=L4lPg%2?IZ9F%u3qi;KDcXVYO)P#6Kxf<On>kYoqw78=e3isBeFmv+t#-0FW`1$e@CZWctq?Nfm$Qosk6HTsX}Nj@>qb`<7$C9v~;<S?7dNTRMO2r!FhVbBms%xKK>M{GXCN1Vyg@n#(Y7-RBx3PA-<=ML|^80&3VL5{D<h{(V*bKspqyJ7_kS%i3{Q_8&=YecHhQI<uTi>5e;g4ZRH+@Z`AbyAJ#h|g1wa!(cGx+Xv8Pcae|2Q@JCzK*4a2F>CytDA?AfoZf2+<f7Qv^J=X>381Hw$l<#eNKpYxZs3JURe6$&r_a0dF-tZ4QZnK!q*JtUNaglH^oD(uTkCemPAz`F*bV`bHx2N?;Ig^Xt@MbaH1X11jHEqFzUX<CeP1ULBujfHp`C31%%0PFU{gX54O;h{(0VdQ|ak)U7>m{1+IzMzJD=02W+;3U?~Hv`YHe?gM;t7Z6m{Gi6tKtHzJnF7GjV6WR`Mb?1#bKQ`!2{>m8F+E@uDXOI7foTvmtmf>FXaU=o63Yh`-|4GLo=^uIa<X=jE>B7qwNhAFaXlaDIv0hHyM9Eo}Qjo||SEq=?z+Nf4=B|Io|lVKj^7zaKsnF}PnG(<h8!u))Y<2Q$ln24Q5=a&!WPj&R2Xsl2Ed|4wYzbD9IiwQ6r!K14ej_nl-&Di9xZi_|``y87($SF&JEB5|o!H@);dy=hP6Xan@Q}SbaOE!>%1pjp!dnv9C8ce?9{DX8zPSVpuxCJC`;hT;<({J>S-(aNvACGgQKqt=8^>f05=Rib+J=|NHkcS!r-w>lmZ6DE|&{QgYs2r{SwSsy;Gf7n*VNc-o-&n}Nn+0(yR0wPU=aH1B$;BF@^-W51MYZh$fZ~}cJn+%4r{#$9^pVHRGlkm=N5@|P^DTB@bx1tA6h;UH5OB9f7nTxVp)Xm)i8X>_-qE?&^6drKOD$oWYv`>3+(JPnF&CnwbnaF#n~$bY4Gv?vri5sO<&E#QnE(0sc|jjU1E<Cj%`>!uo>EuXLA-#FR?mK!;eT@KlR<7_9jus+PY=RUly`PE4Z}o4oP@r6fvW>^91P|cqUzuR+W)9go?jJm+D80ds!U-#*I@6fA)v{mD<EP<uo_V60mnK8ipfUIH@9AfG+N`Pyrwp+-DhZ(I*~QKW+sC2)_7uTqTHlVkAK<O7`3Q(1(GeZm`kl+1NHJN)&dA9cQajh-3nX63__kn%_enK_1wRmW~ifIId^`yk15ctznCe>;60v-S0%N0UC@9X{_ztu4#O+_YoxQt>io@thKEN)je60*L0qQJE@kU9^nlKc_?~yfwZpiNy{P=tx2{Z3d=}`^<3w_flfiIBY${WTDZ&W3j%wS}*SHLw-155g;r5g)$Dy_NkUV#O2z&&n_@bRD@9e(f4-BEEKgt3j7^X?%7@x`7I{NFcQm;my0dE=@o9O!h0F4N^ytL;<1mY3wdkOy}t5(Wwsnm6yTgBr;P!Lq|d(^#_tp!2Mbty5uDk9FQyMavM?%Fd#u(3SMd@M8-=c6wD9^6R~{OHA^FXB01je|E{7>W~*)H~zG|4vBqZXOn8sW78;8wIh(@tL|}C}bzwQVR+dYje*MQE`=gdvG^jaY&I%HXWUZda(p^stHg*0NLEe_GkvYgMU1FQhNtE_QQZ4D5yp^w?Kpi-b59C9);WppVWdhfken3ax8~zrk)U#At&9iXATph|4h&`pxkO@!nfeQ$Ce$Ig$g6~KjJ2wPbd_H38{U}g_&l2YyATDN5~!0XIbp>H5(q@UvD}+&PypUY`ZalG!V~tjbJ*W9>ZR_z{QGTXJeOP$W;2cEQ_y76<U>lDYl-ej1QN$`)J-d@=Pg0zkVOJt)Uk<-)bPD5l=RjlXgYAPpF^N*7Ed#4L#&DaFdets72PJzzkhEEaJ>vz!>8r{9ZIgl~(?^iV$Mz85Etk+MD!9^9w^b3SZuhQmvdJw6XJ)sRexFVYp?qIJ@H{14c>Ak}8ah(ikl8QVL=2XwwF6dvi(+^EOLyH97;v>Cx4ywgzJN&M^!89bh2T*5w-RA!jd_J0-U^8rz$n(~gB)5hxX7T%?(6sa7KtC6dp&FyM6*YAmCAYVdIc>tB@eQ*f}&pP;rHoEusO>!5i$=1dicn5j&FahTiOddTlAoQq<)d+GsDhB)V6RAeZj00Li34sD?IeDj@$KdvV|SDw+jF*`*^%vx8HaAz;+H&e^#4Cp}ihkrl`wG?_n^2k>bt*-HU&BK6d>Q%eyrT)5iW@;xvX+zss#hIBAIwlI3VYb9ID@`YoZ4whrhw>!u6;E`>_aJ77UMHN<#@MGLCtRW?ntYZ!OHlScCIl8~W?rtbL6)Y1n*^saAN?`62EIgv4IFvwXT@~0u*EgNe_`8;2b~2vEx<wLqFQ(dST|YNT+CW-Q7ofOQlxHxCxKun<sd>nL=zct?TP$Cv<+`qWPZ{zO-ji#IX!@UYbHektn1BHyr;$WqT!ShtmXSCOl>c@yQr~UsC1B}K~6nO18qL68#D>^@T#%y$Rl6f%tOiuKbk!UEejOB{y8L;X$kTDhj*ix?@o?qz`$~`u8@G6JII>51Hg@g*-Y$%VT)l}SOIw+kNtv7i-y*8y2nr~Eu;Lpf!5y<ctbJZEF)d2&kC!w-@&|8Hf!u-;VIpQVrMo7%JVt%UiGT5PdWd5_cDf-BY#uC1IY;hw;l6O7AGMrDAxcnUi6XyK`qAE1L*ibP9peg$oT996x!!x&68PC;{cfIJJhl9ZU__hBr8f%x{f_ty}8G*cADN}eu`R$bmv;ofQ^|~wDi@fVClHa!-SVz4q8Q#LnY(}kd31tGQgUd<S>$Na!5a0T3z>|<n;s)jg7-S?nn#$XiZL0DwKZ&$^%K|&IJo5^x2d|pSmZ6{Q#1?NkW>C1Qn<Jy+BDEGgkxGGKp0@#B}@3NGyF^`5+Zski6Nba5>#2j(ZU7fpEUkLscM|sN)paWfz}QhJbP82T5#{f$);?s5Q+vakaJ@Fb>wD7lWAyj!UEbBsa6cTv?s|joSQYc}-zhcT6;nmNwlM(aF&$4mVRu=<pgmM-juY%>P4r=6{}Zg4WVbE_5F`@5l;tfx=$;maso*X#<iLd=@+iC8aCUbFRvo|0~Lzpl@g-fd#`6cGCe9z!`$p$O`?$rD<&VHUDvZ7u1(5H7h$8r89BNem^+KVI@yn%s>wH@(B0F*7F3&!EfDNmO(lPnLM>tvX%$YWPO7gWZB>Q<VmTgw&Adxp4tHrlEa**fxsu;G^CFyI)>8R)xG6DTsR4r=irdH%c0Fm6<#2spMJGua0hU8KsmwCusOyNtclA<l4)B^MR$fvzrG;O<LB*cxzX@JRG+c$2R$+`O~>hM>Ig*PO^WKdv3Cp-0O~XYuC<X*rdt+KIJ@oS3>Xw|qe>H|SVu2&I>-euH!W<@7Y?DOFXhPo8rrHq4vcYwp`m$fmWAX#@Dd0YT-j>drdt}RP+epgbHiYOI&y;v%o;cMmR+Xo&n>e9c(aHPP#>KaMcj(iLB)Awscc&biqkhW1a^9xSWL)T3p^MBrFE1*#@ys)H+Q;n=jmFm*-ryjI$80l!xv|bw7Xr1Z)F<NOJ0N!HMkxbhS<g49H<Hqe47F8cKG$>b5p^$gh30TVlfW=AnF@>(rhJGS;%S54UZV`K^g1Fator8PVihNFbE>#!5pdfj3~Ves;eXf@u1}8pp&r?!*szlO!JS0g;b^|L)+n&*$+AC_<s=#*FZi!3XB>E&hX7cu6|K4;nN#c|99aT>v>HQA?<$wJ3;=ieFzWp{I3-VHO8Q9idE-trGRm}Ag@^~4U#-)*uq9@b7z`PA9lw*f$I~>!dxWA<iUdN07M!<RJ+&{LzM`=iY_=!-AVpwLm_q+%_qI2G2o~64Ajy@6DFkNJLIilcdLQoU@zO9n9oQ#rzJ1nUv9cq($+Sh05qx`Lia^2)8gvDB3dF&MoixU%bC#$bci123SP8LGz5nOXkLgwR)oGX2^zpGE`5m&ZA>u{=q}`T_aXbW)E&)7U!%_y4;>Ac(p{p_ZSPq_1KAy>C$pmb%t217U5Dsu$!TvsbrYZP17vL*%8C|yW}~e5QL!?-=yM|Uh5gsNxD-oNC;j+!kmVrs-_|IIVHM?OGJ`SaO#l!qqP8WdH)$~pz3V`NUXP-bCMY22s_&pP<=>Fn)ZpCxSo4qPn`lx@$G@_n$o*DCjc)AgF4{xA#8d-~RDRP$1myV8xN@@mENLoCuzTPtFsI=w1$_L=74S(xYN8+KFPQumF9LXdAqWnH^jig?1v0h{RLj^%e|;#p$P5yDJ-ELTggZSd0H%PME=0f-?WEJ5E<i`W^HSWUImM-vokMnhmPC3fD~y}H6iK4@Y>!<s)gZ&+rBpb$srQLECc;Wt)mHk=x9l)>!{uzKR8=8^s~~qCT#*gx5-zvAoy&}i8Fe967;K9^*3=3x^z#{Qf2GhReh8v7P(KM5zO(dZ-R0%ph1HcgZ9CQb`Fi5C=e!E|dX7$J>|h@5g`uwF2uj@i!Zr_;TYoEJQu*4c?wQd(%p-hy3elnot@6j{Hugu6?4-3Kj5$>4e)?rc$4LN$Sl-7nHX&8Ny*2-vyg<3CJhcm__HdOSgDBe-*8rPZaVLeU$wco1vdnd|-YE{)v2pa1c_n{byc<D@u<E94Pr0IsW)J(^lM!Elf>HGO+HlH;yT$`_Tk#rGjOk*PX!oa|W>3$iH-@9*5sz*q;nms}(RwxSoV_PC$tAT&#cj)@)YsLCuM=m}UKq2xvUHK5nR*yV8xtlmC=-w_k?sx{`R{TmWtASOe3P1HL1tQ3hEKsQF!xN?<&J=QeK*KZT)7QRE72a5bDOmzP`)PNFb8BzBr#@y0C2UZGX38=ShKH0k%FFlNpCr2hya$j{Mp)s1;gY2(WSQWKy?t}87k&h`BFz717FD(YEiSTQKzz-JfQq+zS6>m>RB)23Z>eSh|^NheMhf?Z1qHo%#{@G)9T16ERZu&<ZU8X)*h3F98HvDMRaPYm2(&dp#BH(`i3=GiVwU)QKLqa7gi)U#o&AuMZ_G3Y%UE%$FGI53h9wqr8<mNI-WX*<qU(G*&>?0dh@CbForIebBjCK;|1?ZOXsTRh@$Vv=k?>{DN4v-|0iX^!9}!_UkT=+WSu1`LoQ<C7Ce}~7yt9CQUni{1j6`RK5Cm4#yD;lToK0FsAX7%VKuHkB9_9^?FwC7k8oxeNnBfP8FBqG7)@{`HwLbU7;u&Qh@jWAEL)hZ5=)Ty5U7=)?NGG69oF9J33&<~B)ROVzR$W$0aWs`0Z3_dU(At_QKLV>Ng&V>gKOIz2dCp?ihyO9XH-FhtyUmZ$$QzaJ4~beNuWs!cR>^~ETsf9WyJTQfe(9t0``6(`N#JxQ}d`hW~V+Ny<w=r6DpmJAV_!$;0WsjbrnUsj_KmgNgc?cdq8@}lT;VfY=E)S6|f~xUE%^6>}Zu|2~i*FUr(@@E1;$X-yKuL&xZWb)exHUU<;-Y+4i23jXvtKu>kn+0gTq?^GAT&(xOz5bcYvT+-`M6M|1k5+nm%u4}D)@^oF770OSRRn)y%AIA%R*`a6gT)?&k~Y-;JSv5&i4k1KVP6yy<c)BcFKUK^>cJ`S7t@B1Q<iC-I(hYTZTzE}PM`ae(dkb&Xg8cH1HU;2$X57@d>)%A;-FGagOHU9UuCb~v2s?~Icq$OQOr%Svu<j$I!H|=XweLpLm)9hW<6&Rx`1xih+S)3x}UTr9*1if<6(eBptM&UfU^L&NX%|hDaJoL*|WDEm@(=#QkS@{K^TluEYdTm^%dPHjU;aXywQ?zw}6-;YFv*Dx@=o%wMu+EwcT_y~^xZI#jT>7iDKMAs41vBmV3<u%0k>~g!39LCpGtVHr;)8Qd5*p#?YE>)U?h+Op4@(i-iNhfFg*Wq$Ui47N;}0jh5>x%4pws^YfKsEyGM|SaPPxGeu-CRGNxv^vGGYRFM$;l?X^I9-uE%hWmw*?Afk8*p#47Qgb#V~PT*(&CoXM5vM_R0n2g)+Fa)74k=t>aTIOgw7h<meW4bUzvdo&OxjV3}GJGakYKk5a;s@)?Js}>30j;aucsTn2Uw<ocv5v$!=*x>IK2-Pw5I|#wavHz8=QzcR<ai$H;mALzKMOP?65p>?~h%tJ#9T76^nfDhk(Ghtdpj#0d8Hgq21R<4{@k{mHeN;0zK;^o)<8S2{{^HCJ0*woA<A4SmIntuH;PCstcB=@gY`KRX58MvynvSdaZsM4+4Cmih$J}f6e7zCNQ20!1t)7Q*1YzJVhyh8v`wo5lq-4eD!ai!5t)ITf%3YJ3pjooO1Q>}j*ZVE3GiO(!6JM$@A{+m97md-Km@)f(oN%=kPi|kDLmQ;iCKHDQh&BjEM*@PmIxe*r91+cofka|qYLE?z8NXCs9c&~tLy0!KoG_ePW;jyFhInuT2-RA0eqaOsHijcvB7C%yys!IIO&TTZTHg0$-Lk_k|JR(9FQC~+2RlbI`Sj}HzfgxMt|E(05EFGsD&F<J=^=b!H%y+)rFqBWx^7HPbR~m`y2RsaAzA7y>+~5}R8uSiyle;orA@F~W*JEY)<hHfSaxyqKzG<7*yK)Ue?|tbg^IP5tWykqL~j`!pCRl_0byM4_YnYyk1^quugS`hwApo{si&FW74;4ci?>*IY?r9hx#WUtgmy!ou)<}-kCD~;y36+uu4`nc2x7hI`xpr1rMvQ%LJxn4AsYpL=IAl&o+Ylc1?t8Itf2*09Q8*O6ia9)0MbF33^SxKlt#^T>Z_6L2oUay3(oA6G`#I#zT5L`IeCup@jH00U@?@WX$swAEZ69@;>614rXl@n`JlA!%NVIa)8jLj&t=97k`400s|BwX-`N#=F&V$*oNT!0DeirN&>|yZ`b?`k?KQ5BGpwTR6hMbJgaHaN^@LYF!4^E?<^va?Y*oW4Xa99gSeO8yfAdl$qJBi`K`r(Idg9RD4+7|>0fgjCe^V;v*%1{Ht!uuV9nn%avLv3g6=+xy0Vl!*7o(u~YWliD6W;jUlBbxEli$@(FuAs{ssO?w_f3VB!1iJ&bL3y!6~W-UZj?BLQiXM084Cy<ga<%!u7nWQ_|gJqW5&aqvtGIwi4fhc<MI!HZ%<sON8=C+L572YOp*hg3NGzfrn>OKr|g^ua#b~!lM&bRU0~lcJKMK=<3}A>_tx^%0Au^a?>Yvd+fAicRTSXf!>y_3_tGI5!I<MzwMY(<fphtyXP#?8Px2_@LziNJ2(?PI5rgU<I0aj|^qhEdN5x?Sx|zZQlc-<iD4Pz);jA2F1Il3JG{NBemeUXT>g@f8ikD~b#;`b<y%v|;(q$;*$!fvS{~KoTqG~P2q7mO-nq2%gg0jbWIQR%YXH(Izoe)sWix7hK2(pS!qh%1;X!Blp)4`e9O)u^V{iGY4YCpb|C7V}h!4orRxNtBwHxrEY6-cxfPB7MMnfML=GIX(g?4dyYOc9W&`M#d&nsIlr1+k(V@Pez}_=8?QRbH_9TYACvsuyhLCJc<08XO*}PGBB8cLLQ*6MDhIr%zzCVg@hP7-GH0R0hC^;O8tdTW^4`@`>hk1-OWy_^dwejnE+I!@JJ1peG_&ZrFc9X1>V`(*4d47?ci#41lq)xis;BHGufy19AUQ$v>@a4R^J;S^EjWd1RClP(C4ON0Fk9uUzR+yZ-+ac}<W5)Chq&yr$OqNK-cbcn!@c<MD#l9kKr8j``rxoO|yedm`&x3GH#?bAS~Hb?<uu{l<V0%qoQh!BV?TLDU&$-#xKh3=w{Wk3o<$QjB443+@m50~k%Be@|mwtObHVg3J_6UTfU#O&^Hg?gtX((t<P2UDi0&kSi~LRNQe;V3gB?u0Tns3XSa$GLE^rt06p00|4{}qY`rf9N>tkMQ)w$ooA*2bIv?z)PwW5%Pvq)A?ko5LC>kn4YR=M76*7%KLdJN`64L_AEYJzwmlR+U9NAsV%f<l_f*3JqZ9_YkHY=^?(}h|VRRdMY9LEnKWnP%m+04J!Bu(eN0B2(iC~kmIyB|+ZDK||+!`JZLW%aK@1G_W76<LVMNy0NKk4t~=}v@8-IT8#*H3ri^&|^<>l|VR`5$zqyPkMcI%+XhTE>L6GhHbeR12b3h>oc)MDzb+s>R9gB~rn0#m~4eFb~i8D7r37lz0ZV>vBt34^#cA^>DF4<8HQNa1dy<D6no47+w2)k&DOrD_fa@4&_Qk-6==Ir$+o;8_eN{8h~PMN`?|EBc@f5A*LMbCj1e-5Ff-Hx$;R-snn?On*8(az+5#2FV0i5!78M$evojhOax%%6O<rW+4_)N(0@|<-YF|4I2w+49Hy%Un2ps=e^H~9fj5zqaN@Y}s64?rVIW*0+!la~qLmV;JXZ)$Ig}mLEDBVHFIVCr!zB|<AbFp*NaMNh!#>bTBXQ;kId<gmkRmP>Qm&tD$ZKWw<vBd%0!fNhYodyY8D#u=d#8@Eu`o<j&9AlXrSBnZr_g7M)8!VogS#cfBY;&{*GEz4yHayyev+Pgi)aww;A>NwCrBxAZ@{e+57}KIaZD$ZP!7fvyCi^X+{45NM;&0rCAkPJz)Sdcl)h8i_P-PXEmWy}Jn(?7AM^@uK%_`tq3?nY?z9IEh9W_3yE@AI<<KHVA8|_N5|Vpib4GAA)CnU|PCp<|4LehmB;KF}5|QV{a7I|mIba)<Xp#s7ihfRbz$}DHL**g%O<eZH(O^2Np>TAAbcj$|pN?;EUbFL2#2VM`vdpE^+%!ZM?!W%=8lx5nSq$0ce<Db=9$A1L*Rp6if`Ks#!RRVoB;2{aAB9@4kpWMB{gER+vEr@RWIUO)z^6|xDON0rrfVEZ3o8v9Mv)vF>+Aw%2#G<?K6FgE8LgZl+eOIc`Eh=JIaC^9^SKXNl^Sq~a)+N|j%Y*YpQi5*(Wi#O5}3l0&HkkbCr|{Gz_1yo{0$ktWg!=xp9^y5SiSZI8BZv^>L$6~iFwWQ#Qzm!=*$5@j{xY8EXwjK@f5;R&pRz$1nh=>(Ci}-nw@$)DD6Au1G#OHTt(Rv&|3P5Z)xo$?YK^SL}}2~=_~l~eS&~vWmu}IWeyApPb5_D2s1FIR77y`jU>(P9SQ_Kh+#<X5a&Y7$FI3ml+zKo0S0=za9S|Ns2Ubb#`$8~QHKM|G@S0;L9~9G8>Zb(?kn0^fUy$Px#33MJR@)cFr6gmOsI6nx3HYsM&lo}&}Cg1o}1y@b!pCz!t_&$0t_UMlc*qWr%>NZKENa~`qs7Hb)IQn;J&<RKwb?1q|cwl{ELsmlz5jb;mdaO6<knl3cdQqk+FB<;+<UPVBfC*;?1K?OrtEOVI@@ffc?FGH70-<>sv?#TKBpaT=DHDn&!hf4qOOOw{cnf=NJ$>15mj+3*J@YNH7DL={q1{CPov~kjB_wl)ymtAbL<%a}sg-`esdbtyY~#3X9I*O<0hK7d8uJLr|w7R(%qlCO)1jGzao5PEuO78X0QseD+u}z=>QO!&D@^v83<kO3hdi=iCb&3vwG&^|a#a$vJFGKeFxbOP%udS&d`Kxm=PSPyUHp8D;5#E!srBJB=*%;~I7V0AXG7G2u895j(ds&i%lFO|b_g1OQ|Y2@>5O?N<-%|8tY}!gCd4i2q9k$oVds-BEUtRlKZ!S-d``<V3Lm`ZZVUCF=S~6`RI)RW80!ue;PFT|M8W?i>BTBCLvuVXbmU14_u7=3sQ})qh3`z5w`?CFfYXFG6-vhgp#>MIx6^(RdtWpi%AsB>tHymL4Bex`Y{wL{<KylZ&}Eu!W1<spZzT1ba2tFCR(A7Y#CN1cf$~_;6c^!#@u2Ra;#5E&nsXSZ$bci^iIdlJlh_fnC=|2`idJP}2v~lu>j?OnG4QC|iRZu3UqqH~+>vQ3R1e9;|N|0w?epJ?6BXmpwT)KhM5ywxY?2qiVGdmC5sciWT&H&+rt84*&)hpBy3}6(X#(d^ph$X+~5w?PYeEN+7G`>sU`nb~fKwq~*{1X%@6WPsh+=IZJxlmcjh8w6qS&vy`g&Me@5G`a}uH5+C6rSkxQmv3N`&`n0oD@8WDpwF7RkNCr3omSKd<6_3&@8Tw|Q(>y0=`E$q|xt6^4OGAI=AApywbOBv%M$eTj>-vAb>pzEAX{PN7Q~QWaSVNZlnZwKHrGn_QZZbX&YL*hja|Wv<jU@|I`hh9E3(x%V!jP-n%qHC25iNy4zt|{ft$5X1RG=;6AgeM0dkyvpQ3HzT+8=vLo&oc^01>0vONF{RPhlcG*VMIVdhokGTzhW+i$A3?ljxoQvD5R6msyhom{$E)rXOLy{d8qCR<DlLJw{BMI`AAT^S6fz1AOkNVr-WF?0Stfr0<z_JH+5h<W|0m)v50?w}xP5%Z!A7X1~WzE<>7Q{H-8tg6qQfX4Q^0=Z-X04&*vFTwsc)Z0;O&!t<elt}+r)1DVE80WeHCYe)wo=(F;=ZZ9Kea895>&4d3hwl5jU_zX41dY^!xKq7fHh3?I=ATZJTuTJ;1lw{||mP&z{Kox2sx%<o-=YX7KH9?$iZ5v4SKV=GOZ95_X3Q`gfdW5WG?kEP(Z<|bTjbJVf^)bZxB|?n2oIxd&yo0bAf54;cKxnPtamlYoeT>@$$jseTBN@NH(rr<A3La~PCS?iuTgT@>C0Mt-mz6NuTs$Px(Chn8_0>|4gQ6~rifiU6VJBszj4Fs!Xi7oaOC>P@#^wu4EK2$|6O_a}Hs!ctN4=DUvHM%W=IwG6E=6ic2z%~Q00p&at16KV-(ISK$Si2jhG_w%^>%sx4TB`3Q%4Q^-_=ISWwyeDY0j@fCthA#FhH1}J)HdOry*J#L3quJJE0dZfMzQGPtk6hEX_=DZYfDO$O(N*Yo(QSspucxm`V9Dfp!xV&VcAl4}f0jo^Y=#%U{-8Td}~3eM*=MsD>$LipOEd!P}rqDq1MaQ6fyh0h<MqckMAnbN9NuY>#M}2ql3=Qp@Ymhlc??_ms$?SKOM#kWTZuGzBL-6_k>-{ATQMMfNP_=We#1{Ym#z?Z$OWF%0H2-L%TKlI@)s-i|GOnUqQ3vJ7*jLiql<7!hM!G!J;4;`UfIQ)JecN}y7(4QDGwR-yO%evM@KFPYv5!$<1jn+RL6*{Lcs<-Sy0xi85VyU8BW&LMikEV1iR&dg^}W`iFao_Lhtwu_8fVrn7YLN>-CTVd1Q6DCGlxECv8L7FnsJ}kksO9EbSA9tfozr^|+repB!D+O+D(S}?zR?YiiU8&ulAfG80`bmNT3U=RC?%sna^K33NQ8?8~V_4oxTAZ$dodc9{DYVlv^m)_bgRf^Bn}Bp>n+V8*dvLdaE{u)bb+!DxQqB|LG+>%Y6AiF~BQ3BC-L2Wyz&N9{NjafKa&wj*BwEX3P0OpbJa7_!{xIB{umyfP+i9icL5R-t3*<<BN`>8sdXQ53!s7}W!~@PL?@Ye4$oNJLjQ|bwTVx81F%lUXl&AgiP5LLGe|G=Rzi4v6@7c~N)?WR#$K_fx3YKr3Hqhlp&my#gWEJGk4#{PUXh~D^P3sL0^mer$5b`1uY|_S1f0kz?Q%oJ4X;8z{Py7R)vQR>&J(Js#Y_}GMQ(4<M5nqD^Q>`{p4olPvkdCvYnwj?O?}(K3&MD+g6NngLPQ_VwqfU53*#yC!N0asdab!vZ&P!7mdv$SSD&2C!EvHt!DkztK{!Gj;aub<6I<J6bAuFF8z7wloK!=UNsu^EG8FG%jA);KfPu?J<^1!kNV?7JY@E#?VR=dF2N>1f^6u47y`l#Y|3t#EaxJRTFI>`_Xrhw-a0@R;oiQUmp+W1PrG$bGMG~!klzEL*+>%+9C&2U=pVmE>Hu8l3o;J>!LyiM3akn^VFo&iz*_>$e+@qqRe`1}j#dRz;@1uo7{+0-{0C!jRqCOb3r2!dAQmQrKHOk2NSM5PKE%_J~x?MIo+Q8#Utm;&(OpfF&lG<KwVAhe(jw=j@M@QVgZqE!`Di+ReV+Te!)sJZao)P66SEkv8VU?x1Ggq5VOXVHzGviF~Zvh3MrQ7p6&=SOTvCX2j{#`t1#&xbTeXzr5UOb}2u%qPvTsHgfZtJN7>)PW?w3~G%}yn4vaB>|JxN^G{eQ-)j-kj@;90P}PV7Q}#<O?U(L{tdto-CVG|%d6$a{ujpT;&VFmi?|Btbj4z?(!(5*q&cn!s|hsj$<G$<i<zJhQqV;POf4_g_;EV!HSvIb*DL0dbFk+JF(h$3hI;aVVaE8gzgQp{c$UYv%Rk0PfJU63@gA{#JI#OpfB{?Gp|TqAhv`AE?+!^lhY_S1@m4`@>1ZoZq-L#uM|9lM43Va`ejXA|aH%mkrKQ^)*_2!G9c?LBv$ilzQqVHjzHPO8e?@gzQ@k3h+=o2Li_xm9P{RropO;&+jM#rk^W)1_BB0(w@N+4|P~_&TIv9Z&nh4gfx&3e>{$?V4={^&p3*N`F_ND7Cp|EwUvNwVm)1hU*yr)-)pvH_Yk=PEX3WsoB_do!@P3)N5l`ynzWnX|+RoDy;1z88{g;9J(n&I?q@+~ukiP@?U;iGXPqcueBl#%J=zW4)~c1B#PhxavX4KtjBj((U?K1gvz8BPuR;=TMrPLg^I`zex<mIn$VOSc(THx!)o5KIvlSb92*{f7LU%z=<<B{O$SEw#)1`ypOP>&OY?drhp?OP~cWLV-|sT<G<89|R<js#ZRK%#D6IeSH&Sh%n1duni9$IgBuUxJ@!5f2dCiiM&?2YJP12l7&sr{GD5tK@7pgGQiy?k$jO;W=x*O+fI=P%x8^CTh@bop6opyo9tA4j-WP``|TU(g+K%QNmEqOLuu0T%$*rPz%!7%K+R@L!<9jk;6WNzGH-3Ft&bc-Q}Cf%s|b^0uG<1$7N`j|jHsmR$sm}9!FfpL=3`{4u3`6k&a>AC39x*Fi9%!qR*2X9TZN*YAgbMp#B0II0{(61@ALlg!%IxuWaTn~;rw7^Z~ugB)B2{kjYZB;^>Xs5INAHm?W{iUFZdv*Yf$WLjD`gu8u&onbE?F76%O_`xX4FMF@c{KeUk)^Qt5E_ZqFeKR5TL{k;~*YKI_X!E^F`(NOD*Qc;3zlt{;!3;dx#_RDRKGpMuXVx{2Vd^Jt^lgcG3|^sZGi5ZI1DuhlDnAH$69_A(TP_G^KsAwM{mR{pFC(s&Ew>J@h}dAg#1^D2zi8zydEG2eQ-Eg<j;(R81by>^Ve$KL_r(7vGTNCE3|g}TAt2=+nD3T*U{N7sgIfWBdaOE+fR3lyRccFLSl`+ABx*gmIwbZSZ$UfK%gmv3_1-4F9?^agRIu%h+o+x!5Ht&C&Iz%Q8Kb|8wDPTbIvcp1GWO)ytYwmlhZ#C0ckM-xz3=joDI-e0&dj&vkxW^+yIuOgdb$Xh=K`WFOQOAYb|pMrbQEBP#$;7t-OEcpkpFcy$3>lygKk&9f3!)mv7j8(#WQT0t(I|P6?Ul(Q;Fa5egYiuA=<V7E~%L|&yx&{2kA;o(QbJH$T+)5deNN<-nB6J*7yD7YbVeL)`Y|i~aGm;h-TVbBLM$-z%+5vr)N|N2}T_x)!Q87W$VlF$V2g+3d0}}~(As>m5J^qZ?v1C;QF{b+h+>ur3GBlatoFaYx<jHbB$T&<snROBO4{BG|#Dzt7DD~tQ#4mY0CiYmuF?<AE42d^zFKW7N;?@|04leNpUeKXoKt1<Ue-9Z7m`^Q62UXXYOWz}x)}dCiom9SbdKX$FbH+vv|3Lf7+WHML7YuzhKhHC4ZkwuM6DRS6MAYbkvQoVPY3FecQUKnezL}B0zU4^b=pEe~2If`JFrmc;n#{!PfbIGLFTjDirko<>x*5@Q+B?bbXg}jvz-=;QaWs)dd-fj@2}jz;w>;*YFo20JQNj#+o*-6d0Zk*;&2Ge@Ud?Vy4bVW6*q#po8!}h%yNDxLYko2cq=trUao7yj5sM^r0U_r}g|`?G;I<o2&BkFyR+10{edX;h(TJ}*0OQ7G7dmM?S&<c_J5aqD%oCt$@3v7MCq0~(x80-kaEl8gFcNge^Ri+;yNzx{mjLQ6M*;__B;~|FNVT15XEON?@HFfVKl1U=LP*4D2I!D{WS{O^R>W4+N*t7(?NwEs3Qf1YWhg3v`PwJT!S+H9FrBlGo9?jd6DC3Un}H+=I9fKpdkA$|SGbc&3ye!&o`vWnJ0YgHR`?YKP<IKhAS3UWpH>Zow?!tCS47og&z=7p2td9Gd^;gy6i+x`NLo^8Rc~%Z6eTz?<NG)Nr4hk+fth3jL(xKwKSUhZdS^{l0JCy=>z|(9a?EMzA-bzeqLC(XfW=^(IKew@F2E*UC%#$)WaKXXZF}6}MJd*V^kvGQZ;BaPlJi!<$R;xlktpB>d|1#t?NmCfWzkhH4#QYvOgiVtHPZU3EnjY{n8m)hDe)TyY$6f1U2-4}y1mH~5S>Ro<ZAAM)CC}}f>%&yc#3!ATXYK*{8zrhH+II?>D8(>KqnM^I*n0&FF+>~N_Nw`&L1GnJi2YbWHmjr(8uP7#}$I?yG7lMGT?4iU(Gta;3;PlA!GT8ugf^5QL0F&lx~FOV;iatBJ*`eqw7toRoHa1^(MWgd9;*Sp#mAr6s>TOd=tKl$e2~W37KBlkCUm)lI)^QnN(g~!?sL8z>w1<j7jj(*{+V^<|A}h1(g|w0zmcKeUue$B9_3s!wpy6<tLqa38p{>=0=%eeI9pG9#2hzj_pl`iNw?{2f)-@b%&h&J0}a&ZGXSs`p=!8szrBH*rMD14+lf(=DM(pkiSObT{U}&JKOA2aoJ_&Z%$qZ7gNG$iBiI<RZvtmr7!<jYC}BLm=I6`Su&XHcU0_TqQ|~Y`BWP$T&A>O(;{s<b8te}LFBbqnk%B=aXAmr>*~U(w_>~_&YWp>PL`-S-7wzvl475UEjfGb(#`tw{58u`{J`TgSb%3WbgFkaw(lmd{B-+uwgbEsoSe(7fsc8n{|A50Gq1PAw5=|xm3uR{@{xK*y3!R+;2WZe2QGMt12^ivMzm9nz@o~HVzKrtw;^3_i1vW=m_U6mghvw4fpu2{Ja^vy<L_+wY+eSC@j~MDD76cl%ktq47*Jo?<iwcmX9JiW=pr%}z}O4}Q&Ybt1h)CVTF;Du8cTx|W;wz&X{i7O`590&*33E~fzX&-V_F@K7cr)dZtW14ZnvqauD(Uhy4Qq+=dxmt9hrxviRaq`oO4kYpu{zU_$<Vc(QN57*KO7G`%Yg_0KYh*3-8)AiB$vt8|r1CAyRh`E@Qrfa8v;Z@E@!V;M9XT=!2ItM)-s#vy-y_^Y<OBSZx_*Ac%-LAz|)(>wAI7^K+b@MTDim+c4*Lp=>3QYgOfgeW5jjS_7dH$M=QExtar@=TuHbUo@iX3%F0ttAx!t?OFx?2yPn|*RYLN?`n|H>IMeA%0E^qvP3QbIQHpgP|?=T4-Zte+kt$8YRvXuduAI`g{d2zdP4o^I^hmEq8f=58)u3ux#9zJ7(~!Ydd7O~w?O4}rprSQql$>XlPhza<5cGToNL#wkB63461!KJD3@P(^6RfQQ^But61ga=Kza2^sz@y_G|EUo(D3JT&b#lY5S)R1BQ+@R-@vDw+T1|mhs~?n!}geu9+dIZKY_VS`&Q!D7kZ9;A?KeOI7u%t!??;$0ht?!>iHE!yve9VPlM^JC&l{P6KbVjvr5io4g4@pm^)nw#om-4_n1nqw7ScJu3MITihDriEGrBN!wKo=(-XZ7VqSQZ8};Y=QO4>!`L3`Bm=Sn@DCP~4RTFs(Y-6O@$q#{SeZpN7HC+XF?@x9Ig_j--Ui;Ak6RSFEe4UGonX_kPqD&8buyKS*n^v_DB@ON<s9sKe;kBx>_{&FX&ibmChHC?FaLGX>d%{L6dJN}cCTwNskRS>dT%q*gg(m=y36(x38+pW{`$=|D@_V33sDkY2t>7RznuN}pkMRA{2TI<+jl-)CU=(_}4~rGvg7}lo?Ge5nx8dtY1lkk){yDZUe#?NAe+4T<yf;js=kX|2lt|44oDmnhVbYK%qYW*LB*qJ*J<y&y)|c;OJMD-w3H=lV=Xf}p8C(itNlm$O4(m4qL-Q!w+=_$ru9{7@4OvoxB^EY`>R@1yszF3W+6B=xzgULv^~mVLAI2L#9Xn{vnU;srXRA(x=>W)j9%9yJZ>!uG-9_2-On=7jnXF-W8Pkd$(DbT>W^?K#U4RV7a&!-ZoJJ`(qf45<#7Fg|pnVeg+V+T%56mrr$ptAz@k6tYKKZrD$A=FcZ`h)Ys)y;^hj86xLL&iw2vwcWporv6LaMiW5_0ph+@r#RP2q>T+hBVUru{k*jnRFi(oCE)V~zv_jD^2kB-blJ5(=0G;Y<016($6$<CP&z$^J1_&;RyFFB<hh(Rl^|cf_N?BaVDhA4kg}z@OGL0||4bvG`h{Kn2^d&Z}}U!wGBRP!F4uL@rvB>i17a(!hjA|AQr5PqhNZt<tvBCWo7DZRpk1IY<ti;a|QtHw~`qOLlA_*7IZ6df`{6@ILt-hM5!JLU`7MjgHPNQWcpy^}@mY&-D87#xpS*bPsDpXh<0*r~3-i{;>Lc{X%31+XHNRPWN36>42_m&lQoNe5b*p@)RcTS!uVSRU&}cA5txQ*3!a16jve<ilrf|`H(W5+ZEp6{(-`h)*(>t!H1Y?hSqa4(+sRIW>Xp1i)<c0|KNaG+S*3ffbB@|h_j=&sY5hQw^9wV0{gU}-h5+z2ReC<-2HhUb$;hb>YrH<?uak*S%<}xK)5K`Rr6P9{0>}ybcqbO=j_;q?4tl8_dZtD$!JA0T0tWoD90`ua8MyeM3&|VI)Sv(*n+fBuxxDeEV%Fbat978nxfJi%_N!KGMS)?ne#ytd{En9WI4m`jv6TovTzYWcamv=%=2La#j2}b#j#r8f3yA`w!bof0R&a#w(=iGz)eb8qx%PlcL<3>o3q-D)_`8<hht-FB@TN(v0y4o&w>`#>l3r5>j%vps+6OIxdFZ}pO^w@--`Yws>(r-AR*2IFWvF~=&)B;-=}u>>c<FOHMNyGj#4{P+DXxT)R7Z@%zzv8&BKqa@_#Lnw86%kv|Ou?P?QCE?@U>;fY|YO8Ye~6j?l89lbT{K-4B`?wOPpu*APsGT=M9wDAeFf{l$t3(IM4%V9q^u>BR2Ehbr)6vf<707@#%wXif#xC1b%7TyS6;MbksIGPX@K!_^2`aZ5$!^pfA{S#83YQ5xqq!sGM3#}D6h`WKE)ZzY-AVKNqPrIFP#p=_e<PLa8BY&_7s!~)sWfTz?qoJhDL;5|}rF**%(j2WgJ#mV|>x9spikqUK55;h4?;02r(kC{lSX0g0X7TWOkc*weq&kyi^j#I;fD{6HgCau+LjUW{QrQ%k33)$1L*m<2Oc~W7Tmez%Plh6_W2@sjf3Q(&*%sWld_DCzxT_IC3a6tA_fwDA|AXJb<LXoD7sGNk>+d>#s&sPR1aMdAC#gUoZfV~~@_`ag@Txw5kkIsR3g>ku&NhpDq<Qil?LZJpw%zUVmpuYsSecsrB6|yqmdxHl2D5n8W`zc?wvKyqrba=$kwQ#-;qvL_DR82-KL&lZ45k7AX>RAlP!|2uy*Fk(ug3V69G||cjI6JX2cDB4VswR3oU)htroiBZT>TgU&BqW-7A*yw3TUk5(&_(Hslx{-^w6f5H>#X!p0GxAvY-QqbWY5ye27nUn&Z-i6v3psZf0YMjOlMiNN<*4$CKYs;gRpW#Jp&9q$qw&-weQvg>{%?YKFr=%<$;8sd%sVTqQs^p4J#W4E2NiHQ^lfS6v{I3T;&|I!Bp!LWz@Bu(_N?sA)PdirMhx3@&3jzT3b{v-vOv_bD31ZOZ1~{gz!i3qWn*h9vsuPwT;b@QJN7>!NhS%A%sx}4-9B+{Jz22PZRK6#G@55xyI3Z>-u-5b5c9FE>HZZyLTH~kAeHR^XH}XfdoeTS&Wkq-5o~GLx0}M2Z}fg*guFYkvcEcHuoo=Bps{vMvS8Z9h8a_FH6+OL*&Sbje_l3x^-8+k_i@_#`#QW9UY9^da3}?{b5#Kk@jW{-tI5WX7IsxpZ~V|E5x25)?`loslDOuR;7XXpEfm{Agd07gk>e9?&V+vN5z*8W5m{lcQGyxx{f>iS)p|vgswP?wPQ5LE30F$ZCqLXv=GRS?m0apk~VGl%Riz+mr>p{_z3rYP!fr_L6FVPPLOcc&<u@P2Z+l+d1WE}?7Tf824ojBR9bJ!$EJO1%Np0Y&e$xFp71Uddt@dk9{;e&2&@&Yx@v!;QkJXz)s-8tj4{h$yylPtmy%D-a(rO2LhL`3_JW3$yI&VG^#!lSkE9!Rw>Gp8Kr;AVe~H09FOdT%FFgr$`Fo`t=f$0veK=5jun^@KwnrfC+Igg$@<M4nvL8W^SK`BR3QAKiMrNJzm|a>{M!65CgpGy#O${;OS!XPZ&(-f?p@)D`Z#-j?IFx5R_qf9H#-=WQR6)g>D@Q}+Oze6+WpDdH>phPouOMa4saOV}OP^_LICJkZ+BG8?q|XDRbM!zce4muW#Ad3_k?8{-F_1>bv_BUtE&-S<2RcZbS(cX~qUE)fB;~zOAPnw&suDxa2yC+02u#_PLb`%?z^8xPigzl*=oXmu`o7)7DHkvubAYDC@~(KuGpuQL=Q8LBKVmNYn)!<!Uce!w+94Rd90-ZqUl_FYcDmlI#viETpTbPyq+z%+dzA0=n_57pJjgEC=`zlzGL8(!VEGnFSFv`Fm1%FZ{8T$oooC}z3z{+hs0GTGeqD(4&z{v=xrTxEk0$tZ2}c_M{_z#_%0|6aqW((!StB)2QOFNoN{gP}9!&273u_0epv@Xtk*8-d!)I}RIdCj}VRjJ}IU&Ha@nK{~ocij(ai~<SA<wC)ZxsiWb(=F-<H|B7?#Ad9iBSH*)KhY>4F~sI&iRi7xyF`IsT3`}dxR40N7W)l)rl#&=}9ulmCMZ7j)>yS;x5V_2HC8TVwHZhH1-i{S3(k)7uascg5lLCU|QxIw`1`hGs+kPS1-3srvMIHJCA@fVRqpw*i!ZhsHn*e`eBE2Ul1;hi=XLe8s^-kD^#FHJuGcnpv6}iZ=j%kk>(0dtJARms*X-~5Mdfwr$H^$%Q?PtqzT^ch{c#q|9GqTj6)_@^{^6J%VFZrB(%9-g>)#5OKRB(AfoW*4o4!&LDnxYnVP)RLf%u7Se#FBFa<K#!Vt|+>TcyVvslG>m2v~|TW_z93F)A44(o2?Wr_<9WN4oRwRh(UvvHvCuGJC&(@$e?ZxN0TGL16~L|s33#)5{;2mWdVVH@CGb9Kj}Dn0pOQtl|gRfRoXO`otP_o0S;K>VT0#L}#^p>yfA3fiJde3YWr6WMW)gCvFbr&a$IXcUe_?N&GNv33W5)C7?+3+g)R%+y}GX!GYGaYX+(@+fw|Po~dbln4B2pM9UvEBaxy!nBa^^eoN^%Ps=4CVD(4sNZX*nI!fUB@rYuJqE-_+yqNJn83O0M$AJLw6na&xKzpF!*j3xjYtcCGOqn?!ST`8_Qk8=?Akny#Ka7*Qyu|>2O9HQ7c2@t)QVp$)?ttSclkS_lnT^FuIeR-7XqIQBe2v^n^IZ~8(z1JFd5fbf@%|uSEWXt+MADK;d>S1RynFV9tTqrZ^#b;lO?iRo&UKx4x<jaf*n8*6;wIeLdFz28mT}AXXr4^h|79#(n>-177x`tX5dg5$P&J|mS(!r?9wNI@eU-O6~ozk%(vR|2T960WRA=fF&7m5iM2qpEkWt<YN2KpQy9<}@Vvu@!r^?K8jzb6^Yi6LiPh)Z!|8TZw^Jk{==rzFmK5gyo$~Vwm3KJW^OyUh+&~-KKm~|=Gs`Nke&Kl%-JDt{VDs4>azYdHS(X>znIRa%#4OGZTW8)V)?|URe~<;tZn1PJ`@NAQ`M5YfPpUN~DSgFdv5wkLh10zYfxuvJ|AujpaVD%VJ*K2b)AR#E=kQe?uNmN2U_VTO5~GM850~q^Eel&m;GCt^$=@gPc}1?U`%7`7V-wl*2-PGJ9P~{1dU_g_78|*S-+LJ053Jt3P~Vs;s(hs=SOi%G|7Hl!w*_3}W+U&k8h-sQggxw?j%*B0zgXZ9&Ks7{Ho>p_yj&RwEIaA5Y2}U&cVzlBbY*sc;V-d_xkV<~`ggB2XmVj0p#7ML(Ik5RL8#tOcO$|uR*54+95&LUDJObAP(AK5-Q8~^bI??#-eh?~C0pVxlUz++NcH!E<A6khRc3i05UkmRA|48{dtXfwY6>r2Fr^&{v(BYZj0k>GqgLP#R4<Y`Y?&;b+bV_w?O)<i?7V10Rl>vyp0Z-eRlxdmu&{3Q?*a<~CgAy=a|y$>8(aa?)(JP+Fwt++USOjA&#SK6D=?O1(FxP(PE@xG{Ub_G1S}9vK5AH$Z%aj*EPse5gm2@#a#&TU0ai6st>7g+;h4AJ99?{bxa-6Z7;)_DQVG^;{lN-zgIl!}$Ki|hym7Da?B8Y8Fsdm$1Ji6_&&<29@fv9NWdbAnK)O@-LNYzmK+;QZu{5_8H);7Mn!jHVm1RiuZg$wD1LywMAkdy);oWcEUz>l*pVkmZK+tV{fr1-naAxQ7a!p?~!6dEZ%@P(|JF`WQY{0$Cc+^}Dc@RuBii0U7Y1KzRn_MipC9kb=Et%O_swCHk0I0qs?u41yvQnaVpHL81>}2j&gt2c$2lZ|MlNEj&XezNG?3Cw^Bq9KyM<aMwK!>OcW;{@`JAO?8a6J)uAC&XCY1annJnyU(n%YKFA*v&!4zCe%l}5p4TN?^}^C9D;8(y0Mz!Yl)mecV2H-ifapYq@2P1bc(D4D5jv_m)%xr8hfZrR7EphOPVgwQU*P@I4SuD4bhJRd^VIaKzRbb4W3N)q)k*g!jmo?nhT3YY-?1@}#)=;e5Yxv*g+bQVx?>*Z(^DZaj4Z3FGh0$<8JhqD+CFS}3^$5=A8GDram116opS_(Ww68?1ng7BCWWnKp~)0N|-W@WIi8SjfX)`bCuR|Z=A4+T4}AhxAYUEFO9SSiscvCnK_e?6HyFYQ2q!7OM4y#4OS2HwMs_dZ0kt^<O!(fWm%811$uP4hE%A(&q>)nrj@ij>;N!z3?<510*_1viTlSbOCY6_I^O$Hnln#{&9>@anb(gH_B2YG7g+!i3(&FvnSW(_^v@gb?bR<CB>Kf|Y`r9DKg)C1A=P72BdGDP@IE)n9fu93vhh1RHk?x?hH032c+UfN*@#>h6Rfc=r8Q-?n!(jOvZe_<s0`o4;r|H$(V?C*`mnIL~c@i#c%|D4+l{swW+Sc&ca_I)MZEwPyd>KNy_p3cw~1H|=M#=E&($(&Wr%mDe$O6G$jTS+eo{sE*3-Ka#7rCC1u?N&JoN<^*lKCTP{p96tW{gq(|bh#WYvOYNOwCBzlR%LiSJg*iW(>}o(OqEBspV`Kn&?>B?C6>u#hXq=1mHQ=KKLaX1`mVtL49U$VrwGMWDtc*Gh&@Fi(oM`UeQ_NHu+MB`9tK%_BtEOCpJCM)K1@2f&Yju95cmQj1i>USnVNI9ncw8Az=`WIOU2VjgDeeAUZn(bM!(q+6Ej%)0m-1aokD3mPU4Acgty7pm<Vy)da~uxBX>IAt)EP=HW#m7qOsCbWrtJzPS-lY#AEL&f0c?goK2JpR)vy8R&b!F<v{s|lFtl^JW!@Nbp*2zz0YjC7d_h;xFq|eqMh6U*W7Y&Y?Fi8AEBj!n_GoXbRSYVN3Vd(EsvR?8R(zD43r26+S5q80(N&LpcH?D%%1xe7z!lJ^Hp`=8&b=)T=}M22#pvm(V=2vGdT8fxJSu2r17aUY3Yi&few}KZGZU^#0m%;U^2rh`e8Fll>Uw6T`D~wFtoDR`p0Dl-PW-2G?TE4zy7G?y!uIWLl`vPjwh9=KQ;6L{c9!ym6SvA{PfJ3lXVs;!$PDSYRd6#Hq(c(i3hWXv>;yNv9Mw@u7k}K=zNzEJ&!|t6NM2UZ0F;7_BhodG?Ly1&TxgAW?ohRQ(Xk~yxVjm@RJW6X!4-hEQ5K#z3;Am$1+3-mH>p51VK~5R2h-4DgmO0v6^i~LV2gNGvfhwccdtCiVKd()8TKvJST*grJ$3QH!W_z8ns>(O0CJ<O8y}<$9BaL{+y)f5dFMjLU)acAqCG$f+O?KkP`0^Y`IG90F|z#IBDe70_j2I*5`3*jumv?2v0{Cynk{;z_HXLSQL=v!SS5-jxpD9M+>AVkz$whz629j##4~52Ga@0=-}NjK_Hr|GfiNcJlSgeH-^n_nH?^ILcr4>73#oLMr=n9)D?|Rb2?yw^s-l^ye%w9BU4Tn_tc+SSwi(TmSS$~lFz_<HFm1MCCQS<T^KJl9VD_J1K2jmr;u0l;N4pvZ@@}RB03qeR!@RCjD5<JLPnceJy3t18$V>n0^LC*re7t!(V;$)D3!C1U6sDYhGRWYu_XTDBHd$-YDyuu`I*fohjfX!+-Zt>HA$|a;K5s(OVAZ?Z)IhOhvq{$iy2Lt7j+xtnpTm|A;k78<wxZK^aw`volq<A#K4X9sam+V@m9%6D^(ApgR$0&)?_$6+ao$NgX74}Iz!jUTQgv>Z4t>LA^=4IG?$M+$2(cK+#$^H+$2bu64IV^>MzKPy<!;h33n*v%#_RZIP0_#g+A=lV-cgG%EdlPjw+pjTt+><9u*NIHUmI{p=3)S>Hs>2Gs%v@%Z!%X1e=rVo1ad8M^V7*Hto9-_Fy-WnYY<Vg{tdfJ5{@{kW{+4V^Zq634Y7NNpG7z~ljndHAOHJhC+3f!Pamr)EMjyIZZ;(XV4;OD(r$x>0wfS|g}DX(7@qxBj-=(;+acDkp=#^$!A4B_$7%EzHMANN5%x9st2s20=pj;@!w8=yTDngN1HMluZ1J^;2wsDJIT(N;kA<)_Y2%h&S1zRh&MThDjjoM=Vpk}nFO71=PsUqPh$yu-K{eTX{|?MLK4<Xap+Il@MPV1rGvWUW-lP^2tyls)hBT^nmz6?mZks|?9$!i&f!r_=6s9df=eM;~rgDl>hoqL-woXOPq>_g+i`r{U&;*b>)f$jVu$h}pcd~%r0_OBymGl*sh6FkHYSU^V)%9`F5MvYj(nMZNVru7KNY&U1vT$-nsXk$*T3@0OMK%w}NDP8zw))&PGkS2kM-y^_h*>{LmTM%Bl1{;l>!g<XN+TO$stzl6SW?hn{=Zuhlt^Pj=w76CKWFRSS=`D)Z_w-wf!su@!u6eX0){!0R0JX*TL^6*Ks2Fw=0u7{9Ld4hUg3fJA$Pf@X*62klZE)$g2Wzc$kry%TA`LP--jE9vkh(h+TT(bSs8T47+~G*@$ODfOJq|iHEHNjW+4(Hu#KvCfekfFCq+Q0#!1K2`0u-x7?3w$Uc`6Ml~cAnp?MF5=eV@Z2zQJQGmAp%LS%YrIaXUEd=xrKowarwoBgg)Ot^Vh_$8p9Ybp*KoQw34YAmISEMia!nk-n6kTb>L!4hxUgI@{q;Tb35!zECm#?T5=R49cMY%xF_NOlJTsF_g>yh(Vps7ztpgBj}NP>ASzD>;y)Wig8j+eg!UF;C!x<mB-**8p%4MlV;QMsmJnxGjwHe{*)nHyS_tjP<$a^b*s;g>N4p3@!PvNGbpxbmgm-W;ZxQ?<$TqA}B_Ay(`nx7HZc2OsZh*kDVZ{i)F2jUIP>K4*8-bIDI}9y6`ZjnoH5{UJ`%){t0o>TcuFr-??@NgAB1ga9CCSHk;_(Q$o@&rH!&Yl;Wcqk?{wsH!eA1mW)6omaYZfA`PS+ZpXj@VZLpAS-@KfOA7vLOg0{U;-C>!4ax!PPozr$k$&5P61YifYb^;`2s_>}m0&TNsiY)i<}MDrz$Ce3;0M{pA#TS)<pr%Ni{*B)Mki4!^%WCPI5c1Lm2K#SSYhNPyj{bs!R$BmM84zBcOVUS>o6o7&wX{bp#kBQ%LMo9-G=SHTxUNBBLgnF91}Hswx-85g7zR!*LgQ_?b*2(A4Yh0f^zEVu(OP(BU%#?vI!nc$Q7n6fIM(|4qG7{tFmK^Cg3@%SE<RvFX?>AM-Qy+nS{+SBis1#L(H+uVsjHxhE0&hWdLx!Sj+}rzFG1bK7BzFPI{BrZYnAAteQ`94|7*l+yG53yY9n2L4G<^j9mJq@%N651BKh%;k8JpQx>KhIMpbgKhQX``f<t=asbmZKd%FMCc17hU`Yb|b72_yNv*+;qHE}uxSv-hAUUzJpd%d9uh_Yh?PT!7yl$gYe~1K=hEw9ldwBjv^Pf}lVaIiD&UAv6hTD%9Z$5_Z?~9Z4kjI3!Y{_b<v>fkskx@szpQVYuIFMkYHuk2S;4*UP#AKYr`&=?uAVu>uwFM0YOJS^E<pj*0r?<ROKAWoKem2hLA9%t)stJlJ^TtLD+0ey=_)06vcs@8$k3gWUoa1})6Jc<a&T+t3AD`1;zo~2Zl^0I&I7Z&<>~_OTiR>6Q%9P9K|3?Bp`A4@4OBLl@PPjLfE2pWf3W#Mswwc;PW?A)tswul>xCX7>S2K+G{Z9-CazUsLiG{`3%veVxDA;VZDhwHLozf^db`H3vQL^b(uDlUg3#;D@Xac_LRmYk)=3Um@P%Woob{7%xFkseoj5|#T33b)r1ySE<(KxX;KO<=TsZ@VGYQ@1q*SjQ}piMi;i3|)oKK@h+z<<#6qCEWwuBsVN!<lvMu(om}$cIkCd-VCH8!cDLKMLUs-l@bwpQ%`aeDB6cyjb8Dffy?`t(jrxK1x9`)12Hm#UaYV=jT#NMK@&_o`f}fc&zp-B|QKpnD?xuUJ<SoWFG2o8!ngo|7s?ygj-$f_{Vgg37yIoxyQ2EMcVMdc4Hb_n_YxtLX?mj-q)?My*a7mK{JA3o75LZO-7TCx<&wtVm9c+{jMX!wxKu-DO_t!=QH@NrZVi|$72~;>BD39C<t02h>P~PTm<9d*|#1B<~UwV^)ihYRhKVMkhMKb`f{I(ht6u2e3RRbuPmTb!1jXoSdk}uS8tNiUL8-5N-K-jLP^;-FrB{rA4*}&s8+(!LT(;2!Jf5g#{e3Xc~*aD5HY+fdVnDii}O>NlQ~p(k>-GeYbmhArO9al;~i!xD^}$0<$~Gi!35YdOKE)t@@r;M06pZk1Qg(rw^>#3&O2;S!PX0`N0c#c$Zh|PeeMJwW!}c!GtAK3Bc-Sw>_T{#C_nteC4PJb5;2yruUk%<*bz>JKqd4z58&R~A;=4ZdqxSWPvYKfg7a)W=E+Z>Fzo87Zdx&TqJKDy>#v;fk#rd2JmRS=zWVM43wwx=wA0V(Nn?Njxjy7d7M88Xp!8G~Geu#-;&$eWrDDS33QZ5?@Q{GxKjv1{6lJt%EG6V<vlc?<^U6m~;I+ekFWL+*Wd$WdVZFbALqefnwH9qz!?xb-lUZBU)LZWx`cIPi?vr546RA<91}?JCg(^kyNu2C0`ilL$s_ik0=0mv(q1kqYZm8aslm&pK$8a8k)19CuN&RJ^Ex!FHn@4W5u-k0^Ohb3I3gEz}Prt6%Q~2^Xjd=`MoC<FXoD|;m)=d+^R4scj<0z(CV8E;FQb9EMtc;+lrol$YR4~<4Fd>}FcMtv^K<XEQV=)u_mZe7>Mos67Z78QqQ99Z^LYl+pDjojO!}pJPHX;ZkFx_2F2LdIKvA3terqnnmj6L_os7De85{Qo!cq4RV9ZhGQ9)rg;A|et|_x>PIdIgd1YR@5BZYw6yni-x4Asr=^5DKSGi1f3~_QgI-+3EnI9u`zP{Iq4;HV7%yvXq<IDB9KspfbkI3%tst#q+_-S+}#rKz}#iwoAuRYp?xM{xHI7zi{;SGaSmEXYXqinki#n<Wp|PUH^JqJxYvqFI?N!nx@_b5N!qIfRF+&_YY;k^EIH#_L(^uPI-cd<m7lcswSo5Dw+YfRY6~XQuDG|lUQsG%Sh*Uth?EXTx-m71`4p4BWu6TELs91l-q0KS||Q^@0S}eSDD{h<bbIGvLt|NN0`&Ja+xGhvzm0np#`s$onIGKCwUP7j$M~RbW2eE|8J=QOev%#g48^U)}@F#2*isX)yH{V5lD4|<J&VLJ_OlluNUUj3Uj~#81AW4$upR;<q^T$Yzl=BtC!0wC)G~IONuJY$;|k~6WYylb!Nou<xR?}XPPf~BFr$$pdhYrU_vGwcR}La=_N_}2$vN|j$0$NM@?+>89{|Y-aTS7HmEgDcz06dKQzEoug8!C8y#uYukQkB8b)jAl7u1l;6jn(#ih@%deYOvrLm4$hyWw8YADfh&?%o`sN3mj#JC-WzJt=}50$$PU!l6#;j0+($zTix%{>nfiO6C*(m`0Ax(A)RXnEhtES6B^Dc>&m`ooA3hZ7W4+CF~hf@P10eSKHA;fB_ogh{h=`xzvy78z`e^V`t;#gBgvvg8sCO)47lTdnrdNhb`1k!2-tXigEWF&AK@I*bA}s4?FWfRfhu@%FhuV>o!ApPRCM)m2}mjxYu^4B+prA?}Va#fv!;pw{F*9B*IHt<TPqK6`7Tjzla^of)A&T8o}QG&0^YbQwgjfG&(;UH|1&ry?*`OdJelsWsjaUFCyQuqf6ny6dY1PsA<Kk4zapP&I!`uSU@CuM;Cj_lNk#t{TuRx_Btcw<QsQpm|veMgE*fg^!=wY+u4Et;-%PjXV51wD+mMo9hXNfg@DzZ3OrEP0~@D06vo-qMCy=9#V*I=mJLvBeeo0QPba$)`O9VE*Yv0h8(Y~M7&65xDbtE)%ygdiA<;i1aJ&==DJ3no#vm>-g8f?GVApaikx_yk-G{cL#QQ<U(iN;sFZiRg>P;HBXom+27sEJeDxv+Iw4X!Hb5%o4k2aVZ@EBNJXnGP=jcI3OY)#azB5d;+XtS-VY`tQq-)E0eOsO}8FGoZXpo+{*@NJ84@kZg6bP8w<@9Y-p&V;+L=tJ$Z-|8_9v#K&w~PrEx`eos#2$;e<Ov&}DCO`yU{*9mSzmpwNIcpX<75{g;_#M;Bjk+UR@s`h^@`Gv?nMqT@0K#bNLwTuNUm29-j|4}UiekC-or?BB^d9AM2Cp!o`}8+mgq$&bJJ8)B)CH~;#b;-S`$D|%3KNRo%!%WSjL@1zcRgeW2^AA9`5ndV6^F-SJ1m6Ko)|7ocQ+y-M(oSL^U60C0=-D0TQ6OOZFqrrB&*TI<fZE3|Cc_Xv${&J_FOQo@Nv(WIf*Jd;^%Ft!uk?4&A~sg2mpW^GcxxXb`Ow4J{XVQrI9hkHLZ2k{OG=5B4DVV;RwCkhL(c>{f9_L!rhKfvmY{r#loYieHiiRT8F%`SnewR9}y<Q+f{EukQtr6odRun;@8T1F9pClK;pFaVYin9VT(jcY%FOxllr?-IG0x#PAxh?~C!XTJ1kJ1^$~C;uP!Da13Ahu$<Q=gi?d8%zwyJfUXT9HOg>j?D=KM&L~jrj1SD46(pm}pkC?;IRozfn6CFDq1A=qSP<OBt&YY>qA4d8n#6TJ10bVYCKABpnQHJn5JKEuYMrtZLZ{FO&!A(?P>yY_zQaIm%i}HQmXBOIp#f=F7FeL>_?&<OJN4yYkYupVo`vrJ$ceNNG6HJ34$q`o$}>~0O3BD|9tSN=Y!taO-kqBrnbrT=xRe|q0(m@8;C`Vrw0Zo8dEHAX0z5C>)6{5pMGF`ryLsoIf5-xHw@r}>1#HKbYa<@)y@U<!Q>RoSFK^zVb!A2b82K-Nh@dkxddXhQ>T07im8b2Ft$51WL-sQule<#bzuh#wNj^4Yhw>>ZaJt+61(;5HHFUn?r<D5=XZcql9y;AabGIo;V5*~{!*C^4$r|ol$fzVT&(t@Yg1%k7pI0r3h3neZ<^i0jU24M6EULm$r9K9_CMrRI#mazH=9ig~%pJbv0sT<Ohes*W??1MVgn@ZcZsXJA{3^PVp%&2-cFC|U0x`c4_$C>#TW8R00S|PvGTogpV4koO(YuuJEy1zWcXs!ghFMEJg5s@zaz#;`Psnn+UW%ZPu+&3-x-&5!UQDaO9M1Tm9oN~es(~{I9qehwWBhUW<p-e7|2UgJ7{Waw?vL0>o}-t|=?#{$mi*0sa0_=4Ht`dB(O#iZ@O$FGZz9RT<!b_i$BD>CPaOWs>?hcq5@=t#)Veug0NnHFHmArVeoOX^AaYYuJ_Ci|r>tm1-jkkbivHms%A3~_BL;t7re$T#79Z&7bQzM~csEn#zL9#ewDNQ7vEH?gN)fBiO+?xDUHq2;-dQRUGV{eY`#ZokdnKee-n2On8(AjLv(Nl7rsP@bAlGKTr)YhZS(?TBF#Ur~aHf)tmmwOynGB8lWrc#gs}_LT7k=*V$axkVNZ>C3jxv@y(jdRY7l15u(#um5h0i*w(0oZlt4kCusl=IcA%yNw(^8V^etv~jK!0dpx2edNp?=LExspWa8*Fx`Ey<}aDb!nSJ{#2JLTQ37-535jZ@Yb!eX0JHMx4^cx-nlYK$VET%*q!9C$}bzg9U<8nV25DsYq}75NDhD%)rU^&5rvj%+!dXS){kIFnEJwv+lKrk(niyFA3ekEhA!=vrH=n;;0gORR5@I=H4A+EUZbE*DR|TndLeVL3s>lYmcrU%hH&DRA8%L8M|Thte0dlG~Ihq6&U=_<cCq}l{J>M_Y0CX?$!W?mVDmx+Y-Dft89eQg<*g)E6eX6-Nb)%$#*4+%M2XULzxr#zCFIxPrZ(2FN0RaYDp}8p=#egt~9f6iIh@#neDH?%*IzPVjbI?xOtMoVGK!Pcz-}hvUjDvW@7`c;HMq08vbT*K)*1x+7bi6r))4tl;bGTtV!fGZiV@p%?h1J7Uxgy)&z-!@ANSJc5RLX1Q#JEw^N4((PDZ*`f{DqU}ba5!-eAk{iH}iQ$|I!0jfB#Nl;mjH{;Z&7O{kE>JD2=Pw^3JcJ-MrDXDSwhTFDO&I_!@ja5JUk$$pOW9UOlGb-9$X)60BI(w+csL%$I*g&`qS{I=tu4w-n&0I=Osii{8tCg#8aDxdJ>h|<~9_h!zeBGCXOdixZ2D7)Wm96KMjo)x>5}jou#f~MhU~){p`o9~VBXV3&DNF#U%W+eHjMXKnPGx4dGhsQ&H~RBQ-jq0j7$kJ`dg4p&IsLl_D1sth^+uQzW;Os;9y+8!djf~Xgy7ibhY%;n-nWEfvNeoW5lEj1ISV}r&XOZYN-!P|pJFzHG3p>sp;dTA$s+dANk_|Pcu|f8yy$K*Nk`tm^xPr+TK#DURP^`}H`V2)3G@*&SM+EWg-|=a2{T?~46;>Zlvz+B<W=G!IICNnGsff9H>5tjB*3Ul1C<+dfY=?uhHJihZ)<>@ypo^l7vw``Adjt|CFRm4+?y=GsDvXIJowLXu7DXlv~oR;8$5{|qCiUV(n_8sTQV;ObG|;FT;8EGCxL%Zw3B{)Y=*z;f|PzPt($Z9(>s)MdOaGjgG*Smb`;~(Ej~GTV>P!1JFaYyL8~(Z1Cj#hd@=>a)8IxpEpv{Dv}e66m)J+g{?Qdg%96<ca!h$#hhFNTSeyEh9s_oJT_Qba{}Y~c`|-GP9#OMdyiF<vlOl-Zh2v(Olm)?F_9IKef%@~jQ<uvJ3s7nK1}372k<OF-6+<2PP%X_Q9JOLx?A_XISD=vCjg3loOJWRB91SuTf{QU-pBkbVct_G*Y;L~A$t?A;(wir!C%wntMqUs=$$&G$sa^Yso9hkanj!tgE-J$xkD)D}{3UNy#L}tXZ1{8rHFRLkd)258-Xt>@JxELXLb58bD%6$JkUO}B@=|b@NkMpljQJ-#3>PD^mPsFzY#FRTcd3C0OzC|Sop4g)XZZ_w=NS&i6M<`0N&rVt^T7cZ^|ee$4@%A&RtjrmFWwoR!;@ArVB5S%K2FW5s~Vk`&q}<C@-jrv%UqQnJzQv^;!HT$v+rnA37Elo>JUNQrKF!I!@M`g++jubd$QpAqM=w<y-vFX<L#GK=HxS-8%xHB3anht%d_CQ(Z=UqRuS5apSlkH*H>3U%ESjdh@&XTT{dBa=o%BqGG}-TokWpUHxOWPeMa$b6RbT-&UP<?V@ZVDvz8io@oc+fXJdDNsWxfReWAMrRs;>efmL-lcNqr%7r6t*SWmM;j)9dNKo|9-F=2Ljc4hJFoD%wdb1$o#Ic0mS>_I_}$0c5^bu0HuDpZd@z4jkRcKyCsjClJ^M77Hj20UvI4F_a56u02?Ec@G56C7wCK-)M>>^^4rH$*OL$Bp*(>XZIKyV4p;R1iM0(BjxeYv#8~HAQ>~YdK{_!MeCUg`5<zU|@~Vs3oHne!&RCd=pZuQH@VY{2YyUp!&7ax;;MHJ~Bl!%25laA82$a|LlY@v_!tR(6LeF1_)S=kev3r)f#|l%8y1q4vmt}60elT@c8qpXm2<e2HuqrR+u~d+Cpvd7JmB!6&$J3T@+C{p;qNeCQSJNB^sW@)0JsNyJLOx)Ea0eZu{8(oYb3)(VrR1+gD5Uou*igYZNIP1r#~oD9<6c11NDzF@f0>6_r({i=Gt9SPA*AR9!FYjdQ3bx!&+f_^`1uyaC^C#9lsrPO-3P)DrzJq4#0RAxQU5lpesub9bK|3nnEL9JfMx+6;Ch!XqdZ_uf;q416>@X|<^MirG^@41CkdFak+tfLsyJn$Qqm789$<6%pOqq|TeLkTARgG<hv%Fv&o|=tTcZNumfsfAibx5wt8;U3|X7RTv8}AY?%zG3K|zOuC%&&<35t9{p`kI)d^?TsvHFUW^U+QJ6Qy6&4ZG{cSL8i&>|)5<z;d1IgPfmjXmmk-PPg9TgP=$hLSc7L}2H;jxdqNHOJ|!wA~nQ$e6mEz=|+@Km>oNVh5z*8tP!ETY>4`$VBb8hS=FOjs7U@ExIxxSj~k_HYJ38s_!bQGa7BsCq^=2WAt#!A02T^okUGDOpOBRpS=7DT~cYR-z5?c`8l&ME%aUIEx=eBNaDeVt_K3O>)g!8~Ola+pmndv~XX!OXpzMmwZw~5|0gxuC#{tW-q}-#VYI*aP00dE6Yw%`&q-$GWbo9Sc7AS#|kRMb(!QXSh7p?^xV4#0-IFHls>Cm5h*52*v^mIwwoLoPljEzIxP09K~S1QqW;@sPSn_+>`Ef|y-y<Gd{wJhp8gYi28_(V3CU}9Pn+Vi^DUZlI*?YkYpP7Uk@LBbudwC`G$1*7*RhRtEH-V^Z%MZ+h+9ZiJD_GqY<Jjj5$OhSFx&^&TW;Xkosx^wlLTephM2`3aCAjrXO>J%NQDbc(I+ZOgc&r!YHSeaY(gQjOrQyE6GK7O_+^w5r-d8i7-<1Sz=Uh1g2DY(*Zj>E39-*l`+T}KdY5~}mEiTWq<$2L)~X5n87-a^{GhA-tJ76`ixNxZAz5{w5Qp*|Pk900!M0{%R2T+zMWt1d7a6A6BJA%c?AbdmBSIZi0|22CHzFH`94}3x!ubw%d@`Ina5au>jHOLaR%w2In`6FG6{l&^hgXSM3MqH1wVhAGE(5SihDdOBxnm3e3>R!?SEDEcj6>ae!sSsm*&XiY^xNJ5^nwVU!ziSOQq6X5xfmYNz}?X*0ll{Xav{?hlm!_Ca`D^WbliSN^}L4nF^;fzPe<frnoH3eew}{ans#cS3q*m2W_Gm?xLJD88F^Yp9!2{CdXm5zKk#sBIut_{F4a&r90Pq+Dkmxu?gnQ_pv;g~{=4Jjf7hx19D%v6KXzYO&RfcqQc96gZZ-mt`hLUW@Se$Oqyee{tpN?8uCG&&W=)(>SQ$rRiU^F48SCDy&&sYFt0h|Z7!j6?gyHg8i*-;ddc#crO(%;)r?Z}j@*!g+BZ@-2xs1x=%?$n1y%s?-LjP3rJ3MtR8^LFd5s}P!9L|L!LGn~&;&_#@&ZQZ%Jw1l%kfccT`NS2CW<=}~@mQM<M(ku}Mjea@!Z4y+A_(#wxnMX^69d(9x|__ZCJQuyNfJy53^Tw;CJRL*aZf?aGBTl|su*O9fexQeD2%NL*Vr%t4p5GW@q>gyWvL<yTmw}f)#tLRctOKlCPx;O5GNNjC((#jK;%YzSeEsHA}F$=mL80hSW}XqNQ&<1Z$!-VX}XU+?4;Q)^9H;M=rE&efq_XSBhl_<_d~-toh29Jmy=}Cy|qkS5xTnFe|x-;2>?<wF)>MjyjAj1oN5dm1*Ls(=EqYtiAg_FOt`lAt8;xx$>KhO1jVQW46{^;OT;js5E;3ENeAiZu>s_xF=FhKagZ?;7A^3haqIjQQpqR|t?Zoccc+}?F#qrNFLF3+eOWVH*O0YyUD-m*v>zU*<bZUKOf$iNAwz}>M+;$|=&3Aiv+)4o=)R)CaZ%AuJJ(U}-n#zuxMq7?9N^F2Fgsz!_9uL=PZ^3oR=KELo^x-Tzu1W<%`WTObCZ}*EE3<ZdD5F^$0v5MCAp}CE77b(2?XQ<^61FW(6GS)WPwbDT2}R3!>X%RS1n&5mql5QL$+%84YReCov-h;R=;*A!q;D|u2<!iMg8?sv?<9LSy_n)WUdVmYngdvhsB2M@YvAccW3wX<&_VIMutY_;~*RgbaW?2-rY@A6>$v$#;Vk51<Yp!vMXN|zpNyL#-rKLj|MawoC^r;Tt;%)FzI-#5Dlcp4R5Clsg-`K{diMX;>Jfq3N8F&FhK{<{R1L+?*-2{1a=Bk1r2<ky9A*_dEoExQSSKw2Oj8uTXi7H2;PK;$*lpL++9gX3O49{O-GPm+d=+a=b%R2rV^xn3O;<L9;Dtrb3<nb-NOVtB*#j*d-ouG78e;fGz|D8g)c@#>M(%Yjw%Ci2Jmz~VDMx>QwJ5}WK&_D3z&?b$NsFISgmWz;c&J&91bTFoC_vJ46=0k8lhZNxC;tCXEI-ef5E)9BtXh6@nmFDvh?JMCoilFC`K_d3@(yTC@z{S#M%YhR7iP36jMqmgh+~6K?WUYisH$KjEirKAW(!DhDHS<rE7x+lbl2(hQ^0a^kgQIHWVQqKBT88BAt+~k%(y(Q_MJGL}EIeOsSKhm=GXBe1On^un^I(*w89cE{@KoRS3YQiB_?(qXQ&iv_Rm(LxBno4i?U7+^ER7#fFvm0b>@}AZArpMkq%z5*g`0Ohklb{Fq=mowR7=j!2M&Nv*XBPN&N_99Btyu@ny;QZkA>U=|C_iiEXD7M31QgrLZ-&RO->^;wg8D^Ha@87A|J+ty}}%;&?KKlY=`pXOfA?tlFGbZB0@+P?cz<*EKQOqWzz*;%D{cP&cSJ*X@^<`Y&=_xX~wztL>KVwC&sSV56BXT&h~?YXi8q=DE*&Jl}ra?zPUABM6L2}#6>pc4r)QHiFEQd&xi#WDg!{A4zCXk=0%RKk*dst%Mf#uzu7mkis_-F60pr5Cmfh-5H3yz^(wy^P_(V&u?_2qqQ}B^F90UC=Psx$QE!uE^y{E@1LO!S~*|Y||n7&<mO?R(MocG{@VPp-$5@P1D5uPdU`*o->54{}WYh-bRE{ZpRIGzxU~bt`{!+f2WP&&7Yj*3mvyQg!~S*y-%fdcc=W<DCfAnc1uCm{jJ*0Y4h$=>ZRk?zMRN&$Q0$;!FHdX|9Nu0Zz0rw&%69q-LJm-$%ymj+ii$9${oUmAy;1^mQwuoH{Si*6Ld`ZKIqhg>-<bTeX5#Izo*IRPM`WbX+P*1Qjq#}OF`@XsimlX*xKJaZ|b#D+>jCp`E{q7<F~J|H#h9vSAOe4TzANC7JhF;uDue%SM{a%{kB3%*&TX*XjoaNZPzryipsv=^&ua2>{vD7`~H8(dZH0oaz2qFBgQNc8?hiw3QTI25E~0jkSd^n-OA3e9aQaS-d(5;x;w=WQq8QPv*mQqGEXpcW^mWN04FERLxzWj4Jm-gf({pBq9&*`x+iY{AV2`4KmZgNl!yfKfG`xv!Z6C?el+0*Pze%*N@B*KK@^yRfCl0i7C;Or0uV4jP(suI>G+DioOA_!GUJJe0Lo{!pp4}y4xbQ6c|k)CT^%119Kp0#tc|RZ+hupph1F7$CS&2)B$q%s4a4ZiU1~h?m=axFqS_&<qv@jihMQ*X&W0{zi8c3w8X#!RzJs5Fz8sO-Hzs1t2BYJXOA?Q?`sH0O=XEUaZslvUc}JNcAy&_Ti(!KM_Xb7w6+w#oWJ_kY63@ClHo;O??mi){-G<k#vEnj+6q~jGUD-oSrPC-c@%jnW6-Hm8LhJyEc>Hz|gt&9313gEClLcbc5z8;!-8N}|-F%lXU2Vw@mZ@<JOlO*6xbe=C8T5_6b3WwqI<-(OBs%TdvF8VFu!E1l`*Jh50Z2W$x+-{+j!5)JIMp+5Js}Mb<<doF!zwn1DHQ^59*8=6J+x+Ln0N(pF+OupZXKe8r}v>&jhslCw#Kpe?^ZMaEOPM!3;M<K*n}GKYH`$!T8>$mP@{OOW8Kt47jHRyzpf&`4O=nzFZ5(*72lR{VUj8;Z$K3e!WB$ig5mZsQJC^}*a=Mx{;R7_O6+fpcDDL$b*(^EZB}fT(NvIyL)Af5H~cA|>hD*YppR%neUXHH!kQrS1fT_Kzk3?nh^!VIgV6I;^j?q?Lp2M{iA>^*2)sD^l^<{bwlpaqgCezj+0G2xhpd?cq&ww8IDRG3@p^n=03vHnMH-7t?h7QV@zT;q6g%?Z1?jWukK!NCGWIy{X+4<}%to>MEB)df?R4o0TWAoDDNbx~z(s}4sLjVz>r;TvrBw_lo%0w2SfjhuD@-`TE5@aC5EF~<mvbY+2UB6{%WQ-xHnc(KepqH4Xr6y#<2m+H+3i8D=loq1-e5xScSBxwxwa;V?t>j)eZtkltxjm!38DzzS3i58QogfR>B!E3|0Wz9F*($lN3uuWR2EXnH8&&~2MiM7HL^di>!eT=COllgqwGwN7U}tCLzV$oaWVo#oCY*%1CIkL-`L2oM5Zz{Zc7Q?C|QhnYwuY?y;pUUCqiZqNZ{i?CUP8N3Uj0iKEHsM(VIiF+w~34X62SDOv)Q3g_-#zD5Iz#SGEIPNBPdtK`gu5=t>VK@sx!H<VnWDysZj(_NzJv$DrLu#PZBKKX_EyJXT5+p5yZLP3lc5j&W}xWXiUAhtyc5v)jak=(x{fso-s+=i*;mG3He?s>q}!V=hpF3L^s;^1;qqR4%@mnq?AV$}rV`iUmCuwPxI!G#aJ)F>)hkY%>zWgr~EAmH%K`9r7hc=o+)hR3&u|je&rru}5EJx8*h~jxAfHSL<>{ID*1_=uGo#1Ujvo)cNh_@xG%BE)Gc0PzWHiEOYcV3_CT3_LLGP&Kb%30hMLtN{Ouxk`V)x?$qWgFNXbOa}rgn%u}$q1z4=sdbWO|fgu9U&<BoP1dcWWDm2-EBM{5ngr9dYR!<3RnObk4jbXew@;$>7Vg^RMK+HR56XF=i8oOuENRF%V7JZ53%YUD!wMxk#<hz2pQc-R{Q8aPz-3xL_Z^gJx$<Om3Zbx5}D7oWcHf<9&ri;~4QSiHxxLG%cJ}t&N?74yW=p$ca;N^}>dR^PZCy`PYqGKJ^Cc^A_E(e`aa$)9Rh)TBr5fs<&M9l;s+9+z$5Pw^j!h|p(((9pO%##D@(*r;o<($hLP3L&vH%Ffj>Om}ELj%28<hT<mceihDW%}Ua*2F7<J5=-AToS3x<f$d?zyi9B6dXPPDDH7TnCOpydpGQrB?!^uR{xd<wfsH5s+3#a{uDsp4Zh;UMjHR6^C2557Z1^t8&v4@%muH{R2cUdbqypJ-p8EoFi9GEugcj^{T~na@I<9nz6kB`;oWPSA@G(^ezAM#^?D<VAxCrvm)gic|6Slxl5C@}eG&A}M0TR34z__96=_=+FTVfELoGnxEp;8&hB(lPJp0X^L%EO&gjRNzFEyo`N)j8H{Xe=?N%WP$1yzdZ*q$1(-wEmHmNJ<mucyQxwzl#KL6+M|XLI=FYg*92>4odgQu?=XR>1$GYVL?e4v(V_d10y}?^^rQD<pxsiM873mTsv97MPRTQm0E4I)raeBah<G2jvKd##>cijDK2=rE>2A?dI>P{|yMfKdp(lf81H<d1?hCC)Me{AxGwQ{8C_SPNqvgC84~yNz4J(0-=Nbxw5e&FW*+*ilkb{6(zIsdoW@&APBW@q#(xpS{K`=WhTerLBax#|I9Lcn1^h}hC07Gghjl!u#RL#?7|1jlxAe$+?D~R5ZfI?VtO7BefG0cV`>s9lscU7ozCCcAo;Hm?#KrZFXJ5hSux6Huw#-()Mfm^X>9r{T<)s_bWqWNo+QWBaU!hN!zD{f)pUL&=wmbyM5i&zOp_XBLDj9HllxE;2%AZNzEK1XBlmouU&bp0ZBqL$c#+Vr=*QoiNTi4oQc6}hBd~+^Nz=XRY16*Av^h>5_!a0FZuE2zEfUV<u8FrCD`p>H_DI^ltt4YM_F(b0wvQp7NwfzogHXf$LYVV6e>q0p*n}eEN@WH0Wc`BYQMj_`v}%rtjZoTFiP-$*xD`HIAiTgY<%f;fUaHKKOO28B>`mD##ylE3X-Ri-CxwBcWT{`{g!P5E-UIoZhdNjUVA+tV$5o?_0AXa&BQ3MPP5kcGqAoZ~!~5~3-o2k0sof0LEc1-puwRUH0pl*6lD)A8cb>7sr^1y4--~j}S|ccGhX&{uZhsKbfzj@6c*3V%d)cqKz`@eiB4~8h##GuN%KgunG@1!;usZ~7v7cz19XZJiSvajJo{dA|Knp0xiCi9sgL41dIPc=(>T1Bwz)D1tKsAe1r6i>>B>Y*yFIt%VB3AM>;KeQwNqOepW)>G2>*N@w(=wl8gQ~$)Dn)ygW!aG%YD+NaUwLSBZ{;$njMKC$U0P8BP&Zr{RbJgJFf7k(F%Fx05N;1=F~c_$z4qM88<hC<BB;H=YF1c6x*@fBUT1yCIjns;nq{y%yH?T7<krAII-(H9jqIOTFM1Q`zFGy6*yxsclOsa3#M3Qw|F6fziLwN&p+P#M4(x>2m<#dcx3g4l&1qf2vImzfGkQuQHwJyb=Om96Po4wPbFb-mAh2IP0oAvH<JV?_p=eGe+N-2JL0>p(m<^hUjP3G3SbE5wu7X2vmi`jmA^>Qf$`?pYuogzMYKa!BQ2eV1ou<r<(7F80Lk=MxTYExvC{~d1m-bHhK=XxP5U?oze<=C<Lz_~{Hx+TJA-}G21!mRGqH$-WAdFgl{zzCN3dUk!^{Ysmie!>jRw4)&)aD|`^fnhX$7skm>~n#y>VHG=u$Lx~#ra<8AzmGnrY}&?S32!5>_kIz{vva{QV9nxSQBP9gL)9%PnfR-g$F9qt(5p^%jD)QT0w=95yl{cI|`BugO`r}DS%2ggj(w{Q0gWF!$0t}d1Cj0U8KT`tn)4}bei2dAXsU0$ozrQ5?WBxmO6wAwIRrbBY`$6bhP>&ny@9(AE<}a&Bn~^u`G4SGK&M8zR3OvX~nzpRbvGdRDt}>Ol4!?ot68eAlUR#uSM(Sk>TTc^*u3InIuz?_s@c&x-7y$+2kK@xC_xVn(_%pzNs6DHgm*rgaAltS5NvJR0aS7-DSS9oTt2zenWAvm$8Gp>yMqxJ2}muWm}ZCi#G4-X$^}i##btBTSPmA?{+z_>vAoTA8eOThmHn*?4Zz+v#+-Te<Dc^FV2fGAmGe3GZRj~fT3zHR-Psn-<fE`J>Wrt#RQgnU!}cuqh8DOUFLJpf}!7SCod2+7jWuJ#4e$o;GrbipHFvUCu8Pi;k{(#f_w;rKg~7^dw6JC$#rMm*0`lO?GLJIz-bCZ&he*dc0->2h#{}>(aszXZ%9uC-T}xvL!}J)3DUEOywKBE7C-25T7SEwbt_{VuhfyhX+u&{KRU?Su38YAT1)K47$*ks7Zj@kl1pfN1DUzHa>@u#7#BrzsGqrNx*aK}#x-{}a;pWXy~=8izxFe8wdLbve09rY=M0R?Lbz81Ho(2#(VBp)W#o6{ONe`pTHSE_m(jGT{Xp9x^JhTe`EXAencIasw5krR6^5~fTEh1nMQGMphc*%rfJ~hy`Er1E81tcHoDdD(noI?~7jxmaVqpz|T}3ZK03&U6?Foa5Gsld*^ik#|B0))^J~A}{Cs0|=u`yD43rJc__-@Dw8o<hW85BK(9K+U@PfHDZQcE*7f29|_nt-aZHi@qrfA3w~y>kFMSzK6h-Kjr!W3?2lE?iwtRVAY}#H(uXyh$Eo^OXPmTab-mKYe`;g|>E&H3glgsx<9+1UP=&EVPWVfeD1(&`4IY&<Z%;aHpJBEbbq4ve%b=DEr4?y|#W;h^2<i?RDo=pbx*;g971~@EW2YGp!6af#~I2_jFU@7{TYIBOKPZhJl#4f>8m<#R5pO2=Bz?f1vAy$oY&B&&39kjmHz41*n`8p&Q~VOHEL>K@!~Q)agXd`&?}94MYOek4{5=c^S36n<wST+Hiak0?D5QG7RNyb!9MqB&7u*|LSsp+5`GV$1+Mva40K!Kzejgzc;sLdxKv561A`0X~-%cBpXHk;z8JJcyj%w3z-lW;2hhMH8zsO$LXa&h>-TTw&1nH!mbMw7sDMt$b*IBhJWl>Y3fJ1!MWEJwszO;CsmR506F1<|6iRo#Z7j7OCk;TI=)>d>xm({IH#ut{El;YKbqRyAQ(24*VaB=(q*Haf)(hdmf6G2LxA$OI3)E*(Cq%2i;`OtR%KGi{Zs*bxFck4RHyp|QO;P4^pI%_<%U05Fd9LqhaUeB(q6go42+f|)=NIOiOEZ2oU#wi=;hrm05KnuX?4!IwF*e_P;V!&bM*9yVI(o$5hI}CU9;8Pno@TK$@uQq7*)r_n<*AdTgPkS>~{TMtzBp!37gnyWM-ow4~U2+;9SKZ--LeGL-MhVN7hjB=+j@vm>ArevHNGy!r|r__hi=&t5u5`Y9UFv$^!b@XBsRb)|f7QHIVbX{OJkhvhXgtG0w<Js(8SyD`G*$UI`i1Vnt?Zdpxy6H!q(?!q)5xO<2LnX*==<@SI646k7uyaM$AyX`*P&zw5ViB;PqD^N0a2+zA9D?>T!W15m^<IRFvIbmO4HKr2=l$dm&fw7zGTW72E;{sJ#lj!MhKr>}<rL(mQ6YWTLU;ejyJoB3L8Abccn7|4VQ@bzFf(An=_&D?XVwhxXI7k)c@I*$LnX&B}hEKR$BgB^rU^Ao)z=}d*_CKkf*3uA1M<`~y=DRq?@^qiX;Qrd19b9}CM8gEfLRVthPy+QoT)d#Vcp%cU|%qo-yKyo&PNwtV3k&uPq2_WOKtl)19DO4;EZJaDL(mm<-Gh9|KU0Pem$8<!$sOSG!hX}t%W0^6|kcv&vw&;62qa1sfhXw*_XD(at$0;Z%KVZE?0*2OQJBZ0w9<o-Zh1~s;Jx2WDbu~TXnmBWTDm74~RX^6r%rBoW(m5>Z@r}cA{lcvq%sSJ0(F1#(f}#Zeh$axToGlV8`N|NVm_SF0%Y?Xxxs7R?HG05llK&IaYFFekH#8tw<iPDx_u1NX7!0m;6!X;h&k}Pj-YjEvus+h#RwL4D81m^-LXo1>1tfklpZYh2hY8oVu5HSuGx%2!{A-yOw#Tf)&M+n*bJ035{HaGft|}MI)p;T4-`8b{idhvTw{<oP`Fikrx;#Xw%l{_K21Xt#*PZGqAUJm*3!W(@1D;{muX6<4hcqd(G8WmmN>Vwx(W6bJz6QCf{KW^4Vt%A_o(0NEOi@u!PN83s?+ZAO%N;8o*U*|E(tvGu5DF8%hRTBPC+>Rui9^BzGCY=5n5j+Yc1l~Nap(re^Ta#Ocrt~DcKz2_wbu&l>Z2%<V(ZVKdT~pirjLks^~CI~?`wGUAmo`LUo`-^M!8DuaIx6NfQu{8)`S(t$q$~+g$kmsLw~4$Dn89I6#zo<Nva^#FMtj%5@h!GNp3`k^W0R*&29#Feco&fhLg|QdK(7xJZ$q_=jT!j2MkZ_-i44RpK>Y##n(7u3)Jq5tf$E*U)*vq44cdV7hUy`gzWVot@(lga)ML!n<7yyuPlZojOdZL+L9-^5T?)%U8}f5>H9Dgs4ApwRU{a<ZdTqg6<m_;pZGk^39+M6mT89wB{%d!U^-4K5(Xw;b6H33)IZ5E)jhW?HUo#K3-lm*^~F;>iLqX6(N_4EnTTjUlFKvWu1OMmZyfzsK&Z7$8|@nv2vm;+#!88c3Jy$6(_610;VJG-zSjz?)H+_0GI2H(1r|oe{5db|&M5GZptH>)BQrc7*77XYiCmFx4=qzI^O4oHsy;`EN`}S2+svxkTR_|v;D8#nmaX!C4Op(FQ!ImaG3?Vm+}CZ59gIvsmRNv(n6OG<6cBEq{VYzT7vQ3nkfNjfVJ!&w&cD#KEzXdyw!DaBp_W<|SCJ^_dBk53osRxZeuhi$9p?P=`=K95V!@`W!aHk=U~J`fC*P#S78a61tbpa{^EKnEL=C@+vMFw^W`7(yJixz5>Zp6l?ig7Ef!hSK7vVWa6@O+2{gfMBu+oG|<u(qA5~koZ4a_?{_eO%#;1wGvrL|+M#YB<H4Oibu|8Pg6`$AWi+dysgbb{|vJ6o!OK>5=>F~AF;#F*gU&Orr7Sgmup#UsX-CrNt)ot+zQZ=14yK0yM!(Qyw-u9v0D#q6R#6n(4An;T^`ZDek%Z*kgZreNYWvtnGEzoO4weR_B#4CAgHr|mqd=W$kRB6luG@VL3GcGo*_iBR3e{kwC#YM{7(!oug_1FN21IQR}$;(i3L%}HF(nba|t1hanp<|(ckxT1$SZ4VPPGrV`ju%=Dc)4lEBvG3+IAIT2Hb>-)hTBIo4?vk|s%O001CAcH172K)=6dS@VcbwR70LEI1Us`yqM77)=jn*iIb{AON*B#c)u`h;^zWB){-sOP)$pBLN__rPY<~T%D?9w$iFU|XJ>P2-O34%*Mh=*k(Uwv&Tl|izt0%K|k(?IKt<BZ7Q3pKUom@Qb+U)LN1$q)}i`ksa$?BFJ4^IDj;aH{bceP3Y7GN1dMuwR%qPK{u&@cR*iQe}|Gv4aq-$xY5KOf%2gNXzxCJ2djXG_$wT2tX=^!}BK|O?bQE8K!M%o!Fc>_fg0?tXc(<*i<=ZVRP|i2B17mi?wKJ2un(EAX>@*80NG}#f4@qiav)i*jR*6#S+P2A<@@^?Ror-EQHXZ2}J+wH52s#SFl0LW$gM*nyRY=Egx>v_M?gzIO?yK3<H>v3@7+$5qbFVQb;w@2dz*1sK>!>kG%*s;4{%41J0k}j~&!n+o=FMDu+`Gj%wAEqt-By;#a50xOscOvKm*3C-XM{Ld%UL09u1{JCkO8hV{4$e_B!8VmMb!nW4cFGt<24?+JK#V`~s}YP^tHJU2MZDgrKK)^VE*8zKoL0t(!&V-kSYGNZEVN2|D%Hud=XYpMDQq>Ta_Lk&umAxd&W?u4&S7xXWZ#7OPfqQ9KgqX>qnAxo;QT(r^4w1UaJE_w>hRE7bGQVFvI>b6ND)$fPxGeTNt+ag36*fIGy(Dve<F*Sz(b+8V}nyz=<kzKKDsOr{A&|;qDWz(8TtBA5%-Ftu(?zxFlg@AVlJD@8qaX-irz?oc$zmf&{{%h&mT2qMy6@Id;)93=?g57MG;w8DapMkohAROfsqvkJRu#FC&f=-jQnmkr=S=1M|ERO2(Nz~dw1BLA!<m!*{Q~+40-9jsg2g^-?%+zYIC@lyx!v6*qg?SN*MNGv(nCD|;P&Vvt5wmWgv5y0!ySoQwfSsEAToEk>IZp0Fyaim^(>~xwRQZ^)BAOXLB@e^=rSQG1zAdIVe_5vFBW5n#yB?h?%GdbwGGv}{ZU)>vLTV){XDVT3=v)MS{`k`J^>$^TV|Ma61@@vWi{ME0)D*t5RS}J55R#txuk-U@;(qh;r2{v7T)#$i86IO@LzqDlqw2fEVw-1!H4QECl6?CBg*TwOy0!>*Dt4%c8mnZwz9(#x(KcW_GmeOK&PZE(Y1V`+#CNY91=5L|gRnU$@l0?Fxrioz8mn3pYEbASYk};!wtqeS^xwbFYRcAq8a;>_p-zq+ntwp(K)9|x&wnG3a}BP;oOCZRLf~tti9a&H&@DDVWXiKsmp7kgE{iuBBG%`{{9ZNys@)%HW`)tsK<FG?I(f-@;7x;6p-PY>Z)@9uS&7!s*E8^&Lk%`5fqJo}f{dGjsSuEdiToqx@YzkUzuiS9l%uNShz}Kp2{GH?j|dx+`1Q@0K3<gTARilhc<T)uVKJ<9OQPiv`mgFj;70~Mq=hZ{N|rjn?l=md75MHH;gsI(n*;e1i50!`22!}l7E;kYp$of6RU5zl(vDQCr9H)br3BA8&Vt_Lr%Y&r>0ubiN>CJZkn9}wk;LX#MP|zi`6*ytR{gcu`YYFK7Xw@{5lfMyA6{cS@KaH>5jUTS2`xo3pzzDr{})>Z5c`nK`qcS6hq5IK5y;sgB!t{<cw)J!8W+fW`fC9!1VIS8R2)XrBa$t0JAsW)_Bu2l#52VO&E5OC6pw<Aot*#y<P?h<$zw<5aWP<y^s#Q^DG>^LM;oaj{FMkvmtM+A|D6?Vm;WT@x9zl>Vyq;jDm>nOOvk2LYpg#a9&>L7Bk>Pu{%nK27x2^kKh8cb5#>#z`ejCKQ@)b3=kS8Ahev$uMO*H|0x^R)S&Yw4u5>g)6xvmgC$nl!_t?qKF-~H}kNnHZ>&JR^fS3J|;yldO!qw+E+nqIodT>d(64QkbknNi9e^1LLqGvM|qE@~oDbx9fG{$-h;~@Pwy@Ntr;QTGyzLalSo7|_1w(0Ap`D+T8a%xxMj58@%UR=ok;&x(zB|=ejV$<lP(;t+A$&VOuWh4_<u10P>Rn!aP;F&+b6FQQt-VSMnG2DD=?dd<x8or;^TpR%tHkfrn|5?{kqKc|%sZH?DW6Tzc9ji?Y*joO}B;38r4K`NT=4@$HK+%`1k^5^ev1_l^e)V9_0atxy?Z(ETXby*(-e1nDHw~GY4$tdU4+eNx9~R%~G*;bT{LpB>v=7@dMuH-1c6)N3r<J|34U}fR@tLaR)B3f=h>+$=>%!;-zSf}xy*p!ro)ZdFBnqWYIoobk0TFpM%sLdS=bBDck5h^JrHCH*O)YcMp#K=hwq5;43ys5p&7A*=#}ho3R(njjFZ%Qj!KY}GQM&=iF{BxPqk{>o=io8Wt-d5@5hq%4gJYtDD+c6U04*?x6PbSt@QsiO%1uQYf|{0G$MFcAQ0=|~RIbF#bzEzQ$r6$lG5m-q#t5kQNFp7Okn7uHHn7`bq#_=QZOwr!52Xf9jwzkhwf|m+Jd1RrK8<#*KLXG07kSoE@|0Ru&(1ZYJH=sze5Tf(FYJhNGo3f8{!lSdo>~s_blE!ia|Sl!98eHe#^_O{wqnJvxG5Wp>!v(J{SJ2+n?gm#2@+}7D|O%tZ(zl1+Cgv-5AKtpb!RbBOK1vLK2$)i(urJ=FF*R;-e)69j?Vo=%)3P95XaXA%c9Vxj9FHidf0#u3<0PP$gJ35_=>`mHlL=ef0nP<0hgV1Lgwwb5V~rB2JTOhg2^Fj``a2k%6Lr-_Ygu11$~WIHUaL{(PwHpm6Elr*#3mm5T$}}@TAactRsg2Q~JNVh|*e-QJQoCT&QEqc4{sH*`h!#eQ{|k4q;{|ML6RCW<IuC>UW}skU&9lhr9ocI-<X+2mgeBF>QbJF{O!}a>f*(Y6g=`sMz=D>5KtVK5PN~v$QxsW0GtDHstyOeD%?_DW>fxy}QY47kik)uyY@(Gr8?+%^O_mXewg{#?(p@Lhmo`inlC0RKv%d$$c;yGyanj^yn`^gFj*0Rqy-E6RqGuCr!lL)?-~~K13&VkL+DG84^IqWnf%%zco8WU$e;TJdx<feQUrU!-^%ZQZ60SE#KA^p0N5`bQC@X4HJo-^l+RMA`L#=gR>?B=boIM@U=gNRe8<K2_Ua3@Fv!T<czRb{_Bo2hR#?-o3dLap|8jy@uzRI&#P0zn5AhkxUw|%u9Py?tg3b?gkm5$)E^<{tTEGiuh}6_Dr0+q%v(wIc`-Kjgz<yu)fNV(KC^9_mKkKIa@SC|Czy<7$#5pB1<^8zJZQ0hX*f{8^C3_$H4d_bC-{6fM@&Bk<Xs0AGo0Xqy$K|T(1P4}@T?0bCa`;P)$<IfO*pC%0_OG3H-R{l!0*R8F?8BE%PQ0F=BTceWx*9WU#R+ETQN5HT}hf58bDzTnE{!3AdS>?1_r&^C##XWtmrWN_&4O$BEGY}a&dOt=9LvqG`Z_<lEmq=$pd9DNs!7VYD%ikp+SNHo+`r4h}Ix*DhvaY7Mz~s88R<(s-ES2qPmI)>RFcQe9)!~$j!N#ofs0x&fm%DJRZ+=)HV)1%WIWxCi}NuhPnViM1i3x^qaNvJuZ0}0C#hMwY{}@5cStRF_Vg#9^O!g@~iV8$;+FDJ_%0I3{}6i{TAQ2_tfG>u{q^neJ*JRf0ge{$^7=JquSz%uIf3FX3eSJe;U0IZbV4eC$pdt=kd7SOPiVOq-3EIRU{f4LBzCQE4a-_$83LTpACc6MY7?u5k6lu5!$v83K3uA-s@hD&2;A>L6}@59^fPUxQpS1!F83ZDG7Skh-KkyBe$|;i7nyf#Eodi#PJ;b4-4r=p_3Hh37e87w)A!t?XZd|!UsIJbjA6V`_q5Q)nJ`eF0Q3cV)>x05wmex*H|bEE9`ogQq)IA(ys{X@&&Bmo;;Cl-eM5PWvqcWC$!!MIp9nH!vs26kX{_UrXc~r3W?qX&N3~v3eHAppiq2<j3g^jKT@x?(DI5|@Iv;CNIv=#0DjDFZg@KOKejZWZqWU9dDH@vRda(wnees(Sx1=;*u_TC>nP=XK}=$fLyEOq2$7OZ@L85By*=6r;3BUzu;3m=K-^rhb+$&wnI3WS8Wl^;f3VfmdA$O-%)Bv=vk5;Q_nc-~!skY_6uyT8O>gxLnaCUL@qxY@QbV!Rc30dVsQ`Soor66Nt5$A|&d4yg^g5~uAfq=ZURgnDffz<DKz*^e0Mh(>UZwJ-N+#%PO$w3`!r!hs8KbOApeOKFMb!JudCd~a0qCrI_5;TQl6*U$lJ?WEZE)qP(TVfV{=2m(bp+ULDS|C?WH<}I^CP9;F_LP2_DX72P8Dm&>9zp}UBY=#$n>wT#O%?UAwiCiDrP^Z2%}js(Hz{-9%3`}EAv#>=sboPiun3|9&BBgw{yPVffu2AfKwD#OA|dLiAQ(l2~WgymW#2Yb6_Nbs*vvbFF+#7fC~v#0dOod5<O9d1pFsjhDIQkKtgRIK`2DkpD?D*oYc40V?(sKgiXoZmD|m~kdDdh9K*_uB?>3qkH`}G7MR<M0txn)PZE%F>)`v(G`1|+#`?2#Tagb3+*X^X`#Za`*YJu*ZJ5Q46rvGqZxN3%nGwS9G{R)Ux>Kpd5CRPdtA-oTr_@#*iHj`8shx7OY~li>ivU3VZSVZ_2RhK5^<D`F(%YzwaVX_Dmoi7sV3$JOxAiV1(*L~~tV_*=_i44$g-(Y;9u+t@Lu>h`?0o;4$^ar<9DKI7y-*iX;}_q+;e=A$K;1bWQrLj&Yg&VA%tDFoejOu&mpz4cS^Ftxz=gtZJtFnVUXT{sv|24_gVy1cTHWx*L)K@d>MK1i04RJb6<NKS1|<f=H>UQqzA%{;er%Q5Nq;lLdAm|E%7&F&w(5@Z?tzhX^wmJBv;W07RGr0re5g&cL5ZzcJ!21#F=z{zv^~zt_v#S3%KM?ydQx>*5jflRsZLJ$wKIEJz5025$sx3p)4?_*$Fol9=1Xv3QY;~#))LJ?NiTFX0t*#x55q4rTo47ML$pnlZDB|!r!{e_oCEyMAd9zkLdC4T-7N4Q6nj-Rp)up?1w~-i@;ZXXe|!@}CkFH@-Jh2bA7$Hv;rsPh?^FVuA7F-!<5m|Dtx_NohXY_LcH`}(+Jm+0ZPni<O~%EGQ%UKE!xt<#YqPtOHL7!t=bRZSk0x2Az1n!v{%#K>8w00i1LzhWkd1mNhl`4#rHMw%bV7y+kuXyievyv9Dl~&{CdSe)muWuaqIt>TRNb&7PyfvhfA;7|wQ!~M?BZwunvxAIl+g6wu64QWRDXlW<1jJ8+n~3<XK>Q!`Dr!qH>XH9rO0UJ8r5^B@?KQuj444t|A2Hv5fr(8=hzOnmZTQi>+>UQRu2nEB^t5XpG{87muWmf{Yx|fpj}bq)ilvi?ah8wKaHjB#J*=gofs*#V;y|^NdEM(WSElhiyRCs6y*7Xo82;W-r4ElLj|DYV#NlBOl?Sf&-M#M*DUoA>kuA&k<`y5%{Y2I8}-sZ4)2V3R;J9KTg4;g@iMUa@QmFAwJL)->o)0R)~OFK$Ftt%yyYs$&D(z9H0G6m>p*jq=@@{ZZ9}-3c^1I5x;9|OT_#&d^>z?9NLYiM+FpQ8H$E+XP7EoEKPq1r8RF-vX7xK~rL0dDV39F{iZdw6vNm7Q#bFDqTK(biF0hFFAS1<HtR1F0W0t{8bpb`WHr2spz{y6f(^g-uX?v{jn512_v`SJ#0OgfcTcuK71|NfRU5=oKg%=iUt2FTH*bC8FXa|nqo$%!~LrxP9`Hy4&01T;mSl5}C`jtfdLq~*}Dy*&IlOP%%WG=5rNIM$I0-6Y#--GpAR|!C|?rd->E5W04`P-Buk>edWV9%6p`m)66v$*BBF2fC0dszG#dp1R|H!pQisHPAV_@1citUAHQ-A>?Y=%h`E{{A$N|EH}}RmQJEf0{Xz;FTijGFoKvgnOdrwdV1p;n8@+SUhXd&aW~lJGhh@0Eh`YlK)OAV2ETBxKo;5eY?i6S&K0SyGd8t2<QbsV<!Ds+`N`guT;T9T<vSO;~Ac7rg_Dre#hRn{AO4y>^;5E;T-?Km>e?~3%UcpcXe<KAWyb=*jD-sqlaslMJr06d;ApIWI9*d&<Ck641hjD5H>O(m+AT&4lx#!=_$?wyJdw-USM}0TR&o{f5Uy}bn%3H3aBmnBfZAt)^YNU0H>i(EczlP6@-DNd+xn`1x9Y_E(p!*1JwWKaYXfxh3A}pxRy~~a<ZJ&@c>)b{cL{lrGtnQRK7+}?WA3zO#bvg2TiRALS4e+Y_p?On3#g+4=uKST!8l1t88$k)FRWYa22&;nw@JQaz7u)`{tA|Bqb``a~_gsCc!?G0C*)+tG7(>5DJeHEnGCNeWR5IpL(ZVljVWR$y>d%`{CF5jk9>w&r@kp_+!o-azHr*JYFdcYrAl{2Zrh(zA8Bne@MF<uZ>_zae5`~sDXR$8hXr<@~2x{9MYGP`6-!vNFpGw+72()SUiZ0hT3BzE5?&Gx!>itNID}3Q&e~eqvv@HFU=0&m7bZ1XucH>N!1~u;9nGmr8wgmyczFcDx5Wu5VdUpzK$ftUiP<^rhz|}H=@F(ppE5`n(OU$pMb0BkAvZ<+%_L)2&*fiQl1-^eFUrA-ofT-y=6Aosl}W7SQUBfiY&PJOK#rk;Xb%5dNaGnc25-9A@I`(Z0ClPy?FEqH)$+Q>26Q$>;GYE$F-Y@OIrn*iK+U&Y~xP)_H-x~c~qGy|DDjO3i90RQEg=Pzr2cg<(m>JhKA$ppvCpX3cisx;^K1#uF&ICzU;DNG|ZdP6v>VM>VkOYAs4dg5)i`k0=n<VcBJ#&Gum7z(*C@p!Q`VjE@xByj}0^Kb`b7;SOYT<xsb>oloblRiw8+3GwbKRQUkW5s9K#?$QD1uF%cKfM26?AM5%e9lBK%uPQEQ+C(j@&EIE?Y_{l#i_;(|k=k1DfYX}#jsg=OBDAT1;f&iV>6Gm<4940R5oZXj6&c|_t8N@6|1S&qX9>aSQdG>rVN)74Dy-w6FY#?&vhd4NJk3`RGZ1U;`N~r|Ni>91sg%)Z7tz=NJ?X~MU1EvQ!A#FZN-}bN&@fZT04&8Wa<gxhT12^<z2NR~S0@wgL$=<ES>h$3b6Tda#85I5ePW5GxAsG|8Acrs>hMK^X-*>@sfq#L0C%RT#^}d{eUh-<0k4Vf`-8+!O4$oYiRCbfHr)reF@Vc<h?21!ZxjJUGv=r;&<vh3n*uEu|46T#s60NeR3U8WRE!ENsxi<L{U(N%(ebCc`U8V^wZwaZo1%mNVDuR0?Qk;^P-z17mvIj|Y#|iwsvC<;kViVSPm8!^zQ~aGcw8o<8M70i_Ma&=vU36hVWyHBA%Ey@5w1lR$%y>y+DR2~|P%*g06QzK7UcpM(3)xgq+5C0dSL7>=@LPgRA>KfbbQz};l$k}=3DI!O;;a*Xz+YEeZfZ@o*-h*p&(Wq4Fj`7?7|Fu1B!e&s<juLm%tzGz-sj<zQ#(2GK~Gupa;FhB!Uh4sa}yT8x@BZ6;fP9mCWz9lU{=vy3-q5#LQGwcJ$55f12ew}Jq{ef@Bli@9c&mSJC-D<#wr(QKnyF(^zXA5Q%)d~t&@-vW1JN;n3xY@A;Tu%bP+V!sjLlCj;IS8hKADMiPv4ISBv_YaKstqPOU)L;?uAX$DL#We{Ph*`~U;<B+^|8NrQ#9xIH~loMq3hVAC;(uAoH7Sk#EXNkhd}v&~@FryL-$+2NBMo$<8jQ{f>Ckfc?@Bx3>fv@@>0TIEL$HQ|P%SQjI-+gOw^Yyu9&a8Ys%Smip%4>aX{j7l~7q<msHPM-HUV4FGWKB2NFmDQw-48f)cAR^Z&x($Z%C9_HEIdx5rkepz8BH{3kRV8D5!ssV^6m!}aA5EqxdNGfK7k^h!EA6iYQigBwMix&?rYjM|J68JNqcC73&(gD~^H06WvZ&n7J67(Lyt`aJsaq9+FO~yCr<WRm?{wj=7Q3@qRM`6v3K_Q)mC@woo|AiV;9`QA*3huA<~uk<twnPX!4c3={{Hr)<ONA<Z({AcPbbo6U4k36i@n63b6??my@bEghck-X>5?kF&zgICLZvNeC1UVz%YuyKlUVx1UF4k#b{XzOM3>Py%z!tNS_BO7fmV9iGs-SexMk<8)7-h)6i=cx^)YjvBbnuP6c8~df+0x|IrQV#!OTW)wKvYR>nG%@)h7^}n@hN+X4vr=V5MxrpE2T<2@5AUePcG8>D0fc_-^^_lfm3x%2*Bcly<qTQ2fkVayHWOYBk&}z1@WP|J6W-nv$NL!;(nIC8>;^A_LffhDVcATm){Qz4zp^^@aLV@x-X8V%<azUGYpeTrF>B<Mn9~;X>=T&=LXotOQ?4V78E9yPgs-hr5~M%L}JS2Q?pD^_l7=7U-Tv9Sv%2Pm!}HHmH@Vv_UcB$xwMKhO_~mVQ^RI<fWc*SsvdijV3*gG9;(ZntqMv2zf!r$?8Y|Q<_1Ro$WNjuIFCd&`LR;fqo&)#-~M>{GAI21_GyO{d_L%<q1k-U`Vt%@3VO)^sCw+6%6T@9=wfWCc@LYi%5S_J7_VR`|WL8MT%veDc^#eC!EEih#vz{#$zw&+50~{dae^uwy2d}?JpR3k5A~$uI*Y+Z)uE}o4^0rYnps;I+N$R+lybV`yx@hbI<p{6deM8s(iqMS+yOThgM6=1CA&qdda4(0f&LPsfyoe!7QU%hKi<Eo$@a8Th|-}RHjKSi+~nRpM=kheZH+72d`YqgtwWksG3OVfk9jA&T}I6GpdAeDmYT6pkEd3DIoLP9VQKsLP#O`9gYY>A>8BnfRaND1Wr0pW}LT7<ur{5)Wxt6IJPlb5^#gM(xCxr-rjzR$7!<-PYE`?3FaSOD7*ZLA6*qG?B=E(fWk^=1~q>;WK-4oM$UQK*QN8aY}cpYNrMA0g_kU<t(@F{kD=8AC}#x=o+UQSPB%6T-rE{il|X_d36mjP9-~UNWtG*m=|<0UDR5(BwIDcX)0~ALduTj(a!W8guo_|o+->^y4mYL%{j!ypbh#!=&IAi#%hN&a{b*;=$?6kOiL=?QYQlZY%W2E!oQ=>ND5QG;jDA|EmaS93Or;7&cI`?z9+wMHkP2k7E!bu*CqH2gnnW=SXr6Ah9n@jH4oeckX3L}OPXoj$uAOfT<(;AXh98voywuwsLFMt^O&|N`T#e*t!8-mTdB!xvv}=V8t_`f-aUOeUwgVH^L1qB8OLIR&*#K;)gd{hd{3)3jBrT-C6CcBOn;>3~%9uv>N~K%H%^C|7ER|j7m;r&+EfEx)SrVhT94{F531^JBh3Q^MW$D7DBZ&98vp$^D35Bp{h>BlROm<e=0|tIR?LzMdF{FjVeEmGyMm-rRPpg;im;&LgtvTE-^de>bUo?r4j7ra?3<p%gyn2<`P_I&)I@|#vpsB{8_>OqFz4Sg&qbMcLamWxp!7{rqmkoQBR9s#h*DD`bV4_29^F448S#Mg<^swlNlsmW>?oJHlx?EmX_+(k;NWeTijW+Tz=fp8#hy80}jf5zI!^f%<BOQ5kIj>h{Fj`#g%IcxFSc!w1sDziKLlurdY6sFez2sbvjB`uX3+rjspL7v<FBhf@<m+i&3TzKofi<*Xbz^I_Ikz3W9kmPf%^Wn-wSi{TvY|aA6@Md{*Tqj^$uNNwQKA6#D0_;QhV0Z$q6J-5$!aM?R;Am`X^IkwihH)$n)5W2Rk?x1MteT5LUwBydPMf99uZ~_u+MH#*@LFg;l2i$hdLsaioWYxIw#J@^0q*<qWV2``7@C<*ic^=1)0U@m9-&~u>Uv(?km+q^`ICSR%%nhr7<a%c(ysHl#5=u$BP?XMEK}HS0LCtS#ot3`3+$rq(0QGXdr)A^8}zp%Xk|aydcMl7-_{qD@}M-(b*qA#gf85y@<f#U*g3|OObJV)<9t*)p#d3<}dsD<ek;Us94X~ex4Sa#m|ZmqG4<{%ymOyGt2C7SbLM~V2g^TvT0#B(uesa@t*(n6-{w+xU6>1Q+gAP!F9@LU^6%=wn1p4(MRdY--941&q?NG{5=v(cY<`gcoDfpIj`n?cJB6DvBY;_KFmWt0!lql!oX8qCRV1JISuKR)|CYi^V#U2b{70(X^YFzvdJN+`$10|ntR23^1sNzVx!_>FR{@LNI-j;IBw`Iyzmj?_nUwfdCcdgAsBjLk_AhYfQjAr<Un(Z#9pDvcI$HxTkUJ)^zcMW)cvVf+vyR^qM2-^k>1NDFxi=3as~*iXiPt9{+JFo)3X5f+l<<X-UT%dz8A!?pwPJJ%vKO~GLq9uxPi{nBDD1NBZ0NN*O38(xC;Bzv%3;ujthKE5Zub~u09%eB#Az+-%Sh@K+XIGYTz{U7Jbfmv69(n0QP;~e>;5JUm+z8w_R4D-p^myW`kxL2xzGm&fYeg;T&5&hiLIkyMP^G)zwddKs#5CF~e77Ky!*0*B*<a(eUJm!C2k+5T0<kR*B$;Iv=VsI<pS((y~I~Si>eX2!Gpx1NuV3G$6yg#x4hVoy`uh@%CI0g2v%ld24|BtTS7-_O)CA1bvd}<(;WD?!IO&rz;V==%STT*WBNQLyNUjs>x@qx(<)e>@=)s)Rr}U6q#vLSkvDyh-RL3Zd5s@U!K(jq_S<r6|+xD@GMu3jxqJYG{mvurha>643dX%mx#SII7%2~GF%fRC_sFtTkBIWNOaV@QJ}mFV6K|*{*(wVV#j2Vy55>x+Dv)!gXJBd1Wjf(736@?7$M!NpuzG+CGWNXyD2r|?}?olHk2+E10|MHi$A@*yG@Xu-3nC7%?8u*5uXD9A{A71uVAR#3iqiE_mAc8$SXv887V;{<pyXNR-=+N66aH?8b&>V4gJjVVl`driv~WKIHxhjmJbUAG9~LF5tI(!QzO`}lSTjR2U|nQN0|({PCW37+8r`VN8j;R9NzBvXwnAEYnX2vAqJxT1eO%-<{G0e($##2nVqof$0+yZBDLftlH(#s=#&t>c(vu76iwfl$%;bSb_!V`Gy#PSICj8Ff~|c_r56M~vIE;TF(*|3DA(@y{sjVZqT!T6e$;!&gyoiZU>118^=B-!c!vNj2e%X5jW=YT%t`wM6#&2E$b%G89%pX;dF<}<{;kIq+e8rK4zvR(X<;r1c_k&lUus)B9Ws{*YBZ<k0dsjwi6cAYy{rBt@@&g58U^Sc5E2=16War}Pz`|N!1FmPDI?<>v~@?a(ltX0N2jVrVr;HQdN9;E@C#|Zo!_b^j9UNgw<-tzRxMmoLxC&`M8_m>;&r2pqzR#=pio9R=x!$3vsY0_c{!RF#4~TBZ9N41Uy(25&-#GoUKbE;57F0o7Q9_gO*tK3R&hN7HX@sEawaOw%AGn_69>78V2gS(eXF|VleAWb?@)+RiPhd)wwv0+f`|n};p{9naH&5(IJ@>^&?I41*xJ@ShAxK1$Avs*sx2&^9a$Af6PAZS(JLkjC&EjAlxj@H&5+H@g&m;KHJ;Z58XW85!?4ubB$DRdULz1{EZEzHkIay0`q4oTnLTF}KX;c2kh?6Bz#c8Szk{ej&*swUvRHtxIm@YF48o`opl-<sWV*qVuO-?0#?1S_TQqF&#o9mWHa%rTD^Y`Ov?{{vnLg5hjoRj{RKB`<)5(vI%w$=2NxH1l|Mzwx;G&x38csr~Pvt$7s~qWc3-?H#7>cxPio1Cz7%Ld*n-Q|?aWcw(;PDs(i&`~+neF~khYc9|Y;pCJnFBeDT1T$LD<s-MT-`*Gge;4<{t}f3a358j3rh3?A>;5-*#FEaYJg@D$8-bpQfRcVHqDeP_iXyd@lPLlw1s+b<)ef)dJ`OCj=TY3I3yo{hQ5`Bl*w-C7HAtyBjw7GE|4DXw^)(1{XPCocNOT<nWCx9f(>ul@4zyG`O(UQroSU0j@`SHHnXkr-5ZAU0m=6p?wT6IbM-`IHi?W~{{}BnSos0Vkv>r*47F34HKv0=9k{aiICZy}(^ohJhd_{A&a;TygZ78A<|e(ka25l+bEM1hz>)n_ji8UKvlS29rBe&?kd2p(smTC%L<971$q&Vd)$LTDA9k*&+!%k#qX**i%p0mPa!m)n4)BThv1qwa{p<Qh{vp`3Ky{Xlv{XZIvycupm6*5W0$JllqG6F%QqRacPZM4F10}{y><fqf`v#l)eG_cTr9Y|SOrK&InhEsc@d4*fO}D3Q5&N~YSPYqV2t<0=sn&++W{eRks7rdjx*>#w`f9+ICVIA?J1q23&&<thepOh4UFWKXZTIvQnp--m_B6|3{GSAxxEnvPvE^BwxNpN{;uWfw1xXsvbtXkM;{o*Pv5BD#m&h4e=>+?=*&HgpJ@hl~ui!xxx@}{8K;w*wz<4*;sL9^!EFsP$2)4S3!@?p>jVKy>2c?8$>EATi4ChFA32f(j05diuiX%PW>LgZ<e`zI&XhZCzzJ9;#gU%2T8=0^*@HwhN%wskX4hDKob=M}g$f+!PLX{hdK%W4A3V$08+|X%<x;AF|@lCD_fl;A-aP#H_Z;*NoFLq{}OoUt3Qnh~nj@DX5Fp1O#)$?Y;DtAo@Xbwv^M9usbRYTff88_XBTC73*RLB1qPm8*Fp}~%QyL3H8m0T>ziPa^#VnML$Oj;Ngzc@%D^{QjU7U@sCwEqpvCeTU-qN^17tJN@4z7=`K)*k21J3X+3<>5U^+y?={&!=z=TVipafMb?7DGBuv%O?@78W^h3l)nBSK8RrhI+;ok#>O(dfV%48qd2;?wwOqRpVMmTd7h~bs43;>1b7y#(5JSh007*abY%jl$ENK`&!6Bp&ceph@Q&i)>QlI8@HIY^0avk!EHvh(v@To`Vz}7BM<pDZ-%?7J>Y7(9W(UA~$$mw$R`nlt=el7Nm>)5lnk}9Q6FfhJoIG0;%M&J{pWc0~y&2A0vT-a>A6pc4?K{WNuSJF%;+VkGC;rqo^p`;sH5`UOs(u62leA$W4I)|PSORF!Qf^HB#gMp>I62T9-R=H-?eLs%de9fOaz4qF70E0}AJ!ipa%z*Q4?pRpDjj6fZLQL{_(Ed5-9VYQ;vyiWYBra9pb)_oHa)S|05&ua4ux+}ZcW1tAQa;B;FPyA{q%=7&yHC1p^P+4EBVf+rnuh|94`a&UK!J?Mr_eZ7eyyUOBvqR6xwD$%sxCrX>ueUPJ;xC*Ki3vy=z)S#h(mu2=yxz#Vr*STPETy5)<br!k8UnJ%+;F%&TwV&^r^j#C~CsEpR0w$X3-K;N;u}I4rRoHGI|VtGkz#ff|(3YU?hL*Wgw@pY#-*fHq^XE~W^a3{adbP)7BKn719q#lQ8OwvHT16a-%-Os@y_2u3VA8FT%51B?zyiL~p+TJ?H{{9Rj~K}r?VbOQ2etJyZZd%c>8dS$_mT(5pFr>oQxf&Po<zdNq}-_~YK08+`Wy+$JXGf~~yYVlCql*#|Rw_J&`pM($dGQ>XY#$$FL?fm)UCZwa2B{s9QV44ErAt!T9$&z?@G7>p>dW1X@jY*3ELd|jv=;EJC%$ItAXwnPWdPA?55jLoQM4?JdJhtzozki_uWfpNWh*a<E(S*dMcqol5&HpLioWpmlV`Jq5-ubxA&@(RpC6+6a@4CgwuKy`sWua`rTF19O2NFw$m!18+@erl71y<|OUBhFg<Bz6Fwfsm@;%L<vf6P(qY$JhG2*cX(D}h{mefacWQe$n3+R-*mGdnbMEL-R=rTI?}fnJL^7-QYfFzCaT$e+e9lCp$U$^Yka-RA*nR>EjNtHpZ}f)Jf{ERx5YPQUNbB1V|Pe-5nw(A_cpN?A`wEZ)^^jO8~xL<-$MPvJfhB>^>Bn7Uk#{)P>a6RR!ZK&Zl4PI&U_S5-^u3_t^2g*1-Lll(~!m|qEBaASw~LU#~E7G=y&V(dU+Ziq&85DQ6B<031r+F7cjW??H`Vc2saJt6Z4+R+Eb+-oM*95`{F&Z7z5_HAP0Zn;AmkzmPPAL(Hbcbm#7eV-Zh$`J%Yns^Xej%=#ig|#vsj5&}1aOE@+60uc}GPk`N{eN+`3}-Plcb=Uyify<%hlFI(LQ(*FnC^ocT7-kR6AyfXU;ikFC~WAJc(bc>8e($O9i}SJoL0Q)9-6|HNX}s5YWyYM{)eXggiAmtdOFogT$ua-HdIiVGjNWV4CW=&l>WcZTs5481cqC4T`A?zO5Dg6zD22r{WQ6{b1Rb?`0n^6{(*@1R!mVcZb}gQcl_hDi+2#z#1O-(wtQ`<B}XGrFoyq7%~-X$a5*Q^AIC8iQX<g?B1j8$=*8V13MXWz2$5?=g&qTw<zhBS2+6FYl3B^<(c`(qW*lm+YKJZkig^klT@29`HmfI$`cA#=083xfl&a=Jre$v0oykiM1KkE$n%-1Mw%w=sR<~>s_3t#=8HS{QiPjjAZd|Z&$>k6R_CCTEg-+Oa$#<*?T_~7o;+T)!KnGT+N%us_R<ZCFooiejvL)%bOEr(X4X)f0Pu>b<kBu&R8ZeVOgP+CgQSMoUOAu^;mawi|9{*qY(#ii+9sx#`&T{>7g~vH$MZgn9wYQ0p`J#-(1?*}68Pw9}DQ0#OoZUmZD)}3{2WX6D#+1e~skC81Wh_l40Eu7^>poVVI`}0%TC~pZpXF*(qR8B1t5YNQAm`->S8-Qx#_ayUmNA0a1wY&JLDx!$2v+nEv0<5_6M6j2ITA^suG3Zj3-PGkydy@wQ3_5lX}&y+cw$C01aU?QLxxbh5UmruNqm45A~)Jm2Hzwzi-Hu+mrc)mI&)XcOTAX#4^NHmc?0V|cQ}#F$(g!;yC!YKe~7)t$+>aiH>TodMPVhT445BClvK>?uBayh!Y9l6sP2Gh0ph;iB)>M?&2a;MMv&g&3%JZ}qE`h?T5@>KjWqaoVsX*5FxenBISI+@*cTt~-pIp5%M=|73+$tYNVLQqYjS6r)q8jS<U$2x+-fA$1q%{$JnR~mGQSFz2AC-p>>r#-4`*ElI$g?ql=Y$=$c8d5z0)GZbAN+}IKzG7GyDp|2L~$j;kbI_wTKBepIhC?CGCUeu}6<=e~%HvuBpWc@rt||Y|<c3=BHq&1~u*Ef*f3{B4Di%BU{RJh;+IksY6Oq5hA?P{-ku7EmnC6M(RDP9UFE=PiR(iw#~E=f5F$#;H(#30`V9>we?r<#yUG*Cw)kKo*gTSH_vLkAqj1!-dvFQp0Th-z7h~2vW>FdT@r;n_6>!1w9S*gcW#wJ26ZtvIo$jC&4=-Pr_l@dR#>IMG-W!lDjV$kwSFjeq}gCH7(i{Mnk(0UFLs&jzhb;?Nsj^0>!8s~pE#dE#5R0}9lW|_?4Um$1O-VJnGriE<Ev^1HTE&v!NE5$54L7q+_9Uy^@(63NY0zy{C(ch(58X_l7rFC7KA?p7;RSJp+kA18()}xR_6G^mIUk+{a)BmEi&SJA-hxf!un;T9RuF9$RVt)dm5I21tgGrhRqia#H+W^OJ(^LfkbRp<ob2)!3#rPco&9cT_^DUw_sS5tS?%-3&V`GAu<rlg<<t^VdzEOdErr#q8D0E{2&shrMmd2px?95Jn-$MIxVmx$Jh(asuA46d?U;ssq~GaSGt!(%Sxpm>!%%DQAGq^zVO80d!hA4>S&2kr!&c#^9#VRNh`==srcsMqYOXc%cyGY7iKoD@$i1(1h$z8c>akN%FtzZpWyE=%}o4eAt9J4*4_0nTz6+@H3yB|m2dY3VmVk`s_LwOFKBxtA$l)~-IL+9M*QTh(s_5tqzBqF@1~CiuGmc+`fli;iS;ZF%cTrUg?cg$c^aYeqSq{SyTZ0Mep3++Q_R};G`SgCddGIR920Axs)!4fi1b!a1RK9mNVqiD7u&5t6feLsokcSycSs!cR{{Np#5-0XnXYjEeN-mhebspo4w2++nrT(2-Xd_`J=Hy(<NW{-9}IPRP6$ytb+PQr$}|VNveW{+y&kCt7gxxkTrOq3rFI=Zu;?NV8zIO_q46Cd#C#^5P<6(>$cUTRatrDae^UKW{D>tI5$o}3wIL;&qdN2CH16x&h$D-WlTPgj>|rxgd6~V24RJD>jTWU7L_Od2du4c#X4pn`8@|P(jL;{N5YmHkAkq&}7R<V*ypW@D%t6q%9~?(+S_Mn3u)n_=(8-)QiM&xpE9<5u_F5p#pHt~Bl}k!8_ZT&c9}RH%Ou?9AR}HIC;jkLIUOov!VE+Jblms`f-yk;^&jTl#$R=@#w<Ua20A-YCB>Yb8%01iwDt<kP^A#u5<3jN#SGJ@$>W2aCf#TpcpAPc}(1nzAwhlsKb}FD#o-OIrtO$rWW>N`L;H1bwfK{!=nFpv#{dDH6coX4T`bitS%^K1!vRfuC?LMY2$TyU?A?KJK-`uDRS#j&C_>8~D9oQr<?lE!GZ=D^52F5;6A5!8UJvtyQl@T%yYM->sZe#xLj|ls#KTQ@M+`5l<+nqWfLfiKY{7&WWaxCb=UB!;TA=(AYJVv#w1;%fa0x5R(Yx0-q6}=TgF|vMlO+W0}Dl}O6#D_A%uAG|4nu0Ht!=71+v~j92<LcnvKJe;Y$4zauh-KEH<~HD}5~zlzYIAo2WJAKnw#`)&jwG}zZzGhJ87xywU`Qv5DxIov3883sEP^`%J9aflj!9AHtaTha(Un#&+$LUgx(rUb-@-?!SBk9MH-yPFH2q}-s3?=54^kaq=2kdi6#BVa@zsD4l?8ns)QChf42MwwMWeTT$P<;BMG=_QwI(ZDSJd_W{SfzAMK%Yy6|tfEfF+!{+@uXebmp#T@SH}jlm@~O>T&ds21y^U%q6#nA0N`IaE7098*rK=2f<b(T%_n0E!6DftcLQ!lO36Iw3ZFY8AisBU5J#j$IblM=DoVtu;^Ilh5^7i7L=+V{es(!#!?ivk{a&c%ztZX2l0i}d#|L)L*H1a{l@GRU;x6-50S|cQ=<jzfCd0xp_wB4)~X1WmG=mHM<)|dWu+Ehex*OL59mIuT$jrGooHy9-Kk4~4b9uBD-0~eYcZ>M75)RLm!jKG3bwQoVT`evblu@35oETM2Xa7~7oV7+752l|!rD}j8~CYckk{`pqqS=*Ak+o1uS#0Uzqse|3#zqLp8l{~a;Grl;q7K^9fg}j^Sf;Fw+TFBMF<do178eLmIZ<fn`AVWv_0SzI#6!fAAOQpjVK85Ge&LR9UUs%m9`E2^r98rzI?FXoglh-$<ai^0IFXAfY?6|K*}PMDGO|BfDhJeahxJ&+ITYtSQ$|ohu)G`FYxKVa)#RiFB1aLr)^T@z(Lg?JHQ-(Oh#9M%wq`+HzR@o5@U4QOC~0pPtFXbl$El<^$01hw4cn<Ts&EhTU~kHpc0jh$7mfo+UaENk0F}8*X5ZZ$RlMTz#p8_l$I=Ia}1Bm$>(HD(O~SR8?G>BWt7n)aTGgtH!9R*NYSp3foT)A#P+ONDyJADr41839=pCFt+Hs0TRyU&=B3;KlE71`-Cj#2XhkA+!ET~?+uHEfW=NG4`msUV#_?vThC=AABj`0H8Mj0j;!YygY5o|2iOp8|K_9h8$t-E!>!H9HARErWZn|9mNURLW^PX}QJhD)gOwEx;q&YZATj3=8zvg(_n};c%4YAn<O{%RmQxRuteNg3sK%%a-RSIQif-d8rZ&3|-a2O=yHm4+o_{UBWb>Xp`yX5A{`b{2`GSx9g8d~m`0&T5nEbE($MX`k2PL|=tj6IMwKBU`CY;$Z-T)C7(6;o~%Bgo20(dbWHhtLWrMwmBu%Q+^a++cz9HB+M*zfDak=D*zhUEkBN=NL`<3qDI0FE%|KJJ0k1!KB6kJ}Mf7iL4FTd=vZI0faR<%OIdC2buYiU&?zxVrN)AuC3W^D$r;u+?J1m_=Z(@qE`yfkiicLL`jnhfAA_4tCgtU>&<lu`c{0rquO8oN*qgORvl-66soa_EHt2za^A!jNlZSKIzA%BUc#FY>(9`OuPlRbNVXUMe8)$7RHsa-{5gAJ!{7*EI^(E^jc`#x3^j|g_z6+rh9bYwbljuarY7Vx*cssHNjeJg))1J?7j6vs-?)IiQ!IueQvn^LxOH?>NYB^KQ<+#jDc)n6;#TUWUCSe+<ytVA=`5`QP9>L@@tjd5(EhHFt)dzs$@C>7Vygx{LQW&R`n8T95<OR2dl``)02v1j@MjRSEs_l3E#!J0uGBsCkDQcLbMSc^v_(4@@+@Dc@vk8$8n7U>A;I_}d5l$cTHOuI9g1`b1iQmLCMWBXx-`g%r!1KSQ;x=e0H~5?{D`(7p_>-hgoqMRN3oh|QM7NYM1<Gr|IV@+9BCEgt#8LOM14v8wgtu?@!MoRvlS35(6dvn^H&oqy?n^6WJTFo!+E9;jCwmqd=~=*gv+g+QsECtbia=3q&!wAJ5H50g5}Aq?=Dp?VZg=S|7b+yJUY-*UZoqd*>$A?Md$;gA%1uCV`h6!Sh(LgWnr_Q%D@&xm!W4fN{I+%V+gtTJIbguSb7)0zs7b#!#$6~%(bci0dfEMGQ<C-OBjmQ(d=JKpyJQwbBwCX%1b~kq^2(S?jpe(Fmd+&G%KqpezVBZ0Gsh#Kl?lU=RZyLDl!)8(jV*PfBhC)?W;?uvN)vyhl|n$yNZDbL@A<786CTfkHQN+Mm43}hW@76>a?P1$LkN~j%Xg9w!}5&1%0eDmetd|{b^|f8@2R|I_K%}{2*Tr4o9OTN=J&p%V__sk8vzF{ZKS`U))uJ!e$WCvJL!%v%&YPb9ZBL0}%B2b$CyX)T*=k$xS1MV)7d2i$_GY=|GgsN?}&k{g+h|G`LsY--om~D%dpm)De`Y!<Q{}Q5JvKG#bn9+fS>n3wg3a7II*8YN`Ro5@!r?z~hXj&Z(IPg06BFKmd`8(~OaGMN1JWVJocy{uiSZVe&P$<?iTxI*b$G1~2tH4x?ymj1V!h_D9wTmRi_CmIGu8<$p_KCA_vee6bm7>nLU_k$aG3O59wjiZ^?;LU5tj*{U@v5J)p^nOhGyy&?21skH~IMqsyUK=pJEL{5>AXnfHuqaliQY)!Avw~3m@{!kx`Wdc48mRhy?AC-_x-YH{YaiB7fm~{O8jJk>$gDvpTv3X6E?b1MA=p;mlLRI<f0cwzxK|7Vh?1KZ^jjjC0`gEwupNb`96qqf`!V&dKVdG&HMiu!u7rpEV%n-2Auz72ZQ`a*xp1j$oh7yc1{np`pgx7t#pYK_QL9=;2)u#GIGkG6iDu;55FYEk>(tCEnn#ryRGsRa}DKZwO!^IKuV8qE)^*;FWldj<oHxTVXUriAZF>sVqWy@X^LD>V&-U|jA9;ItC+czW)J%0ER?TxkRXu}WH=o#%<wvPcFd543ZnBle=&={9Pcc3wjK<8I9p8aRx9xXm*x%5I&iR1ZZLr~Xz!QPUV>ZAQdx2@xO1=yUuu_S+M`nu(T_&KYX*WGRnG4@pbJX87`A_>-o3Ulr#;`=;NqJ*C7(*_I->`(0cZ02M#h)5b$KP$74osw(LYmmV;dO#2Z;?>21#w9=c+s#m8gx#m*q&|Qn7?czVLWNBshWV%f|FOuxo_mVTD)BN+Xtjpyig}`8R6m;ZJ^0noEG%9W(-bAnWD&aWgoy&Rgt{XiO8zcsKhTgdxcMFnh=2Z@2LO53vz`dCplakszFr_d3L|RQKv@FwWbEmBI>UEh2>e}F^yKj8eh0>txl*})EKq)e%`zIL0%~}U>Et_b7iLZglw~|LI%-H5X7(;@C!yDT>Nr{q({v9l7Ive$mMg)2&&8<KPkF_~f}OzLV~dc`0af#2a<O6L-N(YjD0xSXD$&c%NrMmWqHL8KwkRHv5%Z~J`0`NDZk>{}9Oow*cmEa7tt<0_h|@yJImMXs((z`k><&bIQtsSDYZX*o+T>0cexC3e99ZfjmA7)LOdEC_Ea=PFvPhkeK~9fhE0WT{UcTecJ(EjK_ow)4ygG^x@j_iahpkwp;M`<ofVc?B18IkE#Nk2(0@(h>Mo1?>7k636+$=LHNdOQVq^jI3pl6nAiP(zL$B1UPYHrLE@SNhR@@ra2q4q;?9o&D2K+*N@V$ZK)_sq6LS^NyEHYZRc8hLcCYbkx4encT>8sQP{@!MFZt7OelRngYH=eUnCx2~)O{mwvR%c`KU_ut&*=oNyLs^fqO%~q}>s$cs+)cxfYgVl6{js_eAFs!v1%VK^HDSNTq^N?8?h_`@jp!R7<Vm!J@eGN3GvX8*F?&_gSW+2m)=QJ0#R`_yMAPiSq!h_~p)jFA<$Kq*X1503)Ns#~=CPz$)`b-zY4DfJSt$U1&Y|&*3eLrd;pz^hjY2Gd}@|iK8I6Oi(mjDErHVhu4k?_Edxc{nP(HT4R0H>UyNPMfG^03w45W_ls#33W?TTv=#6a-h)3+aoTgz9JpyNkY<l4MO>6slF#dtwQD&k_)vyFYBUdQ(yXid-G|zf{?*hzuWVMLc+IiHzbvK4-2zvNvrhbpNmp$8aWuD*<twZ2Xb)q2XuFNmNP+@*p$P?C~X*&{vT(wNVM`lF_n0whJmkP$av)$5+&%l!I}oX4MuCUH&3a4phaE!=AL0zJV%0?G!m^C1Q@ZkI?q3mwwrjd<kafehpSFUk-ej<>Os0iOIq#qE`YxV|Lwij@BN^M%)g~%f@aI*S;ZW&l|brEpdP*%K_(<9Y=~{qJA_4y}>rT^VZDAMk#=Ls8TkiKe(F=)G6`E)$bLPz`k>44Jny^cY|UBa<f<_I#G1&^~HjMd-#y4e%pdDFckz-P-jO(lvbK5!sSl!p*j<b&8Rd+6_r-FtA}D0V%WGjiO?Eg(vA;|Wn4RExM)SxYGrOT5Z>qrRHc$eA3ys10%2?hoR%*s=&f>0n>;Yla-ZVdH`s1N0$Ys8>Uh>ZEKm02NSub{1w*E?fzmxZtg=-%iz+hoal_n^BNs0~f_ZI3Hy-K*uQ>t5Mux>@pPt&=&dF&`<{NGY?vl}Mp9&ul&8(D4GybJb$lp<P@(KXTL=WWVxs!tBJjZcEHg;2aMj=i5R3zlgX5b1y!|8IDU%(c;sz|~^jO28bu@DP%nAm_W?CRFjJG=q+Hp1=v?_s}5zlsR0L`c6%k2(3w(TnHQlP8KiDSWxuWljJCT~333Lu!V9;pvK7RpjA|PU)&|$-8)FlG9JhcL~d<POZ~4vjOZDZh8jYC3wifjm3vBp<~?scOH;1XS7QNuvt5C^9EI6yblVH0Wg%z_q)UWULo~p-;rvxgX!7x?uZ{4f>N6s7BlB3-{*2_d7r;S^snSX8kk-nk^RsKLPd}k7)@|(HbM%v_8VX2kWTte$nm;fm67-xGcT0Zr3*Vb$qLC>A2ZWcNXkIt%r5O(UeNf^lc+3dO-S&Ci3M+{XK1+<x#Tx`;{T&Uhk}xg2U`g|696ED?ZU-$er*)i)96CnGLh*jrBbD<*;h#P{|IT8?@gCMHw?fS@BTYLw{QWxId~nto4n?xn7KjU%@gEt@dx*ei@|P+$e9nE9c?dk)3UZ^G~l%e$wvutZl<=y9N0WZTey5YTY!n>NoVvB35%;2u>u$?EuZ82|3TQ7u}}f4Ag1EU9$h);GGo-;_)e=m%NNc|Dv@9kV!~(QaYK|_R(vpdzF>iAWG=S7q0E<N1Q1+H)$=;!@l41@y&-7jScDJGsRp%M6#yBjSPiB_`b8>naVUN!ph(3*gA;9H;FpwzFr?SCugOpG#5I`1vliQqA1q26=FM?VW(i-L<htc2cEvC_29~I-gg-J~Qa|~C|CKOnj*|PdB8a>b5ZA1*FZ`}rWsRzA2Q&H&GlXCfY_cUo`j;Fz3A=wiFw$<n&CIjOBk#AT8&Vf0S&1+z9>o+Bu_n7|DAvtkU~sSqQZZRT48#VHU}!0u2FDsg0juVC^?Bt`O?mI=X92+S<CAz~S~HikHD(6qSb?urT;OYjNe)T;I^V9f$Xf`#$!CVwF=~@!KhW?Hw|VDrXwuB7T2%NV(Rt$dU3>si+#gnH4D>uFU)(J+v%tI0WT}9gX$d|{<N{<7ycR8;^LygRuGLfY(GmZ6IAIjr!G3&<Z(7%<n=do*e0MbmWqdR!p&{X62E&&{U!e#WdWK5mmAmk@yCWJ)*!yTG0zdE)^EApGs5;*B?66<J86|2_pKyW(Rt+@B@hqhK&=!9t!m0fd!nmsi;0Is%+ph%@SOKA>2^5(81)*NNh_CP}u5U;qL}uQ86Qzp~y6~!-XWSt$x%hL6-LH__YVDa*QF<EC9x=6jguFO`_K-FH9gih*@;n2YL^};4;%b+j+jaw3c-aJc4>&i7wV(6M7(E-f#vqU^zeG7$fr)x46PN`hC~DQ1",531924),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",32762},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88616},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109708},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
Atelier.market=Market.server({store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
save=function(p)task.spawn(saveWallet,p)end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
guest=function(p)return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)or false end,stars=stars,rootOf=rootOf,players=function()return Players:GetPlayers()end,
share=function(p)if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p)end end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
step=function(p)local at=carAt[p]if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at)if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0))end})
local board=function()local t=HttpService:JSONDecode(workspace:GetAttribute("NYDMarket")or "[]")local hall=workspace:FindFirstChild("NYDHall_yard")if not hall then return end
for k=1,Market.STANDS do local r,p=t[k],hall:FindFirstChild("Lot"..k)local label=p and p:FindFirstChild("Text",true)local m=type(r)=="table"and Atelier.byId[r.i]or nil
if label then label.Text=m and(m.title or m.name).." "..(m.series or "").."\n"..EstateM.money(r.p).."\n"..r.n or "МЕСТО СВОБОДНО"local q=p:FindFirstChild("Look")if q then q.ObjectText=m and(m.series or m.name).."  •  "..EstateM.money(r.p)or "Рынок машин с рук"end end end end
workspace:GetAttributeChangedSignal("NYDMarket"):Connect(board)task.spawn(function()local hall=workspace:WaitForChild("NYDHall_yard",180)for k=1,Market.STANDS do local p=hall and hall:WaitForChild("Lot"..k,60)if p then p:WaitForChild("Look",10)end end board()end)Atelier.marketBoard=board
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
versionTag.Text="NYD R88"versionTag.Parent=hud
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
report("MARKET90 board by itself",(workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text:gsub("\n"," | ")))
report("MARKET90 attribute",tostring(workspace:GetAttribute("NYDMarket")):sub(1,160))do local n=0 for _,x in ipairs(workspace:GetChildren())do if x.Name=="NYDHall_yard"then n+=1 end end local ok,e=pcall(H.atelier.marketBoard)report("MARKET90 write",ok,e,"yards",n)end
local text_=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text report("MARKET90 board",(text_:gsub("\n"," | ")))assert(not text_:find("СВОБОДНО"),"empty board")
t0=os.clock()local lots repeat live_(.5)lots=0 for k in pairs(G.estate.shown)do if k:sub(1,3)=="lot"then lots+=1 end end until lots>=6 or os.clock()-t0>40 report("MARKET90 cars on the stands",lots,"quality",G.quality)assert(lots>=5)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude for _,x in ipairs({-22,22})do for z=-70,-22,2 do for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(x,3.2,z),V(4,5,3),rp))do assert(not(o.CanCollide and o.Size.Y>.5),"way shut by "..o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)))end end end
local shot,pics=shooter()local K=G.market
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.3)for _,tab in ipairs({"buy","sell","mine"})do assert(K.open(tab),"does not open")live_(1)local g=pg:FindFirstChild("NYDMarket")assert(g and g:FindFirstChild("Card",true))
local page=g.Site.Page for _,o in ipairs(page:GetDescendants())do if o:IsA("TextButton")and o.Visible and not o:FindFirstAncestor("List")then local p0,z0=o.AbsolutePosition,o.AbsoluteSize assert(p0.X>=page.AbsolutePosition.X-2 and p0.X+z0.X<=page.AbsolutePosition.X+page.AbsoluteSize.X+2 and p0.Y+z0.Y<=page.AbsolutePosition.Y+page.AbsoluteSize.Y+2,q[1].." "..tab.." out of the page: "..o.Name)for _,u in ipairs(page:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("List")then local p1,z1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+z0.X<=p1.X+1 or p1.X+z1.X<=p0.X+1 or p0.Y+z0.Y<=p1.Y+1 or p1.Y+z1.Y<=p0.Y+1,q[1].." "..tab..": "..o.Name.." over "..u.Name)end end end end
shot(q[1].."_market_"..tab)K.close()live_(.1)assert(not pg:FindFirstChild("NYDMarket")and not street.menu)end end
VIEW=Vector2.new(844,390)
assert(K.open("sell","treff"))live_(.8)local function act()local b_=pg.NYDMarket:FindFirstChild("Action",true)b_.Activated:Fire()end report("MARKET90 button",pg.NYDMarket:FindFirstChild("Action",true).Text)act()live_(.1)act()live_(1.4)report("MARKET90 after",K.notice,K.tab,"owned",pr.owned.treff,"lines",#(pr.life.market or{}))assert(not pr.owned.treff and#pr.life.market==1 and K.tab=="mine")local mine_=pr.life.market[1].k
act()live_(.1)act()live_(1.4)assert(pr.owned.treff and#pr.life.market==0,"not given back: "..K.notice)K.close()
local offer for _,q in ipairs(M_.npc)do if not pr.owned[q.i]then offer=q break end end assert(offer)c0=pr.cash assert(K.open("buy",offer.k))live_(.8)act()live_(.1)act()live_(1.4)report("MARKET90 bought",offer.i,offer.p,K.notice)assert(pr.owned[offer.i]and pr.cash==c0-offer.p)K.close()
player:SetAttribute("OnFoot",false)me:SetAttribute("OnFoot",false)for i,m in ipairs(Motors)do if m.id=="treff"then index=i end end spawn()local p0=(fr*CFrame.new(Mk.PAD.x,0,Mk.PAD.z)).Position H.atelier.estate.leaveAt=H.atelier.estate.leaveAt me:SetAttribute("NYDOwnDriving","treff")player:SetAttribute("NYDOwnDriving","treff")place({x=p0.X,y=0,z=p0.Z,yaw=math.pi/2})v.speed=0 live_(1)me:SetAttribute("CarPos",p0)
local b_=pg:FindFirstChild("NYDSellHere")report("MARKET90 sell here",b_~=nil,"car",v.x-R.origin,v.z)assert(b_,"no button in the car")b_.Sell.Activated:Fire()live_(1)assert(K.on and K.tab=="sell"and K.pick.sell=="treff")act()live_(.1)act()live_(1.6)report("MARKET90 sold from the car",K.notice,"foot",me:GetAttribute("OnFoot"),"own",pr.owned.treff)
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
