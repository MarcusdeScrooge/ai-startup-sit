local PART={start=true,cars88=true,hallpic=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpqu9$0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8sw8{f&i4{mvz;KAv0Vs;1=qd{PVos{I>MiwYMXHI>{Fh4C;<#qF&$=l7$A*y+;FlJ_%Ush3sycYs$g4)akp&teXeniqGNs5bceeG&rR~`^MRAVnAOyVxas&|sBeGXku#AiAQyr*2teIsQg2Q!$*ygbr&SP!`=dmQ$acNw}<@+L?1OOCRpnwzVicq-^QZSW>Tt%f|!Ua5#!3QW<q|Fi_!UrB8pt@iJ22cX1Sl|+1g5@dzm~f(IcnHCvI2;bQSrE}#FlSS7Qe`8k<0~s|-rIInt|eJe_Ekf}!9#}Vx@tODFe>@(xn|h-pvmk9&4z~4s2qr>R!7j4HX@D6BH4f#8QH2wq+H%eG?jx<y*fTJ9Xx0Z;6kk&oNTt+HAzM4chZrp*dP5-+AmIb_Br=SxR3d}+rjLk<bp(sv3u!v_>?f*lZ`Xnheh)6a3w$@3Q|e)kuJtP;RPggpgM(sfuUk_J{Abp@>I`HAcSqvf(R~*pnkSim4Oj_g-1!<aPsglZK{n`K|lso2pkZm+uyX!)u^KmusMY)C{%_1HH-wWH;;8!s?18sDs8BiGE7UZc6mtdAvF)FYbaD*s2!ip#stP_REdN_A3PnGNmOE@^KsYdR00r0@1P4(pdNlkGoB8c4m#HDMb~|zMmH@0bd>YIeSJB;#%M-e@96^({L~=U*?Jb+xeAE42!Y*gpi0M>NnTI|+r7X5SylUD+?Ei=l@f(5p#vG5&_5$=-*<3Nrxl<80W2uNDIf(8qC0WIxAkXB7s6_7yRRCHY-<g)oEBLYxm@Ldq2Z!_%=pJ>fzm=-fB=gVstYARi)ur#D#aCVy~S-4gK3b~y^Ur2?5Y^ml|`cz`dB<vD@o}4c}}<<*Kr=PLTHd}>&eO>%a60&7_Z5+CRBTZ7oflbA<EPHxS_q+u3f|nskzYVwUQv!nh}C=Rx^uQqB<M4zSCSMYZh%{pssaVaG=bAE~}$~7e!Il(kIkDmG~+yYX_1c*Gb2W%cC7t5+NImLYmaj;X*wj{Q@r<gVe-g#Z)r0heA?0>8P)LN2fmcAO(HhsnlufKKPhlbjpv=djyAw5Fj-8(18QSh5=;2aG}XyE*U;>U|@KYiA%L;?`mF>pBJ}WP!sc%bV3^pWcP3fq+o&wY@h|zIsifs$&s^`8SSiPQ%tu=A+~!xC416YQ>UaoMVpnF%|9_=SXY#eiTZ{T65)h0L{NejBCSOuL<&_SG=vX80R>kf04}5;lEo6CjW{7}Gjq1DnoMrB4tXdH5TIjI<F6D-*b}z8P*v`OkJ(PhnJM#xd^Q2rT9&oaGX0-7Zy$1Fre(D5Q`4q>d}TZW9aJyEt}eXE&%HBd+p@-P{jcS;JR!Ty2|>=HdqSROD{8M%ngt`uLdwo-tpEnjgbzdj1D;;NZx50-oKD1_5LVH<_Sy{VIiW0%s$6xVDypLC%_-|im~N3iIGW@V!0kV|7D~th2CNJAQC<k3@V#(mCoQM%^af}5$Am;f<2|7uJgG1%ZRu%*|Jyj6O^e*`m!7>%;ZDor|9u@r9UqcV$yz2LA{`W@54!=Q0Rsb<#NRe09S}~nAlu=rrPdB<WHcI$Mk5pusDdcoLkbY7g4&8x68d~xW^@~xb1s9ZR0@E}0xfZuL#esjQAue@HtVqoVU)HcWWstWUvwiM5)qHjNNcS*3zbHlsDk$M%Obm~HiE;6JXfNY@Hi=baN22GlhK{Pp5H{{>!lURhQkNP#0J$G{Dmwc0vT1)sa9Bv#0@qIR1(0z2<#Zn38928Nw{awJ)8K_(Wj;T9qfh>eq?;_bqZz7dgllGV393kB}@%=+RHrGF+w+8XRr62-lQHg5wuVOv;k*D6|IRds+A~8Y#>F6CIKP*^^VIYUM+E&7XSYfm3sE<4torYP0=xmgkVXw{Qnox5=-9CSz&|PE^dR)wD8GH#(wWD4FE|2{z(b|61kF6K|t17#&zEJfjfTaee@}>E;O1lXN@YO(O}p6(X-ZTGJ&Clp~<`l4wVK2(?NrGEdPHs`lV+YzuyhMZm0br=sxmKhR(V2$v(n%Y<+KwK07{#)1AzWOG(|o$Q{dc4(0bnUtBH<Wp|Q4i}3<pVC0rBLobHnBPjssI+;wJH|)1G$EF#(h_$BLGCOony6LWI=H?pdgBp#7*<nW|Q9VmLj@yv_8Jro&feM5ONMIW~xov}@uA_^c$zU|J<MSvfxqz?Poij@}VZW8V(^VulyHo9GS3aH1rTqWfd<?S{X_Lvfl7hXI$tfsTYc1LG8kDY{co&T2Eh5|%(ns6fvV$ZPpVt(aGld9mGR{@CgV42vqY5b_Vf5X$pHpHoA0f?_x}`6aCohd(88OVb#l3l(pFlz<N^Zk#Y`f}4%Tyk_n{io-&nYbu)19Fj@4BIb1`G|yZY&4PW;AnNn3|!%bg)nlm%nD7Kj<LW&Ws2l;z`USszh&5aTcn!W7o1Shv6f`d4Qgd3nZ+Q4N6s2Q4;dNDyVr}?W$VyR1P|w&YC!p7F0o1^>`M<m>ae8(Na~Yl0u}Ar&C3c4(c*wE7?`BN_+3PmOeTqn~p9<thIMt;n-HGP*m?66M<E(N_WdZ@p>CY3sHI0ZHUWbA*`D<;ot~eA0-v03R+qpID@@b3JfrVxF0bMKY8thBxD~jzzjtA;LXj%8C45vMiZZPo>}WBx>CuV>}(P{DN$5pW|6o+!Us4VSM!aMOWlx}fAnx#-|cfgl$PaOXu9ioyd7x<MY7}iEW>Nq@xmZ=Pu0>vE>wl6p%U%Asx?Yh+(zOl63s)ZmE;$-^x|-@LZWdHsS<4i*RFR|NuuoXAgy!KqJlUh&-LMHp6WFbimOsF-dZ8z@hmD-kE_km$(3z30?S0Zsh*K4jlNPlm4s-O2q_XvlvzhAvUh0i&|&hVGO{BTFX50ZO?^u^*XFV`k`m7D$acor_<mGc7V2CTg|vYqRh4vAkSq~iX2vm{Vax~V=ca78zlhK6q%Q7j3XZ18P8Bw2m8Y~J(x9UX!B(n3){!VT^6=Pv0BH~q$RHwI2S0=l_sQ;%mb8_KdhA)ihDaoGTe7Loc|NszPF9A+>65Pcq@6=<c2P!uj<aoef~u?%4UejMJSR}W2+m`9ppp2vHr)u%9h(YFw<szk3vT2ZA$<haW!mZ5%JqeOy{jf$IUAE|!VzK{DhbDNMo6U(r!{n3$vAG)I;(&jheN7JZUZTc71x$6uww<%tE267IwvYvR76<BaY!iU^v11`-gSx_y&cujiDr>nTgTyWE|KOd>hD+Dh^p%J-Z$@PX&ZG^RfN?m8qL_kMCjA09jDPw7Rah4N?arHB!iu8#AHA16c?BMC4YP}#u;P#d>uEoWcnU1rO-_ow>1UZoh$Qqbs8G2#3`i~rB8SE_Px#ixp0s10w2aTye^>(!Rn9EIX~xS(LxXiIydRh_UL#v$CfywbBXLorQ-^8b8i+e7mw*kH8QS@{GKgGjdTnzGMMSGDa@Mb!3lX*Aq(C8_b;0FiTU0pzx|mXg_@?($r&>*^R?ZAiTawh>RC;6ozu`C&aU`uOIpF$&o8_AbP!f^9dgS)S&ygF#(4ZowAf<pfAf^h-WYZ%mX$6c|HtS(_b0n{O~ddXoUu7|5ppG|%(i|0w}vsB5iafgTjujjgco_CnXe4VxPh>c2wf8y!oFyW?5u64X@_g4`C~48`|Z1$NQG0`w38Jfxpc4jH@j<nuq~j-_n$mt_r(QlZ*JMJIXixB(w@B8FYVb8L^Cqutz$k~W3zJ$ykKwGH2%L0Y~D&*+V#ZX>u901N4hZ3wLu2c?th7WnU;%~IdQ?B5I*hg`96BA_3~h|u;eIVeCOWt`}M`QF%4P(?YBwcQ2}{ma$a0a-_LaB@;r7y<~BOL9|UCqIAzBt*|815CSR}J<Js+?N2c^SYjPWNM$_=Y_u%}z^Hi@QYI<db%6Q?J|2Qe1th;ttt*WQ<n`fL7u&gPWQ6@#9kBZ*R&)%SaYfSwk2+foeBi%KMaSXdSVQbG6B_E~{QiktZuIv{z8jPbHogMR#P7AwATWBHJ=W2IF_b?<2xxi#FbJ9&q*DW8mn~{cq?mLKi-0pQ;cCT=-4Q(ggq|?cZdyq-U0K3kbRb>?ks*DDX>SFyjl-oAcK4xYdGFQ>Hn=Q8MevNA~>$JUmZfX}}V_UoC*_hnM1~>NKu!{Y!F~*!)46gLK|IN@DK8H>=?$2hY10#w@W4<VBK@8<NW%ljADx^6d!|0zy%rWfBHpO)|de#&tu9Km-4))KVO1RVAahp4z;r?`yemu7$oXgw}S~fK1`xre&ib^vE-FrjvxIi!%x;Nw86KC%z|5_v;4<0V3hV^70^{y%VUdQU~lMrH1n4ZoT7!|sA>*v-3f|VL;cmBborClWGl6VZVq7bKUNQ7Wcx?&??AsECm>RL#p9mb9?kPEA3NIdb%2qQ7MR#KBzRI4e%+N(&$-d$G=V(sKrF^W=%KvX<Rm8?k*CJ~Vj&hm?t(&_vEA75<R-uZllNU|A(C4)wVp+N(~;USZ0XvoOufI)*MLj%HtMr)^@m|sf0Wqi2Ld&Z3uK1fCR@zIgg;$JBs1|2jbG#DBT>&v0Kk_l)76Aq>QoT$^|cV^g;o89@><xhS&+ofcl-H`r_aymI>e5c(l=Zv!XeK#ce00A+P!c0kz$yCzAB}0SiFRJHNhNgpu519-P9q3P&&*z)+%@?Vh&fovu^i4{?`^7mav}isPW$dR8-TR+(?;hiGXsISfquuvwaFOwl5z&DI<7xZT_}w2FLMb6r3TMC5$#F*iXP%sS_lr<Y*iK_dhtn?_mT^kC(Obd^67rCk*uak_fJUSGj0vK84rXj%;NT&{0>X0H&~VA{P(`E~pV>v|-m!c3a}IenjZ#j@Pd<gS`B567W0zC9PYPYWgYg@>|Hm$!baprW@}jF83ZiTlzH8=FbMNdKKbqvhNik`q*PYz;v)0B94pq#AxYz&zqJkQ#cWgaZmJJOfI(W!n$=J|<;805)T(RduB9Gg`g-C3*_*7eMwVFkuPPN2DRjKM#p;P5hbC;;vP!`pBwO%k*pu_&%HrCK!Xpm8P=ulnQkl}%&3ZdyhStC>qU<DHjMKusggnP8Z8FX>{=WcEANR!6zB6aY+_uPH=bhEcT%${eTH%c$*Fpr66R=nt<1vc`|D^?^bmDU3jEmcK+-$q;@TDuA3vv{^-Y5j4=2Coa;PPEqxS;SMIYe8BoWf#?sN$p+L#w)Ut3JVe2K|$`Zzp}kjQmBP=6%NB&>{@P8!g9`qQb;x+*U>IczCs+ly(+cARgFYZ4y5g;g)ZqKu|OF{JxAD>s}<y;UZ}I74v2^fbvPXAZ~#KGAX~aX)`ixEs*&!rRzoEpl!?fsntVXO-=JuJe9IQJWVgqcAy0^I3-iq+pAnB#$zw|Ktf_L1>2JT-rx~{$3A#V`@KJ^tb=(deJEdqHt9H<1bTc~m&{2jHQe>ser)xSX7NRI^qmiYHA0rlmp$4Dgg4pYjIeET^6aK>{r|8;k9%JRXQo>%Pl(meWafupcvUn8{(wZEJqEtZ}6qO!v1#M82MxanBqe22o(7^@#9e#{3OF`wT6i|q6c6^z|e&<289XP}6!Abie{1O(0>;N)gLFIx|d>9|{#@CT2=>=P*aKQs#@)?0l>Eriwn?~nsI>}G^gDy!vA9zp+pal&`flt4lz0cy(DMQhD!^p4&CWt@>6$tHOJ6jK4_(%KnmRhIwU~Jhe8)L!v@HImNkV&O8zd+YVgz?@8j>^f1#?dMVHhSBc$*7)$=x7`lO1X5-*<$uE3#yV)I_kDvDJdx?b;JlpD^R*sv=osDcD2N&h!zF9MRXOQCvio)Hr&;EEzZn>R!}G=8C5w~w5u{2O`viQR&Z94V$%EYs_;lL$xuw%Ww8~Lno^l8%BO^Sk}XmmwIoLJ@hS)bs`99$)yss42mk^Q0K-rK92yb{L^6>;ps1p_2UO!s6NpbFl<*|TLof&_1&uMrATS^TBLD#g0087K;wq^XzE(t5Rp~zY#-)r~nGGXazqPtqc3a5Dv!~j&5&;c7U5)12C@gGO!H#SGrUpOfQ~Js*%I*$`58vPW{MScwfAm)m=>+GQy$6nY`EhkvV9aTwvcAPVM$_u0u2dPC#U0UkF%EahSAhk#?wN)U&gXoZ6P7bs+i)bhXD+M>tu|^~`#HrBQS2jI1yckyRMp`SOMB_JO>1N`+%q8<;!igl5+1a%V{?$~46k!TF#Xi4V${c7(}UU<DA1#`aJF@28byXxxFF7mT<s8bVOu+5EyR+B*?fv;ePE7Qc~Yrp1e-+}#cpn*PH73cBw&tfj>9~QLRp9YMRX!|)Dso$6J)O_<fi`naoMHT1nrrRU7Zl7rs|RUg({#8@M|lqzwaiO4Yym`=3lvo?U|?xGEC&Xq23p#FayUamF_-T@(!G*@VD{o25ktg+1K1@*VkWcy57mncWeb7y?yMVTg>Zn(ajKPjadwvs<<ojSr0sI80xOS=CZgf>AsV?36`s1_78{gHol27_lTc>UQ)*>@8vA1i$?`B5^&RVyl*D$+&2m!*#8>fai-|6$$q2G4Bf>EWPul{%=Jy)UQg<#Rc_z=k=t~)Z0=*R$TVrtKIqfC@8a<M+Nkb~Dx+xUT9g+x>WB9XMfAM^!jm5f$e{46=Fac>QM_*Zm2MDUugQxUCb9O+8TOuAN;p=ZjQuW*_dVO@ih_UYZT4^5simr%B+x=_sw=*Il995tn%*DmF7smMFtBxJs*zL0#FVol<T<1F?NAP@^_i<Ycedtz^2GvOhO{=*TiA3<LAsoNWbbBCwxw(1GH#8*6=xD;|8Nb;A4KyFz@;Srrx$RI$NLzmqNpkTr)QDE+|lyLnt-132DxX61eaW4rR`<fC}+dCY6BlTLvN2`IImi7Nq<%1+M9A(gF3yORkXzz5Jv<U6%XGrjmk>bwW+v_6Q)WKdzpeVH?u|Ckh1^p0!<VWw?I22H5c?^4~)yzD7MC@Q#_E0UAKb<avK2HgK8mzoJt}22*@GQIK?uUOd^Kri!0-l4Y(E{Z8L6uYCrFuK$doU?R_YCjB#;;%q)DUu}LF<#5VAGeJx3AJOVRzU7H8UDo15*3AcK-y{R$Zo(N-fpn5|Qzk?f!dL(KW!`m2i;hC#c{ADGQC87tjlB+OlDnD!noV5+AS$%S$l9ul`Gh5_`z3Ayi#J7pS;sWu_75E;M$Og(9Q>JJesHuX9YifJvS+o=bYMrrPklPB0EkMM$;}Z!z7QB?CN)l>AfTFpmomV@ld863ZOH!(MxqEvO$oMH#d=R1c=&*2_7tqXbAz(R}pIz-MW@hgF1l#Lfq0eiA&<99y$vy(*)HX|&3rDA^Je4h-{A~0zL7;@=`FpWtx_yU`(+lF0TQWLp=JZ0Jk~H8J|5M?Z0-^L{ER1TERbd`}j<f4MMA~$~LG2}4s{;{g3-~>jcrGXh_<n*W(i1B5ZR(XDPC}36w|O0--IH`LTyKmhB-k1M0Kl+CtP)jrsV|nVGmkJ0<9Ou7VO*0PsbW3iviy-&qAK)swwa0D8?5AxeokSAz=~J)zwy$tVYKu%$ev1}iyZt(g^%w=hpc?0*kC(wcdtsYaiZ$6at{3@M(x~f(NMw8OVP@tV?dTf*7zN2xT7bwA$FOh2(?-kgrw9YWZ)ZAO&6wF?ig@bNp;?{UzCL&x)!XJ1aaX7)p1PdP>J*<n<>rrUe?rfHl%D3^(63H#bHZ9>yE#QF%13$On#xWtKwEPZ{2lksGLB4Sz5oDPgH8sktjg59n?&!+B-h5-N|zDGN-;8>z@CSP_}Nqm+*z7B5OF6PJy)D_e?Cyfs(E>lO~~_NqHG#faZ{qgv{AkXwSLN(g@MH_Bq&AuCVk|R&v9>zQwL^e+sT#X9Ai8um_1b+I$E|!XfA3+EGvNeWKfes0qm;{Is^pFEJPutL<Lv4aLA&*lX@um1LuaL^Vt3yT)YhVoNww)-n#n$pD(_y%J#`f}NJ55s*9$oUnj4J_n(e`IBBg>H!#$0HFC62qMgyqDVK$)3@q9RQ`ogtxoT#2RGQNrOG2EP43WwGO`Rd(@r&GgyqmgU@J<yE2bl6!yb$4y;pxu-8#jWNZ1Z>fhDxjOa44U9Tt$aNS+{KV4&u{%#6TP0-GoI>7HQdWso4#I?!y7)TN96Js7qc^#vBN3l0Nw8R?1764OM@iJE7cYNbW({y!+Ff*n<e${sB5l!pxX&~5%;WTcbQXOH!=0hR~Y+%NfCAc%ror7eW1u$A128dy6>bW`wK2qRYKzwIcc(p==YrL)>lb`b%;ap-Hit%X}erD-YafpvFtJ~p;)w}@={x~My&2oEJep+J3Gi`(*B{04INhd440{$=eY@R;H3dWgS@>;gb0OzE==^MJB2N0bNT5KdbG`S+!~o(FHh)D-&6TII7ZTnVVxp2S$<o+`+d9-4&**dm7%;3D*xE#Ar1%Wz@b4*O)iBTu+#x_$tnsy_KZ_QlE8LXe}BR<i~srI#G6g`zgZ59cbJm%x)*r~k9Fay&ioa4b~7!NdPD@IGdJ&)fNq=-&+za>%6!{zr5^uO?O_;-zZk4o~lb6Ot5z9w-XS=EjZEcUJV)<sG8ksW46kd2=xsvfYp=7xSn{yrJRybLpXAnW61*{eQ^)aJ{v9)XTx;<mDRU>M74NUfC@*a??;rgK}LaN@!_lvIq4~EEkxb7hX1z<)kYy6m}_vz<1vGX7jXwI5|(M-v(qU0A(|3%Flmqy<L4^@z4r1=U!u{UkU*H?d_i`7j<=daP;I7;rTn%BlGcTDnCIkP}DTT60wdvjNX>}s;@16cpFXi#98=f=?CZ-acyF%dPUq@r|{j!U1b}IC`(bJ<GP(@{Wgg0ip)naXcOq=S4_@MHGC|(Llr|Pc5#0WAZ&Q8{!Q`f=&1mB#8v7DLK~jb85tpt*5&;yxMTV`XzpZV@1TD-<UC)Dbnv^x4qxn}<q@%U#LwHNzIh@uPVy`kHLVE+4&Bvn0b5vuhI&x7zCtisyd|5#VI}c?1&i2UDs1#Ij+UgPzzWF#*~9cz$Qf2t$v`ZjfNUjVG+r;ty4AL}R?*%WP~!1BmP&1DiO#<?E3RO}QZ5db^o%Pcz2hidNCy)b0#h~stg#!6w>#uvyZA4vn7e2~hTssZhPPM2qD7`SQ38lLbLt@I;_VKjJEI|R2M@7ZGxp}@tebY8D@**J_0$whgodX|oF*3aB`)-%_y~Qo!7uO}VN&3`dL-XnI!k1M>5^!M#i#t5(AXY{)y5(;LU03^E<j%(WYl(o3ju$7_20!SjYSQ8ImD*zF+Sd&1A;&?c=|FTmfjOEL+&-FsNpi|j+)(hGU5Uhm<(GJVqyk%e@7P*Ed??<%T*V{_j!2aMO2e70$5^H_wJ0FS7F{CzgT=o7*;Iwrik#UG4363FePET;H+cO@6P*Wl4&4o_K{iTBHzGSM^ECy$|$1={&pjOmu}KHhFeln-~vVh*l5yP03)PTP86z3yXHHmR4W-2?g<7z!Lq#Ul7>zft+SmL7VjA%SUiUl!krfvq{K(}AWBb|XWT<JXrwugnT+WgewbEdm?uyObF@yK!bbF_wKeqrFT}X3pkPy_f5|uTcS{{lJ~Wbw2!x+1Z1*j(_b!OmjWOL!ZdMoZw}=1jnD3WEg+>jA+X5G?%}b^^1y!-RW|+rhRxC5xhRjY+HT=~~rcP=~am{N!d>qC$g&V3t6ntn<Oxwv)7Mc!@J_&C}$UnkbI}mB$^YC(U76Uh+O4>1dWww6=iVZjp<DthdB16|35<1q`ZuOc)e9j2Sos(QHLLZE>ED+CMLhAidfm&@|-?7~tZ{xacBb<c4JU_#+k}7s56g~z2j?GN40AgWe1%`!KQSP^{#evYmrGW^Lc94NkEen&p^uFOoN~Q+ImnWLn-}YRB#nZnEYf3xF9VgXvUewdZMLRpq7pQkFkRsoU$p)Es3a7d;*`qW!9a0)R=_F?H|2iei!0zsLG!*m)n?^pdn?%-dYMT^$8No~&+=^+!;2ls<K1UhumPq$eL2M1hSkX~%bXU$SVzF+*2|d0FH`WT~sE)0cR)-1W%5At%_R~f9%JAY8q%p}(%=A9DpO2JqR0pIc4nVdl`5k=?^*(YZPlg|`k^Ij~1-8WFJ^cRbc@D(7iXx_Gy8_Ml;0Z#%%O4MN9723WsTYwL&vRh#CAE;gAsaw_m@_%m@mNUPs@@YoTBm1w=*JB+>UTFjHRwuo?XCuRBt^^lLc)evIyAFB2iu}2s*fsR(1u&N7p92FrV8I0+hrx<utioTxl#=m^%_Et;0b_Q<Q~N0)oZrhP@u+2mK6vE4JK~rN)@V!Pi3H><%n2FASu54hRGURT@W;Oe8L9}o}(Ag6K7bG{*4yog6}R0PGC(k>jy}doz9Q564H*9ffvy+A4j(t2;HyjT%n^J(nbuwl&MCnIq1-cJ5QKHMht-Jc#K$sl9*5POKk5F---hnmN+!H#9|3xZmY$rEoB<1*IF#2HsuTu*ntthI5SEzRqGJ5lS#<3wc}Kt-427In(JhIyVB!A8}k>H2t7*rJ>1~GKsWvh;!AP#508))Et&+blzirrl1lNk1&eId1{<Awd<e1s)fE9-OO~fbpx-sVsD9@2D|@E_el8=UaRce9Wl>133mu!eWF<f5zEy|bB|<^RgY02|#f>)o)DX2D$yA!8wMR>B1T}Cj_X#?-X7$jO#20)!(flp6|EW~$mZ)K1dAI&I`_%DS01wJw8kXIM+1Pn<)n2{tC;2}!!`%9vKP!(EbE8Ee>P|xmq&yHi{;n++H~_!9zpeg^3AuCAyTJ5tV5HxbZ2bA4Pn3mvd7g$Btd2qp$@Sm`Z`;?nj=0k7EAzYWt{&MnGY-nN1{%0Z`tCHR{OXO-7}pfP@=j4V?(hC(LP66W0$@rUv>gQ(&%E^KGEGisHXOQsl1GYpRqJvXiNHd%o8Ak+vdyVP6vev5n#SF@jPl`y6>;bvPpWmfvVmb`vITOE$`rEiE!*1vO<`|kvgiibbzosaG8i%n>R5DZ9%0+iD2o#ExkKuhuL~VHx}vl?o`fW5l>;-!N$A*!2SKVXf1yYb-lYOhIkKA;Ut0wWWQQ_@3tktbVQb2v%0UhrY###L31|@N*d0khE!_OjQflIovf%%k;K_*Z<PNPhKXeY3kSp-%9+5-@T?+!SlAlZyiD4J#tmToXh3aVCEQ){2t=Hgw+WgSu?S;S*sURQy?l=syv=;?HsXW7@!&Ns`(ova2MAZwsDVZzE)_jn~>0!WC5~`v~xV_g!`6pIcO3R@rV8t+L|ArziDat5{S|xri*&=v#xg}<NAyH}#;cB`*srpvB^lEV0-KqEEvEAILM2{%aEGe=inv;SB?6#krI&#_eD87gR`;`yu)Dl`;b$QBi5g*~2`p;PO{6vxY-Cl)q*3Q3e7hgKRUNQpyRx%2t-E)(%^8Xo__Wa;AY1H)(7V!c>izQ@9UfG9fEu%XrLKwhH`yqYPod_M<mR>i&#!j<;Mo2q-mJ8NtnX`MoOmhxSS#;6w2{dy;_F0eO0|zJ6slxddtS3kPTxU_iMeM{`0Y-{^P`uY9tl<O$&#@L&05U(q_S#phVFAui%ovb2vN5T65aTtSju(c-0TUlMQS4+3@4F>04+FE>RfXtc45g~f&2r({$nau%n)crPWZ3?Zum-U4qVx;Bcp1-aDlzI3Nd5JHX&Y$2bs%rwN5xz3u8NN;|D1>KwGRT~Z8x~WPrTm0{5P|yh#_|=h@?)aj*3Jp<q9^72<Q*Rp941kaMpW^+UB;jO$^s~^X29+D>^eO)O-f)yeA6LaZg|i{}YskEJgCqdY?^veru72NDV_d${bMQ;9bA4O-z+DJ$Fwk5+bz}&MF=l5dRD-b^u;K!eYHr)peQ>yF4~5yI}sF?n94Qz15b|{1S2^==-2ypQ;8vL~cY(UbbCQAJnX6&*We1a|u2Yrka2G;iBUUL7z8(V}SCq&EC)V*~Vu0aSLYb9#JAh0K+_RUhVH7CUVjcFfr?f>u+NQATed%%2CjXClJXp=hz9Bbw!@=B#M;-(osqkEQ0UhBJRE8^u~ZSfH=@#_$Os50Le(G?Sqo)IY*1O<x_ge({<yOiQe|e@aiS(TDq~RU{L|uuY*;#DM$^10;$A8I#z9Y)d70(IOofS($(?pu$U<mEVBn71>4q6d}~4%THjQM8jre5Ewa~3NOYEop~wWxtqa7CXG+cpHPJ8$h=@?EFNwg7>Rx?ED<jIHlHHSmTsSD(AgB;$=AxwbfSosRLY+2Z#T6Q^ZZKrJ(8%z%w-?HnNOrmas5S|L!>42uZ{kc5BCT4EOoZT-RF+*1`oU2VafA=>NwS(26-*qRJX3&!gVu69ZCNgHQjkd$MGhy$soY?DBpOSgtEn7^$Ji5+=4=K>TYm#S1!7v2D{b+D27~i8WEYwH3%J8kEkB@hTbP=OerW|>-6|LuI@Nend2<|~R!ShC?CTI9j#a|b48yvLH2TeBBK|IzuEA7>motK;>m6jyu64c$V7ZlIcyo~Wr{dG(i|`&1K?5sAnLRd~B^^?~*fPH1f?|S3%#sf}$IlJM#XoYyj37&4eE$)MkTn$nOFev0fMDGQ4|Wqm-w#LimxxHpcN{0*PH+@d?#<V*4li=VyI@~1nH40u5~XH;Ux(C;dibac?M0Q{{f$dxnB7~aVVLmwb*76dg_swqGKAx9z`rDKj6PxUdLpOm#u3Ft(l+07aGM2yp&xR260wyEXRYftD|_h*bF=4=C+$rk2z!CE<)xfX^y=aiyZB{?Pv4PC9>Jhs6Ari~)7B%(;@$!he`-+|MRp}EzuZ680S5T%&?^ZPrhqh}HaS9xslXRz7ZO`@jwPMrSoJF`Q`2ITS`|xi*^S92OsCRb0V20$b)G6{qY_F@4M2E94f2D3Zl@s-05FQW3S+th?g{-3V%rTTh6_dLm92>vzDi!B+dGE!(9{j*E>$!2s?Bx``u2@V;KYXk`Qf>M^;8K&5pJ;6nnp8w*M9=<pGm5ne-nr3EUwzn<e6cVq^?spNIMC@bd?3LF#b-t;^?ADx$yzvnYA)KfgEF7fYBg{Sq42z0CY_zC&5(lscF|v59G3j15G%bePa%&DsYEbL13wI0O9<9V8|=UT5S@)skn07u}V<eW;Dv*A^ZnvzXCX^w9=h&hyW%dO68SsfV10nk<*Et?@>3eTW=086#y5F;7_ady1Za|+cVm5|HumG1UcaT+X$rnN_~789~ND__nx!?qJQw)OYO8`Q_~sZ$c2wLU&I9ZI~Q4@nH~t#47?tuUy%_E0zUIOF!j@X@z-rp%jXlCO<Pn%tZ$D!&&&1uye1YC4`WFl#SV+?Eyq$)MxK#To`T2~FsgE7fm5u~35nt5a#laLE13vF1R-@$RofUhuCNh<sK1OEXpex&hbX{h!RQLY#7(RJb1)u=U{yvGVK$Adqe^`sBR!Y68Il<~yyyXzV4@lfLbO3POsgJ-*^(`kcy$98YbzbnK^Cd>0Lqy10kQkA#MdlLCJCv0spe2#+UlO_v}&aF1DX`-=F`f1hIjc@pel`+DBzzW!(!WYQ_>Z}FwMBS73gP!D4{p(c069lfXKlBXU_nxDxnZa2?JdVDhD6%;zu`BTs0ossPoXFO;N3HF<01{|B`$Q?ELwm33VA(10;ylu%w0GgF9g|q9HMFeM`(vBm=@{2D)p4Z}qeH<yB8oTmVTqa`EhJvRZ;P4fbe?=GLR(kTG!pwR2IG0(Ek>54ULm!=RoB@k%N;CnAQAe_&y9H)!A5DKIRcUafv93_2jCmqZg|6BlwxadL^7>{Pl;7qI6Ti}47AFIZ1(Z{Dda-GoX_+(a=^M42QF)d1|~ghMc9{XyJYXvh_`c|&=D8;=5v`Q<d8-Fm{UJGy_enZBX#R(-3`8_}Sv(~ulZDM3+8)LDp4iK5gJi+drD5aI1rps`DNGX$yDMGx|$pP-#96fCV~qGINocQ0xI&adsmZAI_?=Qw+XsA2EO$YcU5-R$0;dMSk9givd3=K17fZNNYk2kXqFLowr$v<&DXKjX$qSSUnY0F?gMx(5~f_hgwapA(=K+w(Dvq7`gki|l~W9e_p6oMU|l<RvYUIKx{;-YEQaUDmp?001ay$edETB20_{pfjf|^%>cyk-S_$ivC%o%o1~qP^NUX{MDQo989_5H*M*E@h5s?cQ&nG!eD6kOtaJhRy2Y%)3c2e^vBR@oEtN-*)n6ua7!GvK@l3mN2!=mSl999AOkU5EGaHI=UspvUs^8P3cxml0x7C92V!KR{Nt*WI3JRv++nl~vz0<4GLMlcI$<^bMIYBM!Fg9Fq7Pf*l~EzJu*bI0nwdXGRuiBU{xMv<H;?gYYa%WiUgBOSlVP38>~rf9?&MkH`-2Xq`Zthl4Q)tsk{h8Dpx+&et#=wqsuK_IMbL`Ql1r4B7fDJlmJ5-kZ9@Ds-lb<6b3<I34I3^o>1zF8j|lxJiE!El${OK3>d9Ya6_WYCe!4i|r1Dy~)k*s`64jpLJ;-_Kh_P8bSIs}9(rYEiiD|GzKyuC>oFgEVy(7ODC?iav@424$q2!+#oUk-OISo@H(VmA3km`<%WeG*I#3k>pRsm<N7Z@1Xd6xBL9G%XiUeT`g2Snj9%ThT?AmUlmNR^^Dwh{y}BZv`3Hkay{W@Zqye;B+j(ehTd`vq;a>$@Pxz>8x2K54RMWNbAQHb(%IYQa~JlWPiWo(=)f^}$tDqKTHdu&C5&p-Q7G71P=^{DUvttFW~Xse5x<CN5;SzO&S$7h*gP8Ehe}vWo3A#!$mRT9w;I30KW10O^}y-Z+u-MiSw%U~r!=t4ND_&J022d^5p=69Wq`G1f9V>)J(;8c~^36*^yhwd*k$vFa$6_uUc-U&5Bx`{bOR3YpzQ+IC5*E^jNSvNR<Pw}iXiV9oS33wa6b7iy^xt*^T2_4kz2_PcO8Is`|Y$jO_7b~<ky%KZpJLM<+p9yZ*^;vnc#a<a{*{*S?1np?AE1~*GWllx%g*adPGog2PG2e4Ej69DOO|CCQaRmtQt2p^^!jwfS!fn%q$hNZ<SD{`wz&hwc`rr&Fckki^&@hx^NQUbwZxv?lGfbgniajeqe`qv=3ih?e<P>>1R<f}FhC2VA`Lex;iB;wUNr4v(b);(h@Z?i7)zX#hcXJd*rQ*`3hfprUjB!qMIrN~oP-jA@DB;p3HWi)w8=Evt2NGg&c#>JCsRT01Exa&#;Ub$MfRBv;5>XB=}W@sn+`GtQz=lup{7{*k2<*`A@t~M?BdvV?8*}%C8>Zr6*N($XK%|{N9IO;R0Ej$RAC<#0S+PDxv`W--29YWCEXE%oSSH%_prKipIp%9Ss@&F;|^HXDegNu~B=aW7+d1_yvXW|U5v7huUB%tCAul#Sed1Flz%gfY-I?v0_hV2W2Dhee>1wPDS@a<3nuV_g9EmI`&w1MF^eZt2dTm}%_KntbIrPPhejkC7<s}lM6vw}KbP<{{97dhz_bCckNAJ|;2cfdAKLhK3(`YRgM0*OA3Ku4cVHP&lPi76Uv#I>@Y9_2z@%Uup;l`f2DPc2-m)6F^sNVQV`6g1_$?1QS*%PwjjD2bwcGd4(ZZ7HveAJ0Q)KE%<n_oP8=F;YhoK*&^gS`!DS$op)Y09ouUWX}Z8#WD=Lh$?kPHer^XL2<q7q^ZRgrU}c3uzE!#Yb2?{jUSQ0lP%O6*+4<9K_49k<;CX6>9&?xdM`8!c7`7=_H`~+iXaFc^ea42)aqft(ZFDj+GiYd2m{^odnwg%#Kl~IwTwV?nwtT?rBaOw*1P=sF3JX#Fsdb>Hh-Kb^7lDQ{jxt)X58z3gQNan^jS&2DpiHm@$F|6gi8er{3|}L-C?z`<hUgX(S>maA0rDz_OmeB59wny#tb4}KK=K#sx&5f?R@BPU02u+?#pBUQr}x=;zHC_pK^2Sa+O=h<>J#7ISTlunScQ^qm3&*9B-XX|9CB{)v%GY;(i!zy;qZoFEnH90hGT~hiO2rGi>+oH|t!2W&pV#rr}oO&WsWI&DOLHM^=RiU4?~587KXP7ie2vmNg?P%M8+3NSg%{1ZONg*<!2q744I(Qsob?o#^8#xp`$Us3?$0mfde?#O(d!W3=Y8(p~{=E_4PeRDFO;%;WT^d05jFqn8#Q^rh-D9ebScZe?`r5H=AeOqJC;%p5Gsee&T8?Y`?^CUi@`Zq}%L4(<U>if~Tv&cWo&^t~>8Lywuzg_e`TzLrHf;9ZPqbD$3^oZzyT$-B#prL#B;#oC0Mx%%LO3FO7ZqEYz)8?{U~)%83-{Q)PhT*+Kz4<SCyWBd8tkO(7t8+CbZBQ8F}R3lNto+T(=Obl~FQXWo@yc(LU5!x{xjy4-2ig=)ZCR$w3Y3xslRH`2gMlM{VaH56_{XynaiH4s<xkc(x`dY~4;?u-fU%bWkfq6|M^=7}%)>jYyM?aRQz22s2A!2Y9;i|0I%q0b3F)h)TuX_0ra>-o9Zq3q1A&QysrVi|cMn!oVKAE91%n6kB*tCX>C^?7@*dhwBW4g_v1nOU=7H_Y#&{H-q1On?eGX>ZtU?dYXLp)OX$k09o8cl#+&*h6ZrLYjnOU8DMAx`NQXDO_Kn|Ss3K7VSf6Vw>WD?Xn0u>+qpa`p4J7s=WaI3>zK7BmVKpj-?WNlDZ+a1|f-dG>fCJish`$nAI8$&(e-$6v1}3&>5yOc#aqffY0eaOM=&S4;dL2MVY=RRf3SPh}jR69fiV+=gbD25s%6f6p{UmS;Y`YEwqUtzjiU_GAz1roY9&uYzVTcQQyPqSP)l2Zk<?%%j;uY$TUndzmt2o~#>?+q>3hASl0jr}@wL?Aq(%I{s9@KpiY+jTvYXSavbK1mJVd5aPK$w&R@VoX==4bnunbce(1{+|}U`q_K?5!0}IL_7R+j_fFzQFmqnVsH*JkxSe}_HkJ*3yuzJr#tA#5jwL#W@%*h#*oy;G51wlzb$u$fs1qHrg&hkEEm%}5SS$N0h&{FGKtic#?@B$+HRmKd=#7uXe*H6PL9=Yk0t!nNF<(WU094s;T$^%|oOn%c1fzq9hW%&-aRR)^5{pF_eW2{>AF-0tqTtyc<61&AgG3LrXytoh1$z@izp%|pzmCM|q2(svmZJTdprpjMTLc%(HQ-T3d2=yNC#goI!&Ijj%Gj~Uw*a{Dibs$LFPjfxrW1KL5O(SS=Mz?|HGEk=mvGD2Vv$+O86VTw2X^>|(i3Kq#}<E(owjUTr6myC*5HY}QvMzRdK<v;X?7r-*0V%C-&*ur?ciMRjME>Xs_&ot?PMQiGqUuQ$)+;gyOA3T-jC1IOSedgyj9O(0}fw3d@uBMbA8t7$MKZkQa_)TdLJVRy{c~v*O<2A@g-tdaB5-?AIWsy;JSk|^~W<{+on>`RA%Mk;pHS16Kz4Mj%KK(QJ}hJXePmsBWsz}jzM-x3Y{F{Oxjx9dX>i_>SOuPZ43zTui&ZHMy?0WVn6e&u>A+@{E7}OBe}a1wJx_0C^Dx9ns_QQ0HXg7CLsd6+gq@+(Vs}&pkPHf@!aKV@fBDV3$4(R+R$*T$hIUx9JcP_S2h{(Jccssp-Y3Q%Mwa5h|*Ffpe8*Je@WXj0K50~eJu4&gRoo3l>e}%?&dB5Pnqc-5XlkW>uLdd`<_9Uuq@q!KgWO;(lNXj=Oa#M(D||YERYiICUvuew#g`6g60Y5NJRrAaDk3uboXFn1U(fs=ueFsNCCsFEVUH%EbIy(D_>8`vSY8!K1@mk_Ii9Y6!j92o{W&Zn9{*=2mo3Z%VqUFDT&_V+_48yXA+|rDqH$+6_jGH#HdS-RJUQ&tnI3%iKXOpaf|*CvLRq7iX&6=U017%Yd}mudN5o*B*MxIXNLjLDvpA5t>h^W_Co&YMc65+lT{>A*y$`qXb6GV1aPI^nfu`o-($u<$z~Sxns4M*B#^b9r_8vj7plZbUCJZ(F?TUXcT!>cXwzFt167rx9sp3ulKchown2NqTy6D8e}gdX4F9FZ`;TP%1Pu@AJ8nRyyQ)-PY@{9<Rz}EKm&D8{g+)8!yQ_EiR=Kc|i^meWNW4V7>J`fSQr9g%mwXS5fU>m!4dc=R*jC+!T^nfu|C{8#9IQui3UD%2B_Xv}7BmvlSgIK_m%+{-jV6J+@&>4d){yaaFnS>F!=jcb1x2EQ;s1}oF6A9c8;CO;)nLG6Kaa{6uB+eE!V{B=Zrmjm`f=2_`VoVWs15tnIG;j_a8!$kr>r``^nSJ+3!HODj|{2`cA`+H^C+`*A-3kWw<IeZ)l02Qa4;`EVnTDbUe`{X-mRs3rRsp$<VPce<jY9|QYixt79NgGW)E1UzvNH?*4sq?){QM`iaHIb(LKOrLyTHsOY+1yFNlS<b4P_-@^1FT-bakZmRN=6>Kcl-w*eBnV{s61F;q?!8>N9Kin~3d>d;d|5R}MH00pe8u^C@chu)Py$|krFtr$Q(6u?r99Js$H;uA;wf+E>Bt~l`(V4a=`#B=Vdt%G#|i1Xfua;-~qC<C;;Vl5mSLHr9_AC}O!P%nI&NxH%Pe}*L+*_`4C7!(HOR$6q3GRg%Z$zhsD)bOKtI)e{ft+~_-7|c@sBS;SpE8{KT)nTAc;ORu;3i)0~j?gG5-o!Ul#=7HJy?FMCsR&=+3P>jCg|)-o|LXeKDd?d;1bK<kc;7UXcOxrs8D*?7d;1GE#`?3u3DlDhDl%v%lBs_uQQ|}p{=0%;@{F*p)-|n_7vk#O9;Wx6s?a#5)lLAI{Pq=P|7VR4aU})HRra*C;UGGJIWfG^>p6kg@FK{_Y}N7CSJrWD((^=tU5-1w&la5cMf&Z>&E3FHy_*8O?q}gj<v;)KJoscE=?JW9wzWw|@l04A6}(#@jiDp$p0Ep7nIL+nZ{Ipw%>zYw7$XvQ<y1lDG0kpB6*d#}jS4Ey1Hk48@!BasCku4V$t4|^Fy|5p*$g?330+EbV13hk`H7qme$M^icM`C!f<)|kJ{EAwU@(o+7PwIqUH%E74L6SB&vga07{98o^Mbj4uLPeSak6Gn(tk6g#vLKiKJSl8oCck}dbTr+)gcCEU}*xuKo%hWQEDw8!5zm`6}sr@^2a9V%BBdF=aW&9wrVFOns9y`GI3cAC{H-q1+c(*`~lwGiKYa%D=QtI1AGNsyayO}5vCxgdS4i72cKcr+MLz%P5Spae~CKcl#`uez?d9??P%XRri%Ly&xO7$UaYSogB)G=&mR3+v4@FvIOn$F#exl)J?M=xqixuQ%JO=$Tr#<58-JfG$j@5UI?0hS(AtHVF(mc=QkOIpAB#m8B&eY(ufll<^<TI`6Ev5^&EhCN9aJ6glzi6Z_wh+Z_of{tQ+G=F3)|pYh*V#+&E?ug#wFpz%}1K;y<)kNE4qHvj6Di(V-$x`8g8v*E)4%3N6-~o05wz@djQ5~pac+JvI`l2&oxXLVB!JPk&u-NK>ztw-(Wc9k?;h;xZiy*QQ-WsRTifWOtWg=vG-+ceH{?2dpQk2zn9IH*u><Yr;Va-5jL)tt2#2qg!D@Oh<CP+GX#fDh4n)dC?(_3o$Y)_Lpdl=e6QZ=W{l5-5fb7#N=d*brBm)(b^3Jq6M$y{JzwdPxy?T(Q0S@W)%oBc96101-8vTU!Znr@L7F|?ovkt&ex81u1|`G%tT21~Ua;5*UH{(h0m2C#&i})iftIke!!OWV`+=C%_vv6$dKX!2=7N`#jj*u(K-C+5+S*6_U<Odxu6^>^L5`sHp1JSwk6p{vS-gs^!V~0Y#~J3IcPf{!f4g4#%HZn3|5Not0wA0367T9FOBh2CP@BOgh>HC~0&f5jv9fprz<w>OJFS^Vu{pH4_{FHsr%2yj9mwfQOS2B7)k$SKmv4!)O@WG_412ARfsu>=7b-%Pjfv|%YSsY<mbLO?=K*TK&e(Y8Cq@qvuzjEgq9BR$vaS0(T&P``Ezh62ebPVsbY+E4djBL~42$J@_PWMe93vtuMc8n1DZB;(<gFDT$S<|x1R>rW6!34PtDxwY!Wr{A^9poy2jv$a;Ro?*!*R?b!RK6H2W+192e+bBZP`-`S8I2$u#zuBac-UK&gjYL%l?ssmBOms+rJiBB=*BeNC)pT(_EAPOsbf<QH?_#i^LAU!bZ%L7HUhKCpkLR30eOPtNmGo?zKPdLwT~=ww!ZovrV|&pC`E!Y8Ut|{NyQ7k|jjvtlC(b{B<wUSaWI|oZV35FokL1J;@d?g<mDFLq;uW8cow6seU@)nv#ZZHVm}g`KY}90|^At3qsMEHLwMI)8f8Z;kL+w$3P8jY9HRATnj!I2jUKLFGaaP`A6GX1xUjp<mA8*Gf2JNGx3I^D`sA^JnD+}Rkm3{G6K!hV_p_x#^v1swG6U#8u9wv?Uqt4Z@f)?&q1*niF1}fC2RaCPDzI-vBQP4T%ogZIkxYp#F~7+*c2;P?FqR4eCmaWPFI1zRG>im`d!^o!Qi?VP?bro!jFQHRj@DV6o1nkhBHh1EeVO1bq*X2tS5;$)=fe1P)98*2t#>1&`EDtm?*bMji*MrN>bHPsJdR;#zqff47TfE*y>jDc5XI!9$uI`LZ@>73U-mnqDqUi6I1+jC}jp4*(3<_q<uLqa#rGWlEBzD)?Ra!;mu83zUt`65f-k-%U|Em*Bzheg<Uu*qn+PEpv(ml+KQ%H4)M#evW!q=*c>2?yB3NAW>YUbB)QG{dYqIWp-t6rlN{2IVQ)??DZvUI?=~R#WZ`m6yev~i)xj65a+|ZBbrU1J5F}#KMmSSUn)16z88+*KjDgNIb4-LK7rO-_(Tn58`e(q0<u8(C2LrN=FROl&LjrCdA^|78`3Z((C_b!B{##3JW+}Fl9GQGB##tual1AT7dQzHP6a#<<;V{w0ERoX4J#F%YO6Hiy+oi0Kcb?-2m^dBXWPd_jcMrH1)yIPW4`k`btqV#79g~3z7~Ozgu&LgKndkhc2a0$gMa(1d21YD3%IU_UQXMC0X5It=A#Ag9f=hulO+@+Nl<5IOZ(7fqf=61amQvP%Bb9+VDX067Xl7+LJffqL;G<z8H`<0fk)dhYHhQ>49dEren6h(CJm|;Pb$R_##a%wy2IeAC9eTo?ezZ6ui%G_AHYFpBBOCwW?RgI55%^wqKfQ5xDR!c#F-sd_H}d1dhm?@-uz~3hz#!5zt3CSS$^uh$qLL++@rV^QKpt6vURA5RzAMwbA{T#A1;ZP#UndBJ;V9SMYOI~>pV;UKg(MfSH)lUoyRUK>W}Q~(Vx0I^Ip6R?zt~UXAhw@-^`aCVWC<4b#NT{FFaWS!WdUqOh}Q=WCNUgqrzk-FE-g4zFgEU?!mh+K0Yi!xeghEIwwk2BqU@zwpvO<k*KNj-^5851u)sqsupf9F>DkZIO^TVF?z8kiUbq?~AyGJa;E#jO(-AnhxT3bh55*xKMKs9@&DOjx+ZZ3MVivrI`3)ceqc?(z*m!Qu@)#W##4pxUjIvQ<c2V@d<Jpnu-$Ed;NtS0F$y-Vd-yA4P>RA-53SzG<W>pjiG?+mm?schQk9GlZftYF8JBscc2<_h58u4C_Eu?b8+IdfmC2g;Ztsp(A!%ND6-YK|tn?C=IrA<e+OZu}}CJbB|l|)};Z(Wn0sWg0>4BJBe`E-Av-Ut?k5<Fs(5DSQ(qJkD18H7Q<1jjwmWk>}oP)BnLbvU&M>f(w<BrPttgrEa&9Dw{-<f9QEEk-e~q|NlvM`{_pzt>Sazd=oU*eA!#Y>+8cS4AFJ>1@_cc8nwVL#5fpi3vA><2NzQ+W(reb+iJ=ArD2~#&RhUw5A~d5Z}0Hez*sX6Xo1MGzQvV(ZoCI%L`EZ$NSH~nJWggU|%1UHWjh!x^BRCJ2%-hbK$rNW+sj~I<P1h`g>@PT-(J)7>|y=3w<-$WTzYggiUuV6YnyqDkb3ocr!{0pc(w^VQ{PQv*-^T4tC((OQTOZX6gKut9SrOJ=ES+4v-30@76G3>QT19NIG>5{Cl8@^rAYGwS<#}ekSFhV{^BIU7V1;1q_e5LUthnFrMK>H7(5}Qr?$Tkn$<1#R}1)U;o2HSg@nB?02f#y^f~=qVArA6hpr<a>AS_Ln<0pX2WBaHN)=~YkMn<ZOt8T-`nnEjm8ygP_|NJyU>(gFE7(M_;m;hsAB_GvsE>rXaBwiSdx9`R!h(r2StHmf6rH0e}5k!;Cs`REB<NH?vizOfl-A5G}}Ztx|r>ul5WJWF!2@{T5>T${1>f{Y_wNz-E`EEkJA*rB2itqd)o`?vR3#nrDP*e<ZrBYburOoc`9%Jx5<zY?k@at+#UR<r2dA-_R~#C-)bK%<d0GzMGZa69OV-*63^XXA95MeTe>)s1jq{LZooKEXx)``y@wH-&s;9TK7+UQBdf@~gg_dj-f94&C>B%=8LIf%O^Fngts5^+!C(uagop~`wb9`Lc$*Y+{p5-Ea=6AhpMS5?B&bYY2>FR8`q!EANP4bhKbt&OLR6l}^lptz(^V#=u>r9SOF`Z{w#pW+mv%~wHoJhF>yf`nSJ95y%@i!TEcf{doDPK|jj}M|Xu?bsekdPYi$79npDnrUW1)46X;+H^TNSZ*?|j)k!kU6Vtid7dB4_LhvVyBrH%JazGn{bmRuaRAq()zDh$_rZgzEZDU?V8M^yB-(CNV73Qu|M-x@^e7QH<C%`Hk1OZixm%mz`L|p9~(i9A{S<5_KRVjgE&Lt0h@p!yWoW&TtmBH8-+2LWi@iAx<$irK+73H_hzq593EsYo3Y?dnuzIdI4!!OpctYR#Cqs{ZvIqA!00gm9AYwd<;rUJ2id-+fjw#!jWp!b7>8!UZNjmHi|<piT?{wIZV|9Q4u(aE|m)HCr=(ucZKq*?no3GWIB~LKskrohsakf6QTk@)Jxke?B5(kD@yYMS<;84FW-Fb{gIF?=H(pHI!Dw>cc;6{8~fsUYbQSm!2gB1B+8QNDiJ!x367K?#-7Yl(7q$PD`uym7OEbm@#?08HU8ZJf`Nr@NuhqEHu$bymLp<8O~EZ8_#-?;)z_v&!Oz|S7)%0D#9R28hmSyW1sY6>yG`VOqhYZds8TlmxG*@G{tCc%9Tym~<nR)njn$RfG}I>ey!<UuQaL9IvXdYg>=GK=IgHfMaD%X{zq(Gu``WFsl~u6%=;E%cizSTow_K@mw$Ji!yc|{DuJ>9z1pD>PSF|aVk8OLT5D3KNB$i2Htl=h@WXoDQESzrcs<zQ^y@HdYZ`j1_QIt59lVa&#QR0O{QqIX8h^la1_RXqMNTeynf(^p)H5DNS5i;BHzfo4JEY7wv=`xFG7?qaHHRra>fQRhem7{pIy5;;#@B13D+y-Ix0pS8eIin!|8bMA3j77_*{Tg&n$^RFL-rhQqOWf0_?<cdHMuPqZ<ZUok&=Bj>Dm0wJTl@5D{HDQ|pOqX}O{<muD(-ZF_cf=#`0YFqua8<OaK;kt`~fbwXtk?T`wVUFwcOr+=N>S$*^2c=Jh|FEZ?b^_Sl$WQYFE#_#M?mRg1N4cBx`eCZk`-WzR!oM^cSxK$1sJ#%^qUO**8FhxReT7+r0@=4%TGf`09$T>~P8#8z(zHc@;YIM#i;;o%l^g)uvyEX6k!g+lG2N0sT>}P{8k3CJg!`oi-pc+MmxlQ$=q>dB~V+(<o@6Uf>4oKufA(nPpZg1@lFM0=qQxd=_)??MohWwMe~Ea{qCVEBYXi)`&9dn2-8!LuPDw!Gzdl;R%GOw|Dt(+(L<%YbL!ag0fpAda2`Jh{YiFc30n|{Edpi18A=IzvK8v$qK>WK3%NH8*#@mgkAUv5UUR6TthZuP$;k8r?K)9juA5+4CNT^lz9BA{6fYbF`HM>tHO_qX+KlgD^jLTyqPE>*3J`(#ZCOe>W5?2*a$iMy_pzIAdET>e>Y-J_5Ip8($T_YA_3Jf$FPvX5b_=FxI|8>X%8UbKEc`hG?hsRIg<v>czwvsJOX!-qs0Ye@OCmv=pA@H^wn>t!{cC~r2=cQH3H!9A{5$+NaY+KsSCNas+4W|TGF}k^y4hKI=$0O0-}ahj3TZ?r<=9x49nXRhQ(PjvxpS6++wr|X)lPI+}<4|gPokV6OwQp`{8;kf=yFPOQdlgK^?Jn1T!+^<#vWvUQFeDooL<-6ocjMp7z{hz(bXi)4)~DsPp}{U<745D5cmVa@9|gJI+<8nq{uRIf>HBN&wm>%J&&;K&lAiOX=EhKR8YRPCl2fD9@UVI50{l<P{t68UgFM2+@x)LP%V3-&NjC#n0!&U8lBq$3o9d?AkHW0AS|-Z_2)DWZ97W7^Azh(Nki1hM2(lqG_d^#;W<@Z}L2p10<%7*^?h$N<ASCH(Gr@o7nCx`dixCWu+9)u2Ov*H=r^{aO%cqoZ`R>fBQj7l>BR7dUXmUy$K9Y)z~B$wJKlomd6*Rv8-JlpMo8123Ig6N9FHH8V|$15%AE>SJ86%5iDVsB}j!IzE+HgpMnCW{gkNv@0G&SjsKi!)j-^_9{hTV-?;we=vJ#^Lx*uad?FSfy>eBjvP=mA#~Y>ab1hfVGrVR`PTG?jbMR?sF+W?6mc9Y0-Eo|AkyBqWy!Iwt`9yX%4kS5F&cUfh9<?Tu<h7~;W&&MC=^n30N#ott0#(GoK7LoT;{owUH8MD!t+hS3r5MSdm2-<|kB+1%S?^p(Ds?z&8ekSe6Q;O=VuP>@{==fEM+6SF&%SEm2<3NfumY`co8z|HjxX1|&HWou1qlJnHlf@$(e)VR4C<PkX{1WDfmVV&%_Nbsl{Z8M*!zdl;3YZ+3#C|b%rVD3jHhUT-o>)50yB<G4WqZ*&<T#J0f^3!*_hu#Jw}5QxKWgl2c+ip#EIMCu-Ip7URC+y>n!5T#KaLv<uCQ;85Yv9dIqpVF+3&G$e&VDvmLz=U(}8`i<Raa0IU{5>i*gkGu7snfjrDikBz2;cwSH90HUHitVC?5`o*iw#uiwBL5Nm@3K>FER2s#dzoOKIEvW#6+9J^8kC9oOWXHn!KtjlIX4ieiNY5R_Vk-&L%-S;)yathq9Hpqe#jX^(IWpwQW4YN6s4rgNF>doAi-g8Qnr9!7s^nMZPzvWNV~)4+QFk6eK!9B8wx5gBa9^X663~T*hL&&Kp%SA;vxmh9Afm|a8w>@R4540$XqDc&qg~A!+Y+#VVeULyBwIYGmeK6lN<X!qLwo%loVWa0nnsK%DwMl8aPOtG>yZ<>Gh*294Ggn#D1adGCdH}kzLyR&6;}kk?;pr*?*<Lm?~n@p%%$+>(?&-)3^7G}m#?7rvtdhh!h2(<ZfeKX!9nWrqNPN!$bFsfl4APn@K0qDUBaHG$krk%ay1ZnW&-EHR(B`n(c+?sOd?BE2Q|g#w>O|YTrF3%jsEtogB<B8Py_cNHs8aC8!t5dSwvfA;Y>T6(eF#M^8J*y{1*CjzT;7tvD>-aM9U?)dz0A-Cb{$63<ZXClAY7pWN9kye0+MNCjH!d^z|fl(^O!F?5BwrKMKu@CCEn(&aqMBj5Agx5g-#S@s0~?nTm>?JELX#Ti5<|@i{7S@VL;shENh)p0zMPd+Dm~7%d5<ewYb3*<67f>;;%#X~UQ{WZic_?z=DL0){PmoSQ}oX_MxXHl{)mwtHybKM#lEJYM`>?mZ$OpUGPv&V4W%C1AZ<nT;!I{l<5$lJJ0U-r7zqWYOb9VEBtZiI$O1@#hh05cc)ciLR;AwaavX$I-BCv)FW!+nF@v(**Eoo7qOKKgkt*t%SjYtiUR>&y#Dcbo##%1hZ!YZN4BTfx#X<qfk7+wIB#gdXs3|>Y5RGUuQ_)aC!RwO0UM*KJaz5Gqt*nG2_qye+f(U4X9CBS}MWJdmRkcn#rU*&?fdOkQoj+j`kRBZu|qIs}#`&Cvl>cxJ$uIZ)S5Xo&rVg-uX2i@JYuswoUB0oLB6f@~A}2agolAkl_Fjqkr-c!T>CqUxHa0JHc}ippU|v%ij3w*yzCX2d>djjG?ty1_#e$dmGJAPj3|r6p*>86N;u1)QwAFk6X3~>Ng&M^y%IiYGT-#x<vXGy3z7FkJ=C`x1fz4O%eC<SHR&qz&)cSe7}OD=QyF{P~<z{Y!2*ekCO0t@A3kF1x5AAN1m%t{Vpx8Fi|0gy8G-0b9R((wX6fv$Fy}3zeVTLgPVpQYj~2>9i<Btwa&2PsRXk~gAEVJij)VQ6Vi|Rr1n=~paoc00{;=$Q2wJFzLXYfVV<~nxWn<vc@!1|g+&%y*DO>jJhb)ppoD-O&iFh(&ttd1&4;P>Ka`>M$tXr^YN162?GISLOV8KSyMta+pyl&|M;K7~8H_ZN<G4B-{EB_{7t2b{-3}wR(m^?xSFxH*+atR5@(x3;EYk~+lS@c(8F|j@BAesoo8cew@GQk|MVJ+q9*#3c%r>Exih9C%#Cn7LlUHR;sFUnXE=u@j!9$Kk97ZShvK#3yiel_}U<fF~OURRsDssw}{3}+&Co-T@5(qr-h)Mr0fJ8%iOQ&_$9Equ7B|zV9A89)*0B{0`CSz6za6j9#1hL(0B}9>iLD3+^B~`WFJ@?09(do;1sof1-IjBJpR8Z<rFLX}%lO#t6_E6FX9zAlhT0MbbHp7$bThDAI-90hwO8-gl6poh~E%(jOJa&Ti&2<(`sP)f{|LlwN=ZexdNCnT8FD99!qb<8MhtpC|!uMRAjA#IdMiw&0y|B;`L}^-kxFWFdDr&glt?CI}t10j)RIUAz_9!~SaNW*SvU+G>dl!PA@*9k~mjwP`P`KD&yBUGPezOGxtgUTte$xlBf(rE#xgWqJms6CDaHLZ)w@LqNQ%L#(aJSgSkpFmc17S~@ZEsh^AvLL`HR?kA`{YHk%@z+X>>O#8+h|B(D<MqGX}=@(TXqDFywm{7701!z)yW*RBgI>aEMm)=q(sL9fcVqg`#*vj*nUCvqGi?}KyMgYYG*)@kxlIv-1%6YLpNCM=X1-!u=jJogrN!j9xAW~(G;#!rlK(2NV-1&vos-V{K=(qv8CSap|%9}p&Wm*^Ok5$7kQ^k+H?3+wD%f10J%=Hv^^UYL=x2Nu5#b5!e+28*aRO)5Wz-ae7E4z%otWi^{@FH@V?ZLZ9&$6M25)y5RNe4FVp7U1o;#wO7#mbtuOzi$G*Lx2MmWKEa?($fbn=@%N!;x7S{4biiJsx_k9&-rEVU{Fa4i=UBi$O4PbB|(vNE;e$1E<?X!cJ`jk=n*5{gCgibvywAgbFRIwb$fvD5STpRRW<$^ep4ZSEX8gvs^I4(G_7y_6-(a=jw2Z3T|x*g2k3AInBxpkOo7#|oqU&gRM$+-j$VWkLD3zBP(c*rOTq4o+5W#@?_P7loYlvyh|>tv1(iRuXjS3dxWdb2o^DiCHGid&MpPK$a4ucu>W>nB6*G~g5NjE#xd77`oHGZKc4S%a}NK~N-#H$0oi1q)DsA*{g9w)|aYF>`-m4KEaEnThpcM-;%s;dCevkFtVx^FKdGE=Q9*@LvfSV1y)Z1Y&G3(W^NIT&v2jA#Um16^-UVbXdBST7y3(Z15bBf_1(i&^U>}e~Ag*5i#uplc6?JO-YEM^+B!=yr?1W87ox-qgB)Fz+{9-xiv9wt-zDKMbk$OeP?2K$xlA8M3W3HG^Nx?>fPG?BHpY49Kk=Sj)e(#TAwDxHKEhKF<Z4cSx4Nz>rn2M9MjZwtpn~qf%19lfdZtdc_@Vbp)ZBxpYp(ZJ=zs^elK#^?VzML(IVK2)06V^iQwSj#M3vmLt#HtVX{1aWANf^y3AfPeVbI|RmDun(@Ewhc1_z-Ai8<Cbs}!OK;sV3gn6ARVwz35JtA?kRus=fyywWw@K!h46v@3mn~OC}%Gv#ZtCx0GM?+{?jvV12o<DR^h4*GOuX$c51Z%5IP%{r6kaAG)U_XUU515J$#Qt?)w<fpg!|~-!fRl{(ujPpB+hvQzIO&LG4#~-mG`!0K&bs^=3B3+i>A*?oiuKA5_u+`Sia;Ux#068{Zc&`mL7;*1otz)mlVn8-?9s2pZW|Fq#M4xtTFX5c@;ayCWi#q2tA6VwS5HZu7ZTDHWg`mO4XGX|F)au|Jw{ZdFd#}=^To1|N92-3|Jq^629Sm?YGFl60jc6PGdJi6wxWbKjKcHls8;XhQuqX2pK~zIk8TPi|59f)(7n{%PWA!B%+>)e*H*$Dx+T3_T|H+gR>iF!1vDsQR87UyaOi5dsPHALrt1OZuSg&HdmIbHSutT2pm@NiIYcp%Gl}fm8_&cDrTl{4)`9qxFTvA*XFLmdC=MLj9!Vk9Gols|vVXdaz|dw|o(qB%RK4RVRmhV-bHYuoWS+;a5?s{QQX<5sRpIADdq0b+J!~;w&S{dM1#So9OfSdsm-^T_=Vb@zNIa<sciLwnjvFgoL;`37E?YETZIS937dZxh*sD1aA*^NeTq6MEfRf%Te+y&N6q?!#S~8N)5CvInq2`07{YkL8>K?_ZzKFB2oD$747LrC9U)SLw(R4g`*T&j+fIDQu@^M_b%%uu1(n@|nHX+ijMy|RR+?v$pFsY*uYtx%u?Y6)I)c7ieFhv5(_v%r6WaPPj?;4|Z<E84BCx${QVtL%2HDpF~jn!&78O-2<PGY>rO=syDVTyIUJ-i>gBbqv&X&}@XwwIRV@g579bpsK}0mxq67e%b=pJpYm?Bf@7(8^g{QZG+smEf0ws2_Q@@0x&isY)HWhGy~zxCjeX6gci^aYD<@yRTRG&=1wPio4x=H+U@>Ce|i3JByf!<wKfEM)(RjQ!&zo<W%`&-{pY>`4qk|ict^fWPtuCLZQB?Xjr285)5;&5A~`6T<i*w`JOq$jYjFzK~nJeLLfkK01zfhW=(WGNhxxs{dfF0DQy5Lp)K-#wyXbkAI=AdACHtftE-0qd|2jVG?Z?j-8vyG)-;tcvoicwa~KI^b}G3{Lg}UsK5yMs;SDj=<vwp0hO5cUXu_GQhUoz`McY#kZkgBo(>;?{I_SRUTk~X?md$MdzC^D4oZ_5{g%+=<6MSA;5KNaDyhUq1Xq3AE{n-5la@edAOarxPmGqv$pZaaWer&FMlp9>=MLLNA4Mu|LWyXj1M!JNwfHUuk)I_p}`X4l(|F@urRmC;@I`eakqlMP#0-6A)YAqct=J}7<t5Y81W&PQc!-s8wA38=^A8#4_E)5Fbf+B(le<eV9%i0JA_B??K_Q5w-phC3@eAJxWVoVo{Apr<iXJK8#escqjP5Y+2`V)|!oZOt<>yX!4EEiH2EjkupcPPS?rZVHAf4P@4N<$?mUnepo?(;Fij-0+Mhj0*NIi>RPbI`;jXE%^0eHvhU4=#K2p56LJLd_UVlm`LFZL;3qhp9_xmq6LNSmfLMg{|ZjuhCaUZnS4zo7W(oY}$K_n7~6$o#yrlWn#_%Sb|NyxD;@)Kyc>tDL$Dc;uksM8uvS4i|-tcOK>+BcA`Sme_-OXMOpoq!by0WjkTkm0v@o6{E;jyR4Zc3Scwzc(yGx}S)C;L!HLXrpB~Osfh~7a!MoW#U#dh&EXRSy32V1Cb@O=qMF0;?fy04ni}c;|;Tsu{7_To6>Q|S{8M}m|Aua|brGT_DmVU4+I#Y~<?J~MZvO-4<cFbUN=vCjJFyv4u2(7LfH5N-eD&VLo-5RwWM%)^q!~)P+HN+m|1G0Zc)fCeY;8#GfWDl&Zhdq&5kUMYjloHgbwgn@Lf_FMsO2_|HqX_b*@29FcXK0jB@`HTMG{p3sk!c42f&PpjU9%w|?z)2Z&ghO^WE&)D<Z(#UCLCpKkwCNrBBX{Cy5XanKqrdr*k9PiZT6Lk%gv!A^AwtP1hJW?@eF`{GLPnc5OHaD9EAA0(Pj<(-qsKz*4bEjF$yykugKT~S^OdY+N4Vmds&<6k7;0dQgv*<%j1%6Cw**cvJ7P3%jDFOiCg={g=#Ct<GUV-X?0`opO`I?sIR<EAm4l}h)pqjz8=tB$AJeDEKNJFP4X~Tqe!4#LsI0b!`<L5KCxkh1udW4N^vB^)gAZVPt<ldXU<?Zt+d4Gn+U)&a;JaQG)(Q2Np#!)jtodB(Ux6HQ~Y@oGGqP3Co-|vAQWOa)@bF&ox&C)4fsa-Zoy<98lA)UN(egW!25){<VB4gclyPKzO?$7kDffNIhqYMr_sRe0HZpEM&2^XL?%8mh*)1pb|p<x6DEUYt!5HtroRITz8vrYRC?PT7Kb2Y0*#Fgb^x<M1&EGfr=`$?LDPH`zK4f{t$N#=n4ovz4A&g#lZF>mjRQSb&^}El8%}J!pn26$vIU7jR{7i3XRQUBLF`9^^mCz-YyaJYcpSI^2_1IrY|I!?PJ;$60MIK9>RA+@P&U}L7scY%;xroK*Z5@4#L+`!-oX^^epL&w;Nt#+*FYL+&;<RPd)#KA95%jkCC0oJBHmO2L4<6X6dG^lV;uz=`+>yE86uns4&$n~>R!C|x(2FI+(t=GOG<6p3t>Lxs<pMf#4Te+%4*&R?Nvx%E~VHs6@|{NC8yYjn$8I`Jk5+w{Ro>R<U+)P7DsrIGnZa#aXtl9&~HH%PNCWehWc|mX&~OzLyZT<QVZwn6s2+~xJmhr`Q*i%GkiX9?qCOP(fB_OQ+dAq47Gf(ro#IK7Hx;K89X*-N1S%VtEJ@K`KG$yqS|6ov$XKm{_FwOxw%eQ00CC}IX9EC(F(TRSL5#sfJsGEOHvS1NkKy=8$O&$sp12j-e$FGK}^Gud|)|@fY{xZiiLN9HnR4HN6D$y(`%mb|6(v@RRh`Huq_N0j)VnbS;chSx3@$QSs|~686c*fzsz8Ai3wl+-2JBZ+BWF$W*kS$;63pQ2X5c-B;d&?eTgpd;_zn&;NLH@Wyc#~gYppMWuFIiASjB*ZZwo)za%GxP3WX8_X9V1P+=7@xwfM4X*8$x^pH9LUwT_$RfACUNWD<%(k!tVDUhakgka%`TmWj;9$s1!wTgt?(X$1}E<q^h!ELa>vrCjU2`{M%Zm^n#{UxZApmGs?!d(d~B^?idt_6h$8Z=1~%aYiajCtYMGjdl0x-oT0z-=acKw=>)Y_y7_-5X#RkuGU&d5)K#Ka}LK^LuEGL!q3ok__9Ez>0dSsETw{GL?mXBb!OQ$YurJj9n(~lKmFu)On5{UOHkH7H48W>*acA=-agNMxpg|+TQXsf`BV)9x>=UAe$M9%S#u+4e&HCrIF3)1~7<vx<IO6z()cxchNe6lZeO-E%@Fgx~5QY-B%o^Yf^njHIpNRVnl_oF2`jF)E`nd002VOJ7XNYA~!@NefQ?K)c%HCxznV5yCu@PDCluD4XgT0@D@%OY3mH1XI<&Sz_R%RoDIDJNXI(?H0JFJrfFR{hm93@g;5C+6YB9a3(+6yc;IXO^o%S=ilk>~RLaqu1Bd9OO&T%WcDPsiwyG9Xt0c`%35vB)Q~#5?TuVgm<M<UA)w9ml;%k!$MzVus{?dx5qouiKy)X;u-zY?Z*N~T#Q*J4qUoh=~N&4-3MlxwqwdmfN*bX3|x~U0OGM(yYryhf}e<|xe{$FY_8E6vm;df(>Y=pUq!m_Jo!D8=NPh_fT?k@{i>IXR^_PzromO@;ZJrZ6Bm6lRwgEn69Z3B12w6ARksso|69k(_|nV@=%Bk8hM!Vp}kIc*TaNXg1J^{WMZaNpTXKI3+6G^AX>?Lo}^Vb(IE0?Jk_=@C?3x=c~*dIr)^#c{M(r_L$wb}Rn7-D<iZY%;Y)<nLrxvZe{TK$+-Kl$5RT1vG&Trivc1Ib-IdA19mnMEj8ts~4T|VO+|I<P~Ta$q6!4@CNUQ^y~y7lx5B%smBi%|4N#LV5l6d=qOWq#5y)DvD$S~g$JH$1XiE{Ssy`tdan;2V}(1)&id6xn#R=+$Nq{%)4-&PZ!llqel+3aNFt|}N6ObQdMavC>-S_}q9Pz(u;skRZZ`*<2H#4vMpPX!Hzt!o<<@bgc~)IZpI00X7$Q2T5u&HyZPJ#V{*+Azo46@XivC0Uj(^1QpF*oW;#^_OL0|+V@e4Q!*v7vEPKMUiOyJX~BH%vOvC_F-xEG-it3Ou0)060Nz{%gmCVXV1!z6^=ZJ9c7bqq{xDf!b-tl?!GWutKH+p1u;fuwJXEn1&^w5hx&i1MICQUt;e2^dZ^Ls7Ud;ZKs~UOD&Wt)=vD9F--lh)g1d12AwTsur6K`#52ww&gJsnx}@4rfESyHGT~eIGY9b=@-zcq=vY;z{_>VX#GKO+eCSNf%V@*PInR!@qSWzXzJ9j$3Cf5KK5sHdRiV|DML)P&+f#_A=Rymipv2<dnsydG954XKie<|NY9oQWb~Y?y28{UHpP3kbHUEMmSc2}x^Vd8cnf&v9kM+wcPoX<49pC|b7QvB3pbS3&Oy4(5?Sqg+c3=ph0HgKhKa}WVbY_whfarhwyYC~)3tYuztY<eBqSP?wx+mimn}ORcOhnte{t9Np{3A`5Mss5SUb^RQwhdIl*9w?>kyZrMM7pGXV2Ig?qd2gT+qQJ^UM4yreZ#+am)Jz{L)rRBgF1%<IFJ@vi=7$o~P(?(t8BuF)L0qy_)~k{ql>}iH%yJJk<LfaCO;P&a&-(X9jcXK`h-%E5IM3+9#vcA~f+;9vE+eFD#G01e>r42?8@6i-mIFU`_wbZ;zB4@cH}jli3r?1a#0FoI5jFb%$_Y`hVWg0p;#{KgS3(?mOmM$$bgs{_!($tCJoLK$>FVV=AjwFF|kF_sVH4lHFx+&Z2E()PTu2x3UwTO2ma`sTbHyE7%g+LnHWZTiD6huwY+%(-B()6)w5@g4#Dg<(wE91yv7h{z@3Ef9(Qo`qSdXcBrHTZL_!<Fl1a*&TP+6#orKBZ-5@J|5s#u(>{eN%snf-+qT0lxH4JuT+Kvpw|s{K#b{EJLG3=vO&B<6MiO)yFFkpS7u$k?tj8x`zw&Y3cseL{Pan0wQv)NYuM1`>)(+H0d=+S$3gc%YsB-%WEz$-{3OKAwy}qp2E8&GcQ_-xI=hDc`QYRnOcv>Aw6w|I<2iv%VomGmnZs6|7sCknwd1mY@BwxjTwGlEnxxv8?b-xx1Aczf}*Sh|~7Ab(@^a69O5|I7C3cUgn?Siw}1atvHvqie4p~);SpXTT$Ot1>t7o+5wKDRF4hZ-C1e|FenBZ~z1Eqb_d0k2SIbN(?+F6O*5pHHBfw{ICu8Vq#zL76YwAW}%k6BR@3t^6Uk5riCP%(jg-Ro$}DyWH5x56ro|6KO(>$Oc%+KUjk#!0Imt!5Px7TYv;KHq|%?{B)r%j#Z(@HS#t+{0zfXGw3$uE{8dnvog!qnu365^I@%?p>FFUzbAwX2uUm&DXhe{+1M;t|M85FZ+q4~d2D`#^Vp0ctC(PX<uKf4_XIsO&<Q;7^clTbCwhR}rJ8=+eLki@(9k<Adby*6VsI)C@<K6QOdvK%c)c#TIVYDag1kwXL06|guqkHF#wKDzM;SCNwP*NvSk^%;lkpi?^~1e3!e){WjgM;H<Bs9l&KqhSaEHeH(Q<3pVg<c$CMw3NfU<Rk@<Hj1^$K%!5Ksg;0h!hOB~mtyrkrQp0wsdRQ?U)fm8rv$D<nWA4GOiZGjvdxF_iZ)Ev6b|C?5$aTMkIL<Z<*Y8aNcouTrY*$`NC#E@RDdPs=lzC#VX$tH^GcRsv{yfF}%#Eq>lqxKn-0Wq+{J#vjlmKCze$8%HHP>MA@iz`{?`14esqs>j5s5_765b>K+ZS_MVM`$ff}mglFTSFls0r2Lv08lX{KKhqy;M{K$jW<h{i;Ovhk_IV=|wMq3;z9K~EiA7BnQu)nd&<q<mjv8%J&-%36srrqS7&=@9uwzZtfc>O2i*27*3F+IdCIGLE=zO5pumRF50(|Mwv3gD<gK>t`XEPUyZfV-W9@=Xp%fd=8lYo~)l}!Sa_YIBW)o47=Wazn-7pc=HW9MITdV<TCb1Z{J&AF;(+qA`jvpL2trnnBd=<4K`$^n6W87<uD^CASRu-NJ5LdrG<PanGjpDbH(mgvA_zvOuZ+WYfqKJW~3OJn1Cv!n-f*b<o<W4mXc#*#o5?-l`@8_2_7aDbO_+n7_jtPvdRz_A+E37ie6fv0^_%g~VnT+tq6B&B2LGJ^j6TnQ0~(j=rfa1xBf`O*R<bzTH3;y;v^>CDK8%mML5p?RJ|Q7}>Dw7SvFvMI}AYX-fmUIniQ21bzTqvpvOgOi*9iwXqFCRY8zQRTL$wI{P9oR+!P?w)PPLShJTb|efwN)x!1!iB+kk=rZjEoFaLn2^?K9PdR0O<O}$CnL<@!^tPV8E?0C;^*-GD`LXhQaGfCNgqxbc9MxP0Gk4<1+MPf8nRgvis*G-!Vm=^b}lL*;vIOAG|%L~$8bR#_eSb*$)i=rHyMR;VTUhKupog4>ZzogSENgq(yW!2S@6LRMh;TS(b!<K^@@hY!+NOdA8(K<lA488Ir#HSlcFF}I|ht<Gf>*t0^Bdb$a#4Qn&c7WPED;%qHokcVluF>TQD@=tW;u-5&-G)=6@TAkDECI1kF0rQHypB14RnZVy1sZs!Mp?tzqzgP-XXm5%~&Sz+5o%N|{nA*~50N55WARD9%bC>eej2I2YweYWd0wwxIb+l&lvDWwzZ9YeW&X;!urM$ka!<g)-J@XjE?+txl4!rse7*D$D4D6pC2+#1hzjdF1g$s(CC&DDGRo%t0&@o!3Zbq8%msdciOjJ42rW<$u`kpmzNMT6?;hEXDr0m1H`qFQ2PFwl3jOrewP!en8}Q5@NX-5TLDlxFhCJU%JbzA&M87Cc3l5&31!Z7$hYC(`Z3}iCkYH-!ww7)f%lyP_po@!l1PPXZ0VT0dr_~gDx;7sX7v|GMuA*ZX_kd6{=u@3NR%qaVBVts6cnfP!8UmJ`lt?usEBJ;hYVy1p%23hEacll}EB)2ZA*{QVGNNWjB|aM!T)oDKj2Dg=S!XP$jcou#qX9ec~KmGn2AL_9ehuL<GWh4LfeTO5Tla;gVDVZBh=^y_NSDDNo$RUJ44CcVY1&kPCYe0#k}wf&^}L#-+K^F&dG)Kr=82!A&o*-L#8hk<&tJR>9-8bVwq_H?B{BPMphDh}Wr<$rY7!;Gh+q3la_31=2kLIKxT5I}Kbi5Z#n7Ft)u0y4Z3WwH!2J)N-NlmDw4MgVY0*z?I>?FZ1xUa?N6gi*z(WA`s58>l}uL&2b%mu88r&DgCX;_~6h-PDA?2-nJ!N3*G=uFdZ!;Yp6SJ8qmd0xKYW=VivFD9gMh=tQ>X~a?ah5g~z?l7R{8F0A5;*e`__%y`bj-W&oX+dDkp2Q_g#$N_xf{^|wKXB5~*hLb*fMgTA(+2!4*eZ$){b+c-W6{5$(s=g*-=UcSrvUdof~4Iih~3k8l(ck9179??w#tI2A%0sTT%Rbnrc3LALI<o-LJlMfd{97V*qy+>TdKo1p~g$U+<it(%h{#ZZBy7>^KgQGy-R&nHwIs}t=kjV<snxP*e6B<ZbIw%O{!Rw$uIXqzDh*j!n3`j-C4cyqpT$_l9t87k0K2~I60lZkJ!@>_tSSp3F*ASK?z2VQO5pN;x)?g%7C~SEHNt#76=ubR>u+t_BQz}~rO|Gfq<ie+U8p;rw^ccw%P8)F$yfrQ5Kib3Wm>HiS-ejiuG(TTTyvi&U6y&%}Ci_PFtRo0rLkRzxGAiB9i?j^)+ngzgmJ&x;{#L=*?Yu)-MYhb-Duuodw8|;`a)4`5mS3dcJqa^t2X->`1CGU;<s>(G_57bR)0vqZB{@*_W5~d>Gq;e}jwu9vP}TO(|56RPh8@nW9O5#b>b)^6f@%URzFB(8{4nE`WcaacE?u_`Vk1rI9+2}Iz~Gs&%7$BGVd9h*&tQ=Dl<CjOuOwkM%mGr=xZ{+!)tvU_w~DW^nY%JtclqhrC)noj176c+xAtlpUVzYLa4MSs7;`DN<gqB3zC*c6G;|s#ES1YWi1-4j@L}?olv`#tvxuP`{Pwa}$?Olt_!GsbTkl*9u{JOa4YLC9c*HUwXX0J_FgZoby!ab>8j^4}uF&KinkTipEZd7?M<Hd@Zv;D<<1n7Qb_<h{4zPrFI@su9Hg$<kv0k3FawW3`*r`aedJf@<*S|`Hj~O|wFM-FbiQ4NtJ|Z*sd@V%o*(U73-dl*qj~FsN)p3L;FJ9O9t?Ur@B5o2j$5&XOXSWk=1O}T;)q5p#L*5zJMkKN%i7nK=I^F&ZRfNRgAE})v>8%w-0}s5J<}N#`(0gmqel!Kf@N>y2O9m^cMz7JIq_%^l?0cE;kTZ`^iC)HWJ)q2U6lE6GA+!l`uvk#icZ%vDg*q-@1akERs?&4R>{G+TmO=8@gPv-q$@bBUV%XrDRb^1XwK$!~&<N2N%IcHYB1>xX|A2s5usI=<9CN?M8uMlk${(rb(MR5b)A`C{mVnaw_Hq$Drf=+ADP-6lR5J?S5KM-+;8ExQYKF#WB{b?NI3a-Y)g4omQwCR5f#gn@-=3mylq3JTCjWktaYgz%bHSj)w27h8L~xSukcx3ElY4KlBsSboc}N<QokZ|&uE9Z7ZYw)5Hq%+4O~U$nY#Y}|>qtw4qJaP~9+j!^XG$=DO=4C4AYwI3B_%bHN~a=He2g`owAa?S=yV(CQmAe!=dE=<LoZQE)Qi@EL3q>_|1{X1KF?11{15^QD&#hAf)mpO@+B^Qe<{Gh$kSK#jkxDX?tDchvsEw)L>!k9QkO-1q*5V3VVLUd(KnhkP_e^{4>rUOj45^o`xnbgD~uYECeNg%TO5otd@j2XR)jtm|HeO@L6L05W1t7#lapYVAPEdId&re=uMrP02f%qGQq=Qgqme_n9%t>)o~{Gc9tFGc=ZtW@ZVr_%{d8waFG$}Ut4())R}inI?@*zh)PEA;97i5`gH4@%LEYweI?l#`*othnrWp6ivj=8fJ%F^5gJ0?eAJ|wJeW#S2WZ~4jIwY6YSzcZXr9L@tA8gh6C<e)LI?`jAeSd0!q9?E+_#W>nhT4Pv8~~GFh4XJ`nm_>@w8`J8!yFYK(pSI*7ilR{jMqp+6J5mIF7(59d(-`hO$vOH+xQMzrArKg;3dK|@8F0|()0aN97V~J8pyur+;#DQw^(qIQ9BGu1;XVGRVy4FnfHZ0AC{uQM=<$AQz}kiT#{``!XUYWLVrdJgRSNKtP8TnS%R!VyJi@%-#9-jnSIw*(vI5%X8tBB=AVEk>wMHiq?9(~V0(uz{q_5GLR>D)1VWz8N)Wed=k<|SOEqRJJE_l-*uxS$y>4``ryi%F#<OB(pcynut~Y}<6u0P*MWWm?2b^W#qX)AH(Kcv*irme|+N;>lSZ*ehfd`oBT+p_m+++0EFFzf5{Xbvb_N3uqstr=JX;U1X7OXQbJnGOZ%p8y1<A}E6NH5}NARzkL!Wv|QvR(er!Sc??_}j1>#45M}y(hPV03<K76g;vsLu*YQ(9yCmX+`IFJRvn&@zj%FQM`}9G&p9~fa&VRMsdELW~6M+Fmz)N6nR$E(D!3j>RiaAs5n1XP8KV696qRqc$*@13=>bGm^PX5e~BM8iol(hZtLVofV>ZlLn<OEj)bkUij~&)5jO$n@@`^h>fWaR>#X3yl1Y3lQ5GYbPSPEgdHqSVg<?E!wKPtOZxl7-xqO!$ks8bo&w$nNbfFJAX+zt2h6y<fAM^N{-*?WsSV^USp3l`33;nKCu;)(RwHa)L=mdf%c?Bm6wm1JkG1wVeArx-T6Vv7nK=tU<g$MD!<u{KPu#in4<w2ka7ekXF|EHP-s#w-Sv#Aum2>!SZ$bdD&g(&K0D+K1(m(0+=-2#A|Gq)?;*mB!}UZYZ{btKPtCbA$=Fy*I(oWM|3*A4A=)rwd<z!Zykbbv+sF9t$aIV(461{6qiL2H_(@(!}d401QVx>a(Sw>)-+RjhwtNRFZfU;>a3*pXw3$=@4SVzpoN5`PJIubO}#F;yxSAsCz!P74{#!6CZp&WSb<e&*s&*cbQw?Y?cu*B?-CcdG565xs?2$QzH^faN0U(7H(T@(A;}z6vCtk^OUeEN>HxT(jKtin8OnL32~vkaes)j6r3me%AtGoYYTm+6b(WYT^7u35Qr=g$CNE1<xqGyMs-@2I5k$U$64Pp+;1-_j-|oxsI*pGox`(jI(aYLqx6NU<eQHS$3hJ_?HN<J80B%Q64{^UE(BNj#aFdQ0lM!#SU?hW@1RM8hQ*j*txL{Lj}oa0-aVLcmgoSqwh3&qqW~v|5>ZAqgf(r(e~-_RZvbLqc37OHbaOh)>t;}pvDlm8Mb)tj;qLGCM=`Nr7O>e{n)3HHZy&yI~EY)i+h=_27+)m>uCRNqIA3EKCE>zkKSThSo88qn4q%<XCQ{AQ?Lq1Nz?K6DjW-^AS=inI}w+v56P8&V@QIS&IF3sIt={qMR0s1_1G*saMD%i(SsZ~aVYN>S$r^|93?dxUZg3Mw2QG1&#e@Y;ng$WNa5sScFmOpApAtLRr4XK>gGTE>ego)%z=Z8y;-QNMJr<S6G6_9vaLRw|Bu%a6&QogZS#-#>CE!v*O-a^6P0IQ=0|JQy?73cpvYwA6$(I=l}g9aWPtP5EI@QtcB55!w<BsW^l$j|>I<}S+<^&N_^Iy95G~WNe;dNap~oiQO{pfQpwA4Hp%$5=|J#m1d#gv$*p4ENly>zU(vQd}{4VNLmEY*SXbyWBFEiRxXhe3~;Yy=;<k#n$rcG#(gPw$>ma2`s!cp#_h*r1ACEa{m${X(dMpD>du&GEYXr-d6>G_=(iHvaclf^Ux0jS;v<<q*y;&u42MS0H``NGtDm9pAP!Nmz+gbaD?j92F#33x6lsdlEbH@J};<R1FKP2!6-A&}w7$lS;|uY+zO?0P9JH^?E=lxnSgVTlhUT4P}A0B+(s$b0K(x#jiXgdTv-z=tm0O_7vQ_WE!m1LcL`=}x?oL`zNWAFlBaerXXQl$~;iYKu}Rz}hHE1!MObOs}LlNw)J-SqnmxK07B~wlyWwIP0D1c;dMrT(757?{mts_^#<bVTWCx6#5xnyd90QZ*D-Vax=cp)S7X*bA;Q@Sr}5$EW($Ip>=!+q$R~>gng2&AO);sVzRfr5lEJ5O5aMKVs}bEI-^Q-X>l)y?7g{_lGC;}@^Q8igOg%yC&iuTBy#)Y3<o_2?6kUJbI??{+%~FhARkE)q4(%Y$R0IrSCFI5e(gs%l%zP%CaJn7N_o~@1q{p%${Ac6`9jev#}HxdgFS6OJiFr-3aDpJei|MO`fz-H2)9k)S3n14G>!urS5jdV@XysH2jx#rDTqa0Ya{=hr3UAK7#9TA+G)LRAPHE6ihN(d$GSi~7egcdrdmJf)anw%79cSKZ~JuPrv@V>C5sbR))#j6B+oEZ1I)F6=S7MBV~bhVFKrA`NUbsfb;r0F6VV@g35E8rTp9BuecY6P=p2gE1%=xzut(G&6JndOp%y_t)oduavFDJLScp>t7~w?#j^SaFk);B)ShjM{aLTOhP!7-zvIYUwt_;73GI2n|Z}sq2?SjsPnp1XE$CUS3jcI$n?RAIss??;gz(ikKaaJbh6-)yfO9@d(OfM77^;8^+#a2mmn@!p$>9~2C?tUO`tvU*#K-B0dpqEzkMBq0vlIV$_fdc6gas4J?a2V|!<2k)kdpHe05&i+yyHa}Gdz`TSmBU`jlW+k=rkgjpvMbd`1xO1HgJ!Jx5_)z8wO~(@@sUaYX;EB{HyiC3uj5B|KzRPzeqpzOf;~UFr;%YZ!H=73DnPtPJG6lK(GHpn1cVk3Z(v0p=AAB+$~tU$DOTy21e}i8kUUvpt);mJEqC?HNoxJvS(gSmG21{tOMOQuwmx6W1LXezx}WqMKM-rEIsiZs0KnZi^pwB82t|Nt5osgI2%rw{7^p<vD2@(Mi`#knoQPe2o7h}sk}0K>Qf^Z*u1ypG03twDl>xB<xdG~{y33pJU-SJ!ju8gP;+za7X4pSp|9y3SZwew3^bZGfz$#hEt)woi=dY$K_lp<j@t-n$z0MB({lQd-3L+xwY@(+9aze+jHP^xCx%w_m6+rqxWkqm-<rHGoe>9jxhDEmMrTrl*Tz6;JT~_ZfWqu$eFo&%3;Y5kQR35{w?fSX5YxkCW->=UKSWt0dmWfeyzw+F|=c~^fTvc9o6h;}T_tYWt5Fz=3`IqV1{G9vRzH|34=R*j>{i;pp0}(;Ni5ATWU0Uq#bsw@bEB|}HeO7NZ(aG5Iz3Tqo3p4xG^ReoPG}6H6rL)Phj01O347xww?e2HqoO{)MR_2aWs>9?CD^2V~h|u}C1zx`4yK@fRzvrvYQp`hj$$TK9GA8-b?Edtnwtd-hv%zoL@0-<CU!%G^4^=m3I9TVw6H_bNZks-JPj#E{^*dcb7N8P)bPXMdmB<^P_rHG6^ZEHxUd#7)wEUpM#57UDqTG))D?5MB2fN*EzeM%F)u$s7vy3OAV^Iu)&s_l>AZ2y>uhMj4L-!o?*B@Nr$`j#<L_FYh;6Jdu=bA$Ax3H{R?XMUDQ(QWgPk#kM*UA1CXX%IaLUUvcf5quI#EA)icIn<!A<|T1V(q?)*h7|yn2#pi^I(<?({!>=^!&o-)b~^S$S1;rLBKMb=+Jq6&TwG|=_K+9UxniGxoA2M5IPm**H*Xm&PZDh691d;>!3>Ht*kiMCPEXraDy+MD@$d=x>&E~80OU+)V%W2h+L9uuMX1kl@~~5Z9?{HdzCElEv)@Cf7xY2xICn5=6^EmeG;e}yJS2Nl?JP*qd0fzT=gOB?uG7kh($(+$Yd&2IJFQA2k#{^_n@b*0Fhrz&=%2<hB!1Kod#2R5b-oWhHzW|U3Vs`awt@qu<o+ctB%EzYH`WUzP|bH+{yjy?{RY0R*@oZu*?&oYq=zRu3ewA`e(jIa~xpoT>T+Th9SRB-FI7aK^d9&@b4qMutjlx>KyxXuC){)Xuzus`?wc~wMBUh`T4PHb^P|R>;4A<+L)lyI8+x+oS=vsNMTi&p3dF5Cc9G)mkeaGXu&+OBgCWz5*Q{7xI$MXlUD-+jO18Xt56|fV`C#^BO`G%$rT!rBCHU@h*ScBJV4Ju{ZRq=<9UBbP9K>1{&RJZ`8n-M0(0A8LBthzPWbHa{khfNl><ye^!%}0hW^f0vL^FlI1w0<2;=*oe_5Y5Zoc}?6$XPfwYcS7?B=?SotyhQ-AZ%uT!9wH?f=i+RN2?9R+~-Sh}~9*>qAXmOBo`z)xgqq6Y{nd@*ZL$9tWCEdPqJ#J~lo+tPktM{jYX~DL_h?d<wk1-wvDiwo`xK*1|}0fr0u!XdsAAAnfz8L=)IT$Yg?6R=f(Y_;#UC1-oSKb-TX5$sjA3A5C-q@@k(~UhRq%8wz1eJow!Y2!$H9=JtGjFr(>sVCOT1-r~R#k$tL4vv8rRTZ?|oFwOsiYDFrXEH)e`K4>B;8_o61s9sqjRCeuj-SBu7w(-OV-uB*29TY?yv9Z)-k(l{(957D1zUF1q$O0=^Tt|`kWH|32gqG^aqHeqLu8EmenC-qXjY;mu{+>dR3=h(2BhoNWUxn3!CyUtVI)&S%QOD@x!yJMp)6ryJyZt%l<9t(}0~aj7z&dBiQ%P=%P{fH#>|~XUkm$9azVqw)M9&7}&0@p@h)l-_7|emC!`F4mG7leqr<qIK<U@#DPx-=0a-p4EWa4c^_3*)D+(J~I%<@Vx@c>bMAh3y529Xa$rTn>MHh!tH3nsIIh@4JEw_1IhD^U#%QRr%R?R6)}kvb^6VlNPm<^7kf+59pgyK9E)p2BpFITLQf-1f&nGau%<u2On8SM~kFW#I3*>`qnn^lk=mjv?g=xtgRQm725*%A_HcGFeDW4J4FmbX^0KtWie8C}V((c3q{5t6}6Jp=45g8LlhUP#Bb}T_p=7bzLZnfa{{7Igr%oT978u6a&VEl28~XdokfjQzi<cFicF7wi+5Z)oXweLj#Gb1%=_#Y`893s8u1WCkqsvoG1W{_PR7m7m{Y$NOeq79Sx|C3Ccn<QBD$(1xqwJQBWe+Iz^e{Xef>*Y6qkmP@pD3F^B+=U}YND1qld9>PlU-2B-^lA)2HbP!m)tWm!;A6jBWniSulL5+H-pEJz(Ci<k{A$^ar56Y1m#Xc_GyW4Mq+6+j#bGzO1|tW?T`3DPKCRRtAD;6MZs3Mdf-u1s<fpvf{#m0>I|p+p-bj*A3}9v6s#$5WAMBy>&>NFApDAS6sU1t6)=WD+VeOp6Jqw6SidDRcq=1OU^L04y2|N5c}CRFzUKALPUflE}}d6v>j}7)ct16o45K7yxJp1VIo0_UO(77qwGEYVl>@!H*zT2%n^_15|UU16lqT#WhpoH6hdY97LO1m*TVWjr3*Sd<q^N-j*L{(O!WPLM$`;y(kcGZ-+?Ox6XG8a8EIm@_=eXrMemE{`^8wv&+VeT+i3dQb<MXi&}TCi!v<=OpEFzJ9U<kjdYaSS&)W>lV)VVjKcg{n>3eX$Wg@2U{JiFo@OCmVz^5HT?d*U2HK{|3jE1_y|3{I-hIJWA}j{y)Zr6X%P6my-y)Rq?K5Z__N(<wb6k#3`!}ITQKG0k(+oDQT7L{=jy5t|XgAE?Qn6`X&70V5)wsa7<(_Iq61m*=vOV^zjQXzPZ12xuS3n)9i<mEqVONzvS2wv>EfXS<AW=s)ei0jPS83J$_aM(Ik0K3tU=iuK%Z5$oPd_<TyJ+Jo-^HV&6X&Ek3)p4-*Z5o_0+PUK)V?(t<DR5V*I^=hNjo&m4zezJzM+l+4@6EY*zuyrIsKO@#FvbYpZM(X9^8en<=8?%vhS^@3g5DH6VZ$O$k7In*CKw2U7V8m{5Alh#tuk}Weth)l3Tt`HRwZw|6g??6oEc#;H3#_)Mai~eA?|4IEPK?#UOP+#-SG2s_bK>bw@%mt#1||^rMgsB{4kvUDbRzP~hR8Z2O87ltwbeX}9rpl(qK%{1jL_c>~)aN-3y~Nl~nk4Ql;_4oIu+NGbF~=A5V&i02OhfUHxi-28Z3e4|gEG^Dr9Cr((bH!%H7dQ1uP{xgpWf4i};#hynK<`m-}NUp1{#mr@ll%y~w?&Tx}1M7UW8wCuh_VOjQNcJnoR4!fs6TX=?8{d}#**EDNUh;Po9JV<_-wKO&r(qzK-AjJTtwbQu--h@{Ia?>rx<}7WP-)YF0Sw#v^j=T+lD9by)(2sOWFb6bg0~wuW3(*d>h>94AiO$w2fvL*S6L|p54<+^&>VS9FzXvR-1K$Mm};kwH&Z5?A@}}2W?xp8G3l#d!^$RsC?ep&xKR9CO-yBMVRrHGQwb<x0Dg&OMD|UY(9S)Ep=tDQK%a%8#v9v1W$H%toXDtIT6h##TFYNE%nxL(<N%7llLFN$KBuvZY$n7Ql|#)+h${s*aPw_NgQoX=y?D8Q?-__~kvKK@AqBVUe>hLTP;_XVp(I)uBP(gGlb-z5yrkBXT&L-!0Saoq*}6tOvFb7DdX-y>SA^T!Sb7sJ?L-O8Vn03sL`l`tO{io{)=T}vfNjc(C?F37lE)GJ9QFGKP8D`_mYvmZ?@+7h8`<8Gk`fSlu40Zdg6xzRT_zlf!kHsVYi`S2bvlpGjl<=_a7zkkLwy>TQ!<DZ{*9e+LDo<|<*#?cVE?cAjhHQ-nGA2LO_%B}UwEQISB;0gm4pn&FcQt^o9r0sj;yH}V1p2lCTkhS9dty>TeoJkFLJN|qdTr0i7W}!<TkMg5fe<_X|1?F2lG2~g3;1-7&5`QyB5$`n>T}pijdJIZ#ubUTbcpe{<SEhsSbM;*OAeIm@?+_qmIG5bZO~+Ab=QCA!mJ#A#1sY)|?JD1=u5H;&L)1nH%uQGd-Cke^7oxpz=FwYXUQj8Nu{2U{2n!qUyky3btWzX)a*ajW88akLr#ILbO>nOG#`LKP%6=bbNlY%A6e$Fl-|EMj@mYB0o{dpf<L=jL%=CPOH@BlV^UbmsX$^m0_>}MqU-v_e2e4_yR*>X`U2AzPJk#^&k#GJq9q@N?-R}Z_wn$KWmKoTWS*qJ^=S#8F5=MUx(iLRhA9^?}hMLj+aN>XYYQsfdFC*-tK!ZJ5XV)))kk?@hn1uuCgXNfSS#KZ+8!_<dRh0_hWi#CaeV01xTF7N+r{I6f5g#mZU7#vJcod+c^14s*xqtOf;{IZQ{&<!g3vlutRssaANEM&~W`~-SQ4RTf_X@WY8Dyl9N_%0^21jtYnX+yrK(7hyYZaBhbQ&bPIhx?+fATjEa?P6^u-H1(!~%?b_5NRIdUj?z&!rwXv0PA5>F17h=e{97FA5feQD%)p*3$mlf+0O`A!@1np`)r{@+J4n3`%dqS#h2oXJTKczV*njngZLy=V97G(z-F$7BBOJq~0qC#<iX>-mxB*3r`@u^T#fvjWPM&HD|BrXVe<kH)2!J}rTFpbpXi+3PB399&~Q4>XjJu}YU#2&?PXNqr|B*pQjEvPP==7-f>f(T}8Q601vV@{G8{==eZbef^%8zikBM51Fp)oXqWWoJ7fJ5v!tl}Okpm9R-mDUE~C6nyo6=)@FoS0vQs<J)zdOeZwZl&fhe*I<&7bfBp8LF=)X(V**kbPlN}qwhFq5HnypszKHjzoh(fG6*|>NNtOxL&sM4LWE|E)@X_%<4EU{R8&-q8McsInuZsm+}=c(nMyazkBtigJwU{UvVv~c5ze1}unZBZM9O?t&^?B?<;kjy#Gwj1m27`s+*Z99IAh3MT%Y$FPON28OilWaS!FKMU!<~qy_^m>)&Y+8NDho8@;l|_dbaz}Ag3xuqFaW)U7~Ea*X*<^Rb34nuMEUFU)RZ$Yx5RU^3Qq0MvH#q!dQ3@soC<K=02|3tpcF1?2wtutTNWvn&N*soFBB^)zA^Q=>3=J7+r$7+_&5O;r?&!-~{&84rKxi=NEZg07MlxOYKhv*sSvHu|{*e6Z@r6Yh-b4;k6)(3<pyT6<M+3oWLA^3<E!1L1nR%L3eEY*5o3%Ml)P2n{>jqkRYJB_JjbK4gxrfv$g<QIXN-uXghYlz*Bj7x~9x@;2+|k-;p1*1W<>MIN+wSFvt!pl{i!B1W<tumRnfNF4JLZs7KDAw&5%boAW<ECDmyz$h-#!JMts)R;=;}aphIT;U|?x3w$#f*E>0e`-u^5n8B-(D!s@6V_ijcPjye@Uu@f8qOlH#5eGK<0&{%Xf4^b;bKsWYz??OR(;r4Yb5@utpG3-PH-5fFxhvOTZ(FGK_hS$f@Lq5R_GoQ+$csflNftc=SUg9{{y7z@Ov_m4QYViB0%Bv5J-kT3LHoe<e(LYo17k5xU)w5h(H30=O&b&O1a%%21o-?Hy$DLi*`17zV$uXk?{XR+p~D*WTs!pAz^d7i(0IW+0o5}?b<o=6(Gq2W(j8sXn>_Gz^W!@)-`yL<ioEf<QMw?gkQ=|FQ(kQV2Trb9O+KyhS`w=9%DPq`V`{mqNvEvugWW05CZWl~iNEnnIT7=Mt@ArlJh!xRJ~MD&XBccwJX0jXSMJS>_8R$UWNr;;o{`Y8kW=ed-W&qU<#M6+&|%78=`5}yJtF5sr`R_?hvS4_^PEH2-n($I?cCF+I9D~D4+azlOU}n|(D=XdW5zPEC}*)j5#Q;<1>8B~k!L}3h0r*;<=V@s@49EnlXVE_to7?)K5Ee`iH!sMncr3JBe7u=>W2~)LvgSJAUEmOAxE0Sn>b;a!cp}Z^ysi~T9<`q=LJq7Szp=}5ZJRoNHGtlCd82Xhy$9ha^s>lJ-68=d!6Bm<rx6}xGjoST6&bTLI!@Vk0iB~Fx?8Lefgch7rh1M=W0>pV<48?u22jo6e0C&$JJvy1Wc6ja6U?Ngg4Muy*+ceIKmmxpWz><@sO-?;o@T(rTM;;hI--1rhddTQWzl~(lvm-gZM$zK7qi3<#?`;5n$lA;RHRN!~y=zvV0x*bMyLXP`Q@=l-aXf9Y2((&u5LEmRjIMLGlX+#CUCSIS}iThFfqJ0HFh+Oe0N!c3=||CgFhkWp7Z;$B=tiyCc4eV37%&r~n>s*<juhoR}{|IK8Fte#Nz7!CoQxA;J~^U_j>B`9R3ULSP%0Ajqr(&xj17L0jWMl=n6_X*c^Ep}isyDBK^cAd)nv)Qk*pZox?J@%%TCT$%F`)Xa-h?sVc+!OOqjB`5o#hV5b&PUz1T3q@pRh-6V3;8YtCa5X=<lS@uky)*2Ft^;_0>96_D?lnjD*kbzQi78S~a%utBodvV>jt)*&{l}ETn78_Gqe10d=h$)}J=B~pG8TH2SR{NC7IsM^Kd`W>k%{GJ08NQ*@ok0FFQnx+_2lZg@&Uw?Y3MWfgfV&;?C?ML0HmDFCmev+nNW3N#Qt+Ec5*%TY{4k<pjksuD*vsIsNHEB7;UW@B%tRexgVe9j-HQ*0HwR&XK0B@Ii_NGO*2G8)&XW;$IyS;wDtR5XeW{q;Caz+7F~B#S%2lKXEoR)Tpr~)idE{3)%sVHAK=<R_mpnSAx!dOLX8wMbk*7w;GdYgZ~}_#`E^RWUFg#R8oLg(ffi~3{m?xQK{Oyw?C_w4QK6OiQ2Mbnc_bULoZh)qLbJ+LjGo-o>s%4s9YfeR3}d!8Y5C#x+`{dhatmUu0+%V#;2#sl?}@S7qk&432{Yrbcp-svH=;}T9v8y5)ne(?e$#5A0-s!W60pM>P9mm3dp|0&OiUH>P51FiM!hghli-6s5iRH8J}g|_=cf&dSCkyq=e^!&-I4)ru}9m2jR8(G-K+~@1DSt!X_jgfTph1YL^XNlgW3OBjSJ3EwTfgiwqntiXx7R4uM(8Ca%nci?jOLE#Mjv))RNgwCG6v{D?5u*P{yX8B$(!?>JSIpDmJ&(@|Zzzj(8jt0xlqR)hIdLP{=;j52bI2K*^dkhu1r|B&(&wNo}gS=}yO-PUqQ_>^`FXAF7UJd8>+}a%;sE*WbEX7KYLOTa$<4S!h5eMMIlhLxi$W6M`&YuuvRtmv4G9fF@7zi7A$vHHW%2QzGOAq=JAnUdRxck%jvSnEG=_`|SRbtt#`3!cb1Nq8Hv5?5L)<9tgm8Nb`D87<H@cIObim8s!kqyD?b-P^pc<GCDi%s2rS5OA;V|St3!e4D~-{crsC{CV!Kh6vhC1gAUqsYvsgn)$c7s^fO<((jxyS56g4IA7AdTKf2M|EMLP1nEqa*<H_LMZ2N<OBH~B!C7zf|IFt{NQ-ON#KNRwBOoFp<jTj181x0$1)4h_E=uc<UzB<4CV@^FpwEXjiriG{~Fet(pU@1ndkjUvdOgU67>xCj^>Y0L3IVdIckiA2*Nqvy@(0ie@1S!=;G%+@0z9Fg?+YtDpQ?R?$6>>V0*T93IJ(&~((*C@;87$<2YSWlpIeE-sje}LN_hf!<$?QnH<Z9@-ELx%i)INBe`hHsIPGVv9dneOuis6vk=cP*QYXXaXL8;rmWrRupUfHC)amKav11CU#k-=Cyy}ik!S$Sr&fedSpEw}WaWrnRuHIVx&M9(r^d8vE=&@?~Wj4yUBM%&HFiL0pQp@DN5Rz{*Tj90*)-Jq|w$cR6lG2^}@_{`xV#dE%_)t61tuuLGfGc#Y^`qKdLh0{gvFNm4Q6_a;z<S}b{?;k@4@Gz_2V^6DQ+)oUYoJA$uLsFbgTn->Pu7(=2GSx&l|BA{fHWnaSV4~7?Qx%D$<NTpKHdQN~>h%vu)#L&J?v6wv(Nyh}U)4uSf_0kk1AK#nGJ_Hk1?CS}WSS;)2@{&)0bkQrRb3wgsF)3_xFPiz1yDyj2jf~0FJfzz7-)PVA!u<^#y;6Z%GLu5<h&rYt~oiwLw;<Ci9LQa(m24_3#ckq1@+@s01dh*GAagI;K;LI98Ll0s>F_8qqG57mb~N5C)&Sfv-I*h)wH+nN2i=1LhSn)6S=V4J;pSJymMqP;Oeu#n}y{1z<Sq_FYah?0|)kyI;UO)T!_yz$@bcCyUsfQAuJWLr@2R%?aD|2@tL{yiPkN)FwRZxh>>cPe}TwpDbKYL|LO#95nIn$<UEjH`-7BktI;2_H1u8U)bQgA#oE1vIPix|n+E%{+wc~Ki`U_siTEy0I0Gh!y=dr~#MKGj<3Witvh!XYYi1#o0U-farO?fwhmCHO40A>PcjuO_r_W^Ld9yJP^!crSQCk5~RjRYK>(XmdB&@DJ0_Z@2qUvNr7gyq9DyPR#dOFq?IJ|!bfl<v`5{<O<h%rl!B9~l;;fS0cqFJ5d+|Pjmlmh>0p>CdcJsdDv54A7GNr&yjqha_XQ>8Zafkv39^OjKq@|`vO?)NYL0Az)x6nq$SNkVx3{*u1cPV;zUAb$%Kwj_1a87=(-pLrDY;^`^KayJvkOx<@Ka%Dn7vg3>|bEbZ!sw=aiW|d<#?-Ae@lI$xjgOvim%LWeE*_rPW8mQ?(>`NXRS!zUth5A;NP-|2X|7q+KKzmJ0B$JhMapF(-aWk98^l}n*POw{c?^~P9aAuPeiEifmiT0oR=zo3(l4cX5I%tk-`aE4<n;Wp2u)ItY3?*U9DTE^L86DHeu&EY^AE)ITmk8I{U`BlH5*aze8wc;o(ARCh=S?JR=GqnW@D3-MH(P0<ffl0<#QCS*5h@7h^3IrySV@#7dh<C&b%Mi}c0D@Iae5Qn(SB!T4$0xIOcj5e3MU=+HVDdv<;vYH_rj*%<$DTys<}o-DdHU}>bG6ojyQ6Gw^fpgA%5^U?$k%6@_X~*fqKyBfEeXJhlarDo6{H?5m2?kZ3KRDd0c;_-8(w#3FAg=e=R~p)4Y^n!L9nER3_6*gSoa3`h+Q3$xHbH&U8*8zp&h`=p95~cYp|9?ic&dt5q=c_aAZ;>V4fdO_VFIq$M`?`nTb(3Xa+1dli@7mdfy|mUw9ItJm-#js<IQ7{)LJ&|b|)3?rV!UpmX|G3}<*EgM^h2}uix@u8^xfFWvRxO=>bMq$@9G$-B^X#9B*2O%`mJ9zc$fn5<7)X2~#)?NU}O_EgERwsE>T~5q1R?au!Apf8jG*!*`Fy50H{!Cjp=O8P)Xo^9_ZHES;N;m9k|0_L^Rl0K^o3kBg95#hjTCNqA&2vd#NdswBuY_WH%ZCLQnL{129dHEWZKPwlGWm}B4EUG1Up2KA&$D47&L2cCJpAvEzl?wm0%yy{B8AI}&2$M1EU+ceeJp)W$Ili=qJ@~Li{X>|gP3mIzRhNvcJx)~(jV;wPRr7*(%42UUhg_Sa>t<>8V#`}hG_?{vq?|AedB?D4iiYZnIE9B58g8Dd|0w-5UV?dNQTU{X&Xk^hG&AVr`f>gJ`xwvO2c)j@eaoLi3xRU7eUNd%MzsklNC2-a?GX-$NF!&m09n@z1cuy^F56x3=Xvt2MT0~a3Dj5QDiJ9gH)>lO3h^XbLI4~Id|WhTk~|L+I5yV=)#(5&s4qP44>F)!kR=m1fXT?tPs5LN#Lr^kA(<M@M=;6dz&jG%;8<}7FT#x6xF-da^bG7jcH1Nacuy|vdC_|3Oc7K^+f?C`Rhsnz8`V8qB5OH=&S!Q<JEeHW+jVPoVV7hv_NSFCaCvS{Fm7(UjAeg!NZT^dgyIl%MLWrN(CmKtFKTb7`}E$Y-P&Ml%_8JlWqdaLY<*tSSi6BoC5M~pV)@<fYrDr5eUj{XMrAt?UR>%@*do^MIi7aPURl6qw%b(rNJhf4^&9SkBYvCyQ$UW=?(eoTv7Tg0Bf2*dMPC3pjV|&<mpAARz_|02<3T|1-Vw-wWDKDQldn~g7<@kh;R9H8?N>$R<7*DRr->Y#TwnVY9hK~%IFm}>xWv68UnmuhzR3)^?V^AkbYM#qq&1Xx}^ap0vsH~J-^p#QaACV5Xw9Tl<`>YsMcHr%hm%+HmVu<1KNuQQfUY9;olBG0SXlUy|0u_{j?}st#N?`h)8R)C52VLrc_<@ni6!fi#VSPal9Ex-?qwGQN^kbYHJi(4f!dxUbv(OCLI?`5EwFf0kr`v<0^HFM`eAv*vz3)5dnIEKMYYdaRDoU=0z)6MS-@U#oHRbp$(O@bk$nFd`_k(r^P5tQdnpYgy3=q&;=@YlZ<zMI)NF6<}RitTa9s!#)8`HNtl<?nbmQ6(<S<yUgZe;bgcW$EBX=Z#3RzhXt&|1w<|bo)y(sLHFElj>WR|Qm;8w#t>Og4LPx-P<u7mgt*Hmr$j>KIfpL|a6lX{xP61DsmgMVA)M5mb3G^eEay@M3+z_UjH%LrXM`rR`zp)~4uq{YNZ?PR71eW$CU;^N^|Nq(>>bd~SE$hT|&eXPkv4Eu8!9u3wPn54QS=!a3>@>@o^0EW7^G$JqmV+Hc?!Im5*~OYvj!C;@PVQ@)5e8qht(5y46r|KpmIqzy*>~uRhFS-JqOoz<>_z1)TeD3IEPep$NSp{8uqVp_zyjj{uB8wpK@1Ku$t06Z$?t807Di8#0DAy>03R*F`G`n`{32MHAZdS2x;#<nZIEgA-1V?nQY6gs6?u??G{WJf_ea9OD52A`m_cDo%2oeKF{F0Nb;ybz)-JT{ck7@K#(jCjMrD*y@)-D`OURuVti8LpT0EiMDXAD|Ppj!?a{z!8Kv2NIK?ocI>_p%o0AZ+bAW7jcU?zlvfP(_z;6NA?5Mls>1qvDjtt+%YRqCT%>5r6B@+HU2>Lb>>9eIn4e8}b-$@K`QpQ<~qjNA4jF-=^`d-|m4Xi<E3GflH_9xSe-C+f<~d1tDBS`TC9L;9ID%#|q4lE%Xe^TUY7%BnE8`Gf9YoLDhs5e%A+q13U;8fBpTQc}ceD{_0<?n0HP$DNVRz55}}`vxbZXP)^xoKDv%t@ut|dp34CGE$7Wk-ilcr=(3@NaM%{YjlIFioFS;(8C7#a+7bpwM#+QU$wpP{QFMco}@S$TPLsIKgcgL3M`D(#bP^^FMqro9bdnw^thCkbAn#6eZ|TnQBRz^`&x{6O!Z22lo&+BKoumz$A+*C_UjGuhN_xGBna|y$qygneoR~=>dyTp5oL`Sr|S+y>hdEwSzGy&;7w9|-ikIP#1TTO`a<^{?}THttSl~m{z(o`JGmzRL!K#bcSCyF$!M)qZjy5IrDr>c-&%{$y672F_}+wJ)@L0znj43;sN*`mOC5vq2w=d;e58hP7PZX*)6f!1@DkF2kr|m05tB3-*3dlxScydq5^`_cD7xaI?xn>KA-Sbs5T+ZcvbnsKb$d;qtJ}%=iG7}Ob0^5z*4vQ%0JV(QZv~KYk)#F-8Zx7ksV1Yh0ALiSe=Ga*e08_8HrpYq(e4r;MQ*~&Zdod4aE1#s{Lf6TW*r+pGOy$V=v1X(-!J!9Agw+1JdD6Ix<nWSwuZ-Pa%ft3*c|-HkS&QZS;fHsc^`&H7}5r?jUF2|iG7#Sxq^}|m>MTkTwS>yBjNqC?L|Mg=Q+j#9Na#!>m9bWdM7})NB97UAfcy#q+$E@UMSPpBg4=j6L!^YVhH>`3=3ZW0Dwf|oV2-Y(Cq#}%R}(~KdZ4^7U$m<w1w?LI}(OUdlPUHrTGLnKGg5ZLO<-R0}6$x$`ghnVZxd~h?IBM#P29*Rr7&do>jR}V1aOl<JI6v<Sf^lme9rB-Z*rW3b6kBcH!0_!~|LRVPnWbhvDGehVik+1jn)a#<!B;YjDUuHi!U*bikcgF%`zgu?b5Oeh%3BeH&gx`SmGcd}ktx4}^$#mbMO2*>|*2wSVFL{3k!@KkirbKixy}f9Fs%fn)C;DYZTED=`uj^nsO(w+)`^cEr8Pqg%fPYFDgyb&ZO6Iei}L>;^rbRp=qsiJq3J)l9}gPI{teq6{Rf?G}sZew&e&-*OC%efwUgzUBOOzOj}<>Mzbf{NJQ-5YN!wAavu&2Bo06r7f#0$-dVp)+@?vz5GaAZ-;QdUd!JV%efEu&h{y6vG!$BTqYYS^boW~Xag+rub<@Nq!}6x@A_ERcuz9$j;ZFcwboVD)4B-O&w7ii%Gz+bf5qTuyXM<%rh9DJ<DfOcXzS2WPqQV{oO350beDLk)WxMY@)J7N(}JC&n$dvKs%aHx5IoNFnjP_~U``hjX<ockiwx#OohEe67ZhX>a>NJ`$b1u?DdWZtK!GJlnY9irPM#cU_D0o$YcU1E&A`vmXYN&T{)-lW5a$V47jKtzF8Vg!e5FCyu_X|uZa*i7AE!{Q@6af2UvO-h3yKrhIL1!faOx}hELm#NlLzyJOt}OZSlT@v!kNDw0Sh76kS|EuSDs($%;e@Sv8;ws0CDQIr!k>udHk8NPBFY9{2QbW>78v!DY9(E3*}6_X(C&jA0P$b03h4ghhxIlE2lb7*wZ`kr(OJvyoV`6I7FiOAA%R>5vrokh}U3m>^rq%)vQpFNLt|)@rq{pR&ZYO1W74}Nbg9rr-!qU?EC34r)5!|!@-?Dwy-1av*HQj>wh0pv5$|*ydeb(?v)Qde@w-D0+Diq=JaI~N-=)~S5S><#G`E?8JJz+gn1ia?BFSI`rk-IHm|=>Oa@&BR^-_ojK3(Rqn2c8?hwZsZcggFk0oN!rl;(SLJP^6l`p22M)^xdCXAAp)ZmwBRpU5DGRa#k?<cv@SqxSJA`e-`og59P=eRr*Ec)4B!WHiE;8ujT^IKc<{DZ<rkogGQQhXUGUl4Ac0DtQmC`{MNRoWH66!M3Z-T#O~1d&$reZqk^!8E)B1<4}rNalOW@s@cNi2d{hZCUCOdCxW&Mt?Lu5qc~=KKBTW67p+jw89B^+QIehtn5c~ozUL3X&Y8K{{10J6xi4_H^25-PhTKBQ&rOQ6vE&})OtZ<K=MqLN{S+$OoQ1t^PY@#H>ETmV0%F=H96q_YSEvx+>?5D)^IZSHTNjxHR&MhR%5Foq>;um(wV=~UE*shg{UD=O$pPK8^`;@3C?uab{W))ns<6xe|A0{fy-S}6mmueMgK%<wJ7sYT@1ys%IB$NKgn0d&~taoCqjIt#o3LmHrgs<BjqOgpJs!hmcU4>7dd<z4=eAAD1fnTRy^**c`>pAWH9s8qQHF&#Vv!=Q%wr9?1uq4^$Oa(i_a~?q2xtu+x6Y)`#6OV!M%(yEhe)tx4~9_c_`#)nyfRAycG81#todQr^8P^M>DdUeJw+_;}W3}ttfYFzbls^)JHE(L!p1MNr6-_*1X~##IZE(Rz8r7QL>@?s`RBYD8h7}dq4JVzUo~JH)QT$+ryGROR}-n5GS+%!FI_bc+8l~(*TZJAjrd?M5MAbkqnb=rrzLf7$(YA{2TUGC@Ahzc73E+wJvYf&0$)8i|$s<7o`x|`--p0N)Iy3^SNlibdPqbYwFxRJkq4V3zpPw!`k8NP<^md2D@!NNC`J#qJ@tn7&Q@SWY*({U#n_;Jn}d(@*p<K980{Oo-^WWXEV*KS#^LT;O9@cOgb+J+y#|K9j>XnVbQ27Ln>S5y*pfJm5UtqsUt1he9G=TGM=<d^|osU1NVeSU|at%EpZK2a;{)qEQjMkpPD(;fjE6_O!UR!71{?$Q*D-Dz$nV{vkc^*@h`29gcxFF9u4oy$P!ioI4m$UpKq39n*4zi3B}e0h)|ZFS&JRxtfT))8Emg2Bo+<&*O_+QBKdkHgBmuV;c?w<TTxL(lD~T>^&s7G9KNwjV}Md=<w{<?h@++WC~iD^w*!q?1vAkal6|b<1TD?&JvZ4bySh0rsX>X32uL}7q{ibO;px=SAH|SUt86Ne39rvjXcbs`QIA+-is!#>n6=mIp>WKZM50Ws-p3{J(Nu{1yY1dc$XLf=W2<;obx9L<Tu%66_MYWk*;zoD7(jQbHoe>QKC$p!jHay1Vh=*95T^fj@*TD?AJk_uxr?nNNzDL|D38S7Td};IifIwv<%s;}=)eT`5Xdn4gIVG0m|KZOJ32D`C9KS@8buBxSN{Wao)%?c!LM@{rl~o{tU0wr)Z2X#u@Chf)(GE?+)D@!Trm3suXNLWRxV}t!YnBf=*TWa+Pz|{IV`_V4O5j^MYgu71h-oZ(nI{D_$ej-(cmdT!^qQ`S#{RVxx9yTqZvkI&`8xMAIZZb(&gpDBf^l?{Lc!yYr&}YUxK>lgaPQf0b0E0_Xr|@R{d23gd`OF%e|k;M-G}bL+qM~rvW_-r+J44n)=EhE>`3XbYR;lU-}Pql!lkavJx<r&XL=#MnVLIT!w-!YZJem$*!dbXfBJ7w?Pd7L7?MDkcIGZrp6<{5S_p)!~$!6t*Sn&ASWM}jruq;{MAf+g=YPqf?St&c;;(|!yw%2Z6@gXSdG!hEav;OL~h4CBd0K!-IL8x8Su-&$&|j~|19f`KAA7$(Xu`HX6+E17rUKoiW_f672^^Ldj}qqLvVLI1KcQ#nsO2LJC#doQYMhu|Gs8*!GuY(-}g3pVlm4RkI}A${lf|Nvcbxz#*K%U>EPaSiU~QPs|?g>pN-ar*KuW6yEM}9(o4(ZI3lp`{LOwv_3Uz$l#!k{H-5gI)|x}Wf%33)M1#JN1&nfmx^q?pn(hxQEqg&jFMHzwc;A@<I*0j*@USIfsaqjoGbvy2FQVmj>Km%3j_;nymv{-g*R2Q$8%XWEs5nlf=iLsuTC--NrYEFODq+cwr%NiryBkQPwcyW>4nnO70>JiUR?fuIwSl@|WPe-lRU&KQCtTYJ0B8S3on<!vy@mmrng)6O5#8rT8oY%Wd23wzH}FO!32A<>JpAya!a}XDi)Ie2^|P!f1>=_Jc~PkCZcdfnb3+p;n}xZC_ozx^O=#%E;GLOB6c`+ZuWnpc8q5@CW$>owB3jWPJA8Yu2TcqF7LESa2T~)(fE~CvEzFo(f*b9&D#26-%UeB=z-=!?-JuPCH-=LV49;z~TZUGeJ8*R0Yp@`QV5E9e=bCjlW?^R3i1ENRJ^>wsfvE$!%8pYt4Y&&*SgNlK17}w^I1do|F_P-Q(OcNQ#0onv%g*xx-f@KgXu?dHEn}AF7Fd7UbV29=H#jGxO`IcvSRzJBgw>288$>W1Se?|8kjyN`IYfXq0*gcBJ|Pkh$nVie639^>jHf$L3?s((4OPWAtg5p~V-9=*Bc<QWD7Vzj@2@jcbBS1mME{L&kl`|P8@uNw2#6bJE?X%eyNsp#1s_uuzQyZBd1;=OC4b~_d3cqX92b$j#2G&}J*3>sfwz9a-57;@6jY_B{@vHKnbP0HaPOOYz^r|Lq;Or~@oe*Lf+c-OS$T#yU}f5efz*u(EV*N-)=Rgjc@0(p+N%|n<zVxDQ_3G*7p{z(|J^yBtWCCss9l4CV&B;RL~&I;noWA$Kbi+R6-E5xz4h}j8QSr?7~~!#{8Vhc5jhpC1g_PWA=xX)>y{DZC>CCI7q{CQZRh6eZ2{*lbF<?t7T%v@?IE!h5PT*fO*$TroiBeo-X#IDS}N3Wp1Tac_LoboWt^C;3~6;e<=x_NOzG9ma5*j&t-xdQ-Ax7BNK<qvm_d{OTE2nH)9iZ1FfOv!i+Hi2kG$((64Ycgs~Zsc<_mvhzb?G&F_o<H0qB+|RN%Cvi?jk?Jw!v&7?OY!NZsgN*k$*^?ha`$O_?ggP7QU<X4>{E=+(<kKgK1P_{W}=_+^vPwKN5gqWwY9$RV@oNkJ7q9=X9<FwxBjjGO=}d3X*aU`>+YgT|u7Zw^zzKfs0T07v7naL~#mlT0#6zYlZ-k|ekS*8tW4(*R|hJ5`DDTF0lMy^4^KF-OUeMs4GHs%D!K_cMr0MUeIEBc*X;_KBW#!>dY@G>?!n-g-!ew|qpb6#8>6`nRD8&iLVQOT^0Z^ynk+J0gRrQ?l!ooXI8Vg|;ythqEa$8T6Q}gXcdd8heH!5p29L!9hrN2#QxN!?=ncruNy&8mUE1QcOz|armPUIo;lQV?1qEHx8uIh+T;`#)YGlP|L&;GDiJ17N_HKFE$#Sn@VPI`%mhDBO(2!HZu`kPQ&o>(-5cCLuDw|s${id@UcO539^xo)`^oO`%UE7SEGVhWB2@HN^YAXJtK|=8QR>RDwQZS6>YK^*GjtL3`<^JXIw)mX&BF#DjO#bA|Yeq<fsvbguJ9gC3zT&5QE0}c-0xXLel+uro=<?89TOh7)B@PHDquO3u(3r8CIi*o6>7vE0J-@hHt$3wUkP*CtgEJKG9d!_ND175=2yR#7`XErPjvq>MsqoQVu8aey)*bRVe+5)J&AzP%5e-kvz5b+R0vpa%P>BO<jphql($Hd5tzAWV*wAa2Z0LFRPUXAzMl=PDU~-&p<0h_@bB=Qp2QKoUpXXL-Vz0<fXBrmdy*Rg2-4%v=|D@PRz@7f7bUxj>;t>##zY{BMcEPW-h~T%zjS3RQQrfdh)sK^~)V3BopOaoeK_YqoruN(F|ftxm}gcxwF}xl)PXQYW%8?quE4pk%&?CTl6U6%nhDqPWDKRlxD$_a=kvzY?BQ8{f&eVd4*_Rk~Fp)FW2yhXLwN7Vx6>-&PhnakHz;v?(T-~8A)_3lBSraU!okh*W8mB6(P1ys3<9(67QW5Ljv^x0t93c4Kl!B0tqId;DQ7SFn|CA1PEY&Ah|&W7AzpZ0TH+c0B|rwJa7Qv0SY2eAcBKCz(AZM%|tjAY=~d-QMV=W@k~_yM7Kl>)8{oA7aNLreX$i!#J{qH5AxKN`A0BHKJrOdLg#H>MV!$wUv)~VY^p(_kQ`sGNyr+>F>Y>zZxOM^o?bS0v1O{z3`aH!c}I0tV<F?j9n)28b(EQ?E*YHYSVH#*m87~YaP(DyokCcKA>nE41-Wcu-XoXj`<QshTg+<dlY(cuaM2<tEE0b-4heNqwU|gNP2mi+(0QO)Gth+Qa_qyL4~Mm=bN5sANe6?15DX{_%7r7^BzHCC0TVIvlEjdyFr}P1Cux$(Fb02|ZH2<Wf}Wi!y^i(cQl|BPfEDHx+Er^<KWUA+x@K8O3*sk7FJ6FLF0{2QbR8g^_B;xs)htZGBaie?%k;xt;3-h(Y-HaB^?@(HD}`Qo1|%YYwfsa7u36V5Noi#YuIGkj6pFxVsQGk8G$|OA6qV#CsFCzYyTrAvD~n|y<EmuFJpmb4ojsle4vJc&h8q-&Xi$2q6h)fHxJl1N^68pykwF)WtzC*VGJtjVa0Uw!HE`EIxmgysotbfK@K0AOqQ`J>EKnWa{|N~(MWkGbqMK1l(3WVJ<u1kl;slz#@kq}j67=0@l0HYH#RgFk2QiT6IhgN*=A%_{#W6+eR6jom3HmPi(xdlM%&;~KR6|F;&#9(N4J&ucvNy3L;*!5CKoWiOOox22-9HIqa#)V`JLq_b)==q^y$^$!d%s6U;}~2!$MYv>Ln>mz03qknF%{gq%0-SWYX219Ukf-MpoS+RiBOgJx3XGDk_sC2+E3y_5YrLEjMqK=t^)s|!gSCWuB6?C$xz3-R@$qOxJ`JMg4t7U`+IM}Nr=5L%{W33xsi8~f}B^r7)akYPj=cTTf@sKHGpZ^t^r33(GaYh%>F;_ky4lAl{Z5<o#qRRuE{oSd&YAmuciTuO}w(2$@fhUAbbV0a*WML4R0e)rTeeq*(90Ill%bzA5cEQu2)qZ*$_k?4<FdO`;k?yl8sE7Z)iEJ2nfJ0|Fup|mZNTRxgwR^PJf3G&p2vrh!6idIE<^mIatRDX8<ZRda(S$|9@9aXBhCnKd6=*T~tZtPxzNk`c$Vp$`Sb4{Zt0=OYnd@WftFQv6IhlAyB1Rc8A@^6^B0;(Rz7$TVT07uy;&#vht?LBRB|2OVE{%!-B&(&tD;C4pn3|flzLCm?n@9@T=9Pf2?a6N0ClP3Q0Lm@^w$=E)NgUJ=>C<vW`}ijlvvIa~<@6ad=)I>(KLtn6U(pcxopQ#R(a&*yzWLnLWa9RO~R`sDEsc!*j#$-2d7w_%i<5nUp0i#OlZKqpCg(?j9KqBs|h48!@q47Al~JFZ^Q3;~SHJBgYyq2kd~INdRKL^L1zOQQApi(WW*$rP(+L`Fq+wU1cIxZ~)Ap+<(Q*h}?@UVpnLX-lL-`UZn;_T5zGtnwHz<9NqfJPHQ7HTb-qrzXEKA=FlwUyf|B#b5L7b-=f`PGsmZ~)XSddAV9kqN59n|>Jq@H{U6hsUrmgDyw=V0o6|{{=Uuc7tNB{OGivUHU;PZgRK}Z%Xr*MZ+8{E)F{@@MGp-XuzL_3N=T#GoB`%djR~8*Ohfq0#g;O@%`FstkM~CAbE1-NNq<N(DV962^4_pI9N&^fkM)hl&0(HRYO0PF-fs!NOF`dQ~Wc&W(7=z6Ua5UPd&6CEr!?h@gu)`Z7X=2YvfxLNeFzb*(0ZjH<9N8j*Cl#e?Z%?hohE}Uxt;Nx2R=?rz4$Pw=p%tiy4015S6gSSsq--9b^5$%s%?1Q4pQi;nomm@%G_X3bC>>nSTXR&GaU>COc>olYjzCrIX4n-y$?zPfMW$>~(f}-p2~is;ify>Y-|@*H;rltXZ6%M45*&m_lrmb}{GtgA5a6wmCLiQdFlfI`<4?F+27!nlm&fzjz+4eJ_%WBn7mJ11q`pAG^jcHUCEP4Ud#+n6a<OOr;Lk7iqJjTdk3eOZYz%mg(Rn^-zgsoX=6xk<`_hxP1VNj60kG1z8EBJ8mhmlrBA!tGR(syOZqsr@L^kHSxqBfilkWQ2^`Az#wCeMYf|~jd+MwuhwmUYg6BF2u4!XNR!-1zOy57Rq)SJb_znz)6;<H#nElPLoNfe%V4*~_|a-f>G6Sv21!$ed5_Lchw*;`d?-aHft1@sAwvA#Ha216z}P=yDk1VlZaX=#7}RvSK5kwe8t-PH`8LfP`*WnIG-QZ%rKnY1KMPb~ql9+q7Z<uEl1FXL`c9o7S~@EgarE3q=%$V!CggKjcx1F7FmaMf5vVJ<I))z1*eUt32YuRjkbct>Lq<#aA!4D2wYC|$)R-c!<CT0PK_22qFkk5!d~*QXgWcu?=kn%5^Vm4jKQXd(7JREaj>4MjS!nM>l8l%O3syJ-+R$@(ETKWy)xb=!ET6?B+Wq7*P6)~(ylZ86VNIAjsP#?;Eh49$8{cPZf*($2HJO~Ngz*HY{>D1_H7O%Ut^#&J+GjqZ{5k(iC=q;y#}{Pd^FLG%iA)q5Y#J>q=)`pLf9?OGIoM%MI>XN7hno#6|}=y2qZvJyVOecQ^UUMP`KN`3~~j!l#~j6Bg%p>e6E7fXLK`iDu&YRuguC9d4<y~!n^Q06hiJz6W81+OU!$ot_!BGLQ_Ay;n|dW+);ATSEMY9M5EFYq>Ryy8CBjVQpTo)1@K>VHeZgjnn^4ES)~i`~ZLu@2*auiEo&v5LgPTi>YiEcEQ_$WmA)tjSvf0XOsMRhrsZd6)I@ATqRd#`=;{m|8?{hJ48zh|5L0RW}cgQK4+tLpYQWacmL@TW}MGF0~*Go=#rAJ@v>;qMZdvk+xRB=+!a;CvOI;#!GJEa3PCyOF|W6fsT{1`Rj}HfD4--37;8!LPC&m-8HLb-$@^?MYSSyA<BBb7K}isJP;566JcDlQ@S4|rp0V6YkP?`<3wv{Ng<V${e~G`e`vOxp`+<s!jl*nua6HXxR-?}ojt7`^loyLUt%#Kv~)&t<u_%tS+tJf==9D_Kz_yUr~yD6j4c4TH^^j<X#Q{iRA;}YM#x2#bD@XsdD|fU|80SgZ$MP9D~IUJbv{h`@L*#MCnOG_Z3!rbXxGASd5<YMRPAY>ree-?kvO`Ce7|8cjHfpo@I80Fj2KQP1-`Twe=C<?njrIL5wG`LDx(8)m}|j2Y;Nq{yXS+*3wxS8-UKG`ZJ#(7&{ddRkAEh?or<T46ry4co7KsEmQ_+=u7Rt2%RDPHq^u8D<iyW$RQGnp!MU=^FCm~AjoV`Sc%q_d<`+h@HqIFt$(9Zg<`9g_el@<=)P(urG??w}T6n6x`a*pEgw%qkE`h_df||g`#{98WcD{0t;_~+TKG&(UEIJu?f4}M^s*oE8ASO^{uGbzt0YH5OJotsr?TV==74h$+_mb*xz@l<vrL%5V){m)V<y^S12CAV}5hQzF&0KDv{LQyOiG@BUg+Z`kZW`rSeRRbbUa{Zt!kc&opZ|k3m<Q2_Oq#*qX2uXFQWGAPY-ZdrMa=>uveT#;G_i)w*woe0WS2_eX_z0c1|kb01WDOp5P{<6#989tVfBQBFkUwZ?SXAf9*j>+Ike8%y#ahRqHdsSIG6vK{|o{%z=4(Sg1RU5Ba4!Wc(q8p{-VKPa#7u6h)MZIK^DLzKOr2Gv8y;2Xxfi;D}!+Exaw=9Nutq%B}oR{2|xt~#HO2z@LUJ84iAi7gV43;c%g6_H~P=qt`{vu{L&Gsd5ZRz`UHJ`08E_C--itgmlq5+oqhp?Zezp{T=#xFgnOm|Kx7o!!XN71b@>AadMW;f3qXq!YUXLyMqrESXdqJI&mNCA#P4-thGE%hN743<TGj{5sHC}V)$1b`c&kYO7Q<kb%EOoq3AsjGbCCGzte<=U#r~L<Q$bj9;>!>XYm+{zFyxlt03lebofxjciP^;s3fqANc_Vs!#Xk~H)DiQxH3^rUv>6P5<l`>up%RBXxhNXf>nbl7PV~4q5zXo(ehH3ZWk{d`(};f%hrYVkiiUBVqFo<&jAwQ&LG~8-GKW5q%beUDet5sBK!Z^ZZ9tzCOPgbBUN$Sd06y#Pce6g0(u-AH%|?6HA4~^O;7YtK9S;K(A6w)|Y~8Vhse^8Uym1fX@3?ZD>GWtLa;4(&R#2Su^(2&V5;wy_^ZwKc5<O{+l&c@)2**C;QCbgNwZ%oJq<Xy!#O_1wT|K;*4hXvKF3)TRy;9ZJmk-5Rx!fjJ8Y8iK2Qw*FT!q3*l_Zkvp2=QTxX*V+QaQ4iqNKThohgyZGO+{^;{{_!mreA(-<J+)t^cGkr`|(cp@C-`GgTDb`&YFc+0b?~`B8|V7<0tzM{~p=2<ndpY%3*KUM-KGbQvZ2YSQQ0ZzFC4#EwitVIJntnB<^es_&G~O6_$O<Ggh7E0W^$&6sMLXTF61wemN>yE@zPVPPlzE-nV5eOr6)4PMskPG^+&t?!Gf_#;j;UxeEZrEl$?OrjbETt7}njt1INHAY_y5Y1pi;jTq5Qxgg6pyRIqiT;#YO1$Uh4-cx?1gc37LhDY0<dmHxC-sK&Eor&88CRZ{cg&MygL`%DW8stVYvD1^&|{@DiaU2T^obzJyK2@ZB~BBvZQBmZt1|by{nR0q>AM6c7!{}`WSw3tO>CtA$M6r5>bZ-><;e<Wu4xx?mt<LUOE=W@AFkekqHZgl4QIOGo762A1ERx*cKQTG@e}R-ID|ZtK@7uvdiXaL{;;;rk%JwIpEVGZytXq#V5hJYzL9y<N9L+yiC=<bk*^MH9?BbESF-P)S@ptqjX%OrQyKGb#`<fLpjDy8NmeTtWNd%l?j}+j{|tIxH<PPu2cL_={|>QGi+|jYl1^t4C6xjs{6Tidzw4?69tP3JJ=|Vt-0utc7`fY+#fMw-#5%5j8K=OD4>a&@q~l*K-zMg>CP8#eOQr8FOq5EMktwD#rR%xc*?7KU31=FMjk5XnJf$G{CCP|wz^!%|g3c|kjT?DQ_&|p2(m;88!sw?|hiP`%sM-3)SDpoZ(4acIwdztX%+4}}b^lGtoQ6dZwX#@e5~>LR3>I+9r`*c0`A^zx<oF(3i$H->QnQhjygJJ>HKqsTzK3|rq{__#J*^>ii^#}aGD3_k`VY8veE;xWrxzg^o!qhDQ-rXQhE-<!z94saBq!V;y&GJ_f(N4)+lR&TE&nlr(QSl2c2NFM)QjjA<}-pS>wcABY)0ZWFlz}gS{edAK<qFau$4gJSU~S+=&TNHht!L0m=AEN;6D)o0sL}cHbr64=6AR)uYhfVBpg^$X6iDj0h7wD<i8y!5f&4H7T+)7saZ+vd$YhWi9r(zH=PvPCKh<8!c86A^C_#$=Idz$N`S7dxYz1Q$v~yQL7e=k_Ko~F1p3-I7K{p3l~U7VWF~WXRoTBaC#(#Nf!P8E75niJ#E@QYsbp{+L_I`~;TmjT5mTwcbd(IV0YEtjVv*aCz_&_kv_DGR4BEK`&wr~1EnuCDT%X&|h;S7OOrZk`iS0)~&`PFC9%N00w)}!EJ6OVlziWI5*u=K3>9|(=z5Q+Tt=r7~+hp$F$iHpN7d|a1LLy;EMz)VI+;D{#%o7i&g#<_hVg%F<IrKz}Lo)7pUP7sx4Ntl^CHc6|sKU%hwd^pCq%B6~m;7|WIO%d55-loPlE=|$>Uo^M<We6u-AQY;QmE=PB@?!~0Xfcz@UK~l#wC^b#!2n<=J9A?b8e>9+v^!8<t!z_XO}s1O}!Pj_2Me$mmGhz(7QK$;}{EOMDTb;aLoqu%fWV;)*=fM4|b*BCUup1m{Bw61${zWscRJVAdR*wiIns@ajZGQI?1?Qn*UBzvfxJu^_xl)mL8ZeSog-HEM+L@Zg1BlH-09ky&)&mBJR!Ad*eHosf@46h|B6kQJs;pTF1%r=Fp+_oG3IWR<)_kq!G+U*tN6KbEMJRQ<F3-$=+W=B0cT%I)`RP3$uq^E^|m^NmR9LG|EUD&$Y(k`1SU-<=JIVNEeu0oMby5VT)jsXaI#S7-0m8Lt~LIUnGiAgk}69+H^7!B@?+!<XXupSrVsgppBG`#j-5R9eVXb6a--x2cz8EWTmR(D_PmdNh5FA<rysGnRw7V6=zaix+5wJCgKCj%4~dZTkMNAsYf$;hLX8$!!<Zr76m5(nxx7!8f96N7VYIB35Hyhy->_z2a>!)SyW&^N?3>LSeMr6xQAzSFs6NlB4}Rr{Np0ia8C$slE&ns9r6qRf0k>aSGl$?Dk8lxbb08Zq-2jo$~utLxqv*-+MPe4RGvv^jBwkJQcF!C<fF0tghqSHs+217ls4n0>^<5R7mi`B2b+}hgXwaqXsgh$peqXt8UWGaSKmtg%V-zZ1qC=m1Fl?!2iz8ExK=kXR2E)dzypAR3NRp}(&;gwo|EHCpM3-h6^2NA2*q-HJmV>CG(7J;w?H33Ja+hemUsWX(IZ_JSR!3+nUaxpkwpyVpS2IxOnv%GscVk;HPzO&m6t){(kOm;^|Uz7StTS8DBSp8C9OJ*T0N<h^~yXU5(^CwWGr+}I;XTBfv=XcfdNFlA|80U^aKkHJ_3P!?4Q=;?xnr=-do-~8kIU;a*O3uDFILSxQ_F+6SjT^%@Z?7t8@GKDqn)(iqy}zO8oym_LRu#uDR_PjaxPr>d=59Geam4GyYv+CeVtdz|}HT1*<SA5-c!aui#3pOgN}WR2+1*Hcv1-R1zQxWQFrH%{E)Wq7vcPN^h9DE<7mwd&1Qie*!8h6QAkTuIECf2@nho8Xy+_Gi$#$*QXJXXi$OEDV0`h2Ki!{DVEe3fq1}Rf#0dw8FoGjL@*$G?|%(A5CwrKxkm4W7_S~%+Y2gv66BOX0VMtc6KDVf1VO%$1BfaZO~aiP0uTnQCtSeCVNL{GCNvaZGk}q>07L=?n1Fm*1Y*0Of&jaG?7claS{7xoz&#Bb|1G?11R=8CdF{-oZNdrdQJk4avRJaW(n~7`)vLCsNM!kRTA#mw0R_c%Fg<eGDzW8^-dmV1vM7R7#Lk`;T-0oyQf6AEukD>y(rIt@*(7y~YfjUwo)SrlfIj!uy{|{&O=&Y@R*h|O&5l@u53e;Mht13<$-SyXBKOKgz9|+<%Qla+nVMx;)&;Rm^%_>WEcC9*k=&?~kSuPIWEN;ui(VCUY+}_8IVoh>z>LZ&SV59yRhDCxUzKAQ%eqwWQu%04)}^wjPsgIcxa(z(X>emM#~|}14FbV*4-in)o(~qZ4?{VQmdfIl1@4c#rC#M#jdVjG@COKJv~)X|OkOC<LL-O4M)FW3nP(!&TzgpS%aKy9!fpkt5e#`~G^*TES_SgyC<of3H1n#rr=K-LYFF{y)X}wjsj2IG_9;1|l$yqW^nc1o`Fl^kgBQEzS>um>?_kcZ!B*|P)W!}SltJo3@qpYTWtD7XHYEP>){W;J$<pY*!x_{{9Q)*8bCk>MNyfdGc2@edK1ZW|_+PuUNj(2i?KR~vRqLkcxi65;@V9$PaauwQQ}r>5A5Na~?`CLVU|0hajSZ)%Ugx20-bhi;>PTIybJK8?-yAyW0w3!@3?}0q_44!S+-i$a&PfXUzgvAAopM=zbW`*D({nFfh+{W;oxazo_m(Pd-@ZMl9fF=QAZPRYwED4)l=HMaCDhaJ@w}TFm2u)S%Z6>b<`=sRwju4aM!iuXh7JW4fF>cxjpI{lgFx6EC!-OK6cF7vM~WweT{h2bbdtM(vC>Gn4=J~i4^IX*3mdFYc@H*su&_TOjYbMdqx+QI!4W$pujHu>x|k8VW&vT!;LG*{q}DbpEZAC>z1A!j#f6PMBKhPO)^=)ZHjo^rhLth*roGOOeqCnImVq0Di8z`M&c=ncNjoF?w58QLmNzI8Wz)8FMAI*C#tHIllSCdAq)Zkzq%hBM!lMDT3{IF$t*miII2rAiaXIP@Tjs{PQSHiOZ%{@Uju2>SD_<nCY&sF}TP}<Y%)AU`dFrHJ{VDDq4G69~0#fn*EMbdC2kA@XL+q|L=10k>u5e#0$c{or-5n10cQb~IC_d^_{R)Wqe~vf+;vX|&smnR%CTlaxccqyrlI2xrV}qMCT`6<<Dc$tUyVRV!Gd`N1&Hh1HiR5UW8;_0f=8SR~bYr<XT4&`X8&%TAiVOJfoAYs;(BUb^>fUs%QmV>XpPm0y&rPw~;=M1QT$I}EjZf{}@|?dZ?`eD)12OvJ<-ul88+QivFf0o$H;yHIw8=4!*?ZfcQQLpf+K)CjjcL?1Qaq@Z4$laYAC9h4&$zZ_U~CLJTcdL+`beZ<3GIbX!N6Dj$r+!$^36;krJs$PcsuN#<}>$aewDSPaiKCWth=UtNuy7}Oqfk$XVNmX_(N_qBMHJjJU|wg+drbq$IaofI+IJ+bgZY&>$gj_l<_@|RL1>&zqWBJPWsVmrq|AQ0IM{XOOKj;?YK}X%}FJZWSzWQW64Gml~I2YGwiF*PW)PMm`*K2N!~pQgg6T&*+?iCdboM*Dfgm9X_8F}6ch4Z`Pj-Ub)Go#Q(8IewHD)=D-a|UBCn^^Hd{^gr80p5M1rkIkYB+|T9Ka<BpMp*^dPCnR`|-09n1y+OnFwGI#5(LXvFuVfk*|%BN36ffI(;>2Ppq&n18nWkdT0AkZ9N(l*}a0G?D`p1P+HHedtW_toBMhtIbwdw{$i)UyT2L{Y&q}IqQrywX%Mt7SD?Htx`YLIM<5h->ko4eW|@p>8#c<ozecw`txbMHPd?kzU*i`&5?ek)n-|5{Y$U@zc25+PaS7WvDNriitCK>XSEi`tmoHj_2Z0h%rs(ZZN^XYtWi>|ePUVXlvz?L<>&mDe&nAK`^)@T`coPubd76`H(s3i$GkP}(&s4OVhJQ1_5?+O2Zw)dayMmDDu|TxQItF<rglgBm-D^3oF4z@7#ffS=rWo(9bc7k&-yMqjJhdS=E<BiN-=3{CK(tR|2Pgzn>uGw5aV>@jxyx&cqoSjb5bp5ofq4BDb4>1CLk<ez_7pp!n`@xzck-U>(qG8OR;u3ugy}=irwZrwf%cD&JUy|v>93M;Vh0G;Z1m<uB2fHnsu5^$eFL*k4xDs8;{1vv3aYrVLm^uRn%1-M3|G(@g3B(7B+faN9E>Z>N2}}t(VuFaUb2i`Ms@q!?K24W@lhzoJPiF)C@YO>$sU++lRLIR!cFx^=`Cg(K!7S=CI3XzyXWqJ;wG*hjUzewayJwTd8aGtTV3E2Aiu~pcT)nvwi#WVy$b<_ifGBPF-=%33OhCiLJ&L*92=bwN-0M8LX{1)&-oerqpVhEmolV))_Y;46-*FzguVHK9w*V9E!Rq3i^C&Zw@k2W>F$#%zvBY6J8W(EDX&fBgP0t1jF(eg>*D9(?n&?(c@bKWM#bgcr6VL8kovrxgfk|Yu=os`F!)qxt$Y9UCrX`YjZ-PEuvgjyP8#5mtU5H{A$w^`dvXQ;~btT!a#cSj~v^xIU0qTCim<HF!t^!Kwvde{(aoo^uR<XK1~say*Zuh<Nh#sapBpU&Cb}?lwoa1gm<;9PP028@6(}m{mH}vPcB|`&`eVVOVVBaO{h)rmvK)hO@5^4IiV~P$#%?hCl&~W?fn3?K)hpO02>vCd8osbp*9}dVZmQ!B#y}X$Tp|ZSrg*FR-<1}=E1H`NpsV+_Bm3Xi^Abt5R)|Q5^c+Bl;pA#Ja%QGd`q`AK8l#Cs;Xuyjcz_rj)Q}$G;SrlgoK2tkuakS14$UT-80OK&^&^}oP}X96bgkfuR_}jeJqf(Ku=SFTm?#y{Nsof$y2Vqr*;IZ+SZ(s8Q<L#&LeRkiS)9psyxe$L@{A!2{2Y*f>$WZK^G2c5(oqmjzm%*M51YCo;OMFk*-O*AoeDo&&=S*Nf+MXc@-RY2xU(~4tnUMg(BTsptMMuv_MC_1-@m=(0-9fBobAwTh`vCSf&eD0VgS|99CT-jvuW$bmwU9@WSF^??}UMs_h*yGi5qr2gdHeb_Q!r$|v!OsiULAHAuNBS}yJ4!otEU;)YMjo;U%}WSW8ibTq#-myKQK)YulMfy3Dz&PE)KK0F+g-1`^ofZAkfv=K^-=Qw>v>gt8{>oodxy*A~9J%5uEMea=oMvi}7*L9=U%VLU>fkEd*Q3|}`#zw7VY!=JS_<<H58Gr=|-W!%>*gi0KiFk3B2u<c=d3F^+5JQxTBBp7PO$dU0a9lh%E)8}A{rKC#rw_NbhxITkkt|a>Ab>3MtW@$6DUvu7pbcAPv;Uc2<A%sKWtH)@Dyyt)q(jZz+H{#4c9;5o2j$?Tk%DQI$QwW^jnjuk-xOh(6576`+|u1I%`=f;>3}#Q{yx2eZijN%<UQF7-17l(45zNtPa-~}gY8n=li46UG2Yvpnc5Vq<EBv4jvLEy#@81J6t@bZ?B-YV1iwd>8K+k?&abMT^uESFC#{-h{rS^Ap#%qiz7K8Gex8qey#0mDP?@-~cN}eGU^rkH<muLQbBoC7P5<!s@T;>s9Y}tR{M@GY0Mn2vC8rs+c~HBuIK|~=uRr6{uhHM7$8}2mPIj`{rJSY+h+c0k|3m!mHNOv3VP>3Do<AjS*5}KQn%(H5K#NJ`p5ksP_bOGQFiW%bx-JQ)1WuQ=UFZqoBn36pbzK*vHR>{^du#S7C-EAIxGtJOHzq$krk`jYX%UK0MxkN;z)w@MA$!X3*+2t*IH3=p5{t>_yXK>}MIJK4dR-SL;vUmv<8P0<wy`07V`I0Ahj33Y40~Iou~-SRZ1>E;0>%xWAQAKC2~D&M8!3whg}CA3#z&Qzd?6M-9w-(Nc<hFRio`U`_yB_m0>bGia7@*N<{?3A9+7gYRL9o{Rk0F3pqQz{hvI=ka%dzJSo+B*TvwYE>uEeYH<oL7f`^K@uZJ{Bfrmk^4Q#D^M6ST{BJF>Lu-9Ud_hK)W(o1K}dA_6(dd|01VqE7x)N1RUkLN33e5qxr^xMB=D`~FOUi!MW(upa90-gU~?X(IN6}LjjhnIO$Td7#COJ83xf4z0Btl7S;^8YH(DM8na$ZuzDaP@0TrZUs2D+I1u0ixo^m`fEDX2sXe|I1)eOCQgt6_v=97|hgmN?Yka*jlf8?OO#+UqQi634$>5MSnFhrdB$wu2tdIi=DdS3W4WksAQ?2;1P?x=={%AW?E5E!BD{<<(w2^0%9qxxsugIUwNmD$P~{?Ws;DPc#xo|Ue;^L7))_~`}gtxTd17!B?JWz5DgC?msU(bo;I)&Gvc+pGQk9-S_Y{w@$f*gfIuQ50^&g-;vs>8M1zP21qcQZnSjE90319bBIrYcE2kC8;Ex>A3Q15@`WnTd@=wF0K!J*QB6}f$N6xq*mkY+`w2RygyzT@pH${a%cvY|!JoW+x1_Too3>4pFf&~Z@6BP&ti-Wrx?8)M>U>bK11B+5tZ3@Z4cUEC8iqD_%ytQI&DT1lRs8sa}oks%z07w&25GWv$iDn|1JWiu9Fdw7?OA|>EB((S}NmDe)Fe8mI1_lNI1`q%MAONE+6Yyl{iJ?=9VapWcq}4K^gj<vYFD5VUEjp$!$p=F?;5WM{R8BI~M3L>_#nXT5?CG#wsu|G;@`5=_1=L+9TL9kG(-Zl=l7J;U`XOZ#Z*<#0#XZ=!9z3-DL-9iJ3m9o5J3lAD`+zyLMAp|E+<T$ahK1exd@UX1+E-UB;0077=cF&U%4ubKZ!VgN8<F0?|4=!bJBkVcqLk2D5iS4y2){j}F){L07{4$^92I?G$WBM700fBycE3K%10>X3m0NKrEXs5Le5t9Kb~hc*w#&f@C4mzWyslmrPTUOH3GuwH+mzMx?%G?C#+A%iwS6YpoJj-;WO>&zY|SrTVJb%IJx~QXJP6D<|7LuvtPbR8q<8&ayH=i*)cvS+M!`RYpRNl^SII_(gwiKM<A84K;3ZZz-K$0Jx<@Cwna9S!d|p_z{Fh#mAiScCic|v|Whl|fgXlrosFSjm(&ZKwGw?TV(xSnh`9o}%biV-?%Rm+y@7qMd8Stl3WID`1zt4Dvfk67znk-KzOlYtdLSVu<?03=!1W3#!6!H-2$JG@Tb1QdBr<gMVV>yRUyg=-HmR(VM=uKR+n8i(yO)JE-3aI+S&sHGN`tS?XG57`qq3VN3BR~nX(ndNNOZ6_4w&C2U(QDT1W>q!<Kn^xnUo3AGY%2j7O)-#lfGz?EiqIme{#BS_mYDvgEtgOssrT)USU3)eN{lk1Y0<jqgAvCWZJuc-lE=<{`7I#zK@oMCHAfT=KIfY+k$=#$FIWO&S7dvWrzo7LXdM^n#NkswSdp5H{TgpX8Ync++JobJ3DR#f$tC{6a}23|yi&>rZ?-`8=20rEJX5<Bq-Ylcn_LM*czh!Alv0jLNm3I+dUw2g6JL{)4`Q(S%c*)mC;OL%@Sz*utvo|V#HSo1a<Zqx%!;WHP5j~RD5MRG1f?ZV2DRwaQ9H#=Su0)4rng$Q!$x!qHnbG1^PS31(sa#z5<u`J=oawxxqkHhO!2QC`AwJxU2rjA*l=nqmpP0Y2Ro_>F-x{FF9C_hruEytnukzefE=fXcn*JXC(q1k@K?AzReGE3=*}>x$dS#*)hx{wka`R=C&><}4D&o(B}1r}N;cTVqHZagsV({ZqbAsoBRy%X3`OmP4w~OIn1s95zRUHSFfMqFKpl{ao{AHdnA)e}akuo5^lE)<C`VXl<<sEj;gWr05Hr?RX!PZaRg^Tz;$2KnJw2V=W{lSHoh(+w_rdN0!C)j89ULpv&eGNh17M!`H(oWcaS-}UgeKu*V->){kQ}JowD*<EVpW?3;|&;Imut7=y4A<YBa}@rPo$o2=bn&pMq63u0|r(}tP%k-u4AtTS!U}lpVOhkW#rh<RE@c<8YZHVM?VWB2XR*?`b6v}3F~It@*rH}7eyggA%h7B#vFY*O9Wn7KHGj2SKPsSpBK=6>QlS1>mR|q^k9moilU6rVXYjeVydIEDi%%K$JF<d(x$32BNV}rrEgWOhLfw{%Tsv^)h<CzmjBZ<Kru)l1<S7fNM0z%;_j3noa?7R$`G$1HN{eY7{fQ}Tp^Yy7;ielgrY0T(voTiB@6h_!-RO1CK+@IG8l>nO`={c^czpbQz49}=`ZmPZOC}!!8BE(&CB{0KUC@)O;Q{>0)a7%Li<c`DUEm$82|t^w>AZv^b`VohUz0dpPHigO}@TAf1K#QVhpAaCbWFso-R4<4v*}Ye9(-iLK%o?)HPpeAl?Wwx6Qk9k;I%J*kQjZp-1|NDAB4hMkUl>kR2Pq;G5L^qo@k~<T0J|)G27ARmvfztGs<LHjCHIYADz@XpqDv?H%)}r_+Pcp^)j4A89nYOXOA5oNy6ohypEwE4fe&9zkUV-3G2l37(F~2L2C(t+6pXsV)wna3MQ(IQrwju*jz!I;VsgpmCM5C$^mymLoGOU}ev6P&&>zpy{UwO40GM&^HNE;>#`Hj*11!4(xeL1dBgQ;7<Ny@Pdn$QHFM+!vCMTnQBGxED{-(;<~yXq3;h*i{6i4Jj^kHcy1}!(oS(rIxAQ1G$O8*))%WrOiIj{`e4-;XBvTBi9zGZyS;S3FRPu`E@40}%oIg1tQ9N}G+Nwm?Q1zh_5o|MO%K46EbMQyd|VBiAr|gx{$CsBv($SoX+i1tAzj*4EMV);KLs@YcEj~R3B(_{Yyk*^2B;rlDvmiI2ofKfaaMlYsn0UeQ;GxBPmKMZjk&Bi3RL`TE~`@RCY(uw0O~>EiLX6vA>hOj`oqx``@8_lD!O6y7NGuDH=)F&0$~OWEP#f*2607me^-EjBo-i<fs6P<hkEEvIDkB-@olxQ`-STY+WM4}-&RGy8&?pLqqw|jNGC8=T`Ge=82PXl@r5su%=vOH^+$d4Y(BDv6OGw7<SjA&@<uExzIhb&$-!wGwYl)@=ET$JS0;P*IG$i#auB4$fN0Gn=4PDpq~S-c0OOTok^<Yfg2D+F4}lIQK9?o=#k%6TtMi-jxiy~@x858dCuzpfyWXmB-7ieo{OS`>=OfpZd^Hd%$D}$SPk&C#d(a;`HYXqSxZj#^OC$E0Y|jm>=?unQ8nw>RD}JqGl4+pA?Qpsv$rgtwxEK^VqKX&yFgk2d^K0=M^(l1i|6VgiP@RAdO}>6C0j9mMdw1_$7#FR^$@SJL#h%*Tn<gF8bZd`4k?_u|P{sN1bg}jW8}wP>V;Z=nGL?#=BT*h;E35q?JpvmozytDd3?eN%#neS5&1KV{A5ZkrT(r@~I9=-<cf+QH0JICGlVosh=wLC)COG0K)97>xb1E-T?D_DgEVTW|QaHByEYNjQGG?Ra+|@@8E51trGF)$gaC7oXH~}KHe9Pjq2eS#N*z1mR&&h;fKYN;?7FiQ2;%PQjN~E=zm~9Tw%Ras8SGWM%ijWlAmVS~0;BAZY>RwNqJ>&r$8bbD>LcrK(dvnx|UpCf$?e&rF%SpScz3N4QMp#WPE`~}$Nj=#zkPV(FW8n$%gdcesxpPb49pHi6LNA_1T{JYE=$BTNLG}d<I||w?rCZlVr-g25d6kTw{3KCa(OFBzZ8x4rR}g^+I?W4~Yak|i7MCa6lxHGnKw8&TdOoC>wKJgj#rU2XON{TC(*Ajt{2n7Upi@#5K+(+|3y7%d>rGL=L=dSlkzUm|j!^PT*-MHaC;rk=GNlE4aPH0rg;6>|1TPBlLx2EmO)n-_Ld1C(^v$ltsLT14Y7=+IFTQLUI6q}yT5hOV8W!;8Eq9$uX9I>WVEk`6UNZ&Xw^A_3QfKx{5C%2Zr877!&N`1341+FMJ|s|oF@scV0zYu+C-76N)d}+)r#Wod<oVNe6|!isyRI%5R=CcG(UedP;7v~qfqY(Ebo*O)v&RP#YQfC|(079YfLJg6ctlu=ayl6m5#(TBtq&h^J`jpC<*Tgl(mD4zN{9)2K;uuqISXq!=WS^}%n^%%5H5+K#M=~n`;~%-%^!4$$1z1k20bl^zJbZbR6*ozKo~jv>Sx%>^qsGD_VvF~<-*niw(mze!bL=n#WZO1ABU~KfF#;<j3Kc!|15~XM-PiDw{nU-<gi_jIT5*LuHc0=jQi!ba7P5#f4fEoCnP^q5cnklRU}CPC~4p?;y6XX@0(#J!b9Ct6Nd-ywDUbpqR2J11)ZqY`K5@n?q*c(syzopwnXvTbjF>JVR4<UCZ(a-{bOQmqF2>Q$|dSXKgGBS?neHsBrisY5&S&V8&<t5R4duS!j$%tquMtmL)qPPk5cyHGnSNV0+uMsrO7X*PqEPF^JnG~BwZLGk1ZPD2XH*F5vr%S5y^<G*}A`CuOoD9fWWNslklgKv@RmMK^D{xa2vlyn3u{N$`FZq<@APNn_8(8N$>zCPy#)R&y+d6xXhV?fN*-1Is=t4A<@BmGqY(?_$3k+Lk>nq>L#T8Yqx_VIue3|E2+Q$PR^3d>=?evw~^E@>#xe4lo#uE+76oF7gP?TPA*2RRQ4oyA~3?lr38f-l_Fsw!UM=5jaJkzkeC@@_oM*JSxw2OUrlSpC@?Lb=mGw=y+TY|b}dwhAkiiqG&jhy<{-FI^uLSG3x6nfF=b=odO{mFkGwo%E4EnBi9uH}xJ8kA5ZDi~Mp)yMK1yn`8b0yQNr9W!qrG;Y=?xA5TEBMBDCQK^o~UrdjK&y@75OMBNW?@9605WpU>h-zLUir3(f{cJkD8H*H++js46-aigat)*Q)xjJszAtu6Rt6Zv&+&sVn(k^+QVE8%5UZAAKt}8xt1-5-q}~0wo>NN%lmECe|&lSSH}p*z*yUM*gO<PoU+b^iSH8g@B0BPWeK2nN#WG28Ou~l&onR5GRwF;cx<xpTq!XQTI(0%FJ!ND2(|7g?@wzM#!51wf`cM`Zv4IHi7)9~0byp-M%J=sXh!k2QI6bwB}aIfT_plU)dQfq6v^?P!=iwr3P&6<nFr<9VW$O5W5B8?A)vX9^lq=Vr&vG%rKa`!Q}gqah_>h7E^#q5T0L(Q%a(hOoHtP>K?!ddykATd%OZS)7Qv0$XIl9v(M0dsH&FK&7{VBVaP<dxg&!whpHnyDZ3~Gl(W|Uf1lgTIm=P_<Q2;b#q&6zI_hAyC1=2y!Pk4y^Xm^ci*n|R6gCr}u+EVL#Kt&Fef#bgJr$g<$7Q|tO-#nt898`&hV9HGfm$t7BBukt#8TWDkfOS`3eCXp93(4vGLVXsDhlyLB=Fe3E+|3ak>ku09#)N;+tg3@$f!C!Nu9<5$C`;pMVdjkvgd@S?2ql@;ORt2NjerD=3bNEsoA%K!%v+H;CB%~ZZbK1MOc3mD4EoH_r*IqEoZ0D?E*%v&?T!aQ_!w_|UFBXyJ>TyN1q4nX9rtN6ixQ81@x$*Qv(X9<)LSukOX2>Vm)wl8l2Mw>kEcHCA=6FPrkWC}L}<!JX-b6Bt^;=(_-*WT;kDap9#<Rhj2!}m6vU4)_0`;!5v-r0u3rW@3P{4`?GgS61o_h4G@djlEdH0sNx`A-O9$H@qoCgiB?0C9Ng$CgL-1>X;Xgy4`D&r^Vrj<QQ`iw1SgT;7OC9<COiWTorU)SBj4QqOIy-iT@a^qXkEXizDe3p5fVR4VwRT>WurZGk)jC2V<W>ubP^pJRh+bQMZAgS>gV7Hn#D5SX)NT{p_OsLCKTR!s8=E<~g-G0QS%@r=p$vvh>K3vnmV?IXHF#<e*$&APuPYMykBL@hl38NF1d6&4Q0c6?0Pw6z$89aN=@%<zi9Hwq8IV<r%ED{}4)TIliSTF_=~<WH6Um_e+A!rGgzuB}ut!BOz=NehFB`^x;!5=*;gTFj47`U?&HU82arc!wJ8_6iEk7mtzQ%rys;6^~j}6+l7bQg7SGJ0c2s;#w0jJhYwRIMNyG;OUGS)d`y1RPhx$_P=Eka{)Kmf4a1q&K2n(n2w)MIOqfr|QKJ>AU4a_@8RQgh5MS}eY1R;f|XaSsO~nGnw5^?0b9pS+#D$A74eL2qP$qdGM3plKc>&UCTlJ!!z}0tc*CUVnzO6L;S2THH9i$X3#Zd+9Gia4IN1D}WPqhHFIEVlPI<7MqUmvYIo7wp*;J`dDQTB8`o&97oOKol}+nDPZDWPZJv2OJtPg+*-=>rlV@pk1QeP6$d2d=SH1i(N>yYB;X`V&wckrEqUVUZkxLq$#^Atry-bvUU_dpVQxtXVta`1Osf_g4DP-*PWu8XI=&Ph=!i6?CYOSEx+ZTqjLR80@N|A`Z0h_vU+{MPcZt-1)k2Lx*)R1X0=1PVvkwP2+qNENzdR?qR_OqCY{7DzUMDW8Npow?ms%re-Y>1RqCe6XU@y`}#OtKqdBnmnr$b0q@?)=ab+&z_X<Zb;<Fv24Nb2ERdOWtC=m)0i$2aTw6Z^yOyad$)FxmG3p$MwbMqqH+QTcsTt6Dw!de&z1T<vuDoP8O1Ini(w`sG4-oQj-YBxRavQXg^v047AQ&$hd?gYnJ>)NKBM8r9Cx^%*m5Di3q~vb&0aJ;$T>`2Q;}ylkG!<S__8mX}^+pttWNx}oF&Vcly5S0jnanXmb$AfcI$&_uwbM&u=aK_|a~vTp+7s6=!8zX!eFKx`4o{V_u6!0YD{C_tH!3w%Q3X_F&V(h3<>JBiR|;nA*W1@o^#=3Or|jjs1sG&nx({a?@0uJ?2Df>;&9dexI(p*awkvpvkQx79$ge&AMgtuhM55wa)JFCXYTF~Bq%ca8}A+ZY-aGJ9K({i}H<Xn^n|kwhu2PxRPjHR`d_i_ndUO-}t^Oenl0`iJ35AGhIGbm@vsi{wVlX>~1hg0b|-;n{0pJH|h|HXh)`F6hVuj%)xvxkZ?HU+)F!mkoj^a=Qh`K#^V_5#i>)CPD_ez}%`@YWOXXVvyc3j()t>hw`cW;as>lmcCu7@ejl^k1E~XyrCr=+uNa{PZHwB;nrMLbhU+2B$p9!l<#+AM0(>QqVQ?9_ayjyZ4Tb5{P$qk7A4Y*5xDZnSiWN~atJjQ3M;B!5oji2P<n(1b=TF6bP!G7KvAw00JZ_pvU1FN`{4y#Zbv~jVyqb&z`GeCs|m@u%a1u&7matJPEytYRr*yzW_}i~xF%+r;@n$`uH|th?MlANCD`mXRI$r_yC2<ji;bdrI3<O>Cvw)f;xU4^X^nP_bC*Y#4%p8k<4fCoTKqXI;@Dgf8_h(|rh@WN9l%IYQp`?}7J3dP`Fg>yK)cFRf492B=a?arKM{*qLdDtv#rk(E3JRg%Q0nG4O_3>M<HCI(avE}=vXqC|YUTfvzJ4J=BwX>A|MW1y22A+W{)+`$lO161y1R{kStLh+;^vx?%zJtYPZEa4X-%Q%(oEt4j4b1~<UVRwJynFSBjY_O&jlQkW7?m$e!@HHQbMzuS#f-seS-7-oj~#H)m<5&;CBj_KRs3mnmGNPB=a~zBHhLjNFB-&Tf9ratV%Gz6iRY|4qgzbPWD6Vrk8Hb_v4x2Jbvjw10HKz^y7_kkcTKT5)zVL$<>9hbC)BT0~AS@Ex0?J`f{(tB^jPIoD@!WM0(K{G_|Qv6?iwP-cmQ0(3R;$j{ypQUn#`VyU`udoE<omArNg>M&Q;*a8=ag$%LPZ`v2C&lJGmi^jAH27lh;kweOR|xTtS?{c)DxJOC2ITBMA_sv{y}`P2@S!+sH{Z)QkRhw0m9;d>i}6^zgC_^OjVC6>o|t9TV1N^?UKvH)r=&1!%;e9)BO)o3G^VXssxjS53ebA9}$B_yXT=nyR$&;doh;3id3FGYyh;mQ~60++FEkmWXw%_j`&A{A9v!Gp<x^e7b?o!o;;x{a_+mWdN3_01q^ygA~V(F{uSkL`1lR2Q90NSzdP3-90+PAwe_DU^8PBSR6vP6B3ya;Yf|Yl12jnG|n98_(gG+{F=N7I^eScc9t->arVqX9QwKcij){xZe=FBb*%IIs~Tesh@&WNe1<E)HF!l`PNID7dMN8&3uIqvR5Ji;aNZm@OxvTFh*N*6S9s9L%5lpi2){|2MUaCyAd^B{)=UDM5hQcF%5l<6xrNign2l2pbxQvhYBvVrD~4quRW1@Bj4EKQ^HzX{v&jMq@+%~&RR9~e>0$4k-mNTkL3e=A1a+gtL9*PLNQ`D;n;PDk#2oZM0UOjSrR2LSvp{-A!Uk4`)>G&JuIzkvpY6>fvDO&!MJ&XvIWYDj8dHNP;PAmVA|a|@v8G;DGGxXPmm-PK-C1jb$0+Uk=cp$qv>ah;$hDruQV|WkcPJ|VqcT3KdSjBZ%48;CgicbFK<!#n&b+@rnBR46pMtC`T?~uzBHxFb%r3^70i{|rZwn+3At+%CPeTT+!AC$k9}21?>bzg@=)e*buK4Q94KERO<K^C2)wf)FdGh=^)8VFzP*j1qa*#nWsZAxaNni+nATv_1ZgFTga{n(pr}m}7by=qrEx_JLjDx@Ic^kVF@_H)QR*21-PR<qoyVTBaAixc7HYn+Y86A!?vQoMdwb)Om&xM&!q{ly`4M!tE#t!UIyYRoxY6ZyhMvMuRIQiZ<`1BNS{}Pc9Wj$1TaJA%JTo+Kf@8agKvxEWm9{1i7j2X$uG=;8vR4Y1iP38RoRsfQ@p@a~qw;}wMq|~+;KY!<d=c!#Y&A2O7z6muK>^8t5T{>j1q7F1s+h3VKHNTe<M`bUzq_MA63fiYd?Tg~I*rj=olc5uzV}!Xqw&Mw6J~E$d!Km{rbF+^4xtoW8XqHv3KQ2krg-W=(Z%2ry#^(wH2aB5+3t40CV2KO8#GI{#GQDT9D@csW)xsvHm>;u|I?;b;KdLkc_VQy_O@*N&lS4t&Q@6@A$Ayr-<XJCGG?;RL704@3nlE^!@p|=7yCQrt0Of)xm3))Jd|w2S!igkIi^26lLjOZTa++j@CFX7xHkR)E{-KY4>bD%WcaKgohv=qlsoC!ft&Apy!*u3=NGl@AJ?%-6u)^!;N@a(iPMo3CexK4ODls}OhGokRGHS8MwLM^n2~!UD!}zpy`RGM-`OWT4!D^W5d=Vhz+qrWKu8z}6b2Fw3<wp1+co`-{jB%64j<uFMhx%|oyYS|g#get8{EDDl*l=-LmNd?wJ74m70RDutm_OM=7PjtPQZdk$5ML(A`})e9z_M3$*~O)6DvwZOJIUw2KC0IHnBv9Z0n(^8cW+U3~xi(Z1u_+`|AfG1&=^~<5im(rec~v`4=04w`lN3w|jVrDJnEiL!0T4mX6`QxfigR!98>85mZ2<sAuGQ?*7C17A3M)5*pdp-eBLERwhRJjTr-i0^qp2cy45}VNk5AOFZO8t>gb`A_nsY&!q}N&GE00L8>60-YWV=!eJ8OAwlUY^-k1oBM)kqjCM8!z#i4Ly>t2fSi*{mPP8xhe5G5e2@J~{1Gf)DzcZC%)jw(|3Wa#B)4UOmpV)b2iLO{n3qsuc9Q>m%YB9>2;y)$b1C=iJWHd;9DjtYUm3TR%3AGa@07%CDW(eQ57Wn42iqIU15=X4ezMeA%Gd=Er@C#h%6PGnI)dsC<#~k|qSz4z1wLV%2i+AHd)?}Kn_eTw#(|eVn5iOZD_nsw`EcZR}{5Y`p$zCCY2Ln(Bw7HOF1iQ<fC<L1PR=Y>y1nUZFWo6&G<X3SF!-x8<lNgr}ai?}hUXyOLfYKCnJai6K8ph$jz<#&vrV4rDBGM0_T*Exo7#GINi{>7YBnxo-cH4EJCN&ao<~&xjJ*~(_P4rt#|4Ug)l?0|W1+6aoY&`hKTUlF71aX)F(y9dycG4IFnm`om@k9u5@tk0*895R*X%r^*t5+AD3fBH*i!<GD&K&dHm#<KuTk`nxYuTz7h(=G=kjMW)-is7j{QHWHMbp{I`0u0S%KMC6WmkvCR<Q8EGZmR}uyk1BHO&>j#XOer$`r!nvj)L=o~bdMWNJ_?Tk<W@FOxL{-n52H>(ihw(-Q}?WrD9$3?kDN&lg`aTP>JVP5fBE51T;Qzyq)|;M+!pdvw9@l$a=RJzyBYRfgY2dmS;zC`JObg%A$FH*>cF<yaY5ESa*jjQ?-w(vA=C_%`L-MRt)e&j{vTsS1v>@pdW{4>i)L7ji+8sq%K8tw^L80RE88ggB$-ocVE>*a^L-!MVu3?J-yv9uP2Yu9t~GT00B(R)Nc}{6oTbicFtz7%Tnl_HbXiH~#_Sb(}QQ&%2p)J{p<Kj>bnYQ3v<|6#;^R0)a_C>ceGaHklf%O%p?aC#L~NrYCj-)eF)C#XhC~6IoyKeou;h+}{ljkN6kt<zYb#EagxENXKqyoos3nQk9c+=E?%fO9!Lm%a>7C3jXVELl`6z6ch%(fUw-`hy@HTg)%y8aSw)B<0Kd#5RvznIgn1{iYy|!?7V&C@u*3;BII4RTu$6Zo^?U)h<Xo=v<Si+otJ*{B~hIyGsL8GUbTZ_CGdrHGg?Uh>e3~<nad;=PUdVP@RC5t>QAMMi}R0ufaE_T6KB(}UcQM~`Y1_6<6&sUZwJ^nHP$0B(cn&20tAf^p=S`G)l^xU6H&XqghU*iAYOkwPK;c}N{d`f*I0_>cA5bwmLCTK@$_xADC`P3ZR;KYvgWRkXu>o(@eL6SVNFikKD7HdhD1dehC6A6r#Zh<8~B=`<2WSWLiAERLIB5cR;)&|Z!IZ&s5gbCy~+$EukI~LWKWqMcp_MplBkBf)z#6&9i~Qx_IkwHmyQ5gVe{=4T~?~2@UY2*Pg&vw!L9UtSxOVf{yEgObOulcK^p4ta6k7b-WrR1r350?32Tl%iyb^gw&gdlDF)j`mgWFQP5hJ@E~_?92sK3f^=dM>lyaKYIJHLHqq6mA9D_Erx|JqGkPUjwXd9o}6mpiI+rNQ$N|ZSk{`Dy{cA9Mbo;0bf=^P->@CzX<zyRRuxac??ZRKcvHd~x8=yx6;Pqec9Z!a(u+EQF31=4j*2x#(Gd-?>t7mWMd<jyxc=j(4j800NEm9zmsIN`V}a&}1r>0Y5hG`e87+4uLOzv)eUER!nqDk6g&wpv#6rl@seNaWaPFxPsk7+0X!=*I<1$3NPGI>iPGF4F2dG8UJ^VM}Z5+%Om8(PqQP+{rL;OB}cG3G=z<52Fhsf$BToGSIc(Ow`Jo+`qj02gB)W6<O7$Uh{n8=6n)=l$@c^f7B{3%`!g)4x_>83K<>Yxgy*E^&kny{)2N#Vc(MiYjB)*qQyWJ)$5h?HzZX8>J(aCl*Pn;Fw55vd9rgm(7;zGjcdFcLk5g6aN6iRy|ApR{>x_tNa-`J`ld;Ik2(_bD(k3LjNWSZVuXMw4BAql)MIVrS^1=Cr5J9mdlHa=HvyFdFeQl$r?j2`0q@6&4!JoS&<e`AcH!uYV9Y8=!#&gAD5n^{B(7P#s@lcJzsX3E0e46s$5Tw3qA7~lLNW2#Ji!6owY&8G4BU8u(ebL!hYxh3wAejpbW7wSg?eXR<AaLD^XjdBPcaP|WMSkOXz0^%7!Cx4BylX8+&nE+gPwF1O?176VT=E_%410P#K6>+1l&$)9(Dxe^(@ua%sj%pd?>|2+wU=h%WE2UG8h%j<J^CKZCFMWIj9p6@4e`+e`2)h+pGp9ouNLQvvK}DlaqR*16sh>pE^CQUZ2Uzk9kyOaYWlSp5+5D0!Q_(!zu6`joCEoM+G)qO*x%Z`ux{HLEdQd68uSv{zAf``b&9Oe}J$4Im4J?+|fR?`T%@CAY`NCeZzsm3nl$j6RADAjb&R1`mOf9ljY3@Rpl?*L7|C_W4WLkJp0o(jz7j7mug~Z2H*da6i-wQ<2}%0QeA#8s8Q`t;59hsc0U^z;IE@r_uT`L6QmDoExOv_A`%#f4G(7SMw!YDn$JDsMNQJ<)N`2vE2-6~WmRU!)^CnF03OFHa3<7A4ytbjo9>C^F_5;LYzjS!FA|RiTIS0q;*xiAP+DGkq*w)S%x-8+!3RlgjEBG=HZpK(RJn0?1j=FZP!{l%(&J^0??T0!l0Bt*?21=t{-#H{yZNJV_Xypgemh|wjGPF@Kz{1ElAMg&Ai}eo>Sh>FsXlc8A0BtnV~Gr_TTt-oQ4Em6<n=UaQfq$_$SY2V-kDs?f_?V(@`qj+gq4LWSFY^HOniW5wZLC~;zh5yV7KS9VTuQ|z~0?mH^<^Pkcu-EUtgTBi!PZf-ktP`J1gk=<NIr{KzF|K9q#7L+-^)`8zYkR-fU0Ez~eMBL1R3D4z3?>Jwh}L*q>w{pbO*!9INW%@EI?%9_TsB)#UiYCNpuRC<ZJ~CZ1ck0J^`+glc3aS{QZ!#j5LfqnO?3h8~xl6rN@Bu;0sx9@!_}!(Q*1x(PA}7x7FH59IqO-8`4bv#hSz#5GPc5|j&4x%V_B#SbeTH8xoCAA-nMBRZ<l09rakMSv0Gqj&iUJ5CheH1sDvL;T@*C{=W`2!S>Y36lbY4bNZr<NV~W^70$<hOr@HRHpiCSrrEFYv8E;yH(yja|^34OyBb(jxqatQ?#aCm0Dm3TXippuK452%#R;`>r=Q#A|*_5_d-0=0GSWw1}&{pXKmc$S*)DlgaKlj*nwy(j@ml=DaOTt$5~%n1#+Cne0SS;dgkf+?z_NE=m-HB3bnS4Ze)J}8p%2&q`<@1h;(z0w6O-fG2q85fMahf8~OU-jcKAZMjQ<d9Ms}kN>v%+9rz-N%2j~6l`nl}n9?*V0=KBJXcp0~8x;$h5jm)8$*W{5ngR7meaB=#`&<FmbFE(m##%Yv`l)xYkw!kermU*vqPqc}iTzrPv2ogf(4k{}*p^3~BvZgxXvqbr3k><RX~qGHw|nwFKXz|y?@Gc+6)^(kHq|<KG%$~Gsc?_;u%dZkDtG6i2XDM1M!YzMlMqgtdp1-wIr4!{K_w?f81AWwqdJWaBOk@+3;yH!HiZ&3Lh%8hVm6+P*!;B|?jwpXFApbnVoS7hJVaf?Y)e#Yl$#-mlJRyy5e()0(-^&JIxhkwMV?*H0HR>mQn-624_AoLyu6WKo`yZ5cKW|eIgq`0KPI%b2KEG?goxv@Vp7&k-;VfeyqR<r^6};wVAEscBF`J&>sKFwh>lrp>3)r~Gt$?@az<mewFEVV&+1DsNW8~IRshf$idoDtASq<V?a0rDAgdJu7Z=C`ItPoMgQQr{b^7V0nVld7)p$)#wMi@deONDK((d)AjQAb!(CZ+8OS0-(5=L+ex(EDvc_yoOc6WJ;vY^tzJa}g|8zo42{XF4RfX^KH)M!dwKVvGO7tR5o(Hd8b<e)&j<ai^9;}JmNP9GfMt`ydE2ll^4625xbUD4HFepHKptTDOL11>Oax4P|<*gGoXwc%WjnCXj;HaLLKKe<@&Mu$}h0`*_^aEYQE3Yiw~wE9m}`!-%Cw-A-&`>HGMIB)iq>|G4$ss}uRUp6OZv6Y{uKat)q46<O+KX@{F$^^QOsrToLQ(5l=ROn;iaHGpGy_{{d3|3P=#_IB`u4F?5oK(_nQKG8x37LIGdB0e1Vx9C0QYN4PuqNFcq8g!exb6#^T^BN!HgZ8jNQml&1Ko=ndk~zTl<nYz7rU2aYWxBq)FUx3T$?6|LdMz(F2RdW_VcUWTb-b^>kGwiWL8x>p5Lhl#rFXw_a1__%qCW!L=($P4WR`C;1p(&e@w*@jwo@xYR@1@VebO=hZ%6a!}t4I(j}@1m&#BmMJHe>|HHe8!IC|i>W*~rD0dA^zY_+^pW2?ez@IL`{E*sLc|NGdsiGEV8wXTy4pl0lXX#BE-0ZM8%5j}Hs3!zR3ng(xbd;E2mY;k@tYvG~iW^iLU#oe$fDmSn&T`P<DUV{-8w9*UBvQrpq`8d3{g3)t9K+#pp|{rIXHPW<^j5&=dFH$7sgltf;ENO}V!o?rsIdwg-jMrhU?6sb5IJ$h`*KfUNM;yI=}Vh+h9w0M1lJ~l?fNyl%|`~59|@42n9)Zd6_`xcrN32Lwh6XlS3kj-H0B}$cM3-ARjn^AK4TxO5y<`$5S9;!t!Hk)y_+g(@_)=GT#;cOZHklizTlV<>82?BE)w(m7Yw+Q=R89OT9cg@(NvTDg<B6C%l_x`ygNEqt;MdkJrRxLxXa=|{#`7!(u%z$OYV`prJy<e2~GgkTgXVDu&Wyv<E;V<BBJBz<vXRPexI}5Lrvc>BC<YA#X6g4pmmaRI?Yx76($i@cC2acM<8ka;AaDm6#(k6T?%HJL)*ugJiN%~=^#|8f~y8lV-*~@jbLrFG5_YqQ?D%rMW3#iYB~V}jf+VA^t?n2CLf+J(nY_cd9QWlb6maTpOc7>Z?)GmzW?G)qETghp!zDBCohL_^EEMuAFUJFeH>&&Q7_N^+CVm|M?ekGEKYPZO}x;ylwY<ZPTdtOm^JrW{yQ7pJmU<PI$Zr;xzrAj7u?P&_7w)W&=-t01cm{DC&F7Px-c&zN!DfVR6vrnXjTMuXi7%!kP0*W&_Bk@LUBmxkE;0M>qamfXiobU^_X3T{wKr&ifZ}837h?N^)!wsHrd0IOkHYsLhykN6jr8(0rz00TRl+Tqn+020=on&^IhTr+I0A!Wak`qMZr4##ac8H`XsO&M}hPD5XNxta<5(AFQBG-7)?Kv$IgQw+)O|wiAvLub7HdjP6Z%!Le|cz|3B|>l;0LC4Uaf`47T7gU~=(aR>wepkjGO+=(K1A2<d!&Sa`)zq52fg=HhY0vW61s_@F3u$p?AsU56~Cd<GQZgL~Yje$PbWBma=;!Z(c41<?w-n4R;y_nBl&i6kgKzoZmf8gvB@PO(Oi0Wfw@(7r{1t<f&pFIT7oY?%{UuTb}1FRcY3tzYh>Ki?@&mrsE2$Pre8S%&_tOR{4f%Vi7DC)<;1{7>TyV}Fn3(8$Zo>Z_d1(oaz+9*|A?2qxtV>Zo;^1R%}qmc)sabJ4ZF#aP-xJcht;ND%|0)DFECks6??HVH6!O#MBmU?+Y}I^1X(iG<7y0vlqcq}#l>npED;1vBRb3Lsubu0X^!LBU+#HtKG+!beS<Oqu4hdHCu>jx0D*epCJ?Ikf9Xb8ahG4_Ub+rO^r87h&owCtrn&cuCtMG}vdTRfz@QH286>YeAZSef&;1zTxg>Y_OvMn|rP*e+Db`X_Ai%?Cicn?BJfW0&UvFP*|OL5UuFb<hMWUFLO^H$Kv-?$_q_yk41=|=s*xRZQv5HV8b-+{RWQ+hXO-VvgY%S`L{LnN+^=6i#W4k^S@4TaRSrJ#OKP3jI4}G46d@FXVCH2!rFxeYl$xL3hQop7r<j=NIb%Fc1soH58bNHzK*!9*uUgM*47v0PR`>l5b~ZS^z(N~I7CyTwk^W%A-JN+row1KYksh#Zg2NxudewV$JH?g@sMV+XGA7Fb#)OgXyyI<I+r_SE2#-{+lNX8qE?4uari*)Xk4o2uG&2T6Tw4<!Z9E`1ja^b9ffF|T{KEYIv2l|RqQG5krlLz<!7klleUC*ST}bn9`!(F@6;pOcPMe8R4?PUfwIZy5LKMGCcbANyKLfmPN#YXhu7Z_#IlO%y_9$3VIMvVc@}X-s;=;2fV?N_<K9b4Kn^J(B3z{p!1C!fn9tAxBr;&_?mKIuwv0wTm+C^n`M_<ukE5*f_K)unMTz7W%~b{j@Gq3*BsgMvs@K~TYJwy_8wa%`BcpHf4#xQmj{4kL(i@E*0BKqtB2v4nqr2Ul+b;iHPF+DbIE0|LsAu6ac@IlLQ(8!|g>HF%0TJhWT#7kq;cX(QZ3PQw6Jpz119vS&SEOvZ^7x}Z$>hRm%^yeX#2%J@-C)M-B%d-<d)2SJ(U|=5mhdk{kK@7529e2=E@qpgL+skBm(UuC9rgz)2gJ7F>u<w9>$qW4-|9;_?WA8aufQv_5wWo$ylctThXHlIP}ZZSv4iHb#AhZ_mICV<CknJOYFriDABXS7vv6}HjFSPyF+d5Q4zrIW7$Y1H4~$5hc09iqK;l%8Ok_gvL}1!Y(!wbWC%G)1KtwUV1QlpiD>z<7y)FLFTc|Sv2}CoY$LzSrM^NA||6-#JgouD7net1J9)di0jK;izlL$_dTRw^z3v=4i+Zy_0_6$aNC|YN^{;#WJ)_HJ(2m2jy@Sy_C!Nz@L9GW-{kK!q62}_y^OBe6I6PPNMSaxMO@3NS)=GGh70sH%m1CQAL8PcBgGHQ85+x{!ND@!o-MT>N<&QW?eH>$vnpoZxe8>vsL?hLGaahC_#SL_6=seT2r^WkFyLZO!?sbOhL00)1ViIWXfn$Sgff9cvyp(ypH65|MJhGB{KlEYrT*(8<Kn;%+ae7?c5<xlA%Is-qhnKX<w8Sgq-$#u}k>#dDP5*egL8y%S$W5^U-lRLjm7o5tC@H086r_M;}bgk($z=1KBCInZtB6S)PPUDE7mUO%CC1q&Ko#!qe*nhb9w?s*X*);Ap=A2GPhA6qGX0ho<MLuh%hY^zs5J6iXQrI)D`{JYVJ2^e^D<II*^K=Ibj!&hKW8gy1QuGRR2Z`3*xYbo4RQ9nl?sE~N_h`NxY0h5THYq19sbRWdOo2$M%v_AgE=n~qmV=;+CDPTQJ34~e_#kH|k2V0w8#tTTYYv1*i0H{?9q1||{Fdm=BP*+==RSH%J-aS^GHk>gMt)9WN?ylD_xgxUgfZfwPrWt>!03<=`e|s_YxZ0!G^GTNhff#CXosq_jq<JXRGEOWPofsLa+opDTaAZ+92<YOSZF!<?-rhE+e-FO@22y`J3fhy$K9f&>m+b*%aIv~u7R6FisNY8dng+rR|gRC;V0xTEFX>gf{4z({#M{nn@#IFLXI@yM#Uqt*=BOVN_y^OH6_yuj~>UmZ(#Ppy7{bg443TUP?!u*_He5w6&$YhWYZ8q9}-jPI|?z7q{RG;BL#s5S9fKrTc5-~yQ}ht4AIpx*+T(alfwn~yUMFeVX?~u7Lux2;x=+~&RBT|OlhJi+$hw@R=%S<Tw!#R;y*?(?Y0&vJRxL{CuKmQjihcyx_a{VpruILU&mCK!s9z>zv7r5U*1?kd7T})yN@qOWWK?;yr8*B;CA00(c}s;^}Te2XyqbNi%`6ORb$Ne8Bv`9Dl+b;KMb+;^&N&PLNv|XpfLTE9AU**64e_+qKj=;tAC<nHm8c%NTUc-=K>{cV>{6+VjhXl`)Rr;_CkIMK$HS&xNU}s1IenCL3J|qoE!3cJ@2?Y(^_v`?^s%jir+|#$>ItAe)10!+j2ug@NmC>@nkC6UGiP?djTnALWtTVLpyt2gi*dn0?3pe{OycJr>x`TvJ#zG3?#*_{X#9A84u!gszH6~q~UJF3;0m%X<JUmv+}NdK@TBR-T!}{Z{!;r)|~WzY?s`Emr*G?pmqh_<L(5oAGEGzaJn1Wvv(YYw;KuwLfC>oKRXpe&io4n7MDGKssVd207*NEUNTi+vB8La15QY4dMO0@7&k%UYK&bEEDm}BI2oqTbmvDc{OxNKdQ7m`=9m|oTA<kQd3lyJmwDS`9{6ttISHi>=Gn$gCMNQv)RFx#DX2g1Py+~BEbxQw{^(C$+GSnoego_o3HXI?{WBGR+kx$d{{m}iVgXrDY)*mi2cYT@E*(nUMzVmR6i_P8&1GDShZbbY#hO#beAXz(1F;Ve(yt+?qQ^^I^a@^5diO${#CK_{&k<?GH?kIkb4qfx8o(*NXq05P5qH;VqDL?OXr5M2mkG3fkI>>IKa|srwU<lPWfFKleVHuMaN?b=I&htcPK)*!yyGk1?QDYmekR_vilhaSBeeQL8oAlpXEsJ?XEFGmFW}$g_!WI3GW7LRDWCaZpf@c@^tI0ZxV;zgmlo^30ze<ge}Uhl_bw8B+x4dz1<OYkJCP9biR@lcKY%A)s2k|vSUs`c`xDX|s75PaX4(uLA%z(ut&9+hP9CnTR!#eCPVpRkrQa_tFS-Q`bvwnc*V)x8v2H6%aYL3}|36P89$~*C3#%~Y3JdpacI(j(=7M{@f8eBm&6}X}%52Fb>c#XDpzl{Rfc~7StF(hIV{sT;V6XXc@L2~_@}SS)2RYsn-<dCVm(cz+<%Q~R(LoDPt(!h8>I!>JL!m2$uNQae|1enucaaiLL6;ImE^z|a-%H@7XxxqPjZF5gJfWU!j%|I(<P&4fKu>HU^cfmX3b0u-dxT{)T*WFjB-^~bR7AQF{DPuF@ZbZQQV9QEL-wI%1(Z&DY)Xy3FIhDzvclClY8Pbxci2?*_Om-fI_i*EZr7BxC8*AJ29}=Y#b0d>22sGUT(*)bdkBSfi=rQ043u39{6#D<=qdXxkdJ>(f;npDU$$CQ-Fo%B{E1m-pF%Ys<o#(kTM}rh(G)6gCA~+nQU8gRfOR~Lcma;cFc-r=f)gvOC^ddV0XhysiHlQdzi~ky24w;fgfCmeLV^tm9U+qv)D}GxQjLCSo|dhc7eDUHL0^nK@lMHdWqv?XtP<QnBeZS?@X_|!P{Q0s6gW9nOfWf$>v8AGxh@B4pn*hz*Yp=*4;yi#lragJHMeILrap^Ts}G$%Td$r*=<NKlD89%fEurgP!e!t<+S1%7f=-$k1~7j-{~ba9y_V0M7{M;+-<0Z^E7<*q_}ssq=OY{H?6tpqtk1#1lhi9#olZf+4!lq)rc~O)1ZM{#3C@oKSAAJ~L09_;cHm3=)FCCTR&0ARa}RV&nJeoT%l^@GVyG-UIJ!Q0Bn_J<Exd>gov-{;5}T;RKm7W^n|^~8F|}VquDw8K$fWrpMu4U1BV&!R1vsXQcvsNyh~60aTc?(+OHs0+F>c17-iZS;|A^<E!{>(&XQ!DvyGI&UUqBYOPEE5GeIXAcIV(YY>Dj!^2if5<=g6=w+_|yDnq!jxAfiMA_wv|{veYH;ZQ34<AP3|4?FDKq%++`!8OqJ%odhiy@g9sD)<wJ3&$t_O8=?DoDn1j5LRe;hufFqHT^YQMN2}+9u3Vg7<TK@5OJlN5s@9qr4?61@(x@$jAAy0*I1gxH5bw6?1R&(1PiuTe>CXlk8DXD_asZRifz&Ed!%1(pIsfdPKz!XklB_x}!f`M>U(76Cp=}5)FDM@HjG7e51>P0Ch{iaJC57CoKsfZSTeY@8g-3px>!R*!9yG6-fuYYB5^!Jki9Vux-=Mh2^meYwDjK)`*9^;oQeQ<>%E0D+;z-SrOIm^yw`n6w`UYuqBJ&0eSm3kG_y)B6N3gi0SB;N+b7re2{yhQ}UB?JD4YVeD+3fUEsm~*eH)+ID-(#!SKYh?{^iMQv4f@Y@VRzhiNi-_$2W$uvlg6)j+7%)T!B03m8&#*i0bo3Fxxu1p9nwfWFrgSKfPg+vJYhCPy)DN|*s1TWXiwxZcA!lLL8+*IFrO7#dhTf_=S!cF>`#D9MG9{0spw?0A2DAd!3V?j9*ic<UqPumBh@&_+)HMskG2g*opU5Hh3IwSNP@MaS9XUgDgOR*0t;Nb9X8i7BZaQU3eHttZ=A@R6`O;#=prd!9@diOjaxmrqgGE2XYC1zAl71Sx9UaX1ODG62_8nWn@qKqoBkEzWb7E=6kQrBnC!A|N#U1+a7FiFi?3Xr`!SCtPkKvD@Xl^VE=1fb@d=Wm+L)cn*_lIDq&GFe#4ihDi!HG4uc;-I5=!A51(;9uno2Q2>}OzMNF9k08%LEJgEa6T!JBFn3^ie5l|3r~Wv}}l4#SVPGSA0kC2K89<naz-QS>Ekk62DpQT=9#nL)3TSbZ^@cjy99X*YtF4L%6Xlu!b6?vYo`uGS(u!xB~qYt;#0xBnzVaO(NIRmU5@q&jfXtz>v?t>NpDY(RsY@PfO{T`UkY9Ds8k$P(x#T_OO!)zj#Uym=ihDtdyL5frVD=7`fMQ%E@5wP_wxAva!B&Qv)SU}oZew2fFP43qI6TP!Oz%Wk3vvAOs(>k|L~K3Lpi71D6S2ywMz5`VMaMyrFtl}}@>Vfk8S7r>z#^G<VHs+3A$kT*raF(+TlX7>eZUG9%?p30?|n{x#?L3STp=VPPLO6Qp%`h*ZhZ(+vcpr`WVmpMIhn3#ZoEeR@SeY=#Sx8)GIW?S}v<|WtUx%OT7Kw2d2eB`d|A)INhnaOd?Ky;u^gVzNM5*Qd46m<h4A+0nm_?AhBTEXzixC3yIh0$*(0+ml>#vV$Dyyd#VMb0>F(c~cyFUqk&)Y^ZolFl8$SP&??Q5Fnzz>xh5{34A*&0nDGVvOyaFUJ_QUtWNlS+n8eH&6pIiPU2NnQZVj!+b^yN`oqbD*Ne8c-f;AW={XXEYr+J%p^z&@(~!o!hrWPT&W5JW?tm-^tre<l*B(dztqT2isT~V2$Hx;uiDBx)i_xvtE^Ivk;;Km8$#{a?;;T*0LzK>f*H|y8YD6*hxLl+JzrSB-vV3X&!xN~5FQ7WO;okc3}^L{WSAaSRrzZY&A=ntz|v9hXv)0{Lmo)!##mIi;(FI{Df0;ZYQPe3xQ_}PspC)bFMLV_U8aUN$<8z)`~$)Nm|@17`@?%@LNvU-pjayLD$GDOM696#pX!HJ+GZ}VIGP|7FeS{i$Nddi)zXI9oUA#g4#grd+i391B4ibe&C=xMXCQw0rs$hzz<9aPc*biUH;@bU;x+fBqnO4K=1+NzRaUPMvZDwe-IK-8KASmCAr5Cy>_Lo>PI9P$FGs(*@wyTSEWm-?d9wR-YQ?7AsyB>j;t9eaPsPmTan-B8Gv$UzWopm0J^=g{PBqqi@QNRMi*g-jw;spbVe1YMdW8$>V<DUq#XO*uWFmVijEQfnu6acRfIp|>?SK|&(ACqQWXte4?ivL7CGJ_2K8DT&{sQZ$`s)x*!-eaMMRTyo0bDO(!hi6ZPnS@QeO72ap9&n*4!cf?#Hr9*Qtmq*y;`;x%c7|!vRNx^K32_?9Rc)qC5+c7PphJtHb*o9C)Rh}=jWTc5MKW4B4vzP3#l|~7U@jYjh<#VK$j>q5&&L28kB&92K2M-0qE4m_b~ED0`itGBHZO%9zemDX}gXu2NeYORyQjzL=c>6$b#YpxXNXD#-F4F(XGxQv6BQg6Fn{?rMUAW*h10#K_<ubx#B5CCO&}NTHn+H&7CDt_Fs__+LA(g#jiK$&FPj1)^wxYtREj-w|C72K_6rIzSc3jTQL-TWZJ#z0=5{lc)DgN=(Snko&dEU8{Q}Hg4j7(I?b$hWQq{L(7Rq;1u<0k5MeRB&7Y`hcc65w=CU{I-ANVT$e>>Kn(b>9FA3V^QgGw^knmku(Je*6_EHU;eg+v~zq}>Ny)f4@{m;NZ|8Tq+@;B>et758z2L8i*{3BQ~@P)<#EwZgG%fkzBq_wvbo29Zl5NCg9eWpmv4+54yxjHBaGbMyQ%obt$Jm%aIG(nGb5O@y;ZxN*k1XISY@%3~vj_xg=Tc4W0!z=ISvZlqL)Sif$53R=1@YG%<StTTe#y~Vk%Ix?gUGh<vC?e9T_kY%SWAo*Uz*30Rk3*-bI5=&i2YX?6t|4kq9Aq+k?wWu;BDJg?lft~mC^_`6t)us-3D*9C%@qwkC%{*y{=d%<e?GzNfJ^>$+TQd84#3MlPxx}W-GEsNfCr;xt{(gh+M$WoLBg<_4-W=2bj6-NKL<s?;5j-I+@nmEmWVVx1!$CF@cA>HK>%5VHNCv4tM@-Z8<yAo+Ih>n+8DYur=oC;L*0G5O|+Sq!H6bUchHHGF8@+@N1y1mKmvz!<HcTPZNe8FaT|8doO!B_=58WJD;{u`hd}8vr75}Q%o>q89mM#@YSl|TU?&S03Cv-Ty3{jd>k_6VIQ@We(_Cs>U0f&YOrS_Dix%y)sO>oj7bqd|)T6{vVlit1MFgaehPonaonSK7ia>Nir{P1xC5;-iFu(J-E!B~F=7%(})`DEmR7lI2KJ1CXc0Fqa1U=UHZiJ)1;|aK?(Z^#98kl}Pld5#iEC&GcY#ZJYql4;NpfYpP)pS@gX#3RU%J-=0@kquDslr{Hdv3;+4I4MdFxk2wua^924UK`iL5|h)6gwH#1go~*w$OJo0r*!2Nc|KyOAlV`6w{$LhWeg~QUnH*4c$jfiRpliocSFC$<6$%0d1+-(z#$1^C6)iS3%>(P~*r#Wy0onBB(`^h7n<);p($eT14A!=u%;0N1-Wr-F3O6mwJdoc_1gunJV(?lOYfM0K(#MN%`j#xkGs<=Zb8%bMT?OZIG~%@z%<#uwC3m?h<D^;9I1ukF;Uz_eox^NP#P!-HiQ*aP^29c)!Q{w|b22F>rY9wH6%A9}&|Is4y%s?uy;vK4vW;u^bLK6c>}@+WLmuQ!tFkK~*$_;46+Xm|US<`u!e*_$kVAqv+X+l>($Q+>pyl4xqS>(IX|y#Wp5&5A(cU0v0lOCFtz0(=)SoCp#w^7$uT6Q$6}A!>lUSfYmNEf$Z#-C7C8C-2k{l-$!54$u_4Q<w1TS`$t3gQ9&2;O6s$V5%NlP*|AW&*3j09#5=v5Oh=f?0EpENtHb3v+$}Ve%gWO8%)*<Y)pCPca6qe^pgAJ@5q%UKq9AsoVK7_;$lZwncWsylW`c7I8EGr<<<yeZXdvUzlV}7zWnoW92}8bz>B&jBdys<IY}28g;oxD<NrUT_3@D)KyYcQ<0bT5GBOUfMz!GOLZJty!8ANcg9Vc)Dg<(_qwB1YD{kN1D9!mo}@xC3mW|-?$VXn|jFM+6RDN*__a}_(aT!BwkEddA5SdK%cyE|R|F5#z_Kb`V6zWDSI%pk?$V?5SEN($2=Z-F6BFfWh+A?!&mK3{m|<Bm@UH_+;!u0~>`%kfM#x12|@B5Ky-Xrdlhtu%eS<U5%pDebghK&imA3_t`C2E=YWi>mm0yqPNB)D(eBCqI3YGy;;AP#I*n@PLak+<S=6O*@}ibARZm2UfV?_@7S2kB+pan`{9?unc0jj_aN#JP7<I0Q<JFre38#QV}jwHU;$kJ6YuCJ12$&Ksu-9sfjgfyi2}R{bKm*Z64GITNF-}o)0p+I?;D&|3M3-4_hKhf&;iUh(JsyY=<w&$GzM)Wu2auwxSthi_RaH{A(vqpO<D7JyqK65pG;fJE~>&PRANYk8UapI&e#XYKW?RRFOkRZXc-l2=8-=uZ>!pqy)R^Mp=Q+>Jt9&q`iQ*5un_GbbM@hszpnIj(au5r)B6tJYfGDbt%NM+y@6UKM!Epcn&CcnheJPnSFWQq`)!4<|_$^;)5PM-0d=D6MSNq5K*t%3IV~-DuO?TGf@Yy4bhp@9y}3Bz==U{h356l67bvf0ALXvRQ?s9_5TUG^#)>=0TJCxXR%esp_^le^y0(@>0DdXIGqHW!rN2(wRmAtrN&nt`(^--OAV*B!wvI1KGcD6f8MtK2-ns?J+nU;zonuz_A()a&$v9LHF_Q<B=TLb)quEUpF2sp(@Or6vQ40aQB}XrmZ0{VLeGR6&%HQuZQ9To49sfbnpxw1DBdwSW99rmI;R)1apTgLClog<cZUJBRqbI?ne%!Il?VGzYo1dZX<L~=wSd*;CtXW1hru|(&zFrS*TZlfR(ErK#FN(la@=~NK+8#F3g>2$(Y=j;XzD`Ea|vY8RwB^FvD=1oh=LEVOlu@|Rl6_-qP_FV9m*3qqmW8Z8O?66kZihB7^diC3C{&asMWyU9Iu<GGO7b_B9K>UwNF<S<K<GOB@7LO0I5;)1%+98$=}AIiOLD9pHnOYj2@3ev`r;E`WwQTgC3@yP)KwOzv#|m0X-j^<j*W#P8^Q&BkAt;uLA-r<(EK$tQLPVy4Bd&n9u4yb0fV9PN7}m{ZS9@D{gKmY!0xy2)vSt)Mz&wDG`wab`wu^Tj-WPs!F@|Q5+=R{0yfy{nQ<Xeejm!>1FV<h2^49b-H;8dxErmdUsd0Q!U2lkyjFCIY1OpaL*OwG2cJH0G0aJVL5wYq!E5AHd<%ru8>cLkTo4a$C4%>n0+L_N;3Wyc^ZSlvT~3k8Dk?n>(a3>4)6I#A<M+umD3HVg(}ihKk67~ZR~I6NDM|7J+PtVkw!qCj)5CJD2rIXAPC_Q^VY?s(weZ>nqC_x`5PO}%L^w7twJb?XvfPy8flGA$-NJaW9-lQt-}IlSnW4b1fjyi*Vsn0*z*QFj42+BB}D|II$=x=V!rlJbQCLe_6h2D)Y+vVZiO;~V2pOF;A$3+?YU);%SfW~e$Dv{iuAspSVr%V&5<J8iy<@4Meb*1Z*3R7t&J+57&mq{BKfOV?-t@{nVK(OwyGvbIma&GSrlG2>I&awu^BZO+ne2(+?tV_6V<%S0fZQj@~(<_W4?03SJp#eXS4-B*MJHo6c$ivLu>Yn-H~kgfA?zBt1!@Vz_*q2kp>~MfF|O4K2t1`pMOlDRVJX;viJ|HTx@H{@xAB;<b!B#YuPoOdDPPFgY4SWOSnd!6h+F{E!c{*C%|$Q<HZ+Ofy844C8|FX7IEV{#@2}ODT-&CM-YSn&t5)92~w$svJKXA%VPj*;(~BPeJC_0h__R2z#bwvb*y*punP(~Z???54MPxbJxdJ839{~^>*Fn2A72ZnT<`E$lbjKC`blAx*Tro%A~gS-d6JCULV=zVvL{`pqYobQ)gfMKv_D=sw1E-r*Xn+@t&Lj*cp3|4I$+3E*e(<kj5O?0f#VZL*zSOTX*qrCt6!dRhTA{=K!?<HdNt9|@E(E!&*O}dCh~s^tC~c`4GT^<q^rk^d8AQ~m!sN{;C49tWW2qD*0^W{4_!@6U9^TzqjM9Ij$$kWr?XL)yJ%?1c10+-AhC0oYJOI};xfC*FnwPqrx+I?i(sLmhj_hXwcxb^@||yzW{bWh7Jo7{5>KpDlus998+}OOS^3obMeV_Fie>8$Y!@Oy>=MWsKzt`cLV&*(BD}I>C5vi?VldbItd5TEi5k)LRdw3%9}gZc?IsgOFE{jdN2!daoGI)X@OIbJ5;3qNKJ$Uo*sI6+ya;Rr&ev!-OkHe+;W{e!4|bADwJlY8)eR}<CB4iy)Je9NZZ@{WdVi$BGA0UYoGTa_)X)kmQ=Nvuh>-?)7O|_>-6mSOpanqj)*OkUM*V*si9%1J>F}d1bmymcj!LJ8=>})dA9X3l3&TtiK4wcOIQ1m&ywg|8ee^^$c~(&b5E7j~L={xYy+BmCw$S7-p-)GIl=>uzI0=irJ<Mj%e&!%!zAxeuJ@qGIfV?ZYz?t)~p#?Cz*}N7Zp?YmPLe3)}i*5Cqhsjb51NE4SZqtRgn(9{5nE;MGK02*A^QbRZ^shEduW4~Pi#C%z&;H%?$vRdNVJ2FL6f#C5-%EyYQF`O19Uk*>z9lE&F>)pdcnbDN$)uuL3|J8mSimunlT4q#eB|jb|J7wL8NQO>LZJT<Wx93JAXESmN$kTGMh<WQhXgjm(}K^Z?aGv3ios(xt_-`g4jio|a;2~8tH~JSjskDp467xhO`UlyTQux<d8Yzih1h+)z_|huZu~asOLLO%o|H>Dw`4)I4%9d@XIfnNcFG7t%}L}5Ao=}HWyp+$1%t3+Kofzfva(fN=iR_bGuGiPpx}C6dHJD+76@;+t+Q)%)X?F{3BNc)+f5q|Gl67<V9lA7xWT<|b?cwbS`=@bAl?!QFtd%j6h8wvdrj<)8-ycQQ@mVzL7^<3#jpgP2-C<7AEqrB{xX_^0R4*Ql;JLuXhZQqm}68jQYG&uQD;bxzzjr*-BtKU?A*#@HfmO);Fg{#cluWb;|d|?2)(x>XSGgAq;q7ec2R#8%;B+UuxethTf^}SzqBT~i>Htqc`>8DT}!dY&iFZew1`Lb+8m)k4!sH~vM7oCQQ+9H?Q_Kfjj`n&K#m+dzUKHR1J}_`>8yk5J%#A#w_eB(DhT$(Mq9s|;n?vb&SeX<)UY9ZUz>P^V9A#kruxFMfTXcUvMBOmKwmVnv}VbGNcuz67k}vwaiQ#QD|-Q|5nV&rETR{l;Iq6fB;c53c45iT-nL<K8?OvYT)Pi{HRS*Q4;zu5OoHb4dNFFc%B+m*a-#TWlr~6polZOQp0rDgnlqd<0A|e8HKoops+8zM!y^dP{gbGAC#=};<VtTntN~q<#C@pJ?=+T+DcD)W*GPQ2eWrT$GkbgMKlmRLDFKDzYY`_IZaady&b#s^UstkVIky>yMC|c^QkyRGOiI@5yK!;Q<b#`6-U^tX0fVv8dJWHHNK{+1v!=L4)}d88uq0t(sS28~G>D`<TN(sWs3%Rm5<vD|@Ge_?Utk6smrkB$hmR+5=Iwi6P$Z-yvWu3m#rl)O(TTs68-zi4AmHV3M|o7O#~&_m72xF!$7&LtzI}L{6J%-M9F5cPk?6=aY<<vB8m`=cl*gtDuKA}pr%cO1voI*(T1=PnG=O7R2g;$)vkqNvP-2S}Q~P?u4$oRLi>hE)<d8Amy4N)bntbnkOJU?8io1AP7t)?u#ZA0M-%5zKQ#&=-pBG&)S4)&T<iysqyh%F%jS6lBy~C0*1I%mt^3-{o6ZB{jXtS8oeH$p1cRr65*5x#f_IQ~`wG(2TZnTS*5m`uqIjY&}*$NKfgH=i7HVDSQ<Z$5=^mJCoqIJQ`oH9%Hht07_TA!HNez#+rgtUqs@XP!y^2tyQ3G1hnF&zZLA^i6N@+E%UPu~bLi#7(Y#+{ai6=K8~w&Ar(J&_*Wjq7BWI!GLlSDCJBP$`5;&K<<CJ!}0KQYdaYvRQ8d34U}UQ;FhUxe*I`J~)>)b$J!hzo&+7gE-M_-K>4rW2t)vFs5$znJ-{WmOgt3#^MLfedURo+SY|fHas=;k|XbrD|_-_LULxL{+|H1`VjTw9$1ecF57!l4flO5C#76H>J>KaHox#jy}@A+wzFg{Zt{?#P&C_l{#r^i(wBWTG}as;mrEB}w8B3ty1LY!u)nZ%p9h5;a1)l$&|#ytji#_6n>?&Z7i<m0Cvmrb*95H4T-+~!DR4ywDoY*);ZGExWdm<qMvu_cxtO2YRtR83p+JUG1N*?qL>0fn;{t_;Ss;K?DfHQcnq-g=dUvI$5W~R)%ayjV7fN$1N(RN})~}zmiM^n4Z=Qen@8o<Ekd%0p@e?6MZk+zjI*(5(K818Hze9aJP;eJ0n`OD(BwZ1dnZqNxW2RIw+$@af9pT>TceV_}pc<wn^$VkB*$9A1%{n;cIYat!mgR#A_7%v5(c#laX1vl5^o6ZA`4qZOXGe!KV2k+`ZI%Yp(+7zNy|Y$W;PJhY{=0=TP$^J*Jm^S!K4ek+ccGqWBE8Msk?FHuPUTO)arF`+*UOl!V>eLI(|1yi_n@L+bPhAdd>&9h-l_cQw>B@}@doLDvQ@2EBb5eXSx1uxQdjjYWA>=<@G>oo7ddt8rz_&goS-Z`1Ve22QB;RJDVA<RSc6qU43#_tIH*u!ljv71qXBy4TkW=4ss`G7VxtXOX)xM?(TYUn;rl@cmq*ssbl?MLJ%l*(2Ldp_;>!{MPt<DZR6Se*^Ac`i32i9_5f}=vJIB`kXes0{VGa4-;jJ^WatVscjD}a-Y2Jhp0QOO+j823QwW%7ds3WEm&K#Q-AB%wbs{0^0cnIk1TuhP*2}6@r%(Z8WldY%Pk@_~XHmwdCA^`qGX%ji=h$!X;d}n~mpEntxz!oyV4mnhcs0jr-sABd6^n~nXEfn7FUtB-3pWiDr?s@YPNhD*2!fZN$0gwQ`)Qd@Vb{V#!f5?90?UhslSTL?(w)mejH3NlJK!Ynu^O5Q5{beO<)a%7pj}nEE5u{MY8lZ?iiDNiG44EM)MR{37Xq0fGfE??^kr%imBwb4hxFMr;<OriEnrNCw+7hq`{9^5YjIn$ovKVnKp+-`Rb$O+LsaYL%=&y^<`6!}}$nkB~tdl026Ll*&rNkmR5S3a4yTMC;ERNY|3??vv<ZD13)SwQR45d?0vj?p1X@c`oD6iP!et}a+rU?=ZPxoBeTQe@6@YOHOwxoT>BJ{^G^KB^OXXhw_JUzbWYBs1G{SU@*+Jyrtln_uN8XqF|v-sH2N--6Z7>($`L?@2nz`}k&eFeh2qD6(Y3YoQqKsc#aW%2b^(Bs_)1INt*Vy1o;=L>^fz*62;T7T{u_F*_+f?S2|ywR)7=yLwyUvOuMcz(%P-rbr)F*28AELDjsc;nMZ!q}B04g4Cju)eAGe-~G%ACsy$BNv%;Jr7{qG1omc8pcE$a*<pMH_GVc2rY>LJAkyxer$giJ_fl%_@W8f!SwRUkckS?t74GXXt}6n77v_@m?)F_xHl|0*aB-)3WP|8>V+7`6|clG`Ku&QL-2$$sl+Yj4mG1i(u>{tC$#wB@A<PBN&no8aB9#=ELYD2iO1)VO#x2TT=%)LOcJB``L4No+zYU;CrkbC3HD6DDc$z=JFmc(0HX8~``5J|E-^Q1YH(%dt4JiaCj!XpAbTFbfs+*a38u8rL<Gw>G&j)PQZ)hx77fe>>*W-Y<?q%#{;v+aPwT;{?yVyV%oMBp50hKjVp$A(GAxuI^t9<tGKZk<sLen<W*JUirMf*}6tFC@RqI3Me!Rk{VypiEDK-|e8x=^I3O9dThQO>1cO<4IUNtcg?XBrwdT}IS<Eo~uB?SraTC!^RO>;Yd@U{SOS{SJ~+K4@!#M-Y6a6LXmCO<IzsWJ%QIg14F5$F6d{Z;q$TGz`?46y)|#0)`indoKh!cBBc5+k{QD>q!~-WdSft;#l4g(D8LJ@wRY+1F`hEl1#9ZtVypAD)?Nrj!9o$CVxAmJRLyC}LMOC(~^Q1%}@zU+ILyqr&tO_0EnAAyOR8hu5wo!9P>ppFzr@jzH|=)g|;_*Ius;OHgFVm0O4^@A&epDlJ$d!or?XjA%1GZ<0GjV&J~bjZwtZYheTYnDv+aW}bVeP}sEF;=VmEgrak>1?-~Zn<y7rn1$~-i}V(Kh1*FDPIhprfLYm>(hbpDoQ!<tsQ1IFh5BHdJqIzeTxGbc?t_LI^28amnDFRvekyU0NCjFbT_MdQGB6>w^fq>h>~sHrBIC)J!CL>3$RGn8N8)%j_fEr+s&EQhVbBRSUL5TR9mZ_}SrRG7BVyI0|NBTMgYG?pXD@ubLIZF=S78N!fGe6jLBj<1^!~Va3i<48I*3na`x5ZR*z|=wGHy_$X`QZFM?aI=l&HzaqcfN7kNY;YP`{4GQOCu4tBA?wR6_d;*uRT6V!#O~qe%yUyf+KH5hcPs9?3q@xrkQ05~<A8GAN0V7}NjKvJ_hR{}qh998HJ-i93M>fY`6F4!0N>iXeg5yl4uL-mw`&iI!8}j6HPw>^JaJ4DQ!!cQzdK5rqaZ>-(DB)57wU{^w<qcEg+bVN92#hk8Txg>By(n%1>Mkjt)T7nRgGYg+{YOw1WW>I9Cp(3>j2TqgJ?86{s}jd}^b12LpPARQGG_IFG~q1ThI9X4E?tjYt78;o;%i3SnhP4ag>->Ta#5D7Dxu3fDZ1U{S7tg&;NRLB}ZId}sfJcik^$leDB#|Aq`GbN$lG6BD1A~|S9)V=tgA?ceeu*OA#$}3RiB2wZ89@8wqpBKBXan!E_{FFPeuLyoqD5|z=GV@gajjKIV{)bwo7wF3Ka}oA{IG4A5?pvxTrQ%r-6HW*SyEZssk+#NuGAyZO_j2&F5V`VNXvt*%Cw7-voG=^E?o&{PH)h!BolSK!d}cX$K=?Y(h2Wei3difG)JkTjamXBSID+O+WXaI@{A}EfmJ!Ou<w5es2jB<*1F~G9n!8)|SCuFc?UUoQl%b<b23G|>0Tu$PFriGh>&~E0QXzvC)Rw(_=gS<N28=EkfBrNHT=#(ELW7YU;bqG6lQr!4IIDN-F#=5)^#@T!TnIC=fqH+OFagiDetk2_hQ<#cj)Rr`(ValYxGg9D1mW)sCPJClmLNfsPIdZhv9K<(%<Rg4I~2j2GtP0-C!14gCBrJ;Za@+aK_`FqrowDeaf!k_;SbH8`)bZ?J(=w8BOW$oR$QXpQI$RTMm6I~!z1fWG_MS79+kPSN(d(@xSios%rNA^F{j75D@tv*jo@^}H+jpbo?B%P{sa$(i=sG?zV*@^H?tur$m)IsNa;F_TmeC;uuc-T7)V--aXhUaV<VI?rnqwqp=yT0cy+`)KS@&jIYt8_kM>%}+H$B+AJY4}_t+3p7K*+FJ+lojKJ8|C)qG%b>!I?)rm2nu0kJ~K^h7+Q8r}TaMq0sZ>_vb-jYOYTF-?Gr4R#b?y44Rf84Why51W8t8E=^_c|Kw2^Y2r&7QP;qUq}NKN&^pZrfhx2*WKpTHbSD!HTfNdvGeW9t9}Tx*U{q?<eWPTw<ekrQT$yyY^`qyp)*p!V3#@zKG__@WRoSV0}$4i0dg!ijZRj${M<pbDv|gEny@N#jl~WdyDvUM>Fg7(!d<)KpEsV&w<r<}g#!nCGqbr#J*OTgt0Sf;1r2l=yMF@fvOwC2Ksso$M*_cYcEqGr_SKFA;U7iofu?xNr-mt=21$2Gi<Xa^9i*i1K-@?&LBMMX=rBfL01esB2*>%wC2Vmvx`ML{NFK+xUZyg>eGAUuqQK7VF~kVLvXd-BuOnT@6IiJ}Ug!UK=bhoLqPEe?4=rwVZ3?sv_5^hgDLmEt;}7IaA@ll2SVPFt{YA*`ww{CqNcC0D`5iH5z5T$_6_?#fXkB%Shgum@@hIVcOnI@AOM1h~o(H>zw8G%%ue>BDv?z^*Sz7O-1}d?*`!G4Hx}vJ;X_@7nF=CAUMGkDduW3Dg$(RZr+LhYJq9HZDTw0sGI~ONG`edQ&`I1R=8<I9TmPH_`k<1EwbOd2X4b$5qD%hlJuqaXP|Jw60#z)@w^m#;(D&4PH)N?Wiu#(Sj$HkMFl!7QAIuh`5OgsJH5OaA(1v<VyMXpdV+6Q2yj`0#rmVy*)dT*71X_G~Y1O=xg4dzOH)7@a-YA3dh5Tu8_N&7>FG~n3<4v9dZhaXJ-4L;a9y8-S^UDUvZCqSDAN5>kaRf~XMmF}UWdbuslhjX$Y&$d>>$|GNcAwfJu1`JwKq}WFzO@l(JEVP;-)vg<S$OHtF!Xgf)@W2k=M!$0?NkSduAg{F*T4^P|h+d1lQ^k@u$>=5Bu#e)UetI=+)shsB9NS>E(hJ)iiPQinv&ydq=bM<#sOiJ9CHW_ENJSKG952Fy(qWZ$H!opMUUzK|wWxi4;y++CmKgZMj0`3|sL83;wIKe7Dh@79kOM8EL+V*~Q)_8$$y9DOf=sSQWVF{%9z+TZ@P?=9a2}=@?L)7P8HuuYGCn1rhPQosBxp_b_D$fUFNJ2-mGh|(JX5Zn{=1i)5p7x)^g@3i6&s>w``V_tUCg}1T*|HEkEry@phWPa5Q;h5B_q-7L=KyX(=<x?KlI;#d;t?cLa5A^R1xTbz8Ohtn1)K5%@t-5aug3GTzXz876YULqL7;$)c_}`KmNS}-&Lecm}8a6>o1Hp6>|SzebPyYKs+oomH1w?j8Inqagu79|2cu#Nh2&tMK<YMZ_!XW(d}{6%U4xMWz3!Q(C`I3RaRoZ0u1SG!SQ^ultd#4&l;u*{6UOnd;B2E5RoB>f%mk&>v)rCC5bJ1f~|AdT42G7cC^Id?7@AVYDCAAnmL)Mv`n;!_iRIkk$Yf@&vr4`C7WUHsqf*N2NfzpvzXFFBIHp<>13(IMgu3ut2#+Xj`|;(;xIDqL)TRnm24pDugJb-&71)~>F+$4<Keqa57ax6Yo2#8p3L~Q0k?cZG-ViS(6avZq8{Eq4F<H69G#tl@(Ca5z*fM}l3EYH1RkzE3o8i0PZ?0>(D18arz~7i-C+jZEhF*0*zPPV-aLmbA>r7S$?i75D(_{O=pj!btOG|eV0b*Ob!wq${yH~E&GN8uyfK4jQ|d){-gg*fl9fM;Jlrb__~ZF`WP{`fIw#dAF%AmMYq4YENh=6h<l3P7h>$ycfZ?nQ9{kVy(}M_X$7RvIydSdeP#w)KYa`iSYPj4EXjb(I74C>wM<ZHFzo{TsCeK<g|66uGNjIltW?qz8UBSL&bwx*%v+3>d!-N>^Q4CH~!qL9N%gXY7%w##GQaZC`1kBUbn0lc-@w+#WZSLqj4w1Uy$+MIT{fTn*Gb0rHmuWg>5Q0s^7;h!mFYBR69|ruARGxk!BM272KV^g205?-F(Y{YI@)eVCn<M9^Th?7Cu&UcK^UP55iLEIkajU5FsDjM<fI&0}#uex>pf4ziu$S2)j0`LpT&(eg4bKpmzL_3XUUsK^TNs3z6GAINjwRu}TGFsteu4C!rdTE>SdlJQ0r_wtdK@!sNEMiZfY`|G!)a<u2*3n5-q^onJ)hkYJV&ZK)1VR}Xz(6B1lAuqk2ej?KqVYwMQYpiM*8sdZ?c_EaYf94pT@t1EFodJ)&rKsTgbIKX!z-`<EELQ7&d>d1f#k(RW{nsLv+`K$H{aXWpw_~Qi^52h`Y`Qa**6Ku?+C}!q9WyR;mC!X~3%549A}ED;l!^DZZ)4tOrrd?KES)=XHC9e76WLd;${QF5a?Xg<|8SsfW6Y9ZATp@<mQk8wUT$q59HqmRM`QeD7chw@e;kfTMaRg&jLs;%l63zAa5;#H&d|P2Jd~{XGxpa9<b&&w8LaRkE>iY%Jnx4j6?DAP8Pc`!-j(?hN4Sdt(UfCD~d49V+q}P0|U@oRVTfYCW^~02k~x1Wxenm5^K9uW(}{mJpYPo=Vz|J#edkU?Ms?$&j0<4o6Pw!CZQ4%hK(#dinwYtz?jVt>#K7#Jq>L5EaR42^{HrfJCEW0!Q(!U>tPc?&HFBCdwm9(ji6l4l<XZ?&{HWm}t^BaL2vl$C&=l3j@ADP-%TJ+q#x4zV=g3&O?E;T{rc{6i^I(Ky3x#JQQ(?@clVI?e-mu;Q971rhkp6kJ}3bXBNUE6EcM<=uInKcRw5kWI+HH(?B5*(>DAni~;zpE>{0uG1tg+oIF<8-?yn0MNo(U095e|H2^pOIRLIdWVc%n68(ia&epoHV{CPmy|Ni+o{8SlZO9wL5Zc`MVg#lS2rbiY-r^@=;R@%ig&!^SQUMbwRBYVFS*qYROF6|Rn!Mv^r{fc<V5xAVk$0i}up^&P6QA#W^|dUPxyBr;GS+@CT9N_(pa;HZ^h!t7T+85ewhTuB)%nlNFhhPC5+<~@Za&XwD-W}{90w#Waa8Z92Z$ZSU=5=DVoSdS)lv$f>Ns^}g_9`O>A{SuADDxZ@<jY|IViJWN~JiF_q#7mPZ8&fAn1*HH0M(QAepJ34T96W0<K4CH?<aG?Jo-xtvzVh51&TH#vuMQ77RN1qPk44unU<u9Nx0ZU|g)mdfBt^7Wo(94de-V8Nu^HEMdsQ+f%VM4b5%2`4Avl;6LQJ5_9OtI~}Z7rg5rJI8uqSv0x)O81M2Hab2K)LV=Dd{<iH1O4Uk{VSzKT1nA?hV$e};#05wY8;c{u)Ru&3gAM<j<H>c<k484vEKPjfahtW%@S!7q!m86p#!Ze5C_51-Cj;?xxL9zQ)N$QxmDgj0-RdfYPa`cOB2!qMyH>v8+{>br0R)9P&ZziuY~sq7bfO3VvDIQL^&ItIMBK9hDzxkd2yFyo5DlAakC>wRnYpxeWq3N?tXWxJZdOZ6?jVEL)SLD155<5iDTZuG`Yw65KIV;~<j!NbGu;RSj<VO{2;8L~nmtQ0pYNh#15(?XaEV9d0(9FylJ<3DStuy5&j)Ud9nC%$fYxclaJE!3$)vdWZYsGcxCnjYs0Ze%INPcaf{~q#&>k*e&SF|ZuMkwtx?kR$EBr~K?+q5D?Ohtf_rF(gD%8nKm~@>}2r<OFRshEbA}owR-T9+1iwQd&RuodOgi@YEWkby+D_Q@-X~pD%6VX5XG0(3Ak%00rc%n4ow-|^S3M}VlCf<H9fDdCpj0bCWrPkRm;p4v)fs6w^M#Xs)$QzIixWCt&qe!A?Mp~)WPwl~FulE(DPm|j4eO-5z2HE@SJy1Lv(W-@1Mdpip*-rJ$7KVBS{L2X;&Lh9AMP-~F2i__Ij1iLy`D=co3to}T>Nz%I)2y{t&7)^hg`t^`ocarni;<&wRLqQV$Y80`trLXzjZ~l!vW*)kh`rT<^Ul&t66g$z*xcO~a;fo#HLAUzw#7Nk_k<BEvJBQ1mbDD~+z1tD`CXkr007x}Mt~bbiC_Knp`R)$H@_N_?*!@pvWf8S=hUk!dy|9vLlG`hKrZzE%j(0QQ=tU%k64cYTf%sR@LaWZydc5Z#A^yhL?JX+c1URFE)=JKH#3}jg-KBgj64Z!Ps{2s$)u0KRK#0z%A+ILcE3)fu4nmV?r^2Er4y25)xC`_Dtts(xA}zawVpOUZ?zrKVgqGxiK_~og%YBYrAgxcXlB!XL5$z`|D@CN*^V%3CqSezo_?5pGs11Dkt4#%QB)ld6Si|p%~lgH<sHdQFV*xZmykrvv`L-IX>`??m{~`luo!cDi^L`nbW-!Tq}rBEAIUrtcW4oH39-zMHmN*kMl{r+*B3a+jMK`j&Il;7UwMtssVfMs;|7`-Y%sBf&4mL|qy@t9k?lwryPhS>umNw!6R)Qb<490@A-MPeD<V{Y$iT>8{_zFzl?B*)dxFhGe`WYu1jK!Jn|}4c)kc8lm28Q0vw{TCI(bO&?5uK}&dQXR8)|1}DL!W<3Fd`~9xX5oGHW_#aVcC{#SICo(vcKMRotzLah2q9tbL<qhBaM2Dq{+x|HxyP9F+Ay%WU>E5HG;Sz@Ac+)R?QH>C)e(r~Z<sw-oarnh^Jouc++7#3GRBVH}akXPZVF#ue!Hh-WOVyQIXYcHPzS5axPmx9e12v7vWj+pz_-<k^QI*HwJtF$lo)V(*`%)f+4*mj!j<P{!?j8OD2XmZHKBKnG-oKpXXeN<cGiKr>s9$tiu8$r=d<@(}IIslDpBc%hmnV;+XJnz6fJY<TX5htWW>!+vL@bWuT2C#;@Ls)-xtni+*Vo<xh|cFxz)qb*H)!)|19i}JF%3|ce;!x$BP&jiu(Rw80(P=(KPsQ7D7GqUw-V%N>JFTLTbr#^`X6!+cByD~+B4@3I5mY>!aVJ8m*a=PaUi5#c065yE&yuyZN2p$&81wV}jK!ze!)ZA}GU;0)jx>E+PNjeklQb=0B?X~LzT+phVxDsvpOdWk&16reT1iGsMMhV@&+N6nLE4B+a8JBkqn*0Ox%$H+JN*tButFWo)>+0l&?=6rD-BUPRCVwZZZZYsoV0*yn1(obmU}x5rwL5Vyzh-L#gVl~LnjaT^V8!(9b@ywY=u0Zaf+sA^gcnxX0fUYv5IG&^Qkg;tShb%@gp#e!SbK8vhUUXzCQdVYQW1wv^@$!lYx+d`x&b?I&A(fj5mG(|NENgq+e?LBaZe2u5%?h7Z04d#``+UJa#1ekvjWep&wQ<@9RD-lXtcgb{wtb@Fi?6?5L{G=?KY^{PSG2);W<p$hl}%?HDrBk$E~IL6!kmN6X=j>tUxhM8HiXi*qD7ssl}yN1gcT2JcY=fKQw04S5u1<JSQ%a)4tJ3)Xjn9<wk_=KQT!E7a0{NAm0?8Q2rImuxG~%Q_;M7Mi_Q+>LsPTPQ?!E^65A7x+5#_>L?Fa=7FhxK4-fbc8mOU<^am%3>zOnbzwO$a~vDX6>5W}e-Os?E2T^_rIcj<)M<w40!-cknE{dkGu^NTCnys#)?w2@3>z02)erqu_$|MkG)}R~CTQ{rtvd5#4qXy{)wsxAjhI0p(vTZ!7(FJlIJ8>k?ZnQLur!MqLLV8T+EkDxQqg%I(GTy{8xo61G@Uz%lVzCB2#G1hY79k!+Mt*ZkGiCPi7H5fQ7sP<<5FT<l&+><KI7@KFO{^XH+D|^Q5^#6(#<2-*bc;+w0ZnEd}Mwq!&wmudPvPEF+q)3(L%<Ca}pFVI2H~L!hr)QgokHM(~7<(iPw!9*DK#~u2>W8^-g84k;`e?dXLX5EOe>N2t79B>c&M?Rqa$YF<1YfiHaF>w#{L*U@cw;0~sFwu-wvw2{oZY1*yOa{sak%VjLKb6(pc=3gSS(fv_d+l1LdMRK)p)s{cfBS)U>{-FfSb>#UUYt`ypp`xG*9Vp*h7lw*&3Uxqr5jSfdun6Ma0AfW<}LQtRxc7Z{J1q_Kn4KrY1A%h7Na6myOY7Yxyq8B1ea6#rYFASzaM6!tfj>AO~HabLv=)k~;2=l;D{5&vhW`PSIeBkn743oypYKJIoX74L1KXFDTGYul>0~QPn3=n_=0vrwjSTIC@U=Top2tELF_yz(5Ls&2vU_k?h4ImgGVS#(KW_7AHI5o$8Jw(Bs2dWT}^uM1SWlWr!iW2FrskMlbl^1jFk!Xy}qW+W@rX(1aZW=ODy1wZot*j?ATt7X?QV0RPjM7)%drh@1RT??wcw>z-YQhvnXXlb)sS-oRDWPy@n<W`W_*IJeYF*7;#3EnOH-E_8&mQ5=t%)Yf(}>4UROznGOC#fy{}>{hEM*ntrOQI3p2?a|Um_0*Wi&%a#v6(n?byLylzZ<&_9Vj`4xPHuqgJucP|i6K*=Z<M#2FD+H|1!(1?oURLIYpzfms5cz!7vDH6}<V6dqH*&)&z*%_vpAr9@=>DUo8Zl7EHB@aD!NtWOLTeS}CzuLnB02^Fb6F^tDU!CB~aq9RilzP&Q4<T59b+24`q;SXA@He{HHT4i(&KgAML#TTwFFRwQ1<4YnTr**>m$8n&$SxonlcMOrBDQNkO5OFwjzDh_ke=?BG3EQ)fs!|p-{9l8rpWudMpUN}Rn3^e5Q&@2+reu9eil0o-4~`Je#3k|F6kPMv<?LKL%2`ZQX=mhbHX*KMHZzV3{gH9KQ@FB<a%(f<a7xw3yc;RiW~VWSOwO6RVj_=J%2Rrb(~)xyiz<#dCY~v+rbVwhwdCTK7gMVDbD;I*&8bZviux*ZD)B@}oH@~q|C*#RGY*czn%!LymM2^+L}dD)k@HS%a*F*@hNtDO`|DRPW|8w`$}=^!rMU5=Vi6iWQe{dNeHcX<8Xd7In#QJByfbIh@+({pc|r<H@n3b6O$8l8wbF+)ZA;|ZR8kq5)m{b~MyK&%1IaLBn7N&(jTJXfsf=3txa9J<=R`tejxd#o=prsEq8Ra4^n0Qt7u95SmBH~e-$`tpMVU)T6v-(^qDOe{qF_BMOKq&n88uw*8Bbbl>CY3amRY<=Ef1;3Q|~0JgGT1M$RJPc!>Cg<EVWKnqjfSg)^pCZBeis9WpgoItHEGvzSEyt)K_bL)Rm){snAf#pJ6(Ru2KJEBh;$XNF+ufwm+9P+TzU79359gi0I2Vupo68l_=3KJgMV7oM`_d<PlFN4RV<<o|rnJP-1sEb%7o?D{3TK9@ntQniV(JrY06rcBxcU&FFce@ziS_`G_`i{IH3Bx^c8EzIqwO6UUgOE~;{PD5f#eS#=rKtBJ9vExykGy<H<3iYWF(5|dJ8Omy5LzW%bjf^TIOQi{z>ELntZlcb0QV@kXrr;(RZiD8U|QkEwgh33~v{ul;TWJRAuf=qQytB==WK6UtVDUnp4SgX86MLSHDX~ZNO#iXIg$rs7APMy{*I+6ctbfv|^(1#<!zIrm|Gi<d(w#Wq&Hbn9u@=HWkuH`5<nj5CS#=R;<)!|TP?#M)a9xXY=VPqRWMGxve>|`%aMuH{YA{_CE&deCEi}*h#s$_(OyT?@as<0I<S?NP|s4h=pzR6{#Mbk=Zo?>#bG?M==qg}*M{2@^YncS+Fbz#SdWGbkNh8xL~A!&=LaYWdu2#%$vtsGUvaH^{zwiQA5^b%*LjL&M^jmttVwVmb6`cupz^Ki=Q>ryX?nORhExQxAL&B{7QAt@U*!g+WP3X4{#RP1f7y&F&fvt<Dg6bi%PkRl0Ml*j=D1kDmj3q|9Q91f+xAOsCG02m@55zS0t01yO#KohWCo?)}jwv7AN{~Ifg)Q}=77ntHb;L-pKgQ}b%|IyB}qUXM*x+)kNPYcL;I)~dTg67PiLNWv+oXR~r0^Vs{+2~Ya%lC8f1h4ih%)u5}jqMuI1gr6ve;!Y}z*miUykfI2ZzYcfUz@#(>cQCOF~ExW&SblVV%#pP+mElH{7W-z#|KDb<fn;P^Y&1gon{PVJI3;sUMn{hMwgxfng6J0%%L7t^07pV)kCsnZi-~p=Ek5DlPe4}ds<kInk%f^mKGWT%Q74eMomuU%V&M+oX~62;>DsYdl1|ZUha|#20~<D;n>8;F5b~>U+74rVfi&FUAb;c;{~<1Bc~}tDz;X#MOk_-)!O%}MsoI3L@t9)wid|{hXO_}X;u&2MP;7wXwpqSfd|cJ;O-vT83{f4Vw(zWZlkcVX(^?27)nISUaqb3iAvs13No={3V|+i!g4|!vI$V_Wwl^FheY~!K{e-2elZ`bSUFpYe9jqfS}V*$NNcwsC(Gl4kg_sM@SRHDqc9$s7pqz9H0%L=*o7B=*gW9L>?|!M(VC|SM%JqsyKFqhia(Dm)vLWANOJV?ut0x?G{`~nSUEMC{M1uO*kxv{W@t^2;AJ5(S!^rszn|F`9VK)VykTdk<+5tub>0iNRuxCw#Vv0qyMe_;Yb5}lvGiZQOME&iLm}R7iA$@*9Y=bCHJ<0$X=i%%5-yDr01}QMtZyArX$T;Jv{06;Gu^m@PJUNaNn}X4XT~tvM?)|Ufa4UJ&_}e_MCiI|yC%t-s)cE<*i>V*v|b^AIk~*2_xEFT#I*$F(bB0OMvxN|q!XWV3L@oGWC3y=p+@hlVwnQC^#D}+@=gLZ&Qc5Ge{XIubhsb5E`h!>&&mHjFtd2gKdY#W>kg7(HT?AMfI8y0r#%R%!w0|tmJb_R+L~_YfbxpleJBbKy#@e5_8naCus9!I6#L=&xWN0Tq_*TZBOa2WgHDODWvWJNSE`jQ{f}Lb?GJC##b+p(F~!-7rdf<Z;&v*8eU9hHZJSlAXF_T&WwYhl<fEUVOZC1RCvUe=oQd!VlCb{<8#&4SwBVSK%03nCd0ib^+oo;6OQN74!1-!FF4W^tQ<=Mm(~>8d(=9q)A4JB7zcX*h)R#Aqx~qE%WKCloSW|YC`hTDydH*(<I%k+E?!h1pTOFFcDOQh~l5#7~S!Zh5w|A&;6K`F#djNi^7j%D`H*Sn%gKem_{C^t8AD08X$rD(P)RNvOkcMtAPi1lgyc980aQu?2;fGu;a9v)tsMAUdxY^*e^I6-v>E|6V0i4rEl0IeoAgwb_TJ@b`O>+>zB6U&u%dyw){nt}D|6;MOXgzc6_gz&cD*QxrcYM~+B~N=<gX;A}yN)+x@s7AppmcdYsRQDSr&e186HrUJFPlOjgO)}PjYs*dBe2JYR+?KLgG8+fCCV8rsE+da;OE(p1YoX6BVYNUdy5G;r5!z-EX}SIe;afZGhcFlsNjgX%SVhFeuzOb#t^tw1VoBnF0DfS;oDse^?$4XH!8H6s9O68uLL(6t0Wm&9<XvS^+8F2YPzOWpwO}U!(jhTx5e&EFn%6rIxS`~yTr14ygeV#MuYG_3#^q*OBOyZcVy>Q^uv0Z-<~skL_QH32tpAHnaaQTKRfqH^EtlF=VYagP*;Gz(?-zu<M3##92LSZ7p=UTgppxxWYRIN?ps=PH>S2(FH$tct4{1ZfwPbl@$7yDfz7cRDE)J!zZ;=?9~i*_67`{S0^|aGh=6C)!?OXySyZO#ZkB)ogCm|&TpubW3jrJo*cSZ%4HB*(yFCStj6CrOm;^n=I3{6=IZbb+;k{<^qW#<7Fesp-394X>{=fVpqxdpXaf{E#Hu9=KX$6o<J15V-?Bpx+FJk)(1^*3ev9*EoPn?%1BY>Eb7W#SVE2qXOga3OaDC0T_TpImZtX{G#@0an4rb_G1*`4S(Ti012V4w$hcd6qePwf8x5shys^T>HasZ6U`mv$VOS;Qr-a}K1?0j8_gVH=pPu7Rv!-XR7kSZcth27@cS1F(-<S{Vsxge{BJVH=Q2|Al(4-`OhS+@ceeR3EFX1e$77@p;D0Eq+L&9DA0*L(rZ+_*D{f^as_A<PXvc&}1jGvgYZRzQ&5uX319*1`fk}t_xd|Re;&BNgVI^7Ywkw#4S)7TsP@s185Vp$uV8dOOn>^i*(Qr=h5W?%o6BJ?c!@-^{}l4MCiiAd74>tE;)oZBD}s~|780ms9cthQKRK+GWIXL%^AR2S^A}vMI)mrNOA6+zGIo6dKMtDp$?~7`C{IZ2$)uR<{{*U@~H%BL<HGdf&hQi$(e;b<-$~?sk0}lCEiy@S}!o)x<a;`N%ShAO9ERTz|pIHYTmgveQg`uTO8t-%WO%2S*kGEmiN9zwa5b{FODsoAvWF{?OfJf!@09O9&(_kw5b^x3}JTZE;7+(rrK{2#C5Hq7co@=`a__r=p<^Z0z+B0us3$;qz(e~&VQ&U4sSkV{l1jC$X*A)A3Bz^9PT-t@_x6<0v^BK8|6fjDdeECGNXL=NroBie@=K0fScPW?evVSv~GxEcKB&1WJ!H3<`QkHEE8d}XR5><h_IDYmgx%ZA@{QU0HKCBTEbI={p=99Gqy&P`@YM#7*0?a@JP<@yowrii6@w*EBn)Z@sX4#>J>vQB^gA?ht@kua+rO)>Ei{-k)LonO!V-0cDgctkMMZu)BBdI^^%OKYH^8qS`WubwB^dVLPDI3vz*W)eXnI+uQ(&!qc)P3`MB}P%4`O$>oVlRuAI!dFq`8{q#&$9ihc=XMu;j@*wf46?fUcpG@X$2^F3gu(E;%<c}A(?(I0~v|7LJ1S)G%5&dxiiK;bLv!Ym$A>6ry;x*TxUC)d$0yQP|8xp-e1&7nVN^RjhZ>y>^RZ9;o}+#U{fM*RP<-5)5b<V8jZ<{hIB2uJ!`bd68lV=H82Uz|H<Cgl-7_q~l!=R9%c;l+nPd=L=Wv_@E!Sc;*J6dKPQo;fs`jo$UFKMy2I6|<VK{JW&5M##VE@HA2~3Rf|`u{mjCK8um36zFp!rDyI^`lB85rnj8upHpM8fe^H(8Kfl}EW=?CfP_<6$84-s)ch1Et#So2ImE&=wI1vdz_3MLDl*4kkK&9mkl*t>@-B9oV5rT09!b^5gD~V=cukL<Ag7+|(RR6FlpQwUrRq#OZS?C0Xul`(30t&1lAdV6!>lTWE3@K8{QhY0Cjj%r6z*GEzI%(*4&pPfn9zS&m?J$AteN#zspz1X_QsM8-Jo>%j=c^Wn=#&-(jY9B>1Q7FMosx%yu`9{X%qV7E^S*#065Xyx||W*8_AnF(G32ot>O&2C<5h5ZqZtTTgBc?tQKu$Kb^^z;gqF?I}oCy69gDCBwT|Z6@MSz0(bsQDH8idGK@w7ImxYYR;cS0E>hWlrf!CVtF{rp#*Ynzz?T_`a5+n?Opc&W={9dS)ig2o{d2Ed1Ujww81^Kbwxq!&W_WS?QLG-U7Fm5<H+B|)-0BS2rJG=7&1H*t8$oCN>WZbFh#}obpi2=6WtiZ5NhQTMYSRLoZvzU8I-NzsIeagJoub{#-cx6+oV}#>uYTat2`pccq(rR$<jXT(qPg`>D`=>5$3<U@v8ewidD{^V){~U+-eP~(86q7o*bF!zc-=S|B5&2~Xv!?+xGuU&3hblMsxQC^Ep1<6nwv(0Z^?>WzJn}UN#N#@s8XZ&=z)mA16?+RZla~_B9hRB>_is4-WS|4XO_5Y+=aXv<|_7#DWM8G=xC~|T+Dq=nRDBBvw_za3@ZqC>bGB6)=nwf+z@jb<XR;SVYlJ*G#BpNR$=7$<}$o%9t?`uGmZH!)KM6Iop4p+e2l5b;HVwo1i79<Rrneg`L_f&ZaFxGv<n8J3Az9R*~Nr=W4Z%V635%=pHB{)s&14&ckxMdVP`1PO?XByHt0`_=|(9*FNMgZ1T)J1G{hnH<+0xxg{`IxB<>sqk0CKi<&^Y?l~XDuuXHYSgh<#_ok#(hN0g?U(mUCE!IL2$QZ<oh<Ua`m{VJ^OLCZ+B<da=T_tXn&K$KQdVrReAF0p@g#fo)o!n3pCznnS#v+<Dxm%1T{kDXbtCo-Zi@nC_8vtY=AGN7{DdnQ$j?LPU6UuV1T=)2(8j6q*t$B3cyIlfN$$Ca4`x<q1EwY~Z3KJPXCZ>6%7Mc3Sgxj#d!Bd^wlj4tMQ)ItTdS08<!^bPhT0#YQPKnEH@M_>R5QacYN5_&Rh096RHx(v1bnNITrN|G}JN6oP*U1Mqrt0v2DPnmoJEM7V_3f5C_2rOr%f+-^7R$;7FoVkYJ5vYWD>;NBQ8X5dQ@%S8tBgj=UogU7By8JxEh27AA80z&3{`n|qWTmFeAjjV^w;iDS!@i{fmz&m%_JL_sI!Uu#Obs!pI{~e83VeF6-~h42^SQmkDp`lB9%M|fwA9Uu(fEHaw3jzWFW!^W6b+b~CJ|s{@*>))_4v8zGC@W&3QP=e7cuHyb8q?XDG^)j6KH?7><A<ocI2%^iLyUR*)_m10jS1-EpVWg+DyiOyEyz9KD?O)zW?%O)h&c$F`&hq!u9)pnfh4%#|ldw7{n{RjA!++eru7khXl~%zJ#(ufj;N)X+iM!eyGFWx=X}*Kg-8ErV-`$wl?I~aS2hnR);}f*rz*6^KXX3DUuk!lT$KdGQ3+YazvN-Yc?%@NY<O4J*PMR_O5{rO9>(CBP~}6!gmqx-_PJYbh=>a_?ZTZ_ig=Yl+Jp0VV73o)R{lIe-FRW0ZLayE4unMR{;zzXH{^&UvE8iwo*yny}oV_*B1;zu^(zux14C;|C^M@%irVe%{(bu@)!Q?A*PFi^jz_-<RPX;U}I)Lwwv|CVd#g$xmV}iWa9c%d>imD$xGfu^yb!5xA{Lfvw*%DUuy4)_zKGmm3y|NS4Huu3D2<Mo-)9suK+f*(6#}AD(AeaE9N+Zdkb!UeT;y?Z=>I)3!LKR9E>H%pTR&j2fh**Kk8R0p7g-s8uhDde@!;IY$H7a603&M&p2iwnUpF6p&_<zq>a8v-LeMm*tQ<cs;h?zv%ivbrr39{M%~>&x7?0m3bD**6AhKWGm|RdD1_lu#=jQ_0=^Ldf&xbbQGqd9&ekYT)dWqNgklyGzF{xs1w2z6K|rIomNvZs)DOO@KKP1B1$3^Y5I7?}F0DjQAT-iMcp3)XtqNM^mtL4a=ht%jV<>aUYCxc{D<cK)%)23Akuy%}d>NjGJirTdZ}tFyGd<(wD3Izj3a2unqkoM8u%~0b^_T%g|0^e=!`=m85y&$y#|KbdPF+Pgal;(b!tZU_TW$yKZv<K3aJs)to0%vm*c8%aim&*b7rT2zm^~eT@&RP@pQ;_W^JF&y?;^1rcFNWQ4ElqFV(EX_2XdWYI)hOqNVFOoVnOr&^4`32IP2X(!SEaM-zNLl(Z43k#dNSB{PRttnGfYiR7iBXV$7Q!Bx}MnmX;_n+{@Pot^a+}0(|*^lW;mo`Wv6ElbhW3pI@(pQm6Y{@}nFf|Fv_q3HzuRV`qW5I#$}76T!!&#+aosoYh7#=rt{!&Uj#h-0#fciL6q1wn~1zd$RDd_GmJ1%zC4~&7TsYwpd#cXi}f?5_x70i6*limal3O@)I!&_jScc7c>65m=3j*<Z&GP22OIwr+u^?)=2EaYWK9|PFK*>F5#=|Zc+KH)QgMVSE2=MCUJW<a-w~#U|my&S!#pLElZ)vqR1bAV4Q_u_1LwiWIg~HZDP|{@0%6{zK6kArXcnDL?kTTS3<06EP!&&1ZhD1MJqO77zE6jX7MMvn?w)?p<2YM$@(>8@QInoEJ3KjJD<%x2rTk2D*$V>*BH08+ZF!B61iB338yu|T*MUYhf*)u!urw&c%kFNvV+CYBU>F5^l(tY4a!*!^<(?7to+c&(ljy+-?hPdtMzUb>1;8945(5`Y^eD6c=p(PGtFI#LSHg)@_%!scm}1m%G5$nWt_yLnfg5zS)bRGIE79fP!c1J5>oOnI;HF45g7i^GV-$ctj^OJ);*vc&BxSZX$75Dq1Ai~3h%vhxlp8kTwm0Fq3%f8wFXf7@vY;jqBDPCA9}hclpadPmE<k`gCxZxSNd_o!1~^UmI7A?66|yEFHG)9FI<6OMdIPMhYJCT%HZ+joG2PEKmmsuZ}mr(w0IEX_ar5yP(Dr^?gUpo{;8QJbx&)_BvN||y3NPI(;B=Jr%v-lFQr;PeQ-Mq*n`WBk4A~3&XUSF>+k8K*;D_$rOZ_Y?rli7U;nSgB$T`5W`SeX?TLD6rN>iJZz+FB_dG&V2CKmlKrp;VA;%5OK!l+Pn(dg0PK;|``DeOph~|VN^qGE(QlZ0#_B^T<?@E-YoCgF8_tzdiUIZ1rPm<G5&9_s2PNmD4@`;Rh$l`Z^9joEq6*Wq-c@cJ{R0BE8JHsnbuWX+V+-O>~o_wBRTN>LLBbDBNB)vY4M9zW<&Y>lJWkYoFyTQHNb!s|d%$X=@eiE3mk(mM=8s1>^=$(YY=8C8?>LH^bL>ZTZu5*s<WDqq}2g@N-%0?}S880gpBqN0DNePmSt%@FRV2<qgHRA@_L?4Lai$8*qe_?znJE@RYN}qJnc&np6EvJ$up}#^B-&eZ5_6tv{7eYyexKk<x%c%UL*A6t4k!%;Vm(jJ%r2X7QW0yNrYn8n6<bNbi|B==?PeKBoGDR^M=6>61+!u4&$JPPWFnk8uIb`SWWpn21Gq%7Q;Tw)|{$Nl|1*8sHs-&s|oib(ex}m|Af9*2RluAHUh9$v<OB`9P*yo7A33Y1CLt%D+W8KJ?Svw=4U8i{1&=p4cOu2>+g4-*F2iXC04?k2CZIT4|!01@rLt~1x;GwKRV`_6o{g=<XZi2kdc!L4-bX0zPa3-|IUgsI)o0MD9WmtPoQi;CdzLHk46-Ioha($BBKOw?s4-|q`RpP=~6#R@nN9r0mb{0E4=1zmrC6!P;)x)9FT5BTxX>qUFCRf~_$d!h;#i$IyJ0eP1Ch*UeciJEVi<|pQ?P@GYX4R(A|5}`iZxV9K-_e$Un83a|>9t7{BbHS_4PYJP3Pe~#w<0MHq)aUA=%C%o9dBqz=sCA*2Dje^XHR-mN!gds@(Y7;b-|66Rl+wFtA@kI7zXk2Z@?_N=%v{WS|hl@|BZO6G%t4t95?{?`)q3fYXEBipFgUIN+hSBXEyQRgE;X#rYJN##A=8{M7I;tu_@tbmb8}91~yE^J6Pj6OdcP-F>XbuCTQhU%=l5}n35{if~#738QG>$Gh>vMncze(9F->_#fKY$RJmhwYlbE4z4Ae?Q>8DB;+F-Rs;g7N!-ZUviT+zmJ?GKZkjGgyrU+F~&0^7iGHZ!>lyFjF(Z4_M#DJxTYpUAlR8~94oc4#Oti*O29mHjc?vR;gCZ1&zr<6^5O}0L^)8|k{J~jSxQlbk<L<SnJWXy9O(mqVFyamyP3<ZsTm@28nYLSVB9F@hKXcHr(R7W<(wEyjerannQnm>0Wq+UemsJu)y-J)Tc7DZ$@d$+s9Uh@!Vr?8YCoesU$(xuW`Cd>(A!1-#T%7ce03rp@;N=9nb)u@<JBkhP@b85sU1*KZmS=mS^LTZwV$~xT_Zp?&`LY3Q5(^3pNBr(gmSA5uqdQEeYyUvwQjT5DGtTjTWC~BR8g>Ht4)GgcMdC~~eHz{(}W@vV=61gJ`p>k0}rnHNRQ!*V<(3^f0EV=cpJ_a%svvf2S6N1&Kq7uD6f^z}_QHDsR7^No%(x6PrVwgdM7y^}1WJE*)2_z5^NkKtDk`9B%aUbl^ROoco+hXk#B%;2<jB$`lIZ-S#I5j-lZ`%L`6x<FvFPm0o%{MnzSKrRa^LK{bBL51YplT4iB3PIL38Xk^9K|n!wT53-Ij~=sotmc6gbUoFKll0not!Ztdgxei^P2gRKUcRJ?${)ZDJAPMo0ZQKom9vzAcGh98uvD}TAN1H>bk9#SQ!SrEJW0C&>05KqGk7YJ{s)(o%*H)K>2qDnWUxqHunV%)nf~&!idyvrF3W;NIb$kq-z^6kD=_@25zI$LYw<(;&2)LU*boT6O3Y$UVYZ5Jx~2#AY5e%=-;g72rYG+8?Un-K=JTQcXaz|0i!u-O{?KD2T`{U9on$-p4p=KOu{QeU*w{;lYF0X_t{qof#x=Nb&sg0vXAuz1yKGOH)BWS0A#UJfcoI!g9pW2b?HWt2bfx>cl(fWrj%JanDI*Yp>Dp!RfM|$P+AD)I@mlA1dzGYPANGbg&$(<?%GU;6}$R7gnFEoRQxO&a777#heHw}ug!z4G(TC<e=b#i%#o~~C-ZXydNIlny25ykvAGXqGy<+%Jo`$rS`c!GwhZ2OI(aF^phhAlbK|*)GV1+b&xpFi?I#00Xl^AlbOep<)Vsba!vk`+h%gV-^U_Z%fd}xymkb|jZADIEkzsoK>wFfK<rvh#?2nW<76mX0c_!?qbqDh1s5etJ+LAF$ON|FW2xLjOx=_FgW`B`E&L?nMr2EX3kg{g9c3|!T8)hMi@Ls)3#sC3l+AD??zjB!<kqDbA%=`77*{V;ppQ&~y06Bz~bN+NgWLh6Dlf0P%yl8Vhc_c2dp(LK0y<C^CTmrB;U|)H0ZF9O1pne9zpvsV7YZ(7Pg$Ys%q%g@K1ts=j^IZCR35S|ts@;TZLP3B)-wcOjUfeX~3_M#+WPDN!M-pxqz<|6z27HU_$IG(^5U{1~d?cGUQQ6?;l*80&z!aLkyDzwP8hs}75OZT}nJ%cS5LmwU1A)L?h{;Z7quct*RRyW0g<E{g5eLDD#0&g6pp9XE0Mg_vIR7zO!md3F`;He=QDj^><m|DI;L{t<>?RF^hd%Y=Q+vxl9&pQ+0YtBOR$c&>fvXl?ORrpNwz?63j37>!d=|qdLyyBQS_`8-WRlhUbQM#g^3pQ_prws1Yjc2fkfcsX&`)*|K#j{y$R7cn3kDr-x|v8d$g5Ml5rz#b-Lh0K)07ppEPMrIX$8UjtdckLgUz+jN0eCoCYI2`d9TwMVE7NYwtkm6>u7o_aNWUn93$lbPn>*i9xtUQ6IctPd61Lv66D9SR*YX{*AqM;oI+3s0O1|J_ImH9^U@=4BwpAgFFT3cq`T_qix4q91i_#u=JVm%e4@496{MW!8`ftYW%Hu|Ybpx>YOH-V4j{2)`ms1kU+lRB9*clrmZ<`uYS=oYa30JLsUJ<J)HJG}e>K+Mv$D2nnvA?yi*#oy!8x1?l*39$PMBz8CtVlEbgNTH&`9AQ&3!l-VWtCXS<91NL~({7|Dj}9HG4C8(xgzWD86=Mzbs&tO%_)x2pmI6hYL8PS6NFiO!#ou7)$1NnK+91XuAVHJNo7;Z5W3y79=2ba+YtFwV<A=6B%EYBy%n4N8*(c9RX<DZ_t@jVS_TEVF7V*6<`yO0kUp}p=}<dIo#JYCr-eWD&76g&Bs*#_92-%onfy)G36PU;KuVYu>sUW0M^}ECGfK7*zcqQ!%+0AOiohLgJMLekt#MN$%+t2PH0fkL^c^5UI;<}Q~*@~%dX>-__*PF@3o`8`B9zQ-?Be;)weFao6)`NZ0zayDY}f~@9zFw<W$tBoOb-bE<Y+CE2gGCZ~nBK`<=ghZr=~l4;He7ij`3=&!`#{sWOXl`B;3#`(|?0Wm@JnITVY<e_L({DlV|whPX*hX0XA5D4-x@mH~zWMssbYhHd(wP15N|yYXN?&M`IB(O<dW{sw+w|LBPLio1$=VZ7-yKh<5G=2hU(&@!M)>sX+s@u(%39wUGun3~FgiD@IkL>?NE#DoAqHBzBA8It_SSRz^N^5I;(H*>i4XeO;oCF=LiuAc#%N={QJ!XhlAxG1VB0=XIpG?_pXsl%g!0xXn?B!WSTngr1>7w5u)s!)T?)Aoa^He!+UJzrE$tkq>de($FayB=clOKkpc<nBh~_sboE)~G_w&?G4;qyqvOgdtIq133(YkkaTLa$q<~V<ZDZh!Kd0Aw@()0uc#BBuJ7Zg$}<<U{Bvje{`8hrG2$XIWB~-D}9;K7tCEY7SesvmGTM_<8EezeeOxoeS-9er-2utTUHBarcx?@VAI?8ET1$Ntf`U}>!U*GZ%n*NtobLbaJ7jVnq9rb0(S4e*ERQeCbauWZ!f`bMX@x`SlAg=cVg6r^fVvIzTynt3Xo%q4OC+eS7l{Ci$LcV7;O&-e3#-Wx;G8k=~pW^59Iic2~P{0hM3Rp$QGIo>949$8eNU!m265rKxaHy=aSB79$N8;z%w)rcTeu{HMRhlT>8LcoLkAyEF9HvP_O~Cnh(PfDMC#=vY>fz5;aH)CSos+iS*1y$ccMo8kT<SI1_@Gdg9qhj3uF{fxJqD_S{wk^1>(b4SdeiCuAAK9~nxLhg&Aib8h64Zj`Dew32?RdTj9%j^ZGVbZ9^ZszwvkG^_=8`=8%`^kg~Mb2U0HSbRH3o!rW&s8s5ufVdEM^KsTd1yma!7D)@DvpO=Q#zELIOvZ8{j!TIMeQClTjD#k-Usx)NJFPN3EyaX47zp&nwubu=50m?yp48zTV$h%A=cUyzxra@+J`F^nAzB3t_k4F^0MWfvmcfWr0nt!@62iH`m4g1-O}{odv~g|;TxCxjqWE%%R>S{>*Qbb|NjGYvoL3ZzaN{gT<tVw}xW7*@^=u?hg^*)O^^-HO-r-2y;h>U-GdX1N38eFXc<|7@5}okrF2Qgw$)%j8#(kU!n*oGKs5dK~Squ|$gI!qZQWHoD_Qc(5w=^@KrFu!NUJr}r`H(c9+VWtdvVxV6icCVn)A9Jgb^^0!$RZ$bOP~|mNX*OhY}g|G{PHlmgsO?mCicb^vgc`|1mf9Y_eO7{Alutg*NOpb<g&TESocFq+@#FSTa{Pq)$<10+#41xg59%1{rYcx4r?xy&w3tUKL%+1bwf!?v9SVMHwc$j$nw}7FFOT9L_oUXVQW&XutzOgTwxxmA;Gk*fHq4ow6cIDi@Xv7hHAdHJO93+3QQR>)6hjaszztL0$$PR4kfx9n0#uVGD9kh1{v<1I}SgMN$Ge}O`35G;ZAZt%vd-_*nFfux?&9^0d1fu(vhEN5OoW{T+e2?{RuU}a^VUfWu)#7_@bhWs8MQzg-6OMyY3K2kXEfFy+0a7KN<m>g|upB0To_YgPGWE^63zhE8iSaq&_rVJtF5f3;FF`R$52XugNceGRz;jN{OTK9cYmiom6GhA4gRXB65kHoQ}5nU;l`9mm?mky8wTM&7WV*sE<^XhlO*_<Zm}z06%C0qY}%$%xSK~t5*9Cni+<YbA@DW*3lexv~;^YS6iSFw&(n)y-WinPHSYcWLh+41lE{0?J>d-Ii&W1py``}_=0P2KZy+?4n*q<;lC`72|8;6p3tC|)r@|iuA5s9n4b%YAh^<>KONF$(GInAd(t^Z75CNz<^~OVc%I1(y3iZ7tnI7n51vX#Tr6h`s5Mn~$%s71pqOOk@LX^F`v;A+ht!Rq1_}x`awlyMLGJ_zaVg}=0z}%7QEB3vMWkDaWORqJVQ=6U4laZ3*~Au{T8{cI#jJ#dGlrh{3^v=`f3Dz}j;7}3*lG~N#=mRyp9Z0J-`_YsiUo@~PGtB2x`ziPvcyo@C@iE~VVN)Mazol#9Kcsp*B&K2G@vuDnoX7o!s`K)=0Ov-3hxR*2*Jz578*0T(^!>g0O6QGau<A(FjT0&=nvrM(3k=viZ37mQ5$RH*8vB5tvNdB^f|lvTz-OYS^)8eZ6oM7d{LT9&|@_bE(ntk$fu{!6CI?5PF#tNiENQdg@&cDxlcmQAeq1<Ka-t!PDtviwgq<TLeS4Eq&}*|8?6c<?U37m>Po!c7Y~1X0uv$_#j7l#Fy>hRD^41;q-?sCl9fd8mZ0zl8t6R$_HA)sxK0_xphzqvT0iH-cP9z3#YOW68VPJPswEzn(K-=LD7b{m#f1!JjsFvm2`h28d1u34F9wDWxdtm23E3|Qr4hq<Da9$`RrkF9SA@DbOY<154(QBxRkVjz{dy&-oHL#t&{Wa9eZX`;_<&layHHxHR&{@xNJA03r;S&1erlU3a{;z@v2a7w4h!&BUC$DXDG=&FuSsZW=n^@{n}ZQGmtuQppBnqfX_u{JY;i<(89GGuMAnj|gCepH0#U&-(v#I;7_1xz%eXg#*eiy`YLG{Q|Le>Dl1dlQYE@UB)}SCEyr(;Ug&h2z0~i74W@U^y=JZ47f<(Jb$%<x2k<Vs1g|Nv!b2YCqLmmp_7{VeaFMY3vqCf~#g8=3%jVZvA)dNDn6##&cEPkR|J@3vJDV(zXfWcy<NG2mqx89EFcNGOeHkbj10Ehs40A1H<2<-u#BwA{F*vanmq$Z<K8k_=roX3SYO^lh3%RbMu@AJG6Cut9ceb?oA)Sk~ho_j)EB#WR81w)eyX&&FFnWDz|)_X&Qtv?LAE<M>$8`1AXr_J6`bdI~{8l^=d^bHWO0X7VzKDD)If~i2wU}51C6IQOU)@(W}V1NbOycQF-N|93P4<iBt0gU`4d^7~&-oZK!mq+a4Bp?Mh3hkF)p7DvKr?%3}GFhO;FiKw<tDRe^e|DiR7dTxkm-qNlSSUEn&!dxw_g^NX;3&G=fIu1!4h=%dmYL1O$ugR$BFku$Xrs}-&N-I{@(RsC`BNAZ?m-==xRwSkVQ@qUNw*;&MAQY*W~X&Wds7P15M5b)Jgn_Iv?j3@$anJLpxUXF+TSeEPnZI@M{8*8EjcQgLO0J^t4emZnw44<Tgz7UAM%fH#a6EVzO`^L;FwCB_6IJdH2=K+5dG$d5My!8Rc0zpP2Jk+9s8w{WMyS3{)v$3ON%=_ZDw5M>H!ht^R#HCZ{=F)za;GeYNZHL;VK5UN{<uG+$>|AR{iPuC;qCM3R3S)TQA-HVt+_ZWFOnefH(qw)rlV*%dJ(Xf5#H4vVAT$qDUrb%aWVKBhG$RR!-H*o8!FIjT#nDO8^RNJ#FYc&6lkHkeGfxA55$N{=K&}1BI)oBP)AGl7brP6EP4RAQA_J5^*RR$>7-D14BU~if9rLV>%8+c#bIJh{y<uh=_<JNs{3*dRs`B9baT8$p-p>ms2c4g}40c%TXa2Gtq<ZcZM=SOTW0cnzxMEGj4I&%pezMRIJ$UeIN)X?tFRsxNwFDDzK(1ae#DTW9sTimq8+@V<fSiC3~fXzX>o8!XUU!5DkVCyQ1WE69D5b9zzuZ-6nKVerPDBY+Vxr2eOhq63(S-1_7cT%`m9spK@J-YH&ko;?&u)fW+f$uo0QS%(myF<wl14d-?RkZ}5TL=>X#2KRmJwoOIwlb!!F*V{H4}e<ZI%OCv%3c`ADt3m$w)I+&MOiQ7x<J0+mVn3?UUUX}wd5@&CBi!p6YgHV##jdaG9H6afdjfWbfuS~XQpp@r@V|5eeZ^`Cyp@zg%^7R6TXpmMBz4JUrj)(;v0rQD8wyJ(GC!|qTCgu;5WlE+hVPwxt-j9fbM3SOvHLI?GgwRRh9}3^J1Y%Q++4-I<;&+Nz;P(Z|q)WDk+k;hn932U;sH7{a>b+2Zk3X80ikg1MA8;w=#;ic1=w6+hF>a=FInu54mS*FjCCD6^IA~f!#XtQ@0U!o>9xMe~@J0{sCxJlc1Ee&t^bb0+xLQSau_U|8w&j<;+OJV#H5FmPK<u<1NLSd0B{LB3dS2SJ+kN7#(88RUA>Fu5bJea`q9q<1kHbmD^{xfy>M};M-&P83O@0xVWXF#TJ>()BI*jHC86Zm5Qy@Xa#@UbDgZ28wcBX?BSKP=!E?8odD_6C3!J0<)T3@1j@W>I~&`3&3qYnjY0z_Wbvd7!Id$7soK;JQPV7XOL;!qWwR<YST^q%Sbgc8><&wg5lpWK*u4wN7qh?jvz$|RC9g(E^yh=QqdbF;47uosEc)MvZH$9>Ya6FO04c1)4Bug^HHh$IF2as>U~HBoANlcfAEd^HjwL!>Cd`sUcOOz5M#)!*e>0Shn|B}med9b)58kvBa$r^0lE3zXIwd_4d#EX;Fq%#vF~8MD<E2}$kz1aY=UCjXAKUdX&K1VR+2K7pA)=(?+Tcl#UYf1EzP?)Sk_hOv^ymm8>dg8ir{Sh~JNNfS4zA8QA;X#KZ3n%l0QUDJ_-TQh~xsjqO&Z$1vK4+rW~95b|`m@Uf|(v9FFao=x1WC7>fw}jFfI(9pZY?dS1V8lR+tg$nv#E7gfKJ4&yrlyxoR|KfqJwT296=?wJ;2jh+&*J<6RKsdV+663$w=Xbvel~d~H&Ap3j~jA<|JfRrFM%WAr}#-B{k&c+|NME5{0y@2{y?NhdSK8JIqr$Q$Wn>M?5+;p4QQHs9<A=M;SebkTOA13aeSs+omlqTIaMaoFt?GUh&$~}l>dl8V@&u_(<4NKgwz-@BQ+GA)Uff(o|?h$(9R?v)QsGyK}{?gX=}`e>T~L_)#(~}1P`%rn-R)FvHqSIEonnoB9&?<7BfwVl8w|a<NGV|+>`f%QlQS~IlrufLta=d=zntpi#`RGM+rnQ;0mzQ=MHKZ;gj}kuGYAjALHe3ptwO0r<?Jp3po!>^B%V0;t~ZNbj%nfA&YFqgcxPV3#i{Sf-y)(G`kf#Fp)=hbwec9XFQ`dsA1z>ApJ~&Mw+TQWQLx31_>E<(P*JBASGw>{V|vw*sJN%=sMv)w>iEBmd2yONBzqZTK(9A3)g%uW4zX)*#cQIkR>@pKyl!*cBlju3rNTe>UZ(PSdoHzWYyB2gEG5q_loqo`0Ye)wHg&8&#3tH@P|LR@UY_9;VM4G>KP)nB`d}%Um47ZTyp~YTKsV*JS-`vd4Y@v_dumKhtlo{1X(YT)?gs7i1X5oU50|Cv!E!`=CpzwgQ&DHeS(~mid2kch5%ho3KY}Y`!yY6i@i(5)z)|?FjF<Bo6R$>W>;7QxyhtQm5Ibo7d8CN71X8>Q50Ge%7a&q(xy;2tZd0i61nia1(To+ZIfCg%Bf+CD`ACKzE;^Ruk6;8r(->;@HUCho<k2C6R2Gh4(X^cbFZ*CM8f;L*<Lo)qZn?uHTT(;rBOL_TD;94z{4zW!zVK{8DVsGWJ^cedgjpVBQqm-h47F3PJet}{1I>>tlr|Zv++}`595~r7fT8S^@xh6Q=BDA`aD0{h-l}weknNa0jL&R5xGk6ZH92U(KCq19qM>eo2LEW&cx&0L`^rRt~1MNUD>q8I9S~JMLuRPQ&&67rN}6X>!_HEN&l2cen~zkeoj@bm5o(dYt`=!x&2SHg~yp8?%GeG3_dSX^!)<@c$?c)==4c2N{{K7ABdlqU}F0jt%cDbQyVntY6c_g!MZ~tvEVBk91t}4*@x2^vf*jNO>Y#CzGWM25<hcQRr*1g>*Qtt$JswDLddzGXELEtRNaY*Rws&h+S7+FO%}ZRaWH(+uXxX7Zx#uJZu{U6=&}7eeedNivDX3V{_=Xt=HK}NNuM(X9@=V;v=hryW<%I(*KJ6zuYOe)ub07#sGrD*QnAp=UjIbOGd3MS238;CC!8x9e%f=w7v34TD;?A6W@+y9dzi{OwlRdVDJX&X;vqI7$5aD%8+E&r@*TtSuY$YJ7S>xcMUdpEwBR_I4z}0<<|i;|L@L<cF8D*S)bSxvsbjUUjvSgTeKNEA)3jge@}7y|V5>aecrJAhv<`=0dkh(Dpwo(mwk=(Xo=76g=Oh2joaAt**f<IiU0*BO$fz@I@p{)ga=EL3{e++VMut%?%+GppvEuC2hR!m=$RAqHLSzNRnC(6tP6qJ81VCVL5n}^F@y?3<$|!tRZvST97eVop@DY6XulXuc%-`w17CW{xa}F!1%)9yST;fAKApEc}ekeFFCGrVnj46{cYHP&mA#89*i%E0=qU|&eg+RMxD;fHP=_8Bha;RbmucB{N!Vy|ob-*%(5DlDc_=*9&qc1^)38kTV=iiPsD9+HByST(2W8)`R%rIOa-`A=JZSgx=p6QUofMNO<kGwRk)X(AKDOf}#7-p6~Z%`IOf|gE2dYz$GKw&Ed5`}!8nAJP2m8!(hNj^HsW3IYJ&%0IBW;~_rUX1tfB@hY+J$gudNDuH2vn+q1E)U-pq8)(w;`&3;xwSEa3$KaP_zij{vM$4oWC-nsFc=wRXbWdD-sbN~lqBwtf&wRJa%{W!wWB<RTEgvGJD52{k9EQ*oYdMAnG~AA^I-GMubpx}<}4-^eAu7=&6raOQPY_%Zjw%XB1eCe{E8AMq*^X5kZX&H#+8i60g0cGLr42teeu@D>@4_h`rssx;32`Oi2+YJ^$^`cW@m-1GYv2nI(IFk5^&+it<?j%x*U07R;me_Jp)}DWuMFt%GU|EhRHq6@`x94e62?fI7BI*;GQ&k%kaU$2rX?3A0i;eHgz0QRrwI!vgZn{^J03|@w}#PP_-9R!ls{8i0#dcfW<Y4N16iS4n3}NH+o?cPOKVWrzm@))DMr+B87f}Zh6fQ2qa6U;)Q+5=djpGhFHm0dg-*Odi!UO%ZSgeZRanX0IR4;i20`01;x<!ZuM2-!QysWWMz!lCN@m{x+jSIB$;C`Aay-ly}b7jdiV6HVe-vqe$>4I^}xH2W+G-pcdf24KxnSB#RWT1ZIryADTPh-egR~^V70Zmdy&jmes+e!j=-V%pQT7hmQE|K-nh1&ad0&Jq4@lF(Jl_yY?nL%_l2;*Ft<bXzVdxm?e1$NudclLqwcaxY5YPMP5fR60&8Ptq#`cCKv2PQ7}+HF`Lmcl=$@$;ElS&&G6wO{{J;t;I3x)qUsc~3Y=&arf{{NybV2fg_eOI3-Qnz%8x^I!r33`v1RIKFF_h0i*>|Qap*~CvN5ExV=lWV4Ybl=|7+}I*grETxykEu0V$5~cTlg^Fuxe`2kbJG}r}c_L{>m=_fN^2t{UP0Q%Md|&We#p1b|Q>G@kPK8Sw7;&kC-YB$4_SWDXEv}ZPqtMAR<rlpXCtL(^EdMQw(LL`c;j#oe*9D)i}LW=pgb4;j@^d+J{MGO2d1AmUi}l2d8%-r?z~V9|EvCM@aEj5hKKRXkjN-YTCCHL&Ccrg@u8mcOo#SH`Az&Tx)vryapR81N+h`j-=&W>!?;GZ8Z@Ek&9$Gy(P4MTv2yk*)Y?&!C5o_(|*xXxX_M^>&h79ZUo|}R6DUas1#K_0JCF<`&C69-440`L{gxCXG~W_=?GQ;$zdTl+T2Ow(EFy0FiJECA<-SnQG|W~0#cX$VlJnYn+Z-kox$?brybFQLkVQ1i4R#!`;sfBFEE@=c4=Hyfqa0|LJ6Ylzd<qb@>4GUD}^=l+rQgd>_&A0oYZF&sc%WcnzHgfU6D!h0&*?#hpfSM9t`$oTA?!8b<>8P8Z4nG=pLY0Q)m&1+h?V?hb(PrXMN^RTK?<?eaVjb?YsRl7hPU{=+Q@%iuRl7&Q-gp!^J~sM+O1&TWrdUOp@(j0d?5kTVfH_m+v%^Rs%Kd*>7fTRs*W^28nBqX(`^QJu^HS;^BlwRyztCcpU}ZA3>IbKH3e3AI&RQ(o?XtTd6i`{MBL3I@o+>Ybh0F&p3H9g-B=iVTGJGRQd>=mZRR`^P(F9k&IeIP2tqTPn++&EEkq04eA{1t&`*bO61ctSUAvm^_Uh#uP_uAmGKfC9uyQs*TyR%-PJqGYEiBQ4)yj(<@V{LZf|16&{UU2ZIZnU#QXs|#&{tt!0@OIBMcn;0o24ZKVk&eSx$)ELkboF8QGNFloSnWshbx0Als%WXqyfMH3HxP=K&rXMA(22ir{<7L6K~rg&=4Fuy`c6c>t8gF<g&w@}44DyeIEbKrHC_zzYUHI$26EerFxKEb36pI8C*}s=nK+JJ*%$IyEIAB2=n6e&)-Y`%W{cocp&W61B}#ASQMKLSiFWKLVmaWAD0M%O>FxOd<oKJ#<8x`_|^OK%!#RRo=?%(%Jp`M1S))IuFO3zP_ESE1~Y+J+QTDa|uFQRXdxROY_EZKT}gVrfWi`BE=5I%e=B)o5$-}fMQ}IJ2#!XXNlcyrAWs)!QAD;gW<u7QVt^)1CQBKohv0>O9X3o+mVrvH?pyTA7}tVibgSf6pM1q<zCpyP-l;?WK%-Y=krOqsDOZ+0C>1Tp5Ed<2qhYS#4DA=1Qo_Yks%X;0HFsE9tng85GomrUFnLgIzUh`CJP!eVIU<$-DfFS5H>9!v5R{E%UDDzVkzzOHSsG|Q7M$f*R{{fRqI68e4R^a+Vu!HR8St2(J8QN0IDX@04epX<s(p1@=8jgl1K8OGH7r%kJ+?1pp9k1iHr^O-o-;hf{~tuxs?FI(ty|mQ7YW)AvK-`Y9tF4Dr`s?8xzLE4RpXv9_3Q8uym?WlY+IeC>0S05dap57X}EHfu{f^Tv$k#kjjAwX1niFIl&XgC>6+%y`^}74=_prh6N9pLQ5q=Q&bkBFxXy7x?raMtgMbF>lh3=6O)H|5R|IWO@#so6$(mzsV+%L)M}hAR+oZE1T6vT*<N$;o6v5xLb|rxv#mUk;f|WeadFL<<=U1^S4;J6YueTY@r9B|la)mNz~Sh>DIvjV%f)P&@^<9DYUV#?a>+sIWcDzdoSd7eBq&zx!>caNrMo28K#Xi#uS-3>LZxQAyIpSF*jz`qV|Bcl>R57XY@Eu$$h=!oo38tojOlW7ZmV?e^S!z3_UoL@b+y?x*1O&&*XmY2t8>?Bje?u~^PRiZ+|>5fT$g8eqGC?4V@y}(!Zme7*)M%seKMJq@07gk9iyoGV(3|T2wh4bWax6YTy-*`3B*M)R1}p`2ZaCnDTfE|*;+eyyWK`iK&<7ks+_&AtXtc<<JG2G;^(e)%YAEh?mmC+J7(6+QoXNhypKY2`y<_*zHQ|$?9bP>kM5rKj1CMKb3n$+ZS%FSd{z7H|FJp7kWt*i^R#xPPM6Y#%k;Y&Q&#`hB&fy~Mtk7c$82kx?EVWMdLX1(Rp-I^E{LHc`tK#VAIVV66A&uDIZbBAwpr!3O?DBZ0{I|_C!+-pM3zBb_kr}gO{L2W+e)8UN4af$Fxm1_*2g>>A6~2bl2!B7rskI*rLJymYeZIQoF8<oJ#a+IwS}3fig#uIs?H^?s&8w8C?_HhPtYThrt*|V17hV-D$j$Wq(?O}X-ZVfohV3=;%3G`9){g5EJ&*G%ZM%*eUOv}WobYf91=DhL?I5;MpINl$dYl)tNF@OQmE`=Q8y~m35r@<h*vLCLIE13$rsYVL6J$B9~TKkG{LoMCnzK1BSKwUd6l)-6e49v5{AgLY+y);rUc{zgJZ&8(trw;r!=T43U@8)ZO|wyJ6?&GO{v+c$<(H6{l+9_ZoN~#y`%r`FJ@lmY*nB0-QV$}zpv#~Uv;Ie4V_z;8{Lv*!?|0>7H<Z`UM$mXt`Vu36y5IIXYa1>HDT_y%m3EeS=G7B)=b^@>o)d&ZEbGtyt$Rh`QXT-YP}N9koj9bbH)7r@2b7&nlIDW{mt*D8q-%BY}(YhEAEb&d#d$Znw;{{@{Mt6+&<gcxwZ%Sozv5i?p^P@)*ivk9WzaC%~Un}mdvj6?^Z`uE0Wz*ck5ERNUm43(o@&1)*3TNYEtvH&}fiRQC)qan=@;t+qsRGZ8z3wt0?SsoIhjE-Lhm$!eCr1O22Vyx9{D(Zu1?hW8PMG_uOvBa$Enpb?$UkT}QMn^RqF<?btb;8-G*P)mBCJr72|`Ycw*l&He7ybvskm<fe@uI3Q`6MZHWjIUgDu83U9IWbzVYq99G_;z2JneOAVT7^<mAPfZZyo@KhYeA=g?)90aL#v01B11eaQ+F)7d<UmtC$Z&)t&}7Q#k~*EiUgk?9cdIcso;VoYXyid9j&kUObHOTgB44yzaH!;&aI-08{HXQS+sSFO6D@D#VRp+BaYvR93k*lTYnxp_Dkt?G%858ocV`;;fHEvFjbowx(`aBuX(FRAQ7AzTB^urZ13e9x2}9D9tTtmL##Y(ouZSxoG71KVq|x*&A4!r}CqEWGl=M{aP%M%MnP-t$WHK2@*?+ZMx~n_aE4JnuyFZI$N;b;Tov+5$HX|?HrHYrn=5~TmP&t4=s9BHbWC%gf1zbpmkPHgg6dV%>k&K;=_2TMhW`|v194PDrO%z2T6fr@7;&M|BVN6L`kRxJ*zJvp^BN&!`;NW;3Z0@%cx<DJt2BFl%spaG(+H$?Wk^v-UO^u}1Nb<~ek;gaFIRFRfXaMDr6mvSHlQhAl!TKH~fyt<V94esKu@90()08Zh1^|smIoZ6m94ZV{L`-ntu}qLW;MK%f%VI5rHW=S<*%V<SUBpnPNl8lJgTZXjv%S(KV=zsZ%EWGy_q%%6lQ<RRIESNDw*?MmQj5c(q@=zHxJ7_KK6IikD>y5f=~IAA^&zhw==LtsHcDh{GQ7VR@?J<TD}+2WIoAhA6;%7T6-g?32#PWuL<%E`muA%T!LUyP$^uD~MOBl50+y_(G?t3un*ifL02~|=O+*rTM5M?`run3z%94srq|`7imdJ<_at0bh3?MK71cQM9AONkzY0<jbtCmTnz0k+FodqN=BM#}uJ7-VEKBX+pj?eJR_oJ)pY1b@@*M%&YKi9;SGC*43(ZmV}xe@L6k1oc*f<RPsuCYloXpc$=D+UIU#dFTr;e&}~jg3{hTR^i})tJwIAcvjg@Z|JarTuP3qhy{wmLjua0rG_cX|>r_Yetjrm<lj>DV6Y<mv?b<?CwWYYV9e4ldn&^K5Y&FqA=z}BAVvkVby?cVie>LGl~T+1LhT9Rr5iLl!|JkT&X2>iVvAv%j(R}_ridAo==C>O~|B@Nj2s=h`&lEpmnnhMmkE0d?*=zDJ=e8%nI^k7?MIEK<OfRlyk(#WkP=qj-sCZ<5PW*dTC}@9&)_G`~Wnm+GedKpHSl^o0GhQS31LsH9ICU;Fb>xluz9mQ$GV3Oz=pV29ZT<ysjn#$~Q{{-7{VD%(Kq3krm)1(=3mCHH4m9aP_O7HL}7b5_BI+77MY|q=s2^F)gL#>c2Q?-uYYlZRL}s1$_nX_xHRJP9Zv!Kx-TuqqHBl@dOrJ*%$;wcMV$pDCRzomf*oZbr40o!VM0I20bYBZ1<w_8z=$})~=fJmL8yn{ld4m5KdhQ=Ymtp!XD8EA`qkAMCo-@8ohRR&-;psGUO+yK$2Z7x3!js%}db0jmI$6Yj(={$Z%%4Y2ZNOx>K-g2NWY9U_md8UDZ5ZQ_oF8t7xF&77%07H&|_0J=5_Bs-`=*$xI<@x#SZ&UPk320mlbA5K&cOrf9N!daeal314PytmsnOcofdCA@`;6lkIIUV;LX&m=DMh69e|8hrg7yW?)$MX0)xV6|sU_l&P5~*dn)klu{5UXyRpA#R7D*a2fi-Ww)lQPTN=sj<Pn6nLCi;sdbhv^_I0!@D)=qaHeAUtg*exIJs8A|Ap0@UTR-_&LqQBp=<c}2ct*SG?IO>q|P#ulLkZ8YvXMsS;?O5p<^t;q{tsZbU56rore0$gVG_144_g7+Nr(?nCV*)vV<@AVnL<F0Wul&ct8gD%^sMuix^s6J`o!|>?d4gN|H2QB3AF?gB)FJ$RgTcJPH)0va{h0$uvyfNQqV*1i~(%dG2%96bOK<MBrn4K9>H8m4AYxM=SMT35rl*3SSk$+<oWC6OFMzFdiqVI?1otd~Ow}?5ayqDHV4Vw>8+|+dNc`_BAj{>}~pumt|i*bvs592`i;|4m#0(p)mRE#x;aDPY||(&BQKrl87g(aB0L~M6v<+;q=&s3&8RukFL56T@r5#5Oz7`g<!TG0Au*Dg<_{tQ2<7qiWc^T*t6IJ0s=VXQPPtPGbN5_%>~X0Yp$|^hlPc^X=tR}u#UrI8QE*INWj7%0OoZ0M5rKCePX<hRWNq*eHhE-rsAo)|Cbn9Z2BM@P%KCHpot)SJD4EFyZXi*x^9H^+0Xhk@$SJE1XXlEBx}yb<tPMH2JScr6aA?b)d@SFsh7Me5z{*C?+2>*67v5FMSM?su>d=^7^<{HpIm7uD^#192stVa>URL;o6q4SlpP27uyv<hU-e-_T=}r-3)LzOBSY6i-7DC*)zG^Gx5=WdBUq{KUJa0zh$0@ZspUol^8I&Mt>{7ST}f4<R;jh^8Be;}cf=U*lG4ag%#=eS_)w)`txDgJl8;SpHcTOTscY4N{9dzV5q3^<zx;u~m82Qhr?HNYufvOHyNOzgqCX6M%WCfAB5CNng}Y}s6@)XPXhrZs?K*ZV`Ui?`Rxni#6CIg8J7P&#Gz4G;lpCxSaD+*!&M96D4%bnMYHNbG?B+~_qXGwSip08N9xP|oKULPXDB`%G)`K2t*F>U)ld0EO0qm*x_C3gh@BhGWL270tSB<>1-qZ#?ujrF&GE{Ap^I9A*y@r$2xz}l`YCy|)ZSR}ZvN_8v*`#2^YGa-~K_}sq&O`;tj6jn3Vgws38}ip3NS_0_%R_6~eU}L9T|y~XQ=ujSqxSMkPlnPtiHop;+p6h8P7abeq;p;Ht<LhvQl<K(I=UjAL8;ZV67pz<aU*!xWPBUKWMWjcZNe*9w8^t1gW!cO8@=Br`K02wc>>?n&stHVV-nNiZ4o>$wZ7*0m>XmTW3#1$q&D{|Vt6R}X!072F?c)PVL89VwM)EN##NHl;@S#R+sQSYS(0pF_2Z1F5}h)qV;7on{O%2PMR;bitFB+i)a8iorK_f;YH=eaQYWqRYJs=1sTCYo9hvxw%K^zBZ5n@pw#yAYz;p56#Y{<}4)V!ygQ`_p)$JJ74RRmFSVyq1<DgVyC*NzRGk(>Beh7js*X!zb_%P`MR4QdAID{adHzhg+fYLM;Rlr^03fW5JFN3D~&H!2bGvZ}5VBmiRXbVBUVIppy=kb35@4;!aJeNo=CEoai=LD|JIiIbqb4R({=d%v@01sjbOV9F-+FUrPROJCn!Z)tq{FDb8G(?5+z%jU3Cl8eS5PY)^_1+D*s!(4GrO0B0OJl~a(0W80TR4Os$uafU!6=!~*n&e{;t+)D8^oD|?TZ8}&Y3|JGHCT{`WI21N4zvGCW^-?DoFWn<%&sFhzJt95Apm4{UGd;%erx5(=)!4hrG4LiYkX7yAehZs96SS-`oC4k;+1!gvJXP)`0&DkjI;8wp}`D1*Mwg)XINE6t=DJcGpX2BK>TY71WgtsWn8qD&c_+erC0-HUsWLtM3&rS)*2`70M))sIV5QLA|GDY#<+M7!qW#+8BVQLKX6xltC4MhkZ@PF97OD=Fn{$VVNTr<iKQl8O2bMwPE>ZRNx{yqG)BUh9+-(hb|(5vf9BQbc)vN5Dn>8x<(hI;AF#O+kCIaE<(7}Rf5JNN`@VINVbhlf;$hG>2=fs;~uwb9Znn4y)F50_EVy;+X@$hZUY@Ao)lyzti*3OUdRf2GUJQMx*IN*kKbZ&jx38uTTRn0{#BvCe~-wMpvVgw2+r^`Gk*&vKt5?iK`6OEGA>3E7*<x$)(qy~R=E^;3t`G{o4NNVXK2b!%I`0RB`AQ<_CBy%6Nft-_bG~=-vDl%ejB!@nkZRAor2l;2>Y)vF7v-hhh#438dN$@J2(V8#y(w^36`{5UK|fKf(${h3#*sSTk;<kk>_;lZ|rpOL;~V&(6Ulpd^SPAl{|dIT0r1K;0Qk5erbUipxvQi$tJQO1C?9s#9G@p?>sMB5QU|Mwm9jMb;PauA1|L+RGrjhSX@C3z-VFie1VJ=r;TvMJ}O6)Dzo3mxl*Rc0$56Hn1eZuoc4g#ofqNEmxRcvr@QDy^&1dd3O=~p&1lkl7_~&ds4>uqa^ZQZ{hU+=<?z|4w;vD{=;6|$IAhe-F>FG9MJ^JffBS7~WXnkd4Mqu!vSn5WRtITKB%l0LmBVR^TbFrtXv>^OK$DFESRxI_X_?hF@at%S(Y%3U!rNlR2tb8Jh9$Ceqh1#zqeIg<S*-#E>nWUaB?c(7J~uOr4fj)$HoY4l_vda!esNBK?wzOr`UYxEHdw(KETQobCU;*1|9wWAg}ervWOYH|1fma9zz}kuLiBikf^98BU?aquWk-$fM8(k6h(=0MAXwI?DX9i@A6)hzQV=yTDu(D9Je#?eAKroG!YV0gQ7KZmJu8aw3cjQ1mX66}+pNuyC{Pbp2nWZflzsN{XpMP<vqvBOT>O-NC)zQe7}P`8Cm!yl!n}2+r9?q@l#7<`5JcpkN!a4aDk?((JzS-Dwgkw-AEF=Hmsh~l?ZO^1b`#ZJ34e5nD-kwR6jz$u;(Ufg)|BGE=y(dtEpd=KKBDO$-MF}|7bZP@EY|U&uk{c7weOoULfymvWdX%UxY;y9j)B3TCXE5sv0K|IJ37Hk;8;ESBPvkSXc;iG6#iTA3|4iaf%->R;tP}_lok8X%+4UZMhk`|jO!^i7CL3-_8f5|#fRbk!m7jyZm2MpDa!oU9H7Q>#|6O`-8V}mN4U!)8BiCLd_(sU<?aM6*Tlp89!A;u%{aIdt)=2ed`snLO}Nqq^xq!JqnT<$#B~0PO~lgEu)X3i<)9FwTqBJNQ`l4u{zM~&z5e}pQG4Uku_~k5;XraC6AKhj$6w{J#&D5=u@FF>4dl*=unSyBZxD~k;4K-9r7OpaeA`o+#Oj7f<r);L@cMuZ4H{eH_yFRriYM={Nk+t-Cv@EHA$f@cil}G%5(kp({?Osud<cB&eV`M25D%p>>&lOuik?bIsfomacUbEvs&tv@W9?1xo9#PiYmXp3nD&Vx`tafbK)}lGziKwZUq<I4i?sIXoDs#^V5Xn2++1b`ndkQn{xj~+q+*VtR07%Y(5pQFnW4r6G2UTKbGh-^jB;t7mTgw2nf+6r;api2B6%{=ETfu-?uE5DR=3D9($SVdJ;k9L?;h-ox@UIuc<|El_TkxbZ<@;aMiYUybupI)IyJeU_6Gy(o6(D7;_ETIHTGJ@5_*7uX?8Ow1vtXL?r88lH+>gz8_?G!8>q-4jAFYW;YCz)?7E<gTaI`wP$EWuI!U}z7cQbnj3$-Dkv0P8`rIG@^T!2%LdvsbO-Okh(`(}ckam_yGs?CmJ(uy86=l##tbWd+Pk0TSx;Km?gKJ>d+h0S;)|B$JPIsvmoaE9uFQ5Dpnvyq7irtdz@e5;%$M&t*llb7u%tWeXrlXjtF=H}f2_OVtJ&=B&PY&oIMQ)?CwLDUdo}YvU4%IDbWo8~v%z&L1mUL#uEkeNe)uKxeA0kGzu8IPn#0z!i2037*&Tr1>{w(r4Xl2Qo>ob|C)V9%;j+BFnQP$l75axRhq)nb7FT*I_pO}M3=b0&dugV_OI)Rw%4wf(JmWt)+^gUC7m%KZvyitHDvlbhaeW^{@7FrMBh84zZG~b{4nhH^hQ57HDJec}{OArfYR^l{5(#6=c4;hIQFX#+;E~IJoW|cW1gf9b*#zN3AAoZP{fAkPH^^RJdM$092qZy4;zhCYpV%Az^E$mbLNIso+pT8MqYcVH<tS)PsnBwhmcU8sqiF3!%oE?Y1gW#rJsJrFU>#TBwixY4sNXraFF+m1?njwRvSlY-3GJ;h>z(x7(mFMT=#D!qDHA^-jzu}&A#c9p6IT=(Z8lLtXl(%po#YTok*xMO)H?h8Qge@}^iO}#6QLvl}gTYS>=vTv0u4qAnY4^%jNC%kJQ+TQwP<8bo)wPaPFd&<2repFl#J0E=TuT-R(iP<Di@IjB^6BxpjMV~vI@_Y7Mm8&6)2YL6<k1n$4U^(n8Hnsi%cz@boWYCyeanSdEIQGXP{i-TU23|fqShK2a_MBhr4OMn*5cqbogY3F%GRI_|EHS6nsdg%$_An?dFLGpL+H+9W6{-dip9_$j68Mle_B0@Vz}KB2WHXgKbUyf5AG6N;2RPCrjM_GF`I~eZoqWrQSq{%=m}75&U(`*8UW8*&l_V=NPqAbE@NTj*~wo!r9m;GNrdT1a`|J0w$4!mK>-0lPsT^9D$x(zNdK%gN?AXj@svFJFYQTODq-jB@x4x*2oH3X3c)e;0RSl}O|=GWR7r6Hn%p2)`*PhtNZRI#Ucs(Hdz9zG@~H4KlFv<MGZ%cXEze5oE&qiyYnDkD_PbCG4tu~vhZ(}yfwlAGeJz23$<0jfyt94wQbMiz5BvfP!S{FTgya@G>LbFbWbNnz9*JK*zx9i(J-)RtiOWu#9=@cbUT_Cv46;1Kl03OFXd94N(vRTfrw{-wEn3`wZ4>gNhQDmt7I0~-{vtQo4o>*jj?QU>ED`<5*!e->t$eQ9zB{4hb9}or`nQIsQ{hwk2OC}2y>DJI&1`m7cyMRcC_Hr~6?0Bdjf!%~kc^7Rq%+>y#mx&S_EWULMjR5Jv4(wBv*^-gma}T?Nt~c-OcOr7kOETkH*h)FyYCy(`XZ?4#nnZ3&<Z*Q4#VAQ%4X8@0SFvu45>r%{rY?M!cjF6$dlRBfAA7ez*;MsG5RLryA5eb^fUB)37aRjch$mZgX6&+qz;;k<qBc3-)~eb%3oNPIRg7z1*@)w4kz0%A~z}PwzpB>OV0n(0{GED`uRZkq-E$MSJlq~KX3O#R>U|tyh5q$9n;d&OIS%od30a-0Qk$#(b&=#ok>I7>)49(bU-Z#mM_CINd%5ExF~Pn(LApdp;eR+PO!v@fgVeMRy{F|Jc%$GTxYt<|9>g%hN3`}sJ>iE8GQcC17t>l&ParsCgeup&0bc7^Jh-hkmr<Xq8{<bureQRltv;~ZEJJa_Hhf_zP7gQ(g1Nkv+XGEMYjsHHpf*uLsH|5-9!_+Hm(2ao6u8_7shrXz^2rZsEd$8uZLPX>DQQ~`U-t6(pNpHsJO#g(dVlep-4IXmebbe2-<#SzG`$L1~<-$Rw|&K>*w()_CSG$YpS%Al`-EHnFfd9*WZ3P2Hq_`Ta{TDjiMI@-sLsXTCrC|QR?XuSXDnj5>?^gV?BJaQ`BzBP8sb?<(x`A5|6r$iLxtL<6WDNXZ?4s+05976&u5UW>Nw#Kj5^4pnd%Hp<jf6-kn%rGc%X%s?Uefrds+RoX&9Qd#~`vje7{A!X7=WR;m}nbLwbMxsu~FH}S9$wa@peB#3$f))hh+QSEc$75tlCVbv9m+?Bh4y+#UGIy=ICmh~Po;-XRwh=0MA?DMHqrQ_sEV5L47A01B6d}!!rl^Hr>kJHpK{g!A5tLFi&ifimMmd?-oquWa=sI9k7zLcJ%4r>4uHv_;?0vqc2tBwhykY4hvy4SXH?KNTNx(#Q98vRYj?@!&IZ#M3U)1{k@Dn+vi#R6FSe4Op2I~vq79F@-SR0o{&IrVQ=7VLF%JVnM}JDx<#Bud2ShR1kF6+U)NF|-)EptUJO;r{y01JZf05af;k)iZ{o_Yn4&%CgqVM+TolU7P)n{wpSqecuh93ch(7Yhe3?R4f2b{{7iI2*-nI$0dJ?<49RL)k6HVGolb4RY`2ysM_?4z;Ed%Vw(i*xj)ruv7uaL6e3w>zQw36gjtb1Y!r@h&bq51;ggbe%DOvIiQ6iE;=`}5dZ`7+6e#fE0UXRSSAkHWIBcEleV8ajUxRh3s3YL=+`-x;`^0Fnq(7M2Azb}Wv7skUu!|&Qi2M-9)aq$7lbLPoH8iy=CwML!2^iVfrdHt5`g9$GMldsFH=r6K_%Q<LhK@IqBQ(1b&qMGJq+|hfN||F83Ul){4WE~Oe?8X-RtWKfbPRbp7KV~G2dgBy>ruI?a%L&p%XzncFR5*1OJHet#C(iI^(^{k%d*;d9^JGeMQ)*k;h7<Y7z~vi0+fA3o`FDZJJ2}!v)Hl^Ty_eF719B5NEVP;UCJv8wiRaYfPs2J8ObSib5X1yG0IdFug3BgN~W>mwd|B}e^l(Oo*0coVn2$)fFtiDkeLxp;l-7xm(Z##%3{pCM*j)+Ru+kYroFr~xB7g|5h%k3<259LZcL*k7}=iVR*{J#50LFMFE<Rfmqb_28A#a1HGx<vj(hAwu_t%iDcHB2xxd51Hvp)@`DHUm^=%!H=+u_Ld-I6=Hn2V{@C$)cxR|ur-SmH$Vq3l^t-o$w0N#Ec6zgc3Eo`Bnp-Ob8*<^bYNGz%qxnD2ySAALC8^tfOl81--wi3Pj9nrz`%-+E|nq}(r=6NkmXR8dh$bzo~F&WOxHw<`{p~6_^2U8%P(Zv$9A_q(toejC!B;mOB$m`CvKCWq2aAwiT+diA7=!-14X11C9Nalalgdyy>TWp}EFKClil%rQ3(pV~i`=B>0BE&q*Jc-&U#{g6^(ujiDgS8n6b2JU#JL^gmi>7`{Vl39|7=dXQlJFPV=SNpku4^y>sThE2#s)m?cGm?vc_HAPKDgNFh)Ez;;{%33M4X~5&P7I}`rYO?VHl|;f$Aq(o&Sbpduc09UA$<gHf>|SvU{zP$$Q)kavRA~_xkPx!MfIYyOr<^ruS~wl!cQAJ^$p)b##xSo*;RP;2CotiKg))%biu+=^U-$Sg<B+|JxA%U9`utL~rl|nUT=kye}cp3Ha=<@^1mc&;i!I&r~4qvIVM=Q*Y~oGwtQ~ayAOuY)WWb8?k|1JH&+#(IqNnFvgEKhOvLAscT`7i+mLkf4BCz$ZUZDwPfa|N!P+TO9kSBd9~1uZ4z%+o39CZ_3U4sCx6j~qq11o=en@UJnkm(ZL1yLve%WOP@6e|6?s6IUzP}=8knykA;BoXe^BBeNWS;FCIzhczOU-Y>2eO8#+RHPr7C$+K)h-N&*<1JUFHxMh$O34L3iqWu8*@sF}E-`G9MT0TrhtuGA#t>>zDqhY{up8S9J{Dc|Is{)VZvXs-;*V`tSTH{^Tn#yp=C@<zrIzHK>xc*Z=FWHagaX#@eTA0F{y<b{H~@)Sf8(#NnDt3EE27uC$b+{^KlOZGF%x^#!I?RYN1C%Fbv}4l(%D;z5Ws8@h-m1n{~ysN&9W5KPA*;7c=X1=Lt`RXegRS%$fxl_cZ5dU2~`A<9Z#wQ%YvOt{Q2t(iW_kgFMuPM?H*nZxu7^;bc~Uidd?8w`JJx+I=bl~SEuNdX4=0GEUBK%Cd=UFyWjYNgm=Rg-1w8aLb#_B*J1+-WBt)5FSiO;&XP&XDZ#%G5a#qBRo*nHI~08yz#5|6J;wJEbS3#~~v%su)^YGD|KniFfZCfL<Sc{5MVqa5ju79Yg+Z;VxMf%&@qRd@lXZ#EvsH1vReokUa6ht7N=C-re|W7-ciSvHU6uD{u?cn&sA*r+YSc%USDFn}gM+{3HU$xF7W$gjck`WiihoCunAsy!feT(#r(Ztumt+Vy!VfZP2}!oa=Sc=q_Vb9_#~u9av$e)KeTq_T}|tCt#QsWj@Trx?&+7;P_D{-5gX)EBR)UI-=;vgVpv2A<r~ez6r*ck>X4|Eh;$t)*uELut5SJ$xJUN9`$F(*ImNuKh|ufl8Vkk>nxqD`-ob399n%K7gGd%@JojB5_k4p+~<Y&iqgst4=Nm#^^cxW(A}L7-!ABSq$)#(5qAD!C?kMUf<3mY1Q{-WzZVFg#?murD=z@bQVj@ih3y?a{eHj0qQOZ%9|S2HrQE<FlXPlmAd<I787DlB^faE+0(lw3Kq<g~2*)mNO`<R3(5*|e(8sboIw?q>oh9~|_UUl-zscQ!vsl_=!9hbKbD6<g_#nF7ueb{^GUKCY<ZFcpkgYbtGXc<;K|Qexsutz$-w)ya?i$=Uc{<85IEnq0u@_2NgtrpRICCpu5y4X%?%A8#1zGO)Q-huO5fk<DP8BelN!m^)4OC0VPNghuAinoe2QSF7d8w;wZXTwCdMiku;8}`6Rq-pRgO!Bd+>pLRj{0X}V)On&B518Pp6}fIc8m+>YY1DsihFp30Jpe6+}I@00<QJtv4l)a49r+V3_`4(x9N(>-Y%>zcG*lI?W!(HEs2$T?RkSvNC|RWwX2x*StcYm9EG2#IOu#lY!W2CTm)(zEet!6vM2=U3~!S@<U4)g=wzp*XS`zJLx(_nJ6LJwv|lvSWg=0sz^7)KC0TABBA(-bir$h%3bG`qK6fYsW}A&Fe87D2%4|wSQbSGdvkrKdi<K8_r^ws{?+YY4jyr-j9c!HThx{&YI$uv}K$IF`xbtzU?>bk_xJE3ka}p9By<D8F-IZ(tkllY*Jxi`)C(3puNxd=cTQGdH-%X&XtmssvAx|5T#8JEpf%I6#U>=s0r|J@NFt*2P;=z(L2h}i_e_Q;u_`DZdCl!z?&7)2+Xgmnw8Qp730(L^c43@GgLXS%c2^CYOUx^q20%>MZtoe)c>cLkyiU*2)$qMige3`<rL90Wnua@}oKAv!uAoNRG@RL?1kJ|BbW3|nJC!@JK3aa;^xEbG}WEzsk``6et^ydfH?KcUAyH4z6iceUW$lTdvf~o(cV6{H2C}Jx%I1-!=mN>JhamK;PRYNfeY=22fV0tL0?mGy0-=w%nL**EPWQ*S~vOu1w_@XmSsjqZ~Kc@hzRFw@B;xvxD12M?>GWoa%?1M#RzQkGG?Vs5b77T|9z)T|cRu-bqx}N|e*FNtijlBX|zt*W793uv2jy$4QrYL*?x6z8rVeLutQYz0o=m=ft1BK=^j~Qz5tKIetEwGkGkw%hQV!DDjHB~U6ZuW4V{TBV28uiv8&+6|W;Rai{FA7u)mnG%pkk=G<_AI>P8WBAXaT0YggZ>d~8;gi+5{x*gmw}vYsQa@N*#Jl_)+1%FQ~_n|esQo;#IQn(#doySEy|(KNlRi~nZVCY{lype!{ZnrBC9)<vKw3`dg%b)wYdl@2rF)XN;4zJb?D0Rqim0TuIQF<woxR9jW+Vd&?S2XtJTV14w$@YDN{TcdWgtv(N#Mtkg?5ngC#*AH#hv+qnEG;Pg?w^q5!Tw(?r6ISkHY&%i6$oN!cK8B`au8s^f+#>2Gc(S?mcEK*BKsQu9cj+%^Inp}w`Kl{D%=-3aB0cG_{BxFD;{weFxjCxkhX%rltPTB2MKPHf1@u<`s5R{*;oB2v%|#H-6GdMJum+mYOQ=-+pD90~9J;otFe;e%tz&c<@xbcW;Whh03w+~}>wf76A`sPk1VR*;1m?nYBZsU0dxYloRyG_XZvQEXkK=K_Mvp1tR@U5N2#L7A1Qzt!HwcDV~bsnX!ImQ+5hJBa$J%a31MIlID1bBIiddWgy<wvk%?x%5B{qJM%u$8WoVY+gb-L1*!v4%}*eZB33sjt%Msiz8Ju<0ItpvcLPK#ON-Q?yRTxPO%6eCuUF*JEP=IDdenMbz!Pzp$@nqM}mQ2c0a8|cCc^QyQXNPJMI5e7*jahL>7*%sKMc)b6AH0C8Ii=QWGlIGy)g^G^n<Ln-R9=2>jTaVK$d;ph;Yj8PPE&DG;pOnDd1a%TVi+uEp{%g9yWT{5n_7&@RDKh|^9l!8R3R-lo|c+<k-xh>9vb4cNmM$Nw~>W!7>VqADynGq1J4kHNj(WpU?~1-t}o$EUOe70$+nhXh4MOi>1rI|i)K(k*4~-RmZwriDtn@X&L}W{u-i2&Zv*sta3BaR``mFVl!&V>p6i&lh(nx&+Xba8WC#pbw1U5V+2eA@3{->N_VX(??&BeWy4mdl6hvvfKRprS63q#N#UZG@DG-et?XBlj;EA*XgA@*RpYN=BY8;V{%!6b9uc=p02+?4llW=J1baHo$`WYMSDo+D>a+rQ!vXAEIl^!ixQ1+HPKPkM%^eKt!cUz2W^;85rIm^dVIFsGC&p)iv>h6YRF}XGj!?_<%eatetTuM;A%Zu?l^l3+<&K~++m<LD1-fNzA9_LO-iAmOGH~9NzSG&{TWC9peJpY6+|0p#Q0Hcv0n%DUB;kKT3C2tu6A`2di3YxdXzShkP!-BZ6gXI29ecY_LH<~tR@<O^<iUW=hklU?900$QXvzM=W?JDuZFuLa>}}7sIEDXR-Ev0nQLMx93ru1&7uQh<fk@Am2jEcm<)yy@rMk1|38YAyPUrdqYZ#l($#(l|E7@}W%-U>UFkimRci(&(IbRv=?ZDM_1YplF1Nra60Qa7^c+1ZOd>?r3`41^ANh8TEs?|arq)~Bzr!mo$;CM98h_v7$o>v3EM0C(Yl5e;FQJ#hMWtlwo(>|x=dJaZpvMB~?d3D~$R`|I3{`A7Q4yyf2pF8f6fgsFq8Xk<1|Z&OM|x1RfXm9Ht}I{`M`~&~MZ`2hd~it+nq_Rs>eCJZ$85HYJ3S=M0b0dK)y}RkiAZLl8wJt+{KhfUfS#+emnxGlpe^O_l@H@XYIvz)N@FcUDo;!VsV1#sVJM5G1meH~%%)rR6>xN<)$OaOSV3z=rYw1Aa?wgYM73;|D|Ot8!^;g;OD(?I(DPg?ID&Y1$fa07{B@1H#I&=ciZDTp{DX#PR{A7WMSKR0Mde=nbOw^|e=oe3>1ZaAgL0Z&xQDk_PX#5oE%|y<W=#^(EiwA+up_-;vtjznPYv$ou`h*NOM#%Hb2dwHwMkVbAYx62zsQoP6Vx;*@)McU*Bkb?FxeC)e!=P)R4KBSRVhB{nXU5>pEsqdg)kD2j^oAAHUpD=mAmdzCOl0|mn8sR(>eYzjL;flY+|j*hG*a#WPX*$pz{eUd@H?G<8(KLqKPhJkFnbARQcO>Ic*1wV_`%B2<2wK=Qn2v+NlCFx5WbSCLxDFBX&@l;bEZI_PTsYzGvBI<WMPpA0eWUFGL1{uibI6%WR72VgNS1;y=Q7BR<4uf|Sp`T>3Bo{ayF+S-%O5B-x`|p>eK3s|c_m-f-Qu#(=GF2OCbMQNLL=MiyNmBKYw|=9G3V6%9XK$1dBCzN2McQ#5P+l_Ihkskb#z+1j}hN>7iyu%iQO1N<{E{U-_hogS48LSKKiQE&WzU6cLIZ}3GF;n=^1UAqu0(2C7*sw2itgq>v4T~c*C0dr$5n978Wulq`QYq2UEs4iGJKU>q`D2nIarP?NmM_rft`<zioUeJI*Qz!NMjm?jMyye3N#i0Vgx41u;b{bLeW-sJ>Et;H`T%a(ljg)t!vHc5~2|g3Ng*lK{wE55@s7Uc};OT`{8&Qpts&XD#*ZcW_+%(w8%Y0}%NS`@520W0xWkNVAz%?*FN;Xjz@dsx-CsMC|JK1toAO{LzEMH7JDELY3FL;oI6VbNV;}X5|hGX*)<U42N%itCX!*hEup0@vVjKw49e0<j%o3Wgdv5(rW_=Y%NjPCmH*u8?O+~aA)+aAgGKo!l~XW*p)Tj=}d38V*^?uMK+u1Tw2tk7rlGy`0&qA^-s(m%Ugi2PA^8!HH4tS%7I6+Fl0{{ejp03*r8k@j9q#x?y)mk>V$3DA_>(>r4jCB#biQ?grijvA%ml#&Wt#lfY{MvvDpquS^)DS_E*$0Cy<NTQ&tX4q3_Hc{&(dSj;?9kY(SYd=J!1kUV^FrRl=(}f_VeB6uSsKbvqDV&(fIFP|&kxqv0$8SGc1g2011AmjExf^2{@cm(TQCN=U56)>EZh^d4Lm%)K6rYsx_!w^>o4`|9;cO^HygN4I8?QRS%aIpMHg4ig7e2ss5{dC8LpPixGz8jFLic;IEoOp78$2c`T4Rdk+|sRfOn4dJNa>>+#97A@CK#Ngw+*fll8YWj))44}Sy+KGg3$gd#LlTmk+8?~;7O8!NqPnB*T3J!FDye85uj-ksi65OLMd}MQ@tM3gq@cI#<fc3Z;jxGQKV^$#C51;mR?kT^77DQU_hzp6e|@!A<40NjUoz*A-jLgfQrI>GWOfB#JggNidX>HDw#;yPC6!v!+Fh5q@^WvVfZZ$t^ha@@4zi9IjtN<0XIjl>`jojvbx92syGUPrksfiLzo>50lna20*!ytj5YK#MOL>oSRn4^@yLxQYSv;evjQDO$WXO=7>S?U{)?br4icF#0vY?MF>S*&{-qR!7!IS0e4AIF?zbaNZTomfU^H)sDiDJsnN1efkQ-EaZ61uoC^JBtNV*{;>EtOongsv@2|j^T>t2(}mx@+IjV6-4DUBht?w$zKDU={msAI)VOV?kSmUW>CI%Qf-zush;8`E;t@2ghE`q~TAo`)E3BRT35A`iJ2%&0K6Sj5sM#q6>0W@6`qkq})M)5V~<ADN8fq_}{NWd}a6=vd(`ugN)bf!&~Z5c(Unfn6>)>tvJ?WjA#|4&aPAB%ZW^YrH)afJPv@rs8Cmz(K92MLpy&BrWoiph=O_(;s12b!2H20DZB&i6`f3MEOwYk}4cvwnNAs7r$o;S`1`c6b}?Tb*~D^C5&k77}FCisnk=v0@9ENO?~5kvhATLDJW+S^5-=V6&6yxqQxa9r%p;}&CVupn~#aWo++M>#raq7j`~R=KM&k%2;zy*34)&U4PZ|veq)GxQv6f}M{YXx`0t|`pi_(4S_6`4IVM&xjgt|RBOua_q3kC4!wnt~o|0$Lh(?Y8=uCL(+B+x9_zwvF;Y}DuWK``~n2_;spt=rE3?+0H%Mx+JX#^TdphXtEy9AG<ll4BEqyL|i&$iP9fqc-He>aD0W_MUzdF^vD);3kA`30ao=agEqAn2q3W*{ak?#Ykf15Yk~2tSALTRUJ}FOjd4q~DZO5WVQ|V0eI_91HNEd+{+OP}-yC;tok5unHehjLA5AD)9eD0YKF%3Y1`KgrG4OErhd*IMNr8D!~=y9k*%iEci^I?(Wj(5MwMe!t;ZTZqx%%$^<yh0#R%LVZM>f2kCaq&j@JJUn^(z20eOS169TmMxHbCX*sGm?*?0sGhk7Gkg|4zh4F7^^jeT6?r-$zS%ByO^!DGB-8_Pul94s!+5|OCh=A4(ntYOp4zKOHGi@h@lDt9@C3q+?*d+(F5KWHWt!UwgO|aHlA~MdzwfTu{qETGMw1XrCkKsxO_?hL|c0tZ8YP%KYHp2Od5Q1XvC(3kWCYr=bj-NdnG8u?AoPSFjzKf9w)G<aB?)sLD0lo6c67%YT`0Lx}2qv!<&9(<>r)}w@avNUdM14wHCF-Jy-(4zDByX5=6}RKbfJ$j63!A90UbY!V&*#8u4H@t6Ym=<9^6ZT^{9S&6$u)8K@aT!aHO-u)x+yqwt7CM)x}2Gqiz9KZ58V;XggkUD>UW8~5GONS6{Vb|+K#sNNHENJw=e@ks`b)RqyZJOR39{(T1BFY7~lCh16YO&{>pG8*(`1&E9ro$yp`$#<6)|AkbX~-_vW)yk&X9_u>K0<Rj^ci@Of)@QtBGcc;RVd1WYCd%u8G86~093$*F@qeGP>UGIIM5?oJkBL4WrV?cxGjOFlCyKs;T!fMRRXS1cSVFi(<p2tS>x;p-{b%5Zy@i5%K5CwPQuxt-I7=&F(X9J-f-bQ(W+GOrCz@#038k+6_Kv<}QuxeP$zAE65tNdy3`%_k?;+S<oBC0-Uxbu*sWaCv{}cT71M(?2*+keHqXQ{E<DgP-TAP5J?VxkI+`(h6p0^FXM%2RpYLps_Ty?Y<}u)Xd01sq}mqn5)64qci&H@eNawepn_+uQ)+$_bIIv|1{kR0XeynlDABvoF$e!Sr#)-zKC}t%vL}Aw{%x;gFm_Z%X8X*s9bllWP<1*2jqe6|6Q6vXsStql%RrIxQt3yJj}nEETErK;NR@<&5CzP_^$4HRuHswSu8r))Rzmz=EjT|0{3<IO0Q2<*$qll{~pb%mEkt*LF{1H#eMXoA$jr^1dCc-M)kX>D@QQvLqD8%c_hNodCQHEfRFrPFMD?bo*e`k(*HfV6@VPd0DP4f<H=ehl<7WbOES$C?`eS*!gFaMQnbiJpkf2Qx>JIUei-#3;Y2SX#qZ%BviKkKsz;0GPY*yjRDjklw4OnWT`G7R9bZX(gDcvt)U8GAdlgGTE-c9PSLI<pMy|Dd7---L;u>ond%vSoh$<=VaD^7kfrx*NYq#z70TK2!g0?|LahnzWRgvtgQVfxNC+5g5odF4QE7<nGH>sSGGut`?5LP2~Ts-Tdc+|}l*m`xfz(d<rn@Z$GUgpkq_4cf2tuaL9d_Tk1js9*xN|bX*35Y!>xqdo&U#Qa3dfjNL5&v=}wnj+SjC&~bltxCE*VaxL%Ap444X`>QBMhGUJ|B||4>vGeNNBrZXtO1v0V}#q?GMMfLYB&Rb_aR(coeWwf%V9!?uPzYO>`wbe;hH24=-Pp;SXF`&VBx42n1DB{1U~l4Mr%O5H&IBDlt)NO>0=4r0hO__yJ&DNcP-lW}rOStrf;zFz8{XVW=XWJx4l@!R32`xIeX8eemy9L8#JrQu>_TU0cRcP&pA4xR;j+kIqQ7<J`8f;trqUd_P(#pf`^gam$=A;D+Epq$$rv5YtH)PlHsCsi-UIUtT;2U*%sI%h5VV=7ZPBzKlWpfpus@La!Y^hkC_O05)`CfxMqf8tL$laFSu8w_v%_%~B9>?L~^5WNE1Y5jax-GKNy-^x8T|GEp*43;1=|w{=|8oJ~Oi{Y@MGsnzL=`kIP{XrX(GHw5CcLk3&es~vMoIUw?!TS9$P8EF>>T=i;q=Td)f%vjbmVaXqlD!V<R$i}p;Lmn<WtaPAtvqNn9)OuyihYL0EDeyp{#7`DU=d6f^Zmdo1ylVl#?f^yg9iQGU#<DPhE{yN&e+MX|AzAM!Kr%&wN|zk9FPMtupD3MOGLr#WBCKYp5uNk>tE$8^vbn!Q395%$J`@v^nq)$t>WP1bJsVo_88Ib?v(blTarm5YE(|o-$JEgx@ZtPH&9t27=nTmTucHu!g^@zA9D(|g-TleI*=%NT_U7LyA;7akVXvY!BKeFrPsq8t^=Czgr7L>D3H^NwCHrSu*|leJ=)$Pe>94Ouee28lhB3hqO~LGM;PCfPgig9&nPnPB0Q1mbOQ*S4<T;+7yi&lW$9Z`T2K-^@NaNa$xjV~Z5G<{rYPYcuz*^PE*mU+(eZY{0?9q`9EpEsel09_!gm}!UM$Y%A%ITAuU;+6%i)M@A0b*~J&I3d0eR-B|c5SVLkNmxNyK8a^kN-?M0BTr3P_sj3rd6hY7ji3W^G0eEb2Fp96@_D%tKL7`h*+3D0`epcJV~&raaF+BrpXj5Bb+i>ZI}zqHa@06)PN^*ieg?}P2^cD3K4yx4--IQ0z>F7%w9sIp+r~kqjCxw{E1Lpfg<Lu^)!E@r2~0~gwTOZ(R_ZW?qV9p@9QAH!tNLR+7hUBSFn>TEV5F=FLuvm>=EEM(i9dMm32&5q#_sUjxNzsqEHWZrt20{9IdQKD7!6fHI%pP^+W1Z;4aZ`R7AckaL+c~V?WF~=!--Jxgya_1Pf39^6-y&j;NXY&gt^Mq|Cwv`CXUi<}36X6a!3p?DXWV_i+9hYM+{od!)cj$D7K3m-<`m3|u4#T2T*@NVjbkfpA@TrV?txNHh|bSBoSz1+=vNJl0!}BW6Q2)p`x5k%Xm`BuK#5&ZxBku8H(0DDia!LA?tw*}2}P&)-5c6{>S-Fk=>$D7fc75G}0aA)1%4B{g#9sM=T3-B0uSr<ypIgO~=nV@8(jV*-~zhZB1a+her+J#j0lZ_Sf3V;w3b0Vvo4q-7Bx<eEcbZ!*LHI{VO|DCTk!cRg84mDV*o8#%5)x3IKmK?H6O)K}2z-eWWwC)b#s$wO?FT-Bqg&074FY(O!fL`qk+?&z32kZv8Xxw}Y-DQqwdoZ5{9;q2KYr-s9<PQ1|2Km?()A+0cgtfbAL!W+?JG9&OVf<>C-qrhjN8Wrfslv#h{JFXl*X+){Q{OqA{!E7odKX7`?sZ=u_%NH@nO>cYe5~Gmx8zv*{fqXayIJn52#-f2;OuIWfc>&~_D=NB3fBDdwXF<1>L6a#0ivC{PT#Bz|0xs_Qzea629EV=<kC8NM8$g<DhBj|jXC{h1xhO)Y<<MnP5J?}})pfOnKhYaj5MHQ>qUb$|rQ@Mvg;q!#Jj+#rZ1NP2cb$F}t`3|J*wTN{?eE29*V-3%zDs!Jo87(g5Gb;Vv`dI$7D^N?z(gjT2G0o2B1u(1Sz=vJXCe^b0_n~8ayz$?HHiX^qU2G_>1D#QUoo-?;Md8lUop8j%5O~7hE{Le5S4L;M?zNQZ}|92+iHm7*Cg&19Zi9>agZUx*!>sfTFX--HYH;~4qcoAErx-Ky^a0GZR1*PxNKv$Z4K~(Ls3)Yp}DLL1EB)a6`SDgi-jQs!p#qVLdn6BVVCO%gF<dI%#Crr8V33-?irLltY1fdn&#UU4BZR_Fmb!Z#IGlhQz)st(b4}3)=QvQ64yU}P_Z>3Z@cqDyXkrqqrZKyw*#p#vtU-yGaNPLuI3OuHzpG+;qZoCiUuqf^I_Wf&ILi7luioK2?j9E-JHS>%8-x`d2fv5Ng`b|$+(<JD(;MmFgA1({-#4MATEP7+bCqhry1SK_5$v48Nlh5<@AECj5{OUT!dWX9J02NF=44Hi^k*qe}o$r(CBE3PfZ=NyZDG?h_Vo8`_iCw=$*q9OkkfuTkj`W7Si+sfu0ic6M>!~>1#NQH2*}~2$}#BLY32nNqdhH{x=}pW(Pme0jh?g>j*_Uv+t9;G>J?nGHGcv0L(154hFz$(4*bUI}A!sX7Iqp)240A+A+Qv#|2b$+8<LYHU(#39V)y)_9z{-v{76`by?&g*`G=wO7$wbCeXh%erpQm+8jk6xrw;Py>Z)NfyD}oi$EXXu-kxyLSJ|!!vG^lubZPDNOk3m_*w0?;W^KroWsY?k17B?4Y451c>-F+Tq8j+YoiXpz`#J|%DFT~9bPG^sTLq3U~TH8sPRMyn0<q@`&24xm1yFpN}pV_Hld}IQc9U3t=wtv;8-+0BKWG{IRYjEAp(o>VBF-Q&sdD}w9a=h+bhxC?XRyw&5tMwu_tm)%6JLWycwaEe5}jD!XuHvxsGHc*m`GiXEITS0<H*|&N%Bk!!E<$7CTD{bxTNaw};<d+~r$x2!tf}9j$_OCMVH4QHO=12Z#7k*<=P_)`LRKLSONizb2kNu%eFN=rML}8k@%E>yS+_@16CHfjXMWgXq<MN3;Ghm!`qvi5}r>m2=ph=bT3_9d>k=(5>lg?X?iYp7R2<fuEaAUApKmoz9uT@-+-gda#s-LqMzGM4taZR78=JT(nij$&khnjZaPoVY4@VPtr<Xbo#z&c0=uCLwCu{9G^z%M#toX;Qn5G&^?ETXdjPD@_0N_!aV4ltMbVQLwGbo^m`MhxYzc8)!~E`KG>&(kX)f|Lbx8dcx>zm4@#+gj|HA<>*C~9oMK}@h7B4ysTHfUkyv7_%fv?W4o$*(Heg_|C}^|_2?|dkLsLCmTpWz60)k1!hLh0{a9trPDOJ*0i5)AHSb4A^#YGzDgO)fudg#3fBb9G5nN%3!!B{Dk7HXlDLJ?gX39qSWH&?_I?9fzXy|oe<3kpaZ%5X5dBr=S#I2?`z1u#Gutnx(gvSYUo>A_6F6Aok|5JWOjJCI?62F^YxkhUr2HsK&)PvIUFMUqqIhx$wuh19}VCkN9}vJiTdv-W$9+A84$^%mLZ7JqO;X@#g4+^LRwQxR%dQ$sdjC0(stFPi#wCc#`TkTwAu?u@6UELcTS8+q@Ob0SMQS0x*5fRz=~)O-#peO{f4^}*k0>Wu>{I^(v#Mt5}ZJ&rCquaL?Ky&v>;4*mUaFo{O(j%>);Q>VL{??u|&6#qYD`c$Baiuyn{HY8NIv?b&tASq*GZlOaU>s>*ApsEDK(o-}7szB7j-Z+6O2YJGMHkaNc({^oBg~yIevFeGT1U<-B?y-9h3nvc6IG&4LHa1Z$#fJ)skA@9b_VHgr`e3oFqe&nS1__Q7JFVej`t+(og_i*s-x4UY8UrLXMh6ser_<@U<^ZHD_ydB5LaHyhFo4)*nZ?=d5JyNOf`O)?AzeI&v>a(dVjXYq^?YT10_7EivrSTbjH;-e&i%)VJok>Vy{p~vrixJ#XJ4`w|GHC5;vY-uyz>Z~#ai%k-iyEhF|%um&6~s7nxY&78{WLn))CN4R}_knHt)#M^VYoHtsf$S0ozl;&tWl#i*z|=Z>}sEc5|c$AP`cZ<2yR|r)7_ai_lN?SL*<&IZ?7-vcGMyNQ37gSg<Y=&s8mEJ=jdd;qp=i4?A2q#KA7ghysQI`Ynl<mia>Eud1RVsw2CvE*<YKSJKJpw4x}*Sj?%Y$N<W~p?C~jEx;&<*4b;~Yw{Z9Gr)BtpllPi-KR+>s&dUtQI4nTK@yya@~NV@E9Pii<rUcb_p*s$81rcD()kR2w2rhpF<#fyNvzk9vA)6+CtRbm%*Q6>gYeCEpS4n7&lo$l2xoINMt<)#Y?Vrnk9rm9l&w3uJ6C^><MbKjV}8!DP5VFqLP7!%>2ZZ{(y&#?lbiSJC!HOPD<_N+vQuxD%~eV%%{6UaWi*5=g;Yi+zA8Q{b6Ji`(iwnE4*Nrqasn;=s9U<?C@d}ulI@Tcd*2A^R#vrEbs3|4p=S32J8u#u#YUI<<oY&F3m;YMUgA1}S)i^fk825wKp1PQAZ)eLFozSU;syCO)7T)IC>uuNUuG75<HKZBjNOsySVtoK6Xv%o_WT`AGGXUb6am@aP!D3+9Mp{0Ng7xt;TBOv($$VZ9}N8LaCymYL_}3Vwqgw72SuvQkRY(Zd@h`ExWwu3MLFB#4S1F@o}9Y!^tGz5$sb1!=iObs_fxV#c4H%2jHk}%#0NxC%;g^}9`m5x7>2sx@t{N>W0<(f@G&3E+Jq#SAixF}U;qFEAW0cyAixHRTC0^<hTV#ysAZ77BjhvIS1j(5i3H|IM%-Uwlx8;~nv=wC4n=5iRQ{t$rt<t858*I_(zMm*<9>qXJ0x5jR(t^iLF5kLXgQO?9gy{)Oy|GD`R7m?8yZVD6*?L2SgeU0F5kI4hdIsR^1DtkCNCh{6?4y#&|kBVb<iWRNj~f`NLHVUHupUAjn-6TFMOrJBG+|6hfZZORffYxF^t!y64vPNc{_wH-Gl#H`%Rk-4h3l+bxukcXz##F)}IFhK1wz^t#kCkM{I!CAb{%;09UXNcTJsq?5OJs7DV{q0Mbg5xQ|45WUeMA_TuLsiG+%|XP<Td9}RSEgWF8B6W%e!#u7Vvlz%gs%t8nlWwzgQ>Espd1H@0e`7WF&w-`k`vftt4!vl@vDK6L~zUXQy+AF;yn%UK7`ST%u-ifkzR|NiO9F;MK*r9f8acP`!EAveto;QP#0%3`~K3{th*16n~8#;||jTqZ=-KLvQ`fPX5>0gLVs|9uO{JBRxdC_k+_t;{Rbb9nwYkbq)<Ey>x6guQ6VZ~CZxXXph4yhu$N}-WjCX96A6Uu}}S!avx>l8|3Kj_g?CJ?Z7KWK63-4FK(BIrQ6i6sF8CK05Ezv=O-x>j!ZsBE37Qu4tTXYZVo%A|CYxHC}*8#Z4+-s^N26=S8m_UT}4^*KA!*t5Ov?iOdu*}PjjY|f$Lqu%XJ+LV&Pp22|(VG#GvfbTDt-k`VYm13z-=jahaa?gDY?sF<Sjg!e?7nT(aIa9xf<uC@nq8qGOyc_$ZPPXf1>Y|+Udh6M!KTqgQB&AVSCOzS#Ko}u7=%lQaibG1HNP$qBGNC-m5vmqhsnkN@xOOF_&e0v5I83$)C&O;EP9~LNsZ?6zn-4}=HCKjBhKo70(zPWi)(69u?F<>j9Gp+61Q_|bngJ0Y0D~|993CnXNhBhHI1Ixqkw5fd36l!XB-B7PAXE_{L^9MMWIzD{7yuan0|WrL;myJ}&VL;u0FFQ;5KLNWJkZnMA39x=YcMFb*+%+J_0HZ;wi11lJe(R<s))^qQc{?(x{uv0C`@RDH5_O<X_Hl<go)X^77IrI2>s2Xa`!Oc+JGNZML&$*0?r{;BqPp(g0;wBI?<NUR-;HZ4^_XEi3#XLh7zr`+*VJ}I=E@&5~#6d23(R$8dc%7+=bQLDdf?9G%i$9;F_XPF_8zCwzEWjeEaKqof~R>bDLQF>>La)Kh$#vYNO%QddZhLAb<+e;;V52pL^WaagiOV?AQK{)fgy~6K6C8uZ3(vVBX>KEM9^>_CN@su@6Z;FdQE&pu<4Vn5c~a<zA^iFb*Pl51(I1yWYM$9?DNjGAbmpxT}I13mcUd^httr(g{+q*J6l)7YO*$LXciG7G%HL_v?maa8c?|6m~64;^sJrHWV{KaS`mBLm}T3iw2lzQBROikTbH+`}VlHFrJ%R5Ds%`$>zie(v`Ml?4)Sk(=G@S#cq`X#CzR?Thn0RYo*lS;b{6f0f2rXNMh%geq<&`-0?Y(J-P<Z*@;E`e;)3K6AU*%c7ZO`A|=TV*(v0f>cMj6$7J-CBl+p5*g`=TTH-`8q6+T4@SvjsqxPK<R#+2fZoKASkHgEmFArOh7zd%#l`2^Si8JaOfgmcT(NKYq7Xsw1;N1XFF99<dg7#n8#+$zFd0Aj3<$?l%vygM>?d7PFUb7&IXGwmm0!xFhhyB~c=j}3y9+S0VE}}p8lej8Ys=eCQzG{mJZ%2m!PW=^$bM9wi$9t7~Uv<!Vn~pgi>CDoIoC9JVU~4J>yD1~9ViW1%-31c3QrB@vDH4bep!WItnYKHCg9Ku9ZX;>u<|H-Ldm(gIn^;42VeT^8j+z_i7OqNckaHlpG=zw&m8B(JJRin_&8w;{w!9ZB#j(@?nTJDeEt%H7y~SMJ=8;HPbvn?TysHAVI0#gDl!l*W15cqTvrX=iuZS;D-_eHxG}EG4Olcc}YdQY0eWvkt{MqZ8=96PR(_Kq%PiQME%}{Nud|YiZFE4RYzt3z1{lI1MOA#j^Dh*sJIZM`dN|(=|C;s%hcjAj+F4=X^x>gjxb$xtnJ3&%wyFJwP-JNb(19UFFv?;~5siF03^)xd*Gn%a4Y&g~_WK13G<$pl&3+VUvO%#lt9Ijqni?ul!3qsQ$`^-+EUEw<lO=`~*puaU=z?!4@baIzy!>&VTSK-c2(UaYJ2%;B_LOaX^nIp*HN_i&)ih8g)B@{OGcGTOx8jTTI7_19im3Bo>MH2bJ+8E%Dx#Yv#vN#Yp-_C)Slukbs*0qhE=p#tZjpXlw<@C-s`MCu&n4qg<dPJel>mg06CX3=3cu_r+4Ej-KmWP){YHNsCxit{M?WcI-9HWAID%|J3a=suWev<`QtYGxLn3l8e0t`O$037&KD`f&F_Vc0?K|@!<KWGF)ERF~I2fW#|rD!va+ENS;PV?qK)EeWvMt^&sKa4vYYNQQn;Xcb416hxhl3^T(8D*aW+xPjyq^8jRn6i<B43z&r50A7HnaDHS=SzwXQ3p(V(l(-v*YcvR_a<*|K)tge1!vLb_|jlyVp@AdZQ9!Ax>6)T09O2NmX^^Z8^9RBCl%i}Y-`qN3l&NBfJluwCkdtP5;XI}t?g{$i%*Du&TeHrLo0R21^rMsLum{A%6)Y*g&ri277RW3Ro7=LBPWd#D<i;@q)A$NeM9sbTYQcI!)cT*E*%U_wJDx{8f-Bh|C#Fl0FJ*pIo&m=39e<$T`m;1Qx=dgE3v4j-=-CBKJ8P}1*D!HfCnV*8rtiDrsCcq9-?uKxZ8c`VGiHk{Ih$o&h%uQ%*|clxonq7Tdj-!J9|+3zqI*T3ubF`Kvyh4;H<7Lpx&)c-b-y_6n+0ue81}#u`?;C^jgkSEen-7=&m24rSo&?pRQ7wr}KuWvgCGkjYWTib;~>sT?(x7?`(YTUeMM}tuOmDPgwuG4MF1ueS?75TLNt}M>Mr*(_hTqUHO%oGz{-?%?c7k0+l@I*`oig%=yWIS#KQtDs?3(LmFBTDY$~R_@@VpWx1#l9wZKTCq7z9s<lCOjN@rkxIYEhAr$h*b0uCS*Qe7HA|@vIAKtR-o?&$W$B(#->*9L|$|+r{3kKUwOh7lx7dd^CY;HQtNXku2c^`Okw*uj^ox1lUVJ&t+Q_PEppH@y68swe-O%kt$&I=N(Ga}fF5)ZP>6bulSrz<7W-7H|P0Cvjao--<#F5GiKO@!W51Bc2O!!b4Pnfk^HT4R(G*->$=;apwnE?!J<Zb{t}<DcY^LhxlM94iD1Ird66ZJa3Pw4qfIqWLEC{t_MG*y`cAY*S4Ymsc_smwUUl?e_|UEoj%SA14zBBP0jaRupw3tiqqA4~>XMa=d1yK}2FV&U-y~G~0M)9M(54so}LNxF8NwZFpFU!CE*)r^%<jG#e@n$7Bl{XMVe=U#RxwF{%_<88!m@t78|2Ny9q3GxEfv)XEr?^r)n)>S(S7St?YMqTkB{^-x6wKMgH)=}J&EbU?1M=EgglA-Nz#WEqeCz7%cLQFr<oG2u3V-Mpy-m;E+tl+aQ8JY7U1u>MR^vz7q<sQUkolR&TInv8vOtM;zgu+-(r#~4@6oPT)}o86#6VA~AeNvZ4eXk?9rMI|I{-vPVKpUfvk2`bQT0z1PNtUt#mN4e{Py{hCL%uP%k>%24372iZl%rX{WXO$3eqtJh&XF17^puE^xG3k5o1GjBLb}X%beN|qRoN7ZFFu3jgA`U<B;DV6qU<^6R<5Km?^<LK7DftE&7xE;x3hC{mH+u;N6_{oOwA+xzbtLN$aRSQ;fhI)WOl1fYuMeX9p!DAa%+a>t@U(;{px}SsJmZCXaK+7uhrt(nsMLaP3oLuc#6U}6X&Co=ptmXTx3VqfD%m$OGAFX}f|FN&MS#U+mXguncxb{~i(ysDxV3X)kgkzu)ixX*@Q;)@mQz3&*Vg!-Y!urO8@1PAO#ry0!bOvnu~sA-9qV;j`Xq}m2=+~3XhPZ`2)0a?R3u^v*cHiY@z=O%n6%Y<C54bk%_(72uNn5IXLyjH5SJ7tZw+`%EXI5Z9nn`%g4}aYmw9gBspawSw59B<Ve~=FbUQ|d6tO2^hxb5bA%{J-W*Z@8ZEfw~&(Qf)m%w?*PBeQ$bx!I+33Y~Fd{oxAAjvallx&)s+1Uqtp~Iz`z&xxxU%1y&u_qnLT#w{iQGXGM(v@%Hxu__s;e|)l8->Sloc`yJkIpp_&EN(}-;L1KbVRJg&Ou%R`<?!fj}N8e-U|{VEb11%O+*t7pAB#dQKOw@S}a!6JGp(!qZM%>1WU57Npq#wfb!r3IXtVBp>@Y;vsdWku+T6mP|IX=GcsG`@oRD$g+^3fCHeyc&xqV^?29pvjk<esRSf~lUY0O|?~c2*YQ~#CD&c74x9t5ded7)^>Kc$_11SndfQTqXR`2rbnbYy@SYPFz6CH1tXm0nZF;z<DLnn-y#%_`jGH2gR)&cBa;p!4+$E1*yEU3Q&Z6fg50jy=IkQ8FQ?*JB(Z2C}m%EI>9Ben_%VNq>JYoUN&uvFh+_@gcRXZy8W<2NXmsb$;StKv01Cnty8B%?K?%1kym7~cuNb#G<sk<Qa?4#wZCfQ$rZY#cLZ+GRJ;dw8iAk6;%xU35-_@^jQi9f_h3jM$c<bBK$U*rQ_XGKlSiLqtXr0JTtX1r0}ppnz1ev!mHNG?Xm}om+00Dd3df#Nt%lFV56o*8yGBJ$tGw5sz+l@<$Z#uE`*gJT0fwO#KweL(37~fJ4+7XJn)H`W!CYflUd90S%&OT!W#geU;(nYvwzuYDI5I;#QFYY7v#Tlpqv2Xt92~92*$pQwg-{09-ZVz8CaG4MU>FaGzZs$Ff&om49ayk)i(5pVUvRFJDk}9pku_x8mF|D>4rQ7i<!xP8v;yiA3>AujtH&6ahg#hO$co@vy2Fc+l|O2^@M)@utNZ&z60r@iAEf#0m<t`R?9d+7syxq+;ZDp?`|n6QKGA9pO8lNje|&UECF4kv|L+>z{K?dSq_YO@PO$<!HwLYzM7FcLKN+n3@W*8)h-3mtA{QkRkA1_}4MV8m6`}_3+yjbxzYKHqmFPY=OafR%|{-(0Zdw5P0jT3fd|!7;a1i4vourspzlj0b=<*n*Tb#T$rAd0}RDP281E4JtB5hqYtY31Q6*YQD<>UmqQCXWKz~DcJsl6L<j+7G2ZHg`l%Jtq8Fr7ZEOa;=0Dm%H1M^m-x{j4u7fD@%#20t8y-{iAV(;QvCvwMgQ^wHqs@AF>-X(ZAeIw11$2BrSi~a}H@EZ<4C+%h`oe$~j5<7`NUH|}gFW6l=AUR`hHS+5<IDb`DE+eymOo8LaRDKZkrv7%Gzd*Z;Ihl1*tpYN=Na1N7WzvF)^X9E8Qb+&J?vjJ?9g~JSNmthBzfd?qS1%sT8(-CFV;DKZVY`zi!NS~4*@t7SmWxhh#RY?G;lxP3j-(xN3;ZH6^t~S^o?l0^*s-fvgIY)G<=DUm&+)S5bIModJ95>+2Qy`!B0N{o=jqK0zaZd;Lpj(xw1|{_5dOXNkjXN5gBDr_b0+)4NotR)v0PN6P`G*@;Bw_%#9O{I<qWOjG>_4VNW3W*uMtwJm&c9?t^l+7CXBNz;&vQ`Y*znn89v0l7$inY*f`EgL8L)`u4a`&mW-o7a9$S&gn*!uXhCEl>e2V=IIAxI6hoA{T&&(%yOFMd)QXAbKR8K5P)ZZgosBi$QQ&eXDYC8iQ<O-d=5u`s|`7mPRJ1m!=q`D1w$#1MrT~3Ocf>`Yft25x(3!Z_LP}IYpwlMRZ$0ZsRwtEFDga$-vJ9<g13UY<fa-V_nVe+EW8*e4UfetJWA8bob+UIYs)yga-;|0+ydFLbOLaG{v9EAP+oNMnk9@dllCJ^Hyt`IBxR>FHg_Ce#trw((<+a|m-x~rx|RtIBKU@VNDI1SwUn^%-c|F5B}jtfN==yv*8Wg?sF3(Q0#M=EI<6fW&fCsX5hlgsC|d2ix8;*7yk&6sa{^c@F(jvG57n{6h%qH2)@w(Mq66E)zO-cINgo6OZ5ixg3OM&$Jj#zv-Ou?1k~sELom<J1`y415BtWZyAmLqkGW1S~Le5rO(xX2_M&kHEmrkR7K0{VS-%erI^wkR}6!)6>v~N4(ADS?S+$_?w8(9a?K1Co$s;MDrmt}tI-Rpt;k**zKMwaSN$WT#v0yH&X#-Bp+ou8S@d%N~#QhMSseo(Z|J)iMVVBwEz{$0eqhcpOCh)n*S+@-R!93VaZaHrYRc+b#i7!Socu&1%q`n~CMC^7AjrFBIM1@|)ER>685T+EX%+Bf04l1MQN&ek8KjSusBOWw}e%yV`r%GxR_e!V?&2a_eSB-J>5R-C@Ho&SPQ^?S`NrVUn&$`1{o`^q>V7Q#g?N~Q#`MDn{evtaAsn;0|-z<bRu3&m;FRv!(Hu+aT$#TjqzU`+s{VuM2tI$CyMIqRG6ToHaI#ZWK7GOeR$z(J_a)M_!h5_A@DlCPZYIhbhiP+#HUtW*f^FWjCPA>ntQ45dUI&s=9hFQic^qI;fgEsRWotYP*5RVrLqdk<{d!;yuuhg5;5?kiYjS3wTopg-~uX9>m54^1wTP&PvxMx}%$<c$9o9`Mqvo7P5&B!)72#pxR$AIklsdE;G7T1Wv1aF{wl{41-~jqd|~mVLGQQ$y|O#h2H4upbz*3RKp<3+K1Q;;IlZZcS}4!-A7i62lE=bZ{_Y`xL^6)lePD1aewTlQvF^-6A;BS|K%p-!b&Q(czYPe5*4!e6iZ)PJpp%PRDo>5m9i(6Enj8Fz(IhlaGUuEG-~|mTMJIN$VDNE2|CFkvwP3x#iEf%Pky>;QrWAu>jP?HD12M?h4)?+voCa6PS+gras&OqgYKl7D}Nv0+4f6=|P)*4w)B$$J6P#;urENX<vM~V^YM|v+V;0I521JIAZBMdmIlgePfVTKPmR8L%67&(-MA*kR|phdAHTH;LG*F%@CP+Z0Uur%8@uPdC0*0@b&4#!s@IA3*VyDc+FWZ@0FKDbH$^&7ZH?d#XwESL|6M^_R8^w;)l`1iw>rlnvxh+A>*;du@AL8d@7Fl9!VZ<7_6_*w)V)=+~o-ogY~DEg$d;z@Ck1(2^;C<l4*6RE<L0P&sU4tq7CsWsUf1nb5`qu%Yyhamc>8iB?^mDZbP6KC5OXLz-e_yXN@V%PDTtu3jP4*is_H9A|QbaaYL?f_$d2;u%+NU^j|o%%aZ923^UhsU;-MBH}k$-FA3IkufBCLm!g0EP5<-@*P1{ned$ieFQQLLlS)EaOs3H5vp_}=wL8E7J07fylqE}vPw1Od7h|4o{LJBa?EH&b;G~eNa8jj~9YPO1b7>q_41SrS-&$P40hN3N3&kdA)T$9@Lm10ITo)<03S>r4EykkJm6APF$sG-qp6;c_5)}U=Nj|tOus)z>0B_LU?T^0`0*W!7UoFDPfW9c<;Hdtx1odj)Rb?iJip8LP6ov-GTjhbgeX>(e7TOG<K63z`#JFX`k*h>J;u`FjEqkGJM76?}gevC9hyp>!@GOPxb|_EZUNrMW+^y)_MxGM<f0V#dqNPW|Ko`Sqd6-A+H7#N7g@04x!xVa#3+BX7s{8u@cc7gkj*49Bz+vT}gq@4aJB<N@O~yOT-j)DO3$SnJEa80O*bge#2kd8AYB<SXoFDZ;cn896l>M$9g630vG42Ryn<@-rQs=4Hu*gW9;_j*0Lv6{stDT`f8I_TW3XvNL&toN5oMbCT{Mzr`3%Ox@^3b~pV7HHQ4;dV2mMMX8ZE<;dkQUCmJ0KX7$Rz=t-RDB9yMqzOn-W&#Ibmk+ao4?TP}5!u7K{}YpC2jWMe6Jfy5ruzdV*IDjyVyf8+s<i%8FdLk9lv9;TNFL(Jxgs3q`|d68{TcvnqGGMcM6=vNvIwisn-KE-%2XbFrlGEi+`wsoi9r1*B<hOjfhTKko@8YH6go^05o<A8~x3P0xThQI(Zu3Bu><tOWB4Ugl;_U4oR+6qcaKD!}M2*rXOUexJ*d&+4DkL#DMrr?()90c;-&QuKB-wu0T|u-k1eN2EK;vELyGbu^)evalQ~R?U;3=?p?lr64gT4t5{OjV6Xuj-@@Io2%MT*H~+><#v&I8^OHYla4J7kpp&Fsy7D=7DrdlOdCGFOFykdS{H1x@~d{e-!#pRaMGz7jthqmSQibXnMO_@9GbN_%Ki8&^k;X}1s#D@eO^3-_dw+90~oqgK9KHE0}fbeY|-9<{ac`g23~MTpEkGkP~A@Ei0TLMGdH*R*Alyz_QHb5p|L=u82eE7bxkY>&hk-C<;T1&<{nQow1!V^8)Q_u(_gjziTzQc7$r;=I-8gMN}3hqbv-b;I{Bg61SSMC;{dYSU>scs9I}Rt9rqwduxKFadoz!S$xout_F6kKR3s&wTGPGs$2@VKws2TAAivxUniqG}*kS!oy<9rRDv^%6&PkmIa>!_Op$Qz`%(6i8%8?2PNfDx^=e`ZzwVB{NcS@0Ws-jE<K0|>V?3c(e$cOZgm@?=~2an0PpU_FmGZK*E(EuRf&Oy?db7MrM%;1B7PY2>TZp6mzvT+|wYtK?PS7hylwG<1OvR<(pB`r~rwvOmJN|gX5YRCs6aRJ)kY0vN3?i|ZiAh@A=Eoe?J=noK*OkVr(=2eU|1KeyhQO<F`%Ok)@aj)uu*x*g0O{LDM=YRoIb`N*^eTSMM>^}1O<GdEuoYOr{@VC!q>-ohEdqB=(4COKKVIA!vb6Vf!3cVc=QGIL^iZSbs=48&iFg!JmzCc|}fQ$FpZHJCMqp8|%s#x4R1xyDUO46rlZg>jltaY+oEQQumdHSPYhLE8Dx2FxEQGE2DcwVBR80Qsut$<-Y2u(L_xC|54OimxNT)3YWAsf1{Aa;y5Yz_2Dov;NMzdnL0MTYYoNB#ISaXiFpjV_?n8ifGr{)@u4yh__L*diGTAU>CF%>e4$3qmXb4NkN>%$&p}2^fRxNd{{ww}fSDB{_<hnaPm0xfhe^P<x&KQW^Y0H~w4&oZCWHvaPyyN+~ih<|z%Rx6C$3CB^N_K;KK~w8~`7>R`u&{jgE`hMPkQQL<3&H_wFyXmEBsF=z}AY8PCN@(XdP?!DH~)j~2moXaBeU-co=8bLnTw=#|FB@Li+ku+e#iA_dIaobR5h??_@f@iYt+LaYsudc-)HwC1~`qA-Y1_4P5vQ<bv{!e#(uht)kupcNt4md^kG9ULU9XN<JMYEfG)w2KRAleVUH-+V?ivNeOdN~lCVCbcL6+9~qpjUZ&l^;}kqC3p1OK_W@eMobY$*p>4AzRK?d;{R#CuQKDCndech(U~Tt0QXYT+oh6QLPVuLqQC7`X4<QvEP<DCWsjToJZ4`17FT~Fp5x39T~2<6oXF6t)7FWo)TOWNQTfH^jbZg!YgVV*mArkLY%clBp~!;%n~h=CxWb~2&GUSBS5;sDrn1f9?%)DLc{r!ZHHE%^kBASQHmw6v{wZWgc8Iud-pYHx<LM!kR~n9&;z8arR4AhaJ&&>FhO<8yk;x8We<e4#1-8aE<R3%4XO_GQnCwBV9<%@5MFImRG#7VY&AjK0JJnCk;7>fWTmjm{&H6F78Se(lVb$cBo&y~+L1a)NG1(aJAiU;`tZJUjl-ac?c|1vRFis7wk1{>l68DXx_D#BFe;vF$Ki(}CE~{ug_Tw3ULZPLk!6)&sdzN{eC>H@4hlUVNbvShedh+^F`acIJ^js<zv6^TZaLB9(L8``+3fWAi|ryNsG?eQ=ER)j1ut0o1I)q^&Gk%}gBgqF_^Ry(P6l?yC8aN2I0f)a)z9Q;#lyL??gV9mH_dO%xEuh?)DDtiHhBPl9CC>J)JEqK8~_078!h)RSok(}F}&rvb+sl@sSR)P+EDAI1w4Q~0AubsGcXxrj6hdz9C|F5#};96=roon9LKVhgF@yERr#5hJ>kRW9i6raky;7m^ChJ1@T?7=*|b^&MRQA*VE9r>+QW+0rFg)ZhfT}h%~!Hve((b@wpX-f-AeQSLG>?*;~56#Ib3xv=0x=@?TiXR)qRvFBxKaL+6Pf-OI2LZ%4*!XOaQ%90l9J(Tpse&HcoW`i$(9TnD1!{sbXhczk24mx#RNWJA@=EFjn2s^(zw<Z8M+F5y-;EELk-pG}l?4ZL@JIxq>SI=Sg5G)~gbDGUXzEyKl{dcQ8Wo_8B9pj^6BeTVeQKvFv=fkQ#Qr*tLLWu}PjddM&U01Wa+klizyXmzL`r4nxO-^BKq6@}$zJ*S~<1&Dw&(Vx^}t>~v)1H|f?IXun;s<;5O3J;R^P8mfdDMzK<d9TO#Z)6o^RF^=Y`U^WrUM26AgZVU5{8$E~wxV?hRo=pt2pV1;*6=tiAG9NB6^oyd&2EkJHr+t3!7rX`K7+&$Kb+7fjc7Gv$@st(z`XJM1?SspcA+X^Xl<bNm5Wc$2@TahsD7_N@jHL@Xff-SMzb}Z0XU5kC=7`OyheBpUTQA0dJ-thdWr6(=A?5EXBcOe)JeTVxb;T~VrI#p}ZD=`FW_u|H8yIAUm*pqwP~Y)M#5>hGLbJ)qkNhNAFWq6hwt&o96PCI{(n~8Jz|$!j$0KDQ7Q9EYiTvNGo%|X}Jzm!J7%IH@39A)eP<n!uckx$#EP<|t!j-IlKbG3T4l7>yCpaCa2Iqa($3lYPa;$1=Gs|82d~&;E)vEs%h@C}9E$P65`A}i$dbxy*lSd%Xdi`X<l()VW^Vo3$OcbSc!Wb0weDhUf(^oBlDTSq=qoGa$M}PPxxSqp5$%;WlXwGjiS_X?T<EloKgm3aJ^A<d1(}tF!vAT!Ur4DXFKDtCIvIaKtD@Z`A8e(Nq_$Yc9dm4!wFue!iDXx&om8at&rfa9n<FjvM+ivZvzI1&ZEhcKGQQBFNfgbJ9co7{`91C^m)#?$TwWkb9rRK*}_BL*>0{klEd^emOr`Z-*00iGsW28qIXt3?Y(d$eh`@(x}TNO{|5`@2Q_Xt(uG4OVlg={s*^TlBv1SXL;twEX&j5rYUz<O9&yO3TS){>Sh+m$3V$Q>glaQPL^e6Tl%eW@;~R6!(FK@F%K9E-o4>2D;;WpNXtsGB?aHpe?pvfhe|$xY1j93I%P)>e?~j0|~-yYNREbp&Ub+$2DD>ZS<6k_?0Dsg}B;I_UFZbvJ#1tJy6f*I^uFGyttOQyEpCDjl<pZnKZ3bJK^O@6R9S(%~oNSrsp!<4Rqw6UP9@b<Q})X&ShqJ(S&Fv8Muov4%ng#1g3yp8m@IO~qInozm?1k-RCWn-N1T#Hu;$ztHyxz|dmGkpIkL;t{vntZD_3OJ^1~8`R9Jq~RLDRyhtClB7vhreWhaqIW9rUE5ET{W@|E9_$Cq7I}T%Jk4FnrwVexZYS!HaOhbh&aJM}KNcMn7{wKp*dAqMfSsmdE8`rlje=k)E3PavieYt_m5H)K{*=g6m8ZJ_$<~}cn}F@q5xNHxR-OCPG|mELPOE2Gk#eH8H{Qkp`lv(Ab<4f*KZUa|rW;#!!%q0s)(>p7Qi)=Zzjy{bHd$aD_x%{!WN;aI``JF0x&SDcN4UVpe{l}J?}@C1#L%-;^j_j2EEFHGP);|gho{gOBz0I{W>d3@%~7=n|19%R5_Cq}uy-Qt@Vq{>@0g?mPNq&oIfRAofbQB;Dgw_etbzqL7n0Yq`=oEvU=>zvW5H3~VUY-Jpl3QPrB`DX<SD~)qRy{95nzv>B6h}e3$MPvWgTX^%Tt@p>w*)#T9q6QOKE$^n&bg+e>sR!@6GVKNCAk(_Jc712R<u%XtGVXQ<@}+J;5gs^aT#BBK;=x2jK94e;At5o$le`k5tmt3;rScu?g4VLFsUJLcv5s2bK9rLjORWtAlFj8o<PI>i(_VQjb!kZ#EO$o6==tGIMAQtd0F7KZH_*7l+D%GONe=BlwCot}`uA6x?i=Q;o1`a_khHLz(}oGNEFwN-hs0**4aAA@+<N6)8g_?HBCt{cz}%nvy@E0?Z%=JWiV6Akz{51=8CRxS-RYp?hb@rp-r_Z_q8FRqy~?p}NBnMFH3^>J`h)-VQOFya~noZ64XiZNCb~wx+`5?J<ZDP(vp={Su-`vcq-Ly+7oV90zsod~Le<zQ?EBgXk6;vW1XS!UpKNhTXGR>%;K<k$xWke8!50^DUu^nE~&{Ki5f5+Y3VQ{@7$HHc$hbjgD8$;B~sdCl&|N3lg$Uff_EMn;l@HT46zeUa+)rj=m!A_zX<rxsHsqCy`E~UU6~-Ohm2ShAc{Js;`F;ifzW@SVh@xFQVYwiA*~>q@7pz#tOLB-NFor2Xm|~@*zk8h7d&9K!Ia8a0rQ@f7x9BlE7s^dkC)Qq!}4BbS@1TLNsB}GD|?2%359|ke~KygDbKqWj#L`8Q~zsr?u>V9UVLd!!DRHa8%F<7&DNLWD$mNV&Sks>@_s7(T4CPIJD}L8U!xt0vX(n7+v)dXoojUa|cRPVO+kfSJ9!7UNV#!C$or!o^xr(o^IsYlbWH$x6OVZ^J>(D_ZnQ%tmA|fxK<kD?D2dy*d^2$s{>2L&KEk)#=)f|I^1ENd_ENa<P;#$V78X7i+>_5Mm!TdAXK12ay%79kmz$|v7{$~l^``)a>Y1VAszvY)*5AFh^|rxjNi^%-be}D04^rkWk4ts?b-ydq>?ZRN`lrea%v;{Y9oI!FhpGQhgzKq9muFj{c`!7qG(HEGrEK}=#`2%Y2>wOnla|!_1c|hg3%<b`#i+3O!(KV%Kt&s$e2~Ph2C@|YMw0#1U`Hr!8`_7)5q)O;5qt6HrgBpzFj#tNx_N6bl}|?>!c+F0IcP>5u;^09b*%Er>Oa2VhnKfURX9?IV`clD&oD^pbNp&-k&(SX7C>r0tKnO<>VD>cF;z7KOwkWs`IMBp5mOf=03Hod7YZaalR9<st=0>6z>|Q%BD5|f~33dPrEoOcMpA@mV?2T44m;KdenLI%}d>5!Trir7)2j@f|{J-GNGKO*n_sgkxiP-YM{GtmvIbiz7yd3i!jg7quzHPoYK-sCL+#P`;JrYaa#a<*=cvrhcFPbd2G&8^U?E5p~Mf%H3A^N+c<M0dCZby=+_I&sEhakR^J#bsq|;C%xG8XHehS4f~I&hCfHKX_~}vtYWWO4SE0W?8U0och@Bz-*9?)-(1Ud_E*KlN%m>B^$kVP`idQCwvE1F+0b9zGXllcCx;3EDF%3Qn)anyJ$ccQHWN(C#uBY5r3u|jEc`Lu{SCMkTC*ari3}LrUIRWxt^L}tdc)U*=I-5z4w@s??)}8y@OLYs%*(+_YPBz0k1QTDaaNUf~bV`tG{!@8I4u#fe;L0TX7zm8$W$4g04V~DnJ;JOg66<%EKXG>B-`29`nN~EFHgP_v>1(f-`0T<o?%=MsFxA4*mzn4i4Z{j@xHp`@Yi&s{d!kzUcczv5h8w-dh}paN2&Z9^q3T{EiDjB!^H%X*3y%f${d!P#qIf0sSE#?x={+8E0O=llCo-k24M>Sa#s#x{XrZF>ct<UiR{TO(LjX=+B18a;8LjSg<fq@0s3`j3Db3#2XIfb0_vm&+)tSiBSdfT!U~JtOx7cmzs$hmGZiBMeWaQbP(Q^AZDbx)7iH{;*Bt3Y1KV~>FQfdqzLcYK<rwA4edIz+QYO!e@C8HElStle*Y3nHimRa~hhoW#mSKN%+A&o&sK*gO0L@j$-D+E;l5VE7@^?ui6hJ|3zP<ac#R7(uBnYATLiyiCeAIxtXdIr!ru=|Ezx?^s5N875>>QbW!tYH=K$dHt~WG1H}HsHB%R1M^)QI|iCNQo&;+a>nd1hKF|;R@(QEZ&6?9CXp?<Q36Fs2n}iOPOA%1hCD?BSY9u&vsKnIEqXC@)HB#!8bK=s{Te_i#?THl$b#}+VSEJPgEIk`0|+AQa4(f5yAk&Wf75s>n8YFfgwPQqu9^X2U)3t9DNEUUl#raZO8~dIGq~qQEOD?#9c$j?J6aplBo5Bl3S#Ci7n1|_B*d|npui{>#!Xd1{naRsBPH=JmtkH+@B{Oh{E=DKgX)9PcT|mGYw}3>KNFlDQko?dh82JMz_M+9GLlaVKP~B*2^*W>ml57S7k{uZz+i7{ocU%Wr2F<UMbp2KG@GdE3R)K$_<K9#RgK?Z}0pJ<hXf>*$sDCB<pT&N!BmdmERLyVm>krZAPMmFi+e_3$_xUndw1wFF8{$rOZ<Bl~GFl(aFHqCv%~{XkPQ6kG14K65OQD?CAma7OPw%@7}%fOzxEX4V1iF23Zvrpj(Ip-{yaO$5{zFk1_MILKp5UGJgo&%1pe9t;D7v-9sV40S^elX7%`mcPyO<3#yjoHyigKAu|}UnIiNc>HE}<(v6?&($cCRxm3Zuso0oS^Zycu3S7v{4W@myKZCgEA#kdVAKI{d>q1%aE_cZm-X>;On<W-!=V4LR*$rentt0wpjh1rUmKZI~xC%E*#qIfN6HG_mhd1x;JoYb5cl3rBvAKC-kbsO1^IoXQ>7@{K{ld}3Y?=mvX8KGV5GPjrWi<gha6jH36EJM0V8oATdm+@tP#A;ee^L0No-SBbl=J4C<(~uqL}w=0bn`P9Goi}#R3K%c$wBYRzKkid&y&InUxF?YDHtBE55hi}PjJ8(YvX&w(k?wlXLpWqFh?p2X{?5P#Rj+GV%l$pyB&Nw;PQYKQj^txJw+T{htOBdq|8Kzh3Sanu0HAlthR{_norNqnU7ob6UGEJNOeUq@8)}48w`jAF#>bA*gDl(w5yVm2NpUfz*}l(Y}~>!DZKPH!&j=`q0BIAvCs>G+1yhDw^A(;o<^6`ErTq*Lc#lFvRmcPJajrtJWt!AMIJE(o<}dBipRaP35g`Q{N1lh`;R7z2bgRj#jfYAQ3raZ{0(zANDr+XR$Kf5K!t*s|Bt;cx!GHoBzB^T@rWED&Z0uBm07fN6eh`AOI9wJ^u!V}-p$`G2wvwFBjDOBNbKWbSb%!7_O7Of=I1;x8Ji|rp1=<+80gy&A4bJF1r%^zEYLF(gzFJ&;mNhuVw_9vdsB9noRlz8l@F?c!Xf<|FFJMj4fLY=Zdl(t%zhQXM&IjHqeY6ulG9bIMhnivNS1o~t`#~-2B_-Pvq~MmJx|PiM7qTc1^1VAjiT8%sSOU^)!nh|eAKZ8;Xj1-n|XijM!_H82m~<z!dNrw!7Cmx=vZNwWO9GuNC7F!1i~b!0VXc_o%$k^iWx&~|0?p@$S%Om!;ENx%OC33{Qy}{e=;se2^4(Rf&u^~BJ7DQIxHPq<H)9>l}<+f1Hqil@8&T@VJ4T)A&E=DCyG_1=d%aOs4*#!aT?K7&l**Tec#2prc-xMQu7;6O9~C*vvmn{=Q_(YM8@?-Jc%H5A38Cr>q!Qkgf}{_4IT`x!IQHb<PwN-uFm@0emBrVhD#-7z|RHWc(f})udmRGkO&$|M`*2W5R2uzxDV3_=S3Q>(S^pkhz7<v_!x%ro>)Vra6Qg8IMnzE41r6RSar{IqmLeWKR~oMHtkHoMvY3EWUSy`01e_u?A;aMNLOew_p_O_c5RM)n_e{t2nGR;s1QESEjhD6(G>+?YAbCQP!oeapWnaPB{mygNP9O#_}iNx2%%|3cEU<1Z4p9p*lW*WN`&sy$bNO>-iwfIskNiQCDip(?5M`fnu7@i(Ifa?ajAsN-wMAB>4aw;8E=WTvR^{2{fXis2`$&sDy`T)<~fF)2p3um^u{D^6BM4b<oGDpaXDl9yjYZyj^YmyL_ul=fR{udI@6@^(9qLV=IgJSg@M9H=B(EbKJ@@YTJehXu2h&MEgl&OCuDT$>j^M0fzy;j>F+=7gCIHI;zOpo9rwb2^NjH*vgm^6o47c(pvdBi)%`iRU{I>e`z(y?GK!M3T3(^CsbZwIpY1GBrPN42-iQ}aHXJPTyKR|MR;Sn}3$?Jv*`N#CD0J%aaMCcnKnvRu_R0AD!1(#lt#@!zf_sw5xFlBKNWB539=5E|O0eyN87f);MF#N0h|pD7H1xs^%4&`JaR#vl8%d!$L@iALFpMq6!<~U&uqnFG@k;~!d+GxSfyaC?C6d6<{-E>pel~qv?SN=ny4+gD&Cw?(Y@RU{K@jw6Wuu6c-fcSs@wan^sr91`v~LoJ`?4*e7`#mC8Qso$guA-qhS;=&$k^kO914(NKZ$>vWK`K24eBbG$1cN&`5G6ZI1K)5I)WS@=dHhcyXE^vt2m3Y_Azw3d(0fm{SlF|3C5JK&*7$I48spXt~`+_w(pLr&Tveo+o|v4R8*(?aIxEguc=g%@BHf)Kk5eHZ9F@_g(Thja4;PRUuW-_n#>=>g;bJhf&kD$z}yF6LRx|_Sh7jHryC};<e|My(%FJX|54?$zb_Ean-)oeL|>uM?y8sED}L_40FwIGag=sxi);4K1(9ojCrvym0ji)=^=!f*Q(mSu?fVM|9<DBnsvnv~$`n{Y0BH%gAwM!2i-K_%v)JwH`oqgD;85EP=1sA}rGy^#nQ=CML)}*8J;IaHgCIsHO1#w-RSI0!&_01dj1oV%OpmqLg6d*h_;b^UM)GkQYvx#T*$Ew4C&JfZnB1)}I>e;%0aba1)V>`=Sv1Q|(guer4)ci~tMzr$j<r*cgsxl`fNeq-Qv~)@lY$%@K|?rc9UUhcl?ict9@UlyI4DqAK0KbyB;7g<)w7)J;Y2a?VYmSX5kHb<0E75|IOHvB|7szUDHp%C;$MT?MO-Jo3yUVPwN<k@o~mjfXhg$j=QO<3oE{Ub^Oa*;9}zS}C1I1tQtMZ+K3&>uTfGhNa?Bh`93d{DVWg-eVK;u?ob)MM>(E|j3Z1v9@)C*7L4GdrId65}@kSYkc!*zC5)n-xcsdCEx3EbwEWdn6KvjN$XFpMX>4uz5K*D>xkx0ib>|k+NDE>!y*LN>jzZf-;<D6OTV6LnB)<1VCPbEBv^}eVVe@n-@QLe@-EtJSgJX5+USJU{gTCKVJz~?OIhK`;Cl*e;DJ`3flFZXrrA3)HC!O|gE1>5zuDPRS~BMdSsG6i$dy^rXo+s_O)#`rytN{OmCWr5S4s=43~4E)jh%H4WMza8{hcVG|+QG)y|Gyj_QGQT(`rQj$_$hZZyIWk~&C@qTsEHY%$-BD0WTG0)Fa2PM5?AIWCzh7BzdJ+vE36`B3RU8bQ&Bmbxa3R3o<mcA9AVQi%im{r0f%N|JHhe5fDh(go-Ns&6A%N5sSLph0+d*^aT@{RsvPD^;fGVEjBN{33sE;wjQLA!O^$q$(I+vF%u{nmn$!ptP>V4w+PNm2E>aN2MSo;UJ-ZX=0vN+$WwlQRV600PdNgr!~ISz^-;6T*?l`2Y(%CJTqB68w*C@1Uy_*PxM0C(ZIoqrt@aXhojf!5_{B*__7J~n7?1e1~TfX$m?(C(QA9LuiX#jqs@8$%758ws03T88E8T)nu(RDz+c+vAmemb&lOi$j>M{JUxR(~RcH+Apxa#B%?u0$M7wt6s~#!6GwFFv_p(nC4yyM<d|{%=@G$%{aID9~x)^kS*PltOZf6=h;Lj^{^?etUiv2kUd$aVO85X#+K|6SKIKTU&r?=%z*5giEn?zO>xQzeR3~YdsQomh81TXd;C7OTO(nD0~ZP+y@_bFL|+8x??D+<VR?rqYP!@r=;!n})qWj<Z1};;p+EqKL%*adXCa8*&o7&mA26be0Z>8J9oLVP=lal7n(I0RA9OMlC?S#DR$lknapICe+MjcRS<4$8Rs)06L<}(vc)_m=Zw-`=uu9ddb^;|&E{*pr{M-tFc~LZ!y-87aiu%+R@iuDhJ5*_7W8xoVtWm)G;42wvTsjI4uF&ixIEp<VQr>iU92Dc74_AllYB!GsxiXYzj)s_x@}6eokWik{#|Qc{yfL_{f`@i^*Fp)$>v4MHI;bA8H&t_);>vBj`Ptxs(meN72RSJE+D+zUJmy7RDaklQKBy%oyXG(mWYh@uvD@NIK|6>Bgi8$g!Lk?)fM&_?N205Q#)nOh1=2%vb{xVXokR^V@hvrQD}NZhTsyS7z8dg$5a!^rilMkXF832`n=e<5r0w!w*rP=O@66B4X;ZC?L_WohC`X4vYt`q18$r=>FN7k<1?|sRaOS<tv5?A@g6gms{yDj)V6sE-`U{SeBBFvu*DY3r)*~(j7lN@R>xe_4o%q?JQZ>W??k8ie8D0ixJ52_fid8{gjBCLhUoX8!8ihFgc|c^#AZZfe{oW|8tR6!IJJojsD71Ja`z>Aoq;Mm?>J1Mvo!BXc{!-0=UMk&vM#ZQd#J6g()O2Pp25DlnuNk4&uL{lYWdCJcTiNduGfXQ6(BpBv#`!H$aEPz=q{er9P-HP6@AgvO74iLZKzx#ML`utoI=PLT-7DuHFYb~;Gcmzjl<zRTcenO98L+|O&tX$$^nx4QOJrB)Is@d!Y99)U5IZEAQ{iYfH${}+qs?WTgng3Ae^dcEM;juotGqwNtE8AqP-Shj^jxOnmJOln>o+Ru+t2sFTCuG$R17Tl0&DGOPG_mAFHd|XQjuBlR7At0)QexYS5M!M+2%IR+f{*cb;pVeN6cCuix|(a{&ZIw@H)%vjZ?FWI%`k1>!Ggz6Zkx>L0lXCBo^0b)s=~lY_aU=yE0uCw3<dvB$ffUNo&*+iE^-LT+0W`u{O<vLC5nujY@T2EU<tUNGsh!VJzlA=&GvP%D0`;rUUK2dIX7NmoH-a*kuGmoHFoGy2pB349no%M_yK9yw~4#8<!fjcNRlk%Nn<-Gt6Y?Y_rm~Ne8kfDB`l0gQ}?6@nSplKyKbj^Q3Zk8Cs&n`5im5g0n<V6C2p~>{CKLTW)#c8~y5njWAk2O6;rbC@5KslG-3J@sg!{Sou&}<T@@9={k0-h&bruh$gdhKA$&MSZJnI0f}(o1GhV9T~`4>p(3gGmRg7jY&6g**qcOSoQBtXZ=1w@#5{TwYn7f%M{u@o@S&p1|1RKO7SO$)&tF9Z=g6dD*bCKe1W!U98pPZqGE3A$fq}%M|AG{g<S{#l#6Whpqa%f%wzNrp2!l8`bDmKkvpKy=C6Jh-j+Mn^U?3t_bgLJ~F$TcWxy)As<CqzbZ^;4nCZixIOs`D*K#L%7RRT#Bt6VgWd!%A1?Lzwju{8mpU*s+tPC^q?B+(q_d+SoCeLKl4$#{(6GLy~w)$zJuw7;LDA3Cr>69ki|T}NQ^B?WlpEFFS&XB*zJ@oW>SxuUiDr0Z*H{{nQ0E7fy{CkIQ?)_b#>tw6Ua%$3|BSgxxHX=1x4L^|v$=aOQW_FApEuI~v<?)O$Mk+|a(4x|l3^&yLyaE0IZYOwKoTzWRE3#&T)zSukl0L~?W5x#<MZD9MTTM^grBxZ`G_BXP|AiZ=;4;FItB1ge5%%70U>hsz4^zvXIRKu&T>0Hh%!+mjk7lny>=QK;mb*wHU@LknYs!di4|G!?NQDtI+rq2Y#TerSC%4=oy$E(+*D~w)wsm79;b$25{(V^UCfaN8i1SejbcU43_Wd47$8sk-Yc7q_sdk;#vyWT|I^W5SbSQ2&Q+9WFb78vo&`6~`kU%3}#B{crvB=AU6`KUD`R=;@xlGd<PRA_xOO0gGppK5^6jlSvdAd(}d)zQYR<>RtiP1-B@g}F+S05o$3+OP&#Km9{Mb(cF^;7v!4Jdx0+&5|;6T8+Co4yxE>IR3|prvUKi;~PKo9S;2N{DJ0d61(6t#5+E%|HZ*oFaf$QFipZbn2^twbBt8SiEZ;C;ec4Bm-7{kFyj)dMMHq?$$BsMI+*)nhgy7XFCnLY3l7Zd-u7RJw0qV(ZE$`$`SGB(8)`corz>;SBh6CV2eUl1@fFdat<I7sH{Am{n=2U$j#eh>mA{R$MiU{zbqlLL3F$LlVgu~q`kULYY%_|btx=naBBdV#d5wLj&`>Qx%WHIz;sO%kSfUj_PFsPQc&pPKTQ}7z*i)$+bzP@Wd?DFSdLUJdG@dwfp|dfF^X$x06}K)NMS&5w?3NvYZEJqR>v8#Bnn&f19&0q<S`N8+h=iAJYZl4_18`AQx5nwkOXk)Xk5x<sRlJu|$G+kkp~(=?@TfIcDNiu0vZd5~Dy3o<!Etye-l3L(fcJj_ZmbEuZn@hbhNg<6quUlG7CrTrhAEaj@V1QN2=6PM-eAZ?T7EF-Mi}GhinC;dEfXwlD_Uu$wHFMETVcKnpH)*JEFNvm<a0K$O?Q$UX3(&A?lA8T0{H}TG#XQn=O7h6iMO9*^Zt_$IOo&vsBO#yqf*;4JoUl~dges71$Ly1zF=k&@17-qpoQdomteX91eOlbi#Sq`ipbqvt2*t19ZkZyi8Z;1@11NlYhehL(wrW5s(Dfta%DzXM=bd58wGhmyW+;NYbWT;PVdRZOTA4Q!DMc^)-T0Tw4Jz!SQ+sXY6Fk_UpuE1RM){^M;ZBfCHT{u-l^rTF7No2_P$Sl>iK}{LncFE;xUM9V@6#)4V>&1^1;$e4@6Dpc^~9u#K#5YeQe9UDWqoRKB+bN({nLa+$9N?nJcSEh~s~i^`&;t#bd8>oPbAT!r(=@rU7i-ZafQ@Co_i82=(6sxFpnc#H2@CeSlP5-Ta=oKWivz1w6@{%iXFzM5*&8k3*H!ZKU3lmm&P&qoTBRGFpfV9>#{Jlp}gjFk2D#^|jRO%j=XKNYV8LncZYUm+B-fv+IrW764sVue@njOIb3(n$2y+4A7CDDflzM5!#>|;3lm2ei_2CXwGmeG^|m#F^fg}Hb2xhXLYtW=Wi2HyVubmx<Rn&sEvFNx}7PXShH~Kh$_z%R$rAk7g=ho`{{K^T8)AmlsZ9td6X3738(>fDDz|8OQjUGYxatxBdXil|3b9pggd1U3oiU1#S>tWl{G=Azmcd`k+N?Z9*9RXMii_`_c&}rXe6faia~>8vyt$XfgTiBetiq0Y&eU@B`**!-C~9)yYbUy-|<_#-Hw32Ej}z0$%NyYOZ~N~=JJB4(;z>S(gfmT&_WHu6sMQLmR}{IFvleQmBw-p&WADfNru}xXwhw<{Ka<zB*GP1(9v@AnCBGeswl#*G%MAXp)#S4N9n3xF5g57XpbeREpi__NVPT({X-(1m0gC&2V_2!RMvLD0HYi<;5`O|swyhVh><x){ptsD+yrUwwCjDvq{pr$3~|t<KLmc0`+l+`kPZWgHqT@IZ~h3t<COuCFl`b9bIDOx>|f)G?n{!!<Jsci8BIBf`B2t^OU9<y6pokmvVXnF4pcUMTyEOaK=m#GHCCCua_F!ZIOvNEfK(B}g|7^oRcbc4SCETRQ3_~#sECsQd_rpuY@kwU=AgW+)B#Lw@m<zdyWA8p5#h6yq*&!8+vFR9%hsm2x0u!GEwy0$_gSG7CpX7p?Yu|aR5PgOp_o0PTY_~aY~bhqX*`Ys0_ejTQ7Y3?P>Hiv&q>-lc+ZtGN&NTy^{8ekRWQ1i;FzY_l54C97ak?t-+Ro1xFY3T>Ri==wog@oez@ynjfUv|A4zKMiM^PFhUgKwZ{|GJh+o{!)!Z_YHYQe-Hq|YdX5;O`UdVkFm$uurp3wURG@`kj$6DNxJ|grAHSvSbuK;hfWNS4S=Lo{{LB$(ZCQ(7OehBP>?ip^c+7h@f!<nV&s*t7FaR^(Q>GMkdn|XSv7`&%aC_0f`%@Gl~&ivyFk^H5C^`->{?4zNePHmn~@<gK2ws;(_WT2kb&q$gD2t+_1u49SmBwz1fzecv~kJh+6(5BD8OV|5*KGYiba88H37Hh;PzG+`pv>y>e<x&ulz@ByXR3zlc(_zxWCCk=~+@mExX_pSh%)Jr^*#*%9YB*>47)#^OeSto1N1HK9s<qY91|&exWKWi`QKcLX#mnZAI93;G0_h3-hh>%nFBBcfC6HfIwR+Mk-L9K4h}dq+BBkjyPHCzg6Q7u<Y!kv(nS-&A0V#lrhKKFut<739Tu+0c@VT0Kl|T0bGv!~5y|~@E%Kr+h-y=;5hO_710!8SezrOXMYuksCJ!c&yDg{Q=$b<Rv;c!n*n?QuR1r~%W`b^3uk_bjkYG$z4oVrBK`BdNvNohH8O9nTKk1ijT*b_ZB=Z1{ncf6S#RhJOW<qVZ#!59GM7t?)9JglN4yCj_xslJKNGxLa0`&Y)sRvpH*Oclx2-T+TD0m0!3;-$=OfnAzV=!A?#d@^W#>BcclWtWATN(muT(xd>H|3^N@Z9(Pm@;KwqSBt{(wc;4FB!45fN}q@T7*4^gnv&musD0?8cD3{;oO<g5>A_Y45i8JJdeO892Pknls@Y;Mo(Q0qdZvvF^T93rXY^-137@FaB#$rmG&wzckm_ipOC0$n*Nu<R+L?GpRr;dz;p6oixDHJnTA{$2-ZD^8c+i4$LD6f}Z7=xPuYjh@U#+L#ji)|7>cPB5^jo$PJ;D$j(?DyCnm}LT{4F{`xf-M8Yef=D?2l!>sV<&N3OJMv1&StbEJ3iq`ic-6(O^Xlk@YMU^^779OL76_eChu?O}*8pid@*(lnYeO>$^r_j_1MRnJ2=U?8DOoEnD-LC4#x^$(*|FSGQP{+J05cms<JLK9Dd}ddAQ@S}e~AK#fi{i;`cWl?foT3(5Ca=FO@JvUA*b%K2abX!<agu9ZXW-hcMN1IPzCg}y!+RM%~#0x+*~9%cN&I+}|@n!lcSVqMWQ{Hbx9^5G!e8B|%7NP(oa$H$6eNHlrcK0+6#DTJ$&k?q+MXFa8^63j-p7%9~2u8g|zX(|8Uaborc7!bPIQI<LFWR8agIAt(09|-zi4VF%!LMjZJ?Sxu!0XdqIH!!OVYLtis^YZ;7^_s%N3YRuu3OPy)1>O3jQ#7UU2>xb11wP#g%K~@sMCx@(hS`Z8GPkER@U(`C%|Dsnswk%gDX*RVu$Vk=G4I>?aLoJk=prMwo~mi<7?!Frhi%cIJb7LO@HpvII$KL&4BHV?@VcLv>*M8PBcStTzoO`%9=?;PfNY<4AZL!cl(J0dv1P+FGoZi=waQ1f+x;C|<*>{puIOexQm`Wq62};J7(cK#YcnRuh#|J4$k0*J@O@#9ji+32GsJm&c#3bhjj-ldUS#~4FEtk#W4?QFfRp5lOt~{BK^9lbCE4qBALM|G9UAFZ#UYq3Aq>Sne6|OI2BZNnB4f~?NE`VMP>rZs^%9eCO{hL0IAwle{Tg}@6Q|G;KhWy)Y2?8|-q_7I%zijn+#_In(Ct})b5^4xJyb;{YIv%d-F}8@@xUAZ2EvDy8=m(R$;l_eu`Dm9V~G(g_QU}UcTs2rVIp>65mKcDkw^>@_Si0X_yrmYZYHVF3eXk-&)y+4Uzy$7|DqVx46?h?t4HQKZfZ!OHp37;z_~*xz>FeIjnc@yWywtAZenITV5)9Tj9H9a7={@q=$0FxLgDl3IG)}_$49bdRsflCCziqRj;xo(Eh3P4mD;;r#pM1xVDZi8?6Shw>NrY(uthj6txeWByjpN?lxiWqNzZ%TkkAi5xKMj<C=ckCx7xZ8le`H8CqkHlEvUxO+BvBtO9(M0OGIK=^Q@`_#47@K`0^IIerhfZ%BKeVu%EO|L7`%mJCRY1rGFhwjy-1^LeEY$jTJIQ2yW(Tuh{|lxk`5VEBE=t3v_}^3VCEU6kNGeHYFfgKWy(=CP`|_FZu6N=pzB}Wcrhj$|Z9^0gFEmnng7EPLE?*5>V8m!~}(ktSSn=zMWEKOzyiu`-We;_)pJNE}@UM+J608mBln|Q2vAp?$gbU&SO0QuE8;ma}_Zmj3XVh>Q%s2C7%9AnG`1&OE+_F!yQDBLO*3_cd#8`?kYQeu$7{ETz?hHPbQ2$Io-0FcknYjk4wV|F4U*8RmyMDjnBfzQmFRNZno-nCVjhIY9^FBNK$%&YxLH5@GtiOWvbz>WlPDBSRLTwx&;BP-CqlJpo^Ma3^Vn8FOSjBwK)TaX1?t+K3Z+GNp2J+Fq=(w`Ld6ryd2gsEcp&&N!VcYFAy4D@Ee~?LU%#{?wgYjIOIO2=DysR?!qeQBnFdl(_1R2u><1wM$ZB~E&`elVJtc@hd4PYEGZ}`C_u-AQ{W$?h3c%>8e8f%ioZd}=ltG8dE-=Dvj7AjnVFfHvi~NV(4O<>qyPcs1jPca0^0%;x4RTGyM_*md0Rr^U2;`aEQy1|xd%#vqY(id9MOY_hKK9s+KJn)&KwlPhS51V*13F5bdJUzj6@S7-B@drz$-VrXUikPTD2OgE#vHkea|nvTf8j4M;R*J)l@Ig>eZ17nKFrbrmrvM+KeH)c6scSJ+cpH5n06J`7Gmx7ZMh;dp2^>NmOmTc5yV(>)q*hZX-f&;D)53PH0L%h=3|L7H+KDSQ!}^8A{*bv;vf?%X~Z4QGd-k9nF)8%-aEZ{4WB8b>S4KFd>Q}KsaD10*D412W*fig^B2J+NOlb$TE0j2$}TSdGsPSA@^Y5hD&Z73~Q|iY9E&lHUW~{2c$61eMs5|LYRgSW<no{kIjdwU?GY&HW)+;EQ}D$QUgF-ID~9a92jK12MrQLm<k%0&th3{L4y^LAhOvg?2S|c78lF$f`EiZMihdHIy#nW%8i&$!@HKhKtMDu9+>8hsGfq41vD@kA&nysrX(8$A)MEH=!<^Z?&_zPzlhgR-P?M;me_p#^V|_zJM6z+Z2HHi>9_0OT6Z}gZu+x(OT|pQRCn*D&G>ito$d|uaoO|QHvh)Y=g!!67v^H8>hilfc7D_T)`^<f?NIr-^;%ubbjRz@bN64zY;L~x)W%I6^AH_54_klZT}Jf9MEuLUymW0&ZK<Aq$cTsT{ff+rZJYC0x9xAX<o9gZjtd)lqVHbn_dly+b}}aS=_TvGvL`mOC*IwmpE@FAGJ0F?O>Gh?EI>iS#e#$6py-<1`p#jghg@ydYu(5fIczuxf`}rB45lt*tj$6vC6?XWqU&DM-aIg{WYBCZXiV6cR5Ydl9HO6oqLkB5k0OVqIwDwLFl{6gZOnO?;*cCL0og@S1ZR8^gbEr1BxpcUK|zrwl7&I2aFF`0VyW!5-wX>9AXKOft4^kIGUH#nY~j}D+;=qYd|kHdE$3U;ZPp0Ym{l*NcMn35ZRE&9BXp?s-QG&P?)JvqeCa8O4BaIu$=mMnJnh9y=8GI0(P}>Vy~VNmE^N@1EA#HjvGsRz#yfOALPG*6MjuR9o3)bI4j;5yL@A}f92+^Yo5GaN&JX3Wr<tUU5hv=4e9g&3%k56@nm1nST@z3(>`SGdD%0yte6H%>@jH4z8qWb*YH6<rIyQEIvl*EZ7+L`uj<$OuYc)p3@N(0T*WRi2QYu$<6Omp0tp{44$@=bSRw;xqns9L;D;5ex;hoY4j~i^8oJ@J`H*1#38k4p4?YNfA@8(3QGNE24!_cT^VQel!xH}Zb2kN@Z+pxY#$T&blcAK9ak7A+VWL+tFt{`GTfpgXLHqR4tUbCNO=0U!7hamGDE``_7eMaf4Ceu9Q!VK-6gA#Y5@mpSdJ#}d^=>(tK%A^#fTx-01s8-X(lD>$J)gP@BAF7wN%ls_DwzvgKXOnq4*+!kCzT8aW$#&)4?>kGrJ?{PM%A}Wpnc9RWsL`M<bsCL+<u3|VauZv>u~%zq!%FWy{-{qopZ3a~C%xsTL~D5y8V)vm8tdcnp7*vwOVufUnJ67EcQl}Af~Hk>b8$q0;`{!sy`!(Rzm(aU5|b|vyLmQ=nH5@%{~Qg6Wr&OHxSt4wSI0`|V^N4)Fp`KuHt;UDbA5OKJ+uvD8w?s8qKk_OwK5SjfpJhK^F$d533i5o7}44sfD%F?iipiwhB|gp(`B0mk>;R~JrIPudqAMI$Vx0;USQUG_&(jm?AwkOD3B5?2bOG?cX1Z86y&b){DX+m7s(-EaH?4$)5}G}g^(2?0C5p*b|0@#r<}BXp4zr{5o8wV<xA;99_&6fn0i@}hEK9C*Y+i&@EkhCC@>1>Ks*;g6OaN5KwQ6iJJriArRyz4kC%5vt*3et(Pc#$q6`NlL$Z1+8FX;~iQs%Y35-x}-93A__Sm^y?l?0e!`F2)Z>3VdR8O1Gd=Epp`Z_ug7Y`MY0wN0{4hE=1C=MPLM)O7(s&}zLqIBsqz7R)6RJ5F?lohmKGWKC^I-`WD7%FaYtt97ad>l{j0Ra$6-R|B>Xt|nL2I!VQtdl?wMiODWtQO%$3*&HiaTpf}7(@_JRN=`_oY_}WbqhD|ZtRm~GEu2bE`3)VrTd#2rzI;a^*&E>Qpqb?*?owM)+w<QAPprV4(;Fm94X00Jx&xU{r)PFPu4bEy8NG9MdkVQ+BnQk&z%i~8I)MLY!6u`BCgf7t#<<BsW4)|!)JuTzli);W?t<0kKejcC*6EaHG;iT(-D)Y`f7XCR>sj>$Sm(~YU!DL6i&tq{JD*hsnag1;*_m%q7|KJsK@idaa1XZI_cn(5{W`(jAN)uk`kCaOV%iXR7t{0O8d%IQSV^{Dz{;T#G|2n$8NICoC-^AGiDi43q)FNmRKkM$x^(s(k6vNLL`4_r-?LG8nZvX<$Kai`YELeS0rZXQ!U*r`>xZ!w<JxPbe2$_=7V{1*)hHK9^PD^sF?3>U0trK(RcB|u=Y8W&-e#9rn@q7uVdC_HNCz6RD6cW&hFW;GW@Zn-YGwIZcHE^7Y&uT7Se+-kzTZsxJ-OI${C{=3rW|f=)SJ<w|6h1dV)y>g{9J9LZN`7fmEqjG_bI!G?-90u&_wLAi;!z2Lgyhq{;(|1QQEMfCUStib?>Ig%rR8MS=zdG>8ZwKm~<GM51^Qf$)IBfrSKNA|+s8Q9xxvAyK3OA{7U#0S785Dl8T(m<E_c6ja!PNd$lgDMHa8B1I|=DiY`~({AS9?#Qg`qD!>{i{RstVCU<8+`qe1Cat^`Ux@v1;t8g+#0Y5Fb5MoU&PK#jZ``oiwM3boWRAM`r~qZ!qggspN<OZHx}ThYAWSN?7$g`ltc?1V?oX*p9_W+a?Z<kJ`PncL%64fjni~ggWEdxtiSzL}-w3~>f!rg$sC+A*4BQ|*P3TF9hI+Q$gAr;qo$w4$2F!$nB!ezSML26ZFpm-@GY0hL=eeBeI+@+$32LhPB9^y2Y@7=6Opt(mjLefy*}tnEOY_)J{XS!O9PVkU*cAEmGSmN|gH~0kW(Z{OBs}u=yzjZGH#`XQ8lorjlX-h<TW7Xi{0vhkk5aN`uE%xA_nO4#QG0jTu2$k!vW3<w%=?rnbNzupU1~1xf9O4#)f^93rl0kfyo-90N9iqf`nktZ9Sm#zm*;6(OTKzB@006WKB})hREx;iqasL2AOuhXngF@1kBAPBG&oSYEO%2PLN{#v=(^7Q7Pp_3k}=Vt)ymD(+4a#ERdTE49nM}dE+$TT7rx|)TkBd>n|$Bi6Lst31KPdkL(-74#*ELpy<)zeX5BL$%hpKNt!LL~|4oRB8#1e<On-ifQ3A`-uI}k~n=mbyjqFj`>o%rl>b|ln(?oYJnWbdvVn#eQ1ARNqwdbllgE1FIs2A-%Z%^2gS?H^`oin}bwvfs=eSG=&MDCYI#$%hCSu^)nmD=hW=eAFsJGE_-l+xSjx{#}eth>tF?$e|c?$_|sP<ySvxZj7n6w{x#GL4Phd~$wYt}W4AGetzD5((Pu5GD96Rkx4P0-w_RG0eM*_;f#H&{`6fUTZGvX)o@scItx_*5R`JeF4Si*9+~^h0Li<7Xz1xsPuFywY4h%1VPXN<3Ioy8k5Py0eLhYPy;!w9|R(bm5Wd0vp^*eHB3l3BZ<(!zyJgg0ss&IUFeIK!f=Wi^4Dap9Eu<^+?iwFCfx=GJWD@}L6jz_3W6%)$6Y$dzZxpARilla?q@hZrIxGF{+Q?)QvITz`il^G71<e4mg_b_iFqkDZJ=T5jMZV{L0}xwPmdN)Aldb(6EsLlN~;=+FSCrGA=Q#U^d8+n1b6Tn3}7-}e|v&a<YClfG;7R&&H^Mi5hLy|-V5_NsO#mDTzf1DAtuRwtqjnEZ50QRrc*`4EaB7S2&CssNZpAE-#x#trtFz?gmjw&ZBkyEzH%F9YGoyVXm)djr-}JEgb}+DLt_<Ej>e4&)KyqyAU!v?A2UC%(5$Q(%EulDJAl1_hX~^g`u>|eHfWA`{_f$;-fs*FEEz#PnhcBpvV{+MyH8^Dvop67A~$4~aOB3r@b##a`!7udG)T|Yni&S*RE23uJiTb`S;b+(!K2X1x5}6_&5J>fB^`&nq^lG(o2GB^Ze<T1kOaIsSmknBN;Vnn0%VT4N_#AesWkRXPPQvdsTsD>)amD`Uwvc9vKb2khp&*WMGnF<7G8CTE3#VNd=Egp#(5>Zn$DN7R}?Af^X4!M9mN5+n)ao*Ug)VIEY!Py*l4v18y-<&6sdRP1eDxhVR(0icTzBwaM@<pD19&zL6;=F`QTPGBvlKd-$Z>j!|k_nG%GG((yxFVfid#yPX#)O?~=JD5=pmJ&LZxIp)W{};!?VIuZQ;L_`!oH{l-i^CQ<%i&(F)bx<sdj`Vu+*C&zwm8N#$9&b7d{?hpe697}F6wQhHuGnMvAQj7p5SNUwq%P$<YUV7$(*%y@HB_^X4Jo#tg2G8&#p&lTs1oq3c@6&-uv_szHPv~qnlf9K(x1dKV?@PCn@|vx{q9R>OBAD6b<8D(mShqAbD~q}N6xz0lj1&OiMxjFCr@_p$my6CV9s6pSo%5(bQhMb?YYm4iumHr^4Ftui4_e=GWNyDm1?mHgI6;QT7giJ_2DpLjJV5?&HWJAD!NI7pfb#F>J)Fsc<(DP%(85o8w?YoZy0H3mIO!y(Os~15m>Th<VlIQ}61-9D&Y#}&6NK)t)Z)LGF2LU~?KKTnstE(Pm3Db$2~5N3%FZGOdsrO{@p8BB{rNa{9}%J@0f0~(<_Mj(_Q;C;;jwH;%nc-GT2c9r)M13GlHV5z<YVACc+;@Sw7B+f7YX@*TeK9^?p2SI?g0i!P68|GU2^2;hF{$$jT-NKLkL*NRb$F%U`+kGvxXMp(f4b5M=nuTGzjW9ucUM_%3*PEJ$w6}T|OQscWG&$C`jAuZrX12#W7L3ofUB`Gt(;2{YpYyfJnf%788e)7tvSZEE%zbbZLt+PjW=Pl5Lg}CZ^ZNN?n2a*O1&^jbR!=!CWh1qxN1x;8Lj2Lt5S-Kq-ZQFr%+s#=dM$&TSzt_P-HH0fy<tq~8>eX2@Dwq`<s9hfYXvF+c>3@$^|nth&bqPOzYlE*g%64(Ee$B3vRbF&R|0GnF7B^ev)iDXy*~fYo2jZ?U^ra_KMsI}?n$6CqCqkpSJOOwP9(`>MF>|KqX9JGPuVq0j#RA3hS;6;Ux`*@7oO6ksSxOxlGZx(E)+aM6G>>#zShlcMggt@k;o<`Q^4n<E_BC*OTB4_y+6kC@v<@jh}f5GOee6hyeW1P%2i)-gTl4YL#LS95wBL3Gbgq=x{4XS6j-FT4mZko&0Y>jZ=nOvE%|hObb$*<lQ{Veuaoh|bihB`(FtrSmFz)NX}6^C%HIl}$N{hQt5gB;2vzz}q`nt0<AGec__(2FMVeFgK@}GYnFGk0p?GJ^~b=&+ty125qUzH5dZQ5(yA9vB$VH%C0i1)kvD($&5Ib!M3T&z{p_zlRl|c^w1z`kOsfUDK!~IG?durF|`)~MIcWO8ZihoeOu3eZOpSA|6yD>l~6a~h}w!ODqHqYe0k*IVJ(kf#e=+Q55qdW*-(GWmij3992PI7K90P618k>^z^s<B2!x4dPEXCok)MdX&Ayo1%%BKzn8!zbYNXOaNiK&`MEFmi)m>GZPy?6AI!OY)a)CBt?n`$Gk5=cfkVzd8)od4;!T=I7zGA-+Y=fCy!aZg-tRI=j_yN*6d;`!6#$>I|A$so&T7EarpalGf*3WHYyDi^oZXDSK&AZsj6na5C`h(eFP$GqUj4bD*kLWrd)tZS~`_b&0O%=z6OEH;EYEiD!o;3069FEyOm!phd;k%VW_9;$xvimcCNO}pMf1^pZ=uyMz_3WP<wx+?bl3v@O<O6Ou96SAy8oTA?qTjG2r|YNEcwF9{G*?CvAO%BClYArGv7uuC>+jTa>GiQ%7ePm{TcLE{Hz!Bf$9f)Mgx6jrN$e{C{;QaXHJwm56>I66VT&EIMSg5*r2~TuH6`;hafRUZ9_VneLd(yTPEWz3TA2lB<Pn{l8U||_RCIXjNXZbjBS#dcQ<~Z3VE$ncX8vgMM@?-9J~p)?PlMetDFKzGk2@F*w^Ei0<mgm|W4s*J`-QGuYHvpR(f(USNG{M=Q{|2itFP(E@Whrs_X7)yGVVc)j#V>?{L>T87X=8Iuf0%57KduOlnYM5=7q7hbHWTji=2cWPF=}Zzy6L5)?9GGjNp}J?m+_kMK*Ua6_xUV7F0nck|v7`h2#D<WZjIOmYYGv;&Sj>O?NhHv>H&o4=%M3Grw29saYH{UplbbnbqZU9_|^pX%O^euq*hA1WhkDT&RK@pNK~d(JiJsf?7Up3n2F7<VvAo-q?~(zY0Xl`80jkOKnhhBdcYZM;&r^5sb%OQ*01;Q6fpe7T=o5nxu*0T*t7ja6Job$_0MVP$sh3%5N5_G4aE>)l8b-3ZCVgB$4?bs$Eh*rS9B+)bK`nm)OJW1^yly<f*i@kU*_6<Pm7>-B;nYlKOfz8uxZoW)T^4lfKY2#?6CeNdUl2Gx6o|HEgVBo@D>B@E`C)DBBa32m)NebUpvrvj}KRfAitS>bDQbph!c*6I0AgfT%93xDwtEl6+!XJx~O8CT$T6lqfMo{G(eUGsnVkC_>Sf(x<?Finp?Zb~!sLC(<^(O6<_n#sI3we0JKZEerBm>KKc%f02~YDqrP;;VbZCo@P_+NvB<(Q}MbxJ^dr&MM@J9a8n@irkIT_Ben`U(5S+N_i0k{4Vw8&Ed=Vc;-q~%ul59i$sFUzFd&;M6u~7k{|-Iq17ontcU?%kOUu9Mm-$+NHa&u9(p}!A0*=J#6ym0#IKw4XM$|0JV45DvR*dI@TWgIaK2LZ6D*JyhgK?IB7g=+FR@+@x1LX21!;!4__sL7h-9N|<c)^+i*WX#1lJzk;efz~tJ5Of$IRR?8c>kRhX@E$NGROiq(iLWQNZf?Pe`t?x<E_YIP2z+;5}yNyfzv{EPF17f2J_08M1KFuO)q?4{nti;N%Bj8l|cg9ldK?H%3bF)NI7I*BW-xmq*H)rUGj-!?_9bDG>n2w|F@h;hSJ4nw~lOi4CAegJ2$e@F!wP(V-n)~a)UI~l&GbXQlaOSJmc33wwOkZ&DjNTXoomQfTrY&r+HWKd9gzA-R?$5SCR!j^Dpq2H}T*PCONlcB#ak#azK;HA=gI{0%clNT@%2WJbtqZug)K=48EsI??O&p1JMk@Q-)%y_H(PO+W`v%1JjzZ3b_b5#7vVLlsXxvHm)jDcnBZ;;O&r;PJX0W!E`d_bgPwNdXX2S8;9dbvH8K}F~!(C_0--%`wB_SW?5f?=@shv;r|>?pVTPI=XOIRUT2RxKq$UJOlra=RA+d9ABP7b&(h17)sp$&6q0TijT(W_PtqdZAligN!?1^2x`~fKf_#Lg10ac3Cw}Sh2#1DV6&ufj2k{T7y)n=|!9gN!15JEClJ!hI8xx!Aoa`En3JUDRd)jMZomj|7GOi?>Q%!x0KpdN9Q*N){K~!28(7X}FNGh_BQL9aniu|yP_U|K+VGT1$N6X=^4G$Rc-iwJ6-M`&xg3Up(OAjNB40jnjI7#(sl~qi>)S$iC!QNyE<V74q0uTl4uJ%HYV#bKd(_1|e<a;7sMfb25IKniC6_>c8iTX@e9O!$0Ym4~BJcY3!>MaV{U`=v7+@)vuXQyboH-Xko!3avzYVFVG6+(_v4~l$o$_8rij2Rf_Y`_zoJ>d0R_a~HEonohc68PN^ncp+yIk)qqr~;pSQf^XdYJqu`#5}5Qx&ykHc@Z$H{D)=mxqrq`gg&DJFl1^dZT|0mx>DP=N>y$=++jP}>DYi$gUl<4K@#p$B}fz&$mPjwAJ7WC|Lk#9lG9_R?=~Vd3)kz)-h@I)#V86DO*MothSLR}aa6aQ9lq`%%|1F>{HCFva=R(%YeHjMJq6bD+f&ovIHD5t>i?cWJ26>pI6Y*A{qX@hc8*!EC@au}LPPGCh+W09A;N#S3c+U;eGo>fhl~#+1lQMAqf0cu!_aB`VK#5jX8%%C3P*two=0{H=EE(FK~3c^3ck~NRZ+}60f~ft46Nda{*x)agsqFcTA!s3_J_mi%TO`9PR*aGS}Y(;8OgFx<-5lKlzvnANFN)n44YC{1zEWXmI}+S-FS>gmPFQp4%<|pJ@wJYJGF_d0*{<0K471?y*Ci-YgGr~RCbi+czfvCyigt<_ljS6J|S0_f`O?z*mXPP!jFU{16PP>)pP)U?_6Dx;MSb?Cs-N@Ne8GmRcO<`-4Vxx54+npp$CB*thfz8GC4I+-!@I7(LXvByrCWls$*5kRWkr7=qFNO8?sL(H8hA|M^nT(ReWD8ku-Mhk=ACrFh)W7cbS-twH#Kx=M-yal-H(R!|9r1SR0|uXyuD7ko7#$Hxw#0S;VSGdFMRW;u<)v0*l~M0HpgEJSlosT?9Y3kU%iK=}hGT%~&wF2=*UXpy@EDDG|V(8vvRdqWn6V*C`0S(OlJnjV}$jVo6DvqgJYQHJ2GqMoo;9r`DhzlfR&-bn|>X5O>B#ZF+o+NmLHJu*c$Z8dAMZW_doMZ-#($C2Jl!^e{F9{=N7mkW7*WAwD2L{##ttb8Sk+U#GSP=r(@tFU~)h`$t><{8K`7UvX!PHV-bJ8_W{fc_9{?=RA{9k4XK%#nkg4!I=;{zJg0~puCZ=QF0TK1F~jyFZ`o9X!58=J`r2JIrzGgO6!jV<#C@7a!<!fKmF?F-RDmldo3!kF;F>ou|%Fm7@`311YAZce7F&@s>HGe&(2vvO#P(utpXYJ1H9c(rT_kzYRcuJMVq2ut#L%Q#f+GY0o=hAJpy2aI``(*WampMFE%c#?ik`aP7jYJSCVtj;ZH!$^H@|CN1NrwdXfw={hInaI90~=G(!EPvI&4${~r+|54G=5Qk>e%T;uP)Y=XjE;rg@)Lw-x&`>X{6?m@{tYSqK%H#n;iowSTXBM;qCk9LAA5OWtOiBZqHEtV1phl_xW=swRo83Fn27R#nonf?wqDnv~O3i%1klgqj~T<+PlL@n=q??xsRVuY=t&`J!^PKSo@W&iEIZj~?5vLsM&;Sjy(Y`U@*Af=mHTW6XQUP8pbJV+whUwT4&q|{2^v{jM(X@&_=@C^2s1X~5KleHcJo@?xP24v`ILqC_4-xm@HBU!bDr(|N%+N{?yr40sN{rnqg1nkbM>gqVA$Y$%5_j`w;?e`x6BCie8<$k}>Qz&NH#>~Y_1ThLLWwOH5lM-c<92F5fu`$gDfF<qpj;&YIEBGBa1Y!~v9m(pAb^RJz|I=C8vGbszltv!bx*cThq{)3S(u)9w2*BcI_sM^d^2Zejm8xa}eF_Bbixsr;bMYN{n|JWsfNtfqWFMjL%IaDf7Gn5129@%Z7-}|j#>e$`y4XLN#`cw2sD-c-_I2S0NFDP1G;o73fW}OK@&AZZva)=Ji$OMWjd=8<mjy@D#&i5JHjZ4_1lax*T|AJ7TVwc8I6zSqqQOg~ISRudm}|Cpni2s2nEK}k1$1xStnDJC78C$BC=1bV^;X9Nm>pKCI`*Oi1muQ@3ZJRdptfI#w>{oPO`&%(IPtpeeTV=}^29Wi4u5A_d5b+Q!1!>nQ3k#Ecd@5)$An;$Kn8eIW#`g2DiQ;hE4AFMIbXPE3FVsY<%k*ZEZ%yxEw77U6OyFH?RbHhO{tra2=bAoVGm^HMuR4ibxz8vcDX|^>(;r)(<Lp!%s-K=GM=ZLLp&zZ0@!hG*yks#AtP&e4rw8Jc%FhYmn;=D*<l8<Ve>r=`qR-mnbVhYrC)Nc{p8t^hSK)-5AJ3J8*c%e5pS#c9N9U3pm9(2nI}U-yC7<cp{o@it?xa7j?p8uWZ_FCLU59vq}!Nqtb@qmFEUElpDazlT^BmifM;%uE~z?zp(#;@%h@2R0S>YF6WkVzD<Y_FlED?C3LPj4j$pSSHnpc#T<M<p6e8fP^MS9SA20{Ghwp*y4NOtVV5pMPY#R}b5cC*p@#Y1vBNG`hu`fz}g=$I+CPwLnQ0;i_!#y<8Z6LWxxcYh<#1B&DBo*9eb3Q+Njb$(R9d2;m&FbAy%KBlG6)_~QMpSsRrI9ud!pXG(paKJM|D<3Yj(vJ5r({_Lfx}R2V38KrLjYb?oeWF0U)BbBYrqG!g|)V-s0ePcOWeInNb`HHMx>CH4YXZM>GF4Cpx3@lGo9@o_V5szT7ayjGs7vZF9{8+qtj#HdG(xVHvIJjLV}IfK9{`Op{BZSxmiWZcHC}QsaTv-|GyHvlgIWJ2_ut9V>0A_ndvVA3r25_l!K5{oHP<^1P2%`iPn#hg3ShWx~swI$F==PO8}BQ7m^$T4mQYJZ#BG{4CGY3(*Y-VKjMgEm#7A`z_gM~jAcy2WGps7D3FHN#c;avdW!Y}5(0}+4k%T^4p2GWk|z$BKy&Y+2cwHmjJ@Ezogczv@ggUTYLaXvYH7-o!NtrvOfTIyX%RsEY|qAh(YXT{rw+!rH8Gl~xtMJ^a@8i3pL(!NbIi6iScBo(SJ2&Y11C`1U0cNtL$!t>k>*cp!vF_5CKypCX(7hOtg?N=xGQH3q^mrS{}zaJPBC<GY4&4iP8dP#dFHZ~#d83%NEG1FvRub{vZ_S(F1=(ljY1aDAnX!9EF(eI6(R1%xGx$eK2t$aUkl2bKHt@GcI-wut<d%Q3dNOs#1GmcUc<nmBV<uijHK?9vNUTjerMx$X!1od`oC_Q@<gqyY4=U)h~V7;DDsZAAUF6P89&Lh9__m#oA66IV=i|x6kp#b$8ZqrJt_>UJ1Z}(^3l0r8g4F#Nuqm+vHr{S-@2y$N4WV&V6L{74_ooU+f|#n>JL6l3@RYKms;EEB4lSbtU*fq@h$J<Lzu%7U#?SR0TIn*6@fFj8}2q_^T;rXbe^vOGm$!hsk7unRd0~sa{0)8Iy*AYf}fUQQ=e<luzW(VX9aGe=JW=|AdvY+pMK+@J5=HUr)Qes<c(inshY@8td;cqc-*^dc^0hTgk1p<Q*;yH-E^i8(npTxR_C9{=GF8}_jq^rUw6<&-LBeaoERKSC9DYG3P%xM)a{#w^JCUSi6UlTRi;QhfW7t1ou?kamsS3z{*EtGlDpj6(JLS+8BJk92lf;ERawLc|9f)*2fGp^+p!3IRz|Szl3WZ@zaVt&g(P%~#w<m}RK1^gw^5Ja!Hna&DY#*D3q78_uVVb~ZmxpIk;Sw<Hujx%nug8Qf3#I{?z>rQ7ylM|NMo4R;58suEy?NIja)mXB`j;2SA{_emg<H-@AgEOr|Nc1ccy<-s@Y;v2twQ4IgB$-9jg}CsO!a6OG~kR>tM5VrN?w?QuL(8FR9_q#Ii=(>w}HcYWDIeq24<G0u?}OW%mwaWQ>DpWnhydZfnf7%$P7T3}-umR*#H$=<gQ*;4hRD|M~(EMI&$T?<<I3SP)YV#ViMZ9rjJ2O}3{OT#PkbRBtTQfx&1{Sl^2l5qt;(sKquA2zy}Lv*b7w@MA-?Pyi1_-i-x)OynjyA`Q(X;9|;}8t7V!7Ng2SPo~<Vp%T;Tpf9S5JY*9mQX!@0;Z{-?KJY(PekX_mDhN_je%~j9dtcUOyk=Ul+GE%yx{=nMCT*#Lk}mFi-=MAS?K)+F&TrWWGZ!E<(-7@!(%RHmcK(D(@)JY!Q!0oEX3RnFLaL=Yf$>tF_6c8efU0p5Yo8#|NCwM<n`aQzP~ZS&h|1*4pg~-K*+{enYOeD+r&9(!)%P2K-ECL_hM=*)4?y3`9|v}n97P}9iDUe}n301dAsbE{Y#tzlro&ulTRvN<rxGA?7XFilGwnT2P$^9s1e{lLg7K2k+DMRaw`w?!w6Oz<cs!9|@yA@~ryh1TMuqKRiTu9fOL}!}UwI}EBzy@xTZ?`i6yR@3jg*O-!-lscNMJ?VDkRv5bug4rf3}i%%15SaxzsIN4lPOj!}U1Uh~=+F5;(0xIf>$zbkBiLsLhibtE1odw`LK(=F>WgUSZL+u6K}O;bR4iAtgebuv_hC{uUOsGUY>fXFxwK=Ds3l9R6$U%J1YGoZO^8wH{h8%LQT%TkMyp@Ix|X%mp^>N;GfRz4IROV0lpgHofRS_4ywiDCsR)t380Z(P%AsZJV1+gt~Eth;-_AX6uUJkqMR(B(PuL+`<bu3@#V?VeDY?=xLHA?$n9l&sZ1<|95a!@UqwFSj1f6(EUJKA|<WCXts0!era4x@Jmib$>s#M6681pGOr+I{)E`9{tG3?5_Kc$BRi=88X-<esRrmScwzvUxZ=G}qb_XdxM?TaRjDj5LP@ARg>Z;E_&3W&SY}<8Qo?2N;G8Jieo7txqN~dgJ_vfZTX(+Wmp0gOQ=*SIH>E5NH$ro?D?Ezlg6`0LiTZFc;+6%{&~yYiy0otZCw&3%BVQj1Y~komhj*0fh{&>yo<EIbe2a+B-7k?8_>g~zp`!E><?_E^l-z2T2`(Jb_P%#kZ=NN<atdrY(1KW(Z^dd)+ap7*i5R{pTcd<zsW)~Ro>>kz^sg&+8sg9u^d{A)zEQFvvw}(d-RBZM+y$bjOttM!QUl@8iHTCG&m`NgF*HiaGsIR=@*^5(4@bg62Uk9?nq3*|h`2_GG1z$&r_G#TQeQ*;BP*G^@rZ0;1;jPHHUE1>td)&7Va7QD5ZEW6l~qRq*zMzHg&haU@<GHY_DJzQbHZIi2*iiw2cc)&yaDiW9Kd;TfSoBRH8eX32ROI_J6-1Q;V2LTYLf!ff<bAwfVYv~Dae2epO0-o)h4Z16Qnz!iZ}o2h!@IGHL(tzALiALhPM(?J~>oE6z@yelG8Sp*VPm}VSp`=z;~)8#UtN7F8>d1^DBmPM+ah*s)In?GS^6(4tx8({dEX*)v-6r%7lqc34F^CNJlED$f03f3!hWIR+vPAIs<6C_bUXhk^%4Kq)z*;pzH!X1Z2A0+46L#3-b7fm|SHamU=dPlr!eqI+s5u!{Cnp?E}M{yc?U_(n7$W(mWnVj`j8V<BhhD$bDZ&Ir)m|Vt2mMZ<Eb-?NTh*%?+LNV-KsgtZwZGn~tdxJYE7|U_g~B@W6(+0J1OO;$*qAnqNPvp_wn1Zt9t}q*IUM#ZRi9Y^0W=iF5)>7|Z*%Bx>u=Zo)|gay1Tx-#IMobzqFhcKHwD8=~sF6Wl=C%_W4u?9AfbS6hav0asUjkhv~~>-!MsEkPFhv%#8e8NzNboq4XWMkYGXbDB%yH7+CJW}yaTxM!gK+LZw#K2@oAhpk7P&VrFy6}N?W5UX$TAVIN}(=3dm4Qmf=)BQHpmQfY=b-}X5k>SO;Cr6`)-!>rE$?RY-D2;GRk@oUoNaN)NueV%cG~yHr?IczeV614#nom636+50D=-9XTT4VI4qZV*?<wL)s90M^A!O4@!;-sjU(1TgG9X;VwwBi*Zj8)OnS&WGNeIe3p7Dp8ZJgQ9u`Vnlx$Np<py;#bN4P5<$0#aaju^5oCk*$@{;O;j2)Fo3PC=+yu=REZQ0gYm$MG;CCC<VW@(-K}ch~-6*1=;)2eRp|CJZG>xQUR2fmSQT9XVFPCH)D5|o<C^Ihryfx#@hk(t&bdiAIR;2^%`qc%De#4yf=ZD36=W2&@|@f8DW_k5_dy?g}_=G)pBqOv<o)V>M?|!n{$)*5WpdhE)8{;el}_Lg1{|*t>3uHjeA;*u~Z=!Np?WH_{skzL0@c^{Bs{zGvEe&T<^oq;epl}D!_xqzX=+8`$j#nx1L8%0Y!KS9^mVcEuM<vAfJSoGC1h3y;XjwE-_6*htUDvxMqIUn<J7p&alEgQbQWaCj^+YSpC+*d;rK)tx+^}m$;OcF@n=--BsfUxA)iLwWDp8VA2F#p^lMdi!7G~H12ZF!vh*4*@Qv4N2GZeXK=yT%|I)M-^M`;{yxoE9Q62WFgzMo{hINRr8GXNFpd=joEVJL-@maDq0pb9q6Yv+=YxBV&W!bYjGB(bC@lq1dSQ)vYjEjVhbb-7GP``%YzZk^Br=B{H5LCU{^dB~P@zDc$TYgDm}{dA6?TZ%#+DHoKIUp}yNAOSw$0TX;Yak>6{y%dr9oyS_T@1lpXO6wR5^*e@SJf>qY+8_IR)gXJYxpFV;jo&Ru4$Z<Q^Bltb+eAU}c}%K>M$zU6jO9)gX?-MQ41ub(6ty^OzB51u9mf6!7Nx3MHzvyT`0k5;F7DW@t`JeSE4yc*15BUWlJR5<C;c;**Ns(8b5ff&_uCghP*>UR&Bc))7_Y85G!<or*OGS2bjn>QT$qsU|hEK+KAf1-)qdt0|KY88B)d%6BX9<e%DXw}FH?{oqy){pp#$t>f<Xf}<z#$Z?1ClCv(>5_T8pamS=)GY#<#eG66MDp*eePi}`+l!OAHyaOY#p3EH%#IqPmdNfDCI0?c}dosI;$~PV1ReNaobLw;8LA&zLMaO!#<DFK?h^Y^~z4;edHvMbv-p8(77i9Djn-9fG+CUAcD3Vm_>5)rTT<2{oZcss0&xsxLFPR7=mu0njU6{5B3~L@)Ho%+>l`ttzdcowyeyF$09|^m8JVG2>039!&Mm)jG?`z@+A0ah{t0zzcfASoQE3m*P3uY&$WGte~2+)nc=CX`#6@E9HZTtxd<U`<3oQin9G1h!YLZ{rXY1-J^JI<nl;~@WTr3rEMdNOjHdday7XaWe{<kP%X5&TLk#b1Oc4E_4l!s4@kr7Pe~9|95`!R-@%JC$Go5n|sYv9L_RQNdcy<P9sC^xO|%@qVz_Zq}GWBr}f~x~$M9CE{z!?&oqwIca`%)daGX2Ls1_4KUmTZ#nuH?^6={1i~EmjS?5h=aM=lxYQH8ZWeW3bE9a%;igB0qg28}`;&g<aZ9-V5(5+s>B0%5>n^D8lIif@RR52|#wwBl8C&kMT%=igY@W_ehD_8)kCDmYW65m!0Z4FZOWi_d3&RitlXNiggB3By^_OX$naKF)D*c8zdoJ<!unFB>@J<=$NA}sK{@XrEfE<&=9^%I<pwQjkWS=O}bT7}9$DEp}KY}V3vPRHKy_>-op9eYQlKBO_Lzi+a(QoH&eb~fp7ciXOV3qw^ILv|&B43GFAgFM$XDlF8W_G|zx7t{HoaBv5XfC!8*Is+Q)`K8SledEWrw_Dd3{DXc$iK5^+ZVT}k~xTKvbUZQ6VLWQMznWr7)sQZSY24p6GU%Zot-sVN*LM7=4wkgs8Fv95jS%Q<V*R72H4Gc@YmFya*jRpiaTosBe@csU@Yp_lyN);d^m{L84~-_;7kzN&zd@$OHZlshy0~g%~&S<PCdrXDNfHT!$X*t%4BL_BFIYcZbr^{BlG}*3X4V+8LJr!ED+=@wVEmBrzPnI@x_Cqe}3sGw$I+w5#CQ_ggTRmeljhQu152I7sr28=No12DnW5#(wGQv+Vs}=YhnF1_~H-U2ee&!<&4=4oD=qo&S8%qyj0`83HzMHc%!536m7PT>H2)K*mV!L{|di!?QUE;-l5o5VpX-(b5XQV;=xC&7B60*M7vSwswjZ?C++&CAH{9{odC-x?&^#bx^xpc!+Gq)06YjVu`AJzia~i7oZ2PHYf}_*yJgYNDx&W`N^QhOq&pt2_98Q)4lL|K(9;o33fTdrPZZjR10~BrAfG*G_=142wGm#BC~a;yiHYRrPHQd-&NzI*(5zQs44!QdkdOd)M0uY98bz&q73biVeLsM?ZPUG?ZkY6l?(9AX@)+!mJR$KZf;-A7YYd(ZZVbHlI2}rq&7@`X#EcW!9DN7S;?WseEG-O^SPMVbRKD)EK)XH6u{f~tPY9VkL2?9spWoog!XyZOE8a<tS?=vY<d*~&whkL`!b@oe=0k-)GbaXSGLd$xgE;0pF!HW~f3vNizdj83E3lqB<-li1JA>#vJmGv4G@qAUE@}we)*R>%dTxI$gd5BA-!l5?Y)|jNY5D?v6}o$%rdP#<z*60n3BrBr1;SC9H2^tN^Ksv01eYNM1mepImIAW%8~EG|enp)Q51grKjA1J3aox;dcnXihv76O*rNgC|*T+ipU2RH7%|v?k5yzOW6AQu=$cPud?ielOu#$Evr1Qw3izeZ3(Gy+7M-J_4nOS6pA!=^3MCb1!?(6y4`jZuS=Nn8SfH$u(J_xF2CBQKD3F#{Ggt0HQm6>DJp)Tv%JN#~`-twaw_6~_<%NDK;0295*S#VtY-o3FW&g=@Ef{WNp8BlP#0rfs3MoXu0_wGA`9V*AuCDY>003}e&=4}J%1DaMVy`6YFIN6EK#7n6|qne==*-Bsf5OQni(r7zS{>Za__#H_SuRgP<*+P=`zXIz~bpp1;jubeJnxcSY(sr>QL$ST#40IY8Ai}1GPip9sSi_hPw3Q{+99V;t8E|E77lk?^DxfJ?Y)~?hv`_WqY!Tl+>pg>ESx!4Ni0qh~Vm7Iv&%l{0`IHoH)hNERmU^9OTL*#AB!#N;SuEPT=qvCOmfNKybR%-_jxC0Bm*s}6nBrW;!*ztwys=$(XOL8)HN_RXD5xDHR(lX_?sSJ_YQVweo{t%^xaVOE!bFE!5a6{FPH>U(5wEE@nbCVSd(MX9oAYJ-G0h_3x5Hayn`p7QAQjzD=}X=mXY-u(R(hZE)U)x!NsXyYQh_1-E=}Me=2jJDHz-M!b+-fWpYm>|GMhqd5C3g;CfJ>#v+tBZMdnY*62mbLR#>~-)GG`=;tF6O3gmLCqxb0OC>h!$jb-=BWr~N5e$!r1OU7`(g^F@Sxa3U_t>}*w4<)I_u`F8|rIP-#kn#OncvccVZi`SvAIT*#f`;EvacqcYL4EP9Rh#UAQZze)s<_}zFazO{Y+cj9VagCDHD2+U$OozKZd|)kPmjr-sIcfvGI5ETPl5u9>q_4USZ$eLPS1hXxJ-mvoExPtD=i|d{I1X52f-~}`uC)lC$U1`X2ePK7)A%D7fZxqqYkZ+)v4ecG}d|j%=O~LIg2eP<?$88MlBhZ!IkZ;BTTrA4&ZV9pO4O=%cj2xV8w4cKHy3s$9`b;YKCsRyEFl-MIBVJt<xh2D5fS8uL*lXTGPU_acTYZE|m|Dy&tZ|RNc&Y%IR7Ep#vvEMHG?<@#%PEuW-<Zk__N}T-|7hKOWVmM+u?JUZp_Za*Eo$DNQX<vUHS{%>BjWPAB8ET}D#$Ah<nK>U+gT1#ilB2dSlQ1<(ZJD_)U)otP~1ayaW@)c7(LQKdfHfk?X}(bs?3Cx7GQ$BF%xH^8q3&!UiXZkeBEcCs7ki^MmL)j2>a7Q)nK25*00<cb}_9EayC(ST@WjI|~bLu3GjrrAks<d?0o!%mX9@$7?YO3LP;P04S%#x*i|DqG61l{Go=^35%O#IQDR>S3{(Q)hwy`lGmXY@c3~87*bH_DydsTRWgy<rppiI6EAZ6eosTnx7pSD$FX*6PbP)C6r%1r}$jl4ZCI<YyKD>`g~L2hDmOl)Uuzv5hwnlGgrqF92H)gyOk@@HBL-x&MC+*lvLoMSl2_}_e1<R7zM?m%njK;H8(gZaN?01i%)M()8nIwi8Z)TH0$O30P01A!S$oPS>D6=8A^-r7P)tNJ#988fO!B25VZkqM+_lgU*pS$YkK;wY#=S=fW6_M&&U^f;rvqaqUnK=4Zh`r0s*$tQhk#=%ip_j3*|lzd#)aR`9mhl5D#%#ey#S=Sn0QtDDDHi4(ON_JbhPFLhrKcZMkZ{s78q6%ERAf^}Wzc$s|}nY*tB981uG73hZGKR9Qs)4~H`d;T|Ss;7}j-W83W|A4CZ^ovQBmfu)1$&Z{@H*|*L|Xy%T=6m}|YZyYJ3E$~)BYA|GwH7I>19TI!W!?j<Nngl;k>8#QAJI#c17pj6LgJZ>}r3fg}w_U)OWQLX3;S)sk(c>)cRazkJK^AD`)Dw-a;dwg#{A36SQFw31dpUdyIAkxSDg9Grlp{j5^VHN5LJ?hJk^r|yZgsKNl)M6x_ey)gE%uqq&TDU<f)@dBJd?`L5cYPkur|UNH4`jv8jWF<4`+k`@qOOO>=|kgZW`rDs*+DD+0oGXT2b}(dt?!B{yrMTB`1#MR-y$O_kN#&D5!GRL8lFS!3Q5avpu5X6FflXzGv_UmCxOeQY%8;vGx1Iuvx#<-}6sd%d)Gg76mP3R|-OfNJjxeF0R;_;gZH`GL?r2Oe`Yy9ufGUG4DpxTL0`q>fv9V*&^saAU*?Me4VLw6#{Nb^(2Dt=C5XNy!ztg=V-p0va<qR7z9)Yp2v-54bVG`al(TRO1)!n!23s<u#J>97Z<lLwZD1LjX)Kn9@>1tyuE>m)h!>gR`YYef<;5WzNo*u<)<=S@Q+}`qyw2;yukA~j{LTIi|Li6>G%1FC;K{tXvnvcI&a}?@P4=BJ0)HX;kB~6Et*Xoo>acEl+v-O{vY`Iz@Tk!<4_EgNh9oO%t0W0CZ9i+1j3k>a|WB6EnH)4yymyvI&xZma$t8m5w9=Ho%?blPP&+h4807mC`hD@s&t<-jt0riSeQCcX`MZ;e8yJ=^P-H2Y}}cojJ_+i{PCq0c5UC`ytT78m+07Ye0m}EVNCjrzj<iYB}POM0R<W&1w9Bqm5uw~O|noW*J$OUYi&GS7?%L!*iM2$qa!KhCv_9jzPO0;ew5S7ge?>C%1PV-T#oZ&*3Qk?h%52u!|dntQQ-|)>1W@GxKd#N7!_^$bg`b4dri1ln@G~NDnJB{Fd&!m1N1-1kGbJbt_hPXW-_M+w7Qt%LW4p-ny86nkPuK)O@{JQ!BD_SsL02FzN(QLob^igahk{@X7Yw2QhcanqI836JrtkhzjTOE_J9Uh`37?#(kBc02QG^c=!C!u!@ZE>y3|+zcoi0&XhK-tqswNl1PCiUy*=~v`Rx?w3}dV~$rzU^zs#jsd?)Of_xUqcljwHS_|9f^b^Ma|&hhM_iUCiZio;u0gh#U#7~&Bcaw~u15cb)Zp4r%9*QSd6{}eJCd!my|v`VC+m7BQU_)Mtyq!iy*Z)3lDm0WA$x2cFkm3j{1I_SF5C5Dn|0On2cw&XN0_LKE<cGfb;5d>(NAb{Qq0tDA61d!v9@g<A|9gEYI;=N;~j6dUoGo^(wHZgU@owzjGV1ud&b#@`pRs7U_&%Mx2zCj=llLoG=cm{#xGRPPgJ1p=+S5lzVR|_7)1|;l}IfO-2M{}2<;*!P)^?a(UDZx)r=gfzf$>b#ho@Q@fu$n}6E!}T%kz`%;@it`4l0$c5=>=(aQuk$;A)j8PxMp?BfNC`3e!#7VNdhrG9U~<Yf$-XvNpl&&KLGbqxVaaGyCMxsiBL4}L!Y2{N*lsy-@>{R{;W7#$qKC#9;J443;u*{4ivL@L5)RLG!>Vlv?74(gU6aD-DN`?v2oKO8>bzjeC+o&sq0rDT_RAR;}$uX#`9kV`T<+O-zEaN!egkBK#B(8k!b^4@uov580?(rN%cpJ4x?pu9xAO1U*_jVK9{kzJBdNh>si7ErO|3l`B2X0Ekc#?<`9h=MKb1aNn9dmKAjLr%1eUNKu_J{QDQPRJ5JZKQw?Ln#MlP@QFWVUt@5VnUup9hd2IF*?c|8p6d~c*Pt}@foi6}CzOhe!R5+WFqRR%<PR-896SdpFJ2AAl)hVFpYRR%@+lG&-Aq>6RVErLP$<fq8%evrRw{}~WP9GubKFTs8gzA(sSEz0#Y<0;x*^E<%Gg60b-?VX2-Jk$~gDcCAt_n%e8H<|ayO~W=w4W_=%go8uXqn%NR+a~nF>JA}WC`V5?W+Zt<XZnevb0Vwa790u%=w2n-Xwn*uA!+wIT1bR#?@FvnjxuT<F*i>-lBLcFECsI&u|xM#CFeRsv-wr%uh{zX@Q3Sz>Feb9x=gNXOaDD`a2*Cl{@Gf!0<$Nq|OE`dh3veJ<3K=+ju7%0?Kl?ZhCdR<VW=aP$m^LS})~xC|M8sQf-^$Ffn)E0C_2;(owYjE)}Z2C;qjn{RBgz&`4~YBl3UEvJtbEaRgKS7(mj1fDLI4=Uh}_^8<kOM<X{aY+HkXteY15AR~)rGv`AE#vA)Nr@s^}!BR!ZLu5k-;aqCC($F<N?#6@Q7roka=0x~rNwg^xJ7u4aXSde|zO<TSxPt|nVhL={Js7`V0P9B>E^8P+vdw}5zxs;>ZYVSWZiDQ3e!3Zx`IUiZ5ihq-1e_OKfDI^pq?n7@czQbFRQh@s)!VRyt^%dR7as26NR^l&uz4C>6S~o3L4_a@BK)Kcn5(>n45&e(M!~J;_OPX_t{PUuC(Hyk;mIiuB|*;xnpo2a%B9d(NjOP_CKSNb)uI#{Nz2<yp@wujsTVbuF?bX`o>y3*0R{Q#M$XS*kyY&oowDqh<QJ8<Rj#4pLeWmbeS#I;(5nb6R(}#i;1l4jHkXK1B74AQ)+m!#+iqn}siPcqbStURGJ;o|8X)P(+Na)QuRPuj`o~vUeaV&?`N0+Xd?s&;k+wfFCQlbklo8s6_ZtzOrc7tz=G~?exVi-F?Fpr|Ljl9T6t8L*3TXVYWGsu`zey~-BxZ5oH#L52(fSWaDXD<OM<OcONn%h7d_Tma;7GSiSW>kS^j2|n1Py}EKKZ?xN?zb@mrG`fc2&*7g|wrRrJ5^gl8}X>C$!8b9aIN(*>LC|IPQ`JGB;L{sGGuQ*Gd@`j`Gdz8+VyxQtnm`$A{#dJh`(iQUF+dSpRJRg=N=S1+>{ICErApaHEq?Pi000PnQ0wnx9Fze=I}6r1xKe;I^Zwkc{Gczgc((6pY<!OzQAn97iWWs0|nKvYOkEohS<qG<`^JpTK=U8zz_!GzESHFiPP?5Mcju2N);qbuy<kdIdZ+KvO-A^>A-c=)(obtlvrQOT}U0v4x!6f&pSb%Z2dMY!V@4QwkPu=WoO(nuE_zd260Sp*nG7Uh>$0Jaa4Jm6HI(s1-6PrPwx8)_VfzD!UdRnAap)8VPQm?R0D0N45_!!rxrjW%JDGcDEJtb1dvSYGM_bHcl0$A6oMnVnq-UBP>@9;#&mND<gXW%cwdX;=-;FlJNDAz<>ap=c5AdT-{+o|D|OH2Gpav(3`i4q?<sb89<nzON%yC{x&Ek2`PEcP^nZWS$Z&b3YG)&8)@Xy6OjjjY5>C_!UvJi!H$wbP+UcX&qJ8}gEU5m4P9d@i8O*gPwP54Ka>Z$lT>K8Z|A>Jt5jh#C~UJJfvVaF-49CMi})`E<rj%X0N%f69R)`$xOrC)%xZ_MkG$5uD8@0z4U3xx;yqmuw`W`ol<#jsIInIml5Mb8%jVM<SHav-Ye1orMJZU*(%K#8HN4`EECc`e=m`Bg5hG?U%9&8~xYRT)>moa8)>Ur-0ULlgP>nfa?E)rC`z*-MtA-#Z*eGnNZTqaK499^ERdev@b(jhP+#t6gH7(FfQaR^r;e0egILTRT$hI}dOqgT4h>;o#0uWYUZ83e9GLE(!Gxbej@`{OaIcT&Gp;kl4{Y&D3k?f(<DXh*HTf`2q;?2d#ffOkq?auB(Jx-3=SPkW*`(8_{PmtH><&&f6F39xE4ZvBe`wl@K+OD0EQwbnXqU4l!ZIpO2Gd967H2wjDj}Q?4QqZX5J!g8;qm%jDt^%;IHvZYx7F_WR+fIUmBq;fTu|^IU?IAXd?Ma-<@QJ}x=@2Vk%ylyEa7`!rsm3Z^LG#1z1smY{Bl*-gX*1?yNdY-R<C}uzV?6!G9FA9kaA070^^Z#hV*#cKLfOGZ8J+~#{0jHzL6$(mMKvTGYlFN?;2$>KDeMh}5~BuF>V_>Q`1|z%*G;IsH?Mz4?CqmJ{dxjCNA3(0Qaa6--Ete`H^Sav3g{bg>+b&4*oH3ykuS~i#O#m7uz|w9p>=@h3k9Yzf+ZKW)a`_!-gsz1bKD7t0h<2;|8WNj@QbW<6JO=R^xRHZQLb&YMeMvAV%Q2C#%OQQR<c5{HMbDauHhBsk=9umny8hC$KDy9WPu+t6KM9q7IiR%5$EzS6zIX^`g+3{Rh}fWRzFz=L8de#m+D-g2HpUvdfKKz%b9rBRZz5<8mKzSZ~z)NKvWY>HMq;?`Y_1Qj<Jly!h`BwM$85CTd#XWpmu;J9q+n#*T7`P-B(k-77y1)7p{z6f<X;g@p1JW_GNp}48ppe12W8=1aR+SFTs1!BMo*R=gbw@BHwZpwvN~<Av$!q{EfcMU!vM&bI8|*ktgqQ#avIV)~RtDM?Ao)S9yE2ye%N74qTj?j<57i{HVDgPN9oOIArS%;JL1f=5m6mi!A~>Ll=2%tU_fKwwqZv5Nd{R8jOf^su?Yk*pB*9#dD!;4%R0V3X=X?>(DC!Pm*lAn4-xHP|Yez1_7Wjclrzlfu20(k-w~WdO?z3Nj;x9ZHkCNtfR^jRFFQ)WvV95$G55_>^i7Pt1c+KkqLCtm=Xv2>S0d!%9r~vVCh?hnvTqp`0!)RhgHDvmL%1`4se_0<YYZDQ2V`r6j2Y<W@)o<c45PxOpSkcr_Ihg4@u{=!V`dHye{J+YtqmJmTG75p=T<!=qISjysL3-R{f~QQ|<)e1as?gLJZ3T38{gl3l=S1nd{hhle1Yqz0lki#-0Xo<b$mY$?WT`InijWUb1Q^HOm&y6UZl9PDRX+CuDc}*JKM~lwW_2Wf~5e4^K6Aeejh(127=Qs}0l?1e+F+CJC1X99j%C0QV0(rw_AuH681c-f6QH+&WU!v0A&%FuTy?qw=^<&7S;UU0vE-h}a@=C<;2|<-|Q3F66-MyGaduseM_WNxNMdUC;{vAu`$pZ(?=TQUy=${WF!)>WH~~#q$}!?bqbE^yU5_VFi=nfPp3o1Irv&w~|xrKw#I#^~~?u2@ZTDEbF^JfF0k<ZAw=&zmF%Wl&bN*60R~0X`BXRzXc@bFQhvG`ktT}D!^22I?&Q2LClPA%GW$1001D7=Es}15|!O#H-)&p%{(A42!bF~Tn8bQ0fPaL0qfA@1Xn1PK$id_k`)KAz>5`zw+<>?0L}P~jh?(~dGxzvsvwA95Qsz)C{WOVLV*Pr6)*}s03boYm?Dt_4j@n-IEWfVBGGg!!)jEB5h|2MV?U*60s{yll*Z{VexE~!d!-^YMc$T)#;lL8UbfwCE|+(V&>PW_wWYnNV&6O4?dbk2^{Rtb^*of~qLaMPvXEeeOSOCQ__5}7#%RI>#WUor`8J!Hs$+)8jNg?ihmniqs(VHiDO!FsGa8MEv%ab~#F+Dy?(gVq(Yensk4Dk)XcSlcL61usb<Tq;I=Ca~>g&EOXWiaJF@HtgR^D-PCCbSs)?bbc@6wq4xDzK&SCu+#cd4cI@n`O}dq;YZHyvvIPb%GXj13|XA{S8v0RVfu=YAGHw~3eMmHMtrbL%*|`rn~{bdauhdkJP#OkZuRdb|rQq=^zfYlQ2}(Jfrbv6vVM#$lZ*xDs=1;^td2Bg`#~yvo^|;)B8gnSi)-6yD2MB8xQ~OEa1%6h=sI(nzP|e9n)KK?3{?;Yl7Jef_!5UFSSgq0_uG!@Z@_U!gW@GNZbp!ZbsA_I}G~evJ#l2a_{9C0rT1?8mI_Gn#!Km=5*Xp`j@S!ZH(_q=1YWhkDH{|HgAdoQpC)k?+Ia^;3H7>z^MBk6fP03*ls+rhr^KR*I2Ax!&2knl~qRejZX_=jSV@(*5aDD@39N1tJfwO}$3b{~GJl4#s)sLsvt?6iwdR%j+`vkXU;Xvf;7ziV@EfTYKT*T0FI0^J|hr<Lay)hlhhCC53Wl`Q6vb`s&>Imgbnxl8d_8ebHcV5A`<ej$Xpak`gNN@oMW0mWy>v;h75$G8Zl~7b0XX7|2}cn26Ae?9*J-GiFyyyhk+?+?F@$vRMkg02VN+V}r)ie3}%@Gh7tDi7zPr&(iOO>T+JTw(e32GH<{%iO%G4h#&Ph{p8(>q^KctO^DeY@%;EKDC<;1RY{`b^!Q?%^*(hi&7Vc_Ii_@x9S;}NkbB}`kvp0^=M<ltr5U17Ir)&M1;rxd&@GPVvtr%uWE<7SWFtTYrb)d_2|M}lvT^b79-H=eH+88$MhbD{^)DTj@*vF$4Go8DK#NqkSdy-i3O$N(ece5nlgY>9sSHTNIS89wjuX&gfb-$;ln7}`gk(U9lf0EoI5aXOO$jFi!~uamSf&9nN20MlY<W?9YE&pWA9V~lZRf6ds26(Z_{e%nN$1rCi<hpccZRocld>-W<6tnlh*rAr=vUNX?fQC;WkSy7>Ja*Ljh~hrd>A$EE`SMw;hDNy-P=b$v{y(G*V$$zu^D35M%xwXV$6GgROjS`^Rae63}YTpEB*&1nT$F~gXegDUn<0X&$Q9z`hD)JDlS9k-Plo;kyJDp%RG|}C?o4S%q)UYmFfRiBSl`(4pRpup7WUAiuREntAj{yL;`@#NK`aNb-4Hf-75*<r;@Bmhy@D80Lt6@4bfD(`7(N^?NS&diW&eh<fJ~iW2LsxU0ogdT5qj~Zbb%I+%30yX?^0F>%(hu6!y1d#*V)DB|=P9gc!x8gN9{;7bhnsCm<0VG$ai^IKW^aLg_CqTufXDK*Rigxg;UuAybfZbxPMhg^B9daug9!&X*xxxA>2_+1H!yP=u+g8T)drXDdQ_$-AhM$!o|<H#B5mG_xs<j=xTQSKJ>}kt9F=Y{pJ!SDMfV=L0t0pR<P1ltAQXXf5kOeRvcKsq8SEa&bz}gDo*T4u;}2rEmTybIYaFLQA4Sr<5RRmN5{+CKd@cvG`z*eDY<h97P*Z@KmE{T~|`f5Ublg&w6Ty;~mZ_S}vVVPUcASdN&q$^Rg&~D!F>XhsbZP)bG$CJW1;5eiOn9CAsI&qP_XCJRAckI4n3=p@-t)fJi_vtVeyEe?4`2?y>JeZ%0M<+iTQ2)L!i4J6wktlNNB<WoA?7OH|d{+`VNtSE;7zvev4Fy40|X5sO7t9B}JsI~Di?3a~Uzi4d8gZJqD|k$e@op+y$1OFc=Ga&(#y#*tud;$S8NCL7j<6&Z}mQ_(uKXnhN<)m^*0j_N!sjLxWJl<LJXJOH2ovp@h85E2T*;czq{7trNUAH>1PRt*oNb0{Si8Ny0PGS(P`K*0bE00009{_9vQcd^+~<?O~Q55w#i@}uK?=5g)%tT4)w{cv%sWvoo2jzeU2N9P13K84@O<O|JrblPn=fsprbSJ}dLe&?mfMT=DA;mj^ea!9l<n81AxUD-~DL)469Z|f9Wy2Kr!gmBENIZAf`sbdcylIS&4atqGKn77&M`6nzX)k>bLjNH;hG1h37^WcLm<B}dJOvY=f)4d6<5FUFfo2|suxX=_T%36d>nY0U2%I+^lOnj8xWzGbwdM|z13Flvx^!pf&tq<6EY7JghCMKX-lhmVMbO%PgFaIskL^#Tgi=9cFJ3(&*F-55DphK7k^Sz1T=X6{&O(`IB7-i3P1{Fhov%PIj1}!%h?CxQ`L(_|x(1C+7L_+rtECzk-C9aWvgAl%V5&_R+i-1Z&>)0EYA7~LSg0dZ+*t<+aG-e4&p_ax^qWJYQl$jUce6<W7EwlTBxYNOP<drAUI+mnI7YyfMQ2OUm|6xmgODa*&W<~&@mN10!$?<JH3i*Bmc;uaffaDF2T$BQGa+H_^WX@&8`Krjlh30r6c%K*dA%3x#LrdY@S}vU%aI~}|8%_I%M4pQB0|pXLw8*+@8hDP9gC*Am5VWxlnNk?pS#0E_41V&Z)1Ko$!7B6=9K@L?@~%q+o=DZnM}n7`&8r@7@3x+aGQG4mIhv%OZV{5m>NSO00}9vc30q159MW&JdB8H$X&7&6Ul!tRm(gty$9HNT!MpuOuU~YxvOiY1zD78UGYlgQ6N#ZuZn2n%M{eUf-K#IlwDK#m^NUbB<OTyk_Dg$kGg@c?5cq+D=c7wu(78JJABeQDBlX;?8TQbc+Ou8rO)ZD=BN_^)sBy!2epK$hz)z`eHygX3?;YjZ2Ic&J$<~y$*ie><x2b_l@`bAUfi`%(!_88LGnGJCR%q)URsG0Z-O)GLnJzZ)7BgQg-s7benf6}Mff>z@s!y&|4qrbsa<%51f87l5kzML@&fV1pGT<VMT@f3?I1{)Z9;bfUk{|SyR)4birD?M(YQWS?$fx1FTq(t8#b)1-)~<1meC*MRHWnD!PX`+3G`0X`NK}G@KPejEP6GOPsvAdrc90SbIRv2;m|~Rz<UUKQCg`{#y6l+Tx!B)IYo57|oVB-5vqHP=7lo|3Ce>{xdx*Hv{R^xo5(M=zV!L=oR|{P`QPDV5&Kv!kXsF1r_<~eCzyH2=;WJ<HyF+ESjGK1~Jjtak?$q0oybD$u4h>jWFl)OBU@4#tUJ<%sDYYvvoPB{0EhquJo&BkbxZnD?F@WRd!vbGx0yhV=L`?QbVrRAvfANkp!CIi}vD%C>n!+>0{J_a}!xkgSLYWb-HFyTT43r48@^G%}vpv@tc$Ijl1ZHy2#W_Hy*s$41-7V1i_vNZZG}hQpYdRr5{cl@LXI)}*V(yh2%jKUf%MHTx0hM!uMSUcRXRXztp*T=P6Mq3{;%NDpSOS>NfC3Kb(|4OErYg13Ni<wAjJBN(S@<#4M!1f%?-HN@rEer*f;AYf9m}kdoaK03wj#I*Q7?T}a=;4~;BVLC`Z~8Ekk|JB3_SHg8WNuXwWy^9;<pX>ncJ0F$a=y5c8i%$&@a+MyLi@!7O8jy@w~1n3{9ZUytaHgi?qB*f}Pj?u<0mP#mRxu%Z$U(ZCC~qMi0^cIJi;fjI0ojwZOFvF~lEZmE{EEgnf^X+#r?gl7cc|(EIDAHY&eCtlHL(oh8NWF+!b_AMif}3Uz{hs1zloRCzvDzo`A&8|=KqqeyeQUkd?S)bxQvDiJp)qh=vqVl2p<qU<fkzLf-x3MkR!l9dh(IZEtC7(_Y!#`r^I>#Y~M4(1ga#6ku>Llzpv8=G@%*eyg;4&>qkzQjEIUP)F$TEP~P*QOal4P&trgz+sflB3B4seImHEg&~VANQCbtgucHg-Brnv@krIRM?i{9i5!WVoj4+CRAdlJ`g(=u274p(!=pw*u;vzOA@Dyw!6Fs;4WTd2nth+%DNrq*@0w+P}4oxz@KzAyYnd@ldba^q84M1Ny^(kxZ2iM6p6yx3l=UJ5M<!(0>ofvAT0d6$Kv1*MYve4PB<S_L=;VjT_J0WsIk{p3Vx)tK1sHmKoge1l|o3lzpt!(v<vwNX`aOg7e>PRqV$8fk%3FYh2u6`cvX=M>3@?i_<ATD_vaxIj7r8R$v^xGK&&YY^LKp4-{R!-Z40Nh5c)Sf$aAt8pr@to@(p9OG#XqG?UAbUzT+7EvbCEAaSsGJ0{`~|q*E7UV0}EXJ&g#P`nkpmtoL;I`?t7AQM-L}WK5Dsa5bFRX8)#O{M>T5f?O`UeYgP9-3+5)yuZe#!qW;gBp%r4v<)POl`s+5s{>(+Eks2VUWP>@+mH~Og8sHQl05}In3H2sSV|s7yS^!Jp<)B9R?*Z~eqH7yTxM7!n~>pzw38D@BP7ziB%0xb(+4ntyX!SQ5Vlh;!9Qrs-G{Z`f=$i24dOexrJlj%mQNwWJy;lq6nfq{E~LR?W`nAK3zuHx7sO~D+IYWVmSukXVoXR2ggS6R7EwjR73>xL_G{mq&{99!%-M_(M2&~(mYp5+#LZZO+5+N4HF5Jt2CaCTYi7QSX`}%%=@~^>EMP~^>@j;0e7ec}36^1u2!i~D$1G;BbwwjUPGiIeB+w~AM?EW8Kh8w438hBMJ2v<%w{T(c9F~D`6&^D&^B?~0)CY8B_{qHATv7`hc%TBu5fjYv^{~$DL-*pi{-2_<Zx6VIkkg}jqi{#~N4HoHi0F1JpZeoAP!O8b8(1aGXg}W1EQ^a`Oz~AYiJn<UR7*qJvx+j>;rp<VW!G_yugNsIUeP=g&8k+l2XyzHSm>=p6wM!TS9F@PM=AgU-iK#w%cg;)g<oWE2Upe1=x3=;89SuL56OWDe|jUuvB<DoryBz!Hm|A+qZo+qeYQu`94wNCGsy&tu!p!PPGJm?97yEyMW6&(F{}t_w@(G@8zfXb)!Cx)i@;3q6jG$2M9)8HVSv%!doy0{mg}(NdvN1(yFq=z%UDi8z5<hb%c{pfhhSW&zR}9X#UUUh=_^pC@Xj5r`f|;rEUQ`OQ=RsKc`@thrpPn+e@qgxcpg)Zz0R3vV{$N#!Y|*(37w5?>-vrplI@W7H?g4Z0eutun4!;?a1V7gJD1Z$WjCEha8yXPovWy<2MsF=t8s22W^z7#3xj>HK?Z#lEIdE{<G($!+jS81+GXp~aWpP&@i$A*-^g((!6GH6#<`>R5-lljfH#k|SKq87G6)HcjG|~N!KBa;B{R`Yiv@2LNEDA}Ka$;juZ8i0Ae3~035Lz#1+_$%Em|_Ypm!|Z({EWTR}ceROeHCIiZydDW;_lDQC8BbyRviWrDUm8DH^BLLFSuj)Ch*cSWV9LXhb-!fsytVhnIu}U!1WjCRXzin$VL;^@J^S;z;a5Lhg<Mo-lIIOR?(<yr~B#-@`sC216?7;-&D6586mubaEUHk^*i)BGSEcUFu?$!x9K82>%g!1uE%`9FUc$`;i8<I-%?eB(?<FNNu>SV#%mTI1>TCFZ81r8p&5clR2kc2kq+;@Ga@QAre6#ZoRr;`~_6KI&y#gG008VHwy0NeA#$|PFusEx-8&{rAb6^DeaA*4Ma3+uN8UQJo;45OobR%v$^N9>fl-@JNe=~DGO_+GC8BeQYQIza4<wm!Q@J{j(dS84TqnDi>Uu8fae)2_&;PN?sbz`PhXF!xlaPQGVU;#<dUh^KXD7J4|2z4IF{X-W4wD7I|U+#AgQv{?`ct$X_4N_DHc{{{049jF|YG3jXfkZFkTaED{k4`)KZLa=8oORK`xgkCo$(|aukaf&>Lkd5YjJD*1F+LL95$je28%y)M-MDz1kU<2KZpmcxfX@zgW_A%4)5~5_u?5>9**gR@V{}4x6Yp*SU|_`)N+Ek>E?z?Ma5hfx^gX<R}6$8D?Fp=RQ>YsTQ=sC~)Ib2)HiDHNYV7_#=Yzk}^18v=O1?ByV@nLkqVM0fZqC0leKgMkFnC=VP)kvu|b)JhyKKf^7X`P=j`|vg8Df(L_|9Mr0+kq`a3{_yxWLvvR3B)9X6H-?hr#Im_#t%)W^M=er)iZ0t&9g?zNmYx|t#ExJMR@btAC|4X%SN@I{-Ms~@`XA?^_cxysOFjJ;bPY5pWK>@gdjMge%yQB7U3OHjE>NF1riJGk^J|@l<w}>@emUR2)7#yI@J~e+}8=b%?QU6Aw3Bn7pE0+3??ix&X{IU#-*jy1YE^Ed7(-rx@LiRhA(lo!?GF@-K0_qZEf!UAo$irU-(Sv0wD_j%}993Spk^rro+@aw6Zj%7IGA$-L;NwGj8l8O61F{PP{>%D4E9UhAGOzOLHsEcZI|Rr&?`caFsa2MuF_xq#$)lB6n^kJ{W-JP%!luc^8GkU=V8LY>TCa;c^QsHF$+AmjSUqs()^yjzLSrb@>VV$QQuV!nlUpu28@r*P!0RmjM+slL#O*eO_2<1l4v9B@%l-YG)#^>#-N9QauxD9;Rebt29-!cU@!Ly0rA+R<0qzUcF~s~^S$-4Q51tznL$Tb;olk?n<8NJJEwmexRDZr)W~wPmH!T7{D%+sXt3r{QU_lk98rSzkvE93iXY?eZ+wz#O7N3$!RFaEQR|2ijr?hg;e*u^M0CF^m>-_a17@o=}+jM*dgf6QX1I3D|UXe@GWB*5bGld^5_8bM%1n%A)xF+Zen@y-~&~|*N$bp0&9Us8zTNTtJzj1``zZf|S|H`Nmk}UU&$sm3U(!)`DSrCI74G~(@O!_i+N4AM`(A0re9H&M0Qzx3^;Ae6E$5i&8PjAv?>kuE#90LBRmKR|VO|@8o&k*{;Z78n?>9TS!G!sM`=O8lg5v~cz7MfhA{3Xn$Z5~P;S#JTp)?#t^6t3JpLC+9V84a~I4?Rvnzp=W_-g=$d(oiMrQZ5>|ZX;$VSus`e4s93Xt47fc2@T_}TxrA06O9(&cH@D#tyKt7)c9W@oCR&IWN7~=s((R%LQ0eo_0zUmllQim+&p9xH&1I6h~GY&??Jb-akGLyLb*<ev3=4kHJBwC!iE~4H*U9|lF}O27fY=H6?gwRm2>`wFvL^&S{L<={CzA&i*p)b=d?U4=FzEw)Lx22f?x6Ou%}@->oBtPZMUp6v^1`()76nwq-v-9sVdS#jop-~G7pmLUpJF{Rta<NdR6$^&N7vAd&WMC{RQcQ=nb_~j2Aa#jpYDaMN&Kg@OcHJfoF4;ktD!yTx$n1Vi2~V8o=ol0RV}ikp0W*<LP!}?)wjuc<$%8xKj<#$^m@u4-1@t{CZzw3pVnF+eB$16RA73mi)LS_bH!U6MOBf4IBHRY8B5Q)6+gy=yF6URkD>-#LH1qx9U_>KXxmQ5@(GF0*w6ZW0om@CgM8h{17<*5c#Hm%a7Rn)J8Z%3o85x6f{eh2n(lhq<!4UY-krF!Y=@;)Y%j9e1tO?XEXep_qtU`8(KCWk$CiR<G=DRjb`#!G!9O|K6NKfgF$Arb;`z3J>SX^I<ry+iMJ7Z?G3w%Jbwuo9^z%4ZoS6LAsJ4!56mPy3^x(*A>D)MhZ|9%*{J;k0GPhj55d%*`8MZD<h3ILf@fHAQny;NB<-!`_@#i|$?OWo1uz5SyrbeO@Ue#sm9ux~5anq7SRe>S(MPR|inN>TK!Oj;B%594n?Rk+3Os$zz?lc?SL56xfvV*%-_*Gp2!Mz#$i4}U=n-wQp}tj?3%w+aRt5;Imn2n06Wn4WipN<R2mwBeNGDcarF3ARtnvJ<#a~rOKFYakpEUpHrd3mz&2^mOP!sRzyEmg?X%_QPCWe=6Qj-|nA63`J2<Wn7(fT4ALV;74Dz*)hkCJXjCf$x_MGu7a4+vhj<7S^~rLiAe3yvd+8aY=3b~1iBz!cb%(&lG{`8AEhwj(Zw3q&X?`J#OvxD<mk$mK4@!Drkpg7ii$qehc+8%XhF`W>VHh>W`LoIO$+WPfQanuE3?7zxwUSF)3xv?Mtv*kZfHdyDKC3W84lofAR>=ot2LCbnZAvd42RXHGrS(|7wQkwS&LO{}#t;McvzdJNoo*4*nDx4z!;h2e{jA)hiB*10%Q#J$DDQ%0mvEmj*<Rv_1js?3|NIpM^5hfzgZNooS`C`MH$sN0`||8UrvPijNRt5rpra?YVkzdbw}`690BK|OZJVB?A75zU+M7qGi}!w1C;U;cHZ?k0*=c4lRGxx3$r7}zTIf-?*(NY@NbC45!Dn~!n!?7X0GKi+>(wtcNQ_eVaL<2G3Z(|MS4fuPu7iEY$nlj{}AOQdXc`kmNmNBSP`*^{)8F6ysP-vIvsbwnipu#Nz<AOHZL>0@Jn=(S)}vwmh(0}IDdqV4%5CC$U6x%HjA_nA-YQdu6emP76boS-i@58Z5v+UhG1kAqFr>)t&|`2x<Cp-|Jf|BZS^A^-wKipXb>Tfr>XgbShy<b~8jbJ8x*kB8*Md=yY~f>^-e9<Oxm=y|{Mb4nFKsuq|`#%YGL(=3P?+{fO>1f=uPM|vHXADSfXabCpA+QtY=ZS5`@Ob`BVIpg^y3oL!}?8E^KgrXq~!KVUX_KBwjjXO~5pGOu@BhOj4>hCxEv8jCBH+CSZ#8|Jahf<xV%8Lo;u~D&4G%pcGRd9?z)TQ?Xd>#BCkex`mc`W%b*LV@m6kJ(Zi8=ep=lNPz$wL6d#yMM4Fa;I>B~ISpf{gndrFL9D*DxMy!0>G?rbdF9ByuyrOVx?7s{9AEOY=ps(==e53*D9KQF(hfd)-AnD-g00H{C&(`Fa8SZzj=I?d%5Nq!`xj{@4kad1piu**~>w`%0eyd^Ql}MCje+oLBYr`TN3dr6Zw`{IdvOe6{Qj`3Z#tc+<};3845%%uo}mKy$U*>f?0$R1E;vsoJ+l6NV88<YH3=@3cgwJsEx4?MpRC3hV09l@cevQAe-IG$Nfs1LwTS@Akb~4eos`0v+a(4Tr1jrtWL@xTHy0jO_ef;VP-0kq;oPflvLTDhU<($$ID-<01rnDlE;ODlbvKBfkybkags~p^NH@X>f`H@8aNo+4^H&vxF_zdDZhgSeNxCBZDfeljiWvmJFO7Ex8o?OS(tG!dKQ@QfOV(wB)$WdFG~wfQdLIe~p4zgOIH<2#{-IVP>o4d*`AM+#zI(I9?XpkXM#0wsq3;0=VL-7s_gCgy+Trg>RvP@UP?#%mwi7peO?I%?yMPP@I%bMZSd#SXxi0*)l<Un2#y^4nsX^d$q&m2Rlg&?R~vAeu4UzcS5lS<U|m%(Dy{;zCkKbAGQnoaX-FXZo0Vjy_eKMjN41nlwqKRR;7(@BoyjFZ$5N^1;w#3=`q%d$$WzofxJH0bd7U#ahL`yr2jKX(jyuWQ#QwPd|Mo})#Zv&v&>B@BcB5jUntj@F|==|A7yd|-oZjG^3C-eC=QEu8C)`QM;0}po1Gb0fN@8-#;2dPL;Sb5uD2w($V?*(d-_xV;=BoqJz@i%>ZpId5fAYmg9y4@Q3A*3M3$~HD4uRQ!3@8=kbyrED2p7LqAlo9K|M6w?rVdnh45y%L*O9I1v$+rLl2F%D62)WzD7md?hw$sT($=0-bz-Q{8YXRs9k~+MkDDR>w9~vSa&bzd`ZxqAFF|Qj8`y$oq88-%dlTtRWe7nY{j-p++z4{@tq{SFir`>w_+C&r2*eZ*odS7suGCLwW$DX&KlA>OMSjbKkgP2l@aQ+r!V$BUe^O)r@fsygON4o;o_JiR1+<eJ>X|(8j#mAzm&ZtMybC#JOtoE9S8)-uxSIqMQH3F4`LzGtP0j3O>{_RIjKoFO$dVZ7{W;F>`cl~R=(jI@Zd=h(GnS$P8!0}(A`%)Pad13-9UQ_YgB7`{rP<gF&hKWE<OB;xnifWh}c|g87-(SiXGGo%UKD<uU^2l`LA=Etnw|MQoKWS&U0Q6s>9o_SZ@<+#(AK|IGWAicr@9cG#GFYaHx%J77lfTa<pC*5aXM24PB1m1f`j<RVyfsoAA6U62X^da)V%$T91-yMCkEC>~LlWv3Jd@<d7!)K;1ES1l@Q7J|ee<Vv!Ga3FXRYZPEq9niK>~wgqgW{&`r^OF%FDa!cDV7PU9`bP~=ZGd2-9-r2eu4u*}IKi6VdW{Aj2%gGk>DFaWQmsIc^*=ywJaVsSN4LH)Wc1q(xqF{iF%zZkH9y&|FprM0`1LzbFQns|=W$;Ibm(6E(t~b|MA%w8O7MyqZQNf$^au6)l8FAd-pRetp+_0kaJ7PM%)1iZ3U9+ZB+W?;$OhF%74r?MH12t>@Cfi3b;hIJ|OcsMl8F=W=l}1b8WWeADn~ZZ`4V}Jrph6czFecc<Ev>w?Fm*1-ubi4vTn;qo&Aep>G;9ixY&}8P5pwFxj=)d=F>DQRyWOl)4LfO068daL6BUCo3Pfa506;c=NRjPE0c58_2odv44SCn#hkf7*32ie;qkSv|sSe+-9wG?gpxk$q<)y3UPI&D-;Yd_wm6@jh<`*^?Re5YMR>&uw=q_62eh2C#8Jj(mt_ypgFwOyXn^W0&fkMi60)LcfgfwCFpWAQZ?f@hVO?xZU7rK6SiG@ZMI>Z<9>wJuvra)e^PE*ho5plJw8r!4r!EiQTIFeqp(%<U;(qlSULO@#C+kkO4L#u_oM2{%j)3VqENd$ywG5hq0CcKzd_E7s)>*#-Bi@de+ZLl`fY7@ZGmN;|`pX-2?%hU$b?xdM<?MrkZ_lnyZH{7GOyS8WY$+Y~pl)^8@>(Sz`f#JF(Uq^{VRuejstinkC1LFnhlI0rHwNfd~-;53tsnUJTGJ=?Jb}dT(Z-SdL>{EM@pY;mddHZT<h=SJJ`gD1E;mg383AoHvFP(5q+vJ*_<%aB?ck*%`803H%c7XPSXLM2_T7s<LH{+C9!;A)(Sx8{`q4yWr(k{;#!BOS~?TOF}{@Ngd3!!6}Rk`M>I^DHGSL|$BKg5(#%FFly7C~L}-qAueXXP_;2=S*E?tu?oa>~W~r)Es8B~*kUE#^QRRK$myM$@TtBT=pzC?^C{R@(g@eM+^G?0~r%_FIa2O|SgKHZ0G%!!tF7rB8GqW#iN{MG^J^$qG<{{T9PUhKO2qP<#BL4dew&Z8I=59akRg6S^r+u!j9&js1bWEhT&Dw}vg3yJKyN8{eoW*sX`-0w-pLMMEE^VT(tWQ&!Qpa#on2C{{H1y&orqKmY<gSpe{5-Ek+99Cl=<*M<KZE+&+J!~%}3Z{l2M8La^X&hf;QCS35Kk7eZsi-t38y%05=qP?)my&BJb$AzT|H8*;)#%RmW(l%80;?j(?vYm}eO&J&!3F+_5^aT65?l9~j&hix)EUu!*vEjGOoi8}Z(5`Kua#@#xjvVS*^}vEijZmF@8rhb>KeAq=bpG;=Mx$;=(}K(_`KKooOohd0hAA>!8#6MI-astG={+8|2t8sQS^+M4DN**N5@o^xRw*3lCRea`M;kSeN60X1=nZ7`!E1dGB*Q`pgfppY$X!|X6#0V?qOw)A&d&m}L*JH7M-f7{ISMHIp3gixSdk2%kU8hsEc~i|;Ui1_;Bdd(?sSmha6ComhiX+?SVnj8@95VqIh{{}=s{JR9WySq(x7XC+q@ow5q_+h8w}DlRk(q$u9&~_w^04al>hP?EcU^SBbJ6;R2N4#9uR>)_qZ?pKomBCXke%U9ZivmVa)J)5J}#_eS>KrGyo-)QEj)8xGPai?QYId4cDZ9Z8@6zuTcWp8JBrlj&ELG9N++7oOh`GU<tg>?g6BCO@UK|ez_T4D42JcVYkStAH+d^ivQ|5MAzE1r^SC!T_|xhr(wg~)gDyJK+-_b7F2J&+yQ~}5N%;)t;Ia@t(StJGot~j&DRZ&K=ey-m})tQ?U%nW-EqPj^F<%6EofsbHr{`2M!u!+#Q3OVXV69i>YK-^FQ^AVU(oW#>6nP^8({u)E>71p7D;#-C}0etbOI7_5t`#ml0o1U((Jhz@k!Y(#7H(MwLaJYD?7`M@AI!oU@#bebPfJ&y37S;MR>wdjR+(iuVK?)bQE_B3M*)jMwBA_UeUBAj(@035!wRd#(`nIq=^2yo?Id70mMx!)G-L-+%0n>s_6Myolys-nWG&9FW(1p)Ps-J4R>Qm{pZ%a_Hfo7V@w4#+HvR}Zr}68cHNaVPasHuuaqL!R>JsGZUu`kJRq6nn%;TwewXgNap4Ug7~1%;V42)rXj>~6&Lh_z5!hvE)JNF{Zv-_G?H|ji$|L7NPwcSg0;G!ukRemc(EzOX{9`RcKc=o3Q0Y0|sSGg|Q!3(8-x<-l|JKZL5Zusev#XbVa?t#v()8=r6^}3{r@{S3GV&g;`h8wfXcY}6Ljo7f&KWehq7!^l`%(v@ItS$S%Qe(>0E+kFVME1KLL8?+FVd@{L9wh@cf97zU$(Let$!pU<N=tzx~}RO7H;Tvl%t{FN)Ju6t=T{f%GT!$jj}JsS9BM;_wGvqksxZJob1y^dS$6RPzf){{>1oLYcNzjnNSN&!6AoeopBJ^V7@B|aS-1N9G9Ke7zPMt$+ukSw*ZC=O%<lVs_B2knuKGwnB0&(;@iVeMUPrbvE_2RCz24e2nl3xb>3mAdGz-gpNi1xO?4;V>z+4gb%<%U0)^BQi@D!7tB<mv37^K=2r<?5Oxyq?On%|ao)~v^V_J;`?6779*CMBsm1AM2nyQF<Z6oRByF66D#D`Hwr^zE%<L;T?Bl5kr5bfA81@LrmQuihmm&xXO@fIG_LEZ;JkWdZvoZAMC+6V5<=5$K-FL%s<vU7O*d<aL&N5*{i$_6$!LS@4PY)=DP3*9a|KuMf7!?0Ds{5rNSV~?j>i+?jjt;Ij=k2dOd8HZjfwzyVGhj_y|L1mHMy;G+2mb9rLEm*9&4v+)u0=@$B0<vSqN%lxegazczxnS0t-?IpQ&iDewk4#L^_x9vMN#Vojyb-M5-8n)Pj5=rf%^IkmHH`5hr0Hu@21Y)KX>fh0yucjI#e`RlhO%*h^fk{Tp+hI34X%MYjg!8&V48Ex8u;4=)B?LOHs&H*o6U<GGb*}dq}4K2V!4nz#<O#-oNi9p%kCRI{(3F}ReZf_MYY#YGOu&{PBcLKqFUM{)D=GbGXg`q-qV(P)=wctgqEXF7Kzml-Xu*+D*?&%3hGwl&TskvA08eSG_H}F$R6MG)9`GKCLz+#DUC>HXz8lNr#o~B@n7e;A0-lBfUOyf3p=|t>H-X52?Gr)At9k8XAu#X8lh6Xn_>4x=o~9<;(jI-m7cIVo=8wUJNM+lszHfB;rJXncNI)TH{2Dak1}S*hR&RbRTaY;1?~tlSO)D37%z@IP=jUx`Kycvg#kw@r8ev~Iq&z<eNU80bWo5C1;WORIO$X?qbJnP)dwivV#=Pbni_RvQ+{(UNF#;vc@MQmIsY~FnCg62h>!?nn3DdEyic0h-}#dyOfV!|AozKnRnzqTR2*nn9#+Fa1g;LaPS=aUFbRl4t&Fr35EiKv{6rR{a)codOljsaz_Mx^e&@?%^1gYVit1bi>kO;l%q}p6Bd|oos*}njfnigm7O2mo&>-RA;MGe2&uY{vfO<dK_Z%qD1jO3iY&Mg{WTBXXf_s9gIx(rob`*q96MjGrU0gV*3n}>JvaN7bFm0DuDr^f%gQiWBNnQ7NqB1ltMiyS@EUnh!`aIGjMensn(&Q4weqa;y2%&WOC^$T<BG3R@H#@3Tsuga&m;i+p<1Ik18m5*~27i*sJFF2C-ceK3(daEzN#W^GYIWXe;&m)<eN?S0nl0@`W+|+M0Jttc;D>k8U<HS|JUJ@G!)$+DF43ZNICW#Kj@n%%fiO)D4h08@f+9tomLf;H295#daI2{X|Nh{7??DKBE@RM-uu19K+*rhiOLYS<ke~pB;hSo_n&PVziq5)Gs{pD2i2;y?*!;!T0vK?>T!>Iz_V?_6%<=ho0~Yx1bjnDd2j}#jq3L!=NT?I%z`*b#-S7=gB@*)S$$w9>02de_&f(KHTfTd6y6F1p2L;tck!UWHH-B$-q^>=E2Yt@g5lYt}F7pY{2@44xyXlnC>Bs3hp)#0gQ$q>J(VaiX>GS<J`{Sm~K2na3`O!hxjshI(_@Fxh24Gll5O9Db0@^QQx1=s7bo`v}vm=8KQVCx}2}8ue_tvrTlMWTsK4+9|8@A~d8s6;37(NK&H?=6Fa(8J2uZD~tBZUun5cp5R$s6JCq5EcDHz9luD~zA9Wntkc<!G_)Uq3Xpt^)8OQ;$m_Q+|{EVZ(D0&KTX_;q%24z6K+O44vShz`>6vSE#j+x+X;@RWS7^m860xY)_fub59n`z_9W$6cpX#-{Yxl=;)j-NTj4b^coRkLr7%ui)(pY_uo}@hIt0cSkqhe^~~zbM5&(P&bV%m-g9imr-|i^(dm2lysw#r9ol4+=6v*@Q8^)PUf8bL{z^)lV?#=$EW(Nk$lsdJr)-AZkD-Cmf6(6<J~~*j@F_zP5$pYo(1wO)>J&1a&mQfckc4{AHfEYA&~&}1YwG^3eeV2mxr%AIF)oD>N&nkNymqo9ZJ5(>-18OT=7TQox?9uc*A3wh@rZ~>NdIhyy&4dwR3alEX~<5upv54boc|#7f6wK7e(C)CHA&lw@4MnH==H8KBT>Tl80e#KYAh^t1N=B65XS(KFiZ()g#A3y_>d?0O(&&Bg0}(*2SlKAG@LHd*ALk#lsu{Ie((Jxd;Fiz=EFH7{Do68ln>WQ5frX#7a<h!3iw2V7vx9SGQLP*>=kQ54Eoy#1Ma|c3Ws5~h9W$kjz*2<qr<9$hr@}$63%)XS;vP2uLNKI(P8HebtFgH3L681p$(-G;ljeQ2~~lIH@soIAUEH7s~}(?bnh0CH?^~=vcnt-L5<(<O^H*%73?}4h@%#VAM3b?G_9iG=!*-kTxwl#v7s!OC^%deeV#04>7?wZU0p*MK^wnTI4lwCA=8c!Fc2_q{kcqBY?NcST~o|Sja4dJ6}D8^rb-v9Fzvxa;X9p9ho1xew44L^w3-9;1i9()4)acDeQk4?`+9z013h2-#6Gc}{g9{+%ytmgKLqFhRfYJ?X7dpEJN$Jy<{(6BEic17Bp?S|<6|*fllDMCqq3&699%X#@r4w$4@LSAdJokjw>}ruQoFLrg@uB`F@@s+Td*`5HF3r~*ie{K;efVsYKBGzGX+FjKU{QZ;^3`Y-EZxTMYBnc<t)XjrfyKMS|4B#Kxvr`V@v5Q(6D1yx~TEoEgIT9D~|`vVGp3n14m~cY7~o28tquYp;n5;f@!YS>a?k2nBOHgN8oq#+DBQFP^*H&WfLwQ9?~Vl8J6&KVZ2M3cA}`|y&yDs&K%AI<y;>%o-^LP*yvY%>&)YzP&YE1;n|=_DXF7nt}cgz7_U}(O-0n<ok8hzrfU%DPF)v8=5d^Tl=HVP7L<&-Ai$HtJea1bADA#f1rqFY;XKUMI}O~MQ)}&XxF62p=3Lgb<f6LKnU<C=sv9^r1Fl{QVBlg)7=eg|0T|~VORKc~H;|?#xMXum?QpCWLfImw;J_3B`~+j;@IV5q>OeuE5ui$#0-~`n%LQ{*yo!oUhLX8p?`0aNd+(k9McG<%Gt=&U%kjR@@6B%KkcHQf_71mR{tr5Y;om!a_@tyz?PwU{?GV~6q3j0tr_L!q&n$eeJ(c}bK;Mlm6`4K84jYW|Bc08g(&sYW@w=I0@;>nh+us;Pf_7W+z1X7jcW=s=McCH?md7O|u!2<W=zBM8;Wx(Hzyj=I*9^q7&W_#h_so8-BbOdGAGyx;M>MLayS1oN9_{Ip`)f>k*!<_cCZqM}B5%g*KAW#z2&Gsb1`|q&I^1sqPUHS&k>jcBB(&~b1T9mL>=`?{hmynCP4Ws?FeF$yQ&4Q{#TmhtY<D5MZo3qF^8qd6&O=;K)5h~GRSdn^{{2{V(fGUu-;=2KVs37y3BC4lKK7T<!Wk`-&(w+_nApw++qGg36?&lJv2IW{B2=l=C${#M_EnuqwK`GudPNz1tM@Cy>_)gS)d9ap>*zQno>h-k7R>TgT)l_gD7EWr$zgF=x&Z=)ovIZ+3<_m=OBCfW%Vneuiv!~+I@}S3l1xk<AvO;s0s-U;n_*x;)p<%QIoPY$E`%zan;mKPHEB6YuT5>IX(^~~R%e=w+0>~_nrU~b6@O_Ms#F+jD&&gfG%#8vLt)NjYURmfG8x952hKxm&}vMa&V$5?Se35nwXX^euQ`P4?Si?E<7`!IF|F1P1jMme4l<tQT?g!<pa=m0xw<YC?*;4nWHOn|lfmpAO$ew2#1`8GC5NSM_=`4@FYE&4f%0g~x-{!yv-!sGEp4n>7-jUp_O(asHQ$5hFE@8Uhtwz*ZgxW3oey%qSY_agHZ~>IjmDE>y^rym&GtC5JDkq@=z(_~gqFE%9A{T?&N*1yj5-$=n+U?ZsdiJ3ah7w*po|NiJg=P?X39)#PLn0`IJ{|WR8`reU9GwU-elB?kRF=D0kPq5IIw%}MLgMVYpLr6+f{v-k`O?%^&sX*J<s#nlZ~p?u}SDH@|!q32t4(v4>lxIfQljVA`wC<LpSu4-$1FOE9+GoFar}3*^U{44Tk<QIvkAFReHWMEGmIbcpRI{gjQgiFPdnps3Z&vW$dJLH1f$RIMl~*fp@FRyX=}iFnjd@A_By$Qg@}asN{F~z1o1F1EVkiARv;7<l%TY8cgFnAAY2v2vZA?g^1BoJS;_Y3}vh_2mulT7(jpkL;!(%PQ!4VKw;nq(6+c!{}e!^P<5YrHKutsZHRQsXv<g?RJ%?`E5Oo1lrB9o->fpP=?)Wt24_*FR1@tX2}Hdob+!;@3~e_^Kq<kHeGYp~Z2zMAhk7ZKC`wtFW^U93(?c3%#-uL~6mph(l#M8U{Y(d~mN3Qnz(D_98V0qxabDjTALk?_A+Q>5AedqG2|W$&j2gqIg>&{L?FP{|mqyH45+QEKoUtg%r$C|E5o<o7gZGFaB@2HpVPfk|wrYE$YcW;lMc%uk0B4}Gn-`m_BTjr%qM+qhP!DeHQmV!Fs_T+8=E*;dik_iH9YX(SXk9p<(KY~Q!sz5U<b{<?q)$slz6Tr6L$BmEE>=;xSgQ}GrgwKOuvE|S{8N2;hhL{3a4MDa{xg>{U8WR#Vs08zXYt<26$y#cXt`(vxb_vb_uWY<d`rqHGn95Yc#(1~uF^azh+ZT{d%MReIMxJhzlwLrJ10zyzryQ>O5>$s<1)X#-GY6qX{I7*MC;zD#KZDcs!7ThSi^HBm4#bYu_whAP3sZOEOAhsvwP5>C%IcX!$MEfpgBI)(w~m8MDrPDJR`(ImDC?&NtL;DOln-l2fUFko3w+Pa4Vn>sMxJ9G*m{n7`@3a2+M!UW8rZFW;QF%f5E>KI47z*;;A%;li4WcJo$_MOCsDG6D`sa_B$G*ug3{}cO~eCU#+!7#fKWc2p$(wP{Gkbo%soOQ=@tBy$(YaEO%WleIEH<h3qof31eBHT2|TN&5VncMTQ2tGI|G}?ABuDF(GxLJHcw}?X9|Vv51e+64I!7S;-7DLmE(Mlv1zKj?M1otqGGp?W9nUtEag&9`)3$GEU8q<ZL=w=dLPw>8fQh>rD?zqv^op+@T`kvvD0|=7PkVa?D1U_-YJ}?3KCve0MfyGtm-vcuNq;R`{D$W1b@3vQ&mL!?GDqU9cmn+SO<S2M^ibSCOcVzqFZv20RwR^1>%MiM{v}%!o1b2&v|hAw6uw@be)Fl^2zwZL-FwDw6eFFUdt8`#t*|#Bw}=ux0NCdQm=(iv`>8V2#O_9IEH2!!{xrtO&|-WxE&!+&pNf{I3OLw{5yafAI|3pHwi<GPsd&N^EE1AsodYsT>?nT`qsA(gJi&)Ll3oergq!CB0P)EyfY&PF{>fikm-!-l+H!IVo>-HYpZX-2;5GLx2!yH7QD<MRXAskR1zyTlOb4uaM=(U^c2{;g+#=k?s^>RI0P{0zKZ67n}(vn}<009e1G<>vI<Cl~&}b>=z$qmnNo&h_!y^3kn8A!iNwB&dk6Kxg!m35SAI@IizbZ<LrhWDo=xFzHH2uAu}T+opZZ<0v1?-J0P8curu9M$F%PS?a2LNPdtg?uRpne>$XY@D29DplDClu=dA3YfAS64OqEM5=-d%qd>R`E-&qq>Y}v0a?N@f|#X6JB23c!{NX5*<T?hLpkAvdyn#L8~ey!t{f?=EKc?m;C7qy;`HOspxO;;A3>pKLvgc43CG-~`@uvNiI{V5OW4BVFTu{ap6)rtDInE9Y>GRZ);nnma+w!NL@%h{(e2)-&CLvv=p?O5t3(Em?5-7Xgq*7d({eL$%HS2+>tOSksy7Evh2fb#VwHiZ#&N1U^rQRy5}vSM;0aS05feH1T=p#3;u!Os4BWD@a)dMe|ZSIx9-Q>HrW389QfG3BrTaWUfwa0uEV=jC?9DT@3-LS_O^*@1b6aP>A|&bwX89wcr#5<vudp*mV|{`%dw*f2C|Ce3&10f#}-0@<`gNjuU}Yq=;Mwx<z|%`CQlpuiyU?zb>mK{dAIf4hpKL7?1HcFEEHf7=6OU*Hr3D~&v)ux|QIWx=21lxQ4%-Xs`ddiun#Q)#-Xb4RG($M=1-QKM@Q{xm$Ca*P|-xx!X+UZC^O+Vjh-y;4$d18X8QA9MPpkh;Z?__UL^3?t_nW;w!T3l2-0dGFjl7aE{@O~z1q(_4n}#WAy>vR{>k=}HJOAv{ed$|S%$`J=i7g?W8}pWh4VC-n5k>9vhi95E@1SGA_WVkvFzwyd)!E6FqJ#!caYgPL>XOz4viY6X|-hx!f`WR0BFd*}A2_&9UnMm>Oh@tFdu-xF1u|11ni11*Pp;Ei13DzyyxiXp8;{dLk~P%Fz7Xo&XO-=g!f;e0B3KXyt|RHr57W}0@AKY)^pL~>e|!P&%eP)pXeP-aw$;fkU+qe#nXDuCPThv>^gseF77O6PnB<M0_=DkobQ@^$VmbBjVV;Geiu^3_?=M2bIykVf?huh&;4Q#a^tQ}7i`dV<s5GP3AOr5-t1(Tu@=bk+^4`DX>gGv)u=Fx(Y*3~t8@Jj(VB?^+M)$1rhLP?TbiawI79s&d#{Tf21Rgq2g+AWJd}-xy#ZmR~IPgxbhKNz;tmG-m@pZ8-`SjdHVOAsL~Dr!@;@WGlac)(+JDOB$#mP!3?%=b+lDVg!juhW`PYRjY|9*a%$JX@9a0WauDW=32_UQY4gAus~dNRz#u1p&ljh$&uzzlMPq$tXX1acb#&ohHoWN2JQC-C8iVMb>LndU~<ED-ie}?_9VT7pK1FtEgLQFyg#Eg9FowKl^Wg4VVb7?(?G_pN#eNWC2Je23fSx)s7qGSnJz#HPf$Z3TU!fKMkcVsF&t29MdA5^;E!?Xee2Q{mvO8snobR4eNCuXa@_U|EYDM@zIy<vTv8fuji2&RYjpV3t@~o174qn6jwb08(pTUlgpLz!nC<B|;YTSWA_%HkI%PTy+kmILm%1&VGR*?h?e+OLSgzD+AX56J{q{In1fXeG%dFnk`-<r@_yK(AD`W}xnpCEimF|Apj@&1MLp@96ZjNme^qw|%Ja36}%8nl`ZClLBClYVxk%z!wc(g`A)qw_X%gpSKzg31V;TU4dfzld-h@%27DmkHT^WP^qVC(~ZDMPa_Hk3nvD~msJ^CR^au^XMRJn}l?P{1<`g>X2Xqe<Qajn1HV&RgnbICDT;081=bn-FfX=Zw%txga7USZqTbjnMrHVS||90OE1?bl!VW*B&!5iCd=+``lrFMd3`xKPqZ*EZ?X|dL^p6dR*KQNBif@_wS&EwsQ|)Vbj6`O-S0*|HFclM2#3O2)X<STL6EDZ%)>j6=9PbA<gLQPe-UsB<r7qo*;<9OHZm*yeL=fce1y*k0u`KDQt4~O#?qdl;%Sv$vj}bQ8vz#m7I{s%ne`Go6ZG*h)-g&RWog8hZ>I%YN#&YU>?K0s;{=v%YWpehs(v45-~RBrg!{%8i;qmqrIXcp9o%X`K_a`E6%8q4!h_iKJbFcDCsC?*tne?cMvNYxk|MGCU4L%!rodrd@{RrPTm9i*zsCj(SA<&q^#QA6c`JF^h3e^OFcdYY=<mqI~-UQMO%%EPcV-2KXF$8^o6-o{5UpEo97rZHRIj&nW($Ca4iPa(eKyf1yZV<VJ8h-vK8KZ;i)Pc2KBtz-&8hJ!YLdGk!i*XP&WwwP++?^+Ar7A@du39sYI;Bpbm<RbfHOf<Db(r9DJDhWFe7^)YC=BiB818LX7u>xJj;t6wa{)1%^FsCxSV_P+W#o*iNykBkM74Grft8i{cNWa$|IioSiOCBPsCZer9q})BAV*QqD66y086Ky$aB})gNQ8)l2K;(tou8jQIJDony=AP#`rEa)BOd2wRlmLbHmyc?%(fgm>i5g(Tab=9_JrwtK(sfIj>}U~=Kl^>OmU4hga_V*kFyhY<O3&SP0Apuf||u~gt>dl=$6T`$mqwK(jVRC4!E=?6bA<2SQ0P%<ohag7z4sx6Zl9)|nqJn>j?0IHetKX|i=UI`h@0uLNXIU&Me;Gq5&4S9WjBhFnc7sW@SqFz1;ZU6#gA(04e?Qh;60(3Qef#)K8=dGwjhTr3uCofl-D6z~VK}lG0Y9fder@NhimzQ7PnA^pAhXhW(ccq?7uLXCXJuBSn2Cd+7{I5r(pJ$7Y1y_sL5oa)s<xq$wuuwrWf!-c+)v5OHgIiMo9MR5JIwioK;PfHn=-{HqrbJE}P+5iIq2bA#aI*2aTu7C9j`%07GKM2b5X+xKNqsNk*>us`zJs+yK)u?{NYr_{PdsJhAQQurAJUTIeQB9HUMYhU+N6#D#(Pl#Tl<{R9s@QzO|&%#9R?klfVFDb11bLA{RTJaLNLv7QOPO#{MS5bkPl-27t|}nv|(0x7!WD@>*DcbDd`tlwR8Z$_Cw9qyNQ)!6E)Lma%!;=d}?9YXJtHffp*_EL#h8m9L>v>h6IDHZ6~7B+BU5nbmIq;)~90M(;GnfJ4>3?HXz7yp^D1O4p`MSCxwi43fopBqf(47qpEf)*TBMp!9^2y=|i_S!MECokja&ZI^bm-K=SX0f<#=3lisPe40^^gv$RHiX~*|80NGQl0s?L@txAT~*~3yt^=U~t*#h-T=hq<5*pQtQUSH*$=)k+X#mH{N9j%Nys}wB2D(cfs^GIX<0Q3N^#1twzuAeeBJB(yrVgex&HnP>BpTUP$9>zq^RdSnG<GQp_ZF#yos3cH=eHW#BDIO<u-$@nqTOqO$c!6&vju6`fRD%2$r-Ag~ArbeIBY>zn{<SthjtZH46)%~;UA}o+@v9?U4`wRbu&E8N_5#kn6dB?XrYUwCDMRh_FhXm$axkigrp=izoGP)DC+ye%&CjqM3}Zks>1V*d16Vyeg*jwDLJS`kGD+#NzcifF@^m;N+E%P!u#ytQ7ZAT2zRPh-Hw6dY-l{`@2o$KWR8^p8!--kS8Kx@ge7NOq;k*fJn~i7Qd&j0R?W-2V|2x5FRacCPsyUwC1BO>L1z`NGUV>*@0WLldG~d1fT=P~4<jQXG@6QzGlQ1Z)lm-VWjDIJmocuB&kUQ>yxiKpW)^kdKsFe?5mgU{x;ct??q$unoAg8-rDSef5^uvy!tK^Kl!!>|7W)TtSHFsnyQ@YCBr7|rh*I77ZRUjk}Fb{^Csvk^!eIYV(h}pGdDY|AFVxE_9+<6&;gYiN0qWBDOS=`MIK)Y|gpw9mzW$rQ{sJUN3wTkJCTCYr`)fj0Epx}0#nP|4OZOu*iePV@LL)ErBxHUZbVtqJZ?+`(FFyec&Yq1MQq)~f0tg9qmbKaDW{}_rLj#L;Lb@aJGictF(*mO9XqQhYt{!1!#4o9RqVOlHr@b&R<rq?g`0`nYus5XEtMzfKQaeN%$J#Q+;)_u#8lIQVfPk?P1h?m5JtK6A`=_V2FLs~i4c16u0;2JNA&U`MiJ-T+EM<n_=$+PcU8Pd0yP<vJES$O_P0R`m7DR}e~28~b9WDz3&9Z+;EgCZ)e_<s!u;Qe$KeeWw%rJ?J5F@KDx%#m{9?kWG}>MZ#hQi|T)&t>n=EA#EYkYIu?y?hc;4m~2$BHi$cOmt{9da&s>uYV1QJ}(z<d_^}!qROxYdN7K%55Rfdicye|;Hul*ga3iaKs@E+Wfe$TKuL{`oU<1WieYz9^iE;s&Rhw<pDc=WOnO-p_~xK<QE0HhXg<Sk6jNu7g{_@tm%N4|2-&N8%!mGio(&zCkb}1ns6yE<K@2*!=^zzh&{M%Z_M?|fpf$KHj-XS1NnQliHJ3ZjQ*o6I%L)Dyu0+zxqJVW3)Zl7Wnd!rAA51GwQO@UH55Nbm56xZcs3TVtAV?y~k?YiEjlo#+r&@x?{sc}?US$15LzaVT&#!Avwc0Rdibc!61El1Nk8SHQf8cwac#pl~+w-O9lOXx9LY5~Fj0mlhzW?BdC6{@vj90kntZ$<v$+Fw76R728s&M0CO_eSq`_Ukw7meg&b^K`AgIfShC?^Oc2c0QrzX>vfr*r_CT%>gJJCH*)$heZ04f39AUIl!!l6AJ-ABc&Vfg|31o-aYkN?oCAF(qpeBh`o*O*`(bktz!Po5UtL^C&cJTAANz2XYmU^_h?$|3(AI%c@^uZ9rc`39t5CQzm^Zlp%eT@>}F!u=yaIEvH@GDE{6%_(%kC2dH?$)~itjOqNOnAtgv_QACQ8fzkJz5<QY8_wyqLCmdJAMYylaX*iH{6QOAWY|7NK$Jfe0stW_oYNVD_rMg1+mBDjTx~ceK%e1HuvF*(Ju)+(aV$Q##QzZ8?=&&_W@C|Uj!T#kG)MV5)VqM{OOM2-Ngb)v74ouo)iXUWYbMqdxyQy|6D;Wb&x7QU^L;!4`g}Y$Rdq^Qqt<Ek>Jc{dMU*=;6xC`XIUits8cKF#m<H29Xfur*<u3!4{lEpD%7fcB4kzD`saXzpAq!irI|6ymCSwyF>w`Tf}4v+_8QsdjO3iJd_FaFn#fE1Ol?!XXs2k>3F75N{eZhV~NQzv+u+uzvgQk_&l_;FyNX~iU#$dZdf(HUSWDu5DM=B*qE2~+6z+d$j7jGBCs9^`0#OouocSW~z=UeycucmaM^!kdTDjKX}wkV>DbqH_v<0#dX!08mv6uy6#Gx9}2f8C++Rq)YW!7=12n>}mT^#lpM?Pew#E`~f;f47T;gYBDx+`otc|;#Ur>=b<Er{JMLv_xGC_vS~~t-^?AT9n<U`rM|v%l53PM2aPyC8ymVvdIer@I9KGIfd^%x`X&2G2Lh!$0vl@-90}m9ZXo(w5$u}FSGo_uMI%EiUhYx=J2!+fgj!p0&hx%{hW7@vx3c%>PPCX%Q_(N8SI`<?E1Cr7)6)hq1obQ7>$QX&SUUcR$rq(&^;Fm+GCQwtHqnjdsbJ8KGW07gdm;n;b2@41lt+#UcLsccE0e!@f$sq~9c<YRC5wG1b)QhHi*-sJ7gC2pI|B1t;&jb4i41sfr)v<uz;5`SICv2o@}~$dvAJ()8~hj^U5v8tY@Sps6Q~26^7^-rPmdxMo8|gvVX~EgG^zMJ-ol+7Xk57C^dfR^)eL7UDW-(GmF|Smu-rL7nrUab=Gi#Y1^Cm%m#!eklK8sCXH&CoiaA<{O@1CS!2Pj5?HBkJ$S{!uvM(z{YH;1dd=aiK<*K-TTtnp2SzNhtASosof|oUwGR~lVOo#76Z8ryP7J>VKXe-nd1BYa9{7!@5N^a;Vpj~e%M$W*EMi<tcewXnfw@!gypjGJBrAlbt7HI$}zKR7rh=z~CEd!LK25IG;VV}}ey2@8dCl{@GoChLOHhq)Fi73B8lR4AG+qgO_&jjHZYgBBiT&<ce{H1f|k3ZFu3QgAHFrMy;l!;T)D;6`<?b9;oySrk1^}!8uMhi6gT4E-)YTg=7QAp}aQoZCa3D26ygmDnCAY=rrC>#^zuOV^}rhjbVU<je~rKSO=U4{<gxe=%u@XiQ6nt4BvQAorm7P`fDBnJ!V`QKzeN0WcjCt>1;^VV|o*3=FW0A-U-d4d%|>f=)6LjSNiF;R=}R4j;AE|HFVSh?}@J%Vu@5f~z|CI&PMtGT07P1pb9S}D|%_M_L_8}s;B&NNnj?KR-;xxa)3%!N=2>gSu$LP^PCkh@1Wrn}Vxlmc)vgKP#8`%iQhWDwU~p!suo3N@AfqPsEFU$LiaQIZ!aLk{qF+`4jWY)A)+k6XnrZAufX5TeTneFOY?Bm7vj{Hj~MeA)RnVoXX&#@V=CRyBjs#z8N~xb!Dr3s{bM@g0xyt|RUvo-hE!3ibdmL)#y<``S`^Z@ie0x?yx%2?^A5-Ep@El92kD@#uCNDyQ=%-Gk)W#%k}m>d5w|Xa<q)=M{7>&~z(N5EQ!%+XD!Sh6>_a+965w3SCSW;6F#h`bk9sD<a-IBCn;{8@mI>)LwAJqo0(*w2TGpu^oC|g({3r+#hch%jr4f!tw;}b|E~wW>;PDs3&++5@)z)ZYI#QUm1y8<G7%iFEfE<Y>0di$rwJMo{20-BxR6vJqAUIl<oy6&VJ#NmP=)AO4cZYeHR58Aca$-qC=jPlVCwT;W0Uye{T$9xUFG|;gGSwfA3~)5)7t6vq!k(^?(+#si|K<*b<_3K;v?2iUBdJ)x1KW_cOe1`MX;lJ0d~M(8B_CS}aLJ3Ti}r8v{>e_eeVL{7AePk+$#47I0o-V{)Gh>Cq<3VhTAMv4}JMEprH9NM`l>Osp)}bX~F_0Y7-xl&s)|b$-mHh)bkDf<sbHoIzsJxP6sPADpi1$k@|?xTFsS!Xf9P5?MAR?%Tic7zr7TP$~>W5-C7xrhH0qIr+b|&Z3pLYzhQW>^L}gNhfbhqiLh=lAYeeX@qxxiA?U(e0UOmTJRUzbDjBZfp94u5QlN$)9<sjfcV0B?V<V~!Um~SuE-ElgsucHRCj9NI+4;``9!6P^`UhtM6<npKP9Q2C1gwZ@6(B7o$osu{IekZNZ35go)%NoPX9i7fZ)1*n_i7z9&{77J7}(|<CKb}2y(pho}POiW<lF`DJpIlS+)hlsoW}62oh_23W9*~DEz#ZzXn-9A-P}cfksu128aMKj)km_5+Bcb!klBt<qIixrlsN;J-um*iPTOckI!l66=$-RCz#%Nkr0EFC-9L3!_;jlXgzm`1e0Eq1l-J~+mttRQ6e4d><Y<(_r`8JXq#D8^$=@GF(m4%zrBLOi&Sx}vbGhKEb$*h-kdos7YY<m3wK2a`Z_uWRct^YXbAJKO(vNKX5~}wmM$3=m5HV{fzS(kIg7VAtU>I*<NY_G4WFQIJP~5Pj~8qycmB3opv)t&SqRl{UR@5;>|~hMAlQul7bz9@N{P^D+Ck&@xrIl<Aw%!)Nv+hu?8smR_iHTilCC_>2GtSCY*$`L5VeP}Bf3kG3AftOeyb4M0U|x;%uPBiuEnzjMRZ7gi_*u?If#k<s0zw}f+Qg6gCkJG9Z47hLQv#b(gr*?G&ds$-W*7e_GS-iOh=qS7mIcGBhLFwpt=yxv<lwRPXLFV$TKrl$^Tnwptrzh2wK{p^5vlPA4W&Ec1qi|{CtfxPL@8JM%%J<5`fjG{s#V;&H687h}uB6D$Vs?{-Zy%RwT}WQ8YI8ctR4_jC9To!+OP}aMCy@7Nhysf<v-gc-w+)9;Z0|0B^1eA?=t0ckv{Zik_4XzId>^WAoL8%u$3XWMo2vmdrp14G37Z{o54*(!OiMi*7~s><S!j=A4$${{mHM4&986<O6?EqQPe^0QMAj;+rcFRUpkW`nxOIk1N7VwTwcEn-2Rs%)&A4HdyZsn$K3gR5Dz$0PZLzk+G#4_!l(uPhEl<QIoeJgf|uHKsa>E@;3(Rxg<T>0Egvx#a`PL>ILms>d<n>J@^Ujjx{t-TrT{n9b?D{-iXZZYJF^5>XgXWqa1c$gI~|r4Z+)ws}jQ196+V)E`AhPreaz&=mopdL<msBubmXo#Dm!7Jf`!d$z|89J=#mJM24}ZPXbxUk}I}R{+vMS=E2O?;-UU8gY=l;y#zbx`uY`<U}^(Fo$yW~=pog=(!>j1XGb!HmTjH~r8AoSoVPKNMUrF0T?LXz(S2Ci$DZ#tR?R9T;@G<CQw_apfV1|1)8NF}ZG+h6^(O_%n-;dCtMSFiSy6=?A_WAvYfEpqNn1>?`Gz=z;!PRFcoWPi4R-R4b5du-eouU$X$+D$E(AKT?YE*af(uL-vT~#pw4EtEfK9x(-l6zl)a=TtN5U5-f8zLi*A@^k2oBHv_o4YmVPOp$tKYCjCAq+>vL(>;X_{L0i!F2nZUAK7hTTVWr)R}lJ*}9T5O^xoUO>x=>HqP?4bUwPW<(ayZDd|UPuv?>5W~qyV@=)_Xu_B$`F(Lt^+wh|o^r{O=f|StEG2gQ9=!)P^BGyONSO~@(FYXJDQKrWp|l6lzXfv%f_Q=3S7H&ig#T>B(PM>aMNB1NgkP`@K{c>%wBbmGCiz0^0p*nbfX$ZEBCMP*k~E-!Q`*pxhEt{@;-U(ys^J%-lK3tglGz5@xevWmrUSGE%QmyijLhg_Axwx2UVLx=vr8~05>Z`^vX^wLDelRaxDUnRiEfAP#O(|<^CE}9H*Eb|^I{q66ObUa#C;15`YXiue;0MYUUva<Nf!2zs2nTP%y-#nVs@yC1*<{N7{PCs7RCHS9mjP4{OH;I8w|Wm&FJoQ(`Z?42{J^sV1K<Jfd0ay+?pk4J#}9*36Avy<JEp4W#v$E_-FDPrkR@ad-iRkAnh;y)>60*Yv+U`u=rm2IOe_!vbA-ouxO^X#?`Y+>=!VUQWJ9pLeP(X12kO~u@ryf<!Ko)j31$I*`f@)v%Jdep!B7rZG(X#kfzRrW?*^iYzRaMDS<hzq2@HBo)o^?W~$EQBYL)3fwoUTS8Kd8b*K|{?Zf{FPc`wdT#-m1z>;EA@;adScf_SnO8{t`nWO##sVFqe2dVlMz-JXIY|sep&n<^RI-9I+pxe6$l*$<_4+`~FhSl#j?VwWr*zZ+{k7PjW8_3GP8pydj>6`c_o2cLtL`sY@bE)JtgOJUIT@H3QOjqW~61k}J{LDV0fv0OZs{qhxNmJB~Gmwv7c9`qjOT@$-B!%X{##?;hhSbjftUl}@@gI>=$e)de`Na08!knN3k&K+ka_Bnx(uyieF?`o|x=So3@97L-0=v~Uz{*H4SDxU-pfw9FZX1y74#h6=)RF!#NO@%OB*umuVi&q&5ErQ>foh#)*^Z-)+$59Fs<WeG>n$M(HYlh6CvB@nikRnNStlrOJzSOt=vbCrcVsOGP|>G8@ZlO*xAa~Xb0DsSJ8^Pp;3#rVvwaW=)C6~KK^=ora-vrCJ6ZhJSKY}D1uk{VYXn)&f+eL`4**PiBWbgmTf$zvI~vX4&=co0PbcRZCG<~V9uue40KN}ppbw&TwM!yd^c%>7(@_8lKGPS{IEDj+T^FdS1K4QA9*^l%lg``r$98$qMoG9O6l#CKFd{of91CS-e5|?CR16~PNgp^#_PBRYatu)~qc5Y%uCt6d+89cLO|9g5=Q1`z|JzUS0SV8?+~`4X=!Ik5Ccu4y!}juC->^=VjyQ=UvL*n>oT89IQ|vsIA-5#O?1@y$;rXe@(~;}TN*SdP4BzMxDI5k0afunJrISate!Ep`$5IAE1=64WQ|x8*blMuy(bcF-N71pIXsyH?fpNA^uD8C<8o;e!DWcNaDeK0G!80jIRWMs9IfrHs-Q9LCBvT0$8{nOx(11mqUZle04xw|vJD*zxiQ;p8QH!YH69DH8>}>;=ZNYg!rIc-RY?>MA&Q_#1EO9Qvx^n?DPaRGtw7)iUVFt9ms!iZN&X4DGyjWdxn8*f+8jvquSqfwKIINFwh7W?KUBW->)xRl+G>dO6Ru(J+{9eEj<?T`}3Ay<$hVY<zqWngp;@=Rsf|5auaZEpkd#$eR?7s^z3y^Y8sU%EiGY4c{>5ocPXy&rpV-KUtvtWpkjuB2pHK^|w(m#nz!v)jQZdK|y0qr?`8I<spw+EZ#l6EW1ed};m<T;}{p}igiK9@95u_@;0!wr-wTekyDRG*T#V@Xo1P60*<OW71Ugu(HRz1hP((E`$3|2=%H5Kc010a-9z&*C^!ATX?;GrGcM>4tzOo!(??!w6MN#0CGMYR?5r1s^^!3c=M}tml<EKuhDbxqR}9X0OqH*23OMS$|{G*$V!2iL*Z;e1o8G2mB%wsyvY>?BLbF0qz*N_w3w0EHm5k!jp3OqJGUAK!hby0s!V6!W)jic99j(eWWl?r6+Ae>hX%tL#~r|_IDD=_j}4n)Z|1XoUuGcZ0wKDt|2Cmhz`KAjPH^pCTN9k#~%T$q&LqXV$pxvWYtvFo&YAzChumK0Xgvp!s?K`5vAewAl<b)72yoWEqA$*01=kp<v$<veINl04TY@>wiYUM4pxcj_Wqr~LR)pXS`nKv&(;bAi*k~{jfr#tdOPVdsmAdUlI!x!xMe#oG>W=7&satPS~lJaB`elhOR`#fFyBmh{}eRIo8&#CVO$E8d1M16x6m>HZS)BDf)QrJ&3H(=il3R-L~9+&zUv!BiUf<_Y3lX;-+~oi!`Ex#5fj@nLJCF|Dq_9sFX<Y7Edg6kHmKJ6tZJtAsKMpy5vdRx(icntx&Y37WW8jdRp>HGgNXv>N`YXE4HND!191Whh$e4E{JZjDmB}P(OwpF$Jv^;DarribW)K$H<-5Jufm5kSSN}!O6Byk$lE><$<{vx);zvz=>e{%!%`O9GV0us0#O#W-R*lotN%Pl#o3QOYbTGGLsSSL?NK)2DtT?#d`X!+4@h~3gJDHbfXNl_%X2rJdu<R~IC-}@E`5B12e64z8;U^``n_q>2f4K8u)n6qR*@hr@<NnfJ7k|M4)an#jeDsWVcf8Ms=tj7`2`EVr62F!PXKQ&$%O#w|t99i^IQX9^7wuv)ut*ZT0Q@z*-e8gW;Ag|4cGUtMCIxGc<@rqV23wV&g#&#o(w`4aqEJYtTxlqQ>2D4htqC)KP$Htt@jt>fZ7)#R^C#24|Gt*w)P&}NS3DX4u{a-^pqq_QD~~N-YHeVka1+<4ZZfQ|`k?jsAScC1RD9n$_MFDv^LPhv>&!y)PgU*u1>oA>`km6x>W&fH@rVR{2Ol_;12p!eTdgZ%wDuPgqlBw<h_=)Oi~G7(6K=xsd1Ns8hM_f-h!sl67^EiI0XYyBEyAU#eMr!<&AHJ+X8)!0zi9I`2SjWjZ)XbSV-($eKzIj?YlPH6AVLDe%G#{6>}bQyxss;S2TB}Fp0OmeO)>-<>uL(2fnq)U(f>7kp|SAhXdaBcI-%-UmkEU=$i0~Gp(h!BSh_{#qi&noS_F2TR=I^c93TTm6;qhsy%xeef$u%;+q7j<9zP>eomqEss8MqAlXU{4hFx;Txg4bTOM+Dp9k;kfaNsIn@(Z^sf)pyMYl?X11&tK-3FsVV4j4Q8g1aK3xaEGKEHT(UY|s2$qe0wyiH$B4TlV{tA()2NIdBh_ctQ}&JZP1qe}i)JK)&U5aZWg{UFxKpT{#XW5}iU}qks<m&7D5bmubNXPgro^#ljB<P{Mjls%f36=x0g@PtU0WBwEdbuKMqIot*>scc#WeXZ#PQdnOg(Q~S-&b2|_s0P+mBIkJWJeo5*?lURXbP!%Jgg;b|Y_FuM+LuR>P02ss=f?wvA5`}tZZL8Rz9AqXlh<pp|?IeRVd3(H24y&C(v~Fw*U&4h&xzN@!Y$}&2G+6o{5WjSgu+|5cS}ihLE0Dtk*gMX{A8Cx#OovOe5p8=2PKOgbOSsT9(Wb4Yhp-0=2nTfG_d+d74_^nz6w5u}YZ{oYfsCDTd)s-RM=MBDE$SBuZ%!%CpsmxjHVy5{u&pGrU-d@x5y9vHVo~{AaHmZ9S9@?iDQU(K;5i>bQ!c1kmmPQ%vmO4A34@Oxd_1Qv%H=#WD89!J!epHt=-Ab^6;$vKNb+A5(ve<|HUjHea%hJY(~{EiO&Cj7J-4;YoFgN3TE9OZM;}=%4*RIXB)iyKjD$h05ZhzD$z}iHKMF1Kfs-KBOa0gc=DTVVdQZPrJK8}6W5}300;+~$zFZk9jW!V@DUpa-oBDt~2-gHmF-@Z(Rts@;W|{JJRQz&n7gL*?k!r&KZxc~*epTT&ClN?14NOEgt`V>(qAmE!+9gaWaY3_z&!<H9{H-X<{u&7zs(|o(>wb&^uG~hvO&ojDnXgY6mIY^c3<}_~qw)<eZ%m?dwkSGhROI9V;+r8>!b9Ii_)QCVJ@afH;w?8!6#Pkl{JS2%Mz7kcaDc!q@VSu_-u-W?lX0jj^Un)?6xYJNsY7kD$XffjDVHNFM-wSUM16^^whPWDCGH)|FN=_jjXkDpd@3_{9I+kc{ew6I6y(oYPiCh`4W_2K2c*5s1!PfgtXx>9cEu;JJp`nG)nFF1)lus)i;C*l9WuiTm)`tYMks~LIqYM$MZ?<G#iUiF+uYt@lv$&NoB(d@v7y@*(PT@;maRZPj@$S0@=6zxzRU9JyFw}!*XBfkk3Bu_e3jj60uMzX?y-reyPpl<MkYcbmqdXN{K#wXRJ`F!HN`1mIEUafLl2=$8Vc{(sX>F8`CFm7wp6B%(4<?O)gzR$|G6<A^scXg@4~AOQx@)jJA1}L#J^<o%GZIY(53YX?R?`kKDPy@WkG2aQl_r%C{tj@OBwX57yJI^)Ye9Qka(VJNUBlbMEEo?+H`kP?=qtw{wgCRlM>3dtBT_04w{nOY*u#w31{HZ$rKEj7{<gY6t^>Y!H;C}s;GcCa79iAFz-Sz3Owi^{DgV%qzDj}_?ny%W}u5TOIAH%>ZXeCFB07?y>u2~f?_49@{5Km5(8ZRiFB$OvRcZ7+2N(LfhrP~R4v9Yc5EBI)hUlbB0k$a$li|R21GFpc2FnwC#R>t8AxWAbIyjyKZ(I4_CT$=UKdRHCT70N)@uCoGK?c@+<;i=`rXa4kt~o8r8Le=$_eExU$bnCPCWYtTsPptc0itm+hjwEmkj<?SP&ulFmn(yYLywH!u#WISGE%ew!d6ydGr7?f@XoBcQ_c=v*xs&z3by~T-Z;~&gz%gW&qgOMLH;hl(UI;7Q0!>h4Gc7?q2nLy`?>77WFmnD`X(sC7;(9D7m0MnBq>Z+ceIDh^gIouGtgi7!l0PJFR5o#&Ef8fxQxWx!}m@z-70*Ppil7{MCa*ym&f0yBB=j`{~tlqVbtgUK60;dAjgMAu?Skfocrnh+J<mMD>e6eF-FIf<<T<J?3P>#BcOHK#<r1AfIEkCC2<$RQHMqsYh1`7c-cNY8p(a(EqYyOQ0Y)*ZBZVa_hGfaRBA5<s`?3eB=LqbOr*v7Sdh=>_sv4(2spa_-ZBxb}8<jzeixXi_bOu^iCS*erM{t4TN|ZxGC(b%8vuVDw|M}txa!7$iX7b2}I)pgq<iHvF#~MlQ#M2b>RKTJH4B}8Zu`uq|m|!Apxi3kR~^~phWO|Lgp2<)7!qw|L9Y=`(Z*ZMJ>VTDDOAQo<9o<h5l^<+S$<0%KA_0Tq1?=ns@wex`u88w2wxyvK9@`V5bAeh;9d$T6<eTlrs@4I|nKEIef6Gpcb}@C#za8qL;JW@31{0EDIR%8x<|Tj0GO>M6B)-w5?+^=O6Mk0g3;eLxKKv`I|cCuF@~34BrI;PWNjUmjAC3hWXiYDN$(I>tYSxe<v({X?tsAaD4FSRiwr!i-y~4)r?){xva-}ynlJx$Smt>>vqj&Be328QdfP`a@%A0ee@puf!`+QQui$_I1CR4eHgDsaTwHS`B@YOGdvu|&L9+H0eh!V&@C(phBp#RYb?Nh*PGv^;4F)0u05Xc3n@J8OpioX0zoGm`Y;BNH17`+!!0+<W=B$w${q;8=~vDu&A4)ftP{JVx!U%D=7e@3bsdKK52pJ^9s%ir1`&oYSXZSF9jg=UG3e6oEmZzI7-7h>07)jp>N~s6!;&S@BlR8t<p%*5m9w4Ky;*S-DU@m|C!^;V*f47HUOX<0XXp0-1QCa7gAfbW!~lX=Tu0a!{cR#g`R6ti>d>u#+5Lzr7Y~#$m$04fB@H!sKU%bz?9%>#*ccW@!#vg4xtq{wzTc0iH4f%GX9+5pp}2u*m9xwTDYX$w*?jo04xf!(80A-J#+%(Hg<oUNdLGNulLT*a!c-+*K<0-?KIeu&hz6e+TkvOJoiV!g>dNSCU>E@goX`4-k*ccYhivmJK)~;jNz#iPW+e1pCFGZgO0pikgI|7jELD{k{|+5C-<pceS_8be$N?VAwe40Ly=WLxgFzQpBkJ0;?W9fE+7G1)PV0`4pq&C7O4tB(n;MQRRfm6#VXo@M5EK8=S?HQ7#;6qjWFX^A@gv)-aS2G(+6j^+YDa0~bS#Q;21PE5)vqa+t-@EXj~0d4_kl1B5XH*Rnct(8#l)(jg9?abp;=VYmV4f|(Q2ojujyt1h^BR9&zpPT-_mQiKyD|BV9jX;6l;<AD~#f+3&2JNn|PG3Rc<+;5fkSG#RU8y{#MAjSM3fE>GEmHm5W`Enat>f24yaH)XUc}s>~t-)lSF5+pomLj7~{SNUea3QVH@$l&uofRx@D;(fv<sr548%QiiAnsy7dT-<9)#SXb#<jcZt`R&{`@`;6uPO-vlj$+PISTVWO{{x67<MXWZ9{)q_R{ydjq>M3otbZZEVAdGt5-0e~Ji-F;$5S<xYzqF_>#MFI8S24+*Vac%d*>r5>J!;|s55SmZjQaWs6xAb^BN-dZd{r~z%pfPY+rzRZHT<D|2i6E$x)BqxEQdKDoVkEwmJjWBOS53QbZec8<wJ}15_!c_tY*rlRhMF(1>+8_a3d{n&Qc%}4DaTmp#=&ys8lge=t0o5O!+UPNd=UKs@QZm<mr6Ca<%!V!|(&D7bgnSLlXh!vz1adHD8+USdKp+W!V*GaSVpk?-<I55u`q(wJHYjWhYc4Y9{{WY&1YxkUpD84VAf#fdzfwHDD)NsfxL?-D^7E?BoIADj$QNoCDZh=x<nM?m2(H5jjb9*C=ZBgUjA?yKIF5vFA+nzjf=$R@K$jwN2Vm<uh2kvAujPCmkHMFWk%m{(MY`Av`&5!=Ick2CQHE^!UR2P>8!1T<>ohn90GuO2d?5oxiIj$LXfIL_db}8+s8?Rn}99g5PRZ$?c_HwN!~3U+4*4L|WEtY=rI{yxS$r#iH=ZisAA+nUWiB^fc`mxx+LqcPL57q$+}kH~=;E8PJ@zHqT%@Au%;Tc4hTWTUbCkQ^3V@9Bfj$7T+2X;#@H8$P3ijSaPFn1nmDnz5;=QlErH(prG0?@}rH)O5L(=1X^XS_mLkDyHk8?<JZ)5SnT-eu+8Gvz*9~>Fk}t9OaLRcq3~&Wd>YD(VtnrwU2+IR$t=kIw*-cOO8f^Y*uSCQ%gNRs_11z@8i{#rU*jBiDXGS!iZoccD*lc}`yq<OVtT;Xn|-%+TJ-4C+QWOF=4$+7oT+se=68Q$vM%d&S9O!*?=j3rukZGs){4x^MpIx<%VX!SnW5$QtpVy_c~sZ4)5!<|$`y{!*&J&l!Cc>ZS=m$m2-JTsz5x(y^J^fOZWt76&2(DIRoL%UZgw~d6u^k|e4qz~2)<JCMpXEyQ-GBbygVr}G95h@|0@UL8EAzkL`~d32sJ#?1?e7RONaa-?g+jp>J!X;nN%{qLY;jmJKwZ(lXeKildJ@;2NVzYcP}!8KYRrR<bw1hSTi)wL^K<ZGk0{f3NfsL^BnQ!&~?sQKMLho4ni6<)yh8gH2O8I_?*VNB9H5-R$FP3Ovv;%+(((m-@i70)*3hm`}=0;+{kGvtsZG~a*UO33hV}03adby&~a9b*hiEV8e)MQ^@w4wo}uyCy=kiU@CT9M!gNH&BIH&7-L91BWNQymt4di&3#42nU;8wsU70(yQPx)II^z1j&6o06bO&jvZ<*V9>Kma4)glLQ!%|fMA=)~2%^5<+gYYk|Wo}=+V9U&H(vyO%L+^O){wc}!rt^MgJV5`pI*G+~`LjFustFI@qF$^e@u~P|13vJF%nCvxJSG$43J?~GpftS@Kw$f0z}7F6I74fN_B~Z9e@fKdfM}f$)jWR=Qf`8ri|qJ2sTNeX!|89|XtdruK-?SPW?pkas)6#YuxHGJG+%@7M@=^2q7YP$0?+e-yd>%WCaoRIQF|60*#5qTU*P@Ze@kxTs_}iAhqEyUSj2y0-ow5U(qdZ;h2emk6<Hgb+^%~EVgfz8tqYajw8z(CihoD<H{I^by%3HtmX8b@b|M2)T&2Lp6q`+GbYkl$jE$7HaC=kwW*D8~ga|IVUGLSOMjNkqQqO+}k-x`OqT8QD)(tG|OQ@uRAKQUg67~K;(*fCb)#Wo1V$R8F^MHxV^nG|iT+5CkxCmFi)>Ud60OoRkIWldx$YS<rM9&<bR@O?4u1-^8r@QSJg$q0t*yMzo0Wv=^O<*P07DAntk7B)xuVnV>nq_7IrICnK(-l?cMfn=Clr;Q8oM_MuSw?*n!>?1MV(2vJ3_ZZa$<2#55_U%tR@`>?43Ap5%}Vqb^zuMV=-S#}3PpA0F=f;XX==H{$~$2V3@;4_#Dud2en2rDe1U0Bbsq0)a&B{DGJ7(#CZVYr<^+DD9F=D1f4N(Gj86bT3M2)!!MWYxRj^l-G}zHF4L|-_37r}xR(EV@^CO1vkz&=+ug5pnt-Dr3mW)$G2xq)mz?}Z_8<_GQU7Ap41{tGX*lx5mnlb7OPm<Y!0I*!2X3+rC#Z0-`5U!0DJDTQC94eX1S0z)}G*EDSwY~h(A|P{*>;ZLXg@A6wf6UVH<2^V>U16-xHxYlKFLZa27aFrT{6Ik{r80=)HUNP%mPQQusAZ#KvJDmu4*JQ6&>(b>S~7+O_Z{WaeR4DRfYv^>H}xR`D*-F~q1bAjM-YcIT5zR47=pdR&6e^Z5LLV=0~1N0CaJ`;NN8=Pk7q<AlQh*>9SM$#9X*4DpU9+Mk$9o$Fxrz;D{F?-&Z)I=_L$<TB_y@=|4258YFw(BSjVa)$4k6$ukCR>3M2zNK;uY@$p3d-*Va?OGMv*iEl@E-IBYhQ%|DJ?{D}iGj6qJZn~Q*g>NFg{N{8-=0HOqiGMgW~kDVdg7&RYg{6~_E_Uhn%g4;n&KfOKSk6Y`pq?mq#Wy_?9vQMyLusIgR+$q~EaiTk@Z%m7}yhs^E9OyL=oD+~|xJLM)3s4J_VrNWC+U=-fv{a;4@?q4*$>`dFB5MK$T9vbVmT@lpOQ(lk5MC)jJqe^#-pS7ujI+2)TQW2@aXP<Nlv5t=H0VisrWd93+hN9g&|H^sYA`nq@=?oa#l=Z2<Nd?2(1=KkSveYRsDU&32G@PEdHQw=@h55W@@+X>YI{l!SAI8`@SeiOIZ9!#;AU_DAC-`ROR*o43Ln!OK2SLsov=1tZT}<dRK54{jwd<pYob8>IItET=2Q^Mwwso_7uY$a@L|LFqebiL1y%9SFyx`1mCRB?g&E42qyw$Aq2(-h*T*P{#pDYgEDLwwS$4%60@hU!P)^8Mc~u#wx&Z++(My|ZnMiHqw5c&L_wTqy1n`HRPip^Zj2@)Xg_nV=u@VTh#tNQgo`S~YWosYm+bATiOi(kVD8ck|N}B9jdvqS>HVF<tPA1_+Ih@;Vi4<wI@k{C*;O@6Hg4*fX%ingEr=19KbZwR1>TX?x+qT<yHJQ-ZWAg}l!1qfkYM%xTKChT1r$L$^zXdL14`>ncCv~(=#e&Jk$NN%Tymb~F3%$(sLJ(9wNGQ!UrWYCFluwydL4cAYIb%|_PVO>KRmZESFe?O6l-3VER@*IQnSxdt-r;E6UF&os^WbwNZ4P&=5Nhx(qw+6pGbB^p-Qc;Q?x?|d4Q#51<TDAK#}&2isj}>N6heji2oWxb)bR=B$Ot*;i?Zc1&#moDv&m}9k7JV=Bqr8&23v_3+=avFQx=2IE~KAC*lt4`@f`A8i6EyCoq(KYgQ8`ZlSOy(yL!SHxV|c3z<6<kU^A_@_~PM&NDmR{znv8xlFtU@-_178u!L~GTvSHVJ-?1O1asPlZ<9Q9{}x*k$;{=62c6*-)!1mOGOb_5+dw<^2_zFh*fvQN<IAK7J|Q24rr7?tRaWw*N$fM5HK@CK(^tv19{Mkk6ys^+=hiife4_=kF%@#1>TQJmSng!Nj@F6jf%<{`zF;L7sw(DA4AJr32mOPoZuKanmPa8B)YpxjI-Y4p#?ZVxrT`rjM=;=bpH|S{EDM1$frLSYxFgQXn&?kdEF5N3gw_7*U{=of`H>$W2{-cSYieGc_d_Q0C|teUijaookwYb9Q*$dWv&D_xg~S`e{CSeiLKH(p1QQ@@dpT=OHAFN`ts}q);fphiN3rHs7FN8*9&Fv)Dv$t3jL_7@dMjMO)3yW-(UT`sYOc})qoRQ5!e--&Ksf&EI_p3_WdnaMR!MLCs-QhqrxH`3I`tyj^3h%;KwZolS5(By7K)$TN|Bu^(EYm)xEag=`6n?MZj8suqRD%<)HmGlgd@euhFSI~KXFU9uT6E&m=Xa>48LSxs%c)34}2I=@TwXO`WTZn!-eAvy0KY({`Y+l87bRo1*F=a2~vGY^g)a(PAvM>g{XdjM80T)<S}+1DT0o#xzT!s0XB{@vXekZk;D8uSSOUF+3+w69|!j_Zf#IpIYjEHcca<<1E94PtH+2)mKdZ<rmT+71L*HRbONd>lxH=>Js~*)aE_~WbU8swkAeTE8Jycladp1~Oai4%{3IWxiD`t^$>{ZeiNW3o>}zl(a;1^5b~x$Ke=H{;ECPI&nmXxby_iX-Q5eJEi<RJ>^Bj{W!lL1uSw1@i8cSpeU*I4u7;N8M!tPXRNXzJ|fxz&JPl*MLE7%QH+&SqXTpt{7vX!C9K$Zv<Y?WCYmKrZkuAt90Qc#I!{}A)BXArcURd~Hmc`d_qq(WsW-{5ogiTMOBcs;6DiN34|pjtKc7SVzcOj<}Xdz&efMy_5#I<876YbLz3u(XD>EjNW0S7o=pBX@jzT7fgwhu{p331^*#2Dl;p*=VT8pZeyYQ2L3;$fNCqvq>N&BoRg{Hj-jIBTq$wqUc+oyW~zHjYp8|YTsYLvZQ>`w49i5QoWR(-o631k*wF3WK(u}8`m_jlo<T$$C8Cbdn~`p6(689vF}=gnCjfseu5$7B94r4`fNw_7gz7V^#MWdIy4c2c20Ymz~Mtrt-}Mh7KBsFW(c=E$q848HExi(FGwyg_UrSp7Z%Pi$qt6@hr7~H`M|Ax>VR88b0q1XmLnGc+^`lw?4i)02YQn@=MZ~7keVR$@L|QtlPB?waHY?~_t@btt1fQ96So<h`>XweJ#dn@PxIs>k;sSvtBK+N6T;wK%$hL$?^#HB4BJ%XJ-h0JJp$UUjoJL~;V!>t$BD4o$KjL?29<;YAxRtR!bCdiCJIJ&A+TO<?;%nu#wd+n2`kBsl)rKH2qY%*-$Ap+KMO8>mY{F;T>65AUS|)$m1yvEseBODW8{57X3ZYbXr&Aln(UaO@3y5fivEpb5`(0{vDarS?YX2qK{`NQR51bZvG*&m1+>pT6$iBC6_EeVFk0@0ZLo#LA_bt{guMN|UC@OaJ`)`z-<KLRd-OYeoW*hxdx181C5U9E$gvK+9NcH9ZmC!aYh^%^yn1}qnB^QTm)s?ZOvybF@@7k@hB9|X_Iy5}Ujs-wG0X64gqYE-DB<r`_I-u}Yg%9{z2%$UIx;fS<#~gK1PF@W3e^VuL)+w3D{;aQ1Zk~O%$&YuIY$jX@Su3X!N=U=$!E<U?(0*>JN63v**$iu$v(A>?y7@8Ti5sTQ)*Z7IX`rIXs*mFSrw3L7*^tPZ&DWgh|k&PdbH~Rt_UVDC9f0JNuA8!Y=47Nzof?3#&#>S^Nxg<r^KKa6qD3(W$TprAE;=MS6ckAoU#@ebGMxXNRj$aMai%1LPIXky;!6PR`5-0Fk|%WAFI&wEKz_4Av>yNlDO4#)3&>k)~TErvB^P8iAB6NVUMFZ!^!GDuV9lNM0T=|XUGZC)#03)7oRP9yf{@_rqxq3NjF0^nB~Ydab1GVfkC)Me$L#qADy|{`xb`m&xy@f=|wdj@VQ;o)-(*NS}VgVz%HX%0ccvh?IK(e^QJ>z#1ez_t0y(i`1<v#^-$~3_nm*P;m_*Cq16RtM&dsl?U$qyUaFI<ZPJ<Jw!s$!dA00U=3s364{_+b<{tNE*%tu%J^g5W!dSi4NUuj>2`)0HfV=vtJ9Hs{7ik&WJpfn+Mz>!N#@8@|t}DWmqN$HDTGL=BOq_!ROC3>gQj~#PFyL79T=ge>(F2!c+~D?4x?)D)wSpnS;T5ztl=m`&3<;MSfP~bo>3+XF*a%iBDQ(gs;8wk91;>1t`yd-{QaK0UP!}WLO0gUYpxRP~CD5of5#z-H{O(U%=O=hhblTKYM=s#cWcz;u8Pw9$03E@fyr3gmCwhb@7WdUG4bMe<@akhIZ62lX<{1y~JjOu^?bb#~@oi{7Lg#UA{7q~^k9+OZv}`aoYpa<f7G7+B)4~6HjqB61q_9>I-3_Uoe?aZrFnhtLy3b;?Zz+nFHpT$4?<fss@#`NK*>(c>yqky1A^)_(k2J2-S3thM_QGzD0*QBwOgqz=*-+V1!|5C5DImaeO2uGlS7#WKguvmMb_S|RxbT=Bfy{$HI`n<`coNnCgXO|m?*m=z89HEIz0YUYh9Nf|Xl2~_{&vQY2{@t!3q`MDB@8(omzA<Dc0Uhr+5mdFgCaje5cg6#XOQ45&MwFyfKUR92>;bmFs}D3!4uq!Qlk%~d(X*-zh|Gru6@-wMXIu`MY}bDNc6Y;rlx?v=Yix@U5gy++^wwfx?L9SVA%D^(u#e%#vp#QtWr)InY6yi>@#ki_x@_=kW1O$>Sv$LU}F3^0K*@OMI@YI+<R8N9O-u7&%hd#FfK**H!m<mGsCR6ZeGHtbvd1J2dGg+h)rY(hgAj+%xG{0_BpFa{0gYbA=I0ITJ~BTsgIXNKHgs0ex>6Dz{b_n>@IU)D%Pe_onUR{<O|ZVp?6kHzDQGBM5*8MQGfEGiCP#FO_-5X+tBclL~`|o$t}?5$u|n7U1-Ku#8hO%T0!Kzu#sz+4SOEsF<>jeF#yOtBm;tdT0%hac~<oW0bhoeM-VM7u^day#BgMUG^Z?zcwy}_1va5w0?Qe?Nul3+IBRd~ck^7=^5NX4VB2-AjO(q-bF;smU@V0^Ncyx3RX%2vy*aJ;*aE>De@>8#kK{FGOC8yoV<koudewc1qRfUJCtBjai8h)?m;qtTtl<1#v?mD8xAVNUx?17_CvgJOl(`ovJ7~wlc}NrJOgVDA7CkFp)MzSn31~^QW2%SKhb6p?VTdw8qJRSuhc|r|czwO8dMN!gwmEBbLmFFAmurfobYX{VWM1+n{axjdGe^SJ;hn!d7Wko%F`Hll^b{|tT1)o0>V&&#g^4+f3$)=U3U+$xE8ANKm7JElZ}cizFu6nnjjDh#+1ZP+oLlA@v@kN-O^Cw&(I@kdwv318(W2>ZDa?;bEu~)o9Axab=V1I>*D!RXf%UhY)&*{E=fHJ3p5kb!#YYF8N%*$*tW(Po%L!iOdbQDzAUXq(I)Q1LVDwiUH-)VZ!d0l0tx`;YfN*_#_y)qMPAJKN8%jeP$3R~HFEyuVwZrbvP~!tmv?@7xG1A#B#p7x3F0tzo3|2Ks<9n?;?vN!GqGzAagZPh$JKd3P(<e3(nCn)ORGs?8VKtg4_SD(PDdWgJZSXyX=oPzrq=%0o-;{vjs3nbS+y>Sifto#~>__M47TN~T&3$i}iipi9Y}`ojXnU{EGsSrn+}w1zBf`MXUD0>wsTyp^eHz0sj?GrCc&t09n4U)aZ1hp+4z*ZD;8;CVcq3PFZPsIhH6E3;aRVV}1i<z5^d)&7F(L0@6{E2|eW<KuSaM>=&K16ao4crkrQbZ`!wMRkHxdOHqTs^P-K}SD8MM`($_Ee>iB#0Ho$h0ZzVfgx{wtqy?EwDi2RBPkbfWB$zcq+=2-Z!91u7hC;;2->1_HQBi$jBMXEwcGf#Od5(F(X!-sT&-N`Ju)Z7XH-A4*nn=?fZWZUrru*2L~uAQp8&OJ;09iIf8cx3m<60U1fqDzT-d28U&8gDyZ=9~7yiMUlpo(JAaDkmPl;Becwh9|ZEsOAkYkKeTI^btb+8@u~%m70vf4?YT7xSIlh$uY%FanRL8{rl3)-eBDv=>pIcl2(bYgm|`5ns~KYZ)UMqL<>}fpGZ~)uVAhg6B2xqk%);#=8@3T~s+hw2N!C1fucdy&Rqr(Q3c-L)>yUWEKk29KH2{4XKvU?|Hj9yj<h~3)6ZR2^xicK4k0KB+<_Ye71-VD0h2D?nX+9ppd0ss|#mH2q*raZ})T8@2F|QddpRcQPts20C>L2K4EM%I+#Buuj{G*@S^(+rpzMUFdJwuoxt1cW4h%2Ofr_>eB2EAb-ebPB7yq-wps2IY*0GZMri+?}<+wvCkRS{}iwukM<%(jTM+l=7Vq2W^#!p4k&_)nafb3$(3sw4D})LT)_fCf=Y@F7VtApRSI=3ZmF@w=LXenal6dRKE$#*i#F##VS;V;c&0gR@?IJuNJK*!e8R6`=GJM_HT5<a~3Fb|H`l0tCz{y>g;ofL8?0x`O#UGU|R@LZv}lsvUc-IG;U5_(XC#0}3?{!joW0j@VtGhz;2t(UFs9xX{)zP*ce>Xa8p`xLL4$r(Yb^ULX&=1?<g&GFGPX@S+dNLf>$AP+2X<nTIDlJ5d%q2(E=Aj9tAMTsA5^8%vkQOw_)Hn2ZOoCUw*)YcM(Jz)aVPl7!0ES6ICDhlEKULNvQ&%;_pL00q@nbNMuAZS4OE8D`$zx&9*}{c)i%%D5t24UE%y4r=Y}XO2>OxDuacz{l&oY`Yhw5-kCDqS4%5>0@oX6?5%iotIpI-!iLA=|tM!;7wZh$v9V;3h~8r%34FQoyHF-%|!dXtbd7gw1Nw&iV;!|=w$dPXwg4A<QG*?)}_Si9l9w)E4bk(j!R9?x-sLagN|N?UlFO@?sT9&2)?sW4^Vu#eN|J24WCg+%zcIUqV)$a9o7!K7!ff96cpeV;<5E$Ma1JU)CRLh)b<v^C2ges(pLy?)lFlm!F_$fga^TOliwKYFs0{bKo0%Z9^{40wjo1}4kHRas-zLj(2#WdLU2}W)PsU=-Q|Vr;IMK+1%C<XrW-vXJnd&0DN=$hbGE~6RrmJ#P(PFz`Mp63F1*ONU!r+eP8E(Dq%>sQIkx9i4(`asCZp{>=(!MGO7TGDkS-IbAa~rUAp4MvZr#(d18{|qP-DTJj<L9mjs4MhMpdgrZJv(1Ayx-|z5t3{UO8VE8xIObWx>}%Xbo1f$>oL3^gy3MWX)^CU#B9aoPs8<8&6TPoWg^d7X+L`nX4CG?I;ke7or~~wH^y!gA$i40Bm6dqZ7>*BU$%02#sO@j)f}1+YN&%tDe$KbL?zP^dP=#%M{$#K<~bzhNk_`6*z$Dm<lq5XR{m>yOU9|ts&>ktT=KjAgrkR39Ci$`!4Hal@a{}WCl!t8u-RCp@?$YYX#U=4GUQ8?O2vaICw`fx)p<{GZ{FcMdESS`@8u2kO-}s7lzDAQ5lzC1D+U$Sn-z&##ozXV=esoKG6!cg5R<*Mq^{;LC}7b7r|I9<b@y84qmY~Zw%FUoi<H&bG{3j<QvD{>v60ziN`rs?A)H^u)Xi1k3U9_wOCC#)|F3B=o)+x&HWQN*1yTkGB}-$tcsgRPUc&V&$j+eTdV#LTk$_K!M!bErfURehalPkFV7GdtOrg{I-GA@n97|u|7fRhbD0YOvUnI6J7_WCuw6^E=9sk$%!YK8R8ga?kg>b^wPL#6=PncB=jN;jiyU4K=-y5j$s1Fh=c1is+2B@_g)yoHzNPTZ#vT=&Yc>&CN4(+pc#TkZ#``$WH_yb#28p!3I#y?)KLB@7+=MV($;}W5GO4Sd^3ZO7VGE$wubToqcHCnS%)ZE2piV?uBrkF;B+<1|RdBGQ=3#X1luO>Jj-gj&r}nniC!^B~qqL{`?f|fg|1pc3nDqKZVZ#WDTI;Shy*GbShl|T}v}@|)4OiCa?5@=RPypdl4ARyW5vWlN3Z4L?>pJ~;2oIio!ErZ(uenWNm~s^wGyS09DMk-*|D_AP-A4$;j4RBA$tgsi_2=!B=&##z#Fnuqh)>Cdd$qvrs#~a}I|hNX*!TKRdmFW=^i1Vj%*`w(=)>4_up)m2amqruS}34pkm9;U-9qo*b9jmKcO$7g+=nDZ&KmCaYzOZLoy^zrkLUj;r6m!+xx@e=kPl=k+EUtiFq1mkMRKYbubcNI>ePbkN|tu+T>}=<C?I;-U*|*!=$F(n#DBj^?eyUYW|c{|IQ5(5&$dG5#aSmf(^>Q-5QyY;3=YK`qT$&U+A$I&?+7x({;FYMF{M4EKi0G21m6v@cwVB)$~G1)g(!40`hnb&Z?u2IdSTnDCB&@lxExs{yDB*;PO514C4(9DT?L^(MmG`kxMU5rT^nP52Q3ry>jo06kistxp%SEi=#1#wpCoPb1)#CH-Go6I=_&+1J$m0Of2h&N*l4Qsyc!)S5|qvK13FV6++y;ist}cfaZttfuk<megijro<_8SO67&@P`}hq&XvIRkt0|+5&aomB>ap|NNdCD*j-~DgaJps@x(DH%B2EWS1}zwr7~`bEq{>KR-s9soo2suS1`tVx1I;R(iw$2<IX}loTB)z8h^BpnDsW*GzC2SN(l)17wez)`t+*()WG!2*PR`UCmGj`gcYDry;jRm9Yd#>sv5N^5d??Ol#UW+~h?&)z?FC1gu1sS}-R}ujQGd)_rj-oHF%c<!q$H)+h4i&7QfD%w*&W)le!%_0Z>{OhYE={(e`>PWy5KDyk0LpV)dQ%@E;*E#-{%AuZ>%af$KKLDzY9s+?xd!b=4QnC0T+acbEIiM2Sb-Y`Q0BE+;*J?DkJF?sMBc!{t$UaNDUOamVu97u3@k}1`BUQ#E9aa)mnH`DJ)qz^YeuGkx9iVzMY}S%4g0B7b#OX5XF?G5ES8)M!B5qLdoy6;rXx|8EY3yEWF5CekD~s3mvy#+UE3mtu-W3n%vt2L`0*4*GqmYY>kWRG+e%Fpe!diqYCl*kMi6VDWHW}j$e_vn!-iPv@<&lH<gV80}K(BrfwA`$Oh&SfoB@DK6q@SS_F}ZW>9i;#B?Y@MOr6Vj*E%e>LVIL2Yx)h=)f>KF;&&O6ZNm>jWdPnL5u&-^q%&f89Wi-33tpe<~KyUBwe0wW`HZdv{BUD<uZIjXNx$KfIFS3P-P)>Umem#zxu8-9ZkY27RPJgTA{))d*?p&_ylc5m@U@E_~ggO?#zSYNJ;eglh&J}7YtYyN=fKuY<hM%esx${Y=#H&#-4x<F{6|ych_MsJ&6KKIfL~Z%F_PoiNd7;#fT&VEzQ+*IKZ`ML?fIc*0eR+MWp0!LX69k`(8x3PH6m_Mu|q{u!D{IduB7Jlemfxssl%`qI2Exs2sr1uzH*#8tCpQ)G}48kVG*8q_GG)BdNrFgdv#J$_GE2FDcy83-sP=F2+P9`_N9pg20fr55(=WGN#+2B(Bv&Yl&cy2a5c5^>!9)j|bX)T1+2(d5)rXG{llw8N(|X*1=Y`9yEh9b^ttblybA_ylj`_dJDOk3DhLBCN+#rxSDq6kYHU6w#b_!CT5{6Q-qq=kSi2}hFq6vfl=VJ4Ef6M2z8_C<W{oLSS@z;^9D;H7ObEQGojadAs^Lh2Sw4D(}>q7DqK<&(xoVioT8ePF#dG7t_<zlZvL$X(mDQ0DT+>njpF`;vvVS8S0xH%@5xt-^dpjzY91Qi)@-Bd_lS(Hmfl};?nG&0R!da;PBc9WMT4Y=!s#Jn+m92YtHtEygPZH)QVQ{_(GLrxKl?EOPh$*c4Z^slNWpSRT>|7VhUu9H#(p;&=4*5DgA#7*3U?p^>)2N`=|N<$0_JGzu~W7>o*3TL)+!OwmBJLkqK?ODkfC@d5zAr4NWf;OqqoCbzf>_1{nL)jM_@sH>3bK5IO{A0;drI8b7OD_IJmgC+>IG5+ZrZ+^<#I1fn~{EG*or@bioFOWSPRvnZ`XNpE*rKD|3!C1xFYvgJU6I)z)exOd~0OrE=lNO2&xQg@<vfp&CRoSilYcwbd@F<Y5k*;a?e59=;dwmx};FWlRva3UNy^sIfa4N-)msAKOx(=O-OW#HU`qOb$8s&JoEowteVL`cA0rPvOuxc96a8k)oEX77xB@X=e3;Rydv?PON59R;N#jwP1Is2(qCN2DVtbv$c)E>H&DtKRl=2NxNwQ+TL<fNX>qV$;gM92)#**kq!Z|={=Mg*i<|d4n$_ED{QY(9lYo2aEt!^tSa-bz}Dm>*oa%CH5**dyCSsu4Pa7?FgT`i$)Nj=Dg)PyH6X1<L0YSK1#Bzm(}7NwnhA6JHB08zAZTCzmIoBWZE021mpH}`nUpLyLbCiIf|ltnIWIXgVLhevJPqgIgA$AMV+$NCCv!e)Yd8oT3av87GhWcn0bMU^DsY)n9Nl>@7@aJQ&Ar;cGCpT!{E~_Lh6;}I5^i_jSNL`a3V3gs9I9l;wm%847-QPxqz1h?$^XPenAM>FuNVJ7NaC5eaSmfbUVgfGG9?b;nU#35O(LF2vy4|MdOy(TpL;-bD%-x=L?n#mjixrJ5wSBL83~Fm@q0?9r}gGH6_GMcdNmJwd@nG-C;s|8)4KS-VO=8Hw2^H*qVNsHO-8EtT<Bv77}JG&fm63ctA6462d;{oijTL<517s~C*Qq4hls4lNMEkmGqD^EcE$mit!eeAVb^T8Et4`_B)|g4IFTvBWy`c?IsFh!3UGt->Tv=W$UPBY3P6)m3))AMD?98JTV*LgImON_6+Tot-I=_aXftMHMHpdg(3uVm+fIphdtgJOsiawA0vd2W*e}${AloS1kh_l?0tV_24XB?d&H$$Nim&iEY{dV-kj@7#R^dBL$F#zPl&|m63RbPX<1!L@zqeTiNN1yIZgCIu4V@)NogdH70dXm!T+@amzlwJs-G)jukrzKzLIQ}A44>sO?_4ZVKSE;0$BH}0%5I}ns~ovfal-QSOlPIbYD5<9+e}63uwIFZ=5F&6v*puEO*x#vi=QfrxFQmyr!I&MHkjB9sp2YY{BXng7=_|y-X=oS(d(r)W}7ijRnx8v3e20d5$z|M_sEU5?ny_J8w-wX&7yTNTrh)Jt^C5`tR~TctN|q9^uMG}+n?=V84jS1gBe|?fK1K|>{FBj4trL`=X+tCCd;8lDnW_R@1;vWtT?6P?RqoM(X1O^KCJ<OF#WYyBqRyw-ki-d5%_}w@uhN9qF|de7Ikj~q%4t<*QlV0n^eaV;lx+tAWTvbTL<*%7g%l(wEA1DHKb3TxA3s!wn>AX<IY{a3q#t&r<@?O;+RbFsZPMKCQ|_b$6_tEJPVGnB4m438aE*3k1AthA8dH^DY|rcW<K*tTVt_Fc_xM{JLFro_*9Rqrc{$4pSG}8ll(#3hW0~D)myuOWlh`bbgb$D^Fp{e;}`K1>y{)+w66l-PF!~@V5IuaALsKPhZ?BqdTn8@fID-)dy38%Akk8I+;>mTR-T`#YpaH1R-Lr3apsMV8Y$QkeCGv-AO+ad&q2$}8q98EaNdQM51@n#Z)1Py5WOA^qaxN%pd+T(UK-ByXEva)FS#=uUehhedg8dgDV?uGrxc8FAcdAWX6xdM#8piqq_9-fqR5MA9;P~RTX8y1h0Q-PK_Tvp1N0tG93q3abj3roB!!nY%0JYO*NeWN%QZ51g9N-fV-jTT+-;r^g*-JT`gD!gi?(QzK~WOG66mk6a7Clp3(Iv(bd5tk7Wc=RzY(+BsEsr(AM`?_04U<2o~lPHEstWkG|#{cgfUz!2to|?k#v+p@L&OvZgBMU-@Cwot_INOr+^hCtl>227>EGZ#5ss&CA$n+FAQ}QK&J;tm!HH1J|t?7)-I|e_$AHR8BwN&#LdywY?@m0IW>8{zanZmxMIYAp(o>Q4@TOVVl{1Y1BHNsoy=}3D=pM8P?@%W{6hClWv<1R)czJx&jOM!a{|c87e`BbtuNDpWIz<(HkJ1O6_z{a9KEhlfFKJBs1ytCPl8Xu<sy?z1oVaG2H6`59Z28eF^Z@qUknf;^2O{p;E@AlIK93bCky!&HV@l|n{E^IwQ6YrNPqAGNiQnyGIWJBI3Rq<^Sx)LU($wZ^J#Sw@K`Pvsc=g1xpc5tU&eRU>aeK9+GrDgbla7>!sg2;53N9tvqQHFWc4k0rdok&*s&}>X9hCt7Glg!+Pa)Cost?gx(t4pNnCs1Nep!Q&zm1bNpqQ<=l8PEGgl=Ea6;PZBl!Uvf-c&`kd0hnp6$h+nCc4WgaR6CpE=+bH70fzvRn^WOl-_*vyOC?3W$hAvU)Ky!=iP4M&b~UuONAjtcnr(aD(;z7zh=x3PcMJt31a#-Z*7e>klbaaSjW>=Zj<~BsCDhSL7YjYSj<F+?l9NMGYW0k4G%kgnsFQN1&#eI&)a>wJ}RTl5ZT<3qtpnq(F)!Tn6}r;eH)F5@($M>y9_ldtpSlmtXFt1iLL>)*~SQqKqvfx&h+}71xEkyI;ao-XJ@-ta{}$aXaY7M5HohHKx%m5&!H~(q@-<s(0Z?k~SK7-2j6NmsO;4h&2KVJf9;@NK$%sX)MPyvv)e)h2kC(Ls4W9D3>*;)w(LC;kLjp>7dSwp!5jXb{GsXu3j8RBURg287QI4-l>nvt%ecgKQ>V9Ug$~8*qy-mR}tbbD#T^5f*g>GRMz%c=)Ms!g*A>4_ki_T#h&GN!6a}~u`@a6niZ;R%_n8OQqq0m?dfx1jSL0TV6ef1C&>o#CB|3$Q?f`PfV4it)kNO~{P0d*dqmi;sbpXKRCBb!R-0cS9@+3g3#P*Mv{dlpTz&9)<u9_?jPFO+bnG05tv<71;;ymT1=cxB3yBmhFe>ZIfO4^$3tEU|G^~Hi%}1<BNz9m0DE(fjJw_1y(I|rZU#&_5C}k2wG1*6bYz_G^w~XSBQn=8+PdO&Hif~hKw$yu0({<Tq`qqUHykG)NVAT(Y6>I)AntDu}wn-=nE025j{aW?2U}w|qk2Vo)gJ+f@{?w($SCB{r462h@i=t9s392ffiSHwwj{c0)zm%a>Rb#X3cCb49wy-Zz9w>TfW>TWjAzQ=<r&>4?DaZ3>()nVd?#U^i3+9@_hgccVZytAl(KSaL$$ThFP6CZMlr+)UhF8rTaoZ*N8c$lud<DP9{LJx7zOO#$_RRMoAj3p<09iqPp}17By>&$12MmKOOui@h<~^kpr)@kRcNH_O@VsND!AanBe7$|u1`M3#+N!b+zZE0?@SzFvsEl~=AT?19N(voiB5@*LFD;!SE@bpSvz~xQ^T#rsk`qPo<V3f`BLwc=@9=|@^$77lLgLF5J&dFbp=XQ{f>%$|bSJTCTh=A*Te3Hdm$YRv)FmW9H6~<xSU92h8E&kZv7K1=&7z(bVmR>-2ItC#qgw&s!a>RaVyzppz$}RjlhR^i<tm@6Ax~}XR&QWh7R06-gmna3Q++&0z;1}B4JaBQ5l5UfDd6cRL(3r05TN&kJ@DUtwW^4J0QxAR+Q9no#q{~j{rKWEK<s`;WcQ|>l3J2Pq>0eRt0;;BRZ#!}lmoE?<^%ku^fct>`0>&azHjKgMLojM!$<vu5WYv9yM7f@33Z%qB@)SBRs{?mj5Ee(XYR=L_6*6V&tq)}-TUe7@4Q0|;XXNMlnv>}mhI2sl-ti~GkhW)k4fc1r}H^3e34`ON00taxgX9LX}=fS+tbu}|4p9TkDnjQ7$v0B|08_w?|5;C6mC;@7=QZD=h$;nX6e#dQjyC>O81TsI`}U#g%ZY&%o6(l(-}YRq?5w;V$0|EZ(o08>Ce7$Liz4LqipA=Et&df&<VF`({}UGH(|T@xWBhwN;$Wsd_1xb<&^LBi%|O9bVjPre=+*&jCa^958qJikU_|w$N8_Hdyx8cT{S956d^&ML#J=PKl*4SqlEF_bAGdB6}eQkZlykKA!-Py!&cH((pKU^S_rdfd^9!Fd0jn(C3+B%O%_u+jkC<6zWPCOu2ql_59njTQBrz&K@}ek5?9#UG@4ASJ{q5BLSuJVNXX{{0!@t)fsmPM$W)_*^SK$D8-00e{oo+$HP#xOP$p~nqfD@vHz+fKK%mUjM0`^JW;L3xN=-GjyOr#zicBX-@4UHBm#CH`)f%ikktnroWk&}YH_d9OjrMu3v)Uw&bH+&R)FfUFM2eL33PPbMAg0ta7~_vk$!sQOFzVt8;tVe8YV?~_(6NP4AEP~3HDZdbHbTpz2M-=9PxIgCS7@Yq*s6M9ru-hYp6Di9F?Xmcmg~X5fDQ3I@vPRao20bpC~Pg4P=l?hvAWZyw_VlRZB@-zZN=xiu6&0;`&6s!Mo_dhG#2DupXTJ(5dR+W6t&(LW{l9g^id-~AnXGaaZDo1AyFZ&wttCzVm--ZHW*EsB#Ov%ZE>J>Q5Dp#CfQI0#5PweK9<ZNbPG~JMXjhH+r3dS<_h8}(yBJKI(?{5j2ew*N*aw%8Hr*kQLIi&p|Q1X$8M#gR(N?s9nn@1JBm5`oVROEr8I_;0nsoQ4hqI&lIi8zoMn!iHe_T&9wF37r4quRI8+sgS`jL;3ajpBB|4>1@hKG|tg^|pO!Ht<^GW-BJUT`?I_igxP)F3!(XpIOKth>aP$ttF6*1D9n`*G_>y=Wd&3zuCmf;Ao4h>E#F{lld$+%uk##0%u6&Y~|2qwLx+SFX8RcuIu?VLsh)fKWeWLE=$G*}e@xd7?x^2N<U^K0GJ7rj}^Jv|6@bOe_w&G)HpWLR2UvSYs&r*jw@jOg>Fnd)b6G!SK=0q?ndpY8qNgY(})3Fj{uW0boTEt|7(>i!-TfRYN#Gm_7rhO?pG^1akt^6kh7d9wRk5`i~qQ~rh%`V>VDc;2f?VmFkJ!ociS0C)Rtgikxbfb^E%@!`hj??E^c8!ZE(o%|6*)Pes>`jJe)t6@mq{@dEW45daP_+O&C39W|qv)=@`J$vEneQ)Zs;A|lYeH*_1ce#|xb!y@JTaHx&MN~m_A;KWy5Jk}j$@bfizR*238>cBwO-8tM=gW7^>$O}Bv$9(=XamA&y)c|z3<iT?FqzdBuXVv*SPHI!1`s$xXznAj8f+!Q1sF__cqkuApqQYLkeCp$8xv2?=cy`aAOa!P*kbChC(P5EvT+agY{%SfY)#q=*;16)RKeWm;B%e8N!zyON9hhycmL?5={2nH96~yW;TN!}7uf`%;ckj?MjFDF1cPXl28*W4M58Gh?&5((rD#A_HQI&OC294;hYyuvQ(d&lm!4xSr>h^Tg~byQ6uM5#v#B2_DtIoWMXfEdRFT}V#iWXopj_V^-%6`3G~&3{N(F)mk*4d|j*?U}3QBCch)rF<=F(K9hQSTvQK!pkbJ0FE$x|)M$=JZD7#6zYWpJ7a$j)gn7?ny!l(hWTeonU@>Ajm+^;8u^g3}OH4TzIiV1S{$#lXN=7pWuYFfLK@;n88wj_=yjx6|!=_=7)t<Ac-}bPIIpx#>6LisF3y9Bn_E23AO&^d5E8H(H`mAvkq<Mse<eg$K{1dTNIa?S->8mmNCD_Ow+f6#dD!FQubzK9)@*)90SL_lpgwn-WGBpYwhkp`(-Ew?`=7KcGK#u7ZdRm7}O#JlOv1Zipk^ME;z;na+PvGS6oS-)WRDxBum&vwQkdNF~4jyuce$mj868j8DecO(!nUAS9tbh0uF$q_SgV2sujseG*1~{wE_YOjs~590n3N!ylcGk&DNWg3{IK<1R=p&P5j%oTfH5FdcqU68BHi)Z=XTmozfP@YK2uCTKnxczHu3Td5PzwhT=MmW$_sg$D)^Ffev6P!~S2z=BPMO2T1uR;bqMA){8y#R7#84-zyPAPFHAqCsfZUg~t2bbVk^SHl`)pXM`W$#7;gyP43q2Oxnu*3$zB4=&o2Ze!8ZgmYgymDFPty`OhvJb&H~!pR|j)%|o3?t4AwTgn^aLN7l<PX-N7VdOcfxBN&cg!Fy>Y`Pt0l+n8#zBnhPvDstybBV|i{zo`V2|e*V@cknG{d^52o__*H7~h1Cc>0mR%~&bnTTZi-MY9vLaE((PXEimXX;tm8a1KOc!9do_7^QUCbb61}m4FXK=m1uy|0w+FTF#jvVgrWgH_kU@d>G{i_C1X*{Y{q9x$J)XsK@AwJGM(09Y3#Y=X}4>Mret1$=cA!YN6Ncvi+(5bLX)ZZqw%+@?3r_e<alGU6+G)?<(Y`V58UNT{!V{KtV)7LljY9h}a+zZ4hOUc(v)w8t&Q!EU^OwDDSO-K%8iCEH)AB>0_NVrc#4*A_GT)L87@QKxq|;iKn15f}&Z%Kf)h{&zFuO!Vp5Tkilvf^kn0)$8KQ7wu(%K&eiDpia7PP=p%z=oTK1AF5T<@GPPBZ#c({Z@USN893K^ZY8;l~|3{6dj2KUeyJ!#K5D`g;G+=>M00>AST0rChZ;Pn{9FQmg0-x#v0&~L&;bXhhdciEIXL~$Tk}QM}+W`+qS^(ZZXpN`Ts1_*(K|z4P+?Hu|K!N(%>{^JL22NYFB%;%4NY1M#PGdC;E#qT1s+y$&Q($1h1&Itm2(W?R+3;WRix#p#0}C2hfPh#Dh72au?x|Xs2qt2)PTBOyOg^7UBqNfk6cG*|Hi>9(Xh3|HMX-n7Anf;8(q{kpqK5CC*<0I3-%7V2J!+J;2e+Y9OasbK-vqSXxy7e6wkBss>X}I!Si1B$X)~p`Nhl|9ers3T6`zdV95X_MOzKW*<p`-Y<WeoSI#zaKmA5`MDP*<>7Q6d;cH?Lo5dWA@WkHi@5(Fe*0c}GF*xk5DFkl3c02))cZ1n+}KnXxJ853}z1RALKZ!~@Ylv4O?n1F%_9UmVZ4iQXMZ7d*|44(`Kh`#dJz*IJti3=<omgmu-;5>7BWON|M$FhO=xG7&e7>vrtqXVisIOy;Q;b<xzm8K)(f-2L=R29th1Jj|=uyj5g7Yi~t7Y?G-XfT8v)kj7L2BdT0RCrK;Fc=@0$^;O{wM&Y2Dh_zzpz_}HOGbz@MMeil(m~{+9l=Hr0Z&Xsje|rqF~K5s{}DwYK)@Q|0HaB9?A+f#_iOfu0nxu*X8cr)7VrqJZiJ9s9{F~k+b=F-HriSjZ}Iy|{^Q2ivgea5VC9lPb~gx@M(-7$npdbYlKE6H7PQRPWcb?$cTV}-`&+(V=C=~AH;w%^e!IU&Cq+5-{>Oil%S1O$antTRqpzG7=$Ckmai^~q@p^tnn-CYeE}d3BA{4?(xop$v1st3Ry663GE|9rlq3gYn5+#K2ed5mJ&PiEqHK<10O%pmMO|~GcXj3TAJ;m<sstTWHVdN@w*+)g1=Zy=_5&fo6D5av-&Dsq%99G#x<xPld)sv}Rg3(jgGkGdn1v5!x0}|Oxx$|Yam&v^Ijo4DjzVLmfPW!?l0>MgP1O@=W2*ri<P@e}6jG8=5;&e`hM9sZU3{$~Wg+*!`te2cLvG#~<LYd#qiZHT-^zq{<pZiVt;G54~Qik2LU-$OHZdBLFqINL25d2gdmV$_p8bz&vK$Svcw~LOmjnWpSW~hy7k=iV$v(Ye(=B;RX_roL8-okzENh(T>_umE;ax<I=kj;cD>L}Zwlgrpjnxt_v2zbG@wOmFpE}IWW1`(!9QiTY$T_)hKtV*TZyDmuIethutw<mW#b^o@zxGP8WLEpcg4YMQ?ZfD=rOr@~a^+Wxzn3d8yXCkrPo7B&{=*=o<QCzC9sbUq)sj4*Xi_oRm)B1B05UBMuqoaIUQy>xMCXV{(Vngt-ared+y85xaU9|kA!8B%3Ym3{v%zboN_@kzMYRzV_SCd$4of>_mN-YOgcXg;%K{?f2rxQI+8ufW#K~;c0E8=)|I-aH2mD;v*e%bGne&%D7(!DQyZ6~ixjP77`KY2U4_Sx2d8}9s%v|EJx=0+*`=*@;IoR6QBvzeikyI_3pI;(BVbRsyPH@dIs4rf>7g3LZQA8YG-*kG~!BihZTIoz13CMxw+wn>&n<f$Ds&&u|A8g$Rvx?3xo*hg2&g)tLqZ6VzFlN%}<8p*Z`Y+^-qU8r^U!dh$^r_(yysi9qx+NoY!Raaf;tuYFx@>)2RNBAc6b|<Ay3#G=|x5gS(u^Ob))G$p;+e6A-qwU54#;%a~aePu^oTXE9iKrCgSoqvx(}t{s(qUVvi8R#>C{tjR9E(O;ey_D+8VQ0dn5vSgKwvjjsVY(_BFi!^jITjTs}SLb>9ERBQYaY{CbF8$TBdqoQ7PNmI*F1=Q?;$4I-QP6aZ{($aV_JR#3;(w3FCcGs(dAy?XG&7RJBxW!zP@V(I7QMvm+~c%BCf0fT$G<nFb1n5f&k7mV;xd%*bXu?NgCdRA?9FrZS6TMm5uQ+7NS_Um4@njW%^7aketpf|NVhhXsR1V$-T0Ae%H*x{1P7VhsU1wnc)zt1-)NZI{(Lu47kQjOK!Qe$)9{J_oYNs6_bKwGsgU005If030AD8VSVlXgChTFb)0mp@>tA&jjRXEgTf_7z8uWAcM#N0St%$f&c(6YZ)44?c<jQafJ|IGz;eu`DQALu}PWLN}1O^pSiY40b=Txj_L725`zct3jKi!@zL1zQKOkx;^|&3@q~9xRW(I?C?JMb8p6XPOphBt?dDW0GAqLu)3y)z{rlwm_3Z!joPsK6JSpJkO@Ty60zc`RNc}eg_Yr<$^#M_$rmmOk644!BTWw>>q+Uw&gOLIwp9Mz3G*P$|_h@mE1LKs9P2#x@A*A3!*eJ9<cmrKz5_z3ex0S;LNiz}#sVIsxUx@(8OxvzD?!xb|D>yOTR2!jePI2aVly}OKPDohUzb?^Y#7Z6qz$1ay-?$>cPI1S|P}DU(b4>><QR&1Kaa+e5m8S|Nil0ODrP}-vz26Z(DSxCCRFk%bBfJl^o}Tel?KHt(A@CKZ5EV?{4Wn2NrvhQytNKf3IyE6?v27>`qW-^4c@&Vs1EwUx#|&0|vkt<`erZTd_EtM($w<i5E4BtmA?@Tr3CwA1M~y)T@_QF)UHeR}zVn~lLO>AJLwC#T3)9a^V}%-DhIaY%YeW}9kF7ZQLo`Ps=po1u#!N#b;|U$=NGqlPB`rG1+RSxc1!#&hT9x%rTn25>zenK42^ZP&R;^Q49;_yKc^;@n9_b1su4X8J3JlXY;5ecAs+I3euR@DHw1d=@hyi48$l29|c)~YJT|Y5K`<B~@QcrGAPs=d*0m;f^dgP?n<utz`rMmVjC$ploq!^tug$2Fq3~&V*%PI0;z@Wi+GkPNqJbUL4D&zN_N%btM`PpMn2-aIl<q&BZzcoz@&_BDgDb@Z+dSkWKqer0%R+-lGKOqIB*!2nC`X3gO+nee+Ctl%PvF~(&G0tOD%HZUKy%*lju3Il~>%`V?GF7n<MvA&&QUGjzm?GXlQ^?fu9ak&XWwBcfV9?tMzT7k<MhCnd=f03)xOSpw>&cNf$jU{d-NZlXZ{qecU2GzKFxw=@sq4tUv!7H5LRWiVlRG>r>;mYx8%V>7+T&T`?w(pAv-kOHLRHYsTa!QmP)C#6@)+4Z3HEO0Vdm})03ng7);Z~QL6^wcWwuL?#++4VPq<RQP?DIlap(U&%;<gO-}}*KdJTl>mvdA!O)fYHt4$AvFPx_B`eH=KH|Eg=oUm3Q_X(hVg@_Mg+Kb=Fulr?9VwvoPAEjkC3iZi}EOSm+A6fvGZ27?YOKe%p`d%*A-#;-UjA=yI#2LyyYmM26n;mdprDEGeNsH~oCZ8D<TNO1Lk__d|m9^VRkS9vNCO`Y`Y)wADE(1w2344a!m{jtcKAf=Uc+2}QRNZ(YgXH;h5&+Z|l-(2mbM%))bfn7VFWs3aQo4(Wh@J#UYo|LgT&t`pK#9XOyE!=7jr5hS)i$K`n!~~YkyMh#G|=}{C8-VpNeeA=4;;H|z-u7U_Edj(X`&V_Q=+=Yod2sj%<{RYZPU<iD{4^ZXHmOFfJ{UjZ-9wH6sssvv=0<n0u}cMR?fPpJYM_|vNaW-N6%kg!=r(dn!Qi@$h$Bo@JB4r2+-Ih#0Z0gZ%#EJe|Ss~yzoSWN~V?Y%y%e;EMUY+_UPxz2c&p}B7m6G^<|+FR%IJvH;e)Bi<d@0vU=}{auBw-VV-rX>klTCfd=g7tNzLko|^R!zF6ph+ze*9h87ZSAFpz3aIA6p0xtl-B^$4#TtTh(YmuzDc@0l)gV-^7OBlrK1OmgNzzt+=2XBKg6)mLc*ltdUZk^RiIyQLF@*@uqG;<%MTj$9vkmXZ?>+u(=f`?$zD#HT_2z*G5D-n~XYqwgPpN>fpns8|{Xx5+PzmotAtVUIo0l-o&|8CM+3FZce)QRN}FVYZ=g=Pnn)!H3bdZ=b{rKxFcE)$=O(uP~^#UT}`DCoVaR1-E&`lTiim(q#o6?fw03khi_sW0`f(B0q5x%%8Z@2%;xst9L0-y)V`b%Wt*(F#XsUN)-fRjiUp&Y6|kNbB0v$3tIYa<npVVLj~YQjU|S@g?^}Yy-q_@KTWn<uMQ>JNi@DNyqJZ$@VxDn?ldghXIpzKuE5E<e}LJ%_t{ej)YonS`N=CZ{bJS3i2GZ=70FNnjQgQzVS`jB%zWLyD^XtcfL}ibvS=9QB;@B6sOOFKknn+NGB}tK(f|S7?ArKwC)%Wql^w@;|=cWwx?6+B~(DDBfF-~-F>!&fII;Ng5$p#os7Byk>b)Sx!MMDV~S+PkPLW2$EPt6E0xSBxC8=RaAq`lnhUf{2oWe`9G0rM)+eAhH~?}ZgPE>_+@fTDYm&H;210}QP;MMmxDg^LO37{TPU(?%s;Lq;73VcqWg1v#9c+OVp|%+%7ywB?HqT{J*r7Z1kF6$>J$3?;VvzL6@1&Sv`mV!r)@8$!S-m`l8kR%D-i^)xA@M*RmmQ-*wqB60PgV>rGmPbdy8LXWG`e|x_Wz*ZGn_GSOLlH3sKzeigPMOqk;-AVPAWo?c4r#IU_=a**R?{g!=eL!S1=xY@esm}L@iMM6uPJ)A8e;~7)818o@bYQ=oVQ5upk8f#E^7Y5+yE5iq}gC6<nMjbx#?)73g7v``@r0fC5)QN3<^4WWyaP#D_`s$`4*!z$UPXVwg&FP^)?>?3XEvkTUIY?1>b<3cR9y)&kNT2_p1J&j^}Ul(uzGoNRl|<mCZO@#q)I9dPyvNcvkkebJflDO5{WXx2mo^pViUYDpd_pMTT^sr1TI$^eHEwxdo6rX$m9;uWO6kbnmhpt{VFE;2mMRZeqQv0Z}t4IP-*MGlQu4T+lbEd9q;6(#(mP{qCOTbgg{IxlK?o_ek^4z;zmjq^{46rV_&(#2`Od=tpK7*pv9GTI+bIjJ;l@ac5&1MdBnJa2e=egha^5+`#YpZqN{m`l)t-4RvPY#S<p*l=$tx|g_=lRl}xgGc~Q(Ca|gp)=ZtS-zU%jTE1l)-+bypE1-<8w|hBu*TKa?or;H{!JSKtzRd3&E*Qa*`6)kbwx}Y@>UrtNd=CHjxM6x^YK}ax1nMZg|+xkGc%3IXZ8NTP^4D8PXv~h)Z3=H<*oF4T`p>*Eo_Ac(`@x+ToyRw=@&Z;P^cq=Lo;D0ot)4P0*I&(SdYaZQT4P}wawWSCpr#f6McbYfdGpBQV7#SdE{S<EE>%7YC+3>&3V?2G!rV*e4}zcDB+Bzz~m^(3~42NjoidQ)k{FvpGQoCjxcBq2KBYhkU~+DszN9@60-5$Tp=93nu%yc2K!Af4a|kN$4k-GcgW)+(lMaZg^osdO29kc)KbsT5UQfNj6=ULxwDQ>d9H*=rnMpQ=PIzQwd9y`Gz7rT9JAD#PLMn$4z(gDr7vMa1~?HJ6fQTsKpE=h*>Xq7hbf~lSrz05c7_d8z3miS9F(RI#Ot14%|T|0f$!PZB^LF8v4qH-UxL=HjMB&@CiCd&T?;cGxSF~u(vl;Q29}(LgCx!SwNEfULyH@~JpJf`f)M;@j!1aTG?q9Dv}D#ahDGH@@4(9OA^SrM@e}PrEJAL|81M<%J<CG7LFi&7;A;r`ZT?1mJ9eKZQNZYf)@i*+L5`#~-M@w-@gyS}HGNV`DsfjObe)cz2pvjwnk9!;t_XeWqVI^z!zmC_y%#h69U_h=8JD*zwgChRzdSKWjg?Xb^Q|i<S`ha+YXS1+C!F&m)EKBc>Oi{<C4aP9s;c!G&u5k-bWsLCARM6)^^3vF?;_2VqTGv0lpl=Pe1UrJ&};^&|9VL*Y_t@5i^h8X=#j0ML#6n+>5ST;17hl;TAyO>;0CbQ;D|$m>Chkkp}_VjX@T)I=wi`Pw9-HK24^<RQ3YvjFoZiY(8`INBhc|O>)!{_8Kx2)4$C1fGB&+dhBq1?pS8@k4`ODPUKnO3(qf-Q7-l&#B6TUhF&+lxOI`t1tMZ+hxHr$ttw2FaNeItcn@O`%glJgC#HFo5n~;<fZp~IU{RV$C?-!cfvX+9FEE0LwG}pq2Jm~kzzr9<>AdsxB_w;vE3R<EoI2p-DREUz4Zrp;uG;D0Z#qL?BkkI9)4}mUfH6O))Y}7~xsv0TT)}q@V;S^><mpo%jDGczSV25M{l9e2mG|Urp_*x4^aWJCg?gU_oKcZ5AC{=qYH~wd}HH%^cOmjA>46YS9eR^vXDnn|~JO90VSl2V9cRSyg;e}4nI0enxVB5}1BMl|GO7m1J^#&CPQa`FCMbEw)fc=oP3<_$czelzRa5yL>uHr|!C5KEAuxvjp*?=>Blj60ZE--SI%*013mm%|nLk^~-Btb&vm-4gEgE{0ekdnV^9dhrKW3a|q*T*<tv0cPj`ioI%7c8|gyai@h3NTew0?!7p?!FI!SvJXi7rEk|YS>BjAJxDW*@mL@Ez@FKK~9JL%MK$JdE*Fxl3Zg?9e-bg(=)#yir+5ixwVS2bYSzmBJ9+6cw55R!Vc=4V^3wCceqCL^$>8r2LqW?D{RV~ss_-~sh}eG+VGSbiM})hV9la$(qmaBpGp&|tQ8}>G_s=8rBA^AZ=Mq`CVn^D1ZJ+^?$dr^XclePsAf1Z<&jS=59?*sfH!%qw1*CRLj0{^TsyD&=w5<>;mgb}#Z(>if~3VP_-O=}Z+WX$@u)qdlY6Y}>A9O3bmaj7A87g><7_W_8)GznPL}=3gCLs9b0|HaHW~(LI>J^np8&hj_;rzp^|pULm*4Avul2|HVJw}LC3G*g&UyyfvS~_vkjEy4pT^`a-3nFfCDE?2<oZNlNAzE!c~@K=LzVUpPxSkGK0(E7(Z;xzZZV)F6nb8@zT&TBF?sG-L_j5mb)A7XVH5miEk++rwwS+h)5kj*c|<3BK?umF$1S7_S8^Fof!J+`Iqnw%x7lg!15FAN55Wtr$G}e%qo@T^OVw5@4k9*@VT=sZS!jzVpm3y_1f>LA!thTqDRq9Et7Qb6_{%D9^Ol~o<4#<Mq9ZMDnl~pCy?1hVLRApqpyw()zqXf#npT*FtU&t1t4X1a!B^9S2ov>}njX^|Pgs+JPFFE{)>SxMd93NK#*F_(5BOYQMY>}&={_NCH8DvSE8Z+%leV=c-mx|P;=9C%YY$<azo)c(HlbX$caJW*b88N<`sY%=#5Ousql(9>y`yXN6@V=KS^_4h5QwXB(fNxd5z$&IypV27DAjAQ>Q;L6CIZ(3yjdli=fI33n^)d?K;7og()9Y3qe0RA+aJBiPCJcGgV%%<E8hmJbYy;gYfHJKU!1r^(BRnn8QvM;&W(xDfP)Z@F`dJuuzsX@2Mn!bM#!vjV8gO{L8G&z32OB|2R9nJ399tW1;lbLT#<3q!B6mjlD}E{!ecgSKy8sBk9qU0rMrGAa|o$_C!ZLo1`ocT*vW<;blIxt>XZOW=eg8v<GU6_7yjzb%wAG8-j7TPJLWH;)nnIYgFohdUm_nVvV2uA9s6gye{e;H*|S%Aoh@kyf%r9>%(kuOfaYB7m{L1Xn^Od6<P4ENM`YED++smMS|U|>c&-flC7$Jkc#!@nVMG47oiFqC4}dt~!8uSu;2c!1AMRd!$g~#6d9ZRrh%`FG>7^0fyKr;>)ETN>dv7CO9rZ4$J}t0_XaGB4&)E%l;FQYK!>qr^qz$j0=P>dJeJs^sJDJqDTx`_9D>OPTL2*cmC9$MCRx4d0Lqg(_dQ0m=SJy&;;iM&Cw<`XaEe;y{fX^)Wh}TNUB5CZ32L&iWl0^6pFT_bkF8g3xvM|U=kZa$`OOUbSwr1X_Y;tw96(u(bJZNQYx3gg@6scqWk(^avoh11J{Q|)bxe7WAjO89PE7H<ZVp%~UUnUw-$i*YEe{QO(x<YX74F_48$F^q`H7d8?aM^u)>ooFhxBYpQgDpBM0Mq<T71{8v&><X8e#InsSzwE~Y4Q<`bG5M5f+$>V^Onh?2aNb#rp*3OVT6c3W)C|Sj8AV@gF4Mfv+xNQstn>%89zRZqqBEYRi-9`A2s%Yl-S;%=Y#@Mf~!>~_`hqWCXFijH40g_=#rLbM?2a(<|Lu4->Q*&=%#_K#t4aJGmTI){?O>&ocJ0VnlxnMrD>Zmx4%BvKf6H!CAOPpQN=Jd8a(!-<0wQFaCp#hZb6rYqbO;PKvD^1s6S+f=?>qmoKrxheb~`#F=&M-8l<bIc-&AySid6*+iQj>UUDINppnee`)DmJq+3xI+rj1n5y8Rp8An;#8+U2{uZVAuOd4AF#z7v1e`fFvTJ=thv9k5C8~p%|A%<n!$XWr5u{^qN#{fB>GUa47-)?GHjVPruwDkO1HNFtE^g(u=5cT?#UM>2V(4$w~?pAhl#js}3iHSmwi(@L0#9a^|Eh>+>JZgT>PTpx#H|K$xPcVB-oN>^+**Kd?Sw%OQg1lwAsi@iCH{AuV21dqYNA9)F1#N{s09$0nU`x~t<4jO4f$A#<HA@N>tcPhBg!&ICB#Ee=^`X5nRnaFKkkU8?Cm;~PM_mXNjuGrf08}c^DUg@5JkF<H4_Hu~pQoZAsw9pl#yxnC{}A;iVEK8JAamSkIS>6fvpZfU=_iSG<~DWpTSlMb(0n(e*oB&SmRx@lg0fs6t2u?5;kt*^V(~Y=u)#G(N+ooDU=Yk$btNmdqARI@#^2fbOM%}38w!WxOBCJ10)XY~{uZW<Kob@S2PMMZ9qpG(Y%%p$vL;rpeEcK=nGuA>L8-wE`mcfs^4D-6SPXxX3y@k*O$X573u~tkms;pk#syo#4^F}SKy1gv^=fF=1ba|RYk~md`60vC`Kbf*m8Gy9_-J?7HK9=9!H1r;B!6)H=dT|rAgpJl0r2yjo+h}62%A`=N7rtee@u@7gCw^-cN#K_#X+&vdZ)oas<!~XyN*IZdSuZ=FfI(0yfB7AIAnjs=sjcuE6jcizilAXTqj)W>G7`Caio=;BZjdssm3OhPB$fa_LIeDzfS_W&5_vg?_zBYrP&xIs8Yuy!)H+wk|21%+$&ECKtYV)coKycbsQqzfuRi5p%bsGCWx>ln&*SJQRpOXhB#Op>?udwfztrviPC@+`!V#i23l4jo}m=*1hC1x7`mTV>2+0rTooMp=TF6>?j)g7cimeX!92~rJ<uns2StcM{`ju++DjfEpLT2vrEBY3nhq7^YRO6g%8#c0Pc%ggS}|OjZyiY&x>CI8W0r$C6{eK!?0FF|l)g;Gj(O=@NlrbeFeE4q^-?HZ%!H;eg>WXmFqMFR9<t(tRP4|fLyy&kwy{{dLU=To-p2ygjgND;b1;86APUtX)XkV$MC*8tr=6RscrrH`sR#pmKf3`bcj%a@vtjcFc_(qMXRzY`0N;k^qX%r(eYkp;U!6(o6AaZ&EdI*K$o>ra9tnd1iW#$d^KC|<q_zE1`T}%9mo?fQBJHv^EA1sG;0yvnof-^As3rmuPb8epZKApQRw;E5w#g{S+T>|^tjHXE-B{G#;|<cind5Ej{V)v>aE!M=Bc$guI+$hB!EBdC&j_}D(l^CM0Ri~RQT*4i2;nSbgUJ=|Ip>P&?3Pml45ATvmQyelrG%*>y8rK^%nQgEkn79iTVbXiI_S){sNJ49c|NabakpmWsT~}zu~}k>=4UNMK1%5~=BFc|f{ysro-P-5u_e(G*@;?VaxKNe(ZxC{STQvRMb-}|H3=VN+l?$NCF7iMf|vEX4eR$l5i~tkBYT4)xO9pQSPd|L8JZ2~2iPfsh70XHXmULMNXV9zf@C0;#%@CiKqx~ZMCvdU25KOolMHV&7vLwz8{`7#L3V6iKE=6bLLu*}F0VuosSEWn6TJ3d9$^AHgDTw#d0x2FKcnCl#6#derBm}|E0pK7L3V`QA6qg%5OtKCa!MhHoy($>vK*ixNyh!n1#VR7Pu6V-z(He?fR&lQn0Im@ml;W7-Q>*IiT;<GdS}|fE(6D4k>1Xz@q6GJ{-aG0nPxQ+z>23@-D6lAv9jmwqQ<=KjCA2%85SgQM1W2T-&@HWiZ=s$2dfjM>^>ovS8k^<#6MVi#?C~1Dw9t`sfcT`(4O0RG5L<39nEzws4ut6=Mu9@3oO2T!lkMB4G?(6AhbUwP(=+;+$-CIv?|aqfE~NO@y;~8NlPM|Wk2m!stkun{aq*eqj)4w{+?ZitPy{iK!b!pra~34yE9moN1>Qy3`CX91E!c{uM!E_$Pc~ngXq#yF?nDNTz`jJZ*;WYSwY_jb_bZk5S?||p6o(w!aHfR9<NPw=F*n%EZJ=HTYy4bgbKiztkOTRRA0OXiW(|H15J|y>|mB`_5rS=qc$OFwOLNqTxm-iXH4BaJvhksJV3U$>Q?!g6O_o%phejhhJwOOEG(3ig~cqK=9|{a0^%}Y_0*bM@TS@RXB8T2mNZZb#|RvMtU@IyE!42z)(14&uE8>Dt(;XTx`N{;<07lBo6iyODvGQsd(b^9M{f9P*EM1WKPB2q2^0{j)J7CFrpg`=WkJGsa=^f!#V@NOM#8^jHR(ITWh_!+3l2p;bRfG^rn7`nR>fYK@ZfSVRuIl=+<~84&<*=p5YTYT;q^FZGrP!x^WEDwRTzI!<w2<zPPOaBsTM{@xo19Gy4Uc76Kf%N+Dw$5Au%MU^v`r03)*=kD#AC(kGYV<S^U1x&V*OqTS~HmuK?c=rJXNe={(F~!|B40cVpt#@tJf32TU*<+w>Rb=!#bEY*sdCG0edE^KWfLN~m9__}0}n{AVHtb!XzvBNspTaMI4x;X$*N@Sd>?2<#1%I@XlD^(=(GkJM3-x8u}9X&Gh{#k?XPqh@+)vM-SvTa4ZN3kPT$Dsj9;Ik&V{MgZm;m5GG=8g2fW-Jp>qTOoA`lw?xINQ!_WG}UP7q6=}1rJ`vooue4D?b{qNv~ne_yApC9)jQxg5V~eS%Gzo{17VPzyH~q%RjzKOycWhCK<U7OrZe{K!|egWp{Dsfx<!Jq^<h>gdtx;RZ8*Zd6=6f>!0!V1#fo0^jcui@)eM(L82txR4=3Ioa2|-|6nDsKD7Yd@W$hy1gt0foGm0$iYe)o1c^ei$+O3s?$iF$n+LZ*d@35TfT7*)N<)8?Xq8u6t9RXJdV?c1QP=6MPn*~P4oyF*vVifmRQ&*%>3aFPyM7xW65eL*XplTM?j#Aygru_xxLSd9hg~n}(66IqHU=r7+6nk?RNqw<&M2vKi6B;u!erUTi50#u!-&t!<BC0m)%%80%9Bn}Q8F6SYmZ}V~?Gzs0&kA!@6Qi!HD@IJ%iXwBLK~qk<d=h|yC;w`tQxK98*n_QFOG=&Gu?$Eq_6P9i5repvjSTZ(p4lsb9|?f(pIAMb#+#U+*M>^K;VP59b<W=FNCOiC==lF%1R0A&7895b!3BUkecfzoZ|omq>oxS$fSx_)u1ak*Ie%DiK>waB)Qu>qdkQ(eaHiXv@Kz80b;AWtJieT?ND-HqAvzU6s>o1vJQyjfLNFMPiH$m<(hU#c8oVoQ-Z}6q3DNI`?tKDB=1VakJR@-Zo|paK6BeUV2~kC^Lm3MKY|Z1XW^=|0-1>|l*Oj9r;<`*BlqO@9j?R`IvQ{rPF#w_&4ZDZ%y|MKLwGkj;R*;3HNfZVg|11blJ3zJ1XZ(di0(NE<TpO`lGZ1phh_^Xk`Mkd!(zd~Sz)Ahl%y)R55CC(T=R%E@fC!?RJPKv|T(k?VPUyT85S2AdQ%VOe(#VOBe};MuOSVHGV_V$e%YwroJ9wg2b)6yv0dYEnL%H>kJzm9Q;n9Av&uG6{ui0uWuipLNGDx3bI12R9vFP+5IFvLBanmwLKV+`N^i}X_hT^EtSrg#;dn#+<*q+QEjl~XMPJ3<&L>S^ZE_aL97@y;Y9(&$T#@1eSGu6FWSQ3AyLgW|TOEmn0#YLc7TY{4Q^H32z<UQahwgwh_H8OtwbaCU|3t(pWM}mr1NNPp92!TPLiKt9)^#b4oR(3mcA?ri+t5v-Z`tHxEX`@`<+e3q(g(bs8f<tTf0~Kkupj0$95!+@vF$R&s6I_D^HwWM(Vt!9ij)r_c3VM#GJ#uUs{Gcq_5uB;oY?m211}5Efad)D|it-`oai?pRCq4k{VEDwUCVjN4Bg976^ZBk2QEnSSO++Avf!;QQxTEhyiYvXfeh?7lN(-P~ZmPdV;=!82ockngt2d4F-eiBG6@$)O*OCW<mL)X9LHh5%l~nU47_0i7AA{zxp)|C$<5dr)*J!%u<EK8=jMX_l6%JSU=OW@Oq-#1ri*Z+FMNgrTLhG@@?j@Wm8Hh*F8bYXNm1KU<=8Mu2L9Y>eHV%P0NH2!A2VkDf4T$E1*=^W$G((x#N>ok{L?0a@;*h3kJaUney@<5tv#JpU83)cF(QL#)NK&<>7Rxz0&H<K_q|;<eN)!_-xTFl$=KVOeB}V`NNe1Uu&-%?6c8!zt4b(}&H_EpuYfq&5J(BQ*cN)q^ch|4gSL7A~WqSah@FhBw4Z<*o%YYeOAS@O<#4bhhs?;8Z`rDc}U>fIN9`C!wMbZB$!yAk8^ELzF#}d1Z=s(HRo8Wa#{C*6Ni9s(5-$0KcP3g+AYp(C{Phv~6$KRqo9*`OC%7&*x8C6uNFI1BxEa!G9GOV5jdTFgi8LxB9YYu{bL2L27E~wfP?9pV|07t1pRKYmVMlPs{@c(&pr`gIIYXqkGv62u`3wufiy92{fsOMQj>9gfXz2T!we*eSMk)-!ZznKn9MrfUUIlx#p<J!pgGAP@Oomk4E4IvMy-x?LiQwLC~h3V1&WitQaxU_5Z!mYvA<=~k2D@V~SxeNKiiLcpLbYyC7kPxm+)7Qlo(w?^76*qJkzNpZro-lT7kSC0(P?tIWJK^81^)PA}1<>_z_ezo2wcc^vO$e>n2NwWrC#)hRgTms_I8|S$9zWBn8S_fMAWKX`=*?k#SPYvgJzMI<_1!koW$v?2fJ||Sea?c(Mxb>P;;_{?Bfy(_c+yyfkgHRZyqptTq4Mg>ah=A{M>?^v(hG0$yF%JyOBO$Ay9KcZHNr3WN~i^Bcump_4(}aQ042BEYvXAqmgBYNe|?V7<H(D3X{$ilRx4vn_ZYcZs5cJfl(C6OYLMc&a0cW5=esG|&duAoX@+Guxv1PrPU7DsqfuK00W39?IPXt#t2qo(y~5Nl6#4WpGWbIw>LCOOb(F%M2=(L@S$8FY)XM(26Tc55<kJ;RJ}Q#H7v?|#QMM>`{Ou%>=oHU8;V3vKw*Vkpv^5^7nuL^9I)=PM@kROWoUdx(!%g8-8em3<>itBSK=CH^fYeNb9f3gmhGT4E@{C4~T&pNTwXGpnFD?NlQ2-OJHwBoF)j(qcTy#d{R&;V3A=;~W!lKwmx+tFQnU@=wA&RS*D37it1gAR-^>5UK^kfIM_)w~fd?UV>7&Su~ye-c9MflEPmWZsLbUX=9qpqEdT+P?bWfKTAP@VKD)W!rdr`i;P4C-C8KiitoNOU~)6j7lOFDCX?6x51@G(m>9YmY%)z?{#(9U(Z?%H64%k$;rK)wiw)$M7oGV%_^rIDk<jz*<RIRtLqi7fNL9*h7Lc<Z1*|o`%61hye)x`SrXQ6T%^_3{VJ}%^J&?Opt^FhFheLA>IUcB4ZLo+ddh}ioDD~ue%ojIF$KciImdVyx$lqJ702O5#ddD!s>P;Vs48w#cN=b*(Xt!rb;z=fRDm<QPXA5-tg5CwrV(29`yf!HwE7iILXd-s1nO+rpR(jN*dkp(3qeYy0fb|@Un|VU%(<Vld{GxjyN?V#Xoa!LkP;ab|-wr8FC~EFQEG`gnM#{g@@MogY28$#b0uiizmP^Pz@~J89^9qofPlxclv2h7;>D(o;Ga3uO8Prk^AJ?FfO2!4C7~D2ZH)^L(bx`&*RdJ@J?*TYx+Fa7``ZwZt^z*VKT1)(d&0Sk#d_5aW8S&NNW*HYH6gc^Sx{DQ~~yfcmqzd@we7Xt}-$%z*AQ0rM`;(9`wS2pbvv&bTIqELP|kGQbY4b$tKR+ZblxtVGF8+AVUg*frZbMU?8m>@xkfHjU&Bw&1E6u59h%JU~jD-k<Jf+fk`z~h-~^D-E-m$wtE@Cw+EJRIc{RIsVvWT7Hz1N3tdmcVV@t`^y`fdq9P)MH^n51T(#fEX?K?d=b+((EtV8F=Uy4)O=g_RP^o(soD1-6>rS%*Y&A@ghhuWj05|+1q+NzuobNRlxz(Ns@R!keb{S>J<yUdnP+eoSz8q80B%9CexCJ6X!0cV%G;t$eq6@cYF<VTLAT1@@6*@d;R~Rh;4ho)m=||RxdO42LYEs8tPqsFvt?=2pzyQik)ab{o1*i46gjDTw3%^H8xH`rATAJ+g1<y2Za|kN&kuYGvRkL$NB%({!bz0@lbO)%gJ?aqRzi}#5$Z*Q65$RKLz(>@oIX+{y8>R*ZA=N14S5sfy$5`D<>a7^cW~7ybbC5+t&bI>y8NL0ek4ma*!2KAEY;Ybed316ejfvyC6D@K|PC@I3m&Yp~K!MTDcWxjafdHpcs{oURlI6Z)Ul4BLwPS2mGXkSIG&k<WZPle7S(gJ(d5(+(S#GtoRN^JvD~a83YcXSXZPC${MNq|A!U^0xOb(=yN+g7a9N~te$8`GuXRk4HUFog)AQ$zjlFwN6H#F5zz$xVRnY0V3xvCG)&2j{=8xWp*J>BO$&+<bR1gRcPS1TTeW-(oyBDa~WAII?vB}o<rGp>58Gq{S6a*V3|X0f$HmVuu;ND)k`6N&gOS<l3E0G1|Y5xrHzx28Fcx3q`FwletiiA(Y`OQaoR2d2lvg$y|>oTRWZHTMiZ4wd%(L5`S;+lRu48djs`HAT95Ei>Ys2GGb*psyco>c!PWHoCY2mlaX8pE7!2Xx`}`q0^Pgl;q@xPt830pSNQ#5MiY@LqaNWxjT8fM$cJyf$rGmS=(ehe)ct8fpe1$VVXat*uX#x#+jNPb6!tCR+ic!(v15tq|5E`aVNcYt$)5z|4NWhs3-9Cl@E?#M=@cfkOFNFbeM4C&2v+#XD#p}G_hQW2$}Y->6N+bX!_HxCLOe@c2A(2odOI$iLd!~7xz2*in@POxF%~c|2yX9p$mL*w$nTmqCecRxa|FmP@HXkZM}vmKc?WKyY|Cm$mV|w9n*50N-;z#bpSgI*+;}fDBv)|K_Iko(c1~sNTm0eGReUp-_p^jAfAc+$GeikK5^LW9j2Z+LMVu>&JN$u<qA0J-@^gY8cB&#vy}H8v(-9|`NOh01!RK{lk`ePlMP0;HG(j;X_sdvhU}5I;gIBlf)u1#a0OlA2R9k4aD;dPZLx%jikJ2RB!a~Qtft-zl0}*_91p{TMaDZX8zmp2){u+GHHf?0hJGHZ!*kK6U5l<l34rJNJ$3C(xHh|Op-Mcu@*0BVu(26tA!-w=#G|;G?Wr|V#Y}BNp$JgT2={(T!m}J4S3+@Gnv+%pNS!^M4hR95oe4Te*v^}14{kFk@i-c8bx0GG8hM<s7OxEOIxC)cN_-j%`LIYEL}LsPpD64uKgGG@vL~#Z$y|LbNr$fsvVt+<K;X{hk-&m+6|Ue)5Z639ctnC&fJ82DDWh{vGRN2mUcIrk)f!vTS{o_>!;*wr&C!M-sO+oiiw98{vc}O3qKA#`I_zhXgH7b|=b`mY;Gj~Ov9*uvE{e0b&W{Q|5R>%qT`($m4Ux^u(CMR$uf?l3*#>&JSt~fuSHkm<Kjcg!@g3A-lfW3#nj!s$7y-ekz9DkDOOw%8>Fpr9X?V!IUtm-bAk)^6lq96eJP<Jy(Gq4mUs~KgBvJhxJL?s15E1lxbKfBato6{V;_c?-AuN5J(jEN_(NF3c54kh!9E}MMBdSnMc_szLtHX|>ntlZ@1b6%36bn<aQPdR~#Z_UHbLFy79PCLaN#!+@SCcRzUpZ^3;=j~mpj@|b3k$Ov^TVR3WkAY@j(H>rEHSuA0Cn;d?1xWXYFm4*UzNIUp+@flhFw=6tU-@t{&b&9IX@pq!zYfrT#L#9{F*WfN>{kuGBUMKn(qDK<gv?P7(zz^bA&sc(U6;T1}WQ#EPml^f3qDfMU9Va1}M2J=n?=Dnk3TTDmr%Ba0=)8O~*C~Y-?5Q$*<n0M1TUH#$iD#a@6(U+JASKUJ`a!K{KP7qu8@_vGG#oVkH6oA}ab!&ozM2&qvKhaib@Kd58dRbetz@S7<yY#2%y%HP(QuGU9dtK!%Yb`U&LsPEr6`@Xn>3_Iy*`me^;kT?95_n_*t3U_%1fcirlY0RE@p26uag-XLS^lfglQM1A3RBc=~x#(9oP5gTN{=0gYp0@(khZE&vQ06;#&`Hf+YZR2s7z7PTR)o2Dzs8Diy%Bzjcn<L@GOX6BENfG=bFNzgV!IDlSwXb)z;Te7MHs$*hRBk9LRvMkR%unde26_c}7#b`My<OK96J`)w;;066VE7-MS(4eQCP^*EgDjv7bl##XMJ%b`Us>xiYJwTt)dNoz>jf2B8EBgu_V`Y&_wJyV1m)c_1HFHuTNwC0Q!cy%(N-e!T$QfQU`-Q<sN)q$PJU)F*X`3Iy|Vq%P}Gb4nA)d7bQ#G^1{KxcmZ(|IK=ND%iG9^V;eV~^)OiZD2~MZk2$lA#rB|h1wc0lIc8mb+CXg6IeQcK*x;<i`cmjej(tIrp)9c6?lNWnM{wrYmp#eV#2_<zF@L5>5OS)}TM6%C?#GgQ`V6dCIK%VRcPv<V90=nr+(Urv}3xrDLI~#SA(Zs%{OkAz>9k5xrtS@=QAjCkEPd>62dbBle>h=gri}fJfxdAK=o`zP?&Q%NlmFae91^I<M3UkNdRUhmjCYt!)!ZTQCZk^+QN_O&-J$kd6(rR@G@H>($S}ZHaAjK+9$fIG3w@^n!cM0QgyHq>qM3QBi)!D#MH_%DT3jI^2N?IqR@dsr$A14R#(Q%E`j_E}Ep{l)Lcx$QI2Y>{t`MA#ZSY$%+mLHFD834OC*5$d0r4JA{eDj9I&FnPQKWCo-*Z|}irg=?QpoK}3c~XoMUFM1vTXWSS=zU)cP%2A%9V7?1l^?-`q3A%?1y0$|ey4gQwfe@YS3p0l9}xKpMqLEci*+YR&p^@I%??)2Ye(uaRggm4Q;oIJ?lO^|fD{-R7T_X8kQSrTHAktvM5?%z^oUSVja8{Pq^fLJ3_#;Q<>PIc=WiFk!uWv|Ak^46S-1}C9nluyY|La+QC|QGNM+C@&~S8V6-f2YbaZvz9LB8S>q>ko>GKOTla!=Va!W6;r{z+EWL+9gP-4=v(lx7fwCr6^bv1o0L|<hLSU?2;0ycnKf$xW_-kqOCIT>jxiAc*wUO)^mdaIB(^5{@Bi;k<78nj65Q~YtY`55yb_R(OkeY~4f(}Y|U_Ox6$=?(785_vcTQLsMArhl)*hFsvIN!FP4XK`~RD?!2)UI&Vjy-?#P+d2t`=)eU>2bc!Iy@!q#gsV+x#d>$rYMO`^qVezC{_iojKnpg0-J_YY-BZ<pL`BSHr;HSpH&!wYV}AOvfe-Q|<X*SOSytIO?4Q@$|1YbxhL-=HRi0jenQnV9UkGJMKB5*N(%skLBI)&%qI4vXjpuO$uiNdhMdJ~7ofumdWt5Hco{PHlG{SbjTZu}3a7u82@Sy?xL*3TumkNb?Ns|mR{cB8ESWA*5^Tqb?t>c6T$yq{V?j9U-4FdCelvn+z%a(!w?=(9=bttxjgy=y5X43wPpfT59s<aM9#69?^xc{b=#9Ke?30tH|3DJH#5E_KJ4B=2G=<uUSk$v-Ugw(Mk>;eXb0wOA2^fo_pXmOjWFv6tatN~YR?FoTD)cf^s5h>rqL)ZmMB21h5p-@0;V*J(<fDRkxu-0CYoLOPFPvdm6jT95m;w?emYXCiZQLaTQL>^badsxsCd=9~kxowjN0yi7is(+`{!=OhZB*46fQ;^t_9aW5lTn@Dk@~!$hc#q#eGM)9xcM4HN?OjnIeN7(f0Op#Qq%etuJmW>ueOfg*9hLdW{)*{G-{$YhZpuPwf_fR(7HeWEry<A9ZN~YWl8TTo-%TKT3IM_CvTi^OWr}sGfD&Y|(J+wWUE$UMLP5VwFz_tS)5nA$$R(*q%Cww`hn&zsjos3`TTQnyee)U(g#~oYy$(xA&R)n1Vw^rXl$(Ow<k$dKXt9MERo^e8tT~LN)P95E=WKK%{(U>bh?;Q;7tM!`k2du${jhHfxqs%gqNeU!iM0p)Y@L&*t1zM)s3k?FIga{exx3uW0zDwxVseR-z#Ks&N$E00nH@Ez+k6d^0M>aV3g!i<tC&H&Jil<0C2KHI{g4ezi$aO*Y0jH55>&6PMm_B8+rhv_h1p10Ww07H#VfS2Kum^s7ZFyOx7#<V;xphjIT879xba`LHevPf{tvbEttkDts*@2_mhhueoRK1)tA;E82(U+Zg^{)~7n019YruSUk_N=TM=MLFi4<hUr;)iq=;^El;|G;DhE!#STWwh&zFxfhwbal3GrA2S8c>2m5|Ou^)oOj&p<*@mDbMN?Zz@W~jzd>NFD857l?soUbW79gyFlc`!Y*P9FfAorz^v3CE)k2MkJ3WT-<`c=Ytc?bGeafRY43Z^t0|xVk`54N03>({mk`no@?I4=;4?Rkx2S?YZ=ygV=G6pm5(C&0IoBMWlqJsJfoFt?x`?^~N4&H%6FU{U!MUx(Chq;PH&<HHW;a*WJjD4t!<M&wuTHiBiQ{`dg#mf8*r{TjQR5uX?jxgy&(S%OL9%q^j3i6)VYdk!iByS54FlT5d6P&X0zJEI0JN;y2Hk79DB{CCz;*(tk78TU{|UNZOw?*9_SE#G?rmpyL<1CIgJ46;VnH`b&L$?_R(t|@KWbBVpn8m&xUfRbo*o7fA;60N$MEN__ap~tGIFN_0-u@z(cZxgVSsH<6LHFLCDkQ*d&-aPc5Xm|CA_pVMea1bk4Sg?C@_OnI7|p&QwI9u;cE3|F~B7(+lD2|UZv5*KA@VS;X`6vz0kmm94Du~+tk|>(A@~sLINWSh=|vTgsj*uKtgmh@g@+J<Bw#(UVHg>@m<f@WQoZ&HeWtk`7&IJAGIn@cgiN1&TI@Veo`0Y!uVBPh)iT6<kbUc*h!b3^u#X-|K~Bs-mSUD2}55!oI?nQR6H40CHcdl?UMqP=9V$$G^hY9QI(Fh@YteSYZ{_3OD`M5a0K%3u%$H*YLyx0%PE)W1mIYC&cnPcd*f}YGet4hkwIu|n-*fXosDyVS&U*Y&Iz%AjaX3t+1l`_n(+=@kd(y&tASt)>q+xH7^{KuTK@XuiJajN6;R4;AogE{Gf%swI9!*EZ=l3sFk}=^QAJ_fjsM0d%4{QoGpb$D7o|J|ypR>ovRoNSgEvK|wk>)F*BN<48uk{0fn1wE3F?k|faS>~b#pbKv<hO0a$P>QXp}v@sq7$<-DEDc7-af@2ZCw2tDphB_R<<a!WBpt5f3w<2!Szg&BvKg6ycUf3j9mVlFvdg7`{N5W-q=y0~Oq&f~l(npU^ckyp^|g{C^j38N(tF@NECaE)9HQfD2dPHR@ZoX+gnbFAI<=2#1pYu3o7mZzl_}#O)*_EYIYfJ(6@I+=JMlOX$bqMNT%Y)mdGV@TsE;p&LILUXpL|mw?{6!{a%X@z~Q_CCq3!+j3FBao(>Z;XoUv-C+YhxZCzgNX{&IAq5E)*x&+O8@dyo`Y`=JB4e$z6;NIFzzS0l;DXF$OAIIr1Vr@8)lns>L9M)2HR!@K+K8M6#~-qyA*25P)ec8#%B=zka5hV{G7X3kUKc(ME}=#Pp9PQysZdzv6a>pQk-iTpD7FfAT2T<(G+}Hor9NG)MnXdwH};52aN<xz$vfHtp{|KG$!p+LXF82*2u;Ao7rc+d**DI29vq5_C{Bpz!l_PouxQ6e32s;=X>vpgqHPdsRERXs$g>39Dnn~~Cm%#IhYA`3hITRX=A*Xffq3HKZtSQ@bnj4?^PBz06e)fo%ks6xcCT&@p8e)GlRW|WpeWM1$~bmR#Ky)6R>0VxgE1pA5|J0Gw4wqEmK`VoIdSJQU(5BaC!@lTrOpkkB1c0&UDG_aVi7*w6hkV@DDVt)a<JQMYlIpA5+05E`N61h$TS^_uJ|2ubL(NS)a1FS2?Pm(;J7{99=1ysEwl<wxRz8uBbVETkQX<_T*K8dkWz@WB0?q%c(aLCL{x>vkl|b7K8bcy*9S3kWt0GX$GjVhW2?3J6WIXFvknizbqey0A&vWG&Ya_Tbmp;zP%8AXvZTrpBtJ^|1DYw5;HH4}hu7~7n-FfQkpxx=_zVhRj7qhSp#<s$*@c(+2P5opOcMq*O1AgOb;_{o`paY5ItJw(ii|;N$Qd5!g>uy=V#k6W!_Z^;1n?FeDVlQG*gl@csp7={Cx#<aqBns<sJazGE~qSgQfnbW@&=N#!Ns6swYCE%0Usx!b<luWUdcC4p-|7yo#q1~pKFw(FyFJ#O#+_*ye3E}*t9t)!7%bdmb}N$v*}D9PnqM-zoo-odXMR4;XL%jTAfMZ-y{I2)`1-o0t-Qtsz;--ULseYEslKPgrtD?-@E<c8{xr)n*q6IPIg&d`5KkK6ks;@M;BsQ)eoa)JWBmsqQ5UgPxVDMk>@{~ZIni`kPymQ6E*w=&K0Hq89wWNqG*h?`iKPixZP+?`y@^ogsFTl2Uw=gjbLXxJff~O{bM(=^Zz7xVz-sc+^8~^l@j`{^HVi-f+ntD<l{Go<liW@E*VTJ)87lhtVghGl|&%8Yr^`V<1{bVV&0XMz@KV;8HE&OtPTY-x;Ou9-ZUK}M??o?_Q+?XSEW%G5U3LfcC?a?<Q_aU7^j3}otmPWx?sdy2>Q=7QDjn0M)$?EYaaTmr6K;pV%`<oiE=noJ_3dV0&T=DPx!p1kQ0)Y)O^3_&-T9l*?a|@%DA-8?S*xxlRN-=EF0H<sKEX*8>7R;xP<*0tfTb9w10ejYnwfM?oEdW_=4zkb_xiWm!HN!6AHAXZKLKSHGWjc&|=C97~u2iBFPjD!h%gOT`CB>m1771KZnV3pY{rd6_uXE#q+1Y!FDu9a!}bGdo~IzWTNK7bq~0qxpa3sf_LWg&W~*x5XvWE3yzHA0RHGNy}m+Jz4#1a79GD=1$?M=1Z4(1*su;RIQ>F^J!S^6wa~TW2~ZUTg3f-%5>EGhP^jbwX67P_gFzs*nX`Ut3$&md_p|xkXtupeOi$FNX#i{}lgVj8bcBQ8xy46+N~alFP`ely=1#<Ei8l`7wy;o8lh8J0rV<0SE|^VNhV~7fR?MK^2`+S)C1#-QCThh)(W^&7K>eZj!G*jnPlT}@9vlsV3&1@Tg8&WBqR^GZv^i_4ig3G5K8@=V2`?G3smZ%Hx{g;}D0>HGs}R^9d!2TBpJNshUsYVHXdoj5_sN7{w9&8Mv4jpE(bG5cxatJJYdW&7ln2E)hATVsOOTY<vo1WboVP|pAO=fenLftH*rRHFT_g`yV~PP0KWql{99TvdO9;^0pu9BjEa9B9!>BnF%5HnNo`&NMAl&hC5n-fwjR3(3?W9kgdxH-L6X}$le_lsM4Lq5di-hbToNU^Iro3az*@q#*JG^^7C<J_?zqlESaa>!AqAvXN`Ob1jpd1ZYLJUaocIH=^f53LY22rdO2nEE)`+mPJ&KJ>Y;)(+cGX=cpgZEL;Y)Md3SQ9V6#V8_wr~<x1Hmiec;H@AnD<t@ac)t5|oNrf#DJa(`@lvf-smRDa3x-MAlriK;s*;T*<GX=LF0)juW)#WlWj<N2TqIX4Y6&DnJ6mB?UN5C|v2MF_=1PEaG$j-!>%W#XJK;U4+<rVe;vSiqXGLSe%HwD6QlYN(ODBKPggj^ywm<l0!6Zo^*o95_LQ`!V>eEIDVqi%g8}~@CA7uJ6#ELcvsx2V<`H{(F#v(%Iraxs+n#%-4Blyc)Gr|Q6jz8y<S?tTONS}=Mm_P7Xdxb{kswUU00&OhAl4PQUUlb3E>+DE&Ag-vQ0V^pUBPQappGdi9#l~rp@EyiZYWHz5rVTPte97rClZz1KdMU{YP1m_Gh&(LQkp|<9bXwk=gG`1HC77sRW(Z2dY(KqK?YO42mHFA;8D>;nqj5*%kNW>Ls(k=JgQsyA6r)D*iiUW&&S&ga2voJ=6bjc^G(N7No&^NT@c2@gThsixiDG8zFJR)#TvHfb1B6+-|MZdt%|JQ-M|*G{3;~xMh1J-^X9>|75wkEulHjngNc(6~j_TVCvWyx+-b&<$=fIczuG17`4UW=wWZcS~`Pc~s653}i;e7oSp4u?G&w>TKnSCA*Fu4$y02xiDPV&nihxhtXj(;}^0qUqKh7HYg4}=2d>G;8BO}@A|RO#CnKKRc1JwdWAAR6v3Lv<;J0MOea->y!ml0LC;mf!n9ls<{s%ziNwZzw}l80lWd0mK{?39x%G4vgf`HlcRN6&Xvh>)z0S$@xiGSp`EvIw5i%+xq6s-TyAB+>pdjEQKteDe!byC2#tE@b=T<vWQT$)=$=kMHV8^R=cS+Rd+l`2PmMSB0jG|DBzdFS|qBTp2B-43^xjqZ5SVrTo%xAo@54@mbbh#K7e|H8AnCJdBO+!SDZ<ZbORx<5Kv&E5B&(!{g`?M{#F2eWdZ0LyAi?~6<ihj1QT&}Bh8!voX4cgqepDl$YO#ZRkz9T^wXiNwrqY8H_JrBSE7V`Z6K1H(m@k=*X;PK(4VlvJ&i#ia|OW)M)Fg6dEQDN=;&ZDeuEG~rqH|vf~PG@WYu3bLPH>vkdI1jOAcT%#D<vO!a#^$)Q429elX091#?oY<}+OZZ)hc-4Zk$GJ~nw<m=pb%`Uv33gi1N|*j8N>W%Eq`;mh-~OrtW}Gp$F2{cjCGpZ+c)ZSbJ3UA^({i89=va)rM=-Xks8w!xc}XZH3vBV8GdMf9oHqqMJ1YE<^c(d{M-za@K+Y^?x)AC%pt@!qPA%}83fwZQeHGf_z|CN)&Iz2Si5Y{CiwKN&M^NCs%BM`o?8Nt|Q%D)Hb@@xc%A&QJ6bv89Q^@XdsQZtNDgFh+$2>v3g5INZLC2>lNDE?T``QK^yl<MKimT^stjh&2#s%Oh2-ew0HcI5W>(YRZX*Al$UHB_45xQc)6q&*TT%-#ijz$V3%5FG$`E1Q=&biT4g(PaNBl&?M-L5z8C7c-`%S3AwW+rj$e29SkIBm}cY|4$PJSBr`ZVJ|^ot=gqQPY)An1)<pW6bN%|O*pUy7(XDC0^$;^bq*$Hss1O`PBkU7`>!s!f#->?9bU)76{)JK{q@EzS4IZr{LiJqD*gc6gv=B@isS+Tv-w26?TgC(6*>uA&@3`GS9}&f!(JI}_x!n~5$c2ugPXmC8+=kHPp-Fj4w+Pie9z~nb;{C5DHB~A<G@FRBP^bF=13AmI9IF4g|1baj|65$aapmGXIH(&jk)}jda$?v1Jlcr>;lBSO&curtV)nxR;SWO23HK^6L+_kJ7w5Wn(Yof-LXNWLV8zg_P_{~9{T`-VbE^U|H8{Sa#0P^xvtk%x0*HF-zi}y!#is=(N!vI$*h!guLcf7D9YhjX^SYvBS0j9!>4qWP>8`K@QmMtdimn?06qGz`0l1lgE2L#Q1w*4dekwx+mv<=WqDZm%eac12i$<M*Ze08HG7v(hlq6WkTQm{wRAW&t3L$-2OR(CqO2H}}9^`}J%xqwEcJkdBC<?V8nFZ=kAi*f^B+Av~WAU`o!duof_^Of>9dTJc=C8t=Dc2&h*0*ISD!M>JO2w|{y_a?m8A?jAYZ>L}yA9MCvvsCfk2<k{Ju7!i@(hq%(Tm<CL2hi@*usZQ{ELFN#=G!7=cyaIB=F$Pot7*e522t}(eCVUJhAE?=3y%n@9nRqMX`YfQVb9Ezq~!nvgWIaJfZ@p8-%XsWAZfs@#;6ETU_U;r`Qlyr0eu_gNRB#x3XPiVT^}OPDC1uv6FU`r`Ev{N`?nvXQVCzu?EKt$yM^H*E1(97&f(Q_+<uFCf%!ppMK<?QN<9L)QF2VYI(Kw5Oy^sDqp#V0H9<|WTOvP0s_mJakL@0xjZA7(pxQjq3Esj4~_-H!xXI{H1LaXf3YECQZ<D`ygNX?!yEwP#L5&H%kY{}pqSzbHSX96Zr6IsUT=WXGM6(Dw&(jsWX<F9)=3m4g~4g+_@>Z^?<wKp=r;rdZ|eQy#oq$wIfvMW`KS8HmUL)!auO>APzY8yT4+ND5(_FEW+lwG-MNN3PH7S`SWWLPhT^{31eNvY_LfWPMkB%g21IiZV;iau*kst&Pe8vOc{(aJv@tSnS^@jLPCJFGi#_Qiqe#W*KRk*f1LxRop=^~<IjKam-#FJC;YeU)wLy|*;5<gVPO6^hgPX(R9Z9iWbG0Y97Uwb=v;RsVh-V$da>xj%KGb>|aG0^`MMU!~xrx~hBFpx#2fQsKF>xTk>vq3oADbvoCv(v({0eTYH`kX{g_)YXT4(uf7*NuBt>I`5pz(i4Vv#{H)$f}&pU3*s7VN>hn(eas!%sYczR*C8=Kk<FK46Jp)sl*=BSQ<fN3m?*OMv)S)dj)H?{^k-d*Ol3tjZZKwKR`54$3Zq3gQzeA^H8S<C|o7{?lLbKM)JzbVR!kmi=rFR`YjH290-F{gvY_mKZ?G_y3AF;XMriNala=MV^IPSpiU}>8R3Ng~lebXQ)=z*>4M@s8-x7J=7{Ra#4iq`x8)tO@xaWxDWuxT;lgA$1lur!^?Wn<BQ5&rI5WcOy`CJ&A@YMbenob2w&Ci3A~nuQ9*zOwY5P^9aoX+VzF>zH<sZ^0GqSzvn6%QH&Wh#9LFr}N_DF5t-A1EMj=?B%K8{={Q0Gz5NJ)H4cK$x=eGpA3CnYBr9Qu?+Hc_<z-XbVH-nr!AFY{jJ8UC&l-wJ3IE(_sNapxuU-oEFcy*+SE}!2uCMj8^7%LQ&4J#%9_qdMJf?B9Z;c;;3c)t!33Uhv-HLv4DjnjOeSAcLiHUGg)h)mJ!j%!KFhgybuF&sHYfY(sIEugwW2Z2$n^ITp}Z2_7Chms-_rCU{lHkMF3V^Y#D;e}N#zJ~<agZqA7o&}a3lBvo>lTZIBiHnAe{U(DQKVWD6oZ#B<HfP2=a*lW2TSBzgr5qe=>^L)9R!@o-X_+n32;)?BM0~2&oN-;jd9H{VKxc4Ql>%xa*<&R(li#`oOR?bdXrhHQhO&_$C!)^t0I;k6<SW*Y|8+kxz{=+c4t2_X{At{nG4uU~pJnH5xk%s|2vaw$9=r*tn3c&!e-ofM=ZWa2)pdKN_&1h=MtvtpW35SXgj-o>%t!8i^D}|}=c43AsID^pfx3CaLalKImZs{9rp-{H&;(}BVi!_cxoT#`F9_cfds`iq=2!ut$S+6aUsK1@krkWoR_vHq^<3zN4x3U-+Bd%&n_zZONg&U+WLAzee-qe3t@%&(;emb>fehVAZcW2c6dEV;*3HA2qA|wSl$to<1M1OR(aUOHY1{HQQZ6Ga*)|0L{F{)}1Jq%Oqn;4~ciD(fT^2CQcVwZ!4-6#mQcxu~e{%j*Xtl+jQNRnDJNM;Nj%#eVTz@0Z4I*GANNk6n7SiyquznW5^uef{GAZ+0K`o?C{VJ9V1nwAmpeI?dU`RS$@&aDQKs+EbTLmBCUlg_cg`OjT;<*wrOK}FKw^HV#iHwK92wb`|=9^BG(;ZA8qS}v*G2)~vy_q73_;=U?)J|~0n8U#&%p2?qpIsbs2S~NEd1)|uH}dL`#*=g!BqcW6JP9JG42bL=8?362x2>RW?}Dll)@&Dyz-m!vF1h${+;S~0S7Z_VD*OW6{18j$C1M5i&e&~Gjc5gh5FceO4+z9pce#y0q{}GO1j~}3T9S^S-v!!2F+>oi4ExTizc$_PB)EO)u!ht_<Nm!$l%Fl!NSUYlLJh(_@N?>gDjH|%Dh;xK+~ZPAJ(JL#vdDr@Rq4TyjVi8rp<h((DX?ImRGyHYs}N=BiLnmD;TBrYotdL4HmgLY<t=D{3llu=JEGLcS>$Ej3hz;`f==!#7Gt!3(3%0O>>CnB&_*7j?WF^Hvp7muxS1og`qiUj8KeV_!D||(KP_l(0n*;ri-;KE7KA86OZAQl4(|ttjDxk1&veg|2%xZLtg;pmja9(?b7_9LUYs={`B`m3Dtxk&ea$RlEXe4j=nbJkV+kXIj+7e$Yf8TaOxh<e|94paiRc@?U0S>D6#O}iP7)3&qzl<-ug)#Dppt=y7-kb)w{fM{;V*UzP+a(6C`C$g3oZq#Hnk7SHv1_cSK?L&V*f#p>x_IhUIMx1f-}G(@111`L9n?{XjABK_MNa@3h3mDVnZwt;4BQ{<?9;vj>d{1a|LlD<s6P^o^_g&)q2EmE57*-%us-of`d~&9-Ri%P!96{xlA;GlBjnZ^h=z>frMn>4J4w5UD|xq=9XpwmyV|>5I#USzvnuI%;xYqzG?`A0St}gx$=MCOHeh(Op1}I5y{Pt!t~n@WX;HhQ8B?n8yEp7cc2UH)zc&NsX3a!|2AB7(W)i+L~9{<wJ|)*HL~m5?}6(m2C8S4Ae0X<lg%$x%m)oI6$~Ol&<SHKb(U_oEpQuO$nuUK9q8}8@~}g-STWcim+RNykZM#eRqF%4LS{Sc-gi(Lonnoz2AT;Bt?5$ouASlmcY7_rErZN!)aXm|{*lxrK*nYR_;nuruQmObZe*jHX(?n!704+r23OvFMlWIjaQ`|<o>UP{m%Q(Vo5dq6B$}>kdo?a=X@ARbnOd<c%#;@f(~}zfgRN!#*8ZT}@2MRiR>Gf-L_9bThS7&TFI;u$6uIL#P>raz@PgZijA=l5iFII%OkYILy0klL%fOB5lK(fr(QOc5@xPnIlgybg8efi;hp0JX$dtp^NUWpa3mOWMzT=M={5<uovmu8hAI%9Y;`Fp>xpvxmhRGEEo%@`au7gJtFJ6EI62V?Cccl&r9cQQG1$r@wDbkoa-fT>5XrQpR6qZGf2c-(x7v?Z!?bguP&w*jTK)Eldm%Je};?^%-VpWPu%Tg*jh#y85Gd+zl&GByphv&{1LbROZQPU$Xk|O|SX5l4o{k^l4Z(*LSPPVdQK&f&iFC$o7?J$4uYnLp3Znz=tG`FxFPU(0&vgzJwsL;qrRWn`*vC~!Al*>hL#x6b^KYk#l$LO$_?kkj1mw!8lwvNKp+1Rs&1YuDGb8v4~EML`huyVPi54bKD6CfnJB|o|YbO*wl5o!aFD+N`(c@n-4fZX6_(D=v?Ce}@?u1#zujhI)0!kAD8A+=cZ88`v0RpU<x4v(HC0z}Lp7KH2v-U)L?e#@yJmPGvvQ(@+!M{7r#0}&8rD$tQ5{0>%Y!=nrg33f1aQfC+SQK8X{6{ERP{k4nJKwRf#a6dY79ff7MO<@`emyv^TaP`F%wqExGp3;#gp^gyD!-9*auyXT3cY+o8sX=7{uf)-PK+oklv?%QvkLnUL``O!psgAS`YAYmQEHMS8Z>Us9&K1i^b!4^Sz)zqs9)vDj4Qc9S0f2Rc@Dm`o66umLA*O<&4|9|(fCUB+4A4-R{p^M%zYGMR2ZA5|4?$f@x9ESM2Ht4^s0-a%ta-(taeT82{CX(8RNfl5B{Z3=Ifubs2s5{Xhd}H10xU~gW&=>J{cL)qrX}m^%<lDdQ&nFJ7vx)F@-wqQ3-%jC^V?k-iiab@`7`5h<9OL<clLbH*!y>H#?7Bx1||l*grUw8wOQLWGpW_Fd8@T^^H1(-_}f0RE_p%Auz>U$)VQNc^<tYV!*S|8^W^pRX`>a_TiycFDB(*05ZuMLPvM2Pkkngg0Ln=pJG>Fw{Z;x{MZY_K_J6BCJv2UtF!`z2?a|E}i&@Oiwha6}SyI8%5DmQoFJi;f5uOf|B;-UKpY!jb0xDz<cz^aF)z~oHJi`XnKwEU>WQ6V4<&$8X*D3E%H7cCPD!$L_?K;{5-0A@<RgZSnB3|=RP5yjJjsM!|6k!@C0}c6{hyIW7SCg`UuS(1AjVhX!1(*V_*~iyAR2)y*M}k%A8H@r4Sm@NWy>C{+LY(5o*_f)sv(4Y4vuEYNA0kV-DG&>f%Jp*VBugaDmQ0|OMo>iDjLxaD=r-#i=?!8ApxcfjgA8yC#dWwV#RD|ZwrP!b%KY+n04cV5%j6ihEXyP&l$Ge-O&lW){x!0q4v8HpNfzl_WQ-)$k^NI1>gdj@hv$}$p%K1ow*0K}E*It&^+PO{F@E$vvZE}h!G@P+lmIYK=^Ouz-A^X6IdxHH<}{%1YcD`g_2hK%*@t&<9*Z2`opM%?1fR|*_<5mnAvasKA#67<nY)r}nDby;P^_Jd&WbImht6!0EwED*WgQ9Tz@_CMFlGS0LJK*j9VrPd-3(mm;4$;#iwff~V_tIXDQN_d^57}7@dxoByFi42q{<V}yT26~If}*FPI`^MP?B$kC*09%w=NMc)jn%ObVzLf0m$B&6+nP=`L-yD>NBT6Eeak{0ATV|;KhwQQuX4|-Pu`0)f~g$TsK{&v_>_)aZJ$gBwkMqApcOt;~USBS*rFnFyF9)+oEPDawqP^sxQ<%WI#!r>S=8yR}BOU!*ye=Ey%Wo{#nNx6vT%ckEWnL4+Q1=hKk2K?7`y5z34+g5oll#>7*knvVhQK=L;%fized(z2^-eMfWiUMgMo@+ka-Mx1zKd0TMIFw;sq|*EEWY`Uo?jJp}Dz?CkoQEuXRR8~fLTo~XJevQU`g350rvRvOti?Zcv4Po60@@Ob|Mii?T}eh@u60WD9Cs`j|X1-i0F4Ap=gQjw-JhxOiKPB)!X#h{%Bn23ct-<~pF@wNLS8Q()(EWXddI#u}I-_;4P%Q71wkv9v_rFb(*k7)0yu(_={aC(BTsR&69$6e3;Mhyb`qs`DpVpZ`JrA47FmtFRdw-)#4`Ls9a9bwpf*OAoM=PRT#q}V4dSO5G56$$+a=G9v%y^~2K*xVB5gHhOpnp|0oBQ+wlUj2J~eluwgVcJDQWb2MXk*je|D$YviKbqnAzJOT7c_b6UL{m1m37U}HnYaMksqhJEb05~Fb{N7!MrU8vd{pEgGgyDeA-spBM=;?xBTk12%sK=ELDZ-wNdbhzTZ@XbX{pD&6xi7|>gLYC6?S+Y{Tg*L^@FDQviqpTQ+CSytSo^8WV$IJg`Zdg=gD48uzj<rn9DcC{qHZ68D7kJ=?=n5r}j?1?DUF$7qsQ$Tpf9R0azZ>qv9i4GwPF|z41^iUZ5jGH}B4cbL-f^Ok@<fjvkm#sf0S=J)+3^r*i>f!<-w5AXq9c@aO-$brHD)dX+PDbE#2Ks?x$n06^BS92fPhm~xK5UDJ&tlnb)@$b5+Q4er&bqJ;68fcxoS_DJ9GzP&A_QK$7g)+bc;^(T@#`-Yzv)Na{ewbVaCxM#HMd+IcEz^gzM>qk8IkpSLKh}3x#rptgm3O27QXf&X;fOix+-=K~g&Qn^UV|&EMY0)cin8JwG>s&Wmmgc%_rpDarh1W*+=#al$21S}G3qz**&P^Phn_LFb16XN+1Q1a@rmmqL;x^c<QvgTT?DSG?4HhqYucJ*Q<eCn62prXN+|T(b+|8L_+>TaSd5cW{p=|M{R_NxvW}QuYy@lj)I4!P#hi){4?T^XwIN=A#hm-_<mJOTa9~9Yu%S>1uJ0g0F#~xH;m7LXZh(xr?^QCxOokEKzDT5GYDPxAAXwn2J4>ae`15!$v(ew3!6`b&yxEUXf=&9x`JzFX47N3q3feTODrnkDy;p9Y&VU<JH-a|v+5>c#apkt}~=3#3~{dnqvjTl`^Qm-5=ybmk5L1tCrpcF5b5VOGwI#L>-R9dmxu2EoNoH!|Y*dt=$OFYdz0HOwFyaC0XQ<<y_|J8EJ-Oy&GgEKO*5VGnqL4+s+$C*g8=xh6JwW!D#Yb*sQ(44xL&L2(+1PM|S?1l15?U?l+sQ|d8;4$jLPYDbvOv7SzPq2e28ncCq+p%+@W^H_yK(V3DIS!Lt)_i7W)@g!C_6ATt1w|QRxo0i?4)W4*;7l68S-uCk5r?S9i^6ftnv`D-_zL5*C=TyBuQ3@0OLidrGzp$ymL`y*(by#DAGB7;;=MT>3>&P<cE3m?UWLa-Auj=kaY^Q*)vUKRHYrkg5$N?$kM+G%tX?3BM?p0KdM`=t0mOiaBq=b{z3O@<Nsu&+ZbSbWTq<*I-rGY#S`LV*n2_p*#qi3TwfbQcfASN>n|S60;p%BoS?z$?GVIqSNpg>uQ+1;Cf{>~gQpy+77BYAoV+1(R)fmtXj+PScQBO|FY3()SIZK|$aTqs?LieZ(O1)LUr351LU7LwtitCs8z?7Z~ZI@{2`0ohB7VKh=#V4o?*1{P}jDk0s{sM(Ntwr(yRzG8u(GL_v+yi?Tn+)HZ7H4pi72H-8AWmYSqLz~_yF7i$YQGso(Lb*njDS9K=tu}_siRa<u{@W$;9EuR!H6h~p894*VM*PL_7uV)nSW*UWn!loOGhs{^OkOFnN7Mv3Ao)5ssSQ1HpOM-CqEBDEiPi8L%bUf{ne61LIv!{t4SGgjjunp^Q#B?zzAC4Ql!qwhgJ@1DAn&(WRn`xjYBGsHM*6h6mh48k;Sui`W4kkLQ%VgDGyu-^1T*2^aZe6vVxdc*sqB+SbaiajmJar6g)#-?&3=fw_lC?nEr|c@{9m*Rxd*Sw0T<#&;YCgWO>SM=YvJ9LznwSZmyRC4x6N{;RT5bi=D8L9$(Cp=sT3yPS24o0*lF;R=Y|YHe5UxmJd5*6EgRyddTGsox)Mc1=8RYpMI}o6`g9N^e%~ebxy6^)<srwLfQVkr2)+M`yo^;D0hRVc_34-%**GXr$~kf5}Q+iULEyV@4_RcN?%?k^r{9faL6u_+s=a@EYzR60jg%ar@P6TPZIgeK1KQTQ_+9j0NixXJ;S#%s<czZRPDx{zFT4Z(*uTi!~{v+jarm(4u5!5K@$p7(k37>+bumqW)Qpo4<HJ-2yW2m*x+>UafN7sFWKH`R+!C9h$@oMEN#*1(Z{QageoHH4knB2_ys^%l0}eNziokUe{`{fd&Wjv$6jD}K^Y%RIp>ol0HU&C<b7r_i6KFW3*PFUY=!YR-4jVIa5!F&_sg{~K1|kPJ?b9erjWmAg3T#}Y$c~1Pg7@Z=Sd;=L1vn8nBxEprZws#Po;5YHE;*4e}v}?X6MKPUnB%dpe_Qm=lJ%*usKjusk4lpCFaPh1jro-0{y7GAYx7cETXAQs}ZI^QQ|0%s@b{TxSv31#E?7itpX|!L3Ckeq82CaSR<E`g=;w5s%2MoM5Ea4=KO6IANtRGeWOuykKH<|ta;&EAoeYQJjBRcR)_8UO*BgA3ByNYA>_|fG$W9z-Co|ddZ)W2OH`ZP<+e;gFkzvL2MI?<HO{95_^2~{Vw~~lpJUJq<Z)+2P2%V{L>$r7?PPRuq%o?0hW$1SMYUrzrHCSnWZnezZm|tlc}<GvwRkC&<{2lI&?%DIu{8Aw1FZRf(bJgXIb3CPWHyou`H^Y^Y;F29R>E<&5)0spPaIHehy)-81iTE<|E=MHv_TFlG0#Dg>-%y#?5Zx?wg`ixKacloT0Wkue(wM~+!#iq6D+6~sU8eSvF(jjKc_v1o)^SEvD3_>{!`PvOx!}?U#|wio%!lTT~HqghC;Sm|9&Wm6sBXoc%$jbj%?e*I&>Fji-TjjdRpz`S&*?>eU^7UMpqbC4*OO{JeG_Mu2NtLJ@p0*7<ObaqhEurLO8H3Om5u51jQj1>R|;{rV9OE9%65my5*&78~SK;2Rn<*GZD<3mXSo-cTTcFGr=Tim!xhy-$AB+*(If0$7xYHF2Mk0A~W8BefQ8~NBZ^1PR<%<OHtOrBoWEY?&X%58IB+R8i08%Nn9b-ks*a;c&CuYLhTlcEDmqOSWKLf4vWpUEP}-W{L@#w!<8^ZGuwu;X$3Le%JGdI$XfG|khU5psrA~de)G5tAo?%L4G|l(Taa{YKU(}lQP*EL{s9b~$J5jZnJha`FH%iadvoQr{<SV$a@XRyJbsb@giKvXn*6GA%N8J-bXg{j_#C-07oidNiymZYrdZc=FPEQ@MOG(>^qE$Z2j&uNT|>M&ufUKv5!(1zl55l)9>9-r+S9PRg_=j_HR@I;x?mQ|R~A7X#o`f~i|P$FLbRcS5!;oJ&g*Z!6t1OH0qpXpU#P2$E%j5Zu28(5x%CLJ>>MX9F}SOx8G+@0ym>R1db?B));XsT(e<2oWnAe~?a|Npc%=++n5d}R=pQ<a3MMQS_X>{X&KtHHKo=HR{6EH9;iRPtHw17#2Pa-5J1HlMLng(Zo@8LXgoMjkAqMm64&2>eC?Jq{P>1j{q7+nJ&PPf?+Eq^H$g`2xDV6C?0(^ACiw@&YSx0edk)1ktu$NQ3$VMO|e#e1go#)H&qDZ`6*W^-)ETXe?h-zLFA(CgBFG-CJfxduAgk(ZeTc$Kq*Xjg4KC*s0VV|4T-jUmIkkb3yEK`5wL3LyXWe)CRGdr}a!%``7JSqp{q_w8#IA|lEcE+_fxf{?iRnWHD3F0I<s(t~wdeA*ScSXE9p5`d>7+Qitw!WgRRWQ}Er9cj+)~j{op*<B&F_X|4&VL&r#tUf*dt_b)B3=kwL@lYf;fJ4)u8{@lZDh@oh;`jY9`>YagI52`0fvkbFN2TQ%OGvC9J!4`G*Pel<%YX8;FExK_^VKD@1v*2T9gTc?NGu=NV6XJw(Sp3#gBf^>|4!5efUPh>Ol288f9mOY`@;<;H6+Oa$Gsw_e{DO$-`ko25gdLB7~wYie$*Mp$M$rgOx3a;|nGxHU0JqBAIHD@tA~^fk}ILhx*A%$8ZV>+R0;?AVy3xapn((vAhlHB9jQ{DCOpC#XWWE53Au3X(Pr>=EB3t_4zE7UL54V-l9aqueR$g>LF4q91rB^&~3eAi?mUO1HYhM`-eNT$O5s~>Xt7qnlpCYQ-$t|($rL#c3MgRks2j}zDTDb%wOJ>&pJviUaKz*Fmp82VH+_YV%<+698?X1X8B>FD<Ui)lj9$*`~B!T+V)?D&c!i-(c&HfoN&W-Xp!u_!j>7Lg-OPI2nv+gtkXYUsXt(<p>!gQn$^+8|7wZECkS(`_~%fCw-a{5Rs+M+P4S09K`m0*@qOI~Yj#l;Bvg4TC4>)X8FY~chz`$mefUs-htmkz)n>M|Bh^hJi#GkN;F0Qzu#wwDhQIhCPFzay7621qfw6{nRUc*2jVsOcayiRbydmN4HDU3+8IOguFUw7%<YS=I!7P)Ji!q8HRtgsSY^d)JZU`LAC-Ehk?(S>c|M~(X!|8;8mcex6oGOOYa$Q5(5xvEEcQdP=*kf-q!9|NXsU8!am(95M2CrQCqn3o4rt}(wG~EX|6Mp!*k)kDVz;6Xil5o@a4Qq|gaU=o>{LnSTqf|-e*N07IP8m3bc#<nw=-B2i746cl-tKLqrHNYUH7Ad^PwS7tIAbPkYdb}$nRgfzohme<hrPFr$0-F@7-2rDT7)HQQES|A6Vn<Lpc~t;vD5@pjtGZAiP&!`n35#_P-VpTPzK6GV}owJY#67)B0YS;I61)g4_)O}#<aX=A8R3M`Nn9aFe*A0ubxR+RP&@`klJ424vrDuwEM-NmwDm&QkzqvWpXyB*x0Q;9p0V67hk<=ndp4;(-$N1W8LfsJIID{VV!j~VfR9qISM*Z{32C#A-$J@Hbgs5M5+wAa%OxDdDG{-8_zUsqaahSvdE(ire0c4d^^HYWCj^b9idhy{u5xE?`tV{^Zg*j|I*bdQLhm}93kGMVigz(hL6fIYcB@O#K5P5LIp`Aj$CTF91<r+;xM~$Z*vu<hdG#8SAkiJJ=Nz}!2EYpeJQfZsz$u4i;%UjuiLa?;D!zt00qD(u^<K?adKBz3pu*t0txGQe8x}%tl1%))UuyP%mXK4j8d#2bd;pn+9iH-<jD`u2$d9yA}R~gho_NSjB0Jdy2<6kgc5Cu{FpN=m0cIcRv8ryMt})|r)-FypGVt`<v!s!Mn8%ElEK1rM~`&PkCaka4Q3BF8?*wy!pcRZ1N*0xeo^Mb67$(%r#JD$>`!AQln*DIEHxEAW3}inndPb}OE`|kzH*XnW`VCzL|I&f1NMy$HLsY{RwFt*U|mZl<qOVNfKN#FMII-(>rs%!?4!~Ld_P5s!*v~nD>KC{ujzsq__J@n$|J;G9G^Mi+`JGA9{B?G^r^$h3L~x}{0*~(?j~}>ICx#lVZx|tqDmN^VTNJ-7*DS`itfw>!@~SFfz%!Pti{Fiot}k-^S0tXFMi$AHhjiRVW=fU`;{sr!xT{xZYF}Wjx~QV{>w@};G~^{8Yl&s)t08VbbckH%GA9S;b7yh+6%I)-2`NbHkjJ71MM%#WL#7)<oWI^8T3Op2uxzE$tQU$p}GjF300}#3LEOZN{I8~7+k!8kV+xI>RECyUbk^RgU)A5AVk3$E(kVnieOf+YV~mw>dOgcad0`D*>>y!&54pLZEkR#X*U<$>VhcQDG4BZZU9^^IpQzkHZ^Qb_V9ENS@^oPv7vvj7|Y^&bz-n8iE(SAW1-?*9${E46RiNG7$XT_JQ?4>5TDOtxYsBSv?4=AGghp#VHYo1YBdr#iMm7ZA-IBN2g~bOC1ISIWVEgA7B};&K)9xcYkiM0T^R|v8OEdIigv<a!f(`yKaB8z)0|q1nH^?gB-lhR890tkY@xi}T34#i(hvR1FoyN~frVPZRN)1v`*}F!G9&>O(W_4qs~P!pO66L)!KU?*JFE<?No+bhOrgVlJ2Q_p<BBc&NsELPVLQ{!XFia)vpy`oqO8HkKDbd^qaF->i=^=lFd@wmy~2d24tmW`2&}=HgP^>^1kOrqWI6}KMMg2A<(Eb5c?Nn28;)qVrwMA@T6WGP4_8D<;HE6Hhmgn+4O#YOjH60uhaKShz%lwLs_HBa$3ST<p<V<HlH^EpE%|+%$>Jt}Qk6Z9e%agPS#-|<&=%Oe9O_by+_-+K`1mq{33oYFjRHl>bmNpm)}X?zYCz34Zv-fS&XK6%W=?(l_b}_w6eeUFJW6odBR!`2-drgs@hGmYKepF^A9x;uDc=$U9<evvKu>S8DO%@mCMJn3NXWnYL4h{b6J|~{e=u%3WyxiB26QMqbt1S&6pZJ#QUf@^eu4f1h&p`S;6Ff`RUCt?P%H>_wo+t%fTCV+IoknuQ6}ka`YQNOH}qH0V7;W0^2-qPtI<ZMB*rnFAtqwzLJ@S&1{*}Rh&oWcph^o4oH12nj$ijg6XH4wQ`9NH(98s}fX6rkW*8Q48`=BKoK6X1z>2yjHVRy$@RJ|5+8`_E96z;B0!og#1rA3JbE8y&_NBeLJ;48hS#Bx<L`4)2^z81z(hcMP{)`ZB=HIqRK`cWc!h{wXvgs;%Q@*Y4w+ejrx*v3TZ;vW;`c&K2Ae<FtChc&Usw@S2G2m;n|F@cyw=7;XrzDX<LV_Oijf}yJ^e$rE&MRtF+HM}nyF-@1!$b^6Uu{R+qkv{?zC7S3u#bE%$nc|rW<U>TJ+%RIZuef4zbXDARUGCn!2L;P(-zymFI@-Vt?bQq2&H>WkWQXs4l5Q`%#H&D3IdX%OvzD2YwYU3iA!^VC$}vF^61pU^zBo<(txmBhv|H5$@m$B2B{paiQ72{Hu=Ril&7?Li6LS-*Wfe>j-*u~noTIlLXF6OQN-HXxfM6F0GU~lQmG}qvka!P$_@ODsMb;rMRRa9tOKt_OD!Z~Vw5Q7Qt^Qp>Mt8F<NGGDjmw%4#(r7202o52ZBq(BG6U7J@o2^}z7v-;;za~#JfMe@(3VN@j7iy~G#ODe?g%A~nG?U~nN<Z^uaJuh1=op-1;~mFt8`#$q{38$y*|mU-;8*2rH3qVM%a*Rza@Ki$YYvS7K|N88=e_?f&@8^H;)@-F2)h;om&crFPAC?+NTzHw}#aos0LDdxWriJO?Uhx+OIux+?=xnX@mt1*kW2~UP4j|-$_#rPdU&ZI~V!MI9Bgv@nrw#Cl4zYwEKqvO^Z5Lrq9PD72g1+_J*--g&GzO-t1ncS$!1xKj4vwoy<YiQ`l=rwFDZnSbT1;-y8qu9sSOZ{Y0?8cAFnDuNgBSFbntUNm|-LTcuMHoVoh4o#D2*D~9<1Ksq@#O^Gp|9$oR*?r>m!o3}!Sq~a5ma|5gJemJf=K4RW+4w9NGMWpbYiK-H;^mV(zvh7n^aCY84ReSA`of&Ps+};s(VQCAT?lp-af`+O^s90=QlOYK;4filui5piBo<OO{nXapCot*LBXF;xyH}aVOEmkn!oGU}^1`2Z?#5d?;*;n#sA@QIMVJCpF_R&VtJb-6F>^ZBXhj;MB@;y@bX$0<gf?q9V9y4SM;uC{UNUmOx)AS<2H!tUS8AMl2`-BifcZXPB3n{4zd>9KNFIuNo55G}M_KPB{?kTRgSr7asip-_v7%e>p=_h^WC=s73Yil1?z)GgjQz_8ec1AB`U;xc70#)SE)qMT$A<5obz0S*tBt{<NQSNKO;q)09{~3!8N^Eld94cLovDVXO7^OEbr|_u0zNNsnWgWrB6~G4-M$!!lG<>#0@_IS(F<4IIa|$BuXhU$x<NG_`v0czzly*y)A{wgizUS*yYg&PaT(R#u17leWBcT_%N8_0^V?RoA?6C?Ag{;~;=&$;%b~f2*DtohcrdV1~YL~?=dbc^Wgp_70`H*C3WJs%Us<DXz7JtN%QXiVI;?b8DiR4g09tAQnD>5x=0Kaz3<??UrLmf2l(AhP0ex8?6AfL0_>EzdEs^6$87L2(_k4oMjxz~0a16(-gS#0V_^)|qVB4ddj^hx%N>g_2nFYqvP<V&0^8Vj&Z>fQcPbU<lE=Ry+KPDD6>U;c4B@V|l+)QhK%oC-a3d;y^H9~nukSg1>8m0HoP9LGwgsQI*54^5<#Xi=D}+0xIx$&Txb9B}LzbaUV;Td1#*rz78VN#dyHYcchH!tOGa2{4N-R7voLU*;XkZ8~mo7v+TFvPjXQ#;<RrK)m<LdcQU&5!ay#nu81hWNWq_tp-Pm-tOTvql}3?Lj$Fb9_kkujhorYpKKQ^2b@E^tcY$Jyybi9I{uJ<6}CdW?Y$n3S1Z`C6U7Zqxp@Tl={EjPjVQ+Jp-D>2c6x)poK?xXR4`P^?HR0!QGY?}v@VZc+Ji^{j&w491qZ6eOv#S=z2q|2YyYSP9g7!74OXzyx0)uzSDZ2r>g3F-msU|o`QxEt6}9@9(_(>)T1HZZ2)rk`!7nmeLMj$}rnv3LHeA-Nmt<_5R<3qy0f4%8imMg&@8jSwOCBYXGkf>KFhB@>K<6+ED~}Y_-aw(c$H`hr9dAApfITQA4JKIpPn{;T!kV^;M>C=M=hDk)N+i-{oQl*hj?Pe~)*T`(uyolFH6IBe#3ZK2^{!4ool%#zJ;uOp7z-rOM0RFTqnf}dB6Y%i%e$XG0pZTvrJZ~aE61OO6JN_CEI;ANtp%sSA`vyq6}4jOK_}&2hN48~3`&R;r*k?$1kX+?J(ezjd?9?&g@f2bWc^cqyYmdRw%8Wx%QYIQieC3vG0GrYrFOu#cE>ZZ8t2t)JTJ4~h6T2ujkay^1v24=@1WX>_4#dTlA~Whuf)ZB3VcspZtbaf1v6oh1&hOJZ?8HsB>2&hgfbgnfMG)m0GEKX$q9><CGvW)>BwqI)!P}Iu(VWgo*)S3(0!H5fM9&rSumyUbS$9_Q<LN#0*`8)?T;EAf|m?ru>y5NzbO|?m>7nqm*hyfnJ_w1e0>wMV?2^l?3H8-Y%`y%S51&YPY!{85au2jpz_^q6zFdx!$bOCt<~^P$<K>X@l^kI5zABYJT6mMAT`T&C|QwjPb^Q08-ui{1Q4l+PQ%Uw4Q6|z1N<e#VH0u13wDUhic-)2CyaC1tsC^N=eS`eX6Uq!e~73MS$PdRzOFBMm$*S_;fv|TnYX}g*p+MRH*R<YkchO@P$@)VSvnJ<%SV?&+MNgh>1kxoqR$-M8WuzUNal(w_qfb8(4jle_r}ocB6y`citVIG>xKJ*pye!W@xbb>1b_Jwwq`rgkJ;SgA}D%jv+<d4;Cl*0;M+iu6&KM#s{a;Clklq-Soj`5sRUq#2a5LX)7HCtKs=9X7|6R5xc>Amz#I=S_@jW#FGoiWp$v2_tFzZAh705#M2Vryu@;q*PoydM>F@Q5w*vO)sxE}UR9=`CTFd?>?OZJXAL>17Hd6*tGdDt1KnRQd4}~g-YQ9wd+|6f(u=;x4<fM2hm0Azst{zo+Ub$3(*ZHMpMYdVwA`k)f;mShDU<PWseRhBUln|`2wI*KecdCE^Im^f*az!v1AIeQL%1kKm7v)6Vp|ZIF8aBnIVvH`Wjs&n^im2tkgA$Nz;M|>YOLj0XE|P6R&4w0A&WIK#Io51$w@b#pYwAD{QNzv3Uks=y276`Da@ga;7}yKkO;4v6R<J*P`zG9TZ6pxnI#hlM_v4PmB3Oy|j%FukGAcRJp?HqGt}l>U3LXmp0O5bg&J$nPn(3|Cf4>>!x@xEgL?haW5_7rvL8}cU>7L00+gouMPyn00JDRffD1kY{|9-mH(DYrI$fWRqMi8-=*7s`+RCQyxhg-{wnY6*h?e6u6jq&Vgcmic2rKnE%;$-26+X_G}D}Bi^ZYl!-ji?b_qD~+(+Y|qpOwePAdkJ{0kl*%l^Z}u55Z%Uh5pkbMGv9~erarHZI9$(HA9%G9*_<CFE@H-t6E1FZ{&ct`;ykVnPzXCz58hj4n`FzI!^Zg1Uqw<gZ!T&M&&ml0nRAwX%CR2_fc=?i1Ck)AAT+)awnJ?spT-=CfEiTzw57E9#QK@_`4KzMxPIC37>p}o76=YOzl1Egig7cm<*Z{b1*4>UbZ&ANQ3D9?!+v<t6^mrzzX<?Lif5faZ^>VDYYVT%OSvZ*V^VT?v_z4AF8UGu;}J$7bb?GkkXZedQK<f(Y8U8qvuBR}!g7Jyb)(t_eL!QA;>U}}ShIsY)Nyaopt?+&29|<5pN?cXCN+&$Eo>-F>h%9ci5UJ%2xN%8p-r8Js~Vc%Srv%K?4Y!De)bhTHXMUI<N?6D@=v_m+&;3Tfd7>AlNzd0!&WSk3`~e(xAiUQb=2{DG(?#kyN7}FT;N3}bq=M_nOLQ8cxN^-Zr%tI13=)MI5dvQW&&<RnqDlr;Jk@6k3dsDx&gm&P<kHeLM7^5M@J=LKx^4fm*FBl=s_KpL!BN?$qW|53npc`RF3axxWrU>B^@l~qTM}<G}6%9-pZX-oa*WIE(r`Th2eaL5xfMctIfSa!l~$n2?DyR#dKn?YSEnT?t#<mzz}`8=3UT6F1;9>df6cT*&f7X;2vEaD}SRU!<;DZcZ5bzsNsoqeg|#yGXJ@>)_BES7`@BCS!S;)f*c_tz**NG38EHEo7osh2b!y6lmXcffgfG8%V`btzss8<LuC;Rnvzxya!!4~<8*2ZE{85PVt~%^?ZQ32RNJd5w&p5!sd!$J1e}%+lXJGy(!3$^(0$RNsJ27<ROkDC?0DnP`EFl5v?2!#1raG`ytFjB=C*?};nyx8%Y42z?EKylw|;|lwMz>}(=HLdF51Od<q&y-FKVZ~NHFYk5C?)emC2lSNtkB#g|KwRPCZX*$S3_eupy@+R3ucXbN|Yvk5wHK&&j#Kn=e&WY^T~>jD_1OJ<v_erbssiPY%lTo=-EXL(wxC5z&H`+nK<<;(3WmOIcGBE0PYfm(jrM4@0}GNnzlARiU9W{mHq#y97Vp5*`?&^<s(}y)k0EmIjs2^(3>5eiZt0xWfyaf1x)zDyLzS+9#Fl3Pyg@QQusm7Z{P%v4s)x8awL3!0sp*#hyvQ6Zuz1?8;OP1|dT9Y4uzU$B_QoGnsMoApjTy51YP@`HP9U=;&UXcoL%U#O%Z*@5>Yt``r}$2fGH+&)~vLMVkf}t!0WpPZk~(eRdVnm2UP*FH$<N1f`<3FrbUOonab~BV#6ZAcWU*5i%;$Gq;^<s1H8Y*f4!buk0!l0|(EkC9GhIi3K4hV7U90Q<0p}!5S`T8|g`kN>>G9R%^VkdCB1IHC8fDzGTkMiD*l#{z}m6Y8;qe<$l8HpygG2WGambAG%i!O}P!Jos!KzI}t`NSOgqBBO;9^980yOHx`F}r53fxSe%=EZIn!WwYK_Xevg&dvRtpX9B;=4{VaG`Wdl7Bek!yCh1T!q=Zt(?5iuFSX3)`I227$EUpc|Xah4rYLhu62ySmM{lC?X5MvJAXP;yXCXduqdXY@$p{Yk;>?HCn}gvilER(Gxsup!YX6@Z?^MjR@`8E8yN11N;4ybe*0@ygn=i=HXS6-gU-$ii=8x*VjFL>kmZ2@&=S+_)6|l_{oinxcjkjx$cf9N|NRTD4cz@ep+%iY4?$Jo)SanFg-IB2$H)PQs0bDq;&rdn(noiIE_2Fyg}CcIW@m9hxxV<0A@m-9C9@6)*%*`;Zak-sQg3URO4nI*!2ExW_5He9NW)Jrd+bb7|u^)#w%chwHMJfVW`XaHfDDeNj*f4#O7Fg=G@EQVvL?F&XQX;y)i$*<h4Eff`L6;4TW2u!)}_;9OVoAK;?Yv$#jR;dQ%>Xq6SDn^m^u2=S9||NZMT@MN53Aq`^Qz!(9)eYvkYb*-9YKv9VW8J-cW+jVh9+s|LUpe~*Xy8e&Y(9AW$f0RBW>i6lC=}9?LgiatBx-_(WVHkD8qVwHM-K^a_+i0KDa0CvoU~d~S*j5|a+A!L{@#R=cVBWaE>-o{74^^$Z-_FT7kqCD5Ef}=n6op}C5_9qe#X!I^e02jDBPtnJD|;YK$}A=VD}{xd^l|U*l$PXKM%0?X>Y-*W_*X9|Fc_dysCZq$*9eBu3-d)>CwCno;E*d^egMln_siXBAXu@$`Bt@0tyA^Fox6qv18DCzI*FWy_|0&SIv>uQF=`E7&{-N*O8o#2WJC!b<yXyM6eHfz)Wz&&&#{&puJF_Z5CKS(DRpRfylK2WAos;}>3kbwCX?{AN%ow_`|!5D_(=E5<t&}Pxq-vk(8;oo;UnHde&H_^aTjS4QgS}kBs;Vjv&M(z_Jk?ebD2R-F}YJ)WOz1?B^b~Dh-jGGCW51{tA>HTBRAK4_mczGlmqjanzBMz#5CpEuO|H}22~Lk{WF6<8H|)UaUK!SnudEv)!mwInQOU9p3HO?mU@}k;c9ul{>fC{Q>&1^0Y~vTQ9z<RY<;UTpmuw(^~oEwF%2C9RgNoK`TLE7?r$=i$rY^j1()^8uT4ul!16stRO5~jyA&(M7)i?D%3%ytfxdI#Wt??ifS*xzp_Q&knV^;O=e#Cg1tm2?V<ncwE7HoVn)SkogYE}{tITwOz^<|*0XG#q31QIOZ{*6}TdQo+9<?e`^YX>)cY<hBm1h|{fU7k0=)|iNl1s>%SL=%oQ_oh8oGm%n4qF*#vEuk%GmG+w&;hlGG^u5I((Fmg(Aq*DNy}(UpKR_Jza+FrZ5FwW<6`MQ>STOy6R${-D;y{%V(Nb}E1{S|#22T~ESo%NJV%r@yaj*2TQPeZQaD@ziYCw|RC5iUsl$csixi@BvqL2mK!To3i%4x&`rkTDQ7-uSahEw;p%ft2_t+y~3V1+FKUhs09K}>NlE20(g!%QhiIhk}({YlM<cvUqFUi1ZJ(Y_wjQ>Zr#n3=y<`r?gt@&;qt`eW8B94^!q4e?$_{v>NWKeXEAReRU;K<@0DQF1E!#?lC^CI|0Sf~RyFz#l#Mh3nz`@&4mm!&D3hS8RUhqpVd_7jReY>R}C{4wO7IO8K;SEl!yZ$3D~>fqB4R-%cCrhYkPDeuX;q6VTq;nu2=sP9suk1ELqUSWS2ypA1GWVPmku~Zf)Yh4QH2-j(IUEo=mg&4n%K@(Ez`2m!SOWftYJb*bQ^8v$dE;IjcdF%*ip(7?olSA(ECIj`13WRo$&F}yr8rU?RfQV9PWqk64asyQYrt;w*`t%V5nE;Q?M}X3SVEL4uC=>f83_C$>i}$0iU_28fe#wZIf3fOuVm@6!U%Zm!eP($`CD5OzUT-{<ESmDHy2|!5+WRTCeaB7=Fmr`?oy~`AwtEoGB8H;&2Ew(9?O-r=><aQ%st`W26jpAxp!QIA6>Vn*Ca@dof(~5}pw}&oPU7AB+oWt#P*SR_tT{X+5d;X#8Yp9n<?m0?L}1FdOW6lPFu`+l)3R5t1KRPib_5RL-EL_`0@LWp$<z47B_3v+>)2hLq%MTgN1E{q*_y6t#r4tkg{85{IPhhu<t(Si0D+|oWWGraTKj2BIHZ!Z<;8IB3$DpDS5pLC0kB8hG}7X|(lp{m*@_JRApg#6KC2C9w2-O0l|s7JTMPtWp8+5ttaXcM6F+WoslXp8D{vJGm|LXIrk6lTUR#`IBZoy%*(e$e)0_8Pd=wKt&3{AKiN!UX!!~&lxCXF<+DaqM$97xuB_^hrgU{g)=QkGCE4_s!K|6i{c(g6_%~%5~4(EfsgozPY8wXbT<*_h)qDt+asA`DIY(UHpt=LH|0k%eJSQJMmuh(WtP47OaEbj7z^&;AIU8j^})h<}>=f-AU8T}+<KdS2c^qU)0cir3j3q*N)!5sE2l>iwOTnksm&Qf|iafw~RJlL-TO}#hj71lSEiG-Y-=;N4LU^VHnMd)n<maD>=q*Ve!m6o0z=@i45lnjqGubvhXZhaXiZ4iK15R)IdngI4W(muf7C?_ra7#jA-4H=)z%tOf1efejF?(PCukT4X8%&*hu_Z{ZeM5lG!JU%8bS)d7rMqb`&WmK*jd|z;UQY$)tAkbRk@iWO<N}Jn9zT)VDd={MJgVrf|iPfXDXr~N?py6+m1Ek9C*CEZGQ@&ZOB)DB^N4P)Bfe!;~RcKbr@8Fymq5|^S*(oK%^kbTA)}WVp{y!xv^BA!|;rk9bqyR)1E!%GhI|iP(Q*w)YVq+pNJZM>fOU^+U%`k}zC-^u57#2+)`xB+m^>2w<KC&nJSO#b=H3nkFDfF4ZJCH=iql<BsJ^Dn>1Y&Pz=6GfPTB0S)%bYC2^3dHBn6E~96~D8<<W0a|Yv@@GS-MziPpTI6a{*MCPYL=hH;F9f&+Z#~gx!Xaift-<=0?XS+BzeY83<q;)*=GF?78gVQ2-){dl&gkg#h~gq1H*_D)lW7{rFdsY&(t8h?s8}`+i8_(e{Fg+t8vTCxW@fB^aSMhz^TckT>HU=5_=t3i$j^SbNA_ceLxRMOMP1pF99sZH878wYl66Nm&c%#4z1+8DJ(7<Zw#+LXq}JSx(BERzCqcr2r5zmXcrYf>~n}g4)L#&za36xp2yh1XzvZpngb*4~c;0H3+%|ubA2C%Ehk{xv^s1(dzk#bY<*TL@+ec{i4Vzvq&<_CTr+%IQY_~k?GD^Fm=IEsX`5fM9rhWqvNl_kqPe^O?y_PvKBSvQW|FF<ls4s+Zy`d=p4D0L-Diafqg`^7fI{Uy|Y7Umwvov`&i2TWiZVbi;*(%8YKzZxEWP^&lt|)4dzMj%a$~=K_;B4wyXFqab{2iyTqJGP2+ayHr#t*E{!j*I%E6^>T9p&Ko`ar(3efhQI$O=eTr@XQ>W!o%H==>>}ns*V`N<zJQzZkj84WL;EarLtJ7uEcTLq5%@nyb2?Y%Dxuzf+@L}RU$lcWvr^XC^&yteiqnkRU+;Q2o)kdTBvNQ1Kw+PNm)()=jkJdu+(3!nRm{n%Bf=?Go>i@u%r#o--BtO(o1Y-sThnq_|o%Sk)6(q?oa9frjxu3+92J&0yb0Xp^vb#N}qjhFRPUWGjvzFEsQLwMEV)?Fo45ssDI{)XuEyg7b6&}>wOo3{aCT{BBV_pnCSe<?tKk#FM^Ndd^=kAf8XZmQ2DliM$lz4au7^e_fP`LJ3eiQ>C(i8l850erIecVtlmPcxqg~lPewi-_d^WyI)<NbikT6PMp;|~Yd>q(EQ^evoM)9Z-zvX*FkHTojuwtcq<gsg;TTMxXsr44}Tmya;`Rx6xHUG*j6yxxPQ(ZKu=;d?7%4mx=xWooxVEE`4romT?<cmoRDR4Gi*a){ahUz|a%W{?}hR*1X1yE}fj|2eKqNMf)guJ|D8kP-IWX`rvg>i}yFuJN;&YB_}=ZvRWz-QB%2@_Q#DLi0%S;sL(L!x#i=0-^$W0_{pJAl%kf3YEWRZ|YpGdz9J5Ig<%QYQ>R|TwDmGZ5X2!OJqx}q|lrj$)aCOQe09@DJCcv6%>bp@}-g#t^cBR$^_%2yTs4zv5fRI4a5i}HpZ-1I{oSI_xg43RLXj+-=FDc6C0?kvDtKRX!h{Xl<44WN_32qW6I6ks6I2&G7F|%r!<dBwZh!#K6(n(ZFAofIlhZ;MQpi<yFDl?{;Tq+6t9&h&i$mg&N|;iafVi`R7G_FmP(i_yj4~U<%m*QZEJ8ieF^<3rPjjFgiWh-eX(N-`Ux}0)#<a!cZb!L`qFgFc_m<turw_%^~SHU*1G+lCpoKD5?$k4DQ!%vreY0Q8`^oNzs26z>pQKitPW$i;(6o8`yFRS=i|nHXY^0TqILQ*BsD13U@9@mqaq|^q}i}Woj~0Xc=oEDB9(JG>Q@Bm?raeqQMRv*N}N{=e>o*i)hA&#O`RM;?&<saO&?=`T!^7{ce+>ar?RU(kvbq}<m$@h426He7&?ym;liC@<>F^o43-NOZq*Ny-@2l=r%T-~r?ASh9;SVO-hJw3yDR1Xgdj+t5W%ds6h3GFgk63WVgr>M!VAQ0m37i=5I8Co?QLo)>dvMY%SXj1QCo@tP|jTF#q+^Fb2*(rm=?;|PdnRweW<KqAmx4iVcPcEdfk0PvEI0=J3XNfKXVosK_UbKCNv!x8?cHdN|+6!vteNLsp)GPdvo5~(@gAlePmK)+01iRc9#parplReF7d84%X3&~I|i~AA5w><s<N#3BF)2F_d9iW3B^x`Qf4^QJaaei154pRDNvMCoS^RGT1>2zW`1U>*SJmeW8u*s_a8^Uqx@7(BYar4pHTOuyLo(x`Xt1)q;R3I%A3xYv)dr%Bx|tFI<Kf`*#A9&0J{L7H?v51(w>eRT3u>-M!8|b6Y3<@eNwp&sor0V&QbZ7D76j5deO!K0HMgTa$r%#%)xb?IC*?|5t#-;Jdnfsoe!OUKcy*)01+&RSS^QnP+<tvY73SyTVxFpd<_^_7W7NL>`*9FuWUyx%emR`(jtbv(=6G+kX&sn*a~#G%fv;}BplsX{yfi<)piomAt4#H)j<jl(_pJnr)J)U2W%G0=13zD2$D--994Jc?p$@Zh}=LoM?L^mSyhT?siYdiavvjY<-Cm?=}8D3sjmuJ_;6vTe5H6i+{erCNpIzJN~KcTaw63fxv!F5T3InqZ&zuJuENuC9oL5(27JGNHCx=yjxIgE>&KOI{nN+SmGOVo{+Dxh{8;nTRYg4%QmH~Y&P&6C!+AqEz%@XNP>tHQ5lUWBzzL-l?W5m{=7|`iq5NN;9vaP$t7(}&_#8@X6qFHOkdHBb|L1~AdomgM1UAetHLy>kqmC?f=P3vYizy?Z)3Iw$+imPCFDuTsYQ0Ub`=^+Meh%(Gtro6xcvVtK<>L}AH){6|1F*WUr?3}Z-iWbWQKi+FQyZlW_fi~sXp?wR(ANz(bf)XbloUsZ1xRSv>lbGP363QI{ddj>5%}OSV#GsvQ#rH+-3<irfMF=vI;5aMlT6S`8HP~ZVdZc`({P2Vts{TSrMxw$1V%MBG~(^xzQ90Az(N%QQ;i5Nm>V26SP`OX*bP948XGl*78iD+(18XmaNq$68EiK23J^y4p>BMWVL=E!WS6JCk{I{vVujU$Ws;8BI(_<=J7ETjl)l8W>3-><TniQlDPWitFg$Cg{0~Et9oCGA(l1%dE!NCrk`+8?Az*rR9-xd)+5h&+DDNHQP9B*vl;hea1xZMn!`blgs7NU%6e6}!!*@B{v71(G#;tRA9-$(omx?`*Wv*V_1OdWo2nYjY)R@NFQm1HjTrHyPUNO7cJH2JoTS>6<>Thgq#J5!9`?TZyfWYLmp>T9_WYFcIEj-kEoCpX9&jn%U1W$-(s$e}t@tmrY=LF@)^Y7lWQnZS0%OYh`2n4i%p@j${Eu2N-+AbB`W#W1<|1ndWGD*9QQz^43p@l034U1j?06+{?l`kt-|6Nj2^>eRx*sK>8&W^D}NL*i0_N6ZiG>kFMLG2<ln8Uqem<sEJ<*>_xmJACjA!bC5;HPs&`!7FMDr2l34}Dr;iAA4xq8jNFG3T708mFkrS-ZM=|EX}(>3ukQN9<keIls!k^K0nRopWZ%AQ9cb)zq6oFPv^6ZFknbcA17Vu8-#7H9grbQOKrQBW*^7^*?H}N0@3_sm{I`A^xWNdebW7dpx?2wv;a0QdjS9e8zR^b58p7os56-xQzaOW#lfFK{rxru+6X;^Ie8DU-KWr-_0lQixOJql^+yLL)^DEkH|UeMzf(ouY7zR%iE4d=o;3&+g)eOIbnk^oKXzj%kN4*x9cj)uu2ItTgEucB4vM%S^WCFeN<b=5-u5ChxCm;S%n&XuHCm>Dd!q%Inyd;k2(5hN)6RqkMAy4GF>1PCAP~%WI~r&@EvJbpeRC>?57qT#YmRltGIgR<l9m>@DW>gB*<x-PT#dWV(&~zsdP-;ozlm+Ys%usG<v1eQtGn4O*#262T_OCO1~3V>Oh^c-XdH9m#UjvD|IP~>Wr^gc15MMQVRA;|H-XI&D0$-O_(#8OxmQCFr^n&sAwN6KTp+8B@;EZy41{B<--|AOe1byMzrZhOg2ioq&%oqm^bo?RyrjmMP#Gsd5FjXQAbf@oOY)t@-DqiH_#+F&B;_ePIe-K6-+<`CQu{Iu=G8Km>C+I{}@3c0S$@P=*<Wc8xshKm>%1l&U_UsD=QPe3i}!PFrwyUQD57!K!u#lft58g=Y!GiUMrP4p0!*$k)1ekg2Z*DDg!8peI`oG=l^&|d1zr~$<a$-ZCbHQj5f2N3yM>hSnjUv#4wB5h4d%nGYa{<$!h4_t1-*6tV17gPP<tqK{6&!PQPHeLAjrMAW%E{QZny31!@y&VnoqRCQ+@K2lRkYO7W{_dUNZulS-2iI)^h4Zdr<?kz1EoH<_Ym)5q0!#aX@gm(nMx{7Y@y_dR8;6?I`*z2Z6JQ~FlZ90$+`vfx&^6RVa`uFG>Hh_-C}Dp&uCpbue@_gFmL`>*^@DD<sjrTx@@7z#;|ki9ODSAXg5*9@7T5T3BohoAos@e5v%sglr{tm;i7RY$5DLs3HUo`ESj#fpBRm4cAzR23DKS5=t`3jjj-!B8kysh1&)tCN&MOU|lAxm+j4fGB*xeN+;X)bxItu`&xqwRMY5nE^dV${AA5xJ|kW_rLct=4D5Mp(bT4^CkwwbzI6zW(mdGmJ1i0V?@s1b&NH?@IZw~<6}-CwB?x1wTrI1W4SIlEoTC!3#`<bnk5ZDkN~4F02~^S2;|{-G#HGAaT@6dbVh<eQRXLai4vbAo~UmrA)11&{l@9?C}%WQ!)&vNLd|0G#?;+GDg8+G*k~}DvVI1@u&2aV9aN}Ad|8%OwnVs(Shl6ECRc6|zhE3&AmX?rj>unQLYOsl;fS}ntb;+_;p@9&ZJ<_G!AY1`>d;+5rrIbLv$b~oabByu%4w%GB-&J7_Xw6A%3we6w%g+d4;8@4?MPf>pt#Q6P0LbpERC`U7@lhwqq-eNZ_&8+GOyKgT~-HUNZ-(5H((XPla~G&pf^7P&}3~65rW4cx;jX92R}jpRs#gb#a67IZ}`z7VPz2!WlUyU3|a1R>3Gv!`UJmcOV7sVIWU|g%hmAz%2;YGp*wCy&_KOh{GXWpoKwl+mk!+iTiK(iz1^cxt``$B_XY`Ahd*;w*1V_uNmfHUumBvY(=3z|DfN--;0X^0Cn_}P!5XXNIA3<^b(zDx4OF!c@ZwY$cV%WP-cQugq}!*3Iy=HfBqQ0Mngz4W`pjD)a4(y_YQ3*4A&>mY`Z$ZaHl#hNa1Jy<x%vlAFKsQknawWA*@Y36WU&&Z3Hxo=11)i+*hazkG_)-9Qk?LtenE(5^WbVH=<=g5hlv6JrYhL}8(+UjtUwY{;elAsgg5iK3?KKtQbJ0A&XA^%s2H#k5MTnt7on5cV1l>$8PK&q8Z`+=hlXSmEAG-p0Mi8p^x^yix@k6T(byBeJi}J%0eHt{)?KibF>hQ>?x_?wUF#4ZSl1OPX#sweqq!NTOq(O8os^w$MSYWL!spy~xzL!ZAojU7MqZW%TOE{4rjsm@J*t-htE}bk&&Vc3IGYh|lRg39smtoD?2=_#yi*X?WmZi%%p!m`@h5Y&=rchJ(Q&2O{J0@(N_bj?XvRQkc7y<oNu2xBX)nW14@ce?>ZT@wOM%m`x;>5dzjZT8r-!(~e_6qN*{>+B^460)drY~I$tiv#Pe)F+kbepPSV^*u8+1^p&Kjo_#a0G&*|3lW-0Gas#Tx3el#TySIavInjnEWBN&h9QzyMZD9k2r}=YajhjSl@1N-%Wv?po_+lihE6=!s?#*9ypT0T~H8Yq_WSaLU(sFzpR?&ynG5rHxKSFEjL+BAZBMVNeWDh&FQ;B?EAR?@B``1&xv`FEf}kCsAbNNp{JknL~qz^&3x+3d(>9S$LKEusPeq{|9K7bYMUH)>&#iSDj^Aq_3nou9$c5l5sr&qw9>2m5s)eNEI{RbQsP4myb|Dv&{8QZUPX|j32+Hax5UcX`U*Luhty+QcN=$Ho7G<j?kDCCnz`;pgjGT0rl{6Zo0_i2qo|(M~(W=Un8!7$17e3vj=t8{x-gvrYFNsfpJZZq+Za>Ud6vK2sAtDn`f%xF=aVqzi;O~0Mc9(d?KfjX9i0sp?>m?lCbwX7b@GS{bv)YC-wqK6BSoH(cVcE9B}b<IH$R^237Fkou(cUk~_E(H~x}HP^KM92Z48-xmwZuXSI)s&P;R(M)1(f23t#LI)Mp<lG!Qj->t(qmGdPFR1e4Vwr@Ar++CpA7x`kjagAD-L9Zk_-jzwTwnW9um}^okSXfD|r5a@e5wn!yngdgbIra!*g!rLKM_AL^=~y2`rJLq;1-8oTlCpNL7?&S*W`e9yePaS6?4cug;u)PGb281n-lRZq-P7@bnCuL9o|Qnz-6qC%Vj|MoXOK<XbwCsy5CR<f2*^Hqk^)*Udu(7a|7W}$T=_XmH+H$Gw|X$h4B?p%RoU$`jYg6^<bqrL{6Kc16h@W`M;m}Byo*h(uOObX*|%p4CQejMUGnG;=~=S@ZVE+cW(RtCpU8~eD~OJ=_iYT!pw=d*TMX$7T;Pr?t=#VwfEdPZIi9QYEtC<xnsi82yg?bs1O<B4W)UB?E{kutkJX%dr%Uc(T_)-yv<vY<j|pMQ(eD}>U_`hlS~`%?hU-LlmK9`#KiUddfL1))Y?Q;l)bO}OU?g@fyusVBP(ec3mg<mraKA%tN`qts?<;$VYj(eijC36yTJ#~{2q{SDHtxcA2o(2jAxKAMwZ)xRCo-N~NGVUmIb7o?B56`?+)_5P4I~YLmQ1gV=g2RaLEz6Ez^e@fH+Wd(T79Rh3#5D8ggB2N1yx}JDB<bw0b^iH{o^K-y}|JpQ^aUXYNFO3v4cYI$Y86oD}?KVDP#k59-6xq;@Ps;|5#P_ZOYT)#W)tpVvgRJJ`Y343AURG9NN_a)RkDpivd@WKCt7l@yv~Gixfs5p?To<lzkGU6R5}?618~KZH`B!_Bds+GK+fZqU(iB!ziJ5d5UknX_^1s_zCI@e)ld!j;Lpsk!z>=JUM%gyrx3-lfud^Ly?rthi+m;WY@XI)f0#sU0z<m8vjI%>&5Bizpz>fcd&H-tV;<`AcQ@I7q;C{ClfI;6x|D|3oMbmI=quew|!RT0ZU{C!uvOxAH!pC8d38=?rkk+-q8%obi1q;rv_LAM;{<lE*KSou0@(dVV(4(F4-d(zdRnI{$Ywam1ZtGwW~Swd1p=>(E0TNKtQoOjQ7xLBGa}|xt(Q4zFoV~p*=obx6g@ipU-%B<CY%UzqCULS(9GT(5`CdsJq%4<*wrC@kmIKU+xrL9-U3f(x4KjC?@NoeN-rJMgp_2BQ!<<Ypku-g->+Rh*3EJDk|z~HN>oek3D4@Xox=Xk^$k3+^=3KpYLy?X;C%3*$D@sUP1X7{1o!#43)dBqsnu7$aP@rul~16=9G4Sm{PM>Zwo{gHQG@En4IYrbYl4L7i2*cpk2UXw8f5r(sc2<u(OcZxo0U>yqhFE+Vmau{~;HisX}+qEjAqxhR)~=&_E{e2Q`7Eo_t8RDb{IzMi9h*(;5%PwdeAqzRKQ6wxc=wl4A4v+YF$&p$pr9husD+3g~ZxgEhid*xuRhlG1+_WU2=M>WFCr5N+GBmP^HNqqu?1&<!_dquLVN@D<876{#&fb3ap3+YK(i;vaPV;ol@_SWheL?Zx<MwzY^CIrXM24E|=nu^E00QXFs4r+{;YmU23iOv&X^ZFU8$FaWRx3<wFV*igVrGi&`&MzuJhJ;%HZB*d%hCUGcYNCj(+skUF#8?4b>k`HJX80<ev>2ffS0sRZG1tqCvG2#XFptyE>Ehwb%L<ENh;fybtwdw$Y`|*5VVqK4#+gGhBoq@7j{el*w-9Dzt3ZK7TG4^p(hvWWya!pg=`K2#W_3Gg6S{IBG315Ck^cL3IaRt&s(L~2)nLkpsG7gK<&vCd$&<#dPA)!}h$ZcyNTeW(hO+y1k=M$hMX;7^u`jaHyZMeIXyhm#aU_{1Y_fx0>%2s}|7XwX~OosQvp(y%H7MBHVq`ATkxGxGL6Fz8jmZ~z?!T)DeGP|zmkpcSy_ern^DG6X1w$<P9fCJvPG=XJ#Z8p>^&Hpna&6Q=H(M3Sb*&7=ff6E&v$xUqU?$XN9%RlRw$IFa2`>)CF$O!8oRtU0Ej74Mc1~w>LMSYQ6EU*zT2IMho*@M>q2g$ZLCarp<DM!)~jr0PqVOJM~Gq9M2o24euS?(GajAS?$j~itw7E8rJz5sCYvl`(`V4)lYvfH%^3!W~?*n~tcAO?%#<3K(U$8o`6q#4wqEva1#_0kBdXNv4%nfho}NY+jEXY5G(+iA>PjmEJhMf|q0KsB!n3b+`dwf;5NQ`VZzO<KiCPl3E#fT@9!X}I<>CwNU6ij@~Ld^f7?Vz)722$=&0Z!8z#BS^(-9_e%P+`A(WE+;{0xLX4t%g1`#-j6ojo(AHmXJ4i;fz&xT*mb$5t>|7}h+zAchHmCQ{1He96fP4*vH}G;?BZM1->i6U5kn(3Q_^qU$0))yB8EV$MgRO%9cNeDfcM87z<OplipYNLZX)rrxP0OzRwA{tpr*XIq>R7hT)>YpNCrOyb_+iNP(TKPINgHwR&0LU=v?9??{^WtAN2^u;Do!b_LM>aA`;hU1F}Rhdr^Ss53_+96QFfPA}|Zkdp$7cuV2OqI{04`_HK|jp#f^awDl+Q=tk%tNE?QY>XD^+S9(pSp81i`La+0%-uJ;j4=GI-5`{ncOaJM83Ye&Za*YnjL8BDPXj24zUV0O2Zjq~d9we{&gZ`QOb~1-yYD(_2EuE2M!@*7WyKtPi!XXf6srJiv7_F9(Y-LPX7MFz(#@LQ{E(61c1w{3`%<fkwQdkO0Qk9-hpdLDon;q8pGjL0;(Lc^IH=G`4)e#g^mrxj-wWhnB{UeV#UnE!?L?JgZ&hbJWVwp-;j>qP;kgV$QZzuPYz)QKFU~J9At3cE*UT7*u6}u5<osOk;tU_&L1)kP|c?S|6_}m`BW_)eM6H|+1@Ok4k)rG!48RI*#xT~AHQje@+0W$RkGGZ}VQV_2e(czN4!8K(QXw%~0AOqT+5cujCdW<;f<AiGU#lJ0%yD>+yvy%KxtPix@=b@8Q6!Jx9svaXYCP6v`m7GdLETZzqzto-U?qrX-p&%TY0TYpBlM{s<5fqUr52}45lkW{^K1A?aA9@@@L-zd%sH_^u0OluK`43gQRI*!8CF$J)C|9Rk+HCgwE2(NQq(a3;bock*Qm<F14*-bf4arf8#O;f3;1kPZ55ZacG_zwq7JqLD)VgS@gak>+n)o!=TyIbrXK^4u)JdIAWk3NXkkJKh8xMF|L{K?!diLbQ^0}Hg82lz3!}r2o!vAbst^!HTfyTBtSAGQ`-NKxM3fzlwVAE``Yuk6-jRHi`gz3}EQbDY=NmWqqN4_=pLEp~kwu5V31>UAO;z`PQp-^zX*DF21E@*yLRPMGfUcj--FR-2f4ByQ{6AN*fKae#XX3ckxoO#}vJN|AbxG&osCc&2a-IK&c4t9^;4STV{IL1DTyhTAi>68@GeQnEK53G6GjOQd)UJDn})=2hQAUQ%%Ksx#XCogi@zkjb(ZGWtw-Aa34d5{e~e`|9=^y-*9h)o+Dxx=CYbU9z#BUtS<7FGJS!LgHM5{(O*W`$H$pdsg~kQ6gskEK-I)Y$I!XV@@RNBDae1+a|>9*8$K3Zy*^oldBvmCQN)E81ye1d1Qi(8N|t$ax|UHX0&_)G`Br8pI+ue+2N;Ay$chPls<X)Hx~R`S>5_l^ewkNKF7mmEUc`0P>h#b}x6ZT}>wC;T}zJ*+e_HyUsvhrHIAWZ&$cQ(g??gTdse`)g(tG*%)$Zq8W{Zc&Z+hYXsz6Vga)5#yyVzEfPgeTacrmd;1*j(Q1*Z$)%v7B=s7B#X)lWt+@e_hO<GkfrZ8@V6j~*BTltp+^`B^oJvocrjT_G?gh*L`UZ2p4v2O@4zx@tcd84I;~V78iSCDVua;pb69Xh{U6{-J4l&m*+3AmXp<&?fHEhj6{7(h?!z;SSx8;BZ;Yo=Wvx&5iyL*fg2RHB|<iNSi9AUg6>sjerHw7eIZ2z={SoV(KaL=pa?ntKqtnCdBy2IUL+Lk#q0caDJ8BsxCm{q;MYM925R0l>6r4wHYyu%TzrB|aC7*~3rRsLLYPoKp^cfKXT&(=7?lRqkrIjf^O^8>LF&X5CjK_HiFt}XFhy5g{>>W=gWA=Nqg(NxsBz21Jd-Ih7}8n7Yzs`iUN@R454_0cB4H&wFY&|}pY_lOi4)CeX6%`Dir9_IH2Tc$>50Fv4%)8G+CFD`>z_KK>;?w$AeK-pl!l~;D{R1O_K?*seg;zz%fKb_0Rhm=EdSwoO%=Gt47L~|>BV+U0yqYu?-%}ts{Hf63#_BSC&q4;!={9nf=_+r!|uQs(?Lo5KuQE(K~qZIRA)emL=c{hvsIj1FL_)^skz(DQ+f3u~#e|p0pI%DRZXeBBEjagn3!G=HYYzfL-`aCIJd}q0i<+Tm6U%4;fw|Ha29OW;&3nCWfLT1oEWu0>)7_aJ;Je+4<xVJMY9{>Ps3SM`zb&*(Jt2Sk?r&b>2uR2RKyG-5``nm;GDjd~W=!8bQ+nj9Y8@y$SVZ||xkr^A-`p5OTw(LjI^eiIgbs}VAM2T^gxkS|L_{8w;AI^@bIw)mmZsu1$Vpffe<xREu^#F}T<>$iHOywBOH|JR*h>YzuDQOM72E7P_Fm0o}P>$BZi5%4dEj3yMpY^~?=4Rxkj%ExSr}0C_8mzI;EwMpqGv(_*EJH-2VN*h*8g7Pt1OynSvtf>nTxO{r>fqup#opj5tC>IA8uLmmpWTR4@uhz-tNP>eS&G_2f|>yg(OK8Yi8lzV4rJv~MEYzy{rr()ikjTlDhN@n`Mfyr8<fYAUQ?KdN@}kvrTd~5Mi5M{|8h+}`p$kPyL$73RRwpubqh^{06UF4K$r*E2tRCLZoZGg(v!^Ub9|zmynB!kR6r-3unVh>WH#gmkaTp*%jGVQ+e4IFMm`x8R3iwj1o;Y+zRkd=#__sru7^E9OGeUyLxE``6^Q@XOvUmD^@-&HcBawSM{fNSD|66pdmi!c%peplR(}VpTB}vZ&yH|p>7YfZCLsOU{3Pr*_8bLyIym^2cHiBdvfIE8NLD29KrIleAtVDHMMQGgu|k)M5$8(24(l>pZn-71iS1BBu3sT?M$DZ6mkJAupREzri&(WagU>f98u#n_4SEad^`M>TCMvn3`~f>4um4>)C~vN?PB9%aMbSQCblaJ~OV?g(<UL4}S|H+a1pcDpQf5%HGd{tLu|?HD0xQR4;Zc@oJkZOnX+#dTQ{%0d+_lF3AmlXwJ~W1So^_Umh&4?_1*y&)Xt)~hUlv=jOuXWC&wvs6vAr~?0l2$>8;vmhUgZLBvRXLc#*!wLW<P@`e`s;4i|uR`+xgvWv7O?R0e?IuRTYR9W%Vs&qQ(bWV<^nc%+Y?!VNOxpW$iJS&LHJm(2)rZ{4Y?Vf06see{d>W-Dg*w3GDH?(dauBkWpyeuj5Ck$B&moa(BdJ^0*nfSGbR?IgvAP&*$JJC|r55P{%@DPLx0oH~L~K0t#~~vS=Y6wNZ;Uuj@5c>y-UoVori>5hGe%wYDAV9iT1zlQnf{caYmc+%-%WB{He9RtvD|X>5BoQsT0D5~PySKBCw;#RTdJD&{!n_C0a|X|f4}WR4@+%e8K`^xnC1neT8<vGb*dah7kKyVUDaut}w7=RUvW6y%#J-10-@tT%+zTH)KbGK1^~ty6J(5|J#6<$x3sq^z?4)KS1L$)S0H^j$vT*oCJk#b?`H%wEPwaAFk(`6FptZV5g<Anuz{UA&dcC1S&MI@&uK*~ui$HTf<AQE;I@tn*Vd{ej@JLJ{g-64@R53cf&%ZD8=&2bl__42$=|qPvHUmHF<q8paob(mN@kF!xaa(>Hx1Di*b^LI!s|x_hhoJeqF5@CGTzuB^ZFCPJqonv^5Y9ck*?9-z^<)>>!}1A_(+w;k877v-=E5Xvb{$*T=2W+5LnY**@Vx;_dLYV{*rrG$~bK(9#PP>xjxX!H6s1lEHYJ{_|`;GJ@X<Gdv)2-7w0Mh@n0Q)YGCd+^=*Lx>}1{9b)v7RmYc5i1+|&yTk2{jE}52^6$-b*JILv+`=jN_DFv!4P;*HtUS&Q`%7LLj0q4WZ0kN+{AkK)83Fc3yO|FUVihk@g6A-B~X#Y`o+W$g7@gushwVO9?Oh3U+A)S{GCYsl$#Lv9rctXTkM#!7%~tZm=m)&T;sYygxHAX5)2W;{Q>MR^FWK^F26t$;O>E2AS~ESEIV>P|FFP^u*_jg3PA|KU~>06vi`gdNPJSh8CIBB&%bmOCMiuqG>H}r4IJ}}1;&ZM7U{Vf4VnPhb#jMz&-CK31-S#uDw31>4E^MJNQSTj?V-iJO1y@nB5?I{{%AM5v(V4*UOjABk^J<gtyx4s!RO;_20ng9dtTw>uGq{ZTM}a~g0;Tu6fum6v+7JD_~&F=-T8=N_xVsF@J}0ZYQ!88(S%K5j9ZDy%G39nG$#O5I=WAlHn>;i{cBqHY=O3?FAJ1Kqh8ni#g^^MMu2c!<Ie~bC4-=X8O5)P%!^f^qSJ5J<n^{FI6*4dVFVg>4v}Os8J(U9d9TQ^#+HZZ3+<SVWkE8JCxI4F3aBHVgbfw@Djd4M(2tVnsgnOfA|(Y5Dq*UWYxY;GM?MkGY@z{u^9d;|>piWaS5dsPyYYl;RlJ?!a_)xL5jvrEa(KU)W~X`rVC>llx`sQs0eCkYU2IXMv5W^`2i79gg)hvrZ_MB~;lVzkNfl6mr;lQQG{T)-TxBt&>xfBw%LUlCVIxc0@G;IT(eyFBq0DN4?J>i+x5&+R9HFpgJleGR3=ROMvDIF<*a>f1s}FOEjjn<<tB?gCWCUqU`@i)9VO0eTtvT;J)Xb9nqoZ~<9@VG)C%5yU7fdcPk->$Co3C21y1>tP6`Dae2OIU~G3DKTFk)@4p()oumAYDM&TKd0JDrGDx*@v@swzJvw|@nEGbwmhXb&poTa%1U;>GfXo{SR8pt4WnWI<-jISE<z+Bz4$;K}D{c^+>Ec>9z^XUsbv^Li@!T|&2MtC>5$H!}!!NJPLOTmn{g1Q~*0c}4NmUb7&h4o;e4ygo8!5s@2_xrM1J{w-hx)RAfxsiSz>wW9eiO-5uN=hdt~&;c{tU$jscN<4gvmcR;XFnH!%;W6%G(B&l0Ru{y2_P}(v!0m4UGTxx9O{NIbIb;Y4EPsH$2xNkAGQYleY*kPX_&W@)K~pjP(6SPPBg+OU+EEdg&;&{mtaWT7z>R8U;V5L0DhX~lp;B*cx32V`tekdir1t=Drh9WYcfCpgSOa&X#6}xumZ{~RLJ7yBr`CuHRYCCCPa)T`i-<7li>gn*tk)itPY<@bw@pwoB%J)_MOKgC+!|@GzkC@++^+hOC6zI5w1>I>iAR|M9vs{7rq&va(A8k7CM{6J7N&XY0G7++ryng|vFRyDMC4-w>mfL9C13g_EQ>2G5SM|3>D+CrZ<mqcbduXJK=K*{E%`%LkHavJ0n~tedOx40PCp;yVT^culPoGf3t$dnB=3chcM;{sm`QNY25pW41-&bh?J#2(rFV`F{h|S`p$4X4w?U>}PO!J*c@9=XY1*5s$>Fri(Q3hgubm<EWWnfC$ZCp8XkN;a^6?^>*8#@qYTwegCr||iCiG?#M{&}XW-1scxxtkply~|M23p0kc^ki`*j25Yu7~;I=R8&0TaCgWhHJnLdn7t?fi~dRVWR@L5V8T^MlCrm2LuX330Fm?Q>ZZ*yMbsp+_*@a1%vHsyw7{<Pu&GV6}C?Zod+xXD?NTHQsF*u%1qSSsszun0Rd>7LQwLkn4E2N)jm2dJXo;R&!9n*^z4;{)0<Mw(<)Csl6Ogd_ONga9stN9;V?WlWOS!tstJuMTG)xb-pBfY4bt3Q;9G5j(?sL-QZmyE8`L(k`vpy>3R4EDIk1k?y-{|HE0`I7)&;=>D8eU3wg!fAwd_Yf1U?1O<N5%D7KZSAR#&X?rw}Nols*<H3A;uq8+E7Ej2jPsTu&?MnXj;tn0Id`u%%fvGf|AywLc6Z8onYp3j9xd$4Iqi(A}Mng~R^{uWSixEuHAv)J{di+^Ho{CyI$ZOkr>-%o-2N<~P~H&v3H4T0U}+kx+=w6qO5$=D!PND7{p(&z`I&$cai_Zv-DBGer0O@f@|<D@?U-%KC*J%Z)OOap0VyAmFvuD_;bP`%*AOPc%=N_luKbdme=%&ul8MqTaYC?UjLJbT-*+7-oybUI0>C7mi5*5<KF2Y1#s;aHa-my=4M0YPZ_$#dwjUBYOg0;R1LX3<6J?%PoQGRtHku?9Sm<>xvUc=!2+jaSx>n7w}EgF)>>(3$xN<*abQBA^b-s_wd-fP3}!RHqsmVX!wvnC=C;RmrC$2fuFHiQ1VU=OSs69%?M=9ID~FeM7Db7Iq3Q`+glrfHRKlEv4$qG0aXT~hGA-f#$j-o9s^z;ENMs7o%+AymrA5muI%GdjWtw&>IS}e<w%FNx{rCzgqiz3GXp6Q+*l_<D`2-IZmC72Yk!DPiH+X0wDm$B(e4Lt<Mrr5UWpY)^CC&b-qoXX*>`sMfce*YM>XB2WGpzZ2#x4A+mOkPl2w4m5z(TUwOYA@dMpD>n527_NR!9EnW(F3Fb<58nrn1i-<ewvpbf=&p01GqP@`N9;ZI?zLbXD`-qB1BQgZGH9ryk|Clxdqb_t4Rl$@Q;#4zG+7a-6kd<bpu!^#HCswmm7XFTijVCvvy1=KTu-K|v9-Ys;5oJj*FqpvkkZEJDJ@lI@F2fXb`*e>l5*ViDj&qi-ub8Ymc#i$6#4OYc}Zo`|NVR%YK5x-evX?EtfF!Mr;r@=9Q05Jfi@7wM7+*}G2Ao}V&wD951*PrAsNUXd`f5s)R7^_%?qdmHpdUgsR{Fc^6>~g;ij?E_fO2xx5GPB5SSv6VoBsr7i!Cn>@MJ8x{0YM_68znf(DY*!C5?*GwoW0%xyP$Sh!;(oA<DdehQ3~Kk^8q2Ku9#miHe&X{PgO^7r+^7Zev=|bV-A6|Oum<;89O%&O@b`W(s~o7FqvHXH?ZlT`W1xP)iOdh=PNJ`bDBC+zgX&ve7p9O_HIb+U*p1s-5b|yWwWP4#D+RQuK)kZkWPiSXM?}PTqD%y_v{{#lm!e2?~;zu0V2x1$NaYvF47{g%s7Y)r?8P8X3RUW+aEkNa(j>@@-f?*>%9e^ZBBWC`en??w4bFXFLM^8ev)LFN5KnGhoZ@I8Fn5!JB_`?fPt5z=R-D75J?D6ySMBSH%(8_;1`GhRNf+G#=Vc0BUqK%LVh>vwRRvOzFbmBKs(N~nqZd19V=Oilp^oVY=!j&E-n?0MY%xX%fg!emYHePY6R?s0{A{lZIkPDw{Db0TV4Yf)hXBnJ|nC;hXU3qJ!n*%u(N93t!8Wyabu<pUm8|sZ)9!}dP;!TafL%?;_nL9r1(nqBQqY~d{kI~Az=jMi!G|s4A1g5p=>oXN|SFjZBE+EEX8v8yd9bA3&<Jg2+}$o*r#wx_JhL3O}mTsj?%K3aK1GIBCkvN4VW|fkLy{U5n3qk>Ro85%OMa5sXA|i)Hh0p+8qvJu!RZsS1~?tGVTm1eGgh>L6e>Ms0Bq7QKnrCq=l7Z&~~4XkUFubF4mKh%zzCZ;7{DmX`V56`$?LM7bwJ%5F#CWQQZp<zFsarbq^l-Tjn!G{mj>(ZKpq2wq}7Ey)1Sk%>wkKzvVqrF<9F^kdKR8N^T$~x;U;<ImHIs#e{;+4y;iI8dm(RjWfuok!k5wd;1grk!<#O)4l9CsOrLwnbpJ`n;wT>D87fda-;+|pbWePjXB29G#37DOe)P%-HRNj7S>U#hx!eZ23;0HBBhB(P8iD$S7-vnYDNYE*}j>~B@;`j$jY+Y&n{jOlnzEc3`9wi48I6vF<7vcHZyLR^F30{;IQazED^OD2G1pwiGm@wU@|UsFB2a{k^8~GE$+E%_Zgj7<$(D5=Gq8GfQ-)dEJbYT6rJxB<*VRkQRbQ4Myb4!!J;{I_~nVC348FajeoVAD#tRx_6)frWyib9`j!JUC)1Z;Vp+2rl1<k1jKTzO4F<k9Fj<EsVdi<P58+qVtNz30Be`R^VXf!S?r{^nDOqyL*>jk1RIWt!0P~Ph{UqlU(34Am)w_0g&Pl7aC0>|t{_Oq^{)cu3V7{~J70p+)vUXAGt5aYQkun!$(|{nCHrqa1*10MqpqpBTZL|kYdLHjCLM0OUx*giSRYn4n$)GcQhz$o6rqSLuMuN=7Jl5K6k<u~-OOpFj{>2r%&3v<YJTTxId3X|D1RsK6cc78V+@LMp?4^haTW8H$0{SFNrZr6jm(Ya>r<S5x`^kN<P6bG20MFd%F+yQGSVa~Bb6CRY%GhXm8Py!|YH{(iN2|!7^FIu-q~7cHbISoOSm_ZhGuBJ~(Lrf|p<x>f9p(MM8__AKBDOlF2hT3QI&F{(GBcaZ!B$Iw6Osyt%(e$r6}{D8L<k;BiVd!IsO3Ptr|Zhpe8mMufn}s{7t_jl^K=T37W?|JJ36DFrhf3Zo__ieWRrV_+NXEdSqOUJzNVGP=!TRxQPN%`Qp8rB>DRm4(d39Vy-gV-VFCSDcfSMIG+kRD@5^614yL3OwZ$9l;&A|W0$3)W3<kpG0z!3LsT&Ob^&PMSGco-;C5`e8@ZAY$FczCFEv(zxHY`bI-V_|1vsy`ISKB@Z?S4WFhN+-b@p}${$F-6=rq6KK7bs@}sY`*@Y=TE2*<_I@(jS$n`K&2`t*Yr0B3>DLy}cY!3;|(S>QQX^kp8)%Ukcmj3qR&mj2yBlZbyCucI+w|FX_cn&Y~H&W_h@p{?c!@gi{!J<_l_@hz0Omsq$p#Y+E)Id=R}1w~trmXZV(H(P^?8WGo1qg&V!#63o1fJ%gi>yAB#(_a|m7Nh+8YEm8^B>NOQ!%Gp1Ny>2>zHkX5bi7U_+7RzQA;^GLfDa*>xROCY{qiu%;)1UN(7PXe{l>cwRG5g&L&;0V7uciMj)eXVg|2Cv=dsieq!@yzd0)vjnv~jwHow_z(*MerW0KUB%>PyRCR`H_deb@?Tf36<>VAD@?aFY<Qa!6BJ%5|KWSeih1VW)}j+o0oWGr2sY@i?oBJn1GyDe3@B72=O3)DPIboINQIxo)-3^&`pZBORa7jY@nE!#ZBBLL;z;?DnA0E|>^HC{Z<F&^0^+Y~pGdXN<)~hL916kR#Gu_g%6H)qs<I!)?^diN>0n5ErbUWuCf3X)&xWMK1mR4(%`X$~7B_6R74%TX}4x84zx5f)8(kTm`6qy1nb5k!oQBV+cc2qVB#9)sDoIJ~pw<lGIq-N*|Gk#>xUzw9=Ax&*p#?<{IK6aK{d6zo+R5IZ{1MG@4A}P^V5h-(k-=VG%S;p*#e%p|m;1PoMeZ!qw&on^&9V+lD#omydoMw+$OOR6}qvpy#lUMFD`NoJV;BswHmWX!?WYFAS<v_QK{b9B)iT`-WGgZioxRBkC`N1zYbIP&!NjwfSQFM^4oe^`n~bXm0Gq0z)a36Sb8%yZAW&;uiCJUsngl-zaN1bn$VdxJ_`|foryp_&!*>Qb;t)&`zeF?F?7)(_(nTYaP`;n`MZme77{T04J7{ikCm{JT8LbLU=jBtf@9Dhk<Gl8aj{*ySlZ!Ck1!}cJt1)jG>_NrMgtyy^`h`zWR(33#C=hWvm3=4tJDBY<VgoRFE~YU88PZ>%csnR|XN?%*(pU*Op-TG7$XqH0yfy7D;C7<hVoItfA005$sKL2WwG)bN0$)ZJWF8u%BE4yxPTb6H#pn9#yP?@?r{``!tG4>*CoWpu{b?+Gy8o?^TelY`W_)-)BNJW5dr%mSnblw?_}w5j>QB^hlU^uCw}PztbdjCjF@rO1Cw5SJAKjkd|mO)5Q@GU`8JBkdYSWien|1_5}W3qdf3pddxZSuOn;v5SJZzSkoDyDuPkfTy)s(WXQ`&d0QS29L0vq2Q}nXIck@5<sRI_Wm>D0wy(oYK+U!&qSBf3fZgNn?0bO>9L-A;%(tea$gA!|LQ{3xl%tpnpdJ|Mf_0{GLaGfw_n_ANF0QqF{>TXM5r%rb1p%jYvbMgXH-Ii?Iea$><j%A#O1_dg@U{|m1r_}5LL%Le->xund;PzsHur8t#46*ENpz|sWEqqKNN?MBz>iBi`T~F%^be)(QEF{rH=%t2o8Z3z7xImrk*>tVFchaUW38YgmBM(NkONWD9MC;wzt32a6}yGBryB>f>M>n;Ei4aAtrIfFCs#uSC}Z+~V5+caJvC>*gq(pJNnKvR>r?EFa3HOMx0Fz-7{v0VSnpIb<RS~60d}w^1&shCbZbG}(y8EW>TS8?sw}dm666s`%h^VhrU?FwqP)A>5n$UgWtDBED887O5vf`#uM+`tVZiYdAq1~Q@W+><?V~ef^_tc61wIxhwF2Ii66$C2)V{y4=7y>)tHk`>5!0X!G0a#<mgoDCbJcV$Th<>b*nbUBk?ie%v-B%nj4L~YQRVro?Bm{?OQ68?BM0(4S@tY-(kpQI^Pd51Kp@0XNTvsqqf`%1;jE@QYwI>*SoNLmQ3Cj`&dJ->FW$+WcSxVbMrHBP0YYbnK5NG<s;rfGrF6rr{A21!S8$Lt$z>Vs4`)7u8B_)ApFKirAD*rwl@6TR+o^FvNy{oT)$SZ(9blI0p=g!tk+mC2ZC>!P2P;YFo6fv)r+2U%5-(weiiGPf2Xu!BaUw~7-Z67N2p~-v*|}uxKO7+Js~w1yCoUT)&V-;}z)5Y*?H%3yW|)JhXL}*hZwo~h6D_Cx45YnM*U|~?G9#uopyU0FRzqEUS@$#tE6-6Y5vPb@-*ZB29#B2-x~T;X*=^-}c!!+Fgro|eBJQ654GAbQYRX?RqW|Qpt%Xn<XCDheCD`N%->YTpSosKC;*8E4jAS>`R<7jax9}oOYj{#)9eA>)^v^)IWEn+Pp}ro?yZJ=W>WM``$3TJ#+|X4F(8Rp~MYOgNeyGHh|3>zLrQ0iJ#){YvTk%89ncuW=C8V1g)zF~*Q6D}tmdJ;}9D{y+Z1gDaZ!I#>ae&Wh_>V_N>B&2qDW`DB-(Q+0{?84TA)T*6IT@ixU#DemC5aY08PB!)pfF&JRns~;-=XRLd|s}|6`|g}(hO{jb)W&K4V-JF3z~+F2y7McvM_D1bVc^pyPUCUFWKlB+|#ib_<5w4<HRNG$SikBYAlAL=gLGU)=QzDC<ly{BRxfKI|0e*obTL26o?<qCdI43PnH8xwm%|Wr(qZ&{-vzzojszD$C5`Z7GT=xq~Mu?0CA-OEj~!SXXxcY##1&*@H&)GGjfBvea9ub)j{(}7;y^KWm8GU(%fpPkXhJJ#`CdqncefO&v(FLon2b0z_}SdlUog1?SuANI5)v?j+?v@_lMiG=`=|lZ7{S9!2ZVEo4IR&nggkbayzrGmr2;FL5%2M%yP)|6oHS-OdJKa_3<9-(ZV}Ro7Of16`l+<3Ml>px$*G>{=bRcY6SPEfkWQ1{}wc(keuPxGp-;;>-ne&;Qq+QW83*Bi>#8KcEPftfDeR+?9-=<?S$c!KdSqMiiTqqQWUA4XWVbqxfg=nnj2}2szX+SQ3J0v6!Ej|WUJ^G&}!0psHR!H13$GM)rA!ECK6gPJ)Y{<4N)G|ISJs@PP~4S*%y8~5K4X%QnqD1JBbjIL`;%8Itqjv5je_zHbf;{NFp{}1J+HVEKOb7=*Q(LH9;w72P#MQ^gLSG6`7$qpaRuUM&`gQkKa)CkI>q~ME<pC$G<C3@P|Czm}CL)C~F#WeWY>197)h8$pcpxR!`CxJ~U4;>)5XLGt1I22W=UMw^~x2lCkyh&t#>YFOy275RO#aPh74ha>uSS$mcs046WZJx-G?qJ3?S0xZ$;cj-7glB7*iDA~U5j6X3Or*MG>4J;YpaVOwQd&^?ZcWL&N!6tu<Fs3-L)r*(Q9PXd)X7I0aoC2C}2AS7OF8xxBvu;TE5E9-_<@0DhJL6#6`E}8pf)u+vYS|v1+sgYq2ct@t??gx3Z56xTOyjX|we26n?p!P&oDkmk58ppT&7QMfprOpZk{<0lf^m0jThOS|4GeI1S8B{e0U!C-(GHcg-k}H2Dv@*es#2U5m`Diqz5oG_qcbA*#e*h`sX_QGj=e6(9-WwTaShHZSv9_Fm+hgJF<z*`NZ81oGGp3|o>OJevQPg4-7g4PH4U(u}9rQypIvJmoBJ=&Qzky@(dj)je!6=@)puRPy)8N{-Zhk|(j_x98WU8^?bJ4MC()2=pEsknd*%oW;&(l!^6thn<2RNcg8HWnTufE0iu^l?t+jYcgES#tklxoAg1kGY{ByNa2ojQ|3Q!Kr@6Ss!0;7u-Z4Wa6!%KC6E@2_nCptqb7q2E+wv*?)O2M(0)8+HIV5Yn%23mKU#o-=cQkI@5Y1_`a8-j==rpLC?Lrx*IJhe3AmKcIj-6Mfk2k}uT*E-7F|5&@D9I0@@E<QxJ&1b-vhv+}UuHEv#=F|0M2ay8v=r(3h}GJ3=p>r4X>Xp7iMf`YnBsf~7ET=6<o*#a<ky2b`GD8vCDIFD3tJvi0K4VC*$2eZr#X1GLc{81B{=6lY)0hzi+VYp^gt$<bM0G4m+;vliCzT5dO9NLOcO>?%5bR(`O_3i&}a83kW2%~k>$WN#9+!yI&ECKArV*3p1tV>te#`QNyJ*yb?j?RI-ElE$5^jxzHJn!{zyIKGE!R8T_@r=hQ)utj(X?J)yuaS@_9$$ZRN!vDYF|t-$kYoWjgC_YL9S|2!EkKVLg#JM(B+K4sNH+*YtP);;=46cX%<9>o`QZ$3(5^T1QD4zV-a&!^Z*e|yi;72?gKABBVy)R_+<?Z*)TL83wFx3R7s6(I{yeRv(reGzGD`s&Xz?v!e*wKnm7TW9)LJ=-qv`vs(moa9UE5ZaCA$2tA!^SSe5f-3%lb0&k9S@n?Q8;3X;#@@5`M5IN*3S=B<0nG`4fG1Fnbp$(X7U`@`F_>Fx}oSUjOv0uNz_#L?rxNPSS>O>n6Ur-Kgd`V!kAf(H2eU9k5LN$NG&3C;r)Ax%P?VOTl@k`8M+oN~mS&^txm|lhDzdh)8G+U=O2qGoW8|+&3yDacwE~xntvN8#r+&KCQmVPV(<j-VW;7p8IcIXlFO$Pi<FgnB$QBXC%Do-=VreiNoSGoa#DA566OTjIew{GI@#o2(8?6g-wSj@l`T`xgR!7SZh{b?tgK0CFolRc*o#=bVHoJT<no*Z)J_lKna$@ZROnanK6Nnsk}-cT{FFr74##OwB+|LmsOK$^vhf5l_fSAL>ajYk+aNN2n$_}Q^zVqb#K|ee}YK{iNKz)GYQ5P2TDD;uXVwh<1;Zb2>?lc47XkA4W_^c`OE=Tt;l-)3%Nd7Pk?E?4^L*F;||7v>uRK}2T=Ic9=-h=)HmC01~n$>zL*=>yc#2aG2cap7+OfzzWAOCt**D?9bvsz06bDmlZV?D9z!|nzh$57$|+qE#@T};tc16$v^Ywg;>ijp3V23<gZ6x~qR|)hKQ4O5c&VzYro}1u)8|vAoiCNTcDL)sI@!ewDgy?o7h19{kgF%;TiXu=ikUsoL+w*XmTS;|aAf-aspwY%0R2^HIDRmf`YLxOI#IYO5|b#D#r{`NzizcQ$ZWtL>~f}6@N_)LG)3&Q7LVoBQ*tscSCxgtn8(6HD0;moPfJ!Yg2xQlcAlWVB2}H8D@7KZi-JAB6x~<Cv8=0CkR>==^Zc|m_Vq{y@;@!nQ9;0PAeJ=}P*<@&qwYSlpCVMGu83f>w`h>7px#QPpsMV1+T&z5$Hr`RGpnEZ4E%*apJrz4sMEo$Ost#{UN6ZMW&LkFWDVhwnMv?B-(Sv0p}3gRxxO+x`a(e(g>U}ki2(=)RPBc;OXKmlU8(w$ItrpZ5T4Onb=Fba7-ft)O^<YMSnY+`BlB|W!n$1V!Mo+UZe0ljo4rQG5j-eNC~0PWt418Mcn&2pO}ND#|8f4WBaZ&z{AAOuSs<Cpt5%<XPcJ#$5P=WCMhTEB@sCht$^iI*c^PXl^bI+@LHRZquJIX}GT)}h&xQE;VDVv3X517D0)BAS16WBp?ZABc!auVsK0+D-?=S=;sfJNexO6dq>mh<w`6F^~=%1_`AQjPSi;-9gQ)7s-6K>n5y8NX3t>b(WK<VY@=eJjpvr2UNq}AGB1L@4eRVE)q$0j;O&g+>tQwARVoLE;qswkStXTo&H<xJt_xn<uUU=6DB`DBPKpsf27dd8Mj87i#UhtkS#Fa^=O3IAhdEsI@;qA9|dm<Z_J$zjP0?ax2)<R5%xuDd+dz<}Q-f{oV&c}AIK#<JoUMSx0@x9+8W!n|iWda~qv-S*w4v!w)#kxV0FW@^2qWPxRhkZLR+iTT<{3R?&c|A7Px_E~%VX9HC+iz+}@T&l&GAyCBU(d-VUC*!V86D{5{&b${Tfk{xR=jg(qm<M?{uQxDecTx3W%Rx3&%X?^I@Peq@w&8x{F*XTcy<g=~Z4g@lNI+<H;h|8`D|g2A8rSJ<ZR|RUEy4u(Tih_@al=y?rG&Bcx?85M4mcuZZDj}_LG;d`fx`eH6xKsWl%+thIsnd^T;Z*elJkv`b_#Zn=FbeL2#+&)73PROiOl_Xyt3ItQoCf!98726Pu{{Z(-@#4+xAEh(sQ}4hxV<niN`votM|h+qvqU2vqF`OFEiDSMzahzYzw=DR8s(qmZpHIkCclGPpr&gCpVw79hB|=T(7WO4EpY}m^#<Lzi31!WXI`9KtNe~>J}%Nz<7=dCsrVUu$(HZ0y#J<;#019IzI3fiV$Oyzp^Z>63u&D2jzTFw90KcF7;`403ZXX1jdeEiV9hBF-3jiO|s~~N!sl~1fNEH<##T+&_F;rCf1m6n5Z>}G<i^yDrzEp{Xf?j>9|MNE3~i}^?D29T&*%yEMQf$TDtRQW5jLRh6*?vg(#QP2s$;{$J;P$qP?26B|LPJJ*v%5PtXa~l*O!!vAnqo;ei0iUl&V8J5yA`3FPMayGD}>$q@*j?77^ggkT*XQ-qHYqm-@9fPg07IEoXAj3g0(+kTNc(ZI*x2=EZ=vJDh40?)i->XyBfaveM0(#kn1rd9ZqvuGb6a^>3%2GA-BIg4n8{GMqbN5pVKx;O&dplq&+PE8Ze7FT4@8?q5S<T4RU1KQ@dZ+-qhm=F;cb>l}{)s;C}>SK?!l-H=!y!p;}qCYjVE*@q7tdk=`KJ&<5#~{J0&8;g^<^qikw?(!fi*Nrthb0^w3SWN+%m4$TJdsrVgMHs6qD{dR<rZ?Xntkh;Ky~ud#1<hHy{7`z)OC1|y?e(505**Jp8385e;Vx9zHRbl=2?4Rh|>9eW2Lnq;X=_pU2BZAKS=1R`JQ(a(HcFz_kF{X#tz?d?v?4aCtIsu`7@uJUyPEMw;wXr82wP?8$S}gbs`lmGs`ZdAK@UpQ*B0Ay~-||An3>$D>SJKJJ`)QHV{nBbbCl4H<{Zj)`oB1sTmM`I)^`@y`wy;KZZ_{BeZr-6zm~gH&Oh~&xu--D#c*?>Ud2fjL-ClQ4o-O1aIQAC|>76<Q6zO_W=c_J=5u#6nv+FW%K2_D~7Vin%eK!?jc-hB%`IXK8${Tggw_zsSN6_ZMk*^n0+)_{EnE6GUd(uozO92Rb8`K`wC|b1R3!p338YlRhh=2j6Qy+#1XTJD;D2w{aJn=Y+bsh0n0w!zd7z7NZr^Rf%ZAO*#Ggzs^4)YtQi2N7x8Ygolu)h!My_%bvi~*Ic!wX=jA6+CGag!OonP13~i5-keZ*bQNsQ&U^i$);W>xchbVX?-%e?$#bp2jATAgXqTAgTQc!3?XmWbuGl)IQOA{Dhm{3{v7%7}n?-T5!O3|<cEDUV$GPAG&8{8e6EPQUc_xkTez2s3pzhdkN1_ulKQG%3HD(7p{kA$A^cE%uy)?->!?M<6aQ-5cxqd_wo@=Ap_kvK;93UQZ8qD`(7H9GqoJ4XM99g)0{QIk)orc_HE*zxZINWo%f9<<YSB}JrSr5F=uPq*C>ewnV>Uj=<X$Su%&G0og9os7<xdKYDTC`#d<$3s#Z^f|j>D+{%(`hYLm3NoGkc-MGl%-54;sgt7<C4GQPc3Sv+!<r8C?BL#-alrh1t#nVaKp@>wdz)3@>L>mE1kJWRLKcR#uL<$Qed0l9CV81M-0bgY`;wR3Q^fifK0AhO6rG-8mK4&elaFLEeef@vVH;R9hO1GGFtJsWE+4y{WpdApLpDpm$t>Ue`1Rx5yJiTYe`yZjPy&yu4}HiSH`Uf%kQ!gAjx){cwfARh>fIB;k-z608Z#%d$moi=Z3Sr<D2#xmEHFY5Glz@_@xl~Nfwb>d#OL|1qM1#0IcT8W?^W#oMTOlZK1L3o-1f}YGt&G-`#iV{Jcy%i)2)GV34bZd)?ZiSZfD!)M{!$kewf+h3`GRxL3nDVQm(uj0LW+bu6kl0Dn`v-ZNZ5jnqKr3nN7<8p*q#vWa*8ifehvSCb`zL3QXsSQGxG~_C^Vw5t{1=Ber!51jbdp626`<F@=BPR~YKRi#~*L$<Qb)rYQ)twEM*d;{?1oHC3XTnV|n8L~&!-02>j31>ngc%~VKXFz*1^$c9+WQro#hk5%eC1=VS6+XZq%BQ-O|qsp_Wm@wZ-Y?;=Rs~W6A%Lcm*>`it<`jZ+*7?$YY2v3_t!hLpu7KN~Q&u9Uz?~H~W#4~F4pFM||MuI*|c{q4%E8Sx?*2gq?C2Bz`7%-_Bizm0kC%0Nc@=>J&x0vaUC*FB|BNSQ0Y6!!UAsD5QKgVfw)Br{$wGegLl3yPX*=BJglP%lc74dIm6BEYa7k~Cqbg52;0D%9yFTp_{2oX^IV-M>>VecrK!aBd=rh6b17(R#M6$2ig+p>PGR}G6ft=voBAJf+`Ry2BoHpvhL>}lG(Ums+yixF7;;H`j4nWm5^w_u9|R{#Zb&>>|i6kEnylrq&Z)cpWr<PHo*64GA2=4_3QDb1{7o{zz?yFbIzoMq~O2lE29*x!Yb{=WafBgkhH!?+AVLMr(B7+g@hv6MMPD$7#ZmS=e4V|<t7ri(*dse|<E`4x$+W>&}&BceWsFS1&kph|meAuxAJN?|&w0>KK5lxG(q8sp{wm!y+sZSF^Fk1NQ##M`KX>}l{U!!ef=h74!af6}AytxnOTrm9m3qgt@Osl`3m<`ZpB=3r%`j$iZ}(QA=lSxLq_&sY<q%M1r~aZqErA~v$~hb;alFF?>3&QyI)bm2^OB+`f;*!Gdu`!<f(5i1}%y2==Tc!t2PsP+=_Ts#sU!S2%&?%x_e4Tgww!Zpp4gFZ+s_oCAJB+(D|atz|VXzc(67+%JC7%;%9odegj&6vq8j)KA(E5Qh&S{I>pEncVhHQ~;1bZu(wp+eJPU1nl{u@^ncLD)3ytL=+9ZpQ0AzSuM)TV*$=G^w39-2x3FAk-(vOW+S?1k~JF{~!h5D0cdpzY&{_0g@SEv7&e%tvF9e__LdTiC{KExu4a|5sIORp>H(w3>>i>C&C)*HbI?Po;F~3>vJ>-=3&1#I|j;$;JIF)^{`p-J(>2-#9x8aH{3RLEOvO3O-iWx76W3vd_)dU2I9dmg#I=h$6_Z?)VW{N{7;oXt~%bHMS^N1=;c{Cm#GMm;LOKlX!=~F2UV7I2CrR+U}FG5g1zmNipvY{w983h9MW}dqGR^$pD6~Ft@SD-ku12b0DZO@Pr)UlubFz^tL9s<cOQ9jNWPBKeSqfG7l}PsTRtCj3(&iOmLk|7jtI#xz!VsnmCq>(q*Z$?RVnzR=B%FL&S4-2bS)O>RQ!Jr5CT&<(EUUB=)3$cq66yCx!{pnuv^MNS)4y6C?glLfZSVYf$s2SpmlF6a@>^op%rcYF0f1J@>raTUI-Q$N?RFxRPE}W=UP%-jQ)f`0wRA~cfJR>tdFxgw3Q3}u?z@Cm&MWM$(am6*|A#rwKF7nPkejp9BVRc*$-+ZW+48YKqSr&bfu)wfV#qwc=u{KhXM{;w2ruWD}ia1qAN!rr5}|GIiR<I+(s1X<53nps3P;`n>Y3PEey0|nuwoF-AVOjZ4k5wp>F50juI0Ia+*|y{C_2ipE(7osFS8=XE8l*i-SC`jE~axhXqL0MG*89I$r6{4Ik?9hWrS&6L6wFeihC+V{=gDpt?rjY~f|B)kL+5i|rs>-$@OQrC!B&H{=nHA(V{uQqQ~w<-O0kP*}h8>o%<?%qOQ<FyfmK(4J~>sVTT)sHI#g@n<pSWNzs9gNOzVC_!g=3w{P%r3&Raq3Q4N0kN6vGH#K9>%@#pbiabR*i7WWJTi7hEtKx^>Au5})m@S{6%l*Po6nW)?o+do`yi*6o+p@n#&nQIZ#5JZEzIu#5?S6Ah>mGAGa@nAM)Fq~Q&;vaf4E2RQ59=SHKqJf-zDWwX-#`W`O6)uDJ_xhlas%qfmVg#7G>A}ha)!!uj$X^k4SZF$ki482QKF@aqm|M@_o_&C-Ud}HXw5Obs(~P;F`sII*~u-Z_6^XUN-&eK96NKx*EpGpnLDrJcj)j=2AzQEmW^GgC7+ldLk6JqS9caSP=2;akn?7HfG0b6Jrpi&z{3h)nJ?Vgh(~WgJ(2&(>=8!sWq6zUDrkE*TptAcqcuzsb8$^1^iHILY8xAM22yQI9-_a{nt{DiorN`b=OAKs|I5>qFV?t&m;@6#i$p7T1?E8_)(OYQLs>#7Tp^$b0TW)YlvRt#kTH&?rz!;v)-y+frD`r(Uh)^^uIz0J^FyW`f*3(ECRokZ1SF?69EnM3`Z0BK_21<Y8H(_A}YGM3B!sFfau<XG>u&A=oZG}Dx#Y;PUzPH6@&RU0(YV(Y=CMDOMpE3sBj~N7RjS}g_BBR;`ND!K>skUuBSpu_+5#sW}sN+F#i|{4cisl{7R7Hm1sjsNON+E8$!60*4SnX#>EZi=t+t!C55Okz~Bj93YO(`?w!<K+X+|?mz||vW4<v*#`c*i(T(GZfiirHhKJ;psVBxP9(qM^XF47S^0>gJ1|;K&S>c1H@(83Tl&tQ5Nvi4Vg~~Jnt0OX+oJ>H^H351!gbvF=v`2BF0rxF)5&c_h3EP{tSP26&uL&v{eFNs!+c8Kxc4aT4AhFrr8{hc}g$x;x;vbSDveHPt<E2)Gn>Ee^9T?PAk*XJ)kcglHlH1K=8RoeaL&Pz(g1BBp`idqr?<TdyRoU^SL9=jnW4;h#@;6uML^8~Y&iujw;spjB%cpe2vM+;Je4r@FyB4PpVUiS0J9z;UUwar}d|?xqD8e-Pr<Q5n$)!T4^)T&daN*566j|z<G6(Us@37v^9f;$H{E_={e1eHaLc=$<B@7cT=?NqjOL<}%wi0S6sDc^1jbrRPN(Sv361JBx@PMm+s!|wlCF6d^&=9#;FbE7heUNAwoa)V%fkJd^KxAH`SQE(S-_NFNB<M1nahrhApK}}_=^!gwTYooPkp!Z|3kc2Y4W(sjdiwgKRfG2wo;XNvO9z2WzdUS;BA5s}BfiBt9|^Wd{R2_%T@8Lrcb9?-c&aC_T6YIzU%tC&VX+?NQPR;n5z+($y9CAJV@KOZX;(0+(E0#@2`3jY-($UOVL#IiIm+`wpeXTANM<l8-@i)Y2<x3eG`ol<@r0i67^rwM<a$7Soy&4Xv91M4@k1Cxggc5gd(#Zg)=1Ga09X{{X-tkbCU80JDKuGbFsbW8vAf>3*z3`z#)lYoWLZk=39<vYeen`Rrh0Cy=F3*n843mhvBO;7?@<_F7@16MNwAfDl?@GKic95~Z<bIN=|wCJ3SG<@H?$0lX9}4oZ*_$YQ_3F%l6xRc5X52ZdJIx)#AXLLB3j6DrPaQyp(cV<z$zI1MXm9yXTuLcr-G)1b(Z)X>wTq>@;rY;fplS*O`EOC$4UOqdIa2~x?{wIEHtwZEn<~?LefGQYAmXhNbpli=ygzJib7czo-^IFswmGb>UdvC;rcP-7W1jKKt|47hbu%PlEQX;73~fHlIo`#3z3mhxzJ|q5VfMJ!6j?Em#fvh6EKLOZ6<^u=-`x+ySA2;9IA=Ge$e7|0Q8S&dH&4$F&Nh%==Kni9!J|xt5I_qQNF@ydcoj!fT9N4JN=s+3o!!>_-D#XxrBB)|5o)oLi3)y7%^8uB5atjyKs`Is9cC%;<&7HsJW*9BANDEGrzNxPhID-8sv%HE9oI<Fb@X<WA`Q!eY$_QbQQu6N?qtQl<UBw5!A`_4ufq*bo>P((`ql8fG#WG=nQ><+KdNH3?wH{WYbVu6u~zP;TNqPJ*0Gxb(`}UJom5c83HwhFjnzI=6l7d#vQ)&Dn@I=7w?l9$CNiMHd=8}svAGq7&2Q*@ma5c)O<|nREB_xV5dXA2VC|S@UGeczO2UiS@ia)&MI&S4&rhdJ!Hl~qGB~jY%v*rjNwyz1zedR6sXgg9Grww>e|>d=r%q!4Ch5~)&VXWMg^JG!r<CvUYag9LkCA%v{jNwR>2X7ut(rprd?GNE4G$6<)US3<RClove>|FaPSOxo3=stjz3>d6#a(b{gg6M6y^5mg(C4R=_L%cTLGX!81%3%n}fM4HE*hLYR-LtK%AG>JDPOQ>SpTGH`D|Rh^e0VG#mre&?ov66#k{!Jdvn*|29ZDEAkjln0H5HS&Mdq>-xppmfE|sPKtM)U%nQ6Syl)@jLFd=zacIQP#fn+s64{(&u2ZwG)XpO$z=?$WSbmqrIa0vsMv*>JlW@3kW=?JHTxP$GZ{ll*cTna`A7ynA*w>MJ=mM1Bet+geEnTX=X~8$WuV#Elj_a?o&UWKc2`0TTvqImbY9~)*63_-ibTq9^<?t>V!(cB%id?Dt~j$s|BFxDeG#Sf65uca51>E2evkPuIBy$o$u8%Cb|0z`rKVu8k7xKO8blk|l%-0fJV*&TPY$jTm0QbHme>W0xMtA7v4q)}&!s9(L+GY|Ae=ddPLtZ4bzD3xfq3j?7u3R$`T$R7Qc1?;C&5JVh^}q(lW0z2o#%%Vow$ogrL}K|K&0|+iPuc587O#=dq`(mLAZI3u$wT@hVD)h@xZ*&M5I{~4{i`I2Da!P!)yj-?p^$RSDZs(8pE~rX07%{Crpi?Si80$O^euWUm_@;B9pa}F1E?I7aAkudWTHYVyWsM&%JAPcH}<Xj;Ds9n%S6Hf3a@3m4-;U7(P@;jzX0|7QwN<Vk!VxW%--QF1DNJghf&`SCO2Z>80p(9VPUf<)3|shRzav<|FJzl-n2TvQW<i<kuq375Cj_dS98qRYxbsDn15$o-1)SgYM_mR<)}TOck7^vYu$=C5=~l8}}RXGaci!2cinBw$Tim^f18Lbr_GJO($h%Dr~i_gaLv)225AzE&;pt!YN;aH<~~;u*X*pp%e!RUo>$I_)#_{E~&5-<(Y>CObG}SDaa&istnF(2`wL=E@LSTq<dEms#j5}`7;+X5T6T22AwgCRA@MN%Ap|~=*nazgAFJzwj#|hUCS|uM!y+uIv{U3rZYgn(Dk(+<=EWD?<4&9g_bsGn{aGJAFE|_YoTpI1W%X-#Vt{4_HSW5u`_7|lR}+RWliWrN7P$n8TxI09c}(Zv@yY0tAL}^r#%C60}Un7)tSeL(kIu~17tff`YPghby{j!m*KweIj*>iswzPgrDjX^A!@4I)zKis@Zjqr{(9DuIdjl9NQ>}t<E_hH=}OnnUs@v_Y=y|20^oWbR#+r*_Jdr{X;WjyvxgXwlbid~64L!f_%X9@zVX{u?TlYL0EpcmcbKS@84xg^zE=Yu0U{Ti$V%VYCup2HRgGpBZ};KGD*eh}5&@%hHV&9|+Ptmn?+Y$$fj2XD1QmeND0(UWs=$svOW$oP6cMXdv-kYH2F|r^O>2N~*<)~AQm5+CT#4g}HpauUz;jIDC4Mr1pWgC(08Nc5wb>ses6CkfupU%nDE1Tw41|IlU&H@oO%Osy1Q6`~HF{ICc`+~<_oh6`(5LDyr~ZNfA_kloKm!+gZ6!rmVSwLk3`o^dS>)Vb&KKR5t9Hbquf`tSJG?M5$Nlr;8JbtwH1jX0{jph_!F^YT&^~bWjroEr0605r;d}IY*B=B&%b|Jhnw*_od?opgZKm)xv&NN{L&G-MIlbMdR>p}fZAw>+ca3G&pkix_r~uoUG=<De4Rn&VRZv4_h8hYui8v;Z_kfxJX>%f8!kF+z8zi5Dpcr#JT|zt<f!E{S%SxjeN5E0Amr=exupudxc5bPKCS?^C6C>@V*=Phq%-9T@^F{dAa&}BuC(G3#)L2=FbPGjhWo4IPuRtxixzDox>4ahf&E&Urfe37I1J=s~I9sbUJnh4pWaZz!EDj(jV(m?2p-G?0b)qXr`40E4^*fXu^9$fq-iKJPoB9(iKt;{(4f|TL@ES?HgIfQH@aXo9FN1Nw_5N*`^xkfs-Q057a%*aEHToo&sovwDT3}`gwso_v!;{-cgazP=Mp{5L3$Q_T0Wo?GFv^d?AXW|#6+uz_BS{2!%$maV^000$vVTOfHAllUy1Dp5){Q_#nI{m1H8;2`C6FgB=tP5coli1B{wDmO8hj->if5unMctTEK{B)k{lhB7NZt=<O>#3?UMr*&SZA87Sy7YgGA<KPq+_+YNf1e9Z@S-jVVRo1BDs7dF#Zbze!BeTHj&sB;$x__+0CdGPXTkYU4<vh{q>u1B4#jkGfuVuskEreE(HQ%MFbU1PD72Y8VU0UYnKj`+(MD2r$Ml(&}UvRg##vdK~1{#1Kq^wB`KZ5dSCa$q)Wos83z8(B;3685y(dOO0>O3AUsL3Oq|Y;q9^>s@@R<ni^E&>6`<Ek{$EuC=eR!MxhiNdy0MQ)Ae1Ap*6J2Z<|si4GMgfh_4NZye%0SK&&Bcb%z5H-xGuzX`@TIa@_>LFMNe1gBnu1t0D|0Oo343Mmg`G$Q49GrA<Vne(TUrqt@@U-=Bsw+i-fc%W3Udn-`xQ?C+Oc(gwcqqkdT8x6>vCVxi^#a1}GRO%;0sN&Ccj=n^6=u!;GkIR}RXBfZ6#leUA!$PVlM1h<7d9eUqG(&!t%^38b&^Q7I$P5D4Vvj-^z-spn87V4VU%78=hEZKvFZ6X$MEn%C*apEf8wR*?I2ki@XB$b-bx4_;(YvB#z7`$hFBmx6Wtt*L7L@9?IoVPM#RIr!(bA~Y&ov43zMW*09StFAyN<w{tc6DLFw2wd7jqFx$@S0ZSWfq4qTC<!P;790!xxuskqzt0esjSZGZbh)B8B!j;Rz7yg+fXf(Go@hkClWjHkd*btPWoFV!xO7maS;f7iN96DK?bF9NL{nta#k=QLPfNA3!u~%8-*7-_jnILB0^8J(gx**voVmQXu%oq!?Q6~MgHl>_0b_`Qr>X)6IAVn_37;?_?!&N60>Ou%!$#+@Vztzj?)yOy7^_;!C$g@&rUAl+m?B3+xqYJj4v`Cth&*Mf3c%pM0w_Qgx3kw48hN7_Xn*y+B4_|VBxNfG@DxiHuLm^HhFqBj$s2}&PJ)(A;QJIeJ&YBUQVH$`ueGkQ%wvD8S^t019${`U9oSiEn9P(aE2Og)Q~orj4oi77JgtU@4nKO4;b9B~^u$!CNT_1vlf^V5Ph?+OQ>%3S8geaO8RlMJo&?!X_p!HHNni7bQDL0LUN#GRdii=&bZy`z45oox8hg8Co6BmSe~(@19Smz3c|y%qVY@-iHSRJw@#2Rdr>3D!z2jilv+3;T;bXDHPnCWB>L`OMf-}DwYYnc?1IOKZ|0+3v$`3^B^tE=!(o)~0>u(q#A?oUJJ}ed4yZH?eibUThePuZV9`Vt)JM@PbG<FD7A{66B<4DAzJ3C7R#a_*4y;=76S15YLf}XiQq}iCGfMu$DAISt8QUcvVkrKPYgf@}V$UB3Pgg_Eao8o-pvpkiOO~Lizbj>kyX<Das*H}*!gimbrrhbQSu5}jvqD7M$s>Ll>f3n<XwT}7|)tpuXQ;@x4)w+fzYCm3;b6m^(@d#R;B3O(k1_g_F`U2sEij}>ML-RX$Pg1FXpQ9A*v`wV8Fii7^K34Jc!~pgGJG4nsfIC$~opxsG4CyJ1!`#9Z&jIt4q@N%%R0zlabc_&%R1(yoAp&B_tUefGTh}nzZbZ3P>Gn}<@aoWE2GpGMVUh1OV*R4Wb7JGCyh)i}16SD`Z!FznZBMqrew6rGP9n-8pmKUQt6s{Vt9z;i(@GsqFj6q;SH)ckKII0Trz7Bj?P=$f@_Gzjj1l`?s`Wa^dbh~Md+aF>;qBjOd7Q~1D7+xbl5bP~KqA6@Ghu}~oJf6ni-zS6NY1@{<YW+imiSQhTnRSKRi?OKPSTP=xdODe2l)dG+U;Z;<qKYu%T*|8KR>~G-|IlemlaZIN+;kH!c(HOf(_d^MkGpo_#aiE4^`z62EnNpL@QgxaU^&LS}ol96>~=r2Xv#mUgQ%zpn!?5y@rZBi8El<poatOeyKpZ2SkQF(ph<n;3cT^uFxRLJ%pyo(YQM>4h~>|F}fQ8qJol^O6iNW=lS)yI23CuKzhUUvnz;*%Juvk;Gv!z^E_YxiN{L&t<~^|e}dk);1FMLL|7_>2sLvfnk1KeUcEons58t+t_-;2{*%7b5E&ZLg{0Y#=xx5a7KenV%M>@%B`7L_zmhkFeHxIPbI6MutCPTEcBz{?Rejiq5j3yJiPxA96x#c5D&(+GR{;O5@_Z}^eMtPpHvV%A*P}<YIH?80$Fl)3aNuN<vjv~3g(1uLl^C!tw)X`V9_cv88>4=k>6`14!gIv<6=VL4{}-b+-YL$VE782eKz)WEM+1mMXIyV2HQ?4$A*D)g26b_>*QhC$8p6|}qx%&Z&AJG+p0QDAR^DofFmTtHK6SCw4C7yXGKg)0h}lYpG=WA~y_jHRUXxTExOJ)VFJQ75wTD5XB;!VM642NNO_gBsC<@+_4qF3bN{`a{csa1_bxCCpC$Vys{|-;$0z8WWkRQn>mK|8hf-`!|ffZi)jF0=S9{SrV^4~|pR1dq|;W68(hcn{z03(>3La+>m-vMY%`Yf9;^o3^+Gzw7(-cK?{k|4a|)XHJ^f=eJ_y2kj+50e7acOc2!WjwG6Yq){lO-j~2TcA==8{|Q>hT(Z(t{Bk8Fe3EfF9{b7Y-ajamM>4-+`gb^a)<$l01_E7T{_Y`qqM0gG^oVHmQkR<5xh#_yA&FkP=2Y_yaxojabZkhf!LgAnwvLRdX`)Hn<#r{+JNNHI{Y1^mDJ{Q7<7}mXl59lkI`N(ex^9PZmA92WJ*r7Y+VfP+#PA9QkKAf<MWTm(i$K5&Zc2M@Zqr2A8QS<7#fM@ek^F=C{t+zJbn774Dcuf3tfP>{dFRnUrZildCJduP@sV4GHZ?oZszxYI%qs>5YCr~azQJ<t|%8MX`>Y(*$j~K3woX;S^S`E!z8f8=0cNV^E&z8p|>f6IgEDepW32J#G~v-0R)nA11@(^Qk8fDdR!>o3YJ82KolbGTjjuyd_5&Edc;N=@%7~BcPk!8j@6t?y`7;vENoogbfVY1luI+nYlQgrpp5Z$iB7kpu?!nova}@|X<h0Yf3=&K!gD(6)pd3D*R_Vx`p|yKZdz@DK`8k2tu^Cb&s6fjQ<A$eXJ#rj<nHTgTOT5`@;!p+tF)GvJ-1U9s&A}BXA}xrUe8}IvUwVy!DrvP7<mUgn#}~Om64afG_kkUW_dj1T%QDjj4_c0`y=%X_l{fsfMkxt&Nrk_o{8=d9fVlG=GKES$9_75%OhVxXGO!#=;zQoK%J_84+AmKuuxYUQ$Yg^rs(U_<?j4?25+tgxW$K2%)bnN3yOW(hn%%xai7hI5LC4J&4Na7QQngs;^cis-HtYS*b)QfM{<~l3f6X;4*j<h8Cm!#qxx(dgCx{IUXD+ISrS<mdola5<rGjJneAv}6{0Dym~&NT&I1wH@}He7|9!7%yD_#`Xqteh4UwoS1pAyQ&l#-zV;oa27*J?QXH!{91o9}(y+5)TPFyt9(g2n-bCm8H2n9|n<j8v8dMF0RK4bk8LBX+w(x-cANnAmj$tWnsLbc5)OM739&M80b9QZ2d@m?j-c&`<+SQ+wD7H_enwlU=Geo@|T!6>?_Am^Obgcak7i;O|pKJT31l(w)lk^x-wY;?}A;1OcP{Z}}f0W8Ja5g_P_<^EjHd|r-$NAf#N0Fu-lZW>|;T)sCM_yFM=!92=@Q+Ww!!^C<)OqT?<<I~-AV()})L)p<fkez&{dN|*r_0a%J5-Ty?+!)Q=Q#yg8<I_kt*#qhb4-i8UcCE@BL3CwQ*v7LPpO@#F;);~lps=sRM9kflw?yJ{a?^=EHmE*el^9vWO8}O!RbCt=blTy$3m)eVN1_Aq(uT1UWweu!7}1|0OX)8J(G)}WKw~U92;w<CVyKV}zOk*fbjT0T%gCG-&c~2XQQQNOw7Nety%1*H%ugUNR8+>#95U)Zf5V?sBXMT+F4_?73fcbOHRyl0kSQ=;fUnO|{c$tSgqCh7u|bRpBGD>i1kDN8Fuv<mk3CpW|714gQa$`!S&(rkVJG#83+CX#l)-%PW_)ES9@5tQV+`Jx+F@Lf(L(6=MzuM;R#ompw_{#{oSjaG;MSWm7|w}PDy|#zTY77)#>E0G6VufzldNNDX7tf4y87-y9frA@{hfSVI3D@n+*J976w)qRi2k+~@VdR+=nF|AK*jF8lbvGWli5^z2`$N)^rT}mu#Ns^f6au4vm6&9lA64-Z@Qo(k7~$eX*C^!3?W+j)*lZVI)yR_5!0zyDNC`PD*Rzf0P|+$xWmi|C~NYO*#OZM7nX)t@p-;F3dqKs+2d3%=GsamD!{hLdG=7JIFJxg&<&Z}dPgSs(F_dh>TWdITd-3f$9-PKl>!RgV5mO;z2g;qsXdTvEpD)ua;lO1Vxz1nKk{ZiM)9*Vn$TY-hPonl@T@@^c3S?B4bp}rkzg+4gL1P)U{7dys)Lkkw!DA`)b0)qm&p`~St*$6!C<+Fh0LMa`Yw<F)`No&EOxxl0&Ryrkem~~Mv5BAm}`_34Z4-2(<yda0@Nhqs7S*@qBKUVXGhH7yoO3Wg-v>p*CCP870C<2pRdpj+G;xA({rK{WV=NOfbFqxBsV)cfw*6Sct|jgYn>TW*7=L`a{9pB>o_<C$P=!$b=DX~52ROiMo+9s1^xLh`_GIcf6Ucx{|}|E)*wn7U~lDlY(L_S=9mkc`80h&&SDKIC>{Yv>&_LxCv!r+rY2aa!|LsMZ#pOy25@%+XuOj^hOD$;STVoH(9Z!zuX7da<>=r@8w%j`N9ZRi(KGzMb#D5m4aW@Io42yqL&;SgB!9IE3f&ZfP0HvmP7iQ}zE$3Oz@KxOOYO$Zz&WDe4dqzI^e+XI17##$qFTqz(~L?xo%aMMYkkg%H#G=_g#tcn5R$s1$`|!C+67Vnl`YkRLAoPExnRf&1#B8oIQ&<+9FgWv0V!IAQ%WJSIM{4I0TC58QQ%TG;T6_dAj2&D44uSCVJH>kYsnQn(86PvpyW`di-J+wy8FD5V`b{a^Hf};ED9nz(J3D3R3j8Tl>U?=LusHq4qAX!kwhW}#EjlX+Yof{=!oc;5V9MbMFRwm)iEaqfvva&6C4305sRA&ghY!AgPwH#$Ov*};1*aTg~oO?sumCE#j!>{xQ{i5@P(&zun`)E(xJ^*tM}zms@>V{)*-hRrKU-6@!8ZD5%ij?=qi_588pdFOQW=_cYzUdP*CHWVHyOjaP1OYio##`#8*JY2*Hg(Fu`}CbaE`c%WA!K;NMWKr-8itUcnE~Z4afWr<)s;cPKQXN-*e}NZ5xOS#RIhnFB(7T{!MU(HE--Qnlz93FDHoYeHkoPJ#>my8!F%-?gRvG7jU^BW7n75{uz9i3|Y7aK^>S*1RA(3$&xctg4dxmg7)DK!yFqf7TpP<DwLN;dnP5<gg^m7n3Z7H%p3SsKtzuw_n4^GEtJagp+V0S(Xlsdc+x$Wu&rOZNa|&@twC{lavGjK}*|_7?LV7qRbIvyE0$~^WZG$op|qW)<%}19s-oNHCj5>&gl|07ouP!?}hAWdmw>S%?<y>@B=(c#k-G_=9SK(QtAX=0v59pyQ(QQJQ^8UF6wVMj8%WJc#c4nVH$NM;<Zs))$3TwR>;Xybk_-HYF`5QrivspvzYnEuo(|h6A4)Mk`zjq@8?9AvdO45{6<XWvH&<t4U4lOVrsKZY7KWh!s2AA0({epj?B~<N6HoVwBr=`6waN-5tZ{K8!yH7nq}2_V&f}`ZM{Qm8HNi9JpvwBw^^2NHQ3VL&)43%aN@zbHlR&oFBI^Y%LC=Yw$zqCiXxIz#osI=HRD>3v;G0=QHkAjX_eLk{>`xb)U}n4&$Yy=^B(hAW46*Fd=le`xY^db2@G(*{TZ=5MboHR`9QBSM<sW73A6}c+%kt=oHVTv@OW@MCTSngSNrJW70sNk-URPQ@JK)5wc*Q`Gh&(}*PAXn(clB$Rw)WieEb!w01p?B<1a{FgR8=W2K3AsE*Y^dp%NRdDFOppx>_#pYWR^-u47X9`V*|79so7=8J6^dW0cHV?O7Ux+lh&W7{M<(#NI1qVT5<%-#lVolZDjL*o1l~Wj}B>(_grZrs)JjFpBj!=q8<Nfn~1*qeJv$L)j$(IgLnbtV6U^QZ)=vXXbz8$m6>p%4ckEuvZ(sWAP&XpPXLB$TeYe9<p*{y#dk6u`bv2jv59k@kL{OX}M7Wtw=PjKKJ+9vZMgwU?R>cw(s>z9s_*F6IC}><}2ub)Zdn48_@mIxuIfoMg^*a#hdN^h`!xDH+<Js#H%L@hd0>LAQw)OA*=I6=eOK3GjE!NkoExCyQPg_Dl)zdYB(&`gLPFcTdF7Ffy5sZw$Gsno7~;|D|Qd`*Hp3CY^%;MhV;X~e#(_Y`xSn;*7c8wH)Dya#+~u>@TKc&z+Z&Q{uWX6kDi@HFUGRG5&EwlsI~<zmR}groW2E!J&b3yuf4z#JsUcJ;;56lpN+YBp;EiG0tFZIa)GK4IS@!b#<)0oo_jdCNnsWOw)8f^xm!XC1H!7g3CN#i=2=$GlQWp69Edc8@z<k9+Us}b>XPXg&)d4t<VP=P@DYt5gtVN?uSO(}Z-Jw)NtNg-A&#gYD>~%i_Oxa}$j9rPn4f3zR4mHsuZx!=XHbJL{$>-VR^fWADhDQ$ru~|Z=bgVIqh349O!5>W8*Y+mR{C7GDs${A5iHUmCA*;)E)>R!FyI;jJ3XUeGzXwI<eIvcqgx&@Uuk;0BzbuZ*F(2JnF;Dulf(u!?hC$|9Kf2yJGmg<z9hVpKMG$lwZJ=F68pJWJtd0b(9##YIDYI>acLY%W5JiRs`3Dl-dV@l-g!joReX`D`)&5iHf2Rd1aLD7zpH55dfrHKhOFBdcGy+BvwC$b?AXenW~~S<^e-jRDDrncA#?Is#4n%OR4e9E7SdmY3GZuAQf}k#jxI#f`cdPv&zi6$$wATOGNYnVHWQH9MEIs88ic;Xc`8Hq%e4XOzaZFe^+$$Di4(@sd&AOGhhI2QI%)83%A;$Y&?F}|@2?(n{MC<H4X5m@pe^-L836iN+hkL(r*<PMt?8Gxg}DT)&4$w&nv`!mYKC%PQmgHv47}78jfQB%e~~(JJ++o%)}`Lj2fN|&GQmAVf(iI_=csWXP4;G1454}R=)t|{26-S$Hq_t%YFpF~E&y*z8*rEYf_Yu=3;N|e#^gf`b}WqN?fc%aP%M8+%FN89AqoW*A-VKV{b2>`0Qdm!02$0Q7&x*!8_Q-YA$o)tm&UtCzj-nx-e9n&IUY`gm}vDufrr9DbAXLOvpklkS(1OFt*_&;M<g%8io5KB(HN+}nGWDO`=<i4e(u{=*#LJ7cI;KgnwO7*qAJU@OVNnFcgt{i_`nCVqz@iedP<{I*dL#?NmFne&ONzPod;}lomd`IMzdt5$iX-L+h+U9UeZ9|O5W9BN&!UKf@m6<5vv-}Oe1(RJ^QoOU{3zn(toc8D2&I*WwzX!mRWkb_WZqM_qN+wUB0KAOffiDak5J0j`c^BwcDk0rldP6H}rJ2Qi25mnVtm-g}gTHJ0l9r&ITWVg;;D<Q`Ph}yKL;(_nT^eKP%^ms`f`Be$mfG<VE^ftNU}om$H$UutPM7LjX-r-eqHeXdsONSU@NXq%a}EhWSQzS}r8hTaEx7*Y&{WNa!;u2s|0IAM3~aO!pv2q(c<|kqZ4eIjhT*6epulY9xrmK`4_hnTS`!c_0pI1Shki3|=z1E?}xngla@(m-AZ6#YxWcGH-AwT-L)u3K=Z|WtzlQN)?!y6&N}gJx}D?=)_ym_Z5~#B7RHeo&?zbIeh6;yjl-J_pMq>xi*sjV{Rc4N{IP^DDHpK`aGpbgdL_RN<qP|Z6)rY^!-2>G_Cn}87nV41PZz}?BtJLbGsr?;9jO&PL&)bo=vipmT-|u>(a1l#07^R&a%q|c0<{hEjBv}H)aApTIcaR`Q!$)Y%q=$FZA`wlh_<MvQ0n}tlCa3Rbl^@pePs(@@MK}ZFP;PHi=|?t4?2Oi8{)=!$7DOK_CQpEbumOq!>&LPE0^xoiHI~dT8;<rVGF4b9`Eh)cBS1oLPncR&0b{qA{j&W3O-|S57RKTZrTRBixv&ja@g!oFb<(zFjSO5-s5>u8r<8B#H&10=uSfKW?TLOoT~AQgN+KCKC=5*};ic5%8}f`NiM^z1yQzL)>GX%XF2)*jrKkWo1x%LiooU*NKtjqEjfZ=??`~rc^ndI2$@I_)v^ZvcL=xHWwFF@x0AO)tGfMSFHY-y>w?@4B=3lr9QU&%aAc*m#;dko{0tykXOS*Niokfb!%uQhVxQ_GA^A3rOqWoAx1|*ou|X4^FSF0b?_qb?DQQDjlz@kU5Q=l=-$$b=jJ}!QiA4V6-mG)L7~R2AC2&v)6C}*i5IEt@`v0`L({<gRic}FUcAeY&Gdx;koKDckko4`)rE<kNI_CsNtdq(S1CPSc<513c!{;F#Pp4o#z6t&Pyied5ldtOfl#PPIgEK9A|U{hfN0Tdbvq{}PW?=2X#weN8~<L!vt|PDp8|W+#CU=lM_IiS6!O?x<_1Tb?C=_8G(4@-`4Van7*9px956og-xN)Bl|2MR3zp!Mhu&=XdMkz$da@-oH>yzFj^G_;v07vUHHC288EG7v%Z-2-mSWaBAU4gbut|o|pJzmi1|vdrAhz<K96)^B_oW7~sEQxtPE~f2<V6nkoCjI(n(w#8Eca+z7acmuxmHS8c5q6b2DSi>CKoEp+tr?WZcw-d7@&2|{4$Bl2;haw&2BxN?_(o_mQkmd8nl|}uX=qstGdqzMbLmk#(**c1_4b%4@*m=j_Yz|cq%mCM+dB(1G852`IDOt2o@O_kNZ>ux+0>Ox};ONRTdP0n#N5GootY14*ExMaEop^^tcfTkXnpF!k*7dC_EpxrI+Yg7AUuh_X1AyB=6NvV?aQ5AN+d%vG%j~+Gp|Np?wRK7C#Uu=^i`RpHq~sApf~zN=o#qr(@RbBTj19{3DvO(70v_#^7A^b~SboXFyJacDSsoQg}?cuSSOm?O1M(9fh8zbr*vTBb}Y-XxuQ?0`Kmq=o^rdzf?0djyS&zNR*C_0!G{;2y|DNwjAZb-s3fd2rUqSWV^b8XA{si39Rgo-=(C36JJ115mCzINt%|<NiE@7#c(iEr7gpn=xwIe$>lNU%t&(wQLfgdc@rteF{|X&xo0AXRq~t+Yor(@QL!dE+s~PH+6IzOa0&uz>O<IKx}k@wys3^Pv#^E1ogVKKMRt$^hBrBNY4)x<+Q6tPJk%;RF<7Q0KC7q>k`Zn>q}nMY>{1wTz>iSMIPpHK2)d^wk?zZXnHR6-=&2+g_3Jop{d<r`=HIL7=M%kFF(pD+Y9uMl2&rB>ARPuJ(Mq)rF}|@^*$bvb+5d9{ujLGUhZr<Z#cYbw&6@@DEBQ~Gdr4Bw1_{JBQ!hK!%Fh<{FbHi~>9#etiQS=mE>m37@oLl0Kk%hB0^=(=iRm9jSB~b`C``@@n=71UzzEz5s*1`&1Q}v_h_E5tRkNKcAx+`eiMyBC5>P!7#SozPZ7OLKiX_EM=?~X$vG1M+M1Em?u#LX-%pzwz$dHXR%nHkDnNzRg0(cnXt8=f$ubpAjLvkggvli-t=W`u$Q}Ti(u%X1?{xdwMDq*rk*VKPWCmf%sDxb09xeED&n?T?t{|Hsq5}5Rx^95}XO{!r?4PY6V`hlNlm(a9+w|(5sX!SGm;Z)VC{rs*Xn7)K!I6;jgJ}}gh$dvl|XpH+r;zMrxlmg84Pt#|@CoJ}=fSv4T_XvgiJ8UW()mGAxec#*MgyGj<P7szN@O-bxFMq{?0Ju$hf?AkeX$sC@{VfiHa)+&~fy2#~_+#qrgDj;|xk!(~X!Oc{!lqgUU~YJ7DoqS&+)#@Q<rS=dcA)?&%rga-k#?j&lpS1b-~Evu{~9Y~S>g-1VL-T#;9I07r`er9CYW7jNW0I~Miu`%&!$j;wb^(5hBTl-c?OdSh8-M{^OnuxQ+Xy{<6$#`r<;^58DlZO2t+o&LnJVp_+QotPPAL}H>XByaJWyg%aFC(7^oc0r`m}UPBr>MipHQ1&}cO254Cc)1pzXf5R_s>4yarQ^^UB9Evdh#(hS|`-PqNXAD)OLe6b;GW#3^&YVJoiMW$ScYp;a-bXMid5VLl^WM;gbykp4ZLcgy1%gGC?o~KvAaUUP*vRV7~v^ykn%Z3sG$%~w2S<j8R#?E%^j5ku(2rRC%DvndyeJCahzHE42gH~BP9DN<MU4KT`5||o1Ur24PMM(SkL$vM(YA(p5K=#K=w(FS#7}DS|l<VNJBjk78E}#|6>9+lr0mBW>#iAFDe6rZuMjlJ*v~*N!IGT%dT}5^?5T1^n_DM3J{oI46PrcGF7>^)B`1OGWfjI3e{rn)~um2n}(Cg8&+>y{0D7D{0ZB>rI<u|#cyI;at{!peoj?&tyJ+%XJfN(ymYEH3wcFW0vN1UW48MFjBdXKKFaTyf)zIVOUZAD!mp`?6*B*+fzZOG~v-3CCPOn84WOkWY;_iw{l&pA;*qDKTs$6SDqGUpW;fX?!6X1S)q0|D{jiebk6puWy^F0DS{dXD(@F$T2!P8jEb+asVk{h29@R4BRQC7bNNeb^N0WmOusuk8?73;lE~T=)HIZ*_Q5RNp><BYI6n&5WYT(D~;~e8xC}n5z^f)!!elO(MuzL(Ro_uF-IaE+muXpJC7H;8|^M(Y2rNL@}WmvUx^<&nO@j${5ANW-d*h5V<s?N79?CB(LCh-svP0SAQ`M`Dz5}9x83pr_sqbGNejJ@UT>mz!bfL+nQdwX^eUOXjtjM91GB?gr}$jmjAV5wzso+7Hvy`XuTkj;7yWe>)C>6ee%Q>5cdmbqI_n*26>~L*L+_Ki}7u83d#)%pL{9V^h~p3Rq#)d?VqOU@KMxb`Z+%=_spAsF{EnIza}^$l%!x77(;jL8a)h1338o%Q%cU3r@{CN2l=(HM$s!=zOIrA96=FoIaaM9idxZIKXF71*Rdel%D78^%#2Y%&JDIxwf9)0>@u!kePSSatQX)1f|$tm^2!3?9jyIoKR9*OvhZxwcJ8!(&ew3Ioo-{oNJzlc3WpeQXuSD;ElAZciN^@LaN!z&TP4}h^vc><12t{k8QoX<+=soCKD=pOyxS4an2j1+BOn*iK{4&NLuXj*)=RMf{6~`kFBhwCwGgV2JIo+y@s<(Ew0xa9be*hG*Vi~BkcJ%c$%VhQiF!4F4_((+c?*{zk&}FrjOT*0lfa-Z>M<}-+^|qNE%R2@5L5o34UlFNVrl~}hfmU-r<~}4f2a&ZqtYAwM|EKDyn-dLOJ0JZr_S)~sP_pAyw;-ADg@kNKwfhJ?aH;a;pOJ39NzjIbgVS`podP=btGO6NJJvXD4HH}oYHqWLV;A6^pZh^@C$F%2BRJ}nM_WhjoQ-xM$QY;Ljf*;fv>@8KYj390oxd&w~PM;gyfUq6H#(QJIQKxQDTR7BjlL<M{@=qRv1PuS5z}N`7_$RgzhyoCxeg9Li@}0mw<spX>c5QgxQoiZ_H-L!b4hX4ZrGQr7h2+kVEHn;wDSUYiVQIFnmRpU6io5Mz~{L-c(csI09#=z1pmZ66xh35Rt{p=fGGZu^z`|FGgNaJGlV2;zMl5VN3@Z*p`vYjKKV3umhaJrTv$?ggjTPUmmaASy?I2oZvJ*po0m9Tw6drBAnnraO)v>z6A6#n(ou4khAa>R_0i=^HJRNP|TX7w9d>P4@*QLur)FwEDY7mIWu5b^t$fQ7xIu+J+v~2R=$}9J-u>J#bhnAoE~0!u$(uIE#?A;r3TLyJ+aOHFd8%0=!vxY-c|atR_va!h`-iHswi<=a^slNR`0Zhqu6Y@@b3dec7VCZrQUQ9WbVKTRDY2~o=TtRe?!4x#!RCGl%<torc`23+H&Ftg^GA|ohxxI@~MGWuyCjHnb319*`9LYv?PrfaECE|6yLf?|6c+|1_>}iiDrKEHQbk{U)BsBh5~rI>&Qbe0Li<1Xf+J6zG;n;8Z(HxmhN-!MAZpVIcS7P>y%OVJ6`6>yh%b~by59Dtn;1;oa!b<Ac&ek-WDEwNuQDK@Qe9iou-Y%<Xj~|Vn=h4|9Z=9tfJvtRSN%kf*4PBxTO;#?RULCQz<Qe8~xDH4(FXVoRKkDjnW72oYk=z_EMi;XW=ewetjzhwkwYAgyPz}f{Grn=b9}UD=@0U%3&lZRFmEXf4&jIw5@Hx>I3#!zyAm2hJo<VNDudHF%hcJoXl*{YWYQdP)n}NpU+sE{iCD@HD+{fN<66Yue%wX<|u5>A%l@I@A1Uk&)o<rFLxzL3=tdL!alk}16~2lIuVo=PP&2wpQJqz6iXr=>LGa4K-;dc#nkT%L8&?3**NF5|Fk}tk97EnxyJ8|DJL*<o6uzsYiGlbnW@Dq3QZN}taUG>C#;KA{5vdS?f=Rlds=|;e&M1YzRXqhGc7$7QDlw8WgrD`bAC4=G2mcf$5pC$aiEPjN<e!+7kt9{m{Z}NYxXq*{G95hH!*3lHsbt+q6dp7q$z#NW81}2)H{DjOWnL?Rj)-nRcFAJ-WIqhgm;Kukn2k%Vjw)<c%Aif_+a`o6BSYKALy2|wf`!m1qx7Av#j9t8+f^VZU~h^Pf`Kpc_0Q<&m!I=kN4>H&{Cu$Q7-=QzyLsr5I>g;l|=H^s+Ya=CH!Q@Zw`B&ZzXBNfSsy<3rh$mxeG`<!M{IV<(Srr<N4t_N=wK>IzMH`4717JO6-Wok=JCNxXUn<3KLcPAZ-*th>S4(*kQ)3wrStQ$kr(CYpr18wN+yho1c3}rtw!y=n#NBWUFNw(1E^F+Bx|wh+{m@LLHB5bcVtMh{(wQ{7&k{ahDXw(B^X0b48)>R!}G{{VBXXA**L}+sg9A25elOIGzUD$wXEDB>7nLK*KmQA8ns<Wp?)(z2Z7|Ne|iOvI;x;1C*|!!hAk|r>Z7C3_&2|A&u{B<B}h;zz1ns1=GbFa5KBcl7hR!rC@zPtBLth@W23nw5@D~6zCQXW=K~OdoK8X=$(5)fLB2Lokn(wHm;Yhr+OSOx#CPj=_?E8f&0<kCJaB6(z>qH{4A16fu2yN3<a59ZLZ|Wce*pN3NMzx2dxfd2sgpqg`#oY=x{&mma^y|@d=bypg?!p5q~FVR9lCQzD$nO7gZ>wH3DZ!okJcRK4V#Y;@u>E{>0V_t%C!<00Wpq--&k9*fmghe%nG7Z?ZcHNE&ZvVFOxYBdbOfd#H)pv>P=(=ktvUqv%FQywMz~(V^wgG>?xOT3f(9>w}C!A-vn%)(G8<p{$NdJfgJNaS<&)Y#T^clI#0u&mX@dlum69GT2?8<(0qkVDiTeTLrUAl>Ui_FZ&na64HsqVOAO;1v+BU>`;dhK{Y(vQeM)014)~q2WHQB|5``ynbpUdRdpKWVj=oWy6dSd75<c4-<@zIy(IGma59dc5;RTgr(75w#2MoA)owE?v~d?50<@I2nAv1v)v3sZ-t3U+V+^ZCB71;5^#i*n@1kdo*jR&`p1IpBC56;ls&z17VUs~>^c;kc*g{Y11r0^y%X+SRDd-JWR=?d@%Fr{3t$+bAi^>t=0%n}CkQsX9rZv0oWx@cv@b!Q+Ih}y-dMriVr6y<`gCo9&k9D9hggmas8>Nx?G&0^cUD8S_XA5jxP6AcQ0;53zGJ7?XW{bjXuEe*rT}J!9zojS^Y>EVPmRPI?=J&}hD1AUS!QaStti5A=COf=??0kSXl^TK77);}>M3@}aPP@oC<vK4E!9)%uq_L%u)seG^LZH4+I%`aKNmp1w<rK2lGs`vm0_*I)S^0T04%?34YGX0zuAe7nw4}hDek>-KG*+71d(DggI)Fr%F3KP#^k>b}YO^5WlZ?>l@-zOc)hfI%M$^U#9nZJ|TvIcTnF)_FV1gXx13Fp>(19$!H_8f4z>Ufhh(vRFQOtS>Z-gWRo@Ufx&if2p6_M>>5K&63N+$(vC1C^E7MN?hKWVqQEWV9@D0k2FjCWYz5rzAB+tT>p{YS$P;0v%xLK~7Gl-%ovpYl9bZcUzBA2GZ)tnKh8F0BWcP@m@%a!Lp`Mb!whcUA;T-gQxXx1QrMB6!GO4fD#7P4AB()cq>|2<Ahgtz~-LaiwQSU>1L`m-7A9tLKFi-2e(LP4m8KFa8dAjfk<BO6(4z+#(u|AsMLUXzMWI_W?D8OS-uwfhkg@qyM3GAtpIOOzoFF{Ye2E;LQOAfvYE-q@p(T3LPRz{#Rk{Fki{~9FjA7S1QjDGR-4M9R|c2Jd&1j7af*LtcW>PAl`@jKO?lJg&`@nV8a@R$NG{N`4R>j+ro2#EMe_usz#!8#<TL}t{MS7q{VYoyiO!4mF&a6eKK3KVp?sgLG!dFE)mD^?d&jdRois=>ogg6^A{!^5FXR+iE+o&+b=<d7-4w@AOz#RfrNO(6-sh&oDv28v6a2N+Np9nv@6@Xv6PJVC@mw9ScL&}!lkGsD&u=7pVb5MePv7r$bbB#?eibC-Ird-N_Pp8crzgy`agAgQ0;QGqMjCy0~LA><&*p;JW@&*v$cOZlb2@Gq05O*Z<CI010Ik@$Y0JEt2&)ojGS|#E-Tcd9qAy!2n^mR@6<wcn|N=+Dn%>ksSV;3-B%3^YzUni>pdMF?dPjSav@LsOvZsoSq3G>_Qj6bkz55z^M_3tc-bMMb08JRTwQE)Xh9L(yh0osXH*^7AI27v7Lk+<8A;hkE?vN&t_yomp2k_Lq50W7ZTCkoXj%uPguU28<nn2Dxteh&g@Yw6x@A5JVIic2g}3aub2W!vixSEE7;X<BV7j9@A6tySI2iEbNK^$LlN7;Cf%r?G*z7}Io|+VguSoMt&HNXLB^@>YemKk4pRmGN12aJ^IYt-Psn^Xu1S+M<$DD@nUN2T5x<r9^i)6?|E?svqR4FZH879u2N_M69UhjHt)wyE&;xikNNJfI5S#PtSH<T$eV4#|=j7<}IQBWBTW)+c896#B~WyPkM%>@ps5ag}>C#AaCgF<*nIwLRgz4fb}U5n_*K>=8bwl7dX+Y~-|9MT2FnnN|--ZtCMpl6L}9yljejb~m+VdJIO@KlyFniouXKv6e~s5t34wev<Mh>)u937tM--=UJ&Q5#t|@p?BUO~{!C&YEsbq%!~J!vl}y7Fd)cb%mGjc?A)vVB=dS{=xJ6%dJxETAQ=N$(Chk1}44YQHs(LWe}QRC@zQ}*Fe6JvU%)Q@ff#SYa+MH(*^ftxK#;UMifNU96K}QiK*1^Z_)tqHj>;OaL09>^*;c_pJpCHbN_$cY?WtHSfVVzRJ+UbdjSK-Gd@m!Ubqve5&0~!+Byo#M6qsDEE0etzo6&Vcgd={Q%a<lglGzn)$M0Upaf@<#bYBs1cFzU=H|esK?kJ);0sVA@uTV~7N6IWQz02hFe#z5x?9hh&)%hkQ0*p3&>VKW@WcbH8E!8HM1$ahaHWr{mK*Lazhp>lVL`u?@;L7c`THg*HeUJiJ0~MIG-}>F5YCCEAD;v({hu(YwhPlyzY64ZQ!5e(T8dunRk}KbhKh8s6{1u4(+*M_(ld|)7t%6Jou>OJmyszR$+cT-Tp@TOVKKBHPL)|^f<YEr1XaA!kAa4Zxc$zlHh!W*oV9y?hVAl|*%tH_1_^CN7+|5`TsYCUBtXPl7<FrD1z52RbNgs5-ScxnF*_T;C?7cl`hoRoVtV5TIE1|iuly%ySm$Hy<QX<Hn)O4jAMG8T1K+)ow<Ds862#Buoqvet5;VRQ^27s=wZ48s`R50!4&#hQ>DU;TrKnQ0wkGj3C(juvFM9{jUw%H$UYM61?)y<2Rc21G72?qv)K;r~i0bJJs}c$0Y!@M-BBR%vR7{<su(xf6Nw$hP+N~_dA?Okwt|0^8*PgPvz!k#-zA=wP^c)67U2wXvG!X3ZgXrD8^U{o|*9Kx2ar8?F81x6TM{P#h(`)L%%Q`b<ezcghD0af5ypW~!UAbpX0WN74<<t31VCx?eH`!)?29T_FQH#3|!q#1i(;F(k>*67%GwYDi&G$+9--fVaF@*A%1|8uv*tHmI1)E6Y5(1{o6#zM32u|jDa8g_yxMkEtOXepbU5Ne>>n9rUS&mMFX;oIt<ganRW0q~Q_2$N2N2CC@sf7Fl>0(xm?_U6)`0aBg;V5sdnhpgxq-d`f8@f;r3Qx%0`3CTd?S5`Fnig0O1y)#B+@UxE%$XJ1a+fp?rX6w-`@njV)UtLg&GQIB_)c+Wv|Y4D3Bk>NH73}#vi$bGh_D{R#wdo(djk`+QAs`D`xUIa%8H5V=?9z!e-^3OksQd32}6Oi1b+&57TVNk&+UTI%X76alEX_U{p<4zfFQOGdJ?x}8f`G^00Lwh0(!<cAv+L_C^-OO0ua+pq6q-xwrapXZ{2&0a%vdg8mIu1fp|N1AD<CINE51vO-V^fvO|(3D{;^Q08k1j6%7LI0sjFCRBTK-;gKK;f2L%a6FN7@b0wU<B}z-rHYzTYupda0(2>3*;qhKhd%@JyC_jQyA5WDM%GKWI6K~gLne@4k<dH*uX{~Lu4&mT~O~@sJ;AZckUqX5L;Q%Mf0p`s8(_p5bXY+LJHR^2naN&`!!9z>CPKo105-21TO<_Tyd^u-_hoqN>VoR}(jfe;j5DqpxbgYgJkCQkS&IK4CFvt0TChAeb(wSJ<a&ZD3Fu0Axa$$9_)!}qRs5BBxrI9QLj7KxVs3wGiL#dQFK*GUq;~6;@AtvoaYjSb%=3T3aA)J#gBOu7E2!>V3a@KM{B)C}Bm9lEGmKrASE@RMdGxLfHdl7ZHwdXF~RL%cWUlVRovK+fb|4h@qpA-<VoiCWq+hYkI;%ez{G42Fr=Xb!P1BePP=DwkYEOrDUw;9HkO0B9-vb&Nc`^pX_%K4uXtwbF%?YcqPx{4ML84O^QsX5W3b=Z3defKjZXAGLS_f|8^n<2T{$SA>8QUyfuY7)in_ai@4SA>OTUF4vOS*RtozmI3k<Ki{?S}Mee<--TXmW}j7%Ld}aB=(rdBp#>`k3}}INl?aK>ViGsfMg?Oyrvk0XRa^l#Aevosf(qP0IMa*$i4g|ujuU5SuKt2S{kt<yOa5X0~(g{UOSe14>T+~h*xAVB26R0I4H6LlZa?ifwM`dm`zU2hk4G)_}c5?dh2*(o+|F+`TAspDz#JndapFEg4;0`GCA{@%3r1OhuTVUfo!kHY9UOnmOc}6q9ESur7)$haaQ!Ph4fnw8Y~^Y5h9bArUYTOwB7jI+4}5ymMHynXX^A3)Dr|fe{SwStPjMdbmeuCp1u5f7(~Le)>;wFN|!P^24)n;m9e3?N%hTygs#j0oD7E3^c3X)7M=B(DNx>V;!iCxJXM;TS(&7dkjFVhk&{JEp(LUdHK^h9u2nBd-@qmmd1SS<-!fFTZR!4p<>4oa_79a;aakCAq-@#Ah_?_+R#mm;>qGvlF5R4|^h6CgEEAvI;9X4QXbdpU^lD~grF@g^b{}nC2z8rYQ<l1UjrY;X>Sf(z{`ureP-dg8%@Sd-UGpP#uFvQFdwpY#_c^z@z-6e8&(l6M6A}<&Q?&C*2+F#VAgM5UpX)13nS&3wx15iSVx#GMuTF*(Sr3xdSeaQfj9A1LOXkV<Gh(@^$ew=67G{Lwp>bVBt}eVr4^ZtLYl^@N!woc89nDtJnV<$K^YRDhadoNn;l?KYFefF!_`ef|iJeVhw(HSzqN^%KxQiP~h!9D@HKF*DNrstF7Yk}3E7nCmxNsz>I}=x7Ar(ZP2#R!@nS&#x&2w*-EwM83|C+mVqGNZn=Ox>wd0(e0$YT0@y$rLt)r65F{l5G7T07K42pk{$Qo>*|CQ;agV92L5WqL=Ji@Qzd(rkJclfC_PA~9U<Dw#j@nVIdr6=SMb&F1@t78JlHS6ht2cBxK!?@`$y^Qlj-#~`9F#o5s7O7Fi&Jy);YQrmb>pRuhgE}b|HBw&G!1_)E^dle(O^t0JqjYli1E0+*$;_=)xJ{$7g?a<D=zx}6FZz5#<`@`zIj-Y<!Nf>2BB&eEE-F!z9B_n9F7E&AaR6_aLp01h6eLM1e`8Ywpc8IswOZ?FrO>RK(<pX9yU2rLbA&DW3i|yKWCYDFE*ljR%FjKdGuRS|D8ti=WzKjE&hM<m|{WLK~Z>*}5CMGX0^Mlat;=X1+6bjVP>-3D(DLFwAOOMn(O>NTGRmh*tZl)BKmO1tL2C;_zDG$ANd$P+#iF0XtCj>-sejI8ax|C6p2o4-La8MvRAdLzIqe2CY3JpSFo-np`SWFm((a>O2kSvS}9u!t*zziBtqoLs_4F@3_iUA2gB4g6XxNLC1R>RRy5gHpb9QBdmfCiw53+R!ZvmIG(D>@cZMa7fBrpaVtz~kb?`!sfI%-g56(czH5Y{a%&H>06J=7C7#j0Q&}mPv;Tm5vUQ3?`_cf{7F10uzA*79{~800=-#D!_n(iX*^>rGrCV90eYW2aBpWj<QG)K%p+qgye#A7R!a@VM2tu%EzTcIuxD)(3x;SK>;zQj)egUOc)@;qC!GIfIMBf&-BnUYPU#|DA7Lc_eqvY*=%rS_CAt-O9|HlVGy?Wi%pznW;U+3uGWpU)Q>~yxyX{$J3p0EyYckd)s@({4K{_FRik{;7m*JGBW`ZyB$xL}{@dM^BG#B08OCh2wsDgabBY+7D044Uh7Cr%v_pS0#X4Y!wIWV}i3J{*^|ZTb000FVP|SP@vki^|A!}}y-ZC@R?;aM|*Nm7%tko!MTRWF<YSmI1rb|KJor}lZr1`d+iNC(p{`fhW|7OFlv{7HPdm-@vnOx0mvyg9{MhJ)w6VbXjXJTQr@M3~>QzpqHW=WECdNdhk-r8tSpIS-=T^@bbqOZ89%@qN5HeF;yUT5meUOq#eKRH__b(NCv;iaC|%ws>rY@D+_Mld){Miv#Nw-`ReoMlO3lg<8oq$WX;Mm<F;S&btf+%SwL8%CjFm|+-9Hci7MA_ay~keE2)!o@g<u^7fe3Jxk}WMmywYFP+K<bHwni7c8*A7<l34_lkRz1`QGZE>;jaZTTT|7~Z+jlS5R+R(6sv__bvmzJ2*Za)^^CgWrvjxZq@GT2C$VXOpJjC4i>Iua9M02B_7j>O@BJe;VC)M*~W;CkYfh7&q14q!*m#^p#Dbr7BDk}ll<IYE5j`Nbk=y95*yqLN(MMUODK9n(7n3=_P%R?n<_`75liBv3jI4I6^`Z(;%f-*DCR8;{(o6`l<xUK_8ns!GjOsBL|c&8`=2b%wfz=H8KXqX2((T#(NpH%Z0VYbq8$|H@i;NknO7gVS8PSlsz;CdzTryKoqcV@*6E|00Mw0Do*v1Uy(sX5}1(E{EmtHkoZE=!2_8AmM^~ySC?6BG>ZiJr{QK^lp75@_T}XQ=r`$>vP=k7dsB(v3WW#4VYe_M$gkRhP%z^18k!v$-|%PJ6`W+{-$sSRo`llwDZG)^(+fRSC$Jru-X|2Y;}MCCda`SQ(fCyAW_&PW8riNq-II<zE+?`76|@AsV-TN7l3o8+&@e)yG6KwxWLX%wK$DR_q~Fco@`ytXn>3{xHl|(OwSug)sqzyE}0=>p=nfj%Md^ORu!B)oP(T}m`Od=XP#}?iS4@By!{$WfP3_x(rh0nk9#5Tyr~`H+It%oj%SGbP9f;Pr&>asCxAbT3vi{~$Md+3HcP3hv%3C%yT;PYj0UJ!ICp_kpAcA3?seqdaCXGh+EN-T^m#=Ln32&$kU7BNuaJDN#nQ-K$3iz>Dq8#MgH%fSMatY0)#dm2sT<AvT5}pbDgCkqNT2&9zYIu$Hz=C?Ck#}`2wuzqLfU>c<ajK>Jc*9-Ri?Rs-wxhyQ#Y+syLlaPu&LP|!WZsoG}`qoZIUYNsi(<(`Vt(zvItX%tVog@vh93ST?8&Eti-YT?-(n$2|6Wr1XA!*d-rl=)`koq9+}0HyRZqU2Z;iNqqeE1ISrD>O`G-TA1_%geTs*t(E=dxtBCL5L<TsJBe4~cW*5H1%HqZF#baR~r*GJTGoxBLF<!zH&?wiiB2M(zaj;qFflsO(MGBFKYIh%mXwtowD6GfNBL|fFV3dfmJGFZ>5nHaRY!f%E=+E3}pEVL^E4asRyOQ`9wuU(o4-9TmQx@=!?lNX{;z98Uv1V~Ccv%y$Xx=X58s3WLo0cznQz5fJU7YaMTe=o^T)!h(g>zyr{l8W{lnjADf=XCw{a4WFKURSx4WxPoOjzW{D`{YKQ`VqYz2KQ+_DE>S&ji>u?92glaUsEujLZ9aAK~n+I_c@6dfU6{XmRhnYQq&=Ae++7Ay60Z**}9nRxZY{musPnfTKQDK7nOn2ct$6H;Y{v=PD1G8)UKT#J_pBz|tOF;kQkZIq~9ma}=Rt0{<vpi5-(+MTja?eLO@978;OZpu24+6Wes#sB3M!G2;wNfTa-pqu$B}(-n{v{Z}TurOgcXGmH0<d}y7$0ju2JEsKsD1U##D#Tz}6_jCIE1o)C~2~?N6$?h|SLQxl0>pk39z*0;Jhi55n`~1A^Lco9)w+M5W$N(4jJ^3A)(~gxTZ$N{lGwLT(%%GJZkFJ$winGi&!^d&Dcw~xKC3#y?0hS+A>{sSaY10&Q(<Ywq2r`@Xr}^IMXJ0eIj|**!xmD`4vATvW*DAQTzl9#CE{Kp2jWeEqAGl>*l_#mAkaEO2yL$PNoNE26k|swKdnQM8U&r?tpNCf0V)>-4Ro)|yy+|ZjO6YMCo#}cUp(S&kJ(EiY!Za}v^z7`F6yIX1XJaN<{81)8+rTm;npQs$4KD8fiFHB+oR^vV%K+?7B#}FZC?B>N%~h;a(Bh8kcNZ&YOZmmwLe7B4=~+4Sh!l%JlI_BddTHWazm0#H24fi0)iQ-4-XovJC>0*z3+ga!VoQ0H@K|yoUDm|ty}MB<+V=?b!i#-lpurr>VWsylYxEDg#m&Z%wr9Kkuo!0QkUN*57{d2wtvreoD6*d3=BUK;;o;XTH{Dq}z;EKgBh(#Q3ab^nUF{jzKCTuGe&b3(adgBPVF4b324c4+m@DG4@VN8uOMUXj>%olH6T~#F@$;7;7)$fiWHK)#nl_k*fEq#Gyax-i0pJ~%xvg33Kz(!k$UhZVXk~UWqMJrG<IG6P+oO9fm-~I<;Pz7}MTjoPJO@fh7TvHT9H3y~8I2y!fG`t&cN_|3Gy!hVa@ohBA&O9Q-7#Bd3df3{`4BSIiEmUGsl*n-C$;mltBZ`-5^I;wr$fy!LhWSSRps9RMYXQVaVSI!)Sbmwb}Zw1PaTG8L@KTwO>!%O4jZx!m$^TsL}ic2j`t8|v7`^-!WJeVExbt`;WxdZX(g%FuGVl?0GsJhZ2Ms^Y?rQLB~4zwHp>^Rqlk$b*#Yx8pjjH36Dp8DRoo#Q8$)hc3Lxc>l`uTFy<nUP9f87R&FHE9dXH@x%ff*q<J5;{a@MhIWFEmyKMU$3*^R;i%t@(j-bAA-g!q^^Mzi{@xAw*gX71@sF`6~^7lgONboR2sq(w~<Lz}@8L|ff{WJ^|UqAi10XbxRGxeojkyEa?61_nP4gT|iM`J@O;E1&xU!2ki#{}%!b_~R}~Nr7lqgQf4O`7vG(E>pC!c~nEgV&l3MU{vnfshqjuePM>8s2QlprRZKWfXtlqOS1Mg6W!T?d;_Y`X><r7Dw)t!Tkh@EIZq>nW>bp=)moD($OjoYSfwD;MnSV>{A;K51wgzn%y~fO9ja|eVDB!k6NOr71))RsWX4~5<2%^sa`6kwNzXu|ON14l#1SbVoH!~pIg8EHd+C>!FNnKZY1dRgZB!_ZDg$UhP#!sv^15;b1>uqxIE2Xili6`!pXmp35{<SX@7WiC<)-w}iN6qUrT}k++@PkMWIMAEr-i{Di9<g=WaMKBE(}(zRR=+Lo1*T|ia9uzwk+{PtMd&Oy^Mwob7!PbsT?W{VBnHddWfu%j~?K!5}<9Pbl3p+?+iFg0#{}igHAytC>5YJB(|y4<%*`5tW^X3{}@=ku67ZZszfZF`zF4Y2O~%iq!;QQ84lJAaw$d-1~z#5H0=kX&^|l^2q$v#1>8WHXMPI+r>gH;#e0R^AH{_bsrSFI71GROv?Xvnvk7dbTg6B=2ALJt?c)||l|e=Pggce?OcwEK$%8-eF)f5U5R>%BVDNTpSvBD+Qk8rM@PzpO;y153!}u3)`#s_usfS6w^`EIf_7@`DKa3{Kd*K4*TzX1@eCPxFOQpk9{;ACAv+)wF(axWU_f_K!47MSU)kKDeyY9#m#L)d;eam%!;>Q&pmQv9L!>i3u)Yg9xZ{;R<`1mkuqFf5gA+rae_w^t;ax%m<lT@D}v5KLhMxca)wdw()nE^JR!>CVzN&X=|8<n@DKv=sL5t-z@p1>p;fICu&4uYkooQghUW?DDR{P;7_29SU7bU~ZT`k<H^Fcm>WQ#Umh$BJs22qm;YgF(-;)j%s-ViPJ36b9$%b@1Lpf3U+vraA?kF^f$K*cC^~zp2PY7A4Il@O;t6d@wUEWr$Wf%qBqcmc4~$(qNfQfn=qbi5s&SQbAlU|MwNdAx$=L0H@8BS9AM}bhw`|3v82u{oCO;PO6e3EUf97*nCeJr8!F)$Ic8tX19-I0+vZU2$|d`3aP)klPG)Kt@zG=Taok*nkgzzx{W6#hwSX2jgLnfBUhP{QVM85T>MGS8Z+;G?nmbX21B#E7VcmXjw5mYk2|q*zQQ7)M4E;2qmAShy$r_g05Z$tbp*c~uDgh(zMhpvy!^Es06&s(me<4tXJSMM<$krb%FOPUa}Ptq5|KXLtk>gZ;dC$rN4VD`fK9OS?F@kWEx(^h5VifpmCI1yVnLyCsEGbbn_JKI=l_TN)3u#5XZ(5o3l3mOdKMdMFUQL0(*w49?d3{Re8Y@C(2n+25?>eCMO}}K$W8O&%5zbj_P+=E)lom?FPBTow=58BZInB<lg?^N`OPJiCFhM{gjR%*qaeVpi!kHk#1c13Rm{iq@i}`{!X!#@2!-(*3e+%b)d7c?Ds*pxz1M^m6+Rr+(Bjp~=!5o=EF$mRB(nL*@so!R+qt7t8neO1eW|Xetk3Y&%iIP==?Eg^CSR2wiz&uUwh?j-){m>fUgDS;4@=p+8Y^G@J4uyS4xd(OaoCg*SvM~*LT8xjg~1qIOUMJ~GhTb8zNV@drStzJ8t6294}zzM!WD(#S8}lEP6NiLMW#6Yfhv5Bhww;9p!j!Lqk-+u)A><w|LN=<SBnir!%TEVn7jYM&Z(onoNOSuOzHCw<0VvJJ==idE1T#-z@6BhOb*+mw^I&gmw{@)Y{eDk^wz(9mm!G=|INOlmvXa=CuOh351q^8;`bE<Me?yH&mJO+xQ%Lx%cNIBTU7Y}DmkX;=)|V@Gy7BcS}x$?$X&{Xo74a`#6!s=w})1lC}3v3;#|Ss#8V2Lc4G2(29@tg(X2{W#b#zun-7FxQYq`E&#>83uzxd8sn6+Y5bX+z-I|aLI#<wQ@oAws>39xFhM|skpcu2{s$AZ3@oEL#XW8N%!AnjGYzQN23>VW}&q~m1`NVG&`&}@wi|rF}J-hGi`!m<hOf8}~ro6F-`*Q)~><EozNqO9}%Q#YXZ)3GeRJjY-oH8^seBN<?&c59XV=DU2!ZO02hKX_jZ=o0FVw@3hih#vTL=UxMl@_YAdJ!dvO(gZ2!x9M06czDGAp67-;57i>eraED9NzcLU3rO1*Ag1cE-YSEnxWE)p&i_AM7L7RRqu10C4wwY8;1W1YBVON*ER<qN%6<a%UM`fTdH<7CU<iYk#jM*&i5T-bQV{mBag;TGgGR?uW@d(4=jhHszYQmbG5<N07*J{GMC`x!G8*W=}f3K;jA_C*+*ZPernm#SCF!$gcl9;y`W3Ow6&w|hM<RbpCaK}PY-V<GR=<pkfpcdn#r`1xT8%nx<>*3H9%&!<&Smm07J+>nhhcFc%ue1q6)vAaR_3A|DGxSHWuadV6+=Ik%w;H47MiaNEz4D7X+D1$qbq|=gKERQPgxu(Nx35`Xv|F&)HUa7d!UQ2hrm%<Zfc|crba-HT7drKg{0EXftg46|`N7$;x?a^PlD7W`6t`y9~=z6lT4K<ewIQ|6W(P&qf%=kQgucuB(zZWinfp8zNe+9WL<_8qT1-9QMBg;N+F_mhZ#%JRc`31n(+bYKgH<3-L-MnV}$nddTOTZ{s|2tg7W>4;E0{IDjW2+;0`7D0!vXs=v&yq?`+hxU&}g=x-YhPXF-TJF(nb6B><8Lv83#eZ_qYySSI^s)Ai4Lhy5QiS9gCs&5_6Y9u))zyLQ#Jd2ofMd5tWgLb5UXvO(KWTa`)DLAfxU_R(LL@;;!^{;eo5;n^?<TRTa0aJa&#llcFv$t6Oz?PcQkR1|j-w_y9V_XF((cGY@7!6WQ-CN{Z&q>M>oA=ZskNIeeemFZ-fH0Aj9$ukv>KnHXwo`ma$VwTA9mHk1uAR=K3a7)>F}lunS=U}zor4qa4R5p(r!a0h;!)ai(?Nyjknw~8H_#g|adLizv<|N#o5UoD?nr_r3U+(Tb*X^y6AW;M$pofZ#Ow*^Raow(wVk+nj?k}GWqtzyk?5x5pr{YQ9ejDj(iR^jJxc8RR46%gJr)})X%KZ6_WHanX>M^R-1O*+*z1XKQu;Z#9TS#TrTm?j^QP^*7oscNCv-}yaUj(ofK`gG=cEjwedVJcYg6r+Yi{AQXhDok5$DWNXm%mVr~i!WZBf~=Z=Ov>r0-iJWg70ZLzG<1IrC^g^i^&LU660n)LWf~VROhQlcfFAnc|<2Pa08LM{#8ZdwH5E526^7Z*sh68CxFOuLb}QCRgtsqaAJe<1l$<y4Wa*iuh`0GS}z@W4=?t3povy^;88!MsNSR#V^cJTKIP<3Dgpgc$VfF(Ty(V6Qc8)8|BR}EpCp#hjiyY6dfsbNMgJ;r13eVJy#?hl2#^|qDBhY!{jtj99|8PnuKG{q0+%{qjCo6q2AEltfEX&`{mUVC|XsQ4IW6Y=i}sA>4}gzI;-ULwH+yfG9q@U?WiEAdR)RL_ZR<r-Oxv?t)W-6V3!9<k*E}=I!ivWl%3vdq_Gf14-z43i>nsPbgP=lL42a(sYRGhU~h#bHS<*bMbe|-$l8#tccj}%7jJfWG>Iq!8BGzi@xjKJ;6=-_4;>_nhSUFzw_ZakM75UglJloVeuG*w0XXs&a$T5GQOpdnHBjJ45b;pebUrpjT~tQAaXdG;jav3je%$I7--zi=O2+d!W5hHp-3%I05IW@_P{q&(IJ1un6AFlNTBt~v6vd=ov}802B23xUpoPwP{lC3zH?^A=u)>a<EW_k2f7%Qu!Y40g15qy{#ZX4BYNE;frqrw?(!QAh29s_xpqP4dx2rdWc&*Y{@V6pKTdDPtOyy)U&QY34$Q;>{%9ipTK0E+gNf@3C4>eb(^{6KX*AQc1oysTgVu61PzktSL%+I-n>2V!}25GE-RcX*NcMyWGX0jemG{`q6L84DvypkQIICq#TEY$#n&GxjgNDC5V7jX`>Lb^r6mV;8(p2DYbZ(Fe?P|x{jU!K6a11E;TUr678l!595(16W+(y}=qtE&pwA0UokANQi#rPu*zk`;v$PtRv5<g8PYn2S-jBw8fvYHw)O*<0V*+IETG02_GX#ydp}z1|)w;UIb;baAFv<P>{FDHl8bj;*c`(_j-;h)S%{Rz}!ViF1p;oZ)DYFS63wsIdP)LSpza*0|QJyyTFz975eg<mY-Q4*2l%kv6x{ml6Z#)}-Hzv@+U!z1d=dR73XSRXPCMK$KzKa1{v)dwFmGR=PpoFmj~SMWJ<oa#s^KD{4i_dF}QBZGijJ=CQ<i0CNsh9yfp?$Gdfgg6^_H{Q1W9-kk{z=v;u3$wSGb1%u9dkr1Ux&@rj2h_0jb_+fJ4pduwm5iAS3kbo>60hhh%THh<3$uH~lYd?}}_e-!~A;<@mVGm0Crm4_X-3;P&qBt(uO8sM2@*yjet<w}D1W$se;}LgY5Y7u=W#rg7&3YHCB0tVyOBf;l$=%{~nnqO$5aTvQH+kL$>g;Dn0C4Zi?~@Ui&g&2UTuQGfm#R}avh0&CAoad;F1gNxCOxZ8SgfakQ*<R;cJu@lVsvtwxr{lC??*QtV5|+^u$tUzr;<-`=>hf%>A4SVL5I{r0*I2v6xw`9)1aC-yt8O(z`TY>Idjij*rzqKY8A`o5Hv^f9)K)Y%4e+&>@KgM0EKjJ**5G}q=>{kl}<R*d-elji-?U{ctC^t1K<&M`<cj{G%S%Ksi!%gseJ*nV;1qogmp$4NxedOWX^Y)O!H~kE<yx7M0QpqSkq}rox=(EIX}uBN){zelwf;LE$Dem{NKr*Ls1c?#XpZFs{@Q*F-tdrmAc*r0Oo1g)Uc(|HY8(*kxMocfR(&{jW(^Yu?bCq^!7eV?v^yzUAKx;tLaVw4W~~hf}O!-EpBdZsnj$x#=i}lZSRpfi3NvYXtf%{HQo-uI!18QTZ=<QhZ1*6y}cV*^-B6v;=5smP9OFOiGo&0)sR~_pbMovm0t@5X+Pf9Rrr|*y#dtAX?$>MOTGGCai`KjNQ{`%L~VgGWzgFIH0$FDuENGG6$M!}xYYDd4jlFl1Zxu~asXH$rmLb8Rv60ff8Jdvp<v8yF8G!h)sK^;o~BvfF&Ju0OUEY=&}%e0O61X#;}k~_--1je&1pUKjqs>2*}xDq#t~(Mbo56W>vj`kRpwb;!8UuSE`uw@?p&QhxCHjsKsABT`k>_;E;McF#7u@oBcB0<wg)udARQTZS@@HkKvc3!<p$mn(o2lrE@6(YHydBx9#u!EQ>R?IB!J1V6V__NWXIvf>GV6rKQGwSzgom?I=XABYEX1+DG89P%9r%F-^NJx+Le;7!n}#FUsvJ$g1qLqY8~0-d8>w-XDT}NSOics?Rl!X1gtIv&`4U7SKv>T;|!%h|2a$*_X%^r@80to*c_g#%hFYqS3_cjuo$K&dQF7Y2-#N4YcG_dkX{v@c3XpmJ8sQIo3Luh<JrJlgTyrW<Bja#bcuY_VM859Jp79V$c)v1F^1fQP%-=_20*eEXhH%KOcp9}T_`dJ+#w$c(iU-|jU6A?8@U=gO!Z|ZKqU$A$6l~69{`wMdyOn4<Rw3Y!&V!AH($`A<81U*RNHxvH3*)Fk*aEAX?g5gxq*gAB1n3RNg=&%g_!~(LO+gt@jEz00cAi*u13K)>$GHcqLfo18P3Xdb%02d`(q9PK+JA#C^qDh3F`$IV@b7@kn)Ev^O;Q4YX)bq?epRMJ1@CPL#5CfeVWO87F|l!A;5Wr{+yOkXJ?YBAx#&g`%a`igpD)d>+&c=O7pfxNs;&+mswM#j11>l>v<q3@k^9yJ^Eef$M6nSf*<B5DQIQTtjLiRbaZyj;R}ec6+_VmQKs}ML6h@O#``dxotC?vPhazCJX#rrBc!Q*>Sx%{^%m*2z?wU1v0QLkKcqskuG81)0qNT`oYz$kVWT7CsIOlw>7tAek&&nAMU)Y1xdKlKtV04sRSCLmV3)+{hEpU!%B{Vc=0`k`sYObN6VjBIMr4EqkkBfX?JAPb;rZ<9<rpUH(3OTBVPE7=A^N<7tG7Yjh1H{s4{)I=1sK$M`&<xZK!qk9dOz~EB{*Hf)n2u=ZT*og?LWZyDg*-tM;V)`4Tow{5<_k;g+CEBizc~iIMV@)CWMx6QkLMz?_S|XQwfbJ(-D_LGS!j=P7vbWr}S8okoA4wZ&#ZO&`LonO%rYH+=||fZ(lewkJ9DT?24JTpZ!13yO>M{jZQJ{NJWeVSV<<t0V01?Atm6mGni|JgG7fYkzkDNl?F(6HHw->@#1#S$?$Zz3@J<KIYzNPu3XO4>vm5%$zIRicWKqRk@xJkRV2@B7Gj*N5HHnD*($#@iQ1#n@DQdc?(AL<BMDdK=K6-`P4f+Nw^H&>+gn3J!8#}MDn@5U&ys;%?`2&JQe)O&9l5$_xO^G?u0)tfxD-*VRJ1Tp2jwSbFjye?JI_L556Y>)VGqhwWlCWWhBMfM)q0>Yt^dTd3|zVc;GL*+M8NPH`DB-5np!M8#G?+t5$!-B@?wI|wNT?069_&g{2i}1)01T;SgW@`iM`c6&kzRWk1u<LtIYoZt|J(^hbtwNX0?zts(@Au2+=2kr|a*3Ol2Kuhfc!^xB$CaA0mxt^%NY-aeG_Q2??Y8y#tw1AR#ksmWTr=^fmhWM@0x}D`w^E+eh+5>NW6qH(-w^pqZe~s?Lq*e+1Wv;)W6B=UwAIF9z8E%_RHd(_;Vf<T0nI=^ZW3-AGr#Rj{HgsLA&4IPbI?^11+QV&6WcY6TT1Wq?~fSQNftv!{+J?pH=6*e;#YKrR?H-zhwejO?>rNg=rDq1-16C%C_cwY)@&*qqt${O?SDqL1<2X=dyUd4y2DELt+e3i->Duif9-qP9;IOf)R-FV@C8(J#q>uYzmV*VBb71{5j+yHb>{svTDwj<XnX4=DOa*1nBv9L~a@JUz24tXBxz09M-Kg&N^hbudx)j*4~Al|sYIT47LB7o+NwX8{W2kr0_(<!m3?#*J28Lei@l@Hq+mQWQnfwlXnvk6D&`{b!ZJ#zr6-XZZ9^#3*dJYqX<3w?Dj#GqB&~0^lZRWLnlmbW2V0*oXEd+bu>@hHNV<eq08RGwx%=L=#RXJn%`uk4TCmS9xh)$X}&3UY%Q$8)D-t_ilIglf%j`izaYTT9xyynZ+c&&Rb}~ySzZEdbmIE5NT5A(fF*iPCD!@o6+_0E<CeL()f&ff>la^U~Z1z$OtxDw^FgRS8jc6bxUP2<SAb3^M*JC#rOT$H0Ss-mW^Xz?M*IC%SqMtc7$7#L!d~en({9Fq?&pXJ$1c#DZo)J;Huv3FYDA&DYr}PO)Ys(P14*;&lO<Ysl!Dz0?d0VwiZp5o)pPS9CKZ0A#JC2q)=$|Z?f|Xn7NA*)78P9mKp+A$p$(KY+1*OMV3@IwE8rdb{^#ru8M;;(#jRXmjGS8n!#=%0U^rl)x0+Zew5B3toPtyl30iaRB~TK$S_#6oc*Sd1JZPW1q13$1Jt2y8+?F)Qsc-fFuLOSmEZ^+&Mx}RCY%Ti@EHJw)t2%G)$yFoY^s*)!4D}pFCP>`NSLZ|W5wSe6IUlI|CoKDTH_h%$?7_eyA-yi#X@lKHqHS;S1U_4fU|fTZ?=<05HXkQcR_G0(R70D0VC%Hw6dKXc#i1y>gqjC?FTP`+3tCfaa#DT_a0#suuAf~2;_kGHd64%4{b<Cmr`OV6B*%*DpcwKwDQ2`qD=NMihlO=e%tIrJl618Jel4#%XZxI2ua!quVxGn2fxe*fFV)qzP8e@Sqx)C!T;FVE^GY@TLyJbsf|TPiP#C!0!wys>Rsw(7|pDE29T&YVXknEolLEJi{ME_Zz?^Dq*EW79%vM@TZL)+2`p+7r1Hj!AHY({R8CcmWJPNBVj5#iwG(oumY7niIqTI{${LNJi8VpJRwKh|>{pD)|2^UobkA%E&3sTw@yrJ4w_Ze4vOU@+Z8OMcN|IitHeOzk7>BLZViEj66qZ=dw?54&P@9R3U*BgesX!ZBxgNfhbP(<rk#5p0Fke~FAH@Ho&Z$@@hU}6xQYPW!&B1+EnaEgh7*-lX_gN4y<@=1%ic%(wj3h~SRND)+&4Fc61XB|4+4IAdg~e$jk38%-d16KDT|~X)XOT!8e4Ucp)4ItTe}y&R(uU%nlc^1=RyL1hX+JH}xWPOtZU9Ne<gajYq2A6dB+8%OgteN{7K`SdWa;WotW=UPqe<tfx++8$EX{VNG@b;LA-4_L2=N>7`Fu4U)%RbSei?ojmuq>A!oEY-GhOw3PX!N4r;a=O4%c-j^E>M_@APV=d0X#^&@PWM^DOD*0i;z;4rJEj>6cPBTkM%ZO<TaAb(v_M1{pUfhH7B`x#gx}UZNn^W52VRyTdFTaFmlX1AAilIq89j&acxz50+b1GRK9@Ls$h!I&9k;g7w2PEZ?ZE^8Win%r&L&92dIccc`;1OfG{@`eZ1k%)xAmNiHfSP4<@YlfyYd3uNnMN`9Gw`1DtI>bN9ka`Fc2dkx;nyB~}A4O#oKyUGxQeo)w(dse+7oCB1ms&s~DRbtD~eQidx4AN5h>HNHd`mt|Rm6$0YzDiId`Ia&wi%LcRYE?w``e)FicFcQoZv+HQzH=k_vkm5${FA=%VDFz-lX^8#4h*Y0015JHtC|0d+k=gM!?Sf)qX<FlsmL^fWzcO+@L8-K++a8KDUaCfMP;@TS^k-b$4x6r!Ys87>@Xl=(v}j#CYgJwxhq$^dluk?Nw>V1X$DP3ODPJuC^*kd!7A}HgZ<%c1kq)#fL=PU!|tk8)j2Y^rJq<_qqfVot0jKFK>U*y7Eq1?7u=NP$?O2a@OA8so>@&cMa5j|mI!cfmg^yn$^4d+m+Y%x9(I;5*TM*qG`Ii;N%u@^s+~p)+$|mQ+)TRZ3KLHy)}W0vsm=mq=Vm|#35hQ#v9^Yy+pF3VLV({e1!iYes|Rc_o<+=vEw&<TSo<K)RMY^O`T?&-AQSlU>w&!sp$3&bxkI!G{mn>6NJ4HsoF<)X&6ZJ8=_te<6eh_hMhHvx5k3TkDf5JKOB)CqQ$ch(+8-VtCXQ&R=VaayK=z{nznEaQAi<(>9SCaO@HWPnr6y>UrHnQc_tyBH6cB{Xbfdr%?)YctWTj8F#9F>6C`n>JN7_ws-0|05PDJ-farp^;sXqH>@~$|E0>wQQ=r}EmSy`t?-nr5MR*ENh81hBG2!HK8+_~JizA6fYlO=FOJq0$u2$lJxJq1(e1!P!`Zu(Rd4vi?tM@0t)G$WZv<T(b@GmDTA7de~e{sD>csfTJ47C4tHq+8!cVcX$@jCVGpa^+6&VQXSVFJhCtTm-VvpTi25I*XLZWHCLOSRo7=bb3p0pdR2LCDKGym}ZCUo<Otk2KsG<dn1Z;vO;iHgfih3L{85eLqrgQM#b{N2i1QlNa?&=Et3%P(81U+$`;^%23>7Fa2ecJ4&4bdXrfpd``NY_Ea0pzcrL!!1CmVk4T&@+lvK9@AFzGq_FdfJ*AjyaE#r+A(PwRV(mv*ZlAM)s!k^ZYR1XNr9E|L=%{e7OGaU44`5}>Wud#GAjxXdG6;9kyqz1<QHC21Us}^NgKl??ZN3o))bL!Ke458V>Ha&wF?oR$ip5vOYB39!7%<(Oqf%6%*RCr|ICijfYf0)?7TI@x%R}ldBc$GC&)ubQEpT4sTbn5|*8R}P-qhlftd<H*n8IfEkHdZcrM(ns_1hyB&N_t3|o|XmU-dLQ%#x>9)(?57Evv%km;ti3(%VM1i>;U5mGO@-qU_0Z8ekvOOnP~U2G}XLcd0Ft-t$q~foRrDy7S}AyWsG6BGV@qA?2G9i>29NQikU3dYJOCL@YKB09B0t$Lpk`_pQv5{z<3<7=kLdjYo!G;Huso)faM&kb!zulWND)z@@7$hlG%K}MypSfG^F%?(AA4^|MElCY$$;GuJcz9+WTOm>9CZJ6X$mm>fa5ZEZ%~`sDbzDsngG}8wpBtEpdG==|-%qBikspJgcN>fAC}8ZiDrBBD|>4Y@G={!x#M>-_58iJn)5mF?+Sv+LYE*$Pdaa&9!cwJ_AZo1Q5fb*LaXzy9XQF5>6jBt{E6rfD51?_!OKtF6fG2wu6WV6m!fGBrtVfknlsO*d5NC7)m+{``cv+TQrDLvFga>3Q8hZCglFSl``8SzR(rC!{8Z7J$1LHgdU2|>?u&wMqGK&GFh($B6JHtk{q+C{x}eY-7GK9c(B5-8j>0y5J)KzcKHXk$~%P2&5!qry!ABBbjk{sQ7*NCJe7jiFZInEa4_gyO*XX+{N(<L{0K>Q{dc<2M)brSJ4NujwV2g;ZFWk1ll78dlx=b<bVhl`JO?g#&yPIXcRv?*Lbsw0s!M0x5@9ti<Ldy+=PdI9N$9#(2uD#2vfFM%Fj9JEba%q<l1x{!gEmrVy$oGtKoF2_pMW=TL`HmsDWcW<{6ufkAEMy?t*A8^#9M+xF&|6^1x$}jn{cLln%3erG~M+h?6xv1F&hM}*I|kETJDE%(P*FsY`vaVnjW%Nfulq9Ps*CdY>if9_XMWjO|C4^){a&OPWvo_usAeOc~*%Q`FUq|sWa?Tu!vOR=c<f~_$b=#5fR+iCdC+073{?%uD^QXVk{RJX`F)SXunat6L6>)T#s+JHN2@l^CyB7$YShz3o(<(+AARY2O(D^pX7H{dNs~FV0GB|5M5kI-nRhNAP=L_jfma^!y8&NDFl$KBt(DIib<=-yNG9B#PR!cYPv|S*xS{EW2Fdh2^%N{Ar@>V?;E_~I5a6mV4xfYB*4&Et3I}qL`-2SpZZY`rLZSw650@{#Q5PWG%w=$c#fH@k!sOc^k9|S&D)<|j>L}@z%lZ^8o-he$)2)7f7hIeCY@nR4BCoC_nzR*W1X##_nXxlYt}@|E`EUlf`nF)6v4KO+w>;{o~^2(Mo@JEh<2Cd)@#gT7}brlNYoM6DFw^#32sAh(91yrJITJbm;H%)_`wYpm<+ypPX8mPkzqb`GOHQ<ncv}xa?h@{CvJ(<W@ZWyGvFkoN^H7-1<mgoeeZ{=ZrIj->Ij6r061yj+_i64N;%V$K}-;ya|C3k%^dws8VROQoZ+&^C7R%I*VQeZCekI*&%WdYdsY7}cuv|t3O0Z$_VFc!3<X>v!GhE$l~I^Y@`NFHoYBN|AFDYovP`*PdYzlqw~I-la}S7!ehdhou*iY&?Zfd>J<On}@l9|I*5utpK<ZZX?ty>|7{7tT6^^2o`REsbA%NT2fu79+5LRYg$BN*#l^N>d8pl@s_EeTGY3~1I{wKse{8jZEQ3F%kYHH54QqA9|I|OR>kiCLlT{--@C2&-@L_eOV-uN92y;N+Q_`eNjGq^;483hU09{>pK+a&B<g>`2|Gd<NW^Gj9aaV7$-i5q?pz4Kk34A#7D2p_gUUAJC*1i8<jLPQaA6>Nkkb-q!$6?P422C`N{XOg!T<u3h#ochm4=ckUomP~%hP+IO;all9YPMB7(ydJ&NWxS!N6;O;5^iXa(Q>nN9IW+`ArI?S#fVolL9*+?dE_zbUYG=jkTIheWqN*8gn&%WZcX10~fE6GfrVU#LD!)@t5?DjsTUTWgL=oQn&e#xDe7}T2jchB#*jdscWi_4ZF^_omtTPA_ukK~y!wpL05NEa=;TNq-vO9oBB+^+TN3eX%F*tb^key{ugOJ8+b5HHkAH6te!PVh8p>{vE0lt$@mXIMKeyT|H=*i<IozGmroSGXAeHmH5beu5?u34|JY&FpZBqap;M|Vm0x57aUNT$Rw&3xlK;YU9Nyhn}81X(W?AY=SWWs?Yz3ZZnty7LCtG+H^dG~Xf{J8Lx=xY1DR{90DgIN~Ms5xe-h?davPy$?WU24s2=ByNFBD#)NDbu(t5YkB;p#jOOJo^>t%!7A#QrWjET^n3SWcZcoJomv@%ZhbH%AkM(wY7`1c0CDsT!MTuA1Z(RBAI>>-AClWbQBIdE=8k>uV_O)uwi7Euj^yyjw3L844fcGQJ{BB5ykK`W(^#3@=ZD1-MQ#xVzK9y-q`>QuAVU5JVURLclS&D~xm67%G|b=WKGLNJvhxN=3%Q>Z!s=h5r(vSvUqlOo_bs~6H|5dO26#yyCGD_jytPrMYed6#;^7ME6{&51A8vxstb2hhf>4}bRX5<`!*)eJ$$B1Y50J)s4O(<LHx(j&eE#BCXR*B^aj>5HPq36*Hx`tL1&*_L)h&TV#*J9xlow<n)zeI5%g{h+(>>^yXcfA-4-mJ<2q^`{A=KW3ae(88+tVtmW@*ydi!h0s^QDytH<qK>ix8=ac<rel$cXf&$&GHlZoj&cbCl$*QGl*pFL_1vuoi7z^xUIOdiy(4_k>5+JD<HRS-9}@N`Z`4dV4ocx|fp5nXo9}U6>kwO4k%{jRqIcI}uY>3OSPe-I{WA&wU-KIRe-V7$Tz>z6B)mog{PtL4=^3T-|R2hoUcm5EQFy2x^=S(d&d@`D0U|6?HKTa9=RU2-HgCtM8Mu9kDk5`=lNs1-9i~1w|B0T2-C&^NtVz7Nm0l1=+`6IUixJ{qRuTb}|z7r;IwstN^W(We&fPTGCVivneAB(3}B4Vi21$<$Ai)%yvCFOqrG|sNwGldAh#a0uud}p-#!WW09LZV3)LFc}gj`_v%EghfjSBhm%ng&I_*=GK}uY?s`;zdIX56tfgMksv650T1_Dt=zojHDy|T1s8X`0u{f3Qe&`l5uy#G2?hLFt)QLrzD=)AfO+A<-{;pEuJ@`?Ak^D!z(wG}vu66#L7hzqxqAtzZNc9v`-8h~@PEX*Vl;7ma;6PQO(Ypc1Zxn?`D9Hs&M3{I4x<1KA!}0p-tn_~vYSD50oOWWTrTJdmCufS(Y0-Gufk4QuDZMGvpSSC#>Q%(8(^l-{m`b|OO?CjfC0y?-iCuRjj>Q|qQm<BRK3@dQQ3?jTZ9Sast*;Djts9z+uNb_o!0jS@=4hpF21f_r))sm-wIg~B<<AgMqCA^KX+Nerfau|kKrRR_lvuBZ5(yrS#$W6rvHmHOnccOoO{`o*wGokWjtIl(5Bn412TiDT^(U?u1E3s#?k*mxPLzlynKrjTguzL^gb`i7L~JyfK^c}<JA{4VnZ|<v_&~4^xu&F@0swCuAxs?`6+{m&avw%GO%)A~W7jHn#&kc#E2JE=BNqf0Lls|LXcgMDTLK%<;WBA*Jg-n_#h2vF2A_lbj}(+{h)et)2Txm1BgzoMv@<~89-JHx_72*$M|eeK+bk%w-lu54kcLy<^(NtUl4%E~Rv(8OuK?0<+#hPCMn00O6uadnF(5GRpg4pjKMq9z$m;DEk<eB#8-KYF8J(LSPD%V*&8HG(BOkicHjw@u_Jvt}T3PSQ%O=w-?Zhn6n0#F^m<!?8ViG5%355<jCama)Ib^L6`p?{O*QL8N?u5g=vhLH}&QGP+Lrk6a@Edjg<^=ULT!~4lX)|A9#bj9J=Y6v}wW0P|=YU50$GV-YHsnSe7J}WI2g$uyF5j4*{@{TALufs%oDjWhuO8*rV>PE$LSD2Y!kHU~B&zVa+5MnX^qe~-&HsTGrJ}3-lyW2j=c6-rRrrbI9A0tAJJSC^uF#cC$jmBzRohuMOfoMc_k~K#jLHGv(5Ns!TY9a_rFF=Ku6Vhz`+90#zI&Dngj-<*c{1V;dHvWx{Y*cPxVHXnz2Wh4*dV~SoluCO5bZku1Iu;@jyJSPB&M-j%<DRLwJpk9k19zAbs?&BwtMB73sm(=Lu)I*#6V!&qdJ%5V&&gy8?~VX7tu4_%^y<xRE82v4B!X=?wr8)b@VtPL}PJU%;Dh*eOQ$wbj*iA*ho3LT65A<Olw~u$S1TlD|rQki6SpCsqLbPJNGPi<I-!6yjY0SKgExOnHe&pw!$TgwHd@h{h_%WkZtGq2)W0i4laXMy^1~>R9)hVXw5FCcK8s7-VD!Y#vOpH_mo2W1?047;|x0S3SYKwKM<czSqvptIRlOBOIksS!NHa+hNE~Y5^{1`E&)MDe8#fv$iW1f1>N#nG%mmB#J;+G|5aZ8X%b()CHI$avjp=^Q(?Zn-VCGi(CE3uSbxy_DhFZ;`vcrJtt&|R0U`U|nffrFCkrgvVCaEIww%0jKt6pLLbSCVD?#M}*P8My3m>a?Y~BF6)zMoi#-!4FYf@ZE@ya5H2`}DE0V;|BDw3M3*9-!tj-t``*q1-2F+=v>$?|bJ>V6?JA3O_I;LfT~GH#B84jg()9iv?V&OG5<MRdkBKRm89{39#42WTCtN4U6MM!krF15J=es{jb$kI$Iyr~;o{Ju3`1Zt?nLST$~h7To4#2uTtNcBo6BqeBsM*KZ~|rPhacOi`wRI}$8DhwLY)fEbK7UpHaI2+q8A$BcE_g){eP$%YI{>UF`?aOe{9Rl2d}Q-Ho8g-TbZTWS}!S_G-=(9~I4`4mfCmG0TJ(q=1O8Ubk9!$L<zy>1&PEFF`8D99#0SpYCYfj*dqhc!n~5NOGnea!UN0d7+yuB?5BT`^pn1)h`l=!+o)CqxBIUw?TiqPHQQ2mz~ipSnX6mS}cT-YhIG?l7f*1Z|h8ez=n~LZKOYO9foL>C9xgbgBSRWq7E9)KWRQq?(8S9KztwoHIX3QLx`x2EtrRqbFKkWSWwBuwcB?vTXr6+GuiKkv4WeL0V>nw#o#z@F@*waFwD~DLDj-ju21Sh3asXB8eMXb>}2z6y-4rqI>4?JI8*&7oloD-poH0wLIpqKA=r4&-Q?kJ0?z)Np1>rm4)`Hvj=#r_5rVSv1$Ri%>Zql^3$C#rP``<0w(gigIufchQuTj&ILjhTB=x>d+ldzwwD02k2$;3o!s@mop|%R@jr2p2`--BqReBM=M@;KTu&1aK;uND9kc+5HMbxxIm?0Q9k+Zj97KNJie1blVUeN)ZvT9U5(NhXGP0xe>^$x$z90a=@OV@*PXjgTCuBcqMf#1c33$n;$H-os2Pd9siq&0b+)EH<M92Fv3LK&&;uW8L`+G_^Ihhu&QN{kTu5F+FjLnCdnO}&38w5d4k_2BJ;1^&w0~m}ff-2<oj0>fd&uXBmOVEYf1Y=@ad0Q4GcpqD+>^7*9o@#|Q9V*2MlHzWNO=jFzq`kphK_U-gini~Fn0uwl<1A?MMZQ8DJlq*2-eJAND>;HFe3IUs<ax%aAM+Gt<{ngkRtCOBKR|_z;RC4z3TpewJv`J;l#?5l^NBiwxEoXq1X@q2yLgRN)|@0_1HodI7VOPUKVeiT1^YlI(dE6R*A~D+6p!di!h=f=F(Tk)@u3qHI5oqjIbs8>*i%mK;4C;E4G`Q(t1+PMH|K&4p|bZF)w2$Lw{*(ZcF4I3BLSwif>pq?>$mxMu`ZqhRAY<^yK}95%DVEQp9MPAk0^R_<<bk$q{c~QAXsA&L9JDJsV0)sQ$h8zbn>-ri*<bS-I)aQOI$?PDTie7HSxo7>i~WfX3-0V^WoXySY(6aI!5M*E2xfli-n{J@RI#di5DpwMQX_kQLyNVrzTNoJu@E4(a=N%?h)FZ`>*B8=R!%14$-0^e?8dv($8;whpgMEokT}H3k}%)+*pk6Sq8ME6HEPoI;I2)e8=D|3u<h*=3bu&Bw_@BE0P(n&2J#d%RZnRoDaFSWS=RvJnQ`5KESR^3&B0o9t>WIzuyqy5z$cS;o@?oC1NtaTo_CZu8i7q?tqrPuE3|hNg5BI3N8h5@ikg@U=~y7h@Sutf=EVJoL6W4TfRF1w1OAOk}^H^qsy`?RU=dN6RrL`>Vj)xTn7>!*XW}pngrW+{ZXBM@>l8iH0z94YmI0C;qt%(*|PS%2MD6%ey&v9qV)JzNK{;1nL#)hCqf5U?{HFuoE9hHn}5b%yceM00hAqyVv;4U((lbfnI+B2SzN-SA|iJbOqyh&E*pvja|{^iTI8}1@6^;r+)`VN;|oL(Kfp9e)be}kTqZf^LOeMu5!9a2vCJJ=1Ry@l+)dK0;y%JaR!nVA__FsACGsX0N~`-AS`+R##rhv2GE9F4JdIhvr#G9m-a$-LMyt<%m||Asmkt31F!l@!r@YV}WaOp??tpz#O9LP$QlUL}iWl-Wv|w97RdTXTwW$<R)MAiws@V9%+|!=`N_G*-uaxVa#2uj~9jH(Q1)f1I32`$BjG#_H3*K3ZZzaBCTsoh89OQc8z<a^}+Ft)wTx?c73aL&Jp%%gyB7neBi<(C|L?}XGwhqA;VZ_>hNv;V0?K^G(1O@Q(f)$eHz>W3Mr_UD`Wkcq6SjzIhPlFn2WNwq*c@=hAjRTtYcdQp5Rz@Bs0oGIxGID-XzCMZ%Y_A$$2+x#;YezYtf3a`PLO=N~b<hyg*lVTY)XBWvIarZ&@&&VFB(#T;%IJu?9-0oM){j+`SLr=%J~O_ZysArvyWfkMxPw_!hniy1s{#3K3G(C$c^+-cpiy6lbr24G)k^q=1jC*eVdY6gKOpf_>KQ(Vsxb*C|F97L#j8`>5$~~!^A^0Jq?;Bodem2cXZ<SxjJ5luyLK)^`UwJd97gErz6rWH6CxXYOB5T;7db_xm!3$a2zMMgo{o_Gr~%*m_d!J-AJ^F6b4T~m7mq)_{2aR;*D|Wi*qAobVe}hEw(NlbkN=I)fMOEea#`VwNgT}fMK<P%nf>!AmbTO4pKzi&Afie4!syHrN~Q$;C23G+B-j#~nS3A=UC5>>Ji&b{b^He?qPS3Y7YK^+y@H<u8_M~G09+kwSG7mEFDz|M5J@E@z=$Gdg6?z+p!`43dMo?V8qbz*mzuO$U$c1uJF0KZ1?;zP!eOKpe?0%*-L|C5Qf*0~a~^BH9g0jTruBgaaN=ZFK7!3Ey=YCgQS<)y6KoXc3>`>qw~K^VKW)UX^@6@|5yZCcZ}3yr!r5#Smr3r~>J7Rk23+O=nr`$IJ>aya4L}%!0X|(1LxR9U$@_LF!YwmZHM6P0FQ&Cwfa9FEbdnE#D0~kWE3$jj&g77;2ia3bm|?~UBfL`qM*$fD2pGn>3%!ySptZ2<gWI`BHzq}Ml4TC`$+2R+>tj`~rUf^boWO9oaM%S|?^C_|LY!ino8r)&;T683s?w@$(>_eF;30w(l8#-{C2@y_feZ|{WFQjF)wsu})083f1L6{eE7Bfoh*70p^bUEotNTQv(29_A(mx-*Uan=rg-dX=1bm@44Ty}`=|0(Af)QP|r9&FTWNJYr;0fA5E|ahe;uKH6smk+sgt2%^Fb5J~EF>7rWU?x}(=~cB7stV-opVQgYh+DTZ5~Yq)xtC^jAifg<y$dHfdwWeOmk&}U?tAGN|n`qLGJ8(UyNNZr#-{9uE!Q`zocOAdKP@N%3djSH!@<=p+pv6zRZ{AJy$)JcZHn0qLR@&sa|%%mUUqt6lW_cY_ff7`1Ikqr4=O>APwAc7FRA*HZG>*?yY%`FX=Ka$LU^v*M|f3Wu&rp9!8k)3=fW`!bI7<Fc_Y{@yXO3rcN43p?)<|`Px6`S#@rt+)VmD?p`aJyL17Qvk5`n<~L$eajG{%ZVf|cC`0}8hDvgps(Zn?*{+(*#V0rFvM7N3qhDAGg_$nXw>+PaK6pv}#IBi{6o!RF^<|L2AD-%MAa6uUEX6VobJ*4e0xesRFIuQ7RXyiZwaI4+qKAt2Y9x&~zF<Ik+x14)v#QZ$lG7>0TruXULGkHyk(@A<6!X2VnHdxpQ7H5gZO_7o=OQIgLBT*Q!#tKtxk%J=v37KrE|+Fmm}Zrjz=6=ap~_)47{`bl*Sg`f8=^(VQp}9tv6Ff4IrlD1-glKy`Z8K?iNZO))>i-JQ+r|CTrS8=@{A%c8?hDMORNy#|47T8@9u3`_ttQ=@}h+CTo(mY2VUnGG6zvYX(3bF-?bk+=orY5L7QOPtE>}JN@=WCQlIa$qkN|}LRhDrQBL^wM`|_;lyFiGROps9LP(uXYU^9>et+Ar`qw7WAscqA(`9`+EkA|vUAq1GRl;Z~g_G9V?-5e@o%tg&il8i5A=yZv7~dbxSeu(RrE^wGA6DBlT3f5MGe+B%rKM2Hw{cb}J<9rS-D^k0W#pI~p@ko(WcqbVhp{r1UcI4P*i?RuO<BY{mh(X+<%FYB;Kcv!x22Oxhp@l>C!8`yN+EpPQbNi#eyt5FtlsYa)>iov&ie2hW+MM18)#$<IxHzG3bK{@^4+`pVf||D?5?)f*xvu~KQ>S4Z6TdDR-csP+Zd;{aZb0f+2!=lsrcok0?)jN33w+QXW`6T?!I~N#Q|o*)I;%WtTvnf=Q6&SFwU3qHU~xs7}?w1HxJtTN*;bs4u-1Im;Lpc;Of1E&`(@oVsJ3TI1o5dkdmSxTW~;x1c3wrE5T6m`(vi+CQ{0EkEFn5nZ8XXhVFulRvSil&diJQLBH;OYdfWYAMV|IGVuvRdCe&r00K;=3%X4DS>YTo;3Ly^Z}ynQ=eKV0r@nv>h8$>57>cVw;zSCqq{K-|e$!rq1s%3rbU7>>7KcA^&-VAYx<B8|I+>)%-+nh^d3;Y~HMIDNJOvV=-gTW<C{@hmXfA}!ag<{VCZW^=Z5qf(#Isu(MAIy2Aq~I=6+pXMbt8CQ$DBI+AM#PKO{Ow+-iJ_Z!?_X&nA~#_J^?(a(H&u1N$3<WgHDO9Gq&_;KfZ<i0hL#%^jRm-i~s<T00aqhFaR7lI3AG+<neGgO|pQGAH+e&kcp232tx+Zs2GyMU<7AK1`-7*fB}<%5;g@>Jux{IL~b^YmP5+eSvMN5!xRVZ(;^dSHOP*`t#zyxkE_5EGN>ISmHryr+XDJZ^-vrnQmtyLr1Q6Cf6D<*L@{?~S`WB?nab3$P{)eA-aTyUEDZCHWGT=ZcwBrY|ETHJU4m1)QCg7uHOW!E8E8BOItRI;B{JJx=;SV4{z?&f2Ur0-1nJEla?+;Ay@Qk;F~|Xd&9ouqMzViTJtFT!_?st9?+pf@7$Eggu|{g;c6onZh=@SUW(1gb5F!k+QxWVv=ku8`cX!jBj+P2MXvbww3MibTjNWqhq|cjzM7U?aVUTr6w<7dB>hVO_YCV<bpoQs!TKBEE^eq*bThjL4#Tn)LnDOCzg}S*F{)SlX)CVd_h9$q5Ov$0HSt95eLW@Z#fj;;t^IPW~jBaE?_u~HMe<DCWQy8!zIgU}AHjnJ#aAaF=D+nZyLC#w?rV&Fc(V1Css6uMqm&Q}fZ$fx(6vpVAr==1!LAOd7=z6`VC!_GL*l2;PgNLe7qwqY`k9F>3)EQ(-GMcACnSX`7?8M|bRlNQUc!1POu7_T-Sar8V$gCy32w`+<fW9}-$p{d1w_f@BnEG?=K$n)O2Lv5Ai|0T&Qx;lqu@SWWhTFrqF))+dguduwPS8U0r4)Va_ua@cX$u4xL~+?x_n*G;vbbh6_YSfuer%O}_$vf}akqc?6bj}aF5lYE>%Py{^O^ar%2o)yFuyssNfP&iN<Pv0nnZHY=U^8!GHUX@w<p05+zTs!W@f?$PRP|ZKKi$Qk-*JvP`uaZ2{csv4@(GYX2~Wa`!Pey5jk8W??gr|b3Sf4VCYj2Pj);uWr}sJf-mPqwCU`9$2zO1k|)&s$kYR;QKZp~gvUs{y(TM(xN+b-bRUUoNd_I@xFw+G@oD78x49d{0<#FRZS_{uOX?Q4MbmWe)BTw7?eQQx;=3lm$WB0SweLw5!`{h!Do}IkbiM9*KSucXl+Yat5{1Yd%uM0SNYJ^YPI6$ilc63v1hL;taSt;lRYyFNG)q>Ht#fz6XYjT7CiH&c<{tNVFj%hue|a>#^cgSase+`S(Q@Q%4wI8g5n#zh@gkoGr-#KztdQ(a9b*DxLdOJU6=qkidnPK_`iI~;<Cj360H(#d2Qd@m0Y7>|99FRP6Lyz=j898^9imdd2J!?nEoGm)&Z}&7ev}$C7AGQtb|>|4*x@){4>Zcr`!!fuQC(NfTByXaQO;${IZh7*_m{C8I<=>L!d5WgAwY8kVc&ChP^JRDK#F3T_R1Cw@52nPQNcYsc0?2*St^`fA+N2vZ{4bdtU5FrqG*P!u0SA)E~6A{1A}|q5%P(>!@w$~R=N4V+M+O|<F+gZQpK@RqY)fB7SeY<fS<~n{{E5rK57abXsK4gX-pdAd&$4485RiaO@cKzpsoVpe7T=tH~Y-ZdajgCLta4wvj>pyjUuzKwGMACza!0S21K5kwth)D@H~<VAon}`Cx}WAn=Qpk@O*GCCN5b;&EDnji$ejCkU`kr%1Z$qo9CK1<wyp)umO>C@Fo3`k^H!2>fFT5aq<6_%b{^718>FK36>1J+cfx`%FhIpFhWQ0gNuYGWsat(>P*u-fAj##L<=1+iJQKMu0b2|7HnW|#Bx*A%P(00Kd8vtmicUyiiKZp@*|mWriQqp;-I1Z9E{_Bs1lQ2M|XUZ;9=U7wj71cqPGX5YVzD*FN5{`dzpkFn}bQxjACsr3_4%Vsl#`R%3sIO83F$&;M9JG;H1H8cmKhi74n7&(fRAZ`bJ0Oq)$lX&zut#=%^+eSvgMnY}nXipDDK5(gv^pw>-Nqu*-86s4-(q^#a8?M%2O3Bv?xtAS$Ye132<nqV@yyB~{D6OIUWPqOjCoVEI2zeL){nv=_U)Me0k^GcEZjb)D~c!u>9-&f$mMqbgA|*=Vd1B9lB;E8EabVM;kN!5yBoJpr=`T^CghH#jdD@6c#NqBq_gO`zLqPq|)yf7MFSJmhwNs4)W_h+k)<uoAY&XN-)DQ;aLI3A6Oeu7iXAA_aND6ZwknPyuS<w%uqG{BgT>tik&xPKW%NuTX&u^NI_s$|2ctzAegQd$gr1r)@A5vTDfsU?{k%i%>1X?F8c15KihGH0I}ixMs#T)d<fPKrxyVIap${<Q<cIX)+idn@cI+lTf&*WOSrg#+Gb1{fK`=Lf?yUL8{%8TdQNhO)p9!+O?<xf8kOpXy)oQkEi8+X49yQ)KWZ;EQ3iKUT2tjP?1G$T$LfDd3UkYu<2F~2p-zmX|U<cH~{*?xmv5|G4yKM7^RjneHXr(50=FXF=Ge&(@bx0Osv%Y@5Rh83+3w~XabC5kG8r24G#}w_!=cpIt4+!=Vcfy0F+CaktZ_YpAf2w0#jN^dj`hRlgo12??Wt`gP>`T*Lu`bs3*XrK;zxMIO`FKaMG3&FEsX|tXobi$;`2s$lJ8<Qa6QK5ptXx2-KQK;7h5U>Q<=H#P30S@alyJ!KRw>$nF`uK@lF5V`{lP-OW~jNXN!qIOT3W^~ytKOFf@@m*pqGo9_J*az^344Az@9S(`5W%rdA=C&|@GO2b&fN8SH9_lPxxph|S9Wyp!GsM1_yR?eu-0ZYh|53K1$zlJI%9jcf6Qh0Flaz|Ro@+?s+=E|OIU8vTq)W6tJExnhh?#dI@cpw$k5UmOhz740XvT*+IA?MQK(Y~16FT4(~Qf2TT23Dewbr@%!s4Bf1;<U>58Hvj_P9-#6Z5fUK|N6Cxq6L<wkr|w4d@^jkzDFm&KDWq9O5Aplzg+TFs?X6jw7<g^)hiA9_<nJCj>{S(bOyu@eIcZXiT^C2nrk0_BSu~9jw`}NUsdDsU%c(EZu{WAo{C6O@dTb{^_uPl=ibN+k894MtD-4uP7Z+%hv<zzWX2>n0(u<hdbLf3`YmNTDQq%AEHfb3IM90gHBvCVrWz#zJ2(lM^?uZE{|xV6k&w<Ifn`GO%Rz3nuEGufa#o<~ST>OJ%7HHZ&<8lR@JH9CV<JaAXUkl^!b4&%qt{PEmrB(P4Hx}gR1}nY*1;={Oc%5QNX}6zEki6tU}<6$&;k2Uj!7BK1?YzFH}`AqQc+;e2V4Tp+S6q)Ll@d#*dT~cRun7WdR~8K$9Qw#(Xxsc*h5wa4@+R~(BeT*_(GzUWJS%Dqj~#{Gl&F1PJ>gc?g05np#fabMHk+aX6~S-^Mrz9WSTN6fmsPL<GoW34t^J<2e%9)MRl3){;(8Q8pJT@jZ2u=PqcJ6IG^JMjn@|az^7wPnw3<U&pWe>ve~sZG9t1}9Gs*?t^Y6Y`tpL<kBBM>A7_Q$cA*q66j3}Ge6++~#5#2OPCM<(i*FDKbGj4BI8Ia({4jErQK?A?hMJBj$IF;KaIxsNh3Rhrp|&+FT;O83b#^bD|JikN5wY;vneCsv1a1G9?P8Lsnn?O1&gR7uweXfSk!2pZL|dTxm{jGQSKrfmdUn$JRc^ojx*t{rak=v*k|-5SKYRe%Dam+Zf*^?7fCE1$lrEmq$c5zVtKNgKK>!(C=BuV+0F+Di;F1C*pv;%B52=?l>F|_wq0&;;5{|6-gV%jgiy)42Vi^WLui;ilC*ibMz+DCP`27970{v*5pkoD@Ns#5O9<}N9{&t<k>i7i`o2A%IH(%KwG6CX|GcLc@`Z1LPnbohAnORLwabJWXmbh&^#!qB)Wvw=8Ez(~7S%F@Umska>=Z%9u%Zb!Njzhewd%d7~5pWZS*?iA{rXCP*gNmzA{Idj^pjZElP7C(yCvvc=1z{YoTNTBEi}y1*p#v3N!?`1Ex@fGh=~saHZ-cL(LYxnIA|ZrlF+U`Z^q(eg)ma^ZqmY99YXcI8pblNCK*80=zH6Oa*`%Mqw5&Vda!6BQL%#R<(yp<?O+W+aMUbu#5@p{OW6#BP;C;Q$l&i@XwJ5^?WHK)_?;N>WK>{pN<W#x_f+mQ<F&;3F91CggfT5U?w}=m-Dl6WY^rIfck5qVC^Q4ES0SgLQqzK0}WmiaH+urzW2y)vje@IsdCXA{t_jd*N5Euq3SIo;kp<VJxAD5jQtNV4^*ZM%G3<%%r@Du3f(mRnV*N`wp%TURys!}&5d--!*7L^#jc&f)GStSDi{S!TFu9$R8@9?)jNPXlZx!gY<`gO=!-KH-|2OK@`pURwN^+9&2dJIL6uF;i8<Xz9`f%OF-L47$T^tW}lt*vFFo=uU0phZ@_DoSj4)|LgJkb!@^d1`@EBK8xz!SGB?Khqj>_hl9&S#V%l=|B>!&5++${AWQz*IF~RhSdlT#`VI|2#2Nb9T`>$G1K;ksC75?z&!~_^R<I<-s^zwyIj-hO+K-7x-@JXT1?_`m9WiBWpTi{<rlE1(}<=M?*KqVw)dO($NZm@4`XLi=d!=B+g6rXNH)>sHMj+Q=|e?*BEBcYyQEN1;q3GkTF>`aAC-^HKePmIf*R!AudD=VFSq&uvg(>_F4IPEuF7Q_KG6#k5Mb3ZjX|91XNPwaro9A4dzsp;sxpm)OsBbCK76sP>y8~-H?Kv<Li}Rh5CrFQ!wz^(j{oe!cNzU8L9c?s3|3PDcEM6>dixo)J<8{zl}rIl)~3d+vIR@*GG+~WLy1r3t*P}quT)Wd`1`KSd|Ff>GXpzBX{9NH7n(926MS=DxdNUlzBV9ZK(4SBKd6ZtiHGe0Og73knq$09jky7554DXaef2|G{;l35lUnv}J|bQ2tdiL^eTT~4J=m<Ha@{wDAYHC$BQtBkF^A6omtz$$Gb@??ZHhZk4QO!b*T=Rp4>!b>sJt&%(~hzvoTEn5u?MDDtd5CgZmOo|AL+dGb{&*wl)l_gI$`}~?o3IOwjr8hGjP3Vl$@eS55QgYc5l`b0z;Swqt5|ohub%Y;953Y(<0I|{Q&bkn$&DFm`dqW3V_CqRSnH0zuUyZ{9I<b2Frr!q-tX;Ky{FHJp&qUq?XpWF3&Gl{uQW?Ks|nOOHp3UtU)}4K^zl)A*>laF&oN?fRtr&yWT*sKVm)&uf25Q_GTdB*K;hee5svya3-9sD}Lu%^;b}QE4!1e#k`uPKW=!{Fdj6W?LZ~L-C_>%y5VHrsbX3l6&TR5xu)7^lT7*xTqHy**faVZ1$`DC$&fon%?58>9En|rC6__3PE*&&AMv<;MxlDhZ^4imv-oi)c3p$b<nn67U?8~jRF^xx`<~mW&#g~l(uZn!Y^~$DyB<6VKC*-sP8oEzy)s-x&tqE^&P#V<U&#vW3WNXxAI_?E+*}?~RCIIe5m2lp4|Km*pG<s}L`*{%R*zNf%K)yb7Wda#LusZ7qIWMvr=YW}-qARBUX8QeFp}WD>&4f%U9;ZI$(DWm2#I(Q_=Y=ws?SdXq(<pAriOtcZR;7qaW_7v1k9a#iT}RwjD?2fx5d}zf3^W7c!-||$m1bRpd%d~iFvBIBz0>Af4D0ku&F>!9Cusj*p~MR2$PmUu8|ayet73o>b7Ck1rw}3sevq2!h!-77ZjxyUmDv>eY>u!`GVhJi-a>*QH!CjBC?Ks-;!VnJesRwg0Wv_7ah#G1j9<GV6^b}-ZoCFHi-yq2l+us5eNE&1TO@~Ib*)SRlrk+e(g_fFAnA!>RbemH1crsP#8LZiVr;TB?WT_Z*7WihR!Af*7+T?e7=W`Y!2uzl~}~`Rfq0@U)s9m<8=2mu`&YY@?Nh0EU5f9jLqA-$wdUVC2<PND?~J5<|X%^B=wK+B{B!V;!xCX2#=Vsv+SFxX47GW6Tj*2RH}glQvEdM4#usHsRGoMx$OJwV`b8w#Tu(w^C+S}$-K#&<hKZzI@A{X2<lj(JRTf(Eay|b6eyrMU>kWN-ENU?Bs%PAm``;P_A#yvEhr-s?f_Rtg$IIZ?m3*o?g<XOgIlLHTBg?chf3y2j=z-t2Z4?s9T$)>)b7t64R8>iK_NW?a}Um%QR1X2AKT!i_Hz_X5)t8pFvCVvn$U#9CKRf_c&Bx1+X`1-u#C;7KpQMZ{0c<2EtDh1eC)|D0rt)URWI%iNJM+63k5-CF+8rxpd|cy)pA=x0a(yFe(o8hUp1vLm{_mCxAx(+=kml@+W?Es4s)OZV#u(I7*G~RwSsQWXU{tD2?1apoYp7yZ$0FkIChUfrg|J@7p?Y#hPkYjaYbWo7ufe$oLw?`&70BLzb{#ede_~az4c)kqS9d8%maKvLckxWCija=$t<_<|HNhsU!F3|(#)C){YGWfcjB~r9d9v;ur9XV&4#OqYBzUKV$Kg2zTYgynYvFP-eDAnLp+6Csk?ol4nLhvBUjNE-ax3W2xZ2=hT^XA%Kf~wNNTk=#`^&2VkqdCjh%Y=5Hzl%Cgzu{Zbua}l>!Jf1Y$@*;4VN`m(+A)i}{a*I3TVBj+4_ipMo6;MNva@C90i}edyJ{yhkN2YKr|On1w0iENql8Dl$MyRPlwK8d4TK5C<>)9KC&0IH~*lPegL!eNM2R3Cw+6#@6@nk^MgOkffXt?bxz0+;7eJZ!9DCAjWu;5cLUBmN5ERU8hYiVP3giHjTg{4-Jeu@D`c0#}vmi%6szvpTS?1l5pYYKQ(!k?ThFl7*;lP2KzuU@Xnp+AcNhs=VY8fC*#V!0a(f3*HMTKhJ%>Q`+i*My!T$mD0l&>4GrUAseauODddmxaR3McNE~FSVKb!^MS0xtO~dZRO$lMe1P=+`%K1A1e+i9F9+u(qa{h|C<oi0hk4H1iMQ{9QR9R0n#u?Ij8KZiw3T<J5CylYVAIPB_7vx`P($bJ_gqQ14Z8>LZ0x9F?ntKibqLK8~L3)|gHig99UPGkSLG|Q<>!kYb({=|J#HD>4qO>36vY<~i2EhfbKPzIaiJ^ce-7<e@LPbH-h@uQzTr;E@s@6~)hkBK#L(nX5;=qbpyDK`8j@)J3qcJiur5Bm`K5~e7hi5y3_46?X_234@eVdRrzww;7k1o<#g*UV~$1P-ty=9MK@H#sc#q<x?RR}%*p5(jrxVa*AC2k(UTZ?&!bcU9%K%@$rhQ|t3vU|u##`luCk+(N^x)572*BR3l;B<4e;6P6VUIzs$Kbm+1hO@}0zl%+nj`NXx1wZ&43aw0*kgSpa=KV0GZT14VY1uuDbF8rK2PDpbK7iQTh83!J$ZeY6E+g9Lp@CP<`ZCm50a;IaJP59#SFX?-W{mR)`~*o5bez)~#c2_2J&JI9meCtjj{;C)Lp;=PuuWb~l9@NyAIpDxi$b%CeZz!b0vrtD>t|Q1h@76++1EVW3%dbM&=DJCo(ViNs1rT(4l9}Q_hb;$Ax5*<E?uAJTNIG&{XQlIFRpt~(uQ5zv9Bre-qJEaik38U<ZL}NLX9zLfOk+MIeyJ^j)S#fScD81`PY-2B`fiGHj&dyA_>QW*=xk5@2Yc}#{{KDpz*2Re_k7`rA~db`_l&0S~LRuY57a*L+v<wox8QPR4)*X{8So9b%!Nxh9k%|q)Cfp%zFE7DvwbfdKep#a+Lk(s>1@!-c`yIREm?XK&=8y_gZv(6#!0{jlD{`Y7?QCUP1R`OiBOWxJaJBUZJcx@r!NZmWIb-h}hzWp*h<e(L`%@&U22)>)s7i&%1#~U=;wWcHj^>(y{VnTkU}17msDX*~8yEtMV%v#njt&0(1fJt)@C%3M`T)=p~dkz$GK`NXbyk7?POz6lsDwR<~A{O;r_8iVVgLM>EQ0#)7mpP3U`;fh;?rWxU_kH@e7;B3(Ss_F3AvppZC}b#KNX02ko+h`_OK|DD%NQRx{1#;674%i~ZFT2gQ-&pqFR*?n$YTZEe2F)N{E5@8I=%M)+Zg7efqv(;C};8-)zs!pRBEpi5zfJzem#?m)KZC6CD_M`62pgZq`R%Vn$!-+%McXCApkCSUp18)G{P^#yYtAyi$VN(pv;MVwwVDl4z7V^^rts!_A`FSA8ryewSD9{rvxb7L*h?PSO>{O+{9ESlfwp4Dn$TiG*OGVPhaUJP3Iy4xp4qxwS#*`Boe#%tJK$GxGIeX*6dVHM$s?H&hFYt@Z014_5Gr;Upbp}*$$Jg?}Xw_)ossKNlpXsb&++ut4Dq2xCL=j=FupO>VHBk2gOmc}t-2hEw6hAEO;fQcF+Ri2FpXmv`(>ip@z^HyS>?LUwtN5k+6KA(60l8VufG}z~d`Li^O;lazq8`CyN-k)!xiR?>)K4orHT)Is>(O)@A7~a1Ybr42xRSped0|@^`ZC*b3^aRHff@$h2{NlfsHK+x4=Lt?MV<e9nMQQuU<RhAtLP5f4ANGenC(ahK(TueEivG__KS+i%{=Lz<r%rh;a9;&!d@TFM~nW1O380>s>L7{ctB>!^RDL8@oFYV>)81s*6u%T^Zypd_k(_adZ!{(u=c#CL^3=w$^keA^cO&Rr<748#~?gyD7mJ#R1TfX$_J=fD`boV3HqANG_iTicHmi6x#PxC2*cTyMQPL*;AS>71u@RF!n{E~mV-SkYJgDgq-?^bnu})rF_T3C3cU<KUJ%&^z$u0l!?VjPXFX=@1%q!ZJ+jZgC47Jym`wRn@?qu*cbC1uV)%0ti&##`=^AEBY4pKv$Web*pCNJ4JI$ai=uNcj3=GIgS@9}_gEX*Z#GdC$ez6<D3vxrdL%1DU@L1+W%|^_2s_q@A35SxtW-~OhB{Do_L}Z;`_6;6ZFpBkX47dls^4CH0B5{l`L59P#i|6YHre@2!f?KigG^hpwWSFY%(9&(j4)2;Iv5eixg(J-?>k5L4Zw<h^?AXKUwh1U7thHZ;Vb{>1Rj)76@ywJj$TN?aYB#zrG*@rYV4?xxo<x{<B#4inb3z2-En0liaOui67b*22RlkGACc?_8dUovHjN<Y8$j~Rd`A3_fCRs{9Q=9P7D8ykF1K7VbXC+4PPjXFkQPRq=P>l;HVx^}hV^%O@mw7GQ_1|P6u@OMGVRba-FV#Z_0dN1plNI`*TZ^5aTTN@K6@ru@k*$)%_oy5pBk}3S`(bnNP0qSHk(YtYmU9*4Yx+MUm35JO)C8%QiBVM%b7WTG&qC+Nw8-_qv1Bov6Qsebp!#+9ZAkxxzZ&r7t<5fdG$buF3&YoX7{WCz`;4%&ts%)ue5(qZe!E#C7=oBdyMwV|^Z@Dbzyt(%Glp(G&6#)t{gM!Zf|z>jZb~jkHlR_46A5$h-ew51Q_D&xmF!9SS03Yf%v4hEIS6nR2#ysrFTRFmJ&QsdnQpgR@U0{OuM~J=HO3>(^2VhSC4=H8G*$Y3I%LwYS2z(S1WH2Qv8x#nF%g=4ZaK1N@_y;`cTiH_R#!aG1qKJz0Q^ppz>QQH7^@Rf6brwpqlr(pqK{JzaX(k*U+$-7RL4F*CedGC&<0%e(tN&mn)9>z-M2c@R0-?Kvr5m@ETX-RX34yqycgJ1KT&SELvCaFu(CY@S_kHaK{u^f{Q6!)dmBJxRPSN&6}O%q(l5f?!~oOvikzBNXdy4R%Y?0CP6@4qB(+QdSSUW<_oW!L=7&pS8Ia;MeWE;NQnwlTqkJ)3zF7p?s=VC29A%55<LR()>{#{a4^l?856izB*8wkjltBI%C=aG_QA;kswg)?aALl!$wMYWKvp*&OrqTqzuoOdN2r}e3v|(<%4tAgQVJAYstQ4eU>R`$X0E;bOy@}hPZ=!cysD-P~lKDD#xF7!_k&0_VE<>&rt!=}QSHhx`9qREZWZAbn{JhXbu?s0Xm|EMEUuTLt=}r;T*k=un)dnuENYtX%E;}D{hPngx276)Y8htFDjWZI`FUkO4<xX|=!_#{fU;;ux03C|lx$w#G4|UNn+{IGxyO1!E^Vvm%iZN`NWPhGS&=JWB)T}fs_!u}HLj6@uL&pTNnTE+H{2I&9XFxO4ub$K1BRfvvOifffp6ou9XQTrvyJ0o(8gDX%SSQg@S4SKQeXY{aj2AWol?0R5S%PAYaXxEt)9Q<kQ+#86_(|g0pGcISN$97dMH=!A>?A(Ff9$p6^{ycH5%R^A6CYmWe8lp34+(>oK#(1ka5RHzy6S9FH7g<DOCp@JHKvs`3J)FBI#=SNcCSg69)etmrJD<}ljCP0owd?4E;N%CNJ^~}Y6gM%@?GlY{|`ns*$E#2@i3vkeZVKsa;1Xo<!JpuveD2392*9|Wv4068Di}O@_VvWGQP7)rWXKGiW)K2Q-xgrQl_;S0ozpGk>1)9=SX-{g<UuuLVfx0&aR1Z#u-v4LgW<nA0-yGFr1?wzF&Fmc;Md5(8-YB7NvBIT2RrVg_JtLy*1ZppH^4S)-zKVR_Z#};KV{N<c&-Jr{x#P@3e{@*||Bad?5}(Y6a*n9tWp?tc(q&W0BU-8=FL6=s8zP_*F_`LUj}g<24LmF@eKJW?RF<bbDC~q`x3!Y~)88iTZVHcG%^yPnI1<aIM5|QP(<oQ&j&T@n>b{ql9c13k)QkCFH_2kOag66UyKHcMhJF#$EL0z`>;DVRLOrPDy$05PE<-R}x)GckIwPDcZPN?}Ek}$YSq8XXt95fTsf32u$DmiL{KD+OVpSQd*x`@gaLkAUcVAVq(V15umQD=5mm9heLU9V^r1H;Z`J4a~P;6sN~kukz2)_L_z@spb6Hw3<#abtp42QU}^xNIfSg+mbcs!=ZHqW(~SW6B~AxDQrS($W@FBMuy)@DQ(hCkdbREb1oImrQ<Re{(xxflR)mOm0cRTRM~>jUSKv2n%eEPBuJ@`GXp~ywdov+Yv*pP^snj6eL(_nY`PH<qpw=Zx9+?g}+S1sa-M&M&Q>8^CTxRq@Jisod5J|MfkQ^WQi`nP_`XTShrKg|`id)kwoDzOm<O*8i1T=&~4l<q5MQX>L5hJ0QBFMtJ+xp;x_r(h0o9k8G<hO!~Reyt300D-Q%~ir7M{xjTHY%x(+y)iX!UH%n{KV~I_vUzGUsAGroB?c%KuD36uSgh4uV)>EN}XslIbCkd<~kP7*+#Dlgx7A@KG9BV@l=K$Nt5j9T9^V)J*o{u)H1J~`lJg<ub7yGH5SYNuEXXNS(J1Rm`;}I8=@j;Wvyon0p~i1ixAj+{1^ZoJcX^2o+CTI8&3{d34H*l)a78!?1w%}@MgmL!n`aE()%PN>yxigDEJUqT!mR7U}H#&es0TgU6ok^#CoGAacRcNgke(~n8ZU}DvOC4lv$fb9gC{8N}jN#q!QmAbPmz%D<Q5n3<}jVp?Yb9lYQxv5*y@T;T58#(38EPWNIgd76H%U8hih6MD5&mM7GU!^ZLq)Xv7^zyhD^Fy^_?dFi%Y3wx5$0XY{HD87%r_Nx^ATZs)(_tn8lc)mVXBw6Mo3R83veBoq`!QYTrQ6%=5HsYjua?5V+6ECJS(#QJ6%t@Ht@UT(3?m6eV{MolXv>fIHR@fQiqtGej;0i7S*aPQ7n%q$J?t#E=F&WSFHDeG5?<f`P%HJsBA6pmg45N0C<9w1%9-K{d=(y^2S_Wk3BH@zQTb@15!Jz<WKMj}Kp9VeOwaIc<E>HizB)o124jnK7MGaxj9L!#a|V(sg^x%a8XXm=BAJ!kL|Ke(ejLiaet{Q{wK2}MvM^7{OyjVWq`i<ZDqGvb%Sz0%tVk-h|2hJ`CL_eV)`4DAQEtJJ#apj+{wR6R5A`57*hsIbxXQX~Bnw5Y8%yajf+BmoR`MEtoR9e2W?0R40;g^Gw`Z;uZvR(F97&>@1IbQ63777!CFEb?6amOa@nD;3on<M4S<eS>v>Xhjry&haBsm>M^RY2lOUov#2QYA3<4h<}%sRVv58%24Dd!|4#USfPqOoTbko<YEfW-qy@qt8L)RTd)j#$t#RI?BsSYnEv5`TZcijQuX~ay721642`#!tyu73#JGfS%aU|p*vvTuwk<ywl_r;-Qb4-#S86D1oAI8fd{20FkPJyYwvIY|or^hRd#~}WZE<TlvGu+D=uh16^U=fGl70dVpk#@n8UFLz_vuVfDGQPYU#v3xMt|C4SW#l235`>7TrqGn>Kp52LtBBD<_hjAW>4!}tOn$Zgn|ZS^PlVn_?4v&yybX`disPgyk8%+03M%G8-x4*2qH??9F?3svE@wnJq)?`uatbe-KKqK9rqFu)zYEt`@7cJRY$nVhLP%LH`b(0K+3p!K4@5Z{epN;EJr*aK$4p}D-hlziMX~Ea|5j%ewnnvAka$%(7t^%FWpry2r_Y#eswvKQ1jz48~X(HmYIai=Z^lfpP*3{w|us8(JmcmCSs;?QAR0*XmYQai2`6&h;kQ@*5T7NIVXqg6;~TpGoq$2UEx0Lf8iz$*~c1T>dEa0djfZIG%}BT4cel-oFWheVvuS6e;i+<F9%%Nwyu&0L{gl;pEH|FSbF7}yGlkOFM$pYayA2b8VrM?%=$2{@N&YZdEcO+{OdOj<jkVp@bFtL*rWydEP;n5vmk%-hE;O2CM_Lb5ikI=FwV(O+t`ZULdW{apj_uR{*F?P77SiLOkau}WgOxa_bbu5I)MJt(knW~l*r}i3J5Zv$d^2KRzMM-)>x-bn|nvHH^hqAjKu56+&m*urdcxErI`K-6pK8(XEo|511MMyaHFXY?Ls0VXv<}y$jLTttwA7$+Z|~MMJKB;(>AZr?McNbL+Z0{2*pvt1s~1~5hd^%f5N4tb=8Gj(yy&_O7`h>;G8Mz8hCv1gt2V7-oeEQtrhcKn_Q6R02Qn{1L|>18lAjlMFt&@jsib4HgJ$FD9>#!c4JGumILU?2~om;4qfTWwKmmbWdF};mfNhm|I&%$9Prs*7@9{_q}pm%k-6sH<eUruFl{Ctig0}}m2|H|J|vFaI-pCV;fe2a8Kq;>O7DDiVDZ4jg+mzR;u)@JIk=AlX#oWir=xVMF7Q{v7mmYF!W?a=QkkDPut>@OJoE*)6n0DgXO&M7f*SJsOqICwjMHW2-y7=^T5VlXrb7x%2m)GqL|yX-6D~BNi?Xy1pV6$}{!`e5yKg<ai6ZK=03BWfh9H(U(t^cN0(D|%AR73tDjepBS}+0bnYo=4N8oC)-%JPtT7ie0^u4VPPd(WV6)^&j2bgaThP8W0Fp*<Sjax%oFtkFvT(mHO({G){D?RYr;e~DS-&C&L1$7ej-nv>D{ny)(e$65Ui`T5H3n-lW{Z(k3G}>Q7PRmt$iJ})lj%pL0?4*27K3ENRvSIp%>lRbf{u<4Bove)d4c7lVk%il()^1y309f`Sj*f5H>JQ0VVs=;fc!vNmCmwQlVnNMyI#~xO;Qj<vSpfN8>PPIIsy@jCeMCh#Q5+!8)gkskgTm{}>C91bq|R;i#io!46gCDNEJ+=F``W81+-%YNn%u^nz3l1XV=UDUBeY<lsn`i$Y%N3DREMYZRzI$h5xbV7rhy5QR$0Rh#Rp06ANDp=r7yv0**r<)ktIQ!ba6Z0<am%K$Wy{SnS`hOVLPfqcjN@ntJBR<HBw-pZpI~-%%frK8p@Ps1l@=yzoO_IjC>8fHHOxi)L@GxpM(JqkOJUx*v>~Pbn%nuNa>4eE*YY*tN3MyNlH`+^bU5!sDJ>rBnKL6UMq@W4;!c?fpl_m!J~neb;jh#y$}tjsT~`VoD*`d`is4~`@J+6VIP!7{H@~W<)ZtJAn+8q@1ytjVfw^A@LptmH?Bc5EVEkj`RVDl{*@T#x2=B#*%VPs0@NGglgWfL`$Qk2Vems_x=A<cf--S9)?DQan5lmh<gX6&H`W%IPf9!>Q4}K(ZA-=L!NedwV_1m{yiAGm^X}067(4u6p&d=$x5MuOniHg2vhcSuRR)VQ8~@?0dH72bTwVFfaoa!xuB8!JFoslclTvLUWPmN+Yv`Q?eoa{UU<+7cgk0HRWfMnm@><tKyWizyb%C0xOviJeu$!oVU4}yP`F|soUC@TO>L$4=GJ09H0WWuj(M?i(8Kq<Bv@j-J9?N)8LMFG+MglQ*F+90SV2F$l$yqTvLRdSy>>Y{fW51`skbtG@8Y*1Yk=`S?!=YfO*CD&_C3qL`f#8XyPq@J?!##6RJ}(9_G>);f&p-7UuFkUR9TOdnn+C5e^n`V)lZ`bWKvTZ_RX(Qr*riB^`<}%-5A+S*@RM>iOJ??(%q(=mpY2mX+_nA!$6el(d)@bRFQJD(n$>}URo99c@IvM`O%5oEGqh$yg^|h&`!NFW6K(XK<7h*R`RG|mM}8=tsposoAlnF?Qs~Uo_u8dIxCJdpPN2Es0QaU949Kkx+Mou#B+(hox(D-9p=T|g`d5lXMn9q(+2eYD;*Wu|6ja6=25n_+)q+o7cCS%cZ`YI0?)iZQzvB-)W+Z*ng?{eLAtq7$v`}5r+QtE#RIIYi;(71|5iK@!!)pFlULXwV0AC=iD>p6wwdWdaMFWp)>xJ5DX>0eem4c-nbYN29!&Kgmc36FRMm$VW+35)#;R1EA7T8z%JF<g$(LEdIXp#ZfHFS1(oKAyPpOB9(=xQ=o?PB|I^L2@EhML~<eQ#J_Iuo6m0?~+sR0oO`;C{jK@YoQA;})Fe8zb@l@Uv6W0xfOQ?)vY`9VXw?K`NB2k1Bzx3LXGpk89NA#UaCEVMD`ndvvS@_l*oL2UJRW=H!*gH&{@LjU8>lzc*Q*Rsr)wOaqOIH-Bd#gKR_gDuDu2CTemGAQzR)CCkaC@y6nUzN;y^bhmvD@&p>umd4evV|KHxUTWm8gv}BLTEUe^$(5f8wJLZ1Ham(C!c>Q8ofvGU4DO4`E&VALKTlOk^PIbKu(O=<u&QU7kuW~Tpuv)3RSTM&#E5Xv6mU>#Q!rTzh-u-)R@B@46nK92Md=U+3Li>(#tk}^HW1X8w5Z@M<0>OJx9!iiuqG2hH0(?q*&&>+(O6!1PTn;5kfcwITkAu4!eWsE`oJ3}5=TVUnCCjS=sv_eHXO}&wyS3B2`LbWZ!HKq`JgiH6iR+kgbBp%v5c7DA>SWM=kUsG1@~5g5d$3R1BzPAKqOvch4@`KeG4s+E^XR?HTZh{*Wm|bC7Z*#0>OJ()CdI}fyYX<U0<=(f-PmpV5jd-P(F>xvprab<#?=1H-RLl2%%~iPNGy%rCJW}O%97v?ZmbYzN<CwVE*eH{TSh5c_HLiYFNQRBs9-Ww4oY+wxw;D{Z?o5pM1|zdf9PbHO&87W7l)hNyGP7WwgZ)VpON8f_ADR6VHw2gnCVcWDR1zAE4bDIP~y=z{}k^U!i9w757L_AHP7AL%%Z}TYtVc#gYr9f7YXzgN#Cu6=m}<i3LByy%cL<CGr;shv^1M<cY=)w*w#&tJn|~{EBbOpfD2wN$Sc}`)UIYtIbVx?{?yu^UEyh{D@Bkxte!=OA0m&(eyTs-V+FHp1QyXE4`XvV+TRU<XDK1d-YFG^*!Fl<`Xwe#0b|ehbY7Vi(Bx|<x#s&dpmCzr3#IvR(_9+6{Sf^?Ji16H!|EGn4`0()I+V<DSo%1%epJI#~kx5`2#vZx25eJCBW;p{YpiCW+V;5Pwlu_u?9;-QM+LJlZ$Fh$6PpxRj1-)K0fdozYD9DLguU%KE~b>5g*Ea{DH^E4aC&)iMy*RJ$yN&+Ljh=bG)Xt4^3RP4}nz3cxbMs_ZxA$Na@G_s)7^{P}9RN%Qrr9+2O{<SUIf*r7nCGV9N%0g96W3AInh7=rtFo7qEvUsLLisv6s7cbl@^-HF(n_hHFw4VHZIhF-3N!dFM<CR3Nn&e)Piv66vC2O}*H7&vj)^yHM`rC|=+)Q6g4w$V_8bA!b(RO7?wMt{nGn{use!K4!ke(s&wf&V5R#bEL~r!r-OfidsH(*dMrCY(!hEy+fSQWpP{zVKFpEd?CDD69ukM*gY!O10Xsp&#EFGgW!#Z<j|3nM74njamBOMW`_%Ds)}bdiG6DwGPvi^mgt9Yja&ZR(dcRVOg4KyAu>O}a8ZvdXW)?<^!UQWA>C(tJl*J-WJa^5V)>E&+?H_I6?q}v3dy%X!jiuhPhUHsI{tU-(|y6XJff?a%^m<DK_oB`eA;K5evQ<)`s57#5!Q9<eCq-&rd@-*wBFtZfd=XOp}sntUFajLdIb%0O>n&fe>iea^h)oY!@p@7nGx@phPSM@y)_*!vmplg;CDo}9KpisYC@nx_9X-o(%x!ED7evg1sG;r%?k|q*$qp1cK#>!6>%+I*5xKXTpK!NA9d1b#sh}*0$J7%CF^3H5?@-4d=37{a65@83K~G-u((o}3UVys{7WOc4+9ZMwnPwSbz?c(Tb4{ZiLs)Z>OSTxG{XhOzhJqmK&VCIChZTgVONOGzs#=y>^u*)zBV)Dm7s@jH*?EqSnnV-lJkY)MLvJq1q~-EYtRp#j8IiZ*H^l>)LhI4jNMd3DTGb7Ta43DwyX*LWoln83h2|kD*_1B3V}g{*%uo=K6HOQCGQSsaB3B(8HH1kj*S{jseJkOAUQ7a_>zl@a$9LVj$=YFW=WSoi^z)WY5sP*X;?o9Xhd`7*&U$YJekUebt&rn9}@9j_My}h-S1b71s*$Df1w@*CT3vr<bvK6JIAAunl1FVxQ<>&G305BDsU1S#e=T_-Kw$UAzx5OE`PS!>+1!miu_t%y0`Zoc>8n}w`cMc^qhlR&b<}Gr?zfE3T_~ud~e9))fO3xzIufvIG`cF2H;my3pQqUBAmuml;?zuwJ|B=9YXIt66Jeka;d(lrzK9LQr6)^x~a;E$s+~5RCuxAvkUrf2y!ezd^Tq(q0(XQe{Z5@FBa=`^to^oeJyf@^KVyI&}k|RH7n-+E*HfaU$?cP`>(ksL25dd>)Ez=c;qkUE~NJaR8uKzl{INtNOpcqeK6x(#e0ytvij3YIDV3VEE0RQgzurCuz%lqvJ(ZzwMIwbv8&6;^&)Ftw=JB`9*l9gW3NT>iN}IyTK8_ytZ?f}jTo(F3EHC{%>^EMDcCW!@xf{W8F`AS`KU#JAvr;CfFz^w*AqdWL3!osQE}nl6uc{&**AsTj4ug8lKDNN4J{GJ+CtYreoOp?3_OM1bxSJ<Nh~rCenu4FtiZwffKW(4K0bJ?ODfI0ju_&{cb77t7*e?-RE@Ra&9Ra2P&M}<4Q38uJ64IKW=$x~l}RUSY)xf}MGpE2$8rO)Q#!is`bnFj9bU4RR^fcm@!{a`#bNz}5*pV<{zYh^-OHB4ytSo}Ah(win`yMiijIF@rx6PZUtJQvRvRf#T|zv7T?QqnZMKP4=!m8hcq!^Dj?nZi8w(atiEqgd?$T6VB813b{0E$Lve{51nw$w>-D<=hGV*!Y)fb|QUY)#$mHs@z4J%J1eNs+k@26%Fa`C7b@k!QHO>1^bdx{@_dImMZ%OtprqS>l~Zc*8csF@R3YTfhu7VZgpf8WAhvHWo<&kX)d;e(qClRe&3fDl>3@23dO$wK%v`}z8%G)heUbnou}(~G`q(sufkjdg_;0Ci(M=H#D_58#8JC!?9-sOGMy^(UG->P=m+G+35|Ew-J4sn^g_=_Qao;8-aH87XgLfLD~Ntt*W<zd<`qNy1-^OEVm?aP2gMe0utG6jNQtG{QF+;dWG*y*-X6kBC=zK<51b57optd5N}-2$D#}O&L?D_Xz;r=(u3d%PT(?8r@`554FIp5}6Y|6(S%4(H8|x?j*yB24iH&o4044Lh}6bhSTuXk@}?9gaUX;H>-=4YFz`rqX>mhk*4IGG6|iFfOa4?A7M_29hr!z7WT1O^$B1Vr4T?d(e8`=P>=vVT_HJI*urd#c}+KF`nprIKkEqO?3WN{vI|$vST6-Jqx)X-!)Vlz%j)iBCFA9cdwrWpT~In>&{avYm=v#%Y~%%z1HHv~)_8cjr}JDQ;c>zmk{SguVtIWxpU57;OnHn?`tl}Fcat$FSw+|HmqOlT3OsE`zH`K{h+aOBBOur`yIzn05lZ{#M?>4~nU+8oICEA^zs`rn;|!_rr-<+HW|J#U89mw_A@#2^80)B|+aDV)=KBj7Yx>~N5Q7s9jD#ErKsTrX!5`M(FZmks1)m6H*W~n&id(T`q4Sq7o^8+}MoS<z+($s2%(TB3P9r%GwOAmvb-D@I8?K!k8SDrIBOPMJHaOds(RGJj%t`f5*1jvDb-=%?A6^^9{}%qc<({(=qLY*^@#bw@b_huL`=^Yc`Oe&SjQk+>t1i!u<v$e=j3dwZioar-h+R9eYHP0$KSpcp&-|L8ozf(5_?$INF7;)@VKIU~Qm|zk!~G>EnDKy^pO5Y5Y&Z<%-i5NJH^tav_ONsi&(Mqp8~%xH%<PyRztMPrp#T8{K?E8_F*`}XZfMm8XyIgm(s;gl^01jJHL#1_6ohY}!m5?OX;^Da_)e3-jMFLJ8=^OI-Fe4}wJKDs$nH%$C7UFPh~f*${)(a~5L`C{oCAXc&;t<)w1h_mU008d+p3wk$)y=tU=|#swrxq8(Q=Ha$;Z^F4m*Hq%B+WJ!c5V%s-jNrLa#(RCAvAiaiqQzM{84ZrM$Q2j>erdboaNfzh!?@96qKd8w(R9Ndsa%Kx{|?p(H|(l4lA}YW0bo)QR(OHV9QL3!o?wP!x7yv%$ESwp#buj8DfVBZE|_aH0tjB2X0|3@EOExWqfbTEW073m+2;wqdLa>zdMGc5>k^mbb#eRT#uV#nq{s%c!~~PGvpR23t4hqR?3vM*>~`oUc}RrI3MQ)#~w7YIU5cy4;L0M5VBxxWJqvh6~e8q}%7_R6DH#(zRADG?w&8BOhsKSW5Is*zzBj;DnB%0*u@ad+f~49c0Obv)R;*`qM?MYI#r_%@d*XfUHO5Pypy)EL2SE%JN*O|6I50?rrI&qsSoJV0c@Cu}-=n+Ll&B1r?W~B%5h4l1Yi8D2k#oNPs|5A*zOo{alznp9{+Sd&ex`{!W=5%EV+s$>hlfCCK<_SY}I{B8I@@n@o;m#>spV7~3Iecy}v#5b)<b1G9q-w_A$nFTI-tmgkW&=?F-i5Bv!j;RHG_{-n^z5W-)|02QD>pb~K5Js8**fowhi2yp3mG%U;}kU$1QCG&##z*oF~^bIy0ANqWO{`UX`4wx0l0MTu%19GpSb7*Y*O);{2{0}r>L8cQCpvmx%!2*Q=G`xWi=Kos@6%^ow;tC2C(`WO6Gr9*;2M*W>U7}=2r`2HQeEUHM7$is7BMTQ^zyCQ8@Ed?Eo+zER1qv|fh1AXI_=7FMQWB0*2q=mKR0aohFmcc+vHOcNKG~AK=#amCetbVEPsrT;Xr!?p^cbi7=GfF{%Lw~vJN)PVB7F`$zR42$#|YzZR3vqW-IPuW`CmS#v)O-ADqm!N%+Z_nyGxJE(4SM0!Z;&;zm~GuWB;2@+ux(?xfE0H=YKRpe>x$2NaH_u2MRM&h&q8{!UBZ~`%`hH*zrTqnMz6O_;)`$<Zk+uHAo%KG&*$o@cD#szEk-9bS`{<Q%<>&(*AxG$~<Ru+4RNtUVD2+V<|`2E~UpAKl(;xr^o2fX-nEvLMmTFmJR)>zlO3ho4z-6r~OjCKa`N)dm?=rA42DLZ}{&qvw4@@@Toh`DJk`C+WqhIF$ue50YU`{jzV=7v`~qH-CBEtg$WZ26;lV323mXCSVWo$<JcC#riyW{E`;@0>h(Y{ro8xuTq;?}Bjk4)yBGee&i7H??=Sx$h0GL_`XKGS_p4uiUmdOMBdyyty*NC0u-alU6wC5p<FLB{QZJ0zStjWsA*>|-*Fm5;nLU}!VKO|tSCD?X&^e9!6iL5N2c6^W3#f|_!z}jqE3_5TD%iwR@_4B7{GP&JhZ9HvS;lopJz0bmouIp{N)@P99_3M{1TE}_`x=cCN>4PV$$bsuX_LQsQ&;Ws^TuctT)5V+8^6~a-E*_sz386bHC^sM3K{yN{9Fbpq`C8UAWB=azskahj$P}-o*qY6U3Kf^9+O|S|6)%R4qxoQ-nS=-8KBn7p@DJEQnFYs*ekF&7l$*&%VlyKw<%%KLz4Z<32`*oTrxqKTe-9eWddb<&TeWIC5A1w1kM+Iu20uM?KO-GV|!9c>XU{6x?VZK_IR7qwiE<vOFebl#xMFyN2{iX@E1N->iN?Y&5MQwf~!EC44x1b{4*UHwpe41YzX<a))n-t7{b@aYiv|5VLcb&jdcaIskA(Vz0l>6%*rwg3wh}3P$ZPWLYAlZo#mnWI#hkiL_8gq*QOTt75!3`O7BrBJ9>m2`Fp42NI!Oz-#r(`=7*E#qfb)zrZRf_lo0xSIAN5JDZdBj>k{=E#^=;$&zKS6zu5e!zl_`vPKy5boc-hm$YjzcdQBee0(qdOQL44Jk7_b;35^BjVQ&o$kb0?jw|BZsritrNKP0flu&bghgnw0P<X9~>IE1&g$gle9fhJF@Fb#HH)oajI3qwc4bqG~T9UW8cfcS<t)0Zg*4U~xjD9*I=VZ^LlPW~6)dQ?nQX$&upRn#7!USC%QRsEO%1sycd*j6L<LIV43`+N2NMZd51*Q~HebM9-SWhFK}nQ1-dVF6tc*al2h!?zxutxx3fxI8#6Q5A_q(~CrKqo`%<y3dX46jZ%qA`DLcRg}HAFVDuFr5(j*HJ^Rw*Wji3R1sove*CJb9}lWatsae6F;xc)MyoD>Mi44ZG`zAak@2b2Po;9<K?Q|?bZq+rIDoz$oz9(APiQ`|`EjlXLUEJyHKtPI0YX9p!op&qr-D4Kc3^0e2?t9}fSPK@O{k0vsJh9e!-a*EUW5Vg*((al>H^Ho9>F@oQNE6J<8OA9a~d?39dZA8oXnFOgp^Ju#pLFo;9}ZPO!$PPV2xwP>S=sH{Ifw9#UBEEQtr<veZuvgU<u2Gk3zBWIV!Iq7uV@@T*hT;W-&O6h5)v!2$cvV67@VAw~+QApiHx5Q-3@Hg9%cH5sjl`6b9ldL8}DT;742wu^Q6}E{im*VT~v7i*QP;RwnjXP{p|506%t*54z~OE9f6Xh^na{jiz?02QszB>9`ukMHS(54p~J-r6!U?Ca(=jV34|%KE$gMB?%C=RS64WD+k15UtHD#3tJ#;L0D~9YZvK9RfB2k$u?Q2mO7pWv0$u^#aM{Mb6AfJZL2jad8nl%u88_s4vP)V!)7Jd$u2Sv3Jnz`gs7#AjMjYAqHXPsNTsMDk+O}^DD!;S(FgZn7+L1In5a9kagj!x6<sPxG%>>Jh?G&MO{7Y6ld-yoEa)%P+QLSSIZ}rFuwf$)>s{96a)~?H-VCs@M|%EY+VlsvGL;DpTA+G~E|AQXRT)G?RkZ3g%2?Jl(pVX*f{`we36;B^P%)U*Fwz7}^S-t{i&Ni+^$*)0VjX!nzmG7-&qWwn?iZs>9gRMS-g%>6MKaYy+Gep>L>WtzVJk#hg=G+_Ebd4LCaOpiJDOP0M1_z>844(vECkYME9qj9prOulzAdy*^bye!iE7n(6>fLcN`$Sq(Z#HGVHHSdzR-ISR<=@lM=iCbS3y_?mWNbDq}SAl2Es&Z?Op?eX(ExRiC97)wQYFt;22h6)m?p6k4kl(WgSol1e!dVZ>u_xEWYYdc_S6WQ(8;ySg4Z#fvT@OS2BxI8~iMrTF2Wt+bURvGpe#HgKlNjg|&}|iLu?rABN9?A{i=n!SunZP~qyRP~jp?m_@Y#tKj`Fx^@=<p9ZU(>0<!^8Y@yk5OtCj)IbsGEwS0P)zv0ZeM}@$2DTZb49;}1Dy^~=Y%3j@)!GFY)C<Jrf(f%)b#+`FmMhkbwSZ()TDzcOV@>X`@VG!=BP_Fjd0f^=95`55RMv(X3Wb_gF%PUoF4D+ZBF&+0&{%s-o{kJ>nJ*uO-;zSe^TQ4MG{{e_jH{@THUnGIXhB$=jH^}E>XaBh4j5FD1qRjz4A?ac*8b{LSfkR#OVz&Yl>-KAfx&LTU~<~AEZeH6v3gr&Wf=Oknz~CV%MGj@oKAywolIsexUkfUJLnerocnQl8KHNmf~g<hEDHt##;<7MK*y1A9L|9j!WpeE2fEf5zI0qJQ}YD_V(>k_${At1!KIB5Z(;XlS-V6uEYm^;8CpUL1qJ0N9z_CU=}9PEr?O+h6Df%=XQT|Dxt%)cu&acM3nBQ_BV^jML9d_XcSq*;-jm-Uw8=b5CHMM+(<f|a4;hU~p>y|lob+*o&NM#iR3c#l@<#|eKF7$izS;lsAFVzmoX#*-+4L!Vo*bda_qsyq-ya|CS^wjE|L@7!{iI~ducuRn94B<{4&A}~+hc^(C-;lqKmA=c_eW-qP;$7#IVpVJa>@zc#z|*{(OFK(bE5-=9pwB>*)7>Ag!92kAJX=pkW$FbaMF*Ho6@B^yx4I@IWZH-HVcJ!X%qpPrGs{98JG=$L&&2f8!0<hS@Y2dj=Pz9wTHEDSk+4F&g+M}K&I9nMk9J{@R}wHold7!RgHi+2*wiA#Mi{V(Pp)pjtbeOfUy{DD;ymY#PiXNs!B$sqOheZt2(E5Mg3^A#ocWCSOKQOK2{K-^QoQI>6F^<M+IFfq3RI{>{F|Sf~!!r!HtLNbUIUsQjoA|o9a3jZ8IM>btnq56*8tQ%j#Y<8i+%rugqmxR$be&?=4LmH3a12b0C;Y)pc<kF{^=pYDuE`FPmKo8k|tmP+=F+I()MAm{Y>iI9?|AsXSaP5PD_uR4R?4I^fwXyWl7Bv5{R=;7=Th469k=Y&dYRu$XEEu~`sR1`tM|tje6+j|xv}YaETuB-%yxo;eEDBO}YQEGuESrpNV?m^u~fV6D1L9x=7*YN1P{hB$5EV0gz;%}`a&tZ+fX1d9w8C{R>nuo)(lBqI&7?Y;fBCZT(4QzMPwHh#?#L6G!KG~z%l<igk*`!8GXYdceYOTCfg2(~8r>~q@w-bc)KY?8&fAUh$Uh#&#mjSVX@SrPdlj5W4|jje$%$UU_?I6-fkrcg%5G)-_?;(M5;iK0Suey>KLSWK*U<q*MTRJDqLyiZ-LMw<~6ON*<^1Ltx#F@{dr)!5X;!S~#ru&p-&)P6W^(_v2o@3w8Ri>pggK{Blh1z<uk)sG5_2Ff%{Ya^_VtSVw;jVvshlR($HiAmy0Z~_jTzyl8?{P_H)w}c+Qy4v@1tZg`a{SXpo<EIh2jO+`<Uw<9?>N0M+w0DskUptM9E522EzxR&I#E-k3Fopfo-?1s*sQZ&V8fSYtC3T6rQ<_d@508C0H`wOve;Hl!6HwC0dYsTX-^%7k@i?zusMOclDVhNQ0H6iKKmZsV5r`!6a5NZ8q9o9SKZN2*lZsCT)IcGPLo@}Uj3mr3f<OTX3<w4S0033_k6NVBIMXhP3F!ba-i0*ujg?0J&juIkO`bsdX!VW*(GJCoDy`b<(TZOI>wwt<CCnnGq3GEBYiYuS`dB%np(5c4oGg&(?fxkM0Ba)K7cvHi{C5J46N@dUs@Pj;hsac2j!slrTUa`8#&pL-k>&>IG2RLXRvgGe31+aj{OG-)+`JU$>)CrtWe8d?#rrN;i3}jZqKSjN8f@=}5XcEZQG$dB4rtU5$KbpG;JnDm&n3H?hT_8E4`_JbbU%!Ag#V+c6+qfM@TzFsORJ8T(2zMa?whkY2$hx%7TMY&0?Qn48W+(43l_6MBu{|heoB;fa!@rgzua&l{JbfwiZ6$j&vYOcB$dlt0Y9hMRbegjd*lcW+U%{ysDNyho3i_VCg~Twtovus7M<WhIAanzw#a5%m?W46O;JVYHuMYyv7cE?=B)PYMy~UpJ*sf%BQ$K~8a6c?ML75N{fa5lV%|f<5=#gk*fN020?KQz=;63-&|0&2*g}bK&5(CR4^PO`bv`dAn7X)ASMKf`+T<>hjH9{@w0m{EcSXaEbUCA~p%(2fNLzqzn_)32oP{8)2_g*D%gUUgVdXII<Dzo6?SLPlNF1#ki$|jl+6$Hm>q;vMbpFu3#Nt4r>olB9sKfMf|7~Gb37$y6SU=^BJ--)`+o^P#o+L5gkJXB<^NK}vNxeDziN>uUSBgd&K*g5n@STBS54&74EyHn4hR2P4WMbrwR==)lvrsZlntV)}6FWHuN-`t@Nr1D`L5mM_QPJbw<kl28o)^7Hs}w#-MnZ9EJ8R777m<bH+#17B;t(maAKy%gVYrXKk1k<zuV|^^_vL%GCX;G-8Nu4F-~1X>+Zc%PI&Cl2yyy<HjSOYh-s$K3nEu?XeD5+(+UG+3GkzSb#N3025yzKFy?hV6Y|V11hqo2^NpxPSf{Hs!5H2>ry>_tj0I?skqZJB9zr@xG5IVpS@0EnmpPY=fkO=0mK>;*`pD<d;?-D@31@om~FJJs7Hh!~I!qo`=Z)ZG*C4S^p87Aj!+8}0SOToBDv+tR-o)2%+0P+%q^Ne=t>%!FWiWQ(EODmi;oM2ip$_inIK*5krn+*qQ1?eaQjONh9^Y}2B#Y_7)W1r(wCMuJCCrr|N1Pz6cpsBF)=SPHEmzyTuK%sh;0F^GyRs^JwWle!4<R!S{#;sHxP*O4k$B3-CCP0@hFT9R(VuI$y*X9ou6;TSDRz?FsgI0TiM`zvBV9_RBCcvr9Bk=);m(PwJNGS>}fexdfrg7sU1Vkv&>BR@{WyVA5wGp!W>7{_wRRaVTytq$o7N+@NYSQg6DC%*A)MY#wf$N~Y`ZeP`S|2L)cm(7R@!eqxQnz=M4dr~LI)tN8Q{2fI5@R*?Sew5A{w-`^j$7~x(S#;)6kWs4Uf6z1gH$LV$RH60-JO2>L-w2c(6J@UV;R1_PY8#01`<@tUe>AO*G6VNr44Ng@mGGL4emGKG$#$qsn|XqoQuv%aNQKJRwRr*7rSyQjlKgmyn3rlhza-ym`R`E1)``dq@Dr{pAHaxLddtC0h+(m?(SNMxlhG|H3EfPEvKRxaKLHJOptLzYKM~zwp%F&u0A-SdI<XoSF&&TV>RT$t20rB7ds>Ugw{$e#r)o=Qm?}yY^^!&lT7j{h;e-r!op}r(0eLeji(Td$f1<}r!rjW5)_o2xix%De+WW?yT|kny6o>?9R(@eD_QZ2(0&iG4ADB0U}oSkfJHiZi6)t!PeW@~2q_0-hV?P$Pb|0*aZ)Vb4&5{lWsmc@l)rVMrf&GJM9}FvPB;yJQ$!HU2DkXx$RwSU4th~rh=Z*4E$rk)60O}}56!Nh%iB(ILEy`}>s1R3cwR_#-m1OO;OZ>|3o)z8vb9;$0N!$GTzhGj(sEuuLC@4u7wOytdi0rszO&n_$enPSOR4OBOuUgpLNojc<IkI>A$dy6G5X>^xcmwoq9y9S<JoN;s>{bI==g5n_I2hnOa*v}9AVKalpdI=kS=7ZV<|f!IcZz`SG|Qi=e|moAjL^fJLbKQWg}v?a9MXjELvfIP&W3Z%1Ywgp8Cf1f!sDC<LIgLJD8XUBBtk#;0_<^!H2a#EDv5JNl_Yu{)1zdhHg=(gE4Y%CD9^sA*N4bgxTidhksaL(O(NB8q%?qXgAGu!1BuGFC!_z7{daf@P1^OZ!_Y3XAmm=AdkhNH@zt;0UrQFjVzj9hAjX#{xd(YCOG0j1xxb7sSm8uk8<0@#hSJaMk&tq6F1i<_bn%FSK9d52vC$Ls?X*Y=W4zbu{bB8>(R)Xp@LJ&OKd6=iEuXP)g3+_J>$JjMF$RMvd*N0uAiPho`J_y*g%={>z=8Tbjc5(F2ZB++0}NsGo9w~+?#^M>x1c~miHgIsPvqBt3PQxZ43X%rL|X+mK8;y!gb|FG;m5528c?#0P{M2h@1G@(iEx1tSy(F|Ac$ZAJ#vna`9We#}rC-1R1ZK>V%^4trxOXg(gApUTn6iO9V;xzRdI3yDC|T#(>d{?7WQz)f(kDG+TNjH`3)tdi;<N4@B()EY*{&gI9kc&EQ<HX2}OgC2W4UU;2<n*r7-cjlLK$;Y<9eCnH?_?F>w}Qem>kg_s9vGUAlt>n{(SdX5rOa_Po~qLK`C^}qE3Myx+^2iL7M82ZFmoxF$JbG#!^U~RS6C@n5e(KH0Ok>aeMx3eErB@NWL=0>6XgdxHB8jOKtFnVZW$kAkuFt?|ULjhLb+o^{Rv4>ihCH+|r?#Ow^vX3f-30GXWBC|U<W3Qt|l3ofh)`yIf(7r<8b3{hv9>Tijb9*cVbesvf5^VvwWa>txC*fj!Or$9{*J9_R(-H&TmrFq1rie=@aH#4*h<S#UV3G*i(?4~NfhZD7^&t|)3*1HU`x+in*5vD*`83Z2%^g}W_rbb43|rOf*_)D*kxI6MjZM;Px5|Jv%`m0hX>ymj)P?Kryy%g)5^($_3QrD~@;{}ZgTQ)J@vB?=Af*4~il&*Buoq#*1fZK@M>4$)G@?GNVfJB-)>(V5ZrQ*_46d>n?8LLq%vlM>jy%P0JC66Lq;q5{pV^42#n6FWXm((;zb+b{v@VgzZLZ)2$p=B6NFITSjMgXZkpQDfihikzKKbBDXIu??C|XU{iu+Xo)I~m!x3C#X*K7snK3c)yf;?(5{-nC8y$hf<30C+r8Y=s89L3|>i8}MR$9zP5$X}JaTm#hTi07PA0Y*RA^r&Y?dDmLBK;cTj`!h*m6v8U9FpRGJMvHzc5)1R8@MhQ4mGN{oHy%x@(S|-lClCHDP6&PVqU}=rIs`A~ym0Q#>iOIVaPsJ)Pz)`|k?@*~Ix*J_vX19`QxQL_AJD+R)gI77h4K>!4X|?53ge&Zu#CN4+p0q&Gi`q9YO0Ju)+cjIrh_IOb%HT8Fs3l;f|Efe3a&p20V<e@wK1X|v6y3#=2sI$!U1W6jsZm#s^kK})A|_j4Em=rz1#W1g~K3C)BABo#mmfZY}wqdcWrHftsVHId0I9jgkpCk*)0|xb{uG<_q%64HuUF$gpNZo!E1!eWCV7>PnK%(Wm|TUx*<NflXu&kIA$bWvq`>XI&=$nm4BmCll>%tt~95}ARNLpqouQkIzaEJ+a%zq*^Hn6lRmGnV*-?{=&$F?<my4PZGdHAyjCjRI`~$W=SD){E{4flxj|ovFavJh3td5qoR1AINxMiuAjx{SU=d*te(Cq|z&%+QpqJJ%`H<&8W6ArxYahobiv`*N3LgPWlodS_LwKR{?;XNxtgrImHs%Gn)UTN|5R!UsqoS=iPPf79FD<GR9qj5b<)UMAqIZ*}f60}KI}6JSbWS7}H$eUoOcb<gWun93RNuS;IUE!6^t4zF*lq`_WpW=*)w@e?Sm7Y~39@l?sUsH%iT}`F8@T|6ctZ+v+m_mu-FWFIMx$6yH+(07o?C!tgL2aZs;!NSw^^QcX06^D>hWrNid8@Xl~;2Iw<Y>)ii;17cEgMjN!}<|Y)OSK2SeuU&^eNfft@8Jn_tCQUFXqdzf@De9TnK18#uO+IKMV>Y&?T9$vcF?1d!*CL<zY?XTC|ClBY-ct`6!F%p<}!9<r-)1UV{1OU=(8#Blp0Tc99xMp#ku<Gu=tf1Tp7^Qb$gOIa<XnqR4kj!)_(tnQy+sR9P}iZJ>+R<vV`m;5;ozBw?SR2AnTWWLudi@fJyZ{elDg0eo9$`_ww7nFWjq>BZ5aFMjI9Oij|>}Ep-A}8{c^c>#>F)e;G%pvsl%20dBzCWRFL)l=Gr?j#yeZ(z6F)={Xq!0YQq$yX8k?4APtyt7~_sN(J%cGLu_Pw@50@%mMs5xmIxqYVeA`DHYCPy<4=#E>3x&5STZR3Cv@s(pEq}>7f0C9X={x9k^NgM-<-s+`EuZ<zyZ{GMB2x3K&OP}1C?;jW_1986eX)6GAzV_m``?UK?5=9s2IVEW2DCBn4;B_!ybSv|4Q^&ge6p@w?08K?OD5V0YhYE0q{%$8lR7w7Nu(1WLR0uqS9Op{DwZ*^RXZWB*B9vj3Z)15yjeSwDSNwBr;$Hn<Yiis))0}3az(xo=l(4xsw9|{?^Dv&M=Twkfd_{Q6@1*xG;4Js2dx|rs;Eq1<daH%BY*un4=W!Ami3VmuuU~#452+*i_lg>k4kS@)3ukyLl94fvl7)97Pix|$6=+1rse0InyBfl2^Ub-dgLn`%bVcpEa!!a*Te8JSYBH7IZID4%Cm+Mi0hGYTzP9$pM}F5i#IH77sEzx!sLny?u98K>2o^eu2mfIg(lNN`T3OoM`b&{ywYUvg+~2P49$-A2xWL@68VWA%edDsHiZJ>qy4=go<&M5rko?R0iJj-CmUYl^hCY<6>yY;AK?33jDvZ}UAioBVjQiTK=OprX_L|9=>=~is;Ktx7ke!%drM?tLQ9@)C6ZHRNfaR}L+w_@v22vo-;FQJov(B-Vplhjc*jF7`f@U8r*~FtSaP%tULF4)xcb*CCtj`w3Xa4O0j#=2i<)v_<IF#^!B_asl2lgJ6x!l;n0Zt4xdx;Hd6CAPK-M7D>7I}Y6t@|Sr)mU3_q6sn6oj0&@0Pi&L_Db=@E77hg2LHkc+sx0=Qd6wPb=mEz!CizeuN|QaryLY?s2BjOWi_SfVB&V~um;56N2LSGz;$MZuMAl0Xq=mihpTMiY9tUqGsOWG3rqqxeZ0MohLMM=2}l^3f4<UrGm)AnNOO8V+?!5~R2`-pYtfsi)&nbN9s@D1Xd&+j@>^QuCqi4zkiUeFRVA)r3FKzxDQ#k06)<T*wxaBjjWApq`=h*|*PB6Ah@OL4Fxz!RDvk-S!$C@KF}W38=HV0OtLVr^Ef(kfK#kL-w<@7=fgs2rl-o!FUFKY*kljpnP<fMJoR1rAHw9KB8gae+X*kYZ-b;;VE+Yl8jk)MO3B&6IcNsjUqb9GZ)}6I=H$7nZ@90LoX}DX6)ab9-4F=KUMB%(vE}8?fkta6*ZNlX&oF55L`1}WGD$8s+=O<oa2JKE2GssF9#;6G9_d2%B^MI`a$1AvIoq4tT1#SE$n^@r=2eM6`;=o0x;^a6EzLv54&K@eBf7oe)N~7rmX>V!AlFBccZBW^o;MB4~$y1SS%IDFBvPTj^>kU?ooSGr4S=`1Bmds^%Ae+dJj(Wod<nYM}2BmCV){viKqAIgmNZNt{$z|8L(tbt@RIVnQ>$NzJPXEu)-xqQ>JOP#)47?A*W8)JzZ-}ni@c=HAwcVSEH0={*WY7bQ&C$v|p(Y~;A=D!QvF=6T4MChAHxzi1G#di3ce7Bo!KrKjU0T5@pQljg=eeIhLE-KiLiX*Cj{-FArJf(M+a&J%mN2wPwFwZ8?QJCJF(q$FQgByDu?Ga<6{N|Ni^U0%U!$R0$AQ9#F?Y-VhuL(xms}Eh*7U~M9xXW}=NjmnQZK18@>Lw$=rpEZtCcDmWSaiDL}b<)Ef=c5qUo&5fh5+Ei!LcNq{?9ij}9UUx^DcS&JXa#OK7(T#@DKc@tsRBiph$%9<`xhbH)TQq{ihio7j;k66uB=W@IoSoC)`suoANC4G=3h;z`<&{+CnWoi8E2>dqx0{EvbCeIjX&>xp$--!OVWz9AFKaK;V7k@!a#24zn>I3pWt6~}Z7)?hZ~5><x7{*AXDhGm~-v1S>zBcsaDXAoscZ#yd|;SKNN*Fb38dw9^{t#*y#fTa+5a_}JIs{d&N941w!+I7(<+!2&$Ny!P3Z-d~)&>{g?2p*Bq!ClQQWg)$O1ktR&Vi92^4t15F<HYSQhuWo<9y9)UCWM9b>;*HARfFFQAvx}mo;lq0INwt~Gd6CVIUKMvM>DFmeBN2^&dh}7=aEz5cX%5@=0LjM5c-mP5x-z>_<9FYAVH1fC#>c6RSi-}doa#&rLHS5dFC`aCCG@rT_B<|U$~&7RnYc4feS!_3P6CdN=5A5<CJm@U<nMK+$27p&<C&8BRV<e`+EJRXT10vNPX(ZBv3U9nYpxaUvNxd?MFHU`pkSH&iYng#}4hSp{A7(wHsvXA0x))@SeyEj7;`IYL!nc@@k(<wQ5(V7a~jQ`q@ZZS~YbdkAPNz64TvtJ}e~>p&)3BfQ)&Q0^JEIEEo^rgxA4sA=Gy4?0s|+cSbXZlw2vy)T#dtM{VWi_+|@sxCJ>pPj+G;et1Acje!KE>onegyRRxB_4(3e8w*d(SB-bDxeC9rwkw7GFKK4XVQ)M$?v3+T|LL`npahBf+A@6!l0M;beTQOZfpIPuj_9E9(jnXrCORGCfhu7OR&d~12)kqilDbK-?D>*Rd{n-3>s(S8%2a~TvgJRP_eCUV4F<NqH6g$16#{NshQx&}SA)<|W9+qL;7j(3*ppANAX;F3rb6NjtSvFV+EpD?>?NaB_Zx0ZJ+i*+(2LY$Lh||}{c#tr4CuBT(3+u;&FUoGua(~|d<bJ308L=H&DpfF8-@BC%=u4mhZ9dOTm-dS4->+a13c$}G~#I1d6H1!e!_P&YT6r3F0c`gj=1abQ(^yg9>{J|sZkiwkWr7>Zh#>3s}Ph7Om38#y+9+Cg)2)VCr~+7qzhhtO6u^V;5!sjrdVEE#5_DIk}oTkhnkC{%sFrfz}W$aRSZwQNqBw|b;!t#JVA~27|N;X4d8B?DqM`8ir+9$m3&J*9cwQ|(SEk|H3CxA9x9!Y$v+;#gJO(~6-Lf~C+U=u`;t^5EwR`cITOzFzFdDh&?5Zk99`6fF#)AA?uc+lWLP%@*EaLf6vyQs-SlDPHAic0`zSJTV$%d-amFqeLk;lV8CCc@;@JS#c;6)n#Q?IBiW-+(LkQ_#z6F%-<!`UdS39OrRGze5gau@g0TA<kn3q0LDvx+2Ji_QXc;UFKJK%ZuiXN~F**1xpqJBtIFbr@S^EnslKO960`*T7VIwIT}uU|eC$fbvbQI{vOoI!YCVZqvu+*&vsPVZH!0W}a!2iZ|D!s_fWsVfnPOMgDX(0@!re8y@nk<U#RI3ecU^J}hQ?Y8q2ZNhuP&v~GFkZS~qibk!zEMe*%%5T~XWHUm2Wo$QWB9h6%HVs!MGlN5XBZ^}z(Wk=|rS<5Mt%FAkBL6KBts3&Z1iS<sr;BJyotviX9^N8u!Ru{2`oJFe%xB1>mKop~zi!L0B1w=FGP!F)waVIDy1Zk>%iPSF^yWgTr06De#m_5CJ%x&#1deul!H_}<Y@8p(o~u+tl*GuTeuoPZtYEa@-KpCWMn1yJAggYM55E}#1i^UGGJ{%ZX9n&@-wz+5Ny8u<66{FjR?8i_+MiWwKWiyvh7ym}odlsfMh1=5ig+LNp#Mmy_+;#1BKq(_Y<)@qM3Oz>?xoIEQ`}gGb1=c6CclBD<zEJ^!<qCdD5(*c!Snd|P!cf1b#7{I5(2)dy=+TePRQa6oq*{AK|%$Y61y<n-&v;hq8;o2<a2VU?u?g%%r$7*T|mIR5$I5)+$di&ItI#4zc|#kUL6M>#JUC90k2rAok!0<&B8=U0MqGw%2&yIkVc0CTk9mb+kj0x|L<(0lFGAZ`iV#ib|_(8*fAKkVZUR-d<{H7!(|@BlFj()tF!Y}L+`j1a28xXkq`N1*69gK>eHDN0V`tfY$QG1!)F;hHGG6T&CSCG;LrxlTwD3sl^F$;D`YRfVz{5hOus34G@K7PfJC5tgvgDRdg}Drj??~O$%@%P(Ns{hyM*WQyh6UY#-<>Ou5j+K)eTFZ1RwzuU4o6uSVuTU$g&GA$@-;al3Oba^~A}RUl`h5GIX;@t`R*$&yr{o62$-{sgnfLo)y0;+QTyZ%DQEggXszlx7+oW?y}xtu9*3gK8lSJm>YI+dLq|TC+9|dp$d84Wgy{{JceBSP&`lATk3+!jui}!>q_9f44-XRsT4uPAEhDU-tRl_f>0nYKsYr>c?vgmN)(zH@_r|jHSpQ3w4u8P9kxr6@LxuI+;hU_(bgWOO&yz|kDV|lai2IkCKnP&;#?#fGeIMONj+jB9YrI{(#sS?g*At$n{-1I3J{uwJf*b*;ihB_@iv(l>SWPo@dcVOFnjkx63(*qwjLBJ4JJ$K)gl*4`5mh}+4(dl5eCFgeWfwH;dL;~p<!mnj#%+b04b*J8|1nUnJ3)T;SKr6Rk>4GUPP^KRkX%p&{oBNm|-6b8=e;AZt7*GlrP+`l$Z)N!3nR4H)sqCf;w-@Fks|m^d8udQW5w$vgm)5mtJs>YJpg%Cl`ID^thYY>0$^2eR2N8PBZ+o=zg}69#K7;h~G?F69A%PyPN#pEh(9y8Zvrq9d&>6c~ppejKgkK29$0cGEl5UyK`K_HbUia0IXgO7B~oKQ{{?owp~RjZB3P?AG12$UYl&@s_)dV3u@mJ>jkxXSQ!|`|92JQYhDAp0cmkVOB*^Lkrp^BfO{ASlWC5w04_f*o%aE5$etz^y<yXYz7I#0XagI7<Tyhdwid!4GhZ>VG{nr-Z8Pt#oyu6_56~cBKBW&e5^ZVyR7<VJXdhMmZCpmaY3<5Iz<#GD`i`~srzTqDtV*W8cq4<aKW6Z!#3=C+;kPqUauq?j5cKpPKq6&<(ARAor2&Yn5TQ$gmSEq>_mI+eVU@<w%=u{Pq<M*O^~dz7FBjF+LQLOqS3L_q1jMWsEO)7EAg$umc{E&Zz;>b3<-XWv))&jR2fhDrVal`5+*PhSvjSbhH_)@6KdE#;tgojoRH5T#H8B>K13&KY2P04E=5&dkjJsdD@||;5?KMbFuQ#--vwbxk|BMn%ChY_&mV5iykJcvz@~pFqKUnX$l!6M;c%U(-z6iUR!r}p+iUvgQLC7Q+0<&R4L)Vm^&iNV}-<lbS{}zax=5m?8DP{o4U7~7zU#kjo21YQGLV3%GUj(m2Mg9>eKqa8<+rVzFdYt_tNgb#}I~4gH_*u;0Dszv+oJmhM*ie%OU-r55w9!e!b?1@>hh5Upi$TJI=2zHQY0{uzQYuI)?(r_4j-x|>qy<Ss4NyfzD8VBddx!wBA9wxKJho``l_Q9n7#yc?0DLO-WhA>`OAkuyM-knbJFJ5;!pTmJyy^u0HwTrMVjSo<RcIJGoY4aM&(7Cz?D7Q}6xvP$q6sxH*lxLLm1iX{y&T({X933OzQi)orlyx?9eijw1hObN)LJ`d33uwMDIC@-R*r@nGK2ju771n!qK}L5tKw6TALDYQO{Es;bI+S_Ib7^zRzxZ1Hj<IFvEFCl<AvuM(TZ4tnNEM<Clg^mQG*mD8r~A2ImULA6|^yNE%Xw+w}gwv9B$STr#)il-*}_nOHL=Cv2}hL3v%^kmxEuv{GIN#o&i--^xW|@l`j<ucYK-7UO%>B@C5==d?~{%k7oZl(>q9CaTjh+5wj{BPR_jwuHjc(-rj7wwE-FE){mg4!sK{hWBeEfcycVtT&O7&gdz&ghIgDWq+-U$f2s-0rLJ1ZYSC{hqs;rQT+Bl%_Ga9%2J7nXPQ6pGp^gg3dYPb7zGl;?mx;_M-oR`l9Xq#|RM5l`OFMRgDO7<;X{!y*BAAo{w#fa?KG^3cV*g3^JV!ytyRREl{TZMAz@=af6m^bV9@)q7$U;7pr^{mRvN9T5dd;*qX@4=}YBjY&FitZYBbe4fn&H?iD44%fY5j!QyJN1<tz^Oj5DbNGhZsYvS=Z8p$h25Df3y+}^gRP`aydw1+q{JI=57w2lR1|u5bduL4klA1rXYzP{Z68Mth*-pju-MdN7Mz!u_e!jYY(XCbb&aThc(L)?+j{|^+do;Ti!&~Wk~LfLatfDD%yIL4Xb+?c~PH_EpiEUDuhBMzHq2{HpD17iJ57BT5j*cbRAM?OC<qTF&h}TR<!niRP>~H)V)EiN8Q6*goI=iwa?;~;g6uKdqy-{pD5m)pLLSivI{D=H1fF;%69+#uFk)BcmEUF2jN_26*ki@LVLCYWpAncHi~H4dZ^>4jle&^)sb~j$KhvRD=x4jh4o4jw+RjwMma=Zjxq}wjdaKK)5r7r?xy0&gs(Wb<e@>zhInhMkZTwRAlbeX)$SIK<SB3nhMkel(HYH=OWz#TbKbPG2n85zasL6qYn5xnTk0fa<1&0yen^i?HD@B_%zVv%Bq>r>4LWB~wPvw{?)nuZOQU?Ze2`SwiP{3FF36H3CkxCnUZUZD=sq7NoIQuC;{pG_%Pxu=nKMy*rrxh?IoC3kf+V`Ot6Yy*9A?-nH>=Ei3>J2+p>d)ROIZI!Y2r)tEg-&i67^AR*+!y>ZvU+5ltU6oQ1q<+g%n;3YkiP^3}k1+d2e>xi{YW5J>?7Q4yYu^J1rvMu&DTQi)BW=#Go1~T~AUl3<?<s&zVDlP0y^F3oZ93J0;;(N!$}czV}JZ);v@SkL-|53A4QF8?&e_L2pgKT<d4t$<@#B9Xq<~0uJ0h9$KX9m)<BV(Cxp&3hAfw=Jb@|Eiv0tE_kquSBRbI2iT5~^@OV&)vBBwffG&Mjvt&I*d-R9r~BD0Tp_qZSxc!P{_nPFdb&wf!*ibOqP<5^n-SCn=fph<8Wr6h#iAd`o`AmhKZ+Rp%R<hd^cVE<`0=`fddAiO=V5&P;3vG#SBZaR;)8izWp6*3^A(f{aB-b*b4sa8R33pf5LE{4DUXN}M0Euf%jvvwdx5G)Ge@gS>SyKqe-vC|pwh4eq7-PoKl?_cgUr2f?H8pfF7O?K#ocA<DA8W%@&UvY^u8pfSgPy9*#r!SUVnP*gZA!i$~LK0Z&NP*oCdgU{hbfDci=YS;3#rA=D~Szx%Z7S8xuFO;0lMq5z-Kb^NzU*jMb?Nl%d#iu%Ka-i~KXv#n0oExi=}o*ul_nk{8$_bXR8tl)!Wg-#!A^YbfT1o(%l`H9t0)N0H&Cro@chtNaK$w6GMBW*lEafDnCh9j?5}IUq`NB)cD;X9g>bQqC7{Emc(O!TtKGMe!B3reK<BRTUO8G@1`Raf3<pV87M%7;QshiEwTb)bxG`g>dKHr%wzhWnL)I%PeZGzDz@?95JWL#Jk4nNtzOGI{L~Pj*uIww%xr-c;m$QMrXDsRs~NdMR@fJ3jbNqiE#vx(}`#xoJ$W2scN?!UFbzY9sgoYKD8~_`-EXJ8q1i=JJFTOEn&2KBj}Ezx2y6Q86?U_uITfTDeH@2TnNmFi3)`^COv33w!ePy?ZFT`c;TbC4H)&LdUo6@{ECiZl|B;GpihH-ilOwc#Qy3Foi60WmIRI(@9Z(bqm0V^Oy+PqPPz^WKqigg@9Bllp5?-f$>XdBc}FYDK4Qm8=_w=nOhLx6Qr~M&vZ08Z3OUsjayb}?wk7S=LUfIi{UjBC^4$<!56EHjr4h;CtV+)4_U0J~z>0YiHLcrYY&T5BuqxydS)3RH8ZKMTiuJO-_1qovyV;x~t?SQy09;ekCLt~e;c$%rZYFO~iV!-Gd<MV4y|qZt%D?0=R_RmIZ8uahg{N(KNalW$zzS$;W6{Ck`^M+X8wBTTip*ZWnJD9nzY8n(mnbVTn?e<mB~>B|DpB{(MWFQef8#_LDwjcfOQZtqmE_I#57K+2`oJaSNPD+@wVzaAQT~InPph#8G4zs<FYb=~d9{w7SMd?3C$lBfy)<|!t69`+7-XaeIjr8KtnVw%pSQz<PYXp)UE%(U1}1EGNP}>p+T4_Qrk2#c#$K=z*DF~*6?UES?VAY!=WPE@{IOOZfjiG=8?u6koM)YBsdBKj`NGz>NNRhRFPBd-+<z)2QBA?u{8PZ@eT@~&vaLklqCzxyJlmwTb}905A9i21tan(f)HOisoy5=7<L^Lh_lXRU;7JZK^b@47@PA&)IdHpAZv?tQ7LRn3zqf1L!H3z&OHsHDt|OT8-vT&aP7MA{iA@dPSh?cc<{24<j}=V=ATc739eS}Kf#$ot{{r9O!!`23WZ2&ivOh2c<+9q<N$hzlQ*a>dQ2Rc(qB~f7chJEzt4;`G`tHXm?`t_`!$C__IS0Cb$UM*CM!{JOjoxT^AKN{`)xq^1K4<_v3vDIn%*HYOs6up&@4FblN-*iA)e+F?O~m5$>2l{w(Q$l;b6aWe;`0&Iz36}83VK251Ws>-{niL8>mb$RR4ar5Co^EFS1v3y#EorLrN#rUC{`bhLM#<-)L80hlBM!^YO8;;)H0>v2bmwi8u=5_Utl-Y2moV}-2%A=Ji&avOH9&;jJ*)Yz!o$DrG)*ZfRwX%jf)Y&SZcD<po3Or7-b<Gm)c*JbFNExvJehCFN9s)0fmvC3!z{X{9ll2SH<;G@`5EIdWzh>gk-RGoG-Hf$ltwx7|T$mz>_5Y#S$rJvxWAJG(t!@9N;aiZ^jSxw;syJJWC07x6CL?YBE*90EPE?O*y;NUf4i0tk55XdamPy`n<AxTF1etT0nCrgxS_<eL*KRd>T_vaHZZirrL(rvIN1aOk07Ar#}-mK4^#Ftit(`ktWNm2=F>z^)6-Dowlea4pD4g&8`5I^9NGIQWnTavAY0~FfnW?yC)!u#L`vxPSy!SbaOdXMg$6=&*Hrk{GeAEmp}HwIh!z6aY6}M*4~U8XT4T?;rzX^rEwg4!nZMGhVSo5hee&>i&jR8EG%l8NNGlN8L8E-EupmAcbYe7iqbzG+&j(3<zp>uHn^GOa4(cS(qe2>$$sKvae<nid_1S)BOA>HICGSzE_bA16{pqCpXRd}m5$!O?DufoMTALE1^NNkwwr79H+td^RNg^YiBwnGfDgI+kes<W=yJTne;BFKq~l2NVD+@I#Jw(cfi+*JR`eMU!9Kxc6p*7_uiAk9;j)f;LhN8F2ZOW=^(nNo6q#3m+6)Kf)3kp0Z$0)~-{!}5c$i0h6ZUeG4~-~RX=p;o@H#lVT_wd7_FqwFZP~x8;qY;AAf8r6aA`xTM%XdH2_h{3y(@6Y^Qk;^qF!{34BvFEySgBzE-pV#vwcrNd~@QL64WHCOd`&YMexlCbw`LKZV2}8tbIes^N&|lk%`X2{XAiPC<-=YCiOvY?r4S&2$%zrg-}YNH$#a=DX5&vS!PRes%<m?YpSqg+OhGXG%^)S=j-R=<EIlA7&|J(NS?0_d_JB!7_(J}85@14Tb^p{(H_KrpF6I*SbzE9*i`&uROkIp!ux4S+*|uVI@f_L0|Ci!ILroJZch~*>%*Ue8PAD2S7kp++kTXWXvbS~LrE)+-Wq8f&J9<_tYN>F*f^`bex(HRT&F=)vRI(iKtm}@kSF^Eq*YW|iWsw|+7$8XqQES)(dN8lg*ASDdYV`6&+|)r^q-M6y!_xiHOlY<8^{(L;lK#=BRK1DB#nwa4qc07dPc#scI~RSp5S>o8Y{#tvn3@w;BFL!c2?4dt7SL4r<I1|!M*TM){9$lI#T315{BclY8XA^3iO1dnWhbPG{L4V9sG+eCBQbAtvh^$r<Lipd%Nx6=)$*i*@QO+m5$}<;j&WB1#EONU@Hp-iOapUa}OU>`(e;oq_9|GZ{N7JHW3u*c6%mmF_9$~*C;!jL%FTA-r^A=jHBtnQW>Zfl^)^R-u6y3zV@67rNpuSNPCUbAMoP`z1~>+?<nuHIrC>&+_=N)b~$R!!pB}-DM4f#rKb$dSrA=rFeUU5-8FBJtYt$hQ)o}a)r2O<cqr<oJ!ijJNKnNFsfQcXL6_L`!UXyG5}RCSiY;Z`sO`P#dB)~OW8?Ws^wQxRC+)NsRPPnfvqdZQ(~z$+7Qd>I)INU?*~uR?%WQ%MEnM;mU`cgkQFz>|v9|Zb96LP(=bc0r$bN2a8!5JIXMl29-8P=&n4YpTEG8i*q+KUYsv*|?p#T9gw)5eSTqt%uC3E;I@pxo%S&A;c!Iku6MyLgb6G$pw8&(nMp^|AB%6Bihp2^CI_a9ENKt*ss8tz!=(f0ItO`qw`QtQCtpifAzCZ3F#y6TpecGUQ3JnRmgXX@2Fml_tN82Hba8?dx9XGl+ay%^u+ovX2S5y3=WZrM_|G8Z9-N$u|O^I0YRVj@}rxY&zvS1H06s3mBCYZZbJW~X+)jpfi$n9JxUS`8}<O#crDBcQSy^QH_lAdhVM%<#FH#*TRhKC<t;>IAcs2s=3%uq{P#A^=9L4j{m(54v^Zi&N!)5HJg9n5$0U%KM11x%vTg;!Zwn+{k8!&_Zt__)fY6gtdNp$%%V09GPYV3t;@V-<!-&<=XVhsG$xWvsDF!wfiYud9n6>8HKv3XG5`eoo`u#4Dknpc?M0BylNI&=hkSBbbI#8un^cn4^VMWd#4byo9@aI68A793}aHs1UbzwYGL}q6@d5#7j@-DI4_XY6+ryO|L=FovT+)|lLK5IOgHs(Q|n=rfV0B@6_?HhG@T-*iUMIQp+;t|#Vd7Vh?^HsczHm{YR&XUYuaF&7C0E@Xz!D6*}&xHShq7#f)<ks3%ZJqVXOn%_AlTUi>mJ&cpf~UvARP%v_mR+)2@;r9V${)z%nd6j{d__EH2^grMKvs*|IR`WO1WB?8pyM&~;rd|CqSpLs@YpQ?DRN(;O9ueJU=EBzYxkx^Pyb3^+2W=(aW5na)LsBvkk`e5-*yrIQQs16rjwAM!bP&JC$*7@_`*d`^ha!Sy{rzjq}9Ihe7&e*G`QIyD|7ByN|JksVL*CQ!`%zE+>_&=wpFrPVbCYH!Iv>$V{86)w0WivS5;6A$>jB*bJH*A@xPk(eG1d(kul=(HX67m=vDL-0F1#1%Ps0yo8RLa5sA8%hg#mZLD~!+8&%bde53=PRIwN^FXp6v<?XPqxuM^&h%PU@cuSf`-10rDA!c7=$8y`uW%<2AZu%=RAXWEiVgjeO6tA0JMQ<vC(MFw@Mc=oP>l!d!&3t5_t<|VEf0{`N4R|NH`-rlo_G}j$2xZ7m`7Zs?Sp50|i@;kzMCMQr%i|yDJ1q-u$bN%xJ;R85)p6vGazVuT(RYjQ-<YP_VQp^9`BzjycNmX48hoG%_m@bR{^A7g|18*gGw|`I2}7lvau36?|1*=_gk9(f^|)BFDc932YE@sdJWVN86cOgkD4abC3+Dkimr>n$av_bGQ?!0!;V`<|f9zAtYLV6zqZj#QxgGEKjZOTQ}q5>f9(en0&9(sY&{LjX&`Dljr5P+e+HSy!~d-C4Z!MChCG!1I^66mp_x76Y#o~PW)pBK50q)#l$Ai&bgIW2nDX&klyK|v4N%aFk)D*xVa?j{@Mv1kmoc_4%xA+A$*<|pSkaNr2}-3HXC-?6@G-7TxPs>K!C?}%{(&{NwT#7MvXhnhS0r50>izNB&9z?f`1I#S?zyeAS4A^2Hy~7Ug6J=)FmK0wWadp0r<GZw)ndNy)W=|gq~_Sq*<k;0TzEHJGuw(W*I9u8Wrw2S&2=kxAe!ByuSzI|C12#VH02M;%q+3%0g{EensApb=g&3HVE{=bH@gX4u*f&eP{p>e`#<-hb%KgaO@P<XhKiGF_y#8pb)X0O&%NZe$5cZtN}Ua-oYTVqU3Q)_okFmvSSJM%Na?N>u@d4lEQYnx}fkJxCs^v$A)?vLkt`;1G$1_v%ANOvbk<oU7Q>F6C15B1CcYHU7*1^1^P8F1q@#HXam|2JDpthDj%bVN7^MlQaQ)ad7Wn6^0kx@A^N1IcLYiYDnR;)J+M0vpC7(R(1Gejr^^Dt<yKTqzGN=LXk4k@!rJ!tu}e#FFE8%3q&VyKAncOoJNNu5wn#Tz4`<G$!9evI2Q!fEw4vA@|Ba^(8%TN5@(lcO_6bXW=BY4Wgk)!2-*JV*9?1E?eIQdW)l6$N`#sz6cLd;GoEIcJ*$xf(=PyBog3HoCB_$3y2r@K?M>Pve2qWpCR-Fw{R$(a|IaZD;$@-F6n=kU-a9t7R2LE@8Gmk0ZemKG}H_VtgFG8?eVfvgmfXa-{lTQzYve1){5dHOHWgGk~H`(D$2WSt_BD2_9EGbf3Y9rZS_OgP40FiP@MdtRi%KC)|*7*G0T16;u0m{EK0bjke7tVS@fX&2BL9c8PtQ-Ua-%_N6nQ<izip=2Thb|um;ba%+I<O=22jdEx9D@@r&~UGpuG{M%@X`JOE>p<1WyCQ4Q1YvN?of|#WmtVRO>#lGq^7_Jkx^hV9z0Uwwo3t)7y$`j3Qttw?4l9Ln3bSFv#0nefIWSmAH5o(1PWXU<<IsKL-bfVTNtfNCwem7$rf+7OYU@k8Y_3}CEkdg*`kUg6$%gM0+CHDKMhTGc#6T6FRN&UV$uC_UjsJk(+2%$Bad!`2m=~fM~qotoC><hVd(+odNZ%$B*Q6@PN|scwjqpzj}=$^+>fwsf}h5IiS3=RrcMaJ+GA%tEULWYu5K9;v60gTp*=OjP!R&?4X7ulUu(_S<O;yeOg$QC#R-$8g93^%8bFL?PGw<4iaxBd%JbSxer`hYjv41&-j<|JZvy0nnzWU$j{ps&FuuqMxUsL*vJ5~rFf}b8uz89eGj;J<>f(PRy2+SHGe04}^1^SuFV-$k>M<fw#G^kW(AGH`&`m7}stxLqGmo{J{WHZWSVGUAT!F#2LiX$3Xw`jM^@$vLL`xeGx!(yj`QZ&c0goYgkl*hanY77~2I~s4@8Vnmen3Cfg4kWKH$|%BLcIm#7hyZ{stWxMPQYbP8t*#_my5<iIewb2Wi{WJ{Xti;-?=&nK>>m?DCwW$SdfpC8C13r)zY@6&#hUebV9$UNWz?&!@B_x-EUl4WY`$EHN}SDE1#*$7LNchKvR}G6fdEb|6m)}%vKH~{A@xNf7(L^)30$vN-&I41)@o+iTX@yW{nJ@@y412B`^nY_m;{(B4a)E1KOH)eH&JvY7M#+U9CH0E+jN`fu7WR$_I+}?eR)uR_J~+0NjbUMs@^{K#YX|4WSfeC=U0g7T(a$db1q+%;4l$^N2FwJln_<X_DcJ)0Qa1ni-LnD}pokea0sg$MWYsb;E;sv&Wub*e+Tj!He5pZ?oHQmR}A+ZFzf6ExX;};6-HhEoBl;=Zr%jxx0?JuMZxWV?$y#=2yyU8NGY88u}JSZO5YSLdq~Lrw&zLK7_Q3xGl!O-pXN*d+#WtXPVkYtVCTv2p%uUGQEXkas=b}4m%X;;+XZd@PJeyM8DG9mb^V=qAX7T3||4`HDv={U<vYQcHKQSl^|M@7lr%!XmSTXhnp2x<&>+;ko%ysy$^1@gm1)szD&eKjg39_LmN^dVU(j&eEd>;0cDDW472ucr@*Yk@NO1C*d3%aWOFdx?!&5!0k@5@71;$YaYDtT-5pn@>9>yl^DP%oa-#!PFT1&L8sGP|F{kuBN2`G_iv}-)Fn`oRnGhg7ji!gDl#?*}voaY5O+^FSAqaxr(AFb~s8a;7_{O|t7YCQ!g3x(4aU)v|AuoTQYt+SX9GT6m=88yRrX#!x6Gq$cszBpky~~Aa3$#irn64Ta)4DX++7rSsYQw8)!r1GuDvIh{S&KUzVSu`zr^^hpRLj1+Ma(;F#kTL;c)Yx&kV%I$;+N^A$J>YmZJOYMt_=Gz?V<-6_$GvGIXV`yjbtrYB(GX2nh9R1-C!n7tjL3-64X|SGJVoqkO=^S=pVOJ;Q5RSR+-Sl+%i5I<T}NC?gHXa+?kdrvgrSwW8jAv9J=rkYxN9K^V>l8Y0log)dERUyz2QO%<0+zL(|z7Dlmwoah#7*eTuoc^ilzW3uVsSJpFCk-ZF6S@Cyw8iePh3V!-;rV(}LFTm8F&U?wb9jB*Vkd^42oake!h1vuUyT-)U`ntb52@iQYjP?`JZ2|DmlmTNs}X{Yo?0kq?PTs)eH?cqkJ4tT$0B>90z8o|~UpuNTVpbIxj8j|qtITO|^9e6DnnTev!zKn5O=j)K*2+U!!6>yh8TZ0jj9R)dN0{&Rhz;ay;F9%yc6uf8pTwae`z}GmTiQVLb6uB2PF87zDC}4Ze(u%|<C9%Wr1c(x|){qXg;y|>0dWf*1F5QgimjWyXf=}mE+PWR6v%-Xom>t-V90&&kHut;eJSQTIxiNpy-M!Ts63~>^{Oe`c-85t*<QO#>h#$)?n0PcM`CJ1S!7I}7Y*Vy~N62duji)Z=u*802_Ww;IV|<^Y!Y$Kg{O@+5A-9`&Mj<PKnhr2{8?Uniav&P#hZ@TmJj~E}!ti-O=cUt|1Z_^x|4wKC>F0B6_13RTR7v&-hHhu435|mgCF)#YXAe*tz)P2~kIp2O+ht&wAh`?%S&<&CoHpK9)_-0~{IknpUdpjN*yaS_MM}RK!10gp=0KN_-i_!Z`8_CNUChY<j}iM`VNv;{`0!H|zMT=18;T%#<0SF_fKO?f;*+U{YG7T>z`R~@)nfM6w&5)WRpBz8$u_B_ow!gJfA;#d3EnEa=o*<?)~vmQ!dMd^8zArAuFy~3)^Rb^jfV(Q?Y9aK%WV#7t5hyF-b$GODP&Or8JozWa+$LR=<ugWCpV~p7!ty)Rdx@>xNKNE%z+bmX!s~hv!LoFh(0qm2|6Ec#2Q8$f+ag@y#kg=6ZLLWX?rcijOrBGTtku%*_1Ui@U<Vu7@7hUAz5FLpIZ^Pu7#Ca6trr31^F11p$TR01d8RCej?nRaG{Gl)&6dPWC6I!gY<sAhbaTR5ugX>p-b>G7UtZpRFMcP&wj0JJjXHKLICfIoRCaL9GE?hprNG%?U#=D>=4M)&H2YF9Sb&hS^xYSvbmLy>>}zt(cT}5Uxcg(*fyAO)w}f8qfv!jY49Sj$nv+PIyZki20`uOL))qjuwFKJ){&58fZ|vH1OjXg1iAn6g8Ea(HlrpuVG%?|QlUO1MpCek;W8EVbWKMqGJIUr@NYc|@@i}nKtwP)(+=pRAI*`BHFl^@Tef<62aup?`<THs%%=xJyO1Su>tK=5-nzR{AhF)}4^GZ~zX<_=Ru=4dNR0W8S^6Hqu1k|lQChPFF&a!7a*NU6xyD=x-tk4HZ4i>tko3GKiF|IR)^-d&`txaE^X@L@{D3X%iQ3L_yoGhdr^d>OkXAzJa+K)=hO&Zi+T9IoObQWGDNmvq*W(8MDWcAcFDt!%2vU%R68kLC5?QyIU=o)dHpecyUR~)jsCZEE1>>vsGOia}*E0cGKC50P;5htG3XqY+`Z%Lwe9<XYm;%4)_vLh(hR8w)9IXxf#|-Jp7UC$>h}f1mLa~cM5S8QfLhT-7ckeb59|ezWHRr4NhvI%oiT&MN1HhXq05*Lq(y^NZ<L1y-yQ<PYU)riez&g@`G`{gA1hVlC|086O!5<8GTlNtpkQ;rN#E7byUJDAjQ$A+6|96u7w(G8zDfwPH0MZ#QeR=280s1`(Znam@;R>dSCP-RfmJI}w63J|tSTbnmrG#Ccil&zynj5+cg1vD?rBKP}rP|@O4;$}?0Yq;QyRQgOQqa=9U3Z2))M63HY4S7IK`7(Pe^9fl>aWl<ow0)SKQSzZ^!U2%n>&Aj2Ls%O+=Yu~&sI!5`z=JB(aFSCTnv;<0jMlFn+=weWcWCBB(&|j54XoVAl&tByS@49r-=dt6&$uk(2I%k58i{(ItW{`Au_+&s290|Qy{+1kbq7BU|m*q%>bh!-ykez2$pF+Eh)tIfbzH;`hlj*4&BZh)>m9FRr8T_ds9*?eZ>Oe7^i|}n0VF?)Q3IDqiKEo&H><iuw>O)`RRhgsq<f0#1E5+9vgHb;na#~^^|-tMc(7JDl%8n8~}B7B0x$r;E1NIe{6ENG$&<@jS`e9E-f}q?FMC|Pem(|Z6tiDSBZ)Yj&jN`%qJqi0KmJvxa^zEPDz0?y?tQcH9w41R6rO8aih8343@of2gi*Il|Sr}ulQ7xvXSerf+1TAm*UI^nJ&ZReoM^6l~PG!CWENM{x{^MFIpMIFpDkbDx&Cmtj)9poP^;DgUr=(zLfypc=Bgvriw+D{@b&|>TB#X_KWop=n~1#pN^45%VW_sZ)Pq%nF+f)N37$p|KndJK=>vGBlTHbr~rxJK|sL6Sdap{2`v1Q?}a+h41E1(GZ^6S)VYc-bE~JusFjQP1$A&H(<#}%MtgqbQz?0)5Ua}jcRCaLpcu7D=O7nwLM|j;$yB=ax)bHf#>OL_+_+A-WkzqU#e^+nvC>8>g@5Y@u~k8va7;hO8X017uNfChA>Za#Tk<`-OGgh_JE;3D3OSlzSm7|o4${{x!Wg<`sD|f-?oNP(&axslq8vYM$ROXMwabcgU4LdN-u0JfV55Y~DX}Y6`UimvBm6gRNhdoUQ|&!-COuB`Kmuq}CkHe$M!D^KS<g=N^-_l7ARma3;FP-QpW0F>-avLZX=c414}8s>R>)riOX3yMaE8umVJ>zq%gVOrQAPL*VyovfvL;ZHGG^v%ei}pQ^#Sb#%d<XV2OUwsLnFayREJe#e*#d%Lh44wU1ae5I+&rb5fMlQ<XPsx@A@iN4$5j032c6j@9>Qfc|OV#*JMip2!c_Ky3{_RsY|@`A77AhlEo}glT^}h)^egJ{{g7<2!WVjJsj|Oy-?Q*z=|pd*I*-yjd7Sq=h;jO$`LfI8k|A?I4pFox)Z^!flQbgD8Rkn!tN3$UI1F!9?uazv<%{JDS7~sOr`S@Hb4XjW;0O*ADDGV+mDHBx5~CdX7p}Cq%5T2fI|gXkc{^qg{3j+IhG3WGND=2|5d6O{Z3>>sv>JyP^BKAieJf!7=0U|R&aDb_zmiB4`5X~fV!ti7nccEES@;FFVP~pDW4Sn_^F}FvRZQ$Cg5@_@RD<ZbbjMFgA5xjn0H|nO-M{j2Ak~J<SDJMan;R219uE+!5Xef&Q*LTo!}T3ase-+v&*41505z#&u&Ixmu7a;Y&ABd;5V6X;zAMWD7;@(Kk}s=#DRlsBD1ujt^){)rTzLt5+7<qwL;#-JocU!@ks<WMMeziLaFtI>i2}qPYmMsZoi`~@mDa@6I(`*wz)@iLMRJlO3a$Op0k}p7-;CfHM~Nms#xTpc_{bvS~gL@28tqBf}*PJevz%q68CCZA+~bape$jKEK7j$wyZD(VI;oA*s`a6KZDae;NoZ5SZUp|d4pts%DAO~(1ic)F)gfHnV@C`lll+Jk+9nM27|2yW>Npw4J=;noEI|>X+~UqcTkmbf|aAt2V5nJk~U8M1JGwk%dW97fG*kq0&yT$=SSk=#Voy;OflAr<gcITU4oL`TEtDrt3+yL7?9j7oHbd)M5-vOn9p(8h~u`o>q#k5%ZGhqCr%2M37lVnsLp;BOaGzHVz?xX)Blc-Ec}_Rz4?Aowl3cx;{V9A0Fo9`y9kLoRcRvQ=@9r*0MfE9%Gb%*|32Y8F@1+Al~!x_dDSrPQfr1b(?Of4g6iT=SfACwqAYK6tkj-nxkMEatFY!wC<#v(b;wv*EayF5*j>$#4&sf*7n3|xX_L18ddp68Njw5WVCo_<clQm$Ys@5Abk-rORN_KF*K7M0?K_mPlX&8mx6Do6J8#VM)8Sn640My2(jqRt^PeWRsC|tP3hhKlUBHwE#b?Ml`o479WRqXFh=@73`0q8B?CZTEjy(fG6o7}`Wb&-U)NxQrsDfbD*3laYMr9F2u?W+3kxbWAOh_m!UVXXu(v^cMAfW4k+yQ)-9!0MzC<|jpb^ILq@3Xr)BhyzaIcd7tU5Oh<NgX-GRr8)z)i!V4b>RK`wL6K<j*Hc<1)oyvQq-|_ZLeUFI(RH8SNuZkn-+rMqeC3y!@AE)A@=G1>}J@egpyX%Xj1bXx1P_=VKu?CZ%rMBDe=2!0q<eCPD4C0qynNvq1A|}uwYpvsl|D^3XjB`Ssi{*%0jxRyoIMa04RNK>@1}PI`j8Gyuz`5WNA?G!}HE#NN5p~P!T*!JNQHR(|;ie^4k{6UfCypb~9~Ef`ugY$$d(8rt~O15o<2V4Iq7tA?RfY5PR)y3oRA1$S^)-xL_mLll6!SaCvdIBaRf3j95r*XA8kn8dhdZYr7E5WW^z7R{x8DSLaa2FKfwQOaSZEuk%u+8N4U~-&<2X0>D*SFf+X$cvNz<;{3aDaU%6-5$KRn7i;aRj%Tl03N^43ep@I;+URtNAz(_755Ht=?6RE#{M)l`L0h`~;O_M$pl;mn6otaUNCjdtp6Le(ci;1K&3@PEbeF5s=-TF!kDVUXqTa}glIwvb3idW4anrA{(|03R^4wucogKwYMl!+&&^Pet<Vu8Ls@dPMpHze43N`Tu=x0Iy$(;nONePSI+-u-S2+RtN{GVQVu-9=0Noo?B`8ubU0sCc*-_qS~Ra-e!l<8+45H8lM#u5=fw|Ou~L+m~B^f~`{_!30%KBLm_#J7IjzH^~p(Zvu__<w9d5F!H!tt1{`d82C?Jn>)OgGqF(d(Yt~Z?!pJkncl2E*P};m`W1sTwt1iAsxo?f39Ugi?g5@+vsn0^*TxdMIO1FZiNu|3eCYL<*11_ZKd99gBL^2jer@vn1yvO&pQwvxL0x-*WB3LN(D8~+4U7YkYtD9)LFvR#e)lH9oh1z9`cx{eD2%TG<8}N<j3xMdCo}*T1?GLjw!LEbtzC5@U-eAY{}35<P6k8Q>)4?E;%6BN3jRpM@dr=i{S~VDe_g5P3Toqf)i!^VIQHei;<@S^@mFVE*Nb7f~&I(QHSxb#7qeRtU<$tg93=WvUTy8i<RXnxR5454E8Ro|1>Z1p#s;Spl{OHiBdF^(&-l*!Q(M5UP+A?<R9;H`y#_zYcj)VT$b7!av?^epQglU&~Hd%dLE<Ux444|DxT6&KD5n(x0e5THc-!R|Fgw+>JY=5=b2d77e>q)=3QymDmoX7f1>Ot2T%o@&}0T=_1iEx;Fkar05=>eQEHaGL__aC;a*%E7Czb3Y)2jaZTi~_C>dSyOHjEVi!B`A^!C{HxBjiX!mWQ7qG#)VVYHzGR^zyST|afo2Z^mjx}ihSt#FFHwPmB<){UmLs;`@t-OmQR!393Cm$*%_oZG60{wtcG6R~xrSTQL1v-M)<XYg`{H3T|s^`J^y7X2Sl2dIO-B8+M<kw}?B1M#u2n@0SZM<c|oSE<|+hiOykag89G$;)@&&oy#9Y@P=<;3m--l5c24cD75eTDV=W$YmKR?|Jx2q8vo5fF2gwimFA#7qBufCr?`B=sOPhmemckedcVnssGjdA`I9HeUR`T((IH=4R1ELET6sH$>2az%7*@L|CaOY9~y#DEeC>WdX1MRkUq(sk6KfTRdC^TzGq&0_`79H{fQ=r&Mm0CC9i`4Fhzt=yW*Jzl)>0fmXc$~E8G-kuxNsBfe{DpYr7Zw{+qmve<O4fmR4!gI^C!K*7y2K<*T`5L-|Sa?4@nYBLcJ6;AhS-A62lXxHNJ9zdmky7hqKdbc)-^V;(FSlS_J0S^|OGd~W|US1ULu0huajvw4D=A3>O|?Zy{h8iZeP#?Oy>^`}UsZ`yy3$R%HXvv+xl%Lr}0L*%G`=Q01)i_*9WkKz5#DL05d=Qc&5?7~TyPfg@URjz2ey9%7)h4--B&bC8IU2-(&p}f#e&!>Jt1yCR=>W?+#&*F=Y2v2)23oE$ctjZK;86d()CZqO1!Dc5unpesmw<zt`eVMtCy8-6c(FlO<D}c)C@T4X(*jyX9^OoTf`h*=c!SK)}9l#wz86Ip8)NJqSY7M$7yYG4$Itkm8xpbKNIYuD{Ax~Bbv2DvXo-4j(kv4%zxXkd^+u$6Bi+V^mMo9addiM08_wW7q!|o+7Vq-l8SW+gctpF>x#GnJ$QwdxyfFilfyf%lRMrUYf3waU7isuSixLa)t8YER#Kx@qDe>ugJM`Or)edg9o8bP#%j6kFMN@BU;=eFZj2;tskm0>g%&YSrG5eO!rQiYJ}bt;w6KnEc=yISsp+$UABDnu`SO{B5bLU(lab!zi)`9ot_%>hEVAJnP2d4BJf$K=HEQxVXuy0hUI9eOMjYH9FBGOWjtsIpD0rdSPuD8ajTuz^z`mwL)il;cA$bCme2zhRZ#x38D*^Pt&SwRs+VEP52cyqmw}MfyaT9_VcS$e<)g3hgh*oTl0@9mVO{=vM*%<TKv_qyPkIZ?Gbg;`O@u+$affFs~#@lVc2PVptR1o@|7iPbA~aUZ`c`*^0Ep*V=xSj^6YNk%;ZJ#&^1U8YY{rQ1QHC(SY+3VU*SpPrnRiq;Af}jRe1QY2mE2#}FjK;CYDGzbP>vkr5g~mBb5x*Jt(1e@_ZsRlnA@6lHL$h`Ksee<4G<-5-I)grTMiQ_}+)F3!X-<#KBk`9O_V{l}?||Ki*B9p2_n?Z^P%B2rwQuEGEsI`259VgeOyc?B|h6d6txtSB7~n{Xm`-2)s1stitnv>1d@fM%iCuw<Ki6ZHc4MK|DKnDJ6ia_if#c&SPcy#}!TGv*XJMLsgzhhl&`m}3M7STcin^o%^fT1rmG-~ww))Ky2Kq3)|3g(*Gxu?M5*QUBEuK?;bRaRJZSdB}Y$I5bh(JpUWODP$P~N}5JbjNm=)1Tf}sHy*7A<qRp%3Eo2RHotTRctC=^N^nm;fgD8lmmS`YFM6@I1RYg)O?jXO#wo9*|IuL~*IG2lJTDAkN@j=9NqL=C7|_TIS>g+bNAd9P+hFYFcw-ZI2{PnM#XhK0;?6Ky!$^PDu|H@GDbBNYAN|Y0zk?fqs7!sQ-L`vd6?2I1u;J1rt6#KYcdLN2fHSpkD9V8O3o*-b23bqLU0Ks7gKCq2Pp`4LCFA1~cI6E}^gw6Itemg#B4|w}oF6ZOBeO1S#}`cauoBD!0E%N*il2F!u5NSU@r8NcnXASqbgPafT>D`ph-CB;NDJSHd69xC!dEt;`>`Qo{4cSOs$gg$3<4e7#YXv#1t8`?*da>H_~K2eVWL^Kf!_t2v(WZ=0B+bn6qp@Sfcg~eCu?Li316uB2QOdcVYyn(uJ4pNt7KgdT{ct@K;Z|sD-L{-R_s$qnsPHRG&7$qD#Iw>ZxA{v!b#=^Xkep?o+LG}Grj{G=Qw0B?RICXGv!hmfhy;nM-<$!Q3tq9(Wv0zBn%SHM=xp?eqM(+6nyW7hWmjrptpA)Fk0jhU>qc~2bhI@O4DE_)^|#Ltuirjd_23xDc8n2S<;z)4_1z}3SeZ!@yHHmJ`IsxaF#D6?2{?y{TNet!%yV<bdLPTbP8}bFhH3XigDqD*ZG2}TO5{cGx&&%!a<R~7f+i^eBgMoN^l3NbJ9CLv}cn`ot|D_4JuqSQh79CJimp}^%~x*3KTDT4ON&n{LF9!JKVsBqDK2mB8ocBNAx&W#}z>*YR4WZoJ51XMSuds%VgF(Ogxg8)K^Ji<lsYTj&V0&^FX8g&=~L3Dq@v@f(g#Z1+&-9QNo(S1_;AQC{vpD0&^wR)6`vbbt!VDI=`~-nEF^OtJJes7cFP@Y3W?;c$ow`CZc{AR#C^x^H`lS<i^3e)`g!R;20i66R^?u(8ztR;d?svHI5z@iMhM}aBi_DpFVqu(iTi`C|CnIgdML<ge*?-$pW)H=*FzoDy1&DvRO=2BK<<e9l%fq$bc3jW16$dU1$8VzrlMwW01(^N$*AbRDKo?vhAT8*T{h<_y^PQsYkoeDZKF)nqSH3<2)3hVJ5?m&iqmV<@6F*p5z{+3BrJWgprBzbXJ2JrM;l$byb|}4rorpY3YTXpsC^f0}m1NmxJYGS0ubnzIOZkG_I=6OOOxmg>J_;rs*(`Oagr4Xzjl>qvjENZgkqaO>Ep2=B#j>w!i%|ujk?|Mt3z<TNd^#(=dsHrK-;tt=v~kTpLioy`Dj+lu>o=zMuzV$U=0@H_(q(SH!N*EGymMwGrC(pO>0_5|qD%V@pQ&Ep#?frXV|=Ihzrk=5%GyEp%>>#u(@VPUZFXvk_PW9QaT`O!%Qz?L+jYUDXb+TeD&6Xd<~Kx}f=8{aWADn!F1Wh+D#npB>l;r*=g-@P^i0|MUz<t&zidi^W4g4eR+hr!wW*lCLmWS7gj3LSvz9*P*wqzNW!RbC=z9G-K6hXAaG)P!1k!Mf#T8VIkXHc%63URA)7%u~hsd%Wa3l#}+`fnl?d$5rOp=;IsT#FisJSWTOydi;1=4pRzytZYID#eWMB5f{U>YCZT}@YVJRw0w!qjp9EuFu2z1UX`UsPe|Kut`2>=DjYS|8G#Gf{rFs)IA{I5FzZ5&nv~%buN^!pXF1r7Gf;G_FuUnru6_l5X0<f(2|7@!PI(V|IMF=ST5@52`*Nj!{{92`>4#J~*Uh%1+c}^4n>x;X6&fg(9)9qW(i_v8=pjLxPhJH@v)WI&y!OA^#4<0rW%GMxSw=|W}7h~_jRMQIZkGWXT@@^{pR?8Sj&Xq@zg%ypYjGa>I3E>gU&o-qJo>-aeiE@*{yQ<Dc33LRubqxM`Fu-Q2VvZ}oz4mX;F!C|f&<p^_Sk@)Y;rW>Qg(QyCBnA3fCKR`a)Q#>P^1qm-TD4p;csRw*P%s@}a0{>)A<tUPpojy5Y{HpEay-@?b%jtcUN8|-1=wzow-K<l4WxUSGL6RZe&qt;#YVPV8q^Z_FTR{gc8I;(kC@f-jNP%HZR~18F7QCj_dk`fBM1|LarUze!7NiL!w+&bUm0hk`5%)XM0OHA$bWqQqD^CrHz@7ILtOG>IpVHW@{7*akWTB1*AFZ~1k`uY?#;r<&Hlp@%FRY|=IKe753G>XO+$s{zX+Un5XCDNHJlelK|-e@puqwG4)qhClS748M?z8@r!j7`^(%EKs+~Vx<(io%#MH1K!w`dGfjR8&8;AXbW5VpGQq-0nIibe9Gc_LRt?$5u|6U)<hyD9X`xcc1anW>Z_*oP(>)cYY-)Oj&iz9ALFfOy$UjjJEQXnC^5=gVHne5(RM~m_hv-d)u*x07TNH~(70+nua>r7u<B(XG?T+Z?Ux|gw<gPzR%D4PVB8<iW02g3^Ia~HN&uu6#|ABDN>eHAz6y`_!JsTxoeikZsMSP)NJBu+?~J7M=aBVr<GC`636a0F+_#PP6TOg3@;|F?m@$-`Hw6`A>p+5h;4!{RD}SrmS*uh4+Tz@->oQTlChx%h7<Xtof$Vqzl{@jyc5-_q3FCC-;9Qwo&PmCYR`EvKfU7@Ei_NId6UmF}#8t@kq8kL-@2vS{w)>Ri+HUEv5B%|Ju>2~KEW1et<W(!>T*ZL$an&Ey=PA)u8+3=mmXpiBpQK8u$R?x}M`*^=V%R<h?@3<5a(&D@hPS&$n2qCW(`I$h+I2uIfZ(Et(R0a{%=AVNJ;8|^BMv#fDTdZjcMMX*3O#76OEWw!M8!}tRad$1zAF$+!*ws6)MLP5(oH{-fzMwJ9Gv&0|Xf&Iqj2UO&nHlU@H15WIU8rFfY*nx`K)kbZZh%}}R&<v~OD*-qCUqh&@VjBY6vmKza>v}<}h-L7Q9fg~}2J)2@Kl%rbI5O9rOO<|JF%>&If5C|!Ee0Hc5{=y!wj;W@p=s4+@PQjUS~hsrwcq1;6(kaVv<tgd_*Qyy(mJM)v`vMsh>oL&7D{h&MI2b>rGlLyVT+XP&U23d&I5qM1PV8sEjEgKo^^G1G(9fn{k2YxhkgyTQU=99gcs|fm}uj8*ni_2OKy{^4A1SuQ6UcKpIY7+I4_kfl4!58y1-U=`ww+NXz?QI^c<9q6y%G^-7g;-nN<vCDFVm_*_XVymL)mdfrc99bB!wj=W$GKzLR9bhPIJ-jPX<9bx$GJs1-yuFCWtmy|gUXVUPh8-~8^nEh{C7kUmF)dX*xm?HPhDENSYaSt#C&W^_kW9{!!@)%*!acqTMkvszxtRy+o<@+V`sEL<r+`wA~&ipPAQkuXDYl(i(1V^{}{|MOey`$zsc%w2`9lc^LhJG{7eJi{spWg$Jfr_8ppmJesk^c^0LnvoF!9=J^=&wz)<*+pt(WealjNza|&e%hL6WYQQ)3RW>>$Uy*MumtF+VGYRL6;E^ZOIpxF>0TWw?(x+{^(Ke~5tu#)sY-S~E3t?op{Int(eD{uF+w)5MPyl6T3npo#cc5N^J83jfCaQ!vNw*PNG8@%Us6_>tBXBqP~<E@eEF(t(}9||<Pv72H(=MwA&}pka7ux#L>&QyeZ3|7*UV4QmSif-^#a4$<gON_=%=7}Do$*FeflT{Bl#%tQoa{z|ILvWE|~{H&J?7}fgKBKeWnOnmv+;Y6yv(^WT4*<i)pH+H-TXS*g>h13|b3^-1EpVgXi^skYU3m`)^rg02-gu*|M=u8Qgw^X8|QjH7U~+QKgB>n99J{Rm&^6PLPPsv!uEw=NUZIb*@}&|9V{Ncw@Dm?n8X5_^-!Q6I5EMZuH%g&0;mWyLrM`zFyfDq-a`$c#AcG81UQX8UuW@8wS;Ys7CRmKMy5JHne_|KNg1F5@@d^&13BecC|<nNt?_IG-<HQ#P=HiCd3%&3jc`Ph&|{qw{jE0c81QqP<*Wn7M!l+%@R(cOK54(oOlK`+%UqG!g#iv_48R|p;Md_jM33!<5=hTC!@H|c<Aj&d&?vPW;Oz;+U+EKS0zp3eCprct@*oBay-(2&q!l0dVK&m=3?LbJ28g_Xm~WXA-O-WheGE9Ia+<&J#y}s!$JN??$oF^S`@+4e0I{)DIg`FClFB3=M0aQ2_iK!I#guge^>fo1DkB4lmfqBArnq!_NI9sip)u+4g%lTJtZc*;k}yjg{RkNEiP##@9!&eLc_4*6Hps9+@LF2JVuQxkLuwN9V@mBGZ)Y$OJeBYmc(jY_6gTVFD5{;YE9H69_|dc9Fe_Y;xc<ESjz-<0jJUmb`7Z((Hzy~5TVKNf<ruvf@p=Bkax>MLbC*e5GGT!eh+7)d`W4Jz}C`eiG1^kINfr6b$UmP`Zwg$O7$QU53U9dm-zqJ0JwBah<VMCu{ox)-(xBx-Fqw*t^v_rU*8aaTGxivM;nSwj#qL|Q#B_T-lx(z$_enb1rK^rBNun#sA_W<D1n3$EnfzuNW2F$pd4O2na@70<cwJQ>q(mz)`EUt#9DgMp4J+vwmJf*DIh2p<J}6XJ@F0W!7){J>UA5Kl@c@Fdtr5)sXFRZbV&x|bMk71b=hl_j-V2H>@+yAjyaeEij2S*_)|)MLZ`zbk)S|Jg04av?#v}}X^;iuGi3T0v9ryyJLKy}q|eY!o&Xi)tWZq(4U;zDGaxSm?HR!xfi~F#wD=%1B0Hm`1nDGs<-QTAH8#Z<W^v{W3L~k7-f?yRgEKfp;6!lQsQR#i6a6Y9yw+au6$~YPMG{5lA<%+Q2lwFAUO?IGi<9P(-#1T#G&0ThZx&%ndD-9HSFTG-8eEYab)^{R@|^7{o{S$^#mQuF<hcb-+B2MkhRzMOT$*#Z6u@D$;&@#cNvkhWOr?ix_&y-q2dTJ3I<cY>!_noSlv-ofrqd4Z!1a>lZo?W<dr!m!Z)F;gA3W$nBlgPo33-mtj0u7cG~bP){bv2&l=WSUuL-rv6+sfZtIJ>ONOuYRYtVGSh3x4aL>?5W$N99B8z$5<2k0j!p#0TKILC76s=KdF=Jl#>a>YBR{UBK3X$aWINVijg6z{NIQ1f|2FX3B4f+c;|K^seicY(^Jn_-2v!w_(Q)12)H(+ql3kmFs5ZnVa#bCfNMa{+v9)letx;9i96ym1$T06)vM&(m8a-Bc%w*MX^HZcu}^`gck!@F3{3tGdbP)}9A{CgZ*;#WFj{R+2F0Xr@Cq=Gn40#@=jR)tSBx#vP?(BE?)Uqr7I-<pLl}49xoy!BO$(9qy`(Ixvxd4Aw+UW~MN`M73B`!W}@Wu~Cmp)5cUomwHn>wdki(6C@k&|0^}`YnPhKD&pNjvf7+w?aCcrNYgfkc0jDNooV$pMr-~$hIBtT(MyY%#XbOXk>^?Hu|zqZ0m%$x3=lRM_YK`MAAAmMTXz)>Rjw9`FAFTTrN%0!iDJS#YxKYrZEDrb%>vd|-h$R5rvxr;_bI_P0YN3|i>Ri%jv?%&5}g)(cz5A2a&{J(U=YrR2S(>$!qf+u4hSux$43@^^JX<x+zNyNbhqJ8qMM*KLN1X*k4lMSj7eQTJX$L_5;LA6t>0}ice)aJ&IY8du!0J&1;J+qXNEEK>SK@L%GW$tL2I{8mvsAUz8$reHT;H%eHVl%+F&IZG<COEYji)KKfpMu3iq|5P%%-y3L;c<QNl=>20X&dGxVE1Q`8u<0K-TH0#O2rKhxT4^=lfC2`U^*WWvQUj?g63xM#cj{jP2gc0zY`yG@TsxBnE1h%lh-bdDA_tg)e*qNt;nU%jc~GR|bta6g*+E>bQHu^)Aqa}C(zas9qs@dKZJ?&)p%o|CR&k4Qbe>+%3n9D^j9qZ-SXu=20lMF!qVLBTW^b)_cF&vMwH`#ssIqKjcc7obARPr_tOT>^AUEnWH?^b$y_mzQW;ci-{986atAALSdZjX-6&of;Yl0SvijVhOI|^53a0k5>pqBjp)E-qU{^J5$k0%nQ&olpUpDe{#Rmb5*j&udWcF?A#OQ&?NehiIpcV9JyK`Ilt~Q-pfv|R9`R<{}z+Ym5+lYrie@?9V|&I=_s`jtCuM$Fo0hmAM0hZsip+W8_C9z2u03+ExFM_g_vV}23^Av?`Jf%T&@p~t0oqVl+GGh1ktwv^i#t|FtaBztJ*tca!0u+lGT(7DwA86T+zjM3CO@C+bP!=!(d*c`h|P7Y_P^!gCsh+0SNaLAgci2j1KK+A`|CN>b5TV1&LS>^7SMXw}1^+KZh%V(9}yX5iq^{+L5FlrCAusDI7gxM5?p)U%AZEygCm>q?TWbEgPu}IpWT)7fY5<U&-SKx5yPx-0L`fi$FZ8P3hkx?@2t93Q&xv_`_1Nu};>YyN*zj*tM5@Uwrq$EK6RHj^u@SaMipkd2()b;Y3lwXqbiiN^=Kj?}*>4l#e|`=%BXTAfU9NHREiHMMZZY`#V$-UW|qQ{XzQJtuz<M@1yZhUtsdFGEmz|lr+oZl_puiJk{ovU>(RBKD@(AegGHX;Eh%td=kU+g*2t2;{7=~^f&HOjPu#sX`$nyaFbL1zj+@F0UKp%DIl05XuM0HZms`=02AS&k~scDAVYjE^0nF?gpJ@FghuP;Ol2l{mLbg3Z^na~AVdb>EuV#2MFI>}?z`=lwZ$D+4vO?Oz3IJN=FyQro4FV2VQq!UXo1a952H4%Srl1>$0~e+I^qBCZq<9^oTW&>wx#@~u`|b*!~5>f2&$z@@F`ZL#?HTFZ2ed$DywieyRetYGwZl>EElfImE&drD1yQ0WmvNzNU5oemDTHRHUllw{Edy$t8V<o4i;%=>M~#-o+=a{ehd0q@V8qd#M_GIda$WwytHA4h&c)v7+@kTO2~`y24M3pIcBI$ZNRks&+z{L%_V^vTfUlnS|iv}KUyDM`Ej2V)~1jIbOO6jH5#H?QZh9MtYE(v52todUfWt2qqjPd2pFyJUUsfm?xkT!GK{XjF0&a-knQzOTPiB;7VTHt8BBO0Xy%2g2KT(Q_;qeA4JUTnmy|&vaRJHUKxs}ZW`cO?VevcDb|+R_b704NW)~v7B`vK%3uJ5dD!cX|8i$+_&EK;+R@Vl#Xm)bXWUn-3QfC|lVA%IjjXwKVA-Q~PnzUwz#vAhE-f@7Z8td|v!^PZ$`>!1QCjK*cO;sVQ<v4{QtC*K26OT<fqy#%cz81a{pV^ti{zs1nT&al<Ay^o*JL=>*%YQEK`=~Gz0-q%Em@jE%5Bu!79PRoM6HVSnvg%zSwh%Z5y}`O+QsT0>d?#y}xNKu*)w;m<nF@QSOnfOQHyb_ZHpS6kw<3tprL>6QZ8|^iOX$bHNePccqhZNK5EKFHW;h0QE>Y0CtLcbX#Xh2lT>K;@W6PYt1mD0J3WfIWLtWe<1=PK*nG#4ql)uiI`b{q!zxWWsCZQ-oBaE=#VDsOKZfrIx4Qf%CLiSm9#vSs6-MYl8Qjsx`<Z#5fB@xBY?7ZU;-_KRtD^C#M6eVU1|0s&eoE1yJeoU~tq+!Z<1aowzgP6roN#S_##u_T@V;?BMg_n8MkOL&_Hg-ic7VZyu7IHGe0q>%-5#XJm`k3r`%|E?$7%xVXW8pxjJ*;nzZ;ytThFf1I)q@}><*{T7Z?92OaR5=5nCqWJicDKKH6VzVfIpOpF6c28e40IaSvUgb%5+Or3hVzzvfbb6ID|IqU*rSY_wBpAb;t|vs0ZfLPHdSY3@VcbV_$)mx@S=EB5%+)6rV78SBAVo`iu~Z#ju7^2n4i%{>|w(n8^HVi&!ox3GRD98T^so-l+rt4ta?4^&z$IfQ>#o%?)tD_z`4n#ej8TmJOXfQzBr?n0QG^uQyTIw!r1~GFY`*e94AiNQ1`KNzXyU^KKWH*YKYLb-e_~72MJgiPh1z79@vo`!VjLMxL_Fxml!2B2QY8gD4IS7|W1B{uOocK2kj%#&r^MN3297VRl2WQ3-_ltucI+MlkaG#a2otBL({Nt+(R{auq?7M7A-{(S-{sfh!_oeVa?J=7vaFI6at4dKLF5Q9&FiYP{q)^~2%&8VcR5za`pPpcYVy{S{PKD~&u8>tC$IsoQnz6}QpXl|r@nOU?Rly$~i2n2_c#`-B-m>Nb8970$(O#8RAXkpv$6OFJ|ngP$5EEyYuNK=fC*>|tOR)DTO%EWp+bq;>}W5H8zugA_zl%*AJ#K={djO&74fnltl0+qzVhm_ihp6c6BQpepKvI9$C6H1r)su1zoeatwAEJH2T-FmXhqSK<TsAi;X6x|VF+|EuAGldVO1D1p_<@CofC=#d__3HK&m-xQSh(hVLKBG7;Jz1^^`ReWb+1QtmnNRB29X}|x#$`(mYOBB5qTz-Uze=XyD=3cG4hC%KZCG)iy;+YE(upTfkLXg$i&@epOS9Y=HU+ZGR4dY$O*3KT;Ch+JQ3EX(Nd1pMeMHl4ulfz>x+_^#a_C`l$z(o)y%l@F)=|skL+S4eZ{0L~SuzBs#3-8!$4drHWw7K38X$W(0`h+2i+{wUWuLOb%r^+favOOC{LqUCrHX9@lk!cvRS+K~ZVLX5$f7K1^K@#gX<4=K9PkhKAE-L2vbaqMB7}|sXP=%UKA|y7u<nZ5A7lTlA(T|`v5%WJ@t3a2Mh0BN4YO4kyhiva|ZtlnjoHCmoDwEErv55j*w)1$_(&Cm-!Q`y>3R(F_h<QX(z>ZViJ8^4h4+>|W$=lh9MC~r>y*Fj!8_C5j!|k0~2H`s+R-^jr7oHQH9vUjAJL3bKj&heF|Hk%$NHZnicU8+9W%!-|9}|tMyMsn3xAK5xX$YG4I%mfhjXd6Wlxk{Dm@;Ozpu<u*h{cz5Bj*T!JIf*SYEw$~>^Mx?l<EvmbvEFtEKOBjF6}mBpe!Cv{{M*w>k3jK=DFahavfsN1I?OFQXUK~V@b&(=lM+*%`6D|&hZ_$eDkOV+(@}GPY}q?#qFcnb`lRl9eDc7z@X6W7gpfwHn{Inv_t$V>9N_-(NkWr#p_IlBvFu<8O-zCxd7h<={@524qi{=7aX9+?soo^t4KiA8Ip)}tf-oLl2#p_E2_B`ZB9yH6&JdH;~yBWxrD@Fh6&+F^q}T6@g9``m8SObem@Q8MlNzTh4rc=koRABvCuyRy<JvbP=1-8J1Iz3-jUFxeUFHf-WB(gVFtr@Y!JS_r}j#L67KLXjZ)}ZAoI=yVNhqTXR*MBFwb@NpCiZ{6b%OI(-}l0I;<u!0-6mA9Dz;xAnT@1S7v6SfY+s^&--%$*3&r|fG54tl>uNJPuo;C{nlpHWG~>Xt~gU6JagxYD)Oil<ONtx@KG5YuYtaFM-mHT`4*;51Sq&;Yax|y3AmlTY4j894a*6TSkOqfyInkdM}$~YoSS&=L$B&644_MsCVd%eQGHuIT(ct6>$ely43>&vcQeE~l^EA;XD%m27@w5Kp*{SE9wGj*&fc4OnaXYz7x){_$qE$vaES;#5mV~+)$GMqC<;~>5r&BkAP0cyp17U8d9`cV8^RN9nK7J0-|-gK+k$R$3N4gge7>2dbafz}z!dM}LjQG(n}Q;R;{Z21^(sKF7Ya6s54_p8;V24x?Qkds2xV{GGD7<*Mcn*vz=LRg^4Jjdat9Ufqj=yXAK_7^FtYVzP4K<TI8ds++hJnWPqCWkA$ab<9n>iM?OD}#bZy}!GMZDl)nTxkVcQ+9+GU^{o!71C*pK4!vkL+wR-s|Y&f53UT59Gefw7eJo711TR$$fa;uxjY99*5ycj*``QL%&WcG$)Bw<%5usn$6~fnF(u1M;#736ZCp_UaL}Frw58E*qzPf(W)#59UvWK~T_9<Rm{PGM_H6YNigJ0yGmP5CWK+35Lhl^BVuVJ&Zum#Tp5Z&V>Lb!#WkR0y2bUNTmw`=oru9{wBOTI%3WwQWn#pgjNZrG~~W(g%E@%ScA->Z;@g27={vQvn*@NLg}(s`X6G035|Y_X8ZZGIB}2T?qww%R_=0Ww9p~~lkJLVK&o62br7qyf38~_8s@($nu|HwgrH=wjM7rlNGmKm1x;GvO;6#>RIbLoMoZ`5|0YcexfyTfm_}$7N|;2mic5Wq*Jetr_}}xNh_TU`3{`t63V4oC1_tnWV*xV(!Y1D%Df@UJaiu<ZU$Q7Lig~i5i^DzNenLuxBm6&F4QT5EqEu=Si9RQ$3o`ApI1Ox3`a)gt<D||^I2(C~<0Y8^6TxxKPyzZic}f`#+R9S1qxZkvk1bO;u=+$D9*U<V=9NP+US;v!oH+#iPDU?##K2%ET)G%}sF-l$i%Jdz^NuRm0e`sR*Ehp5no=aGsFO1$-ybjLi#q>{t%!tCRgLZ6o_gVJG36Y~^W}~^v-FepRIGjz5At4D{W)Zf?-YY%F}B<%#iugrKot=14rRdME<0zVVHO|r!Ht^15L+sm)KKy;PzbM0V2$5-?JV(W?YbM{0$uQn^!!^+Ba_4Ni_aI91opS~4+gai&p1QI4f_HrwhdQN!M1#n7GMt|dBgrxgV}fub8wGJAoKxw7cZMf!12>g#<6(Lr64rcgt9|6g?Rg7@nQB_YTNSIo3|#j(0ysAhz~esJPMGXZd3pbSggp^wd_DeV?wmEW$jNpwF@dTX$O$6`)R4Fk!Ev{jZy`Fdt1+rAV*zcPrLD4(2R*&yxLg;><SvBs-TUW%vEUR(lew1puPks41{Dg$6Leb+chZ5XBxK{;0sbo=u`{!YFrB}Y^H0G+zykmTh*z}bG}VkaH<vm2M&Do6bWf)shWio*;R3iL4gsn4m}q7KMmZq;HcRN=3XHvWVS`7%1^jT4n_z#!{$G-ew_WKKsB7kfP!e|VERRH!_r9*82{n@CR&gNNBqm~<-`C06-l8JNjW#C!m27ij*SBhp|2R!vPM-8b`z%1`}R>H+{^}T6*>kA2}60lt$D=9q`-P0mv5pg&&MQ`q#Hx~7~U)pY@SL8kWz2NcdMxxPDa8z1E=DTV}~7ka8S?Tyc^e)3FD?t8^HC=t@oBy8~d;TfTi95NEL+!AQR7%d=}?C%CR0ssLzJ{EQE+Vk_>e&px}nF`wcRM@pPqE+mYKoZ6k%9MR^-CPtFpS5y7U~#Ik=)MAYULL{Dk+AZm`t!i{!&c47#&dt!uKJI`KbcF=M5gj}qGL`C@d9$I7zi9;nwNeF-x=oZ1~BOYv@h&GYH{9<=(+FDqyyWG_9dLJ$cuodY@ENno=3m(0+`=o6nuAdMxnFbIXSe2|gi-jq+>RYAEMTyqWIF~emaydPPJi1^*Uv-q&L9f}MQvN}%XYJ$RsAH1>8$_&CjGEYSRKyvOVWbXDI%=*NcwzcB%~G>c4BY6M#>}~i!<T_Z?+|_T?fbF4Pfv%h?jH32xf(ft`o>}H{{qkh*&jq-fABnQss3ZP$`0)yG8f6cWAFCK)*4nS@ssG%OuF6iX_EW>%jC%r`{om(fKy31MLPbVZu69^gD6!DxLpn<OpK1MMgL0<Uugxqe%#~<F9^A34EX)=v4WXDB6ubbTEFx1N#64av?BCcf^voc?toK=wrjVg_f^ke8ktcdqvV``=N0HxikIe-YFc;Hwdv}@gFSd*Yys5teMRx1FXFLH6q~CoL*+ds6*K@8@Dg`b<lc^>YF<H6awJQlB+#CdfYQIC5zr4GD%R=QEN#%PLVGz#2fK)?RM$};YMd%siVurLEVh7u+K7`GP|J(LH5rj!-a0+1c7Wk<F+@I-MUeL4T54F8TkU@pYWWNn@*)#s59gcJz*782%lWJI6qaYbu+K(ApEy#6$1{QO0l}^f^9@-0`dKi8)Vn&M)w50*X$qp(pd+?y-H%wlj{7V8^~~XhXxUqxn$<>E7YVg#L@rzll8&Va{=N%Cc~NRd!+s9(BI)*2b+qtyr39D+u%>gj-TW&SdAp)CgKnsf<oa5_?QI#qnFoXLd01J=D|!V4g{Ye~W!m-gd<n$8knpfi7tK1?-XpUgVI8QvdKkihh0Y@2C0;ZCYop=M|3{cKU4{g4KU`xI@N?f=_<8(<tdyiH*~qF?1js*hOp#bZ2{Kg4y@s{&d5-Ms&VPNaHDIcSn@?D6{4OV)Dn?ne^8N9lw-^UK3I;c9dR>%Vq8Ns1(hc4FF4_VyHDB1|<K`c*bv~B2x9-qD2x*dn%qj<nKW)K`KZ*2qqgjaHBl*&Ll<fXdoEU2kER~G2I7Truer})uG+~)`M*IHD%i7M=zR)u)hX|u6t*lx}Re6nZTBV(4D&nP@w$3~x!J{^ld#B!nEQmA-M)MAWxHaG$m15v@?6)I4?bO`nBEn2QYNa8o0-)Z<m>e>Xh<Dm{Q8FjG^iDtEtfmJ&IvaMY_hPwFx>m$!p@UweZ@oiW);4yu^ue<uM+Y6A_e@Ck2Vv#$lyrJTxp-$J@9PH;fsZ=iKMP1i_*J;ZEX_#9zJG6JWes?9*$ezBBlIk#1&_R*+nFE9#f=&>jHe|FTqySB<T9k+sVX7!h#*0Rdw~S%Y~%m`?-M!<m81Ou;Ma$RP9vY!6HFuOkJh+`BM3r)FME<5Ln+v+Kl1n{KY~;;)i;1#kV>N4{neZpX3Jib5YTEFE+k#d6OKTZ#UN|x>lN}1*(wOe?yKg{vpvI9cPIxja;u~3Y+R_q+G~wt1Rgm6_Qj+3dGA(T83}^<q;q@4Er&I9W36zof}m!%F^c0pX0`D@C&c+DkOSKM2fWcqa>UIaWl}>9);ejI$SpBunF;y~`cHtvKN|_~eEjYrteBu**$I_n)Pw%`*M7R7!-2=)7WvX=lv@2lcZkXZ&M}BkxN`&uQ^pVb01g*+WSqYaRN3ndO<<9w%0`pr&gkN7#K4mk#0)m^5djPo*c6W&z@pCn%Awi@rG`ZQ_B2@{Yk!$;)bR+}a1q|xAnd>~l=TCX2j2`5TJfKtL+rI%ZhS!;FxCKA!RzNU3)l~Ar~4piZ$TyN;@&S4$7|gQ(w>Xto3efl9{^gO#C$$rb(`tUW6YH@2xtZ_pQ#?CB#q7`G21=YoynD~XU0yD3uma6h$#1SXzY(t#N`v{A=>Gb>qzbRxVtFBf`E-2kooy!jnIMyYSH!-o$+`a9B6$lcHdcW1rVC%<|f;G8`S-kGc+9z2)t~?1_jhEt}jJnriT3{G{WK?F!&%;&4YujM54~&QsC87sF#d2{ep(~bst3oE0}qLqiMMSUdg2*hT^=**#D=rMPIbX_H1TIx=Rz9c1N0oe(zCmK<TA{r5`CL{>JnPn5oPXN2BKMC?ess0mp$K%i1R6;Mksu)3z^pqk;B)ar}?=SA9_(;+n0AW<`9e@zcfvwGO?om?8aQLjqQi$wITjGf1<3HpswyxbrmCWAz;UO69mD=S7Q`5oX{p)}cjB>P_3RzDAPy*oVL8I{p1z*8B;O3H?6)gG{o5`vJiyWSk6|bvmBmj683a`GOXCCd#mX=J1C7IEl6RwBv!7WG8AlULORE4ZpneyQBu!5LrQQpF4xT#N`7C^l^`(C1Jb#$R2k&R#J9|&6BfHd~3aAjg6Ph$f&x1U-ZjH2ohqApOp@ZUCT&=QEkg8P<bx52wa1V1SPQuV)(e1jE-GN<t(zvCQU4qu>@#vWH-hYEPc7JfNAkQh8^0ISxbBcEK-5EH%5E9PsTXzkLT>et@pEh*#`5u7#&S)I|GFXnq`0J+V13%>~3j+9z%|!C;f=%YnB|mDSZL$!tI(bq+`fA9k#3)sgS)r%PAaUTt6yBz*{(+WuR(<Y<4f>Dl5;PX%2h@*vqo$BOu3k2<^S#Tw|4AYN(yNZRJ>F-q63@Z_WTC3HbI`I}~<hC6w#ZD?TRQ52l^~NeWU<@IrD-8rt_q&Gly$NU$c<rF;fWzO4!-@ON;0n(?-G(>|9tB&#u;Eo9`{SD@J+K|`pD5vG(R<&HQ)3EVZ5wqcQic*3rW#o#nCe(`dez8@r8akU~TLuT6x0_P}%q5H|gq)em%AzxYA-FsgbX~^~Qy9B_GwauPI3!M@jrf9^DW()~lt`8_E1aAD@U}&3tMpeaa=I9PZcEW&#Id^rgdg3iu$;g$2MV;ad@mAf{uqQ9EbmcLY4*Sc3avk=7>;%=&Lc^4mA>$e>3$;Kzo>o#^*6k#*T>kb;h+dx|9GY_-$<}!a9uI3SLY;D3p+pG8+if%cFsF5ML)==t;-p4_CJ}kyX)plDF~2OlU!NO-5)_0q96rAQ!ku30-_0d&__lZKPlE`sixO_Dq3tF%xVOl*<|#pIiFb^i-^wES;kCL!(WkYx=c{58beEf7K3Uo*w0u=T@f1YJ@H$v2Cz0iTloQMtcHr)es0DTvTX#nQ>j+DO3+x4QHqye4Q1t^M74hLasA;6^uOAhFWwmUy(FH4Jgb_kr?E=}x$aCC9mW@fK;<lIz8`~xc9ekWReJ>qzGv1j25)6oloKa;!5R?idRuA|T9_u9aHYW4!;sS*Dxj`b{%=KC&iYqWqdL%11T;qEAUT&QHo6B=qvoko`%Zp*vzz>!-tk-QOC}jIe*<yKdnh2xsN&$n(+N$~A=zT4_;zRuwW69lQ<i+DqgDT034zo0h`QkTeU`lZeiz;p#0@+Kv$P^d+AgK9z+vXoC1W<b78*&)^Lb`!g8BmwL$rGl4#yPiTTU^!%!x0u5GZRNE)_^P2;PMPi%XQL8CJ<bI!tiJqY0pp@r%*y_D!^{z9s2&Y_dAh>Q`1n%0{pXCDsl<_wPTs&*Ll%?Je(XTFM(-`N}%IZn<X@K2>5Fdb{su}k8i2}*(o5SCQpwp-0(iKY4yHkqk&=Fqh|wBZC58F=7bD)Le!1x4uP}cXomyTUK?yJqLKO?6Q}@jEJ`+35B^*)=*_fgK<O_JlOi-gyuvbxA>ANV2WU>x1mZJv5*iFdwEkcLZgIGbe21ORj=453AcC4H&U(7{w!!SJ$4$9vLkTq39g>p;R|0IK{K3<0Y3|xM1t2={0Ev!<>h~bZ3g!RrL<mV0yTSheeZ-ddu|zCEC`QpYbd4-l7ttaXsHkx=Ln+_Gso)vLZG6{o27K&I0QOQuC?HuI5`4Lln1G<?oQ)HaaY|-koLi%kA*$^T#As#D!`fD=5&)T@0XG0T05<@>83llKF;e~y6ZQ7#)%Vr{EdSS?9K!Z){ecY1^bPW+n4#0Olj#1xAkv(kWJgbZrf6w4N*y@=f;-_NdD4w9@%ZED%%T+@QY(->sikXI?Weu$2TR4>3~fpiXltP68})wswavw>JD(;4m2hMRCz%oZG<6Set<Bu}%s>&1j>E6QcVANSc?Yx3-7@bmu~mcZdl}lSIz;*U;f;7Jsd<yJm+@{O8xeF$l~6qdk;pDYC&pmVWVj>p_?}`;3-2kM4~8t*jQ)Sc`ENXcLBw)P=Ug!g@#;|=6sRi2(SviWBEB^pQV;|P21H>N1zCz1qcW)ni{+AFoMxE@5JX&`qiC>Fd#`qW>(*9q99Ch9lzAqt_R|Q(D)c|>Qob}JMvimIjdFh%jttddQ-C6WlM}*mo46<p69WZHc!bH8<NzrEP$S{sq?p9Dtq!P9n&uiCklaY<37Y-H=}C<NY)xoZ1*J&=$`jd8U6`kKD*l_uvaE6*D5O%rxpoG*?o>*#kd8M56I*eDIp-N{jCRm+b;-?bQyv`9X?vl0IB<H-ZnYDQf#hp{rQt?BH0F>=1D2X>;SVNMT7e%#>6aaMm4(=Mm>CiI?1?G^_9`Rntwi&-pgCl9!*q3HQs{U@r@$285f<dLh&Q^ZE}~p^KNBrn$Z75Ta8w5j0=UJ6bm<P^u;QJkQC_2mPYWwNPG2V!kR8fRGNkG!+oOFGfuR6J>I1$Xi2$gcl9ijk*Bz)NXPTLK-2iJ8&2yd~==uGq7weHMm}E!H)9#Kvc(R%R2mK%pRcU!5RKj^*5YH5KfL$C^owY?hGdYi?J-KuZXBA+ht%59#H^R&b!WxHE1tGVz`tzpq3m}?fJKsrt{|=#-v{+mY6I@$HQW;@q8!d$R)rjCypR>B$(^gzcBS-{LZs{BW2cbnK#(h-<1hbjIJkk(Z<tuVTy`~~>F&uPrZoq23Jz-7`PKcCBSi}9*$JF(Xk-=?GWNH{q8i4qebxiKr_n4x7t}+~&n%Lo7`KorY6~7XPxSiJ{Y@bP~Gd4o5P=Lv-TXTp(?Gs!g@rXxCK9m}oDZ3ww-YzzIu|PKv?kn*YX)#N9beQzMkz1*W6|zo=<_te%hyq-k{2aa_INv%eo3MFEfG-(qe0HS)A62WD8ZkfN-uck1ulAqr%&h=5S*w6No0W|<W3-k_1rlbh#jKN3mR|cD^3metMu@SnLvfIUMDJpU#4oY{1~-}O`~V}{H-Zs3JyBf@yG6?<=iModEijCkL3IhRjcaZ-%w~5%6{)`Ukof|kPya*6?{Am<e3fRW_C;N7tgSttYee$)vipGD)z{a!{Cd0SsaLceWK;fbchp8kNu@KdVw_|!;zX_LF!%dQYYIgYbU;96M4HUucF8ysMBI@+#B9lX^-Hl$<LxjD!o@SaXkvVfP$=IP+=ZZ$&TXUN7`wmHW{1M2>17o8U3;^Trl<>_bR={uH3@o=ODW!(Y6g*w`C-!Q34x+Cz!G5hKeh&?SdY~%v-0QuqTB7H?K`KqssoW1Dm<vaPoPaG-iskv1k)BS2}sT#It{Om|Ax|)062jR;c83JWTEVU*E3wXlpyz_V46ZpvbJSq%I68>hIfPJbO)a7j;o|T=+8%JJAIi2C7M}sB-Tbs5L^Y(ZO590+(b}dxvug>aA=DXT5G)i0u%NB@^YNCpj#vGwHTPtdXn;~HvUk;B(-t^o`H_$Ppqn=)c+Mue&T1n@RU}lB+%z1W#<|Wa>Y0a?d;L1x8Dcn#@=%z5yC1U^#0i2i2_yu&6Pxal>FiY_Lnq6rbP@5ZRS$>uV7sy*q-V#tu`i_O=4WyHw8l}B62Z8{#ki)v8-3QbCvv7WSGkM)WGVikioW99zK3qxNYiO<D-$})Xi?MC<K8BBuZ2Ir5_m25U)zCue1`<1nl#hD#YkN>e-|H@|~!_L?EKmuH?jkp$<uO)%87r%<FN9oJFI9P-t+_vywGS))-7bZ2D`|pj*z%^_)POhClz*F;atur;|=v8zxj1UNkzPj^`oln%udooe#LeR#l-5Z|NZGrnaif_Nzak)pF=KJ*WnplKB2CcGJl3Q(<vB)?9*oCyynt7Kng(EV!$_k>K8hQr2K^t{26KXe0iFr`FU(Efm=0^vA)<Rz88U*gS-rC=@TtX|y^y|72Okje&EZ&`;QhYm$5st&SH6v64Mr$Qj1D)7w9Oy%Gq^2_0g#q}bEvHkk+7q2FTWbOOqkmr}Pxl$VWp!rU&m`hp0d<N%k@TZ77=vP?T-U8^B|?}6T#1!OExjIjj6Ohy(1y*?rc&pVA!?nF9nhJ%G%`l)wkP!Gh8t%n_J#;~umh;Lx_s9gr3YS-zyoV`<WO3+Twh_NNDgE7cL>?1Y3nk1#>;6-u1dfBW|4b+*t=UUfxYqJoo0MIBLarti#sBk-a`>pyE0dVhET3L1#x4ewo6j~f^K~I#$hz*)#B{NN+(P4sVksZ}gd2JV2Hb{7})V<Omx7U>|soCH|?$4a};H|Xp#HT5|C1o&c<Xb%eZz=fBSbTkgtwOrOM@yK1{D}NDkR-A@yPWXV(Rn0DhvUA8SSiuf^G%?pD~kOiZso&0;9|~F4e-^A7ooaUNHrXT*+fwgr=<32suQ%4a|!I-@vxep-8MVY!tuqW)`S2I$RCc1HEevhtZA7WsEa_*;cGlWFk_fEaQKvD(^v|}q}rFRe%vQHP>2YJnoOD&v*vg}38*I67bZB4@W>n?ZuXu9Q1im=vJ42{`b7J=YcaAkpBBgiEqGl7&Mqg^iF$^e2IroOn$n<N(+AW!i#yl&5!81Hj#uOjBCHEN(PR8!md<%ez#41ehQu>a{7s}G7Zgvwy`&1o1McZnbvq(RwGzPLe92-Y-8>LJov<YUjg17*sXlOZwNf(=UQL%skNGIMr2mZ?O`52stYR8|L>p^|t9>f8ft=yUv%M0Tf+j`k6NwyOl_W-%s_Z5uggnJ<1^IRFYeFC|M&zak5x-g^Dgy1TX;7zYKvOQpUw{H#i#X^~L)Z-_RM+GL`fZ8LSWvMa_+b5=hHC1eLfi}>(piZUa|<9<LV=?(I#(OaNbK`kpkC3pYYm=ICtSX*i40z6JMZ2sK%dIkD8~yy#vJkZ9ztEYE2U6yp)x_mfRkxB0BuAN1gh--D?I>fsM_SOs>tqw{r7eOENjQ8egn4B|5rr+E411AF-UqQh@Hn%wyw=ZPfuib_on5SB&4M%3H<+G`VS?z0+j-z0u+d8np4GAShdy`G5QY6gHhHbi^nD9QDB6V>Gy*w+(yNPD4Vnj4-akdG>aai5!Kw*GXT>>_gu=gyy8)KMFp2;M;a^plg=xAwE5%d<ZB!iD_Zl~X<2XML#+MBcP=u_OeGK=GKmN#pa2Q{03tg;%E<6L?Cj!me~93a;6S1z!gMfIRaIP79N#9FumSuc9Sg+#`=hPU@y>BNs0C#}VS?|#U@BGq>HnE6tYhh|Ei+(=vgOLM(XXF4v~$<Y$lz}0kV(QqX9}?tdc-6aBK2m<?!UDp6K4d0A=mih+iDV9A}i)9qVst0RS-ODL03Vq81L0A3PPi+m~!u}p3gr<$H%^Z&@p5!2{8@!%N;oP6nyT&JB)OJ6X8XoMi*%`IV2Kk*}@#6Sm+L8WVyP2?f^Tj)k=qu{V&l;$Ol=%l5kM*M9Bj*E-aMb-pW#CrV14*a5|3(>R1Q9*R<b+)W_W&9}|svtLlOUERjqiPHKITSee8s-^?lz$)qWh>JxttI)`vZWHuW{VCL>s=WU@j?r|(+coB|FUN)&&th~riBAxSE48m+a5>>Si(gbgaAUt89-&lvNCHd5D{cmL;ZDe@M`sH|zhY&$RA_4^pjxX_ML-8HE@euDs{g*m8HWXWdqJo8Gv#}bygw`=}XhOS*^&#?Lc`%?wc6YKYxWuv5)T&q;td`vFm_ZyUnUm*j(=&&8;*zMt;V})>WxwM){QaY#UOER0E^$1!4vIe(4511$h(Ws{;?PdsgwZHYK7g8lz<!78z_6YI#bg^SW<B-ap4#0;alFN0L4+_4Do|A5j1G!_5XQn_FyFCEENBd{*+eKBP+MJS$o)mOy9}`}n)SFDHZ&ai(sMKrh}sAnd&IWZT9pgOKZUAljlv?MbyN^|5Up~@QSLeAii#>y%?+6!kjF%{J)~=J;D|gzcG-C~Vp9(Q#bx?tnMPD!U12fn+DIYQAMGZ(!Zl5p;0YNfNSvKe<EbhP5idUrZX~Kk4znH|?TA8Tk+6-H09H|v`OjeZG*h*)&O%2DVH`|@qxofsQSh3smXC5K7++(0tV`l`hgFA3e@-uV)wOj0p$efA)U><edvNxo)bdFXZb0X99kX(RLmlpPIzs;$I-jwc23pb;dRQ2TLk~<t!wLC(R7wX9??#nT*;l*S`~?ez4~&hx+002VSU{MVhz)^Bg5tI#xQvsPk$Ssc$5y_JTF|kU?K3||%ch<Z`(BMQI_W%X|7<EwcBQlF&OLd;=r%$+Mfl>w9vGZykYR<NPbL%Fxtoqg`52s$*_I$#moG}ZBmK{~M&lE{Sp6}L>nc;H5!UIr;XCGazP***){5xj<cf;wDj;955p_<v9ZjL`P$zyq{@55X@7nmD@_4;gi_ALv<~fR^lAbPSbI`(OIUEj$%B<%?l;NwPP^kNHy@PWfiH(Zo(8jO8SZlHMXrJc){6|Ac=QtaM$=Zw$#o<Ve`(QLtL-mBgP|#BNBbLB+ccIjvNRgDtX0)S)Qk9cvJ?IabDjOAd`yDcXVgv*D(rEOlup<XYSsw!8LBf(rSOOwKgb8?%C?G<E3_?l1o?U{kCwv_tbSmq7oYIul#U~|&^HmyWbgt6r(%qcX#n|-01B3|Gb)AyVcGRnjl1i_%oxT_2lP+WXlk~;<d^W5PMyJ&s(iv+@=uPW{vrd0d!mbWVIh{WjC#~>_FcgNf?^p_=4pYtIZds9)JtY!>wq>8cpg_?;Z_z+)>bLOl<N*RpR05Oau@BzuSdWhN!8yG~$Lh3i$7OhQ<40Wgu%*;uOa*UveQH>2FDxL?O&0aM6siV2MNnSSs*Z)M-i2Ee^>-{JXy0ELjLNVwZOK>=3v&+=rZxwf4W#iAuJjs<fz9kMpaMG0HS9ZTM{Y6zfk#Co7=(*Z2uOhN0yL5KU@b36OB`9i|5To9NIampmYT@t?jRjwCw4*}6gFJjFh2jW+6RMrfH0oYT9^OH>U1j3H;^VWIurj1QACLIhGuyiuFhi^lc?V|!3eCVWfCoG4TJea&wJ)utF+!3{!9nNW%>tYJ-8yFswNLSU836uBb3lcnbP|8*<jXl5ae8s5Uin;uJPCj7gD+w<KZv}2h+;6xZ`}VqiDRmMhpuBBi0z*_M@`rN@pQucs4W!2E$&b6y}c@>FdWXW|A{n8DrOCJZjfml<_rJ9cM5PCo$<Ex~$*ei;fY64&o2XrGJ#c&NEi#B6IPh3@^qN$tbP^%3MKE$L+EAqP)>aCvUZRDlw1vFBLc1j4VPkM?73q+tSxLaIn*;-R?Ylsn6JpbJ1*e*C$rbz=kpJLZ6vj$Qd#KK#`%u!93y$iLqt9IR0C#Ln`C53wps_>6YbJ|5HpU<x+HaaeT1B8@7wa*f<~?F%1n-(>ezCWOoe)L)O}6`W_l4;6)q|UzA85&E+_=)`B{G+3dm}*2EX<TdWW5qc*~eXS*&E2*btu94~bZ!r*IxOkv&H<_bHpJ5|J1APhY5UaZ5I9W0mS@G?7$%@S=TqE<A~E~d}gc)f;Yq_y$X;n?!=Tv_Ow#aqRk@$yX<Ez7u2ASe)?FX}_`yaprLpk&u#qIZCr22n;LO?*QWmA0eA7MON;uI}X^cLvIKIdYF@W6)(gt<ZKcIv6F7zJ@g75^q&fVQmV9?T$XLE-R5rV5O^c31OsNC3M<eqoh)rRVcD!XA;_zl0gcL?aekLlIQIc!i>^}wc^~w(b*E(HJflo>C<VGO?lB@jAXTvN#vaFmCAOqTZ|P6d@@$*(p8s`LS?&GiNKmos%+WQorE1Db?EIp;u)<JNj7l`>`K-VdYw+aR^lX5>T6U!>0H0=ZXRQ!nM7t((v?^xCHn07V5Lktv*<BKC%s8ZMl(8T@7B<JzAB|8MkKXn&drXnBN?U8_6lbvX>>?=-5h+8Lf9aevL8|CUO)egvwlqy@nB#{d|B-0aCEXvg1NQe8{iW4)vi~KIm!d@FngGJ@<dcnR8#y^$I{r7>fN>8^9vvCsVR5GtZT7pS<>}mt!9bAB@C#W#GJ*u(S5du!8R?nDnm#co%8$^7SIIBNf(eRv5V$#@zjJd=^L2XCU`6$e6x@`U-zxQ9A;r}!NC>-dcdZ!9yC%DsL#}USrE*Ptjp*d0T0u1!;Fl_weJ2&mdyIYIk@9(c-deX_?OMf%fhg~b8&%wCpL9eW#J0u3%nOHRkc>t9&p(8RLoB9<*|y5+vzooM-HQg5jFY|?{f2AG#Fw8fm&7Z!*f9v^Eg=eYYnpn@Ebu*5V(eQm;w&)sh#i|UaRVT$FRdJloU%Ko4d+}kMS5=aYeBeAOZ@g2_P-w6}U<SKXh2eMcxcoRVniz3K)bTvzMr4Em>rNfRKg*TS_g=<7G^R!A28LO+BtmC#99+MsEHawHFu6m2)Z(hKj35T{e#>;PLp0N`OkBS$OO*{0VSye7?jNRstob%{ACcTddPUu3V6{1+HqSB)NL20RRF5lRy9%91=+c@?bO=i_<tA#1GT~$&g77g-OGeh(w6VD3~D`Mx0T=0U00=kR|{L&8_{-wL$hvs}Op0d!oE0LMj*=o%XYP#}-Es^VtHw;61OqCiRb7^#iI}@VjRro*}{t^_AF+Cc0fXC8a~=q1_l_gKl4g{Mawsm-x2o$qb`fA+IF?K?1u|nm+Vj=_qRL;cH=FWJ1li3fCPi9}uJWF2C2UPh~R_mpwpVTOKp3rZNI{P3(fNy#?978tllESxH#{G>U-iMb1b6x6>yt4%V&(6(=vE7gqCYkm)z<d`o+>#xFoQ!2Nw0)_8>f7^ZW^fo80eSBx`jFYiqz{K>l)$W$~=12Q}-b`7ic)?jUjsE3FNb_b)3xf;e<1HS(=c$>jqE__hnzj}I{;-=oyHI36<qE3@kkzfk$L0{p4ah1yApdZP35u-La8K8!GcRS`NMFXhh?^8ifG}dR7yauxG;f_z>YuZL6#w>_R{{z_5h53U!0xSXH2KEoyK;VL300zi#P*lhGS<7jX(6fDy!4JjE<<9?bPGh=W`cN<G^+l2mr~$|!O1^Orz#)!9Wd&+o?b@Fu`kpmocmHRj*(uftu>OJV{_lV}Zx}jg1_O~8b-e)wI$(k~KqrWi!2A#Tfj9_QCSp|~6XW5Hp@SIQHMoCJK9~USHXF@PU<Mnz9i_YIM&u>t$Fq0@!sxxEsF?8*gQ(Q{<(YTr8w*NQpf4XSam2EBoAA4gn#ukscnfDY*MbY6zJiJCj1KAmQ^W9tpH0bmb(UsND8dqHFGUE5fKD)6pqY2dsKR`KLeu_%cJ(qWTQPU_;N+*Bl1U56?c+UcyyKbKxjtGj2oRsve?FcJ!d+J12?>>NZ~m2z<lzD+mR(T1iqNkzG~uBzaJ`Xyy`$oM?wG)w>1m46Ix12XUA4ZKoG(Mvu^AQ#LcUF`>5<r<dX7JRnQG#hyd#Qqa#;;Ewcwe!i|BQ4(5Y2wf&&z9SDP*2Ub7f0S(B?&ys~0(p5;8X+rGP;sBr<6^1d*MzL!mqhZ@i$Y7_xA&Q9wz%hN6e4jUQ4dqD6~oFH<JC&#}0he{li@gMqNvl8dtF#?LvID$E5k`_!jYWSG^@<T(t^2*%tSuP@0$LE%X8F^*x4dqUPkcR4dv*pi3ggpsc>*7s#Xj=W31f?}LcSP6wvQmF62HQqLw&)v<a2~_en-PMt6GoV91k&YJO0Ov>Tt}0LuC9h@U*b~ER_}?0T);mh?Z}Vq1Lmo<iq<roe>Kd6W)`^FglGSZH}<Q)3cXD%3`8y9IgB5!JupF&*3&s|k_n7X`9Puz+HrUv12|d-Nj4iD;5m4U`xnkLoJ{hy&Z>fX)OH&};Yj6Fy<CbH25`B@ghGu)htK56(O=k?ps)i>8y#zImIl>A!1bl?iVQ;Y9(Yo0lNP|qIhu5-<aq5u9T-%ogmQKQ!MRBov};f+;1esW?&`9^--v_A?NfJ(L|=O7kW2B<nYK1s5Du#aSKWDgylLGOfdi(;pI+?(If*_)r6#Nkx4uG_kJG4WgU!WSQ1uu(9jS|`BSY6&>cov(h43u@+E<V3Zc~LJD!<hP_Gzw#EoE8KzY&y2viqV@H|?m8{K-Y1wsicxQFpUuacynoLhh?O5%_hQ($^hbza;z1_wK?I-|*mq;KL4OVb-tqJuW~C5)i+&hlNuDJ9IUQ{z+3EX*n|a`+7qahc%x&ABh;lUzRKMM_$me6WzM$JK#&8#pa(mT_3GygpRs%U5FqQ_P&OWMEcYGwexVgR>!y_O*3O*UlgpQr~k7+`n2#Rr)4%lRQL3qY@#{PbB7`BY!bqT9*?>zFp+}8F~XF^LUq&NQ&*JDh{W@hQ>U}JNcb85D~EqcM%R3*h)6B-xI|On65v>}2~4TppS(*MORmIAKU+M7>qE^3{}}Y{PMWq@3X7S*@&aB-7R&(8v=73WI`)j7^&|PP{%HXc2<k|bO$lc5CsNQx#$S11!AbdBQy*gEcs9nuh&-Ax<=8S@I-nJQ4B=L3@@42E(l7MMNim*XAWXA~)Ae@BLyjUhn!i=v*;_!3$e>JCw4{=z{nFdiUb&H?<|zgb#Sj?~j26XFO2q@%Av-eOnoz`HnLN9d#i*VdeHe5rfGO#sfzlx<X>7U``*G!jhNj}LX6Ygmc4_4ha5TRaOmG8`5+LE5v!wY<X&>?GTgcbd6QKr%LI7YJ2FQW*<lbK@0?z^p^>yh7!8#ufWnVbQ(z_45kRAqaqqU~8e!B&aOF|99)q1r}P=pBCDS4?xmDVC$&EYH{`yMT5#S1#+JakIp79-%tL72EoI<#ANL@82wQU!g&BSzsPDE<`$q5rZHq;@4lVX9!P_C#?TW7^k}=y-gH>hh?BmoRrh_BZ&PSxP|#m0(cnh&FSbYcEcvaWm9*VwyvK^DxhcoqK31XfD0$)9?CfUgZ_|E4)mg5-ve1O#Ao(wc^w+YZfUTPZ4ZT_~eb?EYBUsCZ_GQa*}f_7jyg~9DoHoC1)!wx-~U}fU1g_w6@eK4a&+0bE+j`Y#xf3lpB5_w4`QMG?uTuB4Xg(#)@FD^@dLtJFe`Z2@+D%WQZ6<;!?Q!sThbp(sLZgTakY0nkJaWZU~NUs)1hPR(rB_q2S+uQWfq+x&No<LJ^T%bm4Q{@|N|$D2~K*Z(A2NJW@cEh{RQlQ&|5jki9F^!xIHNP)^Do^|-EYj{=ZR^D4_2n$!g4z|w|?&$VJ#ptFH>uqzuKGXJCHXMqEC|0+sdT5$6e%SXwNw7mv)GAEDl>%W#~>ttv2TduB!oz9I$-%vOcVe{sDG5khDwbkQDQijmc#*nm9>KsnKR4YW1d39#>(F}Y=r*^BX10vE9rpsx}lZ@B=7X#DYC($v_wZ-vOD`reHUFE?imP*vRS<&1nF6|EG9ur@GfvlW*N*`cfA6t@MhNU!8{9Twib*IYWPX`5OVy^-yj73e+kFUZC9QZzf-0&jW6_Rk~6Vv#De$I>tyb(SbjHQMJQEJ;2(X5pQD+<c!KSdVqya&6N@$@MsMOR|@4ym4~Oq@WbMGuP&3f22I;d&gn1v<YSHLaeB2Gn`0AINRt4DxA6*#=oD=Da4PW|}o(0ieZOGC+wASBpk&A$ftDnm^soZQJ+x#vA{>Wmd;0fB&+Z1_MSt$t=9PQ0;r-3trS)Wd{t3<9N+Ccu}Vr*m0~}5BmYDK$I@uUo|5^bak~u$hu4sN+`i+Y+D86mnU`jnP<;EtEzH1+$I&fP!buQ>GYIQ5fp#YjHq3;D|$+tb#w3%O;zgBDbkH6qTv5Uw9Q3@g{Thvr#Ut0uFsnZFbO#w9|XoMx1sIm^|X!#Ax_~4bnN5=5Z9ukpKr*=l;q=hWrXbhtmr0#Po$k2xCmzBK7#kgru%O3KvraUJPrhRKE(YikuRvxS6WBID}Dk(-i@a)3$&sjBS@rq+Lmu^e3hYwU1*9LPkC<m$gaY?Dup)bv){3qVMhA}7*xDE6<g66GGb1=m#)YXmBTJMLpO43hP-m_B|;Q)n6^1eEuQ0sGD7!KnCPI$NefI=3FsvED}*r-{5N>gsExwuaZ8?x5Abl|hGn(av258Rj-~PG6fE4Os8(mCPYR?rBR&P{+Ny$IoOSK@5SC*bNi>EwIQ9r3DFt!Cr$u!lF4GcQEln5hMOF}+?J1V6{}7H<PGAL<$Nst>HV@+%qqyDR-<O!35&gUgc``_-U_4Hd?3C{pu?t!B!E{hYqkN4_>@XI)kaIxHNy`GnwWM>j3dr>m#o{WOkTW3>p8!1gvLXV2w8{_rg{|m`&32-?mUMP#I3lnyL>Hn~aAYOIyUIH3DGT+kCDA#^%AJF+Y_i?W0o~x^<zP$2v!hJdTe4=(^U^_J84-BUOR9SE(@R!N^Hw{rG$Q9ZXY~ef1wje9K($?0Gy80G#YZN+#RBO&b4FIOs8OPCAZyU4brAB4#ej=$?VS5h$&|3s8hK5Sfi$hvhEteYdN<h|p4pscSy*uDm9RUtx0PUEU)^RG`Rzgx(QSl>6mJ1btfrxnPYXZjG@~2rmuhmXEhK3ihYh3xAS8(pkMiD@@8e7a>B@>14Ik;|pRjR9A#Wzjtp!s1MX2P|pn*f#SnO4m{Y)2WA<Qeu@pK>UaY^OOx+fwRY_08!Sv>%{Vm8*QfY$6-GF&9{>E?fB>zN~^w6KR<0&K=O>hy9Ct$9t!Reda72`elW+^3<sfc%vWaLB?lKoi)Y3J}(t_1ks_ipE8%1nBIGTPo6Cc$!P221W6%$S@P`PtNj^H%#&;K1q9G;YUDY839(3WwXbunHf9*WRpNwFg24`jEP{q$f2#_oo6ERq`cg3Kr(!poQhW)feY)d!Y4P2!_^Jp@U!IjqaR6C#0rwpGorm8v-5+^ZmARLmXSbM%a2j5P*rhKdT)D<n%B+Ns1i<w=sf0({)!qlPgarpN&D9N3Jys~UanZ=opYnm4TEEgPXs0W(O6W)OSXY)<R6F#q<>VcwYsO$7sPkn;P>VGH@dSUKu;)EG`X*&j2IkCP*^G1j4$|CPw{IVos>lhMgXNTl*BHk+4!!?+JiXAXqgR4P_2!4;!XzzKJ-iB-lxsSAE!ie+JxmgiIc&b$=;d}r;YxywLF75Ibf1#m*6|zTHnFiq!*k05(NTVOWs>q6d0zte;2{Y_v{<mM}y=}1#+0$bbUd75rofjhV)4Z9N?@ZDFqYStj4nQ4G7Sl#T%wfLf?URPzj+4^fnzX@o9*6kQ1`ul0pepxU-o;mMYJsx=dMvtpE~LL1f@WP+C!Ko~Aqh!KI@0PCRQr%jSr<c@Q83W@#VDuwI%J3OQ-6op?8h&O1~54nPonahjfuK1oQ<V?#CzeV`+jMk)2Xk<y?st0eT*t!#=ptyhyG2z=>U&mDJ0m2;`?0VdXpsYpVYvyxL>C<rPYWP5r$lDyOccQFPUF_urKb{Wj6I@e@Xb`^&hFDjO<lh>WH?3R)nbgFxcvy!Yc=_58N;8m`6Y@&=Qr@=|8#x?1Dz;FIK$}U$xee2Rg2Ny+_&t>z-7-Rycl{JuDI(mGy3T;t$CIv&z4Ua1m9x;f2VG)N5zTJt;y~+!cbreNf*C$eUw2ZoPVV~Nr(VlPncLm=yxypqA{WF!bl71*5mye=E&eBH)CB%fDfBQDbLUU2(d5EsJEVh`x-Q>=^_gSDAk*yy99DD<wztJfA-y}g*f1O}$7)|Zw0wkPP%Qh$M+IntGa--Xi@V+3MbubtFINm+xXi9Lic`{3hJ4)2PImFd<1D`dA!4P6hx4#w%RZR}7wr=o{jcjH?^)UGukBggbU*QdimDMx$(;!aWI|J>)H&)Qcxj!+XZ^+LQaM4kDiMK8rFOvk^F=>zO0c@l)AZWPZ7W6^$V$*({R^)&Lyp}uKg^p#n^+ti%<Tud;SCQjtQ6qBat?8T4jYoY=X(fB;IYs4{djPkUur<#uBFM1YKi}fKx|;gMg_|j$+fV@Q?YDLc+wK2>dFD!iOEx@XAQn$g#~N+VOmz0bh*}`Y8M6a_9tPI^w^1Q*!<5G`ov**GO(Bu(%6rMG8ebpIoer5IbMQQJ_uvy9a)UxK0tax)J#7m(fp{RR?c$9n0aQr+-15lbx6AaxvYGZtm16${0rX#>olVS}5~0vjJ`?~nwFEt|9n)gx#Sp}+UCdm~+5GCrzS&0y^wo){@q0G>N!NSPcglDI3<E4QyB5ARsl_G+oY4r7Oh72=)`7OF);k}hK0vJCG`i}y=k*#3s1{I@f%NvYeKg6~m=tU?C{kDsCJQ)pJiq*@^bSx|gFzvG8j_L1Bc6)S854JB(&HEX-7mS?47Kw<A&0nSO8_7&4a!WLGmcSbE1xckAT?Pk6&9#fl``%BnPtY053>w8Lw7UQ<9V>R$P#z~2_HcL8juO6-<%1n>#?+Wa`$4UuyG@+(s+&Z@xux^<o1xI`Xf~}ZQ5OtPt4rweXExmk16b=5$?hLrtdTzlY7_{iyT>hRHOBLqmSP5`UeP+-+%t|=J5tDqOTD<9=K?&e2f~}@Qwgk*$Sp%jeA+|AthRjFq#zP4*A#h7FjcFN^4fz<R-gGaV=E~Wbp{<L-ib;86%$9l*J)wy`Seav_RCm8bq8O1vnuRqzMuns{R0HQTQ#v8eRUY39<xJP_J|55$;F}1hp<{uJ5$aA6iRK+x^f1e1x^a3iU4FM?wGOs(M98=v}pD89a&t)RSwrAXRuQAc(aIJ2HTXfF+=bGbeI)gkY{Bg<O!_&Jm)n=;ToHZkfF=2Ns;>UoV(NePS^cf%#vs+6Qhs(|LcIT<5PJ&lF7n7`~enxlj`UjlhDg{|iRk;V)3tIKK-gMGEY^qGG7?T_O3I&2U?0T;gVgoyBs~+(Oy~jL}j;YIl0&0FL4dqA`SEi1tj4D!e*XTVvxaCn8ArAzN5OgSJ5i6QJVV2g+=$opz)-T3n^%TD-9)9cq;%I*ZGO+ej)8dlU%Pl~--6MS7^wvNpLx1PpUW!`+(<FB%H*TX~#v-`T-k5PDqFSc1++;cFE(5n<T*Y*NtrBL%vY_4G})Jez+{^p2T+3W^7<eYWBzYj#b@VY`*j6C{&4e|FHc(wp4D=qj?|#BylJ(KOMjFF4faf(i!{udYJu<_<@dg+HMWwZv~2Ka~Tl`*PV_(zQ+<RJ7Kuo@X9gLsal|nQt7M4zUi3Gqg0QS=Vo|(m+e-Jt|Q>>Z{L3XE*O~CLM|9Jqr>hqS!8EIl|2qT~A88oi&IVd2NI7WoQWx-yn+|0aH<Uf(a;;;X$WV?jMLS9X7a_O2=mb-*WqA4+YTocz7^LEJw8{L$tFLg45Au%Gws!Y(<4_tKNU`4JmCN683Sjr8yEjj%DDfVk8hkEw{N$mNt2y1Bb#k-`YApa?LP?tIpCTdO0`KN&w^D9bT1ohqJV-Ib@%7iFx#bdt^Q^{z~fE5@6mxv(AJijr+FGu3H%cjM=d=J;22Z>W<3AM2<Nsn4uroXN>EV98;KPK8RwBTg3dGNi^iEpA1!Q<e2m|g`SBpl{qnApom`mviF;o?kw*=JuCtzYaF4qxnd+uUC?eEsCoV?vRuBmqicVhL5Pa+!=$W@mr*)2GyKWRGS!4mxjTWc<b{8Qm*xYeAz3MTfdSK8(HKj+mLuOtykpH4)oJ|07*0LK3`t@vRkMnoO{R1J&;;&lP6>v@Q3;k3n0L>`ME{HoVM=B~SYQ4>a^1U7pc$~w#%^++kF4ivjBeTJt}h98PNy#w4XR+Fr|}7xao7+<d<!I6&<61+Hzs%$xZC*jnC??-8?uy<nRZc>@*}K-pceqbl1cuOF{jAECJC*#BQw+W$K7&!C{Eaa6-SO4;37Q}bojc6R?x^0b>(y$SI&*(KHw7~<1G5?KE2r58j!{b0EAXxw;0$+Fl2b$#-NpV+leXfkZ>>M!r*vANs|0z;_Ek%YCiBiIWXvjuHh6%7$VmW4(keQqsj1EW{_JFkm#G1VX-ibGmpcFz4#VF;rulP@v`G;ers&5!|c%5Jr@}7EhO<>GJ5F;u3-K*ve267L<tA3#GwvC02o#XR&hap5TeoXdx+(P;DhC@Cb7vmD&14CvO2>N#)m8#j(lP;D{YRC%Mr`fas^8XinVN3=bazBsPLQ^Pan2OHEZ9}%L*>QLww>Prnz!fU4S~(O+itX7u=OPLKQf#1=z$zwlnb6S1LVb<0qE|Ta_5uk<^v*BH?T^@jT((wuq-saMp7ZCK~dmIV-=`v+I*!fMpk*f8w4YE8$=Xs?W%53chiU`{FXQb{KHiYwloiQ#!}lj<i%V&YZQ7>oRw#JXxIfZ5m@-EzNPh^u|1Pi~*d-y!2F*7Mt0|zmd#`>zKtS<ouuS9We-~+45E)prPZVAJsV*bdb0;ipn^uT|a%;A7)^TaAmd^GopRyF!hKT3U7LX5^Gppaqe5gg;6Up8YiiVC=j6NxV=Ta<eE-yvvBG;;`zsM;pUZ1Q5t2C_TrS+ihYt$x)ZxGbFCa#P(rpGvheXD+A$kv?8a%3BMe)hIXK9zS8y_!aVp)sLdIz&(KYKi>jYdyD6*^p(Cg99DPIf<rjZs;&mn88gQrJuL0Z3u|6Bb0wOW=Tl5>ys29Wb!1C%)0rsR70o2%p}7JY9FTsSVE8wLC?LewDNo|pi-p@0YEPwLZQ4{J=PM~HAB+B!@V;SnsejlsF++sRj=$}T^`Q`}^p;`G2)OQG!=W6a^#TP{EpoJp-E$dr^436+BiK_=;Fxkg)>4~S5SWQQ?~NLH$gOOmH9vKyGK&=q90k|qhUqEjy>VKA5xS?(+J40##F<>7cZ8eUZfMlK6<DHh8!13`xu_Zf%m+vjf9VtQ~^593u<#$C_#kB!S;?K3ctbFl~Hsg>ih4;9i%%{mQevYj4J-JE)JQj^G*)6cY}ZUBH^%6GrG9bD!V*O#7uRmJ-#Po@nVQ<$VV9X-kw`lkyhAt8MQsJcZxa-NQp!E$I;gk1vwHHS!g0+h)_6P2aivlH2x{^`8zQ4NY)Z3qQ;tAKhbLCejOVTy@wahTG8bWYo7@ukuZ;gK!Squ^FV)KlkZGX|;8jl8vli&@liEc;~r>L#t+0&<IxS|SuISs=^^c5MHzuM4KpTwp_S`6d_Az}Hg}l^ps1_EhoeSqDC3yb1JT=d<#BWm~qIfHEK<mTd7Qa?#JN_(yll9%>@+_bqQrxY=%7=LI~0idt24Pz+?q+sf^KsTx^zp9DRPfp;UiDc}!V%{<NZ4V#T5R~l_LmP`wX4n@3?bvvrfWxB~l?b>2ax}5aBsp`z|5Sm+Sw|#5EJ8|X4W=yM#Evuli0GE=HNKW3M^_{}>>AR5I?25o!<MMO2t?Zw_;jquGgSv9PIS^J3l#Ii)RjCNhyqATJUYD6}3q$B{dXAz|Ic;+TTbU(-(-A2F{#|im^rraGztS}}uaw>(rB#dDVT>F-&KV+XwBM2b**NeU5eN_`c-y0K)5HGVz6;T;aFQ(Fw6dNG^`a)-=qn^vT3F9aKom(DLk#&W>fla)u;Z@DL_>kDeamoO)x~lA4Pi<lxe1#&!c`UL<A-U*O_zt1VTKUA@Fbip+?cZElu#<~b>c{ZCI{`1yXgd?kQR6+D%VtZ4Y4m@1CH$64f(K4VOud4nk9XE=2uf_<}i_WJ`<X>tj`;fMLVDo63nUuZE}6~cR<PO3<m#{0KsW69`}}Kz~l0*Ve_rD<>;Jo0<n%XP~4n(8i&WC0l0U1)EJNzyav~vf)`;4WPS@PuDq-B=_+rvAmYpLj}M~TXM$9@EcD2{Cm7gycEaWNLv=krZ4Sd4v7o}LLA?D2br3kQ9G_$uxVGyIYbea=9ihkw!;c)L0!>Ztni9$!y!WIa2)+r9e7qEBq#?ef5&PO@p>b=3(MJ^b41sh@fd|cmR?Ty;ERvc)A02N_Is^1ZWdcx>0fmn=h8aUsU$a;7mui0oa^q^}@3;kEddFiCcY<KJtpuzmwR*0anBtaTp^qU#F<TDSQtTaw0)Oy=8I_~3;YoIV)R{Qov!ebP9B-yLV4CENuM}Jr<{x^sm16SXneo>3Kt@Z=wv`L8WN@;~B~PzAt)pa#(1EFNn3qqvb?hy|&%Nt*I!#jBBY6!WKXP{@^iIrKivsmU_~Xi)H32-Oe4jUd)wJp3k@lWQ6$=qkSl_Umoz{3frN>#nx*QBcxcpxjmc#JK+YywTA3<!O!D~90@qXYJ2zV-p*0}6l!p>O+uH6fQ;0KuWi`oFEIE>g8-SefyO4wo~`-{_WnTIJLjS=Mwi@(`{GR)Ys4LFSK;iMPt6tf8+)!GC-fv{f?+juq=O|TvU&x<{3ZN0}1<RD%9_&81@+DASh0(I#XaITC>ctx{y%Nb<*J$K$oHHcVY9d{mRi=g|vKEXt=;*0|OBV`O8)z9RYN0XPN0_;K^e(z*=#|8|$pNIR&-96Aw4r^rC$QuD+(QlfXiid~8{cNtlcJn}On-KqrZ-PoAw6&RNO$2R|W2*{>68E0(5F2~?jY9tD5orgRP}O*i+1jwOSQeE`tW#q!lY>ze^1Pv#O(42fo#ZS%Ht`e-%x6pi><#0`J>I)A>So1Zx7-j^-K23^O?;F&)mdj4o4GZ+4A)R(eX;b;_{FgtE4}$O;Dbz(h!2?4COAeroJ}M6^JnOtW-|^lpvW*8CQ>s{QzAzv-0_OdkES4PQ_rJ7YH8d+i<tWZCXDXMvaSSldp~VFY@1O^5^sn-^bq2KJ8s+(r!qeJ5I{)ZPE3rRhzxa&@unKxbLM#y(mXA0AVWyoR`_&HUr}Qk3%F0&-2X_28()u?fKYycH}n2qaK$}93=YAB+Yb}y?c@7_7|PQHsBr}+4!rad*Nwpv9iB&h2PvGE%0p#e!<M^#x%R4oz*qd`lOIavj4U4<)OZm|m9wL=<g~1>4y>DDBJAqhhz^E=^BbqJ@?y-_o^S1>>55&ULa<!H(GSTD$+%K<$(VRlc*5@6m6r!K>o>$N@w8bX!lV)HP4@5}&<YA|#0Wf(_p(>Snf8Y_Is#4kN}n&JoKwXuF6DGYHK9`u@dxNVo;VxEbA?`$vr~NLaedbS;<Vg-0Q{=AH?xwZTeoSVElo-i1HL9U9iUZT-3W+HikR*GTT}!=k8O<VV3%ru8go@WHyZr{$^d&jHg?0Ga}d1RHA5W5$?>$HoI=iDDd_GI`A&BhgPVQYEDDw=;T@0^JR~cH<vlzmON_HPtI6(j5D`u)0+?5an-;?G(Q!gpGO)4TTWOphYjR|G^fvdwrx$$?aOPM_%r88;@LbZtXf(@gydSXeY<moqnjN8~HhC8qAfSjQKRmgC@7gv!sLVkcIvVM|Z$2*hg#l=l`qqB8S)BH^^3pX;H%mB;X&M6z=nWsMbYtyWSnU;h>#z!2pCpn+^pd|R@oJ?Jos3~`9~RKtDFrZ$J%hut!61>6&6)QO9K0#}knSz4gsS6KD^_Y+7;r5^s6bM9eD6tz_lHQ}c$^UYxy1eziix?gyf7Kf4|kRAz`jL?*yMAM?ZR{E$~_(4^lMs1fX|*vH9>;06`Yvmu^{5!rTc{wTRLDo`zbi+R8wQAIZwW4=vs)w9UGYINgpzIvJaTq%_K{Ii38Ay0*PzCeC*?@sTe7}|JnJKWYdhS+zgnc`CWgwMlDH;J4ie(G4Zy^q{fOF$x5VZX!YKWw%r;2rEjy#gLf=`6=Adwy~+?y;Y`wic6i@3)U{6=(;HbYs`t!y*FZNm$L-B$4yO_$KO~a(0x*<fYhyg}8Rr*@`aRxkh-6!d#625Co{u|;Xb#92CF$Qt+`rJ!nH*$zv*V~Xp+}{ZUA{Rn;49TUD@>vO$5A<g8V5?>yI6QN5jmpvT&X~b34NiedNG8Y64lheng*qw+d{Y^#ENt%`3G7-+<rM29t4pTNlsh34?iap3w=hprh|O>wO)}u83f0MJyBy}d;r-EBJRwCL8`T(`xw=aq?OlS*bvU5v2KnGgW^VL@T4hrq3<zrs3^A|Ew~k26=|cnnhWYJZ+fSPE0l*>v-r7ZI)66~b9=!~G4uT%q-a6cAoT5c61umrV2DuFFivvnFYKKr9Y&WYpUy1xw;M8I3Be_Q?mGeH7?&v?6J$sXKyZTD$3I!WXo37$-+)UngQU>yL@=BGEVAP%^Guue`7omnS?V-7iX~XY0Av>3PrT+LVE{ip1WI+kITrE?nX7w+6_P2d0dR<5ZsJ@8G${i^ZUP{k)@fF+Rw&KAer%_^l^Mjwxk(*<S@Ox`wE_w4xx>)MKK0h88jJah&)aUezT*R|iil<3^e@zTgXxo;6l!i3D*co+q*e9WntDJ^8h6tzS7LTH()E0@B8^|MPcnWm+d^F`g~KH?^d150htwCjjrr${h|fbfwh`kItqNucljzu~wry3D6fgtsGHu|S3%d>#l-lAT=UgnUhwx-PUoet1Z9&DFhB<r56@GA`KSuIpf@>;Wp@tF^1jT80Vy{a&5YuGLfs1ADnK=rUpOoTpMGW@APDfnzAY$c^Q+^Bi_*nb*A!4c-cjQ0>>!dK@%i$p5tY)rnct$2JW{`B2U0I@5{1b3{JWBoEAieN(U*A*Y52F5WHbY(wJRV6oNP93y5H2OU=B8W2&y)=1MfNF_#{sG3>{dRqMRas9Ay+3PxDODIJ&#8yHwY04F6}IY_3PF@#X0v0dW>&%aRKD#P^7w`AO#^Up93UXYzAVnge!N#O3*4!J3CKRd!Ef08=@#h7;4(uQSWUdKSzPfqM3zX*`X9@gUmKkHAq%hy1y^}ogDV$tY-2Om3UTMy)2uP`=R~*=<;{ay~`387mgr0jYoccBvZX3z+kmme2dINBd0~;@;TtqP4lX^x0EsLbdU{?(H(aTbm7l~%l}h}t<_avXCi6j(VDv2`hV_ixgJyAO2|4dTCXWZySTHv^V3_zK*TnVKk2=WHQa{(z7fgph=e|2DFkf*iGCiE#(h;8jh}*47Ar8EIH^2WTY~X^kpyt|+-a-gc=xRF0^x=mKDs3l93r^h@zgAGEm=-Yk{|v-1HCNbXD0eJ*WseW!0uzq#3K(5RXu#`o?F;C3<EqO>`FL1-Np4dFajy(+7+iN;UopLb01>hF9qciZ;w!SQ6AX`On`p`O(p=b8#y<3yJNj{of7Kv#lwlt&<!H4_45p;eNWo!KbBrldF5*P^k#DGf-B@8^(I)hZZgNk$5PL-5NBj61-%l(s|$W8!M9{7#BNdD?;pkt2HJecE0iE1P)L)Uq9d#`kwJZ97-EPmP-&RN_-r)74ly15;-wz#H)Cesau)Ubvp*ogP)lppV#bBL3`hdrX<59B@Oew}R;2JO)-2UU*oAc0gLPU-*th-$%0r2aX^2}OT8#(VF>giG1OyOhB#!!rwkeejb2iz-#X)gsBu{v)D=ekGZyvJD9fcWem1;=AgZG&Z3s!o7QNgU~bE7MWX2LV7OH^*V6A#+9S$9<!?rSo^{|#t}kpa^)9MC7ep=E>KsUc?FA?MS!_%<a%{bcu&b7Fe^DLAbacKJL4%s-7}0B<?@QH^t{Q=hDgd|IXxRA4(vgl&}wwZ>OFOlW|`VtDdwqE#%kz*kQcE;l00Vu1YsGIamQvZ4`qBpO<D>n`+>vLv^-d7oxE2JieZwR0wJebcfR?Tt3m;!mjX1gv03M+lC9pGIkebZmKwC{-pMRovlI17j~wvZE&+pC-8MHbcdmH(xmMlRkGD%S46H{vFfOw{gSXJ)&3a-mbk10^N>P;~>Tw9`5Uu3#BjphbO=^0X4;Ns#adlfRs3w6=~Fm4p&{nxNVmr{Cu}kZU3=1LBKy$j4hy%I3=uxjVm2)@e<kIIX}7x=A99!RL!S_nN&}SzboxFPXfPgVW3c6NR`VnDt~qt5*d1X7VrEUi>hy2r>1(OzvxeKlzAfv)?g8Rml<-xLi&>uLO?}NVKbt=(OXTjrR2>`$FSr2$yU;C__Yp9)%BmGN8-3uUL|#q+o5KpfW(cPdCwxz__TY3I{9BN^eG)i+$}(|;aUo?GP9Lma|5CRugPn#gZ|ZPiAf5GW!?!J7&(L0yC_2dSVC`-zm@=z-n+$u)o9*h@@ep#sv5#l2t?*QIWr}&nXcKLHFL@=d(9eTb)W!P;d2q`09w9$&ytC^4M5E75{JW(Vs8$b8F@nUKh^~6R#gR>uu8T%f1Je)n|`7fC|Ma!{(`az60)C{tD~qECvl}Vn%D(qc;9A@FNYtFK6pGt*nBup+B?K5j7s_@<8Ry$r102`OEMAI-dGSPAwLi5Q-Mh=DS#kE*U@ONzT<p_MRtPNkQU&|YqFO4dq!hM9$N!x6p@KAV=J9WZ{G)Hw!;nG={i;(zB~EZ;_(R6fr+jvWu+}602Tq2Mi<Mf>SloxMkRTfdp+yoZZsRLeMZ0`@<tG)rg&eiVJ1b~^h(Z#EoQ?4UX!XbY`5Vy!0Swt4ckTO>kmsZjy0C)FsmLDJtl$NK7^`~h1p_5#LaqF$aN|GbD?$W>CiAcReBQ;I&ejiwK5@Bqwvhm`Hq2?+hj^oMHr{-HjFsKPxxV}G}{1~Mp-h}K-O)U^G>i!@^4M~PZEE$rgG!A{Oie7Qq56+Ucp?|O5ReAzD<D%+}gXQC(?4r5rMmJsNp_dGHOKhkkHA;mRYdfS2CCemGXcW<w;_i;}G&iUQIp;Yryv77fQ_myVjNuF<GQbEu9ViiUiVirD4l5x~NP(^5KnwzvE+JA~A3^Khl4MWUU*8InXRwU|v+PPr>ipYy`>Ci#)c3CR45na5<xL(R8w)ukvB~nT8s0+Ji{SP+203T2wM|&x2K>oe{A$>j3#)4IHBZ-w_05qdKw4|CH|b*KF{&5D)}H>@Ww&@YGjtA20Og3aHi=I{T3We-$F2I=`aTOsucT9Zlo;IY0KjZPD!uvh(d$MF;(7r*&hOEcS{Hk%S3X9CoWv@kk;WL<_YucNB^M5?qix-FjU*jE)i{<27V4+L*|v2l>);3H+5ARI|w_piJ{Mp%`l@g~`d+Eg^=t7L<i8hR}|hEtE<N1qoC0?y*B*8H)0WxE`j;-8M-JSjYO9ho!}=%T_4{%JIEGQ9RzACPdj$M%yM&WoH#WB7G8*K>5VRsqM^YSK=z6G}?Bi3c|fLRB0b(6|8Y1FB-890P3;V99MhdHj<MAhL6nHDPK5d`z7bWl521j-KFX~b#ycS#E`NHd}H+_NK46wJpXh+?++E%5|Te#LMmcPfOkcONH=&h2sEuM9!iTpFQ<SuGjT6~VvE?1NCfD4JSlgvlh{^DHX&9<AJi^j`Ac4{PEk*9HQv(Ti<BEeu*?r*%hKJ5ospSAk;<omaEU~8!rZ8rzL#V5J)^l02nFApg6gA)P8{UYLX!5+PT-|982CteV+WK)`5Z>vZtjS(Cgu-kT@f!$PO*^}l>c9Z$9Cs3K(aRqaNOd%`EF`Cxi<ZF!xLp7EP6D$`32dH|5{@D4&`QXhx<rob{fTYwW&m(o4%=8)6k~ko3b5VKo}n#q?CsLnXE5`5{vvL!x;-+%v5EMRoiKUBmo~6nDR6<bz!hkt8l1QF(FwCAmJ>55a<lRy=>@9I6r}O!a*6<UzQuQo+E0Touo){9$QdzCfdV|&>ZZ~xJw<HnPX&DoxI%*V|oXB7@>a~AK#6nsItc-CR1}UE`|l<gu?O)ffXfM`DG{=M6OH_9em<t0bsZdW1<mw`UselLHwt^;hCK#Qj&{;AnVf3FlX|f-;K$wWG>4$pRydNmjTXD&v#;d<9Nm))*)HSs1dTlh=7RvHsqdB7$fW68u<HTpiqc$y-(rdVJ0%!f`YF9YQZR$9XK+Q7Viq%yKM5j#kzH(f&kMK=S6&<3;vN-n#+7I2l7ym8E5I;uR^&#@Vk;y_^oRD1f>OrK+}6%<S6DB+8s8Qj3Is27t%xsS_q2kO{)9er<7FH-A`OJ^QK(f<XZ<lTSTMjb1P%TqjHqYc@h4@t4&1!%*syRbi{=enFs>%?4}`6*8|Cp&c^sW(G4UHJD4KrQ-%$0QJP(%l**ojx^1Kar}m}B1Vm2H5Y3UaAref$`%^mbB4$gxHozM$5nH3+#6T~Fgo(u_Oa-Tow@;0@w-zTSe*rX>`7=du{6;O~w`f-@dL)+5Je5c6Pk72O<nKsudrq3)tK8r5de$Fugs9X($|N@XefNH;*HAXIE7t_<Bn_P_qxxE!<oMyD;a?!<hU?7e$;~DPSP^;O#V%Z2k;U$l$suq`dlr0M2c$0kEM8$04hQToZ7k+lXPc34{uQoPmzs$Pj?xOW#ZA%{LXGSJF>42-Pi;8jpmh#W5jgrr#s7;M#mIxt(sH~D+5OTF#gq7m>~Esu5PLFV=nx&bDNxUof{}2>p~60@u9lfUvx?~h{aDtr5}B*u<q1yM(lu#{Hep;hk%01<<enhWDHsAjarCHc*)*WwD%6~R5T(V;_5$s|)WsQWgoTYID;P68!^|c}Tm`T%_cze-iay7AF3IF)?w78li3!<EBw(d>L$J^i!?70P0l-m-TNDz0i6SSrI$jVFPPiM?NG@twa&!1!;VI!j?J53DX#!VNn*XD75D)<%oMjRsuG)-u;$#N&r47nIw9DH3>^Us+dkxG>nK*;=Z=MQ_Cd08mc$>00hm^nmn}jk<G69bwj8;xx3lQkt;RQIhyd=|qB}ZQXzIjzNmVmH@kZYu57zA=A&)X=rC8!9gRjev|MxAK;cAnpu#j$8#o)jsp+{Fk#r`5X&@8JxO@=envM^5WEo$8en>z^2m$@sUfoV0$^NmhTFP8i^(L0{_Z5f`<1)(k2v>Lw+27ldl1U9ll+?&KU!?iOew<O-B9K#TOVsJI#FQ`t$CMJ3OYh$+Tq{hASo{%~itT`#gN+|#$$9(V%o4D3@X9bS)@&dXLGz4BI20m)t={ws(RIa^DL*lzXEWTYM#M%ApuHT%Yf4rMSg=Nasq(FKz$G7Toj?Rkm?icW!8UHeAuIUnJ_StzV`pqzAsW{nnt(b9WU;j{;V1>_oj7;&geDp=-KiJ5U2o{4=YD=xbQvOc-Nl&W0k5{|14N3;K+fj|tIKxzbq6q-vMO1bUv01&?=iFs12H!#6oq#kd*Fe@CNVXrn-@I;L++)Rv_v?3<Y=z52sQ)PcA!m(WMD1c{G`h+mo5uc|PTVzkC1(ZkRLzXt8S$)<3cWnmX?M9PkgA-WYCE!^gE(ppvi7wBufiy2<4w@|oUv?a^c~B8T$rLI?0@b%?4jeDST5r*zqKKxAiN9e#PJPM2V)Ffg0saUJ_hZ<jbOWmu8JBfJ3_W_LB7)cIZfn1fG^Gnp106adM02CfYPb^V;uk>ttpC|M;=hw1vu-V8RW?wZjN`Y;TF52qE!{HJk+9VWgo}O;34@Z>*d3I++>;DyJ2g)iFs%Zba@^Ol=-_5kfpQK}uE3#v^<W)$_(C`Jte}E`)vPmKmMMM!BTOiWyHV(kM*#qx?+MvAtNWrol{OjsIkWA}$tl9wx`EYknL&o3r(4B3t1dZ7_kpl3qN28}DZdo6o)vN_r|s*rY+#zCgU94pJ^}kW<5BYpDwOBO%(6N6dIm;9Ie`)gwhx&@1!?k*J_+WmFe-X<Xv?>a#S$NxWgOnA3LR<zL1NSp07$yy185;Fu3ub4RoD+8Eou@HItKJaD&yez%)SE49vb$oHEq{S+^#mPR~rswj$ZAl=AQuQBEu#M@Q4=40GiIbMjl!frJ;^5jT~-lJ)y1ygpaMpR0N7n7#$<BurhPf-Fw{Dc$Y*Qb?58tif+r{4o(gv7hu0L1tF<&jnN;GdB3h+qw=pkTYMgnUpYc9<3yX!wn#;Umi}oFk5xR9nzE0a!HF7f6C7)Tki!eB3|OGa@Iv;W#L)1MfHD1ZTEhv&5=&#LzlSRT-7PdSwO+Gj&#8e@g9K$?f%-wpZbNMDKF**0V^S;n-F-r42odTwi-R>8363W1A<`J~y_Jhc=m~sDQGEm@AJr)c>z>FiYkTLsnn|(9C@!mXe@-@*{Kls;pT|s)xM5|EI>O#@pzw)|4oPS{+sznd3(cY&`Ee>fphXC{k=mKJw+a@YA6Z0Uh8wUsg<4ieIYH#LyCg@Xxr7%*nC*pb&cL$?G^E_!54WRzEajXTo%-wbbqRk`x}sUGF=s$`&nsTvQ1Ki^q-YxR>uit6I%r``{AcZ424{31>maHgRCjI|rK5wB$+M6DAq_;)2>a^B^xX<bj#Fk0tXH%1>;)Vp6u?Aqhr+{h1vHkKE!`WXTx6B)od_N$G!%ipWyeoH{>%Wc0)g>V;v|tp+&LYIrU9YKobyW4FIucS5fG6|!fpIQNTEo=pT8y=f%TM&RD+C(vdy(}zgO3fv5O#WLDD1)hzhKKWK%^U_ynom>W4Xf>-N^bw8V>l$t2&jKPiXnJ5k~7EtR2ee}el25basg+@;7md<g?-^{GH2B_uddMjp(JjVE*Jirn~sX_=QK;d@L9Ge5gs6mtpSXQokDAr`D}4!#P5l@EiQmV@&TuU0dy{nM{3t7%4N$$A{4Z3<i>%mF%lCToX|6V?6)s<myest)r0C<r~-hQfuIMejMh8TWro)iboHzryK(${^4otC6Mx&2&N9^q<5Oa)5e+N%aTGpR784pb9`Eom_zH4Vyag6HW;L6S5cL52=~p<JeakMrUI~hUL1dI<9YTb*m|!dL)Bze4VQC@_ONr76#781tJ&G4mWDon@80fqbOd-C={2x{9h&yH~p&)j-dZgR1|rO7KDtzNEG>pUxR?SQO^6F+#6ZZ5KT|9nUrSbN%O^|JTM^*H25kk)Si$a&#zgijFNSM$B$ENE*6@1T5PC{d*dMXV_mc21`V-BziOltjEKoQ`EN3v)ZX-%!ZZT7v>ik$TO~E(rJx497%O!t&rItk1TOpDbrF?UE8JD`452v|YJ_CL^-YY!1ZyOj8_`+J&|bEn7ZF*kM)hNuIdLSutZ>?#AIC(99UKQ2iIYUPFS?E(>`Q#ie15)ykZ|rbB{vFHMQ&n_(QbF6{buqJsJC(J9iVPZGan3YmAs$aV4wwnl~%pjC|=RYP9xYaE+%wVctG{bIc_A|iiNlf>e31@ruBeFHKSwBK|<6B7}GQWW!OBO^=$bZ0QO^QtEMA0Ot>uN+Xe|E%ffWGPblV0iPkfg3Lgd6k!r0U2l8=J;g;8Y8>9t0>DP;Ee_0HRTy3y{6QIWk)5xI}9DWN}BABc&8qoG&s<@+$+=Ly41ssc9t%t$aK82GI^jl|d(S5Fo$;sfGVnD`dt~D%*o5fMUp50<T)ORK-$3vd5*VK91mKVkYwGmDxO4#T+!-f`gnGI@juWwz7hJYvceq`(&zo&2Id|Ji|znPGH$Kj8}#%jSqnk*F0qJKh>Su|V1`BaPNu6F^6XahiWqX+2-gO!u%i&D>uFJvl0WG6G8F9!<N#Lio${0HFaQJJv5&(6pvzk~bHI^}xeo;$n#+ElO&zaoue{b|hLv>EcN4&Z0k*&b!_+>_rsV+Fb*N@cnzgZkVUtn$MegOgC~5cTEY6DAStU-Zt=eQl2qIH@2243pKom?ZL`$mH*g3FOEnA<PBDa4|9yV83e0B*30yuov#}2G*v*p{@u0?+{!ZPKsZx43rN!vR5GZ(qhHI@(cbORP`B5v)s>ii>&+6+j8IoFHKRX>^%=#KN?Ddc$Bp#q#ym+V}x^d1xO<?|KyjqBB@Not&PJefilF1NJF~-x=8qO?sB$-1Zzs(qZp6T=-<>?WvQ(wd<<)dHWcD{{JOht(sIxTHR+JFpR=Kvn||p@nK5WKLMOX>OA!(5POefUjYa#f7|9`UiR+^+`-IR*GKVXmQnZE8^n}i=h<<<7uT1UuMqL_(#xh8V_$3_B5UBr{5da~csEz%CYfV>Wg}vg=hh&WAgoR1C1(v<iL#_U`r&Fb0wDC^uv~Y=tatuMbN~=;|_OU4RxV*7-2Lj?o`&t7$(dJ5~?`Sj+#tHC0dpb=`J+#&KKxd#JYxP(Iq;SD<jLkKW#EK3Fxl`Hkx_!a9=W@T7azVUllE#jJ5<E(ROnm8tL#-n50~Grd@C-^90Kf<=E&A{3>-zbmIpP<-=1w7J-`8<zH{VSQ?Spdv`2|W`y5_tw0rhw_Enz$^#yV~Djt+k`ESkbZo!T`S6wmsy#0&~iqDTsW_7r2=d&I+DHwJSUq16Ic9Qt%K1=c63SL+%<fnHR$y7$Kf%M9Kj#S9QaKViQ+Gf@~PI*;=is%OWz&TB_q8%SGGDb1+u6?bdkZh4es<wqbQoRN?ovK$Y5Zk<m$Uw-@@Fb{LvKR}^rb-xOlDBEE0=zCc$v|Ox+U_$pPN565suPEerNWNdo1|TNXPKDMD)f|P*M+RmRu5>o9O$lNFO5M#lns7=e46<@MVQ|U+vT@@`s1ZO%5^=Q78ug)oH$tLWFzqlo1eijJxEwc^o|_5>4-|(ffn7uuv8Y|!&Ksqez|AUYOTURa&r9CgRfMmQ=h*??zI5acQWIw3i5s(+0PGw6St3as56V61Hd78Eb{dWy;HW3qI2`;#5Vn~GK#SH}q<ABssFa1@+mJp^X9c^d-R7!3PRbx8TO`$Q^AcALhT4#aaG9n|{}C*7A^Fw;!9>Z=v#$zHVH1Qt&=X`=$A*`pig7lq(bG~H^vmiL-W2lb17ypC<RkZ3>X@ArlY1nT%sSu673g(4+7t-5u>Kbj3_E(K>c<AAO=DoGRqyh(Q{;WB6bVNy&uT&n`_)%;h#o766N57hXlcIcC^qI?xJbTn=(7n~O7+3Gc>A?mn-lJ*iR8%`)F;u*A6%Bhtxyrz?BjM5$$%F4ha;VvKJ|4=1C`c=i2r=p_Y`VSw&ssxggON!hz?IeE~G>CoWH83kOA4u;XyK+83t*+DYOSZbb^bBZxJn0%8G_7!-vKCEPgTbpAl~!%E0@$JKh(7=s{4-i-2qpu~cH7O?W^KwH;$ORTm5wiv~XiqgqMZl9K{rN;_M+f)un<VMB=^nPDZ9nVjy7b;AT<ml)n%gNlt$@bFo2GgQdUPK1h7BSrvn;P!+V%xvqXC6u6qz15%gt^>}|cLA+X@RwAsxd!A~JRpP*B4MgO)p`L_0O*G1ZLQKk>XWl!AgY3BTSp#kYq?{39x2IU_nfJE_9=zt?7+anTZuA4;Ga<Y7&BUo=0r|JaN`U*Qs)m#NFMqHHdi2U;J<$h_j}wzb@CIvwEaFgni(--3u8vcSxn58Dm-c^Kg@kHBOSsqzk%aq(FPJHrTsTsIp66eX<x7lJi$>LD8sAURRg-5&4?e_z`_MzTEYNqD>-SCBLQL|T)~P+OD<pwsg;*=WKMFEFb<gH!g)4>ipa1fYuXA5aRx_Poh(EUZq|1`BlzxY)h{)P1Qf3XbrbVTuQL7E_{V(oS+DRz2M9&~Mcse(YFK%0SDi+~e618(Nk1}D15L^2Empr1lsQlq1dU!^L4d1}2gi8JVc2a02h@|(uy6!oIB-`3GF8GP_uw}MJ;DDN8@4g!!)ECi5^!A<d{Q7$5AG1f>JB;AI5`_qIxq^a^yrz_5ItYM6Kq31`VJ6<Pugi<xHRa3*bEs)<16&z>)B7Y8=w41b;*e+EH~#MzU5(KbU)FYVqcs)0N?%Y`HlA7q|1^P>S|4Y+~v4&KRkFQ(#WU^#`r1BFr}0l`MEuQR4n|FM`|*PmPPj>_Mq!oXaU(?^$M<$o}yi1tjK~I_ITWeUt(A`3i!=SHGk2`8s~P=pcMZpZyET?j8$&TzoM9@WIMTSZD5Zk5}x?J>Je;nmALFVO(ig)1ej9=Df>xFrV#u@joz}4PtHqP*gZ4&bUaos#0MiUC1|4Bkt=a8*y4-8gfeOo>;Ff(m6@)Ty4(t^GbUss@9hz^5%mc@;>h6x5H_{<E4kWg*2EHCas&z4JMEyX*cREy|LD~fi>{{g0p=g$erQ$CTpywM@+-j~jNi#uU0dq+cMy-NMEo<y_4R#?{h9tG|62i!;_(W6oC#J3vWAidHWqwXoDyN{(P^Qy7&}{bJRx<S<bZiE3_hP5Q`xWn!h<OWqofT^ukBTy;%G-xLC;;Jhm1&(B#1*21|sHztAO;1s^e!^)&T%TK)t}k_#sr5&eMp~y&`B9$U>+8aX@@*_6@m*VaUYpi5!B>0{guWr)ERvuLd01fphAKr}<7(T+*~Uqi1)eKZS80_t*ceF9gf{^yr=5rHvDJsVyP^;R*l_$R&;}f@F+Y3D?p^*(N?<A*_ylbt7#I89(`OUSHg^UZQ^Z*(Pd#6b4kzJ-B5wdY$(<pc^gLpUV-zi`z}4Fy&QI)^^zFmXr&qPNP{dCBhGlAM91IkM>YsX13IWADZfvU0^3j<-8D#fa7uf(PjWEDWf;edw9~q1&$fNcA-kd{gm+}{(wKXV>1KwsH_J(NCt3At>4KeJ!NZ8DzI;~^lf`)?$yBGUa)MMyy3>4PkN3gz$2M{Z42TOSI`cUp5N*V*Hw^Fyy~r?`6$iimQ7Gme)Dr`U?0!s#?9k*@Oe<P>4Lt>?<f1z;%SP2<eB8(Z~c{svcoXO4LtJC^w@eB;`fEa%#4uP?oHVMq-7#mU@itEr~D8_j-_~ozbECyi+>OZ6m@SoAbkZ8JqspuH%W!=58@8E2`^>@^NYZUa`$M=s`Iu7<e#6oD_4rDWSdKaES(M(MOy;e%8?^PD~60JRQKGfBOH6`jx=BXjJh-KNHeG*<ZkX<mlg&-(g(m*=<|V}l#bA7o1qgvTIwIWC$E@?bN!;<ELg!AS;=!Vb9^FvZ@p(VYG>lE=0Br`cg*ISuX-*X?bOcVlUu!CXlTcipLW<QWlp354pF$}wrs2)nK=hBPSf0QecEqq;Db5AE8-OZ^&bss2+KyJDbmr*cxqlsF31Da3Tsd#N`z;Y&<c<43L+B`-!%Nc<q(lMd&|n1QbFc(QA+)}jMwiCs*38Yv2GaK<rdkNObc5J@k4_>hQeNTZ6K)lasYH_rrhDqx*xTBko~Q*V?o+bA`xZXICJPKhEEHYHRTzNKVqf7&dJJBHW@Cd10X|{5bb#*7nNObdVTa>xK$E$GMN_xI6l6f<S0O9+qSd?MvLu*yPBJzT=}!$@f=GGy;8tiXw&2A1qx2uD2DzvNnMI`&PR4w$k9cpgc#=nfwnsOkre^grEiX~k#E8^yjkPOj{zZs?R)ATl#3leqXNozAzehCV1Id0E}@7g)lp!wCTKc#eKShT&G@GP=-p<U%mSDhVhe>b3gk!(Sl<z5rYu0hiRDM`L3A05&y02XA#Y!tQ1X(6Av<0Vsn{knFma!mqD3lDrN2?PY@Z0EhrMD_G9|>kdchu#X1GO;5}eLr`R#E?Ws!|=+0Iy_DC}PJSDywcKKp%myhdmmWqDvl{YSWP;pkHNc@yKXD}mXM4IDV*ctHpapH0m&1sMeiMI|r}szD-1Q-jbWr18hkR|3eS-ux_z$$u<qbtE^_Gb;aZ%;K63ny)1(jGi~cN?Dz1<o1W{iD`whL;b<#>7yO&4F7MVM(g;nQ~koq5VN%tT!GMQ7b`WC@%*|~Na(Lm5dJ&s;?rNC#UooKcfbF^5exRngM;JM50YTP1qkW6e{W|HOp>-AWroidaz2_eH)Y2Q-61a~RQn$A15oEJD>SGY3qk!jLu;QHFECv0M)t!wGUEX<nwGsZHeo)}q2|(IkX(t}$c&#Ch+3recT=il0N#Xc3^>(YQ<9x76>_p_B`G8%^ea<kf;5r^`qZEc0hs(mS9BJ3L7R_65*LD-cw~vYmI}}wUySHB_VdTq4Ga2ZksKAIH(lEXP(s|)ad2tLFaOz~qJ497aj;7Ztb4-&@iHNRv`%mE{Vo^%sGv7vFkmHeGGg=z{~G-ROnvIth8z+cH`y)Rn>7&`@dm1;YbuncK?)t@;zj4?hnOo;l)_7)t2K=>-%Wc#`|$R0a<&nL+HP6BgkuFHMTWLYcg!IupmccX+6|HI|1v-UemmD{;6J)R2kw_eOY)$&1WUWqP;@%vWH$3D;|}t|ix)TvjO{vq@IYI#9~9;`^QgKf^#o=;1+xV%8vRMq032B;%9BhY_L*|IFc7&R9uJfxHpc^F(*VXmioc0m>&o?}6X0N|cr>f4qAWU=2}>%p&DyHN;ofN4A}K?SK@oicJt{sO=`r1COAL(fzZXpfuZYC5MasW@-Lu3q?u?eF+A8L4Ak<)UO6{lFExA8F0(1N=%#kLgKbW7sVBy3s=<iY{=r1r;L*9;gJxYQww%}5iWVp#0d%12F(a@B8prg_n>4fS3#3kXknK8KXy83)5E@{^4zH3QcEd(c_)L!dv;u%h`Im`|yeBQz*M%8tjW+#9|q|PDC1Hdzd>hkXjl1*l_ebnPRJe6xoNGQcO$ZxRGxWCjeX|+h4E%t@*(jm>w$db*a5jMX!s!_=3q)~apbLKl0v7SeO#P6+S3R=uVOA(#}dGg4fn5eA}_vWsOpUiz-=4s8)qI{f@dbWv10$X&iY`&Le#ny(0lP3b)GlM`QYWh<-ejlP%I~VXW69WzieQ2k0|3dJZ<L=yR`<;=wm(LRW2)-<`xEiPkh4XTaWl9=6axaNY#(B~zct+;)gDzzneNX^D8>^0qm?hHR)hYE!U>@Ta*oT3w7l$D{^&SI-%MH+rz|C)n@sTpNh9G<}DH-*Ojzn1&XrLx$I!L8ugYBUy&2^f$a#NX8=u{)cLZwxtTbX}4U=3nRu5)sy<lM#0T8IV=0N=Qj<!815sfnO?9G)S$gnPT!b6bltOUEjE^_{G5`4aiYRqgcid?e|YhoLT8%M$m>fX#rsHZ}VDgm>U%vrh4-9*qyuigBzhBR1W+n8>v6u{ZR}K@@4z9t~?Jyybovl4@PiMR@k$jO0M*jdP|3f=epId|!VH<5o3_%gPRn0HugeCFpfJbAAYU{C~7IM}3vu;%|p}wuJ<7?s@FIxIZa`dv5lJ1KJW*^uurb^{6mtF-CeJ<fI@vSyaEtz?hg#{A#U|;6!<)nm6dKOrq)gXk+vJ^Y=GoPNsi{Yn|D==O6uJG{@Mo(HFR>iNWWIW%)ktN5p;5;G<(J6FYurSb_U;I~J86Sd^m^peYxONGj9eQa3Q$0vi-7Ycd5XxN!$y&1aA;1o>u|L2zT-*rAOeeAj2rY(?=!JQj=7Zu9xUF3t)izk_^_U_|B<exCi46&%+~s`H%l;4tI~fm9xM4h}b}VzWVEH#JLoppUZZW*aj#J7HN=gA0su&nOH&uL0q&TU@~>`2lJ$7glI;4sm$Yr4bWrGaVusz1PoUQiL@WqJm5&gof5Gdc^}H^+t_qGiQ)RGt4m3UZM<LVL|WK(ZC-_a4rM@;zhpgz4~P1Ai^zXcfA+P7?@>gwyQE$H}$B9>d^8mlM~2ow+xBRJG^CX7KLSD*;)5U0!0Nt;3K%j1aD&WJ3>c+<f+=}iqMk*K}FI(52k3kX<1~mM6}u^v0@S_fnEtx9dhF6f@cSwAukMpNkqSY<zpEtM4u1OqX7~N1u28ctm5T|#yf#vioH5Vike2R*G+%$%3#Y-OXi0e;7}O*lcFUFo25%Edl;PCUZq@s!(<hN;K2R(45#~UnZe;i6LikAK)~;CP8s8jk&I6Sp_Tj0tKheAb93?-ci6>jtjJm#Ey!kgm;#b@)}CJT8J~5S6$T769yn^|Z^dt&0b&;+CNvq?D8YCiye}~TvaC)NiwQn9=Juf}reha?QPIS1#8psV4>ltA4n{n`Rs=h#WmMY690|vv<D)JFSXHd3yDU)AfCw=0$F_>3*cO**(-O&@fCfTJO91illA96jahV@vh<+KyeL)w4t4Ggl>8Fi_Yuy<x5(<|M6w8pbYj<=Hyrrh?*{bsw6ybi%!hsIL%GiUm=L7%j2awhi#hr8zu@!^Ap~h803I>j)&BbVi4cVst94thH;jyAZ2RS1)m87M<zqSgJk`$g{(yXd&$+8+VPqkJZz9ySVrC|x_mIr+3sX>a!n6@y?QHnjO86~t};_*9<KY#O1d;xlEp=c4?vuz<gUTOsNdn;EPF{iGW5Br%*+8QJsOa}r?2$*wM_gyG|u-Qm{&rStz8XFR`+!7g~W+1U2MdD^YHu3~@G|T7q7PC|_@vFLo{6E=1HFetNO@Co%v6NP>b!cU37w6p`q=rD3&Qfmef#z<Ec0GzypWzzU;#A?THmec&4p>av8Gx1enH%Tn&SvJ;H7GY8xj7i}X@38Zb$fG8U9~zs+2}c<NSl|=nf(KLyG+mycpvyo6HCL%J>LKKoO@i27Z8a`qq?<G-!KFqkr<wQS<8x2Fy?7^)`8rMI}@wrhk|WyjSP=at$gz6NB`T9vjr!Pqe=9%D&7miKDdgY()eocKBd@3x0(!*1$0LK7}&!Sl`p)YR<ErD$iI>I#GFef1~6r#=hhc8Ui?~_YzWUj;$0a}KN}|U9ojes`2lt)d`%Hu&bK@5S^lU@AB`0Zvdjhuw5(!#8lLd)p0*S6Yj{cz`mXYh&Km1TDsEXwbb8`aQ&-}~AErYE>qzwID<k{z`7d>jeA*L>{~!6M=T#t}Sjp=B%p)$gAbR*GcG*~}c9BB#evS#i>xj8XfFyU@{AvK5AzBnK6wL~P8Q5m3R#hCaJ}C>t0q-pvuh=h!5cRQLNy;4!+#L6yYedPzEt{-93dqct5D>aF60m<JH$5KZVa6m$o{UK0If9<HQRKDrJy9<li~kJ><Sq}moAtxLq`#)<iu7hOOFdGRI^)3w$Sk7@?(Pb!b9}Z1d6W1KlMjVn3+#UKnxv=&<sPGt-Y`JwwPDcy<1pBS_?vJ>lVubdAq19|!ukDN7q$|PFR{--rE4S^JNu!dCyk=e{?EQeL9h3QsML)wqC3FhYE_90@?r@9->7J@nZIzC=KysX&EZPwsI$3q9~r;vA#5lcY<*$MnGQ^#8ev^a;wRoybj7#a$MRGyQ4xp2D1CvEU8e{MR(wp1KjQN@GuE3#0RQ8vo6%~fsLCmVn+q1?QiB2|G`*z$1vYd_6E$VGp9!<?q#z7H?pE+P-<`&HdT9^AO3auPoXmi+FVotHb0zuznu*abB5Y0-N^5qfVAQYY#>fsWf5TewZUIWzF#JX|6KMd6$BF!D&+4jZd67*C$|D>IL}(xZ49(at(4b;mWkV3B1M$FbrJdBFNrh!D;Knq~4B={sS^6_&t7WpL0G=SO-vAw%0E%|$cvca%k=sQJFi*8WrNXUh8Md#Da*3%pqzvM#fBv*+gZUEEBFub^b`@KWY{_ffj0kIO@GFp{lCrL|6m=ZvP|VchYuG#$D^*PR>mK9azW0$I^<`y*Tt#JGA!t>qm#Gj&0s-J28xG|fsdiF)fDTv5kyokqQHNH&K`2%|iP<TlP1~sG#0>2)rl9g1to+O;Vdii6`7daoq&C*O7|2B0E>h6Y*BOqu55*|k0H6u#)$J6pTUbA1RN9$CA3N0NlU2QBRGG9P=^d<wgKM>_DQL@V>4}{mK00AcGZ!L5y2ap9o@u-g!$zuc(~Vy7+=-pvZJzq2Hbn{9J5M<4ZCzLnMt%%pJhbhg>UNCiL#Mrvy3L3B`rEnwPjIF&FZ++ez|L_!G%mDNW379Y*CDhYggNLoI4*>03zAr7wKc+C$L+B8f}lfd^jQ;Df6Um0P_RPPjzW>#K3^rM!F+h6EEzfuey5~Jb+yniu@+?DLP$*ah(jlVMDmTi-7P-I+ZW5v1&e%=C_P=?+T#L4PbvQ*YKsiB3Frjffrw5U;QRKnkk%&!sn3d4n0JNcnBr+q(!A&O{bzUY?)r>EU`R?3*!B>z@3Myu!`1>OPB*w$(<w{<c#An`co}~b4e;avdG^9XEV<!Gfv+8Q0&hG;wPU^Qg#<1UDe~i6peBsFin#;is=dx{z!6La;`&sduU#Kg%2>ow{^4^UD{ORr#ZT~?LF;CB?wD4u)P$CFo4q8ku7<|<3LtGo9%n*?QTNnhk!I^Ep=6vFODyvIJTJy7dCby_L1)PB<qQdD#98Mo)f_bmV7!2k^drBe`!Eof<{p93s_T994|Y%NJog|#{(bNVO*HpM)~EQj-`awsBT#fVqO7a^nl$%ds(hVdmFCV54hBMUQTKFFUHV*vTN0vXaKL!THyl2qd)*a81ABwDG*_W0cQbwl2LYBuWl@W)BFAhy1{(FkkQVy+nc)!Wa0W*pUATZGF0^(2JE2SJeNknnhlr56)m!48%P+>5&hiX(CS9%lNWeNANlO*^7aj@5s`HW}y~wHaBYta#UFQqNQ=;8$xIjARSLaps6m1F)k*+etvLVqxj2+gd9lrvoir;3kPDHTKjm^Q%7Cmx8X?OvkA5o2RC=GYgZ94STD^%`#IpVo`6+BS4)WNF91o3Nssh@6ssO|gjq*|>ZKicp-RrzYGOBSUo85Ow4z;of64q8B}h(GZd9l_=s=5aOHq8B4K>7~rN<XcaqsPVW&@3|CR(4`@+!)B71vglX4GuCH+Fp6(plcFk&)%UgMuq)#DQdV>Q;{ijyYPHSAU~}L~(gIbm8P|i&U9Q)H-V?%GGoVITgqY=1c2=f?Vr6GQ1>XBE?>Q&C#>RIR)3|$aL)--ma2$C*0TU5%BGC*9pzQA7m};p~4Z3@*)sdE;?&NtLL?!~G-Pz)_BB85Eil2m?*8s0iGH?BKln5_31t{S?ujZTfas?>IoR2{(M=}wAa%T2xE(}Vf?2%tViRLdyXOgAUXkj=CiZb#=Xv49Cd&&bfkGx#6(gp$NzXN3KP(4nv(F>XF<s4RIC5p%NR-9d5vQu{!*P(tMPgAuK&fdfM|NnhMHrUt@ETB4Cj(Pg<)C7ksm0V0f%Y~_*Jo*F5-Coqxp~=2Qx)~eZq-H~!P4rJA^)(8QNsmvE?M1W*n_?s6C<s<BCw4|EH?l6U3-_Y`Ti|GTL5nIC5yiTpNre5FuXKGIb&<a&v(Rkui3g*Z6`JaVs>lQDx{$_i7?%!)G|gRNMQ71zaSlxzoAjNTDJ82sj@;DLsNig&M$`Ak)XS_@)qoy%WTQ9ZyNKuxkPOSQIS^?`?sJ##*B=lJo;10w8J&%r?uEY6vt5%WD_ao*hxVXP+Gt!f6N|#cixT?iY;$#W_I!%<)I%POzitge5|DH@>C=7nZ064j<j_agOmAqACkj6cFs9_9oV9AZvXVgq>$e&s7a@&bwm^ooGDqJX{X<5f>oEiZD3cW;r>$_(!7SSK(rBU;m!%1Ak+dzgXFe_}3=jRvo5Ljq0fSQqB;7(#@To4}O6#s4#ja_ulCDhQ6(H&d0g(WUNeheVD3*|pj7<bniIW!$Ft4EUj_7NiK+-gkM#5N(EKrdhZ)e6gVmiN44I+w-7^slPvrXOnS(D`OJXGtgJ06sb5!j%HRQx;_%$h=IngzUV=AMmsFAU4~#}~_%nc7G@*kDxx%SS);KMX&dv)Yg1^x+mV|9(=$MVy|N;t0|k!w+@LpHxSv=fm~KN!%a)f*%P+F;YzJ3o$WQ|HKOXr<a^N#jXR^Z=PUd5sxLM^b`>Jv=9@B-&kt-C}u=Y%e|8TTM)r)-|2Lf)#I(zY)-p%wl``Z&o}wHhYk^NShj354A`BHP2Oy)#4pD!FZ?eEsyzBLpHAFnmYzgjb(h^Q#4vWj90WjD*^KT4P_M|ye_Et7FdfBo!my%bpqZLTHFlI%e-B-B9-Y7gc!`+DGea-&f4XU*uBqk>ss8wNBT8K<e%@LiWOX6_t`3YYqjE}L4S--Eg-urtn`-i<vNDmtqxP=xEtB7miLU+?^nWX2oe#9$C5A^Oyfp2LvBtD}Um7n|$EQ4I7&0%WG8uraqOUW7lD-O)Y~%7N#e0qZpY-UH>YT&fedzr^LD7BY|2C7g-hzEV_z`upQwzIdF6I^IV4czd?PvlyNARN<Bz?geZCyY$$*D`qhu>H)QVAXrf7eKKll;UR-EW2Sa%?NldaDniFDOmS6Ak7f5@ow>;X=y6WFsfN-c+od(BQFBg6cMC0eKn?rtJh4<Z88L5zKI=YvMYG{W=8I9n?P4Gxq;yC0gCAV>Nq-JNR^9XfjtBsPs8f$uXqU$V@h&4_B7wnqa(n@J9Vfp3FI@ki#aQHfTHPrbr4_iFzssr)Gc>6EK*O!i_E=6q<sS!o)UYk2ng1<HWUHACB2(Io}}#4B1k0b!NzpMPif98!+g#mvJ@YYzT@WBHjij`YIZQ9n7yEkwKYJ->F40x$P~0M8lMV_+<-icT(--;7<gV)+0dzJCEgqI#7r<ORx!;Jok{`%vtTw4d4t__6*H=OBvXrn2FFRhX;3xiXexW#y#uU&o5$Vo8dR<iF{LcFXfP)eyzSg@G-6aq=HpXKsHt)MK|1`xHLq_Iq1Q+hjabi5iB&eor=YFVo-(($IQ0XTzM`GHFM$zX>plfucoQpKz8jCpMD*iA?n;+<_1$y-wH~J-}~UsEfs$B)`w)jB5PKbbXc8CqFEWIq1@OfE6W(#tVAyg$PG0@tLly4)1=4(`FdJ)A)+#|O#G)oramscgZKlf{RVdd3LOcg4bsvPq0ks$`5=*A9`56^6}0;MV(tyKD}O8KDR;x0fxXIU4W9QFA?h=v;Q}KeY-U93OcHi|`}YIrge(+97LyM`y`2<g4-ZLu7F{C&>oImu!8KO6ITv~zj~524^S+&M4Tj5PK#&1T63y^>Z_!>nZ|89?-|I9Pm8W(!xCh$(nhLU9M;mu;2}&=U&q5G1;mO_Eny+|C`oPh*`53@zMRbXzUm%NG6D%w$>WdB{2VwK;rd3~2);ie+!?BPYMB+7Z*N^oPIv#Q3SRfT{vo>>WA~(o&d+NrH)e@)=v%&Se)33CGwFiJ^mj^8v#u3EfxiutOaIt7rmf_hAE^v{Of6j|AylLC*U=F*0a#oOk1gczLDT&GJ(y#VSF@#?$plyxG_DW~k01auSmAZ+ryyFI;E+aVbr>Yl5X-OD)WG-Yog`k_?1rPo-3)%%5;;a0!93@{rCGG&L0&(bW8lqdlqIfm1jCLC2A*(VZ;_H;gYD5Qn6@_KwCSva;j!{goNwdrO6-ldwWr9Uyvc#`4l@*mk2PaP&e2HI+2TTvt(%2nNsl$#5xg};)DON2nU79-R8;Aw#KIrvg?UoaM(e4yy1z9s`C3O4`_yc{V%v~|7mx?t+3*czN3BKwK(Bo$5QD@b<K<yY6D&GCo)f57VbD?zTYT21EL<9SrwKMC2qRzVaWC6x-*<R-Tbda?dBS2~Ys1(;L0KPK$fF8`co|KJV%R%5xnUfqv_y#Evq6pXc4T#bNxAG?PvrS)ewR{EMJ{kT4;~u!5v*t}bjF9=bbp<L}@Nadx_|&ybf}?AF7oY7qDL+GYnN+e!d%-kbrjoP$_SFLqrcER}DpzN>gY&4#0d;7ee1FyI4m{3pMR~~skHMXPP}z5bvX2PAbb-uf?+dEy3dAVqyat8NN=C!QnX3vPL{{7FZ{ybrf7(tv+n#%QK>aM}1^>M5Jpm)X&S;f9dnAHxM=*Owf^!+kbl$(XIeAQK!30y|-A^kyAWy4fEhoOcG~!qR?fc1FF}iN-QP1bf<iGT>WC$c6{7dQ%R?;1g+gbNgjnt=gtNN*-(3>T~0RUr46*d-13Ce=HsZ65#UB|KNsh<I~Ep2t74OESce1x&zqUqdIC43dEf47E-Y2n8gMPCO9kY)g?A4+9}xiOsb4Hd<O89IcsJI^la@ISV7Re(r}igb#S(SzV;5Y*WRGY!+Ck=)4yHb{rdjTA{N@6NTNjxmXg(qi)_Jz_UTnSTVD?PAPgd1o~Lsv)}-01<NQCf){Qt)~1xW!<C&X=6?f$qmGZ-}EO9IzF!(hf(PNDJ<|$j>k!n{gdZ6&>}*USr?$IEzlCII2-SJ#*_NvJ^oyr{pvvC<+{Pjd1X|5=fyEzyur(j*XH3JtqGBx2xMHT)L`Qs^$vO~!8o?2$k4^s603ZIhvY6v{-S@8aE!58<4$6zxP>7tU#m@@Gq!kTX{&;VEs+)7r{tI)CI-G{Z)6bkbwg;HA9@k7@Z&^I_!-b{kmLnK=5{nA#IE`y6`0oNXUxW|+Y%YXon4*CJ68Pz*|!^d3EKj7)Y>{1EB07u2K2@=+{6C+oTCeb>BKcv9WoxtmxbiHZIP_;E4Z;eOky;su3_{dNKscW9p>KzwtKOW-V_aFKe3s@{>_wRrzyoaTtExBp*x^LO$Epst<b3n&6J_4w3@_*`&)2s^h|MO=?fR|gJ*QAM^=|$C0AK60%%)P&r4KL(&NJRy$3xr!Do`<G0#?7>Yz(qq>unNmh`dNssOs^qHvvo(vMf!3D2nm_80_1`tzp3urc=q(#g#^JD~%ggK7t@_&PHbHD?T$fZDt0%zp_3dG#Dq6YHTnrcumfFZfEj@I)=0IgWAh8a#Qbz*om0*)kmEYk3Vh?q4CpbK`V}zV;L&-xv)c*^$}+HTb}c!u#Qg^9ij={!HaaTJvx!-9?tY3#z7eq_!+U<JZOi+tz@W9QzudUL1BviA4Zl9aUamIZYi?f@mc%tBftkd!BZQ;Ewk0PaNW=$J&WkmaFWql(c{bSY1KAqVrP|WzYF#-fkw#Zj#=2iz=mjEbR^V=5<TAYjPmdA60C_Ae{zNkR0zYGzE>9q&P`eB&M$k9}f1;VXG$+(^V8qkc~b60{5Sbp!kIT6y*0z+wCf^m472)2`yPRCKBix%nIAbC`5)Ti|o9^3D+xhxc5TOy^)&Chk{Wnd=RY(LrEakWwX!hRhQY;-6yqWEmVn?u>x<&qOZb(<-e~LAlhw!(x^V~<-=+|zaj`iNOgJ}?fF_#G5)Gvt<9)tIz-FVb+m(w``b8&Z@lXAJ3H*=)%RH0``_uDDMLIn9d;89jTiI%=}?9wAvCj(2(IXRh3aZ#JuQLs=nQ?9VEO;-B!u&e9hRd67zwl2fM8||{k7H<JpNQ&3Cc1zm(Q4$AiNc|q^1PG4cCMkUl4h%a7kbfxcQqjZs3Y1Y8r6TbEpU_@SV{+*TgOqOD-C#M|xbHZ9WraMjO1TIPJ{Gbx?I^tvb#laX@Kp+nw}VC(e*%u!p%$X|6!-5ombxk)j!VvKGQ@N`13+m=+=(%9RraMS>v2|JJHn*f!gcVzs;hoAZr<W(pCuS^-tQTs@3FeWh{?!D1eBZ_ixhZHB_4=(}=ycs@{0r?n-iz*~`g^exvO;zqS}D~@LQ`%Uk*)iuAxkuQA}EfJEsL{~xNpBb-707afW4(Gf%CO}3oYYm(}`(pnCRz5Xg{xDe%5^SC6_2Pf*B6<+0<12|?3Q;n$n)tC&r#w+`%p~-XtC~S1koWpjbM<#E8;E`_O}u;GUMkR*QBHUeBk{i!hWM;35arh$Cr1IykG_D)-bCuIV<I(^7{<r(hlkI81}s8{aSLgN*sS=rY-n#N4iIoTUI5X_*mlFkIp7&;!)lbFVFyYgJ)rzvhM(9|?Q!7P)=H8GF5{z2o-L;hdK&2<jGHszy$ub@9Ow(fMh6u%aOI&ZPLK~*iXXMwN*!*53W^*>X9YecTT6t|r{~J!z^#jNs8vC=7eI{VgFuwi9+6NKlLvo97Eae-S;Yi+;#z><w^&|z=>#N!fJrN5?@l#%N=z71c=R}rL^u<ijixUtg+Vv(I*DctIKq))`Hu^<RpMHmL>AClpUS-rG)Jrl$R)1wTEZiHhB0u92?TICignLkrsoa588lx@DMyYF<=>21S;3wnYm&B~sK44<T#<mjdgU^CWG-zV0vu9lS_qyze;TrKY{?<3gurKAH<aP9p>cIJS*7;LAD53S1VFD;3@f(<Qnv?sv=b=1?SJBF`C?Sr3wJo)O@6neCCgQDccQ2T#Bm-j9Ou_6C{0nG#y1xeK@*qjqW)bdk#q$uvbW%O0~8kncQVuxuain)O;p6JUjCtYemVC<X$Mrl09<p<i`I}8dY2KNKcl`1d_Z+58|ON!$eL8+#Gp&hmavb&3-(?)g&7w}qzhuPEhkgN+G1vU&U+X-3#;HYmnYp)nS;m50xC_Rl1GcDISzPzWZ&?NcqPyLIXnnZZ{1a1{PC}s;MQJXUCG%cMd3L@BE7~jw$Ig_+?P^$#%A@J`*h*pZK`R?ZS7H)At@WwuaMGZl`x{)o`M9i8G2$idNOPZI*cm!J{kE0h7gx4)K;;!YPSMTv}!6y#~kP8kto$*1^KE3X9eL+vZO*E8#CeKDjEwC47iLup23BD#IeKC-;5AX1{6v|xUzq_nNzoN`4JHH<sZ5)P@R}{8$HzhM%Y$=ZKJ9a+o2teGRD%asJ_HW{!r0@L%*I&5M~b;ev9tHL?y>aOq`-Nzy)6x4v&0}s|W7&Dc}abBxsP2AvPFrw!qCBtKg4N+sgtZ#)xjl)!&O5j(#>X>(LmBfc|K+;McL*D4Fx9nX4%uQiKM@eJNk0Vj)|Q8o@%{1d|=uK6Ud^N_J_FsQHAB9YTGGS4fYPN=Z|)Gh`Y@bG#LQN+;5^?2CW-RkD+F!$)wUXwScJB?OE-trrf&n1grfi<^67%9C*IBSN-|cZ%@^PaNr1yJ!DaRi?>$U=#BJYK*!H!p#?lR-wI?_I3MXR?>+cJB%9#*lOwTv8A)<qKtkg#{(!B+y~;f?&Q@;b7YZR>1Fh|5c4f}f`yCkV-(dF#P2aafgU*WSw^7)lc|veCxb9_pEqFH2syE_vv%DfCtK*f=nf5CEWqm`?Tra623mjTMR+lA$AzmzI(BV`3Q&~{y2O2soFzVJ@<SG6V?{@f7CnHM7!KcWURo_9ky+X=%p1w|kF_w^f(&NAVa3l12Bz{EZozi{l^99UKU7elfq|KMj&xLzLVp(7M%Pw+^9r`Vx@8W9DTzhzXU!9DONdq$%Eq_&;GANNwk}>HG02IK-O+@mh0Xa9A>$mt7lf}}?J>|CQ_Pt(<T;wuD8pIf!v8Kilr3I{gk@AH<6wpN(jD)HCVPN9uwTbPPkY=gYHA`hqb83QSLlnrM14#JVcWsjitg`J^n;?(N^hG_zb8%u7(5jrnp3Q){aP{UTu`cNKQ0|@gS^1a=ck|N50nbOkm)Kh5c^7jL97;;PAwuMcE}A(go7hp+WpI_;OYb?`j;5G@^5W7oX7@+1)oB_%S4c*?3~mvOkYLLt|h{rxZB~p&Pg}!dgCD;p{LmqmB?6F*Ju_|?Q>vJnp0*E+^01DWm;U@&h;_QFmyrg>8NIF!FP$h+hgO+Xg~+*Oz?!wl*OIdc0r0?Q}R!n#>xiM%8(HXObYq)oNNSr34{~;>nwpbZrT28Cky^xe$f#9E80Q?eIXgJfFj4D_)vTnHjp^}x-2;K3pbDu77WS-h{dDKC>&B{ylq~FrXl_4wic09i=SJbixf?_ZD`|DqCO?xTkB}<p#6A-vXx3?MmFDOK+7+%CPI!fQV<8`z|RqC)p-@1lPHJ@1xP%YW#w1&(`2;}3))Tc;^J71f*lHv(N%3mL0L1)UlByplK+=uoqxVOo_F1o1*1$mnO#2)4kf5!hP(o-+7VsiqWl!gq!0ZCYw-Ofh(C)>eA$KJs5mH2lXjl>BE&(2(M&VKbU-QLP8c95T{>+(aMv&vhrj|O?0ej0qCeQ)#z`}{=+=~XE+QxyeG9iU?`#AO&Q=+i3qm`@f4t=$vIs&OOMQp?yF7%Z13gc5{MVwDM7ebkD15o?DF%FWOy^M0<FCG!nJy|h9!Q+3f+=UfKJpfq`Q0DU@0plCGSguKV89011mYElV3LL%PSd=DfCe}QZ%H~$=ZJP8RT(1~j;I)(%6_bo4bsU*Ax;Fe2x(N7+qzMpfFq%R>@vT>tFCHh+=sH;AnV7)w{1-89DsAIE#1vRnpz0TMJI+0D3gdur-l#EV)+;(RDro_7ypK0J=UtX5eK=O^fwl|p@eV-P8sP`8(L^8A5{>hBlLZUs<?b~?9yd#L|1H@Vo!C<KCWy9s8}B@SRWgsC2d56z;qyXo&o(jVuY7xx4=@|L}{wC$AKZTj6_WY6gS&d7?&{h^D#^{ZaA7!?T2PG0V|vGsI?xhrph%SMaYa3jZX3zH;(*VT0i@}qVjn)6DPQtIotrz7paLD>2<ujhn_XCX$PG<|AUm$8um>jjdE<dDr1$4f@dv!4Zyt1jC+7)&}3#@qq*E+{USOY`cVLiE5ij%F?k^lj+V@s+>r&uUjn(vr1S=s-5!eRMA6ykCkQI#;Z>mprckT&SNsa$VRoaj&LcAtBuyCjkI0Wy$0o_2NeM__Thw-AVAC{-d^6p!5m#c}dm#iKYn&U4O<`?dww)$|sEneEN~}<tp{mhMn2xf{zzpe!RD>)%9}iV%)5DHK>B(6K3z9@DTUEGX8u8f?D3Uz>o7>VxHw=~g$DF(l2h$q-{KN)$`Fc3X1rQdj6u2Ha`AS<AH7zLzP5wQsd}_>M{~Hifu@E2iFGF$b6s1W*2596U?stvJH%|+S7WoFA>|4(iIg5j5E;>O4#OlHWt4E_8P&ksapF#05q~Y{nng!*=juLE;?eDKeC22>osz1e<xh)~<_7oMdc~E_i3PE#9h+1C7l0BgoU@*=%!JWOU0;J6;9P}2|#&PL{ZZhJS>8dxCjhTek@M*P>Ai8qRAJ%7cYH=FMl=Y|`gqz|kcQNx}1@dPVUU$>bD@Lg$2zh1g;zGQBWte`=Drf8TUIbpivKGr2=vt=Y>Jq9)KN^fFTPJa<Odb|1(N3Am!(8!mOoPbkeN~MI_o?w^gX;^APs0&5A;>RNaOJ!s{tJkhaK{pJSX>kNk>=DV8=2w$oE77EoG0l}BKKg2vA1czO<Y&*=mxWH{7V!LzNq%t=)ZKqafN%+2q%Vsf1ipG%vT!W`lZ@x?pQc@oDIeY7F(BSTtkm(Bd=c5O$(l-BcGa@1XhDwZ*+>`Uss#aoQ};f{upeurq-$(lW2f^9ovS0a2<q=Bjkx$Hjyn>p-3AmvrXi)gGd|Qr!<PAf|3iIkK17CxMD=1?2^GIdZi$a5P6l87W$m7?0RO(tQa9do;ZK*XtAD!4(3Pr{1PN-He;m$C*ipPnphJXX93`=J*y_1h&Yxryyz@?AnBF$jDp&L(TNdTa&C7u9$Bt|F>~)$+1AWw0;uYtKl-2H{(WQ2kpDvfL!X%=%-gDAck%?~Ruwg1#q2$o0VE^$Y-IDsEL#AFLeSqCaXO|=N{6uFl0_`lY?^neJ!xDIz|mT)9pl)MIiUW3<0XUIAMrxU-GQ2(5~Dogi&MvD<+2ekHy89Byh9P=om>)ziMjX_BV|Hpfhfg55ZOe82=jL`2>;c^RVVkDzi_Qt%>ODd($w<O_13`O1ORebjkxYoVM!(9^ib|0DETZDa~l6-YYS=>j_=kmTE!N>_B*)jkyH%Gt)7sVYzCWUL+VjZ=fgNjKR&Fs*Do=o<pqDlXKumoDEw370^g&d9-*WsyUjGFxg}6!KKVPfFc5Ja>Une@-ryn`8Ps(edM>W6I<aiSI<-AUb>>SUp_~FrQv{E7P9QckQ~Ky-6sj4OUzjUokq~%_kIw{zw!qhZf<ki`f|g$Ouy^+q?1f6gSGzD=jTew8Ttri`^xq==)a<$7qtk?n30|sL9}HP-D#{JEf}!ya>N~_oznCVHg5^=f`&qnZW(D$gYZzf2^;;as!;Gndd6ku6zO)<RK~5)djh5m@TjL4w-&N@|H6S$0oKrJLu|@hO+%6L?d3#xV%XD|>jUe;+443rs38Ioc*VlG;%ee7r0jUU;;={V>mBsyNp}RAKG4)Og$zpT*T?Qk(V78oUwe_dcQklGXr}fY%)W*!{ABE@l6vuGm9?kpel>nv`Shp>ev0~6)IZax2EkQwCpokUbC}l#&Ej+fs`z?t3sF_216l+5KHlBY~00gmw?DE(IC`fM&sfVG<8GUc|?1CSGjDH#;7!+5U6H=tWDp}3-8`iQ-*Azo0$RN=Df!>QDV4UB|*!`yY0I)%yQ>dflCN;Zbz$t)~2Bb6>2!+Z3o3Xdu<=2rTB1CXT!O#c%4-@wOt#Bwqg4>UVtb+~~L^<U8F8!ihRwmfBdx9JJ=t&1l;Oo5RRvH>8FI2%F$kMmaFRlF2`3LLhQ#}wj*Jp;AmDc0htBmc$RQf8nj0`I=Q8W4dJ?CEW%HCI29MVZ4#|u_TBC<uZ>-OU|BtF8m`NW7J87D>27>zr7!PM-uhKw^<2udS9l7y=eQyAZjB6Z6Zlj@6XPH-H_dq(gU{%}PXY>u)($itBDpHbqT>Ud9v1#_w=@dl?#{L)DG{Js$j)nSV$v)_^BZF-M|n4sdIpI8Q=*KQ(O1cDV!go}Vg#OMM<%iziO?6OS3HR~=k5GI?>jhR|rLSP_&>z<RMC@1rhw!#TyA1!Dl0hl9lAT3<i8s85q>jl4B-63^8;%vdZ^fw){6s9=p^O|OeZlZPNynj@SGmL0IdPWsVCzNtjD`=KQCEP0nO8V8oh=G)O5wOJJhE9%V{V9kBi9gRCyD=>$F!R8{5<-7i%AgsL71fC{atRw8(#pFIZI|oRT;Ii;G1d8suiwYwWI0X`Dvdy(OKNO~9H21Zz=9;r3@~S&2t~yqk3=Bx*%;723KBp$7m`sF2#ay?z7kKN7`RI^_OH^M?G99nOksQesxmS1xP}^JogJScl%tB0=z76{#~kl)4H`BQa?yB8HPT<J)JqMv5<WrE_%aUqbh8^B@a^k{`MsGP!S6IB)&Ppw5Iv2K0{<cGq+C_oku5xn`_bf(mFRur=0{zgfn%>fIbL{*EHFeXlDM~t$!5^%T6J?|(;fYw^j`d4_k&(UDvZ<ProHoHSxVkx6m;G9f8?ig9*S*}jC{-CNHdRsoUbhkK^)DbY6~tn2Z*8OB)S)FC}DuudEL<l(@4O(BP?NY=fp*)Zy^u!(QI!88OMWvJNpl2$=UFz&h&@n%7L>l-<oN%Sm^zXQb1PHo-SdQ2npE(0A4}AvVjW~CCXrIywi9LFI-sCh%Qb!I7g<}<I;Ekl;i!ggU&FcA!FHP6kQfc_VV&Ad5Az)zcovfBo;UULQXIO(V60~mdLOioSf5=MJ)R8?E48PzgpT+VA%C$Yrg#x3$HH$g8C^&!}(~<TOL9~YtP#mfp`$j`IMQ|E;OdMdv%l1y~m+F1`jKnOTtFDUC?kbr=BjXQ)aADpK^wlVeO*E#8XJ5t6d~}WYqxA$`FAgJXmw|=9`GHS~;Y6{AAIc9lv)*v~57yLyYOocHw_BEE0jHg5C0N4mZ81w5{5$g@@D;PjKp|3x!4L(VGK;3h$Qodtm{o3lV@#Y>sbd;rsP4Abc}YC(@cT^XK7#_M<2-Yc#)?ZHMr>pRB(EUZOFigG7bc%J;Rr3YCEI6(m_fqJPr{r-y#cO}3RFxIlsy(^>Wc@enOLn$9x5gCeXMFDI5y+sP-Swf`hJ>JXV}^V#TowOoO84K=$3qc)Rj*-QX)h~ue+6V)}?hEeMciH)Sm7`+5ly5ADQWj5D}29wWdaLw~Kf?f<B+{pXMtR%yb0cuxd`n6sLLB=Dn`9fPlrL0NdSFHx_Cz{r$;SM#RltlmlmgPazwHGm7oDw!CNZE@QQ|pZ9*Bl{i1B^<ho4!4BSTLLu=qxEI>DAi{=z9*F@0eiHN+5<VnCDuz!i6S+);e915(9Y-B2!XRqPG#|oMd8I1nvQHOdMyY2@gJj*Y>t~2qztauCw<dprbPi<V$hou*9q542aNIjkV7Q`?uHu0VA+9zOp9}_2^8jXJk+r)tmjsy4%n?1j<IOdy>>(BfrvZ5!b`F>8EWdAsY>_Rp$Y_%s4H_DYIH%ESgzo&Omc9qKk*4RL@{z5|8|S0M|*hV%6zPIz*)c>Z(j1KLAaN+T7{iNy81eLXZW)JRunk)K`N&Ye5WtESC5hmV^es@0=O<8B{@)ztST@D|=@Ix8#=TOM<GZ3aX+6;{oCU*#QzaH;<E=$8ja{8b24RB9pJ$^9Fi29dn#x_-;+eRb{!h$s}&=U-b)(;}U3<drs2YV08;=ki(C!du}~mb^BJX{3c1$T#w&sE`;MDU56;QT3x>A?>T2DZ(e5kVr?GN<ner5Jv=7NBaRt*R1b7HAFLuoYHkjh;L>djCzmU6sA^Eh(ZoM;t_ooogkZ_A;III}VF7}o6ae4fX?+iiTF|{hcMOMjBH{q-5^Hk+IO71)yZM;kE;?q|%AfEz8Le!m*)Fc$RIU3(#Yxp9uHVsDSY2{OFY0ibxP4-2lBVhNkv5|{y3=)#=t`wx=}Z6N_7>jO(DF!G!uP9D>peefLnMnz^rNFPvIb+8w@FC%0x#WusoZHk0Jpjs2c^113O&X+sf27FULO7wrNvZ2fGJARFR)4tc5&+wWVG%Ft1wlZ2%PFlvDOJzkRn1c170F##n|^=3Lzg65>R3ogbxT110aQFg5yxB+zN-P16VUwC}5)VKNToRng|ph7A_7E56zgz^=wS+_?yF1w_uZioYr*HXe5Z?cDI>qChkP_$&egUpKPj(b{LGmYoU{ulmFH=FZ+hmKn$WN5ye4KS0t}VV~t;<w5F8Sf>`K}GG3RgvQp~ql@(<ZV#)$`m4(gaj<Tlnn%YZ^-RM%GUCnL$9Mu#{(ZyZK#{xdd9bLG3nCb)=OufMc-4;uhp_nR5r9D!9eTgt~*!WpVf|u%piF~jtUH)=;7w#!T9sf}Z()YOwGlmw+Wn^3oW~#DL<r^TEPZrT1-p~+TxEK3)n{Rk?)88KVNB1_|-+m`xxLCjHXx)iq|EjIhqV@V(<!h<VXia|BP>cGEb`vi-MKltTyMdOLEM#>f03ZuARDS@n9cW>|z&r+lDp05SF+7=G@*M*+Tun@u#vmb5$Z@)a{EnGb#;Ho`-E>;%9G|+??VE2iEzeB_XQ8BOco?syP*oYv2rU}$hX%ti4rc>{VRPEPd?Uu+@cB;t0%<wug#H$+A1xR0%X(pg7Eusuoc1*!&6ILdSoZ|Ws$Gx)qh$rB5_O?0Zp&&i4li_f&i^|-N6+SPwWFgw3F#F@W`_1BxfAEes4#!TNhXs6#a1YMT@rpiP}I2{1`M|!X39s84$c2kem<WG^U!H5+Z}NOb%XygLgyaa{j?{#j@K>-J3yd_!mQh?4oS+}@zKpv3s$c_e7eCAMbVqRpubFiz|5rHR%?F6aY{C>FTXr%%+VcFe-&D-8goUf#y$aFpE@RsG~=tSwbe3P3{P6U#&)X0x_7c7tq^Tp2nxzWPrpzB$2sZb!eS&V-$ZnwzyH}!pn>1J=8o6lZ+%ag6LZy{mSl_P)A>fMlThJ6PAwZN+c_&fow0RYGnv}q(5xXFcCiTxuj?Pq$|7lP<Cxe--naE_d3fbFo6n5!Qk*p<X}s>>xYyr0L`2}!vF$wbj)U4|LYb$L=}^yRcFtc<Sz!lcMtZgkS06SBjbt)1Aq;mJnN0s|;Q6wwuj!tf4R<zvvms<60D+sN(DG}Vlgl5Re!YAdD$dy8)(d&2NJBg!p8D*^r>55~x<^~#TtI?Yy<YH1ENImXW^CR1gz{ntOdB&RH>uoJURCSZRlM*1r^_XE0*Y3goBrTX_lIFZml{U0a(eoTMDt>7*DT8_lu=Hy`t|a>BaTP~X#}O#t1>%+65(D+auRk;28__m(QGL-O?h!RoDau&g}8Qf%lfzGd`q9Y#|bBkuCLVnvec4PQmalWCAHT36)iVU)sU%L^OpPUhi>yOm{G7z<T?<4&!!J#K_JVve_B{b>9O5MM9l3qdbMVq(lQl0m^}CZ0-hQY1x}smi6xf6Dl#cVx;>jCpr`;STqsaf^9q5kS|$BxDWua2V`0w5Y1AtRhl$0*tEiB8C_EIC2A1&fCaS*taYrB!Vv}pSBs2kWNK-_lJE9Sf1mqKVtLw<>iw^?^{Ael&44UZyL1RwJ<PXPJP8u34ZCgvLon)%Upm#0Uhvh~ZXmt2tmag<bjCn2N@rzKJ=s%`#i?oQtRG6p1osI-}Apt^9`P8}PTMv}-wq$kdnRcDg-Buc3BqyZvf&*(R^!btEcSLI@`F<U`qCFJWw!E&zLrZwD%@CA$Q7T6O|IG+!&vQzz)HtEKp7keJBOOP9i#yU$0e8^=swSsyDgCBcx6zW;);b|BIUlT_wlXE=odaQ6D}_GDD61Sz6HDqGe*}9&$d`6biDHi<950?<JeN>a>y{|mE8lfbb@-}&(EgU8`EHJ_dC%V==6*JPSEb7|>`ls*DZX&zf^GunWuS)lKphu)H^kFO8_;jDP0m{XpT_5A9;>EOlq3x63x;9wLQ@;w#+1_rTR6G6E(=SA&p*#6AJPY>!$K!?>JrdGt!Tma9+m+o5DsT*xTD9J{byO`X&%qiVaT0I<bu^r%bS6NA>HbZSXv|)(Y>AeDvPH<KrV=g%HV;fIAEZu1{|Px;I;#Wx)clQTC~N}xz|Yo=sb9CN8|yWd8mZg*)0M9L688GKmZ^h6bYo!U@Q^|Woe>`el+696N^nnh>=1>9^)yBWhBA?GYBvs0t5mx+6DmK6X27H?jT#ZdV$C4Uy!`uqXv^jJ#kA@?T$l>3n-}E!Xy>AC<g?T)m&lXH8MAn#ISgEfRpf8r3uv@p*>>Xt%>mIvXA(l8W`epLK!{09En^t6k0oxZI}ONCebzs>7b^8FXAQdd@M{{pN<!L99o5~Q#Fx=VXFu%u}z`OM2#eAv~Qaf%~J15dW8;CE`j9<zj!QhL|Y)Vz&mi}sG7QH9D+Nk8l8bnVypzYt?r4rOR#>lw!ZaK4pnM=1b1Esj0mwt1kB8RuE8lXg@8qe)Falk#i))BuR5!t6Jzb50;OrQetIJtIQbt}06I0)Bv^rRP^5-NyaP7nr$w}zT)Cr>N(yYrgK&2<tqZ`GiVDe{DSWr2x~C=Ng&?m;%;qcQlsNi_?^xNdEte@=Pw!^4JXO9DvBwV>46<uu?V|Yh9&DPE2MK^FQ+5B*8>0V}#;$6Jp#7Dw)1Gv_)|n-{(Bb+R2Cq1btyR<%Hoq2uH8>i=5m>UuqvgR%$^mRa4#Y-Ziy>;cx&UO_EOxe9R=}CXagk20S~kG^rEnS&?1EXjPom8|0r!)vAP_r}Is0z1QdAzuDMsrO-1M#oHb@{@Vgb_@rfKq-iZ8M@CJbk8xiKS#1QdlSshO)oP+_cL&J3hD7KvCs<;kM~(`<|mL2Og$e>w_RrA~~31m_KTDXw6fYL^fbV}etLWbNLQTp~DT^}|EmlUCKo5GVHldM^?YXmr)Np<*n%-_plI@$LOeN*CS|$oWVMyr&0$F8q^AD5^|jPDed7c`o0XfLU8!Zy8sLJs34=|CJ_<mki2PmL-I7wDI2N8tpcCT{&dhrh^kwHk9O`A#@6yq<>LU#7YPKCDcf}uE)F!Y)z!jBr+iMgur003eB<o+F@3F$uDd8B;>k)?7}vjKjSjbrg|5D;K6K2wEU`T7(x)^$QpVbCg!o7<V{f(DS75GZG)<+PnJ+|=P<oL*E(GG_$P}y&*eGo?9?C0(1!xZgfQs?sCL_9I)b)zkW+cwhb5^$0K9dacNEcja~rsmVv{8nVw?wD+kMs-43O)x7z?x)SBmTuQ2}iH>AE81x`*vU>CW>N|3SzyABmb*up&oTG#I1DnG?I|TA`0F+1QSEkqZea+uZ~Pm_u{?{C@H>BiOCoLXTlt;G{#Ug4>Ozq|PV?AhhnY2h1Ssb|By`Xl~7mjm6C!IfNaPTJ*ofLQTX`O=@C-l4O$GZE8O;M+V_FjMBgs<-TNL_G@9DFJIVDL=$o5@qcbsDXeTG7n$6;eg8a7E68`rY{G)ZI=;HVAFC*QF?>6#4o(M1^)htRq7i6jmEXyS2q^ikJq)B%Q~^N4U<OxbH^@Vp@T4faa)U5x30xsb*^47-8>1Wf_sD~oXO>~IiCAf<6oiXftACku!@njIX%3$D-)D1jq<)Sp!<k}YL>$m^Y^IkQ3}*U?`T{uKnbMnFZk-2DLdV2RYNM;$$Ry;gVbu6$7_^}sbZz`hP9isbC{(ZF_>4s^6lnmy*mnDEDYGLJy%dCFS`KrMO2iozt5iYmCp=Pq_H`}hIX=wll>|Vc*Oz=!$vp~bDEf8mf$p+V(ts5|4pcbFztRef5OeqAft<XL+>C@MqxJQ$+pMdoV)`dE3zbg*(K;|zsM{hCZ$nGc{VW(@KA_47iB^C4wAES`ty<?@j0~z)ccC37gPWr(s(=~o45jEy)!l+Pg~vi57qL0X19D3elgMbQA>mieK%bdVnh=#zIuJMb@idJx8L<^9r0S_Y28+ce^$~)JYhKk5Sikf_MIi@w%K>>YsX1Q}kn7Vy-GvDx^r~PmhxDd+HJO|`<=dntIT1o5o$drQPm#eX<S7ter7wU}RE;+B3#hc6TjnfkgOo`hiy4v_E`_mLw@bN>z%b_GLR^8)iZpnU<gp<kr`D-*gM&XIl{8M*{M?3k00OOpB{|rS$i0bLtjZ+<B$UXbC=TmaG5QjAxhT}{3grdS?&D$y3NKsRaMdcowU5CL=YX;cn~(N*s#(h5#@3Od=k3JUZ&VhH4rzZBp7b#%Ac9W0fyHJ>rM*1+;!#2t79vr=De;s-f2=D_RUvx}a<{qaY$(WuDp>jag?8|bQ1Pq}d!ZbFqd9fBukxsG(7}Eau63zo!~^b+F0jtNQ^+zNp?f6?1c38C+GnsQmh<Bk<-6u2VBUvrS|EC9i2gXmX4@H-ds^Y)9uL}7%<~WJ(Erc|NCKCw<eLO~p&-IA3E_Ld!;ey1GH0CB_pBFI60ND2(|AJtq+D^RFdd8%ShCrO{tGSQ<VR@)O}h&8`R_mvcIq5#R((>Cdln?h%sZSKHa>><v*uCElS!-m)e(pVYbK%}i!IR9QW%`EuBQ;C8RmAXoD<4vuo7T#FQ4}4N`5B5x-MaZnoY(<tn#=>-8qLC&e;Sx(1`8O5KSOSi5?;2u^b|$bFZK^u1pUz;EhBIjvy~_7yP3wLJ0B-3xE<SYE1cTGY7g#wfKJuQNaS3N?#0Ah%i|q3{HRpP&9(nu$j*7dCy4jVPnfu(x5FVzY;%Fq@Qw32t3;<lRRPTb5L5W@5^(ZH0HG#QyTonsRQ5x)$fZ9g~&0~AF;)++b$;ya#aLED9~zw)S$}F>ovm_S52SLF$6)$0JDDojyA)4H`G0{-}q25b*J`xKCKqHW@1z_Fig4Z0^<L0nw2$tKl;`>K2$q4M`Te6kcc=5fI4@|v<H`huE==MIHY}S1^Irvl>sk%dI|MQ$7uIj<@)n7=7R@hme$hU51{;UR%_8qYdLr(w6qol`?S^_gIa4b_WxG@WYPh^zCB6O-nLZI&!$Ly+gRG7(_7cNR+v>Jzm%5<FkLcY=7UJ{Y;c(mA#y1Z$BaT(H`LXaLZ*qh>^kzh1Y5pZXu(|gKZq1uaX!$ol&vZrz*Nd5#Rf}^Wr*#>7<nZ*>`km=3n6^m=`{cC<#{FiHbXd{plhBP7Pn7B)z5F2H%+fsJX5U?It*YfuEHiDI5$4rNXx&B5iRhhEdpbl;0j|GvfG=bZt>?b^8Ti!eizb6F?o|>vFz;6S*O|O8?r;Dhx$C%ujpj}H0h{js&8~g0{U-q-}2-da)K81)=PdQq@5*ta^_*k3;_n`93@euVaXXWjACCH>rEdd@K%ihQvlG^s0#pwEoLx_K1VAJsOM<_&aY2D&^R!adu@8^&_bV@6o^lcfQINI_TDGkqvW#5N$>6mbJBZ83m4@4c3mn+$KaFX;juegB*tgb$Nf<1aWM42A&YyEVOxz6xsQZg1G3yhXP+VofpIP$wee7cqP*S)@;V${uXf`KMhcR3$WZixJoi;Hzwv;0g!z?=iP<qQ6BgtsEJ}%bg&S`f;9k_QFd<qYL<3PAi3GW$Dw_Rn)_Qa~2@$p!ZaRHKxM0tXaBd8^=T^Q#&zoPzBn^OvOdY`C1J=0cg=Wu6Bl60}TmlfdiCS)y_cynY5EpRC--)x?y`e+J?;&tUYlTwy>KIU?hB&cOg%y|-Q4Ccw-%<q}-UTk0bj-{W4{?q+S9wlwp*Qt_GAXVzzPVA77=qwEQc^uNv;!0DaupR?@vad*lR^mcFXmx6^bQCR1kQZiLS#=^uOO6=1}<6tc)?bfa-zUAFnQy+6hN#{Aa^idl1f=OW)=HKWQ0+R<Le@y{vs!H67y?%1FhRgg~C<4N{m=WScU^xG~n9S^7C;(1<C(ifd3jy%Pe;%0hd_hxo;p`Dup;>`eX}DUh~WWu}GPPab4i{oR@Ok;gUuw_F}||1iL*`kT&~u^vw61zo$UHDa!pgB66EF%$@7(7BC%PIea&TbL+Lk5Z3h-w8gSO07n4jM)P<z6MZ{!KcAfjd{Y@HE+iO7I3-Zs)&Op1S1oL6LKAD#p(lA%2Vb<^n_Z|=0=l|V_SFgRq3qm=&=P-83%Zwdw$W?jQjs`enK4b!{nB8`;MygNLwd6Q*-KC%3t|vi*wOR3{_nR>KWbx?Z~!Q0%;CHJBf|EX0|JV;;U>1&46DlPg3e^Vz-Y;bBcU1DK_3#eWI~HO*p``%DIT)Wq^m`KAi@iXf+kDDr`F*fm^ExI#R7TnOtH|FLfLfqSr<YK<9|RsnqO9cOefTudNT*k6ddVIph+ocIW}p9eB~*CIB{Cdo5!ZWtciSyG&3H^!lST30*>W~M;0llR|9rDZ|q+>C-jGWi6!POraL*D4A`rSadhqY9V#+63TV0~j?thyyV%B})c73z&$IvhW_}QB0R1jGQxRD$f{U`1Wh!g@hf-%Bajdt1Eex;_tv0F>gxTSAHaDY%$f(WIa?A~320<8_L_ty=C&;H&RJ#X>jD>HmmEsQpp;fhu=i6b9r`3o3_s%}FZLaQirGw!>!>zi*NhDPR$Rs;~Nz2YT{Bl&=B_Q1y?_T|E+*jppL_yoPURhs;x^NZ)S^;~?1HplI1*OHhf;Pd~M)kIfx#H8n2~21o#E^W;FR_OpNC*WBoUJuhe!#?3cPCl7LV-sfrECc1)ZV~yv4d@dE5URKAV8Ab&uh?gdnWEl>Nl1p!5Cjo)F64FN98uWPUW~L^q9>0to&)Sg)Jjin=~mGDt}de*v@ekS4rv2MPaRnz;F{?P;iuL<@J_Qr<sl%L=324ny+^e!x$<5w!;)}oY(KTT82%>3(~+oLff)^=y=PY{6Zpsy8?&TBRq0wgfPMTSIsS7n1%hwF)|v5qx41zLwyga_-R5z_)!bYVLYizTcc?{bd}|@m-|pDDJXNLoFPtp6rE>k!Hq7Zh<|u$v(E?sIs9#JAq@>3cvqZI;$6m^<BwL-Q=Qa(uTRyNDnUNWo%j3Dn!=%q!tH?+-sC2%2fQb+$0FozP9DE?Jq-w$L~Sn{$a*~mG3{AzueUPFGR%xOc~fEb4aT8DNZMuQR0EmDR#Yn_!V^4`a(7Lbv<%_6{g}=N2n|O#9cqQo6RR$x{?iQd?K3%1`ZAuPP3-S@R_bn(Ymi{9>@5rE5FDWU#GBEt!Nt>Wf@CAy8WJ@l5^f$O@10*6mk7IEeIFCeQ~XAWA{KPp3My=6;@|$Ar(P*UtBli5W)7+(K%~=gK##<P5{E<UV61V5JAlbW)`~G_u?Fax4a-aT5GWTrwQPPo!dVU3PBb{(8VatU&obJ@{vAOA2DQUZxFBk&2mEaKl7DmoYYa&AXV8zdHaRLyVgjr>hudy9noP!eybRrdg)7OowP9j+0-*2F%vgx<BY$TMqAG|V`mb!JD<jPK0k}UB`LC83z*_J>HDtTlSxR||hnvVJ!NMv*D{)?|TT`m`e<}fLyR#N>|L77k1G7)3zI=N;`mDNb${K{6o-PH;0(2yUzX43Pvsj^93O|VH5)3`W88SbVhO=r7Sg{SiOmQKPWgcurZWOV5qQcc$BTv=kUt5$gJ5q>9j}Drghe_iWlc6`nrB?+IapmCAa6b_Jj^i-cKF@DPsX>X>vGXoQ!>}T<?Ua>k&14RN{!+SJjDB7cw-2(s2}y#%>%d24>2g{~nvywr8ujs)en3`{2aFv90D}*RRDjWd>A1t7E3aIUDj^!8|E-ntTOe}czqd9C{zLc5;H<V@jZc7zZwgKDq6P|lQ+PFyfB+nO=LS1|qyWS{?V*t{n|P%t(+^{D{t3+>I6y)0nQRY>OkUcgfKD8Hto;t?LCr`Nd%Uza0VYaCBoApT`ob|bx7Mp|$7Q1f+r$R%^_$Gg_;KY7yC|#ynwc0#kHuL4%%HqQZ2~`R5a$HWExjSd{x@2JOgxWB#OHt@W=|fv*gjR~S%{<oeHI${N|B$qh$yc*C;u65aV>u#tT)!PhA4EfU?N6i0j9;IFX7y_X>f--!6=BJs%mhrFx;0W&0lOS$%VnObvWe;<9mUG7FHhf7IDFFEDa&i$i4Uva|&=StYBGcsx}*#9h@g*=rkF>6q*EDAu7!V!Jd0X;jE?}4M6X5!YUo)mzJ$(f-|fKVs<@FP;6Ng3g2?$<WdbAGq9KxdxE-WScL$SDiIRSbJS#o0A}9x(z+#KN1W|YF*;+pyNQ0;=rGSw0WU4!f+S{eM7b2a9rqNq9w!fg-E&jPbtU3lk`-S+-tMQs?Wj%Kao7mR>z6s<G~K^1=TJaYAn+&0U=HWj?wq^oST}vU$k{gxJJAJnP(P5s*d-ugh-AKonIOL2JaRB4_z1HPMaYYV&%A-7DmUq<uD%lpa}hDmlImJJ!ZlZ5(n`Uj!@!)ay;dNs2LMZ#JnFe{CXNNj%csZjIH>73R|TEJQ0dgxaEwU|0utS4LdTASxR?o=Wb0}ZV=*eN^Kde`+EZJ4VmZ47(9j11fxE-JAd-bVGo~!UI4Z{XEf4y1KWNhtW#z*SHoa4a{S#R-*-^VYPo5c7urr=q<R?rubV*PzKIadUOqT-1(`9+?KoEd)SeVD8E%or+=8P--b*&@~AP>m6(>$^9D|NAa;de~L%{d;+`bHCY$JF-}I&^WppGAoPDs$3%XP&&O!f?i;CyYg3xfsb%=VTJF5m-lG5RgSzm{p#=vB6!>@ra#wk(3hJqH46?Bd-X{B+JF&>B;Q?f!*}eC!emxf*D{|5~;W8q>o9^3f1yxz+9-4Xk0G8D3eSVyamXkg&_<_I#<me#|x-PF1R-$tEsA|c7;_0%0#JH6XC|f&8x_%P;9qU0bCAqkDj5qa12j+GmSOr_bqb62<_87;*m~3LW4`sikj%_5W&ikXTs>}9wFBpf*94TNvnuM5fzTSj{$>O<Zyip;J~aJjML+EMd`Zld`hFO#q!Eo*wU#M)3>QTwi_4)DQR2;P4(d=62p3{NEW-;Dyj|S>}!m8T`no<J3faA??@AiLE1_)#NeO`5IaKg_zmzJF%jzx)_NI*0a$n|?Aio5?)1tOSE={6IWJsZwLE=*y*0e1R43skTT2$2*#GtZatsbLyIU8HYcI85^66k(#ElrUGVW~W52D*hz%l}2Pa0C>AF1k8I(aZG5>@2s+V*!S6~6Eqe6>Mt*cT~{=d0xa)e0m0RWoKU-Er@g8=W!7!WxNzFw!=1QRBsUsu`@6u=tBp_Po#_@4ErsAxj-`?Cc`##_8_r0q0#B+_k&qxD3B`|LNYaaX8R1joIb4EUPx8Li3*%d!H2#uxSG^?OnXP=&%uda#U3X^b-95ZO1_6gls(2!8CR12YM6am}shx;)%@~G1<O<pI!P!#5!-><&ca^)Q3gnjKYX4g5U>c;*}#>UOD1H8-A>159KV#QiaZDh8!Nk8`ySCQhF$;fQ)^N&Y-=i(Sv?+-rsDfcEE=+7)3T#Jp)fRmSBL5ULr`@{rc4@X!7ZGvl%RQ<^TD=lL`i+e_11a#L?|E%eR0k09z%fX#l8VcY<si`N-UEMxN5UBWppZfP6DaopQVWABZ6L7-ql?U?Rfs=O_g5mLXDo=dd6JYivgV6I+Cgd^OU2H|wJpwdbY;-oe4bS~Wg(T&(%{Dtu>@z!%DIOC5_!;z2CJ2Nwod+W7>z#Y=)Nn+NfZ7_QqmFcLh&ZHwXXB^mh>;n`j);t^Oxj7BqkN>8$})%H}#5TmL)_mT&XH6>@k7HSLQcgf1c63g!V4F5QvBByr4L%H5#_J8?tbDWa!hwoTtVeh*?2XZU4(!J+DG(*hkeu51+Dp*t?U8rstD>jniA;&dt!8)D`8u&!>IN?>rP$dvC?>G`|2neUz+?O76v=xZSTby-f4g_{-gj-2R4;ts9a~bOv`X6i0$jdt}A2S3>uqJ_%<~^Sh=4%MNuCc)Ls2aBmt8!0{c#Du#*zXAlpRb{iU>Q7)b3`dZsctFGVd?9AC(KT3$YvE2Z#ZH1-75DT@xjhWR<>Z8a79{;7QInGC~W+7j5SM1E5Rv2w!gU*2#2T-(%XgwJBl@o;TkA>x^zN@MAwbA3miXANKzLkV-ImS<i+!(pn9u3yXrI7Am(%8YK=?K#s6fCWi#xb=Wn{$gjomTIH0W3seTp3Qnilo#czURaV}{Xr_PAPMCRu~dS&S+qE2a26N8e?2`7DG%Vib~%U3*mJb{ieT%ydn!6sK1zMMKHgw!bQv~iRNRI>NcSc&Q(73idat}Bp$8diq7%6*%N$`;sHu#uy0$y?nDppg`h@w%#FPb|dax|K+HhhqV#B|JIqI<}*Ge%K~GDd;4tZ3KOoyo~cj-pJU<*P<b3w<*O`vLYiZY$y`PUpt3<Hx_mil|?inkyVS6=4CO>4Wp`fJ~YCl074wq3>jYig@N)eg!*nF;>Zwh91t8NAR-rxO^AuQ(~xy%y>KN8ls|K^f_Hm?u!%!;=0KzAe?ouM0k{3Gyrx-D4-zlBm(M?-DWc+2;*X6|J(3<pY-EWV0T9_6w*@Dx?1%#*_`2`Sr|EmiI(%w=DQ17+ZQS6>B17}$9^o5Y6&@hxb5V239Xfdxary%I{FGx%tG&p92SY)U&&YnCIg7sW>c@RNA$r3hlo1QZLSuL)fI5X)vmG%?^Rr*HWJqZQ#K+HG>Y2RoIpKY;Yl_T{$bP+LE)ubY>^Li{GEz^l2RIa9^aPh{1S!FB2gZVjA^aaKhcw+^_J^nh60{sULBOrS<M037G1tvzLzAOknkkQ*ADoH{l?_Uu!yN>H?&0OdPKJdjQGrmVI-%rp&lE)W-^Eu+N&)_B^0a9JM+6K4c_;{?+4h`gBxsVKk+Q7-mm)?9drAk0hr?&|LSP%AdY6=lbYhUm4diW4Mg}h`J(1p=z$L~|hbm7Ci>LRyDR9MYDZgZU&l5`clJ4rvg%klK3<m_+id_WhiPpT`&8E=z<%xeUcbb_{0j-uw__Hi+UlaD<+Kd-i;pExtLhR1C`0?uTzJ|P-Z?W_xy`3HQ;ZAg`&c{F$7(={@<+)lU_>SP7Lu@%TZiS=Lz)0B(@|8eg)rMDXiAU%EIaQi?@vIVyYs&yp-niIRR{-wt-R)q1cL@yPlGPTj4k=nBgJ#*@&3}Vz#-cNMgzWmJcOg5NBcfV8+DY$30y#ykI21XK;8z^wV8RNq3dJ%Zh<TBAAAQ_t%#(p+>NfKSuc!{_a`l6H^~c3@FD)##GZ2?JuCQjr5MM>92_<|BKRQn^_4<JUsK`ld^fq&<3ew+*fK1K1XbQNf@q&%~Z$WWFEK$a>{ngB-+g^gojL&hta8-aku6B4*SftF8_s;~&;HJH^Wa@*@<KRz?VH>gTfp6Ze-Q49V#nz~%5AyJiA7o^T$K=u?6W&@#4HNe`h}pMh@hzZ87Rn<<KMhx^pWHdN=s~7BkM6pLk&l+W(82K7y~V>3iDn~peGH4X7Pw;5KJo=td!CkVPYY4b?1#KVditZ)A{aC5pN)D)ezC7LEJ`vXs1V%jIq#MT`7KGN2YIn2iRHOkPyX?O%VJhaLVe$zy^-Fq2F1Ic$HZld9Sva%?i7q=IS#lexG>Ge!tZvX$P4g2mon2iEu-4iG=XINvU7{&ApZylPjK}^iE05yM{G^HPnS&$D*sfucOgGVIE72$Ofz=?Oe34BV@pZZ{in&R2B!&DIQjzVJvAb%@#iit#lV=qLT=Q`K_ma6?pDZ<aVZMw7)2kTxgG#B3JOL!j%R4B7zhJ1_J3n;6mLQ%0`8xLkl`YZ4rv?pUE};Sei?|s7n3tx;fzTBHcnI^1ej}L;R@en&u+BE&$T7q0+YZpm@BAm#SM16;s!GBY}M1*N;>MM%UW5H21MbUto<r0i$$kmp)-4JptbA@2As9@w3bkQZbBUs=6Y5JC+qJSa+O|eCEu_~v4yEgL=UEw&d%&Nq^-mpeI{AKi;~d_s!lO@<ytqJ8`N*OkY^FPoR}ty=RKJh!aGb?EtLw6(lS9XKEfZpcqxk~V5I9P`Xh^-T|^rk5uJDgEUc`g)Jg9k63Mize$Y7gq=zr|9t4|ouTeqT-%RKvEJt;i`OgHalyQ0$%@De1ItQb<;BiylYc+Y}r3<}@IzUf*_~#8_x(2#vjxJScIz~&XsE&ldret={#2jE};?+P`FG=hhtf}x%`j<ScKUzUxzpJe`NxBiqwL;_<3;-${0AwwrPr1hXcMJ4!(ioJ!a5S4oFxh#hwn11+fgX~^HNeJ?vq|{m0fXl0EaP~}Qb#sa#5-&hm71=pDYAz0IX^rn)|yH`L2pn`9Beu!*$y&_8CC-fyIXyRw~eI2IpbuLsaom+f<dfoAEW$EQW{kviSAm0KuBo32LfnQ%9U@0Aqu#wtdqZ5vClalAxWW~Ice(;+3QhMkw0LW+PxPSMM7~v41Y;S-u+z*jHgB!|3ZNB(a)?c!-xqPcY4x!u?c%tO5!aUA9}HA&cfIF7*MC_)wMXo2@b?H_I;-Y-P5tbHdPDs7@NXxu1y-_oun*>7t<F1piQs>9&VSr)PzV`$@m5w3kw#6Ib>3kY@v@pol|v?nkvOV+Zs3x*GNS0^&@c?Zrt)}26AK}h?Bas9-s!*nqt;=f3U{kbi2|&ZTkdDMI<KKLZ%!9zQX9-kfRFA=8cJjZkS<ytK8A%ps(-Y&_HEq>QAYTSc;sYIHj*6#+G%{)y!~)f;Z-*1ZRw08p+>C;KFg@>q8izF8WwTA}@07Hvo3Uwb;jm?#9Y$Kh5W?Z**WdLj&2#MCJ@{nhP93%2wwbY=})3zM*SOUa#Q6y0R^$ZhiAYf8?b1`bH3^_L%{m7lgzt$d5*O1XQb^&B;hUtf|B{%ZOxHY*ejh2XNXcfM=mNuHcZ*b~f9#0wJ{_jJ_;QKu{fbD4zBf3D#;W$h=X<T9k$7xXJNUL!aDzM|a5GHRz+kIS;(9Yr_Zz#IS~CzBc=KJQQ*ZCg?YfXK+k1@(i<JD}_So_p6eDkti<K8W#is+sSENaIO&j;B&ou!#NF<Ug|N=AX`>gQ<G-^;<Lg&`hP}qjU*C1odM=dPSm+AJgU5#iKNPRBCgS}5CE)N|CrKnlQGC$_2O1gtHM5%%l3a*mdQd7h;HF&6&OEtPV8~stYn=`3ll$%T{D?v@I_`Fl60xo>ofXry$)9_1F4pog7o2hbau421_}7;c3XC8>oAy^plTRDAJ&Q|K*AHNYoMBm#xXI*f#n<3Fs+?T0j_*oHO533uBN8Av*qZbfos1-SsV2P<z1IRHi82RLCn;_(p^UC)-3tEGe_Fb&!i15ObBXKT0VuLCu0XiE+}gjew|hxNn376h=bLMQGa>z4?K#3$NEV>#oQ5|nqo%pnPWfolT5q~aD)q)688=hNq<8%hu(kCigyJJiINn;KuE+2Q8S+0(POmgBs4IDhfB43`wY^6cWD3?+@(Snp~A{bl|w8)twwMYj4zS|h662OH`NtRPVhBa+-0io&q?+UBeSM+=x&lV2&>g|Tbtew6|h8p@i`gI1P3b2R!lE?N6Y5)7WRH*$K+m?gd3ZP@T1wj?D${}#_vXkveH*&A=hIzanmXOCX=8-xWNNDq|B^(YL5YK3=s~V8Ykf3ZFz6(Z2)lHbYmOv2{Y6hju)1Q@^m%=>VTVkPW7JzO#Ntke#^rFh1?7hGtSmW041(xXDb$#UU`^v;dG&doGYex2rQL3!j9XnH$TMGppHR=D;zOasEpL}j}U$ygezfMo(Z-`RC{;(PWZXg*B}ps@rfyRqRc?r2v{_KsXPTzNDxZ6#zYZ^ZZ_)*KSu@dd@n0YK~fTfrm$tc#t-PC<j+M;r&Rcc@opz2I*59QjRzEBI#^Gb17?Z*#=^=$AeKPz&LIqj&ZcH_^8r1r*y%1YB_SF6#^xC8iN^qx1@%KhLz-#Ui5f0agd6f8D=fEXrcED&md;v#!J*l2=Sf7rw|t852+=f<VU`JxyUkV0NN;W%NPg;L{`MK8V2gqRD3RPVT@;+*6fH@bmP=AaVrEZNgcB4l+^Xk9K1;uSlZl9cC7k!wBLcT#!;WS1i|hq^N0YrR5+3aC<Xyr-B7LQ?ZUrS%0?7vt<lNXlHDsYtaNBouJuvW=9t|8K>q<TsjM(0kIY}W1gt0sjxH_0;CV4e?^_S_VXrjI!eiAK7F~oZ7suM>su2kyThrG09b$%hSs<@<4pG5UNBx+(pFw?QYO<~JxkDGB70vxR9E2fn4d^K3awR8ImqTN;X_~;&Zzl(+&ip3=k*#nH6j%@79{niObcSW`ieTTM0hWveWz-+h*m2;G+0e!Uc$K6HuxfEj!9ccpGMj3wnGcB3XYL*h@KugYv9mMhjs!|+<M`93aH^IeH6vlZXo`V|1Aw)tZILL59gdDj4pjQJNC|FN6RS`EyqV1uA{|VN?$lfl7E0{K58PH&k?D`FNmTAP%uBmKTvb|r;+hUBj{dyr!)RL*K`%uTQ?J@wT^{OtfQm^k+>0XNFye9Go?uvUZTX1T#pjstEAsWj@t<5;ALUKM!K?Vm;ER;+n;xk`SBG5@M%t!#*2n-^K@eA2WSThVR(#+p{04MkeH;$vH_8zxD;hymKQu0oPv5`NZdi94=#Y1zD+I=vAoe*9l8kZT`P?}rU=~$cHKPnJ?H^-iWEjP8REC8TY9%+T62tb5nqyck~f|F09qLhb2-f%KQOtet@NM}Gl0bhGsYO=<@S-AlR;NYotsT_Jn#?^chVL9fd)jrmOvU&zj{hPVWhdqk^)|(^oQqBcNuN^s2uYe7DlCuW;Qt1R$em!ARB?yzd|0M!xBKvI_=EL!jw(4MU9E<pDc}7kjB3l&99<_yaP{&#a_KborV#}ZBrR^Vg1M6r%VX%Y?5?`Sz;;sW-E|L*Vatk=t-rZeLeiEwRJvW1GDF@D%<{08I#9E33Anj}wcDAb%XohTdUg<-p2!S^MhTHri$czd2hC$gVh}SkD{wSp|f3uh-NVK4=o6%3>sV&|3%8#=XF1plpsNn0a=J?yYR>S#%Yu&M1>ey=7Fh=R|mQbLikR6YU&svEQowdqCp@GnL=*<)RCMbq=JASPtjMV*TiN*$hOAJ`1dZ7O;Bblq!4Pe#ISj|Q%$d^iaeS$dSY%l4%NQUR!v5V}|timy`5?8WiEiS15*cgTVXNy^<Dk1Z-IgQhBz1S(`QjG<4qZGR}8&-#?f1p)4JLjy#>l`0<wfU3;!w20a-Bt}M<o>F@=hEztOYV@T%`<0W)WHSK&FcK=jS6NsfGU2S8T#v@{mJNI|7`;<czPmVsXCY;N!1f-Xlp4?)!XI~F*yk&Qadn5`@NIuzY$yrqHoW(_i?$Bm?G4=i>!Q9#4nm*KnF{>hVl{4AZHGBQ2-{P3;CESC8|g9q+|Fd*!zPH$Q=4xb~H{8vZ4oq7ZR2y(_|8H`iR6Ki&l7>+G$R@{>zD3HF3?4Y|h5@)D&C6%NgI%7810i@L+)pWstr*eZ?aN7SXunU}2&uk+Y8F)#F-*|4T6YG98han=^=`Y&_0C5(|RxLORyf5_{OJCMSBFV)j6LK3ZQ_L=d=O3VrVyd;l&cAZ?U%>7(jHEWJWzJ~)(0Jx16komE~v-du)7#deR47_x^J@u8ZXB_$B`=+fMnb8+hqOku0u{q!#$8e{FIy1A&(Px+hKI9yvxf3O<OU~%UVvYt}2XHDXMR_akw?cNLmtjSpZl<^pte9l#4h2e8+9&ZgKjCA09A@YuPA$5mD*R1QWAjU=XqSOUwo>2~7^2LP9v8kZv-e#NT3=qob1f8OZrb-qxk#f@BiIXz8L~e1^z!<JAL;vIg&qO#IRWUphCw6DDhfZ|8PKM$wFkTOdnKpBj7+x;41#s15B1+)%ds=;{P`RL?StAf9tC?#dUuB^Zz{<_M6u!!}4sq&(CHOw88@5I@De8DrjvhjkcwgZMUs-g+MR0<c{hQwc0)9q*{*J9n4_#bhbXQl$PsQ?XF3sBgtjLlDJ1^|L(BEUgq$qOCuIr^?`KNTAtZgu_<twb^jG>Xp3zba>&K3K!(BmXM5y#Qe)~Vg0%zK_0#?~HiLZ7Yr2kL=?%(|B{^Dht_h%u!Um*pHqLfRm)XN;Pz-{RxKrZgN%82uctqW$y~>}~W|Q%hrOtxuJQDY?8bB_Rg(5O&{{FV}4a$5)3SZ`?m|Foq|cyGkB$UWRuylvc)k+J|SZSBzi-UM8=C-fcQs^(NHd!Po?^`ZZvGW1Wxm;*Vggkfiv8<G`1av&;&v?<Q!{*hlt=GkEGRsbMJga<58nwR>}g*~?|0%m&Tjv?q!Zg4XFHNXQ<lB*72u+R2dZ?~}m-lt~d`#0l!)Q?<;^_kc)jxN3!9d?UgsECOfaFAjU8q(@iZcX(tG1?aIa_BaM!nqkaegg0taC>i0EglMbN#A!mkA?wlseLY#n;~ryh<=Abrl~~|>1H2ZPYs{uYmAK;khaY7%3Nk}h@ua(UL6eXNvWfb2UoY9PP083T33b=YTpT0-T8G@ESWAc07Dja0n!@2|F_a$41^?oajY)UYG^K{GX5W+sw|Qfs)$xF?%a^t383~n<MqQi*l%H`(NdN)$*jE0=RsF2pabYb)MV}xOcn9S8S+UJKnWMBW{~bhHvP{w5+2ikhmQUQBgc}~y5bZh1ObXQ1J}J-ypO6NF-qAn#p+<C#j{n|JH2I7FRs6n`p$0qFmD`o!J}L{+0HIQ1DG~JSk<;D)v7OxPbN(7&c&cG2Ictz|7s%PucNqcd|NjnBV;UC{OwA}j=_FQC&~{#1DiWPyxS#`bcFSv(%Ooh{4@h#f7_}6!`-kHcrGVcj)&gQ-Stz0phRMAy4bA`}%0u1>*3z|@CGDafB@=l;1iCGtD;SjxXrMp_KL}5+w$g!Mi4~h|d)m-lIoY9l&f2f+^yHYLvy&3;MAJ~d@x?a|OGSmds!H?;>*8kgPx~lw0a+d~oUnT$`f4`Qq(5tnY48QK#AF#DkL_|EDh$TC0KUnyn_>zn9&|$JE<1@CCDfBA-CU+4auOr1?Pm@hk+M%@tC|&P4Ol8t1Dfdu2ZFC>$yIskv6RILV+4p52IDUc6g^b}o~nW6UjeCip-Xe=MZo(a2yAx)%~&Q6Cor;S;W^PH7_JJQo{CLt!Cu^{<g07~LaL~@kf|UT&1m8Q(Dj7J*BWxc5jI=kWwsf+j)Jwbbf9?_tcZ}Mzn3&&GK`6rMS!=kqoxwdL<r5yLU7NB)u=19GvOA7{;k5V<LzjILliIzpjpjW4l6y1WSjn_B}1$CVM`-pQ_cm+DsFOw-Xz1V+C-{u91ImgV@fTtYbcO}E|=tlydqXL^3mE_p}~p>W<L!;m_;mflacQ`MGW>}`I&~fzqlABN1cToajZz}69DM_Q)}%CvY4s*9USV@?a}s|=BWYNSlV^fk9{^wD7)lfC>sAbkE&rC=NNihUSEl($hhV9|1p>usBYbN6!4#1a2aBC-PKNy$=nbO<12=2-CSpIA`|dxYXqE1=6ur9DVOP(Nw`dY0FV*5epL_nfbLa~8_L7}{KUGcE;#{gXs+N#2-JSAx`qV7kf9<cG9F%KYjf|V7*nb+q0ZPy2fBK|rB;#O$ZIdg`K@C@NwK=tDbcMnu))m2#m-2!e3m^9$270nASkG%#kh`wD9_CSR2BnftncI`eJoOr*B}1(p*yw|EA^}{t;q!7vLTEPe71GJ3u>bzj1UyEt#4*SyL{|AMoYwI`%*4u^q!o~VDV#6l6GH=kdyfiRg@)y>+P&gjl{5)P$kSouEk>oRua#J6|{q4Wt!J5c+f5<VH4EgXKc+_s*K<m`nt*Y>Jtt$1<Ris=x;ktI3MNHU{)8+$qtP2(pf8#Koq~nh@*hETfCy#%#CzsxjiC0G8>_!2H5QP_%^gHmbs}|<b^``&35ON>0jZ81S+|Mv2IaY;-vi^8L|M2Sa=ZJbT8(tg0eg<j#<-yS5_{10{oEt$Z10dn+^fIc|vViXfpvS9sWdT!uULw2js5x*}ACxQ-sNchdQ#7^G1jELHDX(<$`FAEN=W#0{AOAyU=luM_MUD^_8*d1<`Z{;hEe@4@w~cJB}o1IlT!Ltw#TO>kla@%7-bK2j*76CcHK8_FSEhd%_ItiUvC8RC)M?sAqtVTLta2fVB~+3m15>L#@C!up2$4tte@}B<jQ*I*7Ksxovjda%nPf%5y52zz$N@_msu$U|26dZlWzX5u|yj!Hi*Up=6__xWGqF=q9zqUIhv&SGtOlb!qJX>D%T`{J#^{O@EPihY&G-^@<YnCwT76)D-SjISZCd-<M2j*GsX_a4Q6q?}wb>H5))|oyBWTDwVFp7o+I-M0wAURjnrsIXP_Nw497GA~^Qo^89I5@*8a7b1)N#g^!S@=_t}Bem><tOAg#RXLK42r>S>hAkvpWTOav5*-5vTacwqPAYS{ojJOR&ciqI4dlZ(l6<MI-v}icp8H`$RFGU$E7J};2+<0bGqtw=S3q)~5A=ZtzPn1>l!12Us0$X~{cgL9aP@>4lGqcD%GjZ=SPK}AnIn0#0pJ8o(wC?Y(`b4WdH1w%V0cpEtansEt21kIVZwkQiBeH!Ws#8$#>WcNEx~!6pmOM39F2Ru@^u2emPWZZt+RrT2sHx~<FOIe0!&8-B*Vlb=G-2d;7R=7Ut5m?6LiZ@neo8_I+0Sd^Nrsr&0$WSKOclo9fGwhgHi+VXkuSF9HiI|@_pYv@Z)s@<rSN{W?jnB_+5k|C__@8)3lb|Umnji%AV59=FZ6m!P_4E2ca{#wHD|6I9)+g3CK;v<wy!Mt$|t^Qx2Hz!V(ct3xI8W*wiH!G;?<GG>=A`HfQIamS{{4`JkA&M4Cg%79evw>ihJz}aV;KM@XJ#{*;@TSA(2yaFbznrq7Z6BI$m3lH^Y!7UCiu9$$6r0bE9gup+6aDbC34Z8a4Vh;Niy8?V}Qk?-8!Zu5|XDOk^3&u%9}Hb1_v%Xsb-<0Di)s>vNY$3f~&$?!#smVD{uATXUAjY9B7g^X=72V4}Vi_K?&hdr?}s?scg>=ckyNJWdzr&P%Xp%fK*H9${Wt=|JV*Z;L3)-j~bfwgKnBD`xeCZls7d?JK-$Xj9)2i4vGl(uUn9>lAGUbfP3tT5yT){A=W)s@giqG42i@p+36t5psp~h-Denq`fL;fehLNijGoUUX%o-#EXPfYjcY)?&(M*JiEz%v#}g?#EO1beL4Iovmy4tgpU4N<M`v-l?!g2Q+RqRzrDqX=Mp10D(^WKdy!=d7UI(P<8EE`asC9)Xr5ve^%6ILLmT71CImaNtU3J`zrg|1Z<w=%Y&Jv|m<(;e1{!DKmHUPr)M@x(@KG%?`TnucqS7vLHv**MG!mah`RbOKjG=UWT8lC!gUIG2{(YpqW6i;4Ar`S!UoxxIR~`gF{|i3HeawJ#4$$Et)OA8jBsDkMI>Bp8!A%RY84nPUe?7bY5>v~9@Z#%a>sb+b4b{`m^ocdnDH>F&Ns=eu;85T2=83(QXArZJfnOQ;8p|f072bx2igBlJZ(PH#u0c57MZOw9MABDluY+P-smaU+cGh5@$r~tTa~q<4qLCx*;6#p+LG~fRn&MT>V!!FpL4<*IuxP*vv`w&Z$bshzqfj+Dkq-UdsJ#{kXsBCAPzf>hlLn;Ey{qw^G}yU;fL6~rN|Oh5-x&p8BBJBAe{X3(RBO;iX0g#Nr!B#EGzAuMOx(r^@HYx4P^ztf+uG9ARV$;yzkd3IB^vO7@+7od3{-KGrcd`)prRo)W|2pl`M)-hYbD4T^%OIikUIbjJXC?Ia=QMT!9=rL(SY3&3-n`E1kRVMRF)5O9Op&JLA0Q%*1e3U<!h2sOi8Mf_s2Ckrcip0E1|PZ>k>8i=|`5Ck_nQM2|4z2F@rIDiAEiPb>TZe-KI~1ZO9EWwHRwJxJf0M6a?Yc<`rYI_W8jA28<SDh~@CnqU>DP0mcEmfiCLwV^N_@{O2-@pKvR_kq2tXTxk|zW#A%3xX#8qQ!t}TB6Un5`TDOKwD+f?lho-Do#Dvp$vZ~2`Ovc+g2m!(?o_d7$h<@<xH7byovCSb6X{*Bg9Nmy2BYw%`rz%n+BrP>+)1uhLi6hRdy}9IRaFHr4sZ&NfqvUr$=ytOx21z`wd!z`L<t8}G_tfYg_As?fI(dt<4e(9c<zp;0T7ml_%jZBcMbNPr~5B<_^Ci_!4Rp9P=x<#YmxMYj~lh{J!|c?Mu?5e168dN__NXg=wScC^IdSetg=~7h8c%1y+KAR8c$Kn2Glsaxow+g_mT33mk#m-QzGd{r%;5jgDU9ct^3x~NI&`fAViD{L?bf_U7mONcXLcxQi~BuZ!`b}AEX2-O>^FHw1rDF^mz)N0KSrAYmZLj3+E;un>>^#lEa=Cx?y+|Gw}OtTv>XQ<mO{=Or`HSv(-ath(rmvg$HpA4d&RNuj;uI2#3_j;tjm>Mc2+6A`Z^ow24QA(EVAwq>Pi06|jN#1VgL`_UjmUG|DH(&wd2l*BWGk?9)Un*Xfc$P)$lG*=zbZ%>s`hr>`pn2tS|CHM^^sbI!@k%6=IgA)ryO<CIT7XV<5Sy=uX0{2?O3<=9OMimjc|Fy+zRBSMcp2)04P;*^GgP{%gEp;Kn}ikXd$Yz1(fk&Kl!Nv8jO-p8nE6cXTE{$Eg-j0PO~-NvNLw9Rq0#knr4{HFb@N_H(~bP5?Sv;WYZy+xH>Oq`Yqgx-~_nkTpgsc@yr9V(^~sxziTD8oqf<GYHA6_8Oe@?mzwA!s^^rg$rBL9aOFxtDZ+rRPCJb=*c0Y1YISxP~p+p&|35Si-tzn8##!=WrY&D1q&L+D}rjOD$<i?e~?JNoc8;ZGgq}6KYAx1qipBs9y?`ERbfxOzVx9swx+a01rtoW;I*t0}v7e*V85$HTYH`yF9IsWsM%oB`M>P<m`7Kb_LM*9k(R>KtF^RbskIx=xVkCEmT|`#G0nKb5N|<J}xBK?z!S4@le_sfR!Rc<L%u2B}26ZQg)k~PTYww?iKhlpSto%V^D8d2C6&&Q$6BB0!_|<al<<3?It}geictN*S>u<V#lqYRwhU7#=SeVb$W>CeTX2&SCqv@qSOl$9bB{py$KN=S<ec^i4*lAXDi7%J~*_FL>)gi6t2*688tao<U;u_PB4J7H^4tqD15m_?!`_YK}uZxV-2>PDM5oTr#l-qL)PWh_%X-iYR4*->D&?gY|D@4IzVaxH3AnVj>|4r#zaE3S}(uMQrfO$Dz_Rh!k1<X;c`=G4rM$@CtY`F>{o&@AG^1Y!kSQI@g=XWyb_S;s?(@k+Y-I;_E-gW+Ki@bE-|C}Q-e^{hm%|Yr|VUoVBCB|UwE&BXZ#R$hV5z?0i}VpCU{Vnv#n(!j%LhYVc+YZEjfX=A;){G&kpUBpo-3l)gNccXQqet7v<JnebACkiQwJ{E4!QTJ2=*~xG<o?KH%!TdQx)4QOy$llX4f%-6Y6V_jafuI54J%-dlJTQ*9r!BVMa4K#DQu+qCfwB_6e~sjfH~*r66%6k_(fR!Dwoo#Xtg)%22n@&kBk(6Z2%v!sISIum_=R|%6yYuwTh5vCq%a3K+@w1+!N5CroO;hPLqECDQvipw^11$De_dqvAkRmL{MBp*Kmp7;h<*pIZ-766_?(-#LdE^cr-$-zijhp3%5j!aJwHb&$Js)t~Qc?kUVV;z6=%NB^AaRG3E*g&eVX*R;h?n^s3!h0?%nbO)RSp;bm(f+!;j8(JxyiPz}Il<!AmxmE++FF%U6ym%n|7xCL33<>792moqY-r^?_X>jZ0VjeyE>Wxpg3_%R-LRWk@L0U@F<|_qqMnQlD~dBc+xQj}Jwz8*2*;PC3J4#a$uU^htHIxb=pI~BY2-X-Z9)PUonz!5%{mw;gaq{#Yc@y0{6A*4XWRJ~`TG@-g!oPff2Tj+Lwu}@w(_lq>mB$+tos2PuzlW`^A}r(Xg~c~Ade7Fe*p<)(@g%+fY(I~1n%|M0s3FPS293w$9e*D2K7yZ9s?lh!PwmOCeaOue~eFndE+{pBaCR#)>+-l&miB#)N1SEWiRN~pJD2|8Jg+Z;vNQ)8CD&w6PXOQK5nulF&Ff)4dR5s`HmRisk&HP#4r6M1Mr*>!oDkRtM>t7I_y^A$@VlU|Jgny;VIW#7R2TU$&Xjq)gF^ei-V*Anq#0$Xq3=vwp{LqIucne-dfL?a|Ed(#zPhkU7;(B=@059FI`3c-x^N}%d%07L{}uE5qCYO28v+k^$d9<gAp^c=p2Q6e(0)two;8u+N#MG6P{^MNEm2J@r24j)`{I@QZ+x?RHbz#q;ldof~koOD4hKAAc6vk9EU=;5hi(AGVyqUvSaXHyIPS7EBddh6@8ucb{vbL{(57%pV`fr_jD&{%&+AASCWJheBR;N9Vx7hs|1OLMlY19?f|>4?3&l_s0Fklix>h;phSRzo&mO!#>*<xzLQUaxs~Q|>;2<l`P2DTyrUA^tO>PqtCph+@?*3mmdBY>9LwPG$&g=)!sR=zK4mGV@m3`k)9vI^oX2y&u<=N<aRX!FD71GAIoDMY7F5J=Glt7%AuZ=j8QyI!7!>8h1?8PqLlWy10w)a(91BkFsp6ur4otM0D_nF6Z$*j+;#B+v(bjURZ!u_20B_|0(SD#ar$FtSlMNP~UB36WN9vaut8Oem=jr-$RE;aO4ki<kj1kQ>S9o0eo;35RY5EdtuTBeF_J-vyyM?Ca_d5p<L;9WC&6*+(19~4Mdb#&_0UI>`cJ6NXB`pj^5qH#n>5yPPm$7+vmel-sRud8^gmMxQR6C&Yg@?o11Kt<$>AEV4g7#f3TKY!Og#A|)P+d2n%Q=F}v)vB~^v^|a!^%=*Ds4ILC0Y5E7n@ci@=-S(DDn-9nRCu0Bz3E%((Lq6Oe+-h&(v3VM{+Q9db8B5Df5(IQ6q|>_?K&}GO8R`t*XnahrIXlctVvtQR9eJV*6e0O%=BzG`?0<FIaiFd2ft744$z_W`Zt6H)5<)u4Vi8>r?#=b??m{7jKW)6ka@&Z<46Vm&H2}yckRg8L`~7B;Wyd`$%Jrh*b3Aoi>Tkv%67OCsjlr`cz(luNUJ<Wp&Y9F$r2d7NPJ7Ndd^3X7L${V2h0fnH=5=&d`Y=YYEQPG60&rV}29|5+?W57XZorK>#}u^J8YC*nvC{DXnNh#BgVF1Wg#td57@W2PcSUSX*^T{Nl|3((KzJ9yH+HzRc^U2UjJpXIJY<gvo*#e<%oh%I~&Dk=*a9T~wpc*B`GLqG8#EoS-+H;cfHFBc`>z3rJo{w%A25GAJK$*cnVg$BT68@?Pd$O(2)&t(7W$PMTLRf^QDhKgLnO#&cs27l?AO@I36_*YBrlT6cktm$hgr>!(O$#45<jYW|_-o+dNp8#mU;POib?m@qEhRh=apAAIN7<gHwdk6B}Sh=M($4ec8tyK`m$Lm%f}p$~CH-p%b<h=aDvEYB-fse0qJnN?>oc7I-{Ai?B`22=K?@~B3#IEig{i)bl|r>qz}Kt2x|7to*JD8wnvG@@vqpI`+^t6DCSpv@?(sm|5+Brl*sL8Ie8K!}J7%wMjYLn{8n88^#+VCo|bIs3DggOpb=GF5#R6oQE)K@@K4BXq$+YqAmyWm-#Vy>OLUYv)%P*l<PWYCiPbN;(QG=oOM7`FMbF0cu*O7zlyQOeol>;YM<S_t0g`du;?-3x}x2ic=vM61huP+whh9s1m1pOYU_#<A*qg@u|%rFZ(F^WS4AGFmoCCy_Kko8D(O=tKYUb@^79%vAZjm!^H<>q_-rCoTug6HC?cnR_}@Tx}M~;ei$Q+WZ~$JE8{{|JY6#=%a#-Uv(uYBaM58D+sg07KUF9AV{b<n`xprd6Q=+yH`|IDb2wH2F4Ph@5>5-3bY$v78V$zpO>Od1JnTft(;=V%1|9aW$Sy6kt(HYDw~>nn^Cq69g+vgcg}2TtO^-F7tU8N^+=GWooI_av4j&7r1RUu?S@}=+t=&Rhpuxyj5Job|WMqs9U@DdeP?o=agszbB^$JmYfrUu4EM%wLl-qZjasy$x16vLavIgv9*eu?)%$QPDvU4D9{P{5oQ`pM%RRqdASjQKbA^tjBi3v_A#doyJ%U9%yEeLfqprVUa6r08OD(pC+z_0~cn=#?@d6nNmdwQUJf70u$O?)rU;$2k~a|f<qhia#nZskHox=<&RNl;jlg$qcTr2Qld-$amNye0$m8r?7)#c)9sYv7xAJW35-GM*wKo>0%f(F*=8s(pbDWAnB*%$chu7xSuA#y9H8vcC$36FpFXv6S03V)<72@oZRt?l@LW9SnJGZ~2IN%yQPXKhPY>7+T!S#DVAimBzF-R<F0pnAxUUftbAv2hkrse!7|Nr6qk1NRc?H1AD}sHP{>az9Pyoz_5>3A*6YW`ab3iiU*w;MrDXhCs|6^8p@q;0~I3tWmSij0AgiCwRgiCn&Y*LKkwtV4!j;;2w3s9k@OcQIEll+;dfQ&-~?Om+g4mKz$|*F(keaJv*^hWY6+9cbx>TJoq_$02^H&=1$Y2T+{T0D3?~{uN8vbi-_UagE>m$JM$`b_Lb)ju_sxZDh2@RvnmcGn{)L#ufh!kkv>71p$O9ok(XcRS)QifRsiyD<$lZnRMq<nqSqK@^n+U_rwJR=$i5G}4(h(!*8WJ01CYs#<*A#AWD0cBaffDi$`4SL9C`g7hjx7daseNH5u5%%H4swWKYEt4|Ew{&p{wVl*ScV+`*|yJ#SE-oe`*%I(4+VSi>=ljKc8JY5F>&oQho@hKLOiz643(Goe0<3GH4ZsKITtrzsmacRs1Xa@lTIKeX1Bo=@m3)hWgTR)96{)49MVAL+y<`bA%k^Z{DNt9dIFB)XBB}wb$|2wFH%7}4Vgvk%iqgW$+yKhl|2|#AgcNgg+WqHpC|7btJ^(<d{u`b(00_l&p!FXd7#>R*%zl$(qCIq;lrlWNL^r3rik|A2#!e?;{J@*k^otVNx!X?1th!VO7W+oj41(vmVI=|spkkG=(;0`I-0;ZtOmTg(~_{{IKZ^uOSDUIP&!dz`9V>-g5aKha&`Q4h(-u1?uFWd&-g@BAlfN-xFdCfJ&#;I6F@PYuCK1JRV}X4*Yo?RkQu=Wni?;o+F&3MPfNpjnb$gZby+$|qR0kZC*4Cw!JL>v)Pvr&((@tek~B9lVszj9;;k>Qe3xEg`=>!(1qeIiSNuy&_fl`Pwd^?WVQLM<1<qKJk|c6>;BdY4<!_-<8ECk{#ooDU_+({vbK8ah$7HXB*R$q#Ll*PdZw58v0!)5wYw+gD91=Nb4k)z{lLO!L%1+`i5ahMqV=mHMw$FeK6Ut|1cT*Hls*<~6QeNpnsA!QklRh>;m}N+syAF8&r%kevX>R)3s4bZ$;#67fufw)<8+DD$gl22NeX1?$yc=A)$i!?6-84nfp@wRzFx;*gz)|vS#r=8Y2bF=YQ%ESh0$_L+4w%Z<7@$jxN-TUs+eKXf1evs1O<?X~HF64&x*H*RPy4tc|06htVb5dM705*GaXhfgWCxegxsyB-m4d_Jh|TP5naB_yns877RTRQ~$nzXsq2-)*zzAQRetHQ#YT8)w9-A?ArU4Ygy*+F}ez)FYz*(~+UoX-eJr>-A-k~ItjFG&vB18|tP0qjqzmBUhIc1LIm+p`r)aA%0;0yhWV1Z6ID5k+W@q*pJaT8uLuN5wJNpRr?HVHOgy#s0mR$9!dih&9`khg*Jb2c*hCqDggdseG0;M6ndnGD9|TlZmNuN11XvCF8PtI^nbl4@wUDKO|(?|wS|xSoADb3z4=XnCZRJJI?Cv8T1)HBms$n0~V@RPxrxC)4t%+dZ_4gcP2yM4r5njk58~Kp9K((qnzr;DM+1!7R8lh@!4|E`*nSgET?{c*zhpW}qm#3K}_M&Y-ftEJGT<h|C**(bP}*i;KIlH&GF_XAqSbX{u*b4lT*Wc_cBJ66G7P4EI<F^E^j3rxpS7Nm;L{nlbm^07=lqxEj&I3Otx#KQAxM2l?8tgdZyFCD6(81BQTi4LYK6uo}{CLKyNFPDPh(5T#syp0|I3EPW{)dv_&=Qa|Ffop!(w!#L~eCi-m4h(|j0z8dhua=U`7>5P`P%~~oW)Uu;hZj;-(Ql9W?L?aUP1EaKBGc3z)1RdRYHgPV^kCpl_%~a+IB9NExP_+=oTNqLOU2udc4s3j}SV#?jHu`YLkFHE}xYx%*{ufeQzWy-(0JsU8^r_XFPQVW$dCwxLIR^l6@Gwzanx#3eN#gl9$H;eeeHwG`&d!{~wiC8LemJKD&le4nXEfZSBmiKx(I-1WnH<~D^E%N4>tY(bY5yY>DNU-HT^o>yEFtIgCR7dH9}&1o!NuX=+R8I0c&Og)SzV%U-DQNkd3D49Q%kDdBA&TlS4OEDP9L8Bh_37d%G5_wKeHXIJX3in0uiTN&Qnx<Vk}-YK+EW?^Znu=`s5DYVslN2i1G7@=^Np9rJ;0}%jCwCNPakIM`+Y%6^3=75d0{DF3Jn%mZ#CLV2-;+$DGrnOs`85P@NnmRJkgf1oo3)dLnXqh>Z4;j*}Z3^}G^Qv4ZyHpW2k+AM@)TX#cpgxA~lZ3SC<u8&^*tg-8P-1Zl_q*N-~v1P#aXNNZ2oRM4S80qGPF@U&!w*P3-MUn<!Q^Tc>RTyCqRDzUKxX2!{nkK&<cW0pq-r;bkAhRXVZ7lU(}@`d#8;VG}lK#x-{skSC$m7RQU=7iFLs?yl!N~K+K{Aa8hk=^=N{X1SsXdi@I#xa;%S&l0<x#N)16bWRxrcgh;g|4W1(kT#QqEunIE)oSZ1L*vi+i)W`e!c_BLgx{0<W;h8=iMJwq=@<w^NSH%0N_U2#HF$0q6|xmlOb=Dwdd2P19;P)Oet1Go?VJS&HveJR&WW~VJ^q*Qrs$tB%%)jAknlVuH<IxZ&&7iP`atJfHCaktK<$YfI&rJPUL~_NFnfT$%zl-&f^1SjLv=R`#H|!MF<f75esmhS+wG<Fi<lrnAxs2O_>UJi#UfM4FS(ri3t;DBdq++o9IxnnSPc7>eNHEYG;XDjmyQIwJ?bN)tYyvYMvPYuZk1Hza<PT2ue|Xcj$4Ij}%$OHv#iO1d(LNh3QJwWJgiUqq2_1F%v8S%P#^*p>ik+W;=i4J4)$CxYfn_+Og(>xv5q;po7iUe+}^bU)eNpX30E<ojQ{4^i<##I#y?vOHF*LU)KO%H%subHJWXtjgUX;-yV3=G=B)z$ENvVBgO4C1Aifu_MR$4{av*oKzZJk?|5IdxTwS}Ly8RzfJ*>y0?79DpIqqHzVpB2q?I|TF&Y`WOa@X349al<uKQPLq$rCL<t6b7<%(H?zcqjj7rXQ)vbyBXpa@rXiBNtfW%qoN-ys0pWCZQ?{CkK3bRhv66D1!WP)!O7Ig9WQ060iM7eMH$LU(S;+=LwK3%jbSssRE5<pJIS5h`K90<*brs7Sky>V5iQLO7vDs7STm8_q+Vp<@@r&B)RoqN$x!VNGX117{Z@jMXL5xjfJw45O)LxDX-Zs5C^fK|<Y^lLIV3YaOP%*LqXAAtq3!Vi!7d3F)vfx;{EZ^9%(42G5)`4s9D$5jGP%XhZ`JAQBM?QlSHpIsDV9uSzJ%K$Jr$I-W2SYH7KhluyX;kw>_2)36Alpg~Y$#hI>%*2w*b@=T)Of~V3*N262W@PS|e1(=5C|3J(_xepr>mM63)zO%o?%^reB>=-JAj2)C76TZywNSFp70D;68RKOD4D4-FXE?zfCN1b1#HAG&pVi7ED<*Re<R}hC70VQNDP=c=K@sUcHuw7{$^}89z8}v*Pgb~xyod}KmIwAYmmp<0<R7XgE3n9le?-v>qM{<auC>Rc^LgGiGeUOLF5djD|Kx{<WwSf*{Q8i2MIMi|07|WK&Cm$8I4xWdjpbjRWEEa(T^dZ0BDKwLwf%^Fp=CQ)Ul*zB0P4M>+aiybGAv9aeXrT%r5D0xB1QS<8H?H1nbx23VK^X~F_$r@3=|>G+iqJ#{BxOuAWbP0;VZ(_&b8$d{0X88PYal=X{b4=d0Xm=peE0*A7zNXxp_Bk2V@q)GRAhh?A^;((hwvXrCP{-aC5CVy0AK+L+yP&B9d=VzEQ(;Zm5Z<<kdR&CLbG8kF}_X+u|X=%;yx!9(KtT-eT1MVp|Ws>nK3=S!ZaFz&Wa=TBxsh)<-Cl!*nC^}a*?TGlL!(V49EPidZt1Tf_3<*EY$oz<j8VW3r|$y-%QY94E)D+WDz1^k8FgHPQW#A)F*BeKdR7oT!)2$f%xLBE-iwqhFT%C9KS~h8Y$1LoB8a6MS?yl#}qd#Vgmz1c0x?kU;|TZf;fTq2)9Y_5*FeG5ef`eaet`hW)pQo&wagyEOCe3_BRhgL&ba~qQCgh46%xMVNQt3rNDK<Vh%{tOA8ai;p8DK5~pK_Io-)uqK#hKn8xHViYQ_RV#q3FtO{o)N~;kCk=!6tW`a9}B}`cfbTAqYPV7WyMHbWlF^@9r8wsxrG<qn|6Jp#Sh$+O3YQKB9hL+veI%6EpmD)utcPun=GMloRVvp#MUSCl~hUG*sP=xnT42bdIW?vTZ)T8OSI7OVS6IdWT>ONEagbKNg^i_rsf1@)gCu%>&7Zlmfq!lt4OM~PxlI=~v9<E9sdIMLBtcVcJAVV@TmRlM<a+-EVM?D>y@F)hC*n$}5h2TJ7sU#{Qqs9_5vZ%L7kaJm%*seUIH%#6;K_V#iurgtVIFs+Gkn+}k4IdNzhe<=+os1|xEwY}u^lQnKQ$1up!7>pRlqNBW?(ndK*U^NS5QaFY$zKIWB*~4K9TJl;(@2tMG}RD7!ekZ>RM3T{V+E<l4RP!4qMZ|F?!Eax1vO{Pe2<t@(+O=*OoTfYnU6*KORw$dn!vb-Vy4AC(<Jb6muZQ-VwLlE3z|-^5TgSj2e$Y{lE_SZyT{aN@d(jP$V|nJU_mxHLAc+nNGeg8DN>`?*krRN6;80mTgs(AM0t`Sw&i{ubZ39X`JNOrb5w?*(9kYH%sfy7lqr@eyV&J1vk&1x@ko&;6Iw)#?Ff&1Jng(82ZAX0vKdkxC?j~#3dFQzCQjKd7P8{Xjz0?#@$>`9<&X^JoEXWBr-aDi1L+)ync!z&Ou08ED9@x_nJ1UccSG^jo*Q#|4M$yXlvq%Nplpap!`x@EITLFvEy`&nL~9aci2B>!n9eh`-k3)?WD5OJvhPlECVPV7sC(n9L*Y*wFI3EI9?FFzh`861i(v>_)5*3J?wIKplZedZ720*uM06oyfH+|&%6TX=oI~2Z726A{F8SpA2)~P{YW_+>NJ|G})=q->L}F$UiBGXmAs0NJk{L;lA9HaUMlupJM)1sm5GdXlInw$2NQyCoV4d;nla*1BnwLCeVvdC}i(m5y6Gi@143x--WrCeeC4$W7Xj-9-1y<e#8T&&%h-dvDbEFjMU)kdtH3FI0wviS&z3N+KIP^F?_G4I0c>iJ3*Dq}^ssbP33i}045<&%jFxzXLUg1$Mm+qH3CWwMsjwx5~nTv$<fe{LshIaTd=U2jH5j?8Hv2nly2Sw1o0{gy!5^h3xSIQBI*D(*FAW@oq2;opHvd!>xSp59_cHyh)-Gb9n3!kY%T!q9MvW<jdr&!KK`3d2Wlsp=G5QdquA`ltpG9gnO7{jaLi!V`zk4Y;+D?H+G&@2+Ij1A&&T?^Mi6rrYAyj@tYG4EO92yEH0I*HDVhW3A`s7TDTI@JfsEYzy7#~+#cZ6#*f#-iJzNm@osMD#{dJIWqBSwr!vC*eWR;7N$s?-5fn*1;naqT%T}nu&#|FpO0&Lz&DOe7c;B-L4;q!U;`fAodQyFbxxm$_tG(!7L0#e{(oTUC2egMMQY6GAxSGBK=_&Oh%UPWQ0NsOD-GAOtng5or(l~3YvGQG&mf3K!hMN$+PfB&>_><<(YR#qO(QJEW|F9h>i)J>7{Z3jjE{h3~lV|5dia~0RR*Q%E8z)&;t_z2t5>mh?Jk1NX9`iG$MqFVI)K}7=|+jPyhe`005wFs0Uu0W<ndD$U<X4&;$rcVVpL;R1jfkv`|f?kwOx%9u;aenVyhEyXXVadR6WOFwUID4Wn>9gbQHrXLj-rF?=!v%F3f9{dCiOz*OMk*J-aCneh0bAosB9(V!u;OK>;e7UJU)9t#CQ)k=uJP>bAESd=0;RAWU>yfr1~?+oZ_J~cSwCF;jQ!H}t8>{{qgt&#^p+XyFkSKn1s7d9EG`-5{U=sF7H@;@KXIgk|;$JALf@^ur<?!&{g|1MT22K3#b#(?AAE-}<l;vGPcp>&@JAw1drX(r|OQ7cKyit~>q&cDK$o+ms(%1;%AhG64#HT}k`VnStl@4(Ju#kdwST4*?2)lf#GS%=Ex$vg<uv=u+Jl9jS=*!jOL;JS_~P*NmDq?4<U&5IwPMZAw3u@?*M0ESq|fuX&lCBev#e6GZSOz-+oDXm~oh@-`8V4JHE&Pi86JgbJk$$}~=5`TWi#fnfkElAkVp&&D$X%tLnq8}7(bQiiCyx&=V(Waoy|JMXm8?;~1l;&(|__rs>f<8aE!#<h~Ce#Bz5&d?kVYUFYe8pju$(Y`N$w1J#EiRTF3~Gbxs_-hxGzOui>~j^DI3reT&<haOdkKUP4^A4Qqy@t~qJz@K|4z1d&xYmH#~M~*)s1p3fEaHK`m`tgYOdDI0V6l#Ea?R>K%scLfe9Jp4?33>I)9YBhK8ilte0e>n%Rs2YU4!}7-MC3E}XFD&8pkxs_0u+*-Hekupvot4{fe{F*GUR@`l^Irxh<g9)KE@w*Zp<AD?bm7HhRUgX{MxrcA1FEtXZcL;|dFta-XJO!;$hHQptu8Td$rkDE<8wNNyoBtRgIoNiB_53}rz2<IkVW_z;=qXOl2^RAMy%pgw^Sa>pt(b{xH1Hfa-O94=izGtZ7$)%b)AeLROY}nio@d*UHsY=35V)0_p27aYY^kfmBCuk2fVdNclHtXH$e)+EsMWiPbIP)rX1lF2yiHi5nTvzc}1k8V?<4OhLj4n1U1<eN-d*=60_E%svIY~Y%RWv~(clB!-(EKH}unH`wG;nyn5W)ux-Y6!U6_RJWY;EaZj0+}nKZztD(r5&`__Yb}%fzW8WsVXL>)x-bz{;&FY^7?4u~WSOn>&M|RZu-8zSacOWRAPSNi`%;41r9=P8{4o*64|uDM^jpKqKvmW=XpQe_%*Zh6@V>SrkKf$LFg32(m7sO;FDgK)Q$-TpkD)B?+j9%vtT6W1$@GT38qy@re<rXJ^+BYEv)>QTIs`W$_r0qm;{7+W@3qG~wRfU?ZZ8#8GHr!KnC}$1%`^0&B_CMQE4I{d8MuB~_b&RDuO!#s(wgYs8(5yVa0yiT*r|ZtzBp(ObTnT3WDHC!IK@5a9<AdWbAXw7~O*1gihHn}|86k>?%3Q>tH$8cWi|Z_TK-EdEM0P`^$(`y(%lMNhX_f5AW!)_y*CR`FpN<v90K)CMZd{{7O<=JQ!^Mp5CRDL_=d*u+40>Tf}j*6vH8@fujaDocgn*EOGbRP++Y%x^Q#LnhTDE0G6eqG5>BIw*R}AvDpgM-+O-hLd0{1odb^w$R1xNN4VbBoWaWBH_?xb;jHdd&xB*c%tb=YAB93Da|RIeJT&<X8PI#c{fq?Q=mc$!ec`}T+h9Uw9q6+Q`)v`c~?{Y|DQ;$ct_BljSU8TWYqs1a;b+ugp;g%b8p#%1+Mqda`n}Nii0;GaPtvRDCtvO`eI2qj;QLDRQ0dx4K;zsnW82Dx;}EVvD!2zr>NMdPCZo!$fHBW4kpg1N=oY3{jP|QptAy~={=Tid0a32AO&L_6CwgagZW9p{*i22_FK?T?j16#=c<fJoR7S|B;Jr7>LblSg6ytm&%SJw(Q4ta8?mJzS}~9Urj_W;Oi?*iX1PAFp1kUqI+jPAy*_M6N99a2d_jiH8~9AnPu5A}0g6?gblqxs9r;G9V<jpg2S>0vt2=&20}a^H3Ehta4l@6iq*CW9QE`{XpUAYZd_mPoak&kSF~F?yH|z%$t8>aKhdtg<{@bG5*H-!IDf5%uPn|OVqL^bO*!XDG|3Uz^iY0N$08igUjyn*)#y`iHGjj2vpnGA(Hxh7zlQipWtO3M{HpX|ns`5L(tNEK5A;lob7W^Z<KCV*X6HYaTQFUB438O?Um2T&X<tk3PK6u5kLEQIfBroyq>1Ll+Y60i3<*U04hoNb+{T3g?dZf#wR~u(G&`L*kl|L#9)?iYC>&k5Wl`Q7>>ogOvK;Je3f#|wYzK4WM5F$Dte4NkP5L(85>7Y;EGJ#*DM#@IY0ur_|Paeg8KP|Vq?Bzv`<emdL>B@d8hL5wS+W0S65-&HW=B&joQc}jO62Sh<1q-jJ&H(jWva!3sj1eq8SV#*<DK$yWKJD%6^hnVj>*t?_TGppiAG{oaNb(qqKm^wPiJZ!x3j?RV9?T}?dsB<auR<X)7J!cXsg~ggl^u(Oeq{Q#c(uj)_nVXm#$OfmhGgT(^P?i!|DbYe%R*O?{x+jqPzx)P^yJ?QAvJ-mixOqJI#{&_np3c1Y3~~A|A;{O!_h{LWe)*Qt7I&Pou-7j3<zT5{oB%twf0cUP|9E}B*w7ltQ~m*QVM(ZBz&>Bu38O_95*JAolr*7p+|m`@Fgs{!E@Ef4qH#Ga<G+$*NzxnlvM0dYX2LszSY*}vrntV1aDQ%{8y>-x~zxw9@0cjzaj^#r0KHvkM1`E%2DUQMAv=5?H%CHx<VYO1FG#%H46!}a(8%6DDeM^yA>jKhszp$0Oj2;QCUMwu@weU4Ogj`fw1=ajm^Gq@)vV1*U!_P*w$}FM>wEnl5jyilEyd*J?dg2u|Q?A9w(KMx;jh3Q=cIF7JF+6<lqlTxTwKuP&bgU%B4eV?z#~EDR+P9fzRd1`&}BlAu6-CJV=1NhYV5)fK`?4r0Jj;Ui~DEqD-Yc+(V@)DZrwiKs}xV>ZxCGR9`0+Ov%f4Jn||obhxDDOH&^hJv8YxNE&jFC|0lTXbdD#hs4q43gaay7C7%EQ%Jnx^0;5z&a&+H2ElJYG(i!qWw46Q+or20eC3$MgI00^Vg6tBV;vq@W3X%4-mIKguYYYA;f3f1lDB+aWa3dfjUZUGgenMSa%hw6NQt1Yqh38!9p7sPp@dqr31JW{e5JoERnZvjAX|6@$Lntl#WLms*z6(D`PmqO7K@%iQB!SRW_4lTf!)}WAUcmLrH05q8(Y|;V07_n!<`S!*ntT?q4$H=jl)Q*Q7Ltx^bprAlTLJHOA|mg((8{7mUIjjlnr=IsvOcBvIs^j%s$1Kw3Sne!6Jn!>sW=-wt{8#hEjPgk&8KOE2f=Y`Oj`y>IZ9(?*JVvdH4Yt&@}i#2F8)J;=I>uI=k32<i?oF=1;V+V9@lRw<hCsXRo2U#@RTKcZD0(WK(gA)W{B>UZ-g0qOohk^c9U%xaGQCpc4CaT(F4!s);;6fdR$8UvNTIwbUtd&gQw9n#=!tinY#c0>Y1!b6L(?J3b(AuzD$&OwIhMD%?^InIq2LJx2!*tJ2md63QBy;1`M-Xg8DE!*+jRo(VVt>K(2I;6Vi^kXyqqa3Y`t5o>JBTQ?m+7^sv?P(yTvm56Rv5G0in_OKumrY_T{6eCQ&qQj~fdPPb?cQd#+#6v?}5WOmpD{G%Zwgr#|fdBiKvb03mDjg<$rMde5pXZ{ux}2@0JW6SffN3i1KZB&?y9WJy=h6u4uSSIR-KoSU|KmJ!EO+WDk1<s6d<NtSS7;{QZBiV9xTo4>SNxMJnTr_vny&4DsGgxd$*A&}(|q4=y+74+{%%Cr&_!>2KXC#0Y1-e~<<>1ZN>|G3WLQbnTL}1)1BV^jPuxu?Cu8(UjFm~0Dj<OOH&n22kdnF}uwO)D(B`qHGhc57LXI*BFZ;x(tP_%AlUbxaBx#%y@$+Sf>f%BV4Jz|{2R%50>y#*K;QOfV!bntIG0J7i<@Fm{$4+i!%WbvCH>$|kd-|bWJaN$xHM#PT3B=(tf{D_vC><UN7e$qnS-trF4$S1Bd><Y~@S<f|V-D?t3ShfY`g8o})6g%S$nLlN9CE*BWt#U`ER4sCc96@<QSWEwzt(5!G^v-eyh3_mAib#r;-hm4lsb*6lIOut-sK!?Lfwt*q*7(JvUOmqP*zdXDV4*`zz;4sNTyz}W!IBkZ76Rp>h<>)BpqH-V>U19<d0F{E@q%Hoe+-c{|HQJJGbVtkM9`>3mPXKI?2iYxtZ7|%ZXib<ggmvxOKqA6GHJ2{r=jIiCyMJBhg$A%r*M2@!O(#0_PmcJB1qhyrelt$k7K9GB`zxE|@M&Ptd)l&rJGIS#1-Ij!VklmcF)_p5g1xcO%V!Q3iI_`gQ)qruI+cHh?K8`QOm`d#UQKWw-;KtO&!r1dH9IQm~FeRX(cBfn_SrTZ661{d*2arB&n6s_-#~{k`bq%Al-0K=dV9FH$ox=;1UvYAW-CDS7LyT8fRLY{!fCQVTFK91+=)XFXki*=rBHL$dq>l1g@@-Cr}J8kH6PW#6?&Iz0=P7-{g%y#@G2p33G>yg5<+2=Q#O$e=@US8xP=BFF~@hq%@a*z^Yg1~AQwq9ET#aKH{WRdbQqu|scCPt*U44apujfWE|^OdrIs3qASFW9YjRb-JojGMm<TRwtyo+(9K-MZ})J#_usx$#ozr`zZ}4QMRll*?Er+=TJ^nnc0$<sgK7)hZv=Hb*W4xCLUv;PIwOf$1iOD?-#K+`C(~0?En_>V^lyb6iO>xK(aO-$e*=#*pbGu1$B!BQ!e`f*93gZ0O?PLYSYG_=`Plh;4fysU}Fe7JDrlqRw2;!G<(9Z^n^K~20RXLsC6hj2j`;-seRp`MiCwzIF0_-H$UZGLj#t34?z(YS0bMMvGVFOTvM*~Fwk|OP=>1D^XdkY=4rYMuH!ENOIXO|{Ez!Kda|~?4bNKtdv`DpZgx)}2=Q)sBw6F9LgeGy)<cx1U_nmb2R|X^{&s_QxJV*pwE78vp@!_=XNx%&P`+3=K#wed4$GXko4Y;y1M38_HU~UElmmNgB5#HyWh%^gPk}%kYS|m`l0tL_@@}9EJ3xbBQw7Ddk-^6ch&X<!Jc9@6sP*aHB>)ic4X8pXVM>=Izd&Ln^KmeS3V?Ia;ZgiO1*SY82rZP};zkE9S_J@vou66cRm<f<)|k@vhkPKFY@}*VMI*Ea(vSfwxm@qsPn+mNW<A7IFJ)tNFSc4q7RQ7D{)PYSpmfl2a7}S^)ZLd9d|PPyHDlGLi03WMpD#c?_kvRL_Rp}`1UEKVz5~{-T932{-lz2HV~bqRnv0BG=S1^{&|OpzAYamh=U~D$ujG@I3Gjb!HxGC6yCqW)3po8bdByb3^9yMKi%Xl55eE4ubs|JxW#$N?1Vus~38xc(E|PhHH5rmguRRD|mQf+&;U)S-Y*S%Ea&Jgc!$oh2*?;9zzjnamxi}$#xJMyxE*~b@2J%P1W7&DWPSk|zJ2)0Rl>@_<!kE2JP7#on_*vSIa2kH6yqm}n)P+QLN2)<}qf8muD`kVJS5*}sF4(AB`mvg_RN<uNbgP4-D=l!(7^8OYh_?Q>4hY1HQbC=N@nW;nC21DSy+UCu>_q)9o8fC?drY=Sv68wy+@hqe%?IaQ%I_N-V8*X6*)%&&!~agu3seYYTkT!4;FAF;JG@4=O3o&rXmcXnB0!CX)#tICDdo<qJ<!x8a_SzA=x?1sRRxPb?f90>;Ry8L#mBZs29r<rjTX-*qtUGg#&j>#h4>veQ|F}Mhs|rD7TkzxfoF_v2M5q24(i%bkhW60F>}n$vn7%4w0CG%eQyRhcrWX!6}t5*f;eFZiq;5@MA5Jp;-;&eXw(wiXYbcCG+<U~Om99pU`MYfvU&Amvn*+fM8rzwu2hT9CAzUgj|2S%b|{tUwCbIZFUHWNc*hWAd$I}O9Q++xJjTpQuJP)zb_}VM6)3*I8Djzva0Bqc*<JSnw=m4Ob$VHHn|HFw2MrrURz6uKN?sfr4`n%LD-%=x8p3mwQ91Kpf(pxvMdQ29h4yQpxfiAl!~iqvuZM8-q;cT9jM73BV{STg(SD{Mx;isu?^|#d@X?plDPV32EAv;H=PB@uK2hJ2Rnm+Bz3JM4m)ZeM(l1VuDlKz>mR@6>0`R=*?}qh-U<5Vtj!PbNv>(cE5R93an(!uyTR`n;+OqhF^lnQd1j?C8be6QC+QUrX&2fkuj;<}hpt=YD87iv{i^f1`O#9HqKm=-z8R*}%6!eM>8%cd}lE-T880H8e_ADw~6Gq^%arhWQZ9lXe>)$o!{^zs4pF(9Oa4dK$ob8Mb*Rf({{eL<brafj2OtROao<+7>Ca7F#x60!I7~1g_vQ!?COIKcumj?T1IeerQkMwSE3O<o95h6aHsv!dMmF@&pxhz}Y!AFoPK^qYF^o|XP&zq}81?7MfaeIkro9|Ynm2#r&9!fFs*`=xSo`Nl6v~l@~mAAPBBs4NN22CC!#x;WO7#6Zg<-bRXN@zfK+IseQQXEfi;N|dLrCFv|PCS+1d+iIx8iQ}3Y$7%Qt@&3WYx&9(e({Faj3}}nwd~T@mRj)c@bI;ck1gRY^^#U$MpUyf_!6h;EPP4yZWXe$7$3ka68#4ONOAn8$uVonN`o(DNk8=Ag!3`+Znotde4BrU@cPqi-DnLait(Qo7dQD3*gp!`3hMTQuRbmr?6j)~jnTbWE$;805_Y}_4MLy>KKkN2aChOdy?fjA#6J1`yAzgpEc@bufyMV&dc)RXjS^&E2Qr?E5*YLFZDM{_5}U?uq4f6;4%+x~gBToR72|01M8y+uwf0zduXN<H(Ukw&M11sah-=4>?X+++$90&85UsU7EY`@r8R!}rtSd#%fXIvL1p3}&7F|h~d`%k$my3C_Wytv!>%QVBu}gjx*zL#qBlpj+boxr%ugl;BjDch32o&(C!{-IZ9I$cbO9nlhX6eACnk|AGe!wdC{7V;_xq_5bZCO%r6_9uwCtaHAFcDO?My3~oRrik}q&#iv2>mWxrmRmudlaxdW1Id0OYe{wkKvlK2JqSuYNqsVDSrzzSQVfddY#}SUD>dM&k5NG>+3(+1gUS$Agr)1?g?O1R4HL3xhn@!N8O@o&~1DYsiSnx1d{QqQ=I6h9P_i-JX*|sKH*C$p!$!ug9xrd=@3CDY(RM0?)GaJ$F$t$hjCESMKh$u9QsyP-0Hj9x`ZVFgO1d=PyUIUa>$gY!Bc@_rx|X=fqV~6eu+2#`2(f8^gFZ)j)GeUPd>}OC@70@v#)6LGaF3Nk+SHEC0%Wuof7qr3W=1_-4Q3Z4}ab^Cf04R@6y#_-6o_6qSsN9<;a%*(3DjzuK`QCR&_4I=Uw*MkL(Di9+h*I3x&jG;tXa`m#pYnUXdH>&@b}|j|A@`8R&OMaX@A*xpBkK;Z3jH)X)6?04n)l^Tu%*K{6}it$%b#y>O7#fI1wxF7Vf?`El;LTh4lKqr2WycxXZ1+@hOVT*MMh6ckK6*izm_M9wnG1BAfr!J~t9Pmv;~r?tOc0>SdiErEEhc6-N-sscGgOxH?cvRP)iXy;0x{ZB4+v|3d<)gPBp8NEH`0K#s9py58E4a9A~*~gW%2yq@%kq;)O+X(>bG0TY`S1iu2bB$d|4(UWwvxX<n*tD$xR&yfB3Vn$<MhCcwtkz~}Wt9EVNocla0qKx@N*bsvMn*FPR4TAv{yR9WapOZ~EfE?8a2XHn()x#uxq}-lEJ<eq|K3W(cj@--up$_B>vzi6;P(=zc_zppffl4)@0fXCfr<`VTlbs5Wfg@DzS4FC)YYQ0=Q``rXVU|13iTQRS8(nv0#b^b)}n`4iPh03KdCn0vtG2}9-dV3Y|&1+J@I7(mb>sk8^iv&1D|!XgG}TwXqOP`Uv}c&fp!UU{c^mjh$>`S2NN*LT0@wo&?`Ihipm@CRLemC5phIo3G#CJ_PEi}AXUAURrde-)7HUd#Z86Z_Ws%dk=56sfo+76I69o4xM0xJ%W%80l`vX|+hE-nEN&Y%pz^%Cl{)Mx2n!AIhRX~eE+;w4=dQR@L{#&^ZDy?z7gRv+l}0V+h^3Vq7RD%B1tbZ$8!?tD1C100gt2|KXhY5o7q=r6&aWcv7}RGA3~;@Nll{~zdd!{{HbPg**knnd?8#Rf^Z~1r3c#;i=6p$;vXuF&0Zklz@sUsst4d-q84U0bWoGQaP}<)e+cYov;Xw?P?f-Ywx1IB_N@x+;WxC4>Ez5a}I9ym}ss7_kApTUQ$V@4qnw(W7nv}%!N<LaX)1b6OKxbpkoDW20|Cj?I_G;Gt>el?y-h*wlkVLPWz6fdM!t>S|uXY=XUVaE+qe2z4=Kar$Sa6GtHe~t+HCOWNJk%>fdfh%WApRe^E{aWCTE){HTt&c$TofJV?ba%U1g)65C_|Uq0~^ya#G4kC;JrNvfl3&JDyA-@wIJzWm$KdoDbbeBC767hf5o)5%Jh{FT2}3dhqlUIki&FqEsug6bYR=l(x>D8V{JJFwjAncMP2tVgcV8ax;407)h3<$4-vKq{7&-L08?QGG^2JZ^7p~FTWGf3G#mIWY1b3IdG4KvYRR`!ht>D)EY&(jvD@BsoNx4M!u9b54;T`haQwalYWr2Im@03XIg5Ip$udRK`Cg}Ms~G9L#8ffV<jdsF>8*cVlOrEXR6#{jOc5SLktpSD&Yrg^wstPMA$;f@bs&5!bDRjO(|sPQHbkClx=(GKux-7ai3nF{F0CMLC=RR;Y9EyERoUa(H-nft=eAriq(zjUMmUHytIFtO2qgk!ftI(Nmh#g8-kru(>F$<My?q1`2EQlu`crerjLP$0@@q~QQb+PqSn3u$W7(c8x7Lly*rQ0!|JBx1nYBP4XRWI*rLg{}UHIf|CVZB^RPmH(<iTYa151fgF}gG|q}vV85}TLEZsX501S&U$@O?P3ybjCK!JD}t>+iA{eoIP02VG8S=9iaoCu{RWw%Ua{{-Vl@vXJ%a%95)OonX7WpWuwO^Lau9k23`3BK_Sty(DC_9Wtw%#9`mLor()@lq=PB5h|s4>Whi|S&#Z$nsQ;p08gq?<_|EPL#FHWN{P~v13os8-IC7TFy8jI;1?kRWOpUx_#24c%p$_=T8tCkPZ#BH$|Cg+x&wc+HLzJOCn7(@%vP!?g--L90b(W*@LeU-wbn_K@I6YorFqD<&EZBc9zq97OtlGZGwAb2q(ene+;nk=xfOPf14%5tWoLhD@Cosmo5KY(rKzih+BB5|iY~P@MDT2e)Bz|8z9|}nHBkbs!YivXJ+{{{;M<bzA9fbN8(3!+TsKeG6t1`{#!ZxA86PQSN=c@qFJ-nhs;aDK;KgL+1?U1U17`ycx>I%d|J?L_`-AYjo5Es)LMd&D^xQwT!P#>D{j~Y<v$E>{cdR|eRZ05o;?0cL?scl|m>+k0>eOxMt#ijtcj5lN=j(fFE2pY&th!|=JK4pE2OJKE6HVFA;U^-ayDiP=<Ui(NG!s0qq@yAmxq$H|;b95SvOs|(b`ruanuYM$Q-9C3^Iv^^uQgKGB}|8_r!yIe`m#v!-rJU_&Gh(f4foqUcLalCGrd;#u9>y%%5M-C-Nw3?{O{*jLA=|Rul=^jA}$n*Xdn^sP_4Yn%U|F5zJ8rN-692ugce7-N}bT-)EHx2cGx6DVK|yu+-=PV;@}%<;#}eej)F0AAUI^E<j~5j8!PwL_pQ2h-nMl^ZMxfy`5Qz80FiIb>Mf|+6f=w7a{H7PxsV8Dk&^``A}5uJGApSJiOTd-k%nHPGR5$lNxC(PnO&&z#?g#bH=m(eXV%zCouu$xwvz6UGMg(VQcbg!q_aGo2h(&U8&%e7<(tycV2C6N{aH4hD@?PA-qXg=^F90dw^M?|z<|KOz`&^3-0UccQalOK?`R?7&HYo?k0~Gk0(*oiC@vG02@ee`+@pXOH}Mv)U^<ZHa&RQu)X|amPT4e7L@a<v*ABhGcV+hq8&qd*_J8NNq2q6c{jhDfzUI77pK~|p+CKOYF0cEpH+&7cd#KIr&uus7-y7-QeX#$X`+M%ZuwDCM!{vwW|JHl?A-i+#U_bx&b@u0a|GjU^-k6)y=XT7I_Xpdyw)(BV^?f_n(6zpP-Ob0kP}TpHZD$0w{?^|4FGF{Z_5EAejo<aFLw)D{y{>)vY4_{a+-X~GzMa<|boa3Rb>D+;_a8ch{kk=8|DLn%v$tPnb^e<3>ayErZHBF(b4|OqL1*V+)8}9K%>V7Ko9lmTzx&|(JMQPyySKL;syE(tZoMPD?zQi34!(n}wf^`2*Zv!X-Tt-q3)S(qw&nsIAz+Mf5b-=lAb^7ja7v2m`&<|W<&tqB<Cz4sKF^bi1-kHM8aFU+>>FF^58eZQb)XPhIioTQ!$B#Rj7fq-G!`A!i2|Th<Qg*)nIwQP+!#?dJC#cqTg^F3q$s{GiF>5atT!$a6(5RmV%$&+b|HCfcQS5dP|PfNYLb}z89*H%5+NXh1O=EJBn29x1q~{^rFyCHK{}{Z)CCr>kA6Oo&u2nZpL?;0>cTD((Zj;x;v$t&%BKv=uu7^5MRHu?g-``*lNV}}5IWAH2M7`q1_1Gpmy{rSTsbO4aL^AB@S+O&R|O@wU_8-;Vi0%mN4*I|;)tMv2Z<<dAj&pwP}?%1BB`N@m=aMfC%0wZEb>4_@7|m)Y`hh0y02?)8(BmZ5*Eu&*-4@gWYea{r9xu^{(w3@5yTyeRcNld&|;Jz#sRRl!7dUMRBU&>?<u(5oYL^}zV3eagfCw^)O6;2udaP-+s)rSw|=|tIYV~%mZ3K2_W3b%*ZkY7Q|{;Qzh8Gntw49?{BEqQ+BLg=t=#-Qz3Xk^1P&4i;C54=-<jKMkhde;)|Gi<UVl!xDN-5kxb>CQ>8AHKxUA0cPOt!-AG2<I%FwNEW4aGlTZ5|4xnKVWA9}y;rJ%ea-sR@+82on)eug%-U26?Cu8@F8#GTz!)u#^sL7-5{2<{iMunA_(?c6H=Nqs(Qnkv}hpnN1Bmhn-`_QEn8oH<EG%$WG*-q%{W{MODi?>?S`=izyhU5`*}>YVv5AEq+D`{t(9(*0aM8<5WiQ|cPqc($w#38#UCQq5@>+#CfvE|$88nweb&Dav)s-<ajaMS3I{ORXohNic4ea%?4$QcCSIE3@yjKlUVi_elC#8udkWC3#+NeT9)cbzXMYZf@_ZOP|CS{91qGZwvt;!i%t(SjE_J<p$gBHhfq<p=UR{s=DT)h2=qY9qE2sgL?D()~?&%HI|$TpE=Vt629hbo8#BeNYI7TLxc$)B22KrA|XPBNXLj0W0SsF1PUFVV^L}QLx@n|F=L8~RYa+jqy;u+XR5fZ_x>&g9hV5A3R7w0448|Dy0|c=(Zr{yi&Lh_6fv5-xV===bG8zr-dawjvMc#u#ZW24O&b4Gv{xjN9z9XrkdBHHEmZGy*({%^_1JT^>-jusl6=fs487b;E*r>lGq~DnxDrV@M-w%5YD;y#`PxKR+I4yVOSyMV6EA6l-3qS$MB%i$CHzo@tErZ%LFLNJMkgYryh?dY3uCjU4Ti?^H`nIAl_dE-SDVz!yfBL#jwH@{f|TleDIXzFsyYdVgT$f1lBh8yMKb;BC{3!K6m4o!sw>RN<D{VxFPTi-fB}QH_@Q9R60u4q+C;2~2$hkWF|OUzY|`qKokuT_+sRWvnM`k|6RiYoOe}30+EH;HAysvhsBmNIYls^g6LF&>YIe8Js{En&dB8PkFb=+A(FqFvaRW0EqgvTO5H(S_YO;aivGAlvDNW@BftE*E(&g-A#bSYSl0FfX$q#ov>qt7P6DO490)9%&(7>d^NN7|DV}$`c859%{P)0*Bl{)1$alRz=Xp*N}vo>i5X1~;BqHQ(GgtI(MBSGj8Z7|K!U}(l|O(fNAaU>2Hi6cRZ-Bflvr`=Rd2Sr{U8bdm9IPr41aFnt`B$rB*c4Ci8bH-3;iu+L;FBScYp5?hj7EEK27EzKUNVKL^p;ohEN+|;61x!T5WF)0ZUb(4MDu;}+R4n;e;)n%-)+6bMSw5DCN8~7nO(tSN5fr0-GHR%xDpbf+(&GwiVp`JTNIa-$Es(_`O~m+sx!?i|7AQ=Vr9n3iha)w*+vA~u#KVWF#dyfni$r093oK|Rg`6OiAq~8q1)}h*4@Jb`=+k^s6j7!LWKo&T#^N0_N?Aaa3V#;J^07!3DA%W9th|sLb|QH!C^($tM9yaOuv9FQ3o1?)$^-=kh+-{fNvGsBQK*Cz7tbY%sw0RZ$74w%T{I{(G!mmR(MXH5Kq|~4#z)~IZIY@*M_PnZc_vC@Y2+quG}I$S5J+*}PSb_;tVx5BVTviOBtgRJOe8eWkgHFTAVER~GU=3-jFrrlcqc65;iN{IK%ks99Esye#hGvx#j}}g7KYT16DOz5CLNSUem1K?j0?eF*<?lEL`|J3B|<Afx=lJE%?zmqDU=ivkI*G!1Bp}?AlQHh7$nts1CZoE{6yICdr*Pbfrr0-;4s32=nFhMe1Kq4d2Jm)c<`<Hp&|T%%Rq<aVycM1uKj^RJOq9R@PdiZn)`nd95f6teqRLU*Fc7bB|`55Lp10h{Cj{9T!DAssXz!Ho_nBqa6F!ciQtXuplO8HexQv33i0^qgDM36IdBaaWGE;&8bATf2SO0h2tYiyGvHbV8AKAY^Ku3d45VudtOQ;<29aEeI!mf<k(<xbTq0#N*<Bft#GRzR6zUHMr7*LSnrs#&6UPSQKscO9r9)JCsAZDIleg=jR2#2G^Cp^d3vrN5P$W@e{+O=`so9!X4k}7_8i$EhRI{ukvo%5F#2_Yb7F(6XA|A;+7nEv{5KTg}-q>o$mQ5-W(IByi2%R(%krl8Zt>)f6^yatR%=zsB7(ieG>=8p2i-lRH+^EQ8W(Nl-QczA(o-N5s=#o)U+z{nv6CagFW#NQRW=1(6A|YFgC}#rt9XhM`KJsa1%ufgtBs@OtTAei)UbZBi;)PwNezcAZhCGzE%WoW`2@oQ&AH@O-j|{yUsTOTRe!i@jJ%R_xg$tGg2>}>D00$5NBwGKF23O^nzd19=(6b860jq#*+t_H<*zMwP)>TToU7m&_hTWz)f{E6><u^A~cInc~G<sZ+u&_s{`7sFDyXDsI*4~kbm*S99E!${9f^V~=-nP3i%lG6HiV^ZuF;$nIpRU__V=A_X>+XLh@^AzGjhVS?VWW=?F-ldD(n!J~(Nj@Bv0<Y}=LpzDMznx#-IgVk>aGGYU~mp<E0R_$DMfYGmSbi2a};tQh4YN_&i0i$ZPBCf#iL9n!-=g|2a=c#7>UlrI@^V@l?g^=Q=8OQE}cZ(A_eMrq{U)sj+CWTU9@a$LK#KX`3QkxM|R{=GMP-p0<t0rl0{J$2Ni)bkBp7Bu%LXJyX<Idu@f;3q;Y^i8%witik}QpWS(R)NI)4RpV+(slBtg=Pf?&X`D8?u4~c|V;*KJx!bu)nCW()Wi^oOO5HHkoQ0<^J6AEO3s@j%Ft&WXni$z&toWRvY(S%ht)F)J?Qnyq~ro7vvAw@-N7X<pmVf`vc{<V53`B+L6PZ7rBQJD=UT<IIb$|Z5+8K?`W^j2!V695nZ6Hx#h9*>Cw5_ve9CLs{#@gCFx2vp9DMJZxZIH=+wii9XY#1R7w0KkA?paB4;)C-f6$`#y=d|@jIjKv&0_s$$w8*`xcPUF=O5{2u=uCAFV`4g{V(AMh9`jZ2)(VOUFP&G6+cr)~UwMJI3uBs85)6?@uIka<{VPIXXA-FGY6yC!PA~{Z{o&~(f3Kk8LI+VbiNC8pDrAK8l>>=DMbEM+6i+Tx)$2ZXaAwNY5(<kZlnZmRVfzf~>HRS-^)kQLb0D36@b8XVnZp9&W1k@n#_+c_7N=W1|4z+$`UAxQK<8^{#=!Cu#PjF8jTG8RkN5mUTem<Q6gKt1RlQcmZDPY{(``r9ifK#=_eh}u?z;Huxdq}{lILtKlY2h{S4^ul<x=O>@T0MO)^z#1Af<7eAZ%#FwUN{>$%bH}GCcCD0*fj*Y)H21+VF3G`FlzSXPrhOtOUH$NdJ>IKY=@t-=b``&<=_it9%y|esJDn!4GS1^oe>_Y)^tVEWkHZ_nEYSXKX}_S)x^CAJ(Oz|9=X&S!5(Lu)rn^k`j*$fjYUs3E-6Ywr8t#Z<!lE4-*s~c9?H)4>L?2%aqu2F7r%{?DYo)BdFdSMf6pJs|0r~^W4Y<)F0G`IshQqt6&$R+?%NweQx{CPJV^>DMV;oUhK#()slWu_(2S@yCok|$tP4BZ--^?Vv6)(&r`=32=xQG=QZy_DHfmW2KUEQpT~OKi-NRf04aJjoaLE>Abs(hx(RsfN3qnK@DKIqr+K8c^w~N-ED>nrkf@2ABm$R@jx6lJZ(pFs?w}Ez+>$98gBRoy@r3Y%=a*<$PTl_6zdqR<Ed<Z)Mo@A%DK-mKEELh%^6yEp0wndemMN&xEoni6u>&B&+bEaR(o9Y*mO<RZwU7=VtY<y2dunLy*YL9JWSQ`*MLWBb+9-w4jd8a=?xZi3IpSbcdMDL~@YNL!M=iTN1akIgilxQHJhLzvNG^4Dx*cKWN6PEA2rI;(MDY~WL2y+^~QS`ThzW2foae|z(N&};`aBg!tuqdOf`(r@t{W6tFKf1a4q3enFlktw_nB?2SMq5x`14@>ifzk@MS`UD=Nk?7&gyIuoAF0^I^x(x6!Jga$G)^fs(vN$5yiVEPEeF+VSL5(WYYLwnVF3;s29G6gP&E~E9Clw=ux}D(lV=Hg%&JI@31XZMGZ*|Wo@7of!c`j33NiB_NymE<*%|c*nw4e}d5ML?raF~Ovm)FzF6gF;-fEAh<xwLM)o!kv&uQImxReYB)z}v`Ka^$*Dn@fahZui%c|IQ?cQB{}fGA^jpH*)OI!|MrS)IyYd@e%AjT7HXr%MAE=qQb_c=o#FllT}tjlrHF8v66N;!#sVPCPD593h_0u@<6^DDi{Sg3tn2k~Hm#>Ux?KD~dH>Z%!i}p<j<G@%bIgn;6$69Mf!XQQ4bZI+Q-a+^nH=e2Y}l9Y|P21vvsNF?L|NFfEEtQAadpW^dVnG>E#9cwozP1D3W#TxDxl9srVnqQt4TfG0vSwV}R)op%PTTSVik!=DTEvF=O?&735gZ%Ry_WE$Y|1a$L~;B6G952qN4Y{Ihm+qD-0!JP@?Sy4bOqO3>Xg|;B}Y&F+Z@jY4gUJu5>u<|6@LK;s&C1$^{4Omu83x1`v8a1)#sum{Vho}h6%^rYKDnApI`H({qV2pH)VObVZs905qc5o5vvyM2i;nTZWq`Hb%)<v;_WN90$Ix3X2Lg6)8`y0DRU>3);z*E8>aaJe8FH3k+I(_r5o4`$~C(0fx&m!L7CUH97-6p)r5<HpVqSGP%*!Bs^n6XmDhqgMUe|WBV1THQ{2!niGsmA#K*%2LJ|DK0u0q3W3wQ&|&p-za(MqI*KOgY{8d7o<@dAi6y6YMDrGrN})=~&RQg*bz#jUBY}`n4as#HXv{K)x(kscCgo&hZPzpHixCR0h)ngsJpVNii3`EQ$e8cL}JQZYl<VUCvi-i3=Gv0c%w`d<_AjHlrol7w^4{;$KlUS$9Ci5GPrnCTn)m=XyWg@2T&pG0K&d@aq|o#!+D1ZI>{J{f2{ck0|Y;Ix+e*lxa2{o7Hf}4oY~L<UlY28=H$!W0<ZUVo^DZSpl{{kJRVY5O=BlsmQ1SP@(7^q1yJ*?}t8*bHQd4qgR)-9c+U;S?g0(QWj<-{8u03Q5Y&&&P1fX-CcEX^Pl!XfO{K;m*fv!GMHSJAoRQ9aS(tcbs<tIMbYQ|*5)+t?a+XE-UBiJd`*Ha%&oV9_SJPjv-BX!8_Dc8M!d2MfeG6A^4~B>;tTXDbiWBawr1(ooAEx+>vpW}$vznLisN!rY{d2@M^@GwQgk`f;08)#5xn%YOvjhY^R%eFnJ|M=ATIV*7W6~pI^Me5A$hNHggTZp>(K>j+n_#%8bf`gv16)<zR^2wDOAltIf%U8h{{{Hb&gqK<=3Fnp|RabCEV-|G_(ag*v(?Ts1d6O4@QD#?|gGjFY=>08Hn9z1K3K^UK|KQ)bZ=LR-N=53u&h0-%zjxHG3+Gw;#%|f)p{ujta@@VeV4(NDI@gAFA+tVA{~p9zmej!p|t?&L|YwwXCq>s6cAHHW#<U2lJu~9=GHiyWVvNbJ}dg#LXa`8|dL>3==LzDohmw$9HReS0bLi=87gBl+uMD2N#no@`l@SLr@FJfjz_))`}|9^{9=!6k|9iB#Wr50P@j9fRB@qb@zYJ8K8^wBk>t+;bo@_w9Su3sSA^R0o<flXdyTzbAai@_5Qp)jP<Hg<_}>LTfi15qi#g~xe);YMMr{WhaQj%MwYU8C6pG9XNEoIl(dQEnr9{twDzU1A{jYO;$?{0-Lkz6_8dLp%G^`U7MhLRc=-=(^f6PALH~rHKx}rt4&h{tGib4Gn$@V_O?iPV{;q0jvio$hj%U%=HYR3?mdAQ*l?_}Tao>@pMEyB}wqH|~+6b648K8x5C_XbNueGfP5E47qh%YkaPrE(Ev9Y6jDaav7x(18W0maSVe=?~rI3rK9Q|OEYhL>*T`XWG4efP&nx0>e(br%6ZOWi3HEz#qn7H9=6!x*t07p3M-$_SZ*%Zq?4H)BP=N*^CT@DR>xHK$G+F1usM=Fx)^#f~L1{t*amqw(&ATGG(lsYC?FRHK<??b+H|xkxuI;4l<WV7y0Ymq??z&XV3k-$*q`<7OSDQ1GkVbE)~ro;g%{um~9()s8)rqsB^-U?m>i$5&F3P=_L&TCG~C<}KVj7HdVgK0Ni9O8Sp!W2v7NN7>F?p{db?tzqUu9RS995y4K5YYSV&34%CFuKCWU87o<y&9#jGpF_b#UJq@N7Bhz2U?`!Dsb2wRVOe9^#B{T8w)kw8rNI4tB+VgO*SzG8<BYoCKaw^V*!$f=rJiI~ow`32o5Tf_mpJ%@9e{>ev^!lsUZh)pg7Vwy8eoA6=>c7!J&D7hcEt>~x;*eBhhP#=m$#8pTIs;l?V*$Wh5asVano@nl)kQsgdPqDmNU!wZ|{iAsH5ddu*Q%PW*O;VdnoL|0bhd-ZhHUBc#TiF=H&3N9s8J(g36S^KlI5ar)`8Y5Uka0SLGS=cRQP(L;OP=dJ;mNH^80j5nNic_GO%DG`;`RR3h@(;8oZ69Fkh@y8(YA9yCfZTHB%rx-q{n1RvYUcLB~EoqTT<RAX7{NYoH`RD{4v7AM808e-U>0aAyIjfHI}K%Bw@b-{Hu%1qv#OXa<j8I;mQfQ7nzLwlAcHNrS$RO}=0fbLBAdsKilYV}-?i&ey854sNhl3aheFy*~~05()MWA#7?3{-b<4ytr9T_LDjhV7YrrC}d--9L7n0r+jpX6sYB0@>6pVE(nJ4+^zHjj)hd@!2fA&y%1X$Ukr7NE920%$cEGa-t|NysrRb5P%IOk+5tOn3FT&mnRof)EtwyI1KPi=4)FpvYZShM`ZS1pWBw;&ldM@QsmUqBRrB%jRqg72x>#hTzL5g%x=sJ!z?f695E+0?9IjzA`}?)0Sf{(1cxw$Wpc|0UaHge1L(r~R-YZ3|MI<gponppSNn|Lfe`Dh-Ex!#^Y4E!77(H;Dqyc_KoMZrXN;@WXZjvYVbbGeBr0kVi1!qh3DLw^0~-V+4i?`tz3_3PJ3+!3w&bTSTI23W-S%wK!&q^&H{U_ax;c$~ASLlaF5TEhGthVFK{uq~!h}Nh#v)KI@VL0GpKlCf1zVH8Tn+@r0$=v3v2qy{L$QjhpwpnqdDF7{+{H4`qxtg;!&o%5xRI7>1vywICO?Sjeg$7sn~66Hm<rk8bx~{z7g#h@G!S@s-<SC{dz?Cle}UBeUej9nO=+a76wSuz7u}6u{M08N@L^Nwv2Y3Eq)7o|9voWu30)tS!lp_1nuWLIArl1JhhsrXuNkcP0<rwZeBI!>V2ms3)-8y6e2X)tPox_w%$C?@s$LopI7fBWty9w=)9ZiVK<ms~4($h*d~N{CY*t0-D&pK(Cd0Z3p8b7Bxm`cevkL{0OfMzGkxnmu;O6=^{p*=}6gA@3Wx+AUB?HLvQEj&ZIf3zV_1aLP_`yu~gIpzI%Is_c$oNGpk1vt9A(#oft7WvA!IgYlYdw7i6-xM^FD)*`YVR*{|GSEZ#FtI<MOto;Vgx1yJ0$<G5&8oQv#q;(ZwTdc&7*CX75MrGERD`y!9p)h7yf&k4_cm|elX90dcU~w+gy%z{c^}ygu%W4Vw=o?RA{MdV>gYjhg2tTvsjW(MhL|D{Q;{F^TC8Rars78g>f9^A&3gf>N8{Nk>jt8k5%`b?&HTlQ7RpKej3rz7b2g%ZD#q%Qsv1T5xXR&OJlVYl*jNPPIf@KT@&Mk+Nuj_$PJF5$x*p}LIhWy!3hl)ZJx+2k%F>3(j3q5FoXoj8CL5EM}epf;r2benmX}r5)_lCcEuYRniHMGh7&e<s^j700#od6=?8jWv}6&z&L^^+jXV@b1o3t9;l4+M?uQ*Bv#f+dz?(Z5H$>rr1CkSwKiqZP315VV-n1`E3e!9LAi9Hzz>yLaQ+(EA4UAT(9yMDnqmatR4Iz7p=|8Y@8mPz9%N?BJLmHM1!{%N#p1J(Zd(jg@&rUN3?FUYghDt6U(jOQf)YA0pI{u#MF_gJWU5K%C5TwNx4=+pfVm>Xi`ZlQ)%BcOkrFEt<ox<y>46|#0VQ>!;!z-g^EN;60N(S)nj=+-uG&LLJzj=2(DN-95;8QErF$c05f!^QE+`?|!B?41ROAVKZfT$!%GC#(lK<Z87!H@;&${H_Ox6!4cUm#``0b+`3G~0#z<M+!H3FVo+6C#{Bi4frXLydLNz*_+Bh)xvl59W<L>#RgrAWp7N9k0|4Lj{<_T9xQToL?^4J}o+I6zaNpNOm^=1TYxXM(f&zRk6@IDk1z>Q`WFq6@#E*QDqAY^bJ`=q{mR_)XJl1u07Vfn`E+NoalYo>e=bowW!rte$4j0r~~h5IOi!n0afa*&}I@?7a#bxSqKFz2~`;1T^}kL2}-g*Qg(B7WkcP7Y?YuUSBAHgEH#j=#=Q{xI;M9itEC-l3-kC`?vBZck^=+20}d<;dnZ$kT=dAn7;c!z`k27D1o6*w8+2lZLls`rB#%|tUGto&4-(1JUJli17(~PgXsClYDyKub5xHb2qKBY|@q-~{VJhz*u79!XVgavw^^zGL?oPk1v5-+xJfxV>iqTZ5Lt6o;-7rZW!)e{^k{v!KX@-ljcSqL2N6!m_y`~$%ca-a4KQ!66*a$4tzOMk(XICudBSur;51@Vl$sy4|5vY-0cI_1~HceVYil_(A;tLxd*=wDj;?yK}%gmHj03&7iXZ`#`CxYXJ5qqXIr`%m*LKliB4G?$`wAq=`$^IdVXB9nMa85P|UdIqzgm{uL!*tEJmD1$sCio^iEr+-EW4Ned3CtUmdVp!qO~a5CIZ$aMnwlJKqkbFX#7Bn|iT99q>%!J;ivU7X@X)P|Bq{Z(_sT&O6Uda_5PmoIKWwT%H|#ysc(V8-1h1dY*dY_hraflBDtAVvzTnhwpJ$z@T~rH*nmH1`P4C?fSqpTC;FpnycQ`s1yma)m-fyl>R(T+?aB;YR>&(in7^1`uclt+hKp6(Am9}Lge(!V#J|UPCcP2zG;KC;y!PC6vytMd~f`x7A_bcqh_Jm-Ltjx~)5krOd^O?jQ>7iLBS0W0+ZUWhRg)!ILu97f(RO#|eHmdCh$r5~V8tcZflbB9_wChh`o?;D1Q(G)+P&EHsXLD`G4o%80c_v#563IKiSr8C4wLKc0)rO{>|9j(ErJx%kP>QyMM)$g4?F1I1uNx0P`yNnRF%W({J9$=BZo?61(91X@NVp3e3rM37r(&Z{T`idu-0no%x3z>eqM6937mQ=GHxL>uMS3W(=*iM>#ub6Hft4?(Ur4oPeHyo2ArQq^8ihJnwcGPI7^z!=TreUhnzQyo!Q07b8$fSFiK61W7IDiBm^N(w_JGFR;tWa;wrD0-J%_^ZUby^CKr_PdL5LEbxCCg}rE5<5lW)0d&pf{gTUC*35(A*U1&?yZ<lttsU%PfWD$S}HRIUh#z%=IJ9N_}5*u935*$Ioy@w*wsfs+Bje{Aazttf02*G-LIg<T8uJ-e+=QjBnL;cPLm-c`2hM!PxozVi7$+g0p{n$+q_vMvWbJ8Lb^RmD!sWR-(zq`u<!PtJ#)Mr(Q2DG9fjqi}11%=gCZtaF}kL67|Re?v5*?SH{Iz(Uy1%$UG>OX$VOs0Uo`f+Iw+F(uJFj4E_sD%b$MbenV1oAv#pLfT=wOU9Q(B@SJha9!RW+%@peGdT+o6o&B8#jR!x&%&B^05$&nrqA?sJbx|o<$bArjUmc|VGk#kk<SXt>VZ0OnC0`OJ{<9a^q+;DJ-Ax?q>7z54dx2574($zbSaDLixC71%qx^31>1ALg`;3|Gw`s85Jdo0fiPL&{w5SzD}`)bhZ;8d#DQat%j(kH9~M0Ga^vwQth2Oi!ON@^k3Sghhyz`@bcCq&DWH8{&dIL1!!?`oVe@FR)rI|eIRM1|IbO#&*d#f_wOA=rn%APJUW7U$pR()|WVGuL<MetXVAG%pwEGsmFUgf3ZcPm<mOPzu9jl-mJAmXsNh0$dDd#RUiEKRZ_||^F_`_AlchVt<poFb`{iI@%P{!LpxqvrcRs@|Il9vtN7fPj1gbD=la6@5%FqKEQiM`&~@%nt6KAls}mLNu~{3GE)eC<mI&FDb#1Y%)SxyWXBcecY1C{T^zIAvGW1-ZQY8YPDbWDFU5W3;?}XoUtVQl&n=TCIUhRC=5%kM8poQjGbcWb;blII%?(Ir}FDO=$I`h9%n-WsIad97=3m7fA7;*g8fKJZR+CW>G!cl!}Jaor3y3-KfcZyXhD4?as^{+*=njZp{jf+Qux4!_uCi8})V-8ifqB@O@Ys8XO2{n|8(xeM!syvyxFA&=`0n9MFMbvw|F2b`PDsCh`B0NTCfb{iYMT;V{Zp=(rNdcYOEX>_U#gNC;I<ueDl{o1=n^PV|IcM~YMyM4l?-jwX?}0|#p$sp`>5i%GIx20&C&tt+Vl2g=~B?6=Rum?XCTWKCl=oB&63d_@x3hqG)<ge+GzHWcNI>=6Bj<?Y+&RON=Y+1W1%bTvSaJx(|7Bn^TLbo2_tQV+La@h3)bE}!ShjOw|HP}hmTtW`V$aLvo#l3NvKmktCJdiYR@uCwQ8wiy=yR+1E7Oi-!VU`p8e?&Y}PTRJuL9u|EIWUWeDjdPxvdM3ajA_CEu0$VBE{FuI@2hSTm=j)lD%KG2BX_Y4oXc~__`h+TD=|Z)&Jgf5DJo<H?UmdRX_W|=dxJ4gWC_pm0fW3`Owx2pZHdHn#`O%)Ljz*&mQHkxq8sHM+<N4pwzE64^iD8`t=!Gpf%=0sX&s;K0wbj}{m5^lc#dS9bBNX!PY<$p=n)5iHr@}EFlF(_kT?56)6L@>R{GE@W`F*2_vBL;$Vx*tUs;`NW73K%9K6#oLA+gBl7PS~r)QhIYNN8!YBKnig4o^6e8-x`zQyzJAqT=!`Mk1B$Fv6$kg>oE1d=$Qn_7^VwZTCqXG5@w|l||_W^7>%*c)<Hjn~EXA5{>1+k#?PCLR19CmUlwB2k>zO^vvD_9as`X6V(yI^)k^IXFG{;1A)WG;UeC($g6ex$3E#2AIV27#fo|f)PwB>&_n@kR5M-sADsNxp!MiE8LBE9vj#|<E0dJI|CVWd3B*`%l~#Mcii8{dogC%!#}TzSV$<=;^xSqWS55MziTasIK5Q}cWNBl>XB}(pb|?Ti5!%-M#m*!E9BGJ^nK>f{;C*eTTXW-Y$s*o;JghwnkE`Nop={l+qgS!1;67SC5oH{49FZpWjaRGwe_O%>Fn<5jVAtC<?{Q4qT0rxGBat4gKrq&S7`;A$N*Fj}z*I8;QYktJD+zb6R}=idoTFukG@E`^^lzb=Y=(Dtm)H!iykxCdypg%uKyPFwHHJ~3?C;0MSJ4DrU3W4s5n4n%=(eugv!3+=?qOnO4x+8%vq5JH!k%oA?+x!>R6{Z@t<luBDml7FP0Ksnz*Z*V@|>SV{U$x@3~@CII8S_ek|Kr3^8TR$Vjb?pCZ5M(`mxW2SRX2c1(l6P-Fr@3Iht6aEDEV^0orI`c`uh$n1<;zL44P1Qnn6)s|-?T3+QcV(ji;urFlC1LK@TYIT8m&ZCv2!SZ-4gd7PczO;x$@Lt0OO#Vcr(WZ^jfllgWoGG2BG{)&6?Fo@C>r}%<1#R3$6eM)x;Y*<QSBt?r3K|})tQc;EB*>JB3oF~WdzF?&DPR<cRPaYomeldtc&lA<YBbp?J_aa6psYDky+X~yT6C~PP$nQwnQ(`pjRmY~mxF1w%JK=<^)xr(JS#J#)^X!fhM;0{0uUZ)(BbpCGj8z4Ic<Vxyjui+7Iz%nq6}NO$CWNY)1gXZv4~HVZsEVt$bPU6G3GvLSICvxIZe5h1fa=`eSDi36;xT-v>5VdE!)2gZD6l{mR(Omd1_)vwW2fKG0LFsm#oIC_yFr3g#A<CBXzaHiN*@#uUHdp<fWV<3y&LF!q-$%2qJ)!LfNaS9K(4@EdZvUai^@|pW0~5Mg)t%6n(7jZ2dSc^77-Z`&j)*oGnIw?HdRPb45P`A5Z9E7Eh%sOSJ{JWB<v6x8G%KWfeahVDVAumzBs7));c;Fo?*JY0NpCSzmXI2Jb-sz>CDpvP=QoXbPyHw5nvvTJk|#-D!FL$xHN1^>wpY`gGMDB)JqQHYA|INiG`0Yv;ckKl!=+5b3zOWbXTFzOOoF|mm@>riB%&*8Ex4zG8C<j@K(MOXI!&clq3~MC@{7OK8A8jgi40a<7twifyBooyT;HZK})O!c&;NuHzye?Pu5ekPlnj^meJAQ$>XncXlULN>ketXuU37Aew~=1K&NLYl_@|hpu#sbLT^OR54mcfT8%5yWmP7nnqwfXZ#H6_D0Ll);k)i1atE}a%dXfG>jhkpPf3~dCf-a=X@uqmaaICGVwwL{sBYV<tAobMB^pxM(iO>o&#Nf12N4IUUKteZf{3c2{zQ6gl`|!>M+{W3S~e^y)lEy7@Q3=ar0t9elmZOBAXRQZly*V8;2_+pHC|~qe{slKVEXG=1W1wUmL;sX<lP6<#Z#%q#LssVQy~Z>iPSVLHq`0hpEE+FqFE0B%mU5bGB~YhITg?~zL<Kv0;paS0qM+)&nZY?A5Hx4u&&kIFXXx_IOE{%DZr>~wd@IKgI9F|<``d1(SxlIZu+i8q7#_#kvYh*1770uDf^ehL1ZgM4arCV33TgtK@OfystcMn$omA@PAu>}DcaACS~yB-vF7hBMY`U*Y88M=$?ZDZrcuNIX8ghOvzmv-RII%(!>2Y~>GCD(d><HlVqifG(rVR?#+wY|!zPG9v526x<}>b(lZF}8TVO;~$t4ddw2@kDQm#7?%?Ae2$XqV_gay~f^0F$rd@=bKe77^u`A#JR8)o_^ofC+0a0db1e&TZ&-~Qcvmc6GJ<Dn1pE7ugS?M0x4eSSgfog_WPAZUa|@V_gYE&~gqBLfS%8E1Dof1GGL=Gb7e1^fJkQ425B)?GjFB%<hKcFIDhocvdWdsxy_4+|L`#~39jRiH&$9Smz}-z@f6qsXoud@!a;=6cYK>M?5msh^rt#@g(WMI>bI<sme+IofGZ#kOy(RMFSAqKfi9h7r{zN0QVa#4~YN>eobJtbvrY0n7^+k~q6Upy3`_-tC&6OO%pqE=Cq;L7rZD#^Yu1l)Tl9(y2TK-2Qy3IgRaH;<ALp#+3%MphX^XL!^)$I_zWH_MnJ}jPLY-KCJsMw)`RnR9S95dg0(bn&xHy3sK&I%+#o1))kt#$EK_?eG3faqU7XC?Kpb*wljXZ1B;hnP&`p0Hi(6|X+8oo|D*4gDc0;UUy_qF0nSt+SYxq>5Pm5VDIU#I%$mp=c^kY&>C^Yrb4J<?W_a0b?L8KB)nUa>HQ9ms5e-RzP{gnoLXBov+RKHImB*X%@)EXU)By<WyPR|kb=Gh;eR>zEocqFM3uN|#mj;D#1)mb@1|rv9Jux9}z>FEaZPvR5p}9B)uFUukUxY_AgJw|C^CPeF_$z=$b78p1$`Yo@qreOw?5}ft#9MmvT)FI;z_h%ub>VJ){xt)Us-9q4@5hc#l;$W%+ktvd2awoZ@S}eH71^?$<>bFoBUi`0e+TMY%i2>=j?>baBd{x4_{A4gUJJXiTurFd0|>&9qu7w$i58)g9wgsxDE0~H$nTF9Y~xI*)FLnuBUDZY$;gsRA77$UA|`0RHipRJhsVZxCSV<abTFU)>JO&``c3XMp7x2>`$5)QV@db=%sogb`&@=w^-bWgAgwI4tj^20PG#&$fW~*m|Gu%LP9)kI$`41>yvK*>fdsd!CrFjLWsid{j$04YJcEyewv3wH#_?2GiYn4T3N9>Aj3PndgNXZH`(HX2+)gAb2fF;(bI-Wv!!7X>q^hys*$#<Sb$jdV<<F#0q18=~H>-P<pc`c?9>AsgoPFwR4ht4&3|t6j<mdfiuD0rjZt3<=nLFF>4p>nuQa8oEquTk8!__j(Zsy~41ra0~V}rNBephtG(%pjyFk?18w9M;<$M@e)>%Cjnz;Z~}U6{E9pzmTnm%3~v4(%f6!edYsF1i19vDSts%XPaG^`tdC+2E{&EMFJu2MR9!eFJq0AVCH3O<bG<PDk5+HdbQlwNRY67gJHTxq%2K<4A&0HDlm60a|HBdiD1obN}L;+>lvu)IOgCyqTC}wnR;}gzx)v9CzUfo;-`Kf?yf{O?W}w?a{iy$g`jO4cw?FsN`Oxts<V?x#xcK5X$773GQeSN^iIQbaygg5zUmFk0_Y%g2$Ud5%XURMWF1}F<#P<pIRs9bZvIL!!h<WYeFS`Ao%jVcOs}G(mRn|Pl763@`5FMIZ<KCHzwWjAknnJ;hGs&M|4`b0AYb(`x?AWRvee7tEDu+V2CX}=n>ZFQoRmL(kl{d2f6e5k|wuctxg4Q10v{RJCaLMf_bK3c>`}T8JZa&){WHFQx}g=hgi?3{fFi>C>4y2XwYcSe+DK?W^ke7(wEdd0%i|TdgtYfgAAjdJIxNCykdZ?QGNrQa`u{)(frH$Ra*rTiMPqX^cfjua&xpNX~GKG#OZ~88Q$qLsyi6h*eYGR5n)mbJt+xtvE{R>tSh6yd}S}<Rs?{`p(8c7WF#*CY9T9L61K;Z2Fjb8bdPjO`(9GNmjlo<@^7We#7F>hS%pbaaPyrOK;0%zEJl3WY5;^~=ElK$9s9PCkRaQ0n|HJYLL<cO+edDRMa3?dz&l?TP>?-K)ZD6v(G-jR@Vx%gIIh*b`#vP18!)^GO#AplT~ur8(cQ4OJ~Ohd)Gtzm2)V{VHpoEuIMqWBTXa*Y#5Vax0g^BNsoM$^bi)j}L!ZU=Q(UCgB<Fmi<8Pt`Fqcb4={>@pO3^d-iw2@@3xb65C^0Qg9MpI|W>co4BL-}B(sswUfaS(B+rq1DARn`G)ZP=G#Gm!&_2?9<S`LYHqO4fPb*Wth32nSWIr#LXL7-0Kp0Ypk08ez(F>bfTkWLv;=Qe|PH`CW1JfcRtdC!%PZXcyG)W2gOvG@Gy<ADTm_RbpI0xn!w?$725a`Ii68Rz4dK%$t3iY;WayuBtuQ~b#i7dp^hj1^O~0#>Ixe#MZ2_$lkT{pn-!!}BBcQ0g|Rm1!e*#h}$(0F<@=C}Ty1j>w<iDDR=PN_sw(6_EnrxsK4i6rB$qWWfF+@^ed`;b>bvH@My=A+nFKgNLk1^($f*44pG>dVDDmb6BI_mL9S%&_{qjW!H-`ePY7XTNJ3ElBrZ?pn`7Ch<4L1gzY{`nEr-ZeBHfB1PuOjV0MA(XM;E?f<mu3ixlB!WGsc9IM#%ac(7mb#^vZS?_^c&J~%Xpm9TALrlmAhj>3|=tT@wARs%KSl<k?KF>ruh7}Xb?yGYu`W9W_KSodEWDqnpkvreQ#BKtk_En{+Cm{P*LQEHO?(?-#10F(!J8l@3g?3j|iN2figUHDv=l@N<EQP5vo)wola)?J!{h4+<yXa)jh@zRj+Y>(vqlvyaz0#vHK{Y28C9C>E4b7`vY)K7ph_>df2SoH)&X1Q|NnugkVmvb@!gYHY@D3Ea3zywjOjrv2eBU3GeXmQtO-H@|%0cxS|sPvVJgxO@NN!QhbeizMirU1;`LAW7>xtyy~OEa?Lm&Ls=Q`W%;c|(NNm~zbac8M1vDT)?(d6|)EEa_DUefV(eP&|Vg>i|%&LBrGzqO>W3yOpo?MN?xei_H>05ld4u{y-6*fkJ9qDQ7BpJxgVmK~Z65+Mj7J)Zw3h<6S5+vR!kKMeb%r&^voME-H<r(rJswbcEn&xbkqaf|B8s2&ss|dHKHl^ljj*2c0irrx<xtJ|V$e1OK{CN6CL9;SoZ?)1sZOQlt@Tuw-pdy54*utj>cI5Jz6*g|w8KS&|%w5D7j$*eTTIabzI=K0k9lG&HMZH$>ViRPN36DAb^o`Av|wP{U+M87%m}in|!e9+mh2IUgb4pm;S>4&-!cc61^IuVbdp)o3%c`?AVe$SrsYjKrCt^9MkZJ7DW!jKxcDae0zL>}eR@sSnC6)(=q5JBW4)fO^jdQYiL9P@u*W<{Q`djC{bj{rkx82)5?@`-C+z&pBzeoRzk0v!!^Ei?SZZdH2`<Y|%BvJ|TAFWzmql;iKqC8V!;=A>FKUOG;naJ2el#J3fP+iDTV-{Fv#e;b?nwx3Q?2*myNG@`1fFa`WPXW|k)s#kp(&v*El50vM?o*Jx5BU+Ac|<TA29dAb`K(GKjn!zBzk8VvUvg7LQXX!+F-R;dx(&N$3rJ)PAxQFbcG*vZH;s|cPF=$FBLyh%!)QQz~0u5VcT20ST<%sF=vUgpPsz{y&na^6h%>0VKP5`1Dw<P}4{xltlA-wb_j_`Xt0tF!%n9RckEBQ4`@ayFP$u*Kea8{_|6`b3WJA8+@)v7aO@MvaWmomv<nc8~^jKeln4q`O2^<#9*CR{^*B0x0<O)ZGf=<<wB66HDagBX=5ZQgg+l)oW7#2#_7M{64CNiD5xX?J#31`8I>)2~%pZQ?mmeld*sMW4;AS0O9-KuT@jDfaN0v50x6W1a(}q73}kzYp6Nc^crZMAzbi)e`K&Jj)yT8f=Y%QPf<g<4MbTJNfJo*$EZjwAoH^=_Q7p#bG<iguaIFLo|E9@!pUq7^&21oGT}*k&nrGy4z-|O6T88xjr%Y11>hD`SxOz}aOqG?cGSOGKdIVK2SX*n{ivrOrvydZY?F`4!0k_$Ry_g+Ag_STBfgY{6O#}}ae5B=DhB+OAebd<g-7mIYF}CHR#Cv@6>~2aDitWIjIj)(ThXxL;+Lkx)BndBh9_qEsz`PZ;w5)lW5P$V6|C$eY05=Wy)DxBYYlvo(GH^#$B+(q6VBYqA0i5iBa?V8KghTRMt7se)S~N8uXvI9vUmNkspp|4T+Oi9i*)1#<#S7*dlAqQ*^6DY6)d<@I6*anFx_2Dd`VUpDY>9SWrc+$4U{3^PqK3Z>PB?1Ph!7TS5G#rR-?11JkQPRfyR*SKK6{P%pEZ^<xGA{=g@xfeD1H;Jh|P3-CckDB0wA>y0)XczHqC2c@;Lpqc6`m;cOHg&A86~wO2KE%<XMQ)2Yi2vaYx!^jUJri`P%aM7LCm0~*yQ?bUqJ2;5`zC<gzU)e=ZKY~l}C<YMB|OGP%40@^pb&?BP_V@CApIOV`GLQu>0Oo->R!qRevylCh^hYrm{5#rn99>Df+4zt=YIUA9FC>6TQsyqfm0eq$5@oq3Jo#rL4Wp8#JQ?mM22?J@pTX4(RCu=Gt4yR37vjG%fs;DXDc7;mTXcr30O<ozwbbY`na`^cDNKH*+?}4qKEweL|Ex0rf0v!R80<&0v)J^4!NZem%#VK@D*(t#XOQg&xMWPB*p3wx|zo$5=lyJi=Al2_YyFfqK4@SkBm33q#y^cPur`&MS2%c#Y1N{+<QB9QrLTSV}$6|Ne#dOBAB2tZlB25A$TQ}{G=;QKaW3x!fcDLO(i5_Ctt0=f)mdUCJ7Q1|zaoRm2zv8NvsG50IZm+F2rZ?&Ai!OO(3(0lf9^w6dG9SP&Q5+#)m9|gwG(ge&@4O4_{K$*G&<677R^M);bj<8U#n`pCQ#>iOa3@g$#~jYJ3lim&>HYZk9CoATQfXe40DIfTK{dI+CM)r!<9mm$T7d3gr(n%b-lW=^0#DlOa-D~na4$TTH{Apx5M@TNjEJ!NUe8@GCb$gD-PYG6dm+v$FjS1Kcyr+{U85pM5wG{Wp+%?QiZrg9?{0yuP?K(m<IhknDu`-PvXp*#P^j+BW-+h}M#Uu8SCnu`wZCO;B>m{jE`PDIsuGK${I6{wMD7qQjG{ADm%llb14M6=4*TD+KDmw?8XRA2wSg55w_fFq-ueaxz%nHTxRe-Rmf~)No0;U3Z6MSFFPgCS0Hqp{1YTlVC2&sv$EQ!_@xUi=M?_yu;)HRtP{8eHN2YA~wQBq9Ob4+mzlzv<cUF_7d#CQ&k=_(WVGp8TT(LCttyB)s2}49Jocc(Eey8|I#k_iULN9}mH-mdL@_7Ugvk{?8_X*~?d1N8DK<*6kM%{iQqnHCJ26%{2Er)va`V(VYhk7=EVy;)K*q1VqL_BsY;gYHv8L@@wAT?^XRE(X5;mR;ChD53u*NS%K4EEm0<7P<;UI2?z=0o31KJiC5g%F)f5HlT6zJ*=6nk{XdKIHq(cEHh{7s#axiQ&r|vB<9oD67(kt6}rAPzl{FKb>!wPYGFr-w;4Ph98{yUN3mb4l`XSqNWL^8C~5~5kkPfdBe7|tp=GjPokGm-5lR6yMNV44G8lw-@UVg1{K>zLXPsbdt=q0i=U5`Jf>%QnXEBJJ|lcSueysv^{2ZqY;x|63o}JU%e>a-N{hHB_A(d!rBYP*Y$gLtaUMjCg(?Jz1Fo#4x<jBY&~$kg`D_;<=5d<}6sRJFoL(XVud@ySg$&Buxr$sq^(AN?LuvTW%27f|?On0Y%*nl*gaAYp+Yl*4zh>rjYP@Cr5z+^AMA)G68jB1M+XD8qn29cOH87@+n*E6R#A?Vx3`XxL8c**`*f!zSa6mlJ_r*8tOB(eU6|J8?0;M}NFYo}*S`C!p=`8+?sh@yy)kin1d_Un=8vA6sS9I~dYba;#@sBm$jxn@(y<Fj}xWM|kL44&wMnb#)`}xzW%K+HDD6F<^=U}w(R2qZkBC_W%9O4H;kQIkcXm8!WGS4#kvgCf|-=j;~x5(Aw7mN#%o_60cc&Vgc(gnNW_RjM=<)5EqN82-E2W3QFxcqEzqT3C!W$VoNlwr=E5@ymFAW`bN&;OjvP)7Hp3UD8xyRE*h5y`yo8%^c?kb_G0&nr|_(&pm{Y~bhVD|?6|D>^z?iNavryGpXu$a82JSZlHua(k>ggQ{N8tCS5FUb)gvExJpj|4tX+U)v|Wcsh;oi#aRELX_Bb(LkNwyNtsSVH<>Yf5>scaHt(F+aDXyioWDv&Jc-g`QCa?^sq`sT=sHxoF>4^9$rNj05z3(p0XWaIlShtf*F5n^G<MEaGgx)eI^%t#x_`m-a(=eK{!6O*2#a?DiR8(nI$ZiGi>OVzut+hyJ<h^sZf<XN~h@*)A3=MBS<0mTk`uUPbVsSoY3sIT+^F&@w^^pS^Fk*Vbx;lm|@>1g|BMI2w2ZXJDeI!vDR7vjt;e&QnCc+XRJX#P!MfMysw5RqqE7S3vAY&vK*u!p=1EDk3c2`U7v2M_T4t80-~Z!iR-U6AqWakG%E5%Ml;*S<7p;XOzZ#;Ds=zb0AEQDx74Lo-P<4Fh~5g^;;kXt;Lr|X-;EHQlEnkrPKgU2ph7)L|C`se%0v-q%PAKiY_zY9|1GOnZ=l3Un&P(#PGnTW{D+&R0B#}E`((klq^zR~j3LDd&+v~Qi?#W^GVJ%N#G@7ZUVLRCQrf0#Z+`s+k~*a&GqMn?4XrCm><IDDAdDfJTCH%g#f0@HR`B>P4`q~Q*oF?pi0suG4Ld#K;a>B!H%_=qCInvEB`=^$G~Y}iK!W#hcrsm`fs_ZMov#Gdx_eL2hq(0x$+q+}#qa$>LIc0gq!gr((yo2~PsaLT>m)LjYwuAr0N~~;sUKJ;qE+^~xC0=CQgVRi1j7(HMaX~+<x<bUcBs)wZfO6<V#a$RK=W?;5LcmXxZ<o?B#(GlU=}1op&i+wvee+=_heQNfZ(EBLZFl=&8RqUdT(s2<SF@cXbP*{z(S9M+4jUf9%PS)SaeVfl%ins3gj~3*`a!`e}2|3PWd`GqB;fx3wW!dX7k_iuk&vJ+}~rGNhb_w+-wA)w76Z|$S4fB*+W0#oyun4m2e1y-_9Na;Z7y{mgk&PtwH{u!jrW$=gVCx)dLBl?tmNb!ni+w1s=zi{l~jf;M_P0b<}>y7T#otF5pu}5hao+)X~tH<!<m$JTSzSwYa$oQYtovmPC5G^f`fUgS^kYQ}7l0EF#OD;w+ryf=5Z7Kwc8whGFF^Ej8&N;%{-7I!^DX)_5<FaYB(((iL%|8^r=`LWoNkpXNkolU|`T$Yyj(70~lF(M6IZA}vuNfM@zIWQ9i!)!8BzN7xgEwM2|JX{b=XOu1xvZIF)Xjr(EhQ(+DU%b@TnU^%&7={#pj42;t$0<Nxj;C~?E2+_Jr;Volz<+Ti<?T-5HP-ywG)hrm2F#3;jOu{#ly$X^9>=5?t_7x7#n?Ckg`ar$QSMWpi_c=-B@}}lK?x-c`4$l%x7iQAzWk7U4h>gg(dRiIE-eWx7ZWstNJ>bJgdHN*YSAYsTT6Xq^h!A%(3BU|O2)~{3dNpj0O(ktMb35@uqs0sz$SaJjJ*W&*-wO`nnh1~1YJH@qENN}B1F=jM(-OZRxZit{RqiD2SC)7U>d``!K;o=SAuY@1+rE@q#0CmxgRBkG390zRAJ8+t@b+ct9M`cBW$Pm9`Df9w^k?7Py9A6g<x0|U_1v#?<`x4yC;sPHf$re>TBQhVPj{{MUtz{yu+0o!Zq=eE)GOvJ+Q~0KL0;dfy2d#P^Gxz@|Ne}G$^0x6e|FL;xJU-Bq$;W%>Zs4ntB@Hl@G0yJ2sx5pkLWFfJ@k*ku8_$hFMmSFZ;43#D7tc}ERd)B$QJ;wM8uji_sJj!>LG7$OqAfPyss(tvv>SEA76O%^&FtLZMG_F`4FX!2!blqA#~HKZ)N&YOfrk{q;#jugMJgLkv})43~dBC&6-N?Fu#6+|HscBq_@H;HF1+#qMV}Ida>#((aMlk^x`9kQ^Y>{0ik_G)NmYX8HIv};)M`;TpHqBb-U^x4`$d33As!vG{@A2_Wp6&5}AH8aDU?wAI3djS2DHHG#^-}=T6GQ41QTSeCL_#=Xy>5ppWn?Bgb4T(bzn4Vg0|s9%jY@#|x^Z2f7T2+SR{EoAojZ$A4arKMGVUUw3~A?Bb_<{2R1rVmDpKx)JQ!-W;M6;sM(yph-U<4)qUlqye=H9oMCc$<JI@4EJQypck!Qf_Gy)C6oR1gZAKWN5Fn@;}IPJDsbNxW8SSnOQok_^-p|2u5QaQg<<*Qs@X1B6u9j6B-KtbDJs_Ums^V``C;pMc{Lpz{xK4fDv}~$4{dlqgGqbvclPjYj0x}{OrF;!>8KyFeh_6XulAVK_W_6pKmA%VWp^@<o=D$ySvtI9dh-4nUDMKNSIMkCH&E@t`qbXiJnZ;NZ~^ZHdsR~)8^X79ptg1F)&C{IDUI{|i~VbG!yU99WkcIXh&>(G*}FsSxv_^wlv|j$g0iybDrVC$2owxF0LU_HjEGXv!N`0_Lu|-lGD=wrij!I=Fc4P#^qMLpr1HK%w|S&ogn&n;t_guiOepo&AKeN(FYo`j>&So^0^4f)OAVHqDyFe&yY4+y)BYh@7PJ>N2sbquf`2}vlgp{8m<PPh?X6RjJX&GJv?7ZrU%z5Hxd4Np_NR9O?Nc`HsZf$jBKDLafD4TSS7(KgY3iu=jOO1LI@QKt)A$bG%ZfO~jGTttA8HWN5TbKEs!^NJHcb*aR+B(tiM(_Op#(dNrO+Rc`>%Zj{(QA_22#CVJK^e(F%?Y$Nfl!pf-(h#UNs6yzsM8<!sfNYjJR$ExKInQ?bRvKc?HY+^|)iMDPFJpViZeEIY(2H8p<fKrhdpK;{PGn&QG4)=dz?St<k!+%A_RYLs!zcwzY!x&h)e?CZ9IhsRjI>=s&<u4>oBu6zbMSU@ym*BgnnEL8Fz3F%`z>JNWg+#1&c0^1fR{6yk<E7?I+hn#nacInn!<-bjM<(J;o5D~k&GOAZmEqfu;4tM$`+XPHj+`ABq(PvApS?2A7~7T_=_s0*SF&M{qo{legp>%{ejn+FT>qvVI9Oc6)yIAAEv8P?wRX)DyFw$d+YCqPmi_IfU8gA7UKvmj+gtTfeD8d3{S<fWy3X@KbWU84ZnVEryv+NX1X#6j>lUdC|?n5iz_b#Sy|`E-C=<Ykcsl*?f|U<j!fsT-kbi~=$~Ou?#z=SwK_{goMJm1l|##sA+UC-&jY_*|gC6Cn-twZ>faOGb{}%Ib?M#s{M*PJV(7sMrOpAFq|e;8lRSw>%H2GgPnZbcU(b=81GNB~p4Kl5r_&aK-F!Yk@Ij)`_+mGtz^7h-0+-jjGU)HOY6-QwGz@s&{CrxF=<NvjUvo1->~SF=z!YIocW{_?SIw#kX0&QO$1b{LHJG0;IPDkvYD-IVgYE^g<P1E`>xYf_TJlC|vfmv?_yQtLm#=at}r*&rA?zn0`0gA*0nV9*#$h3$%w_V#nU%>cW%UKxj~m=y!9g>OUo4#iqPpt`y6OLlNJdtS91x&w)ZwD4{rkP&0x=vV13b|CYiqNQAfhh!Np0$&r*WK~vP3euBg*`trf5hZ$z%7v5;K{(&Yip8$(56nI_<-N-tPZ1NF(0c%UB{L6-0EBL}%|Lr_w9-zpyDi~ESDtP1jqmRg&oCq$xC|cjfM1xfd*^o>W8?ZlbkmK}ho3ARZ^wMy$%?i<SW5cHaA#$PK4)~>QguaGCch0d{ddzmib}HcF#Aw|}tT}Li!SucImr5NiQ##^DJNM+Kx+pR(8{>M*D0oVb3w0|TKx5vmOvqRH!6IB7N!=vK(GdJx9eOstvj!)(gi+aqRl57{$sW*;xRh;&$Roe&Qgv1x_n%NuraH6-ks>3G7N3Bl_<P~s6q2_ZB_|~SDPEjX$W~&O%!(d#o~3=89YAV}<WzZEmWJsxYsQbbZ&_#kWJN+ESJnneA{tr8hCp3oIk>3e#sWY!E|`}{#h)z{sh(78CfvPv@xVBzIpAjmxeJN^{MpNquimyO!{dOj0=3uD-pw7SB6@nq<FdXeu#=`KXz70F8o!sGJf3It63n0cDo3*V_BDW5w8dLpHqIb_BaT`k>=iN>)mE`m%nJ6)M*vNztQ2x$lD^V}y?nYJV%GJAa89*l`r<9_N>m31<voF`2QNFv&_3*bb=w?)BdG2Ir98d_KsV|YqWdR>S%*I^x~M<PYHSQkZpBoBCq<yJ`e%V7k@a}yw6WeIWJ$RQj5UM2Q>1^oGCtro*1IoTu&omJ#Mv+_7;aUx72bUU$y5e4s16+Bs~RD4U9fSW)qg{0p%(LNsRYhQxBsKM=^lid+xLd)NWRKNL8{3A{5;y8cei2z)fU(;2D&={*QgLnoR_d6KBGXqln&?8Qu?<V7DV7Ef`638MpCBp2Y+0sAF>7({jM^6Fq$1XLgz$#F|oEe0`Y?{Vy-8uC^Vvl6Dows@1=GC5W}bBJJB*M;GrHtYOMXS{&rM)NL3()6}gZCt>1dAhMWq}_BJKez?3!dL?<QE&G?ip0O-0i9d-xC?p>WmEEm_4rEm4{hdE^=e<1SE1*J?}MgrbhsI&LA+tos`3Q&o>ZjjSq19BLL(<87;86uC9(kFx0@+^v>$eP)TltSAiv%N=v+!uw&mn)?V;L@q-_1LW*#_)#{K5FBW7+OpnDjm6uE#<zL_&|q&1{vYWMY9|Fo7y6?sBpz`t+aWRcy$MG(<+Tx|KKf4AOUhWIH&n;2%ssad5)FqFo#WJp~aq4)|!h>dQ^$4_6qw<N7jn!pYQ;@HDj<N#1WbHl-co2TUR9p4W0w{t&s{^xA!msw!I?A3+^mcF*|w#)NyIHPS;-B;n5va$(m@~<e;gtI9_9;!%mUW;VqxKCc>v*tQl7Wg?f6n8aAvHKo!<;zlNS2wqSA2dTGtmXZz%yigxOpD>#TjCE|iR<Q$@0)!8B*MY*uHic^HRwTIGxWxP0rsSsVrRK<8Zng6A+7V~{wNoTXwop%Ur{LX;ES#(+2@!^&$NQ)hkX~*X8+C=6!Zsu*%Ak{pG9&3c;u2`Hk9<602*Pv9Nr3WtGmNu7D0G&_DZhuS%3w)}+hBzIXj2hX|Hytdu^vc|H*h5v2l62m3LNJHg*8F%aC6BkpmO$jngA{2kWz{2!ypWG%i4~C!J@x`11F?FEK8RiH$A?ky{0>izd(RxQ^bE_OTwJ_Ogg}LAqhY`KAAvS!A!zp7gx32x>Qm{^j^6fuR;tjHO0mmV_9Kiq7FhU2G|jUya`syvSq%w|(FSJK@}7#cthx}51upA_3(V42)re1$E*Gww?$6`GZ*zvyqqo&kx(kJzO%Epe@766Is)FVydO($Zh)KM71Q4$z(FQKG2&JC?g$h^y`A9t>k?{gN#Pc|B<(vs-W9!S@9~=dU31*s+P4eAbi<g%>8KE{6VhP;7E}|TY^X87NhtCy_WdXo0Gojj|{=%r%rmzcwoAwONngV!e%p?`51nr@UXQ<<<OY*Dks$XXCOQPM?sE0QEtDD~d3T3zUFb&+6TS+25wRYOt$kloUQc;(kZ6&%M%;#|E&nLmPNbBEYuI7_rXxp+V8o3s;S)5qe!lYNSQe4d|!=0>!wY_E8Ol^soekgiX>CUzGr;D`<#>b?yHbc;nrN9X%Iv1{?VVtAQFs*aQs1oQbX^g?=S;HMqQR!zJ_xPOY`*2pcOF0vVeN}bAExLj{GsXG%pUq5ffi_D$y3Ey<KPZZCBxJ$wbe>Eg2T>7o3CV#9p#r;I^PP3uIe_xA+a6>KVPjZ{>0ca$z2-jdNe)%y%e@Z`=cT?&(V)dJUDcQbjB*&%LNLuhdWxPpI;flF-H!MBude+JK6CvH%4wGQm_+81pADx+zQW01sVOg{3f+GV?4i5k1IB1|WL$el?XDDBD)UtOzvm1DbG~F9P$zImpx~6(k8&+Rx6H<+2t#D5up<cHXduraf+IhJv4r6)mAI5H2Ixw@`^(#d!F*PaS}m9T%XUnrn4ps5d{fB6iV~L3myBCZVgulWwRSH5qjwK~tDiwcgMq99$_f$AsPjA{xTRI=RWz(dj-M0#otc)G##eM`^5Wr#8gevawL})!ij>i8i%kmj?goiVP~hgN>RC&ljD{F1u0(%n0f1W!2z8TbN~G|-wL#*M;I0beh)dj9*zD_f0M;RQ^o}XwgPyBN$JADOrjSv=!GR<2<Nz^4u$iv#1+3!Fw}=0$qj%+sziJY=6%`f(-dii^-Y!M}$q72LuFYJl;Q0!p!+OE9u$&~&>9%|F-ra+@B2Cy>n5gfKO{3#9G4>@(J01)2&Ew-D;G2{T_hkiWnhgewCU7fA<>@!{Zb(BkavP8}I1Xg_xlBRWgpMzF{-;=|{vd``)y&p24ZimH0svv)5Mx9hGGG$UG=%oe;yVtNYs`pN!%y=)hYz6^@(2>9TXB>jBw)^0I<Z*N^MYpj_E29Ne-T>BZB>FUwKkv8uLrZTd2G!DQ!fs8t|N;?n1WgN((QV*8QL0Flqmq-x4^HGDy-o&$pFgvPv*A1Y@$%2;d#jm^C|}d*({b(QPOZ$ToH{vLY;A&@qJ=mEpx3pSv}63B;DXBSgr9pp^uBo6+V+7e2b|7AV0SOQTw|~_kSCNH<(-OI55oC&mG-J*vM|Vs@cWK0ps=pB!bAdi@S}BcHuy^N`;Btz-~fm<de)Y&<=s{4tH-EX2Bn!S07Q6Ip$G4{1DURkyb2EjZQ{foG1sK3_kdPd;NGyHL!+l041Bg+Ysvmd{+Vp*b6Hq{@ib7Wdl6w3b#AjFM`OiU7-g(#+JX&*ky;HJJgYk+sX_f7O?`xkKF#KpEAx(8I_J$e#eF_OeH%+WdVyu-^&yUi-CcF<JZp#x`zq!HThfDZ3(W%IfoKoO|URhPgiSR6{tQaEa>04wsi$Lry}Ee2jH*Ekv(>sLDdW=18Rc%$l=ok;aKdX<|P3kl1po+=J%3uOz}`{R@`Qx#7HC*78iI!d*be{r&?M#M)71+vJoaV4%j&?7dsGGn;YA|PVc)hy2ta_0`aDWem~EfG%Tj(z$eOlo8OvpPThG4(R?-#Lenf0*mwxILCV?;wUo9Q=+Tn0fuHHCU9YBzaIMUMRgg5|<7#K0P#mRq&FniTm0*uBC>(eaXC%@dyoBn5m1(TCjKXGVHBfb|Y-+vRCE73!*yxjPG)jXyp2%5C;I@!j(orb!X>x<Xl{3;q;+w`H8@fB|nK3aPMW8)4eg1~QK2f>LGo8ek%gii@^)v9gdNqFiXzIn=HN)9L4ZB#r89>HY-f)Q@7dV)OU&-pwS)6ChEK($jio%AOXiS-%Fjj=Kur_@aZ6UOVoItzMS~O)22~~N*ZAqZ4+qeWKSuZRN7qdQylI@Wxt&vH{{+^?t*ySOjSMj~^yOnV)9u=m?_e7N{{7$}8TC#%m)zv61TvE1NvGv+1X*Ekfou^9UkHqnj76T}Mv#CM%6#=HkDGa?{w>GHc3*Tw9TfG?FpkE08HjaQ>inxKwD~rQnzY@+2F8@T*U!<es)C8ONqv6*cQFFCKxM6-cI0QJ&e(xuP+E0R8U&|p^C4i0iNxmFpJ2qzFE5N`L)n?+2GG#_p+xc#8=>EzhyS+9hFI7_J>TuT)z?$&@1$3h>AVKhs{@j|tKX;2AGcM_O&W)P)H{BS;@5#Or8NhlNU1mL?I>Ac@2ZJjtmNO9hf0FXhzerBWvL(q4BwS*@kK%c8nU}<Hsw~$?7~$EO|7SK*)HR7>b<B^2I|)<EFW4CBBd>FAUs$%Ahq;nYUd;^cDAB=vf`yoGdCwLIqicl|Il>#Eb*2#_NE_YFA-%d6HhF8iCxO%p!JL1nG<c8jcIZux4?P)m-JP?eTLnCQ5j^K>C`<h%P}F#7w@)gy`xKnq*yd?jC0(hT2=1ZRUTgKJj6u4!sCH?B#U}nI&*e*S6=PMwI@mwm&ap~8W}q%w3PS8UKII%*&Tn~wT8nD8o~LJc5Wo{2dD=o6bQzPeudyCL70!$Ezi%`!(jv@k4#vkb&XQy{kR!youfI8@Nfk<<y}>?Sn0JKE&~RnQiUbS};r!z<*>t_-rFXT&I^iSM489H(Q|*E2faY0jKb?=&4_F!!ocT{CcuV@@4nK?{<l3wV;ykd9aPpXgxCWa=j7U|L_Y#Tp15=J5uv7Tb9VL5aPd`^1g^7JRWXxhBh+wY?pFo7&P(Caw-&`rye!G{tqqE)3BkFk)<Gpjf%1In>P~uY(uysRR+?ePmPoeQgzJ}8=x~2e!AI8FcM5jsU(<*Cj24Go8<E*nqN2y7nA)5SDorw0CE<o@=aTZXeFz%4qk8Uu<1`>wlh}$~N3KN*i+Y$huM*6JOE!CvXWvEVUs&8a0S=)d$JjPs&Us-EmY50E+LMW$Q%urnAJ=QrXI|!w6nOZ?<d9IXzjnr;It?>Fni|Q?$fyw<+OU&vlzyL(=gt9M?-Hgepmmlo#S0IgbUsF)b2}u+?*8%z3^efQCC_b$?qY_giw6RV8u##Ud#t0`KcK98y1Q~omAeZa9m00X_ae}pLerMTKL}Q6k+f>3rWD>0YM0^b_wyg2nUne}EBS*?>q#4}KC@tL@DZ;W$e1=>aiO;-vUjVTmQ&~vp*7f|^&dD|La8YSBEJW;Ae`FXREhGDG8p`N`E=M7Oqi~5CtqS(cwFnp?AnC#!!R?32bV$kLCWs;cJL?Fvim+MH7P<xT7z0H_Mpx|w$Q%dY56puAR*6^}V_XBqhfJ8_+Af0Fu#Mh5g^fW6mB{&NYYcbj_^+fX>L)67NR^*7kIZcG6$=_dkI+8AY#fW4zq-K@jh;NJ(iE{>b|+hW5(0O6{NRjj8#kwsu=lFF2EFAG7SUDcRf0z>sqfM&doc+vwh}cQgUFkVos7}QN!;OQ$3S-q3^PsBr&CBq-WAv)!2b9EvbuuobwSI(yW}r3NVM@^f<16Jo&;VE-c`FLEpzlMSNE&daIow?-s@nFDKk0Z<+ypW*`hgEdBfF(+7NRBmY^$KP-%ETpQb4PZw-p&0_Yi3F55t3LKVF-T52GXVvF49pi~S0Od+XeLEX6@XEKmoc-i{q7)E*Q#Am3CyETdD`~79H8ywC-u#^B;l4ksRG9^Q*`wASz#iFRX^!ejRIFsM-qh|PHHNdX(*|JCG0s&8X9mAnv;uj}=1w4p0lV*&<F!@q4fkH`u^orA6Ascuw@g6&1vWl^|;33y)1)&m{7|dd_@x(A0vnIV0a16GfmPR<9OP_BJB_1CmWB_r2ywbwXY4Fiz$%TYAW^5tIt?3&D$~b0)t{hk_Nd7wQ^@Wj08qY*Lpup=Fx05*7dQkO9OV?2cat2&;qaI&S#|WM+)V;3Tf{<l-g)wG$2^EX;1)%ar3xs3fUGWo!{VX%Rn#_P-WwKiOLX?+>e5LiaC#~JA=pwc<Pi9u}#nNeL%-AkJ>DBugF?$mS;(#R#Gi`O9B$VpWw;0Q*Gh*d4ZKl0V_A*921QS~nzIPd^U9GHF%zT938h%CjMY#&VWeSNwpOL1F4A!LMEbeU&1g84~{I#VooUd!{wS^yrDI1?+qUC@>)CAs@AyChs8cL1S2`VgREjh>z=UQ;E1|)(bM0@0L8^e7;TSa68ag?8{thrHg&(Kzeov%R12MQr<36hp)hT8~+DNG_$EghQ_nQj|hn}pek@`0^k=(GKfPHz`#OYT}))xP*hn2e;(6v`QxVj49H1(#;yPs$9F#bTuo-MaS>gIkc^t6B?)Mc(-s->OJH?eqbamcpnlz5b(SWxX^?F#eQI|FF(1^tvX1hW}Z7o9siizL{G=u#XG0K${TNTIsms9u#}M`xlIzZXsG@kryvCL$nqr%giuS-T4mybft;OnwPvS^Zkh|W{v-)-ekYCehY=h%Gd0Sgz)Cm<YX124^n57a>C>;xV>XIx*|`eZ=w2yj;sVc1!!^1zHKrpTI|V3QhOS18Ao@5jzhh%g;Y%62r>jnEjiPwK>D7jBZ^M3HF}STad^J_^oP5dEj&bD0Z<m@bG4IEGEUTs3yqLeXAENXG<PJpESxZw2zn0-0;_CBqsV*UaFwh)t%N7f6|Bu74T^=b$afuPMD^_;@gK*SRIh&+uX7jJ2<qsEtyR?<$;mKPWkp#y9>0}?@(qEyKV$|FBEimnr`JvT>p+DO2jv-tVo~c;HnOMgu$D}w;6Tbzr3B@1&xvgW7-Lk^5U%5N2G=gp846KWHlrZ^J_k`<35YzHT$=#!gG!)<WsM#Pe7ef;iBLRsP@Z{0%(Y^#EXutU;6(`*B8G*~`GxxoXHsenWr`srzG0BZXN{q-FQIg%Ewz}ZuEIux>jng!Xqf>7!MkB&vd%mN`g*!;>J??&VZvRz+L_9=7|8s-i!vb@^drx6czDncwmtGNas1<?M431yh-!b{m{F8w6%BC>m^Xa9whW!)vTL>Jvo6Pxjo3l2aAe@&@;Gb_=TE!hO-xY)ML@MuK%^B+X36B^KVP1<L+VZpYr(d@Ow7!Py`YA!k=IRGs;W9mGX283A)ncMum$wnnM@L3n_*Yp!SI9%*yeWqC$Xjh$H?f(7CLrW%UR#!DX${nZb~dx;brHO+~V9lJbV-nsFokOtScWLZs8!EoL73cBqk9L{;Z^5fP4w3%+!%I10z+LCRQrC&da2@(XHN~y*WLVkrlw}r5nRUCsqK0^B$Pb2yM`A(O$#$5ao!0(TS~wz<g+@L6KgNzv3tec#S+GoZTCJU$swY3JpdU&Ai7y2OL;%wB;Tcd=@D~nE#CXlU#L%72rsuH3-G;RO5mFx!^AuQT=vwXx#+y-6$GO&|ZiPLisT(*^}v%V7RTqO9a-?ORTaBE+9?RZjOIsx+v`Ox$CuBIALu61)sa9PxCUAj0iJYQoH6wsi8<(3t?@hHrkqiGzHv+RzWMXDr+PCpd3Uz^bofD#qtLJfX0;e{$U?J@bvRypi-li>EfBAJbEg;^VQ_-$9zd*wA-zQPzF^NK1E+s|03XNl&-sTL%<ZVr$blVQnHmie30m+BL%E40+v^OoWhy4Xfa&0R>-!iC@+N=6mNAC?LbK1cqX*m$CA*4jJmVfqKYO9)UI)&OKmWeF6~tAr?t(=;oVSkJ^KEwsy5Rz$U!H8Bs~nC*^J6;YOl66dSK_`0{?xtcq`~}AQ6i^!v-$Uh)7@A{RaWog8smOm?t@L%LwplNLiG1uS_s74~e(Sw+GD~L)``7O7q3#)T^Rntr=ghOye5U9v|Z!-y?Tcl5*|4`NUj}?nBBjBjsEL^A$mW(g@3!{JmZS&mytB7}lbeOu#RL;o)Jusf-)2;!=>9jYU=c9>?Xk;vZi7O-<bp9OeRExG?C!kCZ9A6_4ak@uG*rpQ4Y6&a9)w^l-s2Slg=+)QGacZoHwmdQGBB{6XV=SbO?euP5KVOTe+Cr$QMVhD-$fv`Fx0S8_xqEBF6-SqfohN8ke?H?DtG=9ZQ>k{$KeCzIhw=vavusjSXj^4f{(cFmllxrEd<K^%m`-c$IcR+)rvg&#opSzGy;<}@(5{miat8K(dgno_u)y_e1g>CyMz#A2}(REHg&B_T$TI~De6_hcH0JUUDx=fskWd-ZS46S-qJ)=aQ2Q1PPXIVoG5>{E$WSimW`RVV###X6o}Sdyl3e7%i$3pmY17Q8LEIx*)*JuYyrXbpAoZ<I<v24%=0QrrE$Q661LAR(V@Eo_3W)|;p@oo*BheBl!ZFAA!ZZ(hbBC^nja+}zVs8cK6iou*i!-lq6zj6YrxOWD~N&cK4nqXU$fjp2(i9N4<zeU*}K{<6Zj#>c$oiaWP5y31~B#fGZBx$#Q<LI0o~kI&TzXj{#1Giq7sDAJhv6p@*%Y^p$fmbxk5;wRBwKos4=k|K&GoQF#Ln2F8pl2bs{rcaS{V4hHqK?fZB)uX<81Re)*@@Kvc(Ugv14rc@Nu9SLl;C<V_`z@rb7r!)rxfaJARFI>^TTgCa!o3?)Bozz<Cz0%jp<;yi@#MA6z*`<r3vJv&`2^L&w2r5P`9y)>b@DM{9xs4s@9~8yvMo|%)7JL4mOs|DFwW(NOX~JYjLiSPt6bKCPno#Rx3Pk4#FZNs5}=Bl*|}nmiJUYi0Mtn4VY5n+6DZ%DQ~S*#M!TQ(yFUF919HPQnp>x{*=oB{h@wqKr@Yj<L&Hg{#C&6h5ntmz{p!a!&KsN-Vx{ajgH$uoh67X0-s2}CWYx!5+#PAAvMsz-x9^U9V(CTKfOe-TLdQ{jzlM%xfEv^YP;+gY*~NRvcGWZSZr`u82lytG0+S5Spw3@yv_b2Mxp&!iqruQ}94-y;J+=s;SUVVvTyievG${gDtL0zUHe0dB9D2CY3zF*Uk4%<FaO?^gN!1+N3yQ%PtrDD4A0o9K(-k_m(Fvy6ba6zb-nPZti8a+5%)h6KU9!i@nHYd!5FTC-<HYy-oaeaF1&plft?L>*#L@X;eIXwu-&3;JB6MC#UNe(g-^{nZyqfL96*|3YY~LiG2OClu&jsi=;HT_eL-cB9a;%%J1pJt;ji@^M)N6!IP6l?OF`x+c?=XZy5HcxZ<r=3qHq4lGmPtm+`2R21C$+V9HuChNSl*F?KVDJWu+icz#E7{HITd8!2m$(-1v;#&JRnt>F;Qjdh@q5=&sv0bhw=s~1rSHd*AfvFMwyt`CH5%>j9K7)1IihdRe~PQhmz>ZTQcYB(|ST7Nvxt1&vy4%(V#8aHc0Np73&|qxt#5oMppP3+_%z?z*s*+*%9c-#Z^%oTrf_@a67Ya1|VxEq~t6F@ViL|U^D6FJvUZWn(5!N<*rKmvIC&KSgP_;%wKTIc*%%K)`naprzes7np?BvLeX<g+wh~MkgJGDVKfn{P=)q673k;80_s4zu7DELPvb6B!k#O3@uKieG8@TM$PeN|x)`u~i-!0)S`{gw4BrO;B5Q2=nO-MT49DTWeEp$}8$-==?r*9*-AM!BtmHkSjW4Lq0GkZ=?EVxeJ^Z<~1qNLU)pIdKn)LNf<+tQpXG6TZe+(lkEUnqEx9DJ)c+cg^WyG-qwTe(De!5<NQw=dq*qt1rj&Y}ffEd~&Q0+n8hzG6@YdY^MDpV_>UZ{Q+l`c$3VLwXV5t9>Gn?}tS_l`vtVM~INn7jk$y;r37oLy59YK#a|Vu!`rlgO;1>?Qf>3`p-|#8)qWX#>lAC9uT*v;cXqj2jcH<z-o>Nf>GO?78*HExAwr{CgC}1;>ZXPkNCGSyDY@?Bc-RV8P!Tf|l)i=47hhotj<@5)qE4AeJTFyaorVk}4^=r#?Z%zIJSl>Y71&;G_O9f}ji#`I3sc8$fs2Ld<CXVr>?LhpH~^^*qKd+|mFKti+w>eVsvYAxu;OHTS^pP*{=@)p<LAe6W#2r8dEp1_^W4qU>}J2x+GUJrU5DdOd&rsDP6qM;4y{6=NP(r#lMfjg=jdW!Nsn?+9|s{JbXfCohou5>*8ns1G3J?Ly2E0yB@<oR>h4YHP7wvMlp|Pd<r?>rj2<Vx(0Q@vpFt3Y{SFN1P7cj~ir~u~nZv!*+OJgv?>ix6HW8l*ggGDTcUOWCCuy7&6G_dLfMjP4nf!`wfR9+~s@5ardiRh?Op$;o%gyjLY8W9WyQhJ=(=G?vp96-5zx^_?#X>H9ojUfK1zv`kQ|)6HdGTg9;6D_2(@&Ut-@lfwU96Jpef5Ko|xHQxo1wIOPPi_xjt0ZxVzJK{?_u0DCS}&_T!e4|A%6>{4aAYAdR`*J{Z8y2TH)s1zHMAog80$xPWYLvk1>BZ?{fDI|j%!435S)#=Nq%};RogPl?g(Hn(^gHzc76ro;m65c*N9p=LSc7F*PH?J1sBlvDv>?D^R2^I@$&5@VLyt{aFjgIP>qnZKqc=Nz@6}c4sNY8D9F?R&BQ9}#})4{rRDJK*18sI_26u@(0m?-5d7ttmU9gRs0cxio|z1I?<2mR0m_RIXjBpWn`)uX`5BVN%HQLBMUhe%+k+gn4)DvXfsjPCUiJn2xeR2L`vNK<rG#6-Z_KcEWV15p4@$5&tt%2L8t8+0}RmxzUJR%0#TN_kyWO~DG5jc1s8!^N#lL|xii^uK8x>y#ghJ04ulg}$}zcj>F1@D?;o2*KX~&ZV=JLpnI*Wyo$kuC>Ckw7-#`)5)VS>t3&k_DWQqpv7keLv;(ACdNMRI-;~7eGvyJ^aq>Lyp&NS5>LLkW~-{JPc)Q2ZS@h#oZGDvC3?d+&z;C)jUEuN7Ok#bvDMs?2PAO4wNHgLWX)P@z~LN69!h`>_}WD|d>=>$l32)CKEK4!X8$;r+)pGPCo4rcBn{XZ^6wY!CWv3PwhofED*9YO{15lvIk^e9mkZLu*w~&$9LsB9?Jw>rh(fsAC$UNQ1)l`chZ@k9@6JjI)*KB19QPc&XXJ_?QOt_p>F@!ZXkrH;xmmX6`tb`LW?p^`UdsfFDEo)_CR?*EW+06Pftmt<^hA2Ff^lK1jd)dtPmFB|oR!p6$jb0f^OF+v9z~#KmUjF+&V0b?*Wx+RWp>+15cgE?MMy<GOq3M7a`5>U`sV2-V@&Afi3J}LtX(AE{OX=zK*It8m@I2I=0OyP;S-9sMEY9Z)oDyMqfSCHlLRr@7%f^%pNGMLFo7p{A0X1EL%GICQNnNLL&)(eBVT7a!>}4a62lI}>%_`3&|Nf>blSAnZfLTZ^)yghEzm4<!@6Tm_Q4+>o-4q5ia2t_-E(RGL&5MoG#rd&#5)`!(C?hw)fJJ40|Esp5a!=(uh}kn`9!GHFyn(WaMCkIPBZ6=CC#8njCS0O+9uwX5H!pU4wdH8{#zu_I?Ex2`Z%qU*S%!F-5|w)%~O|cJX-&Kw&B8BmC-<Ux}#EKxty@k$b7s5>$gOQ>p#?>v6ht{4((k1LY$C<fRM8BS}{DeVG3v9+`oA$#Y^Wf2>jIO4NAatvFeDUvZVF|E+hTq*m&lAy`O;wnm%yjW|!kKl=Eg9ECT?V+w4o)E(XuEt-%`-KwHQtLFA_xkpx~#YW4n)nXVWyg)Jzo69zbIo~d_ME96XT=vnSwG0S#-iJcKJu|9Y#!=JHNrR{BqaNfuRmITV;Mu%am@fJX9o}x1xlvyw1cM4bsXu!7Ru4YQup{`$l1m?fvDRm)5Has%d)Dd+5IT#o20_x7#**!4#**=4+?ZM@GCbPSzS50ByG~tw8I`ZTAGsKgkOkB(9b0xG2fD5E}(D_q}L3JOaCzc&_I7~s$!j>M40jQ;nev~IJTvgDs*T~W%5!8nqkPUtOvz)P7^&GsTt>Bq8t=I!v;O59NN^c<1N?{3_X_wxhkUj77)OC_dSTnInb9d{x^;0&wMcwn{8Xx8a?THWMzEXbXyzMtaDHys3ZW83+1L(^B1(|*+qA_|^)p4<z({z#*pY4r`sb36+zdt8lh?3Q@zTc1&(?{j7)SMDu)p*YI2x!zHtts7o>js#h_r%$}M_Znrw1~cybjGcpUYbk!ctaN8;oPAsIi3`-D!~`(`am=nRAm{6Cz_kD`qgQKBgaKWEC37|Xjn&Pd7azqD<0ARi=ljbm%;w$sGMOPpdW%Z!?JWwAg~NjZY(7i^Z7Ak8><WHQ|XhTnhtzgoZ1d7U65t`SE!Pl_na`PMk(e0jau>Ug*r$;^=CeNBRRk%WF>+PWzsjy93-9BtTl%B!)L;LgfLEZHR+;+jR$`3&U3#RE8EQLjiblYFer1S%Z%!8qv{!fCWz7U=o$Z~zPuvT8WEp5>n&b!LGSVyf{gq>*b?0&G_qs~|5*cTq;Ed(+rxz^kVV9~iLIP50v@24;leljrpkvU)`d^9YM<4lcm!i`E#d1`4(1<>-~1gTQ-txWI)_zk7N&sgAMDwgeOWR3HA;5t<TZ56|K}_pi~T^eeE)JKUt=`5O}d(ySbEr~aEW_LndmQ(_(c6oL?o)R11P0%N^F*+7#uznE;{mtN2+VCU$?OWzxU>GG<El(-L7CL98r|2O3p>pD+bz5rJmS4vCJP(@sn|j<}SKpUe<lwl<nQcmiV9zzx{eEdPauC4%4f={2nz==5Rm}>orryWy-a&P#_S}0b6Q1vI0wtDRi~YXJ2*WAsw>HV8kTk%B?G%rEpMQH=+GGcK6X>uh!Vbt#*(6GWCrWh?j8%nHsu`3ma*9&`aN+HA@sbPa>(5NThYnaqEBGlQ=CnAuQpk0(cVbi?q;$QfMSH5_x)s=G~+RjgMaybz4qrcr{fis%&YDxg_yfCI(U)i)1v{G3L3pPOJ~>VGivCJ6t@=0<gYEuVM-_Ug4Fk25Vr(m)|h~CCCIj1g4W8zy_HYnFgghk?8UC6^$y`{N25`@8A(<+y4b9f}kCeMh2fuIoclEF}XmPCr~?I3tm2={k-hJXWTV;qxz-1!xq>#mTWS3>celB9sA{72$uxH+wYm&IRRqPKbNEbMbxwDQGST3e-1js{@?y#@uq+3ZS1$!4Td;+&4$?hpCUk-tpbQJg>8a!J7k>oU#-y5YM+P_HnH+@4(W#&{vMAEj}YWJ+4kp!a9@vKNt*152=}r8n4I-T-4@#X#DP<l$8t@tp!d=g4L2|VV-w?6Rz#&s>in`kTe22a^SeL}aNUk$m`4NurrzU4=xQ=K9FaUG5m%%+W)e4<yQpLir4FN<fyBg45;3(^HEBrFW@XMbZ!(Ae;bU+i!`Ef7VvcY;w+O%j#kZ?Q8=NaOz}PcFOR}7kePflh9E5FL{PS;YmXGLYPZNXl1qy?vezjA7_2PHqGYhcc7WnI$3-Vr-cccWF-x_}v@Vr3QkWWPyJw9<$TIAhVn*A?vfhGV8^Gz)4V@p+wFt*CN6k}w~92u^_iWt8%fNzX^H?2SXB|$Gw#MB>SQ9o~vx>|Od?FlzafTBSyL%?zH8(W%oIa$%hxecFhm$k^2fMPMyR&x8XNGHJ_Z;8n1&9HC~pr?8zqK{tp&;cAGlX@}{xZ8_SFZkPY4PM8cw|m|!hrL!2+J@l3wTJif`L`@>f<~kvJ)G(%xI4NlUt+MM%{tvAU_?Ei8NJ@%{AOlK$qb1WejLWZXLG~E!yU^YX7El3GA1~~38~CH7%xDX!(G=C^{tOAQ{5sVLI>&!f&*7yG3wE-jcn^LY7>;&yq#Uyh}7dhn37D}Kcj^xZmTY3LqUXV0HGwzZ#5pc|0#;`{>IG1UjXbOd!K1Z|MVO_IIb{pIM_i~yBwVLuf}VG2h2MT(GxFk4w1qh2(`^K7CIvDo`jGJwAa%|(~m#&jsg2???eKmgLKfuAdRI^aFjZBO0$Th80@r00TR3lrvwf!kF<)GdI7lF0;m@${*R_k;<Pm@e6<AtAS(`^V{#y8e7JD5HeBnA`?a!K>nJ)+a3lEwF5pob^4(^>u{Bi{ZU+fKh{1+VwC^EKSb$#^;gWlJ+EW`59?^{{4}+`;O)XwP#HiOXKPUXA391amPzSlSV!1dFeg2;Y81v(YBT_vr<|+b|P?Hk*5<&O5w$lcWbyVNB#5p&rzpVfM;(&S>NXWr>#>N02;T2?-yPvJFP2KGIcBYis8ie<k&H?Q605+p|G$51O0hnbL5=ks88fDa)bX_KYJM3m=BB)oZAD#QZAzuN&07`IaWp{6u+a(1xe*qxDL2LkP0BQiR5=z@9FUF*kPOuH*Zf_&J=^`ivx3(C1O)BJd@_|~!>Etm{MI2Fl+_?`2>&WRY^$e2Eo)Y*=cBIBGfi^BbJ$?6-HcsW9j;qL63?XrktuS)9jjbo0*`xgM%~4yL;CWc^3_CB(HxMTt-`BFRxEWVPkVnh8uxz~*Vgw_-P6~LUarYJ|f|_q}*Rc{DG+v<4)B&kH_;^keD&`zsBUPXe>6lb8b5Tz?5sFdF$>;l9g(Tq9ytMX<ex^}h5`B$-)^F*2!%*g|Ao$vnYb8^H=loRD%=&AM;rYOuE&hD2y*|+pJ<g1?mbRW%E!vq;znMQtV8Gx&0w5Gn5kqev3TX(U&?AHhw#QSd2x4(^MuJ;{(puD~8=bd-_+}HvjOR2FD>bjmebl7#yPXuv3uWZ?oMXlHMX=)mFr2ebT1OEuitE;oJwjIuZN?vm(F4V_uTe8HGit<TUtIIIOdtD^%I=-o(guc=hS9p$k1_!(#@@Cv1qGZph(0`iw%;yoQ?tK)YQNTU5)U_@6>!ZcU3uyJ*>kFrQxlQjOKFR>sB}BG96<qN000aO2!+G~+GseK0l<*n2jt+&mW+}_mcSJXMAi@m3;+gz00bnU0JaRwlgzjIX_t2^wU@|!VQzNCR1)R`;pXU8r4yIQck@@B(e(2<d?;uFG2YuHGBevGOdQd4SUa^qtcOK*|3`~uC%<&uzLZN6D=y*-l`1a@>1)ekLbdP#>GJjo5Qqb7H~5|&E|i+~oGH;Dgtz}G+dWx-r<%cbgzkq~p!6T{a&RZUg=K+p1j@7AoV<2Y%}cUUzQ0uHbbKJgH9|?m{7dp&<)u9~&8Ri59@hvhSkYeBZ%lW4t^>96s&3B<h34CYi&!=yyjBBoz00<jdZ&Xl;cR8dH+zWkDngrJW-#GN^#O;SYy@HD)CY<1PXfDg4S4@WkTHK`OUAxMtr^J$X`uX=7Sbe`mxI^y?ReW`7?b$!5LF{_G^sN8W9<<bW!udfX`mQlR+57!9)t@q-bq&dh0NZYEskR(5SfLJKqj+kMix}M%)Oo@CJ3ihFsdEs%nB(SA;KY2V=FKcssTw|f0@Kwkd=Zgu=SEgL-WLjY{Gm65m}+=5@6AAu#t`aFkrQVNt*AKOCZ-?cO|4P2sc#2glZHPZo&h_R+VKHOBwI7iRrW^s@4ErLK%w4Dv_3tuNcg?wM&|Gd<byKbRz$1CTxHeLe(0)z9-OmhjUYW;PzbrUl`GXuL}-XJ&%BiF8yX?q!QE}HhP0q(a{gfYGYKt@ch<v*|Qfetkv`L;md|%>&^LSy3mhjvMYUgO9A%5z8k6sSmjX98&i1m2eurXklQWLJ--zu^d|gb|4JKhLvZEhw~kxdw{sqx@xM&g^pTpt3gmh5=&v6;>k4uLj)3vyoH+6@Oa;w#l=5g5?YATsmEQ8y4QerCN2>BzlmCf#I2>%ot`#FC%J+%-U`4EG$glejJ#ynI!1Tkf3@sEZVedSDkccBdzY#CJKFzC(TkKV`34XZ&{3qh>11+ClcHK+o$-Y)bY7R}+sIEmF?jxjy#yu8gjgs-UL9)^nR=XfDRgHEz$-l!4P9)^XFXgG%HCZJh<<=}AT|_cKc7a=_)(|}8vQ1=m;kDur!kOi+itXtWZ0BV5t&(`5Qc4<qe6l2tq4~?&@zn&2U&S{nqT}&?U9JWbJ63@SH#QvYkfQ6GwQWF%H{h(yJ|efC|8kF-rpS_w%D#dY13#S=3<DM-$;I}61s(?xWuOD>^imuPR;qtZf5qokPr-n-I(}K0|AD}+0B<R*40jU)CMEKT{j-Jj>n|?5Y6lL3K|u=edcDSG?0JLc9@MOVK(seLU)W^~+AcYe58|p{GP4mNiWQsCC6!~C4CJswWx=uFVxWNWOU^|_SiU5gy0%=kfHstBMOnkQ8vAezjDbP&rf#LGEvqil3!DO-Lj7_4YI8oVK~RvxjM<k!7Z6QZ7kvOJo0WPsQEnzN5E>zq-0g8c>G)OTzH7L$Xwn@R1S{wG0(GEPz^Do~v-FQvpzs&ba~orSpitKJ3a{M8E@ov1eHH~UyiUDnzH3g{yBIjAB4p(s`hdes=Y1`a&@|Gdct=h|=`8Hfs&B``rjy_kA<4%4k2|W%KT4}NWDM-GChpO8Ls$TGP3fvx9G>}|SI!|G#(|U2)TWO5Re@kL!I{-ui2Z2X6);+1JvB4ukzwyWzJ%Ge;@T@9G`C8x0WW8P!0LAk%K(E%1aR}it;jg_Ua^z6DU?fq&fPEVP|Zrc?qO&u6&azZrl5su$mekZCDzDVv91&>5yV{B#$Llyvz6-dE76pG{Rqr%Xkt=3gTdgphO%&}uicV+WSA|$S1EHf9Tq#f7lYOj#)N$B0mdL}z-83P`m#Mkyp(r;6qh%g{*1Q6lw`dDuHAIDpuou%WpN&;`3TsEU6#1Wo!SednHXx$X66l$3wxwu0<<a}t3d<QFpNoLqQeJE&Ds#ZosDkq*(ajfm=9Rh7+eVz5NRhIr(;$$9m34H%(9{-G^g{4Q$0E`A`b*rPvTHWDMOx0-DB4r)fTH{LN8>I=@iM1{_I!NLz~0Js1VN%#GbEIV=1;gJQ|TT6AI;FAP2=KNjeh7(Xk3AYwu)f%-LdEx@4MXd6xU`oBU4&?a1TO(@}}G^qw!s9JRPssel|W_AJ4dQTPcDtQvfShmD-FrWD$libb%hH~S!cN(-!rOBmZ}ZFULOg;Tna0B`!{9F9CAqv=LgR#1de3MTu!=FweaD5JIaYET2U(2J#6YD@_?ihzS#%1g2mpl!Q;^R<u-t8-v&u^uz|t1O1IU86ul!AMZ;2-ODt4Dg4zENO4Zue%x#_O0^X9<u(C)~d+gZSmp`FcIEbx1D?9w1M2hx`_c&ys^gX-?oPW|I<&;{Dpn?>g_FO@va5Apr+=v{MqS;SY&x^Ck*;qI5lvBgvGTE#_DKU6%{e5JJUd~{C^`=`bXst!3HS4abu|KIWwY&7$`LDGQMjV@yr>(83D*-^1A&AJ8xzj2o*Ix*^oiufwH*uCSl7Ev*O{r+dQ>XRCJZwly#7`@dI?NssPQ*zq@DHo#QgZO4}M}Gu$N^S{^DtAS%7&HqDqxe>XpGR2v22|NNqm3h6Q;=dia&r!kPXPlvdt%FCSTsZJ{aa~dz9=JyL5gwQt<$MWPEsjk!#H@uZfalqRs*Jfkd7UhHk(+H4YABO)*s{=0nPG0e7AUQB4{R@AmFq>=KTN`3b0rrU(kp0ka%O5CbVra7os$A(L>NI(c;a50gwogNN6)_sFkyC+&sT5Mru=uU~a~NPW*m6X$L<Si>Imvao2n(I7EiRt%*hk2g)9=bU-OHq=ltAq=*lfZ<4#^5S&Ci_2Q^cu*1i5gO>CXWVS>+58Q9nWV@yf&iF~bl_WM5(X-eUUxR%<Kq*OnM+i4vn-!FExNs*<~a8`hw5uiNrrA}%(`YQMX|$l{3}wHsdI3K?`{x#DiV5@5mFZy7_4lPY!%uoC_oOGpwvKI+)R$@K4gQ7?-%AO1kX8Jc_pD?9%D3o?e9IPZ&4pr?pY12_LBGGw9PFtK~nP)cGaUgtL7ANbGM%D9%V-$-ow4AV^Iql*~sCpAh%k*!7%&)2LvLsue41@T1Afz~G`4QZbs0N+<7LQ0nTb$tzFIq)xjj2CP!W2s>y%H<6JvtpcXBn$)uuk0~hIf{uN)?4-wI<*sa0MWcZMSeOMaj;O3bNET%3NrEB*Mk#vPNG{`0vU!Hpxxw@&zj7ef*T&EQY9caD{8~kSkQP|C1sXVVV$d5|F*0}rbJ24Wkzip6IAt2XH)wz6*u#?>2Rpm$C*=)t6ZVz8`5^}ucFoZtKIQrh)*YW+C*9=A+)0lO`yx}7$;3EB`AzsUrE@Z$ll<V%pfS$)%UNN)wlUBG$ENq#BiC2V3A*O=4S9GP38+lcF!i@gWaJ{L2mxSTgQ}0A@RG>*+1DjIg7JAV+<P95dP*)jn?-HPk@<YLPcB;u!U6iG1CP8%mY%iIr@MUPT;Tm?RL3o8Y+W(5fUHNg2d1JLusS5aHuBteR0DCEkhfY_K(V1Rg`WM1B~14cSmwsBAcpcQiTUK3x^Pyji7j<hGt9hKa1ya-Z82C_xvLW@<Zl@zk{Wmg7PfQn+b2)>NjJG7$q=^8g;W}VzgYs)`myt8$VLNTWW?<qpEO|LxB&_znTJsZEbJ9S`AbZnME>BfzB4d(>-nG6QR(C{FNXd-kgY#D^7*lkfu;!C}{<In0^$Jfv9q{K3Bs$iC2qn^}`*VF_2U0jQ7tZP?F-}l?y}Bgu19tU<o#4gESie6sdZ3L^}v^!RNs+GQaTbIydYt`X=>3b6U)4hQc?b58A$bTqR8sn9<*>j?7^=hWC%788F1~t~bpYt*7SsXH&t^e{n{!E>f*dU&D~5@Z~t+E^)reG4PyKP1|TcjnwDV{DfZ=mdi)0cdq5&oFR4shE<hsGd_C9(W8FF+7QZj3%)xd`41Lu+_;PxVFW5$UJLw2S_Qk(9>M{O?@{ViDD%f1p8jh$t41Fcn1ZUQ{H6X<y;O#DADeZN+v5DIMuu`>r-_MxMVw4_slx0oEM7>h&@bSE>@5)kOdDue*^*nZ#!0HO)J-NRI`p=BIX9?=*om;^2~>k=aC#sG^v$=ez=1E_yJ2+ic(Qekdlf<mm$T&SJq?t5SZ60o`a%@C^odHHZIHOWpdH}pBHjUNy(#y?9R&T3ty8mMpEABj$cYHn-VYMwnJGz-3r>ZwCFUr|vKYO=eO9gX_Ye%m*D*2e6quBk5N7PguMZu^PCAz3O8GXy7?%JLUX)1wp46=InoR#sq9o=B$R?E{_i9daPY(I0kO3N&o%kDm68L;mj4u8Dih4`Oq2e}|DXgg0lL~WzMfEsY?G_?yd@<f$j!iA&UWeF=z;z1&KLj>&;fFk=R`{dH3~ve9^IpLNCz=B~5SR|c&NPA)8C&7+*|kiN5T(%)@2!0jzR}$t+B^7|f+iSKxB<MT^C7(5ODBPlhbC;W5o)-s3opK?pMl<eX+YN5nb?@IS869{j~pbitpz+sFM$5<w|T;Bl|kVY6yKcSUeC2#KIIcsjnvQo*?fNv`14N6Ryk%P`1A=;c=h97lfyqB%cuttC|geMo>~zW%)HoduZu;Crui+X;lj)3;t|ojH|-wqI<qI{H_G%f;^0W4C+~PWu(V&!G2`Ri<kC^ORRlzsj~%8~K=7@qggT3LO^?s3z^-N*!T&*q6S?531HG`8&2|+q!h_Aq)kp}Va0cy<W1w3SjWw&R@_2JzOIAM>XwL6-)#1t`yp!ifv>Z!j_eF$Cz`{DCyLW^ae5hRo*}j!%Oy<oC2&z4m9$IG?d{~0L3#kdVXahMB-%$2tr?TAV2Z0xh^s@ql+P8)o%#%Z+{g4pE-efEup>KLp4y)Wp8oq9)(ZUuJvjidUrXpU<i5KAuD@wFxt8>$b^RQb^!kl7-a?kT4kkaY)fKA$_Ho@aXJ@A(FLl{`=T@hy}2u3Jo8>r<LeKo&TLez!hh9izJVW~7BXiUcNpUuo?SJK$qX~-Ld=!yBALASEK14Qv;8?IihrK5#99qmVeTQOI0ytM1#0Zb?^Kj}-*(|KJ$q^251ZY*O3S*h@-_>@slVkIu}xGsXi@eC5L1*s;6Wc3m&d8nwrAcb^$sObxFE`yj+Tk?_L1m7WGHstY=!=D^FZB9KFr4C6tnJN{OT+5(buVC8VJ|3kGGcJ^HG}_HO5<Cax**d^p=B@sMXPm*i!Ul#c*5=p9T99qxKMR6HSc+)kN;%Cp{tHWipUTK(Umi@)KfqAto<V=6t^LGClvu118sH%jm<suwjZ#o?+Xc{(pd0sn+tJu~C-^NBv*jLR#=d7tQAgPY<1Rfvr{I$1I@mD`kDyrG=}EI}rl3MYih0C~*FJU_b7AOpMyu+DyrH(RiMHNy;WG=JKNYJsQpNa1pEzRJUl}+T=@sJ>kyh5NK4Gw~LqH?#1g!jMGYF9GLl`U^X*B}rxmBD*VR<o#6)w1n?c#!_W91MM{Jf{lE|H_cqbg>5<g=({s8e{Qm-4*Ud=@?Hc`0pFa)X8hbQ6lpszS8!%hpn}6=(g?O7HEP{-<)T{3K?1R5j|=05$uZo#@hz#3{Gr6(p>wRl}6cjpZuEXe=+K1hFKJ_&S2iO^_}r`LgYbfB$szm^N!rk-g9iyDO1M0-qt<x-w6(0g$9Y$B2<rPg}O6yzAjlgM<q$y<nbE46-1`i*hLxG!3ncOVt$F2tv$!svD%jop|?fEAAZw2*Oe70RML2FT_D@bO759ks%cuv`d>+?v^V%{I!SwM?V|kU<9UH!ij@D{Oxtb^iri<ols5ggLQVpx+Ihz38h9r{_|Obl1c{8U_^)$q0sWSj#)wU?^eKeW^Nsks%8pcfo4Z@388R9La=8KY?pnAu<HP19}ufOFm0x7>mfxLTAwz=KkVt&Dx+)Od9@&&=e?HGV~?3nX5GBErGM0h*OrtgL4@`jO|M|MGW%<97Ye1zwJ-6LTXxrP-BS0&1oT2C-`a|)GL6yJnIlS4oZPczG3X@V%l3hsG{yviw{sqw8X<GD7vxz_aa%Ke5T#zrhC@JY^^%cn|A{x?M8<Yy{dmF@^bNOn-xF_W6cPIDon2Cw`>6Lj281j18;=}%4d5r~t{pf|d&u=6QS+R1nHdFT%2c7?6p%8Q1!}})Pzd@F(*J+U2cRFbDjBD?DXLa^NFEsIk;i`o)s?pQk8aYl#*Oe6q;aq5a0(-0Z5)PU=_T`2%s5OFwNVwyfz@R4f|c4o$H5boki*P#QVVVV=YT{YGo-8))70<;nW5nNK<L@PmQ2N6mG~)oHc3@j8*FLm)WklF8g6uupfVv&qG7oW+!gWzK1eY<RD_4tGeg2L$E5nDU67K7wT8GPySLr0gTyHqdW4&uAhaOr)Hw<PPRguisR%Q4qB9JBEzvT=Oh=gSqBI5W2f2>!)pJ<?s*M5fV@!<Z;RG!VvIvg!2CMa2&c%=<uhX9ex|Cs)?E=0(U_~6k6OW3~2SOLhd=H!~x0`aQGYm_Z#ZI6#A92+h^DOP#;PEfN`kssAh=%TqzQ2`Q{oEgi$v^VW2)q>SR8E-@D~!@LcsJiFKnWVJEt|79rocmaZs^*m!?{ZTgb_82<3H5scM(iaVrD{p4a^5?tlr)FG%Nj&x7|9d1zxHd(Pp$gCatAu^;YyU=#J7&VeGZ8x_2)DNii%iET{$0039vt(j6B|iY^T)hlliyOc6|L(o6;Z7NZfu`-^N|=ww7Kc9(!=Hk7m!dwYqa;EYo#%5ZZrg>RvDx+k%UcOBCOQqV|zPKot4rA74!FklDO?7qRxZxR%>+Q6qSX;buu#=|<$4IDT++?ysT!L9l`s&F<;3xzD%VAv2FC91DI#skp?tI7$#9lX4m5X0-o%9&zsb~1Nadv{NIT9Rvw2XL;-Pwpm2Kh)+UDbCOz%ES}5<jy_ad#(ilH-eESO{f<r(0|bED4#Uo9T;Vgx1@{>k0t2q9Mxn5TgVx$&TypN9O#cD7j)pAIos6hG&~0~dXit!NYD7#OK|xE#xA7*ai>f!VE_tjEX5JyPgmoIIP=70j?x%W=vt&2EVo4VWZ^O>VOIe_Ke-09ib<6Eip}M%LQ_L92?Amb*F>0*l-{OnMYW|-!s#B^mXX?03&trb*%O#vv3ZpcQN4<)nE8j15)>q!hs34F2wsZ53M=B3E0gSbQV#4RVt^PeO07B2({-&#y(Rk~1ZD0J>sQzd9T<UEkW@JWFO+{FbWag+`(GGGe-EJxJWaZy;KQtBDZCIM2efwyXTmvAmGD4p{@*XSQs6Wxy)E4zn5}wGlMBt>j2>s4LErytv}UfjB`|_??>kAGV29#|V~T?0vXa6H(&`wBR92D>?ETpT^N(ppg+W$7M&*Je|F}XH*MV%bxl4DTwJ2T2yTc?X#P5FXid4xS;W5_u>nJIUk|UR?>VszftC|UFB%$~7$))Drp%fQZ2kv7(qVksPEn6Mw<8|))SNw!ZkuHzm=#mg2L6!;5=qrxpze_)qCY{R*l7#?V8+x^6Xb}071DjOsa1Wfx3IR?Yf&{6g{|f^Ab#%R(0Ie3TFdrO~TcpOY=$jC*^iiBOYndZ<5DA@pRU7=whooe9@N-0$f(PE$wwXuAPDb8$4{BD<Df)2(1P#n#&0rOsW9A(RBvdf_U}W+grWwn;ixj5S%?OX@I)p6MisPN!lwHn`uQ<ar;peT)oIAd|h1Ins&UrbAz-2wM0Dpzj=+7OU@w!Hen2nZV)4F6|GxCf5;nkhYf1F|xT(Ie7fNWuoI9#hGC^#A&v6NKz>b^zZE!zhAB{>nuhNBm6!fanx%siVG8`%6gnvv{RMwmQB0;8L0vL;<@a4i(3tTBycd|$hCI@HyHUQ;B_RVGJH(GEHu!Ug>7w0R_Ts*$4aURf&HamPYNbt2z|yg?Ppc9nj1T7rdKQFHhA_NQG|i_hkXz)hu&fnJD81z5ZjtOvjN0w?c&uN=MPW5Gcb9R!U6SycxVf?I1?+_EQE8ft+*p(Jy);1(l)1FsAt7Ib>DwH^3t0o^&UNzju-kV{YK=LP*y6J)_H>oQP{8^|L~Mo~sDgfgLCRMCIS)XzKAaQTAZd4oZ3<e}$*%{HWE$0F3(Gj^qTQMBdb3ug=z&9M95bQgq<dXi1_Dj2&}DU;+qe;Xa!M@!%@^m@a4#{An_oVO#?->@}t;{LbDm!XHlOO}oTSnBw2fAOp4qXF7;7y?Ue5$ASN8oP0y?Q&)v3NGG?I`SyJZ3_RxRg}$Z*A&w_uTELp*zAYb_*jNXAx@deaMs8pa-n=#JurPeqT=1+yD_HHu5iB|D4&%okiCPwW%)N2>_KA`_tUl?&R7PwN8V#+xE%T@3j26Zy}snr4a*Duvpno{NtynrjPLPr<wUkKKV2ZW%j>j(XZ{Gz%?TvJQw79Ph^eEBJP_Xw8Po~Ga}&=q`cCXvktTN4ejV<<jDKO_ZZX8xG236S#{Ks>ckBvt=p`4@vT?3N#0yQ!h}$A}63bqCL*%PpA~#Gkw`@=osNqXx{o4Q1E)H#=uHqX2Hg8m~#E>eXXi3r->>((YNpVmfb?hr|)3>ad!ODP_74KW8U7!}>Z7zn3UM=&kh49E_%IJ}xEuChD(xllaLguR~kwulM$1<_Ird!BKw%IHe2{Kz3AVPS+O9MZ2KdeO^p(wz}ufA`vKI<Q<2O1DKR2bOSGwLvkl4L$cs{6~gZ${M%W(yx~T-(vjld+AQE{q&NE0f76lpR5TiOCZr$h7L4>cMiNiQDJ5B<dY7#;e+;ta#HR)m!^=x`L7A%90eXLu^aGr+;1~VzF&|bmZX{Z!Z%`!TmEB3O(W*EsF$PJHCG|&pX%Z!1aYUX|~l5HrkuXW5TWM!ml#YyBRGjJ<JUxJ}Q^nWX+LpVA$dfvgtg8wg&h(`B)=oAT6hFDkd8%y)NS*pvr-?nsSlIHvDvU&qqB_-jq{`TAM^YQ}P&+o_+JmvPqvUP>yQW?z^<X<-M=SxLVb;pYD?pGlsxG2@HSZcTY*z=H{2ps~%ZAW;ZG2opkF`bR!}*T)BToGobWJO&2!nO-YC2nY>%ckR+8OT|dXi5BemIX-KnfUDGfNhJ_y^o8_Xj4eM-1N_~d$Xy>$dl+wj<mxk5?T?7Mky4)LVWYkMu>rg7Ie}T%g@8T??52P~mFyBSKhJ0oA@29&5l<~-oc)%+&yeuVC;NO)Bpc+x2uUU&2j)aXy#m3oMfu<1n6G&(E9cgAmRe*0J9-VV6OJGq{j%UaO=q*`RP)E>pdYD9woORp~Eg8-l#7JDSR><4hWNoCHvrg2lqYIH`V3Xbu%jiK@R*qz7>^2y0GLmf1W>Y3PYT9MqdCDMw&A~WmS8YY`AxZLO_3xoteFc87yoK#ooH}UzeZ+bx{m@^47p1IKOXe(20J6?6Bw$$w@P??G+5H8NE&uI6X)(Jh!cRrElqsc@N@#}{oerXv0}zTsgGlw}?rpNwl*b4nxw06-EU?N!txhBg#zexkYQMX^ZQSUKyj^j0-LpU@u7S$s3kI3}ksxSnfQTRRWx53*%PgHAiv%ZkuT1zc#M_ywwXLqcOfaVB#(dj1WZvUp)E8kZ;m3kQ?o_fV)mnOux(faMHBaxht|oHsd^R`xeA_PmRAm?J{U)E@_F^ZGUMp|zf`J8thp574HjM#N5CjMX!e9~wQJBezjO7DDfK-^qa7Gj52#Jh{h)9xxB+D4|$9cjG;g`Wk)w!!U1<Y^XFq-HZJ~03Q0ttC-{$mtSr6d*x{XFHJAyMj_MQgNn%t8-m!`6IU?ESi6;*g#et=;R}>;e11iwl&pkuVH^Z^fG_VDzn4IZ>a3;6g%52VQm4{uN`dwtk6r_rY(1t|0YbJh*-^$~r0Dk5E2=chA~>Z61o*_G+SqOB<wkQ_MvQp^y>e;+ay+bYuPQ;7^KV9yNeDsS)AQGHGhWv$hSc$%%|8r|Oa@An~QKSZyjghBa2rIT2ktn;rVFNc;fNca`)GL=;O~ECnWXziJX(8rXg4uXmk{Er9NTAaG&zMYUh&mETEREx|Dp7|AfA9roSSK_WnUpXxb*LuPV2CS!>!Eu@ywvq=E`3&V`icqrBpp~|MP@l+3CUs3Bl(Ob-~hPuXR<nx5F{(9Kq8j4f_mjht103}SoX?IDtiDj|SFj<1Tx#NZP^8b2BTPaPIAMC2Ex`~<rO982zDAcW@Z#mmB808vK>_cE0fUU{L9N{sz5_}L-R;Jp2nDa0pun#MciGqgHcT;LF3CaSYWU0a(37=@cXxizb)-0r@Qf!SuUR-*}lg%PdY{1xVcH01Nv!ABRIS3u}H*X>P?)4HgfflS9xOGIw%s(#Eb@m7-ZbG&OR}Uao(F@><rvZHRzyW-NcX^fFx{A?{4vff;jn?$Tegw>fX?e@AYBD}!KG;PovL2Md?NE{AuXwhx+RA2aD4DtCr&e@AK&($SYos&-59(D>8Q;FadewX`A9h4uD$&v2v{zz5^O2~lS2lPfB*_Stq#?{ozc3)X7vHbePnbks=d6~B64%aZpjcuRRf`|vhRewG2n|Rj^6!5`hi8HPz!W{H6(AfWJJ>&+?<ScN@1UV8q4=@R*6*9!Ed)!F{e2;`-q<AXW?oTcEb-*gl(A)_h7^IIS~Or4)wrhuh|1S^F<Fp94{K+PK4TWbzCV(bkR$R_x|Xa#CfKZRy5fC&I3_7Gi%r+D2DvT0#FFqdtvYY_s|bsO7n>n2Lx$1>N#~6*6{=iwuS-rvxjQ&=5>>s<j=~nm+RJeG5a5W*f=~aUn$$%xj1aCnEY3s7@8pFdh61(|L<*@BMq5n;eAdz-L~bn3R?smQxKtrVu}H8$iM^9{ZBo0tq-yD^t8o$$W}}0JpPt(g@js&G6>4vfVzqr3u-Q0h)#vkeLWQ6+#Fxw+(o|dGKmS92ut|RtnCQ5VAyy}8j~hrgM80`;1xd%Ui(($Vj(f8|t6L{T7$dXTAVxHp2C=SRAeLh-#Az_+loTcZj_Vtd-V*bs)Z^Rx|F3fn!e@34gY&FmbU0iGuM~t0Vs(FZBmDCf+0~q=B>D)@Q!I5w#-(+Fv!L>%xDe)xWWw_J0uKm5-_h!)c6GjC5!xTEjqUN!P9^*ewjhQeo%!EpF;cAgGvN!m%-v6miG6{y@gwG;cZ#iD(H>{s8zwRF=OsBnvn!KO-+t%HN-wU#?B77qvk)eRbs~_B)?u+X4+oF>z8_P<6yi%bg{{r2AE?fE1WHQ{%BA}2)&l;UobE!WvSQ%)%y|=J95zS2A&klUP!OKme_{0lwnqGtgQlT5Y^?FwRcy-IebCR}ZX(0-yvS9I7~o+s*qT4%cG>5eNrUu3V0EPjvH8AIWfQZlI{x$ll_=QgxZ1Z!F`NJ(Q;vlqjkD}JC8g!aO0xG(CRoCqMped;a|)Xt8%zY`r2wv4md3Msx`=nseF4rebzQWZ+sb{?F+<QKg+2dv<a13YohzcF<|CZKnwf7i@Ine9`LTX2$?=1LZWoH$cA$;*ZsL#n*?XQZalm1?o*t&o@{?LPr*y~$U+TgKPfbQ<H&2DF%R*my2$`&6MlYz|P^)KSR0|wTt{?>#mny0cK~KTzR=GB!eRC82CA?w-l^<2MSJLWj0K`hHb&V|O8J2^fOUphzV4hV06pI^pgSPr27*@|}Gklu(_P`PTg6ukDjmJEOh}X!D7xmUrhX9@rAkfq-R&g0+0nL_J=*sYk8DnWhnk)a2dV0%X6&w1W|0qvox7Y&aXi3LKC~<zaTJ%(%QORv7NvS(=l5{l?vbcGXg|VBZr&xlY0&RMPoN&tpx`FNTLV9t9PXI;ca&AtGhnO)K1A8y`O*sJYtzC$KIpJCODw|M!P}IysgMO=F(Bh)4zl)!$llHc;3ok_Qf#Jmwifmm+WxQbpZ6XaTJarG9{US9k-M<M_j5-By3l|f5Pa;k5eV6^JYvkkf;xmR!mU=jb)=8MGnPf)3P4R{j=+Zqh0>5b3+?`)Uk!O9vWUlt*5OPOJ*5aJ2gY2yZEdqk~NFDZsDhr@UukzZ!A6wjOJfT%6EMXnn_yTdIL5BMz)SSD%hm3jgu4IWM)3-5zTZH=tnZYxnsOvU&v4UF6hwx1a%njAMg1SkHs+#-?QmN=*Do4{+5$C3sX4IZ?pk(NdS(+p5HZFZ>rAAc=kz#%OgX|pCCkZy_(=z`HJCcxzkigQ?fu%UWRTC)23=r0!lhs~yw4fX<B#C})WEgfNPnOJI%L69uH`{02qVIlH@E0BcDa(4o%f&|4TMx<;^x(D7OtL%$ErPpDkpWqV+sG0mD!z?&!{Z^ac0T_+oQ)=F7_yh%xNHFgN@u@=&baSX?~7r><u(r^#e|mEH%9>7Bgb6pf``Jdw1Q-@{`d5Mb%>6#Y9p9>3-RLYlO+jkjsBD}k>TL=C&HAk;|5w1PF^`j9*y-HhvHqu;#WDbjwfV-!JDHXFtvmm+?h5u6EI5TiU$w~8&nA*Fk;F^BZDB1&f#HN5QFtlNvkr7w`f((B?AXw;3s^aN;7Zi2#_OS^<BJpGKMj4F#p$<QjpfHc5@`pYrnvD;w$oiZP6DTI1804rr1F(;0uSG!WsB#Z&1|l%h}7f5|f;-ha=UI+nw5p0NuYS6G+s_1A4)PBSzqIxH&M)FvA=z8&yI33?d>6+1>51B!C*`XzO>e4|_3N2iL(gc)&;d;Pu4p<}j+c4u0iMGRc(LgpxGs4+R)wj2`2KH3Aa?7XmEblEsNKqOy@h0r;yO>dlSCm&!3(?Ap&|vqt3+AKhiMj2b)XM^3a98pS$qxg6jAmhv@=s0k*$BMG%djv$6GzPOM*{<tv;g(oD-xC`?<`b;?XShgik1X+{9wTl)ns}wadqS$siB=3<t5Q)e0<rzJFl*L+J9`AFUj=X42iZeGH3&~497fY8dqHjdZjbA-eG9L|ugj_m77Vk|g|C*f1nbKb#xQ<2V?Q*o?XsD)5YR*VIy7~FMO*0gPvm%hGs>-1Wt;U0Hzc<C$5fRBMc)==I^L*NgRFIHN>cOZ!UAA_Ynj<2!BH55YpVs4fp|<_VvYFSm8(TV*_l!77%?`6pnmOmAqN{3^r%m0HJm}OYjn_tr37Z#{st?%J2X~L7)1*8vRn$qD=w0@rg(k+c*swG$E-3VSzL{dOp+2q&WWuPlZJ+l(DUU0WsUH!YX2reh;*4xlL^(;CIxRl9r)iqYix!coQKPA*T=LN>P06R^Gl0p&vztzEBb-i?l8}&e*9cc<N+O(-$(ip_R7Z8r6O+h=VC#cSO4g;vmp)Ac!ZF58j>B+Lh@|5}F!uA=d`f(mdur^B61y&=?B0#K&ik=TNEC=hWwZ-iQtWJ!%&A&3*Fu^p7;HFGdL<!D8b~O((1BFK6upmvu1rSLj6Mqx6V=3=c!Uz8E^GlJnV@thlF3ZraGD4cn-UNh2%vo6l*6~fObCC1IEbZ!nH2$iU^q~H0|e4BWmW;g{%D%y&CLwr<Fru34}~~*-^ebZJLlv6{ykk*+&Gjxh+v0?4|*>S6nuP)+pjVH-B)%rImI}3FN{2KKCqk{?lp?{ei`!SvXCHMQCbp{?Qu?1<uTN5Xu#&ZqS(af>>3JflWMm9?roFXbJa<sXB61rSi6TuQBf-0y(8q;9C}x>E6xKwnqB_~m|igLdX(KuDPUKwOBtEanZB1PC#E-1ufH|SRLlQZ$KESGn7mn|W9;4WNq*OE-J-T~9V_dchScGk=6jTNWjyD%1n|)Eq;e%m7o}}2eAoe4vtrh^Xq4RTgRFAfbMXu7E|Ukd*0)el_<2W9w_ln(FdmAv6N6T}NrVCtqCqP%s4!iX7$gZ4<)w*6iidmWLSxf2!)e*E_x@DE7SR*BmZ{`~WA>kr{dl8A>PzUo9yJ)2#|ni4wLu3RuE}vVSv=iUS1J^J(<L!&&R~Qu+sf20Or%MM<B|q<huj`W3%SmtRUWNldD4<HocDWYJQOEm0<oEz#)AYmB2gi3>NL%1f>b+E1<?_o>oiX%4+)ht5;flwp;SMeq+Qo_QAk6u)9#eJ`H}n(dUw;JbBWzq=&x_Nv6b?H&-6h^ah1hjyX7g$i44YELatf$KgrDUjHo>J{pqBB%`(K2Rimh$r!)PwsY=3lRU=-<8FI&2wNsBmc@Esnn3<O`qeY5l6q{42w#iyaUhdYXX)G$Ts8po-RFHuuVo{eVvY$nd;#h>xXtu2<AFO1Q7+WRpHOg0>$kQc>5s{|Mc{07Ap)^tl5ff=XG@*^AnH89~s!*azKAj3oM@qQ}kT&H*)3i_|MUp06+GXejS*IzIrnwmZh7`KEF-X!DtM40td5}?FaASOU+tmGmc~F<qu41L5Z!Xr9#U|SL{$CjEXas<1j*O&`9NnW|60-}+SW<F*z!42~n#*GG&x^%66`yy#q7xOP3R5&C5~>NGvZW%u4=y2`3KW&bj86{)G9ez3q8GYY`JU%Vngu>E8=qySFB{<u-9IjGy}kJF*JI0b+g`_h4rQ-P$P2Y&>+)+!SuOQzv#SsrBsLmmA*l8B4JENLffhb<f53fysX@*d+xPe04K<6<yky?6rGz1!G8`z=ncjVdLLa=gOjhdiW^1Ar#_hP-<1~nb7gN7qqhf0GS2QY^pLA_o{{1~`Uc5CbVujH-!EtRA>q#@IZ^Qa!tozo6fhsrkxDWb@!#7PjY1GCvrR^tKcDu>dSTsQeFtk7HT|sO3sIM7J-P$az5|TfJlH`5K;U>Gaql|E0#)@p{lGH4uZQB$+MneYC1PA=omP@xiDJ0o&+cgAc{bktBQSbjx+VTG@+}$Q`D|Z`IDu?l2d*!k6>mTL9uC}wN0Uj6E$cGOH98lr7KwdXH>M~)%BLioQAQ2oOJovI}!z_!7_4+FZ({+*6JwPN7`{BD(SE<qdDzRsbUrEHEr{bw#yI5Zln;n0@tXJv19$pr!gtEM2SEun}?Fh||*CG|REKEs}f&tAblL6t;p&=r~#)!-U7al^+t7*6a*=U)z5TrFO-=#V`!;Kw#)0$%*WeD8-#yRpv6E#})zMF4sl2T}JG$7DaV1q#PE>+!V2L=M#;jtkCevB|eP>4f>hKP$$hNDD>yTS>(yOo(k_Ojq<l!ht<(wvYB<Hp1HOYy;Um<|3of!Ww94zO!Ct4L*IgzL1=31$80+!%?z+;TMoIo9kLY-P~g2tf@ILk|Bnd_aQSpCE<k?Ew}&Bq+eR0nZQ{i>oJaSqbr@#P+iob%GH};Qy;x(f|TUG58i<Ds&K}6=UQT+6LV~1aItO6*6dF3BP++vgDV=!sMUHm(Lj{Gprv%ml3Yqmn1x<g`CCx#iYbAKpem!!hn!oVpk!T355XLK0N|#0(9KThweiovPjUpO)t;uDk`0!h{5=fyQ%5DdfT=b+qZ4oE?i3P*vpwqv*>g>7p<d{Gfhx3erj}#?);G9`URPidcQ)UE~XEaP_s7URayU(h3jsXoM><~Bnc#5tD)(lLnz~`#IBjq89m0V&q0f;v?Sj`QMh5-R@vre5&29~Yh+>bdtAj~)oy*2aoi?kf-t-Z>9i0NT*l;7Ri&!isN}hq-GD$q0D~|96c{3ph~wdSG#U-FAd>tf;RjJk5QK~3c8FMt$uN|m83iOTpa2XE2nHJnLg_sDHIm4GK?<kyk#EdO2BACXG^#1a?U0pqG#<BpnGhS!1yBBFecH^fY-ceGj?VL_wvb~;`NI1Pygo%$V+e`p^Z2ReEX>mqRh#5_6y3`{b~X?B*s8UqWbsz+z%HH3x-O#00QT|F1?>ak`QI~yP}D`qDd_^_FE&EXXB2GWsPe)F%UsL+YnDS_0Zv=<oSgR6SEqcD61WS`%g+zt1b-NxHo<vq?}x@`J@61%6vqn5#_uSHB_i?h_S)er1C~vB5dlDbE~w9P6rjtXa-GUZtJ*>@3a^XPoY?q=D16b9+htCt+PyFa3~^2CoZG9PZJEE_0==a2Q+4tw<3Me8l=MWeN5nWdG$In%rKhbM31<1_G+9pBc_lBPvu=8zOvcU$qY}g8Z8qyS7Bp7*lv!ygMiUA`QGurSEqqZ)F;yx16<2WvK-|#;I8gs(XZLGjW?zWzc#fsnoFgxrmi!PlG*e)Gj+KfmSG$$OSoArR)?@_N;h4+M8+AvYEDqi>#HU8Hez|0TC{urFZ*foOY-_Kx`yA?$(JqC1kY`9!v|TWeUjd?WpbcSr9=DtB>+^&2D58?-lFhMutQmWwDZ*ctZ@!3j!`T2{n6?vF$kw*UUj%%X^3nL|NJU<%8+HP0LPh{*CpnTon5RGh!$IVRdu{(->brFllJCfk$*+#~L4xz5B|}i)+e$INC<TbxTGLc$GH=`ge?JPPQ{@DG#g|nyB|~L1#`vBY5bwJtMO6_2?gMNQWWFx{&V#8e`XoJ_9596r4Ru$K4P!e^bZBR))6MvO)HmEs4mTCg6!l78#zSLQN8JXsaYF-GN6nDqrr_%n{{uTL+slb{%Yha@f%R$%IG7!F64wieKSaOz*+;YGny^zw<JFm=DP~<WdVux2PL%-+L*_69AJs-~(D#=bX|2~C*kC${fkQC#0LllIt9BtJ4w;rdKmmCGLIE9zsnDPk_MqCl#O|J6#$;|%y$fm+o51O`9|S#P22smMSxn{Wfr~m-;scjNwHh-y`B9AM>;Vqr6rb-u2Q@V->0q35`=-h)0c6++%*OR4!af#-dW_?%lJOWBLV(~hZWY5C!5dsRCKwa5Pwz*oZqiQ^&)H1Sx7ZJ=I1P|MX2J<0XXT-$0QKpTle~@A1q>0AaFoDECq|ZeHeZursB$H+yU?12EI5wE1Ukxw=)@O}Ols0Xn7IN^mzY<3kyrCKqX<}AY`2sg<x*}t?OiRJ`I}t1TFr%?Un^PaR7b^>Fvi{)Sb44gNzf>iJSfXrY=hn~YSx_<Ivy)WD$x}`NL7b|1~)-b^s6fvwsE%3ySp4~k+&}k$%(b;TK@+B8ZKyG!3{mhih(9%ys;wSgR%jF*_g9Yo1s{(8O&QLAb12Gwya5_h?fgc08-1)aodtzjx87PFkr?53fTLm<UDZKnnJUn79Ow4XbGvwmF7l84^5EKDV`Kpxhga9K6d`qfRq94iZSIf!Oix8Pxd0EsO@bQdNnX><nFSr1a8Ken+iK{;H^vmF0+VC7si~Ux`wQtl-NF-uN7$Mb%Rx>w4T+P@U{KH`d^u6>c7s?y9D{{*+0($pmg};z>Iwecw>kpbyr%OpeM`368i{Tt~HiRdOx;82gP~CWtz+}@wjH3b!PQ2bzlnypnz+4;RcDdTDeKyrEd_OVdq^&rIJ)3DH7AfYC+IEG^D(@T9V;N+o@Nam}n<mf{d<srEyg}AvXEGY^mi}>&py>Mo6ZyhI`R$D9C)b%vOSgBGktTF=Q*V1>xp_eXRg_<#r_IB}T9Zq24_#p@#|{?T}*lc=wMw>|lxCsqcZnD2T235=lR{?CPjyZ3|{*J($>6bAQa>Lt_sW=>b?M3OiyR#f+6%=87oQ;~UKJW#*j*%x~}sHLEYMx~!HheVClxgk#dsNQ#`%$}tI#*P2m50=es}9ENEoJCab5Fod=-R^l>?nov&ifpP+*pAZN<XnPOz2zgCY9+K}3qkqoK8WbB_OJESLy~m0a_S4O3GAu=C={z0oo0!_8nVXCP{hhuMogYz_<3_ptPpK<xli~SoR<R>ox7k+XU7l%Kyo0T>Zpsr`D16NH{*2_Lb*q^lL{d<T{Eb-;VVb#4d;`YLM9UCI+(}wf%S^WYQN*KYpa4N9J<a5K9+W^I+V0CtK$}@=E6#g0k@}e!G!VMs+^&F<o~dGe!>kF#)QeN&pcQB8k}td2js!@i3f=OD8YtsOY&G>@kzR!8ypm9WHGrHxp5KJ|EpiHFFAE5xDJ7MmDZ!J*Op7N28;&aH5YSb8$9iHZD^l}@a7c@}y9O<gmDDFNL@PPyK2||No>+>{d!QGRJhp3*vCZp#$lf=jG|_Z_$zatztM1qUSnm;`k*whhGSF4ge)j?uTFAMV(kuxven3Ae-%tyenT-|xF;krPqQ5P+iSEyg>me%;*;XY}3n9=PLdOhU5~w`0=XzxO3&0=JBWy<kg{bsa+UX~20lMUnCP=A#)FtGZopqQ<SfC6oobAy}ALv?+)lP@x6m!he_vBGf+~D_$Ja{D!akR}(9;1Cq-WsAi8y_*upe?G<Ca!|ylM{jP8kjoHK~g55Q#yJ+Sev(>cJexrT*cfULpEh4)`_H3`eW`gfq0Yv<(Uu#?8~M`3Aigk(|?bdRd4+0XlU|0Mke)GKo{NbqD5B=c2*Yy)AY8TRS&td8qe_zWo8kDI(p$`W^81#?gniIybP<sn1RNSeOW*pbBDu%ujXd7%|OunZSvuKeh0KJY{9oZ#9z<Tg7Woz{&Wvf_4p{mh$7%P-F1Q$1Kg=GAWdM^iXJn4Oy<G=uVp9$(|)Y<0BNjfJ7NRX9<J9Im<a)5K@6Al6K<2sKL&aGsT9^4@mMLJ5T{nQA`yPT!hh^2Z55?7fj-Mh1chVEAd{92#AQUBBaM>V{p~?Za%K(MtK&Cv46VOUeQD7#Gv1^YX=8y`rgkqVUl@yq6PXPF;#XbZzT(o`BPbOS4PtoG);(O-x%iSs==^fu7(p0?8uUT(q-fj9Cus%ck@@kUSR69Hd?DyJxR?fnXu(xaHlxy+Jw(kEpwU?qBGs5d*=6GMN6wU!E<N{cT)%sr2*$>h%*o9fd0WX)W*iBc2B#^90;MEbN-TK@By!>B^$-HU7|M}*02CC1L}e;qa+}%vd`%hyNOG$;<pwCz*q(+`-;$#%V(%VT5_DdS<>MP}M}D-J%{dSV3$Cy%)8Y#MI1iW9Beu)PI2404YnlX@!H+wzDAIEaIq>+6M1vxe3h9U>fO>iOo~^V7Y~40%aUXoW_9CGhlA`n-;%iT3(M~l;efvUK^cFZmW8Dp>(RVzbt-R6lpr1BxwaWc)Gp@XHzXdp0NM2T5H#8oc$4^Al`{U?ci$o=2B^`i9$7hV>!k)@VFx^sy0jtH5MRLQr6NQrt#1_d_AuLKg+hR}(xf&TLT+)EYIg;gMLwEL|wqLLsg#z)Y{h&J|uX@GQ#sNITr1E#iPerVrGOj8CWLAWtRWQz(2P&A(18;CKazO|DI^xCdcnY{iL9dH6(%a28#Y?gvK^fr75F*rOb6!i!rI0nQBWA$TN(77|<cYWyA26{Pu)ZYH*<4){@0)JZK$=g&n5`|=%QS)kA$*qt_7QdNRUCLN_#VS3JN%JeJ`L85>E?&J6i6jKi9ry=L;Gd9CSs!1SVaa|%<~}Tt-@yB0o4BO%{_giIXJ?BJPorBAF97e%i19^jy+uw7xl8Fdu7xsvNc0}8=D|5@j!ioHZjP<ZgNvrG+Vgt_e1U2LkEF(75rFF8*%tNxVS7)r-r%4VA5vJXu)v^f?QqUTp3A=j;Nkz$3MBToX*m>Z#5EnRE^tO*7g3!4qy?<1y;Y?qcLalN31u*zt5lSH#g{)fPl-4xq)l*D+sCx48XzI>Xg*AaSD1WTa!X%yIAQf#|I66QXGg~CuelgO6l_uc_4ui+xHoZw*%N2vbB>`x6#YQp=F)c*Oy$r+EN4`5zZKVL#8|=hNtXv2lI`M82+o-#w<f*yCXUshWdV3pg*V9>O^{}fWpqbRKbyovLUHqHEI7>a_`!j#NKLL9JLy$%Oi~HD_<J%9dMuE68Xd1c09$#daU>~x?jgX;y#L=(>7&57C_`O!Px&g#Tr#Y+LFD=)sSQeRVc^+5hQ7n97FF?ssDB77ouSFn#9MhX{8eIS#^N}9Ch5%jidDg(?q%|B&x)33J+uyylg7`I9t>qdA*YX=&M(|LXX@>90Ut9G~dUJ!VOPhyu3SZYzh6NKrAvZEA+JxVz#%84ueL^uzQQP6{_2j%A#<x-AwFN*6K|DLt_e?*rV~0_NJZi^qC;+J1sYCHLr3^#`1%A8@z6|*?v7ZusFv7MPL7#G4xCigA+JQlw|<l-Vij@puwZQu(Cm4hw^2_Fi7!{i<7Wm@!yinDE?x;b0aIuIdD{0_vaPs=5u>LH|LM$H_T>{Y(pCL(l8j)QA_&Yvrq~ip(TH{TnN%zDaCH!CNF6bkXluMKl_~!p*IhGek`dqjSn6QrLJw~264y}9QshTp^_Mj4kh6l$?10|UKmlrV;5YI%sppVBYtOB$qR=J=@c2D-=n33-Z}DY=3BP@5khSfk5V-R-&c`@x9$XMNK??lUIf^|gmMuIh*}n5AIZ)xD8g)ss@BO2)NI9{%R?Msze(1Eo&5ba!VvLwdJt>p_TpjbJ8GD!8Rol}vVdGlY2?;Paj%$P{K)lP_(}{Kp}KtQYm%WjLGjyaiXPnyjgMQ*-_qt`bSf*FDP?X9sMWl*mdKbHpBj{ENXjq-Hu~+<-*oMg5cjd!^wKm5PYRyC!W8uiz9lscw8sTFc~M-_Pza*Gc+5Y>kH>5Sgb5%8q4jtq5?LKp3^XlIUYmfj|FCS7h_~KWOJT}vL3$gHD{ZTzzZ5~-{Iq<ay)3FJpomXME=CU!FZW9#*RfN*)6}P;1cY`<5TL#AN_ww-#A%Ak^1Lyx4>aiaKuN0Pfn%GC40-?+(BrS00eVIK;u<|5|9+<Nx3Pe5Hys$mI>b$T5Ua3lu0I0>Q21A*75gnp?C?{pOBOO6u(Y%Fg)vu{%kK=sLk5$!IJFLiAdgVg_@n6(Z+^Lyo~d5MOiL8LgGj)Y?Lc%8ejI{dCqDg~lt5cxeY9mnLmi(vhr<Yh()sBkg|Gzz7-Nh7C+IDEE`I{sB8i%I#ON<m={NL+&ZY*0hIqd$wwCk@i{xR`&qqI6rxC{ZpF`3=G${Gmj*RFIMQXY+)9~vRMqQusIE_DygwR9_lV$MG3~(Va;?vg~B2?J0)h4HWRY*x480f1@L?*^y%3twj`=E6Q>g_x~(Swk$DD{g6BNfuPp(TZbcszDzToj)x-qIUt##^Nk!`|^NVg64?TXg4!BW)T9oCnYy8kR42n*i8)lcAS6;PLM>!mf(D9?tS!R(C#n3_=<WMHR-KETt!dwQ(K@7WV)m@_`XV@r8~u7xU@UaTGEcvtkNZB$xx^+E7tK!bdH<)VmE00Ee90VAdC>cH;2c^H1}$p?Sp{ew}25>o=EJg*9WrC5i5dWu|E$lpr?7o)Ovc4r!k)i26i@@_FSVhG(ZVN+&H3QL!t)LlTsY(fr=fRG7RER2#1=Ua1wZYm@w;7IGwopH`|+z|#_d4s`%huaUz>i0w~IZ%VhdDgHT%+m7`0huV0lq1Qww->L}r+1ek>-Bj(~?R}2ctSO}4rM3X{ej-JvPKs8tmr68rB5M_Vp;*N1${`sVoMEOOm6tfti-YhQEk@wsou1XC`zm^eu9{{HZ)bNHNc4dxT`FEkFmto!<kar4q8l?y>>E&fwjegw90zNx^KGMPZ$0`<w46e9<AM^F4E$N`zGAh8x>;S_a>ownmW7pxmZ|K9Jy6Idk`wr=#0b%ytMI8q{2mP~p{RjX2>C^%;jQ4CR<!Pg0CnnA6pN>e0@~uFYV8RvgRETt2vx}%z%N!FNR0}u!~6+F-Hp8$-~~#!Z*j;-Q${m_y^jASEq$jMXD;JxA96?Xuj9R_7(I<sHI`0kduJI-j{@*D>>&fEk}Ya4vyB}u`W}?4wN@EsBF{L@gjZvi3$8*a5EJlx0v<IDc;vtceO6XuFGMwn44IBRD7X+-BVkbggZG2$_n+HFU2o+tz-~=ofs>k|r`aYKMBRuNl`uq5K9}1?VB(8qf6(ovjv1i+)3L;7nyac#UdWkSN;&oG^ul#kdVw4GXUCyW>li1%3FB(hRQw4>JY$?<t-WbBufh*nv8ko>@jdl@U1ThIUQO+U!%45YLj<UUbt68k!Flo;N_UGH4`1LSz?krsq$JfRE<pByUoM7}Nt39E!&MhStQGM!Oky_5VLPaY20?*sSP)T6+#ylMiU9a9Ep14OPPS<(hHx>V)tikV)m^FK3`<;tseJCQSpMKmnpf3Q<$Q_QC%m2+ifrTKa)331id-v+A==O){@mZL@UuV#6?`#|;0q=B{-i)T>(RnU&mpvP%tPo&z`(Hm)PzF(2^z@HEZ+Hzy*NTIg3;}s1(|f*_MhjGM7CF&py*ysqj<_Qi5kP_?Yp5%B4Onx!T4;UPS~(CLP5j)WqGDe*UPBJfwR_P325u~gv+`%5Z%mvRVW(r89@vZb9Po24ZXFQ?mIwYA2Y_<Gj<<wWIMXvEhy@LtOA9n)VI^8cb=9)aN3h|9hCh1T#4~4o9AiottzEkG!X+~1|)d%Yh_Us(;&e-fqxKVAJ@<z`s`9IwlZaFHHR3KqF}iV>v9JK>iX$>QLwm683pHQJg|^t(TXq%UgKntf_&q-NI^kwoC+H5SG3cHA?w+rAP730cXyv)R?9viSiC6o;tRrP{e%w8@Y@FSWSE)I_UHd*ChRTX#@&?(HB=AQQ<<>z>@wk6{U?J>U|RkVcH=V5JV*p+&-qiFGhq}sOUB$}p^6}8exWU|IyOmpLJxxSgkAR`5ZsZ1ZjrjSZ8Vf8JZeLG`#kc5xfXds!-K+v960STp(ycFYGDU_BOk>;B$nb!yG0%-r*wYqm@wZVqE(pxOEQ}&XJ4@2l}lvj;^qPUJCh*VnE-Gm?E9%qD10N4v_z4ov&R}FY@4u6T4Bc0xgNtAIIe`CV|mP)(C4^bwYDZirR^utz$ai{DYV)2gB%9zow>N#9t64yWp`D;h3E*ago`G<a@yvB{63alWjxQC1lJ7-*C9#%0WCz<m_DV|2Pj;5yXXZiRSc5RRqM$n4p(P}p;bJK!~ZRXLZRnO4LuDA-GX)pZqsJAb|oc6!f&G1HD~C(<XTr5OT+?It#^_nC8WYHoNzWm&GxwJSXlZGY9HDR2MtS54T;68r9C7Bv0{*^V4q)TgXppA+SG5`QeZr2rFCjiVZ$E%o^F$UWT@^5Wv0#)Q7VKI47Q3gD^>F+0(^dNs5c`_cu49kaSo+Ycuu{Qj3<Vf6Eo#g_PHdpS~sPfL9+E}1o@C@DFW(s1Wm;dAj1TheKq%~+mHr$l%2Os^*zarIF)e;dH9)zfbBavi6#S3Lnz{;NN7=qhbf3IZut56V7vZcQEEX%z~eL;PlrQDCjbwpLx~|!-7)W@*H_sw-tC#qh+4_VaEh4L%<!}J&|WGB#-z0|`3hUQz<fWaf?cK*MgsI0i<j2`M9)s(Q3o3qI{JZhSlH|T)(ehd19#&O1ak&{42ckr{}3Wk#wB+?!ndtY+aTZccFD5SFWBy3=F5lZz`cWOzY*JHla(M$L@=OQ_y_mllbWWYcPi1-IxNHNh&GuVEs5ZT2*bW$qOCXqrpTIrtDwiQ2M9{7Y<dX19nsYSBc_}6tb)gwncTH8nZC+5<P$?Gj2&g&2uD^&T-6HWnQ=!nb><#pH$84i>NfuO!SqN8K`YPEw6xZt0X?5I;DyFH5a^-7zefF6IN{FxgWG1-feL8<2;g_N?Sx0rLL54b2!zoN3d|Uzgn@;()~m6;@f<f2y@a+xT;}LyD|Auq*+NDv0;v%%P;pJD7ieNpz*kR|McO#kVO+6r03U99Terut+JMEbgX^}?s;h@uchyWg>4pqR2bDppvbU{g5F45&Zq;DtxQ2Afi8@BrnL<$7gG5NFs;gmm<c_GFy|7lY6DR}M3vBcJolmGG$BkN#CQOOY-FG)Kt$%-d0W|9`HGv2%8dF-K7aHZc5}Ii|r_c#b4=Mza%*+Ew+l}wS$~nQd1DpCyOt$%`b(9tc@d3oQdV4s4S4Is%CPoP6PttaUD3Tk{`8h#g*a#3+DCf}+Z%9V<`YL%i{J4-E;7s#>la9KP7zt^2!H};_2g?kn7io!iJc*kr46fE>E6A96bUHjr4!W>E0!+aC-jUw)%asKrej(@vg7<a9+nGMlhgAq^`NjS9>^WpocK_5>S`#YePJC`Gq);IGHREI-7qLx?gR>dHb%l}!wUzDu^~(E6{GkU-rG8$3kI|1#WJKC~mdm4vJ)pptimTr;I1BS$b%ldzJ9>5%&B70XdQBtfgtlb~5y^JtSkyk3wIJTV;;pw>-Mc3xT3tT8(nQONT%%4E_GEr?88^DNRsiRx&0521^m3e!wAi%?@@>%lODzaB0csmNa2&fZGCxTpH%;Jspa>WS5%^5VWecbk?Vm)jF4f}|B7ic0z4b|^HKBCjA4b)-fjLxjxkMW$s0+1}<&wf@y8x3Jz;Q8Q0G(U_ih4d{FIw^OXa$xUfGBrStWe}rDOq`hU&H8bA>ZV=1%6#v9B^Cwnb3Wo9-k_m7gg^vz|f6BhP47g%96yJ5x3b9cXWDw$RznrdNF<!M0^IJy6950Up#5PMV1p8OU~*$LT!%6#K}Q3j)lE@!N@e6oX0{QKrDpG5lMISbt%0aS3s8(7ZN0Ti~#zx6@~^?fgd?}ZWIlbR50k;CgQAIzgY3QR~sp#%N-O%L&sLuidiW;-kOgra)az>FvED}?CNT~Rjlk~EyxM7Tgz!4_&xdgg$J~lwIdp28FlcUdgOuS$HG?EBwCe3(hi`)-U^${nVz)A&Q7Qv4h$gFP&G=E`^gU(*dFQZdRFr@>r{F4Wrtl-OLk^08UC;7yzvTT%D>rfE`vOMw7V#wJ=!g%Eav$o+R=^(WgG8Drd))gEjuhj@sNqxr!k+OKBX754qt^OwIKT}8A!^kOTTA2+}{;D*3>8lED5@HmA0LP!$fL&&T62Gw37s<9YH~oq;)k*xeFKpkpVvIuw5Od(;sPpZh{_eECFTg+i3134a4?r#I7)#Hs*;ny!jd+HMGjfgo1d14w!LamS6}r1)c3>(G-|S6+Kfru=zVQSfgtha9E{<Tpryo89yOxR~PbJizi58G+O-!<ynbu<cufsqwpjjysALd7zAM(ZVE_Rc3Iw0PPw34@bS8;{i|o!c%rj{!2K&%jUmZGW?EzNCUzz@`BdidS)o`~_+P}U8G0;h2NAHxf~3#fv8|5*DbV$i<4xEA0<+ch{-9ysX%V9jEhtLE2M{ubMgBC?njeibb;QWPWzg@*3Mc?)IH2Ts!H^%ie-;**GB4UO(-SXVthbnQ?O%2LX<~k=d5<05F`VWYOBCeFz=B)zurL`;g|!=l>x{}W>Mh-(>TS>@QzmBvP2E*C979nR)=M8uC9rbsB}#fgNgQJ%&ER7nd<KMOi1a8(P!rofcKFlO@adeO&2|9gdCEGCu?CT7unn~#BcY=Dm}@86SvR*ko{blXNk>MQjH*j}pgJysvIGgHf+UlFh@=^HH5QQQ4kF}2hLO<)Ruei(goTw=cvbpOEUSd0ho#;9rM3`gL?32z7Z_Ee8|Hjo=CqcrXGdL!Rg*ZD@srYxjijpZ&<WaG30x0n-vH_6a_gW(;cpw=e_)WAmok^fIi=lU(VX@9OiPjga=H3&jHCcZ$}~C8U$$71HWzV(e9PDZBRc?)&7adNTRUwjvnfC^&<$$AaRYCYnj(|6Ahy}sA;*!y&|Ls^8Qh75o~KT^LX85*_6L#jy(T(CS5a|hzqP8AUG0~{RAEBp{<a})?CYx#iLDWsd3!&$vLc?}46wZZ&8?uH#hf#mpT>6;e`7Jwk2UPiG_v;AYAaPvqLkeoYja?%79j$9Bj(&PS0-aI?!X+^>5aBzhG=CIbZ5ww@`L%+nYRWm|A~3gZqONv*ZbRsz@QnMs6}psK3~h@NL{cVxB(KSUrG@q&%UreM%b~!hw)MP0$&YeVs^BVN#E?v>sGj;k|3-b8Bo9g!$Hz2LtRUs|7pa;O>R41Iz^?WjGU}Bg(<S`XzL<f;}LaXAF^}5Zj&snj?^r^PiN`}TBNU1*I3pWpAgEr*2!|Y&|t>(;|i2$hH-);k26R=QjZ?6zbYnx@W`{?YWZE|eo-!QX+#B$@2?4A$wUn2?&uaBmIvJEFb=BgtmlicLL>vC|GZ`*shzG2b9i1IANB~A^0lw=RSHLIEI}!bwm`B;7Iz)2XQ*nD=^L^4Ox5t%M#D6id0A$%5PJO7+KWPM!fq$Q;Uqgh-n3<%t<9|rBdW=O$GXz|+wJ)+7_G;akG-dwbtdZiTWR6)!(V*S1yoK<rl^>I+%F5pP`f^7W~9an7-*QUAR`kJd<Xf8!=I4e(aqFYTxTM$zpf0wknd2n;1-q~puhso33uwhagEDqSO61=WO>;q%v6BU2#lAJxs4cyC!2FX0~YHs2<i}?qT@a-XY0w(8Xc!kYr75|66A2kGR6AcwR7>Ib+ZdAhHOO`B)&eh9e<?*x1f3lDkcdW?#`B<Xsd7sr`8@wrRjhmSB;XYsO;x~D4v7G<EtPqifk~k>YGfPF@18wr_mT4o%&FRIHSuKd!nFY?QozGGkBT-+I~5Jk-Ml~ou^8Oed2(Gh6QFh`bj8H`FtlyDHoRo+me>>(ExmfrNcc18dPu0a`M+yA;HM@Jc3|1m&+3fyt<w9YomU+1TlB#x*VSn>ig2JdETCNP1p~^f4v%bSJlvDH6$zPxt!%MeZ7_?2NFm`pXpE%6B2M;0n39k!?+n}>3$_$8`2}-Q5vPV>NPN*Y%mkRpuY|A*wYzf^Il#{dBVUj5j6v-aKe&q6uTO&Sja2@?;2+s5CM4zE_e3CZMweL$P9LV%C}JjhC#d!-~=dS{j)sO_+bLinW;}2C`1lk8sf^KJfGL(;RiKP?vq==CX3^Z=(?QYXI_(<UIyHd!8N)1(14mh7reUbWsdU)ws2t5nvAwdQ%P0Ca5V>m;AHVNpQ3t3r7S@lS<w-d%|;1uA}z$?_r$0{1ET|;eW{RrEwh-2dT%nhu;zz-Dc-P7EvS9(FB$98Kk?xsTRBjbLw<<{KN3E*1Wy{m+h2E<Cc^29M$(vK28qA(gjjT3E|-8^u9p|qF}q{C5A{xIv@jV&S3>X5)YP-M1|iG)jmT-Uej^P#8WuD^tIWdPvF-~;7Zr(PprkzZw*%VJGon&NZXoHp9qf?0c6R{NGD*i|@gcXYhFVM!P7yccWe0xtV>$_SB6YFbUgREAo;n1Y^*7pQxv;QjbW1$Z*E>r5xmCAds)H<oQ_<=@Wz%av!R|qEw}=Jq5?*kA1-AQa>ncVW)~kWMk!T+1+-d?{GW{%JxU_He#`NOv(CKJ+6jO9{vE>jCW*X+oGtkW!4~rFzhjqUmU4k|f6j?wj9M`c5*a$9bk%~~48N!Cu;*=Vl7WF^UVu#gaP8kkDOmodc^2&Tm3uO&t<RFQAK)1AOP_<O%2&;9(H+}I0ayBU^>&aEc^<KqCtl;t&QWSntm5tge5lz+r9!&*Zut<eq;j`Ct6pCT4A1*A07Oi_>99@2ZzU~V-7K2qSC=-l}^5LZ56WTg%PN|+6aCS)^8zI4YSXuxvjn!=E`N6fyQhc)YX7aEpzswZQM06&@fe51|Xv8346!{a*&il8;KcJ!dBg*Qgq}^myb|>qJ?i`~vK_XXu!ED8|nNk(GR{TkrZPpKl4>pJgslP;W4{0yQ1z7D{aLN3W7~*U~8pfP#;cQkTSDP3u@p4L)CdFzzeg#MPFqq}rZb@wnpQMDotOqR!HO_}Wk*hErwOrc3qAcM-2$c1Mp+D#$eKtMmVyuQhVe2QPxNc~dZ#<gYudC^jSmR48t3V)e)!a*<TI?ltxv}0N+@T4j>}N!ay?LKcC>CH2JKAq!i)FHJL3`ZgmSaRJOGA!fUIQaCCMM@c00I+SgLi3^d(J8X@(pQJz23)>lR;M!KjPn64GE+>&#58h=6ewo5g>CIOT3d4N043|F87uMsSLD0@&b3kixN1qg`()7X+WghdEcPdV6O%D^gG3*HHYe4tWgXEdL(64(<SY2pg{t~aluA8@xIe?2jdZdjc~G$-1|u4^HtoU1n_bTqF6#B>(p$+B$(T&YvKSc3*-n*gY4&>Hr&Zz-@qbix_qlFR8S}dq=L2Z;0CKAAw4p*g?x>?{sG7vvS{ZqxRonCpkZ9G2)k!wdczSpcgc!|AV8r$Zpf)zb<jF1Pb&Dg#Qunle66W~&V|Svc~UFWQF&1HHrWQ_OFd&tlX!~=O1K$`EdT&|<ipQS_WwIajn*S>;wJhuT^Sn)O9@6Bwd*MbZ&Ds<5WS#!#&6Of%RyqBp<g3o%0F}Zc+STo$+xATpWxj}1m{sTo1c|PP4vCOdE!<<dyvs0yBsas7mwK1`7gheY?<Y79PAk!0Dj?%86;RbL;KT8tYIRA&_BH0En#Ywcx9`Z<>*W$$b|9V;21LM0%hG)w{{K|6gz%K)Clk^v7dMFm@+=gao*+j7jPf>VTI3gKyLQzS{{%9AD8}04Vx?<`=}vEHpiY^S~G>|VWeVZ1hKy~QZ=#a#)iDml&Dr$h5e5NO4A_A|5zX%Zun9($nS~2<-H%C)cj%x7#ebgvw8?Kri6zejjI39(7|WV7+_t8pJ_(yuvD}%iD_+HvS<^igfhAUD#{fsvEi2~Q}mycW`7PznYC{K26W==0QVUemYavySKJ(EE}8|Z@zXIuvX{tq0JyLku@Jk`KxW5LFUaskD>nTBqR5d(iG;xBx&=9}QR3O=YTjw$9>CMDs>3GSQaM+Js~%Zc+2OwlrCi3UfVTi+jD^se(W4y)NR$_n0V3x{(uE7-Bn1zqj+nq`hHof!Wgrx+n7nx14U$7(Ziu)yuUw4J?0nFRJYu9|)H23XGLPuTIY8BJXL1BIE46}ei$-K6el(u1CMZ>L1Dt%+JM+E&g*-|T+Sj8v@7#x!1`k_oraq9fF)&zA&Y*>RmVi_n&8(HWoQ18Z%$N9T%^!YNTmen=m+8>-G3-gmpdz;(qfWGX`RZ0P$1iSb{LGR~uoyPkP@!l`PAAFtec?Vi{Bj`fxo4%lhVMi-<T)oH5&2R)nJHzRs9jbU>*??p9M=j@oEFRjsNmrp17)N12qBcqs?}UT>=H^=9)o^TG0XPL;^y(f^nH!n6Ei#Om@rg67s513l7A$ABi{xPA2)Y$tEXBQGpy}B{XlD$v4QYbX@Z!OSQM2a5qr6Q=!pI$SJ5gp<R6pAC+@BQL?C?$u^?Q!WJn*1y8urUqy;>4evBJQ);rdlkH7}q3{Dv>@$bsmtcSnBeDT5E^OsEUE~|o9%+boWFO=}!BNjwIGE<1W<{ZA1R}>8wRDYc@zy|$3JZ*piwc<V0I|LDM3MMT&V`75dCItc%jSB=itV)`RbEIDwF{Wun?c=k$ae!;2syt;;n<%?9d5axAA_jyvLL*LQUX~MdoT!A>MKp@I7dE-yY*5>`sSDlQZm1-CYiBy9h7q+dlBZ;Ncc0Z`%9y+`(GNSPTM)BKu`}A9TNhs6L&za@gRCNPCk!KgXVyQYJdRlC_x%s2as(8M|3SNKX?~6{ouxyv1#a2Gbf!|7v)qt-u7&k2ZHEeWl5lJ!z6Y4T6{4Y+<jgk3&P6VpgFc0B#e^04Hp66aUPB|85mrmY(zcJvY(AQF5yv=cpTdQKIAy0K((}HuF1+g6P!(;8n#QcR%-;AE)&!BHNf`w08>Ss1^KJgM*BeSiV{y7J2r$eGSK;bXnn9uWlJpsFz9b)4XII&oFt-`{r=3sohaGl=`n~EOzs3iKcrK7t<uJhiUa+~DL{)5I4dc?U=t7cV&u+vwWaT2>3^1KT!KCw!s!frBkRDvvQ{?h^2+U@*ZmD8=Y;82Euc}4#7EjpHej7U2ja6@iFfwLo2Gno=vx>w8@9U3XY6e}vsf}iN&Ce+$5%w-hA_*waVB8_a@tyZIkC$58Lm*3P^}(g-UW_qS#cOzzjG;4+^dVkkN_s1!>K_(B3Hl=)wX(?8#WP3?jLX6H`L1M0DqSL%rK%8$s8>&O|0NkjZnv{g4ElotC%x!Q+1>h}P`W|^n~;_E^#C`1H6@5p!9D1aA;Dg*ja43t=rs^sirk)+(>J0LK^<ixi@BZpy^1HCf!3j-E!ecPYu4O(5|LeXyE9sm8KJ@sjoU`Kh`N(5&cl91K)kohIINNo+^c@P{fhf}`L6m7R3{la3{N_~du^Sy)YK~31!E^}+AZY?3^;^4{>eJ)YF+kVZ}kxMzCzrTqAtP-Ko##M<iBB9ESeHrlC4{?n0~hhw5UWmB&*VTo0(C+q+~N8Hy=@#^}-vQ&~OOzavc~FwJSw)c5g8O&Y$W2H|DN;db3rR@b1+dYsZEN;|A)<$&<G-Fk2`9QkPs7B}Y`6EzD^V&elh^97Fv<+9M!E1_Y#(6Uj8%YdddQ7XSee?;dUii1H3vDTNon8}7L>&?AOoKf$Q?Q@j7(Qb;AKTeKL=#{C)fjeTtE-yq|munRqO1T|jD=aJ^%Vk&{icUEPr4d0}_aK@m4+bC-%CAV@n$MZWEjZljVhn;Z!6ckblAxWgSZeRm6HCE03I#q}KR;~BC<w`1Y2i|(0z@_%p8rNU=KZ=qeJ@u356nS`iQqDn83@{uiA@L5(3j*3;^XA#ckO-xKXETX`^M1gy%Vf>;m%J6A&qPD3$qh?L*6C+NDkxASB7tr(<o28C7^G9;mn;~POjm_tFV*$4lLAWG<)m{wYcM{UEN6OH865B^2Cl7;bE$Z<wLtmpg)lSqvJi>uzw-X?vzO?SDAGi8)Yg?ce#$;opr<`f_Eag_)M1D^Act-f>;8mU3Llz|lYKJ%Tv>a5Fshi6e;1C|4f&y#&E^wMnqWo8@LfM1u>iDfN<q3tb$H;lG$LY2FkPX4jnX>oNeIo;I%xt<=vmXWaqDmxCX_yR_`m1oJhUoiZ8zznM~h95bGi|4zL8zCe3;OBk$z(}!6$96Dcqs0V7gfoZNTR?+=TPWJtL$EA~q%Pu~5Ie1>0gSmm?q8>46H14}*W4K>f~lGcGQZ^f*c^-mL8z4%>QON0=s^lM%ZBAXD)Sbd$5mgn7waiacb*Ou=WQ)Gr-fjpPbD+wraw{@QbaxvH&kA+%rD-RaPEHTc20&8aY}x0tn4rYnE8tbdt86kN{8<z8Yo@hY45ieEV%@da0f=o_dNcO4oJ@MZEg5tK>U#S}|0peLGWBBqZfveK2*sWQrC4{JzGh<fm~_75`3SOx%aeL}ubZ>qV8<1m+KK^3t+m-Dh1Yen7f7uBfD50RgS+93aRu%VL8{;EX+r)$ZPJP73pK1*2D<a%<bhW!yAPyaSlYw{{7gr<@@_#6CXvNAmBA%P3tD|N{^glTsu6WpPxgrFvA%{494!BB{DR@O!)lY*n^Bm5o9Nc0Isw&2xfLWhj6AMi?}9QG2u+dAf9dUrraCTKjMHQ9PSr0JAd#?#V79a>NNk3dOI6LJ&d6QCE=3AatF3b!67`LjeZ`M2zsTw5SRLVqL$qA%^@ifx5tR{r8SlX~U+C88?qIt^$3`+ts|MvlzC;f|$f=vzZF^U4fto|jBF3&2{Prhi7uZ#MFIq4rBO`%FyXlsQfh+)|WuBbs=ZKDwxSwkScxSSfla+vXESh|J^hAiP5Gl>C22M|@Esiab}~0n2ezPQ`^XpbxVONI@9O0>elO>QS|;1W+Q8H)3)NtG}%bjq^}XcE~Jvp92+uvi)pa37MLUg*Pc)DDPkr#X?mCHYavMOxv!qe1@w=El(AE2Z5Ei*Y#rSP)X67gaFtB;O$xe$~J96=u1Manq`T@*k{rPTRYr1C1MN}rEWx2gb@+BjAMT|{F)&3n1f5qtGIc(3zJn&E4w@fgy^{NL+JP7GOLOi-c8`Tq)H+fX!<&w8`Xr|_H6MsKe?+gi`WdifU@oS%f@FSiA{}97&Yh==x(W@!hW6XT2?IMud+96oMeB0w14A{GZ-ug+}Rmc_=qzU-+;Rvzc}1zMWgsY=HhoNA|*u7Zlpe^S~a9p6oAm?IeC@ERX2$XGAh%O<O$?PoYR`YyyCz_C!BZ5O7Jc@iW)Tq#l*bM77`Zzg?~Xi-d3N#$o1BkCflFIlGC;}4HX^b3!;bLKf~UdZM$3A3bf_4!L09!td>e~NAeZ5w&d{RN$h&^v(8EeH8dxFn*I!8v3xcYuJ+L+Nr+~(v&Xkzu%O8{nw_ByRowBX-A(W%g%$7oy9_=<$A~@K@D;vDfDqlg2j8!@Jxy`>jQAhd`12spk&6aQaNVR#)`99*xs3ocnng=qKt5@rAD*bk=724jQQos_uQ*3Ro`-_F3+Tu5x=^D}^TFirffSiHZ+LN@5*LDgMQakBoaKC(!sQbY)x9~M`)efkE}YqP<LIq%&7Q^sE&N1(O@m&CBQJ)bx}PdH@HIEz7ee?Q=9KR8<u)6AFvd};fB^zV0T%1UpaC7A&~l3k?MjoGQEvGWI4~X-)5YzMCF$-dU!uFk#<}Y!i9C9e&?3VEJssb(dKCohHT8P+Op{y)87K6QCua?k$jF{tOS%5!v=?w`f?&4cI5wm-+F`LKWCbH}wU$gjZ>nav@4Wq2Jgm@^S8=r4S9}JaS=~w@?Ut&69mlF0!fY02<Ae~#gmCyeeE(yn_06YVCQoR%_v)9n4Bb%LQc=L!8%;C5xok!9GRz8IZ~}T9;oO246Yg+TdJ7IYzUzVm@MqSke_(3%CqtSlHar7p>d8p&Z7zdY;9)6huSjO15HkXv**x3eXgg*DDoI=ji_=A;mI&Ff-T2v*U=u<r+SpdE8%f&z7!65~awDg`>HduxM|FsV4G{QKs6T2*{9F{d24Z(q$>MadIhBoHJHGcVF(OUo(i%t&ih5TMCF*J1?M2A|IB66<E~?A?B2hqp#yJk88VYFbe2VJ!eL7o}2l-(`EhwSi2fLzht0c3}Jo1i0ru^HJc_SOWS)_>0MJW|N+@dbMAt^ImuTW3}xXjipmadm27o7A)lQn+YzDnC2cX!UMK^N?!+(0oS;<pSzV=VfVD}EWGoJUN;sZbQwL$>FG@^Z>7(Smaom%6ona{~2n6ZaA-43ZrpUQlAgQ4^wQ+XWjRx6UL|eq?)u_*l^r?iOId#5l7(DSKg|)-?7`85KeA=Y7+>HyL((9w(M){>m)ztt1LIIYkYmuV`|D6UdaFT@Yd~C-nc@Q@N>iTm6v`hsBf6NAxH9EibEycT6ba0Ye&q{WGthp)k^{0J}ZOaRa1}Dj*wtxyo!4Z=-g=O3m9DsmJOnPZ{=!Log3VMU0uV#j8bPD&gWneZ&z0=qSs0GC&AL3S*^JqY3VGn*gI3;hf+oPNn>}r(#e|TxoOlsFTaXM=&2|9<~25YoipzVR~cqY#+@N9$q)ah?Al0tP6A@-8%sWFb*}~>8$b4-5tD>XdF?p4N;QJ&oamq&QA8sD~1dn<xXh5<YL&*{UFXy_PM~+FBH_Ye9;(BVI<+H#<rm#=Q40p@`$_?IL6kT@}PGL|1gwHBa&pW>_*9BHnEHDWw$<UqrXr@O3}^53h!^m%9p@4B15_a0&<;JqX_P92BZb6TQz``xCkKJY%?+Iq+sQf*J(HiO`b4wiEGFI)|DuWCd;dkI^<(2j%1_4X~^e<NcBY~P6uA`rGsP0ZnykX(>I^QjX9I+=i+y=^#kk=dbYlng?~olt*BF<J^y0^nDyv%G3^OxFzc%pc$4Uih~T`nW<`v~8jXzM2PT#<j7{a@o*FiB?xs5vx(Bjgz4XcO6ar&VZT-UlKg7k4_x2*g!I3VhHX)Pui<_T@CR+8z)Tw7tdF3>2lT;jqx>S31?XeY=Dd_)h_iT{e_NXDRRLqFQ=Oi}A|N3AD8K}{n#9fc_M~!mmW(!q*hDkM}Q+AqNkQsm`y-x9EAf{KE0>0S|X6UXpckY*l03Vz>)hY8CE^;14&ernicC_$tWGO*taVIqcN@ThH0eYgMG!xPskPMJk$?wn^;m9d~cavA^Oll)sj0tK_j0Sx-@pxp+*sQEifQXgmQEvfK4~(HauPjSh6oC$qD(&ciAu)pWIN$~>F>AyopHVwWOp)R^ZdK0Dd);V^;U5I_2S3w?f~27{66;8u^LsIVP+9^|XaEJ!uiybM3TZVT^k!bHgo5jg%>jV^mTEpThI_TfX|S#Dm5a~(Tc$_GxMu>J2idRKN1pvIqkjuocw~@o9-KT@5q4ans5C$#GOF(#_#v#>#SZ4CMvj#M;f2uG1QbWBVMmB}e4K;TqnG-b^SDew@_N}nNF-_!@QW0r4O$P4AV!e?6YP3&_elR7zxjAU!tttDEqRE_*Hg<RrWG9I$Vn*dzH`=DKM;c^H`;1G5Mb*sF(n{l^<tBv0^q(a3#^jrtj`gR`BzuCWpE52pTHr248g$Yk5BO-ln`3y7**!F3J>CLzHm86!v(>lbaUpwH}=GH4}Lj@;z4C9lul&HlRmcea^p%AVG?LnCfP(p(%e1Ye^&PcBFlE16yq}%XCi`7WRPcueq_Lka0)Gs*Et$z(sm<il_ISxmT8sIQc5#KXg#X*iNa3(sn`(^b9?3Gogb_S__KwW36{o~06Ti{sc4O1Yw8IC>>6v9v;ZR)B3n`E0{g5e)V=rs)MZz;zmROMpBjWvp94RNR6fH8Fv;=1-6iwE<ESbM&3Z`^$r8T5RU~675;&IK(dGoP`?6SLm!L4UP)%PpgG_HcwwqD;iJ-`H2^H49VBH2i0@T6?K2iW_#68^}qzWVRsH1(>ZJ2t=^lA<KMz1JHeIj@UH%VTHA@Pe<YWa$R4S%wI+5?jnYp!Al0CKms9-HSox_Ck$q!YoaTl$%2reO70>mh1n5(JJBO)(K<P!U&+SXU-N2nA?{am9G=Q-2yt5x^JRk=xT(RYc^m0hU2CjZyf#%`Ye8EkG~xIsVt`uR@411_jY5#u<e|=wJcQk8t%M$GGG=<Od#6@1K{I<(|U{8DQXrB9*1=&_JmWQX=lIxhDY{q!QFd0<}{w8w&GJAP*N@hgs}9)I&lVYwcDoZW7sDE3|&jOY@7!&4D&WcUcWvm{|=uuD~ShS4?ui+Bz_8SZ_*}AiQMQ@`Qjg8HWy@XuxRwp^^3E)9}V8mmUi95TNZw>!_X|grA*IS+=zekGKRuSX5&Gg(2-J_?-e+XL1maM`4tL<9~BlS|GY0%nRfa=cig#<&g7BG-{z&|LYlur)XQo&nWiWTO+CxQ@@7&8_|jl*`VJS=3KPe26C}NhB~@utqp(9ieIY@{YtHl7*)R{5Cu7U>ufK=ZrjX#S&Ws&@6nr&$?ZU_Q_>A$ny(OR=##fdz%+?+b9Wzh`}ckxZXIs`2<AU2SFq#MCU*{l!jA{<^|?Eqx!yrY1J;RsQcsa6t{KGZC(0ED+0803lVM_t4jIj88JtC<zxH5DhBhiYo92P592-Y6^HaKwhdDCEE50-W$9VlY0o(!Qo!&<aP*`I1TT;2og=2K~6^wn(OgmY^w=x5d31PRAC>V%C6Q!nsCz)j06}+TNw{4vZ=J{_4sFqsF2>Lt?P<GzKt`~rNaB?yZ&cdRt0tR@7%$n1@<fR^&8XMI&(MT&7BGRCc%YdOMYc;Y_U|VUXM;hspSP)vc@&jHl4N)Y|Ifb*>xfdv-6)cX-?#)uWOI*tpg^zkC<nVgqqi9<AC3EtP1R9Y+calJ%6XK~KXR1fyK9{;HoY2<2BVR0Os5WAoq0*Ri+Vtj6J`63*3oV(pX7eNTwx8{l!9V4yhI;syN4%{qJEHDzz?4B4<U{7%IB0B=C(2_};sFxmBNElzBtf@a(IvjMwOdp#OdPlGT%N?{Oz-2+3hhj^L~SBm^$~$-KHL;s2LJzBwE3XlMBI!jg!gPNr{Pq27#!1!V$9v(=_>k{dzLZUY;|YskF5GX2<7&H8$Z57WYWJFHamcsF}v3r78s4OWu#G8uqc6rx4@GFPNT*E>Bp-M;XTZxm3X5(H^j*N?Lt!p=DZH88zHpR9uNH1G?U0%7>-F<fN7?}A6dJ2KTj!;olJD1!<8rhM*?$N5=pL;MD&F+j}`n3i|o#F4kDELQ$5TU3Oo^!^HxMq&IMbM6b*{yVTEoPgzlj+vOx5jIUYf{Hl~%O9<$Z9XyAP}WQYYTPzekF19k2nmdG1fJ$zUQr6_!TG1|q$D``nG0^8R~rGFz1W(ej84x?h%&&p`z4S@17K?M_^fI`xB-00f5uLsC8J7!U*@{w?5^`M9*WKj0YZp!<m(eX!~Z0t@v1YKQPuRt1S6FdFCgW}rCIvoD`zN|CvdmUB#E-p6SWtQ~#0PC>dTzz_*kG*sDn=A=~wLuU&pW|XPJ)y(D??PICB{PMBJw%d0u5$)ijreL<6<8o%NzQwpKqxaatBWASaA9bout{2V>g>c+3dhYo8e@Qf^OlXxRRW4?%5mF-;#4hQ`U@P%k&N^&3nSJc(qMf?`VY2R3Y-ceFpX3yXBpq&=);DFLdy>X5s~wg#3IH&30%ZYdbp$yub4VxVqGVTJ0`ZGd2%>OMsO7a=SFxT;_HT5R9y)nywNN6F-mqC3LydXI$?h)n*=$we5d-y`@o$9rH5Eqjks@{99P9|>h7(<==cxeh!1}-3_Fcs%3Vq4gEaB@ac#aH^a91r$*|IBMZt-tN_9QBtuyPXID*eFNoje+r@*#<v6Ew?3skT`2mk|jjO@;^ILRnD9eZ*m8-xEJGpr6^d!^o4Dh8~0#PLH+&#2<>+n1GmnkPVhNUo+RM#$(|4_X5Z`;xvgO;luw?FC8GNAnr*{RDuIDkYm^HP8HXp|~YKg=i!@Y?sQKb5j(>m)NaRVtlwK3ttxN{ExA1<~?McnHC+9XdG6^)D3G6(KQHh=@~+k`6GxW2QuL`Y^H->z_BQl@9eIaJ4)t)*wdB(lf^cchiNl9INTKV7h%dzse;6r_dUF8xpKxDUW6JN(LA>TXv+vnW;}Yp@d`cna8>A-*39-X2}a&f3ZHRCG;lGA@!MD99?jakl_H=S7S7Hs?=fbH8NbL?ASsy=d1Z4VRtL4az>+_2=Zwo-nqnb=!Gp-zA!@g(pS@lGp;ijOS?N#@`Qx(n()vSBkVC7timboIl|drjT54sC5^r&@S+L-27rs2ofyF)=n|Ez+G)fQU01N95;4EQA=;3s*`GmZVUEq;VbN48E@QSQ9W2WTn7lq+5JS5{nX&RNU+RygXH6|&JBYqP2ES|=TZfMVJ$dUVr;X))U86Q0n8mSd_ct$lj;uCZa`NL%KLeX=wvA+C5^@95hXKBD#e?S8);}5lEZu0ko*Q1gx$<rQ}A(c&#dZcAr`S{LCNR=r5^T`+3bgn5W_G*|q869rqP8)*{>Sq(?;qB8!6Y4?wTijtqJfuZC6>VK6hhUr+Gndf4erOaBEoDeTfBtr4l=^fGgLNaYGz_1C_wvZzw_`HK2i6d05vSNF?jyMG=dnJCr9PUrptICKV+;XIBp?{ft$N!kUIU-Tyk`!B_!Jx9KIqd;{;ip?3NV-^o|VJP;=4HL4|M-@jRewwMZPVC7B-|BeQAJ;-t9pyX_6f(?s0NMk4c;a<iDsrLzSZusGw<djs{;7?0P6q*E04<LYAFGUa+MF8fv_?C-3wrA;u*z``BRnxweW~7zsM6&TJ8f+fDOb&Y@s>RTdbHxr(cbw1h#=fvZBVK0XTPm_TMJ8AZYcCm*}6!4+nmY9yfXum_#uqnKcE_7-`uK%bULDGeh4#$R=-<?*TIQN#=cmw3u47ojo7BjIbK-KyN=L5@N9?p+XgXXP<zz~5Vm)Dyt#z~sgy18U<E{t||uM&%+q(}GYgtoFBV;;WRwGWs+QqLME#Dzp%4wPSN>Q1B8vFre<SnaGob9jz9qolj%WNIQn;(jZCN2pvyczU}rJTR%<N&yuYOG0{>MlO!XmB)Bs_@JQp`bAcmsFlClf&NSTz(3}=ufl;}p9h1ag2EtF}g6yY9pgaLm9OvcL%7Ux7Rx68K;nC$4rCHt(S{Q!QVq*?fwh@fG7fu65eO2X|J&j)bOoh<Xos@J=iJnw$a!g-@Z_&3vKTu;e+kQGAJn>?+!9hvMxtLXHO8LS|m!(Q$Bn2j9j2=bWOH|qw$L0b2ZLn(z!{l{wHs3^*=t?Dsqr|&E%b-9i)C2x<6rOMuzKcWpvbYxKkgt$edAoTIU+RYp8aL%+{cSmxvOSw)st-owJTOnR{7DgQq^Ju4qh6q}ngFhc%n%g3|CGzA4F+5cCw4Gw^MQ4GtVJ)1Uid(HfquFF4a!J2O4hMG=Kp*W=^$F5*sz*>r}<r~0jP{Ac#kJc{u51Kb{3Jt0F|rDX`|N5`0RsRjHQjNks&`4vpHrNwicQ->hNK3Bg2{I;Nx5{)Vc4TrV`aC30(B8T7f0NpOyodQWNE3kngqb1+%zFhA>>M;|r8oRQ<65KdZl7CbZzI>Jz$IqjxIv3|taRzns8SXX~)wiS`|SuFtU6>oCt7DK%wf_(dmfC@SeFvw=agK(obDQ<gtkv2wq?<W+=P!^Y3+3lF&BkHn4O(KA^)ovss-#M@iaP2^%(Yy<|rixI)+J$TSj<#$NHeFL1dy3EiCsd8~f>G!fU#ZljTQ=X)lK_qu#tq6#Yldl1@QGQ3xe+UUbz!x*&x5FjAj^JzZS^|7k9{$8r?p!bh@TR0)XigU8XWz7AMMzit%RnA_c_hAOE(O;kiR1C0@Aj3Ep!M-0Ar<l^Z(h+|q`ky(Ul2AWoGkC4t-uCR<x&6v;XTGjG#vd`h$t8Xo{oN^JCGsJ)d|Fap;4nqM{V4-x)Z02_)w(|NF249mGYYQi)m0lqr=7~oZVQ363gNr#R;#8a)GliOrj@IiT&p-30g@yxt@Jwa%6?IGeU**?NWb2(%O+0WG#5}P$EmxGk#c5Uwb%~{6T_(*9>5|!&<B?0fhf2^F`;OQjU);W;2E>cd2k+QTD8LktCCEE&Lz~Iq36ro|&BD8xK&OtC~GAb<tas%l=Nvkv`$7b=9^9n+AP>53<wmHFV(A=*n+&a{6%qq|RZkGY|m4o30viV!-Ff{o0$$WeaGy{3rH!3=eJWs?b7wa^dv}Yc@dC-&_P&hSl8@A>l5ZN0Nqz6^6Ih7ZvmP#hopVh7Xx9#t1+AWA08mPQR%m#$+||^-SZ@(T@Por|EF17{O*LXW_lGw}PDXFwQogHC%dn7@X5-6}%6$az$S-2tmXj*J89;qd!L&GstO6JvbIe<nr(43TIz@wNTUHjyx@o7>wz#1%3|eq21a>RQ>46T;%1VUP=KJ+4BA&8c{@pyc!VQEiA1u<shkSQa56OHvkH$(7yNVg)GGsjGDda*?PmPT{Nn^pq4Y)PsIwGAY16r2e}M8whMt|EjJT%XhmL>BWh?J8OCYWPll?Xjc@bWT?eEuzg)q`8-tcLv6vInp862pF<a+X7G#>6ghwgbpv|{e)MR8Nay&-_23eUrs2}<FjA4BjIHSV^IH=^6Lu1&`A;N6@()@3%5X)!E*mjp=di?vIaSno`4FUy@8wjl7V?i!GSuZi8H&efUp`WZ9vOq+%j}DB>W1IG=zM6+}4Nk}#gW@MrJ$)-FbGb!tj!O{>$^~^Z=w#h2CF>P9W<FlbCr}#M$Bi5bE5VKin2B2?V!Wt=uO=1LocsMgH=A$1p$mhRkb(0=<<Mg32MJT~@sVh1Kt&aygxhEC&SZwCNh$au?hkmp6k~ZGU;GQuT_HzNQ`X{|z#@o+l^EymDzFUW0@&_3Iqt`q$(5eD5S9v4$V1^@1_v%g{2jNmhAt+Oh*%nOhT9D7S=b!mhAogfs)n|WOITfT2xPlkIRh)3K+k_Q_*sAm+%H`Qkx``8XlV$}jvu1f>XsF^*!3E<@h~#U<GWH~1TU=VdNM9yDf!8O{rV1ti6)p9C3#p`kw?5>qwx})1X#yWiR+DX-eu3=V5{u!F^}}xrOj|j0)=s-ndpJ0dmS8cI~L2Ic@N6l6j`xs^mG4FL}zmBdnMXyNMfP}v!?6jVW5ii)>zS4eh;}0Ca|M!$DY$7MGBzY3n_F-!7+&bwp~z~=X(+E`q=*({HXc`+Zcw`Wzk%J(zYM<T>GfR8xQw#H|QW8=7tn!LlGT#{siZa(y{0W;z0_7)WbiDw0vS0XwN`M(Qxl0qzHU;QY$unqyve^ASK{HyIng(PL?X(hOZKem!*&~L@u5Ni$sLDDE;l~!IctlBjP$I(_Arfv9YfH4a|Farw>1lfDbDAj6;80=|aE=qS8?a2q`vqK)S~DVjhekN(L=XzI{jvFlhA+g?s)NepOg0RoE-#W7KWD3RAD9LXlReK-8<=@fT=yX5vnA3eh7IJW`eE>|<gZ7GtvTFLnyKpXnun$xoy3n*X+$SC#Fp^}kc#<sM-eqbr9068US0GIPak!lo)%L4kk5L?3|@)lHT(wBZ_jG5sMg?C%+WyC85_2V9o-?5WDk6x;G-=k}dcZG+T?B?q?|1EC*j)eyzFB~}N0azbwQ4D`6+tqBiH^vFDqgj$-GqWQw(p4cR&Xu&9UK}sT{r<-^~D4MFUbGoZXml4gR@!;qsiSB!n#SoL{E)8SG-CDZlF%9e9B=juENu|p8QpO2Pr#E%bBa}Ajk~W|&fJ2i?1PAoHtKj!@&=T91GpY$VtPfDJxUN%cjHGVS>W-iY!4tkK+m~`0cuF<AXr+M#Y2$}lw}0?j4jh~r6<c4v{L*<q=x{=w)NFk-fOb3Q$%S4k2C*S;>vCG8%tp~TO-0ADSsgzBg(8I~5;jDIh8Hlk%cBl^B3Bj&AXw-|87VLJmIMn6EOeXt-%t96O}!M6XNJ-xi{|V^amtiSXbuXQIo@S35r0y6@s$e2l9q~ePpJ&Yr(tEr5jE2iO)GnK?G71#7mQ_jE7%zu(Av@=uIFIAN>lx+>*O^gq+r;0LKTOjlh**uX?x9}R)$NY-`)=K?`84%{ga}MTqq77myhl@Bx798ZJZGuY*ch!LdlKmWpTM^<0+;W*F`!r4-;4B=0aRc43rD5f0n?NnE+h%jtDx>vedoV`X(eb49&_PJ}=G<TemuwJOTcY()OJ1)48kwsKCo`-k`yJu}01719^fIHe91hwzLHgPOUyg{x!I#Sw$nvFJNZL3)yca+`;_|U?>as{|`bY&8fCC;%LwkcRbjGy|s|`BZtdV1KkC#QwNaVy@$Z#l@6N-1LpYmiTyzJu*lGnx_BX!4M@F{t2cPU{(`b9w<}8nbk5Do(}!F~w&<eo@`?U+vkGpbDP{8>#MJ89_=2JjK`Ywp`YOb!R&xo)C0!<#0}p5b+4A`X7jWTQ7!-`_?YqM5wSjb`*K(UPEUrV6ui$JQlxcu&z_9KA$P>04gM=UbOOO`ZIije+hK-1fGGVEtOuZl<jCI?1BEK`Uw#psW$$wjk0PP8dqEHKiwR{PC`%^gECPPL=a5a;-dr#k&NpTSC&cP<|!3~wCJ-hkLn~}&IkyXn`I1hB_v@bH9^g263(9_i9rZi3DKl+5ZRlV~`ei{5$5V7fq1u4SND>lVq^tKCanr>6Q4`*PVrz#0<jlkIPq#vgu%(fa1chf-4O8x+py~Dy{;9*mU$dRF;4cF}3M4>5ZR6+hU%|Y259v3Vy1oYRWcKI(5V#5ZN#AT`4^hvPwo#0=0!`x^DTgza_^OHd2@Rn%C>dzgTD2})h?kAO&q8<=J<j2DRkKO(-pc>#U&XXrPGc<9aEri5)@fl;R{uFt~!ZkC8U`BFU6F^cDnT%PFm}JBQD|s6+)Pj!oSZYRX3@)XQ;*g0(D<P5ayqI_i%w(8uNmfi*_o=DP77Of{q66%Vs<7y7L^Q89$(J{;HfD7fX~{s6banK`wmC8W9u6xQGQu0;h-#J4(oqIAc76(uo2^CZSGqLjrA1+qTlrUYf^{>r_-B1k)#eNmcvY_$i4mXv36!@d;s)1F*Q4?#_^ktcJ+mm+5`bq6bgMN112AtCAgN?9%FVgkn~6a={P3P#3(*0nfXv$-=mmI<v<+<J=xUmR<M)jXFoICOEss)?fkr;S^wo+<9B_+RY**#$z@}`)98@E5sF)qCx8dQ4sMoWT^Kyb+qJw-qPC`1m9G2Q@>#=9Ide_uVkYw3+q8S;(<X#OOtJj%uu1h+6IklagXJ$_)=E2?=PIo<obGD!6;s)YrLy6NBuN{Qo;ta93ItGi~f3&bFMi%9Nn8BdpV1~u5OZ(Mbmp?}+xnYkGhRlcvV}Z6PgQCFmuBF%Iwa?l(-Iaa9HjvXD>5ene7TF|y(kF3-99H}Ph%vmduMQk&>WE~DLx6ihSIHJ-lui&OMwUgelGOApU$uH)5*0Lm^ixM98H#5a2vHVKbS<n=;pJO>U0%yPGOAm1P$n>w1xtbvnu(dxrT4RVi(>ICjsA(86wA#}&|1Bk(EnQewEJ&M)YgpEYZc(u>v|utYWr0oOuZ_ta;(BNnE-SmzF*V|2(Sdj6u&5bmiogkq(Q(phyZ)AT>sgQKfN@v>j(MN*G~rd+zfpn0HV@q@!Rqbkr3e<oqzP^ad|_D7wtks{R0EgxD!XTM--0BVy7C?HJKcKQLU6e%Q-em;5vGM8*dv4KLtP2E@!(2&XyuiqaSw%=apIv3=>O1_XO8dyEL45-ogy$zsQ!8q?#VaiD>-2Db82D?Bdl%t#H&rn8M+-3%J-XenZJ=IF?fU^Mdq6E??<fTUW5xU|}#AF)i$$$PrZjtYJLpRXMN)i?lNwrYD+eY1-Qw*8~+2!1r&j27bjK<sNckFAyf`?Je*3ZE^gP<cf&0`i&gtKg1e0!^qJu1v78mxvIb>8f`aru$p0PD!!5KCN#l1Pg|CX8qy|<dfkK87Wxf<C~99RoCaH;8<$2!+B$+k@rxh4!I>4L+UjQz-jHNK*K!*{+uutI;fBM1^^P4b0SLiog@@D207j0tq`!EBsUhdWf?#qD`Ux8viA=<z9-po_4-%^m-?Bw^ho`{4kL>KF-BW)#c-@<<r&Cys|9-w>WU6_}rrKR^F$P~umd8e~$em-(dP|J^@U$Ot1|1vpfa@$~N@gOE=vf2AMAW&Bj069e@dD2q8ly(Tlw%fXJTTFQ^NcEPl!I)#O1(FEPru22^dMi~y@1nkc+&Q20Ksz)I5Mw}IoDc}zqrgqo_yPi#P$BlrY|Qs|0>p+c{EaRZ7Cv)aXLi<%U4~|?PZW6^YuuYhX%@u`v~u3fY@|D{KSFHI5+84f^M*l^RK+y620bR9^#ogea_2(<s^R5JNlSsyZFU=Td}X`hkuLUkL4Ax&g7Ug1)r|zS|8-Xq|P9CQVAaPTK#|eCs%^XZ?XibJ4;YSW~eWwYt31#WC6u?%>sHuQ!K&GM}EGDVo<N$9K_;9PVGpm-K{W56p-QnZv1R7)RNl?YS`Feg?1LS70I#20t>bJ4*{DqLwfkC#b5-w%Z4}|(Gq1rUA8W4x%UrrOToi`=>W&7pqz1x1+JH-abDtukv;_Tmredm)<!S!n>e8yr>F;Uc*5eL@|3Ukq1(cU!bB(B`XIVx0(7yKKn#?CfCB2}$p{^oD8%tvC8I#I667DTB9J@H50=dNwfk-onbt|R04)xXBNY<*P$C??o`7Mv$y83sK+tC#4_k)4!W#W%h+qp{oDI4d7$Pu?3;+pI4uF9(O!9tD3>9`XgMcqQ7$(CSm1@#?gkRM|QQ2e%gmaA~E<5Bfi5L|V`w?*Do<ettB%}{XJB0kWr1d#tg`8<xzqs+Fv%C@xXpECUziPfa&a~_@nM#y8<?wB?QtJu#2IEMGIsL=oMBvmAPylqk1ZY*|3neIgmp1U*yrppM!pECVSh(J7o+NlE$`=pwXxpyxo?rbmCRS0Lg~_V%XG`i@oqp9Um{Y^9&O74lCs?Q~;gf!9E`NogmHup0%0V=G<$(8=Nz`KJk{R32-Fdu|i5%BWxsp!ebKatK*kl2OQ_fUDzH80SRVQ>0zbt^p!uX2L&Ls+vS)fS&c_Fd?-1}RZMd>AlJH6WIlPF|l6EtwqR+!TUSHeSnUK9ibk)Iy3&o<Pt$=2H?_%xwfyCnE%$rDS99o|oBO}VBc`cwp?jt{#m0^(Y1QV3LbS-U~;C;bCr8U>kxDS0{{{1G(B58`HAd1%f~L>s(HJy3dtvPyixY;q+qm@TdH<vJS))+&<*iT{Lz09Jyo<N{fV$+x2N-2_m>5w0gQu@KkT?-bCiNnPSi+!IbnHySI$@sSL$b%;SeWFKG^fhEs%&Qm%+uB%y6DrzeiA0WdybC)AkY3mxBz8}$nB!(iHBV5=Kg^*@Mo}pa4s1X0dYSp>0%DIxm)m35)gJZ<<>swB?jqS-yqAqi-wO>>V%<crb{xXl;QYW}@ba&3NN>@1)N|siXugXs%Uk4ivE)G5&N<hMciT?r)?8L*{^?i;poRO4)v65ZVz(s*$!$Xg{rVAbcvXF5JuZMr`l*)dgw4E(l&hZ#NdwsCK|DT7s`wHbQp0INVjx<H$7wtY!lgogM(LXwwxp>1|Kz7wP<E#@|f>A#RoVqGfSPgGb@Xe6i#UOyN{BuD1A^Jlx5Ki?o!GRJK;tmlE(QKk}kFEJ-s2YNx8=Q_AZ@5L|9zH_Du2bt%ch{f>nkz%ZTm2XBc%y?1LgI!L?h_DXsz>(yu1Hzb9KpJ=Jc871?i%i{?<Eu}si^_6e9_-VGsKE_Vw3Jf$O8X76{Uc-rHj~|C<>%BGZ-Cl<<wp$eKiCLS@Bq#aznQ|g=~dEI$wqD-M?K8C{)829Y||1h!OqUd8TUq8I14q_lF?PI>CgnV45EBl@<W#2MYENtI1OXk+>|&MQ2ADaZHAjz9$0~NiW9&*EX@|;`#Z%5h-(KJ6}U+9oq*bY~3cgP4Tm#%VizAjfY-F%IIZtH4Rko-q!rBM<ksn>ojO^UEm*D8%ZxwffuLrkLnce^Y>Lj02^aVcGN`&hUW7T(mTft@T5e?;OLHs*8A=W4IlC{Nw^JX20q}|npKpJ2*-dyN!2&W9%G0MdPPjWSPf`9$8H+Td7vPYzb3;(+xfKjI-%|;E_ZI$%$sM_=8THT=KiG8iMfT{*ESygEaXpp!0hRLcU6G8?TPeLiv+xrv?r-J%f4(nRq|;jAlcN5q^r$@7Y3IE8u(VDHMYDMGmqKF&dY<(_4u|MdjDF%#q~D-UdQeUWFUS|T}J9pcQ=7lc+@1OVF%AvLg@#@m+RNhWdB%S&Gi1d*STQGw<n`z4Cjhq)<NB<WvwR1K*$b2`cf3^^wffGo*iVf*ql#UDQI3*car1955=ux5H_-5XKJ|i-YnlyD@{xa>teoS-bY#IJ!e@%RG8gWvdJo&eVj#TKH_;JE-jT5WJz<bJXU`@Nn#iFK<yh_`u^;wkri<l;Gii*KA7@NQub~+$0^3gPPdHo6JNg#aX%kdYe4ebpSZOm)?Q#$S;XVg=(#%Fp!TzGEHEDf99tGLKT$+uKE`0vjsX<`^zG4ud>cdi$^c|NH|;ORNU=gV*;CdyU%cv$>T0T1Wa@jKj4Rb5ilK$qTzsRbOJk~V8d^=c=#pItbd+>;&4Vs@?^dWKT9R@kvwu)Rd*!b&=dN9ok+M36r`1u6gWac>T~<II(uG)ZK1CDZ;0GEN4iNuL)uc&_<DhdT3|c3uyq-=Gacg4>t;S-_Lv5?{EVn%R5rSQWC`*RIIZAA4+o!{W1`1VIIpa3M&mawmGg*p;+KiCfmxcm%uNb9v(L{-=_F$qj${hlv^lEJ8;BcxHEL6z<W=-W5k!ufjeg?{f-mn>4`BE8)v-MN<rKBtZoGw%y>N1&DKKsWCI=%=06gnRWMzI$T(Vzh$&}{j9G#&ntpJaV$vP?oCO9jQ)<Vf~cZ+xHBFaAt0=oW^t&H|6+4yQK+uQHHL0=4vKc7TjacAZQC_TnQDq&>c|FgosmVx1f)qjyo=!UllDkdY|ohlOh)gLb17XNGRbm(!~V26i0cMs7~;`09Xx{I5G?#Vnw;%_uPUWbxgdfAt^5b2Rh&7N<RkjP66Kf94~_$qqq_>36a%KM0FvJ?P`4qP1d|A$6BYs%O4b!Z3rYvdM1_(=8>XUvd;ORy^KXlwyN1m=z%B>B9hrEm;)tC|>F#^W2rC03>16zm?f^RRI87a)u1H-~M<h{nM9mejnVF6*HZ@Gi9uCo+C0Xx#Vbhzw!_P^{dmB+-FDg^3;xoF`xlfrt|HdR?Cn0q#hQ_qVxhv$h~J;-67T%q!e}_!C4ruZ4vxg8YKMn{T>WL@<tBp-%6tiPBXkWFYUNLcN7i)BqVqE4}T_^yFg(%A6o4ylZd)s)1XWM%sI&haC!ts$m;{VY=FU8k8x=y|1q~Oi^=+h9Am?Ne$Y-LnL0syXT{_DY4xm5d)0c%j1XHeMVIld<U&H-nP?mvT?{BF;!10q_muv_aUn?d2p-IkwSdqdDS39fMaA15cJlQ#=Hw!Vj**dHddBF$AexQj$t!F?;11pciTu_>ke?8h?ruY&^6b7EN%DP(Zgs;W$75^3P?i|pI>HK-AZjfyL@?SKjBXU|^@$AeO;8XVl_rat3&vBvPgqGgRuIp)DfPVzOY#B6c0=G<%JhLV&{leE%W_CNvZ!y3?YD;J<yf^S8`Mx(*uRtt($Chls)pFGBYuTHRe^r|!wNR7SFq3@BuG4-I@AjFSK4Sa#1`>@&r>%Ky74>-hHuOdBu?JoRZ$gN5Wvv!1haTmYS#RpwfXIfrB%}6hLTAI?}~4UQ<@)Lh~?|uY)Weh@F_6i6r_yluF%Ei@#wvp{AHjuE-WxspWn>6)G$|?;%&&|cT>-j(4D+Iy$CMqYuRThqsNtJG+uv~g_jull`nQ9VM!>Oe>m{E&wUPdbv#Dw=agxq-TC^bk{4MEZ6;u@$eqP6^ebaob9;R5Y^6>u2GE?T39J8=Uk?()crBd|xD`oBmPu}cU}uaVBBF?19_3I*ThpjmNTo+5pAu}pN3W1jO-(;pBW?Pn5~_#2{77{+AW$l<IvwYe+TLGQ+gswe1ko{C(L%3nmcaG?GdVLTY4@zM<T@qrcfpU}FhBrq?N~}ARM@!5#S*6y-Bo^jK)`a%PHc|Wm4HXM%XE9ucf?vtg)xYI)ux6wQ$va~qR#jz*8o>fkfGv?=K)HTxYktO!%$}9Tngk&PD*1cy~nw@V!L1t7@JE&KP|BRYC3Un_>8m^5mp2cS@nPl-1LVFdIPJjX6u#8Ib@~*{va6*NP<IavGA<YlrBI-GTNl*XwSKy6dg9#9+=W%{MM?`Xwy`C|87hSqff5{Dq8dk(eHqII9;Em!ek;p$Ui-xnx2B`{L!5&51pYjpmBG!B66zV=G_+C63@}FC2g23*XIsqQ~y!Znw&N+HouDdr^ueTuNF%U@~~u3mu~dXpd}!&AdnoHw-jV9DgPpAc|5zf$Y=mdIh_EMHVFDjTl^T9A~O>~4O~3A2WHE{5HI6wtNk&x7V=xQjxiCp1PgC9!~Qo4r~>I5!9*nU#Zzg}0Lifn-Et-jBkbHuvK!%ZH@-~}+1wwR4iI!kIb2_}!XTlTP^P3U*X8B3Qw1%`y+1$SD-L)cO&u5BBbFgsl<(h(4K7Q@Vs;gTkFI18$Zo_a*WuGSa;PpalYv0a8mk0C%98H_s|$5b*K^DLdEIaH%6nv`mv=8*M(66@6{OH(uMepI#=j1eo+V=m=V-a=v$+xJUii{%7}E-aRaM|L-Gvc4>0L-0`tZMs_B8FP!$r25VLwbnr(>dw494T>DX9EGphs8&Ku7@Ek_rf*jRFim8m4JZZ+Qe2SK}h3_QXJ9zaN*S@m*w1;9b=}Pr^|^Y%(_I_@KNP8$1=KUcDc*qlQW%fJLyF4W@;bZwUYuO1tU`+JNci;`G{e5nvYg8>e6<Qv<?5STASdMp={ka7VB1QM1=@TLgKDS|7^{YYi!mUUE-{Vv~3P)5)8#;3AA$8r%<+>f?K>-3O|}EO`rh8sC5Q_-J11+}ApT*t%5Mxnfjg<;(>z8D5A1KSVaJ-~!kKH^4d3jRjR2S`9*DQHOjD`J5{H(Z9-Cx#Fx>@dzDK(;R0LRt0EW!#msGH)EipszVpoF%`Gm21vxY&$GkfT|YTf9jw8yX0`if067wxi{;A$Lu_~fkkvY=0~7pXFeCgUmWPWTw=k+4%nL9eRd;AsL-kDBA=v4Knx5Se;Gi|^JGprMDo_aV5r0Z)a#3W$N`#gp1DZ&oM*5YOuNtuVZc#ejJUmnFuf@dRz>i{kq}zPMMX*h>8YH=|Zg3aKA`MVO02TCI^s6a@n|$Edio-5_mp{A3Wz=RPP#Mu}2G3FW4%=_m%|9YSa~o+*aDnTPYGCy463Sn<hiVe&D`?65)wr}G6KV$RB8<}EAdbm?(ia8-e1HfV$>lJ9+seoRv?`+$HWWl1^InjSmuj#~-=4b+D>mSwf)Ja8BN=V6*!S!3$Q5=wVTwfWj(5CaJ2*IpI#=O|DUpkYGDr<EUcd-cPO|eDD(jMw?#XxvbzjBWs*xtq=;1BkR<4X>-3e=CNTN?6$tfKXQ)(nvdPpUttAvX14W*FQdv^=np}_Jxa$NJ*Ja{57CsK(;mRrLv`j-aS5aF{4o-`p1;}%{VbS5@%Jpgio#C_@9j$hkAM7qX$U(bz0xa#0m8Q^Lr5owVnCRv{HZfih(xM?*}+O303KS}g_HQcFDIpPdN&b7}2FA#>XoV0E$T9dh2TDYSEp!1yN%u(}q38UoD^xh!x3YVifJ=RW6qp5r71|!jK%<UAyGBv(SlSfHH2MFl&3>W%&F!2#iUE|{xpBAcp^#FoON}xtYY6|J(OCY4;>FC0!Xifu6so<YCKRbUjUT<d!%UJoUFg!ng_U4F`ukmfl%BU!6=u-z6aq>~7wmOB5r+5Df3;^kCz%$jq%m^3M#kmcNs}Lx+K}A3HWP+JI_?e`wD9aztbVLnvhWD~cw3JP#_{kq^DI4%^h{7-;Fq6+8WORI4d-NK^&-wjdse-?7bnyUI=g^I6CY%y50lHSAfjs#A{L?E|O<isid#Ry}{u($fq#j>#MG{p8UAqN_dc$_%c!FX);8i-UN2%Q4_WTmdY>|N%E|2{h+3{nazGhFs{(LziLwZ>2EBg(&jXd}r*7#-z>@&Kjfz7w+rCirK0Dwma*-65TO4f0mz;ZdmCZ%?E;R&?-US1F8D9-N{Uzd1G(b5X@ZE*wQsa&^_5w42hINyb4dbVMb$SkM?&GxebL|>z&Dkg=I1}LF3Rf%PxFCla`7}7DxTTlAyNE{0j^-33ag8#S_BiP`hRWI5~z7HnwO7bkM*awPQ;)hn&@g>8Cy{%$qwPq`3^~vN_)ansZJ)r81W-ffuT|ri`DB6BFwR21^bIMxbd*4Z3y=HQaEl!t{N;ZNQXL3<MoIjlB@w2)HTc6}8<C0NZ_-O-Rk?T8YI0jEIK_iKd%y~6d4>uK?9XQPONM^vg3S$qCkUqps2;CsEiVn*nA{53?nW@9w>9V>qcMnjyvh!rJA7t*xCrirc{s?KpD!uyYPIwsfV)gy6_XEr!9CME-Plx!4Cq!`BEW95WsCMTCem(CRSmsWP50^>fG*FdtK-4u=Y&`(s93+ltlL;)N+Cz&YXKaDPOKEZ~NNgY+gV)RO4|x0N$;NBQcg8#+t7=rC?8q$>UM;MFbRjm>AM|6lBe9W&n!=l*cy<eVC1%+eo0(Wtu$@j&^{-D9xT8?Hq!O8=y@&E|e5b6KLrxf^62{u|?h!+5#5Yv!Gv&k$CSDf>w?%kTRJ{l&pV$M&xuU#ka@guy0gZaJXQbxXs8~|GDp-5^<O48^Ikui9f>Vg~3B5!JIhn$vh85he=WE$6o~iImA7-gM^Ca5k>%hRIx#;W!Z9rv~ID!Thfv5orWxusBb_s|2g==|CI8?qcN=HV&@ph~TpD`mcp{pGwlmdZETB0hE1c2N2v6Db;50JSFA50t!od`KUegJcl8QJIe7G(j1Dw%=U(WKarJIZ70xC|YV8&LaJ<kYpW7$&V**G>~Scw23V{(hbi1BMniK96)=9aT33t!~`yyRc9y*{Lv}^)yn_i$W{B0<HF6f;ls|H9}+#tRb`?dmVOfaQ<@>d^<ctD#GR<F)u0HrCDw>MQI3T1gw0vFGO(KnM~XhpX{q6AA;goMc54$-c7E4Wyjs)6bV|lckSSE1gc6LTi+)RF_4mLmtb>PCo-`J?e7^U&URb+%jIi(;P3>BBqPM+tWemmxLiaz7jS`2D0mZ%C<klnajC^&7><Y;*~uP3l(^c!(#kv5z;&3Ug&9P`8YsIrFdJ}slPB-7junw>$}mx#B7GI0pd@>?6gaDJx0D{it1r0NxnuNs#x)c%zoZ%QOzn%+ie$`O@22c-EKXud(*6&D^@3eTfy0n}hrmQ(LGldTMeUoi4ixZoksFTn{(P*<)~3{^81~E?zVgj5IEP|J)}fb{$@aXOzM^FkR>BJ*#Of3%J2JAe(k>I7RL6F?%cT9&U~<FSEl+kt3rtWQS!1^dAYyRi(tHxs22AF&Q1B6Ku7cu%paTH@BPOVdjfl!Q?{&k~?()CO$bu<8gV87hns!H=bXX)z_*rTb_rybWP<}%#A<x2S-|(_PJ9=VzzI~|sps3m*;}&I@=iDeuS9LW-vwXqW=lm1`-r=3u;uJ|#c`dkXm%{22W7t3WZdE>I*Px)Ibl%A^6x+7|e73m37T=M`PRyR?yM|9)2)WfkwU4gk(wQkv00yG3;xJvHFl>o+z@2VU_;xEQ8gz~h8_h`(HBQY_Kwd=Q$#1lb*J`@?(wVP}EVvG={0xco0EXb|9dhm6&~969LVX$VmQHUHxK=*aY<>ZK`*>wb{8ZxdS5}Ex_2t9g8N_3`AT8by_YPd85@A_a`(lBc<^pYA8hMGm-oFOl#Et!X{1r^9L<oUd67sosSOP3<&A#97<n`HYGuC*-;CbrT?c3!gRELvL$FX&WQ2?{Xk{oD37_79Ej4*>&zYP{R<G(V`KmZ;rL)*)_b86&^0@V5$BPcn|zKOM=DPJRRwH}^2yf;R)V?o-W4V!8;)G&){6No$tEBsl>c?cA6esRFvMHvEZBm*D5uu-JhqBPg`s_E&?zA!OAeMA*w*d!z}0qlJsPcTXF?~uC?f5&er$=c=nh<hNm&o<MCYBOg2aEsn4wtxNl9t#1{1$aV`jya+BeG8iQ!1WKAIb1EFp>K$C`(CM2Ln$0GGOJCYz9^W+5(36gAX3?y2ja8oY`I);R+R~uG{sj@iZzA5D$m62axD&g+pKQY(BftK3%+W_opxjiSrKr&(*;qAqCQy_Soouk-Mg{0S?I1oj2^m_r2Ujyp+2rG_~nyzKBRwfU0f-k4+;qL{Wpm~XjfrXT(~mJH`rms>uC31nROjuf%3~-cwdL0A8Br;`{hKT6ZH5-d!fSYB$9cNYPf%~U5e7hXc^r3g;cVmoblic&kQI-T>r-YDZeCnUg$32p7BH?Oi=O~_UWAjEno!1Uekf>MR~GlsK}6*!F`RU(V2A}70DH3w3S1ly<pee1#vKYcMAJ{DvK^*zys1m?&1sL-<gH;$a7q==6c0AFD&25Qb5+MSh@Yh6;cSM$30zkyagCGa?kcf`5bOSTA@LhMt~bq_B$d<0vQ4zXIz)XcQP(Mol$W#2ns$wC>bPLmc%e#)uHJE5_OaWGISUvcco?UUH5k2+2+y(s|FDLA8Y_J&&z!&xal+X%VRY?4XB3U&^c}}$)P=aQVoXW(Vnj_*g`}g1u{s@O1!_yVc@S}<mk5w(}SyHJ`I3@zZgzJe0X%4iU*P-^$bps59y<NIBouY5ps{(D4b;R#0u?#$mu8Vrb-@6UgMX6{2e&0K2iRI{eC}~EOv(5_1Z;I-bIBBiMwo??ciAFpD~q;1X##Uth<x;cn9kk+iVkkNJY?=G*z_O?l;d^;k=DPs+B8j-t-18v;vaMTQWDV8Rp4<Ad$sg`iFf(Bpw90EoLas_XpKii~An0(?BsSvE;zfg_w3_Ji_*aB~65wp-){sJC<S-tmHA$SfcZ2huJqmRyS-wtP)G+JY6f8Z#Jc85QHhZa)Hb8RHNvEuP)`s^^)@!$z(-6Yug9Xdw-We%Mb9jX?{KH=i=i~v5=uEBu1%80{EctpfW|$89v4m<C9aW<t)hEuxLS|o=>R*SnQ7YIQhS|KUT(<QZyy?&D!*a=~=}6(+XDQ;yx4s=`MD>`7*Kq%&j+l6bYFSOuEFCk?U2gkhjPETt+!7;So^38{$blLz(cx-Aq%)14Wmf=39=!6Ktbis@e<#CqjE;u2vVox^R)g^B16J8o^sX7ZMmQv%bcW?PDiaJ56ynWMJ96E;%%Vzu9hzD!BO;)3E|L5j_{_>f0^fiSj+n$D_b+c${IO4uUtN%n&=|MPL)k)SgWXL^K1#s}<21h>X0YJ}BC<3i`sujeuc$j7_dgcUo3z(0;^8DUo=5r&X1vc)JDzwyrd6bJuVR;X^LvGjK!}yFcaAb!~(Y%c7veH@ESUov<q19*7@D9m_#I)g(>LJGI?Gn)zQv*_i`7+?z2Z_ZxWjVC@eyP!xzg)bosO(w&Zjs#GblM)&D{Z|@Mj{W)ch+!#|I=>0A+spXkbY$gC<tF8}1LjB^VE1UU3lJ-^utF#%go`JCq-FcFU++JDr!kY7ptqGF4Qk+!e{~({(i2R8n2o~NVFM(j8bs3S(VFKOt3Gb>T8u`>56;d_b;#QF4lsq!y9GEj08TPOn*X2q}^IdXC^xd<SkO3M=Obs?LkJAAF&7vj64R}Vd9CCop+9Sde*KN0>I_Mpcu#ZVq@Y@{A%OsObDV1VxNL^LiD=4l8IK}|!0Ji{_5i5}-EIpnGL6My{$Ev>0fjV=-r{SrxOa5fet8MGmd|6zxWiMU6ntNS#`{V24P+o1f|MJ39_3h7=omI%Yi-EfBy`Ff?99EYuVb(3p=#hY75^TO5FHmI78Cmo8R5<~vKy1@7i*$-@16>ScB?=Uxkci4~J|0ipT!<#NNyZ`(N<>5=`HaN)xhya^HY_?3N_Jg3P{tTzv^EDE*naEUwuJ#n?^6Rtl6_9_=A1D%`?j3X!Mri3bUq%aLV}ER0U#HXb^+hnBJ;)f33C*c1f<Lgo{UUNh@~evp1knDXh1QFkr~JqNgx#z2*juhW=$d~OO%LWhm=wh5lJyOc=*ssXo@1og2u)eBS4Wr#$_a>3gcsw6U3qnnXzHvik`HHB&&jhp@T(><gh}jJR$`(nPSGzCn-81nNmkXDKLy+u#8kjC>ja|HK9Z*1|5r<2w+nIYO;}oBSL<pD7ff&Fk#Su(wfEv6AMSd&=5nAU`+B9#4wjDBa|6wJUS55XjsN;L(%D^WFyz(1SDY+MNtJ@mxYAz1qY0Ye0+#x1cFH@ngLHWpL*|4Q`4P1)p^o>-wz+U!?<&}5Vk+n?s;<!Un}H(sLA*`e$=DbHTU<fE5B`-)}3){-`mnuTjjs2x`q6FTOX=RONEtn+HRD_zrgJ3E6?~+esSZ*s`<~`-Jf;B*@!GZAy=%(h%pJoJTOqj1d}KZ5)2jx64Hi>?^bsF-Cnhwc~^5^+dJnVzlY7N-?8Ov&@va`cg))FHW$F*un&z61Pi1994*F>3noRFXW7&>3QY1*0RwW$P!fPj=WePh;v|HP1^#o_X<5vQEDE4f#YxA6LN#7$`E{D6X<~MV?)A0j_`lVCf*0#q8mQdA`_y~;)Az0S_uaiIuTKrL-?-KNv%6RKRJgl4r9TR`#?<S!@LRXHYPY7%yHDZE#;)I0(>(VKVe9to+~n-eQ*-<FU;R1n@>^}b>gqTijxF!D8R!1@GgVg^j6#0vmh1N2Y5K;{?Ry8`uVZKUG?H_yl-l=d00cz<qfh`87MF@70+~1%B}o{Bp&w85ZvS-y1f3si!_q0pw=R~Xzc(S^n*wQ@#cLqyXpjKW(;j)ER+-%nZ+Fo&mX?vU?2&J8`COtwF4?$Pjdon$^%h(Xa_C_YX@J{62xi=(^cI$4&3uiT0}6LQcZe;w#1|lL>d40uw6$KRg2za<Zk<)<jdSaO%ca1#ZdZm%3_k{#y9iOq3`{+(fam`wKa{fMVDqGRL)eB>T>xI|DZ?u$v|^q=gILXv77s0fVdj1h+UijzdFcW~+J_#4blEp?N=|Q*gZ-=Gg6M)(u67?x3`m3Z^p~~#4oA0$rJnKFYWfw1;4KzmdTwOs&7-1orV=g04Mk&2S(nL=3#J1dY~B));ASVW2Fes84n`3BS%($aJx=I84<&&3V{yPECq*h;U>;FtBN}>QC(cs^eVb^O;g2|o!!+-uV;TezOdub}&a7KKi4RwC-PEZr)XN7@DrZy7lpVr>qW}t(h|KZY)RRpl939F@1)SfbuegotXV(EA-=1ORq))N#+^E(#8+Pd?29AdrMh~w9J0alUB>>g>Gzy6ct*5*4s_}Qz6wv7ao(ftYJ@r**iW)GZLjM)Vw-EXRT`b3%5F>B}0jOCw?p7afEkFy!{}JJv^bBFk73iwI5i*&u2vRsnnHh*8<Jl=s5ZAkFy&Zm>jhG+WUEKI3j@$KV+v^EE-VfUpRoceFC?9z_zdK8(2X%;ri_#-PAJ0Zu$!Jj3lKKA<zbCL^tKDN}T%yE@upW>UgYv|rpx83oXi6I6SI*=E<z7OP{xD+*Gt_pg`E21x&~KVjV!XHdOEx!JmcI+rn3#>Ye-LjFfgektBbEoDvBUQ#W+On3gyAz%yX9Ai3DB5tLTvOldQkrmw|;Hg?uczU0wzyD41u)z|AEChJ3}8G`Ez7Hvx4K3lDUrG?6FLcB2|x>_!G`66x?f2{`8MaSKSTsd>e)SA^$Ei7{<mzt5fYp{o|5`Fj5Gq0>%KIk*ehE<1-%D5)dk>@bTvQWvT05syC$(Uiw&+p#NCZaY~uy7$5kw0f(cvK{HX&D%l&LEj2MIbS9BAOOGY}LsKfvIi5h*Q+qS*>1Ee5+UkW#6=ktQIr~_UyM^J^eo+f%3`+HZT%ODEBg+SxY^CPpc?2mwo7vxpL+=a(joNm(I-&ly^m&KgCs~TGZSc7O5v|%rRiStpt;v7|dR1Y|0OO7Dyqj$C$zqv6Q|d*Ty^Lg%dqt7d3>^M^=J9^EGvgeaQD>OU;q+zkAD&jHDUk+{kbTyqNk!L}1_H_0t-5y;+4Arq&MY{jmvea?99J;MH>Dv40a>owN^=wNeurT)xCW3XLO3U5MCH>psP9ObiWMF7(=$H%0Zm8co{95TVju=0)1?VzT}=0M-!!V0!YBS`3w)>6BDTcP051Y8X&;A2{fBr0)W*EbIe`}BCSty?1}m4eSP1?G&oK=vA)it`!D%2;1!C@%o50O*)HsuyM>0>1w-~VmuLyUhtxZdYETzvu8FhBA6UD@nz}uKpdP~NoN?z9kQHTB$q5_Tf-1KbQFXI76c_LqW;<7hPH>Q;vgyl`~-c5OQJ&m{crG2%1e`1@uU{u?Y8?8$y=R(LA<>btXJ1Sp-E*Qm<rOeP!z!#-&h$TOzaIczBGec60rQ`tk><2JUIrTEf?VNe=0~}H*H74QgodFVTfMF_WV4u6PB)h0IF-yQWds&M`qRG+B^t<uz63`J-25|s2eUEV^0DsuNcTBIumV}aHb;JCG=9BR&x!j_y{{(K&<;n;fJLKosUo}*x6QWCqnsU=j2fSLQy4|40HCVaC9pBo;lJpJyoPW6N6CSSMiMEzNgkJb??rWMixYM&7?)hDM)nx&y5hX!`HUg=?|BaD6+UTucg!(a7h*??^ZGf~$=OA?Xrl@qj01%Gd#+WjIDwAl2-#Xo<HdH;nx>zZlQ^u$q=zWRw$4Qlo7ilklQ=pD@BQWtyXx>|D*fg4ul;VR63qPYQh1c1Ud}ItCDyNhHCo!(Wh39V-mfHWjP43nT90g|^s?t>0z%^-XR-}Of8*AR9p>Bl*5Ym%)T<Mk#H22@;A&-HcPYVCWtA<k@iod8FALY(q=rE5#r7f-RW?^%QwW>j6=N)pC<MWAiW|I|*iv{NUq-H6I5}L#XU@m8w<Tix(>*G$CyrZ&IAhS?aWX=-rk;#6r6)LNGwlG0OT-2F{fqa%97||UgfM$5P4BvxJKLKhG(PcJl$ibX}$5W^&Ny(rfLPmtb!ZfxlOnDN0vXUpTAOuRFI*FH7-{p~q*C>(h1yIFs`o2xfB%s$3<UDm%uRc}v%Zir%(r?pK2Ou}8Wp(5ZOJoo~<^6i|#X+Z_DGTT{8`CtnhWvTia>c~$asWD<O&@)H0)yF|Z(kd$blP9pL7R>K3)nsSxV>53lgTQgl$3OsDLpzP?{7%oYni6?7eAX<+6Rgro#qDp4M-aap1CFsEdPm#vzonS_ID_0`|x*geY;g3Qz=TwUMK?#vq|Er@&o)hRu2E7M{J^dlYpMgD0nNJu1poh&(Uau4z?LXO!OnD^_L)Eg5zG42zxhrX&qOT<q=s*bpm@a!Dt_!M<(n$+$}>-#MKp4m}QBi9yR}Y2t2~u4e^?El(Z0+4=N(OSLpSajr67;cgZRiNT9&{c;M!`o0&RF9G58@o?W=<ksV;b<y;cER<@d_ES4$rGsSw{PMO~XLFrJ!T7#SEAcQ6Q*A4eY*U^^*1vglDTG$DVXRV=Ioj`f;GzKkadi{BagmE!I4>&zO?=#AY$Weh#&10U9Y%Tc@7yi5a4F+W#G~&R4cR+*z<8LarNle6bUuB#$0#-1iw_wp+GDG+#7?QbjiJf*b7b4TYNa}Wk!Iko|+Z?FS&``g6^%#pEd{;X_uKx2nL>0A^F`PJYy;8~xrOk$4iyX>p`!d4&xDJbPLx~7dstcC$`ryFW5DEG^Kb;BYUZry4(!I!&{b@tA!Jx?;83J>958RTO4!8s?(i8;jT_9{VysrT*9ICK;CrV7z#D&-&Y^n<5f6uqTp)A#YV-Wg-gLDNC=+@}Bgvs{UuP*4>Z+;5qa!P|31D?Khuu`iQ?HTl%T+b>Gv@-{aKizI&BtIPj=Os+t^(wWIY$hB^#fA+cY)iED$`>-#MRC}UtuOYA2qIln@ky&e(M8edTTroD5Z5aTraW`QT~r^4xc=EKvM0m{#c~sWFp|`RKwl_T;Wzf-HxkxAxTTWZ2@ymMS?MZg>j=EFT)TtR^2SuOJrX9OI<Of3^Q*{53tmDZD|r>ZLi;3l^fsz!&M?p#9=JhP%YSb1=+Okl!hWyZ2$<1FOD-#zMI!gI?8L2y|L|wwCfE6ExKAOVdZU}P7PK+)z(6{f(gS)hB5#oy2vahs82a5wAS4&+D;;tLw<({E=kO@{mYb{|Z2+rzlilxEunaG6CsKH!cLs1kh+fqI>Br{+TKG_fJH#3rBk-J-|JS<eboF^Oxz=$uAb?c9jakB(ESb+_sgf{ZApP1bRbS;-49AHwseU*G*s?Iw$`#W9rpn@tUxD9Wa6ZSFC$6d|!4%~8S&)A(i`O7@_0OZ-7p@k;=abBBcazkZMjSK*e~Pc+gk9fe0JzZ|=VkUh731Z53WsM|j5{?yl+-)HY_R3)r8R^*5vW)in=0$?NYTbbyO(Fbl+~@+C?Slq$S1Zh6hGEbc*+U=Z-tjclEMq{Vv_!tg_&vpluGDRX0hO-w|K(DcccLoQYR+p?ya5n_C{5$_Daale)m;bq82??hgz7aFNyl6bg>;ErOGLfJe!cxgY`)2S^(O-5{Rs`47W7a{@%G=&aB-JQ6qWKqfBkex$$Y%Y*0dfoL6Mf+wt>+43Q6{bxt&3C}~$3!J(NUcY55E#c0Q|)jCeEKV)oim3qrJYFG!gOjEeBHa1|R`@mw2+{BW8k*T_pT=Ls%aaUFAlxdx?5-FacmFDWp?X(1lYXWLyV;72gRnMQkeV$c{q0z}m_$xFyXWXLPCAXu%wulEfw5BO*jd{O(sB!mE!x&<s7jb;CAd!nGJ`+&&1=_8Q;xI~vwp80C`vq%{B|n&>%*cW}X3Z7ihWYpjZ^@w@&m2!#&)kw{OC(J1J-M?i2E{_;Rog{qP>KJvJguTKs;2k)?=n{+Du3$Qku3_iF3R%BVx>wgvvirdx)ZWxlGfvuS9A<28@4=rkTmR+vewvsMJ~!U1)&n8VXw9iUYP&8g8+22sIZjolz=`BiP^1kqgg5OMsO>S($kE*X&qxDkngZkpqEMi^lXwxY;>1dL9O&%(6}!c31i@%)1pO6{~h=yolSd%yg<bUp6FZQn;-w=6qkmjye+VvV!ygXJ415yveha%hvDy&fn3Cpg&jtQ)`VlhuEo#w+%68{`Q#nz4&~Lx2-1W+7{ahHC7+;<m~V%@TxxrTG01iuAlNvSFtKNcw1l)4xr)Jv21rLENk;{3ZgzNSA2XQrJNQns=a<{N899ql*z>}ucb{mCO(P>6OV*|d-Ipq@Z};OYoDMl4BXS?OXMtE4o`)OU4P*4pas~ehNg|!=5KYh$?h&yeL3Y!D+Nvj4FXfJl%2|)oQL@NO1s9y&&4M3kzi6wCB0CsXVN#u>b2QO)FtX<hZB%;oqk95(b-@M-Sc_Q|0}Svbe6;B6R;##?#x1=WL09kFEi%7`K;v+FipMXFLzb;hw+D$iW+XD|Ym)yhYFIOYimE;J-$n~V8T-wt=n*%e^UC>2fr*pu6}Z2x0X}jP7ViE*upkg;(t^pEDnsauNLCFY5XC6PD}3yg5Sx6#Gw1^^jG-o2g~{JjF}WeW2qS^r4gwj>wK{cCqnefSiBUIx;B&|l=MKYaOvX`|Hr#j-%E`7xCEsWZlu-#y{Fx#md#aTtw%VTg|Mt8Leijoei_G{O{?j+bCzD1PoWtRRb&yPuja@9{6pHnycF6*IE4oo-kgyCtLm;8+KtLe|o<h#z&E_<(!+=RT=@>$vX>5j^l1C-8r{9-_g3tlu?11<gAOeS}#;UT9`p%;GHpWWHt-mxbpZEyV&R7#}Fu<NJF#NXP$WRnhliBB@A0>oprNZ9lwu1*ckry2OS^1`nq+TV&o8iYg7CSM>u~_XD4lL-H1Pcg`w)a7w0oG#SwU?-EI}}_fV*%ZbTP(l`bW`VYKY^FK#tu5eua8b790M4!fKW@6U4-5C9ehUXZr&u7?cq2<7;KlePVa6tjVIFr%N!MKHnp%Co|5m^2TCDhHGg<SC9&ZiTTDD<j*3iz#^04>YiG0Xk8thYZFQoZf21-qB{Lv&pIU^yY@GqWFuz~|LF_G{FdJptlHC`L%yAE#D-@LOJ3Ec|(5TZwV_PTdKEY-2q=i%^K8i$UpeFvrhg-gfs+l=v`V>ZhtyR!_Mm?%?N4XJYJC?2N<6>Hnb6CCX)NSc(juXWy6RbEI$jz!$ivek9Tur3ACM6emRRgzr<MU0%?IPm-dB~#jHx3bAEd-p#xibkCn_#aG{7fK5bWhAIYz<g?oCf=wKphD}^|yhXF}5SMFjP>7{^BVg1jS`*$gK~GyM>6ZAM}zlpcjZJuc^^HC8mS-hq3f;ABED9e26Op@*ykXQWtk|m!DLq|5^?cskxVG$!xM(uPN;JYw-jiV@6<SF>@y(v?v(-%Ann@Qc-mEtPt?)tIni=!7qYtt9FF|!*k_U9-Q2zKobLL9^3Wn?qdoh*BuzgvvOq+HLTd48hPL$+oP-KbFxroyH$I$Xv5NLl;g^=;_FcVk-(-Zgp!abPWccE{W|)7wLCd@co>JJ)C3t1*pGubn9w8iMzE>ih<_?L2~J(pOgYynC3$Xp6|88aYB@gMucOduoKWAj>50o!tioMA*T}<GdWGt@5}7n4iMWC%j!#ivlo1x3%{2HD23R%93X2Y7NgM;JtnIcL7Cuhk^n4vw5d}E#)1gw)YAsN(By%E{0i)o53>SN{?tPjBPr<o(6sWcZx-@UvWZ1~k-=qyDwB^`x!lz@YliSAoPImFf$G15SfwCLNMTSXzA?r6;_kmjuBF4z=i<^^kCLw)=rui>WLo&iTj+vz6wq((4E74mxTpKdUd}{j5(Dg)Pl%9D9A+B<`EkJ_Ex)R~7F({A%iozw0qe8?8(OQ6Ex@a1{AVY_nI1(mQaLsB*3aTH-!gZmoc$-01v>6N}R4s!P)E+~<yHV~57ZgNkP*Z{V<1(c%f8FT#q)_htPP2fBdK9b2=wl_sg`D})>bKTwZSmA;3-6WxD*cP1L?q63ql<;tJItL0tc$%0{yfD&htBByVuP`m&GUr_JfxZC--`@uE&Aq>CmD9Ip=6@ez6V{bqyu-<s%{mEXg0ZSPB8;gj`7duaIb~iy9G1N4wAw}VZs4m3=lF4k7I_KM{ka7f?bm2<40T&;5&&z^R_rrd^Hb?2m@2pN_5tVcAi)ap<GnqzUjd*s=aeKw`w=qv<QnoHc_RI2<l7XRtr=e8r;IP9_lH=B&uZXbc>}G*nJG{%CevR^*9z_daLP@FH}UqwXlq~QgQM(E9Z!6&_SHaugxnXp(@;lyV9EzT!y~vOq9h)aObiL9et>#)uH%xPisT|w?Y@DV{{XmsUk|-_H>rpOha~RO3U_R@JrB%D{zuHmI#9O&WsAn&5D<aZ{YHH$I%Ez+U#~y*5nh;Bz!uU2H+ktIvEK)-zKyMzPTs^vWdBM+q<b~>e^CnKI6EszU<Fg1aCMf3<BghgfeZknuom8Y~7JUW{w<bwZYy!HUwK&@#7BQ3Wx%J!-bWq4KTfW;TudrcW@qc0p-t{V6+T#N&fKj4o;lg7d@D%J$y$p>|QlmeQN8T{5FaQYbI0MRU9en8qOkWSJZ7Fe}wX9bG(2r47N8<Mz5p5BP6{PTyb6C{aR8<tqh%>w1*dE)rT_1lb~Ab4zo^SClHG8QQ@xKCC@x$|F(5_Tds-5MWC602^iNerTb}Pg#JR+2ZFO8$(X%f)sZEMaOsE&D^u6~1LVN7%=T&(s71bJDn~Wt>un4aL_F2?b<5+&{9Y$oQ)alouR8cXSvN|3_gi|fh}^iUL?^xWqxLO|&lq7d4nc~WT+Kr1$sL;r@IA`BnVeT)@43|=fHWAUJV9)M@N~i>NNH(hvD=XGr334!>LQR-s#a$rSB_CI1LXnDEb$>oTsjU=Q_6B!M8KdjLQsox#xMpSIS^=Gj<6(>$aHDD5Py2U9yFUkXvYkoM-!07q^vj%uWqENtd!QpP3>1UPdso8v}(pMSPq5boSzI4s+TWqRfT<&KFLv}1Dn1zo17qSI<`+ZDTaqN)Ru*3M`egjLoc<R4M-ZczX^*|XzJ84zHg~36jp@TFtsX;5LKfUKxfd*F2n2~vD$a-ob=^l^eZBdo^h0R#n(W4YB(gYkqc64ILPeJrG-_fc7<6T1Ia)}jGa12mYX+Bs&__ts1ieEbML9miGKhsXOBr*7ceiRV(E9iEF_SWb~+uUGLLjedj0~1bXKn=$WDWnL|hRNyDxwVhI|8h4k!zT2$uct=JW4VwG%*YH>zS(ZEo`5)S)T+8MO+=j`RUWF4sLpF}$?H84bFsj>=;GOcAVh-b7oC+AxB|Dok=Ct6unH76TM2jo0oaQvB!hy(<GF90W%#G->x?$BA3S>7A9V?V?yCI+$XNMGX8=`2xfO`Lgg`h^3ZXE5d)jS02QCYM|!QFxWr`UcselS+yKHmhrxinZ*{nB#AB64o>hqzP^{4LWD)d7OoG73alu=Eou=gFET1H*GmCd6TA<lHduR9V1$Saa2?53NOY}8-&w56HMu=fAR#wbwNf&JdOGIwDR?&nIXZBZTkx|*i3l>jU7nCxlOp?XeIKiuC)P~8`pL$AnzxKgR1{E829N{7CNU68&gl9mNTxq4bJHS16WPU;-*AHgzB$&&Nm4dp5#o$EojNl(YA{~U5SenC6J%vz;GwgbiKeD&(vbT1b5`aP{7$;Exty%Ax;4x;iSfRTu%FCBz29yX@4Ua(B8c3&3?z3Pc8Z-HPMF6ND<EC}MHrE|Y$JF!GZLRLYs88rrD-z|y}VwOw>)h=LU|zWnR+cgkuUy3EVW)IxDZVC9$63VIrT{S+xaHbZv6WNbslMFonWW??+JWR1*>!XdIGI$Oc<Dd|FQ>Sfj1iZt3LX<qAz5A9?I%$%Uu>=%xJGrouvhqy$5nC=V+Oqn=_lG)1OlF^puk~pQO5|1fL0C!xNSHTaSXdcSq@9uu@G<aa|BD;wkJxa2`&@9xKK<cgg+j6q)cgRUpR?>eK60Htl!x6eIl>$2j*;>6=635$wZO1AvsXkjJfBD?|`&&{yL041cJ=?Qo^*njCjnMM<vUKL|KsNN{sl{Dd3OZd<@p4AZK>)mzgS7om+|n_e0v2vyp{&EQ4&8cZOZP5!+HTZo=@V@!e~p(D(lC^HF$Hr492BS=Z+<T|Q{#hC}YI=>h&fr)-13Vn>&Yo(&>YaHD+FeY@>V1Pm*UmsnS3;_Dz&AQOl;e@iK;|~JZ5v>H<HfBOU+_X>@>$%o~S6m1I2tF`iI7WmFj;*`44B;4B30X}sN5y=d$MVk58QHVDIKC>vT#w^Dp%fLv5hTCYZMex2x*hpRQoFAZlgfO#PZA_nkP!SmW=?et9fWHjBUQb?`z#maJ=i=O38YMJ(HQn)S%=r^G4A%$qp$YRwQPISy1Z*fU7r%KshjbZ*G(kyBz|p15o#>1*DuCTl!lrV5t(+a;IWAp=T@1i*_l(r_`Os1MA^}+eO`_=%KKrKM~OZb*&G9)Co*?0E7!EB0Y>t2)AvlMNu&|eW11|t|L7dN-o}KuSOsnXW#E9l`BxJwn?_Wvr|uARs6=?Nl1vS6p%l`EW!a385EaplSFuIoU)j%~BjSbZ3eP)JVDGY)+=Y>P8_w387}ev2*-ubEv=iE#U)-AKS#;s<tgZtaT@+x~*dqc`iE(sr|EyPRB0!~PonP^BjYBL%C{{a_SZMw$PyY9w3^oJ?=bUC#iQ*QTY7e!bifSH<)>UWEBw_em3gOyO(Qo(~%3sA@HSL*MbDr6o49jeX&)&B*jW2h;pY3#n7SFb9Nubqa=O<72`n2ejL}_d{z9|5E1dLm8H_|L6vtX_Q1z1o3@2(lKPLJb-HSIdR867Gw8QG&GST%82ci+SmwE!(K9uz;iKAE|g+}Ypan6`89(Kc`x9k=P<XHQpJ<zouCEXF&Lva3i&#s<P1jeh)*4u%}Y=2f~WE=Y6J2b|P-^d?9r)?5j9V6>>OMj%XWKMWyj<C3TvLj<wpDvA3g%`|?UAGxA19dWHCOx8hKBKD&~jD=GtzG8D~A@JQEj{`?7oV_TFVl!JH8yIx~nDlRsu(fAz<DI>^Ii5xu;n^tX5>tfiaLQ+erN~lP`@WL}xW%!A-t(Wvz3p=boOp$bisMAnb9oMWaDD2Q%qs`<gN05Xf?t~>7e=w@A0NP!5K&dbCdZ~J0^tOs`{y4dd+j#ZD}82898?(TBq|$&Sc*%ifV1l$FsqU%SE7+0)xB4-@k)Y|nTT(PyB%Wp`dV51-O|`*<qAHH^L_`w)u9k8L<|8hTrI0ix&B<fjKfGVPk^%9#%R!L3Z=%64*#lRF%5is_o($6Z`{KTc?1n$t3M^$-$p-SI;loZva0-}dL;xE!of|2I{G>$23Vp0yR4MfI0#CW7RX&LM!Qo3bV6Hf)bgirwTY<7I!VtC3Ya@weUU%<(!mdf3T7kkH?gz)?hl-ay^L-Bk!?z2mvW?2pwNVms!v+qKTJ^p9Qn}hXxs8VU}2Kv!c5`o1$^q!RdR3HX`S^6)h_lhSHVYyber75+woQ}DC%VifqbWuz^nT)eMMRe2diN*=cgZRVm3dKNsD{{(%n-5Sq0a4c$5ZC`eZC)w#w>|qfLZkcmIyC?n6?@4HmqyOtZsU;4^x^i>~I$Uq6zq8DR#vEeT5j8>v@aviA9R=AZZ|VhRMLWZcaY|CMk^>68N#YkFDGX4O>1!3RJ1H}{fV96JR_hbll!^qk30_Ehq=g|kv;#6_7B+DHIjktYGP7kxZ+3OJKDEh@!@t1eqg(56Wg9=s(GF%YimPnpJI4r~GFSbrq0En_Nx=6muFYuPiT#k9NVeT7X-EfBuc5HmFKoIhl;&k^I4yl2u`AgDS_L55)EAd^9s&sqi5E>sIX<MWRkq5Cmk02aQ^aL<R#K1gE<EvFthXPt9Qp!LNJPC1}b;gCi+X8fI#1HN%g=!ffsaT*#~(q8{y`L?Q?tyP@=SHWW&8Qb}#Q2`84z(@?KVR9Z^$8`<_f)nPg#@Jp~eVD851_@~(M5Gs(;3PRl(kcsK_SZL#Q1-4zV~&u)5vxiSse$sRF<3vIs$Fpo-6K%JUIHSQj|Ynylw{`e3?7$>Vv2W!(pUI%dvd}yTDs}ZDhZ^b)8jqQ7L|@6jk72dr-RPJT3f&cMUZrkKrkG>gv_}XZzaG5-4F(5YE_bse?IDMg1r()lt%N6xJx}yr$noU&OngfnU=v2wus;KzFlwd$>?$f4&Y)+4+Abaowe6&I5WiAHi%4>3u|%s?yo3@M@Z>|qZ*AX8${0dNd3}#CY#CUPwXnLqm7;k|HKf;=vCeX;qFf73oD?=M?6MxzPK(l?1WHZ!y7{GwG%RBA^;eXA6@H5!f%JM+v0WXa~a}~U<A)CId0J-r~M*`j^4q+Di^H;!-L`(NJ}TwVE*VQdM4x4>$Ve<vDzu*9W7U`sL9cu-VyQ&3@(zx?<o&#JNwkAd22n7;{?-5ZRJvS`~Gy?y`UjS0B|<Ld19ru=)&<J<%`OW7~5AeX#h}7Al-sg=G-(X2AClXIt+03S!xk{O^JX)&$Jk6Q{oKA9Epg>wPrk5#)OYnUYOe_#N4?dm;sQENf&uz_ZOa{rjfLs8-HbzSZK6b0twn3*cbzgR_D8EC3Cz|Os}5-op_?CQE8RJsqPi1LOPaSSsv9>P!`%c;+~9|Q#qNkY^7=V>#*u<tH6Yrsd&aL^bgr*M*B~4XOv8VVi0L=$+3`G!fzdeqKw0jP#9@=6)q-GZ3Sr$EQWKe^54dY$aL5q8G(2DTq;c$?v~3A!?1JR8)u^Qf+wd^mZ&7hyR1z`kW)BYvmY1CG6=&b+<EnR`(w!|kDpPiLs@qO9<2%A6y%^^0BeG)tHxSfcb5GvLJ2!yw1o<`Flys0Xn1n;k7JN3PKqt8rCkd)C8s|LaJb>T<xxLc#mjficYzona-C4qaY4nza7kcMoJU(y_+Vd=S9;HOB88#w7OZALvb8J3cK)XDBD0U2VoJ3%5&CMluqRdR6X|Vv%#LdpMnY310nn`lB-%`dL9mB_L3Mo?8C9#@PqqaH2&8A|a~iA5J}mudv4vTEgQo4GLj|0$SB(*5i+U?RS9Ny&p<rW)-bpYxvSiC%Ym*)qrS|uo1j7IE<y|X>TCe;>4!3%vjx5?td@*M??k|c`p*Ledp)Fk8q7)iISPKs-lIW6$hp5=}nfi@ru>8}FJ@~7Ow5_R}-d^Tlsp`3XEN*Sk#eL{?!{$HyIXR}g?kmyms`kbioE5nOM_JoRn3s>;y^S0-Yls`pkvPhu_h71%5g6<H%UmtxinK9*bpNhjTggM5^uTFW7e7QoHSxxDK^=Fh5sq<F(enaGwZO!$Q*6?xV<ko{QH;$Fq@xivUtgmc+1LO@HC_1wU97faDjF+C;q=s4mHyl@LYU6_CKw%ungZW;$@(=3M;64lb&m4flrwziNR*LnT!z1R0BBe7<y#|`n_zPet#<*aYVbvjm|<RJaC{B~hkFv*<Te*uFcV$9V09}ygN$GCnxE}CO@utGJ*SHRfK4_+Tj8UhV%o_EQXLmcJ$v5AlRR;)EXN;|<<KD62U6HT>80(P$w-bi&2YO=N5B-EGQ+wkJ!!Pit4flOwcA99s+XJ)NUnh)k#zHd*$h;Fn4?_M1X^!{vtUGq|87L|@%3s_7rQ`}m+OT_JB<k9$J>7O3hhV%ttoJCm-C2DwRcI<NLDz|ZtRH9JiRXVP|QYpUm2s&1@uMVzx#Jf<HqdnFCcU$p@=K9SY#62)6NTf{O=m2cJV`*{Dp3L0ePV+!4ds$pv)M`zIi59ilpb%o-xlA7qA(tuf@gaA~7&KU1X0+n-Y@&XP!1gJN$zYjetRzl;$lCL^gmDdxROA!Dn2TSER@%5y4#E6u;J}yAl~90a{pVnjA?wq(-R(?Yg>pYP7S*^_(;%;OHD|kFbU)um7~jVQAH5@v@$bh6X8yI$H@&;C^vA-MI{fn#Z@oxqt5!Xnv%LEH!{wtN3g#VRhmw_g>ON@j5y8l8^TF1><|ZX~SqaLtRK_QVzO6RXP}U`eUE~<RuO|KHen`5})~bQq)y6Pu6Oz7tWEQFG>m=ZI^RI@&m>>6+H22^@6LwkxaG%w`}lOZl<v+@DZz$<g&-9*%w@IZj5Qu3o;Y;=LryT{u3;q#?d)D>v|PJv}WQAz;P$GN#?ZN+5ru0&HyLd`X3SBVheLa!@Fz62hQmVO;@5|xOz@?1D1JCA3m;JSWGii072}rW_!r@n`hw1&OK;e&=#!*IWnJ#NLfM$Z#greb5P6637xONp43=!%owNjgo`R&Oon&BRmqh7$Qb^vRdAHI6C_}qHWJ4Rjs>8vRmWiaaT_9_v>FN$5DPU7Qb0sF{r7}c>U+E$6Wv@*QbdZFAF=O|X=-LwXOc=os0`#aT!5V{Spbkm#u0Ly$oB<%|95M;Zj{)fRz6%xk_g^jadjudu<ey7Q({5mV($$Gk<YziGx&<4x#mTn3tlGKsK(oYv|3dR3U;dprlAuAM*McNm4}?1psEfD5WjOKwYh-{?b?BY(H)JGl+rVpC)Lbz=gOy8(_S(v!qtK42zvkUB*s~nJgJWwqb(j!Lci|lMQ_iYVEy%OGCL2lukCD_<lxzxEtln{V<cjc&D18c!~|bv5|h79`)vu3xf8Irdn27VKn6y3%ye_)@83g2rdSA1@n34o`dm_Pt7Sz43Zy&ziRVee_V64YWOfOddW0)%WKFIc{0*2Gt1H5(m;eilwq;Bp-q2tj5B*nTeyoAJW)Hf&%Ivv|2HcQur4bA5=Y&?ZhBRSFzi7Sev9~7d+>KuYL#ks?W3#wfcoWMQ=R7iVR8#WKgG9?YiiaHW&RS3$=M_YRxv!djN|`2$DkOt{KCiPj{&6Ye(-aszOs1$zUW0389%lGB6%9FJ?3p8-^>d~+$XT;Wg-e~ZT;oN(S4xh_2)<d*F+87<3ME)wX`P9!X*}DGnlu%8u<0Q!lVX^K-E5iwWx+dympHA+C#ycSF8X;AYOa?C9mW`J2SmD<*A>v<AhxY=Q$YM7tpu;r15Kyv5|<?X>!qZln+V=_=%^#QA)NsF7hE8gQ9*OpNlPMmwz|g2?9c`F@_viJI45fg1;}_vl0^ikOB@iRbN2+K$vJhokeRSSvK9M$suK6UvnULvnlYSh`L3kxJxU^=j%<_{3#o{`{yHQ*aKz_ALjj@8HYWQ*?!pDbc3X#kfI&`3sF~q_VTB^Tmuj={IM8jiE}I*pE^}R`FF@;KA9-U%221=6Hyg&osjykMX2fF~i9(lbK6Mcj#}0|04UFFcjme3e1(w>0N5IzIs)HexuL984VJHUuI-A;aO$YQ*1%}j5MW?~bGuBeu%_>yn%34D~Daruh*desxOgg{=>O{GI#g+;>ZVbyHO=lSlGTMtI#|ODYoTH#T&v7x8*}nn9_YR@W`Rq6Z97M(cG(NACDMyuMg4l07b=SL8xC`Tr7o*FfFMkCq$9Pi&X@Kb}_a456nhH=%T_LQ2AR=y}Uo{YA<gcSL^3~#lN`o6Pj@w=pomg2k!`a|hf0X}|jodx}mcgx86XK=te>X9k;v8yv-N7|vH}4~ElXO|aBrf@ZZE<%h_-K?^o(?cTBjc{~K_@kIEEk@rNZ7#aKL$cK@LrXk@37bv0?HIE>_T<6NeI0W1vEY=XKuHjPyaXpqDkW(-MzdHMHs8VQ>RNo4GUJ($Uh~{K5@{}6dHgLKq{VZbL~kVx**<ODgS%u#!KqcA<Bg6&>ao|KCo?q9A7xM<?7`EQ=+&6uJT<@Do^H(Y&K+i`|)1QL5K$(Cq-_udj=UL6>AZUHrF{tGUu=mPRljTw47R5_R6Wm(9P<lm*EajeWq#BYh0AhCo*u_L!{J1KWg**%ZXo~*+taqs5Oj0Q+a$IiOW;Cj+-RUL@Gnlb=2wATN^EZp=c%ePN0foa*E?btIZcJhzc1A7hRPcPS6F#!ian)OdPY{X$f0vt)|PDr2r7@P@TA<6Qu$1P_UG-7Zoc9W`Cve)vLE6uwoZuz+>PlJ!3uyoP12yEil}eIP(N}^H<n%C2L-rlJ~^TbN$4WBPv9bKSs%(*pkzaNhohN2UKH3>n;W-lyW)~HV=g;drnDcB{IT<0wK6@3&5Q+8cG;;tU3fl=_}X<T8u^iUi^xwY3zl$Mrsmc0fBlI22U11rQC_}ScwfF>5xBQ7FQ*PAPag@vu{(i+7YX&0x`bY>-05g4*uD59gb)qXL){Cji$WN1yqJ|(%3$w3(W!Cv{>QrFal2611+OZ5Pe`p7Td($p(M=jUCW%f?hUQ!R-K8pr#l7gJF}uTtqU0ss)z`!#(|RsbGfpc!^XB_QpR%hWS`CnwCL8r!veriC}7=8^(1iXOuX*P?;YwkOjxXbWX~Q)3zs$O#^>&+oP1q!1{QOZyxh%Dd3`cUjH#1B`DSkuNgXCsDyA~Rw31QT8i5MAiqNe`NFZW10-vTj^Wga-Ap1xP%3jULxH!q2X4?j?eSiKfDL!8e_24huWr<juk2e%0<63XI<lSzo6b+WvqqU$=M?I70dC}{iK4{1ya+|xcWq$CsG7j=<^AMm8q6<6}Tbw%YqSz;;S%9rZX`$5tp=ix!IY679n+GMXKG9h)%*7#%s8l+l9QhX_QDy`&{iJkIbn9$ky>veXeKr#fY0?V!&;K0xYp>^a!e0}IXKhkvP0~Xb9JjSrvT|1U{qCoKfuCxLC3oD}W+!L^M3}(o06|ZM!bVOJ_N&e2r~MuvbFT3BCRu0Fv29NdA+>%Ba>Rqcassn}DuFPQu#@~_?jY}mQ21OSlM+v+0;`$@(%z*Aw+zFu>;bOFC>RPxgqfH*!GIejBF|0eJ8iy6tKI4NVv$;_hB``%Q!5+3V|_iFx3xM8Q-Qv0Lh%2q4~<`ZKXBD}1Sw96$!qumUTB=}Z|4?fMrNla8<&@vwRucW)tSC?mfBQwW3^|y%WNKv23p{H)s|bprIHPmJY;!>*6<j>P;Wp#?G>m>UpJ-p(q@jAFMu6wH5Jla36z8nSV#kRtKrXl6F8ISzZDV?HN135+E&;!Cd{L%rf`Yd;ggJ5nWQid",520264),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",12401},{"Liberty",24394},{"Story",19570},{"Motors",22093},{"Region",55882},{"Dynamics",27011},{"Geometry",146499},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88598},{"Mix",23980},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109009},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",54885},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67473},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local function put(tag,fr,p,color,alpha)local c=fr:ToObjectSpace(p.CFrame)local t={c:GetComponents()}for i=1,12 do t[i]=string.format("%.3f",t[i])end o[#o+1]=tag.." "..table.concat(t," ").." "..string.format("%.2f %.2f %.2f ",p.Size.X,p.Size.Y,p.Size.Z)..tonumber(color:ToHex(),16).." "..((alpha or 0)>.25 and "Glass"or p.Material and p.Material.Name or "Plastic").." "..string.format("%.2f",alpha or 0).." "..(p:IsA("Part")and p.Shape.Name or "Block")end
for _,d in ipairs(R.dealers)do local h=G.showroom.hall(d.id)onFoot((h.base*CFrame.new(0,4,-24)).Position)live_(5)VIEW=Vector2.new(1180,820)K_open=G.showroom.open(h,3)live_(3)for _=1,60 do G.showroom.frame(1/20)end local cam=h.base:ToObjectSpace(workspace.CurrentCamera.CFrame)report("HALLPIC eye",d.id,cam.Position,cam.LookVector,workspace.CurrentCamera.FieldOfView)
for _,p in ipairs(workspace["NYDHall_"..d.id]:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.9 then put(d.id,h.base,p,p.Color,p.Transparency)end end
for _,s in pairs(d.open and{}or G.estate.shown)do for _,p in ipairs(s.m:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.9 and p.Size.Magnitude>1.2 then put(d.id,h.base,p,p.Color,p.Transparency)end end end
for _,s in ipairs(h.crew or{})do for _,p in ipairs(s.rec and s.rec.model:GetDescendants()or{})do if p:IsA("BasePart")and p.Transparency<.9 then put(d.id,h.base,p,p.Color)end end end G.showroom.close()end
player:SetAttribute("OnFoot",false)_G.DUMP=table.concat(o,"\n")report("HALLPIC",#o)
end)
guard("cars88",function() 
local V=Vector3.new local ids={"puck","kasten","stamm","lord","treff","funfer","sek","evo30"}local d_ for _,d in ipairs(R.dealers)do if d.id=="yard"then d_=d end end assert(d_ and d_.open)
local E_,Y=module("Estate"),module("Yard")local stock=E_.stock(Motors,d_.class)assert(#stock==8,"stock "..#stock)local last=0 local value=module("Life").value
for k,i in ipairs(stock)do local m=Motors[i]assert(m.id==ids[k],m.id)assert(m.price>last and m.price<=26000)last=m.price report("CARS88",m.title,m.series,m.price,"stolen",value(m),"top",m.top)assert(value(m)<m.price*.75,"cheaper to steal than sense")end
local cheap=1e9 for i,m in ipairs(Motors)do if not m.hidden and not m.street and(m.price or 0)>0 then cheap=math.min(cheap,m.price)end end assert(cheap==9000)
local t0=os.clock()while not(G.kit3("evo30_v3")and G.kit3("evo30_t3"))and os.clock()-t0<60 do wait_(.5)end
for _,id in ipairs(ids)do
local a,b=G.kit3(id.."_v3"),G.kit3(id.."_t3")assert(a and b,"no body "..id)local m=G.trafficModel3(id.."_t3",0x1265E0)assert(m,"no street car "..id)local n,paint,glass,tris=0,0,0,0
for _,p in ipairs(m:GetDescendants())do if p:IsA("BasePart")then n+=1 if p:GetAttribute("Glass")or p.Transparency>.2 and p.Transparency<1 then glass+=1 end end end
local ext=m:GetExtentsSize()report("CARS88 street",id,"parts",n,"glass",glass,string.format("%.1f x %.1f x %.1f",ext.X,ext.Y,ext.Z))assert(n>12 and glass>=1 and ext.Z>13 and ext.Z<19 and ext.Y>4 and ext.Y<6.5)m:Destroy()
end
local fr=E_.frame(R,d_)local ch=onFoot((fr*CFrame.new(0,4,-60)).Position)live_(2)local rp=OverlapParams.new()rp.FilterDescendantsInstances={ch}rp.FilterType=Enum.RaycastFilterType.Exclude
local yard=workspace:WaitForChild("NYDHall_yard",30)assert(yard)report("CARS88 parts of the yard",#yard:GetDescendants())
local function free(a,b,size)local bad local n=math.ceil((b-a).Magnitude/2)for j=0,n do local p=a:Lerp(b,j/n)for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(p),size,rp))do if o.CanCollide and o.Size.Y>.5 and not o:IsA("Terrain")then bad=o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)).." "..tostring(o.Size)end end end return bad end
for _,q in ipairs({-1,1})do local bad=free(V(q*30,3.2,-116),V(q*30,3.2,-100),V(17,5,2))assert(not bad,"gate shut: "..tostring(bad))bad=free(V(q*30,3.2,-100),V(q*24,3.2,-6),V(3,5,3))assert(not bad,"way shut: "..tostring(bad))end
local lamps=0 for _,l in ipairs(yard:GetDescendants())do if l:IsA("Light")then lamps+=1 end end assert(lamps<=14,"lamps "..lamps)
local y=G.yard assert(y)local home=(fr*Y.DANCER).Position local eye=home+V(40,10,0)y.frame(0,eye)local man=workspace:FindFirstChild("NYDTubeMan")assert(man)local top0,top1,wide=1e9,0,0
for i=0,600 do y.frame(i/20,eye)assert((y.pts[1]-home).Magnitude<2.2)for k=2,10 do assert(y.pts[k].Y>home.Y+.4,"under the ground")wide=math.max(wide,((y.pts[k]-home)*V(1,0,1)).Magnitude)end top0,top1=math.min(top0,y.pts[10].Y-home.Y),math.max(top1,y.pts[10].Y-home.Y)end
report("CARS88 tube man",string.format("top %.1f..%.1f, leans %.1f",top0,top1,wide),"parts",#man:GetChildren())assert(top1>14 and top0<13 and wide<15)y.frame(31,home+V(600,0,0))assert(not workspace:FindFirstChild("NYDTubeMan"))
for _,id in ipairs(ids)do local o=Instance.new("Model")o:SetAttribute("Kit",id.."_t3")local i=G.kindOf(o,1)assert(Motors[i].id==id,"stolen "..id.." is "..tostring(Motors[i].id))o:Destroy()end
player:SetAttribute("OnFoot",false)frames(4)report("CARS88 PASS")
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
