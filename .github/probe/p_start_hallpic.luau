local PART={start=true,hallpic=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpl|0K0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se98kFi3Lbfz;KAv0Vs;1=qd{PVos{I>MiwYMXHI>{Fh4C;<#qF&$=l7$A*y+;FlJ_%Up94HLC!i8`InvMiyv@prw>a%9J9%+}YM6m$qly6va8NgAlv~as&|svR78HjEn129jHF6nPnM*!*zt%=CK*hV{QfKu_V`VX<WwT`y!nL02ElDfD`J9P`M9MFqMd0MWtZE1w4?!2Pjyi%@QEO2Oc1xx?lnZPy(n};1Xbh<thM}aH3{-2*IH^91gcx5YbsMXH#)fWg@8KD=Tf@+jdp1C0S7RRYSwULx$+OYC2djD*5iYX4v?k$?ONshKAFq9Ehk^N6?ivB8|!-*?<@s*{VgPT;51Dm4i{eIzBQTJZKEyLaiK}Y_{7qNk!^+(vhs#AN^6<FHU#%IrmApkNLaX!R({tf<%h3d+B%hlrY?rjWgVbMe^`)B|styQc3fXF2+6K1tfH!I)#9Np<;AC76{hzRL@T!gl*A+2ri7EezsPXff0O#M@ijq^6)Tis*P1aKn7I^91y14-?YuusG|<BIfW`HRE7REj0CSYk9Ak7%u2~BZK#$qOiQkIc}VUdH4mw4C{$gj9iPp{1jcAoiG)HQJRO%wRAQp@ao6co0uV&+pbJu<9)3nMo(`K1I@aw)*L|W!H!T2kl=HuReL23yXhvP{=>rk`)F9T`dKTNc3W&D|f!%GOO2?Q<UQh+wy}$rjRr_MxmJr635``_H0~wsqKO=14cW_Uq6`%kCEGWS#AO#PiJ8{Cd^=C^L!fI{1uNsSNYYnuV7Fia#T;+hF;i7)b_{V60(n4E+0E-i<3nf5{YD2Ip#T9S8#cdOVX^_^vjb;1nsu<OkMWYn@SUglKN$C4|PPiV|aUQWkXpn8|$;u$hkF(tvugSC~RC|IKpuhql%G3L}p}p9yUBnBixzOshk|5QZ5rT16GmBcHIvcjW(_ANO7Hwjnu60^)pv-|TtD}JzMN!t$C)7Tb_$n@I2a+MzNym)Kqa9TeAtOd1O={?Hp`MU_fftQIYGScsDw)|sA*q~n)YrbFQy+Ygg1+ul>a=wqe9SL8<wxi(f@6aaAT;>Ufdj^d0c5~%p~+w_89s1eV0e>>OSNe4YF?6`7q?tc6Z4dGLK_TZ_izWKV1fv2pas=B074JRk+YT=?W|=}Ot(lOwtGD#d(v4`r=&eao0XW&KQUogSCo#4`i2q`;e;|oP=XdBtwke53RNRCgbzRg1y>;eE~Frm#S)>7I3a8^bGEOVOm4Lfc_<7Jpkq_xuM|qy6SlfgRqlh2*-prrDf5JUHUZXJmbKC{{hv2)A97=+Wwh>7)24lVWjq2MR4>A=F1*Rly)$Opvc_)xujRBnA-l~9LC&IkLY`(TYOhh61tZEr%Fb)800z#44@3Y1o?gLk50W;VPQ;%OR?)lm+6?PCp)8N8Ty>%<s-o%5DeFm?ZjnAXn&c9|?LWB|O2`5RtPA#0UI?J@y>MnHEvN7F250xjghWH*J)s~xsW2;T>1l-j+c=y}i`?&*p1n=sPRrx}eH}#|ACgeXS|%VO9TcPwy8)vC0|S@D-!>&35Kgrq+u^LG)(&Z8G#ZUYBNPy*f+*fY3J|G++KN*W`g~kwbQ_v;E`z943V_K1EpeAaskz%xNoh$o>#+%8l(r;f!g?uRbR!=U5s%MEYppp8l}4SYg7)*vBD<<4g2RbCSE82iI4ON_+G$&p(Vf7a-$di<r4`AB!w1L22Gtt;g)AZh8CBD%R#=O~4K@l?62QO+>=@1op@c3;xM$EkoA}bvr=|TJ?1m72WPI;+3T4cC=Lh>>ku78;ObvG0%RJXHLN{G!ulJqaq|jp~f)+}EMl{ZfDq0g^R4Y-G*g%RBosk#;p?6$9@oI_FwD|v@sO%1V42(^Yb&Mh*SduOO|3$RKlJ|2~7*X5BZP1w(KAFkb@4ck~ASu8<NdZ72S5hhn$U4io&ig)a#}B=aKIPSgMpNdjQDrn5?0P?X)_P4QFqAMfnfJh<(qLdZXz-5Z|F1^B^i1RTyTRA(v_AyhNB+ssIafZ}N7#<7?`_d%$LDamlbLZTsrwhXW0}sO{J!Xm%SEB=PV#3lUcd{C-124U#ZY`C1t47~ld1ED{g&p~G-DUB)>K<&hwe!?-8IeJTqAu@qtP%s?5HHFXKBZA8}FaNnSmUrK!|_@wy~4jHYn;ky4aZvMngM3kCKuL_?q20vvd>oTiH8ZMRKz{)sA-M)7f0g|G&-0Fk6u}nS3iL*h`t5f^xOik}a=6>FSAh!C2lR!d)SKwB0Q`NJ8;>O@TR6i0~%kTva;=T}wEskTMcR-);LjB_{I`(rl?)`a*f~y7-k5!;D+po45H1By^(WHr&Rxt8TPR<*~aNm$mqu(jqb48LIKF8#-vf&~WU=a=>gxGv|e=85&Fn3-xgMYv%cb5pwN}h!7h*iFrho=q)PFLe+NcTGr(-d}KHe(9>~&gmp5aR8<uvArGvAn#a|ysx?pLpwsEBi4$o-6;xG^XF-g)Q9B<kRfQ@kL<)I2RRrmvE<?7GT?MPO_l|4nqf@f!=wifLd)F0?ZIuc|_0F*ku*y~GZW$<EZ=+}-Dv!Diad|9+b+aZM9HHx@q{37|OX~w?u-8g~0cH^QBc|aeubq&D>;ndvfe0VGxtTblYC+9t;<L^(YyCu5D!G%LO=2e{ii*rE5*JAL0H@<>zEN_i8#42c9!~4Kea?r{vYZP|cO8$nBh8>lc3hujcnv#V7^Lp0S~|#ust`3)qP<tOM#+lXNIXTNc}TUA{Gyg#9PU*}G!7zFqK$CvdPkKc$}SJmIwvhEh%@qBAD-r^UK63XDi!0c6(SzbqC)k!+8mu+*=8cJOthQo8L86fE45Qeh*pV^BC$l7b)+JDhvp6)CQm9OJ5uoy4$0Egw}f+TE=waR;p~oVXPk}iN2O(<&Q(!JBOIx!q^p8tiSRNrj_C|zK1e?|WxM@Fd~PRoabHt#G(~o*FrrnS(uPQbjw%FOsRCI?qTI;CWAg!|K|mmbY~VWhA$+(`c89d2twhvg&jL0?B9YsYO?}Susnv6`GAvG?bj>I29CEXZGWv6zZNn2(WtC`nRL$c#feJ=&9?Jub#K*PiMtJVnRA9PAQ6X7yBi9J&V<aG0muaVKE7uqD^{$$1<!nr<2}g)+s3aW686lNEoYv5BCF8hF>#PED91f`>xecT&R$N=Qz>XD2ua36U>71xwQ4wJg$04DZ(;K%&de<p#^mbH7Cz?fSZ5@ZhxkQ?;sJ~xnBdV&?d*8gHrESzvRS{ONXf$IB6QNJ1cAQ2#Ss<&HC~=L%lMHsY5tIG2Q(Rp3m;CX`7-x*_^L5<VlIeT6ltMRU+}0FqcdpFe)oEz75~q|}ls?_r+xIs6=fXY43w#*Y@VbOD1gk$r=lq<TMGHY7=-i|~+oR*z99!ay&Ly%Vm5wXW&AnN?Ts)>D)yTLq@_V)%HPSJ>$Y7?!rZ8)!2PfoNg)DUU-@j<yC+2&b{APX>YMMqTXUx3J*LDjg>TBAnXEo7vPD6h<yW+DgX$50HzwGAIL0HXo$SwP1J)TY*<MA)iVvDu^%~LjeW7wrwR=R}zAEWo&pX}N-4a0wM#^%&T$d#lr+xGe28pdo!xU}<cna?v3UgU*lzA_}^2EsxjbWLOk`=Twfv$mb49j=|`kGb&ex9@5q6;5T-PF95E(!J*2?5_2}wtynvfAWmo7Z<R-xn;xV?D(}wd-7(#v}Z>U&B%<mj`?Vf&CV_Gg1uqW`2RMrc`IpY*As)UqlMNU>B2zQhzzFP{}TH$Ef+C!;(|RPeA?Udee_uC<-ulQ$x*`i&b{aN>x*w=8ngh~Z<E5K0`kb@yttUYpXtoydF+DBZFG7+2+9I*%8pO6V;h1^zFxb>v)e(BOzCsh<TmDvrs0F{!TEXTsa{3Y^vVjA@xn3xaZ)~6ckQrRRZr(P&p0JuSyM8jOo~Du6}_3Cy+QxhnEFQ$nkgqnx@#2U7<O^O)}AR!K1?H|4Bxd}*)M7|7)LoeJLVys7Iu}k&_b}!)$WS!VMrEofyrRzq??wmTRv<zBMkxFcM$Wq-RrpQUg2OH+D^Jjr;``=Ad`>*cAYh=$|@3684VoO#rkh3w{56>%*;4suA*x<TWr_;8rNjjX?ywH)Go%xwsy_4F}aNmZtTBd75iUfj5)O!T<LTFo1rs&4xMb=pUqAOMih_6d{Ned7|L_X?Aw1;NOL}h(LalrW7w5#itB9jtSL@hCqr=^?4LiCaHqTDHg`V5{plk8cy32Hm$@CZY-r5)F?x&?m1YdO_lDwefnYFnZ^pSN&fZb}wMaf5JX}r<>&ZUqT~qeGj@8>IA;h3CJ)JKwDs=DG&#eapD>c^c{DVnLyGYO_@fc)9Ax_<p2*I3m#YVzHFo<Q;wUA0Xj2&Mf7go)Xc;b~2Mq+ZUq$aJXR#SwvSCNdpyRI0-+R3Y86r~V>sCbkrS(6@A^YZbFl+x+@{~up$+TQtmgh;X(ge8MUg`q(M!{H&5X=upE=zu|kCPM?lgGOtoo|s=sy=8p3&wIv=6Fx{q`SH<_)Z$+$AO;;YA~YBp4C~9Gx{?WKgb9bzeooZs@jEl@$j$Ej>+&bRob6IF&u&P6Mme3FGQQL9mUBkg{JtBKe1L$MNMWX=$7Cw$;gX?2^%vFiDnrx3!-q_UhYs|o%jfe=`R0pMPUr7`Z~7*s-~Hm86k0T&i8A(6hwlAPx_6K9IkZ$0qtWjBHMq!l$ZXJo1LJA?)A-#V8A2%`QwnFl)5&p0|7V_@dH0J@PS{RkM~Bld8kTWNxzSs~2@>*<nApINCV)nx`iu#pdJbl6VBp{(!vex`+0byw@K8mh8lTxk=-#n=_Hzz-HjPqF$xl9ov-wdPp<|a*x=#vSzJu`_y8p*6opg3L{qmx#915ar7QSodQ*-a^89$oj!AUV`rPrO@^|RK-4GvYzgt*uM0iuE$s&{NXSC$P8B06};V9D6ffZ$L|9bB>JLL!gb!i7j|wfIz9ZMB+3qE5BML{+KkRiRVmP;-~4+E5nNd9_|JR-nWF-8R<HU}%t0dFW7G*pT6YqY9zvKv^SH4qycn3Pm*#Y6JIZhcoEn_|M(i;E^Vc-$m-+d+)jX?&)T4dzd}XK5vv>(qSGG&#ZXSMGI`?omZ?#R4T0pCR(bB{Jx2}K(uxf#%J+t$<q4cj168FxSeRP7xD&AfvyE<t(09<J0`VvRU5C!N-8Wi*bWMEkNuVHm6Ad&q^ock-eT8slM<G5E|fyD0lAKLaq<=7;O$kZ4X$b=igF-rKP_}g4~YfJFzPwN#$2r+7xhA&4Rt_7RH(z@P=^B$k_Fk)1+p%*E>w+lr?na?`JhZhCe`Ev0{#X?`{P@-pe4IKz6^OnbX%BjCi#qbq)HxBif2ugYfOLp#Xilr?MTr5xrdK3%&6mb=-4Sm>sYme9;2Jl!H14AoRA_bT|QmYNwE+`X&a3!UHlla5DYc=6c@x^hs??IJ)H0#HaSJtZu1x`&y^DPDy6Jt^o&c?Fq6frh>+IgNED?C+MuZPh%0D=qBH`9N*NUrP=XFF;P3EbgjotISEYbLbhG2jEcQDOs_noTW)Du<58;=vC}ana0ShV@oZ`dykT<@LJV`IuDuoLk_>#{EWJ({ur`t3-XVXc3(jRn5^7+7nN&qcrKni^N_3V8Xmrfaq&KpLCEigd@I;cQs7u(r-@WMaZr?=EPwFhI%X4x1E#)q#N8h}hHo%sd2J|c|wL~vA2L^O_8Ik3^&&P+!2Bt%E!xKPTabIumChgndSjM7oJ?Mg{WF{vU(Fj|4qt)iufHegpvY>H@6pj$*&0eTWwv}?m%t=HnrENBIVVv<pnb49x<qtOH^_h1EQ6)7gY53dT36q5|aq+J$UF{vq)$)bEps3+MX<xxvwBp<H^s`03#)yss42mk^Q0K-rK92yb{L^6>;ps1p_2UO!s6Ua{_l<*|TLof#^1&uMrATS^TBLD#g008LfiY-PeUaV&6Qlo9;gVy0ygTFk)S5^0Y?~Usgx3YCcv@Bh8qv}jN$CFOrHVs)Cct$e8HBA6)7eT6P{-y>$=M(zMG|CPRh!5D``~25ObARbq59tKwnY|f~d3kbmMqtcsqq3&O%|=t}rQTFILdBh>c`*+6$mf6sw(gmR56<U&niG~YS=(?Vx@Rt|Nvbw-OZz#-uu$wQTLo1FJ9O0H5Xg1uw@qtgGu$*Ge6~+l91<Q}v14<P><q7SLohwkt76p0UDJcwzbDZ1vT(LZWg10>Rk$F|h+OUPbwOJ@W-Y>!hS_q8XMJFeP<c@4Xar0p8O3fcQC}$uIwfGfYrexgi$dwg{~|gXJGv7U?GR+IFyvPM`eoUr*MQcU%dSFrrmE_h`iB(I4e&uL*PrjUON9F^E%M*o+xATCg)&U?9#HO!qcDTXDaGzyEqM#>Q#iM=?FKXi)a<M6wrk=qmR;{;<U2+JkIs(vP+R<Ux@gW2Xn|Qwm{!~s@)-x7H3W6nS3?OnERnvGyor{p;QNRBARFH_GWUp|fL>C^DDPz_sf$MiGv;s8bG&aR=G-?5K#2cZ;BiyrugQKRjtpJI31@>BtK9Wv-kwjIrgd)KYmwV@cW&-uvFJ2OP(EnXyZ7SooZ8s#tSYY<=X%N$HSCA-OhxqGVBxtRNywr=%jVASI#HZ%`;~SO-v{JH50kov%qeEiEl4_6hm8F$j`uO!;*x@&>TU4v+M$)Iyd;o<ZK_|sVUm&3T5aw#c9(iRbEvR&XVoZE#l%#zBD5i+_lZyrz5SUhId`|_buz^gU7V>l=Pk^2OH;bMQe;o&QMM&&<1%iI!4;<uWdCpt${$4Y4Zx)&|0fl2jmP^KsiLSU{kdm>!rsyF$cccS^9H$Ri3FEiVWEws+8{^6uxcY8J40=cbvVCTk0gIx;@X>bT7wEb+*Opt7!XGQSQQ6fvW?26)3vF%j1yi;P<xqzGdHtE*>JMo?E*~{61PA*BsCZGVh@bV)hM>cr&GL;id<KN267t!*n?^zgPcks`3T4%(m2I3nGDK>>WM4olnuBp0BtiCe(F5$rcjo2yFGoVd(^RUgUhUTsG~_EfW*e|YJDwAYdiuo#$B5W$SOr;Zke~jw*9HG-<|+tbfCIJ5x;{OiV8Gp7s6W^G~t=5RR3TllP#hLvy-bZG?hPW2FTh1Rat#<r((<Nn<-oPhhB8(MufMC$l@aL<`6g@#K;1L8ds*M4Xatf%r(_}@>H}F18vRNcaYeM#4o_apyLt=J{G)$BuWy>A&{cE$emw1>3O5**H2Qbc)5Fc63F;TRCExr;pnVznibH@a3LT$n4ewkt7m5J(F7aoZK2O=g5U!ra=tza<<u}smP$mYt2~zt?fY!>JVBL&@A-SNWxBgK$iWNZ(_6ASYyQYWhmtgqR{T?UoPf~uV|aFIomF8TeiE+hDMZ>BKs@a&TB`%)X^Z&fmADpE+xHG^Cejmf^jGS+6i!Bu<#u@;qurBq16*&6C?wb!{{RrMMN|@1cBwBGpa+jI4dZ&`#Q|Is8L47@<+A*dmY*v0bhep^g&VBoj-K{lro)m~_Pue^vU#5Lz73p88;KnJNrjK^MTf6^q}X6P@O7_BuyLa5v2qUmBu4GrZP8G{&P&mXrDH(8MArBnYPh2({~mUkqy)867R0916J+2UR85!RR_+!6SOImOv|p5k9<LUxl>~9&1=U4N=unCDC7Y?vH(tinbcUmB5%nbSTg72ZLF?YWiZKlS1WbO5v#a7(G;e)$Yp9$+ehFIpIZjk+(vT=XwFT4+s-inSu-(aW@-nBs8tb0_kx;g7zL)TYlOka_y-vZV()Ua(%fXMXGm|Evo=N!`V}SmUF@((hSZJ%cPt6F?x%N5OR<5!%qE)iP{=CJmaDNJ}TxSBB1h5B*Iof;(O1B~J;c8J&@O`4&fv5?|vi7u>v@f+7Rh{i#>kVbU+0<3;T9qX342d;^&{u<Ij-g06QPy}1#K-^|?7ebfAA*?>M<Wz@8aS|kMjQ-64f7{ZK58Q{A_GAAEf6u7HH$qrynD9-5me5pp_+*<Q4j8_RZEpeN^abt3kn4o?4_M)#t6%yiNIErc2`VC%!WM{*L$!2oVs6%FOjev;tNY?qbH<!ggPuBRgpYF!~j0cy_Ok)sRZ6m?$Z&$(90k}rgcEr9;r*e{(CTNHR|sbuon>f<ucL}pJk(oniDm5G}TIr+Wmh>Pz5`F5S2Yt-YHKE_@vv+!AwIZozEWYX#*@5u(_X_w?GmpI7M3sQ(+*v_ua3ykm{yzw-83F&Uo9RN#zO1aq?!>y6hqYzjf$2W346gg-T6Q)``FF29DFTuC|Em`#PxmsR&P0f<nIJwx(P1Tks6b><=Zf8~)|nOF%lq+4~Sf|JVt2Oz_fR7wQ4636419$03|nq44u1d2Qp}ps6XmgSF~sUo;I+t38Raz&(|lD;+co2e4`QD8NPNF<ZQ6tC!)zxE*%HdPkmc6Lb9lL{)wAf$WQut%V>*DXnG=OiC|#SPw64h#${YJ1>d*vTpllXXSW$;Ne)PfrCf?WyF2V`kuG*9nrrVB;+_t5&Vznd|pkgM#M|i${j}D1t%ma27OQzoXwpZrSGihEy_DYwNqi74Dv5vFjKoBQ!cJik+?v^>F0t&!7xMH<M#iI`{BuJ^{AJF%gM_%#?@1vXS}joYUHM&k_Kh9Oq9^l(1Z@^pI9z1JrlfaBFjlvVkqoV3W4vu@y+IG0daEfQ~wLd@%~9>)MTH3-EwwyfrUXUV2-`UX1}xmaN3(ZRe02O>HX-brGe+KP)+93)4NiFT%f3_gC$~Zco@AY;Z;Xl{P8xL>WlO6&%_VXF{atXRP~Aow@%@^kGsk?5>b|-M#ptK&H8N++ZCCQO3*IQ%c&@wooe`4a#t0@QR?C@96;FcS$&)0<<VOK>xhfg5r#G@rz<i-8m+<mS#!tsb<o(!#-xKjhmiApG19^B@;H34kCsQo))7B%oBHO7%s9!jSk$y86gYHOzXfbH4La#T)%ps-XmKlS=7*I9`IRhUeW~#1V<=jZ(o!m93uI3@tFQ-G(Io@1gaxvhh|zdGDeETN+FB)hXF!RE>ntj@r6oFlX|}k6g+;kO7}7JY(0j+DbdU~4V3bDL1Q264*s|{MhVA;l=wpT=1R0VqR;}Jy1xJgR;!6o&<!q>fq%XH0Mt6=w;2s`gyQb;Q&RI9=d9Ez-bk?&cFwq(&C~=xt)R(x>kK)7fjRL>G^L|N#@4|b0cj+vV1*S`)85W;%=saV48CLTu&j=9>V7dT(fsj#K3NA!U?e%__tu($g6y*?cR>t^vdkzSq!{CX^h*)}0stmc;oP#FHs5@$Q=gEi*P+&4_O^AsZ*!>+{NYoR^XiisM4BzMBkrz=-obq3ZQQf;UZeE3XfBa(c3t?EX(2yd+qsFXvz`>M+?Si+CWw<-<mkFkUq_dCYDi>J~xH`It6jq{)BlxRf{Jpv<<M?e!8G#EP32fs?OVx{ThH^qkF6}zsxu;rT(6}cU>;=Q}^6415T&%-(vaq~oh+uKVO$c{hUy#xt-2@{&VV)sL)*ubxIOZ&-YnWhKkzt-dp~lfVNeUa$gVxs6|KAYf@K%DAljtSiWZo^sJNbA>8X^!zs<7R+#NM>@SvSV?g18wm#LpZ4!()D~4HX>;814zIV0i{I%@w4I%`w9qlUbpb(LH2#u&3d&4l;GsO^RhQ^AY7RHp|*jP@>?YOOd@M>j7x`IQk^KnH&EEVC_z%fe*pU)ma4GfQkvm?3LO65iE8vILwD0zjq8>Z%F7^U%QoR7C|{9Ah%0$xk!C5%2Gc(9|)=UM+FkK34O<Ucb$#vwvBKS((?Qa$I7JGov@%3{5v)`!2$?{krnI}qQ<k|x)ugP3YP{3An_mtA*U=n@-p`g4=Gs*C>|oly#Ao)5-eW+Rag~*LGE#mO{b%tHZF?UX}UnYZh;i}223`{yi+*UjmaK0S?G|`;7R*1OPJOvU>+5Acc3AzZ`feu8n8(e45yY!F_MwYvcaj?`U~Fc1nqN_cWH^Yj|#`uQjGPEhNGM1+#(ojG@Jl{s&KisFv4$aSF<`wSXXYtowD02!c>MWPDdJh?YT_*aQpd42}gB6YT^K7tCD}w*HG^xd2;0X0X?1nyi{OIJl@0azn+gktg9$udPXbIj1Qh5^t<}zAkQJhP?UNRiSaB4j#*N>DH^l@)W=+rQyI^N)UDz@3&eGrwugS)*rJ~E-BW|EMAz<mfJaibJT4@Dh{;29^<}Uvd!l-&5{4DH6?#F6h<xfXtFcjLA}(3vWs)m*Z&BA6dIUF6(*o{65U;yt?}j2ZR=lhL^UmPlwyspGn&?y(3R*(M;vX~d-8W7a)aruZvC}6uXpkHIi<3CRlJsv>9~aDaQE)<Ql3G7OvaEVMPM?r=v;n+~j`2A9OgrdcW#^oZx=sZ#{8FX_vF4zIAnrV24g)a&s^bM>F&<*Z=8V`nMtm&JMl9mcfDwyyf4MCYtA^xgq-s^MjM|hlKwu|~;BA>9I;lc@m<jqIi`JA=Wp*D7mJ6*D;M<iS7g`)&RC4p^?Dwz+|3wP%2XZe7(LYp@RrJv$aN*%Il$2JAcYRkRqjqfU<niH({Y|Y1Z8fq0H6l!|k?r(j*<9H>4KQ&T8I2oASB*tWa$V^C%q1w%G54VjoGuXxdK+X911xT|>8A#x?U<#~B&|7`5+mq?bGuLJ*xE~m?j%0j+mGg>p8ZPYVz)yA1Mj>2zsV<?&jNT*M$@p~Gt7=okPG(ceLhM4nHlDO@BCSLq-+~4s!w+kN+9IP*ztEAu)qQM-TiI#w@b*Ko6`lR*8(H`t_<VP2YsT<(#!MIx?o8ZTF9}lE_f@x#&yJ%4qurseRuW9u9<OAt~JmAQ_^>*d4*Q*k7l=~_?35xx^aK^FB1xy$`Amf;h^mjxcK0uKR0M{LbKt}^^?3z%&S_L!$<@cqS^FbfR(LIW#J{(ElxD<#$kyMXsL*Cr+AXB%a+Xz8+BTMbJR~EcG<FH{NEJz)*y>+fL#X`CM0bkqo9sOx8@PH4R^9AA)gPVj?KEzk)tO{spClq98ozibDV^Zjd&2G>hc$g6ySX+@RS(4Y4Lqkut0VwL%85|L29+89I71Tu)+2rz@2~wAuHUG6x3491TCcyE@2D)uL+(^I!x}+TJuBEVC}gAukH~|IncEg5Iy<rG|>ucaSm7>d0MEB)=iywRNH!(@zdH5RmfiCh#{5oE7~0qT$X-OK$SY+a&$iGc8WJDw|%IFSep`V8QFS{tT;RjICB<NR0*v2S|@+JDog1z6a}FeChf^k#Q8)KI#I90&oNL0FDbX8j9*A}Z6RDs*CSP5OqW&-SmP!2UOXo28a3e2wS-EFuY=}Muz<AUC%=wdg!05M(_X)Fe4ScCi>oeAnJeNWTvJaOi=Lk-GQTUUP|n)<tnK1U;MX5Uz~3H5fwX%LF;@OG1Jj-#ympMb{=ouXplGp>EXgZpE3IX8cSMLMrnD!d@BR>>hl0}U2H4nX_Rk1u=g)G%I<0ng&zEV!K`DzaIXi(;PRKs(QGMXzggjL^-h$=isGZ9!D!53UofW`HlMjsdl!P^$VBk5{qFO)ZN7!EbiZv|28HyPL@<ui$6%S&(rql7lus9&%3nyxwY~g*g<l$jpSG#5qU5uer<+vFxJQf*VOivTtyPpi(KN8jeHeQ^5q8E?ixy>I&Ujn(m<}Yn`?bi;(wtG}~E8R))QRSc4@V)jGK)lxmSNMt7`<MS_HWe}CE(MXO3Dr@NXr)}iW>E(nBlB})=nwCD?@`-kOWee;8E>-O9B0L6MlqphP@M-vB08=}X<>eX$~dKH^jYtniPvu}%@BcBC|?-|R2&?W7q*R_a)RgXNkjsqmcmKJ0|#QC;cN~N(2wBwtyF5AW@49>hG7?s)6;jn5sSClP=sGZPDCUhbnMfrflrhhQOXPUNa~xKHQ00dm;GFTkAzh7L4FwMSd!1D7~p77zhSfW^Zhie8EV{j8Q&vH<OpDh2F|Yi8>B=|DgyS*n&H}Q%makx>Kix;2ipV!S#LNtgKb@rt2T*TjexX6sRBjzJzR?0?-1D-WcMFV1PrgFOc8)G5|(mMdOhd3rM6s^Ub1x2_+bLKJ(6F&bi0OFYyzxQfHrGem23)9gP`bpun>+_dscN)Bp&a4xl_8@za4%ZWm3!O0Y*XF+DUK0;zIwMZ%gA@cd0D)`Uwd<WMX(RL2~N?QSeON8KF)z+yf#UitQyaaAW#ZA7}+csi?erGH~ApwKf11%FNo1)G*-ZjhxWXM&Y$W!F3yq=q+>^UhU078M??07mUv)O=b9&Y<@_b^MXiK%aF++I6BI5mt#M;Ttv+60TxMA(?JE(ql0IPb7jy<j)yEuBu+FkSw#_HNO34E*oZ{Jvgqp5#^D&#gwh<$)oA~307`+FO4>@xwxDD14TfwXYjgp%HLB_d#6k=6GooLrz*CC~R)kI+Z>nsLE7VyDER_8m!o;ykc=};jR#8U3^MZ(z3)VIG%5Z%~sA;{!%vn{<7X~adO$_V^5`9m6>U%NX9~x+2r6}<ihO?PN>K9wPH$YHK(1=;`L6_pWp}71<4v7&&DZKAL2oW--B2cM^4+0RZd*Q)vLYV*Xs{S?+$=!qF<l6~@g4&V!8mi%4j{Fhq2#8sgM3<uEZ0hTfiqW?ol}Wvrvb&RUfef8{doc_XKEKX%k)jauB2|WP+zt4b<c-lcEGJLo9Njpgm`K{tdroe!06g@=C{Hl9P~offg=U2VT~R{zJb7|uDMSG-Fkif+)1fk5j8_-G>~Q2ebIBk86mPcyyX4t=L|NQhK;lm=>Y~W5q~$mI$2!33ejR!xfx;A!M${%pXfYMoLhV9fYtEUZa|Wwcg=K15Z2GEV6E3?k+k}u*S}SpJTi4;K1Z`YGiLa3ipVWB1@y~D?f&pMg@seIl+uk1WzCl2{F%)oNSYGj({K8SmHLtzXu#}WK5be^0Qg2<^uHoJOp$MG$Ff2a|7h7+NKp?jbwpwU3Q%n69;Qh0X+VgKB5naSp2u)ryjB08+bq`@D0Z3O}07>BQlB*b9l$5z0kR4R3a}vmNvqixS;@D!)vH9QB#KRGoiVtG2*77Ru(HeLI-)x#~0MvWyYzoek!Uov8f4)Lxfv+`_noQLzA04agt~Mk2{SM*3<Mk_oQyweblz{;-bf46(gbUoeZFhN^Sot2MdHpryaFhN|x&znwt9RxFz}ue7hCi282ovN8`Ul)U&{yi|%lI@9<_-6>@CWZf);`b_D>iwZoFi99yx|j5<&W~ks%}b0pm{L$ynY1`!NBv(M~0x5=7YaNi&;M3(QMD+AXi=X*qgknALZp@F=?1e@+fy;q-;5sk}~p)jPevju7FXMBMY2jl}<<uFPF3Wxn0Rb5F-7ki>leixp#$)1SI`sbU-@<OirRmmj$I22opD3{eyV%M1)mIP=u*8vR+jxf)nYw#Q8YP5a2}(PzMwFVGyMa5@3q;oM200p&-+ZUaW0($PTjDr5_~5)DMu|hfrU0F_{FU^1YhF$Y`q@sne;E_5|ossEh0=Z!rAJFM+BwVxkp#iV}cr)9sB`5C&_;>Q<164eo*7VAt`y9z!Al28nvcu~G?L;LHm&T9BN7z=QwY5Ot||Y@^OYht@;2zQtTMYyKbd9k6rf2P1rCSPhUclEXq4eh=={$OwbEyyY$VIuQ(5i5cXs2)_M~f0oybNO7Se<;cafvqfbI(lo%M37S`rW<$or0oCqBRSMV1*gV{(!Hoj-RERIB-JIwc{{Dfa$=#rRYp1}lfO^IHrZDh;v|cjoicMU|CB?}lX0lW2axUPXV^qft5C$|o(fM|#vUC%BG;tTjBoaB2G*knyn^O+Kn)NSRZ{cuO(B=*01#UbFFy@!jcy{Xvx9;dp$!7Y7{#f-*L2rbBu1-U8G^GUPFHvV9HYJMkNi6P#<UxeDSAoVZjm;35TDLpMFMWb`u28VFT8oOAZ{EGA3vgx)A8r$R=ReBXBSZ~nM@AtNtbDV6d+wzZf^$Nxbu;6WDYQWYg*aF;(+*`Bmqlbi6ZwuCn`=TLbpbv~Uu!*x;lI}nx*Se`3KY+W)`-?(@LEdoi@xeB3UluC9bhkRiR26e19_M57wS^$)B<3j<REj0<_a@00BX*RvQ#@{^G5Q*0<!ePA_Z!gLxeKYmE2cjVlV{d3f}a2{}t!Z%e!;5KCptJ;4_^j2Y68w$4td5POLwMrQ+Pp#Ad6EA;Kkb*ao#|2p@%FMsQvCn}y89Y_p`exSZz%dVCSNY%2iU4F98~&H#v!iSmz+QsR6_l5&U9GR#&AjmSJkqUeNG^A~+wzXa!<nutCOh*w61)WROyB5P*;95C&EQur5e@m@E^r>%*&Y<P)#olJXms;$qhOS+TmjPDORnCjm^r#18*%}H*APJn24C|=%ac&J_`yaz!uBugSu0$vU&JyR}37O@HO(^%)7>B9nXYc@9A(xfx>r#%u{qYSrc6excz^XM&qMSqag|Ly7F0FJ+F8I&aL(nu6|gZFT!OUGc%Lb+=GkV>y*vLU9y5&>B>e^kzWQ1*_TU7(CGg}&!{-iMNZW^h8y1kGu9h-4!kR>4tsXw*umnk6s!x>^OCVO?P0$U3pCC*!aj9`%ZLtv?_Nk69MQQ3?<*nns@#y#bXVhz>z;*s-}#!!#>{p#8((b%~3&vV|{bm0e!|K?Yt4>-TArH6vr}p0G4Rp;Y^ldYoJnQ1f&PfUXa&suE4K41-0bP775UU8$I=uBpd+;a-KUB}m<y+tP0#!}WbjJ^B#iamatuV3k#Dr!j^a2GXkBHcGf^#`{O#_VUKrn>UgOZ3Tn-d|5?W)N^JCD(9Oi9*h`RNQtqS(OTC|irR?IoC?qx*{fZT!N^lbvHa|oQ21iCyxu40>@>*i9@36WQgwM-L6xN`X}Bfa^{#5BS6PV5W4~}q1!{fmO|QGBB(>jz!_gsl;Y6OMIk405#v$I1;1VivMf9-4eGCqQoRW)eUiCi=-qNs|B{Q-a5}MoxBmORstLWUY96Erd3Yh>%*ZQY?0;)<TM?p9<-FP$^Q>Yp{rYbC*{#a34O;R4uOfvmmNQ9i$1c-0iv65=36bpbwF#!aZDhp$k4&I*!+1(WMyM=;m*d}jvc_?usdtIWYA|{@x)+wEsa<k$Yn|2#^f&abPb~PJAmYJ#(j}EJA03spWOD;uEUHN{5`6Q8Rw>G26vvNE>u|QIl43RFLvZ;#ry}?~q4Diy`qP0$&vr{izAq<5!qn~T|;&WbaP$FQgYATNgG<N0F0=`?+eV+~7oli$al+tzRvuXRnf5h>fNp0cbzC=mj_0Pt|{n0P}q3W=J?moLQwBIWBP$%6LwpZ1E+==`LL7$%*>jhk-<R_o>VaZeb0(}byZ;ky-Zy^B{D@^78v)viHnOI(?E~t54b~bEZ5Jn{^Im+(gFL-Z<5_p9`>TiQ0k*^H~x9Jl;{@^pv-<DboT`r|=Mnasm-Cvc+$Dh5^`GWF$oxb?-u9%ywCj4OKYP|#YeiCB;Ptae{=o3gpafCX$Y-#{rV@gaBUL&qO{q$%Q;%4rCFr#$g<a)}(_1N1?Q-Bm|@=po#1<5|BG`*an<_#r9JZ}bLwAB{#M)UDLbjgPZ9owEX2(%$}A_1&TWv4Z9aEds}HVBYp-Qu21(4Hwn0E?(n$7bhc*%=hqyH1)~Y+;(Pd<d0SM6yPbD%|)H89dp3y%DYw)K&4(TKHXTj+}05nWgtavtVcV;bPz6Vx<Uz;6cB_14XSK1{@6x^r$_@F~=~_y|kB79Y<VD0$9rkM5npI?|Uj0t6;s$z3*IpP>F(C0&4Tei6VcWv(zv9LuJOj?l(B<4@RGr^s7=;m>S=HmO!{vu)x3K<Juio3q$T&k`P@OXYetyP%J+SnEkXqRtwBP@p96CUaNXzYig&Bw$`;F?BKsVzOVPEb*?Bxp?cLjTGy)4IwBXJt;lJ>H_U`-FLUj<;**)yc}mACS*=FGNGtQ-MC+ZJNIaoE#-5;jOghX3**e#DUtd_~x-)}u{m_B28V|<Y&o8&OS2%J?nD$CosFZP)UwDnSC1n}fp@PUDjfJ#XFhOv}(vvN=YG2Vl$tqR;@Y;z!u9BNq27`(MnPl1h21cabKOjbHKP!zD(2hcfphD#bIK;e9kD`Y~O)+|D;YnYrF4HmNMDHd>#}Z)^V#1=Vyu-}Fw%{i(lF**J4rW5P{p)67%BL_MP@?_j_3ju<(oC=G0yp$n2wiMB>FjISDhJ$!xHbp+u!;#T3z-}{$yhpz!%(bExS6XDzL-E>Oe`9iAMp5O`cf?)^V1)2^2${>s9Yk%@$qXkKOYj|BX5H*k8gy>YnW;zYS^;`#dV2cZb-_*$)8t4ku}0Q2E);2Lqrh|^v^_#3p$PcDUr(WgTu%LYm`c4aG@W>5|!}qleD);9c5k%w^)2S82^jscs($z>80M};n{Na*#8K}as}7hniirHuA*I)7MomBDlFa-9lq+4A4D$MtJtnAeKbTj6WG-4anLA~r)7>A)POme^1hi?k)b6A>3~s0F(#&AS(JeM3u@=>RSTtZ<^@6EZZlVaodhgpf>wyfln-3&Q%0j$&+A;i=%y4ILTSm^tTEIR-NGyd)Na%M9slvCHgt*_LwN<q6FzqON#mD1Z~3CEJpyN<9Lj=5K?C%~a3LvKO&hP`={`@7WyAyAg$LJuDm#0UgZk*}ePtQB$(Ze;us;xj1^{BtVsf>C4`!fnb?0p$X#Uj1aXCp~aEq(ZOlYjF9s2i8Q>6ImBda!*h&VK?WMfbD(B1T7!1tAD_V!MOdr~y*UUOjP0*O3YJ;VkY>GhV`Q`X749j?7cQ3e9^m3Nx|jL)vU9q!;y^$XMiaMqZCCV^!a<4d4C=L{hp>SHg?dCvKa_Cg0=Gky1~{{3AY9zh?=!~q=lgywF*iS3spZUi&ub&RT7-j3V3*XLc?;KwW6*=C%uL+V(fa~RFv*@T7oH}&ATqw(YVVs6oQ0EvxYtkt$AsRqP=8C~hz8>M3vV$nt@894WjldYzEE#mZbzKI8-sK!085mf|#tws%uWe0L?G9+2ifpa674o4cu(Z1p|Lh)HF16@1-1S|jCm7I&30DBD45~vwG{lrvz-cu-8jF|d`byo7VCQhF%H$k@)9o7UPC9d5fxL~dUk21=ei*Y1LH7XsZI>k`Njzzu&z>QZtf<$=Pd<Zk0$h(2CQwKPouv)F*%lf&5TgDcP%u>#nm<2qr!#A{^5R(kH_=D`kWrHd$f!MSLPv@2L_Ylyl0FF<y1L3ruCF=RsqTgx<=Xz(H{s>ilPvmbW`zV`{rKe0bmEqov+)(g-e4bwVO<LrwdR`lF{OaNRp|5M|vra#qd;Hd-`83u0SV`nn#bdbAwAE*p2noUIj6LW`zVkxVole3(o&wvxj{>AJI~NZqr>U5v1*SSaLoG#t>YJfE36>n$%&ayEvUgJG<`8ev7IEuHI~G(Q<A-i%K=6JA-?27wJ+Kygm}iCU0bu7>SZEo^-JPg)xqU#9D?QM}`;Y+;{eLhC5#Zh4f}M^2MCt|&E7F<gZddECz^zzp6^_)8hD$}ZB@yGWg%ZEA$%yAMlvxj58cbc5QW8OwmNEg|=y~`{+MZF^;jZ6fiEl~>+(4%MgE4nEcL})4O!I0;j`&_%3)tJU47!A6=^p$!2DFfl;k`H?aXN#}kJV>^lxR1pn;o<zqv;Yn?>0v)8lZp+WE7jb2LmH$sHj1I=+?jw7-VIQrKme$R{%@-dRmqpdv*5l`XRX2<D+rZoq#klg7RWY4VFd#xUyIl>+H$t@|Ne$J;*wfc*RiRyoaG+6ni2@ZE&Qz4WnjlS2ay6C8vv9^hY=iiJ{hxObB&dRt>H}G6Cs;;j$nZRz93vgEp(Q5u|};rzF@5`$sRrZb_Z2B2~jqXBDAgvAc$XD^<tb4=48?GyX|7v!Ew@Beo)gZ1Fs0##K#FB~I#69=VUXi#fWJ3e!iE-clQ=<`gvnfEt$MFNL=a+5<LfD@6L6AZTZKDmC7JEL$gN_(ES|13KMRrSf7!_0U)uK+ftUCZi@S;)vJXuDiF&g^gT1me554CF)hL5Z-UQZuz<7v|R+4tqtfHm)5{mb$fQLq^0=B#P#K{28wfl^QkHfslKwPnULyI!I+5wcJOE%{@ckLFfEXV&Y!{Pg4hr1SfUgJ5*4&x69TuC|4`bvZf{hH0lW1)3ZJ#E98L>QOzygIEuoOdk>Ki&7=}bQ{8PvIR4Kx3Eux>YngrAR*-|X9+Z_!uXe-$1;+u{}nSF)0I@(^6Na3<x3NGEjs`!Kn&D}a(FmW2TmhKg%17?#S4F{4hCk;rY3^-VLI5wF*V3j_QLkU=K{rp=uwxlWQG>S&|0GAChYK1My6X*OO7Fx|66>=H7+5LJSF&0~56`HGSDBj)%NWhNGK}5wsISn?R2A*i<_Kd1SPYpp(B0B*Tu&x$ne8m@fSCS~3;6n6Y0QXQROEGfQ{+@_W9PtZ^WZ$^r#8-fIdL|I>xuCWV)+M;+-Q(oiF43V4r1q+{5DJ3yFKm2VLgzxUFl#1sgX@nOmThFUheKfK6O>zN#v#fm7lb5-X&zC-kK*YJesHz!k}rTTQ~8r1T{t|9w}4lNfiHol6P+vMc^xsKQ7Chh-XIw3jsx`K*(atVe0?h*nV=We4tM{n>tm;&hyD=cB^u*>(@?e>S;1u}3ytaRFW3&&pCLn_{&Y~0K|7I5{X2<bCi3uK7u1nwgl)C15v{NgKi%yyz2{WOjAK~sq=3mIuPFXMt9^(YDG*&{XZs8X(Yelv;m}^s1H^_4K}KY&Za==VzH1YP=NjyC-06L`;AAe+KPhhR27c<@6yS9~3s)-t`FH2RC;Lc8U{$j%&KyNMOL?@)-GVd@9d0*--LT3e(K~;e*4b(wD9FQDk+^H83ObKzc0&@_+@NnHP<b8zuR(~{P60YCplePp@wk&Y7fJMH=y81LrlSM*P4~c0{M7Grdw$<}z&Z&Mx%<gkfGUHQHA-8cMp1nEM}!pIIEp{l71ZMPst(Qz?fShEe0s#mT1CnFn~)lJB#Cxoe^li(=+S+%U1F9Fv?>Fo2@D3Z5%CqN6&(ZjT~HO@MMsw>H?b?5B5|KjMn&4Hos?+8`CG`uWi_CD<75%Q3g>YIVs|HQ65Ot$NO%tTY6y5&Fz#YNf}EATaHutWh#hKkSI?Ie-sj{cdWc(2V2Xn=8KktMeCv!V?jJl1eOW$JUyTfMyw*Q^M{D&SCf-3r+Y%QGGFkTMH_D8*VHYaP>&bG-<eqK(a;_jhYgOw!N9L)u7Gn001o%ru(o}pY7IBcUhOoS<=OGq-;f_|MTnLuMc_cb$JK!$)T9=E*Hx-FYyY!_l{p4@Fg6k$y{bd`-avK>}gHxLixV6`c<xsBZ{HOzaRNuxb4(2i3NXfh!{CV6#m#Y9Os4CU~OwX(dAimTtV*vidux5an2T&{F)+zw?=XZaD`F=;`3F5Q7`&*(w`_ER{P8*8mt9`@h%fNMXK)CMZGyuV^HCtj6lYgEzGQLG9xLQu>$QTpSEBPbd**;DS96A-&4^5zyEJk;>^BoQ4pg{4bdZ(K)J`+Yri03FJ0UMMixoFks(}hm}o(1%LrAy{E|C~Ufzn(W|gM(Mh00wsJSiF08R}uj2@N|7vY0>EObmBC~43o3M%q#cmV)1mPd%Fh+CmcBc1m^}?0u&5CTyO0MB39p^15NQ=V6m7BTh7+NLi+<%Z}=-~AMt}3HDxsM$!7;Sg4QGEzQ@lMELUgoDys^gkDnc9n19}>Y^eU|dI>9ovj>k)<qye=Y|bU#-9;`|3{OCv2A?1;_Ad#%14P8o;vE3~TBPm*GZ)2X(dO}sEj1q_eY4_^qm`CreMl>{%CrQ&rDvN46^}CPwZaA#85vxt2~{48*8Qlt107h(%84BU)B!tSgYBMhJwU+XK;=bo5+BR9Ywob3mM~kKKXLmcfA%SI3Y+vUNx(3^%JJ-Wg0(m%M3ILu;@ML82L#VsD?rd(YQYIYyfG-i-w2mJ5zd1nCUd40=;#W{7eM+CqIHGim`8!cx!?};Jk1VnLAlymk1AZO{a|4yUq0l<I@g`ilhK#`BMB>oRSUO&EwV`Lr)Q9!eP*V)CjV_zF>|9DhdLIC9e#z4m?<sPmO4*z^sW=O=o!ZPvk1p)f6s?<U$qT5=gVfBaHT(wZ>LKs@SF8XQlhv;h)YzpvDEkLU!tSt)Htxa;mBc5(879rEn42bMpK8BF4D9*r9o5ubV79^4aIC2XuI-UdHn}M2;vKlqC;!o1vsV6%&@|3We1aiI$6&?yhHT>d@#1dUF2Shasly=wzKXyhK0z<fguKvdc9}ju0vPM{I)#mChfaGvj*h;nWx9REXIt>`v8i-W9u~Hb+p?prP|ndn>wDOVsjGrDuGJYW=@=r4pX9w3un1PXXA2A-%*V<?Iy7)R;=3nZyov63lW{J0)eSOf%Nsex}$=@btIrN6O@8K0~o8QU(zl9Mga_9i}oK8Vl3+%IJ#EP60ua965ydOSym7(^7x=7y&K@1+#)rK?&K;-RY#%fdTkp8J%};bu4!SbFUjBe*<f~JVa^go%KfX-MJ9kMt;kMH+tZ<x8Ej;eAi<ONxwyz#iPK2}W7}98%vFXrHZA$8qd!M@xEe2i9X@Y&JfatH;i!zpeG7In7cyuonrb=3FUQI<LX}}`fH00(C=Qs-yzrLfHtYX!Qoe;YQNsyxNI!<XIklt&D|EcufQXZY%Qf*bM-^2EUrfnuc6!!LjM_qwh)EmPOf{*>FWE0_uMau~B-g+(5|&)<CWyo@!j0&^sUGH3BuT#t;2^$|`lf~kxG_Wmk@WSmwaD-sSA+b&mfFueY}ayN=efAET)HI~eY4|<XmTfd0GxiqL>t~5C8Q(T*b^^~<BzvNLm}%t*AXyrO1i-Q1h~E)SQ)B-1>YZNA&=WQC_!{gYR+M_0kU9Uy^Ar(`9_ar@I;C?kK_%E*mWnTAB#<OtE8EH697WkR^<?vN@#i!<v=Oh1B%kLt~EuEa;Z8rSr<nt19ehP=buo=%0%mkUgcm$<1TKr4d)<1(==7ya4Qbp`ezztHJTt0jjiYMR`iLx;y`Mbi(D1p^K$y7;;1bq8M?!ij4;k@JcqZ@Igsbxd)fW;#@!{;iJZply@#F1j}ISHLcVJTu0H^S9MimX<BKZ`OjQa?rcK5oR^KprWTkjr?d$rlO!IVH%r6xTzrRkMAW(y&o_MRZcB;=|qazfOtiPV^{1E77%3;`YTJef8-Y?~R!(04fKP`gTe(u$aQb>>~SXdK(LJi>n&~_F8Fcm>w9~^9JTrHfUgyvlb;7GyTtp|v;k`Dq7DSr4RDpZR;lJtr)mTG|-KPF$;j6t-6gEU|P@3Fvp)$ycfKhGN}W_G%d(*JQWYK(+L;pBnm4LVOp;Naql+O|FvhfuW7Br7yq^S)MNe6)&L@E+#hKLf^U?v$}{-WuUC*6Ev6jJZ^00mdpKpi>8T6QZw$OEeR2&LqOOej0jlpjfFVQ81Uy)-GnSs8rGngR|JxQW|{MMa3=RpxL$&J-Q0?y{WaBy_+vc;AW_s9vDm7SaVuAdRlQ8L&tfiT-rPR{RO+5Zfw`Hqh^#aurgngbCH!vO^l||<wY`V1@$M>(UH76%?f{TgBdQC6+fM&D^cx(Po)wm_vqJZy(g?*=7hxI*%#=B7u`q7oolI#;(It8+#`aIZttc*fnG_v$=(}kaNd3kmTZtKO^C4TmyS^_NUG%((=aG%BR%WBMo>q284nJ7X#yjB!yelIgaPVg*$*nOLyQ*SdLUiR5CFjXZXtcA+l+w1qXB~siof<S_ty7}P<!_K&$XF*1+-uv36#!@`0E;P;A5Q|y_q@VIICo)+BurIC@}gRXPa5u#YPy9j=l?h+t_5M90G(*7b+9)GN}|L;Q@FDN(!JE{On<HmGR@~j~EVi;C)J?PYz~j_m!(+07;G0-qi?@P^(@UF5xLpHV8&KtPT9jpNaIMFO#)|(}QRx<)C9|w}V}9ki7-=j`=@!$pJ9l-bEiR%?(n1mQ;}EDS?>^SDjxAhbK^9r-$svKD8UgP8&k){wx$@ekEtZh#f;_1XjRs$0lp`vn|lzR$ADaxNZNpO{9v(6#JkEq{ukSlwBu((s}rG+zH4x15mTI6G9C9T@7f&`Tkcs(HIJfK*Dy!ms!6b9uR?g%ho7<WYWTtb!&l9g$f><>^Ew*_K;?7#Dg#aRTf%u8$$dSO^$4yS8vC3)RB+V6ulx*F}QkLTIi%!_%AKV8lZ%3EOFJ@&}L&QZs)i0P#f-U`EuMH{HLV;h6nW1O-bKs3nJt<QXwx5J<A;B6EG5Q++iO^84y{zAd&*e|L5SkIA3VHD{Z}n5h9;oE@FMgxA7yXNV<eb8iOxt1_mkCR1Fxf_<Bso5#+6zDPCz{FJXj;iruxv;Yf9N(dBmEiTVP##5tc|nbI8iOWp$cpZmG*Fohg?+{1ovJQm_omWZ704@c9NBc-wSFam0V*f4hM6;75mN_G|tfSfy#&q<fj{@KlxG`Vc_`Q4iiX(El1*x(MqLKI>WA6$SxQeK}a8SG<=b&C;KivpVxv3T!L**$8Sgfy(RLF@ttuq)mFws>YRE@)*qh25<VhS(jA{@GAc*qR8{^+UjxJMq0u55!r(DyV9oD0zP|4Iq{w3ns9bIu|R_U~$fgKl}sUF~}-^6|PGs#?bI$$gvtb<yC~C7v%f~P!n^rg(GrnwlBFU@=dC-Ln+f!$^Nz{6gA<gh%uj{qM^)=YY=B4e{jApMqRIfHnep!(V-9P{2f7c#Wskb<tqrHk;pYj!y-IO49+`%%)GKV!<8#6yf3kUkm*%s!1E9H6_Lk?CQt~9w3k)~4ywLp*lZ3WUMKxIE?GZ^y;Qz=t^4mGS>olC(>_PjN_UUDn;Z3F#cLlwXVTw=f+Pyl;1Ur!#0h?#Aa<SnrJ%VZTUW_Ws}_nLhT_#ti8TJ)0m6cXYDuAf>^7)fgDgkHf|`O`Lhwg;imI;-hk~8G11MMo;E1>IGY=nu<_c&wsdSqNeni9kZeT^(JLAIOWcn)r-*sGINRz`%xHVQ+YSU1g;PUdfM67bMC<so1V6jU~Z09giL$?jWvi|Bi5$|ia##UCr>Z6Oht}d1^(%*8W%K1IZzwvTZ`Mcg$@eu6SH($}FP(HTpkwPF4lap8`iLr*8V3I9s>9BCRxvSbZ!}SVIj=o_Nv&T?cR8ESee?^HG3Q0L9cOa|6McFs2MkbM^<O((j$JbPZ7(~cy$NxrIt+F`V#iYwDqG428GS{5jaseK)cUO+$)#{e>GrjL?#Bv*i*$0FR4CRc1{A+YM0WcONpZ06;Jth8AB${{YL@sepqrRWaZW;;t8<4lbSfL@BPwUWd0&nfoui={pZ+=#CTs5^-`m4Cp1>V=3{^GauM7%y~rLP%Fv~vf5;G)&8PVF<axz~<+|D9{V5N1o(AMxaCm%Paa24Hz7WUF00_Y!XdkqhR!LXxb_dAWIVF!??os?uM)4jjWc1~*HHC1KwH5#mxRXl?f<NI6)Of8)0+y0YIXXKb9t_~cdS%o`ck7Ixw{8C9Ep9h#}{b!`jk=?dmYwL$^EUzsrIk969A$Y_5)>r55B4do$Yu1zzbg?fP-umfeO%3YROsT9l?2@34e%=1~y!M87Y%+(_GGRZy0L9Xh9Kw2Zts9`>e!ws3W<wX-BmIWsepx)l)dvOaTVy>C=stDR{vFN3TgCQ1!)Yn~igR*ZZ0uLa$-u{mFA0_JqR{L~eMP$SshY@z+CP0jJFz*_&34=n(e&5DQlQ4`J@L;H5xKqL7t@0f*{)id8idc1iT+IES!d#KsI`Njah*&!>7#7FzE303OX=5Yi?DS@4w1F`C9Q@vhJ)H+@=S+tSmx>Hj!vw=L3PZ?uxZ@Hzsir-Eg!=?%@6%K!A>>RNG~=}(GYbgZ<%JdpAj7tkX+rPC>*^Q0osJ#{OO^^+i`@u-!?sW;Dk2VNdZZ5I*0fUg>2XQ-jnEIXgzEIJXA%@OtTBqL61^_gvKuVdmT(q_+RP$S)N+f_CZxTfadLZikPLQm+D=Hqb?k@htq3+v9WAlOSps#$+7ZmikeAyTT6rOr_w}N6H*g4+w|iQ1j{zQ4N=^e?HKWe=-GUJm?VyxikH}TOOYR=mplXo02IVA5Ju4k(lPKS3uyLp&s4t}>#r@zo0XX?wzM?#9GUC7}osd^-z-t7o=ORQu!U!R8#eG+KHx)mh6L+23;vEY;H?eESL<4}C|G%mKrV(UA?qiJZ&Sp=E<r!jP=bxrkIgL&8#oy%iP+pLjdSXvvcq#3KxZEh@`D|jlx5#g4E0d*CJiAKuecV9G9O=}Jo^i?pFTC#uDU|Xrzx328n)DVJSXEP#U{s8J$y**@)W))Q8GH(Kuvu5Zj2xA}Cuuwk{YK<NH(zth=|{ALUB(~<et=prByI{CO#4-$`rj)FPq+Sarl|vQ`+899C2C{;m!nv%X3P`gI`Bg*eDvy9oxmC;431Zn!k4sMr)Th*JvnJ7Zp?w9;l+GyJyMzmBzMOV=aQ$sqW0RGl;;y6+&GZrI57vOG<npROp@2C4w?~kIi!2MA|;J?TMJYX1N-=0&5j4eAJxd<c(&H|+?HY_e^$&bqC7f_rewWyA*s~isA<J4q)n9K45|iUJ@^lcs-6=#-agC9g$v5txycGt!fmeGYJ0w1^R~lpL=_}_G26s)TSQl4loP0Ha;A}U(FS;V_N0<h!d6}o5n%5;l!lk+2rP`^#WB?!XE2_k0eTV3whPQaG9?(jeM2X#ss<oBLuO-s5b7`*oZv=HLL88h*Hb5Mhr?nYt$9`Dzpt~5GaVC0B$dC^pJrG{2kIHH4h8#^NF#qrS<QBIM|@E`;%ru$a{{oM2&sE&Q^-`CWd?$oJv~;M65@G22>^&PbF$L0ooX4cHjb^e0D};%2Pz2&O;KqScm9e}7q+AV5NeA+lRrjgb&?$m=K~2L$C+LC6(cn_h(&5B!_X@08Twp#uOdfj)PAxnh1wjEc=FiU><8#eFEEVT{G0+p<FV)2dq`Evl{}R4T!otBMSj%fk06joF6Hg#_Gy^cSV;+Y;R&IUw|A(-w4>PrF=B`)<@OCjK_-JxRU%q_Z`~2DW{s@`tiUjLkCu`xo~mVP_H5Hn{m-F2{tnJ9e>P1cV+xPuF23mZQW`h12;C_d_WJ|F3?d3341JRyYRlD22TnaKL2vp8dfUH2!~Hv?VqbGT<oUhPkrrl=Z*4HXA^^L|km_99#*XgPPOZT~=;K35iDtol9q1*;^y~1S%A{Swo=TD3j8ye%nDR^l?}4p$r^=&MqKQmImZ}bVi_dR2V0*Y4S7jUh_nrqi+*6<fe?x52!^bvWX#H7;MrPqmcQ|9;d$aQPDUJLV(&>EfQFvpQx!k;#OLBXY*%3_g@Z2m4@aQBvr?W}YR2qJKdPYt9+<TPkTdLAjAPm{2i8D9~MHfeqj_jUe^2Qlwttt>86J6pR7i*ag5<54eW%{?S{dMtiwBg`!p?3|jBvzhvVLyB6YTYq92}=Et5^(ak0y)?VFkfkdF>Pes?||I*FXciETl6?LjS|u%&5%Y+r6p|l>b`&G55;hJ;l12@L~c3<Z~dM7b2ZAqdbctgS5*Cm(_AI-fN#3Bomj}C$BDr37kv^fBOmd~Q)-aW>!;3LQ=Mxz(*c^J;cT<9>5$tw(@@g{>eF^JU9EnSD}Aj50}pb*Du2I|>rv^>zY>aO{{wAdK`4P$J$j>1eSm9@Ah7f%(Tmlk5qW=|p}pa<{r_sOh_fB;>uqPJb%-(BK>_0uPV^8^Upcf?iJ5C13amB6q#U75@hVs|9Jw6rRocA#ABL+GxeXF=q5*Lsf=O&9)U|jHiu`=%*?8b5AJc9-um?DA*sJmg5i#FIItd|*13;wy$skm~Su`I7vo!67=OTzc%r}?q??JKAfzJ!NMnf4xi((lLHV@@Cno&LVDj?9j=B6$b-9%6~mcnLkWf7!bIRM(Hdo}clAu@HT>s#wa%XBnq!z#Z-8$C}!?&Z0F!y$lrMvI62ffLSguH+EQcfj!+*z8gz;pg7vE&KsRb&!uds!)AeT7))HAqVyM*$(D*l;3Ju2d0l{tDwJ4&ZQ@t<~~+=lAv2k7pQ8T$-+|+W|73k=gErH0?)ChA2p=;SD~dnSXU7L5pL-Gqx__l7AP=J9C^4qcqK#>Ruc*vi>=WtY$`mA^;V#SfDgy`JU`E42jFJ=RKY*W&<bM|V>Y!Q6@&Ilt>2~B>*?J=uPN~IdBLL%sQd&*8q0B9sSW<gKKqMhg>$#V5L@Y>9OSE5Sx(y*x%IOAkgM_OCCJGoxVVNqUv!a;@gke?4|}*QC9)z+bxRM&86#$!P)kKUbv|OfLH^0BvL@7|_9lxGF0<evz#@*L6Tj?=^ot@g_B<E@n&HLv<VOWOWlMo8YQsn}pd~2`JmiR_|1O|JLwQTLb=Mq;sbnR{+-~P-JuCol0+1$SRtWH(?OB3YXSOm#v4+9YAi^b8wdUUT$3fBQ$!V$G4P80aAP6d`>3}YD&iRujM+f&%(nlT*a`IYTfnhqso9tV_Y$c67F^x+9BnS$Dml`g2&(AzKar>rq7Idif@6G@0%k$@&(l<x}&lN8wlBC0yUFwF@PEW%2T#JnS01lyS62`r@@DW6HT6-8Gx$r7cxM8gJ3EZ_Q@L5!?`I2@!I)ZZD#Z<EM&_H?@qMz~^jH#Cd{$Mb<*kHREfx>1p1_Z9HVQ+rLceH{E^%A)sz$BMbl#OttQ!%$m|7%l7`T}sb*u{|lcya?_Pnm6RSH$Txsl_(xMEv{ZMY7En2QK^_iI>|5NZ}|UOU!D&BlcT%gpPdG0O}Oi(c{($9h4)*TZ$}F%bEm4hXVln({T4sf*Rj`0rjF~(jTyI7<OuAKroR_Z5Q16Se>J8u;l0amV*iJ&wvv{3wk|NU<{%lT*=HwVY-n-eE_obAZxtJrRHMSz57GC1U8`@WU}*;Xw4USOIO;1@JY1yGCH8RPP4W>3l&5rsFz>m&aN_KurBxn4@j`V24Q@+;L^-COh)x*`yBAT)R1jK)__EY@cmGZXx}fx=GFx16exQ63oorN|D?yhy`cvTha@cN5^aF-cw);OHZ2a;@@0yJb&U5N6=$Vx9?8G`pZ#3NkP!i3a34~PYo&gun2_!BgP8fGQ99RWnOy`<J#4htcMcG-49MZAqsYt~^iJi%IFg;cC@vcG5?6RGI3O4T7(dZamzV{CVrR-7%$5taPp7$cm}>YwG&*0$u>Z=r1PNjF2vbLrYma-#WC@|<3Jpc)iQ`WW?Dv;hD>>?9j1P(G2?atw;EZ~+G?F6F<`fE361q<7dIhVOV`Xbk#@uPBCqo$<<Jd408_hEkhK*T+u`@wXBndY>yT=6&P=F(>z|OYyU1l+Je_;(T6lj@=^<qa9z{KHnC=idbf_C#iKS(Y|lRWTWi4<UjAa4X(Y%t%MIR;Ft%C8}A>)aI^&4DPfw3NyQe?-{eGa?0hz96G<62Qk26WtIo>;n^^HWE!qkD<jut_fVIA?O(^Hv^+p-|XjPghaVDKaZ`zm%K%@h8nug#P5=Sd|=6wj4dRkR7&dI+WjKltN|RsKdFv|33pnbCdD<O)4nlVwK-Ww+`sEk?v)(V)OD=`?mxKldFz1!q^Wr*g#Mu~h2)>|z<NE}6?T3va@g&lq&M*)*oxDW^7Dz{;Nis6H?>1)KTz4T9DZZ*;%K_eY%_hEROD5~Ov%$p<|lTiZ7~rYdv|q$HnKp|j%>pGO;uo;P0BqYF<I-ZX9B!8$S`=T3)&XRr9YdCwM^pdPQbxSJF3_LXjy|Cp&`CL)KP`^VU*WqUN8iAt8`Ec4;GMcP%yBcgiJpeMF&FvI&in1+u+0Z<xPf@4D_$yi16ESi^Vc2iDeGR!;Ut5$pY?O{)U9k4p(#FEOf>7%8&c-jk(IKkj%t^Dc|lWq|-&ffg+vk4@*hXB8B7VLt@t&(L}^kSD#YL1q^+i)AO=f^^{px>m+JUNu3uG(iLSR3fc{+9w;%h2thqYRHQH<id$>NvXDpQl0^U7@yG^{hA(PiMM?pw;x;ok=m@r=gg1=R^XsTq@8(kY0NtK*FxHQL2qgbfXEo5h)ZI?@0mRJKfiBlh!W_D1y<8<d3n*6Utsez6XlqnWXKFZbHQZGA604@`0pw4lPxxOP3&UA4;T9lxz~?!HF_IpM?Asg9#7L?9g4(8m(3CI1vw&YbBX|f79J(G!A=NXY_7RGI@{G<9VOpLF;uU1QqbXI+lR$IAO|E2~$F34w)YeiW#HUr^=R<oxi>f_rF;~utBtgsE2BU;tj`1(`yK~NEN7s>bQjvGsXCe+8>$#u=Pz_u*XTHuN<ueXB2Jf<0a~2`2Mf6=G4C8<j-fMp+W6u<r+6!_rGM^a*S!$u?f~EaUu)69R#i^c%<FT9)%`z5}MjBt&;RVrjKKR#0+ed&qWYY3+T)E7p3NO-1en2)M(yd0Wx*Xh^)aG!hV-{-@j$Q4}!UELzDupmb0?YU6QG8_Nxqt5(qjlqz>J}y@LMmc;+@3XLMs$tUYB?Fq;DSzKyvI#v=^0^)mA^esAG;%(I-hBv)Eu@Km*n{#3(vZN@Z=!KUfmTf)@4ugB(GfK7ZlKnU0hO~r@l(?%OKQmJlk<SK+9C6j$C3hc?3L!g&YbTceFUc<!0RHt9!`DYTU(L?~NP0ONNiNsv@05)x`55sgh271)OP%bm4Kze7f)TK!SdXE+@sS2O!x(R}`Ue-&7_t(R>ev0oa6k%>X`hg~)u*oOL6jdMY7FcziJsz&HX36DRW~x*nyJJJbF<ew>6hfRxY|`5N2Rzq=3e!C{Zb%DvImLjXQ3^D!Dq_t9=mp%!a46_{B?{;L&?1Tq_yTqdz}QxBiv?y~US80x~Dw+qA7WM(wsOjX15K$@ccsW-PwX#VM**()7fU-PYbGEB?nHUL{9S9ngbPQ^oud(;UwFRchB$V}e8H5fGNU4Wjf`2sm?Rtcto+O$f#!QfB*Heo+DS3b%OF7zUuB!C7N!L%~t&wC?LLR!w5?uyJr@<9C$lF$D;(8E^6wSJvZI>u3icIX1C0Ig~*87*e`@7b#=f8%}q*`LFQw(t*yqpX9r46ZH>3SYb;g0R05rMw+%1QUCnd<r(;iz_%owF+?5JZ>GPi@}f%gsZ2pZf?K1A;y0DP~Q9<kRP1fn%(QlYjrFaP!|*(i(+>u%9LiAaZ$e9D>F)<5>&4f83s4^F~W<SzLrA@2(nyK`FJ^KVv}PVNRmD+u$>3%ym`;DeIp@c3?<65gyS|@@9)FZrL;?+Y+Wq!ZT`Ym@`~5!t0Fhrw64u$5KlJkJw{C6A*W7r`-CzvX8<h0CSP0%xL6=KbNUpY%o6d79C3~Noj}ER4#&l~8w@*9ndv_;@!6uR{!8H`yv@eiQBMI6SVjIw78a^yv1P2pNn>f%=&Y<xlKkLAX1PxfXR5%KyQ$#a?4B=Gq9m5%K;wk9+nTz0JpLkpho->cK($5s?)mVI3`mUEmk0H$OXiGS!qE^HgOXA}S{X|}*cF{AM#A<PT|8N#>jpb+u(|lEZ$ucfIuyiIR}CMFB^VWO(3F0S+7Bacols(9>8u*14)OunKci}j=?CyDAXu>nM%KfglUdlE$9PKD>Qvi;k)_}rn=7T@f2vUgdDHh()toal$|(6kzGfO?`p(F-1AssuM3Ao85DxcUaeH@k$1k$YNgDY$JZck;61zwsLjn;}LkivS(M_Ne#dhp3?BX{2%Eaa7P?C8HO*?|v%+q)Vz&@Er^FD~UWOp2f=)2P9hw$EO2p{WUth|7QnX;E-Y!F%S0RL;oC49VWO#R2;VHi?#Y`@Fnn(jY+Y&tRwWUtHQ_>qZQ`^AN7D}u*&I|kDB#-5*;HIl3kzn(z8bu9Q!0eik4r@M}U9}+G(c3#`$VYEgSK)Z&d$W@2C!CQP{!w3snKDm|RK!z(j?tMQ|%iWAPgWbB)j?p*ufM@(p|7y@MAx$RHZT~wmAfZG{c14=v&1;aE^%IZC#9D(}=;2tSl^=HsTa2{l8!5X5(|u@s4qqxE;GlEwQ|gizwRYU+7aRKA>SI58@~~!THdId|n%e<JbqbBVWs-?Zd}I)@zL4xnnxrO72FqH_B+N{I2NHZTAONWRwmU2cLD~dj85=AUW`jBq9py`7&@+Rk`DlC(4<g(4ws$c>ci{}HIqZ`UFQ^*_`mUfoP3Sh9*m^<ms!?SNQiH5=w5{J71vZ1&j|S=ILM7M!y9dEIPy-S=?AqCwF`%3V4O{@AR~po_C_bTVuxl@R#BIiD)WomR$(+f@hRD3PDIEG$6=1=@eG0CDEYhGc`ak!$nt^g^eC0|Ec`GEnsnmi9d1X>G-b}_S3Uv1a9WH5za4I;=tKO=2;o9pOs78?+B|0rBy(uq*`IM*j*7hQ|j8Q48xgV@oA&<HAV$;+Mom-1sVjpfg8)n!wGdl7kY!i?R5er%z;YH3|dacFz6i`9G1ywkOY9kox&+VjvcvBBG9vDk4oUc=q%AwdM<v-?<7kbX{`M|k@9kfN`|2RzL`Svr^@_m{LFA`X^9nNO(*q9x0+7qv~l6Tjes)C6sifPT_!rS{Z22|@NI$;3>SZ(FpOv*+p*mhryzb^nL6;~}uK@24Yjht-waVnJx4>Ww6)v5(C4QKL!?Jxplw^}MDUIg06*jpYYw^~oHX~y@9#FUi=@_XO5uvj<}3xH)A({<mj5=CN#uo`BDn0o&*g$XhyeE4(sm)fhgA%r(~Tr7jv#3vlMegBh$C$aP;xx|aZmkoe_pU99M?}ZKOLvWQ{Jk)`pC?>nnzKZ>loD?>pleXLs+~h%pRm9}lio&PSoYvDr>HvJ{ZGlzIL(wPoLa0l##Ac#!n&J_Mg(h+Vs99@xsmawU5^_h+7LZ+np`eGh!2-|jDBmQ!tt!~Teil|slum-qMf3@~a;%hed;ncj3J+A!BuOkKu{Rm>fn#^%Rt@ULv?T%9O!$e!LauOV6<51Ag<V9jq}=j2UcUZNmBViCp*IeNUcyQqY|jHLYF1Gd(oxS;7P>~(C-H)tAt*C<LEJ6-EzDKtIX=A9h?!W2i3hEh_t?<4W#x@V>*;`d%M%0vZ`M3+(04*MGbERnE`%H4X+EXVn$rznIQ4XaRKtLeEMo4Ybp|I9kt;2zyh~<Hq2RbLI8Ohh`i^R*LkLwwg|JhO3lfk&q-+2HgsOMOICw>Fh)DYG&2Opw4Y_rvO8a)}rFBuz<!T;QshQv{oG{YX89vXt(uIL#^9MK^dIOM-cLHe4+Z9aFx^gNTE6@s~av~<w>}mF*&)M<7*ZS!hS&kH2&(f$Apa};K(Mg*$Vg%cvUdh_3s;F{F+B>BbYni6~FX(cu6S>dvt1_zRJ6pilraFvd2g&@U6;X+n;hI%p7V5t-hzhSSFDbFyQarz4+5?mH+xLth(xhtDy)l6uXh8K)6RON~D$Y*5Mrhws*46m`)M7F~Bw~g~iaFvD7AA_yyP5@;y)!(K3DeA97GtR&iHz9$4v?@E;_~c~(85w$N|DXBapboJ+>xryZ9C8&jM{YE+BwRA>RFDY+gb@haHa0#!4pO*E8FO=7O=s6Uo-iPvTM+gav8S=G4qF6(~MduTd<Tz(0a);MX~GoNJ9w+(LS9zr@Y*)^zU}mw3)EUm=>`=kX=ccCTIgG(L+&Q_QDrn0~>HEdbH+@nU8#wZRQj0M*^r`bjAmAsUnhBqg^B?$l$>ngd@_k6Qod<Igg|Q|5?l{Z3Y6O@}Q!lOz9Ep*tEoW*I6n&{8S^*0u9po2>#Q1JYbCF?kHR9HydesS9>`22Nq2WCNDnJe0}@TgtH?FoLU}vUq9)os7bA#l7WeefOx@{^B%k19B>MJD@_Wb>ImOhPKF1!j-9qywJfE);xJ%}=-|x}J%Q_!w&?VyYC3r0rVK0k5A8etk;H$huJ(xYBV!JHBOq}v&?H*x{v~i4+BGwQkD>~O`(4LLXMN#b3x!zXvGPSvqCWs9zXqG|AR`ARA>?k#l!2=wFtw%RqlV%PF9Vc~Vq)J`0<%pdeJ(a><>cc{<u^f;1}!oo5J*VCaH1KC!hH#Uk}UVixi4=mrGMk7ENMk#66FuTKqFDL+ick1gdw#qpP4W{WkQ;U1!2|rCrIFL7FbEYfM+GU#LY!7S0AJA4}#Ms3h4{hR}VR@@rj7nQ|Y0Z)4Cpeq~!9ko002jS$wSwG0{G|^Dn(rw=OC!2ORCCsI|#-yxjk6!yF(zTUxZybD$~;JBQd6@7c}`JMn&w(IM)>;g91l@SS(j_O#xu6e%+lGZ4>(*-9bYFj_kYjW$bWwePoKG7}Ut-w+z+k0tY@M{f_Ej(E0oClIG=@fd$4wI4`GG$?INan}-Cb~f%p%o?BKuJHp$p&KE@ikY!?qQRyTjEN|T2j15qE<=li%tX$fu{GQU^>@0U!6b8(`87<%R5Rli_6excrb;8k?`ngY;}){^2R@#^=xWk=1nV&?C^o&C|JD8Si`I#aTA@7D`y6m}*;~#s?tW(mgX%#r-AgOL0HWF_qtzlb@l_reZ;CH09e;^8p#lj4lQ|Xz<-o<7{;uC1lpFB>d(tPfCzc8Epf@^qHd%Ei;adEE?4bkt+4nw=5j5_1=DL#m7RvqkGx1gjJsPkyb>YWc*3e#p_OkEw(^^Ek%jld%ZDQ1b)i}4a6Cag`E6q?Zu$NY_654Jf_-=dO$@j2eZ+kNlTND*8!TO3?H9*sx7#Rgs5A6C%7_5KI0&V!yBE)v6qy%lVxEXL{T-42M&r!wS6!mX_Ca?cpq`qm9LKWbiRlM7x!!BN#Ec4vYL~px%hYiKZQj!7gKI2aqxCSE$YFaOSy2T6If>o)<Ctttvao%t`pmt9fwZL}*BdD(nW-8VW)JA+2XqyV-XCkO_`w1=521^P!tV_MVtk^5zg+5c!td-}|$jnkF9~6699ZDP1E?!63xPzTlinGq+uE?l~121`I%qt{a#eTIBGKh170}ge+5(^-$4V}@t{=pWh5(Vi6##$wi{eTL+0ut?tvsnamaYeI5x}~AXEHA(1=q60CitZayaveUmPSS@O8}5I0*kU7#1o(A&xOxHaQ08y`F-<P!yfdFqpqaOC8BH1tboW7-FWMkdNXQcvA?&UEVYLy29B0h7jW$)?veCQT*ohB}xjYeR;v10%SjlU!22McgFAj$@v|YEr3utXha1glZL|qrF!i+=YZ8H21!$>peX5~JI8JBp4m(Mj70q^F;Iz3C>UPFFQ2;T@vbQ&pHiEX#BS@8bjA5q`_tb6j<=nCPnj3O(TV0_47yd~}lKD41Dc;NLjd$UgU0JoDhb)5QqP+_2<TUvWLqJzrdC@<uVVoXdRaFPIfU2t_y?pwrplQ4p=RzG1=49><)#0HKs=q$DK@QJXZgIbT{GqC5!yf%u>JRgpaYR<Edp<A3c-a6n6&HT}EYnaFkdf{wTv{iuy>k8$A(i`g)=IS7#DDoOItNSJ5Y#dE_&$<Ch#E++f4Z)Tnhb3o7fF=zVwEHu3Q<(AO_c1M|8e}LRi78tSNVw>6G%Ol86ic8|s_n`VW2!D=&2mr6Gnpr-3cIVwZkSdAXnTMs42vy(-c-0#eamHku+qjK&?G*wH;Wo4CA`&DI54WiPtpTMQ*Wxr#HliKs;Y3{NZDEiMaKI@#i5qxr=eG{Q>3IEni(3PQC&aOA9F`+ycDKEuvy^j&oB15BNV};3RAu!#OR4dO$}1{O=HvyD;!6ic2m#zG|;K~j+7WYTm`dZHPyiXBp{1zpH~U#)2${3Z;9x9pjW#A(klXd>Cv%zP9%eIhSX;>7m99a+QQ!1Yh=m7N-vjyw?mb60<?Dx4dc})KhHGu+*%i*)4XEmUvhea%NTPkgQ4bFm1euN^?|oJ#xAB93_0lP)Rf8wfhQX+-0AZp1S_Z5>E=Spwgyi>yW^ZJTXB}?z+}JVc?H`0^JzZt4020j<9V~B2XxpHnHgidV4ud4Ko;*80h=3$!(VZLm+{+}Q@W^`9Baj~8rBJ)1E_(ZeG|*zkprq|4`d|KvE(v>e*Ihs5rEPpqzG^_jKuiTW+yc-f*0|hm&0^JWTegk_eG(8o?B5cQ{+0j(PP<E%VKT@p{uHbwFed>$nB@*-5CRooPdi8v`Q!DUE!#3+tarvzXMLopw|ALb;v?)2sk?uPCm*LxJ}`*!Ap?aE9os|e^{81)@dB?MFdS-A*w4Q&ENybXTBMKwRYm?@ct`e!nCD)NDo6Fo-*u`iID)C7FGi;-L*CHSu=|0)x5(H)j;eYR9eP6kRm;Q<iN+_LO1pX)#J&dS;uKI%5q_cFF~*%fd|)<Nq1KCOP8*hDwSFDK@LU^a>~(pAY|)B4bQ{=P}M))k}CR|g{^Y(=YNx;EmAuWjC(gw!q|e|FTs%W@)9J;Bfy=Stqr1Y<Ue9Eu(4Y(Hs5SiVva5V((>kS+Yld@DTV~iI@6&R?GFQ43eaGt_=>AbaNVt8@PD+*?g}IF3tYfcF!M;6aw&C(WvvLn^hZ^kjX>1REIuF?<uGca$_t*L`GhE04;0E=-VaMe5w+r+8mrFKr*b-Ftn1LIY8tIdny;qi+9N8K@dtT|SpUS@u={e#<BNFmSdNt3x4xOPSRy*eNcToNOt$rc0W5ZgjsnU*m)}9{dI7ZdbTwIu{c}0VbY)*YSAT3>(xYs}c18Sv$n7M=ax)-6Tla8B%%Q$?mr+9$E;3zoe~Vk~2D>mwNdTtNf;bbozCylfgkXy`dXpew;a!DKYXPq6KcE5f(BcLiU`kRxBw}SaNBi7JN{A~|!2}gxN>t)Z{}_>j?vUXeygPkhh;w97n~w208vqLecpXeo_XHk~WVsFqYkQ;;gYQ#rE<KHQTklg~JbFsa!v3I3W<6zNQ+oNtIj&~5W{vGjfwzbP1nU}pT)URMTie1XsS4Tz9I9O_?<rE=n2Ws>6f*C^;zb}A_98&0P_+bU+@g$2ZzW?iBKd%3Koo+~UShjx7sVo{h1RTs$8G75B#3WZp8%aWm#q-3Q!$e$D&oLFD>@hK8?Y0kdjM>PM1FS~xMU!@DPLf0dku84<uqzJn8c{1L*X&AGX@8#ZzzE&!+n0{;c4ZX#SS&;=z>Hb9Ag(b3=PZUcK8`0W)G+IT2b@C*^k_Z)RnzzE4UW8;hbPLTE^8-cf2$pil6KTm6ydUUb#DXaV3E{>?)L;gJBDgaGfifDJ=nfv>4~sYL<IL&x6hYJTLLCP+rKK_e7QSjW_adg$@nk&<TWchpY#EZAB6M9DCo2@<O+9d=mI~_HW9cLyf$Am-W4rC)pc5P8$~rDxdDwe{(#dn*>&q)ocU$g{rE=UMLkd@RG^>cRXVsF4Q=xi1AvFxQc-uDl`WX%=r|<S%v(uK9Y6IAxH;DfxoTh$QyMCR`DQ{6@oQ+KZGPSu)TCp4a|epL1%J!ro$0?(9xKZ3XL21*u^&6h=>b&PDDOdWMTolSf|6n4@_7pg|XKVmLt8X&!`b^A@25RBvy!Qd7~uFA{hKntU##Knl&lyTL(?1siWjJr+GTd5R>#6<O)q2aTL5YHsuG}<LsCiBOu;nruZ~JUrM~nEEN>wxJ;(|K>N%h2wg)6|C%x?-Oh`&4ENidDTtO5M_B$=!PxD*Ls><(%+o4`z7Dj?Dg1JvYf+Zpr{GNqGk6DfGIa-z#hc|MH+l8^pEJ{$wHzfmQ1xTTz_T;Akk^hW1btA|_R#;*4Ecl|&aE8cGM?(aF)V^=0xZ5+ddmDT<CJ9hv1~3~v<;#nP3azx^BTb5nX$u$TVrA3lo!uHmWGt+&B?ETFgxb}Now4&&)ce;=;il{rLmp6GMaPw>DedP=I{ev(q^^hY8qaE&}DEcn*bPdDZAvcDVdH#*-CVD8Ye6j$UUg|0;%y~@|ToEW;Qd3p&j`4vzN*2C&oA&#pqk_TuiYyFoXuT0`PdmHXwWAUGR`NRm;5p4SgC?aW<~d>K&RVwWKWhi(^M2Wz<gudnAW2o_u!;laYR~gmOAq=pr_CxlXZOo~?2vvjw=RNTPZU;fdF|N(7G?Ijt|j$1IH6>%2W8v-W%}M9$eJ?7-erh{laLGClQigeNav-T0;K5clG55;eD1SfFXQ6KsS9n_ty?V{=2^8J|WZvLuNg)V@01{tQ)w#NZ#Poha$88$|;!yqV`NTdL4=YoUHL1;Oxh!YRuJE9pkB*`Fl01EuVHnedb|pHN9J<8%$+%=;DP7S$lM8F6SVDBE}X>LATJE=L4%@dPT^bJOKh!^0LP`D=nowWG=Q=|yqa;F(orP~f!~oygP(Q5MQ-@z^3Kwd;Sz!YtUFkVTG}Ut@-Ovj@l@sb=USZ_w%d<S`3CX+3+nm>$D7cCHkzY!9j#g>DEYLtOBv>wh&{W3&<)ZWNplK>6y9Da!GJE2=<pC(Lh8Q8>zxe|wXEN65G$eVw^r&|%)h&}bq$Nw`bJ7?#n!H`o#zZm2v6jmb_TcqrH4penbO9T=PG9?&LX{XMpgYov9gB|_0a02q(TRQNL`7{Dg6Dt{2Mnx&GGnn<Nn5h*^#8c*75Yg~4^4RtA$H<i2AI-jAJC?)De>%bs9YKwmwY)_wOr+j`0VFVR&i7&yaX#(LA*S~)j;2`q!wfaV!bEJ3PqLSGvm~A4CYlPH(5$95|5MT{Vb@u2R%^IlK;l&3VVh6?)JA?g;<)sxyjYyMcQqwIC#u+}BT?i{epNoIvAI_j!w&F3=1MlP{h)c8thMhgkO89H72bcrkJQ6wT`L@wWBAkz@c4$x6fohL}-S~4xxL!9G%a?wlGi4W~kB-%(JO3+)+0u8YP*dtZig2zuk33;h$G)oW==&XKlR$Vyj;$NUz548dwXPmGT1mh!UBM@8EbQ)6%388;Z(beArPG#|&q66*&f5oDbv}wgvYd|eSZ3e9S)k|%YzV&pyUL-4pg#w|<X7SR+nFX%00(XIcj_=l#fS72aKS}diWK8D6468#F}4fc^4;EaKVp*-pR_jKgI4KMfgpIBFwHwKqLuV~yA)?p(o+Q4FWPBcJm4)B)MV67gHnMId4tdjM@Qy;q0fh<Xz&e8{>+q$6PT7{wIne}?na@XqQPKiIX~)xta0WcYtXJ4M(h{o*IH!XwUxBvHi4PHiHi9r;K@24H4!PL4LR7};Y)x0ew`4P3p0U`XR{K-t=f5g<kdlq8Ou)Uvn2Mg1ZS`N-m9r^X{h(CI4Ecajgsok;0?tsI^>ZkvCIKyA^7OQOhPnf+MkoVnOJ))_BfWy$z(tQW;ztKXDIguJ@!SXBS-(wt=p6|JeX>m^laLUqo)Py%nL>x^a?a*V^<u}qB!!4_?ZBR9=5Ou*&uC~KXkCNGm`%{{06ZKZh+~@ts(%)%Pd8Y+|1BWlZSNlEKJ(bIsQ&att&ru<!2QCBQOoeEHyA)4cI8=*XxWl^cjY3?13WBiW>TU%u1aLnG_Z0$I8iK#g4-l)etvRq>f?YDU{PDF#a#`qgoNX^YU$-$_SA6p>aq>B*l@iRaUXm_<rCf;9TBK{7l{2G=H5HTv#%Rk0r`tMAJ#S!!oZwX|_;|=c$&*Y4MGwW;mB`w<A)c`Qd4>8lEonQ77%Ro$o*)XXRreU-SCTSr;p*bj<TPnPSE7%4GKJ$-6Ft%@CbP@F=g~e8KwWpC|@9p%vo7-8?bL+ySZ{ZC!W}{;V8k_<}mJ3G_S&q~c<jGUQ*XS)od0Eo?TO!l&VnYk&;+W>|<KQMN*Get5|Y_qQW($oX@-!i^-iDbQ;ubzVo}3~3?@9tG2RTF4L>n(DgQeiy!owF6ACh(`xlwEtotbe^-kQD(q^R2RCYX)Eubi%cPR<EvLCmwC%=XI91f&xRx@N&qHM36ULHrWpM_bEQuEMfmWSaQCVS_z_d3ViAJDIpMUB!5kc-tL~g=1L0>b`h<OP&)@FbhJ5`2^>(1z4jR#0h=siIs0~;Wq7JQ#G%t@ZpX;kY@)^-Tr}y$U#mEKAO{*vyt{YT8wGBzf3d0y!cIt2~V8+4x^rnr#3aJ*(Pn2+o6;^1VeOmC0(z`p@1Z*HK_4@TH9~^2#ReP@&IhgC%dOkB62gNw+hCD>n8V-i=;GS(4T8d+d0K0=mJs0Ki^Vua%%H^2DY8j>e>R;>=2WcjT^s1r9aD$y2+b~p+d?wIo^?@e<V?6p!qc>XnUG<-}`Z}5=vKDQh9$y7z3R(I%hGR99m}1Rk(-t*GftzZJ_wE>qEOudGUG}>6eA<sam9(4br>bKC5ntTP?rLBgck_+*-Wo}_FZW@pL-Xscr6n^jSHcACJtzY?w4H*b09cxi=U3tQI0d0X?%N5vjC@G0_ZuT5jOiv&!`6|&4@CsWJE@0e*};>px*l!hz=1<~zR2c-3DFT!qw(TTq2yicfB0{uiVRPl`KA;e7c*+CBn;t6G#i-@DOLCW;ZZj~+iDKnS?t|~3Q)8nW<L=`hLmmg+5G=_O;Lm~@Z2c>h)rjTC$Gj#=zmc?`!avDrtZamU_?bG8(yIpY*|>kj3xv8w`KvOvyvOFvUfYD21ERYuUA>1jYAGh(1jns&J5QwQ2V#xY~Xlo@>P^-asqv3qzpBYIr_i*7_>Kel!<LA(nx7n&>@XQM(OvX&Q+<6-izk6m+>^?oq|VXcO0%aidTMlzG>S;ix_lONNT70$cq}~KNMSai(1l`Z%d&e$?r-E0|t|dn8H^oDw>|ydC|yNiGDJhW)OhtZBRI^ds!TZPhOPmIgu|+y(d#!yA(>C09we<$I5uM<&og$qSDmPbaI0mkcZq8f4F&k(LMw+gpAA$IOny{E`(hurErrR@=dkY+8>tnK%!%8Y#l&NTn9;S9X+>%9-P#J(HVZ|;@v6IKFYEWw=z(qFg*RlQ<8Ei)c)a`{NR@d5kkc&_fUON4Mnew`cyD>Ucoe#G$+g!ekyxGywYd?#LK?sF&byRGaXMn7liBeJ?ec<Sr*?l-6!m@>ytu1!;810QTELZXjN{;*O^)~E_aS_+gS@kDw?(Raxt`y4}r9#*o?4GmKCIcl}t?bwl@OFQdQ|&@l)(iX+vjJi7qYf<&eEMw^DN2)<!<gHezs6tnH+@^PEI(pPb>K=YYLdIcyr53ZL7Cy$!7+DI)Y9T?yHv#_bAn)Y-572#1ms=h-Ax_e3erx~qVJ*+DsjYa?GMdgT}*G=8wB?T2S~+#(-)mgJ`agF&B<&kt?e6n+SdT1MkIpm8M?Mgc!tU2;(V<dlL~<h3^P&sl144v29<Xsw;@>jqZ9MySZQ1aPbi1ah@B;(x0315d54LHq?0BYoQ^8?S9JR8qP)@nn4=XHVt~LmPmu4frLL=s&iYW&P5|poE+%6Hs@In=ujnv6oP2|H_pyPtwOt`G?M-IDJsK%>sK!4Kg7}85?R5<WtRtk{f#tS&4_(G=LFa1mGARCK*{OP>W?N_Y9}Zq7LN%?GTF)Qtiy}izpL&H2k)Qw`v^}O~{_IV>_n*&uUED^KGv?tXHKbg#{-1(u%V(Ij>+E(1=QiLSlNEXs)N?P%O4es@rVRK1s*T({%R(X=~L{5Cx(}PXWEOq9+2sk&#4C{0tOGmx${(34_CE?-<YNo!Y}`_=)fjtlpKP<KE+h?XMj6Ql5khC^Ff+$&_80J}N<4uo$$krcL>?D{KXOqKwZ>`cH-8dc4_a$9N4_^aX_1udNHaa}@0P(LId}n+bm0TvGw!J=&oK#E*8+WFR24cz6RV@-XjoF{!N6mX%`F$0Xo%#D?T?CDxjoW6*F{zc!@S&zyB>Ag8holC#t|gd&sowLAm>0qUO+9Y7Fks5$^Z5dgs5ICNM4?<!aXm==*Xl8gZB@Q#5><c;F!5Vg3Sr_YJl^|y)5RVJBIN-5<w7311O0RSKZR0Wj*u>rgR5n@u+S9O;+;lJklg%?H{Ad7P{n3!SzeEs*;`MoQMNYFnV>;bD}CAX5gte*d?>B{}$#d-Xv3}3IaLw|oTHKK};$U2*-X}_G%F>K9s@OiGjOOpkVLQq)~WMDakSoI$bHj!bGEqZBx$O_lp*>#uIJ4~6MhzaZ=>wGwI;xCoQuxq=1?(N#W<=*$}vjP}YoS0=|RNb#UxA6Ju^9EOy*Ik8?M(RC%$UsO)zF_`kx;8)OzP9h&{mc0ff^ffT)A>Y5RB)n2GeVaZ`+MDo?99sl-fy4PTTyf}wtTPpe=p4JSI@_)BhqLCqnFMm%Q6q#MKS39c(=RXeRJ+r_gR@cQmGD;JFGOZBSAvv;}&@NhVRZfbpM{OI!iGS)g|+Zh{~AcOSAjam)iDa%gqMAX}@n)SAC7@?m$%CoZ(;{2v1C{XuECt)IHU0!q@L~1zmtj?9nxRAXXx8eBS^1J<sRoPkAlh-_i1e4inSF35#++)~xLOJs<3LxBU~<|5l&QM9eZCiH=1vEY3IexdWuEPXAS!PHgC&gZ}!1D_nUbJP`>9oDO^lmiJs!==~R#b*udqN8pM}r}F8qK<GNz-{LI&ux4nEjNz|1org$4;m<DJn=C|{YD}!%R}q8AG7<C9q<bFBl3|)o_KBWv_?-HFY9IMXSg;6KW)mMeug@7S>>!;)9^tE0Ts{{~2O>hJqWs$Gmfjg@>tW)5^L-suiM*8+2ir(!A{TD(rE_Jea99`X)f~gTnuD5GUK^21a_!YYTE6lEsjN-NUTv?ECBB8VpXM*S><AZ#bj|!vhP_V$bz_%|C!*3|6?GKnE}g4Bgx$T+y$-q1=n$DqB@3q(lJVgEMCKm!^c5g-3<}yJ8qyGlD5TS1Di9)`=Eo3j>%Z&HL{$!jN)*;zc6!yZSW+!6n|*!r-MN$d+27;jtgT{2++dkULf3Lh_*}a_XZ6qgjpjVS*tz;cm<&UHox1O~=7Kab5#rxRcwvj;{M0%2=Ui(kO5lK38TN565NnI_81nOD*XsD~W7qu;1jJE6rFp0>nn+O*H;}@rFg=~Sb4_-q9xfTkWYL0oVh7m-iwrZNfx>_*bVV|GIW)*fj&(H)785u)I6^ow(uF3uLL-ud6>1ofN+6I2$U>ik`ojY9$MgP>oIWu1{pac+^K;tO1m?B_gNQ5cobcJ-`*W+ks|VPI==o#04E>$0WKHJ9a3nA!QO5T_|FS-B+<f(&D+~r}YH`cE*v)ktJ2&@rx|IgwxdJVY+y9@tsj{zItu~v;5xcDr*N2+CmU2XFyMbjw-nK&CLrlc;K+{PN$;ZbB$H#~DVSTv&)vj;_NC}f)fw%YDVe{U0>hIfP7-=vvP@f1*1knkEeLj|m0%Hi7OwdY;XW<s#F4QdAf?YEAx?SJjY>*YqkES_)d9}|guXaU?4TUl$9{lbHghCBlb9=r%n9+1Ru=ANhZ+T#m$Uar2S-4Qutwld(nC8FzgK9-AoGv&VCqif>DjUu9%&1;jB2;$mbmj1P6}It22;TPIO&t|P7h+?n$s#fH={#VZc74surjZ3!u(*yg@yT%BK?p6?kwx8h<y{jqtuWhtV;Ym(kNrJ`AQ~Q|6Gx<Bp1ukz2u~)l(RB*9OQVj_$A@_YO{SyCymtF@%qI(E5J3hFWMBaU>zpM|CAlq95h*UQlT|cAqSt=<&adkeJsXTSixLnbG94vgum_e7U)LqeKz#U}W-f7)A0cu*<qRiDhIVohinkIK#0Qgc8&P>O%WDM%L`3z8z$jK5L_QIf^5>G-_@&A&n9M37ayk{=YV~cdL^n1>p{v=o*PS3o>Zovwy+AH3@4sx#=9dZCT{B$w6sB{`nQ$BCw!a3N`7qaYmD0Pps_!3e1AotDcdDwVcQc4{3@KO0)g%t7)TCihCJw2T=|W<1AfZ&F>l&bBjWira8Utvw>ndSf4kHf<C6nUYa9yc}%Aj2BDp??@>q1!sTo@M3fuu&)f;5Sy8Zs`Fgwilsj0sPgGEoqvVPcxJ<>0`nUIUC897t3zC=HjU!-dg8tqNH^VW8;bL;+y5*R@f?kTerVs$-Jsa6olTP#Btta*~KJSfa^^f)csbDazD^hPu#1?SPa63e+U11`z-gtZd`TAOQhMT`7#_0Ck}-M3a;QYJy6otP2XNLdszxah?uP0%%a$1*xNS5!1m%89)SMBApxoO`~CC4HuHg0_Z{lt-(VgE0r=~f;LK5b-@J`JTO7T0!jpdE0bIVXtGRGWf;p#C=mzg!bJi_j|<em<FUvz6FMgdq>fVn5fdn!0+3i}0*eT!q_K{tDRcq=1OU^L04y2}N5c}CRFzUJALN8fk_eEdB*~KE7)ct16o45K7yxJp1VIo0`=;0;p7Bn`S|Cgro#ufNgQ+e0TUR#_A%YdMWoC;bsX2-Q7F+^hThXRW=&&#6i%qStcuIUDIT<&f;zx&<H^<q$7ovn5%RK#_yyk7OA@ctHqb~=1)}-P)aNGE;9!EM+zEB7|wlQsM_rEb!572g3>n3~=UPj9ZVSP%cyvST-j<InH^ssQrs|=W$m0#16YLc8gia-%giaB-C+`@$bvhL5}K#9WwHMfj|gKSZEEf1#J7i?a@jNst9#T;!}#49c>0-F4PhK^zX9iD04Eiichr6{sVBr0b*!|HY`jseY)2X=|R*6~|x3eDXzlfSK68+?G?)8R-Wm)q{O$NrB|yQ?hi<qho0s3TbsYh|eH!j-`62Iwk7LR%W7pvb^4lDXTYv{io&NLH2HNCQq&1Os=Mw-NX9B_H`7GhL+(aa8msMKp;6>=gPnP`fH<XhcRaN7Z7KCTRzEm}p$ew#Dqw-NoLI>gei$sMZR`Q}k5Qe{kx1XULEek1+2*x8Pb18?i@r)Us5OUzQwmc}<TTu>qi30NB-qUlOw)Gg;KQi1=AnZBg!U%f%_1JYRSKqCQR$0A|fwnL-SJ9L-uoyJdqj;VIn}d=2Ov`axS^C9GO@gb=1x=HjFMth2!+rh2sNoDWAt5d36q-x)$FL8e%K!@mxv*4~*vA8SX|7Q~?-iI_Jjaxb#csekWAX@60Iay*`Vp{N`Yz#ZrbN$SK+2fM+S@!F7sbj7#nT*doq=`p0Sl$G~$dUsHCIm<D^OmiVlan_(cqf$jQFW&$-gktkzm?WgUHlve~W23ucK%j(V4{AH|GzBn%t75Z(zpyZdipqf?5QoHZnRWE7mw4wMc2wDaou}YH1j6_|(jS$tYT}F=^Xvnao*fw2zCBOP^^7n1`~83%O_ntAWinR1i6t`TWieIvv`_`%O2M!7+q5!8T}9l&<YQvZ5#j{szC~b6f5+^qV$QokH0cH3b*f|1%IX-yx;ihcQeu}Q$_~m3$X{8jCj%1>#>3`8z<4n5OAf=azs)4xxo1i=E&P7yQ(08g*iK)YZpuF^i^}|kZD8-(K=gZla@O_@0P{I1aH(iNC%UlD#7(2TV^*<WsfdB-H)O&xUE}M^a{VWmf!`L1c0oreaIgM>^Mr+>L*NW0n8nz~L+iTq@ULE8wO-X-P5%<@5cSP`F%t@EuS!>%+{?T)+-CR38*%BkBw!2P5epz;Dywc=CA(T)iX7@}b5X<$`Yx~n&gCbNvp0&U(yhb(>_K}6U5$px_87~<y_#|@`;ZY%$5)gV@g_25&UdSFtIA5^#1AhWE-AxpC%`V>6SbW1Vf7Gcd=W6R!g`edA1nm>@0$O<Y*ozUy{+1G8QXk%Zxs=0Jm1A8v@u2j(PZ7c977eTGQE8c1Ri;{pP>0D<fJ^jHG_ZYhXo{DY)zGD?w+=i=^zxARq}%ME_idWzMd24_LHN~^Tpz|0EG1%z&or+?Og62%Awlr0od%LC6-Nf(5q0hj1DTr<r3X>%zdN=mcfDeTPza&>#K(>%XP8$boehw&IBXK|DaO2qE8;K*_QmwqC6qI$yrzl_+WerQ!W8ZI)t^kv-b2Cgn@p!fVE<TBZxYUBdr2)$}+Tx#Dn-2dDar~`JJT<=!}4=5fLy7A+=cciHeNgu%=IZXhw=y>o>!nd3NZY0-mT03=O0ap&++pXNb-hs2@x7tqAMI%@(7_N(i{4ftjcIx+QpnUNZcHV`92>=Q9ujci)u}Ii&G*^$s<yZ1Cw`h=%3pcqM(V?sF6fSjONbUy`wd63${>xXfD2BHWlt#?S#Ac?P+-du=KAyt=wS6iGvL#eps$F}YT%4bJ0QJW4Yi4Y{6kaC~bM*RNjnEU79>c~Or6ljh{CMJlWgu};IudZ9j}^;`3nU-N9?Cf&xtS^O?1rg{@|fv6VUI#x3PEkGawdvX3?0I%>Z`uw~Hgo81{Rf4TbWLK1uimaBlO|4#~0f<xw_2sAy*JgT9l9HCt)yQQSXxA1lsdv@DP`)x&<fLf2kR%4ctMybo_u)PKwq(Hxsfr;)@F@Io%{gHNC`JxV(q#e4A`X}kib53;ggF%#hyyUqIb%LkhJ|RR!UziTjsQ3MJjasuAfPo$r;!Q_F*8xqNO3XFf$2q3MY)HXrWyR867|-8N`Rah-ZmDL#6!09_-R@vR~dp4YHN$)6Ig6<GADEd8PW1IYq~c`U3w6np6N>W{1Beb3Io~6L<ogv!hWRn^jY?598ps$x@CYPQ}9ons5UNcckL|Q!cbCqt+LD>kc^lIMX3iZ&|gMl|LV~_q@Bz@XP`mDDCv;cv#ul()V0Y2$Us3#T^XHhZ1s^MG-lHp<%lI>bcpmrrEW2>1>Rl^cTvXDH-w#`=#u`}j3m&L(QYV9=^q{G>?ww2%&3J`W@07JOK?x@t7;UJC_Jn@Zad*t|4N)QKIMuq$tR;kQKse8{eMG^q?(+?v~6SMDbZq0=V(>Pm)K8!LSBYv8=D4}Rk<78y7}$zXj>7t&QbaI)tudRB#!v{?@al{YXMt+&>KD)4jTeHzzdL<4cO`Nx0>Boz{qBI$sBr>55U&0{44zYK+Q};7uh26SE9q18PsAuy6wCBr`C>>U_bp31E4-f$d#upg;0gGE;gb`B_AJa7Q;J{T{^Qy7N1t6@tkJ}*k9=S>JaCILip1d?P(9H59JNIm0~cF&%ux0kZ(Ec5Vk2*0Hv^JD7Cc8;7^==r_Orn#F&hR#q<k+i)*Ld%ibRMVTk<>^VGtA3e9~3v&M=~c5t%9DN8577;Gxn!Wv4M4pT#UZwA%vVadIm@bO%!PIZOlg^Aa-3z0`@=|{0E{}68~RNj4niuroo$s6iim}9F4g_@~AHii;wDSmrI5seeyHo}HRD;(iD@YL&<mjsOaEl8iER))jjyg_{SG3kyo?kM?WsI2A$|1HW*Nd*6|LRM!VwKTk&f-|sI>&rvlPy$M_=ykyQJWar#6Hx_P#>xkLb_5p?+mZlEmI1<aD_!+dKR^TwR5^WT&U;JckSYXJKnoF6@Tnlv<sbhd6}e>x$!IAiKcNMeH+aE9Yk+`C8orI~4vj4y6o7ulM{ljy9?f2st}fbwy@_C^n*hR)j0?PhrSLPq8%r0Vo^Ydd^y}3|V<2jAtBKYcB8qV}fUE=U<3cUhaBs>46M=UZ*#z^aaJH7b^bRo@*sgp>mT(J1&L<xc*ktgUY0vl~d>^<O+P$bBd7?=GZ8&nw7W!{}@6E9bzw$2R8p=``e4WLIt32eal8pQ2H@=+kYp&=JHhLGFPG9@@5a&P{`uP{BNy&j49s>M#cbjoQRwOQVQbbF%zkqGsc)V25Fe5b7Xt@@1k~tz!dR|JPn+<#&z>hL}b+pl)e%87w<VZ=3VjWxZdT7Nv2-7BE9g<CJcsq+Xc^s2Ii;pM}j)JmC<GidCE#!q=;S4r1MD%8(Mi0e3pJG6XR&E4p6UMDOGXFPxxIFa1ABc+*s;P%=hHl_H_`peR(0W_cv`61b=h1J7{QL}xRI=PsG7s%=vMQ0()wcSoh7v_ppNq#UM@&X$C^qUZm$a@B@fmJQZ5)ZzC|v2(qBP1&zEUsL+muv1O8_ITLb^hrAB`Vc?b9DvBpgo`a?b`%8%~Ym;&JNVtjUWFe>|@e2E}6OLzun9tCK5F>bGa38qis4HxdQu7aX+nwZ#>dShp8$(z5`J4g?R4WFyZ(KukFD_VnDnh3U7f+QS4)|0=wTeCtHdK0fvacQxPix{L~X3p)7~8OOq7HRrSlo$~L(BF7d9RW24!Takn_Ydtt4!te%-l>m`kk=%Hv?D4?%D<MgELSE4xX`WWoZQ9cdF8Yk;nLsjl9Fh?0DY&$w$yBA6fBKi4?GHD!3uY}LZMN_qkz5eTm(pgZ8h`+#{K=YLJ6YYGVK=eP#92-s#y52qINoEs@MqLeL_LyoYq)OCzM(TZM7wGM2^3~VrB56Uo@y={_CTUEzgP8G7&Eb8V4<+cN_N|UMJh*3EI$t>C6dFp`KMo0%ZIcld(Tx4?3+xS&%7p#)?x7C|A+@7<!q^NuzzP()x>bS&r!|Jdg|RmAn}7*6Gkc9x4wvWO*VZzYx_w|J`d%7eSo`5K2-*Lc0tb|OH67Qi-9D~a1w$NBzZMS|K!uq?0Y3U#7e-%MY*x)+^BLn%GE0Spn@1kJ?G$BrS_~=%^F_;u2Q-}bX)pkl3fmJyq2MHYj=;o<ID~dPzJ+^Q;O*~9|b_)b%YECQVVyK?y>&RfIM!8z!u61ZHI@lHcKBU>4@QNpQXxrS4;);)TUzQeBf>YqP}4Yv;D32$FJ8IZk2N_XtSEiWvdnh#%L3Vi${@4({W{np6+4{=QR@i?nKwqH)%!M)QG*6a{`uoMJ7}XGn_|E#<qM^b9t94@J&_oLJ{?<?vX$Q`cQo4$vkX_x`-bDa#T@16rOjz(OOp~zQqZ*g`)vxXSS^0i?ues-IbOKD>%qr!6G_%RtIzNF%{R8lVBC}WW<R@ZgNs5moH0DrmUE<vDrV6eTi@T@}Qg!I~$mD!>;5Oo<ONJ{jljYhjb?$3`zFbR@X7p-8pn|FzT&<`VFISc|&LUG=-%800E_|q>Q<KyON=nTqhM(I@6?%^)`uQGr0Sx`Uq5ime-ddh~*|#NuU3pW?Oqki#J0aO68!{o|GbC`2ry1p<bkr1^x-|Czmv0a6q1-RTDlc>khirr!3@cO2vw7Dv=>HBNX%#7v#^I_i_KF1}gK9f>vC%;upjpZ2p|>7zp@w81o9JFep^nXUvV}z)P^s_XSxQTd3WPB{VbaQDHKjt0nk&*}qX}jRE+V(b*-cZT{v>ESmr~gAO`$$Kv#U)y6Ds=ykt#*A4y;9#)0G&%E4gJ-WNwAYB8WqC2{XPp-qcmiw(~s4$9BbUf)vZYYDmdXO?ccIf<X2!=(^#T_01pMUwH)V*w!K!tKq+d6tf#T;3PXxUW~ZHS#J<XDtBfV6z8LYk=OpfpE?(0d&zk!b~Ea?nxIA$krBlX`ONkvBj|AFiocX<ow5`i5377Jdz(@nL<cE7~@j2-{Qhre`t@q=b0kW{}OD)?(#^(*H46G_J2LLTM1xQoo~CC9=8ZrqU7$VE&+TaQDf-JGqMl`iD%AQ>+Ty^a}mWH_lqD9JYO%{35UP%W@{Q;Uwy9q&O*HP7LUFSN5jxw~`^82EB%L47#O*rW>|C*F4rAw^;V^3RGp!NK^UQMn1f@7};)24#A?DrUp)*o-)$HFqg1@4hA*;LPqC!HthCgP+|^Q6>qzCG*|~7A!Lr&W|jHo;ZO5QUB|2Ye}TJ6pqNIG(Z}4z0uQis9*$WG8hb?5jIYJE%2}j$L*w(Y;t~?k8Ee49DeD=W^RG{aV*3oD0%j>^GnJ((I%l4qP18ZWRFUBzQ_U?9=k7!%5|65ZnN*FlBsfYF=D;^y5;H3xM&RqviHvJE7ulilA8-O~ozOi1YKlp)4jxi3Q2@2Ea|~7mad5TPjERj;L<B7|Wo(nT=+k;cCrS$v+?sH+jP+v;F|qfBMrH=gk$^g|Dtb4LI?&*S<fCdJ4q`mZ#+4M5-ddDOHR>8zCyI9*W=#H_gYhqK_>jG*%yVK0L2%!HH<8}EjWwnO=bcvd0tkHuy=zGBEv%P`eA17GZEyf_sU!SF=!W=kl59~mzjfAz#=#b0U23|zS+`&max3X-hiKgb4dY01=ZREyxdueEdVj9{F!fGwgBY;R!p?)f+P`SeTaEv+rcvM`dQ1$yu%zAljAPqr+Vtrk*@jv>Tux@bec}to;Ea+n3`8&4B<oJ}UJn}n$kKX6M^hW24MIj1hC+Ian>4zn<dqe<&Yk;tJ-ynBcO;CVp~-LkigE#>=BWVj3zvSb$Y`U!KG2Y>I_f7I?}HMDZ0R0DZ+l+0z-Irk+>7egKoruhM@%gF)toXrjB0W|8evt{b3aoQr&Ro=RjMca^?HPUCaER7OJ3MMijC?|U{xvz06@Y7H!l)#gIrw0X}y0P4<K@EN@0%i5aht~LP*m6(P^n}%u2KXvL%@UU0jK2^qB-f51yBTkhhs?$kcxyGFyLM(*bdeFY8dhONA(Nld~%GX5|szp-ATUEmH@<pvznh*a^(HEDh8*E%qfFoLO^asY-opq{_3D4j*aUkFLF@Pc);IQ*oS6pl~x&#dPfz20j>2y4PQuOxtFY7m0JG{Y2BBb{~I!2a-06;TDSG8vQ(NANWnPFkW6x9_A$x;|fB-es%Y>OVDx@s2{6k`cjVLY_fa4mWi{Rp^d{|$<W7bzvt})Z05=oyYLP-nz=iPgyaaLkm80=-f=3(#qu&MnUn>TW{Pv2;vK=}OKUkT&N06UhDCk{WezcMsH}@WVui&4_d1HB#?t2FmI`8G@zMx@_T!qMgN^|ml11C@e@FBM;Jq_k!I0F@I3D%iQrRX^??6m6mH>hB<)$G7<C|XCGkQ@?!fjW*5AwKiReKwWq?&O}Y=1fHLz~Q(VM|PfkSLSWSm0jUeto(W-D_`s;XZmzX|QJAt@Q4quNMFo55<f0<Tc|MYIYj(jqeWB22GT=SIOlPd-15@0SJ!CiuWqYp1I0wu9kXe1*w<35QCGoIv9``!uP!zGa0te4qSR}Lf@!!#}SQ%hzX7e2+_!me=sH1GR)0*p+sR~IW$MVrH~-Ch(aPX(i6N&>_I>gpKD~+CgxiR<U~mt-qurj)U-&<lWfjM`0etb7g|)!`Y?i%8TUXnHoq__yL^jf3~mPl`l2>=asN9#kU_XLu!1uVG(K)5RWvn|Ey9!D9|jV^o7T$oeh$+uG9Yyjbo>#k+eqbd1?n9gNKh|xEovJperCfUfj@{|c)(vDV?F_0Cf{Bi3on<o?8hbCTOehjyP^Edbe}m(ti`=iXKg3v4}RTne@n`i)#~e^AAh6^9F?bA@7RWOJf(Gt>Q1F<kRGx}3?o8Yr-T}M_?E{`93~&-@cdL`KV)S@!C{O+ZFf4(gc)Yk#yq5Ko9YtuX=fuS_aUK(*00s2qPqa%C;q5gk~3niH%oLiJs@tJiJec%aP3JqU1paY?ojh0YxZ<Wzu^{@7l^JU@&E=hbs{qt(@d_0ECeS@T`S+)%t3owZWDW%0IEy#K__Qcd#3&kXXM0|8+N(LX$)<#vqIp2K?_%zK^9_0f>-n!APcRG=2P!Va0J9_hp^t&Y1hPb<)>|rhHEE4lp)0GjV4bTV;>5n=U-I|ko@DzWh>J)RMFntp;U{mm=&R3&AXML(&7LaNQ;B7Zf;_$^_v@;5GvV^tFA+NEhT7x)-bRv6MelS!7w!zF*ql7WN7N;pA^$mmcAnZhD8bPKpr07a!U4g7k-JWA(2lWHyd{VZl8TJR&#vUcLcoeaVonpd(bdneQk5r`2b6Dil~U+HCC<hNN;19oD~Jo0u<DX1()Is4l*x$?|4uVYjtDmqb(9vC6Hz1Ks!3ABqhWl7HB`XpBxyc8*;TvVjasK*3zpDRjl1$YB_sWn-}w|4YU4zYV;A{(n17aO*`HZ2_chRxkTna1pLOJIDyCKAouvfR=Bx|ani6v&`XiAQp9b-#oA>sEXNU^XFk9$2#_r}fKWb5^%ejJThU#)ZHm1)-pU2|F7OI1-qyiaU5H1uzE{&|<1Qy~T*T!)zzuAb-irECb^Tis$!g_?)b+wab8I0lk2#OX$ct1503Fw_TL5qSvSTwxu0;gs3*b6LC4ehd0X{F9#A*cSla|{K`0Y)ooW1LI{c>5Eo|YDaHc26&J%}Qe4uIpR>{B^5^YRO32%5ThnruJDnIbysv?nQE+s$ymDJQz<b$Xp6+UH}P3tr8QcqiUS4x*i`@ZN{xu;nw)ulVrNBx<EZi`4SJhu}6PHsu}p)+>LvuAi$ONGFe&NE74*GysV}(hmyUTzUeJFCxbw5PyFj#mM#eg>!6f2C{)ltCaMb*UrRJ#sO<Vb{i9HcrYrumcSu~*ZS|*4yWrL{I_gl(%G2Sdc`o1ZU9S(MfFUG$9zfGjj|Iz%g*Z_*x@(D9kdQM7`e~3p|>uUGdw2$hdEtT+gw;gySCD@8IzF0LV5W3t!JTeH*g~$6BK>`8cC!G8?YzK0ZfboxRyeY1Ti?sB$G@sCBL@~qcC~`k^p=FdjOS>7U6tEq(XiXtW1!!KPO$DDD*bSw0rJ)SS%?LX8DRdNI@Fm@Y4GuVPKTdX<5vmFec@y|D+gFJLNiL#Sd#2TK2njPzd9`JYu6V$|!jZ{Lm%jP7K!G-CHf5(C(B}jI*cJ^s_MlKnNTlP~ac~4hB07I4~d#6%HgR90bgSa0qZvARHVBBLYGQSfC(5k7-?@{i#wP?Mi>7l#(wwW>z1u-tEX+WaL9O-$<@UIQ>-Jab?`LABkz=Qr^=iMMsO`yPIj6h4Wx>9X(N3X3jfP{nL6FGau5=tYNN1ah5b5UYH+7G*(uHxy>JR2jj$wDT`pxbPT1ARn{m2<(HBoPFs=N({>jM8_hjE?u>Nq-4AKrH#i|Z^UUAjbh=Jy#dqr3v$4yOkz&k^^sTTsC2jIT8b>}@qZ?dR>`e%T9yZ9An|$l7T?)GXs_lj6-*@u%B*oF#I(hy6L4KK0U}3B-7Tc+O`Qzp2`1(bq$E9*k&?~mDSa~GsiF0>fixB}~khs(<)lp&)5d&3_3?Cc9HrTH>$Q!C^5|JRt%OyX2jQcThji@{Kn?#f~Vw|o!6sgOP<YaB-Pl7i|@p&uSkPt@*sp<>ebG#Fd(Xz6*`1vO}JniI~{117iyxk4yWhbMxQn^XW&6l3-Abx8tKI@`qNa1@EhFPC=42QF*<2t@e9fR@+V93FIq=s=8wao$Jz!FmAlG1^d8JQ6glQbFDMkMBvGtAzK`xu}k1~EvWo|I8^>q7Cj27kQdmd+qjZ&KxMc^~Wc_W)OSXK@$%c;y95fVQo-p?U~v5wG70Amy@24Hg?RqnD{BBW?k}5T}1D`*VMFakDnKA^SP=5&&i01d6t@6p!$R>qv~AnOw~}HhxrI$p=oaO2K|t?vEg<eCj<^5A&2585KYpSf}fuY4JgL@FznwCB|eG2Lp&>05sST+Q2%V+GG>#ESAm{l=Q&VI9=oF%Jmcp&lhel`nfpIDRkiA<}JG(pjN9l;#+zI4D<*RLP}Q}wn*=Va+)15OB^%ft(qZ=gOO$+q2@m%K$O@ftSFl>`@hNZaJ=QulF%iKmDCG*Lv*2yghZu%30H~IeDWV3Dsp9^9=6s2g+f&22}4PkJSUJq%CBnTdK4(C`9Llos$3|rK)A#4YVZVdmg`Mh(AI7@92!Oi*#GEuLE8~xf`t6AF(RbHaPVfs_*-LwW7u8eyUE}+IDF6g1^`1k;NGhpE8z23Vk!y0hAaNQ4KJd+S`;ySF%gwFKtwWnU5BW`cbsvtfAM$z)Bor{?$!1`-Lmt4=TJ0(v+l-jt$^*8Xg3P_@vV&44IV3(`Q6Q_o_`(c=~g^^y^44|eV(<}gI@ky=qX=|9v1CYPsUwVHPOpl1_Jxf*3odkIe*P>CG^_9`TnQAHU2B#08Sz8|7RTj?gBViMz3$s@n6UWqkzAq39BsKo{d1(ThMR4{IFe5_i(=+k=rZG;J(I{?E`?8+Gk0@nCzy|L(&!@1yLkG2g#z7X0;vO<jbn@Mm`WVQ;mOdt(Ct>Ya}{7Yen9bHRt8h41+hc&bRrQ>&jA_1FP<#Er|LQ%@&&GTrtI<yUakPJ}$kJpWv}>3)~dch6QYhn@&VJ;BlS4?2cDwbGUAiT@Qg+#BpwbFqx!Xvmk#V*R(`rew*-&0T=EJ6fH-}_;qO59LsUtYkmur#grHB4hgqBnpY9|@7mvU<0k^$dut@F+`d8O%K%Mpc7T++D7jbmI769QL!;t)fn$iARdoE{nK>=SskWaFkd;OEyx=Fy7b?SnMF@Rx1Np)<vm3!4ULq%4c~TwvOsV!7%gO)+6Q@cW8Y6`!7o9un7(*zMzsYq_-9fRGtmS84C}k$uWHPaa0TKh^9yY-C2_%BOs;a<*nVt)LrbTa__dTBoM<W)z5@e<$LZ~@|?j9G%w$V9u&B`m1OgFp|Pts`LisvDZAgQNd=^ahG)OH4vZNCKTG#9`M9Jo}%79_-<jeUYB_#YoKX7?>VZzN-3zw+T|iz!<#5jSqAhQ0tzcS4Ua(5M+Lc$5}JzO(zCS!BnI)%^t9@f(T99{-1niP!$XbUer5@~6T%YM(6a9ujfU!Rg}nAxsR^^vgajV%VIK`4Vf$2&PEMWGRV~xpxN*)*W&rp?HJr{pdF+i}A|A{z2BebECoY2+wDNS);2<u)=vfuoaN`{EpNt-=KI2Uf<&D`iykf5rjv1^Ska0g>tQyW*-3*L;et}-yd;^SX|V68X@P6F@5j&AsK{C$$Wn~zEY(Ep`SjXNfz`rnR5$6M4HB5gnCH5&pGhngnZwXt8fFZcD}wjyZJe8d)l`)*NRO-e1DjV4jaejDz5$03kwui3w3%PMHILZ%^v6&kUlKalH!Ob+29z*+2gV9ys5$`v@WQHf(HCwE&5BQdqU$58ivGu%{iif&UnZ=Vhn18G>5T8eY%%=7imrU5FG?gC~=x+;{bmlQJQ|*_kvouW?drl&&;bvU~*;pkDv2F(Lc{xEy)B_8b<N0^0{K!CHa++)a-7VL<r4vaE4+FjlN3%IJ(Jya-Lvl9T;zuG7jFxXXU>+is56M6~X&(UW}<98SF9jl|mmQ7)v7b5+{X4`C%v5yvcUwMRv>XQ1WcH9s20>JWdTmaO6f5Op{sfHrggH4?j7YMjGEEFBSK@aXUxp2jT0_vH9X=UzcIpaY1MYD-b%qU6soTRioFYk;uK+gg^=yYp%ElbSy!;r5#$HDbbL3Rd{JcGr~a3oge@9iRv&$G$wbHZI(iBC;3z>%gHWIxtpx9evHWO(9p?6jqpZe6iv=n(FVrVtUl|O5(>&Jei}_ImQ!3>(tU#1M_tgWi@Ub`7M)h@FIpkA`YQj2o*pKd2QrxuXg$~o&(XQtc+|;&1}&-7cC^FSq55E#4EDD5&?VfKy{0^pAPQCiVAfY}JyKltG3etA$kW-Vdn^%nezuxpodztZ<`Hs^z?~oCGR3@ra3@rrb(f|theboK6q#%p{_1d{Q(WbMZymGP^JjMFfbrx~YP($_sJSOP0<n(|8;R?4Qm)<)y6i%$jb4_+f&ts~(5C2xvo*R8lDxGQ!03I7`KL6<_2Z9QpQ14oz&rup&XkL<I(B$q=nQ58$Cvqopb2HKLpnn7I=f5k)4?9Cb7w@`7`e8(`Nc!s@kNB`Bs8sTKwHO^wymQE6axSHQ0zy#!*KY=E)4`*rGrQF);f-qzN5Nf>{S*t(kj?QPe}41hZ?lx?xb926YTQl#0&;;J8~yw@I}G?c(VCavwplF$6DWMKsHo9ilEiv`^7(!hA0sKiZJWBiVsCF=MxERuS))rj3bjmg!XN1BVj-tCz`32eXEO3rEz)EpRwyD?~2YB`lJEbDZS~_M%s%h?((z^bW03`gyNf%H(@M%!dy|CHS#Q$Xi0QBKxjRtfA5OBb}Q{B11=ZwGa?=nEC)auDLK8tg=1n1D{yMDm@jUnxbguVvfSebygb#F&c5Hr4Q$iX0LSLc(pRgC22Cu!BU%@}32~SFIJH=A2DZ}8u%TSaKGm|IG@z0-n{@q!swsefEj8vU@d|Pc(+cid#H5ncNas^Zrm1;Q;)j7}Gjnp5n=_$fmay{yXxKy5!TyJb2O#6S)+4^f)ohnly=$SU&tF3D=llkUy1`F8_xBdi##Xc%0s<5Y(1*MiiD&MXje_l3m8Y8)4X1O5hE83VL3UN-0Mx)%(kgw9#gqeHs$^ea{?@^Jtp<}wVJ?}1OKVfU9AwkwCTniAA7f1oBSGEqK9Jw=5vDcsKnGpLD{FB#f2E2gD{LkokBwR!IbOyLDutptoHDLMGkPX#!-*2^^{N7TURPr|asl)CRU*={pYc$T=i$lrsEqS+a5AOu`!CCK!H??82*kH1vsn`a-(p86O>xg#R)x6a!r8#bL=c>g*a9~Sqo!SSem3ROoRkV=_rI@MUEne4_xn<PPAumjQe(So$bXcBE$nk36}XV0b2_7!oUQ~gbOnQ&+DS&6^15v96qG(UoXlwHoI(WFp}*M)eGgVHlM&L(CeEKP(*C9j42Yj>N6u)HvcL=%c=%5(AbaZ|$Z{am=nb14;1<o!pdd_?2qRkvE_D~g)*rJ4;(b_NzrPZFbaVDhu|!3Hy}_CQxBg%!0~NExbN=ogcQAV<eqoYLQz;R0Jf>t4BD%r}tp$62bPyVv6hK!kqjV-BT?NzyBRkp|*9~p^vf<iZ0GRzYN-SNh?+px)JT=JFk9Ri%Y4RP(NUVEn-yj=x$>;gK`f!6U4U4qAW;7%4x10r{5sI_~#YLdDznN8W-3*&Z(GXS|-oGl9p3vBd!67qOF>r7czj|=kYA{op)j*q{i|9s!e*UUiYc&x_?KS$XPw0&qlOpiP^d+OPEEkwWRh#J#me*$hptSu#eRmu9?uAna*qnQ4w+L-Dc|f}`*MQ*4z$o*E=OjCBeZgwfz41_SJ^>Acfq52mm5x(3Ex21gkg6aV0(UnwI1O*>F%{MGh+EJq#{@fzWsrG+=qQBad0|<ZK{eJB6|`a5oIuDBS~#Sk%>yF=SW-kv<fMTi1;h**SZ%7alVTQwGDHAV2o^Hreo*KKuCLKd6V~xK7(sU-hTV+9yH@2jPgQu6{0Q>^BSYTUk+$w_-vDQ(1_-f|ME{TAaOGuilDHAg3f$Xf0k#Olr_9*!r8`d6-PRjKNqLx-CFcmi_HZh*7#C4{Nf@DS2uK;cg_mOi`}&1^3^Zk@{@qu!dDYY6xJ8>QU~P>*vS6$5e5y(8k)^#;*<O4cOg`=LK;lNlcFHkRyJcV0e1p6|?6rx?ez@>`BIUiV0aM<>|Nb0LX61^7s8s_Xw_fajUh!2WO$xod9~sA+>Z0lK>QDJM7ux4t9DaGEA1Tv%75f*Y%&*0#q1zk8#w{>tQ!Kfv3b)TSTBhdL+XCk<^Op137M3f=T0mlpk$uQWniw)3JKg2Byh~DKxm3vGJaYqn{VtcS<2^C>7n19G<z2?%h|;UXaJg?1t-xdQl}-iPSj+n?oS;Sj+KIc%$n1K>FfO`R41BR6j{NRmGI6Cbs~Zsc<_myi|0}%gwUw;$80eM+RN%Cvi?r-sy+lJ^3`vyzN8RaN*yZ)YZVhRVO}Q#lrv`S#W}5b^=+(<kGsY#D?Z@tv_+gvTy)^odM*G`^t_qx-0D5_d4kTbrlHr5KqQq|wQx*FF7P0~@&DL?kN-2{}DM`N%bOe$lxB}P!)&SH1HfsiPH05EbW;u=UpUY0k*u!MhQJZ|1D%qrZlMJm?1nJ92>XAG4)9^BHpepm^2u0KkvM*C1y|fv+1ru?vA=+dlC?g36dLw3<#BWGSCQCbfES}$=Nm;2eRInXFD=Cyo^<?mJ(hm}egl6OyVH-gQ6(l&6q=%TG@;k_@NQ2Z!HnXI)@W~0WXYJ!Oc1ZC?7IKWlpXH4M$0PmSuwz_2JPCf+H#$ZU)mRkE%~8?epwOo(!)>C~A1IBQCN+_@q|yvRD$xu<Gk<W0Vy&vH6@wH3?WDAsC5W7k=tGXCa#RdUeiMm8Om34RFB@)#%1r1a<?*om)NGx|YgMl(!YY+#k(aRM404f=yK#NYlne=)M@botQq?o&e2}-p7>+^mm1T3696I?T)ytGb{@CV07?v0+A%lCo9N8*5ti}r`=4Vr_T6uLsa!{FOvz73#pQBZhFuAi$9x=I%nJGMiXt<$!TpQynB9Dw+Q@941_8Lc41@pAFM8Y$<!BbPkAxUHZv)54-Op$r5e>~58HWmA2LbaK+bKZl{a5FmJsjJpAlnkU7*G*-08D?fnD)xLij+19`rTNcggytG4dE^hj6Dq6<t-PFB2usrvLiM7P%w+03Txvv&GS3@QM$3f=RY;T5Bs8bGB+p5HC83UrsPvd}J}hxXTu@jW-x~48Gln5`d*vbSmhJ!Q`GQU;IaSfP*+1-yGmP@dH54_J-9Z`=nqOK{k1SZN7Zr`N|I=Yar)^4#k~<@0k~6v<WX^HvWuRc^Vi9Lm3r#sf8jEC#xkq=LE}MqOB6;?tA!?Z8Mzxzb47Wp@5-LpgQvJy5Fai)1?1B(Mf_clq1{zdAK?N3Mpnw4f6p+9G0uT@+JGcM?1_nSN0L}pb9t;r>9z=-1f(aG~-~m0*KoG}~wUi1vdNN7j+tncXK4TIMZ_g|~Bvk9Tn6Uj!MZ1>>qM21vkThPML=lWCZBFDX!TTmuHI(row6d7vPRhZuBuA?IQ?f>K3_2$zxn@}Mi>VWO(e-ghgwk!I<V_LFvFNzoa=wZ#kKJc{lR*iO)uBtr<oI@h8(I};Da0#`#>Fuzl)Ck#OQ~Tp#d;y>J<A?i3m5U?HH%<b)6-^@>3A)_AI{9P6d4!14?IhTS!b`uXb=jAw5W3jRJBP5qk<3&D2vI3Bhn;yHRS;l5d)LNkf|`GoH-}bB$dK22lo=L%@pK3Zu^t;{}TcVN@!1MRF)r+tfzkn2({^-?OL}sM+-XGRhos=UjY90CX$NFg`LPk*XrQ(X-pWcXJHC%c%*w;rXlVEh<-x1ar!PL3VeAnDYU>dlZqd#<p%=5%(@sxN-I`N{Wg7~P>e=H$wy}_lY&_Sph#AM<4I4hC7!mWvUm+-+?UL_7m#r&uE&!=l2D7@aD&>22Cbn=5%zeDH_5p`K3wy+7j$8!wabx4{;-}NZm=Mc19$xuhst8x*$2N2KIzIt^Z*Wyg{|ZJcOD^9M9vjaGyy*eQW6cX+@;|Cnn1G)9%;Qng2siJq|ec4kwH|%Ks@Am?wWnjezYpOIHp*c>Sv%ILBkqf`t@Fl5!Pn0YUt4S``47YVWDjC{bme_xNtNJ1>$R7>VGJ<^GAFv0ZVOuwObD?+Qqv(@8cjZPDmq@Hr9>KaViGwYea+@@a2>^_N@1XnVTa*{J-@3XTiD@(C`FEA~YrbR#pp1VnCxn`$<@cVv=NtEV?J#HQ@VI7z$d+O>cKH8P?ez%IX#AZu8_4SN8I4>it_RB>4BI8IKSY-^e#YocjAN^rUqL;0`rU%ON?X0C3&gHQW)y7_OByH+~TF1?o%-;f<DyX};H@gKkr3&Un!Qw#n6!6Q8VB@G<E@fnR=BG}wi&;dO+gbPq(FGl}}h%O|ea1IcIK^*JgA8)}Q=p%9C0Kh(;mWJ4#|4Gq~55davme@%ju9=#^Ot=zN!!oQp1<wjl`0^*-1j$ajbU^YD}FhC0(Iow~t|F@|b0$4oxQ)y0)5X(FBKl-_nl{{&fO2LW^n!<vo<r;{n^8N35eAXOZ>{Jb?J>EBq;l3{i2s-_6K$?IZnEzCr%F!=^hzi2+{=0(H0b0Ra5O#9`q3X7pdX(GhrfJ&g^X=OB9!p|8jYz)fB@xg0UgvZk$1OrMWm~Ld-XTZ19-oIvDuf>6&+3-Jk~+g6rj>$YI<>7raZSdb>iA<+W-nA5)fDVBiX3m{K;58mj(Kf)lo@{&Op_9)Sp6ONQGyT0`^F3q61%jd*O-XVT}7a+FLuA=*^9|RH^*bp-1vYWPXGp5(7GA_QBGZ9xu|_ywf{Ic(>*1guHcIm^8hm_{l5Z5v$x^=<tn@u`&>|RQ%VD7_7xID(;mYX<n|W`&hjURcN`E-u36Tnd2h5mr?0KdI;h*$xA5+h(UH*D(u?wQ0HptkBffQ@_kO^r_>c0MaTU2>xS{6E&3_R#^)3l0tLU1A8I^IuqJ9Wq^5fk_G>|mCa#}Y*qAYYM|Fl7dkUJrkime_@e*D(Sb(Z7qq-dC7t5SA%azqW|qq*VlE>`|9(ic+lZMP&+58?+!O4=DzNc3yi0(D|{MXdX6LCKNnaV=w&x?S*b0_w~xQ#bDuQoiwHaxDrXtoFt*TEr7C5XmSGrpm}9faSfG47R}F8J!~R#n)@GgEdfBTR0xZ+%Lh02lH%^a)j4|N**4^Mbc;Ujy4aFcw=JDW&#5i&({K-B8d%O8W<5klm}c#t~s1#^qmMA9v!+%r=ZGsGwkr51Yed@J5xRiX%v-Agpdz3#l~9WPYGm@%>8uQwi3qy34Vn~TZywbN2j+35a7Y+FdsZAH`YGg_%f{$f*=VSmv!?vHdcfh{A5cKdy4_lYrbHOX{M&hC3u!TyQ1SM^1){+>W?b6<m5xF=Vx6UroniQ-#tIHAAfadJ9e<|N9n0r20`n3C$Q3aGmx-K*7q%GM}bhn%N`rkfA@FeMBdH)xWCq`ByA0n`JX0o>FaX|1?%-s42U9A;Q*Fu<-pS}T8ROe)WPe_U2~J@j>KkReR|m!u!>ls4o_O~B$^`r1j47!MGG~2Cz4|qo5U$E^cCtW>8*fhejpU+0eT&&UjKQXKOhqvXd8iLfg?P~u@qkbq76;dpP|}Foi`t#L)Lom#;*AbnF-i~fVM79zZRodcgwCW<t{aA15j6;`d9%G^^M`TM`IyB#43f62bIb2oYa>|@J_6JV`!SP*~Arxwha=Iw?A)B@C{?(u<2dETQNE3C~b*3-b>0{MjtSxaSPx2&oGr%>qC38e7aym&3~aVm5VG>v={sStVDZyga4d;=D_tz>f7JWZZl|7vL3Vzhi!7$-?|~30<$>@lmZ~mx`pkWEG9ICgDe8$cCBoiVPa3pt|34{ns{=yiMYl5`WSoVgjunr4hNmO07f#^$fjp;CT8Fel)fdy-`uKXMbAZBZa;=YN9+ksKa(DIQF8-M<c!`cZJ-$J&U}%A4%zaGl>z6sXqzkb$t40xi_QQhu>hHy$!{1Hdfc^GWLKYzRbg^;^|O0U37;Lj2T&3`lqqa96D^@x4C-aEd2cKv`VBN;ceP5Pnm7dlRHEp&2GB;=@ZQGlD~kQ9Xh81!dEym`^50^Zio{;TR0JpY>vmfn_Hfhiojq@Sp~yz;SjH=_f}Tr`@c~~!?Q%;8adRjQy-AJA(^JnYL@jUetfr(CSqtXPxt9nPalwE0yP2u+o|X;vhl2$X8;b-=QQXAX<x_-F($$l1Dj3;DG>cTxYa50Xi8V%G*Gpy9JjrdQFYJHXZm1Gj=xkCp3;d#J;`9kJ!ZQrENT@$tCuCLhor*uCqC)3h2v5%k3loTn2k-E|R~QGErNduh3TDSS3zAq|Ct^HH98%d^pP9pTWM;t`Dw@tEPKiN$HTi(vSXoHvY}neXcjHI-Fc#CBmB1vQze%(qMYD&)ga<b*&{iyA4H9yAZ^09EgA;qChWoaPYlD@VIxd1a7u9!VJ28>@@92dL75{(T`=aBnbL+u}@TF$>pLjVgmGCw6Uv+h5J@)ueEl<fbRRxmk-_bYW=M6hyu->GA2`T40Vz{amm|}Y!t;cwd36j$mA+e|bV8$^AE-ggE=54peKfkPbaY^;@ie(Z+_QyF2q2}a<|1=8vMe$flF{{+DAv)b=KPMIB2-xBWo4=TW&iW=p9`Rgcb@wagJ=aiq6{Nq@7@PNq2Wy#zfAJ@)#r(}k+R$Op9Hh8RMyqi(O_<qEgTdZD$>7=xiT%TWh$o+m2`tYF;R#eJ=CRvV=PM?PQ@309!%oR%VZaFaE2ZN&#@z1FGQm*hEp@IF0K_5S1t0tQbC|NM^uC_tlFX9>u_}jOsO#pGB_=A7p6i8Op_-H`uE0L3W6C<pkNRejfZ`8HO9;I3W23<9t5sNwSCMzz@P+^w!rxp22WuA6tb*$pLka;O;o*guk%uWtZCJ~l2xrjs8n*VP-r5shs)0{nzOf>REQk=~WQRcks+|+(h=YqoB_zREm>7cxw&-}MCNV*PH)lu<@L7<$j;f&wkY}(mc+BDtv=9VUfz*pEB9!9QLs0z1h=Uz&^~ey@=Nlzi8JGNoJRrx;@mwT&Ki{o2!s2i@FS<!)vW}Kq5b(7DofwEC-N?e0Z*Ltu7%S$ZYvi6n#cKfTQ}()EP>S>|KZr~z3S8<5di(*faYDazG^~qQfTZaV0yu!Bk0D;t!<ZNMjt2m^5n{^#)F0LbDGn=9o*Od45#?fL!K@Ay3qsLIrbc*nJQxw{SYp><>B3G~+bp%{NSIMb^QNlTKv2+4^8l=p#PX5{gpEybCAQ{*^%d$l3jw+PR$4;k%i_etpbBd~eb_KiEjR#?y43qN+=UZD5;v}Frwbwx;QcNBaWm01Oy8Co4hd<KJFvdT-Pa=pUUx$2KkkaF@GC)war{KN)V2INGR1TtAspsX{y+{b&|NM*N;p!fK1$|LL!tyXTLa4j{R)@0ayRE8K&e>4M?u=KJlRiMmaT2uTzCO{*6Hi!c&s-U)43)_+o1m#9Rh*9@FMnr3*b67{Yf5alWrjZL3{XYli@fl9QgF>A+mGvI##5dTIs10;k7g)p>T873En+BjpbK=;1T7<!=p=2Tb-DTTgfSUmx!$lHC#o);u;X7!MTLnjCZ9)UtGS6vvWBoT0JJQx`x{+R)GozmikC!?4FlhS+mma3`$Kh*G8$w{b3e7m6))Ea*Q{(iEfTadw)6|hqZ)~2AkT8xY8TMZXQ&n9q(UcXXyX!^~qA9)nYmkM;r};!7HdglFilw99*?Mew;E;s;i67(tf2lVh}rm2?>0d3u8ht{o<TQJ`=V3RgLSX2d_3$>6=ljpPqct?5OEKbnnSo0h}=@=)(WNy>GW0*&JYX?GQ)lob}zP3P0j5?+fF%@pMt0!Ii3&frU-Y5otg!bzb|W4#Er~6eL>U=p&JB9YK5_@Y7G3Njdfa|G=lt0BAMcL7VPRkchIM<bINIM2zH1npfCf)-lqM&3xC*9Lwm5Uz$f)7muTiMA2~<p-%|P5tZDXr2U$7wv8nuT$ynnE$APqjJ+i)ghpVS=yifw-qKD1KFWU>ph^%nBmXJryT)FwzBIs^yxtJnd{BCqibAZ|wlW*OZT7dEDG;7#q+1Xqgb$7Q;Q{ijMrjy)^aH%<;B(QMig^0V|ICZr<bmuME<0UOsGH2kJ{(sL(|-hzMalXY^AHz&4MTfy;pP`%YkU9-nx@WQ3L31JbT#<rl0aLzk~LhpH8_zB`R6QsCE2KwZtxHkI(2q+wD4o_C?TC|Dyb!~=MQo^-d)!gcqf~_-{C`+Mr>aN$J)IuW&ZjoXVv1!!#=gA_;RCnQ(An^xa&ukRf&URnz#DQ(?>ENGA3xQxpXC>)5pX8vpYq|Zgk8I$QAm*F5$2-@i?@@5bS(;CF7viM22O^qz3EkW{pHgIsCMHfu^tzqcZ1}^qeiHOK8HLmtj8eA0nB!aB-2n?ivYL4FQ4e2QGz*t}J)|sgMmLAHY!rb)8aqHjKj;__?R*d&t@+!nRDD{8gYO9?}>6n9M382-CuTfM|#8|J-H0$c9nO9Sgo#NFQldb+#u9a-@fCf&>!Dt<=Ks;Qd#7vUmpGKNT>73=s|vGdvWDBoM;9M<~kWUuBM%T09?Tu>khlCJckY9rFYB63#jnsSkvX;n1^igg%=S4`@_~4@A&}enBuhq3~#PJ=~mEytZNz5Ggq`b*ZVrTlJRAZ&#fNgUL*n`pa}mbcwg#;4pA+;2H&Le~`|mWDkmWE1-LAY@xL7dhtM2z}~KR<SINF;`g6&lOG%Sbv|5a9~h2<(ZdpJh8Y+U<_Hhg`OnqKQwGOC!U4Gg{J;rfL6f(vGdva|e+j|3o80FfQ<2;}N!k<upwJo!Q`nKfKSXn}|49rC+PHa~|5^?DU}%x2grNhPi4{md&`PFC9%N00w)}!EJ6OVlziWI5*u=K3>9|(=z5Q+Tt=r7~+hp$F$iHpN7d|a1LLy;EMz)VI+;D{#%o7i&hy+UnWCWBZ*-$&=&=V~V$++iv38ii}Jn7z)<l{c03Ns_svcou%wiuaT^3w(5q|0qcw5VuF9!ICC=W+g$OMTpQC#}^=p{mc6OxWrM<Txk7zh)^KmsH{#C$-m`$D@JGxtUgPuV<W;vy=#*UFOU+^;X>0i>sVpa{SRk@80l@V=R~v!Q&OdH5<$?2is*@i!4Yy*p+^p)K%(XM$MoX^a*XHu2Iy3G}^8tQqt?hvE~TtB;$5z{yS00f*&E&Zz@e#dSJp}-5Zm#l%b%zy<L;s_?evchMZ7~xHnhtjqhBhGQKJ!E~^tobw<i+9VgG5Lx<LLqR^aJ)uuL+Mlc&;*Um=Ikw$M%P13L=dw&Uu^t8|G9GV#|%pP{R%ps8_QPr~1C?jn=*BXc8*W25cXO}%8U0`-`lI?heErLy=0TjAmgb^r=Lt~LIUnGiAgk}69+H^7!B@?+!<XXupSrVsgppBG`#j-5R9eVXb6a--x2cz8EWTmR(D_PmdNh5FA<rysGnRw7V6=zaix+5wJCgKCj%4~dZTkMNAsYf$;hLX8$!!<Zr76m5(nxx7!8f96N7VYIB35Hyhy->_z2a>!)SyW&^N?3>LSeMr6xQAzSFs6NlB4}Rr{Np0ia8C$slE&ns9r6qRf0k>aSGl$?Dk8lxbb08Zq-2jo$~utLxqv*-+MPe4RGvv^jBwkJQcF!C<fF0tghqSHs+217ls4n0>^<5R7mi`B2b+}hgXwaqXsgh$peqXt8UWGaSKmtg%V-zZ1qC=m1Fl?!2iz8ExK=kXR2E)dzypAR3NRp}(&;gwo|EHCpM3-h6^2NA2*q-HJmV>CG(7J;w?H33Ja+hemUsWX(IZ_JSR!3+nUaxpkwpyVpS2IxOnv%GscVk;HPzO&m6t){(kOm;^|Uz7StTS8DBSp8C9OJ*T0N<h^~yXU5(^CwWGr+}I;XTBfv=XcfdNFlA|80U^aKkHJ_3P!?4Q=;?xnr=-do-~8kIU;a*O3uDFILSxQ_F+6SjT^%@Z?7t8@GKDqn)(iqy}zO8oym_LRu#uDR_PjaxPr>d=59Geam4GyYv+CeVtdz|}HT1*<SA5-c!aui#3pOgN}WR2+1*Hcv1-R1zQxWQFrH%{E)Wq7vcPN^h9DE<7mwd&1Qie*!8h6QAkTuIECf2@nho8Xy+_Gi$#$*QXJXXi$OEDV0`h2Ki!{DVEe3fq1}Rf#0dw8FoGjL@*$G?|%(A5CwrKxkm4W7_S~%+Y2gv66BOX0VMtc6KDVf1VO%$1BfaZO~aiP0uTnQCtSeCVNL{GCLk1FGk}q>07L=?n1Fm*1Y*0Of&jaG?7claS{7xoz&#Bb|1G?11R=8CdF{-oZNdrdQJk4avRJaW(n~7`)vLCsNM!kRTA#mw0R_c%Fg<eGDzW8^-dmV1vM7R7#Lk`;T-0oyQf6AEukD>y(rIt@*(7y~YfjUwo)SrlfIj!uy{|{&O=&Y@R*h|O&5l?D2q%@ps!PNna@fp#lH99GByz7@<eOr#v~2T8o2glrWnB>4RIg!`%R=v}9LbF;3CZFXNoIjowdhqr$0k<okds1|4a}&lf)ylLR%JP6`Bgb~v8+q=E|rh=WL+wY`gANBjJsaum<BiIattzG(jX8__W%J!?fGCq`!JN_XsIk-S>XP-Tk2I_)krr40)K#jMoYJY$>fEyEHrW$Y$Ojwl6fYQ%(aKLz8op#D(qHp8o`i<Mx)9trBxuGj&h(qN;9u|d-_>3q;?hGO&wjkmzui1XP=TYN~vl5NB^gcl)v}nJ9x2co;CjH_YUUl8f?|xOKt4XK^dej6c5NfQdY@EW<%m1Z{2v#kt~h=JDfqS#Ia8fHb=S4o@Cs6X=kNR>vJ^fhyS%po5b@U)m~E$Q?+i2p8Epn41c?)6sIM`FjXI;_~GO!|89l`28J~-(b#aB>UAF4=8Y8ftd7*RIyVhR`OTq|F7UAq#9%V+Q7=EA&aJi><(#Cj|GU-4(J7bZM>jRUKRx%-g*bMj*XetWdT*)X_U+q)+9Bu}19CRMPpco>NI6f-Q$juc9?!d}Q5h#LvuxO=YkslIU>njtYt$PRV(3s%0ca9}+&Dg^HVA~xaWWdwNCDA(bEJ4e*k$v~Mkl!o7%PpG`;c-Q`S4_5v#`PXl=onB2MhZn(rBcRG`dgO9UQS!@=BiCpo<xyYZefu48CkXKx%En!h)@3*=x;mQC!&ABa%;kVQr_jW&_D_YFHU_Z`$kp=+|ZTY#F#gn24kK;A~u2o3t~MPg`28V|jxjQ8sN$N8~PV#tHIllSCdAq)Zkzq%hBM!lMDT3{IF$t*miII2rAiaXIP@Tjs{PQSHiOZ%{@Uju2>SD_<nCY&sF}TP}<Y%)AU`dFrHJ{VDDq4G69~0#fn*EMbdC2kA@XL+q|L=10k>u5e#0$c{or-5n10cQb~IC_d^_{R)Wqe~vf+;vX|&smnR%CTlaxccqyrlI2xrV}qMCT`6<<Dc$tUyVRV!Gd`N1&Hh1HiR5UW8;_0f=8SR~bYr<XT4&`X8&%TAiVOJfoAYs;(BUb^>fUs%QmV>XpPm0y&rPw~;=M1QT$I}EjZf{}@|?dZ?`eD)12OvJ<-ul88+QivFf0o$H;yHIw8=4!*?ZfcQQLpf+K)CjjcL?1Qaq@Z4$laYAC9h4&$zZ_U~CLJTcdL+`beZ<3GIbX!N6Dj$r+!$^36;krJs$PcsuN#<}>$aewDSPaiKCWth=UtNuy7}Oqfk$XVNmX_(N_qBMHJjJUAeW%k3Z0<>Th?Se?nGYdY3b=k?pATFUqyM=IlfzhB$96({{@HPdV7JAhRh%cV!nzII$FmFA?9NU~1et+8YyiOQ(Ih#B@(XD5CwI83LOp(O7f1wx#Kl58ZD3q9Pt_LO_k3b$6QEk&R}F(L1jkFC5?=ZPafrIoW@Yca050zpC{@_I^bv(;2zDiat$B-n}s`4zmR75O<qqM^Y~50ZLpg|7_R!E6w~lxO9s14U(nMtn~ih*WSq5)p|D7=#vbfbx%q`DeQi2?>Y>iH2RlLCH+=Od~l!LEvyG(ud9z&uXvKv)XKRbxUV+^Tqh@*T3{moU_hYQ!DFNYVoXC-zxP}jdQJ7{>}O;)|cArl+J1$(;4l*tUsUDTQjZq@5_$H(;VqnT5Xo~*1z=X|NHXJ`_ys96kCmNrMS*0e^zU8%zA#kRzJ@8#!Mro)@J-P&l)Ag+9#HEPMIa8Qhv^V=|}z<vA@iZr9Y)nLf5#~c;m&Hf6QCsE`5&jEtWvSVNXybcyRdVCU;XdrGiK~A4SP?VrqA^e>vZq%jxldj-dfbfG(qn)A3aq_pI--!>F5LWuDAQqZE_IW|D!C@sH!cw5f9@1u;%X?kGbZkB4$tFelY=)_Jk5m(u*NU;@Gd1`G=vAk3R{{Y&$$v`&rZycBDv^V%%+tk`Y7Q`^5c<NQEcLYtB09?s(E5#EFs>Pi}RpjoHsgq-=>{kW9Pvhiqq9GkZ~8|L%lT18#eL4-Le9p7=CPHSPK*L75GPNpuitJivY%^CO6-J9Rrnl~(K$Ypj0M#gDmTt>~HbGnY3*|mLWdvCQA(_8OGYZi^uPhk$bj0POAXx?LNuXH%awO8xhFtwGsM$bCqN^P*Y$^}~SygJ*rFE7@*)_mXAeC^Z~=bS+2RhZand~r>%Hd9-*rj)_jiep{C`D#k7rrBZzs&Acf6T%>SlkvNCHttgiv%#ULi=v><xAx{BBV`sPQpWtZNj~94fyTnnJThX8P(&~+k5NcR12auj<{Uk~H9%Izi;vgR(4c{-ES3wxYqsXiNt(|$pPbt{k<`^J&b~G$B-$d%WwonWm38@LImoXzJ)z$fv@*`&nIa6NH~+}7J)5IZm}zp)ZUAHNjsgT$Bjw-6jZF_sbmG$#aoC&Fxjya>gBKT`z1i%HZA}^0hD3N*%jz_{1M)r{TGyXUEb!#wMF-6^MX)5@)!&5L6n`1_gwo_kik=h7B9UyzJa=M&P}trNPz%I6CI+xkVVH+HOc`q9u^krtWk%wNtdDGS8l5#E{%bY*^<*CG>XbA$U2C5s<+&&v&IK_^!!FUbtVT&LJHcaDCd#*TTjQgMsj8}Kw$kY41LZh4s7m8j!b?a<m>LN)$}o_Gf!jU9ya>%BILuiX21B7x2=gkmt<c8;ISceO706Yf1j#>+Sdl#C+Iwn8u&Qm%DVg!zJ>fhO2a-rH%c{z=+(;A?c9sBR1txffvK(~bpeBJpAmK<P1wtg6X6AX5^d9M&v<qTy^7+gRew=jS9iCUgafeX$B;=rnPFg6^y#-2(q)7{O)LY<NwhZkTi9{k%<t=OPQY_O2tbmi01qmFXgvn!nwCd2Eqq)Nii;KM@4Zo?jcf`z;>4+T|y93)9tTid0#3!bXjt<u#<)&!4w2KQ13$KV9J|%nN1VEE%3Ifp4{L)-Dc9~OSTbu?CXL~psaWwkya7=RV{tI?MZL&1l2qngIoIWFU^}_mf8vVLnn{vXQzsZRr_a*})$G@)Yy3y-pF-6J1p!1?A1zvGuqgFCDi{)ngK#PwIz=8zt4a+iYADFvDytqq*CiAg8yNV!)AxcFN)3nGY1i?NyE*>102D^cN{O#b=hg;jjdYF|+mMI+&K$dw{DtU<%Nt_ALhOM&M|IDv(Lu8w>%J^E9RaQ3Ap=NGvy37r`OMSnCa&Xc}!8A(b4Iq`q>BFLLiZDzGZC_Gu>F$^2nMkm7KpYW&pI$+?Lpf~np6mtg`G7cvQ&;LI5uee)cB$>jY>>rxZ*yj9Q>>1gLQOkvEXNsNUm#H2Du}Y1U(FNz9#v+XUd^wnp7g%PKPRo4X8rloKA{ATa~%BnKD1H$c|Pv(_7^fkW#Y!(akP<v;ecU~r(4s_Eh48k{lnkGug>mtAo(%!bDP=&Ohc-aoMzPKLG8-o6qlR5{)|t*Mt_$c*D3Wo*~w;?a+)F&h+c0k|3m!mHNOv3VP>3Do<AjS*5}KQn%(H5K#NJ`p5ksP_bOGQFiW%bx-JQ)1WuQ=UFZqoBn36pbzP9wsLPn{t=XrX#A_ttx@ZR7nEddVexiA#MJPfUg@*Y9KTXMo>?y-%0}b@ygg$&qEGD1tnvdQVdB_awbzPW<drXs!zdi2S#)kBbjomID!acz->}`?8VkOA3-7^OZ7&m-^M9iBfG|?_>q%0Z~;)aVGA5~`Zg;@A_pjbfQu^SR964Nl_0}Lhz2&bdKF;x?qhXk#8M9QgB9bY3<#Y+5uVx|rsiU$hGp^;Ev=_jLbU2RgVr}6CESgzp-9xCF#9?~cU9tOEKu(k3LxdO|JwEq>tUW-NEi@jJ%FP$~#`I1KHIp0=^ah?BAtF3oFp09xMrIw}AZ~v05q`6Xi>Fe4`C#DPvbpC&}(<)R{+zKHdUgk+{rDC}*eSO9J_13krX8X3v|EoZ!1YI*Czn!(g)vqm?%1o=S5V&duh>9O$E>%#N6<<65FM~xbeLSC5R3cYmFjLzpZKeNUYrX2VZxu9s1qC}L2*S)4{nf;nTIsa9R)t$HcIt{N1fG|nlBI%zM=bWD^FLFWX+=c^Lj{ABb5e*2h^4gVN>&$r<()DjQ#>n`NkT&6L4u-sS+6ByFva=p-^c%Np>oQX5EMK>G(3P@S}_56+Q3T8h}ZJU1QU>I8KlC*!vn<v0*QzShzEs;hXe`|4I&;CAQ(Vo0tyELaPWwTpbrVIoK`4<KXOPbBtcQ>YZQmdKMj)t1uEi+?1cm#Ipc<0E*P8BE^;^Ux)ZqE6czs9Rl!#9*b5jK5KL4sP<)dK79dPaR3IEI4(@KSCyU2|Y1};wEJ|6mDI^QuS%tYMK7YnDsl%vL^$VRx0{{R>6HyQ-Ad-n@BAGl+qcAWZq(h4n3DG0O_$*0NG-sHR#ux(w0{|j`001BWQJ0bOaK0WGsPe&rX~tDWTP6mctd(MnOF?q9T7I%{i^0GPlUHYpdLY*LV2A`Th+UM}i4C=0WIG$;oo~I^bT~`BBDxHD0hXnL52}+QXuG0xiLh6aamlxONV$ZJJ`Is@RQeW-1uf@1bO_?k$Ul)?+F8c?pf$9_2#fdJ`^mMzG~Ih$77tYBtNSf@!D)gynX+r)w9@a*<!_>I@_HZ|(l?vUqMEEIb#$zVUVdk!-&i7B83`B0PY4hk6_V_+>q>M0rxG-zua9y860%a2OLXk4g1mnSt|?@@+cTaG@Zf|u0*4D;-MlPX-K>S7^Sld6$|~#bGFUOsLCsh$d?p+@CW6G5e77>d&M#rZrr7;GFcmpy{$@LWGrm=-4&-2@cjR9^R#udRUa3{1z%zx9T^DRuNm-htQzAlxfNpO9B-S;-tIyoJ2hO3HSI0nnUf8sJFTG?UOhqvisSF!sD6!-L=|LG+05c>jPA)79%5QwqMuWY3K5Uoien=~p4;C8lw~2xo;7?IxK$wBP&v*s{f%L1DEYD1sZm<`Gz(hOb@5F};u$)U2635by(-p0DEA^Dl31>oLc@9auK&-izUAgwqg}7#u#Z4}oR<vmq;G4qFut4bgFcf%WMgu}Yb)b<3K`A|@4RVt6^e%2{!`&#N7rEK9Dt`pP0xMU)Ti!No>jF8NFp%t^E&@~(p(U#QtDs_5nSM{(mYhP;_un3|=njdI*le_ExOK6E#g7}^oM}sh$BujXEkNpl29;&jP81$7$1-2ie*k5_vpl0$B=;t+D4bEzsut;r!;65h`kItZ8gIlNQ0ULv^T+oK(%EKGCBme04C#Knl9UbJq(Jt{S1L+lrsfrNw+n%wd;%hNd?oS}Do1HaSQbKBJKnjOc+Arybj=S<*28onU#1e?YJ8pd3<&Ys<(PnzoepuRn7M1>u?~+y+VLbPEdyncMW-CKQ+&!=`C@i?tFs+egj=wXsbHo5RBn=`YyFb|GGF4gfHjuuNAKr~Z|YZW!gT0@n*#=!Q{=eJ@u&gVQMC~B$i|8ikQ&>l-}aw*s{*rfUi!{+{DV7uW_H0JhRaXU+t`jqhCwTiY;#^S=3D{cG3=ZqIi!fp^Dva`uwF{t*e(vWrD*iE<ntdjWj~JoNn;lj1t+v<wrTJY?%Mcn>~F#yATt7WOfEVrPCzj=N5v!D(n3<y`Up#ou+GXugWts^`+z}YKv!sxmp`j0X?(?#nC^Odp193et>Zgot*FQcy9a_nNG>=yR;b-2tl<XGJd$p_X`seI=phLS!p9aXz`~HUeB3n8m9S<WHmk-PZg?)&YRPr0@0UktnqZnpRo~75A>(kiqLL4oypmWYLS~%JUX7N`)@?qELx*d~r=e4gb6W`xqmc_g3q%g)u8#DH*iRC+W-ZEtxyB=kPOg6j6BdCvT5y)gys{#%{pbhW5qh5x(EQYoc4Oav1QY4O7EeJ%89~BY!A`{_M`hJ4(zcH=<t3$?YGy`gF-Ml(s+xwAN3~Z2c?;4mL6$84lW9O<kiZX|UBj8P(1OMNDM32dc!8GTQA5B9OC4KqZ`83uoKY~^bcAViu1H8r#tup(;6ttY!;4Qc<Pu~s2@fhny;{h(KNX)Ij9JrP;@#Mgama(|engutTP%L4)Hj->I6ML{#xP2knBY_z@e~;v06K1MYB%*MB>n6<BR!m&BJs^+ePe#((Lcc$3?5u)d8j?za^4*t(J%R+J*Pr95K*WL4bni@I5UIIyI7IjoFLs{g(;y$dQwrMOJfWr)Yu?93V^{Msrh%PHvL2~&E}~C&_?T&LyT8>i?)RpFPqiqu)je^5`(lmW>!yE2d~2*b0s{|XmY>ETTySfMT8p)<OEmZp-Mc0#tNDVTu&1G5|JF#KajRIW_(ht8$iN^cAR?j$AMvyb324m2{VPpH)WS>dn_!^W>y+y&s<RY*g2r%O#w>Mk+aZm5_ICnE#K^l1^OJ=aZALHFHgWq{$n_Ri`G$wVxq$TU%N>@Me)fH8J3E=x*ef!4^NBUk5@dLF(G|!slKI6aZNZYQSLM;u9ea!t435x%$WLM!xv{8fq98R@yWZrbb~Lejn~d$xGszrMLF~pEaC`S+;8n@IYagVd$3Irzzr?zZ?Qa=3Y#Ssj%xk~8s@OnZFVDq()b~cwX2vC>(2uP`2V)A^+4H(gIq=c#6Sa79APSSIUqP59~v{OyzP{-GSSD10~9aDem#u2$v6rW`E0JJvhF5mOM^h`K~WK3dmli+l_T_vqbm-00hU#?fz?}pg0F2>iLC-*91kpjioPb|iX!-~0Fg-?Fd1Kq_!EbEXtr<wxtzw^YG3Ua#TAT`Qx3kZ`hz$AAiRWbdB>1WNR+x%2H!C9NiJdtKO%?oy|qLW>RYh+$PRZAGuqIbWc=lcSW#y4Xjvi$-?r6G<k`zfrxC79M%d%TC3MLFhz<iHnoG=`F=tN0k3Id1PmW=<*2WKJ6auOM{Xu*#m*m5B#Zy%0H}P|8d{f-MS$$m6%%gXkRpD|^m|*$VC$LOHt}FA^AT%G7>OfxjlUPTfKj_%g66kTiXu>r`>?hft7FeS*7&&ogougO$TF)dCNLkw<>4Ib`4$*ZnC~fT&FRsJru%PA_#%t6k=-S7<W{RLX0UetB@v#JHaACjhPPQ<1T91?K_S1?zwR>-xJEjHK9{(d@x>uo!^Wo`Y#RoQcv%<$Va1*sD6&*36{J>T=`$bX&_FK3I<mVVf_;!k^ib|T3O@F?8ct`W64IZ%R`i8h0#w7&UU8tQT!)wD1iAlzWBaWFyr&E|eV}WANh`(VW@<)_Hv(-n0u2Yc18a?NyJ`xzkw*(H;^A-p<DDN95;8NAMSRD5-8-Pkb+bB0XnNaNmT{Bc7YoQW6^`lA&wieT~%^`Z(w^#kT9ANtqnL^v>UvdC^HZQNxE4A4x9?-7g1}-WNjJLBlVeRx~Blyf-AL+WBm`mBKUKD7A)wJVcs1yv;lPv?u;ED1Po*+;7lh@CkvjpA=9!f3r;&;?VPt%EfY1JBJuYlpApe<6mb!c>2(-kdN$-$GIB-$07Xi3~A#`AC$B95Tbv|y<QXQC%@d6G+cCV+<Na$TYKLx@>8!;4>x@tLv2_`WFZo@B}IIZ^{SC1n5<-CVJNtg5%(6!l94(Hj%?s(yQfl10j1UHm(-CLLu{THu4{?wnDW*$FFnQOG?67{K53VtZvqyoa%`b}gn{&QGa0aY6jz&6dIWDb3Pyfcm9jVHe(V%(=8SsQ3bR|CZx5Q}BH&h370aH@^gNBy(LlgVW@!<5&SO=&IyH0`(U&NVPuj1D<{YKec+D_|I{g!<J2&A6-`>iwe6db-6%==6o1U3Dp4J)Ws0U=fzdGzl8vBd?29~{5$~ZZZH8z_tJ$&gtRE9;!qKB4))dh@HyuLRh%SW1%(&Ny?3L8*rNP1UINaUSj*YimX=|NSagJSNgE}err_IO8AOc!piw-InN>v43qbT0_*qO6#L|X{k;Bh@hOPA8`C43G|0`84WG%4$exxH_G<qyfgO>Pl*!l}dq)oP14@>jUf|y>AVexYlr`UH6+jW>9k!#46U0D4^zZ_7O3XF!eYh-Xj@<RoIUlLG7fE0j|2LB??O9cGB8D=6pR6jK_crZ;n-(?bY{!v@p32U7h3Y;}GqoS_eb0fONiq}od{Cf6^;cU?;6`Iu@!D<tAvR1%bqR#d4hM#B;<j)H8VnYnV&quwm>RX}4lP%RtX`DQ$eN`D=U@&%%qU9wdmSk)0OVZ0F;g_n<xX_pIb7zz%jhRQsRy;BX(0O=7zf(Fg@I<`Xy3Wa7O{8o9FbQ}WuWOX_Zy%fV3x)uoV)a8<m&y#zkVkQ3{03l~SgF$r@ChdnHE5zoj5(|xv6(Q7a0)9rgKq^PU4^}wUwl!hHVNwl7mQbmh(#HrZpRT-7s~zBuE2nPXGy;A7*5I8eta);QQ3r)o5@XR2esiBbh4=1u4}7Qha`767!}3U+`<KwqN)%%pTZ%pRum6Nj4fdGd%x0drljZ(qqRzCF#W9PHGkVuxzYw`EhHq!!ZI8LxALeta8AYbAK%3>e;(7FvM`t)kpwqSBG2X(TZ+eFpi?n2M$vpw*AGzyqw%o=BsGl;pD@fxsm+V-y4EoG4X(IMUhB|^35(L+6&@yjm^v{SrR1aJkccOWNUTzs_1d673QM)mR{y7~zHbZ@Z^Rav$jC~9G6;$UoumaqjvpZtTD`^;+9OLRpRu(9X-{)C7{8UFe|YN>C0e!|dY4~mno60c(aQUHd7D+d2?*$n+6vV?>?2Ou{3>GtiJ2uJ0hU@=pC3~i>PL&Ek)mhHU1Eu{F8?2!j8|1kDocuujq%6CE1fZoi8b~|kA<;d%}K$bZ$CGP9&CzB>h*wNy#c~*$s}k-MB5M{cZ(wjTV|&g0YczGC-xDE+t1Njz|w^yjDSpx^6R?I0)`8~>Y5PH3XSx#SMyUWSOKM``u$b&^U3zM=h`kh8Jeb^Zj)!rZI2Y2C=;NBXIR}Yrix`TKEj9KM(s1Nd=%S6|M(jy{1_NujKC}P8N5P_lW*kIYVo!?#z5*-wp0Y!&LG&eE5}O!x-n8457GO;3DBX?LF*?xkNs%tk7?LU0Z~Dc6+La~_C0`D4uqgHzV6nca$X9eg2HcqM3o#gjAk$;OpZX?-vkmR&J~Q?<N%PmiwJyZ^vZ?goPDAG3&w-QEt}?tDgpE+6dh{_4cTL2=4aNagGGVAQVdZuS1>5c;%Oo0X9toa>1Bj+na+<_f|f-<f@lTV*H4#b&@bq%sD(1bl0&ym5ep^=_P79j#?Uvo4X>QpX-g%Giqm$d2f=)dKfVrgucAKR?}h>bWE36uHJO(ZM-BMl_m3IV3P&ufm^+Jb|Hn&il(CW`P3Dm2ob?dcO;%G)ja5Q7Wus<Fgk;x|c0T+zMz-+U*=n9^8!yHV0)!Oc$BO%E+?CPOPf_4p20a8M;pOcSe+mTo=}sE2X+>E4mynWzA>W6swLfDvzo97sCH;{=GJl5PYk|Rkrat)UL1kDp<KA1|QH!yzV6;me`JPQout%l{Am)unz4vr>>@dK$*r^_v>RLC_?>+&I><W&Qyeh(e9woBmgha?~780RS4v7%GHT~L<2vH5jA4G`%L5PsuCR^-hpvC{4TKFb8uVV|5z~8bE*&;(36Pb)HWEm_U6ViG?gGhBq7JaVB$bXEsnn^Q>k$V*vLV!?b^$cjUPC9N+Xk!Dc;CSIdm1OGwEb>;Z2<U)MtWxdK?nqBBN!%u1|6^ike_VOb<FF@|amEM1fL<mTkJ+p1Be}(M99BVxU4Qe_;Nz~8eRi(cO9g)f?psyxYv7yCi9B}K&Rdi?+Olq|@CO-G5e-fasj02g0o+!CsCirG?AGpTkoC^lkkdMig%SdQZ5J%qbkTH|*3yoBLIx@d6YG1kH<rK8T{X=ybz!lmnpv$z1;@QL5a~QP53k3iVx;8l@;?3{dkl(^L5Awcfya<}97U#UlIlqluX`M@-17Pv&PBNMv}@tu@FHwU8_1=<z=9)CoL2xx>I}bzuEo9>87(#)yUQkL49RY>QpIBRJ%|V!U;T~}i+4aO|C7VSOFacNwCR{pmbsNF#T!J`h94>G%PSP|%TFJ5)<RD+ze+eHi^yI3i`w_Zdv2TS8OieM)J_941x$HvK|$WCVB&cT-?3IrIGB}v-8m@>=yZGuJa8##UQI5$#FK-(MKO*ua>v{J@YvM7b$)5van~g>0#<`B0?mVzzX;Tpe#}00Q5Q$O9=Bhf6T4RF0CsG7aNJfWl+>gpXzGxfE)d=?t@NTl(ib2p(u9cXq~3YN-oU9tNLJQkuXFXbVWnv$3dQ5Jue(X=;az&Xww|a5t?EZK>lqXK!~gsN)fF(=^Z_9Wve0H(aM@A%eN?L2Jo5A`f#$s0ar8O+xbV`_a8&fmmGWE_IsHh=1QDV>=l}p-i0+$hcWDRXoiC@^`~fxUoulhBX4+I9=D1~k6>)q1N3ZeyS6^7!ESJf95Y8+uy=Xvh-$`Uc!DEDFp%vVXq%B;&=AVLqW<Ej_0h1GZm-q#p{07Rt5uBrP&GGFXbbbSgMHKhP1*HRZKW9Jz+KhbQ6N-mTPEtuOWSkmFgr0?4yS5c9e~mMBebJ=3j=$F6@U-W@o>jZvpUDeiRSfGDPkx2wykO4uFxTF$0>%36wxXZPI2A|8o<P5RAnwBe(`4K^BJ3|?XxK>SZ6Wrr?wOz=#*ai2>9ju4W0%#ahe|I*HwHF2)&F9G@RH;o_APzdh7XaYE2dK<H)>9+YoQaMrAGzNUJKhz(%H4~05oes#~yHG1MtZ`!o2!=FG#<P32h>`TTZkS>GhEmZvJaxVUP>Vt-hs*?*RP;DIVkK$Ln_}m%1N@3va;EHzqaWff(ko<=C4yw1i{3I8=l)Lfqinnx&eqoKTANCnCP`ovDdPZ$?BkKMnSt1YfSr*;}1I91Pl`{54}FR}LG?Q|v{2p{BxNMb#?;<wOi>kMN-Gx>%47UFjPr()B>SHUOGdj#+Pdxq!><ILJnxH9!M+H-BU`Avt&XF%Gt(aW2$J$`_z&zf#D|&!!dE#7tA114^-7JT9tT$yT`pvE7C$cDi5prJGKhQ8W#w#IP4c&bn7zMu0YL(~fb%^61h5>se%f>6%ZAH-|+$n=5J~I_KF`P#&rSI4Mht;R)12z@Z|aFBleRRhjDVR(tpyvt;5YViZfLSQnvK|87M=p%>gw-Fl%ZI%Qy7sP6;!Le5u~=@2_@eE*=YU+5YMSLo$G+$UIr86MkzF>7nG0qj(FukkP2<S0PhTvL#lpB~{!tkAfvB^0gdNL=pA%D9%?N6k{FiuXxmywBu0fkSdk`|{RLcqd&-NLDjzj<2&%unoTxDgIu!D+W~j&Vli#z=}Z==RZj*k0V&5Y#d>!Lrr4Oy9Cdw!~;wrN-oes1_JHN{<QjfY1Vw-o|(?$mJU3Cu(m@#gi!{0fFdJUA?uYqT>v|0xsbU*k#xy|J10_K^h#VT!*hX?s$@Z=7ezr`o610ecZce&>*f+#nO@)+ps@E<LmWL8-4WT@fpZuF|8`>xZhZt-eNCQ3*e#>~UtMeozjv7a)`L$$NIFpawlj>Y`Zm{h&eF{T$S`a&lyR;)A~M>~=m0tF8G-s~hD3CjzAYA(w^3NZ==_e)I@w!dAw{=}SJA;VH}r7|pr(4P2B^yi%?M_VMlu=pMwQa0u+%gc$75PTbV`E`(V+nyP^1jLQ5E%4goqukd;u<S8QVr#Zu8lE!mutPp>!2Im>f8dRzlFpJ*cGH2-_@~IM-6&45G%HBfgo*pmhD%J~t_K(aD6=sX@2*&RpTt(!r2|hbKNV6cOwsSym{Qn$ocDsZu#faUQhsoQcUD95H5rMjv(un*FbCwXt_b5N34IO~Q`*4Y51I$pNlIVA`JgDN2=OP(Mdag4CsNJ+yi8v#8k2*Z3fNCc+Tn1*8D6Hzo>WwKazzYp8I5d)b*AU=ezdz-Vqaq{caXu~d%e>_BFyA*_)qn=Onn56=ViX;kn~!DY8pt*v@TPh@1sH|F^CmDZ;J2%R6PrxU5OK23eT+2~eu-@ber@<HE+N*C3_IhZ}6sMt-odfj26TOSS)oiCG>M9u>&UA<^XbtBUL8-8IA%OY#+j@@1$s&^$=Zk{k{fwC&2>`pM0I~xI*c6U&`ioCdr0#n5kBuNTTF+pFxJK&JWti}4*>9bYw&~xA`O`jDAnp+pSugTUM75$U9BUu^~@)+Hhx2Q8s@}^<b*>O07MM6paaNHPQn$pvChB)pz;>y{kHTG2rIZ9(CMDrK?vtmM<zN)x)9ZsY2Q08zumlGxl#4m-WFX%~r-q{eC4TsG*mq;Mr*2d7#vHsvX$2~JR?=pQ%YcS%1v=UrGa?W&6*d|4bXa~L0xV-=&M~eL%x0bOOQv{SK^^AaSYZBPbW5L+FvZ+@KE#KI%iXmusNV=uGy=}?MVDWxtZ1nNe^0~{qabfhQ1+IMD=yE$lCkZI3)=O`52T(FCkKLn=_{q;K$F|p=8BsXFv0X%<D}%jC+mnZfHu@7+?i!WZD}~F%XtjS%%6F%D{jKm(`M?9CvF>B=V#-{)2zX(&+L=rY0es@1fMh_3(~pIEf@?5UAk6h2v`?aO{BDQ8+)*HjWq)Sg5>ppAjnP}3PKsQ<_skOGu)(mCW*=AkoOvRqPw&kRp%q)27$aAOIo3I@cs5Xk_Jd3410_<L{m8Fur#oN+Z1!y%^d+0bqj;B(frA}0M=-A&*ZhO$X_G4OA_<Yakr)<xifk<BirjZ+D?gGD8;sIzOhhmpv+Q#m4qxcJ6ShuTm1`cC_B&>GA~l@6RLr0}^lbE5=rpc5CVzOQE=Uwblz?pT1`n)wHvR!FZX`evG{XYq=&WFsD?QkpJL!>u3-3c*`@~x77q#&ZXR%2Xzj+1#C24Po)3Fu?(v=@kD`QwpA-2C%+17?e6+tn0lY1LpsMJgKehSfl2b%CK;ATc-C>R2Q1%iSDApxLJC`2GAFf;&e({wi$vp(!Pe1uyWIl#a4p3XZZ0wB$7fcpkeBB#U-ZJJHh;)n}ZXn&5qhBL6A3qpUnfdwz1rS=9yC@kXtj|w!CV-_MNR+L&xU}9(nHOG{8vqXk$E1>CGL)&ufZbPALb;=pU>jxnPk3fIpRhu1_Vwzz27Y)JVHTa<04S0z=DpW{Ao9U2{jv>Ce7qFSZeRJv&*g&Ib&xnKEeT4HZNMx)eH8ZWe!91|qtc>y-Hv|BMz;RFU+`weRyjWMan8=M<$NRH{jOGoNdlj5o<53~QR6(-5RrHO7!z98(g3{N{ov7YM9@||q8^URT5q)LL!!i9S38odO(Ux)lm(H&V2^KvJTmeSElP$+^ta7Me1ma=q<40^iu^Y<T`mr{as<?|8>5#tMa+GX~&-irT1pvpB-5@Dgyb~i;HgiaiZD9uk5XAqj_-$Lw_&#s70|pu8PAo3-TE-Y0ajXGi+~VF>T-;`g57ep)Gwy#&088(pWov~F&-y^^$%L`5jT(y6*DXVNS~hF0hmtTkZj|Eo=)nHTzQMs2CM*o-ej$4Vo0p0xd|dg>zQ@4{Ru_~?%H8XdH)A!!=ha&$FfKDfrlyQMlapux<rH*$=;X>YjN?awJ+<sh6|%=L(jP!xba|>V62=P`O&_{R7C^khwiQE7HWF{oeeBtLTI7rxN3^Yf%r2#n1ol4#tuFg8HSptIU#(6AIoko!s)ZMB(j8x&K%CLoM+mxj_p$X7Jqa~w3lsaRs*8>X%l@t9Gxc+3j`Z)Vuh7#i^U(QSZ51Afs3&WZ$M2x$juavG8^x+c-|@`wm!cZZ`}E$kU1xFlurTPEPML97f?0x_=8NBQJ(hH3BEmeg2ITyasXb0|8q_8%85QuCsRSTzY)7{BDG=9BiG%tU!SCq<BnlMI7he-wZOk!D{2|~Mo<M7G0<aqJ^+sZObYXaum?`)kupGfJ!}ms09x-qjIDxvC5Eei*+_Zw_xj9TMPg$Ce<5%g@P6gOlfb!fKyYO&jX4X+s1?l^E>nfXvy3?q;BuSD}`E;K}BvcHxe`q$Lm{B{4;c?ikg`NlCtZU!)7_18q92mFS-9$3&ouzxL#Qj%(ApyG~qt7^v75#Q^xGTMzKY;Z*B+cOG-9#OY3{5A8(J`3R2K2*60fEpUK;)kL@G{tp3~hUh!6?wl-2fu*3Ex2ULiQlBPv!qa)-xI3lVTqCcZ1s__Jw)LSO|klJWL?6Vi}reo0x{w<YaxhwoK`gU_RlZW$KiI&$`<vgJhC|!ay$|mYX%PfI+A5M`tZueqm-f3DO3{=AARKq;p(-MFf|fw;y>JbyKV8WtTOV3%8L6U2r?1#zUhkf;va%-8%W}QYS<Vk<&RZ*+Iz=7{j_5A*2s=>6jhNWflu3KYJ0FBoLnU=hWrJ8ALxo@}H84vq@Jk-$bl=lq96VFtp;Q1MG?#?~#~ja3?DPgGPv;Gl<aDR9VW2C|z$uBF;|`uRa<lSS~}QMQ)~R48*c9%>Z=EKL>(%_;y+}lnS}Gbq@g9YN?PoVVa!uhKPi)qoHjpv{f7<qT&t19nhB3oZqPld_~aXIOK1k^HMw#RO5IW{-T+9EggK2H-+ZCW`-nBMwX;yPXQZvB3zX*r-rB1(b2>ird9^_y29Euj{sR=$L$tfR$52Fu!)36Sz-j$t@Qc=OB2WbIaIZDMo<QU8tQUuKldHp3X6QD1R_-lV~##69VA7z)i<yy2Kz*orU6Gy{G=JKp*Bt+YKYkMYO--D<p8U3SB<zr<uhg+0bObJl_o%t4SLMp7N6Ku<t!iCzk&EmkU1Xs^~f=Hm}>l<Iw_>-oF~ulc_A!70buLs=sFz@&uDEmTbwWGcOD;4w6Oed4=@ziQd}ox(sfM;T=G|Y`UE)=jQiXq%r`ri>u*08<Sn_Av<VbAVYw@Ec1Z*2UZFv>wqUo}_xGc}>4m&0lPZKPB8(k2t5x%_sC8sW<iTiA*Lt@YU!d6G&jm}zG1`MO#Rl#!(&}6mi<84kOKb4aFt_8;V#CMKzA%C68n^ff1G(pf(F!9>^^kAb_}Wh<YGs?;zvz8_;pA&o*-NJU=K03UnI--xIYXiUP*on9O@0cTN0ZYLGCIO@Nv#2jK@vQj2IrE((9>vDaGZCd#YffE>!Im4Bvk_HR9YR7#l(IvtE&)s*}1)KuvaJTHNFjK14a!vU38w}^(0ll$!7s1_L)_E(<Ht}9VvN*b<{3KZ?$_dLO~P;Z7KNaadz*lXwtM)%s1Cv3CKX1fJOqil0$}*T2DZL_2WQ?-JI=d^~t$*a#Tf-Wfh@eJ#*ifQ%o}w*I9e0+U>```AEosizSfeDJE~xR77l{==f}&;{fbBUOIdR?xVnfQL5jEt8yZ>*ac`*O6UTHy3U-&2aUz_>aBiHF%6nzZzLP&^vQ8x4itnWaV?vCJ}<2{Ptp~kv|ht7#s6F6v8Q`tZh}h!?j|)RI|6ceR%+{K9wAgHlp>++cbmbrYr1zbn2zRs?lZsk)FO%-)Cmm3y=bq01=@6@mVlDdP#@0OIDeC=Nxjh#E#T{?&Yo7Q#AFr4JgTyIqIr#H^#NGGS-tDSUoI>gm3|PwMxZHyG)YhUI*7oN+C+ih^`gJRG*o{(AM1~CtAC6s7=}KoF{lrK?+4u2oZL5TP<X_npEMDg=iky06vBbk-gdGAKu~f13L+@*qxg{vI>uyweB&I(xZ?s8Gt1z6G#&AT0WjVJ-6yrrZ<(5|Jq}*SbCCPp<f42GYF^(z5Nv|>u%<<O9lk&UCT!@z#O{=-{-SxtGmg}xK2D6wPGFr{{aC&QI@bOwgoE}t7Ql2uok>t<o7gl+Xdbh)<ziFlv3-$fXuvRAzHpbklC;wD&fo+FFu`#{85BH7c4KS^48D<y1Eb50!$2g5orkiHr=K2Nmbfl>JTKWq)nhMSp_y+w<*peVWp^Lw4sGp(_uS>g6Kk?li>u&B+yoIGv#FI~KvVUZ64>y#<sJhvIo*O1S>S?!v=gMK``NAir9nt>9Qw-yGi&yFwt+u-VGzt!P+p?GM=)^$8rpkCSRHR2<|50E#hg<F&;~p0$ger(JVq*%srVXjK0aVss`y*dYDB3(yC2`LjYZx0NOriIGhur%0Go_Ua(lBqApnol$OK{W#5=ftwDkzmFknxTMSw1l4{)@qkH=@c%6gzDG^)w%51Y`$#iAInFqv3x;S%WnZWF4JnP_3z0Te^m?}B3Xp&NRib5dyL$isXGCwgI@uyMWqYU(Cvur4B<A~cXsQCjj`Ab(kPvx#e*E+l9dq;l^`QHmcHHfn6J<Ua(-)-&R%Q3JH~f{G9$zz6N}1$LYjt2FdaP=+|e@mQ+pvv>kn8Wbi41{>bLWWxEuALS)B<S}DYn5c~P*Mcex-q*kp`j<_4_slK2zA$~ylQ_rh?@rNL7gTD(5VlshAcA6yFVjDM&aF@3E}4`t#oa6MObar9m>Z<DO0BAKvuCk$h8qTgX`)x5tvzb(?57zQhZ|>OZ5_yQQ1U%(<L{Zj>zn)nH<lw5WGIx@HoB430yJCeu#o})U(3?XUDL)K@Xmk_uK*dnt-RxF1Tv<T(%5k{G~TAgY$<(Zh<ETsA}Uu6>Na2aOkv7tqzIf*=gTZsyKGcEXhvjT)e^0etpo$=^ZE{x0rdGpt>;>P)wpTp)b&$OVS~+icv)Gsmy2EoFcbM}F?8dk0U<+2`k)t&%1MTRv5=BGP!|yLIn#`S7H@a$eSYko*uIm5lPY2a%5AE9@MvKA<1*kL=V4>>vQ++^iypG^jxh0d3QIzeH23^a(dftn9R`)~7y-Da2#)GBIt+X?qc0eZ>$n$9)ac?vK*ij6GJ^Eia#)TizPvn~$cZhH3GWbf4Wli2tubzfDoV!J1;sFwGfrc)reVJbkQ8%vJp+ixT1(-=nLJ-%Leuh0YIzMiVb}COm}tm)aeVC13LDr{fqEg1Z^g9ln7$qH*B~?LD&*tMGZ3c7#zmeBes``u0udau+EV-)XJ@3Z3FVCbY-$N<3SZTi;FEZ7i>&}4G6ZHZW5ANdjLVUq?Lk%}1THS133Lt?Jpf6epz8G6OEWt`3aZJPoT`vk`n$AVNTprrPZ;qp;Gxk$2$y8n^%jiaG`bV`^(H2(eWva5A7w$QgJST`j0#F{@;Z6KEdZbSGN;jyntnD{K(CWiKchBoAIYUa1fB6_5VazJ!ks?2!d)q>=??6FjSPJCGPa_tH}|L(|5&4Oc?X<e+HQ5*6Y+FZ>}kWT95JI8A8j~**FU*f_(lmU3k3S_^>7kJc@r`%@3j7(DEl^EO>Ut*<ol~DZa7cYE9qSf>8b~G?!Mek%mS64&v_!%FU<2@(F;Ii^vDFNj>-4ui><QW095#6z;L6K;d=RPv=~-VKepB7tFB~2Ae?a0ZBQbr@yVEdHF+;sZ*ZOD7o-ZH7_cV66rvfSXt?SNi(Qv8mo!pALz@u24F_5m6?+JrpM>q?gd%p7WNQBcIMf?4FFY|#ibBTR3Vy*$o$U8l{aZglZPy=)|H!N=c07-$hsO6DCgnY>wyY+uK7>xoa}6O0hQcWzk$+6f5srv)y<*Q8NMY}Se}9;{<h1W^r7uw+1XPAgDR82t;D6pxjLX-fQ+KDcLAiI-bWa!nek%3Mka@Z^^CNwIRr0|GP8G5^+j~&LB?PI=cGGXtbF+BHQU7(DK|SFpEwtl^HKR2_vwY1JnJingwrEf#eErOu0)^N;I@^YXr+yT(LJ;s0B4HKJllCVHcR%Xa@(zdJgwCzs&+gSA=q(3EXO!=nr{YF$D1A|&D|4^nP~$2rZNu9K0)$uxPxQnVFPD3VAsJv$G+#Qu42vv)4z7uatn1grHXq5Md?!E{VMc*_RLllh7k^cm*e2SJxcZrA(gPPs+$n%!abbPB_%Hil4NLZYKwx}8450`C_uf=dmj5@K(2I=pC{Ub)_XWU=2na>tkCB*<f5G@W`R5rn(3+0Bh~k>;FI;-SvFv>=@7>Y4QZ1$`Z4uENXI)kY(tl!5E34QqDY72fEj10(pWp#7-9ko!hh5&V81EF=5D|TzUcLi8{o9=F9%}lA0g=UFDz@1~1ErG`(`l~iuW*g9vSUqiKPZsw2bs-yyZ~^A?O3qWJlH<Q<mp9zOb3BV6=XGl9IN2NZ3JhVjj=a3o@#9=DEV|0RMQ9;cw9u9r{^VNF!}I&nJ)Sb&3i2>pX=%+|C_{pe5bvi@%@);5|t|B^L<wlJhdE-8>xvgevD3Jm$x8;iF*0s*C?l16#{Cg#y|0*Y2t;prTn%Xap|t`z@)ji^1rje%@fFQspHk7%BA*#yx?$FWnW>yrM`fOVGt-VG;zF5(Vcl|lDsZ+UlpXJM4K0=Q&Tc}hg6<nhdwu66*7kue^kR4Up9i_Tyxr}sK@H^^gkgMn^DV+PPps`_f6wQvB@5uWa?706AB;LWMMNs5V!|2-Kv4|UhAn&ci0tJna>#y(5Ax&B|GP+E6UgD57wfIP)-8dD+-*`hcKpkk9+MZ&j59-hkg1%xam9s;bcOCNL1;CoD-8x;#2^sJtTHk`rmnrqx>|%(s;z)W3+W11Cxt?WaS0O2RS`eUq@iWK1k`u!{RGSh3XeOo6E+Llr@wkn+HYo?mWm<?^?)`%4a|bU)^Ij_iH8+8<~epE_{P2U1+Va#jKp?eV$#0ok)W6`BOi!)u1(aa2o4@462)hg7z;8bj@ygez`!!!j?JF`UAE1YH2N4y8Ln^{rR5qw7ma&QG>85%rZ3Ix{?~pv2<F1d8a+W#{U{;xcmDpERBrJT({<Cmd;c}@d(+3jbPHgppJT{=>XEnZXr%YIfJhCSd6VLgklJIL#i1Vjdm!ti1O-GwMBsGW908aRXh1>((OjeOe92RP}m$ZF5Sw-Ra5zWF4#FQN&uA(awQ_32?BHbwo!L;6&5wIWXrUk?ZbB;a(Ka!{+puT$f2$uO><j8dq~S=mqs&iUy2C>oO~8e#8YiQqrsk`21+b2<Gzn?1Pjvs`*AzrxQ4r%v49;N*zWmN`D3iWr|EoLOlQ{};)DB!73gWRU14>m!L*_mlivEUzKlM7OcuXWsb6T~{T3l`q60zRw3SQ1;=`qBml`}E910Fe$(qkS=H1rNBB5xmF5=9F)u%c^#0f=Di_c{)a<VdVF}TX6o?XXp3u`wPa3#9LEUdWYT>uZ3A=L=W8J1L#4@j%peI4Sq{(Q+FSz9l9ot)xbAl^MoXeRBFpe&_CZCiwaLvTSmO@+~d*5qJG)!yBgeORkG&QhBgL?F#%(S1xh?!F>i%*yxUbxwE4?ot!xwhxu`L+uaM;+%op(YR92UA+4XOdbyfg}qep5MYgRdKBU~yV$6W#9Yu?R;j1lBU8|F%iqw9Pe}>wq%Q7MeAP3Ry{SjE3!%g%sosoR1PYU}A>w#$O?0n;ce%ukoDTJj9;Uw$h@~dTdns=U!9J`k@GRhr3|&2$0J%<tk9+$80Xb7aM4(C^V9VcaFrA?VmdI)ZyKnA>+9n!#U84&H2LiYGK9;iK&_9ktG$j)*npfEd=(SLmqu_|?NnLMJrU@$X**GX285w-f`x(bG*z0;{Ic=`b|D$Pnh)6B3j^=iA?hE{LIz<HG;1GgdqmG2j<UK4!N@*v>7P#8^^+cR6<5Kjbgm(}@w-qegN{D4^ZMbXcSRrM>bu*9pB9n`zHUDj}6Maqkr3N!%C;10K+N*x$vBu<=y99hadK?c{Hi=A<bTQkd9%9#4J;l>V=$b#+IbgO8Uw<3^WycMh`dDAeDJT6>c?DjVjYy3h;aN+yC=6)xg>uF;4PP;zAwF}JvH;k)KG9MuqwZCy{c+4Lo)RHPVlWO+lmSY}(=aO}!I<Kx@BoO!OULtn0VGca%S0vwMGS`BC99pzFxh4O1R`Q1BB;Qux`Ja;?Azk&yoK5$g+P=GJ?6$ezJdaO^=BK=K+p&zNhrU>^c>{DZ#0I@Hi?RKxaFp}v6$1A)_&0Ev+o4LBce-|>({!TrkV#Wcn~fT2OTOv3N~6JBM`!Ad=yWr*0Q9ku$1urJAtWGiELM9^Dfhzb+_J79Pqy{9(aWH&z1J|mQk2T+V*SN9a@5>FI}YJYL3D~xB&&*2sKRC*a-f#iq5FY7k5z*zhcM0lImBOogY3N5Dc<3sTz#71#t6+nmF4)u?gkF=a<Ia8bzspDgln51{jt&FL~_M8%&a{zxmKIW8|AEWB#-*sx$24nn?q%$=I%wja&zXyr$ZCB$h#awAzuWF^r7hn!5ANbjhjI2q2S#+SHY3PM4Za;~W?(X+q#tD?FzW;k1qzK1rARUQ&hj+<7kdf&GSie@m34m|f#;V9qIY=z@|{Y8G35RP?icdYCY&01-6yAqCyxx_vzwy_19!zXAe1JwbO+;Gk5BIr}Z_EJZKCaganVjax$nLVq7CTRj)CSdZqLk>-rGZIgZ?l^Uiy#uSL8O3uZg?AoLf<2VSoSSTGGI->)qi4XGZ<k1G;cmrD#d&lwc0EjNx@PVEpf^LakKf1C~dhYYLs%O{2Cwq&S!^qE3OiAhZ=w6?(DKbbr_|(G&0T>+=LMsjJzGlzLgvOMB@lfdkjCMekwlCkRO_ez?mL%$ND<>Iab*pg*uw#?Y9Sb2RU){pvZCeQ)D%^CwddDZ>@wj`GbnOK0Z8<sv5jJoGNO2r{dyjD=<mv!IKKz9Ih2^MmA0eVMqrVj$VzXIYNys%#FsOK37TZiNSV_m7ET&{%;ZfsQ_YJ^4cyB&y1j8j>Tndv9${uX>q>96}o@@#t>qBBXeMce|k|cD`IHv&6a&`A?wd<4oXJb{qmm!K;raTl>YI3^Zd|!EWDXhXWfsdqimUxHU%rjQp4O4P7r5lYJ*_7|-jwlS?r2dZ~AiFI^3Y!So`$;*FIFa<4k-nb9J!mP+_SZ2rrhuSM+Ojz6$Co#jP+n((?(XIb5}9K#F3x7|5qR9UH#xb2Onon5AzJlFlp<8#zp63jdPc-$fM$*R=?_C}eSL?qiXfdbw=7JLB-dE+r9`#EknA?wmFl19*ygMvHpl?N)TKZP<HAlfGnmKV^LUyr@~+1(Qx7F(4Oh)DMj&OCC#Y^Fo^wNfuIEiRX4>hk;vGXvr(!mWX|i~t|DOHh#J*&x5gys^FP@spyK}y4dM`qbOfXTJY-n?@hcHU+O#q3~gTI~8)@XGcTvnqK>w(NzwO^)%FXK6!PEAOUJ80UCXaT>9JZ<yoepc9(59lGRs(b&><BfdChCe5Lj{Oq1;RSj{ht;m6d%~Rn)`QTs3@9HXd+FUr;q8(Ff)Kan&reQa$Tk0hz~ZuqoNB-i1}14qir1$KEH)dlKY$6Lnk<Px6UIf5cpGDDfW?6>07HhUnd<ylg}<HJgccJF+cf5NQwtXxGB3}O^0H}r$^)sJK~6%c!9BHcl!=iH8Fb`7O$y}CGuHrumJ9r#!=L(-m3Bc_I&VOGMgqU&Tk_1sp9WyN;-|n}nwUTqj+axg`vI&vgiD8dw~;(BR0T}McXJsR>(Hu9xmk14n94$icOZhpgUo9P3h41N6}_^T6yLpw!|+|A>bpW(@vW@IU{3j5-3Dk%A&nqeHsboan#j?{AIwwT(`A8H?jKr^<cFek<L>2BxCR0rdoS}uN}PCSsvcY?veH652I=@pc6*z2@1KizU6Hy#atf`!;6`q-_W6x*%UKMb=L@<wd47eT7=~W`)X8TM80bw45`B$YKQ8Y@;5EfMuK@Z7@xQS5=(~$l-}3s?hJwS9wN4a;d_{KE)er267U}_X2vAQH?)`-HZmOY_DT8NLM`&lpP%9(E!js39)kerZt5Z4$U-kP1<VAPEPzV3N!oNmKuQc3Nj?2b-?3(XFFmc6xB{Hl)%9W4q*#@pxKPw-c$oh&W#f-lMfKgUU=_r1sm)32+)l>PSzV17%QpRrP*aBRR$1%XVQp_`r41dT`yZC-&u~WkRZI`FkpFsz`P-`7-v$$2Bg*Q1}3SME?6V=042)@OVcpADJ&0`OryTV-p`e}>Ygl}Xbcjf8xWOGdGnJk|;>jimY0g=zpcrt*^n%N;No1s*!x}n+T?V%#FjldQZm4OEj(UhY2_nNUsEh}Jj(le&i@O{aqQ;`*3ougDiHou0Yu9u$M8PaQqlybR->|27`Y-V8f^eujDb8v_P49g`d=~+QototkUQDLCzT3{|>)kII(Zyou_bMnp6GXE~nqSmUbr{z!lI{Or<`JnGltJ{)5Q%$B&c`N8WijDeDtOT^<X~YWvM27hr{z05rxkRb88;Z1X5NceUO8boq`Y<RHh#-8~3T6@PNN5R|^q{uro{)0%WAn6Z#k}}>Zw~rmL@9Pk<ty_8l46zM#vh?|Gl9>x>xL50Hlo4Fv2=n7P^6DLm&<h>_yP?i3cRkr2z%Iw8>Ng%$gH_N^DgySykdRs^wD~G8gXaWkEQWNCTxjaqY^Fy2bz}VJ`r?c#4v#QWAX0@`tP-M=EMlLLBFSD&s@Q#Kg93;^&}tJQ1+?)#bbUB7OtdTu_|>69d_V_N-^cq9ws=856KdJ6uIh4+Y7qdPw)d@;-?M;;ad3IXp5!?*LYl6aV)z9J&|f<p_I{eTamOXp0q<U*tm}IPeyF#N^t(`1m4gatl~3%t?=iCyCHU(A1E$~OrIgvpe-bFx{Uka!9$<M=wdXrq`WkqJ&my&1M$u(5Q|45?_54V{x~@e?AguG5a$A%I50I)X;BP$7^<@p@}<q@ZT`&;2Qx<&>w?aW2Ua~Mc@PmrPT9+MZ#YXPfe+C3Xc%WO&O<Ly!@`^f3dxW*lk#M3!Q$ay9I&qJRu}7T0JjmN)>FxuNH4;k{k`;^Q+1hrF&=$A8gvcf{0g5a=Ncu*x<@r@#ypT&M@pks5zYvVKI43$WrMKGsw)7I>v3B0AEka~$jCzbRL)^cLIo141PwF2S?2s#cLM2k_eiqZya@ln@bO|E@dj-}vb>mhKr=d06c<?6^`aZ&2$mG`ssgdln{Jic0wFxg)2uSOFL}_sXa)v8Q%Jyl*(Z{6?sbFGMW)-aDqy9!wO=bN3p#z(LQ=*x_Y*5MM=xnWQrxBuEvajx(TL0&H(<ffHsc@A@_)h7l3q1V^3B<%p7iesR`iY;)jZIefn~F&m!&?3tly+zOMH*7UVrpKbJIW3taZFUH;3JE+a=McwTH1GP)u6CqG?-*ECfH}@T^vydIx}sZRLiKs&z^u_0oi5xBvqB{PTp}6m_>AD@CV1wxT_e7ubQC+=Akv`oVk_Y3Z@2ot#g7#<G6_G7&Mjai*e^&HgsN!~`P@_q#CKG${q8?u=CAAk!_GEk4>h97WC%#T0_pi6aUYk6PJXswDe+%!w<I?RME*Peu}5O%|M2d3`*Q_bZkU)S`!^OnJCVwl{8t<c`{!9L}{T1VL=X&TbVSjSr}Qlf-`=nQk&^J#M-w#MRj8!6~{lR500P*OJmL2jPkC%@*&uI`?A&OP2JPnqZjSj9iL1RN@mT#kEm8owGB5tWZO0!iirV##UQE->Yd#wkMR%IRzM+>NkaAme^;YU`RO<BMOdcHU_!iKZQ4F6d!70#439up=7Vi9t^{eH!{!rWF=!QON8)_V^Q=a&5T&CQc>k*12aRfk^p=$vv<e^VpC}ZjT?Lj&5Sw%6z&nOdR>i0cEyrc+-kK6Ah!D?LQv}Yd{x66pQL6$(T(JLY^=5Gk$`}PpYWo)%v+ogGaP_7&&U#V6Dbiuxz*F?8Tok~D@uBTm=P4Mj|Pa7C{s8%+hfzLrY<*MRBlx{6<}r>ezg5q=?xR@A6qOdHOp?I0@1nnH0x6XKtEW?V-;zjVFYuv;}d^NZ;{pE;LoS9*0HoK6AEC^jTuh2EqzL*I>?Wr;L#;t%4YupHE#4rI8WkIOii)^JRmy?uCuXGW~H-C5Pd=jW499HanMuw@%x-!IZRAIz?K9RbA3C=(bsZ_OtbBJu=A2>^4$0?Tp%rsc0O{~^bpQ8$IR?FCL%h>r@^a&1%U>P1Bz+`B9T^_GJMOSL#<$VWcC3#%EIWs6M@PgGGh-VMBXCD;4){NjA-%@h8O+VAd2n(R!QfHU@QoP-2e*&I$-$z1;&xaq2Mn-b}`1c%a;?3re9vc&5YUb_Zz7Jfke76fJ`=cn_)hq1%*KsMU^%5CcN??I@qV@U^dgNMobf=gzynqVPQb~8E#aC0WvRedG@*68<fNkIlpe?XGCWakqDAprCV*~nrfVkh*f?m$Ck<gsSN>kY<H0W5irY%d(DivJPpzrm7{uP^qwoM!{36h>1R@2HOL<ag-ulD&J3q|NitdltE&7piDrF7SM3v1@G_0w`5_OSbpKd9JaV<`IEZ<KLN#CrxWh*Tj!gK2>ld0Qg3VK-lqA;@5pIBhaO4={Eq!=n=pY(OUr_v@c$FU@8{)-Gfv@#VD|s`QOB@Ly6wDHq+GEFttZIpCY!22OP={iXm~S-5WD&9o#%O8s`*9q<d{gwzGhn=2Yy{&qj~B><df^)D(h=<92=k}B#wx2<2-#7DkM8keXrIj-rx1rPDD)ss2q!tTz?ZY%#CTl^1Qy`HZavv{I(1^xZq-}SG_eF>fTwWg>bU6D$C+|Nq%yVSN<IL*7fu0dK6J%TyhWpqb6brg?yPkW2))t;^sxlaiTWSV0x*$1o5skuRo7&q0l=Tr@pj+|H0bK-PKIT;8g~tX{F3%8${$0*1Qr47y!!VLrm@1^#iAov<N_|wU&4EEnopJx#sXG&y`KsQst<=w$;7A7TT*^I9-&&c7t7+QCem3eXg;=P>Kg&{b|r$>Do?AT`7=ipffVao-Q(v@bqMd}>mp^0S_`S0Y8vTK)s3DWH$ayt1QG{cJR6jZga-Aq?E%Kr#`iGtM*@<TA0XUiTpswsmub6>FZ>h~_f|J6FGLcYYRH0O1h~rKdB&fl1mUg6Au*E#HWU3WBc{0XC)h&K{7)v=^}XULR%SkcTw34M4$V2sQTCgW0@{*7dWEkx=*{Vt1lHt6yR8o&Ter8$1zjH__`Zq*yHh3<yk^?H>H@YH>v+0mDCo6W=AI6<9~)kD?t<DmTRP1wcZ7>D!O(+VT?r8?+>l|hyv=V^XLqplq2|Ij{qD31u*{$$_Nwjc6)zRq^-_4_e39^7S?MiF!4^^toPGufVL!bk#=S7sa{HfwH~(<C8S-m(&sJ@!ga+QjcKqX5G4O-Nf-SP0Ey=^nair4NluK!6Q;rXRXDdw0%x^1}r|z8>cr+!DJ@OXYeKvI5EUiXcJO~5_gY8=>qKX}0SJ;|QGIn}H&Fw-R<!B<OaoH)wdeq*rS!99E;y<;Ml2{1|g)opBE@hfONiX@xB?b|?>NOK<oUnQLB5)o=YU7YmRRm63+=E>hIoFC>C$5;pJ;x@XACX!{#^h$+^o|_<YxBl?jDvN4!DdDSmlOS~bN}B9#2=qvd_W-oI<jlJ5(n_hKR<lAxZT(-_29v)Wv&N5K6TKdH6vlj=EDJl`CYMJ$)AG~Flda<L}g4Sxg|iFo&wrSGkpA+ZV<p0VX0o;>gxF)pn<jPeg@tGv^EL_x2dRfjiK&d-R5tm%x**j7K!J?rOQ98pV24rTDXQo)_C9pv-VC!N4O0;GiRTwqr)~4&x)^$%0p1POrn&eIb)5eoel#2v9#(X57?Ilj1+SiNL}g~hII*V2@ZL{xH6YgtuEJzekNejkadbUZQrIG#wC<kJT*|_SS<EEfocL$K%lPDwN7vu>*5eSp_4h+aH*!IEsXCVZVT#Y&)|^eRJ9=KnG&SsrVks$ww?c40f5RHzm0Iv-$??_)#&aRBL=@;&rMajndJcKoh=0KV7#EZ0#wqGbWMvZ8Ev16apeGCdMuhTgR5j0r_RmD%I3z+F-*2`<kccS{f5R-H!#O~u3{&e6=2myWLps3>;|u$0aL%r%~HpU?P4+1{!o0+6cvF%XG3?4DLWkyBZuB%FLtw@RX{6W7IdDEdfvto<krx*>1iBWP)u0$P6V}R(lA~aXj-kVl$KXF6i=+EUZL;-@9o+&(Mt|&p#+e#b;bpGxyzf!I*hPcIIJvlio_!d4rWFB7A*Kuhc>8I$$X3c>UbB~AqPj#4)Sg0>qGM}qWj5~EBgG34{gTVA)Fzi1KtGlekLAcj~b16^qLCJh7XFc16~`Jivw+U$Of~TNsNc11bmC{@L_%T>;o<l381nXLIjHAHV(^tuDhSfAn+}*>?`VO#j^ksBv0b<5(iLO=jfUemavRTZNt2+mjnwLUTHr2oBWyPowN=z3~Y%^n5mw7%5YniH^gcUyg+t#%SNUtlWuU_S>LZOJY>7mPVyk1kUh~5{HPF%dL{MQ+X4xsp6oQ#S!*b3MdE#2PAWW1WdLGzv#W#UvD_^Vg=J;edA7j2p~b_3S~-AKPS6~Y{fj;d4p9)h(J(l!0_5%_fV(!#b2E#%MU1iy?Q&wXY9x?hI!QEwp0Z<4NC`u}hw0%Y%sog;Y_{nTOl$C{=cI+}W(E|n^u2iZuYg|cV<QcF3P6c7n6;h6SqvJu*p3tU0mJaAeA?rsy#8B4?2nb<JbmAeNHa|Jsx()?OqW1(yOb#Xm${04TdtrdtCoX<XDr9@(uJL_eV6FdYoAUfHop1v0L%czVlkd+A*X+7fw!<Bt}rjS0TK2jDn2(n^>N3cgKM~SP(UNGvE_Kinp>Qrh!Hi>e>9*TSFD^qRq|a;5+m(2E>K!v+5{ko2tQ(DJX=+KJ>E<y-_(h~CCN{}Ng4x5OHmnQB<p}nG1>cV=VqLPS$luzDF#+R;P_vs;<H9t<C|;&1F;HXq>gLPD?BLtX5f9>w5Fg^KUNVgD?2ax{+%om^PL1k0wA4}^VGzexY#9Ms(&&1>um<=i7hIiO3$a4U6$y(wEv)o(wi-jB*7uv7{qd=6R^XV;p1K|oAORiOIy{9u|Q|KmHeAikDo6x8a>tQItDkaCLYx=>*vf`8;?$v9eQv}fM^KldQ`D3N6rsa`3V2H?7>E@o1}o<bfK)k&guexIMQA~+Xyi3Ksr4({OUqWp^keU#iu#+AinVYjjj}8Sni{PnVAQmY(EE-D@}%D0MWi2Z6e?pWwVt8L~%o39?o`|G6`<63y7$9ZH0s2e-*<Y!!xJ@ScYg!Di2-><>AB_aE0<(W>NTMdH|4!4hsJY!2196U48>J%YcsVrL)+w<Iv8rMSAgJ19Yw|Y8*~%O~LJ{{aU;*iBjXMj(ux@$EAkS+Si789v|w!xPNb3e}HRip`OPdOy5$uwR@S6!Dl?4#~K|ElM?wX*y>tbvd<Z$jA<o>Ntq|mfl*PvPL-hcO+wE=jqhG;xg^@anF`EmVa=>_zXb1?IAf*#AMMl2*0>?kmj@KLmb*ix+N$<2Da^S&h0TNgyEX5rjkK-apqjv9^OKmRxWZ(d;OEQ6lj~ua4r{x)KHy2?e<8j-SE%JAGKF(9$?)EWK{dEg>$yZ(wDk~Z;@E4$K1A)qDAQV;UBxb}f!N-AC5PTbE>Xy$Q%1AjS4cPAE(~+JTJq-t18Oy#Z|>`+R~g|!n+Rm9w9==yit%_U*Aha*L$K6n`Ch^-zvS=aFr#wD>gN`l0i?(C5M@(|jS>yv$w7yyJG2s=!mqneTR_jrCiydqmlKEM{7AOD^Xq`X%J?OiAgkq{j4m}MHpa8M&)mqa0#Im|K!4POJBphdV4H*NE&`~eQa0KRBSl2y!ET~c-5k2*N4040eG~wRA3w{fRX<sWVHmWfd3q82Vqv*Os5;%eyggysK9{g7o2VAk=aE(tRyhC{P*CT3@`&$WV8BcL)M44Zu;mVZB{r(F^HwM)LkKk;qGNFr;LIkHUwbnCh&&mC+Ol$yV;Ex{o^=+lFoyShM<LI|&-LjBs3j`mslV!&V0r8>b0h+z*F7*$^0P)DPusvvACyH|grEuGX!F+1rP7|b*MeSK5&1hC&CLTR39K@SM4aQvFpaWCgydcijc4rt`3=AVVp!=bQi1^Cp{v-&E$n#)Jc22=#S$T+QJn#%K4Mw>Dtd}8bp8bEa<uG{5p#tyhAl?7)pIoqhxXhth-3g!f4||}1qFWJODuzPn9V_vjm3l*rz5v%Wp!<*y{$&IpNJdV8<F(Yt8g3Qc$wPgFI(LWq!h<2;5iC!HZq0pzS)clY}=bHnB0_mn?q{er2&KxkIHU~cmv;Z!dEs!p=b03Kj(o8g%kp)^h0Zwi`_^d{Hc4j>?Igza?E$i;YgzpnMD)l`kyHi$xnW)&?Xa5t6A`8sa$NM<G5bL0`5T&x3%n^c06k8Hb8c5=p|eu&x#_|>lSQ9+5@n#3i9%cyFlWhf-=P)8H=Ft9Aj(b_&kc|%Oe+rz|Jb4y9v@%LD^jExg{@vHE~I}uP78M6U5sow+Ii>ojO)KcUS-lIW>D`-h$zYw=_!#<V0HcvGwtGt&gq+Q?567ERxiSdip?1mB->Z8_|dV$UH$tZ6QMs5weRe)7=M;{p!%JFxnrl9Lm6m_G@iF+t#Km0xXRMGi)&ARhS|alZq5;O@a4`ZEbhJzqFh_^s_I|Kl|;Tet<)2JiVG|Z+Is`f#-3?NE7bAh1E%-;)dBKT+r3yMILFiyvt#2$Z<OoesV6}!E2l}f`={>n=V?zr}5klNyjmOf%Dm@Mp!hwWWFL4+>zM1TQxZ=e{q@JWEfwrlT`JXMOIMcA+E@=@_DU{Ts51dKE-M!#D79}#KBrBpih^zjlNBI)?X@a8+&h?aK!pUq*+MB#|T6Q4&SeksGzTfh^Q<X#-g;LI+*K>(l4NU%0y^-nkowXk7vY7i<7A-k{dC*Z&qGY&KGtHc>DNihEdg#keR@b4CCb7QUpSR{WbayQ`cGHd>u9WgJwLb%B9Mrb#u*m#h3Z=>M+~Y+k_%9?T?6IXA|Wc=OTv&2?ArwsZJ9%V$@8YMOfp3w~4+jTm|C1HBT|rJpNxB(fTJ5WccJ3694JNQJLPubavn~Th_!Nz?f1RkKSSzHu8)&dHP!CKA<9+vVAEB=%Z&3p#*if7j)9rrjh(ZVAGL62H!i;OTxFEhmSb2&p%}3ua3A*r~bqVP;n(iICGvgv`}WZn%B7=R7;ym$a&^ty{%p;U$PXdK)zAYX{7K*!@6ZU1HjzJN2fLS9ra~`mes!LHK{0PQD(CD**}{;S;tx;OhgNjP6lS=d&!V5NpHNj!(%=Uwd6F$BIgF{PT?OZnN(DZfhvLl2RJ5j0@L=F4|(Ft4|Lg+3|}EQ5a@eElWwso2z5XN5qq;mBL@(`p$Nn9q~Oz2yE00gV&s@BS4Qrv0!Q1@ywX?vN@R?!qo7+W!)k45Q)^z!77hDd9;rZAA$CzObgoB)8^1yN(xBu!Amx(IEm#nx12>NRnFbf4eKA6yW)pb;_~w3xGNi>~f-S5t&`e;jtZXPw^KRy(!RzogP;ecu?0%@N1wuF6(AjkzwHJ4C%#Y5{yU>OgOd#1ISaD5C+~DrFwDnK77R7T;FlC7ZnAt{Hih}{Xye4+X4dKYODPFEUp-?u@Vp#%Tgj?i{1k)}Ie+5lJlygN(%J9%6I#GPC<`|W%RLQ$Z)F~n(uoF>ccMAW=om+YAjhamq+;V5io#vIn+(O8?ruRnVY^_rh=^Wd-UDTTeXLvmBtGZZg(Qs^mmewYB;S};XFJ|Cx*C_V*IX{Qr7E!78HAg&<LscPl7F8lo7C1JyeO@s`Beo0!=#ksU|6Knh;c~RookdVRqW~R^mJ4}7J;9#YDC>7^I97dxxh#Q}dNz#jYZI>!EP40B6km80kTmv43q@WG=tHwhYZkc<Nj;?d;^zGj1C-&mme)UZqALlQMf<`Pe9PMc03Nf;E-V>Z+eS=o<CS5Ev-{+)hVuXaVWZNMS<oCquSTb<%&u__P8$D=m<FlR>9j}QoOTUSbB2=!z=xT-CfV5<l~R2Wc!YtvdJ<K`c@=Y>66rmMH6mt`h!0i%oyPic0y~}fs)?lAXGYHsW^-@-6X#>H5=auhCgLRHZD&x|N!Q-w%Ssj@=eFU6h(#VWwd^v(OUb%@HhvD8e{jpn+X3?)1Q>f-FD91^hq5&x))d3YI;5JXlq4i}Re2MZ4pG{(RY7podD5vT0Z85p-m}#A9k#D=@6>7N@bM&P-aZZtLS{PRyXXtMST`;l?f6?+L3jxdBwieM1dpn9{NWEw0lvNA*e2=I+jm4XK~DC`(L4>G5*=BBq7Qnd;l>Tf`DUu%ntzIO*0g*y3)2#=#dHZy12}?x;2jb@)#3C8<+ik9YF{htW>iZas0xlnP8s8)dtHd&6Y$QrFH9LkaaT|GH`-&XxT(|VTM5bbYo{LjjY10MVu^AwIk8D7Z_-Xc+rn5u^RQ&d05sUXFm>N%gCm{<&a9-Q--e~;9nWK>Upb8<I9}sX{e)PjJME&SM21oTM>Si$w4y^OuquhW4TABI9Ikwlp3dkPwf^ujp}~?ZusJM}=>r9|U+-8Xp;qw${33siJ{hjTVSSP^rY(VR3;(};e1jkM&^IE?qKU!lxYMIygBTr#GrWdUNu)<@V>~&fP7??6UZ(3BREAL7xq&xqpREr=T8dkOY?fO<f*hU9RHCR?KH`U-kLJ<@UFjeC?Wv^OP);=YHEZoUEcK89yr~O*<~xkZuMZv~vG_-Gzj<6!+rIGDhP$R-YGnO!RZotakkq`?-xJ_f6rx7lBI_~5WqpsT;JmMeq>PnEb;6e2#%JCrZ#s;^c9kr}jUQ45ipD$7U+XlZ{Iaix#-bzaa_cG!SM6stSC?uNHWs$7^B~XwZp0D~Eo@}l&=fiZlZVymg5QDo6ZiJ-YQRdHi;D#?1unxt^=ZN&{)qy-Y(S06_z}7~7Za*&<pD;u2xMytun(L}g!2nLo>F*_bp%kAS|2~CX$A?QcV3D}F&s>YTqz%Wp%Ag6{GecN{rM@I*b5r)=J<#0&Iu&}MTb`#9}!aG#;M$_%h5^WQ%J}1yVcJF#dd+RSuD33(iM4`F$AJ3rb?B_&A^D=k?x&#XG<^)s$o)6y)b5$jWC$Btb<gZGpCzpSzc5yU$I;;ojiSIW-I;7S=dUGPuG2Rc62xaTg|W2#%M4+{hEm2J8LxsX5Aa<4O^%Kl>)WLL5zgv!xqJV7wYX0((Bv}nJ%kyD*pr=QZFHLrHsKZb`R-1JtyUO4=M~sf0(h(=K%&JoXVSibn^lpZ;%csTg8htQt2a>cQkpR#Z=!jZg~pN*V00Lkz2=py5gVA4a)h$F~o+CqIS5DV(BJ@HCS}RQ01YFZ3;CjiG0;E8X!i#)$W<43ZU6j8f_p=gGCXHMkERzydQM9JTj@K0Ut=fL+F`*V1NM@Uyi_eqE$<0>tPaLF9CLy&`ha_KvRI-6}IL_O95vIOOfvhZyhl!5uhk;Xn4il=1Uj>U_XT_=!Ar*n5yB*I%1vB%(1ojvj_rJ-2=&khd|EG1tqDF7@DkL9(%TwtUbey6mK&NX~o?T0mLV2Z^(H^L^U`5oe5mxyvYOwmXiTG<g{``QE1pf5VJSXCzO}9q40)(k^1p|?p~>N&zqNcBAFNp^XY^Ppak%-UTmtf%dr*p7W<XAN2(HK!McXu^1qzv8Yu4n8KiKV?@U+kl@+Z~uj{^gOcZuT&_k7L03zxvj^O|?WQL#+)x{B^RU(7}ax4}{THun9bT1`=g^c;gqekHf(NrD@OJE@Ii?yFH#`}rLYs9pMnn*3?<&_eqW_{SfzAirJqlh}PgSVMka!nRa+O2#_j74%RE43JQgO~nT6tlq?Oi%*BSAe>!0Ua(GN~iET4_MvP1m~?#UIN8^1DB9N6D$~h?zx_~YFzx_t1f4N_FWC3zs=CMp^ra1#|V1pv7f88fyz-oc#cyZ4z#0$fQs1o5Z=$j$5s}_WRb*ZHU|@(IM#p#@L%XF5aJax6r?p{)>aRM6JAw|-&?sJXCLHoOcoHDy0SPd4C(?+iMBGF=k7@lqX;I*MQrs(TXjK~a}NKyJ4@pEN@9WT*3`wCT#{m0C1645PfrqzDhV`@YK+DD#<jm)TrvHasp71;$lK~Xi~~lw9;lHoCdQD9j#{`-xR-C}C5G$(cGdi`^<8)~$Wgx+Rb&m*%Mox)G)TF?Ab|$rqMG>~I2~f5Y4UN|u-G&UYy>E<xfx1-VjNq1634`^l0Xf?8H%J7x0pG!j21~F_Uo_E>Vv=M&pIUib4B6wK{v5oy$M=A?m~72C{=U)=SC7qjN<pZ&gyY0z`mX==ffvhE&;dn%iHg~0#O2p(o6I|*IKy5+^C_!m4UA^k=ULHAg_aLc>og*Qs^g`$3h#CEc?(L=yFTd1QA#?FdM#?TSOke+n4vhD)2s?2d%oljw~=ktfoIsZe@#QF|5fjP=4IgmOGL;f;y!(1NE3?IC-Je_DK9+dBj$k9y0#13Zsav`~w8qSkG)!AY>|7_i-%*W)0ktmd1G1!~nFTrXJ|Ul7x*_rM4CnB!JhFDB(B5?FRbW4!~)7r21$p_H+_pzc#@2=n$L#wea_}Adu%w6Tm>6@(1)s-P3D9FFP^B0?-sQ1Z8F7mo<f3ikBp+&H}#N@TvP}25h}58&MUGIL!9cQ@dqfr<J{rz`wS&X^?yvGu4bz2rNxksF7Q?wg01tT{-PbcOKLpexGQX6E4pR^Goa<9vMQXm^U9DyE27-ps_!bl=B^d_>WwH(66q2eQhW~k;GMQFsiKL%d@7mY)P#NdrC31&GbA<{uG&k{WdqFh)J*YR`+qyU-p}M<dQ<+rtOLQdS1{)=OC7}i-~WlT(&R=zUNF5TJ#kjCpE~x;G_r4Qn{2q#BMQU<PS%^536R>2hZ#|*vK*}!>$@1G-QxxUeLs}N00d_i31}QP@#7PX&jNkglMI=nM-6J`uY<Y4+ad@`i?{f9N-u+<CWh#jYz7(`D}&ZPOutqv?_EM&j}<+q&$zDRg>QDBc1HJ_l%#t(C`Wk&h1>q6#^2jXtD$k6VTK8<K8JGwX^9UKAr7Hz#3yy6wb)Ff{&(gI%FOFOKQ`mCLb4_k!<qZw<$yYH8n167VASr3^!L{?LT1iF1!&44xr2?9rUBTS@1@b2;+Dq`$W%0oZ?T^GDFLNNrc+y{TGzwc+dYAV&vgyNQ5Nb32Xp*zm|2lRlraO3DD-F=|p;sjSnSW&ig+0=q+c@z(+B-3$KmY?4XYodc>^%YZgxnOQHFng-Os2FXabgx+y)>L#khF`##WI*A&65wVqi?Qvcf3DiB~{&KRW=I<|$LRRdO;z&FV%`NB2WTbLb)W&#57cc@`5SSW>V5_fH(;bLtl`7ab0=Uyd1Tzr?4FM~<EZo3r{W<R=iZzemcZcdvn=d?!wWdx<;4a~d=GwO@|ia1>xtdhr`gnq$f_>M`%D=WHsF>i+C%w$$FUK6xA0l$m1i0l10w|st9M7SbRe>?G`?!Yc1*qZ`WwcW+6Q+X?{E~b2cwLDRvKhG;r*k9CKzW2Fgseu$pW?|}YGDApu--L{^x%s)aWO}=o`yN36nAd(K6PrFEu*~9ge1A5af+E<M+fJuxR2TA@_nZNO>6|QtQKo1&9!jM{GMUCTbDZV~m?@EwL;dqp{ciM(&^woh$hRNBLIAko<g(cO-KvLDL<wl0e5a*M@m#XFD(DF?5Kx5)WxCdJ24Rv49igDM?A<$G=HxVB9KrbWr%~X#YdjSy4CM$f)1IHKVaLZ={acR_Xv(Nhh&<wgn2|ly`^$s{Jj43sn^AT&I(%qcR+dM%1p3BpDfwpzf1fZB3cOl^1etW&)8~za)sbbgEC0=*2%Zl%$6cQ+PNk8IRQWaof;9w_{OOwtd6N)J6!3&=X!fL6vu5kf9Cjb^uqmbD677zv;K4Vn6;~D)S#OMabu{xh$#q#mI7z|n6yIWoArB5YJ>FfBYP)T8rz5^eTSoQVDr4|hcmP}!;OP05m*%;d3CTg$_ah?ZD>8Bo2uhhXlJLbKX))IEsBerVmW;_2o#Tb77z)oT74v)pN$}?w4`_|qYa46Jra~>?-Phh@K}bn>_AThmCan0io26CrkIAiv`VX6+IuZxO3MJDi!jS4u^XE0v3SMItJ^nOeeOj660$e-TQF_s>dZ5W5u(?0n1f<J&OK$1;hC!cupDMTTdsse08h}t5$cV6K>yy9kp4Zw4$u}3t?;y<1S1YgjA<Vdr9;aY)+gZ?>XiF~f=k2z&@jVDdNHv39`YiZja}4vXmaxu4Sl<T7u*5WaTfuU}2GOoW;1f{7snBl>JB-|Y{dlD_OSlSk?FxV1c{1Nbkw6p<1n|ww<R;-cH8{DBn5q;q&}HoY2dv8hc?SdOpvfKy+`8ExlUCW+dJlwqkgW%r;XR*<rgR!4-6<_vE^_vel81q~Bgq5;uO*<v7=i&5WIIC~?U$Fp#n~_gXE$JW9MO828~FBNHG`7^JCnz-5n{_GWf?aesf(RJNcHkMbizCL_HL!L4gY*-a;0lupl#S3sC#JPr@oIrurbA%&p%=fQI;+*LiV=x64pVgQ+dwsh&%i33;V9PcBi6w)m;2)1xUq4si$MAiWQ#E8yx$;>KdjM0Y`r2Wj3LmG#1{{$`v)xhsE88$t~3tRaH;T0Pk!OW9lz-VB>yG^YJ^z)bK#B)K1n7De&de+U&htoCeZ|g{}vYY@!>Gw8^zBf=&%(R^g+g3p?tV-WE~8AYFq-iIV@<l8<pdGQMZ$5lO0a-)2#hlR3gl{(d`7Pi9yO@&VB?fR|&~=?#aN<{2%z@#Pe`l7i6^P$PATmoQnrRj?_(RR*R_7AevZoRTz{EA?I1!F;Qe*fv9$9?m9h4gqPzGZZ)g0l*u6nfx*MV2kV~+?xtf02h`3dmcO=Yf7uy1HU@mLml-}tC^4HWPh7&KZcb@4hKUHbBHh)v_wa-heo;vg_KxmH9@MKZt#%F2qwiv98ckajkt||=io@f9poUdwHexDC8`nK7J0{tB_EP8OS&N$#T5PYYTBwLDcm`>0czbBwmTB30Z>qtPYvn|F}u*shh<ChPvnq_7~CjcWCsN=Rr+pTz?{6^+8%0A_xi+7z;G-v{D)a2Ongw2Rjp@1`~y`yT$&&NT0}tVTX$2)QrP0CTy2C*j*rL+uAv=778u|OPgCPOEHN5~UWpmCvU;*OCCd#*`@~2<P3!HO!dqX8X09v8QxN1*t~$-T*9{}Ov@GaDe;_M1MA!DUrMU&nu*6Zyea9}R^v)oP;H!`nbCyfy(d=vvn}gESNcnoG-+(*<Cg?$^%$C%#=7GK$d25)4N?Xkpb`eq(1SMR0UMPzJQUaoon>^J3=hPq1IaYUdRwiJvqRA@_Mta}eKiobqB)nxNEKVgj*Ih;k7r>DOXqwVFHH@QyfsP_cdgVnl9ESDlxc%jeNlY>VClNIMici%lF<l{sbhZF^J|Rld6NI#er2_vTmf1Z%xnzh=SYcp4t)of2`LvQ_TRuVS9Jm%hutPgqGjR4IyiOU>^`vH$OjKDWQp7VGP#fG9nBub?4ED)-m@D-?@a9Q{ir_4UbdivFlu-g%Dv@d6#__7o>B!O2hvqn}jQiAeurDP`MExtWpRAc{fKPgp2X`=hZqoyLCvna5D#nKyyEew{ZzxS!hnlynzg`rF_s@X==Om|R2cT@0N1Ct~FtkwXVV1zdaL-}|;qg-j^adKvHN2FCYg9LwAs@>Kz8BgZ%Zfkdup%TJyE2ly4Y23E41+x6RS4^ABL)PIr(>NcG|gY<IH_0@HqPH=&}2&O2#-4qqe{}{&yt68W#NBZ=Z<WU{J`KO8l}cTop~&JOe|gnAq!X=bRQ9JaSuT3bisrFdChqcfbF<KbW_=fY!`h((Pd~f+d~b9?0^RRju2}dQR--3OR0qlGRiao>qQyL&ew5sMrO;4meoa-OP26*L_b@R9llG5y*<jxG{qd`JAD2tU)-3iRjNv7Qbxc$T`Z`V*b_H)1Nr8T+A|QT8lHNVTA@D?S3i@4V*i?^Q?4LbG>q|8Lj6)6nzUh{FG=NTPh^5%2mD_)m<^a`Y7*`5BqLif3AZD1y1QlFbporpEj!Pwn$OspGILwiI*%%*ybmBmQ!uWG9uxZFl8AX3F2abxj={wmO;~tdi|L!$QB@6h3bzG82tOfI5#(4B-mN7Ho7oqz;WX7U5rUNza#fHIAEM!y;X-zSA;^G@966k(wuA;uz~hendlvE;mf&aPyE9EHA%mv(<wJD+r1N;w5KK|RB~~Q2U16jfPwOU&y%e{^47fD-TgVa#%iSKZY~Dn!<%8yl{u*wY365cNb0wJGwXd?rek!87GCWRxw^82nhc2Zp`<uAad>{tM&4^`ynJ-M9`?gmF=#hr5s%^ONgm2N91t{@NeatF|V)jlm@;$HFD<r!`aKa~Gfb8Ov4XYL#D@}W-yXa^_b`>si65BBNO%B!OeKW*byES`<N^{HP2m^ezIwh>w!O~x&?CouNBI907n#t6}F75AmK<E3wD0tV2Chd=n7hYo%S8)I+Xuv@bQrfb)N_J-eZ{Hh1U@XZN0QgXmXY`X!J#$Hl6H@yb;|pA{;SeZ-Z|{WMY<Y!?jo3n*EPPMWM(lw@{R4~W(n^Lb7<ITxS`X&ZS6h&7pLNm~0B9wH<O?)cQZeK`G=-?hRZHN1-vcBX6>~U>X9aGX`(_CjZZlDyQIbw6s#lP?BotPUy~9V-zJWXM6+guEe_Z(R1%j8>m)6#GWbL(|cyb;JB<-@PH@+ZY=o?=vNav9-Q-tqNNolw8O$5)ke>uHsJbip!AiJ5-3Xc~wA^?I+DHkB!0a9%)SGG0h+N*sw&7bliAqXI_R%N=2;xt`$Cu6BK&yVjvuK3RIQ2uDi71?-l$4?4mF@QmuUE8&7A=|DkY}rK<-)%zMK4?f{xCZri>4wtog`xs8pJ5OMS+?`M;=Ge|t~}BR@w<G7UV-M#`~t}|)Hu)kUK;+KZzbuU?9QKmXlM%xXQs|Ljzs|sN4VuEl|?-i(is)T7M}3VARmEe{G(KJK8$JS7Re^1Qg%A(o?c31`z^T=RcZ4%m+9!jbYeb_%;+)Z{I*B>4}>(~FP`=)+kMGAuXbpWj;mPGo;E*t&Pp1}tk(ybWVYMNY*GX$)~|SpN2@E~uA?BDfZAYIjm;gRpy)c`cthL4eskSTwXp6XlUH63U8DX$^Fpxd0hUKl7b1HlLx0{2Vrmx1dwXP?iH>BrSOmts?l%4EfoqHaFDu!K>1G89qIL3+;Ip$zb2<woFK4KonYI3$l@ZK~BYL#Q5=e~hoW-TMw2B+Vs!Aytb5wC(73(RI>$3KZs-4x0`+SUPg#IIsU2;^`18uX}(?Glk8}mJ-5UFuV6%7jgZF<&U@;CNk9!wL_PVp6yJ+xSaGd+wWGKp-{Xv6p#-LB%jrFAQf_|#u_b>xG&UE1v?)hkx$o!EE84mTOZHORS0j(D8~@ZhogBWc$PmfOpix^O7tzP=cSJvb9l;WGdr;E>TreNzc&#vN#8V`*|q?=rb2;XodCeR;K49WGu7Gi=Pmcv=&77mN+mUEpDEQ0%bRnJQgW6x4ZE&nDf|jdRhALLE<{1$Nuz>uRITOMAs`Byx+wvbq?wXaa*7b?`kC*YegyL~o-CJ#V4nr#)k2>$izrqF`S-1YbS*{5+s+$-TVF77{!@>ED|Ep1ue^c@%)tJxWOBIFXfr&s<;z8yY@75G)r&8V!h&i{zW>#pQfypbm8>4MwwcrnyTYX#u;}E)Q@?t9s%}xani+XxbW>8df9FT@5fQbm!G3O$;-!T`*^Hc`<16C#X@rJT9qdsVQHLr!rVqCmFuC<UZ)G!QnFbAGNy0;In}3fhreNvQLklS+T5LU3>X!whoxcc5Ko7xab3;NYq}3U-LwNrBd9>!O}%|MU^!K_-MoA^l~nhDwLpE^wdh2Z0l6ptLPY-0m4k&_~@;2fDXkI10vS+MeKD$JHTAKhzS@57*)`My!RJ+#X2=qLEwXIyyc=V`rg8)a#1<WXN8<tgZWyK9PBdRC}_<|@mCZPVQ}e18C+DK>^3M2PLVWbb307<!=>|DFk~%u<JR7M>YO{#3v`InSU@pNVu)CBu<;^QNNs?(_>6K%HAFUopfOW^HC?olr}bj`cH$g`qB?rK{zP!%Cnn+lY%s<83T+*a3jZqU4Cc27%Py}rBMgI_s?{T}Ys<yDd>Y^JB7LDWL>~ZR#~B%5c>`cBDz2z61A#!$qv!ws_iv7}ml%U5vWXn8Qc~1$Cx|abRknGr&$kTq51Po-tA;-^kq@C`zVj=z;^Tbl_Fro+oP^zP0rtaOtN-@0@8K&;o)z`srkXb_(C#1W4f{YS#(`+OA#WYju`Gg)L@d-jJ=V&tFrnIqg?@MwW$YzLe6rxKCtqmGOa;4OrNaR(D{COg+OL;gRGT7yE^ol5kT)Biw_`!139n9zO)6+^$)-F2Q7QSuiz~6CQGPgJz08eMgu<~zl&1w-d^Eg$sEBL0(?0?KwjCWz)f$mu;nT4MJ@8jy{V3MO1<JExLDgewNFiy!!@v1>eh&JL#O5xoiJywxX5BP2bi_wkb@|9o<=7m}&V%wY&^V5Z^p2`Jh?^~8Q;fX#t$I9*DJlZf!kWA_@QuX1U`W{jD9X`{l-FpJO}<QzjsVM|7GAmM*#9ERo(&MfXg9!Wa~Z}mX|9RNXpd&5D+?)u(xtOz_5Ti2Ev?sGG3cn?8h)WyWZIc9WVEEW<X!V|Yz#|o6~n#VjWBbheG*4tU0Si(LnZS$7Zp7qwa|o1TvRTg+y08QuPc^9eS!ThaAV-;_PNAbSsNDAQprRn{o*TAiA%u+?i=@dV5?$jt4Ro^b~Z}8zkqPX^b);-P*v+Hw>f9=Cz-xCc;U5oDTeR=UcqTlCoN%4S56Vu5YM%OSsz$oWTfEEi^5b)*mM{xq^Jo>c?1<3>X)p9Ef-FeCKsHD{^20=j7N|KbcDes$`ZfDK-ySfs+%`~`+)&&7y~lyEVIj6N56#0e^me(2zs@O|EM9aAPaDRS<|CP_}+{WsdX{62OT8JE)sn}b|miW+Ep41+*j)`@hn6e7E+bXFYaeM-I+}o&ffQz6GEITe_I>NcsUN0RRkJeCI|J^{00%cBALZ=Y{aHnYfYI)Q&NRdGkcu+NyQc;uX$ATjB${`QKefF#F`tyL9?>iTPZkCtA*g1(HtaDNQl_+yDj8i;{gk*T>#o6PMPlsMy&WUSW}p48CGcHWR>ODbpioXWZ^N1Glo=tzSD=kXi08<HZI=@(qCmG;oaY<S6B9~0{4d-Tqcd&*x#2m4u2Mc638F176R;s@d)9(YHN8xhO>!N6^w#HXs-N_@XlQnr~huIoqNTTA`uul5^RT-=_tvhiNLDpvgXXA+^X%mPUKzB@@MX-N@u4NlEBoxWnENoL^y8$gw0<sH9l{(4bgrBW$eVM3fV#lrE(%9aaT06b-$p&@4H#j>GNy{2eoTLgcy7t;lK!XliH3hY+nIX<^X!-6dNBvbzwO$a~vDX6>5W}e-Os?E2T^_rIcj<)M<w40!-ckngNpmQO;s!x?v4YP$p!o!={56HZC%%ANs5CTYfufoMM$t(Bu<Zb>_z$x+MInagn<kF@r*+Ave@8dQ4_<Xtm7SiJd25X%>gjM~0|26{Lw&blykw!+Z6H#3B++=T72e8KyHrVoI?ZLy@31DCWbXF6m#Q3X)({%R|Jtl-L%ft?8G~c)ILMCGF{rofCglhk&|t^9VM!1F<G;9zPBrnV-sVR)m5cQZq_SP$O2fkg?&M1O*I^g@c1|-~bBY;aStPqOVEfb)&}h%6FVA)<k=~Q`u|ea+<c@<MRp&T`Ds|j}5uHaZy!OJ5^20)jw#WV#b_pa~LgHi`T(GhQ~iFw=`iwO{h>oDzJh-L4u+f2Zmz>2`HR`I1q3kY>B%hQicc>alWDIKT%xPr-)5=-a6wtD<!=vg?8mWg-o1S7HJga*yG-pq0VEY!%-C`EJhMYsKBET6exmSU=U#eLt;?F3>a9*U;+gkP>_k*!-AOTg$NT|kU7l@gQ*aaETX^TaFK+K4iO<bFfby*JTMeL4-A`G;KBzVxO^DHq%pJFAxfLs`-;j>oRP^)g9!S71p@;E1mJ)GheH4s3=tq01dt$t55OG0fdIh}77PYh(12kB2m#~~Pbb~0HLFvt!Kpd!>mds6JWz#*r2qZwC}ZN(RFp_}O|3<gth|_Wk3?f+7WJpRFeO2UrJII~l&)_&Nh|Bg4A)N&vJ^r<FW=JF`rd1*ZK=}8F~=KgoKX{|C^|cr6ibyDGENDFJKLP0c)u#eSL<r-A{P0IzWGD$e)b4|ZcQ{<o<=-=qDpsdUK$yv{KpX4WGSmCFI^TQ^-R`$`Vx6iD5DuVGTu<sXvYrrqTG8I_9Vj`4xPHuqgJucP|i6K*=Z<M#2FD+H|1!(1?oURLIYpzfms5cz!7vDH6}<V6dqH*&)&z*%_vpAr9@=>DUo8Zl7EHB@aD!NtWOLTeS}CzuLnB02^Fb6F^tDU!CB~aq9RilzP&Q4<T59b+24`q;SXA@He{HHT4i(&KgAML#TTwFFRwQ1<4YnTr**>m$8n&$SxonlcMOrBDQNkO5OFwjzDh_ke=?BG3EQ)fs!|p-{9l8rpWudMpUN}Rn3^e5Q&@2+reu9eil0o-4~`Je#3k|F6kPMv<?LKL!g+WPqDng>f3pd3Ewh<%T<DLC>z%@tRg_zs5r<Q%KIYv>sWv-}Ib?Fq+!Ygfq*9*JW1Nnhb68Yy#4+(qX*Df+)u|;Hx4f8Ay`KZEFK<q5`cTwYnNx`;LgLJcX8hMAjhS(96xQtSim*K4Vj&{a2aTL}YLip!mohvpcimsVdNGTfCnnB3Q&U@t8&4`0q0u8%rc}{~QIw(45u2iEY>LG@b2cr%!sU=Bq_7nKRY%!W&@ogieMr-`M6OLGm7!VfWuRen8Xq>03^RtA+lks(ar2bQsI`wvE{}UoBt+&2Q;CQ!;-Vso5r0L$CrWZrO;%SK98dF|#MW7qxr9WKoN^?3gy${_*0ZwI#=4wQ!}Xr=q{Wv0Ji%(2#f#MPka|4zPO>^^WUh-0^3*<zIz_`$>tr=rCqrXB=S(|NOJ`O#7t^&G47TPw{i#KLwbn;nIf|JI4VC;ErlaT@^*=U3tvZcFViaQgb7`Y3&K%9raYclPzI+1<Qg=~_68*xHI^M&H_Ae5n_+@gLFrJv+35627%c%?WxLHvn(ek*4Mb@miu{Jfakg`jqqH0FZ6OE@{>&Qp6nd65|^wW)_ZSmF1D4saRBy~}h!$UERk<O~iuwG4!J#F!I{_pJ?(NILOCz6<yDr2JK7V-6$<rRD@vyf73USi22bekkaBp6fT$Z6!IRALxop_Ju`Mxpt&l0Sw)6<N_IkswoD)9T~3m`@$PTuLO>C)O%&QPB=lWg0QbMloq9a`Htoty8CUi%#VK8eM7eF!bSwu&<ts`3zg_kS%h-gbk5Ai2M?fm1{Z5jpl~wuW_$RQFS<!nL9F3pGQkhaTwXgPtk+A4?Ee5laXMFw+Kf(qBAqb>mvS-i7FW(;qEb&y((;lOIG@j9jeQdm~V2KY0<Qjnx~jtERE#9%V-xd6n{t*LMFE=W?k4ZBAE)RqTxpJWJua#Y8(-EDuQF_X)8w+F`VjZh;2pCJ-x)4DdV#mcjK~<OKoR4v;Gvb$UK~~`nuFhVrErk;&6lX(t6gctaB8SvQZO@Rj4%Vjjg>KPyo|q0T2=j!{JDg1g%Nr02D;c5{U~%<B%AKQe+Q00}X&70uqtTkOlxj00uUpu@-g7CID0X?8rLXUAcdC3#`zmhWoV(WPMw^u)ykzD$lBa^yFBKxeu+b;9=^sH3C-d;ZB?i`4kb(D0qug`Q#9P1Jo<yo=OZPgu@0@FMIAf_%?vmfvrrzo?+6>L(}8C8DI>r0GZ{i<xx=9W~o|b>xT1yKDJ(&Okq$=@v;RgyTFuv(hLhR0f`-C+SN@o)&=J1i$PaWT25p@*iED9(o>r6KPsT{)q{ClD$!M>j-*64O|VE`C|x+8?y-zaiO^B~bmX@6fri2IUc<o}btn7bvp#93>osn-0V6Rv2s{W#y`)Bo$q6hCHa^(JTRYoVHx+5PgP0Sq95lJ`0_N^W#Ub;cUae$9S=W<pZGL=Yf$*6k^RP~~Kgn=~0!C+#P!A16Wp2V=d2ofNUpZvp++EzkLwY{gHlbo4ey>+;T3{m`ewW33%WXq5qLQ(Yf@<tYtG*L!SUYK_;R2L+vI;4IgN*)Nz|AQqzcj}xM$VKt(o$qI6AAOm*;#51$Qp7<x?twwd?zUGgn={6iPbF7yon%%iRPA+L@O{wb{6m4V9l-IkoAhEUC!vnN=AdMYpcoKJ$fKvgK^FwO`gL^*uTCFcj`E@?nWse<~47F;AMxHgy10;V3_$OePybg2iMu;a$ehawO5AQ80=(RUzV>W<I9$!RUfm?m;{yqRc`Rjepzovh^2MxJN{oDYc(WN?F@{1IkD^rz|$Z-B3gF>p8}ADA(Y>~hi<sVWWUo~Ns>!cGuwRHqskkH6)7rB#y{F?GBiWA)y>e&*OJ>BY%az>x04lxc_;66@%{2Xq9{S33GdX^SmdO-q{PpTmPq@QWPn^{vd}vLo{0b+dQdUTx=vzEIN4*bES(!kA5KLQm%t<zSI&PqFcbRXe@k1Y1qaES8h&PXLZ5Wo(*T4BfCAhA%b5)=6-}4;4ipS_KSLIIvH$?cj;{e8;D5$9ntu3HPVoLTsSjx{5RW%kJPLL|Ox21kE7e?peq^oZU-J7}<0q64QF<CGlq<&Ue7h;PqK#)Z*=AcyIw7Hg%w|&a^ilY)%cTN+G`Hz{&F?&dWYK@0ja+fR;q91^WS^vSUT+TVy{RMc5>_mTTJZKM7m9DFnUZ#;?&MiNE*dnc?+=sazl^s!)^}TyX}>*72_jHJttsG??;qJARehTVGc(L9?!k~STZNk1s?~p8No`H;p(D5S&O54W#mfM+JM3ercYet-DpjIwgDtyW{+|XuB@O}P<9&UEZX4c*pMmZXA#UovCE_tx5O7dr+5eY3SLF-8$DM`=@=Igze15KO`Ve-Q0JiBP4PG%Pkk*glL|t-YO*3J(NL?!VIkQ*({!lDu|Gu$?YduleZ;4*=D*TZ6JN|so$*ANki+bNGY+PbubhF;CDqWmwI)XRyQ#&BBGN{es%O;Q+<@K^lqV{1s%yK_9>e``|rcS`8{Lv1af3o-vZtDP;i+|*+CF`Ee0fM-rt@?0tD#f2Dor+1M-=D{E^e_260lQCJkfeIl3_$`;(ZQGYM;iUHt5Hr0!{3n#ZId&#woI?`x-;Qjk1U;F1t{yI!67kSfqkIRqyChJf049(cP2l69%(xH5@d49u;co79}@Y6^PdT<IGgqwJ`r{_CjrtATkSqGr}4vmA|w|{hu4fSclN({?jy-_oNB0+m3pMO2LIQMX!TD$I9NI086g)fQcXf27D8W3(*oajyXcYoZZjQa9Pz8R>b#2yE-8M>FJh9*SPd-wGt%FKP+>Mh(ttpzKq`|30ftM!$eQr%Y+D<ZeZQL?P{b#~rzDc+res*$fCBb7{$Dr4RY40*0nYy1kN}3Dxi;p|vNJ*Ft(vaaG_|t-Un`gejGJ&QO(Or3WjBg)BeSFMQKc5I%5^A!I^}#@{HsO2^2?9BzX17fS<5{PoHcyV7H<F~&CSx!i*Pu7l`?*!R}MF>tI=E5A9WvY%K{J?fnchp?wsX`u5@+Xt<8=}fccGFqd#G>|3Wj&2J1&2*o0tO4WzVbV8%HvF))43JRZP6HIQxaAlQb(&7{8zG|WJI6bvp;9U$Y~QlAQ>0a01}kG(?bM=#WH{n&QU^H$7gQ{8O7y#rHgMgJLtpZ431GFiQoSIL_CBFVwQ&>!69kw3^OKwF&5>X|3|`<g4F5ATjo7#Trq8{$+3yXLfEumH0{Xfq(zS}o8jxKim?rM1lUVg2IHJN{m~9F~2Dz0;+=47qxnNJ3#?C9}~5<aB{Gc`7nG;5vj?y(u2UZjH1b6uT_hM~#Zr1lZr6nxmL&WgSB)3sFWt@bsu9eZi2Qlobdc;~Y-41!Au9)-YL7%pu%p^XUy{9Amb2Mu2VP<m7T0pJ5)<sdF@{Jw?1D6&A2>9Rj;*Qb=;NQ2_QF(Bx|*o7d5szCc>;%?@#q%eYN|?5>dO6ZZxu4&~wIpTHKH<rq)j25jrk;oQDC9wzXUv^u*WhLBI`8ruLfa~f_D*mf=6>v}X{r9*%mh)`<F2?PdgAyXFfGHDZf@8X~*J|}#}#+Lmp$U(}1pUx~NQQlKP%9{(F0!HXR7Ug6pQwJ&SH?4ekDTe9Kz~UDNKuPl`?bI;uw65)UDl@8|GK#C?&LxblEVpPf9IJ#!hp?$umfDf{Apf$&1(FSMgTPZFe)g~FMK+F;e<WfX&^ai~<`GEme7cXiil_Rf`wP(x1kB5Gs}(cFlg!;@h1S(OIZPh2$M6E+kezTkmM<KiofR4P-c1(c3hyXMy>v5GPejYi=HYrIVpA<wcq2}x48bsM@d{WFA)Un)dK(eke1LgTGJ8O4b{QhR4-n>f%vNzGirl#%MZW|x0|d{@At-e5EBw9m_ZI>DER%xKXdL*LZ18FE=#4>*zZqPWJZ7mkVdot>0Q<_iGK=5ul*~#yU3WN_lj|VL?oQ2cS-gvJ=ENVg;cQ*p;!2}Jj6^eva|{_KF8+T@clAt=ev!q2c@GB%G#UK`yT*XwSTV8zOjn*Wn?MoINM|D@bY^emGwAPqe95d><ztL1){>}02i50U(HzRmw(5Gsmj|Gr!hBEI44g5i02tA9I9`w&1@klgl{`$i&ymVgB2?DH+v^xny4)N)->;nKKj%2ufVqpObA7-K7QO3(a)`4i$Q<o8YC`9QzuXC#ut4H8#}D=_fUV%`fS6-kb7dp9kl*uIfjV|tQmEHunsNxojb_M{sFp{NAg2!26R@0S6gf8MP`H{q-Sz8p*taJF5O%aZ5+a?!qd3DrE4GEk#{enz6Y#nb5cjPmw|gtFHS=18nT-D$%&~g%O|wr%$;F`TNwgOLos|#zPX7JO@9|_A*k;fyQ$+VFo2q=1j|Hn-*a=;3msaXj)<CqNxZDu#cbCGPEe3yy;pTk2C^F2FTbd<;TXb(G`?<HWyUrwN4`gxvRW-Yr6O<<(xP8vAxY>FOrSr#5k@y$MtTa-pNw&rrJtvEBQOkamy4iNFnt}N4KUNk3>f2+4i=tS?Jb^yPZC+%_XJXy&i66Iuf?N4$Skf<TZ-h&@&Ef{jQX07y_uAb#5FUn<5!NmqWgImlLBz!zG&NRF=KKxO>V{IoTP*eKE`0F?qc~VZrC35-&*dqAvsn8l^0FK+`u^-aeikb~R!1KJ!X2H!GB}c?ctXL4c~;}hMNeAdNS#Gkv~?C(VP9AW?R#&)4SBu!YJC{zsdOQ`8OK6=d~?wd+f%bMYJ-{`vuHBqh#Hw7zF>1(1QNaI3mMJ(mN+Kv3CThyfy(khm1+P-|4FP8dcDy>rc<&mszg^<86Xt&Y_yCygWz3rtlpDkF0^4xsaDvYRx@ek_WQHl+1NgzD7?Pl2?C<16!FBe&PrkTmzd!v*J)@7yBki=z;GvT`JnnMmf>CJfl}L^?aFr{-(mFNgljdGp{K5RN9{Fg$aNBG|A290y9K*(i-$)@`yVKqpo$O(?3U*<rlAw1INVMa`o!T>{6zVEyqr&>J{OgR5^aL?VD^*#*r%6E2@VB7TxtWOlFS1Sq+W7+l-6KPJeF9cM0gC?D1C*bwON!>XF8=zrXvbprgb8%X&#Q5?%Cc~?&Uc+iI67s9>u<~4d$G&wtMCvRgq7}AKkcKP#00pE{Mgwt8GhvkBX)2*cDV~3%_|Y^>4u&eJWr>FGg|ZoK9rK!dg~81Hpo=BDsUgjm5J*Ef(?Qi`crHyJ)w9A3O#pm4bOra{I@b^13O58oHdu8qm2v)jg~GMO5V-%68Y}dz5gm)?tTMpNyu+vA{y(uvgn~-`N8@8i61pfaWKQAYCzlu&bQ`7lqyp8la5AU`+?i{R|mU0<qbdfiHM$s>m`mMG&=v@px^e0mv^cJB8O207NCBsSt>W9|8|F)pL>%R2W)zlO3F3#BBE5Pwf6iNCb(p=<Ok)!3~E29%46x`k`{D07hvFkFL}#8N>lD<v<5u_%>}B6XB+!35IDJ)gC{xiz%p#x+jRDrI5V$s^C&)`e<mc;4rJ9sy(!I^9cWQRyY4^$2P^y!J2w9`l5zj({KWGmFz_OXFbX<eI^!qCLZ$u2@zA;YYvugqr=XT`4-q8WEKL1g&iH{Y<>3^DI;)?6PUuBu|p2xu=Z`z{+9T4O@+sz8}^@?2|tB^U=LuKEVx#!i$1FGe>~G-2hvwBFJt?^_um~-0u}PP`XixiQv-7zn+?o!BMu1piw((E?DvIv#|@7B2GoY=bzF!^*D5q{A@+eio%}04IPI3MNnESbc-iV!jT~hOJDW|5A9DSsg%3EvkF;x~!&rt;b_CEW3HVmTJNoT&O+)o?0{jR-5reZI?b0>oE{f1fJb)u)?u*0^OVY6`%AQ(3^(xfhf~m?d_sf)n(N?N)E~|fGpZZ8b1@G50X(}g+_*Y1!-ttF|+-#Ymxs~ppQD_};025Zkg&u^&5gv#INH5dZBy8>BZMTXu85yp)irX3guUw4hKo@5HMx=jeHW2Whf#Kk;K7P&er*f-rie78~lE(s%O2Y%(c`tysYEKymR78#*DrSx|i@8bVC6@?vq&E8Px&Sg>Fu@o^{v-@wHi!;^YN39K@^%UwwjIwb?ayeFTYs!VfTe0Ux*OIkq>|!nAS49An~l+>M!eI&PTAJe_vq^JZT2*iP00ATZ`3dh0Qd1xOks!l#?q|N5zPM8NBT4T#rW_^Ngyo&iYZu+AUiPR%Z-xPYE9z$BQ*Cs;fK2yjLx66XadrEYXv7Cz&wIg)z%1gp@5c>6q#V8$JI;p9Pz5ZsgzNv9N0iK(I|m1w;0UVD8lK$C5!WeKgQw&aD70EfZd!P=JHlJ3MYV6y0?HFfE^U5E-H`;-<VU3A~*ks31H8$zx5!_7613lF~Y)|Y@w=W-n0X@t7oD@Ipo2p>73mA9$IdL_9KEUWjEcw#qya96kJLTS&BdXhl3p$nxqk(YVHF*_>bMrz4H?R0YZ^jB2IDd0AL*;q1g2w{zKa*m|`<3vx!!?4Y92D|7&mFS-yIA`WZN0_Mc#X*!8=xEifIdzhS4jnL<q}B;r>JM}+rG8EdHU5tbT_8210`L-Rl6w5V}u#6dVUo&Mfp>$F0C`$xA6LLt)2ST0fCr+<`lwU9kuAh|P4TpcPs&8_g`QsK>ZY=~&X)a!Lo=P#a}Nlp^y@X&fGJk?6F+nq@GLG&ukV|9Iyj>k_4i?wL4XqnWUdzo!8&F_*)el1@B34s)`ar=sVq%9bSzPLNJjS2FL`=(eD`T2P?w(JphLTV@5?h-R-Y9isob+<Tt_10?$i!Vh0JfHaMY;Dp08DU*FhJmp`(U!1i5~Ii;Js5;T7*h_~qGaSb8Eu@>K;?oKrLkMV&r^_3cttWS#ZxX)$-e*!l?g`R`d?QZg)#`rGbQ9tLW_&QIl`+rRTHOb3Be5^kskx0_Hv(_JV+OE99RIfXs<CeYlj*BViNI4iHQz0!MK3=?Q=AH+OlKQ$N$2J+pq)oq3yOhK<MERiW{Q08i5e|u^{}=$D(`WjlR}Q>kaGOF^S&dP!33^lGv>HDE=(M_h!yri$z~rd2Z(BN@oqaw&LaH<7Ax8()IXz%(b5PlQ@NY9Z(A<joMlAF*@b@;^7!RYN2}J?W|7888|+uNzFagV>u1|k?1(SW%*im{Vx=UGtie+-t-)4eC1SYUxbxiOm}Ka$V2ZrA=KV-h$Pd{KboNc>Jxf4JJHL&Zz(o)V~*Vn{3^`7_J*+<>T6+ad-$m~QTYWmL_2mS3(yH%qvG{o8R7@s`QEisDsEcON+(lzeLFSd0r$pRGTXFwv2f%QxEJR4sIQy;2iR1J+Xt5-jQ#L(6L!~yI?;X%ST93g!rt-kBH|Sg-M1mN@p>N>H7%4|E=xFk)&9(vR<1lHjYQZ-y4)i)W$+N3RRs0_DDohH8Ob1tpy4mF=;m~hn}6n^WkIq!fIh<yFa<aG(EcKw#7CJDRnUOYsy<=c(HTL7hSR?FQ$<I5KBwq%rfMQX9kTd1z}$YgH(nYgZ(fArrBuZ@%pk)n#4D$v*FG6pa+j2-R$FHh7$e=^f3&$)hD1)mG~>|nxUvH}@7-Y7+Y-pOB+Z$$X@1zt*eI3)Z!IHm=<-fBWm`<tXZH|U0HRDmL)US%+R0ot5QgQ>DJ3~skoqsm6@(l!w`B<e$`)$r8k+SveigZ4me1Rv_~MUX;@_Mv?MsT>mC`3iYHmf;r$vvXN%T`l$~+1Xul?MUdR{2m=<k$`!7{co=Jj3+WwhP5^fHQ;nS_(O2(2xWHH9UwocJHf*?%NE=S#oHQ>GLKQ)T}{8z;q_`?2n$nm#;9K;qc>d##*#>KQCBLyv}0O>ua=rn*(<09Dd{fi7Aw>Ahif%Rjmq*uN4XD#IkfhHGvSt(W15ObBr_c0<{DfTnL`mD%f&(6*;|*ytLEe5TyZ2f^``#xL1nw;nz*O4rG7JQ+Gx&!Ayf=6PEwp{0vCWAn>~yUwT__Pjw3dV42vJ{%^ri>`Cs^-UT#whRk_lQ`I)eOyUpp+!b~*pfcU`;$DtsCxt=0qWjD;0k{qeFW2M^zZ(5c$`;5B1=c35?Bv!)C%5224C?2Q*^G7d9pRlWr~^igLh4gvfTKeO^#^;6&73mnWEKPlDx}J%m1~DA?`#}lfSz?0ds)~bkaLtnxsWmjkO8rFc68bnbe9rDv)M*Sw{z!YVLUThK$JhQ#1JaHaNr5BOI4~aW0W>?4mBXrDc`yrh3(IqA{i`eEbQRg$`UA#M^2C6gU7!ylrd%YXEEjhbfk~&mUDpC6d$6Gn;tuL7aFVQxqB=Vl_k}qT31S*pzTIOIpil0~@B|9jx&jCXbKa7`Gx+6SQ(FX8b5~Oi2}M!Bs82jBL}WnK8=BOmLzXj>?me;=>I=s@$=;HNz72UiqNcsnVAMQzJHMQ+0Jpc({;jGSPpFspmY}8uB=+#uT9ns#z@hPi8GKj}lHwEc*B7ofxq6a7|SkoyuwlnbZF8l$F>{ql36C(H%0=%*3;7;*_#!ugTWOcKRHu$frjCb5f!UNkj%3u4K$}9?}jK6J5wq(CCM$l1i)=nOMkCS<HzxF+xgpWMfSG-(G0ylN6-+b4NnzMTCyZ%T&`X8kT8MM253>yG!gf4{>%1OZn01&}%JSDy?P0oG=C)Zfc^61Pu>0hbaq7?pR7jYSh)Jm{B9`h+Z=!pO$J>XJsRy2&qXbD(iG#xG@t#3RP}LO-nK8ki;zKUh!cc>NU+p?mAaKHBOY$vDOHgqNsHW7P=WGQnzf2=Sd?>-=xS@o1xjgO5~0(gvvz?nbIyMPRVpcL2vq1u;kXW`WVPm%+k>Wg4L*^61_fxa{>ZUhDfCtr6&i{m`uuI7=#Eh1S*5bh=>FdNFX92NkKu94j|CU+pr!PgU984u&Sx-Uo5J_utiWr-3J@vR4;X+XeM!LIJMta3JNH+rF334t<1!2H0`dqoss8vhPOrj6+m^>AazCPFa;7%anNvzUj#b^Synl)U)P(OrqO^4T%|vE{r{buF)u>su;6oA{*pgcw;Jx!1dQn=>uEMCpB0T%$W<USKkPQ{Hnr+Di>TF4TdjvOe0o_(s^g$D44g&F?*Du=*y}s>MGJtO-&tgmn(7<eH~CaUEuaKOq)=-}hp@vW(fT1>+kj~deNSy5>z5YV%uln2n#u1HKdzi$w3u|kZ7FT@^uKA|Q8tM@ZPEl?Qi!?nI_m)x4{y3d+gGC)&53GSO@cXyx{>J6hMk9*EsJl$92xl{mt{N2_Zf$seLE0s$b(nB#T<p@tS=~l^3S*#b0X&;i<JV@2M<>~C}z=>Hln-$P{s7lZw+P|uzQccSCl793~O9MxH|x)&0;P?{WC)VnLF*2lJhb6A@=UB+jRJ1m%oEk&(M>Mp9cf3$N~LuR9paP^I#{fpR9yGm-;_uBG|}d`8f#vjWX=6Fl=LNE`yB5!St6mUQDbmlzbwWg1fC!UWzfOk%-CMcrHR2_3E!@2HoNIlYt&Iw~`q?g2s00U0#*Zfw|jLm<Q@v(m(ZdPQaIR$BAu)z8#uLZ{s6?yBve9pce7w;9AX3*H|-~3*MQ9Hpt7thMW$tmC2HBb)kS0%>E)moXq1T5y~_7g2kHAT7|g_Y?!?y!h7|u8v_KKX|EVo{JLcli9|T63f`~p%vOD({aUpz0XQPGZ1bn<B-0vn8FD5W@FE=Il_PN(3?=d0?B)7@g%UuT12&W=mn)~g0qSQU46F=kw3_h`P?#{aAcd0vSWsdI_P@oi_i)AxBmFX{r&k0C^bK%GCc#ZZ&cL(PM8+nyXe8kl0gQ+D*MRT2esF*LAOcppoeyW(#wr`Ak$gK*4R}V=@9qV+PJN%rD8$+jTegeqIy9EAekZ7y3o+TrY;;>+xvC)Fv~Uw2eZ(Qyk$3?fj)XzHM*ucC4=#R8ioQk9!oK6hG!>au4*7blBW!w|Gh3v0@V-yI;8edNuZG;Rg#ghjo|PAXW#FoX*WxRe(ujLNxsN!tI$G>bG7G<UkQL5al#vX&rYj1GYJ#3)3N4jtSz|IygM<wsXEAx}0BYRCKt2TMd@$&I^O}iHgIpl@M#yhi8J79y(oj|uW#cO#ODjm`XO_H~A8glRJtE2KH&F~NruR<O48w2mv~_X0v5=-+#dQZk=kZMr@WjdIX7p0do<g)3&4W1!FL8e?yTq74c1Zz*a9V<TkwEUS5r6CgIuAbbM&d;yd8tg~ChE#Z--L+i9xB71Xip4JM3b%cuAt>0->^ROD4QPzSW{U5P-AVBaqws*>yO1r`eM&5@K^){vrH)fRg=~`&3Q09B=Bl7r8dz!IO|~dy)9vbCd<r=wL*8M#+<{cM>(tnlEzpY3+ehO*0*}Ks6YfS(%h|+ku)7xe_L);Wt1j$G7(A!T(bw0J53kW>h4=^?1TlZvdQA=g@a?b>2RTJ^pdqa!-Nlajj`mv%LGx(r*>Mvv!idm@`Z8uX+Z)~CujL)Sqti^I+pRwK{CIkf2JKVuOk3``%OD@DrqVh8deb<SHU*f7$DTmAQa7m7>CQ5=9IKesfr8PxfwClr+rAQPCM*%=<TMd1cXBXrd?Sj@UrOGuVDv<q3BncoTQ`&#Rz=1Gd3m3iV#RnJm|^5GmIuQ1VR8*08{|G>^z^u#|__muU+-ckLuk1mi@7-zIEx{jP6}$V^8N)|0z0*<L~bNT;x>Lubg`RUzcB%j}=o>pErNn&Hc__1`p8<6fy*gB%4^CQ8Nf)Ws-^IQ}Gn<i^)}oX_(jCOez)sZMh$)sK9O;q9!w0fyU;6U~-U23N8{ZnrkaDY*Pnq5e`RMP3Q7)j;X1R{>uIK0~hv>j)<?gtC$zYn@;mn-PLJc1Pu%g1F|$u1!@_u+5ze>0ha-)s}zu+G@?tykr72m1OQkeluCmU$&QR8lB8Ka8;kem4YwV|q{Kpr`n|L3XB*0t6vc_K2+Jm}3CoH+uI2$v6EsO44hyPGrU=A>6gBCgU9OEqMP+5Mb=r1R)<P_DzUPbTiM6`y$M5~rVb?=Ueu>ThjojUc{C>GTg4L)(&Cnz%Dx?Df8H6EGk|QyUgAmf}9&(s82~!}%GKvw0h#?~)B7ukmA`&D?l0pYr)ZpKZ?4Bl`CW}uZ={kWTC7+_g8hshN$Gxy@x{&VZm9j8M^jI?)?NgK#YLHJ!(ZDm(NnYbKRoTrS$g?MT)_cq=Sxd>P_n9R0UzIQ**8CQxw@L+3XE#=w2X^n;=o&m832koi+e`SH$0p6&SkT6*yHRXIILt>zdPN`8#*kxc44z|VRbgd63_#~@Gn5XL`ChQ62)4!<=hv433C{Sm?9>9RA!gclWIv=%`YWbUbWZemS2m>~&>5mga)}wu6Hz=IJVR@JXXf#GO)g+2mp=R$@mBa5@1wE?*c*_g<|8p8IP8=MFKEWS!vx9KbnC@+BCE8~d+MGa4Lct#&V+tR&93YeVM&0%KwdaPd(JBY<%LS{&H9|Gugfy%Ix_Sif1OMk=iDe%x)IN1XNfwhHx%{>M|O}#XfYriRik-o8WI5`@VUQ#2FP_`Kf_po(AT%a)yb%Q?n)I)3N#n!ZdRNPPyyA(=R(p((OIsHZ@jhiSR)uP77*gNM&$LS>E=LBXbSZ;sEBX@CAareObwPPrsuNooLhOAwqm<UUFX3UEiq9q|N5m6Fw^3olqfVptAGX0-G>_xu$Mx!Ba!L{jn7x@T(DfJ@PlrGw8{AuM{O`JlXM(J5kvGe{Dbs5i1@MTMxB<8ijo)@o!wGNmJ6oHeN9t?CYedZUM0m(&Zc^YleoiKFAq0y$XGA%`2XR<L#ZY@=F`4{;Z%}KDUFZ&I2fBggh*I7D+F5%6J$MNu)0JOOAb^?q1SpfV+u;ol3Gq4rtnNo8m8`fu<^56K}bR-uVBk~{B}D*?zwXjcx?$F#5TSbWj32@J4|-5GP<_g#HES7c?G+9Vkm(Ku3@Fon;Ver4e3rafQ_AOia+Xp7!b1{bMrRs0rcv20q)$J+<wRI;oANBl$r^v3d)BGKENJ>{r>r(Bq^~jfvp?Dr4=oC^mSoBClT39w+q-#ib?FT7%hIpJo->IZ6Bu1lC@UWkjb)FLO{WrFL38SF;pQhBWAj|NJrJ+8L!7H8r-2o>;e-&{ZnQ*iqIfqp>yZPPybUo9#oSSGn?E=_CJk<Vua22^ifi*LD;tjEyX+H69rLM;Lmm0%k9sqVU-JG0x2W9JD^|`W!U4<28;4?DeKe$n;?x@<8psAiGDODdJAb_%mymFAPr_jw>hIj3{JkekV<`Mx~fFZHw*dMy9`DLxL?zTe4>~?VwDm{+dI%AD{87r)1Ta`LqytdTcw>f|F=G(-GzsT>Mp=uVe_Y}8F?dqB#_{obNSN^*X{@HN~lDzFSF)K6wzuw(ab89oC{FaW{T#prDf*!T-XBh*q%#8?Nvu0dd)nOq3N&D07!1U>4=er$RVz;0!_;l#4B8b`$>NY@pr8+wSU_<A3BQ{@6{lcm4SYluA5s9n4b$lApV-)%noU@YKK~dJ#dcE!h0*wxWNWJEM$~}E`p3&p8KkjjHl2M_vP#WUrkLNGE&d+S0EWVJP$Yj-9clmVfEh+f)5HdzLTbhRyF}%+zMSofT%QN3Yz$~6zQswEb~Ko;0^p@&1EoVHt|Zsmr&oBn3XVc#`F`P31ge`KN&pp(A0E;?J;NAczcchph2iz`!|k<iUlj16B*k8(t-!&JU#0nrCifd)87}j$wkT?6`(5?b&s4L8lW>@&1TC)-t_=>e$enwrFTK_L$ETjg~m+onyM1b8xAr^?k2BJQ^oqD{s4LojVdtWdjSb`YGW;Z9dL%%nxmgipQoG8jVE~KLUnK0JlW##wbG;oU{e#}MwonB`}B0+E(g!@61UixBq}1m5Uf;5j)=fK;3P1~m~|4**(7yAY|%S)B_8JzQiLj54XVz#9da8}S&6Ur#o`ZtFrgNaP)!YOG0LH@z%*!|wCNTgTRVccx56JaV3Yvt+p>V+5@-~IVzH21@thaZous(77tP-^OtI0xjvwUFKk-H=xQry0g-ogL|C4gUioIKjGvl{62g4Gmft3XakqJUs#yPKWk=%IIKJWh(fob!ScmS#cROewanp~@Xxsnv;jGza!UNmnXpa=*B30V3MrJuD*eRndkA~yUsp4|C?`%~sZ#J!8<22neI!CUn@OQ2XF#DQLlpasA?FkAkwJ92wyof;ber!7>;jDsVkW9UjyPgsF~coF1Z{}Y1cq&2Ind0II>gK_UEu{(mr>XFaG*SP+F38V{dwW@!wt>FqIA`K+`3e(bi4rTNwn-#^*F@>*rL?znF)PrbtMEPvi06{j*XRbCiBanxr_&0F^T!R1x?TjeU(CPu=z?DESy1MrzrSR3eSGJA2v~vZdTp>(A92;-7%u)}7UIvtg0Ehs30A1H<2kiizBwA{F*vanmq$Z<K7Mw;t&f`LyCdSOiWuNES_jz83le7oJzU%TlYR~5$&pjayl10#lf}zQUG>-4nOi|-}>%HN@)*pslm!52>jOcfw(`N4|I>+5}jnW_y`i=nX$cA~;r?wVNFcqj3C@4H4!paranoVZ}3Xp)C*J1*;N|93P52JyC0F3+~eDvet-oZKymq+a4ARq-d3GJ6(e({N<r?%3}GFhO;FiKw<tDRe^e|DiR7dTxkm-qNdSSUEn&!ZEF_g^NH;3&G=fIu1z4GlucmYL1O$ugR0BFku$Xrs}-&N-I{@(Ha$`BN4X?m-==xRwPjS!hHDNw*!KL(~N}JFPp~n^KR3=*sHDVQs&mHHmdVzLO3I)lQ|<{$`1O!ZhL@je)VZ<fzjrbn~pWs$^%YS*b;_wQN=YAOHAPY~||jTL}gNj;X|HU*J+o^UwPY(QkeTF&5WcWv0^9)UB=Fv0o}lR#ukcp9h(~q`1@5X2w;n9$NJHJS|%3Te(*HFG*W~S}A%|xJrSo(&I!kH_KS3ReyT^iNC6*OT9O3y>$1A-61)VeJtYw;s^XyCw6cww^p709ZRUn_PNZ6Aep2sOKuX6IQvyuIaMofj`LPGVpu$_02r|Kl%e-DU$VMGV*2@fFs=Uk_ukTs0fno$6Dxy8l7brPLqQUXXc7>EIu1p6&LHE6$Owsuh=?RflHmZfC35cx(q&yQvQ*03A>d^;(N?e)e0@1oNVZJ$h<7$a+CWObh_RYOncp*R{j&K%7iXYZV(amNAcO$-<?Z2x^F^RSGF8b0>53>*IY+u8B63i}hfTX#uf+J90^mW=gxe%SgUQhq4ZUvapu*xEtU^$0rdpI3;l$8c*Kh*|QOUj+=h7O70J5*<FsSywvMoVna6e-r%Gtk*M1|RaqGS@uW1o)^IWqL`<<T8h4L(34976Q_LL#5W$qaZ;!Ojf&7{_+*o`9^-(oV2HPjL@;!Gph%y7m&g>Go88rxHkH&}L((H_JhF-$uW?g+^ObayqFX_82-Nlr?n>L!&N_xhs<~cp%pkX2-M%$j_3^BUKHRsl@Ds578iKNA$+?oV|jJaRrmaG`3OBU~@<#s!YslOqMvA>KJ2tX7c@rI8r1jKCEWNDIjrlQZR<XFe8E32eUcfHxLmrMJ{0Wf@EZuoCjZm)w(#C1Xz^QjaOBoaQX7Tn9e8;!NWY@RSG9&1;XCFI_eG)v*6_j>O>Le=g<<)96>l}vY_Iz{Yvaq%GZM>N6Wp@)B9B{5b%L14lMbDt_FivQTkXC-DR8eOJD8RsChLNfk+U$+6U4v*w-a9DDU#Vw6V9F(QE4f<{AxAjZ5>cE{cw`1V)B-I5EE&WdXj5g^?g`Mu}d1U-U^b`Hu`oWf>eq7!6t(AOf$au%3wRiW&P44&xV_Q#u&3;wBI2`x2X6xvI?<tZ8Gf2uoxS9xTE$v~)=+x};DKK;);Eow&Wb2b*{d^dUwLZMO<b9I7&=KWzFAaWb8MQ4$U3*-vHI$;}hzKmZ{Eu_e+(iLxZ3p@~qWgaS=TaI-Mm*e((g+-H>zAGarW2OG31*l|PJ06OECPO1s?TLgXK-B8ke<MsS5J2jF?T1e>t8#c$6WkMLeTkr+0)$Ri9DnSNMcF@G1mY(U+nF^&NT=4XrR_OtV*y5g(V=TFa%9zb7BqV|7C){q2X84r}z35bgLq`<Hn&7iQXdhQm2R;q-;+;OA@AnhXeq#?BUp%5Z59uQWgJpe-=0)5DL#!QXq4gK-cyFJ6cAB3gZJH5`PF;m7sL<nR_>iYQ<x+;$6|<FQ3vm?O0NnR(h-l;a_AQ~bpdNz_LpH+^Z454;Mf8TBlS4$dH7<7edQP3&(+dPtoe!9l{S`Kd=-@4km(H5$0YZn>ez`kD5}0pb=KO5rGhw3WIQKx1GyVUqVM%o0h!w?8V$si^pd~bap7x(X8{Qv+>oE^7Xi3IBSqxcx(a5{WgFOS9E}l=*9X1MBWx|64&h?DXEH#KlpgrVc?i#Xf3>9%pJEQDhH?SRI`l#V9L}L%B;YuSlE^<<X=7^q}!tYHxgMm;ZaUz2nyJ?(RyEJrcqX%0ZYse=!4vW@|pe&60?@4J1Hx5gbW!J<ug9%a6NIhye{ED8TydN|L3i=L*mvwN+3#&E#Z%)>N?|(&60?`<7#W=)yq1q0gpl5Rz;%2fL0e@o_zXh%7W{B%9XV)~Z&m3G_D6O-L8KX4<lC9Vx#;~yl)Q=Sb4|X8>+zKSfl1F!Rqh{=8ZC2EvhS<GP`dJU|XsYIr8Gi0FNQh$>krw;{QViC<-Xx=e)C#yXG)zXFJ2zhg2YS(9rRHtft#<YR!6ctcY?-w>TkuK-vLr`PP#n&=6)N=$4H806{dS85R+Qi#6t(mVqs(^Iy`pZN;&${|t?n@LEQ(JLv-N`}Sg6>@a238{wF%J(B`eRu;|zYpS#ts|TYTV7cv$MBd9lm~_d}&NPqZxsA<(g<br;A}-MnhXE<r)U8LcSOr(}X0qf%aB2aN<yVn>W+P7YE|N;jtUt2He~7_%awuA<^(U}nC5+U!qU&D_Hx$W7*as!UAneo@2pUB%y2Ac|s2H+i&`qbwFms8X)S=f;0{i3XE!kk+Rb&Go6lhbvJ8ul%5Lki0TkQ%=nCD5tl{vVC%BvN1_P%Df>S6=s1m0EbTeE^F2qrg|g{HvrB3G|SR#hK?rQW)ARBE^m`jC2fox9eA>(L)&^LX?E~~BFIYNAOA^z#Ju<;z=^nei__-EPfrpIyd<NS<PGXHm9S0`N}?na<B_gFO9u7Zkpr<H*}97;^n=lENEbHcOcAMrN*-!c;I-#$Jl%}8;l`xvj4`cQZTdzXCvNE?Z{}X6mks7p&{*`WQ3Dkdh*KW*ODLHllMA(0h)m_}YsnYp>OZ5_KW=8cI)4fi+`PzG^DzkS&D^M<(@TP}bWDf;fV6W7A#OjDT?!eXWCKfeH9{k!VaGw8vEal8KMcb7iQ4HvX2a=(n;lR<vMy-YY^0kzQ}G8p*ZmWN;O+i(F@zWwdPgP<kB)z0y3*NN{NwAxqm~7)K3@!<Pb)q%X_~_Wq1!(=gw_~er|oUO3+r{Dbbon0W&PK00`cz5g-5j-M%oGU1hXOMwQ4pfuSk8BHnyM3maw0w6Q#2twH-zv<=dT(Lk3ni%8y_UY538f6Hs_#z+DMhr<+RMjvodyxnnJdC%cjo5k7WAAmx}lI9B7T`zq8kRQ?6r-7F`))w)<onu?Y?PNsuxHo!a#nJ^+XZEq8QmR{<3r$VViw6IJH%|0D5^ZHV^pQZX9$#AfBp4(zBX%GC40L69~GPp@ID;l~9=<-Z^#HmM*)RME2GfVY`qX5(OT${yCb?wEgJG~>$T}}2U-0&MY80E@*){6y;v#*8DRwN@IT+Uv~2FRHGJ{?{L@WKj!*y<uW4G6`ZHOeb(5KC^aHvbpT_{;DSUg~FaRixzaRloV1Hs=+GHE!nJN*^vcAp8=3I2b=fCon$A4CUgKNgLGGarMw{Fo+A2<pKolX#f`j=8`Q*3Y-fMjK4ZmafCQU-w(s-ZguN``RGA>P!+)?K=Dqo1Vt{ig78l7E&8B%gcICF!}b_2K80q5w1UvSb|EyD-)Rzw4nejUroD;>S(*mwXL|8e7-Df4k(8qnl%ItV#Zy^cXW&~OW`dAR8LKB|cc-;iM-2V9N9TLYj;>MKtE$r#0g_q8sO6r)V&Q-&9r7yaf%IXv=`U12@NLty1H4@zWvC@Iu4g=e*OWGXV?nok^P`arXdrASJcA4l;Y^xo{w~Rq$NQsz=E=$&+ot~-X`aF^b#vP}j1H2g?IIY?2-+u^6q1RjLE#&1vq^nH*`HMKy**#8tyPzv={zmARup)0&iiQR)ggOHHLQ$5emxr+-D`{hNcV*tx_l|CXuT1bof+Rvb&M{!`Ta>~XM2`<2qA^A&I&s(1XKkichyNNgTar2R;lK>n0FqQDo%hi&|#wNdk?Yt#N^hnI=q=5@j?KP6j1|&lmZaEFm2y5tn!hfrDcK-5iZ+>Is#Bt0W!SybK%~3)kxOys;16C)e@!zyL_&Zm^LqB2bUI4y{Zv+7&e%@qYDqoiKziQnPzWO_+e>UB<>S*-P1%OkX!;4RqR1>E*Cq=5UqSATb+7UZ4VV%rhL{RJO9J6uezGFn2%jPGz@)j^SeR^i!0xclwFEtv0&=gNQ2z(lVR)ykkrF1%6n(kQ%7GuV&3e`XPghZ1AN_RR$@k0+3Jb{R_Hq0C|rSR+2qZbXxLQOFMz^}RUGH;t7M}5lryyL$QfArEWIFE>Q_wajlY`w!NEJ7YQ-8`>;N^JndAv2FN7zp+{ml<Libs>&99LYb!C)~I+k6^(~HwcI>Uufsy1#MsbrSm33hYOjcm|7`7Ax3UC&Y$Ee5GGWq0FipMl40au@(Iz8Z69CmGB87LJVcp$pOn?v4Iwdxlf9Y*_T(Ez!@*JbK6yFtDBjjqfy5qdr&!j*OMT?)61-9Dwp&oM9V)+7AHX_g_(w3C#6oTMS6P9jj48a`3fgPYw?){Aj;NfX<zb=67hz?T!eIm2EhTKpesd-U|<gNZlj#f5hx{n0_)_kCJXg?}5H)kBHnReo~I$NICKYoXW|^^sCI-%AxQo7bXJkq>Ma*UCzc)y@zv|(o`Ryyq!J3!0G+Z;Vjwahu}(`Lt4D$#0cFxoUjw5X?ko)u7sK43IhU1)1<%>EtJM{<f^4){0LeogBYdrI+B)s?NLpYv>~(vBAV>Ec}uW9u0YTHreTI>hqEYBrhQ>ZA!IwQ9x8*D3!@On&@^#zs8Uq-0JM%>?l+)1`c=r~Sds#;yBVq>N*A~S_{D<EX>*5&L+@-<fu3k!L7q95zl46Y2dR7hVop-ZDHEJ1oxzh8rJcqH6-t06O?<L7?MqHkw-B~=poP0t2g!%1ZIvM6`xjJ<%sG<FWp`xFC>if&6&g_;4=43Giqtoz*_zn$J}PCBZbWZw^M<U8>r5EhW}1UCnd_#FICb5_P|!W(uSTN<ByN+X;($lqOJ_gyPZgf*27Sqo`R(1_8OvW@e(u>f`r7u&c?Yju?1zg-(pm;V@>{&hKT00hWdU_4U%_H|(QfB7D^~*~?HM<-Zm0p_y+M#Q2W%;8qZShJYKVXU8hh-x(1&#ebY<i&$Mpz5xbV1*a$G$COS`3NvyQ(SMs7#erL8S0%E#d3*Ayaz*{bYkj;r+X>9iEqVJy-Oam!vUf=%Jo!$hoaI*l*(HZ9F*^wzcE|6JsY3JBq#@#^g^N|-=cSj6WgV(<`96rEUJmGrB3%hlputqo=UNR_4Pqh6cUL^Pee%LdH+0cyr{Auq6sklN#BATf{F|Ktn!@ACsB^v7uS(YBa_<wluFnHfcDshhB;BR}XrIQs|Z0y6^O0p<ayp%KA@CFr0BzNZotNCsL6f);{_2ZEW0Kw%ui^`4RU6v*NodGFzvAZG(97ToA$*}(XnW$dyjLoL%ZRSB#5Zm;fKSF-EWY*=7Wsp|NdFK_NUy`XaL-<C(z_99tuScip%Wng`Vg$0eh>vk<$gEz2-iiM_-5ozvQna>4@id9#6E3->y_v;S*&EM!W9CP~mcCK!Nx_{Te)~3y+1#MN`Y+fkM8_WGnP34%b37Lu%H<fpJWxX<w*K@&xgF|+1I(N?vyW9GZj?;lT$_A&xL5Wfc9}@u{v!yy$O1cvU*6y|+9~<xE;sQ5N00<w9V)&kka?IskxT#QQj;~}>LQ<#m`A|qWI7SdW%pgy1aUX;YjX&a*3L=8aGI?;|(m?=15e^=Rg9rzbOJ!HOVyg)YPi2zOj;VrAhq}&Uupn%@pkWtx0(O~*RK!x+=gZ+&s-iwm;_KSy<*k!j`Z|}=wCgEIfOsBMv01Py0jdUx04epX<x>z6@*Wiu5`{bv1?7N+Ci9q03j@kbCUmICK<`mBFd!D`O_*B+I9L`Co1jO+y%f^oSs+G|fB@k_s$5K!hZop@iM)p*kytuGsENV4SdYXb!2`hrBIN)AmH-bGpqP*-9g+bUnC(7_WCTYTdmxY@d;1W95f;Uu0RtkK!igk-evmBm9I(BVM8Qn`Sy>%N)-4uvA|lW794G~$83+arAQ*)FQeBdQsMR=8tS$zT2L`B~?KKy_1=_7bNY|Eowv_`^xFhCaP+T)+xwa+K)lz-inznU8%s@z_$wDGmz;N`>gn(GI<zlu>c{6ffHS^yxxx{!nnLW!UC+8-rhKE(F@T!Y*=`P7J3m@Co>rzjLP^sDOZkHQ3HkZ-uSRHSsI+olT8>eD0GVfN@rt7{XW4hd&+bW&=d~Yth{W@oJU2V3F^{%(cwYrthn$F#(wFhqY&v))tb5q+_b6uX@iHhmKjxk-C3)hqpWxv#E)yZU5z7uXQd&eGiUkp8ohY%&iL4_`N%T*&2iY!nRL-nYXG9didPbEaWXKU@;?RLxHu&`Fbs&e+evTkkbj#ry%iJ!aHE%&Y2x%>RN@0eLPOZC34@xBMm?SFK4`nHw3us>hhKDu+-GbS9sSOPL$Zkw-t<*V9n|BuZvhU{^P$7$_Ioi3#fm+5ymrmX(0DWDo#m8O8PZ`sy1+5Hzj)IbQcs!oIRQLurG=)afb{-Z)MJ1nUD<}{fd+h&#DHrYjtilc)ZoQw=;;IYi{x{ssZZ7N-6*jD<)Hp=aygUObcvOdPS=<r(Im#mtvHZ{KlDRp&gTO%?_<LsbgO#vfPt}V<=RlF<vS9LCFRef6%^o)2s90?f7Q<w;dlJ`iS#-pT1^)X>WRLh+nNRi@Z#yFmZ-6a+zN%&Pn6pJcI%HmlTkOhVU7Y(A025O@zk{~p>IOf%SWhp6CMzN?F73l;;tu4f>6e(c<7=_8#fk1*HlQK6b4Tva$Yt>FrMa2e#y0-EvYp<z8s*t3L$D3SWM+YW^W21sGVJ|5G1j$nvR1$@|6ZIZg7-eP0EAg@^HCr{A+H|eon8eJjcj~uy^xyr(%*&ju>T|yPJAU-{wVdj!uC%qGbL;Y=TY_9Tck9^Vtyox!WxCCkAvN=%+kN}&-SxdD%-weR-&#AXI+xj+soQ?t#@?^3&8?j`w=y*y{CHHYx4{`Qf9q$inBV_hwKrY!W%|0m`Q21w`YMA>n>x3|-7#}dwVo@de4Kn&D2>}^J3H6rAir~RGSa>4eb?F<n7L!7$*q~HX5W(8ZT{WbsA>hWo9b>|N)*ZUidK5+y46}^21!k7z7rS>GAgR8J9Kkq?Q}c0@v`m4Hf`0z-p2Ve=G-kywj@i1GEt4H-?+8g_wHV|`Hs~wZ>zg|ZntB(t$*D*ce<)BBifev*_h&X?3~Vxzp3hKt0Mc-lrD}n`uN!9es}A-ohfT_)5Z!IkhILAUZ$Cx3XP2%&jk{BX%SJ7rbO|ecbPitGQo;sB+^q81i3evC@7uQk?7QkP%&f7Gi?G06Qv%QtaEChDI+cz9R+AI<#b7#zF;r&rIEYUm>W+Ti*EFxppr&8w4tG3l{S$tPAD)`;!L>NlrnbI`s&@}w7H3vH{vk6HHo;R$;O0*Bj2^nC?J)SdJWY?8mN0SeQZD#6PBitX#X%4cu|_j9!w8HFhWR#N3lRJf@P{mn2^<Gi^SL}yZjX~ghcjKFeHtpH|a={#5UQH=sd}Rz<DMT2N`F9Ok6G(NZEh2T)L|}*DJQ>8oNJxTtYI+(Vefx);1$A-KC0`zUFpvJg5>lAjGUQY#itypcl9f2RbSqU_W3u;6gHXI@XJ;pP3s*VM%z{2#TmjA;hpi0E){^wSzGwH9?Gs5&94f$9_~Mt$=~?IN028Cq#iVlMF(siBrqTLA2$1za#;Wm^C$$S|iCb*F_xPOlJTXfQ<s6IFe#bhBT5QxGY%TgBmOq5KsaH^fFdKnrNER#IitO@t%>)TPp!V00@Q!8gM2KAQ7usS!-e~gff+HxNM3nkuF-EX;P9Z=vXWn<ZQ2W$rek~r82Qw<o&MR^(2i1HLlSp)h(fUCbcx0Cnfc*z%2y|@}UuR3Bd``OdkVest<W}fNqZ>ZDT`4#)0?uI^OHZWrdK2Cg<AV2!d+=wjxPI4?$5yM5Hj1c<Dt=9Si$ZpeB$sO;j-#ND7v!s5F*};+p{DKmZ&Zl1)Ssc|@YfNv8Rv!itiLO{CN?Ef&a-5@H4#Vh|uO00e`903ZM$@JY;8;=tm)*{dyc<xHUmx|JW0?G>I7jvrh-8RJSrHY;|+H}40auB5KnDz6JJuzs$|DGi6T=%<NQD3l}0_mA8d0}O$@?p*!p=AfN|(2f}xDvJfqmtj|nWpf)xyj!?svx<?=e?ZQd<j@JrXNC5iq&vwwKNiiziiP5b0$3^uuhs-jz7iEM$4kw_XIrcI=GdwgQ9-<?luSEzLIvLqdqiQcL?WG;7es6kV}zYh5>6KLUIxk)U*XRbK`51aqg!lC8j9CHH^9{zXYNT1^KHCtRx6>8CX-4`caXZ8VL+?aGMMa?6nG&df2rg0_aQ4dgkh*og#f*^u~6QHkBbHUG>D>lO2-G~K~ki_W2um1Ir9U$ylR`$og7NDEu|un0XoCxF4iO&Pr$9sVNjNL=XCm63YeKBWyeAi@haWP29oG#B*|yG-b76$jg35+lWZ(JGH$?gZo#jw-q(n}OZ<?1mz*p#sY!fhzh)YU-mL#T_juR!@tZ<V3I@6s+|A$PEgZFPD1mv1je%=F{CU2tTiN&+;L(~t{wS1rb}cbxecOk<p6dqxMuRLAdX&AWs|}13=Mbx6^@bOy_5Q-0El^KgA-Uk-&Vo&p;|`Bej-ui^>SC{5*$0@SQVR0RE0AnjEN89dRmw}ycoWAk)itYmJ`yLhZW>TvxGspWYYW8)V_*RmMyk4v*VN2Sf>AV3zXil3>8q_aj6KsmUcaXMHT`VJ16-O7GhV*4NYvx24rEkS7}PYGJ$=*yR>A_aIzDtKZF&@D*pRc*m}PUcm$CTAKF$vaiV0EmrNZCPS~utyl4jI*hlW@!i;`c=6CU1eky5pZlac^rvbUhAnM#J<>Yk#VRBISknq8Lrg_)D2cn~_SOMuHl^O?oeIGri_pOt)XJ+4pp-~T1=mtShfe$XYur07EVV~SB`Y8qZ&l&Z6I$zj0o@6Eq9*xZCC)Q}3xh*GK^F#sgoyNre?n1}r#=@bB;5EL361LW!R5IBPuUs+H?;uP}nf4qtYWV0^Gu~H0m3^$Gq2m}`{9LnxAt|Q{<``{g8YuGZ{upDO>$*>F|jP^A+(a4upEd+H}acpNf^$rAsRw6($zYphuB9sWh(Q~Wy(Fa9vF%?}Eq1tEX$rFvaARrzmyE@4)(|m3fsPw8!Q7IL76h}4K;oC4&jxIGYNz88gjg)15K6Sf25(x*dcs@JP?xAb>b8~J8zn<W4h0Ua`Ka!p&S-2F!AW)JE_~Bk`!yRGOBtNUVja{O*1p;<S<b`0j9sp!OB7kD2Qk4KmoQ4+mqu8?~0s`_lq*u~Y3Nz&x(V7O%iDRy^fQN;cyAx<c-LQ^YvPjwIvq*sSAVAM_`EXPa0(~N69jgMc`BaR>>84`SReD~GEL8fG8&II4dk_p|_;z4IqImU<K6Gt_^*vAeT=DJ!6l8XEKs?r*jm1$|^aM^g2s3+5E9Vn-H&ZWvRWhb^*g+3e)g<JPEsFSp^zsUJY*jL^#G71cD62x-LJT`j58`(K$(vu{B-9)ie`vSU6kj!bEH3S^>I6Y54K?%CL;VA6+;C7@N7$O8tt+fjjb9D0mwF=}FQ(;21oHh?Sgq)S+<Qn=qEe|f`58}^*tdO1ztW@;)0lHZBBM}68?1`bBV`hsnb{a5?t|Cn2FiPdltr{Uy?<o~VpNhXTvuaDJ}!nM-s<LIDMo+T`;e=-LPf67`5t$>aw-U4LJ_g>LeV<*ANvQ2ZYnTU4ig<gK09JbSTqD+eIqwUE8vuwslF(l862LXVx^@757(`k2m!(#Z~BgPMIDT2)g4vFXxGH?u~zCHY1dsM;gen07#P^ovfDR;2XyEIKa6K)8dr;XQQFjcJg?XTtI1!2D5qQe8oh)qsW{eYQq_aX>>A$5WM~(_EZMMNfz`&EVS-M+l$VLhof%=0_yU9~ST^+U9Y{Y1a?3-jv(GM3lU+hRSR<ik2`2gSrw<CHql1eO1h<vig-JOi^S{n@&NrFmW35W{r8;gPopoL!j}n8S89*b}uyILk2$6|Y)%J@w0MTYyNy-Ce&1~0x>+zw+edn)zdOz#32A)Z5&D%nIV5;YuD^qTie~jI)2$JMtR}IG_>ob#c8;rr*VGaZOC7zw$%}!KF<%?_SnA%aV;d248g~gFFVsvz>KJCBIOu{K|_&35sf?XB&I;I0oYbsr}Emey>Qk**BhF6QemCdf;IK+`jR9udh{AjcB7ids!=xN>}zpp*Ynfi)*4hyJ)s8zkhsBZrG48}TyiJb?<IzAmrL!I&K1lU6WZ7p8cw!?=}p9iHmGr<G|dAKRjD**hbajpVx23Jg1B7Y5<@^=Qn;+YXIS|Nx36;xXYat~8+`#k6W3kVNxo8{R=a*=rBM?5F+YtDI5ZJj&H<v!0k;O;%FWtN`RJ8JvkEK!vQH3|Q#g8Wk+2+#l*$^*yX;+;Iu;Y09ib*NXzfU5-cwcCU&7F-(hb_KOZwAz|Oh!8MShYs443GFBl)Ts`csJ=ng9N4~aup-V3qLUHJS=0Y6>OB9YyJVs$OyMKtZzoq0RZ)%j*e%3!W9ai?-?^+~Ct*E*I(f(~Tg+7)0HPaVTp*gI!23S-PuEly>LfN^z(}($TMRnhOt$UPi7O~oC#PEeBhucsK)1W(KofyutL#bFFr=u#+g0rcI#@ERjj<V!3#h(VpJa_rpH`5QR6@jBNG|F<m9fDFsG*i1gRaH^)|IP}=LCo<fEf0*J--0lO)^KjZOUbiEI!*M-$;g<q7GsCuTXJB6xxiH-5OX<{MB4Ul$6y%K<F&2*LIrct;`!aNWp2f$zu9mbvjx>t*&Bi&nQ7V^4Dy8p2X(7WTsc`3#)tlE+RM;NUydA!(FD(!fuOPWV#I`m_REyn6NUu-LxS~<H^hwlOJwqE*~Jv>p2!JK3~mGyZFCDfgcr-r$!NMHxOLM&&+%+m_U505e2E_g33sYtYBCfKob<qe^=U4yDfwTziq}{pB$|dJ9ob?85E#^L%aNeX-x|5VBDu#i2PJ>=@i%^U8F?m8|swK#$1?k<zgBAO}Zv?!PB794%*@H-Z74;mrS#G-QMCn)CfHU(Op=5aXy9ru;{#`TfZum3lIs2aFdml$9k~|0&4Q`^K02cH>9NXbpEA#VxD$}h7_CEf(*iLyW?za7risRXxR|dD^%{FN=6ws?gW7GS)=etGDF7-z6eGOz2_@rtQu`hRP4>Vb5y_j-JUDhiVy5lV%Hp4)635{-QNrwzP=<xPW{vcGm5Lga4GP>-DpPN?Z1?Xei3H)=#tC9v+x+H?3cS>qn>_XXQ1~}i{gw?Ysav8`4+iIjQ;7jt%EHm4Kx@ffXSA12UtC&wUm6)SaA-gGj4z8*{Cgf9sxNU4j`{2jl^YG*X4Ji6{EQYun2*xjdcJOC|RD!@(cCrs9Oq6cWI3P8m$L8<*EU2m-WGz8#dh6N#yBWgxnuWRQ%bv2a0#1qU(EyH96R_Vz9g>LYTCCfAsHD$+R>z*d(hf3MUYKm?m0~I|ri2^Yd)83_EKe#w<H(bSEl?rka6tI9TZ$lW9ut0NuTp4UiO`2Szy|>VOA_uI0~pfIDH8%D1S*E1ZdnVnl)RAav_7>9m7tGprMnhZ6#flamfUtD{uoOTpO(M?dF3B@P+wfJ+Saq3aXR^;%(GoM~CNh&$R0OLq=cxmyN3@?^c2=|m4(Qco-~>hp#GhW28m1eJ3|hxEO%w3j45n#PGwd`YcKR*qUeLrc3$Ax?BWhvlC*+$dj2FGw;jdh3PhO`oOEW!TqRq<`(`O&QBBrTOxl;zQmX6Cq+?7^q2e0PNT;-juDJU?_8}2K^D$scF;<m|3d%EqDg2y3m07qbu<fsu;>>Tso6i2p>RNg^i>ClrRf4Wj6OzT{Q855q%FTu|njWn<FUl|A+_9hGB<>U>hBgWs@Uv%3}cN0wod9!4L)K1dVIrVf-F;*!e9uxRcgWDP4R?HD^t}(gyn9p2}mkYD2+vK8sDn)6)>C;x*;15ZhcMhe}o05E}fcD!jJJ{di$}<ASrwN5#=Va^eq*^`L;i%4Yp=u!3SCRGv-Y&dH|>97k`4{>b3LImnk3juZK|Up$GG07GR;C{_*ofHV!7lE&fyqPU6&X7(hjh?ggH=Pe<5LlH%kY<m$0Qg*-TaM>7$cO(3uiM=}xr4i`LPn3$(N~F}7#XUN#;}jKg8IdFXmhYS0olmq!UOkvnL~r}h?Eyf;BJXcEo6KKz@g|oP`|jKj#Tu}tudrw?vj&vs&kg>w@6V)ij-gbd*YV)h>;S3}p^R49K}}P+@%QX$DV&ykR^uJ@r}p72N)_UCGBGNnJrBu+lR4H#kww!{wm~_iryJTHY=gSDbM#2~a?bW4G2;%a%K63>fr3Rdm)7jGfuD9618nNif5^m7vbi<3?#2=UfQV|gnbQS8%};mqaTzz87jYZW7bP1+G$xGTU65o&R1@sFpbUVHoG<XAsy`h;JRcV>DoM;FmBf%X0@(V%Ab|771&BiWS+Yv(dmLM|q5~jwCZ!p6TeBIGcq;;B@}yip^P*1>2&V3#$2sE~h~e!Is$^^1l31rZhc;Vs>6RDg{2$u?O~Yijq-cCJ!Q!zOSL_`>pk*o}-!dbwnB*8K89fOgG)Ub^KX6SBI3~rUD8*WcX<>h#M2Ge0mi#m`?<{5jw-(V;m~o#G@RQJvq=$zirJ}A1DG=&~__;yTuu|7z&gio(^4qDhq~!IPKv8NNaHU<-K?N*B!r=@NJtrhMkCw|Y`j=1C<<a?P3LmSohijcc5xawx=5tGNc{*LsROS!w&MR+xz~otrjb~qKEo=*&2XMd&@fuC*PhBGwo=TgF&+~MZ`UxZ$1T#Nz8duT<*|ZE9ASYhc40+t8DfHx)u_FXa1CIGxX&9*W9nL>6NRGYZRVR<-Vs6{q$i&$%HHnB@c&&x^sWgXA9o<K1aM^UukdU>XHRDY21h|V=vDMJILut+q#owWDGb=i7DdTlkBVcR-+zHoW15r$P13$o!QCuwT<O54VzaYS(e6z~MbztHiu-ld;ixA&%Pj<!G=Gl`BiW3b>d+y5@IFi~%b|dWV44a!+Um3!dS%k#b@C;B`N@dAVB=+;G&nQ=<Fu}C@kt(G1nbi|8)t*sxnMl1_`zsh0n*~W7A+lsUUjtoB+M00vyZQpE*{of9q~E}5zdyY<=%|swiq{nC@OysrjOK<_ajXm?57MI5O<-s6oqAu-gjmv@=ys^|>!Y12T@$W#stmz5vY+kaL1;Akn3GN}ABtlWX>tE~o^Q=*<4>gk(dPWz1cl*r=TV2zH3EvopdXAqCGme+)sAA&-4YYBX!#mU?CZyI9YEk42fn5MtS>k45vysyYv%EFxuPfmP{n5&6Mq?Cg}3AzV-cc1@1HKh*zuH-dpoOu1J@+N^d!0bF@IZ&D1xAXfS@Pit5wbD2X2&q)*3aepU=2T9{-iLBrcV(b8@_2Cr*Y3x<ZBEnED`qoRp^O12(p#xDicmkl(&sH&~aTx$@VHjbM(VT$y|-OpHWx_F3Le_Gaf<$%aL`z|XpNGKl?-Rzu_-SkYl089UnTq`R<trd_f>(=ZRPA-I%quKqN?z(VlB-8w<J#jg5@aFnbax`0RY%O`AECu{5PC#2@GizbUF>10>h!L$Hb&aiYZZVcK9B$mua5cpXICq5SCG+>j6({bTbS+;3ij8=akOtyOy{sp2}*Fd&|e6k9DEAWp#SBKx70WuW6-Jtzj(^IJMDg9vMq$}PxuaIUoJG(i!w`$y<x{`}YCz3|{xMZ?Mm~PS>Z>{0xDT@7|FR&Dcf@geTlhrID<TCqNHF*-})-?tQA48Z8srh8MEG*yl&1!woROR97pm!jI90F(XZmpy+sn-C6Ml^=hA+dh_G!@|}F{;J$Y|1}=2`Ip$70wua6Y<@KE+o1?#Q7FBPq23dhS3Jf16Mp9mJ81XWU(LLlvtEsSO#&l^`{C}wZ#u7+aw}GQl@TitHATb&!+|Sqfx5!Iq_X<&xfGOf(3pQmxnybcv0s=ndKd$(ZH9m+=}u-Ul|7c)ft{KhcDWf1}E1^7Fu<{P7o||XJ@hq9EG|l0K%gks4POQC}B>p#3}<ll#pdTv8e!vP(LhZ{@uU-((Hz#KvYrvx0F(SZp=Ppz5@J6goP&JD(_8OmYy?sPWD0Plvbi23Ba&281|7?nox~wyVrJb1lz9mx9!uQxV71KAnt0n@>-i?RXQOFBg7WSiCvAZ-~1-{ug4Q(?+{>9>PyrmNT%0AF}?R|O<a8iKM(1vPAV$y@U7JIRgQ3_oJPxOZ*v4~4=`UfIxzzn`9v=j$ers4`UrcVh{8Tqn(&^OlZvnfUpT6_9}*kyR-LWN5R6vQ-vaOQnrN-qE8-~ibP1HIA0UaUaPYAnzSt>h_hzS@N~Us1r5=f+t^>O43f6en=Hpra&NV$V_G87y;Gda;z{?LfEg@_lXMOOCETDI17I<dnl3n$iVYI21{s(6>6!d*j_(S7<qOGun9#-S(-SC_-+Eb-Oahgj!Y*_8{Z7PYO9)NX)Kt@zsl6VCdr&n0-g(FXOD`3y5!j<k3VPDmHpNr6CsRmZR<V5!Ql&aFvxhAku3yhZzCu$Bf^z)_-ow1u~ikN;&GFH{|h(X2G@iX@3$N1=WglgaRq~o5_!%{OH02P-3U@(Dzdj40(3_GOvB&%+ytzHi%jG1ne5cx-c3-iOMd*+*+8R3-sW>c1;REA<DgFYW2d!3I4-G`%eGCWlUC*eu`JGupXM~>&t7;FcSXqiVXF5U1N56SMwUOGlKCt8}Bq89GK@4N^)4_Ja+A)<Q5Q1m9lzNswKTKQ`5si<qJ|IvTN#If(Yu~R`V@5OrEWRr@o@VWh<YQB!SWY;BE#_^&poo69l^BG$Rj~+C=+Ni(ui*5VZPf&_V__^<jY0085Vsr{w0^SNs{fb%B{4f;uc+Og;q0-3;_{citQVD%h2<a0IT{-=JoJFlbjt3I_*FXhCfjn%wjg*)uFyIF3&(nY;<=GSulduWKWJ!K71&8o@oT7}LxM3}0kRfzJV82zg%{(#N*l4(DSB>DoZV)gsu}$s3qvz8j21#XRs^~!_A`D=J-VF`yk|T6*<?IK?AGneQ94TdM%@!ukYjiR%&Hj465u^~}6w)!><=Ac|tq)d-bdRIbLuCe2HkR{l_r1)vm5qSNPK)`Ni|S+at(IkF@;th3MGD+PAHy>f3Nbh-s|Bdf<#-kXwFRJU^4nrRAHM7a4qK#y;t&>~w7Q^I6rfy~l?H~Ff->}?G{!{%fyBsAQBGCDTR4!$%Bf}d=J!!KVKpl^vWWf23<K)DWP!{^^!6`~p<bC*WvGZT0~h^h*ju<rU7D8i&fK2!HJ3#h-5J*qICOV43WIU+gtlPm0eLWQ9|XCvs=YbAa^t{%8y^V7;vn9m1QdJ7x1H$j@62@_-ng+v7224p0noS10A#0DE7qLv?6=?gpoBF9zJ_4Z)8DoH2Pn4rd;Z~D?FAn9bDE5drenbt-x{jacG^s~-+=_E+KT(VGOy(?D_Jsx5C%M4T;B#!sBa$~JkIPLq@zKm4(vRyCF^We!4@c-m69dHxqQQ*Y%)|BW`1}I<QZLz!YFdUCZl{Ice5m11CL2}sA}Gt>Ix1mN_5+a$rOE&4A;yvlSj$CubME59rG3&Zs~K|gc;@Bmq!y80AM}n&4(T_4>wOjG|IjKql~23H*;7ikgz#T<Md9y66&I{-;ybdWdI}4?m~S0g~$2pYRN?!CZHAr9?e*Qr_t`ZkSAXRyx#{Gz#1{X#cJ%qTo7?llxKBO&ZtSZ@g|H+YDwf@O)K(msIZrl#ZMP6?bPnr?89`gEC#blEmV;QOTu@r?44jsR|;=0>thhd`YGC3#ktq>O3n#Js}waql8pp9E1%zJ(lW9VuVNaVvoc(OO~NMo72n^5^?09n0Y6wXQV^5(MV_>PN&FS77a-Uj5cEk*HDz7)R#i3i;yxg6Z$vKxpm5H-B)k<88!BQ4zwne_qT38c9}<r+ra6s#-6eA2S!nUsv(H`3t{qT^4BE8oT6kwEB`%&<3;nfC0_rOBwGFQ>{mc9$AX;%$HU)UD2&>GkJ|rG%wbNSmPT3M_2S%`h4hYWsCIVRla|R>~8U+jwq8$Wj?mfh$zylxbRUI;2&H>l>($FIsB?A<YNv*ID9ZRRn1m^-VU==rLM4eyoao$tRZDvNM;X<AZ!yn5`3qgK;r9UcDxKsO)9fLQW4<ceZGo4H|eJe!Qopy>A`RWL7We2-3-jsdAy=15K|9Y&Ajy0mO*65l;rDTXDh7=>UuLM64aLt8+<_X)CUUJlboW-l1e_E}+K(?xCD6&+?8Kuq<|4$t`2)1T36!C`uRW}P&$`}@p>39ZwH^YB`^K0&KN47cZ04%hkWIR_dZUq+F+2mBqXq^-juB}6BW>7MGYev)KkFYIs6b(cDG=$g-p9XEK<&T^$sZ+YrLWgBikU?I+=iuv({k3|DI-;_kDK=Quuxz)+es_ia5$Y~-+QDOFzG7XI^&J4>DW*?ndWcp#3KAI9Bsg;u%bfe&JOQ4w)L4hiT%^d*qHE%hKsA)UZ$O8xknvx-9LyEGCr)(pT_L;VgUE|TH}m<?fBtQp{}cgsO-b^(9K0G8{P9r8FYA=O9end+s<1)ZQmY@gmXMC!gT-sxZM8|Pwzg05I8NiB_aJ1V#n}+^BGN(gujEKhMHnrctAZ4#iiv2goK%B)qU3IY0i~ES)(^nm>TA*z%%#r5QLbHjB|A3;1S!SA%z-QB_UVjYHR(7)wSvhHm}Ve~Zao;gKd5<T^YTP6Tttea#S`vA;*%e-?tsNUFrmzjp2V~E?7+Hfvii^3*Hj{?Qqc0G6X-q?Gmpb$A6U{ua5sNRQC@e>$h-Tj&aTo5@?%DoT!sE2bQD;<)1~(eT_1XtePcu$2Mp~B;6yk(%lrs9<>$;3jk&SJ6a*wYjk2^Y1<%5M89o!YUrwT7e4jRinXFM%2LnjtDs8LF`>o6$UT<^_uV8`v7{h>+-~Euag^+BbuT1Esgt5}xvGh6<NT1oY0Wg2Mt%UQWyq{Q{%rWewVflZV4Sg&iy2@AFk{OxlFB(&8?*uffmPwh$=yyT;*ah1q^mg{IBL9gRd^&j{YB0SGjFhnpq%4wLps_e}IIM`WQ^PwHre=UjciUUZY<|SVS9vED%*08`O5+BqeQu}Hp*A?(`-sGgIV^vvOLR0(<^w@1NVecv5kblG%cuj0gd}drxk`?DA9`Ya{-Uw7fLhFVW&8HT3l}|v2oelxV1NLtxWL@lWbPjB;^hH^Oie7!SVI+ws-2<f%E#U=>=<^rM)d4zJW3^rb$ji1gAPau@?5pEn6<V{B5yd_K2dR#^NDOKB<WnFX&uc^8<4UHbLouQCVf43`kc|p7EaG{#lmkG0#$Zs(2i=qNS(_#pk%R6O|wg~ba=>-<M@r<QiBv=Cull%DA;Q?+c$B*TX|&#C5lxzO~t7OoS2Id1^Os5uE6_p2!dmRpsg1gSIi+><4vd3Qvir@;}niLPQ1I0Nz>dlqID>QBt`#=19W$Wg8+p0->IJUw%+k%yI8W}kd_$%-)VPKFDf%S74DFSjre^O!G$IrzhdYQtL3S?1OaOCSZ{eSna*)_%;nJ*e(e)&#nwp$q)PLrQwSPwgm{L>HIjg_(6Oqeye*;srG&hSDUYv|g8*EbMHFj3|Gawe6^`NoV_&iYLWEtW=y1>y(cr5UU%QVaTr&v=leYgP7sF#T{G72W{GJJ1T)jxW_Mwm%-{WOU$`kv$*jswggX{V?3CvyB_GTh~FNc`O88pGMe-eAOK3){SiaZ=urvo_7Ec%{tR`SizsVv+7r6dDAtf|M27T)TmxQVB>84{yS?w3V|CzgECyQcFiN`aPB-YQjq2L3pWNl#%65^@}Q>hJc!Vlp4&P#5se<cWn#hXO7k*jsD}P<r^J6>^8pZ$kDe(>fuY%5gQ~GV{QrlQKmu3%Et8I0S2{ZAwXZ-c?0JA!{f!Lp-*wB~-1y9cUq48W1${+7gBpM0@BF14?KQN8h{dhJ8`{9CEMz`hynOBFczR(Oedqmpfkh+}XD90%_#wVTk9}#RT0;EUGLbGD<N1p<X_6GNSHJDIzJ5`L9Qby^;dT*rUhwrC4MoDi(*(ifz%1zA`PzcAWq}jr!^@Rtk?ZM&zjOw8_?U0gGRn%cu0hQmOjvPkCVEt@EV7`^e2>+<Unt1Z=d$)z-!UG2qEwHEhA~{{b_pS|Sw>CbtnuGOua}3uJ`ZZkn_a$km5^9=%3J;K_;q92W?oXPPV+f;BPUQB&KBE@?^|Tj>Pt66m<GAbri7Ulw}^3V?770jU>~Cl?!Wl~AoMDnpI3zitEb<ev?=PMXUmGrBt{&#4Vg47&_tH7)Ths3JDuWVAd#t`xl8uM)}ccHoT?t{w>X)kaTfJ@oqB9UH<^Cc~>C-6`Q%q-P+xGCI@s1;Z}BVQ&3aqpaydV$|uX_AAIT8O}yiq0|mBr6t2mr5bP|5-WDEdFKLx%bvaDvsH+ZV8NJ`xxdxi#dgt!pTyGOw3Jl7t~==b)ZxdEubf-qyg4{P_&zLU!P*Ec|CsbZ2GN&-e&TP~04OgZiXf-)o<!Vgy0)feA?F*J0@ab)nsIgV*uP))r7#o<CVj4_M@|tIK<MVQBwQm7PN`+~T(!zn9YGz^AxESGLrFXqiBP$3*k^6gc6ZwQR9L3)xp5ZITXDhRqUYF$0w|+;xl<Ebu4zzk18AzYfj1Mj1_>P4yTNRfZlOtN5FXJnBq@-n9Fv!YR?1nklXk=yFS94ZsD7!d=4lu5Dg9|Dh+sn%V;-j2EZlvBONbmQJqp;P66gOkrDfQ18?ve#cn@!|z{23l4`spN)dCR$+Tv4Uf+F(ChM@$NLCjoEk$VDG#?nn??%m5ipUOfdJv?YRNLj~nX@t{&Jlln>P@EFx+_Pz9urUO-vB$+7k1heUCtOs_S?C=DxM1%kWJsC?uKLa<CI9gu$i4tvguSL0)a+}1Ua9+{2C=ycEzL@$YA+?@*`&GvaPD;6ox5zjocY(`_DVTXa8OpPlBd_-jzgDR)WHh2RG7R#SmIyk9G4pQ_$|ybaF!m^yrYmtI81O<m7+qFj&_>v#lbX8P^3U*u^ydmw+sMG#J&Q87d3#I;TXBI#L*G4T<^6qyL@3DwRW6f3)26<QfOho8nn&+zFd_(#QCKF)upU0k6I2vm-CFX{UDMy$qJ$$2?G5lHnCqP`YvPAmr_`<Fc(dAk{SB*aS}=!)M^riuU-)qAO^YQFXBmBV63KF0Q_P3vi8;qvgS*tVL&0_$1`c560XMGiE;X~WUIa%NJE@HaiM5p2^?avX2zlgV&SJYN0ktg6OjzBv2lzne18nmlDnV32*VaYDCrh|2-K$L^=0|QF<p^8dr@l!Z_z7&YUB!4xTV=503x@<C=#HB>=d3p>PUh_*D^!(svl{0aV<e(i%M(0?{mW|vgD#T>ngl&HS%G{)YM#NrA5V4y)Qva;dZ5ELQjYy!G}%sm(*j0)a~_|d-T(eDP~o)9Ds<|9taH1P>M1WInfMfBI_gGup>PTSaQmqr1m|sN)a_R{vu+2LVUm^2tQI-{rW_QfCDmH=9(UxbK0$9G-;<U3>78QN=CI~|GtsT)Ierd*>aVM4Tz9Z<4(i)kTkqiv8UmdA=M`)!m3H*u^;5b;(|Eh0UR95&T<AFJ?i$tDlXGYktw$iQ4qB94uvi2?MgAXm*Ky`DnW~{oawnq1xF|yta7QL5Pz%&4Z(MIW+QMPBMTtnnb|%`-V-;WhNv8kpO`@M;;+i9Gabhyau$)Gm-FH6B~wA!Zc9N<N?ntLbVZDgJ?v<1*ld{oZc>92`xxRvvZcV%(LtM~I1N#iDTr9rF<pc_)X6bTitxnGLF*06TbMM3$wb~mf-02<WmRe>Z?lyiV#-Y^Y~c)Tqq}guw9SaHgL30t%8n<f>3Ru3Ydgm$hBmau7?G$Fv2YH2gUqkm7`Gf?b!erwYFO+hV>D5V*u%8zohk+OT<&cN<1LI$0HN#`$Ny&*K}RjY%>A%HxJgJf(A*vM&9oRO#=Q1ic;B<Ej~t5P?<Y|-{6vW<;B#|~eWf<VB))!)X8cE>yAc85{2=9fI+s2kK%=gEeBNzBQ_|AWQTm)~a4RC+vTr!(T0`cN+rh)BH_>laf^|e!2u(l!>`yCQ{6*u_b(mxOQEREp<QHKr<jOYTjhfpqDj{|{h4R)DOMuqls)5TCnFgLD^`S>8gV6L(Q=_-azb@JS=G)973Udli!@6Av7ih(CoN5r`4Poa3(=OLGo;chb4W?GY#@BJBOtoJX?q30{j+~L{a0JCu?ow$}#-px6{rymp*(GQ|xv6iB!erPZjMDOvgyK*w=UcFB)J`v{z1bGRy%r*ylZ$B#Yd4!dQZN7FD#0fN9AORs5$yo<GYF(?-FkXC>lxIcbfTO`-u3?UHEtDb<Z2&UO(e&hoIPI3-qa!-pRfu{kdi}`_4L67&WWh2|Ca3ODv$()*yfAL1_eLA{T&~~;RLNMg19{I!Qq%zs@VV<K{HiA!a&>(jCbutU1aeHD<5OY#tJT{Q|zO(E36@wFGjiUJ7%xoRc?41@wG=XeW1$2?bGvG!xrSeSq9=k>boi@jZ@O5TUIC#J;Vr->u@Yo*Zl7zS4{rQ-6{kEsHh7>L<FxR_{T<{9pLrkTqJsL#Bogz(-*~0AjLKH_EV<{q8hQj{gkYu&QU{a45c{3YIks{bLhtf%&0aFO-kVQ+Ob$<NJw1i${F^}nN4(iiQZ@_9mlM1?K&JH(%78c*Uab1-MkQ_>>t-+NOX`wbP5TxA&xG~%+blv@c3;+JB_KC!EoNRZSKY-!(epSR}_{L_>*(uhOj`?Rq2Pk1+k}7JO<+>&?eYbu6Ptm5z`K3yydkas6C<-lY)hKyM+%zom`Rle4+hk1r3GQ&FTGKzm-hVXoJUhWo(RNIa~Uz5z|CQ1ya&!g^ST)$_vaUX?tTa5^T|w;cy6RUzTlHMv#eL2~k8Zsnxb49a1tm7(+Gz!}^ul<AtT6BL3)TB9k=NMFAw(4W(CNny}<0)wotk{H?M0VN^6pB5@UJwWSyCPhM{H7+7r*o!&~tk4SP{FH*EZvB2(s15i=;p7{OtE)h^Hk!cnHY)K}Pw#$x*;&7hw6Des4WEg&ngDU`jWIAxkN>(d}QNhjHD}57vsI2yaSv8JAAS!2~!VqW&1E3e&m_TD}nz4rdOp&E64Hh!Hc|3pPiE_2ri&tP#5u&Pg;YH$ymH#53mxDkijF85DY7E*ukAEphA%^zoV%%ocr%Uaar?y>ABOsc$yK2&4OJ=LZeB={V4wHu@k;x3SCX$p3Nz!qO4tN3Zfds2Sc6YB7@-+x6q7YNz-b9Qc9F{$i*Hb7Hq>#x9RE$viUs~6N>h6ANSNvL)X}(L#CBLs&8S7(wOM5Yd{7&Q;m=JlSykd@oiABPcHW_A%g*O8`Js1h^I-M>a&Hcz?oG0xCbSydWfn661FL_O!D+%ljMPKND)BzT~+|sisrIp>_0r`M4rcXTK2CjK~C>V`^ca6l!F2sXcPm6lUVMto!B|(!SCzQX@G3Cg5+yJ5C-Na?*YX0|70F+8K5ZocKJ}&ZSt6nU@ws?-}ntxdp|0QM>*0I==Cn+maywcE+&0u}we6n$(C=n>f1?|T*4+R!fy`tc9lQSoEVa*OFaI=qz#hxi*oyGZ8?~eLcB0tC6YY5_r&<TPt=Nn*0Nc?RO_fq^@1zm1B@bUj+8=!9s-C7HmX&EL~FsYLflOrITj-l)(`Oys?NS+d7(TL8B0Mu+u>f1Xf%lLl?{-Hw{9=B6nUKlLnVW_&~9+D(<bjylm!zuU}O1?#gzbgojq=WQ6o3H<$lh3i!q=3xRmwoRR(nt(pfw#5K8Cx5?PV?|Zdrm4fazW5R0gNWhS)76G#D|^S{}6tT;J0>=aWx`e-;z90QeWgnXU(txmU%4jKu_Xh07q$0wu?^%0>LVL#4sj<*i)hZA7u}hHYrwu=?D;wQM3%s>cs(Hd};*Omv>yIv9mxmff~C@2ZwlKnNgn~bo8PgP$?7bXbFgt0|@=?WImwVv3-U?lYgx*t2gk`^CDCkhZm{V%qLSVHGY?7J&sF7l|ahs4OSk1JK1YN8gqZ6L(f8?!yC2#X6$AV+!Twfp_wLtX+ku#b^!j9*z`<oU_Wfz6-s6{LzDzU3B@isCWUBn^ln89KWu`m))EbJCa%p-Y?G@3B&HoB4S0+;I?m55&$bI`)=b;2KDUw0Ps9*Zd_Pg9lQYpIR&u=R*^taYwBh_)+VEYBOrVT0!f=JTWQ^;TPnMfkSHoZ5CfA%iPc*+D=!b1@92GEll`!=IX_ZKeERKAsfRMc58>YAgMFvz#JK5Sqh4r${FnT@*R%_aLzg<IQ-IeDfw9)4BD^9M7!-q#t1g>f3BGnth84Mkxv)1K`i8&mJBYo(MXf5R-Y*D{U?1ea);i@R*ES-0>RYQVd=DLNMAChiM%PkS8@&)_=ZE9tSDl~lOKM-J<Tlg#U2eMhvA;hKwGJ;mB_koA0umSo#P2QVNRz)`6H^TZW5L-c@;-Akq-AOTQIOB(>%?U7>7_c#IrMK`UA|p=S?&%9CbdZnRf22E&x&{5+s5Ar@7%cg0ssQm~<$8*(?_IHas4zT9+9CWDt%jkeU@AlCStf31e#zhwripS+lcTFfzIEtc4y4mKktg$NkPt5gNExXMS&V96&dbGsKmHL2U|%9JXl>qda;>dQj8p$*!B{u-iIrRRm!8b{pD}&7lX!{g`Izz_`C9hDrRMJkqaGbnl$VxlcIF3)&ppszy8(!$sXg~a@jK0o5SL2Nmw~w&5IQ=epB~>nCFzG{lJtsW!*-w2TJcZQoe&U^t1WrUBobI+xs#nS^W@8UH=^F^|9?w+^|k|(yT3r!21MC)CnGJ04)Q=gZ2zyN4}zv#_(#busJY7syW-va(`4QGDU<%qyl>V4OY?hm*S&(^(q(7S$xdG`bekI^L=w2qy9j#ys#<7Jn)>%>R;>)TfevB^yKd{F4-Lt)w;|Zp>N2F?MX8*Fc^~@zyvr{U&dys7LUPaKPkY&u8`A7xiXq+4(TxL~PzIo@yckcWn!HT+30sn>zj)6PSOJGi3;3c%-~$z7@VA{3T=bt&A95#Z=`Vf{_mIW^m`y!eJb!us%1{BCb}@YhE!N85Z9KlR;0><mw{o@yvF}wZ1-Y<5uD^1JtjgD4m<8cOTs08aIP>iNgq}jLL9;_NT95}sTsp2D!CrqM>~jy=X${5ASs_$Ka(F3eh=f66$}P0(kRW%7Z9Gns)Kjl&TmOJlFoKB1b6JY#VpD;AS67Q?dQok#q6yinbgti{%!>CKb6n0xb8Ow*_y)W~m<>t5k#k1$6V1C4H!UsO(Myd8myxnH;;os5A?;I|X}DZbo3f#t3V>vQ9V;^L^3;&|m>leIL*+t?+%1|mV^|t3<JeA~aGWz^0l2dqkY`b&dn?^ok90q7==0D7NP_+2j70Hi^7r$GAu{{?B}IQKN=y>P+XiG6PKY-#DG-w=RZXiiNm7<RC;tGjZb)`mG;>fRb`%Pgs^Iigr|GDomOaN3N1<hGf{L25yS}{lsuWbIK7ssf?fz9}5vc4CeEdt82}6gcTX7g{tTk^yaUZ{)2dI!oKp6BV%$_0O6YD6?*$Asi%G2;IkEyLADY?A-3BmfmG7AoBEe*ll5zh{S3d3rMKtfSlKkN32X#jKQ!eag(VMcl)kBCdKakqj+$jyQ;^6bT=oKRCK0FhLK0H#hwR@ZAeNMxeqHx}@VxKGl$rg^)90`WI(uve?1uR&`na-)U#6W)+U$_ve9AyYdxTX;d5J9`ZEr7}`o+;O!i-JO&Enl%G9(^R8BUJ%xMMEMv=y3Tv3?68s#v&s$;)d%(!8$Vn?;nNfch0=e@l7VK$G`jICjdPI;0Boxh<#*t`n+i)62D&)8GaDBu8x2vsjS@>0GHLoy6bgY5mVX*M?2<?ZL=z#Ek&WQZ=jK%<oJq(1-6VQF)b`L?OonA50^5Q7v+Zo_3gvw%$2jZ0l%>Pxl(}G~!C3Ryi~9ZfgUZoziqTn-5ndNT1Qv5LQu74pk4*QQ2H)8n<DW1=rv%5%(?X!?&y?iz+*mp1s?fxW{FkoA;%oF*9wO?WNoCgz?}$^P4j&J`a`e`R_Ki*fA|M5GpMk>fpC<YczcP0=jt}#w;FeB#uZVFxzp$lv1N?Ixh5mPg3jj%DQ*|!R#SV1oohol*21GThud%7XsrrDG9p=%oZCYK(88dsC`W522Mhz<OuaMJ+z=8#sJ0;E5nF9FUD(wsgpL_u+EAHAT2Okaf-WaNhDF{!QBnYVKfS@>Cn8~k9KTQ}{7Q+y!qQT9K`f3!8F~=SM>=SWfdVJ55HhPkPr#7vCsf{MnPew4w<fib)H0N-z0?{6P?x?DHQIW_KxG1Fb={`&zhzSefm@uzIiiRGp_?OB<VDP7k;uebdSgmjQ9WANd9nv-iG7<2<^rjbc=XqawenGTfxA>Nz?6$0(v#`jb8XDR?Pq8;mzvfw$$lTR2x#FB$9XGN>%ThwUzY;9BnDS~xw1n8@smf5*Wv?D3rSc?De!DXAr2+TbWIpzT_OCw|72OqyIPqB+f4~nB$`hmJ5p_-%|9`(M9OPuRJTI@BYq=U=IwqvKUMCDk&qVjB<=mr%%?#Xp{6p28#a7fsgeVmC0ErZvW=VuAz-KC5BWy+^CB0fkVhf<9-Opw%VmM-MgWi$XfIPB9N=b+I-u%p~-H?Uljs}sxwjn5X0oNVupXM9~B3Ss%RoqNKSmrUw2>&9%E0Id8DA<y=I&(wmD{1ehx$9HSy-V|(hQo2vi!@PpNJN8<y^!rO^nY)+u<DWbq|CEAN^AhFssPD&1juulLqa(jGyuK)+))&i$(XyIvZYSy8lH_D(C}L5TC_j{{|DzQl;e&%n%K!@YR@Duwne`A@z-VueoE@07#Si3n_BmAOm2{}jn|+oQkoYw5ExF@riE}8dXm$@c~&D{cxWIZp|g@!SVC6vW;*aj<}R5LZW-buP4ZCS1yT*=bY#k@zws4Qj-NDwU18e!z+NyX3WX2ZddzgHM32CW^2`m_-ebe49{mOY4118Dk1-0ab+fSuVHZ=_J)Qgj1kDx6BF?#dh~$N!%F6hoiNK@tYeOs(tJ&>~Q=c!RR(QuDuK33V&Bq2nC7V?sZzlAKA~r9ITwNTh7D`Lfha7dCwD%`s#|m-}HBkh;CvoyXcVy55(k94al{}k#h2wOmUxSSR=K{9$1yuVpcg3{!lb!FH`T1s7uQUXT=pyYBqL@XAqBoex3a9BA!BZru9JnRc6?P^90>mc0eJsat+ps24xKMxyvfRJSd-j`4HUVax%+@Oo7fkuCqT0~vZ5yI$oZ(2ws{J1ye{EY0ar~OZ-J+ujkhUo@L>RmOqFifvVyL7*56PhmQ@}9{DbZ|Wk>57*E2}EoXzjK}T983hB6&DEZ^MY`0dYl0{9Cdx3W2$~@p~vac;;+!|6oSQZGyQm9##{AK8xSBVs8?wBVR%Dg96tz13|{wZc*^-&Epj1DsO!BzM^|=^-f~-%^zfJO~`nsXDAe1kACt?o%VJB6=u%wDk_GfjvUn-DM#I8Xu258uuvd?#i3&WBQkYCaFx>OKRN-r6}fv5*pUwj$(@(PNuH$BL6d~bnPlS5sDxs}DZ;`!)ab=!5M<j=CVc(Sqgnc3N|!vFZc&absP4Fv<jn<aH7>eq8{f|>y;(Gv=l>%|g9Y;Kar^{r_o`z=qKEp0IFgqJdqdCCroavR3`Tu(z_LcCAI{+^;V==`GrGQpEe-Pz+jd41AQH>cz8IQt^x@wuLK}b31Ui7$?75EIPCJ`&!lERLbrF-66obB*t?ghGe9br7{kwx%eIe;?w^+P~#*Bxi!S=O`icZ60O2&3@maJ2Sm(3n!q82NPYo3%vHYD|PD`bz}m1_d{CnuYRl7En+{+y3c8mEuj4eKM;LtF$XLZsa$W)y0@Z}CzXK>*xL_b4m>&8VN%XB!?O_{%wPto-hQRsr;R0xHE&BSH{sh}r-E0002E>x)eQSLpRc065yA0O)V-Y;X%JR8if6w$S78n9g@E4+i@k{B0w$yL)HkZ%UE^V$?_g004o5IRYgDAObG>jm0=m>wE{Zy%XKtzIrOu42hx;dm`tgjh8UZyAkTiCsScycqTG9*AmSHXWnJFHJT_x0hI(zYh31A!%oBB8Fm>d)IBl5-5!1?;UvB#hd@Yj|Isd1XL1v*6LnT7f^di-77EP(EAyZbuh3sS=BtWd5HiunZ}b?uHjPbV^L4l=nD;L8ZGk!)3WVs?{zuFFV<egek0*MBvr*1rd!BP1xpdgkeL}aUv$fYk413ND&<1{PHg)NuzjQk12FuqpG7^Mk9u5KRf)jcE191^WPIA#!87D&;Lo_})9fZx^^gT)I<L4rM(dqlP*$uUm4c#R(dwd$D8{LvGg8O^%LH8UUqJ=;z$>Z@z3G<+HuF5AN9O2Oj(eF{b;$9mBR)-T(2w|TRLb8Rr8KHt81G2FxKq#g1K^S<ht&5araSI9qGHlpLO0{G<6cSHtMxugZ^A2sodNyca$SA<kE+!Os1vWO+Lq^5Xs4gO)Tu^W{8v?2-L}jH)IxVrIr4lU<HmtZv<9zTEXGagc7h$CGQ79A(Lp&HOrSd{Av{o#liekcR7A-{;u?0Ici!z_t35|sXqz!32cvTY`#$-4gj)es@KpKnkMDVg>w-5=!Y{3-|Xe1FxG~N$n*r0*4kP4)2#vHW@hsk;i_gEB3UYQ^EnHYs^;j5E_={Q*kJ<3`8y~egmSV6r>_W8vhq)=KRY6f?zquwk+j?C1N4oFE?E7y!>zrH3I2@IsmFqTEKmAv=KIg(}0)k#MiU}eQLo6jMo&#SXoAN-D{-Z+q=Gj98HbVmo@<LILE3aOmX`$2E#(BFT@nsC%^Nr#+0b-JnfUZl;<`2Qo*hXPel>=Wtem{8%;mXVi$q>OF3g&v8lHwFEH)d`5DXH){BKx|=eoIsR=T;V>OOK+2DySC}VV@sw;^~6wuUSuiv*u95^6NfF1r(&0FO{}H(a53@GK*4o={FjhEVC?#663ByLf)hKfA!GV<szQa80UF;DD9W@3NNSA^DB@11({b$q$SgP{!p1_XKdCT)7R9a%XSYKhA&!U!8V84z@gCB0q>71kyuH<PrFja>DF|nqr1%!2*iPsElaW04j<LO~{qZJhF^RK3*$n@>vo-NgM(Vut2ph&?@N(XZ&;T*7YKqO9!`YfK*8l}mywBDW&`VVmijX$%$kFrGyxy%JLV^L?bHeYDSq>6X<(R#>vSirJksg3RXn~La_~4&*K_E^-KkKK~0kSzU*+1Fe&a6m-=Ob9iNKiag&8!TB)kqv9UaH_>2MG>&u!}NM0K)+NnTeN{`GVyuieeG#$nL94$GgjvbaFbS7^RpDb1p72fHH6_9s^ShEC$g!TTNU|UZea5xNZcLjl#D3H0i`B*UXGLo~Q>+a3<yx#keWvY#ikk*8BIaX<--xX-%T@8w_b3X?I$@uBn@3UV|p{7M?hZ@nGB(OY^Zw`5=6=-DkDb*E7bBEyCFxjgjAb4L!C>rN>8|ige1>9o?O)KgV(UjPfx*=h&u&AOJBTfr#|DLP%-YD&)z{`}LE~4#t%eMhV%ex69@#rIqHIHm5ckMwUXhp^1-*k7=rmqmuLnB9p`ZRHUT9OF!zDwm1un%EDwnB(>f*g1VJdtyJB$m@nMyUSQ`-ij6My$@OiV7CxfZ{ls;|vOrx^9@mp4fiTuaLD(v_Sq^zYzRfhY$R^5$k@%OFh2Quv7mKl5Qr&8agnz>PHnpDr!%ZmcoJA3leG2v<md!!Ec-_Q-T@!8*R3ugH81%uw&khnl*^P*xsK`=_Bm5u<wHp%zC@>!h);LJS>F`B4+vE;-mNlN7+Vb=@s;kK#M-S)SO}+Os*&^G~5v|5kU$o)_ViY6s4;YVu&~6Ju-2iz|qK`39+++xukd>hbO+Z0_4lu|700uykHrPOb4HLCeE3FK>6k}``WbYVxP3A2Z_X%YJb0j71FD<s&j)>+av718?93Gbch@!DPzsE;7yr48K_4&A`u=$S(5)LW8fQcY-2XM5k+29T+^B_&<zr*?GFpdt6r4$u98t!Cx6FEqHN8&lmX$}&<>ufEV5!t4edya(un~ki4E{SdOS&u=I`cSmF=b?ABW|F<|6vvWORRtY7(`cv-hm9?a*QOHI=<j(uge~2J|5|&B4)?`V(mv{(oHWq>fuF2Dj|O~9Hae|y^ukALfaf593K9TYun>1moqX)5>k1lN5Fx|^NGWOJUJ~JvnX0JRil2Wb6R73Zw(7I)|FeOvZE&m6L`&fvTTonLN00KaMx$8>0V9pn{hmuFt7su0e%j4<;lw<%7;VY^hm#KwHj}rgV3W9_yP;^W^p<R9Q=jF}hxmCXy53b1__J|T#u#FU+Ofr@amKaGM}c_W3&IM-CGz@w?MYbYaz}3HIKDYzY|nL@Za(R=-9e{+AvUcTEaUlek3E^uZ#MTBW0G`w^j2$p)7|5%z3mh_<S3!#VzIc(h07kHBD-3lkzOW@l;V^Mg+^Iti|*?cN@G9h(N-uBuysFpap~O<cM2r<Ksw4L0Rt!!B#6K1@uRv{ZuqEdovAYUV2iVNPKsq#x=GxbD1;50Ga~PGI*Y|vE3bVzSX+J0&NTLHue-a&*>X1T)()F<SbWsGy-Ax^HrO{fkRvPN{u}Up<<cAUR=rj(7U~>5LP+kpufcuJqSHv3oF&2Xf+1(>_pqF`;9qoumWy{|pVY~Az04}+oYz}Zf1c2zNJ^u$P<p~yfiOmJ&`DV<7KfBZu@a$ng;IIcBUCTaQt74QQSC}foufM_+k}&0H(Du_TDepzFY?U?qpX`M14V|4In>g%B`H=2!<Ov~8N|#rdYn?I1Q_|bngJ1@1A{OC93CnXNhBhHI1Ixqkw5fd$<hkXMASevAX6bB1TxehgaCm648Q=u0098%XSD&T#>0R<k1($z;YPwNys{kUbOhkOl0eo<D;ew!xyM7=we<~##8&05U#54?{v<RaF22L1W21_A8<BJh6CPWzyZeP1t+s{(VIyr=6-us{-L&}YosZB*S=7=V23#BPW2)$f(ObYh#FAvjSx~wb`b#%$8`^3Y3FZO5m$Eg9PGkt8m6zKJ2wImnq1=QT`)0r)xmcshyp~*8*`2~3Esw^xN(!_oQnwL#wzRiJ<o&F_hQYZZ)<<87#mw@-@KORkcc3~NPKlR%nFA826al^(C-Aw)ZM_xQk+gp8-dMpvX*sD!i}DJ{a_;4QE>H0i>1Gd%P#XKN<%8k)V6q*?dgeq$1c>*h`jBxD%zNbgo!Yhc?RbbkDLJ1)^2L1@)HK+rx*$jrtdnw(!d}ZE2A)d5TMI#c*I1K1Y9H1Of<dCxp$OTvP!cz{K(q<POi=sgbhU5Zq7_WHsHY{A=KR3({vupm8-e8(fx}!xvN_=dfkfLd_ER+F=@0}tu(nDAV!ZCbt*IV(TiG>uI4u2Kz@c9Xq>1y(FtU*w<M>RFJsJkjsfk5AJrDQD35FRU*+3U+CM9Tx&lED3>cKMhdy@Lf5&RTP*Fwn<S|Xwtt^e(f@Wk1GSNrY}Ls%1|F<$$x$KA_2ehynvHG|OZN`<U}^fL4tfmAEj&`^btw*us?<J|zMmw}liLEEnE;g!D4c^R>iVnKnxS;jeZ_Hy`<UQ-Z7u_Wg;fE9z6hplbmv-X=LkD0Yn>(HP1Nn8~#)n08&zN*CpwWCP@qaKRQx%Mlu=e^3kuQK?&O~-tXbY^KrUIDQVKr|JA-IO1zV$=1|?t%+kspB~0D+$~OP#b*xOxPXbAdL;38<Vu+<|GyBy-+%<XRM`qZ|*YMj+z_i60S-NkZ%>aB!p<Ik)@%F=Sehx5yp_aIg|H#iel^y;Q4S!%O<CFnzz8xZJsN}s!m6{lV2z>FOG%ET%}!EHcUupKGddG<T+!LOgiAm=`v+A3!S#la@oUp+{E-5jK9;mrYSi#F4L77<|P{P`y49`QX9<6JDily=RHCH5n24%MJ9+!Czndjl4m=m%QNUNKfN9~@qsXxJRPL2^-Dxu{~p^;B5B%EUvzzUhg<0WIg>AK;$j;$Ts^LOs!UgnChHv=jx`DyQwP`Ne~|MF==%F6T82&zmsZ`};(C$=p~=j8X4k7-;Uda)YMu?y-zHzc#8G@Qxl38Xu0v&4;qFh-8~%C-qPL4eJIn-mC&=Iw<(>FEII$Z@-t@NA+g>OQB8j4M3tUh6ioPa^WPpJh5TB#u=iT)jh$Y`nGnUj1&L><}jNXqU;FEiUz6%T|sc)j>VWeQz-+@FP3LWc&G`*TEglFJF^{8aTk1|&t4m47uA!6CBfiP|(#TVz057gu0zV!9*1t4)^S%6gvO5fRN`F%gJ@0kbSz^7U%6F9M-7o`Xq3KD)rBN$?FJkZ66&E_vfn+?>KDok+NGY8_x7~eH2w)f$&+u8H_6l)?4rZs*=N<9D$1c0(cpxJk*6ilYj{xD@DgA9~Sf1XliCv=Wye4j6I9c~Oj^km(LHn!|VTRAd$!vXc?hrrCD&G(wYzBXEWM{U{=<ht%9O>k8FZfY%~Nj5Ma!KW18A8hNa(H0<*>}ir3Gf%=w+bd{hhpX*Q;)@T6|B&78JVPsA$QAjJKSOB?{K|cGGKC%_kB%66a97u7DI*^nB{n6%AgM{(a(zSe8e1HWScYqqF76!+EmSC;d>ULa9e<nZ-vN%lIyv3Ns0prR(On=Ewo?|6Fe|aBr{As>Z<zL}$pUgu59k8|?ivc}nWp0C5D(!yJKP<7=n;qSY5v)8u+H~nEas+N;hAig+nTD2{yU%e`aik(2^P$5lYy>qfWTQ=T|n(y-Mp7_qEmYRlzG3~FKB01Q0=u`r&>lT({NlrP)q0M&7ZDPflu=WP-V&O(i)4(2<wq~e7F=?{omR6EWMzmn_ge`d7iNNdmDnr2Ymwp(YFQqWRB=+Q>MR|t&j5SFliXx<C+yDh(s%S(9=Z!TiNrIbF=<9_<8C|Qie3NAX0G!-SJNkkU6<1B|Jz7cPBeqkEgX+?3m*zRk$w&*nuhJjps^`O0M_Q6E-F${Xe`x*F7WY08SopnbwQ%A(TVARL2aqdzgoAm@jhjP14+SpOKWCnDRdG;BE!NWjl56N5W6+;-;S$4?nG(F7y~X{~I4(DV-OjSZ9P-7bO>DnJE|`EKgTTw7XfrTmkH<#XV<Ku#IrfF*ONfQ%#QBVGPG-+%x-)N{Gg&CbA>KwSaTGR9w89;9MoeC&nbn0fpkrP&ify7Ua;CtlKzU%xR5QB}DVh%zGs|z_HcAbJ?bvDXy<%3Oo09we9~E25ZnVT|Z7H4n~*_s;wyMMp%VEOCK5$jpTT(OoIr(4x9J>+;O(?$~dlXT2jN;uF!+frrOA`6oHj+>Q0MKeMvS~I*yesW}NwUQM2&c&tp^tvhr;N_Fu=Y1A~WEb!X&>N2!%DD8W%lS=G^83o=xwCMBbn2LeOY5j-@s)TJ{)(cplz%A6bjY_jBnu#s9kdizqbsYdnbr((kG1$OhNjxC#QRw{8vZGE~CjcUCzNyu7a{iF8(J3=D8jz1aq&84opqQX*_ARpscd4K-3O+33n@4&V-+$W`y&)dji7S@%J<b4C|Hh*%T6eY-@-4yH$Sg@iTp8(~o2lncc_b@jxMSSX=DPQp|TH=#205+?FKs*Y48x70Jbp+$Z)}D#I2OoHC6H;T-`ps7*qU6*YQi2g}j}>w91CK2TX$NDIqZyZ~RIc~F-cAW`5O5(wa$ZQkK6<lBFsQ{e<3hVlXj~y#hmI4Ny$~pbsG6xfVdD2qlpmP>hk!}iHXNRs@Z=Kw@0({%;U2tkL*ilZ#vYYguv-Mn9+EN8QrHy6)gS0N1-@4{i@8Gfz0A#xY<zI`>ZJ&<xP*^n^f(^+@Ycetsxxl=oDrmF<bAXaM+fjDrH<t!2&3Ct{U<BMcF;!c^;i=CE=jn^hB6j+$wry=+D&|t#To?vrf`~&YY+rpCQCjN@dPZ2WVQHf#5640=Dn0dNVevfFsj!K`_ofANHB>@3X`)2JZKYRhJ=pjD<eVnxTniJH}KT5NO#&&rj}teLX5hNB14Fnld#i!ptX?W9$T=Dud=qbcJOEDe5y+TJY*-DJ)vqRb>W0M!!Ld=>zg3Soij<c%*X6(2mH|CQcYl5R~{7ZwZvGJ&SWk|qOGWph*W9MxA9z5)T;2pqw<Zy<2X+H^Z!TZnuum_gQV|9=xTUGdSYinUV)uXf5^ti&`s}U6C*5i3m+z;iH6Sxd<v1#&hjk|tLgpRKFgyOz7VP<dDoP=(qWwPdV+kORngEY%4rj?u*qSeVp4FmWVB{vuE^!r=r$US*t|;g2d178z1`dwV-_2AKXO$K1D5?HVI1EbcWl*+H$PRvsmS-)8(sQF8fe@#kYoc%6^sZGVG367^4l}#<J+;3%0DMM-Y)ap?o(hYmP|y4kDAUdk^nMi-=?es*tEh)CC-jaAt_m;e*$em;IjtU$WkXM#F`%gEJWFKqY%on?X!n$6)3{0+OXC_8NYC-zC-;-d;9bDYZ=CG&=OP2wzpTsYkE#j4p~S>Ye?0ZY_Kpc6M*U7%2pzqr`nv4zgYoU3C_4UX5MI*W1zS3(k@QHF6ea8EfLE9QJYpIivBQS3q|KrF50nyilxgiwi?b68A$<Zq2vlT98rP-l4WN{XYb%pmJm9(yJ1qmQ+@-BQ(nI~<9|s9lqmJ=R#`Y6mA}b<QNX_@!$tC0PS=^bQe+P;j_^hfQD>Ero!a|zxNt|CQVk;-L@&4oBcj$-hMup<@2II2&5*=(MGCA%UD{HQP-N0#J(O~6VvJWEXw?C5Wr&+zkO4Iexf%m~c7I&SUV$k8&MGp7`b&ROotVCSQPFjb=T_dzxp7uxIt*N-No3+^G#(}uMJc@^F&|O@0(}f+FAdHERWG2RL3bl?C_Lp&D{B;6_L;|PvIr0>EX?7%zQ4NX(!G$1k<|tN8nrh-^;t*wC<j!4jl3)0&0RN&{O3}v+dJ1cB6IIK0ghq6N8|a=d(n{SP5_B;t*KPqFe@mL?B<OMK1}yodmUA*VQL|O3*WY)4gvjK6TK`I78sIeMa{<uSZ{X;B5$2hL97x5!<mT$pK%2*75P;^Ky1E8bFA~r3)6dYu%VbJKqRd_hT`I+W2(`Csv-l#CP~a$bfm!{!VV27JBsam5JCze16i=Q+Co!mg=Ez`>83VTf?jhEZQvq&4cc#wDy{28lsv&^Qu~IYDSF8f=xZXhmgAsmMe}I0KHmC$dlblL;$}h}-_MI`S>gsQJp_aP)Q!Hd*n)))k2q5G;9(?>_m24|TbQL4@y+<&KNQt}hC=qI>F6#Xq#A6YOm2hFMuaZAEPstV&2^rk-J+hqh+rKT?HRCLzthA1o#BVZ6LYm^Rzi~Zr!yLTNbc2;_xoa<_j6<JtFGv>6?qVVqrgg64@K5kJxv4G^Gz7QDLA4_KvqFTGo^1t`mMwB5W!pCvP}a^bZlHkA%$3<h4Z%{8q5ygH_CqU2{6e-6esXg90Gqt(wr-B3T6)wL3A3*HyDvofVw{s6Ki<#@&J^o)-vIV11o=1p3c}f<>)xeGQ}7Q`W^HHmXG^u0FPsi&+cBRX6vxCrvRj<?x_DFoQWCib|YCRall4ZEiyRw2B>R~3-$atdVe9(!0w!GMEQD0AWr#P`DyNcFb3npbkot1*~lyx(|iltieA?Z6Po~721salOoCj1*yBtc7Oqglp%b@tT-cB^yl^xEVO}&Xgkto|ZFGh#R#Bnmq5Fhe%BbOJW6$-hTdV1(Dy&KgCnpeO<X$zfZym6(D;T5_I$7+Yz5Q=8l)%n$4Ds;lLhUqfnUmxew~8A_M*!);?OPxbUnGG4bL$8><?&KqUK1Z8VG=t6x#vU2$xCr%hM&fA%P!cfehzq8=Ms-@0ty#v5Y2AnLt4Z;s^!PRdv`T|7_{U7u6UF&Vb>2Shl<Vb(TvK+`g7-?;m>xKDq>PR^wBDedpl3AFqHw6VJE1i5@m3TAh^X!j2lz3vR*rGlsK^M?6oB$Px2rZ(3Zj;rop-2LQ(P9?tac|AkSbw>fA~mxzB;3VFFqU1PSksCqwU*Xyk0YB|Z9rWh9OnbnA5O^O>?ddUc9-&0ak~p{Uo)M||6v_@Tu%<ic`1yOMPPl~aU%q?#3?cDd%azFrr|A93vnpJl23hYS^qCqTPlX8h?U-$<D`zqe~;CZ#VP<AS1R?ztJ40t@`O=FvqYdq~58gvsRI$zMu1%K_5l4|kir#rq8Hhrv*s$0v=|PTrfGLy6H2*{dsBD6p5IwhFe_!NooKVto^?kwl7wakl>8Y<!s4Tk>|wW}dT4`_@)naqI2T9axscl(a_kS<&>R;rthRs{3oIF>SwULVjrgoma+ru?QD=Q!*uhC5RuYnFV79+{B?#0FP^SStw4Uw)$vr919y?E3SBR2iF8J6(1b(bI`H@%TeEY=W6p4D2DW6kZBz=0}e-Z4y_iTD?zb<6Mp4v$H7F2hx!i>r=>!=zu5NN2n@gbF_cnpJaae`8j!}Nh|cq3YY}83vPRhhK&kM;+FM}LhK@v(J)w#>bq~QRvI;T)2fea~I7=jUerR%$gt8eRjPA{L!jABamlg))(i}IfiV}GY74%-vH$Z+U=STC#2Qj&jsu18X`-1pZR_g`d7ju^VZ1wMk`smG<H}YUtFl5!L41E{cZ;6Gf05EP&onVHACW|D79nR_CVFd9hgb}Nu`jZ3Xw3w#bI4!b8aHBOwYCOMd=zYV*E%VA&XOMicjLSuUvEQ7IArcW`aK$BNhy8)v8|ahY0wY=KAcH9PDuj|&ChT@ri>o7f&YDNdpL3U6I2OVEF`#Y%ue)o!{D<8YxIZ?Z%a<nb9N$HKI0Ht#`gUxT!fpfr=PK5NK7BhRF9MIJ!{my;;8ild_;;72gs;c54;bpeoU-H8(l+)u8GQQeAZ_uaI8m2yQFBh4`xYTe%u{l1L(}?~yMs$ZWaP0W3SGHJ;_T!h5A(y9rVq>2SsT24i)!PQvmCt#UKY(YM|&?IC>4v*nvjWI?T6VY$4iPo#)uamOl@jvVpxTr#};j$;^8~Ud3=gvDvTtzHw-3N1g{;NG{@wGc))AG%Yr9zkCp_(OSc@k?oyh%2roTE3U93+Y@v_%>!}H%qgz(!f=Gkt8Owr?k|qkv@of{JS0u-OPnbP*pULM_o=rvqhZN2MS+&uBRK=6Pxp71OaWa(ULG)2x2>SOvl#nGe92kPubT9_GhnINYC~e?|Z?8VmVuE&mTI&6o4cDHgl#=L9{a<8GnUZQZTufIe^jTm=5cE6106iY8h?F-=n@{-7$sA)U-T0Wp+1mM!TCk;%L*b+<F1ytodT?phtQhq&Rex)7a|J5$2p7d#Xq2sSW<w*(K>rr$p=xKQM%Bea-3cOlD3Ci36`1bj;}U%Tgpzb{C9pf7W;A}ETg#8X<^;rSJWVY^PlCRfa&Z3s{t0QS?@=<!Z^UAtJ_;iPfV1)x-j3ZVA`9INp`1AgPr|qb;doRc7I6c1td+e`HKICWOF<Q1<cK;!$Do$NbUT!$Zx@<rBJLLSZ97j1{y$0}Dbdm+;h~RVw>-on_L`Qk7Q$~S@nI^xO9pe|E7kpdkUQYdQAbrSb#YiZL*mcH=$)Q`!A9dvvuR6!)56%d^Ow**asCJO>jVC?mzqlQ7vYEcAiNi0GfKV#hhX?LzL<A3+NMf}F^%)oXjo+=QgJxa>?5({t<_GxPe#gkMTPiA!t-0r6(`>c6A$nAMuprkJY{Iy1n}C&x`zM`#ARh*Tw1VR9;t=f?miHVDRN0%=k~eQ>h5F2#hZkM@|Z9i_PBfR6x4LDH48>X1?NYSc#-jN23>K%U%kOA0mr<7(hWV6B4$PI+=sL`$nr~0=;)VH&8nhdF^LxiuNfeB8b#SnN!c5Dnabr-`W7$1ZFI4u@hvc<%BlTio<-2KHgBtO?VI<6616+hK>64O_m4O}(57cVoT$r6w*=vHc2<Ic2wpB`PF;eWQH3l)rB#62UGSD#$oPE@OPw`7r?E_H(NAvy6GNeWEUV~k(AW&S%W${bT#iV0m}A>R5b9_`S7l+jQ><DiP184dm@0xqNF1y_x*JUrPC1pvfNoN?A*r#}a?9<y=WP`8cF%vaG}H>%WvSjAFjyRAJu_VR_AYI-5}94F$;z+V^?uVdJHn(>t8m;NzG7W?AUzrxeelxO!YKFSuhE~;QCD^ZR5f|=5&qYZF92X@Q0YLr!wo1PrLl#22V&X+9U2(HA#K{6)k9@Fmm{h#z|Xwh!e2w|Ugt#yk%Pt(Q8D(U?%$hO4xHtqkjlxtaOeI{Gr|T=?ipkhs?#5~o{7LwLKr1XC3Gq;`>ix6Na=dObj|WZp$QlWX3D{4wP85A2OPMD8#}H*POxks>i1?|5tB!vqV2_Y6sRaA99z>J^v6hX9;M!}J|KAc37S{#u!Y0Ao_e`-j0usB+s>6bPv(%(=wf3xyq{%(=#?WW1(IT-rtf`wymK?`Jhzo1-&BQ}Dn3K89N?E|XOM5{%at<VO9oHKn4Zv)7Goql#iI`(;mkq6gLC6Wh0I{XfKLbFIc|i;?X+<nOl!|#rdMR`g|`$7m{MM`8|5rfh4zo=I?|OFC2GqDA#riq;OWWl>Fyj0Dj>L_d@X2FFX#afB1T^O@8<Q3Gy~jhG*QlRKFTB6NCB_vb!_kkqRpeusdB)8FH;X!`+Y~7VRawz{Bd0iYlhQ3NU*lgrs??w4SN92aD(zX+F`wRkvXRCa)h!S5Kw)*3B@$)hGsHnq%b^nj=n%GCd0-19&3lLp3zWkH?NrPohnQ_8;aAXE;l?8bQV2XEtb-2sWctZFGEPs_uJEk&>%kguXtW!Q2g==tX9CV9)zNsHe7~5YbK{1SuWU53y=-nZxB1)8@2}eq)yl#j9&*qn<B&cj-!73nK&NewMG|EYM;Ucb^m2zTV|zgS!|I^1Q4D}w`Kr!?gcGNK#6nP9d=IQl?05%^(5;xmAgXNS{ZoarN(4PtGV~dlzhDod#O)*p)dZeLd|UndjPGva!MT;7+aJElv_zLNR{GtWuTuW^!sD7-s)_}gbk)q`i7fBYEhC<tv9cS4QOzFJRxWd2x=Exj?#;9sqKA!(A7dR8=Q+pWMB0e)0&Vy*rhU!Y$Xk#bCGmp!--8sN_pB)WQdgWi;`!u?+hxFtylLk$e#j!Wc~1XFoVE4f@~@@$Nne1zE|N7gze`&9|uO!y==$5$^{O<nxezZy=vKiZV>GczBh~IDTx0ETfLl#PO$BzlM0^229S_;dzmj(dcri!t4na3pnXVllj){<XDwUURvZKJ9+N!qqR%8fVuT^aIMxv*^iRc(dQq*beM89xcG4d`gxGIvI;@BpFr0_cm;(oAJUfa|Z5=7DxwKbK3Rlm;o}MDERY*o?7W7&Lhr(NG9N0PD6N{O(O(bIRWEc~zktc$y=mU9Bo+3fI!YF9Ve;&{=UWMB3lTF9{Kj~n$Wmk$NM_#Y;tb!8IGJEtbG+iM6xq2pT&)@;4tEJ#@1Uz05Vz5DV%f1#Xxn%{yTH=cAYpys>77VfuG*hw*P+-uA=MevERLae89krUE?NM18lE~qz%4DT5YyEPlc#8nO`;wDH(j=LZ*UFJPSTZIpQ#$~{ZhFYxIgZ01WOZ_dUQ`oKPc|e%8I<*QM~Zj@$uMf3Ys<kyB^u)A6NQymCte{s+|05{bg8&B`b6!4X$}fK|48u2P@QuF<3XLZB0a^;m2EPFOKxXj?$P{>Y>{bt{L|(wCg`AQHq*wO#03#e`ZLVJi{|G{*ujiRbKKSTcP9fo<C4;sE}RPZr|M*Kwc_cZSvf%&-%a)#11=5#=4%JlFdH7=KMo(FKDE8`hzB45^^2B!0G7XvJsV!RZVj!;sbIsayw<4qasiKGKfsuJ9t}*!*f7wQn}#0C#jyom966073iq)r<)9Fpp>lubrAzqmc}E8=LN-=H`Fsg!J3Mp4M>eehLGj;`B^bVxlJ;<-bu1pB%*m$xck?uBm=XMVjN7Y}S-05yKT-Xw;&?`cd8VuGi!o9COFJn+P-P$G35gl?t#(CJ+ESGhv~n7EE)qbmRzR*?1(!Q{YKv1{%wy5}7V|%4Ayw?G=U1;kH+M>2e20)k1;(lux_;%NzHR1<IReRHV=h_k2+etx2W&P@J-6TrKzS0V#rj_YPfWRq->zHp<{gZfq<v;Y)u1=~+g2F9S1daTE`)}QFIFskSxk~6j=q)`KQU8W_vE+U_9e^dhC|XZ;oQe@xID==>gjK0vT<9uu=wby2s;s3`6gXjAMKY5w!E<yr)QY6M?;Y?!6>N|u~VW1o;tdsXw0CwD>x-$p2#zbxZ7afak+<>0Iyew*|Uj<@-te5i^5#BQP#uVhJH~r=^*Ho@wCnF@q)LY9Q!MOweD3tuRSlsmY%Z0ULR!otbTBLG6X&xgQ8uH1nO7!8U8eTiJB{spRv{;Co>~z?)LyuaL4#+z#OtU{m{s4i1%WQ+0(mgu`IYBqNMz;Izm*gmHTqtELZH3w)EmE*#<1Xo^0>OAOcfn04;tZ9cmtb>3FA_M`$KF`I?_3iKIJ>*Ab98Yr;}jPI_te2k<aO|7ecvgM;@;HjzF$wUL)b(vGin{X^3iFJZI73re0~^e+C^k0su<P`DEQ@5fR*)M3Rd{{*Mv(BNd>$yi7}T#rR<ZGO2+JD+@atUC2y05P@*p(Wj0FfUX%yWW?OY4QjJTCck-nDW-siaU0k4HM;QmGFb|o^QOmfb>;Cz)E2hbUoCOz}p{Q39ilXPjYhw5nAvY+?K&=%s8rzN}@M8i+Ed4?X;nlXnfrxRjGrUknb*$N>~HS{0bg;s)k3I)IYi(#-8rs22Afkc#11za^>lGi0L{`=HcucxwfKqNG@GnM+1r4$&_|hWUetgG+smp6~{sydbN54XzeM3QmOedioK27s{p?WNwW<n#p$L6768Gw)EMaz4;pNEapcNVNWT!D+gh>Gxdh>;TQ)+KcnrLqWg)Ew8N9fg2ceS)O{*gf0!Dm@xv+j#wq5uy4l7Fc74Aw1jdRC{F}VB!Vm>g<d0(na5>-%1RnP)z4vv*y&XhML<+7{^QR(JtzRf|MC#<)kV)7AFJcq7oSZ^zc4kH7Z;x71+MlHcvAvX!|ox16T07-_UN~%v)Q3*PHNPU~M;MHuF%XK>rKAM4En+b;1H<ib1qrcfV)4ACp=KJK2vvhcq@)(F0&~c?M*NJ0*<2o_E<DUlZXc?03&)AcJz+6M40{B5{u&1Z8-==1)g^p<keo)>3>So7K4Y6jn`Y-!+1Uj^sV%R^hm{`P}ZC15G#L}sSjRYg}P||RLpsE~#3`wG-0@Ltu98sMBeBbsvWxwv7gU9=UWQ$!rZ;<A$=&1r-u$vQg7&!2(5vNyIsUBMgB}Vy*N(_$+GQe(Av9)m)*G59Ploel=8O<;~%*v!PB7aImsyfqEfMm-~pH0qoiV59=3F*%LX&PsNI;YjYj7m8X+Z%7=0Pd*U=348&FrUKQm(-0dcSCghYS<6tv{FX##$WsfJSJISk2`)0RkFVfyq#g6l)3;am|M8O#D6^uKJf{xg|wh&snA|xL0AYrU{LOC#)l`^7^HMqKW9_3f6Xzq2mdVdKoaeY+OYE??C`WcwCotI15U<IL_LIo?f}!;Qz`<_EQ|&V+$|*Evh{dxlfWvhWHZ5_++mRy+Q8{_SgOCqEWoD>%auC6P9nfQe~Q>8&#h_t{+4x^=`K%gHm?g#^lDXdI4q^@A#c(LSpDT7N<BBjqv8Z08ru)X02KJFEK-wg+MUvrB=&rtc+eLZwu<zT&>s$m7ye;TmhOBH0{>FUbuajb=*K2phX<v@#R&z~8ailgP7?M54O|`6LstPNR#NwG=$3kgB89S<;NFxj8<W+cabPvpC)psBBHTFC7L;90&L6>3w0)gvfllyeyPj%>EuFEm=n=}ySCt7Rb5(OWjAWr<#tX4B{-_8U`e@%^f8mEipVXB62^DY#F<^Gm1P7Up_!pGkmcRv%{tVrnMK*25nnZ(c2(5+(SPS(WjwlMieo?PoZuW4<Zt`C!-f9!bzHa-qIJO=YR&PH+gn$p7>-0;BBAgxGo9_OQPjdX!nez$Ljq*J-Wf4SMY?v*CpArVZ*EQ^%#a$nUuSfRwm}h7z9-ohdK4xavH}ttqc-kfi!2@HHvDn}ZY;5$rat5zc1D{wlkY0e0MG7=<3GM6v6K#d%0eV5CWpng(c*kclz2~|z(sqe-5_n~kD`q0<>b7N3tf{^-%uqx#9?L3jyIK(i=T2nW(E;t8!UtAhwC)yWKs=aZZjlc`3b2GA!UhUl!GXm>1RYE3`j-fo2JIn8JwMIJ@X)!mz!0JegN9iG$^dJ9k-&c1t8-kDqLg+1WMqT}DL&S+`s;OYI))uFBN<fC7O-a^9mOKN;l#pegQ#n0AfpZ8MQ~`}B{e8q)CG#UeL1@JBhYSanC4DSR3TlyET+(*m0lX^%qRPZg|2g{<DYiq8sV9t$G6dbuQO@Xg!md<(yil!6u4Fz<Lu^qM%We97^?$I#m*Nx&bDJs5<PdAE}u`tH#q}HG?eY4>;9iegAvaK4+xd1kQ`4%5hVItSu80?U?qqqOFl79mVie9ueC(k2t=%O2IIH$mN!xY7l6}A78wu<?Yj2DYpEoRgOZ^23!3`L{@Tc22F4m@{?PkUp+pun&0j8`GZgJfY_Cgb1HDoiC!JnRO&enlu3o$3Of;H=buWh)mkIxdRoOp?k36>Oy3m`hM9rrqVZaA2q?yMcYYMy`4W2{aNJpE~wYQt)CMh`4m=3%<<DE2waDcTOH)6CTr{gR_w-mKsOpXCZp9|~e3x*{cScSfq4LTv1+B=9dYbO4Ka-krd_fB4YO%K`-FU|v(q&nXk)l;0a*4(F-HLtUqIL>zhR`qGoa^l^DDcIC>Ktwvw{b?6R1@58GgymqMl7U}5MNd0#zIaJ{Y`I^#3PaInk5H3aTqc+E6xh%%II?MHvkG(z?y?yJ*>?h5_ae+N^yvHUh*MfP$^50wY9HdXd)yWRUwYbI@+%CK>>rzBYL0q7DHQNSblv~QWE<~%NP?Mj3?23MGKwO8faM#LB{k9vmN42XT?A}_RlpRV#spL989%yIKrNiX;ws>;uSchq15)S0|A`?oLVCOo#>HZzmi53iA$i)3OYzF&FqXSJd$1*a5>IWoQnv<lI<~>^KP`O%2s(T3677u;>3X8&YQb%dEpO(ReibP#hy?uGo(1gelnx;G%id3p7!UolLT4;#^0rBJ-nt{mz0?dqIj7R^-N~lBiD2TW6|R$!Os7P-ral$T$f2OZ3|vjp9tVLD{R|Fm)6$9E)FaG>BC!63`IF8r{L3wCmT5&ZX#?kjn4b1}iO()f;|A{f3sbEaeVK_a(J-u_hI>N^yw;ZVvOB7!XlGivZn)8VjF`RSkAN5^nWXMDl31qmHSZNKw8mIaU#<sJCyGx}|AZO~o!a9#2axW;cOp{S`anu7dR#Ee2NnuCk8jjMX~s{4RRrL?B|-#1nF;DnC;aqVi;7|&p0eyMeWrj_evWQis5%oYjg5(T1;+M`a)8~It_o(D;x;I$O-5FOMyr5%m_VUs+)sS0#zj)W<K>u?6OdA4`4Dmf8$U(x56?SDEB%U1?kE?fz-66qSxT`?84%5)ml0Zu2Kr@l-41RHG5{)$c|auCQ@29U004$9HH__#reRoUg51hC{8F7UXw9rIS^C(eNB^L^ZRqDg|6xBHe$*Ya;oaI+byk-eDX@kVfJZ)}R3&RJ4V?h`!cmiuW0YL}aYU*}Y1$;Q&rA@64N6xeZ!pF$jNl*_okm^}9YW>kS-m{zQzd+DPF@(ocJz!*34)_s>ZhML0uX#tms9mO`dsX(`l`gts-uOAJ19}>5u7g%ca^%qXhsMbGA@gPyuNP2&OU|!J&xNxvOdU%D#+`zB>6JpUob(&=!4VJaEkg-G4AggI&N1f357$gCxqN0%}aD~zO&zXh11MZ>|2NJ#4yDGFhy<4F5n3-PGQ1%@<tT4tNZy@Wvzmd@Rw-_Gk%VN%}rS&JEO<Auq3*b(B{g_Zx;@eHJ?+CQC|<CEq4`{Btw=0EbsLD#eWO2VeS=yt>nA?48r324Mf{u9#w20Z~gYp&p?iwmzdo^hefjb=9V=4a#8p_=@R6p($IbqC6IaIHd?S%`OHHPPWO@x^-{tt$*+uh>Q7Dvrv5XR@Qda<4_d4({}F&Cb$(9|VBo9DJKXL)7|+Dcy5FEkwq>xYumHP-i1;?A$9I{*ptA`xFDZ24UlIO8=swJptJpGZ4$=k`5*+Zr5o}VAXLvW$i7=qbvV7Cw{v9%d9h)tBw~@Y1>?peb$u1?WLXt}r+?#4^(rWxKajO7@Jh;K^LHo0bdmaL(n)tB|%dan#74LGFY~gL9bG1=ov2q@kP@UaCwv#xb|JP_K$8Ckt(g>Guv(yuupN^90NaVKU-JOvAOXnTEIYw-Lo){z`qr!YxYI1rh1WkY8^x~VQflRZ%CSHhhF#h7205!O;?vFGW=0-5$N6>m9)y2?_!Q;O@_@b6B*j1GE=8)xR1OPN=0@(EaGZ-_u%CuDAWTDAV@7lhM7qZWX!aKf%UKFVh4{INUeK3dMfER1W_pqfcJw|1B4sm6U)Gwr2S^264Zo?I{-%NBn*z~~V0WG8`JN|kKIl2sCt(a<=i7pD$5yxG9)R9tcQyVm#o}V*cwCbme$<!d~isIeP*SR(y@C#xD=J2)ks#UZ*B`puEbRK}I^v&3~#WE@U>21MRs{f(PWY%J*7X-5dr^arjS|ChDm!ew(S$c<pkHus+%8z--b(nabHlam4WC+}jUQm^jduJ39Nl^KXUzc_tNfu8q`9jKE-&&&(^h${v=I)RlS{+u~;RAp!0Al_>ws*;$ZDEp|M0Mj49wEhILVT4`v}+V5!COmKE|~PhQZin2-|mH2=N6;jx-3Y{<3U)Tdb9Sfwuk2DEHD{O>t3F~QY{#0+Ylc{#km6%@IoxmGZTdC5o_VewcbLVORjrM>?}EyFj18cs)5TP{TnYjb9f!}qAJ|5xObR+slY}b*9k_86pR|D>sE~=oS%^#_4Kb5I#mWp>eRE9BES7V=KhgxAw$9aVN#=5_PuHYgLidzEIMy=Y(e-jqy1(cUAxiu2LuA46o4?6%zE&O2MjV+&?TANUpP`gDl>sF32KCiOMd6N$b@2oP{+TD0&T=gZSy=Mnt<|#^mRYL)ziNjH>3ncoVAz$K<N?oL>C=f$JRS;Q_-`Nkw1Z8$tHI*ouV)Z%jcBD#o!aiD%$he1Lf41l*l-ZWU7Zo6=J;a0$tLnyC<ppji)DthU(e6gt&9vWg3FwdZU`u5V{Ya7!@=kgC^n4ZPo@42G``tSq^duL^w}pc5c5b^pGK^>M~&Df^YKd%GT?9Xhlv$3?&d+_cjQ!_%6o7bcpjJnQL^lu`beqc@8#)p*AAc0I61wv&{}M-UPzErA4gXGhOJTOui2g)s0PdX0TDC5+=EOw--Z$I0ATg1UUMYG@0_*%&mQ!BVVRh4+3K8e<LM?uQN+VY%p|00T^0Hiv_e~U(dtu->edsO%~Fs8zKA^lOPD8bG7WlN+{_fgk-T7Pt24E-O|W@cAMUdkYuT~qroNA^;7Jx#>|?72}Q#r_#Sd8i_HHD{~6{9%sMdM5&f@UcC9@X#RCZ~)zUJpuzk$)43h{KSq$yXB(8QRJhf!_DAI8`)B0RfloB1q9}<XyVTJ8WVu*ZcQan8Lv@7fSd*)-{^AS7i@q>?gfFV^JBE26KW<`rfcESZ&ojQ0j7?{X3MN#_lPx~XF&Zqd0qOQk1@!vmVxXLNI==mldjxA`gxMICO2NyJyD(gNABe;yB;H{QdbZn{!sqbfFOSC8z>BlRvGnDOvMSqvAamwlxTV#<IwmBPMVH<s&dYptbOfS&Dc8onTej_kHAG+%soFw2TWHK*_HQ7*aq^Zl6HMJ7#`(TQSHbId${BR?5RhEa|FgF-ut^09~ScAQ!L>+>bvH+fAyLh-ZunShR3%y?&;2%~WOb9%B#uQ2dNBe_1(|g`D;c5p#)5_%*DsCNpJpuD<QxO0`Su6War1WlEA!xmwGea#OC8B+kINX<Q3B};0RnPc#)*IZ_K{v#vJw(QjqjD&~gRMyX-z0}h(P&Un!8~>u2Eo_35XE8eXVVen^f>SS-CHT&x7)v2<h75jThU`CQtmH_%uMi7`TrcgCF3!iAmmEML9y-bsOk+zGTBZ^AE&N5-3b@Rj($z0%K6T@Zn2}T0B`Hr`YpuLr4Iqq0r)z*#wcX|ARb61gC+=AEo8)f5C)_r=mra$#2dR|!j?R=+a$d$cvKx#KKSzj?|I`QO^|3SWbI^o!M)<=76v1!d>vzHm#DaA2wgV026@udqY|JBI#tgm3^L_yTGzg@fZ*ZmvZ$J&S>#Ls0|c;^a2w(yqp>I$b1{qMzOEzu+yXwe%`n~+D_lzGVV{|2^9Sm-a$X=jDJ=+MbfUytUD2h$^$qnC+G3Qrz-8K0#TI=RTZIQVjc6qw|5!6;62?v_wbd$oeTLE9cB8{eDu1iWFr@lzLzJRfVv;^MRCk#F^i-{b8!c8lbtFXPvKDL;w-_O?MTHdP)TkN`j@IEgfl-;T=kus`KKwy}s`BCeY%IyvX{bNT$sSJBp%1_fFfj3*Gy~?u2gD(7S^HNDQBLvrwH5z5+^*s}^)5^_iLI@g&GA&#0zoSpIJ>7|q-J|eU=6J-+j@wkp(+WhJXTuogC*$_X4@)lke5T|P*sGugpZM;J_(zd`{t!j`C5VY`YCj>O_h>JED!Q?;m;XU`;IiiIK@MZvXYo+0)f)O=)Z+cs$==(MIu!B1vndn@=G)1(*%Ux;|)YQE@8(PFGBJEgm=Ch$ojyj*&NTgY6ml2^|$=FN_i?_L8|vzz5d%e))VDQUa6o&7UG$%oAR0_ht+1ytp_}3F>Yw|9F;u&*W;T|uK03ahw%Z#Y#1yZf>pR(Z<|6^P{5WTqb^f072W%ZZoK^rxUr1i^QaW48d5em?VXwn{=mQ=t*_k02m80vKI=LLk*FoePcZW@(_WSr$8-v0WeFLupf+~{W{uK<2w)>arVBd?XGtrf02qhyI?8@+!uLBWYfUrJ&?CdLRHKlCf#b7rC;)~9_#6JjS~q==jz}?f)32T0U$6}yjgm^^$9A{T7gorTI>0r$#@jY%&U#nrkx^k$R(POF=O{!YIUe^hns79zTups5zes1}l_fUk@b^t^`<A*++}^48n5VkyhyiPN;noYyV0sqkRn<0xtxtZHBr@q`4LHU@5d<8_8t_tu<fs|e=tI;_9ItW$9RMw=%NO7-9JlkYV-&}8c6rkJ9IcXEqsq+&@r__IavrF8RScdz8-e59^}krQ>|kT4A%iAiOGx9ee4neATTE>*u=RL6vCq=;-FiI)(v@*H34emoJX!k%wv<@v|4;x)W%Vj+SvF8)h6zgfwH=e(E8%G5y?`;F6r~yGHvdCAO<=O2dy*v}sr5XC=%XH%N-L|!IT5l4>olxrJIBbAJ>qH`e)RA7dW8*;T{5}tuem8+xus9;iM6w8J<+g?bYqX-$98KZOmN^rLF6})jUMKU0Q4OwgDLFj@IXzMx(5B49=6)ABaw|bcsURVfZ$LrsmWOe(fj;mXypWq{9*t|P@UuYlKi=j^mOLBzTmS?h8iU#lH2O*K08cYQjo^yoJiKPqrqz6aGK~tNdqeFbup}g*AXhIdettWq?1eNJtIB02w;8`4X|fel%2Xhu*I>Bntcac8f;|v2N7!&{645khK@_e!od|bJ4ueB&xh179d-wGyz}d7<2vmYu^<<Q>detlvsc#Bj6D3wv;O!%v`lUcZdLZ64R2Ub!uNWduDA{gqwY=BE>m208*d6Wc)+yJXVt+5rM`AVIT??6QCCVb4&V-Ig2}Qu%$JNHf<f%6xJ1wnG65kM18}e`P6D7=vj36jDxvXV(^!G@&^#T7SV$*z14(>K58TS1L@zfEt%k1#-VOvmII3bOk_Y52g6;O@DwDMJ{1;ZVDCj$Ln<>pyC?lRvWuwE<q3Bw*xu8W*kK7CC2)Q8oGZmzHA9F0EGEz`2EQUW${xO)$5Ip;W<5Eaekkj>v6`}HoOU{LmY{?RFfV7i9wy0GNL4f;Z%r%4;0NQqwjiX{!h!^8pu)^0%@0JE34!;@@*)B+$M0h_sN-8Ulp}_9+-2@7K9!dRXFOVwSh`V}&oy;ii6rsOtGtiexbDuFWYCrL9ZY(vOnTtW1813sy=oP6#b2!<58OK)kTf_|0iUIU^T(5CXixeEft3CPg-5!*%n98%gl(s^A@0<~zV;r5*vb-*C<Mi>$6|#%lr_fAH@E+wmO7GpHJq`wJaP)Inwi&(P2KN%f)tSx!@v+*6fiA?ZNptEP&AO(D^?P)=>_*rpnfyl;kbMLpl5~~V!@cSfa|KP-L`yfzbRV+ebe$c?KYc6sBrGR3H>Qh$>t0~pekSQGRO#}>%H%2vAf7rj{7NPG_3-Kj`Z3g8Ms&Lha6ax>ap8zv>vIu988)Bpas$3*>E3u~22maCNpwBo6<{8pr!9zUgP-2w8Y{IjsiO{nJzZBqmj$Pgk<-L7U^jV<s>)Cf6|HOedO6ljb0X+?eW$sp?uW$|&<AOSx6qHpiU^%m<y-l-Q{41J{8xb>k?htlOdq?DfQVBD9*TRcx3*y!y!*(@N{sjVyKaM0qxQ~XuxnZ4Hg$%X?7VH3+cxPSYl5vVXE~_0nj>CptsY3ti!}dK4(~&=TsS{w$5(Kb=viU|bI+b7)T`yNC%(n6{#X%4p+|{#l^q?Wfl*Q(L>Vtx#)p*;wMVYo)swEtE~hjSeH`9oIOmgbV+Bvm$4W7T3wyYIrxkMr0CBWO9k$eRKwu-SPQghi8lxIsZ~bh-f4H_|g|1cVGtJ4_6@z<<4)l9I_mR-^{UrM{xto)c3S=)pyWzitJbMVq9g)dU2W<wDi2eam1cpa&K#7^`xW{%1eQoKI{4NF$&i}kj0eExhl}Z?#qmGn?LSQ!{Q*==;_AxHNLbyy<3!^eK9%sn_b|9m0Da@@Lpn(=3aH<5RD%M{#u6v}iQqF~z0^(@`;9u}A`c6U;QzcOz=X>qa?fG_|*~<8e;j)y?`>Dfq!MI<a;v71tK^+8hr(H+b^BskJ<rp1;bY~luv+-<`skx%H`lRb?YX5?Ci7VD~hbIS1($*uhV^u)6C_E{-Ltd^cJ!xXQC)769D#wyyn3h_tm9FoZP3}KdPM3J(l@BBiL-m8j%w6H%y&BS(-Y&h&>h!8kzb`hA0f2KkFv5G+tqoisbt}>up2SSI)c!`+*qJWfn!!REy~gqJ3-71pvVFe0p58y$ht%-uXgc?qWtcB+?{;CLUYuqbVUE>g#15-!Dr(Ov<L}pN6snk*pwXF_@y<=IPI=v|?&Rt<iAB<@UW&0(qi$g&G&+<T46x(`WZ>*;>yC>2pUm@4R%3cq&u#>4@$SJdb=RAOd)!!@Gkc<jTvv&Tp8|8A6;s6l?JMVkS_y;yoWwj5Dj)S`#KCVaSkfB43JRicwlDUg?o$mAI?Oj69z=4kv^v<By}T~F)uip5Us$Rn2}(0(LL1(I=%+7)t?u$?3+!~{$P@|roLN$2PD^YH$H5kx4D<gukr4n2-F)NwzQe?`oxjnX%}*D6aCqmY{l7T4N+y8U1-nUDJrkmVat=x5II-<NG(3pePC4J8NiZ(mwP=Xgp4RuuUPrJmb_j~EJri>Jx8Oj%?tTA-PP<1R(+0&?lb5$?yP&qi4`MP`JVGe7O<|S?HLxNWwADFzebe<CX9FSwz|qJ=z4EtL)@Ue1T)TwoQy{SyOKgTcjAnCNSGG^V($=WWNU^4mfxX5~ROqQDq2(5Ik*Wd|;mD#DBTid^xp%A698)*ZDi~0y8+BcyP<$cTPj(=sj5IxQ=Bl$Xg7fUsQaElk976#ZcPNw{nQdu)`s=azZkl)Hw#I5S;aUp08Hj|JZfX{a13PdLgJX@;i<fMyF&?X!3aWT7=YW01HA0giK&GK=u3Da8vr0+<bE}kq-DJn{ov4Re0fOH33EEgDpt|L2ha1`;j*)KLlvsq+TbibD^2pnQieuh)Iz5~rA8C1D%ndQd`IXL+5w85Opsi@7nbv+VC~gJ(Za%9vfQWds1(W4$N}J&%IhsMo-nm1*I|%q$veC$<9-f2L_!MtH>8AcCA26R!*HPQ338tmCSxD-I4ZN9C)Rx(i?)rt<NE~~{0fN?&qppT&1fW<t1Q+2*JuV`5SFLvP1#>hBeG_PM5xjT0b*zP<E1>y2-jwllS;(syVI5g;*f$E~1?Y+k$F8lQGrPVggO_@TGJ*-Y<@&!ATagcO(Pw3pPl(|=GJoxyE>K+`gB@k+=bPY3@4f5GU0Sm7tL%Lr{;ubPs1Fkig^9l)fW{1e^*nI0SI8GhuRIVledm2}mw}%Xl=rbM_vVngnfs*Q<WJW{uDF%dEOV_CA|a0dRo0i`o{J}5>o|cQjST~da!sSNwYya;WQfdIM<djD58#y0)e)1fw)z87bvg2T;{L3mh!*f9Z!UL>`VeK$o4k%y*0+&*5JN{sW4Ld=b>f>;1zK>!Q>+m@C^4<j@A_jk8}>Ry8>F!Nf=oA=q04rX_Su0(*$c2P*Q?uf)KV6XAk1d8;sYe4XKMT(AO>yp2Dl6>K79>|STtj}3LVy{Rg=Z$dYd0=n_Hc&oAcL;s2%EP0No&6b<|J32hYybPpo}7c14v>3M*A5&Zg8f)_;06B%wyZ6{SvazC20}@&wla+mx7B_g;Bb?OMI!=!ojJ{l5?|G~td?hZz)pkmU*R$jX~A$=^ssmyWVM4G;XI86yhTq<b8;Av6+Wc*P)<vH3*p%2)|rE1%xNC`-<gamh=^OE;P!;%?=1*(>}OZ?_}hZwoP&=`!J9&ADE-Dq49V(<zYOlG3E{DQNKqd5ZIwv4LMDnJ~vB{guXY5AKIE@==D{I%tvG0!gW#t^lLupvM>ya7)nyjc7fpJ+aEfLp(~y{c?X338Fntpti)l>>$<JEaZ=jbXRtvkq?6Ta8g;{0V9lZ5W#zl4;4^Ulp;pv4)v=A<QOv2-f7nRj!BQbOBmvyM}G<YCinelM=>4d5Fwt&`rrH!fX6EXDq$)l2<DQb?$y7-6&05xjmNXa(KDJB67!*~2A6yxv8h8Z>1F?(k{zgO`ncS*r-z{~0rjTjUYS-X3mo%B23+#;;Nn(>%?dRe+$+dssVEh+J5<D30YsrS2R2ZtH1knjR_@@ZHu)ZBt6gr3n27M%N>HqFk!|7)!DVYx-1*At<d#}Ee)_CYij%touy)`hZmI*+^H9v5&@E9q6F#81|1us&0qgVOjVP5eDX45&tLG%`9lYnzn<V;s{z_D{oGKV?OLDN$Y{?ncgpEf^^!Id*LEMsZE;&~fpe?4V@aNlglkP(F{Rbbl`ovyT>q7L`+&6b#I^q}Sb2XP%(#G6HVLjbKX*QlH?1fBQacR3!>j}MIKqH#-$*aX3=_5i{sEJQJxdM2rCEKex7Do`4530hjG9eYj_QS`n>7GG*wU_vH8BSQ5-h~Xs4oBF~Oi!=QzqzNEy1;uXg`yM5)f^EK=FC5?5E)+vSZ`WTz&;uaD%I}!BuykLZHv$0O6KYc{EVbofItNF0os(9M)LKY@M~zx{-`y}gKYW?ymTGD=R>V=k2ZA3WU)q!;+ysbMEf5xSk43y3F=vAPwhdDj2tF3{IG0R!#yGblyB)^z}zc2Xk8G!poVdlmr*kg#TRJhcGwuBq*_}oYd``7Z}y~wjd;r8P|R!}iQ{*nCXk-se;8&t@Iujn<N_HbR;y>dlI?sMgNWC*EK-_4<CLD-G4qLu!Zv-_syP@78;}yHXn5Fe-Wo+~=Jhlb3XiLqSNU^4FjKz8*n``RtNgF5`aRC1U@&{`O`wP_`YBl-wzh33xpUSLqEcW>jr`dxAI|sWv<XD0TVTn!qR*r(BZ*+tq-F+t&8bV&oKFR=kd&6ww`6d$_}Jy63OvDcbLEf`Y{Hw#LFp2bx{#sLHW&qf`Nwo^iHEW1$dm-;M9??!cy1mMI?u}3u2qL6EmK9f^*2C>Cg3;}f_SNLTVR(a6b~U|5uXfNU%Jtlrm|(BrcyA-lr$+o=Kqn;aa&M1ygbhM^VOoTe62XfEXm)!t=cCd5QbB*tA^xvBx)b}s9i1n2?xD(VS132K*S34=3X=`!UB}Ih-$Xnizfo;rJgC{LVR#L{~7&RPX;Bbq{-t8J?~7<9#Z{Adc^Hte%-hTsW}tRT&3?zA3l7)0qgkGp(vEBX)Oc&h6gP;7Zkll-S&ca{R(Kh{6%}3+<55YqaMiDi0);p(IZUNF%7oHp$YUQ&flU1l&d#dF0DvKiQQPnnCjZOq{l$nkU-JI#uDTZxL?7s5e-I^CbAw<QO_uHxFi=a&X?Z5(-gP*s>p@GP5D8!kiIJw=C~Uys_jI8$u2xSwq<LJS$3G4{y0*%<?0rrQroY}{Zfm6+Q$-xO3!|Jhl}MAfvM4`wo&pWT7>{Iej)k&%GyjcLAH<kew>dB0PP-d>H0a;)cX$_Jb-MFrO@vsgUY(CbO7_b=TX6*T1R6jr19&BCw3h@!-pETWgiaGiy@WOmlQZ#dt9v;g+vply(9E;nnJWX8OfgIaMn=je!*-M7wJO1u9a;!KCPt=9w%(?fdOIc9c7u%PUd)6fKvt|^MT;})p+R?E9}DH+fK+87m!0!GCyXO0gV!oU{(HKM6Xi#t#H+5Oe5!s>7Zku^hQ$+kI>)Pr`yLnV_AF$pGfU4$uK+7MdtQgGf#_9N%$voT@~e^VCTV^U>1|<E#~2Np78R%I=aZr)>akTI)<fM%wZcEI8UAw0sKokm0)X$w_*EY3SWm4bG^KLGz4hA>{1jp>f!N;iplnw2QufVRw>H_7+Xe6p8)}0C}cje#qKY$feFi8;tFckBNaR1DshZ+hcUo=H8VScuo%KViVP_w2GSQsY@EskKSP|c2S$8@ZG=Dn@gn1g`L4Oh*z?_sdz>U+WXhd6$+E~*F3C=>`=A3{?7|4VDptXCWMC-r;h{Yc6eEp?5t)L9MB2!9fNDzBs+FjPYeLP5!YS_yW75$7f;i=tN{ZFzw-V!=k~a+T4S^pHTK1sOesFtgDRZvV5eZdG6TOYpe7QgCxp+**zlq}=%8l}Su-W95a4g<~=@@SW1D}`!!<{=C5lzI~EaIF}(wQSR3_E9+Mt*67LMIa#8uGM7XR~(z%vUfh<bNziy+QVJ^va--kJ|+bQkzM`<eWP!0mi%TLTT#Wve-P;GNEQWVybQ@7FpO|7|t0dP|J;=LWg<Dk4JB!6C>F*Lx7CC6U!#NBdC|377@s(LhKD*#l$}kviRmT?6N{;6^_;*oFd$n)`shdR||%BrCQ)`+VkEtBy@rwE!5r^>IXFTt+pyek~h!62^6Ma0%|R^b}f};5kic|5)B#F{HrPfdlkSP?zn}zpPJ)w=2HVM`-$BY6b?MN(<0Sy`pXf?k>+f(>WQhQv_htk;O3_GB0C^ISMe@?r#_#)KunNHF^^nBoU7tw(`S;GhYdT+*tBc^veP~VKN0{;Ha|hATrvj~viNhMS;Ug>bR4-Qg`yrMOi-A}>Y~Qg+bLDX<gpvHKlrta-}Fp!36s%Q+rNKrvY4h1%AZ!j{oP#aJXQ?AH67!4sv<Uoal|pJ9tzm1gcE<1OL4-nbPMN}xq}FD=(h}Q4Yq^GUAN<hS}978>rtV6X2Pf^rw6Nf2R_4FaA`Q@LVZ`Zs`yR%Jy-Zl3MKt)Wvl4Ur1Nf<oC(zql9Zm{8of0h{M$W1v1+)RvV}4vQU^G=Zb5?9_?JQ@(5q%7hB<!UOJekM#GHWxneX@vk9Hf|Br}Q*%m$O)zU<3US`POZO1#4x5;mCr3$%t8%*N-kI!*|}eRJr64w+-AIW4`QyEFwlsRxr$!<Gv7RlEd*E&>V=eJnaKhd4PYEGZ}`C_u-AQ{W$?h3c%>8e8f%ioZd}=ltG8dE-=Dvj7AjnVFfHvi~NV(4O<>qyPcs1jYie0^9-*`NZum#mugugJRy6P<WSI6%|Y3;BfAN(%@)B00&3(Afn;ny191ZwyQG-1+igt4vuv$UlX09u?Hj3#7H;R+9dGG4e#0Vh_F_zhHA?=dtu-63-1;$%kNQ!N_REY3$%K5q(Y`lqMqsNOSv{<$gW);J7tgT!&yWY@pwMVxZ#C_#q6GqTyzpu8?Rj)P4s$q`kmW|kQ=xmX{ZyL5)dMw%8i8^>o!(KMn;CxcQ~y8<?1ruPIc5@vrb3zWFqr+Kpy{#0AXD?1u9I4q6iQU7>WR*!Nvg_BuZf-I-IsCVKTA|9vMO=y>=eGh)u{n7`Wk*8wbN$>w((GrGrg?B=-R+%yS=-_JI(lA%vOGN8)4ip(<F2qKyp((E<x21hdot5El+18x#iyS?@uE1QDi!2IjL^7F^I^1tf@UHVS(qm4L;?a=aiQp^*`VV4{wWrJ8ah=F{-5<u4Erjf)4Sc_XT);9~&|j7CV~$b%`#MnMSY^&a}7pSHXD>E$otHB|Sup06b~U;jLJ#MTb`uNRyC@oD<)`nT3y&WD@+?A}r_6ED@>yJ<829e$^K!+c!!ytd81@$<Pew%vuf*r~ewu8y7Gw7+$tCU!eier~;17c<@Q`qTZ_F`JvOJ+*OD$2>$w&coK<c$X1<F%kdrE-zi%nNwS;rynxnp?kj~vtrxkJl1Xdn=Sc0TejoEhMwrVm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`YmU~m1gbE8#&~UNfAUP<yCbzzGSn45HTlHEu@<k3C4uT+}2qJ^23mI#(&`F79_qOP|*R(ee3@jNm8w(l}HYOE~DFBD)r=KY0^wXorVX2M?78pz$$wV7-9;P@X2TVYAQ53-$Uj(6o#sCQ#P*hM*q={r<5Gov`zN=U&yX`l_f&>T^0jdm{I+@1FjDPL2g<GF<-_f}9b=j`BoNryXStC?qR=tqkJqSg%ks}X{(4p3Mdn@s}+Z%K9rKcb=beE(gZ@b6yv==j(FLH21tNG;j7RTzlut8U@%)2MY*57S0-l6jm8WKn``e3@+td+!e_@LDyN+|{A*vN_96sB}`e(0WNk~T)1s4wz0Clf8VJG}|lyzyG^nt*CyUn=!fnO<+=b5;M2-_Zlocn%H<T54&p2Rb%(fU_By5*S(m8jiMmB5O59#_)2}kk{U+_EIWWbrX?Y{jCRDpUL{}XjUnNFq&|2AuARNMd6*&2ag+Uo19E}?Kf+d$r_Wj_3gNp%<twzsWPEnC&SRFW?^hDLby8=#|P@V%iFNNNys=rLw1{=9gkw6;ACAXd9EH5L@X$9?x339=6PbyYxdL3Jjl215M-XirSKZM&nSIes(HqR8QMJuCGJGyx4iax>e6J=2|l-#NhwOX)_D0)t)`15eGwh2KUya~R4;3n`B{W*aSN2rCi8T%jXFntxtYY1?aI5~cb3Zd_PF=2E0bOZW@;0jphknb)M+&OmA@!d$xUqi#$K(d4J*C-_@h4UeA+8_p7fTV60PM;XgJvLX{?XOd*0g$Emf!ZWukPv+|hud37S^j&BYM~itqck_Kv>N{!(VimxtXvo5aitt;T<jhQl&M?k57_)v*%#SQH{EV_h(kh(b2-F1K@icmO@L4PzS&8XTgFiwU(d5j25uP$u(483_q?hJhH-+8lrqLL!QY%~^&zc2U!1n+B2QppZQfgu8n{ptZ<KEM8t<)_V9p-No$Njut485-bOnY?pU&7PA!OuJQbXh|w3xAz^T;Ss~NQMZ<-V6(Im|5p8xKuTQ6(w0)l1wssL@7U<<mX^ZSWHJEx?k%mvQF4y)YqwpL$#3(Qd=s-LdK@*Sy3P4=HdOOw2Ev4(VrReeUuBi1?Pa?XkC_|LtfMiHkZzY2+4j>VnZzq8fs;#?c57!<$x62)8W@PxfZsx62>X+(i6PoW~C|6%c2jb$PB2qwPLBzoTl?cVb!@_9Z2t)NQHb|5%ea08!sECS|)0DD;7EH!I%uQ#MP!&VPEv}X1T#b+8={+C-BB|TmTL~>!6UzYI@`rU2=)p)LY?sv{+-PAO?k*1F0s(^vB8n<J`H3_8N~&(*=G~2bvP>o_waKOLilcOYQ{%K`g{9u-Nlq$xMJu}xanU*@b^@fKM8u)}+n*yP*{H{fBBkG7Me@nohD(?KldGsapI#e>+3C5nfiQy-E0^sd%heJQ*Xr8VJAv_37%|}CGeY5CM1CwYFLwOLZ{4VqZoZ}(!CtB9h{;rawY_R9<7h5qmiITc^h`bqC*uYF+{Vb%X%|&-%GNm1icU1t<9XpYs+2^Xbnr=uM4>XqF;pc<2~3_PYm`8$Bw;0`ePyet_b>vL+b}}n(NMl)H`!)Rg{8I`vy7+(BCR${tdsv_DPCD=lfoe(lE1XmM4Bp%*&pBXJ?SR>l+uJN60`J^R7*F@zU%bwElHCmoh6i~`Cy)0c1&-*hd0+JD(3rJSC^}5^j&-~tbGpUGyXx2>8_02>zH*}O>gf%6`vupvwJqI41a8?cgjzl8xx4fMMEX7h4dgyq!(=@E)(CJF^aK}bbX5M>neYH_adq%m{d?$Dh(zS3Md*#m5N0J3yVsF355d-iv$c3Oc;0|fJj8DJfKK0v5*8<uwbgF1Rz;R0X$G7Xh1-NhyVgqP*_AHiU$!04=5a1NDwAc0tOZZR3;P>MH(Pdaj+V2pn{^pV!?uGfJsC_g)Nvw0C<oh6b&L$q~f3=f&Mb>X8!Gt%(^bR0?+x<vGXGMcqG{Qx*zxN?vzO@Z^aj4Kb&}i=`1k<TJ{`NA+@s+@zfhPY<4YCrYD)B?ma3%nf7RwPLz_5E1~WuCm;xuN-YKn1`I2sex>_U>XHZgq<8zVUSobXOoXysT8rk!K^qyy$z<Yue9kw*?`R<Rh%YMN$|nOi2u~AwQlg=rZTDb=T1_WB1C#+Xp%Rh|x)>GVtm(i!N|?+T(3_v<a;EEKc8@2hsp^YZ-tw?<D#$ZI0`@U7Pd;V;u6iuZV?*`(jNx&(r=?<3<j>1Y|A!7*Ri&CCkiC=e$lLS2=ceB9Ak1rsp3G0??X7K{*>>?WOr1PR$(p$y*CF3)5}!xy-C?_0iCf7QTCXtgQ>M)I2Lg4exxD|O_heRcJY1Q6)?e~2>Pa4@x76w99!GUBto2`>r)e$u>czZIu5bCMzV=WpB4dw=ASHniKnZ99<gz{@Iy}<gK<TpFO^FEIu=S(sI`doHepX7xM2A)@H&bWVM_*LQt(JE<d&#(%IO$#Zk|%DhYf)|TeS1&Tt&b0A_nr?)L&_R6KI`_1`Ffgl&v-0bBU!heU7!6oAu4Xjtd=tU`6WgPEK9q(r{8VDv|u)}M`f?un3}2k%BoBg-MM6zlBtUs@zf0T?KIb(tMUxSTo|EVwEMh0VM}JAuikdf^sd`ND&zF=<>M2%Umh8cZRTdy%>7lRwz|f-?NjGYZQCTJ^me)~<f<X-uJX3~G%1DqHT*QxUh6OJ_a&x3Z)F-AyZPk&%e5t%Yo>^(R3br}9ijxkrRw%ETHsT9KZbdC5x>w68MKy!rPrFvdfJP-tDX8_g>|?re_ufH`7N|d7c!?d4VQ?h<aA24wJQJwLC^u?PyiSjlgY#Zc{CnS13B#*1VRdx%TMI9I3>_DP)Iog2_Xan0}wz606+l9ty)g)#^=e&2Her>F4U__uR6uThL14UGgyMit`c~@4c$%#n3R47LO>>n7z7RI#~yX=S2aYlRlJRu?*DLpphjY&9XsdQtNKMFWrGkoDY-LZmg|<{hdF#~m_uvc8LMyNF+VM%pT@;~CP(X0ZyM7jT|`Z^Q3f&{ziNREDK=7q#yhtT2F}gb>mukVvXAwcfNQK)X90nmi0|>n_p&?D?KZi@HjffQh*7m)76<4yTLmLZO{xqsgL;ZMWb~Ylf$jw3mY#1?pZ82<klZ4`pp+xjFJi$NtbIw@HM>dLwPyZ4Vf0~aQNs$Ug}6}}b(I|qnCIpWV&-ovw6--v)uFV<4nVcw;e4DiWPe4$M#2#;zpH;!co+jWO$KAnfdhL%wt(@x-MJX!JaZL?kVD2oI6~uL271&{|J_dHBn04UeTVgJYIGV&G`(KltkQ~b98zd;G-XIi^L`=65-dVqfGYKSOp99FOR@*OBmt)wjIa!>lp`7JQZmQrttFP7vef4#_s|t!5O8g1=-le|uRe3gJjH??uT;p<k+bX>3#NUD-zY7gxd*&Oxp}4RrsGxZ6+K9*a(0;oW$1vlMEeqVFQnEG*5ut!YqXl34f-hgsnokN0=(Q{p?r5mFDaNjzHGB=oIW&#pl1?ceK1KIk*eiNZIZql?E_v-&B|Vx#l8TI`yLy;yaA&ma>@P^nWgKgvxBR_5Dj*t$cNos)|>k`e&|8Xeg|3YBV>Ls^vDaMt~INn_{0Jv2%KNnjSc>YDlf3t9jbtUwWJNk*4rg_Mq#hC3lhMTVTEmad51?0M$Z5+`wkMm!USXmFuyf!zzAPr)I&r;$9_5F`@Htghy1&r@F8wydzD;>qDTDq#bPI};=|~oa#~9wHY5Jyo_p1x+|j_KHq5OnghLZ2DTu(0;tLA#1~bel7xkw{Y?&~0=YbEBQh^gK_zt;?MG&zYd`fK)w1Q3K%%Msz&<8kmg3QcWSjdf-V*|%}0Q}=%Bmn0J1yN(Y;lH+fxRVCSGiT<Ztsi)Ag=~$;VfE#3k|d{@-j-4^SHw%xT=vuDb)%@{KehQMKD)C6i~ky}0DD8)OA72%6Ae)&?eeZ6Fb%aUGesKvurd|m!DHQN^D(%LAw+`&8oam}A#{@9k(J@YjHQtHJq(@cEb$-7h7o{Dep?b2kAVx~O+&hAjyl{f3ikt6*HSRitI~eDrzao@jjhzp;v%PmySl?^lmpIB!hFF}jWwW4VCv&%4Y?5YzF&PTatUfh7p30>!pIgQ`r;7!>;`*wnNT2cmzDxWK{$iEX_e6zhYX?ZtQcdtj8*~LSDM@cbpYRbBppe-L(hn_%;-y2KuxfjGNNjg43jPsI9GqJ)Ro4+iRJ!kANmN2sI{#chV2snV412PDSKN1O3BI)K)-4~0lm4y+p4qJzm-U`7$)A1=%9F9CTseU0^#NPpO9Mj0FjEoD{3)f$v>{n$b!yt5vN`qV%Urm&=!_N+MqIGlr16>XjMH+HNTF8tp2Kg&+g8hOPu`g_F&XzgoGRD2k34yGv5a6t0G+ARL7EWu~pp7V0QBVkTTJ($O_qM3!eTk1A?M$X#j@k8#pM<r2`JH<NgaKMK-;@VdtQpO91n1Zh0V^?Dj=SOG%ss#L+Iw{m9ipobxo$Tj3rXG~_6uZ+g;Vh@ID8v+GT~B0Z0h9>VgT(ao%Y@Pf4v%SS~q6E;flFw+DXeMjZ;&SDS_i+52OI`5>`qbP<cefH#GyT!;ekBsPUH{~@NM(BStZTEiz8(l}OVvCeGg_y1=;4D44+?vdsxk&W|mVD6pXi`8tG%<1Tw1rl#cnCBr++NIt#^Ta2d(5at<Jo*VGolK1+NKBtBZK3c^a)GR!-!Bt8tfjY6C_#D*nOj?)LsNsfILaU#2{GoZEOCUF%K>L2U6iw!V-kTa4T0-uvA0w<?n)3EywqY|9Mje*>(D|q5d{-+Ec)DxQyieHM|_d*)D_w%UZ^k2z$+RJvF@}c_Q+_`%-W7QxQHSk1s!9BVtR8+$m6mjZep{BdRpf46Gt6CP{uJu55UBjqb8PD#z&olRCYtSq3xZ4J7dUil^|_);06OJ<S%9M<>r<1JUOw1GpDN$(nIm!~k$K{vV7<3HA@`kgEy;+pN=E1bPc%H?gqn%YwN2Idd|gM1q@5+MCl~F=Z;(WhU+S1O1v!k`NkHeVNU2_^qP}GKtrDYuY~TM;UhEJ0lL+-;&s6*YW+3P$PUgLz4)DN6F~5S2;N(=LQ2Sz4oG$ST3<R=>3tyamx#ee$yzY3m;2-Tz)!fE*VKk3WjJ+@@u%$cH{v8AJNp(E8?}D2RdT6y6L{pBqv{t^#))lUW+G5npfcBS22w>olZA}r4@x?ZTr1t+HFcg1m+AiZ^?_y3Bfyfpz!h)l0GMZp6W%lN)eohBMOeyD6S=q$nGGK8lX2sE?=AuYG&ENeDp&Y#-j-wJH-urUG9or2fB+^g8ikBelVKBN-Y(S(W&@G3^}aPhg7>%+l<DK|F;(*d7zO-)dW6tUsEQ-qf7qe2rLxHxVwyw-N`62uP0|L3LrIKb@Popx2Xv|S6BsO55@}Tgc<My$u_zgb!~P1{9QX(d*^~0f>)`(AEoOTz3%cUN~j0gsDhCwOcqB9N15A*bTb}0CxgnJa_}HUAZ*q~HSq90_^{ByR8+nevz}$XQn1=Gt82q}xR;qt!{5rlyWqntXqa!fpb_wXB8q6Zy5#N%G9+nRV%W2(SDVHS>Wg$Lcn?kL)8DwhG)LX-td_+i5YSUWFl={Caa4wEiP8dg?Z!=(NEiNdJ&SFY>ltff8u)QTxx!{sezP9NggMt+YtnQkcy!-%NIs9K0GI-P>ds|B4ZVR~#~xlK<d@JOWu#SE2P&?RcWq-GeYL!m;p;tU+{@Fmi3pjS?2RTHH>VCu2pn!2f*Ft5VPh%tB$t;3yg&}2tf#PKALtXNo5K&wreA~ps}48n-d-XQMVbJvnPN5qQGC6@l{Wn#ArLeCfi|~AYKvi|L`e|wkG~Q*6HA3d8H)agKF!aQcoh@W+ZisolP}e)yd2&)*rAHzl+#vhSvc8JDJ**A7h4%E%PRLqf6jt|YBptGI{n3linZKn=^uGhq?&1i3k4$2M6GIyGHIiG?-cgCFGxCU(575CA%Fx}JjTc4YC$2y$1x6sp%heGBDnteH@1VmSMVWx4}{!UO5;sGwwVPe&?7LN?($j{@JQTLp>hr74_rccM6q24S8Z~(f`3AH>s!9r=ZW*CBK`-{jJ(Z6(YWU=<GV{@fRnc)9EpJHA$h6R&3zFCFB&6o0e2R25g()3w+l<!0l^kOCl$k)_VZbhScqsSD=Y|$+)!*EC{6JEW8l%n^o@)zW|&Y0@gG<MxGJ%8ZfCSqHZNo(*7sLO^uiy|f6Xf}f4^5)8S%S4X9Za(yGuP+loR#!&fYH!It2pM<tUL%+NHPkVH8j7|29jKPImEQTg{eT<5kM2&JEHUhOOmiOhSCWZ={BjMYVKTD$2YP#Q1fu7PHk@DZ2p<?G$&gp;>eBl<_j2S5jzAb=q=Q5_xt8An+_NW8n|IIrmja5Epjm@GjLM*A62Dszg=YJRkviTxXN74jxpFz@^@BLD;*_It*c&2(48RcdLE3#{dEzCXlcSq91a_Op_ZBbvmRrZYtmKupa&Lc2JT|rjDgDSwdxWtNm`gh$N$%$01C;{p|1<Tqr*EY<olN6_VX%alfqTTO90RL=LB#+!O^zz9Eu0HN+i>6yH%MrC>9yGn&62(nF_b>uJnvk|jk$ei&&i=Zn7m8wn%rK^sI?DD*MxdP`U15lE4brRgA*X!X`#!&Go+(N)FAS@K~1F*I**o=<QXdA2~q|3^xmDVZ_56OhcGg)nM0cm?lEuP=3KkY&j@lVncG`WUV_PLO8RUY`+BqF@5^R)xV;Y(%Q9w!Vrj*^##2cOSz_%_RMnjixqyCF1dmiBbZ;s%j$D5iOS<%nkSFGLAgm>UNctXz|jmd-0gxBv_IcNkzIPYIBeDLg`q>Sd#~}ItR%2Lu^I2{+ElzfCXwxjL$^fw61C)S~Qcg_~<<4Mi4~>g&by0&V0D~Gyfx2NZexstz*InpJ{0V0rN_pfK%T>G&p4g>v%>l45LE&Pn<o-dJb9_N{^1YQ$O$gaEk2x<?^z(Gg=haC*Q6&sW7#`pfp;W_A_^y0%m~;ES3Mf2|xGGF%%&QR6q@34Asg2*PpIdXtM(;I}Yyj&g^z<7^Ok+k<6ey_o-8)k_+_wgggysmufZm-lEbmC1(1hBf49->Mwh7Xr<JAQCHE{L#VEiSbz~n#mm{8)(L5D;!%We67?+G*OERs`pxPoByQfGkA~e5m!OyY#|~(7mDTpr3@fY_A0WP?H|sw#q)n(z<fI$1PO)qQ-Ny(7K3>yj;g))9d@zULDquD0s`;x7ost=52}^AjT56i$no&}H#7|K^oWNpG)BdmEJBwE-$1D<1OV|f${*CB=^5T!*I^C-TT6%P!DNbL9{$&r$Jiw}D0pXD)E*na|LJT0!+JbWWm|{q6<h?4$5tm?TP=4CRV~njNejVr#TJ>$Ak9oXPOk^(b_&!eu`)sX^3~9RlIv#&zM+uHMM(-7e^6GQH_?7P!xe_KWOo;=mTOKarXxJ?9gosv64WReV_7r+<r+Hs-OQX?rk9yOJHeK5t@l5!XyIm7|5V*nW+i-lz)w=q&i5iXl(aG=)^+8bGUn_^vp}g=uk$TxsLCu_@^*oWL2<>qHeW6U!n0SvAjO_wS)z#nG#MIPsQ2IS3U74F(n=T*cX^!*iwHOe65eKqfi1f{gN)3q1>CvA#FH&6d##NRhxU>P%_J$|*#%eUd&lx8WtWG*pbU`zgH7?@sDLiQUWR^>0aeV;b6G0RuNBKCNL1;8TG=Agvm9Mx~ta9{nwNB4vhKQ&MFUb=eP*1`?P3W;a3&)Z<V^-S$9~@+xgCP9@xJ-m}s76|z&xsu&AYDtEhZ;SM5hQ=V=MpHIq+vr65Mc4WdHdXSOEp*PtU>wjK9AiyKjr>i*Zlq|30xhjvt`GFi^h)160uhUkIkdbbkrjPec(cW9vJW#W5>bZ;!RL-61gNddG<`!Nbj|0G@nhlYDyEa6;=khA*rMOu0eUk2{FzltkI|6-NdH(w*#z2B@|<v&fOxBD+pue1fB%XNR=OMglv^4+Ti(lRuHWxT|`tsgag2(8LDXO@2#dBU9?V9@T={;$hN?Uc{XkrQ_(|lODNuNZjF4BDP>^e4(g5~uH%H^vE$7+_xR%k^1Qf39rkGBHrDUz5W`=1zXKa(T!J_1_mWL4n01bb&G%5E9p>ZI-^~C1zIGE&f-78`MVMb(dRfm}(%~Lc+@ro6O25G+_SQ)x0GfPRk9w49WPzZ&;75$Qyqi&!K-gOZgtYg0zM2t`++JAjT*|a{z=1r}G*HNAtDPLItHa8k>?P846y$CiLcvPd3JkNf5v@9$hc6dy_t8{&6YXq*i;K|6i+<6S)&ME#P?iZyQ*wy|*5pAl8MMN6+#{t-nyjs|=T9gYs6^Oc`A=L`uu-!71^5ADwAWyyA3X56WBG6))iTojtsYAt_RwadmJ!)tfYi^QkS1Yw-ZIz0F-4$Kk9L0%6kO$fxHso&m_GLV9g5O<$~Nv?ye7qLSZPxiW|@@u!D>}RfR>GUdH@K`jyN_1m|lzDgFzjWbaZA{Z+z_66!JfTz_Kw98cpf(u=efXWTy)6gPGq)FdG4uU${%|)s#Q-fT<LmHSlR4m?W$qh?$EY{@c`?+y?ZBPLh?g`rg!Q<t>Pj?lDBovu>!-cxOCoHl~X;$WXVh%Hlc1e%Mz{KEBW)m!feRgz;<S34Z^Ngpvj8Vt5I%kz<HMKLJ;8<TjqtAER-}g*(9ZuBbKvc{FAWkBI}6Pazt(L|O}Bb_9`T2h!9m_{L&=wo&fu>SlcxL2BXvAVFCOeUdSCT!PsrrK)o;szN|+im33Jx)_z#3vAoFTr}W&2b@zux9da^APt_WrjljeStW0=pau9J3N*?P7B?(*ZmupN*a*k~SE}e-x<^GCkL4yTcWc!PM|z>Wb44~{b-X%nmDrYtl1ef%(>OIsO3a+<W;8`Uax&~;FmtUzlUSXTsPJ5F6)d-PYGP9fhA=<QepNs<sgMz`BWXc!oSS3%+B9T@Ka4>f5k0bh)~O^*9Z&obf#%r!U<K@SKAg;-wXu>C@@hYO?MNrU_I882d4r892l9{CX+FmTJWtcOId|qMp`le7HN~_7bI&ezo1vr3BebLOrQ#qsN&2MwcpPhl$e|aBMC{KMpMX2-n?2x$Z;T#S9i7pXoP^5&5EU2>3HJ#e7K~dUs5oSBoudkkQkh5XP7sE??ZS?7PvuGzaF#ig*U%l9gSKI|97~_(R2kH#k{W6od`39r7`(yeMdTq9>S1E9Nqw|hN-ow>dP7j{0N~;39_a~?suG?iw+$i}q#z{n;me#h!CspX_xesAT&1;I!ceAsm^g}L$gANayu#8F(t`_feSlYk;jH>xSvSc(y^B-LZokH1@EMRu>#a}*z^dNPQZ<;>Jl@#wLET`j%@`_zOW38!-=+KOEvaBDB4h*U7DHY6yLo85Z&OV#+om#v#0SW_CA0gIN=Zn#Iye0S&#O#=W`M6}DI|nAz_~Qh4&Yx`lbcz}u;cf{m88Yl`~NGWoor%d(E^N_G@2u~mgW8;io&SlNHGzriiaVwfO1gRk^uM-Cb7vxr`4KfKTf6T+B6_}b_9|`b7(-c?5(!1nUqzvuLqoz_apW>c7Yg>4W?b&#2AS**s;w4LTzc-dQZ}o3e&F_$QxK8<bXN{JAm@(mYxyUq<-|Sco>~kiu7U@cE~$SS}7F5sFP$)s0Fz^8HQl3L-*N@!xjP5(e}*j7ppsf^p0RKv!)$}nlo?9(SL0s{b7n_u#5p>11Ss_Rt3TiA+VXR-B%U#kf=2*9SO#14GiF;0}cZ=DIH?S&05i)fYWo<AX`P^{E9$$x3%FgmyCW4A%qcb&oc&c2A%`l6N$o-mSuRXVT|2mAMAy8)A+K872(41SD9zBf+0M&o%`~4@ka`ZP-+m9>BDP|Q*GDTw9%;7ClUAg5f!2>A|(vCjF6sc{zzs%DNEfubI*g?q5Lnh>;LL$l&1(~MchQbBaU|m0NFb%2)f`qq_{+0kkGy$+2CKt43fK(VRa2ZIfg>;Nh&35TrGKN*~j~aZ@4+|C5f&j#`3SDe``tlAK?Zgp)%PPei)7zZwQ0T9XOWcI~eSA9@Sa`mbhJ&U>Vn$kFUQI1;V_{d^xsB7Fx-Ds|c&$;@WOQ?8C()qItUl$;D^{rl=r?q((u4c*w)|Ips+B1;SB=EqbnXMA-?|oE5H#FVh=zhd|zUed>vWZllD5k3OhmiD&*|wdzAd@uiRR!*AzG<XK>g6S4wwk)m6ichiwNIG%DmC(b`fo0r40AKuOFzv4j`i`}iwI5AXsD$$LAE6R$nJk~dTP1mf4R7K2uSH+R=0!VW*7lL|#bgNuQJ(Dj}nDK8Hq|HF;5Nc|R4$sf*S7kwd{O?8u9Pptag|QHEKN;Z^AadbDq6N{*3#rg80A?wwr7HBqgG4<_<7br%#8M5T^P(s0eU<tbb8}U&jx6I{VC*}wYv!9@9_>~M*$1)KEdFiuV&k^f;Prq|S?%Jido!lNT2@G}3Qd%m>gGQ0X474sRvK;HY3nHSvt>pIvawq@R%V>qs@~YB{R>q~3t^i{#b%L}9^}8KJV+wFqzvyAA4k92XQZbj%>gswo>~<G8ZgKz?j4ft1J0Srz&b@(Y*|$~vlJNuX(Q*B2$J&cU?Eq4c`<i?`wzofHx9RM6A-tp4Mp_IuA{LI@y+i|$nO<+#~N)^mlcf2U`$mw>qQF>`Dm}yk~I(rJ-ETMWG@u-*zj2>z<iPSLx4U$x`$j^LsRl_*}$4QxYmA;@oeUEU~NLE!~lkb3u#0W*xQM;kP>+~3aN{m^`AWN0YvQvLGF{^r;x!N0BbWA9nGlzFf0$<+l5OTDOK=HS8={aV`~FTowC66Tb7ZTi-jAmL^~&GHcg(Lp<|LR#}HYmH4lOrMWc7Yw6RTKJkJ+8;j}qm(6|lQC&)3<@iOu18FXPN*)5?MGv#(Ph)`fQ54A+kbt+Fj3PAWiy9QtYs|U>x^a=bT-}f5vzz!Z)p(8kQjK3sioS!75H=G#aue$rRW=`h92}x|Fib{ac)7qbOVOsV$38ys85s+8OjpH@9wXrhbZe{E^62=bN@p#*e#XoH^L_K_pF)E;kC46_sm+I?CzV4Yk=<rc^wifPmBjB2ox+oJHg$>WAAYl+~9DJ~E)^R8yZ*1oH%txkkU#SDO99EL5hg)#^5u>bhB&c-uauS^)nLGl&L=#UoK}WylZ^<I`olomfy~3h>T@SqcLiHCgwwJDQ!ft2_{w=J}`@4_Yog4kMq}l4$Sog1;E5F;?D03$LYdy4JmkZPfY_V)9;fG|dV=mILE8Tp%PR)BrqUAwPgY=?>)z^P?qO^C=TD1WNM5DFbwQX*Fq3y;Qa?z>ZnXNO2N2VAhNNaupcnB}@Ft{M-he3_Wqo+wrPOB5Mml1y?IIxdN@x5N(G2nC6LU)^N9Y{cu(cI+$q#WR}Fpc0sZ4PKFJcvUG_zo%8Cnsn1XD&G*sK-?=*h!UXgw`ab8jQN&878nf6YnvNdN7dV##Uf=VzS%=O6KsK4u@0b-}#N4la-`ONtY#o^FwL<DYpMbcRWMP7sSNw#rdvV+Q9z56II?+kkT{UVCSf1!nHgYxI;T6>NM67M<Y;#rbFlGqP-H3CWVO~yK*RCg`<0m+)<DtBCNKm{TZ9^ErR$?yfje2LjI+Z!V$QXz5jxhb1UT*T=<2y_sW^6c@`YYDa?j}_Gf*o|ElNP{x8R$1$=448uiK2^w{MdW;vwkUoY5cC`?!2O{%=UA&LgVqN$RnikGms3sju?)V@1OO{0rGCPKMBlk{F=?l>jS5L-p{is)E+I1DQ&TtQhSdu6PEbQvSYVDBiOcCbPP|A&G?R@vyr71=@;5O?#|;P;BWR)%B3Ddhyf6rX^0t4_)FwU65iTO5exgCJAv;mUpHh<7O=v=2)VvdsMT2Eep&fNI16bW>8=-)t2QVEGE$aGBx`N5Kpz6a=Oc4N9*8-XMM_w*$QXxFrEqFIb;Pd-w8+)%>*yFN96i1iEy70;nAg=}J`k<RlZKXfGkmr|suuM=y9f1-3i`JF1p668Y_2{*Qd_SCb~JD;1+KzX<Fsb7i&NU~kp!pF&->4#j;|Vnl38i(9sW0#pGq4h?l$D09j;%%o`4nJ$UF;zCH3BJ-Y4Puh3bWKBTIpqk5_`A*cgK$vNW0aUcZQffoe{$j4Vagpki!A9eMn?^7vwZ7lhhY<LuG=j&Gbo%;Oc%vmFZojWyoqT0*u{(<N+dIwX?^0|S%?<JM*vG3aJFvDyPDic@9#H{G7*O~MJX{bLn=A>q;WXo{gV&D)Z01XZnh9pj(9~I~<ieYE`kbJa;xjabB|PSXTN2IXXD{i*0~wMIfUhmAooe5XD0lf$;v0tPyDM)%)XXJNU|ewV9;+<_CQYexv3LGe!Yu?EOE9ngY|zb8d$4k5L7pqfk_nw>`NSm~H7;nl&Cq$Y6APf_7wCYIgQ{eAC)M&pXC0AQ1=~XU6s!O7ASl>6W)|p4hc#(!gL9iQjFAENm2$JiS@GiFB*)y=w^5Mm?7v{(YmRVMb#^%-6pfdGWfn$bvmm!+VpWf@qVcb(#64V*`SiHN>db4)NB<lZjdNE>-H&D+h^-AmpJEz)gNi92WVr1ZoS&lDUJ)-=@0V(8M22V;Q3X>qgfit(ts9_UWJ^5u*GKh2M=v&z>>p*3g29Vz00Ks~LX8Fqwb{2WLki_g(3yYEod<|FiV;{8!C9cB_^pbT)YWJxILbjey)W*&dq)mH25U4G0JyX?UV%bKhX!*qF;?jzsVz4N=JaP&5Fn`i&C%V`+b*xy3aM(!3$UC$WAF}CMe7AzV}7VBERK$?8+uk2u7{|WI;TKhu$ir%jxt}BZ(>B*AKmCuuk8}|CNo|Q6x8eb4aeB%*D@g+5pof=1DY*A?O77<h0WeK_W|n$(X7*YA8sBpsA_%%)F1nIZo}Sp#uIqsJpL9WgeUzWyUy#)gHarmBE*BiL3p+5@>9ztJTzB~4jeRVj;r1@Qu0O^RyaCqNTxYVz-SgMZ!Odp02<XijJEC)-=>VgSm(f9kN$vs{}*0Mxxoo0uFw^V5zVy-ZKZ$)Am<EtKo2Hc5OncKG>0(`E~L9zv2ym=I4IEH<2Dut8U7k%qhaBbG9R2s<6~FDae{y|!T$1l0=5(j{W(-b0C049aIaCx_yUemyS7E?9S}JNYrgdZ7cFX-GI~U2t-u;N$%RFt4Ya5!*Pqc}wi2!~1k4G8qN~2RM%o~4hX^#bq|GE3T%~6B0K3A*Ud<Ievh}(<75l4PWJXlDPLtNtKn;w#F>x25GoCf`o3x)&L(bYWX70P9rHEhEo}^43@U$y#VE+PE7`l73AJw#LNDLhfStndn#g{SC9vl~s8IdQ7Vi(K!ZkDgmok}}*%sNp*=1mQU=A`q-rz$)nq(z~;rnxyWFhK(gQehc7@&+kP*TY9StmvuANSjugQ@y+`!2&aaum<<mkgQV6YgsH+LydNgS&3B~jaGSzGNeOcjGaUIeiBc9LGxuhkff&{boF?do_TERI884&qY{t6?~qV())24h?gAZ$kkn|&@4lg9p-MV{^>nzM?a)q1C~e9+!Y0<YIG`!U06s|%$x#z0VgEEdv)ktTrfaKedkue%wF^AGMd-P7eY>puvr0xX^`S6ALLTBb?A}MdvRsg{O4d_$xE7W2p`tLmQXft(F>oE~R$O-q+7TyS=U>Z2B;3hrwc~nj6WFMEa2bGkfrUx&(sL#+^+Ul~(nuKH;|}rB00O>%Bj99~r<#c{d>E-Q{y1?C{3*s*oXvu<ESRL65-u?`BS$yCB$vH5s~};sEaFf2kq-fLVn)RCA%^4w3(Ign`suYLZzlH+j@$R|j!jIj*Yn76(nakipan$mj!N^k0ajnB6C+696KZ6AHerE>=+YHt(}w|x%HZ}Hzh#ziB^tZ$;w)_6<1l0`r)P(iWcS<;NxYvex0~sjLS&ssoUIVF`Vy&<X7|H7jhr-nb%PaT4T8DOOAi>{{7M|~TK7SLaRdU0|3--u;~$WQvZ>q=ymnz~t=X+;VRmEo!eIsBp?68E`Zz+k9(48tjqQ>I@^=@#?2?Q6kE1`p!{#NKK^~JwST2SwJ=UT-Lk5NTqsNx;@Ua=U{17EJT&-@wun92^31l}+ZNaPNqZp7hp(ipR=-}TRnLQ`Y?66F?1J6m>`4KMrrB<+y5;g~cR1KlPP88<1@wPuDn)a6m<>5%pcHE&}P1cBCDS(E@<<o;4Ph@^{@8GAL7y5nHt<R?7#s#EKZ+Nm_Zw<3350Qse7hYA+>>0<1rZPLH(zQ4C$8lxjQVthu#kG&pYl9$2dW@~m|I>%u3=c^h9`Y~rvhZCes-y)`m)P4Vf|;|uVGy}p^S=^hP23UId#5p*DQ9OZ7Q{z(vRv&mT*ji;OT^8l1#(;dp@Vj1xcs`QPdV!zOk%^e$~vwDXE0d%H3d1chYxG!wFrr?GzcY#>|;&K=5nZT{Sj$lSAv$I-=>Z)_RQ1C%A7<PX~B;MWM0ifmke{=2#tauY(-T?gVS>X2ndRnx`Q$M=~=n~pNqkvZn=n$?GyOx=;^1LggWa*KdzKWq@a1Z#r7wvb5mucl%P{%9y|mzvYFJN6?9Ds_&VY1=-4*g8)y?vt`jjAouEe+yc8^b6LvC*2{?(XQ}nlwiS_wx*vTHQ)ysJ4I=gYJzSD9mv3nD%uc2sDiHA3>Z(h9QMwCX;rYNBEPpa#tA3|*YsRNQv%+_f+T}B%@Lu%|?0LCO#*gd8l)qwIgIklrD?^?8eyP9R&Qkc5?Ri76|z;itG@rtxVZ7y{=P0kVBh%tcDhbDBvfkKvp&Ocl=d>sMdiV!}KO4?#L2@=T%PHS!x);^+VXx6SUGI&TK)iVJ+jJ~@7O`}$S#ks?DUl_pMwmDS66DA!GcCJ4M?)K^9o}FAf@;}N&8G|PkHwNx|6h}s7GqV<Wn!yPVj=mAJc$NdCEk!<)7|7BsS-$+X0E(UA2t_#JPb0~fAh{L%{_R#|VfGNbFI)?biTM7$KG6(ZV!bfnYL-$D=0k#c=9dKK;~*ao2XV1?pzE%h$^Ei|27VYD?(!yb&7saP?F=BQ=!COAuzUo1g@d8Ety!2u=*;}JXq-IHNoB4yy-lP6#PkKP6u;~xO|Kvep?)2k!u@}vURYab7p7$jz_7!QTi+vCARr(eUr@|e5S!jK<LWD&Yq!zT;VDSj%-~Yd9oJ2Q;j#8OJlZ_sE8We(h%;8Y>}o7LYPQj{037r5IvFHPn}~Q}oMU`FD=Xcmd$frhO=-0v>OAR2P~>P|%Z!JC)f8$DdKaBh&(FV?U4i4(U=j+*cBT7<p=yBv$Hmr47kcQ8CDB&N9E%RMZLGb$yIt9q@4%3DKrH&UU~Mis(Mzt5@!GG!jd|h>S7-`u#AeEXozo2n`HbACo#u5P-x;h_`8-`ZaCZigz(sA|wn-Pzv<#`!#M{D$Lu}^LQn(wh3<QDx^`)D}wT7<9vjhEyEA><7h=6!CB#W6XBxLgys$5?ufXqmd0%1KA1;9+Ei@i`4+Z$^jKqCqw%xw6ULZ9|`i1PupEM3FJHb~h6Z}xLBt0R&EXu8D)1u{<iXV0FWG3L{sXXKYownL-sj`;~@8#?3-ok_hdh|pH0Fqwt37rC}@;DuICRCt}mTj#M}Nj(?cBpyP;kt1RNVZ`W6dylmw&edg*MHrcZ?SODbv`e%=TzQXz+5tMW@3PIQc95^euPhe|*ffjFJ3t`xb?5^@op$0N7frm*HLl6jcVmpj*-+%>NoJ3;#R*_{5moSsATlmU$o&*CroZAz&)JJi@8e4akRNV;vy?R`LE_EQ1XaXlRZ;%NT2f^Vb{L;he$Vt~Q~B-v<C>is-Ki)4ovKv%{3)F=9M<s@Yu6!F$l#;sg9JfAFb+m~kGYNoK%4*A`BYwOVu1IX9vf<XT?;r%Q4WtNdFs##;z*&5B$@Ea@>NEG#4n4tw|r%1#Ts2Z3K<yy`x9IwcSAMBhNgAyi$<-QVh;qQ*(I#vIeUV+8;^;-Nke_63`wcQgU4h!NDaZZ@)c!zOqPj?4bCJJmniup6-2nM#)gq=%OvvjKxoEgvZO_}xqex7BW2lkefD+_wKVVVC%rU@6$CaTu11eAIy}92B0Y&ZG>`00RlY%UPe;yNgHP*OY}HWyt*Ba1jo}qa++GS{B7Af}wBY{~w6<>90vH6#owgmIt|S53S4x9s(88Wf6QEAi04ug7XTXcXI)CwcwU4$H<Wq|07iGQc&&sg%!P=Or%X^!$we_DUfTi%|LK56Qoq)m$4zw>M1FR2M2Mze6iu!aHQZ&wW7W7(9IdE^PuN_L32Bnh554O?iSe$0d{ti7z&hstBAG)ZZMgi|2#lTwu*}(Wx`=?(gd(XUa&Uy(o-cChT)n{Jj&F%>G^<VbN-?*)LVzuQBqOX}FBjlVL>!z75b~F59`=+t8E-;IQxZ2F&)*m=av5PRrseVNZ5IwU5tclbR8JN6jHWK^#WfE8+C&^x(eb5b(vT$rua;L7*jEsb8P0CPGHaXDp9Vq|8a5-;6W^s|zVS%6e`?+*rn$wnsYGt~3r?-Bs9SE+PXD$Ge9gcAYCx)!_m+gcKQ@-aZR(}~a&0n2Vd?xOO<pYd0AEghyn^56O1Gi1YvY#jiCy3EeU&o^I04`0vH75X%6N^3n)ZrHZRN%L-AFc0?APms<LQ6sB2I`NR8-kP~@zjXo(;gDM@e#y`HH0Xe^|C?$^|HL+1<}|npPl#_R*M6RyjQ)RE}Ij;Jl+XN-2j&(20hTP^JPO+Qi3ZRu9R}v)l}GLL@T^-k|=p`?7&FLKjlGzQ1))A;7yLj@7<`SavyhTt{$uSLq=t0hxje~R{Pjm=|4pj_aJx;b@vtgzn?W>blIh4iEY1_Wo>cg<ExeW-kFSq6GA}jmx=8Y^Y$S&_Hg2=oG1Rr!x?~*940cb$S?gT?6#7}rbPYD!0z~?&~0tVT_4(gTNffUlgD5NK9#m^+>p_xd#iwEEHKFW-#e2IiOuz)s$Y|8f*+=G)@l2kX2O>XRY8-%YHia}1r)K{E@(qCvys=~fg<|oaVG910g$31GqiF>T}IpBc`*K%5+j7D2e;!y4SYuw)5~lr{jW006+*?qYCf7g5uGwgfEy#nx`=AZ=>bXbx_Mw0B~q9DcW>JQApy|c3B_mV=vF~k)5D;e2?aL|J;P*zGm-{bdJbUj1Zo;Q=7l6wg<m1r`?K5T2+{WY5{WZ^|4ip_6UV|ii3QerzmG%|WV!2Tqz$y_j}NBMLMyS!xFby8GoV40pP)yd6#-n*_50)gtWWA@{L`h#vRhRPCYI8R#3F>ytfE1OEB4HAS7SBZ%0p-;7NL0$L3}Kcce<fL|C%8q@oyqx5mY|{AHNTt&f|7fzcihCl82w_SF<%<-FfmWU%ng8S%E$V0aT6Wj;&b(=exwX;K6lR?<ct>{5vhNy_BZ>i;`MOwrLEFz);o}+5{B5z0rkLW<lGnB1Gd3MZdY;)89_=(+e&*h=9+e1DIR9;L<pb{I=$c>6NAF_xY5^bRA}O2x5~;U*SD?zr6MZ5wCyawz`8wn9U)c9J;YI)3H_m*TDL!=MUaiqSy|THrdmNn}cm8w?CG(7BS>!oHjS`xKIM|%GfqZ<ZkWDGA@uJO1=PhZp;oO31Mak^fCiOL3=je(tXxB0wp_RVb(}}efAi+8Q)gWMPmxG^E;Aq`l12)$M-|cwP82=*0yghF<{m8HH7rln9MK#@=%*g4Amk+1{y*#iV*&Aj{A=;x%_-<baAbxHlB4FWeIL9cfLccNqYK8(If>g)1r_+GMu;&<OEa|9CySl$60Ik<ne68-Rbj|Py5ANaSd7NlXoIUs4(yVHD&ssSkLM`LbzD>Bx|h-R29h>L1yCP_Mha#tnMdlHj^tlnF|A2)w82Y1GE%Pv_yO)1e~fS%loN9Orj*z>SI6z)yP3kx25Df-QW=;Wr#Sf2P!!!-G*ZxiZk-VIYdf&EU8rni9sOJw;lbVmyLM5DX=Es!j^GeXY2>OiY`nvu_^PQ%S5gOv=yFCn0dO=cEQ+4#7H{HXi1en#!EVUC#0G8adWD<Q+8eQ#q;Wjq>|S_3R6=>w1=6Bb6(QMqs<T)A~iJe7KO18PA6eFD@|Qja~1hh6f%|UiC$O{DiKgCx1Zjic_{Hg6W>;DW3hT&U1s7(sEEWhdJZoC&7`rZZOAk*$eSL>$!Wm$pY=0#*0PHc1ZbHc5N`zmo^vP!GUJf7HjD&`jnkFRz4K6a4dH_G&Ba`sm?~oGxHQ>_LDk?w^blz5`2!!Ly=X7rP@xZ#!>vr92!Z7ZGA2wrEX6|?YdY$41dnYuk|f9+mm+Fg6PcmxbYz6%d`i-kAOon=@1vc`JS)zwhaar3>XluKc5iX%WUak;8&3?@q1(drVsA>R`=U@}Pg6@#vunwKz%-*T;NFEv>VQ36U?mcX^xF2SxxCjuse368-3!~UBE1)hkXh}sPS6PjDa4@f+qxP4to$I`3+<E~rJiF2Cr&X3?X&l%##cs7G0ibr5ddtwW5YY!GEN&Y#=e$~a}88J?DtM!?N^`?5h%lPi>Zw2v#$abfh~Y|Cj!~RW7xWY+6E2o4eeS9rsGTwc3$+Q=0)_v$k&|{l_rD_@be&_rrFxv#IFB753<>AW;I2AF3W!lr3!s>cg9^J8gn=>E|LG8P7EpKCG9krr|$He7$-G5Kx^@-hA~ZHObCas)=e{QdAs#rDb^VjHv2#9q^#GJ*m3L!Y3sD)6oBvF*v}WLbL)_zX#;AfgtN><dfGpn7+PBCc%qD3mQ~YogHzHFhQ8XM{!pOg3}!lIUFfV;yDiS<p0I_(W$GY^bWfQpx7(Grx}XAW2&uyfxpmt&Bl@yF0l?6~l`}_IiYhQgMR#~>W|K1ZtkleMQ<5nyGq$1?f?#nBTjKF-b~%@oYLF(l)xS5g?9zK)iSH)?^CucNk1JYhkSS2kydHGkYAg+&Ar7%YSkzOmKs=T@4OeJwxJyCBb|0Qv#X%2d;xPYNpv8ZBM)8;*F+stz=>Ii67m%R~m+2ZPVj?41XVZg5@kNF`G^2uSynqc+5xHBJy*gfEM|BNAlM2eNmyA1fM+be0rp;`4nLllSyp&SjD4Kqk9;)vP`Lzt-1jAWq{8#Im`G?3d5s{X0Qd4ysfYX4e3euYGTojG;190cZb2VFRI)s2+(<{~{-V1(W;zLEqTXi|7Pl`IhTV>nRXF><LS!%e%&^5w$<H7A0vEAI}1o4GNv?>2OW!9b29)rf0l$m1)r3thffKWKsIevQq>pveZ68Pw3n*}(j`Uwl%yl5b9gZSk659UT@o`GkyUEe+tA6{^^G@t-YF}HnpIv=M~>GfSvuVINI1qvcwc%;X%WMYOD=V>4(bXyMv)kT6&_{kj5Sb6gtP-Cqcg=Np3VN0=DHS>l~f(C5=j8hyjDwYdUc}=&KJJ?srQ<Df3^cV{Sby9Sx?|WB74Ox0puW*hsXcs+tt!SYErTHaA&QEud4eJP1yx1{-FDkB8E{KW)Ks!b91S_?lR}q+~{zQ?$C*E0YJ}Fj-{D3j3QMRjXbILKrUb*Y&=20UmM5~%MP?M*-O1-c7cRX5Xjw!Ml9$SVD2UkE7GrWyP+WwF+IjucW#<VNeZbXqa<({dqahnRr*d<_#XV%dKw_fjVoWaEp&`^>P13P+GB}w5W!771Y>h{=d>OV}Tq(URkf~b@yi2*zhNX)R=ocbk6OI3k5yVhVNG~hY=WX@HOO~FdLT;vojlWJB9(vCfrZd|ELLYDa|q2*sXsFdom>7sv9T*jl&+}H^s-jt?YE7PcO$~Q-E+~p*bvaKAC4}o{`L}pv03c&JV6}DL@w5|sU$Yp0je>!p0jh6g9l^JNBWWXymKX{7&u}pH4O1>t+1&EFl8GXQ|X1MK1@X}Uu(3bULe>p)7Z)(MxVLWjxOm=Of^^i>dbMHuPkRT(-0QkAaC<PjVoAoyi(5h)qeXhkQSot1+ruQ9tq&;SUuNyEMV5gri7{l~?3r)W@1AhFF7b5E{dxRiQIra9;-{D}i7|)g>9(hT*@B+5QezACdVpiNJXB3cEE84_{V&06o_mZIv`C3enL`i1}Sy+6A+%5Dz3<F|Me|X{H&*hH8-G1%QXxzUP6FFepIASmp5xQr(ECO;2qul(6*QIZsitGj?Pj$bFt4hH|!qg)E0iSRn!vV;5HD1a4QIXj+preXbZ<rE^Fo9%dkXnLn50_B#+dwRGq~twA#T1!j;ULVZ8v(3dq+m;ZL>>gD0gQ$S7e=7JIUWmPu_IAj4m0u*r-2+EJN>Eb%Lt!5b=S$`P}mepk_2uK-S^Pss|Y3m7<oaYRnaK6Ke4<x@o@^1R%FN+jK|A(6@cV{)~*mB(2k6e`;&jej$`Z_b~W$8D|XRs1GpeBUylhvKHWDYt#B`#&4n>Qfa#;XaZx4XrBFi)wL8jdxW;@eqx`|q0rYPp2K8K!GvNc_dfMdD1uUdOtp4T#YmO*+x2|c8zDY`r)-UA5OP(P1%!s7aJo&6--{sv1wMXE29VWg23?YUfHHCI1=@nMBSbjM|QvF%QW!5#}?&0I5h<P3_4+L+Jzc`9ZQ)hu3*TYR==*3TRQ8e;=K&K%PJsslAch=Hy9ZSNCUAz`p&ogV{fGUfSHZpT5A7^x3Bya%qzGl_x5oj5m!sI9z3m#hW1|VyNzrUM@$_38?R1C-yTyeUsjp7#>waw!gnkoQkBVdHTC@>ms%=v8+bcy`@QXmr627g;z3oazXeu_8`lLr=SNWiD9vSEx}j&p*G6C^5MSdquvlMx=bv3<PxU+Nf!9_+rj3Dif)v0CtLBp&ReCAVXuD5Adp2~(R>zDj^Qjh11bca{)2S=|u&99*>VzYq<$Ku3>F0hH{%lR;QE{#-bI*o4mVFH}p|Yxb3I4A>W+2HmFyLe1V(zMkN3P)GUe3I6zhF{r9^QeNsYG0eZEcwib(*5)>*`+37Re90u|XUjheKHl044q`jj4AGYyyT*)cF+@`5h|zkeQVP-`CLl&P|7Eq894G__=dGJi<-*W&J6W7C+t3TK^IM3|RR)Yvw?doPAP5<^@awL}6g4riv*v4xE*`?(PB}h7i)1FMJcEteK`F-F<>9f>ga3NAhB3sOBod1gS%zPwG=rtwOrVC|013F-reOn@c;YIE)tMTzImy5XYSTWnvQ8Gb%ioGOSlS+~4DsR;bT4c0htSq@pP{H7u1m+e+`9xY8Mgbfm4U>k_4UHF9xp0TV|4iBJbQE5wmd`0x~{+?e<v~7yO@~Z4M|Od=i}^-1=Gv799dFF>=KC%#VUUz^58F#cG(<o_hRIUcbuHAr*!JdxDAsD^z;ba7+RhI?x}-*7op>;ClQNkriu&T;sFmAsw?wcCxy8j^6Fx+Kxxp$dyQ34vI-%y><_d*7c{6N@}00oBkpcTl~#FNXs5>Y$$-LV;mbO@9Pm^p+wQz*GNV#iWyT;l7UnKLgQU<?;CbX@>z(M6<R6;P1for`<>7WzsYjLNv;1QTjPv2wQlPpH3bpE2g|{hz#vfC%WUd|{3OnI)?*}YntB9{7bBm7w)_k8AFj$h>_Uq7M!JRZ6P7FxD7r-LwQKMN}%$mJ@_;{+(?d}ATjpiX)nN}bIV9pBiR^+-FD1oJ%E*`^7yiETDj+}6{*730)*~Q77AfA72{jm_kcpxDiv2?+5OIPw2`vN$d1;`62hQiwGL5_Ublp!Jd`q~>i8mmcW8OmnqBEAIj$=4}~Ir4-^PyZ>h1+nvM&#}yb0_ou?&~60G<<CHch{S7~GzCdVBc(ZqHw~8u13k#i!;h*5F0P<q!=}&PYz4}l`gM41A7q%RH#;gq*i-lS{b$#oHrFC-Q6r6mPLbpR&&EwTF!XLxoL>4}9?qme7sCtsU5K2F_U}!szQ0t#lk9$!N~$`dDqm6D0XX=YT*vxys(7qHIpJT>7lnD6;~G?QICdb^YU3jFyXu7lucKvs^bcT1^+G$*_08|&Nh76-sjoVySqP*%0h*qS87jb3Z933sR8lwdM0J=)1ONae()@VS)`Vn}-K3G$)|v<81wjymit8W*lmUVPjscn>3YFI%=mb|Nl{_5*L?kN?V1XAa3~w7$xB!~*8yh`&*V=nN`du<n5JWHtL?Q_kC}=>Tz=Dek7zG{xkRV`8k;nlD5GD^CL=7U5Xu6eQH7djilu4tppH4J^0R)jr<MbE5&SAs7Qt_E0Z_7kuR>xN_+io)*9q$;SH=-kJOWUD}ecx=iqx-YetL|CV`%sFDP4Yg=LV^)4)y~Od$C}p}qX`of&rh@F+iYs8ju|2|epjL#MlO=8?io>}XxY)sU^F7m`l{a0V$D;!zoWCo=03wd7{%s;QC#u&I4)tdxeu=J;EtfHulu%|b$gIv{))V<yi2A;Ir+r;%aP$-8nYjF;^gV7Qm5@MwX{C|%)NH+NbhmRL#_WwrJIhiK?FkNB8ngYU~l)_&SK{_vBP<#zN>?|Z5&<w@6bQGN7uWZ1T!k8x3TK+?z4|3O8Bf1t}{osa3#lLS|pZ+b)w)(%(aP|Uoo#R@+xO<3J{8>1XRMMoA7o#C8`+1v2^h=nkEzOoix%ZIRnXzlfHO<e()rZkG}5Q=WcVJsn2QNnc?12>90_mHJMReQCXTFJ$t`pG{466po7Voof58#UAAM^_7}~*4@`gh?9kAZ0$~>jp%id2<4~`c<==QsNYkOrPUQQrcm0%J`}$|c!XuZb^0H4;K&~At#YmxC@9bU8o0B^~4=J$o^OaNS{&cAoBGG~Zkq6hNUZd%Mjn(PK(tHD=tD#|vCU5QK)d7J>tPO>1e5}1<#Ph_~UU;|`Pp#MdnB>5?Hmk?M;UGylncP`^_qDRVI(L4BIp(Y6qHcC~Xt4K(dK-2}FX2>42^INxwe^O|#X6?&%Y_G*3m2CQ5iS=DTrPM(BJ?8rG#B-Z+0_!yQOpFl<&3&ymVz&U1&i|7py4#1<^=N$*Mx84i;4fU^n0PYoR_VwyL5ug8!Sv>13CV%qnxIlyjzhJ^<%F2FuNn3AD;zfooc8mM|hkbUu?79r*4J$t0=z4lrFO4;bIzcLmn2{gUM@7@tIixj@mdY|M9e-SbY4s#o>HbtlNdQQEfmQ0V*s^>SapU$%mJXi-+gfw7<KlOZ_p@ha<0l*{GEFXjW)oI9vl-q{79Lbd=P`QH<;B&cTErkjGOQk4AG3GP@inpv8a&<ijBm!jK5bcod<$l|URC84`v>6H=ln@qDlgQ^FdF#sabBHSwuYpX7AZEk8}$xho#(g&yJ~>**w&R~IZ^x~AS4-onkvz5q*O!RR7d>B6I5k%zVG>p7JPIhU(H=+iZRT5|AV)VR9<CJ2US>TY#!AN|l?A4Obeo0P=nhg}<OSEP$E@7+<I(1`|Q?Sh!aKAu+m4oWT;brJ@z@%+Bjhx?pqqs{gE+*egxhRwTiqv|55U@mrXpp7RZ>paXXVo{Xo{}&@gPEik2_at8PnBI!^kshmqNN+>}fXzr$G)8r}*u(|8Q}V%2C0S621q#Ig%G>)5(NwzmGJ2=&QWzwP8UQimqz>J&Qd{V*u8w@Ix7I(mA_FY$mRr5FK5@;};RW4<{VfoQ5K|Q)M$yqhqq4z^&<W_oBZ7m5q`?OV7z{)x{l$fgi3<T}nBOm#BxF3~339GZ>Ds3-QT<wuBBIIp^26&E|1mfFdei-hFm*L!U#|6R#Ya2xE}~@e8uHQ&4H*{A>`9~JuT$R?cSlhq$<IHVvD4X==JTQXfQ|RptYI)D5c&C8%X&{A9)&(CJq)K@oRZ^UOUzA!p?FQ{n>)(faw)aXl4#H=B}kZM48$;~BEcXF5cbF?U$)9ow9y1lHHy}CCB^)(x}D>!r+PH*(X3+Svgzbxjx?`#V}UoXiqeOYt06u_esiUMhyLJ6Qcw4r4^}A2IfoYB-t1HyjsX-L796aPL($Qckd(l%9`$kl_0;LP$G!`_9TnYguTk$%d$Eu2a2;Z_fR0_}W>e=&RMp$uy=6C7sivx9tyK$ksbLo*7K^Gl;I`3jD)0vsP+=MpAu>bTI^hE%`6_Zli!5B1dXgsP=rkWoBe5LRSfByWhP7eE#iH_5wEiqw-##l>ckS*5jM1oMw93UXJOH2ovp@h85E2T*;b=4<m(b-<AJpN<*31s1b1)$q7a}`IGS(Qwz{~&)00009dzf5h_VwFS`=UE>=)9zh5Q&VB#b)=doUOg`o=@|k0G+1Kv}D&s!zjPe&yQQp6U8O!a4E+yI`?YgQw&Zf=g|D1bMS`K0P-HW%67-5_E>r<Tcqk3&TK?=hD6(f;o9*KmM!Ua$jwN0ZJpwaOWbWrZjL{iGso6R9g6~yL|LK2T5v8J^Ah&aKS2WkrR14ad?ZbjbOyk<7(dt=UD6AM$q=JDEt}v<u&}36-AbT=3$?2PG0gjv<Sx)a+2d8k#8<Ps3_`#%{t||aG)z@Ve?G3*`ji?^?ar&ji4RnFlDZd;?m*Q0)E^}Z663$p*jW*0At;R?Mhmq$=(FbSd~c%sJ{_0QG%$p=QTBRgP|c9v+w<n0L0e<N+C5nB2)2k4I&dupV0Q2D!5~vFDLztFK>m9X5m@q)@u<{V9XsUmdp^SDacxKKdzVd!Hb?yl)Y6D42EYDWO8)}vS}g;=Wj;EH`(kkYe-k8Hdnj33g7!J!l#boff7q{YSta?mnc)D$CJbTP#2#BO*nd|89_FDKAbI_f3ub^1IVvCl)w3ey%T(m2AzfYwdXN87k-RwO&<t~KeQ4+A0p;J>Y18g5B2Qg@7+T`VCbBL{>&#J7u;f}egQn6U&xDZ`6N^F0(@(zi-*dDRM8h(IgP(aC<8`sYa;@6VNboM$Z0zy2!`AOori;}kHz(<36+RS+yhcH5fcEuz^irY(hv<zq8(0Rt!I-B?W+BdN8J#f1ajRCA>qGzL`bCgZdbc4SYRXxhJB(B@aUFefkHtiI<Tl|HuD<NqlwTQgevvkY+#O(Szp$U1(L)O;i2nz9ex{VV4wS*aj!3^9nY>p^*h3?==W%VAG91clG-OWE{f6^&r0u@1p9<ZIAVoa8JIZyIGL(OTJIh+?QI@54Q|cx8Uak58zr41?{TOgFRY2HBXluPw-O^mTqi@KWDz@<!i(cg4W1$sQc&{jdsm+UOOKv_Kel(17b#|QpbQ#Xdu-o%Exnlz-;32DB-x|^<6F3(hW1QKJ9`s8qd9pMW(&sIzVXA1jrD4r_-+<4T2H$*Zmkh_R_DD_J;uv|!BpUp%ws4I}B!&YgDVp*|0{nQY5=VV}knRof3!&7KVl@WHeV0~E=(tam-!YlKSO=BXn7Pi;vbQNSpLU%uN{#vc)O9X<^0;*Wji)Da74<b>J9kDu4qY@?QCZZ++vuBUy2y}y`8pikf1kDRNmcwTQQ3`#oA(M_$+a!!l;KLH3yq&S4agz!ue%8lS3p|>(H&u_*C8s5^a9@r{1<po=Bavjzx8x6P{S?30$;cZqzh=30~jXl9f&&o&pU3#Yk@wF)dtIGuFw!80Vkt|ZJtaEg+RRK@43ch_}|b<opoKS)zRL}vP`2A=*c}{oWp(!lbfyUT0v{lNv;}3V^Th?IuPPr{I+H~>xbSi-d1j0FaH8rZh)p3Ud|0S>LY7BtG!Mw#epK>_%uTk;pAgtzhRxJ3pmuLFH4@7GSo(rXnesq+QtU5;m43R!W<_}myH6Hu#uDs)~IzYpR!kl$=5o&BJ7fc8uF^30TnC_v#uBPbp}r$U+Mvxc)AB^z`j?vsJscp+X3(s>&isP+8zIQ7BleRKhwj$c-DuusdxnOyr3xzfuPRZEPOi4E;X8io!1+%brieBiEGg-##zucSkK*}$7nY=xKVRTRu9MO#I@a-@yD>ra+-0%=Hqd05Pfh-vkVBY_m@2ym0M`1wk4Ajk^*v!5Z>h9_4j~!n4ll%ivCjSCGYVU1^;ObqAc-}(tO~rB?DWeeBgabq|C{Piin073sKIVy@i8s1#P3kVVYdhrNb*nirv!(QSEOSf1qq#=vmjnd_uQb$RK6N0;71NI>!#Ug$hb`FQVW}xDKJAB<nS;;CH`L8HP}GEMkeg_$!R$;@SjCe0MlR$PHyb?veUaeS&aA3T2=LYcoP&+f&}rcOrK_nT0z!FLv&Mhhs&BG(?p%j!<C}WdAOkX37ZD<$nQpeZnQsHnpn!?Xa~izzKx9^d}n*1YKo1pN?Z<cHCji#_2J;N887jw$)N37FT;=mMH^59rC&WVRzCEi~RTaeEy*zQ!KTF4cmu^;^bimb8WG8?1jPwKl0ZneVh~MWfuEV2yxw$EsGHio_vI#=i|YJTd<Nx`az<|&ZS{(e4{WxSA<9UACniA9tsQmf{+L<$)rs3Z=iwzYYLhEsW{`WBzfMph2&dN|AtZJy=?}FbLqHz!#&Ha2N#@uwmR>N1H<8Lj%f_?K#))1Yd=6L)Fl{L9|yLg5n-2p?pT4PJRN`k_7^G8Zr`Mg3la(L8&0O#ziAi`Z#i6%t7W$j2Y`Mz!?-rycVkC*qyi0T1Dl1mfz)9oWCSMFfv~xS?4k)z!jfbg5|3g*f9pouo`SB-#aI*;Ca<Sm-=wz&V*@Oz=>1oIP3F`tGpt88Ov4GulQTynq--7*&2YZc9hkt~>a{%(whU*(KWODni?!d1O}*R(F*tg$p26kIMj^wEEdYiT`sJKEq`~55ld6A9mtx2-h%--y@qW{nW&HL<nGnc?I&cAzPesGs+e`fRYgu^KQa>xi$&C<1goo*h&JG%mo3S*t1%IL%tn^0)MZC?y?E8tSJ`<_*>_!;JBhh0_G0PTw`oR1zEMtr$g8Y4sSwq;;r4dNvo>zhd>V)PN_Z3`^GZ8SMoYL}48Q<piTUeySGHx7z$8Z?@r@Wmy&aRBgWagAhLURZ3EZ{gp9J71~th3M4y$Y^BAgF9k8E#?ZO|0Gk)luBht;_?qaJ#ve=C~6I&XEoWGlkh_4~ChQIXezh>@Sb$Gn<U6)C71rQI^~MBvwf6I=<(t119fPG@+^4_Nq)kmnS3^z)EB<DL~v6GE+9v9DsoNc*ekNYUpX<yYzOzt7b*}EM=Fm?KpnO0*dheG*ax%3~TCiqa9-N#IC|9rt`gzxsaw`6{$_OO0f9rp^)+}OdygKg^#^RCc(-^6(Q~8Q^D#62^~ds{)h20U?zSFxu&78=f6%g!0qqdU6s4#knH#o+{(FqP<G*Q$_Yo~!0NVT%`m7Zm}pc|4H|!O@PwH3)sRp5#g4hY);B3Lt64Uxc9_4MHaos4!cYGn!v))3f=N;j9GPgBaE+sI+){9Yc0ajwxU&-iZ)o|OC^YmiwCQr#rVpWzjJnz^yVI1io3dDtEF|mAruNi>{*;BwK(`QbHlH?x!M@jEX0!?zo*$j@-@MT6@<@bsX@_)NZx=T?mL+0s)KE&4rQ}p_r>VW@l^l^$h5Wtxh8ufl1)>qhc~gmTqED1C^ln-$L{cCDY)t*g!0tyWFa<%7q6>^#8w^TW65WT;lJ*5Xt-z<>m{z81Tw^hnC%9A046&H;2snsBNvi>nom=mct*T1@iqb(cA9|xig<6dL<XlPvh~v(UG^#qhvzYzG6pPp{HXk<$qnT8}VGALS%w9-)>=-QwgA*wfh<zcSdO-3$u%=?LvI|{O3it5=u(Sma$JrSvE-O3ix%cQYFIG7#VN?PAk5Cn;q$qMgT8NsA)WqsQXIIzYOCXSx&TWO0Ox^^43i$Ct{|(Z}cm++WImK4c-jaZC$<7;)hz{k}Pp`*cQPr!T7x9n5Xu5FG><!Kf#v23L5C(;1oloSEL`;U#-Uw|VqFI|(4BO_>rwQgA#3q+LJP*3g$U4cJFHK5SvF0VF9oJTzmR~&w<5&uYtW?XaS1V~alsVV|)lC7I%o7E_Lsa6<n#3%#^Qg{jiqxy_j<#8uOp*N)w~YHDcWee@ziW;u-1D_luu}+vBTM~oi%yv~=&hY%aAig`fa4JJx_4;|KB0l~njjBxYyPH|HNr*Bdh|hel`ALVU(W;<t0f>zl&xS?zL;~vykUV+w~0rJiE0qggxaM$E-t$AV7;;9L9BkUBnMy$SdFEKp<e0T=<uViK@<+Ks5Z57$C>xj=ZZ$!FHz?5j2_2;k@L>s1Y)wJx=!UjH1I_k*5>};8m0v2`ajnImf+-%2y7>1x`5M01llRx?htksNFjpDY9K=STXT%~QKZ_(WRYfzkwK8aP8kTw`p4D<?WD$%lgp!t7$J?_N@hq|<RbKom)~aP0(YhtI?dm;l%sQ&Q=7bQ69dk5UHq~!kl2b?X(6xeFUwnSgL?4vH8c*DO2h@hAYGhnxhcmcmgteygf_xVnV_B!THb?la098W4Ltdd5|<|+%OR+HBNG^FHktUCZd=^a!RfMWso&1vfNu7w@qulh1EWOx8&_`#56!Lw)&H<-utD+51QxM1Kt%nl+1{tC06zoS?^H??`qgpiLj4Npk03*0Kh{GYP9C5h#Hm>!QM5g(dErVpXysIg1Yajj0^|y`nCK0N5729L8$}7o7X3)lzV8e3iWE6mdG|MFo96}r$V&87p^MaROVAigK$PyIRl3b8w0biV>Z;aPnp~&*10n}YU$)mET-<vqU9~39U1bB>0{60}yNGr)#-LU!;{8m>7YI&H1fp})hLQoiuKgcOoYW<*SS-{z@0sPGym3fw?C<PduYvB)-bx`o%L#1o=@;Umg8hr1UE;YihTfZSU#N^B#=e!Ho5*nCxhH7Ha*A}%7zB2A>mp*ojxkyP^Jy{HkRqC65%@ycmVRC@6y<@%xpJzoyC;gpU0pn*BvIYIWx`qdNUl(YT$E}F^h%#<hm(;CF7pQvI3TW*Mijx4E1&q#u^QlhR$U9l>S6Uam*|td5_|uHA2-?a1=FN(_jYkjk{33`p|%x%{4frG1Z8wgV(I$?G%5dv5uUynHYdy~qpnM8^os>BWHLx6QF?_s29>xWv`<Vr(mOfZeDol!f!6U<i~8vX1oGg)TmE}0yUdK<6mLb84<|ze&#2ZuQU^4ZPXUXDAcI@lnI6z(1*iE?5ShM%Nb5#O2ub*A0w(q^;qSJ&o;vc|0?gE6#OG7`a_<3pZk)=Kh+(_X69V+xt8I3rw^K|vRLz!hUE)D(#QBpI^Nio|En}3SD4<269Nm>HZ&->?V<6myQXpd1Dm6u|5etN*&@N7>^)JTiaSFh0WXeQ;+Ro3+dtqG`hs6Y0)5a;|+ac$#r+Xz1vf$XG?g??x#x^?`%t?mZPyyzR?e_Dow6^s{%4@*!?#HHbV1OzN1C@!_jcTLHkA;@uoZ{`A^683ubSjeCdyz=ER=gYbG|Xoek1S2qtr4zTLVR`lU?jC~wNp7s{OKWLGiB<fcgYE_n=GHzlR5XZDs*q>2Fhuxv5(9BKk2%>p`bS78G2Yl9bhI(idX<XumCDB_^B|GWKzIm?O=#rWD7bD;B}<}K*j(~|5p0gc6+}2#)OHQ`x#zbq64(|0FL!p0=I<xdM1hmd(Xmcd>0}Uu{kw6KaM;XfnS-4&EKp|ADbd-6~G|U(`MJla^w_Mf{)aQ1)$`;H4>qI&{t#-oE;GaCiz+C3?zR}#MSTl>2Ut(Gsb`G6LtGJl8{47RQMxU&{3xnlua+~qfBOl$9AJ|0Su(hCV=9j3(Yv2@b9?~u0q;=+1`l2Ba9pW?!T1E#AMO93k&x5O`Ku}nL4mj8>i^`Rwp!%iWwxHj@T<S>?)f03t)5z=XLrvHD*5YprC4ECPDOY6SZ4(gG4{fh!W4DRt)ODXsUh)<|E9vI9KAM9g#PlVG)G7)MApL-dfIF3UHpxP%t8Z8Rh3ND6UG2o#RkBWJeoO&SQ@ST@i{t+E!E~Sj7(H^svmr>@s-`)Y(zs`Rt73d7y(ePA(GIlfTRx&sB5>B6?FBDs-dsR^LnHR#`3dxiVUj=vyyksff}*7#mrLGssW}m?^?c+<4X4!ID-Z@wd(XG9eR{^Y1zl{^#$i33#k2Kb4>+hU?AVjFi&8lS@oImTYRv6kQ`#0hJY|<;X(#OO{drhFz+%4N?Jx%8o+n9gjl~r1jq&yl&)XABPG6K6nu<#u7D8u14ZyKw$7Cup^z#&kFr(T9@sJYjwiXr81<l>zg~J4V;$CeYpqJc%+o^`B9dSj+|{E@5uCFK>s-;625clr8JQG(ib!b-6I(8aZf+rO+(UR>$JB8Y>8AXW-t_ZC#5@^iUu}h?d9y;b|7Tuj9Sh}^~_k`?IS>DDPA_QXyvP4_ZsV6aQCcxuTnkEp7;wxE<T3TRX?oTJyCdh3xiJ?z@d&@4O12qTr{c5NL@h*r@nO<UFe2V<%U`@QVXJPVJQfX!j`>V8%kA4Rpg~}u7CQi!=tHP#03mrvF8ysIF8n63!J}Tpf7G86tDWS=sn$}7pr!)b(ELu`&Nvxtk`?cuy&BnP<N`tRRL-~#=*0yL2&=n^bl<GwBnYg?p!Lg$yAWei=B&5u%8kedCMkqRVe<FywS&YVk0}!cdln|bs?Sh_q)E4e0u4K%RB@b0gOWcgg(>6Yk&x`@K1|zW<3WhhNFb-xxpokdy~fTo&4?nw(n9B9kU`s?np3!2sclsY)UQES8)Uv*W|~&a?rp9oh>7!CU*Y~^*|zg2I`8)$s)JXRIZ5_XcX8ktcND&E)dlY%8B_XnBw%YKrbAx<nZXpf^#@Y6-TNOn9Rp%#%`xsJ7#cS5epA;LC^X9BRxVc-=8D|I4?P6O-_U*V$NNXq*KGU81ejB2bMnR%=7>?a?#L-AXovY`b15u4ISv}-y;&NQROVP>hGET&{SgGcRCOiZfsW81DMW}=EZ&Y*f`agnwODL9X2C?)6#pIT_<!9fK4Pdx{`P>S9y^^3a%Wb#GLo!@%TD<_u&g-<LIpkmjZKx5`JrNA&vWZQ#)!o*AR|1NW``>QX@P=5?3DJL)D4VRrZI^rKzQ+X_`%^;O<I1QPuzOd)-AX>k+bkH@!ud{d(Q`HzU<mWOk>(Ne9+$cESbBLT5x)vY#Mp`${hh`~nbVOz6?&EL2qW`TN3b$uA)s{_BJ<_iAxR!YUL_d(&W*1c<>&@?1?QJ-e#q)yGwTiU<xjtlD?ECgciQOXBeaFF<~$J!bec_RAhP7Q)~0Dy28S0UD;+EvI-Pk#oM|cWXG0cIZ7GfzD*fzV|E0ro{}Srlh7>EOh=BaG|Li$OpYsAT_H}fI>y*G6i&vO9`hiRYJ2|qnD`ZF~5c%WF4hyU#U7}8Z=Shr#QHIfBjMLD`DPsUeOwkc6p`qlYtf1qdD9%OWw~;JT6N7l9eMd=CNyY6#A3vm~z|#EV!vFbco=|UpqzYN67LUsPDQ*QL$Cxy@OE*S`gqzq?gTX5GzX-+j{AF09^0ZYh<MuVLo<&0$Hd8_*a(5bD`gz0~G<7W`;rtNQX)%B3{l5Y<o|b)-ypL=AS7#4nq~Sg|@?W2eZ<M_r4k%ca8juVM4Lxa=HrHFFaA_-yj}SAM%0yh$>$$GhGzpK0Mk%eBVnjWk85Ts?wtX5)JmCsyTFlLR{RKWCHeL(z!uXAVWV;p~elmP@W7HlG-dFX$TE))Rac)9a|h))a6Rfv&?Rl5vK-(Unnu2F^q4gPs`vByp2LF-p!R<1rCOGxu|5sM;6(ko7FP#gGnJ=qohCDi~N^T7eNx#kSUVo;jC5v$$Xd=W7>vI1*{(~AwK6qK@nKJHUfvviL6{@koetn%pQLEk-=^xQ05$(LmRpgPCcTyU1x(xq3~u^pEy8<3oVTqL(Gk~IKM>^zD7Z~{R>bpxv34z@rqZ<{#1Gwkn)22L&NseXtlkGTPiOAeM#V+ABzJaXIG*FJ1`b)`eFaJtYi+jY{gVb+z$B8;5$iX;fWGPwPFV%k^!lYu@PlDR3)(gYts)9oSCH*lsb=)e$g$`EhEltb6f0ty)ptw;l1T{2ID`@tHt$CsKzhuoruIh@VKv~mdkoEMyY&t*arwg9q<TnVZ#O9$+P7)8xkSXPz=^!O7vXK0zeZiO~~K$n0k=*3@^!$Rle~z;MpXI(~>c;PZ~nl(7jjYCznprcF}K<H7aU){Yf~5*th}6K23QAcd;8+Kx|xX8BN!AiXGIB)vSc#RxhC5{MWzDSNVpXXWrp;P9Q4?#hbTZk+(55OFYneIhxJtcr^J>8U}C>D5xoI7S3sSa`e9nh?$$7hAx|Nf<Bqxs}(FQO|WWJVnR<dS%P4Yqenf}2(Wk|aCl?~F}db%awJar@$J|Hg348|d<`QTN++M)5=v)ATg}U-B|#A2X$$y0$>$N%+fy&C%k4Ta7QJhdX!o24?b$>Ko~m_K7lw`BKUW1=CJm9HmlG@KX9Z9CmsB3S)j!G63s*`g4LGP}O)ld>LBVttnOm+Hz1}Q&jD|K92cokdq};XPiQo?`FB{bCOl&T+Lg-;bfO+0S_H2&S%K?Ve-F@Rb{5g3M?1t&=-w~VnPA3L_wee!7w%2@$HMjfF@<7{x3_RBS_py)Sm1|;jm^?Qo?faoWDTS8UGi)CQTLE)@g?IYGKt(Tx_$HXqUV43PW9nj&-(6~e_-8aU8ym-r*w`*G*V;x1EQsr@kENji;%e=UyWMP34V%&&EcA0mAu0wV3Vh|p06=y<qzLRr0cWRH2jZKV8gQ>chMl(+6K!mgHuYFaC4t|8harma(>doTdn7j}O!$sv!tJdH-b_={rVln~o#nA{S@b79DHnKEV+VOF-?vSZ+`^trk;?&g<IKx>VHU-;0)OJFxi?`PF1IIqM}A_3rn?l(7kWRtz=$9V-GvMBbw2(~OE803hal+MiHxpgjxzO~<g*Y!FIwKWs$%Ieq3X&Yt!Zt*(1oEjg}p>vEcdj)Y{EOyK(zjFdekAjLhDbcP11k#zf48mu=zG(>u<G1IohEd3c%;mw=y)fUl=vfQnU7rIFPR5E?5osXxm*oF!`j)|1C!07o+rOeQIDhVQQ|UTp+8-i6l`69y=L&iMnLj*U{%XvzpBzL9%1IuOmiq4QERZ^XE-)Q^3BBSEE^f3!As2mIf$jZLCi>rx(5+I5Wk_oWatGk7=7t(?@Q|v-6-X#|48N(8FKQ-fKoDPDM*O7Yt~e5^EsQU~&rx?7sB=B0I|EN20@OUVu0V9fMyN!nzRF4)Z71M2*u$D|985t@ka9(xbc#BQZc~G_6Tow5C)(QH2G68p3_*V3G^D^!?O~(Xxbk5v0Xz;^08_;fQEDnQSD=LPO?6xSmQIz28qMEs|aSu7)v7k*(>KOV|R-b6$7~Okp*+4&>lCO{XZ6eZaE<RIs1MuraWbR{hb4KO_L@%u=(AkS2F45AKETA11D0|0c)&a92w?E?t$u<mFCXo5+c8R4uzv{&8v2z+oZjh-r<5ljWQ%%&p8OObUoqX?~N%Y(pTVpxYLJV%fO36IHwwdDiP<(UK7p>ObNg$Jf_!T4xz+072w<-bxcLcu>N!(t}6C8MIzW4X41q*u<~K8W_Ny0~P_bxU(eM9;?$ftay3rD79g~+)3>OIC&CM&1ZU(eI4sCED2|GRy|ngM2|bhFXYZ!L(rhE7eJX=_e4jI##&udL8OeKnzs$vK81fYjVM!pdE@V*9#sP;Gn@RUr^}3n#aIumX1L}VnV^1f9l-S-XSJLTa2+x|7ri4<c2bEF&cQ_#jVmUG0C%T}8pt-tFpcpBGCA<Q55jC%$X(&gWDPkqOFUga2!U0$QLG;=pmexPWg`M1<W`OX`GV(j<OeI24Jc#|b@l_lDrLCAlW!Dmk=x0GYz~g0jpI<=>dWQmZg~+s?<L>)WF*2`m#$;~rTR7Krg`ht!xe$;>hOlk>{7+l5cU;wqWo>skIbiDp2#|W0_334SVZ*(x`B%$@EksV<{zlsZ4(VlxqxsJE3uV{-?#|L2i;dP4Hg4XG`Q65Z8Yynv8gknIZA#_g|0oo+`?^?XmrL!Pv7y)`xggTz!zs6N;Fvh@6%uaov&Qqslo<sMi&<59e>y@4l8AN;9K#Xv<{Izh4%FDUtSkVP&A9(KtHvIN?AlSaMOa^Tc7Q9;0z*KSYK-~oP0v3AYkMpfMmYc4RuK8QrtjW4jT5QQBdwUkHpN-r*#Y67?_Q>h&Cfd2|SW~^|8aa(ZKXg=hYXSnxHS(fN?rnbMsmOI-btrbRmP_gGV0)EG9}Pl_E}~Ilg(>HdIQQy)YyCH|vNP$@Eey6E;9)McEN}{<T94{_#iLtDmp;xxnlQ?;NFwKvMBKGyTOc@qh7erTA!sJi_2Bnwrz`-+}(1vtv9N41>{#(68$m7Sa|#T)(O)f#Aj6ax0>~Jyel1Dp#6W*g?Se9VbV{*)hy;!-T2-eV%6#&i-WmsGznpF1iO+^nA5?cX#FqR#uv&fXKDC9DkCisPKhZWI(Rzzb}FB9+sCaoZ*9r8&fY>i5v=TYwJTY<l1+mc3C3waIwKVL5*bnV_B>6KzY!U-Rijl=`jPK$ZYLsfbl*3vBd!!$I}dGWKMGev=~c1L|kHYM%dzC%p4g6H@4dB_GK><G(WF21GsgEBQTQFXur6Ry#HQ({+49)idKk_APDB1586i2AwMZ%se^*~B3dY5p+K!ODn7!FoDrw8<T#sNBrP31hLvCy<JFk>Wg%6_*99WN;JWFnTk2NBV=>)sax@%U3EYWB7pqc5X?#x8D3jj!GEt%I-o*kS5~wYd6B*j1Mk19zD&dUmX&VpLK!$o06B?)~(B=?;GbTp17Iy_l9E5xI;j()%hBd}4)s_n-7Qk?zsd6f?68(>`lknjdb066^sO`_=9FEqbqEqbm+zyZuVlI+EwqB>cEN>nSGsP#bwR)@A8TYztBCT5?%?=Jl=EN@U_rmKVKDFdfQ$RvY+&%Ma0GT=cJ5eV|Qo5x|V^Nt{2a&x<WSVVk)2ZGRah2P6zkJVz3P_~`N?O5#lV-{9k@LOU7wt%n0!BLcn)fEnHIw_``Yk-usJxE?Wu)8PcJ@m?Xv&wFZ#M5!GNC+T2Bw^=!ZH4R2P97e+6(b6J3vXCHp8%0!TdV5E@O|UTZ?})MAbLo7nK?^>nVR7Q*v#zPz(62D}u@*yL+ch=`CqfL0Yg_bsZoF>;k|7@&X+*PO?W*A}k<x&V^#V`8|u^=Zr5<{K&)veQ!@LloURU&Ktq{-JK&;!Kibl->iZ9S;H7FLYlrdO=M8WCov7K50w{~qw%WIP&N*bzUFx(bm%0s!8K5)ankn|isl@%2L84IwZJZnjk(CyX7l34jEXK9X|+t1ST5v_@$8%{r<+suvik;)zn)7#6<@DfQSJ4U%<J5~6AjS5sFpSfb%hWAjKI*Y_q3&+^;3w6&~g}Mky!oUP13Zq5|CW4pl&tp{H71^;o)IH;~J@n?D0K64bRqSGMf<T=afdIGqiM7;?o_vg!ntp{V0+60&LA-j3n^F&Tfsm07F>9K*LH%NGQo!M8u^=s8sJ}*u4=t$BLV{pGiffC#;Sq5}0S_o;+AJC=n<epF`)aLJ`pocSY%=jM=fFGbdtIrC^N$cZ3-%gLVdt7e^kbL9>ATRmOwDfFqSs8+MzV_j~ESC(0x`C`g6^VRzCNGvcIEt&E;fJ69n*fO(54d%9|B)R9g3&AA|r6w2p4)E?zjkEzagg$RjIhAHXq$or(3{hdEa!URLY1%jXFSv5`XPsM?T<zY1(MBwUx>vX*o6ifobsFjfx17VSh;U}^nl_Ly!U`n6NWq@VXHvG<)$>e?WJQdZs3f37`!I@oP3P)gxh*c+*NrFw0TA)6ULW6{dgV!zrJgZTw0P6i@-*ccq6A){6v)N1*lZ9dohI@jkIx(rob`*q96MjGrU0gV*3o-n1*;Y6zn6^tS6}APXLDQzmq^^5BQ5hN+BMYx{mR4(VeIDtNqW4-OX>y5TKd=dUgiyMC6dWE_5oiFdn;q3ERX1NufWnIL7NA!RQ%fm>KS|^r)`$u3s441b^p>im@N_7(I`1^`I+nLSs@4_Fmi8jE6jnk2T$dm4!#ioPf<s-N92N60+h3PUv?v`;-B_!mc2`LtOp}8{!2!Zhq^Q$U<Y?ExF~A&dH3k0QeD6UBd@f_qkFZJU+T2*ghf8(NBRv2E2?{_MzNyBmDZYwPbk>bp1yBu041hGm<}bDuz<>khLWJtFzh}dL%<=ho0~Yx1bjnDd2j}#jq3L!=NT?I%z`*b#-S7=gB@*)S$$w9>02de_&f(KHTfTd6y6F1p2L;tck!UWHH-B$-q^>=E2Yt@g5lYt}F7pY{2@44xyXlnC>Bs3hp)#0gQ$q>J(VaiX>GS<J`{Sm~K2na3`O!hxjshI(_@Fxh24Gll5O9Db0@^QQx1=s7bo`v}vm=8KQVCx}2}8ue_tvrTlMWTsK4+9|8@A~d8s6;37(NK&H?=6Fa(8J2uZD~tBZUun5cp5R$s6JCq5EcDHz9luE6>=nuyB-ev{?7AADUWM0r-%q$EA=dzsdfv;W-IsjPCF7`Qiy*gONgpPH<4*;K!3I)LKYglcJL<n0k~-Qo$6qr%ds=Cktj^Sos(Vith36@l-Z+bWRr}Qc@p!jfk-!Br^HMwLGr-@2Wb(JOgE{>8<*DW_4zwRL^i{T(?K>IX2_d#B#>y^u2rD*G$3=Z8A!8KKjq7oRBszY}agmC8f==Ath24VMPVxZ_VdZHpA}6&_L-w=<f_49jsXRl%a@-^?pWZLqjul3YpGlkM>VULjAK%F-;U`x?a>Zb^q2rcmB9srD(Y^E`<?E|Jz5rcCsUFnA36G^A+LdgD&p6Thr#(4dD;*h=@o?|7?f78W5*cA|oGZ$WFJQ#UP%X{~+{#&*gl6>HPaON!yC=yW%bA^{z1^QNs5a=%a6HEG%>b{5T^J#{iKqObKa({XEk6kSF;~C#6P$w*m<VM4)ptoG#MW57{Y{JgMw{@BJiu{GZR}!#N}Tg;O$=57$W%6s~I*Ar$cn_(Xyi<VV;tzDQy0B?HjkJ{WKZo>Mpsvo#dq@pLq5G#?#S9XuRP1eS2t+sHaTBzPtG@{bNXZ>S?V(pK0Q7z}MFjR+SOmQAP%JiOrz;|00-)>{RE0z&t05qVQPn<_iZp%B#g{oa%~6<oot(}6f@arm*0i%8Qd3XZ<G;L4@e1s5C2f{B8|Wzpx!VwO(Ie%jSFgb}pyYlXuSu^uw*2!R3ug<F3v6Birh*lpJob5diK%2tIf6}G9;#VU&SV50DyPN&1qfqq)ffqYucfqH`6^mvDPr?bAcIm~@MKd^zGFMeX5SkHb))CXoe2<sn$^Z%+s{AROx2>c!Xx*T&5BDI#6Q9L9d2VCQ0F<X=NKtZFjrn4MeHaqc!6toXT`Ve{#)g!k)7u8a`vdM)7gK>;;JYWl!Mx!Rq6c08Orc^kft(**v3}y^OTR&WMXyV|lTitK%j776aj^!-Hs-|vWSgj8*2%xmghOwn|7HHV9D_zuh?iLMgo|VS~=CB7)<$<HK4>inUlSVsMaHy4Hu~0NuYjxVxDVX0SH%H)i^x8*RlTfRI!(|gL9v;#q!x@(FbICB?rA#|f)bgG@XAb9qa;}dW&l&GtZ1k(Xb>?wUs2ds1@N7_|l+@8OSC_*<j8`kYrXuR_&Y*NU(=`Znr>+Z=c^qdS<@~LS1tp^{2=JsR9!%5J4@{V#0txoHa31FBod)jBskL@G9qxy7xH*?~ExD*}bf%@Hi|Pi>&48<y0vNd15=J0mVE~15kEK=G{u@YB6I`-6rFJ;h3ZZNfQ*dAm06)RlI6RQRsybjW8Ud<=F%XS~SuU8f;#E{+GL*~(doR;C-Fxr+FUr=Eo0)d+TaNdIes6X=hb+8?w0F4m@_*1F4FBHY!zU$$YDdEmZ->xs31v69KXp#|dB&$(_+EP|`>BAw8(S*!WRJ1K24nn4XY;1?xlDKbZswT0Pdvi*_cun7pxst{FSh9X-J3FI5%%?ek4s2k1*zK6_iot2Z;ZEr1=z)|8Hi_{9lPJ}nf+WxE<J8Oa-HjsXjD;mYf+^<+S4WX*O>IM`OkYzM(fc<-i+COHebCEO0hl+CX^C&xZehx#{DdEJawIf*1e0MWeSo#V@LN;au~ZwUf~Lc1WRWMifzRi!Io@yA-mqC*qaY%8FwDyf|@p-XQ^W7&GzrdqKn4oHTa%Hy%%$HJ5A`dkMpt1XyJ^O$!BUs5KL@mgY8<ehYCGV@mMz~8xg8h>JwXgOZ%!$rCOaRd%dEJzSa8`QS3&zD5?W~kJiy~NIa_^t1Ou1sknL%yHRS_*OJ5Huyg|i3U;bi_%JBTTcRjOv0O&lusARt)8URVN-{BdgxEZk2n3KXY=(gWRp%+K<Y2E}yAY~yZg!;E*QDhry*9O-rlp{|S)FMzW>cp!X{Oz!R{W)5s8V69sTI~hu1HP;qg65#=1itmo=hf_VcdD(Jj4dA#>DA7NUVre>6%{qs^IXNL%7~9nCm#sR>hX0)!Ko8I2Ox6#<RTZfL#<6As`@E*M;J}U|pX~CX;zGn7yM30hNH*Vw<4ku+$BI(MIxxU7$Qr9*wykHk)q@-_pjKg;7QiY+rlCUh_S8{&I5%bV!Y2;btea-T5H*i&X}`Xk$}S-Do^H*83R0*=&y^yTj?cj~;l}L1>xF#&LEP=bVGJ&8Ty6v56pxr|49>smC~KE$5O!85cZxUOO?0DKoJ-O_t2#@TRd*Rb`WQwdxLdlTjx^dT0&@#D>G+!0x#h@npNLrLGrjSM^~^LIBOygP0@rJkM)SHmX*~CZV^;Z{qME@YJV1*pN&CDu&35L<pq}-Oy8h1Er3xtXFNo3`|I5J7x$r82ZcTa4=d|>G{gAs023QacnLVT7hl8Xris6k}xckv6Ifx$S14dP#?nu-mNb0vTORl?9~T|2oSSM-D^TDrKzaYclkZrfS?1TFaRJRl8NNucsLqO<2)XIq@jq@N>GKU(NaLBVk!t_tT9Fbp#c~e0RRvIwi0+i38Co#XMPL=cVc1SRH<zdO8rAC6I3<M^0X&Bn^%g|z%-OGZd7{?7Zkv9ifHaUGIOjlXVM);kp};}O8Fmca1!W&XF7vs$(TbozD6l2BySG;Gt&OW^M`sz6g-M~n08>)1k__1h1{gi1QgQe9_<j~eleR4au=BT{J?hoU3w~NbxB;`NHfj}sS2#AGN!J{@d=$C?u_XpyM^<cCGFC2HkbQ!SyCZx$LO&rOaq|M-P1Wfq37_3TV=zaF+oL8lO1|+6pw5XJ_q32asXfu@Xd>7S4VeoQ(B<qs!$JcO`udh9hlQ4sinxj-4)$T03SljmC*Xwghd+&XA;y&JW#)tOlaRL)sYW2<wGw68yAsNx+ty>Cn((Afe)$PV*UyJ^qPMwAMpK^6AYP4k1q2UglKMFr?U9d{i{UcB(z*K0xbH9*84I^h0>C$WM)CT{9L3s7Dr7U_18;2N8aUe3eK9K*RNt7y4!@Q@Y8Vrq7siQR`1NCZl6@%l56T98e!aPm-vi*wa-X_8P*cc1XSUsQmmxna;8O-X686r=eInipe7L~oguED(V!^}YnV?Av0C&Q1~KDJLWS9%3RRV<8!R=R-UpaSS6kWvop3APDO2p$9~vqnSd0$KFSx$K<uKvx1ZD**?aybe5IE;n3+}0qi<1W{<v9G;_b+)(Z|Gf%_n|oqMi&z&)V5-w8~&!&(uxlidJ%YBXrKZ~P{(B=C~Od`>yr*w4VJGh*OMDJ3h{7BwG~*_sn#6!J2O*;g3CZgS9IRNH}BR8piHt4_b^O5p&8>o7m54$x<Vv1FA6im2$lxa8tLlwv17CQa0_A5T{~$M<f4(ij3=B5tBo@mk~W!6ySZz%@&YVb?1`lZ^nhB8Ta#N60W@6a)?C2dl+Q%8lP|7=`@1smpHH!=(@YBEPN){_+=|dmT+CB8TgI1d%)o0h!;ZNRl@?^QAzDK=F`vk--Ys#Pumr~f|7zC)*;sSh307n}JZP#%A4rcrF|9wOWX@|xwCSwODkE7h*GuyCF>%jFfmop@5UA`UfnN3pj&p-;_+V}F<qy?!(_tO45bO^%zOr>hfqEW^Q*qY9<hK;ms=r_rbWGBdhci$(;Yg0}V+aS6AE^M2rwhwp(6<2N0qPHC06%5CGOIp?p<R7M6_eLhkuu&hyEYL1Fi+lF#wP2<ggx*_4i6yESCf&rOvLTr0%E!_NVA_V@(K+;wwb6VM!XE~MZ{Bt;iYb!SMD)mUJy|@*$;8@Y~F=-tif6QSL#(K6TkQpJDs>tM4t6CfjKZB5I%&+b6Qqz$Y;{H1|gYYmcwFuVKN&6U3tEm0isb!44KkI@}5`m6CljvD-Mv}K^#oCniHPA_&o}?nAX?G1nbXlzjbrd0)E3j_UChz24}wL;g?<4Y(AAs&Fi5M{c?K0iSPMtG`1PyE*%Hk@!WMLq^6tJgiY;GhuZ`%D36~O+U;jMTwU8Wmb!&)*3jC(7_GM6+|c5}DOI&HL9WoD;1UXyJE5zQap9{9R>n_xTxW1wN{$7<kf=`R-v-S`dz0w^(zcqS!%gcgqc7-A0a6XBR8n*1WZSX8u)vT``q#T$Uasq<-+C3O{|<H{oP0LZER<4c*>vc8Zz7yVXDiV;TWBhGi*koa7!$dWGn%F1O$g8*ff4L%cxS;P9<)ytukz}i?O_EfL{CWE;!!so7N8L`s%{*@ALM}7j(FQ4N^c1=tDwaWhBHLO+x&9YA*C#<xEV7MgvW+zZ-vh5b~%<!#;AxX{;3K$ta%S)u@8aoKu@scN!HkUM$kR8r+RG!hQZsp!UPf3D3<@l0#*lsUYD|^K<zKIJqY#%lA7S#$U|go(}z^by{c0Jc8rcq8m;MUM*M`8(V04(V%;5Y-$#cVz5U>OBjR*p+z5>;dNtDmoqm=8Un1P2hc+Ksict7T>zBgu5kp##o!b&dIfa--8QmRsNNB~qo9kR=fbK0BL+oMRvI7?XjRnkdRU0rXp=jFiG|?#&0`JL3b!{2*3Lw9a3mMM<@XyhAepERwQ4j-bjmBdAB)QeBF-?XVGs@3Rf`S7#Jo0k%X#xcam#l|MiE6Y)4li)`cBOFQ=fEHJpz^KF0a4AJYUpxj;Q$Rqoa})%8i}jg667UDwGvL(NiRvQY)u}a{_EdG7jnb&P|@YsCW&qxO(HkjauRX?C3^hG^^5|iY-P3<PitWxuH?cM&EM=YEvHa`&g-qw$A+!?{2r*&`2xnVGk9-K%P=HQ=q><KW1kiHC)$b3I!hLY;(icRruu{j`U=TZ51QH(lm#>P;Iwy+EXq=;4^mdRFyNJ!b;WA_p=fy5`TvH8dkc?2+IfKi+BD(a?ZNLcq|6HBP%K{`KvlXb*%fH(N;hR#*M$vPk_h;w3A^6)Vna?iNe0O@%>br37x43zV_?xBH=PUF9ja1pGdm$$tzNVioVQ)l;1z*k07DE1r=}_%BqE#q&q7w!DW+hR;i?b*q}r9CAnh{uDl3=CP*TCI;i9u5iYAVDl%P+rG>4mfxe~Ny88gduN@6v9K8aGYUot2UC&KH%xjN6}hTy#O$C2nrdIvw#_GM}t{olF%25UHy&?ze#oq@x&OZ`Xz-Qy$*aLdbUL#qn3*}teu#@(5~gfdSsL!PbWj8R4=_`|UrzO`zQ_`*vpR^AQkQh%4>PHmX3TSjDUg(7AK`h%i8?_CjiK*C;9)ox9L@U1m5x)QAWk`F8L=u2WI=_RC5;H=_~6K$AX>2ETgQWZoHOtTKkl(x13SE-jqt$Stq0-@Vw`M0@TSylnVw6OhRdkPTdYHv=tdV3}-rg0z;eEz+V_0=A!%wAKv9$L6^pHvJ63(I3Uwr|jT4BYX>GVX{S53o$Gm?@qRJmNt<2fV>~8bwtHI%-?4*d0hw8QL2H5YvB@g29OQ2{>zm(B7B6&kw*@9(*aF4>~rye1Pl9zmNH+G7qjdnzHPII)XsJNkD{fmB-OvzcU)q(3|*6?;M;p0II+)7OX@FH+<)eh(Ng@E)Cf8qfYYB{h6{squ~HDjC(rXI|Qyhs+a_7Cj@)F!+b^IOyYi2ba8awsN#Gje!F@cuQjpu51H@Zp@ppH9?)WJ@xTR0+Tj0(O-Q1uF`S)T78$kx0tnx3)+hzSMtCC4=-FRK?3k!EoP@_v5(AW;`zk(Vu6cH{{;7|aQK%=(<SeH>KWa+&L!x9J=zOzzoF|o>)XRJyi`Pqt3y&I|4B4D8t!9V593eceF5p@MgtV%7cf!l3<bDX3i#sJ_Z2nCzG51sz?||9&isnBNg>rd|M@Kr&fKG?K!Bu?V;geDJqnwM}4oTekE*fD&l@2EF>o5{%t-APR?&&#sZT2y7txn+m9Ok5qwRaSj7WC~yq4-xlK4Rt$>9ZZWy((R{nzxUUv!6zBR}~^4xKq;@ou+!{nD3gA*X>}GZCn^M2CC?aHF@b$w!ghjH(Wjy-a6r_x*G;9G5d#*`P7sU9u9<Hnt=h-4MIH>_}5$Y%gl6`0tK!rk!~^MjiMS|-z6&f=i@URf^2vIG9)8WW&t8Xr^R65yPn8m?y7x+tK5R(VNKhCm=h^5EOQm&rP$lBc;vX5zQV@E!v|5e;WFm+r@!q;TI1z9Ho3Ixy;v0~H{NGmQ@>$e1sLDz4=eKOh4Sap&b0vi@|PMr3(Mz}LD~o8f*vXZmz3g0GZm|O1L1>&|47e;EZa}>JF_%RxL>D%zTAbt<RZfL@%Q7O1VJ-mKP`*DLw@4qv7o7rNon*_DnYV6nMjzg7Z6}=)%EnB+@+%Q27WX64M7KH#z^*2#_~~LCEyZWw;!FPR23XFY^HbyYT0y8LWZ@#0~0B2h%j{!6gju@jy`{jbB~jYTt*;*f=}|CfPkEkNB~*;TkH?vT#b^zQ~Tc4eQvP1_Za5Q%ViuTQs!Jx(v~cm2#1Js-blcUsjqM5_F_GMgeBiQq0Xi2f<xqcR=9P8R&Y7|S0d8qy~R&Ks^xXvGniwU9ik<y0Z_6)Z+)&hMf}3x<jexc2(!&!5MWMFeIPk{;OMbAo}(Em14l9Pd9pE_%sH2N4>Hd={*!)>;m8A5qj4w^>_rSYQnb#m+*)F(SEw_RI8OnITN^n((meM=mMPwi6=c7bGDb?9w8!6AQIu_K*E8Dtwq~arwnoKe&>9C=s~316MZNo#0bsfiY&q5|`H4OUu$4`ogZ%%(^{Oy!EGu#hD9ZTye!N{u!i83?9ROFq@!!}ru`;n?&2-y2wOE5st)fg+c}u;fo!e%B>VFhRm$8>20lBqp-`;ZDrjkK7G=Td1FYKG}GA;kHq%GOhgM1P?QYhKgRo&>M{aEy%+Dc`4llU^aYNzsk&m1sVIB|(SeR~9alNk|sc-7bGb;gTJzJAP2+@N^!PW3<#AC{S!Yt#$vNR|euImK#~;#x#oa1ib{>=&x#E$P)QP;asM1>|`*HuJ%2G&v_DV&}1#yBl$9I>Tof!2(2%`gHmjY1<!ww}C6|(NJ{M6>xfgu>>My-DFpX5{y%?C^jZ4u98dT8Gq46HOO>Lqmq1D`!3e@@(U;Mzf(HucMi$^dflp(SWnolt5UvM-1taOFwEdyA_Dza$GO&q%Tb}pmn+6R((*pG>R4y_bTHE?hB;E<VVFSnrTGxgV450j1UzbM1Rh$RmCI~8G$DPyc&o&kCt;)hk7I_JWEi)L$y)%s9mwj@Da_ga8DjX5kh#c${nHqo7Sqn4(6*us2J5t-gMgKZ#(gYNim!g)Sy$}^^gsbHgRUrB8@5PkXIQVG@F7r!7H&7;wrrg9UOkq^b60)L{O^LFsjlcs)t*0iy)e8M6esbwHWE1QuUp(!Xq0=zxZ|x5%$5A&-<ngG&w+upQi=*v*vn4Na`MxJaCg=N)5d&MS<lJ-P^%qeSr&DJm;5AKNKsfqKu&kLFp#n5KJ(3oPMHIG=i<N$(DE$&ZYtYWri^OyN@d!U+-H5rYI;Z>Bp>=UMRPEfmqMKAAs*LK2xLv1i8Ys)%<?ia4!(ot)8n(xGF;7^fOcogf;#*o#p|LVsBm9FC7$YxN-h&A`A}~Rpiyg@Z8lq4hRp3eeqwfCL)Ef-xHUYAVtqKMcNm3rFv7iAH?fQ7qESC^Sf~+sO=eTd;>XzRa9Ckzr~~B2^#krdiPGU57#)r?6JOHdIUEkE)26k8ML>^-bG?4KOEV>~hdv`qT{KP^CvV3l-cwXPY_qB?9(mq7+Z1d%Pwo;gz~#=2NH>Y7HKdjAwd=GTt`=@l7qfQ})z`GOc~Q~Ne$L1~jzf?dtGrkBoYCf&3$(6$Xp^L$NEv*>fovvnJ%FMBGbpOjHvjiV0P?X*SN5hdp|q|e!0uzD%$&m$cX#={S+&F0U`zBaIG6i>ULWsvg+vl`X=Rg$?cgKg76FAiWg^Gcs)J4P@cK8J=(DDHQde|4eN-9r&;xx`^gzig28;rt33K0g{l?EQIo~PYCsrZS+(>Hd$C$mSQVc-{L*FiD?ktwm`{5z7Wzw@8_qV+}@j?R|?f48hLz+4Zm9}<@g2xFVL5QvDfZzWQI^|<*LI%o1AO>W=05PbPrb98qARoQ-ado4UKsv#taRhPu)NT<ZwYgCCkrh`pFlOO@WF?Y{EDGvXh&v}}mG_?0_7O5wib^~ndR#xq`uOZxA2Y(Eunbd}js!~M))jd&f08D(?2q>Z(bQAqG(;<__SBl@q-!&TnYd~B&jlH}_@K5P;SGG+S?_^8K8GI`eFPFJQy~}00|l|5r2BvHlgb6$t&A_PA-1=1NfL?M>-=cBF;%#MSd)0lNP{$pIHRHYvO0bmdmPIUCMtwQB*(JlM8*Wc!&8bjO_WmKxE%<QYG`65{SWen%`5AAGr2lj+zezRNpK{lo#!r~JgMvH+E|%S5#wpZWYebf*5F8?FHM<5tIB1zQD_|PCciTY<Ql;epOD(Way!tMRX@qvfWg4so;R*3k9{m)OFDw`8xvr#O%TqkPP@ANeo`1@D}tW|RMcYo)xHkdluE=g2r^j|(dGma=-Wq$TcnBP`BASZ?5pM?68n{197xTS7&mD&Wty?$J85;+g_UbHQb4Lw@e#vH;W-y?Dj2F|D$$2{c;@|4>GD#6=ieGALSKq}{FzF=B$#i&du0GMeKy8eS82Z`J#>juh=;W&nznYau3Fmud5_0!+By|pjIpcE0|J$S1CeLp!J88m+RIaXvo|50;u^g#;2QyVWOHY(y!!SIZ<kAY@HggkqjSRb7ri_`!9?t^>8Cx#T%TjkKlh)6^c_uSc7}M0=*p99ruFE6u0dXBd>@91o<Q~v{90c~5xwdT3RrhP-j!>d|0Z3=|0Lfg!LwZb#$1>BNbSQ99~N33rWk`PsTMl00fvn1C+WzX`miNogsi&_7=o*~$p`2mhvqePh>L;M!relD$iRp<ewb;zd4L8DyKoc<^v^0br@j-bh-3jkn_9s9!=v(cSTdKviERvuUvI$ZCu(EQ&zo0rnD@nG1gS?qx510?kZi22V8NnK1ePqW?rnG;L~_Wry9fUL-JKwt#zXQAx&uWK&0bRK&pRc#66kWU6X(~gK)H|J;FS}PLY^{UWGAY-w4Wd&P}3raDYz3Wf%v)xBEA(tZ{*Y)`ZTy`9cbOpT?%h6L#RMOs}1M2+V_v}LO}ab_BP{0X9+d6@D-UAG@@&xabkQ*+8~fnyAi(5KBUQ#ynkJMQC6#`$2}sC<+a5oy5c=e2km%(9IR#iGQjtvh?Wj{<ih#Rr!SB)u{Dpi9!%1GFPpAJhR=ZY35LCpP9bq2G!()jxPEIy*GylLNe}K_4eC@5hVR0H7mFc(E_{i&yP39e9>b%SDEmV4q+ppqB|uKTy4~+g45=6hu73tptpuuF-seFV?mUNzB|46?iQG|Jq@-9J?iQXC*3NP{fmBD8_0F@I*9B0csaOF(j%}8mich&_UA=WgAn5##Fr6rh{sk%l8Ft%&?7JS3+THG9&V(y-x#q7Q=ONN}7KK$AL;4E#^s>UG8)r}l(=BzOW?@w;iU5B=b%m0|z$Wbt+1X&U(kFBjIMs6#V=$IS`-Cl~HRM)ct<yOQ+5_FLOA*?_oN8Fdrh1A8QAkp_MnOqVL0Z`}!lyJ<tGt_Za;7`X>p?qxP2c<*5%tqFsWwf-imOA&GeJ$p8ms~rPgT>UfA`L8^0gOIVUxA^?CBnqI_FDzonnUbeOfk6cUQcxKGZNr(E|D1@|cNj&0E803Q5J1f|mTI$WasFXB=%7gpGim%99l3k4GGYGxJF}8@1PasUhRE4beqBH(II|jTzyVX5IiY>I#(-fNqhD<o*JB?l;-b(Bv5ONf>uHZxN0jq;^;gP&W0HM|2aUK9@o+*bl226Sdf)VnHM}66u16m1O+1Mz9K4G6w~<iGWJsws!2$^!C3DD?dHC&-9uvF=v}4cVqRfy=L4U^b6ZyvIwO^e!dwjC@C)n-WuI3-{BtksCCah$R^r0|G8j6L|`39`oJ#FU$dfLOdaF?6$ZN2hIrk1atnVFttD?gLn^C1?k<090U5(hms-B!4NT4(=f`r?U*+lLbk4Wh#&}Ak-0$0yR0|k4PUmvG%Rd3z#c~`G-!UlfyK&$934>FqV2@K7n$U^5j}w~rHrfcO9fr1*enK=?1$Uru2uT|=m~NM%>UFNuJwTpqN$g#J9aMkf{~(O|xrOdTHL(@lQL)RjJz!DM(8IoE0gj8R(M8?>ujfeMpHxG$A_~(HS#Zth#V%t^Hw1^%NlD3r;#hzN+hGK%P^;*q`s1#?2tBnOTAqkI?u2LWb=4&dl>~2_afm*X)s#&8l`Zkec#4wwGUHf;hsX{hjll=BnTU#nqzuWe$5@o`q#J<Z>=zDcE2->H$rfcGeBmL3PdGImI?|MK0xX2xa!k$njE%tqw-llo4h##_$vfd#xWP1S?TMG<801KS)U;F(b~n+w-#FTu+C$7LGp~@o_cPX8ED$RXy+{z^^RS?G+J{L4mKyfG^Ym0sd6H<6d?e|K6iQ!K1kS7Tn51(bA8jn?r!Xjn1+PqhaSlN=!t~z7#MTkv#!D7f<Oh#MNm;zm?H{9#zJ&KTIP~Lb##Bt2^;I^?V9QsByD=RTC4IFIhgBE#n*~MUmi%gtVQMsjfXX0nL^(ua%C{BA$(yBhjI6}9dD=Fx*Jalw+8<h4G(KOK+<7%ebMGi4GMT4su!_)VDOd=>CCG0J!P<5r97epS-v@Qda6a|52iSjzH%O(kvWAuuy25CoddNUm7)p!mj52Gi53o}q_wD)oB!e=zAzOz3zFZ`0@V?ccI}6&6gzHgpT{eB}Z1B<41b6Va>7Ll~XqB)LgJz#&NM*d1GL}2<{oLzePQ$)Syv2=!B`r{#ifgGNKQYOt{0110!Ov@%G|1u&$$eT6{Hbz$R0M!sEQCvxc=Vjd&Ff1p|46Z&B^A$O_4JkisKH3?K4<4EDq$^uFumg<0R|~g;G+hHsee(>c6V6@CcP#(xY=)CDAxw;h@^RB7fD9P8#`1-+n{c5hqfifN7M%X?G=$oSp|2MH62vy;y<p<=1lusC`5r;_7xof*U{mkVw8rUH8feXWRg{wm4Y<5bg{Xp>?gHx1$ujy%XtfD?SB84T!G2(@ydOZLdg97)PgO9^P|^DWu9l$!ppy@aXE^zgLc}|U^e<slvLa&AUdNd1w|55_8iHCm~khS)ZQQb9Do%}t1*v+IfWq`w24-;U56n7;vT|<R#^HRxK&E~wSq|Thx9mSHfgrF6wd;R2t(@k1X$H15$k+uDJb0-NdT)82zlr;DmesjLfi484X858jvxovb6P>ctuEBqjc5T~EK2W34Cpf!Dr}xn^K((108%?aZ)WBs|37PzUX4GCS|yJR<Up@~EB9KX@ZYtzJR{PRjD0kW7O`}2kYG=(8TjWGH?RG0kAcA|{qc^3k5-bYSk(X{YMk2R$%*T;)0qtnLB*t?)`&+`X8G5u56R?u+aj25oML`}xm*=Ol7a&h^-0<mGb#NWda$|M=70;?T!f+6$iyoxnXwcajx&PohbaP7dRQAB-JZNhQ{eP9=coGaCRC*bbj%$c4*bo425-6mgi_q;)m(v=fHZ6B?=A#>T#*6QG6_nYb4Km3hQ_elV1tiqKJ)ofSqYM*aKJE0DJ)$GS)S#eUJ}&IO`;8H+Eg5j;1G%A?+DamPkJ;19A?gfzP9U|Pl~aOuf>LYKoGP$MCg^cEaK4}(~=Q<6QJ%Q{MeSGQ$DyJf$zQ$zsr{^z}vS^C4_TxK+3Xu{MKNp-L&}R1-k|bMNscXV;0a#3~oYnOq->7Wrv&|Y$m-@<5(kgf%uVAQ*0x~`2c&EH=M0yZGBq?U6=#s5{!=Y^(DrDsSWlz%$-CKh*bZ4gOSoYJLGU^*}zRuBFU&Dc^i`~k`h4N1<)yjPRh!jZ!8E+)p$Y;$A?vg)R3tLc$J@zjgn`#8i;MWIUhLRv~U(}j4v9T6&ECsDj+~#)x1GY+BQSs8=o|aH$jSVFm$9ehm&uZq)uS_ZT$e#7+^D82#{en>{nydb(k>xa-tNpIVL>-jd-EH*7(p<Y?U=i!q-jy>-g7a_7E_L3D5QS#au+h!Wt#kRKprYa)GFFm!#>#np(0(d~t+d0w4>vcKYdX&x-jxt=Op}@KdNw-If)b|HnIe(5+s~2pRV_vQk4&kxf=%!l|X<OdJ(xc9<u_eQ~LKBg5`^3h<K9jzzpJC8qp6k^~O_j7;ob69=yA0}6<9F6T0#oCi_1f;kR?IF#GhM2NNodN$(l$BJV)rjm_>8L|!$L15oP!;vseLaVhc$|+R<8(YXSt)Lf4ME<}jAs{pjr;H=?MO{K#11?6Tsjgciw++1W556v218siO47+7UNOXxH6i5cIyl4Lz*_bhjXtmSmCEaEUuH|d&L-Bl~J9T&BAM2W7r6EQz68u{?GKCco5HT&WBMJ@S3f<Yajgn`tzX5V_meG-@Mk|w5>+gt7cBs?^U*af6Shq_NO#Y#od%FK(^cX%Q23{V`0Cz5Jv@CxKIwITnzFwH4zZNUE?vk@sLtis3%Xflt$heR)=P5adIC%`y%+C3}sJ06r?STFsZ@3O!=Y&k)-kt^=GgJWC+F(^-wntk-<_SgYmvWR+=W_*u+xL9~)Imjy#n*V5Sw`gKN0?!@h%N6d88W**F;dc&V?_{1Ba215C~x&08b=7@z#KhvFU=?*g|BLvs&+YFJ=;p4tqAC9@a;?q>O%e2i9Xa*4R7`d63OD06uUC71JEyHTslVbAkd8*?>UevbYngk(wqZ)CZ?}~Mws^8S{_8%WYhz@-bLV}oE_p2iauksy-21VwB$bI_p0h688!6{)Z(uOjqgrIEWSxb1^0!e#L%5f<)J(X*`!!L`T~<_PoB8Q#h~YBgAollx~#Km0i8yiqJC#!`siiTTn8H>PuwAy&<w?R*DnF2Zu4j9!wx9^Pl-T&+j#V!Zhxwj6E%>{$b~FLt)mA(QE4e|@A^)1iLuT-9YdHLUR~o&`3dHp6<+YQR>9ZCB+1|S%jKFna@7TCBiT@<ijYGPpkx`HLfo{%T4zG+%xKe_WKvvphUQqjB`3j>66^o$ZPf@713WC~>B`53%kKd>*3hntSc?KE`jiI#xdum9y~|?muq(Yz61+4n1u&;sEeMBig1b1VL!Or$rv*x#%zyEdbh1X3OWit+AnD~`VHK+Yf#2K)rdcbOJ`}H@MsINF2`bIgK+g3gS|cou1?!Cf^Y_%#1^;@$B>{)wN$Kw5KY;S^(+kCo;ex~H0-)Cc%(v#pV+5+nwr~4mYksu%3%A50wLc(<$hH>8POglMwdge1KxFCa1OJjeQXZ7dAj8S%)2T9iOev0hhLTgL6;>}n#zu^PrxV<8!Y47$Ht0)w=d9cKaG$iX^1oy^tWZlwZ7_(;8^F<~kf6|1dnRhhd#QkWBJOgSJ$3Er2=myIO(_Ax;c|pAhbbX0hmqcT(a7$&UAT6vslZUT?X&;$MLsT1`wXl^HO}ZL`Y{tNh?sRSj^fD`)z<+A@I6?#sI)lcusJa_lQpRdh6^Q=qj90vTKBYM8bGmu<TE5SV8Nz`C17%H(K*l(9<3r)@fjm(aX9daKJ(V}jKpQTcpgNRvOSJX;|6bMC+Wu+=fa>n7p(HB8)`zk$7a@;0j*TETe+|E<N7*YMA;l>)2Kv^)Qi`SO0++RMMO9QhoEsSfoHwyZ%U^E&Kroz!qfp~4>)bSozcu8H}ynsJg7Sn^^U04Hw0UtGKkxm(~nuN)rp<`=i+7oS_@OEmFY)w@b8f0qjHBnUv`1*;ZAvQfEXz-;S{F^wM&`yPY864U}{9DN_``MoYN13QcrnYVv{)1OochHAI`d-b9_&z|3Q22B@OyR!H;e-XkXdp9nh|N?uGka5?Hl9U=+TTO*d)@4%+Ol71*m4@MHbA;zvw4D1#g1($njV<75DVDGziu6fU{n5P<dLCd@XCP_+hK@b9g1F4$4<m5D(ST;yU)-kbx3G_FmSPp>Ha+U#c;HXAAH8`GVw=TBED`w_P{7JV0>RD^DlBNA8-iVYBO=OTCI0{{6p0U|F<DT*&@)U*MFG?5YjY2Ky0c>MJvS%KU?1@KaO(k-N3sQ4e`I?&EOERj5nr@(MEA*T^;$Yc4I_%Rb}Q1XbU0dmUZTM}=A)>nPJaiK&y>I?#j{=*(CDUG1cZ|^p0H!BUOsb>)4oWmOz1-A!jthxDAZ#Zt5i%IBBP=a@zSW<QezY91@^1Q~opu%_jm6%rKZwV-bS*Pv_ddj>jRv>7XlLW3zqzlmPqzj8052%ndnO{OG-|^Du>g+sYDFT49@mOwFvG!V$1?<7)ZV=C>ASW-G_rwk38NJLo`By3<;N(UFMz{|~_#STH_t{l{X09jN*P&jWX_O5l{H-^$Ya;WeReT{{ujG=L8lDqTxT(}7+M9fvF5=gsiS^7uQ?1WNGgyxrJhUFI1Y96}_!OXxXznxXC8SodKVvgYD43ZPjmlb?0C)<B6EdJVd8?Seb6*zOkS4(tZWP$V^V{i`x0&1r;Yluk+KZtIe~NVVUjjXg(flNNNI&ZS;OQYgYRadst^ZkenFs`?KUI@vS5Rx!b=psw$@>3Ex4l9i<}fz3iEkiAwp-Z}2UlAD7ihb|;^FO17UlVA;(Fbz*vA~^(#53-E^|mgg44dBRqs3eDoODUR*B+&|9sdAs<|S=keX!N9B-xz-bf0yb|c~*9ZB6g_st@@anha?CB=pVua#kZv~E%h33K9Wo%s<h{ww9SU1A278G={DevQ+cG-O^p4b%IA5r|<@@OJ#qe<U&Z^Mq@T%Gefv*);J4v&_;3s{{<+nQT-ThF^k)M2Y2pL>=2+h^Ny}o`3zm4&+P@>4BF#F=DZ}I&?=j89}Q(wnQibz<?O%%w4&xcvh8-c5`vKnod**q;(l4jUDC34B-5k1^!PJg!P4C?Qg$M>Cf&GBX0U!3Ho+xH~^Q%p1ak$Qm{XNQS%B<twXm<P2jn&;;NA+pPxs<CEp-$LVa0JLSiI!=N*vcW6`Qm8txMXE!)psD`c84jQ)!xlICDU8_4uzpak=zx{oVw#JHxNI!H-K!LTBp)RtX0YMc_%bZS6nfyp}-h1ew1k7NB!$u&^X;Su^Hh6tP$t``QPu~!%><I@s9NIJQ%Cj5HRksp?ahxsV5nXQ$?ZqjPDaK8iO!6+BQgu2%P`UK+Gqh^~XXgcj@{5j#<^C~||E<aiCc$}M=&e)NIM64vn6{F*p><EQDewh5=#wJMF4C!F<pUSY4Og^FY$D)Aew=XCv!Xa*{7s?<2yMOGNpJ_B|QZKP}3&oy%^)f8bXgNpb!Sqjbf&$M#NxQe&oIKLEytbZ`+_lRxVq+`^^`r?<9c(Dkak#nU1Ny=poNx~d4#HT9;Q%u%sY%%{LyLZ<FnD^eSKy-kJoKtRgV#k5;C`~z##EaBIqwQm&_1<B`}v1vAl}0HKuRE6=Z7CqRqsZu1DKP<M3iFYbbxKo)-jIB<_mF;Fp1!kzoo=PZ+XxvLe+|wB@H5vfXO?_wWi=bUdo5nS`$sW+}oG%8W9z8wG0~|bP7zD{*#zgIxbu5qfQ`;v8~1CFk#n@AL74SgJ7D^rRhi80S%|aN{{ng5X`;<ujyg4!2<9)o$`C3lG20g;OLm;LqIMK%yl3MrCsTJ{_`9PlJr3PMVOmQ<{5N@)z7A4yE1nBkL-uictOMh9YB^;KG*s^RsK;dI3G-U9s(TMM~uq_E!kzq4n;_YpC<=Fy9cG`)VobNuO5nTvV$;QXJ@>E+BO3f{1cV@utK^{;?c&OeOnIg#X&78#oL4t(yDi}7R))4sZJZU(c^R^>tphdT1~P?O^fjl)O28b?1EgzBmDQ!B4juTUcJ-<E5JOjCgJ{6@HJICsW4s{(?>uBRus>bWvS7wUepuanAr9bsEx3YfaIr|8e)Yst}ZVtxsJLhF7IM9^EU~*b~{x{^x0fJoaS77(v*OSf5tU=27Qz%TxHwRloAJ;&3gHiY%kvmviz?tVXg`YcQ^0HDd5I!)VIX3lP-IGo?$t6h9jVW3G687@KDCYk~23&U!fu#4-kJDv9c@lXTop70I$Sl^BUW7V<F=2^`C##{Ti`qtMUf|H^Aq{oOts8ROiPKx@<5n^`jUR_c{)>G5^+@^(k+nN<KlP+9OIyX4{SgofNM}xBSN-nRV<XH9i|lH|+-+5u@UR21wGM=$)7yRLYtfBo0XFGO@^__VIEF-OavFUOreze~!T{T&ttKw@?*?XFCEOD?EWBWYMD(p5u_-Z2J*wTbD^YQMWmNgKcMxju7q#s~wQ9XWX{FlWq9Yvc;8g+_o1luUru&-LkyWu8?Zz+J_OFV^6!C9Wqavz*ofe%4_1j`vVKO-OCf=)L!6&9(iq3#TLF)vpMA{=dgDs{vi}SL*Y0(?Pjp!_*STHOLYejnsyXt^`KJr(K_aXy6f9}y70z_DWdzo=?*Nk@&0UHCv**!CG)pJs&Bl64M)LAOi=0S$+XbZWeTKzfshvIW$xdC+uAMfF&-}sNh%6Eg!v8OZSFe3Hgt5|Uk#?o|7kv3SW!IPL9;G51K2%-ghPAupkgv6HkdGl{_)HU@PAf)DkdNfOp}uV%v}fu%YzObPZ-yp1OZ}+Z<Dk73^cH2nW{%l-BjZH2hp9NKb%F}k65Xy9MN#aVt|c5kzrM{s}>GnMqWDXPyxbHszuzzj%-7>y5X2u#Ahl8+1ry`Kr1Htp6d4g<efAKgJpO*=Y$*llO}k=9$*l?tB5I1iCJXX8Wc0X3=?3Dfe<Sdzq=X8B&+Vj0FN`fxrm&7Uv7>0iD$HfhZ_*8hKl2Gn`tw}MZq6!Rx{o{v<SJ3l=4(-c$K`=Rieb{_lI$`JobPNp;=hyu>fNpS&OU@^7<G*7xrOeXDvwVDFAjqk@kF$GKWMfh~2FBa(*R=2CwSA#?&60hWY}#3Yn$tQdau{^(?5~Q=E*xYZ`>0`qb{FU+nB0i-8I8panl1f4PSfmis3!cM*9e=-4e!*50z4d%KXw!#f$t^J1)fr@faSACE4|00LIt2A3jHh(rP6Pne-6($-sytV%USU;2@;;4-v~6gm%>yKPhipe05U;7j-o^D}wFq|I6oL8lz7#Td*)%>)x#^g`}%9&~w}>w=<@+4^lo4ye4QN_5ws@9+ON&tQP(N!q)>-d>L$j<ENK*PF>PBTc>M2Mt_uF)R#gu#@(l-<kcL#{n$uYzkXa!8k-(WphZv*rv${KUmyw0!6rh+#?A`#v8C{Qq`U+m$)+W&i;<9h6dp+HMhecB%pR2Qs91E8QFS1f&a~Rde@)wAB{DFewZRB+cHvg6soPfu+M@3$A?b9pKR>2HvK34t7r|czB~TluAwV~UeRi-tX0D^V3xpneR*xD)}DZc)QV^$+<=tUocX1x5DJrtm8*!m&x?cHGuTcd3<s2EjEa_D#sZIZ3ast}+SY6{=lk;r0Eu6p<BUJ4{DE4*uIiVk?C-(?PPb_n#s4=AhSAx6DbdWr>og1>{Z1-=X^+;(;`!j!sYpeX9R-hQrOz?u(S*EuVte_hk=e*q5xeG<j=&rlGF>@0g|<C5h36*0f6Q(2D|O$Rt%hNTpbvRKyoNy)?LUjt;P$Oy><5XM25ff<^U=Z*ZU7*$q-z20Uyk`*;+#eCnJZI*->qnqBX=Zn0|+{6=ratM+dMw-47bEtB6lQBQTBHjwtVI6X_PDH{yFg-%~>@NG&i*iYSv-Tf0a4{@(A$WX{0fbVGYxKs8}7bV+y4=%j`zu!I%$8a`48T)y8b)78Wj|LMoLpG6SuZQ#-HS?B^(w+-l063^^>Y#na@y5L_6~PU`_G5eKOTp%pC300Oo+$FMqjVj^er&oLAd%B^6$?r|$~50bD^bjQ{u4Mjm;EgHvc)cydlF;vDfe5&oZn?Pe-{C+^zH_Q`lh*WTzSS8SkWucGUX(OWM`D8EI$N8xc%CAHkZ%hp@evP~7c|^xg65QkjWtBhxnFx_!ngoClAADl8&H;UO80g}PSJ2x4Fai(cpY`-iRaM^)8NJm-`0kNuAy~&f2)z#^<kyKxG8ol@UvzesvdY{4h7R*tO$E;S*SomO!3R^(cB_<LG$)17pz<ptTF<oNNl4gQ-WmorO(&25MFKd4Z-DjM2}ky?s9(!47vac#>G|mFMw;qlRLZ;=$YP@S5witS0@A*APGt$}QMGXb7S(}^B3G>XU6jk>?c2=bCm`56Nf>5LVf=GO>QViAAWYFgsp2ZM0F~tOHfW25v#rn9FhGF+R3q8LCoFgw^?H7??GOyC?KPvtT1@Z?!{ikJuu+DM9_1_FEez<##OpyV06!|f8Fubvzq2A;s5ddl#jg2ugK^LZp2c(2i(nXSX*TJ!v*p?LAThD9EmuLNR>Wr}3385zswAkRnbZ&>!ap(MS{&;VG@=$g-aPcYD-XjlSLrCt;;K|Det=5)jDh=`fCtRON9d5OFe}geiwMXf;@j$fB2csruIn(-FI)|v0|Fz6eZ6kd@F;uDz;J;?XBOW{wFp+5)IX!Eid1b_ZESrmJGPpSnjY2*GwCzN_WCJB^>ii9#ztJes-^Kb$VvV7au!<+e`~)pH+Pnr#6$`;tsD>wE?}JH1HZ@8XrC_KRHtI@p&_|MF7XtD8Qy5s6*JFrc!!o!q(v}i7Kjv5%eiQ1i3Ub0RhWfhx!;qi`(18Q0q0N^<PL|yT?tsO7k@h744`^#qA>k65nxWUQcO|#((R4~-2>v6U2QD=V5rcJv3VGQWj<PcGKea3LZ%VyTViKT1Gu8=?55OE64?kW=m%bBIx#a<%$@C5>3q#j5(ugMd44h{VDCa{!wSq^?jH%l3*?|q&+4~c79nluJrt6iXsX#>rcQTN@mMWv(t%YD7Qh=l$eB3lAf&y=%`E!o143-!$-*1{MRf5E{aSR#`|LxB?p|=Gzr?_dwDzSOrX*hf?&BM$mxd&|F`NP4OIkH+&s-Gz23aL1ma3j50qR$$Cs9SDO=n}bzH9M}B_Tc*1tH^yQ{H3>dbrUcYX|iXvwAtrP9l@4NF>Aof~n6a<}^_-^J58#x3RJ-%lR$Ey3CmZuAJitlfq^3e83au(rrgkAjEdr4KU%#{twCueixKpUibpak_YEJ+Gx@1mUS!8nr=Oe{AjT|C9z|ErPDztbHhXL>AxZ$gYW@Li}O>I0kMtA=gi~Nm}CUzdvEC)b{I{DL+)=97&uhsKLDcts(vr0wtik#3zlglGHGpg54Q<nQfC`Fu8LctQD=za88Gc*?A5f}nHD0V3GL!-p9VGlG49&B3-r4rViJ}Wb)~vW{`UYg8S5kcr#D1q1)(X7CzEIA@5#`D@zwxUuuQ7q+0DrYLCOKg=gS<kS;5RdQT43+u~|Q?2m)fz$gg!_wPH~GIFm*x_W{{g(k$|kCjcYJ_2Cf;$6tN$8}YRyOffVgc-A~)>^gdX{cj7z1FRLcgJP%XK~Q+4U+EsMTblEw*a$vS)P%tN_N6fPSKaGSwv%b+gU2Cwo|F<R*%WNvWtB<)D}QSX_<P_axHHy{plCoO&U`B5s$wh=%JaeIP*Bd8`cW!z6-7uHYVPqgrentEa|P=PR<0)iZKZLMkg3RUA1WTd`L+2CRp8LtFEEzQTlq1}>hYkH!$bOAFwuA^Ois25eO4)X*GQkxEDPkV#0X>JQ$mLB&5fFYxsD7CrlW}#At(ILa;3~(T6g<e7573~EX5%=?bBG~fn0@+QdWh?Bd$3{zmzwuICx5Z@Neg7-U#hfeGmXQgsTEb#GcqSQ5BLr)c?&|=G>JTTjnfDVijyly<>Ox`z71+)gYYl0P(lgU?whEDZ5i>9T@kPmtrlAPsKsu@qsVo6dn@uH<^4ZN%(A(+#G~}g6$6uUVcF-n6N9fWu#gDl(uq1sC9Ct=DA;x@-_%k<i)=ezd=x4`>xS~<^kT@0JjcUAyN$@w2(bxNTq}|AQ3g!2p5ILa}?G*AM}!>{x>P^SPrbSV1pa?73>9il7}jBk870av(G{UABc<phVPz0Nx&9cZA6yCKt^nB>~p&=0cg(F%(Cvk^v)bti)Hy8J#e^6F9QW<$M`eiZ2pO4O&OK~cd8_BlJa4#*Dy9aZ{c#M^fxj(ok0L>aC_cUf1)(z`y?!RXB2;r;>3$1`ivV`Xs=W=1wXcf&=R%DgPsE-KB~)Yq+rg`YcqCYVfqSQ7`L*62~C6}Uv-t55`eeeU!K^u>#=;~8R2H`l0{)9_D-j%z36UZisXgP2v~AW8y=aTvPQ<T>z<-c%tzhE9aM5vUGoUDB8f~))O6L-FQQ0?EcG&`YECrCjyAI&&Er=T@d0TX7NG~RaB`FI4S?Oz1y)MhJ%@BFx5LBs2fZ*11YP&#7f=DO{HBb$&6--|SP>|!f#yrYQJS)BfmsyOnH5D%hMwSkjp_t9CTN~QYl0@@Feg}d>ZlZk{mb3doA?wC9f70>*3Rwb)3&`LBhHS7LG#d`_~_KM1Gr;@IuepG78k3YZJgO$k?Fb-d~z;9gg<N7N|ozlzu_tWqf3)!X2KZt+IFMWMzi7^F_M8TcmTuoX+8>YT%44Hgy7m-t)pnZ<EWC^`?4_EG_ZZDicNlLiIBOq;sIT@LU^^pEM{rw@g6KkT|qv|H|M^1hIe;S8G28Ic?hJEQW+uHnYKV05+kuxYS{=eNu~x3j_4#qH4r*tE=dE9`wqs5Z^|?GXq_hkH1)AfJ~37Jqs7XbcgW!=TFiPr7*f5m4ubL_M3q6I0uv#jObNrY2+>>u7SG5U6C?dt9VsHDX*`3Z1j!^>k@%rW5$#C|B_Tt?&at&|_8N255(?_&%Sbv&H7*5{{)ek97fZZwx-D>=3M2y;phk=q(RXrOht?~AKscwVBvCO#c+G4G=byWDR=EQ)b|9x8or{2~>NKEWNrxbb0K#ZNnVvx2#|I(XD60=NfICU<dYSj1=ygy=pWe1N#Vz-#QLK$%i9jo&_$Nv>*j!h!*VL&WobV3nBXS~UUL{s1zVy-s%mn1os}XPr3aE{xSY4(i1$JUJT2|7K{HwQdns#A<(ij2bOXch@%YY`NO437_h{hCPJsqS}j^z85kF%6iTXMTJadN*_lxPq4&EQG;L>DEZ_rk$@mYFWsNnpY>2uQ1G#f647-1CNB;S!OJS#la~sDT&y2A_Sq^Yjr4BTe4UOWu;;s%<EFMETv~!+T1Kb3Bc`f`j1zl2byyBEx=25<X@jd?0)>s)Mzuz5S0v59+;xi=Bkt*91HGaZQb&_NpM1Y&R{}FR(L9;loDJM}yGSi<VM6pTa{QDiTWx&4!sVX&YKeLkpDLT^e&C7S$I%L>9KgvwZ0{1hlIlfSn+-^2#4h*$V=w1~2W%atzz!wB2At?wN6otnufVZ_NG^7(J*)7i5E3ZC95I&8s~NQ49Q%ZKI{bXD9Gb$zILyS{nCrG`Zkg`}REIHu(-eP*B2)VpzAs11XYfW0q7@;O>Ca$l~bPP$}Da@OB-x=yFqf!!x9k^XA!-noNz}V<R8*0KlG96apEac3zYqN2WA^2nw#i9+@KcPg?1*iUlf-pMk|)PVcOYth?;fLYP!Os43kmX0w!{7*Cnff&f)UQpUsy9TDVSt1dR8LN)|(;MWnq<JwK~G6i-tJP9%Eq}IzuCR5Kb-fZbut=NEE20C8aG*n65-EVV6eYOTW8rXmrlFy+!4^nEzDNNV#2!slo2mw;?hU0^CBnqj9FW7RKo?6>cM;U6X^^W}mm`q&T8PtuHxC_g$PXPv=Jx@Prw!M%b+S%kyK?IpWbYkfo85ESUoao7^?5d~hz%x~v2gZj7!J4qz%B9N*(cVO$Sa(G|nS559uWnwPIUC`=x~Pmv_bfWzz^7~<vMqT?!>wpZB!8Eu3pxXqs<Ei8JS`-Px219{0>}qISj!|)>;*{Cd_sQ|n!fwvmsiQ#Cf{e;(`e}Gja4Pv7W!`nk59tQZb(fO*+#QSW2!$s)sMy9Sb_w<j*b%%0WA-Cyx`jLK~<2QSR}`Hi+^~e{%X=uNRmgv9;h%ITX)QBX1Aev-b_J2D6U07EI+LPYnC^MWdgc@iYZPPlQnT|R74-<CegC>>tL48nAed>VEr)?<7*5;oHtA+!zqh*H;Pb(<$*&;2*l==E3>7Md9{c)#QeE3n*~XR2pJ|)Yx|Hjupc63ni{2A<>A}gtYxv*Q`T8LX*bv!Y*kPI_$;8Q!}V4w;7wrBf#_Lhs!37l<-DTg>cSehqIq_lWgToGJj%u*<Et3ncspp%nA5<Ny0?1a+VX)>KdLTgjjI;G8w%aeTS}2`6&Rzp(|ZOhiT{O3hO_aEsc15uo%$R%yu?Yd`FJcd)DPU!CEC-RXRIWF@((W=mTDF*xMU!V2&Sq=9eq4!&G5pr2OZfgmjC@eh(pTGw8AUx?*OT_q<s*R6(`#NszR)O03rw4;PTjaAC900)sD6TFaZPij4Wp`ROImb4y+Sy(rkFh!p9Nz7#AB9R}MKc>iuh8{{giAz^al(?2FM)lBsCv^8okz4?>JJg;Jn~xHLqtfC1yu8eP8PQb=IrW18kRf>zycCX+zRm7m1iXkr4<7-aDNXXsn>pZT(BB|u4`S}B|KZyL)P4vTQ!g+ZMVSuY}{Q<TQA7@11&#u>+?7GXh$n;AeIK8z(I9WQX!A`CXBTtX2@J9K3f%|L|sj8e7-j03bAy5yX95NZ<~2eXyo-ay6|Fbb4$U6YzvG`XBVHL9$fXaC@Zn`hi~I;#kIpQ_tnIyy|Y;NRd!@`)h?zGXeCWJO;VQ&FuVOc4Trap79n5PO@wr4cz_fh?}7mo-1V+$~L?WGn$2Ev`>D%_G14by|Tb^||1TJA|`b^F-XJ``O5?YiT*`pz40&tVzA?ggKfYg(^Xz6?=n%KjUje+EDb-+?^Cpri;fVyW;W};0UEKXxblaaO%7|Z_K{IN0Ef~RlA8h@r=t(<4_zl>xcV<rE@Hr<mv^8zSwv8swO&jzdS+5a{*#yoc7yoeeJb5U@}0ER}T%I5S!C}VBqM`Gt=;Z1I6K>XtQd#Jwd|_xs7XU?m8qFo%+4`*eiuI2;!X~y2C}rKR$4ghKBB@ja=mkX!+4W79DGmARXy8XrMQo?HsrDhfvc9F`ucpoIK@jN*?-H{T>^?v?}5TKyjPFxxd;f*aIhdOD0b)63LM`K!OOrKOrpM&#ZaW|Go_=k3&p-*0W39NI-zwwIiATZQSL6{F(@3*K#-|Tt>+&5bD}cznw@>bEnv{3o+1g(GWx`>=QKUePAUWBTXHy-j~Fj;vJL^{43+q)e`h6#$}Ng(4)2i=me-|Ol2<NF(WiDVy)TpjaK4Pp_z>-MBKK}qa5BilVXrF9J|i8(hfoTAf*GWh$^g#@9Dn+Q0V(CKF1)myw31PF)S23*ama%SOhnyx6Ios+64)E!*{o#&G%)8HlE(%$JsU)Yiy;#%R&rbii>OB%h`Q~J};R|__fipl&;4YoLLUaxa1q1$jjXm4Q})E?u<?_L<MXR`ZcK830VwABS0~_g%oqQaK|HDlcsW8>7jTNQAesrx{S8fL!e&tmWSGaX;2rOYHcL92SE}l#SGI|EO_%SGai)GI{3&tp3JHF%YJ<-N7!D0U%SUn&9P7Y-(88AVLbRgpqJVif9|<X^UbyON_H^0=Bt%BssYS`|A^n)dJpU(!j)=$qQG^c7V2d7%{Hzm^*d{PZEd%59j>H!cggs*peW>MD_bYc|Bj6YY3|~@<&@Jx@Lee!Fzf061yz4#7YcRx(Z(XXxPnjT<&06))mh7)XC@jOgo-IyCfTf@n>G)XA5NbXzQzSgky!4v3HZ3xSxeT?Y$206H?k8b{2(Xzt!9WcUwmF^YvO3@GF}^*C+=pd(JjF)!FBocTo&P^<j3ZwCH~B5c}5tnGADK&3c*+7J<e&ZwwB6}tF<Edg2OVn3f0v@iCygNm^X0jB9?8WH-AzK$Ja!!x)Zf#yzf7AnDeYP4*xGGYso|qf4`)Zm{479ZIfb-+W}t?#!#zRnSZh2Kh&Y`ntR-vXI}=;_w<MG0cmwtBh_xf5?s%mg4`9W?t+B?F92fl*V}+)vvt-z7>3seyDLHg#Xuj|oW4O?)^Q<8Q5_3^zm(yPFpOCA(C#06(E-<G+~BrJdSXV-M^S%->lJi1)ci8@3rVL9zzV5bYrnlbSO8XMQu<&K=&pK05Rdt6eLfp+t~qvq|L%R?N<a<)pxUymva(S}i1DZZKI5mIgy*eIh-}Ka6CmIZ-afnm1Zqj(fo?ueJdF_@Gd;r7&ifGym*=oN)_NI~El<|Buo({;k1>Kmo4--YNIkS4t@Hdo>K2<c;;we89ve)zwaoLtk@J{uI@<nTi#PTR71m~>yCIK552!CUtS$I7-cmT)cTKlT8#596hDw9U_4>y}x19{CkMVGslYfHdN4g62)nNBmUf1o(K;r$B7G^TfYy?|sF#m=z2ju;n5fDmtb!I@C3N(q++CVjl3y<klkbm%pnVyZ0Pr~}(SuPy+UZ4ZdAOqIb`xzT=5QfGBt(*_vU(*<tfIC{SCVC~!gyFbwS$f-Q_w#T~8vrhMs&a9$;+4`l(FA8b?1CHw5EWPiZMs^@;##i=j)H5H8htL^_nds_J=+~F(3fqY06?}iT(_u2qIBCfRXPfM7@VBiwYaek#L60Y+r?-HgB_kMts>hs+v!K+Kj5Spm)2vL%@nNjp0B11*)W^0es*pd%*3C=0gR%oi09m3Vb0XohHlS%aje1Ju^Y(#(g=pgHp~#$%|pp)-RX>bx(aKAcnVqqab=L$jD}T#J!}=^S8(ne_H+rTnZ6#5lu%N^8p10Fm-1`@aO8R}yDJ6c#|c)dt6f{3bQ3z3^3LjnZ+L2pU+ttm>ZkcNYZt~`pvFk;1txr?y<B~zVhaR0`QBh@7basXjUs@sRzg-TN9AkGhLQ*QF>GZG4EC~3jDg?}mk{9i_Evq-!=S<HQGQFkScg*AHXI=!&9RLOX0A?x0-K(>B!M+lQ~JNhaQ5EP@8-G6=R@02QMYR@vi@7QaI+ttV6cNc*73jys(kP$dy!i4g-XGbe@@jkJ`!$xQQb>x#6Xl&=pTHD-pz(nO={=ASvHhOnD#SFsNhsYG|v#6a&PjM$KZtp&YQ(_Q|9VWcGw(e%><i3?Q*<YVpjfUqgmA@0Jvxy)F@|+CA>AcA?g65z||x!%v_oH_4QBnP}|ekil|vb8tW;SYb<r?hC|utrP)n9xauGPjD)MgyT3hpz@g9wHbE)lDV|KNC1>NZXfM`cO-mrmIZRXCK2con!KQ3)8B}^&?)KoTWWwPxy=GK-#$>22##(L+Yq*7xYBw=O^^Y2yf0ThS3Xk%c{`P>RsI)3_1K{Yue%tuQzvT{tNE-O~c4%DyAkYJM$1x;nwK#nA<V@0-+_V2QLoA2oA{VKR5(Lp!fYd*xDF>t98*o!N>mZC+rK~E&7zqgf+hc4XEaHSx9JsA3v~h3j_5WFOrqDa=J`FW~z)7o0gV%%|ubOx|_THtv9>Jzn%LPx?*m1U5Vn2FzhdhWublK@n>^A*4pwAg@B~ukwk2p%BiDqf)HMmqaa_<aUq7ZASpGTU;7`iScUu?9*ca0lq<qnV-g4F!z{MSOX0o2Cs4d>8?xr2?51dkr?<vf8ckK&k{E?-0#@pHTM4t?^04gF7J_>N<93lI<Gjx(mGd7rIb6y2c#%NRIzaS`6gC~nMpoM25pjW+He#3le-tA9>Op5+1f4gkeyzt4A6)~YEd$tk&l4*23OY65aGcKG0p#&MHTfPDoQuD`pnbITy1@>BT=f`Um!9bV)<6!ew<s`bC}Mb{3RnyTdHPNM0QJ?eG{q8Y(DEvcV^iYC5Z1v(?tQfP1o>UQSs_3KvLy)=pj!{x_*ItRf9cQ|4tcl-yiRm2@e!@THn<kIrE>j1=iU2tJc4v|RN6v0ngiV8p`5lkFxLFd3=ncAcakjn=}iF8pUab<K(dI_XcIN1R$&1T#H^2$RGLl8f-YdLn7p91kp1a>bP{--oXYqC+y&5N&sX~-#XyvA9a#xME0*XP%-)8VwT0rKZ`u!vWqj(w<I+YjYs+B2J%Jl9~>NO(k$33Qr;%RC#ld&SA7YI%gLtnOapO~XmJ6Y4t3fbC@=@%(;vPuq(HGHw73?$!1cBiXI{3;q}O%g8Ke2wop@5O3EBE^UglN0G$YkLLr1cnIiu(g}&VQJDgz4*ODf_80-L2qlwVm*?6Vpn_@#bh8vQ&7Q<@w)y;Xki+Rg9<Jn_nrJ<9aKcrW5e^7_(!Gt{6|P@;!&;xxX%r2fnBP(9%3w^qpgoR$U;1q&7V~i;)S{$^1!HCtORBY*=&M6!QxjU8E`#S!oX9g@?iW=@NJZ+cMa{*gT#E4_$v+@24)x_;!?nS<nnOZs?y4u(a8O1CS!~8u{$FDoMEB=fFN@rAEd2udY6huL`b0-ri<8MOvls1#leYy3Dk;r(qMwadB>mbb^La(o{hEeK3#>^yh_5*3dt-=iaylyuH50*;z?&Q~R8hnhX{*walge<RQ5ne0=b6(#XDo;<pguz`j%qKEH{OEyX8$r)b@5>7LxP`gKxoiG3;N8{R?SXy;txV<A%wAAZ}wu13O#J;l3FHm))15Z0i2``c4co)4r+wyI#4R1vgJ`}yx@><tcMS0cZ>vG#g3$);464OJz85$|AYiHZ#S;rh{*kMQ5a==8m_+J>OAL>c7!uWSWW$h4*~FTUVgmY!=prt$DL?Gx7X@e`)<Wt3s~m`7XY@*Dr-2AW_o#(#%;6BRi;95@&B^c)NQBnj+JI;f4%EpB#(L3g1%yer2`}xKFT%uuL$`?1(fxqa?Bknnw(Z}VknMZO<UTSama&?9u~i%z=4J75Pbyr&a4K2;=u2#Rz>^pnV7`2uMjU5q(IWa-5h5S5wD;?Sho;gs(7e~cua=cVfKjH$ji5+jnr@YN?oqHZEV%xK8OcFb(140)?w;~&wxD2);7os{egrf935r`YLy8R%y0_n_A78!9H@s2-@34c>*BF;bPxX?&`quKh;S3aGV)S_i9pm2XH{1`^`UVfGZJ@$^a8x-kY6ZtSH3H}8Ek1tX>u&&q#o{wPEAIgd{B2M+?V2kk|Bv9P(g9H(~zBJ(+h^YIop7%q69$;ZVLP2GQ#W+$Oo$OU#QLYxSOkB>gNk%?DE9&b=~lwT`3D@7D9arR`Q$?5A6zMP05D8xgo0@eI}$g1hHWu!P9GA{KGkr8b*~=vNP5T8EcbT9fhw|iA!byTacRQL=D7<|9cypi5N^`Ax3yR=UmFFrYY0(QX3N;$Y;h71m-o|-1n=IRR62P8h{K_xu@_<tb<|)V>FI6q<*t1j@*I<f2%HUjSzVsY5VwRMC^c^FHGPQ-xT*0QO<f-fZ^1z9An3wKsi_kUKA6qCJC0wtSwdri+otV%Zd+`Y@qYP^eg?5aUnF|1Vc?L*1wP%cWpM7i_7k<*+201I|`yOHYOhqZK8NNjHB;C_z5||#jVX7<MpmHK$91@#RXyQ8^_f1IF>VMEDYnJ(v0#|@4H%K{YYpneWV-%%BM+S7oVBt1`8as*vw-Y9cDvY#!aL@@@=Ex_nPTDPxT>AeEyl>1}<S%G=hspP~w1>Y6w)(14l(VT-FK``km_jz$P48<|hC?9tEZswO~8Ms8xlz%GzSPfm|)2$kA3vaj7t1H(i{Am60oRU-!u)r&tczkJeT1J*o5Lz|OK4xK)TSM(F}>S$s3GN3Zjm4I;NAp8X8o6k3pY|Ic&esThSp9@kgP)LHchWKa||LKtqlnL!1a+~}v8XtynFq4D~`O^Jw|^xSl2u`)c=*^yQ|Me<n;bZt=;1lhUTz%D)ox=z(iy>{C{-*)5iNZuHwh}7si(4tt7%;MQ3y|q>p8$sXH^4RC@@h|FdUYQWBO#Qy$u4SF2D+MtWf=CvFys;t*Y8`{r6Uyj9=YI~ugOgV{ZrkN+t`5kgTto{@KPq^N(L?ILY|Q8U2tu*vN^JyjO3Tyyd3zaJa=iqxCH)EF&~xFg*K=L*43+ARt>9AjUjKRCel4nXrsft?d6pykFq{tF$e(|l@)lPdMX(q&S+~fd4Dfpvo^Zb1$m<sO1xS&BfV(x)o%=yM^R;~E`FxYoX9RC9EkGmkfgDAf6g!W>Qa4&8cOk~h(4NH3F;wxKrJTKE!&Wnhh+f|7d<EqCb0{79>sRTUzg<DHy73mTezW`?RPem`umndHg_8sVk-UzfE4(2Wp2CG500PW4g2dQAHH>pp#Le`_(uqg#&?6SFBm`U8KBlE7g>JHc$ZYa-^lx}8q*gWLm=PQoeruSLVwVrn679svz)Bev5|}5QCVUS$>s#;I3^{i&XA)jFNWqGJ{^I3uQlF8|;(hi>a$&xppJliE9*|DAL{PlPB7L<P>#7J_q+Z9vpxh#M#gjgd&b)+MV4ge?mg=w%s<K{*euXKSQ}EKg0Rvisep&x+egmTaSIE=Vv^m2%R-{iowoLPwf4-4p?Zp9{ky$<cqj9GiFTj)K2}WOx`BHJKGMkvu^0<vt-AfZgMv}=SWfcjrw2z9)p-Fv>NLbiMNEjCe;L9`E!E0q|X**w!ZQR99leLhwIyvapXl#f2`}}v->*%7f?e<wKRNYe`?(;jF8HX4%fX~=Ipckytv@wkf>V6-<DoPrLvLtej(Np^%t(9Ik+}D<qn8++-ccQJ~gWWFxq0~F-sy#H7iDy~s0y@DsinL4^51<>nWKlwVi6#xaMpu6B9hUY<T|;rFB{iCu_=v3s)+mgcgX7(6F!ah4t$$o^*mWAB7)h-_-O>j9LF5@CwW8430zSUDrkd?}wRoe85nwd57RI4L0ecb8&$H)uHWdf(?I3ezpE;GgXr^#XiHQRszyu?VQaYL5l7fNq;KMdQ7!v%qfWk}tN=ou9v~0gL=J@kko0CM@ytieDZ=(WJw3wqnv9ZCTI*pUBnu_J5@TsD&{sRqn#bjt<4)H6xSWQ;ZGTdc{!$V~w-2lT#rD+ty#Jve}KmeEq6%2~os7XP@qZxGGjsO!SXld)=<v1iUSnXXysJ4&Cml*h!PE0W@ccO3i65~uSdeGATnZ9Z7!FEl56`qFi0`m_amZXE;n_1|?FSSL@tz3qebhhj<8n}r`JF2Wa@2gW?IxA~sr=v+u#bW-4UMN&p%s#nKQOVozhuKO<jL&@d*nK-_brD8yYcP5fYkPrZy-5*XWOITpWskyA#`ft*Z^#F*A*800WxftE)|04WDJ89+*euIKPncX9AcjLCv}y9CQ)up<5&Os~;utaYE}|~zCLFjtWA8<@=~T^V8pSCp(HU&i+?mago)|1B4h|B5ONS<pM@=w=4(Y**dS1JubdOB{p}HjpkmaJ`<WLFxs9G>7uoFB~UsBwq5A@#a3dYt7Ujc80lZ=PE+r~SxGN!o2s@F0_YfYukK1b(X4L=L^+~u_6xfmGzRYy_7Gyuu$EQVJyEQ+nB9teT6h5(rEc*`c%dD$+s_ZFO)HEKX+9ctj4a7{btApu>DpvWah%(FyWrwB!dA=eZG3&}6jN|oTWZt?Zq9d)hh%&oG~WG!~4^9IWy7A!&;KA}H)K|ZQa4vNxG8j;c{N=ivlu}e{JI7Rta0{yvg4Ks9<fkR^dxv^vupc$V&rM1pzENKr;OmAGf##0#3Ctr)kFC>N4d~SG~S&TaAF(ta%p})(yQ?Y_sElF{^(exfD8s$8cMGqNMKTd(J7V+;24XqDLA>vn`9~LzEteC@jN+w(%1XxW)%my-eeK9{6o@c%?w#RI^4BN$zOSmm4Oal?EW4~$AWy{!#n4@i2PbU<k#qchwl_h+y6exmKUp!8<fZ|;uj)o;80eeLq#c5l=R2dPyjU9Q7z>=ZT;Vv9;*2z@kc(u24*<ctPoS?THt{E(|HB28mWp|asvh?gUR5|kLf&+$>F@?o1jUHM)J55I`aE=fKN48$}VIf!2)+!Pv0jb`katW;ZBw$EubLv!Ty7_Y)!8iZ4#THb_h`>0vd}UW2lozfp0t6@ZXKWyD)w3l*sNbD@oiNVqAKOyE^Clh1<5Mq<Oe#6I%n<=IwoCL?y5#xu-`IUQM3L$)sgg5StzciRr5P=2Qmls0E>_dNEJ&Y3+QRR+d92kS41}?Cm$HpPksD|>aX4Z95O&jsCHupq@SXjniM58p3ZW)}kq#MR6Hq9#+bMY_Ac)M8SJ+*nYVw{d`xb5ZS-t6Bfvd?$-vVQi^r$gn?+SPo4OgU3VTYIkQbG5OMRl(kZ$Mf*g0x!G70_7Fr#qcdYPJXI*VN9d;jMj5Ef1&-JJYI+SK>S&Ep`|XlH^hH1ubQ{qrc>Yg{)5Nku)rWA4=5F4;MII4&{8-e&Jw7D722BXFMi3th!#&RNw^3!F6Yb{x}*Mn=!V31=XC{>%9^8nH!EGMxxz)knj}<N{Zex)u@so+WshiF%Q$GCu{TOg8vf`VOCZCzs!OSB8kU?jdNlX@?xTkCpsL&TT$ZqB#C%R!!lkI=>0XRAMHUTr{eZ%d66&!-e@v_g$R%#%YacFhbJiz^yqii)Vmaeq*sgCk3Z`5pKR^zP3waG!xD+mra83nScZ2LH>HyPPoaq=w4}w|Cr+&lty=TWmvO~#D*kHwein32K5g%nK6Ip>Hhr9%oozWX?;dY*wq~0@O`=)gZJ7q}sPzh##7V2zYqpFudr=P9E65tu%fg8kFy}-V)CWx}1T;}jl-Oa8Y(1m^l?pqPEnFq*bl2p~<;@tGiZIu$0ZAPiUHd%V?F1W|14*;D324~z!Q`t>(za3ZhFmjlNDr_!G>m*CaR!gtO1_%fVH5QO5gJ^$*ck6Ho6-s^DL?I_6&ke02+>GL`rgYjSQmySsJS}K?{ol9ZLYpK2N!D><r*a<IRU{Mb_FUmj9&bWgoJ#Q<QyxH!4=06H6tXRX^f3^tbC40qf&z_2{SBD5y7m~t=4DZrLCQ-d~23iHn)<OfNh@M)0E~UUffSn#7mJNz|q+=goBAD5nrydn1*@81uGmkahoW$j$SXd)7zbSDki&fj4^Mdjch;Bx<_ubvnM^B+$<PmLl&&-aKRkJqS_bMPOXd_$Py$?(*JU3+P?n|)?ffl8M@GX0!Wf)U@2)ixU**gB)%u*H06&aC<scJ^8vct0`ioOCD)rDjAjk;rBV%mgXwRuq9RGS_ognMNx~o0iZ7M55=ChBu!wRaAdEytu|@@X-J~i{gu7aeYcNTrAP3N=Ho$U|`RY&c*5EDjT&Kd4)h11C4*Bl#Ss3Sj7w`v}A|4BvQJw%|PDlx4)mQ4W<t=cSm80#ilI-A`KLQh%{eZ%wi|p><srk$)XdS`s;+c{UXvhzd#nE_V;Z=<r$so^!n(mKlH#7rc+SghtEMaZ$tFKqjWEMJ^319SH46r1PqJ4#fJ4d)vhDp+Qx~|VV95w$;SGR>i1>_q1?kPH7fdoq-BKz*Z$;$GneQh*60#rHn6wX+ogD?f#15dL8L|P^G68P8-u?DXdV{pJiOXHw?9$q$oX;7304RQkDC)19Y@m`9=bWb*5+gExK#YWQv8G6F8u9VJf#8wpeG!UMaxU-GmjpBk$A|$LGwMhDlJ`bCTm0GGg&&uYX;v(VPnGAp)&tZ|l9UR4T@TFx-zw-|jlGKY9oqI4c8?yy`I|C19I=640khz}1=J;vJ_4-&egP<sbU>W)=f4HKh`3p;QMykePp1b>J)87zw8=07mT??D8@mr@p;-H?YN5@zmmA-S1#|$(u0#-s|8;X*u42Phe1w>SEK&L<3_X1o4pd8PhD@g3Z$>%YU8C+9*hRRC08M6Nv>OcYB56~_@-3xpesXbb^s4k#OI?2vRSPf~?MOVLcw&ru<(=+ResJOuu1^!umgeP)X3`fN0w8$H%krixgcH=~es9{E7VtVWgw{M#0257bYEu)@AFn@9a2&dPkmg3r6rkTlrl;1Y_+y9kd^qT{Ep;40{%Qp}$7F_Fu5(JkJlgueV3e8P07bxVAEZD~AP${|iV63=|*>S@ohmzscee+0G_g!rsE*Wm>OVD1brJ<45&<pfith>u78oJ|vJVl-__d9(_M6As`tCK3paybX#l#S=o$B*@^=q)sdMTu(TOu*u8R|F+{Uq&0m0D8P03SJ<qPvp^P1+Hewviv<W0A#mhW7N~eUcSUn2&>Uj^us{t+IM^!qtn;g{D4Ylwb^+VEi!ttY({{7f?Fe!U%eqbqD`=DdkXX9&d(E56L2(899WUE4Y#r}v2h_w+qhzHBS|-Fc&k)YOk|RzIxPW<Ms*d5Lqxt}=Q*;GkI+Z%h`VnfSGav3T7s=Y9_!$8N|v@oP^y|ZEMOG(i6%(bz~5bw*FhSqen{ocE}On$06`!<uBsu_B^7uqj|NQ4$$78y69Nf;Q&lgJ-EW+N&X$BL#V0)Mbw-h-@&8}S-Z<V1bI*NsxmzCD<$1|@tn$W`utelmkLRqoF<i`T6-M&bY`Ep_i=T<efH)=s$keoPdToiA2W%xbyU{bI3t^BkXq@Ro7_?s@BE=_eCQuW+s>f-Mq_>xQY)l|}_v+oK`5`eH(MAFKteLV}Cu4VR*!+_Az@-FXja2QnV4!mi#c?!K-NnkNada6w;W_VW7)bnMV^S*#JppZa2n>A|!T&{yYz$Vg3)v{j>OE`j8!=pAjk&-*koK(NwH#8gDda15?#;Ox9o03ltFm61-hK0+>2pLFeFW2}_~5~1$p*tD#&_Nn0uuUL3f$pxqK^ei5@&8pMA%8IWL*1{DcayVn_nj!+xhYfrb7O-RPb?Fb?|xhFWzjO@3n2ZILEzIpHUKVve@hb>kOj>JT(|574bz)81Ck>DnzoW)!%aSpVW*b#>^<BemB${Bap$!6p{U}*3$skZxTgD?W3-|251;wMzK~Yg5t@i^dxN}+-o>r_L9?dzhN_F3*nP57(kOu^}~3@8XHYO{So8bB$UC*<0Jciuljwnm+lr@n~1hSndOT=b*%9&NVEn9)gi2<s}#EgRUy!X^^v}g{-*RV@6oC%wAqz>u=*EU*e56t;2!#6N;E-aCou6;%L)m=@w_X|d`#5jJLO~ktWx-pVF8uRvmP$GfDkohKB$8ewnk)5ngDI{yk@?z?WTMllD>y8pKQB)dpyd<mp>4j|6x#EhOv48xki3r(^TcP6ax0m!&Hhv@Al6;iZt12Tj$4Jr%XI}+L&oL6S9o^H;vkW^-H;rr0n6}3R8XJB8fa|IlRu0lx625rGhdknYPzU@j!>mCH>FkovKmuv3xDxMAY3k(f;xXv9<S7`N4rbj5xiJa+$X_iI9eylI8Z`>X9(XlQr>{yQck>OcgeghA+9f#1GiZgj^67{+K*sohW2%2k5rqsHfGaCEnP<xr#VCfdVd2P8pz~i$WZDYMd>`#*i15v~>hZQ+Yf{z;1}B4JaBQ5l5UfDd6cRL(3r05TN&kJ@DUtwW^4J0QxAR+Q9no#q{~j{rKWEK<s`;WcQ|>l3J2Pq>0eRt0;;BRZ#!}l>@H><^vxu9pU?i-dofo3_X0*PYB_A)Vb?dF_loq=~g0<{AE?Z;K4X!e0JuJTyM{ieEK}rhS0sA-u})z)DZ5Ib4J;aer(zP98S6YoHoNJ((#y7E_6Dd<H8p?wtw{K@09!DjFI+xvAsP_o%i45x&8S0v5ZkdI{iPw_x_F-cSzwjb%*h%|9p-;CuNo{oh22yY@~GW2%&@jB2y?~?8q#k|397a<4!s$d@r_qe*gCMN0$EVD<_oi{xiyUe%g|$e+Hd!n>KAXAAJ+Hi|&v6d;6u7b6d*CBl}QJ`Ch*WrO!=gr2709qrc90ht2Zv4aE)_g#3A&|N6NHsZZBcqk=>c67)HA`sVwik47>|82>%zH(OSbOI7Pu>cbYIhJZS3C2b{bB`&0eFpI`VQ!|~{)k9dK2NBt1F{RTu%Pd@2)K@=9&b0~>;sJduI7-TNy}Y1`4+n`W>}?uNrd1z}Pc)&iyDKE*^8taTMu|YkOf_VxYLsw3H)C_7FK?|M9Av%5T7whHWG#P`2^RAPWhM{^l$n}{PwL;SM)Osvsit<fl08+C=_Ki$H}~lh)sm!IgOw)|rM9i?=pf^!Sq-((KJRr_o8)oM7^$6_#H)cwk&<3PC=><sL5VP>p1~M@Y)WP`F@sSTR}g1#QMccuf{rbW`WWrOsvZ$jY_$<u9zA&QP<fjFM!!NM)x%cR12g6KsP#lQ*^0SCRk2(T1_o@1>U-i@tz9=sY0**GS}vgmTT^3or%i9Ws<qpyny=c5&v#w<4uSTmR@sf9XlrOJ$h|(z$*&>)J>n^9y)Vodp?B${Mu0%r2Pop0M3zIMLR@YC68pq@lF4i^nlwoik?GpvK<%O`s9jC6p$dp?u2y_3nL+3lq=JfCQ9-tQqhibz#8sqKZEAJ;P@fnz8qJh68lN%}#ZsbJot8plYuk?9N=L2m@`gILir7)i+2_1nb1J1V7)l02!(2Eh7>`M&muqvDId0mJkqvo-P$QK}2!rBKRUm3bsK_d;x|@~glt#s;REV(3Cet#_gH6pR?ep>I80qM!A38!EQAbC|ay9`8Wp+WCOlwrcNNaAY!F|0_3bnb<L)0=HA=aV6X(a}=p)wiQtI2pO<Fz6q4gtZWmsFdY%e0COX|SEssGzz+wubC#Adm*DA|Mwaon5}TS!jN(yZWLxOSz{9p^lCl8I~58?AY(c=^TazBl>)4rux|%4MZ7ez<Vy=XL~>R;QY5x!ubov809WS%jRsHy1z#SpriuxjO6pD;cTe4d@nVZd^<8ip6vdXMBq)@l)vGGK1GoOp7&~!*bU{QFfh9nz}>zZ;nNN<Aid>xe7N!Xdk~JqM$3R`Cw~MHb>P2}ek2p{Y8aBY|F-roL#a^+{+H-(LaU+u>^A{!&tCX?-<$d@I9o_U--fUMT`r|^om%+*mSfdG5mgXfh%ksaL{YRsvi<g>FLaO1#%YRElMyc6`SM-!dM#JOtnAhd+JJCcFAQfFgTY`JOlGykYhADxmV&FG0R)Z^n)`^X23yH+0R|H!9?FLjC?+T*Bql`c#>A8Jd8!H;h(Jg+wwU_s3G?)(Y}|uA+c9?=Ta)%ewiG2cRWSEC_*^G&(zdPnQM!ZF-9I{MdJXG4hmg);_yuh0MK(cbxSL{}k%q7(!5|u?!J_Fh(P#~K@xY=|G$5-Q?ZWGlwEE#grPx##ZStk(Sj*|^hiYN*L<EJd6Z3592Z{=w3u#enODt6+cWg1Kq9iESH^;ZqY731xuC-EuU_zwnI<})E)r^7?n=WEg7qGcBRjFZc!+6x`a@t(9PfhYv%W^U{a4Lp{?syrTW&*Nv8Vp9Ik`W~>zqOy!tw(zACRROF1(D!1L{$UgHY64pU}$eKFfi6d>IgcFOO$+gbl9`wyY}?$bo(Cu;LqOpAoT^^0$qA;`VG0FI3GVp+mEJ!6;da?M;-NzmS|K6PMw}noO@v5!856z+F?U`;jGPV%MN|oDin(T<lC3h(KjE<rjhA$Pu=^)hSW_7ql?dZKaSAR$?w}El<yzVpE_4TM25;yyLhnu+1(IFyosK(H`DnqO6K_t;X94;<@Udvbaqc)3aRAxpBH#T%JQG?l<~<JyXnLQ8iXYDrx1G2jZ}7w3?WD9zfZ!*&;Mk^g$WA=hQmMtXZWM@F>>)3Qc$`YecT1f#kuIhg45K-2ByPLO5*-WntGh={*p$f7@k_U!351G121oAWGi*z*_NTnz;f|Cu<*bj0tUwJ1?s{l7Fe*UP)Rt9&I;99J!I5sxmchO;z5EY10*4&LNo}?+Dn}-ldcae>S|bn?9+V4EE&#>W;YWW_W&eN$9j4I;lV|l(rql7nsDw*r;>V%qWANTjOWk$K{z?&uezTO!hNsjd`o#lT<GOz=*gh`rt~!A=NKO;g^<3_pG~*Jj52z+!x!hIG&Xzeel8I?!v6?oDWNBx2fkm#zn`z6#Pd(U2;-aZ5l=r7xEU)Ye9LK;vS@Z<7Orus<E*BJG_9%~7S4faEEvdo8Kaagn@;bMx)Sh#2pz!c^dE&kUCTK$L~Oti{l@vGj1Qyyz`m!^rN7BCI+xvVAN3f0amRKEqvPjw?VRs7+6XOiE?FBISuOOMUA8~<f9^ci!fpDTL!Qfz<&T7#z3Xz&?p=l46m0amybC9u4k(ByXow;T3=tb7q79-960bI$S;JksfF*W-0Oh?k5Qq~kj>RT|J$<Z`##Cx>PGsOnFi14_1SqW{G4T|1Mo=_M_(%Ao@cGhFL>NLy7BX1vf}U(V_Sg-q*jACr(7762UlFIi7JX!}jB^y+$EADyU#7MSvKWpB79Q3_o#UgTPmRMe{Qs!&lo8`8aTo0Y93mnKkp?WV3IG8qL<@*K;B7HgfCCZ*K;TndKwxe-A$)9?S}&L-^=yx4N|J>TVmsggNejUH2d(jx8r34jASehBnA<X~4k%DRn_UZ0)4*wqmPB+q4as@+#A&RCp=EsRMpd&^U<wQ@xFC@M2mv+_JRANCe$he}XkbAD3lI=1!H~g(+EcYK5lqBpowDhZnS4HzNJb=6DI7j*64Bt$fcPwnU=O`P*zd8V&HnR64c|Mnx3-VIm2N?L)F^EaZbPS-29%$^323`>i%)56P0o(gGm|#3bm?)@W=e6BP)^|d)~>cIJ{h|?W`qct)ScAI5mIZ&rCM%vtn9=pZ+&V~$ZQWRcK7w{#?dq&{xP4*f+o=<2uQ#J+J+FYyK#|Vzz8A%G^TLb>H{=^5`btjCg4B`G*Iu~X#4;&FqBgGY?y$82^}9F9S#vpRc$OFm<*o`2Z+A%*uYdamWc~29G2(Nq2N4odSrAU$H%gP__!%wJQ$41$D;$PIymU?2;pcd9+jpe<AN&F$y620^aInO(Xezr92W~RI2R70)Mzk-9Mwlg2L_~b;Z%4~fG`*zn92kY$F)m}b}9~d;h^%~^GimEGet%RN76y$q8-6T5CKn2M2&+)G%>*<cK;DYAwa+y;Q*saaqQgRK=*6*hyl^RU1t1Lj27?+u5N^oT^{*%pW81kV>a4a7jN<VO8(=<*Rto6EMVo5Kz26>mqzaupPE;wGLreYt6(f>nXSq2w-4@|^11i7e7($XC0uVB`)&Mof00g#a_s$&|0b7-Zk*z#-FZe|IWN#J@fhPyUoGPG{ERjsE_7Wwt$ai%gq3pHrqjDrX}(W2Q$O#2bAika3tjJplqeyD?-O?(cTUP`t3fr|Zko_BX|e_3rlL)uK=%~8yQ?aEo`sRC&}APLX`VMOIMZ(mg;FYN-K^bU!(o+8RNjQRRz2ZN?GlWhx}M2X(JGipA{&s%X3Cu}+r3QYoo~dJO7?~CGj-Y*77++m0wXX007fV-tcT~p1EVGnlQ^AIAyIR$6T?(6Rbi3Z2J0m!O{_g)n^0yqE5gVU(#MadeC{{lgKs`}Nf~y}e%;#(yHQ;yi`v29Lhw^<SPCLWY815w0#yo)-7Y%LHp-&Z47E`$Qk&&;HX5eUycI3)et2ZsTe#0XNkysg{@b8JZiW*9vYAjt9c3GIav57mlQeDy0WY|=mdgmnW%J?4Ai{J>st}>J%LM$D%Boblz3YPX?Z*dSe|vK0Q}=JXi@S0}AN2j}*)U5YiMXA8Q!|yqTGtQt!(vuS@0^Lmc5hNY@1i%Wpha=1!lsH<G^eW4v@b%JVo&SOO+cX5(~OStX-$Ddn4382ql*o}!^YhkTj=V?@^;bkmj=_AMXfDv?=tt%Vd0OO_Ng_S!Cp;bt#xYjl`6FySX~{8a;mvbCwiPT>hr*YssMdf#PRHOJWH`FwQcA8vfn5D%*Q6Bdtdn4PF|T9-NER7@^*CXv#tL&-1#4Aw+Q#mjZ*T_n+;VsA3rH)GeaqN!T8>FR@;{8L~uTDbYIgQ&aTJ>nSE|P*4Fp1!D9PIw3|(HxG_^rRO+j2lPrtKQ#)#&mF@8~=$^H8w^lZ>kFJypV<yzvLb&lKH&iw>l5H2*#ER;=Q0wl6wb(RHr**bdL%SrkQ@ysTuDZ}$V-!y1wQwqr@J;CLPD-5?N{xMMtWg!KK{`zh)3mfbq}(;yZX96j3W*=bCpE@dIyIMwN->Uw&n-4>$Vw<3ww0PlQ{8|v1xCrSXr$%$S}UfJAjpELDwzrdc2kwAB9$VtEaTD!DXl_;AEv`9LrI}zOqj@OGHaRYg+--oXX_+NCQa40it2PaD#cBmPRF&3V-lk%Unh+BL8<bUXtulRX;Rfvu??GWVn&115Y3LP<SCn$qyeH<EMyue97b4#q*)G*r7|O%@w87xQc<B@l$**djv3WV*J(q{ZGL5pQ#abwjl|i?U<*?2U>_C?8i`G-et>M!ROu!PSBW(Q?AR6w`mV+-yR}_b>$r|xZ84e)=J`$MYx(>XMxK*;%d*I*H2B!H5&-}J0Fyuf93UnW3B>VeI2>kS8tw!1fk+d~4+ZpCDIyRN83i-YAix0301ONOK>z^Ks<fK^d7J3L)#wJ{Vg|d6m!UD|KJ7G!A%swfW(}U&H`v8MwhOab9`j_!nG>Ff!8!bLK|NjwX7FHLDSc3}d>1<_>hJj<p3xf+Pjw*5uZE5-LuY79A-s0N``ldLehy`EzaqAn7PYvI-Y1=(&CsUDKvdC=N%lSu3NS*t_o=9f@W1)I4+9#jhmI0DbxXR|i0=QIXdX)@t)t365Gn9&T3}{O^WakEM*$a^A*bwb63un+Aq57)ilGI=8^}iXkf*&md=8hCG<!0Lc%sOkN`&}h+9qJf-MGW9`$Tu9auv$v6yJ_Vf2TF+gobtTiy&Hz25XQn9yM5hW3DrHLOLs7Q47E)Fb&&crFK(9_jP?#6jcLJ{5a7+7W2(%kB(@gtR|&GpIB&(FjAm*nkA>SGYx;r0tlF9t6(p07|G+PR`A(g^+hIN4G9&$whdKJ)aq_39}=bTJW>)NHbbVqa0fPKzaAv^q*Vc0GCDAI9$VuCNITh|eQ_GiQRA*d;FXUw(*CumzEhpkLqH`|&j!nj44D3uWCfLc85H@{)`%#Cepk`+5Am}R!SpFZyf+O&jhc0+jMjerAw+Z@pl$11hq);($Ep-NapCFG{~k#&8eHVBF=d_I<iR%K<vOX2<g6wTO})4PsxD;XfLTJ0R@1yU(;wOe&<<uVO$>BgAg7)t<Wf$sRQ1Hj;<t2%pPt8idMv|557<y18<5A%EvFj|DWcjJJ(-oHC56PC*)OnBXOJs|U{1jYGYJizvcC*8Buq`95_Ru&RL{znpLMo_uy;#+PLWdiTe!7zJ@Go57wu2QH{w<xx(Agzm1&~?3E?Q^yid@qVZ4z1Wci)5Xc*4be5aEY<vq?uIZQxUeIe>hy%hvc%GLW7qOBLg5K|u^1>oU_?;`}<gv%Y?akYvr)40z-gWeuF<&2?cbbz{3<%@I-S5`$^!;ZWmTwRFv;J%UmcGt@k%qIGS!Dcp2ha=CL{auA1$=Z9h+$>Xw7U0U=R2sIlJw7XUF)L6Y1N&cFqzcNuwY>^}nVQtrkM-Jc+PfhdX712t6cV#@IcEhIPC?GXXM0x!b6zof!gl;_7r&f(o&Ogpqj!*-??-d&^;+ayPSc`aUT_wnUV4jxaGIRc7b7CR@#ZezTy^obPoVZ?M?T1(ES^JOcisAmrOXz7<;!j~>r76t%sE9L;5HVv@&T)t7)LSdb}rXnVKF02Xhf`uBfviEr?e5j9Na*fVx6|6#WKW}P=P6y7v&w2D0Rq{tlJ6GCQ6r@{LJnwnLKA*hG#PA?NH5_H2qEc8l=wgAn*_9-<W{|Nz%_s08ls3xsU(n(=VATNp8#QcgHJI`T?HzjR^2+#qMM}rC75m#G#*^cR1NY`%3iH=2dz%#lk_RD3bn~_j@W3$qKni7%0KsXm<C<gGIphJg;VnOyO9TMaBF%{|j=Mw{tPtVYAp)qM(GIMb-cTb`WtK2PuUpgF~cf2~cnjfo(gS>I*`7yx3d4)?EG4HJ|DZM+0kW_70S-@4|2gKfgfufQE^U5k?%}>?%Nx<}tzO!V_gm8_%6a?ohT2rWPx~Tn{N9<`g4z4lYs`m<1-RiWd+OH8ENj%WMS+?!6}-A#71hNa=#9Kdw{=H~c@{Dn%g#1T&A}i-!@AI|FUk+d`tP<FLF89J!oZ_zy^O$zE5I!;t=dO_Wug{OQSoK^W|`se-tXK+$L-us7-P;Po0Pc7@C@wi^YI)`>Qfj*holdE}vHGgmB-);Zh)-F$jpk55q*TL=c3LLNwJ;GgXtJuzt@x|gu|=`l&Q2^SHArZbcL3lRV+Y*a-v0AT3yVIZxg-|TnDNn-ia#Ezm>q}E_kTfO6|;%X*eG_{<}Wx^#eY4e18QI?9-J`{f{)fk!aeyO?gAL(p*;!Z?aG(p<Q$nX2>@Z8^TCy}fG0IQBwoWd|22#jJi-1XYjT8FU2Y>e@$_>#<#GrPKx2DhpIKwsjBXh?8AJnZu;FXZk1CGbRy1|&H6keLTS7?vbqeSL^^hw$@4{KhFZKj(PfK~C+cPOjno)`13uQNm)5L|sm!9Ly<C#b4Np^9z&azq79Q9@T@m@y)-9xsnocsfOL`$cBnmU;b0BF4me!lClJUR*id$N|}J-##*an802f%x_AU(GCH6bTZ5|`luqThgbHUA*_G<t1ut6|%X1+RkouebWz<C!8kSZ^#WheCQ;K#2$x;$J?hmP0sltqc2N9qy+M>yBE>QS}5TQ(Ph^~NIpX}kV0n9Bjka8UZ7FlMWN&L+l$O!QfK;z`$MmI@O1zCazO$ym5s~+5>n(wvBG(KG<VG9Svn9Z=0KpXbh(h5Fd=iP}Oo3<i*7)6C*5VOkJ<h#N2T?a7hpN6Mk{XTrYCWq4=InP+Cc%YouqW#B~H+82-6(iBS=knlQHjpWec3z+KuPC3PCk)&p=Z0R&$iWUA`4<$aFw91%5sJjCl!F+ssNwQDE-WfoH2U`dw)HQb5O(0yD&SA1iz-g5?Np{wA{QRdsjvjy=uUI2M&M7@B?-34)<sF3^cO(|1?NZAqs0ybJ<RgmHje|4v0I^wS{Gola7UW+Fe${EgSRZu1PD<KqlFGas;2_~u(Jp$rhUquNHSM}f3(l|DKs}(c^-)wLC7-F1`EW=qOX}GD}ZT=ejyP9&h9`Gi(RKLa0<WklA25NT|@wjgrO8ouRM^NFaOd`rB`f{fpiAy-gZK<qb;wAQAvG}!0}ChFU*myGGvbjPBX9yE&-K72PD-+Zom=)f!6da?NvISdFavW#dGJD<}T?euR2h>pKJU>EwZh``R9hLC(<g@#dRRR$$njDsY!yemV)!zK$@0w;yd}V$$m>bnp~bT0LD{}leg!SFN!|&1+-u@;u%Vi4TUZS<lYiXN?f*(eu>|~)QC;cEkFjKGy2n6zQW^$Vu_g6aZ}ohG0{$o3>(g{He+iqi9Ce=W~2hGHJ-d?mI%Aim@Qpyg_y?j1_3KcGsgtKE?U}|^I5&yP(2N9TD(grGi}0WEq^>LQmd9p1eVs+6K^iRHPv3Xi>hdAv%&+i6Dd0`k@t$nMAczDAwM$6KNE&h(|2|dK!6H?<v*+w-A{YAZO^8#rQkq@9x$*d1fYl<dN8L@?#gT7<-rqPEflg}`W(@b+=R+Btd*S)de{h5V6s%1AsL7WMsC83>JotZ^W<r$MwqgKfnu#Ql2O$7s9MmDzihm%M=1{907Nv_f&D_220h^IPs#%I9r>v!G64`cS1XLJl)!r4r6p%WHB?2!7=?aeaAzHQD)|Xwm}Xq!&)dKPw2U(4!XN}YgqTHZ0zpPf<W(5CU7vu53?NN<(1qM^5@l$fQgX*EA1Fp)PU_DD?0Oj%b=z6+d?!sIDX)8E$3bR0f$yQ!1umMvSbCF)Uoxv(U8|AHA@k_@U1>6py`Wwdsol}6fu+~MCrJZJ%qN)bh-ZwSO+VGZB<?<DM5G30{v}Se7P*?n5b1ZLr(ZdK#(rag{DggBJQ|rY_Cr8pJVfC=LHpu`@HGtLHh)3Mj?v&rXlC?wR8TMSnW-^NFPz~hon&NY%|qL|5_hda&b=dF)1j0_^Wkgd9?|#U=<CcpYz>N4fns`pm*co3<L;|UIsn<*msba=u~ni=zIEVq7u=oSPl)F<-o^XJ&Rw8nqYj{K0QzXvT9sd~i4wCsL{S-Fmf)ZqQSU08d1N9}O7U-+;QU~3^93u}p;;J8JJm}fwEa>BEgI?lqi0+(x10j!la1QY?O~QOYJDc%p)7#Q$q{D+rh^*zhtk@{q@m|)fQzMyXhnU<2WM7Xj=J62u%A1s(8^SvW7g&}&%aN8GTfIsyoe!w$+8)(T=SX4e#<g<KA6lbdf}3pk7}Pq4rW;~A~n<B7?LCL<){EFY;c&FgFj{_y-|=#a|r3cW@@z~MKo-}iqdw{CN^>j$7GdFm>;^C($+KCwepUbJO=XaHs{2Mr1X2`zrAC_Ahg!jn>%$>8VI86FB!>!V?oJVjN8pWOEySwv2)j{GwBl3hd>u<eI3PLwPd8Qri@g#-EGB>aMm;NH_uqKWKun-B|@^oP)Yq;8r}&ye9{6XoWZVhcLJ4&Kk^75$^^ZXo8Ys$J`1Y=OgkGr99%0pJ$vgCDnn|R2S2oXc-IpRc009C=!K5aObHtKU@OfjA`LIOMe}4=(g76+p&!-ai=G`f0O27iISL-_g-13BU~$m?u8xm%D~=vT0M>q3V!#<@lVYfWi@-Ybo(bhCmqC~b7axpOiJpW|D8*>!!sd{>m6Ctt4mtLeW31+_D`y<A7`p^4^~K;c3t+V$E&{V`|1WQqz@>pD?i5F0Hkjl-AzT5KYG6rWjB1b`b>g?_E!&);Ad!c?bcd0Od}3ICl3Zg?(Z2t|^CZ6r%5UcZuv&FlI)KDEYIbTWb6Zb$v4d*#WABmYonht_J)CjA_lC?Vi=Z;6k^^X2rcV*7Haw;Dd^#UGv}REkNnlxvPt6WhU?tElQJZzTloy2lUz(FS5|2oN1V+?v7qqw!&0?{eRWmcDu;!Bs=oM@l@QA-C?V<Ia5X{z8ubme^x;GRsyeqT&oT|%tK@x%mzj#3^i@c>!!B(&5WDqNRRZnJCJ#4_x&rLegIFk{*-7yTBlXRN$@E%RYfJzVFcZQug9npxH-Gi80^L0JOx}`jW<O<XQXZ^7;u(eLg(C)=>rZJHXn@)2F@>mwsd)hw8t<a*LE$y01u20BJLcvNjg&Nc`glq4((Qg&!v*DO6K1LsOi`kP<@9kBK)u)oh`mbXV_Z5ve7X@A;+ZLX+n24Edu|UU-i+8edh)$Lz1msJ_EjWcMovNomY)%~U^b0B5Ol9(bP684S1A;rrz)t{B1Ts>4?S_jQ5t{_Di|j5cH0VEY=+I0yDD|&sxaXL@JJaTBS%GcrvW&5L3&+`UA;E#7Y?e2r-pNESI<7kxZ-{Wvdk)X9>!qQl5lSE~F!dT<P5SZG6c%Bk@};JgG&l)slE!oup=(`5<&4Lg7V5EQz2Sf=1y+zAqbdCf+iFsYixoK5RG+oArqQuAWm#QflxqoLy~tOzd>M;e+Cz^%yz{g}JW1zL6*e2KuVzGCzuw(7-Xpk}+BNclReZ+PBy|4bn258M%0TF~<;9j6EX<Q09o*o0I5(@b{T$FmWTVPk4`h2KFHL)2IhrWCi~iA7?abBa0eB5YrRzi3OB3~Dwtg>ngn=hU1RWR)KH!}$>P#>(nmh<$euHzU31>zcHh^J~jFd8KaM?6eFDTnAX)>z^dL&6hZGkmCvjA<*g<>*}iWn`}Q}VY4A9KvI2~aFX$75B#Rs61MWeyAL-`N5KW!AypjGfH%gDzX^ubdK`YB!fk(<tDAK;ES8i0>tt$@>u!VaGBeT0ItKHuS@=?@5qGimWOv@L?WwhXhw-WIcNYr?W){ZJS>+k!+g^4rt2N22pAUGdV@<M$STHb40eC$mKc+AO}*R509O(^2B41h==J95T^2nzRPCR|A2`i{9Lz|V4rnrsl(j|h0Ke^ah8=Ece~LUN^gy*(1m|ZxR;(A+qOvQXdLujt1h4T!vX^qx^ojtxKjB%yx}jHCe6z897Y~Nj>S9dE+#eR7aAFehep>)d=5E@B#zC_Yo#lsNJ~6YzY=}Om9|hmoTLrmR>eJJ>mW-X@J$Jx<F!&Hl4DzDoq*a2BnChEh5BS<lN=38Rv20ck{dW77G#WfN1Ru_MXom5>dH;DgI0!lbJGGaZSR;$B*zd~A4b05TOiOxuGWl!Vca8YMao-B<An0yZ%9K1a7m=@|4h{lD@dPvgRrG}^!BWxrSkS}CA(*CZAHr2ZI@<sg@raN0ATh^U2J&2&(R{2H*3CK88BvU5PLu8qP0-DAPSvkz_a!e`=A&tQ$}Z~a7)4i*_Vt3<5Lgm`kkWDETsRLDsxw<OwkXca-_Sd%CeHdfsK9OCAN2RB_c*jaNm{*o++BCA*+%<ULku<*Drax?W3JwIu^<*RBf_H()_p8ypW1)J|@_qe`4-Unm|)T8-wiQ3T;yy5Ufn#a}r4_iFo%|RKSs<L0@~);fF3_)t)rYt?^|WQ38e|i&R1d>G#>$yTczaa|#0~G_GW_NU%aQ267S=k5g2H^&`b3yJpA(NiNa{8aqdNAGn8w1j4UaVAxzJA~?JtQ<J4#XqR@B6Y-6y$ygS?@s~#-YlCmJ6QHyxp4<9Zr4xXwPJ@nH_`1Wfs*l*N06<QXOgWX9Z-X^=qd%?zE!Tdl1{wJ*m-o0%D82v8s}P?^GUingyTGtbW3-H9lu*2ParPWZT<(Ir2yjdeM@>c7Nu6!g&Umczi69)4Hx6oSHr`}9#^}zYFqwZh%WF3N&0wLk=FUMxmx9?gq~9S@W2<U0V6iY0lL`4tAT9eK@`A#G+QAhD-TwhiN+RmEKGbPb1@XKLs+wiXsUiU3qoPZIqXYYe0&<jR3y^`aYR;$D50p}zPe$<=Rg%Qhch9q@KLlY4(0{lRCawFad{8EwNj+9bGGW5ix;D-8TU?g2P583aOoiIkmfUTUGc~Ty$=Ob8!vSB_ivDkG*bWsprIPOt&!EJyogP-aqN_Cl+jmCq3j@ysHcWuyc_@{a1+@j|{#u#BfF{in4$6IR`s`PWY%yU~GQd-=QhpLN1q(tmQm)4g8i0Zd`MZB0V295G29Rn`>H~OT25X`bmwfaoD+E@9A2p5pf!HU<>D73y5%wUNK0yA((nE&9@>2%p8$Dq=^U+4MYciq2)2KTuMgHpePdh(STmjF@1K?Y6ZZF9qB3>6-`y7rl^TRX-L!{Z;kK;76*eQyw(C?HVQrQI~-gV>!=}Ar#!}xqu@~SZe&LMjuYVR!@Sb_9gICKM9<vLEFo(6TbPM%hBP#?y^$XS?B%I!^(2S2&GbA2-HR$X>&{%*5%U(IG-;*~naYLg48kka4*8Gh=d5d|@aGfsrC=-#0a2Zn?+Pbc0xwb8(~Z2}J7hP#vW3*z86u&2Sf16Ko#6Q$>GEX7ba-C>crVurfJqd@nOVd!j5p!cfCwRCvkKc5OP;nX^%E^lvfB<*?m_QAKT9)mChBjdaIU@wLFctZnX=)tXTmoKK1Yh2zEaQ-$SJkjI|7>nUDiMEHg&<x>4*I|LqsSu|OWp5gLq3z3McJA}u%5dsK1YUwtzl=gjoCyuyRE2@~!rz4JDP+ZPQl*Ao3_VaUdcwl>mE6%_2#?oTH=@toR>Ay1#V#uTsrzDT5n8<*40j`{;_2NiMH&XWsn_@*_YPsjyf3$Tle(MedT4${Qu7ahRxuwvLS_Bwt9$<LSqz_G9Nt9x&sFyK@uKgGVKAtgvA8!24-~4uR6nKbLe6tJnRX{;_q<uzP;ze1AX%uU!O-%W?c(q*`q<ni|JAqBDJE>w@F{EK_@>7sU*hYgencJ*+73M&uX|sHc?K<GJn^(R{j|}+Y)c0di!}Nnzw0NUDFVn8W+(yauZBekV&Q=Gt$0-pS6phhoGQSKjfffP2f8RF{w$(zABHl|O2&W=Up_1d=k-`XXJ&I?w*KUKxk5pAYZ^~&s(KA4#3~;#s3YenCBlGug@6i2;#a?2F2G?+q9d|PG@j&I3WI|SGAh_7`G<L|AA;0GOJsYcEG*^foNz*U>vx-5^!_4f`mM%)qghav1*<6)U`Js!sT2*cRs;<Vwa3`xD4JtIB7zho?nlzt0|M<6iiQYL2KIzO7|5ZIqBU~?vI*b@xxhvcIqd6mjwP4S*<GE;D;`7Y!u6L4-u^KWVQF**g-Z!}#@Ok(Q98!O!|I>XNy}v`#d9z~mecN!Q8GVHJ4#DAr6P#^gp)_vW1!J2<0_ep4N3E-QCsR5&}d*|rP_-LN)F_u0mkblcYB@a6aCaXGj0QH2L`P$bVlO$z_)lWFOm^BtC0el5Y@Us@C;BTA8!}cWY8HA0u9Pgt&P<e=v3#u6;Pox8Av6sI=RHQCFBy}%^E}VlNDs_tcLTSd_Px3+=dG6x2@O0ciHULw{St7=XM!1F%`6smCIQ!O;)c3A!-3a1=9mc*<QrG%6>?zx)f8_QSys-rq-WXQs^xE3VfxKZ;0eSI?)crGj_7+<ZZ~B#bbOJQ3W#is(@Xl!Kyo&Z<bkTt|T5V#U!n2jznTzri2wlgy@R71H$3@bEsX#uIkRFcZgs_0}3PT%FCXaGQ>_kGB!&x4n_Z#w%iZQb~nHBXxC*;07h5Q_=y!{OJ<;_khB<Ra2<%99b>c4dL11t6Vg;0d|}O{Us@e7b$IB((Rm96<heER$Ir-7B9C2*varAj+EG)mP`VJ7$w4sR?^YIc%76`4uUqgcGFv=UXk(T%aSBBc_=SZE6;fKLZ@&$79<&_}sL(MuR47rw3CXdJ)sokp<AWX@tB^kEC6x<@d$r~@BD9|p^h$*bLKV*<icHh6hug3qPjccB$M0V%tKuRg16fV_9pRHj%DTy0?1vs>cUq}mcw}|+%7i1=bg=@<tVRs{ltDK<%Yuc&P!6vdpl!8s4o+O3sHrxsi7FqBc-B-~eoeJ8Ix1H9Yzg;<pH(J8u5V8*J!kBZQ~FUljs@*H(iFlc=f_%0Vy=E)FgW2=<c*hC@Rikzqm<<1SUM0EU~&5OcsKsvIxe|xfZJ5Eu}6PckKSm>oFza&7sI$YzyH?e!-o2WDsEj1!+#gWC_^bfJW|zz@7pYOI=s)e66-T|v~TY-b*y?p*0T-zK4MW5S;x@;)iR7zDe6RWjXu_?(xSxjw-~$k7Y+z&NV#~6Z*6Iui~x4ZDsuw&HKP1)yJ6EvR)Ex{9^0gh(F6jDz?7n;>mHaGOSQ^Yy5Nko_WffFt?Wpct^zXm^$yS;h#?e^6kRQ7fEZ*~!_}^5<?0@m*9zPLRMJ_{{>Q#$+#bpYHBBR<3qBa29R@Yo6W&2|K?wU+hA>hGV#$LavFJtr+|remW?*lGas6QGeqx#d*FGYgqIPly1y_qy*1perNvRY26H)-LEy2pgZCDG^NGq2;<>U}c(h2v!!xD~b5keuSgOW+{`7JIu`l=4L0peie{w#Ea3ap1a%Q3I5QQX;5SDaLT(26>UcF!Uahf6P@!-r}|mE6E)`wDZ-SRhCRwP=Yt^s#XX5;uz4N;WX^`pYFS7#SsjHA-e6P`OqdDjQ3EPxp&N)Kq%rPkD|UL4fqb7{pRps@k&c6fy6w59TTkqpsK$BS<47$lNE1V<+#f09xY7zgzJUgw}=dV2sw1iYE)10jU=K0RC9S;L(zik$23A^hzK&0q}&6sm@8`$sDrojszTZXDYPh*gGCc*c=SH;qNLRV~mk40&78VQ6e9qn@vgn(PKPayOSEwr_tQis*OPB4+6&P-;>w55hLoJ)^!d0cdHOw^x$xYGWJ=Mm$L~^a7jvt&atGbBS{^VBllGpg5j9@PREP8Q5UWOQPJjI%KdO7I`h!IL1|>ZtU<rCb${<!vgv!CDJm5xzQN7tsX%~zenc|Ir4@nO&S2!aBE}HcWe|ZJ8LMXNY`K%Qnq~$-I%YIn4&j@_))!18fWrMhmIUiw81T_7Xz5_&opL@a4+@Fs*-UY5{BF&BB?}|o5?}d(e>-Hb?t8$C`Xh@Cc%9IfZJ8H}N-Du8h{Aakg7dk67h1*Wyu@*pHHtT-1L5iv8OT3#y~C2B7glk-JA5!W3@HhIqg7qg#R?#vhES7RXTY~rqzgOu>!_Fdt$Jsxv4ZsOgO-6t1;Z1%kB(UA;Wz=LwTYYVp!+fO6VoQahc7XXk_TZR&fj|g6Q_FE{Lx}K96arxFcA3=&#~y1gvj`=U)|P`wq>kxwSqJLn^Pt6V=YA0dT+$zzZ@3<@hTHQ{O4(iK#}+05wjGqkX91L_)pmx539^)#=Dh<;0nF0)gu)cEi=I{I9J;Og+R&flwW}UP<^s$@pSK5uAYva^)Wr^2U?g_=4R-$nElw2W*bR`w<hwvsU}uIym(>`Xi&~3PGa@nQ@%5iFMJe_<7uB<3k?dCMIZ<;+bY}1re=Ui8!ztu(Wq4US{ZkmHGFbDT|qdXSn{Wjj@1!?(P?-RBZzRy23b=f)=Q&DKjXvbyBO6<lFj#^7UhxvkXg<HzX!sZn$jpd$)lAsjq``upIn1M1FZm3X@IW?P1OM!@5)MeeG}|b{m#Kdbu45Wf9+`3!{}f%)%kR$mdcE6y;O(81wYM2qAMg&4$#(cS9XP4;Q^ub<iYL^@+#Tlq`EUvRH*itSZMQB84+=A#5Wtq|87!);nN4m&L)RGbKKdT8zYyYkd-CMqzAGP9a4QrMm1i!NU=)9EA#o)0D>zA=8(17!XVyKX{LV4IdrTC3?!wcnNCUpHP*63HLPv?ag-zn<_qu)&NWZgn@M)%le8abaN$=dUo&e@Eoxy&f(I`il=tY45KFzHUI>)V0C<^S!J(`nj16ui%%l$tu{esPQu>Q3wHQ}_3+z)&zW>XQedBQD{GV*Rw@|)<%_8ul*SGQgPbT!nSknr;_G3{*4SGOB4D|6dWwvG4IDf}K;Vt<W^A@l1fT3_#AUrj(QI$%4ahs%XId|ovo$8s~YbC3bQ8!1mj9~o*-S4yOV%QeO4kzmk_{1vs7xex%snt?g|IZgXMOM?;7-Hhz0ts<xd8XjY9T=!WJ^c!tnJq@*{U2fJ``>*>f^M&LRywddp>=v-@Um>i%|^b2u(KvHVJqulSUkLacT^m32T<D#;Y&l-Z2gCm(O2kWvj$J^!ISr!8!u3DSN6pxZL=?;qhfl4bh<)K{w_9bdtv0SxS+-G#f)4d!dPTmh%g4pw@l4!W&efNV)()+fNrY0Wkp&->v=NWGN_e(Rse!_!ah1p6qbO-d-X;Acw-ITm{;Trvd%Sx-yS9*i}9)QxurMsAc96(&V8Z;_&p9$<Sh8C2qdQwC#=V@0^VeR2g0g_9F>~qWfHMPkyl=d>NMuQU+0XKy%>;dJOod+dGX)aU5Eu35q^oM1aUx<B1xJX@Ge{hWOEt5CZ8s7r%-G3*U=GH%<Cg-S^cyPYbC;bjgf5%HAkVGq&6{5jXpfV&v5*o`EKfFa=BqO%~~Osu#_9lmH%BDGzMG2v89G<j{Vth1&49(6{wS+)}ByC2|pBeJ%muBj<WWNV^3aLc2^R5S{;o$5&AGPKHMUSBP9uZVLB8biZx1;-_GIEGG%fd9LThQjRP*MrpTlBCe^V18G}lrcwD}F6_?`h)u&)9<(d&1>zzrNr+AYILAc9c$8BImqaE9stVg~^uTvE9xaTVumM<NX5CtmMo1)IgYLqcSE<`1g8#>X6FzPCvHWA{ZoG9Mzxyzk!Ac~@xQIBj*$el3@)$`Y+^+y+cir`sgiy~w#(S?TceaoB$itxRCToP^dlx<0p7<ElCa+My3fKA{A1Bk?2sFf2iQYxmvBs%XJ;MrIARib0Zqpm_DFPK=ZtWYaX(%4|0yY?8P0wno*UJSvBQjV+QjkG=(-M-_CaK!er7FoUT1RKnRZq`alK^+XqUM6B_N52WzKyDRK$u#1uJda9%`2%M9F&`3YML2~dW3TbWWJ0}gjM#G8(c>?1_Z^eC((aHksmSXD`quXX6h<uUE76w&^M2W(3iAC1i%4j?Gl*_S4;@>a1d=3(oqJ}VG%8KC)s$gA3R(rNi)`%;ry_(^(o72Iv;l7h+)zEqxZR=Z37nZC;w>rRBMq+&1TWFG-oSy6i$y<z9hR9YfE{bZDUYQ8%*+qr`pntA!hp<xPO?p--KSGwC$}4(5{*BIzp0^om7^TQ0q&Wkz`|(+amCij+}#V)Uw%Th;)Q#vK@h+Gar6_DJI97y7K$>A1qM_nsL#Sg6o+X&5n+TXjm@Yb=Ml{CMKS4=zjRQUdCftuP1uv(Z9@942&WB^7G<T@lC-t>J7}f~5`V}t;3UPrwL<a+jB)qnWCgj@QS|ru7p~zx45ZP)BnvYw!4^IZoli2GIPrTL*`r}Es)TmKK?nxA9+Y6<Zyxahd*nuQy>>mb3jBwG`C_&He~(zepTO8kVJSo={5$En!#uVl8DO=SB;xY##ANTxG&e#Us<8_l)5G09AH1pSj*dA+NGLY2p%VEH*%|$Jm&C^*!v|ZeEKcCwPsp20dRC?!dy{ZF*x4eL77+Zw@gmRR1fL;3_(fp53`2La*(Bs<S|h;EM$-XglpQafi@SDpjq&m2Dn*lAJh$T%h~@xux7%rA1$T)p+?>s9F(<KHlxS7x=$l<Zv(6$Y`0}OSe#Yn}IZCUcPHH`wwmBQZ&+7tn6eGdrAH5bNt;fx3xX&$tkGA3pgZI_F+N~~l+PsxpflOY)@b6X?<%$ejmy`~zI_HiKP-A-;AVhGSzG|ItD$#E1J#iRE^eXp0hAe$dO`5{MDDEFlUtA_>^_A3Hk1CsGl_VsPl{q<I3J@xOYvUeurE45{>tJNnJX&e!WEpWM&*4s`k#jYP)~GL!PkT@RqpR%Pz8*OeoJxcO!wh-L5zjtGZkM&M)hcNOQoWd)X371dOO;ud37+y|7>O;n0<~1qE8GiVH`HJ;ceZUM=*sd%ktN|Iz&(^>q>`JkoQ8OCW2UclfdE#ofp)_wt*g+FI&hPZP4x&(wW8|z)$NM3|EgtGA4te@<gwdGrg}X%!Vp=?GAam!Jz%PpED6n$Sey#5nRE=tffUNV7M3}#6RKY##P>0lqWw79phFhsA74lj9My?>hAr7tdolnif>uQ4QIkc}oPW2(&tjW2`0!Ja`J<)6!es|r<AH$;!wM%K*%<S3497o}IPgJIV8!hZg{@*%!@z5b;Cl5LahnFt$dE1RNArBK6e4@5xaV?;=-PXX9ssg;{u}7*&MGB2wdB$;cj~9>kQ9i-sLcSg3S7t~@7stFtnWYy+a_z9bQ`}4Oc&*75JL#@haxv1BR1ner)R&{6WwB~?GO!dKi+q_9Xjr$3!(K-&R6LYB$)LCSYH9h8tf<nj1+37?Ocb6Ccd7VVrtd`s}hLiVpIIIb4{<DaYxgAW;5wYSG7APId%$wHyFLZwY$6Du_fw$EJsb&mHu}u%|plW#h=qKE<}~xfqt13GeTju9NKz4yi7g?2imnq5)+&6cj>^Nqh*T0EJ_F4VTkXDxSIkF4h{mMjd^=J(F|tv9?VG&a{QL|mITqu>_4<BDTru?%|f+$Dk{7OjdE6N13Fi=qntfbkoMzB6hx&2?^wzT?wCg<3u+)6C!5d|H&Wc-(=B=k(=&DJ<~n4L@(tIzT!5+o+T|@MReo@%K~qITFYEG2x2Sk-FMtbJ<AK%g-K1oZ&BXCA9V{~LZrK|7VA2k}5IN$ayQSpkp%FM2o7%OAR49R${Jkfvy$LU3-+7%9bCp}ekxUSqp%sFK3zbMHHxu@?;C1Mztrf~Y#f)&<mn3{hym3&7)6#KfMOcdPNos}(K=u64SvKyx%bws?4(5)#hF`~J8u7j3I9I$<JCm#^2&cqyVBteNZ4lcSAcCquy(kuT9p|2~a^M5Wu~a==yATkJR|A1nFONY8#$zFsuViuLM+YJ#xX6mgg}+~PNJ8u|QpkeS*nYLfvbwCTOTe&GLOXLpW(Xbds$3R^D2(I=XHCw-K(G$gm*i@Dwo3D`=tAJGscgkmBD=QCSseT$)af<&JnYF9Rg)g)=Vh}P7RE22)i`O_JXEXI9q1|%^N<7N3<lf|BDP7;I3f-3q=rZYGnA+yUfM<WaY_B{Agd$rP?TSjRS{f}t+6UeXp#A;auHDl2C=&|nte!RJy{{(6;&bfAnVP2$2VB(-<#s?&Sk77eag}u%M8^|S{n~Z3+x=Q1xI33p-*`xFvP60Mv+9n0wnx)`yi5yEQL}0ih<%FV3ec8RZm>?NvA60HN&OGc|;!0saElC)LT$asQ?KCRhr@>0VQPD#D|MnK@teq;HCqP;u9N=pSpCl<1oLv;JT%@?*j5%$3_f;9!>o1KbN94U#W&q=<4z%`UUtcatBK0aJyP(;xK8N@Q0ZP7={4{Jp$&)b;qO$WKw~iY)!LZtV92{+hHv=UI;Ug<Xs`301(}zPYbsV+iBx0eChY=6cVU;E9O&v^*(gf3H-x`1%;?l*@GAVwp{|2*n15c6V0q+&j6aeTgr^CBoJLh#m)3Q#25m6)MgYndL$T!5WGRh@u7B(wml(sKR@|v4LBfUq6+{sjTAvnkgV?{2%t6ZT;|ZlA?4+WrS{r|qat=U_7Vl#6Tn*GR!0%=9}YK^yv~r>uo^^;8V$nHA&!}L{2+GB(~X3>LB=B?1Qu9@Grqa$kF$^jFl9KbF*5N#9_c4KL{+*PWvvscXl_q4wUKRe3^(<W_%tRdRR7aOaU#SFODBf+^~*RsbDvtNe18Pyrc%dBgZ=iwdEPQXuP_6KCSF6Y->SuU7qLYvs(}ZL_y;meGW^s-QcG4L3qk;$s0oh_%loG&13M#AF!OFDmaO8N0mN1o-sT8BTCD5r9rV(yyd*Q|@lW)Qfp0u@t#lxIW-m`5>G&CRXadnO9_|<OGoSXJg&w(5R$>k18?fI;yC;gZiJ8fO)v(#pKFisKoXx?euNoORWox!|o?rNB>D0pDmAxMJdfDq~KSphe@vfb85@Q^X?XoJj$B!bOwjo=ZuVo@|9XZmx*zvf(n$i!A<MBu^sat{1!ns}2JB=dJ_M9YM0$QySZmMYHNg#MYcPSN=o30o)S^UybsFb?1(Onw~?Q6>74ou&nqs7rt$y)^>K2JVnab74UJLjfqk1Z|o8Oog-dE+fKw2gMwR1L4jc!&0yUr3#mJDFF4vkx&<#Ql~W*+z4XIZ1ci@t@CVk)$X^#Rr-knLpDasvLtq_I?sIO<uBvr6RiXC=Se_jG*8vS*Eax3Jkplt+QF7V`r+2{m6~^D7#Tmau8!3&-ywR677dHC<DVnOU(lTB;1;3JA;SCh7=$9&6P(1uuH)h&!H!{fU@BzH(b~pR#TTcvoe)fLyMR;k##9sm=iNUvT-7560B4Shdn{1cpVB&S*Poe9N_Bx2*!zGJhLtU%6@P=>1EV%JgegZ`tf-{$VxbO5lgQXFo8V>h1PilFc*InsZiGU)jFQ&%0{}EM5rE$<K?iV1~EZe^pt3@+}F$M#g>alB*15^rQVR@Wy4}XPW?eXS<8EUyCBmv37m)U#`4X&WmtZtwz{&lN7js%Zd@%c^Cp2pOBX`D)jOxw6$Otl#@)6n@tHlJUl4n<*tpH5!Pz=^SS>3AD|OXsRnKZvhZa@Ye)ZEe^tBMVsvltSIzSU(0<%iHA2xh<jyB|U>)IqD#~s0f7!v5sBX3Y5MbRt{uRb4Wh3t;Z<67ur9Q->+5MH<%Hs{$1@tlt%f^c3O963wza0rLbY|;jOuUr~((MgwPXU3J{n~}Z+3Bn*9SR;F(hdH(ZHY_YlOR>7(GzjR{S=zs=m%55=m!ws44y|kBzbX9R;|4$r>wev{-?80OrUOMs%w<^_DJpL)LmDDKePe-7!zAP`HKZ)7Y@a)G*XxTnueAooe@{Z6ULcw7abUh^u_Vl?wIImu>-dE9y1=I#Ip~cCl?AWAK$VDSqfXr(TNd7)jg!JfopSSTyI&kiM?5$sSRlN?fLy5})H<m`Ara@i2g%blCfKk0q)FyMCis?p!h<~4K?0ld8zT$?6Ta?O{ZQ(mAaHh?T#h>QU;GFyt!FT4UrNxJvlmr*5hGG|@R2b3rWL3!KO_vcND~6lE-g43oOLVWFhAI|qWP2U>fy+~V_Vtf2nwxAlw9;?^UMcv8-bDSnc*e^UccHC-hSx$8_`NvzKIrL7bQd(HMP`2(XLhTg$^YhHq~JTctsjXh5a*C(#^`Jn4lDIiQ`^__fSW<=c%CfxOymPX}REdm}aDJTZj+1J&P9N04hiDJklxwK0W*izm~+PqBL^-sCATYR_C7gxJH!ejBCDI5oHtaic;vScBm81E`UkMNigIf5EAFpY`~MK%tiJ~+*kTmC?LCuE2RlU%6KQ%#IHNu3vR}Sh~G*o2KveC6SPwRwycfW4SZjwxW5WtL8116VK?4gw+62Y3b_dl-*TSkO9&FV#5z(&MwECfLX$MCTa4W-y3HG%_pdoF_^s(aEKxgHg?ti^>GQ68DrP2%4G4v1%E~B&{c>^5HS|}b3JgCCqni0=(h(NF8JC1;KD2r`E*0sAhIZ6_y+|v{zrB^noX-!bb7Hs(7jzUY>2zrnsHZG<O1oJ^0MeM4+}$yq^MONBcTa(QPmO8)*WebgI}d2!!2nW<8E}`%FHEws8XT-2u4%M*aAMczJnKjV)xg#0xOP?hHLy`)HY$}2nro(rj5g{JpA_#xmM=p(JWYLk2F4I4uKvvr{#$Dk5kAfTqe!2H*pIO~;k?RHB=pBAf5rIEaE8w{3xio0kvir&P-ck{m`N|xsQ>p+m?bTdjy2=s5_%AtaRM;@Y(<##tTF>uTc*UfydHis>0|#4XoGVN=){nO*|hUdwWjY-^cwrHAL_Gr6{TYA(bYioq;Yr^%wvyksnPmH5z}n2i<$+P(xeMkD}@(6Vo~Lz6jw6r&t9-zv=i~nP!npx_x&r?l<~hrPN*FKs-9$}ymX^dFN&maAe&mYdCt$>M1ctNYI<(MlV*v!*W72n67?6~*))mzBi*<IUfN5<PWf(d44@<r?)}`Gt5=u5o2y=rt9_mY%X++5hj6pR5mw2N19GeTR55{01^A#3JTr<g=^P0?*(!2IB6awX#srL7s>DkT17PBOi>DCJ&Mrj~O-yaW(^FjF<AanxnDB^&Vw=SO3BJ#U)T)g=<*rh<jbQk)t3=o+prLKHAUGv&7c+k=Zv?y>r>P)N9Y;-6LBnTH;{_3cOU3_q5Oc753WE^sxT6Ds4^ew)@3sx0fo-RWpJl`*wI97)N}G1G*`;8~JWV-8wi@1tqg&(%%m67ICVkSBLFRe50EaqtAQx)2p{sD9G@7lWOH(u#n~Mt?8u*=S;nW9}dK*e~w{b0g;80Q!QFl_8)whO1h+QW#14QL?honVB29a-kvCnI|U^<^XE}uod3=qf9RtU}-WpSB}ZOj!bsam9g_+?#OOtcg7E(0{IlTFVK;+L5Jd6k<etucQS#$Qz=hhTwJ$}+59_`{8xL_t@3nK4EMR6rt0lRdTY=A~C_ni$6{YBtFK+~nb5N^5*-6(=sqsov2EJXvwhLv&dr#M@M7nlRSSgPhnlHO1I=w!^VxF-rC|r?Ub!5+ZT5wP{b)3<7jPk~0O?3~FPfP0Z-Qh)tRQ@K^RDa#yEbz(j7lg6MXf-|L!!&~(XkfD)&{(5iq6KMG?=^KZUUW{)z`QSGcgCG%hrNH{T^rR*FU>?*dtwh=RVoe>43V1vRCFPHKsJ>3}xSSE+2{GJ0EtKdE;*OQO!0kEgn$_`1gn=GIfyPyw5Ag))a3OdJCFHsIicn9g?|6!sFO<4xjeCz-e)!M74z$qzW^0^z*;R^)O#l^Qupn~_PfUYGNNNpg)+p3iZ)Vp|>{aXZXpY7T1(uyJm&~OE2$G&BcQ&2(ovLHtV;gS4zXpef5Ad|64T#IA`@k~dvN0LZ{^eQ$8gnm3ukyAjcc3dsV26a?OyD_-K+xsp49_XAqtgJ{GJ2(Yf!Z28rEq|_YoPjgqJYB=iD+l0<!^1ua%ta+E#F|hk7F~c%O?SgnAFD4YGS=S%0mWqxu`?AtFUWYb!~kYMKw7U{Jyn7Vn#yZl181G_yvPZ07$LhK8Fk-Z?NFGeyw)IrL9+xyN&|}E^|+@IRjB*$$$at<4`qw2fnbp(7x%%KV%Wh>pR1LdCW?;*>a*7BTLh7DXdi{lNgRrHy(0sV;hJ71NdZpWIa=cyjSe{L1V3<i>>JHH4|GMRi4&syHWkDjv|%Co;0D%6nl4Des~1?KvN-ZWd6!@!Qjt*a@`DHoP@rkR&>lP9Jks_Y5HH5<#vL_@_MPo=)Utn6k-}fFm^ZEA#H*7B{eIUQQjZ$2Q4|~9U^sS3@p9utb&$9HS20U4pvVikw6YztD?97}+_>{LU&}$&;8EexR>=*7qM{+7tkWD?5pOWvbB7IE6b=kXaS*W^)(FS~Bpet8{lRF3P&OSdG4Z42i|c`5va@q}5eRaGLGk#|bYLp|RJ<xU;9AW7K`u`n2wTJ~f*af%gR=s<6_H68@Y&|XB0?#g0f%3Wb9C8FCmp=DmC*rkjqPrHj?C2JUStC=&)z=-XH)fW(ljEP7n^I2mm!ZW)l+efd__~bMDhdqAAn7nY;6h-ewqGQ*o577CrL<^?93p-FxoYE3<aVdmrlGKejvIY$MkMc6K#7tnN}G#1$?ZFQl3ajhN3ViH$=e$N^7~gM(o(#vr%`<)&QSHO^T*EHa3oTp{i)&`x61nlx$7r5L#V>kVDi7pHyB*ki3D!>fmBfTdnQDNr1tVxDJ}nONjDGXej72pwoCM$k$!UQ4sbz=_cW`0pu4X=-7-CDB&P^L2lk_GHN>g<A}`n=V$0ZD$Rb_vLF|F?W;4<@;@KMa_iuf2nj;a1Wu1OSTC8Y&mJNlx*;iW{O^78@Qr|+!p#z{_mN%BUP+J2`}{JSvyuR@-0O%D+Zm;F?)k5Wx>Fq^tI6|Sn{AMkSfCHZqlt?Da?Tae{tV@HAAK}!ltM%TXx=8blztNa8K5BFBlIlO<s|KFht00zqc5?U?7W)<PwRHSF)XU68cONjb^TOL)^v#zvGDl0L)RN!taDb9it_6dnDu__no0y>mgY|%YeaLomLXe_(j1bkFGG<ROx2-4e0sC_h8W6bvWVz_h#qN=$S4--0<JoN(#HnVap=KAw{faho~S9&)WuuOEkKu?NY6<s<LFvUvHQ@U)ES9fSjSzl#QcWq_9KuT5NJwt^2g_ugq%>jqvkH7Kil}Yv$;Avm0@F_+Y9SXCpkRySQf1RPzn1Bwm^q4=n`}qj7zB{)AsoIWHxvH+#3y#f(6mn>=YU@FaMhTOg*;%y!FmWTKlLlmc<MT*o{M`#ym)52~7*ZBtb#F4M~9jaB>(<`1Gw{`coEATv&e)oKHtn;|D1-v1ez4H3DirE|7m4mAk8MN79}7Ao)3&27dC%z`$8n48(^1>eN@r(Tkc8W-*z2g)Bj>jUdfva|pn}wa_mVJqylspcWoE-e{|Wc+uI{S%Y-{4+=+qaMN6>bTHsq51jSe|G^+Mc0bd<7tHi`iD{O~HVr`CFnNL&L?>_%I4^u;LWv<G>pw0A^?N5;TH<1Wj9FM?tNCb`%wq}MR=>+;lcDVfbzjW?-$^DNm_^i}b*yTML(yvl8Bl+E8}35hqesKoPCSl-;KIL$G$AmDXN~AeVrI_zt0L8|lefn8SHercQ2K=2TNCdpJha{|A8TkH)BdbB?>jdOnO7CpWeVw-h9-dtk~X5HH$R~xmguR3c}zC}0EtxE>$#v9CsSo-i71YSy&Qva%X#~52!y#5mPliKc27d<>-s!cB~v(j@ZcD%abR^@z#xRNf$F5dlfZD!4w&XJ61(lWdJ3k8e{hp>0qzEBTqA(JVw=;ah5m~Vhe<eM=l_za(L_9%QHuoY?4xX2ZJW{Y6YIwi!57~BJrn|?(O;wlF^;#^B4tN?zF=6HBjCj(>^%k$zGd^PG#;=4wLw&>0-+r-@_qlqi}S9yG?Amg!n6V}-p2cpAZ%#_3Tv<y;Ea=YI!OV(5L|V@A5<z>fLDmDAt=)KjytU@Yf6_3R1AK#qAqgpvm#=NEdCAh3u+F=%TtJGB&S@8)yzJUrD=3nn{c(jQY?y`h^?WvGEiRsm1(hja_20F;ECIG8FJRWE@>*E22;72b9O`m(t*w@j)k?TpS@psU2CjP*W!0PXz$t|$Z;`bqFJyKn<Pfj%s2#28?9%*k~22$3D^&U?`4RZp9Es#CL8-v>}m#7%;f&~=R}&*4;Vq{mpMd)6@{Svypqyba1<edGun>)LFe@+v@fsfQMEFV?=sNJPD=O#?BOGyZOEmHCRM4RkqTi%U3&5-g5X(XVmRrnwqj@QJ}$$w!BBjwG-7P|B6>wHrRPF>IBp8!3}EPpME*uPHE%XTCY?nIGC@HZ610f`lHP*sdKa~&{MmIg%czp=xP9{P{r85|oxrZaQxS&GDAz-khB|SLH+D-rs#=o|vuMnuV6W(&^aaY`{!@@p)7-l`W+v$`nBYvX77JZzhz)e9$zc`(0Oh2Q_SicZ!Yw(9f46Df65>{BXZnUj!=qsl`4xs7HCkn4SvCZN;qrs3VY2gGPO~&?n2NPz{I{J16AscOSYM!oeEHXY>ZDm^7KZm`rex{ABo8jrWVFtmWR-s$!Xrhw)B6GlU`k~+EIE^NAoT9j@mI;3{EW&_(6?Vd_|EMkL~UG<H#}a(>{9Fjpua_aUdho<bYkJ$x%abH`mDCH`^7=LnFyI+G`egh5GmASVE14g7{IY?!sw7IvQ;sk{-Lpw!;3&<m57Aggl|7~_s!c1znG+OLx!O!6tZllh>#_fyy^ZYTZ4+tJcZI-#km7!T1dOCHrFXoef$KB0~?KySalT)fgelO;vjW=3Z&aU+{h@ViSb$Vh=I;*s=Q*_QF#IL0R+3thzkkl6(8tLaoQkamjuK{pm7LjkWo07$23V`Z35_*1!J=fRUimg!Jo5Q*bt{N(o9)^eM}C09g293L_`owcAF%4Pdb#<z~+~#v&Ij6rG}6w;X`s#IwY;#wG{r?`pdX*51AL(G=^ZBk$lp;JbUQ_h;A^jhe2SRDInegLC}CDzU#Y}VIc^KkdLwsCx<Z^BA9{RLMOy;)`yfM{a}=gg@00Hp=VM7Z)hx^ReovWoHltOCJ;RZ{NdrrBw($ZaQ<8rY4fcA*vq4{ELFJOGXsyp|F0r|{`#)ORq&v`s$PA2@*M7Ry25uK+y)VB{xwPE({IP+2`i(a$dh`jDeZrzMocAfRJ|GEhlt;HT8qlxhhz6qy!q-_CX=>hZ8qN*m#ETpN&VGnZ#V@xrLaO^C-F=hd;xaqi({=FB)M3#N_<6K@qI@E=hb?_+5@7Hegk0;H8hJ>@}Q#6dPtcNcZ+YEMRx}*6|KcVRO-p2ad|<8t_?k0*c*ub+(@abrOTo2&y0UBg@{C72sfE;iAR~CXpN+)XYyg~UylTZw4q9ox0Tl!1C)*_2fl-QQjUTnImFDRiCo-aZ*IamY>^}dGy5q8BpSvv`BT7bVe-jBpN`MGG4HimtV<97UwWFDv*z5lmQ{A-LnFF1-MHRjZjlso5j;wQgQ#EoRdHF<9MRZj8i;UrAKO2MRO#EBO%64W*7oo`SHpQvVjp$~6WpsT8^xAEf{!~R4e$`$)Wh$#8*G1wb7wS3Hwm{}#sGDZQS_AoFvV@Gn_@mG&*>H#^*g6$6TrMt>Pb&ZWvk03Fb?YYet<yECM}2TKTiM4(f(gBu7J}La~|B>&32?Yr7DfKcs!hTLTk8hYKlnW?#9nun149zCwGPW&6wf++$)B28K*cy^J(QrxqL`j=vJs$jaa|1rd;DiahDn#K|TIph}EpTKukm_fA%k53M}#IZlOyXheUSLyE3uVK;9Fn1+4jc+1S<WI1Ycq5Nq2vETO;DvbUnxjWCKT%vzw<%$SagOg|OztF}+gQNhieI2=)A5&r<%qGZMV&R&;i@bqrPG$`d3cI_>j%y+8s(G~^QyDTjjX*o%?PC7hX2OnlOq<PciyN4}!%2_fCd!M-ZqMXdhg~>;XX{E-rtP1$*0Glz_vYOC+Rq3Ey*koG|yFF39WvM4shMspx?H=NnkY^n*%K3L2NHQkBOtWHiU;#^3ZZNqUASt3=bY_CgwrvOt9}+_^>XsVs5bN+$H}py1A=fyqA{`HjidPlf+2LYhwH@YxZzkSxu1u@jKm#I%hc#WEGCEmvtBER66Q@7S)N?ZV3Ka3`K$K(LC8non5LTj-^mIo^fM#yxe<=v7L~Qa`W-KzP)TlAF3`c+m9&}Eo05gyyIBqPclEb}~>5xr%Q<DZ4X0QmP8#?%DUhbJv3;|ApxH>{DnzmkQD^ud>E297g+A)M|-R#OvV3|wKbqMaLXH21ai->1<dF$<Qalyf1eQSsZ{33#1nglZGPoZV+4zKU9eyTVTFy(|jyk?YATv3n6J9fnO0lnJmjlEjdcTSPleQypL^GMk`?7C5PIIWj&pp26}CCoX|hCtYxy2$v9TfjFbiskEms&{WjSFV$jI9LGGU}2_(CZmd2P~osDVZQCYGt}WjleocZLT@e<;d@t5*)VR0a7o=16Rc!FG_Du|QXQKeD%<*j+)AD28(b5Kk#WA2FTdCEDO^kUq~jBy6a&rhC|4Ocmb$gDRjvf25}LhpS98h@ffcK5+LVFR6zw9ZS3(cY5iH&n!8U3KH^Hzt*S9fe;&e#Jb(kuL9E5vAJ*WX$#;UCG#KYs}n(e?awI6uOZB-Bx=Kx-}#V>o>M9Dsxi%;Pf!2{V4cz`N&&S$F?m`4r5l4i9A5?Z=OB^?t$2F18$-M&yB%bZ$pinD!ecjynd@B~w#YiTt5xZ|_~OUG23DzXljS|B}&EqyP6(O(TN2w@)HS%$tB9#dvj-hT-@>|=*ePL8XyGN}{3_h(bwByRGb#*_bHSP-`(+Wn+Fpm4CK&r~quZ+f9_j~h#8|C!41uQ(9ibpy;3{s-^onX#1y^$Dqud{9tm55mtcYPB}|eV=92%68?#fkF!x9bCHa`IG7wVSxtr2+}ckf#3hTJiXyXFM8lY<%TI_sSJO=VIDH@e3@=jS$TmIYnT*R+k*M9x`OeqLFgS<IqVF&kg>CvfhYm&NZbE$a&aB$k(&sIr*`Y=zvQik;5U|9b0F|4du%TFr9c_5PgV^`WZ^@o#GLuhBWYcCerVK>@eXHap>LawN?zpFU~oGWmpkU~O*BM7LG2!M!q0N7`cSfQ%uk!z-=*dNS!L2(1eNW1#R24rI(`SWP?EyQfu_Ui8YM)Z^COyhwTCkP7k##e>q61|=M!LH3WTek-CRDb7!->!E;1Zm;kaZ`=?VjA809#h?Hc+8kQ+DvUMAqL_6FUSP&;^1)V`V*W<9<K!cq^USK#vE1bV8jDig~1IzdSwJw_icap=JTyUWiBgblwr@86MLyhgmG)?Sxya<Cz3F|#@Lh;f^i*||m-)hbWK!D@R|(^bvqN`j&EB<-wHz)i>oQ;9M7t?Mfl3r>b7LP}#V8ws{VWjqhK_kJV3${Cu!?)OQv@;d?{-JI}0%|*-rR=?r%-H%%?qIKQZROeRD*dzkWnKYumDH>jJBGYM=b+3&48>`%>uWHi%H7Vrdrk6P{lAqo+ng;)oP*5OL&l&$<#Qcd+0XqYeRNbQKJX9!o0&}JU5~+f&s$3NdLXgD%prg_*RzMB;Re)>~>JY7lVk^~(y%K92E<{Db=2?=;=XZ@H7!XP^l;>-3vykR*kXt5d+!IZBpkzlTLobu6Y4{3+#x=8b<8tO`j4?B%u2=Yg7J4gs&CDx}TK;#J%l;+XUf1Ox48b=*{Y@P8l?!mAn@z3bIOD`e><awAfVY?A6uIdvb*Cb7PWBcA;h?SHbUu){9K+>|8o}IPOO{b`b08a}aizjXv-risQ#oa6=I()7_*Q+R$SlygLudh+WVUP}!Sp03cqaw&0Ww(;_z9<ssAVkX3?GX5%Eu&%GsGWNmG41h!~$9RB`q<hIZ<Zx!E6xqA~xm_C++;r7fGbtgC05dj}eSTZ>N|Oz%YDvQ^@H+Vs_?bHKe${s^}WsNhkEbvGC@15b<>YV3*y1Rabg=3J-gADV~51bU{+9(K|1Ki?hZp_u`dQiy0TEmv7g&SfHASRoZvP<U*!LD|u9W-MNIpf?wVL6Z?=n^G_2|B!cP;9bNw^IA+C$gOHfm=U4qC>wZNdTav?aq`n&WH!>08Y~hB_Jk=6v?CxRyQ>#?SIGeA2Ao~wLhNG!#5+I=Dvon(~dN8C+rN_L0B&z-tI2-WF2c+**uCny3v-<Ee3yJ1V@IeyO(~#-%U2=fblg~dKQQDnz8^sGc?2%u^v|OoJEN}l%EW=dU$0Lm3Nd`k3!pmYaEgD@-W{%+Vs|QM?NC%v}*C?0*TF~eKM4K;EEt0rf94JG3i5=@4-s`p)hh~9Tsm=i=#=@Ed$W9{0Ny8!FQbBY5Ijcgdw3dWa7-RtZtXag`knKs#8<K~D5Jn0ZAUDLLg?<T0)N1hZk4gDDqK|dEMDM!O=5rYJ5?E3oFJwmizH?}Sk_@4cj?Lpbyp>LeTiQu=;>>uVAfRMaaNt{|s3ll_$wUFK6T_Mu$Il!^Gxj}r3EU(vj=vUBca|aQgC`4x-hxrHa|z4R*CAJXA+#B?Wnu8W9Nc01=>HcoHxTEXokI|<vrg|QpC0kVif;}D^D`ig)!>wqXRJN7GH3mN)**V^No2(a`4Z>2H7ptU1*}o|TFN{s<<c_%#G@`sejgxE+;cw*v*`@7qneB{(T6?UT)kZGB?#PLCdJ55jpSrU1^p@ovTkwNsF+|kij45xnP`RfD(MjhZ4O!Be;a7H)@n&gq9qQ_*%*rE8dde2;lSy<0#(vU(7ijl$>x$ORHO#<3PwI5016gMwS~6R6}XMZ%eC_v4)m|TP57y&uHfH)%7x9~vNkI3Uxxu-Qf50+x>Ha|mx#SU4Kxfe0@FqCu7wr@Zg*9FwFjBkI5<la&I7?EKu^sE;7y+2uQleEZf2vJp{QO*7sx3|gDXQhqcJgnA5)!l!j{mdr|)~|ntPEK5{$NKdp-DC`oCo*rdD7bw1gMz-}@O5gSlW4*S_i8$MX~*O(OeZL{vNXbkGNTZd`Tg6uF-=K#M3Y@B*)gj8Q=OkabLoOrk{3uJ#>`eBed^q3TP)m)alz;(sN{kSHDWh=6P?Pof5kfg6rT<7<ceF90Y+2HZGeaE;VgWWxbLJ*bm;#?if|8QN)sDU+%CJ9l)Fy*?yOeQ^^BBto`c=7&0{ker<kgpkEVEF5FHtIn8US_A3YQo$^8R+K6nsxY*c)vkudM=pf@q96VEI^PYc6nB2{630^Pv;d_df|OwHG1CSxrgOiK;9>5QA&i!jGBsY}BIy-iX0tr<)*m@b$rj0zoyk>KNB~N%gffEls~v{*z7{Cs=YkvJ&T0#_+mMbQ1vcGLt`l0NR5dY2NRO_{W`{hVX6%8p`QsK+9!-bE5??ENb@>lHn05)S)=if+pA2TiC2u`5Z*qt<SywKd>qE%pVxWbvG~Y*_10g_oZ-v@W7Nj6zZ&bo}o*`r13>q4V>$tJR>d;gxX>@tTQ&<W$N6EyCp1e(&Yt_LMs^HOCBHAbqgnW>-gm=RFk>Ac#c~sI%VHKFU@Y~v<Sc5zXBNzD25v~dbX9K0Uti&q}kgBswiT!7UXT@kMQ@@5>8VKB+hi^hhuXA-7Yg5Q3_%d>Rlc>>LVUz5RUMD)T#L^K+%2!bJ6jok7W9P5}hc@U}zJEAg4(M$%hnC2DaHBfzj17Coqo*VOBRvWUoX4af$Cb|0kwM81Pe*Y#9C#p<Vgv4l>xHIXMuk#GA3p&yl1MR`8bT{(?N*NL3pg@>V5glVd}cTN@?~&_JrKO>UkK_#dr6&UYT%MNKwY5LVs#@14HzZ6z|%wNmGrGK0ieko;1LGPLzn=oI6Paw$Ha2C1!5rO+7H&n5`9=-w;r#rBU61{w;*?&$<NaQMY3O(^k2JllnF<hQ?QJ`ier$`j<CZ(<=)@D0XLt#<WCHGsY9J7BD1#jXHw%~^J*LCrk!-F;jfCl!ejoHVZ}r>sJWv`x!APv$~)IM)-t^O8ho4UZSZ|G1pN|pbi4SLMR-v~BF<JC!m-as`hU~b^7@ClTzkj2`EN+)pT=jshV_cw9>u(I)W-Zwi|FqYmI|H>-SsP22RAf1Lhpe|LGIUaJ^%g~5J={rcVCZ=jZw{2Sggzj;tp3%M%aEcpVG$Rnew!%>ERrrV)2|r7uy#3TX?ea^2mi2Rhnh237el}@6<S@h+wf0Pz#@xz5gGp%0E_`tkN>Q`h=!+2b1G9Q+P3$irz`Xk-&U<4ugX06<R)RZ`KOCkVv;Un?TZ`c=OkFoLM<cLu3g#Ws5tEzP#KvX*?3=UnZ%P#uTY2qtmKfk<HLndOVu}ird+NK}H;gs(k>JA`vuT-n7SY$`tkbffQT4wQ?9*%wy7%hYEAASsjH&ty*c(Gift20|#|C%b=3#>HQ<l+33!zkLK2b;ROOSTb^PiE*F*~s(}>A=f_VVPDk0Q!FGXVlz^3|#vAXMY!xOFoNl7bAZk$6*PdQa)wFbR$A_13&WeoiI^{=663osXJh4#u;NC2-A%8kA^tuv3!0W*lEmkx}c@SGt9i2zTm#3pc$|e%*$)&{~@H7DT!YFc3yT%fl{VM&^!7uk$02Rg?E?P3}KWBtgno(0Mb`0VH-v}aXOO<ERyR{V=@ri|Sopg~O`;%{`65N@rJ1zk(oqCvtsGhj}2Ox9DRseO&@@-iW)hCbwyA=>bp?C6|U>`T`WYr6>-Pv;xQF7wHIlSotq%{I#<Cw7aNxVc2pun)tW5IL8fK{wEkixJ7#RYLFQW5v!hyVQ^K50pi<|!{BVGUXf13_cCTfo`Ele10^DA3}2f>ZDX0)l1VP$6SFdq@Z5hT|cq1MM0VxukCu4?sZQxhIvjX!!-uG2Z~&XjHiX;`?3U`Dd13E6pwDK$4ZW{5km|rnt}ngoXAKR76W>Z`AAu87051f4!jFqU#*10Y9EtuAV`w5zNy>So!r4Gu;D^+c2QoQ87mn#J3`#VaQQwkJNKPQ})!DS+GAV66yA2y=}}vqFJj@W>X#S>Okk46b1)+3w_QQ-#sIWZ-pQzcNTN2SBH9C_NMt4-YjsBqJT+~(%$jN=Jx#J6cAtZ!g4v>wx0WT4Fc^%o4XiEknv=a76~es9r(~ZrPb(BwRhx`Fm&%BBYm#d6;?6`;1^pW{rOoCaa9D<^{o_+k|Z$NhDyW(!7zmUxw34=BZA_M`fTI#A=~m{YDx{Us5c2+uGu*$4l6tHXs+VQ0a26l97tD<7PR>u7=h%jNG0SRS%X5}*FGti+C8ZW8S@%ib45~ljJ*ENdcE_|V@`zMcJ4YRB)e(}M1;~7e*!kba}pH?Bjj51a!Y6X(9M07tMc+ZN-*jK8`?wgWz9z|Q`t}RKbQ{=P+3qw20!Tn=Pr6BwYFjzG1sRY{qLuX8GXm$)1kn2PdQI+?4-J`D!|GotvU*Q(O@}akJKY_E$S|yk>f$2XP_EGhpc-f=kQ{KJy8a-7=6s25*&5HzasVex8?%PhIursfuO6nz#j5>>soRtaHr>x=aO9stx98ssD-RqId1M*zxS@7xi%R`C_ZHM^E~VJt)0C#MF|stfPvG&vO)T?zrDDnQK$D4))!RuWe`dI{)TrIyy)|)S_qRMEEC#|u;;YNz*|QF>*smyp`)Fh_^6X9tOxD&SY-ZIP&J^{f$J7J6q!yF&Ra^OBY%jCrlrGhn4(RrC$57~x@Oeud`)iYy+=fs=n%Os*9B^*)PxL!#|<i-`@1--C$iGd1SXc~7^9&C;x?j6UI52gkMI#~4O1?9zn}vpgf}&QHF#>x?&lON#Ny18xE-MMOUr-$QEa8gINRa9X1z`Na0};gB@JHTw%ll*?d%DVaV`h=8S)bNSjaZUKLfS_mrdc~I2)0+JmOIe8u?H|77}w-j)CGOcLpt<+YCd*r6d`KdPWnZY@j(y9yFoJtc}+j32-Xl#7%QZMD{di>Dfi0q4{*84=%iI8QyAaJ5H`-sYm*&_RbHHg@}rxf#{&_+kveLb<)x`Dq?dj0bj?k;5cySCYx2MPN8Tl_sYU6rjw`ukp;wRv`9$`bK#`)XaUAT6!J9d0FfG)=>-&YP9usg^j7;Qce<N=2F^!BQ^;zg1OQP6Th64zqWSjQdQ!QlSR;O*K=<p?J4-jGz*dkFq%4#dX+O(<q*)k|w#QrxKM@#I>kJzdJ3(Dc(dq^icj(ULB(&YK^kU1MbJt69y^}bZSzi`Rz6!NU3R-S-q|aKyEC^1=jic1SSppAoO$|{MISS{IHR*0S2m!`)P+Y%to)Q^W?{^^3nq*^`1tE~45eOvc!>7*3Voh>59~&%&cE3|2j=9G)A&Ury;e4i{)gW)ZHYxI}2=x1?X$!n-)OUyihk<GZy-IZN0VG63(hPvoP3n5)1<*8&W{dv}));eb&<#)almjvVQ@HB17~b~gI2t>>PJXs{9%Z~BfO?r!R_5SUhMl=2DgJmlX(#$t5R7^ukNHB%B7?;-Msf#Ani9H!f~17->&ZzuZAL@ZC&XKB9LDXU&_3!CxVL_EDQn2!)?2`@d;Ly5AeQG4+KjSn-@AUZMJe`}&xD3Sv{)z-6ZOW@UsrIaEK5Er<F_4Uw4(!&c!9l0Bf~cl#cz-V0NiF8`X(J?Rg3V;E(fNvhHZv|=zG--BLJR(>7}c+)IusLP@YRc^6ew{U`7;lr@jHSumoVne}(Yb%)~M(DX~e_rE@;I{YsZ>X|9XH2>9EassWreHV889dvumSEi}X=gL``%Bd8_QLd87Ct4r}k1HN)`XHgIIQxP;wNr9b{lU9yx7S*p*o(?o7<%Co))kv15wC7evg~h0L@)T7@LYLjb`~qC``@I$}^nI{fvVu=pIMqarSk_0OkI%zB6nvGJQ|L>qu3!EBAodlR<QWGvtzP7^Y4ea%>H&OZ%<_^Sgo8~@hrkI<T|O|Ko1~*@1Wgq-L|96X3Fb-Q9rAA{Ovn~R#pDI4-Sd7TE}jMD!$sMIF+MdKa^pj%+R?P&VVs)k<dqtt!zC%HF>xz9w{LE}NRpg<PyZ5n0E>P<<SGm5*koxQ7}6`t=R?6$Bo;wp$%W9HuN&*78KYGF%gck3YN!JTMZMg1CiTHW_vsQSbw;$hpHIdPr<&R9B_Gx+%G3>iO=%e5e0x=;{RM1iH?Ebt6^eh5K>tTfdgMzS()8=|1HB3wUf7d1;K;P;-V7-(Mrq}SsL;i&K%-5A)8FJ2+JX@TssqYmZ07KkQG?&MMOM!|K1$S3y{e95@@d~CKzCIyvPP)3e|(Ois}NiXJKp--8qlATaj=>>XO@sCDjw$Y8Lx@71Q}iMEceZ7g1^d0Bu5U1tOv;<F3ilwGHpI@?+61AQ9EWr&IhI~iFKfCT}r!5N=^=D0)&b5sZpt`R5d?|MzwXN9nSo_o(9aWPKMk;a#1bnL_w*IYhD=U8EPuh&A3bQMlf|iLIXjxU(gHUc!b#nlgcCvVG0x{uJfoGcI%Dn1VW7hxr1tTp#m3F9Ht>^vBHTpL@8Mq!r8_syDDND#pasxjVxAaC-3#S<~AF<wWsj%!XG5|E&h3k(Og%D?Mh8f`uT*RM9U-qtfn&~kdm}m-nL?FWTErxV~E*&4-;%w!O7!*qa((`Vg$=U7oXT-JhsUYdV!X%2}F%?gd0M#XzFrC7ZKAK;h&V>hD@S{F}fVFtwrLW;B&V)##KHS@$7alrRseK!yk0L66PjN))HWl|6jF@ZD^pYoQ^$2a?yG^B=Dw<lg4DY-DPh9Xq5^F(~WWhz7fvL!1w4i#FTFE!wToue{!7@;ST#s%Hj*c;GVPheqgKP`Q$GfV8=ODXmmn?lrGg910~v;aN^Ge&)xF{u@7uCQ?S3@G?Iy82lDFuBe-dwiq)mzfj|_=#`C2^fFRKH!543=T6@U$Rv5o-8fbA)PB%uYl_v{Erq((0uEOam#mc;HJ&v=;5bG)lkVa0u$!CUjEcWQpFutG}w)qN*YcWB=&dz#RHOf?h{K`Y@_)}*)ZrX-$jV@qk0`rUo7t<&tk&?~<GiWfFfOJWUsOLNJ`eoxNkt3)V1#`I!D3h$>9h?gahj+xG$47G3m@P$(4ls$qGP@U4A~W>x;V%Z}wM4~xz8@5p!JZ)-3z=6ave=vn#^UshJS^r~ssxMg(3-yDXjcv&%@@MSwwsuAtH(cfHY>|RO5SQ5;`iEY2D@=F;PPK&86r0LEkJ_kenk93At2)Yqu~y%8g#ynP^0p&?0~)Cn<{geE6?};dFhf(7SC1l6AwTsb+Uoucl+&mfZo&aGjX&v^M;^8E8Z`9o$_*I#m|IXem2Qe&e+sTt|rg5<!)U=&3e4Rki9(G=v>fi)Fu#sh|#pCL3=MX_snZhK2Cl?2+LRgfD32DBdn6@4M0MKPmc$-D-(4J+<Ylx+l>NPDy3hDxd-R^DfY$?zn&TK5rFPoSuVlcyTFV<srh(|SP#8jpa<(Prx4M2PV5|4*i?JWGJL$4F~gV;)NRBzqDBcO85Ji92SVrhST`$RfS3G~#+V->X%UeP?#|~r#B`+F<pf(eNrBU2KJb5lfc&fwDz9GOeF+z|0rCP>3H*$Qf+}n0F)2t}q~)9*8}j-_dAfXnQ#b70;eE<_7EVp9!^;mghZL_66UblRW}sU0+$vKPb=T`ExRmn1swldfRz(w0lV{p4-NuGsALb<bWJ2gwEX{z{>d!}?tl##x&&{QG<OU|>&OYDEm_m7wmCT^b96d#5!|$r6R0;%3(;+!&sVNc;)X0aOacza}1~i)rvt82!F;G6$FA&Neba>BQgKruyIZ6_S1i;*_uVm{inc7(j$YI!e+Y<Y^PlcJxM|6tSzl~9Yp+spzML`uryhKq%4OnqMtUV!>kr}CWWUVfdRb4U<I}vJwHu_rt*}#ZVB^|F9K-wfZqHTrvw_fwsm)(NpllXA>tG&1P=~OFAl(NBgCgWtSnOuAY`k$uao4;rNk2A_X{A;2wsGcLH?97}o&>NZ1T3C!5R}L(ni8mvQ;i$=gy)~KmP{Ku#JbA7sQYzA5dJ9rf!SdWq?*I`aQ|(J0q%bfr>AQE>JXt3iPBE69d@U1HYH23UNHGk^-C$j0Hvzq&+*t3mr%wGLT|L5W#CF?Uiut%cpJC{$2KnEzzN6tS?RtDY)N6&-fgDJzZNAtdB^7btI%tdk5zlPyKrHmSt(UW{j9mk%Om`hHl{w5hB{hLaONpQZsMC=Am-h&=j>3u8nwtUsINIXUM*c&r`6={<s?{L{eou5om>pzt>cjPb9$j*@jmmhr&>^I>NJXS4q_N#ZWT97Nd!}-s$_f+;0~L4H?awQ-$D?ZGc6_U5ty%S_a!lb+C{Rn>=dVh$Lvqir29~F?;@`%LS|n`Zi@F!pY^XX&2z;vw%D1$Pup&{Udzm*mJ)nGt(~Y2O`--&dqno4?ZQ9A;fjJdngV027|IQ+Qtt#R}mK{JI(}m|%A0@@dl|Q}QamoVTknr~!)cf92M^$u!<)*_#I`Gf|Kc=W_I|>+93M%OtsPF!62;{;iQ%S1sw%g(3_Vpk``h>ui!FD5_Dn?`>t|813+G6{nEvp{>u{W54i{d${G!t1a$8oO`PFm^g+OC@36dVX?=+7}+)1hx8h?c+`zLgQl#`eWGEFe1m6BP8sLl+f~icm5?qD-1O#p0-olUyhv)0n#obUa<XcNaiQ!%`K8IeEf9?cR9jj6X$N+ZgJ@<P9_bR6!e2vp8&WIi(P1BXmYpd(=1<ABfvGf2{!%x@nKwNnH?$$XFQ!kVKSfRJQ3KT#WdRV;D`eRq(Sx8ws8*+{72mr;mSsu^VRMO3Q=U!xo}z-WUx-%;{r6%9)f(HBU?oQuG?`0vquSbi8<dSr&jzK6CQ6O?T#$j`7u}E4CWG_yW9^xzRV@e=!h0)&(DbLu?q=*;!r_rdkLiv!H{)FLF~CQi2S${b}dZQUP`qGvlj}v*ON8ct@~}@-p?V3O9nLO4H!ZAvdt(bi*`tq>MQA4;<R_c$Uy^0uP<|-%mX<^jZ;AAjIP+R!E56@DUxeXnXP{fB00UR47d12%_b36qy(a&+JB+%@sU7DqwzHO<^rsQJ*7jGJ;MMq{tpiHNib*LYBn7E@;C*E4ecO)Ui=wN(>^>FIQK8Zp7dMx$E($VyLlMwG}6|;+{w8kP|VA6c1<ECMj+%I=?w8;fK+HC55tzdaUR}aziafr7&UL*x<u-wKgI@-cU=e)P+&6j8X%s!9=aO6XMy=gW<L~pQt!OoJ@boY{GNZ=Xya$N+}oylLG9G@dZxhyhEi!;765PqRcnHe5$Y^Ht{s#568+A`;&E6I18Z0t|5eYauubKfXa*y;k<2zg!kx(vLONsKpr}bU2#lXnG6ii4wg)WFOIBiI!PW1;)|HBN6|$_CMp!5%~PaswaZIfP^Jd*su#q#lm+Cga6(?iZ8Q_6_EoF$*B6@)lsYWi*i|YTz6!RMu2yc?ajpz#AsAJ8sl?SY3?wGV`Zk)Qx*dpMSX7TWkb*<ET3m#mQD<S0X=~h{#m{?!!Dq!3maul(C##+^Op%a~3XGssd2JV`e<<k#Hc3&afj*H*?b6hk=a-DCOf5&<ABIB5b#9i>4Y4d!22&e4tpAeOhed4ye(zp^K|e5sz+^*e#*nwVNEc0UzbZAE!N!MI!Ui~wL9I4mNsY6!;7blV>G7YJsuSBdgeWM*Rav;(mCe4YwLSturFDWZ?k<N6LmYcRD=1@0n_HA~)6La)or{$;BxFeYyT;|}Mr2A{rAFDwB|IHd7gpC6Yv?b6lqGhr?lj~}!oFjpV`24v#HJRkiEIE`jIadADCx0zvESzt++1inT9HOmBP$XZ+r=}p)Ef!3uHs^Cs8Jzj_vI3)l2BzzV!Ycfi9|S6APlJ`6~af`gIz)+!;|P?qMhi8@VZ#hhRL0GQlr)yw1c=<1Rc=?=Z+#Lwhk{7)eY4T>4E<@L}4|4V4)^3G_nBber`^=3ZDRr=+!sH%8F1qrJ_+)VAHab6D;u7B*e)$pvK|8YJ-eT7kKmONejwKAq#SIk1~)rSl5fMh#~X|IwYy1Xg-F#MXXs0aFvRPUZKac^hy~fTCEW_S5aP(6wV~H6LKM&Mn)m6-Y+XLJU(v-*B*VhOM)6dm+BL?hbvr8qbZBXNVJ%i4OteAaXb(@+YTHZIOaKus<5Tu0BKrF6l8@4nKe?l#d{Yz=pX^0Ib{WpUr+6W>fFl*w1xg&=CHIUH_neLQND~0)>wm7u7J`T(m3Vb9^}7Ojl<xw7aGS1U=dZEz^PA22x=Xg!bP_Fhoq-H%EeTV<w|)FPr;J<LrqKli``+DGTq_;AozwGAhWGE#p?XYsWh<#$o%&o6llPDy4?x(52npd?z%u7AkLYmRRkRu1<US*6v7LTzZgvbVk<sw8W8ZFCmM<@@(a4DTS+npz^1FWyy{@PC{uo$z7#)g3`vvduqNA)*JY4+)M%qqf^^i<5HK*bMbWuuBgsS!M2VyxB3la%Vale_*ROk4CxkAw3lt^4@XW-|fcH5tX2^&Kt10|u?xXDfx{8<8GX-j-VCBWCHb~q+j-OJHC@#}s;rN}2#s*Z#zO+=ihxNZ$mfIHrq8h?GJ-hT^b;JFCyGGud`422okjW63e1Z!@Hl12;I=0pQD1i@4ukHsVM=hNGpFnF6dPSE>J6xeEOVC~n_?GPdtv2K>3l=57dTOYUppPCP2|yTSk60J<%e_j~r6GA2kPmnmec|Y1b;LaZ&<xp@2b|I7k*|adKOtxa5OdZuRxs>#-%I(Mpf9N6uu=i;7(1J`ET+DM4$8lhVgiIv5cv9U(mH;yVvuaM5MZz%AhF1ZJW<rgj{c1}1s8ZT-!eOSPWjTeU)(E=(ra|s{lF^0&mgo{IT{xo%t86bFSgM+mgXg<1ovNqb3L4MSA|d(<CASQB40ugZR>y)zh{|b$RKHgmPp8QP*o2b_{~u|ORbCMLukwfR*QmKu-ud=1(+L*1K^<(XuMeUt=~3o{6iG_G2_B?NL(zKYM_!CLd%Y&87<>`qoff#A|U>NJe+hkfD{i-Mkb}ziemMSkVDLzTs`GfxM10<q!F#*iniF5xRGIn4eUiKJRV_5BDqPIkttUygazaXg<tzkvS-H;(=cR#hk@k6bIHSzAREQHakGVC9HcFC*+}vFsp4&;EP`cLQ0>uQ$Z0TVgmso=syjr{+A~3#!1c6@u&@bR+?D2qqouH&G&Qo61IgRD=$Qaw^#c}9nvH&Pp{hc={{?8gsdJ@!J|^k-Vlu%R27(pZu;`Vh_?T?vQPuyUSt2wtZ%$9-*N_ewFlX_&-cGq*tgUzSI6L+mhySYEY=ZS>$OB<k%&O<s5(;W5ozm~jwU%{<`=eqp<b-G6$!(fqXg-~T2a$G9rSV&{I~d5tm#Cc2tzPu+7}%jXQ^q;$Y4SltZOWObl3*3D+jTBOKc&NE=jCfyuRRRRXxq#AE@c^(r^4x;Num-o5Vh<oUUC&O)1juvkFi#A;_5*;P^$3LuiDo3Gu}Ba$mR4VkNI;XD|j<IWa#EY+2*-#gZ`cUH{UCqTD0LA_&2L6IwdU*UIvN6S#`bJLF$(8WxNLvxU&wBzesw_7>tS?pO7A_aC+Z?(-gDuGGSjebqpaK-d$N<3;SX-c+W&zPF)=#<@=^F>({KXny|QHoJH79j+9I7YFC^XL@J4vql8xZtF4J$0gIW0p2}xysAqK00|SJ*$f2UL=JWNthm`Tg^E&?^NTlUKq-*y8r&ymw0?agYl!>wHXSOouaOgK}BueylIvqpx+%3JZEvtq%fB@jAFw*K^q+YNc64vXtkHO;9Iu3);7R5y$MeoQR+vN13^e<tm(h#Bh7FVZS(=I#&h<)b_jLlk@2%XVATg)WJew41exm9i`bY~CEN2oKk^TJ1kq$W`$L7{?2yDSg%e&3-B(ad(lhtx#VAlV2jjQJ9<pdwC``jmtf=U-ZcC58$fQ<NFPWLoG5euXfX?Qd+zI!5o<*)>J|Ja<t5qqEzT>(>XM-^eVKj=8NzC16YL$vTb%&(7Ha7GY8q8$gc|v_$Xh0WhO_0xd7S{LnqpDvlS81-y{zA^xL5p!9R+wi5TjBb)=N<|TIEUsN$sYcw4>l`wSND?n);%`jFhgr!fzw92g<1e8oYcv|cR!AU2`h&LC!HJy#ej_XGbIK~|WdQg>ZtV_w<pl8}EWo&cvn0hy#Sfw*zr7Qtk;=@ZV^Jd5$cH9835JJwg$U}M8uY(d;ydS{$hHcg}u0zZ=2ND3J>ugP0gClL;Zt*;$wTVGPgH}g(^b4HhW|qjGY@f9S&H-Rn#Bv%W?|UjF{>r}!nG%(CGI=;gG=C=w*-kl63GU!w`pzD0nZ84lrZCm?-u*qRUi*)fsFbs7t4jO&YpF|69-Y4jeKB6cWF#GLs>UCZ-TS>{+v&CVs0HVSfK!8&Ov$gNN%)F0Vo)c0u6l`&LJB4il|!h`hq2bZ>E8lL6(Xpeu*Q4Q#t~AD+8N`vB(~v3wq6q0IE{I=+X4Uz?G(2n>|f4?!;Cme)K2!UV}pJn`FYM^mccwy%WwlN;U0HuCH3ApPptKz_CEk&@y9q#bQN&hCNhSt^H0W0x#>$B%4`>9IUd<V^{hLfTR=g}2K2lZfC!RwA9v^KRBdlNsO^z8cJD8cWG64@K{Bejqlkc$kXzox^9f@+vs>CBeOP(8EPVULAqMjkKHFN*4i<4xGhI>3Ru6jqd)W#lmT!=4q!6vs2L$!3uh3)33gipryDuD66g2Bk^V@T0V4}rVjvfo6VfyvDLMEdOdU|Zv>8U54$*XZ*Vyp8qr)pTZ4Q&t-i?7><8$N{UH>}UgrAg!b0{s5#Jq5i_UB<;Dc?C$uA_9xUSMTQP2rBqdkc9G9Uw~yp`yrQra&m&l%91HuY`U<T(#z@de8*=ElqX^U^8%lWWoTqPXBJG(c{)Y3(dk*ZC%~wE(%_?o1N<d|ta6}k`tN`RBTNkE=^QyygHIU26kiV`?-<eL)V;#p!lm9Piy;Y;@I(-p4@8Uuhp4u?4H5i}4|s_GBYq9;Q*s(GDi+nh&5yY%o@<pU+)ZWK4)WIR+Y=Fy;?hIfDj~&G#G-L$x;BRQ1|7^QgsUbZz$!Qqw-u#t|G$oNrlcE%oyX&VOl8ouKK@ZqL8bCNc6>d!<Q@A4VIx<hmlJ9WPync0CBJbyBe*6)aKkVm3Ptx!$YV^n6n<HBP)Y^Ldd4nhcGh4BRj_2XT*<`6X9FFgc`k1Z<s$r)?n3MZB7F_I3xcf^*FrrI-rC~J$ssvOhkpFz9&?9a)9;Ng`Nj;VK%Bq^LI-gX2~yy1kxzqMJpqvSfEyL>GCYRc<Lza!y9Y4wD9wz0DS^RHpTeBu0VaDCkbgN~)PT@HH5hgF8pTkITvky+E*q=`K;+}c1<!rG_VQM6NLN|B5cvFsX?(WquhP!L^64RdqGXyfK4FMPh^7i*&3<_s1yS<Kqn)8yy$~)@uQd7pFQtCdDDLud)dG!My70og^p40TMJ{>>Xj!lI6>{#FlWt>=?q3PP3gp&6)Gk;R@FZt;xQLuECexuDl0})Z#7I%j=nguY+yJai@kcSCr`CBKEEqbq{BHOFp+j)QGizxR%(q1<n^67GLbNmDOf1Bjt&?@Uu_Q8ec8Dw7Ea*!o)ruiqVOy?yoG>-yf`8Mz>HQFh&*7aE?pYqK8gdOOzlUJEW08VgiFOlB22L<4fucisF50eAaH<q+0R#ksfKXBnUpmbS8SsBUN6Xa?01A{M+ISdqxzNK;dzf^O&jZ_!_`WJ2Qr{isY-%*foQr?|qt`t2UGX6)qM=57BTEZ<(%Pw_X}IS@3#FK}{DL3v^}dafcQlL!W%^Q7w|;T3@*_kAP}dc`<gYR<0x>A3Q7=#@_zHp_dzp!%(-N-{@HQF0jZ5(ZOtC|>jcswn{j|1x1;<TAyt?DC`(OX^YFA}*CQV#qnFVRMIL!IvaLLK}X&uXu1W`@71IuZ6EpH!N=}Uu+q+q|fIB|HE84fZvmVNT0e+Z!FGm}^(LG~b&xoNdSHOSb;{49T&w)wO*YV%3@Gi!SxD|yEJvLhdi+kP?<e3*U-w780IWcDLjNk$Y*uY1fVf-a(g5Z>F%`RZx6oVQD+v`r7Lm+J4hwc)SDdE66HVbXQ^bD~JEF8UdNypii6^bIE<Z&>}zC_>kpyB4U--er#VU@?K(<fD!THh{*ODvuW}u|@}Ls6%G0gX%A8(Q_>n?@6TFV-nA}tAz#L#7@8OC^6zcWPyyPHxyF(;l6_A#jFbJaTrb8DxQ5s51Wc0C-nfgu5u6WBuhcc^zffK{>l$k#ITyhE(2?~n0kGqzGfHvo|X3^$2L`w9vtyvQysi11R$m>=ek=@?3De2#9R<)pAL;nvzbsD5vDeZF1TtY%_C6MkEVcL4obT#-91Td>v&NiJfO9==`t;dFFpvh<j|u>D4EE|a7Rg*Sj%x39fZg`ubRQKP&9XEkxCi?w)bOa)h_HI4!Xet@VXKl2@ryppX%IqDI^$*ZtNffR!%XUW2;(tqPu_NJRcZxT(0{V^!cUvCR1oVNFUo1DhybotAFKhxo()_iua45)r%+c#4LY{Zht}gnNj&(v2~2D2fP`{vl2lzLMyzYYqt)f#^(%dOsNBnV<4A7IEcWHYV9(-1O0}nf+B;J2u7YtKn^m9e!#)$P+MCL5iwEU&hg2Fqr24VH#oM^73szBygUiGJRT-vot+l^Ltvo$0z!ez4jq?qKEnZOE%T`7;b=uOF%(dwn32ZP=<h!V#lx@NNT$hr?Qr#b!`k}E*41t;9gVp}xR7%f)0K4O34ZFG)+NZYPi-9;%y}wv&P&2H+81=_iW&8esUx3sc40$#MJPU~(%1QwV>niIA)b@f0&lQX6fkGi=1nc!S6$7%Xm(b*F%m&grpG<awhpz=WCT15R*VA%YZM6^&0H#yYA;%J(mhU7U&jt%vZe@|_*G4b%Jd}Xv+Fu0ycHWVNK1%OZglVwskJnCKG*4(Wt`vZyWx!`r1Ur?)6s=0Khi#-ZbvZkVUjxF67@i6tX2ynB)#*X2t$se;6D_Tf(hkce6cIDI2d3F(bv^;v=I~SxrL+l_!)Gu0b>}o=@)VScB3ge6nzu7AUcGYeM|CEU?FkLn}XG|Ys6?2T+8X2r{E&8OabM|LZ;}8sb)IxTd#aBk%6V0R8)}xUBoCErkLCW5ivu;gQkk`e<QiR@mvpmFt+N+{Y-jwS5`4_1Rb_y1q+H;fG7c@^sguunT!px;pVrYBY071sz8KlnfEX+S*;a-mGtSCEYmr`Tg3AJ3{>eF71J}hAAUN>s%_7g%DJt3Rad{<hIcc`=C7T&rWY81W6Fpnp$V5&ZTUQ!qF+gh`e7_ip|1zZZeKm5KB<dKBsNahtBxtMV}^dl8pE@E4+K9ESc1CpyEJ)5q^(Gi3?QcHXe|NDaf@e9Fm1f<9n$Z;0Ee#9Vk>DMCfU<MjEt1a%EbkO{k*muX_S8x%nm%ZSVs{Fkf>6f;|?2=CQ1RLqin>CWR(M9s!#xYoyt!$%F$j~8)WO53~)Q1Z!c`wOiZ&trjoRSu(3jvKG!!cR=${mX-rFfmKFMpQyN9$BSIPFRT)3z7Y{`wy-@%@yNk>)*YVy|F-0d~lc5UO1JIr(W!p3(NO2iK#b7!5e^?!wmhi<GMZvnao)~m6FxEa8u3MnXH)><n%}w1qb~dOu1%yRtQ^;e6oJ){eKmP7|Wzp40_R8fg3=F^JY$z(K{etIX3s7a5exle1DYY_biD;Qb2DRWAy+f$2)d6-3m{gkx1OfAQ_WuCyr8<fm3=VIb8y&6ml2d5qhdDxMGW@^&J_B33)702Y^9D`{{9i8jt*9r}ObKmFETZR(;N4xPX0rW!Sg3U|F+tbmh_RNrMk9~XXC(H2x{%)WV~W!Ra<5A(mM#pZ&aeWw+n{@7Hot8&R~n8JOci|C5&&k?wp;#i4E%jp8xr{WFVGu)obp3;>F#$sxd@41YrX}io}RZES|%}DP%uCQS_7vWz@DK}4eLndYEtx?2+TOX-;v`UufN7ao|RA51P%`MaKX=cL4k<@3c`cS1m8iBd@sx&aUR?`1ers!cKHu%k@wU4G=j2%g_EtSOTek}!kzgef^nahcSVT{Ly%2IA2mLlcw_JlPOPIStV;QK4d6lvG|H!#*(gRrqp7Re%gC{gMcj+2Nd*E{QKl1U=Xujtdq9??>vF+1#<P=fjLF0^4R2>Cw(}#MEteALH0g$jO+&jBB#bKobeI;Nxrn>)X(8nZ-zHF@#hSG<3`b9B$)5EJa!SaZ7UJRAh$_MT(<3@)ZW|`9uNE3cF-I0(^L-~EYs%h6BsJxlki;})^;eVF8icCIUHdb`k}_DCIh`Ldk2Uyq$JK6qV9K%O5_ocHmy3E~vx^__d<BrH96+tYZ3E8J<3w^sj}X9CEm!S!<>`|*6vQ;>0#&suTHo{=C%AJ^Hq*+mdO0EMhkk7@r2)&;7!ig$a^qz~={k~>v&!)|fCioWf!7V^zJNWWoJC7mk+QCpa`*(5y9!G5=-A3Zi?<*vFFfmoKnKd-0asaY5XP>ueJ0xjcy?h>(r<iZ;aRK9)87460P^xR?svjYQ<VdaUCqrP^hnO;gyaG=@>_NFZii<pKg@O+42P}k5V7L(US>r_AyjiNA}eaE+@^cd@~d7_N7Ay*rY9S4j5povp`9*n%XmBcPq^e2++v5Z<cf64iCFf(0wolrk@Ur>H_N618qXMIjlqJixmL{XL*j=k=yd~{K*t%IXV$o|y+9#mZkDNp_)pLiE78+j(y6GXiAjYT@2bm0Ev5q0`rhpb*b0d6`Q%m8jAJ;J4eGByRpR^_EQ>MCYR13}vCc*i{7c|)TI<iN2!8!XV}*Q8nZQF<#?};?hoaKTQ$vara;WQd22hr}DmQ4$9>I{~%HhZ&)}+87)Pa3`6C=j$Hv&!vAlbN^?b;jqZdMC3OI?;#86Beu79Py*kng8E`mmJ*AK7FGD=p_EI<L%8EG+rp`P4y~m|0>tO|<HAGNh>|eL@WunuD8VBg((afj@3Q9C$_iV(=<(q{!Hs#*7eI*sQt?&|(g44nf1DM$SU4jp3jPsrCM-_ys3!#Tq<-7t-<r!_t=l|7S&Z5VWOmCCAnwpLvsMO-5BrV^-Gf8{uG5Oh8(pOJ#h{g{^`r*QD}6IQ`EG45@_2)+8Y7K)-xSBb14v33KZJ-{J$%SEQj4iC@PeZCI>*pP0T2=pU{mv5{0VvJ%<NQ=e1}B~_bo)~#pzlTE*hHHKps2bk(XiNFUjHvK)wd6BWGy`SKKV&~|L#k@fBSKkO9RjP#BExtX}FGbs|0TY;qx}e+?Rp@mK^+`Nt`Zn233PMel6}Sx#RfG!Gse!UgSpM`Znl4Jd9o0^t7ZZAmZVGtiI>PZD>qnr!-YxT1<S>nfNS>xtT*AiV@Qoe46huO(7W$9U#3uHdu0m5>j#!UPbfR6BU1~TzRuB4J5A)5X(3(%%#Uah_EiaUGJ8%V~xf(L)3OaeX^_KcGkm(M$>|4$F4RWBA$g@#8qXn1l23`mja1fhLd|n2L-qkIR&HQnTg(dJvnWHNm(A?rIwt)mnvSe|Zmz-vbBBp5ANpGm<4x+gGG_*G~CKe*$9PZ>rARAx_{VQ)YKkc@ziI|e|9e~3h!Zy-guOt?ggm3)<`pA6HH(&SGQk)Nb2@@k&8<$l1#alvr&Pq)YQT2>SY(Qv+?AR$N0YoD;TDPN<yce_NU*1PhCb>M}FEnMkZna=owX59y+<4}da-U>SP*pgb;<rKd$i2O}P|4fdH?eQw43Gg}EoNoxgwor&me?tq2gPBaDb_}D!uppoVUd#)QXEqNSWRcP2;DYdVXIq{v?Cw{(b7kej(-^Qqt>wu>}j{c&69yE1OdPVh4LdU5<oXcS_u5c<irm@rU?9QH1g!sJX9j?i!dwnJr~eR3Clrr^*Vj0?=Z1mblSo#@iDoUg#<k`62vD}cDZUC_k!c2uBi8^rM1lCvqjeOHn)}Y6*~m^3^2#{(<#{|-lJd9PCYb1gT0mmWQpC?VVXSy`&lgDxK-ayl0OTBae;A_bymyULOe0#2J-oyqawq!7cSW>{9on?tJST{W3K)LqdPJnVHOo_*#j%>$YP?RCKmUIi@ROi5C8*Q2ElV4!*pJw>f@MTSeWzppX|c2e@ncN?4fY(cU^yin)hOsas5m{9k<DNlr{R(qmTGZpw&M!M{4<N1xlC~JXwTep*twBUJ&VRe`kT4M*!bSLr=tHBEHm~SLN#G!d#dS3@WG`Bx(&ld-BkM?Y4td++X3ZHyS??b~7T$Wq@&L77?gs&9ehn1`rAEUCYOT4CpHlwN3(8S@vM)M@vaEo+ZsxlCqHKCPNB!w-;P)?-d<2$Z?C?YlQfObzF?K-;6h(J1SOG{r;Vx^pMN#fY*DAG{U0rqyc~`49ya?IoFTgvFOl=fxhQj0;eM==agd$UG0&w4Uab+egdLO0d{3rCA3^8v&P>9B*z+CnWs&1NtV42tj1cP9>n2mL_k$anr=x?ml^HK1>fk9vGVPBT0T`>85<P=2pVa0l>N%Aid5TVntGHSd;x7_W;qMKZE$8*sAVBhyZ$@s7gpe84W3cE!5=CsQsbk0F*8>%&taTW%?D@cNL~)2oGnwV!>T<+T8Hbg9m<;Y!(ZD+PVUQsX?C;Zl!<+*PoRxcY4lqG9~akPGW3&d$v?Y5Vy{}fp6?RN2EN!O7D8%zcdNHQ*b8&ClDtBV@w>8vz4CxA6kkAiHa!Oo_L%&sYvXclok!uCF%__<eefJjZMWfBtI0(4WqQzVR1C+2HaUHZc<uL`kc)v(7%rc?EZHCk6L&zqR4r9(%;tL*6AvGC#1`e;wWgsNqsz;Rz@NhtoY}e^T$Ud#N)pSNB^_Z_nc2$wERryCNQFjc*yvS!s22^!5ejH;>2i<St3WD9(k|FvM(X5Z7k4J)N1ab-#Fsek_6=5}6FqXOLmAmx+F7Px-w=xB&U_3KV$F0D%Yi@g5+<h|)VEBzdX^?`>flpcFdwXvewaR>)!n?qx0Ewy$j?jqNKO@)N1GDoH)KYsATac0dn^veAdLJ4{4<3~yo(NO=z-<=Gt0`xL3A#S?}CWnKPlriAubCm3N0}kPU`ivcvZSC=hgV@Nc^%cXnYZUk&f8=Ze@h5M6k^TytxMgBs%0CO?)ZTPPpxyiA=lR<7kw|A~^EBLBWCtK0>XuTL(CA1yp$hn%gufOwf`zZ2(`KL9S+y8^czJySux-_wN34&;3qdB+K;``j}t(n%WR=275ybz&h^R^fLmn-hfunH+6S+_s*2wGN}o@6I6mLyc8E)KxqP>0(AoUE9Olind=@UCgYsR1R~YqOiVH^1j4e6QA;DqQY|Ym=SncqGbk%EE2b3`l?;oDQ&IWS$qLq=!8(PKk<xAAC+05<>0ua%5sKIuvtH@+r@!Cp*S%9I>#=@+rk_u6pz=ni<MBZ=2nff7$4AFR$2dEt>`ad8HzO>&T-bF=^QcrS&2`g#^c1Sw=DsO%d>6k(++4)n9#o6}syr&iYh{XaKPj%W&i7E9p_Z1as0P4N33G+F%4(q;Q7WtLjSi<Tp+BY6TKJi;X_c-oc1%G(VFtN6eOCGIu)0!P9FIAz0~(3OX?dwPevY-)?f*Q<S+SGo8sAE3V_G>CZ^+uv&O7}r_Qqb{X=P<~_`(&>8$aIfI5BiSZtQnP|KuxLr!PmYkldh{gQ>(M4~vnJ5huGE)$M?1uh=P4Ij5t3Ly+#y9w8#i_Oa24^P1r=r^KoHB*aW;63G$dp1z;o^l=7?3o*3rPWS5lRCcu|k_Y@KvAS}3L*ZvIhOT3VeBe&7a`7?N3+)3GZq-kdzgf}S)1_{gQ&-j6yRZ<@yHDM0cWsq&e?kyNry#l7TMD1Ef5I-m62XDW4WWg?WmP+IG6x)$iuN|O6m@6Qi{+zYl&CBf0+cryn(=(D-(*fF(1nHa_0!I_Umq%S6i9hrf0(wtwqAG7RIE4d>P}PW!_OZHkSHO-fD;@K4Gvhv6D3WSA(CZe^r`7<8as2|+0#wzXN6=^)$HcEmR%-8t*LURoK0NsSi3ygvK`jhPJxWYhty%Is#=RL;yj!;S@%12cS*%hhf-oN26K!HA=heRrF8RiQ@zH0qMr+p{<!}*`W@w`avI^ovOR^mFWt^#OVlYN?j?qWx+-rvU(POrnv~4B8q>Lj1-t%liUXJRf!^#QVM=>Cc4&2}=^5pQ4Ns_)RCh|{dZc=PF*--(XQISJG8FAa9rpo3QENB2sAAT@vQnfx&ishY0wW&SVg1gBPQRbhR0|P;1rcj=7Y7xBKwCFR!hDf4Jn%DE&>D10zU)vaRIhADTXSwUw6J(#7ipL5;7G1I4K@NE&N^Y4v`I(zl|Rq(WR;yph?tm+x@{1{T^wvT>g3GZuz;+&WR5fffgrim)lqeK?#@+rkH`yjcjN+4RjXFSk;anhjOId0y5*dW9O+329jUDeUhrUDr);fwKwQYn@JX-bbV{XGx;c_+iriO8FRfb4)7w>AqqFdMT*vic2La#jU(FY{v!hFo@A`55u>R>|%hLF_YX8eQJAT^yR2B75h@}eUIIRtk4(AP_0G0qPLNzMOMk=|*049`Lu#kQ&m?vTlrt*J%dT2C5E{0|L;BzXmRa8W1K|aR#{oe;v+7rsiBcLIMiGh6>9f`<Ni#$bP;$q4N=ydGZ({>yCN~^{Bt=8N0x_^pI=-=S}v%PSA!>f`?Dj$<zxly}!2tez;p1N9ic_YTMMU|~Br#4C$?xi;D&?wQ8psgBg5SdOyuB19dBv4|*Ubj9-l=x@?(0~8v-~k>$NRW6aZ|a6_(A5w^hwDPg#vuj<O)3E^<q`~`+N0f2L(5==s!T-wNG|29K_)J`!LbqV1{a0}5&{(}5twc~P{HijkU<L(b;D-hLEPY|F<w5f^MnmBSV030M!2BEfm?VWLJzg$9SsUV-~p3)*gI)=k^$keu2QHmTc=Myb0@@rBBd{{Y`P!iL%9{21~D#83K^cUQ~syP4r|s#>6wh>HaFQM1rA<9Opgu(grQURzqPW;dk49bN9GOvaIBMpCMNyy!2tqNkycJBMr5Og&vLk9H?7x<S?BINLPbh5^=bfvaW&&62+&nWKp7}TeQ{crI>qK;y@;~A#q4VD^p;I;9l=hkzj5P;Z>hxhX~!Aj0Lm#->FDmrAj?Bvc&PO_5|9lZ3qlbSJR_coLVKv<IaMdm3CfS>-+gP{t&uVbgb*)Wco7203)f0mnT3M0PFOJJ|7B`ZHfhIkDrFZWtYE!>VG)cEA6}@cY_(kd_sL1s&%MqeYcLwlu4yDDuB|9L(-s97#v11!mXRCW;oh%{MN84#WpVJbaX}^2l*khNbk1o1<;O~8jMd|zPajJx`n(g>NZ*J#=Zy13RnFSg)%%Zyn@;b;(K}x6SkL)Y{+(Y#neLpkO9qYT1umyv4SL~p3u(Kv_O-)cSi|~o9$wRv?NWtonmN*HR9OEbHhY9AhL!5<t0CfVs;@V#GQP*7`)Et)vMqJ>KF4cZr#|PTPv6P-Cy&eM?^{OhUK+F`B?ns#t1;hcwE3KW5&mvId0~+7GOzroU@GFiwYfyj+Tn0)&?_Hb$MUwL5&DL8?{9alF{e-1pbNvtPz>G6?@B+n>k5-$l@e~UtZ}W8vcE@6{Q8}RR9VLoJ{ety^nEZDV)VIo|B|JgYmDVgtC&6J=$|P$lyg14yI09%fmE2tEEJLnU3S5D#BqV52w5;cvFIvFF!{ZTt7Dve*$M_iUdXk=fmWa>uSh{%)9Jg-BX*G~DV2_?yHolYcTHLRm`1O3T1s8kw<#yz<sj<NTIqM<N*$<E)_a5_;8L}7Yo#tlQLXV6%dV&tR$94U=|8zKQ}@U;UCv}eX%kk`lwM@Pf_++ko~j+oCUR<Z$(ggthclL#O5DtpVAGYLWR#Ryc@V2GcjObb^vcSL$VSog5fKBTj-tLk+MS-ryYxD}K$rOF4-AX<fk_d;3LZcL52%r9So$7COpT4shma_70H;K6bcaNV&ItoXOpomkk@+lIT3RN27WOytX+-^zMSZPD0u_Gb4_LLCKRy}l?y*uy#50ylDKIHgq$puosj2`9UcZS_^Z7&GRUTTHU2^mjSew=>6QjjgP)5b6Pnx@Hi(_^p{Tca;Mm}$9J(5qLbFW4W27?iy4LFBg3`U~ZpgcJ}bL9r*e(r%l?dV(Cyyq0CO{l36MK_s5wPHY^2c%MpUwzY=x5uPZn1s+dym>Igq(~f@^@(*;^lbXL`m8vs_x@7)B$a=uZTo7iC=1K#70(%;(zl%MD1bgtgIVQLS}mzqmghzgZQ1x$uD%sPAHpQ>v3R=oU-_R<=$pk#`>Fph6p|z%Ygr(#{?gs8IWj*XJYl5|KmR}C7QE3^N$5<idJ{?Ik?OuwlvKQL;7VR;(KEDC4>lr|g@xr+6^6ydhfsbn6v|cVWk}=dB*l2im}*fj*NHVC3L9`CCMK!r{c_W?3q`f{MyK3>o+ITADQ{dRU4{GKds*|cBf(IU^0j$WgTjfplo?HS3B}s&0~VZXME<U0tQiIeC`1}xa{{58Yckg^x^9u?y5z9D(YW6h?d8fQ9j6kg<d~Wz4M30pqc8v*9FPd);dn3@jD~R>=?BE22vv$tB*bVXBvJ7cL^F~wqKq*}U|>ct7$g8}BYGY?p9~!s;}aiEJ60}GD$>b@5+8{@sF{=yAJF%F16ur)`WP#1wpnDMW?8l=?B1i4KKyzdc9l(xKV!MDr=&6s;A&C6EXyGeA{I05vSL@mIJdjGY#v+SXk0u(tX~5n%p<zcoVP^p!Djd21!vVZq9QB8Ld4S_G*<LYt&ZiLt!95eFHFX_w3`lVW@=oA57r&ZNFV6!Hn~BE3h*R*5Vu$ym)>qcWGM<uQ6m6m$}HJfxJ5?2Xxt_vYtyQ0(a#-1Y22#ow;^JprT3f)?vK(o>ECJ!;W(&87^K??A`k%80LziF73;?=eYA*(G9hM}{w<6li$t6o?<_Z)pxVjS6U#XfGM!|3Z}@+4mr5YOj+?Ow=!F-LPN2S^spPFoXKtUX08!LR-9wd2E5jI~yM$jio|z+Rgj0@?Wv3`dKn~Su5Xy;s_t9k#h<6OH6uR+XiXC;VK6UAJ8KK@Pp&|wNf9j%LmD#q}u5~Nv_5vaM?!OU9&-SOPz8nBPb7ct1ikw^7;De;elX((7YEj3AWKSxs15Gfl{zcPEV@Ymq?ULlVxM5p%E8T{$WNrJUWlTz0xW;8e%e61XDbMOxY4L0@T-^z}q-f?asT^qg>1*G#f4fMuBnhc*Ai6E#miZ*zV|&jMAtg^-NV$-x6j;e~Pyv35ut=6+&P$Gc@!B6zQ^HYEhPa3oGYXT3(bEI^0Q~_S61HV%?5Vjt!!C7ryyNQVE_9a-F@jCvsE#`1>kxXd=#_tH46f#)Sz4MaYS=8C?~*!!v-Z)Z&EIkp<;pQNf!L>QjIdRj<?4f^G4W}y;ZZ#TB_hY)pYS#~q4>;6n?CXh<}TZPWtHi)_y>aE%Og7BP=Em1D4xvHqUQuH#^dVA=I4vBCDv&ZL^Hmn$rS>yS)w$Y3VsG3yAlaq$ZKjMbOJEHD*3D1`K_B7j-KvK;PnIMt$t~^3do))><Z;VE~NNvb2@SsL*XTSU?j<U)u1y+bv9y3(NG!G9hilzF;eqK7dBLZnb}|h3K`_r!veDyO3IX*3T$4r)Kwh-I|nwOh;a;;XpNzB=-%(Unr!z?4`3+^4q2gi7m!!bOA?-&hEvwYgPCy<dhQa=R%HY#!WHYDIcOrqB?EK#GqnG<DDA_7zbjcoSrL@1gEIa()1gWk?`>xvMF6@zWZ!rK5TGRZ$im}yAImjI{VhPd;xzkVvz?`eaaCHTwY(zD-Gf=*HW}L!Fb>ToS=q#W5~+3bO|H>OdHDz!nq}p8az#@JTmAT-mFxq;GxJor9keDnm0~I+!wv$Oab%sKI6?P`x8~Hpbg73gaPuIOV}AnQOls71{u;clE8g=mn2o2~_@3fwo{t!w42(K8l36x0t1I4#L0}tPFFcbPPj_}8`}Hc1e$dQC!2u$=cczhq5$dNP^n1PEjj3#`+<!LZ8e#9gny6^<OuvYq;NlBe2RBW}nohw6<TUAukiLW1wegchf->e%IuN{L2-J$!IV*8Ybi$%b5dU#r(sFAFmyiYmA!DAxexr35<K=wWYU<(0y!CD2nnD#Q@*-bYY)m0%W>A?#X1X$Y*p?_eso<Jhhf;3)v{XRZ03=YOTXSzJF*P4S_#%GJe1sLJoo?8Jh=u8CAJ0~Kn|0RCRdM-Yj7*R<>TgV7&OLM-nRqtf&v-F&?Kde9t9m*v8xupJhZ+|MIVok|P7JoR_7$*cGZ_$d146JzH{<Q2CpqBulIK1a^9L-DgC9R<kVcAtdWQ$&J>%f{5J_bFf})Y6GgEMjx*M{?Nnw0b3$(#Z;az0wxv?C{rv5!!gg8-4HTKXSYG=*H+@=&+&XV=={*f7fuOJF#?^_Jac&|-Pw;0k1T;Ks$TFUPg;V}&E3anA*Y$z6QHJyywx<MtS31aA~%~E7*388Oz7^{(cr>oJ!IvvnQXxHS0uSbIEl;6b@z+AW|Ms+}?2h_=XmX%iof3yLeK&z0wS&`X)gW&;-z)0h{@PfCYmV)TFErua+g?>lhH4S15yvKV3*X&~}-sw6LYtgZQBMy)pa_-hTZ$|fmB#5`_1b~~jPINpeaHRwg=Wv9h+$%|u>7}^Jwyh1}yiBjyW<a}Sh8~|B08<k)ocxf)T76v}j{9}K!Z?pX1l4I4xrE{21Kc8}KJ_LP-x~Of9bzm?Y6_;Gse@;BpkS*~9>OaJ6VdBA8<D#hLcC?M*;rMWZ5z|#-@D<GmCi~(d>+=!iMKWtM719UrvtI17aK#74zk9mx0xI5ixdVQp_$3=sY3<nq*vtjMs%Fsr9`RJzDHSXZovh*7+J_PIFbvOhyK=^x%l5*GC}<UyLX9Th+634Y&-4BQ?%y@gK^NxGOYhU6#G|v08Fe@HhQk{GdES^io-Llv5%<nrZ^CN&DBa^F{Mk}y4d6iB+*kv_U1;J%-+b*mb@SZVtwq&Rws+U?IX+srgK_|=-+5MhLgd4L`^iVw|5*xM>Fu!?J`oFT5J*A^?+2kpriq62kC%?g{i06WUpiVGKWMxfDz`@mVA!XAm-4EZcZE=w*P$!tU|GSl=nhRWO6xvalroM!EE8$fet<DQz`bGh}wKQk2lry{ryW9#2;#+i^lnlgE`7FTcc$qo@7PCTM6Y(k-MYDDLV}+af*6mz_gF*cVlQ83k#pdXl9M|*Sc_y7tL-eN2`kX>#~4|HSpo43~U<4ioIk&=ECS<u7b}tKGFO%6stJyxneQBQ_w8uY29rdC(k*9Tn9;ib<z4~PU-r?^fY_*dmysQyN)Wr<iuOh5rqE<f{aQ4odXsl4m)N~6Up<iorRFz1xvBwx+Kw}O}nUf4%zRSDleaQW&=TG=#0Vu&AsA%5J_0-GNtd@1!MCwTR~iHO64*9_S}8cR~~bZZDr2B92&j;wsvT4poeXovD=VKy8UesvkJEr7CN@OF#WH>M|E*Q9py{_bZi7xW~un`6*sgQx#7lFsx4X@KA>#lJvII(#b>{@?K$RGoPq8+{G0lJlh_LTKQJPl?JWjHPQ9W<!Ms^WWS$>`i^m&ADB$EvOWC7@D_yV{%_jjX@DOZ)`$7WyG8FdE%$g#UdKM?7=17x)#FTa2h=3x7Xt>uP_x7t#gC5N#3<5m@j#H*Y=L;r3VD!KWpd@b<6HGzfwAF4|3vww<j&C3k^6`actG=_o)uZ=a)-R~J9geD^Ixf4F3e#e=g-6e<@aO3jNCro>H15w+)--3IUrG!~uMX~_b-^@||K*oJN8nmJav&|}Omr-ci7Hhqz+ou;E)G}ey1~pTcsLsjxzw6;tD5xTZfF^FJ`Gy-2H&btf5MjCZRIW{d9+#sjMy>keiKzdS;<fK(xA^JlOlRpC~BR_BC>!Dm?O9Ww~NBa1+N~?QuPHf@%I^+%q~cJWKj9Q-6W7jN`SP4wgb<2=fitj(yUUuHdXgZk?(^ebNa&1xgwxSyN!)T-f|yMx#@emfmk_us%IVj9_M<qA8+E0jL;)u1<sXXEgFM%V1t4x>Tf7~fsIEoAe33lJZe!N7_cR-W7Ts_Ir<u_N)UJr(Yqkoz|L5>MQaSsawS&5$jD}R946DrEbR`gj6M~a)rbs1`U)nXSl3P#JYz}5Mk&gK1T7lU1Nn(K^UE|N&9K0|B>$>V4MkYDS!ox`Y(ld_RyWzIP{7U9PLboIh?rYa#J7zJs(EKn!{rIBy&hW6pfwxZwCPTIb|mP^yatMr;abU`;AKmS6+*^2Y*d?JQ)9y5n*-JXEEixAq>{Co_dR)Tigkg@8Oea%twCUxkBx0(p}DY|95S}sH%~Z#syPzu9`3cNm??iC*tW}<Zsvmgk+1}cn293gg92W>`1b2>R*_po)Dgo{diLvMfiR6+;1(*-KgAVnv#Te)KlDa}y(k-w(%=7MH<8M!<Ua9$RJzz%P%a-=Hu0DI4De$P(%^@*$-+-S6p)F*LAPL~8=D`m&Ls)s_Pf^i4;;ohI2C@?Ze1uqLbm!;F(}a{SQKF6hr{N^1c<L22D1Q#{(+faznnGbVgH(V-NxF48mW;L?@xr48@3=|EDRXcBY1rWdrb$d^P{qY)<;9`&a-l=!{wF^rFghX{~dn{7+b00=8OzOqh!yZ4(f1xy@|<h$*H>>?5@ve_=_fdT8eyC&irQAoMgO4ff@F@aGbc1SjYNQ`wP39#>+_72OBIGWj!E_F~<j&fe2|qS_L*Vkw+eiA8C0COKwfi#}f~C6gPWo{PA*2PWK;YmCb99v&snSEdeSFKBwt!p8m+AR~HG^mrKYo#yQriLo8$SlHqxz7P4Y`5ZcL!BzY-!Ba5v`yf30Yu^v-{Q`qf2>qabfV-;$fT3|8==I68Ui0AgqCgU6{9_A*8!3q6os_XnI87Jk$Vo`7I8a=Y63y>)bWW;c?q{v-8qQhk$f-4IoP&aGH!2vW&D)7}kdZOYC#R(hr&6~A&d!u=>17sgetd}r$xX}Emqx)h$RbSc0v5gK<GpCRcix~TjJ$2K%JI-Kk=!r!>rHP23$q6<(1Vu#WA8Owyk9P{1zdGEIhaR8MkbPY)DsKmJf%$=R-b2+EO)d-wO(L-XY6mGPHk*lrN~%KEs7kTQ^kPq3>Uit8`V4A2Avu;Ooxb=scEbJ=hKz2XPVShGTFP5RXI)(?A?l<wGCqwX*PE!|ERNC7DXG&n%`QL*R(TEE_R~&_$QsTeje1g4`D9HT9BQNeLh`~U!oNsduKK)D9cal8rAbd()fTcHRFu3Z{iWHvrfr9BHwq*m1k>uyQsL_8q$=Fam%WvGLT+cVmEh`)|GSBfDqMNI@B#QcNoftR3&c-ll)HP27bJK21-}izkf}px(jhK0sB!^`y1koxmU}m<+jmD1eYvbK35uxiE*ck^*}L)X^%4li%k3y46$OFFQ&L!cZA-2m*i_oM?+#Wr3wkVTB(v3zOkz;&8U6E<8n*0DiIi&64>V{uWCxae(s1L->>xxN7G@x^Da0YOSQK}Y^CA{NS9^_qm40$CJR})o{QylPUaD&PAf+mV#f<C0QL6qYtGlTTn=R@H4cJAHY$MhN!jO$IV^3St2^6UUGiUUQ4sDF(^<%m?VeAMwgfKlO4ex{B%m7YF3Xyv$j_iGCUE<$=!#Bou&c`?-{SSZTZngSS6VUPFxBf7Q=0q2Zmz!x<)2i|itHybGQgo^v1wa5OVsZG}73h&P66eFJ*FR)slG!BLSi3;GjMgl8davYqJ>-s90J_^oJx&TN63<Fo)+i&&`h56kT_V-wQUJCjRT;72Ipp?x-2kfTvyry}Kx0j`xUiMsq3AsBd1Y~&3fqyUa5^{J3j}2^hNiR*E>plGFrF%Qs+R)Cd*p73?l*Ps0fwQ31S)P_XomM`1=o(T)8lzT9l?JS>^^V)XH@^81l=<<IS})BI7GW^x-9G6-4DaTrFp^)a7H%A$28<9Q2N770Sc~*f6yWJOh*XZrIq4Z(MN!5yxIQsxM=LEWju)haffAwD)pG4`v0%$st=NsfuW#8!k1d!@5CnK>Z=9DvxGFthNrln#$tkc-;%v&OC!SL6Dl>0)j>7mgV=~tq=33SkjqEVmUtAq;=ogNL(V5cs!aG%YstFvy#2M^_bhVChf-nR`F?{2KE&31TG~v0Q*Blp=^!KHha+V_HG;4}%LI0g5AplNc1)uWu%u=|G+3F@`?NtWp~Yk)eAMx7U~I7AdZ-fk!Vf|J=!g08J*@A|pWfvILdq#zRv^gybM4KjqPYyd^@FGr*~fJ{`1huPnyObNf3^ao!hS7C$?JHsU#z*vFQwKdi1#~k6kSm`3{@677@+Ka-pw&z<g^75t5g*L_{crv-`;eWPH&igkIrySw2}cppO$xaQ1S<cjh#6zO-xE#=8majIiSI&uQdvIn%)?qM7ihWf)<Ookg4OJR4$GNjQO@op5XB&Jb{_~12h4Hhu84Mx*C>ukVF~O8|p==R-Gj+T_*Sy`ep=+3P)ckj+AFFCU~|Bub@z3STCH$IEoD`;p6(8Eptb)^Mpu4I+5iu@T5wmlOk#+_{1>#AI?Wqp{UDfj_y}?)Kx=_<;~ti@kmCZbh6?zUOCp*o1~VA4vcTjm$c@%2E8;OOrH=bSV3!ZB4^cs{TkjRX=|U7X=Z?_qaTKIr;*e#EC#aAy$(Rl`T5l&=0ZeUVN>4(4cCBu)Pwt`vriq*%Y+wHxx`=C_ed(%%qjGGd8N>MG%~xmi9eWsoqkCj^+pjv%@sCuR`cZN4FXghS$Tqyp4(dPc||ehh1}NwLKLxl>I3{C<%BZW)UJn0fmaor-RTzdkg)v!(nvl?%wAD;(es0e2zRo&Wxm16UB?}+&BJ}XxK=N>=%KL1R%Z2(P0*3=9zF}I-V<Wig-?%!7;-n&m*~!NERx3^A^IhwKynJ|0zxaFB!$^w2qHOgJhq?fXBW`Ul(hD!K>SDn;y>=GSgu2TXnBC1RJ`>=TYo8H4lLK6t9(#1NQaZv@4~#xY8e=SBji~+2oy>lNPiALG4PG|Mv%(_4o-URySSw6eXs+{iUcUAT|-=irSiY1cn%i_=F%t-2qjL4d3@EF<rZQS+nf%$UOXB`yc7Yb3X2{zTl-iqqNthy<C~O<?$_?k(bnX(t({iu7ypiu!A_sApZaUioLs@1-X3I@)qchB)0yj~BUo(YG{{LUAi`4|_)Ea03=zIF{=keei%LLZD#!l9qt0vmp_l8>kR5ub#<7<Q)EW}N$U6W!Z;bT({8<ALt1FQ$Qk~%9;p)o%vZEs74dQjm0F~xPsx%G(m@NQq8eu!TO7Gt!O)!AF!AmN7e$G$+`NdJV?O=-SvEv51jq&N&KRS^XmC+Tw#w|Rh#uKYCl;O>iz01x4NfZNb?QubO<@2pPGO-W*NyO2=OZ~b(n5kj++5cwJGgCMkK&t|e7Rvo~K?ue5c#|OSN0e<mzK(mXcid?n@&r0Q2Uh`t$`=*7J1p-+q3dA)GfV}_VUAT6J%Xb4EYTX)dQG{XvcyYFl3?4z(H4r!wr#xwLW!<=O&!=BB<Th2s?%jzmQ)QB09aWkwq-X`wyYiwT9eW~p%^>GT=fJ+<~Zl=d&C22(uoFfM22lj^=`F&@7_Ym>EVvH1tksRENYw^*6UKjq!MSxm0v0j(lb*S!b4=t8z9zNZS<|`K<I;Rsa-t@K8tj5MvAb|s@#oq6unE>(n3J{E+0$mLLiESvMnS&Q^p&ZLxq9)ymwoI1RntqV{cIfwiRt6;@EXMCW?$y!i>x{UoXN9xX?GRyH`{D;s3J22E|npnZbXB&;f{TaPjH~IRFn0Q|Cg_og|GV^POzv&6kcMY*K(>0-#`lH~9l9#`#5(!My+;z-q@vYh}L_g4knMw(N`%Aufmx1Pafs>A7|rY%E;66xs<4T7GOG?~W(g7G>6jd&nuN=2dDDv&cX;OdECdTOWN1srnJ7Qo`Qe(JOL0lx5XH+AKK@faPO`uf=RfzSDW(u)HJ`hsofbh@|<-m-z?x_PQI71Mzdl?W&8JJvg5$;s{1>IQ{K%b$bvO9fG#r(h)dNQZY4Sb<^tDFyttdJ(dw|XB%-`=<>vh?9NGA8=JxX6dDOvLFN%i<s`gp)gv9C#8srKehwUhuY0s}3fD^>V`LWW7lo`HnVm>-$|@PMjEY9m0qkI~7{V1EsVJ~GgvRXxc5Fmm2?kBWp+L|(^N_{SDO*8;_PfAs7nWBh?K*Pl{$U|Q7|{?Sg}@I0-{$Vo2>5v&)X=1eQLHfChW@4!OfFIh`G}E@GC1b%0E`nmwwUKkGzb^4OT@$T9^2D-LUISLDKZcB86}cudL+TlYEON8^=Ml|<P|-vIJe-=+JV|=nC^O5VR?E`T9cMS!N+`T1}>fvGFFV>zS|6wjgv9`gAcw-DPrijQ|xF&#d4BK-GPXa_<Zmn@J|6bb8d&ECWOszTtuQ6f4W~y@(BP0t>RN90o=)XKWyvxTR`X8Vu4!!p{~4nvAFuOr4SBs@wbAaae(76qa;<4v{<XEdHS&$#-56*CX9l&$IdX+=$cFm==5;`dc~s#ZFz^1&>q~l{Yd708E7Hbn03^Xuu<5ToI~gr0yu--H2hagq^Q7&k}*mtV1G6C%~$QjyKKNN<@NtvvX*Cv$<k(H+iL&BQcsn0;+^$j79_2#tr*_Jqg_$m0T>i*mS4lg+zj45M;F^TX-vlhoP%mr?!qzW+2_{aobX@^p%oQyg{O@gN*Ym^U0BT8rgc0DPa`Dv*tdKQORn*8b#qa}5qm=!&j1s_Zo4<a&36EV!p89YXY-i_yi8*Yv4GzR@3clA=BV#nC7M;>1HhmW)FbA9>#gHz2Zp?J4t@v%OSK?664`iqPWu&aN1;<NZ^$=;3$72nDxtV2IO0`vR&Nd#{%!oix%=SA+Ei1iTtfhLwN{+j?!qxU5h-{>b_Z3JPfBj91$+lm(2RY15YKUT7`w=e#S1-oC6rZ9pPJQzD3#BWjqGuC>V3f*$<vlR#t!f}_m9q)4?b@7)ako~0NYkGSAK6U5bTqEfGuGJocjnejLGss`_x`BPewgOG{qV$6k`!VK5@8(SvwK2fcdGTgDcWN@pRvc9$#vVIDVWrQGb;s2E4Dx;tG^_Y_M7awy0Ufvy8!GG!=vXm*`ye43?_~o*e>?zX36ATxV^Xf>7jYLg=&p2Z&K1(^Dr?_PxWC;BAF|hgJ=G5WX>5E)71iY<Or#tGEQktr>x39ou-rDk>J{R?1f;0mK)ojjiqLN)O4(d3$5`s{v<9Mt8&gt5k$F$22M)v~iu8lKClzaJYLas;DRx1PuSFg<5`zDU1M6^?A%X#^bE?U_W}>d<H_o<<~7Ty@A$SqxJeJCc}vL)sG~pGPsE!Wc*LK$_zN-IKhY7*I<ONmZ_RHfg-jr&D;(EAs&DEPB0bQu^>Nj9=qEK!5b@i&@W<JG--jn1xOgkZXPAOJY=VPZNtEr*Px{2Z;pDX57~?%3mB(&oHKR(e0+`B#3LS3K>2V0bMQ(sNnYNKSi;6^!4<{e=4vT$IeFP~FovP@&Uffn^>Gbb1PS&vWEwOCdr6+>up5e<-IyXCPRn3wAb9e1N-R%8jL!<8O??~9%PK^^-9Xto(x0xDE`37;s(Emb-fRjKCtqWx=74C2w{nQ`&U7e2tFD;`!fQ3UDv#-U{6DCg2T6OY;rYYhaBxE%5*>4(4X|~XBmfu2Z@_t}B~UE~9)+Q#qaxEI+#HNu4QQy=xapg%fbIOdv-2LEY6?pgcAgMM4o3F3di=bkGW)=Txl%vuy*}?q2*7t0f`o+%g4srb?W2|giZ!-=CMPrrX7@Ur?38NJt@3cWyz5A1_Y21&0f6Qb4pVSLo;@9@nt-ZO%uXiyK2{45q?LDX-fAhQi4^OQ4ofdAr)`vFEm~X^CKKefU>ybbMynRrE;5c&7xWIO2^|yJ4DdYFvX*}cLjRx5?*rs4`?dKLvRGqQ@uOTMu`Ez>ZH-c4)P`0wl0ST6kY>*_UtuM2!`@V8OEVW{qWo6Z7B2{F__*WPnLoYXM5>oTw`TlWKKN7KGb^kudr;S=W-B;zXEuREDE8c8%Fm_J)_9#YlgVbE%VaxhIgWv5LLu-gD#t3CFD0jo^sZ+AakAd48!B~u4?Y%>G2Zu~b5t?@mufOo)>(GeH(E`MgLR5Rjf1rgfBA{gN5NoE(avpNdG?J>KAMeu=O|v?@@`MxD?|I}EU*g#X5WNi14yk?I3_V9c#H3)g$tn3nVQpjs}*45$F|!G`o_8r*b~?b*V8s`2!1Orw>Q;|M5H>A4#WvmF(;0eho`m$D998pz&%mN$ZWwBW~BwO3+&8?@E@6_tz-8#Gv9S=@22$8upobM8@REU;pPzRKG(CLTu%<;xyX^55y*w{NVQ3S6zZAxK<m$tH>&|wv@N>H8X8Fh%Co12p+tekY;Y+XBTF7k_YTxH`+vtbm5!#|NshaT6;nV;4I1*w0S_&8U-z7i3E`_|280ltfX<$FU2O?&z$|9h{*KVwF?vU5Yow`8duX$X*Q3qyMyNTON@P0Et{!b=r?bNa=6~5cs<_WEBj8yQ8c~zkwoQymMgzW3M5}JrYG@5es}8Wybl+1&jPm|2L|s+bI8Ky^UZc-`-Q0RhHWU|dC?f&yjc|4d_rp{KR4WU6N4auviE~Hf-TNDlRB#*SLFritJoG+AKymqgfWQFfLqKE>>j`02xygPdT-N1_zSEX9vQLCebyiJ#tI!cTQ(%IO`qluAS&QC>cR(U`Fxr#)_HYi_dfl0Q3cMi+*X}PhMn$9Qkt#l?H@s#C!zNS^@lqmVsWV*wGZ|qF1?Tk#Yz&m=w;QwPODMR2=wRSsFb#LZrYV2v0+Kh5Wf1a;eZ?xwvX`~gqo;t3AEY)8F82Z8zOC0+Dh3>5E{lZZR8xhXWICBC_5wtdhTE(!q!X!!QKBb<<Z`d6<ua>>>vfp0ORd9#lw5Z)cq_Hu>3$8Gha95SmH&c~OH3Jlx=aMeL73P<o75^A^NE6G>Ry&>?3_3{fn;%3>6@smWcty6&>NxZrx#}O<uH=FBmL4dps79e?qXQScg0T{6hka}jX-4aF1cPyZ#~UcHmLcT{{MVKI+fU-Hhw!Z4#9bTPjW<(DKR{|K6Km#5ES^f?mzl)jthx-<2YnE)q&|ScklFKf2*k-*u%w~$3)Z+_NI7<9Hk2lma)63>rPL8gR?;Kla*Q?l^3ELiYCrws65u}^zDrS0|$<tKiPmlB;k4OPSYcf$n^99zdr<ke~ZExcQP%@;8SZ0DQ({8+JQrS$;pF6=D6=K!Lt!}ETtyWQr<hWmDYD$6jwL~=P<)}2y418GXrp=*i}Vx;rk4MLatXkm{I2H^4j}Ur=}qA*|O>!udq(*l~FT=o#lDAUSxoXW0|&lq*-UyBy;WOiG{X~2>6phiyP%8g%RA3L}tp(*TRAx5+<NqY{N=3U`P}rXsfO0UlDoJ=JVcUDXYV`?1a6(;L|vvN!w{)X2n#RITOLu6~_~hqMuQxZ6-{THTF`*rTjCcOnFD%IBm2Q-FNjeB6XDx1cp?dt{^Lpr4uKEj~LR%1Pfb?C@mRDYKrwiQ(<T%2{tl{c16?!7lSrYkq_E*^AVpXTq{+3ie;cS69WA0`<ylybG=UTw-7=Jm*jKN5xa^Po~-q9o9>>&$lo%bsq`~P4ca#Sf!x{+)F`vqjkFg6ll~g$(Tc%p`!GHp<gUAc2Q-y9ZDsB@P&^Yj_4cnuW29jP7j1lOMuS01eOfD?_`kCC@l^4$<A+rz7Bj1-IsSDVevRT&#9fdQT!S+F7c>SnM!b#jcfawZNg7_{xMqQMwR(WxFlp$r5E3cPc;xghJG4R*KrAqTAZTkinI}yw{Ep1yZ>KI^*(e<ZLzo;Ti4>k#%7WYSq1V{eVekbjnnAJ9o0KDXF-(Rpl!;TJ>%oLt>fRqC7G?GWz%AbAt^tENQELFP`^|M1jKEQvYgLL!6Duk<PLxK$%?0NLbX%aj_0yv1F8tcEXtMWtcf?2ARh8qbVEfnZ=(OYgQoW@CnzxBGnAq#t-DxHZIiu!$w_}0t7nuOVf}F`8YrgZV<bwIINkHyceP!lZ>wDa^Buea@@>>{|jLP+qJwU!1)el=P2tBC*7TwycJ*SqIX^BcP6ARV-9i#_4Mt;5<RFdX#X;o=e>Jz8H$Xgl4Vv~m;7sPGvA?y4Sk{yy-V{Oz1PA(chIKqEje7zSsZ&pSw!DIkkxXFgY1}5{paf}ESjk)W!o<;iLTQeso$@s<D_+!2l^BVy5I`;7RXM|S-DRv-VMY};^-6l#7E^JM1wLJGJh%9Sv1b5As9ZnIVR{qHyV4dQUD1p_q(`!O+HJF7A0`nX0D~#rSX8M>Tj`-Nz?4w8-beaw$lGGt^KUX`T9V0z*JR_pyHye~X42^hLp=sRzTOFMm5mzfE)jzxMRok$*Ajx4e4Yq9x94=Ql;I}=*s#LB12!e(cQj~GEXExs@d)lr{ZHNnB{#Syibul;R4L&!5eBRgDyrZN9HSg1X>q&NBK$feKkbSxcorS|MBqX#F2;H#utR(GEM2euRGZA`s15GZorZ=B~A^h#PZI^Da1L>+Oc-8&pl))FuqFX%lE=~Z3MZxm%$#f!&DnKl^WxSMRW&Z$-Gn4gq8ZruEEOjS>z*us&w3t)Ct6{snK~>a&X=&xnxLW=@X!R3XKTLh4YWX<;Tv014F-dT{LZh6)q_S69^AUUtiS-rfEB#SS%_o`y7*<VR67f2)*GuGxVh{+!J{iTg3F-KX{yDRqU-)KDMUf|);ve~;v#~3|fTfs7IU^ppHU8l$+sn1HU!U^9nJ-`4#BES#rE0|^Y}@j#;BfUayv@6kEW^F|mPW&bL9yTnSh&6mu1b6->6y9Q+m%|p<$q$1Mp6m0!6KC~QLi-eQrG?y>2(_)X!A5^;+O^Xvsm`J5C@I`VmT*5O*21IS&AJ#F#XAWXwhmRlJdI?UfcJj@R6U)$FcOyrMh9P{pW`Ct+z}Q&#*XbeU8xaz&B1CVJE8K>qyWH%7E`?L-f*eJyj&rywA4$w?79LSJ-rum0^>xto)!TEs0~C5F<?>w6N35_pRu->YH3X(0Ia>BGY}7eu_E;Q#J8N0ri9J9%WBzk9}WTmioEDFi6J>F)t;)AFz(?s^kt>?si4Mv<oKzA)!|dVss630ka_*#+k2h5g*A2{&PfEtHw=hLUX{(9%LJh=|t_Go4|#2tC=V07$S!CZ}F-yRZ4YJ;+dwMM*>x5(pHX*G#VnlO~mQ`%Ao*iO5f`aMpG@+VhoW)N+j&-@cO*?q{(B#EJ;8suk^V{fLPh7W{I>Uv9dW{VIE3xk^k61eC%mR!bR#y6HOpVoICZ}^PTUUQ;DGA3i%+QnreBCp9`K(MqZo4*}Pg=-nN!gUOsw>yKNf4p%H@%w?D6SNCh-PIp^ddC`%lUljOr1UpO?KG69Y+Y(7jysnn}N*tmz`km@i01RMVs3Q(BROY_CW^ZOzbVrfXCWE0toZ=X^?Bx=J+cCj)3#dGp|U9<z^a#3~+y0|-1td8KevNhW$d>=id6a$U2!IP2Ic81i+`Ai$(p@XVd$udN`?k$a9PE2%3#XE<09wotb2yf>!ZR%;uH99Tgj81CdKWViDXe2?#{QjXIlX-=tr6w$>FhpDou|A^*Q6}_r=~CcLuN~b(mZ$zq3L<|yo5nh1V`rMfr}NzgqLrOxYQ;Pf-p_&XyXRe9;~y#Mv$C|yv+<CInhU}HXP2=Sjhr4VBWT0kItTl8Sm1wM^luQ=rc<7Z0f`q8$hog{Nj+WUBtoZe$@opI&C*x}1<t0sXz`VGLvt1WWMs*)ZC?fGO<lx+(!)L^qX2VOrfhe*h0df0rG(NZ4c;gBs|TPZk{)!C5X{HO3piw?3fXgz3Z_-T-#dZ_UZpD{2mU(tOCO}|z>8><#j7ITR)ve`8(9VtLX@}vagXEL^nFl{td-_QJy+R+-8gn@l_vYTjTx*Yi(*%XbphGDcb|R#mw~2vsg+T68pRI2P7F0wcfd1>D*)<eEM1mo8tof%2<sjSng?-R^XJdX0Dr_#JG3AWn;mQGlYc||Viu8ilZf)HdQnC}=6!FgYALIsxAz6<fd6)-k=vj7n`^muGe@ja7MZA10U*nW6ga$HzXLX0+N&>s&JgP;HN6p0%e(347jO{#4Y-(ZY*yyV42Gd#Dl^bpIg&Gs*9kc=Cb<ILDEobe7omN(Ks?<LL93?p%5=o?>C`&4jC`_FDiAYf*#rw0i$+Crl!K5n=a5YP0@g7_afBAo**HxJeS!fPPfDhrYF4F4$}u1bYd)vJK|+_e!Y!JL@Q~huZn%X(4w&#f0@;^sV$c+!J&GQ<tNrb^Eptn2>n1aiDG<o7rCPCwt_!UPGYKJ5gn;i^PJbV%E!)bh=ok2iIms39j+9_OlRxr-3ePZXv!o~HPen{K6^CKS%3ZGCkDLgmyJe00NCE5Xgc4*0{o_nuX>MHEB8*D&UuA{&<`e>NnLd2j<Mp!4Qj&&%!(aXkU;_dnkU}y&7#O8WJR!K67_a-VG1FS^bgv}9_hHW6<TGlY?z{{7EXFd6hZYeUHgtVEzEN|n{2`?qedV9_N4oNaWdB^&Xn#nX8BC_C8^7R*W&2F;I*NDDXuF*gCzJ%Bl1bUlvFHFSxjv*;iO)*AA<z#1A6u#<F+Ox=?mNAUXN!1AD^!HF>l`rgA%q_(_-ECGlR?l_%7{Isi2maP;e*;?{5vtw9B~#0`30Ots@yKs-S2}OgnG6NiGGow2tKI<+xIu^6&NjT+AcHvYfC!b|GOGW^Q-^DI5>Qc8Zhxh81|91U~?F%2S5{B+=;qmycpi8^W!3^;!_m6=hq<tH-^J<R7UhcA+-Gx>ig{T3s8a<BH?>Sj2&BPftxv_cm^%$*=TE8Ir+_4TxiXk)Yufp{`vAl(Ji({kp*aqM{aIDL0UbRC}<y%pbEAu71T7bHJ}K88{rZvF)7=~K33`Wbj&Lh%V(|sP?OYe+M&dGrxEK7+S$a%Gkl5t8Q2%YuaDC;)*geira=zyJsbW-AyJwcMzfC;xcR?25)=O+59mne11cxe)T6<ZCbaS*jZVhX7CR`cHpa@eKhC#8N^^c8SLBARcMqC@wPPK436cWmn$d!Vz(!wNg}*FJLo8j>oW#4-o3xh-_Zi&NSrzzs#pO8S5_ZUHyR2khhN53(q73U$sVAB@gP$Y4F1MXXayp}Q?tu!#Z%@gPD)8%w6$$5$0Ik!EM*ZJe*7a%~QSwog8B28IU^)x%ObtQQXt0|Pk`@i?<q_<Zrbu8qKB&grAWh$KHg7dXcw{@Af@DFiBrDWlMg7M-Bb5FASov7@Jc;Ey5WUXs+oZtnfX}Y&KaKFaV8-1|uz#C5I*A#=%x$`$r0!>i1^}#lBl%`-&OpUP3XC|ut**>S*h)>H>SV<7V|qEn6K2Ma0^9nUvAG{rd1t<9u~VSJV}f;o?e8x)J|W<Ld)cjoamqAs?hWY|Rx=6~035!?75r;G-zEWEk8Hd(`{HE1D(R)@uxwn%f$(_t>8k`kFdS5a>dK>{fv8rDV%qae;)6Rvg<!{mBCRnT$a*tc@LIzH4)Z?QN_p2@eRD#!fl2cesCqmODW*IGW5o3Mt6#Tu_^WfmlT&-|8i&jp6#Y9o&?fY1%eoCpg!~XO8F55eAW%S*z5VQmm2hc9Y<2<b))MkxX`_pfdz}QOmK~@R+B<%<@)en}DL@7Ko<nBTSx;x7yc9|0tx^9~vK{|etk@c#Zfqz4@G5H>Gy6zmF*(xkljIav7l9{f&<@SugvD!jy*kU%s0Msr<*k<ZJu-$E{uwv+@MW?@3a}`#{akT1;cJv+OgOW;0MYduud~vaydwl*1UE<(&@mZ@C>+e5Bj_mA6agYRcl@X2v4^3H@?fis2t*Z_&<yiLLIqiFjygbnT5d~^V@jaXv4E=;tfJ;s1~&1|wmh+_Kra#_9CN3GdapP}TVzLoVM*sND;`||sFiRcotjw#`8yg}4tdLO_RRq5n;&*?oDYJb0LDyK#X^U7uaUm>wCLZP9n@LLAT-;-A}^QZE_89$wkz`KoI$yR@JppP_Gekl@~83_u`Cl@O%bIQC*M(NVTSBKAlv0a`5zD_o`^DOJ0R`b-g^gu8Tu9sP^~RFa0`jNy)s9|2DBJ-Z^lGeFSMQ0ag<LOWi^U*?m|2YSqHt-3`wRerO23d*xwM?{4N2Vy)mbAr&izMn>4t0wwvE`uOlXcM!`6<_*{glew$wQ*J2G>kZtkP{yfo(fC`BubJrt)l<836P};Zn6x$(@$*v<3W8oN<5NvIjM$#<)jKrIer^_=b%o|G&8FB0D3%=qdu7P%)RN+2c)BMUbvU<x+Md(L|j0hc4vY|A}_w5D%l7#fTTziNH6E<@OjPCJf0L@6D73^?nne_v;H1_a9-xW?W2ltTy6f)t4?KAmOL2zv$FeDLVbO5<w-L~>V;D>%3xLwMFKBJ1`)nUV0BU7&C{4K<5Hb6#?!pAyAz>M*T9nGLhODT<^9rD*QhpONa<}lVUGsC_(=mYmimDL6(6S<+1&vZ7+9MKGy<GUXxs!Q`K#a%m!M}GTjMkx(gl^4Lmvn~!K%Sv6GFYTc%!@e|=DoD5Jdh&|@s|J@s&_VdNZiU?Mo!9x|ri{F?_m7DTmb2=-kV@BUkotBpY8HmUUionv3hBjeWj#;(#JO1$Ior)Udg58nsV$p|y%Nvx;$9=+SUhU+=91-XVluK;cO%K-GJ~dljxKbv%L>r55rjTfZG)BXGo;OgBGwNtK-6T61!nc0BK(k~HfYfaePpN#Qt2SUAhkG;`$9#(!9fu$J(PFra_As<8Byufyf!gJ+d|l*;?KidHjDOlB{LGp6VkT?$%TCp?sS@z(XbH~N3+>ko%>X)bZvQ1mSD@jhD82sd8SS{)#^)2e)@T$(#~dW{n>JR8Q{T6O0v*El#W*+=T8jULH7AV5wjZC%I}n^Fh_g6c=elS-B!e;z#<9la*}w$Ew=cxcB7B+q4|=0jW&6wci?^EKj!zIocLRR<&I8_RQ41*&7W{RE3KTRGg6cGnFK*^q9vhtJb4&(#juQ`<DpX_InWlwFD5oV_kg(b!(pA6d@=k3mbV2y-}!Q^Z0(+AGN^IHT2@@D{|x!({5xc3P>$F%om1@#(o0^@eT$V}OC~SvKk=pXTruNe6TS*(G(HZShF#6dockQSXvzQ9!Pa5L&TfcvB`&s0;PquYVxYK+DyDMoEyI|=MH+<?$hX<{@Cy2$+FkN{lhLZlP)+i-Pg;o)4&&GALS!Yk6~Y$LC~s4RaNS#e_Xrpn=xErZb*4RRae8%!|FGhknLq0xQw8Yr<CoiIzA!E6=L;XG>O}7AJ>>dAc>;*=eRvA|@pmvKt}&6ej6>lU8G4g9#BG+_3|chOeGM+yoJ}Hs(I=1=v4fC|zKl5+T5@QGe0z^0fVQNV4jSAxVyx$^TYKHJD<^kJjWfecSb1ex*>{wx08iFS6rPNLn(X=1=ArLt`MAgo<E5FZcowHiPhanpc9y7AWH-1Fz{&c$ATSt&d7<U7K-M`SCyo5o5@z=Q8ET)nv0VH68@%cJY0<BAANnhm09*hg^_Bd1@<c&Uv_PWp<^8W>e(kwzaD+i=u$%){!9)I#Dk)<Bn?9DQkIBi{OjVX*LmmqgvDp)ze4CJr5j;B5<~)HPMJfY3S86Vti&TDoN#C!8b*-*m+DmY1$Mb7GZsw5!<bV322ZO+HGM6<fPF)4bMcsYZJ4HCBt_VZ3w_=r@07Wa&m-_3I-g9O*XThw}W^v#A41A=3K3N?*ip9YUkyy?kt(O$UXa5`XQzr1>j2Jk@cVy2;)h(vzzrM0CeW6Z7QJ+7tV*tVfs)mMHlj-rWmIj^oI*M4Q56`qzopXF`BpB0)rbp^GtZKn5&%9i$!g{3_)urV!w|EHy_q<TW{vXs`DCx3WCnOHDf+JRB`uVO7$N170h=l&(AhPMu?2|0?a@FU%rx!Oj5QPULv4-gt`r~NTG(!16pap9&&;%N05oKyHAk$|gW!a|Z%Z2E9#v;P5%(&4knDSuP6<{Tm>cEuxntEo3KSD}W>#%l_qy?j*PU&KF=plBhj6qE7HF~luAbq0M)<3b7L`{g2Ciy)>by;io+y42S1f^GR&u^Vq&X{8TNe8omT+&&ai!t#L$0Ir=Ve1*fGZ{Scb81(WvDC9fp9yD;d@%)P*xbH9=^9iC?32X^psa}J<c}@ur7EnL4y6^@pkWkt6X1xIc@{$si78@WF}0(MB=SNr?Qa_K<mve8H@!UWz>sBA&5hS)J>}0-$2#yELvTjcyY5x}#Jp!MdP?tnt9?(?*)9R2B-4~JGp^p!Qou4j`D#p#NPJCL3flq>e`<n-6VYC$upz3Lg%<!@{9H@=fmYDu(X!)%Cofi~c`M#p%)AGLpv0+Ef9&d0%)2}a`weWZ`;GdZa**vh<vld<^&M(*+i-XC7^4Ddy{C#nr--d6NI)pQ@F`XF(mUfyh3ouWBqlhC%^*R3sogO2y5Yl1E0L=7dKgnz4;^`#U>QQ~p?K#eU}}I2hV_=C>rx<ewFGKSuK#O6$+^WynSvdZX-&pcgy*@uis$%^iOjV-PO#ZS)GmQ#j;0yv9B)CZX^cpn+@^#QDZgBoFzsiYi6=GYs`v9`l5Xz0R>3DWBQxzlX?%V+?0#IXN>iYX6{mnnE-DHHPb|$#C%c~m9%{w^dF}+W7&a)#Vk%w3`l3;h#*UMmfFP{&<Qpd$o$(xnpotZVJ6o>`p5R2=PMMnNm@q4JP0^;o$};9kG}56J%DJavmD|#C>Z7^?U<FWt7%8w64YMv~igt@P6QKVmH^_zPmX`VYA1;c}AeeGY#F&t6jkSX`8B|j&YF_vjKi?SX9HXOfw8t1_YztDlrZH7qv?>WL(R;HbVl~=^;+KsKJj>Y*I-TCfvodVfy+&_4&BmY`E9agbqSMxt^-{6Q@*)+&IZ(>Et{a)^?6-u|;!XR}jp|THI6$nh=W>y<z&gH45#AG{M_ZdV0ht)$=wc2sIzt4e{fN7If{)+`a30nr0G}9vGrE)1T@94-Hg@);y*(;c-$;~`+;I=Na`*-V%PNZMMHG?zo^ap>F`R=gc2I2)nX4kE(^Rix3mLSB(})DQOunUo9{u*swEs`Vf{2$1`=~=rWS((-Y_XQ|y6ZGAVrOXDpK7nQN}>DE$yUfmeOc6DB)r}QnN2YlzQu;9$Y_wo??2Bu6d{e*S$`fgz`QO`q;&p46=aEYQ!u}cg`{D#PdovVPEML~>w#qCKA@U@9p<rj(Ah8o2&2*qdSB9%1~;^C8+^xn%ii}$pnkhpX&p)LP;@cZ8guP!5^-w2c<-=ijhyct^Iplg4gonJ%Jg26nXX^Elg-U<pOP2c`4}HN?x^D%p98&h9kP~5#XgKL*kMwq8aW`n$u8R+=*T!$Xiyhc*v&XM&`dqaen_E*GPifE4R79AIzXg%+<iiOPFa)R4E^M6=;&A?2uivhr{FC=_e7Isjvn?^>otuaP49><A|M^;c*Cblyat89u(0UdLlKx{L#M?Xe9r^RM#I%t=420`+E={Y8(c)-N2ar$7yYR6dRj@TjO1Obe(h|XeNkHcUScvL=gptZaxmid8e*|Fd&fnoFyhh)a$+~CoW=pBK7KrNBdQix6u#XSYWaP+bqP@ewi-}GKW+#}-L{NCn>oAa|M97+-?b))o%*E{g4|?IB%5@}y%KbF_(o6H#o_4l3Z!5qa3$<dhDsn9X^$b03H2+h{FPtuX9ybbcMfGmqKHUlFQuW7KLO~T7-K*jZg=BMyPyU6%jvymaPllS3>kcNg-W-VQn*!kpS~DXzJ@Ny7_dPT44?uwGTX61<YV^S%fBl1B4K@g#TX(Oq%L_!3Bsrp)d%DrNiyMjjmaollXgKhU|JQLJUin(8k@2AD+}Dy<QVW3;@(w)GC6eAX!(BZeEts&k-Qm4F*|upUXyBNQ@+zk2hRCD=%xeeiW7yEawgt@uKy$aq+D~p+xTApTj2I$TDx1?8Qm)NPLS;(!4>~Ju9A`^+u4*`S=e*c=g`p&kngnT9plksa8D1vPWMg}`2Z?eYvJaGHFosyf;(`g5A*T0(!DeSfxlznZN?cYtF-yuXEtTvV;EM8(cr1(MD(5A;qAzf-RIn*PRhHt&EFP2lgCtnI_+VWtV|0aA4z5UAk%Dy1S}f*R!f1e-Pi?jK6Wk3<SrM75S6HsS-$)6`^RZ=%}`JIrMc+Qz%+Lp$|Q5FQ-iqH*7yQAL^7|}?Vqjs?O{Zjzo%Ph%wA^~qANn%3g|H$7y+wEEW}gK9QFwDa#A>sw2!Ka&-2VGVYcjYq@Z11tJvxm6^arc?;YB^ZC$Hp1V%(fdGI}T1xHKKtug2l=*ZO8AFIaQY>dw@ajD+?sJTuVN*aj=FW2g_xe{ThNkZ#!abn-}M(DiSj1xboo#~Y-o0j0Adez)->9M7OLaP5J*{Ww1)f1Ib0ip4?QI(z%LbrAIwe<yv`BgCuE}ZYJw?E-hcr);44`EhP2ntJ36$0+jeX_wE0xyn!E0K5h1y2ZZ-53S|UPNF4XmUs+5(^m2j{%$gF$uHOe{^VyO4E^`5*yog#@SHeV@8>)x-2SY&UZ3dO7-NNRH~4$!EOp|lil$Ddy7@zN;F`EH(esuK3758Lf#K&)Bw-fjLwW~GkW&Vo|TwJcRp1*92|p{?r1gEqnmmXdLx4iFsW_}BDaA=Zhb=XgdPWOrRa{wr1N?#s1Ahn5H2D^HcLGJ*bzBX@XPqM@P3(=U*8?sMmj+zWY}Ib;k%IyEGWP)nkz@~Ws(g2Q2v)fY=de+4p4Mp4@so3S_y!{x~Jo2Mf08*_J_I^1A2(tw&+@)8iXlS+*{orQ~NOFG%6!vk}u@A(=>X&J|vHe-LU$JT%glrS|L#`&@B@0w6>Uok;ya*wv4BWCR4YeLPf#IK^%-Zp7y93CV{Rqs%9OdJP^a~UMBq6S#JkCz87#F`n#n1`>6woSUyb*v(gEYSJkX{xs**c3&K%Tne%81l6e&$!?+Zft^-;Hlf|z`P$V`<vqI?@LH-;bn+5l9D(XkTWZNl1it(?NaTZ>t>|BHZ$IW3{KpzHguAbK36)<$8tWl@g(>Swia4rWhe@(pq>_yW>okFA!C)zNz#`>mi(_jtz*$m~u%7$)#aR$+Ay$D&^<egXlh%v|v2WVzccSuDnW#`8&{)D^$(UAA1>Qi>%EQ(5`o#t-;NXOO2DFLwp8KbL=_QMk>vqiN)_0AO|;Zb3ko)Gff_-W89H)kAE6%P6|XSvtT)zc9D#mjLJ@9k;V3vaL)=V6W+tA388-!`KVPMrUQmR5pm5Y<qG)}(ly9Q+Y3m7{B@)*mYThjqC!28_M<QH}(OX<rRrjJO%c{`g|FF|tTtb0$kA6{mw|7Xrdq<ai)BUPi4ADr*f=P=kUXtoR!lG!Ai?5rP%I%ZTE99SQN>JiZ8qN|yV1>KxMyMXV=A=gmM8*w8kt@of_TpXJ>&q;UOBlduu?dlWCwpb^w33zQ%>OIW37?~JGwIN#y6O-@~hi~3|dtoI|vte02h@Pt4E3{&*CfqJY`0%eo?wf_Hn{;uBf1}YMC3_&l?nX^nKi3DF_CBvuB_B`mQq#y9wLq!_{a0wc0o-|xuSf?Q;h2ltE*CxVd-)_V!s8_95vxsEgcLngULwO2c5q%}y``)wJf)x71kZkf5DBTBoUVRa31ZywzLAT_;3s^mZ4R}OI&jF_H%dGrqttMsZsa2h>A4%V;ggaNu9ncA|K!^E1c_0fm+JSB@SX1Ans3M}NLzffZ6o6fG299HnoS>LoNCl)QL<@AdFT<{DT9M<SL?tar>lXpIq!bLral1kqgjd=M-T1WY*?f0Nl?i$o!lQ`bD7q8=!A*VK)1l3+=a2Yvtd%T|=ub^$2=bO}<@bL`(mXNLbvgLy1Z5%gCw7ha7QxUpKTJwVf$j>zu~zOi0*3+&o3xH-^EQDwE=3<6kaHfDtqi8O;I<K^hvTt`HmPoW^EFMqu4w};?TqWyQ`4mSLWc)>fl#;otm9M|f}}*MUVg*UUY|KVRm|JbbN{@Vx5XN-Mn<>N*2!?BK@nqW7&=yd=hlQWabr1x?E(1u{=<sKNf{;)CAqpTaQ5S+q18~ez{PehtanmbV^9x@F(1wm)({nA9Z=8Yf(Bj?yH3(CeQ2ZBbm>JY2265w0QTO}aNHQ!7@}J)S^T3Ivl!fvf)2P0`sJVV=mmb-OC`E!=bXELx&~^6vPrl_DAiLl9piqe>2)*LfLvVclr3o-yHCe`%c^@$+BB5w@jjnxn!8W%E8#&Nn?@)2UZ*!mb+Z~O7%h<OERKv6{}0vSnvVe{P`$_B>6!wahw=wKY>!Hj%hNpa2mRZTzqS2tyU1TPR8z_#)zOeYFM;^RQj4-Zfs-TOnC|%p`9r1Za?a{5>jRewOiXeRf_<6z|8x9Zui=LzfANR(4{*(zpPu6{{AyWdNRLgw*ypj#^sOPb2HgwU%j1U(FjtQ#GogK@LGGv!Cj^4K6_tjKVlENirn@~7<taN}mANc<d=`MdPlH_E^x$c*X&q>Aaj$1zqH3^(yB>|u<7?8`GbjDvrrw^mSLs9PCo5;Jiw@%)fO8>b^k2ILw1M$|Rmnv~>;vOzi!L28&-@KCz^LtjQ%ubE{4Gk%x&feW5!D+pdn#(~ghS7m0+?xo?uu`S8AYf%^Mmn^(O6eU?*Bpw34K7i`te2N%#`1_Oni^si3|?(EO68MAbQ0QbP|DAM1*;B@?phU0HNbS<r>j;bc>6{shpdUPAG3djlugM0w+d~aDZM*umFMk=!{0dUg$?P^Gv$LCiRID*8HPbiKjwJO?Ex7%4e~{iT*JH0Jf`y{7UY}lW0S{&}L1F8wS#pXs<`Dl8YN;=t(k@(dDb8!g>?Dw01K|UBws;mL0~PX=X?)$2>ibjLexT2`i2(wqyC76dnR2Q!fmfvgj41&a~hkz_`Hb8%b?f@4_P{<T<b?l(6*AtW?wgg^FneQKvGR;7mZ_Y63hu7I4ae?u7#Ifes;aG4!|AdTbAEu_Ob7ye0q{{RRyDZ^sC6>}rHYVR$pcjqj2Og|IgkWYIjgvM5Nt^Hr;Ys5Q=F@fT#Oh$j-8V2DBi$<gY@GIZC9e8f?^1Q8^ngoY->aU*xjN!c-^!DrzNd%h56@{3%RBI%M7J+dAU#0vu*g11G)vhxtJc)v%IckZVTHI@{eax4K8nR^)6`odN<QKUTiCsk?Q)lY>U_2HXnF#el&6<H>mGIH^?>G0;wG9ddN!XTNnIRr{I3A=Cb6=4{<q=#h(POP*VHq4@-aS66~JIC0^C<(IfBy3v3zy)3Xuu+&YLHIE2At3RwA{Q9A$b&=_s8w%P2TIAJ0n_pl1xz4m{yR-SBl*j4rrkuH{^D^~q#IQv>rfTL6}=GkuMac>Z`hZK<I`82mb6}_<B79U8#4sx`sH!QD1trN8L`5x^C@qOm)`8;UWWkZw7UlQfTxzDRYN(b_~knl-DvbExA`1ZjKEAV`<2jNXn<(@=<ecD73(O{FxLkI%q1;_Ei`6+LXPrm5a~$#Q`Z*E<@-C6VN!Ev@WNK2d!FDTd`1$_<F_7JUoW&=7p!YZQv6tUh;WOtX415Rvo*r^4B#*Yd1!^B4Pg)tdkW2{8!&adQ2egWcK&**so#FX{sl>8Jt2($?I~W4$n2jB(tKGAbcPo|AekAz`;`y|TnP;cE(zFW3n_<Grplipvx@7Lg=^8r1cd=+LK>PM;@?8%nOR-A1VQ<@806kl6UuTJ`;S2?f!M<V=Awl<*GcWmbQ2=z6D)*}zvvood$!OJoGwVSFj0w5LwesADG%3=Ymlxwv#B`4e00fwzlWQ9R2D`|`$DscpryW&Pb6CML9|7+oK!reI%E!dOBs|E-x=bjl^M$1MMcL~QdB=?O);OG7zoarO}HW#k<{)7uxQ~8AgRo&v51V6bP4UU15s<(4KB^Bd%0Vw#MK~%)0q&CLkG_#_strD<j{$@@Pjs0SP~P_o!w^w9D{*|Z?^{@^qAm&nz)+Fs5TQ$cMF2I>oOXs()4c_ScuKQK#?hbo+X^2^XgvT;cwoRiut_~sIp<Ar-e&L1*3@`5OEpV*ruj0BB$e9?|A2~r>-Be7PyHWm9&?j!E?b5uJ<N_oOHi$X)A=E8Fis6P_8qnM-VR4JA^iWdhv@Rlasyh09_V^qsqHLkOL1&d?yD+gzZJMXx}$%{x2FVddPB*HJYO#8S3Bf973xHVNLT?^OdX=&N~G3+@-adE#8M3$2^2A7C7CaJU4!@M(6yI;*~yv)Kr=*Q^^25#ts3=A8;9Cfp_Hw__A{>Wl;?yb*{tJ?h2P2^fru>fr^#UT#F0hG47oTEZ_<xPvE!OIQVyyQh5!|Kn>y}HzF@O8b)o=UQ}~d0|wWAacR1rGjwotqP5^dawIJRdu0T=N$RS(SkLBPgfo`eOOE)&?#1S_L6pgW7lH@EcjNQ*<h(a@t{+4#q39|9TVfJVfZjW%HXH3Rh(WI^WpfC*QX^9gr$*F=$|QDRy(3TetlUd|`e)6yfKc=kpT=c?8oxw;0;j)JTObk@@81SAFHIi9NAvDXBx})Da7(`^yLHv>A4%~n{L42mE6b`1h_M=4&t!<v1t8<35iSnL{PXFbVuCvjd0UI2GI=c*M=53L8dR*wOrF~FALJCHtNW;i?k8zT32SVFa8eM9M~dc4Vu#U9(t#V+&|Q>XNrzo`QyFMY?J0P()x-bdwsluTr7o3lNIFb8dNew5+<8cLmjUr4zxdh@*0R@JsZ*3$v;N}aP*g-!y;0&YqzA{J9>-%o%bd5Nw^%Oc8IKRGH>IWq*njCGY9Z1EHnp?DDbl9|9qWVNL;$m8D%a+MA+DK4RxAZIX5~i}*F)%vDG*kVp@T*cXEj2e^F_R_-mPe1_8p+-nN&8~^pp5gSc$Gp{KT8Xo?`T&yQkzLQm5_P*%PUZUGX#%>IdLFNMF=(R{d_?V|WwButDJ=i34C>5fC5#p`0837h^HHp)uEjnBBX$JqTWyhHSMqj_dVCr}9QnRJ^u`o|e%r90Q7;B9p}#Qf!%Y5E>&X^BrRM#FFeEk4vlS+0i`Qj*SXKWp)Otzn1?yr45nwnCDZtI11H~EMjAS)m;Fx^7ET08JnBu^oX!&9FcsT>6Pd;H6!$#_UAst-e5J{=Ob_<%Cv8ES>l<X&jQ67>U?a<3tUF?+NVOtsuv9S;+41s!pP@!O|{?<%mzJ6W%ji4x{Oyck^2qXEF<HzD1G&8iqTv_+7y)8-Hf}VZ38JL752aFo&ka(D)%b%QGmzx=P6&efmOf;fFm+O=v`2{7eUuSS(J@I*(}V7uh6gn$=aGynGmT+l`$hvLNCMzWg=SxMG=*Y>SdI2{`h|k#OCFsp))qh6iUpUavW3<T_sJ#U_Of9R^V${*K&%H)^EnWAm=UTeJW8f6p{HyIZGG*eI&Ygq0#$n`3_p)#cGPbER^krU<t#ZxCJTy{4G2zb|wr1QRpqEfC&xgh<fWSBfQP8q0JvCHD*X_6%aaIv`4~AbfM&NbsiZ=`q2A&T-iECcZxWqotDbmWfadg$5nSxbtQ;eX*MuF;F>|*8#G>+a*#W^CmK{TWDZ&#(r#WF-gNJk!M^70(i%W&%SWaIu&ML#N8`h@>?nLr3lVF$4V)1<898qDnC>^&AFJRY2ft0zH2D=Dz{2{ty~%r-E9mlx_3HSs*K)N+#@9OvbK~ArrNd<7?C)W`?^g=15i3t;BaCs-<_&884&{Xwxb(`_yaG`7&`W2&Du{Bu^nI;D5i4so_C~)4%$=*Rw6hQ{8wi4uIsxx<);gZ(V24$VM`H?K@RLE;be$6dnr>G={QjUXabU?u)~uNGVo#}|s}vi4kY$i9hY<RaLnE)0(VGO!ivb96Z*m}Zo~n;wz!wx7f#$?OW8e}NRMPvt0OVj}0H!cCPtLvIe6hFKvm+M#YItz(J_;l2+-@Jw=y{W-nZlT_C!3fE>1JhO?E?qKFkf_1e^XN~d;?kUdQ9*OCNz&x2V_5ppOkypRtR4H`AC9fG&B$Hq_z9B9ayZTjnWlkT4U}yRcvPwJ-~LhgF<F?a$Y2B71VH>p=Nci0*(pfDFCK&+ML{)@Ho8EP5|m4C>O*|M<sBD3N5_vWku19D|Hm?(CV)bK4fVnnoo?FiCcw9R;0bbHn5S8Gq)vj?ug#CoNW`=$u@OJ3M&f}YN6PoH1aYm5`ZN)&{_U|I$<2Znf%5t5P@IYfEAelchPE)PHkXCusgTE3d#gUf_oF?XjM$PcIci_o`qx7`Y&b2C<Sl|%E{L22Ju7-V-c2m!*W^(yhi@dU+*6gCc1t1Wl$?{z05YYw6|OKy|XB^=uKg}8WjM>Qua<%3gk6GA2!lDJi(guxB!e*BQ14Jp(&$3AV%o|jK(mYNb@hEDPW9`D2ad%T2Yor9<t3vEl)|dR>41`=E7}TQ6o^%AqiU{?LN)Qv}F<ZBhdm}r_Yukj|YBGy}lBq)icrHqHc-u039MEKfg+`j`ssKBDon&uN5uU>J&)UtZI|%B$o*&QmVYUNnlN8x7|^zuuQzcBAGrCXr7M&zazhDn@A7{@iFw;>~`6T=b*Vcw8E1`@A}Pn5;K_Hj4xY&EjlG-w}wF2A;OD_)lg#qjD(GYlBEL`XrV~n2?W?w#xtLm!ZZ``q9&<&Xxs!%CHa@Tiwd7-q)WDM2LQ~<B!_otA-zWNDbWtyKUh~1G7)A-QI2@R@<NEO6^FORE2voy{$Isej<|Nf%TI`7BF8?QKqvyR))y?8%u${mByLh5>tzN;{;GLuW{~4ink$Nlv@VLq(C|GJ<{_MH6qH?orYu(f_5<<9j$iWxB%&_~Q45K)3E?|V(}LS4SL#~|;pJ=B3zpygjDe7Bzk~<doR@!3NutYNAvqa?D&FA)6uT$I3{ZeSvBBJWhMdvgLq`9U8RjF!t~n@I0%nV0*d7&*Yl2T@C_!esOF6Srw=|c0K;k(BRC)#)!Z_Mo43^3fbrY)O(kTFCp<#MxiT-VXxYlH(StI>LX^-bvK^D`wMhxgeo^6c4$f5xid$oVPUsOABDewbc307ZzqTW=^2g7!rgWI7MVa?%+5d`<dfAONM(+YG*u2j=Gp@AqYK}mZ^U(4vAZzP8p_;v-sMgmIEg8O!VKICiU{TYJP*ia=8-5B)7C;OWSdP0yfxQw0SX<U+c?pE`Iw{9m_3P)PoOk8DzRY=RHMBw~he)KV(X^I0~yzkt4TBti~`#*2+tp}9WZ8$C5SrrXQY{u@{`N)^T9W83uR@X8!&{K<Gz!-w|M^&%*8=3KI@QF0X{ZY2b83^1t6zFGUti~<qe)odLw;I?uk+)EyH-c>lSmel>+sFM?B676j!V?8mjRE~X0a;Yy)>duuk=GyT_gBy>&J^5`QMShzpMq)eYC>b%5M{=eEW<Fom*D@nHa_Jng0XR>4)LD)T6HU|l>X70^#kwNWAg?p1DKVtZc8bz+MQZV38pb6*7L}FX@w3Qr1C|wgfaBc6I-F5P{rj_7!zooJZqSXh>`pCoGV^g^oc#D8nXTM*s@qjy&J<QI6f<vy#;%EgLzZYt=kgwoWmxK4Q|VxaJ55^$6m36;UgnY7SC0QH>gyNyUg==84Tn!rl3=4IhABKJ^gw3rF8hI?Nz@N|4`-m;jhMW!Sz$%I9BhEGY%m2fQ6k-(uP*#)cm{t01!f=E(PaIDV)6&zX3`hG3FUABF%s*j`?<lf=~<-@d4EaQn~XVsXcTk9wqea)ui1w%P#m8iW+A@kE(~X&VCed1ZnSE#KeY_vSOh~X{~4vn@9=&9T6lUJX4e0V$}Eym<q`z#F01+yUARXtw+{1);iUk4=t)&zr)_u+DKZok@6bw;uh49EEl#~r~dqCP6LI>{9ds_P>Z*-pRCF`+-3d{1UVxS^u-eif<+*Gfq<%FzWue(95Q%MX;o5FK#Klv6KR7OLSaM`t8gGQ;Qjv&Xi`YwPIXYHo$<MK_0Ww9ZvKepKn_aMPY4X<SMi^Y5kx5!iFK%k5E?R%6AZDXXqdn@61!KS^bt6C0qHP9Rh{z*kz6%mO`<<IvH8-7Qlh9qs4Roq#cr`4eA|eAl(<$-BHFT{a{7@~ugm}Hvewe%N+Bm0d~k)8;))L6YJ<+i5%7@w0&_|Mbp}tvh+QJpn>u*eEyDIaz$*`-{I3~22J$lsr%}Mmx2X^_hj5io_@gXNq(pC2SmX_oXg>itnWW}QTv9z((@i5KD(<&TTGA<3;P35W(g1^MI@xA@!E1Q)MM~Sxo`K$nI*@p7g%mQ==Q;cEno(N$WCX~niBcKMwG<LVRsB$d;Ou8&D_!vt2?iG#EZi9iqa(@#_93korNj)p-$ZDyp$eHKG{DFqfy1nPso>Fr;6p4ETzQLFWsdZ&g!IWRfhIMgF<oFBi&}sxvl{_fLXMV7S>(0n67{(_5Nj(yg3I-@tBZ)r$I}bILlqpiylVi*V-@(;N@&Eyg?PK*;J)4nClx|CnYrPxlrejrB0j6AGYFAfS=HnIZ+oO6f*H{TTC*WM+tlsCWC_uj3EG6gV0ePR`fduV5^!XO2P3tk&ZuVu5`%ZD+883<(Yy+a*8&a{WX8X#l4hYUMEngRrL!PPjLeI@{m-#&O^;RjOcorAXM@sk;0R?q3$9iRW5)N@7-U^+_k|K35n$;X!}CTKHCOwD2V@k#V(Y&cc=1kd?p!nT4o>(?LLCi{4;?_gk-ERl!XTxJpbzSpX{1p*mKx1X(Z;}vj9PilSI^QYGy&Oa$tQ4E`=oENs|@2UY&3}NucX;ZeKG-hQoS%CF0V<V4s`TH{0lZshp&fAQxc~;oFqH81=uE-ev_^4S=8KtakQXx0v<VF?7D#2!$PjW!hc6b;xe3F1IW+Yhhhg-3~+vb@otBT7Z*C?Ll@IS6Ss<dcCI+-A)h-uBZ~BpM&5_DB9`-)W#II?3Dl%dm<hH&-t4VLp#zThE5?W}2$49oE9_qP5;&dKILrBALI4##B=UC|c$~1$H_(HT(reFFY%2T<dCAr?I9h@$N^vo*2p#!P<f6fOrq4_3%Trt5F4au>DBxj2q7>4#E<HRHUy8yHX9;Z^g%9o>TPbKuq3Ngc>*C7cbwFKi;S^RUZxf}uc|O}`k<8RYFL!2!$q236w~f|~c9{zy5$fVB!{I-MwQ|Fmn%Q-y$_dF7Gtn~POt#j=qg6I80UzV@Q*qKt2exq2jBodF=Hq#_;#fq9BytuMv_7bkD**4B+`s^MLIRrr@MdNGX7iipqoq#yWgQX;@H}eGQMt|hlD#oB9&q7&T(KT$<tN790wrNtQH8-l$`8amNn-v7y$3U#B{njR4U5ppZ-c!}`Nd&0;?o!uT`mu+9|a~!3LRX+pqN|YY5tN>8b=sQa=;fvlvw4U$$33>z34fJG~DLN5#KEyM+Q`L(RvG2d2rgeezim|r6{8r%xfI+ZK90H?UIy^g|SR-WT7-hY@}tWZx}W(P3v<S#O}J9y{=#luYIUQd0V|&!5}=a`PN$R+cOo?z*AUmtaWB859EZpa#kPmTKO74bf2^qx>2!Hld5^6l$j{BRlJ_R=w<ViLBOZ;<`Q|wAT*cQsx^m~zcInF)i!!O1iu0d1bv_)Ey73YqaF&k{DnxxVJAdLpR$hbP&bEIkaO!%2V*})hHE1LRllNPKj`N;7&I0dvNd%%&@l9x9Y{fC48%I?Q|aBQ`)tr$4e!N=738ngTqfxHypNnU&euNOh!C7;1A$<~KpfAfn(5r9J94y1$5wmEkN4RYDx-iY9RjtIak99ljE3114N_nOsXspSWJ%sE_ATbXmJ`yfXttw~Dsxj5X3jmBIqyJ0ynpUoe*3+q;l>s()FcR=JR(sH5YIVL#Am1Rk3m$;la)eCF`LS6BXAlx2W5=KyW>KmmWg`K%txtbAk?C)kfS{P+(WTI_66&i2#Olpls@UDCE*Iz%nu1Orl^HZS=!;NQP%lsn?S%{{L&Sl#`~K9<FIv3S<s-T%;F$#o15}>2}TjCSq<lG6Re0$AYcrt?}_aM_fdr1b&k2{NyMCAlOn`n_aAb$S5k^sMu4Cu7N@?RNqaelh{^9501QSezi$ykux@X%%Zr9sfO(W3p7N61dx`gflr9O{ju&>bjLcKB4I{@IL2k}j>akW9ZGQs{O00zHHpgg&i_!^^i%%Wh6b>lc@&HAO@N89r2O@$|Cu9!Xb1wL2icO?V3<^ypCP445SSJ9NB9spNu`%ic&cyy2UjAUWqVf<?BEhbQyWmMX{mctQ77gQ!k<kt$G1{LNOF{bvB41PXA>+TY4Mdh6Rj7a)Jm6bvdCLz-qOzRQ$H(w}K`sN)uIfJX<K$)3&rdKdROH0Ze01~=Yr{{bQA1nxl&%on39)gXEC_|SSX?MtfG;4WgX3nI37Kvvx`BiQk<{wOh|CF|(aqMY&TX)uR+8Dwr2+9%Y(dLV!kVhDDwru7rVOM}HlsI7$q{JHcW%hMgpTq0s|(TZO)EZ0fT|oD-3W0B+xGSv!cA?GZ#XCIQ8BOJw`g6HH7=jBOq7|WOtPxp?8Qd&g7saKI!rS&^1a+#a6I|o+(`Lf6LNB^5RJBf__{rA^ju02@UiRQ$u7GP$?QcvG>OC{Eb_6ZSUx|4zh=?GS&lUkG4)+Znl9(aA{tUrR;L4|J&1I?ipSG=rwG7<cwj29VgYRj3;qy7Ky`CJ4sd2gl!bg`6oBYb4NDF1dS1Sc0wp)j6j+}Z<=fgUYL1)EpT+BxQ4$6V>YusoW@Ne#x-qPccN1W5Zk_rL_4%`|R1b8Ip~(U8?koDrBOr;jxS>eODJgleCSX&R=gp*y62We2;$EE?%tf5V$p^Xbw6Q@pYAK|Bg1H)>3(OW_*kq8$9UQu5I|n>8b$2MgOr;_jL%|>prlyOG$sAJIcc%-SJ~)VD@#y<3G<4{L?wk<wNYRl@XN^PAAV&$LIYn?wsF_S1RZvhx6#R&t*kdy&u5nXOfib=NI=p1*+Iuzoa4RAMuG-C0@$3);SyYjPT6+lW!%e+T9afMUiU5okww}zC&!ojU(s;mm#S2dgd4d^jT{uRufh*z8D7y7gK|Wt%{~7kkAG5I|_(Rd3ABYwQ*xOMa+ZViHBXi+mJ{_-*Q?-zSFe&g5-O0)vGAAT!YDFs2h1JhgLb=Hg_zh^4PHsB{`1-Jt`5w8xb})LeRuq@F1V@!<f+GV$1!;UQ{hO_GXE$xYBKh82lt&Mxf$BuUp;hVWrif@#W`2=Mz!&;$#@2)V?aExLWZW#0BU(u)a%oJIQZVHjBdk-zIs>0(WYbSPFBpK<RoL(5XyNYgz9$cEsXN+wv6j&?5RFpV8oLstJwn9@hRiE~?JxmHt~TT#(Gp>Rfl4?%6(TFq%vOUv#3E9Z!j$EBOPxhzm_?lQd4RePr3JZ`#+V242kjDmg)-_Z80AZM$D}w`#J6~nz?HW}L9{12NF%3egf<SnIdNs!0m@_35pbKRi-?Fwp|H_51QC2BB0eXC^un=dfa0?{X2l?$6{j(w!e~UC{VEU=7nckAvzs6zfR=%7kak*$5&*qgJQyCI3h2S>4Fy;)w8n!?KK!Ob$=-%O<5A(eljqh+T8oaR6}b2$?28Dbn3?EWNG&Xyq+&~>DABtx7CC5+Sw<BNf~auq5-UYHUij1_DBKa+#wZBbH{jLiSiq&wdc#$JyDlvv?`dz&4;pNDXa-Kh8~Pn~F>FFG5UoVm#~ZniU*XIl3;DY0*NHb`pcAK}bj+aRk|JzEW0RdkKm2#aBlqv(iu@mE<J4nNXKERX@iM6x0Aq&Z>YibKEqV=IM>|(l!F<d0BOxH){^Fj)0@1@oNp{nHH(s^rLzW>BS=w)wL}sYRjM4{OqYyGt8bS#sbqrZH92)gRav@7%47a-4de*Ub?n+Klng#5R7WXie29d301&r;sfEfe_XDQOe0e`b*v6RHDr0SQ^E@ADcAJoj7!AM1q>}dQza;C<~|GoRcKBOYD$3gR2XO%Arhp7RJeT(h*m$I_5MwUzU8r;#jzqmR_&}^(;U5OGKa8#%|R_BVMbBeP%!5D2(usx|@WaSoL(lO-7gVcI~s$POZ2IKvlcrrEzwT7#RsVo8jCVC_8c#Bw>Y*Squ9giR}p^5<CRGH&3btaN=i+c)(CBca2cIk-9Xp)VW;wH_q^*r(WO7d8LCbrzyTJu`wZp(p|n@bAv+xz+4+ZF#lpuq;NY3xM=*5uhr!L|w2nul{Pa-wn@6X;I4*5<51z<Q~~CQw?X+<<@TRDN36O6O)RSLu?1`DEEz*&Zs1aa7!F%f<u-h~NIqSe}w&^t#NSckN-2JG>xi12B&3Cle=a83gWla4eX#Z-lFT`FKU0rK^`h`w=|I-|gC~aXHVr<_JmCg~%CvRBe?N)WiqVW0m1>*>^mQ1T)}3c<56+lh7qY6eUzv&{`odFqp0e<lTiIDXM8qe7k;$E7ZeO^?Zh&UT{2-P-};!;jY1%Xs9C7M5OG!J{NKEZhWpB+ckqo9YOqA?;OPgXODivWl&S28G^yd9)A|n+0$6|qLv<FH8xBx3E(y&biFzRy@ILGgBY_xMvm^@Mb!C>!VUK5(T)=@o}Z!VRZLtHZl1$gH&!2rQI2ggdw0Yb1{GhV^-Ig870`-U)9Nk1*N!Cx3?|^?tU?*CADtZFdylC4tunt%!`Jw>od3YSFX1zWL1$FJI#{&X_>ZVt_;bT+T}2f23pl(3S{f*D))=z9UpOPw>zOH?k`R<0l)d|E1Ro)zJV1@@VpX-S`pg!PCOkNiV<PqeHc83Y{rkn{fcl#%7J_Yu^NWFg__v>Owa|VA57!F%M}(*>F?Ddo6c3LNT8)yTL-tV+WlqskQS`!*<=W5*|AEQ|;0^pz6pi5TF7`w`tJ$>|Z_rcN0gpJ8)&0oM%@CD(US*)In8y;RL6IRq#gR-_M9<N=!c8(&Tk9Cj>~xR9zX36St_M-aGPx`(*NvIwQf?#7P4@Lzk-7TK96A;qdwcsXnq1+s3w%TXl!=zN`)d-34BDXRn^T@$9*83ja^+n-<o_~D5BZS71^1Ir-ettBK&|&u3<gzlxsz;4YZYL`s!Ao9KwJ5=IbJIl*{Ih7msk676T6rd57f71jyWfvi<~8&cl5%A-LYK<Tzi9^UgIztG^qi}Q0LFltuM?djrlG~0*>Lr>6Xl9g5KRE`ACgV!8c2e(`fF_nTj|6y4{&Z*;3@RcIQM&P%c(XiK2*FsXJc8pIsVN8p6_H@TFN*BA(-&hj2D#kBC`S1DX00F}t=+A(2o5DD%Q*R?)&d58OXPRwoKO&{gw;CUq=<+<HYN5D=RGONn<BC3QZAIUf~smrtMptDr^}XfMLV`WjS;Z=<ptomtZQ@5V32nlLVsgB(18U(tfjM8JHDB9~F@Gkn-G!(WCOpnf(4t1V$%nbbbQn3pK5D|MDLI%NzE2AWcJ4I{LBvi(ifkB7hXH&*K%yF_S9s;D=B=d5j7zV+1NawY5ZOOSxw-#W~2C4fFqI`3se;ch9^wqpa&c@d)_qUoPpGu1<?WySi~9eqF>E|(`PFeNw(zu1TPF9|67j|DX00D4>q5H0|3N*i#O{=yS|@C&-id5p=280=UW&)fICVWC+5l$4p7NkbG0$v6D}r~a@4?Ew1#@&FA6j_l6HvYASV9^nP1@$S)EJed+(V6dk-9!`XrX!SvXXTm{qfQ>=BJeQ|kl7FMEuj4V7OrC@lcNr$LF;Ias9l&+=PX%WE+_$Z=0qzy-*sF{;FJFeDD$BH6QHj2H(_}n+;DcS#2M;TKrBy8Kk5d|@E4U5kp4_R<1Gc$RE{|zLvt*{2;hX+#vwdYRZ6LUkcXgOj5YZLcG%_Jp6{49!@Me1UXRE=S{IR9~UJXzfkCDr4d0DomWtN_<J%2CRz3sMEm+$E&Qw+{koUD?$WBn3k?RM#$E9s8P4LzML49OWLSbzb~!h}Lz7VSHu3CxZKJ^&l3uux4^)7R{>v18wFs{Q?}oF%H-FOm2~KNpfG>1VC(&jsJgN`Ar~*`$mBo2I<W#t_*=kO5RcR0UF)5Mj%FBRefOlIbl+fR5{WJg_+u!q1!_@MO?_tRL^w(>(|g=}-kgQlWElR+lL$jz*!>NDzmEkS1X?5wD2zKpa#Ej%Gy~#AtF|z*H6xst}f4&TA<bN0YO>%o`jEnDuaw!iFY+G;QK4B?`<;3Je{Lo+ol`bmFz>dx}dV5x*sKPXcWJ9KQ4?UabeweXG_|u8rjXm|IAM5@LR!iu<RuK2J#^VTUQwpeC<vC+?v1{XiHtt$UZT^0Gsqpj*RE{^&KgD*^@XWy<AL$#LS@CR^zUC$Y3H2oTMNRUs}o{BV|GF0dQQzHG7CRk$+~@X<Pt=gB8I;Kd^2Sn)z%w>*i>fg_s)B*6;NXgjr(h5cKCs$@3EpQ(?v)m5U}CX@B8I=!VQ>MHLp15quCKnU<y;BDSWGng5akbuBCVM5CE@Iu*y;rD!wPg{{1zgC_zqwrq}Z7boAXpE`c*eM*zl@rV5HsW~ymvCdIHg??@bBdhG_;&T=MRbI-xHh`WkSZ5Q1$Ir}e%wqinFtii#Nt|`P$--!N<ux^u?YBQnfzw(f!^)Wsw3{P&SkpFVeGZ2{<1QtJt6#K3)h*M<f2z9ujvm3R;HBGiNm22gAc{9NEMhNg2e?!Q9N(6Q8i|r%oVGDW-r~D7egFsv((3ye;G1H?DAEI)g#fs0rF~@C~4-Irf!YQa9&E#225u`se{>|5Tm1@&eH+Yd7uplbr3W0?DU<CR$)r|Zp1EibZ?~$wRmpsvn?fPK30(gToM#&-1^Z7zd6l(K8bh|%PxP&?KCtE%wHqAx#z{Z9NA1?2!OQT9Dt-=Q>m^@^h7F>(n^^~moErcDLr0z=uJ$xPE2r#v#hlAt(C?>0pm~*91sypWCDRqD3fv+13%7suENk)>%v(GfIG^*ip5}0;5;spXMltvS~MiwLB^D2KhpzJKoqx)KQH1~6X7{gfUYS+JVAk@tndlKVVn(f(W6aD@CYFdW2>_T38hC=8%1Xf7zp?PMiV|_j}lRYB~j$TDjSC0ilJyvHbu=PRUozlVTXmQ7TJfUBpi1-1Bc?ei6F4An8O%|J@)Eql3~Qp%b>;5h!AxkCiediSU!#jse#&6#b<q|<~!l>5{-J!a+ag#`x`MQJ=#Wp4;^q_E4+mroypU{Er5%1uUV>G?WscsTwH(wMdy+)leP?ZypZtNZ42j1Y-HRss*I%u?GO5Ezb|KX{W(zNe^97JV7OqrK$FMA)``?_U9N}lLSt;?!8RT^c13p|K+~DQB7h^kPo2^&?8JH{cgh^IU`SLNBk1~OkkG{IpO(Q%*&5{0O(fm5(n&HuUzbpDK3-Vw`Lh^TZWYn@O*2jYpg*mEfDkhH?fy{gH|@1gkHv$SZ8%z_CCsEfcA@W1QJR8G=8m|OR#XSYEN_iCsa|u^XzD}bno^9(72PFrjvmCh%V`j9QR-?ak|;M#r~*Q_k((c((6g}4lS#u!^W-TSHxNu1(Hs2p?QZk6(M-FI^Gk*!rK3M!#94xa4g_h-HF@xRyhMl)5h9?xtE=8NK}ROR8T#YLm-OV}3vdEzpv)wxSxZ-^7DBf99G6z<OsHwS4Wv4RY0Qa_G*J+x*BWY$qKP<mB6$V#nX$1-NKS?YCPqm^tclO|Q_>FIf#jPxb;cUgge^8<;4+jq-9z&%oEc2|quNCAI4Ll;!abK7J+gyXa|z&~VIvTI5+KD#2H?SP;l4gdo<fo<JcCevM1RJm`&qTorFx59BmZeV?TUk^qWj2FS6b_DoYXb{z?Ht9=)W9j;)K0Knqvk8{F;Gt8LQHqnRVXroxMsMm^#YUJ_mTsvKW2{Z9bL96H52qESOm7*!tZ?WPOq#fp}bDtJA;CWl1_f30{zHR-=+)FBF_IWjH$dW~VsFzq#gs_{tJR1xx5klpSysCLn>+DkK^38MlJ5iVCcP3^6{;Fd=u<bf*fCrhwq2?tj)5R1r2Y4B~2=3Taa&NfJ_?$$@A_!Ea33M1CpzFgE_uiA84&Jw`S{n4av`GPzW7A>l9%(z#b>ubrtTJh_s-z82E>OV7H{Qxft;m`#aY{xdvpQ^Mpdt?5~iPB=DERlXJOxd`}#tAY5EPYEMyWthyG+JeOsz3Vwd0$`b#%YmOrmq3QBw*}DdVRbX}`BYKPetM|l5n@y^oG6bYJTS1tkLkwwh8cBB#KYXiTMF=)rs@6(-zh#&!35gRtSJ=y@37gesFIS7IDK!Ez2n4&J|g6vyz$l-SHwC8+@^j49?T(9_?uz%mmdU$9b16}e4D-YkL>M(Tu!BOsvbq8!Hj*V%?tz(ity|RO-y{;s38nR59{xEp?DSMd4)SY>7>Ae3NG~X{@>$YgM=($_(D7k==vjgiqz5Rbnu6O!>*<QEYIViO86VDrcA)v?D+aOXzW4hia84gu}8$7B}?dei22DFqZ!|HlVFjIvE~;s%I23V5=j%!jy2j6?Z%qo)aV`@4kh*hnQ%L-%CYj?lqjKyMqlx0Z0TnNjb`{m1b17$gREcuNgM8f`8p8c$Y`-m`@?R{@JFwYxd8c56>&pVHes!#ALhX3I+aa%mJ1Q}N=Wl(rRp+@m%^7!7`J;kCVh?2$5!)q+MTMw=u4RHQ{}oWK+Sr384?v|gH}Soi=3>i=MY>Uc{>zAH_l587B8`i#ra?#<h=quzIVPv)6)*Lz7G1qKTEp=rZdlSQhTEgQa}D2SfU{@7Z7eD`-_q73hMyU8lr|m9+KS=IIM10(o)fM8}rM6VG8GB!NW&BS#WKmiX{bF-YudWeZ;v8Kz2)v@N`0EKvTHgrw{AW*EAjxbolj|4TweBXZ-m==dbMvWS|X4AG{->U82;9h4Q-@0rO~5tGi#i4FAxrCXOy`H8-^}@;7i{mV2aFU3Sl@7)P8?O?tEhIsA(qwQ(7Qdf$8O>b9a*umw^+K@nt^^)|%qjBW#RpG>mP5T>sP_W!qWS-VdZFmQ-4(v=JFx6FB`4A^IRKeJqP;gLd}yVJ>N2GotaP6qx-ILsrIe=ILozxz_>0dWL4HvJynA}!YL81FLNgARM>dRdQz?G+dz1&V&A3#|JL^@Mf!B&zQ=#E6PojM`dn=*;H4N#q$vBe5MQY>9_5Ugqb>>VcXo_FQ9ghy=*X@*CI_)4@5~oTDpv-yJmp5c2+VzGpm_kHYx4VKd_<H>_Nm?v(U~Bk6^}Kkww1&D8G|$C?=v-Gg77M`@J%jr^&D7W|utM_>xQv)V>4-5HT^{jXSMV2<U{DS($K-!1>kqYn1pJd3%*KpZbn$nYlU_4O<_xE@#|?}%4cqoRCiJr=z2={1>4ISS})Y!Q^31U{xxGR)fi%u4o8G2)*#c-ceN6Z7dLmY@|WgRyC!=%Y+<3QFoR+`KU;8_+o9IvY{y!j=ia_^t*SYhR7j6;2!ClPU^9K@-%Twgz{!VpM*jp%}Er0xl~PmHs3K29}&5wx@dU3xU$eKxf@$fMmFy)GiOgL$=p%3x;(-%U2uUsf&<>7qddzPW2-`3|HFeRvSu(1k7<b<bXrPo6l?ZH_}PG%&^O6S88vSy@m#`qMbFt(AGWceWikZ*aPasrpf2&0I`ADI52+)(TWbr%T_#e?8W-O6pQ6QQeRNIxPVv7v6@m~Oi0UBS#3?rkywYo$r=THY%>C9$Pu4h_*<K&Hv{<GmGcU3;j|<p$+x9@F2J2cVAMrTi+MQ!mb23`^{pC`=O0!X(ySrouS9ZiDpLA-(0r%^Osw>ay}LSSK-pj&*d?i8XtpyvHR`?21fI3%SP7qZsLM~gfVgz4YIxakDu?KF4tf=hKH$=6%8g{p0ZFmQXNaa?IrQ{hR#70e1-+!M!t}!Hwi(pJ#y4_Oh(m4Yzl-w1!{dAfz}szb>;I1olz_cN^tK&7vyg;kI8zjbLZ$>cyLwo!-3a+`e}*{|hGmA4yt<M&JpL?lFX7@fw5Guq37^IR-J7~V3Qy4RJYqFv?i(}P@yUavHFrUEv(c6ZQOLOSGH{cn&FitTUKpOnk}*o0Q6oV8D{l!Z0xW@jsB~>s28VRQJP@ylmrsCrBXK8=%ic%sRy(<QvI0OXhha<y8L%xw4;X>T$6)uhgv&cG&l-6eT)&`PIZ63SpgBA=`k{{q=0jVMKYcl&N5E#AK&A-jWryxdtSTTp4Lw+Xpnv!%C_Uz|1X0$?40nMgf(UF$6cJWHHFH21FdDt?QRqW|OaMK!6d+x`NCfiUN1=+NFM`wFLLaPkn?{Ja`bMFlVp~q^z5KAn%(a<_j$CiBzAO|gr&we!>)OdF@g{PAptKdpw2@J;ioP~C2VdDy7|GUN{JD1~(DFq=J(W72_Y8$VnURf?BPva$nS%C!<@B*VC=<jZMy`Zrk#%-ng$mb`&j-)*WqTHa(^b-l4m-^5M*-?$iT_0}B9lN7ESj03U*Wz)_+8F0b|?Vtj^-Y+1%TMy14+RU3tCH8DN${xM{%FNP6sDMy_8kO7Re~-A1^awE<HlwAV23atjo#-W^|J-5CF}F?${|`;=u^|m}7`or>P=+Igeft>u3@3?{2v*^=LTAkHUGL(AtwPZYd;5o2j#bDHV&KV?X??!?`XEXK@D0P<_KYmrWcvJ+KeNabe?H=-&$J2ZN(K9$cI5aAps9Uu7g?4^mb5Jadg_D(S`GPb8wDLDmMik%T^Lng2%J5V#%MrQn`<CV~>0bDRyrlwUj!ag!@kn~W7%|0v&}Mi?D=x(-_UfiWYpnG?1#NC^t&y^xp_(2bz4au*B55OKJ$8AVru;T7z;6G3haN7rR=Xwnlwb%}W5?8~DD1#*QgMxQeTLF{;TVw}!xtixnJPJ<WEHQq;_l;n(^3B7{%R+n(hqbyzlo2f8*t$U|EVOgwcKVK13zaaS7vjw>H3%B**%X>OM%}`zdMI;lKu`Ynh=J$%kcnk}?T%`gi0&V6|2HM}b<O|-nshqN0t*;p%=Tt*2hNVf?qSRmLH_$K?H>JMv?y^{-z2*;jb~mp%)jSbTRU2@ny9G2V5gfu5z`8Wb4Gf-dJTJT$I>7$OL`72c3(;~mIDa)?(xnQ<jJa}i122cc4bW2Pc{8A}4usL<S$v!1(>;2luoP1#%8?GYUH>x<BKgTk=R``ada0H^iYGHW$Fzs)PbAF<7&X#bh&?zZTdu`}{{7-r&S|ai{ur*K(1cW{(?(|K>P)r`!lQT{c}+%%y9`^YFt%zA4x0i9Q7244I)s?jRoXWSSsP_{tyS1~p=wOx@{8V)&HkJYI!w{-?4?cv)71B}f*_woo8ft8<ywqJM@f`RL@WJ&>ZG0*cgYJ3ZKRMID&Gn(PJ+^ZKP9Lqymc}<k(Ry)jEzwm$I}*f4z0?cLfzDS`5I?YvF)?9%pRlBi&__y9E)96RoIvhTXg9ZW}34)Rr}(PB!Tz>X}H8T*8Y$ZKETsfnvT5z_UsztKJJRPg0&*ZCVD}g90Qcmwhk52rz<%ak6h{NxnT35SLoaUUd{S<6oD!FxZa$e)N=gkiZk#?Uj;a??uSa7J%8vdcOAi<&6fg+MVYdVGrfwudYJFtnu%2nm%x*`sxkzf)>Z07<BF{^epslKbt;1rX!t6DLd_BMQv>RH$6ax09jA}1P<(3`0?MjG=?r|Pv$*ITApGx({bZ<vgE#{=gNA;ZcCFatsS9}93W`(Pg#r{5Z)jly^|KLCjh_1rqCnei8=p=0jbD)U<>f{Y(m;n6>Zy_MX=rVc@Q4qR5DMIGye$X1+e4I(;u%A!&qpB|Iy7$pnIup8c#&UlgO^C%95ntr4LiQ)<+0t2*SAW@E&=qDQNC1Mgh!+kC&R3ij1+*xqKU3<D{}4dY>B)C@#dz@YY)uoP+zWlwwdhr<_N5(IV-lOZ(4Uf#6sdv7xdjZP13tG-vCaA`6<z+6#bObh6jO$`2BA;BlYm#qFRLp;uh~USybv&ibgLRK9n)usgX#1L7q>*`FXyG(-0fqJJVaiZ8jtY%34$>7)Vh>p1N%^qFc4l(|7>`FuvNHC|)1l@PuzZ`d1k%Od~5`D6OFag}B7t$1LQO9=ZNH_thfIV;8=nktRqd0KFbdy?0Rw8o}VGG~#1jOBh0@(0B!DWFo_iSIbOV8{#a>#&aZ4fyKaRS;1znW^(Nvn9r4X)Ak;+xBC%^AYoHVm>c_KGvs&HRwjiYYtlEe;?>?2pUD>9K`t-On@V9|BMg0bE0F>YwbPd5I-}0(nP4wxH<HlONbHC#qB>B6OgfpSyX0F_P??JC^?d7^eTH>*nSlJf9EWWg_?nd&bXVmGF&Z;*m*2X{P8z%Q{|;gKzOo<z&=-ZilKw0^#eEj!6iJpvmu1rjTP@>#F^^VM=sbxl(eJys(@YR6LpjJ{^(=>#pem5%8c||sBHye;rbsk>+F|w_;dKce@VKM0<Gc^r%DrsQD~M8VucYMER&oq*TS%@=xk<n0vK!l2Lk&EW7+kCZPb0?1w~?BIw>Fv_0oH;|w%T9~LivY=FeguS<yP;xc@alSLy!((;WB<OEB$p4BkxwQNv%d%yHQ2Z<b5!;|LPYVQ-X)sRWh%fSatpwM_sP=&&%v!v^$a>cdE1m$<5;LcR#*QZxymIuC{n#vDCaE?Zw*xPZ2Q@Q^`?51eS;pF;pOG89+LWXnp|hlalV)NMLGMDLQTF=a7{gU{kwdPd{Ox2YB)Gm!R-TCkLwy(wL4U3+h$wCCqEj8V<1_x?bwxK)vQ3l7<1XrXZ4*A{QN2fLKAb6h7Yb{f!B2O-Ch}gpdx6Lu&o^i+pSc8_)bXf%$O%=T&2Ds^MAn>#iDIJ*34CR4yjYBNg%^-mYVtl`z;g#Hx8(KAngo>2~!PHBGN{KcRGhyZIN>6p#}9?ulW73AZ-_knzLv%6SNadjkpHm@0tdm?@PD@M9BuIcW#xsbE*O1!F0h>`~fBAaMZ$=t!5MR^;&aP-IpQNbr@hG(a98)w9oR)V8V=M=aeX2;<EZZ(#P+=|{E80TxBKc${$1yQ#0)KO=aQMjHP7)7p%r*@Z4AV1JtoXd5tG8o{t~z5w0Pc^h(4iTbEep>~vm#3LAZqqtKG|1HIP6IPC-&r=!1DLSkARM_x7HP(ANtlQ5!i^xJg{Y=(8A_Wo@i|ms;rdzoRM1`aIUzCx7mpkP~nK7SftfND@h;C*hjtxGl4qQ1*osbss%GNZJG9s52z}(k`JxEW}tkwJcY@TEH#~3tM2PB5Q*z)I+4!itf+zI%>a+YqHXp}IU*Jk(@0_s2~^C*Q#x_Ya(1qhh#YnqQO)?Zu<R6i08!ef&5swseY>GMnWA%CHU<M5@Td9udj1>&!b`u-eF+4@zMaC(NBAdwsdU+e7RX0JG%oZ@5ZS9sWqRTeFQRy-yrWdfBhw+2@~i@C$ZRZk_m*n6*C&#~%UnxFBR4Spm8r)So&k<JB_DS<E$o34lm2^}jKg7#P;N(dA$cXG)!qmIo}2DRvVTPsPK3wsb(52<D3#ToBw%Co5<iepe5KBC<cC|sF>mOOk+L9xi8m~UUY?Yq`l1CHmdlQ@m%DrC&Ym#v{D%TJmlCJ?)*8&_1E$a!iP#7qzhR^OMXcf{98B{5H8WZm?Aw;)YOVGo=Kz?w+KpOg;|T+1zxC`V$wUA~73B1AzEYMrhD*x{F7q*$zK&f3W`%Rm(-z3QWsrPE~)n;=jei65hZOp&$u?pARaw?cMCZr9KScV_6T5=cW7MA;*D3hjw|(lElLk@Pm=O&m^EaGmr&0F0YvE<$tRf8B7EpD|;i3cyZ#$un|MBJwjUPO?OH%ha9xj96_E1r1SPa~z9i0Ht0Q=6rO?y>2$8rRR_6h{x}j4<^6?fn>d8ogV@$t77ML;L{if%>sY{XoUD%_!NukYn7>}1rkh0D6N>HXU)6VCDNvLlMJ^Vb}~FAfKtYSm-f>js2e!c$5pir_mW>Sq_!}pU&=Dh`%M1TNlF8+%<|(T6FnL=i;3HFc4^5c!Rr1iOls~c=qPIf8PM!2(ld~W?7}c4JRqB5COi-^6r!|?s?GRp&zXP}Kv1XnroB6Cibrkj&NVK-JkhbZz4uenmK4F+imgWlT}jdY#6>7xM=uQ>(WB4Zo(P6*^Oac@fD)uFZATEcP&O`z)3>xrHd**_Hh@{7G1>5hK3a);T`nkYhyje}qme*A;7Cm(Hhva|$M@hBd;*0Pe$!5#!$u}qKa~2>aH8#T!rD+f0_y@nkg$5`$#L$?$A>PDqIh1z=KaJ!zZ*J?(`=M>V_cTJW}}qrfSftU$Ox3w(Y*B>`PjBvUjn(`d9|Ts7zKNYTW-)%tm<7s-xqfY>c%B3qN0*Sh&B-=o1)llTZf5Y7N+<rYypANWy8l*-)O$+!f*~7SjD{PMNKd$67kZ#Y=h6gAAqtu9`Clss~!}&M2m0!#C|WDXKIV67uC|hUY5lan9-hTQJk|~t1nBJtn&W#FgVhkl&|v_0VX-*L%^7Q0zka2q<(Y-l5KYB(zk{DuKGh3%>tA~2VfJS{~Th%GJfT03PgOT@c`6V=zFA|O9&u4%7JYE!rhn`!dK`vfnFoHTH_z8bOh!f5qYA4KsoywO!sBQ?BW^|JMgf{7f%y=U`3kQCgkNOjwX8dKDhyP{{!U8ucNiKU>%fl$n9RMe|1q0TA#exc@#i8+x_FweD>_TVu-R1cP~6YHwPN&=v}f2rh{=&%D{TA(T#kJ`LY7E^8I-iL|t@^L%vN9YW%QkrR$AjBHAAFj#m--?+v8Wh9vQftSrcKmDMM!(+@CB>a5*jQgYr*5=PpyJKhLqSlg4+7Vd&qFS`@JMB!&Q)mOA;!qh9g83M}15FtAdjVL()VFD1-O`-_^<hE+SKX2XJmf+MdzBNz*CIj(y>^?ptgpejw5u1{dlC(^cB`a~z0sv47C>00->;e7(5*`Vn@MlVvIiYj&TnVRdiPF-ujf%@8><5w}bfhmyc)XX>UNAK^%8#Jb$5W+*a<%vQ#M^aQCVeg>dE}5^T5H>^LpTmT*o0gn2yXTs`X!W?9}aM$9AM7eKMiL3dHmMq>Dp`5+48}{BVU7umUf*I$B80PNGO`Zf<pOn&JGVrFAv3*VjUY15gs5MY<TEc9UUGgaV(q*E<9k4^8roNqlBe1v9jgj1Ug`F8;Qlj>R_wG>3~paB$!GgSq>PFW`t2q2nUB!DS?25gWtw8axOwl+KJZW;^NJ_Rue-wCtXHBkXexntCHoc<$y?Vv8pR&)nqL-Ox|6_px<WZ6&3a(>T-MT(oNO;KlLTy7A4EETlCK~?fXgb0NeS3>AXFb@FA|2{ubj(V0L~7JUD=;;9~9?TFB!2MIdsUVQi_?s`@0mD_OFy>`<bd|0&T*)FIQZ8<ef9Xz_sI07jXb6Fu7AL+HDoDLG@%#J#tgVcrbM)ka1Mu97MsidT~;cE2C_p}Ha}H0$C9Rm?&ysr`LCV;;<2qpzhxoLD}5P;A*qKeTKhPE2BtiA>^w3h`KE6BAnmW$dLc*aHqoHd4lGiamJd`jSp;hK-%NSUL@`T9S<1%TMx(&Q6_mqAZP7b}fzAk=@B`!GR1*d5`6u02vk?#49owk){y|O+sxzvdO9WFwZ#|Uwb`VZyk@!Q^kEeU!ROnrFN=c@0BLEV=82F<}sBIf0fD~YAeMBvb`d!g)q5V`b^A;f_Sf&!j!(oS<%N8(r-OvuypuFh)iONo)U!F(stu-XX~@;S)%mQovG7DP)`u_{JFXRus#r*(v{amdiL_`VUP&VT5B;YUCQVem{A;8#)jf1)i)Cox-tWBG8j(NQvz6Y)@P<bdB=%AwZ!mLX>MjEC+Q>PaSl=BWRX)Si6})4YWTcs)l1Sfun9#TS#5sHP}#Pn`yZBvpNyjYL*-Rm76u<FTXr(yEyR*lRjv8@kpHSnH)kq6Q9};P#Ai2n7ZW*J1B^4hni*Ls-(<VpN1GQy-KN)+rEXs1eRQ&VSvQ$~=94QynT@tKON7C8&5zW%{(1ji-&o^)&TTGm8LH#+v=7aM1ccZW?R@fqvTh<sDoozz`U+F#-~;Y0=VPPTX!_o(gCRxMgQPW9X3a2S5nC*oC*RMA<)$Kg`YBtO5srt(brrd~@ES!xwRfy30xt|V&|q~mTSaGr8l=q2ADqY4rPhZVoAkq+lmz4dP8cS3Hig-)N6(3_su<xeZWsYV6am+S;!7qOW<p&mXoaj;7b(Dn6G7dXxQYr3RBTKdP^8<;92_Zao_n)wiIs`}*W8^G9lM)7FWEND`#M!Y7SreJWth#aCX5{E_ua?W+My;s;P~K|5(bkoiNYr2LO!J_(>t<U+-*9SX4AWv?Cqx$iQ#fr$^4<u?8|KTtr%0iYBt|Dtgrw!NnyKGC%yNm?2!4?r`KZ;(U;<UUFrQ7si$7MrMB^&K4V)~Tsm<&C}4q&1_)E^dle(O^t0JqjYli1E0+*$;_=)xJ{$7g<<QQ&zx}6FZz5#<`@`zIhM<1sNf>2BB&eEE-F!z9B_U|D6;d1ZR6_aLp01h6eLM1e`Kv9(3Hr4|yv1JPkKSl<2gR2HFca#6OBoDF3}IYs*S0gUJfg*JgQ<g=y8V0Y+0oHp=Zp7cAn-H<b>!@)i7|R(Rh=|3d3l*1gmxGAHS?iRpoU(jXRJ=i35r;Hr1oiQlfJG({&aRTrKq&bsn0ivHS|w;=(XEX;#}I^2?0?YY9G3kQId!a8#ZiEAUYt83I&4#1q=#JA_RQEJYj6>u$V9mlcB+&AXyj`JSMEhfEYBOMnl6<8V*7<6ax}~M8>3%anay_t%jqaA~ZB;IO+of0v(`;3+R!ZvmIG(D>@cZMa7fBrpaV-z~kb?`!sfI%-g56(czH5Y{a%&H<O`3MgWn<nGBA|BqEwn;0zrOTxDf2K?M~|90(Se2qds5i3b5d0Af-B1{74B0X{4p9O~jM@K`)pRK;<WMWO%-b#W#n7M!zKEG!QaBGgqrE*#RC@ECxOgbNA^h%t364p2Y>0T~t*QUU|y>B@bkhn`WpMUq5`_G!OQvQ)}ugDbQ5k^EaqxE=_Du)SYwPct(c*IQTX##-vfq4Zp2$?Bb-%BkIW`t0gT?Ar#L!p*8tKIx0dcYzT%H*=E9dp$PEf4jR<#2Par)4f`4<8oq75n~f&?q$lb!HAb~=x?SN2Mn=R#7Qu*zyq_Mb~haWSfGPq=1Z7qa2yC(bF=i8nX!KNz`(vnOd{55l(ns$OE|S^sSMMlpzqGbV{X!X+s(vZ-)evSoXmft;aA$Iui3qjKqgl++brZ;rx5~z!$h<$&Y4&kExedu-IPi4h*^>(ogPhwnYT9D)2Eh_L6=9LwdgA@YI8+^olO@Rk=L0zvzO0M=TFX-NnNERe0Zs+HS^d{F&pP>kC6*blaWP5=`Ds2F=ttl*krRmAE`-Dq)|_iN><~@2R96($%aj67-kp-lTFhwi8z5_6C@^%xNtEJVl0NSZ~`+jvJNV>ECeKSzd-v$7EPrOvvHz_t<C-I?Y`!0i;InqYx?&4Z#y$?^u-31hK41iHNq^tw8Wft`?2^o87BjAgbBHj!A2;EJW-cmtOPc!bVdX^5))wn6b=uL#PNVUoT!S_X&%umLOL;uSqJ8rjmF2G=|B%-(-UuNPEceqALjjR%tr9qfj$!|^_&6nuI2;psTOUe61bQlNU~EG0fmk2FwrSsT6uL7K3I9xUv*!sOqn<rHgxHiSrhhs!?okIAE8q#db_#3HqJ8rl=`U`+WOQiRu^7$hPn>s-pO>Mn!hqG$mfxprJ}4g6^sA>v@E<FM4_|6X)RqW-1%rG$`3qp;ZPaJ+PFXd#ZYnp{?U&J__sh}<!TF64$B#LGTTJZ2PKR^f)Dj}@6WA7*7E7;T-f31-Qq~(3v7iGK(jLz=eYBix~9ZK^K@Pf7AR0c?-n-<@6536Ya@{qhCdhSI^NH`SmEZXzSSIQN1;XcTQ-ZXED#r1$r<cvg<yZD$HCMogKah?lEEsqNN$=WbxCw!E94>z(7o_f>nuVG4Ej>;pJy>U3mlL*N@u4boc-RNs~|}aS{GzAz`#W94QD#0^#-xJWod)UT8Q{!Vj^@h6c4{`1t-tuAg2>%Qg8L0cN2DE#4a|kevK307W-*3*SFTwekeR|Xp6cwmkkR?Z^-*j$>+eMDj~_=fi8;+5K7O-^RSLQODR%kA^Q8JycIIN4-f?~+J%9ZLC8S?)M4U=QxoIRM$%}|6S^6|b_Ub~uB3&(D<UW@h$AN(mpga-Y3(bbQYkG|Ci5+y%O~+QH}UUK&FQkF^l1f1kF+b84M_DhC|bu40aVC1T|60tv_R94gI9uiFOIVE^|*kC9lX=!Zd%85^BUq{vzxtyFWfU}r0ZKcIaS!xr^$)`5*$9Ym{SO@XvDeOc8aRbTQA91;;H^)(8~P-osu^KDe^hOy&N)&L<SH~R^`cI)C7csL;=!K+tO1#2FdfL&0zG8hpd)9MZ?qR0U%+ji0^130};rr_?}3!7hhs!@nSgQvDp*!4Ikk>TdkZtFJZc<6j25?_Z)M4XBNWiN429wJtA)H?(vBJ-Q9-53b&6OG}i~bL=?xVEv1Q0a#g)EahtgR<c`s-ns}aqdsf($<N(-u=tN8zxJ5NsOricSV<sgYbcGO87OBCD1_9T>T-P!z6NBt#;ET#s2rN+DCw%*s?!_JHcU1gg-T0TbUQZlKI8Pw*$1W}ZtGwv*`Cv(7Y0m&dw#auX|7^4;Si_Zi!JxD1k@(h~DcUyB7%_AKoRlFlP-Npi!rmkD$<sv@wwJ(>>fU+P4OeizY)UeRSe^Eu{0y$EQH<e@Yhg#gWuGbyfyuCpQDu^wTc^bt%R?3sSnOotUt(BjwI5$%KvK|SybwD(B6Kuv8pR9|jbzRUm6ocHnP|ZygMAE?Zrd2KO|gx-kFQq(afU6x0D?c-x3U1}3dlkKMGJ4~GlTuW;(c}=T4iqlRc@=vqN5Z6FYW#GjqHv6jAL$mGvPOA+2tmadzeuu2uD>|3U@V{6hl05C&k%|CAZxR7)9cCcbkq(am$3B{F{NaVOg?1(4hYe-C2s2v;rosOX`+l=<}_Saa>d`OR-v#uS+VleJsUnWom8frI<8L;|UMLwK=5bdkH>sY(_Y9XtFr2Kd0l>o4yS1g5%N_&ZN44MM8v_vG#r32o#@(DpHP3v!`C(%fZrxYSQHVlV@_!^>r^`d>k})?Ws@NSLGdH{EPeqONbsP!6T^05k-RL*+04DMVKZhcb>iWkK&tpdNw?$w=7!vv%P+%-D%aXXfRqPSQf8FMJ#bY02st}BE#<_#EjTlHJ77OQ7Suz-IY@iQHmFfWW@f@IPEESSdL;ZB&}Q6p|v!z)uRT#OurcV+OkZph`qG9@mAPUPn#WQ+JsntmhjMAA<eLfLBF#mDaxV|==95WW5&Tcm1CvlFl#FqFe}W)MyY4JGc1Oeb;woEN*KbIZmpca2~?z~e>%$h`2g^1Rwv$BqQY;c;1N>7Wrfw2ZM#~@x9=T`lGt4-I}{CZ##MlarGZ?p3E&mmS;+1DOHiNC^m?#@^`vl3>ze!}JiyX)F`3gBk`<KG5Q-znlg5KE+3<MBm4akP>~z05Q<47&uFz)lVnod$o6+bV<>q&LwwU`(;_CJjDAkNE$2dn|N~Z3-2?sb*ct-sZ&H$JGzHgjsawP$74RSrlq0wPbaoriU&UD3!pTi6?kHiU77@4Fngio~dU{|*pu_eeZ|4)aSVMNZ!xckb#>4|DxA>dHR6?r&|pKOJUi<~$N)#z1RJD!wQ1O+x^KQ41eN{PxHQ6HBf%z?=n!bKM{AT5kY9icY8snbegSi48VSs84mquBPtQ`lWHihY_^e0`O7k76QjYbgWfmlS6)GG}H%{#<eAxNIEjvdDpybyfuS+|f`Ihe#w8b}$2?P>wuyS1gMZ^trPinuP(!viCfKm*Om_HLM#2J(!SE+mDq-7mcWpI7Y7eMO(Frn9baSn4%w>-VB6e!gT$$!YPa9rNx^;Du@=C{Ron*x{9_8vS<dncyg=ph`O>Zn0f~140AW0$Lw<nOqV`y0D*D=u}Vh*{QhxwucSaUOM_t^sQJ-IPf$~|`*~FK!y;4NiX2q#+Nhj4`u-4RTGS>gaml%74G?c9eMh&E%|Lf{0H1~`^cx+*ifZ<2<{;qAuU60+Dd?MK6jW<*%Eu{WB;+a^p>_n#_TjH3r7s}czGU}^pBIldOTZ&`d7Y_hrTYlo!N`n%V=+6p#N^^fL3m05>zf=ay~crPKxjNFG#tyGr<e3zS}cfLw9+n9Kh0Dqgev1uKu`@qkn;L+BL#ewr!j;O^rd#ZX`g9BauSWUAm`cX0Scx>(Fv>}N2ZW!g%Ci^j_rV12*!m08Htu3Pek$<1}>OI)`|r|t(vv{Uu_&brR^K2qW%2_p)R9|!Q3BGu2dEh1}JdJ=N_Qf$TbJ}f&}2-D17%rzGViukid23Yg%V`@|_B-7ZMxk)c%S#BCL`C{Ww^fP3LwIi&I3rTzwO$&A|wYf%F31BOgH~!+(mAQ^0QVPAB_;$hB{00J%nPy@2CF*7t5%;==WPD{ikW`(v<BFdW6NLqiJj7%dAt^~?tw>-I6~jlpL1ef#){T4R7vJYiCyJ>Mc;tMcG8Fe-*{r^zV&F%8^qO;$~Cg{G3P13=%L&(hX47mUAWE|KTY!t?O<TYsK{#{OBt0+)(JhIubsAlpk%>kt@yJib(Dvht5)PAr=O!P@8iwMV};-Vg&C@+eWXcepi&uR)aA|J9#d_ve0`-eD0HeKEY+3@L5>5Al|4cZY2cGdAT?pd7M43B7L)V$c%~u9>7JEYxc=9MTB5aj;cAfHVwXmj%`P6yWtA0z2dLOX7s=YwecV*z1`=`oXy))yO1Rib#d%BW9*`<C%x!475S=527e&b8nv(Q#zy~h-l`f#-dnJMH8W96lgH^dA2HOWm9azu|Q!IJ-raFd*~H*xag}>P#CjVq<~VHDEU7VxrpSX*&H4&+L#Y!21pqqA&1#yNZqm@p_zbKW|NTaG&9M@Y=%@2*SY^b`Z%P?2ljE=Jb5*_&v=LXiCJJgDTrN#$0HrnkFZG8GvVMp)s^}TGLF0#KHzQ-z>qIfMNkuWpO94_;Z7puxcl>+xw0bk4q8K0UT=+8Zf@;H(`U!?L=vttXOtGuM7vm*yftQC{M@g~2b6|pf3?=ZBshY_d6aMr=X}*7fQU4U=0{uP6?z$v-2oiS<JASfbFI4wx}ur2MpXH09sqwN<1DKg48FvOG)jVJYgJe8ms1;t1|5+m-mEv{Wyy3f2S>P9B4kat_N|4DH>mtEX5<uBPAZpG?}dAznNX1~dgx=H^xI0!e!eJt%+vmD|CIvxBuZBQwwLqBYzl@yEbV2p6c5x!1n@_DA-%7FyQo8(5xMkVTm-nNrv4uSA?vZ95{b)K@~x)_TYuw@Ez5aPDc=i;b>zGqIYKNUY#~UfYcF=8IC0w>Emw>N`<VV-D`67opS}d~4LjWcm+C-{z$tX|pfzhw2Nf0^*305mIQKznL@|QoY%enA$$^rhJ9_SLmqyKpai8+_-08a`^>%y%r#k`#1ck4Rk3ulwMve`+2BD9uc`tFqjE4<vUd_RS{+(atm7e2OS{ydc5m^8i*hr@;^<iL)o}uJ{{~516QeUsC7tQ&9B_8NBb`Q$agW`$;@v|Gg=*}18Q;<wyLxCz_jfeI~NKyQCt<g~S=jr}YaO-q}9Urp|W$TPuSr`E5u?12`tBZ6XT;}9?v*V@VAR`lmqAOdp9$=?zPv$eDr2kV4W_N*Vz--GE=I~a%Kg*EB`v1*-r<Za{j3*UejUUcsa>Vbe21TN=C-a^ni@w!us<4Tl8CpHzhgE0{YtfC1N)MG!;bXa=iz9m}7v@L?7$F{tk6eNlBRG#RftkSKyvfa^0B=q=FlaSRAg{h?R&!Uy@n<kn83@0wl#|mZ#OxEt|87qS!|BNh?XtjbVIn-8`v$c5Y}A~|c+O2m@QwFV8KVVF{JF)&ss!C<qs6<*OHLG62qTIaE?%o=73;N};5Ul>uKyf|n^k$|zQy6sT!&9v0-^lyWIdeI0pp}2yk%wdU1pJSs9I*uqy$`XCIFfIh-7H8<31ciyC25f^__`jq(2K2g#h0|FaO0nBa9S*o4bl0x?(jG_Om)OB??U>O`6jZ2+njA@k)620VBZe`n@gEzTh|vR=B(Jic6^_bj+^Ro=KXa)l{I3X*VD?0n9~#6R9PF?_C+B{T0kLX(xtK2cHk|{g;=BFr&6~(ABW)=E9hB@uQB)r;hnq`~-oWyB!jkJ{G^}9?m{s9gg;g$R_4$1GxhvA)sb16_&^GDeSB>nbd?4*2sS!eL?IqrBA<t|28G8G$8gL2#uM<Jq;X)|7gA{5{{Acup^O~_?T~hdVZi|=_zqK+Mv*?5O6*M$kbZ?QsEu299DDpA%qk+3Z)Tf=8G&2fyCgyIg0<#L^;72ZQ~}W(9LUut@$`oR{Hb>StduigB;2o`G%pWeh(?E&~W2>$%W-}u~nYNjy?1soA4J>^eaFfK!<a!%~%Al?0s-;Q3v5_k?X%+Ir_H!vs~26XNE+_aS)Wktf>(B*UjHwlf(BpKMZ43#tS*Mw4@C($X11)L<?=ht+m81AZ{<G`KJIlx#YaN`c^y7jgeJ)eif0mgd?XBQ6`eYDF_2S|1;<3FOS@;n)l-&3#e@yfC>@rLFG}D%y+gbVdm#h4!DW9S0(#UWgFFa|2W;dh1??s8kAj2ZRk*a#Wf7O_?GNy1Y;ydaC&pu-Fa53FA>h_BDvFMfa@b3$e441aqh>1cGy4k<oqCD(wt}-99L8@Kj=7HF!%KZSh}`;HVX>GZZ?$zrpAhU!%)((m*;+<FEu5Q9iq1H5g5HOt_CU5-=L@%1*xXCTja0j1kMs$d+L#a`7e(DP<ASTFhP|PUZFVDM{j*>C%F;bdNL4KipT7_(w<)>PN%42be-+8uD!524=3LHxzYAGMY8FL7k|r5233?p#v21JB{tsX<enAMx?V+k(kc<%lLU>Zi1wBnk^=Kr7+?&OiA;VGGZKhbVR=n!J3;jv-tSyxMq4vXbfaa^?3cF$-)^(Ct@6SLlAV+uAjcbEvCF%G2>yXVpED%QP4$GECsvWao_Z!3l7n3_yQL+PW8~!^ww?9|(Mj-xPQ_}R7c~fA*y8I?$_TWte)M2%qCInAEPRR<#AS*g&Rhu14wC%-&$!+hmHmD5EHWbfZ>_Iv#;2)Ja;eVczxyG@+)iC*zD=&*>K}vVkWUIo`%NOnZ%RI`rbIc#RRUIfG*dZ<Wh%Z2>7Kp1ymG%f1>7K9y=;MZI`IAA=9vvKKP6w*YG(?p>FSL6hJw#?8ntW8fVCNYM09g+Bg(3GOA@GpneZ%e7|~W;3=%{K^NsR9URwTgzlZe7ecX<qbx4bH8`9bw(wZB69g-#p5urwU*I#tnvxkpEBm&WzbEt9<?u*PIo!6VKBUY55YCpPKf}hs;qTvI{``j*hTKX<zo?!)PdS#<mrD|Y@#5zZU*pJ8Dp!|Ypud{n(y*1>HR+-B)qDY7f*LIR07iviEm2M1p(SpQ+fkicnWn^5<q+EO!dFld8C(XA4GBtBk3?f}!F9g{z&^vO-Nf*i3@CdX_!$TJDcp#vS>uHSlQ#34V&>^xIJiEW~5oic;RBPA{8GruG1=Lzo0GDT>9+^@q#>64EmI^KlG737I$H#`Mh03TG$MYxm3)}JJ*IQl45S`4VBp{zNNKE6>!k`hgp;P|AT#P>e`1-&*F+d)trHzDVQIM3@%YLJvTFO)PTIgNg|6`K*=Ae0{SM05mMVLHrPb)hCd&4vt03!XvNWf5LTQ$)NO{NqpYhB;e0|vEi8&=HJqdQLTi`Xgg3&wBHlQx(p_?ybfA#OODNy8k<l1kw6*7fjEJA70|YvCc;=<XZ~gkX(m59`!}c^6jrFZN?)Jf`*(V?iI6m(ZZliZ?5b#X+=hPR;Z>5Cu5CNzn22E?&*Y_MAJR3UeH2ve|wb76XC=krL+^mxs1!jpd;CTBGm?+!q#b2_(QgI?vf)U8qSy@WYcE5F{XZ0%(b5KAA@jXxvprr3etSsE;RBt+Lo5Xl6vw;~Dypn>+qg)8gX!B~c}19d<);V)j<PRYopx8kPq7K>ALDhhCD0O6(B5<_4JQB}K8<)Ujg6F4pP`Vp5#gGN{CywlX_bl>m0}I|GhJ<wbVTMv40`E+mE&#+uEV6|k)XEr+6G7WuhehGsteXi1xsQAkCnb8FIfVp<tZzTRRnLBbFc@G2d}HjvBE1zbmj?Jp0SrdPUdWEeT*l%P=S0Hxo=O&7J8a-Mp7(IvpH)4(rrlGL2zpU2r^$c471xS*>J5PzO_z4xV|0X+{;j(sTiZ!qX77J*SN1>K8oi|9tBuP5x52~`%sr>t1eLo`z62zc66*WX_0Abx45x&27)cE7X*1wsCj4Ev_EuSP_#>gEuybc*B2R%$n9Bp-4(**HxhdGI6{iXL(M1mSD|D-VvH`>apFD)i$VzJw9;PuuP4bQ+^l04=vEveEZ8P$NG(et>&Ff1f<K^j&{2=Tc%-xK^CXk@`My1futya>*4YG`X|t{9-+coTBU7va2VkF{6{)!)4513^Tfc2xDzjoYmy|FqKY<3lFdtO0RujOMXaw5<np}lI-WyG!3DNBRY#Z2COqYx*6c!bUv-QRI{+`mcTN}d)Tq4Q$C9ajdXbhZ3?U0<l9K{f>$Jnt9rs=?dK1GE>0f+VT#7`?-OyD;b-Dy(y)O>(#=i%%>4_bxLEu#_SG3hAVqMMN5Zhn+#00?zqmT+nX<Ds0f?@a!-s0`$M#=qs9Bse5y9p?wcz3{OQMr~!mA>T7XLh!q?QrCVoEoGi@GihfaYnWsbL<YZNA11W0q`&0Ty}vI{jK<V+g&#?d?5E9x7>u`yd-fRxzFedQYEDgPlPQEpBgasgP-ATw@HIZQivyiOq#!0ktai>tF{sL`H4sVRNC}L)tsVpbd<yP9|_N_pacs)8ADiqN+U98}dZl=0bUG<?oGxS`V;w>s-MIZHA8EG@b-n#IL^9xYzg4!Vz-^(TVs@k#idW%KLbBS=i`_QPH_3u;sv6??AG)ZIQ;q0u@~q21H?$KDv2-5D5jfY;%&c#4rm-QyQ`cd<R}sA1!r(*n?h=>Wa_fB4;FyAo3=eh$o@Aiwhx5VI~Gcpy)>wwBwK;G_0*mFID?z)eH0AbGUe|UVB?Rec%$t*Z*n)*!r*a8ZI;eX~evSP)5Z73au7cx<Pn6?l|p5e)2WRGPIimN8~Rtwz`Bdx+FH9zCC8&P-jlL#0`LnWhX4(go(k!3m2*7=>PoTK^NJz+bMJ=sH*3vhmR2at1A0aI)AfB_SwpWPRZNkovy2TacNtTxC)bGWWQB#G(Q)eQdk7=KJ9tNTms6M0@y4~U|i=<Wp{>BaN8ZGYI+HCkh=G=3~c5@tZSF5O12>dC|OLXD0)f4(vZAV%g|5MHIY3EB&JMYi@Fyk8YV<&$%cR+Sc7O9?PH;MSyhSr+rhl|M>>2J3y>A70cQ-k3!!WHJq&<kKhT5(Bv@NS;=NGh5A;K4HKZ@%G~1mtu2<x0ZkV8#!T~A*C<cAOzR!>#z4l5ndB{t4)&d)BJXXF-6M(b1tEjfAe(Mqa06SIH!t%!0wP6AcflH8d7K1{1O$sx$5FtB`#9Y_lRO{Yg7hjEnS0-u6>@aDkLQ<T8>FNqZ+6%8aC_sVT++cCbWhB@hkjI#6D<H%ly38@1sMjpcKAY#m`R{ykl?Ga&HTvS*@}4V|s&Q=5@LQH8^h2?XMxRNn&G#{oUg|_zeQlg3zV1dDPMEiACB^ISV7{jMeq`WhEmj$VLMl-T;%j%IYJ+ze75uO_Nog{zNgR{Ci=@z{**!Gh48qkIids(Dv`-0+&p(sc!^U@dkM#h2%{TYa3d~1HbN{KIp?_CuJlY!G0;+YmCDX2Tg=FBT8`B8V0UFMqs%~LJhm5zc1zNIK-VX7~(^M~tD+XMFcL(Z20>r9>UN*6-b-Lj!5+H4BuR`<p9{Q+7O5F)*V-y=QVrob_N`?9=lXQ4KL%QWy+IGl9Ll5mOHjEG-@9@amqV6JsagYyiBS!&-HoSd)6&Wh3Nss#@Z#4&}%N1f{3#5IFDboHv#_&Th08S|Pp$_cal9D*`_R^^jpd)W$bd9AQz(}>;IHykm@fF@qC1mC@9Y=Ydsg|<9=|RNNl%BPOtR(_}JCj_9ti()RO!U&uE#7Wq`oj4<N|%gga?Aw%+25+(8pvdTL)BYSDx$W)N<<e27;mHE;lSq^%r%FD#72}zn;6?G2S|4#%Dgb~0_~vp!_#pwq)^cFgxEeRiO+1&f11pe9mn?U(kiGK?mV<rq}yzk3!GFVUX3&tBfm8D>@gyW5vEB+cCRZV|EzMpee=6%Zui`+#M=q-)=(sZ=S02*=*)mJ8nA1jtZM_fyeIX)t1g<hFPOgj!ZZwDWKk6<Ekx;nxwC6v+_;d=)=KQbJsLXf!7{xn6!y@I!5(VW1C0ZHOQz*(IXQ&SMU4@H!q3PX-I!8!G2$T}z8*%T1BJ^M6CBn;mA9Bc>@nfp*m(2MEHmMeZ~HY^#rQn4eIPi}vRAn3{sG`Rf|7f<OAKmO3$hIgB4R*@K4Cq*{(fRA+mUwo!d1W#U{}K-(hjYj@`W5Xw-ud;*va2CkQo&bGQ(dYPWVD!qqi?ALaeQrZQqoA<N~B#bHcj;jz0lSwo+AfZu-BixJCpG#@|2h8u58CX#Y2pi9bFq`6h23bDARF(W2Omv=Uqe^J=j~zShBcr?VliJ76gG?NO=}6lqchK-YsM;~O>`>X=gem52mjmrfnX1<Tuaj^D?~KA}?@f*Uu=eKy;_{T=FUrYvIP^aeAvGkJ%Oh3}e~QEcQ9qWbY^$#6p`URHB$p&ekfeS&%tx4eHWIo=5^lG>sQuE$+Z_d*OP_5}9#CtXonpEeu|28YFt#(sImZCuyO!av~j%m<`i!P^>H>A?%NH>ZkWqLVu+pH)?ste&-=gQ77;RZE`r6v)sa@<ip#D6};gt*L~hqGka1B)~dR)TwPHhoL)yEcelzRc2Zl$Y`8t(mP?Ju;s3Cn*LlX@-F7UewPc7o1BqpNhi`R)yZQo8lY^qCPNuItgL8o85o>#*AWvyI2rNyObRwaQVh<@OX)Cvm5wRYxtfFb7O&i3c0-<+S29@=#X(u5oafZY=Kkx9p<3_Uj8qN2m+%m6QfS@ytn^L_*jp~6|Km+~WSQI$825%%pl9&D;|&=B&er`@Eal0qZ(7|FEQX|n(fYYjilErOKl|n!pU1Ls2&{dOOH+KQ+76v^YqAT3#8i{sN|#g%l#eH{6b`C#R5R|BcTZ%U8aU-PW!}{6_jCb`SsJ1O3_TUKsCL2Bpkm9=)KW>23=R*jE6JkmfgS09Mps7Gdm)*-=p<duq(`RV?kcoEp8%6}Dp}l?YL`~WCdSx=Jczz{e<S^4#Yz~_rP7RC3kf_@X0J@W>+nNk4#%hm@3mq9KcJF{3?a#24{&w?1`J5kV2unIGwsd}?P~xG3`_(Eu!7SS$FEEybO?9RU^ZbzV8|~8R;sp?JE)E)X=Z~eTn|2oHS_W}VF=NSs&PeE+&?J+{NvT^{fTF^C#!2H?ow=*7PCPl2e$^uR|T4Epwk*Rv}~t_2V*YjcX4wpF=>LjfRP6Vv^<s^crET~boCsy_M0gj_RPG<h3*H}&#y3QlS-0Z1TsXujr{tt6&up+T}oidoFi0L|DGC*7XA7ZoSi;o(a)agFMxd|#Ts~vXWBbu+0I^GB;6a3w;9X8!7r~tOGqTv*KYeYCc|+l_zxG``TxJLt58Okn!M;B9y?}Q;I2;2I!ZmxK=WSDco!8UWF%a_ifM0ezdecdO{G*KY4@S25{*JuRG79qt)d1VR^CYSpIDlU<W&4f*3>K&`y<xUlV$|D>7|%TwXK@1il9b7Xkxce7X-4h##>t*VYo;9()L0OLo>5b;U3s<=@tiZ6#|der+IX6_QLQok#YNr*Ks&kEn<@ju*7knjMJQg{24y|*1ln#2(&RL>$pjQ?csh6$|n5-^OXesL8dv%I29{msB*GK3M71d9NdN~vkXQL;Ywq4p9M;ze7_-PQo@9h-6FF_56Yl64OrIRnG)?i4L=MlEdCjJFzelQPDivUK-4jQ)_LOKlPL+J(M?VBSB+tTHV^(e$#{cm-sW9H<kLEj8*-7wP1rOsA0JMB{_Wg=hyTi(P@);OV)~qqEL~lRl}Z(6H0ey2t_tgFOS8<3-ILyA$Xy{Dcl<_Bp06fF^@UfaKZf76<-5G5v+t1AGfh38oPvkq)bV}a;kx-czw1x4Y%dbcOX8l$+U3b9&j?-~zERcWILdxJeM9EWRuOm=#ZK#*RwFeSHVm0+@cgswO~r&5L9WMsX0vj0FdWQ0*DQwYiB%TifIm7v*#;5?i>jn3E*2lc6Ce?@tqTy^58L2;UAfBp!vkXONFCR>&=bF@pQY<D9>U~LhT6zDn2osPzP6;vo){%L92d0kX-h;EFI51w_tmT&4^En#B(XlR;2lQrV{yG9>$>c&2x5>56jJ66`hy7HfYLOP&KRpoBpbSKMu?U>SSmY{pT~>}=o_2hGYUvm;n+x=J{gg1?pwDJR}nj7`oZn@dAPZLAdRNDb0hrO27{P968Y|6|A$wTc{Py@46EV*5|m)8nFEZ_gDt<|*|@7whd}jIh#SF1>9)===f^H9)eZKP**2F;GHXPZzf8pA`V=jh<*I>g258*1r8<I3=HBYjl@IQ295`XiEq`X3(UIAv6qQ;Opmw&Zmk4ICH?kX|beRXx$j+x?chv$qN2YA)CxmO%rr371g6|h3|D>~k^1OVo9B!I)GV22^_&P(QXD%w6f?_TZGX&hn<@(;n1W(I361%+0!@S9tV`Feg8bSsJ#yv}%YELYITLD8Jww7$TLi*vjDrkK<(pmR*mJNcDe&LHLR;^!}b5#oA6Xh49K<upQa=>D;S>z_Mc~*oq+6VbeANo;K1{bCM6F3*w11k?9W|Zi;D}NKp;*nlRLScG%Xgt@QETatSkd2EXN!W!KF{Qz+K)fO)wwQBES0ZfYFz+;HKTv*<9MMvp6U!qIVQC;@n839lL!$iv1m8qb7P!HMCa^0@nIzMat<j(LBLK}<qu_u$ezS8TrZX+E=r0CZC$Td}T2dUR`n8w1=)O=`eu6A>pZ%D;1J8*9J>~^*t59LAp*oxLPK667P#osLQ(yGj{-yol&fw$v(o7(amheGTiqiZjRav9<Op#KiRl{<$(DzU{^q7LWE4sfxGwwwqlw)X+SztoANVaM6AFvqTABs5XgL8R7hVd=Z+X_C&II|gbWbOpd;1(Rcq?_cpwLlh#*swAS6CfonRK+i`@{Ip<dLQ6GrNcpANE6kjW`_yflV;&3<!!~f3?Jz<jxb0Ovh}N=2we(>I9~{Ahs7E`sCqy_pz}_)O!kl~S7O6x9>6m-h+g}^Mds=`^af<T>3C)8lW8${kFzTDOgy3u$eZk`6KM>(WWWjpsP+liceum5NDMNH#v53n&)V=tKJ<W+T$ORkul7l$2L#C+jPIPyIYXiuuJ&sAkVyDmnA$gvujCkY2kvN91Ec?%DsytJ7JOQNWTJCd%x2U%MKw-_topDm(jflqJbsbHxQ45UfH<7j@g2^<)rKwAIvKcvJu36x&}?BXb_|_Y5r8Inl}7`rNyf{cu4Wg&O92>ku&gX6W*P%<2|uT7B5?{f1Sxt3pyLb=Y#PPJdv1DkEd#@C#dd*>OXN}$0q3=R=g^qrtp;O)3n{L?1ICZY#7=4Oua}G5_hkG7%Hw4bkLJzg<vVq^>G)P>SSBl2ToaN@FT>Qz%%iovE+%@WyB$0!&SYEb`B7=YQxi*bo<X+{<>Y6NqIwho<N0B?zaM#8s~5<{T<iBGB%jdK$xbto?TZEjAd5zlsO6m*Z964ZOfO18R~HEVm&tHv*#q^C&PyGs_s5JrU|k#!%x@gj9}|FDyoIJw1Gm-sPLIcKxGU&e-=+l94Tdd8reAD%-AS`}#*ffe@YX{gc(JzGI?Z8*FI^oEnNe3w?&W_mn`*85c<@x^1LZl*DQ=wu29%ZtP>w~fwIDA~&`slU`j~OeWT*+a;0nRzgO2@z9s$e*h&Wj>$6SI07WajWJ%nm~IM2jT??}bZ154P_O0;9WL@t*GiQFF+_nEBbtT*BiRQ4Ta&q(r7wKakCP-E{Y05TY>l>~>&Whsb!Spal$%qIHd04O#d4~U$O{X4QTtcE}ugvg{M47<gFt(G4``qsgFMQA;ZPcLP~WE3OYFfx^bxc{llFz6lhZcH|{>(6ojl>CGQdHr|OXe0f^9GxO~xwYDsQ!ZZV{+IPiFv4xzF2Ibk*6j>ja3=^ox@<nz+oWzq7*u=Cx);G|T#na)nrC)>0qNIuH3&xm4YKv!$Y7xQ+UV|rza^Ot<(_S%h`kI;#()5H-MRu#-6OPlg!yPSU-LxM(jKC)f2-9R4#f1p>6njlYXQ@<p-ot{K8?uYHY4KnBkYz`D=~k*cGIwEy%zkzwusnJgNwf5mH+tGtvLGb%~4il%a&<1@Sa%myDUgVZSBzNz{Z{>rv*C=)Qc+4anCz(OVP5=dqt$`b*?I{JfrBfM=Wb!_aerim!B5{R{aIR#i+DEt#JwzN6T|Loq!V+!1`3XE!a)LnST<6Ko+RiTPT@C)?Wb`KZv{{StlT>vLta9fR#yt5BcIkl64DED|=WneS7fcD!id&NnHWCLN2=NC?+lK+8IQB5$(S}PbM>Q#kEHdZb}gzPS`*g1X!?@{Aut8Gt#6VfuC{|FaQR`t@_eh5;2ACYvPV`D8PP_{cJ;o9V6H)MDv86s^^NyTB}+#XnjUyTk)3Yp^*470~STzHv<p=Hrcamu-%<A(X4Y85{fqKNU`O3AJi2K8TV#3$C}+V*MbN*kR~D6NT>iKd^@KJ$!9BMtr4v{=|UHQt5qAr1cs>kED{7N;q;9~cv5c(-mx8|dMBA^*RT(!htsmD?v!D%o;`nL(hZnjp3JICf95&pP(SSQdrj6_ZH7mwVo*uK^0{eGPEci6(R<ZjU&D6)Q%^@=0N?~UaM$j$DJAhS8N@;HoXavhGtSYE;7BmK;v|~AuV~tg>!~h!CYG+Bel91c7OZ+x!$V^ZWU&D>vX8TrEhykM2_#r$`WVT#NuKBgk8{|S?prm-WoXKUr=PY_al4opcK(*-&<`$Q69PFf?0+~uu7`=RGrk)Z!J3>&1mNF_mOBs-0e@_6xWa8SX6)nwpaZzw$>`a<8$t%E>xc+$+nIr1TygBwZy#mplC}O%{{KSU$X`{u5fvCiR#W4ymFoUJ-DIF(4_Ohk>dHaREpes7C4IP#WaBq9^on9z;{OVq(%=&AWh_WQ`T#&+-#)x6B6K**+Vr$t=9hvq$C(gYYixjnY~53NFqrc8oP5{<aovOBBM?1z3Nb{;Rn7=%sQDKB7Q-@}3=CKaJzk!(0(Wn0x#vIcoSzWl+v74N!&_fO96lUvoUlZ&6FeHGi%vpOt85ro=%L*NCQ{%0b80ULl~Ny#fqtVrJ&qm|t`DhZqqE|=0Q#R;QPtd==H(QNySP<hfR&7gX^-tPmDi~!mDf=BkgIYCqR2GAVr<AOeqX{&Bin$)*!k&@@|sR{!y{fkyci+Ft6Q1)c!M%I1T$Mc7)I-o$oTY#oAkbz(JmjW1}BLGWLMSG*wB=1?y2MLN3RhrxQ2O#iIQ(&fbYSRrDG_JpDGzWdg{1I=Yb2DrxQ*?Ur*K{9cRpe>lQ<7ZB4L2O$mhl(H)t6EeTL7n_+Wov)TAQ_)!&#=TT#5iqMOak+E@w^=ZfmDbP)@?nA((EYbv8_OnDAJFuDz+Gr?rel5jl98svwh~0hN#@q7PUIECK12Q!P+gl(L1{w58bH>c*dOUu&xFx}+)?CYfUqv082_mZ){oY;d?ywGYr`AQG&kv>p{0!7vjdG3z02i#G)Gs+j#<tM<P+qAUg4_y<f^~;t?$`q#yM^Jlomd=gB&QFirG&RE6*Ij&#Q+ySyr6X=OQ|wx|A&nwicD}1#h{FGNr4|=5QO{&QINs~CjO_?xmBi??vcOK^+=aqWan)r4Go_s1gC$AmB?hpzlh=oZ<pvojmaaY4d9YKY4m<mwkAeB*U^a50Uou|D>5^F2Hdm$U+x8Ig4Hm=PTF7>9~u?;9OC(_J%}9ZHPYea+;ob#`T3G>oyGf#5T5n4GQrZJ-w<nw*p^372UQ8I6*p2Krx+j$nM*T~Wq=0CGxw06<5K8u6F}M?qev;J521Dg4A33FaI_)TEU|R<3QU4_&}b#u#=39z+ch<zT6_AcGD62Rx#F9bb~32M9BsEX3b`7<OD?@i4|O(oLq=(nj}2X^Hn7j@b+ETpI4(T(Qy?vs^4E>sM5P4Gn%s$rUYI(;-mVpNLW6&mFhL<JwM3E>T~ib)={~~153<Vzks_lJ-vWJ7D^2`&5JVHpR`)~Gq=<t+*dB{-2m~~H;?0_1VU1Qv=NfyA`YpgE1ax5X>^tn)8`@?6dysuef$hq!g6|2ITNO_FIULb|&7}PfG4`<=ITxQx_^=*eJK5&_1rT*keSii@x`)?EE#V4)$tEKS2oVD&!~k%SGPRiPI!hQDEmug4Kd(X3vDy|)=Yp(4N`A^Br}R;>q;KUZMZi6V_iu*?>H}>~M(QH36<U-ex@WWN(c%g#Km=wg>IGn>xon9z-O5n^TTYd@GGar;+MY%MRR;QD#*l#t>*-l%V693f7R7&gfp0F<gQ?JJl`_YJAK4knQsR|N-00G1=g)jmmfaOvN&b#h!%THUevX1XfqT*q`&R}NRRvA&ZaDZ+awLLM3YLht;!)`4B%KXs=ucmzF9)C&&Hr=K2{3KeU%*`>XH{>F@oWLjko%8ZQzoSkaNAc@k!^8bu~Q&rV4n}!R&~przT2=}ckv602SiP;oo_B)wKV}!FsyH1M7kebvu>@g)D7P(aFl-AsQJvPr*E)CR(;!Q^lBoH1r6m=K2V~hPNF0{=1xHLEJhH12p3AztD&?GkAmYDyF03X`enBB+N9?yN6R)M(oDo{M*d-c`s$zwT~>eMZZZJMcjE41qv}LNH1TP>7YG26<jb4U<qO3|*NK;5i48*77kZ{V2!I6;^dZ-rR967tf`fuZ9;1SY#7o_W5BF5~@HlQ-#Xg7j`*nq!KD%*2!ZEb?>RMOArri>1Ko*y+`Gb1Jt5kexH5+a{AbzAUVUt(d?|68sdK!@rX^)%9{}%V;S+a;|=R@I&0QLC*Xmy+-Q9BK1r>k|McM5gqwH7^x8zunKjou$=Oh&$~s}yJCCgD(ETwj?FOCc~6fz0ZSZzG{4ayI^$Au{5bn_E8od5o|U)^;;=1x*$GmF$DJSav|$mshh)drUTlXiTK87_STZm7T;%VM5V|jVUC$XEj+Xgub;g+*RoAjEiNs*Q`4y+xe+tVTh?yDTrnF!FiRZiISKce49BIE5^nuKgXQaY1?I=@CG#2e(c1_YMJT?ut1}GV36GYmdp9m>7O$2kO-}(s1pKq{mMpe<D`aKdCQB2mXxF57DW|AHeU~aw&z^5ZvL-Hl!|-WPe#-gl#R|nsKPgZH1UcPq9*+V>k8dN37H;|t12{eh8g!IWM7uVJg*$k9U6nr&o1zHu~LVe$$^&}Wm->7S9i~@B5&*2^Cy%2ArBudsbBeXjaBQTt`Q!i3J3!H*$IV?3Q_9vFR&22;CQ1qiG($Fi@vUN6WgM+^{DQ22p57CWeZo9Ia*bx#KN>noA?BXJo{%uE_TD6w(&TW;4;3TZvM2}csvx9U~tDEz@1az&hNzu>57fha!(9bS;4AA*R>u_XmvWe;?8NQm{yrLkd@sQxb$3LVib8PRBabM=(%U<%}B3#^I{>M{wXRBW{%3L?OQHcOf^I-R4>h?APIJkPxT%eb#M_h*;VvrAd-%Hp*2!Dh37*Y!e()(GeQJ1!&55lm!Q)E8i(>|Rru0+dtLx&%JM*bcLpM(PmBsu+&0^~F&xpRB1e<UcnAp6;4_vQM-Hk{JxI&<UfA-lrs%)r2fXL<^SABtxB9&N>CBhky#MkG>do*L4-E>*UH4yoT=96fSU<qKX<d($A3&}5&aV&ipDeIw2~y9VBktrCZ~4v30MV+gtk@Q$T5FPL%6hE2VDqSRt4H3d6O&5sTib9Y#kIaTOy+qr1yWH2x*{dKdd+Mxc@zzOkDYvWiWxHhT`wPJQ}<7q`Tm)b0(VNVigB|abl_+Yt{4qk$n%7YEM;e0mkCsqhR10IHy5o#J!&|!i&QUKFhLUpZk0PBs`r`RJF4oFdzlr$jZ3^f1y&6dp*^;p9AXtB`#zKo)a8)p+^=RzO{wYea`Tz#?t+5_H$8eWs}qBXO=c!61PP9z-Alzf8o~*CDR)B>b@ZA#HQY6l`3T*T`7}XaK%vr=&@HiVtyY9oc58Z5twco!uF7{doN3XEmyQ55?NG6!0=_mh3QJd+@CsTbJ}Cf@p-3NW!o$qLB?wfKb}VL!bwINzfeX~Wb63o}&B9*cd*osWffK?Zx9`Ec2<R=0Cn^B`x-Z?6g+;0z%{P-!8TTkDHlTku(2S2=(k;}6A<k5Q=wavGE!V4xT(G=@prkIChf6Tm312`M;+YHnCjl0QokbD=wKT>{+lx$FGWQBDb6Oi)FhE-?=f0#}*(bPEM&wpG;Fd|!76*q7YPFd|?LY`2@SI~9uGS=3qt#JPA4c&NrbBd3E7r`|cl{#N&f{(KQ{m*Xwe$<hBzg7+j7Bha5=?SmG*@YePn|u$W3>+erJGfY<u(Io^OP;!$tl%VGpm@$cMft@zZ*`Iyl{>nBxxyS>D((gW2L?1O>B(pPVywzAHWHs---VzgNt%;SS@-yhW#AFX!7+q9RVCqL;`~p09kVb;*zf%nBH+OFU~;-=WETyvJ?_Yi2%wEpej)W7|@p8(qiWyj`AV)0^sV8+WFK;mwtldPYTkz+uHXx%k*+Ak@L#p4o$kgd`50*(TtmT7sSBnNh03s>;=9n>xP;^n>Etxf2*HXe$IG2lo<zxxB@{ya*{WY;{aM~7pZP|2}TyLpDz?vdRNnhF2Nmg6OD;h<!z`a(LT0}vYV(%YN{30^rjSNO^Q22EFa@OCI7~A6UkT-Q@wphRKcsE8fU>NDRT07@Dyc~3R(3|t>hMw>?FlF$rG-ier#2gEqhRkQyF{`eMuE4#3_UrD8>zN&hkt@Q7)=j-Y;q`@NTqVAZg(oHsUp@tU09!4g`%gdaxHZy@XMr6o><vMwd5BKbv9;wLhZs3Qs6<2!sHH#n7C{d1`N%=Bf?2us4`%z?tBnH9&1A)y9A}-@pc~K;`0*R%hL(ZiUfWTcdNaK>ilm3S8llT|Wub#k$uN5RW0QFpg`&DeL3_HC1)y9Z~wub*I<GNsTd;fqb!uHVUH3OGQt+e@_sl%F>P(bUfC<=ex6m=hsCLEldup&v(I(jn>ijC}N`*EZ$=vhvTmdj=_w~y;@KnZ|sLOq56`YrV`|*Y;?ks&!af>^pToGb3I8qw6~!ZO5CG;I|0d-56y*DG&&rNhT8QY#7mp})@Yt@BXPVv>RxNW=5rS@Ze5v9B%Oo$Z@M-mE%?qnZ&_;CJlT625o8Jy;I7Dhyf)tek{5zTR}UX#(UAEmkbGwUe|3P}NK*s%kRQIilIL%T)FPrD^j!VrvP(qjc)3$fZI_I4aPENHeqHsazTXWA=QEeWz8D@YW5;Y)b%gjKf}pO^Rq(3_{oBKxI@_Ta$(1ra+Mz2){ndzG^#h0g73zXhJgy6buQINcL_1&Gc50}WKFO)HcosI}rCTFhfmlD_foYl6y$3E)qC8hBG*x<{6(%ZpS7<;8j8jYpL@RZux7-CM(KP?|kB}E2N`P}6Ien5fSA6p3tSk+)I#^t#QAr@z3&tkddG`mUjg1T#QHd0-6FxQR6GvWK3}OO(Hg)Sy2DK#h)Mh5<bGe+H0St74=2)4I><WsH67D9csJM?)mlYzG{e79kh+%t^s!i2hGPEYLlwyi`iVVoLho_lZ_jFRTz7)hP%!uuC?o*tT{Opjw04AMbRZtYc50YKRfHAR8%HEmDiAtyE9@S$18+Ulx5OcCCHQ{S5YLQN5T5L465HkS^^MUgB&vno4MzAX#BNaiIv!)iNxFZ5Xty)3L_6*CnWp#|idLmzPa&T~9RKh<EuK!gp&QvgkgjEizrQ(G&LGah&%p+ZMMU|K_hk#>DS@xeoSJCT49XDcA1Nd<5LjE`yVn=#XbwiU9kh$e4z3&nLaY;Qnx4AnW$7ZK-Kp*-$HpGWPm4^m{HN{Q3oN~%<j-r5VGx-;?W$H3*ryNiw*tf0FPQJS)XjmP4p;Z(+8F(HBs}`Mtz-BQ&?UAIitgo(zQ-vzyV-?w}Y^1}FIoZ#k(j-9Lk87p_mKJYe=QE*d5Z<u_xmbb*5AkIbY!}Ab9Y?bAB^*a9;S0*Px*+>6rT~zx48}**S_QCwXbo}kt|`*!;$TG@3TSxpo5t~Z)K`AE`3nYkwY#Lac3+0H5yb5rM(OE31G*U#BHMgR6dMgAa%!cQ_N7+H97n#Mj?lTac<gHS!Nwk}ZSdIv-FrAQ9{U`W9v5+|T&FRu&S4Zgms<AFV^vKxMw}I^sO7_rGbU0n`8?U+&7kaOO|i6)7Gs6C>!5-rA)XPuNJy*_6o;fGPGztuVD|e!`E=2iCMpD>J9XUw9${QaH`fNmjBBYT&g5S)=b8cNsD@nyf8}OdP?{kB>LmliJ!X9Fqzs^RRA{{o`T<SXj%*V*50j)xx`5T!H~IqK+qXE7p)r2^NZi4;ByUsONsxDT)>O{O42q%kSpo3pWQ~2q-BskZCJU)r{BJYN7oi&QN2LcxT1-D(_>b?L{(N6A11#nNs&3>IKJc=p4a~rE*qL%F{EXkZzRo9dn3eE(HM6O;;@8qzcmW4avB`)YnZjpq0J6I`Z7!2o_N2VB92SQMiwXfv0Ym{G0k0cDzc_bax<9X^%(E7jbu{#bqtS&)(U4@B1AT0uSbTk~8Wj!OL&Czf!d;NX+@FdshdR|XH`Sp#(<psKRi#zirge+}K?*r`Nte_engua0Eg=JmXs*U_pH5SLRQdsRiNY0W+!$O`DUJ?5xWekXh(sY2qL6daKcBu@t~FwXOSxG}-{+9VLq_a$SwdKP5nWaS{D2-N38<8wpv~hp3A><9_4J#nR=7u)%1Y_wKnkWpdcjO4%Z2YX;+TumU;~{ax}&}|vZ}TfEe6#zD&1JdRo}jSs}?DsU}U6eu7oANN|goudfW-`<rrbT9OxIWb#cpF*kXe5#nxk5Wn2o~jf~iID3R5-Z}+8Pb``7e6>{#1JR>HlI3sDxy08zbvmV(#HGS$>xg`{(6d(-UaaLC=PBspv<nFCu?n`=%vvIn&`3lqP%SdJI{EIJZ7#ti;g^99zVJ|&@<Fl#zOPw^5LXc~ulA%8gTXk-v+)T<JcP|vpUAlnD*?gcbYz`TzI2F&2Thq_`$q@W`LnW5eR9$awwyP#%@!1&avM7N3qhA;bGhL>az&;;!(31LzT{AN&3=4@WUx?5hD-~}Z93mx_>KKRlgVyEoY|BWF7OF~B?0u@Xx5;nnA;$^k8cCy$Efz|6yLe==RgG?ooKC6ksu^3ULG|f$iJY*LRQJ8EnVAw6Q7H5gZ7kEVa*<L_P%jV5uocUtSR{&BEF2pq%cWTsrdg#Xa3I7tR5@%$*9c+bS~Q$?KeQ}1mg;T<+%ATho#P9WmoE>cFQauROE}lp+Umc2YAb9TO9h$9o)Ltz5bMG%(IvkB5Gdh%cZZgBZ%tPy9OZRUKy}`At^@K(`<hz#utEn8ItDIW&?Z>uRo3|^r8HJ6sn7QbqkN|}zE`K6QO@`FLuxh)csM2pTp*M+zDJ!-YU|sE@ck`()xScK8xlSk>vUP4PTNmke3x#2ew8m;O5db)!uR;7{LcIk89_=EponZFP>k>YW~{Iwg_O=&E&W$5oYC4^rJXTaXj@wPq<kA^mC~cE@7BF`K>US`+40%;amuD&r}P(VQ|Z;=bNe8bA0wm<;vLKBaAHEjIVnI=61DiheQ4>V(%*v*{pXu9MoQm%3#ELtYy4W_tFJnA_qVpnmv7d84_^lIACe(PwxFY8f|4LZsW0ChLin$KwRS>SZLJYH{Ez<;_LL6oqtnLflXiR?<Fq!;={CZ486nT9x~0XXXE<U4n1tgh?!IAeX@HG1^-%m8tIg)0T}Br3#raZR$Z7H6#dhfK8-Dh(=ikH0u~1d|QhvQ7y5g75-*Xa{7nmCTFbxDq5}24I$P^p^Aw3{Hz^s0<-ybtoH<3)PW03-vWqN2b^>Y<sv<hEz=ge@F{QSE2t?gvubvVBFWa<-E!mv{`00fv!7j&ESv%WcCz{jT09k$0Te!q3AKlKH4^y55x!b+SB5hP4#9*>K7e$$wNf=*j5IvZ9EOT(WUPUy^C-M{Z<olFwsFMKy+d1Mw@@LA0wPk}@zzOM7Cq=LB|&3zAY9OYVOB$Q&%rg@A+J)s2Xp=mN&NCU7z1<<ZmT?i`-VNRX?4*4b67E_rz{2vtCaBc(wCdUrKC%_77bVu0c37z6y(DB$hBa}Yv$F~oD43$-=^jSC0i~s<T00aqhFaR7lI3AG+<neGgOtOHFAJpN75{ZvQ2t#&=Gz<%2G=eh{afld5z`%il5;g^`#j2bN@-S{0o&U)>6>~Rp94$l2*|{~Etiu$Z@B0@MXz*mmgVlPNi^sOW9CD!@fRVnO?WHT|`}|Nlbfi`fRiNar&$7!5+zVoEtyv#%lMt1ura~Pb)S=C=sn!{qf6yh%(Eu-kF=0mSTE`_gv769>ysn8ls+U0HW6(Lt6=nDAlA)8ELHR4S3K!51;2~gat(dgozXhL8_Slu}ILHB|<|~={Yz4xedYImcBsS0B-5V4?F<^TC(%&7fK}=p=h=4%M#su(p5b_)B+R^h?<a1k?7rCjLj=l{%XpPH^`YN1*o3wKG7|xplr*O|(!;NxDD@63X(c`Iw)%uX<z{R2mwbrb;^qCZxv(r{bM`D!mV+P9i3XbMhfEpH6r#}3X++JlTW=a;iW_#Q-b;olof&Tkfk{F*15gklIrylo*@{E8SwZbTQN*v8?+Q><&_G|49R>4dk1#)3onC1+v@Xn0lK!wx_&x-Rf&lAFIQ5Z+xgp&&M1Xz_a>!tOgh6KX9V55brjvQJ*jqa3Bf56;ZZReyY$*715h4U*cw-dw9sp9ufz=Nbdx$gIpMZdcx$PD#|iCrjo_wo@8blw39ckB7Dk5NjO4s_|0+E>tVQ+W<_G$kbq3ffW|CEVUm8lx)7n9vs>%n2xHzR9BFecyE{(^WxWNrcyGb=K(v7K>|)a>qmKxS@kS2*kLeG^2;_U%_0s%ehisPt11ncFa%9K!u<c<C~++kl_CG<rDp&A(n7@4w;n6jOuxB+++JdH(^D~OnYn?gj~mfp@i1Q3f%Yb#A_KbKttjGGYLY?+}TjbdCX8akds96KFX-&!G|QL9x5Ni6Dy33u2|8F;QP3g=*@m>Ob<nsJn79)rZfNv*BM14FgxNs*Qk1d#Q_z=JdvobXSM)NCJCq)zl^-`HrGh(pu^zXRv0ybNZp=3(oJ_Y-H%B>9*+PczG(uS?*ueL`yOdA?1{{$12w1K*Xy76V}yUtmhP+|QOV4~><XWZ1l=WDEwS23nWWT6!BoFl;U3MK)RA~sBK!M6#?L)_ngQp`o9GJR25Y2uFf6XH^KzW<YH7%rZ3RhKMy-)IG`dYHrTEFE^CEX?r-H=@ra+bcb&LsgpN<K#Kg?b-?pdK=OA><XyivtIf%X=FA5=?J147bNMOggSPt{$fF+M%<n?wcu8qyQcdCES6I)B;v{wTfBSR87s><;P3*4wo5`k_(I#jokgPt}#?tcyxU3UV%kpL=^Cx?gVO&@H<G77&8dLV)%N!qRkh5TOJF1X2iM+AC%a0~2O=qk?C5>{u!SQYsO>YTK*|q;=~ZS+$EbL=gyCT~k05Esi=C1O^S<!GjVzk^NOliMjdH!y0i&mzrg%L=|V6jV3U3?6~iW0KSViz5G-6-Czox+4@z%fiY!}-<*FFGh85SngrW+fY}P<KjVJhZuT!X>w&6tn#zhV{sd65&!5avZXIj6JY$+)2~axq+4^O6;EA0jgAnY&Pv$GZayFrg;4R_lm>{!?+SKK5wuUVr2Z^vJ%1Z@0HcZ!quMHXKVgpRL!8_@X4GD3}^!p}|#>LNDZh=OQ7I+75XJi(5ppd~&l>eXNIROX36Tb-GKu1$y%b7BG{+I=%EA0|5@8P~uN`orJu-Cu@#Bv6{%R93jKQ82;-hAL86-~b~<j06`wr}H#`@r6PJ_zG@XeK6Yj$(WQ%8+bITM~se(c2SPH91gV@03;RdmDowo53VWMlnJz3_2?36x_QP%V%W>k$}|{SVI92JW%D@PyXP}Yx0(e==^?QeVQY3Buz5p7g>Y~G*X+5oE#&4Hg4==pQ&1PX%(-pwS18mnDUYZ{+JO{xd3sFk!UkE>7*r%KowO~7~FX*QTPG;lBCJM|1B%3h%6;9u=YRBzNC+N+6%S3MJi3wq$l}7U!6~D!p<+PTK<RKYbjB?wP>swAk{p&D%+5B;n>8OKo!og-AKA_t`~y64b)3XaA?FNQ6y}R=Fvg5FJ1fJUtLzz54k;JbC-cT#IFY_Jf9-+JwnE|QkWw#h*|n%%O-+;fr8{FhkQbzZ~!$uY&Yfyf3Ug6YQTCEyhHv#R#=i@)|?Bl=5cl$s2Al?J=)SLr>&U^Z8c>602W*|oKR(}w>Q(YO(b<zG|uP#Tr=Y%Z-jRX;4+#s7#JE^@*b1OYcg0In@cJ0Qz%@NWOSt`W4mk~{eXWXp~f{_kdyDp(baWuGd(4_t#7K>Tx=;7L~{k2$5nDZvuRX@(^4{z%&kcq6sLoEQ2Rx0T)09=ZI8FqqjxLliH5P+$+6PRxMceSrnQ#cW07TPWBpBM`YseIA1pgYJY!e)`82)3(zH^WwHGra0Ob)QXtEf`hHZ7T8Xkht<7>r0>9DNyE`|ZHfLkwR!cSykegaw*W=v^y?b#_yzdI|q-?LaY?*+XYbM>f9p;3Uzn#Q|!an@KQzM*X`UdZM}+0`76l9{!c2yUaBCD&AHMcz1PAW&-`frC;$HLXx3iJu3R!K()kg3bMyN8D_9gQjTUaorFN`~zDdlX4liTj@LVsTB{E<##^yCaa61ZF=)hxQxO}WgPD*0Bm~rW@hj;og!C*K^me9AG7|?O(B*PRw|*(TIK?5MRjzMRh?0Fr7R)89!=AWW(`$XI#i$cd53`H<&v~Wyl0819F<*bx=^k4tMS-S?TweH?#dI@oH{D1VOkZyyA6k3WnppOL&nqMu|6BQi}wPpQZ?`sjIcyuI<zlOR5`si#MCd}tcm*)IF$-|wS^iy^^2j-ix%oZ4I!Lo{Lg{wb%ICy_uV23QIe*M+-1r2spc3>N&7p&s5ug}59>AT^NI>0ku)GoLurN7ORtaKid_5nH-6N`E?g|!_Ej|{y?8W+b2~R(wMoQi#WQ-Yj9x>%AneVV;c(3#x+;2E)5`&9WQZ=|A!kf-C7|~>p;z-%sGliQkFb9c!Zw4!Mng;Q|IvftHEooD@8BeF*891BJ383SMM64_1eOT7y$3mwy9&1W-dTZ0vus+E$pNwSLoE<(fseX2Z4)`tI$MU{I@iM-QN4byx(*=}8an#3Qc=+7Ed*^EpAKYwDZoal+NN)*_|n9n8vl9(IVQE5>(I^LZ&vKwrCvcUAFv*p&r?ys3{lo!=s>nU#S|-LG`i%>j)`)^qh-l2?IA-o9#&~?Lh<?lA%#Sf$%-nKqd9-$L8L~I*dV~A?p*np)Bt{^itb2~rfPQ6dH4Xd$g~eOhFMvgZ0{6Y4xTrq2e%BYB3sXQ1hAA6HHcBcjms>t17qoHoLAxn4XrKSfvAU*nw8WljfGi8SKcEwGU73)Ih>@Bt^e!qX}}9Mj);m4XU~S;b~{2j6j5U`_{f#szB+XI&OX|w72gaAuXZQ0-khik{$b=UQ>jUb3^k>4j+fy(aHVwH4%6QzKyAww?%jjo^6qY?E9g3jA2Dp(nE_T_0{s8hc7ab+X(aE6^XEl~TKG<y2n`(A(H5w#on%nXD-6?maytq6)uCU1JrApfESJ5BG)i&nK74@KDamkR0t^UZ5P?4uN>@#(=3=AuRd<u{Er3k6`Kqxn0E+$g;0}QjaL$*dnEG3uiSCrOH1tx|A0}&3aKJCBF9;k?4#U9bHQbWZN$@6?J6GK)K3i|E03#Zv=vaMaCbGOKGY?Ivkyy-Pb$NmKW~saBHjDd1?nXT1jdP{7K1?Nm%=T*?dseej+={{wMqD9p^Aou*UlT@_iZq74AdohP60Cw@@W#cT<yUPX$MW9QGd_455O8CHjeXA`ULO%~Q|qg5|15FSk=3ub(_a1h^%<;dK_ZUVsOGoe;{6OxNTs5GaBiwiNvsyy@=9R-+h_qQ=JFwHL<r#p=4aNCj;2~!brvTH-cFDYazp9~yWb@S6kOE2>{?j0e(6U{mdDPwT%{ds$me*zv<vKTqh|m=3(^uoB4FE4vFBni@P0Nk<stV)<)<*fPUdCPJ4bIRNPw}3oXXyyXd<I<JQ3=V8!pWqSC~2S$m2m&d5iaJKdPtvs|ruoKI#1$ux=qs2;rDI*cArYqc=YFf((nz@6r`g1*7V7{$0WP3Jja%vKqNh7?XV3;Ieb$eZS8ATAFkUG0FHkP#oH;{}ZWVs}iOl8!Gv;DpQY%QGV8CQRB6XuXtR5RWkR|ztFQD7UPZS3xB<X)W=vQ*Zt$IUx%#D+w`*Z+$dUqnF)PXKV+AR$50088YO!~T>pU{SVjPn(RZ|jzD#$!zO`J^C&MW?r{t(tqr|pnYFPjU8Tgl*r}~@{0iWC&3{TKlGp)gNU#5GWfitNUOr-VNjPAX9ewK~ETAxy0SdEHcT+^&Ba9CR0kzu75Gda15^18A5z>^C!GdmcOy$<KT%hjIVgb_>kO0%{VW0H-lgtg3678KkpzW^uQlW3yyt^@*Wdn>m;X#a${8Kacy$^OFP^iz<cu8M}TH(MN~aVnNhOnc<KOR$1{XD9Y%{qev0lzimt4lVx8F~n!^e#!I$WHoNGxslCuxe}1=;t6dg;L55?8sl@S#SZT#%JdSf^qROsSY;aXGM#3*e5hhs*>vov*}TRYTlvN8BnZxD9eV|H4*s(XUl97qv0ep*(Opf6-UUl5;K66mc$Cj|E14#ltgVe%FAA2pWz3rQh7v=gx2970Q>rLX`TMTr0+G=0F$2v-X#uL=OZW0H6Lz`Jt`fT{MjMdPL20m-)7B(M;^9C5`50vzEg7%lV{X92$I`~5zxuH);8yRFNw0f1VUlioQ<K@A{#>^19`kfi`SP1mVJ_F0k)83%m@n2}<rq&B0s-!So55kI##&kWbg^k=FB{@VRA!Z{sm??Joa5N**mKz{R;QC?ZuaT<6*`4Rc0I&1Mqlo&ov{A+J5ypsY>3XV8Mw{>QF6))JOFpn+r8OS2n-{xjIsxyWq^1a0==w7e^#Vv1_8_?m>IK8AxqGwv>l!stNxZtp1D!OK)KAK7%U`XF4d+}xdVc%cg8>5fGDlu+s(g9`B$hKVLg74E%m>ed4ik(25}`EL0B_*Vr-~xac7pv)9@PSKVq>AuT67q?aiv<*W>tJIgg#l;7ls1D<0%pZB|fl#&joZn|ZZIJ8p#4Ffgg<ED0(}q=`Am=nW?^PL*jnDsV#2=9=82jf{I=;F=J{U>E4q6!a}TBtwuG)eTNw99dk4k*&a&OjARVKSJ?OQ;q7WU8@L<dHds3d|k_Aa{B1Z!9Zf?wUs-D`<|etN?4!7s1FtAv5}1DtUvhSePkH~M9Od}Wo77!o^NWAoR{=s-|`9!C4>M3H=K3JakC3ZQT6BVBjB`_P3Tskznl1~U8W%tPEUqc`3A0rEy~nclF}B8KJN{RPO)TJ8<yhST1{oUK|g`M>&4=CxkkL1lciyN9uhIf+8gfvRG*)mNZlnhL=6k2vaRPB<JWvn5txm8iTA$otO%9lx#ia9akc>oJj9*{z~dqLpd$~D1aj3}qI4^RKi?G)kg7mV9CuOZXfE#?2$YuHE^R54X?Vv{>XOZ>i4*)jB!cY32@5(Y+$u`Ud}-WDTxwlc;sTmsk`8D5Q44{tdd)f&eVb|tB)sqx({$wGu2b0DrTOx=f>AN=dfPx-HRpAz9h3msieRErDxeUYzZml-f0clBD69~QgaRejP{c)WNk)E`I|V~ss^SkLzOT&<HPF8KW;ARvn4AS8>*ssWmTd<5tDg}pUmMV1Fxj+j(H>C0CJ&9mYQ2|Ke-_aF5ys|GyU81Zgaw>{<-ISOjOQh`pO^ZFD2YrDu;>)Y8+IVZ%~<xeQ(M6$!pXnMWh$l60;zyBhFKW57gIINR_5aBbBmS97>hO9v*rP<|H-_`oW^fKn01IDI|^zjMfneK+zsu+ZT8={&jADHiKFd+bc5)yPQxtKP1xUYO(Ou!OlSv~7<C?qN^{@l6xOFr;0|t0YaBK0@DHFe06Fdsj<X0{=xCaN$8ftp?`VL7@CJqSADACJYEFp*T0SyDuRy=<&?K>YJ_s5%rP9Efa3F!B`paXQJ8WA)<frXTHifXkV)!-3tQBuT#(Y%HFHv}B<Err-5+tHH)P+`{GDse4F`y*my=pm8LIGR|y~p$n7_~a3Fwd-CCRzKG+FU#_INBh6X9r%;AU$NnAO<{$qhr?1G262)_X&BD2dA(nc6T2(C(_>|fT<8ixkZuvps}66%DA9;+6DZ(Mu!HOyeKm|WA-I03-P+!;%hfpNvI4cMnDJWkaYimug^Av{*C?C{ZEK(;agIM*+Ed^Nfs|)s832<p<8wJ*kausjW$)TCWN}*LBTpz?(+R+?>4KxM!dsh35WO&nf!7)csg2ju@<TAU3g;|TLA`)XXlG(#x(acdbN~8Zw$Tyq+6n(JQ{oZ@*y<1j<8|6S&bc4EItJ&O$e-#f<r8zq%K)$Ns{@`3vmEl2?!;pSpSh7iH4$1b9ms6p%H&I)}~jK2DNrO9W0Ku<P2bx5E4O>(o6XmoNhrDJQ{Ld`UQIX-r&6R|2+}OjrVcEy6Q0ZwG~@mtw;8?(RtWN;e}$$dhwW5=3hHTK8F~qO+vI3L?OX2XEmL2KgT?ac3C$Di(ED^>gFw4?J>otG!nxoxlqU85MU*-aLf-kc@^G^x*`}9HarXLqhnyUJK2y1{b_r4+=EWm&HW`=l5e-8a14e+mPH80yB$N``wT{*3P>tz7$@55*I6MUe?WY|CdxtLus{u)p-WLDFNAL$yBAe{gnSbSCtxb4=LEbYsH+=ShSSUWYwGg%HFPT;O$mxV@!6=>dZKYtNoz6&=CvxkECnt##$uy_9711IzTmp0C2W6}>(y-{<~IRN|K}<$hd{(9t?RH{CWTHR(a+Z~)9N6fobmb{t(kWFs)875i9-|`-6#umMdN-hPW_1&T}li^Ye}o~XBH~TF^!~R*b*T_8oSmFB}J&02p@vR=S`fisI>v36WPFBMh+Sy6Ht1QnJ+>Pt#^2CGFX-nV?YmX(B7vP(mpqykD<{;232_R7U$@J3=z`z7>2L2pi)e%v|WWn`0*rPyT{EurmjS*BY1(Bhb+#}&<jMj$fn`8LN)FUS?~$G1Z(644W7<-tvKj(b^S$d?jbnPx`Ef>!U}-ORz&_RFzD}M6Q+fHWM5GYpToM9$&Cb9<S#gIm{RV07j8O@9)dbjz3m6<8RtGZdbsU{DtEa}A9({s8}n{fDrcPqA6Gy=rpF^vXy|n*^lqP78G*Ay62w2}v;^_h09(%zxV^X0JJBNxlvpQj^c!p-uP({Vne30H-M**LT1j)mWSn*m#*OQzB2`vSkF>Kf4;Pf(4MWgN5o8_&JTpv<9#RggO2+qOC}>hfv#d{dhTL2Hmh2swCj~E1e_GInDK^_*llQ$iFhI&AX(nH`o)|%eg3N3_sgZE^n&+r6tzlSr21fGrq*szf1)j~#=_Nr6_j~L$ap@b>U7D{z2`|w2tM^~74RKN@X&~^lvA-6ZfGBAZr5&P*oTAQAT72mRE{~VA45Z$}5_ifGbRW`ICK)p;bvNE)Tq!*qjYv7gew0eW0<G*Sg$as^lY&8e1N8A)=lCj&kuWoUl|*Y3;rx1C;>VbvKEL6SoZ1ee{yH%&Z6Zzpu{ea-j1FaUYL94gCU(x-gvfW>%~~Iaf=7)C0BJUGhzsdh7P75-GQ%$eE&H7w{>Dt@*E=Al-msI-{ai@|wC#KgXb{!TZGeZ2$CXLOEn!GPBrro0{;;}bFPmkmfN*3mg6Nu2o=n}VTQAhavy7i=BwEJHw(g;ev{CfMW2m2{bPEar0m`+x0RgB5$M*xrIveb0Ws3gK&}^a>crND$JgDXfPI1`tebesS!?ne-$z?(bjcwdw@V-2eR^6Vbwj`5$4apapL09TDUWfK(pnE=&_`^ys7`62tx!R0dHiLKG2_mVTB#sk@i0NdC5<Cv=o@S!~cxJ7hyV^F12X3~YWd_gVC*sXd1X_}m9%u!@qxGkU1ao@O+@U~Kw5hshTr5@&)>^8o{&K%(I&7)j>5*%$ACU^?$8iI#*R)duusYrjKrp7<<nYsCQbt0`KgQX!7uI9$3~)#eJ-k5lG6STlcgz4&N|n=|f&(9x2WG3FfvYY2gkxq=4Q~?Lo1JK)Y-CKtUST`xBGo|I382b@60rwpI_&(iv|}McY#ck6RR2s*=1uEBQwE0m5n*ph^H{}RS|D+Dn-Y*E3={|eEz}JO2;e4aJ9Na3@HwS#nmpaeJQwxs%DxPLDf+q=-Nr#Q8;3R3#~eQ7JxAa5Dh!>>b{td9CKRaQ!*(Lv0uXBb()5r*xwNQ}dN0#}Zj8*p_jD57VY@&)s?*yJ>i}pt4`S;BT&a_&n4HX$B3V|EYcRY5jz!qJ;e7DWe_yF!5tu~}3rQeTh`E9@yW=S!*Vd)_B96BbZFc__WBqKuKW$NQLNJIS=8wb_{7e`i9_N8UNlqyTl4E#0;FnzUwv+;GZiNx3)|xl6q%?c&&NR_J#v+5PGTccwDZayT$fC6C1$}2WY6StXVqxB<A5&qE-D&^_?*7+A?wE___!y?8J`_3x#a<BXXUHiACd0Fc`_I~B?At8fN{?vdX-N303=EL+Wu?Q{!n=!KSU!CI#4)xAIbGrGSTa4>Z8_?H(I>%O^uIBRrn`w&I|Bg{Qf9m!;UEpPjOgci;9m$&=)f;%cX)gUDLm%ysM&yRC)m9Mk>F6eZ8pOiT%Zi!T3qe+W#8agg<@F`Hw*WkD}T)@KqQV>6J%I;c1ON`05w}wakv#roMuBI<#rS$hn8+Kbl9#5kipL@RXEaWM4VhnI71-3YlJ<VlQoj^A*}u49(Fw*O4a&~9naj{2YIHhDb1#dLvv}82PTdY?iq?9LKFD-6V65;-Yx_s4VSNMijvYgQ}r1XT=8E{RWHX*$_9`A#-B6UeLvc02Z>Vp8M=gyM!^oT7@WT2IV<Ubf0Ein7j;&yg=*YD5lb^Q8BW-n^oG~cMu!qFf{lQA+h3&)?@~RkKm}o3w6j77EA6ZE<tV3Cr9#v)WHMKh2!_fLV=X?x2syM3y~$a76M4(X7&%w*mz)22rdA!f7eo+=GqF?^V-M9TK3Q<{;nrNwjtv$w&dF;~Aa%Cd{Sfjg;ZFxV-rDS;4;e{|0bwXw5A(k!2R<YEY->ca5)VR#rQdEw5r!kyYp)qXj2_rLJg}bta0ZK8Pb)a_gk2IB9#08z&Qjjs$PF6hiIFfz>}^KJY@?-hvOO?K9F)h18MAi^2L}PmAUO6z^TZ1>>wksVFx^gd!QmnSYN$Z4)fhf-7BwzH6f}yT*sC)8>659$USUa?Kqv`wm!@Vw)*>{0-Ll*>egCC(-T`oZwanrH6AWOf0RWvO$|a#P^w%Mz+zr3UL=zt(Mjzz7;(o$UM!BEDQ5|~#nQUghpar<-rTP5rH0Rsyca3w~sdBE>sf0wQ21EM-=BI0I@&v%~Jz!x=oO2t;9Dwb;jtydN%Xrge;)3=XwA%V>qxuVvuekm6<bGKOCI*<UH{{f+Ld)>JU8ZLpGnLRLNYcs_hlbKZeIJ8KXnwdPmZ2%mrVo^-Me4B$X)eGVmk?M4i2Pmdm7}bo=w3R!96MA!+Jb~T?c@3H#)jlY021gK14UpOmutzz*v0|jvB3EPYE8C)KkWCBf75M(Us)m{G8h^1sBM@%USGTK`rr^DHY*3xNgX)l6~G!HR!_)c(7DmOE#k-3=k9zR=!K83N~B_Gkjt>G746tCv^G}JEy8zv0G#Yk4L>g#sMuY~4pPQ8Mc<hsQR$A4X(DG0ht~!!S0t)aW0y4_b4J_&(}R5qrEAa`&t^07;3&#?vvOyc`uWg%#bW}zv+QqE%kDZDvYjyuC$e<>F2p8ssO+MPV$3a*e9V);Z6ry7+5lz+T?R%$7_({`(u}{&wAMbMV3r}vfX0rNJg0Fo68#i*YRq;#iAABjP6tA=VKsUiZz6?QXVIv?BMt}~trE~|i<^O#1k+J0LNP~qpEdDh^+neyz5;FXQgG>?D3sq?n2>@+8d3sW?Ec=l_u8rYPHF7J{ldga61>O>(elxX*aR&e_wkg_w?TEg;%rhSDdd1lB0;k?`&A<fH9Dy5D{(!0s7cm$1jWSiDi>;#qh=w;wNj;Ah@BP+N_~da3{-QXouuYoADlMXi5-CPz(Nmw;u8^ZjX>_fXu*TtXh;Pdiv+)~PI1q{zjj{vJzr=!z7sBs3jn2v=^4vWg*v}LrnT;XO*Zf5wBr-sXxOj95u6T@fBE3S?l$8VXzI&^$Pw-UidAZ1s_-5js`9GpQF*gmCJTRCNYgPZP>iC57#sjM(OkoFN*Ou(XD0kvsq5AOiG^M)8wvC0*)Ze+Ox1=AyLq^LA?7btIJ5)&0LQ*6V*~D4L}eHpgDzmW+$*K^Dy4ElGTI>FH4R`fW5P#f-{@hw1!+ydUl0Rq<kw=3`u#RLeDX1vmK_d!tz@&PX~(=NhkuZ)Q)q{SglrdO4~)(WL*W{l0I>k9{M}vW;0tWrh4Lci(^?)rTicSLp*)uhW+2a1h?%K1OLwH7M!%}N(7jA6Sa;z%y81@oQxR+kHtPMvTjq;r98yTBl+P@9NIoUdpTspWFk|J`&@Q&-vXFF{gL!YGRrT2MR?sOqWZ4s3+2QHPTHzWZ=>xRUMCTm_q^P8?Ki6<DHA`v?A-iqMQ`{3LvLN4SV?ut3^FeQ^?6zaGLG(UOyHA2CFNLq(uDiLwxEUf-%(;uaw=8!nLNB=RnV`0jBe=jT>J8hmZRR1@pC|<$rPkTKd4s}jc`;CEYw+H{XaLu|3hgVH>&`Gwk|U3HK5~ay-;wP!X>k$mWb_b!uo+Wi5|LsM$6x%#Tp549rsO2ax1n)~TR;k@kRL8{E-h^WZ^E^MTxPVj8rDv3h#*rWJ6M;sKKMa?8bG|EDyO6UYoX(KX2lfn8vxJH+FW%wWE2Nb%nC_$L^r6IFb?3n;TN}yJ)7f&eYIrmu?b)@f+$7$X3fJ$dMRrvm13f?%gJYBB$Qk{XE`Yq2=)9z_KEHRu;u@^keTe6TA0F{dbDbiAuO*w{iKVNUQuBZ=5O%pU5BktWLeTVc}$ivZ3tHxVKK7W>uuo0UL<1kVRhhqY!tT2*hMxRPLmue68d;UGbkrCvmc&}LM0QvKjxJ`81E56;^vbUIc)0@nE5=+2$|8DZ8=t6fqQ^0wqg>OTTiRS#hu9|9vW9!tg3<hDr(emo6<+}gmKE0`1VY5piS5k;w0g5P(44|tqsocF-}Twl3n9qNOXlBkpAtUIx%{Ucn(Lm`-j`L-`cU)Ha+(1D=S7L?l2J!(V6s0ty!U%F@<A4rzOVdRdq7!^vQyPyG^+pdi`r<EVfs}0OyXcjk*wYn<hU{98fz+z7-VD4Aa6wL#n3+bF>8Cse$$FZ?w_?Qhmi@6U9|(h3q)346RoxB$B;IzOCwl`m;Shzu~$$o|swc@vOorF`QFZ6jN}&Qe?7{d!OOl3Q)LijX?N}6nGwV35VFqgnO}+azF3i5WZsl9@GJeZS28zY-t`Lx^&#5X#h$3l}i8L0I_<MdF2REdo>${CMP6@06eT~T?_X{UyOEnz}CA4FR{}d<*~VWN8FPKbtfo-5|LG(f7O_BRk(8toVF1k94;+-%Z~K;faNB*GL7{pKF81~aHTD^ZXLSiA4<>7%qutvui_9kx_WP<VS>QaR?7T)9j=Z20)0pP6%!qICMUpYbSo)}h_bZDFKLEx;S-=kr=52ae0~;iBUUN0rF@4yaThC<syAJ5d{E<ql0X3xB|voiFe;Rd5W~bdu<89DK_BV>LFC21yPYa^VPI9c$j=z*kmIZnL_P%4XYq20hqGgBW*BV^EneqB!D8^eSBU9hTDLoTJi!Ca9R|z__xD?3$*j)e(BodV^n$<0#wAQGTl+w31-XW}Ee}_eg<OVJK;-nV7@@##=6;?-KjB4^Y(YGD9L@L&Dds$er^bu7&aFw>)|ZyMpU^_VjfXEFouU{p$&w25aHDTW(#=3cFg+UdX;u9VWwl4Bf<FW8Jub~rW8l@OZz-1z$pl8u6^pCRe$Kg21ymps3LcP6AK4ABsAwGc&hgY<`h<Hk{kp;e(EN1AnDhV7Q&Ac3(G=LzaLhFFpv%2~DA?o8ecCSTxSoipOog)7*tND*-TWpSa9ls@u_n<1;^gXCTf^4q7Z5!WeBb#UNp5zeA6!HdQD|f3=~_EfnQ4PTZPygw{q~VwAg^8xVd9?tisXb%%@4L#!*atd7eVHn<f#%_6EqcZ`?{45?NWheBHWV8ZAzIF%I={|pa2GSm0JR7U1wO6Lpo&NbqTU+gfwN}1@vJr5TNCdT}&fPw{9EB6Vsg>4NVYBLlfntdVwIgfJ}4!!`2%8SiqGO>nfo@B*FasE3>)5<wmZ#_cIF70Sw?)+3e>LVonuhY{Lkcu@mm*eItRw-QP6P@!fhu<=<4nW(1JW|9DuZ1u1B6*hQzB)Yjlcz^s{t!8QJ{jjhlYI@W*;$^~!ZQ<Tza!QlE~{!;9y;uf!{Ux}ux0rc0FUa@0LNmY)nP3iNAPRVn-0&4GR%^&Kt*D#W;Axy+JA>M_#IYxr1X=k=eiT(;Wiab2dYS$<OiC7MtMpGW>LLx$-EziiYtc??(`B)71Mq1NECo5p4ZLF~ENz*8!)Msx91y{laVw@QYOyJd}giDgds};FiU5V2viSBja5T>m2;_>yf!m=feg9{q9Rt$9gNntC;R<Oe?rAO}5Xu*~hTj_Xo4*)S^1M+M^aY1u=dbZrR9LSS5{I3%0Fq*Dh0#iMt?C-v2^*rldAv(LA18vJb0rRNhs;#XmQo-DttjPe!LC``#30H+o?DhKcNpZKW1LbQvC&Zu2SR1j{WanE4)&=Gf4k0@i&z(WbVG&4C(ZpVHfuwYl%<2MlO0^2KF?2IWo0?SV6NeB|@1IB3nwP4-<@+<iW4@*ayxC`a)Ymg#m$Jvk97<?;>Wb10Ic<swXpKDTnrX1RI0@aw(wg~<q~DJA!nWak`*{=YSBV9<b946AbiYUTSezuN13Lqel&^l_^hMNa6X2fQ+c~ikSEoJM=oq3EJ_JFKHZPd2$sbY?Gh;jexjDF4%R>T)FUI`17}}N*6=E>y!UWEIbrxx9#BZM$wl#lKIk_&VAXN6wZe`4+mPRIP76uqwvks+!W2(e2J>w)zUg7gOH?Wtyy$EJhC+VD!@(=Rq))2vlNhw?+o2CP(QO*-(WfWkO{tJf_?l6_^799iN)QiCDa!Xl@NZ})9$H7M;0eDslAgdC+YDDFbbw&aF6MWB9=C9X}IDA@zNhXCODsQ3=fIO(f^#kP`-kZ~pqa=o|WUCunE*>C^F=SvmcJRHOuQGA7z3Xd?zIC?1(?icqs_9|Sg=JCBkc_Qm;+yKQmcG?ZHM{`VGRHI~!(=Jea6|YY%=Zt+&GghII4M{sX&YooXw_ZZ{F@jZ<N|p(aL*)}A0NyHuF!3n05a`#vvG~c45*vy$))^gRk%hK<;g@hlI8auorCP_Zi~jCDU-Qv;Zu_^2m-<yTn+<%q!AT-f<j6^C(R`@3b=~2>@m?qoj`BNhZtE1#+Kx0W6ihX8TPOTm1KfW-VT5ouy+e4XUz+ha+=4nVX!!%sI33?6~xs`!xk(@d1Uof{B{_+*N#(8k*z3tTQ<@szyt3Y;m6||+D4cKdw|635ZZ!b1eR^Ru#k<Gi^)38@k}No1?Q9R(1^i05zWnQ)CESw#IdI1FW@}=UJ!b<>qED;tofuj(4L|g_53Xrg%2k3`54100{Tc#l!sd1WXIU#gSB=vdA|LBC24LZ)xg5X$W#+7&WQNWYQC10Bd!O-t)<M(0#~{b_9}*iaFaT1ATEFnYrSTD)@?CiMZp%f#0I%?f|Wf1!O6AGh<35d!|DS4rUGovfqtWE+gxTs{rNvHRY=ewxoUK|Kr*`SV*`fn3iqFg`qIK<xP34tx_sDpP?t<@4~zt&does*Wq^1aVv@7;=m?Q@cG)`;#>Z}@z#M>O?;2Rl$&ub5*x;ccov%Z7<t6AJurI;OeV_2>EhDcpU#hVop>Y?ZIbYv1beLuEt2jC|noM1h#1nL>E@rH;f%y3HvwRH4u~RtJ@Oy^YG0+ux!w03hW*OLzGPC&;{*azRbk*?}IPP#$+v~HZdzT&pX;v8qj=EM%$_u&MG;%;u%+Q++6^>F~3WznvPu)0rj^j#;d8V`KDEY1NjGFH~QcNWrVxcpp@7=9Lq6u1HFoBkU!{w%>6_B$R>3te*B#|<ibpzn1!mzb?bgvW>LO()-?1A_GWXVcuDR5ln3_Fz=PqC*jk*}!qmDk&{Ykq0Lfbxe5Q<46&g^xSSi%Ho&O@uBPt#N>vVpo}`xE20O#C#3i$bbIt1=^5~;R~?3@{jO;?%5x#Xb{P^E>7+&X?Aa`6gSk<3StX?s<Le~tyTR|#2ZRRp6=7}6sW6jf$h@Y@eGPq=-D`;=^gO=i?idh$TR`_Lq2rS<;+}l{QGe8b%}6>oZgeaH+Ww<5sgiOWJE%q1EmenenEJ6Yzl?rHjw6<BeDJZvlD2QrOg&^jkm_9JDmQF^a~T#rv`$mx(NWVST$-Qampue$Dv`conoxk#0_(w18Nw}<m5%cdl#&WjfJ=1KW)~hvVbEarcqMG8{L^ZBcCA{NpRk35;Hjh#6^YX%Tlrl-dH@KDHDo5+V4M?js+dIrO~YIfVv$DsoM8zvx%rcTk=&X8R2I_>dKv2Cp2LoEzU5G6N3Yk<#92@1&|!^vrz?Sp6sric-EpwtbCRkqo2ev-1uvtfNab>@#+Wx2BkKEL)U^mjk7e#U7Mc|&rfqvI*@?kNb?^GgK$R-gw`eFDtJ*{Wv-fYx$Q&Pdu<WTJQGWHG^cAc78{<EmkvH8>l=G(j!>S^*sy@UeB%Ug4Nx`SQ^yu953$C<UYk1GB^m)j3eux27KEA5sBkVAB|iuL1scd$Mw+n3`;MhQyfS{lX;oCj0E-YvQ46;bi68%mj{>J}9<_vr!bf(7*Is{P_<`Fh$YWiB25(N)NC}QCv{F&KuY5;kHDyr3Iqw%JpW5Rk5JbSTTTIGLAf{8aT6-8ya;*q=YJF|kl_dw=lD<yER|~~e{`t9nj9)Ab3rU0;Rv<hQn&T$fT@AqYq-_v>tMB+v9^sFASx`PS=6_mcf9i@Fm-ml1+ENkGWdo_u`<}iLuSDxYEg~qg27vDe9N!vXe&hf)p>0W_V?!!#h@L(LI91l|4m`HTd{YtI5K4#LQxO+33PCB#=4a9y{0xUvtVK%L7w;bC8ze(dG~T!!07r<!x<IMKk1Tk2vjY!E(kRp6t4%E|sGA7bE#)&4EIXxxC_eGd)x6{_i{CJnDULRJZ;<>kcexL?^kRbD4uZZr79vy1_bN{vc|3&Xb+BRb3fHb^Bx0E2zF2d4)OAzkZkmfy?T)6d-XkMvXp&O5OSajKjCSZxJzrF6WmZbckC^C@?n<>a#~e!jK#-u@5_Lx#@VacjQiG5gNrm~Tq07vw!ID2whnfCFzZw%de@bFi)Ch-U$O^pJ=Y>_h%A8dokFjk>#HVC$=HPL2BVx+s#M@O3&u<q7w=M1XNSs0Y(EU{>3Z#C<LvNLFzd^MNAbs<cDj){|c|06Qu(WCD`HqShyQkIR)QxNb7FK{uTHw(d`x0tdz2+i%fN>I4b=d|X_IhVWhlWP)2Y)1DxTmUk;bMimL1ep`-_4`~1yW<eH-8vWBD;=_*Tr6Xu7q+r0A+ZOst3-Fk}jp14C=%#L7ivW_jwfKxZO>Hx4ZN)b4NVAr_Iaxro@d&T+S{ADH@@usM)hgz}?P>Xzo=w#I-Jn;~EG9N%M`D!`t#tRQ%lDce!5sA#(C8d*U$&f;1%O0!eXOOFW3Yovqd!E^4Q$d{c<n^R7eYea>K^o4+2Z!7Sc)w3Z2bdQZ@Ff=_;E>P5XhXT>8G^!T8OGk~9|d3u90o{j#d`uWk>xh=up6?h>U6Eb}91j{JK(@QfeA^p9Zjv9(Rj`|9Ahaf;65NQSkANI0M_kz?#pPcYvYP#M%wl2_Ov1^Ezw(UI?Xi&Hxs;mwN3Vj4!uV8;>64#>h2O}myF6qrVeD#_x$%yt$!;ih~*`A4Z+>no~{hf&|hgeu$EeHCFeQ7{KsOjzKgA08_0K<&?d4b`R-LRy^PW;3SBCbu6b-BTZYgMWL;bwR=V~QdDApG(}30+(%@xxXlvB4inZHI^!paHZP78!NvAjcxbzqD@mfgi#479C-?H<n}U){sdLI4i2%UTi-2XJAmS3mkM6C~whdoqZFFT_Jz`RlfpY^LhC7^%Te}p&4u4m@K1FfP>IL0=|e3@VwD3Xi%caK|g5HLRGmBv;wuIhV*Q}G80&)5C*!1#W-c!uO{2?uYFN1+CEJM1TfJo2mm6?z;F24q5HEenM^>1Q>!%1=ubsCHfm=|g37;5k~73BlUy8>XQlPXIVPJymbV1TM25Hy=0Ug18tcaa<uoUi-3#=SCsScqucgk{LjwMbUrIfZ{eGpfz+>F{3z%UbV+MAR<k-8Ib39byV+%bju7lB$l00qmD&`6o>?Jh#P&F2O<O_~-mVY;Uy^8}_$gd5RzT<rloKm22^)q<_Jx~D5*?0xJ)z-Dj0yiK{zLzk0)ryQos$KyG6EuXb0qoUu2g}=2U1`8Y2}!s^8-qgLVe{T&Etyk(lS-a?YUIc&<qv+Bo2us+j#AJu3SEoOUC`GCV#hN3XBCzzG#%#huTIqdLa~lVp9?g>*P>H6$L<Q2&f>yGvx4vGLQ&lFbz2$w{57#jkd0#yKiifI{r$yMLV6!uH5Ef!WycK*BhGiNuVLJ#cy9n#R?O!T<!U6hi&!}=@Ouad_OJdYLWnZ-)9A=}+#_)EAmsq-wj<Ng3}c-6*lQ6#@mL?4*8K-5E8JeGAEVVQq4wy9xxiyD1$Rts+N>sYFptKXk46Bvj1wddpya#wmx%CSP>#EnR9vo~vi!<e?VBQQ#+Ott$wQC7p!MU0wxG+1t0l0Ifp@;U&e;mWgW=`DFNdW#YdAQc5oZ#Rau43r<w`TJU55DW-5mxL15j=xs>XWo=Gab{P{+G~1~-TBzpBLZStFh1O4!qnwzjfXAW!~?gU<->l&;uz{iK~}056$Ht8%{V_z*n!;^_Z_GQqB`oIIgNyO(x`d5f6}0=d1^+nz>aDLOFk>r@F)_%0H^-ZxV2b}QonaT(N`2GP!0;S`fjaHFBGIL<mzL0Nb~CFUhRxFw?|Y^Vw^ia(&CQ>_VvX>w-1b?Y2^h}3bltFOmryc)J1Rw(lX5mufgT~98R`%jG`q~TF9!byIgre~_9A&CPyJp((DVG~@#@n)rh4i2z$DCQq5wej@(uI~vif8PaOv7d2qzzn{nkiyN~EPMP&fY7l^Af*V8$wHVs`zh+Bh$5ykzV}uBr+?BlnL2$6xOF8t0O}w;>+?^a63T;bA)}$<sM?nK8Wl}_?oHh?X|PnzNF0g?k_JrOs??NTRoMd<QXxovnFt0NqZVOZ(u(tAWT#!t#H)4C3`#6qV<^a-<cOn~oF>W$u!D^oF2eG+SMX?vcohaRFEsF(%kt!_T0jt?MZ)ovSA=?>Jb0rR4G?&S^6AiEllAJ<!naCiI^o8`#UOCMC|K)u7$#|UOO||fd*)6}o|SGGyS#dfpY#$bfVa3=U9gmoYD7EIPZ&RFZr8bFp7Q}vGe}Js%n5TN8xhsRJ~pjBiLU}wf&!CvezCU-SmE;$k~V}b7{@pv=@v=fEj2rTy_OtICBz)N>Xx&KrKHR?ennF;D#&|TU!|<byE$R6ZxgKx6K4#%DrFWE^U}yhTM%uaw|LIl56}B_o~<N=C#=D#u^<L45AUXi>^+z@5A+FMjs)sxGR{$}==%Lqh?^{dr|HO39Pyc;R~X1$4eSPT-JroB6pLr*3~jk;x&mG3%vizwI{(DuHcthXBF44N&hI#7OK5ul>Yti0?o>-JGdA4!_kJYWP<Q`<7;Ir6E`TNAz<^r_h){z@$fvI^<y;`UEY6NrECqM-&Of^N*akf@TB6u+J<{o9(EcPi2gw0x!vZM^DU2|=mbHYD!2m!o;zoS-2Dq&kwQ}ekom6j;_I)2(hip3a;khU@Zec-B_FF4bo-lN|@i6SN6N*H_KZ^+3E6VM(^P9b2X!)Dm`BMRJ9C<pHgA~(L+qL^uTdE523A4t2plE^?Wts$*=hp!5T(33U#njhG0WMn=+`n^zBM*oX^B5o(LQAn+RZ$k%rl35i5ta@_(VX!s7z{xKdPki*NwCn+sttU~Uu5YIanXl?xR+}F{6NXUv+VdW;g>~s#DwoOSuAr*aoP~HkySoBPOPe-N<?;V+9}y2NkmkfOECQ@{i*bWa{;3Riv!gIjb%qF&=VdNbX`3*ZmVYECYNS(fn9Kn+O{QWM$0jxCLdFyKI{OhDYGD^2{T34DvLTf480QRl;~!Y(;G+XJ8`r&C0ELOd+uo5Nkeyk`}$k<H^t#&YO=8~QIa$w)<eXGBoIm>1Sxr@@T69!*h!r@4`+i=#lirJA^}BV7&aRZ7}HkkKAZ9B*kojoDi%&eAwmSoq6C^iaRtOB-U-%<2dujAF}YwH#<H-kDII1f7!G53D;->gK`vBWow~V<s$1ez7DR2Zb#pEXopn8DaU{^?&-to_*9saaR;?aSrB=t8s>{t7N7Rao3JlCSX23ArM7n)$PPNl4AYE$(Lt{ygH1d&#hNVQGgf0JZ2~OxLEWpU^u*c5q+PQ-)nQ%6nx>0|+h*d2QYNL4~bRLlPs2mCa9n6J_X<b<!4E3MucHO-#-E<WhWSb0cOEA_+cSPILZm^)@Qj}yf4Ms94Q4~c{lm-b9C~8FAV6h(z)8~Uhd4KQN1>D~$(?g+{OemQ=+28~j9}UZFiC07sczlz|k<2)mPXc2*gbnX*B`*U0oNHiqu;F%F5&flio51osQYI|{iSvO^0VAY9=f$5C8W}?POBuid6bO_8FuW%N`y`Of2LJ&s9gl{E83hx_V5nqX5g>Sr_m958rsG2&1O4wo2p%vkkO89GSO?@@L+8-g_=}O<<A1P$3ocM3nNCE2CIf_q3l#>?Fb6)E|8Fl?RDc(X6JSxnV)|@8a7OoF>fiwzp-Yqu>9iWmoNqtqAcN!xdvpQA>-RtB0e%CJ#S^8|zCZycy^y*&9e=PVSW3cC5&=b-fYR`Q4kivdC3b&t#wT0S7aj7q&yVjX<q4U)AB{BjgC66Q-yECzY#CucZHNEdU!>2W$2VC*{}^HXjf$l1u$$6JA^*$gbT<1>O67~pk2!kNes}4S8TxZ7QW$6C@7Gc`d+dMHY5RMWJ(ptY{rrzc=uanv4{7}8{y<@78c``!P+X``VV7dZ4?$-tC8^`z{p^st=~LDqbvV=L(B;GD6UO;Y;rG+I@cm6W<wi>T`&B6OoY7^|7vFpB?HP@w9AUeZ9%uaM8<m|NqeG`HX;TTQd<|JP^rsDFWj1|p=uZ2ke19k*zxPD?G(LpR?cVU;V`lR%yWvxJo>Nll-L(7P=VKCf=>h}`5?qDqE@+`r1-rF2hYJ)Y7c8a@rVX_Av@wYd(@Yr0widyrigB(kgyp<aFT}%?7~hafB@20k{7z%{!hhBIKFa(3<v*m5xnfcuq`mik^~>+8qh&dD*GF2nYkF~j0AaPoU?`U5!Pa4y1EgLUv$IUnMM79f{;z}PWcFk>hsgl(UP1clLgzH@QzZR99dwSfF`zC&471qZuh3RVt6&pP$>X64#Pj@~!e56ISOHnabx1u~gudP*Dmp=TS(PeKtvt%3ObJ@p-DsRpnxZjH?rRv2r%nFmO<lFi&)Y+*0K>I@-T1xc=$@P1?nU?fuIY0BQOM9A<>xX;A<dn)15w(V{Z*ES=-9PRY*2KLuDa^h$vq~&YX8NaDjdGpf4y%{5;H)pmqP>NoTX&3V6a<YaV`#LikHjeHf~eGqK72=l@sD<u(^bSGPiPR6Uqe2_?+F;EJ_SpYzdq%`dpu`f!b>r7smFal+-6J19ZJ|g6;7(r)?<+)RubcwvAu(myT9V58*F-3`EbLrf6O?ED&4;>S*wcu;8ER$gss4b7VuvueG+IU&Ro<HeO?+@(JrX32&?|piQOaA?$@Nk7QPsSy;$JSBD~@3>LCHz3(g!)z_iwQzqi+u)H?4xUcA!s#JQ9QrXcX?8x6cB}e+Pqx|l<Fg8D&JRg0Mx;K^4+oy!k=fer3d`$U0IA52j*DyY(K6}QD2>-?ANBw2whHz5!zvt}t5whd}nM~S5ugQa5AP>|uO10MZQB5X3p}D|3?5(i@QZE(n_D+|{<UZ7o32ZU!swfNLUzHj;)(Z{};cYGQtG;@m$<r!KgI!nk8g$jl(9v)oLX}cS$5cBYzTwUEWtw3FWwHQ@GwpmRF)Npo|HZc+6%$n&!;51T^#`ce*JVLfKPXVa2Msi~Rf)xzz<%5QUcG<O@2mYaD=gBS``Tz(iA_&tT90{HK$is80aMlRt%qmp6L~x?4~|RJL?Y4jA`#puY8kukbK^P%RqvPxgOh(1W$*3Fv$1DsSMgcRXW#iXcxgUWgjk#(ziR5ogX&VNN8?pY^#S9dRTw}e2$d!pUfG?<_*CkrQo$I32Ng5|(y{Fj-~jr1bUJrZXg;y|ajpkKag+2lrc&b}VnQS0;$oqvf;_EuWN4EK2TM_anrg>QsEiD#y2<4OhJ}<~qyg~RD+<aA1I*1H!8*cGzK(R`Z+4V(8U*vLY<?Aw<NotFnI|_0DV@xU$<48;pl}LF!5YVo)zkQZ_-BJIia!MSq}-oT`h@FE!4j4WAEjdBb5veKF0Rw*xQxrx%w}*F4FPOd5h@W#B<guKZXxYKK$&LQR>`LRxWt4BQil?aqhk~X;yOX=1lHh7Tnn)pQwlDNG^}BbDe#MMN~~5U_E?Yyj1KT)_xPZTuDgQ%GmNO3`q5}=r+Oe$Yn+a&dBCV5eBL3mu&C5Ta>(Sh!3htfZlxdb>O@Hbgl$#ALfFay@z@xby}-g22wM<V+tu1d`cc(j+Iq507OJI=r$H<j>tj7EWa2wOpvQ)`)tZ$&)KU|dMExws1&0P=vy$s%7@0@K1`85K)KW%9^HGbowKpP_qJ~7uHb$e&6Jkdp+=F?@G7kntU5bs1G~%r2Qb{6;5mrZ}j5=*1b)uV$)jecEf1%bEHfqd~GUSI18+lmovM!fP+{yN8fQ>!U^AOXfL%5ZxP-xHs)k}1NWUj2rAR?-wRj*OTvaXTF%2*YQbb(N)+%<)Y!K{XnC}5iRwe4A)`a-OS*bWiv$iw-4ggJgL!pL&R7-i~c6hidQ8~rMhsV34ki^U?!SRxH;A<`-=gGgm@M>;T3MWWad#fm5@gfz-jP{Cv&kVacc7s~_<b)NHWp?#tciH=BAt4@X6U9}Qn>uq!~t6f+H5}GgcUWC?GTxcr2qn6szs~}DWmWNbDq}SAl1_DKE?Op@ZL?TfWv4lWs+W_GhR$<j$eN~T2b>6ZLr~?8`p3JvZ9Y_{m^{Bj&>cLZ5OYK;wn*f2TuRK>Wi&7i>ESp-#+d11RScNmHvMYmbWz~hX4~U7e-Nqk=&w(NuDu%%n!m?oD>abwpB2Cyu#R0S6{V%$9Cjp-ZtDNa`0RS2+Qb7@Qk`>fI5$Qd#*|pWRiRxn_kutE&AZ2i-i&bfrtzcW}z^v9Vz@T0tE*MOh)vBxG>abj~X6ywdqtY6N4I686M@Pux5`m4d%>LzZStE7maB)#t9BL>OYF5QOuok&UBWH<phsr@??KOEiGMr_;d=!353L(!AH|*0OKeaNhqDI;bY)PXPVRbUDR#mH0V%LGM!-Pt@m|$_3z^-Ai_E)FE8kH_ys`h2C9VYC>gyk?{a@w&h+p4IsdRt{>82YuEx=Sg`4XhoUPJ?!xOlB{@u+)k>=ob2%`*C_1p?9c)sUP1g3kCwluV~>w$C+>(&Vd%f8Lck|y4DxIbX+b|^Th+i;Cp<PGs1R*OB*BJ!tTwoc994j4oGRziuv<G1{zvIN<{_bDIP@vW9dmKU8k~R!V@WpFK46-pShhn>9DH=3k)In)FWitvq7()<#$Ks_uiBLA+*UnN+tLDgVQH$XAl{UNukF{AIB~IgU&R*rcNaiC?J1?u;X)#EbE*7FaOc%Q^M&CW0g&x!sp2mdVH@dl>Ytk(Vq1`zW4v0oZU}Kru=$3Wyo<tXMVH$Lx1r8_81}c$^D}DPk)!q{gIg?lpOAGP70s5oN~gqanc!Kbe2={-1tD@2RT1ec1v~&;e2q?hqV1Cq;x(vWM??($H`6UQXgLIIHR1HiDa9l!n-tz0L{`tyR;0<iohY{QId_69jmPQs07E|OugE}+Bd9frFG}^!(AX#YY(Fly*7AFQ-w~a)2gaUKpX_)iD}|%;@)VpT1`iV>{eJ0Z7Uod6U6h;jH*gTrK+%{DyurDw?+MEv&G$P`)C2C!aiCsqVuVp*6Ebm??(k)DxvC;3G7p=rGl$aw!w{u>U26&iB^!XX`AXg7;Q5jHgzZpvKBHfQ<i0QFB%QhA<|dovMj5vZQ1vhrj0rR^6@zl%%$qOIF6Xrz(2J#(fpUqZUqfasBN&Y3uzxd*?P=5VQCyMllxR4E*1#AGI=(uR6O9>EW_Y8@v)I%K;TcDi43b*<7_%~xVV^V6|q?nRR$17psdQA+>Z)RYHJ*g%_bT~_MW*4)gvRzvMeiQxTeSTnwUBj>tL<AOfE6C>T01&q=q<c;dt<lrK+K-oM{1r1PT`#FjT0p$Y3>0C`m>dWZQfDZB0V=)}}@p!EO9%vqTUieG`qgJJ1WcFt)}%^p~yowVkQHrQS$#1X~k*_Bm~T?;~bAHp${#kfo4RM38{(#)cJ{tcZLN#u{6~#@@ge<eu6coS-*NQz)ZjnkG0c@j*<}RAC`HzgHtrE-2Q!c8K6Is#-}v-lwirqfLp4rN!0tE_V}S=#*WJO-&qp&ut3ZdL=;ZhtoD4_B8Nr+ZMaHx+E1O)2dJaCKXftu&8LDOvAJ`!s^JXBu3Wg;-WbTbgiS9B<=($=s*fQ@Ib<k{HC{T4n2N#weROx+i>{$AtcVmPa||0*%*kw{yOy4W!!XW?;<z8b{ZI0e5>+)?;V$kA9p)p3j3$OV^h9S_a}KY&h~Ul>JoRSG@Z;I9{X}`u+7>3GP>j`prn)aIH5DIQ>et(*)5s@005u`!$1HW91+MQ@^Ca5OQIyugg=yGNmR;DCDcG2kU~5Jp^PNVC`5z+1_lHJ0001YL?tQ)tX<-4z3N}e7-%t^X;DI_9o$wrlZN)R62kx4;=aGhql}MM*>NDuqL@+dsy$!g78bB(F?-0uEP^`}z2Co<P?%8jf`dFLBDnyj1q87joJ0*cO^o~O#1P2~)S7XYGvrjczC~aNkt|TsiE3&+O}~*CdrTAq=>VaOz2*S>K$b3G1_8>CW-2H*QR4T?dyiHb0{csGLkha20+_J+;vlaW+j|63e$s$Skgxy|Sv_=Ee~Zm}7&-en?>W>_x;p&n##>6ajKz<5e(rVwq?ZI<wE*{5q>&C9%#N1doEeHxY55UDwzf)8JjZLNP<~mabcR)6HYnc{@H@Dy<C4$FtKE*hecY?~l3tmfdgX$&a+yo&2X9>!p1I#{iTFYLwcsi6Wbx3IgZ~qtU!<^$a#psG508M3FvM7NH)q5oVW3RPE`m;mI+U~hbTOg%*ozyvHvjCdLZpwSVWVrvROb|&&xmd@I}^ZO<rEJrGT4Bz^V(#0I4n14O<Q~;Wv*M(7hYcBRR;B6J(m+q>fFC8x9AORw4+qUSGo;so?Y)9{Kc(a&WP7g>v@-?EugvOvY1pcLJ*z=5o+~F0cSW68-v&1svNQCh~pkAaW(3o6ngEouCyzh$p`IAI1WH}otBshbxbe!#1>|8%M%HR^+U4Q<M$$RlE6;W0}`M2u{zHHE@G;CFq*@@HQ5chDw@Tr!2#2;_y%U)fO5%OY>Z>_iCcomgsUB`3cD&VnPi+h`IxIFH91~@WNgGO0B7w(77lZ{qUU#$11NB8UNn`KH(*b~4#jD7me0{&UKZ+a35L<c;UU}~9bJB5EGfPZ{bX&f=!)U2h4*YNCdu+L^0Q60`SDfT5D{zYv@7vP(Ve^+!OHC4)6c6h>vJ=A?=qsd&z^l8{CKYtbIHSe4vooMz6TH43gjvd?;!3;yj>oGilK`QF1E0Hjb3>$)(=@O$r6mK#n##}bb!q7mF%HE2@O*r-gB6x0FD!yFx2ID@izPc^M#$4FKrN;ezR19q~Z2&Cq)iRH0M<TCui@wL5W*H!K|;@mswg59dFZEc!~V*j2_W9kE-KK-=lYnR#0v&!7RWiD?bZsf*~_)Hm}kO(nA?wl0y@D_%P_jOM6(x!9y_hQ)YZ8jHdSpTEa(Awy^U|Dnj*#o3?KN*Ls$aNSAJU0#fW+<M0ylckZ|~D+L>r_6*@K>DF9V&}Gvo>D(|;p^5ReIZQ>#PRdTJ+dvpV1FYTApY{A(eB~braHnP~O2gsh%zX)2iDD<vIVd=e+^h%z2S{|?DDS;|ugK{(LOwrYN*i4@7*D~==cLYJm=E$!x-CXgha;qJt|wz&f#|E>1m`g`p;84QAZ3Q{-aHX}zea30)<w=M90gke+SCy}Ruc~z{tb|^fCh7xgI_Bjnix{4H0%t)_Pa3%qWM4yKv)Ov^!otWZ!9`Z(A|<8_zHdmSk(fYa7gyDPKAMFWOh^9Tnm7|s@!Z~-(YM`n$M?VM`qhx?$x8~vYEAV9DP3RuB<5Z7O-LJEe=qc{STjU0EQ<@QTd)aHoiU`hV%*HYh^-c{*vC^^@noL4G$K=inCgJMS{rz?KR^|#*xqthZ}5_P#9byaKiRL*iU%LVbcJsAq!p|5v_T#Z<KRrtJJRq-y2o%dN_pjEgbg=mwX7~gx@3~5W@?4PX(lS3W47oTJL}A;YydOpybl6;l%WZYa}R#`0tFezY}^C>TuP`ic>-R-TP&Tw2%aIh>roRmYSS!l2ME_XUz(}bC?W#9dn+b1E&$E%;j5`o90WU$9YfZFDU?2xBhF~@xR2S)7CG-1F>u17B3r_gy|DMFZUK-_*H$&O&&5)$~VZ_>^XDUcZ#cazHC=jYk>i$h1Bcq>oF2s8bfeD&1!zOHn)wsH-pCU)nh4Y=8{fOvRYms9lAh|N-8aP@LiJJU6|&Ql--Yp964ENraNK0plNi-+|u$wFZ)x=Z@)vd)Z{yxx{aZ_94-oa*{!#|&MAhO2E2qRES5!)1`cqf%SqLt<a8#-(-tqR-gQragJfB~I2mcDIoV^0W8GFOYb_9qPT0rDuzhJakT~e--y1%V^^JmpUZMU@tl(>iaqS4-q=&lvvEDSxhlxfqN@HUF;Hb*Y2<qY(``|584Uk+2DATxzO+5T?iv<=%)dDv`I*ujU&ASd5zOwnoNDUZc;+P6g0@;sj&UxQ?j7mS?fN|)ZGeu>g0<@@+g?^P`E`>GL%n#EDj@Vu)NPZyjfnoL2W}6nVW`%)Kg65hKH^=u~nKA8pW%}C)kd!D9b*UF>O;(DmEhq7Mw4ggwaAy4~n@T?-s1176$H${e9N4Ld>IWOHv+vdQqu<A~Mls1%Q0A1lCzh3T`46b;+%$jo$4>W5XFi@gfmyt^A9|@_f8%M}d8J8S(NDyl*6SY$ervC`v!Y<8m|VFL1bn@P0p>F;Kw1+&mNOx|G)0AL)|RKvRR{k0WBkWdCity3GL=C)Qp_v+y3-iz3ZiCJArXAvX3kcn7vYrBCu^Q%SEVbFH#@qWE!vERTC;vzv(p-xE8RcR<FWYgz;EAcX^mu4ys1YtgUtfOB_9Y9Vajkuq9KhiuSIg=`(l{GSK&uJY2fNl@xWx13iCfMgkX@yl~W28e|Z+_Ici|-${UXsRX5aC?ybWxy6{XK3~8kn@QJDL<ehKN@d<$fLDjybG%TNjQXxPQ31@uXPT;DlRH)_g8-?x&a{=RNF=hZ(qQ@N|N1(X~b4xakL$LZDPCax6y8e|a=^yV<f}BwdJm)DSy^57lWG)70Om@^rqf3EDmC1wn=quFReneUBAw-(5pvO)_Cp%$KqAl4;7Gabl8CtBRneB697x5jFnAq+;qA0b7EiTPskgC2Am~&YoMdNq~Jz3`%tR`JWMNuMFx{JWp*YJ~9P*gw7k0>T+P*9`62J_}HY(B>vc1lWADm?{nY?!Xy_5|8A^_p^Lj=NX2%ImxHibLMZaQg2kYztiC|CB;2fgPw8SIPE4YhJZ0f&x|owMZKifbLBi$z*Pze0?~|oZG@>=lfjAXTw90R^6$yYn^pIZ6#O<@)WV{xO$?J&Jn77y3MX=ReW7K;|TP5UDm8)UG$J!U%?BIFGk{#JmeBNluyt#0Y)tp{njk{WXO~ExXbpCqPj>c?q2{Lh6F?2;&Vu<*-A)!t_s-&dDJ5QNp+=aX+TH(tMG0#B=W5w3dglmlg#6i`H1o%Bh}(^HK9gVhI5h*jD9K8qaHHKyKB*chbw{QXOad`C>sDUjIR7fi~cL(RsT>>Gq0>GV@{@S$|e<WFFu=+2fHCoAfxIr+9mQjL?-6ExbKa_qu-qK5p<bQwyZiy5;PfgF+UIgPL!ag!fWmhD7)Oq4`_8%`3W)&u+m_QW1;Gh#$GS?s(K(Z?RrUKRl|#{Pt)W}$4@%y9gm^Jn8Mdpzy_HJYW+0?P~wTTrFlGJ$;X1ZUrp420}|Rh1}{|zmIDGY^)V0|ltPc`ebj|Jf(<cEZ`s)iFQf0mvKgqSVQB#`6W@=cwTwv!#Zs0AYOyriae#;35AA$xs5Z_B9S2oHPYjm{zV3pb;tb`>wwXcdM(fFK=!QA*XOz6AkbKM9&@0>(dyrEf_DKSlX&Zu!a0nxomUs<yTfL5MlW1BqV?QY;O>19AGbkyqzr&ZwaD$}g0m~BCt-QLM@eL7=2!z18hiR{}OJ9lL2L8QYy(tOR(T8YByTpU|$a;6Qh-nAO(oda%hO;o%Ev>8aA=^O17Wb*s!N(L9%e6zW-2fJy9eW3c@aFb&aR{&HK8}Lhw@TiSe$C8*kd(BImYCxB#pk9$J@e3TCka!2I&UX>+wk5miL1C%J*+^t6}h-U^c%rM@v4<sI2^u~<`snEm{4R-%Y2fu241yH&Mj5%HoanngXl|;jpI^Bx&YYzLw{xD0toR2^vrFYwmZ9ltDn4$Vu9RXO9CBg0bUEr%~Dj`-WM-mUE3MkVe8D}9rk3YptCFQ6bsyz@!1_*eBgA=86zU!D2LgY8@eQioVG(}H@N{*moRO9ePneB&}CCpQ^36|u;JKnY@>0%Hk#UahA+u`R)vX7o<E|ra0|b@Nxn%gj|;nkDcwAe#5M}DtI`P0SBO?voIhy$`Xs7AK?a<#*~llpLJ<G5(qqR{_YYmFtdQzsr5+!jNbHHa|3ga^%)l!`w(nTL9b-@O=hOB5z<7du@r9E4&aoW$9!0%{H-ZCYeVSXo_)U6a^dF()3-sU+WX0l`=V8^&h9(p_9Z}MMd;wxwYRzDX&<n|E+M7pzLahj8gE_U5WLx@1UxLcXw53U(iuICawvs`jqVrg>sH@#4(;5y(CAsYLU}+Pe$IGaxqH&~rOeZA_AI_EurwRyzRh4Y}iD7Ny$tB{eV<V)z0~7$_xLzJW)GJte0~XZP%Q}4<L)PDT_A@X<-jhq$xij$}7)l1_eCgv>0O~yU0%-SX_qBA2E)Zr)(CReJ?F7NAVF1Wh<|U<$0r}q`En!<tMf6tt<CKRAjD|AanH2F5`HN&@i?32~^$Z7}E7{x@e_<N0fD+BM3@ep1me<-?n1YVQKOZA*@*g}?W6PQU>0b(L4A}Yb=H8W5FDjkO^+Zje66vBU!n^pLw8YlU;&QL2^bz`YP=VJsD5TY5B}XZQldMQIXp`m8RqFY89noJ`G!f~*5VbaGz-uri#`s9g-~T*Khl^IU5uuIMgD37M9!^UO&Rs(VlVXPS)IPIw=#1JD*1hq`1pJ<Wcz`+<7-o1_2^{vQv^V7DcVk1$q2WUL-#3fuq>Jt<8%2x>0$OaoA9js4!G*?`rFE<%6iJSS+cb>(A6hJ_#p8qvOq*4UwT63dKlbD$jFX~Eo@D2;Meh}4;qrcDN9a?_8g!hv4<ze4r2Tpb0r7zfk7*qcuYn`sd|m8#tNfk0W^%57M*cRqv1;kaPD~K3FC}`EC_IV@R$(%LyH_IA^!b~Cbd9rXOR@b#uh>f68kLCmg$L$dvzwR1&;uQ~REx!+vH3!sGzpB9%@&1(`r84PS=i{Qr7&z!k+7DfN(f^q_8#<ox#5F5PcSuma0Ox~U}O72HGfsGZSZ5^<UbOt;W)ufN{C(1c@M~GfKM~BR|?r(i9%Da^)E!?*|bLjnR1KP#RgX;>momSZKk?#Hc&80#b99FqNWteCJw)YWgyN~RBBmH)_L(?8MD@*UT-K5^l;2s^H~5*o&!`Dn83dDadzKq69`q4l3`?obpP?zW%Yuf#_9R6+;kg>KTHy=x86h*6<GNOJ;b=Bg**qD-_nsET<5tVpC~(4mAFGCko%c;w27hpzofm{!o(ig&W!huGC{vKgDTvfL$zSH>pm(j68^(Qm`E|XO<YcuFyB{6ioy_)lvvI=e;ScnZ&lWx3xpC4_FVJ@bYbV>^Xz7t0s~4S=NxUo+J3!SxX|t;zQ=J=d9xVL2#*xx)F^cD$rzVPU}h9D9R+!TYeB5$d-P$3z7M@6o5t;tqlV)(vA`fIO)hq8MT<Egjy$=vXenK$gLA$>b>}}!^Ri6L{4ntf2(-3-nDM8CVYZ3@z7g2yJ+rn-KICAC>onEMDyZCPvVs&wI@vLqiwRtKZTrTd;a9$e5#UhK`9mn9qBQRIkVcg1O<Z%ybVhaS76e~5p1(15gE}5<z<4C_zISP8IPVNu9gEw@ZprlA1KFH9x=9Te&@G>d?EL)T-vj^%1yvcPkhJy2ESFun?)jOBP&rA&rPrcnbhev+a1Z2erpNEyV17UNjExVH-w=J>P6fC?dVBK|X=WXhkr6<!h@%xQ2{mCR1os}v#84~d7%Fo(+*ja9ZeR#RP@9Ep2d6Frd~L-}X*|6=KmVA2g5JDq$l9Bm-UZyaS5hv+Zj<BDwaU<<l#L}EaBd@xkLju<Rl+<VQF}n2T)||XT!l`EApMd}AC-j>G8}7O2)5JTy+ldfEV>&LG0yQf>~-KPrS7uI2oe}<qgR-IEqI@35NSA<{E%7KQn}Cs_C#w_4kVp}Tr@19BvtMV9=#Cd>bh}>IzK-bFClCX4A)gXit1cK>gK)7TAky}<_x~X^v2~-bYe$TB=QLZGBPM>SQ5}-awDXAH-M$!i0QN;7%!(-nlGWN>dsgr{EvqGg(7K&QxogN-aL5Cc!MUE;ao4mk;g|h4a%tYKVv=yEgs~qK`<ND!KjRw{TsSHl-PZmsF-D#rC=)K$Yz<n+ja&Cgg0V}Ut`a>_wJ#?`|lbBflDC@a_|tWRj;7UcF0v^XxD|JWk<Nz5-2A`SOtQY6N?1IEqG)}pFKu8BZc^i9)jlN6^jT1x1q42;(Kj(dD1Sm<(SEZXAVY4&yq+sR*gCUH*!Ro$jotBkCU+e%-G&r=Fkny9FZZVrSr(<A7;j%pGRX7zyF)YG6%Z7z~W2jMf|qiP~JP*1O{pt9A+)I_0?77$b%8SkGdlM)EN5cG^8Wz4M^^0U${-qprGyC4B`R_4}byVcqw40j{D~tv=f+ib>n<I)iu2C7||V^@1Ol<w(&eVkZPEpMxcG7<jjSR`%Y_O>ko7h;8}GQF&wn|`Z6zW4VD%Ts+A#I7Zn9Ahue-2!pJ0sQ)~Ie*n9QK6#8AYJrZ?O*C#%2sYt2QeMp)JC^2`QGe^mY2o-4s1Z1F33S=Fqz~c0JPI!gi#v$p3owdm)ahE&4Tq>2irY`sS;24|S99M3^;uoIac`CaA@reK;ri@Edx{AsM)O=Mb|Ic?U+gMI&zQJX|<|_J)^<;VMe@Q|zhh62Fk&tl~gdblMNkx#TccbJ>kjdj*u4im!mQQ!(qK%FVFCDJ<kw&L^<f;-jAI%Lso0r>y_^}UzWe>-E#7EiHGvksXR@N?rR*wI;*I$y5ZqTwl&jf=NQHXlm0Z3%q5*h?%j0+4`s0pl&+@5@j1#t!bIu#Nk&!Qx#Go9+dGkzPbYM~(@^+<?k=w75+5-O`t1N-`aW#HP<xYl|hC3h!6lUC3efG!L-0DjPbgR|1h{w~xnnDZZ}9Zm)IZ4tcPdS(y9QSf*SBoafnPLYHp>YLtyBd5K7aJh~Qb?_33p9=ifc`bHRL5)JFX^0ZUzQHnyULjav5M`q*>;=N8>|7Qyn?R+B)k|@KOJL86{=Ez-`<0oEH4hLK$<#XBS*>xEIj1-T+&dn)iou<4sOKku2w1$4PEdnbhQ>5)K!uyK3a2rSsvpi$Wo0qxbZioEPZDm>UyuPl_OoH~pMdb7Y>^S&i15>ikdtKYlT3FN?>J||qO8Bs*9Th6f-RRt*f1ub;l@mXPZ1eLoZy--A3c5C=c5}RMk>wm(Z<0e6Y)1quq*uNa&f&ug1hJnf0rN_fZ*(pQ@_Kd)_H++<g5<S{^eU*mn?r9tvIn`8Uy8N+dWu7Vmf+3@xz!DuccOeRD#Wno^uGt-G73IcaQLZJ&0_RE)?}I_d?m=_L$F6Q2%5Q6kz3{Dbk3bZoIDNLm`s>42&v0k;Mwan~CMNAGxlq;h-8-y@s-Z&=9O?e}vV!mq{f=Ab#5Ok?wxX7UUUgeF-#fy1+(;cUNzN;^kh+QydrG?L7m5>MigH!i5>NI(7-O=dE6%NhX`&`O3p?*z_-x1;;d8on{6X_(pt{v6M}R>qjg3CR@{N6^Y?*ac<Rc^)N9KP%jqIo^o!Qx_fvHa0@=X@#sYMz%x2SUOAb8pYh88hLt-(!ew%Yt<);R=h77%D{8}J4u&>SN<~IDp(37MEA=#7<Wh39w^TyPc3|WDYW7`i8ls$9F7-t#NU%;u3zl=;mQ3;yK!$2{Gqm~5;35b{y_Ojcqn#PvZH$BX2(20hVN0+hUkAI~alHNculDm>l^IGBR(Jm{H<cOGd2#Xn%!8IDp+C>t!z3)?gBaRm3q+ERgu9m_S4}~o4(C9MTax?+t_FG;T!(Y$RS+_9FT;|I5AJ%(@$I{*DI<h=6MNYxGnSBLF`@*V3uM7Kq>EUM>E6yVrx)#SS0JB}r|Leu3}iY&({cd;V~s$EB7Oh*#?dJd_R)(ow&jx|@Yq4^1+Tk8U#$ds#A&i5N<Iuu{-=CR@2xd_y%0rC+ua63;rY9nZPckedz()ps$fS}-i1BEu<h7a_RQCO4(eX!F)~?>uZKE2RyBJ2t$?w?^%MD+Z_=SBsIETkqzF_KyR#AKAs;?O@MPD4^0Y7*3P9*KM9dY*&kko4lDSI#^6S8F87aoqLZDG*@ge6K5hxjn)gu5vuc5ea?msMfqLm62l!o>XJdZh)hMTKqYDm=8{|?*Gu;eHJ$WPs+kf<O9f@1_R`%Fn5UrPReYcZ&&`)$dAX@w=Dd5Q`g9WwMpjUgdd3Sf3U6*76O_?65amYXZ<xls-ot<Z?4VuuGV>i}`}&Yx6Daq@+|bp>a5xt`)G2l$27NQUQt1VQo`cx?}b@`P1LT>y5hP<34Y*`8(I*fv6?$XNXC41x6ibmyImy1szGDfyI#byKId+<MKsbwYxG&$7~nnLX$b)<nW}84a$U6BIq#k}cNi*wsIFz}&#a$mkgH?;eS3BH7pq`ao#v*}HTUwJkI)Q;-%`e26N?0#Rf@Xoh)83#OcHN`et@IfyjFi8jkE0E-c_Sr$_HEZgkgpy*jJpO+G?SSSs<i?E5n-#Ce?f!HY#jlmgS2agz<*6dh?70(wIU^=%!ZrL$=!aWmSNIAAD-7d*R(UMlhwG76yDvN~m{=iMc(<S~M=`)3<P-UguLs0)FJRyKXd{_{Ka~8vP1Bua>U`?%xI+3G@&c|qB9qv(@h!r}yxaX7-?8HKP_F#y7xSzOdhTm%MXCA;8<!Ore4c$sW5FPN_gz0yXViZcjSkcyD_eam8LdIiE?Y3o56ziygq89DW>7m=`lt&XN_(ogcZ;O~JE_AcW)f{JFs`PCX(W&aO7-z2fO#KX|hCC`PFuRAffT^x&S82ZX8Q?L{lEu@~p%g?K)L8+XV<3@CV{~3|y|RRqj*J~;n&>x<l_uzYEvhUwFe;??O!iYRgvHOc6=PIWFxx54O#Rv^(I)-PrYrL)QWOZ<Qh}4~E{mb%sJ7avjQys^l#7h=hnna+RuU66(IscrF#Xld6aw)<#2-43+)Ki5heFA<jdCHdWd8uIl+}fq+vraN_Oe2(mjrE*eJ5{4N*|R~8n&79n|{e>iEuB%pDh|*RHr;KbKx##7A7MgW+eEKCMWc)5>Y2<xLiT)LQTtkG4ELwlI`G;|DcE|kB_daXm?VpTta2Ax1Y<XbPT|(txZ6Rj`uV%c9aHwj7$e(NYQ|EiKvXbq;Tb%MSwo9;TW*M(XL?d)dXo2C0tF~5iOQu_pw#jCndqNjtzhC=5Z-SB1GfyV@`5ScCiqv2!Ikzs~&0y4;W_6hKWJfI6m1hukWKcGY0>!2!ViHE+{s|oFQ~$^o*XoP-;*?CN;_?r5O>QlJd)s2XnLpczt0Y`aOi>TO=vP$<K}^*MUV)jbFud9A<6j$u_Z%G{kXr!5|q)8Z<79G(;#y8m^ZfEIj-QgVG}nlqOjPY2%)M<<o&20(OWBX*dB@WC|r@LH>r$6Z=6e63uZIjY=MYv0cH@5Ds8lQeRc#Dmx_!3VakU(xlgHI3=Xu6v(Gexc=s#Sn11w4pW6Dp2I#`!1?T@K8{`0kU_Ckt3cG0tpa^jSF8L=uA-O1*0carWyhDerk~Wb+gxIXhIM!o1ru0n^C;owTr~w^v0`Nfam!?x`1c~gJO<H6VSm_s4Dw@8j<j*qg2-6zCeDW^ev1{O%K=3CzBcCfETMelIUzzZlwk7HUl?X0e1Fs+RpOVoM5u|e!Ln4pO}vU#f_H1UFwRBDTB~Wn*tsPh@As0!4rs`kpEiYDec0)oFTeVj_y1-9>?ukxp7!iZL;_`BW~es+Xc)GEfJ|J<?8;Z(xo0|`>?@ANK^11J3Xv!0&WvmL@D_2mHA8K12Hm>YfI|`QJ#alg5&=)zMmbj}g+geEPH(tmlY216@%U*rlDX7ZD_Ji(dWDsFzb*?-XvKbmJNpnF-eszH3MkY@k(#_tQ;grtH0sVoW;tGIwh>1h)RUnQ^N>hvyXF)M;RJMRkY<r0MT`A!zw-w6IllnH($N%0A;;=o_iV)@9_Rz1f<KVot++f4iQ_ShtSC>XU>Sw^XcfIR<58ra#*F=;xr#APWSa>9r$Y)x##!hwvZubqJtB0+-1XaiLJ1%kASVu&qf@i4MTN)&nOOd~K`7Hl9RTgdA+~S-%6fD6w4Ux?`ag~S@5f=2DH3|<@5g$MyJWQ^Ajyyae8xo7U3Xkao^4>yK?v?%I*A>d&Jk~N(v0wY=7yK2Lv<PJJEK_8Ea9WJTF-_B9=*KSXDf!egsOHzp`f}PYCIaTOQz6fn#Y#gYcWWT#ESA2f>q4?hSL>I_#YJ|DIVo+&ft;GVJ_;x5X!M<aVY=4phS8GF$<qK?b`ov5=pWP>aQ{Ixe}VK^!**qZ}C|Eo7x9)y3Q&Iriww_-4B)JkFrN9cpF8Uwh+|uQ<mZ$@X*M*s-g3<PY1?nWud$(!HkB3bRz(Q4u>%dS<9W+^wVN{eafkL!pK*gk$JEqWmCc0D%wBBfuO@*oj-GIkUX&>!em0FbA*KE2ykzXyg6@bSwj&XTfF4~L09D(!j^u@xv{WuRDP6?OQU8Y-DJ(N10f{<RSha<q;}0>d+z#mBuk@57j}@&*ojmFsP4#;q;2ZW0!5->7sx+JOf+i-uG6&mPiQTQ8!<4V_zb>RwzPH0OJOiw`&7<GGcGjjb)QvcaLhlu4!k9bbQ#uv_@DU7^EAX4@4;gf+c%6Ty10K5I^~okS`<CAzw-mHg}y#CA48k7dfl7-=jU=Ldj9i;o}nm--klba;IOEDIbsR3Ug9_nmF6U>;DSQr!E+v$;Hok!glm-j&qGPLRT6IyLOy#^ziXB%nFF_HQ=%cS`t4HGKGa)HO$2^MxBPtu;lS^^F0d-f@t{Pye$MY$AsYWaECF&_ZVr<ez64H}ax(`Yc!l_xkc90BWlve<sN&1n?VV`yeEgu{&?vEZ+_azFE>nLi^tF`A;QtOrLr?!yH6ZP6&>49Y_6$+oMpVY5=uy$)QBeAV><O%U>7&rmU#9H+c)vhLjAMAM&NFC3E)L^Qsh{vize@a3CjOw;^-7({?5*$&pnpj%8Cz0cm#_vRd6N<4;ZlM~Bv64I&MWsVFrTH&p{_)B)?xp>f)g-m4@+qNfk?`;Z;T%V?FDT=C7KckY6upD-u8>K>xC;nD44?C>tKpjx^CM_s&KgVLxg>}{L`lNWQk6j67T0s|7}YW{MdTOw31(rA(vww+~+6vejl@O>jnrEKMX1h?16ZLDQ;qHIXysHC^JVbHH<#U|2-7n^Ei#~P1+fQ8QOLV1o;unsvqeRcx-_ok5}M&hN$StX20IeC#KU;GTu}#@ng3N9)b=nrb{G_V~`LbL|-m~r&GBNh-!=&?uY9P&aPX^f8kpbifV5_vA!G>LB^#i*gEa1O0A4V9p{OVaTSC0Tm8;c8AB`?%AH(|;ZLB*cHTYmX+<gHgaYky0g%6!xkK+GMyX_b*J!yzQ|P8%n9SV~GNAU?-NS@8G7@T}LVKc8Kzj1pt0!#mpLxlKBXl{Pa01~R@vzXjb{mfcRTR|l7ArDN?TtN(Ff8(BW#+PXy3*Vd24Qc`9gXPinwlenw|rzSeLmi0eQ~^nz@i4KP>{r=r|HJhuV3(J7-APM{EOSb#h+AXjZcEVM-5x0&s}}!T`*6v`2Lk_S6>|(x5N@#H1KW2tH%VGGHUxX+hJ`u=>jB>Nogp*r?;LTmrFBdk+bTPe5@?HoE_`n)_-U6;<>}NzE>bA4n+)^MWQLIas(1>qk@%%h!`cyOe!wicSEKQ$N?LbM&!p?MVZl!P#VU=-t{CB7ebG5(kL3k3d$wQXJQP_To$<%ODp=;!)VO!+2)iDX-Dn@cuj3ANgF^2$7;&CVSnpVgz%~eG5G%up)P{f_$7x1rB7kEZc|AI9(d{@G4~|V6_8ca+`+8$jgRFU$!paVnNz=+QO1X2mxk`|QkG;kMN5d5^I{k@f$oJDf!*)w2GL^3MMm(=1O<o_<Xiox^e&J3z$J_5a<_cTpHz^+`-g=a)ZhhLbdx|Yj!XW0K}VWbi8AU9vt{jKb-dWzEZjEY^O}MjcJ-zV^%dtOTmQ?ag}kLg;Qq>h$+hm_oG`vNrzf5%KD7c=FIvU*%4VO6&rkGy+eyGq+quLa7v>`(=NS<W>mVX4n$AG19BhTYur*CYfZpZL%BL9ie~Zbg^FwJK6Y#6AvBIycC0W&?LfnoYZi-dci99%oz=^5o-BMev;H6zAF)#IaDTr-5kpbjASrLo=1eq1?&p9FoZsw#na5u=FA>Cx{c5PPv;Q?3k6`dh+1k?CisGo20s((`^so_gKSA5d>1EcU|%co)981AKqAuP~=`9I!&{5SYy5qwY@n(YU&uL{9=vD)<tyM&e|IFRw7a6Z7IJ9u_?Sc&I`oe+}g?_X2impIl42PM&B4n+EpIgoRkgtJ&uZ?s5nZ1?)BW7&Ink*0VSs+6E%jRW)}7oxj-Us(Vv`Oyo(_P{tdq0*TuIL;LaGfEPNTWOC(<_Jn0(PhFRy*TLvqTh<rtr70jxu_pEp8LUt6|mH1T3D)=1_D*3I<l3^VjqZsSZe9jSgLQ5rFv6Ww|25r!IriHWPa^6@@Jt>#BQn+0G3Ivp>wYA1k?O3F&T)Qbs_M9JsKg?>3m8cb+N$qVuU`H1J8;4pjCNBS;*wlYL(?!cj<~Oga_t@5M6h`5Xy5Q%rFXD3(U5w3cZx9!75-pMQdL|_*iTGMfULJPwF4@Mkv4Pq=k<Ii=?yJ0{aI%B1k!q^A=Wn@k8yZhiYP;W$526hZH5%OH~L#VRBwmvo2L8)X@yP;}60**V9A2uk2ClI6$ZtFw2QOwv}365N8kjG^WyAMXNWa?hmgeEWxX4TRp?mUmzO{sYBk>$?4WZlUWvEyw1UTmrmkNTT@S50d`z<R`HedhX%1`>~i8`TqsGHsFW$YM~EV^=2du)-U&lCaQRjCg2Wij;_Vas(W|DHKd#uEMJLoak%lC0UdD~07N)%@`(Ef3TgMK=H~Wcb5-$&jMP>IzYfI`VEGqGl(#&)jsoAeBp|u+lG;g2^*AO4h>@?rT2V~f6Ff;9QU#JzN#RRH6+2YUZ0x~`MtWNdEA({(r=46jv?nrACXPVBRKEahWoV>s6+Tpm64--)Z`bDpuJJ;H7H0Dof-k~UoBz$SpABOlLVR3W#<-`vE4XM)9Q;|TTdS$Z2J@em1mV7_0kW4%Tjm4zYpr+igDgygMRUP&C+rj<9ThcD9Q7LCB^r8ST9uB)Lw0@XvJvOzzO`q-1Fj#z}^=Oh07pSY`l0&d{T;R1`C6XyjprXz!-+vR}@ZEDDCRCunrOoq3*z184#2cV+SKtugQ>yGly+{`sKE<^b>w*ZGxcroxO??VtpA$bvtR`8Lq!Y9%T4{#GEkfM5A^*c=?JG3TWxS$65={&Ds|MxdklXHbrVr=2qs<%;&?krq;#>+nNEeM_sEo~7RzJy^#b^MsX@$MAj*UHKWa?th*Z+?hPbUmy>}Zy;b-udpd_34^%+^COHm09$Ij6C=K41ub?mst4eeFX5QSmRN4#O9d_xl;xZ-w-rr~z5V1ybp7Xbp0-JyoaHXT=O=Y$EDhk^N}5?MLfGJDxt*Em?7t>XUItP9z!M4I5hGcC0qXLm%w&)q)hS(~hEn21yJrNBv8ZR#BwTF=h#BQ^4w?IK!}~&3QBx*6i~1+NWG8hm^)*e@1q6{Rii*DRTr%OIvLIfl1H@pxogIU&{A5^cj}h83lvuwX@!Of=J~QR)~AUmS%XsC7?L9+u&ZJ*3jA3Rz8de7crJB2yVqG1(D~GLmZd2XY{Zu&?Owr9Bs%ynjkN$sN(vh+fLu^P(VCzg05ZRZKqD>yxH{T-5At$mZxXS%I{pjQpFyg5G)_(dTS><J|*pspjSwNv1H(V<JWEEXueyPzS#qj)^7e$c0f&0TWPz+Bg8O{_JgI$Kq)G{)wR8qfoOaYb1Jm#WB+yUHIzS~(hqv;vG&hV-sN!SPj+#O0IS<}Y;qRbd!kZ;YBx%c7tIZTREEG!=o&iQya_R8M-&?(bQ&%O9Wdje!!L8resCedHXEdhg3+UNiRB|Eu*jF#LLDI3QWj0y&#LEL6E}JTo=>EgPDpYR{8pfPZ|pp4w9=dn`NEs{-P5VJ{5^y=_@FLlM-5tW$@c?Gs_BgIII5aj)00H(^!Dc6K6xNpIn%k3qF*~RyUXf1LlTbZDZJ)l5`;;+DsfUtvGz}^5Fm3nA1=p*{%U!ufWOM|^|4n5>f*azNv}3SDKL_N)cD%)i9ip&Nz8iOdzkB)Q%<~G!Ui1W6bGdIj%9$hr@FxhWHaG4lyp&$AC^zs!t7|zf=a74_4xESb`PFsD*pVf8Us@Fzvh?&T=p|BrzbDPm~VSK=VL9!!Nk(svM;l8gOJ1B+1+D2ei+eWfg=K3Tsb{g=@(kGwFC(m4T2%iZtZR?L-Eb{mysn}4V{U){#k7cnKCp>pm<~=k1U$Z9J|Sk9rJ!ZvLU=G7uP0{AmnIBSc;MwpwvJI5Yd%N-MS&?R4G*u*a<Yu8YFOK#KhnPQ|9i3{vWnWWRp#J_D>*0CwKsaf#0|!f0LPZCY6A{HR0Otf#w9ccC@12(4CH1?2%@Lb4u4otUX~yq2lP-kcVAo8dZ=<|6nk*py|XZ8A33Z1y|11CjByj0tL{6T3o#yS%^c{9VJ4ldzfKE_EbWGam+76;Z->FL3}-m`iab7BqU{EeSe4j*PpTsZjJre6z&Rhje2gUrT<E{DZyZ90cRnaqKb*PKn0gj7no~tM!jv~{ADD3AE1F+GZnTqZI?g`99VO#RLO@VFm-lpj+y+RF_CHoI#$P==!N%_HXurigE$95jv8vB*i8<!L!j8EEl=y6C{j?sGL{X#`G+S^w8A{5cWBM*Cb7@SsZky@+0`Qw*1F(-Otj}<Ss^7;FCcAej*9qwN-K?|O_Vj(I;&!QIC5fo+jMP{&V?#T%+)l!m4H1Sk_)+|TE##Wbl}>Go>WVZP`@LelMnQKof*(i+7fbg&M030|HsH`8VZs<w9AP{9*qzQj^}>WYm)cXR0TDq)zz>{wB);WTRy(E1ecK&L4t=dznUyBFj<yIi!?dXsRz$qbVVa{x>)^M<k;OILmiZKMRA;dY&iW?sA_#rsb0@=03_{l-g7WrM+Yi=ai&3Gnqu%pl4VJP+i1`I|86M7tT!HkloJT4EFCEXg&aS9M{QF~V<D>bv_W_MW!+l$E4g8SHYZxtXtexRrgN;5kS+e~oHvt3Zov!zf1KeTrVs7HX~9F88R%rVx2o|RFsSK0)g(TUv-K<5^;;qMuJyNTKw$gL6n$iI9k!ey1~`i1HtY<fnwiMx!{;AGtAye=5+!%6T$VR5?F%Ndv+|=0@@c$}_)yl~2Wr}v#5WMJN?g!jU*#3Gz{(CfKT6yz{96cggOH0lXTd;XJFiV>u%!QE%Ww+E1?YhR%@Qt$I~gv31Ajg@5$+qp@zmFmJ@8`e526n6>BxBN27|E9jjAA%@7YRCGJ-q&wVCofuRwNdq8(=1Z-%G!PmuK!4Xo<W%*^W2Owyj<Ti|KJ5{vGWmbfn_=3wpYdl^8BanT3grzKe|uql`kBfsM2FI)H5N$}7yr;g-AIF@|{&(rJ2{97633iO&b8z6oh{_o7(knt!$fI)Z7+&ri_ldT2iYMf-&g^taihyO)NQtuff_{ZxVko;)_RVNTL@B=dQet+_kiU4_}jh?*@z~>eA;BUA9f0;~M^i(@Q`X~h(n7uXQXg_c~%ak#r(Stu*_1J`ZXn)L|D?U2@KN$ocR{MZ2&U&V-+^WsTdGr!;m0jhBK{5o-z&lWsVJKktQ3484bAuaI!Zb64$uYUk7<zV&F(=$LMay<h3~Yp){lgTq29CMjjsclfVvSSbkTGk?jxBsDY9vkPLsCjh3fpvbL9;n<7ZwaR^h1r(Fax=;p6u>fpllQuk}l2x9^FQ*ECZn!&rYi0BQ^c{n+6hHcCP{LpdKWzT$PVChKJ83Mu~Ec)n2EW^7eyXdRQ>2Nmc}!0u?~8iSMvGFyv3ONMJ@qrPI{{d2=fYBVV#&VKf#%Z{cG}%(lf!ai1+!T2j2=^|<Pir;K|(NNkbXt_MQr(!^Z72FncOqguUSH_ui<_6SIM+Ugm2V)hAhV&=&{Uxd`oxc0t+z#hn;=lej`9@R`0X_kA2_U{M<yf`NXp3DO!l)*1SM9F2jp+ZU=91AkK77v1j{lQWvyXI8E1}MaB7IBW1IqB4~LDuG@d2fhjuyVs6PI2zB4etjMq;lgZCe9WF`vqng;te1(qjSmIL!oT+^biDay{g&<FTp}~_|O4LQCXxETf!wpgrxQg{dF&^RT!C+Z*4NS<vrFvJd(ubv(_qNo>M6Qt_}G5Lc2ZuzioBb95(%RWsCmh;1Bqgnv|#p&on4egW^7Pg)xW_JD;mjyS+acGd5rte0+hn@p^SVS_ilsZ8tzlA)BKTgNz9!e)kyXJi-+X_0{qv)ygG}1_TQ#VWaWqNQomZ5wOG<B!EbHqK0PAN+e^ugTj)%gpUU#_1osy)##Q$fg>X0eBB@_Q#sqH+FB=i+U{gs@z^CgS~e(_;rRb6h^BGLs`z7t!kW84)Pm)wpvi`(5ZLlF5^XYAboZP)o{IXk;%~%^$0Z@c%I2dZI@FJG1>IV)^x(MOY=@m>@+#7GC#Jedh+Z&9;)=)SM>b@FKVpm(>YT8)2LgQTNva+eE#AS`eHrZ7?9~SJJ$?r%3IR6_sNdJGwa(b|EJT}`N)B}536X_@0tyW?5o5HZ;wFTOaMoC@d2P0NZc@Kv_T`~$OPX<SqV<BB+Df<yprI}pF>^}X*u-jCQ9uBUnid(Ddy3LbUD<4Z@xR(&GG?5)M1!xqK&$r!v@R*d8XFY7>d&>%932fPvZ@88P0|q3V}+T0%F8YoQ|C{ngn2+A`%Mqfs$07H19IeLmNuXxzq4-g0|7nP9z$p&zh5z#tI5?27S&|mg<b*Pv3@p!*g<1&>Y(Go2MowBw;g#c3H|1QfXe}GycHBK$H(qSXfj_5CVXQM1zk?RGXx>11wgj2AVR!l5L?R(8f!#BXj{kU*32)3r{6P|pre}Ny=+9)g$olHHijQfp&;nuGj)TC4FCp<RK*Ul+iCPa$eioVR>To*Ga+k(_K;_$g*f7M7$%?s(J<CTWTrLS^9-V~!kPpN2mrVlOZA`JA+P&+Vhz{6sjE*V3c82>XFFUfNN6AmJ*h_JgOm2{=}Y4(bRTvB?sV4Z83BrL?FrDpo1zT<2;S7fg#BM{wr`)A7mhU^QHJNUDS9Gp60SHa5@l$E5i#J3plILc_=H=c{JBrM;lbZ*R!=ZpH&aP)rR}emhud(By<ARedDJ<z=tYNvm(l8N3I++ur|UA|a+SF+3Op#vc7*}wR~pqa;-J53_)W&29*gRTlwn+$vM56N@N^gP5{&^xl|#1Dd#&rAX(ku3B)Wj8P`n@)$}PN-BN+O-?ii?xqhYUJ15%|R%SC!y3eF*=viSTbf(n4F5i*DhOAx1KgYBt_JkT{>{M>J&$;JBI+1$q}&8`yg?t`@U=DTt6c_Y>5%Zd$MU}NI_Pz_W_Y~|=Qk6)?;pxpPNh%x`6Q($h%@V1K}EL&3Qu{pTE`|#GqP}Ig~D%b@eIEC<0-;S%&^jo*U`Ie`X(C9$?%Wf{i#Mj8$n6`AE!)i*H1<3(Gm_P2oR1hEmL^Fq`%1IcVv$70>pQ3@Q7X(Gq)D~7E(sF_5zj5cX8;r|tV)VRB-Pm435Sc%uH7YS2r_*Lpb49Q|<On8#3EC!lRbcb#-J(IYh5n@#T&bFiX<g8;-Dkxx58_pIjOKL!MNM^7tc5onZUDTXC-;k4z020$BK(DJ#TMq<*eGwQ52XW3LXzpV^fp&^Gfgmyt_%^(za)U_{5(Ror@@76d07i~%&WGqW`ZBkZmK33tquaGa<)%GmcHgHa6zDM`7gRtV8SE^i=P-_&LE!>w+>)F7lAkwPE1Q=S@h4}82EV&G`fU{<$AW-{8rK>Fz12Z+JHaGU48rj=J479yL4s=71$wZ{6t4(eX`zgrPP_hZ5k(mdFE_`-!ibQ;TQ1#6?<~eJ;3@~$I3aGR{!p9*dG?TjKT|%^bGs$iEYg&0gl&h*LH0YO+FfJD1s3k*x&R|7j)pVEY}9LK28DX0`SL&SUiJZ+Qa2I9q_(nB=rfAGzAVVK>Nk|*a<g^bCR&^Im^W>9X=g!n~5%41sP*7=j%K;0%I}u70#C+s0Jf}9R)UL^50m&$APYfVu!q6Eu08FBdbhzz}IG(*lzMXfdLnP26;<DiUMwOcA7}&DTy`w4k1b``Wi)`4G=_IPazKrA=7Q6TNYp{5WG$;sW51p{U3FWIDD`p31wsqJ3n@mY$`?jS-n5d-Mzas60~X1`AK9c-Nb$*1S$<Oe2+R8?(k?m`TWI?$T)JPW>fT`QOFAh{iiNYVsZI2@`t7=W4=!^!*$m_pl@@*D%YEMMk6EPn+|Y{8?U_sg&-P-lp2c_9%kQpBKkZ4$$f$oKy3~ge<QR$>DY5?b?eu)Rf$m4gYE-O6O)4woH`e1GY^mpg(Y3=BW;q(uNiD1NUkH&tH^zQt`*<Ubt#{w<Qa=_LP|g|)Jy@p%#;?Irp1rI<v@21-re*W`3)7Zo^YxTkMVHjVX;F(_YhQdz|O|WZD9}~<J9&409n#BtCOj6F|cm!kr(L-9I0?=L*K20;WCZMHf5x-xKOWt_WB_cygXphHTYV#S+I}8b_-t`AobqNVN2eWxD@&u4}qZCuNV)@syUcesk~jkmHksu$Qc4Myht790zw1yA5*41Hz<VZMS<6<2WxstHms%Oz+q};>SyG9rs`EFpBV=RN{1T})q?@SlAT7cfN{C0x!V-Ay%w^>Cq*`)p~FKqNtzi%Y{Fv<=@UizGt%%UTMAp(YM~Z|_MKkgPq;FwLg}5rl>E}Y3rEc_c*xn|?`DlG0Dp4a@7KG8vc?+$di=aRA76%<Ik)xtFM{9Ws+GBN9J5&nV9ba-$uv|0Gx`Wx!ze*x#1Wr(1#{{-|5&TO2Ac~s|NI8AZsiWUaP>a4w+Y2BC@eH=8x-7uF5&9YRc}{fy9g!n{%z^U&EMid;$M8QPt^e^%SIVH6T6N~oR>iRv%{`9?d$K1dFluj=42=!0#_YE=oW+xl<kI8snX)!jC|dfr-2$4)}yel#`Xq~3Doe4W2f|^Gn27aKGkWvTY(P>B--0PR==9X=|O->m!!HbTx7I2OIH;n*88TBlXJ)KLa3mXMFkI0GT%9H-y@Ug(vQJRYvw#gV@a28F<Ls;e3sz7PD-_HgRl%qlJ7}^9<-XQ*5IRtKHF?Q>XqtW*mylr>l|m=pN{whS@~`YB$W1uM1fr>OAyX0cLOsug?Lf|muSY^xPcp;s59`(N<};bS!ba<pQU&r>rM+nnl^`BbXmI6m7(GvQU~K}m@uxoVv%P84h5UJOh8rmpCTY5$@)0!#4w^$D#8L^>bDo_Hi;w)5j$F&`~L&!5--F_C=jtF<Ah@Os32xWL512K$L?PJB|b`h-fB))@eg>>l0yHET?4?qDgZuDE2%9vcgKydt#)%I0bkmJg@9dj3sPqL#C&Jt<^M-pkiioL@aTXeN?^VEFv*juM|v$N`c9e1a6kG1^V^P8Esx@R*%^emUg^v0@Ex=FWV?}CMTa$-CVDPufsr?m+Ku99%fzXHcAg8^<(WFY`O*-fyRz9E7cPZPMlV{f{XP_U0OBJ0f>>@vc#?ur?(H%jy4Vt0NLll*TDzr;?}USzZSZ}Cp6RR+O#TUEfwRX~x^M3J3p^O$QspkJK6`d5_3R%Z>Ih2qKgGq4$rNB=$+>@OIZ1|(6J3P1_4#mHq{GW!-!`UKnfhsJfS`c`?hzb+QvYyyFdC}0CEGzzFdKCyk1`ZU=u{HWfgM<<s16YTP~_XK#Z1mJ&47x4pgW+v{fB<4DYLrU{q23l{om?}B=z1DzolC&I}VBzc!mjQ{Q&efgTypt#t--a-wQgc&R$Lz+>`S4!rCC@Onk6G9|;kyBCB`txD|O1#j@}?Wo<FktB-J9nt>H)%DTjo!_6F=5jIMtO!6w#G+`c;4HiyX4ckb#rC!A-GC1RuuP_glyfwIYdB9|!IvXPej`sFZeAk36R*^Yjn8%IZdN5e_POpL+H`DyE#|Pq5%}|NlOdSj%U%2!$S7f@#lKagl6IU_iMlzj69k#w9pT20^Anq)-hEj-v=CN)}OMulFu88xb%K63_;BAyYGb&f?v&`P^JS+ucf3jZ;)q##V`QK@Fl3vCV@p*IU(mya^41(hchh;mm+6S?1F?poU>QV|IN}&hrJW$^Wc1)zobNIen`F#lM(<LGazdz2EVOdlFHKtPT_;*$Z=T`^G|8-Z+k6fhuHVUyl-oHsRZ7YENnKTEvfJ?}QWOwHEtp^-YWYXB2%99Lq(pHLRYpqV$>V{Q0v}FFbUIbQE<Rr)R0N30Qr+l>GTMFqbzgo)o?5rL=AYcd6Z&A(B{K963uXbQx_Ye5!7LyvPHDPx`7CO|53yAV^+K@rNeXTVs&c*VXC2j^B&ykG)ms5~ksjeNYFRcIHxX~s%ZNJ)kADl$^n}?L3P4_yWnHTzP-;X-$L}g2{ih~@52pOZgoBp{JNMa7M!zy#oyZit&L%KqK(;X+hVgzUCUJJv;&QVsjc|fZO2M4x}o{_Zx7b#;xXA?tX2s|HvxmSMq={dTH0@i9|E{i%`H8!aLMWjgx;!KgjZtGwM>xqFO9@|Ho1Eto1T{-B(OC;cIb9_TLLQL~f?O#)~6o3#WWz?$n*`yZx&i~kg>`4~uK=r4##aWdEmi%X_(j(C^!6IV&@p?tB6>W+tQ>_s`i;dQ?9Np?O=^)1zTs4?R{+Mm(Ts@iy7E{QC4WaP%-VZyqIq^cp(tJE=_|O_2<CgTz=vk$clSP(;!E9z&!3XB<XuC0SiB`E3$aox1h?M0t9Mq`*Q?YCRQB)g~h{;lcTPBn^{a-yCX@7_8R~6VfsZxCdRC87W0i(A?s1<^KgX5w8nhLDW08saYbg?qQir|T2`%*?kH>FA8Ha|7QEX!n|X98~2>K2c)NGBVPW02v>f_aK*VZzde)7O+e%bwCY6jz<uG^E0yHn;}Nys&n3pA%x@5-xz$=xkvm%&?dvo7>Ik5Ly?L+11z(7r)7aQ42+|WBC1|2FsT=DIGXmi!n<Jwa&pWmbUB*Nl>V5E(*CK^VmRI#OEBii3~HO3k}s5l<!F{pBQ}a(R@cc;IB}jCw3G;+Th-^lmfXXmnbod^z1ncIIRH<3R}aaWM0lf4z!1irCuW<p*|=sf+<u~_32mDx@>J<E!(9km!&UDJIS&~dft|OD_A5!KE{?EYWI^r&1;LFWzUUu%l;iCTUf?93kZGucW(+|-C&|-k(2a4D3q|D@y(Bf3ucl3*PRTrb{BRh6cT4#o%~RhgbXVx%Lkmmh>}i@?8((<XyUHH{pRy*%mQ(^dh;WR@WrfOOlGC^Q|2#Od|ZN}Y%O9*$ZO(iWptL@WSliIqJQ<5N3iEuoQdPc-u1MWsD;hGu{|dRYY3cQfvC=cDwaB-&R#0N7^nRnA34&Qt+F}mMcJCBL&V>c2Z75TQr8g@Wn86+@}WbnP~gk7T~wD+*!3OOdtxHaFqP5-SKboCxQnV8n$?5nL`CS;PgsYjfsImca>Uf0+H$D_5l;-U=KLQ+1_$d_-bfc6M48b+yyWv}6N!3D($+IKIvq>m8yHHgF4o-Lw=AzQkD%9Chft`*MLxRT@lm$#Si&CY$q+tT9{=9CY~GW@$%O&x#{2+_qWR7*nAD^8m0l<m3?X$sLm2qYkfYmu?`e|_h^}7ya#;3%&>WlBdo4Tmq(L+R58atbLSh;VKqc`H!7L=BR}tWpMb!7=P}iw$r>PN<P`v&6W#i?TWmp6^zl~hu_%0QT-X-)129E0ZLiEUIcL|S7zfyA2f3v$uX&e_8a=I(uyQQj;4zlaOSo<|OSx?7{ejgMEQEaWKV<j4y;HWx#EG<|3ve_39X5phJ62^xG$4hhdDRJ5D-=+kEj`z`E@*VS@PvXLA0=I8{3Wlk+ch6DY!@xsBJTs(%rbPkVh^WqBi6E&-v#1J>OE|N3o}U!Gx~NnQp2`|f>TT=~r3Fy+w`GWc+58B^jN*rv*<*-ng+xNtI7`s{((q4vAw}lh7RyB2|2*3l-loWu>C_MRNr%ZOb5V{m3xUWDO!^q(;rS3CHmhe2Epg_+Fn&ehB1Y@UdY&Rc@y7g)z>DIHSPRWx1A>j+s?2b!EELV$xnfDE{<MHs()rIXF3Mo^0xV`-=cTzb82x~sS=v3$U_{vxOz(eIRN}bf`FG27BFkxcgpm2gy6mdXwo@&GW&jlYGA~A`ub%=#z)eCv3CRHWvZzG!Z_fw`TAros-CJQ0th_%Kg>p0_4@4;a@q@H_-*dRaev;FRFPk~Qnq61kI6d4a^#*RqS&U`0SZze&Xuoc!H@RHNiNl1t0w^X0&<8^UeLbE|ap2BUwd5T;2Q-+nP=`N2R6)?KjM{<qlvvf9+Xapg9<%s+|CcZxoO{l|OijYszB=_XICEK~T0YvIYAe}gi++ZH5XpK~W1<%KoQGkn{(eKAK9L>|&vz8><Rpz*v-)wk&W)9dF2+X+?_v`|S{X=SO~Mt+8?2Vu>I=%O=tIZZdk$OjCYSRCtvvX1fk%9gsd8eSqmm{lPQ&u~zhYTXDi*ZWHe#QtSx0xHwMQbfP$4+B0w~R-^qP2cS*e%X;H8{%!)OLC+pz9gcy~f8_ezZBn)|JdW~h0>rmyG<Nsb*(ojWUC{7^XS;>LnDSC4t}=f0i4sngp?{_L%nCyA7x_0+t|pAyqqmjY#I(W_3vn3VCYXW-tPeuY~ylas6f)>jS*8i6Bfwt_;ABxwR>(z=|;b>kKb#dHj73N#}wO>sd-=ohq>&~6>JJ{jk>5MB)$D?>vAVZUtgF>|F4q*@dg)Ux`V_aeVY;2J#jO=_Gdb)dev_XQMteAmTmz(Iigqb0X*+j{E^30yQNr}nH1a?x0DX)YT2H)M~DylC`&?wE#(r!y-bHM4fD<%^zMsOL}ptmZp)E#bv=CMiq82!V!qr$1W7!Y1XP=r+o^;j#%?AAzjG2@_9#DJ=nz3ZRm?vks6r^#2p?$JT+%C(AE8_TW3af0F>oxQP5#DF-Unc~AT2!QAq_h^xPq-LU#MM)WAr3!4p9WcAMV>#$N|K6Kbp?i<=r+6rxeuFXL2Z91eW{rK&p0oG$$gdJ>`*w?oy;O4ff{eMM(bt2ZP6yS%FKXJa;xgWe-ZVQ1<xk=97<o`!>19eblgxL)yYG<Z0Ag@^x(umKIXM`~8RVsYmsCTOM2_s}PNqNruxdyz4$MfY4xEXea;Tu}UP8$iK3%7d{l6E7-Jr8L~l!J&n(8ET1p=wc~09NM6$y1yhc{k_2vc7?~&zh|^`@fpMf&tsopJO@8G~03s{>|ox<uj3Y;tV7OJpBLd?|n}2K_wWj<v@5%A9#5LS|GU_P-`2p3OKyZOV4ZXdUrn464NB1Gi)nwsdg}cp}dXS^&_(l8RYmGqvTkL3OBO`J4_%aFcpFON|wdG7g=6Ly@-JXH>seb4&qZk0QOCseC2`I5N{+dd%ZB`lqj>;NHb?>%O&KdcrDTVKOT45MeVAhbwX`C6UPP`s};JHmZ0o6pW`Q2D@|<VKT{9dY#v<AlL$k!Two!G=0QH3u<@f|z6L2<G4_WanaGzf`|eI98P?5r<{b5XJceTBy)<qUC%6As&uyX4xpJW^yMQU?13~%O!xaaMt%9q0;YBUCv*FCPmmJM_2n1+{$<!aU0`m|RWzQh-XRDyYz|(%jq7ZI4?PaaA3`k+;%&0wUv>7NL;7ZwnEj04$NoKAmZh)!kXr%w;3eaE)cOVlP$kztWd&}@VZNknS!SHO84or@oGCVpC)EwB<m5Z*z#CJWhJ8A35n{?Lve5?=yGAFABw-DNSzayC`ITK971=?TP1}E^i0*B}^La)x!v!^rr|HH>?cMtM<+D#}RoidSR?jq9?195n9ru}k(1$i?+*rp<2bT+Ko5{w2{Jmb*9wE#uX@P^WMT4U1xS3-<58XbgQ;oh35P*9nnIMd8uNiJmg`Ek5TX}I^kLe4rzP&$6#ho%UqtPn5_N~KZ^8X)8%s+KayeWfZ^XY}F$h&BehD2uK>y*Aul{_rj{Jy0q40~?h%&#!#>fZVqJ3o>HWnIFE;8plF&EDb_T#(R9I$~Lhm<u(jNiRs?K9WIi-REM%haWC}H^SXb<9g}4P{Thj{44aKpTI<0D)uYVJyZPP)(H92O1BBN93C7S(;eJ8pXsG>c6nAB$m;|)>n@v0*1qL%}7m7%Ntk*@kQF_9Wd?guh4pmq~qfB(W&WLvRBO@+*&6kaTR-{F&wH-}bhv^m0S?skM->ubyO&Gg^1-)V^2Ir+al-9kvzYM-e-5kS?lwaop$|?PcA^eAD_8hN&UjiMGQJFvqV=RChFXD&sUXQMs&fm5aIpx8Mx;i97K}Kl1zktO&LruG>-2*f{j1$9@8*RPwfx1nD#~c&?CD``e-prlm!8!gaQe1wz3d1#Yx^PUB0+rb^4kUUbGW--E<K7xJbBHY6gFpyW7+rz1(40U4uEMLqVVhniY7gKSt>9sV#7n*G*4IJt;wm0`jbOdZn6ooQo`So-fS5a&n+gY5m_z62hCRSSmYi<R1s0sBt6W1v9s6<=KJDbkL{QPJ?N>)tP(T*PX-ZP^5M8a{ldQBkYroM_h%O9zXBs^mf_Li)6PUxp_$Y3K+oPaO@D|+P{JJynE(y3I!F?SQY$4uX_G~*I_Qe_n=#1et<>59kPW6`l!3+zqYk|Shy#ItLyB)$(<(;u%L0dT_3f~_bRE2NO2A5w(8?wO5PeGb4h>1F-(E{TojQCGFat=L^LU~sB$7MO#JGd7Rl^5@HQM1NYA)deVY_{s1>Yo>O>;((-g-q>bqHh@A(KQr5m%icHWn^&XPu(Bv^xDrY_52NDSGF?$9@tcwmHHJ&Ft@1;ITVWUX70y!JmL~|2tE{ASs0rl&dj6cBHN@mz8LxKzG{qGZ`BciMjl>;0!FGrxCk|({!?5Kp=EQX9~(nL;Szhc>VYN#LZD-dl%YQY06sYoK0*;aJ`GZAnP?t(XjZ}dOs0J{jvMyUg%{!|aJa<hWX-#otRk}gk;NhM*eyq9*ZX16IkT?E$_XtH1oDIXD-L{>6|+)EgSZ(OG()W|F<_KWWDvS~;XL35Nb3+6JxK>(Sa1h6c6<op)ZALBP7CX21lKvQ1)^YZqYlkOT3qoL!v{);6y;H~m<x$}fnZ}dGzbSe!o9s7z-Tv)fQ})VhC~+jB~62ovffwXYh#It>-OwgAGaIpEHUX!uin}QhtA$eAIJ`ev=<_`;4I8a*trel{dlb?f1k*2I!BggI;9!wH$YL>gkf{S>GZ_ZRQMy?W?mE-SAqhw7tj5k`0#w85>zAAIr%#LwO7fdET3Lm5EZWNt2jSlyt*9ddTr}f#iA*CZ7WQ7erEUtJG}dbqDFh$5k(fxQ1pOE%@wIm)DEN+4jY8LMT~(V+ho>ONIa5^)VGbm)Nt}MhjTYz&5lrhI1=BfImarVf{C9Hb!M*{QF3?+8}X4NA*Ph!1*X^Pb(bQ#8eil@x=7x4^nNT(RqB~hw3ahbv2-rf@iIXh6D59ltH|KxIm$ZaiE;nBSHjO*a3BwW60raI(8vL<i#;7VG0i+IimXR}@MW<Fh}^tHCkrNY2b4o)2s_3G3Kl1M_yWDWv%sv?CZ#U9rddp6BK-o2J3x;I+Q4ojVVbi#U1xq~e}i{CLy*YkN$+L;B!3nTvfZ&8*E#_s_?~IFh)2HAsps(*!cxgua2_hGbCY4b2XJ|Kb9&!egWMxZ;#ojHkj9}r9o0a0X)ne4YZZIF*SyiC{<!5QIM=m))B|t)av(UL4-zg<qTT*VjjO7|B}l=0p&#ZO6K<GClL)?X#4_ocQ4@?k|2pk$12(Q9b5;SJws+tWujkSzM)x?Zwn+CZv#0FALe=MsQtm4(t_`Twy`C;r%6K?;FVTb1!6A~&H;U3r2PmP>?0@9>wc)Gnx0m*J5(KA?fhDT@avnKRruRIZIcCu`;dEsS&={jhz^Sd?eo29#;6Pa#5VIRl{(iJ?+TFCn3r;qS4>ZxT#A`Rds{_lMOET}m1aga5@v}pX@Qzp1CD70U>Yqde4Ki}rH(1;d)yRAw`BW)6UoaB}PA4)xjL--k=sIXv{cBV)X`!!l9d}p-Z|YZI6gPzji(1}iJ4D2Q6QWbhIptAPMx1szca81f_}v1(tfnQnXGBE)0(2@M3rH;jDY8+-Y&Ws?^r!5AzaK&Ur@S?RT5yrxU=lo#7Mcf52qS_@_(x!@tE-jAOmjhr;l8W4>J%K9y~Z8+#Xm+bJnp3lE{N5Ipg&@V1^x*AeN&v!zT;p!^|1}!_V=uV2L-(=#{4Yb{XdgzfT5hM=^_LOU$VSxb&tl1Q@>VkR0l!mo`-zxRwK^|;PuVjKDRq0H1hUM>SFZG8i3XCLqZ2yIX!IP=3r%>x>E<j5~_#++?{2Ww#)hL3fHu&_>YSvX!$c0ZmOvpDBE$SlLbo4D1$=#>IsSjduN++geUmJd*VjPKtMg(Mln4Cb~}b~4+f+;RjKU?{9Y@RGnn{z3)2kkF?I!|Icj~3@F9sq!o-EjlnKGDIdxMT`>jJgbp>q86>qmd><qg}Qioe$XM~(|rA$Q}7+?`jI*{X;a^+VDWwHg+ufoC{io6*@t!*5-m$WqN<l}1|aBDEKh)dHf;b(CksR+mV*zyRLJq_6s``2Pd78wFB&}{v)FcN|=0ej1S%@9mo^@#l-PvXjPC7RzK`N3N!QM3HV^Do-S$KZ^Nj|+%PUMA=1DqVg7_!`Buo<tRcB{V<@8tpFpPGQ;4wS=r~7_JzlcX{#(P2DtdSpNOMd1Lk{g{TpIksWGuD(W)e5CBg<`8he<Xm#An;5bEN(OJJZhg!|~;Z=^zJdr(t{r-j!9MaIhe)$aS=dZJ5Kb4}k{LVGBrJS|#NN);<ChUKG7!vH4QgF9b5~Yi#*~-tNB(u&9h5eqvby6I0x&)8R@_Ko}Nk|77!$n_4HNVO3z8%q#hnT%L_zXgbB*t?jJrz{CnXfb5uSnvCypBAOiwQ*;a}Q=R^hPa-z})E2<UN>#c+YcTsDjm!FnnK_WACe?Fz=0RWJJ}Z0HL^4j#dHj)C3hhl)0z7*O?GAgN9&YyoE$?jwg;kEl1tt0&aR6x@aE0BFw3oQ<#lPG8~qqBG{+!lYGT!GzKow@ru&3EnbWNHpXNNQ7a}kp~webDjzL|nq4B}k~3{p8J(NB%xXE+K#J=kCz!;Lb5(O^4T;{%lsx0!#KWbzd9Kdst?#M>VciTgf=|oT2O|gstnwl@5G(_Wa40&b`-1~gCSZW5AAu$vH0YUp`QQq0j+!qiKJrS=sEWbi!{0JIIaBFT(GU9}?A7U(Qi(LO?i`IR^&Q}}fCn__nX%E7Y5amUE~;0AyG{g+a%I~YZ&sS6*AWJ+eq0YI+O4kOgtmp#8e<9CUc0K;U}ldbY&T1+??t=c_^d!>-i!eNoN|z3*N|BUzq$ieYdej7TQg})KFkbT<!de6%3tN6YQ?rLre`}y_0;uptNO^`A>$~N{55c)q(Y-VVgxI511`PqCwEgNF!R@cq6c<BY$(x$FvoU8D>RhxTL!=EcjveTFNV~6yj_AsMnl^T*9wD_o*Y`oWQw+_-HPab^w9EildIc6EnaHN`UyLqWRuSQ1~^Or92ue5u!;RR-gCREdm_`lGcT`oCz#NmqKRhzPDQv_54A#j9FNa7#=ZoZjLGm^pAr>xLI0`e#?X1GM3S_<rqTs&=Ivkf3qq3@(Z_R8HPTxzXzzacXk;d0GRqW@`^qj&<NC7E<PMV55Rjt;44lMQbyH4j+b(OH;$zsH3SV>znNT|#Y4d;7H|h0fA4f66PVxEOb(*Yp(mEL)Eoey>VeQBeI#`ORk7ifA*%r$kN=^7j&a0U#2>wi{`DV4ml&$On!0N4x;S;%14)zu9mMLEIP<COaW|Xx`gQNDA9silfU++Kvr!jZkOPwxQAnq`ELG%nO5z4akaZj0gWi4-J%iae(9+4y?!aPiw@I1p|8U-GyImm;^!8ARru3eQg*JMjHmddJP$ke3)HCO^<QM(LrY%eb5>W5SeL+M)GQ(XA!BJ__D3&zZ1-c;p|pOr;KXW3Jv%%WdPYd2yX*rIJ&Q@2=|2CHxA-SZ<@zX1!FSF&AzAUr14fnKsJ$g8_ON>@RaAVKd+y-fmju|{{xh$~?C*&)!~oN$=}Tb3??GW&W__*YK<iIil5npFV9>JzfdUUZp4?Nl7vxjs2E2C4jAcqxlf)z&D7FTXMmX3iAoptBhZUsT-@gkIsPtFGg^{0T}I92OH>O>g~%%dmsmCR1oFe!1t_?+m9);UL9fpIx1lus)5?;i_fNNf|CbLVy7!lWJO~DNv=U(n}@E*HyWrzD`JyxMxXt^Te}nn0Kx=Y}0t0*zv|`J>B(KR`I{aXfG(mQa|Clubjn}y}LQ7v6j6ulBiMl2N4u>15y9C(Ha8)Wj73~0pY*mX?`AxbZ;2(sehDefImKW>5IlX9_*@mBo8)O4AevLmG6@ozaqpKk&69@<%m7iVBX#)giymGe?i##<_Dav%$y-S?@K*tP+^}zrA*}#EX8Yn2kz(Pl7;g0oGC`vt&R9`<L3;;19Nb18TMq84EVAUsIgn!;JZ3EjoqaFHn%U{os;9S1bjvg_9D&BCnPTR`g12~X@VJ!kG3W^1P>_)u|STNZ@Wj%`*JwiAIYs6^#+ZiTpDJVur~!eg<t>y1@N4;(K63x&5T7whLLxjALOvf9V*Q2&nsj?Nl$MY>_hrLnbbkp{kmx}5w}2BQ@#*sfv!dCR<eqHMKKyibbQ8YV~QILlEt^8aV0tB8zR!gmO|bGOtR{Z4xX1-O`Ijd_4fq|#NF0}w8UeDf!+}rK~7ww59Mt^V;6*1B}LbekRq~5YB{t@QEG6A#3+cTs0op=vXG5VCSHXpf9uQRj5ZW0?I^JQ04-4-za_6*maC59hzkBnd|Im>dgJW|ffFL=|CNAi#1iaYi!C;*lk8uZ${6dHOkHYVRj=<K#IV-2zPiZ`MVI51{TEWrEw_IvF`&=_xwg2VR}OOVaUAN~f>k8&QR4G0F~!b3V0x58#0hrxX(moJOR!IBov>E+`=TO9PyMtWk<QgoI885uaxsssP_-G~z#trxTj#rOL#dX`c*KS9ai%PyPW3=CB=(b6s<W=0k@EzV4Q;0>0Y%6uML>~7OzA(R-xJz87XN~dwPf`wv^7U0k@3O{7!#C<$%y)P#DG!^K05u3I(dR}QBj5B$uDHmW{3f48)*LtcT?JAAJF0mnUOr3Ux}l`z$-H&Qj=LJ%ot6cGgul)Gxd%~^B<hR_<<9H%NI2^3r_!cFd+u^f;d<!>8p|yowEQfD}J>H>-GZK&A#$!E(!YP^+6*u(Efc2Q~sCz$*tLS>8Qb#>aQyZD3?dfo?@2xGpl@323H?jFri%tN6^sWIp@+GPLhHWQg9q^kMW`Ua)J?!V*~vMgt(E4-bg1#UR*P}9Bq~$X6?Fmcsg7!o!4zz!_xOe-5~l*6%xWzUAV{a+CE{=NYNWX*n!d55T)Ogz?<^IwLF_LvC372Dxsva0`v)d9tb$#qW0b$P#u)g4}4nU4HFuH0{JI$Q2y{1&dKf2Y13Dyz>U-wHszfYW)W<U(-2H!AnnxA6z>QwbpCm>FTqa&Ws!cFLCZ^or%Pp0>`=Uxm?4ydjhuyr2_A1#MDP}iCS#5D>L}Z_b3>TiYLCwBpt}er-nfT=Kt9X$PV!qNqo_`%>u`r-KIFmP`V2}a@In9Cm2oou*5-y!$hfb1MRz+$s|gu%dsDhM#%x(PV{c6!%b6?y#vNj3B1K*=gLuuz;{tG>7?|`DfvEzZmjkMdFtH)Q3-*F1Gc#inK(!cD2zOpeVt1acX}_q3?)|3w)uJCu?IY7lZYWZ48(;fUyG#w<Ep4mKBG#_k@xC;zV`#s{dhYbrg9^0fZ|uqaKvKQ5yf3%|(M3JaC?89}@eC+4@Kr!q_o8pmU_NYhU<cHzK&RXrS<Do$4@!--oF*?4hFPQMQ*TqNJhu{bT6wc*4V)4<8n#b~^IQp)z%L@rcLMfpt0j7V`tV~(WaL~eGHKX38$yiEF$>cvnVKnDh#oB&!p)nBS#eHi4(M(BFAFq5ONCqlSUf7FXCPwgw)$udbiDU?N?pG@!rY8X<R3{$TXzMObL|ky3_J`Yyw#^2zr@!(vx1iVP8SyEpga{Nku_+I0{gD97~O#r3}U~7R_nAspND|mq>AsgqH)(x{&XUg*`lPROzl6ytY_#qLsQhceF2713k3QDjy}`6*XlzFAk%*wL;8fmF^+mpsBza``h8JT2RmKe)$OJ~B3-d5)H&LPN0KThRbY)v^-8G-{9o-!;bEK|XY2hK^<A1=b`xgQVNM$y#ABPj<>YZW{oLvK=KD>DX*I8Rs@~;x7(fgRGDl@YzHG?9-7X67mI!*?T$HUeX+Fwf7w-4Nr}{32X7&9PIzI{1V(M<uDN(u<OwddBR4>ax+fuQ_|MWr9=u0R+vo?Yh%k3R#AYL?31N}-+iOXk5O+D0wPzWc_2>yuvFS9d!USjeC%iQiLU6{!I6VFw>8Yy&zzzxqmiG(j9K-?OZI85YffT`nkm-rSmxw3rjDgIl`*IfA!B-xV6WD<cQX{95egc$iVC65F6!TMOclI=hxST2ri1S6DY@@>g`2bB<x@m1*>u1){jbS!XvRIXB`U}SIBpaDd`9ZH`XE&9x!!Q`mDAd@@cqG+~iP*9n)y5ve1ze`{SCP}7vU<{LWjS4bsyak0IG7?Cl*_%zwmVglaCR?K&9R>*XNg1j~U%;L97?vJ^pbCh_TH&BX5E_jom=30wWp-NAySWv{1qw$u8TohC&M%iG<7@1PVzuR$3Qsvz5=Y#R>NS?7@5^`mU<#Qfiu+UA+aL)-vw8MA>ph9QQVWXl=zrKlc3#99n%5D2Qt<Xtzl`s`&a&h!=}7L62e;e1lJ_T67h2d6Mub_YW@!lk86NTbII@g~h-&os8?c6Lm}I1EvB2uovhU+6LZPwHcpjv9-AcgXsQfe@nhG2>R`O~)DYIsIFsDhg$WyIciBdO0;lsPS#s%C09K_ID!RH^Iudpc<3&YP5ufJJcinY$(j}{a!_nS;|E|B*@FW4xamIB~8f|a`j+P1atphY5FmlDSx0LWO!BA?OfJ#F~U;b}B&4wTHq1sIZCngP5gJ|YToX8G{kx)S8u?BCH|SOe|o^MEKx)41=`WgguLv{}6n4QnemnM!1idKtA@&7z1Vyj9`z_Idn2QAS-5=Pc<0mLTB=jgd7V7*BS8Mgc8V;!m;pH8%LgtJ9Aas;uSR)W}{vJ#*xpjk@qeP7pWyV-bvqFN2y5!DmioT)kd*wkfns{%>puy}H3Sc5p#6Q<o8Yc-Wx2QeMPrA>eKi5q~V2D|}8ZbHu5W5_3evz*dv{D2Wt-3xGjeOlEJJ+E};!kD31Y&7~eSW?Yhd+7+;+-ZXM_`*B}%tjQt?XoT;+X*BR^MN(>{uma8REu2~{vW#kB44k}&i-5^>_dZe=au11_<~+J$U1mcxLADn@ZK(*m+iJg(jvB%f(PdtM8jRFSbJw}-XgGmuU#bj9#hmL5ht+c$w+Z5)hkgA4_Aabe;yuTE@?MCXOWOUW7RaKOrtjK$G!8k-nIEu5tkzb1aqZ-8qMmR<sWW)k0osRA$C>@AD7nmSf>dP(#SO{Bk>LP;4ShhBLvvmyeySY0CVXe`LRz6&%kiX=Rcy<XN#L&%qy&c{<q8fH-`LC{xR1&V(V-GQM!@%GxvP^4Iq<psJt|y7r6*2gF#lM&lYRDFzIOeHJ+RzI0@u5mwh&MNspb<UH*ARSWFr$7$?dFmET}kBK~xm6F9oy@L=VxNNHoH&h>~DwD`Gg&j?eq@{rL9|%aNdHSTY=}hybN&gOQR;6k56~dPJ<s9#JHO9FmeTG@QWrzX3@o6d(|}F7DC;>N2gj=rTZ*7tWa~p9vhls35i`p}?S#H&}0a^6M0xcQ&d5+9E~*pXK|(TgVgU$|Y7H)wKqaz|r@XMDSCx^R`C#epqp@Muz|=LgE4QkBVL9tVRF~)C3z$8YZD%G)I>*7?FU=3&(@;Ii5l=_CduEM?as1WB|o(V{1fXCHd%gAt#0$T@}b1o8Ac;I{mJS<I$_$<Hd+R?g?}XgFDW&A<%PaxVU9fFoAg`SB7li)f*+}1Bj!ELjFlK!L;==15&dDi~!ELpu^PiY1Xx}aEOyD_cK)~zW*P|wtpmX2+^#|kq@ZOx9@frkQczB9#BX-u_XpFxK0`jdIehRMnS=?ph4ddZ^Bfo4Do8wXIw4z$Qnig6S;sM%jpL*kx|qZYq%snxbG6>(MP_zQ%L|g<SO{rhx9%ewxZc-Zpdu$KajN@LhHf|HgxuWiGZvz@xGE?5TUa5O@Z4dS+%(AB^zFk1{GT;{U;62-BK>^lRgFN?j(*YIHo}ktLxq(Ajh6K^;lbt{Ar2ZEK;mQ4qB0eDh>@B%Th|f6?Fj{sU8o;bqKlRtwba}yWxD)oP(d%*j$N*7_a=IFGtXh0^WT4?>P2%WuQGoHa$+*h2v2ImytVto6}bSL8L!$I{ZrX>S`-lZVq&(e0Q83!a=@<SmX}9<?=5W3Fz503MxV?T|X10FZRK}Z5n%B*y!R)fi1pG&Bh!73Dc*O1pnoF!n`GQ(vPCbabX%U{b!r8z~h{>L!GSCufzXKacK{TMhX{g80>-?5@wej*{Xrm4!|E08coMYK`g~wY^KSnpDfmN@#L#H=<l=XOI5ungb1Y5z?p{C@;yk0&zWRT-x}mz|GxLGpp~&xq^5({kBEB_!&DEltC!l_!X*74Dy}uzT1+@aT!)ZPS|>#h71B0Iyb0@@68QbrjUggtj~DRmhW$dtcQzxiY@lJ}*232I#UGB?5Z1Kf==b{NXD!mTjH5A^eBCwdX}>7D*C>bwj8N!$z}U!3wql1xcm!S9?U<$3#TXNeXqaqm_{cT}j{<JqleH;39jRM%vA&-iBsQT%8{}>eFOC5u1z{5L2PHEdZhUG_Lj;N%0MXu>UlP4Ig3V?nz>A|H*BhJ$IS0=te6q;h0B(C_P;lYqP>~VYvmqY^vB+0nAYfpoVY1DF-Is<L3@GeXw}}suNH9TU1X7WzEe6q4<j~=>OM=S~1N?_ZDAY;Brr9OS{(Z$Th*K{>1U;)U|3kV8bk<q82wW}P)c};I?cG|<9SH>QV6(Z%q_d=K9HwJd9?!-g+!9(e+4N9eR^rKwKBAVfD=6<B+8WwxMDI=c_TdOqL!EjrtnBzka)TsX^C_ATzT9HPp|1{t=NzVoKITEp6!#G;{OaFucVX2`Y5lHho2F;J5@2hhcj`3I`^!l@jIuOD#ojla)*MUz%XbnQY9>rAw;`j$astG1Xu6Ry!`M2@AuHOHDtW#XleQUkhEOgSurEu~YVu3FiIvpF=aVD-#Jyc{5Q#}xz^jBqc85drzLS*EgbFM?*$w!|B*mMBpzoZj<Cct%YQ`HWG2{s{@mwN5=C%WV5UOd@UwH#K-F`;`E4_jKZnhmdEL{(@9Rt7c%3ZJ9v0?E}V&*m;sm_J|E_I=>9HoJN8ov?=dW^C252cC(Z+FnCNXPVwsRy#^@beX%>(|y%q*Yv|{crMsVZ9;LA8x^kBasMjcgN#V0_QZful&1of^Y02+byg=k_^57g4l$fZ_wLMc|j?VVJo5_i}H?0bK3VPo%GVUp9~eqzhh(C>w9`@2Pol^e8ZK3(*j9<CWxFma|!bWRt^KMLBAeBe%WX!qt1OEk(^=e#0Uhyu+0&e%6qeJcD{%+QxIM!S^B(}!C*Zd#715Lg|1996AaqSbj!Ck1=G#~&J^PelJLxORa7ZPt06CNMrm1PaN34=lp~>x|I4?Wb(W;yNw(%y`4%GWti9CFjW;YBKq6feV|Tk^IR*&XEGIYM-G`j2qZ2^)OF9{3oI!OT^(e{;LN8S(w4YZhyxk&jcX*F+-jiC4Ps(HR9{xkG5dT<ZxUsy<c}E*Jm<{L3B8vSiM5F-`)4KH4oVOLb1*?wmfOG?(1weLB+$?)R+O@o);)ynv7=EGePz1nkK|DXP7V-c-ANcu99Vp8@zx%kh|GLHaV4reqfSUu$3m{hy1)GNhZ+UGv;0k>6Ja`1i)myg>p?wWS+!8UtgD4&5vEk`u2NnCLco>rF_V%P7Mfqe+#C`8^AY^*C!(!D>**edoe(oS%)TmPISrY8%&celHG-2P5VX%Yy)g7qXWg0c(>sB1?r{MB46;ep70%;{Xn`8RPTIMI4v6LG$r<LYfnXB2=F-om8tUmSCbsEf|xCbqU*d^RQRhSajtxbUfJRt-M<i+X<_U@d<`TL=HBi#!k8>eM~2p6Yd^EZV-;L1@fB)<YO=q|8=pbowR@+C?cP?`M_48zy+HO{-;nsTm-T?;SZLQj)nwJ)TidByU)(ghjg_?WoG5GETMu``J$i)oz7EWw}|a_d)xDDcG3AY15Llo>siq(s_H%W|^#U8SW=2XC+%)AplfTmG!K&2cIB(nyCPaXIWQ)(G=tyOtP`Y9j<Bi2vTF`>7!*^QRRzHb;X^5DOBvU&;~L5thARj8^#fVcwa7V%%$XSwH;Wi=+@sV`a)zD}4~LS#MTdDYIN{;Sy^NXmF)6R+%BBvX-R72?!ZrY&Dj7w(%qc_!5z_XARdViGcU(7NrTF$s4;k>-pp->}ea}pNQD72@g}_LElL9g<!hyrd=*;VC&JB(u$v$>db%H$kBZ+Nh?eQY-vUbDDcS>r)U<eEI}~(s9WFIRfPk$CmMJt{*y$04#g!Zi@4{^$@F)QCfV<`j2-3D&~Ycnn6+2527A!^K;b5u!j0Ho2P@T-GK`>-oGwvucmcYoq`zDu63D1(?BQ9dM|1`$7f8>MZrla7w6J32DI3VS%_ZuP!F)S6NaWaVF)3&uqu#2(gLh1W40ky(8|_uho)6y443-#8@F5K)Pk>VW+Jyf2+G}UvOKZ2f5igJ)zW{`P`82*G9K7S_Vu(Qe?*74tmf@9VsJdbQLG-qb79iO4E^ZiQB}yf4Z$g_*hKhsV!~{|~;H7floI#79VDg($LAVNpI$n(29#DvbDxx1|nq|qBvtM+knq!<#D>Hn+@P?xTF?AaPZ}8Pg&RvTJDq7PgoxN#KX4@{nlu5f&zV3sTN=>{sXML2a`R&b0c2MW)3PIZ3<^p|8Y@XYl#bH;_oK}@<WT&|bDwm!cO*z!3m4a6Yf0aVk_Rp@NPriJU@c_Rhtw%Rnj;V%Sc*ADzMNEoI#__7JpI7@PcEMt+%nfAl)!*jP(5H$Dr>-lTEe02CVI9=mcRCFswaBO0iF*GdD8!ybvXvi_B?o)mE5qe$tRLkotUxtO8UvGPmtcC@;D)7@AQ0fg$xgK3nHKRpyO&T0coj*Eb5S|ByxvtGKaN=pm``6ZfMtzlBe*9lN^jbsMEflp^eJ=<D5Qq+q#fZApGbl5Kv2FzR~8zR5IU|G?PI{WKu|N4kWRHekM9<uW;mS9bOscQKe`=N_TcJ!1M}{pRTJJE3~lr4o5tQ3t1S0*0i=`NfbHfV4OkPV6Gj%bJjjF=J*l?}IlGWhcO+?SnLvq-F~}eE3OmV)mG%_3eMCm85=Z!L44=6Y7GuE%whd(eszlUU6hvgD&55l!*oE8E_8i9`)uP4-d48V#&+G}~Y$CaB1&JKs=P<O$z7WT_gd{;ZDKstG=p*LPJ{4~!0qTP9XtH^+&RuStA&5TAQoa@2&@VzkCKWuwWaI>G<3iyVQkgCw_*mtvl7%D*zUmH25uya9&uj~YK(=y93?N-)nqY6Zu-mOUTfF<Xt!MDZc}z!W+G{|xVMk@u>Q%%ckYP0r79Y2+Ij4oGHkCxp!whU=D8<Z!#Ia2-qk<rMLR)e1qECCHuZbOCT;vIP#`H<Tdh-PE3kevgPIkB?9oF>NPPR*QFq;ec9#rqT<jA!lD#<5nX^6Ugw}Ry5eVR#rkhC_RH37evGESPdP}B2d$81R<hT1QvQdZ1%7t7Z*hqrgZkQ?K8N=rs^CkAr*aoPpvAEDil)7A5Nc{_JP0`L(MuhRSlfYgCh2iN6n>3LPuH%2BakyPdc!3Py?)u-3@)AQ9E#T=-*8Nr@kpjZGwec#$Y+==*LgN`+o?yd4kSpqE)?th6b6-jl+bs?{blw9AEr~<SLOp5e>J`42Q4~BIxn#C_@>8T<PN?~W#RYo0MnDkR4XzpRTy^#tyARBSQAho?wj-(Ok`mNL5^#BZ-FJ8%K0tym`baIB(nkwj5)h+-3LSCu`_RxG@4bx&{wAp)7?@oEvn3-%ej+MxYA{7$|JP_<>Fq;88Uq4HIkb0u>xc=ybkftCV464F5sGM2h_S_f33zzxg5FmTrsqtf!<B?FaM;yYnn4}}J!{2xQ>n=*IW|B)n-o0;|=tu2TuBHH!X4ZV}wx?fRlRsA!u;~Vg99mx<+TJ4S2Q?TlPq~&w<CIsx=n!>CqtanNBP)@v77}hFDY98-RXzItC43vst8XSUumCOszG8{FU2Vhsya)x9rm-@A?swBP0hjmvfS=dD$V#bs$q#f%X#kJIb**wI8la>qc?^z~FSwZ}r<3S)T8pMa-n@y`hJF&1Qw5e;|GiHi`pA;#jbMn7rq>Jq-o$XHCM|fqFEcRU^6>?aKW<(|1Lwo5y){e?r;(;Q$Sh!W_=^QU_>*{GH(JI9AB~sBreu#D1udE>z(12&i6bLc;^(HqU5l5Y&FId5udKs^+H1XX<v?IirIiIO*(u)|&#wN~Ohw96(=0NlB>>T8^6n%yAxlV;nrN9pq_)<b3o2GQiT)Pzr%{^QNQ`jFDXrM#MgXYY7*k^Asq{_@Eb8V2VDI)2{>AiLNpptX^j<96m#+Pc)*%#uOpNzSOV$?VmT2($<iMkI^Pcv}ra@Rfp1Mi{QqJL-_x*qY7tm7&!OsGP2)zmu&C+AD*dy;7tgOwqp}mEFN=?s08pDyDb31`Yg}6~XhT&UMBw>rO91Dhke>y<O+)rRO(SI`;m~FTJCw+p-P?^quEcw&C5C_kX`dHKGk)t&ze$F5)(dbUBNT^1<zH<cP<@phe$VLwUfvQv_$L<qy@}F(_vWtK!%or_lk-a2hUyIvYON*=!S;%HWFhH-Gqmk`7&vjFZ5pCNQU1!Hbm4bn69NWa80dQRm-MjZb>Iy?J%F{MiQ7k%?q#MNomlVotb`=Fd_HohrK>3KEm6#cz+#kFvuYV-O&5>kMCk|G1(x$;aF=n|&`W1s30QCM634-|X4kE1Bm3`O=lVhw0?K;(dNkR62%fV>*(sn3K4ZP5e*dGuIS3|fRN<&B=ICTMN7W(g@%CfsbY9aztv1t-ujJli+DtNL_%moym)*MOUp~6Q46zcjf7|v->W=LcR9?KFz)t5Pq!jF&*v%pvbcpO1PDL4=|@Xb#MiGM;EaluZ&yBA!+h^Afzq96YG4?b{@?t}0B6&08ZXWw0Mye`AGi{v}8e(4YJB9~-){-r8}>BKu$U?U8~0+)AG?@f|M&m%$So{!JtO42i9)yPFN)QX8H_c)~Ne<_Pgob(XccbMx|ZF$_Vl<7erMh>8Tz8%Z6-~{!zJ;-JxzXb=+J{a46CawVDpt-ckHjxcS{;<qXhXd&z;WVQF_KU+y(Wun0(1cf590#mEXjF%AFv*f6a;N})3;}(UFB4?Yp}p>-qp&IwA~>9uA@E8DW26fLi;VGumRY()4s6fahNPi1p?!7OODw%d;p_JZ8pkBYh)CtxPh6%jPaJ)gt40wy6a*YyJ|$?Ie1_vZ(Fkoj))@WO(UAXtWM3ggp^0k-Dw>rZDKm%|3tsm8S|daC5gRgQEtZ7_H)oJ0^4XvY^Wg!fsgc!l=qr_rlAPTyk>Qjf>R8W;+QK(&nfe;F<#!*R3Fh>x<^}UVB@=qc@hjY61#345W|Q#=Xx71c4rb({iD5l9_MB<JeurZM`!SW)g4B-fUXlZ;6?F*|FiL(Q&cu=$a6^HD?mAfv#*WL!9`y0EFoK)ya`8Qu<yh(8A+~qUM$N6Asx_QnHjn1#{uj}SI6}OLn0Z$67xz}tAdJdErh&>c+<LnPv8jQ?B5TBP#~2;smA<pc)0?arO~&G`!O?7t8Cas_00m5+(hMspZe}eP3RtRvXn%~RcAq?KoC;4UAMU}-dSe?ja8x>pnB@q95z5N`=-86Tu}X{g1Cc}6j)ri@#n-s=)}|;3G`gFTubE^BGu^?mW}}o@J^NEIk6e3K>Vc7PhG?KT21(;i#I>(qG1FRngrJvYm5)3m<8Ip1z?jCsI^?K|ckjtr&pcKC5P#MHX$pAAuXg3wd?hgOLMb11xF7mFfjtCjPUc0*QA+LW(wgV96^LjQTA6(UO@3MhOZYoDJ{x)4yJ(+F9FWx*Di<=&=EBnK$F(7gf(R4rN{Zw=cN0fgu}T96n|3LPM|Ry(4DgLH7w_WfdqJ|BSFe*Y^k6*^_>amMDoGYl%CZc=*OiIyboVt64XGcq%Wy!fuIw9H-C58@ibm|nmeBg;YmK5#WSC#hhuB#yR8<gWy1>wi5#B6J>VCl$JZ@Pl0dRG*98;Wewjf=ze?n&qEl)>jVvb%XS0f0(O5VCwN0|6ElmZH~*adj;v^wpYY^S2*zW=-|Xwo$V)ROB<w=$wYFkuF{o+-}@)k}chZkt!YR;ZgBoYprgn`)F;$I(Nd#{l~pmeE3r_K6^Pf#PJ~!zV=`+;M&Uzg(V%m-Hy&<cNU5NE~djwjItGi5L0SIGJzl@s8bjSwWgV;MEn1LK-`M?kakrAItY+$Xa?K#+S(mPr-!@gO8PR)mc8Gd|<{<0(a+UEp@6OSAXRC#j}8#K=`RL;|cCn6}%7=&GYf!J7j63tgHWq05WUY;Cu|*bOZ;Ty5&MXk7dj)_zT-x7Us5?4;D$y<vZ?rbvhloLNa%5B><|2P@c77c_Co~Bfby#G%Dsx>TOeI;Kc<<`1z+qycPAn7gZ5(nv_mfZZD1N;azTIe0zlFSbZ>fwwuMU^1`q!k=QreLTQk7mwk)nc{RAl94`gmNDWoEefRoodBcakR#KDiJAfSFP~%^w7ac|!y=KvFpukYYO{lEi!eNXktzEW#{4Suz^|tABR3IRIYBA(6?uB%NmNcN?JfkzFAi{HQOF&H4WJC}a5;7Cls#xPwH^Ajpn3h|mlPm~azt`T;Fp{1{$~d({CR_pb%#-!~YuZOF4X02-C6(|`!BP<-_}6OEB){%Q`ypOAV|gJXeknm~sAi6E#^L*uN%J^*5Ho&G{mo9IjGDQAbRon0>ZUdJt;+`{_Z~fWqCUMkBVtZ6-1$*Ao_A=R6|)^Kp!Q1NTKkPeYd}H?V(C%ZB)z_)Uhp5&E)GhwJ~S1f9e5?qPC?q5RNY!04-yE4=)^*I644-o1v13p0QDXAS$51t{7VG&w=L`C-`lL&TZK1;|AvNdt_Pl+_+SasjZ%#V($d`GgM2{r=K#frhU)G?@Cxz&-$VvUv)$nE06oW+-!2hLClsT2+TVyQZi{G@GN{mAp-1wr0sKt>W|BfEAXys{`WYEeB(mf0g{xu;zzA`U-m!ZS#PkLsL?U}0*0xfW0LTmtH2^pOHUOxQ*^^BGSPvoPe-Ke^9<=t}T7c#Mnv*}+-mO1?F_E4z-i{Z#cXUkmzlH3%pCg){`s`^JXCH7QSfWm=Z+wMC-$rNEtniOYd2C57S-NV!qa}K%RE(M*O=<pWjMRLh-fy3#v6yw|l4KBLCiiJ-9^P7;dG&dbk__~QABFF}W90J&W{taL)?wj__S*L@v{`dx>GI)CzKztpN7%=90sYc|2sooks2u_bWEG(EVlZSdya91M+An7X=Yt^&G@<`basHYPU;weaf^weVwUam`Qq+m3XM=UDGQO1#QV<A(0a2JmL6#!Mm`v&c3FUJEXuV#oSYfcZE(ylfERzc^#Pykk25V~XJ<em(+8S8Gs&^t~4n-?avJI?gzLYfOOMS#>Dwo_c_IH6!1{pR1Dp5DJs2sP9`^zvfOt7Ri8k~|yAO)ylBwVQ!lYq8m`TE4zTw^1WONNPpIhD9lQg?u@GtMi3M~gu8iR}I^%t;KmUrJ;drN#>)Rw>Lj0S4*C;kuI`S%$uOyGXGsft_>a!qe!3R(_YZZW|04K!>syo9BVkb9rP<G}0p<`zwfU)N>PHPa2+7?g@YJzETwiAab%iN>{NIo50NGXay#!4Zz+D0?d`dZVTErU&^H09C-ofxqPyh0FMMhp9FoQD|Hd&viq6fz=fF5wh#R}V48zljHOFk2!~<oJf+2J^n71f(d_hfE`f2_Yw|^kKZ6wQn?HmC0A9c5TTlZ4@F`iG`BQWN197Gq0k3gjjdE?y>jb@~9`%+SpMp==5nJUXvF8X@6F^hB;!qftC(snm3lq<L!5N9BXR=*EoKN-4raYEL<RVmfqW~LdD#+6A4NIEztI?uB1aeD-pEt9<+Ak2>`A*vVb;x<rVgco_AsJvKA(4~YM$7rI8WA7rbE0hSX%kjL7f1xO%yf=`1EJN5mswQ-G}%n-Um7Cb`AShyZ=(2&7;f8W4l;-Y6Xx`Z6Cxf-X>fmNF?H)08JyWuXAQ$_BZp6^j!DqydrYj)Rpw)+CgQkQzWgp!<Tu_Sh;z9Srk;t!8R{WVDA#1ht@+fTy$Oy}JT%c3A4)<q1NT4ITTx8TCfW_9`@FnG;>;2d9cpE7<U%Q8rKeLmFvA}*L`xJW_lU0!mafi<O=;ev!KjS2GrLkL1F1!%=9r(pcaSt|R{NKp^j1_!7IHv28*F3kC|W(G1_+$is?cdXTYo->h|yxa(U)1Ee;AO1rtji#vsUE-53J7hN`R4V5y8ftZd6^Mxkbw-=iPzEB=8lPv2|sz)ihBJvv)UEl_D4R(9QzZC-Fn#;P=pc!b;Xo?Tor2)`mWx3r5oK8TSF>?;E0BUVM9cq*pW_$Yk=<J8A|PUDC9#k~PV|cp~O%IrkeSttr|h=*)r)EpoyPJCbom5OD*2fwCp&)h}=D7;mT65b(}qKo9vCIZS!Fuov=3g4jm>F}6@j%NV*$nU#_HyOvahG(}xMCx+0i5lONoE9LSAE9<0jjKHK9Hv&bCgSEGAdTf1@Vg;)z#pKaQUWen@?>kp}RmYtdI(1Ny4RE_KUcg171h*<a3B1A|2Ii~|cSC8-;6HJOa2!isvQWT*#b>xn%AMOEG0j2CUYoBn!RJZJ4OD|>6$hT09al_k(k&mMCHOLn5zYMM2#pQIeE5_|HyUf!bi1IQ<$C2*!O<2`u+(_{2PS#{%iwX+Z?{HxZ86A0D~ps!F_DA=lXxVj_yKfueqvP^$9^Q@Bv^h3g-`jIN}44nJA2)Ll3U<}%FatCx&59zH};o<KOqzglK01^t!Ne%5PL}{M_C&m;QNv$U0P^rXl*W4euddZ{>RLO+E^(Ys&VN-6e6XbNOFXLXXWF^T(5x6MFH<p!_bV+C{|yH3^u3atntgD*p#NzJ(`T%#mwyv1s@3GL}{mA`VQlH;w8oUx>iD(z&>YHg<wBahq&~hbEiNs5sT`yivTfz*$EvTx=v2$x<M|H2WXrSDxD7=R|?INse_si!MBPU^_H`AJr|Ltz@Hy+cGOVCE2EQ!{)7OP7dI!=*?EZfCN=IR`14oT%qp~FaUEn@L#^y=SnB_4eh(hggW#Z20>M{^-2~vfFGx?vQl21gQLzM;0ilt{dUw?r5|o?7${JMO-B65!cJ)uU)S6P%LZPCZUN1P(l}{iRoB43^4#kU{6s`rqKNk|XG0+PX`XfT&k|_tG)e-0+CfVaXIkmexz0%{?JtnUl{UK&c4tx5i>14ng`b~XKCvtpwjqeuX%50JolHoGDE{+gN4)D^D8#o>|$+Rif<rC6-JgIw8WX>XbFjin#Ku$k6{$0Q=O{a0;B&6dRPTk6}pSJf52te#W`rv0B7`Am*Uk%uK)UHIRXX|vS&T=I04zv>}v1`fY5Y4g>cSoStRub0yxtN`Qo}G^}pE@&rE9~0Mb~e#uVZa0jBGcqSFg%7~ziTfH0PgupCCjg3AukV>vVg-a*i$KR(MYqTWF`S<w5VWOvj=Xd9PR?j28n~1_^C8V+Uv@d)T-rS3^`|auv^*<`#`{3cni&77O}Uw1Kx`DtI_oig2zI-c8``ff+&d0GLU3#clJ`@t221yQO9l%5^PeUYxG@G(`AbNv$yh<Jm5;s>IJAY5-+HfrKa+Zk<4U_fn8GeY1WC3k#o)V?q9H)Aa9%BX({>QQf5yO2IPE>1#38>P}b;}8+bw`=<r)S;U!}jE^wH=(==Fx<FwkB#yN2h9VoP7PfgZni&+p~lLS<6?hDgp*IH7H5Py8n0@yL+b}0vhg?*yE+_ei?`lW@BLW>A4*Qqfl)ZKWdnx=ElMHbVbUd;#8nZTWEas>75U=mq_EU#`Ch+7Hp6Xtc!OMM_q3ztmXBE{bXG~@z#`t41sP+Z`iUQsC`qS;CS0nhgWBPn(R;isA{0kqmk0H;cYt1Ca%fAA`|tbfd(<dUvEYP4O#FJ)z;D2ja74p)9Ew1k}Dj%Itknt~>es3*cbzRFCDY_bwdN(g?6+X`58@0&Kk*BA*yPl$`OMuZ7OTT{9YaG)tmi@yM3x~oVcQ^zd-W>%}<4E=4+%~<GRm-s0E=7MS(K!s$OJQ8Y2J#uHsR6?1f89G`Uj|f!aHBNn_4{c3ppti+)8<<QbXFETVSsZ(+zfq2Ae(;bX?>*XFIF(YIfFc9z4+M(r%ql$qYpB}fud2xIg8lb)0W53Bv^qs=+VSdVA1f?$zH)eeP{q!{=S16b(bE&z-Mwk~B?)OMN&^4?m;OTuvI3F<p#l%nG^dKKuxhOhLi8P$0z_GlEFG7WM}ZMerVr8osc;+>7@=&^C>|Zk&}j}mL?WuWt%m@niSD_SYk9?+@QMm9&5kry_9vZJ_-OOT)5+IJ6)Rfv+G$yD<3p_d$8#_;%uFQ@9I^-qHsF8=T);z?fRvHpbJ*F%=k5SOiZDP#DTLu*s;a8Esz~1^moNhSA{^_({QIJ%=y>Ng)P6RYP{DU-FqJC*^#9Bh*0J=~mL0G{*>Yvs=+{pg+PQ0LXmGc4$P{6rGksVJJz^3Hk$N*__upEQX(NI_kZb($ZH4h9wnSFU6$Iz;;Hw^V)`G5rUNPRQSrmjuS25+@TRWcrjE;|e8ULVT$XXI&8|;@4;M`O2xeD*FQH4!}*N75bBlnxpXtZo$22Ct<hcU8TT|b9_oz`llL&*M@=py8U9AQNaQ1L{`1U4!xjNsnNQe`Fz3W^QqAweDE!1tQ=n~?gryW>NmF>h66(10b9MZ`(1FA^)0Smm2pB_f$LWm0|O??LAf&WOxr!wAgWz3RLzl!bd63Kw34Ba@d+Y8ERm@{>sCycT~j7M_Tz+Q&$OIYJPgu+MX>CGpg5{cl|uaa?%I`XxQ-A3%tRfG}Z#^d+{inD~yha1ifA{g*mOA<R-tP+V9nEG!2fp><3o4QMT5b%;1v91v)c-JPrpE|IpHS`{mU)sovC^M^N3GAIAxWp2~+hI!&rsH5RA4Ao`7<2(FKZ-V*@E|H#F2gM$X1yF_g!=L2{F=!`Gf=Co6CqPM1V86q4WLQ68VzLevv!42IPwj4_NN<s>2M}feiU|tV=$QEbU@Qy<gL#f+LScgd3ya8v18S=a1-ZY-c6TB6MYA6F0*8h{UwTsee5j4Eu}5rctyQ^@{wGuu7aFZ2QskY^##Wi*DEFLlMMV{<=7!7<$YUYe9?~&1Y(gF(yX?Fhv8e}O;xc`+Od_hUrdZ6nHd09SM>~n8xF!h_Ea8I0Xwy5Prc+fJAzpqIoG4U@9A-T#TG2$v8etr50j#1T^PjQcX{KspoP}-#!Zz5(M)S)Mqu@1NEg#)XF#g8$Sa-zh4yz86{+wR!s%z=~K@^}8)U><edvNxo)bd9VazN*D9kWt`K^*3AIzayyIIppq_Sw+|dRW+oK@V(0vjO>hRLX`8FGrP8*;nf<zJi6qN5)3Bu$YrpxOgBDn*vh=#ce}y87C_v^>)3Et$Y`?pkpoDXMR%4rk)Y|UX3z3={#%qSX7+sN@vrZd-8<QZG?1+@WqEcGC0#9!wNl~OeVH-Hyw@gGgu?D9YL}#UzB)9`k!%)#wUES`ePc`Ri;iOtkZGBXI|&qTiI=mE>5nfsICI?1rt%{lv~jR>IQK<9)E0%n0IY_PkFpv>qTar-QqclqmrI3XLFE(#cnp64V78XfhfaQK_F1~<N5~YJP{lf%b<;4fw9(N>(M;T?|F}glFo6q36r%N9%{3Z&V$iJ4b>9{Lq8P0h$XPyRVei*QY0m^8SO}+ROKXE5Bh(m3P;7=euEI05WxVxBocWl>`3A$>pwg=L|8HjM?64?umKJc2S9L;Jt)c7lk|GRC+mEh(v;Q3CnbgRRT^h>uF~n!-JH|K*t7tL2N0_3IwhU$s8<&ym0oE(eJ{o*UB>n&>5KLGY*-(RPOCelGuD>So7M?uo&KPNT^*EiI)5%sTHy;}C=6%cu@gcZrkcgwvLP#bDir!`%RG-UVWNHhqJ7%bf6?KI!vl_}Py)40lE;I0Io6|NeQ-{{!Lc~)%W)ST-S`pLJ!~np7*oL(ygo53wip)>=q8JL-U*e1o**bMX%*)}R`0^Ch59)c^0V(R45nda+LEy#7Umu!Ol|Hn+h^k;T<JG91Dn}jJ_m4`V|Yic$V~_+@TiCcdvFm-fd~(NfF{xkSj$V&5=9sAJ(cGh5d}<KOHJf+Z;+m`5<4Le3K_0#8Sk;0Cxd!?FrCs`m;cG)aH`ESj3hKT67K;`M2ItoW_cMd&SMylsNW{R3T&ul5iM&CgYm@9cMQPhTdTC*8U9Si!)5vhWj(kOp{gbhJYAyO2P2HoMw!z3<*~r5=N`zp9wAsmDShLy6E385ZN|f44+Bgq*W!-z!H%Nw@)|R&jEq=gblZ>0o-3VYl;O$H85s<Fol=-TVx+GhyO>GNXl0CDi?OI(b5X|ETy>nmJbc8XN9eMigE2Zp6gr4MESG+f20PDK8H^0Zi!!_zS0tji15gZe^*|lB$KH$bMkAfP)#j<hEaJaZoM<&N2+a)PfKhErU)Mllw^6&@dG=DTu@~o|*%rIY6RT%n!<cuW&rB}l3l{*GxKJW7i?~8!Y*{ak{}=0!()bL6UT{~sW%<?r6jMsM6y04MA7t=`?V>R@5@aK$p&)8n&)}ZyuE}7?ZZmxk4S#6!VT{tKqq!Vs*4ht;FPmN1!<zVF{gCybebh#H@od*M`dGMlpW~&jKNfr~kSDBL+gu?hHm8Ev>SKW?UW|1ZbA#ow8(wCIv00(5Lez#N+Qsx)8?V=}jI=hMIviU(oht)<vv{kRHD106qh%Tw$^+%W^F?_^o!4L_9F*)@Ec6Xf!w||wBZ+5dq0)Ag_yW@n&(*y`mV?|GDBA<jWjn3Vb}>2_C6B&_G~yC(RZ?MX3We>Cx>uK#j7ngoD-jB-bO~XkT_tqdUZbQ^npG&WV`mcDlafISjP1=fBa-Ls6T*zrhPC3{#L?Lj+BKVSM(NXOlTCTiUyNk6l1b#8?v=`RvRjN534AhE>e5x0kV0j<SBb!yO{#3!)18DJBX#KQJmMLx6iGI53hYYO5qh0Yy;kBRQtE3|KIvS)?rt7qqnSizRMM4LB_;ao`Cz3?I<x38Mkl>VN=7p}X>aH~UzJi4Ba&J(=VnLPk&IGkdxbPQq`YnpzDOZ#kW1N%D0Hu%f5utACW&+`uq3`L_HRg>ER$evG580#M18gERb!6w06NSaW}Z3_6%^GJKh?1`_N01ut?&H8M|*0@T`}ugY+9Cd{aCA6W^f7f=_WB}@osdV?P0J@i>=C#Yol+Tzrym7K=}v*QYD7b8Ze%kFeaS?6Ptw2#e;8_5$Ef^^_Rme>@POhVm=SpG}ePgN&@AXdM_&k!JNpth`t%%FfBLK(0E+y?tf&-tUp|XJKlyD3oHZwVzKhFFzn}GRG`m^O<h%4xWZztz*`|xRclo(f`;8r#oW%xy*yT7;dZCjFcvk47(^o8<>t>tV<E=Rr&Sd{Iu~TIPQ!)2#xPp|zYx?Ufn!*QG0*^?S_!Y=wW{8C3_Hw1NihYoxvOmW8K1EgR}@<TCa{320MaskfpZlIe(11_i@X`Gs#4}Z7VyVHX0K4oT5^bj0U!+tTS_g=<7G^R!9){JO+BtmC#996g|zr@)M8*TSH7t}7Aoc{QkTsi4{8Bwfkxr6$M7#eB6+^V7}f$Mr_DLoN?WYcLatPh0j_SSRQY=406<UxlTZK{91=+c@?bO=i_<t9#1G^lh*C)og-PRupfrlAD3(DPMjSGP0T?J4j3xjz&8_{-wL!K?s}Ov5dq#O1LN*v%pY}O;$0Eio=5rl*BXE9oO^Qbo>bqC9dTMV&JVO-#0V;)gU39ypnp#li`RU1PQGXveER!G`5>kU7qfN7p{BA!$0ITjwe7Q(1EPO4g)Bv)4yFT4j^C2-(@A7?bhE?{pD)uZk!t$!28<(-e0E3L!_7-Z}0Th%MGQWlZcThg57degoZ<mBTGiB|xw>ZCETwQ<&OdtyQd|3Nd1}@NDp#BjI>q*HchBcRQ;E8Yp?*LQ~%X{+)Yx#}^8bn7hgh!+Zufx*bO07+SbQ@uUMG_Dou7<VrrG_a13<0qJ8Q*sJ73VE`r5_@n@*bb|IlR`F`S!s?-8YFpt`ZOhSR*+vGBM@|<I`SWtjZiEK!(lw{nVhR81;5?<qP+n<#7spQSZ1>Pg@-N;;uCvyF+l&M$l;7BmM_G(Es>2&SL-vg_d5H;5#kQ#FOtG`B$E~*!&6SG>zGuCS;6FZOJ`=0q6!4<r@S5KqqqOI{>hO4#XEG-amA(8+tafhS)X%`v+t9uMfw0bI<`AbVy>T-kNQ}#7_}vAfZpuewzPNe^Q>3l8G1<z{Fa3Q`{g1@C!uvwNa_`Yf$Y@fN_BN=CWlcx%45uhP+z&@!X48E_yFC6*E#}5Vc;vjNlzQO+krU2=1e`fFO6b2`HCQ^V}bWeZtwr+Ij}BRxtUT(SgCh1Tj3@vx#^n&(a(eits$zOTqyW`~e0u&@6KqRZ_V?;oLv)LcI)=Ddvtic<{7Sg406s`gjkCcU(g|*C#Iq0pddIPs=ldaF-`^LPF)YH%p~s<FNmVX%|!x5y@4Cc6a~`Tt|?vbyQ&49h1OlWSXK>M@6clR;}+6@@1etHbaF3A$Sv`JrW98&*9RSSxsY;S5r~cF3Ca7e4cT*_+8gdI%K64`$l2xWxwV28jW$6HJL%h>ns-MILJfB8@&%yjU^yf-WQVSyXgeEQv)ASqdtIHv$KO{`Jz(bkRvD998kSfB1o<A<WjHyR*Hi%{zG?mEfC&2wptMyh|S?9X=4dTjg4uW9~!zTugnFX<-S~X9B)||m-D~9T0Th-x>ZFi)qcit?s;sjhiflG(;l&YID2Dr1H0ar2=yn_U~?yA+tP4K$YY|s8K)uju!G5VCtavgdR4Ik51J%YcQxdtl_lj2ekAzhg?~uk4`<jufHZ+sM8R;5M6ky?!|xUW585*zvtRuu^cuT(7d7pe!w6Xdsaa39o{G9jvfwf0y>3(_#}TLl6lfg|*=$sg=P)boA0*Ep1_|DRDMQht)_Djbhb5=#4Jlg~+{pbGA8M>?JOfI8_={hHP#NH@+_7S_w6m5C+(3OXr645VLqv+Nv;dc#qe0h8BEJi*$)NH>$iET@rkjL8z8|$`lvuI)F4YbDwj2!Bvgi&vhTB6c*)|WYw6$A-GprV(>5lMY*L67r-jN=qdF2o?6ZaXeHsMEr{}uFfoL@~F&=zaKqsKt<$k?JzF1oJ8DsEI|f(51KeZ^XL@godT{$1?^YUNv~X3PHlH$8b2il>wW)9U%inO@_k?Tp_Ga5uXP*S1+MR7l+k(${GveNEB5Cn3Ik@BTmW6$f)jA9jlivvSz?T);C(hTh$@?3@Z=2d73IpH$P)fg^&CL~rPI`2F0GknkA(Cb@zl<k?-i=r%HalwN{2b__F*`e^z`xI8`A1>d2t&ugb)=#S=)Jdez`I!g>`nlu)sqOg)~{XYxPrv>6Ujmr#CozQc#iTeOHdN`%dCSwtLe(I{S5-Hq9JyRAJN?3zWSdNV%($CXbosQ%pq0M--9NtS3U-MreBHhg6l1_n1z>Uc!ph{JI@+}1{r$D^&k?{<)K1yug$M}psHNV9G1M9mbw;W9wg)vNSAA}!t>}fpSj>oe6lSdLXRuNMQlF_8PNJou~rFmgXkeY5yP0hRUG#!(G$a73S#KzGj23j3psCO()e#!4-`h_5z6vyOa!Zdkt0@Y4|%26~8&8N$|a0_UN48dhZqgB%Dukf2vFgGGc^W@>7^hGt~vPIF6QgLG6VMper2}P)t=Vv$Alj=!Ue@|`&fF)fCpu8lp4w`P4YMeQ#p{W39rn)+WU7`X3XWsv<32s0T0a93VmL|`O?IZel3$b{31FGUskP4$=i6xvx?tRT5@a$ozZyWspzVks8y;A4c*ZQ#*(xdt}T1!VZvYX&>$yzXYD{pLLkC2F6zN3+xT8qus3}*qU_^4=8ypSm;Ex#ot1gU&!!h~MZQM~m>R8~sQ(O@D}V-#F~;;(%(_%EkG>MTMOR3;eP@E0f=S$r*t^*iNbpdl_HBg|d3eYc*oOi)l6PB0LH%VrdFXu+w}nHy^Ru{z%9VaT%rogtbwG}s>I>6z`CvBe1d+pK)m!Armr(`H?ut^&2|ypcgi7J?1hfV`1nWOKx^ooL6b9O7ie#hmac1i*r>BDR(AwkGEwAp0VP)<zno!TPl0oNA$o%@a2!wTEAumNZHkjdf$M$Tsk<UvN#Zbpe%y{gpi+!;YzGe<F@ZTnxS?I|Bhc>1j~KR@AAklaBeYd&JpI<)DXewWnAY5_uF*>Lq_E?*Fk_Mi9wGAAF9ZyrmTw#St*w+s>kfUkVry<F<<J3oBF!WUmYL@NmH%N^7!5Kd<Y%p@62-OUkl_rny2ku=M8PbE?=C_iSJb?8?lPf;gD|uj9bpzW}NG3~nB9m+1e|Td%DO;N($r{R`b}&FqZw%lkFhnXiQq9SUb$aRhuXX5G<HS@jx8HX(F0F(j>&%7>$rYK4(mUR|y}2!Jo#72GOIlZZr=yWce5Br`Yv?O_P>N&M!CBsjiMiW$$MRi5OONQt^(Ry2IYC8k4pFmYH%7Rqk}J`PNUS0LNUu#^M&y$jvb$*Hoe^T6&`OhrJ+$kh~ne9gw$fv*7QDzD#Wmjq{@nDz(waAriTjj+jJOf}qyQqHa@yM8!W(YNS7MF&W-|7BQ4zQ-{s;)4-!H1$M+bAmE0dUa)pRi|u-ugBLdKm2y%Y4z-2pw3kPIk#mpxYSTi8>9p=^Cl#&$!;VCpv7{@j}jeTLy5e6u0@-gG2Pj3`{v_>cX!`10nNi}|AJK-3{(KgEU~&!0rLq5ypXoaI3Xz3@oN0wv7Kgx<5)%x7hqn2=vb=0YJ>z)4{C=}b(y4<P^6t%w+aSdp3C899-Mo2mCEICV<~3BO@tlO=>d$2Y50>zQ6p(rj41-^;lRtCs*=_zUTmI-j{g_YzdJb=qUiV!NXeuJ%sVu|F%*7$%1|%4jhNA^f^~pJAxTG|Z6_!0uEp^C`HTruzKmn85fWo(MKBqRNSiFc)iAC6HPCCB?pw<PyClQt_!91nA#Oloyr77_(h>{W`U6M>t3HKUt`+GFT}DFNwmfL#+Zo#3LKD|`IJ&V^H%{}aG|WPt{Un+hf3#o6pt{tlKNZEF5eMU_(iNyEBfCVlyODb|<So6IpusV>belWQp2QUwo!GxORTOz;V5%4ay|lklFHD5D#-SQ@u0Uzr)=9-ny+C;2!hIdFS&PK6gr8!Dh1)c;)mh)kIntZFPXWQUD$W3Bz5aWs*dd8?8p<|IJ<}p-5OD#GMYUs>7U4-tnF{yx6@;+$5lf-}5Y$ypj15)6w!SO2h;flo+!pHMl9;s($+A&-W=RMM9#@hu%lBip3vvHoWhkSUUZYq#gXJ##98fs<vasS>(i^Q}<X(yLyozqknVN{-isye>#{)nt`Qd$GFRH`_g{aP(E+jP92sSJkK-3yBvJ!(#2@Xoi$lf*h&^d^<b8v|^d2n+elIHO;tfijpD1)p{Bbsw8=^%`T9Uk=ju6mO1B`e9iHRZ3g10&8^69I6YqlEUN+K#~p%h-P6V>`WtL;5bWksY$A5!N@jFA!)Q6#XnS;35QeC_PWvl(^9vcMXz(o!sghC`=x`-!_K{*PLcaD6sWf#&&Am2+^_++?E&ljiKbwZNsA!?*dkeCQ_BW2{Y*2-cOlHHQ7NCk}iwGCQ1d?kmNs)!nu}1>P)2k9>I%-qo>S2;bM+LGQ1(Tmg0hmI0{Tb18cLfO0O!rnl92}m{*qLSw42+lA@j6Y6M%b1(m;B-B5K!H`dw#UD~lcxtQkDk^Rb!E5}>3Fk(CdY{)z6^l%TYc}?k9eJs5a)-TQ7r_rK-GY1Y(#R4<FC$KjPaN3(S|K<Y}eIZq^^bf)<4RSBkpG$cL0`V?Ku!is2W;yg3a`IOb(H>a%Eznp-fR$v~G&Z|pMj1eU!0QU8A!S-%B6u(IJ8MsagC>b!k`n}|nlDLE-LM*QVHH*Qyvmxtx*;w63^4wrBO!`dK@j!%P;JBt*euGOy0~RO2#bs3RjaKktfJo5p2w!X+0?E?tSEPnd7#fLL**$IT0ds*UZ1l@61$g+D@o+s$a%x<*guH?seZICRq;}0;2O#U5n=X^(HboGME=F}NeF(2{0@YE9|3Fu#R>!WmG}Y1V-E^DDXZlO{?$|bt)orKd4lm48v~YDi;<1*UU_+p0a=aN-~_5g6E}4_!{B4N6v+KNeEf?_B#0)S?~k20Wrk7K9B$fZuC477)VP6%idqNX^41C#tPQx>?n@Lt(poCmf}%KTn%Z5Q+ut*9Xde%fyC8^a>eS^K`9*L%%PG?*T_V6)oFouTV6zI#us5Kj_AG9gG6{XZ-9avdrVQG2szg8`f<aE`hD!=1Na5aPN?8^<m+H!A4Z;FQ6oy8^sRn7G+Mj7UFBl6d!rzIyZGntD5jV*Llzx_eLE(F;9CJ-zyOu6&v;V7S4z(-#+gi7cKFTEL`J`bBeJ~?NMv3}Ob7_k)D<HV)R+2|>tv9MCsJVEp*SWi(%eeyg01Imc4U+H_8H-X};Kd@xvpwxIalBNq`?CWGk<F(QyA0+Goom<{vx>u{7ZqvO$yuDTY^CG|H7dWwSxM$hdJ&tg^S!G`n>@sn`+26Sam9B2%*(uvLh&NW($PT&7i7twU&A8{kqP`jRwB97@_5n)+g5k<AB;NpgDVjpF}MFfBODiOvBQ~r4PAhVqc^p#&!_I#9(4@DnrMll)4lBnA55>w{Z}*kv(+sp{f+{Rk8&mANFOYOG(>rt?Av`7n(NQ=fU({Z=3<@@zB5FE+gig86hoQy14Q5(82pVAMgJ=vRQ2ErtbJ^1Z|C&jq*1ongr=?6Vp50ba)fsqIagC);D@g6F~^#O!JA=FXt;BT+BbBr?v(hfOEVafmvv}nW&pq(PaA3Q&<#CiLH}^Yu^7*FwsgWP3oA>u?5Foh-R}f?+c#FN!@1wSM&H0WO9+Jo^Ah%5mQ|Ca1u<#q_5hAYyHU{a>=v(q@nR=_90@TQ1%j13{0kjRZ|jZI7~(g}3oe7f)#66vPFd4er5m3#O}SV05S)=p^z#7jmrPz>x4_7-8-L~E%%D2;iw`$-pxb~D+ZVTX0=4S@dpZ0{0b|K|#Y8Ng-HkQ6Iy0T^h2^ze&tuFE@_AG)#@|M@k851E(saH|U7O-1+tuPFr5ayVoGX%itcSFDMBfricgU?a#R#t8l<U`8z~4fBR@*NTT>=P5eXZr8f!{8Z!?G~#Z&Zr)3G(zmLzgu%E<=Pux$;^dWO5mLuy#zV&XXaC7jiMYnuGl6A(t^7-33|4{FL7#$4|QMMH>_237!~k0q0r>tw|j=Dd0>Za7X`x&bPj}Rk6M6BK5&j1sAQ0xh-9<QA4#Fvlzsur_JM-?8d)fn-Y<kaWK8Zp=0V>WTkhwMI{&%>`yxxY53yFC1*@TwIe+T(Rg0FtFcf!uLyaMTP6*_oYDYg+HAK7>eBu7ND+{dNU5-_Th&}<`_HVmc?>ZN-WnP}#(KmBn??GF7ZBDF6b67y#QzW`93>uM#gnuiZJI}(q>9JZ;68r1t>G&kn^ZXRrY4x8gQc8&Fw?iX(X^RTP8zvFxnE<Q<S@CLO|dAFHFIjTlUelfT3){#5%~jz(Qk$pzD4&9u;cg^^_BamK?>dxmX+O757xw!H3rhdiczeSn;egSL*KTVVS8Kyd`!<}zbH<kYQZcXL3pN^<MnQcN1tVJQCfKBIaMh%d*^|OLsJ1xx&&#8gF_W201&Fn{Hs|FeKlGZwT<L;;vV5pv_Kx$rOx$VEBB*7I@Jy`I)KlH0a*dlonI7soLnJZL7UzmHIl)1DF8m)CNPn;W5GcmN!XEa#PeQ)At7`U{v*Jn0(0boq;`$~z04<v;(g2WePOZS?BIGK9Q8>mRkZTIkZ1??>P)@<G^L%HV?8sMfHwHMP|QS4L>B^!ufINwPz<R-Rl|N4E-WdK{EFOAr?L3wXYSz!pA?9j7j{<cI&=#G2pDF238_7@l~Xy2UkHsM5FKrg8dV(Dsq&1yBRR31@WU{|dK22#9y$OOXCIqlV~eXzEw(rb$+Zo}n!MdA$*slJs<)9e8}@i0>q;@(R?(}{Z1cO^AzK;dCj0IsnHP<KSPmdWbKfcDE(?0hXxta))bPb7Y*Hk!nKmh+dE5wesR^fVLRk`{CwiNCehT)2*4|&GDC^p@fUuo==YdWpQ{?E;ETXse!Kf|nabn?T1kf}|bQT<~^ce$v)b|@h7UtQb%KRHapKFQV>`vuS15k5W^U}5U4Ssdgjlz@XQNu;>K;|3EOzK%@#PNb2sB!Ck{%0VcXrD@~&Gm5R)7^bIoJmxPK$8WDIZ<RNWErw>MO2c~#GW+>o4mGpd;wU(YqL<4NUx%BzJ^4h?1KDKxg#Rd(@1=G$QvIwzPtNoyFZ}s=HfUdU5;vaHqlNcf|IBll@&r<;}F}ot@{2DH&nQJ$W0E(kmks_aV#EB70ZASmU5e`ytGN?92gPq-$>T+k%$Zv*>9GpqO{yh6DpSZ?(hq>JN(}wheP&Zmzeh&+#_8E#xG5q{sJ@ogWfh+^4+&rcHK@fz&9Ez@B^G<s0(K<CLhdE&4+%9JY&#Pe++V(c@qWPxN7F_bkX>){sdH^kz>>scv>lfRpvx@f+A}4$KG$My5o$0dI%Vtd~rN$Q<V`Gb-_hyp`Q62$a2YVM|T8pONa{ahe=@=F9UXHX1^yd*HrJFa%&9J`o%wxFH74?6Im%4o%Yi7qA_+>%fYgd7{+?Z=QJLq*%w`c85(LVpjm~(CR0jqXu{kFrvyXda9~RbT)O8HqH{)uHZ?Pmt<U~{<nG}p(A?N(V`4eam#jl>jJ$00zLx|6r_=I^2FV7Cr`ZI|cxedYsp>~`&-?H=HzpVnxI5Yfrh7YVn;XjbLpv}^`5vu=%jG^{^W>Cd7Q6o8A}NcvBircu9quOE6epN?6-TDcmmED4*?wI-6f8BccjaU*SI)KF2RK7iaTc4pPaADjS$f9t0Imz{Miy)&RsmkOJ!qY{Wx^DVOSlJc4WO_I5p(=xf~z->4}S5P9GLBdu7RW@3<YWj2XaM9qsfR|W{|f9BmhmzU}P|uSeRkN>i5$^1YRcv5$P^!e$Ut+VRkfFZVQZqRg(B;GJ4G_J_G!3T+&qNM9CvpszDCI3!o|l8!%^o@YDwJdjR>I;DZw@Mk2sNR2oaLTA$$p#zz+#E_xa;<=q^g))9-<a@Ca*gqgBgk?9}1;+C73aUQl9Dr?`wmleW?hrky@j92CSS%A9JO^GRwnA{~7LjD0-YS=`&Y^V0s*MwtW6C#%dO_lKIND7zpVr3?ocn;(vED=v=lvz*0M<?>9#jCK^GZ0ULRZEHc#3Y?zIKn|JRG($r6ddCm7hrGZ;V|H?SJ}a0mvl~Fe(M@C5uCL!$;;dyd9tqdZ7%0pEzQBcbis^ujCyb$#b~K0LN>E+{KlS6)G@tZ%7M-I);?iSvt3jPP^Z(m7xgt)hL4gpit0G7T|a%;A7(a;aAmd^Gio0?HuZ=V3UBJ65^DgkqTyQugC#XF`Vvx;3J?(Nc>bbR<(gP+Hqz@EvV7igAtsPdO&YR5+Dj`Vg(<46-UW7JNwp%XpzLpXQ{m%FX@?o-nugPWM8IaLY~UbQP-#yGW8Zf3VmU)AxvtDlB;Nll)JxU?L7eC(if=*$(}*|EuaGqk!BarEAeZ06Jsl5!t$xZ7Nsj$bo)FvXM~TC-me`lSos^uQm{%p(o$mrEMZoGrh>G;>XaF-S8*TPd`8@CbI?S=cDW!-a&cxPXYzo!EGRHA!c;U}sMUC@eHSpjm7@Vhsd0<OkXc3Pw3f${0EkLxK2^SV*%8C*Rl~IMD!*r`0%&o`=ys0>{I~Hk}rBoM+(`tXv4RfrZ0#{o}GlW<%(2G?wBxd9y_myRayeIAQ#5x?k;VJtgmjztN!SaMb(BbcEfJ64h#|>aHc{!^;nkp;PrK$LjjpMI&873s>LId)Y=(+5}t+Y}PoCX-$PX8g?oQif*qZ-TU$KO&n1Hdl^<9<;RR#QJ*U*f;2AAOY9NE<luGf6YtJ+c)c4i{7hQRoU#TNL$pJqZnF<0!2NLjnMm=XO*F7R_-JsO9vt6Uk5i^eF66HQ%lFr~+I=K)sNj<xa_<i6(F5d})fD(}uVBqJX~eXb7ZJxq&ICr(?7k1lDhj%wkE?EJJes@nkP`Q?I-S<cN@3EOad`5N2d|Y|E^#+gu|hu){|ACYRH|(^GPlw)FoEX7O6R1J7Z+3Ho9)v+{mr8>}YO1L66i<~HR>F7w<9`RJ0_t0q?e;$@kHYuyda`7ckbP>X;LenKuexH9tZC*vwTl%T;FbUk8Qb?{;5+snB6v)xE?yr9iC%W!iMqZA%lBcNLGrkm`jU7H)y<+}HERShR^Lo2s-3;HJXC9Yf$jcM)KvguR|;0iGk$%h-X5-KdEu|h8Lu8^oSZcFaRN<{e^-gIv5@I$FLTWU3+?Qoc8kcuF|SXe0T8k%&QR|sY3IhGp1q#c`nWzr)o8IdjU?>1mCZ|VyA@0-Tv`)Lm;MW7ho!@^NwUK3#h+}!z}orK@0ivU}Kw{RMFcGy?tU5M!lN=vj&D;uanFRGs#eK+JvhIr+C%+aASMmnFx1Mc)HJMKzNG_-&1GY#iZj1b2u2xA?R&ucS_Tvb~ie@Lxh>GJwB6b+(yPxN955Ytq7J~aG$tsgGbaS&i4nyvyB(wgej@(S%PNcUxJdXYV#Azz%GwiTzKFQjjA{;C;fo<T_D?HZF-!l{cnS{NGXX10W&71n1D3Mks0!9bZF2)3f@<Gx#l4=!IaHqT2JMrS)GIKdHJih-EFad@~HfLW#+8v{~>*O2I`Hj(sL=1;NW6gw)Pz4F%N7hm4Q`5@pv6GULbQcUJPg7NNhCrJJos@LP=gD~U~iz>_-#LZ|>E`bv+@BxSUYq@7rL+DG3g(4#lf9@z1h}A^b^ibvodk-i;D4XDbW}pyz8kd`juwJ{97`JY=tch%AxK>vf<UtK+J#pJ3i$ve(xfGj|Lx6)(qo6w3bAhL3GGhqJX7(zZQtcl}maca4xo`oPu6ZbgazYi`8j1C!3OJ!AruijUgrSj8%+3I7-G8UMkS0jM*2=juJfmM9^<<2GQq=#$1}sy2o+i1nSK5>c^E+N`9X5Gwrfcgk$hb(eZTb&f35t>p$<uL8=O|eobYPkT^yL$`j=M$hv$bx|r)lqkn%7|SBh^QE@svfi$WPy)KdyF%CTK;<!^SWM4NiTWt-U8LZgEEH;I01izQW@^dtAz^Yr-&8+26o=1X~I!+Yz*Pq6D#_m)CTm#`_6JpyX7*?sC}&4o6HGNsTffn0^2dzw8aLio-xx^gmxpkc2%)viFmIfq9sMrV*>OS^TX*sC$e(!hpj#6i(XUPH#2=2~$;|rwRHC;(}+>xCxec;7M$w*4p>jnK@h6J|L~hSo4vmL~30s0M3<|gjXQDZn=YOKkCjql@B78)8kH`Z9%uc>n7NGSRq+pSEq~_MvFB0TWs>uCV*Y;!f%)D?mYwh?$dBTt#^6t<l>FI6M17G2>m8AQ^9{Yy3b}Aw_Q%8vWde#Q5>i@LR&r)r9{gnFScq0C~-}a9Ae+6-zXc8oJ5+d2~|bJv1%Ju6qf~Uh;?QRW}?)n%JEYbW)r}zBPThCj7_RyffyN6n2q6z;vR2wMor^5?9v+prJEv7D~XRXg*xktVKZ0HF86gPvX-0P`Mx+-W2HBR4fxQVBqFOhy@g}+s%Fz~KWc`a*PHzyLy8R33z51jsw8r>_Kuf=sewain*tOn6D^IqM#TK3V8Uommc1P4_7>B|SI_g9B=PU)p@&)zBzAL4oXq%WumD0Ti(;bwi3sZ*oKmA2thu6k6Y`!Gr;-7zZ7X~Onm(nms0D0o*?|9$gd5+D(SUSZ#Gb+SFZAL*A_jTSgxiQE^tSW;SPbRq1Jv-2YX@F}Qd5k<GY?Nt-(?j}59C4F@5A=4TCU)#;rt<gS;?PhbE?TFGd0g4$?@@>EFG1FQ-RrKxDET74XNRo;yg`hK6tg|+O$~1Xu6_XFgGoi0{X{zk_N6sBZ?`Wn4sEffmvx#wtj~AIaD(&1PP>Q-}nxl!7flJEk>Xl4JdmxMQSE2q$7~TS3u+5@=PsG{ZiXeRLDDp9)CbQii@ySJXc~Gb#@+Ph}RbnprA$g1%Q9|_Kp{4bZeNB`UOf!HqO^w(*aD{SK5HMrXagrwuo#Y=(Y`u4))KFk=a>6b64pXAP88E&%o~DIR`+|wPpySoE*Fn)Pl<HD|zl7QGpGt@z@lo&0>?OGw1<Hq4-=W=55m(SyBs&Ga+`LFIat&9)Ni;xakuv5S<}JCIiEK9D=I#5g*(OPY331^eK`b1cW=d67#(B3XcvQIT`_<`Ef@nJl-BJsa;}bX{z2uKcpB@^C^(a;=9zQuar4J=S#!?`&Pmw?`6QQP~TegZRVvN-CnxZ>CIxMVNGLzLEUIxm2}oB7gkGM?|xQW>XVLTDPNK`C4o;fBGq{8xfcZzEx$5_v1c^6AQ;S3y>sT=(0QrKKIFWGxT8w+{Ku+M3ztcY5h|(=PxL)?c{7nj8jnAWpG|B=hO&unlpiJ|f^b(!8d!|z7@K@fv0ZrXxN=>?n*}f}1NK!^DH2F9)GJQ5c^o1>ApU-EN%8>rZ9fI6In`h-HFSyZI^8{#dB-Mx-P4E6f$;<ObJ_pWzxn{wu|Q%3`O-UDUNx0Tr1!%+zY=MhX&@^Bvoz1^57#I_LB@Jwj*Bzf_Bp9>9xq#ogBz*tiEK-Fh9B|vwLIR3mER&s`><UZ4l2wh+0hP9oVFeNl=Hoj&_&gX`Mv-YVsmKU&&@fqDrQMW0#w9@QdXVAgA?O?e3`ye4jYz5lz6*^fXI=!lU&PTAERRa8`b*<8j+LD4Tp9ls!i@u6SB)!K@5bYnstRKl=^X$yr9Ox&G#-EUrp$ZsBTv(;bJB)<i(e;BBwu^8mQBt{Jkv<s|Zw)E+qeARuKEtgW(<!$)e;G`1io@E#kFfw9RzBFOl`i>a9X>?CFWRdB*9M-5_db9!#WK8{Eg}C?u_M{e6aTmWXw;)G#OpgoX;5(&&DV5nn~QU9?ODU?tK9pt>njx4d1R9weYVX3gTbo@t&gIE>bUp5oj0+xfwQ*dR3Rcs6%$VPuHl%P{i%slVwvjRw|19_8a)>MtBJ{0oB16YU-V+%PT<9ur1LT%6zp9gqL6UyKj=`^bPxyYZny9|0@26acalO__uNjq*#3Ix6Zkp$P@x#sCBp-A`!NrN9R8a0!&Ey*buE9XD5(?iG?fs{vt%U>@RJ>8U6K!|DN$^5ZnGp!k$#mnLk-bt|oU<Lp=+zFGO^C0?P3_8inq#y%0=X8?=o#pmrhT%X<moP&s^()7>O?SVFuoF_H61}YtwG&EUt$xJ;cZ5nseF0*aU8;N^9xg(8Vgr_?HnQb91Dn;EzUgQ|>^+QSvfX3?OjEMQa9GiOLv8_sI2$RRsshW|Mm~=0L?s9ElnG3rQl`yr%InudU+TX{?R8uhOG;Og8HVswwawz;@qCaNs>qJ*~y22$TC`^LWo({e44?q^5F^4Xdy{DiGdZ5lQk1I~F?`k^Yss}M17rXLX$j1l4ybraJE^$W=CbUjc0=^u?fwLO$y;BH|xWs))XNi?%Z*4pQv*S@M>kT@Dr(5NnO9~M6PkuAV<k|6P<3XYW28m%Q5o>O`GyJ?{S6&jHLWvNNuAB|>(MP$XqY1f=u*Ut!39ETL(!SAKB%JC05Y|EWATRC$^9h=%3=GK6JCW+*O7uZ;;5k55Yj71>IKJ^w16pwk+<8^)Y^GzR4MhpbIB08IyyqMdI7*pC^H}`24yA$(Kif!wj${?p{pjJ}e`8NtJCiG^#ACqKvDN6h9}4l$SAWO1_oKKNYXniVc)Zq6gX!-9`Yo`<4`r6?a+*<GK1D`16IZKy%d=tO0@;8ux|_v7S4ny}`S+XH8oB}+eUe6gWa<jfe|c}K@Su4$LDs=nb2;sOs|SP54_*<&kg8L^srNb=avLjsqgcDc6=gt6p?v^-m^-AS?;tZ8FbYyRQs6gn@@FoQ#Etzz9MEo6&OpU?_l(;G%rI^!bo)IxM67;+Q}cmaj!*6Ay}g58-m-|{O!Oqz;dhsUAIBOKkI`I`c=*;KZFBQ1M*0ZgO5A;3cmJWt2#hsLpqDC@k&bQWe#h{y6qG@EdqnLbf6U!50kRQRnE+)ra?<Q}-}hK_nyLpE4-p(F8|)VAml96<sWkR~EC+zft3}JF$>g>Qf|mpCO+;?TWRCm~K|PC)XcAMYZ<Ir?PW^BI51sWU$_qn(KN2&5Z*v?^H&Kj$J#B!>@_^oiY4j~&?RZO|k}^s2*{H)B0w(*#(Y=fhYD<30nZ4`3M}R)3R(7*_Gv0O>kaW58viKKa^On!80OnE3vuM|BmjSt~-)RMp%yTEGAxlgrN_Rwi<AHX~TM_LKGN2iWfcT+rO5Fy%O**)AF*-QN1zzilr99qOhAeY$VFsI04dG-kUZ%s8OAi1l2y47%bnZkm1xJ<e%5^~EL49m?s49#EOb-9=0S#qjV0wlF`-yC5fz#P~h#5HKq_-`;md>c3V7P?YnW}y!oM!bdO(%$X6(a~CuN*^^;0)*li0ol~LZ%K>V4FDzPF3+1{nt3`1HeKzWO!0RRou0Vs)rZsjlfKJXe7Zn-4e2OwF%GzpBCK~3OS`L8T#Dzr&)IQ`;9QQBNewMv?+_^Mw?;Ednoo?T_B>PE{=d{hTFtBemzALD|JT|%<!pkw5MAk&=Zf(Q{;9Vt}5rvFr4gppPR<AQ6b&`&RzPpcKBW&>s5Ad*Utq3V8<jl$Xg9j@^xB`)0ZM(9(YdBYPmYyC9lgsj+`xuDvFBdD!gE8+r<q(e^@Ex|Jf$O;L{k4EpUpa6X;>%S`1%#iDZYIL%Iy+lRs3d?$gaoDnyC@kghgO0s(CgAX(m-X3GL9H)e+>B4>ND@BGuLs;^v!rh4eV=vQ%+gnSGn{(yQF7y`cn)CUrxfQl}|p2VxsTg7Bc51Z4*u+#1*m!;j<gx(mHdy@!9yKy^RrF6(Jq4!9$h#R*hCi$<Cp-T>RD!aVUR}_q|TL5CiwF0m(W-Ie_We^o)Ba2xFbgMUSQx&MoyhGW*z`?6GP?Uo+LT{XXtsEjfjf(|)pm~qkr@>>XdYYvW%FKDnb|Q6~qf$F-a26T%nk~p0q4%+2%ABPGWtH+hC?*^>0E}e^91b%R`wC`e<OeNGV@+_iRaM~5c2eg2aq13)0j7T8$jX4{y;R;+(z?O{IEoB#64Bada%<3C_U&+dIf-}l;X%`e&3OZ!y)0Johon$a)CL|w3W3eI1QTWUMg#f!^)tQC0^DIqfe=DQ9F1SlI}Sov9ZnECXaNp-U1*uv^Py(s0X2{YSD2|Yw$hpQ_I+Sx%Xm|qu7m#JRFa?n9*?jam?))Ep4hT7@Nbedifvg{z6&^EHj|&YS5RHtHQA8rXM_<V90Xk!^FP<>G6Tm`$N6j+$86YKmXJEbb{Y^rf=iBU*j6cp{19Tsu~(zhTy-JQW18glQPfpgI{#qM*3@@}AS_Wl7b?M>E<Ur3q_?TC16LHSl?gc-I?rVe;t#XjCR32AVmN2F5k@C}!oQbF{S6NqW!bUjbKTY@?}1&SaBIr(B(XwkDgwXdNS;iz)!gEz!^~BU+bmL!4w%HCwutG8#z1n5p#N>a=!+M;M!Y2?RP%Ah7EFzU2GdYd-t<Lz_)d`=@x1q|0jG2g7*^Dw`5Z8&+WW92i_BC;+4QeSa@wIZJot_-`pCq7)hKWsf>>fn^edo80!EqE`ZUae$R-QLMU@5|pgG4w`8h1eW6No@;hF$<GfFMmBMbV^4BhWktO2J!NMeRAC&I9!@}GMiP!a8nh^;vW$Z<6=iN@z0K?F6`CrkbpcDMVpdA)_eJ`m!#xm|`Qta>Y3&znw`v^h|aA3pqFhydvM758RhbxrP`g6A#pWB+f9&LYT8K5JEU+dn(Gfn5r2ujs^*Te#vhLxox;iR5Zps4u>wdICo<UGgLos!Jz!Do!#%xP|b>+;@6#Ow%QWSH)1X44{B!OfL_`D6SMxDqjmh7Hut(^|lyt9W~KFDy^|-uI5o<hlXK6$|u@;m@07dByF&c9Wf6lA+u)Tq!_5ee}T$7-c4DBvO{&M4xXN!RRW;&Nuq%Ay^T{tF{9mNRf659;7rv9_XYr^J?*L?*NuqKa63Rd#~$;@>Y;4!og5|ays>MvFq!RC=fSy_$YykB)86Xj&RC5BXA>lw<VmoXk`LSc(?RSH6;u+EKX`%{h^dnIRBtADuzfIVS_PbUEhJj5i%vq~5&*@D@(i&OSkQRV^kS&6O_Xec-i*Ekx`4^n2DQRLy%lRbyx<$qmkYuA7Gr&^yDB>)_u5(tP6Oo-bm^5`;a&Q3$LevT`M?MTYBmMFr-M!$UZsU~g=BYTM>H6Kr7pw{xJAV*OiFI<=wB1_G-q82UYbbpk~fY2UsQFw+cLnGw|N^U``vtFoE(UoUfuAtE07s_H0X3ecJjZL!oEXxv$(<f;4(Y>u~U62x%j5<RcjgsQ}K;hhZh9KNAFom!GEUirNEp;F0ydOLLg?Qvc;8t+JHac5mZyW4ox)-HtMYo?JXvhXo1h}1VmiT;F`-uU@_+>OiehMVSUNDF-OS}r7|b^3+D+3V9rD|G#XkQ_GdqYX#N}{VlN;ULKt%^*uxPLSk3s(PMR#oCW~eES8%jjOcqL%R~q<FqTVmw!4&1nMCt6SFQb4|W0;AY!qcr`PS(VqODDwagh@%>7Q$sN)r4~<*Z;1i+)B`jd}}Go>osZLOmuzY*S8$cpkW<vM;S{a>kJ5p;LoG+jOa142D^dZJqC&bj_aKU9}Y92ku6B%zEun6SoV;}ShKEq*dF?(Z&<A33KeKE4tZC}2VC&iu=1Li?`>TV1tD{m{`q+*cLGoIq@=~FI!sU^We9xT6BpfxK|{NSji+M>&iY!Lq=OdF;QSq;-sh53CDc!hH&b-ExC51-5nI%!>2;}C%|$uP=0rID%c)IOUzoL8zPZ+g1~U;9WT&PvRM!(@hsWj%e4@WJi5=}C>D7k~_SchLq?8JthPr*N!0BzVeo~@yXBfxXw;?hoAjl~ll8CJ(9vk4oB_g7cI5D!9LfPb^BusHrM{QFh?p=#>rhNeb*4Q#d-TX$Oi?`@5Rz@V2-(!j|*dJ}O2FRaE*nLi#)2iIVnabC%dxR))kUJ(eYkvV>s#ILI-j!<w?EQuomr+G4&0hR)A@eVgllE|Cv~y1rE3Alo+r>^C$ID`evdIAmo;(ZWe*sAsKZ>_73Z4UYM)%%$*2!yRBX@+WZAryOm|AJY*W#wb76O9y3d?Fkp-*iiaW8#{Xc;&<Qt@BY8pZ!4Z*@7dh3pc!XPhT7_SxU4$07e@!s($txoNhZZw1x%%tfUeRAtVYk0Ofcllrl&EfOYILF^M8#ieV6s!77QF_BQoGsG=C(dBgrRD$uSyS15sLd4hnC5VzsjDLW3RO==Ohk%8RZd9-yUi_q1M_wDS?-6X^@ryp#OhlDQ&D?LUq!|<0jD`VC%}TKJGp6oZh-=GHse~vb`LZJ?#o~BDLr%Dp)kql7v*a|ee}#R5AGId@nXm>odpG|_Zx9d>Ksaj>5?8f2?~P~%#-)wMKeo$${p{~7bL9u-M^Btt`fr{G6pe<l5Bav4>7(wy{_ce`tTm$p9gKW#uTc~0OE0{>vb<F5zmka;0MV~4H5NzMqUw50H~|7hCXZMYeiEdF)cREAgi*h^ef#gqnsoxeEbpci7LQ^Ctefxq_k}^^5u~SSNFzh|O{0IMrvFO^hGyJNR}Ko_bdJrRrUC=FDcoJ^+|<1!HZy~YNa|7zy9z?J%(G%!HFvTO6?ThF6LS4Y7{iP7v%lbqkBQ1jl`A99;*Jz!`rgfQQh!jef~c4G#^gz1YTrKrwF+zv6%OOYI47A`zx(o*^Kso(6F(Kiot&*Ds`RmXv>TZNMzv}xVJyC}kw;~)nDY#F&*<uYFPjFF>GsrW!NXHftgd}y`_6~>RV|=!I#8}Lh7sTqz-aR;fN<LPfdwROexf+xD-}KF#)-LN7?2SAh!vNT31oe;RZms#;F21u4To+2!H+;pg`asOfs~d@Tx7Y{^8g?oOY%ihtoJa<UeGz-dO0f``(v+GQ}ATVF5s9L(_9fVV{}1;psVK|C)KfB?<j!hYWnmr*Abtm7EPpcrUm{3AwzZ@>DUZwpX{0v5bws6r-PHT#wGBxKwKY`A&D+Wuz@QtL^GPLvMf8gVbexM2FVo3NCK)~VGc~Xg|%L#J40az8xwVd{X5l$!2*d_0|xkW7Vh6+kCF{+2{JAN6=JC9nU2Y4t8`n79-!$Wa2lXtP$6ndn^?FK85?r|;!*H_uOpm32|{aYS*p+m%1In%t1NRapkI_NGmb*5xj+v3Jz~iyv5nm+zB5R&61Gz~xPTuOARp<zmX{W8$rV^}n7SeXTCNS&*~M=<bIOVXf>_NuoMqYiBPYU$1GyS^abqd~o%x<^_HVU4+ON_k<8jWUy>t?aFk3gUeO#81A$z)BvBqkSllMN5IU|Z{3pVAKlIvMfFQv3mpJgUY6F7Jw$MOl$r!%!_Ue`j&h?(WhUem1%jAUa1C5LY|GlxRb<T-y5EJ|S%&dA-CE*p#CKQbF$c;^ZF@dEC}s8<Uh>G}p}@Gag|Ttq1M96(1@6Qlx+;@K!;e)#)-6w4mAw-9R%F0r`SHw>4S8puq$0--uLc~FlG>!siUEs{}~YTg=oTvo0lzF-`462DRH5%H4n99!>85hyN`V2tAeZ)TvH_K>ZyE`8SO!q*Fhx-BO=I0;BD#D2;Yhos6?LVg(MlTw|H%0J<3$$Y?X;t09JiM9gUB8>_y<|8>CtFZDtwKZ~b5H)ZnIDQh4!<$zb@U6$;rF5@|q4yrWqW5zM!wF0hOB<=bhYJ2<EySC;vu2BrYXSX(`pW*3%A1s30kOGX^Pl}%GFJ49={#l}BGeg-gS9%6nkFq^q>knL)C;hrCoqztdPzq<OQ!7CJrOQz`_5MSfW@+?KuzBM1Z`seP4LRber3V4p=~_sh;4U)!lxD;5~34qH!BFW+Dm!b<5W&Si<sO<h?=+8Xlg!hSVYAb>}qogzpRcXhsb-4Bu4~u3EzS++Y8;~g=bqomvTQIZilzf%9#>+{Ob*Ok$F-&bG2OKV?eFv6%WOL={ZW0HI2RMY=dB})rx;<L~t0CMA?Sq@T?x=byOuvN4?49l^y^02l&)rc!H+r6~&Jnr=b4bt5JEj0*(^&W+I>mVPP2o@XO3_?ub$@y2|!O1lJQ9(x<bsb4tJeOr=)@(ehM9lGsK!B^_#Gl~85E^BmJJMAn@U5QC6}`&A)GClErXUeg;1>j_&}bGA9zMvdHWc-P0+1w>oGX<-Zq`K-SOq4>aaf|O_Vn>u90zBSlioWsB5b9cBuY3AU&JAvUXm4n=VYxwDm_NZyfr3O08rs3}DQ?XIXEx2Pw9yS|G0yK40*$jiJ$?LoDy+o4D{2N_&a|t?qrcob-1X?@}j*itUAEuv{+4B!iDVyp1({DJNZbl}a^?1?SO1MPm2Xq)r?vEV@v;FU?wKY*yU7`I^P(9hE!S|R&_j35D$p5IiWoUc5e5A+xL7+!gBbNmlST@>Re}*ZJf$Rp84F|P5S&co=7C^g#T!6M4HbU_^%@Y6<8!mK&)FRBsxmQ}dXJgyKa!NIR*T`Glw-kiF%V1_-aMyU*zi?ZHfuP5Q!WQuhH%8Y#NcGnHC|}3ii%SCcUm*{-`c;PusQ=(p6um`Dphn=B6Zwa4gUH<Q*88299igM4?w;bYmK@EK3`H(^ASDe{)haCH5h3Buulb~m5_lohkNe#G7HV@^xV4Om;UFGRT$AE2g-}J$YosHAi1~B!vvvTf@_KxMX=F|iJIH#rN`6HKg4(bctF=<{L9K%jUhKQiMJ%sAbX(*RV{@Fh5x{~QmlzTWnUUu-&aqfhdkI0%!egQw)pusL=}5R*;dgVsxgzvAIL=WdHbu8L_BsNhFCiJ^`1!(8!nqug95_}LWe0QY$L<byF_U*@y^RTWc-Ul2=D@7A>lJZ>8x;WETJ;w3UD3(ON3b76OlXhrfW|K;W{@CO)U|?Cw0gFfHURg<T#PxPgy=XJ0}B9@K^Am&)A9udXpU)CO-D5`IamsATQ!U<vD38AVjh{&p=U%3!yXQYWPAPC#hM9@=UDSCi557ETrb{1%3_$r)rS5~20cbj1|zLFhg&Ee!84uK0KCUq#U1#3CG0p}fIM=K9|lwL>7<09EJVG9=5vuJCx_140pp{&$gpU47JC4zbeE%0-^HVHV7dO@f9FA@ytEF~R$WX&uu&?*hUougHmt=xQFS@H0Z;#aJg9f>klxDqX&Ebivt0Sk?;oj+-GYPEeHYKJ?u0_Ts4eldz7}5ByRM07LxkuC-GJ1<iZANfQU>%AGQ{CcCL_p~!vNNRcU-2d06@D(rE}lc+{kCVgR3BE%5_jbpVjEv9$}k-iZrtRG-StVHB?g7FTA(M9-({5KkUtY1^Pvl8kvzF^$8q-MUyoqOUMc#V3&iZBZJw$telDYc~35o7w`v$L92Ntvf-de`0q4rqgy2*^b4-=o|&P`el5Y1{hl+97dG$)$fjYSt_KI!O#uTZHMf>G%QHVR_h3_Lv9e`53|<fF(;1w`+{3s<rS&6f`RoH&P4R*3uqOzo;I$+oo3*E~2l}&T@#pNCAYqI7n_a@oX_<&)H4X;~ZV#hV8ro&;qV>ml{cK-`U`-FPDe#y^|16y#Ewvq{W0(YJQ<Hd}U%TrnEJty8l9qrr_yT%!pG!K-Tv#)a(8;s6l$c=Ll~sxuV9`E_Ck_E?x+{A8pA1ofIUEiGiMDV{1$5@t>G#+8%4o+oiXTTIcZ2?jU+e*atCWuc1K6MhdIY1iYUL^`1}pBglZ*|{`%J>Du<T1SY3s68i7M^E8}H2Mf=io}OE{#f@IT$M)o#+?^2T}HSk4>m@8Gx*cT_SiM<YKN`-H#V>-E9dp{=Y3I%A5gm1r8chYOaAZmxl`tG-$3Hjy2F))yQNFZX-B6yi;7G<MvP;Bg4Z1dL8d(JG=Vpy)#Z_ffiB?IW;Mgg>e;*Xfhyh*tQTJB9q+hvTLl*^NjC56X%2A5?Sc%9n%I)I-)d!Fa3~0@~&+9sbC$XnF*7DnMUQnkq0B3`%5);wj+!6l0R{*pt030nTB>b$>#!_d~&yj(&W-Kx=Fr=y}^}z+4k7Q1H$ebA!Nq!am{>Q5Yf9Oy{$+XQzCX^&KQOfZvMBR7NeexZ8Yp%a>GYih!7chJM_I<&a@w>l~}|<=O9Ccw)^I2MSHQ^Ru9dRD%H^yqDEN%V|agd+CNa`kmbSoN0y!;rsnM06IbKq)gq3nxl+9GC-KnN~;TPN+=cp>(0*69H+#ZWR=qlgG>G|LpP3uRRMG?5l1W5@RK4ZBP5yy6V2q1%@-=Aax`LoZWT~GP#o_Fe7A`zVv+L_E3(3wB559P_0047G3_csyU4T90p995*`vk@2H=U;U@@fGUHwsS5^ofg73r{)>zwVhHyr+Z2{wd-AIN}Vz5sx##hw&zKqxBhNa}4akLFonVbyMyR)1wP2#?lC^&5T(od&~d$YZw5Cez0feqBX<>!e`j{PU2iLe{VeS`X?8dSl0i`O%GWR@3-qsZ7Xab<COyKQ90>`@w^edtkX>M>DyHR3((0FL(u;x}RkV1O!<B91#qqyHi=Qfvu*o2&t6|2!^CcRH_syq_#n7(qTWVRuqeml@yG@DF|q(MRk-IyPUO1H*@H`3z?((@<4g}p{?x^?#GGbS`6wWTFft8f}^Z#32esVH1pzt0Zf5*y48H>wFm>k6pF?_?qT2Kqrqj(f5!+#8`Nhxb`2pSE49^}LG3^Wq|D*1xol>zNb7KDqkQOWC_;L%7Qt3DL^VTk&-yH<F!MJ=yg8+r)_X8{p8?U6DrQ4L+aZFu#5{!~|2UL8#;U3=)GZcCehfxxrJ+bp2Z*U@wgfa%U{8hZ5<%97m0V|n@-tR+6AUeRE8_+u8y}NHgNz5Lkh!Yg(CaBn0A9=ODX?NzteXhPfU<bSKLuSoo1-rXv@+qZce&E~hPBWPfdC?=saojkg=2s>46L@b$^vO3PIqQW1<|EWJOZrc4(mLU#&!3cG4%>1h32Eczyg#KXM~PFp`8V0q#Mo2K@p_p4C=PdN|q2H^b4u3K%l!(EhgOW9*e8wr}NSFdnSN=^ZLz?-=2AW<GU#G0USJl`()-lgahLSE|LWui1U>8-11Sr6Q88Lvh()@7c)>$P`5h_-8oB*A6bH>3qJUS0mZH46f=^)6x%;o5hs)Dt%cMA>l|6H+@$XZOt~B*3#F14w$z!n$~n$pNvo3uafI9Z&i)9#jjakulNns`N>Dd3zv@+{9})kUkG}N^KXd}U_1`M}rrs_qkBjOwDT1$+XDR73N4olyaNc6W>`X8R#^EK=%g`VI9TI$u&kVy3p}>LWa~iJCffz16tAR>NFqM0}h(X%$Ke7xWuY7Q95`qLg8U^1YNYqgn@kE6~4gpRMZsnamgjb5l%xg?NU%qnNknFx#T(T!nZD8mabfL}+dHR?W^kYr-6Ya)_{7DRPB3c&nISAqMV0hg>G^eOk<ql}N-*WyndN=d3Wd#~j(;t9x47nfneCBp!KnTV}v~buZVKs9994@F>lo5F}85zl<>Jxiz_bhUTY;Sh0)+h?1)q||aVp{e%C{tJQEE@;-dwes0p_6RqQr;k7|0yq5d}Sh4ZfsjolUK6gIw%>S@jrSu@z>n*sks?k#dDg%HKF8_Q$+>(NwgKBVo{@;smE6aO4{s>9;+EPsE$$2$cG0_gtz-h+>7UYEQwG?Lqq$|lr98J*GpY)4eN~AvypRq<lcz-haPd{@B;{$+WXaBZMiftz?U3(GBeVS<*JTAHrqdXHDkf6-h49oYwE{_)H7Q~D3<n0aLD-GW~v833R$BICY8wg3<&*vLScWUJ4sE8gRyrU2_K(Vg$^}9(q@e!ACU7v_<B**IHSzemc7hL+a$Siynjs}_GV7jpf`Alf<X{rEz?tb6;V9e5i4j8m*XMNUnC=fhlSaQ$@nVJTOR8;NtSi=VsQ{)pf`#M$Hn%<`NXhT9d}u)>1PONKALqyE-(z)**%e+V6$L;k8tYK)fx7IV}0P9Oz{}K<rXJXSNHVVUF%OU?5qCtpXi04n4dCwmv?DX#9bQm2%Nuph6DDBf5Z?nM*R%6_*-l%9<UK6VCdXP8B>@~K5Va#_pDFUNBry)wTnU#oGS;H8;wS1EeG_*7I^7$M00s(6Dbk#s)$58tiZ*b3n<}eqIVJrna2F|vhT-ms4wSk>eeSvxyUXc5#w?mh+x6-U_8M1fz^r;8|R@vBH`lah+n&4CE^0tVG@6UKew-$G4-ej10IxMxTS@u$wZ#AEkhdFH>&=&y?}16#NWPe*&*I=GgZ$#XFtFrL;UC#e2FVO7Lq92>T~HTm@Zz;&d_t0(A+}`63TDpr3Q8I&fKhd92I<mG@DeUuR{3AespY|B1U*Q^!FRQ5>Y@Aj{1H_@k}hO0H+y#vz-}gX5af!D*(|F$pn3i3Fed)mI%N~Zs9McoOt3G1cF7~Tjon&VR+%e1oKTwp$oOR1DC>!k#PMYF#F#<q%-xr?e*&CCt~GFODfrmlAleJgGJR=QENll2px?%L%;y*;WXegr|y9B<yX|5G#qJ0C4_wD#_M^)!1wS8xeCEP(38@UjkXyhJs=VNgW=>AQ*f?d@tbuN&mb$Y$;_Ncgzq`#@uPOIZ|eRtF1%x@?)kPi^hY}>SRAg^`}+;;Na&{>5h-)WQ@}YCZdr`o{n3(hq{j*54Oe;kiVb|3ExfX}LR|l7S{uR|S!jwrG&9QcQsw|HK&|uw4M2(T1VADjKNSfg+ezZ6{(lQU(sZ+JlH*cA<~d_UJtI!P-v+9VdRb#P41wjew=K~GwpN2p27By+$m!ESkZU>pIy8g21DkaKwfkWjQ)dT6B4{EJRoXan&{h0T3zjwI0T};crDxU2>ZNRRxO4|VMX4eB+(s@Eu;BFi=*{7V1&`!gUJN&Ve3MkDz|Q91P%5yoHs7*lT!RE*r3-EFV}xRwrI@!c`^PFQU_*`rVtT_wyA<J@GfaQvr~^E5jEn+-f;&QxRRl{;-+lQh-^66l_v2~rj8L}Wr_>juI}f0-0p&{}QN&HKzqap|P&AT?qM)+o!PIws0~MRaxUmFow;7u70+@$j3xzrbazqJO-xYJ9Y(&DT$Rqb0zYN0%jCJ8qy)O=+td)g<8UqQbtW9QA<e8b=Mfz3(+Ncps!3dy7Qex6M8R@+4&mLb9+#(MPN6NAM-f`V$aiHOh$<^@%>|V}8AJr5eb|0Ew2xuf-zFtK=({OIF?oyd&ZRenixw+BCKbRwUtw@^B-pDeg9R(;yB_IdYU?ND<4xvXh;Q^no?8zie_biH(`&c5<k+A6*JO6Mj=1{#ee<CSNo=d_?`Iu^?u@Bp+X$6ain&qDC>g{*(_irPZ>XKq-{)N>fHVJ!NfiuxAwDb<}xb;ksoUaui{99|7)1R#cdA7=vSIYw`6pZ<Ux99r|MQHH^l=RYnx62DYNz0BRg?}pKd^Y8gPUH)na2^m)?W^bKcTQPmW<)g>sQR>{wU0Y5q*z8Ee+iXjLIH#5jlG0cH9oSTHsb&xxe}(3+0Pm%wWRlVGpZo~Z_FhsaMG{#l1(fXGO=naDHJ9$l_7g_{mC(z)1VsxsQyP^v>v-q&PO7OYr##PSdzP#3UrSN{xrC3^v71^Aa+?~ISSGg*QNuNAdYr^xwOcWk2Bg(-_qY4*roAy&oDq#O$cC1*ARSvlqgg?=)DgHtQ4ADj6Strqd&m3PyHj1LxSTbmjU<gCfYP<&=wp`<z^bFp|)LA?RaqrH-)3byc9Y}rlI_95)rhoZYd{uoBNkAGG(uD2|%7xZ{zEZA%OyQhe}D-8-e}}1GM9#bEyh+M3?I@|7EdD9=^+9Vt0><6?aQ!bJ%6v5!ZV0(m1)<M%N!aK1=ozV9shDt?xNJtt<(_6jK(BYtk=(-3CRDC1J!qO_pc`|M!gJVRRDj@P@8wfD%aQR*_@i;(EOaV;CYH%{EmK%bjLIsS0f;TIw*|8{wjyesN~E1fYr?X{9ZCq&BK>Eg=3!qhG-*0<mlX`QNX5;PZ?#parP5O1up`JFN0jJ2d+f?vEG2OuvO$hotlm{^=7aoZ$=lC6o!^1xD4#+X3&7njmxw0P2!lZgR%buA6JzGvx|osKiD(G5x1>N%%E0k1JDQ2#0x+X8m7Y{p3GD*D{oHY5lD_!USvcX#;i7TXux0x~BT<1WGTdb3AzfB&JF(|IQ*U$-K1(d7O@?W=%T@4S0k6?s>G-ml`as7HPJ{G7!E}NOLb)oT}WxhWAF*d>L|SJi6fpnV=#9f3HKL*i<J4wRvbc(Q_d9JggJNdF#SG+g0MHN015gG{{<%AJ>SRV1FvGr7)Ce*77^HHbQZJi2(gi5NJkAWmTH@A%C@VWxUK}$^k(b0#sI52*P*VCidEXEc))PNMav_3<)V$gBBU#Rj!qCjRw!|CS@|oy_tds$nE~16Zu9c3#jnMs)HbAk?y-YMV|!jF@6sAp=#^JVG2{;YoKuX0D5}f{05y5nO4vLOTBIsX66;`kfvCyfs@GTW|e#my5Uip#RS*NO?fA;Q*9*{YH|>Hr2}b>w2dt}<mArytO~a*BfU1}e6}jBpV^W`P5F{PoI?r(_lBzXY%TO79jmEI>0~|POUTF7_w(`jh}16+tY5YdOWgYbHUn#ILhla%?@-QW-L&vKnqxRF#<ALr*s*hQnW<6b;pp9>Po$1}T-MI<7L+ig)Vc;1(H+`2n6iP`8|PjP1UFcq`@a4b#;uzar?3u;5v9nl63Eb!Qyldt^$)c+M@^O8;%|qL+9DNc?|C3!+?P^_HaGC$fTA?u=!bvhqmbIu?vM0Bt@lh&vZyYTF`Ag1_*!fU_lcrY&5OA!lQr}?)28zM^H)tmA=SUbHJ^Fj^OOD<%^hmt=o4-#VG#DjVvR-?BVswa|FD^I$KOZdk8i%WS2Fp5IdC5XG<ks?N!=Xdbpz*DU;{yA&8Q#*ZrOmZtr^%J;#V6OB%8CN1^s!~>G0MWKFV>?p;0&OHiDnRN?$R~?;ws4Om98`sMtUGhhtdrGEdva8|EaUHuZhyU?L5xSi68{re>4}`f{w|j76qqpDmr#;Kr!;bc#XsIuYh{zY)|VKe8NLeM(8r0Ste->|)~D3}-0A_x1DG6{&_ol%L6mI%w8KFRf!}Z`3SmQcPAfr3@oZB+69EHT7<x2>kK7ddW<Lc#*fgRbOljBECi0T@L^=W|&x-<*s}ljTz0LI)psS*#o)lm0e=<j<yW%MNuv+y9y$b-lzb;L=oK3f;WxdGFd7R#8mBrB6P8>qDY8_V^U4GNQ)vXvrxOF(@m-J;449*p+X#;^N7GRfWr`oMnb=;e9W>!4Cz63s6k3nkOJDw+D3n9ED#8g(_eF>tR@(49Q4P_7q(33WLCm8tk!x~Cz?{kYr4euVQ>*FFy#VV8!IV<kM-k|d%<_h)Pnbzz}cRy0Kezn${4SWWSmu?c-((qtKY)WZ7YxQVqLazMcC441<3G#3>Yh_J;C!Cckga1sv2nAchuy8k>7eQh+V7xxEC;s1mjE~FE{{k*;Ewi?aph=`Js8tdKa+QfJs%HrJ#;G*a*W8#;w0B1Um`L09ruA2xp;7tQKmuDi%?<SfFALabRM~SW!o@F)p*FCEA@}6^I;5A@uP<&Mn&WGQX%0tsac~!k`9MkDl2=kTwR)Iy+n>k}ex~knL-iK6Jlw3rC^mzThuQ%l(<ffeyx*u?OeG2mV1vJ*_9qPCkhk{mkDG!Bv7B2F|7C(r5+mY*Skd7NTaJbx|Q3az^rR(n6`fwrG-)G?k&btg2<?Z-xpdfh2BUlNF{?U<ql<gM8>|LsT-xo-oW%N)@RY<y$cE#ygHay?G}#0qNGVXc6qPeIYhpY8?8$)twkIhb#8Oe&!%;4N51<fj~tB%&F^qzbOCX><@AeRKc5;LW5ae9vJ~_Be9>T;$}FRbAog<%cJ)eh*VK{R9&jJo@_wAIxBqBp9i#1L90F;l4NRg=bgN%AwWSVDz|&QbT>wJZSxuf)&@gyYH+99YJ7j^U-s<`08N(6jl-{Po4Fwg@`*?80}c6ze*e5N_?%x>5P?rN{2!TXf731I@<DH^>B<4`M(?qSL!8_#yO4U$ZC2xjgQ7R7y0x}9P6AMy7@pFsm8BHCVj7<4fZQXR|7w0g!8T+g!>&|8P9W){Kg!Uvg&oIP3G}pD{tH40uH0n{d^KpVLTsbGM`#apS-}}O!N8tqRQ~ZQS~Ry3z~+tQ6CGJP5rsh*J$Fwb<BMS>Q$u+CCEgX=^`pbYEuf7P+n-y6!lOlWnP9uq^72PDH5vjiNS!u7aBCG?!g;E{ds+?Y*YJow=%>oNcGg(Og1BXg(CG>4I=PYse;B$cScj!Ye-`%T8+oZi_i0ab!Jo-rc~pVIUnQ&eXC85}1<?a~VwZQR+8yhfd)h(_;C1rWO~F;5G#0LN(HTNgL3e0YWP!kIOw~fhSshcWa1P+T)zlRGZwOHp8~&u+p~RVkFSL!2JY1WT)tvzo@~HnHP00rK&*Y((qdW|mq`{LB`j*FLQyJB`c3#EmrNM+}0|GGk0e8Io@KY((l=+ZuOJ>QGq@_+~a6#Yaxq`bxVRf#^wm{oSd<Su{&}+fnPhJxowP5RG^!*zK4mdUpy8m$)3?Y9*oKgBR3hRWBqNPyDpX+2*!vB@UbI`<3p$zzb0Q4mIsL%hmw<uWXz0omsWAo__U|g+Aa0Y2v0-zV_jcDdC+T}UGTt;((Cv^_2?c7Je@4N^baw)dH80DD`kW-Cjuchg(*i*>$Eq9Q!s9;eM$;l}FZzH>|5@f9oFUBv<`_GK^b|Qe35#eTCEN@ihl;G&Qg51)eKmkoZUjG7ep3=m%+3lagWOi5(1~xSKJWkn!iaU+9X5l4fOd6bH;NO>N36Z)${eR6M>zBGVr}|H8%28<b*D+$AhL&}PH3go&t;27`K(RgICIoqY@uVKe<GkQCJ$1vh9A{H%%?Jlj=NiZYh79%#z>@gcvLSHLfp}0f0(R=q*1$5?%$O#-L{J%GUa^@QZ;F{c=94hjZ%dC%KoeWK`c#BJkap1m%Tp~-sgSf<#`(3PT;ib$DTVp!pK>g*&U^`D2@_GH-Ha^;Taq{IR&;Ky)zv1c!l5T01vx7*ikYza1j|z$q>5?vx<@R?$Ugd`zU-`!uc?Am2pW|-W~#`HAOg6DIR`jJDyc7i`+zIW$fs1hP={7kKqyw5M7=1YO>R^K$qelTP*C{~RzBS);kj?<^A|K<q87p3AISuQDWs6l*BN}c@57k20I)gg)lL+!TUbA0RQ#DkgB|wg%StU|RS}sX=s$pCuxnMh9kP|b42Cs7j-4=?E+Rle8Ww}4JooygOJ=4C(WqbZy^|ZGVV?Q}ZE_N_POo&<`=F3jMk;y3D6|WJjrCwe)}8iV>NXze>zm~IpLT%}DaKNT$ub9Q(70Hv8Z&t%U56q%40A5kBVNeWEJz}n)%5?pzN^DplUWX}<)<U8ZaQN#p+K0b3x%Qpdz6)+&2!$7vcRbl)K*E6%*CS3#lne!+noIF5i*_D6Ui)myW{&HA6qQ%U&%B`E<N3O?Ir?)(3CYgw?&@cgq1*dprX+RD8;?Zt@X)r)W>ZVEFHc+R`FzRnm3H4>FjPocYQ*z3yJ&$whay0zn(#2e9Tmd;|2G}K7~yHZ?y!LEaT6j0iFavo;P`jMKm0F^tBTm>y0OtcC59%RDeq~VSaoI)P!NLV(#=^wT1E<a5NAiTw|-x9_sZ}AIGtjWc}R7VH=$@{0sJH(5kFEcZgH3^P(la6fa5dS3}_a5mH-`0W~2)s#9vQh}gPH92q35B^FtJo|j-YJZAS=&>8Z3IYT-b+JWaRMIAL=B3?i!dc$u?h#iPae;*ChiW~aqA5<rH$^9Te)@3gYU6uQW)TdzDhu?zZR#5cIqpZvO2{iU#`udn+o#f7sItD^=QTKE)E`4THEeY{uaKL$AEC4>vd)-B&fq4SEw7f!5)NOnQ?*caxO;O7uMUHq!3N*USkQTo419ph?KBMC#U3j)6mfJcEjnE~Z`a;?>2@zpN)m!XiF26SsoaMpkOrl%pN1}B&5&>1@6L=(YtIjit^p8{LyZzQgyUt@7PZ7D<+yLo)ug<sZDRdVcI__kMCF4W`!Nfi1p#rFj2s1HAU0LX6n}eM?1ad-q@dCgBq8j34jt<;y?CYzSseJcx#B)`yxTbEY#j4i=;`i}V;okgE`}^;t;#eI&+K9JRS#_&Nw%&U;>b%Fms!%qX?IQq*U9m-!0QJ*whZ=05hLPJ_DNA4SZCs=%K!lX<xn#Pa%ULbPX40-KdewH4)@Mr_#bIAFeig=Y@U@R&3voQ0TXTJmC}(-q%FV`*Kc-63vJ`A4)Pt4stlNU#*8<cq7$Jy;m}Q#mtOx})WoLj6p7t%?+9kV2IQKM6<H6NK7BE;q^2qzeO+*BzcC*4k*{!`XRZ%60xO?o)5i&pB&=qvpnFs*3GR4V<gbpPsesy+U!<#<IrgYI!BJ^$w7+m_2rQ})2-Ju)<k9}5x<Y@dEp4qR%P%4?)BL@d%#9!7(B-G~Cmf<Mw%Xq_)Mra53NCSZ%dE3cKX8`B(84$3;d#uVvpR)et9N)-Fpi}PkJ-d!pr0#zYjI<MMr)ur(ya#0#{-g~lF0&!zi0WuM%+u#lI{;VORwe=63RB5_bPGVZy(p~?jm)5l$6)X-n+>sx;6IH$ufa1WJwD;Kw`qYi#b)MLx3GHg?~F9p$Xcph<d&vykgDOuexg$m5#9~W2gaNEHuY`n#EhlLLW4#E9*o?q(CibcoUyLfL)vGfFFF_oHFq(iokc%&=g{cfr0@Ef?XL1*xw}n`&}aVofXX+f4qK~gFz9g+8@+RP5o9|+J}t+lO|+BafvdI9Cm<NCnB0~P9j}l25(Cn+2TcXrvLXz}@<E@zXk5r6OEu@^-#$9Ay7uerQ55&9hx~qVi5rCEM(S)L?7kA!%pYsWp;K$7nQin;-8~DCq2$7uwYoDEIa33*R~#o7p)ZePO$=$(qHmD<Lo8zIF%$qOqb)?vSL9TJSrl<;^wWyV+9bGzjxDz9Kh7#A0s0-A!!-p02AGaayM>TKQI)<C*Ih7L-NRm`U76!6K==*<vH&dR78X-NtYRIS8YgxoWex7#VnKf%gby|$fI9)rz*r1#8fwGvj*KlZ>zJb&1n*l4P;KwU;Ogc#&5*;hqk3%JQBb}{V1p0RGkGq81q99%JMd<nYYXDNBQML3FHlC#HkEcTpH&H@Kl%~>mGHyXYCj$JhFduP{WOSMcY4}Cjv$jT{0K3B4jrMsAg(`R;{J#Weh#+(BgH%yVtT#$XB6-sfpG3Lgbr9?ekLG`_$ZaqL(;g@LRKJNkeKvX4^}!YPOpf%1@SZYoxX~!9!0GlLEWu0bw>?gRg)Wd=sX*TL(2xof9=$4^2Xmtyc)M0!~a6J%632V193}lbHwQabXk`|41pWw`~dRGW^O0IsvslJ>0F)1#1zvBj}@hXX4XUszi((&Mj)f}r~_~AePU{!d2FHk(=9+<Yn3x}@Kx1~h;ya5wUzQ9g9t&j>U^{Sl~X1)HoJio2EA(Nn#q?X!v+HT+Pju-Lw+wzH2+t$|E*vJKF~^y7(SQf(%foejRTxOX?(rDnugAZmU&^#WURM}c%=U%(Rx9$jZmb1uP%~%8ZFPO(+OMjp&I|GjqYFmZ3f%=#P$K{Ow@Hree8<im{(|@rAhPJ(Z1C=Vn=a4`r<Cy_W;!~r!vZX_`AJGW&4QuOe2xz`H9!`{iZ*6WLrP#O&Elxb7^8r8vKe#6u*!#7qSK>>p7-%^o4TbkH`KRDme0gBi-*GlU65IAs6>8i){@@`Jk`!>4i9w?pXeroU!(QmecNLHCMBezJt#YL+f&tb*@hdlN|f2krj&xeHQCH*KXs@KRW7*_C&y-03IfP+K}TU6A^4!T+~zDH8tazm@dE&3pe5kAvg+FQWD#6bi{!jjuW1ibvOoU%lW)}Ux-GDFfK#1>@AzzrU8SEz0AHD2by#kV&QH0(aWM0?u-!q=nncweb+XM$!>1}#4=1tMk-r8CZ}giz4wgZM^ztG+<Af<q#g=!Y~7rIX}PBa7aY~jUjWOHk*DdLw@864<e3OBa+tSMWCtDrGp=VHX8pgI*%^M2K8bJYPA|9O=~qYhM-bEM^;ESg9I^_F6gI;h6Wb#~$%CH$_O$4?UxI}`@>DFTCkB00;a+T8Eg;XOpu`|rS1peD^=e(Uo8GPs;nRQc8KRy+m$@nQ(JhaqME(Bd+!8!b`TEdxwq(sri6qs@Of@g#G?Uw9vLX#co0aIH0GUyvYE`o1zb3^uQ1-@C7oL<WmZbk^kS51vJBV^aYL6i=PN5^jv?;Q5v>S*Na0Db?R*Jqg+nZMZWt^*_FvgS$BH?aqF|e0pTEpbMm52lkemE9LJ~lHl_(?iO=lrJubgDTDA|>Q^Q>P?r*&9OA2BKR{r+RGdDOZhAHs><Gj;GJ2>AWvUxTE3z9T4}HCFwA{_E;&3=lOY*<$Jp)rm|kHhR~zkf99a#3cS&Ft4;MX@~or6z3<tsQNH34(npWJc*g)V+e=C$&4YfVH4&htetjV<Ib$|*&Qg^VWqr2IJRGa<AhK8!w{Tb=;Vg)Qhy{{%oAs`0lV&5Wo*_N&KrA8r06aMDr}s*DSW5}$cX@9iZ@eNrysgGZ3oiUtWgnjPVA3uU;^({+f{(D>6wGNC5b6rzi$H<uk&uXFUHX*$AdK~E)M#4|w7n9ijf2syv=WmDiw2xp)Ljq*PSoJS*NjB^N8mzGrw~H&do#jM`=ce+5KZOR^C*FSlI7J<e`5aKl)78UCDYZoCeqoULRLc(0$f*HtVYlV^{6IebYh#m#0z3d{xm!Luc)aO1rRJ4MwWPmDLbOt9(H*K;Y(0y8!#byeWYDzN*8y0z~?w4B(Q3^0M*oK=RgEnH=ABBPQ09vi*{WVRglY*R>HY|z=t-IG87flzVzcEw1FeI`{GpxbUO?LjXJTd3)f<|q4@3(S0h<K9Lv(-w#&}tA)5Vjw%Rxgih1k25``JVk)6BuQ(4wO1_Gtss-mt}1EC+aFg2KIYf^UgS`PM`G79A=f-;mML=gl{6I=*@$?&oZ)kGfIdX!a{ufi>m;lF77!TrF5&8UYqHjG+VhRK4vsP4q4=9eio3NyQS{#~VI2UHuRQg_-5HsdLkeA{o?diY@5M2WX@>g<v}kD5!M{^yBzs9IHqhry+k7YtYp-1!F0zG+f+mGCPTs1xjcS#@1Uj4FiJfas`WG>mssRpD!o+P>!7D3{<*JFT;g_g+%o&*EJ03~g^1Fdx?$eaS0F2+*ky4O5Zefsu?Ycw-34VM+p+8gcowbO2jgDc5q<?WGQ5FKA!UytvVI>sx)EGtU0yf~8bI(!O63dlboFbR6{ETiHkls#`Tf!I8IF)&xKjQ(o8^C`HOF_)R$x-S6qRRZm?Ruq4tWT_|Fzwvit{_WNc!cY%aYh4t0#m6&jTXJW^7K!(&+u6~kPBf!Qm{WlINjyLFd%O-|msAGxPZB?PhAj(<Bk;XYFGb_5zJ}YT$Uq(VF6GCtpE_bs?;-)*di#mej0|JfB%X7r;9%X(dG~0<Wi{+nD|Erel>IX#Btp|CdC##zBAC~z^c}O>X22yUITz=F2G-&+14jf*g?Wd6KpNtzP#hFjKZlHAzg>YQ}YPUekba8#&Tt0pE+k5<DJNwOn<0VLgm6OV--(8JZymW;ZGfv6FJJwbyJMq4_4pWoz9Yq~zqJj`?O%b1q%}cCwP&p*mB>6kiMM4~7)5NV+LPZw_b$zWWbfVbem8F>p6ShSDDLf@deux<OYI~zW(ANz~(`@NQ#KMmweZubqyTP3oFgds5j10S)`jK>XAh%jx-Qr|c?sN$v@8aqqgtXmQCBFr%(E!%LuGrI~siQY8=pL?#at_K6rUPHX>QI|VJ}M;Fw?+FJf8fS->=L8Fq=wN-K#ID0RhauGu*9p4^fnr7aAMaMb_}E>X-!p(lUl6t4U_>bAeAR?G=8V1|I>!5)@tG#?hn9D(sj|5uP+?J51!L$fUGWomHcDD2*7Pkoe)uZPLIpW^d4k76MQu3*?Bg+(?Qn(qxTHT>6iR$MpOa8=%Q_P2AUtQ5)kfNN9JRihV=bUg`v~;1tP*d80@qJK6lg%Tk*x_Dg|y9mqj^t0my$9gW&366;bP1buFV<=+X(QQ+Q7Rz$_f&um(K$sleBcLV@Q!ly7<MP68eN;pxZeTE6y-RL(TYAldo+Sv%igCzkuMiSr>^m8ebSNOjC-WV(ymvCGn?iAeA-A;+(~``ab~FL_)wJ`FwKm?D}$syMv7zA&0P#|N!S;;{-W68CBC68jx(wLihcO>fzWT8>cJFC&Ek4Jc#6eHGMCN|^Q2*L%A`%We+5Z-Bbp`QU+hPGDnrPhXRRd+ryCOAOKgFa`Gaj)5s?r{t1Jx(G3YNxR|9H!HS!I5Ayv&J5Vt%NDqET?E}w=+B3L&s5m|XYI(0gf%oK>(*p~vVmEFcfvO^)IZ3`9d>5D;){D<$hqQ_cRoarS|OeI7s60N#c($Jjb3%a!@)k*xhx4~&KfI(ul)Eb&}8{vu>us<2FM@P=k@p?%;)V5Vun=5VWWLQPY~m`)kNErAFZCbOx>Y(G$won=lGphoj_*?%Dj4kEBneFJ~Cwhd!|DW(H5Ex1wI{ekR-%i`-lq_ed$o$gZI-CWRKcTX9>_B%$|hEMX|$Zlo2CIdJU-QZ1Mj(D1Qbo(Ukz8uDOubtOQnD(a>s2(4D&`!0ij-Wrf=Y_F$2}$=UW)Hd52TLLLg`WU<k9-l62k@{!2Jsme`nVX)2LcN5Z`+mZ6lyln^cLu)DFJd$h*(YD>SzjcxV85(;S@?^agNKAr_H-9>s0TF8<;ilBgS%)7X(&4GoFDMeB;QF^#tirZ|3_?`P3$uA>3^b(?Au9_|@@46<)Tb{Z2f`Nf^?Q4cA#d~Xib%UFk4(Y<`97^JHww9mWKrz4_7E?o`{;8tYlhtP?pR&tE$(-HsiJj4ssE}9-2X{>%^6YTvFdQnY)rtB-mEp;^x4h+N3!zi%K7uoa+tN<oL-OMW1~`DftpN7)GkDCA*(UNN>_%6f+<PpG_Pt5BZ0(#rkVlXwJaoxdTC-F@a-k5FB0X1S~Fn&1GeC2W%#Ia?>HA+to`UqzlBbu{Z8qrnXIt&yE;7l{WBKj7{=|H)x~BdI=i9$-W6@&c)1L77i0R38uNi?=%>{vk%oN;jr8D#_wqckjUkT%?5!K=w_7FvW%9J1R_JNOKn`xsQrlu^biqnr7-%}Ez)p~dB6x!Qd!;xi)XJ}ZCRAW@6fGq1(QGX>@lKEa9tYwtbx;dT)n4Q>78VC0DNjVwptw2Q5er#p!(XWh+2pZ6=?}ZSM5Pmu4FaaEmc6^G!S6H3kwVkMA%av(e)fO5r1T8k{L7@8)!+zxisc_J5Z{T%>jYUq=jd1NEl_hr2tY1bmDeth?73m!-A*9ra7foZ-Z?cn_>k3nLZTcTLzEIyz=TV5il7g^{pNo)^>HNwta(kx1h2WYPY7^eB+pW0dH&R8(Xl0muabc~yACMBUPHs_Dz!?L>z`gvUI>7s)Cw!NsaLlL0m4ysF$$xpe&Tg}5&qeW>MXvS+=$5H<*K%HqSOP#ahfF@CwWy+GE$zVFc))#Cehl4{#_`sbp<UJw9uo_6&HgBZ`2Z>lSpB+sfcyF{G;$0aPFCChpT1)<jr|3tRZVjH4q*qM}1}8b?QX6$aM~pHO|M0fo94$0SAE>V0z`(FfLGSch<rw^HZwWVlnib(XbN>>(pygk3&+KBV}bjl$@5yqpitYA@GsNzEPOGlE?mOxhv3$6;WO=IjwWyGFM>vXR`~Y@SFn@g~l;%&(-Pf%WQe3ZS}Z5UB<(Ep@`zPMxZWXKnw{(xa&G72(mpw3=Hr=(!9-b9WMoA36o1mM!r+a#7P#ytXO-svqTbwH5DXjj$-9-l-FPdSyhg+g0Lo`q@s=u+3;}%oCR4vOqU+d&`Lg{+~Fu-#;@lHg(4JArhmC<%q^R94v2c;hgAw8C!jlI4k`9VI4FMhQ7sc;i#8!;3}RYQJ&2RlP!W0#{oXFsW`SuqEV@gBN{+KUaSm9q1#hW5Jd$};4~(l%fvfy>(DFV`*kA~1f#Zj*f<KDwl?8~+h;I3-zcC~^`Z;J8-<Z3A{+PvrcW1RxVa~{=Qd2(ZLxX|>DPIg|A)8AL6boqwV++_m>G@M-YH81g`Gk$pulk4IN{?!ll4i9tC=a8F=T=Ed8&w1LWxsq6az44?gM6Yq3jc4U0gM6F-zl0H!*TlJTEm}OEL`A1_<3>vVm|J~5kVCX>mQ_*`CG4eVgW?$?^kDx`J&fX+G`{Ey5`J2yP}8paeIIWD*at$DV#3TQNl!4*yDlIKr-vDaCKNtS(00_92xG6d?T7T;jQu*NcW5J&UlA#3N-r+&Cr1<YZO3Y5Zv5n1uR=DVV4=J22aUl3%%E)L&GsyD8`y{ftY;#-Zi|KBL=Rg@Dn1<pzY9ps(L_|2;GrD<2xrm7{Ns()sZ`**6}O^#rOD$@-k;Uiz0<NU^v*Ug&|asVK_Fd@>#*fDnE-`V8Fk!mlT!a3aU}tnC0A&bp_S_XOS6j)qwZq6`+1~YY2fXiD|u`9a9%eh$;)y#%Fxvd|`~n7k3~rs71(8(PySHobzJ~`5ez*Y`<c$f8Y711!qFZ6Dz3+i=*#3|6Rw>*1U`%WnfXpL4{w^ZM+*c>`8gRzYZs!YFufwrbKA9=CT$lq2FF2VEie<@c`BeNVR?Rt5Oq7Z;P0Ik8qndp8qPD6T2~ft=#Qgz^iI!Q99aN-tkStN7wT={0hIE%_=cm_caNFW{XUHaYRO(lp7d{8<Jk{{$&W`kb-~pOAK-FuQWrO$Y#NUpQYYqF_7fx+&>tmJRoPmB*IR)+c~?Aq;A|x;~^gY)2y9JaJ^pF=zdV`6)|%LP&T35>o<O2g0IyRd<=aIU7YfCEVG~Z?sxABYw#v@pby%8@MJMBdPeG-AU)MouxZ1%s?D_WGy)|iK<1kh)SyIXo(Y7KCFqK0w*Ly>g3Fa()HwbX9uc8lBm){?k;5oHT9IM}lEA+%3-<Z}7Dx^UBXN0Sah(}2hlw)onU|ra3M^V|5l`OYi&k=xQd4c4PJ9Z_rxa&vom&TmJzjCEQt33Zv2F&jd_6i5N>bT|xM2=tjMzdtuaY^J1%&)RLd{uLenCG?))Yy`ZjPE+9M>qwiIEsx{mdw6HiKXgL6jo-e`l<7_RHgK?R#=V<gA@c@5k9PVS>qU2`>`uh~l`Y#A2Bsk^X|_`9PA#pT$~<>;mnmI5;Dcb{_N+;vj4{)2wegpk~|&d65+SPP-58TBOA$Vo4Cb$GXg6ADqT$tPC!KKjqEg1|_NA!Y#}@o5$e1O9pU3G>4doce#fwj@jA%4v*cX9Kiv4Xm<S9Y%7Up>!2NcdEHa2|L9n5B+#?3zBV$tP~<$o?BVg0GlgE{VWRn00pZ*;&U$2KYSL!FcH9I~6o^och8-Gc-Z4i5TtGJ>6{2%QDkSq5BM6BI0#9Xv2!;(#la2gMWV8lpRL0o4B|rhUQta(w-QX2A)Fik6yxSm(cRgT8pmV?=t}Q3lLYlioQ2I`P7*J9blevZuFh6iCNUj8|na=!;#yVBoZ95NsAH3gibVIpt2BCPQQ!2F32_F?XJVfXbh^k`wDlCg-Z!la%birzNjBoCD1?X1$Xkn>0Jatroz%*s;Jj2vA>%z+m%&wF$Pid;N;{b^)(^yTUj+;#j#)T00`Ix7T8=6fi>LXCJ#A;7@gj&xYQe_bEoV3M>ql0`vY$rcU>jz)2D73tqQE5!fTq|hwMPeXEr8>;_c!kc{G+~#X|IILI89GZON4bwy0%w+sg0MyVLy79qDKl;`Xc8pXXkX@Gxrj6!|0ocVmEj_$AYX`se@n(ByU7C1UqVG>k_G{qZVwT3s_1Mq6U~wG5TQZ~k5DVME729AY{f;}$O9M>lbbMJkI1X2V<S?3CdQvWTT2Zez-Z7U<;~}Y^<2@4_hoMIoN;2TVhZb?*>+k8QHqZ)D!%~L48?|%VL7TXBQk^^QW3InJ~>p$rau(N5t9w4HcJArTUEJYTD0sXwMU-S&0?XW^M=ZiWumJSAG9m@GsFgj^Hq=(4xnYY7*UVxcja216I!wj{qa34Vrn?rzf6puuMnU2Z@T!tM3CaMzJ}e5`dVo64YD93k#E5u`}Q_PUN``oi(sJw;-R??_3)?%3P*(ZGl;#cG@J^U_5#k_5y8f?rT&_zG>wr8wKy}>wZL%7(z-nWR1Ob<D31zdc?nSq9M<?js3mbK@|NJv?y3OkzzGL!1Gn*AIw7;T8q-|$)@*y59vZHt781~|qV>ZvY)<u3n~>TyY7@du#m!wT4)pQ(ETeTcHNEm6vT@2Q8g~QS^($a#fvj>vPVe9B1+0xo*+92sD=rqHD*Us9wzBncrz+%OF%j*Qfq$4;Klg1AG`w$X_29lVetd9!o%r+~2`>amG8tXYJ2FuLkqLJsF^9oxB5%~R^JJrV?#~Hh*^hsi4$2e{>@eas?Pp4L<?iWa)`5SC!sd%=4=4VYPB=bz?;qjB0`M;!V+1odM}U5*w$B|4YaVCA`M@HxOElu3N5v2+SLwz8p5>R5OHE>SgIv*d3I;DEE76>;%vf_&RM8ses>=}{3VJD3LqJ4h2!YeL#4I}_TZY4nHagoj=Uc-?8`n)~2uCH(R*;VjVd~g7WKq*46V$s>LxzD2<w^HHhh2O*^Sl-FACQ-rKc`!i_Cg2k5k7JPr!<=xr2$cR?yZ^#h>blNe6^=&pIPGa<P2WaLJuSaB`8;lD`4Cu$(Ed9T@7KbKX7LbdaHDb@|ghclFuLd&yZ{07<1(BA%LvU%yC3p>AL&LpgcmN20Sti=`w)FQ()Z4rn)U#l#fCUzcW=nrp@aP!R;7|SY>RQJGL@uXnL4K71NH9)$^NH|G(QMqr@Na<H+4{Cp{%PdBhV<9ov1*M!W!A_&azP<Ia6h5-JPk;&?{NbkYK(6cdoLi3}0u@1P)rtBcD{E@S@eTC=$SRiN6`a?<tI&riM$a#^gt?$YF>l0|zcH;9yc=1X&meoANcwF<FyJ8?9C?Fg+DILk<C5y<*INiW&VdW&M}v6PO+e3E{2SgzMcIs~W%e`X4>1KxT1r$z$bvvWnDq^ES_XpD7BS!Cw^J2eH6@O|pL?>?Ql(zFcfybZxBuAe(OZA|gh_(#3%^I@Uj2f`E~hczS+)5w&9{hb@CS?L$T6|yb_4#mG`rbAm|^~s>nhz|vr{(IO%ejNryMdfN2^RC8IO3W^z$s71@+dkE6xj?vSg0l%%)u|80#NQNU2Scf$@ly1i=R;9UXG=@`C}PN2ylk@q?lU}$7^9ah&fsATx6!<!tzo_@MtI<+<E|ELb0gN+3H*1Z`wR-W$TFIg|A=H=yjA}(!a-hDrnEBM@vS?^e0Fsnsl<Xl<dqY*-DBl%d>SpC0fhLP-Sk#)KN>}MCVzyflUNu(cfIgn1PTZ(U$zDP7wEl`XY7z32qNg1wEkT^zX$DjW}?x2x4m+}N<nnLr7}bY_v6e-Lr9A$i2jOD)*R&^cHhFQEudenxSujpw@0-ah#zJ6n*%@(Eg`!-n*ar|U2F0nbTUOJ$)1zoM?$Voj|djUwdSNaDNssQdyR&*Y*R7CP!9<R^nc*@;s{vhw=#C$Zhio4(02;mD9J(1?l?5XkRk#p;{xeXZ9u#B)^-_Za*TxtKq%N`z$i80^T$dK(GuK}XlT~xydcW)*LN8gWePIEPQIs&;bNb3&<GOWHHU-HK=48d{y<ixf=X%S`JI0R=eFu4xqUs(XjXzf?u^Rd0!*d1ato|jiM2PA<6+O1+*f40+UHOL3bo&_O8p+UbhN{b+c5r!Oq)-*82)rpsHSHe)eDZt*BX*`gPm6k^ATfQg=itZU)G^p?kv^U^>eZTB;Ogqi~rvM-LN_OGa*lWzJFOA_o(PS>@AqvJXsA+x&N2O(C7D&EX)sE499+laPQ4~ENwvLy??UEAcS*+&>|3CF(X_A_9Ln;NVLpOXwR-?oU2)fN`YarS8oKc)wT_-{<m&;dJ264HiaFWI`z@Q<w(68?wUYa=oszPP!gWk`WmT2DrbxK@~Y|dr7%ruKCb6OyZ~BPSmu~o#K4GNq3u+W_Mw!HT5<2PP~zFcZAtP@P7Hxriohlg_jVZ@>#VGLkdB?_*u9GpftUv_O9=hLl7c2f@~X~R$R#N_q*>l|=v}T;6?_*DiK)IPzOIkO*~@Wysr&^352=wm<bcLt0|JFKiU4zZA`}zH^@xL{%+i3VQG@`2bD>dD5-i5o_bXb3a!8kCU2&Br1^h+T`z^G$rrHN%RM$`|>-(T-M0J!X>DLSNJ+$#Y(9m0hk&9gTsFBe6Q@u3V?&uRiiK%h8sIOmK0QbIbFkeD5ZT&WsSa+w0*wNFNEbwIsC#6;Oq->$OxD!ndS<2owIzI~HWpM0W()NX^kp)AvA_EqdnCw+o*LXL6Hr>%bN-x0ox)A8q=fXI>ZrIBl6DYX{qtfcW+Xg?Kr67Pw#>jV!V467vr0v?GFyd$rOK4ibiCc!6)6;w5($WHA2f(0hlt%(?KElcug?L;yeZ%??JlghFkgptEZ)Zbdgq#ge*V#HO7ZkYj<=eK##Fo8gl(Jz3_|x^XM98B(pzICkvuwIhOrnhW;vL=t%)&+5I4JV}hi>GT9y7N)d>rrV5$HlN8ddCrj3TYY^S&hCQV<ac-ER>HNn)B4a>@zb5gn8cYbgXvmb^J4S!|~d&mvFRhg3^n3JialU8>(d^5gaG7|1ZiXq1mex?R7}Q1E#>4$uRlIkL=nbRBhiyH_?DIVcWoJt$d8UXlgjwlKrRJmTppSD8lAGLkcwd9^JvCQ3rWTkZPkk%JA;s|=A9;U}A;XWb%#YUL25@soA#?5N#YqisWM4;Cf}8;n1MVbS_DTWlj&Rk$&r(gf8`%j~U3Ho}2V7xZ$o7YYbE6!=>LbfrQ<mt2rC0eNJc*Y4M6;At)+oq)A$%%9PMrmum#K;Qh{s2#$nezL#>pbVk01NKU7D__7mE>r@VugPc$lGUb-u?zi-G}-2Y-~uTu{Liwdv&Tx=8E}@-9E!wdJXI{8ZL6M;*8Y>_7(_&&jc0S;tK|XmHMH3+c-}0iWs_`-D~_XU4*0IYe7EjR1iMyKE_w<5>3*vemRYM65jCGF;F>2#1P2TraVPJ&vy!xyLA8RaA=f}*UdAKf^+H?4r>wft>wFD>lV6LUAqZ+h5sU%=mi}R8YcHlOPRVJ`SlNqGQ)~6-*Q`$1M!*%4H+?7Ia?Ws0!dW&_(#uy7&^Hk{-|S&(%^+F9JO`H&5UkJEX9!xec1g+-$aADj{R|tujhl0-#l9kN4;*0i&khV)@Ckvox6#1`=@6*T-V1L>O;I4CA_#{iHl7+FLg;DCHXHBXzJn@=z|#22-ayo;Gv}VML1k2K_8Tm>A#o8X+hF%3S%PnsO1DL>2it!CilH*tD8g1B0_-wrX*o`refnaN%#L#g8WkgYD;&Fe2HPYgK8*@gr2=}ZXdgcSO^Vvw>EB7i4Y)#(1;IQa84c8L1AEqj82nf)@ii<74SwG_Gw?GMMIW!zB1<cKX9Tz8mg!4^s;UaAq6Fpv;sM(Mt>dKDaa?^~<L5&4Gx@4LZ=i?M@y0oZ@79D|RhDa-Oybu5Rllx>7uv=p&?@(wq_x57Ceq-BA7A&}e!S}Ttz2n+lcZ&?$8R+!viXp%LzG*sE?@NboU@ZRFSC5HwvTD@cs{Nl9~0&g#|%HJ2f7;%W+5UqH;YVg={ANF%au4(HK^lg;vYFzg)j_4sAybtSb*rT06|d-fbZ|L{)a^^=w6|F#=pZ$5pe)!iM2TZoN)l@)qu=z7#%Te<xlvUj8?YOY!_E=s@DCY;-qR5*YD^ntS-5t7j-yI+&-~1Nz>%<NSe_d-RU|^w1k9&r7yjQ+go^BGqgNXmhk;*)Oyd)S`o>j68-3?jGV!k<!uwvwLnX^TO{r@AAnoktb<ZnVvKQ838%>Rq2=LEQCdtV1el@}-2$u3U>3I?K}PF(unJSPiLj}z6l<Me1t}sFHJ~M8R*Ze`r62+lF##opK>&dWF#uL%C^ilf5?5kF)d8#-D-<x%`5p-<Ntp;0AQmhR5f9DS$L(-T?D(6*Q@3E7fSb;A%VZ>Y;dZB)Xecg4<<XEFQlDrljdqudziXkBmy`e2H7~nn(?ATuSfDy6>WbtwX{_;Ul-88e+7Ju<QO4_%RaQ#fT_P1l6Jp8&c9jK<<&LtZ^P1XAjorvnq20`F{2bL3OOeH0iRS`7$sJj^dYI}27)-sv1>KcOhN+mUibQ*){Mr&><goFxk_0W42m5%iD_P!Rc@~~B)bSssA$^~_Fk{PUXxz(XR5?e8#gj#}hdDMx7w*MCVC8AP;Z03{d)y!0({O+LgbWw!R~@apPxi0cDlJ;CuT{R5>WtRp=M1%|&uBIAlJk?1e69voTDp+cjR1fw$WZ+O$Z}wXA>;BG1gb!s=D+Y{ddc?-#BfD1SsH_cNFm4R67u_HRvD)%sdv+9rE`4hR=00H&9po<6`X~Vs^MY0nnG1&JR_`Vz#th6!!{d^3x>^U`*MyLpTp-n^$Vo!pcDFAuzs{$#4qcG30g!!tZ~}UfHG6cNnza-EUR`whK!aKoJy31vbZgq!8p9o-8uj7^c_9B!&MKD_9UcN6qy;?pX5%wqctkbA90e&<Up|!6uvGAJsv3HTn<BqTMskkqeqA4e<?j4&vbd<G?wj-xPcn{j}bce*siBL(RsXfLFf?zMHFV;UU^7TUJsCNmRhiS_2E;Fjwp)W>{Vd{^oMB>h?&&eYR#`WPKn0#<(FrTIl5!&uR^O;W3Fh`m`CE~?)9l(vPd(&+FDyJv%T=7)oX00EUbGcE7A(l)`h5`JoNMn6>yxBPB836vhqzt7yA33{RA5Ly=(S(9{$$%ggGx){b@<Ics{-68?jD;g#$UYY^-eOwD5Gs)^){Ts)s}KhHTiyC@8$He>f|Pq_wSMVjp?m*0=TH60gyCW`vjGtSM>Zwa3Q2{^s%dz=>nqdFC7kwZnukZv)ezp3Ur>zn-$f4#14`Y#OdUY!Vv5XkbDa?ldr%{@K9uWm#X-JvSTfZ2V?}$V31FH%X!8*EA=WKREq*`7l(RvB9ku>P(S}bVNG!*^f_6uU&MHw!*o91hIO(;FDO;su|4Ky7dX=#SobGWmaxdxvRXY*0HO2-~CUQOX>s^tvEFe!l7;t!-Ouii)7{O^c9Kbz1Xf<mQ^UDoMiRu<#|V&PX%cNrPfPgb_6BDy^`c4>=}&+%^l5_Qqz>zX0!2doL7izN4KnhYtFayse7DovgrCs-7iZmNhP)Flu}Y_y<gFC>r@Sxsxxo7&wl7M?}8Zx+dkKU_<J^eAPWLnw*B+sLQ0SAJ|bdnuhFYD>y(zMSm|K$-~$MFZb%e3HKr$)cmlJ?BoV1+a|9F>00oOgfuaHv#;f_*8UkIlO8U`ONT=7u!klf>s8<dSlZ%IEVIk>MbSfqdEaBl%RDBubjzS>BCf9UHXaeex=I7HK(MU%U@(H}vb!0V$ham%cG8F`d%>00`F(+j*h~q1#jSZHTRy)B|jY02LFc8a)G|=eK!z^9tf%x*8#^V>EG|_)d;r{f;U8>95U=BwD#E<}?r+n(%@~sC-d0Vo&^-R0Y=x!^GFOn0|dBK4*75el@@jIe3lYGApZPA?yYg=CT;-Mux*k%YyyeO3;fd6I$wCDPCPU#XgPN=SD{mIQpw^0D&j&xMOVKjiM$t|Vd6zeux(%M=l#3kp0_0vjBd3onTSk_9R4>HOsN7KZTI>#Tu-VpMool~ON;|NEL=NQi=RMomAiuTHPy;B{&svxw#X=J{eV`tv;cZj*4P2W}NFb#W?a%GAy9J!#I0D2jy;XM$?h29NKBW*x`#Wp!>{eK&tn|Z97N>P$9tSuOZMT|^scpOts9BknP<GL;?6+ZVopMXdp8;=T|&}p226>3Ebw)Zd%IE8FBGs7J{&g?(SvQF!CCJsa9RG$l0H!W|5O@?%<J7QUpTtxSB>Z>Z94hgv-A}WIin&N<grW$ad;(^-^6zWngsC&_s4(DDc34pV~bS_5}orkQX_}M7}06~xdlRy9<AQTCt(O@hR31xAjiGC!plD6<GL4qlBb68rYG(D<W-RTi0lb;}45V0S_ikaf_f_V)lZve!h6sOt=DK0Ju%AF>uz)v|KfUV|g5fCGDt0acS5eGO4#VSpp_6V(reaB6N&zF5x_tf}qd`|G_;hAaVs^O{u4bFC{er7t|2B8Ht4f;jAo}G_HbbYGMQ@eo}woZ+SEOe_P&WUZxXC?}gWT1_0QhSzKuB0pUfpQ_1m-)q`#Sm?&(30JOv!T?~#UzNfq-v!M#qs3EjkUT-<lHXrS=kCxzb`o7_1n2~9q=8;S`aWZ=(z@!$;<$398y*x)fWGa4!`Pbgig-dRqsjDY5nv@7IE_bQUJObt4ZLE2%$(dqn`zAFjb3yoeXhD1M2!;>j4#2$h24h&p$GhnN#>Sk;<N=%L}i(A~B0snlEwWAHG9O?>0`RaC>4moAy-km57Iac;FzNHr6f*xA!1UbN(PfI5JfSKYAznk8kX14H4(Bg!tQ&j<(LM!1{TvkH7GW0c?z-rflnL?O2kdAr^ooBRg8es-)1d?RPvd`ci^u&ea8n(q`1i*|HAJtOr9nd5(qwR>Hz*wq<RbRof)m)(vncJq7jJ5yJ6$k)5LAKrS&_597wwdJske=>bg`BbcV6;VJ&unr~rv{&I^4p9B;yqt)i~4nbg9FSr;;ah4yk{F5h-YN30L7P-QvD#!WM9(J7==(PNXyeQg)O@+A-6PpE57-a1{l3Xr4jYC79x~C1SK8BFG2f(ldi9qj{fDIMX-u+fH7D~4F>+ek9E%DGtM1l9L@aKp>xkT+`8s|9bLC<sfzc$R;z<SHL;;{!qx%P+r*<ykxm&$A|jB}WG4A*F0g0GfCMkxK8u334&9yCCY0te@4)B@<BUl1I6LCwi^J(IcstBKT`L<U_?2q0Q1w3}+U9cCN+{6de<ey$5xA#B6>=REU}R&VBS9?S}f7EpB!sR?5If}z(i#H+URpebTUxiCB?Lq%2T$`bzD<EHngrnA`NUsUk+To%^J4#r4Ee<^?~A*_8k)c971A~0j0;Og6b1W8Rny<1JcqqwOz@Bd6Ro9v1U<1BY=_s1@#eOy&yqq@DgA!Ua|1u*_k9AzL^*U3KQam-iL55fua4QgI7n*1N4!Hgcakl3SZ#YC9K#&)oaT;@tqsa7b!dzoV9M?yX*!Mg1RGtw6UUks^QW_>l~C!-jvAl}y<q`t753c<J-y)~~Y7If~&FCtHB`AsDjoe@Vr$u1MrsYq@YS^EhG83f_bk_Hxe`}_#AlZAN;QDIocIT7cD|8sezWNaJJWOBFk{j)o*ppd1&gaw^>eAR_NTv5c#@a_FIDP=*B%P3xpOyA7P%$<C=iIOAjVMLx{2LQTvv3Z^KK^`)vCq=238^m0J{R&B5FOHCIj2ke%N5;oI!%dS-<ZnZzh?UV=h05d#e}gB<<}9@QKAX40_&NF-&gqE}At$+-IlZD_Ez?iJ7XaL#DZLq2>wK~%c1-N74Sn6_iID9kX9f!+rValPwDE&85!fW@b$Zo|M=Ww#qyebK_OjdZotK$tR7f5ZWsrM^qynZ`Efkz7F_rSfzM{oEykB0um;e=eg-<7y%BPSdMXgT9q`OL#G*05ju>hjtFV6!;h`DimCFk!W4=uT6wBkI5KI<wRo8lDBLM3uQqz=3la9b?I=g^WwXMF>V0aTfg&+9Lnw%Vn_dh51Jz?EvX7m8srzd5?11&nCHP*ToR+aAbLcq;@N5u0Z?*lR=L5cxzElJBY+C^O?s6QU|gKl2Jdo`+CoBZeb|WP{bmu~@DoHi9#O&8ylBX6jU^X!XI}(jqVBfSg|hhxl~9cj1|dt|}PYAwnts2qPyfc_mVNPimk+r_%?TYB4Dcd5XWU(hJ~FRio+r6D#e>Eu%$kfHFak#Z0CKOJVHR^-^XdFs)r&h<eXijRr4NJ$6OT)Vfe^@ck#G!^Y`boZAoxKp>B>B-i^9xrZ`~HMlc@1SENa#9_TzjCR622!(2M3RC+uUtH{n63dnZj)%(N_A%e#oD+6oHE55A%~FnT;5t%J-b#%9US()>C;Ow|M;~)S5p)U|d$Acd+RNiTK1%q^GRayyC3;m@jdkf%`(%$QA~aWAhk`s&1q+_PKn^+x6_5I`1C+<!AXg#r2h;Tpy4-KVL6=G<Lcl%P1-k4zRjFUb<FjAqE41%3SdGj1A?sy(JxR9rp|2K*E@y}<oYL7c8QzZc_K+S2vqTB`hn~{^(8H3z1gvnzk-SiFH>@(@``6)zyIVpMCp|z{rj_XZR9tDE^v0y%I8=xYqr{Uaj6#=%>2dOt8$t7J1^UxF(A|2SJBd}Fuw+q#M7d~(^TftGh(GT=in%jsb!K(MSD}%KsBPE+sdlqK7TmI~=Ku#8<Tk4U(~{pHA7FuAKJw^_c_u(a9qfaCHW}mC?BT1*d@eC8wi$9@5Zk07HsK^Cnn;GlvP4RsUqMTC86Rfg&(stNL4M*b_(!V<q4L@bm^49q_4#bG1v=5S`Zo$u!2+<3uNbJIFj*!BUI75CXawoQW}Mq|!O&pR#+IgpL0i`TOZ?1?e##Lc@T??G(urQ5TcyR)FVE@H|JG*EqruNj9spkg@xIt=MUJ8Jky*TS+a;wSOU21T0j(C;1yz=gUNdBH)#M2&hB#;%VCDD5XlY3AhLT618=opB-KpKrr$ZvwZjMSe1yeS<fCwC?X?qRygWOuW4>kAE5h>FHB*J9@S~vbOt>UGM$~8PL4rzz2z`tMMX26)A^ikN;TPwYmGyR!7eWr2(&|0E=XgGg{)ml8zTCSeQUc`M8iPmbriq=9W`k&KVGI9Xtw<k-rw^b_XC%3C_xsbN#Z_%|bENm4C0Oj2on=ToB^Fh!&`_IjX5YZtKN0~xb3)D7{Lf#L!?5gqofGyW8w7dZPA3zF@)Be%16s{T`KvbF~eGO&|XNaXlG4fJ9?9Hr)hY%{)>9pJJ1$D*sHi!C8(EZH}8>df0)9v?~XG;H9RHs@i=pfHpL=`re;M~BuQI!8&MhQ@swup{l!Ij1?e785Bx<%N`O#hpg`dY9f#q^LA%d*qNE|(6F*bt(ybX04*>WVfBE0e!&rut&%OF$nM_bsMgBavuPPrT$mh}T(YCud%V%+SN&oK49>8g|aP!YJ;AA>Z`*e70%;7;}N9#$5n0Y;k~DG&ovOz&lS7aJGH=f%w3j+-no0BLp>R5=@wTgg8VOaQ6Q0J|vfILcF^p#7UAcTIiGW`)ggHJBFPk4~N{)BJpdJzNtTS5eFmc46?WfBW#NhQS(v$dq9@F=xk6VAu`VOqc#>bD8}n;KwgW{8)#Wv!B8OT4jHk2hqD1B^P^o%9$^3+i~h;&HOCt2DD0z-dUQ74BEhxPuy7+<frEjF0Eq~>eN{ALcUkK}^dzi2#c-2k4WX@iZiJ{m;GWg{3OyIDjv2@X4?}f8&<I%L;w`8_Dvi9AkD~-27!w87QPSRATOs!cUj9xXX4^>zm3vp4J4+SH!>$8S4IFW3N)@DFLJ4fBGJVS-u;?yufz>fZ5j?~@-n`{Glnb5V0cB8JXPif)BsT;BM5UxMqk%jdu*+#xXx$yGPy{K2pvlFIJcnk0yg*=rk6V1~ROr2i60-dz%byu+g*qn+RE8pl7nj0#g#y*K`C?Rx%P}jmpB$q}jU8Xti~37EO%vwVjD|n4kwlcM&`OMaiLkiNK+pjDS<Cy21L{d`aKRjGz%R1|Ps%#6sIiw%G^rFKWtwLeYP__VFT^4p595lD?Kv*xxS=HtH|#~+6TvwdQ4nVD*Kvoh70-VL@=cWPhbG~Ax-u87GrnRv0CM_nijJ;P{~;9GSI~oH3jvEj=0*ebY9<S5<PbhP?Vk(@6!%RSM-oz8+|~eR*;PmwX+jh2bZBUkx5d87_hz!uxB?2lQdaSw-3jpDiMtX6C=hgyZnkmnHb{|@VVQOy=w|+q)1Xx)7l`!a@ClP3op#n%rZCZ~vjm-t*?vYFFA)x)e{&a_%puf(zN%v<$mXhJ#b$`CysmMc<_Z`sW^h>uE_kRZEk!0&c!O;z-9F$U2u->!<_DO(016mmX;{}fJlI(SyQNrDhshLcUdcO6hoid$M;`wJ-qHLv4P?4stwA<5;7ld)#L!Gi!P8@tK*(1gM<7ld&t}8i6x^>LUp;1q6j_iEHt@%>d`OT*R_oP}kw<|2f#;Ow(U(|q!-D8ePEPIhDrX!$d;Bg1%#8|}?m;>+(0y3gSYkE)IREp6p5I73h^6o8G}u%$R$p+DWM$&Y8b6^_*hlE~79M4bEJQ1PRSA0S)j69-(;~*gSz1lYjj}<X8PZXZc+Uw|2o%-8hD65Vr`JmLhk($2+QoPLFbB5kQ$c%YXF8iV-EXGD=g`8fQr}4=TLZ}aa(+pE!a2-DRI5JYxU=8A`q|>EvQ~(KR(ZX0yN^KzVnADM5olS?Q_kFB&~pW?eQI#$whJ$O8XQ{~w3h&pe5}%9rxG+a1q&{xHC7Ja-67mbR=zd>$owK83^>^~utnH;+rpJF9rE0dB=hGrTf05;<&^8p%dBI<D<@u=JfK%|8+NT2F4i6sdA^!I?e)QgNX;fq2=V0K{A$@bj*ItFg}M0OdWf1whn`rC(w@BD-s?2WsmH|t6^!TWeKd^G<lp8u#T(lC)v1<YY`jo3*hlV7-j@yr`4bf+!dq8>raiW1ghrJo<X=VpWCpW1FLI2l>~PeTO*>IP5)?n(48qUFz?}D_E+DX``EsEwmy+Cv+9d^1_LMWsv{|a;ncD2dODO~jPc4aN1oR93PKc0(hIqUyUJiJdIqLYsL3+v;b)WQ|`cj3e&+?&nG~{BUiJ~^oz{{H*35!?lX}wtftD7s$Z<^E44wLJ7r2vxFQ;>3ZFxw|yS&U2*qfOq3=Ik4qP#Kf<Z#jrSp0O1z3yDyNXE{0N@0E+gTD2d8@&UrY5$=Mm#&BY#XVE{shCJe2bxNO&4;9Am2hVNXEr&JW87rH~Vhn@=bg%RV$~9Q$=r^(O4cA5n&4?VC2Nl>U2ICU@!wL5>@t@*17gr<@16x5gug1vg-)-M8N3<%?wC2n~m`O@H2L}(An2<3zCOa4lZP)`<a$U5zau&6Q=C`5#!zYt+v6ba{k4Gn~A+L!Bf7_XH#aj-cUCiMYBtWrdV}ct*>3M+A8dGIQ*V~#1^34otgVv_oq}eCHDmHi9{i8|ESij4>yDVHOaa$Yb-H8Hy|6#_`jvvLAF~}r>_%Z*=CRrI_mmC1{mk7VL#J<=BUz_&AC6I+P!{u-jItkXZ6133g#kw=4n*84qAi6t?2KSFbu{tyRcFM?ijYpr<&8AF4$SL+Muq<E^8DIy3u$@7L$Wr(<rb}REh%;sUP%6%%8n9b-_L<@=9%DV&E^ic*c%lN7wZ>Z1<-=OILw3lGp+`s~=V2q`7MGxh#-&#r=oRJQS#=SJ9*5&Fln>8uX8Q0X>SyO=jD|t>WZPxh)|&YYftFn2+{ryJ2^|n*`8hdDk2U_IvS@Nz0)dhV+rIkv+<&sDA_z=;0|1F$ZYjdi0Lw&#K}+TJFV#`5i2kEj&YuCE6aOP?5+sxEHK4-8x77L|D!wo@!8$ci*QOq+VLt+Ji_Q)9Vn_iLe~JgCf;o9)(ACd&5%~ir5g`EzGBw$rEOOwqivqWCEPZ=xz&wT`m7TF;ZvuM=ibx)SRP<G16useA+vCed7;IBW-rw3}_T$HOCdi^N0=1cmUwWjOh0DO8Sig3M4N@S$xjYI;v7kmv(8kUqfc`nhiJB)5U2MnIc~(DZpgs#Bej&+EOplRQOXUBaTU=r<gmnf6F-HUoESPBMSO85p=}T~K#x$4)n_yx@$cr_Yei-gcLh=_&eC5JUxEelxb^X?WuVt0IfBU(XjvQks8o3kxn>iNFg)R77O;yi^Wd|Y?GW46=mqJWHD_EuF!9KZHNcgg;M_ec|m$1sge`(pEnBe5=0m-iC34<+2LNV-ZOfD6@F$8vzVh^M48C6KorD`GhJR>z(vcXJ@-A*@^a>Q{LmC~il-EjIPOo#ak_1mHa5D9v=L9R=Sv`M`|*5fJwX?kud#9fI@BsHY!$D4^VaJ%%R9k0EBJVY`lZioFlTMh*z9t3_i26OnTc4zLYWAOCtA`$zBfD;j*gZKvk7`r4Q4AFAeFdKreHy&-K1P@{Mp+tGHsQ6TJaML$B;ueSlVdfF@%%rY`N4RF>lU7PNIt;wo+7<=E!UV8Xut#-=Gf`0hz<7Eb(+4%3yejAvh6){MaIyl@6(B`9=Q+k5Bxaa^B3l<SF&5*kbsh*MS9=V46HBmLzz<U}5Rm)N3u2OxXGzK;|D$4z>}s&vQ9>;pQC1#qocWzM>>r&alSs9z{#+!Z3R2mV%jtxvvMvdVz#96)tkb2y+jO~bbs&iSoR{XY5=)(_TZVC^eO>cQy=nroMa{!#{0cgjpYe{ja6ZRlnZD7)-7!_3LRYAk>}SFv$jGep!keelsxXj&(g~x}S56Kx)H|7s1On^GFSy9)6=v7Z=Gb7&b9{Q|U1g;TZILDIchsxKGRXtu2K2;u0K#rU1LxCq8({_*21FKZI!SI)fTeu-7%&%!CK{KyFUo||1uq8sv_OgBNZQrd<3I=%dz5=)xTZ2IwJYr*P{x!MYjPi5xH)t=74zzJ6=Udl|L7TwJ51k`E~DXCJ>DW;8}TvSBN6EYDr)@pY+6KL?*`OCLMU8V-6NNqLr{BAHdq&%phcyVS217^5{cs90+?r3tzb``h*3J!myss4G2*-Oo>x0PVM;ck<0C8Vn3U874XEB?iNs`b70JLZwgPK|2Rk;#(T<9g#H`O@qBqjsA}nQI2mPAaGO~WDc)S*Pj->Z6hqYctS#lyo*tH2IZitmB98m9%<G%1l)dKVZ{$9fvHBQ1^Yb}|X#sshTH#s;3!){$Pg8GZ`E}wX9(OaC&%4pS{KNPnO2P~t+9<Ct;e5A_F)yc!JNMP>k*|t9*m384Y`u0|G!~a*-&sU3cR4ZK|S#677x;DO7j>j>_h-D-^VWfrFMfi&GR3NOC((pG{0KCvq-gk??L-RZ0sOuu_;M3jB4$ixxao6sW;?DhA^Ph9WOyPWDHYPcDDXemv3eBZ8TKkxIfGZn_Y02Z=wG3G5bE{`nK;zO6xW^2&Jh1!mG#IZ_|3**His=jVQI6Qh2+7;`M}9dN5o^eY`{iU@Vu4shehfzB5ClK0iC1oTdF6%=G7GX4o_S}aS{FKtc;xUvuyIB)xyX@>3P|%YM0ngWHF}C^@cWxDv;z({gV9XG=*i;AMnwi0=`Dzq-N^6if~HHan|!g@CF8%7n^S>6^shJ4M{IA$XL$xx@4i)nI|Ga=ynEnnl<(y0rq9#3JMu0F70Nf6)In}n|A82Bk70JW6`hD2{v3q>xn<g_@3;*qSU;-;^w^fz$g8oqhgnIz7JF_^@eW2`5K!X}97i-Ck52D2I`D;|+p^2b#qXdc;kkt$m{x9roW>HIWMf&ZBZk`=kw(~0@}`#ZhBzY1i13`2ibxWc14g+_L<Ns*Y_WLo5z4Hz4qI~B)20k8pdmyZe2}b6Fl%`v-{T)AgUH!*;ip%Rg#F*A+#aVS2!c9hv#|FN(J|8s4NC8MlDZIc`jlXU0F=fHq`RZ**%ceJc*t4QIglRD1(SS?o^{yy{uI4^nwH1C4WM9{P3*EUKU-PZc#BbI;=sOL8f}-_^q_GoI@gJAOK)QBDf@co<zwPP7uDwA+`Q*}ggF{Qu4^869`(ev!ba{1E?yu57chDP(#h9QFjxeS<NZ^LFsNG^^=~>k-w9`D1!S_yh&LRx`>uxjnD}UCBx_kPO}rw_4vXHX5DI_(XpA+xq?KZnD%+pQ3WTK80jb(H13MVIn8P(t_~g<F8HtWRwF}%nPDrkcyUh+!+~n<fqF{ULJ=^t~YXb8@;=0DAxP|;=tZg&pAMiK2bcC@6;z(0jrPKW?szB8`B30i6FXP+}80V=GiM8zK!GmP!lb|}K&nPCq%?U^P1jk2-hF?-VZ~vv=XBa}6^(C9_yYqC4m^fUcG~UK(kVVPfKx!pQom9Y1Zo5$+0T5XkkSh0;MP*xH0l^xMPL#I-T72w4JgU{@m&36T*Uhbn!8;rofN;W-gQQ~{x#vf@eNY5Vv)3*Dhe`i9UzmxEZT|KZ<ZNiui3&3^KxH4n#q8J4c(3k--PpB=_Dp1TdaAxB)7*NiKF^2l$`n9wQa!rh)eoI_-fF1e79!#p;%y_}AY3AH{j&)%=W7k)PtOZi2_f}o&QtMj{g6T8z>J(bH2v-Ak0`)x-^y#!0_s8ON4NO%1GFQGB_$$eqg1D)$NP;e?GgadL*uyMge9go6h*oF-nMCmS>kp+HNTG8UovkFuCg#B_}s%k4X!=|v?jTz*||f1xQaMr0iU11j%gJs5}U|SUGl-G_rc9#cFg{`n-frOI0Pqd*Rg1WXTmV0K)u<H)G|eiF^CyblKSyW?Bx-YNj@hacP~w0&Jk(YtIb8iTgaMVWnCuqMDQ?20T7ztof|<`aLfWZKy?T|2bM#k>_7TLb_SC8!1_So*2m-HKiV<Z&9b4*QLD(5j+`GH(S^zkN}|JUf<WxyHDmiyN6M%`$YI@eA95QMMAdike4I-W^u@WfX+I|gXo0vW2&!vqn`b2N-OoscD>z7rgZiEl0LbC+*~8G<MyS&zMFX4|B;Fh3jZV2UUQ{EJ-et!fQ&fklcZ>h&{SF0!;+&K}+ukz>MZTnKons;8fGVZ~LDp0*f^?!a0Bp0dc24mGzvw>^O{gBNzX>r+OY6&oO>1oih9#Vi^tx1XXZe16_4s%7u6Bn)`r6*k{`znyo>gaOAS$MXSCM&c7Ky)Ox@Q$z4uxCc78e+adqKQnPzZzYsx9$w{-2}L1U{Wr^l|Miu&DbN;HoPt9ljeA_BX|mArxF~LF$mACo^dF>A3zk$Px&hNiWEyZhCj$!Gs{HmCsJPCUVG|YQ>`na|GkV;h+igW2bPG^+C)Fiu>pjpfRtek_obzOuRx063Nvs-m5<hrh9o{IeTq!iE{;O_(S|pr6#QRE$?a`4c6-)2_Q{A$40`L=2egzMy_C#ymeEyqQ+Nid~gd|bz+It%M_s*XSbcnhZ$cKeBnj{ZCvemq-dHFBF`ri;=xUira;#Rd*JTBuVEW8?}4xC)^1+)jACnWrw{UcM;m1Hiy8OQB4!XRq(~q4IN~h2X7M#>NEYgBikKU&6oH&MwkAQQHbY0gMk60BLg-*6)Y;<Oi1cTJ%|9AaRSR6ODL>`{s~yjj?oA7moY{x`A$|L!RTYf6>z@snk(jWr9TO#i3My_lNS$}lh5V+Z3WMDCl7!E5wL<@Rn`1F6ib>zss$b9FIR?cK#wp@5HAX|29qtrkWjS7^oU6c^jb&GM4#5j>F)n31IW0T7Yj%M*ek1Y$%Yn-s4xat=`wG><Oh>GsbUz8(6;$R{<=%QbM>v9(!fBrFfKH2SYVwq-pqoo?s|FhfOmg&v;zwpgT;tEt28e;NXNAtFm9|FyId#vFAswYCm<D?v&ucy4ryUCZb{x-RtSk@)QtZ#h+^BD2W(C%sgz&@7G&<5YDm?J{XWTImp(iHi67P)2zBE2jAOvIA#L`c{%Rbv^i=(wA$^t^cG8ilt-HID6UvUGGclI2mGkQ7-LzlHujfTa~Ia!lwmBmP$VnLX_Hgikz$}7&wcpCXE4Q{+nO>;df9S+ma4=GNkwUXbDNwJsIBq|2eTDUV?4QV?|hd+lbc|ggi1yx5ec!CNwo15EjxME`wnu(Yu_w$}S3E>T|t5kD6<eZrxkjdhY#=FdAg)q`{ivDO@X)Pk5m55F|0xbLqQtBe_ASSd~mK125=}C_ud*g!5K-Z}7Y=0ZjNtlT0@cf?%r744uiU#~$G&%>P>Fd!Uj}bC?L+M@UjpqP;<n_;+yfg<cMspNvrRgXOx>6;Fz(!4W&oDT^uE(q4lRiZ3+l5KiKO-->Uw<^-0{gwF*G#(6o7W13EEud=HUNSyxlFlc|96Xu#z~_l;B-`x@HE-0C$m8ymjcZY&3USgAFJ8S$%Fgl>5$`isz66JMZ`N5NI}yzZOIyCP=3u1&&gU-vQN<SbrT1h?jSn>AH^JF2!`D~pE(pGsYuQ^*<>o5x`1JdmB+^@+DXbmNhG1Wmbio@#<NQRPD;7*twxD*?<$$e&sL0c&OIclwlgOx`9qfUC{E}PSf>8o3rCSy6A%N5q$4`}jRaV!G0%S?z3b>_T$X#pgdjQv(Rs09-vGGsT#b)jYz|G~&OQd{*!1dG%y840N5;NKIfL%+#9*5j33`mp@8;SN#dtp~%Oql2@gB5VPQb&1<t~Rnr>tgt1E7Hg3)(s~sL8faOv2}+Hr$MrLZ0mzxP@y-MDX<?aSPAf;x`-QKq0h~x?Ioo4q_ffu<iO{;fI;6em}MCqmYV-rm}^UI0RdS(czP$>S&ucz5*I_h6gI~Bc4xUykkUCg|4A}N;TC|<l{Cpx*uRItD9~QgF7&ItWGL0##l%r2?rWhXh=kTb_}qK$I3{^i(DKT08&XU_O+qAV`V*p|HKrg15ZW11`j6_6Egf@7dS$lt<GSmhD{dzP1ks<SAfidw=Ff<ym_Hhanc)lBM`+lfI#mB7UWBiACtM5s@3u>BH??O8wneT5y^RMRFVHFz-bEu&%*8)!6Dy`Y^QAnnnw)~efcvufJWc%IqmgeSPicrQ}rEd;Uk{oYMH2NpTP1R-RV`=$d3m19{gC>MiWvJ!#cx!t<v#$ROc3~q&Llgpf|}#@XP{)7YfDSuTlm^7OvtN7a4uq$-TPZoI~_;@%r@!XBsHA)V`iUdRcKzjUE8RfeM{we>0lPl1RjO1{fwe(R4)MQH6VvNUHQq#5G<u_kW3ZhA9n{GT_!#FGOFpD%eQ5?DvPIs95xY=$136z^sv{!3LI_)dZD$HSwdpt4oIg#*taKrMpy&bVeWaTZb#kKq}5yLHeMbo^`Z8ga3PV<t;l!P8e+2plYH&DYW8gmhhC17^nu+IHss^u-1)gk_IPJFnZrsO=@C8S5x2ZY)w1&AlYvbsg06XdDq3y23-ZK#yj0_7oxhlko+B<BW=8A(pDI@mRdEwpF+u#v1cO}8cG6w9V=e0EqA<a!79jrS^hK!q(n(hJxM=l?ov)oXr}jwV?T9BCgu$Q!a*b@dWXq}{su7D??1j3eFY4NlGMzDkO($WA5U&nW+Zwt9GHiPOf`AS42r;SY5*>{r@}5mrOHb&hghz)I(HKeU!(#9^jN}lsw<?H;A_+|E>o>PC|Nj+hBY12-E7u4R<q|SW_sN!%o2I=J{j!>4pc8&p<DC=PtEBq%=?jxk$YYet~E)*kA{5N0l^yVpc@(Zs;}xsuE(6}W>dVHOhkozgQs&y8Cg}-b^{zXM7Vh>QsUq%cuPXsaAphc{yU%rkE1mj&QaD<EyD>B5LIxKi&SND$bN?a=2tZwn7J9uhVfLL0eIuJob6Ir#PWyH4yW@H<Xkr`Bd}7LBV6n*z4;wT4eA>a4rRp{a~Uc3AJOT&e=A{no=IbmZhLnLneb!Mhdd9G;S*|iKA3^u2pDhvO!*U}5F?auj){Upw@d4SKSw3x`Ce9*N>UO-nnKEa{SZ)<ai2>?r_|vM<G@bf9YhTgf)6NkFj!=m16~UF4U}mP(m63ZhtPtZO(EvZ2R~T1r@J(hgtYV<n^mwUt_h$ld>#@u$+_7<$#4Y`Zg_#Lq`N%>Vh0E<I!i+ej@y2_IT8Jy>r)Pgg|<OfH4~mSZSGk{hqY}e_}z;s?6ai7x`F~wPjc^e`8X>X;Y*rkfKNq^I!`3agB3z}QYAzvDG~M>6A_b3xa{>o1n;WHj#A7&rVGj)O@_2cP}v`ncN*3t^p%|20Gg--5-iNXxp8#rM4`gqM(ybOH}Dog^*1EB34bmS%J!ygUg~2YEaZWJ*TFoYq>q{2Hke*5O>lhFOe{!f&_Zb4I&c(&YNl>pxl2P`r&5U@7MFzcNwjWfQ4__58XOx&im|G_#m0p{a0o|V4Xu>tk6;lkogrKh2d*k^9^J0}{ts@LIWDba4-m!ah$%ig-Z~ySAF*{ZbPysk5Wz=>o`#dza*i|A=iyZTcvAYyrAVT{;~wBPcmSM#G?JM}U@1svU2;y<K`cMODm77fL<XU_5L_HZVH}(YI#7c<6vB{+2Qoy65T^AX)M|hu3bvC?ccMK{wLK2*pTfEv**nE>Ez=HIW;K|9xPAl9G8WOaYa)A=Y;RTbwizR8zutI@S~CB1KXnXSFB5lKuj=w$dVMD>U8JtgJ0gGKu8`-l1gDk@s!uW$M5Ed~Ym;XEK+fk`$l&ma#UdgR9Qn$#2mtE^CJEv<LRthXe!-mt7sGgUnpvC=(FMQb#u3fbUQ|?!a8LVQidCsF4*mmDQvCsWAGkWG-~ScZ3E^u5;WAMha&v1t9e*?XPX(g)W(`ll+D-4OApj_q$F{;P0uVeI=@1*F;^a3}l*Tb2Z#Y*&%qY~J^cj#qz?V-;U)I<^D>UE$pm?AiA%{`JxEfCaEM;Dz?PDxxt7n<jznIIs*fY`pdb5a^=DAArT9ecDN^DS+Ts2sfN_D8x^a&Fyu`%_1Ara0K`L|`r4@Zu)RiEM*UF@^v`8j=rY!Nm+Y9rP`3~T-F83nJ1l|Rqy!T}ZyjMRR@VhJZL&QEoNO9h)oB;zv4O>mvO=ewY;Bve0mZWiX!3C<Vi7~*t|wG=TB+hG@Ww!9N)hS}_#(uceVfp;4Ww|OAQ#1G*cg0fMtP}+2<qlCh=U@;URQHDy{jMT=aZJd&npEf53bE#`T@HNWJ@dJ0QMsI>E7spl9*wvnCjPCJmsX+GtI35?dwGtCYtW_SEhP~}jZQk}xP!!hf1htl+tou<T8e{k^F`7*EkbYc7GMX#mfc2fR+8muCW0vxY6Dq-Jdr6lf0-p0?_bR1XeZ{;=sLRG$Tt)?W;|KQNH)buRgbal3o4VKaV#p|$dRssjaj{!GSe<tI2Yt%f31HFIxv#jZ=~EJ3A9V3``y5orN>vk|OaD18v*A#iH_l{jz@^B@rt?o$DmeQARopu>^v+x6C(sQ0Xqh^AmwUdl9?Vd1eJIqBqLhc-6JvvzN)Hlu8aa-3x0Bj_<8269cTa-&xPT<45LOsP)*>ntFY3WQ21}rT@=?VW1RJQ!3ox?_g2FkGs2-{l1*1cPy}#%I%1M7Kn#Jky`gs)kLLzlC2}*(?k4QXQw7~P!PIJoZRnDK4Ca(O-em1UP)v_19oB<t~)}SRF1q&Q71KRH8l?*X$h<?kthKW{VE=DZUp8YcaFX_*h_lU$;c`uHonPgt<SO~%k8MLm}^kFkhPBbyatOnXx()tR4fXM_?&b?~}0r1KI*h-{}r&U5Cx)<{ERYAeh<LPcESv}O_$x&euw0k!r0%~XxcB+|mD-EbegZyrsYq4%}3N!KDzQ0)U7^57i%_Xd#BHBCeP<<_3mDOE?#f4eO;H75&SK_{NkyuIHzw81m6k+*;=W#iG&fLZdF>z}iZw&%QIy_&fcuTul-680j_5Uk~p%T5Q=>n{0loywLQ9~{^6=m*i(5A@&Lam*k!5C4j<q%E8Puja&QZ_D;4~`m8gzL!AKV9JYgtLJvhTX)8-I?stiEg2jA$W^}*TX=aTMrT?FQ{$->}xXF5ctTJR-X|4FKBqw2n5ws=DOBbHdF%6xS2P0N#!~~oFcFU@1**o#*lWr)bT*z=s809`4xUW$)Y=41V;q3D}h@;gk<DLJ6o4FV{r-3Qe8D4dPBasG=aWke<cgVS?n*7{vW1CilQEOU4MqPUeb9|Rd{*1{jZh?hQ@~+>c3mfRnTXlKWBF$jxwdK<G*vBM|)-%u|42`<m}ZPsJ8&YYm}5FABA8^0wC=!<9igp(*{YlF@pB`E!P6r6#ZkBpx^2$8k63~-iAHa6c<oy$yFW(-Q|U`2mwJ4;p57el7q1X1;-+j;PtqFLSYQ=SnjI-h%+ef%J<fd{<J^BSgaVquYQtOTXks<mRc=p@SqPJRKEuQ-&pIB3h+mO70?tPDVFi2#9U^D^xeb-8vB+XNC!`~B{lrcOzlC^6L)WBVfO0xli6?$ryX_K7>;BpeMHk;kLR5&7M0O<GE|)VWX=F(3LhBZjXKD!mbpkC5Gfn3b|)AgMmQCVz`5j$%3hVc*j4XU9$82OdMq4!{2M9Fu;MSmi`W#RjPMRaw4JYOn#9$RuX4c8TX(?s81<^0kBz8O8yqyi^8w~7!yF3|AD;gJP+p+Wvj`PW3TPMP3wa=(C|>v4k_}5r#_pI<_gv!QAXp(hq%aAEbSRh*!!C&|{1`1Z^PW=h3mDmSG(SwEG<>!9o6>UIH&(PdzH|kAS(Tm<IT&e(DG9E!1{_ib6;OBF$}g?9oco=)i-hRnF|eO;Kn@la+w^sElz+J&L8RJbingmf{;pp6WYkG;ipMmr4VlaYa9!<WfhM2{X?FS@{iuf;vpjVC4@1f%Ttp}F`%(@y*oUs%Rwn7A@|;BvIe^bWr)N)|_C`vJ%+0<OufYta8Wzi0qnO=^oIMN62z32F0+1SgT}Uuqq5!!jD~YhZL|ZycL=wXvj+WUiv8p{LL9sp{UT85%l_K`5J|X>DB5xtoFM)wV05r7Ma{UbQQ{W_O!CJnEy%Jc|BSk_j2%y`_M%sSa009bQ=aB?y%e2KnsAI)OZckegSKSV^=S-@a^UwRGv~nQ>Jq0RCT6`gz5vfSBu1blPZC&^?T4Wz38$gy~!U>B(6iu2+o37^KaY()ZoG@Aj!?MZDnQW4{hL_DX-c-tvN`+47-;xe9BTKD(66rD>2q!VV+J4&Th<xyg+^tywU|@J(jT+5_+=0Q@vs|@DJr-DT!nvbkg@MJFd1ZvEqf;$qSt6h=xZG$iZK?Ls3Zn0BpvpEA;RJ?$RCv}-38@1F&sV9tS`ZaM)VJ3o2jNo`Z@p3>6dBKm2c*{%wJWXQf+NG(a!y5F-8u?oz~VvaTL6EAEH_?r3&S-gQZBl@h0TX5ImxfUX4Hg+LnMcKeVZJoarCPz)J%LFg<!q{X6>9SGk&*9k0IN1J{nTAdL76TW+^Kyfn+r&3)Y)dbgLeeN@5L$D$-a@5{fk-BB4vTIU%(uca3~pY!zm3Cc@aC1|nt=4ZFMZ1)L&=Jy`wBV(u?1jMmX>VMqN-68j_odjG6yvce$j#ebI!^=Z1%_NF=10A(yxz3RuJSwK*Bd8vdcL6VUKa!A7R_qK!zqI2BimNoy!$fl#Z^|w(#dEtV~`8szgy1s^SLlkDVhF{%8Iyg~+@Tb-Y*bbq2<kI=ibPTjy2KoRXy11Q+1AG8Ei^L86!Twy$y6-OeacoH3yN_JdewMz5Y`{2Qk<%?6K5|QQIiwgV6^&3wrIF4+J>a>kukVkv7qforI8u{Xeak7ytuymrW`AO5#9P%MdmMvlUTq;LAlJjVj@Bzb<G^7S1C-Wx;z0UTD)(Mx{`Zx8Y}qO4udbWP1f0AHI1f;^#l8#LN}P%?5;D;@XG42_?K*x6lACQuE@rTvoR)p@n?=cWKNBHm<&H^~CF1JGT%BBrVJ)X>o{MzGEDEe-oeQg%gJIPbuj|ynTTTKGY5<F|HMUe4j4||ml<(DR9QZ(%zZcM-FPv~@luv7|F3$NKSogeUy(F1UzK#tJ0BtY!ie?WR`HpCN#8_ljK=B%2p<naO(>AcoZNs7w3IRg8JFg`Dtba&Y$sHK$_OT^u^!vk@16a;tQgG9Dl}m!8=(HTOrU6!2x%>neI{ERU10HO84ZJyFZHR6A0xBKLL}&K+pUVTXp!FHH=;#x}qyvZb4yE&57wv=HS6j*jiv|~N{Hy~0ikw}dA|hV0QWWM_#>f{;bp{D%h?E}0gai(bcWCX$2~}K;ewy`%?kmd27Y0M-Ru&S=5psLFoR7C)2JVms(Q+De{IZj0fK_aI(`SLAMPeyjz-47d0pft%=y_V+rTJo_0XuX6dU<og>|~cCm)R<}D4AdxNX_nWi~6wvz3bdWs^CP==3zuO_K5{9qoue47<p4Ssik`ra!@6ptDvt-BmPfU-FS%QJ6|`M4T*PvfGJi-Nz9+f*Un6N<gk>pkjwPFWR`Zln0*GV5KylE;jFINh``p_hUWfK=_I}wCF2uidxk7UJz+}CVIj`vWNagX&jgoum)Moxpb?*g$q6icD15h$A~xbwQ~rg|fk-)9r$KC*dKU?it^#dslE0I$=@yP_GaF0BYk!T1+b9Zen^1F)!bqq%c~n?qj8klbl?G#`C_4loD6Qru@QhrfY_aq+iX#NY;duKUsj3GvkL3EVRdl{16w{bXbdfwWOy-%XUQhR`fpR&srj)h}>;1=lzy7)uEmuRsLD3Efv}+a!ZVDdY3eeQ4032l&o)d991(H`KER76hp-EA)rBQDQI)c!*??HGn>{Y04j;uy~+ecm;(9n#hO8gOD_mT+E$Pp<_BM0x7CQMO&x}W`ogKF8&TH7T<#L=37C0wQo8;gJ~@*3Kp+kYoteB?G`8H3iXt^yLGG^k2(c!%yHQ54#qN{g7>-boA+E6mH9h?gNiJpnISFkP#TON4i(2PBs>moXQhsg+5FsRj#FHqYb}>9pGwL@h9$EGk@nE+SGCrHX{9k;Uo}&^Q2w#7AmE_>52-Oy)f{JXR$7Q2sQ1?Fuab@9g|>&q3K9`9Cv}`8b$yq*tjBYNHrlTj^_OkERC9?Uj<VrMI~iH1*KmlxTB%_|qB?_ia6J<K6kAn!@)*y-Z*_n<gf-7~a@VwZ^%m*9>T@&=7*3Aek$ez$D2e40AW;WM{B?+>otFmB(Tq62)`t)e4U6d<%Q{b&|a(!bi8e)SmiNd?pX43)tXwEZSmW7%E3q>jfa*7q^DR*%{s!h2plEJ7^rUI!Y%+M4N#s)M#ika74-y;wWjC<dgMDi_hI9Nrx-y<8S{OQ>v=QMzkJxhtIB${@)0B(|Uvx3Chi@B6*NO`()Np*2{}hR!Y1RAwt#MV%hU_{EA#RQQVA2jym2>zm8uHA*93*OJ+hxqpfj(@yX-@PtNZ>J@wJvViI$Sks6h?99KQKG6lNF()WXP{rfmS6K`jpt`zm#4S7RP<-aBnJIz>gdZ53-ny24zzX>)Q$_PxRKuX6wXJPmIh5&XNCJaibma}~STv}A_Q8G3H1pP+hy-|*$OHAfdTs<vM8Ixh}a1wK1Xz!%&U_TLyY(!r&_u#BNMbLlBoa1J23gZT-W{ksiLN$cVjdmr$>z3f+43ak<5S@S91b>N;WpY^linpt_UYw?CrLp_OsN__JAlH=s<Qp72Z*BA3{0y4;yploF6MUJ^rq>E@VME1lL9;jZ^sAI295dmodWc&3>g7dh%=d#jQ^C$U=tFn|wLN!4)JHUS5*t9t!?M>LN3bTmW3!+)4>}rQU<VHkSXgM@6`Gv>d?6G%UJmK7-&<&}g#_#B7PzvIe16#jQn7ahekYCfY)H}Sx#FcrgSsg;KiYpNnDM{2J`mM#XeV3P=q#r#rFS$L7P=*FBNzA^*@-WeWWa4L(ba`VMukBvoChmP<nr?58B`Z2PCHEx-CLugaW`g@N4mW~VxVg!k~8WlB$;4$1{io$fn9~V_BVs6X16-PZb|L>v1$Yk<SM<E4}%%!ndCyWz_!*sh^NJBQYfa>ROkESiaDlm7RME)vrWTN4t{!H%S<wZq{NLJ`;3@D7hj^Fj`(&_7ofz_Cw*$j^cjyBYZF|hk{lES0kltvF*!JRSpfrfYZnm9v1w86mu3JP1-zt-n)a57P*!_#G7n$+if=p=YRGgni-0U};cB?fpgU7wMIez@rI0%MuNs>6Ck!3xR2UuS$m-B?jO6-(%ntpE#aqy+u*Yg%q9RZ?w3nHyKXenNSVw~t%4P+k@HVdC$rRZ+98~VS^(%pR_3WmT&<$0Cg-r)I1)cbQ+gavLw7i?bfpE3zo|Gi$+Ta;k!dKzol2Fi46Q<)*bQzvI@;m|v<$3;$6W?7&5$7rY7dt$vKx}y6)J7=Cf3+nnec?kxEqsSP<XR&{f8|6}tr1wcl04{O1I6<>x?Os28r3l4+{I|nD}lykDUxGsoZW@C&0~C*yx{?%e$<qxsH0O(La0X-!Q{dE))SyV`BWHEj0@_K>DI0(@SD3iMkcAnfT1^%00mc5^4z95A2iy+F&g?J1p^dcX=H1{PUGLXk?2hxSSXSs&pXnPRTItmNo;glT}tx!F*v@W_;n`qAzLAd5;%qjF&8x_?4JT^n-XY5tYxupz4L|N&KfTde%-%`0z>F-EyPFx<hd30fn$wfkppPzOgtKqqyNqR3Vmt~$biMta5mQj*K;UnC9H0v^>H2oj}E7=8-t>M6r2M(>YBFSM_ZKrnmU$nO%28=8~RpVpBDD2$*%ENhzJ)QcU;hY?Tn~FYEOZPV#I)8n*}?mG*}3Yun`B%GW)Q^+309A0LLN0cvX|6{P!7nj8|SE0Z!rnC6S3oz@f5je7a0K17{ok>dJ@Tw8N^BF=M8=7Vk3m5t^j8sF%f1X=z2!w{mr8LNAIeFju)P#hjz+VRnQvs9hcXSP`BJ2P#Gl$PTOsnw6p{<7Lgu>sd|q@(ZwvZbOvD;Y}jiHSy*8ZFZfLtDsmix@VZR%k}=@3?EUF+55DgLcvQd?S|U#7cY}gOaE<v3FxO1Ny$qf+;ULA6ed|9k_j{Y8!`1(E*jw+lD@`j_B0JZXf0fisxkDHR3Uo@SRwl(dMtqwgLhEucV>tZO5=BsN%%^B2%q&Bb_VEr*a}>!xW2`j_ol@`J+Q5rkl^vt&qreW^k248C=HD_(DxTFs&`)5ZB{yQ7{a(8;LA1Cl}n33ZOaw3asbMB#Elj{=>o<@=%DkP6ubCUs%fr0Y@~;xTR&If9JQO}@6d7Sq2u(S%NSoV7aQr(ElgnbqV2>cM2N8-a1<xF;ziDjBttuy(BhMwer!Ztq5U&z65Pp!+FzUvfU+LIKcy&qc|~T#4*CNePVQr2r8ZNJ2VeL*iP((TWv5RzC+`RDT#(ec!})pZKX*N}Xhy^gw8DgZ+3Tw9#IfSalnKnnY?m>WP7M~q7tlhuELWI?-aUvsU7Bv}tH1}3-SeWb#zeCC$X8c(RgeI$#gkau5(P2AvD|iADJ^X-F|_ih2JxytP6h#-4pMolaPy6RD|sC}%tP3TLs!EID3wT?KnHaxXvGq76d>>lL*GGL`v-U%8_u_y-l3hCuP8sP{x~6iW(sP5QBdp-1?|gB1Xq7pp?CA0u2^Tmg@GpODOK+UrQ}FFHGAkM<q<e{6FrmT?OX`KvAiCjpXaNXLi@Om^}fmiH>@(>W{OupJnn@}4adm<9ktjSL73k)0nMp}GVZY2)l2#zlq8RbmW8I6CADj=GvWA+OPGZI#%+TTa|Kv~PeZ8RJ=~cDW0@C;&u=bZN&g;-PutL~=y<#Dm2fjv8M}+5IqnY6;?gj}{&xWt0563ma~upv+!$~Y+TyW}=yu*eKRrQDjL5514^SOKAcEWNGcL`SEt>yy0Y|LZK;8*xHey$~v`#ri`?<6@rK{=L2%;pS71g+mrQ+)I3BjRq1S_+07DjA-Yt?6&V&_HgRbq#Q{&pvDxI926p*ZHbV^E+E&`E+kI+k2pbHK1Pv*7yoMm)ekq@wP38Fm*_aPs;VlYU4SSE#_3qzDKQoykdA*HVMO1koX>q*moTM<qf57rp<;Kju0ZQG^5n25Yw9gZbx9Y|nQ1i~KP?kp!zl2!EVE-y^22i<0%N_iK5WLoC-m{muGksQGj(zi2<YERdsjPk-?gWizk*qlvEDFc8@DUk7TwdcS0V!H)H$<_s>HbUj8X>BQLF*+JqMK(`pj0(3`ygpV*npsn+`uj620!qh_Q;`Jf(tpZ{8x<Q-iiqt&}?=y!&O=mB~Zt1zn*<wgijsl94Qcgi)@Tclx0};R0k_?J-lMwb~a$C0%AhWPrMbf?3Bl&;#5ed&(b6G?i4J0wI&^z^*K)nZ&hQ~Mt2BE=1r`d9Qjnk2UTD-HKG2RiTN(B$ub9CjdYNjjbQh9aN`G2cCQCOZ0WF)#Gc^Yx+IrUAXGOuT-H!?~wGYg(kxKoElRnKN~$E3}gelg*h2E_~mO|MU=45Xac&6cX=m`xR|D>0Lk15_-YsFL*guZM`LCG8qS=!jNNRY|$yX*AOUj`bPEKHR-$Sgk8M|9Nn%L;CA2YG1tL!)(}2Dwubm_t~BVIrDiah==e13O5E;ico3vrm_U=Iw8MZ{iC*OIT!IfGyzV4gbo92Y>k(t%)U-G2XiaadeZyHj^z*KBk_(xvMm#S=T_7uP09xjO02pwcIFt4r!O-osZhA=y!yqZoc*mzAWgTEl%izMeGZNH%|;81^%!BVTgX&a7Fp0EhRZQrN-;uWuGa8w8`#(*A1+qz)MrRy`w%!0ZJe>-q^4hsUF*Q)7OrryCA^j7Igr@#w@pLHW_^psd8T{$1#tU;Vuk{B&be!_sNdy#0rp6T%x|@m<t3ToKSzzdYIQJ?9myE+1-|CWapqG$_!rJx6;dcaZ^Sm>R-KyPUL7M%_;-@-B#JCCpuc43MX86bml>7WSyr$wm1ZdNy`xH{L(1ZFCgHN<q-NT)gpfd&0Z2s96$B>S2pm=y;C&9C&{c6IXy1UMrID1ujenTp>N+4)I7e^*w)>%C|6DX~SXq^+^!>RP$;hv~__Q9857X&Hkq;~;oHLV?RI*ws&9;wXdVB%UnL33BNe+fKZ${0URG$(o(nv8BA95<IN0npaYHC^KkoR65>O7VFQt>!3>IvPOifS!1Zf8<2SmqG(-Yjw-JVQ^XcVBovdZ|+;$@b~jr_LMt-kUvucza|hlz%4Clu?rpi7ybm`A-QsmE5dszyU1uk%k+QRdnE;S`wjUccXqMRhS?8v|fR)AHzunb<tZf2^u{Wq40T00f;=sVlmXs79R^THoO;{qw|EUWt^ww2PAvL{4fqA7UwY<0P6aO0_;Z2z?zMs1TsdXYekC`!;r}lBw>uro5^D*_(MFx+O`Ywi#G?5hS}Ehzya%aV_t0faaC||cDMdVI2O$4Lr>UKdY?6lCjHLW*)-aG9q^hV8n#^E40?_kW;VY}W_;hffCi*wE4zqZ2KA8-JHuKCdXY{e@8zYd34-#x5fi6<Px;Ba7#Vx@2XHiO<8k`%b3!=~^o!W~bxCOzt-C_8%ks2p@KYoz#46CS8c|<!A7!TE!;RI($-!FOPYlL)RWHcK2Ng_AdVN@pPe!9Yh=Pr@4dso{)j9L*&}X_=NXcj;k3H=H#hbS)wWr3bRA$B#{d>A*c4b`GQmJAD4W>_^c$Dg7ae~wC7ECEhQl?8hKpp_J9MGRo72<@!H1cwvpCAWGs~{IiaBCD+rE~Q?GAy7%StH_xfDoA%m|LzKll=RMTW*%0z|_YKIpb$74=JxfVyb#9D9jp3f=X`cap;0QX|m1^WzzA|dg+;3Wan2oY`C3swE#V*myR9_zCv;g9~&?Vpr*+W2BN@5CKRwsxRGAqIdoZXUmHQx!XT=l#i5W3>Fm<wHhe`ss$A+G-1j=o{m{;EpTdW{d`Lx~1d%ZcIxjI_w~4xRqb$XH_-%_D{N@QaySsk(E)<XH3O8g+D|EhH_RE54%bu>Q>q$%Nho!@Cg`?ZLGES%>@-@VA`*Om2b{gdcs$xd@sGuxT6LW$;2<!;;2sU#E^i{%gi&WoY4up!Riz9(c!;#05zN-DCYS292=B9r7hn*;WdItzVq{E&gvP-+Rm1U93XXNpqqKW5gArXtXc<YdmW|R%UmXJjg`t+d^k0^^!hL80w0oUJ9ME(<=#crXlI2eg-2_r8#8OeVFn7HzMO8wh<(G_y0ULj>Fu#oZ=XT-@(z_u#U+^8%oz?K7!WdidL)h#mLF!n2uthGTK%=yyMFjTdBE&_UYum;2y=jGB{+zDosN*!JXp{Ux^F$lG^p`#ExP_Qx!Mw?LJV1X8zwc+z=%kRJ)Jy89BFxDAKe6NkgJ4_UFysBUa|I>?B$|Xd)gd>v~rdX0iJEY7leUgQTM3CZ_2J(B2Zpa^ntN^O=@Xa!hCW4ocPq7tGC@|e<<w0$NzCa_fd0!glJXI6Rc-1uH8}($^Um2b=9;k$|lw2)d`8NJ|c3FVxIM#t5jL~Xui%vbJa`v@96slwlv2Qlw!0-N86Tddr(o`KBY*S4j&M(7B;SV1GZl(#+l3oHxBu>V#9&ta-hK9aK1vN3)+Q+L9X||4<9&^Q|=Vz2rks+g!EM=gEG$-6bh3NHVRsTzbSeYT%yQu=h``X24J5yc<UhBVRSn*ap?Uxf=`S3LOUG+g_f;s!PRq_lli=wR>n4a=1dgy^O6SW=>`rp=YV1Ic+wtHoX3_wBNcubwqEt1kv0Hfxz=po=TT@%Cz8{jR(H#rf#VaQfIy|J#jhbHnb#BL7mxlk9HIr35-2vZk}fl1XbDr=;I!Xxa?8@fAMF$iKIq?z7CK(Grgj~FJVU?!v^wn21AY!sSkMgyXzkby&S()$s3$UkOFK)^vkvZgt<n3$#J3wz-@7s7K;hX_)W67OocJ2n(_(aD2nxOimSzAWBJ#TZ}S^(c=h*ps?fG-KNtHseIawXHcm{cIHRz(O;WU6S4Lq374Q;}~-;j)o;A%Lh@hF55?iKn#N4#xP>9LJr7ukj}{N0KhmzKF7lx;-C^4tU>Z2OsmZbID%SAp!2EwQ|!Nl3)*RW7N5&~uUaJ*AkG!pH0V!Jr8$%oNQM7AInr3g_n7rn_lC&wQM*5b;18LDir!@hoJv=Jbw$M;HX9>#A(Mhfw4WmwCf$$wGFn0cWD}F#x0V)=?2IdgJRRny1QN8ws!NVNM*%@s9!Y}H1XyV`;B{yBV##%YIiQ!QE=AYrM2qDIW$6l*ds@lW{pk=wBd8cC)CxZ1Crts+PBDl3tds7U$laL$is_VowS_Hc(UiWP<TBz;f*&+>zN6Z1AP|2`19_R{I`^qCizHF*j#?*mq$5dAd?@Mxg>{+vkWQt$n&=?9!;E&!fkBMo_#iA#GgzSro9JQrt5QeT2C8>FF!rcrw>J+CM3Dxqi#vvJVe~z3A(M=?+$(cm-Zv~~1$c8C-~h*`S3>@?<}*MRbFklJ>P7*Y{F(~Sn<o`W451XjO$&^%S+1l?99)O2Ye@`4nzQ{Nu)$pU7<Pr#2uc-V7C6WbJqXV&67-~xzX`MKP}!|BepFK;*+@D!eaC9!s_7(!fcE`}T+%{aW;#S{km}0UTsrS=O&3uxAEBF?s8=X61uBejXAG!I7&pfJNcqXb@bRf4NW8L~D~kY3*<;9Q1xA$?2SkxY9>z_FL&JoCyIvci1xPJVPhbULTvYIb7@5MJ>3|i9F7448<j`czmjM+`BomeH5A0Z)w%NkUW;k}iUj@|7hWm{jHuMfH=M1A0e!27mW%Q_N9Tjhy8AB%rC<av7!wB)ahl&BmA3JitNE7U_;9}v9Au(cX$s;R*dSY%ngB<vEz+j$~IWT;IgZto*BcDqbjUN~bI<N;Z4LO1ra%&&A@VIfUaGnba7j7?2u%J2)n^s_dk!@8Zt3biLO{-7lVUvIG={bwD8qNayo?ktaoji|qjT2!?p(<s2K#g5X7&<4ZVz--_gKh=yr+>#$@55PPDllf3M+&zStt%k*Z0&zd6c%7CF?WZXLoILN{)CY}>S})N(pbWKy~|_yQ?M@a>_eKjdHci;FOu2^qT<f1q5|;<5nk#B=?4k$l6Y(ygQA!lXp+Y222E{Q_Bw_rf;XOt=0D>vJnj~6qDIs{gQ$cCCOo6kStLKsBZ<irv~P!HIAb9UzZ17PHO$E;MW%++j3?e-q*|-O)%T1d;K6{|^U$<T%)^EieyAkx2A!-fV90gX5GI%nt08d{LT7)|RCMjDFKq|UbN0`~(wUKCbFSnV>PM`-X~zLEIA>jSqOZ3dai$aAR|S3qw=1|XolzZ|tmQL8HGD0DHc6{1<w&nah$KN4FgnzlA&l&Rpd%{JCgjxoEUEv`77Jv8#CoX;RZEEQUdCdd3(jGRgV|S17O26`<{A$9;L4B<?vY_3B?&1Au6~(+(AKmCa%$<d6L30t#&nS=q5}XBd!ztMUp2?I2G2jj1?FAdTw{*!S;|So9l|h#9|$QyLf(d0%+)<m>;la8@k}Kslk_&+StrS0T^t8*cmD{*Rg$X4-G+`7SIB?8)mMYgM+7JZxwu+P+U3Im-tD(bu8!<m^o(#fua1yMYDqP>h%@)=$_nbf(+A97rz<ZqW$K=(vDr>}p2|FRK-5#|^AwMt*hjA#z-4sSMt^Yten!Asv~x{~$M~7e^d(fB(gQk{%cNmS<R6@x7q!S+YT24n2rVer9q2RY{-?}WFsUm?x6h@gV6F@Jr%n!=R@Lg5*z6}_+C@b35LxXb{hKp36!A(c!3xpGKXIe;f6Q-tpnY&Bf9G=sD0IC_HZJynAR-4s(5ox^FAR0qZVjl*Bc)D3sj5Q*FViU?V5X#%rfI^te6h1L%rVCK;c};v>X3#RFt$#fIf@t0RVO?aAd`2}Hnh{ry%?<36i=kTho>qh1GJdZO0~5jtF-WQGo39Rs4C4vZmVF$iHT#?pmysu>)(D?Lfa)@8OJ)F@N&%BRFXp`S)_;MPNBlQg-*EUNrys=!KI9SU9gtS6rl58Zo`ha{A>;=OV1;s@haI2=H0K8gBJBAZWklQcL28ox|T+Wi!y*MPTsst*5RX1N5XM`G9Szed6Z0nn!>Z!;=v{4%v=t&OJ}OkA`pGNibNBGIFL767kZ`D2c_{k3t+_>ys8Ef6CbLHD<Tg}P`tqjiz4_y4;;oZV+7-4Uu@${9z%d|0$6}yX7L4YNdq-u!LW6;d6l`jTSzttJrw^;mzbA0abe}*Jc|xBzv)4FfKCAvv3A?YrMN_KXORSnzgnZsRBaUlv{f-<__rK`2Sh27?-)Jq_A^UXF(6=0M%a_3*dbl1gV|Ai_vq_r+~$Nw(87xVRn%@pfpzCk(WBJy2)A3TuL5hX25!O?4j5w9`me2>7c0>O&Maef*f~qm9aTH9Lig&-l5OIXz;zYybu)P%TXSwB69D;R+u*=kx8`r@`j|}(8>w#BFkImq_lR1&<?xg<1hTb!J=*ALo1*OXqs3wcZWBIW!Lt4OuUza_-VI+;q?NhWKN=aY%nV!!8I<z^T!*SyO^Oz-jg%}E%DrI;K8OQ0(qS@<$V!zvgNr+5mjLp!dv?!!^BuzeO?rW<_rewwL?Ho66CEENP)$J!Ig9WQ009W-0tj6-YVV4ONaWae=w@bS4gCS;0o?%;f<X)pUZ8;e9UmNFPgYqjy@X+OC^I<1n&q301WJQfkJHWQ(uASOURb=wGw1?Rk0Gp<D8eK9Kod5M#+vB@8FM;JwRMQ#Tik^K7NFS=<H~1$W8Hxh8e`Q9o)Ja+urLzINE+I=04w6~8R^WaZ3By8GvNc14KP3`B7&`g2N8P^8ILcrqEZZ0Jy7&~!c6eP?k4R+7HyCTp+q+hV+aKeSgls~-l1NjTV$%w6k-=XmL|;6NGd+aKp+4DjQL$;fV1FEre^T^qW@4PwTRTsB!rLZHCSTI&q{I*FM9cjFbN<40>wp8fd{)ufXR+W@g2geq%uo0LtnT!hKFtaB9C+;3h}@ZG^lH#!QLOCOgO^uzonrs-ppzCGewA!WA`3XYh@nBWPS+?=T$0Cw3jVV=QLtjFsF|6KsLnkK^7Gknzn?H;GGeGfCE&Mu4jin@F8oL?m6XkX3q8Nb7_T++7I8SqaY6^XpD;h0xS%XizjMtKLc5IiLlQV##e7;?rg$k!iYOOniZ(oIHLtCP#}nYfP$fj^w#;C&1ZNb&c;Nzg3KWk8kUhMkw`5xpl~@fW8@)t!lnz!jHrVO3b0{3u7ThHy-fX)4b%Y@sPHm~;3&M8nT7|zm_Ne9$Dsu}fdB}!gi(=!Vv;nNS850WpNov2r{1`ZhZtVlArW;5f-wn7^mUj^rOXqkI)v33<<i9?G^ea076$f<;8>7`nR!1Kg=sVbNv%%!i=aJ3cSl@~#9y&}OGw06+=3y(S)RLu`Fll45X@5<$AVuGnRfILS>uNeifo2`SVKkDd17P)|Fvddc!JKMt7Pi7xX=m~&;774Sb#E$Es@4>%fVL&c2}7&1g+I)=FKj(ghvF)!kstnFmi(hru76)<M0J0Zh|_Y@`-K>Rw9h?g$N1^W_2Qz-^~{Crr$08Og$(MlmD`PKuyJw3DP2}$lky?;^RAk4v|9V3F8b%W04ky(dj}0A5zEj^BqrGanPnEY>qiStPvu&0H?JWb2&OQHEc~NgmeeJF%!rGA7NZa=vkU)r+Oi&BgV0aaD;A{Y$Awbppj6apTN0gfK%X%{EH_+G`)U{FDd6iI#-iLJmeg;b}<{*nm8dn?Pqbw5mR@_hDKCA9%uoT!fwCl5g&gvmX6X;7xM%Zz>hrHtIDEcNUXic4S^!2XW=en%Ssum*52ETF_?#gLSht~7y*+Ya#$#F=={({QhnJ{F)<Ihw0`Y0O-hd}JvID@0|{<H4f_H+5In4)BVyG&I1{74E!gg^JMrK8jKpF3!~qt`oj-L9FRFVhmWtuZH4#mPQ!f%04wQQ_YFv7?{_O6>SByKBFh(XkhGDF<;1rSv;U7MaCU6*KoYg|aVkac&CigSA2s4c&eb!eFfe{w7Fkpd4jpqvC&&{}fPePMUnBDS?h)k?T${CrEBh`3<9mFB;dBn&(BoX(sJrYeQB|@BOl+QE?h&$1HMTp~aN5osucq|GW4KM~KloT=3#GY{SGztT~Va!<F2p06W6QUD&9SR2>d(~?F%&pScu7#r$%oMvJk|ofUwv7KF7oWXnB35_#B+l$~OsQaMA_4afc!BDT$G9FRA>3;TLD=}(&=-q7RLy?|p?p5}h#3PR6fXM9um)U)4{SlaSIkfvo5Z8FI@fcVF(N*efkJdDrXd}UVpeG|^dN)q3~(k8X(-2?n8WIO`#bi9#CEwU%KY!<NI&!R{jI?TkpkC@2#1kN!{1q4b7^$P4yxCJZJ;mP#2oK4zQi0M&zL9?y0v)HcBX$=b>xXD^C@1Ytr8VyHWJ)X5|HxQ?KlnWHJ<)UK|Ypoiio`xh1rva^cZ4*x+q0=pT<mghCQ+4|AH)0$U-U;l}V_wM#PH1uzQv>dlFC<!Pz5%GI7DtE_{_LW^Dr;2!Ua8L>-4wOmJ3)&kRr?in(^eyU1iDao!-9XD+_9j!_7|q7cU7okwFv5sffR4PC}+s3ImF!+JIjhS;U+dj*>db%+;YewkK6e3yvKJK;uH#4(|0)d*r{+txtGK>As-Ii}Ok`T2!YYf-rf|6U{#wk2eR3VBB@3!Nea3ohZcMe|t1k1QeKiG<Gyp&+~ShRE_6iC|blNioL3p31ztIKpBKU*+j)4t($+vKLXP#o|y!H;l?1?nF?0jsz+M-PaNroyH@!fiTmaS7k&hn?%L3#2Y(ywIDMV;}(N6W1FBjX*{H(E5qotRR~Q<h=v*0A&6K<VyHJB%Bje4iHp>j3Kw=nFMi^D&>lfMR)=^HiN^auji@G$VlT|1dF8w247KaIyrB2e)I?+|I)XE{q_PCX9@Q-VbD0=lYzJrB<{|k*Q`jXJp?)LDUSkqIT~k%$FM<St!xw>^$R}RK>RW<i0?m)-(F{jbVai!B(^zz*cNg>9vkcVeP~#Y=mIpSB!%(z7YOV=pVX9uX2kFRTNQ7)8`4PE%i0eZV3A<o1ddQ?DMU7WTY#KAx9OgWZ2$G3?<-y@_o_YX7h?w+Q5FvZUm=k@koC<n2a%O>(s6ss_cqWaksPqhN?CTK#^P~X)6otxRY?|kRi2#Hi6oH5opP2}agJO6z2o>W<h-g3zW(c4F06+i$K;2Le<**~MhIhGreR0}+Xv}=fu~`b^%<4-sh)zahl1tj8NYL$3IIV`#6XMZDj}fiEas~k7Om*Ba3hEK80Iq-bZGVVykx_9g4`}|Uo7y5wWyG(wb=^qI*8~B&S8GQDK+!G}-7M81o{hn=P@}4*Kww`jYApg%6bjK2Dksj&Nb#Kk1)5K-$ao2*W1*nW)G$Ua=2MGgfZ#U53EtI5A*u^YM(X>3+6tn8g0b8m1DUn5g65n$`=ovcY$LpTxaT*C6{6Z%?{^t$thOeG8j5`fB!YC^Cvs$Ux<9L=_dbdyX(@I7(arf+SfuNOC#d|?R-qvtoCc`3@v1;*^!Gh*a;$Jxi98k>SgIOoXf!)eOd}bDTAH>7hgP%FuH)MN-US?}qewYL%ItHQE{7iHFHgt&2SscESq;7yNkA~Pd{iaR7bb-j<up58A1$TZKQwYh@v6k;YA7P<Dmu@q5pJ@eDkZ|7e{r!Q5Ki9{_Bs?a1|)9Kz1>_GeZw2wWGHp_yL8~(Dk%Cdc7PFs5+*dIx1xhDy{RjVPqZMhj|hQW9l}qUztv*c0RaBv`|TlFKsMl-gfeBV?WtFTj{S926etoMC{zx8u7ZHG)oOqI0+9CsLm`M4xQ0Awf!Q~7uXNEt!do%OP;lylX4`oyM@<VLg)b`jbePdt(ROyEr@wLRd;kVGJ3QUcK$vEMwN6ptPX?Fa0aW7{OERHW>@mOzdQpYmSg+1+3oFsGa<#cCF6b&%)4_{xkaRAt2}&=9zDjuBa5Jirz?+Xpxf05jQW$;*OgD_k*+$0TmIP5!e%CC_Wz{y300ubLys7|Gl3ZN%^pdnMOoYeBUQbx9T(I$&PLML2ZlshC2<VM?E>66L_huC+tLGMbtIF6%K|T?<FcojnX5TnCz?kwvcmU|!b6)Z0q}?$g%Pw#>Y*P612_@oG#lq6Dc=|RpzY?%m-vQt=c;Gr1O<lQXyxr<x&#zwXswY%O^WH`R>kYg_#q-}*K=Bj=%ul9cxgxL`Iw4EJ#0Q>x=0{@q>t~*v+>n(j=td(N^qVC#|9-Nt3M*7)UN&EV^05VgkfzxxljrqpZJj@Z3+6+Uh%q1nX9yZ&$`4RpABEQl+0uR57*VY>&FKp3fhxk-eQkg(@Im5L&^pZRasnOV#@%P^8Uj~=K&B$sPv0QxWnyOL@y5zXkoH8gq+L>eloNE|g$jeL3C%FTXF*5=u@j(6(Cz?$6fF+l9q3ypB&cU7S(T1sn>Ow$Zx}#<;UQ3uPA?qPMi2-Q^reYXCNL&Tkx#5`SiT^d0GP4CDN7}WqX7MaQ4zV6BxvG<wPa$$XqT`1`4V3#Rh#?Nfdv}I1|{I@#~X~g)$n&;3ws(}@`a7bt-ebwjk#8p4^D6L^t(?zWUzf*;DOjMN#Q~ba}Gke<sC|tvJZ_u&!oHqnNfCNPlb!&IGs%NLS$`Gb#9gWf|)zO;pdK4Y4$M+8~0OS43x?Jd(_VU@(G?sQK3Zh@vMB6{6IOWq=OREPT4|>HF&<N+u-IeeLV3KAZo^3o@SosCfh3kn-8dr{$uE%DQ}*K2z8Y-vkacGK_?gs>FiIEEwuVSFf(^=c|>%Yh|b!qz%#eBUJ?d-1ZjFzYKr5U)0_ffo-)BXa9_)R-q|1h6hx%idF}Os49YhV;F>%zZ)DBhwfwp7O>>tG&IN&Y5b)Wsb><DP{$m!G?)I}GDdZ`8ODk#sy@v{$t{yZucmsv6kAP<CkZNq&kYv=Na*n2|mWN)s6KR|&=n5b@kcWX)rFU|Q4Ms!6seXdIt1NZ^-$YeVhVTT~6ZKI~qrc_7#{wZ|)xrys8;w(mWTkU3w_?>F(Msd}#@xxR26p>gEtMBTqacyQ%ilwjvOS+6%0kiEdkZwV77jrXTMB?50_iGRm9&{DCR2ljD^JyvQ<tfq)QF?b9}nbYV{8UGkgU7`%=>#MFb5Vyv4}lgi-E@)SGIL5zM6^n9tNzsimali!7VSM3!|W%%pauA%1cF_AkV`fiWiozsX8exc!OgAFw1PiK1an$P679T#~TWM!>Cx;14o{6`?7t&<}<}8W&o!epH%%1Fo3D?b6hfFn`htYZqcu@=NNfLhVh{|k6^7`3b;tFYELybkAO}KN;z&r`HiTnxo(Y+!UAN`{t-}*9lY=fYemCiIsPRHqqs}++PQRa6@cv-u$8JP^o22!zi0O*#;<@Q@AH=-)!i}6q$z%1D4zib*JWy1=7FPWrR|6o9W|vYZHeGoGBf^S79;UGK>?66ZyTjXc%_tgs$C|^6&(gR7_;UfO47e{Sfsa1%)F@4MvyXvgsrp)jw<n|cv*e(%A)q*${-6}smUkNB`Z_2^G9qF?;RYtwb*!+lz-V1;6>&RvR9<(3zh$JuvuXGiIXtcOa!DRwP-Ue{_QJuEYBVU*guuCtdOY>fE*!Aam=$K)pLJ3v&v-)i?6;S$R?S+X?Dr4kCYgTa~1zn+2RPei$#KXGktBmYHfX0=1RnX4=tc^n1q|kMs@TrO6B{BlvR|<no(O6$%+O<^c|j%2*K9jjb&>EtieYT8CbFNca3&`M7;cXbR*;2z{Jz43<mv%YvPoAgV@skjlgQGJ<u|=Yp|AvF)Uidj$DD1DPKhvUo75LD*{Kx9TO-{2oBSsC4WB(7xse1y=oN0Hab=rxjYrLc?4aXJ8}Eze;BE6;ZN~hrgdh@+Ny^0YX)8kVv6-{Y%-}|0|%>2(L?)3AU0?1sI!n{seQn2CUQ-XB1fbe1nj69!UUQS?Vc0Z`hSJTg-FEV4v#)yrp`-L67ozpi9v+QIQbo@#|LiX>Oq9j;tges;$RcU_t9c7W~7Y9aj5qJQ=>>V`I+X{DA}8+#9O3v72ddA`>k)WR7)%$+yMy}bi4#I$X$<ybO`;f17Sa9VDA&ekx6<#f@3#QkN1`vjx<YUnV+yOM`h<Q9kisdpLkdFl^k%ML&>31+!cJ$Q_&C4`}NpA`Q3>Vi{a!2FCTfi1RX;!^X1GIM!6$7E=UZ2k8DW4?n3({QHR*o<%*+^6w{IKC8Z=@f%q7QU1?RDFW_TcKqNtp))25}!AGd6Cx2y5j(<aP5-ikz6=P)+vc|V-IoYZ?uh1XaFv0}UO((H@U3SEyb{s)CwiH(o>g~{`gv$dm#fG}IuY73`gp(HSa|XdeNBu2Jcs8TGQwxvq@+xejSk_PgmQ4s0D!nHVO`_R0eycT*SwrI=9vG?|L}6>CT*Cc5=m+*dsV*J|9^peoRUEJ4P<rqh`g-x2SEmjX3B-|+0tZ1c-2nuc|E5O=3mt<6xdUELRgN@=9D)%GbDvTs?aEeKSdq@yx*vh_tZZ4m8zYoW)KL!08`Fe%_!0ikG=dezZoPvQ^J_q0H|4wv;3#SqTub$u$}V9FxfoNKwTTwVZkmSst;wWb>|UvEJj?nvQs`7Q;Vs_$16kkP>lE{wH}*G7UlH-vTZ5r%9<lq03l^<ijf(;lVlTxLMW7>94>uq-wnb>BLiO*MTI)NZZupTlY3;lnI|01?s}~N*bp3ywIzLe(v&E54@^tX9>e~9`r!1Ww{Jv1`;wAul*v=Man1BO9FXUP`9@Ni+yaax;D*{TiT4S3nebW(jfl8VQY6x3cA?S8RgHkC#51S}q>T-=rQOo2jN>)S6D@HYRE5OCU9!4k@(JKqNGTSM9%>dHw`9D_401A|i+(6PEgS+Zqg1NZpbT8a1j|A7{iG5_ffRL1YQJ`z!T$)<{RSas2rWBgh|6rvA%Y8kCe@yi}pFO$46_<f`s1-gI*S=kLg>|yvxrm`+(>1+_YSi1`jUu-tiJSYa;#1wm?`j|H{oL2VFGmqSjsJ@n(A(0Y^tOX|haIloLd%yl+WXM-Jlo=SGDd>LSmwk|1tRBu!!0jtR?<eW;!89JX#;!e+v}~U_-Ggyi6@3UJ0Y2mnC0yuNx&HnKi{0FE-m!vpwZu7u$0*q5gc_p+$A&@MxyHGP;S#GzwfDabaFGhhAx^xqY88BqlYf%iHp6^gei}hV1>)HB$_rx=@5ug73CZKwO91hU?v9&^x)Bei?(`=ITQ(+!wyL){Df!9F>2}Zb-%mku<IT^Q!4Ccp*&u;^<7?syQg4Vy%I@LAvXV2CY?fhMIde00ff=9u1X#GXql8?=s)hGFt8UoD@3P}s%9%&2UZM^ifTrw99jo{T*1L9{sdbTJ%ykR1<yrg{#pT&!zD9bb5VJII3Vmh1C8BWFiu}iu`*?3YbG)AKRH>@2)aYxPR7j5mE|(6)};&w&+wkPhU7Fs7BSJ6(K0i!B)n)PG?#-zjS4jmv}gt3oP%?xxS`-DX_n-=_G$tKJ=UTtrrX~W^eTzdvldKVsYs*eRQZOWuPCNxz@Ef<zGlGUfi1Fr<s-_j{Sjyzz*K|$Z|M8I)Og!AzzHTK#350HX*Vh0V4aF;TvV9@cRJ47fUWoZdk$8m;>e?g{V}olK>-8`V6Q?T8eZO6vOI5I_9a|9TIOFtKGs{M29`mp!It(4BEa(mMc9&)cAx8#D&)LFzWn=>3U{Qv2QmT#74ZH=-?c9@J$skb(xAf50Qe@H%H}}4Im!O$@hned(4luX=mdT!$PosIp!NjV>Uk&wSnG?T^WRJ;Oxc(!Fs#`TkiNrb?f;#f$O0Syy~LkPR$?~=pM2&t_GyVaMAi7&{k53a4N~#$uqsxCvu7#eeoiN-cS4r;Ee#)0ZdHlsS%?njz?^ClvyG6cm5qlEKBdxisX!aBzIB-We@=YAcX+-XCSr;H!*WR4L5$&tseofBlr3D~ayB{0AGdbcl*X|FofZq`UG_t627H17)h9Ew$?l$Mw%|B^4ztt8_5-{1P5~)?KpNIl_k`T?Nps!;JPuu`87Mr5qNB#Cec+((6doNqjYi-%ALU+0XQumO!4no&qMiM*@+vZ1b*}X=&~>3uimKq#)C-ViZMx@f;O_#<Jmk>)x%=)u*~q;O)lkPhaWGD9*0>%B7jHf!5ap+`<m1=YPn4%XLQdZYKOyG+bWrWcP6F^~wG{v(!r6a_EmD%8ylUY9iL(GYm^m+WF7@z#u@l7N9Ps+^E$p#zycv>|r7+{Y1PgVPWpBVM3K0wBoq!p0fO6JeCDg|wgB>p*y7(1g#thOC%hIb^0N~*pP?J)^gDyGw0tHBh!ojZ@0LB5&qp*5{%z40(9j`yj6-`<+6aY9oKeNP3o6F_eF{PJ>tSpr*jVDDLju1}a*$`H8pGvi#mIn`+6&KSQ^z_la*lHzN9uori7yd^BrNfQGY>KI)?o3I+*+=KE8`~~rJ#T3~*$Z&GM~G7H{0xgtaTkN--(U@h^+>~#JL;%DHofcNIcI!#PAORp-M0cY@=-3iArl61CEFl$fX}-$8Mu?*Et!H?z}4sEJ@Y;9E=UWYE^X2y{mj4gNe%TXq9TZL6bbT32uu9gk*Eb$$dgRg??Kl{M)m!Nm*^+4O@#@`y}^ji0eVZk{wsg^hlV%|@>9vhJqCGm{XxjGkv+0M#LkDScIKf^#j!w3IRK#)uA7;1fR<X~)6zY{x%i9Xu0=z%3&9(x)CBWJnJ-dTN(E4tsw6&~-%+>fU{z&_!nwuij)Rl*T6j;M`0U>QZH;0b5kbqRBEKQ$#b(E(f&(zu1|@T0AMd|xg8~~Hb=e{X+SD0vi_Wq(|2*&DfAdf<!Dv-W)9iOm{!RwopemGYXz$`R9}hqk;We^VGd2N5np<>B0$<Wif1~ANBX?SDy{0aaQ+IGg|LO!vt62O^$2V;bSD=R$zulf-nEbwP^x{uOd$b<2(*vV&#T04A2q(uMJ+Ec8;YL&oyk>N(KY$)}FxL)+wDsDJ-(!wCTZZUPdqcVES~S4Hds$bl)2&w##0fi4!X_{+5_b#4O<D%gu=TiK?-ycdz^u}k`g{=p9i|SX^X&_!4Cxezww26vsg_2JAoGa+{Q8aN&^jXs)H|VHn4wGXjw#6YW(2@l_&daSjF6RV<JG$UwXQ6P_ywX_6M)JMz<SOE-7dJ0ZpN+CXvvV?$zDF%*+ES4$vQ#Hhcod|M&w*DG5sIHw?~<#Gyjz&u`H|T2T<oi*P3bW!?eK}P*(l*C>(t-4t|zV=80lV%4Q|nkMu!jhotO%2+j;E{aqbQ<EFrYeWhvKCcEns^=*qvnj4^(Sv<O_J=P?zvPn`TYy^1eb+A)_%#Z)>>|YoxP}9f1Bx*;JrSKtwk%_5sZ=$UP)ZV5oD~v$umi<nkRIZ?6Nq^NIU;@7!gSla`+5!%$djOwdQnfE=3`E4V2DliAgUvC9{w+))s@Ug{)R$DrtP;gAM})U$=@FVRERGH3?-PhdqD_)mUCWGJzUcco6lWT)1#g8NgVEu7mMJa#?}5p*SFH$0_H5?x;ilyRm8<PmdN2T>9U&x0<q>{-rE<IogfG&=$6I`){RU3Mi%t=-Nsy`RL_oeg7PiV|Sp^=91gRLb0r97KY(U()xk^+}2?&VWOLW`(vLdaN6J_^MifPX-Or7@>3=yM^%TKIC&7q&@$f%fQ@_?!S5p>VE@J*WkJldF;4)Uj|H;-rRc5-=MuEbTEWqIYjsT8tTzF@R5_=eUeqJ#8BycZ%QUkSnw@$fAp>g>lZxb!c|D|mN!`dY=umM~8}Nxhj7r!Ne?#Hl(9Ukbe|2wB?JD#9!%|BlFdar&ldku@8o!J2xm2YpzQ!!hyj+-we(<ewq%{Q<Vpy9O`s_+E<(7=38%00nFXb^AeAub~Wf+SP-`=z6Rc`R;bfHeZAU`4a&beQ}+;yRg{ax@~%*l>8#x2}|4-e{I3Q+IuXGVf(PI3bOcy?mQQc7?<pAV*XVUTf*H&>Gv5FwqfN4Asq7*V`_8_#p80F_drgsO!8`IO7Pp-eJqa<-Q#73>#mv2YG^})zgn-yZe&>*R1F8LV?@qb<eBTl^4?@7CP9`-t(d~?!1&~$#rYA7sp5dEOHLKo=#MBPBf@a&r<M?2ml*{Z&}ZhTRlr@Ji7z<j(Bqtm40@=W!UC5nYZ3JNfSbqpmaa21$&6FA<xfQ`IQ7g<x-`{bA}FnznqCY>T_2y2dDzq)`t;a+U!P9cBf@lzZH&Jx?Lua-dP=$*Ai^V*z0$#U{v$n{tVBA#%F9Q(vSJ4$Cj=YTlX{v4q+T6^u)@1|r^BYNQo>057r&H_T1nNIw{ZwkcZ*jtl2@<hn&_Q5!CB1Z6w7_0!uK;!ji9%KShqqgCW2Pj0R40r?AI=q>6pzQ%R!|VnkyA^*4L-vDD1N7Qjq}7cchqk@=svWA-CKH55x`~GPo5D@^c8}cO3Ws9vGFS-+v3?D5DEx<uB}cnX*W?dyBT7X~F!$D2ql!s@2xqd8ik8NTdwyj%;%KaPqb>({6)($FA<^mLQ5A5nq$4Alu%Dl2)}^1}yp7)wu}QciCq@vLl>&)b%PW84{Pt8Ja;|^5SQ?mHS0r>G$b`TY@1;R{WLYdj_*s=(vSv@D@j|M!`NEa3;+8Si`s;C7CtzJiiQhzgXOeKoOE$Py8CyRp7^6n)ALi(dFqBKU9}Dcj#su7qNsYp9v;x5EcdxIgE^A1p-C(;JJ>vMF{)pDN6<~fylauErBS5-3a62R)HMNrmGP#sUfpmVsp*WQXqGOS$(VJ>aETwmk8f{$VEGK&=WqQ4W4a_?~8>J+$;rEphmChkr}|@m<8&`9UTo9hDL%YMf4@IamJH9iEXREP=rX*yDt%2(7|F-i?xeg;ZjV)<d~rskRn(R#6SfxGL&JpQi1pK-@(HgcRyxsiI6Cr%Xp}k4t3bb9j?#9PC9$=_U0qLN;h?fCBdj$xpTheb1(6OXMz9`XdUg^62cP|dDE4(^}NYWR*CfUv9zPkt`?P%D_M`em>#u9t~Ug%g}5&fN?q2p0V(9Aua0{8iDQ<}>Z5IXxI2nx@tbLP{EXnAR}9b+)IXcxvnJgE2`N3=NsIaplyL8$jY$r#L~j*QvrhY91dOt72+I_DWy*}Hya7Qie*#3r0jzE4b;y5lL(sQT^_GCL9y(2H#K#r45q``0*9L)5U!8om(L>_sQ0>J1j9vi4-8N~6(Jt=?`~0c6BiPvFQ+Jz7W8V>B8cJzW_BOcT^6!6Ut_YkWqPq_aF@h!MwV*-YN=9wI6-y?>cqmZF66j*#X5Lt;+!`qo5T@_df`FVG{ANejf8Hc%(_Nn}g@CIGB>Aa1n=pHN*a%&fVe>M9vPWMn$OX_&Jm9)!nFEvRWvRi>1U@*Ldn#c!NtFWFF$LZqINI2Rpp;klqDHXstKwoQJM>>oZ1;$PT}~yk&crTjQg(BTICMB>P4Ii^B6D;2caTCuO;c4TOiI?giauh#X_)jRz_XjpoDcnFV~ztM=wmj4>dHjY-lc7{ps3dc^@UV+@-5TavA+#VEZ>XZW234Q%KGOuFSx}<yJ`B4n_>Rq0@OPxy^XIMF#T6jmrJH4Sf#5wzD31!y{ReY1+2A4g5sCDC|j4?1BKI)>`fGn$i4jtfhrAxaHg!$@+T3%lrr3j8)&PWOOfO>-^{cvkV%veT8?)VkG7~^ki%hX>w<zD{IPA((t~kVZEX<&TMqwdJFmM4VQYbY-MX!=IuQo>H-)kdPE9g@0J~uZl$$mW9``rctwk2jlm|SK3f76LhSn92n&ek0hpRB}H}%RYvD<UXl|Op@-u3Z$4;T_AaV)rNYWoRS%=hH1Ik!Deewp~`%tfaGt61!0VyYMd<Xd#-;ILnJaLVTrRZx;J#`!&fGFo13&OWz^K|2fD5I$&+IuOLX<Tw%D)2%mDZSbBezE5owux-@NL<D(g&Y>V~&<gAWwY19jqcYO9iw2Hz&TY41s20ILZMch7b;{)j3Mv44L6onY*7;M;>P|&c_wJfeeR~8EB0nef`tx&1MkVs+@^97*QYJD}SgIC0W7(c8x7LBm&7(-p|JBx1nUz4e&SrOCO5ww(CjI18A$*q4RPmJ5D9Te914;p@FkKq*q}vTUX`7ZLw)f{5!j&6J_&$7DUYBL*;K^Jd`nxQS-%+KYgHES3^W$aQS=&5`MeRa;e^DhxS;$g#WeL=W4z%6TPjG&1c7{-v4;u>e8~-vVF6l$xR?P}5uh<*kPR)fQ%9F~n2({+u^u^?UuUCBw0g1#q05erh`4r5%5Nn+~(xB}m@Q)BQx0iE*#;)E^@QY9!*+U5>{s!WdSwx_?cDIE0bCL3wvPkWMci^;H@7pZP3gR(m%pTO#Kri%`abmT2@Z2ObwKhtV@De4t<9JB6&EY8+51|D@Nwo>NC8+C1q(edAZ~nK#3?(}N)M5r4l><sHr8GnEPKMM0tf|Yqoae?{ef+U>DNlnI_CU5|+Y@bw2kc>`05Pziu7UXA1o@|-aLQOnDN{-^C4DK=-p06>^$fh2ti0y}E(2!+zgs~&=uXw)|8vv#?GM89?um+x38l0n>A8O_gR|xQ`)TvzXJys@?^yc_R~7Z!#hV$g-Ro4_F+cA1)T!IgTj!3Q?!x_j&)4_VR!&vlm{qs@WGA}_@j#=|XrL+kIqX1Wbho7$oBY3c7Z?g0INGSlMl4)-i{NksXIW4|6gLTB7R*BU?5V%!+WD`(zSkNj?9xStE2l4)NPQU;z4x{wm6;yDt>J#_b4M^HGSh2y@0wZLuKf03(QT}2$^ULv5AU|+Yricr2n)p^8bm-mR4ecD^4E91uU{ulw@3jZpT&``(&qCxHOBb8+>l9#y5MMLaknuYNP};vNn?o_Gzvzh(L@b|hRl>2TA6iY<=*<fRkzODwr;3Rce^ovdx!ua^37Sj1y!43X3$%1pRytsLRI8caRHH&x<HqeR7RvO{S>63mZ(fI{AN)%MlmxBRo*z7vFheCRO`$dTWOOMzRNc14k@#_UO=j8wu&~3vw1MgCR&KHRw>_;4dwzADfCy_bfz#&26|5$L(li@=ikl=5(DD_0|NttVsmq&BAsv&qTkVih&T67T|cIP00`{yp_s5pR3<nyq;PKnTAajJoN}>&ESG~L*`|(;ym!i`i6U~rL%Me84ZbV8SJ<FBbF=?D#|<5SGwg?LyY)5aefpfcLD%-dhj4k_cN=u~P@CJI+iuRkH`2fRVE;S!_wKx~of$4aTz7~6)_eIOyL0YfKmYf2_UC&4y>H9jn48n*cFd9Y2ivx``mMk9eLL6CwZ4Ac&BwY>)&G@kX9TwX*53IqLwAn#{ae_L-}S3QedqnXu6_Aw_v_Z&X<Kf-o7Wz6_ptqS--B=WA3B8nx;1bAp0n<=w_j#;{+jdZvfE~DhOMD<O}lrwL1*V+)8}9K%>V7Ko9lmTzx&|(JMQPyySKNUz45kl>mBKJuYGrO@EvTe^}qkW_TM1v_OJayb-V!&FhV$hcpf7Vz`+DK<wW&$ENo(8$*_>|Eb^?*vxH)KEPR>949pw*#+Len_kdp=D1=tNsLR4=(1|5uk{}UG#fEL504N2y#*9R!2_OtNLX*u-<q>16Ip;`%;`@r+A$?}OVTqK3VwxB?6oXkvUfY|D8yP5O7d$mZO#Td@4iJG55TO8*gRB5Uyr2Pvw^T1RK1c@?io)Om*3nJ}(&<bb6QcTDOGQ)`W{H3v6%`g1sgzPaUD$<DQc)(7!xAlg6p$7wlMpt}AO{E$69(|$K#`W5AaYzeDnxM54iC_x3i($BF_sGsB%#>D9o$h*0+Bc*P=G@O6f+QI8#AbF8Bvkc4@Jy~m|0G4%e-0Sfr8$>IbGOz6|m{PuDLB#0Z~L$EIVZvK^;h@O%Dr&#s=K+babMJI~1ePTxFrfI6;g9VA(d9C4z#A?XLGd1-F}17+&7j-S3|8<!gtU&YbVnwQp^^`Mc-VZ}&ZC$PV8!)CS!?KZfp_e|vSx{rvs+>#nF2=+2zqjg?iqX4kKkn?I*_y)C4mK>`8XZtC+pb9)W)c7)ryGH=Z5&nY)SDx*S%J8petb-L-j4KAy5yb~;d&W~BQJ!R<Dw=vy^tF1xR=iIOVgAcu5_fk;a5ASmGcMSf!20uR=+pe_+8&^m`B;wBQsp?aQ{~%DHBn0>SRG0*_=5}tC|D-w{HBA(3aZEZ<hh=osvbC^`24^nHh#3;!-1}N9m*3i#=H16@;5;}l+V%Lfrp}q~@?k3TyKinvE!~c#vjORBD0Pi(JXcmnq-hYLRBM_Aw?@GZi=`}}W@eXxq<AHOavk$GW@%xOoCss7<)pUg!mUz{Z3HQ$)Go6!`#$?)PQrJNq@ATvUsPAo^Lp#6i|DEIvb%P3dtY7pB(~t!`Wt`a2M7^fgv`V$#*HgC*lxGsqw)zoyV+IMH5V%?531`(_uSYv2KDCmtzEajYb-exK69pPBz(==Hpj1lk)R7FhX@onM3`_vMM8uMk&e(L#wL9;2^2Ow$D-2qhY+d2W5yH}tB6t=Wd$~7RovEl18IREsxXx{&fvo0p)4$nVKDJ0%HoqrGQ|r_THIPF>N#6^q25|frLrmcV8u`=#7P?ePqY^lNspGOZb(NpfflOwvSgM^)OzeW+x2{wv?w357C$dD5=#cM+zhU^8g3*hXGo%^PHm~qH(!(JO1muYe<}B_N#Z4Kuv@{^mnfW8cf_i2HPuovs9b5us05^xS0|5YVPw{n!N7R_=Gxr1Qk3s=wMo593$v(UNYbpQN2$J-^6~Mcs*5lhBn}OZqQ;byX!_Mrnp8a}+SH^}SD2H>Nkb!AE|-|$!Ub)yGr?2^Vw4M%fmjd_DkC>zT)U~+q}3@m57qIgTggv6mrL(v11-;n#L}jr9hK(sQB^mI3OA-chPbgI5jQ%ZW_SCn%KwR-2V4{8!ogE2DnY?NZd^#js8%))L`f8`l4O{0DmckeN>e#Kp2bm?bU8OksaT$zq)zl)vcsLvHql0HqJ)Yt;Ge_{jf+$l5gHZ3NMQg@#>51~bJ0&srA~QCoG(c|n#AeWtVz0o*)L_0Xj^R}(JT(bNDwwa8w|5B7n*Tf5=nJinyBGI(nxS(GnC!VX*U(qF_D&s#*a=KO|)1n8l~)z$U=$IPV7Nx&iMIEaX)I~rJ!Gtvp5#0f?+DMB1)13f!4Gr)M`>pDM6mJZ~+l75|UCSuiR8BRl`M9D3yFHF~oX2%aOFhDxC_%BWhGb<^r*v=!sD~88K8)6)I#Z>2ZZ6F)e9nA{-R7mZwsYB%;Fw1{hdi0R@Swbkk@!Qlq;)92!J8beLKUhfK9d6ez&J0?nk56nyf7ftRy96P(qVfHWF?nookD$uxN?>XOM+yyHcwiibks&hk_`m1uc#bsEM>3z=ah5~pH9qe)HFWHOHmr6RGQ;#8SPOiXwt)?$`)N?y~1N;qNRSfHp{0w{7kmLkcbF=0VNBQG>08d;GQ2!&O|_$C~rO;WAs$cj%YjznoJjm*T1hH|9n@hHvPX|k}KHDNF^m|{vRNszEM5(y13<myi(NRV)WOgd#HBPDYsUJ1K!G>MTWk0+;$M$&LnX(XC8;bbJ4bs_cRq{%6h$p)p7oy=+w<3cV}GD(rBX)|TSXC+8C$>yV(AH^Vjaw6jKv1Duzk;*y-7w|v`7$nu%1Cabc>_ph{dtiYFf``9;;4s2_=nOnNbbwGnd2Jm)c<`;+p&$H#+dxOfVxow^uKj^NJOq9R&~g!>HTVA_IA|BZ_<a$WzXKT>l?c5K{Lr9-@XrB0um#=$hXNsVc<uq_q2X}W1q5$Y2Tdcq_5*DV(1*uQ9aJOm&w*pOz-3~B!vPh*h+qT}l>o$Z+cgeE60-9$2Ot_q*BICdy!1$Jq|TD6S7fHM;v^&4T^Ug1PEy|q^~Zx!m`O=YHjB~3vB5MDjb>8W08t)lS=3nab{mvx<HcZ}L{n}d4l;>J6eZ@5`I3;DEs52jpmc|6m>5MZOG+|Z6MM*sJxty#wknB1Jd$xNDAgbzS_EdjvDJ_*n^Yu%L1GXPI$<IrFJMDj&Aof*&2PDx^BV*rKmqoMpGu{|DpPJyTr#tR!xJeuNqKgZmXGD4pqK&5OeQ`k56Z#`oy?1RKtw{e7E#Uw^gDD`?|tOc%$T1LCP;X6+O;}kEWB(<Iz<b!O#Nsb84P(SZI|CTLK7fFV!z1+7G%(?kZRC2<mbzZ*(Gp@EMTx4L<qnD0yuyGAP{8zKNwt<WB%skKz^Q8U=El9*tU(0W{ur0{$^dJw43GWCuSa*=15*Z>)!I4n<~3x>17H%EJRe;<J0^YgzVjNYj<n!2*f*a$f=esBq71KSyFG?O)RYPE$MtzjF6{_sX9q|e!6b!jj7lkuDkyih{Fx|H)iIp1sQ#0h*0X~q9CPEghL{SqFy4yMvu-CFo_I^0o}T-$|uzw1zxz|8q`uGrBqUi>Z~otN~Nv)H3~IwqIsryXZuQ>Ht0>*;?U)C(Ztqk1IddF7ZDqYb+!v*DH06IrZ%aqTq=ROLCVwd$V#Qs94AYux>(uBd=iSP^YQV-j_k;tTrL+%1!O@IqBT*L1_gO8kBp73sF-xz<wjeJ8;D^bjl<*FSSzR4$v}$Cl1m1WCxfUHn=?Q%_3`8<%CjV$jHvPvMZ6L>6g3nsdT?139~Kr5i-;jwsMnynL1846rvg>AE09_p8_$)Bs>CRPi-8~sqim>4s7$49sg_K6H%Y^Zg4QkwbV<YdRgU~?^-l7!j1*7M1&5<D8%(&;_l1>9V#oui4yXh-YQ7Ty5C9WV0305Vi31XOIGQFQ5a;n8<iST2PK|{rQc6sm0wN5AC_scE00sbHKrqk%0Ow+7<n`)@e*8r#8`G5f+DYN%3a&_0h+d*)F$Y<ZGZ&wYIau3iJSrZzAj*>)yE>)5<N&;iaayat>rW2Z!)2n6@+Ht*oy+j`)mp7!U8hD!oQ~Cxa%d>0n*HixA;Gh_QT!fmK*(`3<ssljk>Dwi)WHYlC<Wv?E<GxfVHM$?%n=c<ed#4^JiY<@hvXV5q!LM|V+!v&WJUvuwkcmoR~NZ)0_Y+7pNmNgbt?|%5eS38<CWKxC;^d!KeY7&aP2N<kJbr}uao~yMuK}XXhjDu9}#0L`TcYT46Xs?Owx2|NCD$=@A2jz0)*8TdrX*HE5jGXts#M|;xG%;rv;^fSD4xn($x)TYl8Ki(aZbJf<EA%kvk><+4XGDENen(s_jbe6xUGbGRqVThXL3-VHAv!KY7SRmR`31=}AC7@g06n&4mCO%FEZvJfZcGN^cBSHNa%abw*%3t?3F$mz^LxU_yUk|KP38RFn12^iZx<c;HeC1Vfx{mM5M|=zCuOb~ioQxUVV=mGU@hmGct-zSm6<#8CF}>L}Zd#K?QdT=q6f#@I@9dBHi>KR<t5pHb-IxWC@BU0MkwQ#HM46&x^o)3-NdQwK~}f08OtiaO0xV|jX$0{{lt0U3F1M_%TgSTA;TzZRz#V>7ilPrI35kQa|xq<Ah0Y?RU)eyYM6yR7W|xbpkTwGxl)V38!q+JH+z#r%F5c4!zyU|>M_tr0{0ZkMe+Pwovk1lJPQE@xR|ZlMN*q>Z|!Zv*WZ*JsDvM_8NcOTDOd%PqmaR{2}R^aLl<_+WMd5XnwwfwJY}S&+CZDXj1Rww)?HOU96}dxVAKClps>&KbOtAL|#AO<Sr7T>)4%Y<^FZgW*}DJdbTNtQ!z*pnN1w6fi+wSy6uidf#dzC86>$vCo=2)S!;`<;5cZvt)y{inwT<hN9oaDx8V7&=nd^3YPHtPBB+qQ>cMR33HmSQLDa!zKOyF;slw?Dvd@7_8e$A04bxa@nb39`{gdPchtN3!Bi9PUw|A-e&p+gX11XG0Fsu51EqOy*&Tppla4z53B?o2^QhR4Y1@k{!k+X4AWkXu(vSOns7~3QTE3}jSLg6fOA4Qy!2%pO!rf!Zl#@ru8@%fTz&@QVn|!3~F{dLnCW&!+Ehy-Bv4%M{T&~itRVvJb<d63xZEDmHXerGk!bk{*P2p5B<%)2}aY45hz12RRmZwHaRBO3zIH$E_!&*1oQ?W1p@lYBURE*?+4lVxf>U=&x?qE>&0OH2%9#g#~^gNA4vpQ9S@mYl08z(-}OP7{l(1A6=;>+vaPckt&zkxk#wC>O2#-pZ(yzwxYI7IxPV=Yw2UYJn);Qk@mHEexkgmy*R^_nSi6ivY1)J8f=q#jj6`%=i8*vlmxgWBFARX4d5D1B1gWC*1rKT=65ny?7L+5;@HfPr&i4uVfnbm($sZ-fJC5cPn>00+|zrfm(lYV3}G^qhcVfK!P8Pjp;bMo9-dvk6!?Ba&Fv&d*bzQFUjgG;^vc_~y{$iI@Q{PY4??3GPQBcR0mcWCxZ7zwOr{5Zsxt&q`Rzp@Mk<1}z-g^4Y_OIdsMMr0l((y#>SCmY6STyabh)#lkm$T2T}DmC|a|#G<QO*ohyaA|y9E3{+tGnP}$29Et^F)HQ}Zw2-!9P~qBPi}cPq;=zVp?`Bc!Dqg`C#TfKU+u++#SI!wl*5t-->_<XS9Mb?#3SY%pJsIsR;Y*41t-EdluTniIds%slSb&?v{d{+u&?YOeWTr)p4sm1K7f>dGPZj^P)hW}%b43vtPK*!+eBDtE`2T?-CIJ64hi3uzr*diIEOhFe5cP(wgtI6)#rb*PZXPMR$U7746A3e$n-l4n(9wk$gQ%??{P6m<Tf3}FSLFeGH&~f!@u-~B3c_DZs&8ZlX9S3@1d*he%fBp&0#G*v)J<*`1I!rbD`^rJGL(Q@svN$P08y3En%Wot{)~#Rs0vwkY{h^xEohT98|ibso^JKji_{p^%9Zf+8IdMYV8ymi7>a(wj&qL??e07AeHzLvn~ulIb*2U-x=eByn1PLX#At1pOb@ZB9L1afTgXT1^J<8@%-&UG)NrU)<cv`3^wF;upU07aXA`53%e9@i!7y3&sVXH4vyuKQ#^X^Wl`Jq3smFI$9q|0S`xxL%hFK)}7ncmCmn8_MS6m+iAX;4tR!UKnc)#^J&9(C~>j(WL&p+>&U|YCf*3Ld$6VR-Fi1G^La2p3y)>U8vAn*J)9ZB8M{YLk%iEpo2+MDxilJmN0RZiY*#`5KImo{Qikt1t0t|vN9lef`9V-Z9=8&1df`FYxgd$UhdAP}qd^$Yr;{I#Rp?E`ruI70I-XBPVcwU^MGLXE*{q!TgKI2DU_^wzqJQzj=7Mx;-BrFAAySoyf39-y&ZmCB9m4$iX$w(VxoXHg?l1Xd%#e_VZYFfMZ43>!k+-1dS9_8$(QK-7umTPyhVyZ{ME@^6x`1%+xV3alT>I+0Dxqedn6>H+*xb@zpdx*xtU^uTofXkSsF*B~xh0q45}-pfq!;vYcHvYVUE;e)xPY#yI-JG;ho2XpOg#Kd8c&OPYi1%?SRMe11vJ;(R7zAJrCU$LTzhm_KV%2gMWYk9->xFx8?<iK9HwQj|>bUi9ZUW$sy3CTuOR<L|D@xc2e%Q~ljkO!ni`jIXfZQ-@k1=8k6lhuXEx&Us%YqJm>%N+Q0;<G>JAI2J?)b$(Dj4Xf)^iemWd+H(>L(w8Zt2hsM!N`IvUJ28p$Lp}i9CU1Aar1`B16scHRq{rTlXzWXu3L6KxRj&E2y%I<*`Q{_wsigjvwX~?GwA;mx`~aAuS49I*VLi~3vLxw)54oFWHtV-Le*rC8i0;x`K}cwGZ!t7VYW(WTpkzRk+miJa|BUe!-(3*xMMOvYakS#QploMdj}^KJBG-6B;-$>-U+g+qpLNPBZ>JA7PEn30KflamoGSlut29f=Uc#~TVq!dpya<h&Plfhd$#M=0iZSP6xx>Pu^j(fL95OfrH_m7&K**OzydxjAioW;ke<qv4<9rP<xvfvNt<nV3>EVPQKCd;iJCtKMB8XMJ)o8}bUP>!p_uA4vwnNFHY*qD&I^c%0t&n?gx6JSbh)#n_wbEW3dz{qP$(3XlzT33qS7-7l^!@E!BOpFUvku-5)xF2*Z1?4G^BVa(s@=dD;3{@nMbx(gwpp@D^p3opEh=KcD#==3vp<pv<X`;%!PCf#u#0|PEO|*c4~ysaVxI*P8>5<G9O50CHnc|f{WZ5+9K!47&1(pP8(Au1I&VD6SnM<V=dd_6Fp<a{e6d=L%>q=ULVJKcCj{M9xkw3+>)Dm`c~O+Z_6feHOWidz7yS4Bh~txju9`?l%MeN+v*gt!a{n$5ukW+nDSlgfvv6)_{$SacI)!i1EqZ$VCuB#g1_K$*CB55TnTeWageaYc@_EGa`yIagV_pOu5$VqvSXI<4YpHZkDT%~d~j>~XGUs#$~jJM|4nh@j1*L+4F1z6n^d(C&fc(Ax4bIH7|j!Jeh%>taq5#0h|(B$sz-3Sn#C_mrm^Y$Yg5TDpAAZ#c+VkOyYCe6H`1U{DMrf{e4vy0{UQ7`JNYhf0@2C$mY^ETrB0@Xz>A0wSZQ&R`gkFR5gH&qWUN@&hH#=&cu*Hy=SP|A?KxE5mdvbFD*`NZ%Tu&x9aAHWdq%}R0uSiUM88J`S)&%u?YLM~TkJvb&@Tzb9}$MU7ZRWjmCXbm2!Ws9E>1v|F45Hl^~kW2$yXBgZ`b`Z*BL<Dc53!Kr7Unw-2>*Ii~68JE5s2N(iI^a#rr%D+JS6zBd15P=wr@g?~)TydEw0k_=5mkC;<t}#?PFb6u;c}Vv72haEsf3XEMCD1q;ieq2xy<_xjwn1b?Quf14twMm=JXd=fPH2t`pFugvw!Hy|2g-WJUA;s+0N!eMVhMXSI;;R755Qb_%{uw-(}LF81YM+2x}eXG?DWq$c~9w@?bm{+65?{Ey))^7Rwg8APcjKzdy6_whn8qfmh?=vpd>O*}AQ<%Z=GMI{51jQSL&4g%K*3<?8iG#(VOb_|E(N2)m414*>DO%S%Qa6n;=?yDD?alY8<!nx4zaS;N5tnXk&<w~s^vw;a;lhMEd$0(UA3QG3>xUb|*bdvMuapCU8IG^LQn7LwhM`!AtDy60zIoHKMBl{*s73SVjbSW$THHuVm4du0vnL$Hbfthvsn^6Cb(jj-<#ka&g$pb>DjMi`dG5RUHQP>o!@r<v_OEG;|4nJqt`t2Z?-$)kFkaOsR`@Vj>9J6PIH^hHF%OQi@Cw}qEX&5G@HLaS<e?KDw1jKXmtHft_yWQC$Naj%RWQbG)U8{Mc|3_TjwjL$bj+66GgVg_5Wu5a)zPVGE$Q^XZy4*$8-(@;7d=-4TSitzz7=t<TqeWZl%D-DqTH_E>e+?jkxX|I;z&y`en4}5H~sZYU5XmKby@0|0?D>!`KZ2IVV=NvwR&w(qIkzl_d)I@V#Mrh_K-0}FdyGYoFkYC%d2&?nbDPehqWF&1AZiY(32K(Vzu`dx&9r&gW_o?`XVj2L@^SOf*rztm<;`a$k^81y*I@8bJJ+sWdOeZ4NIf5T`<sV*&e$g9N+0c%X6m><|(WD#YLdaWgylsZ;VBFhPywu$(zZXo4Pi*X?&ZeI(aioQ}W4ZL6qMgu>0^HsL&>EZ{&Dr$21*<T0!xAHcdT3{Ivm5>Ao|4{P_z?sblHWi1vD+<uhf?EEid-e0(E<OJceJu6APa7(PtN4k)*4sGLw+H6b0j!4XtBDp#E(&t>Dxz(uVma*L+GDUT`VEIhE+YBCzCb%d88YD0DV9<C;wcsC`)B&c2SNQN#%Cv+n;CQtQvNL*k{-L3e6-kX*zqOS8r+u6uRafBegP8{y9Ht1fmLu9HI3B~=kgK<L^E*MO5BJ#ssk2~S3d+3ezWl2%rTPeF8OpO*PaW=(gA=bbkh09U1)jA3(ZQSs(mze$|JFkIyJh|M#DZZs)*$_5?vhl3T-)0v*p_Of>T_JwpIB2Nk@niad@j)$2zpmr&gC0YfyVQj!=><U&Z1FH+iFV-A5>_{pN<o6!%v)M#CevJaJ+)wV{VxpgL1K7i)QrPT7hTDK{M#e&RDh;tCirjOtcb+aQU>_oN^s19qDG*7OEb5Un>IpVvT3QIJ0c(|DU$4iafmplX*>&9pp&erCF}NG8u|fZBoQE9QE#>j0*Unz4>NGPKkbAFAtezuGfq(B8XEXm0Pe^YsvVBKd9w~CJ`}{s$duw5($G<WIqIrYQH1&Bk|_ow#YUlJn}>90^K$`%K{;C2X1|Js5~zgmRhy`WOu`TZ1B)tKSTb$MB9k6N;q+A=S##~--`ymYCF7j!?^NGT$8J%pvG6h5vP2zFPs2F?=?SP$cZF6=U|nSP+h!pXuq0Grd})2CWF#nS{Ybsd)s<y+14fjfrj;4qQqXE(wiE7!Sk*B-Oj#|_ST9V*uXA@yUP?|Jf*p8ZU)VmMYUFx{5l)aHBJ*Pg#!B!%)6GC9rVdqjTa!FiYIlutrrt^<ONW)0!vR^|D4?NE;<_9S=|;?wp@klTCgTSKm4&I)Kb-txm&Jm<^2H@HI^3P!M`Iz2O7W03qZOg4QpdIeP`Y7~^n=s7+a)?|O!5pDV-Jq3m581h1iMc+LU#o2VY$#`Be4;9z@D!_qtCAR;3KA|KtBL|K_Z8%ffcBMwCtJ`EH*7#G>fPJ&-}uMN%mUjr}$NpyJseqRe>Po`seNZgAu{;ixGQ{GN+tfV?kGnClwITAn4hd(y9DIm}eDbTyRV_2Q<eJ+<|zK2*Y%dwv}&kfD?Q!JZ*=!#$$M@2n&n`K|Mf{=cXaciUer45rvwZZKJ%6@x-k|ibVF1yLH*t1w#O#Q}EKQjglZWxA$5=7!t@>ZwPmH^gnE>KtJp~)EKik3<R&=#$kudEgPp8@?CjTU#B$O->nnP7uAAB&5jJ-rgyh9)B<%PSj))6vmEUfymS;=e>Ybrt2{iha5r2)@dV{oOHpD+7x_ogp$r4nlDTE${dc+pJ)uR4J2OWv;P8nY!J}Vu?pl0GU&FTW`xW*ad%`tGR+`RZ#8BP$Q%~ZKdT5u)m4MW=>B!zAY;$e<m4x<D(JpDSQ*C!7OK?2r)=`cfV^aD<*Pp<2%Nh_!tz{X9qPcjTowc1ilq$dEoNTFsNM8LWg+SEQ?Xh$=7@BbY?@ecwg02u@DHtWR+v`HK6IgS;ZuIc8c|ctihw$U4lV`GGH%fqZ32;Fo$WzQX8zq1j8+CNGWW{Lh?$o{~H<Sg<6ezs_MKOB=x4~tMPyy6WmSHnG5a?o97f}5oi#2+)ip_&Sl<LMPkeq;Sk9087#RS%1L_28C)eCBGPxCy0uE-~CipO58k{d7%*wF0(ZF`F|DLt&y%un=8INFb8`G-yGl(7VH0FeH2p}~W$Ila&Fa&<-X{J_}$A_r9qfHn}MR49{!9_V+wrtXmVL(QNn2a+1o#6NTi7f6lWYn_>$s@S}Kn!y@584CVmOFq%IRI7M*YJ6zhwLs<Uwn|MV1cW!9I-|+1vYmVF23z+P{(sf3Viy2rs8_PP9Q53oYlp5Xc0yZQE*6oxEZ#rC4?T@m$g@r@kVS#Qtp#NE1+z1s6TU@#WZeHPqM5e;1;zm$VLxWZ0_!hA0i&Vb+HzMMAqtLhiDqM{(1E&O1L#F>&PgNu?jHeZ$J^a9z9e#S=+eW5@^)}Hfq$Oke2SougpV#ZH4Z!r>)!#2@%lI2rmv>>tC+9#rA9S8Q3fMD@K{DZKP>A5)rnb_7cceU;w_~AtUmj~)!G3n*2ZZfSBmZE`JPvyEN)+nAc$jLK^ju<^Bi#Yr+}l22uTD$6;LLt{WqabwNl8+b);e8Cx$p}T&^z7{jjhyFB&6%!n&try<TReef-C8kq>m`q9YX6rvh#Ja!&T=&R=tr5Bo<uR;TPw<Ny%g=lC3xZIe`n(qg5iZ(f_C5)t-{e70qu@X@XVjoa&un488O(E3^^zHF|1y*1@nvA}f7b<z*zm?9(xR*B5*Ncnf6Wn^Q)Be(V+qaI2fj+2fc0VVAF`Y{!Ylo@{p$_3t>vm&@)NM781UnoqUBozqwa5IGkRH7N(CU&Q>BlPoeT02jjMMI3R@<+mjc-w~!nwf#@3B+)ya*><e-Pw+EK!F0o@snLuMdV`K*C<gZ6gXsT5u@eRp%rqhNEP|`K(z*LQR(rmYBbN+L^1A*k}WHR<KGs+a^z2JHsS5b49nJ66gN`uaCfowzd)*o0_zAu@L-Y8HjC=mrc^+uJ2mxty-^eRcGE|q?JmtZxVA1f+?oO!_313H!_pq38})7#8bt?MIDMEH8XhQUo9~R9d`YYR&yrCwpfOZRNUj6ZW(7I9?7nsO8u9;<Cxv#o^lK+{sp9gj(CH<R@Av?|*@gUskrAq#?rOE7HAe+KlIV%LjufFRh&)xu$4Me@hYZ$0vg*+Zib=9w23S;5sVk`g1Ij8`*>8`797+88$y$u1a6TLn@fJyDA7|Mv5j0$(+ECOpG9>yBgST%vrz#EF=5MDY5F7&Z*hA{F0LVb+t}v|ja4QynvIJ-Sd9D;z&s7X{Oax|9#UlVUy!>srb!>L&AfS+j50!GAeO<H7cmS}HLGi@|mx>Rj^3HdU92dT&qlV^T(dU7zp|sUd&a>4sZ5*O05PdQ13QXt6@;iFWyy0NJo?&)b|NEQf;Rypw;}MQtP-RRSsCq5WRGyoWe%<rCq-(uBU|vkJ(FYa~5T!P-?IV+I_@~DKl}(&K+S93{(YPVHWjpXVxP<rdoOa~CPkMb~7)K&{q21o(`7z})FBqoUTpOsSBpG^h-3=x})p>U|1Hz@|Jj>^`%2@Lx^qp;?fnwwi&b}{u=OZ-VzR@xMVOpCQDMzyk*Tl%a^8l<*n<hpG78%i%T8xN7-DxorwKQ3g{afe3^BBnu0>;dgf;>8@IQkYNVMuly;Zv5O+y@~!3P(Zv3pak-O-WtMKUB45P`(CHeK7kU(EMg2#Sjrk<8a_e|4uXE6d_{EJA3y6_&Bz{X>Wo)Ee4{A9)wW6OiYZkF);#1Q224U#Jdvmx^9*6L|WoT@`xd2MZE;;5$y$Fq7ZFVDqZ^@eErv;`RF-;s!G7J1_;lUNzlHZl{vlyLRxT@&^^B*Sq*q6yOQ^_h<qH;b-ZPI9$Cv(hxt;Yev3&Cy%>5<+8E+x9m;k)@&H^6ZR!4EXA%UCG?H~@PBaGpeo)h?x$$?hh}VxhYtq8wsyi(xTQ_y|Dr_pqjaE-q8OI#Qq=~)b-Ku}smaqqm-}4mO^}ps79P=$7(2U?nq$O4$gY_RaP@h2c4ICRVwG3cYiVk6g*4^uBLjN!4Xk8-BvR@UwEj*oOc;8)Nn&Cw+<%%V5WX^5d8<|~WY!s;Re(d-viqX|aPw*0<9f${A)^$(o8DH)mW~|IP*eYH&%uGS}$u08V_}z;$B;!gN&Hq-Vp=%Vhyu%H)GC?k1`B|E3dB>e0jz<Ce#Frr{Qpo(=Kh#Cg;Z6+V{5V)Y_Pb!~Ls?i*`8Mhj&uOcuiS=bskSYq`jUdZ=`B{Z&dZ!6$cfGc<-5@|^kcGDJz70)6vW4D|C(0MnP#vEGIw<PK<&BQzF~!MCv(qc8$^k#TdLl-AK%*o-jx(GLZdZ}<WtSi;78VbKjIMZ!FQ6$FAo15HS(m_uQaU3kx_$^E5<pgpDvWl+{hxTA96RqzBPn-sE)#n4z>@D5OEh{aQSCXR2|K)3FhU6uU1@W+vkiwJ(Po9@j--(iqe-Yb))nJ^L8Z0{CuE@(ZUD~uYeX{7bd30CK{J2V$_z5t`7qq9D!{;77uY&hAO_HFwRDHMr6Yu#Sj{9(H6eaDbooV9*4oms-Jo3|p4m|j-UziD-6bgCo%>^}P7;iG3=%cHsfLWfWdIfmXrT)$2xI6L1iO#v>G$)su>j!^+aHtNpu;M%s<sR?`fW$jcX0vHn>CIYoOCFLx~Yp#vlfe?C;+4O%J$cf!^=5ahf0`RQF)3pmZ^2}7!!h~sSafEATC;JH6jCod$6bMr?N0@Q-z2|V~7lib4_1tdGp5qD|>K8j~zl25m;3j$honcGK%Ke7jMnOt)t5@3)A%k=vwjkMu?E-0nB-4XPy#3O{A#NL9{4ffLS#1v_4E!a^afCCD@eE0R{vIjY>GEha4o;U<x#93y-e12>nnb6Z4|ugbWFEC!s$t9lw9B#2H)Gg){EnvzU>gJ9Wgn^1g9KxXmQVGJ%LSlYii2=vBg~WN1YwCmFg;tS;qi45bVDiTcEW92t5s$<WgTEA4DQl%=;^6*uh>|Gz^+?JrS&B(28)&}XQH6En1YdWH%;0mShtcv2(OJoNkkR}ECwxN=^0<tf!S1`>U<BgTou)sYw->i#+IfE2p!iYc*vzy-OOlu2)5%`B8gXm}8(O2AZH(7y^*Z2NU}(0mz0Ln=MpB^l`*6@~U7+CeHR1D#zE5j)hcNdK*PVnz0doytqghDD{i5(yLiP#>7|o%sP07=jDz^7h01E{IhEgnzAZDeX8n4q2<Dd|gC<l-X_Vgq5SY`+)d(DrK0s_-<l21cfB&n!Lq^Iuhb@#*9={>Y;;KpxZ5j|BBE~1$2oYrXFtq3fx3Mnlt0`2Qk>^68|~uYc;nIxo!*2I2a=eFbZ2Odjjg<Wt@O@##dMLVC#dMhHH`N1V$}n4zlb3i1_@&{^jt6;0mY#G{GYgV>@2ZjW<PgK@ANuks#!W1^!No`?>K7M@}tj`@N+|+j~~6XizDETxZ)giXdP{;O;)Fd1y>s)%y}~YO5<<QL>@$!(#>JEeK#*t^Lt>qhWk}f)dm$qO=Ae<Nml{m_fY-MnrvF@{mFsspTN$x&zT%!5|u(%PF3)%=NKfR^^8|_WT9^?F`hsQ_sNW$Nov?1Zo@{ML@Qn_#DQte>dM`@9FV)=xeZ*YYOT1qG&-ozn~?Pq@NlDy|9S>cV#CAUqN(cU_m$I?hfHg6M4rR!%emjpMRKP;e{HzD+HcI<eglnEOa0y|BP@)OFHafA)Dj0QG${cv`ABgVJ*GQVuO{6?0UurWBO&T2U8ugL9dPOQ|iiC0~nJL;mmy|1Z<mAnFf>CR=1SRg1xLnlpisSlq;D!lUk0bC3>QM4GhNakm54Hv&JYo+7&hpH<0q?-}E>oKx8vDvgHW8dPU`nSN_Sst%d>)3K<~w?^aDKIOIZ>C1`YXYcK~}jCBnnh34V<e%H1K6+<X|cUt?KVN2clix)7<iu@yi4?ggTI{Q<I(hUkH8x6Dar7Io)Wv$@7Y9Jydx1(gl;m^l<OVV>#o`i_v4I*NLOo~VwW}u~_K(id2W{+8uoFsgE#u32@i${bhNwH4x&?&`CMb=Dx-!&eazAvAZ(lRi^i?Pl=vEWS)BnF|$jnt3mCIN+F(7h09G{e%4TnPC*-V~mfm=&W=fxzA6Y{yV13}?+}Xpzd?7j9c1(+^(GQ0x`_S0Q2`a`e>;3vt75n3#=iJy{T%t7G6!#(!8vc+w2|t%?>Ld6~yc0W^s@!^Kxfm?9npW_++fo&OPU_sz4+W!J>1<%OinbhFQ|8HiW)IMaGIb}*4QM?rqK)hjxH-0tEWo9nO1mi4UD{7RWz9q#@e2xG0a=Rx_XrGJj7u4u^@U(mZ2eq-U9P<;<LgdvA(LzWONLYE#S*KXAIM(D`x9}U>XnTXXQpb;ZfN0-US?n)nDq7ot|=)yLJ=;DCK#x^Ek6@YXyp9j?+{sj6<?zE@&iB<bSrdMN0>)Dz6l2GCahFkMZps^qoS!glN%eYBpFGzr<cSioavD{8iG#Zi*ThzSA3)2Gzx2qpWl{#XN11^tS8Pf}cpM$oHn*9ZMDqV_l&_D_<Y*Gv<LE(jnn_m0LI~UweEGq}P^x2cnxaPw(@fW13vEJDZh*foZ<m}|zq*9U9O^w&BdzI9U`ickdQY~kndNoG{3p5Na2p976`7l>E_Cs-LK2+wi?RS?~)QYd$@ZVAG{|Dh}8DQu6c(H;D6pabsVQ}0PQ?YvYJ_6R*jn7)<b;9F&?Wd34EibTKr0cHjTmn#Z5uZyPU5Vqm$hnvtRD~Pvzj3U!;m*R_?nGx&5T0z%qan*Th5Es6ZNG19rvMUD5budgb-*bQ`_F16CcPGlH}_&Jvds;MV6sOFM)e#6zn9QTGt*nM|LFb4=Ae#@#ZmhhCE(G-B)?^9!V*s3hvT?=Pw@O%Y_SK+_-w)p?yis4pGKYy-EY7~k)R~^IBhla?A|~38$zfz=1lNNi+Fgu?I6073Eya@+<X)O3ok(4>=ix#<yQpE{yXC(9r>trI!xDg$2(kMPqS83q6Y#m(R(L?IwJKG*|jIAwk0oHkeBl+OnYPB9SbB@8!%j*alr_rl?Z?>7;H6zx5<m+d0JXZg9^sk(t{geH7?a~U`l#LhV3AE-dxh;7OvG<;5I}Am0U;iNy^PL2&^GEEha)U1?#$_TwQbV8R{VGv9)c{90sLou@M~_$@8DfWY`$I>A3Wnx<>%)0ZQAvd@+q7*K?<t;ImhZK5LY1fMd?qW@S;YvrcNaKt|$yGB7trnwe-W@g$!}A(NQ5&@V$fT}E|>#1Y#|XE!43*FsMzK`!q3+$-zKi<qzMN8E}KP&ss==4KY{V|4b2&`X~UEP**=xWn$@A~fcu?~SI_Ji`L4v`&n~crM$RCxr%|{Q_un;>2piw{!~dSthtRXs$!J8}O21>uK|j$svnFGd`*0x>(Tfa*gp$?*)vSXMtLOF><VBUmV)&A3Hr@b#}jr#COBf9j|G7ZK#WGP5rwY?$&okww3xx3K4<VILL~O@E@mouwjcol}d~vA1Ole@1MHufPik8197OarhbZww0h_0Z**Ktv;gUH$%v&#@Ka9o%y75q(``eLP!uJm1&D(h(8p}bX>`DV`S#sT`8GmsJZxLE+T`OSD=*zU!&Bz7zOWue#HyA=BAu)%mT_Hb7eGQAtq=-6U1$)f)wrizk95Nm9d(SyZ7HNv#??8;;2q60Xb&DSBHqLfjMiiK+gD2ca||THo`d>$AWWRQGXb{%2sgU>^IW~0ybCkq`Tix4pyr`t8BCV1uZd8KpR&YB2eKDKVv4O0YUqw%8$uvBWnymsV$A;VC{l0J-6mz3*eI_Uw3`<|St~xuS5zVs`R|AF9+XyT=2Kbmq(GF{5xS8g_rZgV>@S7<Y~&eELd&O=>rE6Q`vz=yNH&SJA})s^Ipe00F9kA(ZS+&=VfH0Ig7&8<y(lwJOfdaMfohgaVM_)o7=K3OH*g`0_fbOi52*EZ=S8Bv@Sj6w7pO9u&`A*#eoZS<ga?ta6ywCv6hh)5{fZ5jLyvhUw`%Rdp+c-Q)D~uDrC;SJoLtHZoQ{GvPy?rIuPBOv2lN80zF@m+(l$DV-e|_U#cQMa>Ps@~5IQ7M)-#_rCiiMeIrB!fNcK+~MXP~S9&FPnO=PjPO8TBpd(d~`b7fXqEy{91e`Qt6ow^ivX$=;hQaVjD5S7K7hJ^P$lI5q2LO}~qsrEJ$Nvm?KnQ@-WE50*-B8|bPN^oIqPEb+_lFL>a+Qz#a%LH_EUjjgZghK=KNwGfan_@?@S_m=WU6D0GF6jcIg}5Wqhbj{0kEOa@2M-zon&*%Lo#}&iLkc51SGkruWJg{W|9+VW@gAfcBCO7oX|{JtT)9Y5AmnAuT&982t1R@D;nqR%3?tSdLBR$QQ#+*6hzKsOe90G$j<Gd13;#qcOU?cRC3}YJR@<VSso?ur+Af14-!jvGrgfn@|NLw3LX^?lH2~@4HdX}9viIY{(?~0w{&-YJ2ndF24<{Xz7*0({MJb%0@5@iX2F^Or`5AVKo;NKM65KWTuWNBs_$w72(H1;i+UY7HjZF=f*Y>=vH}?;^GvUNbj2D@ZmZnBa62~D#!HW-eN_Tl435eg%&z=tr%_`Z1NP7vD%QHP=8kA*z3GxQikPIoS1^=$Ndn4JS0Uwa_BIFxOR3kHhoUY7{zB0k<n5lDhZHD5$EIA9O1+UCV92h!(RUk<L*m`)dc;yxsM^cD&8N++@L0QH6iAiz?Q4a#3-t$2giUkoAs&R*T$u&G9A2E*qKKwhPmX&`uu|{&UC($hzr9Io&DgJU%=EJz&z54$wdal?d#LBcR8nSO>6kSN8L3Sri_f}^~=_{K}&Et2?&!9K4tDBDxX4*6y4IiB}Myfs=_YIAdVh@$vrMRGu<w2r2H(N+HoR@+KBZcESGO3Xxbo5*Dj*L#8?xu}s2QGKG#Dg3Mqx)SjM%zN;&g`*M>IJuRhf`Qjr@Al7PC1bs3t0w=TuuUA?c2wG>Blp=_k1_&8=gW*BiADH%~9bE`!=qd49QSACliw{Gt@VMPi&XGV&HFXicLJB(3d0M=NHrJY_+c=@I(;jGVU6m4W^Y_tRqn2m7hzKkwfzF%6e~$6G4kn{qX@qO_Glca;|%RoA4ySCs&neaU^g`WvjJip{INAR*+dvjU$~rM<gGyrn#M(J8sPfHw6fx4CnG&QYBUl3#Qc88P_G>7FeEPirAc*1>P|k{_PL)5@-Yn^+SHG=Axy^K2q$c)M-m_-8EZ5`;n`L+6SASg62(xD-ZLJq__S!GR8qrX~>Z&>ZjX8DQns!fn-(46~O{Bb(mrwq{eNYdwcB_GQz_zgYq9lOe5@`7z>L4@V)1?Qp_O%6|YFU!77bMFY<-D1(hX0_aQt;2kWv^|A@(f)h0R;Dv90CJ^jqYH-gGGb?gS*3iZN1KxjaeMG?c%mrcKzkT{CN<DkzmU{MJYmKQ5LTenjEmDRM0+AOb_d$~}lK+$H5%`n{x88%!@I3=EDJJv8fVwN*S;(8Egy3;Ktd=yr&$WB&MwkS&5q6WX#zz4zFVHj}^($F^HsN4P_qHu9!lHl^=9=BL@7i>(W=#un8DKcMh*N-%6Iur<3vxvP&v0UgpYYEI=WLhHi5{tIN1b0d%s74e9x{HY{Np(AA7Ia$KUsy7L1_J!4=iKkQ+YWY?*l2b2$V`uFbe1X4b9g=QG<??QJtHf*gK0}Sn`mh{*e{;%`+W^eZa1~N>k~f&h@*&dJG$GiXdPdE!e+?m;~6(OjiRF=uJ^z1Rn3pxd*^66<@!OkE0TmhPA+@l`pFpU)=P0l<9#CfnwJEDdzc=>V7|PH1UiQy{F$X(Ox(Csn2jVsd($rTNVH*?895!tIdEJEYRH}mG5d7bTF#IcojcId!SgIa_<mdh_#e(;8XG3>Beox^H<wwR=U^~^uheYbL#CzLyx_IFX4kPvR^Oa3NUwK`vW&fCO{L;_+LU!0Kmlfoni6hTs9lYAp|IS>m7z}82R}s)e!qXIacS(mQ}na#><qF!E)62k5nxhamIp|UseBQ~{c~1CA-~E_DLz<D%AAr&RAKUrCg?tTilR!T8%_bK{_fcYO2N8dWURFuCM)UP=#xC<dW&Z1nIyT<A3+)2R2d)%qYoDryVx$K0nb_^)zlPeQb2y)-~K{hE>8}dC6sK}*nMH>Ar@an!6{~$RYkD;_1BH#-2?d*w`+-7&0pnwZN9P8q_Yoh$qV}=qx1F%$M=&d0EQjm2m#Nu{l=!zLhm2vU0<h8UIc_X5T9F9aXYbNPA@9Pr@fsbNTG~7ff4|70Ipp?DW^=J$G_*e8#Rwg^Qr{k+b$BS!v!{3NiH4V6Li%H=ngvtEB5jx)zs8HX|H0}dB_WW;Y4oJ&By^!Tm;LA4m-i?mGxpG$iUoceKoQh;?xC1#qEkWQ|{6=De@HYV$T^GITTz$k#+NR7T5}9?S?r14b`H8s1_xa(vO2e)x6m(u3az+Omh2*5-zB=$gF*&AD!(2MPgP}VmZplYa56X9D+qC5L0y-n?pH56q9t={~ha$>!6{D<Ih$bc*Aw8sNCoo-@q6wQ}TvOi5Z3|@J6`tNj{kdLOt-J32P5fP9sU+#imjMhvxtI{8XX`&P`!Nbl1cuj9Y~QZguu*3YK51%V%c_5PSJtB-^_)n#{R(>fDC(QWynYF#Y0+)zG&xF+eAbEb8mj#|`?I;v?01^&APk3@q;_?$N082sg||M49eSnCC_qfZ)=&GsqWp`?-u_{-hXqLxheI>QUrRjF}|VvjP-zZ?%dgD3cQ5W1)l_SN+I{t&<K)qqC(mc1{e}!{lO<uFARAwiINr>Ww2VoTT6duy|!Y^lkD%|AJEq(YcHW(>dl_+m)*+Q^$!XU&?F;eC)hH0$oUKSl)=m`D%l*DwVki8#@b0=x(j)ybL2s$eQ^L0rX?!!I@9*1utnZ(*+{bGy$5?Rk$ibX!y5m7(R0~BC|#$$}-B$?wjTDUyY^#VLrgSS9Z`KdD}?jC~pgItOuR*`B)h-txPYI7-LK(*7LclyJ)C>gA032&i!z~rl@Y2*ZQoqQ1`?h<0698iwd90q=hMth_bOzB}-z!iL_Mr5~vGoP@Y8!+eOH7+@?|mR@`6_OLV~NECHa9N7*@7k;kXL5Y1zV4F734qENEEU+i;ya=#|?0d)m6L^9C7nfXqQY+1jA^ox!Nxl~?ekv74$Xiq~ku|;hSOz0zLKR`ZR4et<*0TV#S)2Imq5~><LhzIJvc!zySM?FqO!}E_ou|tdN9^k)LyD~qW`9Cr75l~Kj=!TW=CEQA5e`xm_G2T}V<;*?sar@gb8aA(!E1YE);GY}BxxCIyX!pMd|9TZ0IJ;NFYTNo8jFy{9YS3Ip_I!qe{8$LHqR<Ids5?|<29u|k48i<+3`zSFxq6I&aY544?mHhZm6S`mKsVgRd48w;bJ6T*dq(V`jK~|8hYe2Txk0vMooSyk`RplCCY3=ErLOOUAJPnE^PJQG_YtVu(l;EDi2J^ysr(;$P>KFIhpHNFKEA~U{V09)nmCfCqrXZNrp~?FNtTQ}hkgT-CVLTXk5xNVH8s7;>Tu(glkC)@QzHGtbOHI=Ch5hJ)38*`nLrjzNnITc)Y;y48~_o9L1-7J9CwC~+Uc_M*oId0tq*2~aAdRWZRP|3t0dyCl?&rE0juosDzbD?lf)A!+XBGhHGUP>_#2ydV%&n)$x`ogSl=`D!D93d)P*R*)~U5_{<BtDP<Y2|VG)#JL$~~uoQU1+`=_Uss^rl>t*1DS5A%F13c>%9-%q(ZaoyvDg1yz5-t3F#^)Rd3JE02;6Eg@8`!Y#<RXPe_J#%g5)N6`yYh`fMYBi<G61|^62Bm?5Xh7msGejAkO(I>Ovi6kbAO$5Q5~zJ-nH02mI;q-sotz4YiaI6kzuKB0Xh4~$$d{SOY#)z<nP)Mv0X(VD@n-{EB{VFOmsWId{2(EEDR76khG>HWIfQ*TQg8|w4{SRHu6uwA^*H@+Uh}FHC8VvUTmZ81zQ+F7tYUNnB~Ma>-zs+^qss6f(JVq-3tQYL0=`A16$RK02Tphf+jy{o&hM3HzgNv3;n3y9SB8<N?YQ>l(Z3<7Q)V(F3w>>9U801E5C;vygrli#g%ex6=r_B9$9fScqjZK9bW=xUtESPgQ^Ui3&(q!z;cl4_ZE2SrfG*s8E`<O$-owGk40Q(59gK3mqEzATJw+bg*8eTr(jzK<??)0c_<jDT;D?lY?fbDZ<_}*dv8i2qubMyrH@&2O&~;*~ve%Uzd?}RD4w@4LhWZpZ15T)t`UJK^MJ72w`wxph-phf&cT++P3hm*HVa*~R@nMr$kZAFCWR1$|!P)Q0>^uO1gK`OhQmr(jqP*#$sjU)E)#uRcSdD>&UIer86T5SeJzioV!5C7Cf_*EH%i!6|SEa=F*J~FqSREWu9fQRp+^VSFBzC;l`7i{;|1r&^6DqW7K7vqM-7X}O6$;$!p$PF#g|zQXIE2A$XAha-P9=U@<eXE<AYV=4$J&_l<+zpVfih8d?~M;({67zY*JIn)1#XX0C|Gk8eg2Nnj@Em%qViK*7A0;dDbX++<qqdTzhbg0>pJHuh&Sd5?LgXD=^n9zL|zH=PE8j(B_h8q#aYafONH__;bhsmRl+w|T8gfN0&j6RELORrS_NGoYXOOKVORD*Kol=Fsc)lUd|IT=?zuu~o14*JE1(A{(50)Fh_p0908f#>u!To0Z|@)$&l^wVb!8ZDBB4S)GUZZGYlEcgP5%Se4}>{biGxDLz~|G~jWd`jb^xZk2>e{}0sotdqrcYOjO)wil$}}2ww3q!pm1|yCs=SUVN~DBS!rh`Xcc6Vu&=;2>MJrlC4KC3lYx2)ujUP*-)AzdOT3zk-f5AbQ+=B%T^M(@>IC9P5Y8g!GSRD3rW|9SyWs|AdQESuvDW-NN>K%NMC|McB3c8~q;VRAdi-_*-m76mZ7PX)=63spMoSBH_*9rM`$`!Gb1%5UHKh%mmD%`8S<=nQ%*2uzOFDigtbUV9RykH2E&%Zwv_%Wi*(9XCg0!rHZTnJU5nEL?)~6^)CsU;qf53pL*xQ$*bA-i@p?Cxa<)8h2(VsQzUR_}P;fh$p)o#Di5O-GKIdMP7`Y{I2(JBS7Ju*{`{_AGQ1=~#g<<>1MLY-pQ;z%9>WaKSN)icY<nrD(*`<G@UO(xAU{MkvV;5ubMB~`KAp;~=8uZm#2=BF^#Q8|KNZ|Mz!z3`9WqmaoGE`J)xZ-+?vQOIhj;2;n8aTjo2i3lKP4w69*)pOninCQVJSzlAq=k54kK3;h3>p56&+bmVqayFGi1epqT7P`Lb`<T8IbIfAQR=QJWtoMXu<j<`sdmGzyv!>D-=GRa0|N7a3^j0|KC2rD6hEptC?^c~kw6c{IwRjM5ia78;AhiF9nxjuGt5EP%JOM&)r6G<=-L9(RWQMKKA(u%t%rU2-0aKi|MW*u%+~0V_hjHiYO32!1nhC7=bHDO1k6%U{E_mj8xL(t<=p*z($#KyFG`5dk*y3-jhY7L3xCPbHi7rH<R`DOwW|fSpiS1>|#{#OA>YiExyO=2-KMYz+?0o82q6l{FHwV#8@zCuP(9w@34)sAC@qq0zY*IL4&9DN)Juo(CTc?uvpcs-8gMRv<d+<*kfJ=O*h>pe;gx!iV?|!l+?9fB?_X|lvY|Am(arSYQeHS<t*6g7qDJYqg6YE(sw-$r&!&W5u5VdvqCqYE2H6@20I#oY|&-!-c?BRVF6QC4Ko(KBrs5!&>!N6KxxnlCv2T%ll`dDOQyOV&PUf%6*>F}iMl{`GgPkR+EEwjtpKy?P|qkBtJ!SVIO)gKG?s-}Q%@YK$o+UaAjzQ6>hG}Px`1Yh?JcQEf!7#bfTY)|{Yb$ryGn>3_cZadxzYN0llsHMh$TQI)WKW4Yaw0$HIBeNC_i%br(C}r<PoRmKUqqOR0H&h}2<@*AQ%_GsG`aJm!^g)3H5Giy0(Z_*s2LEXoVGRBuJg)Y&G%&NNVhrnM>)wZ$IvSF#Lwk`iaZ?itIC5q@YdJMldBE$w;W{-5q7hasE3)|V`75Tw2{07Y&le4CpRyH@iX6FAL`E5cd<Z#kbx;VICX;&4Z2oQ0Q*8|zjsNi7R>Ucsk<-xp!3H1=M|7wsrhM>V^DpsYkry16z)KepO0ct73hM!R_}WMR&sRHV0MzR>6t)f-Q`IDbR5H#XXj5$HRgRDpi)<laZC)E&#C2AHD78S;UY&BCPq2JXk2}OQ#cRJW#<0YcV>IQep^OqM>xXPv_#bjvep2K<h9#9(jmEZBCLNKOyMo5Ktrf6$r>9LZ__WDDEzti&ZwOv`FqKB3P`5S#n>ofDjqS}16m5eTr!XeIlV5KfT%pA*Z@EQ8KW-Srh@>~)Mvk`0fnK`wlOza^hA?xXQd~%0GK&x&jbce!sUNy`&vb!nN1|JN6CavlUHmzc0-J&1T@t-;4)gl!3xmhfM9govd9aipJ$nUj3Jc<Z1AzjaVeR2QtwLR@Ed7$q0wh&uuLpuI$dD*c7XoGkrKz^ikQ#R)UrJg^14N?l8ik?_){%0deL4q7kpz#!$`H4J4Rye~4z5;opAPVcwk*<(aw%*F%yji4b>*2x_?s9-l&Q*l?jltPl_WRAtT3Ihq0#?)(E_i|jJyS^ITX`ScYn;acF9N+TAp51pLq~*c~U3ZK*cU#;&`nv3|^(2dslu)otfHQzB5dvHcuodQzB(2B3YLj23LHCTdNa8R*-0$aV$OApZHI^-{^$KzDc%&W;2*5tA0Y`;+~M>n?>Mv7xT^e?m<&=@n~TT-DCW$1>a^7M>Sh8@>{QJijve4L?*HA%|<z#(+d^*aw$x!7=$2}p>T=P(y9`Qt-@dJk_(JbE@p!8!}Lqo4jGrcco-fruF@Xu@*Vq&s|!zN1EE0}(eFyBs{fSSijwkvT`jgF4#lWwvYv<&A_of9poHQULbC`G$?|37{afnBAQ7(JN7M*^VUDDQ37Vsx<`X1V&6f{WEzIzdcYmYB`Ue_d?gH#yDEoOOeZ%TBEXhak1gt5c^Di52t)>g>^l#@8^8iJrw_rqiDR|@S9eu=Ya^iRC1=0HUCK{|eSc7Duuz;m`gM8DoO}?tP+DpdCHmgL-%?+O-DUl16cEGQ-5xO)Sx?_&b(;v1Qwo@S&C&t%}B+Y>%7|iOGzk2Fu^U@JC8oMV8*F}-$5<70NjDorJxS(%^12pE!%7mmUf0x3=k*gCyjz-AORimfI4^wb*%NWHbY^C0R5$6FNgiYCYjy&?GE>&mMbN`72WvVB75GgXm(Q*hlilP_(1tHm1qr6fA5aLBCg={57$*hP$%~{%4*#Spw!JL%$Vrl4^X3g~xVU~4JO;!vf4rT3=Bu$ZZY{=9#mY0jFYAglRL4tLOT>RNYk^V`wR>R$krw)ue%>hP6ke`sao<F^u^wrxCg?SwCSD;2%&%3$fROC<Zd0gHX1y*T31ts0@T;uoZiN|?HdxG1OUu8~K-@Yasi}rh~%hD9&Z^Y>7g1tKCVoDV&MOeXpR|L>sDl0`z%+gmHVE<3ogP3*gu$@!QcV4^2T@lrR*?B*Z>cPvzU9{!hub!GC00?TjKq;Ru0mKcxLd^b2vESj3PZzalS<M;~o?9_h@rno(=KfjWBvOoLiZ<3QjqFS=(qhdi?-cD%a~Z$gg7wzO6l|-Ey>ULwvW8m?ZG~r+KpM)RCaRr7a8)CUTsLhTX!>vHyr{)INUEqa((V7KV7dq4=I(pj9FniHRgfy`KPet<&%1iDfNBeDHv`>WfNNBUrOr<nGoMi~FQo%;X({=whUHFh6v4ftvB{K4{>;A%{SR5gMZc>!AB+Y<j?j_NQcP@Xj(~o+i<s+16+4Y+NrakV@_VZ#0Lbtu-A?oj3uLH5kd3uxzWj?ycc=>NT1705K+{@}DI_ie^mFTz>JiHNaiY12H26McD+s!V*4OWVVeb-aiRF6QDSd7Z-3@s<q!=R4VNfdB$XdX=%r|?%qFpWIRl!b?$Ap|dWPzN2INc)51cb<!qfV2-bMh>@UU%8HBE>J;wQQdu;LkNp<jdbEV|0&@b@Z6kk4^YPm4D9iNjxd04y1lkbxC;{6PMZHVuP_r%f;0V{adf)Tg!F@tt*8erIg*FcS)qt%s&OoQp<o01kRmxHw19zG=Jo(0?c8V*sn1y%35R4$?sF*DqC@qL8-L@_!Ax(j{pWc6&$V7p0PTfz28*{r@_YHgfKdY{wyhK2iyJ&Sizl<DrU#`0NA25bJMlL?U<}%Hv*D0UpZ)AEVl<{=&)lLj_{Vx<#Y78Fl)wH0ilL$LJuZZ3e*Voxbkq@k|2OMXH8jiz1cp>r@Wo4=L!NboDo^c9db)iu9CI`M^TbkTW*TEZtXD{u$&Dic`HQBGgX01CbJ-W(_+Y9U)0&m+T{?TP5K!yAdN1|9UpFE0%_urOv7jX?r}4D#!dM(jTp^?0<ngh+?7n$prN%?xkhO9S*AeCZD}>~Tc9(cEWpQfpyE@Nk%`km->5zAzUkn&rA6kZLt?6e6hwS63Be3#Te8J#Dd^tXUIGy>4+@~Ql<ZCvG5lE)OsD{9L^|X*C1PB?^dH2Ziu7S9W^0GJ1G#4o>z?sNDOWXb69ZtR+A!F!*oRS@XAv}u{zB`~9QCPms6wxNKP%NfrMB2@E3*+s+&C=!BAO=LSULMGjI0=h#%Kd0YI$!&T2>uGV?8MA!v%Wj8*9YhN|y`Io37{a?6)~{>5<uLDS3rLBGQA2{<n3DyQ)Aq3T04LA9ND`9sx)zNu+=a%|fYpe__DYZ$457N@TnMFY!FiTN%g%v(Khwzz>pQ#RN0gNRfOucjx8hB_q_3Lb8F|S0jq0IB!n3_3#DJSXLG6xCyE)>Mx9HNeX)*xGCMxY$$*SjhQ4gm5?;aivxAS>e6;rcRdab{)K9H4eOz+U*_grfx<)nHrWEVWn6|4pGG)s9p^T@0x8~QXONAq$K>fdQuz#X<;ME=vYh#3Flt*CR7b9bVD?s4w(#LfR=8IhXDE2iu{L3~n|)NmMkkK;Dc$K;`~MN>8ts@OmhupEc`0zNL1)>!XINgg84i37&C^jAhu&CoJZq)lDPNku=Ke8f`Yp~1#VKc&wI3LrM~bfFGgELK*RmP#UBJ##j|*IFHU>rOA|Z>cyW^7yiXkd(_o5uAK)yf`nD2~i697a{Hc$uI!g35NZvMrwvz^?BHObLUlygsOxS-T`0mgniOqURdzYmY$2gwLVhDc9=P#qnR&GLfa{n3Kdeg@jRe#QZ4mUc{{2+7Z8(<2|kA!I2fFC_i$zdm~C&*FqJ1{Bi!9@4?C6wZQ4$X;yE8SeLd$q?8#!$)9g<pr|@OAvX+1X6_2xT~-`gl{w>PY}VWA3%7*NJ*{Ju`Y^TU2%W;S+Frb)>y66<$Q5Frcq4rb)1hbGN~c8meUc8pN-fsUb<U5w+KP+-h8V+8Bqy?bp^Bt5m%u`J%f5nE9!@6m_~g+C;rY%i=i|mfh8Uysv&2;n#|V%TVi>d;aL3=a^0xA>UZAEs^-7+X>L%nxXP-t7IieiOsd;x6B`jGIR;7a)N;KZNAQQm!dqWw0oZTc(a=f}pW$51Fs8OfnHq}<j#wSpAO~eL$j5Z~Xu#TczO(&bMS54RH3*J$8zEuQ|DLa)lXGzaNFF4Wb>-!FWY1R{9F{wtgT*A3PS4$wXWBjZNYcTEg=v2;L>e8IiP0@u+Ob%WZyp;L0so|AI4>(m(`=A1n!vpvm7BMrbwe6rklTRQpfix@=Q1r}&vY!g$Dd;H`U4wQRqI<<8+`fk1%QQtLu5oAl7LA#YUtWGi+>y{7ce8b3xDT(4mU!L$|Fe3Zh29Lkj=!ebYj0G+6B#o?V)}<J|)zY+o}hhZf#J*uBT?Dd2CGtQ>6n3L!Y%{xg4fo?7d95ZYM)q-ifjX%;kRZ*iwZBDqR@pIse1C?UqfHSafY3Q^FMBqeC_eH(N{^)Q>|(V?<~=h7^3Ccq<1Ey?#WGbETOR91yv6+nVX)LcT)FBnVS$D(J$`t&7!KZ~6V-KE)e=i(L+ell60NYUCnlx29@-E;(RiUQ!~Y`At`D<HAxnEnWp<sx+`(p#k|M;~C^YAPnX16C*0VEHwU)>|~C4qiTK_HF*RR<BFq`F^&^fKqun_Kc-$kVpI(jV1q(YOsA8G<^lc<B?Rn+k<w!B`&rol9QB~>j_nsgXlz&PgBWAs-)HQy1JEt%$i{7DhcE|I0ppL{Qq)fw=BA7aM=ZBv!!DbW9pbNmRY%{;C<z~9AmF(5bArIb1^Jppt?agxSK};0->)V-jMQ_~no<Q{9~2h%*Ie5=fZ$WnaYX|7_vFYNyKRB0*~<S3+N6HiB6flPq~-(xVI)^*r^4?ga7?eE+^nd<LgA7~Bo-IwhW5nouBU!!;Rxc%sL4in5*)CBEf>29{LPJhU#GXaf!s&)*aCIaLVrKUO&a#5THq69YMbAJIj1hXWYN4g5JIF`4s1MZaf8j;4E-`~GqBT=YJ;8WtAAdtiEw4kKvR%3_Ty^DpHLht?!L0GO)9~NFlg~{F3!u+9;}3Fft5*AwT!N2Ni|UUoNQ{n8z$N@4%q0sZnQ>&I-bc{OW?K;lG0JA@o93I!IihtL*kjnAsf28?U^xU9YvrX`+fd~!(LLk<C$h+jATw1#O4{ex^T6A{cxJ1?apv^M+LjszF9!VJ8!sTj|<$)&aY&(&{@2*X4YFI%0*$rM>J4oCtRxtM}4%#SFcY?T0&0vRvH&gkw(I&{I@NzQPy28xk)Swi`$D?PejRZWJ)746SBW`6m)iZ!1O9EZ)CSJ8;d8xbmKiyrJ}!+ubY;vVExq+OKX=@EmFIdR;FA9=BM+h()f`$(4oZuy8moyP<<)D)VK;;uh*>*RPyC_KH8^SjBd~`gnt`Hz^x)~pz4*yY1nUyVFoupk#sH6(LpuAX8I-k+B2yc0}*ame;gblPV=z$lTqy_A<@@zh`$iPMtme+2(ld*vp5%E+&Q(G_C}eqQPpmIH#bzj^2jc|Hdc@-DRaco>j+>Cu+ar{qb?vp@Q(i6vf`h+!;TrZ>UYkKlK-1-jK=R#Ux^&Rs*EnPKcGVJ8k~c<iWbX1?EV``>FzIrrn2mka1#=)u-~I_Ufj$ju}PKMHH;%X=J|idMvJ<nM6pG60^FEn(DDlg4)r0^IoB2z+Rej2Ns?DHtQ}HxaNov4mRnw73xsi5;e?#<MkaM?ga{%U-3dq!-K(2yYrBVl^qOGiKPL_TBkOkPt;UC*7<G-y+1FcnPhSMXd<_Lte+kNJeC_s$O6?wjlN&qrv;;|a>SllsLJtT~o^lM*Wkt0s;;kX^r)C~sf-@Oo6s&{z%XW@c=rMD3F{MbvZsVxVq2>P;NvO3bcI$9@h6e>a;nAn{r9n?)GW7b|1E_jl9OT<aYa^|~yykFxJhLoG%Lej=`1|^kqnuPx0?jwrM}~O^(-}%vSguI$;SlC~LM96<yDEBJORPEk#mdFkvtp{fHV<f?rtPQYSbc$|A;F>lWD;*lI>hk9QN&!EWr8>lt_vR<5fC?^W)UtDs`3_Mk$z*!@d&IEzI5YcbN2KzYNH(Nkwg9#$(tayn(zrk*bU{wqUz1nVvX9pnL9fB-aMq9Cl1~_=UYzV7zZUjB?((MRK<;nelipqf66tS%I%s06#P&X?jtG;d!Geab9n&nEHuuTEjrpKg@%mfQ*|QLXSy)KH^qlRmBP3~&VF=*2HQ&*mOF0iG$>4HT;8St_@q!~#cb&&$tgp1Vp4sxW69bE%%d^p>ibGs3yR18J!n&INz71O<o&2KQ)UpV<PvEGrRnKX0`^q91&wR#3ze$3a0Ao)WtW)MzW^Voz6r%&Ap0~Xr}jUnfLlQ{&VBfxm~)d_Y_S9KXVb4h7o&!>;x#HUg`kZs@`u%Xz0f0^sMw)8UI}UN1<ko!*HvP%>EdK5UGux;rzNT-N)4wH7W#>?+Rou?zSz3PZhxKP0i7I~u8~Y|JA-s@Ye><S<?&H+X(Tz*<lO<>exPL`p_i`fPdf+J#Pdb9)wvL{zx|0}eDsX$vuP;P>*{h8;%`MGR<tUZX6{kI2tP?#7}1oWQX1ODaTC=LfZcACT17aN_z5n78jOKLJWCZ20%R5e_!As}1*-(s+L+Ps@f#DSy0(irHmsv}XTrvyuM#=;(9ObWB>pSoiu#Gl<x<g4x+61Ne6oUughyx^U~U|X>#vl-5zS7{RVj%$m)-9ci-f>E9zVFuwvCcg0@!=iU4!1`5mx3ZC@RGx3aantm93c6p0<)4jzNSs!A=Hf<S_1VBx4{s<qVUieW!CuMh+_QLV&%(0mLR5-Rppqf%mgpX7JO--vKH3a6A=wwcJ(9Wm@LrS1#&Tt<hoGxxLrl98+fhh?iI9$%=~RVC4-}7iuBq16Vp<;erRk!|F8EIY4XBO<aJzK}E8yw<T28E2H5B64g3kOQ-r;8~6DoT`*Lt`-e`hQhO?!+b&w^R;_<g&Duj&cs|-+)|ucK5Q0TB`wTl{Z=od_5<A~r*#ee#s!Q7+M=;9d_IwnwKY}cFUCGNfK=w@}ln)sW#qccinyY36MCvZ$#Ea>Xk`Y8g0;ETr&I%dDgNgT86O*-!)g=$PS}$BZfq7vzo{c98jF~m*oq%I71+{d9&s_TaKq&EP7$GYZ7syCj*iVChX_l-+Xw!-<gl|pX7@&-EK<LVu#e(Lq(|)Be5~=Y_R3H?1{c(edgUtt3A8BwMbwN&vH8<+v3oVS`S%uo}x~&kB@TYMEh804^Z?6HWeYXHY47@6SLhQpz)}qNn@T+`QyDyCLbjYW)9(&rf+lns2R>R4h74ld*LwXs@<v(0)KZCJ1i9)PnYLn*eu9Hlqy89OCa_T^=JWa#2-;=%62nJzdBZcB!MzyPZ;uSL;;h%;>qWrpC1%xsM#o*3JQ%eSGQgcT4wkHLHdK$&r5*N<bH}^W@M`4qVpP1-#Kp{SX2g(qr!%hvoM(P9=7Bi9@WcT7)a7qK>$q^zoGPsSu`vq;oZTjclYHpO0QD`g1&Q~GiAcYXP1U<?#!(jwuipKm@OGhTdP203<KVdebe0S>@`fSzF1KWifle=FlxCcHGl9ADwk8);HOf!v0!Nu8XlQP3(5xD3>x5j&j;1=Y2Rqp_?3p-!LOBKbZoj#}1QWUkN*MHQks+UFy=1-~X=hc}_uWJG<`=7<D$v#%=TecMhJGDR<C<zg(m5wv+9lF=M{X(#d7h-5kez86?+_gBQ%nX_8PI<tgD@}vfyyR^e`cGsLYb-7G=J=iUStPVlzGi16WH+B4C!-jB&^()z6T@}E{T;*65_vNG7OG!=WK6&ZL5pMTTai)Gf1Vs9HKE~_adaE#Xw(~9NVW8hKxu%~<TI`MrDuscrl1r%qW6gK4kwaNe>g6)h41t(0Lrp_u6#0j*ok_Pp%Ienj6s}Cb7uvYT@%3)K~G^pV86|1)Oindtdh;Am2l>{f{|IIL9$R5iPd37gx?PGr*Vv__4@CDI(LMPz>W^tT2<kY96wXlQ<Q}x@LO3Z-w?3*L*@h_67cMsdTr7}3|1IMP?TXS_G5L+UiJ_UQ^~9qY)CoCN>BmbImCt&V+=J};VPWY>)Jh?p}5S-b`-=F=fKr%0g+1K+603itN}4BYa~bDb5xd3gd((q!pvi0uGM>GQLd!`FPLB<F)W0dUzm<HlTu44B@7|)0Sxl^)C>xnKa_gXOD$&Y3S>06f`OnDU1k74@Df>=tg{V)xSnony~r6aOpe#C7E-wu0J7R=qAcVE{mAPa79MniZ3`YIZg!lMNL7XjqRP)3Gma8KMML-i^BN!57Ky`g*;;M-$>q3{Aa>9t92t=CJ<eal`Tg*<FB35OEI^ejAhHgZQ8M}X$Csz|kjN9mmayesCT28Z9Z*9z>2*_DRn_bynRZ}x$Y&-!*aXRTWF-l(W7xOuU^t@!HbXo9Pi$zw5i@$SQ^zjDa+dda%7qBnHxY}4aM{^OcARey55MC9)oLU6>&gdl3x{n8wuyD_LF}@yicCr60Qs^?8Q(_I+&xw4bFBPweL+&(h*&wHy|pN+r5Au3OSNHw{kJFrI}c3D5ZZuj(GG|0A;%~K8WB5~c<!NHz#_dI|7ylTz>{DeID0_)zDj`56ucPrntA;898k={?UtKm2v;QPVJ-ppCwo;NRzT2AYmg|j)Aa+No5AO5L>2ky(0&u#ccZ?VV7w5mgj!&3vL}mEf&sFk!b@zc?BXtvCXY=xJ~E}BM(*5IuNK}j)?&1Cr?}VL6poukskGGI4xv~m66=M~gDIl6CWKD`_d@GsCEv=~Kt3o9ks&?g?tWF?z;}L3Y5za$`v;ylF9sqtRGDs`Im)xA!aE-+Zx7Gc5+m1c6^AORvhXSTD*6{C&r`ZCo?8N@ggp_u;z`Mt@^C?-mlP@Bd=U^{_2LxXtVP9eptWtb-J`q|oQim>`Dh1%&ElEtavw{e2RZ7_dy6ibG*DZ?i7qw3P&%|zK!4UYCm-*En(OKNmsPcC&mbC|3xw`r|IB1QW>b5WtkDA-R~7j0+v4q@#{-Gj<{3J0p+-dd@9zH?{1$Kk2K1T~i7`$<)<F9Dtb1L8fk7n3F0VWY?s)4ifP0#cmQ$~Uj)ms<8Zj7`rQLlD8GMiYtOm->?dAouRo#y%!wkteAIw)i0m>4VxAymXt~?)Nd2zl)4V-{qW}@AreT^`#Va3HDEgO&Oe`Su#Z|#4)7Lek)892m+z3^nv0~#rlvK8;hpW@UH$3NyD6`ff}3q5hcfZ5S25lj(FfnBVjQ0p~OmxzO!`|#}P=U-3Ly-UDpM^DXVpbnXc@Y9p%kFMs(OIG^-bCDFn%#N%FLN0lI87437H<G>XukR+qQRo<m7_Y48yM*l%H^$7I&*l=Qor63Ght;6)Z>=&(zWob;fV#HoJ<Vyra{F0X(JoGrC^VpOCH7vlji95CWjBjuE2uyvJc~n&AfHs&+3v{z5_#e<jlzi~zxL?gI*);l;kTK<Izh#Y!sp~{akbAST4e#_;6j~bvNd)5y)Y(C<NWnD>Md}ZAz4ti;OhjRAN5<{T#+@@<=-lmSQ(VzA(CkK`&J%ZsDf-h+1juPS}kv)VjA6O6ez+L2lExA6wbWN0Grr|0eO5+A2pPqs5VV8^u6tKr!jtiMJ8ouqdEg8lZP27Ave|+qdBnIiZ?4I-Hw+E<1IeoHCNQRm9Z|nz1|xt`sRi!{09qzcIuofr_hEzugoa+(nX{>_1Gf1nkrB}%h8l?p_6D65JeBek|N3p=K)Xqn0d=~X{oVl_Xl`8FkL9apo0x_%U?zr0uO^2t!KVX^ps9F|FhwlD&;E<ymPzeYf(~R7qd$Ia*gV`uaTpLUe91+BxE=A9tckGB$4OC5S|F}&v>ol$t@4ig*LOHd>8gGE&RFMe3DD>ddSI{$7@S)dVFCDZF?@VsQ~?LECzMm5a*HM>Un#mSM&dyQ+c)EQ$<{-ajjre!gYoK(%>IwZcMSqR3puav)YAuX{=J@3KTZyRB^M{u3gjKu8%)rpm4*B=GMX4xJun9L=8)$5ih~I({R#4V!pBIh_BI4xB5NK=BuTJuu?Y8AkCR*!_QP=Z}@2uvhpz&=#HGJ>=ta*+IPoZSlUKvK*KZ#p(7NpUjtegpay9Ks5x&l>G?Heu6ia;*!L^<0ND$rD3IY9)bm#xHu!pC?mgRXG%>V{!zB`YkL^#W-3~^BRL<RVniK<T)$*^SEiCq!b3Yt<p;GPjN0b#KICck&NHxbc3X1hbs}GK>4@v8e>B>5{#{|=?xj3Stw{7ulVj0yNOy5&QSh7cO`V7Dd<PRUjIM(~UhiBZ-1&mDf)^`p5<LHd|zCa%}?oZk45t<|=uZfddU*@y8yju6l6`WpW**-r{k7{-qF9y&xpikLMbRsnaR%ag^7i8fF==O+~gU@M#u!+jRPCNs$An6^(DFiVlMZ8_3dqcsDafdQy;EbQ^1%HyZR%Rnle-z8Va`4qFiXS$fzJ-z~Fd?Ud3>YCmAL~Geh4cqxmDv+j#vL(}it*Wy&<0apS#mjXq&h7THDMGheqEBEVnCGy-Y=jGqjDtZ!TC_Cu4qo?Tsy7H7m~y(TJdaE4-`$?qHcraUR|;N;hT#RjA>*QkHLLI`VlzRrztxEIP!d*(*{?K(=p!8M4AEE^+~xn8v%oE5(!vMy1~xPSD9w(H*LAAo4)J-(2EsYUiSGtP8lx?G0EC|i{|t)x=%Bzms}cpu3;N~v=nmjh%Jm3q1vg?+facXomoVEr0WMpg8pgJg-SSc#bjO-a7nz8BnkPMA4wNecJEveKToS7rJLb<JFv(dn|?UfNfg78{x5@mDC6c(^P2mcBU4op1<nHeQ)E#G5j>zS!##li1xg!!Zpq3)-@<zX7$URub)}LL`Bt$Z=I$RmBWjkX+4?Oy@J#IHa{Dq8*nt8?s53uZ%iC1FSSRcvhp3#m(?h@wO$pTXpu@xihk~`Qs}&X1N`M!dSBt7Kwx;m@l263sMBf0RMm(B>g+*8=L8>ONz<DnsQh&~_X%T8dgh{c(s_hxbtfKZ3ym1Dk?&IOB4}XJ!VZIO;;(xvX$v1IhB8k2_WtyxZDbHQEE;FV6Waob#z;toilQEYUscw=~Cd4is_(GQT`vYm&uV<c2_1&rI&ma+ncnTu2^vi2Feo|6WFzXZ*MBr=3SX5s#+XG)XA4agA0mYY8oV$T`w=EPI&0n+4f(TS~X;;rPcJVC*c;G<X3F3_n1iN8EmZ<rMlZL5F%FNYi^R0cOO_+A%q=Ce{tVOBm9#Ckf06h`YyL&y8QBr{?_T4NV|0}5Et!_uG^5d1eC(OW9$k7OLhB;W1iC`~K`x3Ge8h{TV<<~;YGypSQvKg1)J=E4LyJT7E|NVUu38_O>%Ed_0C*ogWAEh_J<{zC7svkEvHe+)?dxmzp!3dej{I|?*m1)AEywQfWT4WD5E*dha<{lx9RHpgz$@>i_5biE}#<BZ#TS$;@oZ;gXsE*6t$Q?5+f*I}BGT!)U*Xka1LVUg-LLENHBZNF^NXeUvsc}xT{eub#vhwH4XugEsD1w6%ycGa2<UkY#2u~BPm6+rN!h7|b^llP_4M8&EH~@MkD)2#v_)pW@aeAr7x~de_)N6BO{@miHT2#=DNe;U%n-r(KnISn$kP*ccItqEmjVOkCf#URJ)W#>c|G`2j=ID(=&%vo|YKl;=ClcP?p3caHPrJXQ!Zxow#5eeELD)$y9tl1cKFyIAgLwz$<TG9M%u&q*denKK7m6H?ex&F2!N7Msv#p^wWUqsX6P+l<d#2)HxD|*SVtj}4CX4JZ4&4JQ005`HVtZ%5(2ah?1@>j;`Xd`Oqv}yudH*h3k_M`Qs>DTL!|s!aEfqRSF^ay25C=N6(W-&T1f)}URlFb|ZzrgN>5%9F7wjuAO3K39tF7KQphVnc+s0U_aHUK}@l&)J%f>fMu;JpiAfleOzWQ%kf1UDU;*N)$bD?K#8*%!oXLk!4CZP0h0A<qI$}#>OvKcZl9#^cmEREcV+sVk&aZB1Ej3Y}_ZZ``Hluqgvp5kvlZ>q#Lvkq+xD0I@B#&T)0NU=FNb`6wN_lgoIk6z&s%EZ{cI3@b00hAxed^%->uofBCnXuj6qA)pdy=$)zb0{0PHo)N(M;-!!4cN_JReTjlH<A#@XWqW6omThpm)y@M9wRGJIV3l@Ir8imW>1h_wWJS{wy^m`LHrE&$vM9Xr;`hc!PuFeMV!lvVC_)cGl)>Q8|Sb|ca3iZ(uWw(mha9=iPjuH0VM6&zo+Cn84|@})>_U1oOogfp>?xt*Sh(Ij$>Y84Fb!=O_chFNR#cbE@U8$ErFUcM0z57u)?^oRi(Wy!zTtQ2^>pmDv!$Wr}>o<dXKuGWfmlU9?SRuzh8?-qAS^LpWy4M-aE*MdKOF;JazEHTj=N0O}0%a$P)`160Eyu-~4KiVL-zIA_Q61H0D7|4#N`)*b)!_(RaT8n#u_U%xpvyG-`?#L)^fe2ov~$?-L?zdYNmsD9U!sEQB0yX5{N^GYl&LNG|L^T%FihMt2v@yds<Sup62b^PUDOq6M0bZdiBhNjP}mDV!@ZbC&E#+W#HIfEXH1mo4L+C_>c_jocZF$U_PQYAFyV-#k<kNUr&0RO~S9<1%p43ouSI=8GlQ;3P&nAzbkZZ+8eXEDkPAb7}iqB$zJCA%Xfdt&+F96u;Xb#Q>Y9o^3qJ|9vLHqgs{FSTuEarAlc@*qR-De8<&qi3->MtU+TgD?K0Dx!Q#|@q_>_Wsh3ndV&E9GH}*^b5~kR=P)GrDc&2HAn0PUBN)ZAhcqs`A1RzXQ@*Uv00VS)Sh3{GeHp5Ga}S0A?$2%Z9cUMWWGb!k8{&Xg$($hiQz?-ITqCu6|C$X~3>t+c6b==JD=Wsdc2+BTEj5x^?w&Bqc65n-64<aJcq_x7v1dx#8;BGk2zkIJg0hIzFua<1MGehUTf@s624(!7fOWtnY+IJmObH+A@byP9{=1P<FQmwlM`lkoL-$;OapA6{?u?z?19PAGGpJf@T*fmQ_IrBO6$VZz+_OtbevLoFdJ@XSwLX2W)KCF*0SQ%geo6tT3}dv#QiC>!A?R7o(g$M>wG^Ts<(&(!3VQq+33_;g`cMaCLr?!KXIHBpfp@eiczR81>;cWWdE^)+1W2^<S%M7hhPNtY&&ND<y`&PBD>iA^-Fi0sl#OoD_dKb_hY8w~i-AsK*qAVHJMT~mAh-u^RXeNzp09ra8^09g7z(6x+`cesNpknwbaTtR6(h~*zZr@xiP>2CdMGpW6CS?SoU&Rqo{LcgUvwLuEFD)#15Apm>~PYfjj5gpi^i99Ce@!PnoG&NObdMD^tJUAqzIUjU{&?yjGrN@$k~*qg`2Msj5flNEK!{lkP1yDlwY&G&g~h9m*Ibu;k(t&y7c#`oN*XnH$k_CveH|i(TJMd49kq>^9{+|R~Pbm(I>++9eA)fwbigJLCW~AY$dVVBVkevP`aNQwc@!KYLI}+&2099<N%A11p+pd!M<T8oAg?<)&&0#p9#qk`#9A#&_xL$9zfn-&z&_^w#lY9j^U?aP})kFnbiMA^)s?f5TnSWXM9dAc||B6!8Uc)b9luC-Q_VHGV%x65^$5yV8{;tkqu0wZ$9L=2Zebci<@(ft(q|cZlDOmg+Kcqm4-pA>rdROz15^R6O3V6lGm$j<~xkvyd6Rwg>6%H4r4Y8Ye4pI!Lu_fSuybINp|ac8h6al&sk0tJ6l=4f3K3SaWuG1nVOkMdf2GA#NA4n=mwG4qJAbrB&vb|l)`XI>}x3oM>7H!E%N#!s5RHmZQ=sI$Kt*<b$123T>&WEQIx7Q=OVf(24+sB-UqV(@P0tGPsS~pyXcN#S@&^M{=17wcasgjje5I&Mux}^Yf)Z)k2X){GN5Sd{rSel<r=Y2pc?6b{fv&ROcP^@R?VR7t0dk_Lsr?0V250}HLbH0Cd%u^+n;0eJ{tCFjk>st_sB0pzp(=GGO8d`!<2CWA}tR{^!>?Zi6ZBBB$d*NP0l&){I7cwrv)dDFFaKMPoi-l5Sma5twhEmPp;^^o%Eo!@vEYDb7>7h<T}@qMP4KQ#38X%It^o8M&UY!o@?umwPHQ0(5{0HM`hUoEcNJBpElza{$;yh4ea^yI}=cBnfQUgbo&6XL1s~IP`Ya-DxO}WK?RGyyKwss-sWuka{z=OXm8TU!-t5Y?R~pWE|9a-YWHiw`*XCPKOOoRca7dS{*}wH1=hwgn+#fgxLUDezjznIB|vz)d?t5(Km_&A<*UDlIyF7Y>!|wYKxf#W*TcMG`lr5){npoDh@-dJ5WDxM2)G$e01;EzrhRUQh%?|<D>Pf}(<j3wR_>QW`XR*U$CKfC19=+T<f)MNA7WRM27e;LyddBQ|L#RA>us`h;MC|@Uen9f)!J{XjH^J~#CV#;D(R9A7JQkLEZbG{*&ql=x8r6Ul!1SB@9`pYH5nj|NFH;DD^dV6W&6zCTQWp-nB7&O#yKJw12{6IsV2P|vw>2nk;;6AhmWxextK1SjsM#_be~5Mz`I@b(BL%G0MnlxTAGqU_Jl0BfZH<b|DIAnkW<oUtdM_XlWV+c2!+vqy|@#582saKtBO}oaCxtsIV8fY?~JDpcwQiC$Tw0KJ??)~TI9`Bn!D%l!zKVolWZ*O|I2-gFi6U}6k}w~92u~{su;gS!#73(H?0W#B|%?L#MB>qQLk@^f?774?S&h{jBr7hA#!@`5nGy6IT^8y6O23G4^5FR!RUjeo#OULNN0pPo)Qu5&9KHnfJpVah!`C1fdh1i3?0ct;BGHQz2$G;HFz9%-fq2F4(D2BUL1l0wmrP7ADl232^v9^^hBhec6UTyaKtc*HfwWEfbsNw<{Nv1^EES5kqIQU@MD<ip3OZk5BEq0G2xx8c}#F-0U8-=HpWjGrF*Y;^{ww%rW!@cgbuhO1P89ZV$_>CTh-P-s7**}8+LYOBT@nHU`jIme~ON-xRJV)^#m1NKtoCHp3l&be1<E=zBgtbULLT^+xtu>xyEJI!MKNsKcENo>gC|O-)g)PJWwO!5dEC;0+AH<Fs*G4W1(Amy-Q+JK-{@QvOBUdY6MxMwWY-&9i)RM2I;HRI#KF=r!*@}iUFrJK9CS*c#Elxj`X1As9&osn0k@%ujpmud0SV8t_`yQDdO-Mfde%u5eXV=!&qPSp8wTaU(qRo9LX=ZWI<^T_W-lV0<EratC0Xy<T7+(?WS<T0{pV5l6wgBx|pUXc61|=$9rqS%Lx|{G5meZ*c10@5?h91WFWVCTP_YXr~ju@#{BeS#Ict`I|vGPsEMicL(n~({}h79`m=9a{z5hUFTj6WaX@VvOb!N<1@-{>9PYrh-2EKbrZ8;?0vz-JwqkcR5R=;gfOLcmoHr??VjzzD<UGbV5iwJzpV@r){$0r%c2!lK&=*?S-JN81@slT9RaI3m18D$i0B8Uucg_bzCXgO|QF@33mN2aTHbNXPb}4riL$5i7v`$>02olLX74bu%xo>TQ9XXz*o)OC2Qvz>EOloM6wqZHx>3b$BZIox2tH_%eLgJpn$k`h@Pdc$j>ADujTxmk~u;3YWTF^@YtoXt_b8Rb&YR@<-b{^|?QPs_E5FZ%%VJRdUcVE3kO!MpYJXL~&Mym@)Sf}!@zjKaEH_qWT64iZ3zoCkmi|u5KP<&!eT&`0g$$pxbm2T0;G-ey3pYPA@TRhhw%A6a>wN=DQ$pmgKr8HBn`sa+1xh$?%(`>aq(GWdOe7RMw&TXJrCr90K{vm+@g98bGPC!NMyn&|!Lhy7Rp+lfEKcQl$+Hyv|w0y~Gu|3`Jz7mL+Y{HoF8{|=)rd6?TnpC<hc2a$zjMSfVtOPmHL-1nklWv~~klsz_zaAkgh817U;qyQ->uc1EOl%r)(e`fmS0k-{oH%P|uC#$6m0`TkZ!&pp_kOy{6clW4@O*fDTwPjJnxOjHXLeibmUzH<tZ+Au(v?=m&;3S;oSJw7i@d0m`?efG0b>9F3=9Z`!~)uAIG6#zklqL6;0jlal0=rk5s^aJ7z7Le1_1&PkbnY<lV^sOzjvJ4sS6Q2{#~(UV4li6&hNVN4x&AS+(&bhS?oq(K7{^vw5oK1GU;wk>wLs~wufUt6Q%yWUFT-D&%-1niVrIo7KrIsdhdU4QSG3mL)$k5Ns`4id@iYul3#sYvly<nw(&>2L;-;{@bw11r-!RR)1Eb@7zknPe@b=_>+6)wU>~9TVE~kFB3`Vx^KZ5+upNQoEC(kqoD}ntR?6I8s?UypWJpIS5i$Q#o{PM-$DT8~#@XW=Ar&jK*Vi|ub<cHV?YyX`=Y_(2o9ZIgMg&@`0iSnS+DqT*U~O=A4Ebg?QC>x*O>h}Z`lb4Svy%n8SUL4Uv;0XYSFQrye-UKNfo#jzw@7PNa)AaY8PkiJ1lh~M!+cxab_`=DzCJ|VNCZtv?)^A;1X0;`V<XK=3^D8M_=&f0Ax3qQRoOy@?+uA#hy-3{AtR8-Z2FM}l`eBHCy7DA*(exo2fAhj6iyJ~AgQqv7zfoONnN*0;umD4u<Y1+$)bUIx*;>dyn<M)P`Ko<SUK1Pj{Xd=T40iy@6RQ0*WS32(iR#w^kG726zVYHf?}(JWfkjy-DQ*Mv`tj4hF(H>ipWxBA|GE2_HS#aH0k>gV99h!erqP|0V|xU4PIAIAbIEKmiWNhT@Ah-(Xy`#1Xc@=fJra?W=EtF)Ezc=gQ@7~uVuADRKGkwnr_;&Z!WB<=jTtCZDQ-s`DkXLbkAf(`gBV%42OL;ya!liQBND7<mLso6r8}fBhWX$jT3qk`9lB77I;JO?oziNSlYL98JzLIOxE<to4^X>dGYA4A3N&`asrNr@#UO2@^DNAi>s9KwTkGsI~P^o^3)A#F=a=p@==rjiE%g_f{a}&CMC-EiP~XB3=R2}8RJzNP_GG?4)7~Ni^l5Mo97Q8;sEGq#7D1B3w3cB+e$XVFAISCiO7AR%;(FlJJxwhtCc}bqp2#@wNr=d2&tiQ4@Fs{WW4Q=q;y5sZVF6Eqq&^q?`j4I2^Hm+^VD_CE7ViDHB(4GBHfU^$Ss341aWeE6N0-eSMdX>eYvZ^^YjbaIX(N1q_j|xlJ-76SmMXf{$<heV}kXs&Nm9t(Rg1ySA&TitH6w#2S*#ExcX*g8xZ0RI4ZLPoULcST%)GhvShEaUqQ#fM`s<wfTc)sY5Tu`$ALu|=m0&v7DtkmI$qNs@wwG&FktP0Ul!tjAgC(<Pznpj9marx5*cE@vxWWopUWcJfyZD>kOI7BuVXXxe4)8VHtQ1*-Hpc=b~A>yLk{F)xayaLt^tUm#U^w~UKl15IqXqca4NVGC}8}Oxls}JFG<EOE_W8tHl<pT)^M!`J{$vM*pR)cTj^=bs#AIqr$DDrKODc=oX=_yRLCJ>b|laNqAAOZK3B?yOTA5$n~4l=N6095JKRrLeigv)7_KaubO#Q>&N;qd9;g*0s*cSp{i7A||3&oNM$#WBly$wr2e+|{S=B+GMF9+}Gp{q>4G#8h0UT5vvhojoz-6X$zLrQ}8f{XPBd4MCl6Gj-x8q^cN$`n~WMls49o6z5)zupc26kB!_h`EzEI_)Zc-0IJPyS9I=MWFuz$tHPLr0~nK(IOB%xW&gKbr3fidI;kn(sNtuzQa|!tCO3?IknLt;99pAzC1iCA4K3VBRANxcLDq`cJ)A?aA9T$|b<$?q@qx^QB%J7>Y_WBLvhGY~c>_SzJKF8dxjVD+ODKY%WN!*YK&CQeEgu$faNBp3@C9F|VCj82r|zEL_CbZiyZlLJRQq%Alq@iyiF6&^p7IAzzcIVvwWYGHPUBw#X1e%40u@c@3vOqwO$Ca^ApFX*vri@Ulf&JP*`-1Z<Qp>s{nd?bm1?L(kc3^M=TU4N|!PPn8acpuuVw#v~Ha;e(}SZC2jSM7PK66Hsm32dqjAu8#^x;1Z6)F{|heVRkM9S<%wX752nek8X^{LxHM?U?@bIAx|auu`x$#iv^j`tFp)xiYG^Z_N(ck&EaBH2xo_4&sVCk6k8s?i^!G<h4L_vgXWVxtqJ3pT7`6L@8mb;Y&|Uu9L@81R`%UD@lS>A$X$A@yvchoBpa<#<w~Yi^gs?Qc1iPPl=q4URyr@>VJ@evOA4aQe-W%Qn>$Fe)B-ErCH!_mHoI6AfRHX601AD>hNI5t*UTiN6*NEzCdfWr^LW=7nbH1V4XHwn;{`#M4O7DHWWm9WbthR#XnU^T{4Zpkl^j@SOvX%9Rf^$~SJKlEXXLW?LLH(X0NfC*#q|x%>+a#f=T`aEhODQiwQAz;HmY$4SQT%rr_ZxEogw#R-Toj&c&vT>+on<=zW4Ohf8otuxxGzkcI|X7IMiG$e?I+?5Lt5DnL+<kP7UCKc3o?0Sf7fiqJm6yXC~>D{NI$6K~(;-SSgB++!%H}nNa}|5emIs;kybWJafi%MgTHdS~nnJr<$1tLgAB7cGsZrP!_j(lh`uET;^~do2Pa@6<y;tWesF)^Z;F|Dxl8HKi@Ox&biF7Qf>{n8LpD-mWPrb5SLzZn<i$;-&H?v_<{m~|NNp+71AWi=CHR%r!kPXOoz9py2_l<Q=KdUwi_>@==Td7#Lzbqqw?e#sjk!#x3E=8alp|i*Jfkd7UhIx(+rSkABKOWodYg@PG0c_KyqLs-3fmukDF`UyEep_0QQX+fc?;a%R(quV`#GpsZ8l4>NI)T@GG1k1Eg_yl^4y|$f@IDDuv2tSo|ybIWJ%gwj3kakwHdFPI7fF!a~Z`7AMd6#1XRP^tZB37iv;ds+;XHGMjMNAz2Y~^D`&$1o4U=K`yv5{T=X-znnn|>L;i_UYQ6XW|*PG^p$Pj+os2Fy|xDa+LAymA+fP5(k|Mls=15hu*NI5+m;o^aj{ued&&()nJ0RL+`vRv$f6_X3cUG}02gb2%NQz7s>L-xl+bU?E=hQ(sKXvE(|q4Wy*#Yp@MjRtX!0Fc$?@l2kYi%vyssqzJ!OpAxcN(Do`r&h$?iu(J&BokH@6vo;J?0=AzHp_V`39$m}bjI17bKo*C-XmS`CZ%Uo+|qgNaNP&=YYEoKIXe1p5TZ_`Z^e-WK!g`WndOz=8B*yxLrxrGkx2E<XTl#h~3tWDpQ=WlOqv6f1tHx9lPmYNtE^qI-Xm{B$sKz@Z>|;U|F>WbxdWg45}oM0c<RvKksty9p_uHLsh31s;b|C0K5TsD!Cq(CD^G$_%HXI<H#aZCOPofsz(wMr~RqsOq22=Ivo>Zsygd!=YXu&z$O3xsamSklwj}HmmikHpi18KAqUHi8PypXooK}J;v^coU~F({4iR5C1Ie*CW8wyMo_lZcV06)-+WzYLUKaH0M!q{B7emhnZcYi<_iqjl_9_fa)*k7nE5~4I#D9^iMOLu`BdxFEPi>$7&Kf%*v*|9tMBcc0GZ>Pins){g%s^$pb5m8$5OO$^aDwpz~B3Ace%|p6bAQVAU+^L;)ORuX`^UysBZthAYlS;LmOuM$7HQ4hHf4MjMy!AM?5Vlo2qG2r3cKy=@1!>V0c<XGbMqE#j|lvFzNn#&JqOq5%YrI!7itec~<7lg*Us}n=wU<(wjw%x>=c+S}tR2%cJwKkJRs0Hp8Y-Rk+DfpcBw<O##BTv^QT=15r}UBH3J^#R9=}Pn(@YXtc3^C4vvHCL-iYsZeQ1WXc&zL&3fPH-uy`s~qiyYMf0%t4$8QxMOC_<kUUm{X+>zQnh&R!Vok;F1ip{8V#AGP6YsqRJ|I}4nn@*_7q0$uRgoJ8-5pkvp#fAi>@@L@J;N4@-iQXNmB)L`uD0sa~O{C{^4lGEHU);mN}ypsd@fcRq*sL&H&d%xK<gjVZ=@N5;(ZaKHvNpcm}AZE43e()HC%zVJ-^e^3ke0S2;K_#1;Vas><1njoxwfXuN_p#PapR_l-#EgM}M6$}oeBKq;1Ifxk%WwJWzLIN;`cM7;`?GH-`>f9=WY^ic%!plT$4slSLzr6b*Mvo7qm(!Xj%P*B(z#Kd3`Gm|Y<Ypx547qSrg1;ikGk%$}98VxC1$E{oAlzNuBlL_h$EnB_324RRDX=!;<Y7h-h1Eheu`DQCS@YVegMk9_Vb5?P$B!qD}$bG$cK)Hu?c7UWWMA4<2sFc|TjOz>SaGoyWU7^-nxYzC=DDPM~H5+!8@jXJ8h+ysgAR*6~k_5TnRDdlpM~N(j(L0>7N~H%6(O`THU1_I@jq;LV#@6`x&^~t6u^ekDWfQz{Nr3c4o#gKcn)TOY`mafJVvfK!DHOS^<}>#skdF!zpt0;kz0oJ>=kH?l==a~Cw=xbrx4BATMQuG>m<uebFFVz4HL}Jp##`i=Y8m@=h>^%#w-N9su=y^0$wO*|Jc?j=B_TcU5xjSzb)W+X)5+{iFG!KGRVUA`Q634IMwNKa_v!b|b9y|CIHEBBm|**G^LU-}8F{-;CLur`5Nxoe)bLpsp7kP`fnIqjoh@g#veCt!N++NdIbdS47VxA?$N~*&o~A7`D13+lk`t)vd9uY*K1<aO`njG>?qiHU&&gaWhin9$J_dz1ez4VQxX(w3dUXQT<qYmg5#jLO3-;S<Q?zKB-|8B!c=;h75z2eh?g6iR_QX7+OqUUvk0ko!UAYHK+vOZTKHfcC9w@hpl*swm%hYNCzEw4-V}Y*e;qxl^)l4AxKgjTq3tn{~7uL4fk^)A!uvwuRgm5;_pnY=;W=o>6vid5MH~(u%>ZbzD;k~6gJb8q7>fDHyW5?`{h|mdGT4!?iiSUIFwOc_pw>}zEaPty^N>8PG>+ph)C1CGDZ-SlLBu>N|3Vm@ZOZ5Fg_F}kxhJa8zv0*l|?~rIeB#79XEZrmYO;5~W75T`**XuM|STfO<AoAT*z>D$nBK)zU#MbO|Zn|(D_Q^>=r&yxgeSTD?blpB-qqeCH@OV*=<R!fj2Gu%O#JL5*1d7@QX1PUP&2N<ub>X<th$BpRRN4?UCT{r8rslJ2YwZ0g<Sjz<#r)3hR@~k>qIfcBtzH?XqlIc2?MHyyVs3N-cGn%k<4`0I>6f6Z^NK*ECK^U;EMqlUsqm=sR8UZ23@&oGegq})3=FRYiBSwp^-@~$P|;ry1z~$w=nLIkW|&c1<Rjexz9V1~$>SxzKRI;ToO&#!j*@gTRVp}H%Rsqa!nC-3JW4$?4k_WN^PBf1c#iUHVSt6qTm1#gID@&u4h&ta%df@SkY(aOiw23X6k+0ubDClNx1j*=$`D|<T$-K_z|5>Ghrv!q`;Uz&O^hW}z(XT275<%#si5MC3!o#h829bAqp|%?Fe($X<(|TfdC!!hj@Sj`UAlfQflJn3uwxC6pdP-{lV%~#r9w-JdDM&7zU?q{Vd&0i8`V2=Lv3Lbwcc{!GYbuWDy}wC#rTUpan#0N8KEBO6~;RvqpZ66#KF290(RQTtXyeB36SAKNK-ht8ZqfPSDcK(axusiF8GSQ;-XE*b2t+GzBkA&(L|-FirF6dEWBmd$zJK?QLhDrMbBb?Db^v88e;`$ArxU1aJ0Q;Yn8IQXH{vXKlWYur}LbB623eWHM-TnnSBxwy39!8TyFgeYpkhlHy>sdxdvrStuBwHkhCO`_(TZqPf#uC`?B1MAN;xScr@!@k^PYb-Bppu1wJR+x^7RA4oK3##>l{_Ut1<A-}T6+!NP@>CYTc`##oTzMY$9XP32a`Qq{C<1PL>r>Iw40J*s=SlY7TNA>b%oK))US2jZZ%2gkNUWJpCT?eb=oyK|)tf9>J_(ZNPIjL_+paS{X$zP<i9O;ITqPbif8prUTr841-#0>2S3|9sX?NrAz$MuhA{C{)wdu~rcMZZEK%`K=RD)l32;(C%nhLI7?}2y*sl+hHGKc1M7u2cT+?PMh7fEu@GIt<Mc{0DHQT%IKJPvRY8z^MZ2v+hgPlxtsTI={st}wLRr&h%Eb!(W^3CV}ID&i9)I6>PwX5mfiJBx6~amaleomx3)A@Y;&}=;s}crEBB1Em^uk~uzffu4Pk=dy`1l+Mo5Ot1$kB<Zfm9wqSSlY@Cm4`UNVyHzwt&+q}i^lA5W2jzTx)nd+>&aJ3^nmvrFodAJu-RfO4gN<H@0`0UStw?Lfq7r(7>8YNnGeGozrTOimP>0#XLEK##Z-g`iPF`u}hF0QzZGB_q`~Mb#<~Nq_-8@`#VHy3%I9=q5dxxDieU>FzZjPGLd-_{MOG9wZOle91KJHiuATu$pXMPgC2UI7(4qIGK4TWoRRN4xY$m_R3l_O$DB?849}xgeD)@lIgfB5<gGRC#ebRfh{eZn%?J8!;KCSR2Je&G%UA)yFz}zHz@{(O7OsX)+9XX*ipZ<3$oI%*AOhp=C*&=L1KcTN4wbxS_|_{ore%$rp{^>iZDVaI>X?_5-l^#bOib?l%~Lbkn8APJ%<%vwc&MO#^h)o>(0Vp7STv=uv)F<TqsHMdi`0TOBpuPF5vqE#)u<0@u(<$AatP|_P}|$-87dv!-a&o?1WnL5nHXj&(eDvg#YpD_uP{lZRn=x^IJ*P&pk(&sFBwv@HYR6Hj{f9A%@XegJtHc0F+werDb!a#zc5%&W%hP^&3~oOqfZ-F#Ls@=njMFE9M5M*3kLj73$qlpMIqO@3v5fP2i<!BN~pj^M*?n9p0k746S3}rm%e0CGOoyz*Wo(3;}8_G(gu$k91dvZKHeL1>yNzJD><=o-|XG--6Q!$NkB+09_f8jGdyT<;{<lg>1Qf6r7!3$}!yBI^lDveeV&hoG$hB25l{g&%v9xkhiGbYZzcqfn6)O{x|7S9}0XzOWIUM+2X+_x_Ji<J@=*=N^k@Ijw+lD*XAEfHW)VKMu{r5$M`@r!m4({v#ZOS6*74Bv2s@I&F*tQ(B9pXo|WVp>Hy9K6Og+J(hs#6B*huV4`t@*Tf(___nvD400#j{lP2f|4(LB9c9bQJa0f=&|1D|9hKCY#I!7ZJ!4`7Hc4v6dZU_3sky`P0XWX`Uod?gwjF#kIG{PA__7YtBfRUwiKpZHOOB;X!8%sH2+{z5J5NDp4>?jQ*3SEO#gXNaUo~&F35q9MS_+xZHs~AP8qS#!vRcIOnlPDm@a8HB<$?9#&R&-kmC7kXVXc@VdnqXXBl0AXx6}wjn5sB9f6+?d*DT#u_^N_gY7}bl?S8c_=vNB0MPs)K^L_83qC8ae7db+w5skih`g`nIW9{mdCLUBgm^(Hlrzz;QA2;EOa%)S@K@!u2Z0#1`=6#6ig%!C&SWI*FCF%!<YSBV*j<Ny5+SGt@grRTZ(1G81@X>y_2o6+NpGw92|Cf3Z=T0$d8>V2QI3Fc7z@TMqUE+bNyAT5reL}eub&E5}tVEQqQtUSodV^l8j@sB~s;u4SzH#g%Bw2IOMyE{aJi1^Xh{iO=`2=80(U&oWOD2-fDRUdTuchwB2mPE48CoeU8hgMuz9kP!V<&?K%Z`tZd6R&gM|HMz2hjfY9Mwf&L5wc8hMqhC(KV5pDH0xYmkSqj9ZRn{jL$kK?*BnrjY9BptVOD4gc?i;^QvNRp_1Dw&#sp|xxQ2OfwA`W_14ZBJztU51)~w%;*g+(8@<pxaGau5D;Yi96T?$@!|J!CB9XlC$-zBKoIfv-SEq^qy3~L0de2!V}NFY#w^})!5bC_n#@-9-CRyQL&I@e*cUMqrka&tC0K)&KE(}cgbGV|W??>4K?mN+MJWCSkv*a8d_N-y~6=-li2Qp9ew6i#c)ea*-(c9K_jGXHssvEW*!mjT&A9&wmfOVGhlI<it$*{k~&-YwezWB+A{2r9$diz;A#rLLHTpEg_U*Bs4G=~o7Qa>>|5XVb(^a@asO6s8C@!PEG@aOvuyQUm>FNSvQajvPQcnemVw@U!ifNYJT@ilTevsicK_7cvTjOc(MtD?qo)`2lDW7E+4(tiLxwyGAWOt0w|CDRl&TASxGNJx;J@yvz%%-2HwzPRZ8^4x$R^7YGv1bziwEH=bc}t7NV;)B^2<N#<xl7UL`fuR|l2bb7M2Iq+}6-TARekgr65OCRXx#s5($$jX*=8CVS<kjF$uQARL?GQnQtqd%#icjhd!KwlRlgu(DP@&J8cvs%2eI}ify$z3UaCE7Clg|jLY&GP+k>)%0FE=eeQEsWhvlrwq9@1~CJ*Cp^Vy`%7+efcY1oVP^O-}IVlaEwXh<0pqNDq}|jSStC9znCk{+W<e$Dg>4)5U+4j8lP}W+T{!e3Lf5y3VAnrofH_tKa`EvE)df{uj;bawHb%^d@Mtdf}Apw;oQgtxu$$^JrHrdqvBz4c4JJXUE#kTC_gKpkp02lveY+b>>&q>`_r}`&an(W535<-*bRMD?0e%WJFD@i8y1N_RUT%#q~QIitW)?r;zYLTGF_mRo>#Pi$No6yHXcZXCkoh6*whgZc^uyc8R>-2vlGu}2oZMdq=~W8eogMaj9=Ke8z!+`G235PlTG`aDeTH~=p`+rWg}NY#D}J3^x7gjiDd=7LFemUB6meIe_5!B!myRf{JQ_r7Y8*^SMD1Dwl}I*Zb%*BWJ%HxED+Snq~@Tg{@#=`>08#D!N`D@_3hinF2EMyZ8nBOua;TY!hhs4UGzwxmd2SOnlu|P7V|ZgNKj?!u}sok^DX2gv)C-gG?<Mx5aB%F-JlPFAI74NP!u5es}FBjpY<))1C0wDDgrj~GjbS(t>ivNYJR!#&9LhoW;`EmT-*KT$*_%tE({K+mC59V)Q-%*9P$JSg01?d{opy#{_XRY81+t!@v7=xR%|3g^@e?kUBSt6WtZaM5Zj>N-9In3vDn!jI`Z&~$IC>LbpOl*g&yHX%VGnrxZOYJ=+3p?;QHdE+13GzA8hDvCPRf=+2CJgjE^%~Cc5x9khn-Lx0ReD-@sv;8#K~+2<-&mW09~%RzccN-&9OCwlrM^Ye1I+X=lnIk!^0|>`sAtxxHzp619GWdZzR-EIm8ZE6cV%TU1|bs9knxgWJ7ak#VuAv7g#b1~rC|ObHBs<8x0%7rN$`&#NAJAk1!%@=khpNpunsFs`<LuNkKFrsfy+^`>OQ@lf8aq~{$fM^-<_$B+6Xj%kwSZ(UPi7J`KzFPmjWXItuQL`r>~>FwrpMTycy#T|vl1-b|ZsCBtF2*@ax{FqQGE4u=fcfPAeL?6h((8hch=^FB-*}p$`4=B$gYQ%w8X7;j_jH<t@T>xpsfxc!EF&y1CZWS9hYc)+J@J?Vlt9PWC4H5v3jCquuV_6y&Mdf%(rb%yA;RbaC(CNY?iqBcXebJKP`v62DBrAoyEhL*p8k%*2+&a1uS%#bRhge1oy0X$pUSqe#c#=`c_GC6?5?IqN^TShyscR0(gLaiDf)7!W)viw)s@W^>gXI>sUvcUU;c5r$O#o63E+SxA2k?fdn%VsYk1hXows5B_OgZ>bk}0K>N^E(dr~u?S5RL+~c`vS`X|DQTWa@P7ds;x#qtdKU7>)|Xz)5gb<xRhn?pN6Yxm+AZ(wvtDbin|T{R@J}2AFgL-R9B&XsBUtq_J4sOAPV(k5-xW+B7v$@3B#5y{RKMF5>Ug{d?i_KlEE(;i6WYC(lpK*WOM5u_~t$NWGtsqH2y#8Mcm@3zIol+?3ngGj1u?YBppv0fU98!e%y&0a6eI2nFI`k|a@<$%%~R144jQmd1ES6NX3;84(c?Ns=VX0cEGEh`Wm0p3B{c{FxS9`+UF|QmD>f#g*57`zGi_*Xom@00>Uxv-yufK#`JI81(arcZNi%a~7@9S~810oC90)xq$Zrg2^U5d)lej!R)d3gF=@oWg}r2fN!mLQ^4w5eR84>2f>GgL<e3K)BcsmUJd=4cK7XP4qe6dfNOA1FxomP{yswH1UNlwdu;PiN_!ibmb`4(<4p=TZiHeZ$d@xUHk-wobLToK{&O@dVp5}G%@b{EOlF-9uEB|1DKpenQF!1>rC8-FIubRGm~(GkI;h?7P!{|E(RY>f4nz)1uviKVbie8wTpHMYys!6$j4eRd-VwO45JgR_9_4r1uNM256-G1|p>O-n)=khlHJa)<G(g6=-6~^ID$TBzX|o9~?-%+<+;}LB5hco|(|AglgkQ1lJ@Q*ztA;ww4CeEMz5cq`;YNy70hbS8T7Vu*z)4)vZJlMYBuo~=-P}>Zy2O7yj9V#9DHwdJtZufN0c(R)Kp_5B(X5>3m=?L9wXAbsnn(-gF-L3(u7o{^DHEdhA7;2r1@_DeG=rev^xahKrG>I!D0x&=BcToLiTXOt*P2DqRE@1M6pE`4d7dib#0wbP&9DvdD)4D~hz6nKfAbc$?_OhK5NN@v!LEZkX8yf0>SvEob6sRharFSQ6}<qmcp5;)4;(<wd6!q&t*Z+C=)j2n*l5i?T%aaQnAW!pD<)%S%m+JYCF(&L+z!P$InZolH7_==p=2gKKVH$vJuwTaSp(5@AJhx2GQNF-^(x~=K5Qn|b#qB{#Mrb_0?mh^u3pyQjSx#lu-FPwR{8^gjJ^0iwYFm@`jWF-U6i<RRzt-StDai?ST|h8>2@?AVTpe)7&<&N?FZH&Nv#0%AlbqGseCt?mw0atT?x#Ob+&%r+-^NslI)`knJvdAc`@^fN;Zin4^I^+8?{Oi1*%1(OQ*&?6+l#8<He**4n5S)7|oP--0}WQQbG=r2hz3VuQ0)0eRd$uV+80g%q+HG$0`KY^b(80w^Zr8-Caf49lY6)7#T92CdhO?jH%G%nzLPUD$3nKn3JgTb#^4SB*<Qd!-oI|E{i_>hx(*0iUA1m@32Z9PVr7kC;}C*ryweoIy1K+M8KCR9V2qP;&OqGmLgKALiCh}1Og>08133dbhmcZ(v?DuGeBrY2LnDm=7w1Ps57rmdm0z39nF-@njl7>F}D{fM3W(gF|Sxtj3o+8KJ=$d=uJ?rgFJ><%B8);K)Q+X!N(YrbyT}(;U#q(<)5irCn2oHES4L?k<%bn!xxCfatl!g%$yG0<cVVrMkK!UziHx;-1{;V5if%vo}KhyW!6XyovefSWz7b$zMl<=`1#)K!Z9iw(vQNaNG<-j3U#VkV0zwNDCbd`nD_W>1cX4GXmzYMo_xdF?GMz(>+z76N_Y*cAQD14Q)FZ@GpzaB!xywZch4<`^96h3AIe+YDYoN9do2B4y~L28SIPmxmPJBk{5~#6UK}N}p8|!;LXa>lfk5tB{;%FV8(ejZ{WuXW5})A|>81w$<hrk8s<e23a>=Li$O^HTnt5WfvSK(sgWrK<97<6yF=N7ZC<M>#zp#{mEnWOrL0)K%HrC?oI-4@<KAiVAH<1yLyU0z92B3E_*qT05?y~Bdfr0e3z;;Uy&F1?=$R+}|>Oj&5Q(|JHwQCQMVmKCXuN+}TT4h-?b);phN>bq+MG(N96IGNU=MQ@$Hs%V@OG#fDEsbZ<bP?~R`vR(A(z?uUE-3d($Bdx~6mb4&%io$#bgn>0#z&ll6*JFt;AIs;@MHbbk>dvh-7X-s<-w`y&BPxvSN6QU#G%4)Jw2bD<%hO}oE9Mac&Q5qKJ_y)N<0;|ItzV85i*&q8Qnp358ZmUt6KPAiUcWOaS5XOP<*mhE9F`k?d6-W;1ZH-K=~uY_R6W=8pW=}ifd>BB|_z(ZfT~cX9Q<epk#3aENHj+0>k53=!Q=q-yS%EzZ|=otMQm*h<JtU_@hp9tlZyO5QLeUvMSE6tU)ssbGb5ZqQRJ3k)Y)-QV(w#9K?o_`5(<w&Mh8<94+a&915PFSBpMXXJ2xwmE_r-pyWpla4&8xvasuBFDTZaYAhs=&;XfVAlBJlKcp8bd;;h)Q*kR=Jl0Il7}R=s*^~zEZ*4*Z{0XOpuh<CHzeG(<gwS6ewkR&za<cfZ;%F~`T?S6r9(Wi#Qe^i!KjTp<Fc4|z;VF5=*^j6>>8?$fj@Jo+Ta=j4`;lsbws!=tx~6!XReV;+WKa+H&^iTkHj`-S+Z1Cc0WQ5GBVdn4ntSR+lzY}+m`vBc)FGdgqzul7bV%J=&>|pskJOn?sIqGXcGZdvoH49kp(i9mAqDGp#tRYG0mxXN1e$ZVe#rQU-X$!NWNK;*7mIMWK~{K16m{L^PF)b#e6kOoV8*K6MOC+`sJ4@zEOm|^Q#m(b6*D)rWIOFC0+bBhF-!BLeZ!@9t!`A6;80TIK9ISBnn+3rd>Z<HDMu0tB7SjNI<V9SIBLSynC-$Ebh6ruj+SZALK@NMjvQcT>&ejk<vAdw{g!>kQ}mrxg?eEDkg}sEtXyhjt@V&RK?h!g%%sLsx*~AP)EbZtasMpQq2e29Hy#f$YiIH2;ht!c!}z_M7*{QTsC4#2(2?|Q=zTG1I2@ZNL@|NoCBqTm^yQdAU7%F>@U0Xq7S}z&zX(J}EwGV+dROs6?2|PF?uy2gGRm<2Iu2p(uX6&L6E3d|M;={zjl=R%#p0`+T*p&p0^rSE5a?MV2JT!zn+q5%as?|O*c?;^MUcZZp^<Bl)#Z>dVZ^odM5LvKJX^G=W}1OJF(?y0pGq@i=|hks!28ZAJ{W_JH<*94r6@=ntED-D@s3_dIPq01z&7Fq2Y?GD6;lO4FW?)8l){<#3Toi*_a*o8XYD|=$pad}bR$OaQrsNOz%%fi&zcIq$KO@a{kuxlb+)$`to+<q;J=mz^lErh&sEjX0JolSJ5mu+$aU~5calk_%qEni!8E7_o`IjqX*2>90vH1FFIk)^BP<(B6o9|Vq2AnBe5o9x#jgEaHfvNK@zGs2%c!xFegs83u~Dq^mfP{|Zz*51M^7;69ZRS!a#Udm<BJRV<BuDoL_Q!J{bU(;W!^{M3CEwyw)BZ0Z%()tF{>0cGNRa$ki3%jN}ftd$MfYGJ$>Gk#adz>?{l1vyl76UGdZ0K$xT2QOP4F6b3{yzUp-ee9u0s<E0<1{iuWd#f6dP9OzAHV97zSq+vSMU$xuz3)SQuWbQ1)6n_}n(XGI@VRdr(%+KmU@es7AA#N){-h`}sa^L*NQC`w8u{bW@2>9V!E)Ex25s)SPleOiwvhT8U{3uj*2ZhRr3yl2!=YLYPPw3%~0D!Qs>dD_%H4>~nU<E2pon;4ZU57?Clcdw(<q&zWI)JdA?VHTr>=EbYvurw<$BKkewTsh%T9@q3SWmMWW(0ibj$CYO)$fMJ&xOZJ0&o({ENz&9=;lVvk+hAV2c&4VBvI$75HYOkw&;TbB&u$9gMmU`&Eh#DKt`RPhDS0|5vojw>qB<waN#sJX^;NnPlXdCwrBB;@aEx)2%WzVtq~ky?7BnXa!~vQ3F89>f8YOmJM%ld^b)ENPmyoEBjml^jxTM%rHcRGIHJMu>%@qtdohiK#G>}kmp#!OeDS9APxilJ0HTo((OjI+2;t@)W!f?fhbdu7cNGEfp!)YQ+a7;j4AdvEb(+%G)Ga>x>;U5=EW>N&;k>LVS`vwT4W6G=ogbmU($(x%Q#K&og#1Dlyc;Cn_p?e49{{B5(R^&L8JcwY2h7Wo#4itENjN7j-{@qu0G&#jMb}x)Pbw0419PYJ9Nyz(U$eim!f^<b`NldoKIZc+wP`jZ4ocAiiiP70L6xt@;Z2jHaCb#FRlS(GM=otkzIM(jrMJh_AyLW{AnnUkOcEx?5N3-ky0MiSmU5~PRD+TPzbtxkgI@9-ZC1iRN_4<3mOtpNEb?lwugUOpUI>z1|pX7J#)-7r)*U_@hX-N4^^F7MCFrM>Y0(f|NQn`|(i_*3hKI{OjS@lJu<Zd5imD?YTUs!jYJeak<m6F2GJ9@hP($sPBQmmaAwAxRil#dV%YLP*O>9WKiNuVh&Pcl|I+&dQ<o1Pg?%Z|PGrxJDu9u2unCMX-TKScK9jTfmeq4&nkh2^nIp+IfWL5FK{Tuqlxch#0EMc;HuOq(+p;mfu%b&C^uqUpG#!QCOZ2hu|Bbsw$zXe5^>ElI<@x8_52FeVV3sckw)a3c~G;-*g1oTiFuD5@Yh;&a{R>GUC?(ng}@dmc&^)JfWPT^EHk1Uv0cxtk!#521HAD@ZW0Nf!F+TW)NneBd*E5K^3FG1z{2ni7J+8BEAEtNtgMS)UP>$G$<G)UR2BSh8x7>U~<%Z=0$lj8`>cIz#R_t9I&9DbE}dH!-H>Va#};q-aL5JC<sjtd->DZhhLuqN0jQJr$^e3_OoTVWubA&!R_lDne{F+t!m0Rx(PAEt8b5KB4c((<O-!k*>^%GQF^&Hc|&y%tRZHO^BmyCPn70DwHS_5D7(wL|VBBkaopG)3i_|MUp06+F|GfS*IzIrnwluh7`KEF<8<TtM40td5}?Ba9@0Q($wvdc~F<quA+rR-(0Mz3Qok?{|kd1jQ}vsk&zRUqkrBcW*3yv#N_gTBO2;9*Tv$Wn2L2OKJU6kCn`o2rf5neR1-esi$!`LU_d$)B9%ss&kh7MAs&&U7qVFS-sedhkIcqrnd!?$IK#NPe_Y;rd-30|$Cl@|y^j4H%3ha{7i!1W<=2w3TI$zkS0OY=Xf(`1Q0wa&N<w2&S@_KD0r&Z(203HQv+wV{8)_AyiOIZSO9?|dX*d-P$@K0s6#C$`b+S^QH(L|6FmA`qUZ+1Kw3zz+85A?4-;zPW{G@C9^6&3i6XTsh5vxo_$i~G{tf%j{Vf`}JeQV1=m799pS9y!WH%&Te)YO=!wEZN@Za=viizcW5hW3ZOD`*WL^)-X3Tbrd-Lh^@DlDscD++??Qlo9UBXps$Fl3IndZJWZ!XviR%-~bkW>dU3upA(X7xa}IkGHmCl_x~sD`2QB}?vuBbyA7>Uxr_JOE0306|0oxBwVee~)?smteE4v{0hW#H<8`y6E)ym?G;qeKB4PuC2VZt=m}POXUVrUmx-PPM2Z#h>KYW+1>MAqZUnTa8@iU1S{8&B~Y!~Y*Vw1$*FY8%)uZP#gGNCT-*wtygSUEzI<F&`ampzeDnUh8XqJtwtL<o%$nguL8gq(NNkn_ROGHu~UZ(P1hb#{gyzp-O;T64^!1c99AI7jAe;zrBfm-CZ!BBQfWQJD&G5QyHTsvPCGKtMS<G(^CU5yq&op-N~&M1}~9P=uO|5*+RdC+zN4W(L{Ig11o`s*uViL@taR58v+uDAQ#$*drvPu~{5o*KSsiMPr2PG*F1Lf^=$d(U)7UW-5*~I|f@>Wom?=hKM1D{|`uz`xB%Py*<EUqX6RuJVR_OuAabUCB%;s+s|Uu2}US^|F32UB*oxcc&X4qkXDS5SFk}h5WyR}ScMGQSHkb!l`Q#Xu`u~(^5t`e$qeg<&}D=x_a%vrX(4BEe=#Ys3lIlvh%g|enAjBvW)cx#+vi7sO@NL=`OtY}L>38~x9RnH9Yv)x6fqbZayK`<S8v-EWBaykn}tis9eY`GX%!?GO=oAGq+tBa=osDkA;a|xG9~qXl|oreA1t9}ZN{sz{;3Ps-84bT=wwJA@!E{&5X$(v*fljeqsN%_IcRZ~mgHM03O8)qEZf{Jp3fw;Miw@|$5|X!?bcTr$8kWUP-v=Tm;=&*nBXubr>YvN;i%-fm)(FsKmda<02CM^kjUfVcr+RfvmlcEB!R~fi4eq#f@Z)timN!1p&11rBA@^a5C{ev2r`tS@HrzHhwxBDn<4!gQY?`G!72Ml6;ly|GM#!F-xT8>$jZ`>$6CMeh7IsCB0pMoobe>v*`0!;OT4=+P#f|T_Wspg&#fvfq7r@Hfzde&)3#qtA$i_~d)expAo*lN6p@lMNt8Pf9i7WY6%k;-`FP|8tqtO#$+Lj49f&$Gk1-pJmH3#?%GhvG<!McfN!R#aD~E;++=k|PJuPytR(+Akxk2VYo*xPT{y;trLAGsYQH{?E<{`@{P~jw-(~%B?M4}<(wMs0*m(6k!VMu*0zRz;7N4J${o%%?t+J$Bfcfe`Zvhhtl-V@2~GK*U^ov;ALY+Y=etGl0QnZNfTdP%iV#b#5=lG^O7X;-gD-EeROB52yBM^ZNu`T6BEDMblok{32{F<H=x2}k~W!SsBa&G1!(=EI#bO8|<|mT)L4FmAks&sI{bwUm9#RkQ(!o9Y1B*MC{@{sWuY7o<C$Lus|*s7sqAe+3Gy7FeHSr6S8Gw~`nXg$|Z<ir{QG=5q9A-cbp~!J&$_Q=^w(E({Q5>H^vq?&(Zx?X~AVhq+`lO2HoF*_0G*5r@GmK+qg$|JYv9UDSPj6*!O4RMIJVIlIT2vp1e2*jo8!2k|kSQNRlmLE;M8TKf2Vfy7cR8owN=$V+v@PJmI!2;jpq9|kv)gdiXK#Bi^2>!m)OhNh$<xiN9o(QcFAybfdta`p;R%&!0mQCqt-70T<4yUgFuQ#$lb(EseSil#MGHv5S08R_DEV<>7ifo~sROE2@4@H=>!%En959La-G=+Lsedh9Ybl!=aoOm$ifzmGhIyGh8T;+a&h-^)mE?24e<)f;YT0DsgBIe7}cZudX1*V$f9SXvGg_X*>xA>ad>-Y{H7ApX$({bxVXmTSU58KzffDyNve4D*rJ@A_N@Fbtc+AYxP-xk2AZYOJ+xcW`6rAqEavXa*>CQ<mB_xPD|UdK-mwK%oNK4pS+He(WK#c?rrry-ms7cfH%uQZ|9BYClM8V_~9}SF)Ijtp_fiREbAb5_vaf8{|hZud@frj#Iq4{~RKzInu$n^7c&?vILM>76`tmFAsfiHZ>T>Rt+ODGKC<)U}zP?3W7Jd948p_gg!MJt+u3};-0fXh`xn824No@fvk$tL(b?!O%rwMl2ds*lM4(ZB;g2wT_-k@dA44YEvRyZy1USL4O#Gy#WZ%5ZP8u2aAdAY3$^YFJP~4Etc$$Dytzmyw8gunlsuQrw$uCtu}-B@dnSa=R1qR=(nUd|QWX=c68dUq)n5N=M58KsP=>Y02faxYe|P5GJk~0yt%@IHYS4(~UC<moqR9%!u%j~$-s9z1@w>;DpA%3_C+?5=FQUM_S{j~`R0B<Gc*9G02gLv+Wn+#;jb=q3&oB>7iSrJ6B*|8dRbL};84xs&Q?H5(Jfd7c#(;SZC}7u3lk*3^)-JPPKkcfNrzN8%S3xr>2J}Qmr{|&?<%-zE`_TDUT~Zyj3vbG0jGOJ<PxdN9QQK);1eJ_AoV&{^6S&zLZ7NKi18*4txQrv8F6=f(b(y_-Quck8u-0p##|_pDX+5JgS!dIOb$Vr<`TiQAcXQ<HvtOJA^Xb5?2Qyp|a5W@J=~tPyTrcDVmg(cHTq}x8`sLUn9rp05>NVMg(Q#3n@675nwGkG~gAdp4%Nt~Q6^ct9(AO-Tsq>IgON+XY6zxQA6`Euo8amlqEn{$`VeKI%jM@n=K}Hf@`xqHdo$P#Hc4l#DeHrVK9a4QP*<KJ0VKv_^v!x(ugyJ}=9&BaSArd{XI}5<B++IYy#O>@J)Vt$CM5BT~IV2iBzNC^3yHnbA>LMd<>S$}8a{3=z<}gNB+kzsqRZQ#`a{p`a!P!IYv=Zz+gfuY^G4skS^Fc=S%3U&uIVFQ%Koe?KRD|xbTE5IMIlF3(6~oFDIioL^Bs|`=qQeRJuCH<#CQOKuP|?K@>b;(b%d86llVlwV6VNG9GWczKH}nd5OXC~5Z(9sMXSNx98v{syA!d7zRfzf1&0<*tiqLYik=#EqwMR3@84dcJ9w0g$QI-QnzWsz+SJ<*)^V_UwM_#wtiUvrYX`u%MTV>URCbCNSm#=2Q&PdLvTg}daJ_WUy-<W3!)9ms@H}LCBw1siRuczg(-(=etA|wht1qf=UX(rowP*(Xq-hUk-WoEstIOo+wM(bVBKxo0ay#oq*rY`;pvnKu|FHQ}FMx3d1PVHuUa*|vX+QttxV*ZaxHT8h9dl3fmYCsj%{WT3tKC0qV$rQZ2=p~>|a8em|6FjLow0I(IW4Cht1G*}NShFrmMWtQ>j)E8hSBwQxml_0yn3gNllPg&6i3Rmy2IOGo?zt9u=e*(9vYR{#l%Dtt52N>_>5fgb)w&3cKm!CI0~ZwSg<hZzJUI74n<at!NBc+RPqmtv*{EJpVG7b-482t_$NibHJlFz=tpM_CAp|7gzyP320?B8dH(s26$d9m9Gzw7#ue7hftOe-FX<U`s{wRIug8gN6NLZ8%0i1==@EtC+ykk3M!rl|}wA{a-qRG5ud9Wh4ag)qP4#_^zZhgU>4T%_(pcSgn=E#B=lM?~y<;*(H8KF#|O%uI6e45vjB60wcT+QDfGq*=2J0?;s{c-*_@hy}9#Y>0+3Wb{*Wxp#y%KsiCuR}O;^eoy^jH&ks1zmKkMT?FU?5qj{(~N36E4XuK^^@ZnK4Vb^bPNj4gV@Mq-3_7&R<fXjF$Oh;?AZ*lXpV9V0?Zp|n~E^{@1?`}9}xgY*h0YeB=#DB1=H8V;^*)XRl`RoBisZW2W%%;N8nCP11$&ESA?4B^EwZnyMjO&p!Q?!0O)4*+Yx)C_AnS@;MWNd3k6*2mT;R7|1mV}r(&_@FOU83gm~NXHi__d3X5h(q^c;zKIn~=Z4^%A4l>D)LtJ*O>Ch;-z;6#~?U^-8UmZtccYt(CvXG{YnGu~@#5NW<H?^C7K5i_UKhD$}kYBp{eZ^C6j}R&%`oi#}<@Rt{+T|)1(4x!5uq<JuZQ!+Jc+s}qPSTR!YxCnN+!h4l^AX;4xR~lL(Hc-sHkmSL_H&vkfUdKqLh5>evPDVYN47a9UGNVc?0tki7_`Hc<jl={0BuFZlsS?J8M0{>1*%c9l+yB$J8Z$vpD6523}sY5v=S5pTFX>GwKh}zpv)elL88?gzztB&*qByjOr_8^#NgI>679Sg>7yBLNA_wln-3A15?rD4l$cleSBZVvjo2=dMi~s!z<T1r)PF3IMUlxZgn-6xBm@+hJW59-0!ZG&_YzeTV0hcCrQaaYwHMjkkVH%0;Z9_XJnW$vNaA;dMF&|B8q03T?Y<+`Y~^Q`2SD1~qgJ^?n;Fe3_tS=ho#b=sx|#9dJbEHpyg!!TwLw%O=A;8~bbJa(E-k41DAV0B4A@$5E|MF{<ySa;Lexqw^jTo)IWGnU#qH~daOVazbMh>w(u2L{8torf|0$lVOTDb{z!^^#Q!4;?NJ-@vxF1NdI!|1$0>}(`MFV8)6Axnmm`B+#hLKxA&UH!_y9)?kP;jpKF_N5+ZJtZA_(gw+e+UtZu<!JfmPeB{;t(@Xr<J%EmFC&G6~8yJ_~pLf(AQjDr|xTJQ%3rF!kFDiZ2V7!AVT;$1ngrQ-K!XTUCN4~*A8bV{nrL-<#cmZT?)q~y{ADC5TWg|T#FKy?&pIEy_>~612MN0#_kRw@o%m7^i9uU8v@j6*mZbe{YzR_5)xz3(}uXKm*v*0Bky3X846vWlzYX~*{8LM*$>Z`3nhZMg=+*JijqB)C%KQ{$9mdi$mhX@%MzuzmupnBeY1lW9LFFC>JsP5n6!8zpLllQv&xdyT_pQ<Ju^qu0Ig+R3BT+vEFx#lYQrCmCo_M<Vnf`0{tW$Q2E`E&NSV<#P?(H?SdPbV9E=N{%3T{b;iocTnOC;FmA-1c^!bzGz=%$F5Fjh1Plm|F6Bx1Fr>ovM@PEkGH=Mf0U=#P2bz)!N7WwK+5r?87gYylUS;QEgGVUF!HppZ6j}9BN43TXj(P<Fsd-*_rr30(;{$dY>op;FzN2>WG$=0ho{a;DHYd>?n)%D^iMx@T~Fxn5wrAg9&JHd725BF`yfi?wL@wL+Z+SU=b(e!%Sln=82Vh;(pe&7^qz!H0v?2V>|Bm-1o0S1U5h}jMdJy6B|mp#7_AdT0gI(7{al>o15IuCGAGM27|>I_Wl(QzSB1vyg^q1oVJP@&V<nl5?0wdpDl0RDHQ1A6a1;?ov>YrcmYh4Y^x<MPgYV|$p70_exQEW+19SZ8lpIxq(<!~ZSqR;biNuEqIeyEE)?tkqoo2iKf6yQA^t>`fElxn#nhCthwCY+hx#7|WOLB)o3SS@(Ky#Bq+5iX#23U<jukhTCwKaQp!N;SjW-LGMI;;i^H84t-+8aGEZV&XcgXQIh4YvG&C*<VL>aD{{20`?E#X%|E@LbAv~7CR0w4%r5PDX?T`XOG`Taj4L(f@J#;d))C6vPttDaua~q4NV6)=pZ!*dKn)K){41$7RSz}=qpt0BLx0E<;(wUhPzjzzhre)*Q1$r}FZ?K>nrBj2;hwX}80vdZC9eXpKnK?VeF9p_{brD7vzcY<Ga#BI9<kLBEFOy_gmE{qhIWD$q7e876H0j$!1O}|QzWV#T7=0Zs@ftEsF~vo`44YkzvpceclG;iV|WbT=>fv$_Q+w$!l*%PGZ^e%cm<A>QjlA|;$9KI_;S{F_*xh=V(L29*Cax527*7=C_TF6H2$%ef3L;S1X3=VDbw5-FmfTrHI^}xJT;(~At`4FY>?Wif7G>mCGI2M^iod}o?w=~!q@5*bwFzNYmbvSdFi=3p%50oc=dgZ1IKJtf(d8_q4j7a5>Xv>37WPguZ@EEud8g7q+Z@uTw(fbO?n&8Ds5}0zZ5|n{Iq;ads&R4fKELjxjQ{T<cKASaC)bDXIGy@2nb~pVnENrD|x!M6{oo*%ku_xKG2}Ehd!y&SsmMLq}rpX-~q$m3^djC<uNsY{5xEuM#lmQ-8^6c>o7O%!LQ0}Q}me|KplBS*zC86uz{aqKv}qQpwqe51;$+2FaNU)54|95RjHrSByNP7(vL<=>HIz^Ra!}2eWaqg9Yn5I6M^W+^*DQeo%!@ADVnw!_0et|4Rx&Mys{$*O5>*s31JI(Fvh<BVbGg<DSrysBCVTtO#N?D={H#tI$IhL3gSJ>W-X}~7RjGY5nueMPb19dKL??Ih>`EJ6&cY12#j<yq2Yj07<KrRhs6A0BtjD{gqFc0B*29(i2q-2EUGY$R+}jQRZW$8FVHHkx=f7GmcRAQ_IdS!>+LKbH3xyEDBz0+LlsnULj;<HxEi}N&>240prwD*6s=Nuz~25_NWT1zymjZ+B5fMOoX71BjrrGen{cn*WJq3fYSD0A&B(~comjx~-oTQNZi7&t2AG64MHc1Ou-3{4uS7RML{e%5WZ3Z09WkGJb{us_MnFs{9SP<zeH#L<NXVjv5_`8{7(k$N8$@lztDD#e3?fnh8!ixURCR$lLch6EQCKr|DIMva5*U-fMG0cz2pf@IeMtMXOo~rr>Pah0ahL9thU%o{4i&p@JtQGk9qk_lO@&Epfa>wOB9>YZyEXwo)WWq=_@T8z5j-sc=%Eg9>KHj}T5f-0^rrN!CGpQ;;<h7OKe>#T8ag35d07?V@2&k|+)YJ9+OW@2PHPIaKxk}^2yF2=afJ>ygO{>R%{+9XbQF9s>cwntK{6$)WZy`S>X$h2jH7c^D@NS`A<ryHR}&=)U3D9Vx7hm|!1NVO*lIpR0dv#mDB14N*FDX0_zljUZ8n?XUY9A?`Bu@MwjLcqv_?Yt<AQk0Vx6*DpJKJq+^k-@<-URH!otdgV4duSDq!Oi)6(WuVm%|BtK-xm(%l$XyCnn5!Sjn4d@BT5+`zHS@u<|v35&Nj3TRd8)7rRbX<oVdAyg$YfRCl}pcuu$4)Zsa1Bd6m02@j}-s~WQp^RV+_GbRwTYBh{#<q#GGe}R#AH{nG#At2oHJ1BI8)sxJ$qYb7*rNw<Dp*l_A%IQ2=u2F#X00;JW1Vpt;#6Z-?6``BKun<b3HY^Xz?jN*$XS_TFXZ158S;}nD9|T?*8{Bn2Rk>M`8~IdqTb41^nFcWgeGN0g4rgGh(;mCN*IPxK9{<Sz!C3de{l6uhYWDU)3J`vG%Kl29>tj(OF4D&ec?JSJ%JmGn;nN!uVWl*E{to!QSqlGe#W@2T6+gRt-=p(F}PFupsVToy6jl;2v6-KF&w>8hX`N>>((}`;i}~|xR(|)FTPN7fH5g8NlBVdEWqhQej)ZLlU`jBha!t0R*d9pg~V(WVH?y#0bharX^2cC?l2*69yt9-OPlN0lN+0gamF$fbh8oAzAH7F$NDXJ5|{fcT|G3DOI5W5ajqfu@!y+jHhcQGq+`vXdlyY&NG(K(kKKnAzB8y$17r3hgisQoKPmX18eJGk9T@E#^YlH!%{8oieO`z(WbK_xug-5cEB)z3@Y-%E$e+_~|8*S^vQ5SWMN>VE(&o=3Duj=+?>1dvffaKJhIb1!yJ2S$3JU5kt1@l4uevqtoHfWLSh;RbX4X|hbo2K;Mh%_M6Jn6);;f!(h!LBq(FchK7$0k!*nKcUwp;bCx_J1<vM4;hzMXO2*-|Nlxjp&Qp_0#!;Ed<Ld0yCC;gx=->Gi=3NO0-bDue>11_>4f{%M|l+_VN)u<MuD%9Y#9TrUlbbktdao!&u#x=!`ID0rEnjDlPm4^T_85h{#=7RVW-AnQFBDJbe0r-Fw26&-3bWKH8J2%4PE7rKvmwd}(YkzW*gQUzhF{e*sD!Xxzz4s*$WUQBU}nwfA(0Sg~pned=$ho8!Xq-U22^-4b(Y!uUSgs>TxY34>E(31`fpEF_B{5LBYovdpSuyijp)2r_8lqaMnC{L*4J_H6HDNrf8)O%P%c|xu>gdCqop787<Psn~ym{8P7J4|Rc@gppZkrK;C85fB~=hAM4Ny;f5p*tqzc8CBJ=A}($GbP>^)_1)U?Y_8qLO;$Vh|VJboCz5}l?lZ+5=BcKc{;nS!Nj%++oTm{EFJ4HoSEZF5IUB}tO>o1D?GI|VJvOq4*R~Jd8JT%)6cRnV9`v=&0->;Dkr-u0p3f;XjNQjr7IVG52X9CG-~3UF+7NBNHh*fk_~8Kp_cHOsTx7So41QNi0faFyslcqHgWO$N(Rm4Sq%7ZDHMe!GneUkN9Y!nJ8;{oW^21qQmlXD!LB)5*-Ne+l(B>XR2A1rlFE<@D`3mn2(PxseaDZ|e^BY6&3e(Wq-;q1U+u<2!ar6)OhfkhJv4}Jz6MSGHZ5X|2W=^wT7+!a)4M0tWFJ(ndqSS6OCm}kQHsG<0cPW=`4a&vzc*Bg5hfHS^%gUSQW89;5KG1rCCrIg;FNtVl35L(QqFr>{s@^C08p<&(A2~LGAzLCD}PVk4XJ>P0`S*l-g~<d-9OGL4?mX>u$@3Bhh>p9NJN~Zgce15m4fK~P2|r9lj9FIudccXct+89su4m84)E|dL@t5qTIbD^YDhB)&HKY?0tG=nW{G0j^ios-gHO`V@H2z(n97-Cf!Tjfg<Y-`MhfdORy3~xkls$<u`f0(bo7aISlI3V)(ft~2F}4B(5Vgl*d9VW-9w0cj7!{rgmhb<=CR%M_LXI)La^Pz%y)_el6wbpcq6vYB`ZNrNHCzv@DFa^*(Bda<x)b&I`qQqY;Q7ISrW^IhylM~GJJ6YfTE8e=v+tT2ke(BY4H&F=g`&Uj3{f?{DQ|RncQv@F@61S=%0pMigwJq5reFLbyZxAU*nEs>W_Pj+#=kPkhA%&4`xG32v?qS)e^Oa1{8Pl-V2SsPoRemzuWL%`NUo31#TOr13+jC-oWp4@5qMFLfj%Q2#iNNQJAqrgn@;%X0)+R`Z;ciUZb=^96)AP=%N|V7Rg}srK5O(_SZDM;DL<*zD08@(#9zq<4V9Wer(6v`Ul5KaLil>>}@<Nq*66^s21GmhZ&MXR7O{o%xpcUSZJP{HG{pyRnkwXsxeiM4B^$Vi7-)B2ZiAgTB0iT!fMV=405g){HFO6WvC@5My+QIQzEJE+cq*i*uPhx$O{xTfpCk)Tvh0WDEC}B%`}b`I)VE^<vEee*7ec$;=AC=Ie~3+Nd1QE?R?ZaON)c}(BkW14~NnUa6?EEBg`3W(xN9iax}F1oG2U`0a6y~GWx-sWc&>ACH=#H7;<ZznN7JdRyPtsK_(UqiSb^r6myD7OFZgie3^deYK^FZjFN}V!=p6O1=_^q#O?Q%a7Dk|K|tsW!NVbVpKWhvEJK0U<<jyi@Yk~E00Rc`;48tJP#rh;+(?pwi0IeoG4;5JoLU4t)BxEl6sAyHr~5Ze-j&85n#ELV<^uc_{ph4cq<y5EA%*Ae0%H<j^;`5=m_1cjnD*?b5Ku88JTBCu8bK#$w|o-uQ!2-WP2fxj(%V<Onii|8IAPIBz=x|$v<b-F#i=+tnO{58*R_cnq~~mw6P2Q0)bmiqG?O4tZ`f_rf^ZU`wzC6Aatb7~OB%V@1U?mVK_iI35#mL*fMIB}C4$A|-G7vy*6ijn$#kQp3kSrg!*_y1y_ZY0BZ9gJOj#}kKHEJrncq2e4F<630)W)>+0>#HwU1VKr~zK77ex|^ocm&v8}J+ZcMFXqe^lUu!s6I$2`&@r_G!qeGJL2yqX$SdW01kBK!|7Qa5Mc7sOUYNz7R4=l<8ZBAN2^I!Kp5a741tU%`+#<v4$mQ0!Qec<1tfm(6(=3&tEVy9!}1ZA+L^wpv;J*(K@{p6h0o%C5xE^i3CPI&8)%%<jT3@UY=`(hDs6`ba#e0YqDSLSxsvr1z3p<1rhAn8d@<c;m6yJM;5Ehj)vYOk14yA7Ht)4c3F$y<#lUA+9R_dx3ADHvo^_-X>=b;+KvMEM;<6S7UsxF^cM)9yfK<jGjpb=_Socv>a9pl2{oXP(iH#XM}X}SAFpQxgk+t{<6m|(iqw*~Sxch)>xOQ;bTb9q4jVKm8$Q|ssj)}PZu?3mzsm1u?LygH37NHdt=!MTGW-}CGXYHJ^HZicLF-slSklX7pCxUj%rf<Rro;WlU}H_qcFvM^DHgHqBpD`6O|MgfxJWy5kTeKVmn3ykRgr6C1b;ffXGiVo>P~;^6zFEk!;MHN@4t<<yrj8Yx@~lYt+X*eb26H*8?K?fOD0GYFRFkUr)O<JuvF-?{VQ6=M3&GqzX`UuE6o~6%V1PBQsnaE{gT-d!U}bviM4ph8KTj4ACzM#zQJO6A{GkI>)^8wL?s~zw{TOOqSegu?&stQngbtiR;66s>>9V7^#kr-Qq|}|7OK)X#+wKSV3JRSjlZ{IO2Xra>161dSUYgQ9{Xr3TxsZ0lcHWQbHs!ViR-N9<p&M9E*CM%(0Wn6KUg7S*!0UykAGCnR3t`*0t17d>_S1xaKLH%3xP6i|5<?26zjBONhe+;X#EcgFMrh$l8IMG=sn<`3BYN3SrU-BfQ3Qxu%H8QDz<Kn<BUq;sJDkjHPZl>Oq|ReG}QrYI2ntoY%hJ3O<;w;7eVP^Je<%+nh~rG?hFWfA=slWK}~-DVB${`&gXSO>+JyQ3A=O}91YabpaZB4#Dt0rF#$Qz_HTxF$h$5O(hi_7(Wpy`pgPusviJxl+NDhXxk)qR*H~Di>mV*ds*%xwtft*4uL>*R@apqFqO2H4MU-}bmfBnpi$1L1FEFGU-JJOpI?~!4J$rebPfZ^z<G)Ea_P(mZi6`j1a^`yYe*;8!m)nU9!rw)7Poa&OQmo7z7nar!i+$Dy4IxQl%q88!F+K%2>eJ{vdD&u>Xgb3aGCw21jqDsiHhxZ+ZSDM$X_J8RK*LzvLt!(KY9po9A^h9gQNfX+&AY(k4&I48JrBTgh1vyh>K{4fJ8d+St|E%e{`#s?QrQv*S7kbt`?G}f-q(jjq{t>P@AkH_l~sOzug>C(G@~Z{jO-#*ej4Rf$W702Ki03my^%F8RnJi6K1!fhSex^<N`MG}jrcap+>%U!ac4R1;u~#Y7@{!=s5@I%$`7YjXKWg{lw8b<uS91o%iiDihe0Fjq87hVVZ4xs5Xphv!K_IXSt+7Oo>gRhpka1}58fy7#k(5R#O!7xla$$;^H#W`wjiuCG9ZxwhWn&_hPqatd1=IiUjBBz6pcy~7&+-Vg>h#c64FIVg|ng~eJGbxy3J-=9SN}b-pkbGYVmh9(^#C}#%y}m$|xP1LW2Vriz^V&3?n>VKh7}vk;?Ya>8dIL)I|>R7Rv7`RLfzBy%7}(e|Sv@vlFpBcZb{QFr{$gyDT0D%gkz~h;t$OhS%C9wap4J2aK!Z1&?5rUON?EmvA(vB`8I23$z!>;<tl^3sr4TeIq8#R82>=QGN~P*JY*zLeHF9VNj^q?bh5KPSr{ArdZaQ+1yG#q9UU_*2R_=-kx7gXgwi(?0qa)?XBydrG?86e-Vr>psO*Nmc{%fds#4!8uAG;pf%{gK=btijhsg0I><jgED6yM%_e4XeUH3uy0ZU5eu%2mx3HW71(rA`+^FxyH4dj?k?Th!ua~ug8D<%c=y(|yZN%7hvMC2NU|5eqLWl7wdhX+!-9?6U<j|Rvw&Tzt(GF+qRS@1?L=_)eF}t#2$aaLq;>&{V*jhSp0jhV@V`6Z)6H57sXT}|Nwe|o!O$U6rYOJlTvNsGw2^nk`Uj<bovcY7nZ@O#7^obijjmhX}!-vv-M*qFo%YzP&!$CV{&~FBO{c>1?+(i|1-bh011qURwe|?sxpM>Jf=Q|!sx%exXl(eFccE&6$o#`p4u6kp02f3y>1VOgvIELNaHBTVU?sm?NMg5>XVy-dQ<%B}0uS#9>T%C1Ij~<36_A2s9S3?sMv{q6PbCz!UnpKvZFpvvA)4?w0HsHEq;WncT<0jsv`}K5fNL7GXX_U3A*T6!u!Q7}WemTToPdCQq*}Rqxgn=PEYT{A&geBbsb{tx<a8UrBDRyT-G|PFo+%1UPw0N<RI_&(6Z@Uv1hWRRh6By0<zw=PzstG(BQ=be_h=jbHn{nl1pV#CEluiT5f@fU71QrXEul)RZnHDBc|0uHapa<8ab`+N2`dr|)TrYoo4{V_YNNcj0O`0gGQHFqWFkB`%YQ77qpH#|nVq}GiQE4_xjuUC&7r$q54I0Q%dG>fizGaz#MbxWuasekl?4fb3I<;^wPk(uRuR<pizQ=$ARU+h<2=H^{Q<30L!>!eHmD0|flxSRyDLzU3is#&d!sT)m*yYN+u&&u1==)&r#G~aNBwZrt4q8n;*fp-$$PXb`0Qik6?4Ypl@>yjW?v7F}9G5D>iQ!Cn>|YINi+x0;@YrD3bvtYzbptN`r3fJ%6Ay;mQh;PJxws>)&dUzu^tqo|bz*-p&dT8?C{N`BZ{=^q!g8VbXLJjN(bqfr_;cTG!DNF{1gEmmdrFV4J&@gl+inpq;1XWR{A%vmY`eZlU|3fJIY^>e(Yd+_bX)oXj^WaXtGCCSzC-ug@Tgjm-o=&^doVMVD<YsyEgtq0H6Hf<dUV0Z`)R@sKmtZ9jRQ845o^&!s0$hCgVjV!jfRW*KVz}OR+}5kBM(!uc_36}bkhR1f#T-ankkSV?KME1%2<(L-RsR4w?HnDl+%t}RWj~XEJZ4~#7HW^Pqs2vi%LYZ6zQX>#1$>6aBoa9n2t;tW+aD;$IxPOeo036ee+c!M87Ur)dE73Tp)YXgwtv3V7OyFHLzsoc`Q)^#VTk4EI2F1c#j7{m!$~i>&>lUWBlVOoa8Bm%;gbA4`^gq!f4PZB%SxiiDVva<&WqOOsQ8UYvr7*hq-f%-V74CLvFJ*$YzSS$kofgY;+?Kz2W2b!~<rRNI;ad$8`-*`&L(q`6NacrC1y==*gT-NvzeT=PO>Gq0%Jy8jsoH2)_ff{5NE$Hg-%>qAP1qbEn4nwkM$?-Xjv1HY`(?>=ObNe}AY2{-vLNPr8oPAWUHVgw)mzF;W|k$Myqmx_q=;X6DZjNHA^v68QY(=PtJ#T7(5?Ldku`tzvIR=Mze4Y+%Rz4Qz2p-W@c?@44lb7))u%smwAkBHJ+s{W#Qzz<s<+PPyk=MUii~PlMO{Sf32$CjTRw(A8CeSkA!>=>&Zj289JkP+~cB(&A|57t_SIB*^6fZb)8`B3O0=&IBlm?lwKi+Z`4M>{2XUVYGgy)U^Ay9*-T1A)!ao^=KkXJHK#4pg0!f5h-!oX}R3s4Pc{*>?1pW(DoS=w>Ss*s0C5zq~1C;DPmIM$`mzm&}D&qsHQ<8%R8-{N3svWB59O7L>4OUP|Bu)oqKSzt|Fc~GVGRo-n{;e@@jc>`e<(D>N4PDEV2~JllZ+!i=3CFpy2>u+dl5r1QhC^uPaYV;|In5xEL+1sjze*5*67~B9dacVfA*Vjn`67RHaF_MTRHbjAIJ`2tD%p&xn1*<)lVrh+V#k2AZz083=m=W}`9mw1PLvM;gpHs2(pjDadk=X)`pskug`#oC-WAxRB&uDGGLCuW15=$iU{OZ=|M5q;R6X)!jD8=;kg4Oa0<!g>|0iUrG?O91O?gOa-W0ICchom(CDsT8Y7#@*(uwY}b^qEV`rmcC#QlrV{kPI7ko%8FfM0Zc?{)wgjaeKf}~0-KsCoYvh<RBHIq$<<IlE4>e$q&znHxHtn*ESAdUY|3pPbmXF1&A@Da7ArD(iMblv<WMu?Nh%{17S9K#0d7+u8R!_qIM_;9B(98dbARf--(oM*};ct2RE+^IF*#Ra=t`Kie>Ws;I2tri#e+W86_6!^>t@ktKh!|FiRwi867A1=Yfl4R?E1;q<4~PxFD3_vtt29A!NXo>012E>awgbGwxDae9yk5c0YjX`|SdH)b1gToC+Zo|vI>bU)lm^co1ur1CFWP@I4wmH}Y4k}(ZyGJgF@X}#PNwFa@#z6P<ElD%!rLq7s^rxp3y3@XD^bd27Zs2SU<QLAw9q{|aTrT^QFHv@6mDqXLbs$`2h(&WybbCbdMua_3f5;Bi@8B&W1Abd?#=6fVG=tZ)I=UIls4*=@stW9xN*+IYIl{4fo4#towr5%c_rS2=OYO6Ra`7i3VUb1BDN4lslWDBG0r=bkkYVmi*2Y6kT!-)7L;RS^*l=))pljp3PhZRXH>RNe80^f3|3rWCHhzC(2O(e`Ek&I`@^V{l+x$N*;F&<VaU|@yFA3fVsNshLlTypHo4k;p~&RW4SetLo<&j(-^g!BGff^K0!lp5Q~EwpJ69=I;K4OG1t>f*AixB^gJ(Db$_Cu=g;2azZ@4V2ODLs07X93?SW;*bC7C|2al4C|JsuM%%G-sgW|ibR5x@HvDdOX%3vcmLtxFkdi(fzB$uc&Jyf>Q2=Q=GaS0r7p<pq7wf7QjaN~@$}(u>928Gs0+ln~2JmM*#MLjxBeLV~ok;ha}Ci6r%o{mLUyKsSV`yi5GMVo=7zUvIwrareDT2qM<1-~n^Q+4e<ny!Uqn@keGVA@6&@*ZfA&@P_IyFa}saybn(?pa7S64`_!71e`-piv<Qi&`G2~Woeqi+y_KSGfn*Qix>mMtf>7OtnLDEjiiK}EY=cbm(*SC2q3LAywo&eZsx@x0R{;tw5}u5jvF77yPD;+ee<})UEU2<fm=JbgQ<A~^Tk&bhu+<Xc<le=9q95y>**I_R%`4uw_9`Jds+xNRBsU9CGKQogn4EqK;qO9iv!yKSXYjaCh<SA+r`_@5vOOuBwNVI7N#?mijVb=-1FgGp9tt^u`&tAHsWM}>90^`^pcv{CPX~dWOI-@p#z@?lHb8FnZA8!#1vtT7qL9(sLc6(lP(|*N3AN9Fc5d{`9%8gSJw4aEh|*gO^MZ*eJwK^^9*Z(0%<Y=ZuSlHKxF&P8|?KniD)CI>zV=#e&8ybE(IJEre0!XfciP9`)chfnTdXjrvIV%BY&862d>|%p7CpZV2tO2S78hTeBo-%4JfK&u+}S=w#6_crS|Mee3Mcx`pp~D7YZiqcMNZeyoGAuYF?(7$HOrjr*%v1(-YFh!gp1xqpx{N8|}AY9mpM82_s?lE}$Oy8C7{$@Lp;J2hX5;oZ9e^_w=ZRxU+ZBN*Sc0o^gdKneV*vJYEOqRfn%E<?;8O?o}V0rg({)WbhKG{R84P=FnRi(f=?zg~uOdYZM|g7tcs6FdhTD)w^mYfpm#LwokEKQ?J72{xl+d++ql!7?c==P15v?`rZ1iP`XY40U-nJ>%j^5)s!H>BiExxhSr-BH&#0?hFk-IlX81pLf?p2?sTkuEdGA(d(};N16qe`wqW1R!K}GMAtF2Hc4t&MGh)vU4TMG&jJlF84#7@}fPQZ$)38d~<6d=r`xW;y>aGe7RC_jbAeb~{_u5Knx2S8fi^tCVw42lu7@P}t^pdsT*1EdF-f%;d<j}NGicAFl1J!Xi;Zws<`)JC^gRLuw*!gaceNhQKBx^^#jU|J>qy%I_?hAq`>wRhrbE6XGB|EnyYEN|Lq|{<^-9J;QZ>+5D>8w|mXztZq){c#RjT_aIaZ26_G;IOmQkO_9&^D;FM3^rjoVO6!ul)Xl$wzPzxicUcCsJXA;?~HrCPoARv3t}MfX@4MJwLo)Gu+F_Kw=w;JPAhsPrWj_FvW(Xj?Q9`r1!hkOZ%qc-vEP$ViY3o2x=%Sp99Rnc&P*>@0iMnG;xz2oiP&m31QNP87b*_kLZ<DH197iBKE-bQ)iHpt4Uzr8czw(^s;K^>{LwhPg<jN_baK~9C%aS2A8_8R!DytbYhfD<*8?QDH7$|6ZaehhCtJi1BrLUUepYNO(f4c4vFClm@$($%^Mq@P9}e*2jtiQ{T~`&lN+KZSrebTRG`0Th?Ll32<SJPvRtRcxUyhQG6@SucOX5PAqBLw%V|4@*I;}yS<v+GGdSZ}4E(#0i>ZELYb5mNg)nF8Wh4@pe&zkrXRo9s!KOhk)JBpTd&;_1peLA4mP~oxjKdHWBFB?WtltQ82!CKNPTtG(L$UT;Y*aBNQC|$Nn?*)#gUck`GzktJ!;}3mz<|-VDKzOA)nUMNX+$(6A!LP~4yE<plMu?Gt)&U3(6cOP;}*YRm?wPh<bThNcF0DIirtCDq7YLb=VBxN{1>}sEi;}qI{oI-1Ohr=Q_Djn12R+-*M!eGfVuF>VU3U;uneKV$1Z(025bu`mkT;D?gz>j?;8KOyZRk*Gf~&f^f(Y-JU8zd0^69p&M{4dkjc1!UZ%DhXf<b(yLrc43Oi)P?FDN|sVW_PiRu+@ZpYgsOuy&abCq7<LID4|ZbT=jtAQ-*wn&AU)K#vXvQBxnDf^d6u;AV%mzxu_k*jQ|uF!zvu?Ad~pKsM|P1n&oz=!lU(cAwL5J>zR3Ago)5=~_LXrg{fN1ghcx$NPE)JCWWS8LHBqtw6vAVntRMD-ZETg*GmWi6^A_s(V57Go``dwxX~oB4t5)4&<zl}%Wz$%c8QB7v{B<UAh6^PbNV_AI&O958!7z{j(H8;Y9DQ3|1$s18#DxJ*`nCw-H^1v;fJRSjXb4P_p7XbKY4<XCgfFLW>zgk0X`n{1}w@c7Jr$7YD2L6NOg^#h?p;A>lWrO^y~dEISM;~{i+pb1RSrlBd>T03&-lpW@w6-XTe+-&tBc#jSEUJU>(k2+z>wA;A#KO{Fw6r;6eC6WtAG%EBZDP#FAFV5I@R<jZ?er8awJYS-L#jew+&VMP?vD4_u{A>JU$!~q(kj$_<fX#Nv6m8MkR#!VGqfO0IJTF?!h-TK5prm7tD1+PlE8Y0XhN7m6L}rWbQ~;HtN4agjVnP%sk4WKHil;d1Gg9#7fGEto5f7rrxjNOWltD!p1|bFE&<ho+QqY5<MJ1pG33Z6cJp(YdGCbv>(%G@M0DO+X03G{jyYhi*ZdAQVAwyjRlS~Lz*|j+V6f(6Hl!Y=JIBL14s5(2WgjAORTSuG1<|Mp8!~iwa`d81ib+GR-wQBC_8b(7VSFoYO?QSCGRsqt@*FPASkjvitgWqeyWsgyk#QfLYrh8+u%B`|X!GLfY7k<M1UM9P$K;qrRnoCla=n9&?sdGOX%IylByv<+kN@fwOVLzC*U18Z6Oymyn0du?tT_4@W8mif^EU#tVAscA2VOvJ}>oxoLI?f=^AaH(XSW%BSGw{{yhVbH$xjq|ZOEQ;#w{inQM05Y|b81jSO3?xY%bpW*SpdFCypc(nmTOPgHR60~hWr)hKy>nWmwo{2lB1MSQ&J56^#&nf%`W^~wDWJJ`ODmIjdH^FES5fPi)p9`&R}5j@Dny<*6hc-`&NZ5hZt=3Zlq*+h%1P%z_gPIKNMn}lb;ytKB(b~_|g1l020fiSwOYVk90w_C7wNTeU=36y-DuOb*SQeKkaJ3H&s@=<L@%h%%Tx{=D=5Q5i|j(?;ac;%X^wI<rC>fJm}8@RL>Ue;sn<LBU#6`U&S)e)@Y8MzHolh(my<%9<rcYQ0%>D)E-xOf;<i_w?WX4>$*@=L-PUT*?|-{?^$?pIz<M;w4&J{I?0LoGG5CkverR7-r=v2{ETqs(G8;a#yNOu4=niQ`<e!XNOiv$CUQRwHSpDBzVA)A7Usk5lFV&W^}zr}DF|Z_jOC1q7q<ogfSTnNzuF2aGo$13<K)0NET%rUtCFOZO8F8^EH-{zzxv3d<3!*Yvg+v|?yI+33|dpKR%V(cr|O>2KMg%=3Ya&0awz5cljB~%rD;z)<2VLV8jWeOCWZz3a`jIp((ghuJnmQiD;ZX38dY($)hoWaocX(zLXMWI(F(_^JH&4mcjAP`U=nxuT+IF>!CLuKFZMGu!n_(%TSjFlZ7B)3$wpJ3hg@Qj>;tp&FF4#DN1itd$0RdX1>}MQ7w)=v6#gtb^^dJvf1*iK`-W$jrarm!gC-nk2fi#tSBhj~N(3R`8AWFU9C*iU`brY3!s0Yz)DnGLqiddh8*CD#qVd}bk&y(UAJ-wtGB*d>o1VB)d#^)u*Z=`Og(^)$a?eE(*GP0nm2)lt{Hbg#+wqg%5+J7uP_1#)pit=Q@uMEXeNdF-!Syb|$0G^Wr6hdNpD~&PEr$YHI-jMweFJAb@vwX-RwE`H`C#`rocqb_Gd1NqK(;3{kj-<Xm7=_fQfG+2MMrtWNtrpYLcs^%GN@TB8F>bBP=Gh`*7#xOt77k%-L-G+v*4j31Bw}k-!h)YSYFaM@ylq+d1Mc#MnzE`vMG<ilrzK<H=IiqsaqAEnbyOHxc5?d675jZH4+=lR)`!4K42qq>&!S6nru(uj};cUTb6}Yj5Cfy?S<uHO>ewYh7x+v-SN#c%aE(*?O_S?cPsI?wkoj7DQd=kg&PStf$Z5S#A0*GjyZvZ-;O*}Tk~p|gf=W51U_*;kw3j`GJ1zV5f2Jd4(y)?en5*60J7EXk0udcdDH?KVauJ&HgP`M0Vy@M&axhxvpglE&zr$KiWM<E#a5>l3C)C}3sDhACP7Ep<H>*`6zPtYRvlKj^K1ezJA`q<qBx!M-*AdGH*xnZghv1_5A&6L*!M{2$1K!R5L5KV-)v2qCkwB`z=$&=vsrNzGo3vFelZSh;E1g8P~IK9lV%(<-G(TQ%+GVkBAlH%%qs>59_5@+1j)s)pZimspAK;0)-OQOxcQ<po_#XsTh?VmK?r8pr6e6mYag>{PBx(T8vfyVrcEWu;NV6{YPN$#H?&*t7t2Etk*LA=wZca>V|5a^j}%9dDv+PNuA#t^CD<?6-l|hY!ixZuv)zGNs{|__+IQhdZ1RK=OWZR)Sm#DrG#N~Vlq3IBapWp0s6zfsh}0=ED~XDV*E)D6LGRXXVtezJxbY&ob}nuvOElj6!Cvc&SlG;H+le~$Dd&IO##WE57xSK=3e&%8@HYvghzQPG$?Vu@tiO>lD1JT;mt$>QlvBepox9<k3B46guofG_QV6c0u=S4xBoMqGKiJC#2Uok~*o4f`FD`x>Y-rUpQ>TVSL7vk_O)^Jn>QcSg^~2Uyrs)6M+_PbI+oJ({r2<4Oppw{t|0|vyWYk0=5_gg1&nn8H)eETo4D)f$PT7Ha!7>1ia-HJhKonNG6<nh<m@0P1+(~=V0{CFbsg9Y?0Ey!-a#oc`zcU06M+gb4i#u%^;K$PP2Q!O`(lU`|QZhgkCBs68J!ee;1f5J&XBsfZ#h5620yOBmz~hlKV}r5=3q)L+M;!|we&h_%du1tPQQSLVQEAr+3<<jb<G@6k#Eb|wNsQXzGervcaocfzDyz3K4F4ctI`|n+C=3mqnOMha&adn7!{rjNpiK&(|8fs_Iiv+}&_g{_2}Q0mP5}To_govyn8B+xZ-dUh*AhPSYMEXW<K7i)f@I(9UUT-Jjec5X0k9z7t%>CEL@;oP7SaF})+mVg4p+DG7YmsG&Md5qo?Ag*t5JNTb{yf-@#qPwUoVX_XLKbI$?I|dAUV_|r57nsG-y4PK}<ycI@5LUZan>L{pR?BxZ~A(wB*5)%cqV>Oe-vrIVYjo`#z<!_C^fKX|%<9&w*{%VoEU2>cv)y3ef$37JMhw9l4F@)nC2xmIOWkc>;&jGZ=vNF+Rn7D50*-F;<y75gtU+e62Z1gI>X<*yYUAN$jcT9uzo+5}<J^lrGVdH+<IVWqT!xa|x{~iHurAV%|Nde;()ugs|;6EXKYUXKIE}bS%#d&B%ZiDHUuQuX8lcqwPtIHbpoorVEtO;*|DByg4fE6E&PFs@P5-Mytw885dX){U-!5$Ckz*0d|DpQ&F$O!_*rDdbP(XgTONvb=z8{OM#P7r~~l<_@7;I|1Q{Ej2cSdcn(igPKL#YnI?zeHj%`FhgHD>nmZ!NDoe=zRuN9CNXRI=<jwYK_s>|vE<tj&$eO-v2r|9m*gT{8BS(=Z5*n?2!FL<r2#AI1f207!h#jswkOC&JQ^$X*ZMgN4(#i@ro?dB4AxD4?ZZfeBLn0U3)cO@4HvDZ{x(9SChF`^yiF3EA9-HSsy4e*786sG9Q-5>WDcChOJVeci1otrl5R;b-Dxy{+y2vEBtpHarj*j;}@R6Z(<-XuDxt(xTwIVM8pa>fI8HJt;|1t?r&wBaSp1;;{6+&P%D6~c~P!tN`0}D9bz*WH$i%Ww;9+n;jI;wVD0Z#nFz#mU4Rv8JPRK-(b&#IP_s1<?e1&#C_r<WT8=7k^+ecVW~*ng;p@G#b;R;}D5a<*1@_&K)oi}G>~%rfp$ENpSgY6uO3Nhnb<NgdV}g|s0*Q?eg{Ji|8o19~&=ZWt&I(Uu8K@{?b~EyQ;EHOxcMY&R}aJ>`%mc0xUC!!$e^69lmM#Q;Ty&#mAW%fPzeARbo=BVQbYHHUROI%Hv9B`tA&^XkBaoS&dk3kCAOKOm{%Wo4*Kr`}#LN+;$ED(vTq!!`sa{f<C$v5On9i4`))kxOZJ@aMvQ1>4a3%Ie-x%OyP%kfXa{I|p`S&Rm>g%uRkVczevE3{+8;wp6A$ow3F&dAl4KJW+1G`*gQ|=j3<mR`Y~{xs`IoHcoAB=de%s@%XwvXUEeEWDr___1J^;tR;%a25D_ZxuSD+^Q2wE(@o4nmJTiBwP+G+4~)xDrm~aQJh@_J<DzDMPP6gAfJ|qKw~s^_&zuFIN3gKt=4i1I-c@Ca=C=xEj4p8n^PV$~oQ&D6g1}?)uv=Ld49F3pG<x9sOj7p+zjo=`U}tGOzh-2?Qri%MhMoa}^B$g&0wM$_AmiZkTSBXFC1yw@bf}g9>JhQAL9`|sDOn*R9tfFxU?><^#R3#ar8F^<MtUU{<SyLBfLE?@9m#Vp&zbIA0}6Rn3rCu}S!H*LF~$`UiTVgRJP7bznHFl1Ir$-h#^B&SNf^)xdDQo3q{r^gHOtjuq^<jOE>=DiEn@jag(O{ydh@gYo0fVBt&m!i<VR@r&mx?`5B;h#dvK;lyiJy!OS^jjrpz(ON5AdCL3<?+Bb-fX8YC!6lpxdG<8}iv`+7^`3llBwJNM_Y5%oTfm_i$c7N+%ytG<Mp(GHgh7cBiB8EyXEo5<d%LOz_$jWi4@51z-MXpFgOcp7XEz~#$C&9;vj`+HFThtB|fkn6|m5She_p(F<|J!bc+J*uKnyo_e*iUZ|vAuL!}s%gv*kbao@Lrizg^h&%*CO5<q{3SrP0?T=aV_^^~s2&fc*A$b;_Anf8S%B9}#T!|?@v4ndshmudukDp5C!#dw#2^w-CyOW)WzZG;47BVH6`m!OikUnN2?d^dldOaFQO?d=kv0wX|1nE98$vy$fz?3tq7`*mP&NkIQd?*(j%Y@|8*;V<V=94zy@5IlGE3wqSv|-sgrXI`S1?+VQ!Z(#8X>RONlAVqZe}Pkf<we-*Bxav!UaGXa!{d|PoP86)n;_5-d9KFsU0h+Q{YIrGCwFHQnG;iWiRr6VCW1fk1lH`-a%Ivs@EierNqwvr$BL6Wt|3PeP8FD_wX9-ez!Rrb!nD@e8B4Lm%5+c0>{2k_M19{!Q>){{fFarNn_LDN5B$me<kaAJVRtKC~?jppj)TJR>5Y%TbJA4ClFv}yy_x^F=H4>6gJ3Hg*-dqtJKIz&umO5D9|$Tb(MgkDtRuM{OP|p7k`1Hc_b&E%0dx#h$aD_vHgR#p-Q5HNJtHp%8daoZS+BE@N4-BK*UjgELp^C$?ipL-iHfie#Oc%wy<`xDx%QdohOGv$q0rp$Zkd~M7-P}i>f9ukT?F|KSs|^11BVaUMKw5!X`n7l<#Q&2p!>*p!ZN$RwFRoCdaDS4Z9gN7=8ZpA94B*hGC(Rm~vO|d?!sjWn3E*52!$KQ!uQwMNx1<M5*fIwpo+riAV79NeYWcus?Y9_cSRnx<IrP2wy#L$A;Y*hLen9)3GO4L>c^}>I};Ow#V$9C1}9QM_eCb`iv^yzI_?U$2{TaLliYdUqV`Iv)dX9Si}0td!kZL>=;B&KgJK@n*ewpRl062VV?Q5LeWUt6(Tw8#8i-PbebY9zQlA&36sNBNBGK(<j;v&nD;0=GYl~zv^ZEHQ!~~a`qm&M(KDAO^EWC>4n)Cgz&jm$k7H4E-r2=57gp&CV%#l(#unSC2GhoLaNtwa-+(C}QH9Gh@B3DlG)0d!Ob==hqS@RE0G5%G%y{&N<51=H5IyRcHj&i<m@x2GF_v8+E0!v$Dz~rr9?d@Tc1u7rWmqV*yhqIvQ{anS4N1v#&?}pkSRKUfW+(sN-Z+;tY1%6x$Z3*Dc8E%^YUFSC;!tM<;3OUDef~ghouB=o0p!ppUkTJ#;>zfZAN6Www9q@0ujRCsF8a+T6+wtTjX>PBA-vQI<v>U4_{>=<jR@g%AoU5+CN?79pN`~F%)l#JZN~4CODziCW7yD5q%CV;TZsSmUNuTm9H-_<=vh2>YFYS9KLnfmGvPw)Dk(jBf+tcduONtOLck}uT)iK5O!EwPEYVYb3GIdU88DNDu>}DQ;Km<t7l0%02f9Z>TawzbEkkNfkm^ax_W5{(6}u{7m`{1j%!Gr^btKt&RXm&xryOa=o}y>D+1NcueI{t)_aNOO?&u>P?9qLTuFK>YALsSVCG>b701b%T!I6**e>;9lR64f$x)C@VUC*ved1U9<Vi^MfYyY!AQ)Cd2Ih5hozCI@<ZdXUJs?<Ox3;`+=h(pj;^;8|Nou9_MJBLBE78@Wk=o1+Jt);M>nrsu#^TWI0dpPJg&`G*x3DS^A{wakPcBIpGX-JA5^n<`_l4U9G6LMRR$sG&izbHLJm4h58Thm~V22WP7V<<1xY9fz>yB$bgkUMKM)cC=kyc&}~i~@j3wZZmNX%!P^1ks2%GY3r7ZrXP7rh@5FS>iS3DlRM25(YinsfxY&_@JC~0-2@g4ha{We8{*4Sx|DSp$-i!JqR5iMI?)}|HX@C`m}sXX^;gl{?e_MN0V9}HD>&|#2cqvCXG2h3127rSOp{>IR@o>?*fiHtDQ-w{@xd<C#F^d(}GKek_|Ncr2#>WFpEq@qd*yXwZDkO94Vd45T^l%N~yts(`;7j9-HHWf>-;sfOdpqB99+-v{4}4d>S_+?RZ0%u1u0e=-BG=<J)WC`)L$Ev$7&&LyJXxk<3gb3C;}Tk&t)K1s<7$A+uCD({vyFb6PwCqhL)dS4n;u7(W#k+0RmeaxA1joR>!{3ohka9Vl{zk}j{9&ytAH!sAVg7B^6(Il@r)N;lBUt9p;?)97Vp+6X;edP(Q9=t-q8$J9mma(xT11NEwA+y4W?vzJ!eI4CI%7gm){DPMqSSy~K6QiO)g;!%XPB&9v>*f<$~26l_EA-vARdNk4STd4$ilz7IM5frov^<Z5NfG6O>cacxCEl%hh5)(x3$8Om0rKylH&rNx@zlCDS;j=kn`e1bD!EF*PrYVAf6#pTx_zPsJ@#cCKF$9v&PuV)Pf#$;F#EzVAnArVewYZ@u79U$TPcnlu?-_}dhdP{L9-mL*Lx?F98%)l-1OOvd29=rxf9?s>A)@Itdl@(kP<gd6eM0@om-so0(Y$pU@9`sXGuKh(sG*4v9OMlWF`S+pq&ZrK7VgPu_E3##Pg%8sGy(n=4qyr{lzWtXub7u><AMu=>Vjj@?DET^?;jf^Tm7Y&FqN-FozS30@7T}tSTY!XDfX$ft-~-9?YsP3Ut+n}Vf{Q(`pn8y>$$kWUgA(@tnuCg?TrUkmWQ`uR=-J+g$XsNjB|1XkNJWfNxI-MHCembt`ndntheNn$VC)!0KEAw%mp9#;NeV_A14F&2FTDVC_|@YDn{0(-|N!vj(VHstjH0J0@{feBBnZy)dtj`Q5S^&P(^-}U98D(2Q6PmR%;4c0<5Dv=)_a5Uod$jri5W#PEz3oZ`x_$SaT*QZ{_PRkG%BECE$7`v5SYv-G*kQY<=7VNCiR3o7HX?dns|C6olP`BeTs06<8-~S_<$$cu&KT5FF+T5mU;bkEIje4rGY(>ZD<yZPX~PYa8!c-N_{5f2dOKy+&=sQ(nVCtSeYQqp7ipb{9~gq__A-X~Jum-0kcOPSKMn5dZm|1g)7)uKYgI9a+imj1WTlYTTcSw6jPHJ`2hal$asu+1n6Q)gF#1{vgNTwLBQkCoNW%Fv9;cWzqR*l=6=4n0eyLT?)om3_jalq{-Y^vp)z!4w^g-Zzf-S<Gq*Us<$T(KKJ(GGP09$5KXvhCAGG}W>H_rLH7B*4<I4+Tje(<PG1jz@;J;44Fs<6rkaMF_^ml|@AX!5*&-Y+@4_A@=0lsdDzqe?TzI{zH5(YUHy44uVd{G##I_6Kk>tQw!mz{Z3wR!XXJ>2G@Db#Tv6&zGn7ap#Q<l^bCs|EVd#17c$Rz;b=>WJmMs=7dS@d)Ei6AF@h_H><S}sjFF3#!PO56w9t)j0Kgt7SJ&M?|+^A8xtFm~GHt&Bwux%|7C!Z{aPy^QG^N3fPh4BB)E13$-L$g{RlQ4e!v;x*;s^+5p?RrCIV=qO@BUJb&oCM=;J<skfQQe$F)w}LDx<m^3r5u9R*Pt9J$Y}?}1?i*DeQp*|ar=AL%Xj|wg!C8j<*@eKfmb(Z#v_W2!Cu*<)83uILZ<ngz>)VXmU5C9d-&Mg+jX_&yu^1@wQGF9nk*!Zx7QC86z+?YyQ2e1+EM{aRP&}Ij2H#8`5=Ztuqov;k)aWpQYbtrY(-@ZM(4!i^RR0?*z;dl+pn5sxKCqw}=U5my)7i%cf@b(YAXh8v<p$9^M!#3MChHUyh(z;^z%=q0KKo!V^wC_i6C$#phFDwYZlz;gZb3qurRWURaMBF&ux=J<`Y;(YpCaZHCXK9dBM1LV?4?njxCL^|HBIo1zLA=99ekggs5RfvlEF#@;5-R9uvmH`!UTPMOEfizh~jHBG4$cPQ;xVP9tytr`%Aqo#mwE%7yp!gSLiNkb6H$GSVTWqiGkqTge=221qwYUXYsaba-c6xg{8tQGFQ0BC;)g7f6MKxQIk<60%nGs^L9vk7AHsJxI&?h%c1aaNe(X>8qOhWhk;wO&|^?xey$Lt@0ZRb9E#*O3G0K)<A*=C*UE}^R*^<){FzLN_~uKDAP8$(bBYU8k~KLozuv=Pq64NyeGS8x`p^|@H(mm)5Dsuu0=!Yq``I%{xK(<}%VP!Y@@TkZNnxaE=HY>+M;)B39joKdd^cq^MOG~vh1|y#QRW`|3PXEdl9>8IHR-wm8K@%88Y`-nZ$xf`$?d3HsOPj>kpgD-LJGp9fDEFaW)}?SZNCV#zWl!iYomU_Sq#GtrD(A~De{LpS2iu{#zXwhkOJ3p+>iokZY2SmPjF5teGna7JV<#XUHC`olf&%Dn+1fF0zP|$6taX)E{TmC>41(gNclR1rE7<PlckD{;j7r<W%*&mBA26~BM~9SC;jblaD^(|sJPC_kSlgBHq+I&!SG(*%)^h7;DhEd!^7WNx{y3UR9XrF;TAp?D%Oi$+TXC$l0l1*Z=WRt3|cZl;ST=7uhuQ43gt@q_>dc~LhRL4=tnD&h<fF=_yXI<?Al48LX=`cOJWt>a_?%xWlR>7#ZI~UgS^Boshw|^!QZxaRodQG|N8~1x;z-(aK(sTBBvmtq_4R7u&H$`D3(v&AV;7>b(2CG+8_lHgnpHm#GS^oDrg&4!!C<>_EZQn#Uk=#6Z=lW-cxGBrH<Q-jL>abHTGg0ttg;*pDfItBRy_NYr-QR-8gkfsHK=iY94jChnkQpT7&{2nItNDKNCL)MN<MseNPle+|kU&gQH5xdf$^(Lrh0^+ZflBd@0XkX?T8<L9168slnMJ1-Sx~>P;PWWU7atK|}pAIW*l6IYEZ*E`C3?EV0y_5w!t_)d8Z0>vF2Sk<{(2-4T>52;hUWeJNxDPsvs2!nr26&>az*{DW8Oz`@3$V!h={T{{nmF`SSA&DJ3Sw42X)^3!YO1RHYYx~LN=vr!dyQ&Ej<R$~u9Pp9mOgvC(M&<88)^5|?^<;ogPe}!F9Mhe%yBFub&g~Cw(=Z(H$t4qQ8%uu6b(SIk3aZVYm=AbAu$L`H#L3E5NU#awiv{bzFl*+yMG(^b6pk_Rx>1D63NKiZ21*@EI1$!^S3A1#Hdd^rh7Li_MIXO=WDGYl9Ma60A<TU|v&|WkC%5aXNZEr`!_Y&dxEn2ZvTPTin%SRZSq+=ZAHcl8FZ0vYm!kUe%NQ7x*dUKVFtK*!Re&PzOpAc6>hU)~^H6OTw#{pO35kW*@Ssa7eDrHG(7{SUPJ`2tbt!}jdc_jXjcI*k=cXHVmDAJcLZ_qfrb(SOZf%*lfLbyiBwzTgDCnS7|)aW@kI*f*!U%*vqtl6(JEcyKbz?4N3{|~Y!&5^b<;waHecRYZAz17h8V~I-)<931T<t#`q;X~lVPN$5BALjU%68u2*SXAyvTD%m>22#B$tABX1|AOLrZdZZ>44#{Jt%h75wB)Go^1=Rfvx-G`Ps--q#FXjTkOrk50$H@z3Kb%pR&zGTC7n5zjc;v$82Nmd3&e3O3<^@~?K_p*Yu9(A@3_rL71yD}SLAIS^q~N$fsqvd@fEgQf`p&e3zZfpU_?<f4jb*vJz=SYOk+WwigjCPVtt>owu&^Yj{nvZLGvd>f<i4MtmXT|+aK5&REA6w!PWT0rJlZjkm6vZ`=3o<r8iW9?Y-wSuK?m|WU<;p!g-pZAO*;l(w26Hra{x3O~IOmuk91&rt{_~1z;3h!39%0yH&KOS0{yj)T4_ynru^<4`*1N=O_v8m@tpyPCsTv0k$9<^QN=SN~Zv%w!=b6;9<Xs$dR_u2-kw!T%#`#UZM0fElk-QAXg?Z1oN+n&hl1>!1GO2;&NRb{3Q5!qu^h+#M~$cTgz_82T1gD;7T+j=+7N&DUOg44l?DHq7)Fql;fcQkKI-n!W!T$_DL7r78)vFk5t4O_~>Z_{&acA!ZEW$_@3N{2|yr;Oo**#PqOc|O0Go=wa`QpEUlvngUimN7|PhA50FUcxR^KyW(rSRGH6U$_ixl@a~V6PGaL}p^yW$sY;<?8Hvh?+uQq92N3>*Mo^(Jo!M3?-|9B58&>7(kF{zp+P<K>c7&|xxr_I))|0`W0^U|U>$*ugWI>EXbTKsc=P-S`si71_|7zvh7qX){{Q|kuTPRDWb4gBZ;zTQa+WC_62HM-?Zz_8_w0)&<f#(s0|oXy1G3+BCNH)&i_DInpt2WSMm29UZNIgFa7pziywJs3gAZ_A*RWFX>>`FOOl5eHm3cGaDI^_b_aqJwJG4jp7h>wkIdlFNE_@5WBB>vdopkCT`kU3f^vvvtDD9=>a`6V$b!J1IqqF}dS~(bem;yRaoPmN3}P4hS<e6MJocfRjSo;EwInIitbxw4%fTuon-4vH^#nt&Zw`{~s=_iWx-7A7(IItj4fN(o%DUz~v7BC3)>rVb}>G!U3Qt%Ag$ZvTN~ndEHwZr!O+#@DOsk7yIB$w4OE|XY*u$AqU$2cVY}LT&e?yvN|H!=OW-<4BV_mIi)3t5@QP~tfUDA!Ixu^FR2}xvHPjVm<$E3oIn(6cU=on>3Dfrua`Gw9vK6yImi*1Nxx;xh{wcCz|yB#yalsuma6`V+z-pmz^>ZpTDEU3Uc!BDOWxKDA;}MT`x=9fFw}lk2>D)xs~jqFO(rm%i0>EmG$t%uG26eyk5*62B_T-T4ROHQmaRXe@uycp_WvNA`uf};pPQu*06<;39sV5ua0gLiBksR^J>F^#@%S&^b!7kq`f}oM>xhE9WOh~|y_V_0FDjj8&vK5861WZ+;F_2>6;EWJX(Mw?180lK<JXUdgWseUgMDJD%{||xZ`YO+r8hlu|IfbVBwEwMh>1o+@5cE<FS|f(s9up;uv0jQb~_g@h~HE?4SOlYMlU!_<N+(4qw8LK4J`(P0l~ulJ)DoqpBt&OcGVBIphlaJ*Lk9;Zl=j?;+kL@0a*WPKH#V75#GaN>;*+4h&@#QzKz%~$qOQ)oVbxA{D)ZkW*9jprgZbx9XS;kNu%v10jn8CIK`LPW1$JDa-PMVl_4tRsdo=xZDD4>w}J7M!eX%XuW@NK(}E)yZeRPs8&(RmR9ndh;SC%NNG&%8!W+D_VA){&RPWfk2|$P}D?FC|2n2Gxh5W@ELJdY27W9&G&`&_1k;r&1;`kJT^T4o*@GV;;J3Ix89mdWW?OyhmgX-RletJXK`0u+NGq0K_1C_WMO=>J-$~-n2Mn)QQ>f2UxKV%^RHt3@3EP9iWUmy_@14KC$KpSD|{)zDdk2f@5VTMV^GH9Ft(T1y-KR3!QcshA#Z*rP`lVfQ8Z+&+lryuaU*lPp?uLE%GUmb&?eI&=^vN(B4vwsrTTmIT*PI56->;UuVfP!mtj4VbYC>jX8>WYw;LAsguMmP@*oGu!p-Mj%}V}Ce@12xUuwDdT5gKf+$eyk;One%ZJ&qVhFk^x(m_yyU~M>O2UFM6XD`$9kbTlhZ~jzD*&3d@8&x~7@1AV(&3MzE7g@N-*<>GoT$1f$<%2}*aC;EKplUr^V`b8NDJf_=>bdP7qz!O|x`UqEASZ{s}13gpzzV`RhG<+Mx^9n$cB!+y3`P2+Zg6>RLY&}J>#>IlfOz@l6IM<AOs5*}V?F;s!>IzgO{NJLrCvaJi-@0~i_Qqb~OI>5O%|8WFkfzPFB+Lw4?tPjEbWs|>;wRM&F%|R%~n(IOIU0C^`JSF=+bPHfa0kIQqI*4vxF&(TWYy~GEpuBH+@;3ewg*aZTVN_^Vg7YIbCUS@B!J#=f+o+qop>+})pv8USNQHtvlnAA(Ctxo(QOPh7d@38q!-WZ>utv8TB8Yz%XY;!lunP<W0+67e1CelsiMihgLxm-I4^Y7b!=%67TupjB`>T3@DkI{6aOsi6c@4S7ilAbBKLWZrKIlH0glwS~9YR9_Ja$5Yi)rXz+>k<NISdEDj5&aQg?QtcY0qUc@wEEq@GYnc+LQmf%aNexbg^Mq;O7uH0(6=LG_vIjz)&ci*6`Z`O5yxs{7vg7qTX~qA$f4h8ye>EwZZV7FY0MwL^^RElJ(2ae$;gZ`aN6lpBgrhcf>7Buq;`SC;g;d{tZJb<4>rR3uyG(B<?MfRSM@aEVdukdAw?gkJL>m&lwV*Yo&V<<h)x>t%7`2&CVfD_yPQ~m>3JA2%ViHVnAj=BK>EFvH#q0Z)FzIuYWuBvC+r#Ajx!R;DwCgpbc(`5BU*MoDL#CLT8_?s$<gv+a=gG%C23KG5YW$(_%;KC$+6`bHu(Xl~IS!E{kBf*1!}3g(7RqQ2YsJj+k;ma4@B+t}TCjhP;KiDObV@*NL%$SFI0Bk5Fc^FPPO{2?jH<Rou8@L&8L5G9@CO0HR>U#+Y0fbTRqvRCZ4|R5*fjSSA)ajg6fPm^JAmZvuMZg!D$EQkkL6KtV%{*x2v@>jF?eSJs|_P<Fm%(NrO?TsJEjZkt_>aMO=!RQG-T1tOd0!W{8uNA@74>pVk24PGH0r&R~d?UU1xUaP>wGe*X!^4DuR%@`XCn?%*=T0^`*6`0K`I%-t`xure02y}N)WEHb=C|#CTo?pc}Nm_pz4bC5YsFZGm3M2*x9GJwzv@0GQgUjxVxe=XRX21p40o}=tI>9RtX=}l<gumy)of5<UC2eOw3iEj2^<JOf-@nMi?7nKci_zU_1ILSsL~VNmsi-AZV)S251zhhi7bd&vTUqKPIWf`?Ku%N@DU60UAb2w*_F{-Z*tr~Va4`Nb_6P_46g=Rv2$e&XAsbDcb@rNHid4gdbOVaH;SCXpq*_O)s_WDU(p?}ZPxHDVLSp|l9&a(~fDl_kK7D=!nd*`K+f`E*RY$lRn<4D<+aUs;>l>Xyry4Rqm*D(uMDMJ)M{MFvC@t{G6L1QwYhe-liqf;ve9J(J8?g4euB#!0<gZ5(P;RnSCuE-lj`?jo&HY=`V4@oS;DOe)0qV%VooC1SXF&X)|3t`U)`?4m1=HjaUvdF}a!|qhu$nG47)i@Q7M<bC3g)w%^hGnGD!pwMxcCx%7SFi<k&(1BqxTvDWVU@!=oVtj-PAri-7agf+cNaB@r+*9vT2|>?``I9eIlufvTlP0*aiMhi<9&s75Igf#;i`tp1&6f0-Q6p3{wB#%5r;<P}^b703>C%f)98^H02j6-h3zoNSc5+1K>EnVx^)ul^6>coT|Pd<QRi)V9*fj#R@>%IY!g)ju!$!{0|*w&rbQ?>&`lkqUYRD<Fa|?Y*Dl&d7U9DUEM7_2(XQf-WFdUFz5BWfV1NGwkI}Ca0wVpa+?IxS@xrK5y|(RRGLjaYF(>lzffg~T!Tb4a>kawAM+eO(pNV2uHL`h2>2%!Tr{?+^`gX1AQ<BJo-zgfbPoy0zQ>wk8i06aC7|~Kxpw`knD8dnx1EHqdleTj=iB*c#lyK5I3-YbZ&?F?V?a>@&~_;bsu^iP1J4fR*<#K+t`sz8{xih=;;-V?F%UMgqQgPB_5wNIQL95Rgncp5H1A_}^Ub1fh@P{%$}F+x)yE$T&7C~EHl<YweJoup^p7RIog^R+v#$Hb%6>l!)!Y$r3UE+fqNt&ie&9ZR&Y^|zv7jv@ef#VCLY(5q*pkXw@~^se467d4Ul#FIXq2fAx5ni0jWx`NjpIq1bWhaLn2%i8bPymRfP43VA>GE%hCg8A=O+Ax;4P*XCwq!I&bRHlqr94`QknYJk#VJ-i(*9ZnhV`1>gr4t+=W(C9=c>#105w@wt3JU<=qOHL`xVH$!rKHA%arZm~)e^!$=XDlCxD5;}HGnWfw6>gme+N?2@AKoZ*4ys)Of0qcv&L;5bn55=PdEDq&71y10F^g`s1yeq7ri^(^N;`jNvf+L^0^LKjM`xh<W;vj%ll0bF<s_cLH#jhU21!#*y{bxSV>yHkx)-e}TAtvZ+>7-fnAq+~QU1Ltt<4;Cr;x7~bEBl7-W@y~!aaUM2fE?+8Zae)01d!3Ypn-hhq*<C}XzmIEJA;tF_Jq6YSxZv-F10IBm2;(ge7fpw==O+oWL@iS{kaeIKI|s?m`5T*)`gK0(2mOR$Oqjr9t%nml!K;kpCax`QyB#3^l3gc*fLr*8Ekf>ZEQyYdp;$kM%j_<yE@=;-Fl405QNy}gNMzn9g*8Jr%jGl}A%`6Y*2s129ba4|CjYTIWR(-pK+UMjJsEp<=Y;xiZ5_=7ev8voB4g(ec|UXG60t*2V@90J0S9HD^N{{HsWhzEi%98Z^6Z&kO&CnZ=h=LiTXIX8*RK-_rWFrxEn2a`IM3SZJbjTeuw|Sga^t1`G*3tQ9B>U*eXq=>i-f4xQZ@Wx`{|EX=@0x&^!wnZm@#wZomFG=^Zb{+$|Xm;*RLcHP(Pop%zbt=luqqv5(Cn)G8f<O9Q}O6H0oi&EJ`mwA%Q*9Tn@o%LGEEE5u(C~eh0yy1w_K{%kR-6e{bYi|5k;X;P}FOgVK)lb7$uOKmv2A)9|OCxg*Wu<^yn7*^el_HVqj9!1E+qgM%QTuDtT#WfBHw492Cw{D0ZLBqS4xf*5Q1`Qdr8erh%nF$;iYrln<d@?EQ_#RahiRP>K;K^9{6eo5nmh$>Xs6t`5{NCE2KoC~SlfEY_aTnGrwkrGm;ft0=NTjxz*!%QyC&@l@BC18vk45Cnwyd;H<Gu**sAkl9<?f8+XXLnn3I=OpeBo*(!>eey50gr7KlC#A2*3pQl1XOEzc>$y4Vdut-UZ2Pi-#i7wQR1-Zt`a_F%9NRulLZkPn{wnmR+4j!?T$cD1@f0OP{w&|F?q8c5fm$pEw$myi?YgH3e>Q>u-BFe($9WbRbSaqAHR~GssJkRVFkslx3bV5Ge}W+>fj3XXWD=?#72w{ej;PyQa8V2sKWfZ=H$E{imF%)aRfb`=*6q5rpNzTE4N`=x;!mzq4X&j+5DC~r6KC#6Ykwf)5>EAnF13eK*OKf4lT@^K(DL%U(#D?YJuVVlw<z7h7rIN7ecF{x5X?8>dDO$McAjlmPJWDy;yl>@b#BjplrymM6opzri7xI2LP-4?B`%t>oH;g4>E1EEsuLDTp(-t&s)qD>3O_DzcQ9Jv&W}mD|HkxJm;F4uokZTIyy1x+S2)`Taol++2$q)K4TOjVuI*pR=YCV!cxUTcC0FikYF2&=oJ#Gsp)TPq-MWVLiO-?A1TUw1VqJgr?b3L+gr+Ndp#eFAo@TnL+G{5qQ4$`)^G-2O~4;Z)~^KbUAXZZrVhZZ8I}?W7dCDXE0DJYVfEi0kf&U;cQ!{um4H0B<GYpU2V&Jrg|RpLQm2M@?uN*-q0acAEkSNxkhtOu=mAoexYi`zdn&WzTqfly)ul1a-ZNbspPf+-yywz9OiMn$nlv12KNqZ@2rG1m7=D<6+bsFQzhSAXZTCvePS|Mx5oL}B>_YZhtTL-KtCboe&27>pXu{khg$i$JOnS7q)7lbvxM?07gc}7@%cnmB3N4z2=oyH5IH*^vLSYg)$PeA1m>$3BJl~xwyv~?3ps^ep96swe`)-Q?6S!!YBJIbv>T_AnuKl5GO@28pHk9Jvbl!m6SIbV_^SSJrF4E}fr!5n+pn%Lu4J=brQv5~I$a2Nr0-zzC^Ed%b+Nk#Tw)nB^i_A;_H7E4s1{j%z8eYcPMEhgyT3WVh0mMY421_$l!TvX{P+ihDE{RBHmS;l)B#3vyg>G^ahIKjHOR_8QxhrN9$T<4Lhz3YELkS{Y^uoZZ=PXk^EhpA;a@0zRa!TjN{cpf@(f@<;Qe8l?Nb~HS==~yOES6V=K4(gIKz4J|a?LqK!KU4TrJLz>7Gfok+#ru#0JTu3bv+$igV%k&SKeP&dUf~nVsx(PT|wU-dvAbx4FD^c^sE}EaE>-rpR|oo_k~Z)rkYk5_*4bH&0Uz$@m;?|Ex&00O7?o~Jtsh(HsE`(h?Zky8R{O7=~FQL{efP}5&&n=ZcC~m05HNb{Ags;JE7zeIIV^(rFs#A>;Hb`AJ>+Wxx??;1(E?rNs$Q{@5YBoVD#XrSo-SytyMGBivR|}!y0S^TGs~vW|gOEm;?;g=E(J+bb5eU+;38XnO+SD*=2*AgPRIX>aQFf-&4pA!EIgU>$N^M7S<ZPICpY?c*Q0Wu{v5j;f0H^r8MUqBGpIPR+mgv2SxH05HLR1)uU!RA*5fc0Ag!E5pl(r$jY$^VCuCZhJz4?xPrrA@6&*ZM7I#MZ)g>2jr|t#8s~Gm=-1;a>*R`MUd2OoNCk5YMOe{C;|svqBEOl_6d5MENRO#l<u*_tPW(JO4Db5L>G;8NhBb+vI0HzN&|@rLTG(&Hi@>bbDIE99KYkqn9O*wS>2ZhJ%8`B^1C+XhxSACIqdCETCIs-j9zh0LUU|qx-2?&!8z1pEi;#<J2^1;w#}8=oN{wq)T39t;+rEV?=#KB1YMT}l(Pb`Ywuuh=WstizHPy)HzEFd^;uaHt8bX(#@A6;G8QkPU##S7<^!@x07U<E;mZxTfs2MVj!k6FPy>5Of5&qdoJHrJ*hg6$U%q5htx<#u=#QvY9>zCW574lG*O;<Wf$JH^yB9%ZI2rLHzcchoYz_t~JNotiIr`%BByXU>YUT?11o4zfhnLB3Vq5=k+gwq*CxY#cj-;rmm>Vzr6v3}l7!`4#ZoP4gr<WnNb8_Li!BzyromYihfW7ytGMye;{q3(SZn?@r|TB1jCz^$M$l0CK5NG6FswIQc;h+(PeeD#pOkbaUY;Y&?)T2J3C%7p^|c41ueO+FYS!6s6vKy&xjE_#55=MW)y6U@FF4bv^mA6^p}xE{#!O~SvfUWs3L<|19YyN~C#DVQfX9TsqJlL)g&3X?8Ra<{c3H*B&zl$Q2`T%D|VFtyOBDLDcjL;$g0eJ`}6vgEW{E9#p9Epgl-0Ze#i^8cv0zSLF^G;uY^vBKqKPLH*n1Ke~tbk~u<7;`TvkYr`POEa62Ne75|sS3{Y$u)b?S6##BtWWV(l6t^Ar6<rLBMAz7!`~*f@ucj+s1T+B<}KjgJO3fCG~RA!2?|#3t1z4~#O@6RDc|wiRK(4rc0NTWXN#j(nc4~!vU~1e75D<iV8An}e3{`BREbj<6jx_ZZjDDjCCmhB^IS7Y08tztj!;AmgNOIBV6>FUqnMF1*-}>K{fojdbnueT6XbJzSv&MR1JwCNu6zaKaCFfCP-okX&L*6;G|sx#f`Nqc`x)FTA2oIP7xr?AGWyTpkdVWC`^qk=B?R^sDD@h4Y37NIa|tidX+7X^v(xiImf7wEUc@~1gJjze96OvnDEsp_i3}-k-L3)~NE;FHJFL`=6W|#&xW`&+yj$L7qXp?SK!2UJ(}x*-)_$G9U^z)9rLuA16?^%;1`g&(&hOQ)E|H@U)z9PGngUk1EM$@4T>`=7--TA?1Ot*lI8uT}pHu*`)nKBE336lu3hc}!Ph03~6Ws<w3QqD?nEpD9V_^h6_R5`LpO(_-P4IE`qU(~clL?!oqJ;(MAki%G!<_ZuZ_vQrRzO~D^=7d8RPrj2dW1A7pz0AZJH5=JAglH(dd$OVrw1)_N;Tno%ZbK&EwjcJnU|CLHG-EuxyUq5Ba!FnSY4ZvPjVvTlF{(+)0VNwl}%eXX6clmwLlZLa0OTIfQkhK4r4z27@)4A@P|kCgLM-^dl0Om!?lP=(HNV|)bVn<tftI80ZRAtJekA?nLqesNjbVdLQPnOS1sL%DuZ5(zyI~6u+Iv|h!Mhb9}n|;6I?c1Zw({T?!1Cr&wB^Rx!1*qOEowRQl%UmbZrw`kDhQ2fk3p0-_O;%#rlsk=IwASjfxc$8wf}+dKo^fmyDil`WoikG$)`$jlw9Kv&e+igf#$g_=L)0`mwViHd3zLcr!Gcse<`LB^wx-@f4!Qb86tluTKWtQAB%6iA-AjOZnNd6K`0!PYxqUC6Kje+9Q~CB*CcK(~^@Am^dQJCh+hCFC`?PSds$9QHq<@RN3RV0%rWt-j14Mlwx}!B3LW?L;!FVbIjpO1lJN91Nw`W<Wq+42r)3QF>hxpIiu*(1mIA1U|O`Euj3m-=2FU>5WNQxG~~5`8V6`@zqLx-5)L&NuHBe$NN`~cH}ZqV16r{;@8$+Zw+w|&f&~syf`M^+0JTxGvrUm7AhippiTF4K5|RVF3C1M@+4uJreFPAyZU<rycvT<nB#*6Q89pReLha+rX<}g!Oxm-qpC;kt?a&bY8+j50L0ZN5Jkq-QtNbBob#U7UgN5>Br^bBNA4*!U6^8ICJX-h?<jml~mdZe|h9Efhh}gZw`=1-=?OqJ^@yg{#F-ajQP2FY`B~mc;{oA;?h#=gVOyU!t?4u(eqQtRoSgTszP3~BIfxGt(9<7jf?TGUUWhIXL?h~)RMoG)Hu@O`!_*eu8-ZR?3rdWcKAPw4ZOmO|C2V*AYJSo(yxO^aW3Al;(7bNzLC<mPNxE4B$aTaINxcfvBRaIN21mzto+B!@^U^<JT1<Gy=X2aOM$>IE1$9Tx~%rH@wK)edEd&pi?l+AD0EisQ^wH92gp=0!B#x?q2^rR7LCiTTCA2Mc6Xw$Sl3fxIdT(@3ODHJ#~>N})MXBA|IgS*8pkaft9r<i-gvCz-Ox~%Dx+7xupyj3n=LxXcXW@H_uv`jpoS94*sOmIp;9YU-}14%6-Yai`0xhK^zM0c4;K8<<Yu#ySMzSIH}w<BxW)_eqv?NZ`Sg2LF;d={pEgvM1+ROoR5u>UWDs+bXp-R7Mgt}ZNpCu}R2;v+;I<uudo$e$plgo&G_HiJk!R9D0|)M~g{82y|27HC6HOph%Ob>9|MJ9uhQ4L|1wp;Wgnsy544IP0FD0_MfIv++-Fh$<K5WxG17T%ra0CpB7iK~be59q<Q9jv;)XCctOM4F>rRBX-j2c|OK`DoDt!0F-@HH<wNqaKcXzEh{d|MdvUtu@3Te8Q}_S#q1U5*f)PJ6j9U0XaRWvoS6KSWxPDl&2c;PHO{hsVAp4u%g<<t%--QY?nZdG<qq}e&;xaP6NvhP_=xt4_U+@}EHPGz%eIw0GnRZfa|QvHi)Q={vGKs=RAP>GwJ#R9X)aKnm&UQ!Z~NESkhu}R2eX4on+PFiC5f3*XC}Z*YxdjwF7VF=H${vW2%aZPyTM&}LUrUp&8-asMgYtj*y#X680>#(m1~(7{ZcRB`G0{u;|Dz0iME%U&Z&tn1!(m%WT4cVAroYR#&-?L)m!+=F>Ksv$7E?&%YfBZtA_cUCYU_bR^+m#dAJmCUXkHe7v&8_p$zi9u<`iKR@mIos)_Z{_u>rv#StKkVbe@78VKD1U%-t>-NAi9{~dEvl8uz_qfDV8UY5itTE`gQ<3;q&WdBC3@B76d%K!j^@XZOa?^_7l0M|d1&Jnjn<h~*H*!N0eB3I!M?XQRsYGJ`N)(IHj1d%2+lgDS%mCNOVM^y$eq|{!GE7mk=wKWsBPPDjdi&33V<E&-+%jl{vYtEO&yN<viL3c-s!aheeknp39+?#W>_|RP=kAAz9#9mX(P_I*2a1c+{Dv;uF1-s%pKJW=k`kRDJXxCB}0PtjfG3a4bbhJAHGQA`M0_B%o@w*;NKhjyI<eEsVYrMV1thPsm!$~A7FV*nZV!MXm#d25>n?fQf={qmF;EbFbFGFho#`!77Fxg({uH>FT7ZGAo92)jHf*Wn*1;k#uf$XI^Sv0oAl$bGnji$6SUlz6M6)w<L{z6lNsiF(wGxmBE_7$iUxQ-wWqzP_|FGzU%3+Dmaan;QAiX&cFh9*k^ezW{=`^$Dni;+9`s_b}>Fl@9uC5y6gxJeX+Ea8a263F;;7*rC-J#dlXUl!j_xcFQ{#nD75K>UDYplB)5F%ndV#tbCt$O&cWFiPH)mO&Za+ktDFOBbwaBW8T?7|1+y_4RXSXSFX;)x|V|+J{vKv{5IAH}+5(w!q__mnqoFM*;*)O3iAs-~Tf3Hy;K1*(K<~^D&>Y!NA9bG9eXKoTh>qNd-NT6XY}es2(nxe_uA_9)lRQknc?t0|&9vPu@<IJlML%F9Z2Iuv~qju!s46Kg?R|42kcJi=w<i3I)<$88_R(|IR<t85!-d&@1s)nD3Er)|bB7COnXe2$|rh2tUs^&q&}<jzZeNm2hu*BYkLLlFU;wH!nBl)PEqC5?|`W-XRkIg2WUvRKoX%?yE(w5wC8b7%GfBaC97|1vkE9`vFZ;c-qjXW}Y3Zy@Sznj4+hwyokf>+sb(j7Z9u5$(*OIrSVM(=?n;7iLO}Su{>o3I_;}V?Qy-j{6$h-Va~kvf%M+pCD5G4K1t`-^MPD^s4EtV_JhQQ`YC{qeGe+57M<avFEPF}71W#snHv@@NZIo#6#(ne5g*(Bx7K52eEG<KNqvzvH!&BAjD1=`UM}8;A|SfPj<;~8ae%q?e2*d_wgQtb=^nYBOBs24pleUKw-UZ+`rW7}K?!B@7CvH{GWh^mN}2Bv3N5fbda3F(44en;jW1bUfY?P`6qCOfDbolZ`Z|(ucbQc&p0$tNw%ch+x6v@mW><0)24u6{SXFT8Y_(&_FfDp6|0S|pzGK1nP>)A}&+tUULY)V1$de&<)QiAAoe2Y*R+Bgo1g}=4G_&k(OMMK{0M_&kh#OG^+c`F&n(kj&slj0kC;3FO{Z6win#S8D8SuK&Fy^kI9m2{m%6I38EVfh1Cv|N^0*ff2!xs?nlAT*sc0EukjyjEldJ>6A&A%$T?=%NqMVaUfY>I6zP42hA?9$p~Y(QfTdzEwS+oVg5!&0e8Vr}&4cyHSwdIxeE9l127KK1>0m{kAF2{sdKVXOWPLPGGOx6Yf)LiXBQomVWeWIbcXHf0B3L~cM?6>O994BP}+yHcD~B>!Nn7>Lk`BBT{2(ToDY!eQBm%>x46JrmwRRWx#{IVz-Tx{au)#3}hy#yK!$Ff!qJ24~O$EXM%H-C0`zOaN2>*4&XO^h|p4c%)6bK1imnn<F2|dL#OtbaI`XP}GV8Gh~4PhX{)kZbte-8!pm0=bR>5EeAB#aoa6EP~P&gIG|6e$Zz}yp+C6|F*@GwMuuDIq7$=A07C;IkLb{&L)<Xr&^xO8V=xrrVA$-jC8i&Y`P-$ga?Kg+ZY|?pOmYnvgd~uo{-pJrV4Yov_NHvVeQu)p9O``g-f>hU%0#a<!Y6T0+k|vR+EI`W7d;S=r!zECahy^jv^zCK)SIrW;<=^2ZG#^Y@12yCoTya7qb^uCD>OAxPrGhL(S(sVLgw$t4_Pxz1!IO$p;QPpwCx;n*kKVRBWg)0iXj3eG&{ABCKDJEP{*4mCLYsgn2FPw)#bsOI#*V-;x^TZ%is#+0La6Ei~|=S7YJM)t`p7%XX5e@z_ThY4?Q_JG%DwX0w6j{c-R<mvCC7#gGIbRKxLZH!h4jwqKP=XlzV;^0VnRC)0>p6uA*2A@r3n(m%Q-XvQ`PRCRc{<;)wy|bqoLHUwHth(@Qni!XN-0WW}?l@5<&F2-);g$}IkBX-UlJAnpPS&*S2JnW;cn_}jv1#ihXh0#4BB!P+920#|<qu-5WciQ16DF$F$8G7vG6t)T8&vAVyqDz}Mwq~IKFuH6d$F~HC<Us>>Oc;@J!_qX7urG#)ApXNM<S(6&{`g#+l+<ZYZ&-Igac=kLLRdEYYPrZ=)Rg)NWOU`Kbs2+2bl?iqc6!~}cl%H{ffy8WR29lHwTZ1?wp;L)zPCuCabEix>-3D11VO;lYX7^KPG|8s^J*pMx1iwVNs0No&Yhm_E%-lA@!Z$As`sEn$z&mX%LI>7m(758TTiDs+gn7nT0d?iz!hpnOQ{`E1G(Ta+uy@N>6JjDB_h?f>dD=_~!l9ODQd>+#2K-?xTD?w7A(tE~^5AM?*MsJ7lbB5Z2=}SxJkoOY+ufIcQ+NR-xq9BWD$ufqHUx9kUy4JJ@<w0%x}%>>{Dee}2cP<TxyuZUJ9JsB&)EXY+^RVB;%J$dn={WyGg+m!H^x~vdQ!=$gzgwu{)x)A?3SjucN01o^!X*H{}%*~7z2YLg6HaDk0Il%H}C!?44Lpm70%HM)tl>8miI+^isgS1f1G==`sRRm2KJiuAgGqJFodm9TO_t@&^2P(jC-h>x3!g?b=2;(Y=CeD_EF$8&(fP?@e^A>yV-z^GfZm(SFd_sT;LnS1-!%{dDX|ye-jo0N~pfzXL8m(*pBJ>84MDX7&;r=iSh}RX;Y1SJA#m8PEJ+*AI|*g+NQ+7875+mD71>$>tp~msW<nw)R=JC1`QN+eEs!S$N>C@Y?e<~=NHOqjz7?22M_t!wl#=ja8rjY)+4P2*76X(KxSaTa2t^y9NU@F4uoT9D<m+*wWj!O?#lz9Gj7M<#c`l$w;uEMgfhC=S&)1+w@)Q_;ozu5Lag>xx}+jrt&<&z)fIyOj?Fz<JZIqhB%*4T@pkrw8jpl$BZ!vC%?HE&XLWe(31jwtn*1Xgx)$<o>ZpgtsNoaDntF!!a{U>JCh==ZM5qD(dgU=bYyzQ05URE7HIG`nxaJbf7Z-BcF)ZFG11s?KDxA?{jaoX)S(NB+hb;^N^i=DBDN1^mcz|Vjxi39E;1$)H3HeNx+jw-&U{hnIbiEtW$1!jy-~4M3E8AyOE&Agj=srYv(UVM#U3NC|60>Yxln@n9jaQMU@h|yV&=GOfb%p1xDJTwEOYvdUy$$z<Cq_kiVUQ8jA8<mi{o+>tJc|drJBuT*QBVO+j&ma5>l#NV_|N*p62Dh!mYWeD))>q}OR<_3fF1MSZ*sPGeX!gGF;``e>Q&rwZtS53RZ&flXkA72L<+-aFNACTiXN1z8U1VCRa2H36TowQlVOeR@LBkRN#ouf<Clz9Pitpe?n}zmWbh|8cokjfbVun%Ha<51d#H<Bv0&0%WEPBffeS3CVecNyS!ed~!g#w*N;`*2B_m5B3HD4JhTu(1`3{Q`Q>*{c^<!;7^4h<OBhCKKqaER}$=ashn$f7zh#pftmjZqVXA3>aplkrk(Wu5>b1<$jHV#j^{Yk&6z-e8N-XQ4-3hi(QL`%eKglX6IzX@4lNz@=id?i<1a^p^sW}1Id5V_Kuid^djlbw+kAb!M%F)>tzq}Uu#Xy@%=OW?nSb&6_G>`Vih4PO^PUH|4_tQC8~@mY);_cZjDXCtg7rbwj2$@dD&bEUA3y3;=h<ye~T`8315?W_SOIiZ5gInksp&y5JKC)|=5<$$)Z3iP1_wO@E)6m$Ra0ZgG2bs5$*HdV>h3Fi0DeIVJR-{8H{XHemwWTcb$Y7Al<myiqh)Is2mO1WH-l^>D+yx4g4fJ071nCrO?k$&B~ES~l}w!Lx(J`JVW0eEyM)Cwtv(k*-^t4vdW1E1z`N-<l3<lECUXf+2_-yes6ty@gPs4?xx{~D;=V+nZ#^RU%diI$Y2(P%p5rH8Cc{|sFT3qv^XS)q!)j)(x(`+t8crKRwN(rFg3E*G2Z)OHTCEH-MHCtNK)YBDH^gIEbz=UaV|zwpw*8-<=X`S_cev;3YtoG0pnY5U`WmBumU5GWAe<bbMAu-^wpQ9+P=I0Q835<i$aNp@g{>y;FIhv;g_Tb7}-{;ai2Pt056BSTh8F5>O@u?vcVT|%HoQArKe{nlJ@)xybZh|am`gOf2wo_M82K7@4l1|h428V^s81E+U#(2cDYIpn~JaGCCR7S=s`3c2=zG)`%DNDpL=UTrZad7|n^WNTyu41_NgOL67sRrRbBc+cX`!6?lrxKFd(&1?Nia8BtM9E3I7EZlaTsEV@^p7pWnl3ikk4p@aMC``zkHOJSUO0I3;K;0P%QL=(I(xq3FOU~-O-?!=%g_%zau=39}CR<AQXcAHzZwX5bSbP1c(O5je762UTh2*s|rUIzGC*eH>BWD<;D|%JJo~eJrm+rxgxMeQvO!hS~7E2T}Su6Hc9ai9B!AgtC0JngtCe*5{1qtzaUXF@>3`Bqh?iud=wYhInh|mJm-{UNH&IRav{iK5m$Riww5oYJz&W}MTlTPUAI1ir|oh<3y(<$H9V$9aEoi9`@uq~EF`O%eNjA6j}8bre_9;}Y*oX6NEd|8dzzpPxCK`ad_G{Bt*8<^l6Icm}>3IXG<|AKh$U7IsUz(FA5M-{287G3iVOFY%B;vDiKFw%Vq0B$o079BK3=2C)3?L?)DC!+L~t~qmZ0_07(X`BKH#H-We8lDi9PTq}Ul*gun-in=Gz=hjDc#Z%T4&MOg%Ef~fz=eDW1BF_ZVB^0y>Qlg8i34TPJfrDS?>9(f!l5%OgmSjY@NZj|Zz6BkI6fIQa0ISxF{SbW*9&LRHSW%gV7?7fs(8K@$0q$1#bAYCdvFw2;|d1RGTst-m5vEK`249+rPsA_+A``@1<}09z7Xz0b-t7Xik!q_#NkV%pqwg%icK(t16LNvlvw~^gnD$%fP_a4W4nxn*ypZ_KXMG7(Q@1xN3Q2Z5O3VU!L}Ezr14AV10IVmQG<ExC-IX#TqZzG49;q#kYTj+`>J-1_V1364`3@JIb5dlz&7ktD}}99G#n>%PHOd~O!Ud(xbuS}j({21r}M<_w`k8XdgY5^ju=-hl{5fwO(4yJ1jBnZK@UJz80cYere5l9_(7|ILaiyKl2!>D#~f&gM~Y{>Yk~<M-7ieR6JqO(3ufe^V^RyWdGkyCQIAeG=SH|PX|EWqMkNZc0~=LfQOfzoba;;CiZRR?un<oaTdHejD(Mo!>gYvjEWJ`V>aU<2zI7(%WXwk4<oB|bt>G_F)H$Jo*33NCGiF48Y@ZpeRub{Xc`8g!1)2+)bO=H4TgMM9&JZ0G@-)1PeMyu=LE4tZaMo(1#>kJXx+U%7EC8Mc+k=(f6;Q}wq%+r%xl5Jacyf1?eJb73$En#9`vs6%Mpu?4%M!#VoWkn!=f#q9n9r!y39UN{9?iqIn{v<}gf&5yRRa@gK0ExjR*5p;fps3XkQw7F_IYwN%wuR&Hj1r^CUPE3FsJ_$aOmUg;!!^})m5*P=}~Q)S`D!U6%v{}6B6Qbw29LP``Vt=JsSWdhJqej&4OXqCJ-C#XW_+Tr{NU&OKC#qYB+KKl)@7k*^-H!X3&g8wF&~z(+4E_!<RwOW}u?#`p_3Npmx7P8+Zr=Zs@Bv%FDju{si2@jDCaGdeI@$A?(0l1lej&<>w)@^APSZmP9(4z$Z(#y%qpHE~o5ot0a*8<M>N<4z+CfiFLOcg^p~y%t6fAgYU0iAArvg2C2;`Zk-_)0j@>CR3s+`4Qe6|Oib#-qdD?Vhr$GZ-D2BX%jxaI!BWVV+s5M7gf3FT$v39(*Z+=VIv%|emaE!B&fq|e2^__)PC`YL?*1P+N;<^7^OHF0&?7K4`UFPxxa2`C<qBwB|2+JzA7@R0Xm|mSEdW16vf9KOpn`h+su6<5jkC@TkV^Y(Kg+R61MoUA$`Zw3W+2_HsQEhgnc<4HPjulV80;<E+cCu>YenJo=~$Is;}{_fXXPUpJ({tP+d`Wm+2oEafZ6hVmFFkP@O_UcBOP3$`l(MsyUHlv8aX#|%{fiH3l3C+uU#&~g391J8VK%u657C)6Wc}*UH!%CR$igTueji6dwWlWe75KGJ^*0hMrboO@R`=yuYpu?g;Gb7_woBDuD#@Vv$C8F$#y2K@|0fMy_t+uXVZ*E3zY$;NR=7dqGYkrLXVXs!)dn(B33Wi2>{myIwI*Bw6pj<`#ZRD$$2z5!&yMY_Wt#WsKD#hBp15??&bO}-%g`Mq4Boayh1xvAof)4ZMq)O`TSk-6G`R3W!fF_+|%nHpJKM-_m$lT4WM`WecFwe##gfYHh|Enk%%iRvB*SR>YWz>|KA<4c7df#=Fu&`0Qo^BI1cd!N}8eU*kn>=#B@t-8S^}qfX#?}y)8!H#lT#^MI_1FV@!tVJRPETcq<ZJ07C~U9jG|mZGZ-Qgj$KgCs~(kQsk3}oRn{hwA`rMX&IwGv{GxDX(Sz@fzoVrJrwFGV`tC(xoJu=U@^!Zp$@fDZ_y%$dCQnZ<$4tjEpZIhtCBWh`%~n!tz}Yt$EUJ$|Kjbvd0Z15)QDoO7EX65+KDg4>y;jA|4`OTK4x0~F}`POAncIiw}oz#azLeF(9y8dY=;a$SmF`c@h&BhM99z6R9AjkvR2jd@kH4CEYi!-s9B6iK64&3$<u_C3$9W|7TF5>ipQ&U)3cSzN32C6klmAdd?mfP8PP4JAnV?r2SUVoXRv@3N9VlO^{ztd%}NqbwiBB+^H^?eOaq(Afn(eJAmSTjVeUP=dyF4Ahm6qF83mKkb1Doha~^&8YJOocHc$bA#AD4?n(sG}!!^!5E#A2nNgkwZJ`=lILKm_zW<tj+YUPBET@Ieq=sIJK)2iX3Du>B14!Ei?6&V=;cdZ(vykmC)#z~(zUN@W=zE(*+1IL9(6s4Y_AOW*bV{-u!gV^uG98lk*GfZ@kJ4ul_Vt!!XBeVF->U&aM1AWQP%dP;sd$RBqjZ7;!4*s`-q{Q8mt{Wx4Q4l{>+Aa~H9d&i*=G*qFmf^6Na<LkNPU>^7<`L(b&|DS~=+et1A!<^yl@g+|!8yBS3J1_(ff1i?8aE*))u^h~0>potLz^4zn_X?8V3ebAijtnKJ;~oZckXbC6{V6<=~V|%Iq3b#k{AhJ@+72cj3@DU68qZ9fZlR;f`L?5W8HaxzP58p3INYeZcHmT<uDOzG*g=^!ySB?CYS_qMr})o4Ze=O>>cRDK^quPFjL5pQ+Tg|OtDZrrGBZ2^|_pSTgVoZsO8+#)3qcoP^xoyD5ov~j3cCA<9KozIN!()#snjr-Zn6%Xj_m9Tsa-A<Iq2cnIFrHuGzdVudF?H(KNT~@ftxxlRQzX)<|=Qai%Nm>9#=D+@)XHLaMK*-L$xYATpL2=d5npR!tkpgUpq)6pvGkcRoQuT(1!E<NK<KQ0{bIRGJKaR=m#g`NwsPPZKeEm_!|Yq6t2id6@PQUo`X)W9f}_mf88pAZMXLDqN|g<^LD;c~T;3kn`}{dXD`GZWt&L=9T!F*b2eR{HRHo0fbF8TPCH(7j`0TYRZDc5FRf%j88ITYF(7`eiT(54s`tD#vah<VqO=g29Mab!~+5G2QhV5ogOxxu8XK7sYkDN9c4!FT|=ZgqBrRJ=wE2{8+0YB14sj4XW8m1Pi9ABL6`SkgoY2HCWip|hh$~M%;-3uW6P{A0@8L)UFb0r6iBvsKA#Hg-nT|!u+ABaYs+^XX?p`ikk^sTpjb!=>=o>g)UXhr8w~|ir#5!zh1_7LiR~7nmy1D8meiTygkil9XG^t#@HjZ@=x)u8NtL;%w-=rF@f3L>MVJWj)8CAbhhxgKE}M@YV@oW%%=Oeoxt%{Gv^MYfAIq3Ea(;ug7k>x4zexf^9J>kvq?SXeZJ;TxJ@NF(9+e5H-)=hHOP;hIUw@9RB3Gfn3nifpS5EQJh8xl{K2YW;=407X0pS_DRBm*Zp&DaKNM`s2F4g0PT6vBOyv!0A&}qL8Z4T-K8gLLR_;+|-NeYfC1Ay3%Rdv^UK)AbsHp-!a<x2i;SHE~+5+pgMt4Vt_4FwgTCn^>}#l?t-ll7KIv?qTN5Pk0oAJl=`3k+`SUOKUEB=yV&=W^1<A8tG_|F1r71-uZO!T$}6!f*~X3}}<?;0xK!?hx@wy4W#^%a5;Z)tw5Yj1s%)06QBQ-*!Hsu7;p;!V{&B4QS=ZK%fouH>3x`SnT3~^3E1^r71KCp|C3f9W1C*M{Vz?e@1{HlOE6J<G%@l9`AxDOSeJ|e5_fjD9*l1@Jv%s0TeJro^PvI<bC+VJH%$s-$PdKSAT`{k%bFg@eo3Tpb75yW6x49AQ$iw#Wm<Ex8)qUB5!1SA;R0acUaB@9(<hCdXvca&M2|eA{d96mQ$!XhyS0JGF9qwZnEt4MhT{y)nZ<TSE4?A)8trOlrkqWi0vWrHPPKR&+qH50tD_ze|32bMj@$q_D8Djl*s8Ofo8Hnge29dwpXv8w6ubvIpsT_DiU!D?up*^x@hWD>!`g5J<1_(Q%N2psx$%a7|u#dWUYn!%T$)~MwN$ZNz^BbKEz~#b!jhJt#<SK>)KcE-iiztyO<T8nYd}w`5>rgtgN4CI0xdSoKV?cn3lU*BR1dht`*ODrjd{EkR$m(N>VG96#tkE^`_}?79%=-x%gTjr!o@I%Z;)q3IqirBYY?jhSzQZcvD7638TlVAA=}v1)D^}V$i=RQ!!<aJ+?;Lo5Xw~kf*|UJpm-k9UI3=Y-veR^#QZ+EitDovq{aCP06z(wuYhq*src{$b94A$DV61rh%N{`CWCJ@`f%*7<STdJ*7M12Hdnk;UF;HoSXuEr9OuGkc%vq&)%WB&G$vioHXMN>HAilwd-kPg~Xj%(oK^mOa>K!46KC0DFm=`Wy^*Qw_|+AlKT^4o#SrNCBTCWfUr=&c$(^I)jPvJt<7oGEAU527OO+^vnPGRWi1msVYg$>ZC&y(i@5;abu&~MpO8k3!pS&%%G>;;juceNrm|>iA#>Rr0cvs;N4Lh1eq}ZRK20Ih*7HY*tdS7PUgwbUP?EX0?gq4dG5;+o6fc&2@FDCXF1D?~8_HO^)_30;x7#XOBMDXqYe8{AJ(DeIqP#y{jgsBWEsSDk`N7L#%;eW*I{-`aP~cjy#p%-G6C0421=xFME-pJDRCG2=mbB^Bc~IiFiO!Ctrdr1kbugGoBJl-8l$!*}KdA^5neA+0m%IO2pUrkdnzZPwF@J9TwbxSy@Yj^_tnL16WYY^1j@!$gtegpce)spk5Y5Mnr4Zchw^Oo$!6a?84fRe1awDGz)71tL(&C;kQ)%Ik8@JBO$+M{&LTdUJ<iLj!%MDrqK?4IMK^=TPIu4r~3gL5o7}Y(kjjR+d2zm!mxNaCG%Mb7lqu}i_BFw}QJ;B33o|_PF!o16?-Ko6ABDGQtTuKvWD<4Y7T09#>vWg5#g#P-3X!xf+IG*c0#7*N7WRUc**DwKSLPNj5O%{QS%xa#5UL<7}^I*!VK#ZL;)-g|4tH!k}%jVIFtp%?KXGsB0DH&QxeYR*=EKd=b>V55}dBuj(O`3GSv>EB8F0i9%r$U<bfs&8`3u*OkHAu`i0hsdqr$Pdfhj}iIww3pcE7ZIR<YNFrjVvW_Zw~zRLSg_wexjmqY(Ac<8Rp%jhV`UvDU&4cg2|ZpKm8j4CEn>H=u|$V^&IM)(W%!7YmAd}mr~XUE2Xq@LanCrtdylUbkg16l{&*JC8Ppb#uyBua4g_`9`HYN@xDprhLMU-yDWHBmGVS4;VWe^ou)2q_hswnZO6TJw)JJ1VD8^PBO1Qd4wL41y0~J!ZPNSRUeVic4=AK*H+Y|IF!>*GUtlyOoL<Tzgq*zdoozaAJJg~`ea$dBrTgsw=`5$j^K1f%9;{fY>*gTGN}!$2GAC*5FM8)haApmDh=N}SMZlCt&Yewjy8(dy7+aC?Y*&hBID|@&)_staq40{*2*75Bh@iKwEJ#epRySXbIx1sZS89OYY{@#PCJMxr-PnNT=mX<3&Q2`(7o=5{<T}2+$-AnaP1*hlgFpcfeKl9(+ihh|Tys?;D_9`)sy}}E+VeaX!?}|q@mJbDXCI<`Kklo*)})8=t;vdO-kdGpO&s~Cb&O`w3$8ELB9<qLy8#Mcpj~ei$Dm{gPVHP1zhJqtgq1l;3@pZC*5Dv6nHE3mS(<An!ST#`+BA8#Dk=2d*45n#P%M-@RZ@ihn)~M&PDUzA&BVSGPnjwaSp+GmBa;a@pJkbwRZCS{zR5>jUDL8<=+@)?DjEv9fh}1d&JEk9elrTcY8N4za9w$7*jxRBx6%LI3xGZnVfL{*wXIJBadxZwXjTZk5k+OH^t4-V8ewcx@_|+gbkA^~J~HMJo36|Xgp%F`4g3&D7~xJkTAmT>zXP#)*>t&(6foK9Q#-B1gMV<cgDzT2`M0pj@P1tp?+l^&*OsMnz;Ky;RUkMZR6$&ffh`CVfGZF`r*|}QXz))lUwOr!fea+V9}EWaCKeFp6TB01>H(uIIk+To$aK}g0pozhX6+Hu5*y8Z)mEyehjct~qo7naH=4YRA2YaFs`8e%@0Yw+GmI=oEuR;lz9G^0p(3MzB`fL)-4h_ayZiC$cn&$pwB>AM&jN)oJbxf@H{9r(B@FzB2R}MdAex90?m=T?&+Vo|-;yU6IpvO<rdf}3D%rrMf(wr3X2JEe@3pI`B0G4kFo7oN&{T9C{P*%g8;@@NXiwm-O|S(4YeiPYg#rBG!xnzItEC&E9hJ=>=sJG8Q0CGQXbGoxtN0ahaMJ2Dgiz2i1KY5^RnoGJh&2;TOxaTgOr=1~*l!9DkH!g|FS@CmP82Frk>p_o@F|rbd*2SyrJCf7x|j%4fKV7Cl6Or-1PZ0tT8;J!a?gMQyfD5BTu~;!N5zy$d_hJ6I~+tP(AVnvqDECGr9DO+*udwaC4n7=4TubLm^Ps$63R*5D*@bS2Na_kPRuk#9(yW@Chpn}_&5B#4AR2Hl93tMhsN|xxtB>b2MPA_U@0V*3K|y+EgJ><GreR1JS(~rHAwg#pJ9j4b$dV|wzrV8K%F_=>o6dd!j2(yXOfz|r{v0c+*6&)f<Z*qI8$r<p)qyBRAaRu8|!Soj8!I!a%*N7&`(r^X<x1hxbTHN-G3xHxyWl2t>%c%MZZdtZ>2`x%D4UwbQCW*7OZ@8Dx+RNh&MCRbS!3>$g$Y(K^$0sm;?(XG}?ZFeif|6M6@^Fw*3Sy6j5&D#w`{U1l_3Oa)-vtUHJ~Wywpcy6!r#;STLv>$}(X$gb2!L&&@SSB|aP{4}<Lp%jx~NX|OUa$jDK_ma_w^;h{ROJWvV|sQH5sDv80@vBi>B=BUUTG`_9$ws!ve{s^Dz9px77%psLwl+2*beOeZKi9a-aVK#y^E9|A9Fz-&bC6g76tY;4#G8LrKcXq1up_`V4#=a*jK90*)NPB1~J}M)_p&tJC4xW9_7-rTHqbrQi-va3YK*3Yzj^IX=wJ)3DkJGduQ#5*c``gl894?Ag2D6&c3NEVBDu(57YBl@jnyOzQrUvr$WS>$p*bBq`^X)|izHuzPTA<BFuQO#A!(i_d^q6prC`2&}w}r60p$+yA16mb8)ZdnKV9*xWe!)2$`ctM`5fleZL+O1`92_D#kkCukKzhMMXQsw)mzd4o1jfSeeGp2YBpmPSkgvvxm1;~EQT!w$^|RM7Q9-y=GhY+ZdrjfJy%wIJ8?&#SRWmOUp($W^D}x5ON(Dn#^M-&~UwtD5OqrxcThA_}0-h^P%1bPDiD<$z&ExN8-S<v`PTT=Kp7o9l77vT-sZkpbi9Nb%GDC)Bw%=>_A8ment#nnnq4+x7`pDW;g%c8o$SKdif_@g?7n`T=4&}zdhc$sY0oLcB045L{S|e*Jxbsg1*B@u&W~Tl+rAp^EaEWRcss7{RdEw|UjT7kD^;ly&6|1qUuZDcLHNv2JtVAX)PQ>+l;@uSJ%WpgZXR|H7_y8o0mSE9wz7WTN>noz&!@Au`VV*O>D@6JZ{JlFBPiPAihGkBq7Qh$$=Wrn=);)Q0qY9h@DFR8hKv#g9lo>WMRyS#bh1?xm?w!nV3dU{cnvZvy<Ks4*vp^XiM-&4S*h7|OGRe1~94p4iM~j<ljF*J!wUkEof(N2j>u6_EG`A%q!?K88%i-F@B-<SmP=~H|6sPo%I|z0au5ES_+^;L0v&hc9krJNx&UhX~h|0u7$F5O^;F~{mILDE2v#>UQJ8}g4A@iy;-Xd>?U(shUkV|!{qsW6X$LvN4O}P9Xj>eMsmtf9Q0L*%0_%nnTRwK<NXc(bGJ+2$87`OGAFMu{dz2?PJ`Bk{rl~oE8fD)>4Mu{Jbn(i<s1y~pN6$Cv+nT{?4;^W$t#a!nLS@+OF8hbCAufga$qy1!<dxesTTl+l?Z}ci<QLB?xQlUxXT2qQCkT|}4q7L`WIKHctSwBb$w1f$l0poh81Uyb))ZX5l6a~9a%f~NtK@jH5g@(Pj%Y8MkMI?a<YAbTji3A=<q(XJHdiy5TgWh}hLT=S=wP_KTD>ik@o(SqM;#MQ9I<&rp$`902h)Gn*TI&`|E7*O^QH?~c`m&`$sI>x|mDJc5$8#*BZ3~*e&B~FQ8g#U$D%0kbRH(1ps4;qT!pqPXI~K}fWSP0Fbf*v1`gbU9#nak4^TYDObQrZ4$wm>SIeR)g+f3sjY9?j-FS<7n2rxKFWJv@;1`eMJ%gu`a#rMy6ynASSB5glx$`*X0L)=S8WB~47z=Jq&iGHC8t>8DioI%>;?snL_350Yl%bUB{71p=Z=MVoNcod9MavU|8Hj2nYY0{S6t;o!AOIWQ5@02-0v5R27li})$Qu~4hlBx~2dJUn4MnUU(9(DEeXH933!d$FB{1*|<jW;-r9(1&aM^%Phwi>M(TB`?Q+u^Y{lj*`Lj_bObGOgNWR9z;2bpPXVT!A5snKVx<UDv}SM7l6Bz;yxPwR}jeyq%sxhZlv`Dy0!3K^^K&cBin%2}Sm(aOrmeV;-`pZJqGeCDAx8nu!Sk<HVHuenyPYHmmxe<1FY46YEu~S&}`UH=>DcYT_TD>psiOlvaWI&DU7vsKl?+VBk99fvm54jvwTEo%m0g`TxGk)b|11D4*_!`(W|kII=D$&F#m*ElPSAVJ`|nm78Gq#ichpwkhzvo_VvD=S%Oo-6as^Fr0aUn1=9Dg-4OT(kil);N8bL*1bwSK&DbfKch)~L%|s+=V|3G?u67OjsqQ2eu2#e45|z4t0;6y##lya1T8LAo2L@@w%ex3AD6EO@um!Y$m%j34zSXvtWxb#2c+q_Lfi5qw`4zN#QX=cnq3%<qYoU~4?fYUo0oK|*nN3@UZQFTN_R^bIl<X<tT@K`82*u=8cd!(qO;gEY*5QcK+?GWChVj<sWZfAg9QAF*Tji6!%}I4IE{<|8iUHWd1mvCz3whFEkwv-4p%IXo~2UC6<!YaMEKB$%`QmP3`;gY<9661wJVsc^M;I<0_CX#XLK8d$)hvM*A;|Nnfc1wO!8OM($}An)(N<Vk1ze6QW7QuNCP@us4|b}Mq>K{wRf@~UT{q>mh`*IE6TYQFPQS1(=!)YFmR@v{BHjIl2kjva=Qr=qiWwK@k$+<_Rk1GFm|gCFdDh;g~jmN0B1B39qK4IY+kV1ITLNorJ)KEtHI?)7MtRanFJ`bnb+<IQqAW}@U90wI{=MZXpQd!(Y~VnWB?{!O&efO+9AvzDAej7@B%vUyU5Lz-J7-V0q6(`oJs&d06zfhpe82g-3|BZsm$lm@iU4*2Q|z$(`(#c8n<cVXrQ5`%W}-Xk8ToT=+DnN1`7+#8s6uBMnhB-hC-9U7!FOKP#^#b0SN@q2+z7lmHGIA5_%xkxc5jif0q&$w%)S#@+lsBZOxjs=W$A9m)_VhSuQ6x_Z4z|Uw59J)O~68rZpya<oPMC6Zce*<H9s$#w*+3Sl`{H=IeA7I-7OPmH9NwDoeau>um~e2~}j3yDN)RH64FUrMJgy-{T$bS^ey$6^UXL1%hP)xjY_6Flc0R6bK4b8V1GDyw_}^s1OAlHfTTw!~&6U3eP!YODUz465`*=wzZ1PX@7b|8%5eM3zP5I;pf+uE02%=mtlmQtOE=uO-jocQ?Uq8P=G2A#zoUCg;5{|+6Pbca{sAr1f4g3!}3VLQC%!kzBk#ycLRx{i`QW9_>#airaeYPtzvF}ySwRWtb>B2se!w_#QGAAugS(kHJ-Wk>n(aZ$N_s0>7vVSA(&B!(p$uF*4+6}1FLXz>#}XRCBp&Y=7M~z*tXVl9`un>b?X*8PoG=YvYcG<tqb?Cm-sR5au;E%WCn|#R-k@7Jp-j|nKVy&&VVI!s*A8|?alCtBCI&ip8{K*U5khRV3;9x2W@rnle|Qql=k75gLD&<I9I3RGY9;ua;ysmtA5!n5HTQg^z;|WQVEW35lSt0P)+y>WA+xy-}KyQ^yYz}bEYC$h%JioOj%cyABCp_sciF>q6arn>84PoNOCZu?(@<9U$=3BhVf9q#UC3T9yx?bg+cS)d>+vdh22Y@DrBjNX4CkH1EfszLUc?+j|e8qjbo)iw_0RgRxz$zr@D}y51>SxO_Ai-AsjvmpumU79HBJzo+=WKw&tW_?4Rx{ZZY#`*TXBm{TPn)DI`8ODpO<$yL3^;77x>)9^NeNgs2050jQDy-6I9Dp7zVDChcxo0iEvHQ^9vePc4=4!3@l(gngy?7J_-83+!V}%p_2Y0ua+|+=ctLwE(ROvJv5H=@FKeONr<eE&ym2JfRnv89>B>^pqzA_wJha;r3A@=0tQChw37X+m%qz>&YMQH@_(=6LB-j=fpd|%cPVJb;!Y?(xC`_RAKPmV1%lc1o)T0dIEd57<gmGn3OmXuLnf>Nft197{6kjNJ(R&+nId&axb9<ewZ;(ja#=SB^Hj1UfgL*?b%=u>qa>+%3=C6Hp;*_w!wTqSRDsF5Am_%uN7knBF9KIcWR%0$ZUdH-S0xvBj_>%Zg1RjN$l1mtxy6?1f12m4=f7r{1tUH%X$Aj5F8!x%1UXo=gnmPQvI3{3c|q#(q1Lw)0Zo;^6jJ2+@Wqufkj5c*Z|K^^+eP^bDGbQIKC9n20SA*CFhUNyf;f|Q4*fSd+g5=*?;g&bkRZI-*`6gkKc}yCuNR>!3PTX2)!nnu|Z!AdwWaBGbwu}>6yhwlYtLJHp!stYdWT{9*3UMrYE)ql;r~Q5XM6BK83CKD+y9#IP^_M9-jD_<pa%CspIq93@N@AHp4jPJu`x;Z8Up`{M$x|NbXWB#jS0AE)vgH<Vh_QCy|;2EYM;V_5zp$sPhi+<GZ0{s+*!HWqj_?)=gOonjyJApONY3pBbn7X4Hd;a?bmz|AA}ut^`d039$=JOj^;C8VC+!SJb^bwwBXAacq+zeL0sy!jS-T+&;}^1V~snv367NSeF_ZKm)rIA(SP<x465;V8_M~xT1qfPDYL&s4^-cN-PTrgBUzBUE0ZFF~q0)=B8?eJt44Lka@MP*|LU)>LL)9UU_QOf3g!0(U|4i5eO=7vg#fFSVE-5a`rb6m1)=v`IPYlF9X{w5OY{<!aD=828cPFNC{UvW6>MEI_>4R7A;vRbXP(d72+mSA`_q4Eua^@kK@H9kNCCZ#9t9L`Do8gi*5Vmz;qPOaz{^GxnX)^+T0XYZ;ZEZ%I7XQyF8*{x9vXxEOqhs>Npmy%NOTjWJZ}}<~T@YO56sEdH{*}K<rhNv!SA|OW_zM6hlA6C`-=BX9U3H%GG0z)VZATE6NmCk*{v`0?b();bN2U*ymNoC>IkZ?ho)t^3FLV0=P2oFaBSOct9ugjMY3s?Qz^7`S<p{k6uN!By`fNPvEVU-{)8Bau>G$74SBftDM-lf~N|Pd8oD?qFjiY>Odk7d~c>>ZlmJbST5_wx9%~M#?T+<<zT=5@Nzu8YNbKQo`?I_(s%I3T3&s9v0fWltTtj#(8R_y{e#{ZN!P}q?M2)XW0A|!C2atNkxD@5f-ps;ZUH~tzKyXbTrHER{cqiUqc)Tce0H&Nrc<7&EZF;!{bOg985dSArRmTy$n1)2LUP_x2J>%1Qs^?^w)l3Ir*$YuKH?5PDQ7&uDdU>1<9|EE%KpDkxu>siB1bc{wW+MEYjZX$i~?1QHI311H+lgsxFu&+x&;Rj*4uE(!}$54;onr(aH_=c*X773cY{TZIqmArw7x~b3L{pfNQBP9RLjx0#41$s=`mO!x04i>K1+x}+#Yi-%OX8sbuV_2e2`uFRdBRQSL&J-+G~@9cqUMVt!!at6>$X>jkCPlvqFH8U<Jc1Ijrs&$N|)#&`~!akb~JL)YE86No3g&A#+Q?N-`z@Q=aMm>SXRM$bm8oPL9&vI|4%VDn+DwY^9f1yCAVwK(C+ofa(-)@s#YBmH710$EK$qU@nqQ>aY%LGmxROR%g5|pde_{@;ptUnMS!Gf68_Q#JF8Tptp7U=*K6J49EP+*;qx;{z^`pGx;xm{pjy~yI%Ck4pA_r4b7C^RYHGyaIbQD4K1!~PAVRNSaiHzj2;;g30vF@G_a&0#w$BJoA&=n66f%D#DtA7$D|Y`+y`c$c3*Xwm^yg<^_vGhg%S5AK{%PT;B_~yEEbK-ac(1bTcC*b>W-_Z1OY{ld-(>~yWu6dTv6Tt8I<bed$EF}HJ?ZNZFiEl4DG?ybxT;s$A8zwXFQ~|5WtX^q@y&>xDu#{u<xO#J$n^5$sKML3k@-&A5WQYte(yzcQ{(!@$ABQN2<bL7ir0OS;3vhG)Y%O;{K8%Wl}<rI|mr5#0?n{cOH#)Gmw+|_7Zm!#B^!h0vh#Ns%~}Aa8NRq2{UQOw8Ne(=BSNR|GbZqvr>)<cr~Y4ky6Hz|B8^+<%?oa2BQ%t82n8U288~mVox%c27a}1DSS*gHnm`p4-(mjFoWdIWfID>++xPM2w!!C!7SxvfiO_*p`qUN^)Z&_IK38JuKvk7L}OaYJdrq^Rk7rSlKSS?0%CbNEDNR**I{k0$B{=+U9ccs!&6X($a<^uvp(VBt5h;v*^4}>f7-AOuuw8QvnH4HQkKjN#U<c(QxH_#Xu?+E`x@ZqP-WITQTs$q1jTYrQ&sSzd%pFPvNZUO0q7qbWG6kKTVLN2ChW&<cVWwh!>3@rQ!YGXK=vyFRcaNYJ%?VCYrK*NN*^TQ&wIBp#!iR8ZYN9y?^Vk4Y$hB6WkWxrDQmR#DjnJ8hH^;F@r(C0g}04LKkwBbX$&;}E!eTf8J8_WPakq4Vx#&(#N^Lzl%G(+C|1V#zfqEUXzC05E8tlA@FR)j4~SHX?SzO=4XN`gSJ`=BXMyhylKmP}1^y#xfoNkahUDT^#GvXG!7VFg3%8DTc2=&pNlSB1g0N7*-K5R_P8W|hO%yL4?v)-wOZ3sun<wZyQ~N=7f}sunTg?@w%Xw>1ofOnH2clH|7PL-y5GdVQDbG7hrM!hIm_W&ZV`$`#88*3~Vmh=QZqtyBJHU@<K5w$o(FTN?>+Qa{@;kf?oimdcGR!s{5Yl!Y#s9#JK?__JaECxZV+0<A`G1WDDOXRg$u%g>2IL`yXJcx^nG7MH$!3x;wMV9wvs8gAKaMy~0VUPrr%1~g9<*}zX#g{p#XDZue1D<&+|Hh8?*M2DV)(Kk1GFsC1!aPN8qJ;f)uK9|)Esa(4Nb*}BMIS~OlmmUek%hg9(1RC=Q+=(@$zlNL8&ytebJ8@zZ0HewhUrvO$kH@^ehci722z5n>EqS)`MSawNuzAkp}wn$)d~QM@GwubGzJ%sEOngyhIlJ>yO!!nek6&3Vn(f`#T*d7)$^jX+RVyM@(>`lY;hgj83)mRzm*KyDu0Lwbq&+0ssI2",520233),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",12357},{"Liberty",24394},{"Story",19570},{"Motors",22093},{"Region",55882},{"Dynamics",27011},{"Geometry",146499},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88598},{"Mix",23980},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109009},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",54885},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67473},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_puck",94946794031702},{"cab_kasten",112042969162574},{"cab_stamm",112736892149945},{"cab_lord",96901247509524},{"cab_treff",117954197443720},{"cab_funfer",123170913039840},{"cab_sek",90330539896830},{"cab_evo30",133353168102389},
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
versionTag.Text="NYD R87"versionTag.Parent=hud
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
guard("hallpic",function() 
local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_house")and G.showroom)and os.clock()-t0<60 do wait_(.5)end wait_(2)local o={}
local function put(tag,fr,p,color,alpha)local c=fr:ToObjectSpace(p.CFrame)local t={c:GetComponents()}for i=1,12 do t[i]=string.format("%.3f",t[i])end o[#o+1]=tag.." "..table.concat(t," ").." "..string.format("%.2f %.2f %.2f ",p.Size.X,p.Size.Y,p.Size.Z)..tonumber(color:ToHex(),16).." "..((alpha or 0)>.25 and "Glass"or p.Material and p.Material.Name or "Plastic")end
for _,d in ipairs(R.dealers)do local h=G.showroom.hall(d.id)onFoot((h.base*CFrame.new(0,4,-24)).Position)live_(5)VIEW=Vector2.new(1180,820)K_open=G.showroom.open(h,3)live_(3)for _=1,60 do G.showroom.frame(1/20)end local cam=h.base:ToObjectSpace(workspace.CurrentCamera.CFrame)report("HALLPIC eye",d.id,cam.Position,cam.LookVector,workspace.CurrentCamera.FieldOfView)
for _,p in ipairs(workspace["NYDHall_"..d.id]:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.9 then put(d.id,h.base,p,p.Color,p.Transparency)end end
for _,s in pairs(G.estate.shown)do for _,p in ipairs(s.m:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.9 and p.Size.Magnitude>1.2 then put(d.id,h.base,p,p.Color,p.Transparency)end end end
for _,s in ipairs(h.crew or{})do for _,p in ipairs(s.rec and s.rec.model:GetDescendants()or{})do if p:IsA("BasePart")and p.Transparency<.9 then put(d.id,h.base,p,p.Color)end end end G.showroom.close()end
player:SetAttribute("OnFoot",false)_G.DUMP=table.concat(o,"\n")report("HALLPIC",#o)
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
