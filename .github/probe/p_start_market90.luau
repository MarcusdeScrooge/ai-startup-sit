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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpv$8j0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8sJhB7IPbEN9pb!ml8^G)E`USiWCl+&K`){`Dq?>#9kg8so{{Mxh=1k_JDMqP$EB;Xr=mY1`NpPI^SX{NLvi2~*kIc}bmEFC$f?Kjlgj>-7ufyx$S@22)?*r`v`UC&+MV0qhX6ae?@vT$SeqLQGty=rc)+eR-|D}za?!xo#{dWy(c)kodGo&Bn#_}{83Gx|Dyzk=4@?LkL1t@T!I+e)SU}tbV)(70`><*4V35QpM5M&U+#?h@R10ui_nr?46X*8y-+N|mUFsMpkNYK*p2Db}pk}|+{;`WEDI6PtYLA^qaSNUNY`>fBo{aL8iUGVC7wd28#_nYIY3_Ii5HjxYxsRD7Fhfd})jXDvIM_#9s3M7oMv@AG5VT+>{sg{|Rwq_6KmH#FCN^NEEH*1W)dUbl|XIj+c`)LFd>IvHHqt|#}N-U(p`v7-`AMEdqnfeFI+%trbtIFrS{@L2=Ih*hm5C8)g9_wqrI+oT?Cl#FFgBMni2RI?Zl_e$B;p6C<Te~fPi7QA!4k7$F=0Q$Dm)smOG+b<aEfwEOv6-T+;DZVmsthaGipon^o1zrcE4&VMrSc*0-yzKq$7^TQSCoy9^H3_cw}``!sn*szl2d8OD)Axy*36rRIGq^(&#0SB-a_RpwBQ652{)f6z8m1YFX6?#$QKK3*S$Zyy+4S^Xxy=4e-vk<7Un?7iLe6d?DKnT4df@v&t-8mFz@K*{dqX(!S2LleEG>Du2M!{rz9us4-p<D5io1e$goRtwXheTSxRRYGj%#n5)oF)><Mv(v!|VQqRr=Q>g3y}#aX>Ho$<BxLv(lmq5}>*XmH5bAOMUFE-sde1%`)?j190!#9~*#c|COz))tj=LFug1ak#BwY1LE)oG3vF8(2Z*46s&{>80^=)INUxiLRCh!vDR~d5PmDP6zP>YV1ahOQtOQO~Nrz7?N-x4EG@fDnQP2$_D3g)d_EH15B8Z)d$wC_VFl|36O*-;ZG@zKDWtKE%;oA${@kkOmE=p#0u_$R~f2Gj(~4;ZD};cjtGx~V7X;ko+-LwOt<OS(ywR=$!pb@H~FNOrIvtzYF_(QhN&s0@A^jnyzj%u^Ru=(BHSOtSsHKch`?I(5u8r~Eqh7aYP3?fRNw;H!U!R70oAp#7*6YLIF($it=*$}`Q;eiDN&S3RdUPG9_^8?uu>LAL08M$bihniu>QDoxy|;45S#@*HR=yAf#0o;rO&#$uF&d#&xl9^q+X(|Eo~b=|FCu~#tt!<4PN@VTD*RL&AO&cim}hXql`zyb#9G>fHD)$gKwy4$f#KND27|d3Bgnz;v9@q_U3pY5{X12kw`wD{h3T`Cm)Z3@(R;&o{fdRas!l7VvN2I049p1Tz3v1tkOx{=c3Iu8<+8U$B9@t=XqtwBLZnWAqe5q824US3w!BjoVj_qJ4FNVu9BvjtZyGvp5E6Yl{bS=L8r7@IkVKYUY^pY`)bo(E*DCx&Fqg!d5Mu6x#DQG#ime^Pyz%TW|<vwP@4QJ?^`UDi}rVFy6(cxr&U%;v()yd=XWi!OrO?Dz0@A_eAG@=j4{-c+UTG+nW|$WvN=N25hNFcpDATRo8>N<78MGnfaq_lP3^06Dy?YZnLo)Yoq*^TF<14{TKU<MFfV$UhNVNSDV-}8e61E;s}z*C(5R-aU5t^awNy&2PaW1%2v_n+4$0y0+8oeQY20)74;D_TT4zeG{9Ck3{k=g$L&l}UIh;eqEf=k?%KmVvXiz9@o#Jhoby{iZeoF`t9?YC|M%4&cR5WsxXWT98k{fJ3$PTuX$?##7Jie-;=r~QbKTvbQtAenzNpLtE7dd(U*`I26I{u-VB)zO8rz&oHoX2%I)eXsL5+i!163Z|+v84OkaJucUyf=do%f~t#V%Vg@vSuD+*oFN=jLCe569@vEnsgAC#;x6(k92f!*QUduQ}EgHK%;%PP*8vvT*o)N(3vmS7KP}60>r=s5A`WDVMx1z(pSXevZMF*T={*n<QnFz^i8lFt&a>ScmR{RVD+2n_irhsn1rpi@PE}B+iY1<a=OaQr2bcnc9b(0ju`Xp-z&3P?Np!ZM{*U2&4Iu<tKayn>+l0pAF$)??bVBN?dp&d`+y`a1p+<f%XiZDM)A^kE@iIR9}KB;Z91@1O$eG?*v_bL3Xo=2VAz@qYEtQn9z$et<lC;%!=N@lc<Mkv>{?1hxjFu&F0C4{Rx7hy!a^RxYKQSCuT}3b*LG2$sKdC2{3B+ozQJJRIM*ieJfv4`@1pQ1*IH;xt-OU+HXhbK!XM&`JEdz)UY|ed_(?or@PJk4;}~&}sW=P2D#WEnNs>mhc?kKC5KBWmkQs`t#nxwjj_00NBWlu40ysvak@RlcQ+7OicTUy^O4VkTPfIVWrBCI}w@yi;zb&CEtJ~02u+w271t-Xk)dBe7kx<JMFwJZe(AAn?o(3{>g}hBDzh^A_aB+FI{A_Hu#c2l7Au}KxYW#!LXvZKm?#aw`ksmDZTjc6xVB&=XxUk)XN{(>C)Qx0CooK-VBEVn-6PD)@1QSLO;e#qe2|}O(P`w~QXu*<I1}&8A4;?^YC=8}UZr;I_6%?~kl&Tm)lk|$;HmAc2yIka-i1)^YLkEm2e_u2x8CAv-(~ZI5;bL(Q7mf|Nu}O?5xJg!i+i0V*L|X@;kXIjK#8si_vPqEkmDyM{I&26a!`>uHn+KP#WScLr<EL+-6>PCsMBKiYxkqmKTw-awYvV_840DS_Q11_q3y0olBsXA*5+JxL5{fcmG6*ryY3v9<uShW@rfcs#Vg!{W3j`#zGmsl3=Qv&0Q7~eFqU#u-00+@PN!l8Zb0PpoBqS!2KMAxf%THcX!A-YETqoo?Syl;^`}4V<E|JsDP#@eHCTPLN0zDlLR00z$pkf3jKtMnVnXxvB4Yk>ohY^t(DqX~tSlkHF_OU=DQng2WZ$kcknT&rQiA2KSQH_jjDL**+a1J+!$3fn0keBR^v`HkG@!ayZ2*xQC@{Gt`RMF}Kziw~%H7Bl5cP4(oDY5LayfBYjo5SEwD>w|Cb0_PwiEJH`ji<Av4-6idf?~%Gw0*kW$qft_2x)WT0v2!p2Tq`%gcMj%!3!J!1BwO-hiBvMlL^y74QXa)e14x(z`kgUTtvi2-l^a~6mWZJZ#D^$QCDd^`@`eI1BS>9)u4hQ7i}nl;X08m6xv*%4f4F&8=y^YINfk)QB%hO1lp#>8rvQ`xST>&HMb@+5;??F$Zdl|k%Np>d&DnM$Odsyh;y)!9o*owNA@<NksGkYvO<?fcHRCyJlv~J+TJC{KC9K{=Ac+7KuAF4FU$~Z3wl;3pmJAieC^eym7AiwIvEHdc6rntdB{iKh;tC`U7ZiZoAQ@;%6++9%(^!^>h^%zw$_I~WhW&2KKm-GC(9IgeQ5qMX$WR-A0o2qT^D+ph|FeDlTZZqGNY1SAy-yu5w}z^Qud+g-rjpY+Laz<aAKKexXRy|&0c0on~XZZG#?gWt{Bwhh(h~WuZnn8{)Om}peaE%h^F*yF!1CM<||7wOtDG3^IfY%8;1=>goA?6Vz(4D3L$ONX=8B9qZUe_g1`k%ppsgxt<ARPk6NRZn3|}?->NBJ|E;y2d~toRn$0(6p6pT$JXZuULCb;DGUeZErT&lewN`H&Sq(rw9vB}{Ksd@M_)S1II|2C*Yc2Nr*J;VzASX?!7~_(y)re`88Lrs-lfM_l*)BT87++k<?IzY5gU81I@;bEA<aXwm@6QPUEE+(Fme`0L;+4*?)TakJ|B|2rAthR3I~tLKb2R^aDb+AiMyZy2@!AL{krs*v_b8Y}1L)w;P>~%tM9;FI8B_aDKTG4cS*MpJ?gB@NPvlzKYaiFY@MF=S!1+EkOx4OlyQWy_MrFBdQ2CB;jqu$hvcZ>evEU9Is!K*ig99vS#u)p?<6PqgcKp!J|EfLati+dMO|7gH^F(~@OKRbFc&q+9tJSikEj4FN;&~~DqGh!i|HWI>>?9hkGE*D_PA`(qL$zx)YO(z6`RBb{DpI4j(pte*(-0Gpd9Ih&mDq}iA}%VHiq_ipS^j5ize;^I5NM92t!QemoPV9xiea)%dzq!yKI4jJk>#|M%8$^hVnu?=qM@U*urPj2R+}Ael;euFRC_6{Uh4bu-{Mt+IAi*hdj^L?*x5{ygM)sC@!RS?o}baIQkl(FJH}6KrFK>;GmM(UsrJ5qR-MExn~}__(dv&c%+q>Odn=ANt66qMA0auDlH^1Z$;t4nSj*ORg|<$r{jYT`?@OyEzVx2}cY;05ti+W>bA@D3E2qBNPZ4`Mbg($R-K8p9n?Y4xS9+1L@rSFhW4${(jw1sGsp&AsYiHMX5<cQv<)_YO#7!Hla&M7Fio9=&XPg&?!3>W0U?{F600`SKn97R+X4o6(Q(@beJ1z`S`N*ueI3XDh^>YN@I^E!|s)8Sg_6;1lp%dAiU&^!8yU;5w$8wN|)8gF7Ji~RHW2H^OE0YwDRqRUvwHQSoWs?YbPS7F5GR&#QXWU>&lNtHCmUg}hCYVmpT1#?BiUc7`-Umtti)f{`FBu_1aKOQ8bkLxo!NCWP&C#I)4Ibv-jZrymN_|?qGu`HsJ_;pUgM$quHKIfTBZN-U!G}fxrNlb#FsN&`6rD+FgTcQrdFJ1rSvMG0xA8pq;YJ^v83$P~;~KAn81Un$4PGh0U6E;uvn=Bf=Xaj*vD94^NtfBBx=FebO1k#Q$SGIJX%b^KUZbn37j8(EyrM|hrw-zggb{#*DvC=}ubDm^aXc3GpJq?JGji=3>ZoHLVO!Y??Z)eX;Jd{wh#*4c7tAMhspq#~X%eZlN+=)(mIwy0DxH|dlEZ(vS%C%U7FUhRiiqe6cFb=aUy<b*Z+Fzqco}cjSOQI&l|UH@2-93aI>IYrbTS!6b)C`e9gvqmzPk;t>?^dar+#6<nqJV0260v*`5=yUa$QYhTKe4d`6(2lfQ2#Pf=YzJ=MIS+L!Yu=tqjX;t{9ijN*!A(0w&}O^)Q9JE17VixB+$9Ui?oSLHM;alnv@cE~W0VSZ;Mi|K%$d7ti;iqyxWNSdJ014+bLM3MsWr->|5uIh=p}v!T6p0^{Y@>N**Xd>x|^jt!oNB5e}R;q!eu{JzhsBPYLmEA5h(Y)Z<lA6oHBU8(4btzbfyOAgC})%izPWjww^+ecz3J{SxhQnNLCgXFp{!v>59gQ+S@D{m7LA~{GzB8Q&`({cWVE)BF#Dd<K?rcbJYNOXa=PUJC-;7h$!^0m+bspF^=cN(^%0f7JllRy9%8j(mu@{mj*krmztbYn}>M^8kw2qg(bFbGi?i3~ypfdLsH02p8Z00m?XXrai6SV+t;nGt^VK|06e-VGKRb3<is3}8rxa+Vsl@U;s6;Ax#_40;E{j*JAa2DXwO1)15{O+T4DrOAI0zBoTH;;>bX%FVAAmV2<|fasHqLppxhVYK3CE<UB~I0C}XiV1P#s|pF5oNg3nDr#3DSo8tXuY+w-M*m6d9qcU#P23E}*nr?efV1PYZq|Gn(L79>aX19q2q9Q5-U1#h%9!NB#HbJfx~3X+Gwp$mdE%J109jzSnUIBK@183_u)xQOh+Dx{HjL~-eTBD1@<+DM%Vgg-(RiPp4if<QYBW771M!ESyX+&^C;H9HRBJ+(cR@JhP4Ac>_Q{aq2fBfKm7@=I9@dpga%2YOV_@+IVH9I@7;m$b$A>$OJQWuFQW`BF;19Q0f2d>K<O3ik?daVZK@oY``X>r*;k1UYK4S7)>h>>wc!4d<>2`#C*jO-eAf_D@N7b+!W?F@Mq3#2Ye02)RC>^gGlz7uxrBEH?n08i`yV@sI9(FR*@?FAG?r=ve+#F!z>EueW3Uc>|6V7ffq^6lT<=QmCzuKs}A4nswD~BYqBB@1ssmzxf+aY%p=6&>Tm{kvL=)H4s*#j>Kh{(cmmBXtz(Sj1y;J<oS3}l0BUdPA{#{;Ja`NXHccU4Y}`DfYrDreSOmb3VT=xekV7iZ5yZeljQs=5023}v>6IN)6XkT#ZOfiZXdZ7!i82@fU4=oY3aDU_9X)6O$n?B65}B_N!ER#Z&iZ=1q^7naHsS2$?%cB^-E!YFoCz;UUVfD(wW_*5cZPJS(qvjc7EFZNCckRcyXQ3O0+CG{lksP3}5llX&o^}d2|Nw*cnfVyAiQn!@9Ko=M?dFHN}OUMlfO5;iJXS|}|wV?4fsDi43O8J&>h{*eK@tC^WC!=`wjM-TKwpwjwIgMpy*wExcYH*de8ASwV_e|_&_txHu8lk~%xAN1HDjc_oAkDBOJn2%Hmp_i;=y<K{`Cjc)V4WiAbXrCh^)peF?{PX-Sja(tgYo+1bMb@##ypilut;-&W6B;cEFt--==V4)Ev>zzVedKQ8e@A`wFU~o;t{dY+eX2`un{9rQnd~WO(<7i^(^{GcM~YgEgV8<uX;jsvMb*~JTbP~hNT%j9Czim(S?*AuRKAMuK%pvNKnf`e^T-y774$3jgA6v+aM-$)AOI3PzTQNDDtCqSJMCq_>9y@`}poGZonZ3z435W)g<?az={O|J6e?cAs%L+O8Jy3#@><O0lIUU$jFGTNFSw=``o)HK4%iwIv2qIPx-xA*ID{y>_NcCC<>ecP5)iT^`A3zCdYD|)`s|6kc1u1Kar-OF)5Z~Dqh42l%~_bge_KRcp2(jNr_sSwCq_MGPf%0BLLj^n7a7W8dVi=kZ?4j;AVg!@Ummv(028WdxuJ$@=hK;Rwx=28ALPfY)vP=;1a{vEFW_x90)q#{mTNOR7~%!if^p@SaAQwm%NHkEZSLrDbj`AXTJ^~6uKKOIW0ZQ`p@23p-|+seJyNu%qai-^kl01u}9AA3Aa0rX|N_h1j$uXc&e!1gkFnb!OhiHupW9%#RL!*>r6>@(&cS{0ayVI(8Ot{Q*6)OoDL=E*PHZrn?RGjusV-LS^&#Q>RfqGsqtn+5A5LEVrbMjZupjy)knFouzp^YnpTy(S|T04Qjb6$x|0&N=%ba(Be6gq4ml+k)t6HHO;5aqft{Pz;iKxsU_s-dZ&PY?2fXo2AGm7|P8_S}=P~Y;S^D?j<cdpg;$|9k326dZiX!Of!53?h05JCTGa#uXoWNlSjQ6#RgZ_dHhQ@b4LF)|UBm2IS<B4i|XPaIOD3erhhDQIf+&8FTByLEicE(z*C!Ud|LN~mzoY!(|EhuQ%445}vPOcu+zQClYYl$o;zEzE5z1{#pLM?;@l}PklKzh0YlJr6g-6aw6OV>TP9MS~(ty!Q0)R>WG*;kMY6y+_31c}Lpp7GI?{A#XfuQEbq0^B{t3WijOUHYi_CGHHvmQJ@qXkru~j0T<RRvu_SOu^&?MYHOG!2U_%Um}_l7Bi5mgdFw6p|)4qMxS&p6lkAsG%!LC7dR!I`T==#D87OK6%z^OL(>E-ulqjvc$l>efQ4eqK_T}lq&b-DgAW0qK=S}2O-F~X4Hpb)IfyBs@gLa~qYfAAd0yENrptmPy-iD!sQM?LBJKhui2E6z<``2BM`*nmSv*T<u}D<}5liAkoANDlirntPiBO~GL6~0y5O`gKI*>AR3X@(?G$9Y74tEbtr{IZr3mh-XyE~76*#eFCGpO&v8%j#N;p+8C+d6OIehvl4T+iN_C?toYy`c<KGCLhyqNIIH6sr22DqEyvZUq?7ifo6nFPp1ZtA+56nw{CjW6<-bKtP5}W|a>4&aZK6t@t%S!i8L5lwJtA2r92^@qIx~gmRGlWx6CILno3nKSDK}^V5pEt907W4+}oAHL!@UL(@6c&VScKq`HYwSnoyv{ZNYd>5;oao-f42Q0(Vw+is`0J5dfPO(q`<qvy+^?ejL8>+0-elp&G4Xi<p4W77NdHowi~ijlAns!pF*VWXm!(zLNdD#W3By8<eMxi9tWK5g3we*wMF&1dHV{EGG{p{VV81o=vkHTQ|}x!&?-@s{ABlXmTq-iN0_*^|+7Kr}x0ZoR(Vbt5hj)vj?@Z{DCX%R3lN$t$+IhPD?s)9uBx*@yLH*{lpK)^LP~24LtHUAN2B-D|HuA_L4lUvZoZMNgyRo+=jQDP{#RZfu#4wydHk|F9Q)1PG707k*(LtdQXk?z7+Q97xwvdh%Dy>V6IDS%g))vjRcDU*4XEr(^&>CQq7>511S}Axu>xg!@o~+Zyp2qH~y?k^T&l-ejDRU<TDtb~WP+3`~?`G(>_2K(w-i-4k0?uxTS7>u4zhKDh43A`S(X5L^nL-3JK2=pzC8fXc&%2w2ftDPzVI&H7vj^>$RQ`aauX<wDxN|GwkYg-*TXktHUpnm`PY3BhVI$vk0YEhx~$5IR)#vPmFUqF+ND1#z&I<KO{Pmi!FEQyc@O091n|MP^kzfFL-<gyxYtoQe#?wMOJM&-kNY2yN}tyL$8XpLe!N@P@$J`aR)_F%^b73mge5?y=#ot*jyZuG0G)*$0QJUcmuQR{0J4X47lc<b{-4DgNeO&}%vFe+aLoS6oZQU?e0GNf(m5o%xkt?uqBBNIY`TG@8qb()cp=&th8;4D_m<C4FHmOEl9)4+6OuD`&Jj=&zZud=mHtJ)&=#-wCzOa~2hZD|MM^e43N%^naa^Y=^fv_2)}EImua(urgXZltkhn_KDo-!6n5>aZ!M@4{~ltU<r6hLky?+$ta5bd(ZlH&{;|U8ih_lpb(m@bvp5hbqCZ5IRiNtGRRC>G|KLV&da|G_KyZz0$7H+hQU813#`=j{X#AI_c(^bhHqO9dAjboZdf+we+ZpCFS!0~;oDPl?=Ita+W2>5p%aYL;HCZSZo*#~GO94L`IWQZc77IkO>~FKWsA!`dYYh@DZv2A&SBJ*Hz+u5?W3dnVbZhxc|Kyuv?QscbR#M8%!YS`c^N(A7jeu@9WEoj|2ZU3y4cBm5<kf6bKCcK{2WP#+}WOmc&kbyhy8tBbI-VnXt@veqy=MXth8zbo*)E|=T3_x;pnS;bQ8P&y@`acL)Lm@i5x35Fru+V5Fa!P6_6sUn5B*?)EyROKoesp*K-C*3T`Zgk7)MEf!a;Tsvs!gR>A?AuC>TbiD69l($}R;Qt|ABwVY90>sLC|*X-<@llVExRF9^*`9io7E}hvCcCflXL_?l?a(h~@9$rRGfko~PGC>7nouY!?#duuN5fzXp$X(vuQ_`l+!pdm4L~-xdZceH*kg7#x-AzCo*rf-t+@1KOP}50T4PeuQdY`JI^5pz20d%s|2~09M+rkh~NkTOYRNNu{V5GRZHOL-?x_iE%t8ZIlXl=P}kqVtS-E}*wCtU`Nz5@Gtzv&}7*@n0lXKWFE55D?6G>-F;>t%Pd=)kIVk3CM0C7MKNNv%aeS24gXDH%tpC)b~kKfz-86=X1b0`aBDyq}BkyXeJ|pEgHY<61G3E&m_}mSnpxJ{&o8F47yLFrUk3J%d<THp8o*=VNMGNy<fh;UvQoWQi@WhQVuqW??WZcYE0uF<N;FbWsPhm)7{Qb&jA-Pf=Lbb4VFIN%S1jULEntTMy4#W-t<_gv>X_z07eja8BV6pa$t|@QrCiH6|eAG`)I{Yo+(yqtP<wo=3*k?Wtat;^$e-4k`>N_Q=izelde0S+y)rnV8$^vu%9`j`gF&I8CTb&7ji#dESAch+I9A0uGRWb_SVY^?IqU>ViR+v*~xDVU@k)Wt%#lr;#uALe%&MC5zaw%$h+3czliV&Sr`umPoil#)qJ}g3gFs*`Ei%55!hRF~B20gtkkVfzY^YrG*qE^Ax59h?rCSQ;=ZJV=$x`tX=o4Wsi4lU`~CMaz;B7YLMxXn_`>YiWMDCxOvX$B)x+0b?Y1a))v2KS<nK=-141soE4*--{rM4$IQ^hSo&dB!GS&WkCzUsQ8(vzZPGlq2w70XTb0(1$DXUZ@O5WjD;>+vt-mUL?>ehrg;OAB(rs5+JTvf{H9&u@8;Ejieg_u*Un`kImj>9}tJzvMq=vc9;Ykaq4Yn>H#afUQ4E07X)La+ohR$l#bnnJR=fy=v-N-Qr0n16%G=+E<mpi7E{%t}ZCkG^$lOVS{1#Gcdj-F0p1crMJ){&c%&s86Uw!Xlf1bldgbK(Zhk5}Hl(qY^S%S12W5>R!%7vNn<^ztvaB#b%=Tiq)YzQ7|O?BL6J+8@AkZ8AF!?9NzMcG0K1({!hR(6T~&L#7;fFes_p2Q$ogCJv})y-*kw(5b{yd9)<`YIr081Qx|7qrC9fJsuu$N_JcckMubKTnd(U4Co;bi+zFNY)N_w#l(ulPWntbAw;3R*_g1cf@eDl^s;wrHoj$oWK>K?BFD*j7q`J6X<&TvY-rdgjFLw{5{rtpB}do%Bb02VWsClUS_k))GyKCI-8YxdfVt^f+haP>;eSsr1|%<lKy;+m(p%xp0Lj1@AZ`zMm#PbdEgGnvQy;2+OCNG_M5-1z+)HPL<+Y-C1-7#82lhRY{>1W!eS4T>0U=x=bAob|?so+!2uD|cdma)1uM<P#Dp`4WH}5WEU8hKqNBxejkSWE-hgy}-+7+&&+PW1=Bz5a{&T!C##iukDWO!gXkR3=wiMIxuJb`oqFMm$j1KI=Ur7=n%LEec~!BXd4q|^|?23dVVhZ|#i7s9&LZN5(_UMqPT0YOVjNS8Cq8jkVZ#xt&oiYeqpbENwTz`Ipgoe~mZFTO0zOU3A&dzS2~vFmu%g?iY@SXMFRjOQA8<pxEg-FiN1@>C4nHwC=fTdyk|beRpMyKeDHA>U!Mk7gyYx~13`<kHwP9D`&AP<!Uo0>~D!h5@t=By2XEiNV8+{7h)NL1$gLc;MLGPUjHyH(EGV(3;$(3sMX80u*pyu?^zVeyH&GgM<&SqncigPdA6ZY41vF$LG6<4r^?Fc!re$@<Y!4VJSxH4fjgf^vm^KQUxt9aFX3mX8O_Yr+;5cnZC-9N3+fj>VkXCa>tV)*%?*C?TkNpAc(>aZA^&)GQ>e`$lCx*a8&gDh~c&Vw&s2#E1Xm`#<);^&8>_y+V0OQeF{$=zM-3I%@>zIULd)`1R`)1E)iiudMBD~vr9b6*hIQ^W_F%GEwuXsG59FztO=S$3&8}W4k9vfHA#kI<AI2N&``#B<ari2$=|}gT?}`KBTqF=m{-FvP()sZZf`yb%gXr{iS_i6-r*7ze!!5gm#=9A%KVgMp}avL`prN;vmx;f{`M9w##fPWMP;cp9Mt$}(U5snGf;;>+WuJ8l}?Q1=jrc)1)nC|JhQxHOCMm63^b?-dsMqYhfVW{5?~Bjo-Wc6nmXSu>wne}8zZ9ki_SQE<%e-eSm@$ndO2M+JnLovDL*tM@G2>7vjs~;_+}c{<<#2>^lxSEY)<@LFx@qt=S-t<e*l1V++mYnL$THJ-BO!}`Ih2ohX;<w@t6r;Nd<=Y?v-)f61-aSG7W+I+K+;fn%*gUm;u_9Y#b2N^D~A8MV#k=pe%I~y)<i?Sg4W_xkS+Yw<G;EgTD8$F1d~o2ZEv(>2}6xTZ%#->mjXV2cl7Vy((QTomw?Mm3N|tD6TWIi$N!9Jpd66Q>jOc9Z8|8M+UBZKXmW4i})zNQ)&{$CRULxr}$5wWB_4{C1#8osCf41h&Q*ny5|!WN05_CXq5sZOG=8>OD3W~`=f@~5XFyfgY2ioCWnDmc)JIM$YKJ9xEX#Cp=!JLQAY&mI+ynWtR1YWyILk6GiV*Egmv(0R1GDE8}@R0eAH>MpsO-~6==dQUr1Lns^uOo-3qA0o1Qk=;9cl@9Q^^h41WVAh3SSjtA}(0J03wKH)zT_$*^~nZC<+h)+gNguvg>Rzg+=)K18$O=74rPL*!-E)itu%i==2T;Wqxjg{#l|IjYuK+3CK?#NWst?Z20DBnwh+weNm&<92!IH#nAX6l59kl<UcOO|*`+6X2PT6cG;S28(dq0W{-P54jeRxns-l#++%=o~945#vwlR%k$h4cR5%JH29{OK)lZSoCs&9GAnZ`L1lT!>md9!3x{0_JT-WH*a9VF1Kg$Ej%m%j0G1S*iV7hmXuB)dvk=q)MnlU?W9gPR=VH?h052zE$}Jc)YU9tDrU#wN?WS4|64?Hz-fDL}+Z@u)P&C63Yy_z)&2eqD7HGiw5{>%DH+ZXC&7Sw<nqM_I0;H3ytst-KqHr(3O&P>F)r<(rt<p(MAaepyJ*C&SYAI##$eYl%RLZojZ`Ranr2Vx33%BQ%x~#$+^jK^R(gpNA>4}rY6w-x}7;JTcNC`>xMVQ6P#Lf<H9w!P<&9KH_YHjR)TcaysAzkn$8|5r(U(zrO%WhU714KJ3S^1LRxf@aV%sjP!TFNj7VhE7H2(-^~o?cKc(g*-R8^xAXYf&*}`Q{y^*d=iRkRf)0km$G%lkmQ{dIyOp2po4JQ01I#ikW)y7C-a_UBYUW8A!PI6JK=$#N^e*sd5a4T`Y3ReA3PHLg{<UBQFPrEeS?+!SXm|yu7fBr+%}2MnM@Yq+}rVk6%X!I-ldgFlM$NwyUZ>2XsF!0fDa$%2O<!J5_hQ`N>sM)9c2ViA^(S)#f5;!BBxhK8(=;RpNxt2*dT=YSXEJQVYq@It{P9m0UoOoM3=^1o56XA4sx8>8cZX4dBeZQSB~X)b~GVK36`|+ixd9yYAYAVPq(PoLy>pSP-R^h}OnbXoAQA#71rCos8qSFK-L2s;-L3MjomYlsi3|H={I|6ggjK&Z3;Q6A!aP;3)md^u@ac4+PWQ8u5hM&X2T6BxHzkGGw#loY31F(-LUqY(*oR$WG@;^sG2XI-Vf1HO*n5oUr4k(@7m2?5lOZK_}KjHK>h0P)7W$>d`@ony5DIwT$5gxsJVU2rFjC%(;5oMu*l*{yd?MH{{o$b-8}6{<c*F_pMSkMDDpEmg^d#59AD!=KOK*@nWq^MniL5;<GM9_eKeRc))g~P2wxB`=00U$Kbf%ftCJBc4gbI)kWnO!z@W@qO>xC5peLS(-5K#CMcUyZM{ClZtxy{;bK)x2P7PMje5+6oH24PRXa;0Q$p3Ul$o~`*znu$QG+&6r=@#<$_9b;_w3YGzMhAFsF%dETe@6CKVGG{IVExApFGbeAa2*e#uX^++t})|RD@?fJ;P})xIg{<pjhnRxv@fo78<sgd`!8ioEEi4ucMUHtf2<((1(Gy2}OcA549Jfux}>GoVnW$d4-PkOh_Q7kE3N^giI2Aifdil$bKY#0(grLy)RXUC@{&{%1#dlnfS&Ki8l@+hB2luHxTGLM2;{}n{aUNgy?m}or^NSJQs9h?aEf6uTHP<_`vlPVdX@;;K*Z((zv}B+)R?~I++UpUN1c}gCqC%G`;u}O%0SKe9@4N)jbm)YY}uPG_=e-cC`1e4QAd6=~>a}@C2zZ1c{cX0x*c5`){A|uGznN=?d%cl43INkc0)YocM@pOS&62XH|vn031W&_Au6E@FGd~i^ci+K;ZlZ{|x^a%$8YUN@S#H2^W`Ap$cVKiy*Q-LWWuRG1uCf{b6B#<o&Xpjrw06lTYAUwf1bt7mEM(>}9Z3Xwe;R(OoQL4D%A<eBRck<?1})z!}~TtU`>dd1s~yS3_7C{{-b*Eq9382fwTw1o$b?gBT3Ce>_|sgGAVyNOpvSj-isX&|pRQ)ksJs=C@HTVpMqeeXHaMht`NYE4eYPVaLRpDxms34NZM}Ufu+2k?=uL@plW+PMVgDZ|M}ly#WN$s^Suu@CE2q2Lu?Ns%WZldh*n1^O**GR2c9PwWt@6Oi(rIy+u{$5P94FL^9rSk^DhQ)W7D<Oj>?Tx+vB8SljIZUqstQQQ=U`m(5N7g<@=c5&t+9kwc?48&U?gid{*$J)?oD9WG97!s)KXt|GgjD%eY;f{MGW(9`Vs=&wRWLW6JqbPC3(s8<JV58cVuf2t=6fp?7*Hh4(YLQ&R{v*3=`&ZGGrF_~C}GoMW|%0Y4nPK!u<J~2y*XHIvq7GZ37+gp$&2|~0luu;Sn4|Ay#jy*g_HsmEayjSPuS!3>0Ef!g5QaMaX3YEkpKZF5<T_Og^$JRAfPCmt;P*553Q+)KVbqE(oI=ei#<)`5_W4TzPh!eI&FB^d>s3IuxAmK}HcJS)#dEsw4Tn!{Rxl1?$T5(!qcd!O`D~VvuPwelbTf2g@ikWnt+O+P(G^?_}^+YiVF{N=*)+?p&3D1TpO5e|jnTWXizsEw+?3QzbCY1ATqYVl9SU&Hu4++TWW+)$82DxS-x;_tQu|4~-z;h|y;Z9dafjy#EFLHpc{dca2I&;miU}5%y6jsR|ESB;6uXKvp7{Y7RJe&$Ory2!P7m(i*rk_%LaD0-EGd~Aatb_RJ!Mm=5GnuVDEt_rn<03)!bS973qM$Tfc^CB9MFE-0=gz!*)oNwPv3Ygiv}MXNuN+@07{@=;j8QCipI=MZsvQAW<hYQVn>C{`3wbqD5EsdzViX#pGrbZKoNrQ!Z`6je-4*`_!q}F2m(L<n*!5=12fY-&ai%8K;oXIzr%~TJ=`wI|2tL}XV{A^%mziIJ`}hXE<n*~4J&jQB2&c}?kpvccqq&p_%?jCd%x+z&tcFRWa5zD@?J<@Fw;9vWFGFf@$#E7B-ggb-)cIL0$j7K<P2t(Fw?h&CAH8Hn?4-CWil+z|#Z0Z*WcvW>)7yUF*11etjDYB^8}37Fqcmen&Dly!g1okmnZA@e1}@?s3vOG%n;@(MYAasMpZ0XIgUmA6FUHUEXJ9L~c;HS13BAvy5fNY~nXM;|Vm2v&fmuJ+AJ*ytldc|Jt3~$ClflKO@~si%BR{qK90vnP!=mWny#xFdh)n_V9oj3*YC2$0rs{30d}|``r7-@2It8$LZQ&V7sCdEoqEDK4&bLkkLQm72=YN2kv3;zby0m9*K9-MOO<as#u@0LC!7@*G4+iTADMAWm$SUsT+(zZxoNfcO$T$pAP}K&5>yK6`Cj3X{<C3ynioms{mDfTmm2uYTY?Pidw;h@>M75eGmPRx|<O0ND#s6L96Op9xK!+z1t|F|4F@Go}q$Y&FNK!c7O-dT|f#4iI5X3II&%<qI@WQj_Nde<#kDRp-@zX^6>veUcXG|^r@g#Eh@~qT`r|!Le;Yel&=p>lU@T(4?2mekE#W{=>TXg&{!1|JJIjxw1J(=5_PIFASTNha~-|?wj;G*PHUE9bOoy)tL3x$WM$NWcEB>Bpq|85=^=is6&QnmOGT%#=+y~Kr)qZ9?S*u};VBrF^eOQ)747cmgjh6gHR+=T;Xko;Ck2lZ+<*o)0WC4RStVqTw^S9R=N68D`0EMkN?wd9=r;HCkX&dJwQ+{CZrmsf2H?Ck?iKDAb%7M9>#k53?pHKU%^=y_7WMw<4aC!{)xd&|{pNGOgmw3&InW@MbMK+b1UKc5(l-uj2QgO3W*g7c2lwi%FP-h*H^hL!g=-$Zxfn2kj>8z_rnb)%447E_oDb@H63-9AiXHskh=x5GhAVX;e&pEv0Uc;lFxI?);3vXbh{=9%e=>OeL(cyRRG2pgfxe8N}vlEbb^xwqB;lJ%SibXapfq{7`*qg39$fh0a=j7euUV@tkfIJNBEPM{xbm2<ow+tk!%h3{lgB`im7z@LJ<MzBJSUP+Y+i9BQjy1kTkQIhtqFm!Ew;`4AotMWJDDEg_E{FAWZ45pW4^GUxs)ylQzmLNfeyvR{KxMU8Zrkz9s=v>h+2#acT(hacmOjM;6ia}1?tfHd9-W;K;_${b0m35+%b=t*rc>8QAB$V0wHau>8@8P+3l2bz&&kSPf>DEZKh18xxZF%#N(K7Xq$#1XUToPSnWt@e`Xd_Ag;$8*<YYS3?hm`{tCJ3QDf()bEL<z3X@}4q*8=8zUXK|A7g_4iYA&=}mEpUCT>${FKAVfF+JU2DwS$`Am`{vpu<Kk^x!(q(*53o68!(CVVFv+`kHu>7htC6k+A_T$CLrvE%l4z6$k~;dptbNrie_G|IAMikyY59MR#PQdOOhFPa`{sQN{AxSu{NlQ1#nZ*kv8~xPfFWXs=MQZEL^5Aiyiu6LoP-C1>3LZECxedt>h}#~DBC*;-YO=aqu*H$X=d)UEz~tR({2>Z?xjq-z}x@Dj*cykvx*obw^2FDtFOrJ)C&N!Zv8!PnQeNn*v#QXi&4wWCqN*7HX3Sym3~PY?y+LqRO#IW2uR?b<IqIZOvo;uqC|of6j!LHx;C9UiOpMA?9T_#he@jg1z;^c6oBT|df+0mxUd*bjHki%I`|+mLcuu{2|S3ktH8&sz$a*M#D<82Kv8P$7GdAknCm34Rx)t<%<NqkY82)}7|h)F+x5%y58A;&+hU?mCYFtSQnd_L&@FbN%XnFQhxwLtrjbrrJxI`uwQ9-0l^hh2MqWx^Di@efj_>sNw8xF_?MX;N3n;aLHOools_#1jS6<MZoq&0ZDh=zzz&4&AoPW4fWhnfux!!#;Ud=|-0$X3}W(mwsFBv*4QSnMKsri(a7)*RmX|9xT)Yz)hk41qoR#`IJ!&lV}TV2AwmO4p)tM&9tH|fmir`%Av3}zN>DB-FczLvDNE(MUO4t4J8pxRK^a?(!d0I;;xdYi|Z67Ypx)U3gfEOmOMtDn$%9Z{fJOc5k%!4Y@Qm+HJ`j3pawKDxyyd+IfcPzqqZwsOVRUFE<xM+|X1Paw^gEQ3XRNmReKK&5u;<6o#)m#)3_!lvtQ1t7Qu2>vvAwH9;=w2Ix4KKpZHDo%lgcS_xw&il|h15=$Sc~I-!T#hcjJzxJ1`H_G|&iA%Ura2Y-F`!fM`;j>nObL@=8(80);qOZCP{=8=^qL;MCkBR&S69mjhuOV<<2A1i#m;#NObze=AB~y6R15u66&z50eV2Nnv(BgMbE)Ti2y(~?=@j<7o#wqgQ|0MRk#y6*fW@F)R`4O4U<0AjWAfFio4hz?PFou{$arsX^ufg(G6>x0+kpiU#8l*Jj;~Q&#pi8v4gb|+vz^GI&b<r|bi0kUYkjuMI=SR2C~NA<X{0zcLaXjq9g6U_AN@100izP*z-3NrAh*zNoyB3X2a6Ny>@6`;UR2#Qp*jmHC00;UDR{t-v;Fy`Mt}}w5oZ9*kAewp&nbK87;y$R7^5!^2Q@0F&Mf-@J79oj-uHQ2dYMcxo=N|bo>;F!EYV27e3`O~mIPjXfK)Zd>&z+2eNS^!%I{r|SE=t<UfmVd1V(kQA>@-4aL=0&OBR?3dOD{a6nB@SI7$6Ov%k?8iZXLt(h+~x0K!AviAI%8>h-i_oxnX?=*3b5Q@ifGm9W4M!!<;SqS6{1M8qY_v@<{eH#}s|*L5WgHmf??hQE@b?6^|1xA&)GFl0<IFk+jz?mi9|fWV8I%1#?q=F_F<lEUs}=iJ3h=y%NNbuuaM+KgV<p_|pwEDk@YfA0R+jWmwgy}5VjaN#t-T8ssC5V=W`AQ8Fn!~p7UB=6_h?G{k6tpODq1W4Iwy1Q9y_+^|m58{Y(=b@ChzF$1pT!Bd?zymFHN>h;X(WNoC13@|k+AeO&CTl}3b?-QI{6QkS(8dI-tbo2I_TQUah|+VOUWoG;_uQLNW6)rpWmNbjR$AF!5eUP1#>3n7Pm3ovb#WZIp<H%~%+8^6t8`rH4y6}zTYlRT@1#_6umwa@kVL*K<c!Mr<JpL-db&af;0)cpChS{9V5m(TsJsv}ltdzyYVhmn_cOu55h!v2Ql!}8jU7#X%M$AIA}SdA=;PC*KK1-)^DEi{G1lJ4`;06+PT-eQ&7v{DYvy*|`8Xt>C6GrO96nxn0Kvv5ck;On8DsgE&*;c2!zXDdz}cg|)(F4nE@TwnU<0&-f-9EDwBv_}O9>3aq-Q%4q8ENh)9KNu)Ctp<7H`Qs8!Z-8^ai`Y$t*I5IsP+3(SFka%AhU=QF(>!P;XRg?f4)dr3R!ztonMKX)TZfuLM|BeH04tGM3N)I@dWs4vCU%7FdxoA6IL)Jr6IV@*}M>pTOD-dvgM@Ldd&NT$x7$ZjaO!X<DKK|0}13yfM)b#*vf^_9`_K-vKS++yileF@ZaNq^uxe4G>K-$R7K$Sqdr?<pI9-Y4T7_!7&fg=LqX-Oy+!R=tu<{ERdopWMN!;`;`8%athJ`7R8=@24YwF(n_`!1=g1~%3XL*FT@uRF(lcuC%jh>IN;4O^XI7j1g!#J;Z%C#NJK0D7Qo%XmB*5|H)6UsF9dIv5US{DAjj=r7?PJ11DAwW9AwM#j}a))D#<#$>QijHCd}y@5H|U2S}+XkEOPfdhE&%#0SN1Epm&q=GLoR`LVcP{EAbP<S#kIm`$)8fO%&7^B@<~4J}`ki_TDQbCyz-Q@GjPJq0^fNQU|(|!34;?sMNES(qqmIjx+axw%jP}W=fTtb$9z(uc5CnP4z0Ub`|DI7#9IrnPNK}fE@px=YGn+c26BHDTZRUl4(dJy->w;bY(&@;H>9yBOMg8bzs_je!9k|on$A*TWtr_w*q74mQc!8CE=OW!IPZH&JP5xPrk%|CBCS#{xBy}qcn_QHl^IJ8A{o?!Luv7M~ImeF3(BIp4Oryk?Q6w#zk(BCqRuW#O};Z0ga-Zo8@PkmqcAp8VhJ2EsR1)I{}5QGn_CoFc9T{K*cbpftkT*24{lC@C^iyiYad^UO~GU&G2`O#^V-}=$%y2@Qg_S4qTv(pps`z<o)2*(0EvkgG)TE_+Edu=i`v@0ez^BeIUvYg*02yvbgEG&Nb_tJm@;x?c@T^M+JGoL4Fr71rEpX;86!2Bj`9TkebF$E`~2ro)=gdk#!y<lKynhfUkep;yP$C^CzR5mB;cukccQtsY{E?mZ99vn|#^5cp8|H;+3c1P}utz4bZ6aywQoeq`p9I&uR?)11%%$Z5;g2u86(c$#YvHu%V-;Rb^cT%+;AAG3#0dkpKWH?;3#^y<Ko1HMx;(N*}$<U9;&LMNUiw_Z?U=MHfZ56_w}ktyPc7k_lyv8Dg>4_}2&cgF?R*mJ7#GZ)p793Rrt>e)O#L^Yif@Z3=42u9;GMmkMO5`CNN0x>VY{!C2ykIxr&#y3*Vcc=;&^67{@fkS`9Rf5tk$gXF7kUq#hh!j0ehOl0FvBO}1=8Q?9~+bffGLCU1Ip7p3_yRh$=oFk`RR8JM=)qj+La(8y4-ZhaHVBr(sdpp;b1-m_6c69jKX0e8FUj|_u++LZ=0^0i?FK$#$$^ZhWUo|BqJNLHJ?j&P)izcp)A1n+B0m?p_`zs8?mRn#I{4^ul>3>KIa}i0bQrH2LLdXsm&p_8i7th-9$Bom=iE9Ec0^qRyNB)s=U~bw@6!t<0;OgC5vF9IsY}wt+v%bZUGdcjXH;W|3pIBLBy$XARhZ8u(5A_qFE~nzl|N9$5EF4{GJdKx46;6cXNL^7>vS9)%7#Z4Ncmz!(R<uska91oKnZABD^hvfqKx_la+q-i@5+*U|U*Y+KgARjBC5}>nzaJT!xIE69wvXfv*}>Gb{vJ`js4~$8?cc!W?HP8mYUVlu$h;;QxIj5*h0h8o<64&spC)tc)a{gqJsEj}DQ>PlVffhW{R4Z&<AVP}f$3smMk-;=0wwu1Am!fifQ&c>x!q8F-QOyAYDQ&7)D!$z)+BUc7fAvxQ)W^~6(rUD<=I?!cYszx=&Eo$t=S+VT~PV|8U?fcPq|QZPK|SIWw5Oy0Kg20xA%mB?QYfN<WmP1n<aJhh%*Y!+R8&@3!&c@Nl#W}ND?A}28DEtk6HqYTH#g&KT^wPaDGyqmb-tSCqA7ia8p+5OwZJA$iE;hMT;~><U)gngUYkIpm=Q(8|H?+7f48>;Xu#*<7C&t2KCa)&J9RGbi^lzlzTvvtut?^7OY-xI4MK?12vb~P4RVyzQ$yyT6X#5o~n;~1x<YN=#{US+`gh|)3|`jW7N;)jO>=vY4HCzX|j-g#G#>?d<HdEY^iol@LMCHTm2W32^o_nk8a+ydBQG-Q?4d)GIekOS30P)Lh&`P2-*bFuQ*Kak$128!07A>;}{EBqY8}4CM&}Il;`YL*j=R5$T?LR^i84lMAPxJjye{8M<*T>d_6yf^E$dS#mE!&JFU#1QQeajX;ULJbNi@2eI2l+7zlxGuv&PpR^)lR0Yf0`a!J!C52^O`a&^tDLn%|*>^b_}Y!2(l-X`#0+AZ5mWPtEMNd87v@lYk0aKjhtuoKi@C^vUu*UN;?ro)tMx6S-aP>3ynD;!0TQuk7e!=m+Ff6gi8P`T9UgoCJK8ilnJ&}u=4#;eYTJ<2{Ne29ROq#!#T;tUUDbHorVltOidol^+Se-p4=dMeB@xE`n$2{(csVFNp3--`(xQ|!~a|KT!2zL+gIAML@C`EKen9+Cr~F5W5n-Z)P(3mpYi3h=-F%mj&VS)A?f?Ej_RABA*!eH6TiEhJqh#Ab-Jx`tSrBaR~CbZ)`{xJ4wW&qI#@X}5>OXz$3qFe=#m;{k^Yqa*}}_g&k|5oIO7ls<$(*#`SKOmv4j&-&=V9)VvWm~%Uz{atM@$32kIddJ6d4iaiS6zWX2e4XIb3KJ6Sx7^L;kFis(B&<4!r(6XElq4(u9lIp7zRBIX0$v}!5S$ES!W11=ES!nrNY^?UBP-nlh&-g4ZaLGN=fK4ws&Y;ACJCDm$?`EDA@a0|)%Ilz>Izy`MN_&(wDgBZ52;E!wj<s7#u)P8(`~GbskL1QN$vsSg`eS5BkHNyn3`O7G*As8HZWkQlGP8UphPHszl*RniLF`y53|8sK|U?3&G>*aTxR&EKQmpV`=VEpRRdyogEKRTTqf9;|Hey<T)_~<1wa5%(@7YuLU3IuzGVyPsjY6VL*D2Xdy=f$p)dg<%FVv_Z`*$k?m~E_IBC#X3HbYc#&D}C%NGNJ&aYDxC9?{6J~SrOEwP<A1(*m~g^t*py}T(+nHedh*riy%2qT?ua&fxl$sb3V`W#ejMPjiuBHub0!!HCw$?D>e+09V>pj!rB$^yd?1ck8g?^?`3G2r2Pt{?X*9-p&Lgiz{S!s=aoMkPFp)QJ%spt<q4TWpALm0%U8-j}U}mRPd%ZC1LYD|zsaY1uF9m9L;Xto0_$f>wa1btvg5ZXQEkqOhQJ9b2KQ(Uv;HCeEa!ver&4>|!Ivn67n1f*dU?$=*7;KRqw#fv55kbL-Me*9IzZJ9D0=cMW5Oz^XC0dcKV44LVzw-v@$*S4*SnfkMvcY7+uffsf7P{f}7j<;JQR0~WY!$N{^IQ5_VyEq#C41~XV(=JMauWQC6xt7I!-%;rFgd%aaFWPX0_W#4?8&Y*x{fQ&k_E=aFiO=4Llo|QLqd-{_P2afzzVr;mXdcLZo-Q<Z1NoA!svk?8R%29l;Le*B%C>&*mNK5PHkKXOJPq1;Ab*UeWH3{AfF&iMiWO`i&AgTJH#GUX?w}a6w=@rMxe1}Kfk-Vqo$p5~x3lSW-tN4;RifrM(R{47KM9FT$O-F|1J?AD%GKH81ZvUTY-^fEq8;!PsjvtmXtgP!T9vH-Z(6Ku{y%sQjjb$c8{8$s9=PLd*$vXv3H^g+z9#pT6!7;x%9xYD1WdcVM0$6VfpWohQN@$7YM+7)wK|U6|FPwdx?MC%t7@-0KN@76jMe$&cZKog(NKVF=#XWY7E)0HBzH@?|aN_zZrfm?EFn~4WBc@+C#f%+ln21Z8?n+TNLYp_tnoAPLgyWG|Zb=9N%0)--ZWw?AvqCE2Qrkttbe$p>y7E_5D`7UbHVuN#`UE)<V`9IH14QhJW%UHnrkF7><!flHGjgSUM~E(iV@{!0!V14>i)kB<jVRJ?+!-$em4dkjyz5Sdw4EfUQWOu6$|gM=23wRPSU=1FI5|)L!$&N5uP|uqI|j!i0oH1KWe`r7*gl&Y<62n8P4OAZ?f?d5GgO$q)b9Q`j3OI!KOi|uwOO!AItULJVm({HoI*MOfk{gUOFTLY-I%cVN_8K)@+I71-AS<Vd3q!7^BD^6&k%uG{o(@@D2iN45He}WrJ;~N!W{(uM!t~rW(G+M%Miwcip!ncI5%R{7dc|ciJGJVmU*f87;=0^PDzx`djnWp*NLxaXG~$AHxu@6;+IX}SkZKXS>+#*N!mQGzH(ynYdtLHn5aRGF1X;cd81kDzjaGs$}wjJR&cpWzwuc{amoG4@XF#Wj>3TL5$jS=fu9BWdW=m`4*owUDa}+z4c24V1dGQsC^`U+(Ze_fU}l_Y2o5IY%d(^gRVrN&4Zm>s?j;i4(gjfKoHjRn@2;~$>~yNA6D(Y+t9b<ppFUsuuBBYQrnNrxp1wq)Pqqt<R9}8fsp7YIt68sSr9duf1uN3rf&XQ|5$(VLkIak1z3V2;F|HeGOtVSAslyA2Vy(rNmdqrZP(;G0GR-_=xD^UGM)<`!>ME;g&b`zE!V%%kDr#sDKQt8Wpm<;V<*Zd@b@P3{M%*L#KO%8(TSvKs{IuPE%yiQh=$}BYOJm_1Ku>dR#Jli1_hE0Y27^Dt$OG%IVCAdg9F6#HbINYW-EL*)Rx8TK*lX7t6a@F6b}8!KLH)hR-^+JO0W*Bdv-Z;`M=MZGwmQIMI<csBBHXL8kVtdTP8Q6{ij5b*CY_N_1q0Ib57bG=2pZ$YzhYtR+Ycd+O9$3Q?SxaF*F0~ia(PzfJ(XF<t%y%RhCJ&-KG+>Qw+9y0xVMgt>z}PQ0(yA5{zrvh!5hA8t)aP|v?Y=Gyf*qZd49W&(2VVx&L%AlM6Rm`+Mw#QVY$y!FyTqoVShCCPqjH{|A;46m832@In*vB;`{)zWPFV1%*Qa4Aah<`w1k$js1v}b(Yx*q`9N6DxJxe`!K$0j^fvqf&DcX);jKr|fEG9eG;rv>%ey3yDY;7+Z>Stfh_>#ysb$wk3Nl5Av1^eXuNZRl^Nm==WMD+}5TnTMI~g96Dxo1CqF76)PS!4#*O(utC@KP}FupXHK(r4yY;h?*u=@WoId<TkTW>^1a)edOffcH;yCA-W7ErEmve8}FK!jm_VNC4ZKQUisPE!#;=%s^m@Tt(3Ksk3C&v-~MGlW&%`$CIYnRycBa_KvH8UJ<MlM5{2*sikqW9FCO{6Z+&iu~YG9Vy=4)n?SpX{@C1Ug(>%0>1k1Oy;773ygxR1my~2SqyCZO9YDt75WirzPrKZCXl@_0e6dbfXsQTlql5UXYM%v2L4D*?b{8)6%%!n=?!qrP-f_CUwJn*^_|P>ZU_wQ*M#y9lu_0*rEtUN(OBv$2*yZEouyRV1?gosO};oM8SA09W?gPnZ`L}{x~Ck+!jg>&{Nt3|!vB}YdZ6O-5|t(srvky_PTLjuz@rri$&`=<sS>iou?bF^bLsuObX~H?>BJhE5NG%A#odaz9*Of!sT1^vU?{DIz~B_?w2F;qa7_uhI9^+-gHw>EFPLOXy*<eWrZ5qLY7;z+xB(@=#R{nw)cAkS1JG4x2#1BD1DV~_eNKq-g2pByE$0G?F{3AE(A|GiQYASFb2sz1*Y@^>F_vm~)o12pY}73vCuGByhML3Z-)MRc=5NW){fJj;*A~Kp->_F^c@Tvr9xhqJNAeXLs2?FaLl>5)OFaSglJzN*%rUaYVD4uFHTDT{7}F-;I-x-oVg>oRjHCK-UQZx(2AR`WJQc3~MkQtf@EOu?z>SGK<{YNe*N6Xq(-C|61DC_GmvfwP#v@P2WAwS^!?Pic?oQ$e7F808;+DJBMnI6MtJdeS`R|*^#d(m|!f#`51hn?)U1Xt^e3C$$S{_M<kZKEUZ;@>|N>5P63~l2F7C*Y0!PNF~L@P8=eftS}K$gJ`kF=fnN{;s;e$P~gq)5CCQZ6N$&{M`LzlH@LoR6FCWwkhbXGHFcl01~`P-A)oj<&H{C?y^i=@_oc6Tw6Uu`;!ad1r<Xl!yn~@i##Rh<oB*HitlUz7cL_gDx=}5UH(NWw~Q{XKU|T=;f*Zb=`HJtu=$XoL9&CSb2*z8m$lAA~O;ENtL*N0225CGo6i-_cl*NR-4_{4Qi(rUfZG@<9<n7+pp}X#VVFAe2Pzktkexx{gGHpg9)*iju9OJ<-8b8^oKU5=2dHE&G=V~D2GclG6~73w*ctEg~do!@iZ`>S!{%vTXXgly`>i;`=f}3;UrD-zeI!MB@Q`q(4(xeeWmE4q{*c`$VK~21K^ecn%i=W9;k6b`aIsHYWdZ7lrq4iYR5>KR8&=v!af&S{8{dr%PZidoYW9d@P@yrs6-vrY-OzA<>-0)d!wKmN!X1dd?9gNO`x{MWCp5Z7`cC5W{b`eOl^{sHhYSuU;Li~`u~o#EkA?)xG}BX<u10w?xmRYs0iKr!LSAz80KH00P6l*fl#wyFI|0txd?j0KTO+<2aT4;4$1{FXf2y%8Xb7Z?-gw!z5)*5#+d3b=Elx%YG)Y1K~Ta|N(raKeVw2sCHL#JoeG1yge#ZgAkYc#tEJ_>3D5;w{w<eBoxdjXkC0H^f)$_3ZYO)V5vOAtRreeRdDm0;2C*SF*TYpCFCG2iLpx^SjCVK<p14^d{nWYqR;AN<>?rV}`?=gymrJI;$#fM=YItr5Wf?k&q3P^GnzH5}-`}W<JogIo8p;$k6_X+RY2q7?GV=xt@^PMXjBuP$%4!Ayu62obZ>?oK6?<2WmIrQC``0Dm&cMOrKX+xeWLP<mCVKW7_;ts|q>}n+5^%L(1v0G{P`*+tWAfh@z5}w`zm#QT*!MVBA0;GAqQEp`DuKgxEA{>B?NCX^q26n8k633X=B>bUEsG{7u)a|y;z~xpV415b9`Indw(ml!Y@ENsU*HqEjJywI&aMW6ub=Men(oezOb6N=Ew|OhrjXoDmnJt&hEKh%MQZhv+?s1;1`qZ*tBuW^yu32k|4N^mG7u=73mplX(NP9P@&~vpf*_$cDQs5PM&$iE6Mw@+`cHtK7-w(w3BZn-dJu!{4+Hg*DUn#9Q59?{9J9sRAFS<SQfAOT|0>I7ZbUNL0or!(32v#xyG_F4<Pgyw0#|Q_<62x6MFPB&HD2iB!HO~zY(pFZORu~!5tCh{G!ddC0JFqD9K^d1i|;I$@vDh=E;ICSxw&8oe~pa>Idth7y?o3}i&?mGUf|p467}S(m@rA^#z`nFBB&#f0?lq`aikA<K%-B0P*jP>$<%Gp$JdQc-uqEosIZwf+BA!}S5N^5#F60{ohrKxL_fz6CzlG}0n~9|Q(~2b7xyk&@CAwrMLv>Mp^CJ$#F?l*hO^sd4$j0O-|CAEOsCV133^SPOYdwpKkns82@aJmW~z0@1y5Pcq7R#nkQFflo)@Pdcf|5nlgB<-_XGd&X#f7B0x6|cLzpMJ9xm;8rF|4S0fi=u-PdACDg>SNcBzEWUdFiapZ8}-;7)$(`tN0E%Z%csrp5p@XcM^gQ~qAh#U0SFb(Rk;z;8gOZ!kiX<9G!&_&+W67Z-HS-R44URY19*S8>iv+qQ7){hmYa0Zs2AXDP|z$jKX^i(HIH+ope-^IDqCE5c<eJq*WqkV%G`1@+iuC)UgPPr@&CnwP^~Ur}Cf7JvlnD0S3`FYi(90yf6(1VbP*d}TczwB%E^IlZ#CvzGw`OIZQR9!)8|BPEw8?+LbU%aOFVu4A9u?I6j51^k@A&tygf0ob4I%YkUkwFRPqw3*yM<g!q;?FRj0Q_<PwzXW{_UD>QbfK^Dw|5oVK`U5474#iW_Ydx6m?o-7I!~P6&vhM_7E8*>l!Q&hzwV)(;sYCH~{7iM7w6C(Wrcvug_5IoB%+KkrZ}2ys1AMWbB<)&uGlNsUp0@UUfHKYiTya18GcKcYM-b`L+G9mz;WgH93$;ooFe6jomaSUiC5>xz)a|;?Q~-NuaIg#Sr?fp7%uBNBU|248qg`E~u-lx1&}!@1n*q|Dsu7zy=DEMbB<Y|CfN*>RNw=f^*IppC1-N<b;%9uEu7R*qJlfkd5mlPhlNv=D|0;UnX|qMg3mnHF<@O;`6iS2=yY`zre1VRN$o(1sa4|o6z&dw<G*WDk$l|B0X;!p)04sd*cwZ^V-S#WAmlo;$@w{OH(~bh-oNVf9!Lg0iA?yavejc|Ra(v$h2N*bz|4?Bth+Vjdau|gPfYjvxjthdU5&EjSi=XOUkIWKC2<23hom`@o7MX_*X<xyg(%uPl$Z0wa-}dlSkh-7_a+U90b<)AQ#wPS32?{p<_ztW~Gt@{Ws$uN&l=lUTP=c(ajEvU%fjVS-zgW!WCUBuZF)euEh57j>4)zUYdB6yoge5Pl8emLKtjlrI`eiL&8L&WQywj^V2X%u-erWt`f;|lxp+gLOgi>*>c%L8h`h6n^?xz@~u=;Ri7j>z}FfHcFaS65p*#LDhvU-Dlt=y|4`Rhe-M1xjb;p&2OBqM-`6Ah&VS`Zj9uL}p$BdGoFo5Ltg%+b#&r!E+FM4d~-A*^d*PC>c$rH9ZYga=h<i12O<=>%asAen9@nV)d_Az_$MhV(<FsW-<Xg-!;EMZ}d(*D1JOnL-Ykvu!82?lkaACSyZ`fmC86oC`H<^gEo-1R9Yff5LM=E($<Fzp#Q2TiADbU}p93yIm;IIuip%Bnog~hK2&2QEH>zch9ep%Q14U^H&l8Fam=&0uUPnG#8FRr&TR$h??^SS`3<l*;OS<(gq(DHpqEM0WV)*Yn-saRmmOYMZoR@6H^=K2DyZx1woDn4%Cq1jJ4<sqZMmLqsfS#+`68ytr%M0qT5LgvNNu`Wa9-aSdyous-)^k#og{-;0z3&82ocaEJ&(d>r=8{OFB;*(-_{#I%eNpN9<QpSKGw3j;wcw3{DRR3RhV3P;maCF9qYB^1ymM+7(hBXmQx>xk_)kBiM?}S@(R=aF8MKted7VxakxEEONgYda*aECbt=pPddD65mIM5k@AT@*Y?*$vu{})m5nY~vhy)vR;T>3W>d&Vq#^55_YBVKiv)?cYM>D#3HW2V*kgFkt^(}5H037QgqBpzku+q;2dh=#EBxy1<~0ssZ1o+q<3Rx;4oU#_0C&U#+Unqje_h87`_1%*czK(jgh>A-N19cOU2J7iOe`}Guk0la!&qRVmoJ|1(&3W_oJE&ZuY_?QhL!883As#YFl6lj1#nsg1+3Qj=I}1b?W7MFeG}WOkt8BMclFU)xWnL5=igqIQax$IbDgrdDU$PIAU#nwh7ex|l~E;n6Ct?9h%}TAL}g2%SUP<~o<a06J)PMAnb7SP*0vN9sK}$sCEemyl(k_bpR0$;@xGM8Vbu7X1>5j3O+)g5Ix8ccQI+JxWIzR52e4e_6AID)^m4oOS5d63w0<OMxUs0(vDBdJ)v*5X1wc*51G^VUw|0qeENpJ&u~tC)0gs<U)rj{=%-MbxO^na-3vs>&nx?D-2L|BdG2rP-a#(RSh18c3wLxF~JAA7K8q@M=ptj`DJ6Y*bFagb(-{d;tc}yzdp@zy8A?~XpG#{FjS<>2*7VG6qAPJh_H8A1o<ure(DV^hAwwMk+l1go-X%n%j5qIMfU`M!&zxkz$l0G}hG3aWq=D<T(a1iAh4uu1nyD$6-$0Soqipr2?h<zvuvU8z^gO>JE!J?`a6sH<s>|;4Won<+LMw*qa!+X($bCA_uV|f5?$arU1+=<MkMonZG|A1x!w5<jtbpza@s?8x&CycK>O1s(_atl!TSBg<|0=(L*XD*Tv#r=CKY+pBKS2w%F7*ZjW<90AZdZz1Btroyg28#5-<GpQq*Q<<9j8EH{`Pi}HFh?@YV~Mc68A(3gV@p^!fkckF?3IY*#j5n_U-Bv;et`s9*}^6D<#?_lei_6%jAw(nD$rc2(k$coOdf$vVg1ws+a5HX1mym1-Rf5Vcx|${^Lt%`Yso3G_9Jg+pFVAJ+^RB}uMy|kBHi8R$uWJ!9!TT|62U>~(@~U0(SRa!+Bcm(Pc%o_p&9g0TQNY0T{Ql(XU?^43D}$>4S4(s5K$OX2s2n#LUbM2lAW`9UxSdtbpxCUdXX1JyLx{2HGFW2@l<n~bX^XBA<Hz(xYBO5n;7iH%%*(I6rX=-g<e7CU8S@{vb$-_Z^4Zi{9}fCf#&TfxEiDxjW1KxO1+(?s8Q-&TP~V(x+l|?7R_tMXr>RQW!pA@29XPNPHm^cqGfy38P7`w1n;xiU0u`}G;l0Hi^}o>wO-tk&p^#vCAT5-=U56sADidibPul1k<Q0}W=1f{nQ`8GBMTvI<`H&f#zZQv{`axx{|)HjTXCCT#}bZln2=9hC<-uD>t3`t%dcwh)&yuwr$0S7eBRde<W`iWqGiyz$WS;GMFc#5<wSY<Yy@cbJm>}az|Jd6ceTpS)Ld_2O!s6+D8hADSg~%rxywda{jCK1XOL(0Jiy&6;5E&bJEil9j<uURbf8JlVsWv2xosI0StUsS6Ilk^^BD1uoR*NY`Uo-*seIIO&=3%28UQ1Gc(D8)vb%XtvHeD}GgcdA#=>!%)BBrCbt$k0${LKt(iS@SkX`W_H7eYVuGh6s7)_Jie@}`DlE|qGxqVy=n6nH^6v-F)0xs?h&aA#ulUY^22nVilQd64ZI}>9ScSEF|=t8U?82D^4R{!O5a#5R&*`O7I2`uhCh|2(~FtF5B;@Vx@Y;>IFYMA_B-?H3^hBLch!n;Xf-Rz`p{YXj79h!K;nz9((e8~PHVA&pUy{Ju*E<7K6N0!9+SaXtJy+O^`$r;VB7{rnS0`9T&*HqEE5*v1b(ZL}r#BZ>JSRZIz^-c;yS3<!FbyaS)SkR+_gr;QDsM{EEzl0J??9Qs<MvxDDeKD$*s~<>)fFRi(q}{_tl3C_EkMY#h)TwfSQAWZ0$(0WIf2v0f0tMesRWN6SD?#N4mBVR>fi}|B4wL|eLV|R0!z~QeHQ6(uySd2Lm88+e+o+9R)a4>Uq6DHX-6C|ljy`}+<n1^|VON{k=S*Buge)^lXcw&OWS%lJF8kbZG_Q@wD7nKAAm3AiW#o6KAs?^Cv+}AfjPb>XV?~niUFK0|US8~FWClFsgkh7HW8!jowC^X>$M!Oxfz0EXVxKL6Z?{m;)12V(Kx<&CQDD`cxToKuA>KnE4|gnT(tJK&o6%h>0TwxT&pWRf@=!yI07ko>oXB;DyR9ugNMJMuEgzkLQ6j^Q756xwDB})goWb5*X^YW!Qh+B$rhjoZ>{KO_s73!8dAU#`1Dk`Ulw~Mn(E7<IGO@nD*C2P%(Tduf0?V3A@s0LwK@~qVsl!;6P-IZe`-8d_i*`ExX)89gZuQ9@JuTLBHX9Bn70M}qQLRneZkdcXYa4|rnk*#UC5xpd>W5`FGx;;qFMtGvA94UnQtS>{1>ti-2aF9mzS*FnL`Nj1)zE@Lb8w`;hYg%9d)us-u(WViiiyy%g%=#ff%2~)K25X%C-!#{dDR`V1zSK?gW8ss28Ycc=#B=*xlrL``@07SPE7-L85S!SnKAM>4boHqTCFsA0!8s8WrN;coEAG4)3`Z)ttE5fGN_2m<4+;)SHTA?Y+UY;9MC`-G}F;^k2^C^s>W`vL`b&++?yI2MCer}rN*0tkW!$NAAWspLxhuu19``-OJ`s9I*4lY0A29Yk|wwMg>a67ONrVZ!Y#{f%4z^dd=+TSJqOz~zoT<|E5O({la9j7_hv?0^9aK@axre8g$iC|)umTGF`fb{=37u_Q>eC$p+Z(37l`NWp;j(qsd(dSC8br!Y*M(#czJy1S-uH4_m2bP=#*awlXy0MhH&56r@{{i{A+jFTxJZ_cuZ^K)tKbn$tGagPL;&1=6>N>`6C1B^A6pv01{Sfa&B^ElP=iyukQB+r%6Lr6H^eoNx_09n{J$Hqof1&Zv&}nL25%C`2abLK-rv@N`<CCn@jtOqcl~x>6K;_f8CohiUEJWu`R9^u8GBNnZ<O&@47@0Xa!si!y=|ayJTUC)r9Q+;Qof}<?W#0RWXd6!B}D;&ba;K$=}l}eN8O=;xI}z@UI6F$d1Fp2KtaX%F`d~K)Q;U-KfjOekxANm}Jrx^uv@aQ(+V_$6G=FH2Ttdz#+8+U+PhaQm;^?i+cI1OHN|rQF$8mpszI~atYL|AUwl_YW4}a6S9TDF107<-EA0#XH0ZB5?)Xh^8s)cph|;I0>S0=No_%GAn7atU9J@#6ll^~{3Wp*83Tf2=g!<(-;LdtM6H>SsfmTO=+i3hySJ%bG`OU><u_hF{lO)Nz2Ac+9g5C`l||UT2v*c@MG>Uq>{VId8)-)3X>lSZJduaRsnwqp3rU`%#M44lV<$<-p!M1gF!Y_Jygkr*61lhh96^xUnui$l>0z@J@fF>LRshNy$=9fJy0Ps~J>56;GT?(j%z?h9=Oh-AO^f{L@~rhKV9vec%#c*?qMBPEggU4Y5SQb?r0O4f4}dR0dZ(5XfXI!MlRi`HE%ojtGwulX-)``UE($24+XLH6Oz;+HJktINpJy%WEW@%z0`806WR`=K?iy3Pf`z`W?5B+tt-=T`#tB6}O+Pe|d>mqlexuCFk;>R>a#Wf?-oTMGNsvYWX1ma<;<oA~0#K5Brz^!u(-QxFE>|uh_ZNSxM)mSps`y$MXrxq-Y^+uUK8llT2IW~S_+{WCykdFDdUHME`7=)sM5f=~W|&D;ss{If3GciDs<KS{p6NuGom9K2MM_y!^v6+cWWXdU0I0^C`G`&v3F1@D0>5{OJdyOxoqQSnQqKTKY~LSdg%skd?9s$ZBrO%6o!X4(HwW$ntFqe;({4pI25z+-#Z-L`N0Ml*#9VNtBFrNbMh;fCio9B&fcyI~`J~xJ-;jR9?RkYkVAfkUK$Lab<q@qeolO1gdN`y}WJVOAQ?XF8bsPG-u`s11Y*M`i`dzZCt7$?pG$MkE2*nA$q&BbtRMBHLUd(*_^P6Tqx*wSv^{N_wz~xUQ*Fd{?Dweas8}tLwj}%TQ%YjFN@Sj-DebFf5QkhrL38gF%D|uRCuIqFPPcYR;R-m!IK0@^L1gDQN*B!-aeQYEB$~rn@KaWKVU=9o7&X+HbDk?bge5u4a^r@q#f)ur`+8LON2gE~ZIeqN*?|`%Qw^GdsRVVib0a@H`UFF1XMP$W$#qszD(YmW%G;j|l?G@9X+tFdfjsC3kACS%X$0Pm|{?H?C@Wz~BML^)Zr3kY6Y)jx^)S8(Ie2dBrmww%^uH}V0xrF$v$I87wi6R3|21hob!6VL0LU32hU>UBOz&}b!F%5MXUJ4`|&BDG-0%jLbx?8MLpU7{U$}K@O2QBa&Xi{inI3^o7!$k>wlAP<xv3wp&O83SQ!HL$9Npmy+gPdSh)@H*)&LGK5$=)=-iyzX^S@5LBAVC6dSpcH?g(J#AEN))!{(FqtKZs_VINPIUem>+#lrAEk`J{(y5A%8y$RNr`VXj0^Yj|`SV!Nj7W*?<gcU@GR4&LUa$j~OUvfM{9<<ucP_03`QJg;EosUfCfE!$aaQS9LueMepB{_)<D?!0|$PYZP`88RzkcFvP1wwi^T#@jijXtP?VeQ!2An4rGqyQB@_v1d-I{QZi_7tiK#0^oEle(@K7`%OVYX=z)DyB^sBqjA@F)<}uFl5Zh|?kB`*-m!k1VE+*8$0!MY-X|k2NMlH5kFy6B4R=_5RWFDz$+j|I%v8j#aa?(yupo^`8iA#&on%hDkdPk?;}u2(C-WmVk6G6T=~er$?!zxyVjH#c<!9dK8dsN)a<*~z8Z&@L4^Zj0SwYwu)!HDf7D}LA^}u*Vd?DWWdzgu4BnT|+ST&RbA8UGZe|sc1$mG}UlSy7I(@4+@I(G$Gb)Vo3_5b0}fy~_Znmwa7N(akzk~_1M`;%w%mhL<n(poYJBt844m%wD%_qeoH-tK}oXVsQ1Y9L~qW9`ITiJ+yO>jfy#3ZTO*&<N=5<#zH93#N2$HpZ4u;p*4RslP$(k`s%fIO~C@RKm^kmsOyhe!3vGqex1!&0^4?VqBD$X??a7e;o$C0YtAqNicp>okB&%J<Ytk(_tUDGIjH8orzxB@*SrULt2tG<vswMFu(&N2`KDentO|Pz6H^Ak3UYo^5wjxbmevr64V0Z0!FC4t`b#jt4I<-RUor2$5TfT?6xAr2wR#I2)r&~;IcYi3GjK9i>A$RF3V(=bMk@D(;BE>m^Ref?s13jtnx2;7}u9kX&<xX@upQF2wR-1O$Kw44bFS&{s&lqR2sU$)^$Q#R9qtK1=?CAkp0{idUYh4_p_n~^lhfuYPY33BAJ){aCAQ-Se^ERC^?<aEh+Rv%^q(mJLK8OY5{(m9`3k+cPR52|1l>Qciy1Sr^Ck^Uq+)N27*bVOrvek?IewfN)dbWe}dZxnQSs<nwmHDTy>Pa+}ME!#JOHY8bTw&9;`eHSSu1z_3;OA#`4!KsRD{E6dVL(TBa7ks&0aTytNJQgrS!iv^_KZhNCke$IHfQHvt>CoyGNtx;%xnpAgLvl94phvl5dAz-Afz4<XFI^I2u`*#FAo>5L+^pJ3#2x?J^pA`&8zIXn>lDc`Jf1Hf&>nmhXXeAx?VSeKx^1g9fApb{^6L2(un_(@Xn*9D8n$qb8@ZxR*I?DP+8im0)D6Y;d845UjfJO*K&?Vwsnd<JO$!)rycsqEA1Q584OBL?#G+*${yLmhwMx;0nvjb0dPio&Ys6Lf`{p!8;Rby*!WCy&q$nYHXCPd0(3{AW!SC9cKOeGOIY%fnJCBq$~!hSf@D$i6UZNA@x8Pz`D;A0aJUawNR8@j_J8BNS_JDb;gnd|;{uv1Ws(B|F6>sG7B_h-6490ciIC1sIlVeBR}}Q$3`zKV657Kk_F&aWdT*4VAFaRod`Vg`bcD#?{_bJH)91=2RD~<w&Kq+D2yPMdjg==U25?kT_CO1ZIY3XjCLu^~b*>c9#O|u$~33|3$>UAP7~O)HBgmgjPLSsA=I;eia}!BUa-`Lt|=xJo7VEYb7OChpSFIPEs|n&oX4O^}O<zW@R;bFjqvq5A?<xpqZj)l$srz%xPsXeDd{~!-f1U)@xzId(Esmtn^Y65Gkluo<N)DLa)uMX?C7V;yM1^t_}(I&iZ8T04_t4u?!wHSJjxE({c{z%CUMe)twN`r|u3?Eg{t5(c+yxGeYpp#U=q)ST<tt6xprRWEs^1N1Ft;X(W`dZ9X^gfsZBEF*dNvs@EUgEs?2XY*hAXP!UMsT?lBr!DD_t2d@m7jn~oz_7h_O90Oq;nUe!G4BB^wyp0?*iuPWkOgdSwLFnRVdWo1Q<s4}k4xbUxU2?x9!;6eX{9>IljTadNIe>prAkQNx3X(-mUN^oi+r_fH&0Owks;Km!#0X)_)kryGz>|~fqJrn)CmpbHWMkXw+~e&cP77RX^B!Nw!pta=??_@3QcU2@hC7FGB-hZ>on$vzP)~L+OyotRnU;(wNT%b#Cm}Dq8CqcNtmg0}TEsAE%bTPJNZ&#k29t>m84KhK2Gjg*i!8G0710yym?1Wd*fObX!8?RwT_VeYPsf2S+;pUeR~~5{gUP7N1tWazg2e=Wr2Z=nu!<LYur}ggvyPq!fsw;RIrI)wtX{quc?b;^_s1tvC8Aj{LIi$3_M|X?)cyj-y$H}wY{}U#!O3}JNkQ^}?oO#|9Yx>HAJH+;Vz*E?-)41UE)xKO@}|oMA>JVgoF4CWCRi;Z(E<7tfVr9QC0Ca~yIV_-|CP$l42%d1xDdf$CP$f9(?3F24HJP;pSpTB0#S!q{1CV(^D65qFHAtQC52>dD3rf>KY$X2)QamGYniF9g`{Mx9?)p!X>^W4Dw>voM+~0aAM7gP=!pcj`{Kdlo2q;<r*phpwM<Kl5VcpN1JMp38@+%Ki&4RqLi4%p@2Fk8jAl<)b*0$+#3Y%9>g(gW&(<{*^)$9CT>=wsw;?W@fd+MS58YzEM@x6B8sdPFxzpt>4!Ijgg#jS};ENVcCQ?ZV`TYoi1#6^}*kj>CWn0q?XsQ3oW|JYq4U&c^Ne7vTCH@>efRPl22Uo$|Ehv;I;aRycqL8jTqaD0@eK--v*btizc`_Sn3xdfV03m=$@(C%t4xqJvq_V@ewQMfP7)`OfGRM^E(X~naVJn%n+p?fQN{RC|n@N!MLtg-I5hDQBwO~9iH+eU<^(|>MwCNriJ1gH5DI<}K9efmGCd0xS`sGlVCbN>3K#lXOaj~s!j0BS4Xa?1gWa1^Sr(M*IAfMU;1&<p>hr}&><D>zk$1>Rp$4)$$t7x7>f>!)35j9}{NRNTj8UOt5W;j(q=O|ym&0gc3*xD$yToYo{-9j;-*;)HR3L#49$Z*ljTy>DBW|uooI;bFVfMI!AfT5Mc!Wmxeh#$i##a0zQp#G!15>nX&ZI5eNwbcm}qh*JN_%oL#S@Co4M1NWT;`OKl8ds8$<D}w{8=0H%aV&VJnZy&okru1is?Boa=y}>14&aTmi@^(C=e<!S1@Tt$^MylUIo%5()FdOMuPs)opQG{vKwii;)=7l^75<Rqa|o4}1zC@l^875rYsu<DN#N7lm4A+Vxfx|OLC-cyFO>2|>;<f_snk&JhZ+y#!?hnrh?p^bgmVnkSfM9~V6CTs&I%Wg^&?p}-h8=n6v^8PMc%_h*a{D*tN>Vu`5}<da0bx<mM{-i2b|<Eim)T(>u4ZJ3*Qaw*ri@YfQUw9P8@z#pko1Dtg6ETMoeTSg#}{>i>6)`K5C3_*Sk!*i4}NTUN)0vaajvbv_Ke>D90&ltAkc=s&O*l&^&Ntph$Yaz!gv%X&$`wB+6;DU&{$*;+42noKmHOIaAU*XQhN7TVb+d#kB7kK{P`MO<&hWr|i6d%QI_p8c4LnC1H7@DkpC1Iuzh#%=tn|>+57#4!|#OUkjA{69qqfm?d^(CezC}p5K&{+|O(6|NNrPoWN1i1mzz?CUkaf3&-zxSnPr-x(}Jw*H9(wFgVMhiS1PI#t_F;Wx!(a{-f-e8Oulp4BO(;?l!1iYd04QIR^m@U^13$EOIPtPx*+f3UUUS*P8qaGiF;3P?j2ZGJo5@BQM`knHuxtu57lKCpP;CU=Gi5Ep7hGEKQpQ2s;c$Wr6_zE^V4T5=l1s(6*DbOykg@s1gqhzQED=AVN#ZH#3_g#GsLXFWM6_O9x}<xnjtzU!BN-7_g-ELqSkH!Wp1D@dhZi9ZksG{)Py267m^W$n>t_N$s3v@5Ql9ND1my1ogm(8&B2U*2zc|SVHd|)VN%mdRZq(UY<p{(%Aw_6$x`a2XW%{UL{IlM&RX3=rMbxHggP2BI|pK7a}^gVN%212+=&oz)R1CI9kh#7i+wf9hZAKRHAlQl?>F>?NE#ez*ctk+Q!^aYsOxSM8+h|4%*j87@Z*@VH^CzfD@H`M^H3=!<(1xQd5P4w!ZpQQ*I1DOPsPOSXpiKy8h&}-6m!C&4i$wX+lMG8B$bWy_tAX{&GTu7Aoq41wr`^r8)>y$C-{m+>k({X>PRlG<euzNdDPjsa7=Es=X)%8x*ptqf3hx947(<Ay5lt?>4qb#Wm>PuV5BcP6#$f-LD<n+3XeiBh?lA$QyDxUwh0VP+CV`Hqz7c&B~QFfbGGY(SQ~rk)bahCHk)?HRd#-xJD^C0mfH%R8LluTwx0YBEsDK6yu~e@^?P@$G(gyQm-?EC^{fb3<ymWlSBilfVW`Z&%rpc;jhXM)0iL<!3e%4#uo)(u!9~meMiS6w!TMdT!XKp;}Jq1f?_;xrhcC(&tM9PaqNL|Yg#Hbuc=<jACY1dtf|i|x5iJR+saE}eN*A4)@K=NpbSzE+JW(Z)cgKv9X;48YvfrV#4uFI-n0eRo+c<Fas2x<0DeH8?xJr5sT_F@-mYY|3PvL0XpNBaItn5M1Ob5QRL5T5*hE6bm^%LLldQlLy7T{EEWPX=H6GWVIhAhFh%<!h?2>&5eHQ=5OFo16XcUhd9!SYaNGmD{tQq#uDm_@N4zLf<@JQ@aPs<)=-S~nzvqLmw9T*=4_`>gMgfr?UX2sG^JJa`q^u;k+bmw^m@mRWt3iYObCJ@eCd88hjVC_q54u6Sp77J)p6xj}C+%u#-0PN~vO)F~nHFR)?jYW=rO8FxT`^*a<xh%l)(k^t%<$Pq=I?ReFk}P|Xo}BFas16j<g{{XoU6(8*y!7h_Fk4l?|EAOl4Aeo}^xX{1nf)PQ5xAA4WtU?7Ln8X8BHDK0J-geO?!ax5;p5zfc+lD|cM=5i3ESL75FIl;@0p?iC2`8(<coWZi$~pJ0ar$?^eGj1kay--iR#D~UlRDRWNnTOlW#Y5aRU01&?U`Ba##;dhDaFnmGf*}p&IKEHwOKhV#LC5{;j<BT^FbwPw3VB@o&rr0blz0g2_NBZTDa_#|hi@{C7f}T*L%IriYavxc<T~kXJ=CraCsI&+_JP5{|hp-%fU+O+$ib)e%8+c$CGP=^2VO>JUU?4l*t{i{RTEd=lcwX@67h9<xTGSTdHbCzBZg%(yD(k)Rxu>aoX>j^OtH<iB;&kknMC3C^Z_962qPGtV=M(CcRYJa*O*5sG6=#IJ5ZJg|koWW!^-{Jn$dow4J$`8NnNxS85YZf64ynVJRqh|LUxntW3yd&DFtItS$mA!i3EcCI^-J_2LuC<tz+d!LO8_0?shYMx<gV-IL-R;c0bT~^9O$W*R4$E=(Ht4SP2Ukwp8MJA8+PN7+C(D8qSAN56X%v){i=Z=6p2pTJCgh$*GR>-PRDqd}Fg8C(XVq<D!bN8#);gY*aJd`NH5)Cb-JEM8stC5ESp1d_0+r&2(-AK8-`Kd?^%MaJ0)quOu(K~5E+lls{a|}NE_?p~z^y;`trD~qfk0}EEE`_i&n7mID3_x^9gClvx@Pzs|zoi%$j8-5P{_sSC=B`;iR_cO}{5X@I<g4jr6P<n#(2I+~&yW{H4H+sb)>_$F71{{?co)c!nTb!760#K%<d-G0Q@;%;oRgT_A-AsF5TI8@YF$Se@vKBv8U@pIS}+J02X$R!zd|cw-G?cbZPI}i?XMdMz0H}q_YACn)S1&XHS!L2kqjc)_*&lN(vKzGajsaetPvgxCBS@U!D_>jDWZN$T@~DZoqGHwz`mLQdkU-EBSKq0C#*q)ql1H@>fVYrkbGuhoQNX#%y&NAkk&S#-fh+Plo!1REQB*&(}0Npb;vr>y#IK7E?yWi%^ZI@IhD6SMkcb{z=(2Z-B1-q+i1fvIE>ZVPFGZ&B_p+eifN-yAzjPC66LX2;RG6_PXiRA60Wpc0yZv7nRDIF2lql$RhsL?1at1KXKY5D5RbEpmxo}jG2^5S?nQT@7bQm`pzYYI=enWbd^{ZIb2;&E)kdlQ)QhE$d(Wgcy^Ma0D?o8XG0X>&KNEDEI`FJ1#uMx*s5)z>&c+|EzWirFtp)Ul;a5RN!9)8o9DRl(Q!LhOQbdg%xLe#J*nPJm>mh8vqgS!#)_#<zq|@0W?HCI*@u9uguEsIDo84&SMCWur<UXubKc60dTKDti<(}ZYHxlE6#VP0&1WnWFUKMU4ry#c7Wj;f0O%BN?`$m~WV`30e!`3G7YmDGVw^XoM_THpx)tiJI_;Dx)7N`1P`t3q$3SN;`=xmpX51&@3pCSI4N2QQ=G3ZZ9k`a<bGsME7boEa^AnMU)&*lK{#lBnUc(E0MO(z0Mr0gLpo4?KDA9alX&guF`Q|p{?zSkIX{~yq^Z>WzJjeE%t>;;i2gjd)ET9PXfQptdw*Q{xDmc@-0{N0)x!{Fa=<T8G=vHyVyGx!4T%wm>AkAK_IpRz|}j$NtFTZWy1l=%WmqW?``gLcM`Ja6xcM3}U<amZ96gYUYi>6Ew82%`D!Wh_WWQ-p{t<lzF0%J^@eZv^|sR)WASBvq^u^1VkF4}D+Vo|1(2Z6UX(`P)fBgTYf(hVPIHe$!`nUTQL>L_dwAu^Sk_HfWpH2Nt=*n=kt2<&rOw-n~_;ZQ2q}pgYLWhtqgV>5(YsqH5YIb#?|v^!xed1Z0o<qTC4Nr#6{8an4=am=I>5bcs_rbTBlnRRB1?0||-A+&TzpxDM#I&Mmj;9{kP&(0Rq{;)kSwP%2{|mSf<}IXuh>lcZv)q4tMs^MkJ&5klrE(@+C344tHnKPs3zpTaaqnhVonKNVd7$I|B_@e)AujK*2%m<}h81mOx@>-IkLm&KH(yPW-feKPN7JoUa^*_Uphm8}?G=+&BO?_A=x_Z5b;YZ}1iLSh}C6k1ZyBW&p@C`io!nYD~;?-<Eak<u6CQ=Cm)NGDlIlTzF}wLL3trNVS;(+OuAGH}vyc2bS=+;Fu|-f+;FprExHc7~=l$ZaFH{mzlpI6Y18dG;u8y8_)h8+jh_t0a|sHlebfD1@>IRlo=N1!pj7tRqEt3|VCC2Ybr?@Dj)U!^?*x`Ds%y=wbQu6Aha}0A_O9B90TwS5gis;KfjvoTdLArdk#`*4f-RLk`Yi8yBcpYcsfRKnzg8b3P$+M_r(o!?O{W|5`tGY6Tb60!Ym0+y2~$ga#)i{l$sE`tF`R*E7s_ki1bKHYicdkT*;H<-x!W1XL!lwE;L|2K(oiP>z2^#XC=u0-G|1&fFY2S6GSzdsPh@N4hjN6d$B=W<wdhJqNEuhT=Dp6Q%_@&RHgzEfol0*)lvE#K2Ys<-mG1>9C?&$nYa812Q!HpqIA_gQaH_(6XZ)n~KkBWbb)(tuxcBLXdJ56TJ%cS($uGf(EoD2~kp*eo8dgC>#o}sH75_P5VjG-#j&@AIN<TjR&G!WAr4b0~b9-;WxMtJ;5YEL5mSrBPAT>XwM{`>rCxcV)$A32UYKC_qgXgVcV-=Z{d@0k0Mc>H%sRQ&_|s}3p56kR+hS+UGWg?9WtJo^f#cz^<1-Qgz*Ohkr@ywzvc?t(*=9`(UBv=f+eYJuEhZH0PV&SMD99hGq9}|Z^OVcKTL2-CYAkdkqj0`OeB~Nwf;O<VolE34JCK=mkVnB9IQ(r^2fG@Iiz+yOt%7GBm-1)0G4%&CNOW)1`IPJP~bn+!Gfi(W>}!s)-28#iR|u8BTSkQLiSff0R~ir0EGa30LQ1iQg<P~_v{U-J1GMyYEug+NGb{ocN8_Mef~5|L8*mSsWpBJ06Mby%J}eM(idUB{#T-2YkNyl>F$A^EE%S^!>)!4G)#^UHlWa1(pV#OcD378C|m;U%;T}G_t)AR5J>Z#MK_Da6o0oVaZ|d6s|8SVJB%we2c268+L_XxK$;CVZ8?TP#ShD+%H%;4A-&8;k32mohBt;|7!pR#IuV{J7J-l;NDfkkf|zJPUJEVjpJ7-&z=9XIul0|jJpRtlge-M?pITP6_qEa<elR68Yx-MA$>{L;mbrM4KlNbB*E?a7OaoG41QU@-C4!H0#BKCVQzCsX-<j>|%~nwvh7ydqqzjgv*N+F4h`4GSXtABWO1#ItV=bXKUEKPxXPINbMMHI=9&hHNDMWbU<_8?qxut%WpRiZvqjh24kKHpM>>AtMLET0nM}er_U-J*|+`^zJM$X$+#kbnN^_8H@W!ajr;aZya;KqwO_HKIW(weF<>{6N?K5qhAvE&z}6aKbiELDfgx5`+xRgcZCN$L3-+f=Px(_GD}Qe%yGfIQ+ccY6qv5(Nfhkd(0z57S=#&>=!pZIU?%okC95faF(o;W4~lgsMogZ69@Ar*#x<MG1z-*T(BO{<~VViPpI`h*h!PpT$L;LcA`c$7#&(1BE)QgF3TGT?`{Z5F8MeN&`Zvkh11H^8qkxN+<^xL$(v#H=@FNt9^M$0}9aeiVS$>IkX!RW5JN+_>b<o$vEEV5Rt!ZJy~898O$PE@_S*3d+E$w?7NkVpu=(Favrs+ICcp`eH-OvsE+wA*RcBy1hFxV`%ki!<Z8j*CF}2`=PVMT*1fekamLR#;Gg;1-&Av-Sxnziabc>&@T-Sa5xKfsJh-}<vcNO>m|zD{>ApgC!g#5$)Boi-y5i2$egFJ^kv{HPd1E?RB^6a}66wui-Q^u2S<EKs3VFJ!q8hJB@Vsl%S}s0akr04yWg_hdT5H4=cW!J_Cp}Y}!bhhlRW@!ELbI9+bz5T)v~~Frl-E7Q=w)vbwe8*$9g$NC$Ud7a{n0*``M`lwpFCH^lVHg$s7cDWvJ1CM+b~&%J#q$OFdYj4@a%iaI6R@mgf<MiA7*u`kLOm?2cq2#WDuL8fJlbfuQ4*&{)92w<Fj&HvDYifI;jvwfE}?2(*w=J4DZ_XwBV1Is@-(kxHu^?I=%-Ri-}*wV~4Pg^Yoq!q~c+Bw39^WhW$DyJULZIUp*FS>)n4C)l6j9_BQmW3EjV(ZR*!@$~o-Pw$1524D*AFAEv$x0v2U)DvD~e8n5+1787`i$wo`@18OPwpOxR<r0)iTJQQ)#xjhQ&87>%|^qC+NgrnU9f;_PivUfO@1~pukgja#xMI+rQ=0$be#i3itCtK6n#LW!@v7&u`K3bqT_*@xE1h4Xl;>ZzeLkMC(0XK|tZ}{L?m$024Qn^|TJjDl%O?2^pjbAa=Sk$XadrPK%;QK8Z`^WBl7g`8LT(x)ARqS`k$r@JvD&zTR$R)0#KV16l5NalCQwR|8GAK`@igfWEbSBfvQ}z|e{K-M{Fa>c3K11G$k~jXBdV8DO0x8sHHwfEpz6j7x5YkMrL;OJ5&}H-sO}1}dUVd^@G6F%UWL(!6oR65;EEV|pN`jVewCqpWS&|y~y;jCqeN6G>|A22EAD^|$fX^t$u|Wn^0Ja#+BxS#u`!9C)arIb~8Ne@bK+tn`C_=r-nly4<E?=zZb$mIPf(8R@Hb}eu);(E)26Y!PtQ3F#aSKi<Fjit9G+Th$TD5<NX^IB%zlYIAj)*A23ViHi@4-!LyC2;<6v?fn?OFn4?d{peaW2$DY?zcYz3`tRkahcK&mBT@p|2OZe9SX`x^|kl#I)qMvq1DeXrNTnG8KN`)yJzL#HBv|#2W+7S9o4%)b)uDnfilwjXXjZY?=qgeF}xkU~CF8-S0u%y`HFAfwzNFH#PlXGx+fd_tESTZcDwf!2<jI;U@NBG6{6^jI8V9zeUO5AvUnGnAw6+EzRQdq7Lm_>7YTs(Tqu5&h0oUy7XV1^k0Wf=z~sY6adyyMLu1BQSet5!fVsi$`H3QjqD!XH*Q61z0?1Tp;@$WVJk!moi<!@Kz!KkF|1FRWbo^|bpt@tgN4Mhy)ggke9i3ig6vH|mLfC7uqOsqPiL#>(way9)Fl_zm(DZA4>Maaj@WtS+XWKxARbmCMjIQ#<P!O}!afeHgbBoyk1vYNwGf%gS#OtoPr7-%`sEvk4tKa~IVrNs%G_Eh0kJziU1qN{kZ*LzAOOcY(PKu7U<+MpjPCAmz6(~PfxT2VT%n22)AH#{^d#0)Cfbcyublf3Gay8Zq>yK>XDa~r)=vJLzPzdTo!&M{(m?1W7w>&00PzZ03`<JeV!nFdO+-^>uV-ZXv}S741>rePg<b58&#W@vi_<L&saU`=Qyom9mZv~bW{@C(kfXw~dPI}b%3<jce9~atvVd<(>*HzYg$(HA6*jsySbLBomSql8o!|z3e1$<PyxbX4yZDiL$A@|b9B8XV4n5RD)Za~C<=MbaWH3NjsXLxKxVmxSRwZFaj`R;2xr*hMB>2NdHvGzAquyhcSkH8Axm^}p!a!k5DXWk(cz@NmKR>qAI)5zk%8=^RVagCc$^GII@KWX=4b<!V9<jyjn|479v2YJ!l!+$bm7RBUVo+a<(IX4cO*et|laO5!Q}m8G(x4|?Y{ohEV1fipf)&NKKe8VR{L4y!r52P*!~=xIS6(ca_fgnSe8+RVb{;K;CJRI=qerG!je|7^Sck<z;FcT3TE8aEq2POP(9n1*bY7t;wjzexBU!9rch(NUr->^IUF^}n=I9PLz{-&=JNqM6nXZu`AezHqQ(*_JPMm3WIe;^nbbraSxC5I3^Oac20#g60D9)_YnJP423*5t%2ATU0-#3gL|1r<3706*9DCmfa;1oVr8Kg=He2tAPj=9v_>?E1=QOXco4Rl6|CIaAlC1JB-I6<2)so;a~n4%k%MNBM$|K6E`pc!Y|cy&wD4^+MtyVoOVWsq`~DZLt#3mKc9?_03DG#5=rK32VpAQbhbSE62)UYB#Jp|W2YL>Jk^07G0t4HDJOgOyxU)aUBitgeYD#sPj&br^cIGU~FBhb3@KIXeKOqFMZax$_2BJEt`S8;mo^;*h9NDP&0$)6~;)qZChZ)#ycFQ=$R3?0E!+n_OSM`_Q~i#BLay^S!vA(;k5w^557G?DL6H<e3(^y0SwQszzrM7VL8zy<|i+u>W^*k2+;84PDP`&=&uKv|jR1>ibStyw??!{5{XguY3`^clHOAM?M1*o~_(W7@Lx&U@ybPWp<L)z*AaAz&_+G`)%y_GwP5A_1?o@_RV?~#x6yi)2c1z-4%s!7LK@=Ml{5&SOjx@f?~^U7|7OMIfysjG6oq-PsX)nxUzz#Lgf+!Q|tsdVEvXe2szdGUR-IlQa+00__oIneZCZV9gS5_BrhX&ZDdKlLlNK_$iHs7BO#V$3U*^%IJenWpHWna98t6DX|omr$0|1rm0?<%K|<p~XLgYAZ`~%$@~YW=6ij^qZb4918q7<Dku20m5~c+K;n)2%E{t$>v5j0Pu?6x-kYEx9_*=`n!x5IP(23l=Wa&DnK%*@$SAFq0>sEVd$jd&e3k6g=h4f0dGCOqr&#7;m(nx=s$l8Kbq|<V}B5S%B)1BLV`-At!T+&BU%FKZZ4(;e=*LR+%7*F8ORWy7a{<dPVu&>L7y!Wgxy?62><4BYL<blaov7+Zc7e8cL3gA_utFMq+w63}#vQj~)GGV6=L6!nn<e*npx!N={_<~)vJN0H;`FOhw(g+g<?x~klK-k6Y!c?Yjj`IM9eK*Bg*S7uqY!s_i^U>jW2+|P+Wp~07sd9?<e!qMxq<RH(dYBXZn}I4y4Z9!QP~_Pg^nt2Yq60{M(L-)1^WeQ9LfA8Ry+mc^q`RUvQ*ls0%YY71Z*DctT#SKqLIu)P7*=AC!!V$`NF}DJYMi%7p=gKyeTtkL7f<4qTfG*mt66iij_W6!1oWuD8H>XDZIHUBl_;?9k5Ht+n^7Iu<58AKcdMM?&OnADQnS=|dWbb<2U=Y`wV=LPT;G-A^*jv~ldFbOZv2FmDB+yA0%$t#mbNXYf@wRod-(<OkdGC8`Sy>yw5PB1hn`-sfcF`XHg<Z-l9KzBOGHPuO|sk*s$=_AkGXG&iN$5$?$ehPu%g2tHHanh<oRdC9tP+p@=o&=3lMt&<hM}>jJ%EmmBl?-W?c6y+~Q%${%q+RG@4YVr3^7)B`p4;n6w2670Vl>s6jt3;ymQ&zuM?De6q?hmBXeK3mwprl-JeixP)qf8tHq)emL;Ng2$l>BAIqxnEPRc(f#oL=GXikjH}U2u1J2I3VRrCV<=9oSp!qapcAnF84r540`MZ}^#IfkGy&l6zV8j-`a;bBpAH}xeY*;9Os(td4ZgiwK|O(N#7EFAk!H<e_3zVMsl{l=pBoL;(E<5&UDJRMDOlHXwZ8M76_~?{L#$BVC?9Cdo6hwo^4ii>9O4EpHv~n~0_B+-vc2=0Mh&AtZr1q&2>Lf7$|aFUDV12I+#!dpSfBR!1R*xr^JEt?YJM|ng`%E9AJ+BeZGoWgW<6d8`7mWVoIC`_z@k6ralJG;8ph26sNpRa7hJ80%NL&%`=aDn5K;)_cmS5`hcPg5+rU7j&jK$3m%+?Moac?zYCC1_PqCjnnChFLPkcei?%rJ4{b{p_q4x@k)gT9a0Db^>03s_BujFhoze{0EM2kctbq0Iv+q7Rwme!gk>r)-?Tx4&)%L#V;dJ|3`?{qSkc|iv2bl*r0{H$5Du=aR79RQrkLOP5M#*XQe?`78K=2&dZ!aANNd#}CI>CnEWopE}HATH-d(IDC>8|z$QuD(Shl^hKag~#$_0@gxM(54Bg^pPkogBYJf!!>O<yoP5rP+05<HO%^rg@`9>|E0Gx#+dW!2m1sg#mTr^uV?QkJu7Y7rdbXbRIWttVvue<^meuAY4z%3Gg&<eLQYE)U&WA<tBgp48AoOHqzS`HoX3~2+BEx8C9!Exq&=y-C(YU}oYn!=@vQd3j?=n`Ymo0rqkI@2=V||KO1G#$kC+zsGOG5gec3h6DscwWZYAKvW>8$b%sIw?8Ex*FE0xe;zcOALpI!_K5hvghvLZ*eDU24@&iI0=)A?2Y2nfmaYU`v@6F<Pl+@si8GkWpsyi?vuFko=truDJT5w1NwdrIxcEFWf<lfFxuH*Z!q{b{X^tG|8E^6_tANTS$h#+d?bLh^dGwNfB|(0dD|r{b)@`0-o&@8W*6*2&5#M8zot=cNeJ^_n9Sr-|$1*(PB#P0acvY(m%v6hZ*_Kml1Xp_aa_^&yLM7Pq1jg*&V>`_81sqfihe8ji=~0)aFV%S4$UYHlm?NfhZzxHQhQ)|I{9@>yWn#;xx=j8~st**I>;tJ5a$`OyOILiU5Ld4WiaX=G6^?DwrA3nZ&@wR%l=NbfMo#c{02aTjdCGq1<(^pj_IK{A~}w$zJm#zE=GUaq`rH$TWC+7KT;ablP%E8fEE<S50`S**CYu~JrSp>slE!A(py9ZnlNdDc#lZ}3LA&iGAjSWqBp%Y)Pg^Oy`FL6NYSqjq7&;Xy#0_;k8y@9UD`ABJwVzo7^}5K14E1?0lKk&$ldG(LE%mB(#Km}mg!cU8aW1%rQ9tH}O_fZ%U?mv)!*u?<)ZlsI#ncM>t&mw&UO_v={D-O!rS@KZ+bXZI1Eia)fX?uH<NvSy6=s3=vS-0Wte2N`%9wZc8eulLz#x3-BiaSHTumz(3PXfr-5NjEc&VkwawCov<`KLMjzeZhFjl-iB^tqC&Jd6$7zc|eS#gU`lTk#gushf^XvnaHBlZK2uXWq=ZAI+Pb_&w~NhJ<UX?9N2w()3yut|5Vv@Zn#@5j|K8<PFz!OMcL;anjnoEF~=L`Bkr<hU+l;J`#*KzqgAS=LX~?%=eyTlb-~+UZD(EbFvI{}T?SA4hN>=6!q}hwGO&PJ;SgTr^hrR~><&kt5f2p*d82t8wZi7u?+EnhP-Uw<ADQF$p$lDkD0No))x$8De{-mQkXSY7qV-6bUBJjlt%s*iCae2|{CKPMGNpN@0ET{gh<9cS%$GAh5gE`Jh*5x&nd51l3hEt#7S>P^9IKH6RRAie!}&7AeSoIz&^CdArOGfQRq&b@(Eqml((y6mgs<0K`paGfA&DoQS{?mpZp~t6JVOdbbQ8@YfN&7S`;s8s51VyHXuW$Sp`DV!+Pg|^&{=^Op|<ph<`p@iz0Iv|S}V6|V2qs27?SN#3$4>Jx?KOHx9wZLMJ+|34tLmA96%7DX%I_p+Jh`b=y_wl@AaA+DrgTKZU!CJ^o$%MSoSw@E0KW}g>NL9BFdu(iH60t5T8bP476mMgB^SGcVrPD7y+E-Zf?yQJk8{-RM1-s*+Tw2@SQb_D;NDS3Ob3(`XqEF@TU08xj|)=;6mA@gI=8C65av~FP5dDPg)`)7Wpn@mC=8Ov9~i6bI1w~T?E#So_^?sBV?-EBMt?<Gzw^Hq-f?i6P-R=yDxt`ZpJ7iXx=Zu2%2CB4oUP8RVkys{{<rC<V7A)86So#Sl`FP1qlWCfT;SmOC-T2HW=TYj>v|np~YvPjXC_=K2T{riPnm$SOWn^`*<sNV-G<^RF<e_s=-Em9;Ps2zrrO&9FQzm6lphvvv;5qZxmP^{37MVRa>7DWkxu-p9%U~fy<z8T_MKU_=>vriPNDL-27RdgFFJsyy~u7!$yYkbRbjMb-M#uwtDHbb9vDO3jN(#A*)$YpD2M@sK%dGo9`mqHOq!`g3t7@mpVhQu~3)|1_>zv*UC^)cClS+o=-_K;>TsBH>DNtjzBz(I9ub{qScPi$4c%AwWkuwt)y~dOBe+M{uQUe9YAelBOcP~f@5Roh1*AqtkE>MP1o!dxWG^)q81(<mJ2LFWtl>`P0wNqol&CtKdP`jSO|xSq7?$9sv%|{S38X6qF5=a^8VCj(T*ToOxnZ6RZZAp7}+H3lqghAf^^+|!M$M`nR^mlwkhYlx*^VYl4|4IGD|!KiVXb?_MZypt0Sdl@iDLkpFVM#asky^L+&aWf4fE)rz!mKRsosRAw7PzrAhcx%c>cNMWABuqlr_U@X%xF2(wx<{X*3*sJaD3E=w#16@2{1zA;FAkJ7xokKUyKP_2TrRLjn~d4Wc`4QInSzFs*1IjHy}4mj`Lg7BB|9bM>-e={6p**h9d#m1Dx&vxWej`xZ|Hq#+Hs%Fy)0+BXW-u+i>0|thj`4n(JXg*|_HKT~ncRQt;!Jq4#GCG-I(oeqsznCP@2lD7O1P%9rl|IjOS@U<``7kKOxfZ)JmB48gz^(-Bd?i!?^A?!kDhd|u|1WG#fbOp!g@iIqNFGY-viu0)wBc6RN9DJ@!~ql)iy)4Sj0%-tn1!RhB+(g%LGS_#NPsEiVSwKTZpV{4>bHaixNO(tV-0i%q9Cspk18gMuGgRAM8AH6JHSIK6ZBq_7Mi2eG189Y5MApIHB}>^A!d0aPyvsaB;MLFzO;JbBLsWB*>P@tnhHQ`AQMQ(I2np%u2Fb|dY(pVf9t%dmcPf|_tlLj2L_G8YPINWBvhj>7Qr-Ou+j7r>{@<gM76ff0fGf9blsxs!61{iSodo(d@J})h=VXGcigdqPv1YBm_m2gn8ws)+gUbfUd*)kK05?G(jBsg!=x4#@1;(MlD2S?UjMw+wuIP`)6Myhq3|E`f08Rov`P>T90m?kpDxTkpfN8Px-1rSwvCGG<dIUhxE+$N&;{8X)e^6OmZkFE7=El@I-521I<^?B$nG|>ZPLJB4c8$stjfmjwcOYJ=8cerem)Pt{1y!HuGAx@P629Kg7=1-_PGFp)c65OSsIFIy5OI1R^CDgMC7Q7F}<TnNM`BRQDU)fN4h6@Y<zX{-shbg&Bv|&QAy4>WlskNY$=%GT)kWQ(VVRXvcZMOc7%WhXv*J~yivSCEJ7{2+4Na*dOf%X{R^nW7-Q!rErduib7Pb#NoZZ=$MnD5V>S41zM~+|2~Z{Ukw;A4#@G`i<^LY+|2&#A?K?uf*b=}S$P4`khu&+Q;M%%C0w}-9EdH!8O`cjO+J`M%-t*LrLB_M2ez4v_7YM{vP%U&hK4Ju#;6|ebRQB3Q^nI-8?s!_c-_jQInUroevq%EO2GSV|%wroE++7Yfqs$mNv=PT!=%XMQ1}LjcPF+k;o~6Y+V@aK!iBJMMrcZ*k6$aU{CPtk$5Y-9HkAhL;d`O7K4C7-eK13@NyfKo9PBwDP$3aU#A#lv-i;>yO3MYo$*tVl)8f!8l9~loB$#i@&r)lkVvteIu{7nMCMZ!{9-8gnqsrYZ9V_1I?w0<80y~WzeSl!VrlSY?yHBw>qaz*g@<r6AVBW1iA-5en3&w9<D?hg6T75VjGR$<KYq|rA0p1U8;xxtSv&;hL>;m)7l636;~k$`c0DcwT}V0yoe#M4L&t<9yTYwqe6a24J|MtU8^B-wm73%Q}rb^fJry+h69qJyL2Q>$z6A;rzE^MTGxPs>O2q>}UnrWWXGIojsntba*#6$-#9Zw5<lq*zNj$(U4f)Bh3D`cH*(1wS?}OGslW^|{;G3AC=hM7B_Mr>|~!*pDvWPUqC%lF4WNWR4L4GJD(Sp;{WfPlrg>6`3v9-1wZ#WXDPsP3Nis$m8Pxq(3+(4H}(WjsVn0yM@Zel=L~+Dr^0+2Si~;DNGnXK9ECW_4JKK?cgY?peuDp;)6<*#TX?GgU2dSF$!*#1(S$H1diG@JZdlz>@^tP<l_>lpgs{;pu%q|@EC=GR~3vNGl>ESMFAUWF(>f!ckXJ-!(dpiqj3nf=tGsfRc+r7|FdgB&JLEuG~gz?reS!pH2pqGxE&;Q2ok1B9gO{cw$vrnONHs>*;8`tnfUm~SD#QhQ9`z%q@zIN9^H>760p0I_P~bw%pC-BO7PoG==XK-7Id%=*@O>laU+zWYjbgNmB8lJfd)KMA#DJk*<^p8jjFh)i_FK>Ihsanli3zr8jQ8nlB$N)ME7Ph*|K$v%L>F>`V!Ro@o{_zfU8b~RdE1i%jwCtRoWvS1eQ|0qj?0WZky=!#X}u0<dIE16EW*pR~~dS(FSNwWZp-e5BOh(ZO3XO>#-rDld3E1Xh288=)ju>?(qD7gttkOjko^ElYiNJk>3KjDKNBI@%kc9p7f(jMKwoj?JnGj*&JnY@kXm(K1AE!iZ<A6(0otUsHi{69n(&47`950<hTFc^iy9_0CgY*IoJvxAct^0x^2$$KiAP@2E0(_kIm#CbC4E1(Eo15MZRF(NiDuyW<dTX0ofeq;a*V$Z2GiH$h~7m;ZDUV&F`yFzuvFMr0ed-8Wqn@0xxvtct{-*Aa{e^r9+WLJkZk~h;-V0*;%t+nsl_m{In47>q5XM9#;5bqJSn)mrheRO;bR3U8!rgh#Tb+9!fKeqM|+i8{<2q!53G50%~v?K+i-A==jwR1hwRY+zzabpvyn8gc$hU?o8Y6tt(l1UhVPO?t9xYX*41V*`8A;zW!56Plu_?ma7t_`9p>ZJ<s-$!4rGKaA=DU^Ez_HTlY6HZ3qk%dCI1P)y~vvu&I=se}i7QrUB%G0Cug3Dj<{E01N=E_m3f*<C(SSMr2<5h5=$`u5?$scczq?M7|w)M;#D23JU~-0Dk~{0Ii8G)9U3nu@5A;kPu)hG$;=GmY*(eIys>jxdaN2am&%`lc!4Mxv8!YYoWE4Y7V4TQ_D!t$me2N9^10DQqy{_`k+9o`q*F<YQ#~lnkcuG+lq;}{Ag{BK%+VW>BQ$O+Ry$ROA=9%-OyiF9*S<s;G0K4L{5BpOitJ~rtf+KQ}lqimj4xKJh5RK2sY5L(O57F1c)WA0AN&=2w+mOR-;zMzUP4anb`lq`Sw|A@W@f)U#A=2dk^k+&z<es$IJ7$2OFi6T#FldMxIIVd>vyEfer)`iCl*T<W{>dZ?XA(yO=tycSe61j}v8@y~SyOxuLYzE^@`M&*Z2s<&^y7(>R+SrBF@@;iM7D-{{|Q{~tq!J7K}|ts5(rXt?;>?r};pH+9oJdgR5qIOHU(Zt`=^d0>7(k-+J6SY%+oEIqRfhrvLq7Z93-%!Y%|5plJ=twJ6*re(N_0b!20Dm5vzQdnK=u_~o<Z99RO#*)^@tMwCJJwi&J!U*9%xeuZHgC8?&8c6hh|3t!p=AZ(?!r^Jdr~cjV9HW$xDUGuq(#bv@{xi>?e1YB1qnxoJ^>!F1EI?rCQ%dKsWt>#yi5?w+Ai;h!JM3-Ta1<Uin@lHDz+ouZXeuaF{h8MzgzZheXTOD!XVZo4tb^;yn`GGx(_jdIphzST$7Qj2oJC6gi-qd$Q^}aa#B^S+mV>u7Vvbo+h9{%9tfJg`f;N{tH-GJJ88$5Jq1$*1`))Z%7nNxYbhbC!mM<Eos-^;N|A_Pl!$Cp*Na$}*ELnVZ<$+t8!{;Y;#YVcvp3TMm4unTh1#Fx*=zFFhpq(pBF)X8u_B7nL2I^ZgRM-oLn_UY<3T!VfvQ?#uX$S~f#Xd2nxW6d9b73OWR5qiiImMkJQQfJFKx_`QHQcUgW9SlBRQVvN6dGC>T+Hal<rowj{S)+KNzoS~Ni1?l6xhqO@X2RdNAe$XcRx-!q)Y(6dPZ?uO~3>0x}$9`a-KYO&w$LP+vbw2gTdr*+e%|zPc$UN!K8swqBVdxUvrAJ8H?F3s%?45Y8o6jWjda>#jY{3J>`suKwTPQ_#N$`@Btd{Iy@2s`FM^gku|Fm>xn3Ukxe<Ko{!IfS$rWSYgAMeeq~zIWpn%p7k%9b-rEG6*cf@k2(m8}m4LLCn%NB@_f=4UHQs6Y0pZ0oQX~Edh8rv$iv1|)yey>H>xTf(K?+GiM2Kl@OTQy_hl@1p>O$)XeRsK}odi->m8(3$wKlKHY2Dgfq-mRWAxJ)$RlsV$cxE<3XYHrc3w@;~SmOZIAx8hFoNl#b+uh=L9z{0ftbQ|_F21xsz?GRCNIo(Vi|86qhM%<$7-UZ=X;$GruRT7<Z)BUNNsOT3vdC*TQ+ilHFGV_$U)=b-w6sP15%hEu=Go|iwIH6F;$zX6kMlR$&SMcUeVmC{`pAi6UQG48fnxllYJ<Yu-U#eYyO;#!dLYv<dL!shaqWOep^JJhYsV*qRBos1W&UN?YMMLJNMaMh2UMLi@uFp~ry^H!9X0zHIgF8(j%yT6U5P{S`*!vfS(RPmOwp`!9{DMt<lLcXz+{J`Xn)e1;1VJmX&q{~)$=w`lrjk|+9V6QC=E9mpe9L8`wANi0tU;ZKHlzEUvN$fO2LwhUYH@)_!1k1BE5gJ3iG#bRS5(>^gu<u#ttpk5N<)^&R0ROcq^9)*tq3UK*dfptP~=~sir`F3t9#q>~tCw6ZNJ#({5vT#Rsc9#paet<*nNFL|ZPmyE(xm5i*PUA#c<vuIUhU!ZQDf$ka4x`uyQbg@FSIhJ-@MEXTrEBH=)Hs?4>z;0|(!;{Vq}8CJty?8^45;8yPH0TLqvcti^qQe?Y)`S4-Y>lb_i?tvr;iC{CR2Rz(G7-434ukc<6!1Y$!giOiK(FHwSDs(pS0`Sd{4g+?U#W|zTH-H6uZzk9W=WR36DB)=UjI|eo1yq1n5Sk%>Am$?!10x>*V7vup{b%KGD4aC)ARP)HA545SQ87N=-KwUpygG1D;)B`23X#!_5Ecd#@lerATru?d52GnT@A3D~Nz#Gciv-<}h_F;Px*?rh(lJqjm4^b0-S71!7-R!e=*vlTNKt%kkJj=rsA@~xKGVa~s}b8zL#|o_Kx%ZFz*&<}dX9Lcgr0sDRsX*eaD<3T+;`8H=kGcIg|Vj&<1yk-UV`K+T51;<xep*8U=v0#kYEX>gD@E#NpOrqzMIy=4y?)_yz-}S&CtLBa*Nev7nQ*83&jYsUotzW9&}|P&e{^)NU?tJFd~1xIMh$C2xmS)T^+mvB+KPD#tet-uQlQW{&m_*%aq})J!FFlEj1^1STWk+>j9=4?;HI$3GXh*cz98?Uj0Ijsfj%c*MnkzSNQAg>57ee0u-)vrCG#)BM<a0F2bMLa^N=wF?{ZB=jiz9;pv31(CmY#o!>n`R&nB5Y{-$;Dy##uxtGwr>~rqn*IW<hWt7+o<Bzl|$Cn3CLd#2B5Cn{e{7Yi{==FQRK<~Kz*C1`5ZMv{O?&bGrqo?92*VDPwcS0;-kRB8<EsBRsY3t~*Y8k#or^0C&BwB_mDZ4?ba;b_6SA-k5j2jJQPyTI>0RIo|M=L?AXS*EHmAt}o{2t|b#A}45W@-6K8j2?1JQ9=}n)jeK6H85|$HF^PWa)Kn<?y?(Ab2O<xc)_g0OEcm`XUHOuRl-5sC7IKeUQ5thebfE>Px*Qwf#~AU~ZrFRQOTPXM{$tuBkoGV1&%ej=io9l}|-`6hKl+RmzH26if8{w`WDsZ~V*b$?TXl*aWwF&9qez;k!Q>o|alD0U`#%^*H_c217d}CC#xSxqx2XdZ>z1m>;jwa>c+@zIZblh!!@h^rqM_DpFWE;$rIFvn%RyE*WvB=ZSt??lyJ=T^zH;(4Z6ra*r=Y()~M-ge&b+)I+*;=?|e3eV-EcSvX2FQ6ZAOJK8NDGSw<*4+>`7(4(c9z0q&2)nzKuB9fO1o<3@!87Yr-q<BGgUAc7pURsL`QjozodQDM~z`2T>g?!udTETIngAyBJL(&bzZ;15Lv%nRHCl3JW`B~U|M^RQIomoI^-0Oz5vm50;=g`gkvWu||9JrM9v0|KImD(&H$_6E{XhzZzB^Q=q7@Zq51fJj_uF|oFqc77&d)|h`*jX{J`tiXoH*lpyQn2W`#8v#LC2|}R_yuDQ^x*T&I)t7e9U@skxFmKZ6{!RN;GT6d*(iUoeQVVrCC?Z59ktEi!trU69=9mPLJKk^hYo~rU>&aKSlc3S4lP*A(u`}tNv|0wZv{6RH3E4WKuUtZoUf+p6Ep3QAD|%-i$JC~vH$7be;(j@amifDf2JIDzkcGBRmABJR{ZKT*%a}#WOf^Mw|oaSObu!mUheooyQj~~6KQ~X_92m$i`P5sDCT2ht(4yfzZj47vaa&DKrAUq;Cdn9FE(l!`;6M4Tojy33-jF#saB6N?m-60BB#6p^n@*!M{h)ynfH_;7$M&|;cDX+r1qor-csJ?Stb3GM!Q@8Q}fG~^EWNtWEc$enQT&n$u0(CT3dJjCqRr$n+hVo+nbJWe9YovSiA&g<t&#fY&XByZ?_-_E-}X&3mOvJuMA(llA<HH##KRpr7I`FL!l9bq*hmKsWZ&pWR`)!1d!QLN&!nKlq%HchqoyFJ@8?a4mXUyK*0l1X=xmXx!{iGvPpP{^Pv86U35k+#0lB_&YI2*z$7-1gv{PKI>*lKroiC(SOY@`51Df7{O+~pF%|B{F3p^yY<(~^9ROpfk-Wo4t_NO!ea9=@U)$`rd@?=LHQkth26Rqu($Igx?$~7#0^kTnP;R2f)s}vm_COTj?(~8JC?E$BCQBK4Abo?3l#@&1a$YvsrYS+BFHfz}0>K<?WP49*)5z5`GcJkj^fyA`ur5lThI2ZaCk3Y;V8X`!$w<Q*OkW~9XLT_ljE?*}Dl~!=fq@ZtuAMIhPLZ1gZeGvQ4OWf_T6FhVwR21&Hs_O%{^2)AjQh@vqibi~G9T*^4rk7KQMQ<vWmpugNsW|uYItmY!lPDpd?P6?LmF`2U)!>Lo07JK*gDv1>IRr!sfgOwpz9;-Y_k7B7VYU}Dr_YWZdKNQk6y@XRW-4v!3vbfQ6Z@Ey^vi=cL>cY3Qa{S{MCUS*GYsR`R@!0GZS#G$B)q8+PzWmxlY23-R^4)gQGD@C4hDh0!)(DsdtM)9fBtGrw#|(vYx12szi2`qt{a|BD4foS$MQoiI~4=$+*{AV9j3(>=CYiE+E_kQ7?jb(sM(<nzz!XxD5>$PI0A$t5K)^MnS(tY{T>^0=<C=_bke&8y`RM0<Jnx+shQ`SiS#I9>BOO7hH7;(S$?qfn*`|UObqPJH7*Rjt+Xqkzs%e0C9F0bpTO@D2^9$K@{8J=ZB(K#dCBhzA#DWP}HhX%uPu#+?y4W;##c2h7{>}q&N`$;YR6CWQP(St6;@rRVrsN>*3MpzaC_zHd;OzL2+C;pQV}B=_DH=2EIfnb^Ugg#sxjSf1%MNRQ=xmq<{P@Qmz*v+w`wNd%X!845&hf1R*t(V)d6B&8Q*EJ-PYtZ#%%fB|At?NsXcEWCD$%+#&CgBV(oVBV;s2A>FN|f#lMN$C*nPo-vmctCal+705X~F$_Yx(Oyq2RGG7I*JU`Kpt%UbDZcA*Y)ioL5=jMbI8WmX5S&)s*ew7;8{p2#&*LQFa|F}MnKaxq#|qX)dCKD6-E*ctg7MY*gR&@3WN=uEL2^8y#5`Az9Ztst)(jHfzpZbyml(nBK)99tZe~Us_m*{Lq7J%bFV_iDjQf?qc$Kg#Zol{UHpKcxK%Q4h#15tUP1k2*al6)^BmRKh;8)HiX{rbQ>b>&D@lD(p{w9QiZ8&bCKX4|Nn+B)GV(yMQg3ydyqE7sLid?I<=+N*HLF|<J1$r6mv}2v3=aQr`)nKCKrCVhrsTz5{y1KHbG40WZ_r%^)a6vr>Y!pRz1biDS*Xe}GBVHW<C<vvipLMj*3>LmOVX8|m)^iTusEv-L@D$I-&KyM&k~az<lquuCNu=GER{<RJC=rT1<$}eCC<DP8Gz%41)p)pOpa>g`r31|$7!V|!;}bzmEU9pD8;5WR;q--uCy&~Ug;sfg<)%G(zVUjGiu~v)>Z`=$R?{S|;Wq!vMkGQS;9;9>l+nNe2}X}He3h&!M4bmWFbmNqrh6?!i-Hn~3S5`mME!Xmm;7x|x`&6Br?!lz+G~qvNVIBj2JAZ?r2piBpsO)rHWg$Nt0rZxL<w7=OizOJt6DmE17R62ko0AM@GJeJ1ah?6ff&Rj8GHsqFLv)89OCLM_Iw6au#}06LiR`sBKU*&N&o0iib)k0RSTAcRt^)c8J9F#2}Cjhs>c{3KoDz+IsiZs0Ki@I(o_EWD_A%Ppc-U^!t>$-@m5&+;BRmPtSxCJuhqyc@iJdNGRc%uN}0B+ka|uw000yKJpBO>0xJT}bM-MpGKkcH3W5tN)Q3?Y+F%tKcJW0q?f+Qcx;s0w>n^Kzgk*+56_`Zk33aZD$5=kYu8r;78(STIh3-4U=u@8&uz>1ZndZ7w_bm?hIbU_&-m3EYOUDZ(3@7JQLNhTT8IyUJ>Dv69`_A3#znuCW3Adv-o)Cz_qH|p|uZLN&yVw24&aC|J?bcPjR0L1Pm+w{g|K69`ubz%oOCTkUjAA^TEYmzdjAGB-@%nc6BddQyd{y0NW$rkgIzrqZwYfYKCU`=Ad6@6_j_42HIbX#}GZPdBqzQp8<xDch-KlC@mn}Ej`=;%_SzXojNVjK#>Sj#`^GtlMREsulQ>X5!xcOec6J13ZA`|<C{Ti@beA&x+zia0_|Jk`y-pcp4wCtY0#5PyOMY$hqRz`pKf9`cV?(46h{+9}QDy~fPq3~Q3!=A&$e((J@clXBDr+cA9>M%LYifaNyZ8V^Zg$GjsX|k*%p}{h&!ULjEO7t(@-dlC;+;CIBTR$T^v?Gx&xOc5n2UyU-CSVv$qHW_;R>cWvr4ok{OyA6XXYJJ7O>gV`)7|Sjm-(vv{M&uy-nH*jRrlX6(N&R?L*$hCOn$*o&SS|aD9=#1REBjtA57-yJVxbThx_=>9UuF--*k0fefaOWD)#^53v*1nn%C}i=j}u2oBG@#QdZP=)W&o5Lx;~@f3StA55;Ff0iol058>h*HhtcYaammLr&t18U_6#kzvVsbWd93R8e-kh{8YyyaYcv#@@Gu^kPMTidL`EQ)P+rCnky69FekbXcFC}fCktJl-}jvQF4BGyqPSoZFb(ID@Vq+bx32?4gyh$A77I)Wv++zw@K}^xSKZP(CtXQY{BORmi!76`lIma_ip>P$(wVwgHaO2}HRP98!>4JbWq`)SYK>y8)d8|>rA0zjoRYQLTBghO7uI%~zuA&8+ff2$B3(28lV9(Hh`Kc&5M@!Upktz|{(IfM4_%jFVCW!)gqSjjv=R#s+*f4yBByQul4n%VHqnuecvK;Ald(XUe3~7<x2^x!t+`ZrG%{6K$Lw^<bGf8mFxl68^WC|V``O<^1goVki;IJ09}3+ICZEH0b<XOa`5N7MfHAuIznA<<eo@_bTXRJiG}pwtzaEDDo!xVa$nFqZP1geqIF(_4E#_feRUAKlc8smaZXILyI}*{x1k^@?!fdVx78mDLSoNhRx}zpLst4u*n(Vq@pR2EzNmXCf-S()w`TjNC@8c+05M8{Z$y^!sRloD~-&be-_N?!HfdukA)WIY$OImU*smtp5znZSx?!sgq^y{7SbG^>~{N24&5Cx*hJe+IOemNiVYt6+M6jUZ523Q%za<Iv=4V7goXUl;Jgv0XixI8S8!{>96Z76s|Ab@m;1OTE?K_mdm#U`V0k!2`6L?FN#QP89n;b5Vq0PTVTWy9o9vXOysGztKt5(q^F8a<RiOcarai1M)y`--c+N_ECpxmM|}dM>|9&|M91c>5|`Ri}wzeZHn|UtYp%Ktj~QbUYS^3w18)kBi42&ijKRf~oJjb$_k+m|atUMs2DB!|l*OVv9THdv^EExt;T>y{QM72FdwjpUcnRxk}d5mdU)C4n^kspMP1MH*UWA&QvCYHNE)d@#^OKt8cZrFX~d8jAzTcAUFU2b2nA?#Z`*Kxi+rus^s+>YhzvBr^#C>gRZt3Sh{XL-mXgC{mV=~4>q3kpnQCMY<zrFAJqr`ueOCPOqu)(yuII!{Wb4xRCnK2Lur#?!F41A+DIT_p^&FjfkzrbG8<U0$_sbl7vFe+qYK7l?!{eH_x(+Wq+T|BPOG82wA!bYR<oJ`7kaUykp&13e)j@KqkgTqJzw3!E}D(!^EzF~=r0d06t&s6PZjr~e`VO_zrA~t3?djC*tsS)6c&!=dgi50T~FDy({;ncISS)^t_j}e-box+W4XyDmnP(qz&h>f8nSy{4k=xp1-lk26(LRM(VM^bDpW096t^w!n@iLBvhh39ndElt&gmn;-~l4CF=?2muRdzxlTmPVQQx+y)KU7&VJ=~#@oWP8)O}r3R}=Rco!@(Y_pdHn9dkct&&8+T`tVnM@!y#}U9RT)?`I-9)?`g~-j#l<ztwDt?=<z{Grl9TuQo2Ox^uI-r=G9;4qx*(HU_nphUK8a#{<4=knzykRX)^h<s+hT+Xp41(lS08>PX872^2_xf&~_xDNZT5ZDMgnz+9fpf?-5@ZKscp?kp>GeK;6zc2Ph8Y5JOw!5&;Z+$>9k$utuoepC(S;^a%1G)&7WZxEquXd)EENd&hP)I=zw!39yD?DA?6VS=JUAS}YF!z2WvltUN|$1zlf$z)QXtK+epbk%JxMKv@YtPLZp8Jp`)5q4Pk#abjB%lj@{v)N@nc5Hr&&*@7<=4{ve_qJbdyK~UYf4Q!!mEO%&b^mW2+&RqdR8>#!X3h!;$E#Q+R-?3$h|>w8WmF&{PNxtIN(ci=g(_KA15;JP5K+R=07J7ZQ!{ZGU`3QXD3#2L?}KHX+K7dU)hts*a<Z(E%7K+}(U9bnp;WS#q*3(rV8I%pR30EU1A-yC0->VH=m8=GqN@l71yE4cYEXJ$KvBi0JXo3$jgl2Bqm3F>vMQpXq7Wh#07`3F8m0_N3)whzK%6=vMmiuyG_;V42!*7fB0-2$Mo8E?NqOREBOI+2aEcfaHOj~X2>=RJreSTMkdU0LQ$}MjVvS^wAWjh@5F@8kg<-mIia_*aFd{&unJ_L3BqN-Z0Zc^DLBr6p>;VHp${^xs4;~cRhAH!<1`QKcK?M;s06~pxsPxc|*ex^x00QH(04N|0NP{w&C`lo;der2~Q3#R76|s^683&C*3cw5u3;;+701yNat0r0g|C5Pf7ep|G9heQ)<eq(1qrit9ZfH=4;rtnCr1WD$cs|y(zhy86kR~Dg@E9tdc6+?7?>l(un<<cFSM8!BJh;cp@cOFLY!pDkHDz#YeL(;b<~FdXJxW+9_xQqJK}beETX3Tao;_d<)0CFlUgVGBHff`rsPo`2xQc{w3Kf0c4$Pm_Ca{xOls4JG0mzqIjk*9hghAc_sJE<n-at8;H7B&w_}(Mn!DjNi^bQ`K-IS)b3P6fLD=SE<sD_by!Hy@ty}^<k=szw9Aekv~JB>dGUX8Y%V-RPkI!-WOImB_tR21J!9q)3yrYT9s-yJfy?3>gAfYIPuI?d?y1BBA$f|$4k2?`MlfU28)$nm&Lx~^L_c<KvkBA{X%qygwGev|rm3AG7GK>E!kb?jYWkDpX}$GIj1wI_1D_2DkoyQ_9t<t2BR1L?&v>{n3V8;i+TGnLl{ZPh+AAkz*Jxn_CI>GMTn)ikc(tW#}#HstaRU{c`Md=;|LKcWCnwYD2ty;o<I-qL-cs4(Qo+e@F8rf9r1v`-73NByOl5lllr(mXURs>q$1vId*Q<43BOD?4-?UmLyrJU*1SY`V6@nOy8|^vWateMsp;H1N;idazVZ3CRQ7xB)HX<!$$HjQCWD6ch9`$yt8CEEP8)R;!tsSm48)>pHn@k%&Cbeq~BN-H)B7$fkn1SB3<oWukpcIty+65Y^FbZdL}kP-#IO6y?TtZ#Ew`Q|ubVqE~)@n^&HrMeY{P?cz+1%8*O_XQyO2Wq>+Nq$ddH;#E-{ly7vUXsObOBy*t(A!YltcQC1BUDR+eFBTyAVF8t~<{)e~_)U!Weg6%+grEcbS%;X*mo<yku|=+#yo+MMJik-DccAkAUs1N!O4KA%BHOdpjKTe)SUv@6<M1~EE6GDEWD5F~>w$l}_cWjqiMp*R_EgivS>>w6?HeeVBiz~JA`&kX3!=E}MnW`9D0~kR92wX}I^7<h7U*9GvZ2y@;E>abOv7DIHa|WF<XP;JwX8K3->+_KkC9tq$**ArAO07r{7Ah_)haTLo4jm`re2@DlI!+x(PH4Ib!7HI&FzJQU-TUHpLxD+E!$V8CHZ=MnL9b!h>t+>N=FrkS(dPztd#+DEs~0ta6=Nl-$n+$bBC62ysXbnfq+|poNC1nz=N@BZ;V1C>)WxJXn?NR*YmhvgXF;e%I|`m11KGOwAR@c0p)iD7)~wI;}rfBvoTI=K6WjRC)RlHDG=(;gaoCsoo0jG{B;5rEIR)`-`2-e_Vc3!D5a9DZe){EZ{Eerw!$)XbuBvRFb89{JQ#5}z3+C&2H4BO+Q7SRwD>*6_J=_pQe7}LCyAztmPu3yW$HoACBwlC^(mY#9?8yuSm3P-fv_pgC>N}ECl?q&t4w-CfC635fV;VYe}+%KJiHQV<-whfLUhA!4*N%~sS9)#+^^GW=#fZ5A3pz44WYP(Zj+x9U8rSE0#e|v`=P<+6xb`6;=Wxapw8s3ZeqXWQm`mgx9t#vaFgKQI^Axk7PAQicsBOrc@mhw*0&KWS;C#^tY?P}u}tQM2)g?*Vp(Iy0IYitE0k<rhzAGaLi<lA!FhWP4d5X>5O57L{d3Qt>=-hMUl++&)A}bwz21tdb@n?oq8XYW46y&w7iNW>YnkY=`5jq%A3)~sr67#r`uUy-mp@iCYYC_{(?G|!4gHx8<#nmls%U2LR(0!vAnX)eRR3m=o1fJs5$5->7;Q1ffF95*x%yLXfoC^L`di?LEN?c=@H6Op7F{}W6L}T5{XLzHp`}xjkXWiC0e~D-qTNJFrbF89G<>klL6HY^zd(8%jUS<;juWZ6th1>zPQ|cBjrH0F6*=#slkeUPAtG&#Tv2D_l-P{9Y*CDut80@}g@bdP(mjr~0O6PWUAfK!q!8J7t7~KgB~jjd{sLzIzaD&3)ji*^tNPqpy24)t8aLpGRT9D&a||@q*#D9x188C0M-Q@%*tIoqG8gYY%ox5e!f6Q`RY++vy3^S)L5Cgp{>QCpt>4k+z?`7^3y%X9z@a}cGPSO#{bWK8LPA=YeHDAJtd?7`CrrL#YSGTNQ>3$U+>Bb2<SbzaV#nhQ<mIy#5-pF$KCVkZ;4=bdAUA=YbGb%=PZF!<@j15;X1RW;jll}WbTGA581e8TK)<tTTE|7~Hs7GNZiFL@et?4phK8KwQjqTo@uUKJV@hZ+)-t1`1*TPGoE*yd8*pi15e11|(j|Qpsjqde3HdW0u!9xr$O<vCktp5`+3_P~-ZMsOsl_o-sm#dV+q_T)VQPJ#{Df)??HuQjCRC3xZ*Q%f3_S7JCuYR?p45``rWotKVE44-MWFQ5N(Pso^o=Jv%^BSdBjE`f2y3<)zLWxvO+I;bmfnC6lJ%MC8I4eRn_6`bvIu_83SM1-;%~HE1EfzNQY+1>G8BPs56BcVuKu|z{U=vKV6?o~!zBsH<(lcaWL$B@3v2s6@!VVuqy(?IL0ibc6))Y9j+|xkRkb7`Pzyg%fjsrLp&Dgv4$zGQEyFE-fBFwA2V(T9WDP9c5{l$D)lus~CzpVV4gl=X^|GdoBStt#UMW=Qk4L+$-BbE08N*dOPa5N|tYrgDrIV6DwivroM7)3>t6Nr2s>E2CrnDJ#&)hyaN;iHAihH1*6pX{}6*<cbY1mK1##c@4<^)#ip!!LlWu@L%CCJ)<>GBG%rMS;C1Xp2|1nfdU)zrv6TBC?>AbLwwQ8GkgccE0Xy^8NmDa08XvRy{`2hYK>bRSr3F%l-8Lda5=Rr^N--ef}fn$q-j0Z>o-K*<L&j2*aM?)kRo>JbvNR30PNXd3=(t*Xc#>DRcBcIn*~JTIj@d~1SdUMyIN$<S3W&9=BP%85;4<n%%eo0*fOeo7q-@e%)LN?II{SCD?vurCn_YBfJXF~bgo6cFTMxcttZN>*@{<_KYZAZbZVMfLoJ&05Z{Egs_(X>%}S#^I2z5QCt38>iAJ{!|1`Pxn}6j2c<Wc&#k_x$C63prK-q!nLKWTvWH&cc7qEcz23U?#vOvOp>Xie`X9hZBUEFZ0RXqnP&oF^1E0mKPNA#vMI6#L{<4$$3b)0q5D6xeNtkQH8QoWI~)s5oZ}m~8mf0j3&HW9y?vvtyP)mSldS;JZ0Sz~y*p~V5=c_nEipG><tc6ttnrfb;2^Xf5yG|D{-kxN!Gkl`n;Sm4|55L%hHRWVqyyNT)5?3H>MhW`2`3x0S5%s-H+}J~C$IJFEemT)uX+7tAc!IJ*p(;ih>`daGq&L>0lxD&MSGtZ4dgfQP&5R$tQZ;V`oggHvS;JnPjp~S(2j2hBBkK=VA~O>GlkL^PNAU@iZN=>VZgBc-t+qq8k43M8Boc*XtQ{&v$zxnyF)FEpR%G3S+gK9@%naTxnNHa^W0Y9#r4GV>km;5kVH`SIo`P?24X)NOS}$tFq8Y#<bQi>?%583kMyi956&wAU1pweoh64J+lmrboB;<?2{5h?RFJs;f%_BvO5?q*Vw}w^E4@X^7dnaIrI9}WIPh;ewBx+v0JScU@`Ca`Ayf9MSCFcrq<~Db|0=A2D92aStUEfRwY4Rdz$oq#l{V=bxGE@-g&UgBOaV8`&#_=+4VhQk$9;oIW%>tp#y?6Zx(nK}P_Z`khA!mDO#ykT%j!lM8^m^c5e$VaJ}QQgKL?T_Io&0A%f0`$|IwOaUMWZKMHhw$nOHwMDV`oWD4!8Yo96L0O<2Ye4K;$f?NJY7e;E$EY-P|_cVR<Ou!MMnZzWbDZd`ZVrFLDgk(w!>qjzf%(6EXI?x&#FvZF_y4uIC9Q*8bKHC3e{oCRWJoy_R5EUBoZBc}AS^2n8?Bma#uUA-TMA}2qg;ADV~8#S_%G-SVPw2PP)@omLZ#T*$MNtQ;8c+3$k@(SHb)xX{ilTlYc13<FO#0WQxYsRYwc^-n!)r{8y>*!K=R<M{$p-?O^tP*iAqj^luf`+>M<{_u8VE__oAhC8JG_LVRK<gQ>`l;A@v_)C8^%URnCMQa|nO!E3j_r+(g0G|9IA0KJkQ*0{es68q1l=a9n)s}-Q~1?jV%?NJ+Sc+RH&cQgcD3u3P4w=ClYW&its>?Lwx93Fcie80^KIHf;CJ7B@0pGfzHQ&kS=GRuAAs%~sf$|Z%L<*^@>7U4M0k}EBvm^BuE=2Dd~2qVVCH!b0pE84;N6Nx;o^_SY(I*S!<3wb;i;Mbt`smu4hWNonm%{||3KribV0R+P_GB?^`DaF!Ii8nL>9NidmZ0LU3y8kv0Fd&T~)0|hPRj04i)zfijSmmH<9lUCr!hf!3c}tjQY%Z1V*?#$|B+OvZS!FqwESt*ubZpI!h-#)QEks0*dHzBeXXEZeMaeFyY(f*(v-%R^;EuhhWxW;8$&I*nBNbvPv|1f2XcR*KqSQHYjqi0hTZ_#Kb9qHZiO2>f?sYb3*EP@6k-0z+LN<%e6^hME?wbQS(na(v`Rz&Xk7h5|q>nXf|~(p3uU`izk|sxx?M<qnv=6uYnJSQ{!<p%;IlW?l{B0FRvJb9$5N?%--7S_@q4Dt`xRwsWo5}Bx2yeTd&>giFL`t4QgL#+ku$WNSrdF1{V{`3Hd#m_V)A^#-fMu5As#q78&>xz5RHw4X)QebpJA-(_60NR}@GrDoZjCi*WV+{z-D|?U3DK6|)shJfXGT8By^YG~*u#&n@JJpvIngZa*J%!uR{io}{@-4RrHYDH!J&&$a`}0=PP{z4R2(PU~2|#`##V7zRA7+b$-VSu(Lj6o~8#k!+N9In@CITE|Zs#s$nO&<MMs>13Ln^lZKjeyeddwrBqM-xS?Ta@NE3k*tw2d9GTa1BE%SrijsCXnSI7Jdj>~(pNGTawir~OcoX@3AH+~klaWm<!9hci6-OQ6zLcCW0mmdxk3k;lZoOZw1km*7|j2lgupkP?LjyY+L_=~VgRjSibg^17NNwHl@}RO=(oNr?RwbE48(AFM#cU6gj%BctV6c#0%wF+Nr9<|{YW!hg}|RZTF<*DQEAEVd-@#(N<hg){gh~~w-cu>BjJGn?bV3$LAgRt?2Xh+18}vB9h^SCsIaI7)JO~WM-X)?^M}lRNJ4&}QUV<O3nSgX$<ZNto(>q9w8NAw92A->4J9T^1^lNY7TngQ3OA;h+UiqH<&(XFJ4x%HZydpOjQ;rb#^BaFXkQ#gR+piQ`MeUweG`>c5ot=3$1?RQexZ#s8d0;Ghb!xw8x=3VMSKQsd5t1Gh7&k2nFQO(QNgi)s=9A_otJpjt1gu;4Cpr?tB3ZmhUsm8HITHTR1wY08!EWw7F*(5@G$@?#+vm~u~jS9oxxJ+f)ncnCn7h`5nvu3%f>;&HB@3%(kt1$lg&>;Q05kTDVEuP08xp*cnL{Q73-m6D-FA9toz_MH~m!KG)F;~KUl4#^}jfZ*+b5O&P;N%0%~uJGV%>g#MAKq`auv%&vjBi&vXi;a?*0uX{yt)>j`8w53V2eVKiFvQ2kgID4fKS+oTGK{(8vn14d(STX`r6USkodMOyT#AT)>?%|RB}iT@N^e?f(-1$>H}ObP#`qSvn52nsnPQ==)302wA`q`!VfXa3-C-{HUXzsk(^CN+%bR;;%d3X95Vi31mG-!ZRC1v}#HD5lWt--f$$?GjeL%hdM6n$B>bVnt5Wk?I60fr`t9je_|&=7@UxhVVs=hc95bL0>7lpL3F5^}vcY>0w`c^3M3Riz!jy(W0YUaU16~z}E5fMP!B^oLjqp4n}!$6lB)PNh*hOq&4gm)z(9ee*+mN>6gZX09W_xi;?bCt;BO)iS|Fl?JDLJM8wh@?P&M^B_6lPEdaDLO$w=ko}&V-s&-E?Qg#O8l`^QGy;qbsu#mPM%Njh7&}B84X7_K#e+a?F@Ub&GHTICY0)#T{C!V%gQ6}7ggo)Q+1_ilEEf>>M>K}8PaV6EoK#=;Df*q$R5tb_VnU*>L;s@oku}?g@lSQW|CP9#cVtL~h4FYz3QQBfXoVVL+DZ+6-GQz!lCyBQS;w0WA8DO^qw>SAMD{{9RAYbsY$d)cJ*syt`ChVUZ`cIa9Mgyx{hepigXZiBE3S)4)p*&3q)jS$F8%>tNUy0;TZBPJ443Qkquy|kkPua-n$J6(6gJnX|gA6lUPnhrT_|ul&)#s)EF9@8B71Llc&|?M`W~(FzuwqtjhL5hklB!}+a~4e1DhlX?;&QabxiwEcH82yv^Dj}9Vk-erS7r$LH`OnD&YnkxL?lRR{&XI=Cq<V)ymTj%NE%gpP(>3HM+SZ?rkZeIzNPLsL|1=FK`{c6DTJONSE0ENSb?@q>Us?FvQE}oV!>XPMnNkw;{=&a$BX<JqlHg41ify`{7Ps!-FnJ_v?xgHHO;fr*N=(xVs8PB91WP&1L{wek2eO;K(gqfI`CK?`3UC*<)tqUdZpE@8sIt8;{3Z9_LQ1~vEoSK6P$#|zV8p4$iKUde@qk0JLmNRhCUChF_HWPSnn?KgB^`^;9v%+!}~>84Dm@W+1^P0(^<Ji*$GKS3C^%$HF}Jx8Ac1@@pa1rjI-t%5UD=63J_V|y17=!C_6!P#29iGQV$Jk|MowfYV`eV8Y357(tLc;lDk(bj#=%j-JZZ3qLy%(`uSFSHsFjBHYS|cqa@5H!*&Ptc4X?kF3M;@Xn_!9Q>b9&qNC$mi%JN`gj*@{@6K&5wkInj{s~IL7z1RI-yn)QKSV7LQqCYtPpZgGu3q##yajCm%ZA8PiPPPVMFTiE_O_sL|L@U}%m!zuDCp5?mfTS;n>&n1a(?k+N@3^za;%Ui_yANy^&;i*cty|DQo&*xY#(*U^T(DdMGyf>!UV2|Mr<JWS;Hf}f2R*{6(*&S$5?I(((~0J>9Fmz_cumtXrXsYS~8u<VqWn~7(rL4rl7^s%<`V8Fa-mU;VpJv#)*2FG6+<v%H)7q6(F<qh!P@zY}?mjW=M9KYyrC`^DRpQ`3-@6xI-ih4#^jxzVG2ehjS!nl@tQfUKnJY$cj{4>=WH?CZl3H#0aAptjF%%-zEncv$cqXnOFS;*q?&*e-4dF_Y%W2Fa&E_=czDh^i;fUc>x~`B|(VGLdhT-qiNQP(l1ayPRnzBOt7<M9(?I!7dfLN4&hLS?qmD&liFeXQ#d{0G2cd_IYeKyl0J^w@~#9yd@iqfy@?G`ntC#NiZ%;MFYW!MoTIScz)0bDuKp0FhXDorQBruuaj&ZQ04zI6^iyI<*UQs$#{`;=j#k_|WQMdI(2g*;f!9|siy?K`INH@Wq;i!D?LY%GvH*kfe4`<F=9^`z4hW+%fZMd)$MLw*M(Z{pA_U`(*#0muD1p{6!@V546e|;TDQi{RZGGSrh4Mgs!JK-X_Z-!hZt&lwejQmT;BCGb`aBd0Lk*^mgO1zhpiPx15ib)IgY2c?hTldwrZzdN*m_RBOnEi?(6n8>N(8Z{+L|hcAdiYz3?I*GFTJ%tECZ#;zsAC0f`<e|?jT-&z!4Z2wmII6qwu6TH0^J2QqFG?T^AZmi{KTE8Aa$5R}lmAmt07aLbeq&9u)@3d41~Om>cM&(^We#%=2W}Jdg0k{KAo4w8fx2wj&*42^DtT&4(V45xF~8voqo~p4+-AjkS_Zo|4`x1oCoN{bhO(!+47fP90V_=!luyfX(H;wL4O4_Lt!#ssYRf4E2BTz2E`=e0-S%G%m)16&6OhtZ^VNp^62D4Z6W{Y+!MAxV{z$uI?~TUJALoar$jATSd^<Tv7fg7dZNpZl%pO<akf(l7~BWszE$#j2Q0patG1l!mn@J>+fMYD<|hC9{ap5<G8~L!|P$gP|9nFTpPV0!8Yh8=s}*%m)u9KB3c7xu}<IBF@A!Bx+VGK*#mBgf~PWw8$~L1MHx)}^(U8ELc*m!F*2|{?Lr3JQiTK}T;hllbOSOMW?h1`8a!jjl#|~<=eB<wxAD~U)72^JpxZVpKT~DH8NRbM4U0I-Nz!HXSs_<k&cM~Dl7)<nc$GvAH2?oE>Roo&4=+U#?5^T5VoPX=q(Bp3mR%BA1SO(flk%c~=>2sQ0oF7*xbQNKk^$XY!UfmL?q(&cS3YkwP-!W42JR=)SC);o6{$*kbUnkh(6qc3q*J1`5X|V3zCw`TdyR?MeIF0}G&P6?yv(C4i_G%DO5em_O~n6tY5TS=oETg&)82)cy3^PM#*CD^=s64dBNqV?$C^r8%yLS&uP_o^*?fQ`1D2?;CWfw7(nzm`fTyBpNPrtN0)k5sk%J4}im}?4OsyKX)$u;us%KQRQu@m|o02kz6idnvI+Og}k#^>a?{w#t{nn)~(ornl#82_N?NPL^a%K&z>c&BU6BZ(6;4FGTN$8mFip4VRBhcj@;{=JEgQ`!uZspcZlu7|sGU)b*h5ra0WHf?#ZUGQ%z(GV;I6c4s!x^d2foxo^W}ABZ<hJ^Z;ssElb=U%pRaxj}SKO;A{AbsnJ{Rbb&@OIUKw6P=RGrLLM6!DFqY%Bwrko!Qmjl1+OL-xT0j|&G<`xIL`(kA?>xCkU)eD3*M8eNyv4AyR<eY`WagYMMEe|TWWuCQQzi2E|txfCLaL<)8^um&5?SN8Ab;pP``HujsCA{oHXtL2515LA#&7PKdEiz{ar|jIP+o>l9wBNxhs=b<%PbYhma-v-$khBJlVSAf7UN`?vB`Rb*0%5g>@OCX#=6wXUe}0~?->)8cCNGvKBG5t^v{AYFNr5((2I~!!I2Q;^dca2?Q!SBm6lF}hK@Y25YRl`lVi|D|U659dMqPLisn(Z3Q-s(3{R<9LR{-d24PH6k8poSrEMli&i8C^ZBKMf=-HftRu@|oZU{gvZJNQj<abF0qU1Pm;Y_ylC(JE*T6XC`RQksv+OJAT2^FNi(+AT$yq;;sF$)@qX7bRJ0B-JCo08CIzzNiScs+#+@ZCtLul_f*bx)t4SdqG+}aldVq-U5%i+N@!8L4jtV0`rY(@bdhFu5?m%{4G8r|K8^y9}R4mht!ZJX=L_D9;3@zZ6}P+rVNJ{yI%vZm&R0|aTTvG`ZEt#B@4yi?nzP7`NZQ{SazNo9!vN43O8t1f?ofAD)bo@cLA%Yl-R~NA65v9=NIv}+L_^h5i-H!#cziM;;uhT3)w3qfM>d$lj}VNl<kb#=hOEBZKwA%^<llN#t=n@I2A!0ZeBZ}Zo;*r;F|DeQv~V5y~$<z)i!#Aqfs2H>20|Lg(qO>u49X4+@xT<<V2goE>WVOk_4F(3Av_kgJ+k!yJ^TW*hS|}*Qx)MiNU}(K*Csoo_H5_QgC!j*&mgA6wk&>UFgcQ3YIT;Jwag#UU&PKC=0q%ptn7Ci!>B*_9^iCgZ_e8-s$$cDFu%iWDjXYsvQ?zMosLqV7gN7TIs-aJ|zZLEr;1&zXu15R7RbwT-EO1P#GVe(R0r?2^dE%n7k~h`0N7}C+oj(An{(k>s$i`_3;-!yrmFn5@O0wTU>b*o=<hUPR-lDbZk1IRHDsZb1jNB(LOe8_>=F@-{I$4Qtm`6@|JTLl!Pjn$L^Vo!1m??zxp&lU;D}u_B&ye@gsg^KZyS!c?)4Swt%@fJSR7)*b(2poAZjycC%HG)!xj$oF;0iLP=tp)U?q5+9SoagzxAH3~K<|Ko|!Nprx<_p=D%KwgUj?1Z@Cp0BZn~2YV4UJas1Se}RpM72ahL4Rs-eC&?dk$Ktcnqaqgb95U8Hl^UZFg7H5C*)VlX+LE_rK&7qDDX*EF+yi(*vfQqSm6X_KU%t8fjI-~J@l>}+ylYulH?q;Md&!5T+{lZKaI&-ag%K<o3s?(PD5OvD`NxB!+UtkubRK7CeiF07+J{iEHq+1KuC9hfJfw9w`w}{RwCa3e$8PU9<b^&$y<2TJsqI0@rHyOhq?b@v{8HSu*U%%n<NLW7=4cpwSMoeECy#}xnkDK|p1kseUs^BZcFZoRHT~6L7A<V!TjIhC??u(5k^5O(kp(OF?qwry^o@y|MHcxhlS)<TD7;eF7Kz;nwF&Vg>{~8KH+wrbnzqM+=Ef9CTM``S#`wIqH@vkwG1pgUd+zJsSA6?zbTp)juirn$UjzaXFwR<?IsyZd!GzcZm#_o-;f?J<2=$N*03Y1#BC$Qhy?CaGx^gcuq6-=?KG&6wth;NZ-+~l;F?Megmp4Qk3_5}in?`-kEypY25SpoAI_&blP4>~p^|<|IEYjVsWb>|~MlH*G8}Gfd9EP^2!%D`y0rTPrV8CHIP}4YNYdXV_LQ?FKm6?i=2#LrkOtG*AMkI4<8BFDK&IKHcK?xGRZgLdeqEWoC<e6)4%968lamAz?B0HpYGX?y_&71tCd=~Is0~9UfZKV7JwN%${iy)<|r3NlLQt6guqx4#sy_hFJtL%AwwNz&PwvhSBuLRrxZjv$%S)$=N!x3>b&je9sO^u)AS4j)gp;8u3f!tZqJUew8p;I7%OuE4X)9myPnie4VnEXk}Xq}i`c_p}GW=nBFXbdFc)x);gOC%jYC?)9B6j~{(OWFVu7Joo5Is-h<CGv7`;_t2}Fx2Y%$Uz=KgYkfbGT{%yw(PwlU>Ye#lV}L4t3at3beoq&S>6@UkeHH<85@~RJjgtRs`j&AIF`kFhk`a3B((9!ptNrwA5$79Bk!RWs_fXoCLCxGL}5-Cexh{&FAC&fLb?H^CIPt#TDc{#kZ^}X#^Bm=mIXH5u)J<RH}tX!pdY_oJ19ad9sV$tz(6{z!a*A*WsTt|WY@9%{0uYT@Z`#53>bt0);g!x15^MX#1noFc=UaTFQOHJDPqnc5z*&E#4>|Q4{^e`4y(R@`hfhGckDm=6Zjv{3HX0?7)+pc)u4Q@Apl8Z6ok}{7_T^ZYL;FCq#IP<QM%9+PaG3NJX)W(dXAtcBnmz60MS#Kvy#s^gX5~`wS|G?W8UK5@3)*}@S9X5z`k)aPu~<zEZ+!G$Q2XK1b!^taj+cf4f@P0HV8<fSz3jaWxyWZW4%0q*3+Md>rw2{*UK|)^>pqdjJGcWJEnb=6vD~w6+LWy5k{CtsJ4)-TWMCY6yEV0M&q3v;LB8Ff4tUx;L;itV?OJ;1DCa6xhc!wp$hlyQl>9u>1VXbJK9R(p=h>h&3VgYlDfttNLO6CmY?mhd?$fyYK#{?MnL~OXnFj~Av-23MmTBEC+etk5%8X2k(B>c1c|*lAvJ_2+Ausr-gimrU!s)Rdg$zA%W<@~6fV9TrZ~Bz<a~QjhzN1={)zh*Mh<>=GbOUrhQZ_O!c;}JR%dmwI%@JbtM0(nNOS_6v6oI%6pr*6PmB0e-1y_k7NBo9-w7KEZ{c9MQ!K%k53!$p@v3aHm+AJxn(5Sg%F6PJEKe2hFvb=?9(KB0M+(zO=5{7SlkWwOOkU#4p@BJ&c(Q2S1*BFCOV;JK?<F{|zD`)f440xljRgVwdrv`x0~w`#89Y0QAXKG#x9=ZplgJ#US#HH+2URbzV*_v9u#ThA9kY7JXi>%QB>CJUlg^-GX~cmtk=a5eI(Y~u2-p4{iv&tu6K|KU3b36|7U)fRd>Ap^W;N(ba@7q?gb}lLG?SxhiqxQ8Wx|PlAqMs=13Zo(Qr=J>A*K)}4Cd`!hnv4j%~7jmd9?Xe?vZW2k0oNcSy9->#>~7K)&Q~=MQ0XVraQ^hDFK(Ng$@;3GR-5r`GKZ4Hu*8H)Is#zziJR4V>KqowI@gj!`$C=*>9L%PBp6+DJBH`FQ~^q>LMP5@Ydvhr`v?WQLC=Y!~u0r8L@WAsT^WP*P4|K8gGsg^o}S=WrSRr=al1VVW3yqXPnE&vw5Fm7+z+LuM)zoE;{=-5{I09qEgfc=<WA<IOFKNU(#^3-*SUVaYFDu-E1sY$EAJFQwl4`^Q+DLj!#Y_K)fIsz&;KYlN!Y{(*PKp-21EU?$Y-G_;%Gm#Uh=i)#BYuvv+pu(D3r{wN3PNnJt)gxUsBgXmc?vDtX+;T}Cw_L_iTxqXbWGi*^3;L<{<DS1M{jntkW2KLtmRn9?cfpw27_g)V2m+8~$cl8AD!ddn#UB~auHRhaH}N`z--fD0ZA+<<g~K=Qrsx@0S1D0VPu@zOB8&1Pk}K$P=Eos|jx+_+fR1u<AMb?*otV@XOz>cs(t8@<CxPQSbDmc(tAxpeaG+qN3!^rNR+={P|~Fo0|<MK-8iDi6gvZ6lp1<P~aVlQ#|~c3z8*>72$mYBo<<hmT_gg`X<SQ5~jSr~uZ4TsjW*Vv_`tz}P;m`+LU@w~y%f8A$<!RjUGAr)UY|p0}~MUlY~z47*m+p<0dMK}>X~6?C$df!=yKhRJl3Jq{7DNJ2D~*Ix^_etcvDDqj!CqQU%94@H9`rvk;<_T|s(_SBuNy1GG&z#`JB?o|wg5nt<9Gu2}(Jj<bnDiQCFyO0i0)fx{!2ew&KteB;fz7Fkco@$V9>x%%&7)~k-lYtf+4ft7aZ+cXU_}D+}wCR(oQKBlb`{WGTpPgjFXERB9LEwTX<C4Za-_YDdId)q#1%MU}T-m39MLo;lT8og#2{F3wFZkO#?YQEd5>!XK+_?uELGPJ{MZpDlkz6{uUIE*Sp3lLZz&{=L5?$l8Qmui+Rr@Cx+(mKyq=1}%{Hyi#5JO$elN@S|%wQFnBLG8QmkB#|4`4)1sCTv45h}nL_1H^~G`bm+`KfH=snz7i&)o3=k)k`G)YyOqhAVm73UyY%{<TAuh4l8;iFYkML6FkTJ-oWYXIza)(BSqG1RAml-mW<k`4~bOEoZ%g_rB@te&9b(1#Km=QF-i9zHiQT8fB;+5y<`OV1lRzz=t%nJf43MMv3tj{a@kCderfu8s-E=LiJYhuTq6LL!b`7&A18EW6WsksjQVQ=)}YcjJ^i<2sPT96yl;4zbSJne3Sadbi0^q^2)_*LTW4~yzSv1Ry0S}k`Sp$3dJQNe;`XY*0X0sUv-=oat7b>e3cQ1CU70kWKxe|8rHzjhArw5B4AtE%8xq4Iow;756~g4RLchJP6Gi`ogen*`0}fE8$d-#JT<#T+Sc6bJ4X|U?Z79x;dXSkr(@i#EoaDe=P@~sAZ&@ym!zNHBJu*LWvP%YBFeNBIHYCnkd-splVotr^l9?GB{udz*+vkGKUEQH%lypnxc=ZZlZg3_YG!MNH&mdtM3fLn=RCe9MzG3VBZO)zi{>4|p}^;(wEwaw-UD7B4h1}I_eA2f^w3}tA3g}7iJSqoY?*YLJ`9=Co~6gGaHiT~<n`3-o9LE{Ll6*cnk47hqg2e9TgM|_R|8YvcI*kVbbRn!fe@fZC*u{g0M0L{YQ-v8mlI)QXB+_c+)S*5M8!`D*R*YUUb<oS8F$)-0($bPky#n)`M^Pf%r)%@Qs79ei9@M`qY@D^JMQ&Am%l|0j)0Y{J=QlnLm*o$>+Dl*wlS{`!qaI#6cHqj=|wWit4%7PdZCrqlfXbLS^CPWYbPe*egC>4iCMR-HP*St@W`wII$1yktq>O0Z#W$Y<?32|DpO;QhWzVx5vEak+2FsZr9xT^gcM%XwaK+4E<JiTwD}Zzqsak10yg9kG;~uepm7CSZC}r5TrUu`926RQks2IO_LeDV5mtr>#9e~3J0F63{1XM`pqie4zmE9h5*u_;h_xW|hF=1#ueyVi2*LOLe~Gdf&c~%Mz*WMZ0FR;+Lc7b@g|%S8pBchiBY@N5GcN6x4zcUT$QEvtDjboWE!Nsw(3Ra8zbvsouMQ2koIeP3A_0JN60aTdNL%B^y*)L0n5q<<%R_>dA(m%ojcq1CtSsxIB<QdNenk}9=M7icd(Ds_DSBoCDexPDgD(!6W-5cBi>udFk-K6yNwfTMGV3N<Xb64$QQEN$1<Xy09?%=4_<-5BuO3BfXLaXMrJh28nJ@_*lh|`wQAoqmwRU<y7OQclF*F{a-D@;#z-Sm)y{Wm5y<b&Szdg(VG|(c{CZwdVaJ;9v8{Es(vMd6?dv`DcaYQmZ*PhX{=)R3L>YSfA0u%IO0nyWgT{mmPT|Hmm`(V=p0)eQ*fdv|6{t1zjKjV>;3##j~iRu0Y42A$ZZ*UC90LB2t01itC5+Q-^B_Jh8TP<;6=LCqWus^dzBX|f7wvSw5r?-}&?B-);C7}PpVg3ji(Ij?Ra8rt|`y6u$-&e@MQ|Z`sbN~sSngiNZ^57<ukU(z{1kK{D*1lgpBeuv$Y1ILu1>Dv^qlcP-ID|cr5SNHh0Wn<=hETnYq@5rwKgQXl5wE<8efB~l7Hm2~yHu-K$m#@Y22C-h@P}BKRNMtuRg-%HC2;!(>tI5$4+$YM-1!M)=VJnWq7KR+EJO&55MkOC6>*TUn?O8`SX7cJkTt_iqK|@b5+B$ZMmKaICTE&^afC{Y%WdwjQA?m@coAC>(Lkn(=0OhdH!Uo4BN0IiBE&o)3+Wu~Lj+PB7-6p-`e?@xu!D|@ffw~<w0%eVlA0NSrGMtd+?|Gq$r1jJOv_Fd)cbIVjYI%+eq2FBjs9B%oiHJ6wtZSV+F(2YI+18F*wg5YCnhLt33-SKA;<GV$OCucIDAGRI{~+L?DWMabjF9M_#?BU<Zx41-9@ZIgakgzz2j{TUe0*<d26`wj9-K=G+Bt48Acj0Pcuny8=>?0fN&+kcCh2n8VKTt@K{XPo6%u2Q>foC4>Ji@`-psOVGwpCw7}r-@R)?{VGzF`G2F$MGxBbmScCO0Dhn;aHAch2HxXF*a3gyx?7hZ~yYekDRAXVANAL4fT`b}u+;66mv-W|Yj+Q{j8=Q#@;bWqrZ^QUKTdWUN(8Pk+{eDTeh>);ZViprnCgi?^PG_7aOaw#3Ats2xMwrL~9~uE1x7aN;w-DQ6x);L5*f6sow)70S!x}v0h)ftU;u{mbP=y!^o^-`?2y1AJ;hDOdCTc8jZsByBx&<ue5df<IWXeQYsyKjW1if2$s_zxFY&X5o&VvApG~_TLjSE9RCMLsaFx2#HqVqVBDWKs%FfT|j!3kUOK)yRH7(<C*2_`xMOzvUy%uVIZ3k$BZ$1?J07~wlIwrYkP5CK4nV<sfyx{Bn%;l4!QbF9*HN{UHzOj$UQ3yVZf*+V>fdiex~wx}}~WVh1+gMttcD2s}vL)xl$lnw&{V~eB`%qUaR+-aH){n(Xp$mW|&``P1s69EN`_g~ZG#7`}n+ehopiNjla_loC@2{y#VzYmU()mITL@q}T35_%J^zw-aVUQ@juh_;(*l{%GzGe7&UFM>HtLn*q`w#C#E80%f2FXb3-u9$_hqX4K<5!=*nobV*eIfU**&Jr~AuBkfl)rE-Z5Cn#G=t}CLvDrC7?@?W%`dBR+lsn2yQ=IqnzOcy|%TwN01m{#IN#G2w?{;S33lQkomgvCjU_p@)&e1CaLl4}ufn~Altu(~MM9@x7Z8Jh#&iJ^``Z#K{C(1@;09F_k#`+wlZ&1(etu?nWQ64)bkP=5-eLDEjq7O%lp$r@eT3Ty3OqB1kBGAoC_F3|L#N>|UXkW81Ilw0ffFEtL&ayws$h)vG)cmJqWE_ZfPwP(C*^3p?l1$<5ziJR!>X;*9ZpGT`Il{K8_Jcxd{DZZoed2!vbb!Vg9o)cq$4<4_+!dqweln~_%2sALsQ;#bdlPh;G(5dmI|qmL_OY7}V30K#z^L&*Ld~iM0FzpKb6N8mgeiKLFf-JN=}Opy)BR4s8pk^r(U=Kjg~9<72xLJ*In3%CQpfsQa`r$lYjFrCq1hX9t)#gOZBE(W<+C;V9=(k(#!LAMq$Q+UWy2C@5A2a5CBH)|BJ_)Off;JP1J-|A3FPc}{MRTIad$SVg9zjJWZbt+_6W&x{{$jL=#2<kbi|NAa%~?>(!xH0X<n;vTTSq^p#115sI1s91)!@#9Jw#{Oa4GHS5u_j$@Neqvqtyh>DlyVoeEGoDcDRNF!6an&>8V)F4BNFC{Z@%0-xq^mGPDl4dsmbrUO*9Z$>MFCw+i3OO?_xO=4+=ka9s$?712@dkTZRVt!_s)P4k)!b8)X{F^V@(NG8e8&UPaeM%qgb2R>bC`%BqIdB;_Z@<)v_{9HVS?;+Q(|+p(I+)-z+b-c`DcX}hW|8(k^8vq9u{S5Y)QYH9kJ<Xha}4AeOk)m}L0c1Dc2kw^(~1PiucZPjnK$Eqh-CfWg5+WdW%~HDb(B`Rn;RKwF34RA*p{^A<==lY<8rRQN)#&A_kR~fpbBY_Z3PCSW#?Sl2quRiNAEi4rU!f$3Evsa`vQAn2?fU7M$nVkf&jL;@TWHH1gY5N<u+vyUr8S5-s)NN@j-zapx<`1^>Oxe7MU`E+zV_9==4Z{r2_(pZQ!bc4%Pm4;<Pd}H1XiTu2BoA1?<uH4vN#LnG`GHvinouOwFu7Y8z80O+d_kV|v@ISO(3px|Vex^e@9JQa?$86|uUMsbvaFpCAroLWYQuJ&!;z24mrQ`d>iu$vLSgtM`j{&tWb;4-?Yp+cEto(@L`SnV76_I<&dwmMc#srE4f!i2ELuMcZ-%Qk;3_NO~ohbtIiVG7ep`ipzS5Z7mXPyYolE<ea3XFzd1|_I5fJFH9i{i?I1!D-tus;nCVxgcL}7=k+$qTi37W*gsXqc9art=rj!CYO=384NFAKa<HWIJPf~#sWOTlWle0o64xEE_7(kzu<Ca$1eOsFy|uo7amcXneU1)SVhbxW&W~i<JN45g+LXRz;7zd|8NkS24sp6J{D82XPR4mKNm`BHF-=K#8}CV&bcQkzF>9dJWELf^>^iS-3#n$qB$Ql5q!2(Ho&e-gkVXTq(RHP_+3ywExXM7^&GVd@A_M>95hng(7i2_(6V7(4%EQc90sM}hf0iHF+MZTV<$2Qc>DXcMHlR(#l3d)}N{in#qw>DjLxb4(R-T13rIuPJ-Yj>?GKz}}UBJybgsD}wB_9sUh{)Fj!Vugf)<xn7<4^aAZ{S996453p645>!6R9aeAntqXs!7NV4;C(}WrF9-!UBepvZ(pbWCrIyK??kA5Qk*Vl>69Ot$2_5*A$iHeIbi^KF2~Jyu8UzKcq1xyeM^>5<AMQssVXo0X-2+EFqrCT(k4q>$lAEGXyo!CCnDX!WG^D1u3)erbB@#+unJGGPo?}es#A<&i!UobHX4V&hl^G6jG6xpEcCtfVKq>Hb}9@uLa*`>f|D%#^)lK=g{rlQrD2(|6QSwoR1N&166cxI!~7D5TQ1P4HG{gV+mhCODo;BugB;Ob?k{lQ)rc4wT>Qo&S6*yhUPaMIGtzy1c#eX0@1No(CX^qogjm45x{$r21gciFwhzUY?$pvz-M=X7yVj}C&nbDu_T;cKGl)S@C!$flH#qCzSi(z5j!DfnI=`z0dQUmHc!S3eINPtbIsKaSTT1lK;=S6rbc5R+;KeGG|laW=B$F|LPv6}!@W61<1!;1<uW^AF_Z?Ey@=vrw>Mm$XK@HJoB-E*f!|p{PJSJP=7HK)IX5+m9C|-Cc|?q~{=zzP-I?2<nM_c~jPT7_0$^qYYw*aQ!_5?0HEML1j3i;@KvxAYrbKnqWQ(0j=+Bi4i%`uC6}7T?s>w(Bvu`?s;Y|`_1P}0=QIhGYDoE}XfIBX{xiz>LWfx%~Npq&W`c;FMW-<ULDhMz7&!{R)$+nG|->J$BWU1l(H+A!N5>rWgRAz(KgowHbF_tZ4m>v_KIS#jGn9u{pX5@S~u;s!7<HU4*3Y?Yu&c~aoW>t%f#%H#(Ma;qu#E1y0iv%B8k{9CDgdF(m4FjiOr7IX>wZet#K0zYY*-6ZWgY~c9S|A())8Hj4$z$rDl2OBkJU}A@@upj^kfCO*cFs*j$C>tp;%Q9lQ~9mlQ%d^_TIg~Vxh+Kry&r&vI5WRBH0&2Ikll1X0@F4giQ#hAPy!z9BE~yz^tpuz1*E#@!GUzj(}sPVL{ZIrnN_{!;sYAp)j9*m<BT}vPRw~I>)07;zfubifY}>qR$}%Vx(a;s6o73=tXFx&*dV%V{cDa@UvbGP27q6dXbme46(=z)pRoMtTZG|gfe8r3(%0r;R-7oOx#wyhSWqU|<Ke@jrU^(fe%ruskVu>1fH@x*TaN-<&?o=6@LdIKAxDiz6FF8x^Q&`;AtB+2nJRyx4h8BCR7}b^4i|lpv2RDE1T3}|O9J|wF7JO$|6vbOIZ2~9+qj>Uo3@i{h&IbrK->C2ys0|YGm9-=)1y6@A6|!NgCb$Awvzy`$EG$3jt<}kBB&YfJ-&{E;P{!QTtvncKW|mzbkmdmgaajvI?q#7r`7kw8W*qr=kc@K9gl3itg1oR$dZcdeTW5zqIVVNVhj*I&35V7Y<Oj?pIfeqGjd5M_BNKWY=^5Uc83Z$O*lxf?QYGuS)a0ZKvE~NS4SDRV<`)mie9k<7vsfPNS9Lt-~W})dM#|E0Zq+FTww<<n+7%Kr;gGiOhXZF7n93{bc@&`ViPpQ3?5Lgkm{}3a5gneenMr2saBId+kUQiHe?LZkPzSG@EAQ{zGfH8XQI})+;LAjyDJ8!#?6~mFb=-JBz56m+M9Rgqh(91xNtL+ccbl)8+EL5yVNN6Ti=MPLXx=2d_i-|N$1x^*<7_R*iQV9H3uqE#W-IL5b1DB!O`NQ*b|}D1>+w85B?O`l&0SLANtgzu%)JA(3iUq5;OafoLv^jLed7)=3C5`t(eEjMyhl^$3kkuJH^9vruTqyV!6Z6;RKCew7rYunu`puttGTx;kcMKUf)#KV+m*q6SNoXIw&liA*Tq9{SQ_{Fvm8^CkkAy)GshDBU>}f8%9VUdhh<Fy;aQqWlQLd>Xx?v0ortQ9ZzEC`6CbV&4xY<q2J-y6!}BZDo>7d@INadj+_w1dd|Ieps;|<U46i;q)-$;S>(grYaVjK*Xi5;F&bczU*nT-&Q$9Dz^{NpGDvRijKozXxx8`V7H=XU=${$(-DLer^x&r`bnTRB?Bs{OQNneGs6<~N-5(U`sB$f^pp<O-nup6N4cEQ|kN3N+_dEnq7a?&Uz4ugd@ll-NO%1+I^<rKJT{6e95`QdckZi_dOvtXEbmh1$k4J@;j%;nDF(UuS6CXu(N#KtjC&Uy2saQF^ELS`Q7~~;`UD`uOgrr4!yB=z>eE%yOkgF%(qIFR_jA$9(KmOEY_J)CocjZ>v!43u@aI_n`GAQ^@d^QO2Grl0G=#-k-xIO;t8|2gxd(do}d4H+=JB&c+X-I{O*fQ%!+(@zaKz?V?pQ(#h<i;V*eJ8lgiIkM6YHy#lax9N`!Wks`7Ed83G79m7YW_>WcxJRFd#IA3SdPFjY%)TsOmdZJ($M0)I?EnN4jF<J?C+omfR1qKSZ$tl=qwDa3>V62b{$}#;vNx!5T%9h?1REd8xn9?y^3w!FI-D9DC)te>4Cv5uzWjmqSx@WD)?9Mse&ZbzS(1#eUK+bLsyA*fNC1*bjRlRWQVfe@dhCAKwG@(+-|p2BAIdivxzQ8?mg%}po4y94k2T*RY?umjJB~oBqY!CopLo~5Dr8E?EAKla1g(7z*`O(BrVHOq-4Mu*RKdu70}$2gw#Ml^+O=sl^)6~r?k?&nWSex&l@`b4K*HsMRO<vJX!*(53w;r@Jwda2BZzo7FU{HUBEMLDel_AnSpDYGNZ>LyI%i8_NI|*aE&4q<GOY;3*>h=Kty(T?~L@8Tsfes;9*!?z~O}=1OEc>0-x;Zh^n!VqZ-Q*7C>2{hteK@ak^Y6bZuT}6VbSUvHA{~D9+1=@a2g*1VtRNe2oiC#UUt|OVykxhfnNbo^l3d3lVKuC>3((-U<^F5lk60kl=_!f&l<4U2&a~y9ujyO4^};jZ_8{sLauzQry5HBJtQAfDJHUGUaFZhd*lj(otvLkTzycUpN>U3XXHGE1*V044v_=;;K6bav@6PVT34MsUj|DvACnuHT5^I>~D_|&kHeaOk;I;m|)U+toW&g|MTJD0fP$NXOz^2Ns3>_IBUG$c#u@^;8KzQ@;_3iz*Zc;fdmMX;>cjXqeFrKBn@vgGO~XabvH)NIp-W}1%WU&jnS2=C5#69ok7;Nw^9f?eIoB$he+{d89t*!cyORNre8awb$1#0A8~eLEw=^Jm27!1U^<S!4GqAFdo%b38KDpsQ-{fbGWZDskT^UraIhV*kr{!Y5P66=z?0Go;UGbzp)mmjhxdNvrI!O1A{2C`u^T*|5(yZ%cSFV2dIBtnK=_pvH-5>K4G<hEXwb0G{ug(xce=#DLj{rdEoGz_A3(ybHeP8T^BoW>NQlt&F?mAYX}}@T$T??s5VTH5YCyn{8k4m?OV11$)7rtfXo#PI2X}x&<H4<t19&2hON08;0u2X?|1IFc!T$tAV}ef)SROdg$bbYO8W$aSmPUv?uqJYDSXGjR2+dJQ=uYA;&}+n5ztW#f2GMvj2>#U$Y69Yd7_?4VB}Ktu_QVz<4>!7e+V2r0Oqft9JSRS#QS&m$IY|`JumEmyB<T;M_hY=UDIL@LG|H#-_OmFv(pbYVivQ6$<k(PZojF%dw0UAb`ALy0jmgleAfxBR0YHGQQhMM44OqYgFyH{um=Hn21P=}p2=V_LAE>|uEO4M8^4@VYV2lAUzyuahL8Ng#RJ`wRsZ043$DdKwD}VmqIP08P#!IVLYv<o<zs_l`$7(O7*x#emm$Lf2_~(?B#(1yK$MSFdzjivVe{YN*vAk~U{jc~<ukQ3>Y@hnqNU!5b=i4cr;u$}mCyM)CNNvuPhES%-XoW82%<jME$+?8?TAl?voT!k=Php-&PNE{|m}#pagGHU&l5?j15L0)MQit?1Y$e1KP8lSQ%|3*1orUdU*rx1BrEDURt=H&;t>ecX4rb${^-Y%NX1n;%(Hh-f`J}uP_C=<>&CNE4x%hnXKI6oon2>1uJoN{YK3O75mT&`M_feY>GZ;|pSQ!~Kol3{tp9zQg0;k$U9UHT$BIdI7bXFyf5jwX}Mwp#v$1+{Pml<qcS?PNO7KN!gHpFB~h7t^nhs;nYPKc`)TIV<lrAzV%IH7Jf3TcX@SsAg*gK?yXPp{D`(j)V*kebI|#xa+gV~>oKJ^eVa(hbM)hm`G^eVMcLxM&w3%JNWRw^^XKY#~f7@%qDaG-2rwB{yIt!Rp}_HY_<#YkySfqD2+L*ql>@l&On<{A1JNX<Ad^j?oFzQAS(gOIn+8GC+_u^~%}I@xzxI#Y`1`J6_DJk*2fS8Q(D~vSy3Uw56gZ6%8pBjmcO|p-{-}!k9zyP$AEk&R(`D`J2p%q%{54|LByBNs?<Y$?D@BO0nl#I4^t?a%mak-P;GFs_>`h@I6djgwgniaY00}-ptvG5#u7gZaFvhsL-z%<@_`r=ICZ^)(X9~D<gC>QgA`FfuH$Mq8LL6d#+i(ewAw<&qFFIOL{rhvnUoNUm({)AeSTdVD@o&`y&);_S511+7~bn>ARdoY4^e-O4!&10$m{s*BH}ix;AsU>T4oHLKE+r=n&m>MgBbY(4ga?JoqZ4O7!TT4}>4<(i5M|<_b;Mr(K`MFsesSnMdK2skBg4RaN(E%6X*Mu_zi#YA$otiJ`-&E>MR+%`8e^EDr~w0^?8`2vudKAQAxrR;a3rLg(0(@MQ}*g1wX+Ow^a@Qd?s$sw(L{0oa4OD42AqDhPvg!e8il`g1uCyx``AdLvn|U^00L3~M7<Hk(bgsj%q`J=sV^IeRKF?sA<GaZ$AAMIG((I11H54b+uKH7iM>-dj}mbjVYYF6vP)R8>^f6soO>s+yqO1l6D%RTEStU2H6k;;y!^mo1dG8t)GV;lZ~G4<sqS1l6O?BDIATs?t>D<%@1AIjX4%WrpyeD?E^p%1i+Qah~h)fSUE<^td>X$JLm>IWLq_qpV6j(DSqh1frTwjOz3^C*{RaE=T_JJ}Fbs+hf>Rt<vM^9Cax^j1f!d&dw;^KSHUUbMaN%SYK=}u=DorZS1j0Yn8Hn-MOALF>zv?4~vV%qaD_1;Tn_f%}ykJwC$)p)}(gH&LjOPT~5~|#Ll{7RkCQ`ox~hV%}R6T34f+^@O_?}%c<e`EGyCJmbCsLKDnzC3JJ@C078*p6wTTs`wA(WpJ5h8XZ<?#+}b>g<<gwwuIq12F|}HpK;1K&{-k!J!xpiw9=YbRc`jroYfI;t<Y4aH+4K5Z8ol06v0DnI2HE|G<gjx%-XbO=gtV)YAN$6-+IF#WgZaf|Gs)wynZRNJVz$ty$r=#og%A)(!l@&3y>Q~V?a2C~utVMvPeM2)oT@*msUw5K=womC<lJLTL6S2ZOhWlWAP6L?Pa6wuOR+v&%AJUZuQ3Y+h_2_Zd_jmY3k%g_?7AFdRezwwqNA2FCeyg^DXMFAGu-nXc5V6D<>ij`X<#xm77<kr<tx-tjuqQf&EDs8MVrs}gnRg%zH;c3L3$HJlAmPtg%BJ}hh5K-C5;n4d=OA}7n~ovR5&fDOj%4I%LPy8F^&GIu>Mpsn+od{ip1qz+(oK5^QF)BshdO5urpK8m^S;3k2&I#{)pb7c~W@YbV)p4j*!F+gUQSrjcr#imFUlejOh})0vwk*1pGQ8(CCbJOvw2EnT!36-Z1`3p^BT0LiTd#8^+bHOPJxmFk`URs=SU~?j0-C<oyhX!dLGlwTaABDu%St2)RHrl&PS^dUgM9;lF013uklR*p$+YKOKE{i31Xa3wa2W6C#QXWFp~C6G4<^YhHSmW)maLFnTx~j^rT1zr^w9S4(G=^14p|QGf^%93nU<z}I`HS9$A{^RfM}(&Cn1>5cfOZF=it>a|{bE5wQ?1ELmoh5I)l)d#Z?Fxo1{SpL(zWA&nAWEBf1p<BqB&5u^UM41#S{wEBMp|*TVACr{YWXzf?yIu0^IVnBwr8(?w*0nO$%*N?ympqZUG>S``%!&MO80sZYmVs%llS(V=tQMGtU9y^O69^)xV4O?jj$r5ul~#;zgU2-D3HwrfZDcl}cSebv_A9>BsmE$Dp7U0x^H%!y-Uj)V!Mn5++iGV6rB~94v6K#!P79~R-ioE9SYB!wNL*)yZ69VlRwHL7p4leT9bs53G!jL^NY@!RqY%0*V1y>`E{FQx1QiEHO(1kka7eh-*icxaNXC0%PYgMoDIk#O&<G>ERvJVU7OFydkMfK)>ku`8vyNKR|43n#COai-JfF-ctfD|&QJPY9rzz|?9?zHNL=FkDSv$OtIr##UEK$^)41q+>8wS>dlRJkwx*(E}jv|MHoHZNDMYpqFL<A>i@+4Q$q{@|rM5Dr09B0F13=MaI0psZqhy@FYaL@rJiYlro^K1u^^3)zD79CFbAyVb>$Zc^dq|%VAoG*}-Mq_{&fCXh)90?sn8L|UOd%Rf2l{HNMY=G|Agk3oo$F}(o*3jNBlsJ@0qoF+O!7R!rR~3^UxgkT2MADo(N2z5@U&zoxQ541Kl(4-7QtJy6h3TrnH8eCtEMx&)mKU<T+<jSG1?!4twaT)d$K&x>O<5NgRi{-QhoL%+>NGsuU4W5?OO54<iptgh<Dsh=qH!V33x(WuQ4v=)&<8f;tKq@OYv_nnbwqdA1Hyxc<`JjQC;E%y-a#DX;^MD&(GiV-<1Em0H>M2n*J5RgUU{+dV6pO=<dx@@96i}TpU>w*HD<0(l_=s_@IG`=l+T4vv;OK2byL*m(@piK^Hiy@E8{|$h*ecpQJ$5d9J8pJ*{I}nY^7KeARz(MKmaHrl1^nZnLG}YtcV{}#0r(lP{hQ*D9KXN8D$t401yxW000mG0DrXu=Dj(Wa1Zx*uw{7{c2ln*-NLN3-OUJ^q9IsNCWv&f)fn(Z;frt(l$Bk3-Mt)#4M%rTVN`!%Detha2*bX1$(6W84*aDRdY-`qP|&Xee=u=C6@<1^D{-O1<JF>EgnTXYoS&5h!UbBeI7E6No)Go%T<gNMMSuvs#xG|Cfsd<Y<!QVyTEa@=Np|o;AlCrTvc{=JhnL<lJi|)XEd++EMF<ojEE)t!Q`pqh>@8y_&IL7%n_Ru50@7cJ^+J`F)z>p(L4YTxgH0|erL#GV;I_IV`8EPfR_;aKwK!$rr4x|ROZP;cJvZ_MGpS4_d~D6~!VjJm=xu$iLzO`yNZJBO<960ZXN>?ttn>i_gtah$JFxs~py3ll%)vSPsOM|{$3)<xoJIR<J<qqL2etWjP8;NQ$cFX!K#4AX{*#NZnh0Y$W|j?XXG#>+6UeOcp<FM5>bJ2pxrHIelLop%m-A#$In%}7R6Y26pTgmZ*^=_Dr~l^ji-~@44oZB?#C7)UI_Mand_99XWt}xp7sq7cHkQ-$!rJI)7n6SU>Y}P{bc0klW$fmk(AD_3%svb}Prgn?3(^^IEwCnSx*`byDs$o&>|Z&VV;j?839^vA5er%`s`on14~OkLDFpu=nZk5|3M$)7Ow&!%SkU-r1!J(LPWJtE$X1?c?P5X^3YnD|JDyv%ch}uYW_vHjNhlQ2GA#9oOIku{NJsF}P6v;9h^?7$lq=Ue^_)jayz9mQGl`M|zMnr{TDJbKln|xHDG`akdbDV00-0a;L}R-0kJ}`KFnIjn<&i<o|9D_d)1BS(?GR3_?>MK4qIrS|r8_f4Mv`%Z6vj#6ni@ep2?Q;L!cpVUGl5u|0hO&ZLd37;B<S&m95^KaX-6|Q$=T6d74%9FG!Y_c6~{YtU242OTIFO82WvpgTinl;YLL}i2WI9sph8XFjb8cb0pnhaySh>ADh#lN3`QY9_{h-qq$7rt%O!?9AoHMFjkR$X6;KgeP1GZ7c%V2T#8ZYOsQTdL^!}-BkjYBdQ54wLYdcrJoij<w#T0j<M65TgJ1s_IU##7b1rJyVNF*Culy_@4f&Em0%ok@i#fT(zivG>KzVet6B7~xF8YISFzaTA6D)Vdtw2T;s+rGSe%-oI2&Gx!}>EiPv-ITvnX#^Z4xx5_kjTh($;;{_kao_zpm`3WUO!u1N4m*e{mV=<JI61H-B2py5fadi7hnCix>GTb46Vq;GE($tHbFKEe{grDKR>sLSIFkZZy-vL4aRJ~DY{jKct6;mt3E@Sw4ULK`Rif1Z-dM#Hw~=*iHZr`qF>%z+g7YaLa^EPhNOckIP7@kAod4lDiZ0qOnn7==e5K2i{6M<x@wwJi#y4K7Btu=!d1YU<^X#&jyHXQ3{7fe@Qq^QNqF&4XD(+SSKLl(>)qKLyG%<uW$(#ek3~uWQ^v!+VZ;3@}j&{POT32LJE(HbUhQKp_{R|X1{#_X~92eUU$I*&g78#m%E5Z0ePaC_aCJ4!6N*E<`c1Zmheh~VmrJy*ZAV&y%QHT-@Ei|Xfi<-&d?{%nzg=xa_--*n6&&|N$^<X-d1ZwuVRC~hV1Dgm%lOhN1CGX*@6A3Y4^E!WztTIa*9zcvoi_CP+2wgE-r&n2v5|NMurWsY_!5_j<Mqjb?-{ERGFL8l6M7|dchX6DMcYH5bHZPgk>SrohA_1VC={((3bCiinuyi`Q*|S=q$G)MP6H`C<_-sB;Rq}n{&CeEZ@wW*JQiZB-AgvDib8^<Uv#nlnXVay3AY@GT9ioZz?7?LsFBN`B*BDpiF_;OTtzf|bKhIORK)DH$g<`1#nme_D?eO4;4FF-nQnR(&nJC661%>S}p@Cy7Y@*fLLfsCo!jW@3g2G?FP#!q5V8bPfTU%g-jcqnTi`lw&uz(C)(Pi+bwGZQMKNH;42+61xRq*qo$cv;HDqFr0Oz(z1(Bd`>KxFTJ#QE{R(6ze7P`QN@7$$8v>jj3|4mB;y3%+W59e@du>TlIDJH0ij^y{B25;10O%#CT`PW9pfROm(@Tq)mZ0K}(wKwAWuM8TZDZPMKwbw*7vxtX7{)Nt%WCQxu>_$HE>AmRD}CT^?Q1BDzRY3_mh{;}7_^jU|fP%j%G4Yy>#S&2nhq0L7eJEbrEQ72rwb@p!5u;UB*9)DGi5*zX9Dj%20*?ouDpa<oeHSI83D0RMgT0uZ`u<W3{vz-3V#V;wK3w>r{R^N15&D`MwEk$arTf=0QVs?Bya{!W(W&bLM$gOcGp>wS+HJJ_d|D+MbDM6)-&q-YfvN9pUh?U14OC94E7I&=j!t}{n7<H?$K|FJY<-tM7`hlquV8&x#yL^jMA6kd3)fNjU-Dww)QP7jhv}>;|fPwO9QN^{t!VoqF?=0zjg;sIliOt8pY+wxYL~lYmTVf(2&A?j1yG2>HGr9==S^Tn_9I_xn6Q<XPQUaP)IDletNI7?-P(4R>Z)dQsc>pLXym5Be%X!vOM5VJsz;Hb9M#zOF_xO1P0!`I{j`jG5ThJO;x=sbQPEuS7kOQ40P-0b5O^)LST9aZ!ge>p{w`Os;X`)x0h(3&#(Vq)qEZxo~d+v{Pm?;)`w&o1R1{hk_wj=?@og<FcXb49%_MAr8NXpxEJKL%bz{t$pn&_WMMO0|?a-KFENGtrl{U2RTUaOr$xV06#D6gu@$^2^mas@|N9pX!T6=^~wo;eO4k&&N&=0)Sij7O&7Y4MHua9~Yud5K6VSBL7mIlVhpyF5%tAps3Ro#=e%GLaQn{Q@P{qN}5D66!>p58~1{Ngc*HQU0rV02wA>>mj{s$u@#Y*%5mFl$1<HXp4@s!OZ!4FExWX*iLd@?_{F(m7g0iFI1_rD7Y7%KG}<`JL$TzyF{>QTSfM(oUTHx>~o-sJ8p39xYMpX?mdB~BKR!WG`!O+G27WlP{awPP1#{1=8!M6sI)hhrk~%B&tyyeC6wwkQIeHW(Y2%fA?<vFGrM$ZKBw5%(bS{w8zj#r8bn71FSe*zW2NH3BWvpzbF_BObiX&G2;V74AR_G(1r_7UI(Wrod|S+%x3J25aV>5_56I#kim}i${=!~AsE0Ll_{nc3l@9VqjfUvxrPC(hXb@iw<iAf_1jsX`$VmU;1|<#(vyH1AK>C)P2Oe3?;D}jtkPhrHj+7M-(h9dYNoC9u5nyp~ewcR?Po?{=bj`cO(g|z5L~;=My^z2o-aS6ufgRBjJm<C<i5*$V-VRK}>%2KWFXpN#t|Da^j<7l5w7@&PIU~P`Eyw}7D>er`^{@Esrg$S@8-k4(b*x$dV65MrNMT@RVl5#ticaShMQN3)wUVSHhNZ19_4@9dNnW5f1?kbO;**gB|L`v1JpAJhrSV#mgRXO|TxVZzs$zKz&rl-ba-_V}5IeZO*|leSdD1ru&XgiX<<Fpg5z;9@2WEbnkg3{lQa>>Kz}S>kAI*b!py**wlnfu(^SO6_z9cs{8~5Nj`=Tfrpj@O`gbHG5;KcM8^~RqYIE0yl6#~6qJ{7}wDAAxHdpl3Z!Rf78ckTnS<yndrPkm_+zAWJuqYA1(7z%`SZKso9@1(k)O7#cQwvqWTJ2gy^Ws1S1qSHnE?198^(F1q_MlCo5fB-=;Jjhcg-x>hN8#pG`p|NmGUZ6Pz0|1I3&=O64xpL1>zV!bwjbr)nN#Qe}Bj$AR6BA6ab!2d_MOhN$8NTLe0tO);&4&OX4Gptq5BY+Pl#qCb>GH>!wlftf-*8i<28{P4?%hg`jBK;jY{bQ}*)PD-kQ2CVA#Ad(q=kA#tuLeF3;KCnyp%LH0vEd+uYqA0xRDTWeAo8AHblty5QL1|6EX_RBIAB#WFLe67R$((g>+sabQ*S2aRa&5j2y6%qB}X3dGMSLxQk=!8)){yhJ4ln7_PeDE6kuM+Z!t?$cMWCzsbmS%S5B}-3L*nEmu#p5<Fnj)g5VP=+pc2V^tnehT2;0@laW5vbI33VtG_jNXRll9LYGclwNY%HRE#Sn2u}Qx9w|0f;Q=nRH)v>^TS!jCAmlmvIsfrBm-#0NR4JBR8J5&XlZTx@0h#OD*p9M+IZ^YADb#l^n0_*CwR9+au3ER5|Fq_-(KP53fb(vK8|R8K*Ek#&yST1#!P3_O$JscoUAKtlICk&_$;=YPO(Io|4yoK)el6S6hAy{&oBOo4s3~w*xrE@rltl;{y~${o(7LlzLrGOEwZ98srUCGt0AyAh$Dbj%4NFi3F0VjBz-;el5qS!UZ&oCv_e%022eMf8-MxSzu*`|3WK7W`gw(KDO7LfyN3LtxY;B>L~;+k^rjR>RsjMqgdT0}%zO`qq-A4)PJBPo)}{R;6fPUXaXRlO2eW?*(0IvwJ<-H|MyHH3S68H=hq8+<*BeB7No`|3-Dvnb=b(u5<NukWwYEd)*3M5r<`kWl`L|SiX!wT10z5MUf~a?z&+DzKA%K79m&L`6k*FItLgK_GcpnLc9BeAFA9Tfr@+^x$IOFFa`51#QV8x*-kU)lKuu1vDgsVBy#3d8zY`9DTPOTa?F1`Fah9&=|j|ZR4jHS{7ZJhpwje8~r0%d*&(Zr-ge=e8}=qq#p0Q!HrpO9!@U1`OT{puM#;_%Al5}rQsxZEzWrK(J<zJ#2lNm#N}embRV5B%!Doemr|YYtDGxoe8@-wc9_^3VmCVy*enRKp=$*o8KR2g+{@4AJAp7rm4w;qRM?mhhb(^}R*<e6d-ou_m%y2g4HOL9GX27O`{PM{C&Njq`Tz=`sXG#s>W>KYVk)-`j23%Vp}|3v996PL6`Eh(oI!u9Lb+w|xxi%4q0@b`$=-)?1Xa!17fPD67vSBUifiFUERumcb0Z(tQ&USG&nHEUBLde2S2fGSMKZ%N2P!)V&;CLabf|uzI=w#d(j=T?qDR+n+WR+#Bg~>U&67<f{xew4QCDf<mzz*Hf^2Vj$Hhs#8{$W=>bfpnXQxm0sfh%xX&uo#*uE-Pg&{`~5!lra%Bg0H+x7I;8bV&TWM$+>qM!RB8PzNQBmY#TXV_%9T0!Zf%a)&sBpn?EieE2zn<0BXTdOMN5I{SD=?YbH8l8skT|&*_OYI4LY%fX^KDYXPrr%$J_w_?ub!*)pM~UKKlnG|F56OP8wd<`rc>VzJim)?CJsq-V7gFK3s|52JYjjY)WW#w@qT%eTlD{syig#$XFdioRAYMMyML(<rGw<H}Lr&18^|$NttkP@V{~p<X~n?u_X<pVzuo|nzz*`0%fF}pr|7}fQP2s!S8iLGtpQ$Eh~dMDb^`feP7ZnTV$o1a!65-Z}yI-k<B<QNGIP&)kEPU{hLVREx}->2!?uEjaaxj5F$Zh`9|eUCsF)*!)DGL7(lIsSVc5j>1oVnk)L_ara6=5Cvys)Q1KNj<xkJqCuiBV>v!e*Q)I#t-c-O8%Gl?>2i&8+L@PnS@jUW^O=N6xi9fXy`|c=J@C|xd9EA2RcG7-}h0X|ar6C9qt2rHPUJ2>C5K^HnMkG{NUqpV%gKS=u-hZyXh{VA47yJrkFt$)WxX%$hZl-c^+iC!|o3T=jTL=@(1lr?xwx|&}jS`D$O9F5A7gIS_qOzo|XJkg3PU~&x>wfoo+^NZE@M)Z#IX`a1TSmxY#AH1_OdBXI?Kl45wizbiFj5=t3@a+-@6A4Q>k0ePvuW=MP@wo9BC&so;t#IbbhS+M2lCu%K%_jynz~*NJ9~(*Fu2k(Hz;h<k<+`A0OWMQ=LL1`C))tNY_HA%VN`5`k&Jav<%R6Z28m^{=sDL~7FIpFRxgrP`AMrsgHb%U{L=}WNQn;p`pX+PgO#+6U$fHMhQtu6`60$tYWjRBGZtCvZ-K>hlPu?oB*!&Iu?E#PdF?6h8wX|Z><t@`&kkbVNAvl#FyO4hvpcF0=!Jd)dkQsbVHWa0A7@3##~$0U<v$yh#2g*gF*`R4baqVgW<-=+uW9W+t*^QS+N8F}JhyE*du`JP3;Ze$k}<HE;?YYB!Mxk@!@9Ivsx5b?+J?>sdAiqI=-b~|2+d#drkQrO+$V!R`kce@*K)4w#VqYsm>Opu$hw#d4pDw&Cjz6MaXf^h0fMtS5?JxRJ#`yG#hxu08EBvCbpj?az(`VyO-^qPpI5{#kfW-?WUK3o%pVM87bl6BX&XZBC5s1yL6K@*7`!p+r5M8nmlS@h0^ZQ+ZuhoO6rO_VZ>34Zt%D{AGca)$Kmx90pN|GeWZmF;k+r5#MFDt`^u@@s@ZXmXXsWXN=~lZ^Ej2qz@CYf6&i1=ns;B5=2HtYOwca;m03hVU!Lvv|HdnI$kgOJdKgnIhj-n|LXpIZmG{2*!J`Yj6Ns)Hy9z$OL{y`L`|9;kU*Xx^Lg$(OI23WLjupt<e*1tj&DMT!S{{rOymZDVZ)CK@R>1YpnsA^$(BZV1<Vt4^*`aIM`x+yvrlND8+in3xyA}`p1c;16bb2SR{Vbjv%JtaAx`RvR78e}Cvxa~njv&@KyQtK2tjQM@XAP3@<6#EzX;vjvVWGen>cR0_Sg98-kmW^z9{|tn+S7kS@`sg1xN7>N3TPSn03;?=%6W~&L6=xzRtT-;K7H^XF<Z(*2cjQXPJ8GkHICV2a1d%FmyR~?GK3DrDH-H><-{jXCHM3O62!?yxDZU?6G}(pOlA@DNq7j|K7S?ukgvU3QXt_6awm0TI@)*&sdJ~D{yN&nrXUCc>O<opviRU1U@w7fZiN;kb(3OkRL;xu@-&TcG!bY*c&{ZTxA~|Z>7<2^x5MH_wTc|zFRhD;BqrLuo2i87@HxHSSl|oH3IrCD!Qf5l17_lT>QFHT!8H`tn8~<X-JGKIbr0ki83^GFlJtQm<ze*De2qgiTPwa$5tO;>1f0B{ge86+{dILMz$v<=r<`(87^d(NW*jpyNhP^CNQHbeyVV*W5%OyJ@Io1Bt2!>dH-9HvRk(7~(ZldAj%aSP|oHg1sS1HfME(*;8rs;*8<Fy{GFRUiR^i#$bL(Md@B|PICL9>Y}K;+_jtY!%Se{lAW#iS&LG32y)PyBBli?4!#{D;7bVtrdg5|m?CR%cFIpp=Rq5JaMhI^i1(jZK^{(A=<<eR#`D!9tV{7=p~;aD9n}vy~n_K{!!D7_(^^k9$vij_>ZYZfiAxq_%IZK>b!GN45MAQ=0Abt<DSb<e}=jz(87~_LSUP-NzM2M$?#q9Y-Ug(_^*xMX*33{R^6MF(CT#Y6BtPVmfRO=19&JfKXi+b9ch58c{rZDDB@=4|bYmyp5ZSrVwrMk`fyP;=bf6+>9U!3j(pLb7i3dR_|Z<2x$use}S`0V*^>EaHEFEmp@_+1hYZ<<%k2DL?dPZNh{1TFqmsWxj~goRr7EY8tadOpwmz=ry8W{Uk|KdASKO5KtW66_Rm1UmB!4x9!t>YJa3Kov)j*RoZlGvn>`s%O$5oU(sylTyVfP<f(VXSQVxX5jjIhycbM<uDIzw@G4rz->~0!xzRFWQGWA|Gkig%>TKDHu9xuQL4hWj4(9R5aS5n|ZX^#ErYll|-5o}@Y3LYb2n=vsDAi6460%zYXIxc#TV741^5FD~I1V`%pNx}=?iJ+ON(Id%jp$NA?P(MUm@m@W6gOws0wmu=bukotQH#Wr5yb1o!39Wo)F5x(05ES4A*4Sf%MO@X^p~O$tBz1>UlX$+-Kg*(935H&2qVh*1e#3pyjbuPd`N1K_vOFeu6*bbr<<hOhz_He!yar>dXB5I%l!)$fF&REPgWV7Z)Cqe~O~jKNHt>bo?_#`mhXgizV2LM>Kb=0<+_vh)dYThK<lobH=FCv>>d2W&K<P4NU<Wz?ycBM!ta;cKZ{GqsOmZj;Ub*`#FA4s373T3U7&A*fpw^zqz+J>^pH`Kc`WnGR{qZJv)w0LsFPoEZW*dpfooFJzUV9c!j-@)0EdXmt{o*iJWnoFj;vy{i1H@C{6CB8y`z2U|87sKfrb0o3o2^rA5fh3?%2LN8%Z2l4F;bx}bEoF{)HOq91W4GGLq2<Y+Yp_%9kvLRSzkN)-+5X=SfjI#%<ZY|!_NroNK^-pd&Jy;tx->;PoBIyXp4|Dz4Ve908?~?;gL=fkhT1PVGq;t1QWg_{5mEU0OF;$0uy-w*9faok=zR!ig@W6SxE`2n>l?*eAqbFlu@9#^IB|Sdrnbi`t>ixlQi`UfNbus3WH{67L=_#OuDu_m)@3#7_@u!i^ocHqcxILXX?%|MyTjxA-*?eeYZx-59^wKs_x<zbBTD-p)?ai#^w_D#p)VtI2iXV$rrG!Y9{Z%UIc-mbhf%I=u~>riA8+R+oHhT`*Jfh$KC^X!z-YL!ELY~w$Gw?4YVtjzQ)x?f^B8ow@bmjqYAfuEm?qF>dUnE!dAQ8eg;AF52`UnzDXlnp+_GYNC%7cM^(jOgT~yj$X-@p99?&g<G7T#BgQhrx4=Cq#QX%X{KXw*!J;W4>EUS+%I7QL7OGij<by!kU?8DMijZMs>}oARk}*qKQ*N`=t&VzrkIUXDrdN9f$36d+Mf$0-CCf=Hs=`1%p_Cu`iCSVEE|CP+RiwFG)W(+Ki{yBWB*zg_y%RaEv<K88ckVc<iNrG+dk!YxJ(XJbj~QhCB?&q2YgpWjvB245wAazZ;+*%D%m0@O@i$Ib9$wnd?iHI<+97%Qa|vIBZkJNa>+z`8a`A(oLIBv%R7hBO^BFsXv0SlI<<UbAFaw<4faB*qq~)Hb6cE!1UM)Y^@@I-cIJ5{_dTCL|@;^W+=GXlmc?;C+!(zi+9u+R_dQjbsXp6o_m_<Yk{`$*LwA&-^yXYH#EeYV*ZOn6zuXS+5R@?@pNw%Kq*e~aE%8IUgJ@=LR%vVabHD`_JPlo{iaFOb34;aq^b~NS)q?URnqIHRF3EVn()H4_MR!`P$JQEw`O3tM@RAh5bWf3)s=MYNN5sT?epiV%fjR2y{Td32Mv&|48q5l}ta4Asd%@#qof!k8L+Y25t*kXf@dS<z_OzJ~G!C$nl6*s)ICUGNg`fEktBpS0khRX)=>;F}ycxXFCpp$Cig)A3TEdWYAK~FCHf|hMx?z&>i%SyaTV@j3%E)H8)+mxD&gGP%CPMBZg{eTS(L){mhXyS^UC~JUKvRN~5{iY-Ma7LSYoSRWAUIY}Bp*jO|&wNNC0}ID~ET&94;3JJD{1WBne3*b3VzJRdz3cyH&ZQ$7Z@U;AHN0juCPcjrLS4L6><t55t+$j?gs801!4b9tg*@QRUFA^y#K9FxlAL&FRFPMF=0D@Xf=R@mB5<e3i*zB^iuX6W;JYt@9jQv%+KN~4cu^m@3Cwq>ZA(}m=EErAld)V8q$@sXGddi?RU_)~{s8aa?HEgDfD=yjz~P8JBwagTPr=f1wd)Qqn3bFKb2#=eeDRDk*LQXYB1_Xn6_X*PqBvG!&%DlY?xPH%d4Po26_>Z-N&!jcx6EZc2T)#c@rsi4r#2>?4s*U92Nr7cdiU(}?I|+<jJEDH>?IU2Qw85shNMYowA#usae?gZmX%D`FXa-tU%r6e4JHeB+FKtb9cd*x#E%NPY_BvY>seSURkCA3*9J$`I72TN5FDnQ8)9YeY9hiock>3ovWn2C@D&5XROrmhOxqkd8)rB7XL~A=LyQh$`fnHxSp(ztpzNYISYgj`>t6As_<Fv>2@LFjWT!OW+0|1p{Dk>1Xp5-IPKwEcxD&fCOMJweT)(YvYfv<#pZ)HtjeJ^CBO3Oxkr!uhF>uDqdNAPfIZi|d57DLa5voHW{<lN6GQtk|2mAIvn;}To7IKYbj|Acwm1e^qn^2KJ<%;5D6~KA;RC9#6+O6O4yY#jG{^?-5QS485m_8}igP5}gISl;9HztK_nY_{lR<I{Q@!27<h&z#V&^a{A(@K)WYMA3W+1w%u>P9ry{;`pDS$A`~gOV>kiKDc0c99iormcY+qGA-?xPq#pFXJZq`6dklt~$SuG)Xr~+~~=m7`j<pORAUGZIOBP8Bl}l-3}}lf#WNkiZKgm&1o71^ru)5`wrp#qwv7`wkYtn_!?owBux>1DS?gXdswpA-somX_mJX@KDDI|@nh(lb}bhCdILhiW6N|@>3JT$pi1<uiT|{r@;{cy2muDS4zAo)M%>}w`%W!ynBuFe&1R40Fx&kp?L*WaS9!b=2KoYNug9!cqa9bncVtYPokc2=tjaaG6i!c`A8e;nU;~6c0%R`EGpDt1Q?*f2VxK7jS=t=tRDEHJFGDcneQd~i6{Kj6`+?$P2kAj9t-csx3gs;~(7`;wLzNZh{;~~~;{{N{7wCotj%bUSBn*WBDR}t&GNl(xVlSGgHMU3~c&iZUr|B#SQ(+MarJDggG&WA$+?S6;M$?BXE4535jG(XYSMWtjZT8ANq%4yHZLzf3SjT~tN0s#AaYJ-Yeu)J&oHt6kKDJT|0VA6mVDH#R26%+(m)3GLOk-THJL8VCU;QN4mM8tTKM<xRr5)QcEx>0Usho>T9?~bWDA@A5xTv1{WDe5GttG{sK;C0ozkZM)@Rgyzf|}W0jrb;7%{>!lwN%aIa7P^PP?51N^B<$p0Hblhr7s&$G(LBeSL3oA!{mdjc*+nMtew{UQk%D}szC{qGsX|8m#Rb4pAhUzyyJ^7;vGhst}o7{6@Oe(;%Vw?68Y8{o+KA<2i_N<Xv|!wE!toN&^XfC&@;sL38#6r;2qsAYy{}mxS(OlL})1DQrjj7wQ1bK0IKOiP%Z$5TD^T+ejU%s25gsC>9Jp(j`2|?x^+k6k5X!A`IKQsv*d4Z7g2$4^#zJ`Xx^hX{M=N)gNz|YIf!A(iED_*@Pm#ynbE`Btm|y(<)Dd6cVyjl(Cg^H^6Sz7$m$-njGdZU8||)eHaEtr%n?kX^iX@SaooE17P%hmB5{>u)6lN&2vr0M*zGIT)k9Z%)OxM`k4lgj;IAU3;OFEpUL&xfr@w<w6!woxRljduVb1{DJ#=f$Mydt;yt<X7SB`Z7O2%ZMyzhH)FjPQ&dRR7c$zluO7u(6%ud4x*A(S;8wBrO5IddM8PgBPCBX48Cv#d(w7GnUEcbRcVK<m9`6tS6bA~+pRZK;AX^~5fj%xC{}N46X-@X&)2cpAxj2muGbkmihd1vUx`%v<@E3M#5z)p~8dAGF%&8Co9_L`DDjE;_U#%v5WYTK5Aq@UfrIe@Y7m!}!G_W>7DjU`*Jcc|tGX#FTx8V52UTNa!T@mQ-Z*D^$q|E_ZP33L!y+Ze-q}PCMvom^|cj#Nd>8#Qq+Ln-pa6zJ*vI>6)9bL{17OHx5Kzb!G9|-uI?PU|qwFNgDC`)!RH`#GcH-MJ^kh$h?$uAUJ@6#by-2w=*{51kHA@O{DW*VtkQ$?&$#G$HTK@BHn<1_U0?lq0kxM!S57_665LusCGwhpT)Ka5?s3OmDAxI$OrG8iu_3H5b6IWxM-TmYJEoBJA{jjOU-ckM=9lEQ^vvezz!D-(*4Y30kTqF+0_BVwb#-ljf|k8wnvitVzzm~T2<?H$HlQAWvCB+5!N8aNE_(*AH~hhlK>&a`I}Ejf*-n|1S#vu&j^(@vF(r@Y}EWEu-hZ&pEJY0TE0Jb07(kr_?FB(lV2xZQkE0sGNSGy`14!Wzo~_pE}3|kiOdL0BRkf5!s3CAn34Z7uV)m|eaNI~LcUFx>EeT9d3BaHr3f2Cx)`&WeeLZxYHe&qK($)3z6(Qcv@#sU{xDQAw1uB(eeDkDOS$P=-+uY=Yj3yc2O3h_(o01DhB63>BF{A@71OKLtw0iKHJ9}7(Dm_r9_d`e_Nq1}xn1D+^h`%aXt*{43-w7sGG5?QFIP^9Pw~d<%Go%oZYM5M@rultP57mBRm`lEb2;Uc;f{I8Y85_<{$X9jd}GH-0c*K+*L<R8MZlgCf5;`&;G<L;M`dLA2*BR&8MQ_hu$Q^HmA+5Vq@%}=$+fW{d`}4pM%XC8CQG(qQJ|9w%w?6*7t=kp!8F}`e@jrI&uuTQFjI#WF{O7W{FMc;%|Mt0Wv#}AOI{*VI3-N}ohNND5)?@zWi)x96-4W(!haZ=^gn5;l%;N<InSkKzFZw;{ONX43b*}{2G|Wzm&ds$XegK<OnK@w7)p>q0<g#)`g1zf=L&!Ul(;A6Aae2n?z||%Nfd@}H=r^;y=hbucbFEuetgS@4n?L@C1waM_JTqQqCwa66}pce6HWdaDi5`yTZH_A7IiN|2``{iG7QM3<Au-mxFP&XnB$Di!_$h4*exb5Jh@LX0#u-+gx-%SLvuTm!Ms@^n&NF=g<LETLZPlvTda$e!MNbXv@vkaPamzOBLgjIl!w-2chtA(uwJQ5uRpNzivQPsFmn|DoSe)=FtQf%3YESR=p{S20KKui9d#b|+C7~Z=rYvtNm({hG^w~KT18Y32yi~-_GZghIP#avIxWj(;R1ojBVKgv!OTPlVj8h+Z5uiK09ONChmQr%5f*{GL`(nTF>ELAU`nJ8$9wB}2`u*ul`+moEjMDrs{U;gE3X%ei&htBRlv}!<@83+NvJEpul1RvKG0Gw@!a_dU^v9%7&sSj<&im~2Wp|o0X(6n-hD_P%fg|sWI>n!e`N>Rjg*C&_eM<`4-W65qT}$&7(?wW5V+x{XR|#@tvg@9Uz~}+BqPFAC{ZDp(~@!rAyD!5Hr38g@)*aElQ?FXEzK>p+h6wpBvBK)(UfrHe+rLlD+?y5S>!N*l;kx6X~FO1;Wv~jsH$0~s|>e9qB)A6#~h3jUM_udi8>BnS``o_?H}PEsNt(`VYN}~=`DMYSQ#hAK+YHncTel|BAo&n!$s$2k%p(IJ4GedWDOUN>wYE49WsSTv5QH?+eO4iOw8%fqWZ+~OFHJ5l$=Kv0%rLoLh%Wb(Y6UIVi?ob#9)7t;1L{vKSS6=JG!%3D*UAA^l`V)7a9}nR>OP0gyA5>@z`aT=!w|)@IKIZB}0k!3$uA4gCSn@Atd0CFz_1ZFRl4uvXAbsBk%rDP~9e>0aFj18}M1BUf94%dOS<0G0xqI_XJQZrpblCHVz@py>Kvx*ruBN5_&RSbjR+n5iV;pFs{slh0wg(AU!#i%aJc-zZ~W7NN#|=Fhgigy;&1fus(t=JSZ?pRG|t8q~ws19&fRBnSO@%p=MsEaWFvu6xp|v^2?2`I0dG9(CADgj>$_3eo$B<PD<UTfx3S5=O*hinFMj}!OJ)^{(4fRGN;W<B97kxD2T|xUzPt0m^=C)?rq(Gjdd@(eutWdtjr%1V6Q&8QRE~xVTO3m`!@Fc5NmZImC{YV1DhvChfemdHwYMA((#!fBs$BoYlC?^4$R>^=n!9K>qIPWnj?MtTXUe~4G(0VG43aiYCHIQbtx9d!tfZE%zyV33$s>HJjxMP<K0Y0=%G}dKBWP<1`sawe{2o96z9-;-<K1vjp|Ig1|TIOU_KG_f2R=}d|7-2VBc>sim$<-MO8p7a%GI4?>3#@)yX`dsc5^X0$(_V)Th8X3!Jk&0+~=*L+^w!?3=N+mYy&ZjuXWQc$4-R9H6JcsE#dt7%V(9Q76dT24ly&?L?>)rR|7so&r3^()OqVkY^qq6-J0E<@T2iCj>82sS6A(V<?WWPTbp2GieM5%3qY}_#HyqgOu$<?lp)FZ;@`#X$T4JWte<N`BWHjv!G-rE@}X*zhTzY83?iABaq-pcD4V$p)d<e4PO`?_01t-_?z?af=SXQLBz)A6oN`*9GV52E(cX0!WoAwec0|<91MvVyKLE7wSat%PUBUhY_A{^A3Y!D(sCLp&5mYgPq(9u6Z3YuEPZ4^!`J;h^VY_!*?5o0vDmJ;&8$>YyImmJ4cd;>2F@Q(_e79{hyL_BMUI?}CWq^9Jw3Uk_o%H%=4)qCX0)@EP<uCck~i!q9eQCC5>RoPLpF+%<jzy-f0`M;j5{Jy;z(%Cw@h9)$r@W-=1$02*!bt61qx%_g0)Amu}prmY_u*HH{J!i192f}6@~T;mKiQ~2y7MD9RuA4jTry61xDGtjEnIjC_NYVQQI~H+DFfaM|#*4P^d!nQap|-Tn60&iQ?G34r+LVD%F#a;$<<m8Rc9RUid_geevxev)LQeTc3~udV9(I18~8Vk5B{jRu9Y&lDsj^HcR|Z6!}C+SAL%r;Xtum&^G6Cy8`tk%RzZvG{kXI8@O#4J3HL#4()6V_J(SBREiZQ&(hHZCdE2U%5(Y*<Q8U_3c+=Vvyl7guMDWAInv#FHu-Mdm6@{xL||-wS3^gGu+w{q*v?tIJ0R%$w|(BiszHUj7F8hP?737;^5DOEmOM}dyMGKF%a%&>12(Bw5qVX{vUyB)e+aG{<wyn<h7pV~bMynn3II-}vpzMy+{Ta4mCBY9u_7xcMC^{K9?O{mad(Y|VECHN7jZcppRUT2n?l!1>I$~e@hE}iQ&8Q8Sfd?$ZYy~>V-KvOC<S6#a095M+M45<lmj69jiY_#(O@lQ$n8nx`~pfnm0OU7mxd$SoQX2?#r-g__)ZfDPjuB%{m?cC>#97wXg-vjBN!Afj=)y(XbH_n0z~KQ;jMpXO<ySX2905R;fyn*?$@o5jxHl1rm5CzSjU@_mK^sk9*dc@7RUj~84ump)<fHrxC)xu<X?UGfrI+|i`KT8Dbu>ZA<@<Mv<e!5hkN-p9+z5gGNGWcWbg>LE~3~9sq9c<Mqn_@@MRq;zWE=czSoc1UI~m2;+DFRqAPZ^X>G2FK$rYB*V&Di5_FhYKJJR)g@>hbjZ(h?I)iKAo(v}R5Q8zleEo{qq9gr`Ana#G5z7$|+<FZH!mn}A1qf@h2>dWld<cbdBNe<y*f_$1oUBV-prDp{@a0JLP}7mVAP2_MlMw__SzP4KJrQ+{+T0=esAUbj0ua?~7WVpA!sop*qt8t7mev%0lkN(-MNjc_p$sNUEwSDqJ2RGJ){g_K6l(l1wX3FHe7by}rd92#x&kqC7~c8LRtKQ~=?cjghr#Qfud-Cm#TTD*YQ}F#?!D*2Xz<bK+wB1?JIImZplAG?%0yCb`iyVft#C-pQqn5^;sa<uH6Kfg6jLBYBR30Hed16BjF(y3S4hB1+C%iK)~t;N0+zgL7Pq&&dZ2x@!YwZ#(9~rCvrw>$CXH;>kp972ct~%U;IT8mH!0<@+wGQ@;m{ph;_pS{itcO%)t6oPSU|<8u==wgSu`uN8c_|yw_a5(8u-4&nsJ5lq=bGNE79*?I5oD%Y!$(7SPKO5`pb*GiJl$gD4RV-xC`S3xk8}eT~vhW{pLPV8U*{D0Ymq2>CN^Z*f=mT)$737Fp-Vv+>ueB3Nu)JiJ_T&LL57?Qwn1tG#t?e+@fZbF)kAod-YMM<%4;8G`nvfO|fv)KwThTfkcDet$C;rgtPA8!0i~5*!Z<~SJY!FfP;E6?GYia={m7&LXGcqL$CrC*vk<RDOp`A-mob`_9tJJMEiTzfrH~x(F5+NN~fLP9Q`{I{#(d~ES>sQnlA=)iQ)NP@)8Bezq>8)kGXfaN>0ZJI9M#(kCvOFB|{7ovWqDD)9I$QWU4?7)Hb6Rxn($c*`Jxp4W_Z#3gAOxKcT`lfNkah*=&~jX)2X8bq0aq0o#;4fOdxn&|{QSL#2YY;gOaw3ENyAcFhm2=)IKe@QZe1LhWsKeZdxFJoH|>dMfn`fbTUiCqv$ikc90Lnfpq>0P*ct)Q`LKuj&aqSHTQmg)t-5?A=*rCj2sm10}ezX!hoBA2{RM)2p&MRk){x-=m)7vVEOc5Ml(wh6iW^n1oz{EwCh)#*-$<VgDc@%dTkgM~gvb$sb6Av)gnjAvlw(x%cIyU80Ez30H+xk^sCUQR%eC%3fu=R*<z_qjr(eR8+g%m}mh~XL~h23|}cW+)WVGnxMdj;oDpmip=(!f-W0e{t|4ay3K5FTVOkF*yn*eI(Hxdy8HML<%SlLf%lxc>cq7IM5yO6@LY1i5~>ZDkn*THAm4I^kuyiVTFf@IKCiLo9>!u-Ho1B}XqrQ6+kp*LAA=*n<sU2YJfw0iQ?4cU5gDuqtMsOOiL9mVa3T|orox-Sk;twF4&-bn1pihYOZp7H-e&|SkoM3yEp(W&Ca9B0Umm2gn#A8ncBys1FgSbN{}x-CUAtjI2xziwREd0M+ZE`K)hUf{XH!H~I@^!HCdQ^vnv;Qtx`XVxh;}s-sco*FfNOLZxl;09XB60v-YC{Kt_~|g+;d=Wa{+-J`34@mfrm{x{^wS+o*RJw%c$3AI9SEl;vkc<(w9qGkua=~mr;lPaC{_)BYF``h+TjJ4*o&k=~yTOqbJ-q_)VMA2&^j9uvB};>>d(ytsuiVENRs(lVq*f6_+yWlJ$+Yl?@E4LMWstHoVJY#`JrBto*CYvh7P@u5K<G7C97B(qTlX$pXXxcIXZPbzmdC(1HaJEOT}f3vy#xRusy)F6{>~E3VL=o(0RX&~r9@!S%YD8juEtTteQ_BvgX=Z{3%lGh}kV10>9bg#E5e<T2cw_SZV6Nf*u=)NR}VGF$FuWY?9H1+uKcAUiC1(9c>P|4~WF38Xt-3^|arPOeO24MBMvoJR<9xDbsqtMxktt80n+w~C+FB6d6i+Z1&r!A#9Pm0#;>P0D9NEh7%3$@8xW``V|=3(mJj1w^sAxqgOXur?x$C?IV_3P`PIuq4@@%O!(Itl+gN%RstM!=Ac8T|;%yuBaT}*tgTos_F{)%rff%(Qw|`p&hDv#$Q$Gj7++*-yA%0#HyR~%|a#fvzIqoM<`>K2f#NTz!(7Fr^;I7ufJJMBBwX7(l;|Cgxgge6VQ%;B@#wcb?P_5!QW(|bJc4^#iGP%_(3W|oj;QR*QZ%v5mP?y@v`{&VJ7T;ofc^ojIMTO?S%gk7cw&<w%+&W3&1PYr_i$r(3$XI!mhcF!U<Hp+ZFP?{Oz_09_M7xbxsP?BI$rj!WaDu*T}w?G6zaS5%zZPqa%GXo{E-$?)Kp!ckW%ZeCnIhZk}w3;(4N|n>_)m$80efNZg-e*t98jqMfS(MF555zt*$YmT)uYHB8Re;lVXTLQ+Y?HXcjN6z>N!^aLfpLTbOa%1#r$N4*U4y;*_aOW_B&_ze@WXQ`BxViFw^O+O5YS3S?kKu|Lek^~Vy8!cuUx!K*&=e)rNHaSJ8RKZQ^h5KaFJXM~k1wsl0PT+k11`PjBA-(@{P~HO)Vt4Q27S!U%J{nBKnzT%)ho3&|+>*@>h&5@ZQ6M0t+rls2NE?5RR?+yUh3M1JS_=@A!H(dEZli;!-kgo}&nCF_-hj-6+APz@MRa)k6y6Kz#PjLW00N~s&X2XNBgg8f^9e>sapqTi_aWN+q4Vq3Val~qoD#*5GvC@s)!#X?=(+851$SI0dk}i+uVCTkG(<i?!U_*zp#wl*S<~pUf)HG8Cms@uO<u&(fya<`G=Tl)N2${&T!mrnf|$pMLIqdkC=`yc_-5uf0VStSPFY6`D%Bn60(V16>1(vROo%jHa+L%^Z_XIX3*a^-+F1)_i$F&mi&GwyE|sLCImVk~&N4~Fo1G;POaky4dp?jo3}|B;`r<@Ch8QHyfP=FsG2q1pV`zvP5yyRV)Zk~R)OJMpmq)>}?{`GBkb`k546pETQKXHaxC(7!y1NZIc11QQI@IFcJxq8}zR98FOwUZj2bG33O3@xE<=e&*36OfX<<|E?`q!2wepSTiuKw{ATllPf3l$sPe=3P;tiO6Ad0{-c1RTB^;H59y1Ai%NgUMC;G-b{0wu$=)JyIZ@mld4u#^!p&Sp8|$+IX&MG=6D}3)gm)`fhf^u-<OkW}k$MA4^&Rue&E<iuPgDC^T7=C{@h77Z4ApY^jBsw~fl%I`@f^<j^lA9UDK8yjABBd}sM)XR!<lJ?3f(hC>v8s|*x00nx*kuQ%?b&x5?;DejsYFnU~p(KKsDij-GuveHpt`|?(~g|?=oXahKf1!C^*l-mokTltL54QqPPO|oVl$S6)Pz#d7+*Nt|_^YWANcenHIj0Fo^hXS(tK-pMcT2CwZ1>V7k6IyAJdg5SuXWF6}Mn#+&jPTiamBygrKs7To@(>i_3!!xqseZcAMmA{J#1*l#!^7k6j18RgBkB2*!*Q*&u$=3jg?Nk?Ei0B}PR_#%7}f#~HxDIA;j6pssJ?mO-jOg3a_(BkX*z4tosC3wg|{SAYsa(>!E5l6JeZWVUTNn#=JMrf*V7}-1nA&9mssqFIg>%0P%~EhZ$X@pDy>|ad<-ojkc8gu=HG&sOj$>6{+ZMqQE`X!A9OevxTME5#d&};sSiCsvq*(!0lYeCLuo%1!aE9|8=n_Nm!i4u%9E9v#_Dt@wmXlm!hX*J9{Pi~upyUwU&WfUW4MUKs<Vy;ASg?QG(omfqs(DX#?x$m4(le$UsF9i0CPmW1iTQY0~7J+L^tzb4Q*1X=v?8BKoqV3#m4T9$r_?qAc()2Er<BO`a_80YFFEN!p1rtuP+)+6vq9-^?5Ggiq8mAMdG8NG{k`cq9pk=&vOEs5u9Lg;$`WxrWEtsQu(p4%~?_h6>ldUG{lOe_LBe?*CB~y_y~lhFbX2Q2BsqVAm%?0BJaGpnZ^<01Wjw6$u(ZpF!fHJ>(pgy+{eU^W8~6($=irFHCG!l5xfkEh-|h{hNI%i9Elzpe3Qg5p6>sTo7WB*^7tT&!B#1y;-!)x4Jz_%a{P`I(mqq#$#C5Nt{v917bglYqkGzQlPi5wK6!_-!XTX>q<2EwKptXT1=Z75d%5ZRttsD7qZZffhPLDX_82%j$@?se<DYeeJR?vAM^(2Vdm4aj_gbtV+m6~ehXT&IX0|L8pju*%Ya_4nz0_SnRx5F2YC`1L@jZ3i%dU_xaZ*EU3gJw%>1Of)t*=W8_XU2cNH#<xT))CMexhuPa0R`&8AO{tHGBN5O#J8RIFAR)P||1C$O8^>CV$yuhB?B0?Di1+Fd}UI$_`m21mZztIVzKo{Tw#>d-HC{k3x0j_Gn|{QUervM5dYZ0BD^VI>Jp$CMt45a_7yrj$Vbz9-wN<L0%hJy}CTQexA<tnG5~CJRvxH7{OMwdEVbSQ#+Zy3NE^ov5r3t0fqF*>%Du@F*1((`IF2i@W$b3&O%x`l)&mo@GSc2HlL9kFVVsnNlNP9(4xv4Rtj>kP##l4tP;rZ#{vh}Z8SC$WzqOgGWZpf91w#vNp4ZQPR2;L#o}3_=4D%xHejqdGO8?y_mK<{n+$BMN3A{{30GbdiZBXnFd(uP3J%|vnY}+S%6I5_{<L|xkdwF~m%NL@gIk2LSMcKPU6EZz#1N7t*K~Y(Ll8l3x=<6SV#+$QH1b60QjC~v4ovo!S(Q&*LVfco50$7yIUzksA6DzX&cmi*`z0EMR1CK*r;$25vrRr2Q{;*nWKtTtlo~8F1C6S%d~mxWbTFZ+oijCX3b2NtbPZNcuwOyiCxZ_({`aIu{h_7uWk)stoDV47a^kTJ?K~^>&XH6A+tK8#+>8UAR$+-*um`?DYN=BsZJaM<jxEVvL5y3(I6uO|YC^l&Fj27`Ys9PW)aPTC+3h5Vjt7XLQ^%Bxt030WH#Tf;89{`B30GVR$a*yKuOwI8pes`^*`}S>CO)Tzu}%HhN3^ngWWipcrKA~!F)SPh;H(}MWf=@ol$Fr3OnP+&wEw*?3`LUs&mbQvzzqZGcDZZfppek>w=v;@CQAeZeESHw!TcJXYy=7sV^K?=&9R5}^$#!tkWw*f&V;1#q4kg|Wv<uh^?)=}>VQ*Z5YC*E52$S6J!Iz-xbCO_d=Ilqqry(tsNeR8aJOg^I}-(vr3taZN<!I_FEv-8oj{G<+lrp3=Rr;X-z5aFuv}Y!ZQQO|lCS-uyWyxX<^rzfCZ!+TlwW2gewcl>T4O(}%}{tD)hqPvU(802Dd&}M;m!<+B!1m4RFP5dw*IhkV(@c8rm_~Kqje&Ol}b3!T%7;1wWc{7r_8ULA81V3-ByqH^M;U8PzS+zjTU@dZT#F)-O?y*lozgTH2AwB3{bNyNi_wf{{?x;^l%+X=CBs^gIr(%KcjEzUv#OVpM-yQUenCxk<pgND;bs?ZQlmUTM9NuDK~Bdn>S-RjBI*UJ4NjLN;r>RK@qT&OJ;TsJX5Z5BVL}-3I?cDDq*cXI4!9)xeQ*`hT~;-=ThJ&>#h;y2?8R0AEBOrFB2jiQ<LTw(Fzjnd$7<*D=%1UqP(aLv_ko$*Ybv>3Q@5HU6ki*(bY+lT6ek*n!{9&p%6=XLlmeHf2yU`;r<_H?faIRQXSR?TTCKN;Yf5VN3aNjn9SRDn55XZKc-_vunf?C^>`kYR<>@yyHyYig0UMJUX3B{9KT7RF(F07GuSF;n&ZdcBOye|5jyyP<KGl7xIDnqus4!8MVVk_RVfKaXgIc?zJ++q1Tb8h!{t73hZp<^JdAjnNXydhnF(NYjuIqJg@fB%b9r{`?QGi(&n#{v>`%^SumC~Rjhy@n$XVFNMT}_#Fk*Bn0lp(U=ZnCIw@axbKFp|AOZoWqA5`i^YsQ-^57GQPMR(bz=0D?k3Sw%)ch|(Nts?lCq=ySWV`rs-m2Neh6y20A5Kml}wCv{vCv`JDNPoO^&7?B3AxAAA1=tw~fCH>h04A$`Cg9Yx0a)NH#lsqYacQ-MUrh%fnudoGWm0C&Y2e&up$uji$9N%b0A2uk0PWei_sVa(B|l{Q*}M6YIaA+L=ZvS@o@qY)WXjx9fWhx>-uy)v$$GaK!d_pp$FHu#x;#-dvOXTgTn0R5V&;L8xtL1k?S3V4SWK$9$}B8*n_Be5)O|J#iw+ha0~gpZoh@$b<y{;)W?Z)a>e}k;`|rW`kX^PmyWf83olqI_zy3{De^C1$Iy+~)yzSWYHm91ctLt!++xv05x+Z7q4GQJgSex6uY;SdTsOp-&uFU>Dzk~1n`g>dIwsYSeTy1wy|Gl@z0iOCUJ>lD@bkpUwJNMsDQ@Scj;U;v?L59vrkN_fZB<tycCTmh3!PV)w&UQePPx45tv^kGqI|h@t8fDMqf+-dOD3S)FLR8yylq?<r6-Hv|xR6{IsB?89DWjy44}?`%KmsZy4HEd+f4!gcgxl^p*y<!UF#LH6lni|~1y?8p`c$EhRb30APX$V#q%~qN@Qj4`Q(2x1;ZgA#6T;&fHDfFp&jT}cCI?l8I#F?BopM{Gm`o0)j0>ze7Rxvyu@CEmSdByk4yQmw;*8Xi)}|y9X+Rzc29FDIB5{)Fuwd+z&=4Z>5HlbREQ&l#M2z(5`}OXJjti=hC_RH<xZ=c=P6`SN>GFtBh(jdA5JChQGBOf~hy)UdNRlLl4$c;Lq(D%{q!2|~=pIhi&UTkWWeu89rOKa*OtgFt<9WN743cRKjq_bVX>PHb1uTck96GB-18z|Tmxd8QFub%0h-4afIg!w2XwOIPGJ0vP0<{Y=mm!OxE;Jpf-q6*Humut-$`kl_mXTm2ZU;TQ!_O1y*dkOOX&slNlgV8Ag#neFiwH4Eph4<0Grb83-bcqq(K4QQ&`K&zMCUIxQ4lpOSaI0_epZ2cq+&Jfkd@?OLuA|?NJ?s|w9bjB+HQ_SRG1*DdNUkIT=bO|CsTbxLTpHJ4wx=^IKYW-Uu65VET%Ya{SUyt&n%`MP#?zJ5I7L@tIXJfsuc&Y=qC!p5j6HMPj*_&uL?*zZbn-wE5&B>_L$<L*;mxHkn$k8DSY&{+exXLg;G@Z04(strAjLxaC%oSk0$D4qGj9O+_eVT6(Ct8o>}{{$~(FWdrS=1Qg%Sy%9j62X=2(xhnbkr%$6Y$q4iJk4?_<hOm_+z{kcy>nnzF%^cSY=BOBZe250a)WcdxKb0W?(gW$);DYIltqI)&xU@5j(4J>NJE!4;T<nXi%SvRG*D#%xQ+_jM}Xijrl{<GBsfhucr#JblGD!KJu=lgLcP&1va&oh)9!Ud)PrS(5rr(<Al-<jw(M?}ax5cHnt*6_b|!B9s{bJ--6GBh#0$=B)QOCDB+mh!J|6lm^X|8JZ@N;_9D&Fu^MVB8fsb%`{)SIQtZB@EdR`+H{J^g7vkM>^?6jqET};)oJlMy3m*Cf0gdVPK$OXRwQ<<2TwnS)huk9cc{#>`KRhoTW{)*jrukIE97}-WG3(17t|xPp9`CGvX(Ns$|>3d$&AG)N0u7-?VkWz5d#X#M*{F$IrC=CgRnQh)C}|Y#nagI_*FbYMuHaV=oM7Im&lutRfYmpU7gyD7oT=8x^G2jo`&vULxfREt(Zxv6LCAF>kTi`K%ARSt(&{X-wmKcTkKqIfyI@ssJj(nNJsN^zqCZKO#P6>ge*btYe5+gH@wp%s`65QtkI5v}_W4gG!pFl$o9Fkp$#vCSZq<MfQ>*u-FxPLCSHa<~L^*X^rJv1DvoT1F}lAL7s_k4Nke7e0OrYthV>#Un!P$G67s5Ip~vA*CaE>@Mo_!)WWgcK^EP71|B4Mmj{*F2k1`R7b^)(26>(}D7aI+@j>6JdG$uWr<evQh{T{H5dWs)*A7$YNAj51JP31Ha_dT?U<$b@7<usjq<W!4PkWSVB>`_D6;T`k^FE)eU1T14Gi%fxrZ%b`y@rGNW=L_57foL7x7<cGg}rNoI*Zdgt-#edh+!*uB-H5v>eJ3frI(*6lc`W7E#US~wLPu)mLELZJla|e!tNVS;t#NdF?yFtSQB4i-ukJWO;%G9=lwZUM*&$*q)qeS%PacJp`rRqZLGg^tA7a#@|KS1ub5weB;lSg+U^^k6_Cr8;7C;Xou74aSgSph$#mZ0zx5XzpkS-@KU~o6HMjE{L*fkFxgtGW24AmUm(zd|=?xfftzJtanZJ8z@P;}$chwD0e}M6UMy6jMNG)M|Sj?g|9sVEzP*~+dW@W7SMKq*3Bd^A(<7T@!2@FZAt{4wPr`mwD+Q>al11e1T0#1l{3E5QRPmhMRX62@(2k}LAqqzsia`9X&oL4(ND~CpGAXOb5>W=GBkS?l?fq}pXLlal4EZQrikn;_Mc?Zvb8oLzrZeaW``9QAASbT{&-^eKop)4a%jKp?83FVx!!zg;1O`A!p##?XT*`dIynw#AD@OaK19^}q&LyCINHqfJo?{PtH)~?G=rx*|#Ny@NY_M@^V1bky!NA?S5Xuypl!-1O8@5_~r8$svs{d<LFDh0@lKnAw9<mQ!1f)gs4C^>qCYXwzgmKg4XD!ueayT2n8zti{4A#lzbi_t)+#>-^w8xbcanlKI08#YXh;JVDO$*q(Tb0$q?=PM3yQB|M)XS}j{AV(P%-Zc-Kc*BH}Ovq;@N^s-Ov|JSmN<dtok{UMbl44%m4dIn)I`XJIb9`n2qOeb{_?w_lsGIU7eldU)3W4YV1yi2=BbE(s(@^8UB%!oG_j_*$6vtRMP-ucBc_B;;C!#8t1TtF&peN(v2fE97>^K$O;g#X6$rN?R7*j<$t0z#Tw}qe;7;VfmbkW26apeme@>OF~vs6v=*Y*`^;_Gm#{52sjJ?0j(*DoSuB^WsaAaBu{cG|a-A#Cwxl10_pyWk%`vVo-Va!!?yh`R>GGun`;z}yT*tF*N-fLRndLqOJpY03mgfzMH#&i>E2`M5+lMLSvpB=}I+=DcVBU4PUCZ%#T>CPQ(0fd`Hdg3sTrn?g!m_>_O^=#dF{xi(CfypbxDKH_S3Xr(#%X(_KgSo>os|L_G9D_3gN<GQgY2*;i_jzISqc}YKQvr%5)oanf!)nYwf^B=e$))!BP-JksRdM@oRSyEYfef?BR%nh1rh?f=NashmhGUs$HT;F&wAidDDzmk%2QiN}?TF7KMK$ZpMi8LHQTX4H#`h1GH&m!Fpn;U|BQY;@~vCaJoo<^u>9658H2vhS2sq}_Ef}xgUxS{t-o&=w8_EDii&?^iy64ao_2>Tv&IZ9V_bmWs2eX%FT#=S0})+v5~sMtC;e1iO<1KQx-Nid-5Zqf!bF*iHWk7LLDF!8>56&TLQ8Eu#*y-Z|xcW*n}^P{_6Gp_}&!_$WGpaPNw!UL}ZsJVQr^&1vecWk`Q926Juo7ymiZ%CPjV9iD@J>^zk3#7L0G9Pl4S9@eHna!-3Rd2Ddnc`Lz-6XZ?P11KKKAfCjV_xk(yARdzcdw^im#J*K$<2n)6LaOB1BF{aBpm=zsjxs$MI=Q}vT#JG&O-Wqo>U?!qU4F7n0Qj9G6CWVaqtp@1q9@=L>C(3i7pO;k_*U65R{lhDFLyFlt)DrOQZqfTnNDv$B8t40pNm2$K#QrD5T=SP!Td%Bn%-K2n|ux;b7<xA(24YU`Ws7fX9ZA+t?g{0bx`;kOjm71RT1sIeLJAAP$b_1b__6L<5Qj6sa;n(I8bQCK`OOKo%60iAt(y(4fJAG9U(^&_IS0$O1!(Fj%BW!Q;RKQZ1}Z+z>LvXGf^E0xd(glzZq;cm`dvH`E`ZR8fiuQ)UJW9DSVur;|eo1`B#YnSziw$lpyDU?5p=@?gTGgyBgEgK>coMU@7>un{E<kOjwrhDd`*WI^P4sxAmpg`+`(28ah^fp8$r=E1<YxJVPAk7NiU2Sfl53(o-pXn0b_V-tyN%qm12APqo3q7aY|sHEg1B@qOw8BB(e$H{{d!c<3M$P79N#K@%Spp?m!vx#4hf{HF^WH9thCX-PpVJ6q2KqKQUV>tzw3<Q0AByJS+XgDAY+JM2h*iZsQc<}Uym@wu!5lM*x+CXe1I49*{fg>c^s1zVVa>oJkcq$i2C?Y2qHXkr-6o?w!p+^o<;)p(Q9Ao04gT^WV158YkiH8nQ2aZa`N213Cp=d)rR#?y_Jy=*9S;<fq<L9wd{A^0qdW;>UpyRP{NEQkn<ec2asW5OnY%GW}RZ*psHcv>!0!@Yy43+d`DIJ6(n!)1W0!Im=2r1-*k``l)mM5rGl0gudM=eBY8BdQHTOtM7P^7@(L{KEckU{Sah1&-!3Zf@vo;<5g4<4077-VT<qt8M14eYYh_ulNVkNdpg*+8-Y0&`375nVRiV~H*y8&XJmj!_mYA5m2Dp^@RB0|B<g;V38kQ;wyR^baYMA<B?}!tbbaC2c&;!+?lKhX@bpH1PRgi8eIJ;$x$n@CN;kP<pBln(mT1=_GHea-52@IZe;QKW2ZqJV^~QhwWDTWU|*GkLbCJ0?b8%4Tvi!OqMV$5Ery~upsgzawd~0j3K~SDts{7p+J-c<6+5UGL+}JT*y*-p1cJDK|-h^A(J_ci$v<=gY$|fRi284hy{s9Bt3A)5JZ&7(MTrY8QB0ra*_;zlk5;rD!D`)J``gxlgV^c(gz3R0puj~C<Nm9_^9;p5gmgO5fKr&L>xRcStFV#B@+i180aH86i6gJAtV(KMnaa01`^N*^l^g4!NNL0zzGBk0t)yLHCPZ)PDcZS{s02b1O+661O{iL!UF=u>cR7*N|l4xP%>{SkZeE^(1sC+&%p)@2o{CGgW`a^jRlEJ<}n2vmkO7(RH5<!!UQPFobp%>2tj~Rfy9VQ;0Y79HkJ9~M5;zpy2(x6=@~NH>+T9jXtO8QE?U+hASSAP?Gn36aU7bBetyGQS;u&p>5LYI#IrpH5@-K0EhQ#QP(++42rstFhzLz4)0tz(Gw0AO<a}cNDsfgL8Iw@OPeTQ?-x|K+!^VllmYBf(cIZh+815;cX}>byxV$ggZ$d;xtE0m@trG7L5;23CPl>)uNTk&W1>;SB!?pwQEUOVEBosGkjf)d&r5B+9gNO%Q5)u-rqRGtJ&sTgCCQM*3fkD*-yNL=)-XU+)#-_E@N&??nM8pG!f`S49g~i4TRl^;7%g^igzvjy7Md1Jl6Ac)k=uN1g{1iwElkhGG6%?%p6%<ScB~bwZf<@Mrt65oXW_xyH)+$`Z=CZ?mWA<;YsaC!AQ{2VpwcQ!&am)G|txYozQ#TJ0_wdS=-=ket@#gb*cx{GH#khT4t5&Wn%>F&!=ihVfaMkt>^LF2e_S*aPm6ctu=~X$^5OuBJ`u_QTcCNkT<zv*Ry>s2KS~csNeBH|D%z7mv>T0ICYdhNcShskY$!w^pB_i31&BvB?`oia7DI20{CgUdVJ@4Ar`&RB>*&f>B;WC$94dP2?Gt{fvEf?9gjTI01`c<7j(?nav&AQs$*P-s&Zf4<qH_z};k(KlA*UPqS*TPn1Ewi(<39M&z$ND>5RJ<PYA!7FN8S7Yj^{d`Ou4c76o>^k{S><gzx$usNw#%ib@8i<<@0W*`n5j2r{i;?fo>rkA@6gcH&XhOtmb$pr$Nkmg&D%Dr)-oe9=2^F;9&5fb507TOx~H9~WodbSy3NHeSKkop5aO%x6t8KgW>#ox%gXn&R=?}|boR`=@>+JY?Pg-%x3TW<6Ne5c5YYD**c*Tuq;R+MRX(|Jkx#FCJ*}(#mffhBotcZeop~caGu5ulHAVa4rnPdjZZfAC{vcMfKe>%tpNq?7$7F3~ZbrTrD&o(oJ2h81bFX@vb&zWD>;2`lRsGAe+L~@#C-Nm~+FMf_@rP)wH$BcQPUYXFwJsK9$9vz`-gQ&!Zk2^>sJqE*YrAUNoo0;2iMJ4OU)g<@FH5TWEAG=R`x+xEH}2-uTJAAgUgB}>nYC_bn?AQ#A*@Q=Cw3KQ=@mEF$8F`O+8qzE&i1uO*7PgevfRqsVIeY<>5FYveY%GFF4Sw(yXTd1{qkG<)F;31Xu4=?*jcFEi_LiNO|;_5yh=@%Zn(&3ZOcE*)w`{$DW@GD6DwIam$|=P#?S1!)zhleHN_u(jjh?3_m1~0HS4suo1AFb)>mtp#dpPZgtY3g^Hh(yi?giy8u83ln#Xq6mUoA&nz}bNJUcz^yi?Yzt8J-P-(p(xzFK8hKg4!u{Nth)q?@bCozyOqi?y=%mbJxK_2ySDCbd&QNLVkd4pkwsDLdr7uG2%#(!;A>Jba^KslDxx`PzDWdF@S2<-I$+macYTvgYM(veuWe@3&WXcVD@C>)5ASyw$afw*MD8zpP){P~xPey4HBd8ymgR(UBe2fx5xbTwAer>)_bvCb1k;6k?*{apqZNa<d&Zb*m~{;@P2ECZgdTk6FK6Y_-cX*85o+;-#W;<(9IYweh*m7IE=3&1=Z7W=?9Scz4aZ_Ho(v%7xjeb$iR&zhlkIyVBfBMB7}vveh3lUuyAYV%jm@qG_M64*PwYoM_dXcW2f^+ulSp{`O(tb{eF~c*xAEiivz`=l?3T)Vdcfle_rP+L~3B(GIg#tJ9vx)~cw-tBu?qUtw+EbNBMz$coBWE!?xq`jyX6;@L4PRvvlxiO2kwS~enI|I=Stn^E~nRqc7qnr6(Lc<r5wrgmI2Y-{{=RjZr%*v$6yxce<F(_*{a=Ce+0%xrjOSl>>&p>^J2-Z0q}GM26BO)d4TU3Zz>Tl}-_+MC|;Sliic{j&FAp62GiSG{|yv)tRVt+hP0^O<s*X)5DO#rm;#t<z5NXX&i1e5qGnd?Me|(z332w*7&%6s>DhwXb`v&3fPVTYvkBX_nW#?CL|SQ&Z-}ZSCKtp80z$t<$|P*4?#fpXM#`iPejox7>+^%e9wvW3_J0wZr$;BJN$AwwkJ*BKDcLs*MxPvTy5ZH*aj(s*R~#rgyooJg%=E+c9RcBAS_HW?AjAeMsd^J<H2ltHrcDJ5%P{QMFUoiZAocWvE$<eAwHi{aW3_Ld|0{zCz``URie|ZzAV!iN<T0YNpM(*UGndc+JXYs@k`_HfUMbHq%b~)T~x_?fPyRF>{$yiy5^u^Jl-tI{W!}g{<1QYhSLd<sNU7aaSu38(AyUSc~tvcF(rwW?3ixRdu_2D?MyBRjsW)v#Kn-YwhK=FYUTA<?Xk8*!ZkJHFxiMXljX!ZO7+St-G%!>Kbz;Bja_~{$7Z6=G-ps=C$7#pKHe7&P==AuC2bUVxIDE=c={M_p;q}mEkEL+a4_!^-A$d^Oc(YtDWusRJo3sZ(Q3`>#RNUB^F*8>+z}e{;bt*$$56wo3>hbE#}L+J)?fVm3Wx@-Nn*0)Xl}iD;HkAtM|7(?$cVmZyq0_-Ci9lpK7~`m&lB(dD*zfTDMCz>*}^mtS9as|GkM@`8qZ6`n$)ir$0SYJVaKm)?co2C)%zu@1p7<=hg0F*)8p^c$wDtwAU*$_sq8cRIaP$S>aye{jPebeVS-(c6@H*Zto#x+ZUggn8`QX>_*FO*0pNO<r`Lg+mIKL>!o+J{a&MX;n^~_CKqO#>f3OQ_wJ4v50N`Bm-l_`Wa+GYOU7xBSN&U;qN(NO`TDwejE#$@_RPwBAs=%lHaBx^qP|%bx6T;5_W8p;vzzkO@>&CyB$3Dv2;D|Lq(`&CAVUYpgJh|&h(;<bC>@!tvr2@M!C)8&CX*bHWDQ+Rpb5y5(x3(s2cagYjtqzgqJFuB2w>=z%yFLBpkstK^_bu5{sm)EP@!-l%cetv^yml&%kyyMBLyTR5eW$dNi>4s$xxw0#EGylkcUNN1Ct1Fq9|lUbBQ(zf(2B;g0VOhR0zQ<L={rV1>@qv!X;w?lZldrB%wY;4hIDTG7QConSd-n4n;#nLrNSG9zYJFw17s&g#(0Azyhqhh;ounsvL?`(J`n<6`E&)!T}Xe+Mp<)49?<2m~aX`7Y!`u#Fo*}Hl5r)n$#aYM4E_V@jMhJLNQ@MF+pMmU2NomG+{K(pa}>K&Pm#ED(7lzzO$b~(L@+hoXUiS2?uykdM>7s3_VwUuf*4H1SryMqCS*T!k~Eo`f%_V8!}jQf__7u2R=Gs-{nsVftlEtBxr*JKn5l1hBoO@P8W;N<q%4KDmNbusMQKA3NklDnmPre2OzbPkrA~^*Ic8i2RYek9F4{>6$>Y!9XaXEKSUdlMhZ9+JdikC$eH0c5}aSu0!Wbt4I0S9l3h9^*WE5uf?H>8ij8}J<<~rI-sc;E0wNN{#8dc)G&6qX7kE<gEfxw?K8TG{k%PETn$jo~gceO-2CyBvkmX^cSeGy1Q64i(w>S$ND4>8w4j8Fa5=Mvu55@(?vat}Qi*%7Pj5w4Vo@Ge5NJtnMnCK$HxRA5-j07+VBw)EDAR&RL$HamJjO9`$9xMR>9&VzMVZoz8RFdJqfrEr(!(xHZKpL6LM}`K+#eocsjRsDJW5c8*eO!3pkQ|6eFzJ|c2uTf61UX0)5R!)hh!PD076zP>l9G~$fhZv;fp`$Jxuv86RAS-*;>c*wz#>@yCLSI<I(TqAkA{gyhKYxiVPfLJLkAB^B!Yoqa&h4yMIt6i#6uG4-~m9!!y$vQbSMvz4ksoi9G7RqBWWUy#$o^l#>GXHAcNWPq`cTAqj8?}k<uo4NE?_903J)y1b{#jz=i@r<&M#8I0+~wEETCjh33_WV-saaR9GZ7l}O<c;rZo4(V%EhXdt73D58{Pq>_#EJkDboA&DG{iKnuF0TxQKSfmV(jtmrODy8E9-2zwn?!B_Th8kWwd9@8SGP>&7FHL5xRMo0%zSPaoV6Lqywz{)=hDP4e&bM7ddq#u=1QG_PB7smisi9MF;R^*9g`NQ85^@naBpE0ZFfaf_4@7`A7%JyLAuARJsp7<=gI99{o``XrK}7_LHgB%+yK3tZ0S_oRh`@ltL<MJ=rYJC&s5r^+2JdnF3^@`9+dU>ID3&k%tR5s@s@hybK_bM%B4VNe1qKop3P_mFg1}``vIHzuDi;tC%WXt1PPF$H_i`JP{p{S<k1RJ{mlvxOxs5mN-N>A)h|f~!$GiVFjNsPowzX_|e3z(;xYn7fyIWC{%T~89w{y+<@T;0-_>}v^G;YIt+x0gOlT}q2^;dZ-w2@|JyH2aytv79(YAWOQIn|E)-D;OVCs*YmXI=jGt}ndWtu#x%RK!EWk=r!xJ6hYf4^0d8kT<o}-l&{cTHKbWd%elX)qJfRk^9p#53dmukI$<@*8j2@yT5CgdQa^`X2jd8O=fJyzDnjJ+jj1qxeULjud-vjtK5&|b{+H1yLGQzE<ShXW&JSoiOE=(uT|!6ZJK4@&8`;ts(Po%d#Gky#z#HgIgL*<)37eJ(fH5;s*tEuGYrSt41j<D0Ar&N7#I%*BLaaqPm?V89t0yx5J-;W#K0^P6{DewgD^ytAq)(Rkc<!nNB}HYG>e6>xC6ammhaZbbVasj-(1n3fxro0D)#xjgngBN4d)H8Hp==3jTrz-ZPpLkG;h8A>FacWz6?T#Z~v5avYsvYcN0Pbet`_Xn#m(vysiwU*xgs#ZVELPXGK<t*?0=8{wb7}6<9125X8?i-5Y4Dys3>fY@!2Rf*IsJs*Oe=)Yr|s@e(7B98yAd5K)ZB$zFh6{H?G6JxiqSjE>B_SZnWa#`*rTh~zNyM8jo5AilTx`iJ-%j9p@gPdZbM8+(&`@_NRn#hy%+*QWM%cgbcaX&{TZ2OIUQ>y>2_k9J8pd^3Y4s)iqyfk`ptrHq2_1)p+I;dk^?_#7e!rZdoC@i<Kk5U|;gAeBoHxwcAcnPw1kPX4V2L0DRym!Br8w75r8xW?EHe*`+$uM~F%R|D!nv2kuKH1#2Q-#tNux{S#dJ{dl7vQY0+_RpxJUO<nAy1Tl9+Mo-nA?UKdtG3sWL=1rof4HsJh3Z)wG;KFtgo>7l>}P%E*=9kx>(fKB%bO9TWP@SK3ll_%0M>mdi&>ZhM7VAG!XYFjlOM^;CbZRI=Ou<*{f)c=xSMXEW|c4T1b}8$OJ2YgXbw@lhjXmJ#y`V!AxRQ(o&E)Uj#GM3Y(PW^`GL|0@jC+nbsT~40b@s?9wPj;=|KXQ>Yl)kXhrNqzFcX=@yn5xC5(5Y^Eh4$sI}x;AKalW_Xw;2j!Odoz(Z0#b%N|usFQa-YBepC9})K+TwACQz&Z3EGH93YH11IWT?&)%RjdLgQ;A7?8AH#QcZS$DCt*P(Q;)i>bpXy~gp!MAKvp~_mI`d<<#-uM+pxAwQ5-T)<al?CjH|^pMhY@Oez$}(B^!_#nHdua2!Bp8{Uq<TM|3s}Rj9S2BvC>`*5w){HZ`knD0XHOMwj(!KPj-|Y48_r?Gf28dFme?XKopMfZ#&I(mkOz8w^eC5OnZ!HQWVR*1of;6K{D%CzUi<S)!wAU+3c{x{`7~&I$bog8plUXI#Xy`Vrvnj#uB^LLc(l;Jic?oS2_vEkj?Kri&jBy1sAE<T=2^(5e#F;YXQb_bTL8F-mVREteJb)PdyU7+EfXpuZ+=b$x|blc-YD1n1|vyII+qpz?_TZ7&rhl-o+M#F=Ab4Rcf!$J+->qvhHoH9P}P7|({VKoDPf)`;j%f<29#(P>4jl8EJHCt+m%E3yD#yNFCMX5`a)kOGJuGMJ;+Ry$|%n3Vu#qxHpU{gz>*NBxL%2Aj<lEa7sqpv6>rfhQ-oqy&JdlqdktCVcknHSZ9CiNZ{o_l?;{u5V2f_QnYOD~Xs_Yrn4)8IHL2y8o=lw+ID^cZt?;4(hnG%TVCyr1uM8T&>C#ddVLmW)Lz>43m7RxnT`AA19sRTGv$`P|@h33kQQ$f}sz9S3LEMDT7aDG?Pt7DF$iAtay@c^p~!=V2T3{e9Kv@JLBD`u^b+N47)q5Cmukggz8n5tP(?PO%sav6Bzixsiu>ns--^}<RpU8%uocy`P@Z~f}YgAzpbc7N9Fj8LrmP!0s^Il`RBOVqsn9(9qGZ@zZkJ%J~uKK7Bm?CIcd@7eEg?e)^fnnS(yXNdyM#w4cGeC;exx7^ZP>t_t^Y_|7}<t7OXkfPk=||+eby+H=n`Pim+AN;$9Q%@(}cQ1Wv>c3a4F5i^J#|b<(Wkt2^5IRKCY|;MY($qZ+8Q-4wpZ9&b+SjiYAsTi^;QWmkl$f&}Xb%@43WR()_Wz-;cC)Ee6&Hpl`mYZPb7a$U`bS=Gwg3wYXkogm($H36!|%AUyHNj&PP5k>oZZ3xvCkYMvJQnQ6lfcf1qwHRiEzGD}6+_iBFv?TUkE~;rf;Ivm438)eGJ4GE^F}fstQlXEs2zO821*Pxw!Ki0rE>Zk5M8u5KQ=2>q?<WaqYMU1@?#qC}S4O1Dq=8TlX)--0@yG$ZpYsCqas~k?n}X5Zo`}PQ5;4&#AzYY?g-}D*y5cq}M=TV?hvH>b#DZG???={7TbdRTA^;Qvzaj6{dUNReLe4Kc`&9>Si3+zd+#QOJ602br?4GT$7p7mbqY)YLp?@MnDRN<6YDU5&K&WTDN>clYm{wA+wu=MA^7SWsA)zT1c!~0xWyv!JgTGBMFe7Xa;-f{aX<@2P;T7Jz--iSZ<P?CSUUA*BB3t*RSVhrxQKhk8`Cao`xY_-wU3vO|Q+a01-<AP2`uxn}8{B`UN@KCBbCDhDLp}e9<ao1mhbxyDP8bq!fMU{n%>#+)|C#uBGiyQ`0h%3pK6?%RBa`T+K9E^IHtW^?<=V1A*Dzn32zqw`w;ho8vD^mYG=juj-eeqvrG^wyK}BS|5(;ZCZR<>7oOy`m&GdNF3`-MF_GMq1h8V}8SjfjLM*11J*?SaQ4dm}dECu!2>cC7{BNg5NK9+E)Pmm*&A-}}cWUvEG?Z!k=gg1@3rKCyyUz7E~(_-@AC@~wHp5P-#<|`m~A3B;ulxxkN$x&>B`MZZ*ZRRUai3b$pACck=jXWYIXOKn}%SmaG^0Bay3pnwLc80UZNsh+^vJ~U(J`o`e9pci8FUX3&*#U1#Smc)&t`NtwNm2k03e{Y~Kf)ZnZE%=!)Qd)(tT4l7@Ln)48H63+^_cjnvK_jMkk8HE_8xJJn3oq(XkQk%!I*vYOmc(_Nz6K&xZtK_f4F{mq)H+|iwPWF9DJ<|gV;&1)GpUnmglS44ljN>cqA>M)N&=rRB!ZZ8rlFYWHXY;n{A#X62UEz*hcQ{vK0FYBf78akjH&UBG*KqRY@Xw??5(s80}E(U8Jv=l}O@!Qd1q?a0tRMbimpFVG;+d{Xyy$X8YquF6^=KxwUx`5h#um2_+#4k(Vf&2NS2^+&M8|3rXeztP%3uJQHaFdM~{ZzMPZW@H3F+BG?zPCb-NV_B&WMv3oT%z1LCPpYk2r(~a^5yU{h{tQ`^p(zWaXP<C4lGkc!mvi7(cNCPq|V2Hi%5t!DJhQTqx)nFuaB_24K!bv2yu}9cM<|+}7i8N$ev!#GeRPW^B=}Zvjd4c=JY*oDM%)(9s;hS{*mrRkIn|1yNgD$y^iKBvX|7G(&iOnST-UWZXpEUn`K{<-KKyY90$oG1TLU|5B7I_Y2MfIHzB)n8^0S;zRnnoU~^4s6v{9dHFD?kN7JHCp5$Y5(u1#&5lDQN34^I{^U=;90^REYgr9t4#liW0Z0@6L|`JM27A-sQaw1;5hho>!95ypoI2U6t7I6(NGT*9qT10NdsR2Y!>#R<ohO9VsxCilI$RX4K$L0Bkjw(dhZqJv0Uu?Z8|)oo|-CK<2*x9jq~?j#Oe{R4qf0cZJ}4=-ti~imwL&s&BYsSs3q!@^n}nPXzFc!yw0etoesgd-}($Y?nP(BHd|F`g<usX=vc%83AZ>fptVp(d@&?)s%$msg=U?A6%JPJ~|kl*Is8aO3?AD7Q<e3-NtPkW99`A%?Qg#?Q!>*U@>>_Kvr<Vam^n2MU6G|mjPddG(eS~Vj*euDsxSP|9G`-N%E9&Y3YxYNQ5%P4BQwj&#`LKW1uZH-R2t#C9$?9&1)gKZ+!HCB&@jwiG5FQS>svZm_7^wpfG~>hIiyywredovdI6RXU)B0$InV^<kg;86QB)84~J+<wl1*g7pQ7(>-jf_Hx|)d-WpAiF_;MLogkDn5JX%dmeE(Bk}Fl&>L(a2m^LAzVE8O9S%sAx1GJ6S-KWmog@Npr%Cm{U=!!_QZn|eKNxe}oU}{qrW$7MWE7!FQaJ(nyYr(lNnIT}_{emv9qM-aAc?FU#z=W`~w;*wf4OZvoQ&~Imal*IGo0kVZlyx7lz8snS_g4{z=&*eAt}Ch;8&$V=^W1wRCrMh{2C>r>zTxP9@Mn_5cbA!S`+4lSnu*A8n<-O0UsZrZ@VMcMVc_ggOrXA47<8729Ez;U<07~5mUYVY35<Nsb^bQt`WMIaWu*bPjB@ftK|_idBDx8uJMaZq0fMQmpPyzM%pz$-ATP7_0!Cn_nuk%Cd5VE}z(b=XeSlKIDknUVE0+a?P&nPn$DEk7*&kB`#uQl(Q7lhty5v6s2v)Xnl<RLQPzTNGK?U_?KE(8+kd}bitolMFQ9a_AZP`{y*d+QECtaqwB1WJ^fpKC^hET*+TsuA|d1Gn4p;PrrX7uU(ehO57pi>Dt=|Q(JoV22A!=O-P5yvq`Z4EefWRMaQ{rJp}*K>(O`#UlN&8|XMIFs*o_QLt*p1wm?#1+z2sv@#1X@yuesz6@|ZaI9V!ALKciULMTw{A<q(OjG3L`EDR@Ed1gj<6kOu{6VPG9?BE_gwF{dNeYYs&PZePObdb#dc~q>aDc#eH~k}?HHmH4x-UMDJu2|V8Uk|$e1<MW{(^o6;^_P!vaV=+c7{c5EnOPAhzic_M8v6o*WnO^L+A0o9b{kBO0~$vyOn9(ilmj0;*8-jG|8IxY^WgFe)G=-Dd^D$EK3#j#wracAR(GI5PjpnFt;TV0aLK3<T^@zm~)AhAaJq6#aduz%tG;4)UVWyH!7@;WP_Sy9C*O*<p|2R!L3|gHoYDq+o9TZpXa*0mrAA_NK~7V;VOW!4o-N654Eqr|;30*XjpgTg4B|5S~5@j6&41U0pj!i}9Y&W)VK@{)eQIu>~{CjH9|N&W<*NEgKhwdMJt(t%O|TY=Q5N{#o8<SKAGUfo4WSwcg<!HqiV~ZMqgr3@s;SH^nl-5*%3M2@QxmZL{xE`nikev4$`}GuFc%r1z0zX3$ReL{=cKru&C8HF(!uTV3^s18-19;elGv;huu%S(y*806A~-o!OGW>7#ZdcUx>GtQ6h2M-RE$|7+S8%>YgWkZ6jp=I#huM#-(eY+pl0T_cw7QJ^e#9SbkzZ|664XaKk$!HR`9*nSSIBX3alaU#IM)gX)A)Z3Y*uU$=OQ#aX$S`kENZVdY80`!U}>WNbwqTdF^QLTyM2t89Aa1IGC4z(9)<_7-|=fyFu5GRsG&>FI#k(k<1<D(iP$NIq1GLcUmcGzEP<V1h+g4AcE9MxV*kDeySH!WRXAs;6|-e-(Zr*s54^Hmi%qVwX#x!j`$xBT)e-$y(e$kp1b%o>Rb?2^46;|6ad@!aI+SUeI!K5t`~l5uJ(>3_8L4KE8jjV@~394y-k&cs+a4*2h9N6-yn5Foe00FcI`f4V6YQ&^w*E#Lu`{a$Emnnc9daqz%!{8bXy!ZbjZ;cL({U`23Hn@cmp6GVe{;%kd?(O{z%sKi^h_aK?{eoQ@P4N<k=jCdBLJoG<!z)0RuSy$peN$5_^E#tEw@-Go!9R9w_sV$XUFT7v3yPb^HF1}py=PTR371|w_0HtV1Fc&jY+bAR|jMT+sk*cB*|D`do)8dDZ$nMMI(Zh_m1^(z4?Rm!cY=PphNb76ZDPvwzYA*z_7-w*zOmcFN&4gPMHQt3RCp0k>=d8CldI-?cZbR=~qwyAh7CBe%_(1@j+Bc|g2Yur?6PzN#mJ^I=PVaWsLmS(1?RJw#AuRpwDAh6<%iBT$;Uz6TJ6Yms;O2-6x&lfP8mE?XZ!8GEIrFIuKF)bwy*aM2&!xLmA}zhQQfpJ<AOh^I`Uy=`ZkoN-T8pgNn<@=NdQpc*#{V!S>zEBa6P%9eKZ(t8Is+2zfG4lVZIl%x2x^@mv;U!k>sEN1Jo0Fh?-Dj?ej-BX09_NYRmVMJmw^2x-9W8OMbas<Cna{@N4$ylyv=$shuVVULl=?f5X{n01vO?^B2tDzsjW>j`>z<|3DZdH##!8Iebef*Y1DMI!YvST+2p0wJI~}4bBd;pszNatnUaNHg71lp+vR~eDwV8#>t@dX)wTJtkBd|FsYTc9RGP%EuORTrZ6B1RL_Qi9@6n4u_9%h&v8~BovJJLtL-D$5YGmcuNYH0kAiqABAxPmf(diJk;m#3m`a*W&Nm8|0shDF!Wh=0{ZbSyi>HYtW5c2%dt3yH#5;dZY6Ks3{>m$4)4hAT;E0_*eDVGg;^Jgc6YriM}4*j+0eM`IiSO-A+Wpx{<`a#P=mz(kZNK;!!S1ICbgOH81-`FU<rtK<eJfHNul=C4WQ#vVp+gB2f`R1)twt)qK@}1_YhL23AhA};gFIg#9XW3Ho%?|)G_E_?v&hA6`jsJDTkH$Z@Fr$r*?ml9NN3t=Blg*mzEqH}V5>RQuI2nm-MgG|jWNu|DpL<~VTS^%Og9npA-mDjn^SMKND=z9($B!+To@Ak7&Ab?VG3+>SdMLtnksgZ4r%KTv<tD?pw;&q3=U#_r;DeBA&7<(y^~lBJkGcqjZOQYM$T+X;_>#*fN~Ej^7<-oy8%?6_ls$C~896g6brEFIU+9+4S&^WBVN8J|^Dd&!fJk7UEq;Y7*dFiab2ck7T#6AZ{@ky-pk(Q~8~$nGjLai9v+y|nW-b7NGLhi}TdWpaWDyu1p@%XKl<A(+-Gh&cy!jIH0UhGJk}f^XbwYqn>a9)7u#E4wx@|-ov53Qh1YzuiJK6&8K!^q7$+BQ?V_iL~Ri28WP@kx0v0Fxhy1ww`E)4ab4EdureRv~EM9;ekl;ij3$)Q8uUZ$q2tm==gT$;$IrV$Wby+Ay`7;5D)gR&Wm0NYd;)tS+JLY$8g6!iw7`<F>B?vAj3-a(4I0#c6B9j)ryv+>G^V(3l`bkAXA)QmA9eL%sWyF>5Q$=&G&n>hf<;zB~@zC~tuh&P1=u^sTau*dkK9BeSi3`ijd0x&45VH&?#$zx1<SveWQn_j`c=J76Kg7}JR5%XRsW$0b7I<{*krxZ~mJSn7(6`Sq*I%FBH?^EabtdT@AiP0Gq%#b+_mRtS2xx^JNQuQy?k?-69qYjJ%0jVg+LFUU`_3Z7C+5g_jaekKX5Xf8alzxG<67+|bkTEX$LQn(Zos*OPPWjZ5R)>7md=LLCR_N-d{ZRLB0qOf;*z(YJ${8l4jE0||gEk1HRGr{h>4ObK3ifdZmqG3@CwrDywdd3k{wXeu!moC&k<JSh+|FB@+VqSowaftY2SEx($HrxNS3HT*yfBHJpK@VuA<`zkmp@Ye-80U9Fn5M&oCm?PrYS%mvj`PE+XL>osCJPd#>R6J?&*W-)1;O$GiNHS4=|?Oftr$7^U><>^0JS#C9aGa$7|k_D_>BX$N0UvtpvgTJXlzL0u(&FU$nDFtrtOG8-u%1^Gm#|(-(aunvuYoyqrbWEMSyJu6GaWzqrowTFh^7D^@-PgCCy4qP+ei$xuJCscU{9jGe3iMxEd*eDlqnX@rAwZcgWt$}KzNaPvIUg(EI>{OQp=Q~fQ)vzd-mT8e=lJ$lq{YgPun2#WyPRnuK+<Nw5MERjL*l?yD+QSfv80c%o#*7aI5{TbfyZ8^|zmqWbrU$MnItDOPE?{J~B0Oa9m(7f?cC&F-E%1%X3ZdEnHiX0=mi6N03<Gx#G(8+`$;Bcvo+Sg}xoJ#q4V^|RPL<rdWwmhR!6qoX%w^)_?s;s6HnP4AQ@hRG9;`jK~2l%sWf?rg%<8Va;tsKLBuHII3sl80R9>E{M*|*HE4b9NOUP^jCEa$QWi8?=z476fNoAO(y?#~sOmj#^m#KQX%9t*XEXB<N>4d|W~hYzsKhLhuT<xL{vFMNt}z$`$=D;eQ5kO-phwnxbJFp5nvptN2}`w4TYFiAACRDe^!QD9ELLoVHNXX=(1fE^@bj?xMB3eQ{7XcTp|EUDk$istpjodMwR!n65B!{o;<ZzQq5Bw$oi*e)iI=%mW{_X3_rCC#0qINnfOO9ViQwch`2X>54N&Dkiz^E(ioIKFK5!<ZcMP4HFp@3YuG&><+KL4agrFBr%O1&_g&Yr20@l#=|UGe<G2ttWcnfm8y9X7G!6O9Gvsc)aL4cOZpmpa=88+J=$G*Z+d0M*a~E%V$mJp?AL*6I55nMh49781Vk~Y6_DDjxLrt21mmY2C_oe$!Q8|v{#hb&@^pysgW7T1|3Js!Zft-#!X$beTsA&%r{PylQBNWg@DBy0o?WW8(IMF0A!2)JReW>=esv!7>aK<ym$~>M-ZsLMK$@4$<>b2Ul6uenpm(jVRjnX)sU|}%$8@D(}(5cDWa>HOiLS&S~tT(fasQM6ts&OA$2+EQYf69`6IC4V!Jb!qw5{KwHu~3Jh9oNNo1g8zXmjh7MGK|hI*7dJER5Y9#IHa;m{mbhe<MT6f4L{r|1{n=#aMfhPBne64MMkU+D4;`_D31n`B&zdcAhheZ3>pO_1d7B_R4HGY^u%tIcy&_F}6f$A_~Sp$=F;5C4_7^LC=?AN$JxcVpYrAJ79Shu)noK5>(Khp=;=jnR&5E-{Nb*3Y+Y+7%L?Zl>10B}g%Por3(#y_>t+f<6eV@$4h=@>4xaK=XokCRt*p^}Zs3%^^%dssNHc*mVOM%<k%h19lNwx-4H25aIWCd+Yn+1&#4476M^vJ>qghq?MgqxpGp_J|q4uHZF}>m@1JAxjwSjo?#GV#`goK7~ST%;9@UNjZLV1EQSP6`FMSE^Ux!-S*j?cQ~h|q^`@$i8#^2o#0d&mES|W)e2sV8CD(n;4S)r=5K45sw!+1Xj><kT$AI+dL0E~%`ZV=ON18Gu$qz}Htn8JR$U$x3|M)yL4fl60VP3=_b+_56`MM&_fmFi*eTJ>b;Ds@YZ?SV5zmc#L3=}mY$_wmRwvlE^L1;?ASmKh9Vik_hz#}Tr{y~Yi8<6bFgsz#5B>>HlzrKI*NG8~SfBdMx>2{6O!L7WlQnf2pv2XF+S~C=>XkKlQo}`I@>I!9OC@%rZ8o|+6f*h*jMHpD9^7V2VP@()rR+U`D6-q}(P0fwB3*Wcl;25Se^=-G4y1s)n)VMkF+RRJ+hDEPt3JH3RJR9Mr=UE*&AYY&L!SaM+Vcul@I<vdA&3b!TGk;ji6CWq?AYW$8`5ZArDq$30`5GIf5MC};(sG2Na0Q_=3M#7Okav7P-PEm<OfgKbM02u5em6SO>1SLoc^OA1wOIpSAmsn#d81+yjq?c}0HPyDN@Z?X^*+vv&E_FxO<NbsEhY}K$~7Ss+hk`3oTSU^P@9R55^{u>=V5F;`$^X=ot<xvuA+~SJSG`|#f07)*$~F$CW}C64Z>we=Wms01~lH-M>P`{WWV;6>*@-ZlMAMK+9!xmY}lY!PO`^!IZ*fN0lsO=2J_>;W>kp97a3c*Imd^`Cmei^v%}G9uY#PD&nK*3&K4|ZL9^umB+%FUlZBZDz4<awBUf74WsyAA-(0Vdh{#B{HRjQD6xhSETI6^hI+&3Ax5fNfG5~*8bYx+S5uqT>_g`HB^i_AXj9gc&aXMC!%ZAayg^eQ!vZRCQsWzxK;7d)$8cjEahCi*$N-``hoAaUHHq;`3USx#1?jH)IHJrL~>EdU4O8EGHM2VwQ6C>UdAgXbUCnx-1BTTLWmr1Z;j161GflE#idBH)HgKT4(8{fwU#>eJ5VPBEWh+?f#hUF-<Io>|CZKN?rtggdUFGwGDWUZbD3prheYRJ%*uUCe5Qn*PN8?XFG)>S!clUXoQdi_XQb*Fh3m}x+z1Dh0zpjFiZYZNNK11d;R1h&a<x9XPt6q+#s-?fN)f?Vo>mTN(xnME%&Ynw=_ZYx!lnp7EW<>Ingr&VB-HS7MI1d|#N(&ojq+?3zIa|zLnEy2Kq&+#qapLD2%1f%&3+g1{KERR5z*<$_%POCFmCcLN+m5EJ<gsZ6w0W4eR7=b7E&v<e~sUbGv{_HWnX@Y$3SLcq3c2=G-O@KAiE~3f68*2z}u%l|rHKIj%Of$2nbJQ?oIGZ6>7k-3*vb4ZpZ_b+$v>%kdKlvxQBs{L_fxvbs$f!$-;~^A0e}XmIe`aWYH-rld36Y&vxsRC8CXu^|^95W-jM@x1w_hF6EKUq;LpEmp_nAQ;q?Rcer=l7qqKvL?<u$DVETEcW$f3-*Li{{|^_3Ye-mnH;$N>N#4AUbKU>ZA9OwTDW5oG^CK5*>JX{|e%xXziykY@74ZUrd$2C8TnIh;zs?2>WEfARMK-)3jK?_-$)D=1)peXN!6JX}<PknaORPS>=d>E336vir7aa(OfOr-2r9fhI}L_d6h}V4~1^-|He)bhc|#<O9iO$YUynsH9{AM?vObN-ZlDE8JnoU}UuFZwA8(^Bt*lM%Sq7i(~-K3spwti}!pj^p*6p2vUwi8knQzR$!U8gQ^9m%DO>0d`BqwBc%+S4|@Hgy%avhw0bInjw_=(4pea?>^vX=`diyEOJpD;!)5+vby_8cT4O3u{*Uk3{81q$AR>gdMuEliqD9MNf-qMi4vh^(=A=8=m`0lIbH}Dq?Ll4<1?vxyD8h`beI)kHOIt?vzuK%S%shVUl_Xo=Z`chZ8rS`ua^6;nz4ol0ACYDrX}Vr}qiF*cHcfgC!>V3?L;)dhAJ?5s0Fdh&mWOngE!Tz_bTjdW2tT4R=w~9Gs9(BV`Z@w>!yp2)2RrD6m>mytBCme(4&m?i{}#eiK&1h+9zUlr?B>y3Ssg;Bh-CpiFYK*tyn6hrqX+|4{K-%TqXTH<SuC<!R`u}WN5iIe4<M#77CzuI5cWb|ib1J#t>*p-OhxQbZ+!gu70R5snA^K3;tV^%&Swd}*eM@FFQL#iE5z}(GkwjSVswwgr$|3{kgebfBw@IIGP$!H3YNjw0~Hr*MDLmSunSwP?&L4{gPHQ*HxPHhs`}!IVU!bz1brN~hk9T5IViHSW~J6S=JwPGCfY+Ts_+acRyNy^fIcmvTrD5|@^D6lFkMbwzz6|1cxB~22sX9!pdB38WR)SCTep?*ua9x`ds`Bv+-gtFr~l1PKz2{roaOT};0rU5V1jDX{u9ydw~idKI|Jr;7C=o-7=#^Hcp=qQvu-C(wXtkA(E$6!;eDv{-!ZGuA{ThypRZ326N)9kS+IcEOHzxXzb@24!)?Cb$Ar>J#2>jhiBpAqM55jd<5Ci>sa3hCsMX828tEZ+wLXSc<|z+j<-ob%vl}Ge$*Ol=(*i*59gs{Ct6u#6Oh%0>AwUTu8esgL4#*B@=MaHI3j5`K9N<u5(iUmKFnijNSyojf@u%zrH$F*R?nv@k<FWpQFEQNKMB~n{@MXSkKx2l`Z2$7x99BGR=mxO+I+@YjRW;iYZR}A&_iA<E7x>`~Gc=K9Egw=Vb^T%c;dj2yxP|hDOc?A1Pw=W&A1Is|U=A*Zh6Dg*K5mJhY_Ib!i5n?E{lvQTEuNTftJsn7Sp~FJ^z@czHe&SEe;6<-1R8B-4KN~wrxAL>353=dDX$stv-tuAkl{`{B_h3DKO|sxSK0J}u<!4h^|5yL{2D38m4>pz4mZT$w|QFVA>sMSoPy8goa~}58_tC=za|QqD1&f?`ToG1d1TZ_{6)1(|AcO|DBTqhUCfByQc<%^?ucN}wJPJ7uPPEs$*5v%+WYeE)lCL{#h}?SWJWkYQ7`JSp50X@U=`igL^2a#FJCgWp>L}Ojqz%Q=`EbgXZ5s4AwP#wJSUnyqvT@rXA;HS0L>x9ZsOVxM@K2r;uH@JvLsmT0U*gUSPcg`Q?gK;X8tZGt{MHAnOD$(*3JvPc9Kh64H9r3*}t^%Ez24c2?9m(cjR|wqyBh*A8ivrlM1a7e_}|LY03KY>Y;y36uiiWq!%LbRvJn`ndFy~e-D@~dY=P}@<Ta3%`Od4*Bxb9Uxol)a>hRm!jzA<Ng?_hAc2xmnCWiRdM}_`44Z!pg5T~AA|ud|B$}NZKCc!PpMhud6B%5n#l&g2cL4vs^9gtZ>nG(Cpp}3b5=xly2wfpzVq9mVgngvHg});Y9of*a<-XT<-vP_l(`@2S7=JQv+~|;VWth*o>1pBa{kzyhcqCqAsSL$y<pYVUs3vC)&Hb3HRyN<WxSS^oCvy>A4kZ%n=+;eUXWpV02?FckQ_I8EmKf6+tAr{ieOU%<0@|#68Xn=w>s4x%i;-3bmL(%`5<V=3dTIi$DyrC_HuEf$jHrgLVwb35(Q}bQOIcf1^+~}Xd6<wwCLaJb><Wh5A)td`kO32ECVm@a(fS+3-LSvqlybgNR=ov`!8oQhX+g!@X>nA2p}vWDL_!0)lM(u5?@jbJ3@`uF7IQh2Hcj4cvhH9x0w3pqJb!uaJiOG7vkQ(eS{Ntc2yuNZxWuA|>?K#C5FTGp*Nk~m-I-p5W)F?dbHjry?N9PR{q|Xr3-u7uEE1?+q8LHBQ$}bTJQfrlY@?>zLv?lOV1aqG`$u1_%L>3U)^=`<jnM@r?_+85jvdd-_E_{Z&-fFn#y(gRG0`_kbc2pk)zUdvzAIO+;KuK2cn!K+HHEmi?A@8rcyd?!Fo!X&$2K1}ExHZ`GHta*TJ<BKc+m`YGF~+g_X96yXL{8LIC)2#Dw!b7Rv;wwO;oFYw9uHREdaMExO$r5xR&d1*dh*PtxZUa5Bp#&G<=sycI-#Ru*vtfWC<b#pg>+Fi^n?|%g(cYr<khkH6BYfPbeP4lA>ulicszdz_iPK=4|6xH5UzQ!;C8pnkNQ4bF=U%^AN5HzZhwb>Tgpj?=;@I@!AO^`zS#dQrIhP0e&Tw8U7#*`Acrcw``yv%&SpEvbXE`x;k4w*1zPtvBIYYN-N_6>1UQjW(U@7sxoCKMZ2LDE%y_ss}?%SY0+Kw=&)MD^|#UF9Xte0LO~31sx<3@QzaK(*-<O9JESu#3#!Ys0pAW@zY~`}Oyl5gv6!0&!OufY-l51V0&*$P%R}=Xn9W|^E>tT93+55jLkmLGWP(tPtCvk>LcsmXFgV9xCm@l@bYAUfh8Ed4v5s~m#?kV$Wr;|HZrZj>KOEmU7h{aq17;0NqASP8Qh42zubr)QOmLl**8{DXxt;pcQ8WB^+r0pN#`5cNF^>_G`N?PRvskjc*TgIY!WT%!=J!GD9cO9;zocfiSx6*<BM_8jaOju$I(a67GBqnCULZ}gBVDn>7)7nb6A~sBh-vL<1z`gB&p}33Cp*GqNL0iC=$6)_sHoHv(y!xBD5eDl3OG;QozWin(vxPkNy&|O6go@`C+V=fiRdja@5L3Bj3X&HU}ql^*$huuNtQ!+WdMbUtlG0_5S0Bp;AZ*BS)gNOM$X0(Y#L9bgp~v*rZBHlBa@YJ{SJ$a%y+uIRYHu~WN2n7k%6H=o_onSV*XX$EI2kM_~69O5^aEzSaS{`Xu${<E^khc6<s2-Eb@|sh7LKj$}TQqJTx5F0{bu9PLNoexE4Nj<0|fc<Z-j~m(<_|cg5sw{r?mgGc#t=ta=b^jvV~hVHtM(FPIVyw^*jEXsW*Dz>?vaAo4`3i0#f;aagYQjxdZihX9w3OY0~aCk4W)4JfLlt(^(#rS)aM02q(wX+qOF7(M`yeJzwF#qv7GtD*fR@po61q%RSl8Sk{$M!s?M_3@>F4S@EULmP2zU47iaLx|ASW)oK*(jYIiiOk9KUf17G+7bK`(0_F~brKIb>G=}b19e~hfyU)iP6&EMvPRz7VDkqUfQ?5z`>8XX@Xqdb8v5V2&Q=ZLR)+<E<?eu2f*Ig4Mx6%YgN&ksJRI7&4bSb4aH}rc0|!EcX983M%qJaO^fsMF5XyoQXp46L{4V8su`Ad10)PX%!D--u_w4wV^}|K`2;M$RYTgo3#AA;o4ZS}2gUaTeU$S+7`n$NEB{>eF1&}P1&n#m?^zSFeH2dwOQQ+u!io!PA_VB@kG?Dqm`!~vRQId~#*}61qG*a~M+-;zIFbW<)l>4W_+BlB;32;o{X1@oVcOVre8*L2JJn*)}HbG<V^RyG8Ttdyk5nZo?JXbT<6L$3>+&KP<dJ|Hg00pTv+%wSpAr`@{DSgAgT0o)2F&onT+srJK87J<MPK2#G%TmkgTRo;qs@VlTcTGz%ct>tN@mfW@7oL~;8#1Uh@J9-(Lcmt~9~i&}Cn%f(%z2yW5*eoNA7&Z4$=}H-v<B-h2?b=#+JgirzZliw?Sv9VyzoON%JT{Mw=92l0?MJd?~I#1Gr$CphdyF(5*rPqb&6Kh5U1w4MmiJ*$ArbNmA%^ikzI%X>##1?dVJWAA46vJ;0H`|$8A8v4nIMcLO}}V!_w<W5COECo!!T1=|~^N9;wt?z2OQyf#85zF?`ubAze@p!r6EZD30<~7HFIb*BUNJeEQfe%S!?CTgIoE(Mq6B;L2HE(Y+8QY>^%9@WPwbEdE=WqGA#=WPjYpk<8J4z1s7$H%ML%>aC~(JQOW-X@mT1sJ^Qq70sYOe}zUq8*A;Ey)qII86I#(woS0IV)X%DH=yY{N`c~Z{b8GbHW;Nla~MBTHJ$%!f2vHF{YMk`A@0P+=0E3P^?h0j_-xN%e3X$pMEYUn&o}GdPXzd=?ICnpao;!KkebmT|NG-UgP!ANjH9g7d)Fn6f3c0Q-;ZPh(Ulv3Si5TUrAc(F1gJzpt@wQeE_y)iZFVRjPUKaKabCE0Eh*<wsdUcwi>TzaRKy%f2Gbu9p&olVOEw@aFXtri(Q6N+jQy}9z?K!B?H=&nq3(8<qp};wtfW*|?ocxG36hGK_zW>m4_B9-ngT-qR_2_82#|udc}ym7_k?ub>JHL1XHCQFejuR0ZwJ$E!dNDHXtc)mFNvbTh!7qt_(YjMns^l`90AOMQ)-BR<>4#G8JVVkHS_0XEl3-<RF>|uFkk>Q44DT66YJ;A3BQ1pfz)2vLAXxTlieTMED<dW8K)Q#Q*}P)gq`SwPS?q{RWK9;xBzDUd>lVS{SD{?2Bm*p&|(|9ex&UWa86pCRB2sdrU{pL<$}SA!2z;RJKKgu8({-NLl_<zAgaOxXb}xB)*fI3-BQU2(tKkU^V%FpeR-j%s~=+}h_hAUt9<on)QG;|RJGi5&ol1);X7?qh!-!uoE^M2-%Gq=MSnmEP5w|(0Iid`sLxa2ea&Xv7TMLN6E<;$+&YLBGWJLtWgBjrWmHWl1L&>8T9xn_iAQGf{hvwVd9#$DoogXb7Atl^bqwT0L4q-3JPc`gQbxnnu|$;H&^lijSQ$e*1X<~VaP#z4bcQp8_uzGwgMG~!UgrbmvMhg5qYP?-yT4pC$B$fF!!d2;W_0qM;dAMWe*CmqfrnX@C)=dJlJ*ix&OC=yR@@)LtI&T+dAk!gx@%_wT(&2t<CLrDgqcN`I-^jnypZR}1O=R0cVSyONlh#^Zs0=)Z15Gk=H<}z73J-{2@ywp89WZq_X_JprDDA|Qh!PEU@`vy53z;Jf&`DKftQvqALr`hcnFQNIsDUj8NzI(EB2!^Gc~?NFsf_Ez19T$sL1la2!zO@wx}P2(iYNl#luPf`=$5UM?LX)amJpymatW7UtgU&M4XpXoOsV8kT-~17l0M~R+Mv6nK1akA}5P?C$wRzC~*puZwr8^7a%nhNyeddDmG#Bx$##*%0}X&ol9y{S<ZJd*;I+<BRlLmm1Tbr*TE&R6m}$Gh~oo1F}|NYxl-kcm?xj<JoDqGLE)T7io7$3M*I@b3Y%_R(<AsX70S9|xU40a(?jtH`~N^E0XY??cOSOm9<kCW`{NUWz^~V+OjY6WGOK$y8lpmsmMbEVn-zg)5rd&-%s2cbI2QobHX^2coPT;|hJ)73GMv&896qaH*2fu<a91j>cKKogu@^Gj0B1CsP65K=$o|7q#h-G)GCVzp+wq)6|NNUsaU{h<(iqhAW{gT;d909Ni1XgCZDCug%%Z)SYvu?{mr}=*T!&Kj_-ZDBcsK8C&J~eRNsTUet$jOYrsQ&C$KzWjXsI#(|I3^POhUd$4q#sC#Q`}u{Y7()4DyYYM;2rOE7zepO#_~}k&QrfmRXS0K=Uczmx`S%*Ggj1M;#0(dtN3sZI#Rdc0FZ252!{t=8g(mb&dztH9`ur!#U(>6vmk8<BdB2W~pblJtphU4Wml`?h3ak^23qEd}mFoS!=NYkd<enN;5TBd?!}B$A;Pf!JJVIsj20q@r?_GOo0G`(;ORY4S-Hk!!=uGh--{IW|aB~@>Ji^E@RYbzEJ--BueymypIgAuj@2jCy3_8^(<OGk9rInr0JmS@=pDJV_@K|p8O5F9AAmuUxNqJu=f3RqO{U+JkTmyKY{jarGoFG?01(jYKI|UgE{>rggL7x70t37Wk!Vw<h+9wTEtX71HMyOxu*;BNM<C&7U4(MP<>>X>Ggw5&2r^yYN{G2SC)kK>C&zbKY(3CueQrEf%~BzX6~NDVF#6QCQ}qOK4sT&K-ksYW(u!tE8ktT=l!b5`;lP!Nfmud>j$|CCI_`j#XICJft^1~igdh4?9oWDPO>L(P8Jv#Fxsb<j9D|A3l6(*seY`6LqT7gHt+fYOKkb`+zXtQ<C|FV(Tzf;%?e!7*%pUXEH(yRi<0{I6W3J|v+HmpoCcJtnV%vyLeLFkwbG5}h>N>XSw?wD-6DXmuplT-)R|Mrd|>AXsa-(MPJ(3d>G@tJLW_3fwL@gA%x@v&KMQIVo(U}5bAX8Zz2pw0lxNW3T#jiy<8u~YG()1r6*A5Jg9eQYV1;st-<;ydv7J%rN=0Uv>n%{bVnby8xt1h21shrXB2SSZ0|L$b3wrMArfu9-#w5`Mcl5%X5Q64%yJX=ExTJk2#L*Eb77TRE(DjsnfzKD!uY?w|*Tr_+5I31KWZShy6Anppul1Wu`6_G|y|YT?ru^sY46E%4-*R?+!QNgeWC}4uxs+uYm2OH}VrBxlsM8Rj4X4wF;cm9jhjo?SWjF_U5CJYc^Eux>EdoYYiWmIy-#)drp!Tg{l3Nmb)b+Saxod9R#atZHra}o#q}>n*oROm3#vG=Jtk~R6i}}QasoD_b&GVU0;tLm*h1T6Pcd!Fne?F#DDM1dt;!BU7QKrjQ2mf9ch@v11M{)R<7=;w!G2ce%lu0pfZj_Ra0_hre1SV{H7b$6<1DV%H(?#ul>0a`_Z!1GO(*2wN4<l8!@59>mDF$hCKH+q9mv3m4XrM5}B7duG=bx=&qjv1;b#`Nuhe>v}EYe9a24f%}@64i4WC$@zQfF8!cz#HgsN5+%aiqn(Prih&8-sbL#Nb~;%r(0YvoPU)3+B{EaZ)}3%5i|MGHiwZ!;|XTb)BH>#wB#S#CV$02?DDA+&aLw>@s>K$EGQ?vAvp8_bFj!Pe&kF0)%{f2&y~-l(X8|im%X5djsSfg>nBdi{#Hpub4oZ6~w?|FRO}Ws;ZpM4ouRLQ8WPKrEvrBKz;&+Z97@$E2t4UaoFfStANZ3!9>v4nC=ebFrpBN;1kEI&|ZiwbsTmMJBb5b$TaJ!Q5m~o<Upair-Ho86q2me78pdsFN$L4fYMKRi!WZg={-Oz|C$w03Q0y)lu%uS-US8)Wq&W;-H7I=R(l0eSwX2P5tJG)tKjT%!GA)V<>1vED%F!}F0y)RT2FvB5-ZxY*Ms4HGSP9X0DepyFdDI-y=JNMb<8cs>i0$Z12UFCO<_j_(K#V<|IIQs+l~o5H@=nw;;W6WW_TR+*>0o6JiJtK|5B#Pp}plp&V)3@3V!KCS^ppAKwYS$ei@H^72Yu^Bi31&0+&!`cmcwBeDb}2(d_||{KafyPy1yl?^p!NKgrreypDy0(zR&=Fl}E90;neuw1#6@OU4hhJrdW5{zx}w{XC^1M+&G$7#W(qV*DVJo0cl&yzoP_YcGT?h7iKY465w#$%*$+nIU<!<)gv5Z2W{d6vtlrqoj1P--X((#Oy|?7&Q8R!F2^%_<pZQoIdN5whBgY)2fJlKe7%|f3?z|;`QtJRKIXyzOSB1M^0GqACNM;{7HMMIW&r%*2TY{fsn-^IA1|jdqB=bkR&#USF_6480hfQ`;mw^ydd1Qiu<`D-sftqB698T3-JPGVN@mbuGT52EZ-Z523<Xk!BFOn!n92o1LRz70L<2+0uiZf9JIOS917UL22%N4T?7LDjDE#kU^Oq<U|xg#|1%Ix_{0za4xoO&J=nnEaj@Zw_E%?<`*=AB0f?$$-qCb0i=4>n46q~oZ{9}p1Tmm&V8Gvg!sYA7cV<73Yyr<FI8a|}z^lhsOhG&5N2DoAnmQ}(SMx_>_@nXVOCo_-5+F1M+!3q}%!YDu6BWgysnKx)Vp5dth1bcy<Z2G|5l9Hgd25ZD8~}d=7ix}?J$9%71xN~hEBQH<;-}6yps9Tgrm+twJnKxwbr6iw8<I1V|6?GoOLqGsxP5#Yh5+E;M~Z-@ayLFSr9Ux&)*7IK?hShbfZz)W7Vdyb=tnqR2)gE<NP<5s821x$qVxZ0VSu+Fqh8=X^Xfey6?0Mvlp}UEP)?(CZ<(d#|3}+2LH1*MVgIsoCILmGoVHl;#FrbhYowrH%n|N53>e%0WIN){CiVzGLt;hIHUf1Sfacp_rT^i>)GM6YGb$^I*1aMZCjUeI+!J|zdmI?JFy~(k|AG4Fo91+|2dKJ(W<t}}SETaJCM_@!?|uppj4BdV+|s5?46S^9VE#YQw8ULW=SVpHJN*d>7iyDl|2>)~Ad${x$)o%Nf0}bOq`YM8Lf+XZR|J%P=Uj|z@^Z8621jkAd%d>Qp@_%d$aT8oLszZ%sFi?<?nvR^_t4GDvp(g!`IJEFVh<}aklKltbZE@k<z%nX@`YDICq>+&`x+lehiJU=qGM{lOrFwQ-^L^{KgUPowX|Y?uNDYxpPVvi`jUjd?QpL1QLcKqd3Q+@z#S4-XZI7`kiojRXqX)~SZlc{O_U~sLNFdcD7l<6x#Sn<9dT&WSapvUWu<m)oUb5F_`HOrx>CC8@Bj)=COD#hJu6+PxRVnQvSxnePvVObfe+zREUD?k>JL!QD3PlLq2l*HAu&h{<nmhp)^4#gO)<N<<-aeHQ6(mz!;_3r+^YQ*ZMPR#Qy;CR+}-vas(|*d>hPh5!%f`a<5Z(0P(T;Xia(b?k>UEVCg@H4ZrPK_Vm}Pvu9!G$@e_?_k-T?x?z#hg-QkpGqBC`I&~~fjtXYJN^G6!s-{Wz@`7w!82z5X+mNYu-ljowRNUeDJ@Bu5aDb(-k9AE~fA9T5SPd*pgq0b?v=`F}c9!|A{0^C8MPc^reBPm%^hBFO9J39jD9lBHv1@#1|m1U14N$4NKltzD4vl-s$_p+7($BiELFT6XGJM=;{2T>u8%06>pNusj(D+4TmleH~CXS<DicAT(y>w~`dz8;j4x;m;(?BuTy;Hzppin-@mX7ubY8VB*;9CqPZJAI>KUFoGCT)WrVe>)eJk+YX8>V&_<hS$UKPwZv=-8==l<viXur61Na>%O$>mRm9$#Baa7sb$7f@??yC!^M`^q~aKGs3G9<d-6IkqYYpaHV;~&DZ94lUn6xai0U=<nh&Y}0Qk^Ucp?OEml8E{K<F<OZas+=SiUA({nS*LxqCFotcf(??~vu@U`}t`o2W+Vm={r2N=2K)2nw&*so>DE9*ueAOja&b25rbnaj2tv*ndQ79T<uoF3aA~^0~@l<;1$d>)SyQ@DTK2Y>Y8K02mviK{4A`E_oD)cXAE3iJ~ppLy{In8or^<6H&yYaciIpi&s<1pSB=E7dsWi$->=6f&grJ(e!TQr{h=t8+x&C>IB$m)d#1j7eP|~P3B9JrTW>aQ@k(Gh$7?xO$K@iO4B8O36GlH*ZwgkofM(ugng&97?v^rvJ~)VD6%0_l)7Z@qWEIN!yzjFWA6RO(OJHv2q=x`Fqnh==^N2$PCoXns3z^%)P6!K9Ws(Nk7tpHw$~k=1*6qek#z#Aq!5A5Ib<@W;X{^xi65A(q8F9#2{sx|PFfl6h@L_?jrdS-1@`U6yv#0%#EMVxkfH0Bd?tnYAcS7&yzJ28J$zV{z{xo7*dD7#Xh;_T--!_VM$Q>A7A<!Tvuv2zXq6`pAJ~OPsq4(-n*;%l%dohdq?CQg?Mgy%tCixzwEieVO0F;(c?kF_+X5zqe4`IRwMLnb?(jH?285*ssYvVL{MMN!G62O>b0k+hPV#A*Q>>RQc=rWmS&*O2nQ3DdSdY(V;MD+^?aZcezlK!epU`#2fL#p6!16iiNu@~@vMQ;0&@mQ7n6<4)*g%@fg^mvR!X0m@A;URKYsNa>25{4(qdLuXj5Ba#S_3>?FuY}Ta*1CxB$@egq%|{`puD{_FlY@+3B?p4PDL$a4F!dX5}pt0hm|K|yP#`_1q(vHFfVfsy8!<i!Ae=#i|^MLy{y$|MSh@o1G9&`hI?LN+r-gGa9wPcqXrjpJ0l=A;y+|XB`zp4zjd%4TpFj-!XZeMpBL=V(M+t~BCbX8Cm`5a1-)&%*HkTN4GY_fB^3U@3Z$dhDK4-P7LF#x)YgQkxetHW<3T;>H-gQrbQ3@6-lkkM#M}`-i|UpmUzTHYAv;DXtp>UuxJc{FQwM_07GWSp*PE;0;$}^h5$6}yvio)4khqs%Qa&CO95f>-*WD&#e5qE12k=p~qyspI;TDm7ZGe+b?*^FMjKHAm=6aV9Q+B)xWhP~~>BzHY8TwvUOJjh1c<5`>jS3%gp=h53;YO=Oamo8*AF^q`@UrN9+v-L@xggBM5qK{BY4+!m`Orn3W<Z+Vgkx${PNv(UJ855jU<1A`?20RJqqhg_^W&ywZPd(`N^xbPTLje9UZ>y@d_zkQfvfV+wm}FV?CcP&%5;lyApkx9QJ1VW>O61aPfGf})0@n+lQ4V}JWFmxoh1n|rF8m-Ljut%zI+@FE{vVsxj}JCOt|kDS)oQ3rOYjQX%KJ1;y_*0J~7aq0N+nY%vX{iNkA0F1o3OQx)^tU3h;Af?CjpjBqZWiN5H5|giko_m$dTVU?6fpCq<?186ZPIioqRxH9CqgY_mM6D!7WP(%5Kdr+Aw-!kB{Z6x}Z{Vstx2?<p7KL`<}h@~`#hZgV#IOd~9F?Pc6N<KeE*Zwpr@v*UTqA<8n@X5x4}Qtt>}q-@r6Y_w@Vv=V)GI;lR=ETf!SKKpL$(L7~715YwAtaeZdO816Npm|B*c~RB$pe0z+UlNwH8O655ZXyabF2t+qHt3pI#e6S6V#SxiGKJAv1^_ge;e-&S7#b=QxVXYkdW$oh&k8doWS|46%v-!XqFQ_UPMOr=@($NLCl^y8LulmGm}>B4_u+3@D8bMpwwM6Mp+LqvRSSacvc$Kw<iM%`GcBPR_MyU^>rfo-yID;-m~m8*U_`1hmac(oSCVlBp`-HMnkPKh#$|9-CvRcX1~m71r30-KlD^cvoi3{Kh`^rACoJHSSmWbSnGsdnK%qaWRYl;1ilHQp)I;}Z=5)WPCcg)0NGI%P%i+{ULx3Jng|9z1f}Yg&(dPXG6`zMO&D;`{T!xiMJN9i)MGTCg+(L!4y_w5DbjgvJvyY9DG3NZX#VUBAAd(eIMcGTY$vkE3=uuaoSlG};nCI**4F%Nei@1cAjfM7S1Vo3-lNVaA>k7*2a0N}$H<+!&=7=xAX_Ro>j_rU+4T7N5S38&IQP86Aeatdab!0&Z4w#^&9h8X3tjNITuuxex^ZLELr_M#jWMnML0T;&JC*GNx@w5e)4H6B5MC%ga{5et(ABpbol;AO3oSEYsy|p0R3y(C({RMckLvN`JFD~dK=K@^O<R+lKRZ;tdsNrwp&e?6T`j<FvMh72{-C-*0JzMMBC4u-9HWu&{%}5Qds<7#ACCa2DN&Y72gNk{e9|%PAvj;X7_s5STDVgEWi4?%x0o{Y7r}Mnp;*<Wm3)|q9<4e0>#psFxy%U_<v_K2l8BlZ<mPO*Z5CC}B9$M1&K_&F?WnEp2DC4n(W9ZwV%y`Q))vunqr31gI1aQV_(98icIoa<rQ$>Psg2)tmv)6Vmp85=L^H8*@&fo649XyZ(3Ou~&VUaFK3+fZAludThjkD?)#=Bb*ZS-f2V(kX+Q6cO`gWQt6Yzl)me^BM@dnWZ)0jZ8kwP&_~iqG4_jBMM8gqE38e6^9s!~<wsPrR*aAi*lReVmEqWNtrMJe*FqK>;$y3RpRE<{~0tLnm)mESDW=G-EQ9F#u9Td{QHsO&4U{9x|vN=v;i4zNCf0UZZ^g1zK4pu1uM}PaR3N{#{ENfqK*cH-{#?+NX)_R%}<AQ?E)JG{q?8i=rn>LmV26;^nDb@9s`EFx(s_pI70?nw$$=X+_|#!}ffEndc|(pPgy9A|o2iCe79Xz+5}{H9u1KfrR#gdHTyd5vo)Yu8}LGgnLwl+2S|RgH8<R5_g3XHf2vLj?$;DZm-h_UFVjm*iCezk{zl7Pm5Qwi4uWVKs25~U-!J0$q~wCIAI17@}Ye3o7toaHtBCRMzegcD(XQH!jDrd%ZYvO0&ZpL0P436{-)S{F0cILopY9I^5^rfK177|rx(ZIqHMC;fYqH6ZA_(bm`D!u&dcPGh`}AVrOgL0Jt>WWjx3ENpqS+f5i1jHvEJdYTr%+_Cx27+C3>zjX3DGSV#1yR7X)dio>=G?4<%xBL?@pZsQV|q0^JOccK+3CVJCdnMV8pP5oVUFmUBw%h-I)YBTy(2p(P+uTY9-)4-BgF0l_q{-J&fy@WjRw1JJ2P_7(JAtEI|?TlfGkJKm5j$`XO@6N)GRwd|roI%%mTXVx>>c;Z_>oenRgEJgGkc>%D?MVeeEOFk#KQi;G{Nr@%2=xqe=i_+L4xCg7I5G6x8)fhs-YI9^{cjOEm|G>I5Mew(9xc3~X4Yzmi2V0$hBVQe8zzd+v=j8FO9H$jR!M(O8rlm|D_zC5bP3@wxRg}U=DkA*9i`Z{5p&%nmgz-fKi=!gwffsrtZUIv(1+%Y@YylFQt6Vom-=p0#)=1nx2-Q@9-Ial7tz=;ZM1cbqyv%u7B;Cwi&DQgN9H3zFyPNWg9bSIMxbB(O<<RsV2>P*P(EENNaA@Q1d!V=+tlMla)A3!@I*_xG9zOl=Y8`@7Rz#gvG=wQM?7Ecgs+5j{y(_|RKqILdiN$fAmy29|Q>)F)!(&c;Ub3`OT6)<)m5NXi33%AJL)lI)qaO5=^-8O{IAJ+o7dw%K8*CLgIIxs-@O^gRS}Zi9+sw~(!D^!jdoXu-pYbsU0^Lu~WSQfneS>|z2n@zE=^OGL1y1MEQwVs@luNxz0=M`~Df*mgF>G?ni5Dxnj%9ZZdwO4Q;YG0XX4AMdt%AyKq_irKygociR>N8YdL!P{$cvzgRB3TLCQ_PEELa@B;fAhzGc>DqAb`yrBjCN|dBIk4RE<a(uyMaGX!8|mBPIQ-E5%gFSchnqqCyHfA|5eYhg_KaX1EO6*2N9XbmgP$8HGuX+2iwmi<2s#0t3k`ENS{C(`xhW`lqCJSZ2ZD3cubeRg@T1v^7OV!~sq~s#;Cdu5!2ti>ZsVw#DPW1hw5}Qk291%xU0$L^EY$%v>PrNf)Iu7>&7B<hNc4H+BMq-|ST6xlj&Exv>*M&>gR)$-&79w+V~p%h-B6lk8q{gdf=WWO+srae~XStxmplT2M>@lu=Xps1#C=g9L@PK=EP`eMjx_PRW5?Oq#b=w}U50Es$7MFwpx{H`>P4^OL~IzIcU&KFsys=*L7l>af^EB<O<S0dpKjGrP<e)oHM!;t+dH8>uA#kPXB9Z<c3A3Z{LA-+AL1`QR4t%nrjxhbtJ*$0j>uG7JuI1pYtl0&@kL9)s6OD~CAtJWq{M)#~Ls-8X>4*%gSHouhwbm;E@}Ck<98lTP44w5Ndw@mH_UN8JSUXj39Z|6NQKCmRN+Ecc&^i@s$ka=zBz0n8EbtWp{*!(DO`R9n__h1$DBSw%^ixS@S)Qav4;{za(O;rmQj@5Tp@4+NJ;L3fa?P^+X+agBv}v^|GK=6@VyJVYibe3X)6Ckzqp5;0A#X1L=9$FN9FE&;Rz{#N5Lj~FyTaU!XHyKaPx;@CDwJ^;u{qLs)^#vb<SkC?4t@ed9i30$3qa@B*|-;_q9gZeCxG8cEX*iY2(B!SkVRGzczMxxY7Cmd;=%Xea(B`aR(|Fd5l!M$zoy#lMB!gRZ_C}bC<$4ESjiZalKb$*?SI5@Qhbz!!Bl(&}@_w<_?5riD6g;phKINJ?x!SXiLE^(zSKci{(gh3)8hFP~h`En2zho=nRxkn34%NP~j3SqZC_Z915g?oqs{<PKx5-doI#CA|p0Y8Ey8Ui&TgG&(dA9PS1)m;mHzo%XZ+*+-PEAf`-py|ic=qKiAUa6?~QQvVktm3kW7RWM3Z23hyX+&ORHUP5A#W}X5osyRi+I0H7sVULEV_gTHA|Se%7z5ZRH(K0k&$JZlj&1+frXT{R(qSNcqJs4V=d>l9fi~}w7Ur81_B!mD67ooe5G4>ALr_9W8e}01V6c{&KPjr8ekK@m^VH1HMsms_09SeC2XKqAniX^4x-m?WUF6*%OFi{I?^_J=a(NhO*z@j4$$|^ats99#!@!ljp#vUas}<N0T(e3rb@W!me`wh<MQ9c_n5BwKv7?~TAA^NO3+<?h5(XI!{FDV^>#?v%HnX28dtRW#@Sg*aGd{2ydSDjVO=9@Oi&ZS7_rL+S6un3(Xh_lIe?T5&xfo>>OPu2W4|Sti@mc-gJhWg5QXZkh438MSe+RqJ2G{doo?US(E?dqDokIbMYxVD(RU-u@Ml|(7Y+u}J#Ih0tFDedUgD<N9Z}-5+*Sd@58yG7HJz@}IKM4C;&Xs+DKxYvLeh>?Lu33gA=Hf&wziNKS8eV6q;yOl|^8Yd7ytD8{)}O%zJO5qpdLUs$BXR)&AOj7+H^MY%IUp;I52ZgxzwKb%GEutXfKV_KB^B)+ryK?R@!5>1g0&k~Ee*0$4>lsc#?P7?gd>#k=wgN!z(S=NUA+b9?}u7TvaUerAO{uzEhi$b1fky*0CL9=CO>TvpOv8=bAtnjDW}eDwFdjG;z~a9>M^~oIKi9cAR0I@gl-|7b~_eL10k1c$iF2)SmeA?9xSe*eJ!2|bD_0ymD-b#rN1CWjNNldF1D0|XxmmA;Q5+6PiL)67`8{f_|#4(^bZ4?qf`8s(3+HnA2R_%{alj98>U=DV4?#81~Hf-ulppS0=nXaq{R#R*#Qg(xcHvH2Y0R??aQuO?P$VOlPCLZT8oF#`V+KhaZH*CX}9y5lz@Ei;*L_Hg%Wp7rMb%5daoAwKj-l}1J*G~L6^+MPsAqqzk$SRHE7!d>BgDuPz}ZmWfT|(?#K{%P;<-ino<P1p8YRckf~1QLz5C8%l(2o2H)qLk#G>5fs;Rb>xGV*yEg?Kvz%+s_#^Sot2{d&zq+9R2seXQ_+t&+e2Dgyst-Ol*s5T^IF7)g&5;9g{0@mJCMl>SVU>_3ZvC&H^rKnz-k+3N+>KTe;>a$PP7-R@9Z`dt0gkZAgqSuALl*9u^Q+^Lv5@OGl{(K>{004WrcO-)uTdZRQ!#Uy!tI?aWPwu!I5Am@;eRY*y4xG+xe%h9kA~I3$%J6rXVi>>$P!S%q=2hZI$Dc#Y_mCfnaEcC(*&^p5j;XOZb26iYi0uEUAwn!_Ui!+>&@Ho#h@{>I>B}G@v@!P>4fqUN4aDmIwAU`LKas01qYT|u|hrGGH8=G5=hgb?tGqb=UU)?z~K`}L2;EjLd|qC2vdv2d`3}F+rUj0rAFtnfYFFm)}5LsDZirIlo@WQ@yzTdf*vzYzk&zadlP-Xu1`RiYdq19lLkShV;(BgY5G<AVskrVS>v-%+8o<RKQpAp<^OCz5n|d}Kt}aWY)UgFf^Cnr>Q$TCgaU2Ku3bDm@mxB@q_jgHao$Zvh2wH+0=+2;hQJ4?(h{<{I!B5_4$ie}sd+iKmYx!|j9<tsQgVI}v$P0dLusheWJ7A5i>CGtUp4=?Fw~6Q-|L&Dvoz!I5{mzPxOAEa<E-UaeQD4<<OAOH7crzdSm1a5pD><UMKJ!KV>pW}n``d=ENNME+%1(ZcTxhz2gH;xDuFm=9D=f5KzDn+-3bb!m+m~Uxf_ZA;ChLLN0eQZ2&VvY&V#X?KCt|JSQKN)S0~}=r_K{fd`lYmIte)E3!9E9TM881iRBlSxM)HN)Kl<f9El^E|IjTSN8zhZXzd|N0*|a{0m#*M9Yz5A^x4EzZssr<Q@C78<qD}!Y&#?E&e;HZe5XN`{&4^}Oh}zJYyr{LLCb=S+c;Ovxtvoh)>p}Uc*MwE^hH6z2iRKGpqeWX402s_J0;Y3RA}_20aac}0pQgowTO)-0cbTtYLo{&VI~<^r=1s`L~XS!@YlU-ogm~mYq1%1y4*cTVB4F;zuCGm?f3R(%gQMIS0m=q3P+~dM4OpbtV`6Vd@W*-$jZln^m!p5k%6D7%86CN3R#h@7f2N|y;|)xlxghl@E)b=C2=gNgc(_)HkT&9WPBbAeW-r*%v#d=q2kyY)_E)1j~kvj)up%>!j6!IpL>1dU;~Vh!G9a^07ya^;f04490lMw(Sq^bWs+o!gle3N8<N|yrA}T9<ZyzeZ^hPZGA99_a0W?0IL}jOAT~&IKBG5N$QFfYB4M(`RrjV+nFB(*+cOcj62j#x9DxCuMj}EvhWE?Y*X$u9uIN?DvAE6CLDu&Lom13VtB5KUr{oS=#=_z<O5wap(R4(ew-?=x({|Os(VxGS*QUgvUu$Y58JONr^c=En>AtIg&b82vAnha^Fl{*I=HQKW<9{`-NB%x~`jj2R9~SAld7kpTJmZUPMq*GZ#-S*r4+{Mdw;XPKjt@&up^8&H-&yIkydgTu?F}w{#^s@Ex_5lqW9dS7QHR0z*;gS(A{1v#u&i?Y1xNv;tFe9N{hyXuhr`5Mf`vw>93v>Q^o1(WjTkz8P}`hZSH*6kb6{*o1wLGj$!~kpKcWV|_gf}EbU*>6`MxrvPu`4K|FX*)S}I%u(h>H$Qc*V#1)1@<Co%IO0>V_3^?2$jf#_Lyc0Cg>CAyg8@*<B-XwoVr9*eMDF#g*(i-)I4+lndr?V@QYvsO|Gj{G#4WioK!(a|;_2HN6-ghk_M#(%c4hTJ8M9G>~eR0Igm4^%>@r`n&xS-^^g)f&dc1m#Eg3k$mgVc<|g;<}zYV6SXW)tXp8O@^B1x1no$!?x35Q$p3G+dXV4*`uc>>I{@vCS&0cXq+#(@{w6$ezE_u^5FzUtwG<weT#uRjS?D)=kMq8&(VM7WV?9uy-Ay`0@{oseH+?WWMuRPKtCY0g@<~7lz=FRP$)kk+1L+?Bc`DqcPIg})u^*=NZ&*9<fy(iu7r+w=V=Qn_y~V;7=s81bK^ALk->rk;SeW2#(r`DcCDKq>MZhtqw3SuqW=ZsHHo*KCaX#?qvaQ0oOTQ*2k@uV!MQ;0Qj}jaw=yWh#M4<`DII7==9D9}$QabwigqsrBr2|;PyL3{ZTb~@YhkcW@npA;r^p8r1Xmb@lHDQT;5JWjW@EJoLsTTyj(Jdrj~U0;*xaBX?EBb5L6F%%LX0LmrA$2!m9+h13AEaJn{Di3bGS$Gl1pW*ASg{1$#|djV5OV9pc+1_sOd_Fq$(0$yWYJWU<6icg%6XhMs$AT?*l;qAwT%R?7n>N%D>W2kvw{2{3Mz3b~ncn2<|1%G!h_81D(GZ>nx6Mdbs~1&#1jh5D@FV1nS-lJ+C)H|LI+1fjBDrYjEfHLA&`Cyn3;(eQ*ez*vTVPuYkr`*t*}L_C`{|*S%B4RQ08zNl+6xuDhZLWeT)Ii9SrtVMHYClZi;8PK!v~$S;Kzk)WC<N09i5CqdH8?Vf?DN5qC%E%eM*upfgY`&Sqwe=$?(MP`{TWKBGclhV1-14$bs%g_~x@A{EYk(qu-475!+8^Th~>Pb8o(C4^4g*IQXqJKeWOP5eE_g>3ErsejXV3nee_I>GjmN+QM*8dPOxDquc|M7GrguyfTGW2qwaSAJU_`kPEoIABUXeo!O{QSiIxVtZ&om)oy@AB~L``i2)<U{9d)o6fTRg{dio!nM&q%(mcObB`-?Dp<zzzypVb@w_m@Vh*N%scI#6N$!&fdJSrj216gG*MD>g&q%p%u`Gv7UgZCv0VG?*Jy6I=O!AcnGI>y;U?`~Lnv2a+h;qDgXDQx_xO*4#^5@#NvIAODC**~HJB9Wgz!lcyd&WNn)1pUUG@>}S}gj6R8-RX>e4R~!4@cYssQ(?YWP9da9>R57Mn-C3w6#Ip50=VY8boUgM?t?c#h<Cv1<yIKR7ULOg(jb`cy`V=0=T}^LBy(!e?X<k}TsBk~9r<vK=6lBwDgi@~m9$zo<P=7|m@{G9zYQzTD|(Ow*v!3p&h=up{Zd7oTYLjDv0Mr^=%(@Jh#%nFsGe?yJey5Z|uk9S;LIBUVgvK6Gqq);gN1ndc%UZw4$Ol|W1WtrRA&LS^>yB|PL%|I~gtg}bKS!Rz9I$zlF$KJ=jk(C?Ylq8izxxl*Qe8$e1HnIXpUG%r{LC%2_TX#aI)?_6c8DorD*2))H??wU_MaF!leTTje?RP}FZ)?-eL4>_Rhqk%B-^Z~gNDukA1CG+E;`zW}o_+{!@U2Qd1lg8)lw(i4L!$J0o0p&~;IZQ~(nxT!#ADgs7i1NrbSbr4|oFUQdFtHl%cGMUdGa;(}W+b(F71{UfN4<j4K85urv+^?W9t0r|F1?O~2C<U_7`FLHf^KL9t49WNu{6)8fJU=j(S!-+))CvK3Usn7lnM9mQJgtexd-^aA-qM*_t%Khk(NHFq`-g}!H3T-RyI*96;(s(YMDf;S-{a>TA}o><V<<Npp5itzAUMVLI?hM?RvK~e=1ffS<miFQ)mifm@|YKM6Y^Mq42lQFgR29XGi#ZTo?wF=Sdn&De>NcW&bXRhZa|DaKip&9}_h2_!0DJRv6|yyUY9Gx6zZMn*^L4VZHbRULqErtfQqnZ5Xh6hANgPa$a?3S6gt2zVvGAnXQGbi1tEm$0O@;Y!?qmW&?_nO&^cj_5P|~cJf?Pe@7yMZ5Qd}S8p-0^~2mqEIZjSFl0l0D_7G?`#se1hO{r{GM3){&1fE2QCdH#X~bAdxaX$t>5w2y)aq$x*-$FFlC$X(ayFQ8AB9b>%?fXAz4ajFEjrJP3A-vXmT_Y*pGi%%ZN+>&R^t;f`ySyGVMfKZ_c9*(s+8)v_kIB)Afci^YgyS_Zn`B5*#t5E-AJ%kiP=qR=T3LLLES~bFO*6GIY9OJ1%#abj8btz&J2vRYiUZ7^0{qSZn$jXxEoa!!{7I#raQ|~PjwqkjbIb9&1I{|Lu86mqU-vo+q23$Om-GU-{Gua@f*{(;?RPVMc9}G(q~a98Fmi(g+)?^Ph$%jaA3=Z3d9ATtMIIYEg20BV00PWiA`cDHcYZ8IQ}kQK~blSx(#Q~q6Oe7CE`MV|I4zuPh|{o>gJs$nH|%RNVxJY|9zPN4<u(zf6R_s6C~hlb)!8WBTSBR&gKeqUFS(Xd^f;IvgM27jVj;y0*r`c`Fu1e@qZ{MgJ?(4Gjwoxk7)vU>+N?;l+v{|CL0=`vrkidZ-!nx`+9Hw!0Xd^NwqbxQ8aNqU6JB(_!<5;4wcE!E>dXW4ps#Xf-7Nifh#xhvWBpu=2gApn{Vcwq2>uuCpz9@?NZMZBlqMb6j_lRa!UU?opweuU>S^yq=zp!Lwzr_Rbn_9Zk(J1OdOQNDii{0Q?jVQyNBxC4+qnuOkb!WsPyeyhB#_H-I0Xsz>$IooaPE`m@q;RT-utvpJcLzW43jv3>O((T-;1Sh~PjC0k@$(_071la^CJtuofdtV^<H<5hPUKsVn3#d;~i36bh8{`nKE-d?p2w5DmYhf=+e`;t_feEQr<;dqguY+1ct5&6C#;Y8S#XY|v-e-LP^QsjX>_9jvqjB+v;uq*z9FK*3C05kTUWqMq2{^>_ZPigseTomuq@D!SM+l;A=%J)k_F%!qmQL5ST3p(V{k$*psKS&f&1an5E2#n3Zo=O(I12O~rGuSc>9M=PC0X$?H;Mk*-s;MAHGbqll7ur%p0w@_&d?d)X6Wa)TV%;IC}>K(eK`t>au#GGMZM!j@6x1-ZTj5u5&aP>q?3!tAWtx8Jk=dR5MDPG@7Z}Upc&V$Q*&d=HVL?>F>;Bp0dW2(buY`Y%@dR*QLw`?bT1`HI&ayyeXDd86reMDK@<i8trkF3nT2I-{g^Q>deUvM?>30tZqsP68GMhf$eK77qqYb<qyw2ma*sp@QnO>Mdn*R7!4zKlruG}cggs5hDOb@1+^?-NLp8u~bwQCO5KKexPeA57*DY5g1as)vDHu-hGETOjt_NFv?MqZckvc4pl12@X1^n=Xtp-MDp?;ZGEaQ;LU|q(6Xa6J+o1{2-ATAZsR_dufWFdY(Kb!5it7(7MPQN>=Owz0NjAqOsoce2z0Mc7n*v2GPzz4y|R;z$*kI8`Y#KRJk+c(A_aEr`xnl!`0@Dn5*q@UjiD3&xQM{2Jt+98~2JbhZJ*J_L8CO8=_eo^u+p;c}+y^VY+1SutXC0w%iz5)eA6ok+=s8Fz#Ue8Pi}FL8&FE<R10eY{y#_7YAqSNsDn1+I%a2bG+7`)%a7O<a*GFaH2`la2_2DfL3<&YK`R^fVFC<)g5F{^tWF^^1>tDoyW#VY&-xE>JZ~nSCUbomFG#r&S2yNI21M9+nffFD3gc%>e!FGF69WWh7K0s1O{@kVs}=RD@|UWaNC?G?sL~bi&y@EF>#MGDQTUWr^nLk@?~lzBMUVU8opxDc4|l=%A1@84x-AKCw*^<z(j^&3ITZ>2x6Y}x&cA4*ikbT3wSW&B&IMbjTKv+HVRz7c(#d98IO3w%y??qGnX=?-l{v~i*ZSEjC5B>gy#|Bfq|+99$cyyDAv?&I$YV_VL-^HN`qG}p%C63ign4BJ;5_?_iOCI*l8tPAy@;Erb)srRtmF&oSO`WcRLc27<^$2Z%nfPJZJST)(h*Cuw)+&x_01V-h(#INe!{N9lMt&*KDy_^n}+Oy%3&d-H<4y)Oj!PCI{A#`ThX}gCu}ww9^7Cc~)S_l~>s8p0(b<IA^2!lm`3toO>jV&ApZ8p+FDBY{~3p(*o(0|G~<F5VQZ9;$nS9b-ZGx$bHnofZoacsUrSGhwv}rXgefos5+=@Ljhoqr4c>K0Bgm#UE?%^JrmdY3~1;0k6k?8K?zvN*(CN`K17xep89JnRkI6IxPoUnYr4+3n+v$VG|7rx_ZF}Qj3^e_(q9Dtl4BSV5)dU#lQ@T(L4%A>6<GRqw%z$VVQr5ij148r7GRy{uCyUNIHB(9Rju!sNcvX@f`F_6bGP+>skbU*ppggD8BjXL{cx|_&ESZf3a1NblsFqva+e#Oa84rBktpz0Z>OW7A{oqoDDOjXnA7xJm)d-@1q`H2?j-9Fj@)P28%W(MjF-Yx$hKA32yc0#5jiu-n3N{^l)e*}e>3Z_OO`uZ4yYW#v$5kY_K75zRhUcL2Y*TF$UKR_(#OH8iAKM>m)`PFj0xfm*N=-B8s#1+yRvWXE33F{GU%(mR&|u8iyx1>H=sUw@&eL!i>G~|%2g0+&=+3ls=9thBibepUs_kA^>h?0v4{8i6SCMvW1#6N4EK2A5*JfoVN6wtx$wWk6OvtIuW40}H|D^mlZj$4iW<V2-l+_3(^6r3jolLZ$UQP?4~YI`Ul0e7gA6c81AYYkb^%f9boq~Wf5KCYy8!I+`aPHBoH`kHJ+(eiD5Bpfk&)oDqopWQ-t*8RG76e-1z<?DS)p1uQVZ#q1#UW?eb@*lr;Dh(g_A6>^!ODgR76KYYm|me*fVe%CAE~-|3xi@NP_QAfm@gP0MUQ2FWO0D4O1Yh%9vyAy|glcpTczr2`r8s%TA?5R!&~Pyzv2WH=P1%`p4IB&dZtkZgTH@g_7>~?|)u!TPp@i``Ie;RNZhCq<DdzTL8A8f`Y*}#Rd@f{q$LFM2Ztu0C*N5Ga%R_wFI&PKg@Uxw3YcM^yE(`CQYe0`Pbmue7URpm(PGW553l9Y;Hv&&Zq$s<gK%3iWQT$)vZY~&or@)fU7ZqP^$x2(W+6=Jf6k)Vu1QQK#pLu49+*!J!149CApLliU8Uhu9fRmFb2k4Szx8J8|l&x)-x?MoV#FWy8unVYE~`q5${l${ozC!ld~_9gDO+*GgQRVn27o`&V(IcDxr=8J2K?*fJ5qi<j-gg^3Gy$R0}45(Zm+4Tb(vlJ|I8(BK*0|*!|tEhgW5H%|EYSr3wAK`(VWaDqP)AAnO`%mqSbkpaWaw!<7?S|1{n}az8PZhBoqV@LonQqZ@DicVT-*_)CfFFU)!_egMV=RD=WyqJ>9AKxf41!!QhUqbO>3%;7I4Tti4Q;1d$bM&p6cW`UsZUK{!mHL4yjP7H?8!M;<OK{aHONv4!i61mgfvWi1eK08_C0t*D11g-=LAw#urrydLVAUCF<umrbd_qL*|>fjEcdv#{^&Z<;qhx+fFzutvV)p=XU{>!eP|N446htEN#3i`;6&*hvguVwc;_SgOI|E;q^_qgpZKkK_&uI;Z*x^?^7Bk#d(FBd;$TIuKIeFEd!z4~kT);+T0zgCZp!iUZeoxe)A2fMAd^R~;|JMD(iKV%)de0i94A7rQ$hJwx}rcak4b8cZI%2Dod1c#HIoBQ@XJT$m_-5f5vvUAOi-L=T^idyV|?^}aU8>2E4n9JIC?HuwycW21@uorf-?|bhlyThjJ{24NQaCsMQCU&a&>e_0D{aRta+g)DY&3<f^s(`(A+Sp)k|L6YN_G-IzJ<&)McblBss<uu%Jv;ZQ`&HI40$0czL7`*nm@Yu^UUH%a1HE-~+Lk%pSFv{iKGSOZOmCuj`M&e<WZWt1#%-H7%D=1npQ)f~BG+y)!`j-)n#<zAizmO!TG=wA-nN88*<i<hBeqXpgQctf9%OFUn~ghcWma9-w4JAGT@81(=f1ga88)xe)|T7ZmqPgZ98`DDuhqTf^~SC_^K%t+{a)DNoI`uR*M|@CD(m`V?y0-xrcx}Hj@GcXWyz||r2f>0uMgGk^|(rQZVy|uZ%Gj%iYZwn%m)IB<#wmMLRErLFstQ?mQoujKYCme2mjRhx-$E6$dv{PV-ntNb^dMc>-fRub<1hKGK24{uFT)B{II*ZH(mc2y5<PMLH-SQ*T;@2v-H<r$Di+cxbKuKXibu>xgBft$MkpcyZ=uITl65Jhp$fym#uZlZQtFs?S1du1J~Gun`rnm>>O*xyhw?|yYQklVp4+5^zV#<zd^CO8z@WP!PRcq*n8<a)`nB(%J|3(2N+Dio$<>t!ymG)<!<SizN)cpXYrBRxY_o`=3(*CjF;I(?d2YGmG@K9+P9Fg^UN0M%C&wZY;K~N7IZ9CbyqV}e_pPPnl^ct6on>;8OjTehzZ)lM^2C{#wA&vj>M9r5D`7ui3*DYTe291Vq6~9D->gtaY+x1Oj;})xHh%4{?|6lZQ3kuAh)ZLD3RXv?tUM9%e0~Es)bTnx(oZ;<7VZDTagRC_l`|4Ij*2Ia0A7{mENyV9$b6q(5bULOS4c=++;JYa%7#?2hG*Hyq<42)YtI&HTZkKC%k~&`uMRcFIyJ=zl-#B>mEf}-`x(@3XFTMDZlFKf^AuqZB3gU6S3mAd53jk^V0{1h6Z(Ig%5sPnAz7sVQWK!7z~dIkBqD(*|;bWyRqfUlv=)2dfgpwY+%F<3yZ`^1*D8tODRT|^-{T=<-YcKOk1TA_3`l<NklR-LJBcE*;QnYQ6^C$RzxX*OB529Tjvz&J6+onMS^3yL?(SU8A<|fs})1oB}Rz|Hi5%&>-w>(sc$QXTWcGwZ>!s7piKWU#w?Vr?`eEClH1c?Z*HUSzXwWZ#&L-xuqcjZ0cN3zLO9XmU=c+v(xL_3z3g|PckHiqYpy=CKYVuk99d?qkT%!e^~?le|I0P!hh1jJ-B>|Ev^o(EhvN|m?$#P~c1b?)I|pXUR(2tiG~9muEy;cE;Mv|oM?>PYf#m<4B@u9At2qi=Rsux>85{jhfemT7Y$$SKT_P$dGEspsSey+GjEjQ~W-;L)Isj!V1sWX<hlK~lf<lAIEYRtM-Yd}mS)4jc#aXzuE6u%o+zsxj+YqyB_s$dw#gY!(4*q+?H$1FF9SR1lRJ15MQA$V!rJ_r`tO?8m0z_5_1Cml_0+SLKjYji;0306<sp3H7%9d?OB9crASs}r~EO;znB9$OxV}d5LBnenb<;sXvC@@G-LSrh5B3pSL$}>^l)M|!LBcYCAb+7XWm6=fsdUsU(vW3Olu-yMJH?aLG<+|fC>Exp;ZxANbh-)PViHHS6qKYWAB+Y;<X_b<QQmm*xG^~PETykPL5h|`ql3=`ixR1zIAF-n<YP=BPvR252Un@we)Io(tV*m>-qdL4Io!etOb-S)WndNC?vJ_}N2?He2OLa_-^CF>H%A-nFx3=?R@ng;%%63wPuy#z`Jb83OcA46z3r0jwj~RQDkf<dst=3<FCXnRb5vvUhDMn-*2*Q2jNXUwnD;tCg!Y4UC9GHw0IWpA*#rg1hXQ<YA8|t&EBWPN(MH3oorz&1PD2i$w`T_9~sYe8l=t6m9^I)Ecii!$p`#p2YmYMr+ItN|9_dP+yr?cLA%r(Z|*=(8ZYPP@18Bs1thLjQ<ewB_18VvXYq=1m_plL{ocDlmmoV>599StN(WF#$=AkmU45hSq5?RGUfm0Fk7Or6qyGI(R+;uDP~dSqn8!Dm-#g2E$pE}fKAqJA|ir`7YUQ-1ytRX}yG?nL=c)Kg_Rc}yMDW7XFRT0zGuSRT}B(1r>rNHPh%F-n#UMFUCFK#CilP!VpGieM5HB*ZAxi47EJP>Fzn$ECsJfLA9NV=Sf4#Jl8HO_^yqGf`D7Y8gH<nNE7JGlklj%u-EvkoX)aXBGiH5NIuT2vAfl1_DJ&t#<~<7#Q@W&_Zp{+Q8e!2D0tOY~BUjMT$MsLeZJ<FGh_RHI#eh#cC_V=qbYTN3H24X^Ni-984=Gs@X=b+AG7lNK|#%<y1%%ha)o*<3+Tn&$Ur;KFcXr5U6Q&%ZQnN4}wWlgl$BM36t3gwIoDLf+Runz=FY~!C>)JO(|U}U^lP+Hl<c>li=KGD`|3$rRJ4TDih!=jz*0KqK0I%QHo*7Ops)}xRNL+Fe>}jw|RS=RT>lpMNLc)FBYkx!TDrhOlYcfMn&S{<ch3RAemPT;cPEAY^Iu9rK`THZLvb%ca7=>`MK`9f97Z1&FwYb{nmf)VSm1Vj9d5dzO}wCyPI&iG57X4=S<#oY+8~94h$ZcL^xqLMVrCSmu!`leY3S&{@Qu7++SU14gObH(`Q?Ov?uG^apjo8tj?u<#5clZ+E!1+oze};pAMEL;iB_^VTHI9cR_qxUO`yFB}vq-&a4F?+e#6~e*Hd8$jiM4F{)OJ3=q<TZ(4DhGDr*E4zjA7!73wd=lbl@Nya&oh-6&SgSec6CsEF+F2E+~!a~MLA}+0@PR5YNK*_dL1Tk4sq@dy_o$W`ZT#casOJYa{QALrCRxLjsjEt!e5gFEkfT*g;s-&D`{47)p#IS%u!V{4gg$Vby+4*DB0^0&`R&uaU>cA48S*4w6IUPt_RjuM`q?}FG$49g{ex<MQe5jX*hzc&EgyfYm2?K6mM4l6F_5&RZN_*LoCy_1`p#w0WfdC$`fP6p#AQEXn0|WqJwIUg7t%{<S)Vb;=5p#)_hFt~<gUrYmc4I`MGV23^H3p}eA&3qTON=NOOUwuoCz|XRJCSKs9#4x6Kp8_AL~K_Hp}`|+4rH_v1Io?k5<i#?)$!4>o&tgmCO4PNL<$jc6A?A3VG0p(t)(Q_m@KWN7B$`*GgPk0YP}1NF?b}-k5``R*>Ym<2UBWcL5Nj{w9x7F_EH#31=?nmB(V|ddqcO(tJ|&KxFa(bDL!_koECK<S)5wZ0>_<Jv#_YvAj1b!U^$df>hbnJFI>t&?)ag<Ow-jr=SyRUs%y=huDQ0b-(Ls!YHHhFj`2f+stX_fblRvsX7`#(WsEUSCQtRLs3^xglaCJuu-B_kqWk2S)K>3gvR12J1r%iXL?ZPIpXx)c*5#&8)q3j4irvT7moZFBA)74L>B8hHojmenRgJT;g4L6T>f}0;CQ2htfyIPp0!2b8x){A*!Nrn7AuRIYU`%Kt&P6slL1V&#w{I&5U^l=KHS&p(1LaVT%_qvuX0vHbf~Fp<<RK#=0wY5Q<0Dbzk}jIHGz1drfQZ04IwBe!Ad!_D7fqyMVzpelIx%AdYOC(Yrif#Ss;Ko^^IR5qSDj<AK@H)llBkGgMTT|BxOORtVLg|~CbqR~U9*dIkxRo2!LbaUPo~tF99y>im`C(bifR!kvO^K~F<tn?NGA%pezxi|;$@m^m1%Tfpn;{2AtT5|QizCjTIOoP^la61@4$i(0YYL(NXBVN5=mn~Bc-ugO}&Y7jSMR;y-3jnPJDQ9p>R6zB3%+#m<5H17=eJ383~fjO&&SGP(b5lVr4?G#7?%XDk`GXWm}*kTyMG7%F3I+{fhdRxTMCyBIA>xkq|Mmia??q*k*O6>`V)t#|Q}*L_2G+ba#3`QB5-`s^wJ0&xB^8cB-h<DywQCkm5#N(j-ZwgoLq(O#~&|WMoZJuBOix8p9<{z~m)bQX|o(7DdpKXdJeQ8wp(#s>)&~Rv}GE6p2E~X)OYZ5edzeAdoV6E}e^bF_9rPUBFD_CALc{1`}lrpu+%0G3^o+lP#lOvRxt})rpBz<z#FTEh1{9EeJ(g3}F`1W@-~`6K$kWB*{=pEEE_8q?VWX38fT@76BLxW_8pW6}xuq-Q%7X)W;rA7Zmfdf71u`P$42DM{}VW8Wk}@C`1yiK*7Pr1w>lQVgj0)W6H8G^K^JZmDV>=t&>hjDTxKiaA%qzGpVY1WI(K<lGLMG7L<BO&10D>RavyHEEt+v@aT9fjR`SsY%qu+DG{>B<$yv&6ymU0_XiFZh!)G^qVaLphld9^8WzC<kxpmrb8$&%5RtzbiUkcOhAbiol&iJBU8dTqHir4}p~-YuJa-LvglH_9#}2lnP6HuleNOk?zV`d?*H(sZSKIb~OX%8o+q;LX{J*OY>T}x~s%!JBa}V2Vm+!icANqgeUglNq|9`EYFH~Ll_`fZ~b^ff)wTI0gy8in%=W^NYKJIo7zkeUY)(^JF+q|#ownJ|(UAtxeUwx4E`TwE&<>$}!J$Lhlt-qf(FYB^yd$754z6;+i^Db0YWp=pA-_N-l_w(!euI~SXz3#ouJ!kcH&258@8#{b%{C;!WKJPoH-0(r@{mYMi*`KzuH-zoa`_`XVRdrvN`N95OU-tdx{5j4L`<u`R!T3a!sP~(_J=G|egk8UGZSSpXj6k%i6k=4su*Jb-CwJln=l{*^x6{_IW05d;@LY5zXa-QRVR6t@6o?|MKub4hL;e_}Tp)-E3@RPT(v3|NTO87*VwpBXh-a=bf`-O{1spK2fPn^zh4R26EQlyiEe;P3&Nb*T6DBkwELa>_{H=MEATq3Frkwq>T6+jFlA;3w(2)cnmt>oMbI$fnAy9y82?YA92m{2r%qmt?tWNTJ7#LJii_(T?wHQ5_Zmgp%OoP}`0!4$<h(8wwgIVp+kt*|gw7laWT9Qx3SGH^QMD0bQUKdsjX|5oFD529VlAT|f>QyJJ3z?^tCq3~Zg)-)v{t{b<f%Ifzdv`9B3Q!$$>)mt9@|fblt5SExp~2<a$Bez<Td6L!TSwFm=NLC-uRZpCx~=yk1g8%#C=Fh2OtEVy^Tz&f-7*LrzkQCOF5U0#bl#Q*i)GhWuiQ!Hvcbx`Z+PvVvXlztox{i6?%K+~Q|?uvI5bn`ZdhMc$u0s65CLzLh6fs;Fc6U}r*m?p5T-W2v&{r4=VtEddXHjxm8UF{o9Vl?H8m#8n~g*{2P>@mT0;hTbMu`(#;U5!J@v;{nQpVyP>z3<@q7IWC>NyZoJf=12;$gTU)Iau!b-!YTj${5sc$js#Y;K2?<nwTq=<BjY|W&sU}+?&qlL1zG_11R_szBGN~%M(&9zM5GAG0o|95Vo=<8SMb`PzaJFHl?|07p<fU6Zsg&!mY8{7iFp#sub%l|jsvUc|RWh;9~p}<N5d~a}m+|FU9lR=Tu$<(|>p-SFCNjB$m-R%5iCUh%dqGRsd%};;#K?`Jk&Z%RrA8YSiGPCwN2Kl#g|D371vx2C!)=5&E0gwQI2D3l_92}I1L?Vem9*0>N*at-7iIU1rgoP1;ESe%=h8c+nGJrrpKwvO{001DtmC;LMEv-fnc*g{R11kuW(?B6W4Gx({UMq;wH)OH)t_Nj(`-U6~g(2#X6*KP&2|#YZjg;SdLzF<x{l97Vw546XVOJa`ZdwUT2n3e0$rxVku=EXGG|7Pws(@vsCX#~49JoZ3WRstv{B&(ZZaxjrlu!iJY4Ky9$rOl{RF^9iZheV)E3P};NLlAM-p0RC`_L^6y(pdqbzeNv-~Vd)=6g&A6r&l3#ZS<jic5jmyyEk{wozy<ulrZMz0_6jg-xnR)kh*EP5Sl|yhG77vF<y*ZgH=xBo#D5>$ov%jdNIGM$w0}_fKPFew#w1qpLoEvafmRgXr>O8?hh*GD~AZXh>wmo8WW6ED@+zsm3^F^pLMW*S{U8o(xEC=Rh1|FeHN%C#z9m57S}I1wwD;QsWURW3(*i<5F#Sl0Q|E&of}kb20S3n>(8`nygOpp>qB=0V>sR?lfKz%{P{V!ZTtWrxQG+yl^>b<f-4-AhV=qo8VRZN|0(E7~_OEE32kiS>6KrSF&}+`FegpJNfH1b@evCJuOLFiUr^k+x(KD!aeG#w8OX>g+6D8$pP(OCD>c?DgdOsS)Qx;j{zfY2t!}(uRkOmb57c|vaX@)g-sVzgDCL1i1L^a0-Zx13(wuIt&UY`Hn@=)yYEM9CnBfm7Z}ji7>niT%7_%i6QW*l>W-Dw+kMqA<+4a77+Pizut<Cx>G~{FIoAL+pcClouNYan=*3)lK_<^6g%Dz_P<o9hAx7uB2koIsE%}`x53%7{JW_9&4onFfu1rzz%ivte51x8*019)?g>M!t@e7?%L@*;JkZBemzovQuGD?ZcJOm4#$Pm`q3`fI#jbRU{QCT-$pA7-7;=G&m94{rHItWJ#302lh5Ib}W3i=Xsy9U@le?$Oz$uJXB(feIGN|}%H*TNa9A1;L4zg{l!|49}mSh}0LLG@yQqXB^@(i)&CsVC+Kfbo~XHe=XKf`CjY>Ygo?1!nQ~p(5z*0y4w@h{{5FY4067&_Udh8jcpa1{!WWtiQZi14Rzdud`iuq3*YmQx?<t?2B!TNPHTIR8wJ=0nyAi;y2_!e#zmog1YCnSpX__QnU)(wrHre8^YlE?O}BIabajTdK^6@I1+x>#H5(dC;C5ms2O$Su2kw_iD3m=uooVf;IJbx!*Azl+$D5R-X`jRgm+*RBdECY_9mcav>F9r&t<-)X1!`&Mp2vzY?N|}gGBV?0#I1f9dc0gRgzm0K^#@*OiD<VCY8o)omWFXTL_k&l$|U^j~=_E&|nDo`4IO>w#ahs2-W%7F(bdIK&xC4Dh`WwVx%WnpEgT{0e`AdxByJCWwrUf#p$XCtj!wb0c*Qk&8eqLbVs*9YUCq4D!2jko?IX5U5sb?K#wp!3TE}H*)rM7X5G}Ly#cPecac$<vZE+tWY;=xL`R#lB-3QDY2^^rC4jWufV3S~vkm;l@Y>r1G=kV=2uAO967M||O9A*ru(o$a$^jIWl}~YvM5XMK7{g+YPc1ngo5Q2^JRPJeS_q*ccm@p=%ta~2>S$g}pq`g?iiWhBHDp=H>z0n>>$c6|kR#Y5yQrclpyy^U`bXi`i*lJ~eNx*L;Cfi@30o=O6}xemNhUySWh_4KxswMw+X6lSgAR|{$WX;yBPbBS&Y}1cQTWCWK8pg)UY>5`cQ)T&D&Xl%1(R4m27((Gy$Uk!=!eXtE$U!Gs|iAL@`55cK|gF}#ajm4mmg!<{tE4oN2sOaw`r*ZlVO;_5A_n25(J~_ZyFesX(u5$X`@N^uK<nnZEOhcWsb7}V);1Devu(eJX=ulEd}7?H(7`e&WaP_B_#ySnZJ|u(N10}$|F1vDd>vZ<7>dESXzDZ22qql11HonnY2(y8$Hx}(`akBRu>qN`B*xG9M5Fj8jy#VfY|nDEu1Se&Cj`8X8!X8|5@Bb8Bk{&Gt3ke`5DwAU>JKVCzSXZhyB|^mIbW2I!bYsQt(XpL1;990f(p%g9}%?1M7D;W(E$jP$BAVJR(j^pb{L|O|XxwY?%2bKk=574Cbr&%Oe>lSUF|cfRQqy|D}}!JmlYiOG7Nd19T$?r_dp$N_>JtjDNH=VuwNg$@e^?@Oe`3WYtk$@*+tvx69F&CJ9x&rxfgXLH!D5)a@se_ghR&0TC35GTb~q<D}3)8bI$V07crND437rFWztfxZ&#ODLhmc+C9ewMcIp<pgPc9mLxykquD@sj3nS>bhNF2lAtL7pu1gj$~7CK$XV9^-slkhwh=pJp6d*xD7ca~b#+}FsXwb@B*B&-RGr}XSxZ0DOEq$W6DNoXHqK3oAET_8AK)qv#RXhgjizz{JOmPe4GZ~6k|R*9_g97xpBa{vGx-{*z{XF0n(<ErfxwRmTxxLt<p^?BE_%bc{256aM9UCMA4&`^XJNF+LF~;?StVGc!=#|O5bnTMO%Pf5_NN#}aNPhqLA(D}tzyBJ(Gew1@kgv5k^w&}>F?0u@w&@-nVSEGLi0{f>ZYuk*ld1A)DQ%wk01{WBXc5cDu27Vst@%G3#bD8wiyg=Ai@%n&@X}%lN(vj1FbfX4a3x{oK$fFfL-|lYiUe%aw&0pj`BkcdPfED3i~yI#-WL%M*R(K6bS<~$h9};l=8pxBx`eERV8neTDDJ4m~b41P=ui1-~uJiT5a->IEoIA0Qh2ZjQ~L#kc-crIZ?UH4aEqa25-fUoQQrurv^jB2t&O(rw)thX6jcTQS8E@;|z_sl-6FF4!Fs_MdS5LAY+63&+dWV)ePpB{1jS3R{X7e1Gsl+7rm8<#;KO65LsHPZ0V5CGiVLm;4#2u!`SK}0EJOp1xXNv5hoO=uB;ek;pz)UV6In$F~X0wAP9jB+(Ie4(kY;$v9nh;u@*qJ^c7Enz*CtCpLrCSJ8RUTAO`#8;SHh(<$8>VF^(@JX=9<tGR~|r3Nw|Vfg0ljBo?D>8rUl2paZKQ!DniCa+0Aj$V_)L;f~;U&7;~iShO=P!@UrqIh$`3KhLrK*v_JMfRv6WxOc~b$r$eYD_4n!_W6XXf)|LOM#6k-J-hd^ou6THUDLt#?<5>vMR`Z?zJ}L8^l=uDg7zp|jy#lG_DF>sEoA(SAfaEP>1T8JS-;5B{J2t~1@AT4xJ{D`rvKG+d$#;NsH6^9d2;@*tU;`(<`>6N7Y}UM0XU53I#Mu~gQ2<@Qg9w!tbAh?n^pL6_V0mK=X}RMqT$p=G!<2=>Pjs`CenAPPX=75RU~Vs%>hrFVCm)j7PL)%!BY%EJ3(*W8JZ3~72=TxS??qpN#5M+Q}EHI95H3v;IfBG-Rr!&G{yPYtB&(s2TfX)iNd>|KoiE4@Rq9w_=Lo|+@}GSo>k}q3p|0|sn&ei1q`LheExOVv{ff$?}-7V_X1mrdO&ZMo<k1w!=J4hxz110Rz!}H^R$8&0G8wnQPOvZh5~GN@hCH$Y}qH2vgK+Bb}@d$EFO1)GeW-gV<Cn$01)BH(k1IGUH6@Z2pt>Iintd#DGCedm2%{toJ2|NC87y9qp=fYhzU0X8lO1KPjLoD42nafc>0%M8FG?eOT#i#4ziL~ojOFr(>@6Hk7$&(n_&nU8eJM3xJC2H80ZrBW;$aJ=D5C$MU`HpYz1sO`Q8z-)t6y5fO${}-=5mhfe73Bvg@UeEdmBr(5WS8tYU+j92n9xspgkX%B`7H-z9fJ-x`t_zb$wtRwqrb;0f*iNYz(Il;&5wt6w+CM7PtI+X~7fSWEF6+M@7ZbKHZKJg9zz17IMBF(FGb&js_l(HRs{vDJdp7WMhiLJX<m?JKQSrh$vO0V%e?u5QPTU>4p+Ea=z;;4Dr8kx46gE~FqS`k#ELy#~9%WZBpW^(*$BlRo)(ye;YbW71Dklma3)YS<4Yx-WtadBO}Up5eftqzxlONvgQ(AucJ}JzA8-5Yxl#wE<L2m5ea%L9ksMNwPT$RMSd+$)IbYt!0sY9*T9eR924Jm_YI{iRMLiwrum1XHnzb416S~Z*<CQrVfMMiN^!*Xzo^0beeWy=;#kEMLLe&y2<saFt<bGkBB(dFf@K|Gr0p4bcjH_=VuP+p*G!YyPd#q8M%y-o~Z4n_<qkHEKnn-x}s`$PUOMb?V;JyGM)&#_I#05dmmmtvG+eJghPbhn8=MlQ1wuM@D2d-o+NyC?WpZL-djH@(Ltf`<7_BMf4`B!VmL{w6Otemy-uVIl#IZ>76R-*V_Du&n|Iv|!^wmXXTh%VOWc4B(KZR4L|vrvsw=+luth$|Wo<7>h{YMTMsLG8y0un`ans%D-iqo55$K2JVmzj(;iFp+jAhjI6zJ{p2Up$e;M$5+<`0JH-^DHZ(LiB%eler1QfS@l^yvqiXx&KC5%rvht8jvi15^}1hH_E@?2wtlQW8Ikdj5>0PdW-GG=mDMfdH<OC`MJ7XXpw$Hjbg%w*Zqto-pT5o&NRWULGrF?r2XF4~;ARWDQ^r6yFF|7Wsk#3>4Rf><v60J-nN&b$2l95hz$n9~<=Tn<pwO@hB)XpS7HWE4_d%Bd;Jzw6t|&;IaYf!K@Z?a0Z{VN5)!2C<KJ=4v4E3N*Sx|<Cnac;&v(sY^$K`IpMCJ7`<n4_OIv1o4B(WY~8Y!k#%#B$5KrNIB$wrs#qC4obDn8@X|02b$v<W0VKM=enRd(aL^cfWE?@lU*nRK^_~+tD-Kto5=O>Sv~e|m&s<y;tstuR$t^5IRZmvZaq*}bsia;bTYmE1th9^`02n+Ra<;2!UDjJrz@^?6rCPRYqLc3x01TZ}MxN5iuyZIDntQYf8oBjYfusF-a2%2*&H~5wd!a?a8ILyoKaGH)x~3>{BFc0EOI&_2<c~qmK(44Q>*Y0_RN%9Rg8q~-{IiMW&z5N0EsdlBt(GXxpxF3R^vdvl!dzB$7<LUNjyD68&Bb#m?~=8BECbqZMRMEZq|SY|tcnkkrT$efaHd1DW@Ey$ve!`i)DaZ?Z*}|v^a71jh_I8xeN<J@9G@5jp>|_*alX~AI4!Q5EC2!fcZe_G+hG0+xeEj2-tB8H2wM+nvHE&wxk3a)<7a{o1{t)R^pk|5&TKGnPU3d!Gd16PRJ8phSH2X#qRbVIL`l?vOl*LZj$0}0CcuHn`F2*ZqzAGwcbA?d5bY6x_}pp#E@(~Ie3L9*^?}&-Rv{xm#NrH~{;J6aJOgNlEoXd`5k6$!NHm9tv)duKaqpBsopB4OZv=O~*W#;+6Kakjs8u%lYDz2f*N8@L^Z*<IREuW$({l169MH^@na&JkY&LnIyqK2-l&Rj$<0mnx%|D)F4kVq;d$!%%-m~y~&<ZlQ1yYmGKr0IvY$Bxygai3eRtWz-8R!ItI&+UcIds$Zgu1LgRSJfF_z_mq0ro*RW#5x`+brR`DKEcGKs{jS_PKXEy}<VAKf!0IO$Yw1-=1<Jrl#RMbIYg?TMtL@NX3^2+u7WAD+Ym9aHM7{CbZJt7Bn*>s%@R2jY|+O+OpO#pQcgBfqxyCuapiS&w^%YA`rrdq85RGRo87PBgq>j0uz+!mPt~}YKKCNjb%<S1D;bboF5FeAt@aiP7@5$G0s$v7vT7-mD7ET+AWb3-k)5+oU&Mik%)DkJ_i=Qua!}exInA)h#oN6%Au#$(Nw?=@gS7esL`@o@)UFn4u{qJ6L7H3X)+Mz1g>zdY;`{xQj7k(iPxeP`Zm|Vg1M{*K-Y(lJ9S%K0P@zxdzqf{@Xsl_U&f*@-Mw_b;CQWqr<zQaRX&tW=!@+9{_rrnO0`VMAgIdR)@_Xi9bq?B57Uhv3-a$Q_;PQwdT++hT?{WU(cW7fYB}_c2X<dH01dZ189CiHaf?dPF=>JAaZW3UkO8dZzoU=7xO(9yD`svuc=Oa1TPZZObqMzg^v6G%5Kp5;WVFy5+#N`?O+nrqW)Y}VJU*(H#M%B9VvpzQS|xYS>B$-s3*&d3#&ypR?*Q;eyiLS5(uQTzr53_qyM@Z=h8-kxZ^X?_VH(Mr#gya&|LJ7lHQQ<Hew5sPa%|*y@nX`Nugew6Zum=rKAB?!p>@W{Xy;L|s!#{v{PGlDu68$J*&D#9Oca!*3n>Q$ZGa{%X7!DO@lEC676tA4nu~~CN;IU`_`1T8zC>7jn&23s>nFA~$%l#rmca&NL?&d{N^skF?#(HGtL%>TtISi8D9N!MhUb<{HBmUPWc)<#Ki0MbR~WcK;ZuK{1~|wDnA!bNWQn{8f1AF1q5|Z2ozY7+W4AB5<GEVi#;S2n-;AUNoLvzE(WgS>uv7|5aDkm}pZaEQE5lBwtu!1!yI^{L4eK=3XR_-U!8)sBQMszYQ|r#K#1pfXc_=5wQ}8>m-xAhH)0Py>1H>ev2ts>=R%NL@DAXsSsl?p<&K@Th5s3*x)3C2_cpO_ypBg3{Jg^&;de@phLBQ!bD)vW1w5UwJ<ojzOp&zUNZ(VrobvTmW-Yh~|I|`h&^X+5S3bgYVZYt>;*t@W8!~RmH(r`ttmoQ8TY2KB>%I9aFq~s+!IZ!||WH|Fh!GP=d(3hel=ffty?rh?I#yyQUSy%kCmL#m#sJDht!V0OYBm-)w{4XCqmzpKL2N}F$lSR&HEznh_r{pXfW`WDLtV9s~z&{B>QNb8Fc*dpLm+PU_+i3@ms|&G^=n(?W(ObO%16!D8C}=mzj}H-fI5|P#g0P1Wftg+cBP_p<0p!^)2E3td1M$lVM>>K3e(te1+`}F&>98^^ut=pg;jdEJ!>$ap9^L>q`2%@PfyT?8Vlu!Ds6ohDiwb^TWv4vL1#<Dy=XeawTMGe-_HoxUsFA%9g~q0fepifC2`oh*jLCMBpB#(r56Sd}vgQ~rUvcs5hkMvaw$j$mNc<%KGzk4nJv0%okVx5ytvg6u6OcDj$l|qTvnY$aH$F(HLd_>(x!3ai>EIikNKD%VznSMZ;N4Yl<zZH|pHPBo;GWKc8%P6q*qWZBI+jZ-#N4%QWC&OMgtftgiiNE5SPR>eGiGZGDnCOvL0!TRQlWzTCuJ8IjIqyZjK-O=jt)taoDP|11BTFV!2dP8%p;Iu<qYFqgDrmQD>Fb|Y(-Hduti6{jp8B{qQTFO^f$t%|2SB5!h7eP9jIXht}aobE83Cz#I|Vy0R~NmB+l1j-RSXuM2NA0n@B{)9USu%zCk;Swb)hDIdU^DkJiIN<cMUuhUKczEJ`E<gggsl=qm5DQd9zCv>Y)NpCB)~9gP*S^(%cF%Em@sA^ky?XFS#}jKzp!qdxLmT+_m`atQ;pzH?GkEsgjyC0wd}z;5ilZ`?qoE*>KrAW;}4M6^`z@>f^SeEd$2^HshMqLbQ9Z@hm+Oz4y2=xI?aVn~vD?E7m@Hv}hEh+aqGMTit8i`XxuGYovU0ktdz`xJzd;ll#7&V0(C{237TN2?YKj%$OYmXrK~{MtMuKf~~U)~|&vnnMD@dYnzmAAjpfoIsc2MSn<rn{2k0(Fug;RLd$G-l=IG;@hr(@PczAj@cmX*F@@Tc$F4KR8MzsCLdmTCTbgbB+|1$Y~{t^R4Ha0M`al4U}?aifDsv>7HX{#z=0?zFrk>;PTX-yYbc=@I;Y$aQE(`);Nn=<FVX}Up~ED)K4Y!?e?0V?f>J;#lSM@mjhwQX9#Oat&x!C(jJMk`BXaE-0GV<!o1z+88bsuG4O-FtF01TU_;*B7D*(3p{^iEB=wI9Y4n-oeU+0G)!e}1-*OlksI*8(4F7g@%#TvtXmTbynuQ--(3KgP+)}T#UoqeBvoz!wBZ8Q;AId&+P7Y5!>i9+*n?+vR)HIrqz%8oDq(;oJ+N3j8Rs+XbFcEt>i+Vkh;XH8N?psQO<jw-Qoz}?^Odz1^E4&_t~3XT0E)YX8k59kQK|1H_)<7dkA@48I@prB&i(78qsqIa$dFiYxuG}V9lu#zZ&AlO1Tnu67aS&*-AJ{uJr+U>Q_d|-NU307$S7fRjmbf8i+EiD!3nP)V?$AGRE-4c@9np63+g3$#x$<t0IC|>IO3jjcvd!1Ia^J@oF&EyouIQf7It-TA13)L<YrZuW^0GJ<1@v~8c*TKLJDk*yk?)jjCK!OM|eQ#BQ4=7*zsaNT<HvT}b;fOYY5PY8Mw@zYsx5T16`hqCC{m>Le$q}N;F0}r`>9yjr(dGx9@O`TeX09;|a5c=g7ZE5iaAsNqGI~$VVlf((hB`c~2s@7kkw6?j=6~>P-#EfSL%iRQ3c`N@Y(`o;6CaS~k9wgj$Oh3OzP;?qkL8ZHqgVE}X^5=|3s$>m@BDV5oe%pD6KJd+O{?*&-6YvWnhzLof`aS3_f;c~LG@Uyie9OBfB?t}%>VCl(Z2)gZ2&S~o`EER1GxllRr<8=s2zgbUOOF8Y)fw2bODJDbUUeh@at%}O$)Sv;C*!C&0n8DG5PP_5{~Oe!XRppb9|?N?XMz`uIc(yiq`N1bSp(-4K6Q-bE<}089h&8#hY;Hc7lJ7Rb<De=;Cef6(*g@pJ#yjVh(+G5%|^a(^;i}>GUh=+Y86lEYRKTEhrs8Q@a;&=Ys>??jb)}&v)-HU>cVo+bsvad>u#`e*iztHlB|SeHLyO9UYwTjcJ;nf2GBgbvMLdfN|jxrTqqiL=ZuhNq|K(%^HfM&Fn%7K>z(-1Bc4Eo`Aw7GR94girm=5{wmO3hEIx1(;C3=^NE_1Yl(nd30O_l<up8n6x34ox#0`01bNiEBv*IXvHw_xkl^|_+jxwJ@TW0vNFVCaQ79=p;qSM;-2$QD4FNKr;*_6bsF!$o&7zO-$=|WejbZFuCnbV25*qw2n?bblq~ZakOT2Uwh%ZrtsDJ`kxC^eSYB~Km^H$*xLxyC}RVW$w9C?=aD}MVWiB)dc6!$F}?$uYSn2i46KUO)-TiH|#5RBM-ImwhtoS9M#19(j>?U)j|bly3!#(@phF75O6r~^kpn-6;!gO35{5W-Ou>^cZAioiS~_A-s?4uYa-rPSdbMbG4uAy_GC<m?X%UqS^Qn5!^qa#*<iAmuM&cw$5$s)!}zPSOnS4T=0@qlux=Z!m8uZT()7bt0!=QNXx0#iJsor@wh41O%Ghj&NM;*0+(NUf~G{Z6$p`SIRTkEB5vL8a0!W7LV~mbvpOtrWn8idun4UVG{3YACNwnkac!U4FxiSj{o5Wv;H`<75?xK#R-s}{Je~<pwk>m@EtA|qi8`V&7T_v=G00~0Lj;3`Q*gNr=WoTPN1ob53ji+cK_J8c6Lg}+Vap~dV6%2oF%D3U32*ChWZ*I|4ltL<FyY=qpW(H2L{mUmC-&5go`eeJOWtCaNsbraO5JII%yOZ(=D2T=gr%M-vn;Mwl=R7;a%W`nSe4W1u97>(Qq_Nyl;tfvwSd$>%1{yVLOlko1*$mtwzz6Jk^0ij&-yz2NN(4-P|6YE)|&mirWGM`@dVGD7D;%=5QwXAw^6Pxug45Vr0f-%h>~EsqjH+(`s5(jYuflqt3MY=djklf+m9w6)8oWRl->rnsDTDwpzp5yd8$nozGyoh32w<t)?SUGKRr{raR*XvRdUfRK#H+&Q?f3gF8f>K_sNCepv-~vxK99UQ$D6B=bwec(BabwFXqBzRPZT$Vv;PEfh&$Ac)sSk|d@c%<Z_#81yN07sW#%v$D#Tb=kmcvw_pKWuzAD7Y5*NBDiIC<V{+{e9>`%Ex=eZF37wR5dpX=FXqO6zT5%&<Yo4OE!IF51ompGswOM!yjHL1PYUjR5UPHZQMs~yl!yD<MhMGPwyy2c6_U4ge`KG_7bes{zLEOy4;aBhw4=H-+z8aci&GCc%5dTZts*i7AXf}Iuj=u|Z6_vOd}T_HaF2j(o*n8I&2x{pfkW>xNKH;kG0Hz&l%F$}zD0vl;S{b5X{!0<+n~`9BY12t3Y}w(#A^WX>+r+B>_d&!NkS-n%e?U%vdG^xJE_(Z-QK$hN~}U>CS)cO++$;LoJsNGi+JyXnWU!0hE+OxY<sNuJRA(1M|L=-4^iefq+$_OCTkUWo`lW`kr8BYS)7g`>4&+8$Aqs-*n>27X_2~^OAm*I*X}^Jm|lEds8L5pJFLV7qb5<=EQ<n46DcfF*G6ft375H^;Jnd&{@Rc!cO)aCLdxYM@e=4%^i<p?F#Ao(7mi%Ae~3z5?Z=n)Lq;i1GFq!4$V~@y&?b1!;jOspUqT|Db{{i^c$tUd<>_!O*h;BfcSih0Fchb$F3DnY2Yv7YT7n?DI|nE6K<7wDX8G{Rym@ai^3#orIc%z(3#kR86oM5+we_;f!_9eILJSplFQfD==u5Vs0)#MB?94_1dD&*@5~~mXi~L+g&kLrau?Td6${xzV&b_jmm)TT;<v-PuDcqW{sMU;!PZb{b<1b4Atva4jFG8G;z6f-13jE4|eGa*ySH>VF7NhS)VN8IFE05~-X8kHcIv8R;^L)IXaq)z^sYGfd3wCNGdyyGY`(vw5Cqcy$ouH$%rI64LztXn_%?J^9Cwxb+Df$185^Lfa=}1gy$uKu8uSW=(#jqG*n3Mp)26pEHb7mYW|9!A_K$vH~zcWdT0-6$WS(ESL1Pq29FPrVPgq>D!UA#{c@d;@^NURU=PZDYnIp9Ap=7aE5;$|fBunxiC<@kDch;OPQj}o<=r`EvBNUU+AN}tb2^)paAD4(2{3`K=xi-fzM$Q38ndQ4{O_pSus$h&HQ-UQsXujC#E9Ez47!0>FpcsW)JHeFRA7{kM*2zt9uK3BKp5$EK=mXmD4e7eWseu1F&ykHg-6|I?{65{J7WE}cPn0|?a(<hGE0i|i;nH=%Xz;z#LZ|LOzh0u%Ni)z)1Ub9KiCtzFFxsxU4u8+(eHOqwE7S=h@avUWWOQvv{0;uIwk%F@S$k1kIor?JQ-YkhCMS52mJ6`b-k&d^`OeQB#skJRpdxAGdfn9@_-prYjq}0TsC2(pL(7B6nQ=<pJcQE!d&CiL6p{@L(x91YwY#-ZR^tNQs!tR#Z?X$~Fq>JmQ$wQD|q~W5(&`K><v!^*Gm0!f*3=*p0`UY-v&Tz^_N(S_gs!cQ6Z1-Jmzt7uV&?R3bT7NwX*l3k%=QKOw?0jYdVW{s?rIkU-f^Dp8Z{zq)!Pu#ij-_xUJDkQk{XlxVUVXso)-qCqga1eWxud4zh~H}D#W^%p91!#oz&I<jM7lqeFa(XsN2G1W=+Gn$4(Zaax*odT%RaHHF>u<ZoBvC0=dK=RK?L3)wMmSDP}iHSkV}kwL{hWK_uX9SG$ky91g($(5}SUr`OR1oMRt_1+mPm=>|aYnfne7oQQBQa$|lJ}FeR5(tL5MbYrsV-^Vq=xPXAQ{`FVYIjhIfAS=u6O_e6DA3FMkS&p#dzXD|tSKLpoT7=vcGT~3xrt5Xj&EE6acBydMSo$)xi=XcxXdS~CVpnByPi|f7fQB(bW);#Kl)_D|_Vq&VVOag9(?A+fkeru2(31p9bA&U-aWDz7>qhpL*nBoBhkdWkHRjB0>rozl9&jBAb2+DD_j5`@~crd*@)Wlq5@9V2ltOSX1#d;E1qMN>GSUVc?10|@E50b>!e<c6XN$1$0;@}3>XhCtkAO=7rHG6IAPscSi<7T>QJi&32%H#5g$gc|Etj`mpi;_C0>45RKxIN5u|85o33$Co%A&g4;I^9JAyM0zg&r@sI%V6=**K=^1d%B)7==9xBc(;QKs()fawX;Ccw#*qsh3AZ;Fd!KV!bJy{Owv=&3|-qp72bOX3}e%VSNe>m8x97Y#V0e5<)pO?npEeW^?;zQHmmoLzdQB<J}(thcX$PxRs_BtgumnJ4MZV9u`@4OM(L;Bl5IPM$8hTni#e3HF=iabZ?Hd@05M<34HDAg9!+_z%?gOh;!-$z0XoDsiqW>@ZIMI-hR>xWqW}@&!l6ol%bc`3Z%#t3Kuo6VNyKX^CK0i<UZ{FZ1c{P$b19RRWYM<a<wmDt`|T|5%AIrj+FEN(iKa*_14@IdtBNFEYsKYdptvWLXYebJb#`RJ38GQ<hW(+iQIt_pIgy7cXz=DcSZIt5s>>=4<ehPep=+`)=RBF`9D_yNOZAs&o%Hv0Xkr@4=WFAOw4M#;;Ea?WvGK{U*ya}rPsKi*P3}2n9mk*^3LsfujiXNEZsD~m2%>U4U+piEKZN<qt_ZG)VnY57HZyA<tQ(1=?Gg7k%%uH&{l)LIZ{-K;1Ly=#QTkfJ(-okMA2>sgFRk!HI5&l}VOzr5kme+BWA#o)wj5h^j`+KuGl8xR5V{qUp%|lIM=n8^U)3dxI`h*<+UH8Jg>*b7e(nP4g_!Z?9NG*$1m%q1Gf7IH!~fQc!O22h=|K4DVZ@~rQWvc{HP`0G^l|zJRSxj!csfUnVErWo(J^@<HASwO0N5mekr()gbjc4q%5BU*s`^*sBs2eYHtL!xY?9+d+cm%cy9=kK`}7$y9Dhi-6<VIhakI(g<57h@&L7eMSh35%^`!Ek1$p05Fn)XZ>{rO8M-4jQw`6ZlXNZOM;GNMk@%G@hdJNF*w!0V2jO1ao8jyV<i)oi|&~q)eoG-tN3){LOeE1-vu$J~=lhV>N)5#Js8cat1-pojuSl`F!{-ULHvC=VW-RXTpkYRM4Yr)_{A|`-?)(FNBBY1ZVD>id?g|bx28ol>6g)fIf&#+4{!%#2Iefe;7Hk5H*sB`O{G=)6fa)QaDd2HFzM0$Lr?ItGZrusX_!kq2wjTe9{G|>&ugayoCIC4_zwnLo!+!;<vzie?{;E2kS3D(LHh<tkkbIgt6H&h&V03^lk-7u3lz&}nJ)IYU)=K(@300lnM@dPTUjfoCqJUIQ<d3r7bh5R#U{aAowM8+__e8L8<#0VzPEC&vCEJtMnYjJ)mHYx>rSvrP7?hJwIYflj2+d>Gny$I@7310JMWa98d!xXZ)cT$Ar5-Ne^OCf2`5bZ|s@Z}I2+22h9pm$X8OPG$g@XWfx&A+kwFOB0F0Q1dNHkSvY2)4F@7C|*0)glx&%DSp0QSPM*OK8zxByK?f{T}{}^&hSqW37+4`f9_l_bq1d6A&rBv)jH(&?$OmIqy3d3KhnxtLF%YC4kpv&LKy%02|7ZA)(OFvlJk^al-TR<-kxTNmeX@Nnn<#d;G?}H9NbC$*{LCgs5or#s*pr+4b^eTgMgH=<XM}Wl$F11R6*A!oA<o6kXo^4I27PMQVpr=zic(aO7E@GBRrPGv;K(-KK=qsGgeG0gx3y@~r*5jrW2rJhoG_G@LBcP=kdcdb3isT@yv)3rdy*V}Ry+L0KY$1U%EkogxD~hQ0Fyka|`4TR2Q;KR1iWE(}XIh3v2aVPSAv90WXNc=q!dzo0YVr;F3Qm%D_Xm!2150#BKCeL%E)>K<Iy4zYr9uvy2IxbW2r!#|{#xOrvi8TMAlHOz?Z`}Cj+O`K%205GvO2R;IrjmVsH4KpdEmH(ldlt@*C0J5?nSIXO^^*iD%J#%{DfR+*t91gV1Xu&!&CLXuUdKera>-A0rLx_Q#^wI~H?bs|KW)A^5uQZmrmyu2Sd;l*g+D@jnh-eD#lWdqTbP9zm8L4$5>zWulz0i!<6>@lfBIjMa%^%BWx1n$q;P2;DJGjHPyL=3J2E<^Iwd&+MRQyQS)}AhR0r|wn9c#9JLLd`FG_xeng4si*&NXL&OPE*|o|SeMjCso(;){t~<|dI255hg)`E6*Y-kda{7`T|<5SAd_AFc_Grtyy~>vbOb<2Ub?;WlOvYyPFm>zqGcVh?HB(1<8d=aT^FNKD8FmdGWnfkpcjS;g+FqAO*x`-yoNdy0NoqXoftS|@S>_9?L)p|~JElg>GQ)O!GW{Kc}4KNEFSQ`&3s-TsnjzQ~0t&V@QO89gF@?JI*N89G786z6rm8uM|8Z|dD5PBkUK2}IG3Gq6K!XprT_=M|@@c_}?tsU%9r1cES!;)v6RGVs>N;)fbke9^fFu1JukNmu3rBg>32VU?`9yUt!5Hms|N=mgesyj2||5Y;M&;F1}vdo~~wuQFc2t3rryB@&P{IAWu6R^CUHOL-*3pqq*IJzsVHUD@S^iLFT4^R;*09kv1jn3qUT+;ksl91@&o-$LQQ;al_&g9O?5=G3B#P#EK93$&*SSUs?CuByO&D?VUvUgn`%tZSQXWSb3~&aFI&eC&MOrlY8oZF0Pp9oOq}8EXu6Tr1}Ex@m9|jYhTok39<n_$&t%vW|C5cs47$Zkl53H>zgkzvYeGu1dzl#gyCJYO8j=8JZ6*HnI4-b|xs|ms(dAEIR3H!LEGBI2WN<O6aQGs&=JPlFhUQ`jKQo0FKjkT9V+r&OsUZk+Pivxs-2KZ{|~#S+L)U`hvJ^Rg7a)SLL6gho6jS0>E>7eps_K?L6M%+BWe=0*gqN*=aBof`wVx_FqgCtBA>sK(eD+pKVq<m6R5PNuj0y>NDIjozpfiKT0`=utg^6fI$?9niP}0#Gb0&)216cW~0Azo59xut@H!>#a|2q9_(14i9`IDnxwQu)(gHPNo05ztP5NK;lDG6e(-|QLIMDmD$+|UA#A%3*iq$;#NlT(23Z}}_iV1&0S)(AwYO!)o!riMHk^@wD@N!)qK&6Aa1yB^3L%<x=hnQfrJ}&j;xAZmZ6P7c*|fw5R9+)4W|AOs@itoS&<4hgMoZkxw8b|`v`k3@7<hOv923Tl^IVsgCvaDXp<97yvmG96qNlFr0i(ri4?RjfgXH1SoUWR2dg{ZN^SA1y0c!4G`BDa44)#r{me_ebNr1(`-6~QbA^=mIg7*){8R@cn5YV2A2ca0i`F^b3l`W7vVooTaj1dIYS-$3fptlV|v&$&=sQ?7>mU=*uxY=xeFG!c2>Di$Qumhui$s-hIY&jGzD7;ohon&bdS^$Oy?)aTeJT(P-+pJK4;G+49I)x*15I8cZq|o|_C317=sQn+0W(XhwQvVLBDskM3E>Hse0Fi_WYcV7dhcWsH@e7Z<8>a7kctMUd%m!f!4H6!BAEq1*H_8sbrf^Db_U3fNbdFHG)e4EU+WqS}7HFve{Z1SaLgdhVO~1h?kL*y;Z0HZMKBrPgoL^5D{P$ey3BrNd1YD?+l0(R?Yw(ukD-Oe{*TQ_F&-4E9oR3g4M)BB!oa=|v(g75dI5r86tzw{pG3ybBcpcqyk#RtJV?yYrP@PNY^9(o1RJab<*E``Oe;>fg_?#Hr^Ku#KokBqwc=^e-8W15IuUU%DRR20$C~q@91AV^jPJ96&2eUZzvOBF!%di3rg|rL^1ajst^3lEkb%SV9*Z>?n0<h80lEaw8#<&A&58d^=G$Tdl&ZYf&NKzOavzRH#tf57MU1`C_SH&~DI+?O!L-!xymeuba2QV<4@gp+LhBh#F@$`8k7TMt9c!n_bH7+<e;$(0rOQbl&Iz$Ew&kYk>2km8Zd4PUFqb92KT>eRhN77379#n?UQDR~HDe^>50TB}t7U}(MUH>}<Pk2S4CZlv4kb;;>V{57zHA6e6t^_)L6z*ZsaV3WWp=jm~U!N<NBCIC4{+5>g$Z1dYC(1nHsX_r^Miml6R>{BJk_KJPL{b2mJef0Tg?}=A9sz1C9%Y@RGj)R*zrnXWj~O5VV<P{MB@k_@(3|j_N`e$9^jbfI(={2LHTi#m{AJ3b=o%J5y66vphQ1s)DHT2}#urPl4!sh%lS935`?@eXu0cJs5MRPNghLFyyg$vV2p;4|V_kK1!#Dp#aY#!-K_gcvAdd&u?*7^#JhOd+7HuZu9G{V!xWJLayWQ)N?u1Nu050OcQAcY!ooNc)QuMsYB_kT)7hcahAIo5|5`6bR2&xlFay95g9cx1Vg9D>rv)@wQaTN&Kv`>x-+o{vlL{9;C*>;axc=I~?eEE?Luqu+pVU5>m2HYl80eX;J^9L6UpqKm9v&~q{VP@D2A5gQV&rNSyFBl$Fu8JvA+wfz;h|8eRh&ntff0J9AbQ*!yg1fNCgy@<8AN3-9cCj$Ixz$Qi0+JA%$>Pw8zx3E@nReS{hKanav6VsXsR!Z0kDo>~@>L(+ie^bJFv&6OuH}`{Pxt|7-Z++IWaHH}(Wc}mU~8-*qiPxxC&M!i=yCvcgT>X=@~?RWl8~?D{8NP&z50lmm>%V$XCl<21~$O+B=9t=9Qn#r!tyo{9*wsB1hNfBZRDHT?GSeU@wNQlR{EeP$F7^&8<C;wdCCgU-`05f7}xt%kVgd!9H3r4EX=75fP&||M;$yq@DmPQSn|A@rlsDxP=>P!xp}?WGhVopO?o!K#8E4J1c91PcXKuV)RW|jEZMJhdXjjihmV*rcKOmHmo@>9Fg_)I<%jtT)u#9kS=J0vItry!oUa)A?2Qtidtn+H@L{T6xC^Uv3B6%OWVpu-fNl4r*KbiRO>Ewk-t9u~ImPT@aK_STwAQ7~FS1=m{+c(6x!M|xr&@Cq$%rDU(}PkA&9{dHj!~9?@A4^ai>x{=bR0Fye-!Mwl82^~vcUTYwGn{g3PA*@GFE9)o%87-MMZt+lg=#q`b5Dhk44uDt2$ejMt($m0;7Hl#+xP3)B#{de6|~svB?ll2MzBw{H#z@@+UqXSiP~}5&IOlSoQ-xAA)m0#wkKuv{{%!iBUJPql_qtmK>A`R=U7-KV{ZOeL@rm2=>ie8$)9dhJcDhu`{(oegHfsIQ2ueLLV?JuVHGv3~ZA_G5u!ZC|R)ld-TtS1l#dRisF)pE;u;_HvA%ZZ}I3KNEp~F;ITL;XX#A<=`|s~xo|QJQt!IwKO7N1D%49Q_JsxNu%Ub@Q$I-h!r&Uc=%D_Jp%99Og4I(=mnsjj&50{R$bnvWQ_yjImwMo5fz5(%h;gdi2Du7BHLR7GL^}3xaeqlP-qiW>KODXW*q#wYn1##2;XhtCg@+zP5F*w#?5Yn$rwW3--%h^%{0qsD#(Z!h8r0}9%HH>`iHeI#Xb?SUL_u}4)4cHu{Vo5U>ztNz#U6KT%`KY_04A=M?F-&6Th%!^PuviN&2@j@Re5i)a%LobBD~CqSjbS_pwX?FQP@UmOhKJ*W^fm$Qa7pS=n7vChgtO^D@o8HRa>4LiN{y4IHW**I9C$Nes%=0bpu&#)Dv-x3h`7mbrCZemswKl0&-Y$T{O3B)i0ZA-y<)Be4d6-cA_{cYrI|)EH|GA(zDlI?xbESm}TxO({lacWGLuAvm>-<wmiteG~>U7N>roksQ{3N+!5K&t`g6N&b#A)$JD)luCQ3Sj94O|@Y*avXA@@L*wMv%MLHEisZyq2#mccA$hA>OU+M!ZV6GnZ;uX$`D9(dr%-;IGXdp8t*n<kR4u5W7zffqI`ub@7shA45EovVP*^K|CLKTv*6ZDDnfW?4*ed7>4{M>KD5`;r*!(dz2k}cmYzrl^1SeTuM0I1GHkgaPS(V#S1jkp~*T0-JGnx*8oQf0_Y2Wg%o?=Ju8U!-^R@-t%p=fNfdGH7hqrlyWfAz1qt;>&r{^pARbOd<v1a1j4kPXG#BGwyGvF_^z#+z-m_1-^>`B&HN^QQ(W(xV)mG9XIeSUo-)rI$y!&fj?KVcT^^BMbQ<SZhD#R%k_fnGpP{E7gA+WFyY}=LBNA80te7o0N;@;HPfRryEB;P<w$Hntu?|AmT()xV5wyP@?eTK?41vlk(wM_peX9mK~T@c0Bbd(D3FUd!gN)I?4p654T+kpS7thD^)q#Ys%j4LnL_O5zHqHCq$rjVp5xjUQ%t7eD#<a>J!FC9x>;cA#+*qpL2pgGS?z_grg9ih9YE$lm};oa>MoLQbXGdoPp1-4z?n>TahVHGapxTm)iG$RfrjAi=$(}%+&dtaSCZu+`oa7@J6hml!V0Nb<F^K9dL<n*+D(isLTr%D_78wd9mM88=6lJxR$+SjM1qco9U+ZbLxNL;(7q^4yUWWP4w*~h5UP*w8ZY%P?u8p*Pr`~D@`391_O7%;N#`k;*d0wQPq^3=3=(dLjiX{NED97o3lPeLftuZ3h=(4qfOE<AUP65)I3+j4CAezNc1X{}k}eKu`Yh?b8(8!X(`51Arq{ZEW|*oWV0v!V8uY<4lBlOKjnQHhQF@IFmEp_pw830rq+3k}bYFg)=d!U!0SCG})|k~Yk3o1mqH)d;wUTq>za|9gKmuW;ne|q44;X`uh+s!^f3anR9LyAJ5}X)J6q(HUqHq@thbI548?-S%H}kzQspSfA!m0_vq^BokG7TvKcZCNjI_wD(jR+lEG2y1-awRI`3&E?kc9)%^2!P5*OX5@T*<|(n`7DLr(575j)Fu_xHJeD3-}k_(Y!up|jQYmsl0uKRY+c6Oxxg|F!nfX<!km6$rrR5i=7cwgD3d(~my&a|qH+m<a^oH>+<u6fqb$a`%D}+|FJa_7pk5oh)n>_KNKI%qwn3X6V(!EIFZ05UYovj(E`R}Tk72^_whA@_`Jew8iH7$yp|e|<Ad>BwI`uirnhy{|jQNtS*qBjyJ5BLAr3Eq_#d!AuJn{-na`S9}R)kEIm(#<8fbGy_XbNFjrP&Ny9Jwig*XXJGfCs}(@4#-3Kss2yAysz)!hbh^^r4WBn(4M7q7nHa&E*sy4;K&-XKM*`83P0nSyXFFn1^WWr&yxKRrVP~Bn^lB3&N#NWZqW%Bf_JX6=&2yf2OLlwT4?1;U)C8mg;E@^FPmL*og4)#aTZw@yWfry~W)};gs4*)@QOuDe9{QMFdeSm&3f|sfL&a63+>JK-F0%%-C!=eDIz%_aXibFjN(@ApHgvhOfm_ZvcS9I&E+fF!1s;osN=wKkbiEIRoK?i#Cr7<-f-nCvRsKLMGn?ZiqoR-4#Re-~8e;9m`atu`$Un0>Y&8bsd|EAT|2QVG=l%GcwYJ@(D`WU|7C+Hf0K66oTaR7XqKn&{3S?p88@;n%Eb>VQY<Xj6Wy{n-3?KG@RyOAIkL7B=)T~Q)kn_En&41K>6V46ET6Js`LAe&?6W-RGu4i((d<Tb+Lw)C5k#wR<+=?<B8*e&L|3k){B(BwC6vX`a8knw-vJ~i6Yw{%$r_V+ppEG5={w~8@V_$O3gIShnR{W1RSgkE>Xs4n<zoGygO&9`Y{98KDEPb=wz)yN}joTHrZLb(<}C)BQ}K~vgIu54h2wbfy8eUO*NNB1OF8assk|}J<1XOj19s!20#iNXQIEmk>>k^#_Stm?Yr(O>@jVWdlDk)ljl=heU3|#V;PRex;kS!{CHQTk`2Ft*G|wKC!9JRva6sSZB6BT`7W&6ny7k!_wzu0tHxAxm%((0zRr}GAmAOczdZOj6U5IgfY5eGP^Kjg1|?78zir<nqFSV~Nf})56dP3#`S&8_nN&$gkk~6+yF>c8J*vtRpBzEHZsG$#81zYl91X~OwexBgXb_i9Q)un?78)MRuY&qIbg|Mz1S}v2g4@17F^#pu)e2p9e%(Ica|?fJ+YP@d*v-R~c)7gG=4Vp3)v?T>lnp>oyAvh9T1z?`1T_+D6RR(qB_v-VyO>n8S(g%O^4TJ5rXY0)ZkCDF@O2N@yVXv70#fmf8qAP6e=%Vd%~eVT!6A{ubf7D>Ot?2$rXeFyRW3@gO{#_BfG90SLHZM^4GLs8$`y#%+!mTu?eFIu6d)lVx=s<fNiIZ$I#9;pRDS5I6)DCMV{$&{3h@D7<Xx`)Q-lI#RxC~MQusY^JJ)p(yDe(My7sD#96wc^qtfv4v^nY$4v+o68n*37b`3^J;LD@0!2qZ<-N9_z#8$oB%p7)*h)W*}82?@e%9DTgWAT9Y9#bgUrfOXzJ{9uw^UtAes0AG>88GrtjI5+yH%>Y_^8K=5lS5X8J&B^H3JW>Ye=1BHHfw@q_jt`B9f+{^>w-}H$ncl%KVV@o3V1Ga4_qwr-4^RH7g8U|^BL|Y()WJ~j^R;mpjVHT-g`f7+!RT}wpfL&Iq(qXYz;R$J<~xReD-)6%0WTy3qwDEC<=;U1+ffULT%Hgg8GOs&>OWW7DM+XqeI$$!f@Axf09+H)KF76oe0#-J%4~Cj&QwP{lDVdOrBNt@`yDj@;{aUxCULCYh<u=>|zN8c2LV~D8Y`>B?L1sL*{e&oD5P}wFAT)#w#iNMHS!ARmL=lON$P}a_5bCLxV4|c-(>fI=~<QmfBIrcx$E145yFk^nQ68KC4SA;U3#1?k=p?l+>9+=qPW@L37Z%z>dr^qAZ1gE}aV?8g1fcA9;tfTtx`=Rk@4QCFUxz-K5`va}Kmj8HMogo_efG6*hqZO9tT9=gnXp7RQqs?xWV{bd{2r^s}aO#zCJ49FqR4Qpx0q5!NJO%1#{da^gFH44~z6=($0TdwI;k6i1p}z-dOnGs#+18E4~dTiA<YpJJ9*O#7ac#%Xa~SV(2{-)68u3>IO@kTF;W&sD2iOqQV7hk6jN-8%0TyLve5RdJ_5JO!grvcd|)saWa{te}ai!j;vcWoO8w72f&7I@QxFK^SnnfEW>uwioUq|3geoVY0`261I>=BU*GhwI4xyu4Tsq$l9K9DCRbsLruvy;wlJiDe>`ZB_znZvS{t!xCx;v|K!{f*H9*otciy25f7u9y~m4XS4<G7B0^y?)y;G|MIiZ=$oLT6JM6a(OSwT;nDZ-ZcA3oZ3v6}>1mHNZOYj^mK=kmx{I)!RZC(s=5q09YE|l>cQ!je2(?~q$$ySt*9=RPeY6mVWaaBN39(UeYyEc%nrnCrF`e^{>bZDA2zID2W{D8GcQ2OM$@ZRUn^%F4H!yFe|rAz3+)&sU5+K7R7P|9js-#<;SO?CFEsAMlO>$^9`%Gi<QNb-D09Hzr{0AKSL3$CrX3>L)7u$EOCFDlpBq+?me_wnhyNa2Qtit*7l&Kh2#Xg!X$xQ+pb=v!SXVa$0OFV8l3qZD{-*TO-m*9VWw@e9lKoTMC!QZt{#gxMS%QucuO9DBc*0PN#oK)_*4hLvS#XTS_g-_?z-G8a46(@*OT+O6Z5)d?JpIJaSi!H|Zo%6~yGKpk5CuK+w9JbO@1P4p!T%licj;LEi&=~BEI9n+$$I|00ZeyAWLHNRUzZG=TPYY}h(UBLg`i-Ex6g88E@r+Ej>u|T0sL5Zv;mUeizFiju`{R9_M7*SEBGm90W;t@AS6yk0PX++Y{j*hp;tA-7LOXwh&621ha=1pxv#VRac3}jL1zh2y0`UG6~cYn{S#Mz9(dzKM_GJOmU%t7DVps?nVh=2Ryq6j1HT(4Icrr*p!^cQR9ZmAIOGvh}6L3}&IN?m47L?jD~{n1wFd#cbH9KA2&RAc*=n0>Zl{vJ!ohwPJ|po4U^2Q6ybgWwjTQeiIz-{LuR%$WG5#>puyFG!^}c2W+u`WwHd6q+4kbftXX)_cotkDg!-oj*sSJf>GbufYv&1C|&6y#bsdCM}wyaWqLgg-PG@`X!{nMcw2Zq=1Wq7xJ*HWW3D_<rpD2%dBiEM&{ryTVWElRIOZoG5#J?im+HyPz);X1y0H5Rp+79T2Fc$Q~B0FnTiHADZGAxzovLU=x@#nFwP@fx;wT5I7)5ZK*R<!)TcXWz|$6m_*~mq^pSh-U2W<LP-{O_CgR%WtGl@79V#-;IZjjM2RbxbV(m&F1|bcTtqzTd|Lc9~+qEpP9Jizv1#~#S69H6*#yJ+yjI`5R#KU6mgaA6!=b7Vb)D$H0dLaTX+3e>ZU3E7i8fw|*kd?=J$O_p&j-lih&e)lL*Ns?et-dY3P|Ld6rjE>H=gEel?3RF=($SSG6@69<@?tan4u~?NOQR(y8V|+FkI)ZP++SfVQ5Ir@mM5zu)XxHWPrT(<HH~mb_D6}ug`N}*OGZf;8hX6M07F-biW@mPSBi9$IVj@E+B*D`L!1w#j};D@lc`Aw7o6huTI;n24vKR75%HK6tE_iT&4l~_#<(3`FBUe5`iPn6y3{HkGL84yI0r`+9o6rs+@k`^`wv;JXxC@oRPcH++KnJ2<SB+Y9g*=v{RkOIIr;-p^pqcu;U?>5w>U~IY|~BC>-QhL@#W|F8;hGOEs2G{iMrG*tbwr-M8%hSMaOgr$KdK#bqw5W{B2+c+_2Xa1xC>WSA`n<ZUl`~!n=y}7mZ?%%(s-2kbnVooWOksu#3@?W!xZ4EW`k>U4qw+7d31dF~o4a#sdE8a=OsJJzt>FqR=Poh9LK0^RcSDOH*CJlnztrY}=wVo^4RHT7axR?|GikKjmNIp7-3%=3sf*>R=`;;>Br$!FiUuU2vU(ohG1r!ja9WU_(;u=d{(T_4RGn<j$X!r6wljB?UMdhH5H`A-%%xdrfSjEtHncQbX0Z{bD4K+JLjBz=+Aotqp%a>Q?mnwGva#QhS=pkpbHO*#`^IYJ5(JUzGom%i&Aj^+a^Aw@%+{zjS)pN@H{IekF9lI_NZ+t!y_ggZ8bqNYzbi3g43XhFVRJ7^0aiC+3{(RaBlgyNKK6o0eSqpoKc!Dsmz=0)P(G5ChB{f=Dp%!hMZ``f$`t7Ts7}=(CSsCjRz?A~@?7+%28dx#B(Ho^vO$M7_Y<r))c&?7kW;N-Gh0vT5N#PUQn<Mnw6srL6FVr6v|}la7@=vb)RxY3{cf#)ByGBH?@+V;8XNy_)3h=ND{e>D+4OG0@&OBmLBgH`JZl+yVRhbr?ks9WzVzFsBi&Qafj(O~z1goskeg5DR?+NWG)a0bkM+XYMZl>4A=(!hibUA~nIk?nNnK@k~gkjedkAc}rWsr*Q;v0UdpE4m>5dYW58o+uG#)@3k8De)m;;F$rOE|J)quuRHR;Dbwx*VPvA|m863@GB4D2@H}5eg7U@2sg=Vlhv|I<Hu`|_Q~9Psap;#Wr+Mxe6RgSKL0coa2rQxW^GkLnV!wn(&Ys@bT+)?gy0LUx)J8&Spdb6JF%1>wsZ?kcS#*(I)D~e!wBpYhH_2<5BAVWp&Sn*eR;km!o>wStM-p@%=m{gaj&RdSX9ExCS#?#8n;gzGQ4xQ{jp&)Z-5f%%XW;=fOyqg*CwIZMNN2nxk{F%7S>g`{!UboPa<LU)aZ)ZEjN?YATY5=Cvaetx%ot*}`)dda&J&7Nsr+xENS|40H6q?A!ceb6ogbeNHrAOs<AUQX2S&u7(d};~R%hzVwQ53gyrl|u^ET4y;}40Xq2sVQ8^(ye1$K?TnjfdliWXHCHUaD7Ry*JRepZ<P(`Ys9($DB~mfgy{B!^~@Nmp;2y@R1%#9vCP0KemqaD4nzkfjk728jIm)G&t2Wr7ZBI2XQN*hyAN&><_{k$!pvqevR}ssw`SCDS_OMhHv>=&)Y^mfBcC^|G7E3G2ksq~OhuIfhhUwt2}?<}O4{@TUghcgw<Hzl3$xlKZ|9<FBAAD3sO=1bn*9`_R19(L#QZ$}MN(OQEHxAeWt1)_+3XTUWZ)&M>v=wu!4M>K|W%Q-X(@qEUS9_@lXJt-pL;8R`Xeku0EsU3|oix-mE}uaG6DqaWCxP-Bv?#ooycSs>Tt-pEsMno%`M1xdSH710@vC2W6;^k2l@XG-LriyHPmPSQn_p82+^r&rsQa-}R$sz|azBOK=*z)%AQ6enidYQ{)aBm3`(x;jNG7vRbMw&RiNL##J%f`?LxVj~503_ZT@ADJ>+C*)WvSe_HQ0vDk`LDvd_*85hoLwoXwfrLq3kTnx6yCEd$mt|gRwFK+9{pzMDEoH5Uy=;nA2Vi?9B-I~P`Tu6W0XDH>RWRLq+bV`8qV^g!Xt-67&J<H^3sQ$-a(;z~I!#BT>&9JI#{%*_1v|SfvHLjY5UTqWW^R>8>n2cs{AoTA!n6$(kVwHc^9VqY2cQA=eyvgSO~MSdyT|(DF4av6C1xjg9I5jj7JhK$i5X-un-0WYOweu+d#M#Z#-bUo6s%wOK)oSU6}5e4dM{xP{?qnC5BS=@Jx5g<%GJjuzdtWM97DM6DHr(A{wD7Z<4@iOVp-<qgyR}ey|Z$Z@*+$pMeYEl@#Ey6=?%*%4lkzxy-Kyh9KK>GjS@WwpFI5^GvU^WFm5OJ3iB68dslvetmTknnuDXE;E!F}e5wtpYMYl1COCfC#U?gUd(EJ>gR|(s$(kY|KY#?Y>|Eswb!Wc+sf>L<I16^l(R*wu$_A;3!pLY*x;BHHrkmY60`*?m;Ac|_@^Q%34*<sX_`c{MKnGJWx9c?iv#AK0!$IGg%L&^df!aAa(~i%IhAT2&5(y6#i;>P~sU#jiIfGo9?1EX)FsRFZCzo$za`ypa@7^~mT>=O_n7smsK_+|FkL;Bo{^Dd1A2yTFdce9MK!52EG`TSoX?}=9n+bZzximqrSXSwlr$+wvFjjMUQAbR0o=u`yBUrWpHh3f~mFP*0;1!o*r$$Jhm=Bz+AkD(dIpW4t=oPe`rUgN_h|&b+KqkDv6@mLB$rtVt#gye!nNzHxxWrqNtY`2Kh;5P#-{^~?n*D2Jl5N!K8<Z#BSQA&ge+p^n{tknd5UM(uT!n!ylBzn_*m=k(B3cu_N@6);C`QHNxHiUppU!=vG^Ue0&NP*@v2;<ILQP{d8{TJ28e7DQOY7d;itRUMC8EhXqlRocxnvXT$5kR>Oz{iaTe6`VpL7JFIjA$!;YLISwSI~-V7h1O-k7DZnhk!I=6FKGV!uczYi41j+`K?1y*vh9rJ^WANN)K?qO!$XBM&M6hTz`U!U9?x2p**J=aU0Zk}6-!4>Msez{Zo*%|Ze3(TC7kn0jjna76(pgWNQga%`G~9lZMQNx=o&=}(#UE^9=UlIerCs(}GL8fIPt7*Y8l8=fJd?=(<0Ims<j7OiMc1;|oaAs2J6`D9og4NdL;EU!agXS^?9!EFJvPz4(_*=&H&AaAqdCu|GQWQWqu^O2xe7fOY(<nhl{&I3Sr959B!s~l@}2v=+;TgD)t)M1&F?vC-?m7sDFP+r?e!-mfBXE7NUw%f4XZgf_|)(F<qN)+}@gRM@@1d*Fk#h8=Z^NjL8LG^nElLE}ybD2T0T=bo#)F^GsP`>RfEU!|aI*sH%6E!pS>lid5+_S)E;%1ylT_KPd*TnMd^*UR}+D!8bj37}eBWc$FEDk@*N60_DbJGt{6Y9ISi4|t}xjfZS*>;!&z^q~Je2HhG=*XLNH^kSSL~hwZ@^GCp77QcAKIpNGZbezDTseuv!<cZ}@|7*1CuFf&GaUI5I*3@DRZYd)XG(Z_x#>lW;-D```#m2${=Do<B(GH=ga!E>X*MYW$uKYsK$W088&Ru}NBv9SYuM@4DbtIU0x;g*NP1E1i2j#xBvdo*08hl*i<WlbN;=?S|J+KXpHDsNN#t>W@m!3)Xiw!T<+zcpVEv=kbpU}M$Kdl-=@=vv$;)qhwJ~)93v(+3%b)}zbeF0Z?q4y}DW;0}7zn@oS|Zi5eA(xtzRs-?MVGOG5y5zz)^?Q&?X55Odod`Cayz4)b46a1xLF@@Q_TvO@S6^ae!tX6#}e2GEbmg(q!!?45wbc`VTVy<o5(S2&6hrYC&ybIM;rssrgGqXwidup7_%yFmxF8fO#H@E9hMaVW)ovVs~Dd7p;E<=6>7gS^ra~Ov=<~y_uhNx<t~;>B-e(d4vNxgqWJ}oY6~g-R{&ey1mS($hv$5F01SR8OE=D;sNO#WfdzB{YYLet8Kl^4aSgDxc^<}imvt;%3fX*H;)z9^b+}XGe*1=l9VQfIO@w07+M{ii3n;ao)D46KnY7rGh9)UzMVxU;oh6_f=a%i#S|3$G`yXj}60P&MNZx>ACI8e}shis2S#?tezxkj>doXh8WK(OxFx?JON(~vz6uI#-&hVlHPHZ+pua`e5&{lZVDglc%Vm;_SB_?SehNImFO3c`HM=J}Xp^S{yC3&zDy=89km$*6$z1Y`Gfr=@_y;}aQfGsAd%S>@utQ1ABY;+NgZA@jfwSuMHi(@ZZ_dGck0dNjFg%xU<dc!s_4Zi6UbAP=2Do8^3GD=ZUQBUL`ilS`qejr|sfMb;=*s=9v9GT4WLV)p@mFRvKT|rpBC2q^*KsK>s+mXs1KJ1U#!fGB0Okz+_gxTNzOY92(W{7fO#}MQ0HYC0fHp7j7?l7ZZ`^Cj!Mw(YJ$u+Lk!_1aB9WwyQR%UE#6~g;Tme}lFRUl)M3NUp2h!x%mOp$KKNaGunMx&B*6cAMHS$+SF3gi!nQ#)U+7MmHi`x0m=ncWuzjr>98jahu-lV^mr9x<^`+a6z`QUyBFMV0JC=3er*+h@0nhkjh73b;7AS^Il!u=ME5;;)vKC0fw;31k}X^tTaRBFHt%dRC?62#8~yEnU0N@e4~RjGMTiE2J&zH`Wh&d}aIk{;kDG5M+l#ueKkYahn)TU>#8E#*ff|!HNM;s;ciyZ|*;Bn%OXwxGU02)~^dMdd8{Ia-FCkWNvHY?<LXqNX~E#APCx!T_e1IuXj}{DXa|NcB^h=`adtb_;$<cxgyoD_~<|)i)bUQ{au2*T0MMLsug`#J?}Ro!w-DVLT%JEc|e=I)piM0$qV1$WWgIC0Lg{cL`WrUL66<CEa!%`Yfz&=c))XKTw77Pe`>;Z<WoBz*q24a5Sst-ZV$C=yvp&CALi`W;;E_bH<7bJaGTDyfgKi}OSj91ug{-fn1k*dH;-ZS$8{IP<N>p!hn3HM7;ZiOzDVwM9|^-cYsC324dZ~iF8)EYj$X+(V%$;b_mZEEw^1ds{`jHu$~I+8Oxmu^tg357({m-47&)!B=zm}t!$RxEocS2a7ruh)ym_Yc5C_0zXpCd6qUMHiWouT&Hn!Sw%pdJj+&Y#%<($Vh68-9a%1}3fcrWUOcf5xyg)v{|)JqU1j7`p4PR)Dy3~6Dd;opT?P}$n#n@l6Ni!<(T1gGVhZCjR|3F~e*n+a!;nQ)%q#(8qk`A>UbDb;Y3vV)T$4myCORg46*yN?&*K#Xbl7}iny9`+?b0+vA#7(8n(`*GUsCgssyV5XR4<;z}2LpjxB^7)SGeISDCzu-@J@j>ja2xV9S^X7a#*h8Wp%S9J`GD<c4r{Z7|hCC~VxSFh8D=}RiboQ`?Rhbp~!EUVsGG)p$pktWTlW|(<pqX16{^<Px&Mv&XF76=D%u}pf64HX?EG?oCj3`_GIAaV{5Xi4{t(dq6ZIKWIsJ891tHgW0T6?@$_HSdFyT$P9St<E64dggT4srkftexM1%3MnS$AVa?X2>-ZNVR88wdQs5=~F>MyaYn{tTLHuoOP)X6~lW<hUwKEaL~F@cwnr*NW?<&o5Kh~G%*)SfLX+_mcd9hSk9bOvP-3H{FkAUqQ%_K4Q0h^#l14ayq$-Gm0yTxC6ipl#rJ?39-t|zD0YdG;#k<fy;LIedw{b7K_n8WE!cv>K6ku;=+{}4hdE4q2oNNYbcQ9I9J|UEu%%Jy6vp6Z3VsPZB#97B#g}4DnDw%FaXbcPx;u}gpCN%6DpDp~Y#?6ie%OHGg^hgegjcwzucvI}+c?Pt&m(gl1e160<X53<<lF_BsRhb#EJUM8Bxb(BbWG<wQ|#=&y6Z-bTsN2cq&T4s&Hej5>x2VQgCHmqu`!nIM_A7hn<yKz0PL-~*vI0VL)VhA?p7fu=@~T%o;~uh_S1V7`cz8{q^12heO0)(?138L7Y^Ej(nJ;k4mp9*CC1>I#rI%t6k1i)#iJMP;ZIR*c6}I6(QF@UDO!96rT)T*X1HcU%uZHksGIf<F0Sh_*!AuC@i4Gb3L{l%F<vvsO~p%4fYb#9fb`I-P12s}eV9^){Dq01kdbmhOWt_d;3AU8jyjM)jX}L_a{hExOPo@+nbnM=M`{14oRK5>(j=FP^f^XTHgPzK8@Mgz@6O_ezfx<LfMl_n(ejR!iPc6@c6#XoB)hGm)EjY99PW(aEHE@9f}uBb8)=Iwj1nusNtS|{EAbFhoZ_K&hAzF9ogHW?rV2b$(*LYyujn}K&h`JrjlsL(ws`DAq6wf|=idpVBv;eK{z9$J(k!O|MzXiNZN%i|&&L677HOq49MSw&xJQYGzl=xKLlPhXfe^HbRt#|O!xDflFE(dES;d`Yp5^g;Jb*Z>|D0lCXclup*dQV6!sVpQNFym?+`bs+D7A*AqYe7wydnoSDohx-1|S*<u2rny-F1VbDfbitL6xc$@GQp%+UXW0{=$)?arL_aQ;>tHVuSsqEE0_pK-(Tiaj8xq%UczqtLRJ7OXho&-RZp#-w{zc9M!;`7^7qyT*<`tQ}HfcBz%nGk>Eu8Keg`3XE&3EQ1Jw*EA31UTKgo?lN2u17+^jb;dkXeYRX+;sma%?ZpL~uwY%~i3i{duqzp-I4u2?BcL)}zU1k0cdsdo3KyMF0m7d~LV%vP6O$eOR;ke4^I4o7}9z!Fcgg#D@0kWSa1q2j=0Nix*JC?ezz$eO}f0boxBV!3XQ}OMx{AG<S`;QU}x161qkioiM61<aekoFP8uYrX1*;8Ydu$KS@LNuHc?-SQ!6$%7#;N&=jY0kn5KEm#odRebZP(;6t*YPSc0|2bU5#L)c=~Vw#j3%np<4ROnIc){PwF7m8$6ENHBtV>YEshZZ+MS@j>WuJUsfSftsbpz*F(7%b5%BsqWC7>^8<Uu95-QdFPy<OMMhmMS;&Ou%7eEszQA5bRBsO2DF15zqwiFxmt>gnyax`L(IZQ}IEmZkuQ3dpCr8mu!8xg@j*=w7@uU<jQB4|!ef9rv~DM=95w`0E#Acw(^Jg#1fRluA0BGg=*LzdC`;&%;EJ4m6_M+><p73<iQ{f|%-pWm4oCV09|MvT1y9IZy>W?2fjta3mfeP@Tm{Z|^Agy6ZmK@(w*K*^iPU}Tv9fvvi-%AlA`alG7W8aej$o7nnf*fo~=mdbnk_TYh-^T0<)SUkWLfnHiRwIa<c`1D(3Pq&BA%3_I280H6<gN|+JcTfi|0C$q^+lwJfCP@&i=!nUdz$ydEjYLJ>4C)d5*uohs?fLf|I64QqN=MHZk$0g!-kAi8Kd4E9)pPmAVPEMA<06#a#45Td@v<ZnOXnKn+xYV7Pcr_8IzpVz9+m-VO=P1P3SU5DBYA8Hnu(>V4VC{JM4Ob7Ogveh0$ap>cf*+B0OnsFwVt(IBVoDh;B5hFm@2+z?An_?IL2;Z0wk+Ms}jak?uVZJkBmv}NQQ~{OPJh}%`Q_Vt?;-Of>SG`HQc3)YG_aY7?FI_E^({zG&F;GgEy><@GX8<4Lvv2ox|ZpSB)E03tm!0ZbFr<7E4#z*aXM38=znrmm_#O+Hm{|G;}}oP@dfXf`v+wo#n#EV*^y}Z&ia;XmBzdim~qh!MaDrI+O&L#2UhN3$764Tlu1{;*_dVmafc9h)s|e86~;}fbVIn`T_U4S>(G!o|Bvwl!2~y28tq39WO>;#{X(1D+C1(t+Ra|)Bg*22d>sgCu%b4YzYiE=lTw|&Vl4|t2YxEK_2*Qk)Gdc@NRIniCx0Egny=jgmnpGXaJ{6h#kBYU4o%~2)wLAh57+k#(TL50z4s>xHRI`6`MySxi1_dP9jXfbl5HvTDtD2!!Ra~YR6V{A^YO6;t?)Z%v|d)LqLhud6uP(T)y~531f7CU#?_8MUNOT_XdTbqxA7x*4x>jka;~|cC2K|dvSTKFBn#YnS!-g*we=&|EUI<5?^AndzfzM1|9NXr_+MAg32(JYN}JWeidO{+e+B{Iv8gsW3JnW?%X(VG|BYVQx=;6R6>(qmhd>Fh|`LUNF`&|LZd+^%FYcQKn;%qAV3%jcxI(S9wYEH0W_|*r+xzFZ$ys>+W^oj2}fP^&a#%80wH+;fKzdcD1KJ^XpLNU?Nwex_?^{aKJVnzYYE!;tpFa4H~Hz<$sX~&K0m(zuB%8b;S+@<+hUYtIfLKy`g+lFkK$z@=N)Nq79u#BQ(oA;KNlq@0z^Pe6*S9R^=CJO6pM4oY<ZB<v5>rckS+UjWLP{l>4vNm{~IRqEEE}R0La;AC+M&RlN1Lsu(-}#cK06VpVwC?pc#G#fTF|7<H}+*ooWX7<S2qmp8md4Fo%L)+B5^3DABnCzwcSh^V2xXgl^598ltp5b!xP+B&=DHQ|5n@o}*l_Nx<o&cEDin7{jVd)4oLG$ebzE2<n1D2D#6fcSQgUs&BsaS46I03Pc#KMpi)9%hU%ZrH3D`-4jM3Rkoxrz7!GDXy<8Aw*g#`p_J{ESy|gh-Ek{gIDvZ!EpvIvisPOU!(Q<T)B8zj!=r)>bqS-}^POg_WE&4CcEC7gRF(QJc4Z@&(^g7M#sQN8TYL3P3z^}tEyam%|E>jxqNX7E6cljfKBLt533_w3F*2t2A@Y9~J|dOv=6Gt`gEuf~=po>OUN))jF-#7$Lp*|`uh{P`Wow!Mj7dNGVIqL~^|{vMR*|e~%W&$`C1c+FXnV;cBxSGwLQA0|VO{IRKcwi|XeR+hLiy6g*nkSAOfO`)U!B)56rZLWwk`~Z)-#)OB?w%~`XJ_&+V5RtqUrrvJWb5iaJStoYHOmR_f>06?rDh-EK-e1m{9$=`QKlZsh{(@kgUcN4j=VlqKXl~r4T*#K8kJ4kVJc9L)k&7J04=Fx9p@Hq?=9-mBO?G=pJ|3Wt9TIpeYriWALb<CH)%?JOalAv=WoMa2=S;+yZQ(j9cZY%c0E>6(FS#hL92*eLDFp(vR|GfwMEn**gA|<5RSQ2{A~9Hy9sOzrwt3P0Lt8?x?bs7AM3Sf1Z$Pm&>(GhxC9X)y5KNuYQO)w96-fq*~XPkfob|_9no`#<&E2B|URjl%K_exO%q~q46}!%j3iW-uV10=uo)$hKHta`o3AI*ge`l`mYUX*a&b_+m~k%pO~A$5t0~;3oV;FGKlMnqAYInjP{R}N`FM4nuf*lGHZXgA#VbkjH=MPv&6?iO;Bd@gk}<e@Lq~AEHIewu;{X&E3?s4=4mWG&GlCmY8OxvkP&7gJ0D3fYs7Y}5uBsLWHoz4OnD3fVn7MgbZtc8K7ociv*h;(Rp&p7fK#Q?frUzm_=f7kYf2NidMRqi@}N(p2%pZwV-o@3g$S8Ap}Y-<A=k(>nnT#e_(JlHj!&(ZcqzMhXT2&|`LHkIVk}mPqljabD@u#&3swrj_iRe)swn3iEPAH!aSEQ`1&o|=d~a{NPmo_*WV5e)es#bc5O~Tr+yVANH>~2Jxj#uT!lVd|@)JlpV@?rEYbS{V7k1C+<l8LbyFq-oiM==ir7gY%pehw-$OKn&iGy-j&lZ*DGQDHa?e)#($ynN>934!YiAs1#<pJQpGVRA|w*6mdKQZHhp|2}M6n~#GdXApv5<aFR4Bg;A%I(qA5b>1-j_Mv>tpNZMKLm=|bMWcrHAXV~Nx#w-WwqxCKK06GHW@W>Boo;*5_y!Y@Q>r022{$C`zmLOh+<bOup#PRmeHf-rN`~VY-L`myk;Ne0)<q0F6~%U@cO$08(<5JewB&8$oDK~XT}m42N5@ZGj9|iIU(JVi1WD_Ao2Hto)FnAV$#CsOMx7%5#p9l#%lB(;<P}FGE&Jv@WgoG@;d<yGD^y3F_7Y3gCJmj++`^w&ywDRILG9n3a7M*08n*qq?x_81`mnx7EF?XP2hW3qIhs~uSFcfwn5Ha0!c>F_7rGx!E3a&9JBWOBFXop72mYY>!jrD&9G5e7QJdd;6t{oFB(~9RtXauQ-h4;C{GEbW_vh-A0tGLqMwpk8jjstDr}`sYGSCIl!|2SLCPC=Xwmwj^6%pTK2lA)^l%<qmaeO+5NlspByZ>j)$PH56FU(FfP|t*DSAE=(NWu&UTKgHD!62I4$I)@Swt$5%ngTOHdjOi3OAN1%$Nd?#j!%!dWH5T8AqC|9Z}EJGPlu`l{YllR<&3=pzfxd@sNvQ5<sy$ly_dEG5@qdqe8c^p7Cj)ZqSdX^jk3VK)6;UojaTAklAbg^~0=pR@$N-RcaIq5%GXSxHvWpn0<%zA5yaL?_le+RIcrMnlon$`{ja&ddrFyyx+M_OHgf*$0*ns(^IY@WZ7CHXqkS)eakBLW1Kru>+Bfv9h#dHjIuDN<+@gZ6L0S-APbP6ruYK<;6nyE7~D-CSO_`>fgj~>C5Jm+i3X0{#+FM%wlR3)idUMae=_)-XxPJ}ZJy2OMKpdDF{+(0x>@m61MW=s5iJdG6@>A76A&6UiLHNK3gs#(u(q-v$CTA`%JB)iYVlNEx~0ypF%=A;4L8V}qx>Nws9&fhA-aEwwFp~Vxot(I$6p4s@~3@ss~Xwu@|sE!ezT2!T;3RfIUANz13%YI{E@+9>b?;Ju~3}o>rm4%jC=~ZCK*?bGo%h=zf>Hhh|-5KW;(}ss2Cf&#_-Rz*_0iE5CPKPEX$vR6o!5~k6209)H4>tpu*s*SMk#db`*n%4YD8ht&V|^i~aDg6RC$iaBMnBeXuEq*lPqZ&pbXZaVWY1ssv0oMYaPR^7cLn4EX)Ye{{KJi1J%L-w_6qisCz1ALR`PW52Zu5rmEe1VE2Zy(*X=jw9dmYJ5igjI35<d$A;@i;E!aGz?(Ums9ReN2)>qb-hHu=n2)U0vkHQ981(c>`|94IjDDAL=rodRnSLsxoFNAoR8%Av@FIwdkcmhYJp2xJ{OQ(18Qbn%@b=l5e8p%xFcgnlbsD$=tjEgy)lz{g6+JO8A{Zj_aXKQ^y=h^$1P6CW0b#SEl@<f!!N(ErJk&PFBIW`%kCaPKcw>x+avk&?sbv+V`v&$`=pf`Z%O;43CUcY0T{RS%46v0GrVk*E|*wmG$rEYgNE1A18MKRh+Tid?+AbNb9Ltxx+I+|b}Z`;U{(vCu07bnHSRs`-k#ZHu*Jc>w1&@BCn#r9U!E7T<h&SlVA7brwV2JLArgcyu;C8l&A4I9rf0lJt8Jue6iA#Q))*#v{7KvpZSNJ=i_K@>jJ_{XP4~E}=pAH3e&DFMTcZHA5<;lTNVd0r+9Yt)4+G}8mpUC41xEmPEzW`CL1l!&nD%<ctUN)Eb$k0uI9m^)QgtA_Y%XjTyZ9u8Q|W-^;^u>Atzg-@NITh%5l&1wZhNN#pIQDsE$%-WAw3_659zA2(<;g!4Ad=~mjwxy-_7?d_l`MqQCG4cM0p~<vH|{fugGJ?i*}?jl66F48#*8t@T^*QG6DUmVj`M^M0hkK0wZHZ>0QK3>M>9eiG`v=4xDKSiNPf^ap*^1YCB=Aqu^BeC8b^;xjiY9(15^^D2681g(aH|Twu;0Ihi<kO>s{wh;Rlg(?E5lVQ19H*zVdGCd!7Yz-<8f<|I$KcQkvXn-MJ0Kb3#fZJcLCkcnM`)~~$^V5~=v@j3+9fA|u$oI3RrG0i6Z+I*wF(ogF2wU%@)?hIDc`TC|yrJOL!iGOp1=@&6ylbuX19T!TICH$1@ck%;)ub{z%Dy=Yakf1m+aTRNz5$%Wf?{#5{RpADs{ZgLnMtYrID@ql6A$^|2SJ4KPR~0rI`MDNB3EqRUQ%zoVqEPs;kErWsmR;9h-qn_QCP?R+hZ%EV#TNKy@+$BWvMMd??Mv1Hdhz{No_I2i(TRFj%^F4z=$BvdLT0AVX@!3npAiWP^!Bh|zfulQ|D!$CqJq=d@v!n9)1|E>7S;L740JEB&fU=rLtD)--wQ`_s#0LS?XTPHmBRjE9=AWKSVWr95LWyOuk3@?mLna#dzqCwFkZx;$YotWO}h`FpRXok{PkOphN(S|-a^HNd&bW9Q)n`tRh8VnsIw31LDZHZ0Oer-(2`(VJ>O!-j0e&S^%Y;LR)sopFKFAaAz(#@k@Fjkx-%0wWnr^<r6^&cSe)F?$K$_zMT0Kjs0;<Gs8Gn<Q&-6Mm)PLRp&he;?UY5dyro(IE_(kVVduy0C&s&;m9c)Bbht;m^DjD2!GpZIQauNYqWc2pr}9gc^Qj93pkf#P$M+Qzxw`$9PsPnugiYGbOT`Z8h3?N@jo|pn<mQsW$MJ%vl^HC*cqa1U(eeEt8|5(wQxLd+g2ePBr-0o~ONl5rqjr;JG`{22Ntl()Yeu1a%UK^YG&{N7BUuMWDp5oV>-t`!D-#Fd#7PAXJb-}nBzEAjfEKpnLbVJyMDbJ;upaw@iY3p{aL|Mn(U2_29}Myks)te}&Px~67Pe=I)euNv)q69?)NTGb4BM4tdY0`IjCZh2f8gQd(+h)yaAqp#gQ_P0euP>Z+H4j;=(3g34MlO_77G|r(JEKdFxjf+K=YE5k7&aHS3^8R9lMt~R#Qov^Hnl`$51(_JpGidzrP!4FQQ|C+dxflrd-XY>Ra^PVOj3gx=dVA^_@lwB`{}(2%4~7rVCJ)e<)i3yggl$%m0CWV>;Q%Iqa1VjYDpL+UlZCQBW#j7I!c-TqvVjADJ!+&;v(NMcGirxP=<~ECH3>Hn=$|L1od==n3{~GYq)%wgRaV(JEdX7WHaaoGlb=noRUZXK(Q+>ClwobnS*UUsDrhOkpfSYM@(jR8U5hx7&&wH{^l$eay%WU+tx-m7@~uw{br}>^h)%RC7Ym8OaIXV>)w7!gDt=sKR+qznJ;fA3%R<f56ZDntofQA6k(a0#}VQ={oQB|Dlwv_dR*zrFy~Q{ESvqK+`2|3)0S51f7zR?O{h+QVZbzEap37WjO(3LCG0B{L{BpYn;Ci9jtgV&s#@prXqBO*Ku{Wu)!`WfJ@3g!+FSm;2a1QPHg@X1rro&L<=nAhe?c9BX`<JIC%)Lx?5=cS9S$67KL})ebZEIk$=BtUXJs@pHGrN%=nJw7aI=gv$C0vay*pBI?F5YE%auM1#BMZBMHcqcL3`M>HT2h^n#NUCek$A-n}akCA!ruf%I5qGXlmf)WR<=&#x>6u9Iv6(hc;^jD2~U&!7u?<YC5p@W2JhB<5#sHGna<L?kat`=o$qREygU%o}0pOkyEzE9&3yycdkX<>EyU#YW)4{<M3!Vo=O9NJ-xEgeQ7sdxCUbr@o!J{J{~bNh0lnauLrVa^{V64N<3%EJR@2cJ`t9T*&%$6(8u_wJ_vaBW%s=)&8yykL^S?Ukkw*8GbmIJm`Rl`0ClZdY}QaeT=ExbC>;8MMnMH2YlG8^~)<1r0FL~Z;8dmBzC+D@1mFJwS!@Fq7RI0ogTcFNG?uGQT^@aa{*^-k(B2;{reaTuPLg4i^bw#Ut^P?Z0+#1dah3KWli#`xiyTW(i+i0>hxe>iQlbuP-QPmqCjoZ3CNfS!bV#}$eOvS0uq=-0s4b713@BqPoJc~;*)6=9|%RxA#QwG=~1|nJ_<<9S^))f>~@rqKMO=*H6dsvo!=a1b^7)SVIp&bf|yIPk4thEVt#FE{#U-Q1@EUze7<cyV6f=4%0J7AR!E_I=M)+FYUpg`MY~$6O$1KYlHJMq@5i=rEa@A|OqVv5>P74nE7spr*<JHgVPV1^DA+kF7OwDW`>9sXLNZ%*Gv-;Uw2U&#A;qU2LI|PRkb>f^y>;C=REZ-v3Dc>QRJ-9aKwO)PlOwCcqNxNpGMQHu!0ibOu?j3|VSuAu>DSR`woN^f;nR%Pxi3qzb0+0O{iE?=FMJ}}7K}g5T+$r+MAwe{Q>cr)sj2vughFs;3=F6fDeE7_c4=VC)N8yxcG!=g?h2<3LRNT*TAcx_Sb!6fySdYJ-aNwIMnR#BGT|);pUfeTIiI{Iit0W?PHrT$2(w`xmLNdP;O7A0Cl<KzQ5>W$ai?NL;=8Ik=wvjC#l-oX{{Pu!oXsg=xSn6~3OIOG^7{DS$gk&=&2gB{Pex&>w2M^hw`PM*?y~U1+0NR^sy0ubWI0UB;ogJLi*7@}$4SA9=3vRwJ{7ZC)}Rtp#1sS5T8yTB)Nv(Ovf$~fWh^wY%`@t+GgW9Ob<GBZ@5Ms0+hKT%8VSrCU-5`uZu~fsP6etVPTt}PQc=|M!QlAYqGtjxaR`P_2y@GM3ae=R_aa6$U?m4mBr_@i@q-kd=-&wcr!`?JFbF8L$LR!PAGyNgFx&@qQQ%sE8qg0fD9kL+eU=Zs;*_64B$vV%&NmkvQ}Eh59lmPlitDQEVi-}pvu2M#3IvE*RuPfD{GND5U^A8gf)iQjG?BVo;S{ithR+T6n~P}F$6pH(jdUp2Gm}fBD$*q6El|dW*A}{zCs-hg#V|Zdc7Moi18J#+zHy;@+2(Vdu7#@;;kC6JNl^T!5<}fdoG!Gwcz(xPpN6*iWtQtd|Lon90Z!xsG{HfGyH=2ZG1UesQ-FdJ#1`fuLc+0n@}uoz%vBABi`)-AWEg}s-3&itm84h|8hpC0Nf8yNR^mNO4F&4&w%RQr<<rj+WrDPrDBeltv$3RiX{MrDl;TwS#s+dcld^abnx!a%k;6qhK)|S;6at>57gR65YC8H!!sQKV4+1<8@DygmNYdp}j>UvuEa>LH9g)I$2*e7)V`!L2fV#MlVTi(|HJgv*5enHnSQc@J@rP17JH9J(yxn5Un`fksoO>op6(bhM+9w8mk_i%}stqUB_=yeEbM*dW<}CAVve}X1W|3o6wOe2~kVO<%XXKppB`uylC(uNuX9<cRAy9iAX6=xydmM3@-KSjisX3ICiv<t)<v0qAx6Fcq3keEB8<j$<vEE*>7t|};DXpMA@-9Ub`v4c)i!xVa+tT|26yD>Ops8@>Q#m283#Mc1DHMoPqY209rr5hqx~cAV-a0%&QdAd&>wI@gQ~=UmzyFS1o?;)_h2T0e$O<cO7rG|&-H1h{v|Nk`B*R8@dzA75YP!Q>SZr9c<zy5)0k&W)jz5^$;gO1SxxYnKOLm}z!=%FSqyej2hbBGMJfrkBtAKgqG2fzGmI=LAH08sh4N)>bK%>ovieLZRN$ePGRf@;b{$$1K5hj^}R6sk<mRI+Qh^+IC&}XG(PEHXoB!izDR1Mpl6YlDoudi9}MOl1%CR0nErGIQ!(~uh1(MH;lvFp68Bq9gCIkIuaOEBR+$u}L~@)V1e5*(stg=&{|RHX4)i3KQ47~1b(BqBa+tKgk(-_09FVO0Bu1a4mO%@o8Zx_xS6Q~N7e``M}VRBWq(*KZ+J{}3|B7+&P59DQgMJd0#XN2#OxkLS%7UZ4<QCSp#W=>^hKDuG_)ik&x^>P6FfXB9mJM$F0V@2D8dRLun378Uo8wI`lqS9r$__$G-H8tw#b@)$g=M75e_qJ`U~QKymgEfM`7X7FP!rw;XZl)VMQ{CZ3@(ciL;16$%}Oe@}&rR-(>>j8wxEWAD%AwE^{P`S85&#@v*0-E?pX@EiBdexV+HWdKaB6mOn@*WA}N|9aUwjWPeii0a~V{xa}cSUjZC8C+r6)XIX)+>7P0jv%)F_CvCyW0krV*ApmPrV4suqrjamT*R9b*NL(U8Wv8GU;}PsEw4kIJGeV2A7zvh)cxM7cjO!OWneXZI~jGMmy1jV#aJ|T;dPpr3Zw3^!lqOONSes3E;bWC@xrKeF{CNU~@@o0yDT8+S~NjAxip@8+sNy0!2kAf`IhFsFa_LNKdGr^iPXMMXwt`c~(rZ8!4J*t?7a~sGrlWoM_MtA!=#i)aG29I2pN}AMOhc?#D{%bxZMr`G1cHWZ@F1Mn?_T_d`H<fXsd@OFUb1te5O_xoSEC_BUpietF*ZR>NR4Biz;5qxKxh0vS?9Q^AljlBN}*m>L8D9g*R%CT6eZ1sxLm5YJ8;<Fo?QN@B*D3E7PyoKh^{G?CH#=yp)?x0fk?r*gu9Q!ayM4Eb>@TiizL`MbIYM;^@;n%;hP14-~1rVL($_cW<iqmVTc<Ow*N*dW5Ekro+s81l#oz7$Hq>zhaFm<}%#MKyp>V_A?8N7@0UZZmz=oK_W^I)KKNqzH!C@KGj`z<NVX2}Cot)1FYFGNpM6S@@}9eRqtK%{LU^8FgL!ntZmcF9>b`-BRh;BZ+BZhHGrYGXtQ{y2M)u?(f*4(IcT;#gYmgun!od^oWhT3>1Cf6(vWSd0mL6*wYSRm5r^9d85td02`d#M4Y+wl7Kz-=m319gqZc)jl^mQ{>h69ELFG~7hEjhRR#<RSl_2u0hMT1hVBU(;<!i}KldJ3v7`@VF2*<8K1@|2V4%jE6AO!V-Qgd&rgMwdw{dZ@Gw0$>Q^dxSa&|Kocg-FK0({^xFw@2;@XGyn13Z*$E3TO*{ZalKG<^s>;1cY`6T#+)^MjDO$QmTUDpG7#_L@Eh8E_@#2O!I)pzfr}Ch^RqPPSLbF$DAS>yS!We^UHNW2T2zfTddUg@i>rHhnH?MB^hbQ6TuFCuU>e?-7QL6xG3T`Gh3l&GO<D8#b^iqQtTujBP#{;77!$0AdI=G=4noXwf<FclVkxAH`L-wWS!K)p)x(w}9l&Tk0eRhJ#w%U*J_)m$<GJBDxId<w4HT)}=DzBpw<`$*_ssW22B8EkM_{+4Vfj)t6paDnYMwagxB;X6LMtL<HXOA(*v66#t+|T77v1(&B72X&eAJ>@-oZ%H=O$X>Oh`q?Pat5~v>4GIz{2sUz)F#|&g3P9t0ZIx#p7Ag%dtQGxvOQ@10L007tB43V<%Y>cu$JNln{;lCoIOMvt2o_`bWxpOyF9iQd<Ei)+bEMT_|(Wa*a)vgr+ZEHmq;o)vFc#&{jFDJ(#Qw0)S>>2{9hiVd#3)~VawaU5@(*6fnM(DYysk(~h+lZF$z#;HnDlI&pRq<t|6f@~~rhR&+<GFp9Ri<Y}nvI4NxbxxsDu(NpoVbWLyWo3{(zG;)gux9`kt+{&{3AU8S>6pCs(FPY%5!>~!ibL{hxh~oL0B1R#fcyt_Ht*K^dxVt<J6C1?XbhlSjp_lQTgl_-#lg#phA=EyV;}*h(~GmKIDUZ7f`4J=!lacVup|-yh+6|09?VUUmVr|@YSR<!NDKg-iV5+X2;{rkOLV!tyWH_mW^L2Z`&ZeLg(t3m11+~d3!`Bk_V=7Ne#?@^Ed&)*6b*#P#7azhNd&iaFUs#IP69z{NR&Jj9<s^JMCqZPHu~w86xE6z4v|v(^H~uDZNh0I5=G`9HVyub_5$XCQLt-P=jL<Sy;l;2>db3>S)hQR=w<IT?-;|as-Q@uKawwFIGCv)OthQ78IL8cOoykJF)Usn2MDuJ<c{9h&^do%@7_z1=<ufWvQ_f?GL08rYI&~(>(=nt}u>+4Od#@h*%s)4>*JDJ~^1`WPW>y)u)x(s!{n(Akak6*%MJhnko<3SuaF8V<#B){(1T5oo~YE>Aqa6nz`Uu;8_yV12jPn=4QABk!fCySW>;3*rP5$Hu-xW-ZIrfy6dMD$u2IQQcQApey;NO#PmiKl^?_iAQ^c0^9f$ub^hncCNz@f4QpklDaWfK*QR(w<(3?8T+=A5&g18Vk3_8Xo)J=hd|{b_TyheP*gS~px{&OT_$p6S!|zLt8jgl-e^g83WC~@I=MUJ}fhvKHNlb@GvY5)QSs|(KU!!I7+#k%*-^7NQw7gFF$pB~<W`VE@ZK|Tic+Ws+1E}E=#uJPi*1<eRq<t~3lzW;@0S4!R7R+k0jQ6Tl{Zi;s1|qU#`uiq$SY4h5+zqub;e8nlA&)E{<w8`-X7m>9Q`Amh>dnlBlU@tPRwftmMK>=B8|e`LA{)WS0N~&ev@hCo^j@%}u(@%1DcWbKS7{P9mTdfzZt@P?leiAEKQwxhS%z*GFYVszA{>=3f-8xVZ}rn9lnJ+1|AuUosgpB>Y!XUVu+a$y`inVe;l!#fBVEvUz2-=wQVnG@nqb8Cc*CF747|GE=%<8Z2z|PZ+087cvfjr}mzaT@FVX<gcbuxA!ODL<vdDoNQnkn7HQp`CeU}1%fb{0BOBw}A(Z=LL@zi(YgIu;)3SDJ>1-X~`fz)mK2S6D$A1N{ut~r0c`Th(*G5(gs&`BX==~23w_%z7gP8Xg;lXOukv666R1{2_oL*CL;X4nxd%cDv;?O;HtHslN>U?#G$7-7g4G1L_)b`VSYm%cf+gQIjY?=ICf<^!gtK721TpSPu{OaNwdxQoG(!<V>IuumyC3>?OUB2jt}zhTe@m>Mw{8qMAkMvl~AVl4s<HkKp$v*DD4l|bsOxSwSU5}$D5Q7FCx-2@yYG@p`$@z60CM|+h8U5NZL`IUn1t0;oh$^Eh><$s*&HYAp{3#q|nsr3nsYxg`>sg2>C`%J&LU@~N+E2XAmU?4lb*n)<7!boE%L|UP?k@N&3x0Y}PtP#@}Lu)mEP@RjRPM&b+#?BD|cl6iUjZVucA@b<ai4<ryD5A_xH~c)gY+;p`tloB||A=L@M}u%snZ#76Q<Y`xJb=4vIUpPu(5sV?eURiZTi13<z`niz>w*tcl*uJG5IF>cG{gdMhLMo8{c<Cu4V=AuNNBXE=+BLjY9U}*b6b%nsJbbQXWZ3$@tf^#3LSik&4x`Rh(?7bL%$AYBOe5mPV+tVWXz4jOk7P;EY-Py;PABK*;(_^D{zDeAXPhDLh$25K^4TyK_`qV$Z0ZB1~te_U#hPV1LStVI-dP>c6G&^8U0ZLGkCjD`v)5{TX+D89AuS~dAvyqm;rr?q;MEXIwE~nQ~&}X!5U<{_ZpM$1FBjYpV<5+Rv3cw>WQp8>LpGJ=U?HQaBZgGlnW_{OTnZ48gvm71%JQaXPCsbmE;M|8zOyKaEMMIe1v+b*%S?1EhD%KCd=wC5^EEPsolk&7A4Hx0mXRzSQhA*3gE+9(<h932_EwgOcH4y`gZgJgG~-WK)_7Ot`9))Uyz$7US|U@etRgajSO(Pkdx(>gZ-yPspq7S7WEQOs47$W7f*-n<r{0@Uu0uq(Nyx6<WRtsiYEZLLohxra$pv+xUy}5o|g9CORF&@B->|x|H-Jdi6m^1(~z&8F0w?~Rh~9Ql%oR@JX}`9szgNRc(f?wXh=1x=S5fCP%*Kb=8g0IaQ@D}qy803*Z+DATs+bI36lMo>lh?{)<El1{A&vyZEpM?KhmE7G*|GgwdckZ#>7vWI~l6^2mrF7)axYqQ!hLKo09#vB3m&6fHHi+vFxK-#ecW&7ViSX{0m^US)3LY$5glXhHYfeu`G~lMrqEWWV*<_JJ9Ekduk3R^{szb^2snwhL90`N!Obq?o$UWii6bk+|~wJFLnEdttU8DmJWLw0gN+k78lE)`U6ldmv+~4{4gct*UaSW2<ci%%ImoH^zd$v(vJmQkk}tXP+-olAd)FD^;95?!A|7e$(S@1DC<YDfZjlivS8|DEHLx-&8@3~OK&&{hU>g{{HVRNa7l6%@-7VlF~1U|eLtXSsU84OCjO!rh_XH)I9Mp~!Ai%dGtW&IYE`gCkTO4P!XzH=$c|!6jcXz2-TCNvK!`e|l${M`#=o7n{sB1Ji;Yg71!jHXR=yoLn~&(GOko>^ngGBAgE(|>{7L3|yf)YhwdF9Bz}H5UXhOASyW}eXqKVVz2U-Iio507b@eG{3lfWO+iSdGkX){)mc#N4V06#<ibzk+fs<Y(IxJ?*-a)8Lm`-zX{xg^xR<Op(Z+}CoTQ|G%vC;DRS!8*pcfE&srV|0Cdvdp~t%J%sO=SaTrPMVlWp>0oiR1UpLs|e`PD&kip-hHVojLNz1Zwlf|22@U+Vy#4_^V?<yd$tOzXz<<-OYMez>oW@4aI*|MO1xDkiBEpjYnmYxFoDCF8;?;Z>oSpvc^?Vy`Va}x5H1fvo%=j_`w&wbH3?SrQf{1ZLwB)g<7-75HKc=-mi(SjL*)VK{;5@ziOEqcfa(9(kTyOx&<YmJI0WJ5hsu+03Pjih+8@eTKmciKlLM*4jDjkN00nUZnD6#!RC@jYN89?<e0aPgFzO#P;#_j?XqmNyDhMT4L_|c&{!1hw+2Dia|Nq|~UXBGp1(OBXk)J;IN?I8nyoWes9tVSgQf0)&F(?^2j0Yk`Vg-c)4nPVZNYYcAzWX`awm)h1?yO&$Ow&e8`lz|&Gr~wiiM38t(vfrPNu`ZmvJ&Q|fP%S7@I(ho3CP30`L~7?!=YMAkw_mKN}`{RS>E0^M|rcoI({5YFXUZ|pO%z3<;AF(dA!HWc>?2AB_sh5yZUJwp|W9wcHr*5{%kE9bI+aJ8`&--y><07b?rVcYl@wvS-tF~*id5ns*RD>PK|ELUZJ`YbMB_3%yU}FP8H?6Qk*u;D#dK0O*+ajDz__e<*F!(U}{Typ$K%NC?y(k+r^uUPAj04Sw=`Wm2Jd@6Z>k|S1*OAj)>Pg>Xp7t9C-;x8tD%oqHhsPQzS`P_qS}5=99CiNg7QpiMpdU=}w$Yxcy44y+@IB(O>!~t~wZwa)0XkqSLI`G#8_J^X0u?<@wC%VDvivqph>y^Qr&a+0Kt~7snPEpVoA<t<3&~j)%+8aGh!&X_6}jse{8sMQI*C3oSw%5*HKA8}-c&L#ees=x>WGx8?2T@6MU~3nm8)CK3n}g9Z#BL=wpZ2oD}e9+((B@ZiA$2Np~Wm_P#t4;FwxB1r@W3#JFr02*jOa=@U$0?~tL0SE>QAQS)sWB>zjz~BKSVh{lWK?DX5JcuBeq6H2-Fo0xY5Je&eAd&|z0upcl;ow074M+@3kOq>~zyt{ZL<C^~0TMwZ4{YPL?(3WXXZPO4-tNk^thHCSW9~`&wpMOU1@RBnfAPMNf7yE@6zf*b&mubcK-jY(4h!W!%n=z+6W#qim9<4JlGzVlXhfSCI<L6Ssk)w1g9hl>PmS?3oTCOuzWQD7E`2g@&aM+NoAzu%9oF)CuSC^FdeitEgDABY)~9D{x_e+G{r+x`;&NQ0Wt}<gbG9ODED$$CTtxPsxyYQaLhhvhHgZWKwMD7%SGD%p9CA85@$sCxb>@(tY*{o+QB6l;gBhUGpaZ#Moogj32g^Q2-1SpRd6zY_UpWBL@SNwGw)VD<XfCW&J_%KzIF(Ey5tWE)F+xj@WUQ@g`?&c!WYy*CTIyog{F5iD&Al}viIj`3tKzbktKgvc(7r)w=#YnqiXN`92^5RHVD@hPiIGVpC;p8negnt?E<6-l<Y+B*D|$b!TAXY=L<KAk=BY$~uvyf$U0s*fd6~hfSP6!YCQo=arnnzX(oX3hOQel#1Q}~?Om%Fp8OMkX=N)_}I_zE?bFZf@D1GviM;i`{<GMH$Hv8PZnAgRph>hDXZDefchAxp7DH5A{%F8A96kaadB<*4!iLRzEYo30LDG#Ubj@=-~b#+)%-#GeAn@TXII8kYmrNeq#Vl%$8?{m8!c~s2^`@X3>P=$-{GV3*DA@bb5G1fkxBW|~?CuwS<Vmf=RMBTm5v2NH@9=tL+7q&Z4N8g6ir^8u*BqRZS@X*Z7@E0P&1Hm}f+K>REpqNl+fu4y9d@L3RvPei&9EU|t_yF0=WUp``#FiHa1PX*bR4(U%01+W5Fa}`>PE-nvJBa4E%&Cs-Py-F31^2*2DMQ7JhA~b(-!j8joaSU!IE89p96;s05@;Mm0peh8iH<92vZlS19kT+K3H<)lw&y31`Be8pmJij<o_L`S95}d0g9a#qlAu|r02(wv5g-ykptE1sWdHr8fJ2+?d<`17L2aw~8rX6$nAL<9!*N8=wpmK(%VWhA#dx*)B|7aAk@Mmnon5JxkL_MO=eI#su3gN&>hqua^|f*#L&b%=TCNTaXRZk6)#26bl48R3LI;ELsm?}om-X>AG~w62@zx*)35p>xFf4asRRRJDnMyHSVmQQbl&6W$Qq2MW*f$Eb;YXtaiV7-WQI`lPk2kJHQt^^S8mE>-zO|MbOLn;x)z_EVMzT8sOQY#P&#!(Q^*H`0B8#NRrTf*@{hx`CjTGu!_mEeqh6^sXguNG=?nTq^LNz+4ma})AeqwU!WjnM0&b~B?4sNz?*lLH$ZT<yK&=G2xRZ+m9ty%#^b4FYuJE@W(yt8?FzBV)F?U`x90HnbJ5Qu{Y8h8M~0tX}#8Z3AKLMlLm2?7}agaSk!fDk=^K%xoRg!5FH5hfAO>qp+mI$*#6B;q+WN#h68X=l2*rs(}t^SbwW=G@2ZO{LO4qkPZ&>~)DNyXn{*cK`fuEjcS(yo(vsCa0s#i%l?T!9+ma!$+~7^K6FKsrVjRFNg0L@w{(u_fs*bMPrsGn2>dg5as>XXd*@2&#Fa3fqZXU)h;dPw26E32#?djW^oysO(#R6I-=ovo@v&>3>|T4kFc(7x&1MRAtSV@jX~NmMQrU!q|;BmjXU~FM7{3EcFpPacO}<jW_x;$-BcO<Jz8AfToh|<S_voYd;lo`L=r(5fVg(p+8@>rvS#IJYM)u9L3TcWzagrAi*PN!`*Y~dO?~FqyV%T&*J?`HdZXm;j*ul&3{JH$7N>WbB-2#Jnyl^OzOz|<zdtrSoR=^n;YyoC7uR60)o6-DI@jW~(N5ahT3dwu%?fmIm~?H+9k8|kk4%2qEO~zVF{PeTe`!WMyc~QobX`3&5iRUDOJC?wL~?XB3LA%v$FkvEZl{fC%hSi*(TV55P^EZ-+1NOXY8+uhwa-LYN8kOi7d^EpOU+09Bc7~czz2h+bDE^qmJU8cx;2;QAM%{rc<N+m_9U)8jxrVHFheIJ)Zu4%GGI(F8J00r#P?+bM$0I*dn2DczTU6p#=?v(J#3X@#643?*18=|g$e1{*)6@K-kA3;Ejd-=)*H?P9j2RXvzwx-erpdtysMP=)4_-m926Pfu{GOgiBBrB%-3#56`89tzHTdZr<RfSs$R>(Y-|@z$5D)k>91G<PZvM@5|_H0TST&;cThl~u5xqhu;^HhePW))oolGgoQsU37H=DO(D~eE<M^BOiWlb5pI<jS%e3YGF{a|owHyUKig_rc#52)xaUCKyJS4#bYI!NMN=R^)%v=8QuSZUHha>IO{O5ez*M9%Dd`_k9>V8ARsGXde(&9y9OTEXbSlizxh1a3O!;DS`#-HwN%URn=ilny1%VF!prG8-!&*5w84W&%gEV~s)q!wApdenp>;EtG=aho$Kb&~42TDE0RUDf5by_(-#SU94(oC<ke%hMRH9^<ciN~c~fLd>n%r?xbI&J2GoqBDM!rEzT3OS9P0fnYlh77py~y?p(*Rl2@^X^<WF+jSYUXd}+9zx=#n+1r@S{x3-zX>XOsiemI_oZK9fZ!x?np2gGC*-PK;@7I|N`r6D?%S>2bm^tC`Rw1{9CTJS9$CZkR5l#Ow?<U-$uW~Q0b29U~u9F%3xH#38!{2@a)%dt9I6r)Q*{#c#FBdkwr0&H*mqtBy)MdfJWno#!MuCIS^IW)~0KM%qRL<>@{vt;fd%5`_U))6r=mG*!nhpxXi>K?kkkB-S5*eY`Av%nCjQ!0n5L=Z(dH!WpJXQOs%3&4QGgheI=g&p~1%v~L0U!-P9$-KMi97&t72XV0>>`B+M(yot{P4M%n-g4(RFad_PRCT%?~HPHL-LbfiMF1n^NEWP6gnb>%p4DdI1-ZRaBR2#4!3UXkJSdV{dE@;L4jUVK}S-P{Dg{<W(D4*vaGDN6NCi`L<Qp>kB4F?6wSwk3Lhw3s1Fr998>{%hAJcDxil9TM`J==h@J~4IT3WyMHknaMumYoW@R|dtI*8w*nk+@cu?cnI1Lp!i}P?7ivv|mpj;k`1QP*zD3AaVQDIj_01x#6f)-#_E7UH9MPmWOQ7S`*3>lDufw>D84lO(kWFbOzFc?XxxQHexjRX}S#TQOpJ!%88aSd~#05M{)m~bpgMFphTUInv(LxRF7#wZ};I0ro*6ORcAO$d^hsHjLZUOW`eX7==l0*c22IUu1?>`?-OCZG-W+YeM@NW(@L#PKkyHA(IyX+jnYi4x0Uwz1ZU6Av_@;L!moC{Ix+ry%MS^k5*!k$9X?5;zJR2mu_VZUOf=b)kGX1r(4v3Iw|FxJRi|sYo~$9TpQfj#7%5I#4JSkmiELghU5UNI;NDU<Wu3hYSVkI2F-xkIDr~b3zk96D$r36y|{jga!oQP}?|Ja%!@Kpxk3)FG<;n*^zAJ)SdL#QKhD8jD2!M5q$2|3^`j%Wp#AEM5)WX(@`0}`sUh-B1RKcC<8ZNHd_jgWmP@m`Pmq%=9B+NO(f~@n|i0~_p3do;b^3<h7LDqIAnI~#UAd(<(T-`rSx(+DQlIUCtd1xoCd1-)VBLa-Jde0crm8JPHF(A;ck!(4!SVFK@%JLqn~~|ia3fS?nV*+vZT6K?;k!7zwX8Pi^H22sE%uEceIMm6dZVOcA<7nlsVLx+3jBKBWCN;-$O}KpRlnm2J^w3@b`W$9t?>G#so(1dL9+01H&IVwl?(1^_8)oS-yX6{v)I3BIY`$V<RTRY~ak@-nZYVxx2{9jNE^(bZ=E<ClqQ0=7dae?xqB?v+hV}ja1;GaX4Vm34UyXmw>dtJP1pE$tP*rj&OBZ7z;uUBmq%4zX*)Rq7+rczc|m47wccV%$S)!*J0Y$>%@a|{X&NEG>u@$46&!808vm7VQF+xRZ7>!MD^sv#OEe%%&g1yTSmJY(zc;GD=DtkhzbqHSI7xf$y$<dqPrf|$<Gj<R0!J85|zcGIJmN5_IZGukZ?9+csO)496Bu4CZxy=gh8=j8V*iJ2d6{R!C@$D!!aH=i~Qu;u8%_Q<@n+MCgw^O^Rs0yZbZL%9pFU$)kVBSmaGwO3Rs-CWF(1Ll6=%ybUFWRi_gWBt?c(#{)C=QPca%Z@?>U+sQ{PQ%q<`D+OExHc&rmm@72Ga$1Gabso4HeuFwR|2FASMESF(<G8q{PnI_SBZH~ID9iNFKR(@>CZFkdYf9<TwU?Q4~%XlCPOBr774q{Q0sclnfjWtsAlf9h6rHM{Uec!wmE%riyI718o!4{gE*QpS5N%DW9su%`!P&_sjsQ34FsejL%?-k5#u7a%4X&*vtwa4;*KO23Kv9^#wBqk8KT{Vd{O}^i!8HADkcG{g0m$cTcS0dB0<?}z-l-a>o-G!@&cge_<ep9*LtKGT3sVv@W@!BJI-lHd5`J}e0tCTF`Q2n{{YZ<GK8B%{a9_HmKwQ(6xLaIQ<9foR~!M=H-)8SOM`++pabmm93=+9c~XW}8Ks2qc%j;jhNAGT7R5A}<9?f2eW+qEg?BVC)eZB@%{LR|@v$bkir2hdNoji%Q4dLMTzPIERaQz}f+^bCI;bDf)2pbb*5Lmd<{@HN$$_?o_siOGq3&iB};h341cMGKDwNzzCJ@wB<4Z*SXg*LKlh_cg@}<y=<x3Z>sO?E9sA)TEp)RLaf9W`54FAD@AM2Qm;K$v{Aa3<NO9K)?m!Scy8WaxPx?Z__<08qX<ZK~WS7#z}Ozsn|RY93JfNXn)vzPALhLgepcCYCI?uKogwC{gPmq36xL|<Ukl}P)1GcVkB6DBzAN>TOB9}IhF_GpdJj%bt)J%n2G~OVKNp#p-}L_5D##Gs&IJRLD?Z86FEQ-)X{Mm@g#?eVmQGhpb0vj0!~yIl#qu9U{HmD1*~y82P6y*G8lVMSWv@MCt3`J9bakD5X8*BBpwA6cL4xep&<i>0w9ioC>DUGh=anNEAYRu8ygxL78(*<qPo`4b~R78eW4%THN;1)1JR7&?jy2{B8w4b$1QYHmot*+YO?aWw+8CqxF|8BhUn}#$<)TO-KIu9Q@p#hIX*TT#q~H$-?PspFYeZEzY<$prh(Xs_&_Q&E7F5PMO}}@1sg7>cY8HUU7LyRxyOTARL$kzU5+4MorYvy+`Qb``o5?@jHQGO4gdk+p;#nQ+y;G6hSCdNVA?|yK+pn=1_&kx(WF;yFI>Pu10V4KrK92_>z-cUCIl2%JF~radn`Xia{~t=1q1|C!6+n>m2jeyY?DXY>$<CKif}{{v1D!g=*pI#HNyv9Fw9UaCXNavSMEM`V@sPd&i{qY&K5@HcL9WmKx8Af_s*vM3?ZNe78V8h!q>@CuRniP@p4aD!$-SaLtdLPBZL9=U@s?IfPo|eY0$vbfQIUg=q>#jqW_wYc&+ur%guR_CyB&Z|Cr{&UbmjiG?@SGOChgkk;y)u<37jB+`1U2adV|qvv_MavvzXCy3T*flB>)V?-YCHO`h=F^EenVu-2|ID5i@M91x@+u=2HR)%e=&Un)<QwX*YfZ))<UbH90vcP-{_EI|ke1R%Hfx4}4y8(S02CN{2RJ2P!u<E0jq)<X)0dx=E3YG9gX5xNoDe1grgMJAt=6S8z8N7CQ6<76wQiV%YuPiiz9oX-WNN(~1!C>Bs^9BMGclt^B?3sD+Lp`3qrwpFI579Vfxyx5la#6LRQRG;S04NoyLe3UA04X=?cx;@Ps8%?hBo9Z2p5mz#4O_x(!Ta*%Q#v6*YU1PC0t1q?51g~Y|Yp>5X)Nd}#J``q9C>G5#bQ;6PbRD&sr|mE(16_5i#*#PHrItnJ*lqI9klChVVZTi!8REjGyBOXgVx(e3SR{{7ACpmih@z-<Ym-YVVWgfpjq_lvzrQYX>Tde$sk2nv<!w2=iW{o{I+`E)`K5N=m9%a9A0iQ)u=Yz4lSGr`om(?*c598+Z=bn;fJlS@(SXDZg8Z!8qVi>9zi*DXnz(-1s;|#0|2M1R_hVO9Y{Jr5F=Wk+MImIx<sz=l=)K*z(eY;fJlw*9p~>V>$xw;6`dDuBxk}S2S+LMF*QP7>#>$<iEV`(_Ff;SI*?1buYl_FwpdQC**p9I6qHM_Uop?SRbOBxDIB+Dy!C{esf}3(YoRitqBoj87?4)JuZ>tnC7HiZlyGKH<f<P(m^{{@N3>mgnYcLWOjR|LIK)HD0Ts4^*9_nBDvwuf*OefjuY+jh@MF*O|ti|;^m4~S;Od7S#sJ6U8sQGdF9<EW&_wPd~)#Whypf<kHjl(W56fO>4<eK2XiA&>-G7T=M)ho7(i;D<HayUm{_UbLiJ#s+cfRJ#rHOW(g&Y&qjlhdPAe5HNUlo4L|a7WZ5et;rebkhMQ>T<a-6Zu#y70AN`C=rhlRdZfXV3fm0#l{4DhS*hHF6iZ9#WM84!h^;2CbML}nh6;eL{?5usKjF<=UEhU910GlTc8$TE_lv4>Cs477@AaOLxi$ea1vwzB`#!K6qdN^Op#(y(G*OiVbMXUZ>u--w`ZIU_zf}!Dd567*PgVwsFXE&veXp-fB*o)KmZ&X6HUb7a5NmyBSBCf<blamOb=wV_$(M50)faGX#g`YFaRI`000O81f(=sWe)=P?{l*+dgWhK=hD!$d}&^sMR5}MV0x(S;jz{|Q+^veY3?G`6j6+}a_uzWq*(Vw%3n_;<JTgM&yIrK60x1-{*$2r!uOA-XKKf$N~k8Y1G1+Ky>Y5_Di=<J+VYdvR1~DItw9)q>InNsK^2zZjyA;#uVL=2t|^6cI9xW{p0KtBGig)nHg-2yb=IhL2+WPWui0(;n{2s!%l2=?aeMK3c_oOr<(B1DN7YkBuhlAYG7=Swb1d_s19=-EHb$kK?f#*Fd(gk!bea&0a6n!grRs|wtSy~#mUA+lN%JApsG;zkogzONR@@PFY)dr&LK8s4V5LjSerCsf<XvBgxeM<d)Aa6trWIN&(qDuHY$$O6>Xc*^>+#|XjuUZkE(^+gA1Ov{<z))Qzv4xy=|#lfxZ2v+$!br&hqM*NLxd|sm^S53UAwH&cYn2AlZWXK+ZaUg^A6fpxtXAg2okP&bUvO%Oq?@=3We{PGr{i;cw4UFZ~z548JxQdfpWnEruP$a*N;Ttwq%RxB=-!{Q8T{kzS26e^!;wpY0;a`BHZLy1*&IR<{63s9{B{mRgJn@q{5))r2~atP1qz3LN4a;X75%vh`ELMOj!~9PLggA#bmX&zPdj-T-|@5HuT1w$c=x}5B}Q&N(kg?#?)tG$}vz=p@z+uVLhzz{2<dDZgP$ySzA7&_;F^WW0A9}rh^5jKk>{y*xi7J>g@X!w>b+bE=&AjSk_VS!&UsmrB+^e1@GSJU&Txu2Y<Ob17rn=0L?;&9u8pqI_o0Z!=+*^r?!xI1v@Jou|pa}+m1AO1}RS`+CI!@imz&KCe3&?^mPxPvJ>@%FDhgrwtD~97f7X`2cF`f<<T^>!0A)FDemrf=a>if=!4dAv}3rtC!Vg3yj%q2TL5jh{7t)n-Sw*u332XxOSY`ox_9{d<`CokQLYUD+AF(zib51Y=#`)hy(lN&F}t!?|Iu%e@!)4@83DglU}D?o8mN;<A|PPGR)Zxcr9-Y9yIz3ol(h0X(lHbD0feZgSJ`2KbsW07)vlxF6XA7e{D6sD!AAUk`S1RNs0_~VOr$*_>;*6Afr9;ec+Hs{ji;mD^OFX~Z(6QLzdC8S{6|B46|I}hN(VNDF_*_Ue6Y&aPdfaj&k<X&NYDw8yFjjk2uE(WJhP>hYzHa06?tcTQ&z(&$X3bvPA4<)Z8#Egux>fMKcCS0{q6LCKchd|u{=JShRk)#V{{aXO}|Q>B>}BRoB+gZ;Ai3gC*NSC4PM)hALmxo`GTI&>|0r@4$mMW16Oyf_jx*e-E)+Ucs6``AH~Fdg{Be_))T``VUMW?x!et~Ng=cla3$;$wstNgSUalNSltn9=Bl2Uux%bKK;mDcURw-h?n5{1r+Y^V>3uXXYOLCA;C~{(knG%r5~!{D@@8oBcb>3KcVUeTtPdVZMf#1hX7I_a58HC3F2SfNRr$8RQDe`Qzw@c5Ltv~*|FoTr2-_Z~KK4q+k6FjsQS5JO;N=qij&{)Vf-jdxB>Jo?0}Wj-muC1b`hXFqkXhE37K8NTm#QtmefBKd%jYb)p1BGK{MI1J3Ou++B0PbhAU0|wgV+uKUn;{b--2vM65`Izf0=_{xqMpT$_+bCd`5Gr?E%fX>cagxO!tp%msk`58xKuj29U7&jt@7j9<njLrLT!gYMdL=awGndaj@b#I~u?`K{SvG#}N@{`=h$6^Gi1*A4S?&&9NuLpK-XBG8h;_Ea1+b#>259)C}3CE8sB$$iO1*;l`-Wu{HZ2uA{(6ZUv(3r&6(hRpMQ4IqQxz)RURCXk&?Me}>tZL&mdts^#2Gz{f&<KUmja%;VKssNhU7bfSfnHG5c38-Xm(%qJ=CRX49GzqVk!;U0B7CGkMd<EVW&@ijTYSIPsBLWqR4i6syM$tOlj4(h9uUc0;`MQ<Ag<EZibS#Of2s`~arX5@=ND7;5@Yf__z=D_^skWV;_Qg0jye%8reTvyTgQ|YwZq_o!b9JiKke(J#lw%uZ&7nMic8kDwJT3UuSk@Oa}HkvL1Q~F?#z(fHKVmCnREe}WLQU9-D(JsrO?Oe&DGrBa@@1s&w$Ur9Igpo*DhNL46)DAXF92^xJzhlw8V^QQ{s(uu?EZ(nhd`wCpgFy(xXel`SbH;0YX9@8)qJu=TxX@85$@@-gE1KGj=WDnxKsoe>?7t=e{1oVQk^L1F&tUCoMk&@p7grdc*EIm!01Oq%ett7uSDOH9OdKK96YwMG`9kMjpLbu8E-cN*`eGN$pm!Dk6F(u?6Dz|=k0yeHqO_jn)g&e&Vs7dowW8Jq##JAEl^9ozn)?hP^8Y7hrr|OC3J|q8kb8)szbkiI_*|v$G#54!ug(BY>@%j)-vmG~7b0eZBxPD>iywlDECO|t{!c_j%c6%LCfSNcL*4lgg9pc_f+jV(+O<HGz;KBeof+6?YXMoZsRSlio7vrlrI4-92&Y%}M@@Wkf9Cm&DY|}aQ9Wm=8XL)WqImTqV`q>P?{@#p3^n|len+u(3A-vL`q-9oK!CY`X)Yg@QmRB~x-_Ov#nXp&<P!0Ur_g17*Q(&fJd3RMYe6F|^?wJ#lKi*0`g|?JaL`H>sX+O?UnA{)xtdgncBl$(9S+Ui5U|`+{pny`{_rc@7N+-I1eigrl(#}G(&mok=K;AOyVcolFf@3_Jb4&lsWEWzFo<Ar!s&>f<zHWu2Ks>RS;o{*JZ+p^5C*)2>^yo%F<<ggk<L7JIzX9~j^JlJ02eN>4Xf;X=|2&%Dp`14ywz_=_I_=90L9;)Oci8n`_!<i#Z}2o`e^0TXg21!a`*-w`E9n{%%Sr<FoZ$j$u5N=(Dk$RYjHoGX&(};Zv%e)0RuDav5Rh)Qp)I$y`-IbNg&ZVhI6L8uqv?hoD~H>{zY@hN(HfWL;-8=3809y0&MKe?*2SfN~nlMmB@~8b}^aK1>9(3FvN0)3Arq0N$902b`#<-q^ZwbbD9L1F=axc|Jdxx<Up&k7*vk{iRU=dsPcU=8-N(<rSgY7a8`E9jp?CQH%Pz=mLHTfk7fa->jRJ;ZG<;;%Y0X$b$RVK@*}c4^=6@dd8R{BTNBDR^si%2>3pELMBa%165Ckz2rNF0`;6B3-c?<lhWLpO<envgYfv-)L6H1EdBF&=H4%jaQA#86<kTkl=1wk?649{DRj~?<jtNl=6$>GZy$J3GrgFRGR}b`eCx=?+7)Y}2di@BE7#~YrjjW;&+E;K4=hl|`Piu3T%~efVJVNfz-)DxFTw4QlWHoiMvy*8Fn-m3ZzkSnkxuDaxGFMK@AG7s=9Q~jRV)(V)%(EC2gPTcM%2glsP&Yel>;=FGtbEu8g(A8Ve<NIN!zs4K2!0Ve7)Bkvpa16p@z~M|Q=nGi+D!U*q(!8A<XZZN7jO}L@~CdH`<7Gz{eSEDhqCicJHIrCaQ~!{7+6IqS2D*h8^`{AP{4Wxli-y9IrE~)V4TUl2`j*;E~1{Po5Nr^5A~x2<KKahX6l*yG|HPK`P_na1&-^<Ms20vf{-bp;XYp;e@Ui#F^J&QvS+X_o#OK2sp`>pzK#O;2zbDjLhmb^&`+z@dQ-w4O|O?9-iu5W_VYLBDAs&+WLRN3I?w_0>3=%wW|qS`wyRZ-3TdS&SeEHNjb4tIYqe35uMoo#*9$%I=)DIAnAP{q?L1v?gc?^LAixa`QV48e4zOzi0%Sak|FX5rmxZ#}GG|DNaKV1)9gf{!BO<<r$3zbgXuGX~M_3$9!0t3$P3m)83z3&?KNXJ`ViNiYiFTb#4rLOrjEL>x5Rhm4v#ZH&p=3!b%*;z5b<QY%ij&-!ZynsKd43Y4<P&t?W9fe<Nhm>e<=1H8=K)?ofSavN=Q0npTAq8x5H4wtnoANF#c6XC%6UEzN|NGl(j(t|IE#X?`h9sX(6r^dBo*TdHTx*f&xRXl;up?*4}6vI9b1zaDGmZziECrE+I1yBy#mZm>p&h{1ht93{EiMRt$>%lLg_Ll6!mN~2ymDpk`RZmFgF3`$yv`m_7l5|qfhCB%INHjxZt;QdpG)1vT<mhw2SP}`+ICigt;+fkAa2zUG+c+q6NsE$S6HXI~?C_f&uaGf9_)dyfdZ#bVB$oddK2e--~Z9C`N1F0NvL9@@(2}ylG|RiGFjsES8lRlw7FDMRz+aIuwK{04#U0nJ4oT%V;eNcJrvyrK12`yQ@T^u35$`Jn0+R(}FeYSE5A1nWF96p%V?)M$OQYmy2GJw)<qHBlG|joZKP5QNixWEGxtBo+VOOZnM_52EEwkx|i#^UoMxpvd)xI>)q6Hh!rNq8W2cQj=NczEl^8BJ3VE^T-4*f+2;(j#YydUPo9u-TnLoyejA15HbK1$cO0Lv0T}=l6P%jgMLTA%$ZHT|W9rSwPrNg13K?%4ULJn_XOLv)Ts5=YOI$pIrpzKlGqLHdy>_4d;!Ke-nR=fYr-!Urv?A>r&D1*5WFT7}0A0-0EFZ95IFjLnfPO9DG&p$TUdbFoSww6aKt5p{VLDVHbBp$Xag&<?sTIYvQp=3@;A0GylIv}1-HV2sD-5R)<i(c5ik6en2#LTv1hUbMzRHCL4x*`JIOlT=PBldQykm<J8*;Yxu%EEA!1!aa!svq;koMIlnu&sh{2%Wv4%f7-tKgUj_sVbhNsCOWibVy`$b#Zc>s?1e6Ch7GNSc|Rbh{!6Eo3dW`6TsVCeanik5X5&E+MrP53ZddcLCiz+{T5&>Ec6_oPvrMzNZWqQW8x07c*L=9Kb+kw1U_9$3mA{CU<T%0}9Spy+@vYrkI|^bSMAx99(DuF(8n$h06nhM%HPNV~m-Td;}0&17(P@EGuMNR(_yCvLwl;Mfaara8N}`+ugQ(agmXLcr*peomdeimPn;QbX$nIQsteyl;fa&%!>MXS!_z-K_3jDG(aA{8rToLfXZKrWoKG)#g0-k*M*dQWd&`V##|Usxg}sAr*bC7GRT6(l^(E4bke<g`v<GWl6Qv=XX!C*$-b|N)A6#Yoc3`4!js6TT%`HBfeG)p-tPL?;Mz1uVgf74G4r=MF5fe2qWf_vEQc&L@C?A>@XwXQ?`V8oB0G<C+rpMcQ}Qyjzw5z*@?4yQ($);LfdjIngq$lq{gA-<m{$0}eKKN{wW(kGAG3$nd(XgcomXEI(D-o-`pnbO04iB}TJ9*Y(;f3+gYTos_SK8Oe4bVF&?HNYr37SylQAg;v>1n$QSP=Mav}DI7k(}a0gGoj-fsv3S3$^j0<OyIFPuaT2%sBY+PkHP+9;>hf%&|*;2|;N&#+(i{u9M|SdA{t4F6|a?bjv>&$7B;d@?+=$@d*e`pR?E40%YG|D5C?e6`}wiQ6b2e#}h~8kF)TPEww$EmKl&fxG$B$c3e6FGB6C@Xk6=m?JB_{a(DvtpqkmP3C&`*t~!qY%P+CqBN78M%N8;eM=LNdBJ_`u^mVM<b?)REC*=Zya(gb>&`-M^ko1q#H;e5C*_gxX1_qM!ZK|U1X$e2r9)T7S9KQ_6;?tJ3!$FzgYC@hSf;Rg!_zkos%rghWN<%6?%I^ta4s^u)Y77Wh^xD+Hg{b&YH&gWo8yh-GhFA91~um-iyaSYr~n=z9tyr6A0$VHA{TtYCuM8U_6YF=5XEVXW0?n&MAe-^Zt==pq?`LBa=hR5=qCZ&i`DqB$ZJFd$$11t#tbkhG=|Gb@K;Y)1IMb842;(}2)?n^ykE@;5v)X@P`ZCyGx;o^-fr$V-4eq2@Teq-?!I)q5ID{%1Y+`R(k;u%$SRlrE;<7rUCmfqk!XDsZ-a+pMPMujgx#JbYLL_}<7=?=kLIjGJ?@B<ygiS7COnNwZs4|4vOP-w^?J+`LhL+f<Kkx2EH|biuv4u<%#V+<-l23kQ3)^$q{T~9$y^n{PE5%0Jz)MrNH;TIi!PK1KLaJ|##kLYn_11!{3=t>k>cP9sP<1QOEgPTLYctOP%(9~2w4-vi;53nikz*epS#&=#+FC!0k4pe+P~&E<Gd!Bd_fW53yFyJuuRTaLWpVZ>dI^h$opTs0f#@ovsn;h2mvq$s!fKhh%<yJNgoNw(q>5#YgJk9#na=#X3_Re0Z;HjQ;PLArhv!j(m_Peh^cy^(o2e>Q1H6213K=yPN7iTvJnUiIJ2b43rs_PGM%&3i;G)6GxbpFZq~T+B3^8v<!Lf0TBiapHE{l9utD<wG87>jOHql&^=zo;aKqE)6pK%TWz_T8wse_n`aUBdouSnFB}28E*n&QlFd}kQHP+~}h&7*ux;rTG=G*w6#9%a1M5YxkLVx{8{<7N#fvGql_U8-h`-O<$(Vi*~hWlUyolsk8YhIw9C}(7?z#DPIA#S)%Une8t6$@VxrMpnuVExJ=bfdmiEBVzxYh$cf=7{Jq<jW4)4YmON`_E6nltRg^{qYszW&n9{vql&1YH2ZW)=hP8gR@unORSVo2*Xdp0h$<ZbO;$(|B+fjjrHF~Rzf9tl{NcG_r6$8EiA$iy8zIB(0Xx~PEW=#-I9wz)L^t6LwJORxSLtFIvmc@tI`kyb--Zz&n0X~Q4SF@N++NLzJ-+QfpJB4Lxr5PM#O`I<H1`QVi?F0!-%Gg{?Ay7-{d;EWuxs%IN3jj6YZCq9cLAc_er7;Fdb!2Sfy|95c7%Q12;)MDnF(#YpYVNnArz^!N@d=lw@x+6bz)mD}2IL)n`qEm#U?$lG&n`YjIV&10AX2$7c-QsSbj(7C|_Bjg`YqjGqm?mV#v~2gURgDM?bb8a@y3K2$P^N(IG?&J`&^(YN`n#-H3f9#`45mA?SAAr(f`GG_oX&UO8u_YK~Uq@TX@o19a{xL|tV$PiRNpD!$~W8o=RTL5Xp#dGZ3Lg%jU6TFod2R`EzySv>=x)#j+uKCb(3jsLon*z>`o-4ouI)6~yh-~)G?TIbi-t)M^=0*s~<*@!$lJ`Pq2{Gh9T$jtj2X16();F%?l+D|AAs(z6*N&Jy#2RFP-b?%ACGK~icw{J_RhB(@`n{13`p7S~b`$4@xV!<}F6Qg6nHMaqNb(k*CyOVNq8o4%k@BC=74K)(g!G+HwUozEW`y@xThq4?NV_%}%>R9Nv5GGo*o7WW5x}Or6bQ@kuSXEp)O9G3?Lr7t`K=&QcsK-J?~Ii&h9iA9F;(#nq7MJmyL4*geT}%pgaQ4ueGYoE@2yiw5YoWN%8P6jeDy{vJgLy+V~V7=Eg4b3Zyabb2oa7|3%1g3MtbH^1r~@Zq7z@NUx6Q#`^?lkFfFfn{w~9%tOvBgaE(P8L%k)uy^>wf#%}lq4Km-?0h&lO>pspyxy<sA1}|Eo@upZTTQ5icXXvJ!a|tV+VbT#jz71wM{=_A}CL%|1Pb9rr7piI3I^mu@LHBEbw@wgdd>Ucw=oTt=xCPknVM&?V(Pq#2rrD0_jdU@gP&5JQqPJ(-fQ8VsHRC!aPX<9&RElXvAEMBtfJQthY3AUgV?24S`MclsDbP~YKA+`}ohr^gH8FR2WW>1mK3b)Aul}45onD#i=PTI+aLvD!xQ^w?f**mTT2GH{4d7}qLDDC5;#6zW^Ue0*DfOW+%;wFP8NwF|!$^raE+`C{^p&lgnEy!-`!m0I#3|+maPDrF1J*_Tdu%}jR-)z02Rjz&#tObK&}WRoma#lM&%%;n5UNoOOiEi0H|?q_VV#}}re*}8NGy$O6M4MO*{rPKIeLcm79x}&jDu6>k?xAm7+Ne2{mb&Y_#~&B*+ygezFXI2;AC8clfbW;o7QnNxAWq`kmxzF+Lans<K>+*uC`{=z|>m#6Tw88ISMDcEtC(}diIN0PLdvVQez)q1G(y9)VlV*f6amIv(Px^xu6`DV8Ysd2{Qqq>V&0D3T@mn^aXLCcF4+{2^+z&2z}4M8($dg3BbRnKaUTvWotD%9`u5+>2tcUr&%>AYm@*lEI`i$OMp?H>A{FTJ?M5tfKrs@V-M398kQV~kj&0eg7-@X!-$dDqDSTa#}_GJ#)=}OQ}PfqQgaG!#Of6aFu?I;X66zs8jvRC+j;-AJcuV4Wm4L|MF3CrMywk10sAN$Zy0h=pqyQ+zLoMhl#FUi6O!*6m5Ug!3E<29w8I`zZVuR{51q;a{=;qdHy}bSiR6H8s2|b8xDlT0?rYd9JiqY~RwF{8;?4M;?`nU|__U$W7HyPbl0y3<H7!`MSZwLUaqUzMY%o{Ww)^3vU&J>Zv45{gh@MplYuR)+dKk4?b>xQK1)nTzs*Lt!Q{P$SGKhU6qsS!G?PQy6r*Po&-7lB(PwszEJ5pc8^ZptSbbFHJ;h}YKPC~NLg%yY58zwv;@#i#Y0N3NWAd*|GB&T@*H%*!)do!>+_ybA*fsdS!UZ1oIe|iwCX)|yze|0vj-~d+>E0l2LeBY*#FM|GPLDF*~-w97dfy*-6Qa-1bpEgAI%bva|reH|$G(EwM>zW}QfD-@<oNg;zef<9u;ZqnKrCSH3-m9^XvuEdFaQ(Ig3rJ&PQ+2DKNLF`bWl}~!3xkAXU;8Z9ZL71{yj=$MGt{a?YKGaa1+5<~3gV=RrS%!i;!mveqORr#vXh(lgsz@vFj<v34<v?oD2Y%xgZwR%x@x-J@Wok!P({-q`|EWK5ydcrubXe_v`(%w?rZg2gxKpX0WQkWiy4i6fnBsJgkOP}92O-LP}_Smjud$%2J^mGZf3Tr02n`eSl!hHyu`;+synGIU)p~ipS-j7kVjs0COjAGqkdhI8MH9w(sR8cZ8TsfHRADuLR$d;Pre5X?ZQZGB~={)ho!tcB;@P!)b#!I8`z2`25#AgszC7Y5<)$GMrtvZqcALZ1ltlP)_AG$KZc`U9K?ir#R_boT`Gzn`svW$ayZTp;3wU4y~zh<NwM4Yf$YayH@exMpI|5gc@*=CVW{%MBJdHi=`(@h0)I|E1t0ksQym?}8ov;}6#5Z-h^EYjStbeSzv<2>lrZ_e?Nx9VZZzc(oV=emj&4<E3!F|9Kunp7N7*rdG$x#zKwI^e;}v{XK6#`0hb{qIqQy{0ILm{Cw}l#_R-hYfJn>=#m{D6_7f~JMn$#w<nj$D<Y~HF(Q<ttfWFxKtI8Wj03u5$0cpS>_w^@}Bg)p@VR+OixTRKeI8kd2pSWDQn&cmD*#?1MN(*K@aWP5oKJCk(zNOqNsYR;xOp3#&sSq2v4H$$HkdtsbyHzC;lqrdn^n;HZ12tQT83eAswU@C<-04^HrH=r^8?Qa;Y(!kTduCi0~Vh@~*jOnS4HDjO&dzR<0#d6|{T#hzs7esRasUJ*}14iHGa#MJRgYa~f@|!8PEg<aI9)1I1Z70+KLAy~y8x0Dt|1U77h`YlsU#M9O7;9DJ;Kj7RA&}I!UH&@_uG;J5ZT%JJB1;T{o;@`W!WPkV!K2fO-(19L8m&aE685QQaWpZ$kT?AGI&$wbsHG65*2jf|N5Ih-B0&i&0}Rlx#(iz&EJzw#x_xvezva>fknZn|Iv^!40!(+2Kf=F0v;9!)B1PUhnur+W=k}kIL>>D}1bHY!cpR{+vG9h=8Cams_Sq(5b4Sfs#lW$;bkIkAp)u>Bk?qI<GU-1!3du*@-FlMeuSwbtf-ySwYjXnIamYzB<Xt%j-1shPbi2r_SE3;rN@Ai<sA1i^TSD3i0qvj4O$Z9_73GTKHB}FNWvN=`zcOjA9dI$t;-=z6A0>%IZzf_1f^`m>@G5lD#Cuf0D8ie9jT;+pXWsaJ-4=JSM_WL9`Tx)7Dx`hKtyc2$A55_dr$1<zoK#u4G{tvYKoqPC5*y63E|D^=prILzTp+^&pbJ}001#rC+WQe8-t!{lQNg63GCGx0d8EKK=fR+}IeG(mWqW@;C}Oi~*>C<G1>yxR@Jci(Kc!)<N!P{P5aD82y<9;YuU$gan8YW1!u)zEI-JpLfGBJ<QixXzVkK6)h7sl8**aTIo-x6!5qLzx4Fs8m6MNXOrHR9j6pUE12KDYW@M^g7PAxVj8L%loB%a)tpGkZMK%fTDko0PUCPvb+J0Scc>{CEmongOye1mxL6Wqf(HtlK?l0>bq-grp#d4V5>K~kAgP94%xm+@mIUiHmxtmDG91ppe=iI303kZIOM9H&*UK;b#1p5)=m<*BLanNHTV>YC<&te|vnQ|t;ykKQn6pYRmL<V?hJRJ$9D=SS^v-FNce)<H2J6QMRjdl(1SHs45lnk~LM>?2iqRSg48f8zS*0=eE%RY<keTVTxv9i)`rd(w75TsRcR*+#6PYf*=Lhul?rx!!^@D#mGRs`AcEZw}yolIx|!8-S%>(kEe<1xi1KGT0rN+-!EIT^X6L;3%EoL_eCXvAnu3t#@+rU!0-R96w;rkZ6xi@WTLhMx=I@=Sd(KV~l94X<O2kcI5mlYPh`&1ZCi-V}3FgFj#Q@rY~-<&LBs;1>>8+Wvp!CL8}i*jlN;@pgk?YW**q+*@?LO(2|x0VXW)TQgx$3$*YiwoQW)Gk5TslY>+zql>KdTP}0lV6)O`ehpn(UJq`(jd$^|A6(gprc;E%X1!|u!t*xVf!iF+$n_LMIeg1Jt8f6MQT!kJf{)^3OJAyJt?ZC_gm4<=KCq8YvB`&pE%gsgYxxEU;+Jvg<mgA%waS^ATR-?&@G{KKIX%ICh24Ohli5VbkJ<!@|oT)Su;n%eO1+k;mDRe1D7(Hg=`<%M#@AlY6L-XMrolDqbq5OTcf+LFJ_}tX~GG-j>k=3i;Wn}M~izJ$lz3)t53s9WszA9dKhR;4vjQ0xhwQqVAlEfP3frvPM3W?Z4JfcEVMZ_C3)E>1TQ9IV(!hR)1j#BScH`i;wd->vo2T8igg{hTetXG`@IfK0;01U=~L~Ri{CJH1K^a^I!zdTD2>#R6OkLFIhB^0$QVdcOHUIPSYb$LXvK*Tcgp#-Bjk4f69Sf0+3?pm3Vf*Yjy@FJc4o}IO6q#|YTOG8GGqi^mh;f}$h$*8msI@<&t2_MHDh$?{!iF>CYyV)I+Bus{*2Dri&-dk{&Spm_V{h>EBYlI;2nH+Zmtj*DUVRMz9@?V!a9t4cCV30!S4^~pa<%MJfK*t+d^R4~Q6NvsOIG)2B1bMeO!B?6WK{<zC>V?X7X2k1-y1z-SNrkUN3bTwHwjhPji3SlP-1jyRj&9h3RUN|H6X?pS1y!c0hBhX;ysxwI36|H;?!KEIZ}<N{A^_Ggm2Z=wkv%9DYDYD34S_MU!I4||VP(~DT0sKMr=UJ=H6ms}UJw)L#5Y^^L82q^tpM|^hQ%cI;mVh1J$Oekj4L{sV6rJ;CU_jDVPB*VHLx${g{@K9OU6Z?0XGAmtyo}jXMC+@V-o&#Uu|mjGcmoxa3^D9AcH1K95jtwWDmcuHgJe-^Tr0A>j=?=DdluQk^aW9i|=vlH)%~64nw8M%8U5&3mvl=71xq;$}!~l^oI@M?`kfd2pltQa<&ZrW`k3un@BF;TPIuWHB0_^svnx-2g(E|rMwx5jo=~#D;oD&3W1k;;QA#Uj^Y-k)=r;)Y)d#%nd5;;JlA+R*mB>Y*R2{cM}<Y<JoKt46s6e;$%|DmJJTh3X0kgzxAwp7<haX0#QSvdk&960Ibvs{FSu1BVT^4tEIxdjV2?>xZ-&H-N9gxrD4S>t;+@Zf=jNEC!5giwhOVp7AK*Xeg@QLM)a}I;WD-<AWz*)iu&v>1B{#(~_ThA~m~FyIpq52i!YuMe5z@7zDgd<O>cNV8ijKFc>-EaI^SZ6kk0a8=C|y(OcR+?>q|9P%k>0Nt?2Vu)wJzKgZ_pRjv7wR}AxzzRL+2ZvjH@pv)L1E846=bvhtbNT$mn|iKc0k^lNvbgH}6B|1!GqJM!u#W1@v_4@#??Cz!W@Vp_pBTXX*Cm>=8tMckOn#uR?4|`UDXy9=z@AN?k3W;%`w5YhciZuKz^0(ppq1W_*iWG7G8nu};S#k-wuUFQR7Q{S|H*WLDEiq3HcPunghDZoF!*8*!w_%6l07>&SkPyX-C7M?-PQP3mCde{-1uXpR<iDH@0DJRGFX=0$RJF<y-CNeHvdE8Hx7#k(5pkAXt;GJKt{;MWg&R_#rHmHPR|29FlnTfntG%U_@-&5MH@oZ=OgAs$$$cMRXh8=~jQCiFfbJm&~<x-S0%&=i%3{#ffK36A)O%yWooR<@e7q*x+2t`FBw?)&}?D}`~cx;<uc?6?GoVwJ%pigv=u;G)<&FCvf5CK8Wr)=${A`NJJpF(F?!(18^}@Wq2g_UaFvD1X%_Nh0}z1jcT6)ZlX(D}sDS2<VkChH7CJogxp9i1ZHGN;o<donZ^Nw0NQ`<m0FsRJr;p{U=kbQ-LM)2W;LF^da?|(Kq0o%wk<$P2Xe;jTK3$$4Y4#_-6ugERgsBPOtWngkZ5#NC^JPwgm$^#to_DR@q)ms^jpDRy|1*V^)#{>ch1rV!Oo&&apbRO(WjvF;vTik@4lZcF4ArT4_69kyy<|qnfPcXjIM3TI0qZ@b^w`*6YUQ)HcG0QV{nR0+$cbY}#^&AprJl;;ZeAUQAx5!Mx3I2UtbNFmq{?yyX}TfeoZE>2(+SS}iFcGHBT^Xo34>?iW-|O}ng>=+OjofaTc*l0xSwQk-OY0FBut(-Z!!oRH}yUcu!etF%v>WjyZ9q{brV9PtIf6=B(P@ZJLlLtkFu%(|-VI^1e{K)68NC;ahi<jGkorO=HVdOpw^g^F#+@kS*Mv^3kM^CK?>!2(!*9wa~BR2=QwVHO$nnNvWEUkayn0V-UOUDy>VQ4%6bRQwL%VW&UdE;L){&1`-p{eKoxwqI%{&FQU*N}`P1+X942qk_zo-?D9EJ*^u1J~n-p6A`Imc>Tu-+!cYKg>k^IXv%7O6)jUEcF;a58z%-B-l{ZxJWSjgs%;8lOoJ+eR5ofOh^WyFdSOR&7A5F@>zCy?KLJstSwko`63^E=Fr0E?3M_Re>hQK7XBy*Oi^xCIz|20B$#&D=EX>&$Y<Q|%9foga4bLxq<q~&&Xt;Z03b_5bNL1M^>$w938<u;;>1gtxV)51k9~2rg%<{NTE%F3yD9lzUit(BBK6ZgSD80Bwk8{3w^SliWuq?Io;aY5l=<<qUN~uUUhxSI0AQtjxib_VPLrC%@>XDREuAfepe$^A{FBKz3kq84z(Yg~KLB~P*_7qW22y_>bk6J${xIDA>B3h)=eofP;?Wi!pM&Xpkh^FL8by0{yuo6&p2G;Q??WfK_dK^&^#O^4x$B;!xS%D~!&;s-<rPBYAqJl|ve{d}8OG>|Vzq<v?hw;5KK_NIe7<lJ>;L}7aWA<6Zx%OSOR&uD^<be{bmduIW@y^=S9j<_)qo{{8NRU4pLzFPEi=9^eo`a)mfQ@&vbXEHg-FUaR>v*9by;qXVu$un7hWkx>ghK?nVxUMTN8l$uTSyU#d_zo8%oo77OzR{APU{c9^Da@fsw%uAHcF-8&NPeA;n6|SD6dW^iJp#+JjMn^^~@uo)hLP~lA>lVMTO@Sl|p&=l)`y3w9W+Jzb#-_>?f3>s0d>poqV7$eNyf6hC;=hgGE>VA~{&i35K_iW>khAm7=TZ`#$2_3G^<xMJ0A4njQlbje&>I=Py&QAE!uHi^Ti#-6<9Icf_x<eP1Z?8K6${6rQka5X?16X6XEHIY@Yz>tkdiwEF70?A^JdSPkm9A;oMU_;q+glm1vKTC7m!XruoGtg0`DW3dJ&p}JD(B3RJiadP$)!;~1^@GCCx4C?5<LR%Q<C8FoMBRQh8G`6_j#Y3tkOw~DFvFsceFc%!0S#LR}@>zgun7YS@?5?D-EG6C=s(|~wFo9uereNLE(mTed(N1Va&Jm~JNJ}Y$u#gYc)+!EWi4^gpc~L^hIEXR4NM%$qdx|$9;RgKSs&rJzOg<84eC19aVHa|^2w)~oW+b0+)o@E$$kClVx-rhl9O8n4At@nAX+gxUp#pM#&k<oWwi(fbQ;<b{|7cf>0|p&gJ(Ud{w`{!?2bJM4*QE*p^-p3oC9-Swr2fX2fDRyR|Ck_g6+9>Q2cbOxJaM?B{zJQIuXTGkOg=FCiIr;`z8U;x<&qsj5S!wJGE2O~Ga(w08Sg8Q*QhYQ=bE}jxA<8-s6T?E$w>)nlX^9sVnFW-dc7KNN$+9wV~Xv9?iI>cuNlq%t=a%wD}4pbD(EBd&ZTCoj(!bK<<&3+l;r{SFi%<)2}+!EIFg51pRyI_RU8E^?OtSFaz0@-s(6jY_z;LPCi;;IjFK~Ew-!4!a4ktay>$({=C$em()H4%0yiOTuR9B<x0AW;xi{NbP|lelQX6sK_rp<MqUrAA9v%ZhLD5_0WK}Xq+n<3H{I^w{fDRMa|JcKu;YIT;Th4`rj?1%BjdMtdeEGkNC*c~)gII}YUyYV06)N$?7QO!f<$K!E?^M~ZW@{wO$Qw-zl!}m=qcR!Fci0gWPY;ytG9?$q8d+8=b}K%m0X=b{cPYs$oaccOF_;S6#uIP;DQ;>c;#Ui;N`ltuqx%C?cc4|n_WZJ{0Gx_vb-$l9ou|)?d*2T2S`P+&xMqi_<!Ja!&ZpU$(*869&Ejp#T!LNUwn1~8pp>p<%f#89q->T#nPJw7a8dy@cj{%SK$D^>G}IF#J1nv7Qz<|^u`|O7Z?8Mu;k{M78RI|^rhjX=j1JA%mKN_8u?>xNl4hR>Xg1`74X;jdwo&g5x#)32V8M83XyE~bGdOEm<13}ZM&b{QsEpuZ=)c1Vl~y=R`E@>8nWoidP>~S-_r%LMtROVKncBnrN4M{x<>&EB;Jla;vSUJ$iPP6pOFA$r@Zx_XBz&VJJD2j9?iow8mymc+#%OiN$|(=gtF`#{?TY1Ttj!84>+LLDd+YHig%kz%jvnyh^Uu>vO_egoi+{f;A~OXt;kbl`uJ|e?y~-l&Ft2f~RM<`IHW5N=TRmkxYS28@_XB4ukqMg8M*f~?6a#UzdQW;M!myP{M6R!ehl@CfCD313keb;a$O57zw*O_`w0)o*EKmSpICRvC17wh9U`s2<G4`x2g1?@|Y5F|WcuP=1{?+SJ4El-E@zeEYGe@(A`ZB%<M6z)GMzK#4I(YM+XA<=X58hdoU5VnsUT=%cKnO*N4ADjfd)lj-NQ8U38rO8WDn&+tKHUV%JsYq7WPc6(Gfy31Sn|r!<Ci0lySxO39g)RPkp0;HkggOQ7|K%_U>8BxK9?8N$*r5)EtWlpU4G*#?&Px$kB+Oml4syEr=O~5STfH{=TQ&&@Gpj_N7fnD*dgA^-l@s@(3cH$PfYo@_5{oNwwJ^EtEb}&Z_T}5BwLYPlG|xtHN+jq+1-Gh<U6di&wGAqZpRWq7a~-cW63M1k(mxuPD+yPyU)+c>=WU&EqJt1)T|#kBcyXX1)CS&op2G1FZM_}zE-Tke$yCyS7-?YN>ky5-d|dZ%7F&vc>C$@5tB|Yb;<M$ethlAD~<oxv=tyusjZ(&=UgJxAM6y!yq09MFyNuYFq<4B!hfR{v3tGeVbR5CDeFA*oPWwgr?~Srh#t=orUF2T$1-h^);^6<U#TfvFS-ghi^yyYIq(CeG9W+a=Hv;%(bMJxoXUQ^N+BBbpeXmpO88gUxT3SU3rogK-5Q5MjQ2NfzhUKWBPwY#d_(0&0Wms2>8Bn|(DEqavN{%KAey=C0->^@W>SGU1o>G&&<l<c{SV9A1*HI}`V$%zBr|Y|=rIsbxhDM?nw9wSSSnJo*m*rbeECUS;PaUF=+2@#vtH77J0mh`$dEC*8qj{r^%P*wg7r~Z23Lyy*?N&5v0*k`8Aqn+ZlF9?FuSw+g~FqT0gzexeusQ~j4~fJzR0ga@dW*eypR(>bbleWxAx~U(<K8s_0nk^{a;D=bb8YF8hR3BAp^RP1*bv6li)ImNk#?^gyz1t5EN=kX*M$Gu6kTls3s<d*)f(!?l;4!`wnxmHn-AwSa7&$n4lZ0rL!Sz@dC*&)OMFif&OqnnU&|CUqRoAuG;J{$Un!(VXY>da%e6+T&z#{fO>RTBxG$0M2WubO0_!Y%jgaL0eTD=46Lm$(}Ug$G>gWvJTWtnwOi_7Sgm0V`O=@HQKP3Yce=TD>z{t;^maEtouvVZ*?Eq(um>Ojw9rH9dqML1Z3vralPbG4g?SQB(D^CEaf_fBzY-ZLH{CHY<&cFoxMHWFxHl_DR;hrD_)lncTLLUv_D2$jrF=#1b7TXK(2t!>>$bUlG=$k8c(lsKu@03}4rt@AHlB(d766^4WD*)};8$1VU#;A#A3nJ=Nt;?IfFS+$$W&8_O9~z>vj(8cf%UygrVpf*&57y-`}-~{=pYG~51(*KuZu-$i%tKk@y3<CFzDRbEPh+Sj)xb~<CmYK97tR@x>;d0?txpl(873L^Cq{<yA(5VH?WO~&@pv79@UnJtIQCQ8Fnk@c`js^^`oKF6EIlrszK_v$RD7<ay`QdI7p8w>q<<rdx!a9sJj6&h@uq%by=goTBpZkZqfpx7Q!_J0Y?}iMZw^?vcqvSQ{{@4@hNs03oW@@rHobn*funK=n2njsW2iB5egla(jt$76{bRvQdy~IdG(EGRV1>oa1XdWt1z)VDcBE&R_w&hxx5M0wWkxxdbPLvl!8v5vtxWCn1-1R9`=)LSdSxsA)OL~#95RQy*Rq*!+=rNskHV8`+!Q&X{Oqau>}`i><E^Bl+dawNm=C?tc44NH}(759P%ZtO^==9V4XMqB#+H3SZDvWz$xzFt6E=%=&Rja_kdPb_R6r_{2YQv;uRU~sQ-jZ9wT6QT@+S<UlY;*pqWH@w0T+YTH_+jWJd9@l&F=K|D1_vBHVhM>1xzzU0&M^(sII!FJGX^X!S!HiZy{Iqn<cE(Lj_#Rvxr+iLCnh+G*|9Pn(F^<}<5@O_hql5hQy0o@xcww<^(6o=N~TLH0-qM}NZUU%o%bYPH#c8CXrW7Pk8+4^SSqVpM82knL`<PPJ&4=8xxFQrOU9?Q~N<%CkrcA8t%QOXpDuFS_zi#FhD=temtPp*m?ou?>=%`3-G%?F;3kaR$epd&d9JI7j4DI%s)Mf6#7*u~i$u1oDg6Qq|5kaFpI2#-u3MKlCu?^MtaN(>5obdWkR<;YnY#kx5uR6u#rN0ekauB~Tf5e=9Qo1OqwbQL5tA0GX^t$9*4Cvr*=oG4y(gVS*s~-W?6$GXSjmSSB@TEm~M<t;6vMg>-Mg^Ml)aBse}H6=l-HpWTKWrb$x>@r)*JQh1s2R@&#4V_`dKUnG}HcmYlm@~~jxn+7j5FN3k2uX{|E*4Cy99S#cI1%abO6yQPxC<6p^7-EA^0BH-j)83b>%u-H0we7VEq1Q60@13my<zIxV9ER4t@_3DT@E%>sXR5%i3xrXA$qy>Gnyfk=b+$UgAD#0S!c?o7Ov2H83MX^J*%o<Er^=RA%mtvqZml)KT9plPW(T;5&dq|+H0i|^l?h<b&B$SEq>9cZjsQi1TMErVw*RD#*(8!EXeMzB&VezndB^<|zKRef&+OrCnkW!Wcuajh*!C~!2f}1<sZJ$Re|6?-t-w^B(BncGs0hh9F(qsl{!=Dji81k@SYeJsz|Q9~cRkp4f*tZ<IJUNs@st3(%srJr{Ya9XfTKH<)D`3}iOLGgxfIy*#b}hV5d>SI;y_?v<kOe^YdT)h%03Vxj51+6gBOOp-P#&phS`k;^E-0AV`GUcbkHCMaRkUn7K0*tNt}_^P^sU`hydY}QAMQ(>)0(WKb0d~HraN(taqs|M7zQKJuNjgJ?`?qq6A-n#Z)%Hx6F_k-Hi{fRqpv|*gQ(IgmO2>K>6hI`wynscUS4jHZ!6DvIk1wpE&W><2-LN10I|}Rv`Jh6o{uj08q$LW=TMa>#KaAitKmDaEF5ak#`5mi+?yY;eL!AROiNnx*9d1X{RG1k260iSmNDWWXq;K=V*Me<PNR{jaP^CDvU%$?8T&XATiVGp2L@bHt+)|7kAu^Q&wu#Q6b1{eX}ne3tf}pgeRj+mra`-pQO)R2o?eIn!VPb_paCZT}mc6L~Elx4wfMf#Nwy=xgV!lMi+rN>#JuHoc?F3ei3FZO6_oim3|f<Ka538REs{ji^anpxk143uD%8zm0$aCem8c2+%p8D{lYSC#`b9e7=FOY^T|>ubZ#mAcOqNVh>p}uN0Z$2+jK7?b8?5GXS$%A!jRrXh<(Fj#h(<XZhgg&o~x-GRvN9$<X_ZW$eQv{mLaeyCX;*>lxhM=KG@-|s%Np*?9N)dd=g$^ejeS%7M*!96K`>Q)A>DLT2Vgll^rnHPW0*IhT`yqLpoQdjq{zB;Vl_<dXcyrYUBbh@!55CNUlsE^58K8X6g5VRO06+3%NC>RPjMfEyDzjEtkt@_++f}&DGk4?+Bwky0SL389l~24RxIsYwQq^;4p<0&A5{Qd^{DvQJ;cHKSNAJC}pEq8v^7;l&<0EI0%*AF`d5HBuZ<Mx&BvmZ&`CByHj42WAdEU-H7Zt#ZCUNANoWtQJ)-aZ_nuZLf3DsNJxe7M$0Dp88Z4`{DHRj-$Y#a-%<RWp|TOk%|!(yN$`$y>S5*Uf>9@210H15d^Z6^gtxgW78902mwATLuJcX7f58(zpQ^gQbw=@mU;vGqXLUYC30x$g^**pp^3GIo_yytk6v9Co*;s9_GMY{_#9+fos)nsdgoM&Uyw>75;AQYW&`MW#UE}Y}Y+O`uQ3+<3dvedAatgGYP2&~_wDxUsRcsnlwomIdA)d+K7TC^u5A?_Rl^eh1-&@NK&#7*ab3+OG2zAdor4vonphz92^+BK3@-fAd-tYeRY?9M&$`iwm+IVTGShy4IXAm*q;~N`R9(B;YP60ZokvuS1WBFQtv&|qZ59;$3p-hZ4{8jA$rKx@r#S7Oyq2XU3hxEV{Jk5YK(LX|Tg|{vcKQ!Pccvnh8Ru%kz>tf~#=A^gt#WN2?Q;RFabEl@T{Qz|yl=JBv(XufFJHvb<>L?6_3rtd=V^o8h;5MU_6iAv|2RHD{B|F1$S6o}SsrXaK?}Gs2gv!U$xj_WLCH*wuU%p@r#Hfsdq-xtEIrb=^Vua!+f6DI$YFmPStyct2N;UY@`XcSWVW6j$c%U@z__YPVmP35tz={RH(K(CQ?>@x(kTLcaJl_hWG%7&Ge3IjgDE6vi5Is14Po%Q7JyF*IA3-3skc!NZy)*&bA#<z+x3E^6O*6hFDERWVAyAa$5NQR;oV<Q#2&EI$OFx~jT<d_smM>Jj!;C_1^nKhnGhyXEL2yP2Nzg+7Y>2`(?0Cm3C$h$gFAPZd*nt2F$A${yA*%OrbP+^B?eCJ7Q$_*0d?diVOk@dnrk2O&c8ECxj~=1^KG~3tbag!EQ&miMJ6-*(9Q2qiY5Q>1wuG!mY{6a#SV2O^6C4NEU4UddEW=XI_xOnaP~?kcR>JawLqrjK*al{8kvjHjGXh51tWUt_1d79=jD*7Nd(N^7qy6G4ym|;Q)UXOGfKd~+b?og9ZN{j&kX%vP$bh>SmU%Cv`VSu%oG7D<9N>BdE>#%r^%rFRpU}ziS{kNW1biQoS2seVz~v>5WFNA!WEXgl>UrSUZ#)bQW{c=~edmI%fnU7>Pf<r0AipBMH<Lo*es6IEy&l0n0o@i|XVcGb=8Q-N4~K7J60n3pgbj#k@{VizF$4J3>Ciah0UOy6&LiwF=U|DMrC|24$Qxm~+zI!#1R=IiG^}ylL*A5x0ETSb^&3QC7+qg@N#>E2-vU<_Oo4b+NPF{_%Dl~@LtZkL3ohiC<SSAkznZHd9U7dle-O-DQQ@7CkR$GGLiS%-U;9_QfrS%c=23QZ5N55wL=F#U%__i<dgpmi2*>7SQUu&xc!+zDSms~!-;T@id-`q78`3{3h;zwLYKJH+j`sUU^wCCze=Na`7B4vR{-?w>N$71SWYE->5>8Z2=Kg1FLC#df`A03t5>qEi8tFlbFkfY&2l-;QDY&|Z`3ROP7@-CEwT@XIW2=Hjp!+=q4HDoRookFMSQKX>>=O#5mZ!n-G9T~4QgB$}2J_%CFC6|;>1^EyU75*b9)nAYQ3v*L;5hTKWS@W58TaX4SG)cPKxJ*gt!dxkWY<u=5!?}Y(f!c}0l{`7k#^Hs3Lud(1=fU_k;mK24qnU26z7#+-7~9(%9z#9@ljr`d}nKC^GPQ2RbwV+6-^zeS&6F0fNsVn7UY#k<h+i%lGG_%We6a^JUnAlHXSf6{C2$^rmJR&ewMhEu_-=&=m|vlgdHg^FAVE%)-m}Z^@fcwia+|^cNyU=o?gc@L4xH{4-ZtEFo7a@70LOcRD!OLQj&zwr=sKya>a(~0ONR05FOOZcIdyC>O4#w18)A_WfN(X%+&(f;R!Bm&!L0j!jo1`ptA-R{gzcf!x_OIM9sItfr|qs2&AuuV9L8X7VxD?OBr9YEV}wn*A5!kuQo+G;{UN<pz=VbiJo~(v{}am-W36rr2RNHqg&7SnNTc;kl(}>xCaq=4C^6AADv<O)zxTgr(tI|y+grNNLD*fD;6csZ9R<f7DNL^bzT@O@*0q!RzWQ0$1L^VF16cbBGTLCYtnIKE^f1VmW<dET%=^3O3o9PqV^)a(xjJ%6oieVs5FKs8a1gXl^{Wki4y+bO`C->1rnLD|KF~bC$xnXKoGX`gcZ-GvP!l@H<ARRbPIX~VG8}$w=z$y(qgI|;7;<R&mrW);UESjZ3AL<{`{3J%2p}|DMgd{E*iZ+b7Jf;=c+k0a9m;|O`Q(!j_+T**-IvZ&4)$!oJkD|TZrX|{X)9@c8v4Fz#*Yx=?nX*haKO;4y_HtR_Fw!fIL2Sl(rb+ID?Yne0{Q${q=gfLY8;ZYAS&JN6v{?wu~Gwuc+Wids!W)*_FL2!6T$e-Byle=n|xCz}GDFTjUKF7m{h7Q~U(&Ss4H2(0K<ER~>A9hI9OFt9rG0x%M$wOV?gXvK~`X;|;DRg&}ZR{3qrXhzCk(hl4h-WL82eecQG4sbppb#AwQXom;eSaGhKuUow_@v8F&Kj}8{gm0v9fqrDW&p;RjoF5;1L&gbA0>LUe^H`xjP=T82<Y7!F#!=q}^WOOB92WBRd)d_$byU0B|SJ3`Z%QZ(Z+>7ZH02Tycm!$@wwX94EdgD&90A-dn;3)ju{9PL9CN!9vCde#qGQ6psHNyRtUk_&$)wP_&tUgn#*i=A2%2ts7xd^Wv{l7-1+r+htAs7_bgvtUegh&H<uwJY#1Dj7Q32aQQoBk3xlp$TB=<um)H5U$bQf<X@?|j(Rd#I7VU!tConH%S<k@Lnu48;5xb?u$|Q1`3GZxiR>&ZKm>Zr~cw2n_cl!ca+>h;V8|_=M!!9rR?4EksZ!0uji@pkoA*V)7J|WpQ0y20^pMW+3>;Klas=l$KSVd_xmKT^a)@nO)}D5#+C|y}`=A?@YNX3V#cJMCWYWHd#;;1DJbQzii0Gv>g$>=Gt=E@^;^#DtY>j3|pnz9EjE?!cvT%hLIVirNL!8CZz;`nKDCscoF73Ac7mrXf1YgcNA3Yz<b=i0!0GhrDhMq)l|cKTqBt05*qxW3=W1#D5Vc<Pz#_+*1s_`5W)*%SFY+`3$DR%8t|z-A|fhg&AUC_9sggD{b?yp)33gy3%xf%YY}8q(~rfGhkOrKZ*P{aQmqa}qGdDu*J{wp6zv_!{3fw;i<K5(#2+63uF)MB9U!ZyjX>&q%`>kYk%E=iYNKK1x%mLHx_Y9gQp&?(Zj9X<CBdWhe4CX}^(G9Dt5C1WRRezj@?aH}^;$lPJ4e|rxyil@lu_w{yG>2!CK5EJgIW#f{Y+}#oH)5mh|Z=p)|laSj{gLrk%Qd1N1&CwU+@a)4TapgzeA5Yf4iIXR(kANgP?tfKg2l-wJ$FA5(5{Kde1<Y*~JhM-b%~1l=Z`N+r}}LE2N{-gTS9}U9c_OVN5dqeDBQj=}kYi2pp$uq<ki-Py_=Onkr7U+V6?%Tn2pT>x9&`g)`yWawU59%0(GS0!`DWI6GYlyNcZd2xbu1nbV43DJh@k({U0|_N=NJiq)*TNiOl)HZggN7k-3f&-<7r%-y4kYl4%V(+1HEwvHE^;yr@VG42!78+1v2g$Q5qVpPEkUa=4h1&|1c+;k@ohifB9S4Qc5ni$j#2tr#MlOA<n%r;3nNWegALz>0$lrn;F@UVIQcTm|qB6<_{c1nFX2N9r*YCC9<psA1@P#Xf`xRo6AKzUi=9d;5#hR8u=^btY|$tg8qO`w<X58JGUb>zPVn6VZMj!(&z>qpR&)Tw-5kW(Fcra->|I-6bSbvoP)RijHeFfN5O0-3SC=8DgR-yykTylfOxK>|Z|S2k`SpqWNd;WjyeI9aRwC2BCSK<Ec;CXb^3eXCv|0kBD>jBDl<XkGr^Sq2!Cb-+_En>Nz6hJow6sdR~ohZkH{%Hf32-!IKJ0u0Fp8xX0z&vyIhQ5uf*MFbM|!`}VERL<Ji!XPmvw{8J9lJjFB6z4Sj&MB0;)T7hEq_!y%iR%?l&Yni}S*5Ae8oAX=TT5cEPGyax!c#kaCGaLa06kNt7MYNo__`(dXx%aA0>3Iyu$<i)`|#~YLr1|Is&QaEzkxNy0qi-LLJh!I4~GI%gYtqT!Ny=~2Yq`4y0{&Xam4^oW)pe8_WJO<TdjNj!^CIq=eW2X4p2=8!1Y-KPAu}PT4G$V2^4iJ!wb=f#i@bu<M25F{>&y;)LB~tJHEAwhey)Wv#j>zNYJWWQEDf4MX}7P>#lx8P+WURi^F3?e&`lNnQVJh?C90`G3ERdCBA<P5HkEpK*J#=D*UPo(w8ok52w(C_D!1E0uvH!@s=Ni<K{nr0?bD_gK?_h&vH0pKW$Fo$|IR)Ep9x|zs^ycKt<!C1^d96IQ<SX@w+2vq<X#|v6%2xXONgIV(;*<s~+%}0LUS-(&@C=sdH<LG5P3FFPhkxcZ*6(puhAm?{jIe4>&-#7ZDqN2$r__rd@lg0x>QmBWXdO?5?TqCkRPNmUNa<z|50b7bZl?FwTK0t_sIiP8glV@i9@Z+s7iHBnd(Woft`WvPNVZVHtI~W*}*(gGYg9)ENQgfdJSzS&_g~`AbpcxlV#WM9*y!S37tx!_+q=yH#!$I&B!O2x#l2Y$_r*7z7*fh}%0$1w0kQ38-G>jKdCFyYja#{`$MLDd*XqV*KZqs-~mHR-KMOO>FDuZ${lx<6I>Zqe?b3_>b;LmE4;J85z02|HVoYaN$yAwLxf<HQ7-US;ym{2g3c@1Fsuzvd>m=VITYiSBpfgim9>YWO%=}3dA{2V>DdxD{G1ESXs%k;0PYX+^v^faH6{0t{v%(>nQah=&}=fx7$GAL8fmt`cH$X`JD@KrP0(cT^TBA=MfBQ@96`(NszPzIHYXxxI|qRlNpLmCxx8_Km#fn)N;bMa}}~3f(A5%dS)Rv{Z!=bCDtYemXY<5Z?RMcm(PNF?G`ih#J@1_-ErtG-(X!ZCW<U>8U2)zMW~_Gj?1FLRalk5b$=wB7RzB&PFqPqbwb5RIAEyTodQ>sur-L#hRO;{RrEd1xt{1Z&W}bIBd)|y8%r9nVb$@5Mho6w@J2&0(T(wZNw{nzh>>Dd71lK`mt5Y;Www$%@iWY9kgiCa>Z_}AFfEgzXX}Ih{8ZqnYzMpI28Q*yY}qD5KAmUkToes+v&43E*(CETl%l}Y=(B!eS8$|v$v%5L71G^)ORaD4XJZ}l&ND$r08<b^uFsSWX8|JCLV^ZrGs^*%Hb?EW=lm^c0yb%`zLNq<=~=mymt$6wkh>Ts!1K*BYc|Cr>Z@A|m#DqiJ^i4v1qEA1l)}DmqG<pUffYDiL=3&$iq&$>eNa>2D^m|m5_f@feJ3X3kAfSQj|FDw<5in<^n^roJh1AKc!7y-<1~ltG-EP@OXT<A5~054$zG$&r%IB%IWL*Y8t4(0)8;OTO(XtqVc_|72$nu^*0lf(J!$X}qEZ2XaWX08orfh=`-bNAXDY5$KR~ljrlxg|sRMBiLtfQApS1Hdyg1XmIWCxN&C9W<#w#PBoU(kXw~qfH06CHRzFHDA6MAuJ)?Z1R{G9QV@A>*G>BF5#k@u;oTM7(zDgmv*1v%WeJ!;3lxkg1|jWlIjd#6SYB8h7fFskZA*XHs=#HDGY+|#r#C*$4K9H>&cMf%{8kVg<Q9&Y*#*YE4~`rb^Xu3Fg61Drm=+BW8F0h6^e-bXg#_u77<^!OmkB%oWDv$Qg7AKmO1=F+XM7zrPUIKrLy9TevArUO?JU{oi?c6w1=+tovr$*BL7ksthzEiks45LiGDVzUMB!a}A!qw;C*mm3fb@$SH`lpy)d%jmVQ5djLV*g1RbWt!b2o~tY&*V&Tnw7!yPdfsA~Ak~+}a5;Ym+%~n&<O9$c#Nf9`G-asZC?l<j?2gbAQ@X=!Z1W{bDBjlaXk{G~8_@3#M;Zi8fj4n*-)jBQhO>l$p!4cqOVsAojgpKgVLg|_WoF6F*>UPZ#9y*>B#yqy8lXZeR9hv-UGX1oQiM?mL-yCI#0&{pdVqqy1}PG@igNG3Q3!$v<_r_-`%1E!Ti)~#16OIa$;|O1JU_NTRavN5{*|TsTx{=7Yl?vSnP-&{co!|5-0V;YSj#*ie=~vFFh8Q8XBZaly{{e0ICz)U?cN7x<C8B&pF=42T26&FWT-K`@D19J`Y`{zAE)BWVVEx3U+6!`_#p2kHp(!d)T~OAYsf+ZAWFLNLzft`_An;T9C5{@xB*2VKaQ|mV_#h%r&JblX67a7K?8D>l<~D@i{ngPuApF+Sx9AMZa~p3l!Ijqu_veRxHSjf6M<UL=3=^ehxvB7VP@oxECe>X`G|qLh0zwSf%L<5DgQ0e)hY?HWG~C&(rE!H;5Zh~uAxn3(yx$+XQM_Xg6daI;Ln`M+f}BicTIWV#;-k@zaxR1%n@YT5RTc@W1rh)Z4kXlR;>ezS!7<2(IhdXG1{WqSrpaRNHMpf06LS?YhVsnJ`&-l>URNM7u+E<0AF+GZEyc-=L;Af`eKau3Ri#vJ0KU$&|#(aSjiasvQ;`U4m1V6cHc>Riw`MbM^?NN5dzqLmyP%)pehL5TAP$W8R6T9D)q`p`sr@59vOK<TcE`r#49{NYq+<K&tPA6A0ptS3Dt}jS|?*L8xqZH`BQ4|zEKKdb$9~!%A=<U5NbnDN8mK(u{ft8QsxcT_>}07Hp{Ul3N#@(?lBW1wX>%>8(!r@ROB}ae68$&(-flZhJL;Z^W^?X+G(^UuT)jr>kpd>#vU>NanfP0kS=z8u!wbgr$D(rO9+8$EP|9!NcDm!o4;2#+bUo6&d)ny=hP(yp*+6*HhcrO$&Uv*W{hnciFN5G%>o?UI@IL35;xe(Qy5eM>Ag9$p^HeIP??F=YIUv0CPrG7mBMMJ!HHm;Rgc)zh(O{c;P9y(B=6cJ<fyj%UwFsb1kLV;@)4~Y3Wj{NB@_up6OrIMAjq0o;SqLB;q$QVWn3?`a!Vd>O4{O_sINJXJZvK4GY^MhW67UuBP}zF$hemiH|XyKp73{4X?aNx6G!h?DKQ&x`Y!7eFdi@#j4RachGFz1vt$f3OsY73$9Ryc$A;Gje+2TfnP=zLW{(vD5jIqD=lwG($fI74@lxg@dvMjCH(5*FFmz2U;|M+1vAn&OS^24L`lsC{gb`XcG((U<y*2-=*+)U(nn=A<RsxgcVCc`Rj+W@#NZx|&f<s?@J$;8jMQ4VvNw6Zn^!-9&>PUzDK&ZjyLPw+RDxGE`kKF;eu&xWIfmDC{L4*m|a8qdLgkzg(h+rcT^tibhDhAd9(XycefJ!r@=+>!XW2cG<k)13K>ot6a-O<XQHhYp5_gGqZ0p0C|aYMLiF5oBwBsmI<+^iV6dn;g&9;$5P5H>h>aohyC#GH7gT!hu(4yZ5Yw}+GP3wwlk<vq5*S=M=>g-V+Of8mr7GhuAYZL8+)0_33-JO%L=65#C0IRzGa9Z}*spA&nS-1rDkWYCpG6l+->wwH}TW6Qk|3@=*P10060!2O&(NXr8IFlCIPmBnzw7ozmE64(Uw%tEvZ^Yqvzyke~Mp>|8p&jzb1@_vwSSG5*fZJ-_PzeB(0a~WcRHnsh*6X9i=GN|1F>niSVTB9P1yK8@0Tv<;4TmRo4EB(>>qn)ANE^1{-EUU>Ok~Enzv1sij=42_GU&pIs0hrSuc~-g)=rMwCI9uhKpWy^IbnM%DrJZ%52}?^YO%|Z_H+{O7xc+6#x9NA8t1cb%nD$xCF>+h5owt2Cuncm#4~c^I9=vpVUulWFz(3;@QDYVjPSTse^r2HPvIAb8Ym|KE1*COC5A$nGlwAm&!jR~i`}}lwDRkv$hw%$i{!VOWhJ?tAnum8?t;x!V>%y)oHn{f=N79!|G*8X+$U~^<O?bS6IH-(1Jcx?V@eD{2;(1PZoX|h*m-#9ENwP!jYLHtBef7Rtm<?B@tHV=53d`H+K)Q@m!4xIC4}z?qCD`X=*fI!_R^9E6Kdl0(VV1fvur#TR@o*V*<4<@D`vG+9pY38P%cU_EG+ypF*5;e|Ms1qiNIEVu@Jq13(qc+=U9()GitScb6DEVj>K%S%!J`leeV{EZfO!r&?nL_>j!fl)kq4R}rT>qHVEy7D^6D%xShX<E-wHkQKx6s!QqgdDt-q+@FpYuD_G;9v$LX9o9N56aphR0Onr)-rSBz?t1BTXld~|?iNl0Th(@WXcwn$}LafZpwsS2C3dO+aL4GB64<7faBj&<{P<Y-x|R~1B}EmU_mA=|z1kMM~aV4%JxqzS}iJnd9KP*V*f7IPXCVaDDtG7(KM4DEc$+!oHmREJ#q-WNrb|I?-9dypaJtit4+R-;sGKY1`21|`d%++MuG2Z3r>co1>s9}PLkav)875JIZ5%dH=<fV5#LDjOyUA=x<!M@Y|STMkxg6fnu0Ja%AiRxLPJkzY`T%dZiPh~t=YcBrUgu_wC2DH;9rl2iL+J`vSMo@4V;$IQDp-&j2gj)1U++3+Gos<;^9v0~;cf1L9pbCs8`wzvn)4tttCRF@;Vp+t(n;XfYYexNd&Lo~Ruf(Dr|i6Cro{j*5E!F}0jpdtX}9afIF5!|kPjrzNrqfFN1<u&MNPH0BKxHHCkZrs3UsyHw*^l@=01BT_i$6*JM{36WF7@n3gx<F^%@$~XVyE5Vj*D}5@It1ZJIYq{=Ll?@&XtuNglasIFd^=8#Hw*f1jo-5Zr_tELSVm=#FT)fBhYSiJ&%ADMLsTxsJJ@m%vagZ?b;l9;QS+!sZ`q9j*mz6Yj0~#aDTfaNJE$9tqrN#@+Jj}Evj>f1oNkZU;{nN^jy=DkFe?eEYYAB3E1iHx3}^Hw{=9`#MYH>7#8!mHNQ}ggQcE>9mJ&zVx$68g!5NItA4Qqn4|H&d@gxA3JFy7F46i?IH|_#|3ezf!jYdXBSn3*TGa7%jA{W00#_<os^x??Jx}IBvD8S=#sQ5n!rGwV1Llle3UxKp)E6wcfAgFxLAV)oP>}a_4fY85u&U1&en;1}2SMx`O_o%FVzRovy5%UBd41S$^<Qfkdf7VrS>I+w-`naYyDc9XKN#1!_gb#KalN?w=S&Q0MH3)l2uKnuLWl8Vx%?2AmjdsGvB2eW~yt`gCH2YSh!w0w{BQ&4^8260KW<rT=8LVCx^X9h@V>x%kB?M=L+y8%Njzhx@nr(LdW$*atk5!s6xpjjO4$ev2?=K_of2*fTB~4k;h;m4nfVn>hEv)F8KPk<rgNL1CWa4m5BOSxysdto8$4adnC%hLa-ccqjAFDE66VYE5DurS?KtzBDq})2E{*Mg`>E0Gc<FJ)Wo@m-;K`|(!KWAr@wKTqpiiOg?i#0$bNV+M%P}(pz^;ce+gkof`F`jS(7-|_zXi}O2w?n)+qbstRWmh1IgOpc9m)%!ms0^5;gy2H+QNSpasZv#7vG^ugNWzmXW@Ka!T5Z3O&S8}vRX@c(k*tkcNQjvpoeX*%U|AY@bTu5GtYrfyW+%q$uC=$_70m_-#ni+Q?)OjWqe~5l^|8ZE(>7)wf99J32E*HR@K0C?=(dl>LPN2xQDl*X=uBgiPIYY~arQ0PRlGh_03bJ2NBGGjXW?#~-vie7nvZsr2n9&*Yc5SO!=P77X=zI?(^KB3U{I=tGWib=nwZx@+H5+d<U;w_4BR|F(!qypv~(J4`^=L~<6)J$kU3sD<P<>fAG^6iLW7i@lLY&ocgQk;So#qS4mLq65Hy${*RIpi)zD_Eq&9B41L6DyM2tcQwNHgl`&8nPvPw&5G%eS4?>T!9+4==j%`;XciHCBDML%sR9*jWusN6J?N*e1m{UoE&8}!ry8xl97fUfSiRIq5iH<d+^1M9K;CF!u{vw$rP#+1j?_rf&ibxmCIc8`vCe)&Y8lLY8tTgCU1zEv%BM(?S(Sk`mOb*F&lw!@)nwVo+PO}7--E9FDKY$Pa_7FjanW;gRZ{yJYHjGP!m<cmU@KLya6x(cAoisxn^F_Wzo8e{iH_pz&F2k;7bSU%1`=zojDhOdkWeuwxbeKUpxmW<Oq;0K2J>BTa6yQjp+>@lY&gfS!?;ZTZ>$zedv`rlZQ5g`Ao^(&0TDVdQ5In%q~%_`g$4)+yWqfiFQH1E&DSq{GM5II%KC+)*^9o${^c!*Pks|Jf)`br6rbKdHBWDaSzm-8uwk&;8#72u1WVp=*|Jn5@{4%zBhkQLz;G4ztdpre+Gdx*aVEnmI|TvW5XQmLi`-nUmoNiey3GYdfFfZ#qeQzKtMBqLd#ci(ieYrPE^Rzm8l?bQhA-6Crzdo5~>p2^o`DLZ=8ht32YF5&Ehn{3jzTDG!@yf&0$Xx%j{CN=HK3bs<#_~<hgbeiLm|4ihLt~bnT+6Y58NQ|Pqbw{l(_6G5D25I<(q#iS0VX)cFiyn2+sG+^m!23*8{bCwvJfo+b1qLbY7+@16pqa7l+JB<6SK`$JV1kBhjh1nUe72)5q-UC$y@G@ZW5Q#_H~+re;1+&T)B{?6P``}$eX^ZpR6}0;CnSNJA$&?MwxLI$_nFxV49XklLOrb|37pCJag(eXw4Z4RRn^?GA`of9O^WUBreuR+-(c1Y<)TA|ip?OH%z4~GQqJx~E0{yBSgFf@jI+lvL91zsVn0Y}s5S<FrpxU0!e(W}1U9g$2dF;=M*?tvP>dQ22>y)S-<_miURpB`(f!W76=tfE1*?d|iI<#Ydi@^7gd(1-bD>NZ?2Tg5{`BFWj_r=GDE^yq0lp2>-WTL>17=|Cfzua_z%&oKvQOmQ!zyhdCfFm;oR2AH|7{K=3=qP9L+E7TBdgtqjIBW8GnhWp{PjO7hY_O~1ecQqjDe%>t?@q72I|}{GV%duXek)(Ri8fHg9At!3RYfhDLnNcuI>Vj`s@51NENHq7&AHuQ$KyykN~&9eD4idkxPMBbZh!elZWQT$m{Y{xHMHFQrr*uR%+)^)PXwI6d|K8{pW|<S@&Z(Hmm}`U+HTL=w;~F+QilM(v3!(l|zz+DT>_891vF{$q;ps1RM4Fq^@}W7g?^aRt1irz(7l?!Nf?SWu;05;Y5`EO(~TY(%iR{1R1hAu544oV!w(=GBHd8B$AECj33KF)~q81cgvHWkc#O55lD>JS~Fr1H#UK!f8u&E5_>v4S{Ns=@=X$B0xF-E&J~eFE9zM)nAg$W>aW<h*Ij^f$&~-qIYw<q$a4cJ0F^wG=99?2O33vMDzU;4`@o&k%vS#&I}YGVOL1&%k%k|7$)?0F&18rk|3!*%cfk2}%71Z7(T+RHbB<@Z1gIU+MGk6{)qIhSR1!yr<gl4iCh}MiXLSu!y>R;(G<Zl*V-EF2XJ_wsYvlbvm$47w)id&&<pW+STsZisBx{0$5}eL72E)Xt9I+*aCRjYKRkf2M)M6jRo}~jRd0e;mpLv9UZhuo=kA@BRZ%papYhdd=vQ-))mD+^vts97SJ;iQ+GiT9BSprKe=zLfxpq+u7cr|SygR@acjujLE6I4HlB4^wgbv7)`mu5zkW1QM(VPH-;yb?m~D|!GBIU<eD<9H?^5e@b<deFy<Fb$9ga+w&Eg1)KE?`F(n`2Q~n*G6;@&U(Eftco=0iM~AX@UE7}u6U4d5_4LeKKEUnTTPr4t{kS7T;B*UPb}M42O4P9`aOEW{23)rP0SIJh#behux*G>1i^#HXJt2XW<iqc1QgNk)1}&?N>k^+GqM6m`&Y_>jdR25E|y3CJb{?hMMlkTo+-{i!s;uEg>&u2EM~ZOu*19;@+2DIaz`rwpx~CQHAjYK7ozPS00Rj^dKhf(8Ryzc5O@913TT<dTBh8$Db$b7m_dm++2>4g&WMkqNeEdy`tG-iHJe%w@+oI!HZEEk>cTX!)j6_j`@oJef`#wth3pF>Ey(Vue@I{rpX^SP6u_hG(Tn>rIYeZGL6TnQ63O0KkvPEkBSE_51wzL05IJ2$=J>d1oivmfsi72%jwY!P?(i=>GXz+=Tha|4TE_-5vD@)=-ybC>QDcb;0FD<Tk|bOv6=4llXH84~rUJBL&9KFu+p@K8YAXWs0yR_SWqmHbw|b!S(F$)r0fnA|h-!reXSgFej?{41vNDk!50q9xNF4cQaXQ<~B7^x49%0_22^Li9HSj%RD@p<KerO4jSo+ijs@ap2Qt=+0TQx$I!wPx;+oi^)EItZ<?+|hb8b``2;b+ooaWXt}<WIK1!Z8^)AfjUd=#nXW!c|d#ee*@Oc<K9wG-c;Xq~JebY&vto0yrVt>r1F>KAp`P6pXY=poI&{9fmdNW+AO#1iDLHQBDuEtjb@)Fj)i;F8sGS?PkaINd^_i<shbF?AYwL8rb<8#mv`2h8a}(s?X}re0hoAJFRY|ez-T*rXkg2fSKTv73dUhxa<X*Ph_GRE@2w>2ay)qmMr#U^EHV^+R1@Z)K0W^9`Qe^$R%W(s4KyS2}Hky6p#qUocm*y2q$1JHv?oXBskoawy`~Py<QuN11EG?irD<(tCnF*6zqxXRhl3PkL{cAla&!wiBrHye0S@qAt!$qY2aZM{1Zu%fug1S1S%^bue@>N`)UtX>g#ojaX+94K%|?SaE}IM+-w6&TwCL&>$<LeYFd<M%ffBonvC{TSh@xBpeW4nBWP==0sMUoHzK#kA|a91gr`!>Mj-mRV7Zda50ZCc?my4~HlDV?R+29f!v13$Lmrokaaf}0nFiKP|1?suJ;c4x8I07)P4!wWhX@<=QN?+kX>(W>2DDVlqG$U;aHB<E<zv!U5o0=JQ*=wG{Ya2_m+oNoJ?R#`&Bh=ZVM*EI+mIp<kG+)6UukyweSoNDgGP2?3ITe9;s!omfJOzuHji=IVThaR{elaee*+QddkU)Qds#@RmL9+9FKgDtr5+(Z-R0q`@RGPyg{U=@TeyULL``fN?8d^`iru*2Rz@*`&yy^sKK+9?8^iRw+-(P}+ua2;z_}k9j${QqATLa~xnG~)1!M%SduOR0q>r(EI}LIKno8h2&#9T=k9|R%Nq2~_l*tx^BG=Gv&sj|f{hvL0=R`*K9l%T|*G8*l2`@;Ft0Oxnen#&f<|(}dS^lD!z3?aduh9yu@tca6QbpWe$o1JK-gV7DU&?lLDXLRoT^FWAGQTce42DrW6YyMJl8x=+So;WD2#RMZqd7M!pkW5je#A7b_xlb0P>HMMs-=kYN-V{%m$!Ivjjh@BerShoM<$wKOQ{3z_Pl{YaZA=j+m$34p5Y1%@SAt|!(Yx_hs69M=Q+|%DaiEzi-<->Rc!=tq4OB^TdxkQR?hUGes^JGTqh)kJ`tpI^@qRJO4~CA!YgJ2unLah0>uoF8+>%iwq4zVv*DrD=&$X#Mpk+M07Z=i4b-jHkG#k?u_8$_5!93)5*~8_QK#NbKPs<~_&3YxRh_1Ehd!+5aFCu%Q4*>fB1UU`xMNE3^)u;eZEAH^j_y}_u<>l4#>^(!0kC`+j70lW5PFuhJ2!}3QD_^?XM;EP5n#y2h3W8W*!BKz507x@;i?G4Sp*LLF}gQ+Wub}Q`ajUf(<3!!%F>wA1Szt6&8QhL1MfvIjOrXqW|VQ}VNNUSV@7fO@=b}oei%{k0yO4bY>YNV70qb1C0DRKJ0<;nRvH#RCh2dPz}oOVBi?vS6j1Y3pe8boj$C?BGZfinEb>&dyDAHC{7c35;zD?n@sbyL8VNy^v%A_0Jsla7Tb|5n1S8*3Q7zr2yNZB~4YXh4?j~xa?xjHAK<qm4TjPTL@B)acjY2M2(-%IROLOs&Pz2mTfz|@U$Y9gT8>G!EoiwMej3V|mImq#h;V{fk)1Tb>vDR~+nox>4ZmAd=grAzolHVflxm^`SIDhgDze$DN0uzXI5BBxDtKcyMQ(#U058-H4<R6CYy!BNm+m5s>bq%Hs0;ddXaOZVw%(3As4dPcZgX-O<m`K6j1zK}JukZ%>{!;mv>xsX+5V>yQLRNbW=!NuL(L19}Lx{bgDENq@=F8cZqK7ma@hFBj3F=|kl_32ds&@4heg|#upP^=wupwIcDYU(q)dDH=74}M(AkxV(>+X!-CR8fPosU?kST>IpAD@ZfL!}Si4D_b?;Pd#kdo{|WdC?X~og8NAt<5S*&0V+ylzcxllRY1;=m6pi|0f0~$qT<?cj;9mY&8UCPtH%adzvli_bQ>K4ejThzFdq&j4PKQnuo7qy+EOIZaLo%eUAYsHD0)rKALD^8&#@e2wx~zmMOn4@{hUmsxcSi104~sK6KGXw|D9pX#pNvM_yr{1-Y>xHM}NGmz&m6is6l*=ZR2$O72&E<vovF^@|Bp&yemGQYWVw^#_Q7Mo_LF1VZ=DiNyoQe%}A~(g;PGN4*xJjdHugy9qSx-TrA0;y3tzTM?2%pgrnaoNtut+Y^^JGy}nJH%@uXLwunI;x-UeYNfP>Rx)jxqV2dsE74I&W4S$2y0#1A7pH&M6Emshp!s_yvKBQ}Canvn)*SOpuu6*17b{2QD>!}gNly)B>QSRPS17KT##I_A$5a4moPsCy*eYhA=@1_*ED9P_Ol!T_CU6n*e@M{uk7=5S@QMTg(GF3F9KG*!0yxq%Xtj-R8d@>2v~z5HwZ<50vrxn#D0w<Z_43aasY~qJ#bM6asO5?e1QE@_YbR-Tf0FbLQ+L{rr;a<Yy5&0_t#BA4ivK>`C3r%T20s=Mfc`})-MM=q1>V`#z`B-^#6i>ENO|qt|3_un*AnK%&7CcTc6VvrbC!t8%e~k<@QkTFBC_W$Ue5z={uAsN2`<_Lb$|qEsD!CmvK#hZ5u>@rBvefTLVAVQ!AwgkT0b@@50Zp1w2h_V={q%#Vt$P&)T!bPgMo85naCW3vH5@}yfad}gd)*WB?8yrX-vkDJ)CseRltKUz%4XX8Rq}Hrb=8?qp{|z1-i&K-iQMk?&7ZKA;clHpzHdo>ZqwT!^XMjj#bzBf#DH%*_?ZpgA;IgmPO_6XaP0dzmg#ayjcDY*2=j1BT>IcHZfz??L}<fLn&~0ol~C8-1YCNoAApOu8xcFSuH(@7F&04@4eikS{wlS6ep4`q%KOB#alD#5o>Rp5ZlEPN4n+J7E=Pzo&q7Qzt1z}7YOm4ygd}7OhX4eEKt*>33&p+_1U{RyxbFIBAlM=?}lF}6bV}aIoT7@Qiq@6%Sg5RZ7Qpy{U<1Mp-g(wJi0QQKbC~@WR6N&DpwK=jU%bz?3S(&oh;$fOWLY!e`3uDD=7w-zeJ>huO!2OfD5%6>*@l1`uMER*TP?gl#-Dw*TP3jm#l3jYMCz$2HJjpmeM5o?ji4bqIe^fJzn4xS14f99?8C(jbS>sUpOraO3F4m+Owxd%=Jp{NMUxQ#P%OpLWDjxrn><khIZYtA;R=Lek%^5n8Ztyp?WjAU$YVz1AoiXJot!`;9<Ml!N{}a?So=p0vHc~WzJli`9dgvP7o?JLqq#y5ts%m7{tlbC&An7XIMs5+rac~a;}whAf_jdflVHVp$5awIM8UTE_RZ6-M(gpdWcP7Uu!vt)FFRGBNBw+Xq^P?|3g8^VqXn`_UVxpg455ANpOTQo?Rb%c;q5MfbCAvI|B0HWek_a0SdhkO;{ogP?$mlA+zCWEEVW&Pv12Z`1QJR-kp%z6Mztu{nH<hSjQ$Xo0qEIGjxi$%u7VYa_jW0l^6B4U*$z!*gF&#>xNRk{I7fy(easu3mZvV!1AfSQFh+)QB_!%3q}Yg02u%@RaXnxHI{2xOo}<;BN~Nr-0Eh;Harz?_1>1(7Epo@pga@ymzcrG=_m&Ii2tyM;>=Y7Dy5dI((s<kA%j7+?i6E{z6kUCke}*Qle&+1T&mB4I5$xIr*Oy!K|DeVi5@q;%V8u-zn-Ab0Cw1X6Aro4rA_913$l`@a?pNib)<pa_I4WXHUJxg4eXECa6FJfa+0QT+jm%Q3fuETQ<5?C@`U4_FLZpCz?O4-Irm+}V(G>!ju{|wOpDwq_GhAgI9}InIN(GzMhjI3XPOdM25J$A>Vrc$d4jVC<3R+~BN<#dHKTq-03$0Vh<DE!QfG5de1#6E)?$~#Gz#W$?;*EAc>P%m8OW=ob!{Vt5du4gq}#l>&yfjD*T&|jz85Vesq`pS8dTdS{&2ZP`X5MX2_2rdL5zbGh{P{Rz?{^u*Hr&9x(yGGvaQA&3S2&{3q|k7xnU3<zO+-_14;7R00_ajYo8P0m*vID$9b;026R|`*g=>h0t#1^WvS{=;GWNVG;c2OL7T1QR`n}F_Sq$c?-EMAQWc0rAKAcYF(H?~nS;827lD@~j*JxckvxRoC(LydW;~_OBw-&a;q;7i#1=p_oAP=&kYL41JeOeFq1C$1+^q2xsoWE|(o3A0@S8;)Cv)#lNTA!K(Ldw_x#ur}3r2NEin>rKo&kx4jiXyjn&3y+VlyqBuGIPYIFydpB!HyP5hMq%DF?05TW!DQ{f29V^Z}>GW7o|AonhKVCPs#uCN#D!K<JkS7GUdiB{GHd!XpN25DqAPyc{4^y2ZSxWYUY3+!`2NmKgB5PIg=g6U3+hVHAaADAXb|4vkS;)?s<_#*w~w>fH7W`AehyKxcJe;;(53L(QRb%K@)8Vfqk^WiZ90W8-Fq%TB>@M;kng=e$DYKPc%Cbs@2w){F(S;oLvXV)jA|C|O_qo$v)`4MeI8kWU;44+b=(bdl-DFh>}H{XCP$GxHqCPAC<HGce<0jYKtq?D@SsHVsx5xgbCte_Y00HZ`KrU4CD>Q2gJ5B8~_8H+_1|aWd^XCQS!Ae;wjZGvXxd6mi1f+au&ruPo`ETiq#E|Lj0R>`<sLqUbv|CCXDD%HrKe&?D4#`ADBT$|@Y<J21P9yll|E7_<Ek;w)0Np`ma*Fy$B%!8oae!di||bi$9Y8y#!WaY+&tOYG0T7XED`^gldyM}qw4cFSQCzsb8DRqbJHy<m=~SE|;;T-e;<1^YpHe|*n7IuPbL#Fv9CSrEqjT1DUo7h}2&T{{?%B6yc8;3DQ9n8Kc%S+yPsCMXZPPsJl0D`<8Z*5bM5jMPrZ=d3U$9$jw`5`k0;eR@rQov_4%x4w7m5k2YpZB@F4qQb=I#|Q6!g#DfvCy*DAK}9!5H`T~(Fb3p!PC5SsHLsEvf7-pi|Ja6L_-wy##>wGese}&$u27EfeP7>{TdJ@nx|R5usH!xQ1;F*;%FR*_V6)1U)C~QD%9Sy;X>}Bk9RD;$LkIk4daJpYhyN8Q9px5qFdzk~8VfR?WrUVk$%UFEs+YWw&bmdY3`Rq$DxG-OsYiNhrf>nO&?x9Ch2MZ~EyJJ0*Lp=q))F|1Z{cWaSZ*Fd+*VnTFQr_b`y=051>rLbz1n21OCvUkcbD4DW%CZ_5XteUx<TgMVA16%x2fn(Mnp}`mRk%#Uf#UpIj5`p>L!c|UunL*DYmvNY!;UFjNU4AJqg)N`cD$EfR*9YSCwfQ?I}}3zhS`xeU;ZLIvjwS=^O<#1Dh1_O50xB#=Ic|<!paz9U!}2I3V8xxCZ8=U;Hkt&<dBrF970Z_B6gUh@L~SZrhu&ZHf0T$R2B)SKT+bCWCQG;lW(HaNu(QqL$WyQ1{^cJx3Z)oyTSpz(TPo`>3vuLwB$P)6n=5E`+Qpt!s_NF^V#OLab4g6J(qx+=Z4%r5*n1vXJ=laER1}P5h_fFAbuM3WAi%?*m|Pe`u8&3s1kQiy5|ye&>Fqoi0@n*A<;_bz57A8XdojEukB@1jgp(Ini#JG?31Romn$UeKGWtnR4(jjoHq^ptVJwz!>^(dqPNa$ke#~+b2LX67w?Q=NXhRlpJ72o0z~g8iWLx4Vo6+xlZ;xnKE5_K~4j(-mWr3aKJ066!<OadvgrKJSO*wjcnr>za(aCj3j=|D0Z6%R;=Ne3tzK7O(@01Q=Z<_F!Rvk<eAc>A|P2Mryj4&*2dPjlNB7thS<S19`DH4{{a?p)WfHYQKdaBE@*aqms|Dks-H;@65s5`@}lEI7ogcm^OT7hVMB!;B&ee;oD15N1qw5i9a~~=Oii`p)g#81J2|oY0548+gqAi`l09u`<14BUh?3iETA4BWjsKQY2sTB4V+Wb0xc-)T5_&|ySfErQ3A=t9KHb7XrU~<bvsvm-OTn-9GKT*eAI5nb4Nt?QpHM5UipdNz6t)<HINX&~<d}<Suq$ERi>vV^a;#z@F}G9HkV+WA>?*$Z*J+gw!pM!*5Z1N<2!xI+2GKd4zWL;xAdgJ`@~_NCpYLD5b>Rg%2A8RR7?Co0Q)E){b$4QzGsZs>oJGw{1tecfvHrQ5q5CMb2ql!5(O?Y&j0^A(#R|e+n!}C9^Hw&;A!JAbDJQG;W>pp`$%-i?u8_a6>emR#Pf8W!vHS@Ku!Ip$e;V(QL&r@R%PtqQ+yx~%_1J;Kw-*1RHnN0SRHT#ynOSgll*>LP{{q?hXNW!x(%bDm--$>YOukj3#G7!X)DJfgIl2~3;3tyq&}oS}+&1D2gul>q0698YE*hy|Y2(M34h4?g_6E&6in)Q2g00EFjBR;~5MNtfL@3}H|5DXIksr#ueuk0dRzv_UXrk@iw=)z>xAZHnfLDPQ3+toEEI<sli_>B6b46#YQSn(i7`wdNEC*QsIyt%!1?q~#lDedEk7-a@hSa>2xCFtk1`D96+A$DT(RPN20ZPwjvSzPg6YGFya*m|vM0C+T9JM7Nu0U6*e`Tz^jd>Phus&p_rI%1|8wRdNR^jM|GqQCQ5N`0+-uJ@0Ryx{*80Q3dV4r~ItICs9vX6TdP~3>+Lnou=Gc5h6BVWFRIX^7bh(1%=8^Djo0oug@HcL<uLUV?20M%5u$7NtFRK)~P^$IY37oy$`coX$Ig$@|_AZP)q<ZPXbaNXTCt@-n!ybyqCC??bSN$jj@YARv<$stChVo*ZCPTRyt$B^JD1hxbQhE*-OJ@P*!`G4J0e$^GiI(;#UY#|WPBX-aBR(qRne*&tCbtq@$b9!u!bJ&zexBN$nrNWbZhDhE5e9C7VCK0JKlHTj#xDdF!w+c+!cdfD~KpPNwte<Y5o_QelZNS^A5@Bg^V@gx&v@yAy<7D7c>5kh2n3DsZlXfnoi7#sFP$vuU^?}`+Mu=$tzN}hrw!9q5<3!DsH@htE#>5CyMEvsd+*#U~)@J#1G>PD`2<RUJ$~*)f1%^i=2$dYczq97JjI;q0V7+LRnH80%zVpR5VJ2_?T8gY_VPA*O`CuVE_-Ef>)(&L99DeS8SYcI~MntXUX#t~JzMJL^WX4>=8HQ^t-XpeU2n;D|2!bcKcd%d>0-H$S4*qO}_1*j!<~-NkA@h@Gxr<9Wjf<vmtD__G6ilFP?r4CKtg586#Z*(F&dM**>T3(hFjn^vk&v)e)hxGD4l9z{9(<d&lo1B^6+zkJ4DjNFBS(C_<2qaFv%p{=*@$p{VeN82;<n5(-Z}|{(daBpZuOC@IIQUM)#Py@u4q0z6ftOr!=)pI9Yx0DC<qOUHVwqa9x=Z6G0zhbiDAmxj;Z|=74V8kvx>AtRwJT&D+*5`mGOeNkLrDae)P6oV}D~*FHCgJVMPB}7AZ=+*bm@fWXsKHP@v6nb#bK7OzAqg&#nAG&NhnCJB1`Ahz}$!IVhvBswfqejU&4F^-AZGWw3v!0Q8oY;uUB_bS{{ixmUqwXxehjU=E1UN9e#<yPqGuS{%*LuGgcf;^qbDroAh8kEr(B3ucG_b4*y;N+^%$R-)HTs3uRR__ttFQ!zsMyQ|$Km=rzj(WQf?OW{r0JwFif|L~iP-;hhockHIPMj|+%)AtizB*7In>&@H;?H&-aCh2|H<tm`rWdIP|z`qcKyRY~O8sa=61&rZge-hWJS$R&KgI)=-T&PgKmihbyUE((lD5C>&n(__Uc0#O0+oIHvyz`iV@hnf#@sMZ(npHCz)w5^3h(Q@crXm|+AENI^!)t;YxdammKVEU`n+tmfG@NqIcMj3zWb*-&M~v$*p~0oQ8=qDVAWelJ{XKqBsgTrP14}flO)Kre#%O#TMXX&Ja9Odc-)CRhcIWjIKmNbzaAB|UhcRU%*7nS~gc8Le8Ukz7%Kp%qAxw>P|K4q9eFqU0O7cK|U<&wQ;Fm?hF@XSaVgOXud#>p=B-kOKjV+5a1jE&z>>j2V-0H68V2^BGcd25Z&taL7#rrV5KTSPA)nSFZ$esasV<V~z-Ht;>+y1a`EzMVam1p#pEpcc;9ZFyok-I8;s%iJS#F%7ou){^!`Z^e}0_S#G6&?Pdws0BtM)(TdQsK$m=#wI3a@A<ioG!i}RbhcJSH%mm<{1LZ1SOuOvN!aTDO|`PNLO`OuO~8-HZ3}_@?6{CA~O)N28Abg08VqX>?{>To2$dDj4yOTFTIpZ$zd8Za1g-9$CIx#6F3-sd-?&b9!BYzdoLl|?H8Ox@yPEEPv&sV@ai-&8=0i?K5NDX-w<vBm%0M$k>{o}x+n?DsqzjoiS;3FEpxE}i=^LjhT|k$eHxkBO)S3Y@Tl7RkcRF`lg%cn+K8gsi^ipCmFz7MV#S*e1Iyt)9<F~*C<Fx=#6MCKTS=E|^GpTtN`10(Nx^k=wdr0eh;p33q(73$gyU@qfYsh5yG=M<^I^e(A#5bVqz@^L$pQPJN(@#c2R&s1+XBj6fP-`LFJIsZ;P8R1F`zyHYiMYvSe&>8pez_3oRXNRpVOn;f3wR1`c?4KES2~ZG{lEM9<c`T+ynagfQ4STAJg>kmG}Kn0gey<dwLU;)ay^kan&Nb32@H{Zt;%hJ%o2qe2Tw=p3sW*(S?Ohz)M%uO<yr2!UwlSe%o8ZACdmPGGJl7IVr$zj*Js_3g|Q}pa9#=<YQej$RoB@v~;;d#wEZCsBK#G#Qf?)1~PnrVduxLmLOnwaLI5asJc&jJQ9c{`4lCdbYI#;ie<SLynYhuRP%Vzf@AC2!x4K2k5(?-=yAqyJ)PeVGzU5p=-pjF*(FEwUyObRhYjBX1F}P2W4X9nS+b_CPll4N#*zsWgUQ&Y9Y~+}A#dHn*G7*g(~_z%8xHPmUM<|GfyG1yMrZXmtjxOYQRen@`%s*klpk%dmGuUBSz6`*WZw|G_*LKHHUaxfi8crFs;tSWpzgC#?853*s^6sWQnm9Ok7ZuHcj%!U8~W{#%b&hj`T_;h8_d|R=ff<KA@Yd~g-3-5dj<|6pV@6ydU@mHaa=Yo330KHxVA2O?J<Hd2Qx@F|9-m7KyK0Yk$>2e%a{155)X)yz}|f$N1W{`kN9%6Rg@@gVzjUxNOz$5J3AL)xg{Aj<!ZO@F^g=Mm(~e~KpM~YXoil_DOnq!DQEJ-k=SsNskkcvAq;lECKX4b;KMa|O(!vSTBrmOJ=Tz1WO@~yKdP1zMcpzTZ=dleoOGJJGG&DQRRL4O0SVP&xpX;6BQzffPOKqSWT09L^g$r7)GDULpCr-^2LFQ0)z?LOnnL}j4s1V_4@tBw^fQ)3ieZ{>U!29L&KxeW_9$O7hW-#xWiwQ>RrwVoJ>8!{yw3ItlSm?O19m!a(RuOMfu1VEHeusWjNwQm|B%@}_Ut2c$vS(ujklCETH?l)@J=jk##%d4hzJyIop=DGg>i?ks*_wQiY*EN{B0U=OcHr%{$IfB6M(Z(9MnC;4Q+4d0YD7`0XxCkQF|+IjZ<5E^2$YCw~LvzV?{5!KZQ)Z5#x>r8D5qWbiLozgTW_{1^a>0>j^E-K{S_xevd<Icu4_aRfre_ggzNg{Dw42r!|JrRZ7_5p*c~HWbpVmb)Ew}mUct|&!JW{#W`DWKN+~xsk5n&H%z)~I;A`gl4o~S&uTdop*+f6hW5|yO%0xVtQc!Hxryh;)5$sD9ewYe(<21vwgg-zF_cV=4Sa>$0<ZcU$1m{y&sqYWAh|944xJg#(WD@Fv0W98$@^MC&<X(ZzLq}V^e(0OI|xCu@i`ZmH$>cV9K?t3K;yfrFMC`;H|j7=_i;F8!Vxl;vpT5sjtOU2Nbu?5g<XTTwx*c@b;$O4!87Nb#*``B30n~lN+mNGq3E$Mw-*;y2*0iiAW67~UJxB%x(}R>gy6k5f<FQQss6Px27!w7hCKRs2ffkgff|Km^#s%l*Yg3<vvW8uzzz+{dH@I@8iJJC)xhqkd05XjIHuZlE<%{jW8p)w9HTW0R+df!cRm@~w6aRbo;z2cj0P<;f6P;bnroNn&3EyGo}ZO>Sb@9LU=jj+awWm4U2_`%OvQ#XU5kegU*HsJG`k2L>Yc1M+U@o!E!6?TZ`hPZwoq+6I&qs^6wkGv@>P2>Rj(Y>7}B%$^xN4Dp!E4>0(8ndiFXEDubd8<j$(HP6yVj(d%}nkXgYW*PrT!~xrxoVma=~rkRc-~w7xV?DZ|i0Yjs>7yw^{PBYyE}qbW37NO|@vB)lM<P|CI<1)yOs3Vg;U7e#c4?QO-tu~7#R@Nf7&hCZp<&3q7pERndJ4N@MUXC2q3G)7nx?Q9MQnCrBG`e?3;Z%@abjj)`c9l95H%=DNId|)?jW|BN4yse_mmi1mQ9NOkVD6||=6h!LSFI}a1T<#>{#=nvrg8_{p*Vr9d*k*CA`5+l#)G4;R)|qKbv=X?A6lRMh%P4Lqrp+nkP*m;prE+7K!7T1NYKIW%P!VFY?F2;s>ojs}&XY06Moi5zr4Z+*Y&9m+l1J&7QS~O)EG|elZL7?@>tK7IvxZCW1E3mJemD<HNroaO;tFL8c1ZuKqIg5eq)KUMs^2l?2)<^_v#EKT^&`zr9o;EF->KAt_FVZ>uEcO`#tp2U=@h@g2Ns16#DZ-f`{+FeI(7xxgsK?0K8_DKZ2YD(nil0AsmDc8E|NDMR2pb8h!k5&lBKA3`Z7wh`^(bwDDCg8j8T|vL$toZYy?H^+fbdep~lYp`qrvF?t#8T7CNbT|0OtWc(}N#G=wu{03wxIJSMwAYE_#|p9JVJStbgXIFn59p?I_|<aJ%u^1rAplR48PppMG~#4R-T?qvmtH1mw$*_)J;rH4PkMNAy2J~ELuBM2Zi82yr7Dv=3_I&Kbb&syK0piY6$+`y7)?6-JQ+|r7`2zc)Z!a0->Ca0qVhU9p~DLU3$mDa`qOQCJWmMcja?;+A*k%RPInt)_c_ni>8OMyj{>XL%j*xuWggk5ROQ+K^<s!w;*gRMat?;4f87wbPP0YONzLK3GxolRPN4uT@d0NKaYc?15?NxObo3FY?73-zq3INzHJYh9A1Ag^TcpI~q+v^gy&D*`=8^|vpLK1`y5L{ag`+3c-A)M0%2>rg)^700|n&U&L72bqeM>r?qCwmX7+{>vT;bZ)GrD3m^!Y4gun=tFL%o@NeVH{TbPbSW$A4l67Kn$27}UtvHgcA{)s^Z?NXt5Keoe&nF9X|_;4_F9hZ&C!_=X)b~hCuQSsn-aFJ;f$m+)%m2=e=tYj^?jEA1Wuhd*|A{CX{o>)Khs@0V4sl^eOsB1c%j8+RT4nOdLdxUzz@fW<HSfQF=cB_qq*|uVVYUZ3BP*wf8@nyD9*7W@>ug6>7fgx-OX|^zT&pYCi_YCa)(2YPP~pq5%9dU4+=qPOF%zPtd&gA%`a@Pz>>P2lfLhTSWNF=;Z>O%mOnK&OjKLq>5N3HH6*d|v8jnQ;L3}7`5Hhq*<bBVq1h~VSo{pig`-7IJua((O^pA1cm&RG0L&4?H_(#!vVkRyxRnjt5gfJ~8GS~M>Ict(T1rBYkWq&<-!w%AS!~Br2}vH;*86R(BJ)pIzIPGqmAoU99O5Q<sP>I$rQd`ot_-~9=x!DKYiAFk^|G6_?6P0{3Zc;6;yqyMdoY^SPvin(p(O%9%-cW`<l)*=<wE>#4%Y+PFkoe1%%AiR?RKFTpv1GCD(<*&P}7m&>l)esx|%FB%aqWJG_mGw1c>csbjKjTFfs`LT#YBP#KwEd?AOH}rnna-$@!yg?sG}AJdEv=!FShM^&J1Q7rO?lB$JW6j)N|uK^+s~UNbe$g_<a>jQPHPNIYM|-&1NEglG`ZsYsB1-rP%rQih~XIt8J{BiEemmlOTWBf$O0xUNrY${B#9dVSsyi^SlvujZw$!<YcDVG`;y^tw?CYpnn@Jq3qN!}_ph;EcF{0Gu}&+(HE)r2cA2FROjemh8ae3}RHIHJ>RyW%I$>T^z-+pg|<yG3X@pOt>fr)~+K@8ycY_AB@mgsA!X}pdG(7XNYrpBCl}eX2E_zjGeVg-C_TPX<7D9@gj$%gkE6`AvP&t$io$9X252;Mzr$KWRi}|y|p|(mYR3#LrMQUhD_q$uD1yCVj?aXZj?Iz>?+aO6#YqLzhSIxzkC&T@>3j5D`=Agi^~Hl0?#e><q&8$2Kj=A3c6mBxElQ@5o}FLo9spHrF1q)oe_|0TME#oFK_Q`tJrghg|+%G(CrUZ^fA}d`#V^E)Cd>sB9MWE1ad9jB#q-R*=A68W<_rOqHho_({*^^P)8)SaSI2(37*u~5wDEk9%83;E1Nq!$$o>5(}hqCAcXZ4OM~AOUm+Hmg!LlII!vB5xdnn*wvVwrkFvSh!!@eCwrX4MAwz7W$mUKmBJm60&MD!rlK#xJ_VmntDJZ>d$~=>|9D7Lxb2J&DIy`#}o*CcQ6+3T??8UG_@B5z+;>TC;*>Eq1`K_hUTw=g-+lPmwEMu|_e!v59ml)b2A`2SQM8pvOv4{x}4{6w>Vf49Drj2Jph8Ce4o2NBsL>^^+(mM&HmYyoZBJ@;}5>IbcbbAMVj&sYh0Xmo_UFDvxEUNGN3Tw(r`-OgrTT&nBqqdsXV;gyMF9I&s5xKf74iG~lKQ#G#O#YJ?Gc*6to5bWACvyZqtM)hu8qBeehg4J^OJ7Q}-apm3#FvE9>`g$a8fi0Ue(8UwjUF-09xFeZrb_meZm6cS@%a22huE?QO>Ww+V?Kxb{U6Z>dyG<G?Z?ruarKe0$<Hh3ED1%3Y>qA**k+(M;puVa>5#T7#PB)BPjrst)BGb|cFlJJwRs=jSxp>ecaZNquRaz#9-?Q#<WU9jlcwVEmS6B_nFfYT4NbJg|1N~m#&W4Fj8N@LdGwI3(=Q#*Y*ivit=xCL`K_S>j({YByN%_v7oN+A_|=QNVwe63eI0nUv79gC9e7Q{9&vmJ_|cOF%sK<w{fI0vz>KKo0f6d4<@z1p)xQH3S`Vs67n#wcT_ya$xYiLxNGX#I!jwJwF%m^l6gLzFAjtx`0-OQ`Og9}RrN?nAK1LVm9k7GRVRAN=Ib1H#wTzbexwf#JG;(Mh-C{bcanTjF`$s;Kn<}sRf`cApy(lt9Jl&FRg=^|z5zYy{RTnkXD@_$)<j~AdLfoD@&3EIy_ny42MimBgi6BX&uDcbRhP|f^lE5?rHe;$uC<@goML8(W^KPfJ>ryANWA45L?`TwMBnS6A4;9bT&@V>KV0Vn|b0+=Qb$VI=z#EHDceEVGiH<tEm`_LLyV;S^;2_{!=T^|hAlCy1k-=PG?E{D4m7PKe);@llvn!z?Xh8jSQ>bY9QKHghoL?zETMF=k^IRZ|hIBPXl=U^2lyTVBkG^N4XD~y<jV%?tyUWeo&#gnZ_(1VcC+@65O@8DB1TR7SuS_P*gX-ME6bq-?+^8<9b{~#LL(vU1EH<Bu2-F;D2wYVC-l2+WBzDp>nT9IXh5}Q89K3KBaQf1h)(m<zvdC*<LL%jZUzvTm)#cKvHI~Ai&||DGX(BqJUsXYx#WcO(2NPLbgW+)u26C?g%w<x*U}%6a3!A~Z>7&%4_4{1P2;vEE#N(KNLD|;lgk(bU_#qWAm-R6FbE`ecwZ?6%(T+yDTnWQV;wB6RSXEWkPy<1Vy#{)Uxdw6ydX)23`>Nt+?3(t^U{AO}urZM8r<zw^MDB#@Z-PPipn(vs`v5PO3!G?JHN5P#HxVty%}uh1K##t2!MZU<#7!7Bw=ETWKrYO9h8DySnifhZLb)93;Ok(n<N9q3i~|DVHN-P%3Yf*R7~hh~W$G#7Y9uxi-4Kv<zIgK?M#DRI&d~X{7F8!btYNEN3q-qjl9?1RIZA6&rNGh;Gkr7uJ1o|_HWriCv<cLhJQc&oK@Ng7YU8gN8t$DO4vBmB-bdfMeMvWb+TIimA7>nGKbD1i85$tGfN@wz5K2=zt(_*JwZjXpAMA~UMf;na2_Jn+O4kwsBwPts((V+d_1>-C)$qiOFPmr+b5<&q3RNo4C{TM8YU{Fg@aW4O>82vDH<6y6=i0k8bnnhDSMte3ax8cPd5|U*B1*({c)#nHeiz4Df}%GSBpL-pZ5l0tX{uUl+FaDS?<zH4;x?lsL9-|eg(-{iM?5i6Awm&}+=|F1@<bvL=T{`zP`WFMU*_f(P_RF5EV-dKg*IFpLJ<#B9yV)&WKCPo*JzeTp*ZgfC3DwvT0;SUu~<-~jTt)%OK1s}?%d;6*OBNe(GFMDV_l6zf@x=Z-g&+@HQw8fGu+blIb(=yA`#~;EVN%~LF;<td}%D9Yt0V4>6h~0@b~kG@GwJ<PWAXaddYd!q5Pi1$WEzRk-KwIyHm7YU;2-(NlvTKiP6!Bf4=Cwb^llQ%vnk+&FctIC6(;+AWP7=_6WU2?;q##qYu6a;<g~_b^3fzN-w87=^Ne1M4EnE&~$9pNIGrIEc>}*wpy$Uh+9_<(*aY9s&E{(tD#u^p)Z(ab~@3?7$y78y4_={LearlV?U%3%NlW`uq_r*pc+>v{rPGR7n;!cc`K%hpHQQ5o$35tVz_Qy%U#O0=xovmN>^8eERrx!$t3sD@FRYzC*ts0@TxS2;~Kvrl<ubMH@fsV9*0Aikn~&k%9xoZ_Aad_VUHp`83<9eM-Zz)1?uO+#hEk=C_t|OOK+JBbib>_(v!}dF-s`oz3P#Lqm#I&6dmQ5qS%7&g;i8--KeTTStw?<*o4f|P@~b>ax2*l>1{HuL7BQKl-qD96bhwv<)Cqx4&n`^sT?9~0%jQ%9lQ(;(Y=)X4%1%6G<;WMhQ!@lJwTcYdq_Ck%#Q|H(0q7!c$Z;TGp6}<C=^Gc`<+q14G^C)es3Uj>`%Fg61G^Sln`3?&f%R<8=uwn!oos?I0Hn0a@INH`}h2D-d;B}TKMz2ln%!F{?WZ}T*`*D)=6Dj>JML5+793PlTd@HP%Ulwwzh=xP5(H5eti2p$~vcY2&cbU>3hcQzmBlJ+74fQ@X<M`wDn`0GQLNjkbfDUM%ixv<&5=Xjc<Cb_C5OaAGI2Yh0=eYQaTyod{$C9eZEKK#~5v$adx%UN(iUZ_+W$$J<dlzzHeG3jsLMu>i?p3`s~M7p*w7q?bfZk3N5VC-GtAhw?|58ZKo7IijI<23ZcU(=~oMe;(m?sU4(N!bjnY#I2FD(a{>aJhd*nC4jq*CtMlH}cpq2tEMQ>a%eSz`hZfq0PAX@F@E@#BuLd&R+qX@uUR;R^vwDGhfqTJ8u*7nBOjIrf1AU4MhX*d^ikv55_|k4-G+cNqAm^?`B2!H?P^mia*Oi2c2%vYRH&-eYo+cg>PlHEyI}#ET6II2yX%tY{m0)%!l{G$JtM>eUeQ(9DD{)}7m}MkIj`Q%5)ky+4>%F3|s;VfAHDB#VU-zl-Lf*V}_e7mtO?40y-SdBas5wL%v%D{YY-?`n)5-O?(v{Xv!}tDm8Twi4oUI#U=s7HbW}|;4Qj@A@?K{?bak@ll%A_=|^R81>4*|yQhr?)+ZaIw`8w}2Uo`c>vKO-U{rVM}VCpsI78`0B^c+W--{2*-HndzeUCQMWGM?2GKNMB4DhaucKQ;C=3Je7~-FkZKr#oOJ)?s}RYs=}$MuhBUbeN%N)u`$)Xpjm%B9QnMT)%u_>V*CZMwSI@Z*Vx2|ARdoOvLLGGfob{yYL_F73wqC%M-+;s!4QKaO?B)<5YFV%J()DtWI}P+d5&{HE6@SB0UA*7rUG^onr`4Sa6kkI45Fk_K5)>$0RsjQ7BqzhkXD$P253MdW#i>M`_LoF;-K{EZoTWt3^ju~G@-=^s12Qr??zHODdJ|Q#!25v`~Pt|h(VV(x?i|!JVSbei!C1S*qn7*iRCa@3vQ3~Fi7-p>ERd*4Oe=|bsx<5>n!lCsHnJYvFli-5rS?xt?pJ_12Wfn4Hg98m#vKDRyY`dGYr~ruR{-_pm)nz(9|GFo#@av#nD~fP`Gz5HAyBCP<6hb>8{bm7}Fa=@<Z%G+;}{xaO+dXfDC`eQ06-H#qq%9HVp6xWWZG#$md*T(x4o3!CBJC9BXx*fnaoO-OTh{$ph!Wb1M?J&=6q(hTUj190&xVWBy3jfXoGmpD(@ojE<v)U0uft4`r<06H5Dzd<XdubSzS!&NC}~@qrtHEAmR~APB9y_9^%RKknjkSzMBH3=I*P=w|MO-ZbME*M2Ww($0F?Y#vhBky2-2g^#+O&q5dNzr*R$x=Q7A6S{Z!rgXMG82zWD@gd|#>l^_K7`X3wm@(1aoA*4+^YGvMvo*p=-S&GmJ}KkdNh58KkycyX>$jDbzWA{o@GkA6G1{(lLOQ3rZE!#X8!A6qDc@^POMT8K<(u?lLn`NsFG9LNfd&qZhKumvQ62;af`S2`Y?8YBOgL%*;@rb%xOk&LVKRYZZ3`~K1-Cz||3_-)vkS!54gv_32?lyY(KpI8J1Ph`Kr##s5ddg3x)o@Qj|wQjGQh;(f^jzY-U!FN4iEzZkcfCtaa0c^?t&K;ry-X?BEJj`x4E)dzGpSA_bBvaZ3~119$4v?GX@0=46f8!8mg=v-%|VYk*{8!JLfz6hyy-+hf>zJd3ar{PRfSRYlYq37Yca4_+-XmAFMRv^2Imf45bsO#Fy!{5&-}N03@S803aR`jRf+5JRk^al(P@S0m#xyPz1`u^l)g3<Qd9XV;B(<fq@Z$0096J2^c~O)-Q+q_la<189j&l58OB;gmo^mPVq>q^G+Gd72pRw-EW!)*Rz|&CU?&sR7X0lsxA~yWK6AvtiL&?yPPaIjlpfLMTHd6Egg4O(s*evTT};{Ib|=(FssY`P)<0(_|%E%dg+$c6>kZtvbtj2%-~BXkPg~vSmz6T;cHGKd9@k9f<$^|NeH1x1%V@ZCSc?X!O{8*V}p>`ysCgVz;1AsKl$m)wd9)T7=vpQ?DWO$IF=DIsevpp7o2+tdznuhIT6G%jF^ecgCWdgUk?pO_-QP^Z3zVI&HS_NA*3)e*hqZ_+k_ZwRtXVxH~%**Q1A9jkKh3gbI222CnsL?Ura{GX-KL~x%8c-`*261()^dg)Q}=&1UKJ$YSvdE=|x1Y<(}fdpjjne204j!w%SpfjaI^O-88jaUbed(z)NEzS()LM#^6tpUV;GM?!#>hFEEfaGNDEtHMJDw$J-`qLx4F5+>U?R6ix^aRFkm?n*WA|W$u3F>Tz>;eqa|L-Y5Ae934vESAdr{ggZjxf$t`V+p(3aPZQQAlkzT`2V%y~<oW^D;seF<l{5W(&yY_X;{c_+R@H*wJX`HPXVJN^CH2;SD+oGr+@eP_$4yf6lkc!vD=D%cn}R~`Q{nGFMp^A)VVX)y%QHwpwth2QUbB=hVyU>1^c@LK(gPZ4O5r9gg?&X^X$U^ursKF<hw00o-w#-uBS?Nr^yxFQWi)LKha~;x(40*EDh(w>nvAlma&eoDn)Fh#2oPl_o>)dahQ?h1ogy(Bls0W%oPuz@j6;gO-7-1GS~i`8inId6o3kUfv930xC?{zg2{Ge3#weM&{3A}a=(ek8l?xC<C0t|8yo$;$7ov*lA-)DPChPgqBSn;E`y1IyAR4dm(VM)h+C+rlS|SYv1Ozp1Kh;;IZ5OjX9Ex)m6Pq>7q(u@b-IDN(Q08NA7PcWtXkGy99&us7?-ngq{EYr0&7>$h=doY1vj7Dj2%%50Wgp;u0J<=N#M@4T330y=E5Z1L{+I%bq3wz#y8a?ZCZrBG<z|n39yVbi!Uw|UF$CPSIU{?q7*<uk`-`Be&hUymTy4`O&FaU8K!`z-0viJmTkjB1P#(lBO11V0P#~6Kl_)4fzAbplr2AG3BXRlLN93b9t8cb6UC$6lXq!G}XdaArDH0HR;Nmem%p=|Y!es-AD0aXWMniEO%`ZUy=iLLAmIMSJ2K?lrfg)jur$c(T0I&thv(Bkdz#?{zNI{Tdz-+D|YBB!ULl`7C1V4m!phpHBCmo=u0EF6|lTc}f&Ts~F&Kp3y^+^T1{oj?w@61AJZEP_(B(2C-HDgnkS<DyqP*tE!42u5H*?P@Rl(F=;^=q;oE?s+BK`7u!gs6rnjX*wa#>!l;mq}P>ax(+U78SK^LDUifC5|#B^w@Th8fB*%)Cc>vqK6L3dSjSF?ndGQf&F6~^j^-lBaH9(cKSBs+ma8&_kIu~RpAJF9v7pt&{jvK(;~Q}9!&CY+8gdh<t{ilW#CJ(usesRMSO?5G=Ux0=2RnLI-WUcaR`pv<sUL%S~c#ky#XCG;yd???6}@i7@k2+ztNI@|MO79QzF<(PfStOEMaIvDVrZW!Yx*en<X3##4-!}pEl`3sQrNHZDnz&(+Yi@kfBl>E06f-tih=RA~?=-k?2V@Y;#o*fz+Mm80-N{P7rz@x2NqC6LAU2O<prsfH;Oa3XlJI52uF;<ly7oVJBpJ@(RRw1%jXefDUhQf?P34H<qSAlN&C+_j;}lYlReJ>xp@oZ{*ABqqgO;!ueI%2WCJkD1Zq+L4gy{UXd7QEbS%QUr#N3J~9JiaYdRHR&;9P$s1096;FXpKG1cf_r+%UTMx;Pp#F;b%shQw1f*!_^1Fv{ZWbFT6a6E{(fsjK5E_y=60TT3)m*5lnMWfZh+W*J^w4_9-Yl1V_i^raF4@byDlG;C8)RWJaskgu7e@tz%g#^2cpYa?(hGEQ2ljd^Q%nK^#taPuyY$_0d#6ZfUBJ~4z-R*)!)CP(aL#KACPzNCaI0Jh-=bZ7H2Y5(ymk^$KWgXBB4+K>Or1qS3>|PP5_8E4u3}phaLl2@m*ynpjHP}ZNQRi7mcrE>RSrS*a@KvFq&blddUnR$sozBx>yQO5?TVTz<ssAX;U@gfpH8;*SXTNmfhq@%M{B4H#BFqOb#eIAwLG-JP?QUcZ`$EcC^qf+WP}PwFhxgRNbs35Qg{k!gj#<8k=t4g3UoL#&gPn|!Od+R1+<p7ZuMx#Z7n1i<NO_9bKoZMh8Xt4f5xm#H;f_EBB~vaTT}y)oYrtpVxlV9ZXxPA1Q!o+kI-c)hKYx+D{rLnZvFBPpzDgygH6~KaHsDH_k6Ttvl0=p=~E#XG&?hco0GPuw|2YE)L}r|>QvkC@*$}c5kU>qmZHD$+v^vhtNz4NT4K4zg2jF?%FRNhhpz|uON0t5S(=cgS3HqG02y6iwe_e_g`vWy?6d{N!aVS__W=A=pa}(3r?9?U7s6M|EqBG6{T-aw-fQ;iuL%Xv3_{Oj(4x+tbxWXLzO*9_ejo_C!#b<6DG;txNvXr-HQIZ5N~xY|Qspt^@K4ybs;ptU28ek>`*ZfcxcQqHE7C@0S&8N3oXbFxyUf;z(#oK?5@?WQ+32B>vT+P2v>-4Y*DhoVeepiXk&IRw1cjRd@=}p<plgh&L~+lTd{~MMQr02Gnk0B(mTyR-`K6WVbEB!CGTb=ltvgnB>7UR_w&HPK$N-GPh|Scun#@~omPXFWM>;XezFpYem$GZ|Z%`#eFJto7iJ9OhX$>rS+g3oA3G#{L&5&#rrZdlNh!ynKbp|40BZ=x|NW9|BLj--&JNbq}_WrYoK=ejY*%E+JGpxXYNwIC3BXFY8f*>U$l9EQG9vSrhGM*gRYdoVH&MFLVZ!Kr$v;!J?onP<g8|2SaAR5)<yVeXgPcSm|XgcycUB5c=BI`M9n^8*|zT>4>%xOS|HlbvPEhdJ<wtAz-FAylG<3f;6`1xCn(v6|j=W~2Ten^Z%m!J5>Z4;=Gzm8b7uvX5^8!KzdX7EQpv2F=rZAMlv{S8<5L7loCnlhbl-tmKtC@Xpa9F86n*=7t74v%bp%1oog5`rq7`q3#%m&P(74TTi&ydhSMEfLPHUhTXLwQCTLEJs&4+NGAZ2=zQfbOfp+8t}E`UBWV<Jy*10nz?pPXKZuW(vW}<joHqaE6A>Zt<l_}QixL)LR2=i)BRB?5>h*77~9~Y9h&H(oE8Iiek$0Xg<DOeh}AU|f+!E|j)J6lIi@f1<Jz@YWAGKr$g>^nn|}m(i{}|;%>hdFibW$2B^qpN9V)*vVwJPXM>k2DrV{j2*d4)lD9z22-Ns0>ow@-pc4w6bwRVrYMwxrw`7(M$7S8*W$?tW4Iz^*i3uwWq=q*1OS#(fHX}>34*EtQj)kPZ0X?^uCl>(UYDI#2Pqvaiv6hdAZGXW16*(xbwB#UD+=<Ul0_zzM`w9xx%xBw1LOL_A=`oV(bsX0K+jNo;5xAjzdnfU^&sCukuDIpk}7{N05)-W9R7|f>i+`}&{IR9|Khi;p2k*6vl7RUWVQ$sZQup({#BGYOflogkl+@6QX%0=3-q`P}o$FVEa6C5Qo4|c-&jCz!_7ACwcx*mCaK;%#nsqQk_;x$HqkVU!(_ww7S^T9<2dANT}W9y+6^1ZY5U>$S*E}<^UWthg#kS0+QBs0ewy}zhT{RQDfupqdm6omG<9Q%i9T5OF;2oMs24Ku%k4kRVgJF>72#tuE@w?V@<p+7gIrkU%hOg>LkzPhF3i2uja3cf$dtVhUcva@anT^<uSJe)lORm&2iafv1J`UyD?fry{fGjS0iYY~w**qTQL5Q*T@tJ)$;53!S!4fd{xVdYcd8zdbjGJ$bK2s@ZeEoh?Lww3<s%j}Aw`*iWJ$WyJbv-gdByXLN(We&FdX1?D{j!ER_3Q_6q)XXQr4l?RA@q&qXYJwca*9`lu#GqfYgrC_sGnYBRUKRp8t*AR{ASe=UgDqf-o8Tc-?tduw&b1Ns4M*(|GWzMRA^hbhq|yCBczFmDwTBVsBB~iDC==l4jOFjn(@{L*k2Xp^D>_h7TnI0T8KW+oQvDWIV`K9cc-7^`IZ54(Pels+Yu~3)5%#;N7Wgh<<6yVHCjdE6dD%c8U1Kd%YaEt7&qk7KxSaUzZ(mlXpa@QWsPDJ4Cq2)9?r}Usu^dHDv?ZegemB7B7H3xdz~$Ans310)re;p_=bMgYVr{_4dY5T0*mtSA6mJEHhioA}=-{gAPS;%*Prq*j-pvrk?A5o*9i-_BWE<(<!ysy<9D_YcS0{p2<yJ~OI~fgES@2kYee*_!$+y(wYQwq0BWxoy|9(M*au*9_vJNQdivQ97WKX8f;n7PT+LSx7JKIDyPzX&s-l~*2_rSK{V5)=CQY?P*JYa!VpAun)aFHk%a5yu8X7iE0RLInhi+ZF(<r?3m@YR7MQQ6LYJB2>Oy=#9cqrWyKCR0{dp%luXCQLU5LYtCg%=2g><EQNYWBlB{)G_{IUp2-b?++_Br#Mr=PE(zPzKD;V%-Vd2H*z3{3u_+j4mfdg<m$?38&GV*RiXW>ep<9d<*G4C`iC7+kE>NKN94Pky{JtEOe^LM{-r*><iYtlzx-$ch(g_eh<>ARyJLWwP(!eg&vWw|LnXopuxBr~q|2<+nJl$G@&zKNll9g!q}PGMqQ#-(>Rir|;<f=%rbyb=YB4|{Zk4JrZ<jQ|oPXdNuGS)w2yl4}X)%^zVN(p>!6k?f^p*6arQVTCw=p$aBtZqF1`rMj4QxKf#YZEg&d>_b5}w&ttiJHq-Q9^`sjuI7Ih_nI1tabDBOK8#Vze2!BFO#G6=CxPO!UBn76w9W%#Ea*WLL}-4t~yCvTkBzaGyzRjBO-J3(pX#Yxwd>S0>nTp(-aQAVy0<Q)OTS9zy*OLnKpd-rRX!;5-m*P*P1B$HJ;0&O2r%EhK4kWY`2M5zllN0<76^qQf3C*_BUiPN%mX96iOyV+iEduRUgw<+)|gfX0p5mH#yLb2>W+XVoN;4Kb(rXQtmFRc~aHd|)BwhMZ>A5j)Az-&0?&GftDkc9-zuJWD1(1qrPQ(Y4v^X)+saSC>*L&dgX7cfxQpC7jBN;X4sq{B6rkNC0H3>t$lYywJ+P%k}8i9D4n~H9XX)h#1noyDZOwzUE+RZn&`z=a(}U>nHs+TrqCY=}2xkjv1PmaynL087IG3-cOA}@pW;4&C^B?3En|=ERm@?w3w_<ygOR^%METUd-fi&X@5hy$>Yn?A4vqu=QxwzI5K+5CVOD1x73dvwTMQk-EqfjPR5#nk8i&H)UbRR3!KSA45%hQDR>XxqDv$AjEE`sCK$Q=iM3D^I><c}h@i4z0$3d^AJEZE`2jA;^EpmrQqsZqLNpVC-Kmp4SHf`2HP7$p!-}s--QL0D;3~8a6{We%zx<Hx(}mU}vo+#lqrS+u1k}aE!8h#6+*=W6`jJECC?~>k@#eC94Wcib@1JkUg5=4A_~Dab#g9JoJ;DcDQy@p?B|HK1_uBk)p4pXgU6KhV2WL@;yiQdG;|`ljKI}Tp1)SdQz`#gK`c)l*?12v$<x@y9bQL3%Cr3Ll=b)WYt@BfWK(OT_dLa;BNizW_7__Y57Jpu6+gdYxF0Kg{ElwfK3CD<U98tS96qs!m^0A{sGoVV$Qh!Hv{h?ZoNoPgNm(qs*ttAQEgI2WwKiie7ot)b@CRmY29e@RPmMCS#r_%i|j<2oxLTOt)4}3(+Fco2eqEzPcV;t@Hq2|E4QlFcQ(d3lufl$ASBeO|uHl(eknwPA}5sO&7P|*P{b4j>5jY##|<N^btE=3VSClbl)MjSN!bBtQ!tn)NUP6G4}jxtel%OeQPROpPiOP(RX*M|UJvP>8gLXE##>0^CG$UHuw(>?T@fdymYEVG1+kC<QTcRNSeXEXs<IM1j#s;XXM<uZ3YKH{}2Z?E;F<~`xTCe8QL)GByj-6)|`aP-F|Fv+`z*=20ej;aEK;B9RuO({Ml{V=f?qo{!06#LGF5Te=gb<s}j7JkzMwi>-EfmY`A)@<V;7`CMF61OlEnHdPS0$IaaQf222LJ-*?qKvq0t?qlFTf7gqYf2P|1)wuDa-c&&&k<xWU64tVa!@cy45*|fe4*h!wyPjVsf_`IwD<=aVMyNfot(nbQ!+%)s1JiYJ!N`yKrkoX4X8h+csBL~O)O>Co}I8i-)W~M`Ab$gVFfudYJ1Vfk?jOed}`5}MqKn=KhBK7PCr{a%>LWWiX%hSM{YLTZem6}9A<5A2cmb$^ms~5iD`MT(YH#q2TGJNpb)(N&0BcJl8{L7_m9$EM4bB61H<>)5QfTN=JiN3I@pi>+cPaoB1?l0C<*3VL2UGxUdb)+1Fu`h5-tqa8ENHDI!p1WsxakAnA;Kdwd*V&B*~WWjc4~O%k-Fm6D2mM4f#!!uH?;bI)#uq8!D0)8wKU<+6cUAPbg7`6qfD?s^DTZM1qC|<OBPE25S@{i3=1H&}vw}2e4OW=fh<*k!-5O<^_5ybb!zpNOBu}LynlyRcWZd*ojIi#0|laRBdn8Q3-pdZ1xQxWG5IcSc_O=MxdQT=^S~QrV-QJKLl>KatG<L?Eqw%(&*8Je(c4{#vFx~bP|JX16J$3{1U+G*!Xn?NWf{jWXT>_Khk{Cb-<!$x8ccjSp+wV6|%)jhM9i@FAwYD$r$S><Dy6A6-JZG1`$VKy%LEsyDRxwCfJVspTN$3tVmuclGiAal|*`q70;veJ@9meBP(<ZY3#$zOSX$-rxNf#WkbbGLY`t2RL|RaROoQQUq(2`lQxP2a9xE<I;D~KZiyK9vpc?uCq$^Y?KB~auehkFeIdVA?qMy6^;Oa6k+8+NhSOm!xvp3-fly_qk~iG2|C=MKH$IOlbzYod?|i60o(>gx#<l8^1cp^~^W|1AO0H)peEMc#!!@Rbt0uN>D^N<fY!TcGt)ZpppB(!jAY-mJuvf@}_nVqE|N0GLrm86o!m!F<nledls$`*~Gc|xCpv)wLS(H^sE8ri1Ll7tQFsZVdfB#m#=ryR>zNN-0Z1Q{Mm!&8`DE9{JR0llPoIJvEUH^Ooo!oY!Zi7KwT!`MFz-+Xl_HiTBR}&C)c{^-po8k_v3FR{M+)$lC_go3rTfW3DafVplEom+m!~{f-H8LmT`{`)8!gpJuUH_nQm#50Q(%~qn={@C^3$iz9#J6xvFaRiLj7Pv+G9DB_e4Zt6Cs7muNyd|YRVgE3HQv9nG(qsf)jx$Hq6&{qlSz+zg;b^}#=qK@xPj~Nge!GN6@2{bGD|RF_z8XbPbs=Iyir$lgpH3Sy>Zuq*#U&efTNgp_>MO%TjRWcmEr188n1sC#<1mZ-$H{hTCo9Y{oGDnF4FWC(ba3mDu}!YrXsCA8EXB=S*`DJ5+jcsX8u$^W!c4=^}j}yrd8fb5KH~$YuAw&RfAA&Q4r~KarjYRqGxQh#ZapXkT11{+d_e7|6xdpV6$d^He75A?Qw3U9fSK=Xf+D%(3n{q&8viq=C%`lcX20<^Cj)1ZMPOKB&MN7E*<h4cqduF{^C(cD9H{vb#qL2E>&$8O2?8K)THAsf{-F3H8!7jF~=Pv08~+S*ZmFL&YveESLn7d)R@1QiuNgIrD_^BqZsLy6;(2zj7_J4bJqw8M623Pie~kTSbCyVNA7B?&l9|O9b8IXcExbf01C1WSpRRA@)l1o^s{Q|GqXp3hbPKU#Q=j?eSCmq7hSGrijw(*Qy8%Y_xg7aDFBpv`b!B;E02-qBDI!~s;Kq&R!**xARRAQ-Q`gmHvpRgppX!yJP@Zis3TZ6S|EI8<z*GX?9N~Ti37t|rUo5;!1*P@P!Pa*U8MN;%WyWE5n!j#<M=^?tyOeoZN3m{jVD!N{Z9Tc99AfFBV@++47tQrCwST+ve51c62fB@s?R_ikH51t(Hu>A!Nr0``+ydJfC5(jp-x3s$QS<9CW%HFRTjiexylU|h5AlQmwZtF3xnx|2M7pKg1X_QXE!&Z|GOyKIx_&!`Y6yraDMH#j;1%k^}GJ;eQ(}j2$!hdqy3gY*g2yj^oytR?&KYbmNLD7@P)pgxmqxMS>)(B@?fVnYa~f+OcWNayQB+2C9%EuymLrVg_sH?;P<+TyP?*MQ2G@t&yG~SL?(U;(;$F`z@8>7XvF&>*Wb4F1j7;E?z#I@&eLA>2M;^HvaL{=jUCF{z2Z+6j+C<4;FtkT#*YQ;fSDKVmt`>1%kMyp-DVV;GHo@$-AG#6(BdH95&3MH`GJJ~zmBE|)-khh=d|K*GiXdEN(c!=KxaGQz<&#|nH)<fRF8aoMSNSsLt`W3N(LXv-DznW%O+P1ss{ff%DL3duek(`>i}#KcMP?fpi+#vVI(?_^M=!l^yB#X<Fz<q@U*9lS0L`P6G#ZKHxxgcOf%2^eKl62b|rAmr=*-*HL@WOdLHIW^Jw8yBtdb2&dZ(z7A~we=?n(&%DNXbOR`L?Wdyds3~P(43eW98E5S`mB~ZYG@Er?(r*X9dAL>zJAXpK5c$Vd1T4b-aTL^EH?-02q_kei&lVR~*mY)m~HUi(PMQQ023#WD<-;Tdkxz%XNH&ClVz_8m(xwy^F3yN-GaC_>R$pa0nx{#I#hIW{*Qf{a=<+l14yib{ISln~|p+N@X1BQwT{4qvOWa}f6o5++ItwKc`A^b>+XlL><Di24g1_PxmR-drF7mAnRBj&(kZLvE0^5C)v_>GJdABD~Nwk_|$2cIjC=DBYfx9Xwc79($<3!SjFrr1u@UpdR!I{|tNmwCV-SqTyZdcD=Le;m&_Jej6|2d$><BJ%CjM3N)c=f~Y_nJt&r*L<EpfwcTlHXyB7Zs%5ZV(GlL?jp&NrRAsv^SGQVoRvU0?ebuZ=1r6zI-63#S3YZQO#=Y_!JJ%0cz~rpTe#p5FG@slr&zWi&QA1*^`reRRYd@YONfrFC*#TX0L<w!Fn}wc+pMH%|L;MU;YTIK?-kxLRD=VecASmLj7W9-u*C`OVB@C;Bk)b8&zIrkS5s3%#OmEG8`uJe90N|RnUOuz$vDau9uQiGa#($9t~hN5DZZ<y1ycj9IQU&rBAp+kME(KQAo-X9Zv!BaMtt<AH@b+00gAt9P!X!P1NPHGK6?|Go$pgpA?1mBG!KCjs84b|CKeq%NoV^>t)N@OSn(21i!X2|csi22r8(-dLTzIXU?&+yn^w72uAr!g7VE|SF)$n_%PC_RL~$vO&pR??`@CJ0;6+#f8ZwsOFe;d9%ELnt*C)on9`?eNZ2-ELpYiK7AjRv7XblgAu-l9Ou{vHmE2O|FaLGO=<QAN)mj!^{^EtGu3KopXkkn{0q%h&e7{3Y@Z3J(tPf?QNUsH=<v!#O6b(TOaDn)hCuf^t)HaHtu9o=`*+ck=xKRgOJ8*HPi8TN_bH}*-hHCNcAk{8L{8+L&V3(Yw>wkWB@26&}bJke`DGeoH#iSi<R9!?)gio>?Z0$zoB(f?=*l+tw$ZQ>mI2<zfdpNb#&^}twa4Jc1e6%8G)k8iALXPzsTXsKuaR+yFJY|RvVSBsYrY0_B|8FR(0_1RGrj(tf2$8LkZ2gGG-^)-1S#+cV7J8p(NsNQ%y0J!p)@zzEG7|%D&+nU_e<H|(g5JIv=N=poWotP%^K9{(A*G!sSC){WbL;;Y0*&1A?O)DhVV4qPNVpyTksUs3*80<-B0mxDIyOkH{utQozJPocrpOTM1*RKLejMW~;k7Ies?J`k_8p_2YxF<F2e<4CL?T;pjHOlFo<CCmvbOKR_lskn_Ysd9xy$(lv)Nv2Os5$7#7~8K}jjql()bS++Os}0{J7@(Vi}YaiTec%o)HbJc-}QP{-g6E$9%X@u%0`ru$AA`-p`?ZCOGJR3GzN5$Jq@X|EM$ONI_hwLFll4cL_H;fk#6~4aVMY)Tr?hLoll8k3f~no1PdZ)C4IO<o1{|r13hby>+G&tVO}fJ7?f|06kz<~ttNy;GIbO4W`_MI^5s3DCI)2Ii$Rl*Yf!`X9rP{GaoXU4m;@m3CE4RZY@M2Wuqo6%TFY)b4U$+Qa%QAc&3hFQ)g-u{cgcSOOJ`=#PQ;6qM9xCfH?2|eQRuw2pcE_wqQ<VHjv%h+n*Xv#C2(_)(~;uC(|RIvwsX|%v1onG69-j7H2qtE`;QFd1<fik5{w2pBiNO3jWT%DAG@wbI-i;DMhgEXOUxwLuz0AlfiC`DFitm|pYAH(qN}1ws(t}&{dYeF*Ii_G;VFIv)nXB=$Kf-ts_sYz{dfqy^7IR=p`s-TE`gYm)5kY739Urb8Fy1YxE=2&f}~3Dgt;--@_k(f8{=BiVBGuZ1kom0+v6UTj8Yftk7^!rmsDfb6Lp@yd<ycPSl`n(>_~M)jLxsV-Uu2p2Bp|~g=V2wKb}m(1fl22V<7c{s{>8cWWJ5K42}tpTlR&VhT@a}Iy)7E3gAk|>>W>!Z3+OOlC^_GYXyHINvyc-P_Ih3E*J6mHB-~T+Z$^zs}S_7h=R7@L{^>W9sfItvp%C6-Y&}VC?;fd_s5?aDg-D$V~$@Kro8We5XR8vdpMXaP!!O)0y=WLBA6#qn1+f$3bE)-$Yd;i3Pm<5j8Y;F+E=t@Ti2ik>OeA=T>;`kQlSpjdFVIZb`fZ$ix<nTNWUh|gaFHbw{G+6t$KdhHFVA?pkJ-v;~{u7ow6}&-)ut+#3+3rIF1Wx^$w%oH;(tJ0HC}N_^CK}h)2HtS8qdueSkcV?wN!K3vBTev_!QYV7aG&*8tO1!*&C8_SbnejKLSVK2efWR#Xe+$(L&i?pJ!<cUMp}x^f{(U@W#zZ*5to+RhJh5r@J;A#-J*GxKGL{FJa_{P_V15t7SsbCbRn!t-^@$@0<`RsRbMcj>O$ipaG)yaHXCBjOZuj8X!+?dq72X%13!TX=J=yckv=X-!J)H(9_JarUB{$PsF?p_J1t%j{C%sB(7in6(KEDo4fY^3rr=os@9Fj`Z@hvjUJU!J*B9r6`$K5$k=zLrV+oG9o*^mTNXj)AeI<H+2L^b-LN37tMqbBdD&nkoKKn2HGuaQ-ae26F?`guHqL;9x;WvewE!r^!;B9%QMm1(d=h6N+pVPsNrnVRR_(sf<w^J5J(FKra&EyW;dJSz~9<(?I-L5<cv0V0$oo1aMJ!K-h0pT?PetH7C^G_4ht&`O*Tj7;Lr3mjom94Cq-w}2-;`UT0Q~3toeoaKxs`rmDXKw$Hg9}F&>Nt?J(2mCU(y^&NzNHDnLPDdy{+5Gz4_-kX)#WJBfhqcl=}0OHU=9A>k!Zzq4h|KY~^vx{mG3kb8_h$06L*I0Qc9d`*T}i<i^$_5mYxwV?syDCIuJOD4?Y=m3Tgh3cLAdl~V-^G33vzO?8?>d~Fchs1M-1VX~^jzBA@9|Can&4djl$c_eW-Z<4z1CmjhuN;1Fg@D@TeZB}!vwxo+dy~9pb{H+j)gltXS@JK@8d>o?v-ixd?ihkGx(7@mwh>L2@h+0F2U#6RMgA)SqA+pV3G4NLXumd6b#eA6fI_p%m3N60>1CsjzL6LW7el9K1Cku9e~uz^+!Cl-71(my%h6fYnwDZz_kjV?h_Q}xaXq5%;D9=F*acKQLn{EN;FL`w$DT<fmaG?+HwIh%m!iy-f5d_$*&EPO>To4d8}6#~9t@+Yt;9aJIAuc%^8O7F)b%y<4zg-UkqrOSj*r1mbr*(ac@|*EidomU;n&jx@C9@?dhCn>^*|vP4eF#ag|sk7m0-K`i8)d!Cic_7>sJYR1)b^32yn{BEBGwv5hUwJKcF#{O{<aasbsf0yi|0ET3d3vthM;m4<h#r^<`D5cWs4VFqFO3H?D~`B^nV|e^>@BT7xhWv4-w@-w&-y<Q}UIlNP*u35TD6@G?)Sme5HgdQG>;pn+>Gr;{hLmXP`GRZblb2GwAL=3u%;1flF*q(il5h8a-s)&1z-<m{Nkm-w4&q6!j;VhevouYS4ue6WCKF_Mh#5^oC8D~X_vkQOf~Y?q)=FC=0*#=(L%^?)+C51Jf^a`947iGBb|=g7pWU}`f%X!`l1-~@)zS=qdDXvuLg>K$K5IPs-&zRa+duY4EM^Ad}|F<(sHEJLl^hY&9OQicNSLO09KY1?PRh{xnPcEa$A(m@m^k1?a*)abdlgOmZ-MkTAgU%PJ%-%(q?ps)5}?P!7@36DH>F;+Rae8Ia8wKQ3c`F!omV7`jZnK%m*YhTu^EOye}Q^ID_!NLv2X+qUvmD2CA-291G(1=d5D7+0@X~e+v=Horwh&uc(Z}yYU8A#Fz)Q`Vb3J!#4A_T4)R+uwG8;a{QVXG2K{jQ@rL+|IE)~$zbS+mYEj#VY~1!@`2add4}+qh+xAgvDD+~{N=P4;j=f4bhBvJvm9T{j0gq3|CF)Qu8%?h)@3h&<U{AfE_mizpRXVMo}`B(x@atzmSr6x?GJZ3^Zw;@wwJaY<jJeXkbypmpv&OKT_~O_4E-`gH8jet+LJ9hhIm9T43xv&Ln-!m1(;cT_Nw^qM0rf?WT!sU*mGXj9x_%EFBE?WmZXY7uR7Ab1i>rMDL+2QogIHf{~_D*DE1guYrA0jERqNdH_U^+Cmg2<uWG(u;n@1A;?xJ_aiYOU8mn85p?us<lYW=<dPYh%aWNIi=zXY^s)bkD1BB1`;i42+w3f)`=G<7WPW6>PlryceI~fbddOI4?a~(7W%5Sqm7?q1hJUm{BkGu*9(_=<7Gs)^MtXwEeys6_}A~Era6nV>ubKW{?*sZPqyN+5?kT-3S@|IjDF7~1}GNO<MPvmCn!dK>x5@SdRD~zK)32YVZchMc)SUAz}eUi@|^{+<*JJ-ImaRWWWtR`em*onTuvwunVhHpNq2mjV&-ud#oD01JQ4Xi*9mTj!jkeq|Kx~*%K8wnUGoA!5hoXan4?|RZKWq@5^_bAH4kZ3yO>Y`X(thY%9=rh{X8R=pMLTKHP)cmFonm~sfW|LOsFk-mCJ^4cTtS;8!IEU1<BHo9mu*WPJ|NjrYaupgZFf}Z&S!0oo0kKgH^-;Gz&Bm;Y$z&-E~tuvAh0N-20F<%A3pKYWFJnRUHbpHsCVFl8u8Y<+*~~#lp8feqeN^_RUH5^w^g9vr2na6jp*~$2v>KG7-Md15#*yUiw1_xb>+?Zxmvnei28o$cLdbJYOW3v<nr61UDD=JTttvH|DJrqCI)#P>}F2ndX1Z6&svG(`KSD2yk$7y5IEpw@pP<b7SZ~vUpkC5AN!^u0i$Ztq{}~Ka#G~L99D;O*-SkXq0H4uBCU}odR?M-4dpya$*2=h9%YA!Ea-4Ua`?c@H^VYS8!^J2n<Mz-vU2kp!&uZCGc;!K<oIC-iI=dEMSkx$)6AQe_D9livcf#x0PlA3h0A?*Kk!o@Ik2Ln%ati11XiY7Q73O?0xJ0(usYsXBCCy3w{V|F$51wFj!1bDIB~O?M)AEC89YtKE~aXFmy=YFDqs3dB1f|qt1#^oVJwiB%gZ7@G~b)7!)`8rjkf*q|uD$kQ3r0Hn9tS1C*mfKJ;tlAsSeoGKu4d8Gx)}bpEK*?oA|BHP;cF{35u6nWRv5#hB(qJaPcG%SvJ#W4Z}TB01+K-bc<l{w3X4E-y5Vzk&Lwq2$jR^9ghgl7gqP>Mr0~Nm(!!lR{{JX8jJsY6`K3XP+fGofxN!)rdAk8Q9gjX~ki?jc%mZE)9bsB6Ga}XCYHFEjJAxre(^2KugQ)V@<a88>=GWm|KRPCKyO_f{svV&DD2IhSsrHCCHum3EjI;)ypDwpcc{B=z7bNdny*>5jZU~S_2oj>bAYR8k=6;lH>bBHBlAzzLkRGI05B*L1zjjt7AE`zMi$fQ$Di1azuCJQ4W_1mU3HVS(G?tKxEJX9=sq*`^CzNWdPJ4C(D(?S+1T*d>NFAk)TS%9uG1v?=S2HW**vK$eGJc2a0np`zLs>w9|}(0?WpQ%;heZx$)#w;RonfLWU>EYH?Yb*a5jZbVtO5xt`pBq<(=u>|pNhGD2;Yg0AQ;S5YhGu{WHeC=30wCel+a%U7qaF#pvZ_Eupo9MbjB1*6A5PDPZW8(3Ub?vMIL1@8Dae|E(>=S0B!zfvg_OhjvQ%4XW60>_hZi~9BNq<r_YJFD8u6-+|FuYmYY=^0Yn6_`E0lqwtcLE1lCp021v6G(qz${79@i2PocL0XyuFf4re8SntwY=B?rrWI$cH#l^u)>Sv!Yf2esOw1E#Sk>+(s546@K&_4C^n`W!VWLnyk4TP|px)LLg9o$Xw`r&rMK4rYg#mm?<pW7q93&W@s8GYXaEcX}3h~kxnz-kX-4PIk0DR8fV6BzS>c*=vlhLw_$`>2jY<Qg9p|L-4Gh#akKT=?bR61xRHfQFX)!zXjEP2pjk0-IFi)J4=Dyb5aJ8GaoFkwbZQMyw!MRDt*QJi@7^v2><dZcjH8ubkCSqR}<YLId2niXg$)m*s|GdZwm5@^kSkuwXvy(^0eU_m-^&R{)D`~P#Eoggh*{&)&w$#2ccuoF^&X%@1B+l@?{%NvllxJWuaNZ~C|m71}9STOy?2MW3g$i^ZCgdnYcN|2;Uwj1U-a1mqNrZa2&f*ZZ-!XCzn?Ye@#^-fZdhOI<8fnlFomCgXRW?W&lFLeLYnv1YhAa;I&Srh!FG|Ben;RO8@*&{_?Zk!-2;BQ!?w~D~h4Dp5Js{U?qWTFn&v@P!Qf~j&BM0+7{Z?{k-iVNSnNvumjFI-txjsru9Kh+Ff*=E|`y-gF?4!9G92*hI&|LmsFHeiR<r1R(t07I5ddWx41rNKr|ldCRCig6TOM<(5u63PG}qFA=!=y%n~Me5y!kM-F^R;>2sop?t?CIXo*ru}9@Xw1+eKqOXP&5NaO#9YPiYHj%B1?ZF@R4rBEng$Yt{Z?*T7I~;lne3#$(PC<OI}Sl59Ou#-pD7v<dlW9_3`)So`lE133C$I5Ah<}zmL>(0)G|4ZMegKK#7UZV;#-j1Qxw`pU15c$kwp;=#L<WmkVjZ9Yh_NFYKB`65yOzX0~)0f5gUciSE5Ty!n1|}B1H!H&6CMW1JH*7nJLPCdmPf`mu`>p41Ss}Q$-Pb(*f}uZsbmD|EX4LT196kwO8DdM~x5dtaf_>ySTOG-PU7u!+TrZy6-!$;Brca5Lfkd`byEON%`qZ44^!HSsVB*AP^aeltoMU(xc3sLYUpK9U7vMrrwG=;`;ie$s3eYq&%kFCz&eM2p#mpDk#Qp(jt1`;-!%aeQFw$72>zszNqbO+sP!T0{!O=&=4el<{uO!&9L?fYyfN@InZ7mPHAVg^N`>2FEEhN6}bRA2^)eaRh}l4ijYZ100}6X5}@Q|A?YcU<Po46EMPS}E~omoR!sifTG&!K(1sDCxB1K>NzOqFTjlG{l^`<X(d^Xroxh;}r)fN7*zW(Ulc4i{FxHp3mA2FTMhm7EW#=yZbuA}@OUMwC=Ai41XV(hdS8f)Zo_Qia_MCanv7m@?2L+Nz#NW<dvEGilli(?s<enxXVJzSt%7v~XkSBSKkd{ATawIesM_w%_m(a?_rLk7oQ)VsU62h9Hn7u`|CR7egH=-ute@UM_L4l~_COy_>_*SJQY8+3Y{p*?wY*a@Y2a~h_<hPE0v(b}vGJc!2$Lr-p6V)Zko+$GA?D^2?>^2=LdRyV0H`+OoA~Q<L*hH$Mkcj|^m2e(h05D1JfsoIes}|o!$EoKLS1a&)+I#&tJeDVSBVv75MJdclUtn@OXzBoBE6v<7BTmz;Lu=MW>3F|fcOjz~uI&j?`CK6#W4-!F{96=!Y6h&V{H|YguJwZ+HXedvuom>Cp~nuLJ5_a|v=d1&gRlvSra;J8f%;|il2MLBmdAob*;F1AnC<4uWm5jT9*@rg_~D0de$RTY0Dr4~r1%;+7luZ9)CztFocO$?&atqF{(^#96kTi<UM}6_mL5Hde5s`}UZy16B{-8|)FlI{8)-b+G*~LKSgaAfD>`CUr3RS}O*1ET>1dqN!VYIG$ekR_>Q*jnI&R;St%q-y5T&8}BN*bxlll|SG+V4BTZ<DEBX;BT_2Nr*pN>_X8hs92vU|%rF;*pC4SW_i4WRNY_Egq1QzLKIg-~Yu(qY@dAOD}Yfh9NWg>MUh=ZJI2q94<pZf=aKCLB_df*>_U?hl7CA*M&3ph8KuPR0&U#C^CiH1T3=8OFrvvaT#p0bd7QY~_Ye_i~G}*0{vKv3KpWL~H+Otqc%xtyh;eX4=|&_YOlBj8wCL9=U~0TI^&kH_PUrS<%6j3M!N2%a6@+sxCXF*SS)U^%);2Q0<R$KNBmvfh6fI7GA~ya{7sroacAvbJp@j;K_Z253UpK^)zVA+R3SWUv4qWVP-Pu!ZtmWI)dZ26n-)l^~Yo_g6VY|gok;V6yYZUQvT=y3;S5J-JFXme+m$gB6>S>4aMTR<icnnm<}aOWRVLDQAjfPgUcs{T-2K)Yi3?hFzXWsKnibu3I;HM6Ch6qV^(Nlv`P-wf!I@4W9eV27row*x6(R|@=X^bMSo@98kA(EjBUf&xibmi=^gRpqdYnh5hzJyAisD1kapc@X1<9_1aCglm7=#)Y^D@X12x!(p*8`V;G-Me5)}Vcx}C2^PLZ~(tXmvK(qin*$c@-e<|@)*sU-?(STch_mYGQKutq|7`D03%^4r9`u#+<%9+i0m1yKnlSrqM2s=*n-M)k~F5>PH-E@rHWRy$Ej5So5)r;xehqlO~IIDh#FJT;%PXv8L~y)=|CcOxX*F%r*7fPq+-d3do2VhVlnJ3~ktG}(4I>wTtOI6KR^e6u<yRNb-mnuuHwr_h<x1x%qYWr-n`%YgniCDvQEJHe4`$>LbX_7(-;1DhET%c#vAvfBDXW0$k_xkZ&~rG~N~lf+}?zv_|Jrg49vwZ>~5ZzA7T_?d{#B@{@9Or}F4Rnw!x7KRC4569>$L`Lv{I9Vq@tWxkQywZnRsh({95%l!l-{e2wFIG-iF&86UQY(WoH*3?l@GJY*nZ$#%DSRQqzGCWaHA#_eNeTIuz*&Y`q};|in@2J9@+GwQV4T9iT6OC8yAEAv!le5pd|RQicUNp9^NZWoH*eWz>YPSkcezVEC|~spQozUB)S0vdx5OgX6O)@dM4CZj-ulIq4Sd7T&U8jx@9+RctJ)i)0PHgq?u=|hrLRA^LzN--g48&K4}_4e>a;VTaO=NgpxD7bv{vRA#(d<L&ys-hIJ`%|jLwSot4cBk&UtLrKb5=VWJf9I(BI$vlDp>@TGmJS=5iQuM<?uMU$V+>t%*{KIPHZxTsWbE6bE%GiAWDK_0Fdklr&gg&vJ2Kq@oDnT0hvbtU)cJY;nv?{bP}l7F{WQ2TQtjh<VzOLZPdSq_q2_elC9daUDX!GY_=P(CnuHJ&yP_jO^Gb0WT)ZWVO?m1i8w#WJ&2$YG$1OAxVSjc$&MG%1e)AQDToCNCRqtx2CWWVJfaGaxN&@l*><qF5kPs*;*NLKVOTWn#r!+`Fg>Tw9;+DH|A-$EpN&SW*D3C?23JKYDY&K$TnmLc_LHwd)Y8S+8ztFtNDuuX3Z%ROwDxsP^z;^kRB4nT=<ZXmzPeoQLUM(r^sfqda}_+jr~tKh;yDmk7n8K4M^eW2iUO>u1Y>cLv@XHn6Fp_%Rv8K*?z6ynx}J$(^|;$uBbo#r8>|Q(sFsn0mKRCVBJ12!maE`MZodY2J#myEx=%o8icKlpVCknyidl^CKJJY@<Jw3yvdo<4QGGylZDMBlbnT@9xx*`2M~(Y#7`a_@iVf3W-JU{*&l=Q3K>2ETU4`$M+V6vO)0`asnq9PdVG`@0t+YY5-0THUF64Boc(yExtmJ+=__<{5jP?g*U#j|V8C-er03xj95<v9g1SLhX3*!5vb{L44K1!bug+Rs)}9AJg=FQN9ZvvrD|`gfmEiz$p7^oOULcOPF2=$;jSh^tS{GC;ATYSdRmoWda4xFaeB~}?b3QCJST9NR&}p0`-=XK4C?1<1*-LZDI{Z+i^TC$T8i%Q0z;I(g5X$3QAcF1;;69;cYbl4Y&G2i3=23R*|BmKuOo@ACc`omeNtaMt;RIF_WSUh)6Zj|gud}5sVPl(MGOC07H$n4})?}bS0vy(%gMDuo_~p(iGK9GbDr(Nm;dU%L5jbWhz3wg-NOir}Tc?8hH@6dku$7Hrb}|%VZaV7Sn*at(o)2v5mWWEhM2W_vL*gxrq5)O>7(w471qM57@0C`>DfFqdBDR&bCKo`>?Fk7!9vuUN1YBdrSK$z+Lk|D!2)Y#P13~5uEZBi&hDdtbA)M7&%HoOJC`J&q5~?XGi?2Dam~6yF1*K=F+T$=}@F1&FP<Z!Lu9k~*WBWXU@JvhBvjm0;@8yN*!l=ei{<lmLau6t9$_jbgKi&4Au`e(d!A_4n6hN6iqEsDE$>@kmn?wape@FadAUT;j^AyD4uooZYHX7r>Z-n{ze5vC@SM=571UeDy=Pw)W$!-sF9g5Ifm!S`ac`JsLXs7=2y_^GPT7lJ89-1>J-ua#j(qDbiF*JSkTb8Ti@>rnYSCx{s(u-CVo)#5lJm3xKsIE3)UYWyB^FjhQ4F2JFsw^`{peO`mTH|N2iX%5H>zfmfU_4uLlLj2jr$;vXI_uF5xEwu{1}b)H<dDO=gMaZ7?+-Vm2kn<QWuO{#>Zanx!ekoKGod%qi;26hB?-95v=Wu9nigTo**GCW{?`eMuDIc>RJ2(}U(%?KLzA2JZ*qMAWkSgyUQ7;7q6;-GvTM;5ul&Ll>1*~>T260<Ew3-9XHfC>M<XcL`NDK)8~j&J6&NzQ*Ilj_@&2(>Trl#{SrQ$JBOw&IHpMdgr;_Op;<TyJ2;xfN)O#|r=oqDLm8@uDu#goO`>go~x#2&_|F<L@IQI{(<^^`P8N<7*gY08$nH80%SO(LA;&rO@tI}3d4_;XPh39c53;4zvv+Co;E~t?07o@Xk#*yY$z+YL;j0KI{^cJEa<d(GaV=-I(4QVZ;{V!<@iqI;6J;1>gQpLqaB&+|E%&G&!A}kxOYT8eNUo!MHTxKZB&T=`F^Z*V-)m0>0;$I%Me{M@N*^HiRIBS$Jqt>D#R^!_Gv9oUtvb|13&w(YCpUL&ic?B>y3Qc-#cc$jc18xl8+ka|kVACGTM{T3iM&+k|JJ8kv2pPA0YwfTq8=D;zxMbeKF+$`{KW3C{Eyo~bL|i!>znilX<by8`{k2OUxGsHnSxoiVbbv7`YR44M0>1~j<#~Da>H$gWk{aC_SPEQgD)ZJ@_dz*|<k3^|SEn<in*wJNK2Dj#Y#Y1DKc#*WK_pXSmFYs&6s)3`irac+Iu0VY-}$%NTp2bFXd2vpBRFxwg4$cKq2BJe6ca9}0Y3B<veovSH?v&nLRNc=`{cw>vP+I~Y-@tvW5*qb7a_l~<J3zA6*GQ9_w5k*alpP2G>T0fsAOCAZg<F~%1{#lfS5W_>L&}a3IPW$5ZYhn`@B6ETQo04Qq^Na{uQ`N_$x9$Z?Yk?(WPbFsw27toZWW_?{SW%{yk`vhTftt>!;7>2V?>5uV-y5+&!pK;vkwLP<XIui#qku{rB4-EgYC>vNGCx1i`h(u1w<V1iG6$^5+=N`tYMsi(}}G`sXWAovX)?UDCBb9(aG?w1R%_0mpa;9yl^-bMHT_IY~5%;b!DAa4Y-n;hUi~YKpKCl1O8o8P*Xy64g>C;g|v9sio)WDn9b7r8?OY*hd!!^%QGz?k0*Kes%v|bTTiRZ!8n%DMn6=Ge4%F=;gsBMs+7O*`Sz$vqK9<NC%r{peA`CpQ=Nf%u80Ht%S?{<Rgp?JJSPXPsGqW;5d6lb)QH{xxD!3#)mVqq{Gg2v_5d8WE8`gXEbh4759cQ8Ud+l6O%XLFjBBqg8iDMAYX5!eY}3HPG>)NeNx1>It818xP2(p{q&EIhuI+w+d<)~=xnPI|44a?hYojL0fDE<oDcFe1)F1sH6u*dj;L30p(_T-qgkxUqe#irVaZNh5-z-Xz*FtDVNkZ&-#-ASq||Vrxu%n&fX{)Mp+Hfe*)Ol8qYIQVc!@N{AVbj^mmhSo>-V1*%y49|<=G}>MpEMyly_voV4;Tm#Dv*aEhrqU1x2Z!wgbeRU?DC~6)L1y?`ZT$)J%_H<MP@Ek-4EehS#T8;*oUo@{P$==UhJZo&%ikKYIRcrQeFL0<g6DvoEuHHGeK`juwDu{zGHuvB>8rAn_lPp@-CjJ4%t)VhY=ohq55yChl?phl)=lC73$M)jBsoLCdn>{SoJSGe1$2AYe!A*T48jlb=0#EU_9r^caDZN>{e$AWG=<0uikBaE~j=odcyO{D6Yr7jYnKIC}XtmWaA7ZDe@JJ~|-S12~Y=Ovw&9HStnHh9!Xq#!_eyVIWEnwJi!fecnXQEkiB}tuPus$?XCN^hqL-f9+qlKLB?%Jb|Z)yqCQQAWiS`hp;R+3Ru=sP|+`oHBm~4<;l|lFH>Lt&9h@YjvF!GAqtJCbHO#wzYE0y23~Nv{@VcB=f~o*<|^sM@C<O+t%qo9)&^u>pts;Qo<IK@XgZmJ;}^D)%LJ6up8ipeu9@@S+|PA^%8V&~Gf%dRla0^iFa(+BF!D)*jNzC9t|atOlGCTyBn~*_Pi8H7s8=LrBqC2oiK|CW1sP%ekQY<DB^N<|lrk8XHtG7`2vwAPYct4p&#c*LrELv~z@W#<H>{ZQffSMVBL)EJLI%&Btb~u~^MSZ*o(|&uuj<XpG)|T%42_oK{p5HoWm*wd9323k{7^uXqKVZ=yEM}oa%y=5S{2;_{E9}ZAO&ul$*4ZGIQk}Y8xp*?w(a9Vv3q&~(2WL=vpx*=+1{AS-&@jfwYeaLgLza+cB-lq0ckB(S%|a}8KOhtWt`Zl%u5;v45KD4`Qx}<;5!5(LfjNsopUn2MDnAv&cqzWTvw|;i~QGV=Br;X-oYUaBvtxVD8UVrcFz$0^sx1#O17k^sd&9{<9C<`ZQ>UZUISE4xMQ}okfKvD&mb?3K7<8)fEJazF#I`OdH@v|8bwEMXHNCP$o7ZABsssPvO09e2=FRqW1_&XlB3d$xy@p=H63fGl5`q;7uENYj}zqHNi+3ZKG_FePhN@5u#G)S9J@HcrKcC}xYtf%<yB`&YyIYEDe~pKYW`^DO>N~^*YZoC)3JtKz$`-g3D%~8i1VA~y=~+ZYVYG0J@%EO#4t2XIbQ%&VkNq;@BdMbPM-`TwwS~U5dTr89^r*KkRKDnQ$i*=*W16D{Ir@!K5b+x`Z8FC{3ij!y8%sxFRk4;@N!iX1O_O;%xvplxee>G(F~_6dVR=W+`?27;(?8$-m_}b*vVCww7*s`fz=f*r9#Qs8~XYyLZKOGwU8EncNP^NH?)6;7kB4Yh~)~J_y=hE{(zV&7ED_QDU839CY+osQOd=8@NSNen)P(zE7i+T+fs&Z@c1MN2r1vQ#;WKp7=r`$cQ&(bbTm0TcXAwL^RiTnAWU@C<}{*uCz{ji3EBJxA_fYQ=OGVVP4PaMx^*Eoe2C<=KB8FDjF{@Ui2d3u=YyF+^SJR@zHH*ng1^37eL-3LBNgu@AgI5%kg8MXnmXTDO2tE|#sF!(@hmFFvKGhOlJ65kBK1|lyYRG)$E=(XRC~XFdE0e$V^72m$bMYiIIM;yUQ^zb^nT0~I~?*bG)|G`#?%9uS1i)uDB;9ogZoSB{v1x<s#Byo!j+1ThogD@yf2v@?ICaBOem$kyoB`Q8ShD|b+$287MwiKcvcUrVD$6ODH!0~e4cJH&}2y~@7%8FIjC6sMQ0Mp4OGui^N^z-vpL+p#D>H%hQwY~F{7OSD1h3pL1_*B1Rn4SkSr$h2!SFIeoz$E3i)S4fR9oOWA7D|2~b_96q#crz?>MS@tX6myl%nQz)9KiHJ1T@UOexNLPB?R`722T^6iL#6<LNoGSQp0>0tBAj)3hEeGU~rqiSy^jw(Y9dT2oX9w@xVEJlGW!T#IVFMfc@Ry*Y@j#U6Q86-6(@@y}w6ocs?$$Mj2J%jSie#9t8GU*jf&bPFk523-0p8E_9(Um&un`rISMWbFJL5QvDgCF<@(Xv`BkN~pkb-V0;%YLz9(A%4idlUwhb+V830XMXY3{H<D2<)q&MG&941oSJTH-p2>hW|xKE8P?Y-&JUYbC(r&pUvZj+b|Rj^!(PN_d)*w%&zs+k!uPVq>+4NF;%$^KuGiFCJ)H|a1(qgvi`oI-@V$iqH0c4nh$15CN2LJ5LOi5%GTpr!RJ5rUf1z$^7ZKBB0ocg{3j1?hB}hY?ZIy%*F;gBywwg`ztuzXN}QygrXgagmb1iiC6y6P&>+Je&E|FN_%GR`3ph+P5;-JiLFIflLA2j6#et@tl$@#q38@AnE9vV&-UjEDOE+ULvoXDa8j=W({k`*i4Nw}@<#LTuMk!)Kjo5G6TD>)HQ0O8iOLC!d6@L_(UHi!IOayWb#QIN2!{6@#h)Sz|ebfeI1JL~za7{7mW8r1e$|=9ilm?p}!WqajuZNxA2n=$HaJx4Ii&xk*YEgyeV-ATB7e#b0u@il(QDQG?f;&I_8wh`?xCrCCYz+>iU5HRO0hl>8$o%86t?I(o794bDnPQc;BChy3hhkGPk}XqTeTaR?ydxEMFE!x&yEBF3%Pfx6#GJ3j<{M0h_MqmieVEo2?=4AAm&80u{65yy#w?bxr5&30{CZR4RQ%r<P5a&vQ~(QbJqyob&R+<Tr^d)0fH;)vuYEyV4{&eiF0%4~pK^Fhnc9QDK@Jq1+gHEy<xz@I#D+{{?E|^a9dW*(|3qHh(a*3m94w+KteF<OhXLN`fG`k(9N)4tN>Av0?_V20r07%Kfv?ovzIO!#@^8@>`goF$oN$o8-z4jjGr>&w!OlVx$fQuo5*<Q~Gr(M*`<GAVD~=oq2B@Pp@YX9^lTYH9hvus~M9;vj!riS@IzZUB{<BuSc?b*vk2eiz(1R)uC!3SYBK82FP%XgP0jj)Fl$4gi5jW?mw*HpUuWw^7=oKqS=B?snM5WgMnn7X?9kW~UGbz+3E+UJ|`sAJmB@P+-?xE1%!zak5ahH54+<_v9X5T2a<!zGOA?b2P$N6!(&|IVfc;!b(khg3-yot5~?iUpZ)b|m@3`|l;uxuTH7`7Eb19KwL`gXTyRkUuEyA)-=L8u?A<%aWR_Bk2eo6sK3-T^w%KSE6hzpPwAlVUC0bO3NML~rz<f<G|3eaJb>i+^MKqO+}@QsOPSkk<w_(Ia|#1#}f@D|k@LdH&qI39IIjOLlkqbb*6$p!w{2pq=h6(`O~FK6BnD;MgTP=f=gPPzVsY^cK4uHGLynI=FEf)P2AizLyWYI6wvU^_TeQZMBVX7bPtaWuG!n>Wn3n0X*~4w+Sc9AQel|GU)V2D}kxg_&h<1dREie-gY`5a?h(7uDqm}@!hR}6Lw~~o<LIYW%+rwt?mMZY34(gPi5tGH2Lt*x|`%3A~F95Lk5O_tRMdZ_zW^Eu73I}2qHCyx`(Y3u1)1iy?#1}0L@u!tz;q{2&R!`EefVHun5yNbfI?LiZ&0=eLx!upU1#W><uDlP)A8-4F-zpsm6pg4AGdw(UT$aJA~A!+z0Lm-F}DT7t!RB?WwB&u)F9(6fU-dlH@~L@Kb~{n_8;8%qNuyK!WdsCloq;^U6e&xYMM=G=V*?PC(BDA8o7w2d_CnHQm71;>-j;L_jKZWi6!lbQ@A-?~-nOF++fTTA%yfT`|47;Y8Ct7S%WTOl+xmYiOi}q=2NAlApju)<m$z!OwyiAz%gY3sL^2GY8?c5-ObA)>XLF^r=wKW_q267FGLhMnI;SAApRSfU?&dArc|ES6t8GUOOzBTxI&Cp=EGy5sv1hc2EpZHnWvSZv-jAtw8SXhsAjLTJx`Gfc6Q!)OuKj;>ULc6A&}aA-2s3=pKIDxwod#|36!y>B+gA^IXE56;^<a1$6B->u%*Qw+(ZIP%3t2pAkw)xfodP(T#iy_5gqJUXcKtZ-jQ$js-bI*J){cc6kQJ<+V^4>x7Hdr;Is`=GEiLW&BgLmfAvxROx+eC<eW4W#|I3zf5HVn&t)aV=>FGdiQdG=iAE|O-V^)X0k`cfIWs(m(xBM=V2#Uj@{xL$KgEDu{UAxZ6w&Es|+o6pzhl<;=KUS@#=@k+e%wV%;mvdz_#&fU<TUl&Q`q6F}jDcXIqrL6YGHdGaCkx_wx<im21)pYD<e<GPDOwBq&<%TfX74=r&!{2KXFDnf^(2C#;A_>xkqn%@ktiF{XII;nnN`yP#+mP><~(UllTsoisma)miE3+ezfPzk4ota#~kiQ!pBMD~!{{GfzznXuo<A%@|)oSuV|rmNOyJL8ifd0G)~F3n|J^ih2-5QC|8XC}RAAAd5_ecS<%<26uM=8Qg?ZgQDYWDMw==$YCaSFhAWGdboj*{cu>b01e(L*WL}LS!GWq+Wep-wKEnxvDlRSIjoV?n(_%TtJ8UfM&8e6+|uWgXtp9jOxA~mywe&!jf2(rdd-uk5?7Lx@%TuPpGYq8Wmmv?Z80V_)N~~MCG$_wWFi*znf`6&5X^|g^cWMXTbM*%vQUB_ydEWKc%czLMwYmw(JwgEg}|97F=?n&5GrpwN*#{gbl6JzK|dV(E-IP@T;i^Ory65pqY=}JK=6?@kU`2vEIy4dOzX~6rEB*zGh#<>m3Ip1)}NC(Ebkog!9?@bVMt{1f~LaH!lK1tAwf5g-<GB`>@GPBH9^}CItq;M(bpbo|B%0sO1C;dK}>?smAZxMN(LsC&0lFZY4}(lm{Os-?UDMaqWUyYFQ46~7|FWa7iCb*g2j<AsCak`_O_jPd~}uI_(Gd*C?}d$3A-CK8yz+&j^jFl)Xs}M$9R}8*M+%R+$h^%3&p7nmnzW`Cq4yBfbl|2689#hrjcA!J@BL|N4P}*ki<eZM2X>^^Yr|G$rS@qY)&i{FZ}mNT24pdMq>V)pkC2StYwYqeLV^OASJ4d>%_2Pl5=&|WB(s^*CYuy^W`~Z#e|?&9L}!OSRq~9<qFy+5o<FfzNDB%{QxbnQa0)>;#XOpq0)NsA1v%m<dz2uD4<rziVn&<x-wTJT@W-8Q!klJvIAx{h5{~KcP=V}ac$Pnqvz#T-{M;%xc|(XH_3BsvTt7ys(+s?*g|oBY9&{hM+CA^_-_y{$2B`ePV)}zK>xp(1^6~0qR|9FTH|Y&BdLc;>gq{t%)w+su!5Lr?0`gAS&|LzBKp~`GD3oP4}p!yFO?0q0uA7Y8xZ(@<K!H?sn_CBJRT_46;ckAKCaI}TlS+&P+SI*0F>{ISAi3~8Un(hr_j&_KH3lWkOPezp1y6P0cuPj<lQb7`|U^M>@$6R6wfg2d1y`m|DBMS85x)kK-YA=lQ$qZxv>*+aPB|1NChq%?^@0#i}ZJjKYFIaEPWOh{Zsn@gZkcp*DD-0@JFQw?*)Ez6zvM?r{6k7L>-@faov~Bbi)v{JPRF-K0<Xsf1N={M%LRF(Wyd4`GH}%Ita-^2iE#YA{1Ow+9-OkJGaBKdm&qlFr^xq0QD`Ip(QkY*hc(s6#=q#DdvQ3P4_?%IL78IOu_G>sx;G%bmNABzu9PTUJJlb#ho8e9SG~Uv)uW+BNrWBtgBl7fD(5ZTRt49F^spt5Hv8Ko%vE-PstLZaZEz$OBYX9P4Z7J32GP`xeWnrDi@*QkYnYKVARtFJt6`Qv-R?7+a=V`tFbh)k&k;&DcT*c$cVU{^41-j#uh#S9nTd#y`}n;fv!g~yU)ab<x6_-c4=G*p^-Ttq-;iiESBXrE$ZgFow;NtP_OH!0vf;Ix~!~%v^21G>eve)O0V22)-<O;6oSesDw=Wvn+N{DJ_f>EJ+=(0M+SisjD+>|Dh`dQ4VF6JN2j3tL;#MBShRF@4|HhR%g+Br&uA;$&7{py4MMuMIrOcfMPX&XFN}ajOHPoYBXw1{8g8fv#_B=5!KK-~`piuq9|PMO8vaE6@kMTD<qZj35f^YDfn$(J+W}I?#3xSiW@|C_hhIulnS5hZ>Wtg3)(0m`!`2-PtYIr`v@sf^V8R$^K|6HS0zBYl_~!7TPTiGNmV^(S{3G$_9WEeX*oNm$_kpSnwy*}B0clu+LoU=-NpCcLyP8_AEzdgw3gBdF&#pKf+sUzLNI4ec1P+JVGnSHLZ{>JeD(E(g8By(RDtoCo@Uo4t49J2tkyD3q%~H&hx*_YrQyGQvR8>oMJQnGp%$Ujd=qE_WqcXB-SZd&oY#4!)rE<9mbsa>37R>(7#ra#p?nYiD%+`;CidB#4FqNJoY|J`@rhkMRha)$eT!hv<6Ic2In@`8$t59Dg(Ln*OtV0qDu4F~@qTX$*!4JPOq^?Pq76Qk!ACy@J1Wj{$nQ3H3zUlH*FtZHa@t(0B6mM=xM8PQ^HZDr%NhwXf()6LY=R`OA?!>WAH5-LObTSZkB+Cg|KVUJp#I_fj_7xJ2AA)kqUb_Lvb^M-jsRCA})Y93g8CI#p1qI>~MvS&gCE9(Z*21a)*l9m>wG4c)XdYyrf<d!t3HnF2V!mG3p}$z+!fZ*-I^y=IDdV$}k6Wo_l?9{ZJT!S|EE@32-J!Il25A@j_t3(1Xmn193QW;ey<>)i5R+S>3LC++HK3ltA;G#iMb$)CAWD7UH^5P=uuR;?FPmCMq~k}ZK(>ep?kvhM`!FvlX}e=14o?eFL!(dL&KOcozq7t8AwQbY?}=iuF;#i;74~csfwmWBXPK}w)vadg>DTk|Jk@B}-yo4ZCgsLd%<Ev_%K(?2k|b!ifnyR3tD@`0gk%lmpJ*&}R?rCTo?GX^%1t&FsQF!lM95hRhPL{Q;rGItcF>eV<Fl3Pkqqei2GaklfuQeBk{91Z6SgJrjbMj>;!;Up?Xk876R2NcdWgfGIJwB}7!3%bK~tALtJ%=$_bCctM!tiX&E`6jCA)-z>`{c%v8#V?2pq;gb3SZ*d~5>;5@h4ezxe)C?Wc0^Eg0p7=uEIs1X?Ovd%(F}dU~_6atISiQP-AGV+rQ4gctfRd@xCOLvknNa}`J($>)MpZYC&kmedhdP-DiE7$GrutuuD+akMK9G^Muc%<b5}Ws{(elJB2jTCVkoAUOo`Hd@BR{qv9<%WYRhS$zTs^zj6Ey9N(v{gcHU_gA8vFnVd=6_}i62N71!Ja;>&0}_@TEA+El&wVI#+<Go}M>xwQvZ)BxNU^XMY}_C;vr;Z0NxXU*E^_GU40@<Y=UNs@CObY0xtajgmjER7lH{pN!ei)TQ-iI)0|l3$V>OTA*uj_zyHE%4h}9GiovKO7vh9zjh0<$NxK-%X{tzu9#^WH4)0HV>sZKfQ->APnAoygDj2x5<Av$IBrBs=GUKB^)3?(P1by?4R#zy`BCL{P{!qLXuA?S+r=49PA3->9&9^B;%!!kY{b=5R_rvQ#mF+CBg%nX+GHk?xBiQwh1`_zil5!rJkT&W+1js6kM4h11DBqOcc@5mP3uFcx9Y=fZ=sYn6PSLDuo+Kpv%HIAgCfHs&Yuteox{AEwB);?u1KpBDaj7qDghzTdiWlEU25N)C4R%ux1(&J7^ro1RNWIaRX2P{UtdxyzykIq57lvgWG#pem47H|wck)Agm_i+RFggh8Q0{0L$&0Au94bmT~aW3*?=R%G-b<s{}o7+s!XFxBiS`hcG{kV{h7i2Jp$%-yfL$t+fK>@9w!$uL#cty|}N{F*w9h<UBJ^O~!%0fQC<9>wwb}mIJ19G#y$PEwbG(aZetnh}Y3ZM*Po~r1_@N3mOUjdvWZUJ)WDRubtd2?WP9DG!~LR*#H$sP_X&w3Rj1tpw5X;2BNWdHP<-V{s^xCwTvCB!)q8vOK>=PowECkb3(Zqvi*<v9y<LK{9P$254*+$j3cO%9x7wowO;RDTG#ze>(Q?JkV+M)kCfVIXsgmDub((*kF%|44aE5)N&^4+1zHlj1nXKwy+XXN&P^vJC-IT`@t>wi{Hf1upnwSMOQ?Rj}R@-v|oj0yAUhxI2Mr)MbEI>c8CmM1*J~lk&~4&i>+0cOyHront&mhn^i+u1Rvq`3~#`+;P8<`?~7*k<I<`Vjp$*Vz`2105OnA9{kKpP4|2JwT&zb&LllGOO}!{q+WXQZjkF}o&8^l<fopJhMEA?2*)*#kiGfXhBchYBWwpHDHEe4#1gb*wc`i}32DwV2rKD7>0t#=BuURtXen$n`2vb~ECka(iYRE)?Ln5c*i;G&&OPsv=$Fh`g4f){=+{9lAc!bswO&WB(sARJm=NP%fvojhMD8ivNSViE1v+^jEa*$AssT=&bh)f?L51W@aVsg_C#?Z2Ir9u`1G;46xfek3_UcSdvIp;XB#5p;O{OI8CmP0oLYcxGQF;}z)2I?h_<t~VIE?)K?q&K+vJ+YBP}PpjD4ZnDf0@Zf2K&+~zAn99$w^FUoJCiFRzW-7`FuYe%CDts)&~g+Q6CJgDsUWPv>qu9^^rc^6hJCi4npfCT&==C;{i-^uv)r^{Vkthe{_fw+JGUkE8*`kj~NDq_Nz*p4kHnF0@Sw|fr7Bb<vV+!42wyeqWi-_Z8G~G65{ot)*p@?z@rB8@O8tton6LUfgw)S`0Vnt7LYUMB<S_JHK)xM4w%A$-!y!KnapdNNgUkWd~~2~QQ{GGCu77@Pl@X%X2r7NuvZriPp~tGWK@8!tF-DF7Jjrac>}cE_g5hwX0z4-k*O00GtMRBK^M!RRy9h&=;pJ#_I)g(8@}4xx+F%}@LDeJuH7Nkf^Z~&wwf>b;15%5+9Aupa$N8V`PWE!qebTLaKowIj(`rI0@33{{P2Xq3Yj2{BQaL)4<^m0R3npjxt9Qr_qvQS3I~{=YNBxQKf<T5y}-Kj&yUymzD2SZ4UP}Ih--$!BHy5n4m5jAYHXQMq=5l=&cXY;A{dKRjW)mnmTZ%#*n8{SK^l9(`!aw_XBHPftlH|s6L-V6<qHhQM?^e+1o$JQGT{&uXzYPcI#|K1bw_AQsjAi?&!r~DyRUVXvJ)DQC3BW<cnQW%S+zn|cIxapATJ|})-X&;fdBd6Oej8uWiA8%>kE(Oz?L?U>B~R_X4$*XMNH$b;DnTDM{v!svd*@ar8PjDc%<ogfNFxt+g7<`lWYKkb*fsbfxd<R^rH&SF;iHwn+C>S`JqTZN^ztp?EAQxBkg(;uz$<?zqC}XnJuBmercz+kbnbp!Km`Ue7M*0<Ov+vBSo7AXKL?fyu#U;lVjm1Ik3?c5-b{Lf|i2>S`w&Kf{xn&Bgnj|F!{mT?djE=`apZRhDEaX35Snn1q{A@!N4M}xMjFd!r4_8I(z1H8;xspciCM8W*c;e84xr;p5ygkgD2?0{l}n0P}wR@9@*MqZ_No$5{%@wxh;n=i9qrICI!*yf}4tMm_<0Ch6R4X0r@o=4yeKeGb#0zAfCI406e{f6?L(k2YuB)%B!6u;QsfmF{qCJS=TkBZhUHP`FZ^6i4dvGK{+8?CWv1>Fc7mg4UEi%aaXV;>HKEL^6`b~N&0|8wnOmwyQPGlnwmYT>M)s+i1`Vm*-0MSbl&5IHpq59(O@NTL>9k2;-H0!vehqBuIkeNB~i`ernNrm^tecEEjot@LUtUBKiwFHxdxXuC))04mkupG-CW3+ZU=RSh|PipOkO(D@5N+Fj~X2ui7e*<>(Ibd4Fo~<sA{Kvo-*J{*ScTCy153shWdfv-+XLW7H{9k{=geegXoZT0Ff6|+D^;=SAz4%q+P~`(|^R8%uuem>`0&(YWT%w9t?J{?zlR$DCb3|_<uVH@YmTX?pAG^j|V@%B>!6>-5~kVM$KM~9NK*!RDo$+gT|m$zs6cE=g1Ou`Vl>M3Z6`cfj(+6$!=H{qeW0t*DR~z!T4|pPAM(I4o*V1Ug{16FoRz;2@F+4wMcd%VLUkI2LYA4qE2IxM!Q#36ZbRi*9?3kXeQvXsd@{zYKp7d%Y@faFW#m1*zdeZa)SM~Dv2hgt8uS68A9d?FmdB?Ex?wekms#yhxJmn1I;$Tr;9218*euD?Gm%90><d*{k8%sxD9%?INGOruU9ZEx5=Od6o6w#u?<i8m@Leht>`SM2;PM08zENmZ~Z*jPCoGJ4%s{eTW;(K{NYOc^W3kI&XpAbgiHZ?dyp4Bz*KP?C>oI+00ibg5kcrxmJ}4;J{{0ZHy%iS6v%*6vM>c8Ku`by;JPlmyL)Hk8-`w~YQC!|ip!>e3q}Es0dWDQ6sST~L)g9TXM4}u7~lEt)bI3`a`vtLo~_Te)c>c=n3JXTrqt5e!CkrS<!(=;e~In4^?fl5r`B6*8-Eo&(=pv5?r^#Peon>YS~Cx>JztZ{HkkgEv23AetLxV1v>3xoVug8r=T2nODE89}=wig2f9Yd?pLJGDXV+UXt*W*5c7Oc(cl!KKNh+!}A|-}*{`9_6e(%wpbQ6E`EgEew^SV>FPE4FVOX?NZzaS(r->Ya@_j)I%1qtl#LArmptu%LNao;a>OKaQtle&B#4O;|kEGg{34o~~$loi5&tYQUgHl3Y)J8fAvF?S@To7|_FMu`;r45@W`(|1m)syNQv`t5Z(rGGo;+t2Arf3~z4$_FBVC2#>ufe=2h+GkVyU7vJndtLU5*VfLB>7|&<YWl6Zz8+o5oLs)>0i{i3B6UsLPGFNlF9+aOY8ezcT)Y@LP(YwOPUP~Iyi|;g##uS)V6@Q4GmVUlK-f?$+ek~fY$mOQ#YHWhw~-Kxv;`=Sq(Ore11_&S__WlE*78nIE40DZ<t&nVVBkQ=s8m9UVmeJbg<QIm)QN@+AGq!GAy9zAnL4VCybg2<DX4G?i9(Zv62V?DCT*xHN`+v=a4{apWA~>FW@qXWR7wG*q=4tqWIS$WQWt|NX)oPKLy?S_P^ZwA3QZOl?=#{`o%bmi`P?TdSr7t2J`^^QjGfZ6<X*Z8pcDxuqm5cdB$&?wku-0#DbP$PlNLeBT<S*NN(hw_aS67MYq8f`k+q7n(l+W`P}~=R^pWW*lsZs|%!m13PDW{>%C&&zoX>4AFF)JpvpPTw_KhB3LxO<7nDPNZKr~Qdv;<*|>Ou<Uh#EJA;XYkH6ane%mKsSp)><om0G74O0GMuhf%-pgpSESJstL1_^xLA;ww-<*Pb-9M9M?V8+8NRZ{pGTn0bK}vsu7xFGIgPhtC;&M_+_!QX-pU<f|WS;emYy4vRIP2bSDC!VxhY7OFKFCub9%ZQW`0Y5?`p17@H7Fq<CNfXrcnqsUk20obj%5sjxhlNNE!UNa+;|pf++{wQ=k(FL+~ht(}%J!-@eW1rVdeo5+clqv>!22$0f4SJfd!mO6Elz=-m>id!&aY-RJZ@(ygJiY8mB8)`8$B0mcflzcF7k#G|5a+0*<C&ZZq4oDo3bUJOBFbK)quPmgA=|0bC)b(f0l`?gtQdf*A#*}%)q@*-g%!;U2I;qxpG_?N9SgX$|Z+7_<Pv~{hm-1umnP=Z8xesH`an|<w9F2o4X`b0XTAH(s@nW|eDm9x2^8S5`v&+np@z!hL<*d4jT}3;ubr)gVf$7NlUzBAcm@I?gw5oCo>PrKf{a4(;;0QpayQgE1qPWtb6ndA^62y;aZQu|h_DnYm_aOojh*E^>5eo>mcfuhF@bi>r$i&-dt}4S&HJ6uN?DCM=M&q68)<c{6Ue;9%b!U;QA_^Ndsfyis6Qsn{GoF5_q`6v&aelWs*P7{Liaodc*J&}%*}8n|{$Zu9lzLv?0uC~%PY<26eo#q4s;zd0P!G*1tM=CS)+rtHniKN+(x_lxhJEd2GhWoPkqU;ncq*D$(QEC!e?8;(3t2V8fyRIiHTz6wt`uW_F+TA;FoCo!p7>f??WNI^X8ZRime*o`-Dl7I)_x`3`rm3XIX|l!<4GI#0JpHWs-C&PeQ{>G{OeEiH=U1>s;=#MVqYb0Ipw7nW?a6vI7YFoN<Yx{vk?azs%3YTSjP)I07X#X$HepC144i&8(BsCQm#A}S%fU4V8Vlbj50DGtUi?!tbS3Ob;!Jl6@#37mdS@pN8u4cA0YITvFGFR<EiK8=P|vQM~tkU4GDuPD)0`LDM<m2F{m_`h{mJ=00E;w02m-Bl?jC5U^JR0Nt)&dlmg1r3(v*GI5mnj7z#1P450y$0RTV%01yD4F;Va}5Pn^UAcUBt<&V5wDjh(sF)W*10z{o%iV5ITo#*G*wM;6jra1j!=;3)7+@Nz0LEJj_GyqQKyD%tF78W?}A2K^^zsUzS!#d@N;0^#LHrCRCYfX#1u?ge)ec&7~v1<t!{`v(}^y#IfY`3^>W||&s|99>ZOh(<DA@}&zK6{=PHm3*bc37duoa(6a(gh2{EC$<t)<>kP;Uoo~uRL+6g+pue3U{79fmBKumho@>KwQd5q$jop$4Xm%FbbP!(ig=!QGS^X=MT1j=k*+HOaSZnp1jD@07JN;#W*LP$!p?fn}3s>?&XRBV)tX0c@iXaJ!g2JL%_76b@=HeH)&W4{qBD48p9Ct<}qU4gt)3rPNR3QGN)&%G{VZp90N|)B(6Td+T*_}7vv9zT|*mVh5fLqcoUy>B#;FPAveD8NgJWJQm7W{?q1k6mNHt4NTEEC;3<akO@Rag{72zSGS`X?B1Rvlh}@^ntJ4`p)~*XGBb5=5VBFNK_p3e~a2|R$c3b4Fo@O<@6JjRCsi#8sK@u~8ye6hCnf<F?a*kX}x4uj}BwgT)*3T6!<AtDyj}^*O^+vjiD<@E6wp5C>p41SOwm=6U3W%5Rf}oK|;|}1NvUTuU)=<@lWfig$Ve+x^<qot&Jw`HPwNi#a?ObxrfMp1VhJ}){kF+GPVJKh{#Wx~!8ac*244E5sp`{@_Pg;{ol9)@c;S&f4@p<Vf6OT%Dn(a<ov(MxK&%iFYLT%JBZ;?ewC`Y6M*dkS%A!$re5xyRcpu$+7)8*p|*5Z5Ms&l9~{jkGsdRtCnj!)qBf@3rs<^Zl^hakn~N}B@ira8S9VKz3qa*y%c7$Y8A_<|^!)6AiKhaK}=9<8M7QgaLg%#nYkrSc9OXR@i2!D_g{EpU7#@8LL*g2Dn7JoY#}E8q1*k~G(#l&)(q7b0iasG?__g)oblt>f;^p@-JzB)vIK9(dbPTvQ-7AJzE^i@08V<8QkB>@@E?HKVAZKmka@HE#Hv*{vosJy&G(lE#7&nBR5bi$9+-ZwliGB3xPVs(*$Aq5HK?bl+~)v17f9?qJv@6sscVRH!*S=fjndm4T{2r5+GTA;vC(&5JtaP+?F^Yd$isV?%|cb1@`4j;H-(BUwiymg6pgK&+%ADOHQF&gq^xTn%-$lBNr>JZ~JaB8SShWWa*@FJGFL<m)N})R+lRK;g!s%<6=&w4`hS&E_$gEn+b3CtWu7&g2taPZPw-@hx6m7j}8oIOyZgjEu(6aaHMIz)=bjI0seBk8<Fb0;>(Otn{o^TgI#2cL^XwgsEC_i5v{}We}6qf*amc1L<f2ot`onbdlgAy_>`rz3C+=5AsdwBIv41)~aOBP;<FkRYF+yJu>y;$fDUYB;1w)&%wf>9&kh~!LSsV9K%UrVEV#t0i%jmNc-Ar;&PF+4GDVlg9#Ii$mafF4#Ju?nlkCs;!vP;4AU^X!j=97r7axc09sVWe=Df{Abq=Kv<UsAMMXc<QB!8jFKe@_Xx~^EG^>u{*I`OK#$ax5t5%i;{$aQkDb`<#Du?j$KD;LS0AsqJb}fd4g2rsbJ;r$eJh#0}%0eGx<@rI>_Ij>nk<kdLW3Lbf_%I1xe>>$(2-Sd)ntrxcrAgM}p#vCL{jGJ3??czCLJbnE1Qcl23Kc{Bt_t4@Qo1~i8cQ_MZ|iwwQpAAIxk&&~X|5b(@K8?mN#)kMriLnT_3(Wd;>;;)qYd?i0!d9WNkL7E^R7yc`TQC>@y5u_I~;OBoHH6B*@!$%%^$mvT>-18FBYF>X%twD+h~rg&^e47a0Uy#2>2oXFS~~+>UWz}5o>ubBt)||$I~2X(d4p+wa$3iLoE4U^08=}+_j+m@x&QkL-nvni*KnQPQ9^@g{=Vku+7-EO|J&GS6o+1_iO4asio9kK;4Xrhou$zs>q968OJGaS^m_f6}l*3Iz_;@4N+F(UCF-I>BEimbUK*CmgsA7DM{8nZ4bu$eVDUL#kkkE*51rcw}`i3B;!y3RV3Z%_PWd)gAa$@vglioPVhp5z=c&C`ay2U6p1Q42u@o37?km9^+fQipv@)E_hH4P`B}L{W#NqC1w76hx>*@=wYxXyCT3q=M`N*oo@R_y3iMel<Uk~)53tTt9+(^>)p#WmX6{Dev`x)U1W@BGJD{qOk^iG*Co6=Lm*ayFDUX$MxT0NcOYEK?;v^M&d{VS(={q8lDtMH+^$|j>hBUKKPY?&CSz#mr<TIEY={z;(USZJ|nbM+>1gf8314JPCdFTl)dH-j1V718K8O*|HaG&Aev$LTr5?eqG8Y3D|r4go9f^OM%lZynKO=gmrxTiq_<in8X(8PuTAj`lmv`HAa170zpiT<X2m^s=6a2Ic}u+mo{`p3*p=pxaC7}?{LETKcsVd*F3_NdBUcI(AY8SoSqm_t`?RA#LNX33^VWLg0Bg+hrc>I9qs#I;}^f<w(&^5rCc6g%{z=>5uT7&a)JO+b>FSZ!y4YTd@6(8B;N@U12O{H9>fHgf1x@)o>Oj)$fl>bV5MDIlPao!2uSUhg`AR%Ra_6enp_<En<+0q@8&DU|8WP%Kn{2LD6URLOsNO87DWoSxiE)&Po>4^T?to=t^Yrs0d}F96ZnY_!|7@APN&HHW~=pJSHZM+Vx{r@MEQmG-|p)fY0K2h`NgLEzsC7I7LeR<LyIxT0Vxx9B)1Jp5Qw6cQUt8g;s#onvs<Ul>tRrGUu^onhQ1dl5&;F^s37tb&TnYKrM32;Jt(?@Fmy?<rKM(&G~hIt8G`2PvUAF=WAgZn^0N^sg^!Wd*pZJE^;c8D6EK@o)Tq1pa723MKy`rfe%Oc(fnCN&7)wSZm_!aHzE!s_+s=$ps7n9ZqnMH7H`m#woX-X6SwikvfUN=B0@eWZIJA8olg=K!pz1xP)Tk(ykh4L+M;K-GU&f4$l2>5+`wV0NDfJHlZpzFvcv@skBVzbdBdhvA4$HljV%MA=h$I*ZleW!pV6nM?wz(EL?r}Tus!nzMb^d(`jN!pmueb{`H&M<L~;^CNL&%DVR)lf!d&fpM~*GBxQA(xHcFUr&45+t??TZ?`;|?L2TnKsUvbv>60`17I$UNaHs)vm1L=ug+qu4spv=CotMjN8&Ltd(ui&btj`Gc#8T!D;e$)qfovGTtRn`e*+kBk_YDyGRV#JykyAEwivYVJ5hl83W&hF3%ha8_?-0;G=wTHjM{ugpAoi2WLpIrk`VHXG+#=^mI!_Ia-5PQfu-#lxj3Jb~In`FRg_KQF$n|YSQ-TU2m79#%T!mxFAxM*578~krkHcUHuwF4kZ7Bz4SPt~=5=pA&oz;f~9y*c)B&Jzt6gG3Cbj?Ay#Xv+#9LPqyfWb%ZB409iw;nok<|)HC5_n!UK|JEhCAiWUXi0@fh_XJ>gLzZ6P<X&elfFW_>3hT?zbf3j*yv|sJxiXE!7`tAbawIYl~?wq6hHYmMg9^RPl_)pukACU(yzy}w`pORK;~NLNa#ov*`kF=?5V%(*k*fpY@l#b)0mb)t!2AF10dKe{mx~&lRK%IUO#!rDsEOMX3EJ7H0c=|;FuCb5m&U9w#}&)t0b8Fec{~iGQ7E4)E@&0H5S`j#AwM*b1Gp-%XrIy{y@5<jEuX1$6(D5)Nl~&b4r~t`9T^WSn3Ck?e6Os+X<<@K`g+ws?V%o?4i9`jL<zQWlkXC1JM#fnx`sJf(xsz)L4WyS{XSE4kc6{&S3YDq!OjuM?)48Y?vhg5r;?@UQav?v_j1kJ~Is3*9aOFY@mk1egVaRZUBD~9d9T$kF{l5)#^fomlUraonkDJipcf!E>QM0!A-IUC)`Pe>is4MKuiIC9_GHe_7H(-^!q?Y93-txaGdcSFL0koZ3nud6yEOb&y_fo2c>}odusXacAG|@DM~Wn01V?*6$@i%9S;ycOe*xBny_8?=%OEZfh7kCD`?n|*3kUwxdVJZ=$lC=TyC!*s&3>5dOnda{exae*)1^nBn_a;hiJpo<w1}aslk5k{Fg4zMJrXe;Aq8jL$VlWYfyQbXe;OkPB&`6W>5u}fk+NKn|Y0XEUt<dMnMi79S|l%$D~P0ES_4A2Ns3aoX<wFBoK?q0~|wCiLOOlLF04IvJXRlec*4gdeJsuE+wjpKP5=f(g;Ir78OfX5D6TInPM<bVLUm%&p6Rv{8+8R7LN0X`>mG>9M9655QUSCZ`3rtN>3)8<KyMKXsP;-wiBfEmU8EX46__6!%sD2gySFVhfx!`YFw8DRmqFex)Gykvdz$K>RHl6SI!UUJZ1*pySNF>y2}iIv{d%ZI42fc`GkVNAR{z8AcAPQnr2e+cu(uC*Q3A&i?VUFL4+cK`2*D#BYT#-%oLO@ze87X`k6PXF+S9d^LXY%(w1t=WRWng|6{@VL|la>u?KW(d6ZABg!+EAJFRx#C8f?v3*0`QOjdjzKpnA)h-a#QR^WvRMm_I6V9=uQSe7~c`I&S)ndSl$FZe_6f4)v||N8?rwG#<_Lge2!-StJ*07xV54%#=kHyDgL2d`l@Cv_O7=a=g*<~_Stmj8Yefd~KjSi76W&N7<EjXFE0+`kBKtpUZSXZy=@>X5iBY!4-v0{i(wYL1$$j4cAf@6mkZW^e{#zHO#Ou|2{wNI@Y45zDgGoUsy4NG6>kbsrnm7)X-xAGbY}y)7kDF4#`jU4c83yLs5*fa8A;)zyf39RUodPQOY2yO*@<S}Y>u^8D%JjzF5d#i?%v%g;p_4MBb~25|!-rRL=u#Eh>AwyuC1RkcQh6lO1hB9TGR#^!X)E&gFPPC&}BkzP2$n9K_s=v9W`b2!mQ=fhM)-T++Jpu;8W8lh~K=@8d8#6{_X&Qg=F^T(iP5n&YTA06mu0X`S}-`PuL{CJhN@umk<za#P%l%o~J+OR3y+R4T)Au8s%DEW=KWmO<Uo5w?vv&I8WP3>+M!@wc+3soBfV#}CYmhoY?StROhF=GX+;X5e}wTiSu4!mI_DQL01ILH`14wC~u9T$u!iW24*?av2?qR|-WTg@oXcCYYD_+39jZ;g=P`j%Ca5rzAb{6cyOWe8+KI2~96<6GFwQHZ?%bWbcUS`#<r-r>SRIr}BFbQ=a~_#su}%~vWo*A97h1rNK2^mmtTx;+ozZGs?RF6@duRMASI3@=Y0fW#Cm)$i0<OfqFeP_1wX_?b+eWxyg>GY5^9m=e!<H{@Skj6;*6gIf3ZAfT2!#9EWF#AY^>5Q`#Z@QM-G86c+^pbZcLcYm8Lw49h);P3ltD4TBrO)zQy`IJ}2bMGW^Os-=f_c$Gb4sKx_K@$qiSpzCEVp+)m@mS$ud{LE|@4`$=Y;`mo%^lh>@62DSwO*~l?aa@`PLYLI#+acjDvV#v^G0ZYloL}2o5!qH8CXH~`>QdyPwtCkq0KBp(ns5XP(zq&Zy`cSM@xfb06}`(O1Fbq;EF|wMXJY0Kz)7dk^vOLJ2pP2xwdniW_fZGeT^whH3qDYO4Gyvf2lr#V#+|+Jz8s@Lidy<9{x;j7XTaCF<RVYfXP)H$sK`hnHmN;R#-nBF=)J$FZy7>O3*R%qUXwcVcw=Q&s<|?MZHE1V^}=WAoyBqx60c2Z2<M7nrDc}?%)dc5}*p*&hq0UJ&(c{=de5u!WE@gXne2WT1XjoVjcl1_+cwZxFJ<-iZsgR$}4io6^z7lw4E$Uq|Df0JhLxDE}Cl9fHRw|vxrqzK+gy%Cj%ncW#5u2D=9XRMZ~bGe&+jMAM(Z{wDxwQkoVI&7_Cb{G7N!}l=Lk?@I(>%C!FoL!U|uv;7kBf?DkIlMbi}D{>VE~8x}2651yU1i7XmT?3JG5m*lF2sha@b3>6;|@HbMsn#6WPlbPj_x@Lwh!Hn{>N`FlTXvh!orxu~jLh+w#1QD}f2zd?$l%;}<f|jD4!v+?vRX|RV>GW+G{5$BuB+li@#iEm{7zily^2r>}Haldscpg%cq?nkDYgm_?^g^_X)Jy1$0kueLX2g_P=&;8Tpu@njc<{JpnyL9Y%J-pz7+xMYflV!b<kYxDIN$no{a|gyH}-q>8P(o0+}`>Z{<(Yg6fhLqf&-&q)B?HE&<8FvRmx>`o)-m&^4`dT?61^4S$XJCa%pZAfSYT@naOB9bWhf|vqx71u@;v<ead3DU+zqcKU#&P0J>fTLv31?=hR_=W8=<4$)R|Z{LLcq7_~uJG)O36JVKPl065A?)a=1om==g-+(|qA5ENWXvfmhdnN$6@e%4W*knvIL-L8oZg3G00pl4+@vlEEzyGP8wo1YBaDmlX{8P9uq*c*9!9%~q`eSnwLJc7Rl6y-v#!P1rNQA+;t^uZN5*CxKnY2h3f$c+T31@oJLM54|6n1^&>sxPAnh-B1v+!eVDoXDcvq_T&6WED5SyM@MqoKXS=s){=YDrl4`*t!BIsZW)NaXLmQ(BnApDUt|R(Qbl%c*9jUvy4z{)+eiv0ai$fCI_q92NCX>7_UE?Op&1*X>u>w4<iRwUuLA-0exuH$NWZRK|TCRsh-Nf|EuDMkUa!lql`|s{Mq*8kgz!YAj4pA<{#A501Wa71cge~0;(PK{imRl&254xWY8W1L$2Oo39~dDK>m8w^wAJwOqKKoL8<3*F-@Hhtx#%XD#+3tr5Ra5h$Z)OOp@#$(Rt_L=_1a7>d(uFXkgX(754G@OJA6BAmiA>=ngWfG2*-O1($06q}6w0YqL-}jwqCUfRkH}(C&vJ(f4W0&AqAsVloHa9lUBE2ht|)8>VaKh*Q9k{j-C<B`np)QtpX}>cQI~+X~(!+s~enY)BqksiHE*ba9Ip@S=Yj7|`AoU$<g+O3A*5mL&Jl?|fo6eu9NnY2lJ~R`qo0b4`$Ru50%y{mZ}<OPW`@x9>xcoJxILu*+zz@a~p>c3SXi&o16<&%O(XEJ{LUG@7c&SWZ%6YX6K7nIe!5vVdC3LKFA4G&WX}nD>Az!WWTKE>!BNwj+5<%jds3o&<NP<ip>cDv&iABYr1HsiEC8!t+1Cuy1wRhf%c*kT4x+=f0$Y4g8A&sjGpy4f<u~h+#m?Kp#$C)_YhNq^*`}tG4xuLwoNEoM@1-41Z>Xwfh&o&2E*`xty~)d;?h)Ms)J0)1;)!+p4^agX?HbT(MY#LOr7bAcEQas*fc@B;F!xFm19cKo5Wi)VqP0Loqp|OVtQ5m!L?;?pLHI!xC_n2visZNNp~E)n2febL#JPvMIV^n%0id!1@tXYs%~a=RpVwSCbSb<fDT73qEiPJW6a>8nTvQl`#&YXT&&e`n?gA4K5)h4D*n=3~|LZ2hMvMn>mcHqiyXK0OcO?gG%3OFs6gq*i+cVDt7)7bPTK$E%2MI0cyX#t$ldxqFQsy#HU$jbzFj2kKX3+dD4Wta<`yToexd2XLzZYNUDq3PZGZUbP%<RrN(gjdHYJ%g8(&v5@7mFX;$_wdIr$)pEG+JaSn~z$&|sXt%Y`@m<<iJ1C{D+U*ytsH<zjra7G9B6Z8jL4UqsU0S2=c1FYK8yWSV~wO54~!xb(f#cEIgYjQvRC18s}Yi2-6Ts27)$6^h6%4@q`1%v8I=i7pxk*)P%(J(iQ&|5aJ>8l@a31Aa?CSUwrm#`gTTnZ%W)2MF{@~SD^FL9EVqb?|Tk>Ov2Er)p3oB+TBX231IM<EC&%4~vQ$n0ucyle_!io+7y8acVX2-BAuG;tv8vjT`C12;f+>*)tn@kEa~0{=n%Ut9aXjt4{Ea_Jx30h>Tb!$wtVY`olDcEWV#FTO@7aT-IqUT7<><48l{{v0#hnP(3&v510tPp!co<>)a<Sy<q)vT1)`3$JdkD2p+ir{e2isNJkaLrnjYBKt>>(lUHH9YmqV!Ax3;mY3iLQou=QSo6UpNxJ57oa6?P8#L0E08nbVV4&ni*oHbI7;I~1Jp^W^!y|qd>r+L=ajVlTLt0zbzjSv76L~r<o$mx8j}a29szt2hy-gb;)z54@r3#aS&6cB7yQ_S_4Wt8c;OdN3y)P6YYAU%4{g)yX6f;ic9{glGQ2^DI$Y8QwSbNvKNnilmDywowa?yW8VH2g$qpFFN`JP46hpQybZKkFgS;(P1vqkhz9O|3`zC}!8662@j0~u-T1bN)HInE?<72z4H-Fs;#QF;vK!8`<h5AI^=0d@AZ?5YQ|xN0SZb{8>wxAYBeEyV^Rod=*^o&{q97uBR8!iAH7?CGT-4-2bl-43Nc0-{x!u*g=*rpn4{Q)es%MqFK`Al+mWx?8)gfYS0au~c^iCg4G58B`$yi5tO*O)5$DK261Ji%p>zh%f_?l0Me~XwlqL<EOyBB{{lK3+=6Us&8Ooe8m@@fi`Qt1Y_6vAJ0_nlxE|8@C>W#I82^`b=-pEZUlpdwlWb9R7T@@p&Uu+GX<^P9gOdAB27b<GSv&$)1ARgrotu~ytI?Brs-AJeKT6iV$SR2iSONGF^}`M4yGu#8Jza=jap;b%n~n-YeTrPtlq;hWh4VPi(MI@ww_=``BxVdfhYh{u-;>fR&h$VBH^%lSbX!oo$utAPUK?PBxWd-|DAWN+4XLhU$bzGKQZI0w9!1(eY4rw))*k&N_p-BYM|F;JZz=!4tx14ZXL}`7aU+I_S!vCxa8&J*lp@o(QPKxX!h5JB{FTYJ5(Eh&r7wBc70Sd=>>PI$-PSs+o(=;f?<wxYsUPPD1a`mgVh=N2}*}Lvj%iPy_%0hZgU@nEYS=a%4`1>ZCmAk=744g++;0#a-y7x?PatF?C7y>P?5AY*Vibw8e|E9BuHVcVGqhrBSIV>$`OUF7Pw_m=i%~=sly3KGZy<pvUp<PHG@S{srg|aSO%)vy5c%gQ^6(0hWm^HgTG>5koqJ#g`4VMHo|hpOTm879zc0TRX01&5~A6kzwnpfVW{Re2m!Vr>k;?;iu~ld9r0J>#(chX^-mff8ux);<^ER?H@sH>JchUppV#?_6=s4>@FTsWmfzAOG}6jedlwkewX)?|k%ejbflnuLoX7zfl_DI(Ko$Xb%&cERD*a0wZkV?&z3&I>E-K`<3~RdKFYggOJPYSdv5wKTrxdHL!)}}yQ?1@0E!J1?aPeJK+tD(3ql)mU_EARNmKsvcc^4d5?b@mrb^49sPeQ#~ffAKnz;@1DVR_&*$v0q}!k6O`djmg@)XL~e(y5=r<38Pl9(*(TK5vas-XUw`4&J@dK}{4mNl8R8qt#%eBL!ndIvT$#&H*Sauyg@c_OQYMxuZIMg%vflLc#&1Q|y&b=(qC6<as;JlkuS0`2eoVgA_n8vYRQ}x)Xce9%9b0wHRE<z<LGX!vdx&^eBwlH6M?4uoXaN_F$hgQR<qXL91q}bDuQg7wd(y8}>uL)q~Mxc6qak9#_kC!ji9J>_iWS+=0mL4<y)q+@BC%*vx_c9jW6@fLj_+_mXL9Heijg?FP@n<p@a2-yfq)m5sP`?cso~Fu7cfGXUd_wOS^yTB*d+_s*`!fv~djn}{XNon8r7L~fiAHrt)*+$L`DckgQ#1bRPYPZ_D_%^+sRm1gm-wU5z0vU<JVRCTM3Y$9ebGYOLAqyX1<B5Y}uyI0D-AxpN@_qdc82qyl;UDO=e<N)s{reuF6N*Z|9Aknb`W?r$@u7<(>szN*cMujE_W?qU;PmP@_N~^jc<UaA=<yDFySal-5F=Q9&0Pi+*lOac0_Ptn{yO6AjSPqp&TIIzim|=(#Q1dSsQwR&efmv*7@DnD~pn&dlNRM)c0^;TM$Jb;6XLs<D9&<LO;AN-+iMK<&np|C)RX(=lvQXXIFfo>Y7m|0E`iltf;R?h2Y)HJ$HAXUyBr42f24KDT_C$y%p`J>klCuXEe1R6gHu-dMDf=+@Z#d)zmn}aD#-Zd$8gK`rujQW(3Ikl$Z|-ue3oWSY7YPN^yFv9D)e~3dRrMuzc*X6&qb!gT__Y9fEslHul;N=(GY)5SYpbdcLS)hf>gSS|G4uLXUe{ox5LIE=$e%Ke=FMo5$h?kvH0{$HqQuZfF&Dxk7`VS7rv~|I9Nkh-x>r#lHK_7We2lSXn`;n(aHPuay(y|@#dZaKdnFWy5SBcq+tnH#!0_U{;LJVxWkKTI#nFp7$FFt4s#l7sFUL^8C7~5|RD5$>njkway!YLQUbRkyy%im!8rzQOe-x@oDPRzQBlgXzU(DU3612r~7>Cpv;{Tr{Vi1WqT@+H~ObxkvK=)Lg0yEC!)nixxOOIFglz9^5qEJ~N6Vpl=-mn^CX=rMS`zi>L+$(#eVy;%z>M><Wg=-6$o;%**DAw)bmECP{0EKhRi#AFrj?5*N%WAh5u?jZn57SsrDTvMnQpP^6UV>LdEZTnd=gqBAewC;#L8;BhqSOD1oYrf&ro=mHssP>Qi%UdC;Vqz;MC<e&QO57FT6uV|IJ&g(BZBiA?iY=ySiq-oDM{R*%qm5Ct>XGBdvc!r@@t8OkmO09W2A+JCXD3yphBbvI7KxybXoj6mGTRLzBKJ}MAe<9Ms2i{Kr97SA*1J~om~r}WZ)wl8+huHD-9ODS=5ORca6=;Q1W7M8d#gC8Ejd8SuL+6#<5lm9|b(k>=UFbFs!_H&QpY<J4G77;mC)i1dV355Wyu5ENzP<^e`eBk-<utxG>ZRM%nb4G$)mwV^af8tZfh3E|*!;%?MzYj#gw%#sSHx2B`JBi`Gkt=;letgAG#qj6#?J$>0M(qGD_*#iIlf`0%I{HKvXT@;wJZvml_l{nS1T!8xQ9)b@6`wd(w3u^h<k0a?fn7P}{fUXc0CA{5S710~dQ(n)`>H&nt&%&`(|<WO*xFQVifZPj4r#(-aO)UQV>WGI1+SuU29S!<j3W@%LdM8jk;BWn?gkPYi?h3r|+Z%`(yb!;ud|M^{pT_Ar&dH*dgJ_Z-6XgP27SmDdI@to5wN|icFZH;zlrch32Zu?!6FJd_D7iAJbZ^HmG*mMsS<^g`>LBRC#cv`!qrnhMLj@G4teTt%I%QNf?$_${^rA^gFh!|0c3SqqGfk=t;N|%<vMv%2&f6FZD!geDhq!%3iJq$L%6<Ni(N3i=maRo?71f5He&W~sD!x{s#U1_224G*w?K?TtRaC&QQc~jPzPGkzXH|_ZD=#mig$W=gpPH=s5L|^=aC1nz(X&1>O#pQj}DlrV^R2yl1tb8%6W{=zf0tx?1{f}&jLgN`Y$vqlj{AgWTo4I6Cp~@`tX?N?Cyf$P_k+{Ebk)Q=H9bpt&O(WHHq%pB7xlJs&j1wb81K|j#(<92!(*WV6!o0yNOMQ;d`3n1m;Q4e8_K`;-tUh2iC_R{@swM@X!n|T80-&eM{QaP-xfX_)EGK)^Vmnp>1MW;9q~g#&K2}Hz)=AN1Z&nDVm$rL#!PG<$cdvtOw!rE}F%VC4E8P{UC?E6PyE{9U-v|oUShYj6Ke0BT<xYj!jpyEnC8Qn=R2qMLHhOFRf5Z6X9oqaFx;5MY{$eg?yc2)s1ZB$hux#lAFF!H1DYVU{cTonabjSDP#UY5An325|<AH-Y(v<Uu4DKZTfx3m^^YJtcUlkH2hZ>}WahFHR6X%F^%!E;>=|_=o^arx*kZJX4;a3v4QB|EutQJOD+lzc<9zMt`0%4>EBE}1s0lV8gQG6s$-&hNrO#;e=co;<>ZJRa#JOB~^5)h1n4vBiy?^Gg;XLG|xjijkHA!6bTAGNg|6l`Yrz~{PrJXDGr+MAW#-8)ly%S5Pp%o_v<0RsgAZvkonbOBCv=gJBnq_p~blG2tFMprFvo~lRIe_7o^mwfLlm9eUezA<y*Z2D(#Q<UsERVr96v@~ZH#lvy^VUDKG!NKx5R^RS>S%rqSDQ!8Y4s%OMJ){m;E;Nv4307e}cS+paEkQwXRdsqnE?4flEuWc5oBR5*sr=-r4s1=8ZqyQD#*vwEqb!y-suS{~s4YinpWkP~&Ku-(=)pH3#B9^HYA}=A7)DFz7K<8$RI$EI0!7z8Nlv=CXrO-a@2xOMwhuOO*{E2gd)02c9ark;M`z0kSxQXlc(AdJ>OM)Gr4ACt9j%!<x>8qtC6h8Jsx((xb<kB61XAH#b?<!1UCBjNRXLtC7{r<suY|pZ5~_SdH0@sTsJ45lFp5bwvxBq71);%c?lh+%(XwbkYa((fE!l*$;c*yGpvGtnjGh?OCQeW6VS!Xyr<b(P+q5t?^|^kd?!3n}UdA?;>W8`=3i51qU`yKPA*@9i$*k@hh=>1g#5O3eQ7#Zaup;E3i1|N^>P$_oDd(fo!Utca@l^>Wtni=OC*7+<_vYp|qPUd?S8+#rR2=97CY<{`%pV_DveVs7x1l6n(q-T__Qq6iDy&0AX_!U>*VC^%!(-#a1Y0&-v`vU#NB97R_OzL3G*6vtoz%=M9c^X}VF){mND0>$42J`T^1#R-Kz#@@K!D4b0$!BTVp$f8`}>j>cAQY&3+Ry{wf~X3*Yk_<WLOxXSKe3<$n*Eqovy_EhPWYmqbU^KvyKU$lU$GJ<~zF|OL~Y!6-Mz26g8akq3IE%A3FYEkLq-i2YdVIU{2zuQ^-*N&#a}p8SA;iX<W=G?#<xY-pw>N9=534;#r+ZUkov30`A70&Rh3wy@AqIHKw$0?5b-1lyLKiplFm2kM3}<RvtLoLN~<i?q8%HzuGv($rN(ex29>nlheie+MT<~9jA4ka?*^lef*YhBPgn~j&hCe)B7dtNjDl9oQ4ZXFTRp=AF<YP0+G_e#w~siL7omqsH>agfjsY?y7^wVo~N;ha%uHBw)1q`V&Nz{qXT=MuEz8?*5R)KF!a0aTu)4`XEUK7a8BpZ+LB66jV){EIqyLZb-5BpWTawYFR{qtvX3-2{n<EoGSTs_-mGj|>8$QfRhDCWx=W3G_g6y$3M?>y0SrtsRKVcYV_=d{5fxNKL~r^v#op9Q>2-rpuEu(()cCm^iAb7REWz(lhnSkX8Jj0=^g3+bNp}-l>v`T|Oq!*-+orpxjgRgige(*}#1+0rSeHh<xY&Nz(3aAqQp)&}pIxi8xGfr6cTts&L6t2jE7m1Ry4WV5_y4X!E#@mBN6Yyt9Za`J6W_%@8(osDM7ft*{Q$LLmsPlr>bzU=#d31o=7=~bOnD6IpzcQpRcY5q-NDK<J&$_DcYOA(S5Q13lrRAR919YiftgGLObZkP4n(-1gAg>ZfP@S-sNh||U?t!HgcBwO9+=Rg=Aqd`gaT8&I-L6x`b<Tnx<3d-m@^p)oez#6f(Tn&A}Rv&@pL{oBIXO|dE^5}1VjeJhbq!haaH}~0YuaviMsP)(sWCFgq}efEs7{$C|*azS)t31{$8tB_wID4zxn-FV&Gg07cOMbAn%3^6NwBOE=cryF@Xp#L=5XCOmsuAsJfIFGtDKb{Led__P$*+?t6a!Jp1so-4)LBzO9RyUZqgO{7m<wv@_25Zt<eUhvw-_P6t3Gba%Qs;iL{?ChY`VLgz1~q|{lWYdN{Abt^9)-M#RP9w&TvH+h0gGPnpq;8Eb2G_3L|rB46j2ErM6c-*$mkCtuaoJ?y0&UQ3be`>w0&v&^foNSq$HrDsAe!mFG__nRr_}s!Cb@`A3vw#+)omdI2M#X~z2h4<G&DmVKA@CdG`iwSD!Wdb4{Q$m>T|foKr5|BD%m{xNq3z5D9TYPa_g(k{nii;Zxti$!AV_mC0319>B#+0#(RehBqBPeJl)*<+%g=<!LgiR!jKd)oLKy=ILZHCF2mymZ0%yG?rM>&#ra^BY^x0F}wHV4gUzi5xtB^hN#KuWRXMVPR3%=BJKnMd}Uk_Rg)X}1BZpAC$;ZR439;9)^H76?ST+a+##QU>oOh@dB;w!P*1#U?>nh8o~k0LBqyDb4OGF?n?CjFAGdJ9e8dh`x0Q&{{K+wFX-qg=0aW%>JE#?>2v!5jj-&ApNx-{Nb`#3-^A!*E$@x?$|s>%RnIXHqe`(}+W59enPc(h0<IviVgGAW|lpjoS~xCJ7b{O&yjWbXWJivyKd~vaLzlh?j)7^Lr%~uEo!9gZJK4khK9YH5)Epcsx52r7LeQvBI*${q=O?tZfoMS+x97T|Wx&+n#>lS5X5PsvUPS5iX+v2z=aEjgQPnE}h8oyyFCG92Kg77&M%m`-|28De)?TKja;HOnB08Nb`3DZ*PIkTa302D|LZU^*sQgm0wHW>%vQ-3syrb61g2tM@>+h)?;lm2m<g^H!P>tNJhqr$K>&1PT`;0H=vOQbA*B>2i3K=Kd5YyDEIMiduE{rE9aOGg<<}HrXs`Hj>b7)=$AbNPlV`3V4n$3bPu;ywWFQe3(6MZQjOpUaCvXE`)*|cp2!irs#_J$xo=bH7*O8ubD^h3z(XD++_KL5a(J4(2T_}*F$p)v#xas}Oqr|sFDw}BG`y85OK8(}1(aB(KW@;NTv5Tk#%CKA-zBx)&Ovy?F_3xrX9x~9YisvGGsCnktw=nXU`_H4PvyuV;=vEn3iCcQC78!N7R2T&D{Rap6P?%@0npBg$D>fH<`id=eB(N%cv8;KaFH%RU{7hzrM0fqI^1B?*ow)!BpeE-5+38%U=ythOAqb)vTd|>#>`~?k<&tG+q<(hy-qwu=eo;oc(%lh@#VnFaFF22hdZ8CQ|}7%Vz&V`0Wuw=^{$rllMBf#nrS)}RuYrBeJpYDpa?<6qaa#QAlKsqrNLX}GWek>4)+oqPl~$cQNW`HbxBcNe@bH<HZcT~?4zZlQcxM)zOlP7$g$63o8n&sx5BC|87=uHQw63shT&#kgnEPYPEckug$mSENZMbCjdpHrXnJNi>dUuugu8tX=0QF_ipT+>@~5Q<Fq0RBK8z<zts^))%GR&~F2nm$F$NEgQ>i~8DtD9jw(=p_x;&8J*ABF7vUCsK1*yy~D21`2lxk6TqiC2uu*N(phD=GP0xh?Z=6;<eC-Y|mL)yv^<W75G=5I>tahgfVEy#Czislp>xG(YYS^_gRK;#)(e@A_n?wb&Y;A1c`4NfS*&j52R$(ms{z3Mmf=PTs9nLoB5g+uO-qj?AfH)42EuPQs)v`A2N3}%s0<(pRyp5F6f^_4lX6tb9r6g7F&vv(8Alq6ohE~WJ>0iyh|qY8XFllalnnd;9qnC3QZCpN8QF>#vDM;9=K<qe8ckj{h}R}fdf-0CVk+qp90@mKg@j$t3&flv<z*d^ALBU2#{DjByS>n#JHziJ27kjL@<n!Ux%xh~>nvTA#f^8oTTidC*aCW~SnP0T=!6|zNnntERHTno8KZMb@;MLG^qsKsPr>?yBxFIcHE8AGxbtbNDDIpNz>A){ATA=#QPtA$Vt5HCc^&2gcAvI67eF?U7>C^8zm8IHz4dwEa-1WaDb%y7bW$+Dr|L87CwU9I@699>%Ldri9(c`7Zr9>EH4t_VqGM13?>@;NFv0p?hAXbZz_S8>HeO|v-t5Yjf(4T!|Jqecu@OP(c$Za$%|=+5Sg#BiFPE`=TF8ds|sZ$L+@jRp%k^U4TqEd;m+vPp2Cl%8|cH4m%9xl%Ca#1^8E0fGo4$&{!g2SQ)$x~PKK0xU&#!JojN+t3;3aE5?xY-~g?bR2r4H2h5<!4EYb3d#084Tzj?yp<01sP5?sY0~;ZDWUADf}q?cQt(^y1IGeNb4BRl^YiYhf<m%B{>_H($k(?B+U?+srKhO`(pW&we7cZyv_HyrUi(8(+ZKH+JVN*6s&u1sk@E536S9c=UI<LVP^8^?*R3+KS}m;m9Sf>ji3_h!6=xE*ifxE}<S4LW5a`K8<XYp{lPy(Y2mJp5mg{=^C2iBlOUCQ{W$P6O1OB(y!x<i@C@tQBXz(*6%IGA^Fbo9}2sqQaPa!)9GE7nj{^EMAKMTtf9#J(*|DS+q>jqQUHmnU`%)6wj+qO|1DvnAU@<{wzsfP|^+>2~7E;{x^bT#z&^9_@qCweYbS_s<xn&wDx=I`-9#s}Hver)zs(*4P5ZfnfIE_;xazRh@3B(3ZcE+<5c#zvZDAF|rZ-D8WG!7vg%D7<Ga>)L0tn>nkCmnwmrIJi#zh+~mv)5)LQ_XCNa=DvQl?5)s(3u~-szn=gcFCPR5Z~!9_h1#j9h7AR;PNwVcF(Dc1`rte%HNzg(MxZJriXPX?iW!h<v*z5D5>Jdw&uwc9+p$b@Bp&G8NlgTGucik0qjqoClxDenFchO^D&&?dkPGD(DRVL8rj(ZTH$|!nINdje_q7^r(j$066IgL8@mZG&*{0UR_CAp|aj2)}yb8C%D1mRj2wqeWTdVay@|8!RHJU?am<@)GmW2o40XNRgNG6^#(3(jdz_v<n0X&v*P9zv)%`j#OPt<uUv9Pbz48<coifVHpP((#u!RK5=%2$=Nv@{rkjQC>}T~`M5Z1s^#Zd_(o=kSFZ&zpqaVKl-Gpe7Lt_Tf^6<WQCjztb^Ll<AUEhXMp^Mdqe^x0M8H%8HFh?p5(Uk{P@-s^QSeLxQqNBJ!+fbPe9!d{Q7O(KS%2&CYFO4q9c!*&sM51XbzCqa=yPPQVcu=_|U~YKgPbk6%U^+ABoQiOcVk_7f!F;q{h*rT6)%%K-g9)6lz<rIJSnL=%>@ZV!EvB$E3}%|ny?ghD;RJdLRs7<aL^^n@w0@S6(r)`Eo%kjV7jg;D*GrfupdvB)+diZvC)gQGnsq-CUxA*2*w@?^?y_+hk>&8<`Xy?(lTo9gi6b8%NhK-Y1S;Ik0Qk~uaIWLkce)*uUhIl67s@eY|!lss1PZwU;FRKkHep-GXY0qfA!i}3mbP{71Z7b&Jq+A9M_4WS(}-tG$-9@rhGhf*eCoF{`}j3qb0K2&X%C*9oLcKFJ-OqZnw3JHYBKW&T+eGWBy#(}tCkfb^$`(lxiKL^@fawIi>#^8Cyqsc4E4p@I8E*9WKv4>F<69&f}At5{m3CYJrNO(U15ah5Phckjd1UO+YZe-XdhMB!YQn4xbf;S2IH3LBdfZ;ZDlr@`b)@@*678VEfPbazOXcEkqT8XQOCh=H>#cOH;3gLLq%1lrPm&O03d<iUw4^SA$KL0tUfY77Yp99$4KQ^Yo$B=y$18gp1Gnm+9K^E(xWS?2#`9ej$F_dpIM<{j{;X!TJB7^uBLlWL8#rYM|yi*IG3B%Et@z7!QM)?j8N>Tu=g4m$W+#l}OJi?KKDjE$v&SSH_lT$4kq8d?5;AH6r*3Oy(a!lQF4W@i|o6#r?bD2$`)vA{iy24;d)d8@x-G8Z~e&pnNJ|*D$Y)Qt(w$ki^X^@MFwM1A5j0vTX&iP@$a@Rq6YV7n16-+^f5*Oy#8G-!BKGQXNH2~)a5~Ek6v>BiE6M5pdRou8AK!-f*#vPo4Ax|2WKI9k4oX?iA;CCrglfF_W>Ynb|%SE9tg!hw(kq`*sMiOsaFfzk*s+)qUGcG_y0EvEr4K_;H<EnlPQqnBX7L|s);M6HxH~oc5xEQMl&HtKL{NN|kkEUpOn#`mtHj`%pV5Ue!N4lV<$A>a$QJ7W6N_ZHBQQV@U6uc&?!QSOpxFSTeZTXxGDQu+5kh{Kl2K;9M_ax-PzB2=xr^BW%y2I)AhkKzH7jiaR)gPm6x#`SgcD<$=;G8#oBee$1Hb>7poQ*Dl`5NtvTs#~Ktg>k?qU9OkV)};<EF?yPxQ_)bAJiBC>R3y!=BJ}h9>J$0gKcXy0wew?o&kZ^hee}~lFNw1bBaKiH(~K(>haGf=C%ZZWZdYb($@+?#DD+-ou5>adR#;HARN)Qyp#2v%hJD*dE#ZUeW_9Z!i}Mi@EEc>P*W*B;Bti$iNwS8E}``F@Kx>zCKr+XK!lkjBPqK1_>451)eos~3mcAP)%;q$ZKyn^lC#&rmN5=ALo>`}l=udqjC{KyOE;de0~(o3+S`p3Sn6YEQ<)n0Ij!AvU2U($Q>X7flu;7?tMv>*2eCK;!<S5~LSIyodLzgqR!t$N(A9l?h_ID!0is8ywd~uBohqt+s#4)m=&L?TK&T=OMc<#b?uFdWN9kyQoWI;HhJa8)PyyVz&d9D(4+Kd_r0EG=3}^s-ASgqK<Q;Z!NlFT<WkfPKVnHtsAXsZCwHo&fHOfo+jI|kt$2~!5ACny^fW$MVgQr>O7SsSS@oNL!9q*hCDcgRo#<7<9BzSdszZUN01InvlTTm_|S=lp-;?B#pzQLMn61Kll-^ufqV9O61&4r4ZQ^s^SZzV#q6rzlR+1v@zf`O2Y4**#b5?SmvjP67Rk?izgBxzN#DSA5m@_J++N0aiO=r0d?X{WVui{H~UfM=dODY-~-NU6h_7OXUeQsWJ)&|+}uW=0As9_IpQg_}}b9JTb^pUf1=ZpDsLg}6Ix-2;x0C1+nUtcl=7d7$(mytEcqGREWsKdYu%bU-H2t|YqWqgxe(<mO#o9k!#7Cm39JjQSYK(nMP;cHY{dyxD?Lwd&XaXLW`ZFA`1YM!lbboM3RkGWzph#Xs$ePZmpr7<T{a&Ni#1cx+n<Vq$T~_1HM)GI0#lM+~48t(6TKQ$e}cn4K><jPQ>13FzfzBIVj{hA)QGyB)8)85XJ2j}0}BE{E)jGlJJ17VW12e%og<eoKeG2Jzb!=z&i+-P8cI8h8MkiXgROo7b~>qc$-sZrZ$f))Y=sgbM|6=T_uTb1_M>F11EFvBw6_17e6bMu929{eXWwM@gt1w=T?^>{v{;o`p7y&B3`ANMdY%P~nxXuBS<(+6|*G5?#-$dMLHxC3t@wD9rFzK&37B#+8qu?Ai;i=c)SW%;~4C(bhx*h@s-9Dd&)+AAB2L5RDj&DKaN5uBZ^6U;J%o!CL?*B-=Gi-_rhZuV?a=Zak^M5kaK$<}uWqfPN%LysKLY7Ls2wVO$D|A1*8?=ufPg`g#R(U<+<&O1l}bS;~lvH5W{V^rajaKLF}$%pzydoHo0mpP?H(EMe8|gF|>Fn^-66Q(Qt**`IUMi_Z&TOvcNlnAb2hW@@FGEIArt>w67#bLQsqyKPkAbn@Y)b@SmC!fEuLowjhhE+97?j<1OCvFqw&U6zkz*2|t}T2hm$H8u~{-9J@cv*DRHM<4>Sr0lz&aynv1s?U(FrF=SI<Mxd26&p{NI|Z_~C(Nl}XmQ;E*W!<p0@j<;#}hLXL|Klwjs8_Hfv~g&s0e9tyb$=7!DcZx(F9w$j~cd_+p~ytDn-KHf*Hx&q>t?OAxs!H;%)%i+vc`E@O_@kl}e6oXs9&+M!CYl_Jg9f2zPk7PUR&R${5`gQP-UJC|~WGCM-j(VLak}{P!T5rrjZA<B%a%2GfQ3n848qy(dlc!NJ?TI50<uJSB=i%WPXD{8v)J<R_D_3_OvyzON-<>|fo#GB2p|{+X*i#6HsCNUgrcGGA!7#Mw{b))IV7){bf<nie&F#LDc%45w>suUx>S!+0ITQ@X~q!hZV|jKQmB>Qy~^OOT<#^iD*Pi7U9N-^tKx>Gn{K@jxrPOkp4LWiitaXsNv5cC)j{&emmrGcHg*`F$$hFjRma^^l5E^+$-<7@>b+G_ooKQX)9WMS;0HjyLu<S6|9!a5!dL_9+CS0)XFWhk`np(__tKuTlc5r#`>qpnx5~Zi5JdlQ@Q$*%nx}zlW@c_a|VS753$}!I2dr!BG%Oe-PfQf9ZAZ*ZmH865E@5@`OW~s7~kpVAUBk7LuvY{9hysfC#-J?;;-+A$X<>D{v#*>c<V`LSvrmTGKW&@|}jSqou;5NxtPT0T5eF7%y3OLXD_d>rgbNBsuqsN=6@ns6S;(fyL_LASAuRGCTp}MG-i%>yo2qQ_uli5X(NyEJIU4v(*`&ggq!WQ#NGLH2&8)?OccZS{jN6vX5q!Q3z{&v!x7lx2C*fCD7{85^zh7Z%8%KQ86MH;}Bvf=~J)_75*R_*MPG(P37}~F*R%9fggSP<daZBtgo;w1|5HRnMi|pDo&mW|9j<=`{EihFRm)|uAAp@aGrruj41`)lP)O;%|)QLLOr;bDeOc}4L#Tz!Wwnx`uw>`neOfGbad+kNsDsRlMnIZ4|PqTcf4kOQcJ{eNgnr<NFsAcB{^!+cwn6E61pH53ulE<B!>m2J@VVI2u^)hxMJ6;Pg7f$n&C(mWG8RG@7@mrw*O@4G}i##WQUZ7UV?$jnudLdkw^1urhgD6UzcZ2{6v*P`&4bm$RqqIg334_nJovp=9h2HnqRrjzkmPHZm=Bewqh}UldRdM%=oxm08E{VUQv^-;{hzl8tc}V83b5U&WC<N2nv^;_bBD(mz))6O|&>G+yYA?LmMbA<(X$biF!EeZ3e1DbU15K@-UyJ4QF-22VqfKr)QBC@SmjAq<XD2YPFYBz!bT<jGzOL%Dsc7nKuPa`f9PoB$iSiREmW8xeBZusUoql-!RhO%#Ma1NOr4v@}KxV$bAWY@nO_>bQN4lt?@XG<Pd9+QVQS{7}%FeH5Q|Te{ny60nDPZ5fp6OIC0N)Ea0tRlL&pVG?v^FLYt=olJPAzA)B+_wW~P`H1t+V4;xtv1&U1sx%|n@&jzb(jRJrxrI~!MA}(0ANm-5ROy~!@qNJ39^)b0$6Pn48p}wL<G+?<6tG61RvBl8%Q?s-UJvO_N5Z2eeGq*-fSLpJN^`iyU=>Qv-Q5wXf%Zqrl+omxE-^&}k<Wg%%n2jor$EH%5WxT@lftmp|;>)Hpw*0a-gAP?_&M^sse^n!LJ4S1HS}mZG=qe`GSYUXxNC_#tg1LhrzC$p*<|yopa$Gv6T{0?ADlq!tCb1LmIQgjdKLL<A9W9pvT<R>qRBENh6u~EIeY76mPmh@lUd@(oa|B4!#h3;kg=`g4(8P!6SgrYRVLTou1!FKLJPZ^FyUr!!76}bIXgsYV=+V_cc{jiI6zMP~|LgaH3iW7Ea-SjP7JH-;Ld&J4L5rY}XqY0|NAgI+#uv*M_Y<fSY<@AuQj&@^-8{V$u-J_o_A{3OL2aHVBT+r>;|Wi3wEL=!9-=rK1}+IE8<E&k9nzyRt}CFovxXwaI`85`XC!CXe&gu0ix>T8^VS+c{XKq|hos+FUm`#`-sIDFq+mej6Y21x%=^k@WwU8@y5B3RC8bmIn{ZaH$W^6rIsPz@sXdqOU!gNPVYl4Ofccjm8l*rk#aiD=Y@Yuk_Qvqsppat8TRlO{eIu3zJviqNS)3PDf(qo!#5%J{+>>kxE`J1fkdazYBh+H;OR>VTWhe^|@nB4NpGy-O*}JbsJOyYK?#jrqxz@z$1QuQXQ>OA=K#s$;VA&cWLzZYaTs+b&yd#QMTaU2lBKr}d+N9LZvcd{wIdbS#bz21*ICj6+qB(wxK<v|;CulwqsXf~PIu5@Dg0-2OaFsGorJ%l;-w0Hq$V5Q@sH)pZ?dcZ9O;WyCU`togxTz(4Hy}ovFM=quO!o)0u-**Dl%tmBO#OPO$YA|;W_4aVw#ZgWHF@8~$&=zc1P5B)`S}oumF*Vwuc=;L6~rhqXk{!9DgQN#NInjirSfw`-gq0VNA<cCo(4s5G5l=W@kKce)O0c_S){2lUaeQSmA1{9E!9MLf*RJ%`c3t;;K}$%ctt`asf49a2F|etU$d1)^B$mroL?45ENP+`=S8J~<t2$cR)f`dfycs!QfQJ~r3MIu{HhCgaE}&h#7#|))-B3Kp~gH~gk)RXSOLMM=(OdEm;1>sSxN)AX)3;axGH{1khUYv9?>Imsp?XuhMyVi+Y~j47(j6qHWsfreBQe^s#cc{I|x;?f%$YS7j1o^mN<k)vF*}Y6bYR#ggMtApv#wO($r#QVbk(;wm#d1Z{zol&ZWG*K;tM}w3wyth&-NvRngl1|ISP)Pg7_HGzY_d$~b@Npq=!KBY3bFMcO3jM9kc<VR=xu{STus)}YzcKGy<5yG$f+y4rO3Yol6PPqP_@ws=D&08Apo(;BU6X~V2gz0|}GCW~B~7%sZd+@<GrW2jGlg0qPm_`8=Gafqt@|Ly4N>9*uw7ppD`n#JYDBu73CNa0tK<N9c7wvZMvhIy+svUj>0WJ7@`m!W286x~OK20<Dje9^4f!}g6q9Ar~LSQlpA*Xu;y2@@peFK$7PhV~9V$dyJ56}mPvc2c8xeQAGtU)u2m!Tf39Lm^;jBM7gk&fjm!bS(#d5x4SJF@3b~9>aF{FKr4-Pf%1O$;mTp+X`kV)38-Fk&@q}?gQa;?W0BsULEPK>(Q-Q&DzE3O5rJ*e*(W4L>9P#>APH-d9)WPvCb*^O?tWRHKbtw7=CE6vJM4FJ9%NL?v?}TtZ7mi)JGH<u@W&@sNf96xND!c7cR-;RJ%f7mCDf~N$<`{Cke5pef>UXT)XSs{!!dA<>01br=eq|GBp98O4GvNB(V2byv#?PEvxk663do@`Jt$2N03YLL#6zfhyjI7RiF!KvwnzH5dUp~i!ep1;655g;yqjyz!F{60hrrSLU#4GfuKd@#Lf6Ky7nPk=T-3G&B&|I*TH^fF*%6|=4w;EEB%-{ovm?l07gMHAaI)TsBuvTq^q2)xBX$n^y$cX#E^ul7ixJ$XB2?etRQb(<0PLcjrh5t*HtwAAwI|mA`>#iXK0AY7}ufrzR%K+{W@FtkAXH{@c24`RyBzBb)cDSk@VIWV3GRw1GM%|X5GNcf1n5C699p#>d>&N`jpZU1SI5(8dvsa%g|;@Hv!@CVBjB++4&{}MP6kow#Y~r-*TILYDp^l+zsguh(T^fKnAtIoTeL6QMA`QGld}01;CsEFMv>Ic!_giPE#BV1q~*)yWwQpQMw6TE!unQ5_A>eXUG&qsNGWOZIJ@!tuxH09;iK=;*0ys8%x`bE&(c>A-0xQ3wu7L$gR2V%(+_WIGY3l=VULZgG9U@TTMZm;9-RdrnA2-6F!~(?w7mb46os%mI$r|f*%Gbbzl_=>JZwj>+bT;-2xMmaB*H84M6`0nmABj?5n{<Uh%`D?L3GT`DkC!hxE5Gl$_*jq9d5pxiD*X<QL1HOkyBxxzD5-7O>9U*c(2soqHSHEh?-=8JYUpRsYh)*1AVBD7#5*=9tkYPKpkl*Y$dftdRIf!r4d{S%93;vOTuHX2*iC;3U5nxoeg^9s=mk=quy}Q>m?c4eW?DyB^I8X{X#uVsEMmr}<_LkFxZQuVRZQ)yMrl!S8#weNYx2cDLNuJ-EKHaK@NG*%LZQ5NDR;$d2EK)`TT39|(Gh+5QJ_H39rF?s-C%_9{;?3n|wFn@@#mMF$6c{TN%6LiQsztXlmzESe%D(aRYtgxiUt69skq09ki#O-}F#N1B!C@X(kt1@D{YJ&pwM5&BQi^~Ng`I;Za(&L|<&y0M+^axanKBnFnZyQ42snl>JWj9d1)_dBuv$6{3{4x`!WBff>RudG(v$DXwO5ko{J8fmm84ZZ#)N1z#L0A$W1vAbzJ!#rZI|9dZ=l#R=VsG@c{fO!w|(k`QI)ckELP0%bZ(yiK?v7jL<098th$jB<%EsCPy%6*!p#E=w@7fGx?Fz5@7`3WyDituZ^?}pN#dPY+Cbr1LjG?oUO&XmMAuL0x?j3{j0Bcnx$Wqken4keup3I=5neM9+B+U;!@prkG+yNU-av54g`hMz3{%eV<Pos9T(UtDb7xP|KvMQWG>;tQ%q6eK8bh6mBI7y>dUaKbercai+KQ9cI8G`CgI3J|*F?^cpn$n5=^FDrW7*pqtz^svr?3F3(Y&BT<zz)Cv@uX!M|>D1LUbRzNrEzKYu%fGReKZ;PzTp)cwE4TuAd`if&kEANv5X`&>n3crA%T}vW%H9;p)nxPQU=se+USY7$EGKzBCjjq3n?*PP@Ydy11hC66gLFt3V}T$MfvATbwQKt7Y-I)#rYHv6<iTCap4`$#C-;JH!>c2Z**4TBZQe1R<CiNu+r%uY92r@RK^5blqp|r)^^KNSOX}XXKC7*87UdQkaImvq93Q|4wE`n_C>xIMDrL!wIdh75X1bgD#VRPUMw14IsJCCi@=4y9FWFDTv=lPeKUW^kjX_^x(tn5Lc0A6@*1bQJ<2lD=3Lv~4yEsk=dY_T`U-g}1iFrAWav-PtFaPCMuy;l52}Cs8>yZbPi1Y+aOq)Kzknb259iE;YuI6_-mN`tYRi`|3R1}}J0$dO|AnY19boCk={cRLa!w|R)4#d^fZp<o7VnGHXyTI|lGhqwCJdX$jPlj4}$9MlC#h<Xh7Xy7s#xi@}KHJfztMP?BK?rbb%&-(8ga{|L6JQyKuEItTHF+!t;KazF!#b|o6q!?o4N9H^(d`5sZ5*)N7yy+*!Qk!6q{PX$>68!@k?otu)DRogF0<Ie--4;l3~HdKGX}kiVZu(aV+`7W1j%O)tT56T#0JSaX+;=K{)j&-M(h-%UOA+!xbw8vrDv=Y?5O%W5<LdB;psxVVhoLl%Y#(0PyIE)6F}6yZ~6?!(p>0NCW7Bln}8D8zxPSR+;6HC_(_-=|L%YsaUrj}h2&GU>wfRBvJV7J$BwL8C;s&N{6+F>VF5G>{>34k7D5Wq*S$$y$g9v+BrSQ-bhS?%^u<C2GdU>9US?#1RJ6M-tw$MJ^oi)_9J4+z6e)eWe=26!j-UY;Knyr!<myB)ELXDs9<@&K@oCp5v0Mcx)`QGZc%l~(@XTh2Wb_1W>47{8S@^^ks?|1ujpnauH$W1%{n<7A6Yirr;HbGF5xk6q%)M86JaA-w8kk%BSVAfT)r^|uv=fLOUFu?lN2-AYPG|yDN4XRg!@)e_)D9J%CD^~wfwZOVGWe6=qGx&49+3cJ@aNc7vC<Dq6D_ozhZQ;lR(9YGwK7}a=N|=fFOhzti{}PHL5$<VoO&TBW0i9%^0D9EotT3}Xu6t-Hg<z2uWjci<7935WWxm?o*12-rmTgs{Dvwgf?YJBW#CL$(%Y7)Kn&kod=&6!EFW>?L9m(eP6NTb-&(Z1XJIyP2SN*nv7BgYyCCoWf0I=&*&!~8(?>7h>7OlUhvYSYyhTfTDga~hsEeP5XP@;QrxxZR3GNp!1G_9fH~7OeKv+Ghwl0vW1=-x!g>8H7UBRX;+@J`QgIDM-Pwz7iS>Iv2vyY5nqSm9<JrJTY@Eyzm#X5mK#|{~wy|Aq{vk2+iK-R<)SY(kjiSV{-EafqOEh04t3#$dI{o>EVJMtl5SBp2>_}~M_nMJvF&i@s>NLBK}Y^30=Qh_e2y>J?Q2;<3Mz=)uB72KQ;s$olvWQ|{U=ZZ3Lk3K1}(-QNShK3yZr^}q`yYI0eS}mZ^<v~aLOJslk(2{c~>sCd*^k?MwyR#BDp?CoCL#tUgLZ^WhZCTQk!a)W*!<Y<f`a`gn7_L;g=RT8sF2EGYL5_bS)>@)!n)pZVe~1t@6I-1nl##on$OV$ICZ*C0gFX#|+D(Kw`mtCSnSi@(DNngX3bt<LBhO(7cqI3`o}PK_m6=#eUmalBb-A99O48;gX&MtQd_hx|=w~Sal$L4VL{c%MHREJ!`JwI^C8u&ehePJ0?i&_-A3`p(MKb}(sxru)=cy1R@Ooh}(++3jMnDNsdIWqDdm258Iva&D&AhXwhp6FbzeiGB4QSG6zQ_o9N2u$w%yc6&8H4o^=-V#(&d^Byf!FF<A=4kf#Jg(T?FOm>9w4EftKO>{4pO`FEzq7Wf&$Ltx>iqQVvN5)^4ltVBZ%7==$tH<sxZBV2xx^sLHR(qh6AHEeMoTnVZWXf-xnM>DL<ILln!Pg?=vg(PLivHh7WZC>B5?9=VP~+YnRgJL*l6^eytO=v7lVt0h1^Iy%<F(!Bi1QE0T0Y6COmdxM#FNGYvaFQ^--nq&6z%jv*Iffakaq30UR(3N^#Zw!=3h#8c+j-pa8Qqx2(yRWCUPwqk|G!2U$)3x7Z87HGPp8M6sXW3GAD+rnyYU|IGC)^)<BEFMDtPOyD;pyZ1caL0qRwTbODhw!0nB6?%N_Tf&YS}V!g87$<zWUfvl(j5MRKmPU@Muz*mB>w6t3X&?d#L10`A*oSOs0xr!Fa!)Yo@SlmSvPuC!LZb-5z*hbf!*{zunXB@Gpn(jlbIN-US=#aat~^YKP;ey^y8N!clIPF*19NVN4K%$!0Hnv=3G`<&(MsC^maI30@Rf&n<jR;d;Eb)_niPGoEc0e?jFdj={LSl_%p5BPIkJ2W=h?qX4_dh;yp<7Br2({C_<6ts<KdOfE%!SNFG6POTTzzv;yPLbXphidfueNeIY<5H3lpe+LTT?>u@V@m@;O<P!7V8{e(jW8&Z;+gp5jQvtt2s2#s6z-@oe296TBlE2>jx9B(1LxNZDJW6BoLCOad+I$)lzCnZqhfOvO#t)d0!4iH*bU8NdNsjpBCjpKzVaI#gx)YNzwc2bX#VB~gUrfN#*s!Y6(##K&!p^eBx`K5V52PP0WR}W;nE!|df>!yRUcI-tU&sQ*PU>^FN@0L$fg_BQBm9i@r@i#*M)K`^Bb<H{ySVqSEB+{iHpIReSeU*S+ny0j4!~Gz|Urx|Yd_hXwE*=$Ltj+w1%l|G+%{s@Fh&==m3(oB74Sqg^#ymYCb8AvV&wsAZhpHyoWRLiu4evOY(g?)<lmzgBamH)mX<v^jD1v;^Dl?ni1fbt{czT9$F8TAe<~EM%>Zd&1$M7<n(nF^_csA$=eKqqYK~tVjy~a8Q&G5{UW7L6$qsoeBFBQASb0TwGpCBS^P8up7WmmwzS@DRnqW}9lggAp0sw^`dZI@{H)fXL+zP%Hda&+M!q*$iRWIPNSvKI*rid^-6y$XbkKx)?#s7@hl%sK+uxS_R>g;E1U#&z7VF*0ke{+Qu04n1cD#3URh(f@Fbkp%**EF=z_2~2dLqx<<Vmf&vig^L@CfLFUFFY=o0x6|1sgoP%^uAVd*+E0IUO0?@1PGU@Yoc%&@y~!5PWl^~21vku`loKSEm*>e#{%7^+T}MmRV{k;&N9w_JBTXk_%tnfRLa23O)mpH1I<UhB+&anKz;z<{%ND;WvxP+6x=tPguqEG)qpe|E9QvD+?ng@2>FgA@(1$h=Wx`IYH|zw`$vtC8D+1O@Jf-DeVQ?!=kFJ@afUHB_$ZoA|7$pa_Rt(a~vD#=_VV(@HR}O@V+i|sQOTu;&n;*N<>g-yj6a~jpa!D=Rb_bD5tK@nP6FV7f&K(5RJuog!v&W-ei*8OlI!Q|yG&*s-CZUo%xD-n1;o)!X52EBz`6O+auOE)uO$Vgq)}rqUZNZ(xiBLJxz$JJl6TMS_j&Rh~TpJT%xN5H<wR+r-aT=NlV9~P@a8z>m=s0PB{lT#V3FG=xkJ-QhtVKN@^XlBn?JCFnfcjZM12j;(9xP7{nT`7vaybyfRVGoaTT8!@stY1g;v0kMC6=dC31kn-=5EST=A8|PQ0=QF-jP~%QoMj6MBbhpT+1eVn3l`?TW2H%7HG`3ZACf66+j-$okzS%CBlx^_TYGywG+AJ2?A1s1k>TEF>IcAc2UIh^4rA0<&Ww7G9O04W+D7g$Cd1!4b-kGpJde6*mHE|LmoCA0tbpsBdU7gxB+Np=QqIbR?yKtV;BQA5;TFGR;#bvJc3!vRjt9OKVxqD5JHaDl5`uh9d?GGZ{1zYF;^EFy(w`z<m!?*7du~qu0Y_9My14>_=-nr;qQVc!+H?zd~myiW?0E@1;|A$%a2GNx9N+4iaJbs`r3<bOPmdR#LHe;XeXd<&Ey0+w1PXImnp>*@Xy@}!%eqivaE9bl_HR7w_~c29Qz}iHlPTp0wL5m)^2}U%ssmCa*U;zsgPh*(}GK;dj)$RdWL0dg;pm#lsDmr6N47?s(L?TtpEU9cE}lN@Iz49VEqhLP&UES{QgS<<*0A+SF1_CXyMG<O#B3qAGMIrToqeoC>;aedZxi7_?b_iisRvUDeT8zWB&BSwXstS?uzqy?rKfsYUw`=8vT)Jy4A8+iKh}F0*0}-r8Nr778<u!gYr%(+HAu>?8gp{(~P3)S&Uxf(e^OV+bh|uHtZfs13APQPU5q<qOh9%%RV9c=5Flh=7#JBVd^IjiYLJHzsYh){LQfbzSZ0D5`i(~AsC9plz#qzz<Vycfbtd{9k@Egf;s{_I<EQ%#>GP;9W)Y1py)kzngN1a%$dXej?b?t5_m?Ue^}-M*K+79P(%Qf`(C%b<thK;Y*83VM<NK%KpK0;$g+20Vn0W|In(?cWG5Ghgr6hxKABwb6g{S-6KY5wVrp6V0Jto8g+lAvx1tj7Po6L3Y8tB}!OD+Tq`y^Tsf|`E=FCH{{9O~K<5Mqd!jtS)tW9TC88--^AYS>rne<$A0>}$fW2%mdR+FkBc57F8Z1)LTj|noyw0WL<WjX=TIZ4TEirvJ)tkE~=0x}IwQzlJXw2hyBfX@oH_KA5d6*Etn_|7h}_776ZBrI46v@i(0b&xQwQm2-ryf77>hk0mg+F(wAfDV!kD%l)e*!K+pr#zQI?%blr(F*tg_Wk{hDQc}MJv~M5iS6lzXw3oIOtgf_bg#;XP8h7`z>$PWQheC;CKW7~GaZbZWj>14odjoj#0#B7hWB0?eLj*xINY;n;rzyVHkMXgs7de>W{~_?0>wgk(UnACZ;1W-K44t^S~ph31?Bh3ac5EAUn^5Q(A=SVOxd?L8thlzs9C6TgL0)La^YO1cQyOUReGa|DtMDW*p!29_)C+TBJqSdfTWZLn)XKNXQ5?mDQwH+)iTnj5ijzYgtZRDA}lKeXj5&9=4#DDso>CP6#(%cEf0}U2iQLD8i&{9uYmtl+`Qsu$KkaAzvIkG$tMxfxg2!B<(kW$f-xXR7_x0~M$BR&g9B^1Q=pJqU=n2LoHlyrqd85K<Q(GLw~S#YhaAMl-d}}#;bphL$_84(m}*srv+&rPppLX>7_M^9w=O9=s<5B*Iru)AycMKqk#y8<l}EF&OBh|5k*4WFIV8U$!8pI3^dByn*$F4cEZTQ4ty)9}8V!A(u(d+5y)hP?<T&Q12CP3!{vQ;EIESeKMxoNj0V4&Mbvs?ez8hQ~m;_ixP=X7a<51zMnA|oT@=Z>Kqm~m;-NPks6^Y>K`{s?NtnT`D%|cgr%Ir&W$tJjk-;)1$t(&<DWx4?Q)+DIaoWuc3XmN_yI=KNCgxWd^@9T<eN<Eu8XW-74tL%`xky!cE7X^!3rWeX@S){%is%Z-QuoTOG|NG23S`P*c8byRJ@WmqCD+2$<2tHP6d0Y+AT?k5vRMu9dOP%_Lk-}fbVR7xanFX^O1FvmnQHR3r(9Dgjt!^H8H%490tZ0A9-uj<CAsAS{n$-!v+}xX{F)ugq|K}q&^qUv~BAy&%&A7TZ*!{lkFRD$|aingyQtg2<+2N&Y3Y8r8GaL&EX|N*sR=axN#iy)#3iF_@P)aYsl=X~$=hIM1NG`$_=cYa6<MN%JQ(++c2BsYxhwl^Vu<0_k9K-8!3<BEM_mV7FkugPa84!TUk@<i=i5wPs3%}4l1{j)Og`ISOZH&nLLkQ5VPfQ|R>wgj<KJk9ein-q$f3xroWcf@el)L8p^)U*K5;r}a6@@k>X9YJ#yv$;p<&pXqqKRs|Fn0!Fb`u1W-PZmkyOt~#u(<!j7*kRJL@3drCjA_n=PD$nZ`|t>F8F8W3d!$Nf`;8{uW#^z_<adv@o?4h7P}^>x@t9(eHh}eT1z<*$VAsl3d_YiOo9)dIKz>YW4ok|i8w|xOO_|bM=b+U=_+1jxJK|ejtQBLM)PgxuAX^iyCY_ZqrSZ0u``7Iw@___mHD|#)U!p=Op6ER8wN^oURKz1ULZ>?O$eB@Af>@6ukO@QC!dqNC7Bdx*#5o@xoDiP*@oDbQlO*H9#)3Fn8$&Plrrlk6z8Xp7r&q{=+nG&ILd{}6+6G9PZF9ZQ^wKOM}M)M1jMlbq42~pDh3Rop$<7#O8Rd&S`zLm!-^VpuccCEX_i%}2N`hxbFHLV4K+@0%>vxfW9SH2Q`4tz!PF$*PBY@J%Z)|o(4M`_dgD7yc9zA}?W$r-Vk9O&i?Y8w_0lx|RU<U}yqz#cP%IVAhphbAw<7daR%zlBMox;oYpGY)?srtU)|=}zC>-dz;t4vL=PCW%=IRSDQB(zavVmcsVpusxBQzX_MY?M7K$|;>Tzo=Yz_MAyf{bWBF#|w$00iH)L}&;Ue&jj1bI7DHrcPSfNxm<3^WoiWiv=QjHehB)WbLQ<)dEai3cPA$Dv3>7R|^!}ibhEW+{)vC;!Fp5zuNgNJ~JV_YCCEWer1<dAenlgtm}llWdmLUnot+p8g`cXX5zE(taDqSsmCsf3(J2%$~P^5J7B@Zj%t7j^O%@P`+h4*?KLBXHE%t*_uJUH5f$+%_eJrU+oD|xoPED7RB$ph!W&GG!fgg4BFpqK=%>nk*At#1e(|CG<XWi+%a@h%waL@O*aN`P@}3Yrr50Qy2TQiWOU`dFtawKY`~$_!vVMw0b=zi8ICy(X8&?)`yCOyh7cL>0ojf$&f_Q}4at8N;c4C#pA$Ro=f<L?VP46!Lgy3LR2rfjKB0lfS^fY$Zf&PlvvdNY{ZgC^xBQvG<pf!(#$d%x0ClO5+8rZ&#MRY613nT0Ey`DDsZ!Qgnj9fVFd}<yG-7<%*n-ZJFkZRXo$<c?_nzKN3@Z8K|^Z$+A&Qexlc~^|F#R(=8<18@?h<bZ*jVSH9$ezm%`fkO$%(urQ%&jXLsy03)r5Z(|4sk}Ps$ob|OeXSe)L&0^TL~@AO!r(0B{((Y?oAx2X9=a_0U%l`Q;(vyp!~uE#aohH3~NFOVhhpu<~fb%#TM+y2LB>h=}KTngvOqIu$S(uy-1BKXD)0R)(qGR#9r3)Gshr`>%_b-Fbgb?$##~4b|KFz%F?>H&1rg@p%wpt-%TK+qXZb_4%6I>62c$^A&V5&WsS^%8sXqyEk@8&jO7)2Gnj|h@b5*nnD|ufeT(8+IgAt{?6q(>-#<NCNdgdpJb=j8EqTjq;;fH#-oGc3`{JGTS`$*;Icpgs95N$c00m9-b7I6iQeAB5g5p6JY%#DeZ%2mn#rcx|O{=RQM*gT&m~l>V^<fYF;cP1gXv|c?qBpk}oy!~9C5GsSKr86-ozm|iDT+-F1hxL+F%Chk%Xy8rU^gwOsL*DbZ;;|>0G=A{8Xkz;CLJ~S1iJJn;)q(Q$Uu3q?_Xl%3Pq=vM5YpSfj3(Z5IJK^Ed3p*FttBp#r8p()hcHV9XrJ(8DlRc=td*)=TF(PmShZwX0De71rc(@?R&8L7yNe&Ojwz+9{gvLZ?W0iGxD_AYIM_oyp2&kk*NjFvW4*`i|Bi)w(=OG6swim41v#d<3?@Fk}lQ&*{a{i+DL0KL)l!2@JF{g0p@|6Yz)Udin2sI=p^T8)cuHgs&Z<mv^Vlo!Mekat@4yobOVRS4l8{W9CG;SAi5{cc!kE2`JPpWU*cNUCYsDzmTq;ml;?9;DlZ_hc|QDKZnhe@oAbQ0Si-$Ei|If}e%!Bs5Vqp6jzCc19E9)_?(>#RFs2|Fq4}0<dv_-O_Nr7pb!h_Z+Wu#4g0##OQSg|J^7u>LS>S)z>eK07B(iep#83OPgyG9W$t4C@V_`Q@t8;pa0K_-e+*h5@W8%pW&h7y}0iIgg;}<n`;{&sQg)J^{x}WE{i@$=8l+~*vSg0p`h%IM$YSyaIP@&p>Wqxyp@3zaLg`N>$RYnxS+Z?*=JiJX0$0i~@sU+kZP`=qc7Aq_1peYBAOwY6eaTyre`H=FKrQC9Icz_N-LJq2GD4|5M1z~1Ht5u)by>~?bxM8WHvL@?n%zM=@|CG%ZV7D*9z@|TbgrHYb$PLQ?3-YRGNcnbZ(R-J^nITmCBBT)5QepIg;XM<~0z8QXI1tI~&Qh={EW^plYTTQb$7YJ@Q>*{1hj)|L44@o%6CT>dk9~k|?o!#}(Mv7i0^#I|OSTLxzbT0&4q_$FxzrvO8b-3Y<m5DXKwcIgcq^INE*ts|Oi02K|BW)DOsG=)7~gkQse{=T*k_@1ADO8mW}_qXe60}SdK*nhE>!tL-#nx1!+-@POO^I>kfIj%BA_oh171TB#c2vQE>eAM#uuM1tfmxc81#FqLW<(x=!D*IkmTEcCAj6owlwM!Qj{7Sf!4-HJL}=eGpsUy$y7cXkhurVd+Zj;5slnu)}E(0M|&)-2r5(+f*+?p&jXZ*%Xk?kgU))cGUlNA|7*%cycqFk_<0?lFUb(^0Xk=sRd*r@^qM=TO&1(6Zf(&au;}pIp%}dJrb{p3MdUU=Qsqa`cHlI!JzE>ZEtSsHq1<7|$iTQHk~9gD5-*K4TQU*X*8ez6l0$N=dV12QZ<nnJ?205I9cWVFM&_{u2T^2IR+2yo?-a@hb<^lbDh)>?5*P46AHVV2Y#1QiR+#w|lw-jXnNA_|(Kj1wRCnbqOc~k2=l>Swx=K|E>bpbvADg$q594lwVO)Rct<1j0Pp1Dvo%)Z2GW7o*t-5hSTblQ$)VifcVTiiG6VH2S!FY;;R^wk#<Dy?7Id?3gi()muS7m}{v_(e>@j>|AYOAJ#u1PCTJ2_bcz;~~bSnx8pM<jVisEz&iRJbCI%@pSSTaf_X7Gp}&#v{*6pP;FdnXqvhvm3`Oha?KB%3GT}Aw|Xjy$R&M`CdScx8!|xW3`&?3A=38PVt<~=>HtO)k+~Q5E2A#tJe^U<^jEz<aiZRH8H?g5gTCKx1AUV6b2o&fyJik8`o4Pts`xZhhp3p=Z)dpYeV^gMN4eJz@ie_uF9_+@L#R9E@#mo=+xYeQzU7$ULDwt9NpT-2_PzcOfe-|Da31hRq#kYKCY41NbAno?a%3u@WW{29%)r_Tgrlm?FPGELn&CxuqqnlN(i;!rL>GV?Hxz!25%UiJq#ftz7-}fDMevU`Pt=M71Zl{J2kM#mgUnnhbX}|6Y=RTKWEKE+u%znq4+8BzaMDe8{+2+!(2PB-88%0R~#5H22+G<ih-u%tTb;+SxGQI4$><LK5>7jWTyyIqY$3h!!$mG;H0%TY2OS@gI=B{nN0A_F>WHtWP}y`?RKn6?`*xTy)b%8#2&vA{!`It?qo*cd?k?5S*LxXmM|@K;Yfkjisf*+*@x4@2QFf^{F0a!MkM*KsHW87+UZMrOwX<Y2Lu%LhJzzis}hgmCIQ4s9Ro8^#84S2=`fCqSNMKX^pr9QC-TGLbeZHL7LfvVL)Rktfmq;*lN64iISR!4g#Eruu5Gy(H3|hFl8hH;l~<d$ICSBZ$Su)HK!kZ6_`xKwkItev-}jO96}~eJF{gQiY2F2|ZS9pcsVL~GzynaK^gtwcN%=Mu&9>hxiDcx#b4kDcv=%K<m-)!o?XaM3>X3$Tc<z|1E5UgLm<OFx5OSKykN6oRC4@Gg<uaafaUZe4JjbemUt?ApebVDVLZeo|&o5->zMe7VysHH<;)Wf*>Y+VwYJn$h3NDyoj`&!mP*HLK?78?>`e+^|u7dhKt$?A=oHeBr7kK{Zc~MOFhg!){@r$X`ct#LI50Z9mISF8}S-ARtFDf=VWCWQ91Fy@%6oRhNU9jtDmh!76hNANDWW#F_D}5l&awxm}Bzz8|ix4l#rL)j`QFEW5Gq^5CUECi1cqGF9Zf25z2KpKY>kJJqQk}e4U0A}8V&yY=`QVXag1zY2)IjJ!gRWkKh4)LbGP_D|mT}r!(%=#MM<&ucXa=ru$9GvWG)1D&@N6xb;qU1^-w`k^-#7Vrn89Fo*2=L!t!Z;ssm_~U0Bu_M>WPL^8|sY+;uA_Ny#Lvn(EKyH@BFXHZo|i=uS<7mWT;5&$F_h%>ba#lcu_sen?R)QDk$Yp1y^1>00x*H_|Bba1su#p{F)NUHe6bneJLo~*_z}7+lRc4w~H0c2;r7voY|d{6z-l*$fK`O?w6j3TyDE03>4)DGFyZ*-oPzF41_I~T=<%qGecX;+LpQ9%k8%7f$F;DB`2bzs%Dm5=+-=^H-+tvYI*H2i9rs}V%2KqwVj|-ViE;)T<Yr0tulmFYzag&J^xn-n97WriztseR+~Z$ri!z18Y1UOc$^2T<{ms8GJtQ#P8$VK;!q=A=1DOFO{Pc_X%FA#?5)|&=D)X<n<=c|JyT;^;PIjDkCsd(CT8tivUI~ros;iB<u5Kbj$t4j65>shlu8x3x<4-xOw9YR^&I5dz1Cpv%z5<8OA?F}orSSp%_Lo6x^}^vNK?JC=i&wP@NB*grxc<a)sw)AGIdd=lAn)Oi>+A$3gA+ol|XC;$!L3hNHBsMtxn+*(^SR*<FiLyyU!w%8QA8oIRte`PsmwV1>f`R{GR!b?1QzBR|i4PZ&w2}l4UX|2u#5_&e+IiQkQgAwS3)X<_8(3=+7Q{*t952A{<@xJOP#PT-i;Epl6&eF_}>E>UdB_OhNh!Axa>Q)wenSEL)h3HNtB~h24*4dB2$Nw~ppU_N$hIB*?X`)NDX&%`ouo!g`bjxG~^Cyvi?hwl=L3ZZw8G#GUvRsymgfo>9vg^&tPFpLn{mA1TBFQ&@nJp?u|TU~gM)<+Uf?DyRw&H#H&8;{U)Y@V^^(K%<@!rGEz4Mxe`V4VEQbu>eJ&qqNmcOY4maxd&1rT#I`ZFH4B~wTPePnESgf1~3)jXs&y|R>T0HQsMjg2z_`;HW2(-`S!EgO)5<(5EY$7vL#N3)4lE=p%I%-+XsWx9v^LsBKE>qMYeifxda65Y@%h(!Uzi2k?PO%2>gu`%|Y4PxXS9)Hz!bm>}w>e17-Vz<x7D--s5vl>I`^PCs?2y(sFw&-#+dD{9xg=o+Kg;7okz>v)MO5T&5w4%+b(OU#gKcX}w_BVW}WxKEBjxJ<u#6SYur%qW?p~QQ`&Ec6V@b$s*&kzu#dl&>I55s+%=&hCg<m&m+sP_eZ2-+D}RuB0cYdwDdr%oVGRhkHpCt^*#YJlHVTY)}~=Cl8_0)O$6iU@L=FmQ!G{}T4VGu8*<0M@$;6JX!>cOL9L6-C+HoE6r)9sxuvH_2*f~5y8<Cl(0H9&6&{=(Kuc3hu$DwptDKjLN)S~9<IdE5f9i=B#U%~+P&0m;Obi|0qus)On7LH2x##x)*Ho}-Xl7ckqtOG3h>Q1597++kFDJS^P<envSElqQOfgCSRZT+v@?@6qZvbPFP(;d!79rjtUIKz?W9zgOZG+;iM1CI$g%`E;Jqb`Nr1L(=APfzBhCM*20*Z2$Ut}K#-bEX|XOSG7z9nm@f&qrB_R-}Y8Im@S!Y*~C^z4{}+IGR!HVdf_I!>A}s&W+C;HwRVC#hBI2AQ3&AdhT#^|;{kii%}`puU#L%?DW$f_v?^uooEA$r2K@6@sGgykSYQl>-rhQb|%I8O($an$}Z`(baKPVVa;*#DeYu0vSibbOzW)S*@#B7`I}->fO&zERs$tISJTd5agSCKM$FIDoCyRYP5sTphQ`;i(>|SaiO<a#1V^&51r8Xsr=_8>i`%ZS~|mKc=?GtLR&ovF%SN8eA69I6M9c#Gh0PAp?h^SUdX?At_&6-K0kMoIy`kTNQ9`H!a8C_rmS`0gWL3po_uIHUY@UgqLD&CuSAbg3s@t;a(*keG_#^F5K@dc@^ouKIVZB~(t{C&HkKmvnA5-zzq7u^t%Ya@>BW291kYE+og_x`sudwS@JywnAxkPlJZw}@KM-+Seyr*#5(ZB-5>#1qs8z7l=YSdCky_8g1A=F&4$nY8Z-HmXscjojJ7~V2;c1>}%HOpo6XcbyJ)J$a?mKl>VD7}db1lEx!HZp@1H%~>^kyEi1|+UI%?_&ENl)Gm{kKg;@eu+sE<{}4z{z{upYl69nLRmqknTqz)li^1l}B#%v<JB0fS+bm%)Ch#k>!elqC{krgf6lQafpD;ouHbKPE;aT9nOBLhfemO42%@rQ_Ymvd}5}Yir-atfpW`|AP^zb%)GB?uEamabCNfyL!8Yzqu>dSxK$g9COK3}h{-V_H8kJ>%4kd!LC{uB8vtLtMyUsn;g~}laXEO#7Y6{OU>k>urnrN(Ix2fT$^qM+;N<^py=XU5Xk~9s{w7IU6fd@#LGE$E1q3<)Hvt|2FIk3PlkKQftCfzsma*um-_Clg<zlAN+g2MT2T}uUAF?2LfB6=b8ucirjNks)w*1$}?~VSS_5Vq!$C9HZYi7op$&o%3mzEA;fmgs!JdVoA9uDx3VY7q1c(#L)A`W3W|5s8ugQ71N!*b1F);ZC0a#XOm^ZzlG7{B~%MV*@J0!k7A(u0!FGOVItrj5gVosdF7XNO89me^O9TJ$@gi}aoKdi%fPRDCI*x}SC;nVogk`7z=buTkDFp#bN8<?71u^E#d$>~#KQ)#BuFZ}kiDfe7MH2n=nQsk34^fxrModo2qXv^WCwU$&^|ki=!df`{|2h`56t#K4j3;+bBA1_`f$f!Sm@!{ZGcksv<ajJ3hc-?B~K+~nY@C@LuNp13ha%nvuL6I@X`h@dG$N(83}H-MgEF#`=KXPL!Tf_i3~1_>|O%cY@BI`EV=V7OW++FDJXnphcr;28=R|5DfYI7^nS5oUP0#Hsx^<?-w5<Tx?yL*wyWmh?)qoO^>IoGiM$L7sOuVAub}sc=02_2!-lah&8CVoI+l36&i}6%WqJ9mi^qv0i2!V|Sfj5+??;O>loo=?4J9lOuw{iut_>PdJZDe#In03<<Jm^3sR0zJIOGKnra^w63od7P6?$KLl~`1@)O7{>KRCpnUVE&&<r&JH4xO-4u%#mMQPa4P&z9petz5@4-uXipBlPrHqtKYlBIp9Lgt+zC>6<u~bB_!vve_*>X@dC=-L4Ua?s2p53$M?khQhJ4;T$V>v6j4J!}e`h~__&Ks(0vI$|=_zUrq<Xx)#o({>S10kA8gTGQ5wg36i))}KEk?L0qPkbtUpKPqz3Z*3*>B&xN-L}1-acC;*&EoYEb4uUNzx1unOi9i;_hgfX6_0R5_Kxa>RBEugY)#9&K^PvrlIY>R$)?LWy=KwWMi$!th*3x3ieWaE`W>D8UHO$>WA+$zv+8ro=~``jU*$(vR!J$XU%zL36-mzcJE)G=sHV&*!rDk1(eII?FZw^p<TuUcjq$>V-dW1Q_2j;$WtvHCib$p2`S?maZ$pWqxy$wur4+j9!k~&_|NM4aKYP1Xp#^1V=axh5Tuqh{6yLtTSer*1Yyov8tQo2V!fMvuzv8XBF_v?+VwN#SS)x-^MOVh}d)eGPQw9gyyC6eh=N^1fq8=DXe2~nr+{w_^-m%>`hjHyTjb)RNly`*(=X2$h$LyM{U%%v12r|W5uY7agCd1)O(6~Z20?3T1@@Jt`meA%<oU$Zi*-?|6s$nCA0U6t+Z+-3Mob08kRiv3sYKz2DRxp+FR7;DBv@9G|hLsKFuidM?Xxvbq-7|_O)>>jO3LsG1lBNSpmyIz6n1J%jxoxG2?i#$GINd!^x7wxBtqYAlckEQ+YjxuL)gyhWa6z@@u(-2i(<9X%Qq@Q;V;Vww5W>hH#gM2|@et;aRF;aQf+f;_zjJr4Cf7K};>UpXqoak)Pdl0I)#&%&#i0M!jo;*yw~ERpqj-ViVfYjS0Dv8qm7mMjzgw_idDfX5*<1{VbI8f0+FzVr;?FURL){Q7nI@Q}UtSjnhr#vrQuvsls1pX29H>-zdvk&WlP~}r7!L@<;dm?<jK>l+&kuy*NYqIW#mM5dSagVk84`lVP+$-s7!Vm?Fh~GIH+V&X$}i_j(*Qrtlkb5(Z@e91E5H+T`{#o_|C~sUDs&ZHiCeg##)ooa=-18Mh_>eFqbO!hhGdOyQS)s-GLZv6mGtgk%6`Bf>;Z>j?vrMMKgIwWfkFjBFGTh0C=)9Acy}iE80la<-WT`A?y5AgZ3XW79IORgD~}WkEVLmf%AkjWlM>);hPirKR6y~X{Vtm3)N300lz?8M`UG29mbQ)O>C~erFkJ{Ez5eSC4mW0&_R$sI^6$J=0#+4|ZQ^XC{TuURDb0J-)G30~eG*Q#u@cU%AU%wYK_{gCFd39vA>EUDV)GH)<2$uf?l?t_^Mt)FrkT`w*|GCWs32-0rguI>UcZ4@TB|hQS`(<<tx9#_lVr0j7C%T4%1hyXhIG4jNseX)maqJjVi%o6XQMS!@lF{Z!D+V*&`$Dgi4%N40-<}(aXpYS2O{E&{t+D+p|8<0*F3%mUk$f?0y;y@;%R0+P;h~kujyCNCeYZ%6+iDFF92c~sXSM7&v7w#-!QGJ`L3eekn}c86BLW%&7nud7Pdt@_U=p1Yt=KOo!YM)KnygS>2{(;*m{W~<Knqh;l^CiG!)lf2;~nL@bGZe@x8bxyIhDDoboTPVy0r2ZlGZ^vkvI`2nc<tetaq=ve-C!h1a2V?ReMb$<v^<o@e+}nC*@4bg^)pTGEGMV*2iQZ+?_AbBcSV?)G&?oQ3hN)qQ5Goa2euI?#jv<n7+whKrkDlU;6&4;-pj+&W!tx4Ie_qA<$l#StC3jX@XwdcsA%I?0TNl-p0Ox3sgsJpxJk3to2hk-1Q^6<OLZh6+KwJ?c5NnU|D?%!K{og|(yLM2e;y2yewv&m`5yj!DEt@bI9Q0~RM~9A7|=jaZV+uxhwJFc~qw)8Zaw$!MDc12=V8ESV7K$TG9l5)I*)LkPeE4<JF#-P;I6<aKE9C*}TT)HLnC-WyGgRzfwk*-$W;;NhQ}Hx$%cICF9|I2W+X<^1*@RmT~&6$$^UNDY`aT9fBC^uZ2APp5k|fHg4s#>F`v2-~U73KheCyWFrs?&+<yhMz^Z!!>Y`M3~Kt-rP9I-1#<3h^@((*I-)TwLuKmaO^maX!e{OtGf%a9m^oFa|CKaj@;5AsgJN}88e<JzMbY@lWPKi+-qidDS}%Jyg$;K+7=-3tXQDR8R|X=>`2m=<%Vzvh`$gNY2cU(Gs<i80Va1!$>_IfqITLShxjOXpR=>4aX~U|pwmGT=M{r5y5&V97QT?w5h7g={y+<K7hsl5*tqTc;;{dPm~%!iM*7zu87WXzNpz)5lIq&y^YeCAc@6k#IHwfX^sSmI^cyQ${hZj8q@T0nd=)m>bg_1Qc(0DOqnZO?G`HEfhQZv&c%zRl2CCDv#KU#fwo-N>&ht!uGf<*Y)E2H+;ppK*Mm;8tNXsrnvcfx+5`?_rmb=@x0K`(Oe0*$qG&K?4Q1&yxhZx_#w`vLW5T0fW@My1_8U(oMXj5Fsuv6Z&!?|@`<q=+I-hyEpK{3(r9-joSPJ*F1=Y<cISt2meQJRg%O7m~N9WpMB<YS8Z{>k%HdyN`D7mnzwN?@i-$Skef6>j71!!>LF2I?zU=!fG0YNqCkCU+nH>qNA~8#3OYs$KBmzAE4wk%_Zu+JhQf*Tmk3UmCv9|5ZYvDd&qQ7KE&vD81Pm#dYOW)oD*E^D>R*4X46zW&ZeXqo=;_5^Pzwn)ms=EFoA3c3bl`x%EvXGrA+o>*1<=stugoS~bO12t=Pd0#tINY-SaKvw-<jM+YmCygBQYiVj^=jNo0zmxTTl3``3z$6_Ji`>2Su1l*`qjAuXqk6}Fq{U=4aVpP_YgNTa;CVvBj+Hc6(EQL3P2Za#C(hrb7(@qdh#w(j1IeC>R{|=cNbmrqewA41(aM@slb~G_9m|@JeZb6>k_8`k%mOWKTFyo;IVr#kUO21Zjx_BcU4{&^{B9XeP(0JZ>R#HlM0?F3RT9v6RpPCzvf~VSv3SB{9WuM}+mLG<c(JlYKHnK*0R3^&VKOLUk)m5A#SbeV?+*_lotQ@!uBk9$!hsno{!25{*2`6FUn4CuHk+hoPsd@>4qTNHMSqGp=AK&~<AZLA&e3yxO&1NOf_lpFJb%Z;U|2gO1rw7r`V5rxiQ}Xw$9+QSPqu*9uPd{l}SDuf`#%S?qae-f+kefQhlXPn(@BBv&#T>#Vvgqd3Dv0mbv-L8@0+*oJp<nmMHGIx~Cc}_vY5Ytcle!1dysWfSC_mw}D$)V`z}PDyJ54oj)F*^}%7tiNCp`zux!EmH2Unx38E)SNfhqy`R>hl2#fir=QxYIqUyHTLN6&1MK&!4Z@9(uMT~(Sue9b?8m<OB_C9Lil1%VqLT%rTc$4=BWVhC=)(^E@bEJxLOV$!R~xE3-7V@nUMTHP}RvsSR(PxtO``ZYuYQw7X6gl|+}|Eb4MnT)sZBrvnIwyHK~&4&QAq!0uisL;5Q<Y^!65YJfY^)qtNB-mB~;h<k%dw7+n+2!4wo1G^d{{#R|l`+Py4Y~33Q8nQq6`q|s+EQ9zZHlhEv-ehuB~!Z0I&p$F$i}se8s<PFQH7a+#2Bmtc5h75;u<O=%(`IuKu<Uv`z`@%sFs(02nIr{2_QZ|#`RsDW$^WttW%Kq`6a}7n9$TH{6@QUR+YkGby8|$I!~og?qtPmX|K&pltPx<jSf;9{zM#z#>{-z<=sraBR~GBUhjo^JHzmlz$Ra)xzi_sexca<VM>lm2%yGG(TRTlrbfSqX&He*K$#+~mZ=UFil1JP22b0}zP4ojjlMG#8;p`nl0mxf*K^ck)B_ks5#!Mt^<y05r6@=`Pwfo0&26_*Foq`_&zZM%{NBfpo<%<0W5S41zFLuHh3LrGY<<A5Vfb&a&9?Do0&h)ebocmzj|7Z<T~UM?T}R%6J;7-qHf=M_#xLLH_Dpq?hg7Gak+|z>^u+n_yBxsKj2H?RATU4MR=5?W$CO}KZsw!ykL-LD-yuyHo#Ok5efnr#kbg>NbmElAqBzT3d_NWJ<S>xCJ#I6C*Yp|*Fli1}&s+`a{h5TuAS(Q}MIWJ|X=^}T25J~`EYN5VF1s<PLRX;fds<v=1^H3sdi{C)ab>Z-+D@;5oL?oI!`r%}pL@E{omU3nSvzXz+-UTFt>rebi047z96GeLw@_Puq1v=7ki?Xcbj?k{>ZryfHV`;Q(k>k;AMm{ZY%y6?_8YT+KEp$L!kTT7iK=8a;E{<~MsjQ~q&aB~@Hh!@&<x$PL7Jk^J`d8$&A6;6fymUi^2ulTf+RDBV%et$_|<qJmp!^Lm8M$ZXNg3agKc+2%3o=~Q%eQA^u`BO0afAc4iLx-4haw_8$JXz!WJeinALv?Vam0!bGzxP8qU_ifY&D_oloS+1i&PteseE1C_ZZ;l<<z8Vh61~i9x5}kT+||*(bv5`(OOVQg2kSZr$AIn=M`QW13y5(!-S|^4W2Y-vf4Hj1R#>e-MfUMf2^V+4DFBE)X4>9?CJ?`P*vp7sy%O`<!8)nQA1xq0yehrQVZ*D8F*GNh0Zgg5zo>@4IkxjO$rseo-t?^dxSwWwDpvr?fo3zIab0NTc+YU?dlcrWgTB!A$P*u*(OBB`?u-F_~1H^heM-ns*Sk*9G~40fCs7_z7MFSIuE^G~TXci)ZcMmeG1ymDoA((Uz#<th#O1pZxl+|7#j4)sHsJgh~doIq}W(%QO|6`gqwbb3FBvx?<=ZgY=%w@1WP~UM63fvLVyYy%>P<kdEuF*0WD$HV~GT`gR^$x-EtaE8b0rw+4vH-j4aN6mCeeea|?wp;SO};#K@ko%R<`&HFvXB*|Aik1%z?HM;=LWo$In(nZggISaOb(hTO(*@beUXwq|;l*eVa-Tq#{NOJUYBAX%53o&c=O81CPOwU^QaTg)T<QIF*(t?Q^=0)6WV|v=1Zp7D3)P|JfpgLc73NmsXu<OQo@G{$ejpO1hg~KB+JU9!>sa=^Fow3F1YL51LX|Dm?j?h7kGIYypL7_UGL*P@UuSY+|IydV=89VH3%)9lR_tth~+6G0_%S=j^&W_q#Riz?aBx|WlZj(Z0z>n-<e$889ISmOFC|GP!HO*j@f~ovgr<J&7tQd2rWogLalRBtWU(nAu4TF=nI&eglS2WK_Y7$~9%7H~>qbc7z{6I~l#(}NBj*>~}2zYQ9%><QYeb_J2>Hu;b@s2#mLsaQ9-r=-C_l$@2PV$5quhl7s9<&;0>Jh<~RYWz@V$AKS^nx~fKH{Axj?=S~rnk*)jWM0mD92pkCjl-rpzunH&TSm5rpbfrXkAITrx*F#@Ci~s>ojPk>2HWzAW%!mf~XNiq4z#;>|R+6?%FT#!64UK8vus}#Ez<j#s(@T;=ZLNvoW`Zl^3|~5-@`N;r-I)x%-C)R|=jB-95qsb#r58O`2Q5aPq{803Z@WN-zN^1W-Yv-WcWfN&FtV9d^&&?O|#`{rC1F+%SpRWjPZm1$bnzEIXjWQb5WXc?eW%!!oZX7S$9PB`?}RyfPiAFhdx6N>T^T%F4oT!7EJ^gqGtv-%T^4Nb2DhMAHtVV52etUifS<vNG`bii)Dp{jlqn-&JiyF#~M|s(mNM#s(vFHr-B(BJzMm>dvluAKc{a^P%1LmX}LdG=GF&jTcQphj(4Le+I8|9DaDuaYyEGyak|a?PyY_V=9y(X7}5Itlb&CZaCB1lz%X(39B|UCe~W>E5Pl;-cB44Ww={+p8M@OoFYMaHZ~W6p+TuHzx6}>xBvf|v$4?=6=0>U9r-y;w27m`onMIzBW@pVOmM!ND`cAQqPh)))c3xYA#KYz%%)>3U)tI}dvo+Aq*W}n5Zf3ACubN>JOrqxV$3--J+zEOHIvaBco(^cNScPd%jG6|jahJO=|z&X91TaVPhN6UuoU@P&BB1lOW4C>qR46q_IDsmhABF_y-50>u<J+{%evdw0(TWfa6h`?a0)J}Y@XDDbp%Rs3+#2L&xDfgU@3<WEVdHHZN}E-HNrU}&BaOkM?YZDEgvRLQa`l)TtA>KFg+Tc(NFTP8I($f2IflV3he*cMyDzfsj8e7IJ*%lbgV2$sL!wPTW<vp&nlcm+a6?9^3`7;5FCdT@VVO6D2KmOm#?hJiVG%BR(z}DX3=?r6i24QzOL^bRr64@5Knhdx3i(hx{QSO=`Wmx%@;2JVZEdq+PyDH`!~8HH+3e<ns2npp%V6GGT?;E`j_9u2akNZl}}z0zu|JQ3(NH_j{h!B1X!QJGWKMI5Kb*%JhwHxqoITDzy+3x^>-3=)N_ct6AHjs=aF2fRJL@-%P7JZJn(*KxMx>e#SdDqgtmk!zEu6<8lc`0YbU1Fdc{<fgM!qER4bf-Mkw}ui$m#eGlSk@aiIHVJx9dzm9+z}Op7WAlkRV~JvVaQ+591gEhXj4b{s%NAe+K?Jmdz%uF}yZMm3!_>KAdr8rS2CqRt*M<zV{XSGEaR5ba7;h7O8t%NPZp)!IWMeXQmgp5R-On&b`61#e^F$X{?-+_!Ge4A#Elnc}hCv{_)1N<xbkscimUOb0Io;veZ=Hz&|m&R{uX4LXd)V!^$yvt;{a-nX01{73}@N*i*5D7K-+phYF+Z!cI?UyvegA3E>S(&GgHk7eyR)M=i5UUD_VGk11}bj|;xQT@eE)5q6&LNkTH_c*gj#z00y_WWfl@nCu-uJo)MY~?0V$I7{}-sHnLk-anlzp$ey-<P7}6*IZ$h{kz-=o_q?AW~Eon1cFB08zh2e~~>29;|)dZtBM~tE)y9$G^Lge_xKgRT+7WHSO3?uU*0cA=RoHs_7cG0^X2Q@3Xpak=~OLK-m%DSritF3H5*hd-pcN!HLo`H{q>ymi!2UFzws5bR|hs--pEjCJ5HvMp@P(d|B<NH3%iqCQ#rKA#VfJ%5^V1@TFQ{m-ooAlt?gJM22VjNe4~dgq;jo8l}&w$id12X~L}~@yh0q3iBGqMLy$QKyXjPwF3c04Y34CoEv1$cf9$kWpry^;SdnQiUc-()&MSdl;vZ3?i$a$ZT=Z#hU!n<_DOK4v*4m|&v_rQ0a!yhJ9y{QCtTz7^u>9Z-O(vkUA@dMv8gDd_o}E3g)qFv`ipj8d;LPH8m7<+;IZ}KQVEPA^*Z&nnt8`lrxYs-?jJQf{$=s_0l)XKKzW=AWs|#(n_-Rn>X<t^-hIM3WDS)ficuzGvhlQV0MQ0Nqi=kQs0zechL%ElODtzn5gJHEwl%5#HNbfY?+#|_)D_B!Q!B!o&P!qQY@IDzm{UI64d?#aSTrQ1w^!7$B+d>fkE8*etnPD3C4u(~HEOWQv-*6HwH8orqwDqla8Ps_5;>42{L>~u_D@0=X&_d|)7&NX0Vjp4<!+NVLLksqD({cGyS3<kzH%8#oBP&3?ALms*GW{)O8cMRrdZaPXp7JNS`|yIq6$IC<6E++xTP7Yg81SK9D@SiI6muiVbS~_(>1AY`%0vf646|w4)jkLfC+~$+0*HvV`3k!Bd9S<!Y5p~&lf41`<eE@3z01-#v@_<JUDg1v}RkpJIV1c4Ikt9=6IDp1PnP|S@Mjpim0LjjzLCJGqfB~-hPie4t)dcgZN@miZ?2+HW@Sk76>4dkbPYe-s+`A0g}u*{cK(?^+y>I54HY3kMA@nH|;=&soEu>G^lE$y#nbH=}aRaGfMdGp`iH(*C+7#GdjRsJV{$(1CND##D0!$9G=64>@+6nc}7Z6l}l!_x78#l&}6<H=%rKN7^@xJ9{-nISM=Sg4Hj8s(3r}IEGJR`>NVjVKyc}ZeSuO2o}tw6g@W78O}Q^HN#Jh4xxO*f)>z9J1|O+RrA2*YT^JA5$Dkl`4s;VP|9~qx({4ffbVG?&-SNt;1Iw$ab)UZZ<mssJ+?Z(*Y=T&{o8}<NS80kOiO>s}dWtd-XrZ6t4oYZC2Ap|PhA;pcN)ZZA0U=m(hQ|Kix*b!S%_<Zx<P6>0YMPKqF4Z%H6VpZ1??E|=#!u^xXl^+B`%A>tV+WJcB{P<4a}gIVcqb}V2(dm0{QGhy{YX`_EoOmz+K1poMvgpwBDkV{bYBYqh@s7rj%Gk&VwyKwP9V$Eax`-~hc{hn7W5;f(XT5MO*?^K<s|DuWHWkvRixXRflRSe19%_$uW+=zmM_aC8Vj|dn`K_Z6bNS&Cg?%%Q5xfkSJf1|)~JoFuUbQWK?gn?v*&g_>FwB@yo{}}2M<o9N@&N>?C$ukirz|-mf`$f6N>IntVl?1?sA3pr#T$#Bvs}5?N6=k1Gwwh<4jTzJ8QX1=~Dl*d*`rrfV6WxbF2DOPrK3AA>iW+t|Z|rIs>bQ@@m!<uUj*Xnz>mHxUe<5MzZ}J?(0kmRHlrcW?9^SAV7doJG}J+<)(zm2ZJGxCml5MmNrei%nky~<~Ru;`4sslLr(kMP)rLMmMTMX1`t+%7zqGb)lim?_juPq$kl6DiQ}Q$&zB+OQL2Zz9&dpv_Q-lz-vj3TNnZ&nj@<(vp9dxyobr}M^V2`r7DH(K*$0$E6|EHd`i%Z%c0UA8zl;JH5Jvw`+YMf+Hzk=v>m+xw`Pih%=s!ZY+Z44-n#w)0QXa~!1Ik1}(MwvDw24)))5PG{BilC)x4x_?(4BX7LiB}ZK9iV@9huD5@6y=fO1)b>-bnkdfkf9#TOwuwm%_9KQIOY<GYETT@3YTl_?ylr=^(e`2Z6$@e}6y(2hdr-KcU}($urCz{X0om=hKcn_?~+<@*b2EB3|9C2=bkkj?SmM<2kDJeqS@dnU<H(Qu!kbtXi1-L3-H=qshWNr~UP@341p~Z!t}OeO>r5+<bD+bsildw><(FT=gD^q2@5%(f5~>5}>$xEik?}28Yiu=bwT3fHcGV=dXmKg#N8T#*dpVRA!1kIE6#L>m%xZoaVryXN;82c2`s+5FHJNLsuGQ$$GiA;wrTSR);fcJ2z;lkleCcUH(Iz8K+=eIF%%qveug(<8nfoM=EA<zUS#F5C%~`#(xf7!}Y_Q)3WJ}UsUH|ln;Aft&3-I0-Uu?2TAI7h@o?UfHxjEiFX`OS4h=!&X1|Ml*+(@W2w4fWceb!5QGAAU&r|p{!ZAvkF&h94z(uJ-}A`69X?^=kGJB!0yhCGvRh@qnQL-HTf(1UiVM9p&Xyt@*fG)%(N(#4Iz7}K_GAZ|?>!a<IoiS8d2qG;oWhP6j`I|~V-dJ<5fvZ|9mh;+!hh3=8PYovT>CabkYR=KIoBHOUpjxugJ5NDnyU*Fb)7Nzyi7e`YTKtwaEO+D{{U%uH(4Ra{1guVJMA(_W@}uOmkXiWOf4ZhyGw)yfkw&X=phi$MWh^3xoL2Di99){{}P;bfHip+rU@=LX=P8T@>)UIqcPD6QdSMbL0p3Sl5z3O>Zt{nM#dWVhW;9m4&YzH{sVcLES~@vN5c(4#x_hPNAmF`)x*`@QQ1bg(KJ7(`x(=1a05>JsRP&TxQvFF7d2_@xNVr-TnI&q?PtT)lyUxcpAIRi2M6jm47TqvoYX651mi)r+>^C@{Z2>r90caS{uH3CXUTtsj*uw7=(++l8u&lj1X2PM2zAsNIEo=Gm7JFzM`oZfW&w*=I-+_XL!8KD9hzLL$P{ZiTywX~^j?_^yU3mZ<&w4uStGR~rL0mwJ!(e}Mehi<Tt9mQDmM(^$MHNLY@Ig{ZxW~{oZ%XJH@={6yDU0$E%==k0KRPp^W@xwQ-rRHG^asCl`|-7IX_r>lhCZsd8>3{#pq}p8_~8}c|P+tW<-Hnt`w7V{~w4U9*(CtMuw~Q*?S!@!`cONdTYBE+@4BrFMato=`99;Ni;XA7o#T^CnA>2C~lT*{(^)k0VHamfh;K){K<O91!NhGKq#PddaQ}hosw@YK^h!To+Ge81f`0dM+i50oMDQpD4X8mF67=V9Wvzd=~1a@h6r@&x(IV3<%(}P+_NFC#&)d(w{;YF=yK{3aIX#X5Sqo?k=UIi*(sP5998+B1DV~!1%IWIwr}I;s=Xs^m|wb$pfz-^M3g=vt3!_hGted^U*Z9v;!u=Bp^(yq*_=Hb%lp=qbA-eSsirip`>5jheF{*JEpL3<4tkFjaHh#M?3|od)dwdPVnwbHrvvBmxVH<$)?Y=UQB{<eAH3G&)iKetQ3SHN{cXxMn}ohdj$@q>2xD-^t{|w~An#6S$HJ?CLzVQ1Im{Y0pMemET;Q6bg2%!Awu4yxOs&E=&7IG6Tt3s@n#XlFQ3kM*HwxYHQV#{J%Fn1TI4C`^Symf}>X_|ausM(G064Tjp(Snqa~i;mpa{Ka9T+(kaURHprmPOa-eXK4L^ym?4D-9JI^S!hR5Rj7*b}zTDVHANO=Qn&UyW|o0nSnLYRZ<6bxvqg(NxAiJm8LgM->l@eGlc4O&pn8*qEfZpwm{{{a{BK?lXJkBkXKnrWqpj&tTFqoA9hMrJ$h1V**j&ul?s)DeqRrhdwe?%XYfX!;(#$o>P)gAN;%3TzUpeCh_a@m-t5A!w|IzftDFwJ3@Y5k;Ng<o;@;?0+}`}row$mWf9kQ+9b1XbK~Qt%vr_xRKjs>j=@nui<U(q;Thy1xetFdDL5ZT-VGAnl&Z39zr9T4V1<G#)KAdDs~|2}MD5`EbJ2xaC2Z>-zEq$F_iDCG+q2G;#{`NZk>cb@420XS_|qh&&EqgnE9F8PPl7oCynKp;-cg?XkvH&`P8?ds2=muh{o*RE$I_V=iS10HkGaBuFpm2yM=(q`lzGIkO@_6l_iNX1Ut)m5k)E}$B%|UVPI+6#^F<$KtB!rzOmVeLQ>!6vJgW_rEBhVdF(?z*6u_xw1k$sb8txdD&(KWXSKj_*@LZXV;jQ>8ir%dAd`)Q03e~+DyuGDjS%i>dZ2c+G979~}ij3ER+K_<)Ez|>@=i5?$56;v=o0i1QmeDKd_iF9w;9B5TO{By)o8YAX%<TL^^h<_X2)n;V=8@lg<%HSaErWT0yTBftXOhyO1DKx_9Vr-}&{>$70)Qw#^1oez7t;~)d?$daPRp!*a;~4{3BZjXH4TKx0e3Jfu5ppJS~(W6X!Ou-u$z(j<nIRE5Gy>`yaRs|YukkcvBX;9eOZZ>1|w-DYkLnUKs!`SKcE1I4cYGZpK^rR<$ag9;w-2lE^S9H&D5%fuDBYD0?i2UL`qPTGN}&kaghsjPCcuFMp3h#K9`aC1gNyOv%fk!Brjj!&tQ<b&=R^pwy7+r;t%GgB#9y)O8<T`q2=22|AKnyfA%NqIF_>5A{7MKu4KU-;ZGERibNy|KV6me%hx3dG;any2E!>-<GiSYXbaD7Q}XE1qM4kW_zZB7L-AO$2p9eG<b?!Q<KfL?8k{G9SENe&l1m9h$x&!lYQmTFH)H`=xJz&XbSR5<ltR>1uPXIihiU-BAq%c@$$bI!KAQj4n<6|LLE?jYt{7w?XlNx$s`Rhj_qGS>DlzjRXSw0>dMxNu{>P50*PU^j%NgO4FqtsV{~Ncg2c9iv4sP+~>GP4n7SlPSHZN4PDKJqS=1**?lCXyAfH7-UJ$~D@?3TKYQr^qqnV+ijfSgDRW9S|TB^-v8mN7Ft(s2~lwfAm<0Ij%{Aq;f)GAZVLP%@#Umjzxoak!^AMUiP47i1WWV?DBX*E**q8}r&Z$xvK4b-h#ioTC<^@&PNF&As}12rZpfwl{Hce&`I7;KyB1w+$9;_N=R{Z}cJQqWDa(6CtSH?r;k#d+_#c0aV31Fq8XA(%(TGArqx|Sgs^#rBRVnt20suiYlr+58ZEbjARv%&S<p-o>+=J$l~rLtahZjY;;cDrgKE&&sU_Cx&<R=Ba#24G1x$ibk_6GCN|;_29y==t!Kz52AB;c3PN?dLZKlvF$6Q_l_}OkI8p;@l=1{TpG=McWpO&B#fMrOWEjgKwym-aup*(IonjEX&b(6SNf9-PX@qW#(3U2*e}<zfo6T1{`{jiL!)KfJ8?Wa)2$?-&$>j%0KqQ5=E?oT#Ku~z}=<A$xn@7{RPy%a`DZDYGE{aoZVOc%N)o2{K`!YZZ+mbQ>4+$3i(OzF*LnjUwB>-6*b}i{cp{UKHNymRr)=zoURlHHE=Vu#1exy{N#Dxrp593*<TZh$2$*i0!FNJa+?I9wSYO60LBVUUy84)<1y8*`)OfHK(l7ui9eupt(J=?ejah;(1h)~Ph2pkA1a^((LZ+O&0mH-&g9po!lN{(k)PjJJ6P`0!0Ff~9#V103NMyA$Yq!NCboG`vHC0E-bPo{UDO?%1qo}P#D=A2`DB(nPMaFfk$rgn#Qe5{x;X>nfBN;aa9AB!{UNX0Y28nsWxOgy8Ql-`eElb~`}Xca7Ro0+K{O2{_5VKD#tiKbxDpfNX5u&vy%+$=qf12>&>9QGD1(XSF%4BT65qx#f;zGyZttsE-6fWRX?(cgU85nmw{m0|@hmhDv`GMox(F>*W|3&OwU3)xf;q3KR<a~*i0oc0vU46g!GA4(3u)le3sku9a@QdVG76h*u_x;ijP&RvM66AE940_L)s5YW*K8dH)cwRVywqt*1L#th&04-R-92rBOr?T->`)Upxh8ODlL(V`{WHycpgb!c?>DuOSiX5-GN6ZY|oOwO-YR$GDWs1C8xeR}pyB2pGJrOxu8w}pFxG1Far^Vu0D*-qha#*b~>Y9V2R8mpO{2PlU>_VYzJ5-}>-+6V~fk`vuWp<-vUj0mjuE5OkQpLps(b2+9B7D@#%b_e<!<Y#qd>`bKnt|xaa2%0Uit7DSQdr=<LW;AWeZlHep1KSvOT$3(l>pEh?R2h$vhXhU<{K}q+lluSAFyvDbuBa<gA(>k$INP05zx?IzdF%}O{;B$v)~ZGO20jk?S6|XQh=<oUsA9Hrp&A=3L<S0Mf7iecF=j@@p&b-5P?Tg(@P_*byhBTb#x_&eIWR*t`{jvfNEO(8To0y!&egZ;>#%~oBf_>7HqDK0$?7HPnTXGFSH1z|P;)q|3H%07T1T7Q;hJ9UpH-v-i6)0(!j9<k(f#+1D_82~*h6k6>)-}Ji5^p-;=dRtxQ=vl7nbHww2dDJN_WFgfL*bD)7NsCzo|x+kIuuD+Zs9&jTOVxg*-!OEE_%(b%GY_5b`fBF4k5u?+9fS$*s24tZY`O42C2tbo9^)9%s5%Qv~b$ERpbzVc8zVML2#skAQTMqpY=4@fsTf^TNov2U=i~{+F^}@Eu>j+DJLYtn6W}_SN0){H=W@V~iLp(rwiy!t7{`+KD~;ND%&^Jv%bYoAvw8LZXFwALI7?4hi_G;-;2!TQ{nm#(}1le|K3TR>c(t1ekXxsK2&#sY?S^;>5Ayxb6SI;V=R>x_{sKV?Q*^n?$%onY@@|2-RU}K-Dn!CMvBHfk_SLOy(Jk5xthc#URhSsqx^c_ILuh;ux7~_P-!(SQjF~9FTrQkxbr8rbv~qtfi0ORUoLS6U0dxk^`Fl_ms*YdzOs`7JN-WrLkA0a234ID=exIMk$CG91J^{ix1cs-LX;5=R-eg{)N?>gx2yA(^$7qzn=dmTv{&m2g{dOd%}!w3`w-E@0u#;v{^M>b=X!kB;x{BHTZA~!^~Y12~mlq$(XIE&w^uz>^~9I1m_#A*vW3@zEmW;;k}HMA1vg9`Z`coSUtj8XX1Y8zBk%muxtE{rQXM{w?Ot{9Cyp{j86uT7eb~8c(k}jT2f$WIZGE?x=GQB-7hhk4tzV9OToBT%;*V5TPIs50{Gw{Nwi?oyKM;Rt-*~llZS!vwJmxbfq>X$SVNl(D)v*wkEq#<A-cU?olFeRm?!=^yOkHZ;ZE;ZmOW|2y--TytznrX#yEY!EV-mD2T)2L2nVzIhlw3+s8*v}n7Bm)SIxcSrKwwrL(HbDWR_jE14iP+&q!>^hR&T2TS{_mLp7P>9csNUA}ai?!wjK)^|=Ywd^{O#^Y?h~xA}3eQ0R(4TY+hY{Qt@#a0;QvnS(c(y>AqrlLG9Y{XYAka>d&rI#$r`@Kg8x=MN({l4S>K;x-hWBxw{$Jeua7$3k>nK!yYD5<C%}1VPGl;P#u(r*MOAegbDj4yB_p&EeHbv|Mo-UXWz#_2W?}=IH>BYJ9alzY(Evg;zJgUmT+vk`s*$Ee#;sfI+@9=vqY@->WB}IRtN%-5H_49@ehrV<2!|m19{!;S`FOdbT|l(hdx>Lnte$4uv&{2Z6NiF4*9~KQT8&m8dhj)g|0>VGOjBx`<=}f#i_QC}QZMcK|jTBM<YcsfXt!m5Lem9g6T)At_uzvr!S#a4agRS5diNetL4V%!s7<3r`LbzeLxcZ))87pU@lO&9%`9wsp{Q@kOq4m7$yJTrp>LuFYXthhiS5T?_R%;t~a3zrlzEy2xjpL)9z{+#JTHx_@7AvR8iV2by`N%jaG`lmY^N2ouQ=LIn%H$?<ZS0H)e$!G2j};V*Ntje0{SE^RQf#Q^XqX!kXKzy^h>pbuS07!^D3mL|1pD?WSp&nPTfByR=}H{5W29+BbWP*gFH-GI#tT2re59zMvZxot<a4KtKR8~FJ<GUq(aa?3JAW?hW2I3RA~^L1Y2By@teNSH^BVh*0xc`3__j?3%3XoNaQg`jT4fvPj@_?kF1I+9aGDpO&g@`=+6pY7S-X5LAl*uzm{ngLI_80(a8a}3j61PQ7D)<?Kht&Jt|Xi+KN(tMsdzLkl%SemZ5D_ADv&ublyE6eBIRO-jWNesR`l%=OtK-kQL(o;MlP>hFm!)-Pub1~2P0D$KLQ1^SwTRXDM<y^kSZmzrkq>hfj_kN@%-FsK=X!TjKT7EDY;~k5`f8=(qUrhOyxSP$#P;G5b*IcysG!N3FeGMOdYGUV$7XOh-K_8nm7yrbma0W_=w5@a2KhnEr<75Z1f_6kOd-fp)(sxlU6YGNpwtP6ipPtZqakW3#+ne=E)ApV}S0eJmXOYJfJ<8<>f%it+AtxXh8h`Z1=c=@WT1duGDDIZ$rWz|59z+F5r=j?Emt{3~?mD_E)+`JaT#CDmOvD>sbks2+LSS&vw_V(9C~rzKiW!-;-7FfVZf|ztxSN1*D^4!}vNh^WLt%m689boG$W*0C`Zoq8Hu`0S=s|v$eL}+DZr)}DGYASuZ7N54LJ=s?qYlhKj59D7)|j>lVrO|#gMG*PLAZ?oYkhuOkO-2$x9wUs%h94Bo96U~bp}zrg*Es)InD{IRu^N(STC%};jKV<U>Kg?M*dh52$Y1$HhTZF`k`JG?kn`rhdOEY#sp(B5eZWgF&R3(7T`hEO0mH!5n|k!iy)mn!Q{c^u{opXB=U}($#SSGOb&gh>>HqZbx$PbmjMO<_7zXT0*Sr?%BU~dPhyOH)yX*ds;or?oZ>Oe)xg?%_6OYlTtX1-*=9N-gvD1>tPBNu$-zsCdC#VbIe+xSS3*%8w@q2cG-e&E|KY<;(8Ffk5x#hZO!p#g>>16&OYa$tk^w6*pHC2x+{yw1UlV4X;mclY0^B)z3P`0D)jFupOIYGVapp&`0}V{Ua!PWK4mW?UmccE3ThKL;b->YH*;vw#gL`O$a92`d$&xY1YC~!=S%^NtU0;I0i6QyI6R$2%M}sSkq9Af&J#mKw>nT+J1#CqigI7|!xOZnclw~OSdPvTl1S+W%CCzJEVMGYy6?x1JoNc7kKOQZRl1iEr!|zwxJsK{iwSRqjUOTC7h1WKR&jZIN>v(mzX#`32&!1Z+*7Yi>0`6JQ@!81v7ec&|jCD)fqOqjgML1LzI?_e}X8>K^?0EUaIE1u5Y6agp1asKsxH{f&vc@}Z*0Nfc-UcsRr>_Rb4Dv4ex+FH;A!x>Wu4g8LXuZK*Q1MjF*+#3Y#7CxBjDS)QkRHo8(Uhj<TwboXm{*Kh{OhE5e5u`P-Z^V2DP@AGG{lRuL-N=5x!R*_9EK$@>(v|Pz{>o@xS0ze8a&!vT1*byrwg#Q6uoHw^xH2@bLp#6i72NA7pHJTnaH&Fg2QRLpG;TL0v?Y2A{$Xp+^qr;G^aM)-b$P?eWK^MQhJ@IJ19qC1T1HPxj*4b(SSCr#RgZZuUJK($T<zTQYsK@wp3BJMW{H^IQGu|{#LRmYLUGbxO&A8?{1}fz2<51o%7Uqgr8G6?QSLNHPxRnJ?{rY*Ysy5P6N0^CoGL~X=Z``uB_erOfeptL=|y_enQ$oMfJf(nKu^Rro=C-<O<2JAI8EIR6bSXC{Q<VUf7HR=W?>HMNEON-1Qtn)8A=hcRlHVo0?2#V3`l4TT8PPri0Q!%*GkO_H}1m9UP@iC+HGvAaEDF^%g|e4-lbAoRfR~x&;hD_$)QQ1=?$mXxj9n-?K??x;@$gK?@P^c-edAj;edCp3es2=qe!pA(XhI59K^c4_~w_{6=T8dn%mBES|I%=IMhd-U}hn$oa%?t{sX|oz||7mD0%0)aMekm~2ND&k40HP)2z|KIpL<plOvWKnfo<+DLL2?Wn$Nl0tl7pGaqprK{CSnz^J+SG=puTCDF}eT)!5Lkn}&CWFg01W_rvnJpX-Nl!{*T;-O0jt8ZzFByi7%B;}9V7xgs7{{I6PAWi&g(okbNz#L3K0TgCn{FmWp`2B8zHe-J$h7pmjd(XF+PHM48|YC5Zdr%*gkb}6!vx0C1Ck{sEcRa{)wFmaXBtzLE&_NkO+e57t3o?A!R4U)C`3i>kZdk)Hg<LFrq>ob&fv&v5)nkp#dNyNOmcOxX5J`_HLK{3JTF3_&OU>=R0gE18vx0BlvBg9wrI*ZGmTVaci7l7BEK%@0I+7=id`rQaR3r~Mg&7c>xYEhz_*l8cD6J$PSO4V5BW?E&sA9@`75o1EU|%j>CiFxsnG_lkS13id@3C;{6Iwt+)rbsR2N3nbq5Fy+YX#5DRe^=zIZ%V3akS^>{K)eTpn+mEc#7Z`PSyakiWt-C$eLKyyzu0C}HxANC?A!rH1X2o62h#00!X>C+zW{RI<RM<<-uY@LYs}CHQIs7=?x)=jQAU4G9(N@IrVfCqh4wXmOx?XC00hCXhb=yiJ>qqznch7X2~f)=1x(qQ8LPjVqEN3Qbke1ij%|COdAh0qvTko(&SGoo(+S0LsD#bz2iY>ne_8miZ@k7JFUQ%e{`nxSf)op$nc;5~{|bab<Tnee@Xsj?#LMZa+d9f>}$#d4WDy{{y34eyS)*CylxGCUxCzbY%;&nQwRBo)3iCWQe-P>}vY{=41{jA{h$ui)il?>=GVpn6`hC9_rT{S-uJDYLXPoZWW1~ga-(ui3s5wePrt!u-$j|v>#87!!BD^h?KmWf4W`>f7khqbp71aY3akBhE%{OZd9S1dyshfLWX@VIFDyjFc!&yKs^F#VXYDdgU`9mP!f~M2v{5vO)(dF%pL?N3zVX)9w;1{dm6eMiTC^PiBaW3s{!R}_Ad9HCN{Q7CZ2B+9<fscc4(wHT|bmObC`a6x&YW;QyKw#hH)`D3W6<+E&C%(@2lQ^PxHs4)$1B=)yHig+U5W0q1=Vl6ijDP0?m@pQsD~qNDFxwSX4M9{iak7g||rQhq5Z1^Y*uXQGmIq7nz$Hvwb!IEfjtrP1wxB6-3{!sftB=``enjDW)|yYzZW^ntC=}f08zHta74D(1K%%*+3N3hG&-JizPR*D*Py-7~4du6?I-@f+#(fu<cZ0e!!#K!!SKAg}6qRv@?K6v8>gC*zH8J2XgRITmnbOoR^wp$`GYCDe0V}jXOrn`&Tj8U5P*{Mp?ze#Zf`Sie9R48N&!jP1!|C<+o0LC;Hr8O=O+B`nV}6@A5-&k{s-%UnJ>tA8IKTM!e~6J-S-NK6_dHbmwWbZD?x0-ZK5_Rr=S?NE}I7V4~`mrU;|9(}|2_ujTfZ#(XBVU$3G!q1HQ}L9?xY;7bq+xMCCF2_N6Jq$KVDq*pBnXE6hiKaQDS06F=++@f+o@IZl8cw5uKT5VX_b+`sfVAoaZKLg)-aZ~v8Up$NDkd|vZL*+?uQJdPDj;;vfXc2fNxE~s+i&4g@Z((7<w0(J;v1sB?XVpee<R+#FIujK*lJasH)a9)1_}E>ZQ|v+zAmsE%tAu+|dDk|EJufE-RgakT17Nx3_&RZ-*k(3h&mu5W&okvI&o4}$QkI>X{g|g4$tC3u8iXtg)l)3gnnE>$$mvCv!w(G<w2=tv(I(WxGe`S;7)vA!FR+}C-~ZqmwSX?k^U0>gS2prPs|<S2uqh0B>RwwsB)t;o21dc=@!6u(Oma=XXk+Un-6mr9p59pClOF8VKWAiaw1Pxyw*oN6IVaSO^RM~C1#j{ucNz{erzm+Y2QS5D42Xojp0-ExIjN(H`%LpA;VRG602B+8$vLlN&u2t21hWe}%68rk>)WmY%WQ{PcQ&<Y`S!Sb!=r$fk;-orQ56?&>#?0Bj?6SVT~|ZW>ii?Uh!hq2^`id>aqZS7H-wgc1|JzWtQUP@77xskKcf8o6!^SFZ|!L3IXyK@!&E93*uUv5DsRH=mI_u0QpHk|oh1hciL@&bs~QV4-E<oNkJxLu*QY|EWL)cdQZ-AW+0iL7&Z-H|S`$xFyB5S5pJ2dg_^Mzb`$@7Cw_A2g|K#m%Oq)sE#YyG7sUk9Yyo6K+tZ$nM(E*MJc{#e*6-oj>LQ$8EH(CY$gvv;Zj64{B9^BNwnE9eRjHv>^nWFLc3v`@j0Y25*xL=K_9p|H^BGcLuH!b=*u0uh=NoJP4kC`3EjZy<lKFM(7oQG-Gjd5!*JrWip58zo&LuTmipIJ>#bwgxSB<bE%{#V6B7MTuaEhlH$P)XTvFO&p!;)h6Dhe*b)0o&uc(RE<wiP4osAjTB4=kvpjXt&pOxl_R%K%PF8l@YWd5dOye))XQ(uI9Y-Dy_taH&UM$_o^9+IeW~5mL7+|7bg-^rdvGdO7Q5|I#8y92Q;iQX^psL*JLb+wvU6SLD<uFAG8Xh_<i=bqXO)-PZGEmYp4Pi^b{*kZ(qW4V3Bow{SPl0UWtaGS63evFygbPxEiz!Y-k3T@vZmVx&b7`1FA(0I70ADh|~d0(eC*USth(Jsy5+ejmIcO{)5VC)&r*G*rqF5dBt@DCDtb@*}E<915QerQc5ZEOPOt;AEOqB<xX5^q61$8WCM(&i7J|02h9cJT%^T?GL2Ly<FM;MVb(;qlxZMKt>J#${?S;#Sg;N!RW6{L9$E_{RdqQw$%!J)@8hePvJqlXJemoewih)>2jk<}LJWjhj4Vfn7=wPF^)R-_pjpvMcT}k!gcS4^U+TtkaW3-Wnc$)B>J3_%&&dso2mW(lCepP!qoGCa5otJS;qXFW5Me4@MY;(bMMM!fiuLeu{QP)nic)VfHw#O~04}TulDqkDi}<I|pU&GlLt|%ix2d%7-CcBILK3nZ&;Yhz)gL|OD6jH)|Jttm9l`FGqJX(NylJ<6UNEvtRz@V5HnUBGCM3%w8IP(1?>cx}hh|-{A2#-MPbMTWHnuQAC<4*|HE8?dZu<IM{1~<W9kcU&8soCI)zHdNYeU-pHHXsnx<7s2)qifgd|ltN0RdW_!H2r25t`kjt6TStF~9TTMtA!D+?9V{XEBTD#kD=Cu;Y8@X-4P(I$yzmUmf3&KkY}(-_U_Fnh48mB}zym)6yD|rJ+$l1Ij#PnCsX;86sx!<k~<u>0epue%{vZLgRvIBDvb(0_t^9fdk?f95k#!-?Czc!AXrqgJF3NgQ*2$0*rJRk%?Rx7)EA>Rp}rlCUQd3!6qad80~2gGzc&W!8@OxuewQ3RJ9cmNI)P-BqdQ%2q2;@UQR^l?ci{_ZO2;(W)B!S5#?(@fNvAgM0*|`O;pxGnM{NzV?koUf&>K8`2uWck%e&lu+dhmYG|)T6+|3PDYQ@jh=X%a@-7Y-G9-nE>dM#AMaz;EOC`fnS&c_pqP5sNi9{la;0IU>f)WWsfT+N@)gcn)B}%r~<&w*p24XepTvB60KVUf3(7^bYJZKgd4H>tu5XqsBm25l^x3*S<V2wl4xgaq|Qh2JNp)sM6MrA#NxPBO0=+4-8p}&0Wzb7alkzXN@lHvhpmq+7x*2d#A8XyZ|0o}!uGqUIT7ve69i4)f1#fH2U3}$ol_*H(lVK6)a^B|CmzAmdOq%B>+#BT4~D!XgZ1}_>9x25rTR%61`ppzMCnn?3->frAXfQay$&4xYC#sL7pM66*j(bHL&jCok!7cRhnNb+yPioWB+#oGZ^#Zy2*r!|)$9#I9pA)h|H8REj$g$Uw81hF`HJu#Ot7Co?NrNiWfC<4Ly0m6!)4i8ZU(FVqSJ|d8TrS1V^>2e=c-~kK300o>sU}Vrh`sCAx*gw{AB_8yjJAi&$H-EgT=2x(#Ye(Sz9A?N=&|uMYFC%UgzD8--e#p7}Ww3f)-=6MVe;TrD`mE;=PN;rXQz*8N(>^!r#)SzD-d8iRLN_?+>xR44a}&j<-4J<*SMO$<Up?WYy()`ldB$hC2Ag9!m=hA=om(mJauh482pb1<F5>`RzQtXtj|~lt<r|oNO*b&A6jwQ@tM19@Qf=PRtC0b_{)Su*90D>tO)=%#;<x1<pnI`J`26a-=-P6SOnD&xarMvF9{612=lob3(OJ4TUKPXsx?5l*d$-u!c5}dJeVR8R0qS6^1B!IxHk1coq)gC~kbHL#hg|YvbLF<YnoeiRE_~P9D*hK3JF_w2xmqUW{HlWbk%eu&4chgk+2CrCkkyb`6f(nv%!UPo5k*!{$aQmV4>bf~x2XT!tRpYin{I5}kXv?g`YD7q4Mh?jRAe(};jFd5w#(hKsuoRLtI}byVU@M9=zvng2C8hL3M@8Jr6Vhww3uFf!A-|iP3iN5*?zvrmh#HV5j&+|H8#YdAQ=T)aqT=>PD1xqHU2b-5{22vPPRV;I0Up`a3}5_Y}U*zVb$lzg2m9i1?w?%3hgorC*nYowb)t~&a!6?53L1L16Cpi^NYbWT*uSD%7PwMI5HfEJ9F!8?k6$f&SgWct=|4CG4Y}<<yL5YPOom_$|p~vEMJz<yAB(gjx^jh(x2_;#_9d4wp2)n+d!g7Bi)b`8Ov*^Sw24{(sUIMbrLEPde<MsvJ)XnKkSJD$dZu_RX6tf{z|()eTxh_<dEXiz6$=cL?FkJTp%J0&ECveOR9uRZ-okL#iV$Omqo+Z_<)NkEZ1<W_}wrbG6qWxC$3YsT|dTS{q}0?vE;D}K9t%e>-xECZ95|~pW?(P{3ySk|1zwKB66XB_1R;4TMEkriZZpnqbRCZ#DIaaS;j$E4kmSz$+&<e6f%%o$Zhm~>iYFFbh{26HuNp+u0u)s4UaaYC^>At|B=RX#S)zQB^j#&k>M14>Ku{`N%jH@6*%cE@X?J^mgtJ?0kQdI5J)<$K-C37lwmzKheW8aFJ314J~yIJ{sX<f_vu=Y=3*=BSrv^YD;LY+g3|#oPVOfNCvbxN|FrT=jxgFVO`c0{iX5B_tp`GZ0tE_71BU5hnN&Qec);|*ol?;e1H}V^APiPf@!-Le6%R55m=NVp&<U@3nb_qLt&3!HS&(KyL;~d^Aw%N&5?w9}a>=+vi(>*r0t*ww!35Qx?>}|h&l*uw6BCjIM|nIR4Jh8y>$aAjU!#kN?yJU({}2XK$bmfwBkFiSsK*1}SSd5jvZeg`x<dZU<K4!rEj`H6Qp#0q>mfI|c-w@>21VHQ-3D1SV6#~GH81Vo9T_*!=2vi6_pv7L_C4{*x9B_Z%_Hn<eE|bwi6%BMyrxuL<#?+}_pAO_*uT$GC-iFa(*G_~AT>Q@nxMn&Z74ZQlVi_LC3Rp*u3;c$W<uN-C%e9iyUEj(fLYFVK^76=1(5`&aI&EFIYal!)cirpS56zR?Oh9{k{)ZWquyk)sudNdsL(rm!DnBFi(ut675}w%%C2K_Lyir}C5md;l)ZBUQmNXwzpmPP@~7AHP9ST-UY(E6aV1edMQ&H6#(1}`UPKC@2YtS~I!_?m*t#Wt?@75Mx5#d}WAv8z(ayc@!Ch&)+GYIAvIC0kU8+9eN(rNj-q2s$DL<8@sKFv4lj=|SSK0^GXAB+-v<+@Ti(@Cz&~EJum9aA3*9}G!wxcgRF*>`ur(C*qr@V$sx$R~3x395FT}X7{HMKF8VEv;&wBxh`97qiPJl2RZ#fjb9H6rQptDg6j?Q6OsPa*8b@4r>0w9}(9fS?#?MmSKBg%*M$Rwn{S*okzo4h|v)97VK=2oNSP6plcuCW$9e*6mXCd3>wel~UkWldq(HWo=jKOH;+*DTY<0&AWAUd6`;BO>eo{X`8<#*x6}U!R@Jf)SF%>#@O$EL!^?jO<Rrj{!ZJLL!ys#-)-0~&`Z*5$=QwZ^9>CPsNR@1-H7e?i6V-D#3S(%6cWA|GM|~{aybkHg1LYpF=W~kQA8A|JVX)4^jJ_Iw^2lH+}4OkC6G3IHY^f@OAHYP2n(x#EbK`MlwllbvCYNBS{sodB7x1`QjvoVkB_K)IOx3mC_T#Nt&qAQYE_4$QK;jSQD&rhbTPlh&b;ocsO#<A1p6I=tV_RDx&7aEaxd@82wDf03UVU=5TZ;4G8VWbASK8npA0mBAQ>`{D5_wsjQDEUh@xB(OKzY65|F?ng0O%Tz<`a%!-5JlJS3oj=m8E47poINkTx<h8_N<!Ya;@I#Og#5k40pW7a*%yI64(pqX-;GNKDRgMA4uC5ePs6#Y9Db2e$FHM1d1@<&RWVO{kV4Y-wFD)7<@*st4mn-fGe{-C(+AySuObo-;=G)l09{t-oKm%>UY0>i*VDf8y`V)JpqW)hn*r+q;ilhpoH2qFnR{3c2pDer*cn9J_xzr%WkNuJG{Pauw7Q(jF7I;LeTznS}sAu)w+tA9op1G^u-M$*tX;d-yIGpdl~h0m+P$>=@gtl=3SsLymJz|J&N2_IPjo-!j7H&=-P`Wx%eQ`o_8)L>v^_e5hHfx7=u`5J9Db7Dc2|sSe!#gi<}qy{amfDv8(WZcEI+eUz`(O`WE=iO%Xx1?X?&R#)|Yjvv%*;q(hBuc75$t5V5xNzc2@Ut?YNd_TjfL~JPv%i@+!;pC#OD);DpxKb6XiDK$06hHaO;c(_E*fKW(gB)@d&@#rLRh<BG6GR?QH8r6~E7Db@P5^N@9qC%_HX7=^&eRe`!7Sf&Swu-LdtrZnY;Ap&9`Az>_WyJK`dXQ;4Caw4IZ$%vD;LGq9O<nWiX^CVpiM=B<8(;WL~*}gY}MP|d$%9SU4^j4_nxml{eOS!n#K3+mstZDdi!>|@4p^@v9H1Z<}Jqd&=(r7?E~pno~3M4SvdI#1wM7#+Rc93vhUXQ_pkAza+>e0bq`K(_uFo4@R#c@$h_|@0;5KNplm0ullk%N+#5d%RMoe9A?Ln_jpDb>Ew)@88@k5U<VR$o02InD8n^s)o8W9RT-Mtci7ok-&W4zQ9xrhJGQIAu@U5fg-rBG&<`%K(2VWz9+e0jv+aQKI9$gQuXYi?NvdlWdGPkwU!u_|8ch|o)2YOqm57m|qaz3b!@w$cOZ5^P9)zM@~H>;cMk0LTdrE3_+k?wLo>=vOvjV}JY^S()tK>BHV>N!ZEIM)}QnJK)w-rnw#PTj2yc~_cDrk@~FpmTncrA(ApQuU8Qi4=z1JU!|6-|>X2c3+kPsxGXA_FJ~v0MG;DPyiSbkBS8HfIu41<0$BT09*f2k<E$w2)>|+8&~1-_SQTlMZ6LhnYT#e`{8l&80|JhutCDBDNl~kpc>$f$qv&zfbt2@EG8Q%sYT{0g=E4Y1tK-jx+s{yeIG(;!YNB0b<*em$y31Gu&behk@9(6Fy#Bp>h7fwQcZM6succ28c*oF<vzL`$O=+ZjCzF}BJ4`kNa{ACd~&dg9|R#LZuMesCLqEm8YJ;j*g`kPDWsd5^aW4NmTJu8M3fNwwA)C|oq1`Z7n8o1AB=8FmsQWTLW<0p>h(=kto!I^EDD^8i;v@@WwTze>`OQj&g=&d>nZ7%NN#m(9a^D5>X0nuUDqI62Gh;+eIxHRfoe3_31Jnt*B(f0v<pI8!;woFu@>~Q2lAKeE=p@r5>SlddoET(Tg)@fVqakNR&2xseHf1$4;9af$XgYBigC)XqU}McfBOzbr&_upvf+NbuOz7k_WfI8ID-KKfu0Ct4A&FEhHJ2@<<r9jO1k6S>O8Bw6pGEAOXC7#8|H0u(Z&Yg@v9Rg?Wu>WAvr(_XHr@#;)JD#U0W(L7=u7CKp>8`fnrmPN;>pj1iY7Zw5*HP;jjKAK1vkex3Hy?@2OU&oiAN-F!M&)At2q_KUf64VMZRI{21*=yFA!9-_$^{=JYUDXHrZ<a@W4AHVbj*f0yyT%z3S?0pPj?h+J-nC|zUpI#T%0c7Xd6Owh;yv1vWlic6s~$_=iv_%|ie+e8LERO3lBt?`i9Yc?Bm`%ZF>XZjt7vF(W`0w-)|aSk&)8#6`}a<Da1JpIIEazgZhuZ5Q6^Cd7a6`N#5ENTkJy#s>p!NcIy&F=p`{jd37El^GxhYf@1&(MT@J9Y^;)<*(r#hOj-!sH=Yf2C?vE4DtD2?c&Nz#cTY+rj_BTqfN^&Ig(|B~@8uKRE*YS#*WU26tAv_^Z>{Of&<12z&yKV^i!8iCQG=-rxoQNzFAlSzye{ffbBu(8;YtZroVcdD@zgoJB9xb1PG8`KX@@%RIgB8Huds{QD<3<ji)C`}?r2rG8#@q|(EQ1t#geZVA5E{6sVUqLdc?tm{xqWi67v0R~+KBW-O^RBYK8LsU;>VDB>c(Tbb?<sJtart)mZNg{x0$Rhr%l3lXWHCXW&KY;UMv?#I2DEQ}++&>n?><Dldaers08aN-uy+GkhQf~nFMqr99+#60Nhk3h}VzLV0@*5&vJwecWGK`0RG%b|AbC8?KOsabQ?L`MKY~kC0e(ehYl>A4VD}UZYeH%P)nZ0tACT$p^8WX#e+9=^^l*kgs1)s%5C<>JoI<#(HLuu?-GJn5nU=z$*1C%`Mvyh?22ovabb)zku2e^H0ISmQ@%9sp@&sb)lQ>qp;DtFjgWRb&cGWHeR`fzIq)~HlUg^j{<y93TtE_*BX0%%Sn#{K>+K)NnnI=BHTWeCzy^#Xu18up91@}))sUpwOM)SJ*zp5@Fqc-X<0@=cqg@@t#DVEM<v@huw~+uXS7sZba72rKO4r-@ni3T5*x{ust8mUTYZb|zJyfJ?Ge;(>!10^sBXIt8Zz2<fvF_r@}JW*GplQI#huh_}GnNED)u+EU!@G)NX_+MIrfWW<SrN=7N2wY0|o`5b+JwN7NhfhdZtB3%deB~~>rh9Dk0y9?CBd;F5bK*wPyri5O)hSf|#+l|p?K~{dLb|1Wr9MtX}DZ;lqj-jv?_(u-f^#L>yrDAG{Yoazvtg9w&wBgUWp;^z3%YfBoOzuj;f7rU}M9lPeq)%BS(OyLU-Cn?hEeNsFWlr$sBH)I+*CDT&m{KkRzFbW8#R3sexCWqLuf_fBcg-knmhhM6yp|S}Ff)N<G)>X+Uv1J~b2uao{_qU=^&-!b^p}uCmouVNFR12{J(5o3GNEl7Xa*O$KuUsCJ%Upd&FM?^FahxHT}YbbUipmhTJ%MfS>aW%sb~(Eb*l<Y7#{o!bK8y78X7AX>Qjl50A<*}Q8CEPYJHhpibJMSEOrgz-+LBZXs;#?qojx-@S-{Q*QUoYbkc4!B7$V>2)UlBkNGIqu!Cj{!P|m(Vq48N0?+JU%ETES0NfD#Hs4x{))hD{{lV~t-0kYAh|6UaZ*r37!@WtYa#<vc9xDfUz1^GMNXI+#<nvtIDCu2qUG6S+p9O^iVZ@6r5BIqR-j-{S!P~Hx8QpeWU|5e^;3PXT#TMwE{GViL*Jep!PDHy5a2#)=XocaS>-FR9ZoVBi<2aDpc)MMacOw-@qwzMbjEvDs-nOT0j_gDHHecADK7-GA3nxwpO%Pkxywi!*WwBf(!Cl+J)}Ptbv|yKns4j#2eFV9zU+Sl-6DcQ;XFp$_lWUsOK525c+A}#7>vis8d=ST6yZ)s6t-N!2;tLppZAOnHrRk{0iD>C^vZJY4Mq5<c<w^<N?O3>%XWj(MSkV93o_3~hT8}j}I9xMutTP3m@-iN#4~X4~2)Kh0?ZB49=9()NhG56Ado&6Xjd(HWMdNomPD9EbZM%JgB$XC+JWCUg`i_;$w3=b-GRu@e)K0X<sD+TKak5}(6JpsC=InsSD}^+Yn;7_=Ii)Bg^UKm-=7V?)R&pp->W5huKxT@s*%;S3(96c);YC$l?6N%}{LZYEI-Nj`+tV6H34K1q_Gy#kouw{*14BH*Uql_QZRpLmmm|!+fs3~1#FY}E35YW(0zAYG6uBnaSCnNTob#`=`UEAc*EFps&1za}`Ik^^mX`2jJQT7b%uYkt8A1Mo2lldIygRP?M((jQorsC<C?lKut9f)9qi>W*OxZ!D?Cr-=6!x(WPYw_xS-c&hAg~&kEOTOoCWi&!VZXUSNc54pq08m}v4+4X%XQ~w1S&kHpot4It;Eq(n3v=%gs(y;!>-~u3zx;tR-aC5h8ebHy5N=n82W#mW8hGLD4IQsPPQrIKP?sQs;lF;)k;h$A_yBo#bs_gMW;578dBfag^v1t&9zc?xs}A9<j<xTIIaAZwXhq`62fMReZkLErSBRP9yBKA^HX`KX0E+k*L|%oFo!iRbM_GV|BJg4n~k+jmIb8zWu<=4&5!D8hytK61~WC~;340ku`Irz)t&yK*;P1}#oOCjWgkp+eFIw{08vtEYfz%meIZ(tv9VJ>kXHI|?99E^6g^=hiTV0AOn0<am<iA?_0eV!gJ>t+59#h&|FUH?LxZ$n>l(BNg?_CCDsFK8u%F?6Vm|i3)Z^!15O8=P-v1}Ss?B*z%>_hr94yS8nqR(ps7ukncOJd9!=klr$X(<86qPe=xF3YM7YR^IxevVu0Jw}!`qDZm8zAodeSQU1I50XS7Fkb-O<V5iYF*Jt(X?rTu*xQ)DETKNy;Vv<?U~<Oioa$|Um)7yB7(<z9uC_)1ma+xJGA$vFA0q!tGB;mxzFpOD#H_X(hTtWim+0PH~<U??W2lD@=^2jILq{xf(T&i_D1VxPldu#<tZKzKt_<0^2T$`1s};nA3~J<rgl8hX8=_=2@hMC-|P;6iK%MogkVT+rT}h*ETE=&!-`pmMZ&;~#9lw%8DvKdxKOTG3pNNkZiZ}sbTI5A+Uj74*7X}Cvy7(k=H5$fq*8BTz;l;O>cNvn)_Z{eLcnLEXaJ!co*fKm=+>*u%iv}|k|`B%*k@Z<YF0%<i&<I%{a7;nTCQD$OBmNS#QG*`o`Vq+6Vj`^M}P%N9QqU^TX!4a-P`tqz-wF108k?}VsC!|tIQf(c-(ftO=mBcvR4%Pw^(SOJ<Zn(L*4KgVbihvT?9t!8e_GM0cMQ<_N~XYb|CxLe)>#%+7<E3oXoHKsB2UN10$tB!Q^kZ*Hv=`1+9|P15|nSPu-0%!x?|kxn(_+^laLvv;Gccj{UC?01vV39Y3@%b(en1hfMCH{Y&L>R{mtl@z{zJEE?y}Qa2l~qKtiQ@ZGKix3uT>ws({$^?$`u*Zszyv86qyVvY>21w*;5|0~|Yds^DmCd9LzayefP$^3-gGXyVpk_)a0+{n9^FfpWQ1i~*EKs|sGz=17Q=IkkeFaHpg0Ovc29wx4JFpY>U&#FtEx+5FuLa;mmB+=0h+>(#X(MGMMP5w243)=qIpJMhKsv=;~irvVZtVk3Pp$u!F!QU0QBh)2LY*Kz8T)B^<rQ9Ai%HaaMLTj~C2ry=SQ=HihmAsJ^xwx97*-9i{v@0CUen}aM8;4mpeBUyb&}>CnX6Trj(9Dn@v-ML!lwWDzHz`xoij3g2nRs=r&oYNQMP@;0Qo6KA4wgOvA}nj@nRtHBvx*|eY8>Yre)DdR(~OsSZ_oyGpFmO{<xT=ixWn<C0b@n<9aL9Q`6D!*__($UMw1;+(#W`K@)}h@^K!AMa$Y08$hqH$59k5S&f0L;Cb$rZ^H6GFe$F>660AsbBtLqVB-P7^ASZA`c^n_XFY3CB<_H5Lpb(e8@51Uw8lQMg^KcO(jn@@F+uCQP?w4^NhHMlOz;?4@jF*F_gY)9K!;1it6W)A#entAqudg)$Z+}hYa@Ts{pwODAhz}-wpu_it{f9;2)^JD+;}45nAb?f+`81&RGO!FzPuP2HFGrH%%V}T$W^S*^`BKy}b_g~i_y5IJ2sdk2_D2v)XY*6uxm-fNHG06-pLcz`cIIBnmyifEkZ?pJq)rIO1ZnEJfMp_1Ebc}bi-D;=g4#Q5n1t`+kM+M{BpGH>9ViL53Y|Mx`I^Y10^DISUc9c|K3E$QLDV^&M3#JVY-FViojbJUH2xBC9|_lU?^9&zy#)g^c7zW(s_ZcLm~%XC@-&cZ>U>;dy~KAj9&dj0+Ne>@8dQ~+k;+)5;b!v>k=41tWI9tx4=Riien}qe=;Jj<>Nlu*xt!l>zCovy_i!>j?Of4&e(wx~x^Kw%xR5C-8mKB<<Drj4ffavvYqVUdJr#ZwXqi5_<KnTQCozNk0p>2E9wT*k0M-Kf8|Lx^5PwQdAPw98ML!F|YioJPRB|~4i0lg>m~DW)fCY{#O!3a}Rab`Was6-pEPCm7$ap|}f%!GLOyc-`T~H)G_7coeWQW_$rW+=4hjIHm|Fa5*$wYJ(@#RzKxrkma;l*KQ`eLTuAbp4j^N}r4Sp-QSkYHxO;NbCmdK7ik&tg<=3OOIl-z$@=lGQUfIT#4Fs+2#|r>EIx)<2b}1kdSt3+=MPZc!0ScP<CS;<HY32J*a<3>`S$UCfvT6(aAJWh?r+@3F;u7B4vzup^8pWw>$<dZw<|ax;GC?RWFRF1RNGl!4VvyR+M}fTzmZ{BY2R&+x$bXvE#JcmdUBy6A-^opG#6@389Wu2S_npX=a6xx$W5aRzozyH)zmTo)|U`*2MCzvU5ngxB*~8c<ZUW3lL`S8Of8eOzq!cQvYZHM*VhSD95J-k+o&Gy=p1o?esoV~(q;&%G;dao@Fs0kb*K%SkgtHHBy!+Kq@!Kju=DlO{_9(p?(1e+A2EfYahB2OsO=1eTX;p<Hdb3|9k~o9jv?$Im-E?u?mOT<-&E1RjT)5?lNtI+J~{dpLT3rX4k_4UhvQbfCao!dxEBr!ah-iCPmLDC7JXB?HB0X<vN>GuD)FVgToB&u>Dh+<MCc^^+z(k#K=FZHy9`(J|lV?aCl6SB*5)(H1)iU%*E>Ad|Y~FTkP@w!=nXLk%Hp@<u!wt;ky%I0U$Z|6MD7vLMQBW8{xpImaC&`sJDsIdXgX^aVktMQVULUQ4K#peO|!Qb45PR$lal{AYfvj0D-e^-!7MFPP{T9z6Jha}B?-=>D>ItJ<7wP1P=4wRYw5ZJQOmXw=_UzTKo6><F{+rRC2PQ~<%2y3ZO<$kL4$9&64@+U#Mgs%%8td4^lFgqpu{dujLQV&G)V^9J+lVxFfatB3L`$`%Bt3Ae<V?|nu=fc99_oZkX@WTuMLM=#ZB+c*Fe(B5sUwNWxD+N!tA4_7$_%X^oS^%-UxEuw!!+&hxo%Yp`mO`#SxRDGqp2|MCbvh&63*hk3I&DFY7QmH;vIO`6{e=q|~J>n^7&IK8ck%QLMr*f_`c&c>dXb}Y*m(q|u==4x9r;7{T*X{Of7Tl17Y{~;n;)=@+hLUNo&-f9v)P#ZToY@|%z%Y!lElBBq14PB(Ni})6#l}51Z<c%n*-f0_RY>G)w=)zFwp{(fD;S2F=yt_++Ys_(Z4AVH;>%rEeBm37Q*m|7NWQ$^v=>gWIY{T98zIBV6(5=4NVQx`5L!57)QJHUz#FGI`4wW@R?MrMlU74?T3IGRg|d<~Gb<rugbD)$VX}<SQN)UL?2&BTrp(nG8x&DdDszuwIii~w1X_K|9Hq{AC~ah2r2}i9Nsr{Tg0R?!TQ9&e4)dl4GtG_CAf2Bo5#@T;p2QRfFR`_yZI|uk<#=K{n;+4uhzZ?=)nHa?5Duusw>v45(4P0vN3@CdjM}nrIke#5O~L1EYiQ<>1X6#-!5F9*G8><gCz5`w1x=siG!qKxM04Yr{g8IK-AMy{o9w>TiOh;vq52{1r<oLg6#3MkvIi6wNwD;ynIa+veBzsc_N*bx=gX@_U{3$)!PC7%|L+?X&&-H5Su!Wjm`#gyy1`<;uHY>>4U_fm;@FJ7Qo8+J650j3lLQKa#h;~4Ml@d+qYI+*>g4l*m)7izy@wRaeXS06bV$u48<Orhqyy*1bx5~@a3yM_zYavFzv$3$h;$%IQ8`ue!yTRs5~X@0xr~Yep*9~^ODNHLUOYaKt`Cin$K+!|);O#Z5-*!{R4GWYLpmKS!Gy=xG^@2R-Rn;tU(g!5p@nq$5Q@aah0s06dPI5RUS1hXEgDW@9xNJAEVBkR6Fl*$<*A=wI+@-I*3?W-!5RsVYb1uFmc1jW1<Xir!=vspL?5!C+MzjZyeP)FxuQ*(ZHKgV{+{+5AHRlhOtn^Yz5BCIo`PC~0JzOA^ma;?+z6JK<A@Dd0W3jZp{=HYv7uL2Wz>t~S?mrC@2u*RUu|`fOn1_ik}JA3EW}g>d9;t5ICNSLJcvsG_}u5JiAG2#ElMEaG!%8TDT0^Oz$oY<MO0labbZqQqfO@~sd>pL8*{QW){W|gNxc)YJBTLJ6zOLfZ63<tT}|Ypm??#)z<A#@0E5)F_g-vsNO!b1su<pwZ1P?7q>Xv=fx(bv37m#$CeU*wB^96Lx&Pr28iUc!S$JqQI>kplF|o#SWuQu6-la4AcYY`ykEwfREv$3JU1-pwa6s*&WuSYVFu91D8SJpwpa4&Tmfm>r@^$oa?%b&`#y}tP?pIh$4@eLmanAO_>K1Lf92CD6E!>ZL;2K{7#R?vkb52;7n)<F>k{X>G5FmgaEL0%WLa}xZh+?ZsRumxqsy<Fu?Jwpmjtm6#i)Y`L-lDTY(E~0XXGt`LtmAL!d>?vsx02o^jumAPL!+o9cj(phUIGl!E1n@tuLcr(X)CeVv15sy0WldmDcVs93t}@1qDpLC{IVL3CcH&v`ZmhspXV_f?ip(VYgUCBi)uL(I^*R&^WDJk;iDi;W}}}JQ;o-Y(GZavYkd7u_X1->q)=<R3fn+BL%iSu3iG`@i0Q0!YsE-!9=awYS1lYcGl`oWwa$|B;O#}V01l?jy~Kqc=G>uqoQ)y3vXzJhU8IEgbBFcbapVScIzUM+2?eu*LBG3*k8(WdA6g|59jNq*!<==XN+Ni;kp;bT`afcWk9pPI-7ERV@9lJvp;Tt~Yg#tkNcQJ3l-97xu2tP)h<{NCFWCx%#;(qXr0XP`&VrjqJt8s_1m6Q#k>S|c&lqAR+Nz}tl`sbXfjfxl<e;h)4&ydeHp30GTA!c2fs5a=zmGdEi(G&2xfG(}ub58d{Oq?@V64{D$|e6#Xewvb!;AG_a*D{>ma#j*C!@ae#$_BZW0>fMQHg*fajticno4Md%C*{QmD+t^88jq66Hr@VOjbQ7(!6&QqUbEG4KM`5gO{P<&2|+|n_7ltqXasQc@KCCP9|;92L@5CkWit<t(*<gD@2Xtv1&%R?>7B`>8b+V1Q1%If%B8b43q1b;44M8@FJ<>rpUbb0{izC$B6kYQAtg4c=CvXyvyL4*0ysI2-CZ4XDtFK4OxB<RKu_LbJd8OyfhmDE(Eqy`({z0lTk26MZjF@dF-v4fxcj3)<r!*s53y}ZeH=G23IxOLe|(hWyxj*K>zx$1w|`t7x5$z^Zp+t<C1d-np+vgkk!hkKuBL&U%}2?zU7M(;`AcTqzk<E7lijC!?I;zcvr1Xa3$ISmc*z5edJLn=y3H;!QMiTtdtW7y`8iWlha4r@S@)y3LNrc-0?zjO64a-L4420`d}v<p-SUQ<j)U%EjF*7d|U_fF!m91$0*6jM>&`{0QBTNC$6wjrXq*~h8<0M%7Ibd0cY)|L~<(@h=i*G$SMr`=a_d$c%i^=o0FL(25~r9Md@#Y?<}aDsBn@rcway~pw}QevFC{==WR|%$q1Q9_iuK`LQx0_DJ%+N1vnjuf+aWd__RiBQbMIYt81{Xo^lt@s%bZpQ*c}Y?)tVSXj*r*hT%esl94!up~2W{K3rP|R&5Y^9{1x#?sYovWO=h21V>EgJJ!2|OnNgmzOg+{*-&Skaw${*rt?l%IuoXN4ljpH3;yhX5brwIGIbkA+bC59CTig?#PwAL!l?isS|t0DmHBSv!cG*{x{Br(>h+JSl#{VeZ<X8T!9^!td;)KXuxEgK;LJpUM57T&{#1^w$TUWkp%h%0hpCia!W?+n`!=zi#W;0!R8?VUNR9{=^JvXisIZdB?`l~s0;OSy`V@jD;}h$myc2($xYd$@;R7@cg4__-W$a2KmdH*V7?S_bhlCyl^|2b{i6Pq#lnkFf07!6#SNKM0&L0Ek7Rq{eedr_^S4A9FzQCL70l7Nd27s4l02L=dSA4<hKT~1qweMu8L*D(UG_2WXnCUX@iQ~wxDyqt~UjT?dO&e9EBx;+DE{hfnaVba!iTZ~029}zIcp}opkx%XbPB~aVw9QkatJfLHnw-#KR0tB6F<nT22xv2$oHrnV#BPCe<q+YM0iK)tR9k<dx7%HP;PSs>`#TJ9J|6lGej}y>q*|i_I8ME%oKn>tTd;r2N(ud$u#E0Llk5$KCq>_@rsgCxPLRINK^Y#Dw?icb;qORuO@+hA(9T+PPzY*Ec4-4YxeNI_yragOL}!x}EE#Cltw?IM>1Z@|+3Se_s)H+(wVEo3;`s-|9+tk-Szgbd`95urR`I9pns8yNF@M(_eQ(j4OEr4unMPSEB<nnVUY8-QLxwI<brc&sGJbq**3y<zdk8f;s3uWF{(d1mGzg6+z`gQ**~uct=|(~%Kyj^oNAu4-kcu>=l@c{r%HU>XPaxTr%6gThX;VkzTRBpv9gvx!2lk8YE5zG7UiUhJV4P^wi!-k9!j*wchiJS&##n38b<+>rCa1i38-X$d)3U{*>a@QIM(BMVAdcQOF1=4srxS7AUSjtMO3O_G)wt#rqZJ{`o0R0@6r!%s@T)_X%5+TSZcMcp0tW$+oKku`CS?7<Q@823NLh)!l9*^ldM@2=pt8+zh{(&VW*}x>{_H1F@0?^ZM4ckZD;2R>U?q+M4p1XpmHaV;hikSv9E1>}M0?DS?>Rua(I_}qmtN|i)92~rV@Tbg=l;cZe({w_s*^M6HTxC2*`*a!v)y$|)`-Y#7ScFjK)jqcEm@YFoa|8;8NTFn782RZk=L`FN#Fc#n!BuNm<l@qxiu6DndQ+3B9aD2Rsp-*IM5cO#-PClrV(n2ec}BM62^7dkDOJJZUIQ=AG5^h@4YzFA(0y(?z*Z52>vUKHUmU8!~n5*{t`X<Buq;!n3ZM9TrvZY&&;{6v|P4$h=s?(QES#43aQJ}X=*DO#E%I#j?kM8pm~!v1H;i`YS5(SmiYFB6SA_<`7;-Hi$d-pP~xcb7F9FJ5PXYpG3q|we{q}BI6!~>4gLhX4md=u#QKEd%ur)pM<X=tXxz{pjq<^x(Wpc;tbW?a+q{ZUrL8#3cf~%^rYmjm(%paot3|t_ltrD}{BP`DBT@l7^`Cd5^gzbXR%obb6>82x68}clc<WrNOE)s*4GSE}B28xAY<atsA+KgIFZRt+>K5GK`wei7GD~^KHa&IR_kLa?Mbhpl-C>wozHw(->iWT5X??x%Q||pa*F}+#CxCLcxkQ7tH^_O2Udwms%owKP5i<TFTyF?3oLjbB+qsT@8={D{G*1GM&;E=8LNX3CF6>1M+RePN6fA*3&aX|iX-gZ<8-B_xg=TaBC5J6YXaJBeIlD#m3jQsTm2P&SvN_d&FwxuDQ4Ok!#-6oigQCY6RjWL^P#}j1kuO!wCZX+$(He}9JZ%QJPXeniiUMt0*&VuHwb*#bS!GI7BOne<lioQt3L)-VEA=OTh<9}cKD%5T+%!p4Zo0~D`9&TBsZrL@CGX0}@eoF%%aG%Y`x-Gj!pZdy%_$ghcE|HxHC2XrKy`>#C)$+A&*<}&DmTY&<&$-#gheMDl%C4@&}V0=zs@7*`rTDQss`H!;GuU?@G7P2s*@S^cFpMes3LS)Cew}#PQn^x(&2<dDky=|S`U-0_f)JEpId{mx;?NMYOB0fjH{LeRr>vPr~GJ3yJHVv?R2>`CsMV7+x@9FGH80H+TC3$Ni{%^W$7Ek>v5MpNYBXX)X2&$N$yPzw`cZg4okKbV1!cQifS;JB^6s(O@-dlG5}m%mrf<kW;@cGH2NBO=?jM3MbmWkIA4hdz*P%@76Ws_>1Tm2)fTNnTg;rrR8TJB(;BJI6`SjgF7(Zaf{?(F2*ehT&uzhvo^y~0J^0Nlma7q6CioEY4hAu2C=xnDvl_tNK_;e^)1i$ToB;#x%z;*5b%pY4B@nulUAQotxCn&pYx6pDl}^SXpu9)T%v~+l0|KewynH@}j3%fW#k#`s=Mp0SIB2|Q&oh)c09%wIs-4oJN3g$f-~b6#ld=IcS)KF5Y`LTDh({#mGWfgj6HA0V!7#VwzX2_6lpMaW-eicg+}A$vtcgv}i>#t&V0~~BM!8dxKhKM#bsM>#z_?Ud<{l7eSW<#ShKn$Al`_>Cl%|L0{Ve-1VMF$`eJAWIp;!a1cs9SYp6z^i$wXzNAYwDBIkmy$+|g*sjK0?2uRj?Mh6{kpY$wIHkaa;RUTVZeM_26R(*iZ=<UFR-lR}zN_l)_dV}eNGnmJ6D_Lk^LYu?nJ7Rmp8XlSBQcvnHyhEIa1`PRxCIDd_$F;q?!kIZFiRKzs)O^yz7d6s-psx?Ui;ajl>I6TX*j7ApT_^Fu@qbbM5xP8NDU}oZ#<D)Wg-hLojr7^M_XxFWty<oo#pz(51%Q(!Y79|>3TH?PC=mbx}e<nqJqP?4?h!f<C*AtSmRk$B8^rC$yP66ga>Lldbd2GKA_aF_0!uB?lgfFdw8K|<XQSA6!X^ghd*2;X_202;T7L0r$X<g9dK$q7ImMK1_tl#_b1N0f>-6M~;-JRwd741QYdLTc`5#)GzN~Xni6GQx!V$h_GdD~Nx+n{>3d3@CPw8q8_L%O(eofUI;!^s|&*^S=)XZ%gL>C2{YoC`z-HX^Ztp2CdVx;mt*jC!y%S2K}rZU`coH)KJI-(vJ4Y+|U+`^x<9`hw@XRqT28U8MEL;^2a3=+ygW-%+{}H^2K&^9=VgQ!Vh?<%N|z()jXRb5#>#DRshAF3N7!R?>s&|JIGxc~3Zi0&9bNss!Vws@qg-IN19kR-KKxE3}1!v6D{d1?e$G!Wiot=NJD#_EWN|<cQr5htMA&8Q3}w!xjxe$+;K+mAC6k#Iy~9W59)b!pk+XroV?r!|}<$SM7s2GBA;S_&^!Z(v!pA#={denccdKn&0PvGfVc06)YRQS(Gu>hc|c^RsC4V7I7t)-8Ekfwt+%w?%2xfJ+dLEWOPPKRU#O6ziK_*?_;T)Uw)ozCDk{K<pc`Iy)w{9lnER^MjZ44NENxU{uvXg732zf3~sr*cWy90+rUwi+Me=Z?`OQ4p{tQ(GgpiNBwLuRhW;BIVn6$aXGmR*5rK!NLTChgM7OoTTWvc+Z@2AJwr!9jkAVi*{~h+r5fr^J%c}-VFfdK5Ep;ZSGWRq+3~#hM8Xm>Ow+tVpAtf6IDJr-q!0T)+P#W{GdqX2x1Hp6|7+_K7^S5fPXq_X6xBop{P8F$CE7ZyB=KZ?hpUf9fQ}h_)<ED8|=HH-IUk6{p&EB%9(U@y5Sp(b;a=r1!WbKwS687*~9tI*`UKztAX><!1$nLo#sCI~6;4U8W(0Ny+p^E>;^A~$n2GDH$+}W8axV)^ymln|;g{Hf!QUJopZ`3x{-mJRdfDMx@;xX|fD`Gsfk1*XujX?_^eh?WDTO2hJ?vD;bQwSC1RILWN_`3;3oJbc>(Uz2rEIU_(Iz%uX%emm^iAZFPlqG6*Hb_wvOA*p7r7UcW*TU(ZKO%e-JEEhX6H`X85<mmlV}gbS8H$D|Ao#nBmAA&hG{L0_mK$pxZLOvgD)PP=ITSGBZanOK7Ym}c)oT9M(1wVEawKSqQ-!a+lu2|Gm!IW3F+K}r@)Q;e1ta(wXfQ5}4OXXK-tnRVJjFG5JK>97_<yBe<1@u~U@8RaWC;^dy+v^oJV<3M?U@Bd=BKzi_~^qiW7I@JJ&NusP8_!)A>tTRKeK?_xH#A})F1E|rya^6NrH2eBD?i1NZXtoWJoMcwJw|o6W0WnUbrT?;T_0=HilK_mdsM(<QCHq#EMDKpwp9no7xWtxtQ>(SbGs~-4`UpU)bA9l^cMhQ#>IID?*SOWp>Tb62cIf2|>ZJs%NKe4+>H_@1mB;fMj&mQc2SVp2;A3aR;s=u9!o6fD8zUR_1;RT@1sUS?zibE71&0H`ymXM)n9YwZgndd(ZYG?hrbc8@as3XCCXY|FwK?eA671M=Im$f1}TO9#C)QfTKIvoLK@|d2eHD`Svd739GzuOpenCTH#J7HgM&o)yXG<T1?iupEGKA#q?q5If8~_$RZEh6bDgaAMuN+$Mvy_@WnAT$LD+oPAb!B12PbY>qzFCt$^;q7&4R|XMjWdDp&EU$tB63w9GC}ZV<4mI2}UgVbUe=EPn2vM3TSQa8mRPLdOXge0CJ0_KxUSwCriFh9!*QE}=Y4B=K5S^w3`8B{2g|7mCY$03(D%*={v}cfmD&@r>V_$UMmUr+H`QW&T68{ZT<DvrH~TjvI0=l^6zt*ZZ(-FER&7cO#9_DyBi*=0}>~tlF2xKZ9i&O2N+>L}gz9#*;#6{$|K`%`GsM`Lo<Nd=L9n=d~p;a{n}}*t4iTx$boemU&N--_l0L?rOM0`(^RxoZvuxOI-<8qX(Jbsa?7*M$T_wP=7aortub2hy}%~1EZ0V-3U~4Z8c+rOE;K}@Ef{^ddZSz;=zyNW=+>q3tlkaqei=`nhakZcic;zUR2Uu>=!fVt#w~|A=QeYtaoz&ty8~FQ-A;>loM6~B*WUe2@ae-Z(MUVTn1b)48hI73i^TufWba9D#$hW@m4{C*nO2KA41h}csnuR`3U)6jA%AbKon+~kGkt9iG10}x24+J%GM%0d3oM};u$gbluKKD?V-kePeJ@r3@Zjdmpu^>a^r_<>l|&?AGe2mBx|%qJQU}>#$kgOQc4-S)fjfu;%7BE1R9%z-m72N)2NO~?w0W_cms7Rr<{L+#%w?})>eS~5>W*{E~XOC1ec4%xBj(5n{Gy?5t|~A-72ToDNZm^{mxpCVAD3?UJ#A)cMl6(aGi`iTJfL%`SQ2Y4hlhM%^x2$ZqVx-iDh<5z(TlQtO-Y$LBvltnL1;AV0523eMzQu88SH)dMHCO84$#%+brN;GKs++fyfp(HG2Y42_AxG|Af}Mw-GOYT(j_86<(_=rcDsKJ}vmgj3I2+PHgw?m3U=eij85x`<D0Pt0*_11_=G3Dgh5sHxozyBvF!Q^=yUKF!Y3_-*q`M*nrnj2Oi|JY_M=MQ0P>0#eUwwTj~n-nfG;Sn{!q7$})<c{D}1SRsO{om7?Lr09t>QaxuFW@a<R;>(Q1h5jXgcom-F5ZuhyrKJ&rEDv+VZ^_I0hN%t$L#}C$5r1E483{yzrW&*78A3h{=*~vOXQ_1l#I6cMZO&wUHVUwZ+xhkXRJYmna?pudM!50x?{@jf2l&f*yda$+>p-aMs!63qdwB%jaJX}SSW&~XDs0a!i3sIG+rAdQPAb^wX$WHz2lhPs4NK`fY-YZlE@i?A~k~O`tHEg}U%I4rHKb;x;r3Ca7`RfJ?U~#I(NA}1YZ13cm2-NwE{HaZsjNa4xFF?N^67ick{7Ng(WBIK>0N4cOkpcp>5!%m9sMIUy(@3v6agKs}Ln|F4ei*rj04Fry?o`L>^28Ph?y=z@;Xlb{8-ji1_VB|7s#pg5dd~GD4KIE`@Rl>H*`Il7fKxQk)%29MTD4gjs*goh5_-r@i$y_0cFo?4EI#g7^iN#?k;B!K_`zMftEUwCUt(gPdCu$P>?A)&zqFBHDvMJ-_FB+vIQ2uG)v=tKr@Nz{qma|Q>V;(+3{3X13Irl*P-q{fQYaKSdJ@1a`Uj5wBcyi&MtP1Y&(ATQ{2r#<2))6^#};I5+_?nx&jQJa^U!MuTn<dDy~)e!VSbEl4_sgvtjSM_fW@t7w}AjP82<)DfgDYH##&tfz*1S6FnYE$L@Ud;7b3WAW?o*r(os{tm3Gj}n13nMB;Z9=n!hT*8}Y)}h-wPXwer%vR3QQ*dpJu0eO-Csxdp9J;o|xdE~7IQwigEz{~ckU7+hk#EP#~P2Y@L1-U>U@!i+P+ke&{XQj=r)$S2+w-G(?ww;LHQLrPwOgN7|A+I{dzL8Y=nh<4y%8AizWbiK82+1EPEKrDN-c6qJ^-Q~285C3zg^HVcHTN>@8zCNOuIunJD<V~1quqqx2rVH4QNiR?sC-h9+Tx_S9-9{yrFUuPpjYWQ=)I6*>1R}9gjd9i=m*NS8{v8U{I+&Z|R~MAfy=N@833N~GZS7PSr=Go3WOj?Lx_=O*ra2K~V@;v|OTcPm4}ch3o({R6w^i#rqT|QUnik(c3a@A;w%XuQ4pPjP8K#z5iAP3{*kX*RF=C4ri88<4_ZKgNGdjDx>)X>fYc8=WwdO~!J@^foa=}%>)8jV2-2nV8pDcdkllUp)h^{xdZJnuHz?T}+(*!fE=Tyg$46c~+wV0YX1{6s^`dfDam2K^Ux@s9B_6IWoF>2TGP>~)rwv$V>QB4`xQQS5uF6t2a(E)sS;i5ybL(2%BwXr2zlhQOA#-CrGk~9v>U~i8FU$-4$dF*un<}e`BK=2I<WJn-GAl+w-nf%htaNpvU1lu}vEl<WO$`!kc^r*Ug`XkY!S=XJ)jUtnMP!f`7NNlxa5fYtA5)46k$|;CzW%9$)J9VeajZ*ZN+YCX-+I-9xCML7^o%Tp_)K5!cOs5r3Bx))pBNC!_6a&7>#J3-3`4$mNJ~Vy#=qiN)ZaENQ8yH!N%$wBKYO1Xwm!uGD)N<`JEz8b}Y51|~wNO?6;%-!}E51VnF?b)hEUIK4PHjK~=_Ax^HifMjdy?KLG*MA~iih;+ORjN$4{n~J!uJBu$=GSY4zf`!KE#*@n(=U{m4^e?yCGWk)55v`D)P+7pq_OWBO>hr81;GzkjH5wZcZkf)dcg>#FW4$<3_x7>gi3AOSHaO%TX&$n#1IhBs#wr1LF3eg`dGQgo+<9Wa9XpU4Nxrv!v?mwV0$0dDF_l8>@osv*4*od+jMw$q4QRo-@W|v_-A5bJTdk6-2YQmmG#_D)5l^#Ehd&#y2CS0u(1-FWkK?6ZYErp+Iafa{xEKCM_jCGx-L<%&i*t_Mt$C2@MWWRz$n3)LxOKeogU{Q0~oQhQO)JdPYnad5er7Dh`z7eK~wyCSPLG9t4=KC_<yL!og5=upu};d+}PZVL`pATzg$;tZ770stACU%U9b&XOoki^S_PuZgAbMB&k<ju!mLmB1Z<L9H2-#{5iUhZ^}8_xi*JOX%d-j+~3Ytb|MGJk~ki|l)IroApp}`Mjp^T19f1a`J_yFK8#&X7*G@`0p;mVNyj=Ll+Xs7uOXwJlK*CrTYk7$(iUQya&S+Gh>J%q^)VxyjIixr6k1;kx>wX(sVtNW5UaB)_2O5#7lwFG!DaCM+jHQC&9<Q`E2ZNXmHmE*$iFbddiqbz!NbNIq^On`_%g%j7(4u~QkEYhvH&CD0f{Mj8!xT%iFQb5lXb<A<C#b`l>l&V&fy79V33q}lPQBxszUYeMjz}bSY%R}@;X9`cwL<aNm0X@`=eaxdonAeV(~fm2#Wsdv*Ie54O4aS@nQuQLGGViqD+0>tG21A2->O~?kOx(%s!uC2fZ!9c6@dr!6SfJysOK4@x~_mv)2?&!QiVMfzBIvTvcwZJ5&iD5&-&UGra_K7t%L_US@M=+6jH2;8Yq*8p@1rLWvSPiPCG#?{VgH7(p*2xKQH#8cG-NC?{lZ*ShPUd?I*Ed~2-qPafw-^c`e~{lorbdeEfdss7~MFaYWeC9r^Rs!lT^S~=Zofv6XqBk+f!%dZrh(`s>yNo{@cr#jPX2WSSA!6APnNfiLNa`a)66jg{YJaHce(M=5mkK-q6dyU;M;438h*|iJXib0RBu5A?%Xf8z!NaQjd^%t*CS;d!9W<%S9Pn!#QwzAT@o4_y7J(4tJ1<b@Eb#Ea~zQVddJGO<Lgsh*xfmSjU<&iWTd9DTtx02w2NNj6TOV)>*p8?VZ?vKSB*dJC;MfP)(ls}RqQk28ezJ?;qX7#p>_G*`_@n4b6qX+X<{ay+lY_SsdHC*WZsKDAjdldU7SF%RhdS9(FjdQ=siN=2GiYs<QFG`a*sU{?0$tppyoB+vMF|DUT%WKObXlsm?H^RC?!JJT*@<#e4J$@rpFMerE6PB20^EUH3STPC3gm#lWDivm*d<HZ-|9IZ-+U~{CZ+YH`C8U>=%VqC6yC(O*Vxje{dqO0yP>ygj`qXgOBPY~2h~)^mn5e>&P4l6iWU_0m=Kl;swl)v22u#X?pQ}7MY|T&sc*P+br2ntawi`Dg6PWt}4`m%NQD0i~YKVDC<$%LAjxs;%aL#3y=;rvW)V@uGI-F$ep3O5YVoI+k@BWa*k7TajgwIicdpfR29;3jf7<{}mWs?fo>1If=RL&c{LN<x&8@tVQU8iX+rE}I}?Q|B`$Yx@a3*HW0HKNoqTa8Wj0#Y7Lb6qY5t_J2v{eiu_p7)zSly=x+sCmiGF|a3k2JV2maYE*cIISh<me?5sOxkuS!#W!UM^}=ZgcZ|LP}jRqd&?*42crz^YfWueJHc~Lc9v3lg;i}!e)?xLrkv4CrqPaI@-g8D5Ty9fT&I$dIlfBm(X<YpS3{b$o-?Ft?3WJnl+zJcky~vxAaX_sfZgzv^7hN~w7`smK5}|x9=Br)_@*o?-zlAekoMCo%tf4HqYT4QYbp{gxlEFPASpbw5Ow5e6FTv|j4R}d53zhwCKUde-(p!cis5^=7sY_!Kez$Gi<k@in#0gMG~kds;^%chWp9fTr3T+k>mPtXrbk&ntq&9K#$?SUMOUBZ(8((w8Py98LWdsNwr*4cF{{Ts5qVwSU1c}JjN8V{q;h++%3Mk5wJO>eY2Hi;D~cSW$SJe5p&ECNqMYC3S#ORv!-T)Fe2i$?I<tXW+XwmV6$5t?*uc0sY*lf#;UGrK3x;#!l+WiG*9POWDe})`>#h<uzBMu7b_wYP3*_7cIavi)h{w<PW+_;_PZBt58aJSLy-!#*oCxvU7JJBB5xGF90?_@Th1@AMqnlD6@Ng53X@3iY#eI<XKURhq%rjS+Fv|odTD!-`IvIciewo0A04C)A>J>SfZTJG*BTHyizoKT&HhGF>l@7QfQhAv>WiPFK#!9bBIUD9_<A|4*0#xFcf~I!7MwED9cPC^O`V*fhz{4;=-#g)9frAzlsptkdX8G!P-3$$HYJc~xXrRr;z54s0#gKxN*fx0I!I|99qb#221DEbf-H8{L3Om=|41T=a_dsO@jot7NALvP?P-TY%yn;_(bpEtlpQ_M8%1>x-se>7F2^-n!dBM<B=B&1i^%d-NmXpZ!(r!1G?_uE1v`S{=K&eifwguv7$K=eJv<LYFtj$QYRaV?GCu#h_cYSJ|U82GdLSDY|tTrYUu018$(ds}>$aSqxZPo}u17aPI{jFu-n<-BFsXBP<oBbKGO`Zt>i!K?t5lr&uG1rkS0t-06%GxKiuFtC6EkH+;M@6AK=-b@z&Rd>H$PRM;_--C1@8RqqzMv)0gLAii#=Q127W@HW_qfx!W&>Bceo*{h89cSiac^13W8+I$Mpv)buMmKoi70od03cz0M_iIG2dH;6(MdVj?0m$ycq!E)SqRj-<206N9~iir#bsh=4US@PK?EG5M^*TQhRT0p{3maupS3mTx6SFLS&s8b;s(uf&Fze;6V!|$<GoFI?MNvRPx9=N?_avfXWFyIjQxKfS{n&x{G5rIkzk1L1A?2A6oHEl1RUFSDylBPIC;JJg;2$BHEaAO@sPW_F=eZ~my7bEj|nJyn^h^CYWJG<D#bV@#aAKjnsJ9?1!g)U)aZhvYUd(iuN3wpgUMFpfa&1LW0Zg#>K&it3nGL`%D4Pe0#-jpN0d){P^d>4v=sgS6+_1bWD@AJTYv85VQ8W};ITY=)E4dT^)OJm1v}x3S78XJh$23a5LQxPdvD5w@u!q72C{z>zFT@sOBTB95p897rpY0u1Rz-aV<NLt|CMPD*MJ)KtGOoF0#{rEDm#JM94dXoD<}^ti{#kTSx1{&{hL+QcrIrp2il4|_V>jC5fXq_or`r@DZn?ztgryr8oI2*I0VtxNq$7ZH&?mdd)_~eDg(hCi@0&EN?JD&={zUunWb4@4n?d(WA8Iz=2u7|y007nk*|;+W~~FnqcE{0!idkW>iuv?Z?7Z{J-S5&UA`dNE_=pZvJonghJaFYmSl&5Lr<*67e(+KeTXbWE4t$z$=`{#T0T1$zR~C~IU2gI2bV9w`mGZaa2qoo6we$rV9ngY8jqKWq@-h~9+jRcxk=xtU%G{d?ccul9HBz^9oUsM$7}oz&hb*jbjkB6S1nmgQvPT7|3d|cu(VpZht314SNi0J$SES~gP#8`x2Qzay?_RM>NYZ}_OuVA`gO6a3T|m+;#A~PD2o(mSsF7|$Vbo$>=Cp%x`w}k+Q04G3BOUgDMN@38Ccf_C92WIs^2yG-(MFjnd90__?NL{dRml2?@pqkeWF!q_ylNXyg+N@3y5Vk6;#Ws?>$TsC6#fd0_LR0q5`aP<H{03)Ht_vK!+)g%F9dQq^$W1{L6a*0zP1_Bfp+x=LJt>zi_6rSrZl)Yg7Wr6ABKU?3;^&YQ_u#j6^rW_idG$E)(OlK|@}Fr+NZGk``*=dI~N~taC9qIY$-L=QZSN7l+LC()pHBdZ4(ENtP8Rn|{6wFe2aH<YLax8!fHLW=%2nXo3ure>P9Ep2|0Iv#?SSBc74h=Ot3SNBG&GHvufFVRfgbJP*n^U<Ci$)eYFdhZFZ@&)qtges36Pb0c|k)(dL237e>eOp#S=5HZ!MkONBbNy^`{L(r{8_>~U$ECQ0}QVUF+Bm!erok0upbkDbX*)hI)n|v{H4{#uP!QV7}N7{??b*Ye43fgK3Vj&m^+gc`7>rkc$hIu>$nLqt}L-0lC;}M_Fd`y7ZMlYm6hc;HQCsi`)RmGVbWU1Bqj6s2oU~W6R?O^BKkD+^7lxg9^tK^~l1X2kg^+|5Zn~fsH7RvmECc7w*Q4t3eI`&;Ng_r~)N7mfyTm`$6y}3}Zdg!zOgJRfeue!?L9F-CS0ZZ*iU`(juPbNN^8J@nnn!?>57QSL5gV+4wM~t~@;Pm864iSYWk9lPPAC%IX-?5R1<ycLq6b4oqR&PY_ix#lb55sIwwcY~LKP(JO5tVtbv2+aLH-&?thCRUMsX^4I^hwEo0L;^32jyC68QLIxtYFmW>AVS!_e_XX_?Gb4$c)J8S9-Mta)szP3XIdy5wI3py3{@}Yhuodf)+;iF3uSb3=TUU7x^mVjB(riFoGLlEPGH>d5^|uL9rX(vi~R8BoHj|kqyyhnk$=TrCs|imL7ht!%Uha#E6g*dJfxfW&(PDo!4MDm<jiRz`D>aO+tcBRBHAIX!dad5L`VJGnIAqIWSGmEet?8Si1^7<>t4bn;<J!0}$5Un3=gVe*mS-e6F7N5j2DS+@{kIOmI!t0!CinV%IXWea8zd?d8XN2;FH*!b&QB5)@C<nhd8%_IA?xvIJ1oWKljM>ngo$F=L^^{cn5tP*l6X`P+@2DFFSnW&fVLz1RN%;q^u1tzuX>&H&hF_LU@qz%t;^P9zLBEHLcX*2W}wKU0r(0d;MgkG+V$=GBqCUYcN9iYFE@ZCAhq85zaL+;g-U7<^Vc4OiBgeT2dyqOE8c1BUJV52J}6Wsf0I0!y>xae6k4)$w81p4?5%=~Z~y4&n~Wf7`TOn#33T)Giz%@0%C#^oq#>AhyL<qo9X4K97wSYodwZfOzlk3_$a7_ofE){Lc@%Q>&f0c_BZfr&bn8^WA+hFZp$2n1_yi*9wVY2Pb)&u@1mOu3?sH<3NS8flvxCu<97gmm!i2D_*E{b}N=7?-wqqjS-b_qTI^<*T)iCIs7<K6blOJ2}l>%322%<tmcbPFs}=R-oDVl#73|z2d=fE-M72x6j)^F*yvO9=n#n*Qc1Y0d{2+-;g*&gM08^N$J$`rZT;e5Cz5<xdyt6Erx%KPANZ&D|CxQyt=7S^7mmr-`zj3x1ohyB-Kw{rl6Y1ti%0b>Yg*(>;BLRiDoznw0U73=gOs>b567$y|4kWDvpvz2q;bs*F@|Z;P*Vs%oLT&Z`ao4_T}>mp${he&A@oe=X8MDGrqu}&dDfIju3CKCxQUcCPVf3od_FhLbOH;~`{fTO4!{T|kr}#mq%EH2@!ul|@P@jGz{R+_?Xd|un*@Aj-Cu;Hx#bH$1&UAEzhtVVQJPxn?72DKQ>BeV`v_98I!iX@v^CPkhp5(q-$X{KaZDR|mE|*>V-+BN#K|6`EEj9SYY5%a&R(4NMNTnc4YBHlOlM$YEAQ6FHd@TZ;5i?66J?&Hz^2QX#vA!+T|Q2P5j@l)zhin~s`xbeI`}Hwa1BpPA^GxegKK_-661h<R-;H*6=EdFe*sTlwc)9hJlWL8w*D-U$jyJcpifG4p9l_NqPZgJu^xK9(t!F5p%lT)w$OM)+L8|h9JMe%9eBlOMR$m?@Kg#ql0I}A;d~`CYA-JN*7_g;k7lZ4r%U-37nK=^KcRHHZd4VEl7e5RK7&rm<1IcGA5^1I_zHCp`x`0lgdzB^3H>A%MNJs+ecXz#D*9L65n()uumbLi*G@GBctPBedT1^|U=BjXE|APN<<h2%lGK*+xxjscxStd(@_WAz{Krf07cO2^Asfds@4c+$<x|DA_2HUL&OMF1cIP{Ul1-v(Eu5AAj&)w0l1i47B}&}mzixDDC5%Wr^(J)bghvZj$K5~A#lk1>0~b!}5|*vCU^X|W3(8+~s%+r@H1>bS;)ZIl1c3FwEjD)Llk3igNDwydCwdjrj=-h4)75cY0EW0^^P;8z17#!vC(d%4=>UTXX?j~tcv&&33gc)$Prpz|lymd+qtuciv0~v(Ijtca#)NjMIL`-W{{lelsbA=9CU6ClAr;vSPQR^qQclNK>|`!-j{oCMq>hXiXn9qSCTaAEeU{B22JlhgNgJ9NUU1`8F%%3~AGiy}-wYpVa_fhH6bMVe1(4p~jw%>gg^YcCk$GXz@JIM9(y^yZ%^#LJy8z)$KX(ijpWlm`QYa)i6RlrK;}R4dF%E-4fe_Wfve|p4CxSG7-3;9}rI3;_p!r2bH3F9v3FZ?Q!J1blT0Q8g_54OoO6&kq?e<E_ak3L{`Gr?@f^|UyOViyTw~s#r#F@(#$c8gX*F1ATRUQ21$SSZ0_qTeQ;UjvKz7kjZ`NP>Yn09=vNIOh}&C!reDJOp7)7c|w&q~u}!V<|XYo53rpN<(BYLHGf&uKiX{>|4gxzCrn4Cd6Sw}gaT*w9p9_rx=@mO3u3HKiTHK{pNy0v1QH3e&mCK3JtF04N?p7_DAA?1|MD!2OvCTkuKeqDqb2-Rd&=vwtOqCb_^rBl|-n+uh9pWNp|mYUI#*M_43*Ugy<yrrTl~466v|BA7?fPNigRql_gXTJkP3j#e`$nT>=tx*+kyfF5*7KYa)<eUkAAneywS4U&(4G5qs`qke4+c0;)xJwHU2wneGjE%a-|5vWU(2}*<oWzP>~_lWM$)>))BCZ`C_v!;4}9Kl98ZR>~|sj){(03Uzcb*DqaMeKWuU6W`82OV)CDNcio<KC9_{j%GRxK9SO1w$mJQQ`kL5ZPXxDCmF?g(M>vxImfn><qV_WfBTr#fAq51mm7hMjC;7SFUq*k0#vt5m`Ro)62fU?L3fl1Tv?uk=N^Lb?%tRM!ClxmeusKvJ*`jB9YM#;04USNNrY!Z~Ondarn2yk5OSE4BaQSP8x8cONfKLQD1)0@fv`E*qW?(ku%qr9U_HXvb+=Q4IP9)n+s)@!}lziuoUt?iQ+TbNM~crsz2DIOpZZkH^at#oU^oWfo$H1EmPEAdK_68;dc*Hw9A2$n?x;_;L~az0S9{DZPk0}n#QK<r@=P6eZ)jJ02qp5v;3zcJ{xDlK`JpX?;gtR2LiHrWAP;F*(|yqyP_f^wtrxv{Gz-jdDF>j-X%^H*0-6#`)&<<kEP`FANa}I)Os-ue|jjXC$?wLrvkBzca7{}jN})RMS{bpq?#ew81sr<W4-|_vcnTZ84z1nb@+Qb$Ryc1Dy?vPNM}=F1cmQ4-DZuR)r!~j6F!MSpjiN@GCk=JP8euuh2_ci_3nLYRESJFSXbMS9ML=Oe85E{{35UrxelJb+5(-*LRt7St50<a51qE*<(J}8L77gPSrU#k2^CVkxqtm3EGO}Wu*>|eL3OLjH#D7zNwUS`0{ptEP2H|+=b|H<27OQbh-=J7jBR^BdLN_6?B+wqWU-H=SOEJUmIA^q_UURtLyZzJvPg@#EJLOR&#FUU?>g>$XEWk$$e%v>_pQCOmIL@-*B~I?(m^zHrNdEx=VD(cX}f5v<F>!BfMsjJCR<fQqWVJy2x;#kruz8gpq13&w0L@m5ab$6uJp4!Rvm0gV6;$2FkHDaI91g90T0{}?l1_k@35A)aFHk(@Me&#GDghbIq>g0cbp?m(@ta`yh;v{vsyG=<^Uoia~;SOcY4W`3SZ&H(mL=h$~KzDO5riJum4`ii(Y)#jQ|YI4aWSdV}M-1V;~<_sXpG2yq)1S6bKMVB9L8?*`if2JTl=Y-<(<TTHmx319SOjOXwxe9H#LYyabXtq}MN%EOqW?#q{M7qbX~;vCNK-9&)WskyV%bqkEVOd2?=TQd$kXh8;%<z|cG4!xF4D0%mJZZ-<IdCvXfkV<U@=k=}<Mh*h8U)nI8P4it~Gha-0g_bvfjK_PZT$X*8_*_PM}Mj-a8WHe~(4%viDO<q1d$dh6HLj1}x%I@9kV9-zwoocWqwZ-)>DRFxVfgOc~a2`CF1-id)_3JBr7;H}Y<kO9%N6lF`l;1O>aIi!#SzH#{%<48qx*Y~w(-Ln8`feXf>Y>F3isidYu*5Y4Rcv69=I*u7gSBMSJYudZ;%Qj!6(_dBKl~v)8~H?b>t3(<))f0zv51~nF91}D$B>IxreGPS(~Y8zs1d78{IZ9K0@C>=O60f)CXn2VX>clq9Iqb=Yi2+ix)@fPiDt@I#L3}rd2Kz2hXJ_~TO-ppyiOOcR6c)u9$<Sq4NlLe5wYzsYLBA#T~xi7Q#{g1@(~W2Jx^!A%iRB^W^6wc;Mg5wJcI)9U(sqG=+64GwLz!m8M~0~_jd|8A*KTw6#?_j9Zj)0pB3G4o=QStdzC0>IC~-!Jn3dH5SXSbcPLH19AAWUuwmYd;A|jB&LtDnceHEsqb9_aR5ZMzOE#V-WOy>OTY6B?KG5si6nl%`w;#UH;SAew?mGtS)utTmR1tw4`Me}`QY<}wc1L6XR;aI<CWaS@Ys(gt^?>+=S~3=iQiYb|dEy^h3ml8?L^Ms84It3?eAbcwMBT_+hr4QU&kZ7it29SKHs~wAC>4~KD-#<sRwXwq(?Lx<9r?NN*4~F;W~JtM*b*V32h95)F{e=62%*VcsnWL*ruD;7ig|}u08G3H$=WQ%p}_V0ya>g0vxg#pm~W^CPd_8?5sJ`6$7})Od=Wxg7d4TEexY0ocRESd$OJW^z{0Sq>S4STIa*L$g~c=K2BOR#U|%i#X+>E2+nBaOR5QPDBY$O<V62u%qv|N~nQ~}Y*6Fl@-$hAG3@jN{z-r4*m1#%s(H`U<gSc*oN8y|$_?kh2oMNcq@nf>4RQiR21TP@EQ(B)h?iUMpFKJ4?*yaUNHP~;eIpVrxwZ#?q)nn@4w7rRJN4s3O>gRo7bZq7d6OpFzpDO~~PWUU{S0i_^Oy{ND9xl)+;s$sY(c&J^jsvOU^(=Z#GIh$mmo3H6M7i3-kf^jp84=xNiKkEcYm|8?eT*k_@kzB$?YAXOk06&O=)$4Eu>l1Z5BOgfuLILsYK1{mkS`qKJe>x4Mt&G1^H+Grqx|(rgNDp0N`)9{*3JQ35!4Z;|J|dQ)z)HiBv~nfo&n2vybNtAG4TQ>%QpUKg$_f|cI+vc2IG&uHwO$*E};w0v-nOE+`ltnn29LU{~-C<dni&Gr2A$os_BYS;TIa+mHJaQdcsel{SRvi7th$JNqAIS`z2_plNx8;wzBDHf=#<4#+gHmeI6>aCusCW=!&Fv%P!g~%#8<^xQYui?JPdkk@)F$fe?f=Tw)vVe@IY#plIhzFWrFpLmWyF?#ioRT`cM*j!m;11MF&BT!j?H%YHB%xspg9!p}o5$6toVg7EJT*(O(Pz4m(Y<(S%RXltdf4mc0qk9eE>^P%O~bux95Ed|2zCbOBL(t2@~7rv|INv*c+AjMhH#WfA*01^mA*MV7(+7BXSrEXYqY!6!}f>_e_i11kf^}AC_UJj=ABP!IYHF|{--XR@<m@_UOd$*1M8^z3;(REM=Fctm80-(z{m~~P&XWOQV9ouCCs21;a1_Cl>qbZF%dx1pxwYy<_D&iYE9>B{-ji@DSqaiR;roQ3Ca@p*$9;B>L7<cV$(a?oAbkQi^tnSh_r=rt?W&>bMGEAQld9AnZ67W$9&Al_Qjm-R4BPL!St@_$sLd_>mzG^N)kV#owL~}_;3h2Jp_^hsAl)avBk8(-U8#rxV^*ZCSy~cJ~n`ysSi)?$EQ?V}8w}&Mmmn8k^r1b+$84oxr1N;<GlR`heWq44@5GkDP2BMNqwP+zg%d*9TCd*QtN`&au!T3AIbtyf`C6HGYaR2mLgsa5Hvb5=VyUmKEpsxiugSjupgrW{xsnAjjz53ss0Xn?zgP6BT-q6hN1b3@4F3dd-%Q$90%>r?OAJZUYetYEdgkd$0@Kcofx=5OMPJpQ%%SeCnayynTq&xAkY-VpmE}`+jW2;$i#xwFx*F|yeI8!o!Rnbt1H3fL5N1KOR6J{`bUZYJH*q8b1j$&nZa+v0^1jJ3t@A_LVi3IsLxNlSppIKm{&<!uYX-iUI4-6zRHVNl`wUeA&DsOo#C^aH&MkG;7Q@L}#Pc*M4$ybQXjwMa$XrSAfr!4LJ=$akSI(tJ@Y&T+T0}kGKY%%eA<Z#e^#y7tbmV93}asFMxi~O~{JylnKLTB{P8c{ZiZS9QAIl8O?{=d~amLe0_(hHp@a%Ei$3B+dsg&Ok58~SjzD?z-F<$|WPrwMqg<Us5=zp*tLtcFk_%iz%z<*gh*iS;Jg9;A;_dZ|<!*+5wt6kE7n+mA`h&1LazWJ7sB6V$n^A9y%?7T8^ucJMMs;}+m*VH3AD#37UfYSs~*ww!Xya_)tQL1oC>!-2FU8u(3xJTQ`*AlQ_t(TlxMk!5*rpeA<xha-EBsD2GIFA{7e{~U?_+x;JAcHcA&q{ne75(b}U@iBc(-)Fh%BU~XHf1!2Jbhfb<>kjyZh|Qjvj0{BSiYOdIEK$p$z+t4y4<I~)(oLylQSDTkjE4ps!j>bZ)R3k0-w03v@1P<Ipf*rtoVKA_(V;qB^%*expnZDg>=5SBqp3F+UUMfv&gEu{EQ0|`p%O3d-Kb+DJ9Wg%aW7!=w5Crb89=1O8i$$w%_1NCS~A2wCpZdc`tj3Po$@*>t((@yl-{*nP|@Uf+M=0K(S7*0e`eEH7`;s_EG1hNRNmwFc5h6nKsa9e1yXRF=?kV<Ae!B~C*}&vw)G3YM<zsCRv|v6A5^wvaj}|5o2dqZGxo8Un)ZJ@rPh_nU@V0Uf~7$skilU9iN{i8oFe%il0qOsFIT2ttohi918kL1+ekqWG@&^GBQ;LE0j;MF=hZHCRqwK7*>&`It4S4YKewc}j9q9;Y$Ayz0@|l^y-hpc27E~)7BncBF&(xpldR&XWflUa-EYw4s1x4ooLXzk13hDJOHf_ZY6o$W08woKHqlOv<4%V|`=M&VX(3OWn3V-0@iQp9yWet5pR)$ULs2kd+M)&XM_j;ZKAOKZmcx7~ip8S-)XfP25DGtx9!QHdN<xjKiy{{UfLwrKkBP^*tYr#k-mL8YL<VVfK*mLo!BZ}E*=0gAW{uh&b_$zC!Y8*mu$DYKYm9b`PI}f6EsG?>+jrZNfN9^Y62WD~-z6Fd9*K(lF{vD;fZ$2HKrxizHI49+f|fF{GR-xcgDemuUevn(V`uAUw;n4Uy@OXdlEQ%2;%2`WsnEx~eK6srE@oo#<e@lAD#^SnT@xA@^Wi2OCISvo;@o?0xjv*pUeqc%qp2;DyuyqY*U<9tGE35MVGCCT=SeL3P(0sRR#hiN$E6y^By<C_e%OO@-Fl0DNf(7Z2qq7K{-d!&Z~TMstRk8o6cjJO%LEEdiJ~9LV@wN*;~mQW_G8?>_Zkk{_M{+>w39Q9XG+M8jZeOY)htVDa+$#1McomtcII(vmtZCc!Rq^W6|1P^FB?<1+mD4b;qd*=pX_a_*K?-UL@Dy`1U=&}x8+cdm8i#$TLqE20xSfyLIWX}{4!Fs>}@v836fO_nDnMlTJ%Yj|59fel1vARE5tu-;73Sprrj#6<5sqCklUklK}7Q@0|ixxmE~iEcKklEH4QZ;4aeK)AaaljQ=pB%S0Gs(Iru9(G71k=)i9}Qs6Ei7Wk}F|79r!=TTbs3@AB6YdG&K{F%gtRfy*W=-T}nf#Xo0ymt@s#QzUx25G5iU!p@|HIB+*v*!;w@z<5>n>~mo)YS0P*8~~+Dd`?zv5xf@ADiY}sLyq;U(e5KG{VtE^tpa7HcGv~NqXXO-fqQ8YvO%2zlRgH6LHk{PiJRIore6-{IPWX@TSzK6UUlR*PUeX<!FDx}4~d0+>w{e$MVFeRHq{f33bH_Un{!1X3n(IwWLOLdP+yFJr6J4|=Gv{%Zg`&JNQU%VQYXA?)|D?TWH&vI3r}S7n~Tx?KSf)V5%`(dGAQ<ylumg*7ri2gX{RrZVxmjWwR=9p#Qb=jGT;h<F-?x(ZK0GtpM;tzf#ALvhc5xL3hmb!?6Y%~yDy&0*j_w<w0#VcVz*P(1mYgQ>7n4#@l-#V!)%WrTF0=_Q`T=qRB9B8L|*YW)XwI*nZOd;KK~DaE6cH8%~Bo=R5K=5=Kt6TRXelJ#ag3^BgpCdq0L6msLbKK>0~I(M<~I0faJbUYXg^E3C2M@dxPVwurA|GU-Tusj4QdQO)V86Xlj5tiYl;eNhVe;NXX8vngi+bK3y%(Xo#xeb4{r(i0qIt=9s5}$ZfieRyuV2mcgWd9dPXKj<=n0O235{aS9zG3FCZz7N`wKjR9JBkXd}DxIwE$@?!J{EDvO9N|le*kl;*DD2JWv1j5`QmnhThi~th+E^2ae-FsDiIQO<V1uOfIg#0aGbi_G9`oj@gED|g4r6AdG+H0+k9f;~>S2Tg@j2|%2zAz=s3E)KB5O9CoN89zsn9jsSE&hWafKbl1UDPBRowZpbz2lv-N$RIE_7ssG-6reu6LlZF6+Xg%j{6&OCGJt#S`j)L;E<ZV5*PhqY+%MDter0bRFL_Ph-P9x*DD1f>+!oa$6z@#k$TsqF2Pg>xrqG*pI~$Z$NJyw0j+(nc-ORxUdL)7E2_qRRk{q{qFhAaV>WVJ1Z^YMWu?uH`MmB^&2W_s6ZPq6KMm<DQ^6$tZI(Vvp3f%qM>wC|9+9?j7e~GP+Lt{$X`;i!%x18z$Jl=KXxZol(uasYCsEe$go9W*SMl)uWMmYz?0Q5PbW7h5Kv@|ESl!XSMdN!5a2ufRnWpZGpvPns$0qg}U4En`AKs8$3!&;SH!wa5qvJ|Ty&BzflP+MHyUbRQjSDBl#;#?6<_tjHmPrSNROPE@-ZmIAbY&kQgirM7S%IHg6H7C&R)6$7MyV0r&T0s3YNienyg!u4pA_3YbK{0esgv0dw=psH;Xe3<x3wjQ{Q)!NaW+Hu+1Q^ihgs&@tj*m$=R@RJZNJ)OhuK>K=j`$NsCSdC*pd*qgEk96u^o(tkfDZcj={IKYU8c;5q^F=4_>^d3Wl~s#OnAay0H*kyUKc2I@g3WDczhCWnfE7KM1cQ(`*&==Hg>B)hCkO&$__lHoXE5MeTnN&vM~Cj>(&n`MTyz?WyUfd<kDtx!{3DSk{6AFdFFN<-rPX6elV;^ueBm?$|Z4IiTrrSNLc4OMz*ge0u+7w(Ct*@8vRIC3MB5`kkzaRI7+qGm5Z*Q6N?P`j>ubs{1H6oXB(YB^F(59IdwEA<*RCQDEXqwIFcN<hvvlE@abMc9dv;m}52#T8@yC31bdPlR4o0IX4dg_E$W+gsTn@M^TXlM)v`z8s8w`>0V=zc-_6yw?KT9f_nIjCk#d<4W5Z`X5E!PD|%KM4^n_b5%yFAW_tabznvlIXLXyjlp(50Kvw?~!1$EA1YxR?Ix<^J)enkXo(WLuv@hAkuDc*qW|z^Kw50ky!qy>Gu(~R`X)3&b?YQ^!!dPn?IGdB~hm+E$KP?{El`rSVG!E@Qcw<ELrQuf}P4cP9wg^4#7eK5;^7k*zHWGTx6x$T8d?4wPGFO(tdqJ-+T<CHl-AYu+N>lbpOj>k!%LVAT2sHu`Axz=K<w1Xsk<+Z?N0^qFfTw~_6=|9{0$6Bp;EOC5u>Pv8|I(g7Bn_2%LbVP3#VV#fzm~enSWigq$GMQl^bOw0#L;OVqA!{cgm_+I8+33`*}|Dp1Ytw$28@{2mDa1H3m%;iIq96+twP|x;t=NPo<vzLEwCPpT^Dg6>>O}D@y9t?!Wu)TWp~g7YO>+-AJE(^xL84F+8nN*N~Sys8&1JR5_`|!;@s9aTh5Wq`t~sAwL&~9O^gfSAJA-ckSYbv@U9#d1@QMbyJg2YLru>CPh_`Iy)Pc~K)R!X-Zd2I_i;Js$sfnPm!Q{a4BNfb5KAkN!}twLG8ybxld&7LQD`Pw>rFWVnyRM=N;kR{izJCcv!v+q-3S+gq#r*<N@gVvz16RrREtH?08e|$us;sGTtwf)u|V;-xbw-sn5&0l=7tY^$8BAKNnl*x^w*lECY*n4w1GA>EfpJloXDIo${~8vg}H0H;w5wmTG@E?U5(<QX6IzT!Sk#Gc{?F=A`kLi4@sa{i4qIZZ$WxcR5p?2?VV=Qy^~Pdw}R%G_08SaS1MF82(eqd+OMN9#O4+u<pFRC`Z~e25*78=C!UcPO07ultdwS=a|zL76OmYJr5R;N^hpVX?%pcwr#!Mz30#-~Lk~wZ--Xj(Y()nGARn-$HhS+iGbk<*DY>4+DxuW#qF?Nr0Cihv#H(Tz=QvQ~zFw>`e2BJt1QA92%H@u*_#Q+%o7VPixK;0dO@_K28r0aJ@qb71N?!~zGY==aoi^>Ih?2SBOM#GbbA<X}9hZ%1h+zPsa%HYu!P`ovIg<XSA->%j5FLCSp-Us_zr2S;Y%7nhdfMnYpf?8*mS{SR7T?qF<t^IHIQM+07PpUrIHhvc>zHxdfb8v3m}2y#HaH311y~0sA;@qnUkhG<a-yWFR?A57m^J$`f3|K>#rEpu8JqUlHd_%%#J`%A8dM|BvCmEV?rXR^xh<35E7cfA#3gL-{Y5RPtYSNMG#iUDIurC0tIfhB)V9ZO_zkee%9Yof-gb0S|I0ni3lAR(22lQPeE_5T#6_3`1=oa5_UwA?j%be7MxZJa5!fi3HCF#yFkHz93{Z!Vqt8QBD+nI9rJady{C(}jHE8NReoVvhA5i!XRb*4w5ursLUXvJrB)Q=3yEBZr_gI3QR5VG1Je|n#1bC%@$nk)8lui#hNvYs0g@3k<y&*7<N{jJ4<mnpv@yQ4Fsuq~{co&cLPdYbB*m{o4j%*K9UWURF(iT2oHf_|eXF~PaJXK_L7#234g5jrjaQ5AC6=3RyaBVPAKr_lEbN7s(l~*=MR+Y3J=CrsM{hwq(=cCe^6qDqHQg13ap8qHy9>mHQS4@!}K!&bdw?UFvq%hleITfX;hNYE1fs5Sokpl0#Uux91<iIPtTij6>vXR}5M~T+uX}R?Vr?mQhSN49<SOTU(VT<XzJkm~6^Aztn8hFIHq73U`K7zoIkLJZ{$|mL-*$-tkR`Ql1*2qQF$SQ8K{^dC?o|5i->#o5xBvem^DRiTp%tLh1;#ZJ5$NKxquAP)e^amNNFr`<*<G;ZZ8O06G5!C>$lOJ))^Q4J)!}oAQUN?LxH*|mqU2qwI+C*C6VTtIOINAFXsaYtZ-heT{R2=L9sm+C~cX#o7@T#xr!A5p_b$Cx&@TM>xF~{4V48sH033MW(Pq)>|Bhm7CDBhl?-{4>BNsy|E3^b7UdmG)rYmE>grZv?N(3Jru7-=63Pd<vP>P%6NHu8w6)2qdb%CbvrjFwfr#wJ9J{6&jZ<z%a}303tF@o9n7%W<TkXX)NR*p=A9{S23@qlqTLQn=zE%uQ2|f1bGElea$H?@aNW>l!`YTE$Ma;!s|aZ+D7S6T36Yv@31WZ3UAPyR9w<|BniCccbQeJV@Ekj#;zs(Pq?#esr;}vG7L{ZnSL~^^!v#^JG<y)8uRse1y)lXw?ueWCuZD&<@IWHzDdJr5YLpQl?HGr`Mi~`yFe2d*k)3LX2CZit3Fr@f^y6?2sON-zC4Z<`A%!{M9T;Y<DSqYl{w4=N{?^{Q%@;<FWe1_^+t=txeNpIM;`BA-5s^E58{`UGektc~EV=@B9kSfo^dbPi)B3Ot77~4AkhTT@7jbE?*tQ!`DWHwo6ERyy19goYu6I9*j6jWEXZ;17HPX5NyFP64+7mG6F;5dMOlcW*kDYBj#8M)`%8I9l|p{g=3Az+Aj<@0PLhmAZS6jV=F1`slieQ+$-2TeM*hRPsqMCu|Aq%0aD6Gr07^7%;U>@s}3@Xf0?YFR@29wOT1OZc?-K0Q+2+%r$-aD<`wA`wx9AfL<~hwS=0P!e&IS*FHpF7>%uqTrq;ote#u(9**U*}BKTu#COrFG9Y;cG#m&8z#LL*4LIfiId!Jh)Y*oR1v<>}*IzKZl!h^R8(4Xj0x2a9Lbc$AgbD>Dw%YXWDRX)(Zy=W+pIjT=zE=6TCSqt_P8%!Z)1Vi5p<;$<wJ6GiorSuO+kL+H7%De&f16fHBmz2bBnP;c3@gcZwTbjB8V?4HcrMzDUBjOuME-(9)nxD_Z0e{Qqp(r;Yv^xO`a!>eKM{+I>FYk|<6a`>NfW!*ImEr>82%G#Bvd7ZAr&TC<W1=^RX02sTTAd%5ZY`MryEZ6Ci4nO1{wu^|7c?;N1{z#MO{udSdR8!^;(Bm#b>5z^6cG9XH4sUw5imiu<r!?JW6mmg#^0u!mgot2Sd@tYluC1~7so<IbF|cw9-;Roh_H&!8jOuOmNYA_7SDb)C2miGZw=0bSiL3nzimpUnkIvDJaIT%yj`l6ui*_Zt>dHzo<v>VqJgr98tzz1@Y>fDt2^VW-+nujH8+~!Vh-4bV!51Niz-~JLH}Lkooc*objWgy<$!Qao-*;am}<s$ic3X??Nba6p)bc0cD#FwD@M!j2)4@VQDPl2e{?2+V#&Qpf}lVTcgIy>Tg!+k#mW&SDW6t5??PvfI2@HSp?`uZli5|pdw<4Y3C`lE1Y?(zs<m9j>$R(f)+K~u3gN0lQztQiAMqj_{9KJK`~;!^<s1jl5Z=kL`H8mVB<L#pIe!22@b|$fKcW>{_B1ey^|kXJ677Ug14(^Ylc>?a*xG;y8<^>RU`}4YEEII{3{L{OT{j_?)z+!`CmP{~;199~rXD;At-Tv_xFeGM2$vw;BS)coT25^X$6`jw=ihUJgsmF9zU0+3B7-b0@fc)7HJ!DJV^>>7)g27?RpR*neHiCNBUo)Kx2&4S0K`ngU;2jtC#E`9QEdVLtDZq~pqBmDQ`Xj!s$^&&&<A%x2hy5xwM~;Eqn*)Tq#lJaae<<Lb`Nu-mb5ZbyPu0j<61e^j&ZGg1SNC<3WH^-hU_%H&*8rg;&R*`AZcC&eV6fL^RAmJoei37D?FZ3!HPgk&!(J|lOU&v*n&6~iMtu9cs#@O?T^sAX8j*qsACoQ7g=Cz8_e02!t<Zo;}2t^Tk+uJ61%6B-BcI$C7t`B6AO-T^Ywcq2Pi=1xj+WR$#SDTcAQmR@SGA~ZEjn(a2!;CHh~^k57&BUamwQaxB9+Qmyfg&TC!uN&lBtTw(1cYGG+O^m`c^XcB9p&Lu|pR8yh4Pzns*If7MOg7TO=3WW**SY$qpBlMW~%ng^idqyG11Xr6L7p&WXkGa);A#VMl%QaJ>=OGCYDafB={Ae`iERBfO{iluB-HXFU?X@zvCb+bP<%r-7{RdwY~Ko6wP#~`G!hQC%%30~ol7~7|z8uKG&@vf^ax@47*NJ?>zPY1{KuCkuRk^bDLAUkPh1tpBgrESYFO)Vm}o$1m|wO00!EGhh;0eB%YTU3lE#3*t_3nPN=WINT^HNdz9yALY<FG{v)c2L~5-#W(yS-NQYVn2#ji4y=A?8di9Y<ln&ZQ}!#xIj;OVjOEG&v+pO+}_l_0d_&^TY9CeUc?J0Mt*_P4`4|7zQVSg7gv*?0Tv`9z2-~<qo}Q<*R4bGTp1ng_9VSoT;yhJ1nJcan{unzN0CuckgAeO3ZYlqvIFF@Q`+d*3}M|D*Z{4Oqz}$-`a$pc=%1OS=dypk!vn+l5f1I<kuT`&AFA&UcIq4uGq>0jRafdX3ODVFWxj)9`)HMR4u1vy&Zyairl}38m2enc6>KqoI;1I8@l$m4vkV*2)e$~@7g28`)&ucoV<mh~d+7vMsetE{UQyW?BemL5YZ8o@kkda^+zrpedzk@BL3@3ERM_)Th9*FYFM<$$wsUfgH~GK4L?wz%bj9F?F7{6y#w=d#QoUS3<T>Fe53@8_awXEqb5>m<n%Qn64KBLXw&$4U!)(`oF#l0ul<vrI0c_5d7~&hzbYcL>IUooe-PL&<sI*7~A#Ew6xQ06a<)fvPRBKCt1tgV^Xv_$3`^~jMK96T3as!0MvUQPfD?>tQXIx8V51f^Af11K?zPuNxH6<fLxDJ&t03OQ3ePBzYhrS35bpK=bF`^-*JSgdah^pQ<+F$&>o#y35V26KbV3b1nL~itlV!CH7b8v_7QH|EuBzh5dw^KC-SLnA4l)QpD>O%O=uJq%Yf?Qna|5*yLA0A<K4Iz3yMqLT8+MC4#<91*gmKh5H-t~IM6<K3KRXKmvB~39YIFnI(zGUZpPAnW;jeQomt?*R-vT+xn+!OJ9%hk^o8{u^&eD{Oucz@1~*a*v@1a(&+*GXAhLT<f6?x{Lf_a`BhDnA-;1N6nWuVMFdZb=3Rvu~37g|H83p*bJgtV~nwDGuT&F5`<MWttk{9-ywUTkyBv2y6=)U2G<`<kDaOM(-bk+%k$}jm{Kfe1P(0vcy~Ee}50Xzy8A|@-jdlD1RD>e}j}S=5m)HKemH7_M^E@zTQK<6Wdri{rS_T?J{1oDmySLq$qfi7erk<eO(-}$Zw(6K_D&^k}If$?7)rnSCvTVJnsczHsG8Lu3@Q~0YFs!n7=L4-2)F~>U(g;n(RyN0sUJ(<{-ac8QY34<Mk({ow`$_u{;Ez>TBczzN|MNJc-R)Tr9Bc)^48tQ@CTx$G)z3B`^L66K)ACUkBs>$HME*Xk95RkJUiA>e1Gy(gs#c4qYa0%miNtNx))yvYbeQyz};9(=>S0AhtTmiN{eITQk<-gKRMzg`r<YUek&Ej`2g}v9cFfw0=IZzWG~4WmXb(HJWqv>x7c3Yi4<`V0J#yjzm3v!8Fnwi|HnV5}}K6TXUP%+$wd?g88D(5TZavYhOg}@&KM1aFVYcpvmNF)}c%<3@N8ku48^Yz&;18K=o(b*Gznch{kHzoNcENvd%uL0gThxPTaYd$rIF~ioa;rBUx25)3o^Dl^EWm5w18Q-!BU3xt8ha+mIrtiLuMhS|-2WAenVMz1|?w8?UAD#3d~tV)F>mF8TZg_!>%encI}vLq+FTmCx=<O9(hL$bUtWkG<LbWEb-M02IJoP`9*d5cc9uhb!|iF)rP~HD7vA7-Mm>eRACtsd5h&K_&HsOuF#hk>G~ha?Loeu-tK+d><1XWau$z1hsTam}!W2<*bMhzB!)S=ek4#+B_sJC@P>Gshz)02b7$VL0H;-J*MlQ8k+;*x93UyfEnbGZ>JxR2NE!!!Kz27?33Y9=uq(qNcp;K*?mRWyAi>`g&9`2gZ@st`4iU69tFzXhUOEt&Alj<95x^2QZM4v=ZgkR^TOlS-hH=m-N*eA8NfDB0vHt*n2keRjZ7q|)(pP1ql#@Lsrk}UO*N6*nK#`cbCg82<N5jx*6!ArE6k<AkdeTY@S?xw&!q$TB55&TlUf*IS%n6rd$Kb`y`8ZFGlp8!0TNX?z~+}Kqs9ci1T2j+(K|IEyrghzq)k<}Gg<jc^Hw5adOpIa85#OZ4TnnC;3(>=ycP!{6K{@UN;46FYkbPD30L9M5u|AV;tw<>P_+(#&Neg0Y+_=h&%tEYFt8sAu*ooIESQZ9vKGXXGV?KN4HAz-rTuV4d0{WLT1HY@6s4ypBFXKutv^6{h*=foJX`LchEVZ>V-;}Q`syYaXXtnR>CY}0nbZ7YqugfWh5tDi_RI+a@Tu0v^n<L{fOaDi4_N7t>!ulRe}Dh>LGjSE4&QQ&eiP5H+ZmmD>@WZ4s`9~4PG#!H$(Mik7?d~a%@|<8S~Bh!em{U!(My6g_V;&x$Sjw6TBQ7nz;I%-o?vH=Mr)IVudJipSsg<#ATVHfG$Is<1>$%JWSSa(v)m^)Hf>8T2S!uZHJIJc^)Jcu-x*Z(RxZ~BDs(eBwPinaZm<K0!oxf`{t*@^_+<0W{gEf;Riu5TEmJm<up!XY0v@qRl3D^x>PK+8)vTSx*7GGRh5Ft=#Y3T1IypNp%#48e0x&1U(fa?oA|!&1HDT^KNHqfOFC5=@YaSHk=Xims0sm)7Fyr$S=eTfak9*cd`7px?+)Kr9^a1y_B3tfTOy1Q)QVKKip7=x@+G03G)Nqrb-foPC!lU=Dr(s48d^PA}g<#8P>FDrjC+phhOCX&si_OZe6>MsE-+w_pj~)x8t9BbbJ5Om}8Sn2deaS-CmZ@I`a*Fs@YHoNx_f%?z1)b+O0LKnS_!9%9T}oAPLqLHIMPHK^YkVZuHrRk)QoU1w(R9biTDi4e5$#5oD|-fQO&I}qO7xM|IAU1>iRFL4RF9x#=T+yQ16xL0W;Wp4`7!hf>M!m07*4E@*)BhZc%Zs)(-&(b;P@|wrK_iId2MBKn)gh|vD0~xq!>QFE`_uK_=BMm?3`uS?*%X9D1@IK<v*t<bOQW(f<1;VpR#4`GY9ZF)kHEfR+WDAzJ+o6EDsOe(E;6B@CpSzp(p(_#F`d3>aqSgNSS)<ya6axrB)H){!HF5n9^z1z<$eYan1tr<P;Xm!C$y}xf?SOnL1Q%?pe1oh_UZGcp&TT1{tB4Y3Pg>hE&b724fpWR>bkWV>G@_IxFoQDryt*8%eyv>d?;%6S6CoVN3G`>0T)lM?qumi5Fi?Mi|Ao_$E6h);kuf7D8<0jnJ<M;&l_Yuka%?ihuThDdd_PumsTNS8F8?b1*w9m;QQD_LBbwaOntRH{a<E7HaBjuXWnMX|O|`CPfTLQpd_L#f88di&!B$N88kIFLI)*6<_)UHV@^W^Yc>l>tI|H9;ZB8O5Pm{rQ)ea89ZNj>}(4@vVs2+qdaCY_vtSj4ybj9u<XN69tfg%0z^(3dSl?Y99SLDWZh{K9x&wDL0eGFW&TrQx6<X$(AlHUuF~<ob`eVC04I+V5@Aq}yRQC4(0YZ_7xn;PYp$kq@1BZ$3`(=)4P#;+?EBkcC50EXUU*=ANZ=?|WLOIRyj^)SN7YJ>#MXVu)g}TPG*xg@%jgCCFDIZCf;7LZnc9E10+_nhtL`JAJ3Fp^RTi-gLBklD&S5ozi2}Zab^j$3l<gmCp+Nsi`>)SnpXfdS^-j*wNZOgW?XS3+{u{70_?WN2ljn57JVS)wJbzBdl0Z;_WgQk~gu{VyQx|hc5z}I5hg9gya~sgnWqT#qy8gkDpilLM9>cROkRsgH>;M92_2knHk*%nwpRPg5#r^Xg{u4^tgECOG$o{k#<d@`|&|M+`>ut}UiC~V>bddEuwut)AR3tl&Q^ui9^?(A+oJSJ&NwYQfhm?}+Osk9pHXY`uPa!9zDZJQ*^6q$9uy-3JTB!GHnA5i;LkJ!Ux(Tqy2ahE}8VjsIOPAaxH0<C0zHEWc%knXR^gy{x@bXI4!jHFsR%4Oz5cbjE8pV0>_VU_-@rJjff^3|4*^`dM!MpccsbKS-yy}7lEE&bY8WJj&PvwgF2bF}1P^9+9hKr<g@L76y9gHI<Q}_5UNE-K8k{nWM!CZhxshs<tFut$A%Kshm<FK<SE${B0M{pB(S>ph@rTvq&)E#d{#V4h&LUiFms%1Z*z{K06%TSAxgI5Pg#|n4_5Oj3!fxjU<93knO?``fU8LD#sZxIRX@b@0E{6_WTl@#TWd3a|=*`Q~NgIV)nbl0uL{fo^(f@UQH6Unh1@R1=lk!AGr(TaX18m%dPF_jaz#bFf`l%BigYdEXSPp6ueia=F+9N%(b!|*e;TcbAvX(}~h@xjV{CfK~!(%&Y3#1!+bIeTi{wzt`)+QOo!aO>uwx`%<s`7umyR0*c^ZUPlm$+@d$@_dH)=o?k<myHlUqa0d}9mP^r-#SgPMYiKqD5`2)jOH3C!k18hYVz$U)AhMJQdL8ndlD;0)`Z;5;r3E3>LLl3vIn9Ghg+acF&|B21&J9urXaGK<f<zZH?H7O)A^q_Sm=(n9n-1`PSmTKyMEX<dVuXYB=S(8qia#udq~4yBa+q_3xzO!vj;+}eJxaacqW*R;T$=v#~53cRyUw7=M1o%0cNzo1lE8i)Iz<`MfL)gCB2ck(O%hWc*h?68VwBI3dF-$RppBdX^yO$28;7)rhQK8Yb*FhvGpaot>dn6v0v|8h;f>N^35F;2|R%ko{~+5$N8Bg;MYVsq|EF}fms!bC;I^V3hPO-kHtAt631ni3kyRA)s;1#xY}$NcZAE`uT!>XyVo-eCY<IE?0mHckD=wzrx*X4>nT0Dls!{cv@=11O4cz6d^*Rb6$k2XZRoBns(u5k#W3J1Cf(ZPjmhX0S%!Of;Tow;lF4es6SDsUdo&Re9$2GcJ>vHhhbep}c<8E~@op3{l|*u}9PES}Rg~fcen{Iw49gf8k3A^C%KeRWI#F1Pxqn69t_jFEL<ZOLX*Gzfla4epQ74Qe(QAXY17=kl&|nW=W=`6e`F!1II9z1le})Pb8<gaj4L~qLz7lHMPQ8<nC$#*1GNCXJdDu$$Bsbb;ZHOT~Nxxt{SkSvR3Vd5^3Kz#~%(s&+GW9snUNemFAqc1nCZ=|c5!JIi6K^B4YF;Msb}WZHte?AUPjIDj3BpqfHO<@2y!Mi_uS5@SH4%(=2kJ+nf5QcgQr6bw6uc4YwbpP<g`;!*_ImRAgP>pQ{8NT+kTW=FcLgUkf1rySN}1R$_CF3a{i}olV3c$>g9yUVXzr2fPV2!&s4CYuf2^)2rV%c|HLNIZ=RYWV;L|epU#(T!n8e#)*J-{(D@Lq45IUc*fKT_SSd#IVMCxbOaMvnOKC!J?O0yq1Z|tbl&)~|=x7sL|L-{EMa4!Tq@P{#93UxDFFLvnG%OZfi|KOdO0pw;0ijV<((@J>(egqdT%Q@8y%XBt^rf@^A|JT_Tmpg#SM>)NNT%9CUqjB*#sL8i1bZp)Wv=o1jvyWcMg;EsH*(^(i^wovu;5aPP6FN2Y<ZgI?#*7rtONL+IGMm#S+P{!cT%H<skyjdR?>|p%OA=4|YsTWXQlU>b0>ql*l6d0dc}!t5I@kv^W~I6WEj~WJlGKO)&94u%X9USTY#zAN3C2j3mX|#8bs<5L44ptq;A2#YvxcVVB`nZk<zf<<c1V#YyS<f_LiJ9J01bUdKVi<%bqtwI>cidnx9(K<fC!RR43N~@^Q65kYw-bBafZbhQeC8z#)_}apqS^&BC;%Nyt!zcleHov7+B^YZD9c6OhtxpOJzQrxYTqn0^JTnFMTm_Tzc<oHI+;WXr~Pe>F2xZlNpy%yf+h9R@4O&q_>fjEn?DID&}Eg*uURAxkd@AM(7Ce*ad(4C(1dk+pZOzm2o*p*lVj!;_>}xT7f*8VWI6x4Q|M1U$i%zjD*iEwQI921c6#%5soSlC|&dM5+_Ivz|%HUXb_<{C>OlHQ*i-g3OuGfrac{$e;Ugq<9aNDmXY6Ei>qL<mLQELk7;)u8C3$ZbLPRLzFau`aBx%*mINfwgR$!kk>=ZoAx?c~AhZ@sQy$ZdX2S)8<X$edf9GhJ9Kr@+l{g}6w9s6c*@TEKDC<kU(Pn%q01t1cgz>h7Pih*r@Cq(1;d8lTl}PZ#AN>bqc3(R=6hfbNFEs=67VCsJCgBv6Or!BBIy~*8R&^A<b6~N4ht%GB)iy>igFa|%(;XJaF+5=l-E{P*;js$D;sYviF1B;O2qlN!wcfR<`UjyohL9abP3xXt_`rP_aL{WZk+E>)i3$NeIJ&lC!u8^~KiT^5n6b@0eRH<75pkUZZBQeaNS7tM_h-o_Cq(RFF397*Z_Fz;Z7$(V4;xc%F5W3R5WD-O*3Mx2S$uQ6nf*L^sU$R}EWh{mf4Y#aNm8dzC$Fyj1fV|CL(BZreWP}=$#GPz>z-nZrmlHYmvJ#m<bE6X4wyP*u>UhM*#ks?nUPb8n4_vMYtXtD6X)l&Q|KgqNrN{7DHg8KIU@EwKrHS9)O-P&VsH{Y0F~1L{QvHM9480H%A;dvfIe#F8_lrcO!Uy6lA2eMh``({t9BoAdC()Jlqt!SyiJiKMYdi4|M2=10xbau0Sp2CxVk_dtu~k1@(xxeYNK42wj`>Q=Y1u|g>w_8kVvA1q7Kdza-mdNMWNJEY1^fCF$yoHEtN(}SamJf_H>=DQ-z&Q?sS<*Oh%#5XEgF?D6Zv$LJETgCY6U}bu)RBGpTrph$fd-RhU+7SON(`u7)TJTO22H)Jm%%S_XI9T?K9}7UwL>UD#K5aisKzwE0<BTPx3WfA=^^Ie0uK96sB)OoVE1BB%jAcM*P$-rZbPwZ3Rel{om<bz;)IYFWG6d%Fr&#j@&a>RTSIu<T>Gmr?4<=8|QZ1^Rq)lvM8eR0foLiLtz#6&)<Bf-3i+Ty>${)}?M60-d&G>nKENAj;#>K2*HuVIt)lt2JdcE)Q5#7DG0oSud8`Qpw|o$PZ{YoYc`t&td$PKI8X;bLIDJeoY_CcL-VTrZqG}VnN41X2Agi8%Cmbr_NMH`TZU{x5pPBLMh*K%KuO9ggz&~`DSx>JB<>`2zlvz|MzIe>CgFP8+VZpHnImA2%VA!S;_SGZf5p3eNq~kC!G^=vpdr#BZaf0T<8?SNGXi5Ddg>sJzY|MD1U1F!Iy1~5ta*ujk0=SDjOZsab>s4j1s1V*i9(kar=s^CS%?QJSIx_vFcT#b)U3=n8AdYDz6hMKxHTwQeXD<z7Mg->OPXFdcEkmUb2qMrmH#uwZp!!xS250<rrMY2PcR&kJyEsP8${)P3Pgleo&yC2gHf|V<FqJSQxbh%aPl;ottjo>ZwR1(r>)7Tc@g_bEAr1wQkfKXk>C%wVEQKRxZn>ZtroXP1d#)*c`~CfuM{wG6n|Gv=%L-0l=67XjP-C1;;BT&93;zI|=4tp-3JgF-)djAV9J#3!eZKOemPARD$(^hC^qB{2i%7r;i=J$CZ?wCr_B5LEyoImVt85pYcgJ>C2AZk>Ptw3g4TNM)>hLb&;9H1Ds4Jfd=NE@IBcwN;;h`v$s=zvwiZ&j_1d4#{TIt(slWu_c!(E^B<&Az9?s8Z}{Z9Cc4PO4T*!25l;#TLT`T&PF|KQWsH+bf0J^Al+O7yLP(kJQ~Ca#!Z`mM{`98ZQ?qFrIpU)MlE0nuOKmds=I^HLQhNK#f6zBX>NNU)Kknvt?`VSJEt%hG_nT8v+RT*My{Bj7^Gb)K-~dKau>x*o``E3OBXkmMIwjSL3WjrDQO<yPhGHv%m;h%WBf7Q+I0%{3)!i89L=vz9D|^IJL(nIrFc^2&4`sv$qyJaV%qa2THg`A1b%*LW{+wf`12v`p`>fSc&OZa;wY4THE0_)(AqW^~(CIYD93<GJR7k0SrP%lD?HFlxN~c<G<iJ&toJpj876%q>@`K%(lY{SGUsa3u;c6|BwuF&5-pvJo01~NIbv@1(2MlnylDoMCGwAEItNlzD;F(8D7>RWQ#flahhtne*_h>GH1I<<zv~pB9Di9u!XsmRZXC0aW03ZPn5CDTf02mw|kci~LXgC@Va*R(OFt8OS+(%vkJ=5v4<U4mrk&?4D{s99p>b=2Rc38M0w9D$U3t$?1&jlN1*=A)13Cakt(a;>Pe>X>`*P<heOeJTSfy5QjH*?Cg|HGMqc#T3ReJm_vIEFG>p&Xi}?dnM(91}17qD}*RlPpO2O-NUKH7<v?{E5dWEHE`#vLTq`S_;CwAY%t)8@eHzQF`0WDQU~k*iaNnOtywfi{D*dmX-JrZ%ba}k|wQSg|m?=*)57yBEQ+`Z|;CyaBc_Mxb?UHSelE5dB-0p%DI>~r;pADsLwDaD8}eb3nyp>)PjGLAR9o1^_x3y{}u~^I3kM7sa&mMhppv17BO%{N8Hm4y0m|pIrA7_?@k($s)&TxpbgpA4+3rSNl`^AF=ZuA{)wA9f(}5tOB>nQES7=%lU!O}#^^N!BBH34MCiI9`Pcc|T`cJ&Mh*As#~D?+adcS<>Ge&=_pKuWEW*PRJw?^JT64sRWVjEaZYXz%IBQTl{KFfzS*>k162Bt>WgylIJ4w(hCQug|VVazvwCuyd2%W(zBCIE*U0ORsbGn~ENTm~y`PJ4)4GS*Bb0!d*HhzF~%Q#7xDug~3P0(;UJY9*Vlzu}8d~TA-=_D<YZljFj8Ns%9$S^6k1_Hw)PWSZawF>=tny4V@?8ZkEqrTV@eqGOcDjvbl_<CfaNdJ~vLc;GnlaMm~Q^AEBxWEp$^>iwDt}>3zLpr<9ZR`a*GvnST8U%5X>?l$9Kx^^pD$oyWwS#u)-?qKFN5p>*B}XXKYD0y4{vfPGzTnz0=g|?$;fH#!%HsjZfjVGiVigDs{ST(BJ{x3Jf|GjGE+!2`!_IJCG<3aFUtx`s_kdPGu7G3*9iyFwtftZ3GpRhX0-WvD9Lw6)helZeF$;`q%pR$apZv#sHZMw~oCC+a316}!0QZXLf!5^#L)a3G3fJyt3BUm?Ob_PT*m67anJ>&jxamV3%^NA?!R6hGl<bIw{vYCfe&a>g7<O$B{l?St(Z_RMsMcqnBM=kg#YM1K>9e7XuC=YEYt$$bc@6EL78Lqnv>Q|E-5(ewi4%U&c~uVn(t6%A^)T>H0$mcPJg28`13D=Qy=f!Z=!ye!y2217Aak64y%8j4MzC${i=pVH1rfEVox%)luFimqSrvj=q!_rcnh6nU6bhm5uu2IwX#<t-Yf-aIfe>CaHZr!<7|$}Ok#iFu7Yr@iIu%%x48}87tdWcscVdB()ofAOp>>tLmj%!Mx4XyXy7?c?Fn9yhT<bDVFMxd>cNO$y2(fD!JT+21Ct?EcBC{u$a$&(hdurP@%~x?_Fehmqh<WL<5UTuZEjr?)dR1k5E(mDE_n|oe`RQ{UY-byX2)GYpdXUI?>4?Pn<77#FK#H6V7I11aY!X%Nlen*ap3n*Qo8Qfxa8JoJn%+?}o2c|0xGc08m1S=NC+&eciN36vIM_HPeYM0#@7AZ;Ied9~#b<fYF=ZqMQ`&Sxk|q1103a_o-}_z51=tUU913(2BMQ>k=zbka&NzxzMX#6WRI>(cF(%g962;9~<~9%y3!{;ONX$$)la<!sp=(H0gX=R;)C3gkPM#Zilg4fru>rt>#H~!!bkpLlS>88Ylc%7#ksen-H-3;9+&3{4%)-yDZ+2JaN`VTeJFEwQD(Fp#p8~qWPNIUn3?D1}(1-5L3Wcn@p&ae88m#_?9`~oGq?CvkJy}_U%!GReo54?1?{R~|P5sCq(jZfT;bkPkYujwbtez<?jBnB7j;Kv5mF=5cPvG*7IYk|hEDc@4l-XUuS|whAt~7g5n_BMKxC0weWra2h&3&+-MS=$-6Vw4$nkNy94<b}>m(U()CO#FS(pkf!82TY85V&(pw)EGhm0_F%RuL}H8sVyCE_t10ODFnk^72D<6(`H75>Raa%n9cVZpo@Ib#!Qn#+`&i;4$VxNy%f)!ZUOULGyS8TVsaxN5k8(hgYZg67e2jMWB|drdL8MtIn14x*A)z(PrI<OqX{kbtA-4oTz!u#2w%T4d`RI9i^gn0A{fu>GM)8%bGLj%o+`*VY*j-rtd?53vSC8kr@?2H9F10TTVl?M$AFdcm9VT(Gh_}IIOW7H(gI`@JRa$?brrXn(yS=YkaPF;~R@)FAnh4E$hrKZyTgNCwKa59cDl6^L^Tbblc|oiGTtni}yFMWlUmFvPLi;n8G2Pl6D57`jUmwMuD2nijDtQcHl;TsK~q^sY*7HrXtsGX^onsGpxPX<M8=v@IYTorOq&CO2Vzk0YJ5Asd#Bh>#N*o5c9YU8Ca?bUDnML92g5f@X96ZKKZ1g-Y+msLhDc4>2+f;XnbD|Y{1VqG4a5YH!a;x^(ENuQ3$mJ`xsR-j~xvw8Qu3T6}<T^lXwD_ne&ejO@mTdgZA?P7{Y>p!xRKJW<xMGP$SSt(xKn-R<uIxj8S)9y+X%|{Q(HN*u4;)3d@EpAJU{D7}8D}z7;MF_gcASf%!s2POuOhQ{i0tU=!KB2%~9nPaE3Kvqm-GG2VpRkGPlVHvgC0LRPuA0DOTN@<*%R+s7X5bJ+4I@&`@y;w6C1rw??({BmWT>+yYWez^9P<YSG4-1GSHMn&_&1>Zps|HG@N^B#;z0d#X(5(lMbIU1!dQI`$p<`z)yRI$$et+joTY~(gTrm90r>e)XiXn5W2)QgI74RHGNG2M0QN`Y5z#3)?=1qljiwG-O8)_^+odQ<|@t#H%RU<RP<gK(HqbNI4j@X{!!tEK{VH8^~&3a+ixugmwAi@+(h{6mjMCG(Geas0(bh_nEA7I_v3+mR*cF%pxn2P2H>nk9T4kRy<crWj;!%1+Y{c)TRSjR<rkKi=~}>%ihBL`fpqg;D{&3}+b%yW);V2y$}s<*1}<>C(~HhVJU;QHoTp#*MjVB}=E1V!kQvR?>;H$k|ER1^jZ!`2(y8hQMQ~1-dbA8#}(2WKAP2RU^j7<N4VA7#6>cwp1XR{pY!NmbJ|z%B&)T7x@hWga2PEBH0dQgbe85aTUQbuA27<&znG=s3KrW1(Ir>ng4uQ`TO0a?M5JI@7RwX1r$OBSl-m><yPd1K;lPRJvWh0Bbsr{+4hRF0VWEeQM#)!S}W_#;gm~7eFSI9{oKe+%}&%F`jS_ZSE23on*78wSiRvZ!>isj2ESx004dMiZh^U1tqOAx-*&84e`PBSZv_zgNmv_&IWllJq1`C}&3$3csw~QW5M(y&<dFnn(S9KAX+?;~#kHJGc;jl?MZPbVt1b2ta&6B$0Wh}pt-9pD)m$f28u_KfUfpxC=l8r-LSI&5_kBZLMLxw<fV7OOuxc5^N-)QiU*dhFMkA&oq?-_*0`Yla!(C<ZZzjJwgMCnzP+Ud5G{g_ReA!A|xd>~nO2959;TkVLDq;)418Md}ng+G3;<`JPu+eMJnME08K4<+Uuck@|eN(OOAw%^_oIcKP{5(f{2_(`6gb`Xwq*fL_sf6#^Y2!k+ITlA4q0*cyOoGu&cH~_sFkJ6NxN1kY&KJF=@v^qZXNG}m#GI}oObeonfEo?SGe4yqCQAa69&hLspp5lr%Holbs0dG)n_&H+sJG0{;`pL&)DB61(!K)x^B2C6hQ!U3G%>o!cMvCWkZTkL!opK>C=|<-Bkl>ohN~hh_---Fh)+@Zk#1yhhL9-0qQ4W~hN@jwC>LVH{~t~N!MYb2oM`!U3hOLoh*H-6d#Sp+l<8Qzh&#^jp_0qh)Qyf$YtSN76$i+7a9*16Q{YL3@XI>putT44m^N25uvWOs40DUOa5pbm9t0*FjbiTE;_uKRrK22mNihuK)O+JEy)?aVfa7hp0K|NL;i0%=l*WBHOg<EVkQKWC9WQYSpPFfw0=0i8rD7td(IHx5R3<M2?J&b*eweY?;j{qg#kp=<Xnt*J4|6@&5MihcF>s$j3T@jGf@H`P$qI#PR!#u)J%$!BUD&0lBj)Ux6JPg2Yf!>~&41RRk8PBA?WnW%$;6)q3Eq8`Tz@aD{tQ={W=`^id>v1IF6h&s;JvIXuf}kDQ_Oh%hp&x^FAaB}S8<lVE?9%i#QWZ^MT!1EUSh=FJXQ%X5UXt@jSd`u<yA^19q1n`!O}!&r>KopC(>ZPOjwbYl-@)VWp$n$h(l7AdX9VG^DGEd&@#7*UiQ-BMaMnv`hkSQv9e_=?wZhos7H6lwJKnMxQePDyN@!658LZ3N@}klyxQsEg<n*_Ac8sRONYR$;ST2u1F=}5vAVuW({AYtf)N@8Ij@>$V#v`K(*b?1g)Mlza(_X0vrM{)viRqe_2eVCafM|TfGIG@Zv)LT*}{=jTwdwK9xj!`C7_I{TeD59wp(0&b)dFksZ&jF+WMP_x9wxkQS8_&C@KXwW@7BL91L|X1vsd@iU*`7OVkXCLR0?zh5HvZ_^$;Hj6<N1Y}-rvXU;hU1?#_`UmGiKL)g|=useXWf{J&D!m!;li0-CL5AW-CyP|A>hDT03-R>WyLQV;+#&uFaoazYgTGHil`Z-<8Wpfw|5`yTIBZmL<UM_*-Di(!%*Jkq~USeaNb~XH)o%7tQzHM+7TRrifuwA(dP)am@7se(0%F5lg&9vUutPITu@PLu7XMx{;@KS#{t9n6U=e;sne#FMqC5k?Yv^K;z##tcLxYq3t@B^g+B*wb=8?s;MFdH_{<Dw@Q0T(vI!IiXpYYROB_Uo`(+s{V>6r}d9qZ^?4HvhP*a%{#G72~2GQDy&_De|9q6IB6%2D)hJ`?rjtSY~$?Re|)F(cvP25<7{>j!A&;|3lZW{Z{2REtOt%bVGk;*V)zSJEwI}RxtmPhKwRTe*HEk#)t6wHjed)e_qMj@{rE;ND;sRp*|fFtDfW*f^zTWU#_)k_G%>OBs^KZrg1&OjWvui^rwn@pjvStrE<+!->X1ndDdx#m3r58+$#BMVF8}gO$W=At;1YXuh^)r8~g2>Oh|(SVleM@^7kUK=I9f4EZqmK!`3aT6rfQ|@K_gdT=oP7I(4*YipMTK$kqcOD9V4l|Kye$gOaNB&dB!Q@@uhhB0$aVTZW|~Djq|>J=9SYvq5HHXCspghyfXh-%|F(Ma<u99=;oyOHUt^tTJQM)xjV}X2os5DTbs3^j1w9;Rw(_U`IcxO}rnrx$-2x6RzW?Mn2?IvyWMza+ZB0WOU^&<sYB_3&6RceQhLOud?$i68iy;WgoXUB?S3C;_-;lLA0Kht+%66Tze)p=A*d2K9<I46Wi6Ew4H0pP5*;#o52i-$=BiV*{!5Pd#PF0%!Eco94~mOLXChj66A!I@qkS%<QAg_@Z6^uQ>B-Ah!Z+EaxgMN_1gd4aS-u5PU?YlJ}%wZXqh>l-VX<D4lZhP_>*Q+!q&$fLNfaTD*dAJr<L|r%>qC7Fc0Z*urnB{3wkX!5?d(@wu-_J&5jKr6Kt+jY_uO}K^J*UX~@~o@2{g{zb(3ihl*TuZxa&jK%YM3w4vgNrI1e%gWJCIg72ZjLmyBl@f^B#^Q6#$EX^Gnm3_FCafnx&%bTca`Y6Yr<U!BO+?QquN}F2i{LVWVLfGQ>tP{RX&up~ubQExry_9){(>%{=IOcWu+tL67@)1}dutqJSP1#u&`Z2mfCxhp86XS!PRz{H<4;FUh9de0|(W{(0!+B((k-Hb)V;3I;q&q1_2YJ*vY&GFxqZ4Izkn-6a_n?RGYlG}78VD6kOlej}rkAPWrwGz2a<Ilbr*(>FDBd}=6H+o*L+dUo0Arz4D6$>{XT$Z+Np2KMn@j%}T2t3Xk(*ejkr<@Jc2PuOHr_+pM%~&l`38EAL`VqDmG@D6|2}%A7VEcIYtHFn2hV$j4&Xm$pcdo)2L}BX3dVh@Zmt3UG&-%sX$*5^{Ob*NG~9B^GdZQLA~q8rfq*VAu{?`?Iy(vPYWk%hjjyt59!9l5g(aH-X@pM=te>L7cw_|&27mWejy(@s5%4`<9C+N*mnL1ZnZ~7%lt0okba4sB2$C>0h)WUFFC^EWqQw}`w?BX&9YdW^7Bc@+fL+Qf==xqP9$aCD-_0n;BSr^0mq|&Ns5-718KCoBGe*cnafwHrLlXM_NsGae%UaMyb4_!d8l4yP3<QSs)*j#lAInrG1gXGpsOmg;V{WNYbu4R0aAX*3DMvaC5wT$3T2z$HfWhHPLcv@Kq>1}39++Y2%!>OCW$zu_phL&5j8wbJ!~p_DDpOjNSZSO<fc)-Pxt3RJlYf1+5M8GAuamjP?U&}>p_R;#{$w@zOw=EUYPldAXiSYm&Q=71{|9o};J3<Ln>jwL7d^(7m-E7@LvxVD`MC4<)N~x?#(urYn|xW8PbH>B$c1{zHn9*@S7tH;H;qB9rpFM9fHq7bCZbz_qtrwoTsV?9X~$rZ<MAq3yZJEaER8KPOnZUpldPFawaFVPdi!t*KgxW`9AttW89MBf-w|X_Ied16=jrLAi7in>!?DnLl71VJ_VuTJ(vV1H33sB4W8g?S_AJH=%Z4%JivQ`5MNpoAe+Qq(?3kYB`=7Z^wQ`IJ?o?uxqd%Guls?r1pm#*!HSjY;S^_=~Q<dWL@qCr`?4|ZI0xgwl#RmzL5;BAo-o*nJ2))W!okkO7Tqu5+2z+{8SW`kXvN`!a=x^2<kTtz4=pR2@)#OtG=BQjIqDqoJGd#@KvJ))klIYkiS%9Ny1|vLuIH02q8YqLIJ$4{REHB;dpB#WD1_F&Z@=KCm_{JbyDt)3qqwsJWfD^N8;%Qm>zWJx9D#x+hf|e0ne2bmtq)`rOBYEC@y~yGBOsD=*U}CqRQJed6{+hwYb#$BO4q-(=H9G`gAyMK3uaLVV{y3sr-Zur@n}7K_&dwgE3M%7kQrhFa_)CwTURv;!It|QRis$Y=Xa`Q9uMGZqJIt@IBJwe)K*mNmG7VR^N!As-FExIZ!!d_=tV)~#2K|fV1BO+kzq^#Xg&J2P+C_q^4(ZNztcyXOlD<fd5=K^+&>DO0tHM`+CBZ{nkgf31n9h|rH>b!|C!hqzBX?fbkKQ?<A=J7#Z;i478J~UJLeT08e6a57@duWh9nu2BGRQXoON38*vJds}p{R-eA8j;vgwv6KeYG~O9uY|h=uB<k`Kk(BrFtI}r}Hxrp~PInz-?zpc*1$UJJ(0EW;i+-Xsm$2STBchI?w_6pZ?kkGnHs?N~%Lob~m*GYNww#KG_eFbcv0bq#Jb>%tucQJ%5%dpnzKVJ7W;#w#FwD$d%SH<hO#?DcPt%tIh&nMy4>Z#_Z;Czg{>ACpl7#<1^gRZlGkEb8ql0fvv=m<dbITd?KX*LUgmgGyp{j1BX8-^KS5&c7Nb!vJ7wv`bZO)H%Y_0jhvB>@91$h+iyJ&rU0;mc*jFbw?ub2*olJJcwvzy3v_T%qMm8H7ZJ3&-s5!`(Guawgqs95>u}}_KMfyXPJwX&(7sXKlq>;V&|b5JqCN6vG|vlZnJDQTGBV3<MLi(*87;<W29=1=FOYoUD5sX%&`yhwY!jSq2_&L{*VJ7L=3MD{haC|3zqm>fySC+5VMH>K^=bW7a_u-?Vry~2Qf9ZY4{<ZcJuVgoWFS4}>b>Esh8&YYBdYU&RIEU*^9QPRtGuKHS%5VKEYnnZ$N4L7J16NQjVy5VQqbhWR{#7tbvQ(4lAk$G76Z2p)>R?QeVnD19uj)?Ds|+kocB6!hueY?SpeTKq@wLBR#TS!g-9vxbLzVy`3(7%a-w3m>U#Y_ct{#LmWaANAzsj`N1M#N;yB8zGf$h29a^lA*9n;RXl(yu1*BO<$|FY>j_gJd-!gnMvdb}y^?Y?-xy^lU*Kf*DVoK-5w1RTeC3^_{bS{bIj=GVx5Dm_3n)&$UX3eSjY@BNBw)l%j>qc&-D-bO3jJbCEJwPWxU-h4FXw`5eb=X2=wrQ)%1&EQ4m~uYo=DV%OOD$0)<Rym?hrcs5!!fV5EaVN@M@uEio2gTpc?{i{qW-JG`5s8J_%8kx!STEM4<yl^q9YoO_Xk~Ul~@#c4Kg^ksx84~Np_dWAr5}WiqZE=_PftsVmEk@*zYmqeS-DgsEM`|zJG?U3h}`s9P(OYqJv2Ce?^@i33xMGW#UK9@nlS8#a77N4w>*~!C5UScHTeW1sdz0SW6uU034LAAVs!0=@1WGLevN_r-h%k3zg<1>KxtT<8eVdSmyL6C0r?&KldS*P0R3`n;kggco<`H_3&0t6<YRdjOq|^-_^VczFd~tK~V)5{@Rb{Slr`ezBh%*Q#~Sdy%Ke3GK`L01C`_mdx!w36LZ%l$ppe!Pi&%*WlpaQJLx`vd&;K#bh8_5RUgl^4OEz#{GkrfMw__?V@5G+bO!!}2QEO92i##M$>%${mV{_Z!X8x6<E+o%e1mFYBq6IC6SWQ=ROrFp=z|*qCj<+IHTrJiU*^S}#H~3L_0Sr<D(Ry&U~22AUw{|^Y94QWWD@-TAs?HV$S>beMBRYP-N{vpK-!_FjBg;gG?jaXg7I}KSdNn~q5LOHc|qT~q|u?D@J>cB0Hp9x4;EijGc$a<E#w@bYsv=wzN#a-xZB!sI}~G%XA|2DN2Mbg+$x+m({_+xr%2J0fmSJ}$K)HIjN&+|PaTi1CG_^@azqMKij7Yx?1U2w6WxOz19!UZ`Afru0>B0wL|fRXMn}=0gPI>ozn$2Ok<@_>l5`Zd;OQpW8!IpzFq<VRB-sw1B<%{Idw|N=6Zu>({a$CGL&pa}48iWiNI?V>>xE#^f^;DmwU}6rLNw?=Kg-(i%3=jIh+H#8G=ywgIC!GA--f}9@TWu%6uULJ6$tps*F>##Y<L|a)6~D8qUuDA{%JiTj0REqO)*o_4p!HfVL;sI!AKCAg;xbyi+CX<NGy@sd~_uqVPrIwlp?dq@Y%iVQpV#uuwlM{v719ETCMOJ_Lv`=<kd%O(;+XKnF*Xtn)!IvM$dLWiF@k^mn$$y3R|&~jx1U>#kt3}RN$iNFo;t9R@?ny3N55XY)S^0v^)+tnITY~-E?=CD)vY4_O)ZW{-d7$KuhJVImVI@#CD%q)|}L_4*02%jn`eDD5&?j<ba_wR{Qw?mKs_@l;_>?w2_QPwjl)~Jip>lARIGZGK%mYYsqv&f@R-Is~V~5zMhPClbngmeOUOoAvVEN%L6$-!?Hd2Y_Aq#!5wu2Od}cwOCB5|X+ZH2M+s!oY`iSSfvlzmH8-e*mK(YZ<&Gnu1}B6D=sIW*XK`i7GMSSz_#p{q`HLr?`HkTqCFcQ%;21x}te|Zefzi%Jc*SI4-F6Ca7g+z6X~%hbk^?VB>EcCW2hbgYKeOX>I871dhiT`<3V3z=0pq9iSl$?b=M2fmMvq?`@89V>Rva|@zBW`dstkMf;z6(9{CFNy5N}6LST1l-us}NlbU5Oy>=<ZePYuu^LNGo&4`zeW^a-MCK@`}|bd$Ghy-koUKQiPPr{xMfqmBYDRtH|}7_cNhP(Bts@Fej<sb>vK9L<F{<Y-nfm2XRxdaf=Snnyf9KXf7_ROWfo>&+=QS2Yo%%5U={E~RVu{|lOy2-vt)@v*OGqX!Y=P2>41JuK*rR0{;Smi%Ik$L&=kZ16YfF$pD#Lg)cZ*VeZ&Y_<T)x<FNlE5;`K1c3=bCx+t#E)Z=8Rpm$++GiddF9f!>ijMIwTvN#9U^&3eu&N@7yrwY>&5-TSol5o<4;13A){AN@?;kSoS1f*%?xS!S;IZ8cOHiyc@sKJg56V?UvQX^)9JvM@S8T)U<TEgr-sg7zh3s88>wrMfJu~RN49`W1!kz@4i@8c*!x2eMZqN)UMy=GiCHm|Y3?>GvDTPt8`OpB}3MWB8oI$$)B9mJ3G+ykGypVkl)21AA<bz(yKgH}^>Tep48A=g5X^ni6kgb~WIp#&C+;9c-1MTBlG!NXK&w3^yW;=No%fWwJfZn0NlN&SYs&m9xJuz*2{Sc|h_j4g5vuZIsVRU54?4?CY2q`%(r-{2v@J!Iiv|T&!RiA#4K41q1t&tc2he_%*WM;5dYDoE>=#!QFK6_}NBQP64dGB5hpo7`i|JB(4^i{+cHKT~l2NR-nQZ#xyoKGxOW;zX4K`5=B=tgD+=4+FH3e>0v7b^5n!(-=A*xneas^+#JZz3dq@!8?)cERm_Uo4my@|_OKzWkSL7a+S1k&}4_y-Z*2<vG^LEurIpL_2rkI4CtXP)HbqgMSnxi_lbr=|1J6OA0gNy!2OxyE8R`FjD!A;T|5WV$iwtSc7`l1X>&n3Dki@$cidP)kyH*HZ;&~d?uI!u@z|%IKZi*zcwrbg0Z8H6K<O&JXeO9$n_kO-(W+<;yq{QRo_1%IGS+*NlLwda+P337PESY>iZ+Yq}=4|hd}p3{cLz5$bNDk@z~IGm3AvOlq<UbaBkcOoeDm}m5}~c^Y-qyx6K<BJ%%C{*%Jk-54i23Bn*}ZE0&<DF7_N9==T7?wSV8xjlGd)TN#PBpk=IwyQ5hBY7IW_U=OhFYR84IcCP{FzsK_8P$rNKMu3Sl<)~ehV&G4{GCQP##*q%Zs-ecLc)~!@Ih_AgYWXueDN@Tn3c_p|?7-46>PViNkdgkUfK?*~>EUG4`!qU0gV=C`*W;7uPd%GXaXLDo!qdtRytfN8HlZ_BVh=Jr`r$K?TDNR8f7*Yow~su2hZL>h2PWii5x))p1>P-R(-(}ulg^#!^`rEKES&COa8CN?L#YT;Y1x3dvlOJ)Llv^v{e1OovLb{;x{7PwR|Y7In9wV+I<90#LuXYan1r9k_{|ViPF_f|RzkQk)RGqRPJN7ORnH_Z#w}-lh=ccgJDmr>`%E~ho8sd@xJ5uAGeZ9~AZhHbi96He8i@kUQU~q)MtzLXgn*w=US$PJ7AH5>W!&oi(a^OJ6t;HY9kD%{*u|mQDg?<?5#%5U>e)pw?lKOCl}uOFdDLkr#Mq89?xBO}Mfgmfvpkb~XE3sQG#Eianu};~Dtr&Q0XikPTn9FTeyZy{jM56b!zgWhJdf7g1Ig<~Zp!?#Utg?Usvyvvd{CUmR56G5vMAfoXOL67(08paLCi&p2yI9y6WDxkX^OaK8??MEz6o}gkqU!{eh%?@O&FB|gU%~XI5vCoiixi<jU9{Wn_6pBP9}AyxJw0vLKw}OwVdyDjT|(E`GOHQ^^O-A9$!7ei0BBfD~&8Rq4A0I=;%^INRgw16Iaq`HsP3tmSX7RqJ7~q?Bn8!hg~jUrQ+K-JT^-~ca{-;jETKeBz$JmjD1rA!z6g7ak{N`$?K&{#7vU{abAertLg=dqjT1m(|0{_Ou?f_7H)Pek`1sInjl_G0TErTIn^OwR=W_bMhN<XIgQZbix<de-6oKfVsel`06e$}-E?#RGu{DBXx<w&zRm6C0duOIOun4ESWVl*oP{d8_8Djmb4-w-SK(`uYd$1#(^L@i*-Dqt3Dg;6o+uRL5k?Xa4KQb(v|TNXbwMgm&O=Z;DZ8VkZ&rJywC)e~85{^2cnq^QU80y|#}HFvBtjv-hLd4_hL&yJ7IHR~!J|vAt93{?PMGDOoSMx*ZLvc)D7}5;N(#GDs^`1>SvbX0tS`FICxOZh9z@vwb^&}t9P3`f*n~S6F%sEnM~L5wp^pJW68>z`L1i59c8ethuZIBK8M!hojbBCJm_o@MM5+nE_fZI#C+eje&zwB`B7AnLiyk@J7TZMhpPX2HPWG01L!`hExb+Aa-N9lBIt(yadqQGuJ{c3APP3ky4iYh<;>wXvJi$vm84GMU2$UKaj;I$`1r+?9%VBqn(SSjE6ohi9T$x0|qzE!IG0aSmNqjsB|M{A_i;irSm9?1DfSVx)b=qDZYhzJ0-~w*wJXf9=x7ute6Aa4ea}Tn!27GI&`^OTc>ii)Vmg+#_=a>(#q%j*u5?F%N=hQ1M;to9A^NE}&J9Z7!gO|^-zkrGHnK)C7j4OVZ8fR*QvIi*g1peRUi`a<c<b^a4IXhvsLSV@$REYm)vy0J$#URxAhB8UvS)IODeDw6oHUWk;6v*FmF;WiaQHpoa=Lne+b#JDCs;}xcYYGyPl21@Jg{yzgH&-w4utTeH(6n-#$c%C&iQabp(shY1q5`^S?#3x$*P_>_>6%F#57jbVQ(ZM4FQvFF8W$-DN?3AGP~7p?P@Lk(@8|%)i}`9X5HUZHFfE~PPmuf?!Y_|lR4)*GU`^W3At9s9FaB26zMnN-w4{Vq#+*-HBfXfjyZD(}pN+TBYq5~74{?ygHeuA;a)n@;FBDWc0e!_jmYwIn8es|i1rC7&VZ^r>Zh+p!iu9bzW@c&80NkT=k&t=^x4mcbDzR=wY)hvm*OQ*77i2<guHD?I?#Z~TWyzv|h(>#dlb?1PXt=_6D$50#zbs+wN~sRgdn%h;aGwydX@?-He~|?+iY<$H+A6|c>H;cVFPsi2J_yRJ<v3IkHR^Z#;4bFIOv3;<(xZ<yKw#YuoIMQgJuCBPdJ2Gs5}DCR{BDKB^<h$dUQ;fb@7`S)&PLmIUkjN9>8nz~rHAQkH}X4`Je)cV<x1Dz-&UMfr_!O7>TyYfpMJ?D<XhGw4}?PIt;BCae}tkdm%BRIuJMLR{S`<k0-F8KW7akEHb0qGJVqY<`RYP=e!vOc#Vek0s$uK12e&?SqMobxl1V457*P8Z_AGLcm%yFoAyj9n`G^~<1HU1lJ?<6yqc+fSPzPBC4s=b25qD^-z|zGPyG%{5Tjl~6kOFrU%HmB69v%9{io^q#l&CI<rov5Q-OaCnd!PC-MnNeuPt=o-w$Gky%S>qAWG{Sk=h`?K(iSaiB4<03O?d-snAQCz-=O30v#qB|=Rk<3KI&b=7X6}SPb7y!1tGZRtf}}uo*Y5cHu4%y;hg}lmbpb`1%`qOkb5E1i&a;P8?fGgwQ}OcIl%-2x_2#UGnp6U<K<jIdwy|aW-Ed0&|-`o0b+8Y7Nv9o!hL-vQGfx;%4Kd}pZVJ4q>U9`E{s@(ou=yDixb<=V9`2cfgd}jSGU6xPZYGbMhDW}7#*@PPo^GW_k?ZVk7%|vD4=$^e#J}BwMme5U#FA@5b<J*u*l9J4fnCl6JI7%sCvdCjK%bwumFfTXeb|6SeJH0C?<+@|2I3gtbra4X9-x4Ew7s`d#Xu~;}uuT*jzGP@K*zGk*Jl&VRp6L?>2r4WkTU)82V9Yrtc_&iq*5A+kTS5EAl-CfzMrmQ5PnZ&%z82D!VF$OWx+i$J$XblDn}g5$}>{nwUFZ7b=?DO}jLZa)4_aWWlUb$9aG`mMbpCpl`b<69BVJ8l#d(8<*1%)fWI-Y3azZT<=lKFLYy1-A1A5p+!SDpvqk0#+j+ub^XLrxLu<5)qq@<uW#6z>`g@g8D`rBD=-qxg$&)ttd}~1Z!yI+-GY!DMZvgRtR6%#$yb!R9=!;zL?AdLA*9A(F0Xe>IXncP<c;>iActcjyP7HiabW)hH0zeuy}|V&mob=Z;+ZmVRYpDyZ=+$SgdwdUw=a<~gp0v7^rrxl2hM?}2wHEDOi(n=JejK2h|aeS)&xwAMS>~BAjAd41I-L1RG=n3h|+3-U{Jy<n85H7qc#;%pm(;%M<34mOGT$-%JZL%C-anMhdx8onw~9PoxgokfU89YHtJ)@U=#gRYlm=R-$usWCZsz)Y(#w4ebIYYVf*{O9nmIDHlXe9O(3JreILXkiyHyz;P;CN<;zkytRhN!$@D(^FRQV0UnlI9v18Cxd5D#`+r}ZKliLp|V^A)`%jOt2M-Ky0@fZ)r+t3iIsqk<p$15-gs<Q|;4*W(Tb~`oEsy9ZBUPM6`iqJz5D`{k@+yKF1w%26>;73{df8a+fs^MubGv?A>iXtdDk-CE?@4XL`&s#&Bz-EcylD0y9P@_F>0{<h4HT}<I-sLws+btYlfPfc)#AOz<UM_L};BJMFHwgfr3@6njR>Hl29lK%xofFK@wB(O|$QXFGFDXw>ZYyn~<(K<}<LbVw5dND}Q>4ibnsTd|4e@!vXJg<-rw}P{$a&ou*rqFA!?hy{h25JU-q#CZ5CKaUu{6ANb;jw_Kg3wqrmaEyG#q==1fa0r@5S}UhY55-?3k;!mABIvd6F$}e+kADYWLYq9uJb5yyJmX2cA?QHs1z2SN^XUo3?D>EOhAty5Ec`Lcr1xw*hbwv-`wF%+GZ*WdNDVJfsGE;vd1cO>l46n}(^TMOoD<D5&b*B8m@-l-=FEGxB@0No}Cn6h%?MRh$cf0)zr?0@+avQ+Qz-3i|fStnv8(5EWO>+ot6VHI#+HTPsPv*tqC;AM1yV3o{E_!b|0i)0jMGtplVxxkHkq(T_ktC?zZ{bvtD&(M#b)2U?@UC*#Km9X_OyBGcrN9FpgSlPh1LD#UG-!qC*Atf>UpTs&Oz#d$^+O$pt--NFkm65xz{kX@oRU)&_FOC3U^s$EqS&B<ISvQkx5RaJo~0Hdl%atMv?WKf+>N5y<O|B3KFzv6Bc7Fo<>sB}Om*D3y@vhY=AS3_}Yb|nR^{um+V!={iLyo6uE<zOT_?2G!-zB>#Q`L*KW7f6~8offpx4>q#STY+n&l+Lai2%!R_iXdZdB(&^+bEg0dST-97CB_*%z+AA6u}i2hHRjLy6^wv7c*YTY&J<R_;D%7~;10px#sj6(7XcZ0N!1$v>x{vK0Wh07AIMZbKzO)lAQMlB;m#@BgT?{WQbh<f4$z=FBOQ9{r$BLlLCD8aZKRm$%;jF$F>vs~#!7wUAw$YJuLH9J4`r+Nv5Sy-Qw;BgF@}}_gsvz=N-X3`f(nKT1O^;zuqnlVS#OorEtd6Zoc?!KIWLZv#^^3_#nmPKTCbfRtK+|JEA@%}>6HJnV)^u|ywTF1wbD96G>iYKJH{8!Y31YV@#n?Z${M3|?DOA#jgh|ms$yDijnk!D>+!2kc^~`Fuhwr@5x>tkC9d=*zLZXi>zvU?V2YtgGKUKb4+muG9SxSM*ZH9zv9+Ylbf5TXbjK4%5EAGku20`i`j^%_AJgd*-=_2BwbypV*r!Vk$9V5s$5Kjve+)?DSgF6YUvHiDL$tnM>(j?>v13cIl^*#i%wz*ypB>k?Sf!Gb7+bGjsb3o_p4F?J?zd_6IO&a7VrlWeV_V<<T1x*;dTF&X;wUA((o2<eTIJ)veru)DDXT|`f7%+I(p%v<{a%+=#00WsnWHd9ZO<}Ej{_;?oLz~PWj~SGcw2l22{C0$?DnQC8I{2ixn$z?dze+xluk^`HP*Z#f=c*Pbgo8e#ZU=LwujoBh2hIQ46~%8Fkc@wAaKM-D}g{%22DQ_NA7pTA3{`Q6I2?i@1z>8_4dXotL#uHKau95eJoZgiyQ^%7#4t)OFjT#gaRP#vW6y^c(Ywk?}_2*n48$O-o$-$tShDMyBp?S^MxoLtb@LQvYg7^x_*bY&Qi36sQDt1h?*i%6ji$aZ`Xe8vF2C%M2}KGvxqa_zvJ~MDGo0>o$2)am?0g-G99bZSMRJdXL2V6OU|3j7i+}D!&w=g7e1v7<hAaJN=K`5N7Fi5NFjSZBooN_XRrbN>GkpL%fbD9ch)<_ZK|TPSh`7umYB$FY&6}nXLA|!!DZP7RnEZrprUeCRXiDHmJt~}mE^<%I^$avwblsnC(kFbTImyaae9Q6^-1LuA&WxKp%K_Qlfewjj5gke$jG&8QfAa5qbe(*Ts2|=3k1_26m_90be2Y@V1_q^{fY{&v-e%B_?r@O?%J3sq<n~LXHNfLw)E-Nr&m0cI9Azpsg{%}(V-Ikp`etaV%Uj+vs^#Ra0_W3O$8r~5~5L1RW4N3%NQB)=%Cta*y&0KG*YRMGz}=?KmY-ihG#<+HBT(XrfAl_I*(_0D9HwBceyk!>{@u~tOIs*Yz}C>$%6(n<qmSH+$D|H9|5GUyerhCQJ1(j70g-r+LR*PP|2|&lQuS7A~r<mF3(MDV?Bp0tQO0^<7bWyy|JN1Y@i-*E=oJAW-f1MU6@F}Gr1e%XhWVudOJGYU@$#E2PJC{DQx=p_N>&jmA+>_+9j7vcTp}Fm&YnaL!o8@Lg?wKGwN@Rh;vJ{fGifuqs4<hI={-S8NCjPr4SO?)V(<zXVKtZhI%6HCXdP&2y<h!rsTa%9@lnEpDY^Z^OeT=xVkr;GQ)3Kz0aR^PKs%a7g?5*lX5=h(@w{{Uf7&Ccjy=s`S`e8UoI6FMN-GnEn>>pi;=Q$@_8jYXTRrW*R$*3rSdV~ntbA>@Nw-~LE-Z+q#x^b12BY@zIVl++GC&26Nl4Y2D8%kA8p!ZloQk0PcwQ!Hy3T~hjQao`u$E~VT%6s)+$+^tjP*lacxs~SK$_ZakizqY@54rx_1mMPe=J);d?j$I-qmu4vSKHtWd)14rPTiO6<PvDKU-oC5{quD4yKIcj&=5#Cd#aT^=OSS#DFElCeSy%blqY-6*Y|vO0C~R92suoZNJhqE<Z4TLk0+A*Dp2bi@zf(qI}5RV@|@j=+)9<niirKuRBqo>}t|anwD9Ma6Bcf-Ekp$f&LIBcz;0DNa|Nf?iqw_Fw2cPCBhktCQAR{F(bep|_=|ld;`n*A+(9r4Nr&?%KsEnii0=s7dK;I^T!iNnO#kfKV`?<=KGv*ho73EP*%{Vy~Zz8tars>6{1P(uz~WLMBLv^%Iwb8s47=V6Xo?`N4j|xj3Bbeg1>_XY#?k&$W3^c>O2KD&ggynvZG9<W44&H+h>V=QJS9d30En%IDx{Xyl5LKT)3@o$w%axY8tXGEbBWz-X5XXpGJx(^v1X^Z=B2d0u;7c9?S*X^wKnx!yRLGs5}g(q?m$mP;s?tE4@8nwT6@s6Xv;=4dvht?Ft5(~vtYvLV8KG^YeN98TyWM27-Ma;4(jk6hHw$q}hkGb9oxWHjPzBzi>Rx97p(Y#kQ4EkZETNYf%qCW$OYFONu-OpQ$PggaaF|L3AFKhCc=axqpMX`Ix(QRtG`WwCg&W~rUEHwfxalH`-1Mx4Z77>$FYmu13W94mo|$f{SyMwsiuMwtt9X^&)?G!E87=a4V&a*xE};@+`#^3r5UqMt-NiJC{DkMl<lMhOWRUH=^;OdgF$h$ei8r!~P?6saABLJ?su5s2<Ean?&<VqMWEpeM3O7Co|Pkwu<JBMbllWQ{=@btYLT6Zo@{@Y{V_ib^zWM51g-En-=#)OkDH?{e7Frq7ihDJ!*FD^2)SS6!0XlfdO6Wf5s+@+5;{;he(>a=C~^A}5M=nz9S|`1tp%mm%g@=7h8ipR@67JRWNMcGhO%RGC9L_5^|Kv6Y&VHxvvfJRWOmGiscxB0D-c9Lqzw&HHQGX;0HQ(#Yaq9Qqf>!k+7Vw1|qY+r>_#5_%>e@-u)Uadqf`fjV>mQE$T%@jARuS)o7FKxO7-&FhW_0W#Obq9rnAv&VTRHk3W@6V1UoLpNcSP$W|2b%j*XP?k$`T5GR0(9^E$an1k(GFHN3Kne9OXJH@=M8RsMH>Qf_Tt<kI>qgK<2rKbM57QIdAjgq7I5sw{OGN&BKJLmdq&+vmNFzv@I7b$dxf-K3Pz6%%v=Y<l7E>B;C%V^hG){bRVivieZ>XeK>M0rl0027EKmZ&Xk%uG#c{~_Pk|0r(A9P|0)QV3f)G#FoMI6aU#u)+)GC}|_Ac6q^0D{z&ruI*Q=OD&Mv3tlUd%J5=SXn>}e%_<dI6=#Dga^c|sj=={P)Qq}B;g^+dy-%b5OvAl!5KZ*r^FKpF&`#5g??-#t<O*wINXm=n+b$UeCjz>4-MLt?yg0E=(pv@?HEoV<8<Sk0{j*7^8JtWE@TVEO{R2_yM2(JRF?7cgT?2n0fI)fKd=yoa+Xq>s=>tAI_g_(%MSZ&@nUY47Hvqm)`2Ap^`>m~OxBNWjWh#8#7cc37F&YJmOHW&=D0Sukp0y3wZE?y_=1Klf1e7zO?LDx2?0m8qu70NP>y)K??^gem!oo3bcXxpy=(RJUAH1O@t$5}z{N2?8?nCH>k0D%16~#9R^v@jBy=YkQsVe$Q%8+t<R{=i<qS*jt}z`ogw~Zr*vij4%5htkIbh()pV-0^d{@Z-T>e^kvyt9d960M~(2396HHh|yckas{lm_a2rx0(!FW(LOVW@B`r%wTG^{Kq<S^6a2X?RC8@z28|3o>nf)B8^cNM8_=4_u+fe!%&YL!dB|V0*Dgsw~05u7@Uku$b<+cy<UEuMaq(nz`PY_w7d<V2uNY7$FBLmeE;2#*M@*s?s}Kb|YOrwAIPte|i4>Y&iZ(0Bwy))4vr$FMMBzidzz-m+!)X!Z&Hr>xj!;2#JnaCLSkZKcmkPRD98m!f|nI^AY52MSQ*$mh1ehJ2f7sfTJ5~)lRHh)yfS7N>;ras8?4Xg&5YVp;y<cxQVTbSOEReW2>rJnjJy=3%e6Q#QYFmRt*3MOm<p0*RMS&IYE)+EkrhW2^gcdG(gjxehwg2u{egaLQG4*b;^WNEBKZ)kv+7E!_hAZVw9y2ie?Ho%Lf7@O_@T3Q6Re@uwCWbj7bkWW7<F(JtLya+DqwaTaZ7q{$UKD4CP5R{6rCH;A#xTe__s8J%quBwg%A^Zq!5du5wvqbY@^VRjH_oI26cOapIaw2Z{X%lC6BCkb)~%s6$qE%6%TXmm4^9;+t(1QslwHIW+;Rd#+mZ0jvK^u$orMt=6qdW(qK!jrr)1r;O}~XT`~c?DEXgrIk7z9j3UpPaML8zPhdYTMyt`Vp#>;Q;9~Pil~UB((nThL($+WbcXJPEzG#$Q~?1Qw#(wq33AcvdpAqI$~j9CeK^4giD}Zt?XG61y@>u^{&habCc?L*?6Egr_av&T9bC&R`ISU9@x?rodrE5~)-6QsR=Da8X$xWd2TNb~5&HP8jvF`=oa2R}-{4qQRT)eCqAq~i)Q@|%KG2q5w9g#loaF2DVZ}`+CRDsJ1j^q+#Qh$QyKtB^Y6HLE+JEO-HW=Of8IIoBf<)3PZQ94dOp+hl9L)LRV?bJUaT;_aK2W`@*~kazyO@=)Xe)7$$Y5ER1T-!yomRrpM?|&c9^4L2nmKshhC`KOvI>M1z^21NiOSv)(|yf~dDU6jPBkWkZ+N{)^5IZaElmb1WT)`hAlp)vDU8UE&n$_55bW^X%9aSKNJhpD4XN47k(I<R@K(RX39ULT?TvelEHu=2!AluiCUO7RH`bahf=gmkD}Q4{!L!pO{oqhw)@+ag3u1B8hkuhBI7uGkU`Y2&wCMJq8y1JqhMlj7Y{dJS#^R!Z_=-qMp_lohQB*3UHxUpZITCQTfZ0@GC#hrO#1~SPadGh%o-Mc+o>@}*#8m1-y9I$gM3#oDxELFz&1;T*>>oVToFROfTQZ@V=7&~CKx!S>-w*G{V=!(#9JdG+Gz|@?=5VeWw8-99?X6EV=y1$aRyr%SQlr&M->@&bX57eNe^L-Xi*s=q%lI{H*AmxYEeBSm0@j>(2`CdgaA0RkILZIsgpl&c9b?v1Hidd&6_JNu9Icl?8ykzCo*ylT!$qaR=|jq$euc4K6lFfZj<~l?Gw>c=GlYplB1qLQPhZ1QM&w|^dhM(4H<-Sh&hm2;ZHW?txi-aL`^WK=Y7xuE+)CWR=Jqd>W&S3jiWdkP_%GRf0!FpF0=I|MJZU2sZG+H54G=q2nr%yvx`S?bG*VDIl-tgM&gx3E&65{Ym0{oBP%1qPtyJ41U|uj%bmHB+f%u4N{}8E(6x=1$11FD5LqMf&50Kn0h*WatYVSd6irPvF+cY@1A1t{8m0|5Q#yB|I%GOtU9*b@Y-GIBjhW7`Id}6N{1wLr`o1A+Cs8w9gLmBrJ&z%M5zQtC9ja;=y6q@hZMcD8fbdYXn-rU(*0a}`b#GIQ)cg)o&aYLi@pBN+{4{qw(ZYrjzY&|eR5RS?Q*V%wiT9?|c*<G(JxzX5qzK+p#z{!d0+B<svX7h}{mEPqNuwov+DyVHlhY|T&AGB!g(4ehc@*RMxmYNz<{MACsdE%1Z9)R=CF$`q;XNuce6l`Y-PqSw%EU&p|dmP@%;8e^=+l;KLMeYssZU|6Hoe!bpLelz^p5d<>gw53AfL(l2JnaRK5Ce8G3O0m0#~L#5;S&DF8M*hqo+%{U%M-32skHk=QqZxm<pI@pO`qY&18dUDkx!1LYGW8B#;TpxfYib1ICksCeF~iUPBmUqJbL|@fw{3WQ>G^%ik0uzoqt&K?qFiLAKC%4^3*MhgVLAeNe>@n<e})C_&A%ptCU6?TJG>ijZqcIPoEu(V8I2yUwTT_>)o)x`lDGs0+g*>45cuOK4%j$Bj%<RujiSA&KBoY)Oepnr5D7(zEz5nfI;>xM35;D+kF$0Q>E-dU@f3FbE!fWT^GYPpfT>mGd*mSk<D{q3~x^`C*1@H%l(@YUt^Qa8G8heX09^o6N|ITwUL!DLsvd#8jK^$6SljwC-8x?ICWuT5QXo622h4QlHUu97MhmkQbWjO*i&*!O~x;C05Cv37RA-tQ9!J0-BTn4!NaK<22$A<ESX>3LR#Uig7~T?>QnT7j+=zSApZXR_duo@k%r$%7uPeUOFjR(Egwp_IcC7uu(J!zm&NoTpaqE41y1BxuRfhP+cFV8CIh<FHCMRJ_t1fxgZ}@#?SWZ?W0B3IgEm;IEzlYrqfomuG#iJ~EjHXaKpyW$BioMhEs8+pO<N<aJF!S&LbDclEA}iAmk&=|(Sqrko`W<qr#fAk4h-e-y#GSF$8~-FF|i@v_QY6CsaDG6o)z{!#h!-}ZYgVcKC2fl90^o(n;h+C=i-_qV7W;?OTZpXQ;TRmu*yIQmw!D|uT<GCBmeM(P{>iz^)*00#}fGDlQFn{_qWX6w>qS1veJ{{9hUPFR?q#mk<1UWy$_!E*?A#lzT|o1akZ@L8eE!m2PMzv|1XvJ=F$xOisbi5JkKx|X|@V=@}$0R<T{{{P6x(uMU>{BVsX&4R=a(<w9aok2$Gyt55T2!bpVua%o><jQ>3Rzh9#}%hr7aG<W9=3b=U}|e5R#hYNQ+pMf>yxXq$RB5)rne6%^|)Yvr1;u}+KMh|sj7QP;PFpyF6U)?~~kK1uSC4`=oK<FS26Kim-xSSHMTp(DaQGsioRK@IN(n>oS3)~nC1mz=t`R^={*U}oGb{Vqc|XzvV7o={ZT4RlsD_NLrlc>z!$AiBO`g5R;VvOL$cv6vWUjXYf&F!zSV2Z&7LME$`Nu>f%wIdp>1do1nl;J)7kO_q82y^sjpkiI@>=qj<DsYz%l)bl4u9>d&vSL4oZ3+YjZLKOgy-yk<Z_gum_^_^IQ;zzOn@LclARCECM3&Wn1;*2)qJx3zSKQ8M}FTdb<HFjTz_EB&_ntiBWb2f>>u!2L7GY>QpjLHNOVJ5Qd*xa~bVtbCU9%yIZG6oIeP#Q{|mU;t6x62zbC|^sxJtt_fxkEwooKDGcaV&#spQq<C4~SP0L3h>RSYVOx1ZT29iUnSo2#3V^97?Ecw#5MvNyeB}N2fgF@qRr?>NgvOEt!4C=6`5l770WKU)P*@+8++2hJfU0Q_sVY<wt`3`1b>5U(M-OR^47mN2TxsHtt$E@CRhbGJ-l9UBLr=iQHhH=#QOzcMtM`6pZ|3w>|2`8IxI<eGN*U8UvOD7;T<Bh}^+*A{i)xGlX>l61sx;jx-!-qKsbz(ownY8G4Gu_#_+}HLvX)6Kq5fzK5*~2mN``F1_*9qlRcaWlUTn!rYN8m?RCq5lx1eHX9!AgAqn_k5edi6Dl9dV$HzD<REL^iEeHaA2*gC=`bFzqbA595Nf<jHWakuPxIP=>B~;bqCCgz{8iT{Iq~plz5LTPC>f`)HxWP`fj-jbk&v1QEeWA{3L7Qf%P&FYpTHu)0~I8lE(Ic&71EyY$_o|%<dKaN<J+Id9ybPldg0ehV_rIf!6l%LJf)%Gxs-T4A~dX)$>}v{Y)pRC3dN{#_v7TVVbVLk-^7<Ne%QP-Pq-Q@G=&d)_>0+=OfLG~WHR^C`;<ttyR%n8pTHUUjF2Pb29#v2;0%FM&6jY=V&+g-ka<=-LM*H~STFNnC|w~%0lY8XGxIP`=L!^5_oYz}U3?R9a?zd76x-L|Ghz*KQi|rY7J^+2)3)6S+}9~RHFyx0l?Js1S9!gpu9NpPV@NsG0TjY6A}BU4h(;z#ZRh=!h)1F@6H?yb3+)z}tpDgps-N$3tBBbh!zZ{(z}F+~=r~s0u}t3d2}dqCkb~-wIrR;}2d2`Xs0K+UAuu$E0lN*C3i}$tKt9{XFnIq09fb9D4MGP#9_=j<gc95TAcn3ON*2b`xF{mBu=>@tfE4b8R&a!9BTyX=ABJ)3H9=yG1|<*|K(#P?<%dFcGbmW>5&SlQS&x!O-9}?k2>*o%6n`%v$}k@8h=RVAy;V_Ww^gbbJuQ?bFc{>YfF|=29kKioG}YjVO|X3nqCtg1SkR1@>1Mm}zjr(~l|t-x6gy&gebQ|BE}AC@{G6Uy4=0)IMY?pO!8-@h72GY!<`4Xc{B`{pE0#|E1~y290INO6>>JYMj%m@!kikZ-Hlgn^Rb~;wo+*N&QH=N&)Ssn>9&E$v&Ok#aqAaOwDGUf5G2%Lv_CqPU*pann#53h{lMmX>L@!_aRi%0p7B8B@%EM5CVswQuBPWi=a;%nE2=IKVX^kPsQyToqJIE+j7R<6A)r^|?wE+xFz!t|4yNuA#kc=YS{-lK#6m3D4ngUc8v<%@S19`T>5?s*XmV20hJm$aZ0YZ2mQomnEzVxmFQDM4;IH+Vcsir8S!vX*nKqmjm3J1uU{$E<O#pCr8Du}H_{-_{ZHdH&p46~j}Uw@(Buu0FXMB}|hKJ$32%VRa?YeC6O_Altp`knmMgtoxj9~Po0<qMJ3eIdF=RGtbuPwk!=r2x5p_7d_`bFqgnF(chY6v&-1v?=}sVtWIxOEDRMA(aZSL$Va@|AWA|*=)@y!iTVFK~ha}N4kn5YBq+kSD5BY6Dj?;XJf3xv`BfI2mpuyZW&7b2Xv^XeqLGQ(l>Kyt8RdfU!Qu1DIpCG1micQseHiYcYJ+mYFGB3wnaW!YY2(}3mBd|wgFeuhVWP>0mDB2C9sxxAsRCrD<so~x3lq3oHo2^W1VN(KwmN<FVczKice^yEx_AjFt6p!PT~m$aw$uKfBn7v=#R?@|8mUO@=pD4X|o=QFQio|sT42)gN_Qq!}v(R<UaUkXLDn?E)mx<;;Bw!_+rLs7V3s2pVD|xIORijZpa}z2AZK9KCAbF0DY!^=E<6EBZ93MO{NKuM-o!F>wD{i$&=4TzkV&cN=ep>)NSd!L&3_T`A^^q0Im^*$X$gBVY6m&$_bLt3tr^yU)9;&`drq$VwG^NLMYq^o%T@Oc-elVAn?s<O}4QSY(KOu6%u)jlsXWA$_P*f>q%go|E-m9o?v+4<r@xMq{MOt4Yzv;Q7GIPErwm-11IdC<mIwepc}RWcz9;q>2|fC#8#xM{rJ{e8zGkb!&rn$;sSRL;_b^jm{=_m*XRJyDG3i3J?q$E&{dJJfrCKk9ohm@#6mC-;Wip9yH4u!o54z6pc{eL5Tf#Dbq$uiM=rlTzg$o&6+6OiVnWhle;t@SsaLS-#vnn?!aAxsam1Sgwk6))%Qv+?S|k^`&Qoct&fZ$7rh@{Yt?218Wfse_wOf>ZBgWtY1|fgkW^zP2V333}y%)TVUJ9cM-~83Eqan6dV9#F+3HLaVB-}y1g~^iL3R0)S+u2RXr0R+_%2dm3iQv+=qyupSqC_9RZ3w5$SFp;26lTowp+e^sXS<b{M-c;NMH;98LN5nEL!qL}oMMU2>@vR%bOUpS>TL~LFYqPNAJ3erdT?c(e`it`ddZtQD)7nfhIOd>w1W%4oN4o5Z6muMVGl$ZT8)Cwa16B2V={7FalOg#u&^K-MHV9W8TRdw-%EoxoiFcG+lA)*eOj^+o2eG;FZ;KRTF|JXZ<V!2rzolb$@twB&kIwo;dCGm1oRsn{!3-e*kpy#RC9r7#w&$NND^HC#lzMhC^J#DEs-(y5rjK11caju!o|HMu=ef9Y)8SHnea4L*m%d)aPipf_X+o))63#Rxu`Z6n#>*jaZ+T}FE14)VHF3jIg@N8X7|P3U%KHi7GO;pXm!pJ_ZQ%Wr2*-<LB|jvG!ZY&czuOi4g>RqF{0<7fMg^*V=!jAQD%z~?dR$Fw%79QT1c>_4B_7_yU9(yPpX)c`D>(|%Ux4YSn5HPi9B?#nwHEUd3l;C2uMi4H+ue_>0=D^X-;rW?K}IvEZlP6<vZfY5~8^V+gu6zJAk2>$^~a`f!5B1n5Uls39Ml|ftSW+KmI>LCrGOW_;%1QUV4>?M?G|5mL}YK81dZtKnSsvI}>S3U)aZN2FxxSBtlBvGQEn6lisWGzV}~7W=o7`4`52l2Q$~~0`@zUmYVi}M<Hi#S0ufg@#Xl9F{Ax`B3--Df7D?yd!qTEy7CH#<jw<#Vw}()C{QL%8+7bd=}g0mGvdovvD*(=++t!&0d}|yHZ~`LG*HNDM7YI9zOENov)X1*%RZ<#O&AiwqygUDn-T`fTSG1?@m!>h-oQ3{wv6ULwFG8%@K$!`fms|#K;{&QdoC#a7VZ8iO!*P@O#lpmwMr7hGk+u4)cxh0Q>?2MlsRMo%jw=eCIfhwJOaoAbDxLF(hYXhJP31C;@%!w8&cWZ423Y%+rWKsaN95FAVP;KLN_n&N2qw@+)|s~3MPl?f>nfNTmkcc1mQJYC+qudzZgW$%y69YX#{G{@#QhN0cCQK47kF1^gO%_fvvb+g+m0#<3%g8@`r3(34>=N4M?WC24)SzG*>=MbLT=(K7ukum;|&nF_zek(7!cy^@l%>UCerM?Gu9tTrktFgEI@6@yh`;<ML%!GG7EN*)h0JdJU}XL1@yL!I#`GI1R;vcSOt>!nnQ#$j%CoL%Uyo5K{=Gm_L)t+X=a(-nr)%8Bu)e_LYh(zi`A>>i$ot;SQFHe}8RofJz{k7#{ycEB#jo+so)>i?<5?IFR@`p6t@)ZKn_+qWC2xb+Oyo;5^+JnG$dyv0l<Eybj_QKe$lv5SsZeEDK4pU6%&x;D8)tozhNuq+sXTBkFns3#4sL<lZ3}h4-X%I}-9*ab9}y`_1OOo#Xt2z2qa^&2geSTk4Bu<;@`v&$J@a`N^J%hwwEVC0s6r*j<SRxsPRo5)SnQ&<~)OIQJ05-$HfyEV)!^*K{>&+H4lx)rO1LkBT2XE)KARg>j8gYw!%j(Ds3yf!MV|dCE(AH-e@fixkl5%nA&tUpa5_#7-e$!Qi&?zZ4|ufs1*3g@POY5=36zfoO}6mY6qoe)-^H`BM;7YjnORLB@emX%64PY+ZOsdBO9v^7Z288n`)FnfF-2@B;3Exmap1NRs<3bNP*z{~xWxBR*Nct0;-2;P>joB*0Xm@;4#tIE4no`=HM3?EA@T874^PP$4etT}_WIcgWs@<i?e1QM?f5(Mu^NrsP1t3nbXYEp9B{daOiGkCN%ls)h*N6${cuI##a;M1=vlB<I|sE=U%c31U4a<yi%VJlLx?bl?~7@SJiFVGTgj-#jCxMVNOMm!?}LXg4F2GEw*%2EKH9`3qYh;xr{jj79yn!%eMib9Njj=IO~XLoB=C-1>~~mJ_fDJ)xNyT$(_3TRM>U-Ea?kIxD}KCJ0iTdyHWG$>fI$jMHGbcea68;we>_Bs}Jo-lNQ5ht^mJraF@V%_`xL7BeujH{T)Agc^zTmL2k4J83tv0ZxyE?xCyeNw~dnwUyT5J#jdvRv9{30Q~BK4Z_!`Cw^{)oX=MeJkwQSaY%LMg{7<jKXJ7|%@EpKp;a$qIyN(3qCF>YQ`#7+MF+vyI0UqOOgp-z&b@Ul<7||{2|t?^<bO2~(S)t<9wmO9=?NHG912iQVZH&W9bxeD`?H^i&GH5gxP6l+bM~`qw1zNjapObJn7=)vkNW8H1{i%Ho{X-Eaw3=G219%l?&-{CI$w;mgyV}NF3Dw?0A~?#gP>nuGz5@@8eGnk?}zJHW9c=3?QU4CQ{EU9t`^{Z)8LtXE4EqU-eL|bzp=#)AOlvQqfOq>G<A#6B!GIm`DbaEn6Sdj_`+enA60!9(N2tu)K9t$1CmdWV2TIIT;at8fqdn!pB8?Ge|=FwB)II_xx&k8m5|1y%02&HwtyDnWWayz9O}u@Dou$op78?#ee1TJsLLcw2_0O(u#|cfDZ|FCSBNP0H?|h?BqyC9DUbq)TO)nTV6_RY{O0EGG*v~Y|FC=el?gGpe=!pONe&~ptt`kp4bU#I>>$hMq*|=uqshUCJ09141Wa^`t%l={1hl|}Ze6`Wi4uP}FAyJ1t1WKl+W@gOua+v0(S~A3)CgczVGq6(9_drM^+{1Jq8VP&CV}tf!LBl>kV!-{fwvmJ*cT?cFD2!4q_cXYgNn2(G(~j8_;ibjn0(Km1MKXf=lR2d7jN~xCJ{ANDC8YQ1ugp7+A*%C?OkL!3kQ|*(cEUMWM>KYKEQINeAh>Iw4gY+*if8sb*^Zzk{gQ9vo*wRGl%!y0*%p+wOBDQj}QkC>STgX2$o4Cm~NDW+iipd|EStugY=pOM;LpEPW#-a#<|;8aFs={ZxIs|kh*Kmib)KD|5QswGFd5ECBAWX-{`f%Ck4#zHAnJz1JabE3u-2{aSVV}1B=KXe5D8bFH5r5u@TdOQq!9)?5y?z#(7H{=cz!pc4O?Vlb<58lY0JwP>A@WM)S_(1flV@5uv)wRe3x}i{D=g6@(%X(13(_)~N?nsvDDzVX0tODSEyMWb*;u?}TKpDmyNnRoIZNMksw8jQ*R{H46O;a7D$0D(eRm{Jht#I9=CThi9SM%x*|H*pq^0@U^>HR%QBxeYs*yT~t1oPA(kB%8<?t_3Tv8ga_4Z*xjkU#^`!`IJ-0&)*Q{&tKr(DTjR8)3R+w)7Z@z4)dv7`ucni_0XYhA=gBOpJvgQds}fJq$y`HhFAI!RszGe8V&KqlX@#xVItTv=TelBM(5bCk74oU}wOz78P$lp{WF(9Z{jM)yye9x8+hBVy5AE9M{)+pbvWSw`;(G=vMOyK$ju!YQpcZfke<k{|h6#`{+WBV0K9q`H6CTJ$P#}T{q=5CzSNTn}egcQq-S~*sQI<Mhp$%BchgPg0IEgT6hZa@tCqbH5t;o=x|NcXJhjjK@8F#ZM`cd9!Lz;kd88zG6SP-Qw!ym_&7p5jK+x@<7JIq3dWq5c<G~#N|JA(;WjM^ydfp!{UV(HYL>EDN0y9RnAkZ(h+;KSSNO9`;((Y_}&y{vCHe^G_xDJcYNQB^8o8K76=RC0T>=2Q+~E3w?7pJVQq=PiiqDSv&7Ez8Vio($ZL=>ERRP;0PQx~NcVV18qq?i(NZ`ZF8w=6amASphmN05o~0L90XRFt(%7`?pv(Iz%oMayH>>W-~ihKdb&Xw#GfC(q_{+ReF@YUaO^ja*$8dV(rZQ+2h)9tn?;>n%cIPOQ88s;pU)`sR1g+g^W_x`MgT#-ccEJZ7(`J#uJI^MQv<MXLaN*33*`1t}am5zwmZovc(b6w-3}|3ydwghVpY;iUp?4+Y>bWMx06uI%xh`g%ge$>xO_(i@?A4kDOs6C6)$V7EJSMP%bm9M|bV*eQnxjyDj6EitUWHeob>wkHA>>u-83^fNbhsOtK-S8ZN8k+auI|7-y?MR?tzf#dWUp14dJuCZRC*ZcBj|Vg^}(hhdw0-7s~!G<qqZhcJxE^PT9!pY-;OOi`G6%9Ne-5^mfs<#T3MtUH&gF1!IS0^jdfs&cNxju~`1OhvK5tYo7!Y+0X*_1JG;{v>PPfo!a$Ue(r%y|tH;_9@KCZlt3Ws=AzGCb%U?`7xhomsf?0zLjkCP7k!9uLc`qIN!LBOa?P7s#iR!&VdC=Qjko&#vZzcaYb-l8v4ZDSk&oa8c?cuW8Yd2^x?m`_ya5Y@oSt(Fi&v2$jD;0gcAE%BF10f|IiB|ko6!hfz<xbSw0^!Y{w0i;Xbin_^QN|+Q~Zo)CBY|XJEYp1;l)N>Ou>}=%dR61eYI$(1W&p0Zh-rabzxm@ty^_B_a_Fm=k3tP>(m!3~eXscJ<fCV988<zf2&50RmXU{eMjU%;3fY{&qQg(1dPf>E}s;Bg;bY4-LT4I+0Xbc#M$uVh#9pXEIo|+AzEUzf6k}YTPNZ5TGmMpFlE(blGGP|2Xts&=)L#-#u?U$aMVwj6!K;<g_fR(1#`sd4Ucav)^R;9g{^zaB|zp-KR&Gs5j**IZa!#a^lD&aQ9X1^it<a6jzvbGE)pN@DeZv^kp2K=#ILkDwgNnA{uP7P@_bHP%CISZXvMB6485e7=a@g;1hx&B@bpj&T#fpK}%mH|8Nk!tk<`c+Tog6_KP?DOd&!Rrxhtf#I80Ef72-Ik8S+m&0HR(P<$I&x-%hs`Tn`wKVKt#1Nl)tBmSee5?v>;(h&~nmQB_l8=}-AiY6@&*7H_40)@&xz;J<b8t5q;P3h63wF-3D^8Yt%BI=$CF1(F2&laqsb<sE?DXpI;POswYU1?h02x|Ps7kUL49jH(NM!=i&WxOZC$1J9^?%O-LtsUY0Nv#l4IFfuOggu>F+;>Azi4eAq0+z2o=k@;%N4-H2w;CO+^yf1XL{rf1YpKTK;frqS9jKwwhu=~&amEzQ8C|#qI5{%so*bgcI>OaMmx>}ss&67S^GGL(@d}nwt^*1?aM?2#m|Pdpvh9V`;Sfc_Cq%ZPXj|8;2ZElnH4)|#E4_em=+4>YH}j8ulMe4e=sjiljZ-G|1e=SXqR01Pyaqmms}dAv@tL<~vo^Klero?f@Tn!84@0#?--d9NYt<6E<j#-q`~*|-aW*SW4!zcM%2)pPJqrbpT`N3WoGEEd=#tZoZ*G(v<hG7DKN^K{9)N7Z6X1fZ2^}U7en}buAYY>rUbCkp4!Cdr_y`kcBl&Uy3J$*YQ~KKzNM?fhiK<*c#oEKS{(u&jEXn@n%^QkSrP>LP=)w9fOkIeL)r0VFC#Sl60J9C$-%#|>zbD46ZLGXalD?{0zww#@HcAVd4`wy?Bt90A+O^t-xDlRP83!xH$D*E4mlZp6q@VjU!_E`^p>;SBi7BeOLLs{dV=h-DM5Z4g9t^)LPw=mmC^|M>$-fPO&{P?s5#kAfo)K>LEaa*1ngo|C-p=5sbLkwCrWvpIG?r3ECiMKV3h`!QZlH&bHuaVfUrFB*4kzy%aw0lCRAU95^1bR-=6vMcCAi`4cI6v|mz-uHmuS)C)cTFaYn{j>Q867D&;c-<TYel1Cdg+4yQv{w;D76{G-^G6f}x^R`pmp8pLdHewVvjkI=^6jOw)@4R7=BcVCk8yvO(m}vX*2`KIhaJY;HoRz!U^aY|WR(&umLa%t!&rHLKi@&M5_eboa~E^7RpI1F#^e?1j#lwZGkLR;oAPwoAyQ=pxa}-!<;N3rtmAIukY|5eMfD%2K%2ra&ODPPe*@RRd1hoT(nQRqs$UGYQN1PD&ore|U+r&3@FAKSU~nX@9#T$qDzX?+8$3YywPP=+9oBI|f=EH_n^jvF+cRa~n2F*DhTu8ip|QQGook=Zb)^HN?3B=V{jRNpMIaTptNM1aI0gLF!*r01OtSinDP1+0*C{3xI!+P}%S<jrOhsx{$!MReWh>)0-Y%__M-W{QNrEi<c3!y`FT}KXVNM-mHUXXd=UNCt>4!jw_TK?`#@PPci9$^T2A;lT(rOY!JtOq5Kz6q)s9|36*XDKku#Nz}v|R^bc-Zga_I=ZO}~s94@5(hBY{i;&u+*o)M}(nqBxh(f#{49<Y1JE1<8bK&^X4%{l#`lo({<Tt+jOgEtb!46yM;esq3?)69)jYDcr-oU4$Fu;i#p2`Xu#{g>t#XEXpuulfM7={;m`NDen_5+>4E5-mc-B5fL8UdiUOqJDi%xI)VUs!~X?rroYEjrir})~;nnN<Ltht4J&IFGLihFCsY85N;`iEHx3V%lHQdutdP5{U{37n`N{4JDzB()^2#5CK!wI+Df=E8Ju(LWxAc7MAE!4PAnNEmUhgumzstmrPa^_uxtMnXgr)B%*((JyCsuNHpRiAyGPlsg44XQrw>Q23An9)2*5U^ki{H5XJf-lq&Q~wo)<7EEF=4&9AKaR{#K!cie9&BXK5UVr<Ekd9CcXPkG#e2<q@E5n<O;$>Zf8pu!#$awePz0a7cAHVC+p+#;eo=I4O07dp$x6ccht2ORC**`ob`3UemGYNP?Y9dZ#!Ph@(GPho|}aS0u{T8_8EF=a>c%|K9wg?+?-y%VoNE(JbRnB+qVZ88Syi1wLF%w@}l3Zf<*+B<EcEt-_#D3kCIf&(^{$`Hjy47!;RsmNA5(yYA*N=Qqz2$JlzH#@oWiNv)COj>0F>>KkXI$aWb6f%8H&(Uz!xgW-OF8+dA)ksh@2u2M3nE5&Y_0X$Z`Ag`Ngv$1Fq#S_Fh576%aCkq$olG=?d>v1>w@Zrc}8@<kUC2L8JR{ti#?!}u6J3j5nkg{k>g#;vy6c9Ay@!u)17FW4((@qWg^=~dI>;^-BInJKm41U-N@-E}}cr-K?Q4@k~^cV5n{8AYxdkK~_L;iFEU`U6E`^%1aMUTw_9RsU>eq~rGz(j=)%M#U|pR9S&2~*CUg&vT%arFZIhL8wfv_GL4&-@0@T?QCCjWnNyytNRTyrl&P#>!3nQ#$Gmf+0`yoUjM8+#lNUIrx`D?wr<2^@k0d&=octm}f*m$+M$akQaFBimw&A!!!-o{qRvTi`T9X_cK{_XOLyiIr#VKDOo2bYzFv1Paj_?rA~!8&2237TO=;?n$Pp-lMqaL{`_j}7=WV8JSNw@GA+vsd#i)@<xv{8JXUbq!%$ejusS{#r4chy1yh8NYD5cf3qru*f)7@}@l24w)@}bx<S7q8%-*mAN|f<Um|_xfGmm4X1phOV_W4I1!5>gC?F5ImR`j#CA=0E+!RSAz*`KG<iudsQ5e%hd>Hx`@I0J#p2zK{2;|*AUOCiaC<B+=<A-2SUuLr{7Bz0o10g{iS3Q{5j@IS;vTR9AUPt8yp)oDjuqUf9R);ATt1ivE_CH*SgItg_`Q!(Dg1yp&mmx7Q)r(tAZd`NE(T10K=2moUw6J*q58{4kK2-c&WIa}dWBggq$Haarw+LO?`wY|!h8!6igu=m(J9@{2cqTsBMK5RqHK2YSV;J3igqvk}CAwrdOTg3pSP*1Fk6W-txQ&r;!-_OWIWYY^u?nXb$G4avZfCM5Y=;fKxA&hp37u7eLw$WN5Tb+tqG|pq>e3{okSh%}q+M>cVh>XKnB*l+C6eY6H15uReoQEFsbzD)6-=r}d;!5D<EvgI*t2n-LM&gkiR9_Ohj1&4Tp>*5{Q*YNEgxyAaosU(*+EGYIh&j9+P>EtXa1<blgg{bo^fH%PJ)ZiatNS8{PYc|4{<GaRyD~rx3fIpj7dF~mK;Wj~W1?E;w2Gv9dDK;>3_dPDMwJ47;<<pcw!wlrnZfBMDCBwO6Y54qr(_!^xBCbaFfLKHas?+zV5qQuH@z`lC`;zAATJ^-V)1IJW}<Xr7R}lk;J5+|z^H*1knVw>L#;qW&0Fk8<Bh(ehO?yjUnu|F|H8Gmv3?|*fKUj2YmMCEsk4-dssxA@ujClLk7{+>$?%p*T$)ljy(ibW+~X(>Mx-FkF|*f6js;|3wQ9gf_4z73de5O%C!hOfo{-ka-lB(V>dUcop)L|OOar@Ja1qQ(wM)=41V_I;NYj~|NNQiqf%Nh}%>R5XW;o}ayHXxr?K*9-_nF_dC-l2Mk`lg&xLlgu)<j_m7JdFOpxAn=(ZGEL<f{P{+v|zZl`^WV=#v6*bZSK6^9_;`>k+;0GjHto^xA0H_Vbhi7AiDVMWmKl_dPw0piBXZK6Hi<y##q?&@FVvHy@e3R8sLD3lJF45IFEO0%AM|x!BjS2lFO{uhK1S7}Y6E7M94_pY_c}m3Lu|x<#7k*)#R?f+pw#XlNzvpGbi!2YR9vEWW$dp!^S-R9t=uamNU!6B&D2b4+mGQK&rkYbG(NwG}+dX{;`^BUcs*>*B$*R8OlkF16_p>-3XTZ`G9h)3zNDQfVAMw?L%T3I$;s5qoq5Aq&O@ZbjfrF{KLYkl1}d!F`<X$zcEFlqP)28A)ASf&qz2^Q?q&K@jRct;X_QtqU~MP)V%#U53<ImI*nNrZ<Q)jD_%KQxlXSHUal1T-f1`TL2X3Qe5S}L)oF>Pi)+kf^J<rSx}ZNHD0k$AX-QR>hZ}EH-o^4*qLOj<S<r!<hAPQbp%28yw(>YkSWRwsm~5{dOn9lRc_y!?pr6s$Fmv=U1-CvoDwqG9880!Zl6m<La7=MU0YF0x?r&`bxljz|Jap|GT*1drCNf4R2eT^%~B9T5GFZO;CiBt;2@r<WWp0JwmqS>WYDRk+Ne7oVK^Oww;u|akg8dF1)8o!${Bck9C2v|<`^r<r8yowCRMS_VKk|N#DEFeTfVxzBTk>KX(~baELtw~6E$Q^-a|OU`wPqStIw|T#2`yJ#YXi{oCEnhO3MnS6e|SQjlB8mCvWl`nM0y+0g^0paC6DX?w5vE0uPI?Q%Qz!`Pm~(?MnnRAceNEqV=J`$u!fvu#A`(D0(JG3O*|{_tX}jm@D$_kvj3;b*jSjM5)PJkq1EDRL1y<a-F~oMNgrVboEw#;Xe%{TJO0&!x9BRjkS!Qg@9Wlg{~#!VS900(?pj8-h4@?ZiyxUUovnK0SyEuffs6_^na0gg98CF^dHE{w22T%Prns+Xa?4cLcc@Va)w%#NY|u@N5N+Z*-$@29tFL2JPNm{MUg@~EpYYgZl_tvDIbqK?TZ8tI0Zff*gOhe6Sh$1V|Pw)l~J;N;*O7kR=H-<LSBminI-=%0w?JygwDmT%<byY@O2$gBaexFT<O_FPA5hpQG9yIe48N4$xLHC-nFFNAJi#hw1+O4pV1CMM?(56Z4b5<@e?mFS1{Ye8()Qa^}ZE*mp*43^{JYKAr#l;XrxW50z$}6nO|Sj9YVxZsNp|xFW3>>pHAju#7HwiiaAb3m!u<LiPqK3IcB5Plo>Hp5$jCheSC%1eI>5Y@ru^FEnY7VFHL6)iP{xwLro9cQK|afcDqFB;=>e-$92ncljO=N*%WeI6K4}6VXl0xInXw5rhER~T_CRfO<q`sih)=vM2kDpxOlcx=KhfBu!=M(p)6i4LJLKX;iHFL$$$V6hzMNi;NxeOOF|lVj*MrMJd{fQFN?ukc;h<vDN``Q7$|gp2yU-;Ln<*1S-qpNq=FIXmKXu$dRA$)K^jND#+US}shILZ8*x=O%2<{>rKb#|)$Az~2kf@8U}Uw0R*j*6wyUo0qs?r;1guvW=iRviLw*HNbvF^fv!@*J?3&2y0Am2AF0H@aw^t{PY#B{XbG~}v3jCE3PE?$S%wzC!DqyZ>w_YrRij1R>eAmF8lJdm<<p}f4p<UXepL|p4==|No{;@dVzTDJ?8*U?|7Y#j0Vn_ehl2TRhO4}$Y8dv(>Epew1*IrsaZqm%~XDSer>PDMz83`*`i@^n6D(Es67B*P}aQTX;1K_wofn#%KNmoxfRJW$nFD368ySN3d#Es_X<mMwt&5yc4M@vxsD)BX4$}wreaJP?=s=I3cG<BoFqN`v@%)P$&8;*4sz(j6C;K)(Aa}YMtT3%%F2s3QtwL&z@Y#<|L=fK7_6Q;O>ry2!0h0Bgx^i|wI)5Rt)+NSjwQZdLookF;&?IVU<pN$=P=~;xMDdShPF~sddS@R@>G&@4oFBcWr;1I82sk6|{SiHBBmT2PX<>Cro&RmKch7Xy1yp=r>7H0sgd+rh2+849O(^vj{3de^zILr`H@2wc&_@-gvAMYe|fAwFqxr@B(WWnNbhxzM7&#)b#nq(DdE8w{AE$w0Dx+)+fJjjR}4>{vr&p=6I)Kj@Fnjbj~PLEQIp6<rgEExuZ^0%6@oMT{;w%}yMjRrgRtbalP-U}U})Tm|^X>U8XdVUi^P-B}*t8j?GWgk%<c*=kY;eZh4w4sr*!i)@M?SsWyn%caRwfh8>>ai3BYf3hu5Ev_VJNKo2<*2#>Mj?&iC5WG}>Te2A6H6XbU1%BiPD~G?%n8aAP~J=~pcwD#zJJ~O+1QdytC=rg_%|uukRJUN0&mTcrL0e*YfyvVoRMa;r?#ay(IO`E@MvwpdOCz-aY)060O`^}T}MIfolIOhA|^CJi-MaEj7BetK1sL0c+-9l$1|+15C`cFOR{T8kyTfaDSj*)s+2+VBXki^lhk2lnqXCqsq<96-?jpIy6eOVT~SufVsxINhH~esneCRxvr{_ccHcFKd9(x2*$o8sFLe^V^f9wo)HaU(X6))-*->_cS`dAT01%UZ8?Q||(4Yt|X+XR_LAM@z(ej3L9OOszN({waNJ<;)r?{;JCz06XPM|A;aT%$NQHD`rJOYJ|k9?T_!U>_qSos&e+uW4O<V8F$MaGusFK$p;zn+<mQk3E{f&=@h-?h+Wo)c$ubhHr;%O=o3;bM%3*jz346&5(OKbqaXn{jK!G|5u`C@zH`xj#q>@R<tPYq}5Dj}3picQQD^dqZ&0=H%%hI|Umo>=5->yvtMciRoTMX-%pxnW~GD{p`GK7Q!;tB>s(ZY`ksC(#{O1ZCUwu89kEgnA25z&0lykS`*%Hn!7`>pA+>-AZATLajtIetL?oow}PzIYJyo2;6`W|W_NtaYoo;t5wp$v)41Bowid^^hOH%?fN!!4bn7@Iv5m~W;ri<Z0(?qq0#D+B$q?HS8731Kz=saD*s=?pl>lRe??v+GQgXl{s#Os<z9vM)WFg@jnWhVqY^}HDOiw&gS}<TMYP5>`^5s?C@_cm@j;Qd*64dqO;T-QO2d<Iy|HA>gp^#wl8vL=DBV-Y7vxao%Kq^E70(pJ*Ada)Hm8zR>C^#*%jQ@&iDtOWiCLoFdFm4M8^x`)n_u@FmQ@C;hJ|zV{tW&7i1Ag`#)YH>aD*RATBw3PvQh4)l<+?9oS$bnmD~yz09n$|4mGX-*wvS38_=XYTm_vOcCmdjf-J>UjaNuwpw%n^?Bm+BW@?sFyRU{2Afi;Xu*lBvf*m9@?C~`G}z8XEMD-NH<M?udmdAw(>%lSzphd}}ce#-DMVkdi$FHw#U7oYKVw170?rcgXY$d<GjZ9tj=+R?z>oHkhxv}o~m1YEONN!AVKl@}td`IHh1hL`7zpOFN&-Z9|*gGulx@Ii2yftm+`gZ*X_@?tNb4IVbfdh{u}0chz-iJ72lFOU%w=9Hhw$D21ajcoi`d?%RFU-ldHmFp7U4p}&FU2%_ReEtA6TE=g!!eKJFP_l(F?a{5nei?J2i|BGJ1<$aQ<M<DZit0-{SX58QXy9O&IZ{!)cw>c&vBc96%T4xeM{H*g$u<+QZp#|dj5Cr43}yn6R-EnfSBy9TAHGN4Y!Ld~?dGt4qes8XE!Wa-x~U&5F;$6cy*PA9;8%eP02l2xFA+Iy{WRA&2NIa9$)WzKFHUvk*?}{3=|cAT-I6y?<aY0A4+Mh@a{{v%<acUPKRv7qDxb$@UEh$z>xE@FXyo;HjOk;#A3kXD3}FS#*4ZyipSUX!5AVQ8<ISy43OBvZN5O_x%@%P9w<5?G-F*XscOltn0fL|m%TOuRVY8081st@hf5C+4970gWGEWA#HZz}T$SAd)6xmn&5yo6|%I)TkhgO0j_rYtQ3I4;lb!APY+V?U@tr>AI06y}FiC-dm6&Jndfhwc%2|z@`v=e^NDkgb*CHn^9K9qj8{9|oe#yal$6D?gg<~VAh9NChingW!(;QMvC1wFdd!$Ie>b_I@x(lpu4{Ty3$2efkB&P)G}=kEuxF}Jn-)gAw|4^yGwN>l*D7wwC!u>-=BtmX_{g+rCgJeYY&7eAP2$!TtY;72C3oqdB{fjK2WNA9<z0f<wAcxUvKxSAV6CGLv|&h3a8c3z3jI+wh&&>cDJ+nXRu-}|v=sWnW4$drm$BYLtVq|IpGvf_HP5n$LNKVZaT>#q@oeTO^cm*t<jc{@!n5rgcfqvJmQ59j+TxkVoK`^(y>1&@eh2r8%w@OUc-dRre`A9uR8Qy9k^8boB$YqXtuzlhPD*BK#w_p4gt3U;~&jOHq&Oz?xQwSjOa5&Bw`Tq#p%Seyk!5YF=e8>>{-poanhHUJ}KdJq!Z@1@^lZ5%r|Azx8(SC6Fqv`_kxm^z@DDX-t(XskCeh05Cfy?>1mzWQ+C%sBI7=YGcPJBD29U?Zew;v3Y9N5Xv*!<D%4-b7c$4s`r6R*TeA&@NX-3Nnx@IV$LUsYd^HyWrt1B`CZaQ}%q_JXM{2Z@;fkRf;@xu;zh8%T<6#ulGc!KsBdS1~LiBkV!Y2t0MdiK5i^uvybLL5Zm1MqLo7w$egTdo8s!Uz9{AJph{Da(p6x>{n9w@@y;dY4^HsOuSS!bJcnqNXe>E8VS+zHH4h%5jnH$OID@`y4N{c4d&SM6*#PQ_Ebi-vgU$y;CJJ?_1V56LqN7N#|Lswg4rKi)`B+WK21PhR&rddj5K1wrUh+~0l|!ieUcH9*(|^RYK(8bCxC-imQLYw*yvzBa0+_+^wPp4u=4maK&h7v%8WC0TGfT1FW>?dqQ35yW$#%*SQDj1#tE6Ge7CxCWx~q;(Zt%j}1P~NpFRM#CYLTJzlN!|@U#On-0BxOvSPGEFs&r^5Ne#dVCS}#kOuORuQKa<9Gp<&rkNo)du9VB@Uipvz?w}*dx<M4SqUz!mcpSa@YT<vmqbd|f$hE^yF4J8+f+cC1|F%9>u}>P4U48{V8)A9xZj3(c!b4J^y*PJd+&^-IJ+T-xUrMAK=ojo^>t_+&#_-53vZ%Z?P=ShA2X~YMX~|DSPu{?2LtZ)<XpBL&w}p&L$o@wfhmd(h%3G#}&TeI;;^?!w8ub9f9xKzTRH8<*9*b#`_K3%pQi)ZL1d#2`zJ36LiWA!PQ}8*cyq_<@%IEwJ<=o%IS&9^%JzopzF6~XOb|0+1(AzpHiTnXuctRXEgACI;HH=1tFJQz`hzA*6tjIUzCYTM?bFz#gnuEqnss%&jrb~zK<016KG%Vj<SwRAt2kifvF3Yt|Og<3JYnuH*3Hif$GWUoVS;TJECUXgy<8V~>#$6SG2`@{87Cfi_&m@c6@ci=JS!&8KqOnd6e8IP0&XKJHtSxvz&8)H3FKQnB*saP!*i9yTrRtf@?yS#+k8uUK8JdV-G`@^mZ3uX5DnlrKz{RRkqJjToBkHXi)W;6mf~T7^U=RN`)Q8^*fLdtStsvrk%Kdt13}@_dev)7gEi^Eq6@v*O7v&y+jj|}rxWKxp9aJE#{nwidL)1{M+IV$`WS`Q|>*&4)_f>2yUWcLB+O<NX;nKQR>P1+ALwZFW9%XzwI6A&ct><E%?_N#btK6%{oU%ce%Qm%@O%TDW;u6&tcTv_=l9&lCeG$_{hS{L)Us|Kiy<J6$V*3(w075K4tjy?XPIGO7IPGD`Ymjwotk!>jN*@mwqHQIuMI!*n8uwFn?Yh1b$p$3^MSEv8G%t&fEBJl%g45q=Bhw7t9`*Vpl0sCya)wm{mXSu|4OuZI`-Nc}`pcAO%{3v@nDQkP2Sj`ksn8>z{N>t^4C={L%Bm0+i1i>dI_Sp-&dwZKJ}NNuf-yb_2~?+9ZSTCOJY>$t35zkV*M~-u=0E!HYJbO^k3BQU)*yH(VeVZ4*BCh0=$YbD=N9^)rJl;m0|U51Eda*S0>M&lBn_gwzZ#ttT{LtC30|>qGUT|bzCWrtdqjLNyVu+|CS5l)GPs(H7@lyg0Eq>dXv`W*wc=ICMWv8AhYiE|26`%1xQ+N(=1rCH-N7qkwjjZ|?mbj0QzJYW6jJdHD-tw<TNiF2{}x5_;JGTm7VRU5HHFW;eS65&{46u|pJmFNM|pf2xmZ7N^XADCmbu!<8nIc<R03=Sn^M)#T1E)~<kz)9X=Frs((1af0;*)FJcUPCIi4#h?Ifh)4!DneT>#piF)L1W7Rkr=IEW(Wcxu6f5i3t2Y#wxLph<7-&&<)b_@h8I3uc|EvZ_aybHgA{3H@_zPJ`*j@umYDeppQ8ApxUH@M`A<$ne%+rxK-z7*=Dlv^)h1G+5<jyfxHdk^P`7qyB|}TAH(3SV<sauG#J>RcU})NPzL|#P!=VNWU~<?0&VBdSOMg(ha_Y=-5fIG9=`z&%k4`b=z@@4eWe-B2NF<b(aa6pv|$qt#vYKrv3teNnAkY=qTumsDBR|%aBAb$7J<?Qs6HBG}dTY)u4q|pV;DY*=%6?wznXOR(}EZuBB`BmzyRADcQ<{NW-^ng_bwfk3&6(u_8PRm}z*&>csa2Ov^MK22-VxCt7Cs8zCx@gQ&=XC!?d2uIgQpI8pa-7`H6xJKk4On6jIDjY2exTO;WH%`d3-i@by;RB*WSZ6uC^_*#!{iEMg2VHb{0!(2;}g*?YyJ%&gl!YQ+Gu27m9IMASF$#DiAXXZ6D-ki`|Uj0J0fDWuvL8Z1*pEIHR#k#F&|6nibjqaut^qXa=8330GVa9JVy1#5qnA)VSQJGcAT+T*J;@PGm;NeIz(Vpb`)PY_p9)P2$A+}r(gWmo1w(WAPGmE_XL53nBY|n!f=&YDz!+(P2PXR_@^a)s<Sz6lwS5~tZ;y*=o0ICtA-5iU<8%@UOyA$Mg{rB!uP`((|^Rxfx5kIeO=HXakx>Y$_vJl*YFS)D$gJHguqB<CSkezgLf{r#wyovs%0`R@p(}qGCQLoy=5Xr$iaKO-IL2SC@-h^Fk_rHg1Uq`xb%J=s2b9bPJlyfo9O<xc#q;M&^R~v}OB&^QQFh_)%4YY73JV<loMVP})WG)-boH}N+54{`TBYgp6L*%<vvUxHxTp()ZkPcn8|6Rq>v}YMq0dm4e>4J|2n$A4F`?N*_B|NYaIe+6WdeKyyjZ0`3$8;5NBMm4H>`!JJ(DetL^r}9k#aWgGrc=)*FezvZ(Z*r&<U|+)-y$Z4Fvf9EjH<fjsVT7+Wf{-8QfwB);!!b5g9oETWLOBe#1!OhMdF6RD1ZOcWFMCM#RE&jFnZruV>BL*UE)*=w~GiGcu((vdr3IJHQ8*}J%lz8wvXr@Cm^(3e!qtFri$K~&&oRy_3<7f3OuU7uY6037}NbM-gI0gYMSE}7&_7c&?AIvJw-`1u(((a=-A$P#vWJFwh4RZ1?!-cVeoHgUF5R2L?MZ6OVcMG43MQo3)FF-H<ndAY`b+t>Af(+?7WmblkbdZ3cyD7cu%;)5)8zGU4ADy5Rmksh%VUY6xH*O0NzyVBwDAl0Msx}H`|8mx3dJYczZIkpO|4+^jk6N0)7=W^l~^fulK-`P?*KymF+u^GVKgzY5Yciml3AlMAgQho*Q_2?oA)>vXfq$$_28CNdpJbz#@TRzG3}t&JK8%a1YfEia&WZ(5^cvmBibLa{}+&MZ>2Hj*KU~3;4zkU}9y;uJ8Q&+p(bX7nHU^*|ReB_<Qm=U!8N&+Z-q*+^)d??>~TB--$7XJ7{wxSYqPh@y<#>)~@*QzB^`j12=LEiM349NGptjy#4bH<f050D~DN%b_a`QU=mSR-)9y3uZXqE#|8{UIQXIOvuZ8YK28E3J*6bdOAa9_BEZsJ`(%OI;KntbM_HSP5Dfs-*ds&)F^r-|6G<F`3lVE}sE5upzwFE`F|Uz2PA@YDkW}%#?4xd4n?*BFsO?Obhph87eRUhn0?znQ?p%hI7JM||^8#TTi1QW4H*Cy1!_BGzsY|RAoPzDKHK|8k<<icMoPMlEXDtGW8?^NFuU8uXfUt_C=4Q=(cxO<;2Xs=TYmjm0sAj51Syobd4}7r&98!5?HKx@xx6n2-`T0NxByMB;Qa%6*{HNZ7|J3+Hoy5z0k+6Ce7hEFNg>H5~Z-|I8;VIfZdk$eM-v#Tu^ha(3!~h`WL*Dhh(6E3(0OS{LMlnpU)MF07vjy>ZVok_{-oNM1j@O}=v0{ODWxslj`vIe$#^^cG^kMO?6OqSRK#t>X!;Pa1EG8ivS6m+n7a-bq)#S|&4_%O=ZX-A0Mu>CQc}EB)f%ZJ))S?7MniH#Ei#kNi|9U9;S5>^O{%nLnh%gybY&|R_K(EL-ss~lxXo(!{X`*HtJ=q#=S{P1PM%WL-CCVH@W@eFJQq)#*4K=)%D3^pWdo-s`;#v*7<oRSy+ZxV3HQD76?7wOay*$}<>hISY2?*=xM!`@Nf&ucn*a@)@m*(b|z3C#|3j&0$`GJTYr*QL!$5Ei*D4NOdE;51(M5a*(%L15*917cJs1$4;pm<H<UH(SN<zgwrOL74v7Fjb1Suybn%ePhxIICkL;<m~x{BHWrgrOCxi<R62LubgjsY2+&6Wu{}=eH2Fn(SR8ZJ(C$%wln;FTFl;gQb~ZMr#0rx$;lPBkmPRGlp<E%v&yzIkfd+XSAz32=fq;$4l^S!wB<HjqtF#CPpw99K#+Flw>z7`+=cW`2913GtKb4Sm3f{tza+?Bupdu4An?lPeG>KtT{4dVcMJ}R&4P6EHbtt!=?H`B83MKn!z|AA+VT7D9rN3p0ZmW3sriD_c1k@fu7^QT~zIf{Sz9nZ65HJ#}TO6R1wBsWmgQEi)ONKZA5)(fd`~lXTa5S`Pe5X`Kxik$eK|Am}l}tMl>`7c?>gp`CId``{xAt6NS4t&L;6XEsnpHrA-y9Bgc0i8nSm(2*1pwi@^7SX|+8HE?~R=dOLW^0Zz1jXx5@A<vHnna+c!c@nT-oslQy#DHtt_?Ct5);gvs>(;&}<HtvWlZLFBnKnOBcvO+OrG~Z1IiDYc+Pl|3Z>Sihs^v-TT=PrqO)X)$g_QC&+0gDYB9qLvY6DZc4DKwAE{)UE@V!ex-P=Raki|_vB(m(~_XvLorP6G7n_Xmr<re~Z%cEe63M%zZB#K7(*<}qz(6Rp#9hh&%yLDj(8R|3HdBzKA0Ht>(1W-_~dq520xFcW7!=_<r_6#NZy@&aqibl!y(nU@Y(+Z}pYa>a3x;B-BaFv+S-%&tw4FaA?#CoAe2;kjMloQhkhLEzz~`a-drbHcz?>+PK+J4~&w4fU?%;=&~+!q79$!gwL9M^(Ky@-&xQyCG3RlYsg?Q@|B+7fG$Q(cvBD$qR3ay{~^9#(qnS<!Z=f7HnpW#lt$4q!raN%%8q(T>yxcMbj>I6=i5*c<2s=)5{eC$b(1~-6$>Gzhg+8wSe0fD9J}{@*x0<8W@Dys3&x5ID?Z@cZ9+$+C(<w8-ps*?%Ml3@rtPtD{TDXq&Q%K7jHm7+mZQC0Ha0H?@Sl_+pB_AL4wGR0GP)l!@2E|E`V!-$mqzHm5Eo04C>Dx^9sR&{^;v@=|>)jl1sarF9<bc=<+9?jE|rVBDozBq;7~0UppgxdI`t69ejjFMUhlT^zJytUPv1}kRb^_G(G_B;%@ifTB-eJ0A39m$WTB74qKc}EKgx9<lvEuZ&#yUB;>LX^ByFTY21MFbYl)5^a^wRikH@Fy?=Tmg;gAM8<6Mc6BZf4X4o<the1Tt%zGn(#_6ly9KD5G!uGtyaMkEVH#y5Z^PJhu##xhcHX9bPz|TGioi!3i#sDNCJSh;Zy;Nw7xP98F$pw@P!0}~+u#)_OBL!@Hyh!<0Ua`M`gIrUN!~)KN+MZTvm{2l!0b%^ov0N7Kq{XUdmJ*5*OFtv8+XA`elnGpP6^4Fn`mv+9=4l=K=U7kn$J0Q^)+$HhMx&0Z+us2Oa3I4rJ1BPSuK9&7cG{GQnvXH?#JmbK*@@#K(T{pV^mleuipxG7x?d}HKzYG>@<!A5!}{9}Ko7Fr#CmtY?6h*wW5>~Mu0bjn+<V$|mB@>=PAc9f0%;@Y_C#Vy&HIK-`XIeCpKk&_VM+~YJfnK&xle1NJO<>syd?}6eb*BIeh!~004v;>@9FysnHw?C=*Oc8{y!>^A`iD-+si}PpBNBCs7J+e;Q??5_Z&VKHcKC*s=E2IVTtV5oXDrF*sN-JwV(QV9f88MsPj13`!1jX459DG!H0Aro~xL!x8hipS0WV9HsSpeZC;TvIu5YB*1P01|4YH5{g+IlzsGc-pFh-D2iL3~L1TgjbMOs2kE=}RXlc@&3L~C}DI)Q0fJ-5o6Yf&Wi{exlPXB|bb{6Hkh`o4)@6#^`V!iV<toEo-zp7Y1<mmtl1#S&3oU6e+3P+3O3-<W9eGM5s*QiY%phj*zA$-GdM}TPnY>@#jAf)SkfEXd@yk<NBswlj*27%ay-X*a)I`_VCyP10qF}xRjYE(v?cO+DPN&FC(H=WkzIIY)iBv!3~n`%AB>ohZH#Cv{Myy=xDulaer3!&1JV=JnNb>o<wT3;?1xl!}`4n~eAab>kRJwmY4oL#iBY4D$nB_ux|6q|n1lI#gekJo<3Bg4+yPay&}450=gFlmlnTM>VrTSQ1xV#c2P)5^oI+E-)zbV7-dO6iDvk|`<$^d9`OS8SpfNqk8p+o6AZA;Rk>YfsSnpUUIrZd?wg#d%l@>kJdAM|#lb8cDLoizDfFyVAPb48dy>(mP9VtPIeUUl&(EuU>ULt3p~9_Cp#DNmDJ|sAmngcr6(C(W1+@YTp}tOuw{A^G<yfli6&5U6PR$heWJ26vub1h0JVcbo`&4Xf48Q;OrfhLxJ%r3N5$9s2oweW5r-M7R=pJBV`Uqkm$$dnkheGi!@Ds=yeCdZAEa#Ev5|6|2B|M@7cc@jsTF?tej+*#j1ro=5gi;8D&c+D&|B-Z;2SrZhE+;bz;|!u@-RD+_pw*6pBFV{k<_2wFSK;7JNQA`E-}q69d`337deY#L@$l51hl^=MAU<>gtU2S+F6JS|KL0v=TFW(ET#*b>od@Z}X?T(6f`KJEF>(_jX7>P3qOKUQ6b1ve=VLh#|kH+eyzef@Hk}h9vj1ZT0`2PduV8v;D^w|I`<vD1Lq)H;sN^a1%9&3Syq$peg+hg?O)(-N${t6e!7+-UYIbRCJOmfiNeJYzvod1XMS3$->27GQxirpV_SDSs@+B(12iAbe-Mk8QL#(PSX+VT2v0`E}=?ac7f>*;7I}8SF+x*y>;q}ASlmwnfp+DIsBv>VWxuMl^1S0<37HY@TV-|MH0vZ+WqIe^(2WV&#3pSF%ENvxRLmlIDZ)leSMpMfa9M;g5&+7+bZoC)8cpX<u-Ijzj7#rXhF?^hC{zw)a+2&gWhglE)W!$AXLaL{9=^8FelLE!ecJ+IjTS_y#c^bq@u#M$)AimKO2O#XD>0^B!0s}MS)ZCut5&$^_Mty8Z6a(@<zg95^3nmX^k2Yu^oN`34&=3M?<h382eJshi2?Qf|x*RM@7{lE?_`Bj)k%x;#@`_7?@c@!5$DQs|$GlrXXR#L(N5!uy`XlbAWSlj7|>0uf8Q6vyEvRbOwxp^rhD~-}H!CB%+jdz%yK#{)Sn2`3b%?F5&Vrt_(XV1$oJl9{)5n;DT>k@@`~hGR72a*R#(LAfOR(Mg6xup&10pVTP~I#O^=SQwb8%9D?_a+XlJ6bB33*1FH9)Bv3&3LM~Tn%Z+SZ!U7h_fo>m@YHsyd^hiKX_Q#r=cd}%uDI@6Vp$7sEtb<?~Pkffm11l%MdXXxTF%-LR%Z&)3Gc->;H^TRSb6+L#b<`BiRU1v~Q{n{+3TE1qPE)^5rUA}*7fO!hzZ23=vt=xU;W)@bk!`0JIbHdNs{f<bD^Ha7X=i-HVHuI~7)pz7<O2gQtTM!v9m!a=5<xWwgqJlQ*$V#xEAHN_lf$VirpP?H`uw}Z4|#_E#(FGj8{>b27!ygAFYUt*0_x_w&A-?E=<xApE9{0i6bO!xkwX%_Q~3mB<Y}{*y=lMBOH1Cj9Q97g=~)X@J05bR^10Mt2@V*JU-^)#-_T{Ke%$kx!L?*S+AWi;DOxQtn!VnmH3$os-_u@zz&|3_C`R9TadS+;Lv%1l2=m0#o|TWqU=uN_u6AU*ygkHj+)#%1X(L4GV;$}p8!ad+%4fV~;Y|d5YxF`H9Ld8NNmvSVmt)klVj5QKpBJuM%w5_CVncWBFl!lQTo6wHZr7R3!nF+y<`zAHn0Ej$5&G&WGQGKwOL8C<3EYQPA00YB&R^rn2~9D~YeMcgUmnhoO}a*D(N25@^h8XNdUGvS$pDh!e9nP38N{#Kiwo|yZKlbX2vGmfW{)O|n>a}O9trRoJ8LwfV&A<lpA9c&s+_~0?Uyz{swE!yt6d4(s056;%*=-Y_d~5GF2?|s54_Oxma6uFl2+@F1)^LFxfL%$leDoyEWsdvKWyGpFS_5SjvO2fwv`@pbo}%CLs&>kk%#GVXjx4;GSS+GK5V*zAb_wdg<>E~tafqpP45Kq(O&&0Wr)RF&kR&v1X>ZBbxRRu1F*ij)_Iv<7u2xx)pnU?CsyRkhAMk4I<?%zpi49~xQy?nxCv?am%E`>7Nf0|nwb<Big=T7L}Je0uq!9-)K-FWEwcEvNJG@ByL#Zs+bmHY&83wjZ4tPG48Ui`Xj*t-%4P^b#?2Znz!4r+9haaT28dTJ=4GNeV@Retuh+3fLIKZVD(q57`BLZ=fy-Xr2szBbioaE8rK;p<R42w-Rv2bL=MMl|C4CDy>Z2e~f<h}x!{;RM;Ss_9pDurffBT$qD~S-dXyIykw~c5%!DYq>aN29_`OcZhu!6n*AXi&boN29s1FJX|iV4DILoCk<LASONk+KRogbpUq&64E-%D=2KddTtCt`)nA(HY|SMzJmobZ2ScBqp>R1bP7VE=J%^hNuldxEXliNFDQVSWNOmBy!m02l3!v?b}zNj{dWHQ{ZP<gQai|r=jRow0{aQk+OSp%Z${7g#1R}2#pwHgD}Di=>q2h+X8$6Lz_Gx4yn3iT&f8!Raw<Jy(R42$Q-;dIsi1)1tS1JI-uIwPN%exKNmG~5mj$^xImRL6WC?K`yQ&(X(c)l!Lb$VSe9eHt92-9;s+V+^Z8WHXl&@J(9qTg`+PFk$037N7VoFI)HW)}1mnX-ZhA(kvND*98ZLl?YU!cf2WGMiPiS<A)`ADj(_(-!%=v(EG1Dw$F#mpO9{ya~Qd9>#{P|eidkES1Sf+=q<Kc7F&vtNBs9<5yY8`R#sG<Nt3Vo^%COPEdBy~aCp~0VrwS1s|u!))><Ma7^J|zn4xoSPMPQ5zUR+;7wZ7XX<nT9IrXiUe2cP!P4s&>o=5h5fkDk4l&Bv9ZAiN}S0$cCMGp)cfJ`R==IKS<B(-eO|tKj3<hDo_gvBY$iShR@sLPOFcp?}sG)t_O&p)AsjZ)NsfCh;&#JQ?g2fh>JHiA`OuS`Tk>#9l^0JaMrtS?by%IYpsbgFtpZwVj{HATB|&W?%uP=Bq|j4t`!<!8C9(untSV7HFkO&G}g(8t1Js0mSgjB@6=&6Hq|BodvZ(gHdlb+5T`q_>lMIzdHJ$jWo6a0*-GSq0Fp|pArdMZ+N@@mbX8KMav()W78dItA;u^z!%T334}3sAjP6Zu`5s|qE$rvlZuq~3KgAh;gKbu}1|npCErJ!>U@fyRBRRgtG%Qwxk;?l)?_iq<a*QQz;vCelV^82x_m@2y=R#*nr=*^_`=se~E`!Im-0kn24Wnm}@{&r}qlC`+ShjnW=OV-BaXL5M{!=QMmFfBd1(wFaQK2|RPOf#aWA!vZAqQuNtcgR2e^N4>QTlv#$^Rx5j_~!A!8)DYOxUJwm;%FSOyI5>TpBd^_@JJL1LJAm6xuB2(>~iEcW}_2`a7(Peo<G*)dyN1u6^iW@f2A{C9qG!UVE*Ra4-IpSG_csfkPJ-4!Gys<9jS(-8BRu1xO9M@euFSYAuC;h%TF9$<UzKY^n;X1T19Agm&{ZLJ~m{F#(h8?o?@TX{iaLo;p-6vh!y4Fb7f-NvXWd*i@M(E{Q@OXuVJvTWg5FsXhzUYU~FME`e0WLK=4{FoYnOJ?vQz5r>xYD!BSE8ogu+t-=LcLptPB)e8${E7+^5tyZkI-NhP6ttyGor9p-zgFzvd>bX>x%cX8mP%LB^z-A+{RM3{<V9ZcgjOe^S-eF|ce?L4j9IB-Xf_d6Lbk|0zX)6c}kXkP&3d1ZKAS?vp0tXK&3!)Zjn#kuv3E*=9hFw^yg9j2kfw(|2p-!gt=df2@K+GIc>t)&pRGl!X)d5tS#=$u-r36wblKA9HDD;3og!CbRUq+FYi3OZX-rq3-zaPPa7wGvi;3hx-1Q_t$AjlwX7?5)T82C%3BDD9hF*jfX?GJ+yd;k&<(m=eo2~L1P2EGG4;Npo^G4T@GOh5)2#Sm^n^9l7_CKZ7MDiq2Yz-Njt6lnWLlCY%=Kr{pnpm4|;JebTS2td0qX(3>WnyAVQEj*7?{g5fJe0XprHiUqfM9MQ$kdg=`5R^$P6HW*eDq8-eQkg)?n`9qLFQb&5N(>Swky(UtM(Q3q*G@6%-!(!)1kpq4@g42iq1Vt!*d3jF?>z}IL>!w(sdUZ$e){}&XJMl;sr2XKJ9U~xP~O4#-x0bPovd#*gc3eleafHiK33Tj(uZ!kIB9&Z>&y6P&kA9D55o84?0!-@>RwN$?p>Vkt}z<J8@9*z)Tiqgz2S7|vR%XIoQp3nxc{8=pSPTH{^L05j33>}Dc#(_ppPLZXv%Ksoc_=ElftL%a6YB)-2J35PS=z&h4Es?8RgVSGG5HY%TNcvY-TewjDi33sEi|ZepQkAsDq2Vsn))0;a=62*fFmmSY~RwPoojN?pv)*bUK}_s>6g$mwRZ<S<Usv&Wbr0>co7(7aN?GRj)&n;iI8Y$hnABAG$jg9-5|E4((UXrP_+CNQ@Y^ljGW{olJ|)FR_cM+U0O!raPC+H#c1_)3X!S5l^7={z|M!Hk<A(lxU=U^`KYJ1mOYUz12+<EF%bjS{ijIbPvKGX_b(OsG!IuTp<BL!Ve-UEPzl!Hc^VtNmqi;N%-7D=rdCJI3*cr|BG=#`RIK4-E>Ni-cri`chf<{1cd+TRK_V?PpAEHMyJ#HeDD87kMI1&`JO(P4$=qTCv}HYK6Megn^Zzcr9T*<qYYz}?XO=>3ZLlGE}Yeny%241!zkRVtTqux<XJ51RE`S^=BXN(2b)~g=wM331Xn;*B&JDDnu=12MHtl(3J0UiktjMmR$c`@lssz$S3R2c&~S({3YHP+m<}DH$Y|6YyXsB2GT+Z*+{!i2;u;N?<ZGAi=Tr6<+bMh#^T)E|!$2S^>nmxktg5$P8>+35y1{{A<~f;&$SNZ60}CXu1Br}6jL)!cu=79nhzKAO8dQ`vE)+#kOi>^en|#6(_(?V@4|ClJb+j3sklM`&Y3s@0A_Fyqno5-GRBL6nu+7miY%5W=Oi}E+RWlSg;Xk-;OM*b`TzkVLVWIPs*a`iwiG`mIN7dg}lZi8GfT70t-_H1ST7U3ObZiBi0u%+EUc44owFZrE?ylC4`$z}7_j$0nVXFwQ49;$O11R~myHNWgUEn;lNNr@1Mv_A!k(Mc#LzZ=y(00!wz?0hO>=om?B0gAARWzV@YLP;Q3kxgQErrR*$e1`A5sT^927J#=_hbV*=RSfhg<)QbB7p)ZBw58%D1DNLpgfIFW)PAI#Z@TODgGX8hfqplCLNT(%=^)HN6|L@I2Jyhge8=hQE2uM@A*w)J8#9F%cfI7ZDd-ohp2(4%Tqnp8@8HssKZ>X)d$JrqpIqHRFFCWp`rr9g$1ORc(bw8kX$h!dbFSnf@9{O)<xfow->M<xHC}au*sc!N`LcTx@{G-80{iS9k<na>KKS!%)8KK78mlz2L+ao5(x8%X~VyZ)Z(vI1GWjOnS0=v7Tk?qRc^Uj8_zkp^xhUfbZ`eTYl8e^APxIhW`>%a)<5hdyJtS!uvPu6<M|>Peo#dhPKnf!v6?Ykt!INVHpAc!XZ}5fm7=PleQh6F{3K>sBo79QU-M4q!Qe{)`C`3V#}sb7+n^#W<-x!cFUR)9{6K-R9A0+#7_CH0iP}Dq1!nPl)xK3T9Dlmm6yqtRnWEESWub~uI953@sKz&OVA-1h!l+18CMthghtyFsmx)Iuv-T3z2bh7FgD4}BEUE)0Dut9-<KiA()3qA1!@%e~j=W<ZqrB0rpHJ3M-yA#09BHVRXkwAr4i6FkU3T6K?-~UbjHzNFifPo=SuSI*%G#d|)FZAfT!uAOu;2<G79<PKO4yO<pr}v#h<N!~Xc0B)t9qk3+L1+6kuGnzJTL=X8V#ma42F*5M%}fsut}kdb8#|t8D0%qljY)@oC$u-ApPl*c)c&$SM=x8@}})#*BZ(Qm0-rT_3uHMag>sal?0&&Y>!L%Wupa$Hr9eSHbO$Retc|H&}J~tlB`gqx;Pw)Tp2Q)kjpn?eBkhUP+7|=<$6;oVC1vUn~jw7g2sf!V;4*nm0kzIBYeunpYGbNUmKq_E9e)NZDj_*vdPJceUE;0&;{Z<wr4BX9ipRyaG7*x_t>Fi3BUK@oE|>^cSSzzFc@S=VW)$^ylZdS^JD!m284l-*GZVH$M+L=KWoMKl*zb+v)@yHJb#<=^!bp=W(R9?U)-Rv?dz6uFV%d%WQ~Tl1~SGqn(eK3G=-cCZFD*w+5gM4_Ft_$UZ+$8v(CPGUFkV-(xb#0TG%Xy!wIe!s04X>sSyAK004tP02mxNB$9}O(O@Xb@<h^n6aolR$_|AHgT+`>h{Pe90U<(-LVy8*f&my!0|0l_lOPP<N}fn;T{>IN_$1S`N_5y5#-AQkrs+!7s~ad>J5fOU%@0E{R#OTZZ@yj*X?<&9ek~MPj+#3vmDV#ljOORqp}}l`^%u1~Ohd9SN#?MQ4fYXh3$tz*Pz;pgdx7db-dS-JWrs|a0G?_%tK>+Zv^tl9|Ixp3Du9jdwpU4JqvDyWVB8zwl=iMxePC~-L6d#}0Cwy}hgDBvU(e(q=Sz+K%EG8@AHsPsx?pdL?uI_Dj>?Qx81-!esa>4}B0>RKaUqW_Pp(jsx&Eyoquq!JkU~&>aJm|JM?s5zmy4lIgSZkvu}Gvs+yF5gPj<YRM>d_srcjpAS6UY^$NHdFoYccZYWyzndHQ@53&F}9@CC|hoskWgZjGmb(u5y+J{PbpJ*`vNFO25C5(*}73XD(1NFCx!3j=$S-95K%FmRc2#*PyU#&DQqSbr>7x(=J1b$~fMg+wARBOiz<%<ZPj0FU1e$8oqD>r1m7D{ort5m2fEk>#$j_qT6nCW2|X?@(qI_tuxzW|4@@>rW;1-1KF}n#S>xankHfgBz;pG-nU>ULkiWxMUGAPNcJv#>^e;jujzeH{@qb$sL+J7;N;V4n<K+=%57(x-TFQltJk)8*P(<QwS}aaFsctcHBuK2ImFC5NBe3ONv(76;z^xrWtjNp;cMf`=94@um=p`tpE5PCB0{{$(BspLR@GTgMu2&D>`)pYU2wpaA?dr`E-;g%47jCe{7=g$J5ID`Hu3>r@yR5`M9Xuh#-MW35b8?-M_nOaV9;HZ;&SQ3a~2Q$G`8D`sVZu@wSd~C<8Xgn!Z_)^%O$-D0KJMWgYmX?4_{BLBpeP8R8Rfvjt^tOSK@ZWq*W>yjB+q+k<T~-ivjDpn?`#k+vFs`3wF-RwCAXuVws^kRoU4(r+Z?Sm1-6l!{+fc!F~EhCqZ06y;Tn1G+10d>Mm_U203-pap`t-k5>mlrAJyjrs}9W+GB8R~uA_S)w{=dRGNhLzbgg4g&E1hH6u>1hWR_8-u$LB_@KB{Ms}usq0~2C&)T3AEIOA5IclI^^JxN-qn;{dMK3(n8oe20qSo-bR<!x&v2e&upyqDfC;B`_#yyH1U04vkGZoQaUx$Yh5VBRNtk`6?yAtO_-`!^6aE6!*Qq8`WY=#51UOMN%Bo2m`ax4&%l_IqtC7E>!IzS0QrhG`&jncj3`dAT4ia5rGnSA1ONh?M7F)SXz&<oXWiqO_rb#8iTo2I-VQh|_8GhDo@~C746<zE|aZ*|A*kf{N98jKxdp(?5)DQ74Mxnt0yB7_DyXILpa)KWTSM#S9LM&fth0x-rZVO>YABE&vP1L8>RB>Tuf|`1XRf_-bY7`@zI*Y~8EM%u^Z{nX~v9rH{8;1ZS6CMiP$xV~>oF(uTXJ9J6plWBFdHF4-&+1s#coG~}LB|uEl%;D3)q28Mr8Rq`vywZXI_;Mgxe>IZ0BS=o6w*|)+d-5xsn7>#N4akNU=I~=pjW|Az)L3tIbsBXefw*Jxw7a(e#!DOIsN+Cl{8a8HnS4otQ`?7>0*@oSR5#JRN5DXy1$mlNr->jamuW$8r}>|k|n3D`76XEq^OnKYtveA9h((fu!3kr2863kzQtATO*rxGSi)(g&Ho>=Wv_nr#g;jf1?H8QID^`69;`$|>#<k7&D)Hj<^WFOfJ3oC%TbI%bx_TLD0qkWax3Mf!w8!2yZ~H*jnP<O!WQ`Jd-~sB5>6flD1Iea1F40pN)Se!XZyB0zc#Cb;G+C(Q$Zh9IDXzib&n7|l5Luy9$BWo8EUU&w~quc%HtYz<+#{4os0eGY0{9NW<0K*ap8`WVIE?oj=BqqoorHD3$NJUYVOFLBHAs0A>=|YVcb5_kHn%T!c)VWEDe}E%M?+J0ezCW68>0W^|4-xJ>aKHsD1hb^gghWQ*CeqRy%)L{j@J{oyK=&*~HI`I5_^*BxRHu>9Ub$Vr&&di4Ge+IAEd-7TTV{U^BXcdb9H31fx9_TTu8@PzCtLVJ+u_@WL%5E^(DR4NiH@)G!+6(hRY>7fT2t5I<bpp_2+G^ZAJxVHlLd?nl-4VSy;wx4W~c$~u>a;xHZf`ws{R#E^PGJd(?$?l8-ZoB;q4FX2fNksXHh_HN|t?1Hnx(Y$-L+67NG*@Z18#^|ny$v?V)LeN#@nF}Ba?JWfW%uGLl+C0v9YJoyNep;O6xKl_kkhOB-WHVeV0|~o*W$oak#k<58ZwS`~g;=8NjIe=xFNFIvTYt*#AlO8#h%K3dAJKs7zs!Li32E1Vbk-<HVq+p=v(KQ-SFk`U6_-h2G?dA(N7)T<NXGReBBU2R(+?@sV!5q_MrSGm5D2bKN{H&vhEudgiUS)UzR>@_b?o*eh`U-_FQJX~|2W?L%SA5!R{BX&4Qja&=oJ0lSv4iiVm!Zh^^i=$cIxUbpj!pFs|D_|yTJ{o0^%G-UBv>;@dxWj=TFbnvZ4|}TC)yiSr+~y5@91C>xPeP&I%9%zBgqHRLgfI>%7a_p5txfXSJgI{||JID_&$8J&7v1vaHCFy!*cP5qq^SnsU|jde+sYChe@x0)eS-9Snx_eAaewCava4tx#huX4W9GfaEeJFuAvZt2tB@O&<6sL9r{0+I`5kTy@9T9VoQQ0`GK%j=cbUV^r<{ko4sPXwENIFmECR6?3URsvGi@aX4MexSZe97g#BX(&Dh@eOtt3aKlJxS^$}4D|6NV6OVGruoVa%lOh=`)8RePM@8icV)}f<<A&^knkB5Bv2~*`sWgNW`xenGMb}$kYZs^czkc_%S!Hc28*s~43pkJ*$o`S(E|RM5y!v6B@4ZT5w136fnv4LZpAm9_Bif9{Nh%9%fe+SztlA|bbv<&55jC4*d#sh>JwDmW0G6%{@4DY0h8}z5TD&Vl98QpvSn@9f*QB5=wXo9EOPVb??iLyZsFeL|D@CGrCCJj9TL0`J39sl!7ozFohfsHKbg+hueA1+~io`*_-*!<rJ%J-BDnnm5={(h*$`n<ymUb#o4lmZkh50nI)U^5IH&2xey=%eY1`W|F$zVsT*hiZ@B^wxNH+vV0HF`;-$0=fy9>IJgX%IKxFUk3g?IH>?lxTD69ePSyE12F~OG(1ndU(#lY?skZdw901MapfvvL3s~G3Rj6ioV{l3rD2Z!E(Z^NAdO5rq(nFdXB=dn#Pg&5`bEk(n3#QoyCC?4{1C85Jo*HcGHj(QU}`TF^K<N4ZLUs^fa38$rQ~TC%A5wUXAP7sMa?8m5D$ApoZlE5G^xj8GA}OfGXQkA~>VaP#?Le(H%ttC#}3N<k?e%CW#et-E_zeo}`vF&ZC)r*=ZeG0kQVg-1!!Q9r+Ue{hB`nSWnSHHPCVXn!4QoX;%hg7XfWSnWY#IYFPg@LYD!+36h)D-+7+a{jEV{!6VqoI2?0-(ue4~LPH$u6z4|%UppnYXz!VRUYgY5TMUdBxDpu@uHcp#d1N$pVvwm%*<g=5Oo7IVTbKd~Gk+IX$6SKTnQ4@29RX{&gSR6(Er|uC<=-953k5Tsu>Uuc88RbhZIYbF?V)`td;&Vwrfq~fPGk1Jq}Fy%Rh1L7EXeJ$FbebIM4j~TPVoPTc*)QP?9PZDbRZ4AU^SAeK>JXFP<Iii(GDXlP!>Pvda^3c15pBKl?xWQy<vkSKE>p64jT1^Ze@Ht__)t2EfeC}-okRL#Gor;Z*?qA5pqQgQu)GF<3;Tk?zJ#5eO$0@(QCLpT{VNQ-ttF{?HIYZ<m7*ufxc~29bB;fgF8{yEn37g0?}x0B{mlX>W0BldDKqCKtmWjMGh#fl_wd9_IY5+G;qm$zo1rx1i!!LY#k=wg|Z(vwn?W@;c4-VGGID2u_15`%i<4$5uI8iop?k{@RQ%j(WV5`<55f_C^%G2T41ZBLd+A?k{4q!CMC#g?S-)azC$je=T+D}k>|%W$8?R*7JTW%xR_v#HnTBO7R9xf1C9`babZ#YAm*SPsU<5sVb0&O2%>b+rxA%?(e3H4BdqtOPNr3UKB(xN?ktk~s;Z&^F~@M+U0~;C@|#a@<Jk`Wx5%^)GO;MnEjO6#03h;#?+V|vH?j5b_?Mp)oemxl&gE<m>0`yzol`TmX6%_Z2uJ7qfH_eCQCct-=%%qDM|76k@&^YPKury{PhgtU;`_E;DMGR^UFkDKz^k-*MrGlmaAnfI>&Hq?CaJHw<e_O=kn1=d|A9On{(80X*U68Mk^Xpq6~bo=HzH6|s~YU~B8~6*PTzzb=mMxoE`f(ZK76`PLXfsymb19$Dgf|5eyBJY&AlBKnPxEnuv|Bs2K9|Y<pgAS_r{$kBJ!Gbptch;^@fc;bbMH}u;DN-?y=e>QUad3?Z;|w&tv$;Fk~9u{AMTlXjgrNwKHf4foxPf-Qx*sZ&6#o(hDs-5qVvx!tL1<$6XQ(e>N=Xi=?pCEM#hjH%*3Mk}pRJbIa5V0D$CC$#&mY+sL=@4lYlRQS6xd>dd>=G6-Awt4J;CPtShNuh0+GF(o_u_IQa4p8VeWSD-IMse&gVM15MvU0_*bHVL@^Lbbzq7eb!>>+87%$L?<f>Vo!xVHP#7Kn@=iE&rXHgWPyYh_C{8YzP1x<&X$|0juvh8|?+=w*ss*tfCmQj?P@iQ`MPTt;~VJ9I14$jSH=07)u4;dj{_??uFd~?)?~Txr5srakuQI*FZlSnIhk@_NeC>{_Fw8`tBf-Q_R2k`cb4Cs<`U993vVvqo_&08@G$?ALsmM%bR0ObE5-XJ&gX@ow}X6^$w0<Mxjk}JkNJpKzG%Fg7j`_hf<Z9yS;>EGUsakN>qmGEd^1qy=#@?L#nuoVmc1Nxq=hCm+=jqz#N_f(GJ(JqnUK(n+ON&c4el*d?T}uLLUZ!Mf`dL^dl7*0|G#j$^D_MS`0O9B(G#V%}J?E!c189KF)eIuu(>pp23axF`fQa$CTg+>FN`vua@eVT7kTA0iT<f=shYSG06hmL+ofo1>*$xM|lHd)*jkwPSYBv$XcOmz)j!YJR))pc)PN}S>1x{_~*fKWWBN9%kMFFlJ~pE2nimLf=rI36TY;H{tPJoQo!jb-91f&OGW=(MLCr&a|glI;v6~Zw<2<ob`0IL<lC8EXA2NlTPeEn@zgocgu(b}7_SD>PdWSv$f7AU)Tu+Q&WM%d2COsvBnqp516+<<)1#BEG-{k63Ge<{anpy5DRq5$^d_ybFwooER?BI0f;9!+y<$eh(;wbrX(TYxwQ)W}^X#50#M_a(L4hwTFEVOe#@%dRa~`vqN^%Gadel79O>`7+Tj!;i%;@|s%!6-pFchI_Fn>8Tao%7ULH9B*&~jfzAV9ZQKrry%*NwtFAirPQ0WbyBuGP9X!JVXYKQbe*U+Lcr+LUGs)api^V+^N6jeInb-(;@kUmsYOoQnWDp^T(>SYud<%SOo0f<fOVhv+;M^vDe?q;qK){J^*)BB10T5vg4S&I^_(gDXvGwY-%!&+Ei2LgM7elQL$#|GKQ>!UVSU#Ids&i1wNO^O7X42nrtQ*eNGR*lFf-xF!iUc`L7kTf>YX0Lru`y!h=Hib^##oRIJFc2>AmwOgvy!!Q`cr@2e@L%oEt2E#qb1HC*}rr(H5-R*trxL_^b&m&ZQT456um(ddxhIof_qK|QQ)tGpz86haE6WY}B*#*c-2cM4I6Bcajs7>xUSE9W0)vq9;OOy8mdd2!*?6qy$PQ?rxs6LGuPp#g2-lI+tW3!W_C$(It2@CeyTahDVY|<?TXBg0;WYrPQSRTbt-RICbDa1^5Un0TVZ?p!haKBU}hnYdcw#(2$Jvl<k4Fa1^oHd;dHUrd9(1rFduGJ68QZ1bSg@An@WrmA2{|_USFR8O|@D)Nvw#qSmR0&4knqkf14UOkBc1-JVP5@!0s(|FF^b%-M=2tYp7;n_3TFk5WZ-oE6&TRK_s=VI<(IZUE>5S+QA=k(~$+aHQ&5q@nsw?th!6yPq9BZY=Ipk*$Q{&kZBcz}{6=s<TG9|3^WhRm~V_BFWKBZFS&M>j@5kCl@7{v;C(uvT@)x;Bk#<)Gf4Bka8Bn|>lDLW~k*r;qGqJmcA{8f|7X-j)8av+{TSTL2?v|b29#TSVDVoicW7N=<i&P>q*0lYlZayNY*>5~trj)LB+TnbI_tAPcWl4XQ!{e(ck9YrDz%3zT$#~E~Ub$YUdF3~T+b7BI%F?&cX;Q%b*B|im`D&aOkHWlb+8Ne<H)MqnR;oWG`1OT7RKBhS|H*oAM(?O)9v`0vdcR<qq&s{#j(K=AHRku5bPIH#kOPRL$3qDN3KnG`bzN9<>VxVr+l{iT5%dx~Z-bu<}@4$XXMLPJbOO=>mJIu5d0@);-eobbRhOi;%JKMlk1+XTQpT#S8+QfYP!7Rlb&z|pI>lLIR1*Plm^7*gcv+^`@V3gpgfX-U(OVam8io_{HAIHo%h9~C0j7hN8mjh^&-xz;IjypI32b$M_`1dpN@C#fGoG2m8+=CYxP!IkG+d%u3kBR+ukbo^L=1ULE^~HxhQZx@aEoyOi5MD`g{MgDw;lA^3L*n)kF_yz4U|=XC=mKdOGV&t=K!08?`%CSHCw~H*Igui3!8r(IdEA2TD~?m77v~PZcfVWwuJCRmWfnpu`u|Oo<GK66_%jVhMqDsPkAeIyd9RU6^=D)sWI)uk$>>j6^hL2Jea|AC*!p5g#7H?3ZN#-Ai_wp4GH`$;!Lp?aep*`d2b*MY?)(OM`dRal?`<Zi$_;!gisnkTu4|CZO&f}KP5eYX2F>+}E7bp~r9db>`Criwev*_Gf)637cQ?gnXA^hqt{kO<2RV9!5;5|0<X1M_clXS{XwK)e#zIO2+y6_~8PlnApW~8j4Nf*fzWv}d;&z389yyQzG_k_|S*{j1ZDPBDh(v=7{@m18wv8M*(Y<Y9?rJ!n*Yd0GhmiHmoah!m!%_IB@w)?6VIXCmM%P=F0Q?L~{+pvNKbucdx<!Sdf1K)%0q>qcG&JezjWeIoiA;!l`r8N=<AN<aMo9Qc4urnX$B$oAIP=tNt_3*woYB_Qr(RW5H|^&Ybmt!RkU1O)IfAUhC}LoA6#!bqJMJ3aj&m^w>IB|Ks8Fr6Jzmbbi|RyWA*Np<fN(^ajB`&|LoUX9<Z?zBIPblkx@9_pSm0O{-4k0p4sV{~R`=?_joo#B;n_E>=zsQw%9sxpJpygD#>ZVE83@4N1A_xyi8sY!GR9XLTe<-ASP$q4{}^94dW{L>laF7oa|%jS0sLVT1)K9|o~sLQ5twu^TeG1}uO+qWZpqS4q^#R5qj&AFFs<EhP_9Q)jYuRdHAdJABOf6u#LSu0?O%*;mR*2Ytd?_;N(IN$_2d=;R(C^sEzD{bwmYT_-%T$OTdHFC{}=t-*Jfc>kNh$K;xdF=`p{(MNdK$bGEJF{sBJ7K3MzrmY1s>q!0Ez7tY{nH5wrdL1<i>o!39aFZ}o}(8Z0PY#d|_1OQ76M8x+gdnJK|n`3XJpNbpUj*#xDp0wJ>dk!If%!Q-uGBH@O%kYX;Nt@={98TqWLa_PUcH8UvL+V6sfOS(idy?inIbIQ3ygz5tq{i_ovUY+bm$b1%NG*=f8^f;I>-{d583^<KIOn9*;%%Buj*SiOIzOnqhkCTaVUb(VfC2LhOnYgAgQe+ji_CU6YTnr(MDJ>D7daET<cOdiKvZy;!@>IhfLP2A}b+s7tA$}gY3XKn7YVlyBZC;pcM5ll3=;-2;u<U>QW_gL3AS;1lW)57f@uTxtM(spyivDN+;T<2W_KCa%k9H=vc=lg>O*gcI0zd6wl`@BA0dKFdOS9OxA8<K`6;95);aasnv4L3Am{$NPs{B7%Um+|TxFIE$=tkgqDcwOt0W4rkyYiumJbXP>L=c(3ET+r<t+~h{-Z$Hv<Vs0jjY#S~aHoDUXdOMU*55GZm1ADEM3u0$ju{)%nawBMLJJrOk}p5jM>L`xO{|yo!*|a9>g=FNR#MSyB-}U~t1F*IZdiB9p^S6G%DHs1=~9jzB-erDL~S5ivXQ%JPlpOl>4tE}1>w|+4-F`Mych{n0hsM>$yH!PZCJFXalHzHmxk8jUfdokrRcXfddJ2s_>@p1Yns{g=u$LdZkW`RqqiUjFmg>43g-wx))90geaq!z`6d{Hr8$m%7litLpHof{d~pDM50thAJd#DOe~Lwc4MwDFM?tch+tlm&W+}2^yj65)x3l}m0%*qBLV<V<bP%Y?Zxf}Vtbl|QVrceR<0{4ijI~GzzTqp(Oj#I<I2A~JNu=RCMZzi<>6c3Ejhf;$M*u#j2PSdpf;6wq+2jAxhonHkF(8(oI0u}C8sd1#PDVlWV6;}BS}6YFee}HYYWTOjB}M&4a7JMeX&GRp<H*I_VACcNTwQqM35d_G#4-gD1)3}vFbEdmEl3kdQb_gi?$1}i$t1%-R|O;gSd!3@yrgH8^M~Vr5p)9FKK-!RoDWt?^r=R*#p#YlE9G*iy>FsR??NYf;v9d}Z5FPIWUCf-*;Kd!Ak!|)uTt;?YxI#8uX`Z;6YKcXkC+xQ9a;sGT77s<K?8rVmb}&j|18`Bv@U;3cFQ1|^xUX8Togt3&6IHyaC)Khd#&Zt4}ShJTt`_LxKc0l)Bh7q|6qAx&~g#E6bmDh8uUdk>m{+m*NYaYDHR?e(=^40)I#d-cBYO4@b)lffYbN_k*ptcXlEF?Ng)U!zcS>L2TqRYB2C<3%=a1DXfSp?#H9qN@c4AL+;);mOrC`!pO>@3&N;QQ)Se4TNyc8W)AiSA1I-ava?H5243K|o>}lWb-B$F}&U9}lAmZ~SKuK4u^1sqWKPTwTT)kM@i}RQpa2IrRfJC24uOTNc-OYq~?6oE0v6_IrB(KRc4bEYE7jN$C@(?3+0;061X^?q0{|VYBJr1Xn&C)WeLwSXZ1LECv+g^8!UnnSd@Qp48!ZHI4(8Xux!U(JmU2N3L+V9Ad<uXO>@ORPokZE`(oxmOmV&oSS6Diw*AL&u2DLr8>o6yQVePmwtEEvdB{~Vlj0I-u!p->Xq1nBv4hCpv)JRZ^_F(Dq55(abwX}e}}_I$3FpXh|)=cC!EDz;opCX9Nw&9F5=XU*}Ik|-mHGl@{FhuBGLdZcf3aa2e7AHca{mi1URu6$`<_W<&Y6VgT*Uhzj0wDDNsv$;nF5ar`wzRNfBq|@n7{->{`aISOPe^AC-FCbT#w;sTrFu{u!RMaKW4Q7qUye<e+qedq#QEv#Sz1jT2l!@waW#h*Az=Nb&Nqf{#_+@NPp>&OPaOuEFuq)g>Vl;0FlX-OoO|lapDJ1V;%maX$`j9^OFp?*;v3>pVuARm;6(p2rm-mz4XkA`v=)GEm^(`KO@K)9EA7QIgF-U3fs#RquX$19#Z~06`l=o~*Vmt<mnY3NJL_KDZ0bbsT65oPx;n}SC30DZbEB7D!fg6!#o4ga)@)^n&aY?Q!4vA+x5g;=R0<8|zrZV7tNJ8yg`p->VIv}FMEtO{$g7+7<?*sB5M=Th)XqE0^a1miOkgyr9@mf^=Yw%3|<uV!5SFPX)<Y9l%2~VTr3RutnR>gyuWhRfpdwmk?k1>X_ueWP6HX?kbDx%6g1L#R@XC3@~xX;!QBtF<l2C1Tw6I_b~&_uqDrR3Vc_WJ;OQj**}b$CxiYRCy<Wk+d3wN(uBP$zex^9yd5g$O>p`erJs!3FxIrnvwQpOYZKy`j+~x0b}`bM=U#W^XU`C7H+7=DGCwNR&Hf;V;_;op+5V>tLrgHTo-pceJj=u3$O;qXJioJMw@L^mQ(dvS(X8SUsArL3Q39(AuHCWfF$4+g>Y0=<Q%eZXiJK`FR-u-4<wr_3zTpm1Sf)a0i`=Qp6hx(-NIYKKv>FqSpqUdeClhX@?GOfkof<JgS)W+bl$#`$nw5EH^Ql?Jxg&BuX@&EB=th&WNDL)p{~7CZ@Gt9WEX^QS7PaDIccE<N9aNR^Dd&-);~Q{lG;w>c^w~N3TY6r7gtzB}^R}l<34Fg^%(PsU3>==t;R|mPO(xns4gGpI{h_>jY>*3|x~s<XGq!9L=o<)0H*p1ZiB*1H#5I09-cj31{%PAALMP6Ry)kBWIbTu*vJ<D!tvTKcEG@YTt1oG7wCEKJjP+tK9KeQW%p5xM%TfAVyP-U1(Thtcs}xtK8HKbzFV^)rU!EYSx!!bq(GVI-Ha^*jWyQd^hxhb>wHEgC<dRlXEy?vkn><fNkOcW=sP}zpEnLk%-DN6VMJt=J|S1M)41u>6)xQ`X`rRq?kmRM!EIgt!M&&O!JNM12H$+XzQv0TSM|MGrJ4EV8%j7mSz>zKZ>lQan*s2XF2ddZi6!DG>@{Dp}r{A$8{%-M6#}n051~34d+OwRk;%k3WVy`9rH9DV?y(beq>CB>Bh~{&U(=FoTQe7B;BDq2p`mmqkWk&cm|)z0$-7)m{LCGT_INBn2mf0$FaT<;>_Bc2yPTT5cIU~Ia2o5h-3fyhZ7E4Hexa>@FAonaP80Ns}Q^#iZ2og|5-U3EHFf`afr%}M?e+n1Q5+Z_}>H>?ir~_JnN)J@}FUn{{*xZi3C?#OKRzN;T~g>MH$i}zooHY!^6W_z_Lq{D4#6(vUjZTY+CYwQKMxE`mF~+?3&Gwv<;JzK`snZng-xMn~dUs*HwDfKO~a5-36%XFe!@yD5zUGE3vtQ!Rxmo!zdpzYV&>v5Bcnz)vknB1r>ER7pUw&OilbVe>xU3#^sD?xp61(1VPSHeE9GZCy(}QnO`o1`x|Ayxo2>7$}wAPXk%bncS+2I2DgHV^1O&P@6>IHR%c+wUr|i@nH2*aT*sm&?jZ;JJq`oKqF6g2AYyS@Fhpoq31%>GtZG(`Ry;VyYW0JKpqR%{RLGp1kpUuU?Pd?(O2?0%R<CR5<dIH*?OH3zbj)T`Us&?cmU^4vLq)kJdOASr=g$zP4#;YC8Fx57q@+)R0Bz$^w8vR&*HDd@I)_SK@(?9Y%M~(eLH$Wv5u_8|fq)?djL#MPGRj|lcHq5zYx~B#PGgpHM@ING`u*Ed+{{&1%cMf@AoOBYU{hsuT6O7W8d3zS*69wU0K=gLOIqRSP-RmGkayK5wZI;|qFn#T^W7K^uitD@dK;pPQ@uOWti~ek-VM^70R%`09COsQb2B$5MK>|vJ<*U4cstQZ-<<RJDiEiI>tWHN8eJ*o<^p9c(3^A0Am;Vp?VCslCpWYOm~MG@diiA!(KD^T7Ui2e0qClxrzx)iH%h_G)8kX8AU?#*s20gM+%hBe@P@0v6NEhaqYsf=fb2L7O90j`F9`SGiXukht0%h%2S=))7D=?|j2zOyUQASeS&dl*XeD6sMyZLDT{^+R+zrjUuLSdqtaR*>o=^j330D1jHHix?=Jdrw7z*#g?3@=!U%ob`!K%Q}?7<+1ST6ws?sB{B=`Y-`rA>xT54l0#wY;y!$~&J7eD<L?Q`9Q%FxmWJ6Rvn?F?T&e-9?Z8rH;3jn&P7WN&bpr@SWR+aeCcLiNzy`eoOIg(xqw+5p?b~0TcS2vKKdyq%Ycb4f-#_Nuh-;S-_mYt4!5q#6^|Utq@J6z+FQr_G=+TN$k3)1y3GSPCGOWG5;;yZqZQc?wYPHfZMRwwAL4S0-nj^>eN2QE~%$Tf_M0kU}}jf*3KtTz39iq)PO(-fdSr&{_w}?nsOtgFCAYJiBYLJaBzXF|E2BSmT7nRV_T30*1jua8J^dIxZ%u3o2Uih$LPv#7?=myFt88fFfe}nZ3`nJl?$&CQl58V%L%kISxMFx4uFO#aw;<N`+-AG;-e$~=L!OYzV{|DZXQ?P?SR|Wsz@^k?*9PqQ3n;*j!|)`188)rLzdKmwTP@i4*UHb<N-r87RChTB!MB-NJ;KJjIZ7*KD^>>`9IadR*5ngrQx3Wl|DhMWtGMFX|sO}aPKDq(v0KYY^nlac8Qn~1vHyUW&j6-qv_4#UjX53H|69i|1&Zz*QkErWP2Kq6ILja^GSQ^PlDPs!CZ!){jV1MtqcACYvyCWlzVe3%(P|%MVx*uC<b$A*~YMTWdkT<%kUe2n!E&#JWf4Uv#aN$<*95+c)~b>-9rNjY6usr!3O>F6+D6FenbSElzWtyMn#^x$c$+UWWw(dQ>$l&RrASe37+7(e$zJW0ZaPQl~oZw?7WK>;5^kbhU!AKJYvwiD;XFYDaY~EKS)}t!F-uz5vJZsyz-45TmCosQN*~G@U@XtKh{%`g4cn&ikWJCsh+2*OBGZ4>z?c&diyA`5EIcu9;a$o2#S|_$5bgOfhyo0XbzGcsT#`paR9E=V1ZI`@H(xGLMVPai34O$o6M*T7&)!^sG!oe1pRk_VI|(sa?qrCSglaIa*zoGlSm;@c^X#dzLF7Z0RTMIYhEZ2WMQF-(duW80DG*T53O3ghsvfy%pLSGu-eLL4R|YPiFFn$MV&C){w|b49gC5rJoCIXsSHr#qN`ssy8}GCQ_4S*%}_$N^e1P%=L$o}D2EP=UrQm7fgs<zPJ7Smwr2G8V~7|48IP|z_16ZIm;)s7z{sx}Gteup9U^&!%-LU+>_R(rXF`zGreb>yQ5;*_=*+BfCbK_XVfFZo69xs1RKX||dD+*o1ZAD7p`Qg_B|vPI6j4@)?u#Kd1GhU%b&qg&RuIYTj3e-&4|2H0GJ%4{2C0{xu5|6pzyM`RT=}&{hS`L4GDpGR=Mnfbd%1|5lq>4{z$%d1%|2FnBJ4D8a~x6b-eAz;J>0S-CB6-X>^nIgF{tVxhz{VMA*Zkfz+2St7&`#d!C@F(RkP!dS|Gp?!q+S|{Pdox+cAgjB_WC;BjF_YQ%#7o9d*$kS8ZLf0cS0tkJV`P8P*D%slx$F*_&B|l)TY-&)*|P1y_7A?SU`74iKU0EO$v9R}F#hH=VQ<nIFy*5}BnIi;S(S1e0N0USg4x-ynRX5f<|e1)U*w&lzHb_{7zL<@1z}nu<cXCBz=<x3sJb#HF~SBDKPLU#^5{iEV&A2#|dRkbysN-*kOSjP|o2b7%^R4r7#6VSma75Nx2MQ>;_&e67Ghid<Bg?#rbfM2#gOzzhxm4^boGL!Q^&H8ij&Ae6Q|AN4ouXYd{rkZ3Tqz!f=komZgIURb<XmLJCSr2PsOR7FFdB*D_wVeyzbS<)A3m+93Lf?2)ACvf<Ci0xS(aypZ69sNl1E*wb;6?rr~5*mf|<wZIYg!LDHtL`M$zl^8c-E7u@^dJoD4eTi@S#YQTPB9C+R2_s#_nd7Tr0%}Y#JD`P&}HSm{e#@(gyOguAooNyR#*azsN3lD)m_Q1_mZ6FY+H~;-QsLodoK{bmFdTv3Bk3d2axK~S{juJeOBcfTU|1D?`7119s{8QY6x^jB#Bj#yJA4_#JqUly>RN@ZBxp?xP-%<A7zc>0``{@n}0czL?#8cZ5AEoy~6d`PosE-*HB^yGV#9lbT(-+FGH)vZ!r+&t5(@;41-q|%VbKtv@aZ`8<Mym(0dRtwm}P_+Z?TUJh=)Kv{`lrK=_U~_1;$a4TA0ur}6E<hrBXa0Q5Zl6L3Oeu7Ukdf$$yU*=nG|&a)xMAIT-Hdp4)Tgo(hnPg<OqBy`Sd`IF_k%{Vt&Hm&otB0=q@fIzWM;s>6EoIyooVW(?@BRlcu)^@}C!kZ-M9=Q{g9{lAlU0PH^6N97hE<+g1H!j=5uP@Nykyp9#bT;5TOF%OnqQ*fsnl?r0(_xc#!k+_A&e^qVdv)u2J=*#Qn5w<mn~I)JdRR83yJkc9*K}#AvTPnua~rPgl!})G6Q&wG`UMakZ`8I9O$sKH4Wtc?wRtDL(e|~<Ozh`Rv29D*uAE{69Vrg1UJAKZiY4{B!mf-p)weIC;RP;YsE8=u4Nc9MnE9mjZ7hlFvYv&;h3iZlUA96)NT@=1i$;NT38VG@H6+;FWjcGJZb;9e8MM9Nwlfd8%5&vRni~Dg`~?h}ML9iVSB22y2uSE@zKg&D7;^WUH&>#0at?Q)yXF}LLXo52j?wiv?=RDEY5T-9V3#a%a=xhfp=%l!(<D}TysXei_fWU9&K^YJaV6)eyM;xH$?5;^B(nR8z@0#7n5W~{Osm=4Kb3%2pm8M^<E#}PD?BCx#xEJ3FT#0$z{(oZ8jZf?^oI<|WRGDaK$-bM<jgxx_xeV)=}IU3<ZP<JE%34;_tN9^!k6gx*gai7)iM}#MCca69)aHQ;aYdi$#o}g^s>qqS^+Xt5RfroF{8p_1`?kVL8^e;ujI;90H-vlmm=`F6Y<+ur1=<&3B{yNnZIKOJ(j_I>@qr-Z~a1*zm!qe%_l8G4o^(=*}5}}I@X>;57L(MT&cwksEHQv_Q5A1@ty;h{f{rAWIE{!UH9c!r_eyoqaV{h4nN#o?dR~$!Y#!9{iKm&K&K9sBM4X+et={CfPhmSC0u`C$Nhm{@B_z!6e&jhLd=A#e<lR{XBtg{N?u%6YM)23h=1i;e7Z5WI4cRnZ<LD9V|-wXQ^cc>Er?gWsr6Q}dPlckdph)v8qgk-5%tiOA{@5$<y8!{lcG)D^jwLDgIhM>e}Ppc4L<Wxam%#dM7|<iuA~qHa}GPW0FBD#KlP6)DI=NbqP@;Ot;TbK73~3SuZeVsX=AmboVETq3SPU{VrQNibOHR+jRNZ0oSdQNXZJ@Dhbu+uZNY==QizAurqPyaSs81PZUqhNOf|Ig^)M&H0zq@9y@OT$0Vdn^uSmDIVpAkn>mxC|fKda)z*vLF*;E=IsNbTP85qU9cp;}qzttX$x=zm4vG`O`*`VG>lzpz8v~bxz{OivE=}t}5&c;}e&0T`D7j?Z-5$%d8omX6GebXYeqp{UFilx91q%Zzx0|lztof5wJ@PYP4s(B;g!7>s}h@W`p_FLh6HQOq(-kKo<LQ4}frNR4DrpV;*xsVnyS?x}&cY#y}2_8cRQEE0VK+uW?t9C*SxzO6Ob_C%F)VAw%`^54$rT9K`WlWPl>rr>J=Bk;30AQb=GPI>vS!I2wXvr~2HL~$WxX;k*6B`y&^{9#Zi#=I(Py)M%pEm4t(!R(Ow!2ML4y0ztC?<9=5W`JpLMY3Em6nTb*mT4pScnv_&2~5@s>}JMGN0wDlxK;ShQWT5{JVg#u$NKuBUL{dvVph3Ku?O=yJI-?qY9`Us_!x=C<!CJ0h1c0gw+r^>Zo(ZP7XH_7+)0?1itfp9t0T*L18DWF=or&aGWZrcBTMSL(PBa{o@i3Y=PoWNX_9bPtgus4b#DE9t8h>Je*1Uy?l0&nD-DlHws|~?oVg?SH)8OsxQbUd!!(MU>zEW(D0yhj^;S)*Qo>x$quqwOk)>HP~mX*U^PjeD?w#N=-pd<^8l{h({7@=mKVmq1X3}TZos>T+T~lEN{JXv3*zF9LbB_F-)G92HVGK*qv<z{ar&@(v&kAT1T`zsMFVoD#^+Tn!L~bE+KF{hrC+fa{wIdCc3i#(0ZCH(jeXG-I`T@JYD-5cL!5v~fW&AW+7D#A+v@+FZ8lU(epV0+cVl2Ib==gN6y94O`Y~|em?8-q-6#kqxg|~eKjsSC5qmu<LCUTfZQT)-QM&4});>i>mQA&>qgo|p!>#*`3%4>{E(Zk5X-TpfUjJHv70-9^C^FxBPeElYy&6tN``<4Hv1|qz&sa`zFL#=`1uAhZ?P`cgu5EdBs6PhKS{}PZ(iF(L)<oTwar$z`b98L9oT3VRlyx{8B#&dsN(F3(@BA*YLXuiApsz)!O`(UOPD!WD@kGM)kkjC}2lkcPuvQi*_wpcx!8joD@N636<aIf;DyzY>NqqGpS$fV35dzP44j6@Vfz4OYL<HKj-WUliVXG(Y_%Lu^lhOTJJl9{M+xVuYt(V}5utLC{p{@uXpr>>$T+$>`VMH7vehOhPzatCYX(zPRXw;qZi~T5}e`-xEuPTwo-Sporczw%i%o~{+1eDcMCg629t5hOqFo^1zq)8;?kRQbeYnq*iuTZL%RtXl8HA9ZVl$5B#&WAjQ@Fgyb%N@m}-Z<AOrOP{(!ZXi!38V1*(>Qg03WQwNQ3kg?c$`v~ZhJ7a>x3E&ajOWo!;#d}rRxm=1~{5=XR+!G?zh3gs8h#1ZrZUaG|~ORsmaV{+G)BTx0f9ZhiDR>vmtD{ponmtnoKQY_^_Xyvjmu(#h9kFqpp<e^#Hk@d@u}V@|~28R@Xzqri{&kB;tqu<|9GP!H;>yU*lq<iF~s`Dw{4}kz3l33rGvb>)(^Bih9_}Jk+}4Dhu9{sx~E+$`l=y_PRLgu9318>PJ!u|Mo)KL`(&w?O(2E8b+H)`?l}(-J%?;O9|8wJOiVvRvmbFz4Y>u4vPY6|8%l%3CiXm{AUV8q27mrx@HigGQw+s=^!u~-tH*7^vyzTulhEc(t53x>TD}+FKgJ(au&RW?T!3z^{D4xW2wU@5wq1}(elHqNBIDKwW|jXuchHHOV!nbuED$_x8u0X>amjJa%A;b`AAahxVq8E?+Pb!0E95biY<{+)Ya7y$V>~-{agoy3-ywjK`5u{f)=X2t{cIIe|Jd<Um~nOc+bTQQG<>ZuLA~BvR(DF**k)446YjHM8`FI!~awV{;(o#gs)3=C?d%>Sbs(<OaBOIbT#}XMkdt2^m5YCw;w+@m5Df@S=b!Rj@Xgo<IkGtJEq98wzKtLO&}u#17gOldwy#Zrl!1FWzwa1q@(@>H8&8J|E6>GxQ>(KA~fU_K4HZs8rN~~$t-?pHLw>&xpB*I9lYEN{lxsd{qY?fjtbApj4~USk(C`pf$LxnFXo($aq#F(MRsBU2T0OfM~PI>6$90f^u^uBe>|7#a06|FysI|_xWNR}p)efH*Rg3`kfU!d*WoH#-M)p%=BJ2(|F-uL)VOXP(S&|r&l31?;9&NHZ8thp7bqzAt;{AnQ~b!WI`(mmZrwhZz~DS*P2_#C`kcVq?P^iurw(eav%F%DtY%Gb{O2Cd!C)vHHCLA?$LbJwNcKq~dDIqU4QIiP@0Li6Y6*%*FMv8?cAmiaCV=(pgY<@OfW?U&F+7P+NqX6qd-kSnVguNK0x=c2H#$(KCd^Wcm7gszm(HkQmG*K6RVMzoxG&pN$DxINF;h85d90vtIo5NFN_JPe{-vNo9})BYq<h4(2`^jl+K3b@T7wuKY&H;37hUvAXCN)ds}cyiqa*v+!bAFhpu(VkUIgcI@n<Iwz~^2)>kP0k)>BRg?CSf!i@WmQDe$WveyOn@ZMQUPiPi^Sk}f=ct8v_q9Ff2?a~pt(9nw7WSH9P4@`v!y4$ps1r}qV4s$@?zue>Tp@!(Nb9i^rKLYnJxpaE&_7WgO!|FO&0r$0%hEP?dm#RSg{IZN||t&F-kDx}~PRdNXB=j#x!>Te3_DT#^YxG23hf1;>$w5|MvDmQ)Cohb4j%6>qp8ff5y5xT4MWaQ|wZ}45c-87fouz4R9Y9sle+A~N&sGK7B`d}b_Qqk3Ini5O_dET+HtU6?5=&|nJ#c&xHZQjt1!N(@MtDrL?8@sRtZtNn3CST}JlJcG@?67Pt6&H%VCuHet;vwZSEA-BbhzwP`a(IUlu2;Zt@8O->nF^l|wV+mL6FWi}s-NJ2)6awpyFI|sK4(^T7R7601$b%IZXI_le<fCcIBWyNs_OG0A7D3($9e!e+kNh?{{DdRa2J~s(SFp62j-pl;};hSU&iy$tFwc075j#jJ;e@{UNt<G=^)DJXi5aRwZ)^<Rb6<jP+iCT(-P<zA&i|RkpBI265^N=<DuV3SiA<LY7DWnGIB!=tSiB&&U5I;tOPK&BJ$Og0MCC0l!fu2xxxtz_5dXq%9Qq~)aigAUN1xHSifaPA;e_1NTgic)?0dHg>7C$p%In5IdSaFg9IcDtRWMrlN-E&e%}+k0=!S@Adg@V^EU0X0$CB1lwwOqG#2S-RpE+dB50v%ICH0aWFk>5-<3^~bENS`gj-1%hn=R!!>6x84!)Abd|XoDq;;{NyYi3J9)QlFwFOh5PDQf8KJ70tUd_&4qgmh&t9TZ5UDIOX^`N3f)ThpO70~{1;5Cd<<b6!1qxYBq{Ks)PWb#@2{STq?$*1{q#&RrZD`L7A$H%6Si$KkWl2~IQYE)UxCsvv?xF{Ge2^|Sl&7(*lQiG`m@uQi2L^z?wxaR<8dLqHKr$EE~c`xI)Nrt%~ilaNuaRRuZ`_nqr6KPGy+Nqg$7^weXQoOeZI9C~QH`J*d+*L?M((lOt91<>}_SA|W32t5(0X!r4Sd9wPu$w1VAuMt)yAoSec^q)rS{Auw`7E=T8~JI{J&lrx?e{ZTmt+YU`<~K(;DZWCd+3RaBgk!z#tB*Ns!ei)3Zkb<hYEbgTg$iJEmD)m0rnSts6~FY7c3de)&fzx0>6YQ4vf4JVE)<gsG)>x@+}DT<1DZE=maQ1z_g9a-jUSc4`C`Hg_n<~h=82HcY|<UTFR-ueBjNVah&*yg$ft6y2Kwkt+Bwfh^vN69$h?WLxMSFkPVO_p9lsf>jVOP4$Hdd{W<Z2&%NdY1LZ&=MA^<#K3VNkw5-FopN7Ahx48ZQYI&<oyy#Y{&g?h>%QmBgZvP`n%%fsXwK@fA>voFlkA{X0m&z*D_<t|G$uR^bQmMv$`!CBu=n!2*+3oTZ-{T9ml)WUJ+@s75N*178^}kM3GBc4*n-1x$Aa=5p+SgoT$B>{2J+#|994TT!*nI&OpfprLH)uhj^Y{YE6ox`Y>>CMCodeCeC%zq-G6UF^^MKikt;`;rN6Q=^mO05VIx~P7(I)G@Mz}#Agh(Kr42J7od56y%B-rJ&@W!V`E?aCQdd_B_SJ;VrE$*qD3!SWLuknaG6-uS{akB#O3n)AX0RD>}>=WAafx!Di%Bz>!dJFDG3atIC*|k}@j$Bx->l#td)wS;ndU>|j>TR=kec<g^lg({mLS2%PZJGbVfU8+rgz}<;Pz4gH;bIeD`5Y|vd+u$GeO|*v2~=5BtQu>rFpxP`9V}!BP&gG*C+(nlVbI$_ifJpUE5-)3`M9!RL52_p24Qa~PBn4R;pm+4zLO~m1vcDefRj@)Zmr>05Zd#7@UuWK(dfuMc!P+7uKCf7syp!q?Q4`V9nzobggCjEicY}-c6d24Q((BZ(_LRtCUR+aKH7Q<KE6IYqPadn__L>g8~ClE4L%NOgCV^I?k3wNhfJtP7NDXtz9p~zF4H0UnSt3kk8uh+q+}L+*@j2yIXA7VVEwZ%iVD8c8JBCDw#1rg3t<9gsuF(;=I81@OM76=C)(^ibs8@;Jv6LEO=f4>jkspVTVa$Y=zIdgrYxUDR=Rfj!k;M9=cmL}5o46=?@<Ut2^QIj;_;haE*$KGuuY3qJn$V)9O+ciwtv7X<HP#U5^EYY{XoNxVn>v(dD>3@dWV?}`m?9BxCGzuQTiLBrB~h3(dx;jjy40s0#!`6_Ub@zgijvW5)*E^e3P7@<I2S`*89QuX_z9U0t5IADe;Nn*7yQh5PZ4M5LlL!wr+k_nE%VwP0iOJ&f!kDa6+1L`8W9j=z)0IAqM_mcxjOyci*C`R8a;`(P5eLkt<Dpdcm47*O5Epb-bG3&3i?LWEm}HDUC2MIe+B6GO`LXn3aarqO73OD!;2+@bs^MB}HUN1r_bUXhf)RSOwz~Y?6MA#L8J-L7#MSeL|s-fVuZ`(d)2uV(9Q=+sBR0p<@)hAiv?k9|<XrqBNZ>r6Eg5bG#%>Uu@Y|pm<4OkKxT*Yf|$aC*wi?yPVL5cp1QzP1?(01eT>2yxSxz9<bl<!goG<ym4nVyNS?Z&6_Q`p_jbGLcBi0{XpAF?C&4ZucOALw<%)EXShv^Cm>048n%mH>uNd|{l2`b$<Q=RystMpkGSXW<Ti$3<%t>=`^pLfiIYxOsznJkCl`j{BuN*Cfiw1T2;kE^Mhz_fwb$N9WLs|0Un-`V1tb}CE)fh<7a?blWZBMhx071OQ>*Vm{!vfBr+FNeSO>{4QW>h+so`f%Q4XTGch&g(yt=mCb0k%BghAx#n9X*NXysLcIp)p&K!I!5!E;BJz@6IfMk-QMGf$hw%9+y2jFC!AbNSw!%m!_nkrQ-{DnUGM;y-Ll3+|cxBB}jXD6j~@KE1$9MGm|8a8dsmzIguU8(h7zhA#^X27iOGcpx+G<E1hdI82$cQHqLT5vQ{Foy^5U1%_DLW_Uh@$){A)*E*vP>N;LYy;9l6$i~*qpyb}Rh_I&sg*cHMxDb81|5$OHVnYeu-is4xT7Rq;Cd-B9u$x0u^-2Ak-6%~|tVDbUsb^s6MG$2>f+*#6?gICDCAB9XkItoK4g5IG2u$?~#w+0YNs%rt%AUDSI8}g<gonyd{BUe6mt82Lj)a>kF6!ltF%oY5N@p4Rgl_J$FildUJS}C^v862fi6y|#sYJ;PXRtd)k_L$Jrz!6a2Pj$k({71lZA<shd&K}M2&xcK;l27Jz2oVOaEFK7<!DYmBz;+S+3G8aR_h=L_!7UTNdM{0nBRwV{giDwU1TE<ls}UeBbw2Ry#L<(MC=mlCv#NK7)^K$vpH@8ISND=gS`*;{u@NNck5KV?~0U1j#^w$6S2$y%!>Ff8(1bA5g-xUO8UO+X6q(bG#m*8a@P+QU?;3*<$XPOg`oMIxorc$e*!~&ZD}jp)T{zQ`EW{fK$)<Z2!g1<W?qkc*#)Tkrn-~E>vijAlXr0RnL8<ULzTf9cn1AbF|<%2AJrz1BlJ_%S1b95tYda_++0@)n$7B%Zr&+)p=v#O!Ca5?T@;5MwU{nVGx&A4@#&4EY#Q7pm)7KPu(eF{{h27-#x`Uam%TEjGUt}^&~9UScrl7G=SP9{hf>8I2q{2Gnc5HeJaqXPptZH;ExamzkX%udPGsiB!LZ+wuZYp9ON>3Buk)KWX{YhOWt5gjH-0J19jPkZG+0H-TJSV<yqhcf0eYmAM!Cl9-j2vc?eyx80vCoa4jlz8ZgT##gr5wpEGYaXy!ugkC}0yEVmzH}$&E<j$x(=N3N2b@UG3eUuMkj%E1EqI!6D(G(KVd(x3AlX@6RMN3C~vD`~}7$P3pVNa7_+!b?!18yk#Ua)|$flHoH3&AxfepQjkSOGX#x=p~z5``DYIPfJlgJuDnnh+dGgs{!Pw3npl#{Y*ou2seQ+8Jr<B6Zq!SS4!zf09wrW*G^XL<hf)pZ<f~#S8bCZSf~X9nv1lc*ib^eshMoan)+1`r_q(Qx`BZ72*~d_P3*eFx3B<T&_$xgqI5rE0$O#Tr;|&hUv~j?vi&iMFxbZyM^|Yu=6^?kTpW){<rD1Gfn!Mt(4ifyzIN;Al-7}2T)z{N!R_Y&YJ{ff>5899fhA;UlL@goK8k0~<lhMo9!<|##1~RpxCw$l8P#}@emc)#KasaopA%=p6Yl$@`Vy_nMhbcT}IoQ1~^$FC@OQE{ApJNE21?FeH+^HMTE9?{r@g>0NrB|-~3SR5Yv^l)fdk+4Pr9hk*=yp@ZwJ=a^e#jsiY<=LV4pTRl42#Q29>&Pe#WqM2-q%n!<o8!31lHYBw5&#MhalNZ%)qQ5`!68EwmYbp!(cV%Z#Cn8vVp1pbPWFe<8-8BL8hObjX($a2M5l57wKiz7ysu%5nI4VjhwG;JU)DH*wT$<y5KS<3Tt{0sMil}(mfW2p@)O^fh9z)H3pzZZO&@OLP+o|guE}-BvcyY3P-2hab0fu%Q}L>szU_PnjEXHyhMZD%bc+gA?`w`8nY6!z@<H5tQl;AVA~L8$pxFlGo@*ERO>jle7rxZkAH>}vR*Q$mseWJ;Fim9QqkwkRGMc_`ih|q<SoyiBP{x-^%8gpUv+{u`JKJefI`n3giCD9R`?d5qJ2t7+M6?Tv6S2)g)Hf5a~h7Ipx1t%SF{@T4C%mUGtsT`8lF=nklz|hOU|&U|HaLjKTHBSMzu$7wKb64MGeY7m0<_=O%A|KAPs7UQg0%3@_@f6#Q2>N*X`dd>kx!)u!uFon9lVs<PtYCHCrjkZfy08N|SZTu=1q*7Uk|BU0I@#q`cukrfqoSQQn?z{T)nxxfr}_NjOx%<Y<n*Dbqrx6mvk*CgPqiTnbo#VP3YJl*N4Exo4#hu$aoV%p*CyZa;nO*l8sZzf4I`YgvX@cqe4dXo;T_Epx?+v9j<@x0|D(Y{zxF4A&b;B?n>O6D_0Bv}f6+9^mvi%;ElLn5}z#a6rU33=s2&2LwC&hiv9x`T!PR`+7Fr*o-N)1SB$6;9G--2v($S<?iDX5i)J^R?862#dSc(jxAcJ)+Z{>;wpMe&mc_EC0L^m#A-98h;Kr(&Zb2>UZH*<5GgR9i51$yXgvwua}W+OT@CYI!)IbOR1o0sC1uGxv{ZLcYl>U{&BmV!Ar~x*G(kP_mrB<M`>!H2{Yb0d#yn$ur+Hu&(*^ki`{LqUxIDwm3M{c#7%9a&SRC@h7*+RqWfZ8T4zY@4NEb?dMRKF5acv*=Rmx|6#AKGqUY7@;%m4NRuL~adE-WWQ;SJwx5<m6pW?OMVn8oV4*)DS#U9UDW*)S0w!b`r04^T_$&Rh?=J4u6m^7uyvj5tBu5~*$0hlf63^6U=($rY8#X!W1#_k1G9J`;%M6VWSkp%hxT-Abcr(DRc|nr1Cff-qAAv6`c2;@K^zZCU!w6895k8tsqP(!g(N{O19HE$h>kfVlz%sa}urRCVN|6U-h6!S|rk9`VQ$#p}xnIw{+gOu$Ztf7zxm#rOpc2+T81dP&0M^Xrj-=uJ&5F;to&AEk&=i{CG%qNKhd?Oh-{Y6qyz-Ucr-JUQx41X&aqP{6Q~(D&cW9O@>x=c6G7x|!T}4#xFe@S-%40NQtZ8W<MNNeA&Tb4hd08yc`i6;ltKwX%R!Y2|@@KqH5o>N~haKOf1gG&;_i%HYm8R`2Cja5XVz*i62TJ)_FiW$~gAhp<wJc;8e)MY(9g!>KxSfRYH<=F=s^Y)<N;;fUk!1y{7RhSZ<I?yCiS)RMkNR36`1b)z{KcLCV=bMi;;cmO87#Gfy8_M4ZC5P90+`}YF4=d8SE!h$*1(`2cJw7)c}gTEh=Wwx+|f3e@8??wKvr3j#s&QB=}LLv_6A4R!}Ey<BQi(Oq7(U!dGo>lb3q*rzyy#bRwcq2lq5e%G~&#wD$ic}InYUgm;g%E?V;m1MoEg^=*wFExFqF&U!)pSzVj<e<E#k1+MbGM$dwbTGZq>UD^mNgF%S;L5!qT8q<3x`q+)ru0z!X#%8<dRytA~B?78UnG;xOe11tSgAng9PEz$L^`U8{&B&(v-p^Sn4QLWLNc`hg?$*4uMYG&Q4}K!JgBh5SZ#k;=A2};|SHA082oD5S5$;z&R>d=>Ym54L)EPibEUYOHTkGwMQ889K{jT`8nicQMeZ4KYaxcg~GZ^@?&$bDcf6AC74_G4pFHz<eVc_Pjw$dB6`OWCaYdx^eT>bR|ePyrn-n8ZFX7JW7W&j?IQRD3b8T{72@!-C19QgoZv45Oo-q6C01G#L5%!1*cN!t&(gH2rX^b-B(CtyA@kDv=IKWmzEH;=an4?t3|aWJY^1jyDb-$+>Y6(t+H|GYlwO0kSJFVQZxev(La$!<W1NzO7`2s-cs4l!{R-ikI3urP2x*2NumXIK&cM;CHpXu{)JYO{=ep){g9)hH?%+<^Xy_mA0%1iKC(O9!^zHNy9B`#n;DZ)E+rSu>8^=dFKBBgZ7$8ms2UeD%q_-NS_E-`5bcH=Ugo8c6iVw<`9T$3*C}W%P4(p*(xbTNl5mN9+Y6Mk1VsN+E9q)?@=(aE#cdX{<BG+QUektEV2N7ta-?9uOiEo|g;ij<XqGL8{FRQSeI#(Uy5C(S;dj07U0oIh3z;KDp79IAFPd$K@B+65amh;ivZ;=xk@}l%k2{Z?Zu9sz>yh#GnJIgQ`S&R1DNpQSUwj{m6?TM2&6W7yaTV)yp&>McL3~Kd$OgbSESnXKaBb}=Xx{i@e;Yse<^GhP47d{aUGNiS9b}YOzM%#v$J$4L~HVl7lAESoRIIst|!SHwul}0J;D9oE{#4ntv(*-y0{Q~|1iz0u^!0n+>qU#`dn;kC1xw-wiQsKOT)yXlH$o%<G(EUn-7m$+jCCg5j6+SDUP)lLP07zGu<o-r)!=Vx%zG5soz8v4QG3$$+Bv>cgaEmvHXrmy8PcV=EvO~AC3@l%&XvXuMma@%D57KmhN<0&U4edYsAa#vf0AAhP?P4Wc>vfSpFqz(iau@=P;zQW($lD{vttNB%Dd^fhSNgZic3aU~J`*2-+AubP3WMi0dB-<`#yCL6NwyJX*BUeUnY{omj=0X#V4Gi@7%VddXcrl1Pzfyux&g3w9h?p$BlU_?0CWCTkr8-mRTKf7x+FMIs+0ptxFW8o<U#3`#ShV_J|Sv^8&4wKE=+nZ#FrarI-5;qB@?v%!%tKFFw^lf`S0)qJJ!!BBX&`;Ccwi0c6LGvgHIGW-VF(-Q<+d6{lQo}nxq1uEy`@Xq_zKKY$5D4X2}%$C!_;Ww$^e<Wu1d)T&H`_by8`-Xb;#~a2tw+wAz-NWs(pK5>>iAbKPdI{SJrfXCo?X)d*nMVI@d9GtZ|HMVU!yEmW^PX>&O73nJ752{yj&k9+-DYc2c2!ev<hEHef+w*i#2!NSzui$8z1wbePos)F+~`=}L`4il{Oug;hyQwcG`ETrx$pUV(MKmcrlD?@JD5yx%Fm1)_SQm|w}3@0T4K?*EsM#6zooT0YGQ$P#E;6Uaqxs&KEnybcjo!SIot7wB9gi8e-6lX`sK&S1KT<!FdEJ7MYs}w)7^LNCBYf=)7@h(@fWh5%+%))n+UoBoPw{Kfyj<3kIcbiGk?ZNW0CmQM~%U@kQa?dZqH)-S!OnXxa&np8#1)@5XarbHnvA&qu6UEj<^$pnjLqJ}sGLA`mW>Wg=TtgB<j_DIukA2KVmlXPqWNbq!B_<b1!G#>zb`I5bz;8-3>hZzCbr1&bJP{pq_EMf2VLX@Kf&m1kgLe}X(&BTY+`dU^6rd04&wepx07N7!Lz}<#4)6m{oh9J44i{;qa9$qhm7waIaTp51!52fcJFv%OcN>6IFF3T<@`M`0dCw}I$r<!Z98;YIQ4zgWxI>-6MHl#{z=mjthk94T#(y0X3FRf}H9ddcNb5D>5$<=s6nfnu=sk`xn?o^58cCoCwCilW^s5nJ+N#6;J;?2a%sem$P+)ZH06Z<AoJBnd(7<K_I?xb-<E!SP-Z_yWhNo<}40ufZH0~_vgvg-eKKBQVDP0n>LBgJz8b<0G3h_DAF}az3kIDEm%q}-IVTRA-Bi%(zehE30=R6x>C7A@D;S_Q;#V;A))_gUn5fPk9Jiu{4A4*2Ep}C(}Zv!zogVYT|?&FS@lwg*?bcEX81+7-GlB-intlUEeDF0Cg&4e#FjL15h8nk)Ng%f0~hiF%dgsdu6QV7gXXWs4DEE%<b;#jqU&}78}inCd{vG$J^;-w0N9cz`~Bn!s$t*8mnGS`i0#)9iR{u9@C1@4fQ3;VDE$4r}tx-5wZh)p4e>P+l0TbG;g1k%_LA3gJyt}wQan(G>7k7y9Jw+VP?=EB8~!-taPuR;48E18AeyLCCYwu;p*F%nnr0X!JFeSrPQm$pB==>~;@Y)60IchoRO+tT1)MVe#?c4A`Hq}*>vwJS(T&?OXPTxfa^N7aGmpNJdVM<`pOg8fAnIJ}i3ji7-u(Q1Hwqo*jplmZBO`Dtn()-g7clomNen08b~o$nI7MA{T}4f8!Iu5^+HD_;uq)~y7KH_-GYGnvtugyo7{^4QvwVqVyAiIHDN*d67Q&%QHRR&`YKLbW}ptr*7kE8ZK7=n}jvJ_#bQH<C9a^>C{q8l+FohHzg?4=JQX0O`+gy{DYJ?_5j^Y2B<1yE0t!B<BWG44OlxeInxckeWu<38xm^^IE*4nZ+HYW`h%`s<3sxW6hvL9`N3nukuzQ`K>XuRHywUOt$}*UB*fGx;5emi-89%JX6jT3=W+)$)a+?5<ZlBWUaJgwLcRlV&R8EaV(RlqyfnZ(f%~V%gy1WXy=H|fBSuH;_X>Sp+fL(q_95*$VJ~OAO$7G9K|#~&`45^*0iwH&@Q-y{a0KUVeO&na+}(iXttz9)aonHO5y002%$YI_l`SxMe5utygdqoWPG0M04y(q&5nF6ewmsr&0MXI#vzw{X?vsK1me*|>7jmUJdEcp-r@u>nTMr8*yj>eke_$fp+av2?GywPfh@7SvWWqpU5RvwHCTdl7g(IKOyet|GH_tTN|sr2!(i)&OEv?O=9V*Gd@I~%)WfgDI|UN~-hy<}BQ+rw*^7Q8?!bG9tR`K%tHsB&!Un5CNBh%3<|w~aJe#wc7*_fNtMrsTz?W#}J|{Y5e!mvzY-Y(4VmB+6Kzu-S=dtO#YHkvwn|P@}2=7Lt7*^WwKhJJB4LHO?MmfDM!SbJ7fyrW%5pGbky=*5jH3IV2N;GZ^g+K{@N-SJnMuZ}EJB5zWV$spZdNO-Y`(^FSem2o^2q#No(eG3i#z7fDIE8UK;S1vHzgx=cv$348n2UmPu~kCJ)0d*CK|C(X+$q*=3hB!|mb)tu$--d_4;Y?p;v9(fr+`v~FUfP0NXNf$e#{x4HU<V7Vf29W2*)~Xn5VN%XCMSxUVA9Vuy;i{+g5U1qE=W)<u7i7hCK^$ZCQGwB*mCf769jqVPlVq3&5N0OxLCYm2J<7#-7g>a2%PC9{yQ0hWC^H)neU*t7x*aD#-FeXeo8W;rcx7U=z2RY4w_%fJTQMu|+>AL*??i>h)0~5OY)L62B~73z7;aeHfTN$9vFI+Jg0w4VD``8ZB<Ox(Ikn=U;&N(+RpL-8J}VSpf(wBDuem2rTAq5gWT<9wpvkxbLMCAMV2Pl``*Aiv2U+$_tLmRRc>hU?g=(Q7YDqR4K=J8}1UQXX*KQzljvRXk}N@py0SI7RD`IAc!u$K}4JZ*^^si4HscQ1Rbv?$V3U~aJln@RqtXtfy0<dNU^SPyw;QH+DCsJ0tHP}sL5uRN2`dpZHrZs56(oyr6f5c#MJjJP2U9L0k_L}K$vTvXu;ey9AxQJEf_Sk5O5)#A3R(?gtK^JA8HpNP2jpEzgxG1KD%h=Ten2yy{6F-Nv;b{^sXPSH`q5M;F%WAAP%+WaQSb#P<{=UuB?<K#MU$Fh=}M!Q9%EEjk=faV3EGDrbPklF%+Ox&1&#^q;|7r4J=uV`DVGKixN9+FJUTWb^92OTm!&Y<*Cr(`4_h=5O!rXJYkJ}%l`OknG<E#mF%R1>5qte0{!;BkOYYAkOV#Gj%bY#5qQ3)U7b9Yv6NGJ0%W>|@Q<nW%fP2uoav}=J4Ea@<R=(ZS;>56|4y%fs)Gu-%ts`rRNHe0KEz{<gN^E`9hiWT*F@>a^sQQ>iKyYrx4X!E=qBiyv#iXm+qje}Pdh?Uh<n@%j;&iQ>Da3ntt!~d(_bbOSQtnW{8jQ|(?}mGjO`?tY993AEz?LBTM`9}KEHo&@>Fx6D?ARwo_duOqiVk<?KdgACYwFz2zn$t6uroYFaH9Z`cgOqQW0kzAX#8v?bj0ufRdu^gBTELzC4nM1jOZ3hx=Ck5Cw51rW2{GoqzgZ#|-SJxR(Y{W&GJWup2l_0GL6%@}p=Dev^*)o!h;)k|F3_ii@^jR%ZZ8EawrNH;V1ABDCd1&+eZfLMHC$4`KpWf^iPy1oKD8EuX4?`15yO47vz*F{1cmNh;m6>>*>F{l4*gWPt|zscGGu%h(=uWCMU<_a)fO@n$ZvEtcWh1XHXE%m!yX!IIzR7&UAM$C+aQ7(AU1`45G&lg3{wlA&qSWRhs+>l*nnwQ~(mV&9aC>_@xNBHvCb8~mUg`k(Gzi>z0`)9F@R<dHiDyXM%KHVd0c!mA1TA_B`FD4f>tyB7(tZB~Tor0v{&{~T2{aKBJP21NkmrKgqX-5s&W+;1_PFTnbwq-X36oI*L+^%3(!#7AsRu=qyXscy~QyFP#y#;T*Lv0BNr^EgcJ&Vj|7`8Gb|1KkGae#&4x*xEXAIph7!mYuH9wt$fBA#+U27lJTP5Mf3yd2@ydZ(#5|g2*izBu+I7L_~LrJ&P17;x&3IVp|~}cxQvzj01ZS)no!#&&tccqJ=qHJ&}OHcWQ$q(xH|MOgc>u9dU-oYLVx8RaN)MYz_grk$sSBqcu3|&Z{U_7&w2Y<dOy0ABd$9H&&5JDpT-6N&5?eVa}}jGmR%_aukAugoGBrq4QAN!|bRCemC_!1@`e54M-~)PLk|{;xV43`{I<2Z?9H~dqkLH{g8d6KGOC`FW{>v0xNq(*Wj&VYt|K+L=SxA*Y?ilS9yaYji{>Aj`Wlsv0#wV6MkU2em0Jwl+bnsoiVw6M(L~M$Lg-2|9Mz7-b`MqehkU>ImhMjdgs2Q>0$vDza1_{^lhuY*Q!!c0{oDnq0o`NJaG#PbO1|1o59bDVh6uL63k(#0{Gb?kF?(Uk_8U8Bp75P!61^@cyLoEYK^0Lcx3l@!oIqdd2+s}25n%xyd!V3?^Gr}^wC%&!%Ij8n69L+u2jd4>mQ6BA!`qgcka5+B1aL)JCvtXpAZrfE6RY*r=Pgv!(iB7+-PSkJj_rVK23<mY`mYa>i84(_bffDi%`Mgrtvp`uuV@0Bv%;L5?0K&X7MAW2dU3Hn9>?hQc(yykw9}j16})BF`bVDfadtG&23c_rF7u5tOg<#ZRjG8o~0+<B3%L`z;m1BBByXLsSkaTKNMhrPOw2Ba-$A0Fo;Aq#2??w_Jpjy5z_xHQgVY|4;n3a#h!p!0?G&fSaAg?D&noiYyM;~uli`(KZ5f(BBf*D83Gb8_--8*fzI1%!^w8?)I%y_3X-!$?6Mj}r!GPQ(-s>r#})hpM};Q3l-3gHNl*zl202qr$ki3bmD>mhfk`+NI*}*}(?0kbcT=b*LzcjU!m|!|hEimnU0O;5g}*u%Hi*9gm3!3GV=HT@rRQ9&j;{lawc<VK)7&3h5eG0}1EIHmpoq*rvW%S!2S`zQL2cNRJ{>dRCj^>R9Jnge)wydOxlbn_YwzHyaaf~T<$yCa<EMPIXom|0wrW=DTuV4XtDF1#y|mFVfYsW`t4Bi1i)BVN2sKKdeuUJcm9Z)kVzd;V-}oe*LHztXh=3RX4vJ3&40{^-7ahvte+tx~Hmrh{<kk=@{edD9MMwot*@};M?<fZ0x>JyQxp(~6GDPWR*nFU848Bz2>+B@MTH27z3SBvfu6Sr?Jy!}YIZpV9Z%m%?O+#64_WV^uA$8;Z`ZWH6m)dFl+jxT5%f!jGQo%&8v96Ba;spEGw=T(xB}!?7yqH}umqrtG-Sn3c^<tVhaH2v$3<Ac-*5Jw*g4r}H+4RMkX;i)$H0~k%rYSZ5o1i&s$(wX!N=}NTOy8k&0=WZ7<b|%`kf&SZDA4Q%h;sL)8IYBv<+=XmM^}D{A>6Vp-+}D*RP31*3VOIJEO?!1hOr&I1Xfr;g=B$ehIAoObt2go$$_`UtJRyv^Wj~w<S$OPursOcZ)g$SD$1HDu_%OnM0xZ}**0+nT-remBaT&q9*}?YS+OMY6z>R~{h^+HtkIU`>mtb2{+M-w9ZTB>i*}XWnBLwJXz<h`be_f?RQ&LR!SS-PsRafF>9EzgyUle_w+-iO#(hd2i;Hl0P|32jQSCQqNXl`9@)JQ{Vh~kf5x|l~7ED-%=^OSdeh_0wPGVApm>z`Ks|wT)ux;{VO%P~TqT$LWLU$Oql$UJR)(pK;;7n0gq_a*#&4!9-hm-hvG`TXSbOL*6Jyn|=m4jXt%Y<Yek6ti(eK0TUEKFzs6)+H*g_#ODy*q{Xbibsl9iXlQNB0>;?zA2~bN0c5-((p*<#S>FnqM-QT0D5d{v)0y&OhQWykE;hP!U(5jc3Ph*f_B)us~gampy*eOpx{SkGC7%fzq2ly}(>mHt;n8(?fRDYDZ{F;o)q2jtHTuLJ_{+)8X0b4P&W`5A3}8wIv>+VHb3p+_g>ZwKnAaW@&09TInViKi}912v6<fFIh<D!iW3p8hkF_yf*<#gn<l8R{&!*3R#9feX-l{1tw_EtPlV#2d2SPm@Vu?9sy}$Ii++B*JIKBsDvC)!DA0mB|=?K-Wm)e7AK>Fx~%lPKC$MUyo+Ud%unIKzS^xQZE;Ld5(11paW;>)6Q-)F3Bh?}r6GO7oM5~zjB#=(Q0cVf$ecqpw>;y(VmSF;vB-{=H?xV7{u&%g$Qk0-cO?bmD=kObQ=H+GmRFH9F9n|KLt_Nzy`k{+L`q$k5Y>EwJq8Cl&4fSo-&$X?`$p*#$i&*rq%t?|qTAy|BnB@lyOr12ii;r5sp=U-Wj0Ijyo@LHuHJKSTAap6Mwvtt-Z5K3VMoSKa~*Qsz)MKbG%umu(+evQG;QrSPI^i)sjED8#?tEA?K`-v(dyowYwjM4Uxr-Fw>o*JVEtcM;dpSVb(|Ii39O-dyrP{I`u*}<aWYs50Y$QGLr~MGAsN*Tlu{q;Gx1o7%!zoeJ8jq^3{}GhtKYMZ@@*8BgFO4Uogbg)uc)B%%G*Jeke#FB)v;M|bb4cpj$Y(6FTH|JGW&0IIEgg6PofSm;;co>&zY3pc*2gGvxk661D45tF#!9KagAQw42Sw%oz<IEO2Z_O7O(%PE|R!8z&HCK86Hhf`htQEajg=8r|>l&J586p%T<o?EZ6Ite660pUI(!oiSnpgw2?)&z!KOdtx+iR+Z~?kKlqEJt3xGzD45tME!&tF-#2EH>bAMhf60Thh!X-|y-m9ur8D9>cV9U7M&<Wzq8WC&4=B5riX@OUvtHz(VQbGUkv7K%Bvfw2%(gz!00z=Hdk8VZ{NqS<=qCNW>Z<#sQ%(5NepJ=b#(tbbt0<NAtVgQ=C?R5@(#76MC<3(p0Rn&v?6x&5k6072FacZ?&&2^52FCzH74-5RK|3=D1cEq+Pw)u2aBG-7f`ZGA=oNV@DVx*v2H`Cr<jz?+fR+;#;+QBU0(H6)c}W7WR)B5ONrx9Ed&cL%C;|8dcEY^-;g6}Y@J%<$WAjG9$!%hlIW5l!wQA$23*c}HclF-esqGKZ08iR4gb@ib>1f$!gk7~4g1<}n)GXqM>yr}g>$n3Yt@MYE-12XbEb=0>R8A}JHvxQ$Kj=aTG<}#RR+QYBVrW2|_k!15B75}#xXSCs5KJlchAg7LgD?8kJ}_?<_Uxtggb!I0G*sa}D?K`<Xt9uXfKBVWaaq*c%*tLO|07rS`r_d%xSeA`P9B10+!#%z+UWYEIDX>E`T1HD5IqF})SOQ}0uo$(yo*tLhsRiHs2gs9^8<7vLq#mAR`e(wPFfrMk$n|U3h!w_5H*3n!D1-cdL{MphqAH5x*^C8<WdK20Ldj(?`0tdvnCx1F1JN)ciIN5ei#;Ly?MjLg?d*39;zt!3sl>e7cb=`*m+HF*8a!)=%rc(L#4dXWWryXX9aN%;ecPLoJa<eb40@|bkQ4<wh>QT0tHl9!pQmM$?E!`%Q|n*0jX{SjuGQ)9Vh;*<GAAGe$fiCwR^Tf=rbh%oi>TS<cbK`l{ZbSksEBwH^#~uu?B68Spe)TqJE#GDOSi+2|I-hk*^r>ubv(|E_D}msVL8iYadI;A>-JLLSXQvu7nGuw2V5&F7DIC<m<tBs!&Xe6dM1vT=Tsi){Vaex{v)pK8^Kbdbb`n!I@;F2+tyMR_K8swEgLjq{zuVCB3VM#%!yMFCc_ov`qB985-pV;kyf%P>IB!_%*i#wP%o3Wj|;pu+2gRA4J2<Qz3>O_Q08tFk)HBbsx7@ijel8gl@{elbo8Nxd_8oBl(dM3;5(m1*O&U@gH@dAALI)q5}*a%(0vxv8G=>0=C#ks9pvR94T`4P41uJLIi`mb=yvu{(<8%E)87Qz5+UTv+r)Zx7^o+Ys&E4V3NL>Yi|D;ysiRDbf*3@bxg(|QrZ+;X;%^+6t_?trUT)JO14-f_L08`Z)`18s%V};m5C>R^!>~9MFJ&mp~_ZIw8U2xdfXJy!+i7|aWnq$GBy6r1e$)X0S66<{>rnOV$q8N=U2v73#b76V=a64@S{$QEF8V#S&ajuld=w8zfwpm{7#Q{%LPMma{w&7g-ZbQ8%?T*T(zv%i3)0MA%VwL@*3kF0l#Z`nrYmxG9p6Z)dN}FCmoz-NMXKmM3{<(5!M0WZ?d4`vPfZ?O!6BD!dKM^FwF2=31sYR+8c=TI}Af0Nw`pF_hnIyyB95&uDKQ(4vN1Cj9xS=%t>38rgm|OmdXZhlPB)y(KbD5N?JBDF{PRkv5)UW?1?^BNwYBJ_=GtO?-ih)<3ku0o?7UF*NMx~v91I6>uUw%0V;G;=LJb`WD@*K!A{JO9Q2EUpC3D;DQgH>Ho*t^Ex2e)3HtS0fUuJR$h;D)=~D+^(k7g7F^kv_$Luiat*sK?w|HRT&61TAsE178mPJ4;5&nXmH3U}h9z(^7|5|`|EsVbfD7;yQ60Tsc0%1}z`;q140vjCL9A&;IIS?tq2HPXE`HQ`s^<xZWenhH<y9#cm5DVLRGv$yPoQ4XVDRnhdS(u1*rmZT{pFMHB-89osm&m%RRTn|ywNZ89c!dHd*am`i^`caYnE3uXR7336D3$n^X6pd_SH@H8*nw}V4|N;?TB9;wnvTOf3Y+k_`51XWwE^GR$pbL5_ks(0qsd!qMYz6=X&=v<DUMVcDucCxcceO{?0n@$F)r6aO~%G=Ntz#>&)$Z-Q7x7*2`LiDRXmYwg4W!N*^sTsSjzO4Vf%5O!9I!^Xub8kDGSya4kpACmJFvdLpXN!<w<g`Pc%n1*kawz^-G?c+^V$eX9Puqmn){ST`FAKwwoCa05-`#=T?Jco6+h;L!=jAe8cgZ*JnIao2Vg~#^`l7W3Wg9MMkda0O5@n4w!J?4G)NcchnPli5P!^iT|3;1sMfH@^)?0+3FxEpSmb$yDk^u98#zRScQ<5vdkj$g6bFKp!+#cg1r&N&K6<wHefsVw18D>Y=K2z7pzujLDEK(byryBbcV_I5V+`+*!l@`U$d3rUe*Nmp(BFklG+)hy;1=6L+qYnw6}5__OgNL<9aq>mnsJ>fC-FyH?0;viQei}gyWkf!;-z<=DDLc(CGwf`MgHy0n>{N1PwG!RAnGi`ddWkLh{ZV-+m~C$~Jj%-33YM%=O&kYLvSvgJiqGMEKx+=RS{_hdO76Tfp6a`wXW*39gI`=z|rG){hA_y%s{CM_S>9wVw`wbMV|LttH|u4MAwL5a8exFu=X73Ms3nt@CqwBPvu3W<@Z+vGg^SQhssHfZ6dxem!=8;HcRs2!|4flJl6*yksZ<gf!p*)qeGGed-$Ggf!51*PLT0j5v0OoFRmoX!jo_7iP8In6NQK-WUd2RqBhMkGycgY(4Z-v>c9>w9|Z&HhZ!GrXrrey6M=yglLjeWRnFwsT#NDL5|w*8i#*%0v)611kT$S=4tg<Ps|AoIPMTy2Vo!Xr;(3XtK&n!8hLm|B1~Zh?+x?`%fVD8JB0*x1H6=z=*R2Egv*MuxF{5!@sQ>U5n1OS;#9Mf9k{c4Bj?@eo8VI<Cs%?<vOV%0lpPk}8G8&$JWpE{4BsF&%_M|%IpBKi*ZMSrfSO|V4e_C7?8?5kohqn54sO}Haf@AC*NuQ1wnl-dX(dFyN*K)5f3@j_5vuR~zMP1v4n8fhs+A%~<$4+PCITn?NC@ac00J2`VIE4v1WNf!>oH~{O!nOPk-^Oxy;$$XjFot%v_eJ0MX7dea7Zozh4Dc`(U;Asdk6foQ8_}%zDFod&~GU`X}Plc#8U7Bw#0AzU0EUt$qJ$^hE&8axdw*b!7uRP2IUG@p*u*;sE|Dv`>i$eanb~toYCniBGi_*h*Z9CKW>O>x#uEq1QO<eL5x@bjbA#BPObrpz<{fJEa;~X;k7uT3*3B1_nRr>bz-LK-_OiI=_o&Qd&hk(H)**KCkYNrD@J^;P0F_UTXyY|R<Wv$ldZds5|=}pMl9-S5|F9w^u*#<BYTRgyQ*1;^(fCjc&4XArB2s{RQR%E&phXLc`svB(mkX=gJM#k*wE10@<=AUI^HHBie_gsK3d=}OXV+Rqyndo@PFW-W>%4XwqS8yK;?N(7a)Gzfrt!ae@fSa-+;wzD=GK+KJOrFlL*+1u>gOy^2Qoeq60#unIp+U^~_u`j;sE^$4I(WQ{`&VvQUL^U9LtbW)^;SDsmp3bY?uH{A06DiSS(svYX$Sky=%`#8&R~GiAaj;L-6>%g&y2N#QEj0z&KKKj!>_NGLHFdXHcN=&DqRJ=-KCuvANm8dp*>4`818hh4O9OAs31ELFyY5sWGM@Yhxy1l}QNSk)TL?JvnUV|kH+B-EiE9JuY!l|inS*;{cJQZ${!FIu6c#39IP0K70j#936?$qe<kpfsS~Ax|mQbdKBQeCz@PEO?FsDa-a-XDcB9oHFk$v1#udUzU(+O$Pr<aD@e0`dW7L^m1Wu4me#5x}gk-yh30jSmsfRK!jMTj9eCXW2*wGEEiyWO1q{?{dR3gSyMjSz&u1GD!*?&rfPBO@$<nUz_H_xsTi(&i;Rhab|4T<4hc2^W>}jRWw|(wR)KzuR&&EnRgf0obZlM1&=>3ij5#GdV4P2grdgXKRI11|Vfub>!ef&6B+8sLWn3WJ!^X{k2(q7rB1T-b<-egT-~yq;cocmQOX7oATqEJ5e~wchExutI&>Y#?rWBbt5iEthJbFIk-+&}{A(<Y(l^Nhn?a9FCnsT5B2oaqej|f*moy($puC1FHf9A7|HF5xYiC93gh&-X}2aQrRozbGHgtE4p&Q}QZ`Vx5W-pvp0Mzu{+v+o<Bg_?twOP!8b{XYf~j1|vhe<cSJ<25a41$25oVO01RTG$8rv9R!#FNdetlLC<&ssUpll?O2ais4%qoJqY{E8bPkN3i}NnmOfG$D-d%FL5IW<J~dYT!MKiuo^uJ?^Dkdpn7H=L2W>X#9k#~GKknyo2;`Lr@qqJA2*dV6$aBBUrpK^CS^R)sIi3XI+sCObB}C&&r^i!-$GZ_VCW%i5l~`C;ZB`|is-+*wcLVy0*`d*KXG&;LNBSz!1MU^nPFuzf@GJ3UQg62;ZVlwV5}&alDXC1G%HnFz6zq?@?)t`j3dW{=l%tSG=hOk^BZdJ`rlEd@mb{FdJ-8Xl4`>QdFL__KFXIdV&M&rcD%tm8pF&zHyqS2-Ee$kj=FqN$!{Q@AAz)Yn9Cix_Ghlz&ysE3R32<~OQ!D@uMGX#{a)umL6A@+zU*P@@0}PEWfTT<*K$gPtESLNhjYZm8%8_=Y8M9s(Qq~d8<c^|!N@y4H1Em5I0V>DIzq>LtCvBk)(N*G8VQh#6EPN=L&(GQ8fSsoi?*3>meKgEIybxl0tQWOkcDf0o7N#A?pNP5bR^7SUmWQ`8333P+?ocItPqmg9dylUq7o%pvQzC2!W%@#)YhUa(vAG^gF1NrdSYSv_PtY_F!1CYTz3dgvYF%WI_`iOL3e&8i;_Ql&7rfU`lIa<OIRHEEs=xytt8V2qWUN$MKe~VJIkQ2A3n?BsmT@cwBs9GK&Ce0%+)Z#JO5GSaaDzB?9KUtSNdNzMy2_Xg_$r)o``k>v2M)mmTcaCwekiI6q(6|_S_;(9v93v*Zb5}>=qmRTkEi-LjsUI#3gd61}j&13Dj(ek_1O;+4|PfP(7_;%K*RVQxg6oGJfQW{yF=tgoIQ81$BaEl59D#pPRY7ak6VfIp8d<kw$61mrr)iV714eJW%X)^SE)1qpT3Aw9i?6AsZ5o^w+_2G$SGIXLL@Oni<12Ko;o!HV|@T*~M+)Dn*OMf1V-R-amETwNXu9Kr`i}JlCy7W$7iFa^X%075G%L+b4HT=gvesPF&Q+5Kw_U{uT{Gx{hu3$Ml#(aQhz}Qx4{K+z`oDCO`}Dr5=hMQ-K1-RWb#)q6<S*MK|7$I{2K4pHf#-wx)yv@isp3Y@#gF5(dZ^S$1I|b!OR*>E%Zo1#8{9(x`>fTs}yj+8<$)sHMcH1kjjHJs^nv&|S0RP6s^-;AEzS802>c!U-qw;pylxHhnES#qbEmCQi=Ziw&v6I{mPbj@l9m)on9HA2(jOLSgNDAWHy2^12c942fYu!@}q?V0ok>>KvVye)x(L_9<l#vGPnV=1-}bOl)Uzg+i09+=rS9E5D!I6*uz3l{pSo6$he2H8*KIXi}dbpIHL7V7otSidb+y=E#mh2A)`}2Bb;2oEy*GMmKoyfzFfG0{<Qgn?7{2tyCu937h5~%R1<umkj2rI;IFg3G{SWu&IZ&5!1D!*<`*}X#gJ3i^UU2p<syTc~*eO7|15m5ZxQ@$1VMlV@kV_J-l>h?6Eo=*xVUd7NqgydlD~%jprhYanUH5jnBzAT02!zx4))o+kC1Mr8aG;)syvfArU$%UaDAveA9cCtCX(H9^1$AaAuEqIh)V)2jBcq+!q@DtawV*CARm2NMMUyZ^W7V2au(#?Q(aMYZ|ysE78Szqg|@y%cchQ#9XD(MD;%YGSO#a+#!PJRo|zmHX$(`&U%9=3nQU2^IEW4WwftkBdCtb<#Ux}iz2iCW7b(uO|~1M1kut}Pp-~v)Vnz#%;Pka?dRhv9a<XeOA8+8c#P}FPJh*qs0>C%>kLb+n8$f3FGXGX#=*-s6N1Af3GE7bUrk56z(ZyI9lK(={XRB0eNs>X?u_>b1BhTtHdEqA>X@f5ja@cjX#)R0n$4bM2!b$J3(OROt^r;)%&VOEhZ$}84}cLyE*A{j%^V`R08}m1J=z7J@yTr2Q$BT#K!}q|lb;IutpqW7&p*|{1PAYYDS^^PN`kKdci@b=;*eox!S!UrEk7|fvJ(!{fMT@K#%NF06GK1t#PI%#A&VizhR08g8<V$hB}NRscen|GX#<@Y+E5wcFeUIqDFc9s{W2?Gv&kQ&-$#rihEQYW0O~IFz2@s|0~xjVA1E61!#ZcAg2dUMzh69mb8c6Z<v`q8!#(Olu@}ht>^fJHUIJp1GN;jiNHBaJ(7&u$<xlh7OUs*Z2M|)yc|@Yb)U@IxA0h@5dPKp-BW|9S-6FVDigpoJrWm&+&*bkb62u{`PlNv3@qyDX!#2`(wMF~A<vrX7P=6mQ=AMI#^uyR#;~8Xf$s0ul#ZZDVY{F8Ui4YR{Mb;8!x?A)#Ft!zIZ-fc4c&UR&1{csd=B%|a4T>Ez@uEG>#DIWC5cAV;Uobxkosi`>-|Ifk3~V?>Psh_DeVI)#_hqX0O!xIdT9QbRNg0Ruw)Xl=i=TbPtsOmk(jc9W<-O|1IP;bnmy_5w_<K2f6cD?xhaCtOesBPud_*lb5``!ci)N<bz$CTanZEJgGzA>it&LjTnn5KuZs4|s78Jo=p1Z-oySRHeYz+ETlaNtweJbNiY}9pWBJ(9LmTmM=r~Pn)$d5$Y=}4zgX%n2SLHUg=QUL5B_?;<9>5BwS2weglMHzol$C2ta#l;jP0C=}^c@%6INHj96eVwc<3Y*c{c<m!RX_>68+Gub>Q_lTO3h34Oui^MC=(*CAu)HBAeLa_D6OafRiiU@64g&{(r*tbZ#->SZw1Oqe=>s3&bTVjj+fFL#LEmLPw{s2vJQ}|mOPDrBX9NNLpnwRK)pFv<?s)KLUqszqM#Jpeiu51^c(<QPODyla{GMOU8&5D?<;$Bv6OC0&r?6?3Vo(ceSvI$n&itby&p!=!iR#P;q(b7u*@QZ<49Re#pn9rmz7WHPNhV4X4d6Cwj&KpJ!80HYeo~riX!B?@K^wux1mz;iauWA<aKD~u1Lu=S0Kgxfh`-Yl@}o3HiD_op`u2*>j%ADf(+M}^{=BQ?hW8>kvrimlSxF<pS1#6t0KJ3vRPYsgJ1K)8@E3wDA)177f<*Ek9Do=XL@p<q&B;%Ls2Z)>aIX&`0jR-sHs_Q)5DnaZy&e|2hjGAz%y+W=-MSk>kw6eSq~=7LwnQ3uG?8Zf;|#K%kjq=nmD%91mK(g59{FpAbFI@~I+ar>oS0^?ep2p`z|>dKJNV7u8G*&J*tZoCmR9_u+=U#((N0Fap<n-dRB|OnW)a}^L+l8?P)vMT1HVIN{fnXX2giwao}}S=D_i3Fc_|o8*KWwwD2JoN-dDV4T$t2zCSrFx%JD}R1r4Af6JIM2Lwska9gSiWa`49m_mh}v7$l)V(Zl)QHh3+}_<^<=IGr}|CwHeuYCj@PzOa4I+!5vJ!Yv>d-!CPxoZ_(Y-d0dkNzkUwgePHthL>QPG8^(=<=If?jx(yw3KT3j4BOh20!N1DC6qksAeln#K*K*(A_C8qIBuOQ*&Y=5<pb3#OpR3R=Epr|6<q9J!`eO5-E;mhQYFDS)eRg@2wNgI+1Txf^7<s)M--T|Q$Ep*>-eF@VPdMy-?Al|WkqnUrGS?I-?vgdT~5NGdT+)V(|>eiLhC&gkN!iSMn?bP_kq<7EWM5Yaq=(UL;jh&;4TBla$UBb(T=eh#^(b+;fb3{yiX=R*Xv4%Etd&dnLhv}u9M}Q5@geyLZ>fL$dH*+&<_)p2UOsU5j^)Spm-b@p}2tcCjV1#7>PRG5=K$r3oo7=6Y#d`;_?C>H5A|z!Q$!9MpR5)Ts@u#g!I535QMs}+H-muBEDd5m5M1$P1ck<VQTvRoVMMzV*UZ)9rK8F14Mc|V32c^e)@yW_Bb~*VCyhgLmC2hL}1)piSv{O>Y!RVMt6~xk^lWvIqpv2yeWakoERFB-obc;Y28KM1fIIk(4+TseIPn(x%@A&x!kmNlrlHc64E$OrPs^@SksCU<5&{@2@x@W;FVec1LPX0pjly@9c{`=X<BHsUsM}}sr40!Lh%=tAeOM^t1>e~`+CwxTa1t6Bg8J^ASTI@61vx1qx>_dD87GxKAKU=S8+x&c7f12pWcuyV$PN7ca7t)qlVF}vdctqlb!0q-92b{b4B=uFWM7)1=&e9yn5QZR<ujRPlr=j6pIi(GpHL{q1|>^YNDWAgR#c-)MmH;4`)F&Lok=m(UlL7Vj}eh-Wkr#i$@R{$je9CRS0C6X=7|jX&9!NRVbi#-9xx>9^f%#d+28mFT5f-0zb@teLpTOe~J0LDSg)>Mqifr6eBC_63WR69MuI%Y{kHmQMW(}JWW(l&rIO!vf_oF0K?K4*l=&<j9M=7xCCcaDZX2_HU>M^UJPBDLKO}^0L^~mNo{cP*G!Z(65Nlx1aCex7mo8NSv{%P2S_2l8xlQ;x*A2n{jK2M-ymztm}B`oiHh5AB=?rm7#1*>2*Rx#<Z@X}RxA(M_+H-}IG$-v2{*v^0fYo>I0VWVNisv=Ooplr@DO5{T(AZ^TzIr10HHaNxkB5zmi-2-pXcN^`WH_q=2_&cx&=-9S@+(R-J5nsddoyelj8`48D@+y!V4+`1p^ZU?lsARh5}3Ai$GT~6*81aM8bMGP#M6ZsZzU6Io6XyzzdmK(mY%yH*uXdc0wm7x4Tu<)crS|<R&}Hs%zP`FRLoHv$k>^IXtRhxE5Jg4BcgW?3=8(qU;bYbWG)Xp<qOqT)ODOK_k0pm4R9GPzAOKnu-Q>f+$nz)~a63Dpo5nY}yKj^=+cECY&Nn8_DfeIan{KiU8F%00BtszSCLjTJKs#6wA5=@#b|OLBT9vBPcdr6v-X@u4XPQX3fCa6h+}n#caWAVWFt4sP+KJu7+ZE-5XKag`!t_jWGxUdVoN@%Z@i<f&zpUqgk5Eu}lN0@Yf!)K~VQ$k|5BJZFT_2*J&fv3Eqlw7+bx<UHLe%1ft{UzH%yODW)c90T6);Ocro7i(4|#6RzLP(va7}6g9F`j0-SE#j@9@MO@?w1Mo~#U^{13dAwYyFp$J<dQ5rBIVnSmNKtE>_Thq=atwt*fno|ykIf$@u&gRg6-*Vh36<3f*9thBI^v6}f|1YG43^FYskF}%i%6R!vDV_PEC=a(Db<Wj<$N=(VY$W@+<t85thjPv3SO5U%N*ZQHC5)NfMVdJhlVO?RHh=n2yX4;YNjG$?5kIWO`Xc(D3;1$i7K=;hHMxa^`UFVa+th`)Ci0TGOZt5ds<LS1c30S1qpNLg$O1H4jg=fiG>!yRz8Xp2&(wHnLN*U5P^hiCx-akA<;PtvC?79e|)xaHg!|A4QH}2Dw@w|tB6{qi>k_GC`^5bAUYWch`RAefDY%-#PU9_Ol6EkQ{4u^5cbm|4_c(PN@W8zRWktjwz>d0_eSf^!e1>L4iQqdrpn@p1BwDM2!N#s*!$o+Xd=sK{n}8l>UD!C*P(;CkI^%%mA{VBwH&LNLja_W3%_CqrNuo>csYffio<~v!d~}gbaG=;L>88h<^VYkhu^KwshL|4&gZP%iWDWRBFwI>ForS6b!!;mYfYOi70X2|vOZT;LwvCTn%@q$C=srLI^1rlEEkrG3bODro=8A&12CB>huQ2Ly1gcE6Hdt+bu5jTL6{U3ZsgjUG&V<TCc&B}@jjz`uh#tob1`k&9&6Y2wXoR)D^}KS1uNcsq~*ONt8;CY!K`JMC}u#svRGRoZ+~s(y0&@CZ(CLJvM?TLEz6m=_hM7(t%8-g3}9841ljdqbU4Zu$ZDBoTQAo0f>o7k+z2C^9@d4jb-5QPbMaUN*NU+pbIsUwO$htC`<RQ?#ROsdY~#fRWLM+bZ5I^_)y!w}0JIV>FNlJcs<jQ$snUun4zb&q);F%J5^XlE!9xY2f&xPY1qP~ld&B4#63XVTb;s5%!M$5`Xdu95U9=j4^=zQQiqX7V5!mf~{>?ES7<WpJae9j`o8s)I4pLbRYS#^qE%w_AQrK;pmU~)hlBSP@*{B<JstXKwGMP;1l7H6n*{a1&wuAecH?^Q-zHCmAB%uV|UGTZRY<6F@7)X`UD9lZn)af09T2)U)q@p<I-0$S*jpEHG_vAtb0hpZRnxcvCvZ3^B37(Vnvzahe83{5~m0XNdn;<oaDvjbc(mAfRMu0R84BFdl8fX|WCTI>W4w;3?q)swa6o7m;VE_|+|4f=BT_kXzp+H$^knnCUYKLO4b!)+4%VsfX8NRS}xk$~j+!qFdai|W}ry_NO4Z&0uzATnz70z}&dOdeZzcwagg*HS{BMMYOQFZj_Ll>P#_vF7fCk6#}_Z+1!z6fD=Pu`>RIhp^iA?$~eH=p~t;1X|CLZ7;Z`Q8rB=hWi_PRUOkjUNBubTq!t>72$nX@D*wnNBuDzTshevdIO>a|fyXkId<wPP!R-N++3)M&wHvUHWX%H9Y7KE=1@gB8gJE(-~by*C3oo{zXWq$EF^?VMf<)vhXy*K%<LJddG*;-@9vH@W`YMk_dx0yqiQEe5cZ<(+OmN4fM4cU+i|zIoBM*HY1W4nG!dFG&Vq&PQIrNa>@vF2w_KWu^}=elfk)b?%l~pW0b%J38j&4>EOGC$ZVL-=}+k2@LcPEaQ?UFQKW+A_jAu{gd+j2RZ5y*Y>~MbyJeA)(I(Dp9KPDqoDT6NA(CJd5-j59-Ro+`|EdiEBsBP~$`#oLBGQnkNQfl#RgsWjf5$%ac$oghu6NY8mc0Y?1-Mx2!6y6Z^bp#teN%r-f^zR1Et#k@ISA^2I+0CxPECw2*X?F(e}D(Xj<m6dY%+S9XJ^m;_UJZP$d<1zNL-GORu-sP*m32mU+xp_M}&l&bdO=pikLqOzO`gor1`$Xbu{{FnH)VHPi)UUh$qInv%hX+GBT<L8zM2%$#X+Qf?6esg6px}B;c*!osgRT(M%@uS@%@5kzGsaF8_T(husa`x8LVUJ;H7}p?vT`8UMWpr}U=od#z68kf`_~rS4~M7lzU1iI`SKy+Z5!3|X9^(A>%X5D@RR<8F=7E_ZYt<;Q=MdnxzOfyo0OV8H%_6loJn@U+r0*gWt^{JajJC;&uIA}Fegh?b(jRunLly5V8?bh2Es_S&FW^-`^67sb@R5#_3n4@6^+x<T1$l1$M86KkLX%nuI|4yNj1!tLNPrbw{S%cdkXO0~)OY^p?Y3WZUY|B2W+gAju&yK3{ut5T^J%SP1{7)$wh8u+sm6Qc^XZZr(z4)z#!i!D#?E{0ilZVDt^E_yZl%J4XgGd>9;^%x)Hby9q9Cx3k}P{MvUF^;~^xI8i{raiC(@v7=V6j%!MfzWgSr#&o?U||~yRUr<qTlN>yx89Z}v6aI_u@*pZu&w)kZM`iYpPS-?%?y9OUguPeJ=rtN&wb2<Yqm$_a7Q_!syzFyJz!upm(6CA$xv7}oBzqQDV%ePeurIwH!I+`cG;pk*`xIrD?orp5^&M|^h@aS?>)6)cGy>0v@MXpZ$d+fqEH~YEN8dcuB!gK*QvdNpDV5yv9PeP*lTd)b{BB7M}>4nWx{K?#`S<q3z0dAETyk~K5fLQoCOm4Ge5f#ckLE<-QW9sKA*`V;aK~uy0KP>tzCEL+STo>`r(edESN=Gv%qL0*gVW#SxE0y3k_Qn%2u)H&0((FV;bA}i{J5oI(+KX#W~;SlQKdHX*+E9nz}zqKe~hM9!1HI?NRj2eh<38!|2o<#wQ__GQO8oy4Y?yl#{xbaMFgaXZL&UvRg~|k3RS$ozXc+ozr*OlhWDGPenL=GRoLYO?;g6VWiXBdqzKBoGj&|?c&Et=}YL~NgAVc(M1Ynv#0JkxCeVa`Eznh?`9gm`<-j9VlrkFg=mZqx|<GOLu#S$Z)Ggl)xrV<Lc$(Acyt_e96%fkLBbp=uB&Mq2>pJDBqUTJea1+m^T2Qexa7DYIl^awg!Z{q4HjJfqQS&}<X3a;M19l5#J<UM!Z;xkm9-)Eu+hj%gQ4s8dF)CYsuByWg;^E0%r$9(&Ni}~!5NpOvapHea3Hh@5E}45hrRq<N+8uNUu@|MIlk+j5jr2eZ}2ND>?OATkK~*i_%c23y1);(<6usHv_eQ2f@Cs7#L-A~MX+8y5m>$t#*YsFUr(Z=AYS~@A@%aEOa&3D20I8fRKev4RZ~w0og=fSlW)!#-80bl66rrD|15r882e(3K*@72zKv<x2d`_rVVfDAzxgjw+fHL$1lAE)L#X0xIdZc;R=X2B3tmMHWVf7o9bXu0@3y)88Tu99C1GvY!;MRAZ5p&)6oi;3<X|ks`CKAaMLTKm1ndvfv2VSP(Vb0HPdly{N=}kC8>VbF8yDdc9gO1NM6t6$B2WtP5F6_cYlueDWGo)w!)DMPpp?yGtkNco%wHyU?cU?=@pw8`r!#T3EvL$$EnY917i1(zwW=HY+QY+AD<`t*p~Dy$6=OtQU;#{R00B%TKmiUG(16Md5voQYs0zUko$CPrj-*pLqweUiEglCwbIv$-r)3|;-bBYuJ&?6d(!t2UQo`RACa~@wLLy9yG#`VEDzLM&=>~8t^NZJlS+q-M3jQrL`pdU+-ywabF?%Z)ga=osp`0%6eD>_TI7&!Fiv`|^XKm`n0X9nA+s7TfIjxFmTZ1`EXL->R$6!7muau~S*x4-t06~xdvrqsW9urB#@n9?xN#ih3)IIcpNK^_>MTwzOFfPTx49YlUBtZrc7$6t{Ns<7-89{Frl826gK!gEh?v^>tHm~<tIGiU)OKg|p#$CVdzfv)g2u$D1IcIiW$z;mw{I}C9SuxhrhUTGxlFz#CoT!xJbrtUX7uP~-LSX6)zdOZX1%=}$SISy<&Nx00nh(-L6lu6;l|Z1&ZX|OkdG6W0f#c$B(NfbKp*5QGfA~2lz{*goSH3UgfxZ@{_z+s`Do$xp@=qT_vHnDi!mk}6kz)3I;rts;74p;I7w&1zhX93!9kx;Tb9fSX8tNxCaF4ON$or__|C{CCq(V3~&LU5i)ksaCF58nL);^~4#;AS&uR_WMEf`d9CmN~S1Ng#?Q4d@suM$36r5#awjdUMn=L0!NxvZtSh7r=#N{5md@K{XAU9SDshD+sG3p@zjwp^YqsE4l19cw%-Tz*T+Z%1!R^Ak7k@!mYyXcw~iMKPc(6pxpda`a*LcJ>p*T?=<%n11@9&u8G9pebbs12Cv{v~o;dc<)=bb8EpUnN&oLKsvQ!`(o00DH~1Y>+j>98cG0na@EymglQmBUnfi!Kw6<ZW=oAN%gi%wdOeVru(h&+5{Q001Sf-zz=QS~lmqI}e6mP3K??k432wHMgJ{yrl?_u<PCa$Y$iQe!Ab$?A+sM+{9-2;je|=5coN#b8V%@H4@}@ThkB|wPaMx$2C}@~nJIrNxXSpP?wk?qFVI3z8<$>&`G+k6q-H`YTEMCHc0hP?!DiP)Kf^92Mrsi==Q_x+G<95ENL@}lXPn8%!{cf+8_|DvIM%G!HKfo!aUDFwbO+bj)7u-ZRd)a5_y+(gyqC$fmpMj7FhYmNj<|U2uGgD3*gbjFa@D%YHRzIto>r;!HB8QH!by}-R!-Xn>D^DkBW{xAtI)2!ud9&nq<+U(2Q$k_cHgG@!Qlb+IT^BGw<1i?%Aw$qhsz%T3jk#_DZFRf7xrN_rwiTy-@1VNaC+W6zFe5TnS`<6$oof&xlLMsYkSYaUTa0vch^jLo^cg;+^R!|246HY@m6QLRD@dnyO@b`sNs)StwgcEswiY>V6621B72uv(EfAglF4F}#$56<p12}DTn?i_b*Kx^f1lh!1$7_U@81};t*_3>9lqrI^xn&UQKbO#B&ma%rLYt(ECEI)ZX`DYuU{R*}>PK&j{#T7%u_5vdHzCp8)7x@3lZm-Pnxw9encx)<+Wr-wV%OK|vi|UgSQ=Pz!lT8}C54S`=_dfAuN#Q!=VCxDZ5Gz+TNcO64&kJ|T;8BuyQpwldb#Ga$}7l31O)ETC<O&~c;u4)WVqlS$Xtw;wQ$3`o(o7I%NtkNH%#-jtrb7cS_5IYkm9ZrzJW=>ZP<L`S<2|Frw(iRaeh9r{K43d`%qvRbqYWQcK!*gCCEB4(oOND_rfLo6qr;(E;a+kBapTGkz9uAl^a6|-IGa_&_h7E2hfWQia=fK8ZI?P+5MId7V5h=Y||8LGvV@)Fx7lo5sq<`JrhH7sxD2TOS<dx!;Jd2arPj0O|b_fYwb(xA=(Ty8d>fbM~!zauF+V6|CB?<lU_J6574C#+KoNUOOJ|LM<pF}?V$!kY0sZ7Ks+%8G?9UpCj`7P=ehpn`Ag7N1^J~7pNA<U@JZN)?`I;@8(8mRP(2t05-o=68k`u!xONHuPaW}a+wnTZ1hrfpkBNY0Fb1-OsqNR@0u|}d;UwUrka;dIR&n=WBy)%gpdJY8AEuf^$T|jjhLxjz!hPzJLiKUZZt;#HWpCz}GDB=Ke+uKgi|_Ybudn>GF1h60QmJH@mP=snkA9&3Gp@1^?I=iNj)PFgd`etRZ*mmPdv>|wiNzdPw1bOAx;whaMLv{w#Lxj2u?aUnA@Xk#jK^-5fwELZafDVy3{X?z%qYe_;zn>mG7Gy823VKUd}M55{c}h9(IKf7#v#c1i#V=J{4zlSV|woD+D`x@gMbpZX<&P^j|^e9Q<$f6BE*$bG<h~;Al+&yjBO*sOzsf8e^yE!6l4jOtq1jbd}R-R!J<%%;oAdhQpzGF%P^A`dCAP`aN!?%M#;bSF!r620|5H&wn?3Jj(uch@0GHW8-#$a@BNgtUmVHb7@Q5eM*?7;VFp|N#JLqz5Rsb98kIR0{&hD%4aXGwefHY3`8nDdPLY(3Kv&DLjb2kgm+8m<1)yXQN^j(zb)GPj9TRiaMwf2mI3e%NdW{CFR2%v6vGm7#Lb8c0!pImCk2rS4rmmN9`Ny}VB6peS+CYy=F_QbpnzJEf{1luefRSQj7ttcz90OMwCi~}K4cU`Q%qj#=(WC=a(B0Ic8m;l;L;*$ln_-96WMYmqNcw$5ypus0t&&gu&AO7@7QF8^rMO(6YsdY@=(aYpGPGokGe5xGfhrK;dHt1&vketm&0;KYQ$oznONlTczq)Qr1rF%QuvusN-3%xxq!0qqA)hM_$UBhI)Uaj}g}=uJ#T;2B3-KvcV2Dw{dyb;SM9hXk<yNXs&f;n_bhM5^)dy?A1X@d}(c{C?#ZlnQjhtr%XZmzjci}sUNrM<XA>}Dv1t#Y}`D#+zp4d=3rvn2GX5`Hbc?##Nv^(I;)o2X=nkpUTR)|F{NEzUEo5>Q}r7&*maw+p8u#dU8(9c}Cf^T0ac}P!JVdlKtpepnv!8Oj4{M^Pc072Kmk{s_(B_Avn>!HE{i8jas5{H#iG5QBPb12krh0IPgbzJO={;3%YPFZE?_A&LtIp6HUO3|K1X_i*p#5$)Sy}4uTx1b_b(ck_k@Yo35c?g~@hI4R-&im8bcRfmgW}9RsoDxeFwq`wPsvp@SK<rnsg@uBis^GTgugtwMLTRHuJOZWd4K{eH05SQ-L!}-sbm(=MVNz3Wl4sERU*$&+|A!G-=+|O-s{UgmK&@gDM*okN-9Y-LA!3{yvm<CY$EfwJ9ym6Yl^T!^<^$4B1wm|Bm76^ALIJ8U5v6qShaW&}iJhD@p<I|(GPF~%#^s3yCWTIq3>RUP2(1voq*#g_D+Gul1^Ok3q(i1UcSQDx!m}6EEJ5sDcldd1>=JY6-chV2ljaqxBV-i3Ohog6El@(N3C@6)`+nNgc@O9Be6A6=)=J{-)k=>Jca#TcsvdU`$J9uPXFQOt_QxXT6E0QGp;$pQ^2yDtMh#?9)Qw1q6B@OElmT@OPRO5pASg<Qf`2`XkSgD0LEA+wLMxvw+ksyt8^46MRk~na^O_^ogP<-4aT0*AV-!MnSod?g=--`wT=|k3BK76AqQuWq=31E|1pYQkHn(VfwysTfAqhP)-LN(zl?HE_=m2=i8-lVk2unlkGqAY!ILvZEgc>7+ecnybDAw6g|8_X<s<q>Cj8-ri*u?McMBo<h28ZjKH%?c~x>HL(pWcXE*F-^?2d2z+0Z}uYX4M*hA1t%ThYEo?B5SIEMCc^2>NHTM6<j)8xyA!Cy*8v3_WQlf44Ca{Hq>asK*5>au0J=R&;5w(k{R85;N*WSX3>1fjO9_sOJ-W$OlH*xO=i)s|GRo6ZwHe1?b)uq0mtbd<4AqRKy1eAMrMX$VOEh`Qr;oJT+E=E52P=(<3tAzA)O*bbQ8Lopw;?P$l;I6u0g-rXV$bWwEVAnMZsN>N9&gUg@p$LRe{8|QRd(b0nHVRyxk6a+iQV`5Q6fx+R*JabW!{^vpDSP3h|4@oGj6-F5oH{j_u0@r<w|MX<}VA=atgN(2g={T#2N2j0H;@o3%7%1)CZ>?QU<oOc<S;8T}<nYOpMbnpr<77R!#puY@X-5G0)$7&_U`)@7OF_2IKxX}wnmX0ZP(_bnu@fngG}p1tH}Xr{_|CTC_1nJ-{)1}_km7M2$F80CK9dpCWYfVV0JWI8}oWfw>a0~LNUj*gx=0G{sv%!oHa6gbeEdu>AM*h}+GVv?*!Ttjr%c<&z_BK5XKfqv<6=oI{nw(-cB?7P&Mj@!%Fb7Nb|Q+&*%&-tM@<6zW>^A`8=!nUR(;XZ<*JRx>I25O2V=*9{4sI{dA^>{r$$m^mx2Q4dv7!L@xAt&1JaCQvI{E3H`N0<vdA!Y}rnXosG!i-nc%Ut6vA8wdA3rtfM3^owSNcfertD-s1&sq<SCt;;R3^zq@2+@3VBW%5Zd(Mrs^i$5GV^XZaLsAF)YJtsN6a#CK(nzj+Y)k;+KT!%dQS65nqx1cp@T5%v3@T^Gjyn?-ivCh(Y7GK$a!M62FcHZyRB_+(0cfpLK{Y(mF@<+LC>`%O<@v^ikl+D*$53gQ0$YW{JcpasLg$RxBmzIjP@x5NP$KR0JOZSP!AcGxfXIYEKkvL?_6*zG6=oz>s_Wkgwt@i@7uXD@w;7kh9lQl{#OCW&DRE;~OaDy91~ry^UBBz^7GP4#JsWLknKqKp;3`~eBd{T?|EeY$gutz3=i`8ilC>_vQVjWJmIf1Yomd3zEtAeZh76guPYXrdj?CC6l+MGrrgVF5LI*8jjL5MUi6)ZoQllVi%HhYvex=Zp0+4Ukx*vFm;HCk}u9iDmxfZa<e_7!p<+L1f6Z#6QSR4`D5&zt1!ad1Je>8I1@K#Idmoh3huoy=&q|ft<K*@Uet~mO-O%SF-5tDH({JPzn>7Zx@6o;eP+#kG~;lC3H5?i1hbkEvs<JcBkk<i03u_5Sg-pKQylS?v4yYlNmogm$7&xbBt@th6xlQ4anH*As&fb3=ktk*%Em&WkfAF{d0MikSqd|sCwHS<%r7B>v|1(FYlE;kRE&=8T}vfe1iLx@fBlE@G0@B%HkacRKxp*TUa2CDg3c|MUoR#_#G5{ieqh`?^J1Uy9Z3-N-~)wO1~Ey0;mU~?0ORRyq*O}{N;wJ$)+9O-6NZBy{SHq|JZ86jl>d)VN*AM?>Bi)7Mm1ALx0>~A_JjE4sRrnnd0i*ry^j+!sZ^svWg%P=>p#dJ^oS&Z)0Kt<N8@uESoC;R*s)(d=>^t%M6VrCfy7uA)4sI2h}6=EMJthYc^i+-b8o}5HTzUOl`r=tacUC+{joEu992{YuRAo-LNjJmU^_P;bXHksE-S^*-djkb$l=V1;@)JK2|+MbFw#JXjtgK!YwRw>0vBw|RQX)F3vD+lK=DyWvZuU$?FGN0Cqs-URDs0~ED@@v={88}Z0wYJ^MmySg3n)bMPMlJV4hRWM6WbM7dno+4$QHSJ<8#miVL8ufgNNp#DIhOMx#5B__nP6Yasvj`YCDp(pdGKw9D_Q6eUmlfgE^IanU3zt@J9L(1NU&8aCl)3TY}(z1c<YQ_+#ZvFe$?Rhhr&oiaj=`5p!6%X9@smPgJ8YX$6S<dJ%rc(aStN4>TupSJ$0IAw8{y93PlwDRt@8ax!mg3_TILB4eWKeAYO2G*hiNolh9f0ru?Y_iF`>#dR(FO4^iYxH+CP2`;%=)<QOy><M&d>Hq@U@#ZQol@FP|*$Hjh^PPb`3WFPA?6sqVUDJXEP-Jt>9Yz^hLeg9GlGO4|G(=q}FfWNsmtm2^r?}}4dyvwL`{J}_iY7li__dQ>#km>b^u{My#jU%+8?lqXpo1}#G!#$<+SXS4~d-mHEWa+_#>R3xL%4U*KSbS{lYF=5mOb)|h-t3uuL$+1TNxSSh`9R9)ivB_(;P7lF2S6q!lOdzEA8Y>rQQ-*3P_6PkvDVY=pD;sSaWaC^m+<haW_$iQsO=WI#xPquyRmo&h{n9by|MQ-*r{Ak=mLN{Agh%lb<KmO)`_HX331$GfHx6G$#554L;|-TisD}FQ0(7@u{ob;Ro1kQn1f#E6Y1Cwj=ZO#AmC<<kwr1Q=tH12wbte=J_NdFLlYc6WXi?<mhC(qA?}tuAsXyq)0-=7v!!-1ZJ(2X`+9y8LWoN2f%%qHZ8^Hi>n<ccW>BA7n@S-~1p=(MsN2{d?SqUheziM}h3kp7wUN@@T+sKSW-R>p5ot082^ho=7CuwSI>a&uw6_v)gj!;$j16DjjByEO;l-gp+#2&9mY@VJJAEQ+_Z_7Y{3Z!p+@1BR5lB)@X3QHM9^_f5)ZgpkbO1ugfjX=5JfIsHNDq**T|gzkQWzW7oG^W)rBIrG`8dngfSuasXNqNbJo8}dzfpwtM1^hE8bec;=V%e{?5HZHW2$wUG_iVKV|VoVlJRW=CfO}|XbuOW!-0_uLyYG)T`Xrn-Pw6{LL)<V*r{UuTJy|>Kz~6_+_oRaM4JRzo_zAe;Pt6dS%ODPRiI?1kyRi6L024A1c70Y0f5M3F!eGTa5gv$iUhTYQqf2uqm}bwNMHv*EH?=PK=;b&|3FXL4}gmAh$fghzgX%~1KS0I8_xRCK2-`p@g$27VRrMHXyeCsvE$RqI#?}2v|8^TH$q?tk<JC&<JgJz<pA|^0a*D_%5Dn6AuS_$Kwi<;6SI0_UTvqAjU!;2tn!|*$@IaG(_?@`VHs{S6IbamY8E&d{L-Q}sFMs?MB!X-A;rCCG=zdXkNB$RTs&f?vJzSBsm}8#q*=^6r1Uiw!1%y4j5U$}KiT3ka3)sfAvTN%T@*|-E3g3NR??R;Zdz$DV=dS;iI9V8Fpo9dmqZ<mEH=o6=f_K!`O5!gp|}=IiP}QsJB|-fG=g{5-4^P6+g2`{_HqYVv|3rYI;9GxRuiOe>d_fo(ec<ZSV+3udnTC3njqPAbgp9mMV!O(?upCtwLt`Caf*eGy4R};p{3kIy>m}$vbd6&I`~_++1C-L9jbT>``q2yFMB!6*J${W79dG$W^f!%veQ1i?$+b70Sp?)D*UcQFiEbc7VLfhCb+%tq#Y8GfQ<h#C&m@~ck+c#P$Cedo$AvO`)l`dR~<3Q8eZt^+Z&##ntUP=N6~f^^~J~8SonJIr<f9w3$so1$%}>1p(y8gDlA1<#R-IcM9deIx=xq!P1q-`47qC<4zsoHRu~%wVCk|)y&BF0sQ~IcJ+9P)nzUwB&_WDd4D5EYlBonviGgUmRRqylCaCV_CD9|t{IJP~^=pf7V(^0O>=wX{T^I<A3gZ?cp7*m0WfAhDV)SfSv0FyDn@A}r57##OIfVWDdDJAJcHx}?(5QmX@#NAWQMGHyFm*`whsg<wF@#r_g1zaI8tXui%{ijZ<HKBPSMH>YE7jFiQ+h}Qe52L8*dHwKV|mv*ZUbAEkR9HW=IM?JgM#$H1cWvh8v%q&SC88~sj7;=OaxoDWrgQllL3K~$+wY=9r&dNY2$&G;E^61t9y<=x$c#x=n6IRqWvE1%Das+j^Hjm0Uu!4O^XK&fIV1j46}<!8JV7(gY=OsUmhCQC9DDD3{G}sZFx_ff)ljx&avdBJG0060u}j`d*e|}^&zz@B^9iUFU6Ypy;aF`9&;*ZIsz3T=qPzn4Q&aI^rXE=Bb=JLMfM-*IF}?JomMAkQ0Q4KMqdXmlmyu$?5#_ZD3T;7yZ1Zai_YCqgXA9!7*a&O>01Ce%c>(hx(;WQZhQyl1nog=Em?|#oz_guP41YGz%ocltw*z}r;tx$mX#UGdq29Ww*gA~7$cq!NJ?6^w>G&JX%xYc)%ETJ4A3WP6M9m<26&G4k{&{S7p7d3$RjNBBnp?|l_?jiA7Jucs9n|06$+N9;i$pl;Pw%>MGwUvplNVm<Mc(>sOqx%FF#kdMRf>2Y$L`11mS#JAheAwdz^w)@R90^_`ipsNc??A&~bo8HMoV>PJ3r^LmVo$2(+~V$WJT@0@V!<I0-jHaQC#X>V6C=BcT^$Z75xo^5$GMmEk3q{7uU}FVvIw4dGp<=#$42Kh|388n43r@rJbHj2Dk1`ZYzq>kZ?CBOcqBr|u=O3jBAQ)9KOrs#5}04XUdR+s2CuGm~bls%i|apdSEfm~!sHZbxfy#!~+6eFC>k2+>CgVm~9jK=nuF<&sFPXBHQb(m5e4@g!SaPjatjK#(}#xuFK08%@HKu%-2|4iiDF6z$+>?Xi4A^2}tG$3A07RMw#DIoK3FG^2)A&dojv=G@y+_6C$E^h-xg29Ea*JMCS<Ur0gIezTnIcf8B>AH=a#F{}TNOWlVIZ^X{B2pC}x1O=Lpk!~?y@m)xBwfKtVeZhQkB!q^QPnMKBx5E&P*vq>i1^7cvgcklNgs{COB&zRZeps@`Rt4yAo7oVmcbpb;XMN9$a*}!!##>ld<A28Qn~z_KcY0i?;VEs=Nj)8_2~oIW;b){}O^{o4Nj|YTCw`j9?Hln&+DEf-Z#o|W5ygZ(C90K(0n2<NTn17BuyAcOdi)eBs#_;n65u&00Td3<HI1KJYg5TA-T7Yraj><V8!%qE^~l-(YtNPQDG79iq-8h$R`{4%I+DVz&{%uV8|Xper>6uPctshk<8^^_$HL=C98kHn6N6XsTu|Vn>2V4F?}8#A&;0TcV;fm`T)Rlv=h)W#37t9W{5_fic%zomxxC=WkIn^6*Ap^ne?qhzwW^sV(EqhR_;DY!C819P`gLW7%m=eENo=x`uf}U+ud;msf?Rw%YzShKN%DdyML1tG{dpHX>Y#<sbJXCP=%JV0H?rKH;*VrG8Ft(0+vw7KZIQz#p}6oojx|R~EAgqX?d9<fg$vXKf~x>GbB1BejWVF{LNyDOiE3|tA_zrg;YltU)%hrKN^Z{0y6A0vwidWt#mu3JK{YPbXfRmFh+9Mb1~1doDab&QM`Z4rZv0o#JAB^JbNwdxi*tEloM0^~)}K!kQq#R%g*r_~L(H{-SqQ-s);uE`Uf}2n_#1VM;hoyBo7s5ky2`0L>83_$=No4~%bLH<W+i%BD!`MHy7hPg=vWybJNxY;GFxD`L1K=slDCp9V&^d)+jMD)5NV7vbt_XDC5H@PagGwnb!`9i`~U<qG0;O+(A4@c*&XL=tC6v3@1e%d`locN)QL={Y$l`7``YQ`eX+2cq%5K_POp-kbI(@W-bkyBtVTo3Y$0e-NrU0l5l=FoC6suLqN)t>&eEGEp@ee{_{o?~w+OG__6}I5@cuIw2E5xQNLm~uGe><({{r+!6mZ)#K{s_%At5=V3yAy?bRZ!<CGKORG$!dm03n#bAOIqb#$n<S3m)o#%O6pF^J%)igaDjwe^?o~_Pcwj#v^}5r=}J|8(gyuP>B{=v)~RLm@49q7Ah&-GNv`X$UkG~n3GRfzYjKx#8B|ZeM8A6bjOMiITk6!GvVPZu=gw^jC>7>5t?9@;9l{6wHG>*jy@;0Zv;(w{D{D-pXMS@wU7yHrC(I_f5uW#IJF5?yAfyt47ges6$}A3;a^G8y}<sEe;`JSvL6N9AUvc#pLc{Wo7FNovNuzN90!<)T;LkC8y)EpRCf>eGG0s_sciB>1nS%c$~`HFs=14Iv7e%~A-c9Zfv^Yxg3gf-^4jvSc#~|3&YLvY3fPo$sM%BELJtm~h8Nn846(bU;8n{bX>K6z+vI8RqP|LcZ%9v^U?HpUrog9nhbcCNeJKlNdp98L@g;3*tcBJY7E%|6*_vGh1){Ya?q)-u3-cthICknLloKr=35%Ach1!HIwKfyz9J3<yx>&ojTz(Qx`NFVf*BTJ3;rMJ{o{ndwRqyXBN(lLzV!tPH2p+hFK65%ChbvnVDH<5ldx5ApP=D~h*m~mj9SMO-6HlI1hHz~MaBs5DITjYt;=tn)?C*DA2*Fuxk@*fr6X@`4mghmM&>SW@lYGdOZh8-~gITA_HN2e!Peib5wMI~gaRdW6{J?~{u2p!I*^u}Py2F_i%15sNlF7Om6nJI5;mg&(>(xJRu6=D`vHzip%n^w-PeXhOFDwk^Tcpr;Vb<$U1)xx_XCp(HlPU<VM&M*r-s36uXUPLL4!i}m53xi}$NaBm>25ogWyULb5V=8T^-BsvN&@l{nfTQZ>O&4deK1s*yp9?a5mGPw9%5^E+-y>8rC|Et0PkRfjH5V9Tp9Td(n31g6`#|YrF<a|hblTmnJGlh-Kjl!(bQUkOzjvtT-Qt!+Ugy9*oHSPUKJt-Z0fFe!0FZkzij?1hM3jlCKA7CxyYF<AOc9&f3(yO#<cd&M%Ks@+1I{BNdpCyG`FeS57;2TbUA-MjBq5j8U$C<KYm_cb_G?+_wD?z?Hg@StlWUFyG=pz7{2&UVK)qNzYGWk$BJ2kd?!=902gp6LnNnVKzBtgFpj@=j$k=B=PRM7Vf~L%Ehuu1^-1^fW&?%F{AKdVY+g{#X|*{u%pJg2fv4cx60<v9sT?k0Q3T~~feCx+jYw$x`JL5+Xtb?hg_h;l$bY@N9AwC@6a`RV(FaDa2SyGB1v`%8>l(WT!nlkvYblQ19Z$bNEJYDuyBUK<&^4Y0BU!ehjqo4Tb5C+c9CsU4QYJ$D9kg7@cj=7zjG*b&X7?5jMxMh+0Z0>Z9QZ^W3w3C*L{0*dD#K=artrC0RJL;@P1a=*GNgIZjoM%Fr9{~i%nFIR`nr~YY<;-jKOcyj?qMaL)L3QvdsqZc8rQm=S#XJ4E;{`Yl55|9TNzaCYVxG3;&5*$zu{zeJkk9cn@GV56vM&ZN_7?MnV_T21fdZX{^-u-mOGS@uA%5pTwSz&3XK!)EU>uYRY|*!MLQxtij#GK#`#Hlz_WJ+*fg<51<v~$o6y26RENa>OteoK2UgLTfQyC;j7Gpm7<uW%<c-I+(3|N2ditV&-aM&o5Zn^!{8{bH3Zzk&oudt&?w;W}z@D{jgCTk)v2U?VzJHosGOPZme+@T$zFx_s8$+)Z(pxYD$U6c+ahai1Hg(io#$7FC>4Kx#*(8(QaXJLyR&D6#G@<QRhTJ@9Yx1C+r;AiUf=n?;-0nL7yc0`oWS5O!MFJ^h^TTV%T9ZLw)Klmg!p+{3K;e&KPI8N37wdOog$=iwGfs<T0$bm}bP`M8V`#LKIE@1pao4&WA(F8V2?R!M*xt256jQEJO^&vD%bC9+NhAB5;M5;N*Q2mnzriw(d#^K!gsp%WSxh<-_%{N;OpQJL7g9CWou<4@OH9bSGny~urfGBSaUL71V9HIEDx68^0d=lvt;=UPO;3Y!<Ev}=dv6$Q^J^<%x$*qWwF%#ENXzn>nAXmN79SSyz=Z^pESQw_3*Uefuwe1W87Z}3!(nUV%&y?e7%A}?%K%2WKUE9=2X((Z<c5raCWtJ=Iz?uTGKe{f+qVOQMGsfDoemB8C+318kD6{|uLBGeMkf+fJt}buhCq#&!SMQDs9d=#w=N`5zZyCUR<XA#zpY)N+wZrXj&-{l0a(CZIE4j_`M6y2SQN4RPoX+X4A*n_=qR%ry89aNRQ)~r8K6O6Wv;VJQtunhVEDfQZX!h)Q1WN>B-k4JtQgbr;9_~}8sqc|#;{@AQW$J>JGy!JB_C)y*{$dx%?k{~M9h#j`43d9KO4tpt!<}-C>yop3tjp^9zjaT8x;%~&fG}o<H(^>20;+fFn2FVg9zyC9S^6yR)ghZCTQYouU%B}n7LR!tww!f^6%tPT<iJ&cf355NnIN-uy?Zc`bcg0MWx4DyJ7pkX<r6CT1uKv7F{kB*55DS42%u9!Zj`fbbFR>ypgjh259qL^=6w$C|h|7o`FZUV@=Jb0K_?kAedius=H-Zv~C8NjGSnV9`LAAH%uf|SVvzQp1-^`1bya|203J4%BmNF4z((Npj_7Mhs8-2XK2|)yH#LCtCM0Y@MhK1<XjvXlIV)5CBY+|c4nkYMe<G;1oE}dq6?(@j1*oF{Bw6lJ3cUyuP(!Bs7VZixh#UJnW9!a$_Y<OgAc{?H;$=l9MtJXHGw-#c7XKWR!u6Q-mRu0?QH!xVbCM1k^POLW4!Cq$%YnyBMD5c+|{FQMJLTl6~1;w{Iz$5;g42T*r!1IWb7G{3lKGgU+0h){aH7haTs=IcwgSi1Jh9miG<Q8%)7Evv#jc^LF}gmlIf@69Z@Kx45GvC#orOy#qVEfH?9EG1SY9WG%vzT<e;Z+lo;)tTnpy#7O9L5&h#*#Ck<x>Zz|g&JX3icXFm&58y7bV@gGBAJ3vbyJwpqm7<?^vG+1&?Ad-BC->@cI(IuKS59{vPeNDTYl3G%*fUuYLDjU@oD+Ctxk$f|~<-H$$&~ed{5TaezgJi2O`$=GhTYc0Zo4%?Axn7TgTTNkfG6NNY4PV+J?#+6q>KO<Egu`R0G!PC7^L~z7acu62rRjcZKpQ+7Yj#;vdZk)O#1IhUHI@skdXkRS4u6wh6XSqIJA^41R}HRKgOfX(-ogSv9!4HcH{l@Xo@s-?g{-?mdUO4;f1w`Ls}|v0b&P2*BNgByc05m(m9RN~JGV!%gLySo_!;S-NgjA?Pe9)3Ylbx=e%|~+MG26)MJQ1dlPnI+Ev*~s9F?>4ov*BFrAfjxWpW?(IG`r?10WvvrE+N)Po0asEXp9(TR>q$!5X3-s8!52x<n45padd(Phk`}n_AVI4+f!LPIs{_35oq1o8c=o$X$R|3&Dp(N<wT#1FmPhH5@J=E5&ZlgbfzoGte#K1P5%t9bXKekGK@?L88kb<Aw>3tZZ(NMn`TNx_>am0QcGQV7sFNgp%A-Tojx|Dk8Z`O=Om#A}830iO(tQFj<?3fR;h~850rnC0y}JH-fN2%8p3$w`;+!sg%nt5<2$P<Xy%>6@8_JmV$2l2-YZE;N1A0nsLEuaAP~V9<Q29M&&hxYo$49XekQogVfbP$m%l!VR7dVk}7jv3!MHdO@#W;IgyZPK|0a8!3#fz>PUU&rk8f1PQem;usO-%lX!3Uq9!*5X^zbnwOr8nWX9z-;P4fF<+w4?lY>RjJ43l3TCu7wAKiBJyF0j{sJKL@NI*iTl{9#9-a6j(Z)59h=L{q=D(|Bs?G5+D<(wz=tXupj^0D{`m*Q1+4qi~<hzEiH`6M$*&r))nbIIwk!!19gDhQzPju^^djAvIxVWdt9IH+gGNjqc|fV=`CsNZZ!>>2=y3Yz$0^pAL;jkYJ5{s}CQk<C#IhnYdZ;-<k|^ZHeBmfA5=yC`KFMD8;+Z%MIx>$1xxQA@zWZfe@Y-V1-6Rv>l30lmKE%K8F^)0oKLO-JRq8^MXE1;vpJEexBJ*loCZuoV;<EHYSlVlg?9$nW`z69HO!QA+~wMqm_yo?mQ|K+Q0!N;6aOfhqX=+&HRF?Pci_3HMapOCha{<L>`}TB|>xoDPeFjQhI;c4Bi4PPlxvaW;2nr&GnrLlua_n^M1ueQvZcNB}@8rP>M|0_fUtX-*hkJ1418DF}H&-ms8{fK{O$A!kft0&X>E!N?kVv(Xh9VEGj^HsqdWffV|oF-_+0v|qD`SY1O=A2*k=!bwr8^~57ymlKuf1ts6s(_{loZmnUtRA`sWo`A1HCwtuZlg&D56Sidg@GX$Gb{8l0N~FwuCMN=OFcRIPrm>ExV2$^NR8TaHHTX$}!|63J*6k-MmT*R5Dk|A7O2|S2xTE#m)Q;;NjTfq%ZuQ=nXWUz$Wdg%Xb2+m#Q+Rh&_|oT40_`9+v^#8tqeVo#4uPL8*)1L-$n;OXq1HwYcF`uFK1w2tLyJWci3HQxW@Ogb*bee0RbuQ3A0WU!7`|p>j*qe5HUtQ+b&mh33DpQbM$dR0QK07_MPC=EERhieX!3`O1*z@8()QXnk^AFYMK4c8bU*CT*uR4!!<p)yrXRvc2H;v0u!!-o4k8R$v{GIpq0gqammpLp*M5Fzt_2}i>u6nxAVp#=PEr+Ci-i4$k6EQi$YR>w*<F18n59Eg$_;jR6T9^kt0Sp@@O3#m@?Wy+ToiY;N5KSb54t(s1{190jH<Hd5^2ZfN0_e7t6oCI;BvK}bpAU-1v?Nx70b>HJz-J(Jo>Q5w841r#>!W;mvQJ_d(Jx4R4I?uC*69l_z4o{`--DI;YmH+NG}BS-1BRFTtFnIs4JNwYYi3C%T}o1!4mUPK5`M%5P8w`fB@J9Sa`Z9s)y>tX4G)7_qQG(a?sy04sm)+vIiy{yOu`V$y7B-nSDe8#KH#zrwq+iUa<1ObedpOKeS}yf;E6;{&L3Yh#&whImNKxHEICz8@%E`3<!~r<r^lYjSH?E%X5#p4981g^JNU3Vs`ctC%0jqODLAK1stifiEZLxGn<@ffE2S?+JCI|)j5Jn1XD2gt_cBf5dl%a6HRwj=%RZIxxPc7nAYRSE>hOr>hXjou*k6cbp&a6Xb~gTY`G|>QI8ry$rqZ3y00lLE4pdF#oaNcu8|emp?<2mhs(icEgi?|WYXp)7qV`ur7dfT`_7V%B~^+$4X|R!^7sB+D)^lA#|m@Gtr;Y!K3Ev)eCc^7?O)xYBr)Zb`K)@}k2gK&!jorII$H7>8g!5)j=2YMn}#hI)#C(x2Sk5M37UwC+Te+kVq7Asgx`Q5TxEv7hzrya&ZMi@I}_)7XY!>JxmG6&d6NgPr$HpVb`pgzfB_kp=ww1B@X1SB{Yb>8ph2m+Avk1&hQ3~@Q3<I1(Y@nMf))jFvXG~Et*d9q$h8A?{7sIY2~-S)#vkEi(dB^1*~07+kZ%zAf&g-0txJ{(eQg3I`rtLhfc$LDkq23J$wDa?gjLc9z%*B36zyHt&0&<c^*|BN*=ft`j+qNX;{=70P(-X)BY34NVv?O4{ETZieK%xYO#EULFA}%%Y`te@&l(J_2Pj*96@iyXQewNz;wa|zIT8qCbgC4(&`H=-%`vdiU-~NAO25wD#=14tVxP<eb|&@@+z+oM<QHII3*#BHd?vQ0;CNUic)jIA`HdovFL!l3;tY&;Mb=iN__T+gX@*AvCuwn-K<8>5e6<fc_ShrhTm71bf8*qjpMpPn)&-{cw6t0fOAInA<#{KmY3yU*%O`OrP??(W@a2de?*6^$f!Rv}inP_l^!A`-7ko7|edMxT&)}UcgnEA+9NObP8D2q|S{;l~p>8p9P-X;7Gmi~d-%8fkjc}?O!gJsWhRtMR#^qcP0kr^uQub)<ap^*uVbnn>55i`Qno?d9qHU^$5me+2DL)2W`lJr)J;wHx3$?*jf)Q5@@HordV)&0#h}+M9^koC0;2B6<u0&`TY72QFM54D2<&ur_l#IPJp)R^L#X+JWcG#ITEa{M0!Ne}1EBuWXQ~U5I+c~mHwG?i2sNqZXO^I_KZ-81IXV4+@<sLmFMH*=WH#w?&l|#x<0d?@Ke3D$2L$~w)Y={gzDkfzM$Z@`6n>Q@#x?XlKh*UzhW!r3zzu8tkVRMo&ad3@e5jfYxv95Lij-N1YO3_cdKJBP)+$B2xI78>8FLtzYVb(?sa;Pg?s`dG(w49<3Q~;mRqi3I-_6BMz!_EGP*Wg)n6|2QrBb(77XYV_f5it3G6iAJFa|*?jhyoNPFVeTIK--dXaV>^LIrMm5N>G~ciW2330;k0UQc}BpIIbv1ep3;75Y;QCh@O26{2I?WL!T%;$uU?<(c&lhdlku_zzrhhz5!jqxNHEoU9#VSvy^E74g^7IwS_v!&E$H`4z)kqzf#$ARZ77wS5Tx2K`A;j4I8PDZdZwkCLCNrF<L+$<rF{`ga;@5VG$d&&TamjV+Tg~0&Pm_w*$$xn{%5r@b5Erz;japA%z?|VP(IL_>6Yi-jm=<?POuc@cImtkPu00pU64Q3Sxm0tl1#bj6w&j7SICGb`!Li6eo-lD^?hsd?_k4RgXUPTb6eMI>IG>&86*1d=>$5?q5MbWa2i#hcZWxj!gn)O7MVH;;R-)#VK`hWj_!Yib~oB6)a+g4?JA#Jy8d>#w|F)XA82BXR|sA%&QUy_FlkQMwj=!BMI9=CZ;V)M~fw>D(R75G0KVwCrrFS9hcT0cYXAyD->9KC??=)1+=s?w=qVt(lejpsXvWNw0b>Z8DbbKEI_jQCmR`4gpXy!E0sJUks3^693?070c?ktEW`=<0<>hcJsWD!A|g>g4NS};W^l>kubd+4co6u{@Re;$i__`CjvTfp_KAP={*(2{N~c+-{B9;}R2|U7O*5(i3UHpg>Id#Qszmh?6Q<rG^8n*um<7n*mc>N)BJH^4pZ_uYX=uXkcN7o_xZo1DAYIB`FSd0<I-Fn_Hg(hV;6$Uqk8%_^ISJ$yES+NG^S$9R83TaC;8LooNCH5v6gPBOCp16n*0|(aupvrjO`*I9z2O=nz?i6toDn=+(u(jf?>)h4BBAcbNaygCU<p^PZ$GyesqgG~pr%-v>V$CyG&2%s4Y4!GP3!t~61R$GU4x(?^o}bYF;^ar1I+h$Ku0eE5-Q(#J^%Z98e4p&`>TsPnSdZR-R5Dz%_8oCteEo=W<wYK86(3x-Cf6FiEOsV$|4Q>m(=@<-%m>B{LUrh#O`o<SR!8h|LR=MEGr?Z*ttmHxY@%?1j4e`Ls^ze<8_G#qva$jKn;(HU^7dVk(5Qt)S~3Mm;>op{^kMw{iGB}P(Bse>T=X}AcJq0<tgbb_&+}UF`5wbie~(q<mO3xM0b&G3Yr?&u1E8lXp?Q)+m-cEC<NYA?z}?rd-Fr2O0EC}+~$=Cw%-8*3Sb0tZ3H((TCNntcBdsqEj5|S%8yTgP?8@R-5V0rEeky-s0}IFXcDvo#{SF_KFZpIP}ll|7ae@MG%caLZl$oiT~9nAVd_pUh|2)Mjb9;vnndIm8eZWYR*IehhOFtr2c1FC%*0)(G9>uHkpit7no!}a(H~V7k#0r#;DmP4xmCq9a$1@sP3PlRVg|lQ18#E)Ec{xiXMpS55zuFWi$!E#xWL7ZodVT>w9)fzk?jzMUJK>Wfp+%MP1*4;-<A`UZ*7;6QjtQ!3Ko!u`QCeO;uttFw0U^j$BHh9xVcquz(yyZCiPxkRSOy-bd_RZtFhnHds|Xbv6I`)t=35oXJWzXm?h@h;LEks4LGYuE-*2bFQwA157$0{RtWg<*Eyp#8{%x8EH!dKDm8+ap|Pu??ik6m^J0t<Io`x3oMagh{AX}^<tZof8`LtwVnzuIA80?SqliS@;FN#=9ECKW=`?89kvn`_q*V&MR+fM=72OsH#;Ie8df*q*IyWqxu%>qGQP}^JAP`k>qvAAd@Qq-a6lF}iyCqn2E6w;5fGwex-3|%PNEB~(lvVYR^F3hgnXR1f@G<SJL_=!|O^~P1m`h@RHD0-#fhlD^!)o{_*>7FhN6S4loOa0q@`%{tnVVn$Y$H6)MOhs8%bkfBog&q%C=BZ}WlTw^q~DRr61Y8~Z|OmBGWIHlZ<1D{)~<iQz*uI6r)v30U-zo$!^rVj?3IJZru~>A{#Q5q35JmDr)Gnc46)Y6P)q2nH7o`Kwg?K^;9LJizS!djjqn&m7S0t3^iM07g7yWy3vZ@)As!@ZB{V$8#JK{xvMXW>2ymDCOC3+$Ry%)rr~Luq=1eli*JxgH!!fI%JXB71*b1Y!dqGittb}!d-{&IELJd}Nmn_Mso{<L!X-E;7x0BD%;fP>f4%x`)(ck^kU4U3#Uinl*oFWEg<L3WZiHzf5VkNyAj0zm<df;+A%+tg=#&l##&LyC+JJn1=|K(cj7ShuinCaW2!Hs|HqXNu#V7<?qbT&99WEqwDSB>FZk}FtcR=?N}KjFdEta_E|>@D%G9otH{K)v*IZ&u4g**6*Ss`YB++c9?LeK3>QFsS0A$|7yU{8TI^@l&5(;7Bam-PbTwjWFX19)2P3x7ECYUhPcWwu(B~+P7|_hiY=0S1Qaw<sg1UVv3LUwfzln{Yno>kD*kjFG~Jm;Jodvs`gK^UIH4AuaEx35psz2h$QwZhgU_WzE_(-(NVtGC#BGwdUYYGV{?n~dOA*@mddKwq&XaQ#7(~*FNcP7XUN7gp+kz+IF#Xg<bt{7`B6xvn_M#E+>p6NWk`<F9&DL{&?o8pq568|asI_n2?^mT>Khx1;Uwc$)1STL_{;hee}geqzaeBpZZ>q*nr8BhJZCry8{9X11)PQ<56xk=YJC4Fw5R|J=raOjh(=;QMmgBLrx_UE?8_(%YDR6IlNgChdpD<p{fSs)*)h$~J5i99fc_(JjvJ%_&$3GgQbhcSMp1`ywFU&Q4FoqHq~CbJD*vABxhqy#XhFBDVB2gBvB*`gt?3ivE$1-cpvgOm;7$^A;R?xnS#*|_nG6oy;OlcXqqzfI*ii91<@Ux+epML=$58od8{+kSmGv@=ahhPv9GzUteJYFEj>lYtm_5;GCUanx>t*We32gPTxTeu>dDI+X3>~k0vD#e=79}F-`EsfmO*W;+-wO=Qr3?Dntq35Yn|_l4skC>+ggy;4H;}ehbo^5Opbiwlz^sU9vHSNv4v3x%O2ItcA#>W2`i^$NY(pn+!~%b7a7JX>5^!4=x~hc9sIaL&amR#QZj!MavQ)Q_vo_*%zk-ThwehMz)8PLsgQM0#PIJ%aWE!|2U=TwUi+a&%-V9@3;Cj3W+>ZkNhz|kb<!ZU*V|2zDSt1cFI92QL$J6eOjbi#p754sEFuV#W%yDR)Z6(yw#jkG0GE*p2TG~gB2N%;*!k5&jBTO!uN-fg#Nly(~EnO93MHRFTC10NjfzduJ#^j9W*UAn6tdR4hgC!Pa@VW@FD&UcNQFs3fgz}`Hk@^1mM_C*`Ofe&v+7e0%E`|h#mbfzo6MKP5EQR#gr)^NUKh=*NT8HTTXkLH)G1BX!2Roce15WQ$pQmeHA}tsj7M_W$tAH2LU8sY$w5X=a0S@EA!K25e#o6Z0O1Baeub#s<3Byq3T%^jOSy3AZfIkDcTbFm!c7STOPK1)!Z~zEKmJm}oUlIz$@PwFNiX_7mH=Y21)U@Q!Wb57aKy)66y}89BCTjD&k(3F2{8#_!q%Uk`)WVcAFE3<5oOnH;DrCZG)@lkJY$15QO1I0r4TLUn%w9kYO6kxzjdC#x5Y)T$x_VPzSaW&NL*7D4?B3BSNkRk)w2C0zs)<oLJv1GHjSE_nX#uT-C|Cxv4E?TTZqOUwMTL(k;bFGPWue6{5AkD!KB@wOm9J#enw!)3b-6)PRz%9GCN*Eyu;9rc_!TxrEI=i>9UnQWy5Kq!@Q|HETm^0$k>U-_&CQ?Y>Ul~a9Ks@t)hw7Whn+Rm9Q3{m6HyAGE3pca3e1+3HUke2gNF^+B^WtCIT?2LNul>zg9}(D%_nsEtk~Wt4l%3aH(TIw6jQtY0Pb-*XcI2mAnO4jLfLPMqXutkbevM@58d^7=g+!=55QeSxKD42f`XiPl<c|s28g(%51WI~@+hUDBedJ*c?3#W^RG^+9AQskRB+Y!Qj<jZ_sMw-$-mMNC-wcc!6Zb$;d~q8p0?c;XIqffW%iJ@4^_$a!%Rrs)n&#vG{;-i`o$#C(lBVra#b)0PIrZvt6W~i#8U+^FwJM!oT7iCn5{w{5six3L0ksSsC`P%vNnHRsSJ8q0_-hWBA3gNl1N7;zC>WQRYYh=Ac`fZIm5i=XFtLLLRAW(Y5x;dam7RcwVym(SmG~v;zw9j?<L}@NnyZsw~0wM$-+(#(DeDq%+#%F&~ZrGueh|~gDm0caJ>MLLHlBjWfR%PvZ;w?Ni&VT%?A6Olp&!qekV)9>*9y7Tu*w|L7mf+<irY3TCBOHUKSKSTjvT1LVnh>lf~RdBG#$n0ayC|3R7)X>vluZiQ^E)9S>h7&cr-_3>w*m$9PLU;<6m!9|ah9SqI(Pv=7<Tit+qx8%rON#209NmuPwKeuu1~hpe;@*@6xW8{0{{)`f|Ayl205I6^1u0j4;?X#dzrOERNFhL)IsQ9m}@xoOiGHA#l#LSHV9GJrB@z(2BUj0s0(zz!V2VI1dU1yr(LJ_cV#yTH>7kjt&<!CZ>ld{Yq9xx@ImAwQVwaMZeSZ+gZ18f|&h#95zNN)WS@wkwxPhUS3qrT8nncohCaNgkv~7l<|XPT)w`@_FRIHmwx;z<6I)x{y$>`Djy>6X%%mSip8#qh^mAGL`zUgEiC$x4ZyO_rtyYxcQpC|Kcal?S<&M+SU33O0BgfE(0*nn}dlsK6$g*RP*7jyNv0EN8DS*T)Yc_t7!P!4R%WX%yjj0Q)ut_1?_evf|rS~>bL{0ld(<?iwC-}C#`y~TQZTL)T}9j#e96;%el=E^>#EuaG0kDW%p?nQ~o{><D!;uz#X&5x2ZWJ6AuH^s_txRu-b-fR-pB};s|1xmBwkSRUN5b^n>wSYFT)|SyGwl^b@^5u!TtsHf|1x8*9QEJYj^|+QXe2q+q@@_)<oTC1a9D3A;{Rv5vPqUQw8Jjbv4robi8%7H`4~`?Pz!06r9&+&ZX<xIuP89yUWptl4>IA?XRCxO?)P>S65Ag8-X;$>K{Za6$6<E&z<{4Wy&}nvL+-dsL`F_jR^#n9{15ya=)p(T%EJ#^THRoJ<g>9Ma0KZ8kYpv$ZO$NWyth^(r94&Tv2{aBe*#b5Pau+!u7?1FT9x9)ptWa(r*ti7Yrn-WUilaH*)PmSKx<Qs<>_(cGJPA&aB=l7N8zMQ6$=>uxo;#)tYmB^74UbbU?8@TSKs@(<8D7z%`hDJ9lypMv?{JZ#UF^)K?*^pOOKn-KoKcfN-xuZxO;<W27`K!(z>{WS)k^-w%Df@nXudMKY3p8f(0%8Ih>{xS#B59pSBL?8(F)nOz9WCCPQa?YR)6M>IOO!~x*_n=Bp42T+I06^xrhVv0ds;Tbtx_3X+Oqg1|Wxk}r-D){Zfw!JJU(;sEaAyWt>gf0+;a1O0zAXlo5Ol(vr?@5%LsK<09*X$Ywq$UfUlQI&+-+4SK*I3#il23Fu=4-yM-rZPKHGB96p-9`h5YO>(KK%P8X|LSoe6~r6^GLW^<=3c)k0$H8J`>rmB@Gq_n|ZDiDFuV(&Gq3;WG07x_WE4m+fUF>LK|WG=DkKXXK`%Y4{tNEEvc|I|^Ue;necm9{Tu(t4?z}JEMb^!$8;T2`vN4iFc=^viEQ=(@jh)<m7P#q3J0U)cltq!X?Q^qvEtto~$cTaeSU`TToSXvce6b)3aBrQJq1QiwsK}^tEX3x~sw*%}x%OkKX%PA_>&-`B{jEY4`{y99)VJHS$!o7lD1G&#r<|Tee&j5g;@HP5>H70&J6=o8{)oPRbA`m%LS^2WSt=pYSt#l-jbv5-8WNSX<4VkH`;XC1*$CxX2Tf0l)MRE`MJA+fvRd2qu8P<0+?Thvz;vjelkj0%Msgl!zAj@zwYi@rdC|2uwXlhR=1L{tZQsr_1CE=T4W%G<K}`PrB`z|4&Y7z``&CPV}1-U$k5q%M=f^Q~Z6=xKhxC(P$nD9_E0~e&AZCKs}gy9xU4QCqKv@`Ii}}T3LR`J)L4*;$R{?HacRt&iR!>-K*~CYvEksQ+TB}Pg{3uP0g>04j>KlJH^?rH)ihm1Ju|(B#WIzt)0R7?236q@y{LARx?tJ&m{}b&Sf=4&$@Vs>0CQN+z{Z%{la0T0`FDxRb3TLg7%FgS{kG}lKk%kt}c}T2;svK<`#iCH`~i5kC$hTsdOiGj<k{oytU{Rk&lGALXiP1icJznp$y(HD(xFWGJL0w%go`z$1;zx)T`NQPLQV-Ya46~1-5{1ky#gH!UDbAeaOQt@Le>l+^GDMNOLXsrdV4J8efj57c3J9?=4<V5YI%<j5rHoM}&1sBiVd@eKw|ndV90=#@oxK7}qnE!=fhG#N#e-%z8Q{FU$3W0d7FqM<UdSWJQs8BTA%4yBqbKR8{n$FMI`l`s^p^=mK&%Cb0GWoN=3xupesF=lU5m%VNcXoDA;;`L2SHtsnc=#sQ9Hd;Zri37~q^696Lr4*|Oty9TpS9RZ3H8!H+SV!t^ku{A_uzUMuL3lYQ})?Pi`;PP<jO)9#xy9xrKYrxz$O}cPfZK||dKn*My%7=Q`6YrvQ7*YK0Hw?71zT|jmLo`@&;|nyH8FBKSd0nb1!h&w3!BxBPTh{tuP1JA%%pz%rH}54V0)^Rm-XO8I7pHRyU05@T`dJ*9VdF92O;3I~pyO%m_3Q5$ELwL*$CDwsI;lS{(IvKEWNU_B&D|_BHFF=WtxoRT;yf_fn5)`vIX{{KNvY|EI6owfjjInvN87S*gnu!c1%^Jny+V`mp1fMLmm{{?t`$8SuTqy958bTl0oW~m9jr7N;petg$E%CA!aV7*vWqh*s;SJ;56Yv1wgOrT@=BiWGmSj+Rtn8Q(htY~5?VY<t7mfcjR9Lgg_a_PiAYnVK%UiZo`>hwmJ2tFHzU@e8?yUnExEK`^}$qSEGYD#Cqk)i>RIW64O)|R!nm@UUBvL3db{&0I&3Hmxq2CTo}SJV3%x>e6(17d5ui4egMoTr=rsk?%y8pXaEWR&X0MIRwd#lpD<LQ3g4(;ZQfA**9~H_v7}9&)S$^efko$N#<mJfuq68vY6ytLF|GFpY%8att?isNy&fXtV2zPfaj9o5G*7lcV_p$=MUFsE|X=6RD!kZ{(A-Q(|25!1K{h4ywEA+4BmT$`m@9cD<C#u{T1+g-4F+xTb0=e5Lsz<;;AJFT3mYbuV#vB&awAVrcN5DnWk_Os+%%GVBz1=DOpRYzyd-}XnB%#CBS!CCHZHxCf*JT~&1rrlb550&akoDH#B~2~;(d#6O*7c@WEE}WdDRu&KN{E&J#PPdZh}sy8d?jI|;+TxINf=DBfe*#y+lS6W5FS0mLQp-#q{Yt^J`tJNn7c7(`7WRik^=$W9wtZBCu%IISs6d7Htc<488a*}O)dgWo>`|=1arRBgvD*DZQ@QkRJSP?gnFqVh!P$L`fZD`olrp60&SMX_4mW5>S1PjpzS{d>+HDvU!=u*K@{^-IfF+Sr<Z5t(p0*%CzDx>+rWhzQs$I@;G#kzNU=-fraF&sT#mvE<P?0*I;1*k4PLT8A%+2ob^#5`*sY+0L(8yvI~nG{Rij05Oq%gcdq(yz)o?Kn1O`eak#;YC27Wv*3v?LAvR4N~YJ2-%Q4e1(1x66H4{i`mZ=K?RupUS{t4Hh3t)YY^izE;O(sIt*lQn&Argv#ci?B{4t~C~qIEMD!(3g3lNNJZE_LYcq7Ll6cv1m=u(ah-f$c{KxiKwB%iQS+<DnODI_MI{Uxv6KtDaiQo=+4)y1F!!Ra8|s@>41DrGdird!LiN-6>PhZ=IZARFpCx>$ZFDh7G3+&nu$7J2R++JHUbdR5Zhi^yau2ceLV1-p^OCRC^S=xB>J}kqM@IJ+2sqoCFMp>I<{9)ECzq9Ywl4W{1+k-9TvIJuSkX5!8{O@6f4JUm=~3GrFP*FO(!Dg?m}cywGd({Zz3G5^_y1j(ZdN)4C#m=L=TBQQWNdbBx{;0IFzCIn8=zN2zm(!J`|)sS!0XQu~c^<7S}ldo`WhxiJFv*tK}eLLnDf^-j<aHLAGrLF`N|4xbj`)Q<wxk275(zwvELk=RsT<n(Nc{@Ed1Vu|ey7vD+kPjv8>>p1qSpU<Ij<n$#8xh|?et!)mwTi{z=0(_tOtxjZa1G!EgYZxBOIloaARE?(cXnx24TsCh*mt~@}X`!D}do&uOf#hg=#zpB6B`DL{Rg$1hE5B+RXO@UvoKUSPQKIf}uhB$E4u+L`rL+YU7zwAq=n$rJLQQTqwYow+y>8^-|IGSNnsJQJ$7{~vHm<G4?djUz8t~7c2xR??Xv>?%?zMdzHpihr<gQF?d!D<lJ?YY9zFg|zOOVLsvq|-bjCbzw=>8j#xh{$#Hbm+DcloAU?7kmbdrWo4khRqU{-CY$)bEZfy4|dmaVHGX2^mTTAkJuqoLz9LTs&W|!v=CO17x#7U@5_Qj?Kp7$Iw=P_igRLKQ4iJExYLJ;OFL`gXwjXOc$WV%sNVx~+NbebVubzS>ioc3NmT<eB_s{Ko&vSE;La5(pp@qh1J|Tq?-r0{(A2@<)1zI(k(GhXZRr9y{=O1wu|Q8Fwwaduja~_kJo$Cuo<~HXAi;!NfGQU*9=NDnNlhHYhpg*Vrd^s7_*}3-q<lNOwpuE?$~tRRLdnmBwu^K`YvkhqWbO##ZV7MF?47Nov7f)QwQ;}cy(*}^(@<TaNnKbwO>JT03e;}?$2&<E1u(^Cp8iuqC|JQ)*k1o1oJ+<w1pL&-vtjW0)E3ZQ87GkC0;aZfzUd-H#fA%_TOt6Mi`j0clE+;X85NFAl?MdQGd-@H`E3lDuqQfe<qU=-l@Ho(vhvGdwi54=OwAK`@QVFxMP>qy{Qy=0WwPNub=OWktR~(2h=qSu`ZZ}&b?U0(jfijTtU#eb==N|izngh6gs$IGo)_uKpewE&uE$as29ao4Dbcra-!rl2e}@r<m6)Uc7kF?49xe5$aQXblu@FT&qiOhEyzn-FxGN7{YlVxyVtsS}*9244WpwN%))&mHqD}>%*V__%HrGu4>7E{y7OQs_xbaNpnQU|<>#`w{@EoiP-b>WkmDwadNtGfuVF%sE+)vjXhu?=|2&n*PpBO5>6ZOdudp~VvO)QZ!+1J3G*iikgwokjcMqT#OE-FxXPk(tgVO}*fp%{-Gh>6m?^sLPWyaY9WRCmf1kHkVIJp2v90>9uTpRidAib71#7>tn!nkbdL%y>h}Z)6hLz3s1U+!+vvrzmTKs4Q?J4zl7`G$l^h;mM%4pAk**wQ?~V?9rT>V<C>pQCZWBsXjAgcEj#!%8Bum#jwix=QR3edlMMJ)F-D8-Yf?gV%{}Kk_Q7;1Dh*s{#U9Duib^x0{Oh_&rFtT2afjv(owKr@sy@L8)9wF+W*8*6UAan?YM7!KB2=HR4|<(a>T4<7@>4&4aYW_)|FCt1QH!NK~-Qx>!m@#?7Y#DKF=l~(ELHEzn96<AVElaX|EuccDzF4wkw0fu(pHRmy5-%|Jg`|L;hbGF5w;z783Q40`eMJq!6f0_XfjkZ=HZs8u|4^qU1srfb=O5RQgn_yOziE`a3_|)&Df+%Fa?bi5R$xnT{V6DM9rShIHogJ&>G=YpZ-Ns7TX)8(LZ?%)~EpfVZe4l!BVnx@KsDv4T0|BE2D1gOPj!NtKE?{OE`B{es{3w`Wz4{;htDa28%2kzZ;_hFj!3_jOee6w~R0iI1l%RY4Z(fGMWgZZ6L`Jn%s*QOkJ>p-+tVlL??SI;*>18~~q#z*`J}F%dF;{xy9IlT$jRWhb4Km=ei=^L4nEJwSoCniT>)MXWpWKHRaC{1q&8pU??&uoSFyS%<2V^Gr#LQRl(F1<YJDi-!o;KGK8oa!Jf)MO&;e8TltwierNG4<Mj@tj==tIU#F=-5X`&>Iza2lz|X{G~WN(Q-?j%Fk@fo>CKz+{%t@+It6$**s}VyW-mgRI5xu}F(L$CepOOo*eC(}<K!tv@t`f-^0;aO(aGtsSrz!BFjKR<(Eq5Ta!v+tIRz%wW<hq+dDGE&Dq-8U!{N*&E1wWuZmb%&-8yFdn@LM(BMG-5$*dPaa=dTqjzh+xB3+gb3aIfGCS;P9dIT}1L<N`Y*upe1;F_GdO-W?qzi~i$JCDfRuaXT9@BWm5+p}=7gEeEc0NnUFFF-c9&#<>R`9JJvMLm7GJr4bo;l=*QOELmA6?n6S0X?MBu<S%t0i@^7D#lnAU!3${uye>7yo1u(e**?$o3E}7F0hz##5a)#E|Y$++wwd<P^TRMb8`gv@~?ZSPm+cJiQ`y6Kh0KCUeN--hXr!zY8937a<_m+h<yn92$c9y)PS&pF;T-yebJO!YOM1K=BaTTd00V#P_hGexUJ2}RH+1m^eRIw2@Y?Z+bH$t>qC!&f2GMPiVK)45s7>=o^x&LjvW<j@43#6ZJYQA%0q@bbQD)nkOd$p@lndb;w^11Fh^^yX>Qtr1M;z)1=^_3)0Oj*wM%#%c5ah&H>d+v=t^6=%t`#&dR<;iqI1=O#%A9}N&xallJ9{xM)TL&`q-$mj#8(MWEdiF(rOGuV7#k!h>_>P_>R?q_LF4vp6ytbL24&s)U(H3Ap5#64aTqW(#r0^pOwrzTE<-ggK`>x>tiYaRnJ1Z+LEC{IV&u|e|f-$m|DIgvclxf5V`jl6KZ~TVfWl*(;?{GB;7UCngjSX*G93GwqzaaHm)lVKNx(O_VeGdC}V|reqyybofEnyt;sIx4}G<}mHml$hLJYxS2_%Kc)W!0$1w9r^eN5G?xnt2wyG}vFp>^KQE<tNRlq#Q?q1WgwO3k+TE^6^GG&H?{3Twx%jKJ6e(!91jg40JhdlOpp85>=A}Q7)IlBPI(++D`wzn|Z#2XepAbD6$DFDPYOo`78IiLM+w@Y3OQae{CPA*6|cYK=|e$-%`KYxz|MrJ&}lVOd=^5L8b+6PFDuNaOI#cl7+baL&xwl~RuIh+hOisKGoPcyHLD0;D&V8wkX=&M+byV)BD7CEXtviN7ix2=?Bh@Y6!R7nWlZKeo;V_31w`nG9^s}wONb|hyh{wlp!B$)LsfYp_Tj9&2jVL?wO>bDC;EA*XhaSMFqAk#byQll8XivsGH9o#+$KZw}CKiuO`m?TJy16&kBrdNbLZNE#!@45M`W{%}NqCd4c*@qEA(15iRKVewS@1I{SA#;&uXpz#$U>zIs)%(ipU7pWIVl-heQ~&Voek=Kxe<{MIUj>pJpwH3T!pYt@f<ULo{crREeZbUfF&xn3T=>I*K{i-85q>1rU%tdv-B~ws9cxAuyDO$U=mN;A=m>OMWCMFJ{LM3h#31UrehJ`u`Zxt8d{DwiOD6Jv^b?-ASzAr0*tT%?cP%*pOe>g7*mZdPW3mj-{n;QmXT&%Iy9mRH_VV+92xNgA0?jlkqiSeapb!Eps3Tv7;j6(Lhf*V#%F2bL^~-#lc*o)I#17k^BuF`}Kbn;YBCr4L*{Vj~*B#RyUQVIE3ku>8C9ceQcybuHcAUK1QIT`*n1;3o*{kC^PE!?V)in24zKl1I%|MeN@NQymkA$!4IY#Qs?xq9D;}z?)OM|Xi7EkhVky;nkI<-m-tVntHY2Bjab%{y6OSzWu>&9+pw#oxLPwGi54GTrOEliE*yWa@~s1apigBZX=v$K`o{DdyxBeN2n9`s&r5?0Oe<g%3?N{g{616DkZiw5l-6U<Ew8|Ge<v<^w8g2pU#ss_$8l)V%?l7os-uv->t<PX#iE-w~@z^Q^k9fU?|_H1vhO&T=>Yu6W3&I85n4SNgIL;Xz|?1>K9Ga63pJmwc~hWTU%Ml#vpq|<G+*DDBIw@Ezht_Evc+@M0rS;V1G+mo}DgmPRyD*D!aJ2Yt!E12M#jdvS0-qab<?pNO~^y<6V615PK!w9nk3}=vSJ+=ELnc#fNdr2=;kHcd!P}4ft8hxY|&tX&CA4#6!KS{=xmD;R+uGJ2eX2+AVb}GX5%uQUKh@pijN9h?Qa*p4xCD@b!rs9q{G)sTg3Qm^R7pVmyKMz4E{?Y=X$2s~ctmON5;gA_r@(Mvt0s&i@FxWh@77-Gw<#+AUSW?)5LFPnvkVo9~P(3@rLo?c1XP^rRhUL10^fAG8(*p;0dfe%i2|}*5&w#rL>jm(y@P@>h-n2o2Vy#kp47*22bJTgF>zxzCt*R#QMQWz6g4P`d0t^u%uI9pKBn$bp41mAQ$)jrYqr=a%QTvEo@9b$yalIG#HmelZHlkeU%XMdTzs`bmxe(n+lDEtE`py$y8(5zCVJ*hO>>Bqyv>+O!xSwyuYOaHwfi>#)$)t`3I{N!P*hF~;J)XO!`UMYvTdqJ)@+4;`x^<bpEnWgf>@G8(`)JxqQP&QQK_#=<TWzVQV~O^&&%;%%PItb+8qq8)s$eBuy`Kf_)51+!f;w1Khv?^hVl7af4qMULq#+DFRMb_~Or-c32vaW+%C-g{tVsr9?DGsloqXpaS!Q@~IjbeXu5mL?M81*cj!A(_042#LS0!_P@-F!;$wv6Wvj|Tw`tW0We~inB>GE655$HTE0^`UsMg})aUl2Fbu@`wfj?SIi){-QUw@8<_Q);?;AZ+nA)j*ThZ%q}Tsvm6_3yR1?%>j!osY|c5T4DGExIF*nHxm6qlVKOT>}|p{3~|cSPLaz|#m2>}=H-41FcBG;WJM4v>AT<3o0=v!!m4=!=%LW#6vW)3803DjSL|U&_Eg3naTJDUxATzd$*M1WGYFuEbZMX-C7q5<H^~M(C>fxsFij(RjZ4dfl?0r~|AIR5fC&Pmw&tu%dPa_qxautg3TzUpj6)%qzlL!SB2|^gXinf+QlY+J`oVeUgI6wJ=a~NVGtaxnfp}^QGfS~mFYQw+1CIQR8-)?_pwstxlIGST6>5Z-R@Xe5Ve!Oa+h(UQU|AfW7#<a2(jw`E?#Ls`C#9!yz#5J*3J=TnpLTQnmk*HI6(NdZ1jg`56dM~ZpJJlH@!_LOsU<v2;=Qon%yU+!D5!u36r{XxAD7uCIF%(+LT%A?MI;)BTyF2&UelCD^tMl5-qhd?VS)emvPi|g1kGaF+Y8htpmv=xyVEgdv_kEgH{uRCGaMV?qn$E&%s1+w<Eq#Nreb9)?cJK_gMczc5Vf{;Q5wAPO?Q(EpV+*Nn3N{``fo|Qp=fN(dqtlE?=A!HVC$riMIy(R5o$0ew1=8*Bcc$AYy5*GU?50I&tCy_D9%RLsli<39w~;5C#V)*_kyfTAfE-4Iwk-7fS}v*`Zx5YAK`OU^46<hQXCHY;x;a7OjE!@(biSmD6HvBAd6Rp#9RyNp;sb%ROY%C3Pm%WE~^+eG%XR<0?VF<Pl0|`Avqh!3U+1CA+ry<K5sY>@=wB3w=#&qco1m)p}N-+&ae)nas69B+5)gM3M>1ooolfNQ3!EBqo;d`KN-+PLywwiB3TkbL=r>Wm9pt@7NlAO4~a47>Vqxtm%eSjX3vO7;T_1NZIet)^Ir}aDn3d5JUbPR&!m_!6~D^+muf6g3&M)VQ*qgLDCJB%xVy|H1FVdI8hR>_Nxh{~6QJ*c=G;Y=7BUVrU1b#u_%vPB-jC0UA#>o80Ai<Y+ngmK5-_MUfLD1+!e65x7BNz-C88X%E6S{)2UgT8Dfm+)djCtwGK&6MlOnhnw^N{=s31<j3Lj8+hhWvo4efgTv?U0?9ihFVg$dLZ)PL@_pdS1-WXJ}ISxf{?NC0!tC}e>a<&tES=w|vP^3A2l+tl{y1ljguK1X=tQ+!4wJU#X=G>c>K6D6~l*oBJn(<0y%-zvX(Q24diG=oQcnrS(XRoO5wh!luk%H3Dpa}aM;JH-3COi?9NwN7#ngr&+Eyd3Spxo1bHz#VQ1#b`K)EJdh(&QZ~aKUsmOC)pL1(%iZfcuB3wPj!kH-4oFe`-^DWwStAHNc=}sPrCBF6#}4!l#MS2$1k_V+359E9S>0wMG<KG<P=%g;)6fmqJb%6@2K$>tJAaMU>S^-Hp$`c!leJ{caIU>moN{^lMFHAlW=ET+zQF@f}$m1D>cmQ^C2FuIfa?7R@5`NMkRRLQq{&YX6R@a8pp=NAvf@4*L@!>1qSErC#RVyq5T*KHBX(=TT#6kaXgNau3#4hWtWinLpOkl>chQ6F<wicwz)Mel4NFO2F@p8dV(T<ATW_7ptJ5*LW7Bb%|NeF;}%H9?NzDxSFb6!isL#aw>Zmli9dx`H#bG}(^-oqV}qQ-J_YjIs^%NcTI2V?jI$TuG(v4i?^BSZEaHL^6%__9iHY1=1}of|f>%h`H(0v<Lj;YV*k({b%yBD3c^Ky@NA6k=D>19F5a11-qd*BU<8i%-r|RDxyO35tnC@jXV6PFS$3!r9IR_$qyv*ECO>Q48GGf0(Szkp<IZGtsPs1Z#R)7JJ_4^?(!q#SDW5}p3noe$Lz!5%~)D*<-Uz09H;w*3xQ~twUYnIMIkvj*-zv+qH9EiO&XiiI|4KYi8uZNg(^Ux4n1576Nh&80t>?I4ryhRAFw4XK3Sp@)G`%yxOZMpNu24EDP!uUw0x7b7aZp6s?*XTt99YR0!!tm+n#f#wE8G0U=Y1c+8da;v%RAj4Jt}wgwKDRks4fsFXih@_K*0xiN^aKPO?ass^zbTxoKO}_zQ1}L{4oy)nc`nP4;*ShOl4@eO2&vp1hs~4<j4g?i9_4Xc9*Q%O&zn<RG;}gDT!q7?iqr&KoJ-}JL<R%VH85CMRhdKIq<q5sF&xj|;~_4os96UPwFFyb<=0t#FkR^!YcGaS?O4BDLg&+}e`Q$3feBjJ`N9HhDyDk!a}Pc98U;yxWNal&ZV9nZQ)&T1-WouZrQW0`u*4Mr!QQNkwLd62TvBCE17mLK^z?%NbLqg~74Iq?M*q#jvrMQA_Wa-TX=k<YD{n0Iz>?<mbz;^9GqzJ^QuBK!h*_3Ln26^^KC;#(ylR|EEao%;u|GJWsd`>@a$yar@X3%>M#ez~_!&a{IRi=NzzS03&$_OS8YOHNtxgoTY(c`#acujlvZ_>R@9=ZYT-<CnRpLZ+%Et^rAHfrI-IQv7Y5!fH@goTzFIOko#<`LI4K=YX(9*T|(TLOdCHTWO3Tzm0^iP`C#NCtLm)M6=@cZ$5IC?n|K=-1s2;;sU4)Z#aLSdiDUJk*0Jw;?IPDxpdU<B!nWy$a2NaOpJoySi@mS8q`qFRsQY;`*A@Ik8-z`ewL{Md?}b4J8nMa>CrW(;G^$xIssh^-w5O5}h@iarwF&s%GPVK;HHd#ovdrM2|m)<xm}G*fpGVZLX<XdeZV+-*ZwQ%v{Rh#<jDS!ZOwlm9mqJ4q6(-sS|B#c!Z#?b(%K0@n0{-9ds7nyA;Nd$l|Wu@L0M_Hdt2CKvuH&BFTdJgK#imFO!<oE`cfr`+U%3S-iA!!U|ebi5Pmw2N}dgm07sbeppj0tMVlk1@Y!viil)e#5fnIY=e?!J34PK1n3!f6}f(Uw{!%Lyh|FQ?k)G7bPKB-AaQ<riR`i!o~~NdRKQ{^la9{Jpj&H!3Rl*zYI?E1#+25RnJhh2ZNVNaF603ClodMl-Hrot#j?Gx~n+C=|ws3I;~ZwEO0V$tkW}Ed_SAcq$jbtJ->GKZc~Ana`m$=J9kRXAHJ5?QNkVp8(LS@h?g$e&tc+`y;2G;R+gSz^82`Dm2FSrED45J?tffK=!ntyM}{C)aPGZN?zLpW`i{_F&i#S9qjuCy7uK_B2<_(E{!{_ECZ~Ccpnq01{?mUZ4D)eR<P7mXLH5wyQ(@osyU^T$%!iEimTWENkI|jkFSx~Z=KdHuuOAQx-=N@c1Z64kIu+RS7+Cv!Q=4V^idk3L3<;#R9!@5~(KSGL|Hx~tTR$bXv4I_^Nl>c!RE@xqyxuteT-_7kvlulPVu9%nx<L@E&!OMa8~nJj&MZV89v;8r7}ITkxM^Tz4I=w#5KG;k1KsqUtBP{&%TDyo)@O+mVdRm1>btDJn<Tx(qz6C^kVZdF&@kv0#o^<{F8(;&^QUu=CbN}0{>-g~<h$dgxNE3P!QFSZ7}L)4^fi4+bmJ?rrl^}e1WsCcIX-~LC0d2WEN(LFz+Z52Zb+8;J%^i1pxXg(_n})m=j_S<$MM0Hf-|{#bY?K0K*CBp&rI+3!n9g|6Ku>5`aFy*H(j+cHZG*J{CK~dwKfHuY?t#d8Q1s*#5w386Y9Lhl-M5p`snR+6(gDhryQod1)LN3{AxP{!<PUlr2ectK28Xxm0^jYT`8sHKcNKu+|ZXzZ2M|ckWn@ZoJ=c0IUu{~p;HWV#eZEQbTyUo3nNRCN2jBy&x`YW<i@1ywdgnXqi}!;7i+FXVDr=zlU0Ei2}o+MNgwM#t(w-mxn>}AUU1}YhHVBG$1<vABga79J#CddkvMLXak`Iu`N1TXLkB^NZ>6`0qHh@V^rxtVDsm;BSb2Ja+CGtPM5Fo*S7X9{MiFW$ZrKB1AC^{D)1bUy)Uo^0O%aq5g|)OWShbN^m-tx=>oIm#cn#gwnNN{mZIR(@1cCgPB~WB&^tMb;P99^$lij{IS)8}5dgE8ZFiPy4!%?1*lyn5EX5QU}GM$;b;#&=9Po|QcG)8vrS8iuWOzsdcUesazP>n`gm{6PnWez^V`=qf?eDej)iHg=T7te`eDEFhrw7et0TQ*1VABZ=s3qhLN7;8Kskt5<?y0^*~*)X;?YbHEp2P!U5wH|1bXg@a2@vi(HIk+rtfR-fgr~Cqp-jN~Vz+C@iKY2}`)@^<Wrim^``#|w6J`kIQ6n&e~?GcU%Es(mp(tmxm#eZxkJ#BaXg1!hvU<Io#uA-3o<O*~JBlnI|+YWxd07pbetZZ=SC@jPtXkpxvT#?Qz!I5Bb!upR8s=9mGhsk)3aJXP<E`_kAm3_gkg44^_3ujTEu2IG5{4a6s7&XJv3$xk2bJm4tt`i^_{v*Ykej~smu>ATBz(|ZxXsBwIq=@@8lg3{0Jk%i-*Zj;c+)mkzxT%Jn1+~E5LL>$3jZK^1t~2G_Q{|ibE<z`x4YfuU9n-16Q}o-T4RYTN9@bZ(ZPwtasPXL#`8Kw>X3B1h8&PuYi&&G+&YJA3nFSO(lRLv6=Vo2qi%-w?Hfv(eQtlA9=(+)lyZ2UJv@YV><p~g~XWZSx7&2AN>7B95cP(r(9boI*q?q=jcKqepOMl|_l(L>^g#q{}s0~_sfEAmJz1zZ^?f*G%#qrF^VNVmB-VP2%x9E}+OV5$r(g`wAhfwI*^e5He3J&R?vpA~U+xwHesso;oZ-<GFrOSA`#C2p~>t6R4FF08ZlY?hsz7fRK3f5ud9EyKHBt5@$iRld5uM%5+o+@W|8nSkBl*sy3O1u^YKq1SwjUDP<QX1*iL%{mLUB(wMOL$~yTKWj4_Tk?Kn?jif@Uq_zCeHi7c=c#DDOSFLz-gx`3O+|GztbhO9MzV_-_A$`r;R%+D}uPj5)DvWb+LAyGU0vX`o`QTS~50{rJtvY)j){O<mg1QjZzf{WDBP6SA4xBzhQdjtQBjN+>cY(9*OWMu7W#?hqv8zB|jb4=2%5uQX2^UMCsGqz@&frf`V3e>>K5YcMJxI4rAr80j^i5%g=8UQJ1M0gnqU^V<4o6tmbKE0~Dcg2P4IcqS3wjowfP{j!#`_Xl)U^`xFf*TeQ6w@p?MFvn8YbfCVRq>j>4xg%Ks{f>QE=>h&AF`%;1Ix)I`fLR92YSDJd6#tc)MXHH&HuZj_?dvv&T+{i8CrKIHmod%LQRSuA!NZGAg&hAFyH1^;(21Mw%Wc39z6u|hQnpHykn<}M5lh)G)3M>@QMGhzk*F7K6%`-B{teOcmEBXJiVXA0XawE|=-^qE@koEb-=*LF4W=X(yI+cD(s8x<OAl|sfltUr1O8*Ht)jjHEq#*G)?<@c@-OFd&)KJC=?e(LSug8_JeLo00FH=blS-*s_$-I9{BGdJwxTfb&oap~0OQz;!YqyH=|8+4(!6bvdD`(<!<%FI405OR4v$&x96wg+KdL^Pez#Rp4#}}}~dc*5}09tjoqBr$1;l7e12AhqCG&<U3?zj?z{F*MF7&LKlFaQliqx;FxtmrVBjIEa$<bVMZJboGyEDT~snH;igzM;^GXQ3cgI)dgG3ma{iojb-pwBx#`BtGMwFYt^Lrvr~Tv<RIjk=@k*=^*rj^$Ni<-}-||Tk$RqehmjcxW7#j0v-pY(h63TGu-C!!A8U3j|)smF!T8wu?SkOo~Hy=Hr!S3MUWRq)op31hb`WY103M8l5Fr06F}q<Eam)FR^84`0Vqpe+*K1o>R>JfY$A$mr^Tx;VBXE<AW;SvdQNNKNQ(2kC^vhUc+%k|sEDULuvyQC{9vloleLQ0(=#W*A!W!xosC9-H^M=7s?V184|ar^`^z-5Y8Y_dOYUH$Bc1aZ@wH|$V-ageE*I~JJlUNCIpJg3p6D1aoga_tQ5nu7Q%^-%W6}=s8<N$3>OuVp=RW3po92q!?TPvYF*I{*Ac5y99sy8)IFBb?7PM@@*rZ$76-5@A1X-gqsmI-lz5jfcSOaXu5r1niAtsD{LbIFO=(mPf7Ihe|3B$&IR?l(g*T#jiP^L*v!%~$md{M7xK@!5uIw2#`3T_2Oy5*2$f?G7l(JW&dP9r#iLd#J#lh3>2m;u9v<>s}0OjgPY*)ymUFq%-tT>=gyuu_k&*DE8EW1fhRHMN4Lmf(Vl{vIw={P$~>3Zjz!lD!=2axW%I9Oade^nnxm-4f?x9jgnd1$MZAZ-$tP=iA{3V4A*r?08HUAmm_ss&~W>$8#@YBnipEGJ_ekc^F(>LRkX&b38@F^OWDXwi6WEMqrG6xZb4#1hzA&P?cB7W0_Lds}KYe9aTQ}cH;xy)F`r}KuQ$G`of(=&-L9f(F$pR!JRf8$BM&xaW})B842gU!pM*}O1eD6hNDZ_vbZG=RgR0~xcN^0u(&S2kwdnOFXB#L`EgbUCN;7|vTyK@4dSn6VTer5{e==$mizo8uwtvdP6KA`S-=0IRhNbl=(=0h0}j&ep%B-Ts^%70=4Nnx+4`$G+5vip>cov{lBPiK5tc~&Bv_q<G!s&>7WMqmSy`LkLu5tRV+c~SL(=oU>?e-wTN-j~1eyM*4h>qR)2)_a1voAu{aSa+%_qYaGjDOZ(ty0jEw%VUk;d`hU*Oy0I)Jj)W~hd{>L*1GTB<S&H90Cg8JTXbS5O1;W{|oqItviRS?nFFP3vn}HOd6Gi6^WKo`$TRTCcX%|8F@L?^19e(<q%JFD{r>>MM&0s|hg!-vVO0A1CMd+)jOz-|V=iVgK!tg@(zI<=H%*C;w3^j1Hzld-<&F__q?#Y@L&!l^J$;1Xn6&H7k=}!-1;@6QeIDy~Q?shL(u-WT%kzJgS`@x;Y`WI}I}EApCx)s%=83X#H8cDmoMP2BzD<;;rGf?3kJXT%l#5+yrhbAB6$#ze4Vmu8@+(9oxC*Z)KqdiJz5QPxZv=&Hh;5=xr9&>bVRK{Ui$=T(2$NLI|O->^Y!~<kBD;b7f8}430=G0KI`{!?H?){wL^~K9`n6N^=xXabP+cOla#j-pj%N*&Oj3)e#_8;q9!(oe%rpgjix-!FJi_xU=RO^`ep<`P)<85Ug)Xq6Ry97T$aoG{o#%F3G!?Xb9A`pBc`#Tn>)yAWSw$7Sd*NzN(^q{9mmB(`C&wPzZvmpOB|QvWZ=p6XNf^YEEttI9QB8nN9=?X+hJe=S{kc*0Vv-pzarl=K~t@Re8B>#f|iq^sRWmLN+tc9^~>4I%$=s3o%T)q|p^-#S2<S|LkJ{<+U^T<;Tw;i1KmYQ4DunzC&z2nVvd2=P-f9j`&dAn0YD=PtgFJemW(qdm^uan5Q<195|WZ&WdyH%zRLkx8Aj-y!-b--~^7)QkLbP%w`1B-Jwp3{A0)<_jzx)O+=9jtp*!SHfV^z3DEIf!&J26gH=NzJFO}}<ADx6rv+`b(lux(bISLg3IcvjaNNhMpjjG_JBpZIyP+^{&0<m!ozFl~T^Qhi($T7Ozf~5=8{RJfJu6B;*3rMfW3so<$EH7HC?#FMMx0uG(9*XfS3C0$8^I|qkF>~8s3|$E3K?krxz)r(K+F;w!hXf<5LheN#sU{aLkEmqInoVJJ^oXn)rK{n`ZvK}GQ|;!nzMMN1(mPglP=eQ$(y%HW8DBUg74PN`hfle3njaer<a^wniupWu4ya);+@_)ay{^K!FAi6rd^1*yoLfl(sEc$mg<tIl6}laupaz@?EF%`bXq(*sQ2-dfl+cP3k2zrx8BT5Rvwq@aXGJUtlpuVKM1b(FuVwM1byR#2syX~rk+0^(A2{x=olpOWv>rB95RwMYJwnQf@gji6;Kw3IlICNKoxWe(ksdS{`4)YqRNp*pt8O>Tui6|8+&}|%1{g^zvoUDn}D%i5YRIKj^d8}hWxW>(*&z#;925PYnJxdF`XFKJ|^JTApeo~;h!!Qf9Y4bYp@a)HuFT;{siAYtw<re{J8u6TO@Nh_7Pk@te`EhbEJ&1qXIDb!Ia6%2#b5s4Zk(CyL$)tWG4w6in7bJlhvk?lOk{6M18-xekuYV4v%NEd)pOQL7FK2C(aKlGofv<i6XIii%4u0vWjx!D2G__sl`)F9&L5873yk?9lEh+2o|zsA-gqUN)H`iuPM;5LW{40JbRgwoOolC^a(*fk14Fg@G)ZZ_Lxx%Xb!vRW{gvo&}oI_OPam9Csw+(%R|~uYp&2cXKP*8uF{(zX?+wplo)(-8X?DM(`M7Zzl0fjA8giv3^&0rk%-h!P`UG@3-5Rv0!Le%2i1xwP|H8gl}608vJIqZWLXv~(ET-Syw=$~R65=c(|v^PfnTR>i5n9iLLV!{hfz$Vo`?)Ujf_-7ZEle_;SspWZ8D+Sb%n39>9jR(TEJyWq~{;-;l}qORzL=IQJoR(zY-SrAQ&J3Cfo+TAf}6N$j4CrS%DhHIc?xwEN#gcoaAr_>JxH>)8CvsS(@Rn?uQ(5Rnnol{4z>@PMQ-VpI<fGERx^`GHQirSxOUFY=#?HhO@Cd3>eOnHLZ&mgI_yd*0up#oD_fBmJ8E<BA!5SSw*c$IA`GrsN0>N4=SpY5x*_dX@}7JFWT$A!&tyGDD<Hi0pVu7GM^d%QAhgh!dF^T-26`!$Gy~@ib~@;WfgzG@q;+92`3=;O>=ghWk}ce2!P<0e*%CP?CnibR_NBpZ7z%Wk_^I^Kc)j#$X7`Qh)IgScDJEu1%ke^rr0vO=yZFAk&@^3K)*m67#7N3J38kabQ2AABg}DfG?kzxCA+gy>c1j$82kO))1}Qqy9~+gfaGrknH2w4Sw5|L!s6_$-DfxkePRe;t~%Vb6}}RkDP)igOy1p^YV`3amDQsob2t2ys~-f&98QUOp1RW`7doFBZ=CJ4d(xx39yqC1!@0D%-bD?ho~Th`%f<SxVAJVk4$)boq2l{C;F6sfKz*UUwYWB0r(N8A=^BWeHA2G!twsh+kE>YKSW_viRs+3r`})==Q<MdEiN`4kY7&3)9Q1zF7805bijGjExnZtg0HuPNGkfzPz!P4C@)m}mN^r=96@+1mS&JuB_J}9AJ-P9s42h_ZJHWq1EHsAlMmP8yCZnBctOOg_`U#Dye(cx|dt|O$xx<^!PRp43gs60uhzuRT340zB6Mv=L&z#J5fRF5_7&+AfX;|H~eFe}>C#5@fp;s<nYzF5aaD^@jSo*sMV7!$nZr|i*_El3YGrd1p^DBj>@$*3lxHZjx?a4JNL46!14^&Q5Ta={6!OUVMiro-#FP3eyX80>_8!u0suy!i4Yaez|hFyhb%iKKU(We)(eOkRY!n~*gW4@mO%h(*6H#T!%1BUW;B+1JDP%6-2@K`p^uP+YoxY%$hPl?e0HV~Ord`VId;V~NaZw%c((xgnjXDHUeSDWV_%}ZUs^`Cf_YBrB^DE;Fortt2-*K05kUroA3RH*a7g(O{ALBHTaPD|__5KDv7W?P7*NJB-sPyT^mK}>@Z4F3X=v?r&31dr?oB<^HJ4AWcwlDuAVYeZIb1U$`#@oc9@*slU&DRoH$?ik%rNdnhjD*@pQ1QO;F29=P|@Jds9-jhK>r6_lZ08S5NJ<>*R#TJdVyogQ@<|vPD&Ejf3(|;NlkIn_yg)6_`6ut_u20?FgJi&Ih_gj2ntvL1f(M|&ef5?;12q5)W4jCKe!KMH0jsRX^TrTpM07D{gRx4;c{#yN_1LVIW0T%&Vu0ppvj%=rP(}=PR!|e_9sf{`$UY>A>sc@A6NCu;$h|J1X?7A7pr#@KE%10NPtBV|0Nam^rVC_bkmW<s($sM2BAB}(f%fc$nXzkoa?5#{)8)us8@N<+85sw#SXwMa9UF@^weY99iLq>6>;rajs*l5$1Pt(65w*h`8$*HWlX`>Qml7{N3;wc~?ke)i<M#}D4<VGc%Pg=PA8}74#5A{7%PNm3P^n;!eXMiMBp<%SYHY3JA=GYb{&uvu@WT2!-rz)sxK<Z%j-?iFwm<yL2Dvs98sfjX|+q-`<;V&2*YP@hHO|x5j*--d#u0Q7CORg@|bcL&&R1m4tejE3?R6&eKP!He@?_<UZC_fp`<8mX|=aG&W<p;3_XKeYcbH_(4xDP8D#U;%Hw${n;3e$t5NUx2-lZ*Mx(ML&V>{gbB#eV|Ck4Mq5H~2*D-Gg^uveVSRI-9X&vX4h+9wd%oklb6I+pgSF8h%2ODKG8Vrkp6qw;YUo6!oN|qk>#LK*IgY%>NE1S<jrICb;Q12y6T%6BhRl{t3FTusF!iUFd+}wWB+w;S*%6STw|<NeJ(tDq&ZgUUr^JZ9UsEQi`I)hoiN%>+iLr{2b-jqB$4;qeH2Bd^t{AY#~|w*Zr*gd-TsHpO?v0oqF_hb)jl#W)+qAQ?GxA-}{nrF+aMZa(LvZ|8>{%0q|38WEPK7_kEBO-CVwc?k$-NI~`=B+tJ-w4!ru*Q@_6xVrw}tFw4~C<9IId-|GGk)!VxJuvVQz*3mY%`0BQYqkiXyY!SmvE3Cin_d2q18^ZOCT<ng`XwH^G)CbV9%TMvV^On)bb!bJV0;`FWlDRC>aPL<fK(f;~EfpJk&(2>U^>IU6w@83P1lQA^nz2_4u&J2k)ih}MEsIDa6aDs!c<2J~zcIqZ10eSuz83cGE&e>gNFGzU66HRPjD4Il0v)DSHIypRNw%;P|8_8C3d+8_NFmxq|499ShDcN<fMYgt`e6BP@dWF1RGTgyYB@|d2#D5?IS}}e(o+9eJHh&j_z{$4vXlf+6a<(@6WdafIT}A9dKQ@Y4yMvom34Ua4F>}}Qr3pxT6p~X<d{L1ZPxIdCA<W%((F;#xs6qo!e0a9h~NU1YDjo8NQ;mlApBn3<+^`&n;OWV@ua^t0Ck;Ob7qBSJnx}Hl5w`mT38(GEgZLko2Rd49Iv`v_;sDM(~8LN^(81pB}OBqQ$+<-LXQMu<k@_dDI-bj51%F;Y__#^65-CnL7x<MdzVuxdACZ9H3P>fd^^=1jDn%A#W0l~zEt9C3d7M2Ml(&1DsEMdG1Z55HuI%HhWRGt`=5XUWklRm!Lj&RZfJ4Sci0efJ>+#YTz=6g0Y)u3Gq&EJ?p&_2OL8bN2Wg}b9Lf=oDx5b?qss8;Ge14sv)i*qaIOk-QG9P<2LYC7LwwKUR*~3(Rb43DZ$v#K{N@D}^gLuL6(L##>>l5u7h-dsJQr?a<S;kuU3yn{qK;crTEU{=f@jqJt_szd6k6zrl_Q`8!!}_Y{}dGA<Zwro8w9nH*jtiCo9Y=b6>j%tRv&NPVMUGkycnyF3UT#2SEp~I4(s@Lk9_wwd@hJYyL66&c-8PWUndMYed!z=fbN1|DVfv5<#iL}%Gp*?oj!C@wGT@v<BP7@0Y^y*6!2MwYX&sYY~l?uxy4`*FOd<D|3C*|V(~ncy8f**lS!q-^8-@*BrsJ>1}fz#DckWXn`)mM*|j|tJORQ=)hpdKrh2%%X!YVKrg(2i?@_<B3|xPK_2CY=pd$LP0C90O*PCo<;N}oF>`47&C}}sI`UG~v3MLm(Lfk!9!2`}u*oxGwymAjx5NaDAx;{{+*UPisd=RELV?mcbF`BLXp2s07IGSA0I<OMGTQONdgUq|w2BsEx^%4soke(Ed=-0|eq)*;lvC9-E+k-h?x~f~2LQU%K6TWHZMu(E^tdUe$8hmCV%Ye>dm&$6_v9XrrdzMUO+5lW-H(@dcru{_L%*Y@#I0v#oK-7al1%t>j1k52^z$)gope!q6)r+XxqC$4{%ytyJ=OnTj@}wc)3->Jys&g$k`pot;WAiivaW8zVQn{oUapi^(L5g|5Tz^fZ?+qFOX!H|&pEHd4wIBvU1|N+qzvHMYJbhwfEiHg8uh%W3y`syEJpQ+Ar0JD7W4V3b+s933w*IvuZywwq&XfFHhc6+MV4}a3GS`+Zz^1-IYEfrZ1quO;u}I$LUaG~#-8maCeMV?QM1-Ie$G*8*jD~tN^sJu^>zfU$@lAuyu*8Nk;Y1vh4by$4T0gv}ce1~xi?r%B`8Dn4_8DrW48l$rQZ(CLA%08SoC}G3pN=ZCi>J5d@&-(byK~`gL&tO7K`e8Z+w>e#RRR{b+f6VJ0r}@rsawOH&#cH;Gq2nF@kwEqEZ>?kK1qC3YYGg%g@c|<Xlri$XRiiVHE1IyT83vaF+}ZC(-WN)^7TOXJ>5VPFYju^YDkF5$2GEGWbcvK@K1RWN_s+{GB~FGBCqOAlr>;FF$O)(0Tb4|j#{!v*@}|g{uS9s@k+xK<<UhQi6pPwDC8XrW4)y1Yl9>4q9JM>Ow56vlSRm)Vw46X&i$aG9JtM6`)GPQRlvzKii?Yp1zFVtar?yX;E7a``jBfx7@Vj94z-6bq6H+p<*5O}Uk$9KA?1!>1Vwc-CI1_{+ZJboeha~JAVliS(K0+`)mx8g4AEhtmBWzVfWrR@5y+fh0dgi*$V~29!1L<-*uj)7y3{~+MhL5-WB1v~wzEs$e?_M+fkrlGpHQK+!%gmMp;k&BjOGDcSOHorAtN9_Rk9r1yQb`Rce_AC^Y8(mQp%K)Ol2S)jpJNVVGIZ!0uure0`;KM9cku67s}Xj%HxD2)zf6pRNWG3bf)z3VZtgTC4bsyUVg1irBG+(&>~zQubISmB~B+p!?r!mjSwP>i{o-;6DvgNTAOdb`0C@>(A0(`Qy>M+W0H}h^k<)ltZ!vgQy==qo-N0bDz2G&S;^%<BV??>Go%N@#~bm?u&a+$4aFxp((<lb^WS^b$ibcD>SH7(;gK8om-6t8O=3-*>C{t{OiN}7&v-PQ)uIq;m^Fo}tlGbkWJYs5`O0<Z1ga?!tVf%1(S8_78nyDO$}&WzE*{J3nD9+5hXM>n`%x~P_F3K?Qqd`|X1Izr?SoOHQH?s|IYCO~contkLnC?cBv=&>i)=svr?Z(EX%{}s@Ih2ApXN=sIjnog#Py1*@W(EdhB$3d4GB$I4ob{o2kBU^eD7Jm+D%m5i<?OqFK;!cu+(bQ$%76C1{^5Md7=d=hD)kiM!s|Umk_BY+R7qDyjHW}O{RY7MwgP)UU^M$3@l*SoD3s;q$~^Ep-9UV@*QJ#RH8RpW@mgtiI44_=Ax2lF%Kz2NA@u~()&e1HJ&K>Zz*m?;*(i*AxmG}#8jm0-X$`&L{}7%45@w^(?w{OI@h!(au=@1#ISI!?IF^cR37t$jLk_bHpNhY@IeQwYueF=eCF}nU6+|HTI&1vI<+L8+7G^3i}^r9he8l2&`dH!Cv!5sJ<P<@1pfv>hjG2L&>~Tz<&rEV-TC(S@EjWQbjyV3pSKkCv|RX}><D9IA_mtoGmfHD<8N`^6{T+3BkRYJHpC~AWGVAi;hUBcxeSSD!QG37r-j#;MB13h9od*~x5nCA<|MYnE6C-{Q`d!l5UP~SWJKcDWK!GW{*taWlPpAECMP0G(@7PJ!li5m5xQGSHKbpe`?o3zH#2-o3v*=3OoNqEnYes)s>;id?D-#)Q4ohpH6_xl^NPrukg<EI6m8BR#2G1mW`sClcv{9;>ZaKCbt1~?s#&h*Gl|#s&`fU_8PW(%Uq^kb5M3dwW4soHPUU=Nbs?6>Bq2Q~JPc}8y|2@PtCe9?uQfjTq1`QVrD*<=?VE;X$`f)VCN7l=PeGsWWE2LvO66hrC8BC;ADSs|y~HC#tdc(1C=pB7P~>baA!8bf9SQNVlbn-yVRGFM#$kdGh3wHJ?m7HL*ky?%5$#?@vv{g0J{s5S*Ss912q$=;YF!~*IX;0CR;(4J*N`Kn3Cf%?L$4%~`DKwavwGg-)3T4ygY=)sA7s@@QH_X+RwBM3^vo%5g?MO-(iN0i*vhmqN~Xn;&(?DN@|H<0dBhge*ishm!OoNjCrGuPOnshKaUFX#i`nkjJ4Hk3A$L8|OT}_2S93=745ds&QY3DWNS*`9qOYi%7KDrWCzFC!{eF`_ss!_)Qd}yTR@;3@ETfo4mFqFgutig{clhW;mFA)Ov{S(mdn&KFJjTzASjRkQG|K&0XF5(OWHV@5y>xzciQ092=9sToMk1<CJR?>1s58ZepKkKksiu6gJyIN5pV2?##;yow*0Z+R?2zKzS6yj7CnyY#b7DkT^KMu_UL!=;s@6qSXsGJ6sCPN_+op9|vhsK}J)}{N67f!1eKZuKx}L}fwPwl?DI)Tsx$>E?pN%MZ1E=;OQY$hU<r^ASr^=(pLYHS^Mx6AehsSZb%may-;r3z>iS#mMA?<wWvJn?4QpFI`bhBP6TxHr^`c+TKCoA8Qsgt3PM5~f;J&{AA=;qWqr+%$pynFID<&jKL#it}F-8jO{Xb<}1bge>4rZSg~L*z+ow%sE9WrP#O)%IfFIYK7rF31#P!3N99^~Lyg%iO+6Gg2#xH=RYqNmo><B9cf^SFW&QQX+SKrl>v}k$c*%(JCr5GbxTjFODIQOWOO*kmqxY$aHxz3#1UuwwdBQvPr_3Bq3(WRC#3?7;dXCiC)jfBObnM$DS5)$dBVG4YZJ58ilyjR^~4vDcvLruRNWbRPo}e%EB_z48r$Cdq-wdt|_D;;cJQ@VLLmA)6cs4FF``DmtAC;S)AryyaiX{2iq|3H&sF%l4fcXU8iE1XjKpGl&KC$?VDn$BeMq-BzSNrNf6+JsGxvYV7&_iv>aRz5-cHffe|~LC1K`*ER28(2MXR6Hb6xn;BXL!1c^f>yut(zDgdy+L4^S(fCLj361)af;2;A528c3Eu!AYV0tZAPEFbPe&#wms4jUw}!3G;xu)_`>93%`79vlLQw*UwXmN~_g=)eOAEC4Wq1r#cvV1fn?Xjw2sp(+>(K7j-nRH%i+LZIOw9f(i^ePW@54lFQ4kicQ;veX@%M@far(*F!w!<W^q4H9z{WHv@d^{R39<`zkLUQyOGtBl_n`i-jp*mSPSc(umYY}aY-N_^2Xo|S&jG)+%*8AmlMQYOw0X}GCmB8yAkpm(M<4eB>ytRno!!fGg~kRHSF$MOt=POAz(eYoP|zMFcaXsIHekWst}6wm7+G!<=sxvEqV%Zbd`Y5B+)lbDNfRz_LUnvrNHWzLku`PIq4o{Hm_kLv!gG~sq#U13_derDzxy3bsuULr*%`Nb!ZuVT1{j75spa@3|~Sgh0~UWN%-*w&aQBGopj*FaaDd}=+l7{9b38P4lNAzG0H*V(I1<u$sQnomhxERV$SeZR1UK^hO4G4)fm6mxz=RBw$tV<HbpXza=`RV2xVc!qj<M0%>#*X8w-R6S1VMDq7EqOnagFG?c!)WqnxFw~~eWtzNZ8XA*me5shl?AALp)2nDk#uOEqOgZc-)ytD7IFvX$S6R36m`G2wsLAB$rYxD#J#Nhi`BLPG*hc!gGOf;M$f}O|QW2F%BF`g}2q`VQV^EbRb5BNS8L~zuqy~@DsN@Z83(SE6vxET%6otv*fMKF1QiX`>0TdxflMW3;#^Z88d<q6f(G&(jT&4(+000930047CJ?ryYi3KuX)Imdf-#(8Qj9S#XsH3GID|ghqqerjdmYzFM0Dq@pBZ7>~3?2C-Y<i5ad|DH#O9d5}%QP8D3o~$QdB~ERXkERwNtKUCrLebR3xxs=w)FGP*%RIm?*zVR^z5X2Nt&as&V=ex@vY^O8r$110Wh?HW^s`@AOW0Tt_O<gX3+vhCWf%DiwW<*y1FGh{ng+ml~F220ayM%g%6U1$2y#$5g}jmL)W#k%oX#bvn_(nVyk}X^#+7(CaYhCoT6}cQ$$aN7wy3KXomRNu=z%%oHy43>NxveRS1R>a7Xaf_0=&xBUOE{s(KisB(ZXMT6822q6TIGvW<pr_>E@uu;P4)i0AVklfvNJ@np*WQcF~GG6bwbka8U#w+Mu})TCjV(Fn7ZaFy!UfGprWM?`G1(DE-h@Mk2g8-t}SKqfToZY5>hAt0zKABEj*Ugv79&=8&uQEATLCS|-qh=!2RuTf}l8)M^=g5mI%Xz*#KG+dV%)+%AQuo*1Pjpw0WlxJZwvbM-P+ni`~H3qt_W|_scZKK*#Bc_jW0p>?5>o8r;5?mLR*tA>=W;b5CRyl8L_}m9<(Ubn67EV;h4|oRV)e@)JZvPfTXdqLA6A=4SrVC&ITwU%!I@=pG%t0U4-cM~+L)KanJZ9cd`*NFCf;J&}CmhJi8U<GCOdXMOIfF1#`JvGdnprc`WL22|7>Ng`u<_6K^;9D$5ta%!I0Q-!Cc0>c%gN+4zn#5JWVgKGu_?kXQnezA=HnH=x)xjU8xSVey>o_zQ^6%^{Z%Hnm19ZIoFEJAt*i{+{N9RBwJ&if?~*)Kt9NyzD3?O88}U#T6G-Xx2PpN7txNQ3?A=Bc--tJv<0Ml&p{p18486VX!psbI^=+UxaC=|W%-jf!Sv1D$&(w^SGq);EX#k?d=`;Uwgp=grNwrvW15AWyR)u&D+@|3!Zv~U-w5<<iD`4j8(Rx0Ca0hK7D!v%9Y2fxFJ4Wbb(+z*BT;i_`%ZP-&rveCA%;;Rn@QH8QhFfdtaZ3L>GeKo=+})h8;4le@j~(b+^2Qztc_cdYd~8$+N`=>z#h!k<`xYOZ9S6e}LFf@@gu@wNE}$&%rot59tWOQCF7L2UvpEEyarXJ!VOd&9lI2%@P#|=hKNtw8o*a7LHZAM>%F%yWEF0_!o&<TG2J6CA@pnw!>_Zpt!#$OOxQ7jOMB4D&H0;4W+$@Qbz#hgb#T*jChX*6*M4br6-<do4&!bhjA{y9Za=cu_r4RWXkd6HL>~L7b>hE_8!vAgxi12dV1<A5iDj$ujlt|!y5IBA^zri#@G-QVSPm6ym*T0JujbC2eDx;7nsD*)mCE|{quSWU}V%YsRF1XL2-&LU!8{^9J_W=L$?Xk}A^?<B;7J6DZA6~waR*mbi;w1(~>0JFS-pT`qB{<5x7#d3_D>>+GA`2ZVUC!7e2KMkAtERW`N4On1YprPaHna73;g@;cqCtslxFWGJGsH6&QL?(J11*Fa#HRzPCKW11hc&a#+z*DHVGJ1*FY`ERcShs%z~-=cbv78}lLylO`2d9#kue1m4+W7lZV&PEz(6g7J%xalX8e8;iK8l{HHN!_X|(d5R14{Q!M{{@N(zvWWGiMO0r}o~K^Igyq6K^>X2q9SMh}=|5fYtFqc+2jInq>Mv|KW?%R6WIbOR^F10|gk5$6k46z<O;JZNd!j40vyJ}tkD(PaA%ky=4H@34^w;Rzrt5h>d=rFrId6H;JuzyGi(kr&?da1fkSS3z_7Y6YW@L(~Q$DKga74BGhCmIidycF&u$szcX*4WaXIAGG!Gj%N^BR$zsO%ISTO?jGI{MFotSUCIC$0l!6+qbOxF3+e@G79L5Zby1muhcS~uad=?Ckoy22nNdSjN(1HC#H}${CO9H^LKlO2`^dfg%z%sU+PY$>4I;I}cG7~3Sgyk7Uudwk_C1bUi0o3`k|(w6C1YNwLE7Xijx!oFL?{3Tm$rxj$A<wR87AW%nFg0b!IFkI6+9oqAqq<w2cR^6PHmeT3#*kos$NQ!RW;|K7d}<1AL=>jh`vwE08}|GN=^H<ni7m+zR~&-q&_l?!w)TOBviEIHz>p~+6$W8Fa8v><vdg)jJ5~St!8o#a0fNkhDbkdQpqqTR<u20A4&Q}rX!Tf)(Zzjj0*p_1b|dDbY`9uCw7C&QAorBmsh_Do;;9T6LN#V-(_5ec{md!(gfKUnPGwqOX2QErgn|CXUt-rU@{0z(3H_5eC9M)MbI|{bJ+AF$l01|*r+7_5BoahybOA@t8F<5(J4y7@pv(Qkm5!qDSHB=t|wRR&-Wu|UN{>t^-mD+r`nhDk!g+wnMay_k|Xx0Y`4-A^;zTwx}(zXXHOEZjLsAbjNNlPJ<7uGGK@0dO;IAx8<J|HKVr7{wd-Y6Wb*HU|9gyUY7q3aD_A%C5AiS{f4f>y^*uzo+I4n`z*e@=$|)zD%}aq3L>5?9`{T(&sc%<%ue37a4@0tUcYK|G9IdY4&!W1_l#vQQrCVWwUGwYyMrs2|R<ImXcY?*oCw@uHJ@ke<VTIj86XQ(qfrsmno_P#44E+vzZ6e*r!$&T#f=<6r+$1g4kbgvO?iMZTD;Hj}{A^EX_!Q1c)^2$9yU>E45qmyX?PS-!6<TIh4gD>(_Xqhhfp_`<X{_F}4eeaPL*cjii&Y&J#S&VT>fITcuwl^A0Vu(G#I6`y06@e_7KS!BB$Eb&XM&Q)U!-dXN>SDgA>xs|3{|cMQ;^KUNmkKwO9nnEVE^Rj_AG2T;naYyLqOyp8I;>xe}dK+-AbZrt3Qrkt`(H^&x(M}pjv1WCCsJ#GiN_f!zWTD?8Bzv!JOcy#oy{Mj23{$-O7q2PItW-3<OYN=y*=kL9=H~7K8ND`<ENExW_C?IKg>Mlr#HO@S7Wh&orEkc(u`IqB^GCprfgpz{(nM3PJSLo5ze4R1Z&V0h;-sHJ@ifgOyQf4#@?Yh)duA3;@PmawvzmSUNEz%JM=5Ttk39t#PHGsCzia0Ic3M7H<741GYV5psW;OCW~Gf&X6y7$t{x1^sbt!V**1g|3<0)bp@3B@fgU0av`-UelcN2NsC{h2(ItLpFYaK5+z%6=m%U@X7R4=XQ>$)W2N|#^iu+);bRMv%~eo=eB<9iDlpx$=R@c6JfHy)(!^_RZe?MMIC9HLUK#5o$OQw>l41w3sf!(es?KY*DXZd%KrhiGgNO#)&axxI<!z`=d_ukH<iuj}Of)RJQSub(a|8J0-2I2qE&_+ag<Fjo$JL?a=(?(E-r!VVT@dG9@%)puCmufOQBZcwub2a4OMxZQfY~D{NLcExf-vNS9#+TVAR5KaFUXw~NL)o((15ytrS}DamlzNgUWd~8%W=HM{^eY5@vguqGDq--Rr5~?O<PY}x`3Z^Rk*EzFAU{u_5o&)Ue4z3t%b2;TCn_V25{0&B#$jtNeIZ2`;tU7<mL4K5Q|7`E|#p8A;Kp58w=kwObwZ0WIaA^Pte;76}!j=@X)LH{iQ@u<~W@ojR`<HW-dB)pijG+px!>0=NfseEMC0Oh2dr+83Ogv=&XD7SnRD-X=$Qk5sY0>&@`y+7U)GZnapjl>#8E$QNUXuSk(HbI6;$%u2VAwqRmI%&rG~Gp!NK1*<DMky^K9q%f}J9m8>pgyjTg|pS&vm@^Kl)K2J*~)oQoGDGES;sDvJBG*vC|JSZFRz?>pD4$?v49Y`#)uSPYGq{X$tC@)=}N+%|Gk%;;kQHVu#-RjM8Q{AA2+qSPlt7No#+g?!!6b!Ckgq<bx3BN^Pp@b&?RK5m*fG*O52TfkPHa(@r<W-N&(eK!${B`~F5rXS{bk01I?Y&1sOg<pKBw{4i);!n}p_L^B3HBLp)W%bnZ9-5lH4;=orHJ;4L>$FS$GAjfX$ZDxR(H$|6)!n!b>anEj|@ruj%ZyGA!v3gc)PD{n0L5@_KFr#vRIaWc(>v4i9e1see#=RnAgx4(Ca0*OGm0D;@t*vQKsASsFF0;sxy(zK957<fxWo52BizC_b`G%nrKiKyrB~8j(|`KPql$&)I5?08z9I0sj8If9X*-Fx8hC!ih&#$R*$WzE8H;(`KRgu`F|ebP|<_MqIzdx*d_W1Wa|1EueG@FXpP4P$#3Jd2ZDX9{0RaOAA=vkrOCg2&rl!8Uwc=h6YXjgfF<$p_wYocj|c=<LPvHuqRh&Z8@+{T1)(&6H2Y}vI_9nLP6fpydgSC`wy6^(7`^fJp%ZbrngIqRBHqwywND9~(|ee|7wPUk@;ar}lbKPL{gb>EzSRw6*NVE&G9O)~0Bqn_L!&&Ta8wkaV^2nZ0N#NbD<TNC2o7MbNWIK5`}jJQ#u8l{OngS%W@0D=^%S69{MzU!73{kJ9qe+f`nL-}hzi4Q1)!(Xc~0Z_)%rPZoDpY!4JQ{U8hZg3K07v*Y}}1BJCwN`XO=RNeQAIM6<x(f$gW*=`{ThRm%@n4a1+NeBVoh>OZ#YQ{9Hw`odOH^w0h!88~!V{duYg4vp4|OgP<f?({D{T)IaCLuv9l%T{?M!Y{H@+`u0(|bTQ4hI^0bSeDy97<L+>$0E8;Gjrt*fNaX?4g$c(*2geWTtU9n{0vIlq4j<Yb6erZHk)=Q7r?QpXM;-sE0IQF@MN}c&Wc+U$>1$w8Vq@w?{;)Sr-eK@s#vH0p`5dqTOr5zx92kK&10hh)Fr^B$Crp5$gY6}(0#oZY6K1|D-yad$^Njzea`pH&^{R3NQcaJ!B(ii-g;iccGS8Cq4#GkAdXqKA%FU0Ei@+^wQ`5{5l0h(WFqp<Tyy|QH-$e+^td|d5$2Eg42cvShQ=H<PQDC-m3VZKtfi=k77feWasgNBPapW9Ur&680k^Z6{xodpwedy;K(AF~22<SJhgj1eyFp^2G13;hNN3-@?%a9$xx~E0BSkjId0O>-%TF3WsQB;KpM|l$@@hYLJWqKX<*du$@&bG+gLZ)C_W5Etuy#60_dUV&1D900j*T*akA(#)F7CwoTXrUWlx%0Zb%B_slq*zww>4GK93YpsJV*25m>Hp-1T7=_bRd5GNaE~(-P|Ym#P8jTUigPM^zguiWzAhb(`B?-E9A3~8`7?zAh%f)6{?C0pbAB768^F6;oF|(S{&R`B_z<d7**2h}g1^cSG@KT6UhS)rnbRwwJ0V^Z1GF5UXCR|zab!zu8?5wbn%0qpj;5U#(dkv(8hCP^=(X=XrUEHVr%ev={Q=+}TN?}k!xmcDMb91zP=dZ0@YP!^+~m;`!CdGoA9|+TOi|QhWJf)K$7}k$(6^s+b|J%T6UsAoKY5mfjuj`CT@6j@J|$loI|T_6?h(@P=-z|%EcJp|?piR)r`U5_*(FBW!uc_j%Y{CKl>d!}(`-Q0&z}n#SSQ5m9cnFKk1VTv2!@bJX#VvvR$$2*A`MMyChcok0}|lF=?z>J>{!0-hI@CGAU<LkR}iFao_|$aL-HVCWirS^f3ZO%Q`B=dQSdE1As_;W@p}I7ik1lIb&>#yJyro2Dd3bits+pX(B_1_)lg@}C+`c@<3v=EL9e?gqKVr6`l$4<jyme9zJ|9HD9kJ#E)j9Y-?1M7Uah?L#MFVNc+*+TJ<KRbdnwu$SHMS<X5+VTS}Z73MJ$SFE4;)7wok$bq6tbX770ga(euRE*fpK(>zt|(CDMMh0Ko8>>#(l`%k<G=zIW3Y0VHWEV*me3e<na7)&Z%!{<|nbq_LY?Y%L%XfzcGtz6SB-hW*_tKW7C8g_22u%`~XGB`Fu=YAJ}fD`wI?HU%!ZMI^<pZ+)|_#c=zDw{KzUDqOhl0-T4JIG~jY5`DG!)<zJ}|IYC>hBpiL+OZCIBt9-p-qXJUFMCB2mNIU*v-zLIs;&IvAp(38C@hKVitJZ{C2VwAI(=$xp7p{M<YqSXAzVF~EIq12wgSH-1Mww`W``#nYAHU+S+W`sNA!jT8@X(OLo6%Um&+0YZ;Dx>1==vEBUUGsFZPF4<Yx-eUkTjLLsn0++Lj%p6iC<qyD;UBkjJ4XV;Sl6gWKfygVOX54CT%RHp}z7MUs!ahYcZw!qlUA`5GZEd1GbwNT7#tPEoK<=&?eKNG~O|AGrFwCMs(|W7k?(vHl=&tR-9Qob0|1Ow1a|d!zGK;PxK|I;5$A+UjfCKS<`6RFw=Bhv1&Y9`srRyt*G2Qe+7^4&i}cxd1j;DqU`yH6G;S!^xoC&(QqDV3LCbH4z?>ZMFwyxL~QN64<VMri3Tyq}{mDS}n@`3h<m>!(<S5aFTo#_}QIITn`e&!bj~5#jlGR9ODP?-m~Kw5?l}AQXF*m)1<dt4H5dd3hRdjc#FhCHMbfV+$R1y*25-80*xBd0bX!?_xIEU4iqXUhTf+}dA1<p6nv-#$iUFgmqu;M6ilV%RT#0eZ5v+r2X7ArJK}W%;_sjm>Cg?op)pK291|)YIsyyvB9ld&XnuAeQC(K(h@gNzqwxI}RDif>3bEs0gD4VJCm7{4nvePzB4tnRz%0`$gN9KZk4|j=p{;ZC1y#{bN*+(H#pOQ}H8Ux-2I(zUG=?|3x8R<b4IY#Sz@z9}RFYN4gSJ5#e!D3(nfZ;xI4g&i5^wj9f6hVMC7E76sbS;snE|-G_J;L%e|ni?`D=XtD}@${s=e%569MVXKpIvDibp5IDs{jSN*;uv&pp6_!g?>1Ekw#o6&32qhMOpqu7^vCE>;~L2oFES!GR^igDrVaSn-B>xv1+uJ<ft)!E_m~DB-^(8~M`69H2362#)m3(`1O6hc)HVxOvhNpz-TNuTG}X&BUx{w$3H19e2X}`zDw-iDlW=AB}8lVk3A_PPWB^(MF*(Zd%bpjx7(tJJ%TcbEFwB<Kid8do*_zP1AH&o}gmWE@xJB1o|0mlti&lnSEtzJ;UhJ_+CE)WE|LV@hjj`Xleg>^8u{yWUd27zn99-R>MZl1Q56VqNR3|Qv>UfsZw4a4_%`q6Wz$x<^7t6fJ(=Rqs8Sh(|vlJ2fz|?)_^E+9a{#J>mKw-NL9Gv&tsjqw+^{CXm&%a-#Zb2ORLRfORna<o|ih`_zoS<zuwFc8KrGL1E#Q|_TP)HeOvakMG_?%TwKY+H)d0l2W-trrN<$j^_28H*zdwqU><-H862}{$H2x2&M1IEFN%6T!=Y^vSX47zC=xU~nAcBK-uVCG%G(eQ09wMdOmfC(L<RX&Vlc`nQ8%eNxZu}d2QNpeBlxDxD&N}k7WYaCaSsI{tb3%vG|E>4^`HdmDi4}cW$$c1G4)6==pk6?d@Xe}fU}nm@JC^vi@yV0pKS!O<ak&xOFL|h)EWZ=2pL?6_v*^q#H<~3w#M<p6p959E&G4l3-Ix<d@_kPp_It9_>ED6Yi1vA3~hEQaC+3LAn^E82S$QOa<^3MBfr7kfdXp7D4B<kr~}eYk5IJ;Ne{b5-S%d(_WIHYG*1&9MQ<)HAp2Li3~bh(9XJEM>Il-a3Q!KcCnM=Z_u8m_8NgPU+`)goZ%)!l#@q1N(dQioWBX=@%Yl$lh6kd4pNje8_w*5eiITE8{Rr^0$@j;Cw(~dX)Y@9_l^1|<qW$S@@fUHFr`-pr;G*+@<9X_GpW}bVDvW8F;05g!smFfuc2GkWmB&{d!im~K(tu$rG!e*aXeD>BXn>xrEc_;Hd<Ly8Aanh(ULP5B3%^U=2utoa;O=AkFA&(0anA?fAM_-OYExMK&H;hYn`r+D^F-0)03b|%W|>Hkx?K7eQyM-bxT$2U11stiL?M3W^GxGbvW&)YfGxiSnUyJ1_uMGDmyuR7Rsb;u|KY<Wl-{0M$@B87sYYE_l7hHyXnsSa72Hewr3vB!rf4^~oi}8qVhb`Qy7wuv#>9FgDzgMXkv+DmmUH4N;{<WuOAP70V}P6QXPv7yVUo6ziQ+2oY2MqGdu;oqz>x*$J166Ait`S$w17U+W+!q7|F|MKI)jqWAk<J~*&}t$@W)m13b0mHGPx%QacyHzsWmW=ehU?qSQ@A|C}rwoTH^3ud1wDDpu?JLUdQi2HJgi%f79#%k4Cafm^Z1RwATJ@U*@r(Tn^wog(PGoo|Pe%xU^%9@R$A@*KvA7>?)*bx^yp;MVX}nuXIx}6pR%4AVP?`O}_>zn<<>upKfsBl>1eelRNdf_xxL*zuuD_vR5%4S2_)bCvZNdG8ck`1!1pLzHHSCjV=CGR6!T@O8H$jz4^?0@A-*h3u#75os%S)W^*F=FYn15)(vH=ly@>(As)axdClJH+;l*ZtW$PNdCoeetxa;l%>8>+Hrhfhv4m>fzYB-g2?T&CkB;~cjGwzXc!ZuP{?bP4r84<G-{^vzjHa|6xacoYS&f%NFyks|D4Ln><h2pFZ3OPXpP}1+F7)V5x^|ANEtYN^8*^W_e(X+rq|54g8}P%btZT(Z<Ua@k!Z^^V!v92ZG|RZj-byrprXNQ3Qxh7vRNO@lpFm0Gh3)g}0`Lr-K8J7ZPN<wtpr&LvTP@8YU1d%qjov8uUHVWwCTgR1YM;MDf6qH0kgdI~0F(Tkn|RDGEA8af4*%M%jm15^0243)*u(+2{!_a<5bo^v2J3Y8WIFF;dL08o<V<}sB9?tZrH3*noZBSk5ro&*C=(XYgF&xY1}&P$oeLr6PjfiaGA=N->8}^#D1C9Tp^WM!igDH1ZnW>*Y&cjkl)XgYImPx%>y*nf1t?>bW`CCh*7r6kC(UlsYn*-8sD0BU^*Ky(+R<@D(zBzdkPW}WcLUMV@uDUSr6oN*VyFJ2Ne6{V&E^wbltAs0*)mGVOt-2D2Fjlbyb|XfD#p#{WQG7Xy!KmwsB@1fGmuw%SzU)fl$NS*9iq26mg>LtQfMt!YncL*>6X>ZZE^&*^(^~oCT!8zl=6n+!9?22iw`w1+?t>Ie#fnr&cT&i!Auc498-mbCXheci)oK}6_o5D)8<)B_ByE?Vz*>(R}SxZ{{o{tBD$cYfES2$wI_UZ%YMsFCj?Gg3Y&re{1KxHenh{5@n_0q%?Uhp7^ELm4WR|%Q4R5|xlvU(YwD-_OR(FltVoK=fwOyE{uO8U70I&<<x8j}mrJnrnNxuFlE(;+Jo_Bp3f*Pmc#}N;sWUhnbe<#^=8oq9zsXrDCrB&JGNSSgrSj9ON;I!FRfnr5VutM^0w0NvU$0VOAsA7@>@k8$f4Lo`K0N$7=9iq<`B0R~VZ;vK4Zx(R+Sr%i?!pn+9Bpu97V-Xhkb&rcrpeyd$Z~_>A<ui1I+zG*87&7l^e0A8`D0@Ju?A1r@xvCkD+wHlj|%uH?)LL*{Z|Zj+EtN72(+09kTjA=zUTmQ?-WV<BG&F2XFK^3<KqwVE8XLp(12!7FjCjouU1$jtVNjYAyB~Q0xe@lZxbt~Bo-*dF%`{t=$nkIWMVWol5>ne#{6}06HkWn`H7upAhBKunhL*ddym}4S}#0d<W)QK^(jpe^p4gSt|@XGhR{YM>za|XguHD#vB*E0lK`xur@g_%m$pxC|KzEdERKs^@>PP(b~Gz;&q2J0h-m!Fvj?0i%p3)UPG`KxxDh)ZXye@M+<*8hPXo5fB!cZY;Bjm7r3+?W?-*5EfZ{?+=_xJ#TzV}g0`tqEiP1pj@OO_=?lzT0|A2w>_9^Xt$LIy##+*lKuVn_`Vjz(MBsYZeM7kp7pR1}Zrd7Ik2iZth2HIf>{)=Nh(-Vm$_3{|-E&PfvMbS)FN{j>v5cis+PNiyGQYobt3b2wAh*zGP=ta&1SuDn+a-U(~n}MrV^<g6DMxoqhl!Fb7o>uL`dQnURZYFDkx+2Z~Tw}!7oZ=Pj^89j*0RLU2e&sh*i3E?q%W+&@NN&R)`L$VoGx7i60A4v0L8SJMGO&Y<KDa${mW2Zzti;|q1k5&RS$L}WytY10C-&_>iPYTfn3Xt)`@HP~E-ymP8+j$*<@TadgWgRg*8*(I4pmzf14vk2E2J$F)Nt9?Jtifz)uZTD+4s`OT#xmHyb8k4c3tjkp{ZY|6K(|pA{mco87?@<TA0OMu!1*7xhKZ*-vQwy)4`_4T|UXjf`|G`n@KwUjM%8kC6`WLb2T;xgh0K6D`|8Ww@M9dif^u&@|!S$)`DpSO@-(}mNugxf!F~VJxi$T0_kje*sJkxh_Va!8)EzHdWb7N=g-+R-BQHFFlf7y=hC4)`f|J2Dh!|1qa34@Ie**{|BK)QjjiEw*vYnWzcd(NMbf1T<mTfCH5b4TGeG}%`mg4y!YJCJKiEKrt~?>{8`~_rJda3XXD<<(>0oN&Ty68BEHCtxbm_8z^x_WB0}aZ^+GbTs1@JQWp@B8#6}dMh?!`B5`r%S~_=Ro0p)(gmq)NaTukm6?x+eF13|F6H$MiKszXX1t3E!51786(hBIw#})0X2+cv!^()d!~?U8fcm$lnk>dUCzQo=p8b0Hj3l%9Q*p4sk@N(Iz^Y^pkzjKMO@W_3(Nb&${juM3@moP(>>gT8;FRsQ4^qJBUI|N1OQjI$cS{gLWC@`=yBNnA$2Was`aC!7vClf^|v=^yxsG+GYpkh_hO|jhDkW;YPBC6KgJ3Sx_f9E%{t@+*IzZ@_!~EI(=CPn2iJ@NDl~zo3FmwhPySp<<Ta}owKse#7*Z<cFPZVhb8!EI5ph*dc%c9{J~tu+&SV>AA~Loh`6W*YVBau_SaZKtyVm%*kpP(T-ZL>svwPA0KzM=+C~tf12yf)?dRo4s{?<y!suKZEOIlm)d{YU>8TCwf6C(cjKgIIa;k2*t}k<6R*F9^0Lby1+Y>G@Rp~FmM&vZce)3~4gVKfW{U)B8!!#bNtn0rc72P=kyDvAAT`26bUuDH<Zigi+vr+uN^&m~E&EQlPsP&^-jrcM25oc_;Y9#re{S6EgLSA-ycqgK!S#YXT9WrfsAK40Fye4NMaab7KaD;$uYr`{Xpqk^2#)bx}+0Tw5MxA+u5!}2&dsjcU<q;M@YxQoC-Xq=?F!0|%7y8pWsH$^!&Vi3);ul);{?|$<!Lw5rHO003pd@W8*~Or6?DZ1~R8k-izr)dIi%wFJC5m(>u$8tVxv-J?^Yxy#$1+oJa0@+;7}ORgx9@;vEft`BhfcP|yYz0jE39o5Ld8P~Eg<UBhp_Yx>c=Pm!m|rWC*WznF_b_L@XWNJhTm%4dfijBZ4yDlw`_&HNW3c@eVkG01H69%y2CsoEYNal9>DgMjQV|3`T2)?u^Nb~s!C**hyeo$DMCm}VpFz$a;ShW9-<283;zKQ0y_c{%Ydi=6T6Rc7yqcG85e9Xp7;OKL-erA|LDH)#RYGm4s65ipo;X}XLr~AzyG1fhx0c~Biux7v93L9!-e8Id>yv}&4v$Q?f2eA=*@aY`xigmi|(U)1O_s{wQ69$qffd&+K?hs$nQPuZt3KtEi+g~e;^vZpV2+}9*oj8er_87nIQ(#37tFn5d+hpomLSC6hs`5kU?s2fWqU|M^dYc;%fq$LZ)nW`@v}70Rh%awZD&DhFGHRAGU7ZcMhLNcL+~XD7ztzG5(AXP6HFZS3%)a?Dm7ADdTJ*U}F--H~W2@AHRQJj8QfhE3g-O)7d*;V!!9I`^o?L&&`%CJJThU{<7VvM~{$WNBI5R8{Pjt#~ptBvPu-7D2k#WwInX@vA)DunH7wJh=(-$@CS4go1fS)3=p8IVMm)VPHAkj;m;|bgtK+*IbT=F!>E!0d-E*b9%#<#586!Ci0&Ts_+<R|$W-&SjPm`rbH>pjnA+X9PaNZPzX+mq7v0q+aj{Jzz=T9&U%&e^7&}Vn^Tn<<&vn=bh8<}-^SNuS@jWENj;(xn->Un=SPlr}Y(-5q1huqQ$^e9!BgpG-&;82j(5JU_37xz5XuEcQ?ms#N4*-wo;7>-o-Tt>{`af7Pg<WDPTu~|#T&?A?c(fO2EddycrfK#Wu&^sX9#sMd_4-JhA1{PjV@|?{;8P=H9lt%!1Z{0ZY@=%BbceQqpSgxB$HRWhFt?hh;G7<8gvaBka3FyL0uVsd3;`^l<DJ~K027!@RzrqnwPiUhOG4eqK2hpUZJKx*6w1W~@9sjbEX~p;ypySJ=v?57%`j|Fgn@|$5*8qc;E5B|4eSpT4iI<|2<X&~7<(yZs%##L{p&N{+8J>~9|T;8n0RW&(amd!b;plo?v6#}iMsy$&KrE~QDC14p_A>@y<c#K(B=E}hw@lVQ2b@Tgd7=HH71L$0p7YYta^R3X!hOUYE4k<g624FnwYTlLHT^nrT&~;%=`O%??niiPM#0aX86yurHjt_b1=&I?oIbO;nRn7`qOq)di?nmN(ZBhE&JbuGsYL&S?vjh@So#z-@i}3mv6p)2jk|sL+4ZhqyYoz&K*C(e>WX{e~)(#yFvHwaLSd{vlj{%DF1crZ`sc9xugCq<+}t76#o2gce9^Lhmm?aN4uw#(P5l4QuyY3KB3<`@BR)(*=UT?(a0T+Kk1yK?kQM!JRp2IyL&dIaT=H~VTpgUBQ=U|@1K;uFji|>TU8c~eUMm?)h^b0^Qm1Rut}(1DB}C))4i1(U&pshZ%oLhv6+ywM#s5^&m1L3%KaZD$M<fRwOf<Laaf$z(lt)}O?@LFBpb?Zc(dEw*Twpy_Gb-GC|pHWy)10~<JdHiW;K;!Aq^iT^@361t#oZltHp!OrJ}-dSvr-sWj~8Z$f9kyX!G2Ie2Z+SNIT{v5sGbE!%zz0Gz`N?uf1cDXrE&g1gS(+L@PWqaetL_V=^juYIN;%MNxH{CTjbk1DYl^@~Sl^@40q5RrOfgJ==%X4ckl)hQgE@MUmrDF^lzPi;AO*H&i5Qg`bF*pYbj)#In*v;`z}__;vXvYO6_>B+;nULNXQ!zv@+MTU<d<SPB%FH=0j@QB*8q)I`KSj9roxZLJX%4H__Dh^+J+MZM=55dkJ5thU}Eg1M(?f&vW~nt1{%=x_(b`-WW=8%9w*n`iVqlB&9-wPZ39eASY9cBN}Fd5c|=B|+?BW;tiPfkSvC+E6Meim6IvG7V`WMK)}$Bnd@@<EminKkAB~RTay$V%khk-6!CwALd6;G+|V1z~Bl-1cNCoIVO!#>#UGZyQrIz!ITc~CbAd|gEKXQ(VM7V*HY7~YJ+cB<;+7>Icm^=X(9~*fMD+^Y0#j7#Zh&|64wc{NAHnl*-(s$s_Wt^Lq*hvmx@qKvdKg;j01P96~$F1!;r;bE5icR>JAQ4h9{A&G!<(mIvzPRoo4Pdh^WIA6OGQqHNXUSdldn#5(FeBtOpnnkU%SzbWdxNOqUIp*r1D9@go+@x`5ughG@{W=o)KSU>5k;1lqvsx2%OhS~6X#$ngjiuz76R?wOLG;A62^sOlcmIJh#Qq3{kqiFBAaw~HKO){*Bq>e(x!!IC7suM)Q1vPzsxN3!r!_i>|h)eO#Hmsl*8$-}`OOa@|-o!Dh*TsV(Hkyuc&rk$&rr(qoK!*y{O<EmO7qWT}Pcz`YskX7Y}a4`3LNtEoxBG#oYH=ut{r7R>gX>D9wG%o5+$UewoDE5+QcR%S_mcik~m!y?yjZnutPozya-H>9Lw<TN0ZQ*l~M<x3(XATM@5Ei|^eq`*qglAiZ_N&Tf!|W(ikK%J?%%Xo5^7J^mDQ~;KXzaz*8U|CNWG5Issw7pUsuc`R(x=Hz*jQyJ^XFZD6K?!Il@a$bO8T(}iW)Dn?>Syw$>X%)V^fB~$g<fcZ0?ZbM;yfSo2#A4naGrJ_`gP(V~;u%E&M04)#G;D5;{*8X^)&uGe*|`oK+MtYDeE&>K!9ZEA}4r-ITd?+#r@2PnqubmNY8XA;YQ+W+6vs=IqlWh-YNxs-4W!w@Q6Pxdi#z?inL)bT00ePzOl#0pp>HQLzN7B6~Hex*=D%%0&>aV68AP>SVFh5F9wPYb!l%VtFzWOhRHW>|85z=VljqHy*pBN227iSe|P%595nN!P;T;t4lRH-7O`xsaNg@qH;JCm6P#!dk>|5cZ8j4H7Khv6#{W0HN|7X17qb-)Mf0fX(IugQmBMCsx}h<<3Io)9uUd{5`jFP<`@vi@gDR+NR*6D#S}R)l&m-qLLr3!B}9M#U?9LC0RZb}rQ*<dDDX>AUSKxAnqNrI%o_yV@{LxE_4~h}|CS768Y^^kg(^%bqjI&xUUXOQ@YUk4EZ3qpV4G%D0k2_(0&f~I#M9F<uYG!-m$?z)ANVxzH`X@9&9EIe4laFK9?>prZl=9VOq-B^UIA}TdG^fmnJ1`TZT>q{vzF{1y9eiFglfg0O#o`{exBunKw}mV5=P9XXU;fkdVI65&DD3_Cceeu_rU9jaU=?;#SG)9NAlXo-<2?qv@SA({XLEtw5fX>#W{H`x#p^cpf2(}n4jN+KygM!P@R03(vPE1r#ABZGmtXm`_-Zl_b5h9uo(2(Zd;N9GylD+Pe-c_y=-Rg2>AGMSf(M%jMkKsNJvPwDOVAK&fnR0r+vw>C~I*lZuk4mPO2r;aIij6#0XUmIzgku?7YH|_jPRr2vUt3iAR(rEAld5;3pW&i4d%qJ+WNFGU(+n>6vtrR8?A?6v&-jlQ8;5ufoO{2$nr7aXr6_Mos@tw8{0Wp;&Mn>8N3PR#^QNB=g0iE}2QSIS}=)v_Rr#9qbbBR{&={B-j0HXWH4RM9s{axzWt@q)8L4yLoCN6DL1{OwLl}&|zBrw_>WJ%~MzoVD=uY3@<pRkH!GwRCAb6;%1%wmCtC`(`%mLl%GAILovVzl43;}K3tm6h~J=Bgo(*OP6g*9+!EZ~UhS_9CX7m(NWZM(B6iE{bV$m(T<4Hn_Xb|kzo|^sN#Imgr7;o(e12cn>y;bms?Ub@b|I39X9(*$mvzD~a1SA5hJZ>d04x2eAaQ&jE3Y|I_2ygS6*sEGR((v@OxveN2^up67e)E`9VydRb3@7~Kw31IoOmheSKHzgX^zcjjCei{=*LdODu2-KF_cgnwJ777w=_{XS^T1kBE30;tY3~%VLmh0WcA6OxpH+dNEwHr?Q)7z;}4b55GvK$OYf#wLfyLrqw%mFXDv<CvheKWsj))DPklWlqKtUD#A}WVF<HAcB46N|?kj#_&mcipa0K%ml*lTcUlf%Y8_anJsOU@q5`h3+6}b4k;lSD5PH6f%-{x|&1&sHwS4xD|7N856XsDuEctrH_y{nKB>PqzbmVm%Ef<H!~%3e81U??Q5aoo{-jIQg3^+)j|p=sf|an?r3z<lF4a*TSKSH&x1kYPQDxB0|{_m&WXW*r7-0l8ex?p`{(ekM~;P|~PEVw96djjo14=<Gr_D9c4@jMIjDbg<h(EKyjh_X?`cO$z=2d89qR1_j}gQ6!2<d?%|KWAz{8wvP>D`cKSQcLqEg=2_viVSTiZ=ncyI-5Mp*6X4O|fVvH)9|~-`*_bc8mf4pI^r-!_z5R#KlE#`=3AR+Yo(7xNTs{*}6S}LZj+J?k54URZZvw$E8c@|ba~YS^+WHK5FGFy1y(G41^ydBM9vlnL!;nLWR`CWc3W;Zsq9psGsQGT|j54h<Ok@NAsRaE7&tcW;)!ExKqx2*oRKe)jFN(l3ST(X*UnY*ZD9r<(*wm#%aF`NJe)plF9Be|7IgP<~JnGzj+Ab`rL=iMTPcVr0LKWWGI{|kIZj5FJxRG?vR1k~~#}Rtvz%&{#H=9W(0%`7Mc>saYvGPp8Xe73sV6;kXM&SR8ege86&EO6q7_E4MQQ`TL@>&v->n%&g!%c}lA&Sw?NW_ks_4JMyZBGV_DvyOxp@<lD&#s-cQDGa6qQq(Gx5#l2k;cX4LUm2)d@(@m`yk)x!r)Jw>M`cV@Pm*+v8$C5XE{u$!Gw`mr+J=QCPUIe3{wJ~YSPdlIj#C^$HQZxv%(3JgjEVEax$zclG?*jMWQP!I}(aCI<%=s#!dZTwIs>78mP=#*AtCH;6QaIH%+=Hg|pE>-E!j~8Xz;`5H1WV2Lz<n07|<OAGg;U2wzVjS*j1TE^noo#J8ZObQKUxth_x54QW8qYb``7qD4OcIc02B@O7ZCI-uHLgXTdpje?>>{1`|q0C=EH5M7G;B@qBt!^BEAx=wQtr*<uXOm5`}82Pl-JWt>wIMoT1Dt?nB5N_1`<^=kR)&Lj|fv|<0^&`(>&AbkhUoCr7nvAR@O2JeU+T_8$nUHpav?7Q+eu3^uJN}%p!ckC*7JpBIX?xFV8U71yr9j$+Kw4Y{5I$@g2i6LniASCw*Ogi*k<j;OOEUZxPf}XlE^OYhKK?n89YKo|EhUy=e%K8~p&gJa$|7W!2*Hl3)sk|2-e?Z}Mq}o3*%Q`WA4AA0?FJ6CUr<?fQ0JXB4BUzPCmknHad1aM`qko-VeB5^JYh6YAJ3-e;a_nIeA@e?#UXG)tCl3pU=UbfA*B~qZ7{}`Q8Q2na=Puvq4h*~)w}_r?U2tbSk1(T?7iFXn28=wtnRhw*^}oWoHmv$W9^WiW6TXi1HF-iIeYpolg+}yNd@p&Yz~<nn#`v}Td!Z$zbp0T;IEAgu83%I2L^(s&7DUYn6Zr)TTJ`aQI#kgvOc1@WR;ORhTtUj{WMz##$Ax&H^8FEaNoQZP7>Y5@}@fNQAgu|b0cJd7ldtf@(~a6C-}6UvCc*&!1Ldr+THl*`WjgXXpq@3np^BN^a>8y;lI8R_AR7>D*KKC^lxZP72q#X0F~AMqZ<TY<4KkM@rW}HiqpAl<I2+D`Y6k~&@bZwACjD!au`QNKH`><o^H1iJH_V$iwdnuo1SZ60E+Ukj3K#Db|+FvT<MGlf>#!Q2#ZMZMa5$R;p_$2z*};6w;Kq*Jx`>yI-;j#kuE&P$Q>?hMU#h5lT=EYg_7i!Fl6G1F|iSb=AqN+E-zh{lIlaixl5{_qUS!0ogSP;5_rOZ#}Jt~@^XT-SDaksbnVKO=iVYH4isa~o2?Zvi5eZ_08}Xj%oQOR(*iP8`8KkDLl%w-p#Q&SSfieVFPcsP(7o~fI>%1L<3;a*AK3U|=e2eBatAP5a$w-9MYNSVwto`B{Q^6{zeXVeLc1OLRG9y*Q(R+L7v7Mk_4f0m3p`qrZv~*(Xlat8hfPiVt1?Kg#k~<q6A<h{LS;IWwV?@Ok0E0HB<Ai7e<^fC_mA=b?}TQCks%ftLO^<CG%?bbkf_g$7R0QL;a>`^aWkI@Fc=Wv>*KZnXlnv}>pP8Bes=k7q3<<+sd^Z6X%fWYh2ey1r&l^yy$)5jSQ^??!??dVy^rVrjW_HNQK~7v=2jz#37OsnpI|#zbBc)|6TJwxCQLblfsQisn8Oz1DFqa;tetdpfTd{PctJZ6+iY7+Fdno_<WnAsc(<R<pFD_Ap;`BAcgvO#9~G%Fi!YsA#>{IHPTlnAx;0ycyTMX%Y?u0S4~ks#T$MxVpi$D2-<)Q;)u(>cjL}#@6|l~CAJ-MDZfy3t+L6zM#DyKp9;D#PP_$_903@Sz*Nuw%jzUqd^EZZ3?Kx!i0ichw?9D&0sE>C#)I$Z_H2ce*syT`>#!mI@`(X=bnJ*x#HltN2UCB;sXsh!kz&r);Kcvg9iN{TYpn3(7P8=o`Z1crMwqYWXx2PW~7;i_VUIGRmKhra6J0tj>hltu)m*0=rJ&w(FCS^a`ZZXK7l_q9@<x>-uL4Ax%<r35d8$9DA!(&6-fnJ_BbM$5Y^PJ=hXEI5NEx8wIJGp0>t`q<ig5z;d!D%fVsdM|Do&UpytP3>DZvI!O3$Op)Vx^7$dW!CGEn(b(vj%E)c<(j0b00!%-*g)4sk71ZfA12wA(G&@J$!=dED30~Uh*?yoj3XJVnJ$c!=Zb|0g;5(6CBtV80FD(?-ED%l%t|{6AWj44<2D{xzy7E3V5Bk5<=h|Ube|KTkD{}!e|7=^p2!DDRmwJ=!ST;_y}tLn5-9b*Ot3<SUtdc6b7<tW<#agVl#$Lx(A@iWC9tyu+Hg&f=Cc5GL(j!eYriu;@nlU$){IHD{Ca*065*+X0@|$l4YyKg=&d;mO)Zk3Nz1!*ekh|!c&qPImWzlX0_l&L}P43C8i$<!cf0i<GEGvwFwSZ+JiP`d1o@(e+0znH<w?%E_Ss@MO?0h#1bCVAqU%z7l77tNqjR_F3%{mm85={bbZVqMo1yW(@y{)#7<y-lZ*BMUCT7qoJk$)wULl$+k1j~^cliDWcDkR^D;4Hm%ip5_XTj}o+WAy)#@mSjUM7se{Lei>WTiCgy{x5i3HK!=-94{H5e&0WLy2Ly|e0`WI~t>SEvO+ojzLkr@k$`nwEk^UXq2R-~+pUIN12m9p^CSC;u!aTR@kok9Tl11B288%ao!=^}}8C2rVyADLo4bLlR=1iu@GS)U3KOtf-xV?5pg*XGlGUO?_Kql|PAp>;JfKir??ELRgPmO}3pQs!kgyRw|;lFq&vvP~L%;2TvDt-8*s&kEn4`*Ylu+ZF*%{Hq;?U<n5X4Ci90uTHf=VCWtBhkUI?lC`2T_jz~*FkX;nt*-KpjL9)yJ9OouSI`vuF`h6nABW9h$#7y=N=ZQ9o0?tH8hkP&g#Hd(n8z8118mj<#DyO>H1oW+d(}N*y9)>}cXo+VVu-pKpsqHnJ`DnbN5Lx7v-zZ-`Xa$ZoXcYp3pSr+ME&U>oDpaR`F!Jbqb$G&A9@MU{X*?dcqoIn&OJm~|k#QKH!*3$~(wVuf(Pv5z*(dao#-CW?u<Xd#{~6E*HdPymT%WA)u4Da@N<@x}6r%nF^?&{75pKCQn%r4~&}ZILuY}59j2K=Co0Rm@0fyWzlPR`MVo`88p!o76SM`mY9?RO_F*Nn7sL+w33A${<bOfM*)eop0o=-8qoL)NyOt4D^+$ve`H8<8XzLp7JiI=mPy)QvdKeM4RsZ&$R{BWp^lI7GsY1fR)gT{$v!x?`KC}3fcAZMw67SkHgq8NqrfT;4)unXr4f_&i-HPt_}vRd>;WT<yZT(e@)q7Y0|HQ(!?NUkU^v&=lVd%kyd8Z}`7{qZp6A^hL+*2{8_7+S~N+^ZFGJuEz-U8DU$ku!q9qmP#`6x#P4I<-Qfo~ycLv9Z$Lr4@Reg}Gg44~jTd=$8VW`4h*o3i;}Fai+&)UsP6zFNcqjkJ<0X@;14iJ6~y9@+)<cyj7Wmspj-jg;sC4$<fe6n*HkT+gwk0zbXv&!Et5az8Euxk72X_zl#y6=1Q=IX9G3E4V7h8Ro7*MTcWZ@CVXo=7pmXg2iGsTG`z2SKuV@OVGx-8YWz>*`qE`a$*qKgH=N7pxFRAtiwKGF(0MQ!e`<Q?O!7_=GtaMi<NqQ{-N80?Q^)udA@8vZc29j(yP%O?!GrK?+Z-cqKhSh1IE}}=%V<w)E#Q*yspwNA;zJ~)%OT-~xbV5#iP9dDORnS7W<n9^Q-8~i5M^9SWTR?_i_&E${<-k>z=N-U&Q7BC|Cf+zR3CC@FEdFh+w8&V`91fsXCVsgl{2|oAbl~(d4ROgxTJcH+!KT35|bR!Pein3lqb+TG}W&i$BP^!iVZ-BtpA=+5P={ejT3g5yPddsZ6s`5r##$cpFgLKjhQyD16u~AdR8q`ggM4ujV0gn`s*xot{98ZtG19D2hY+MMSblcx+A2#S+ayJmQYQ-<5!4AQ3q+&=BET^IEs$S9hEfQDl?mVh?*s1@qm1&@M3cdC;#{#+qG15f&yENsmHH`;`s790Jq%Mdd^6A>*7@-?AX>N1xW`ZcWgmfvqZ>U)1#y0n{jH#upg<fHQxabnjtGExsd7(wHf0}e>J<RvDw!x=*`Ok2M(2NRO&O0oT0ypuec%MqB!i-sTl3j5Wg^p#$c|92HW(ecck)q5u;}RTtZve#{2LGx&`=;2|UU&&LpEGtIkqhuklofJO&%@>3jDLjpvgxk8f&fkPKi58F27zJSMR(S!<@HDsis7!bXJlwLZ2cA#Lq#qL4BRLOr)mLuK$>4D_h6FyP8FaL@mxib73XfmJ%`NP@n@WAflJ*u>8Fjg!&a{W%fgKz!(ZdT->0ttq>c%O@tC@5I;5;kCbe^csTsL+#C*vk2!rt|1$yKF7tF1CZ)XKyRc`aDM??d)Hnv_Fam7ddMJDOMewpahTy7()(Frh<Ncp2@nzy7|BxLjAN^i5KM@4Js!Mrz&P$z%%)gXoKdyDdK3c?lhg4eaSwK@&+!X=?-m_cOAbqBe9REEli~;g;ux_Xzg_5voq&YFg@r)g`B{ee0b)~`volh#CRA9z6l|+UT)Ao4Y0d)5G0G$j(d<bKX$;zL&925o*cPC58B5OP&u$9OMk(5!TS2}nvYULzKHkSNOq=uAZ;fFwxR>Dka|3qa_M!Kq7NAl`$enkY))ZlO)GP$g^Zzdh33jbGruK}bLS4wdb+5fWl=v|IyN1#&!@v%V!kQF^*(P>s;5h?bm-~I{l3;TlTGPxNtQ;&nd^;X2K(huZ-rLh{H3+a)Xbtqvgb;URssm$e>7Pu4<}UHT3BN}D_84oX(x%swoGCwtNq$ArXY#W<y)bU_+aCBXJLa89IO0tlCyGneZ~xz(fM`sc-x1O@EAg-kNC$4z+v}{dJ3kwGtO?ec>H-R14NWHI{0WH5h%F6lk<a_WS3_G%EcWoe-)$@#`rHnwlv<AX6n>e}hQ+|7jg369o~1$kDYOUH5+}`=Il%C8v{<i(Has-wbEDBnj-Kk~=;!pw1pX`{0oun@II9g4<RR{pj(>5RGcY_HGhUN(R4>t9oz3Rot_1h9-DVN~?1T%ZQaGYzhz>(lF3b#~3b6syV1g7X_@50mCxI|?%Q9RUr|EjK0rNrNSCkMO`F&{8oU86`N@j4$R#1SnmV=o}06n?;*Trx*&gubVRdPEgAJE69^AzPOTn^K;x=&9bs1o2tkziL}dZd9)uqhZTRxi9jaQasCQcig_QEB~4>fY%OhjCcAWF!LD(-MnqDjtgm&svd+>>L|iAhAB#N1`~&)53NQC65fdhbMY?#8uP+g+TPcR49BdELKObJ0|Ld&RXJFhOQ7@ry6)oQA_CY!i|cL-1m(joA`b*5x_7G+$P|ew$YL)OwjxHdHdD@c~goe6_Ox+?#1Vf=tsM~05gI2jjBk>H+L6G7UlwWeNor_WlF=m7SZ?B+?1XhBr3?h6=;Ev<3!MW=>SaAZ=`dz0(8?SCsV|lvHsiA@j7q4tX{NCBcO!;PR58B8kVp{UWcKS%yoF1hqt~-)<e8jRHzY941cD{x`T2?EYJ0rK{N{RZCEAsgIm07l~1qy@2YT#VTDUjN~xu0h(hVOmWXO%VN9C)LKBo!`de0k$*L}5x8jyDlz4&EzU0B6ZX?DH$E{+AXLHa2geoUXmey*wE<Fr6j$76gh^l#2bs~$7!U*A~WPE{%4Ggv{g-5=qK@k|pwj-Z;bipAFp9DTwh!VIOujQ(zvw5IB+(YTs#D<SeLJ1~3yEie;!Zk`PXdy^g?JOqa-SIb}nnFd@xvW_jopDfQ;)<2Ca)AW=w*Zra>C~|swCkKmN9NT-1tL>O8B%smvriyvs9~~ir}|MkC~N%QP*M_xGKW74580&@OJRsKfQ?~8yO4E{jiJsjWRWy3E<+iZ5bu=|B3=o#7dt;)zb49d#@GrNJ`!r>!=~yEmtz&f8CQE>qx?xKZxEw9W20D8fNW8m1i+qPd`+2;uj!6ouLu|?<lQ+<Np&U#`o3x)Aw5fI75K%9y_!69byfX|k>@R=fmcL2aKr8VWH57HVEG6+%w}J3+$+|jb&emjxzo=a=2JC>So-sCG`+=2l-a{%!J$xY3+HC(Ua0BYYi6IldqdM2l(&ui?x8o@#;~xvBGA*&#15-6qp-%ctehh5t2<h#?!k*ntkDf|p{L028EMU^w6j}f;dI47%D|G3Cvt@;T5J-#sLChBATbNF15Nhg;#$e*pmroCIwn-5f`!eqG)tF$@&I2`I3T?(S?Kc4X6&<;q2KU7%kc~4?{mbSi6_U?`rvoY(1y5GL^d<2Q<^O&0z%T5j(`)DSF=c2ux)dXnb~f+s)2hyO!mFz$5eX{Ux>CNbv&^%!9MY+F%a>%?@ND2nJMaFD)uqm2lE_EMg9P8X$h+7(+LlVYa;>imAVeE96iZaF-wPbUw(McW#}|_{Kwhb6`{5{+Kn8@E-`qj(2ZtA5220y=FZW3F#_zK#y2<UoEWN~>d~MHfd`rtZu)i!WgXGUp1YG&4kM=3mgK^;{C<*d_n3TK5sE>@!{<8>o|Y8*yWAW8Qz?Me_@ftWbvaE~Go=VEH%R49_PTHO$U6H!MTxOgfSC&B6@Wd$-S6}>)Y^YyeCgL*_k*7pk;m`L*Hr8eIVk=93qY0g%t0Vyx86vf$$oDNa2*ZuP!VzWz9gBg4fRMGbmYHhbJr{ksPev@>UDR&THuvJ{n`bLu)2il!uT4Fr1zRrJ{$Y_M1~;9u83mlbPsYoK?IKYv@p9I7ZyZ)x-@z8Kw0{82YZ8H<iqxi<_yOwiijA3-7SQZLS-C-BBz1MPMm(3ZfXeO_7^Q0U!bptmlmK7RQImc1vl3mtQoxnKp{HWcG|8(f9)y=ic@y7KyKg|MTD0B_SwPxdy(``pu(QPc|4_ZeBS<9D1>VE{gqnoM1eC3Ondoadh^xQ8N;-<1IJ^SQUr>J>6%Txl3HtHd}sCGR12MRE?{~%P<5bEv%KRcn$c<yBI+TbuZmt~nyr;CczuB)a5&?Xq5!~pdiWO(KdGq*_!{>cL<%e=oxi$^AZ$RM2h0s~lGy{#hIx{YR06J42;p)=txDfxN?m$P|NMtdG!Oubw|=7}PS@JfZ+<wd6|ZAEcFej>J@d%^53WO1h=QaKX<882^1e#HR#su#Km{k)UB%`v;b<lNqc)4+&_09r<%Dk$UFBoYW{m4R1HK=>@pFgO*&Wukry!(xA9hoCwmTbfX0*XkJ|QPg(z@Z&R&|sgA^d(JVP-U8u-L}7Q{-E#;Edk*np7LZ32j6oM(Q}y_AR;IW#Yvzbi(nOXpA5X7=SJ|$nij!@wLR`iS6_a>K#-$pWfnF*Pu{Od~0Eo$tfv}JG?-N{%600DYTH*ZG@A~494TzNq>53k3V32z(wBvKTjP*s2a9&2UNEu<oxsGhT(d~g@GO8r4j-8;3JcO)5g8kjyp{$E2fE{Vg=_A%f#ds55y2n<Vc!|cBEUy_+a$c@@w1%(V2JRr@BPYQP#YFh|*Vqr^(-_u&j(hi*5rG_QY8mppT9?Mk=l@*#&JOeaM5ah3XSNwbw<C7u0hQ=vZ-v$il_zHo2p@4ohG<kr$4=dSXE?eLHxjaqSq!f+8Jn{5Zt3_6axpLMpQGeB1Ej=4VyY4<E;#BoAUm3OZKxtHF@F!ak}IRgG^GgfaiF0%?worz0QYN-^S@qsZSEA}k#BPT<N<a-pZZM@b~gXf!zaa>sr+Dy+D&R9-m}G7yD@PLj^F^xS}~F0WHcs>T$X9g(b{bW0m@{ZMu%N-ScxQh2EdQW15KW{eS=V){P4WwhP06A(W$UD*pEq6o7I6g{zI6}_EJc|Fsd=u@9(e7%|$y6l$`zn090=b8BzMg>@_%n>8zyn5mX7JFSM3@S`v*_f7<eWX>q;XkN9@T0<(FeqdY7*zY;x#gVxpQ&-6rP~L5T`@%m_X2C2tJj^U&o(N8S+BOo^n0N|pUetb0775y2$a(c@J!@VkYupG?w8%KC_UZS*k`F?_~5;I4|&`Nn|1_G%?a<cnV^G5!;@;vtl1ZU@JtY{QM)>6dQc`kM(MkuTKDV)PmpEQFL|*-KkUGzv&cszh?7bGVh}QT`OKsj;wY%ZB(kJ#lNH%kB6M7#u-0Rrhj=V=U6W)V!7?AmLE9Rz%#v6(;<k(5BBlRsJeEX?v<(}43bkT9+F`;}i<7BUttn-S>S${vZBUt%0cD{O1{RoMd{`-yeU7vizq9pgz}D^mTGs92J>AyrPHh)vHm&bos3CR(@;sF{;(GA{57a6pBYVi`fc?FR{f^uW+{?Y2JVLRO=kgPlWN(7ts%hF^)vJ_T+Ao{|!Xyxj&z?SI940Majc>(qhZ4)dc?F)v%Rhxx>&fx{)l1(&u)cqc=z^r&W%=bs{)mWZj#duC00p^spL`)H_=sRQyXf#_4bAcSX2LxXAo&^#zcL)3=7WQ42dl${&rOoYE$tP!BC)AZ_n`fwK8zZq0%jJ2S>e5p^3+p8Fiz-Xil{wFXpYqf0;AD?;J?VZh4`;<`U2ggZH!JyTN715;$V5Rl|^I%`it&s$U-NQ5Hl&%HWdmdil93bxEP8dYJ!b8PHg@Pm%61?KgT@{ueDuWD{|Shd;et0AI5nuu;jGhGyzz{=YA>2i+)i!nDP3x&1IY$)ko`4$mLh4G|tt%Amd+j56ZE?^#tV75B(z%a<u5F=d+BIi|8x58$-3&barf!*MND+R)dr$R+e>Sq()wy%|>)9UVCc>M0y58uOf&m4AtHAOFapf`4S;ql4VOr=%j!|zhi_Xt^Oj!_~4H#z?XR8a3CotK-<b#`F&kW(a5{{kqk`Yj!~JD>Df=Kp)ME{%<QftJre~r6GC*pu4CJLyoGu8rS+H#l7VA=NK2K6?(f5JGCt&-RQyC%8t4NC(iaI5YgraXpt8ib_)Nn40BV5yK7veD?$kq1#OdQ8IR2XRx{e+r(*n@j$1JxuQ1ijMkG9h!c6<RacZUY4RnDnutzsuY4gQf@srZ;GUgI(>>@&P29^M`}2jU|LK3%p&JbBH$wL`ATeIO7a^BCruS;`pH1cUOfZy6ioWl*BraTcPXLvnZp+f3>~sP77l!5X2UFiSGbwn}hwQ6)cO!Q)?fOll_rO5DW1A_f0X{HMi&G0=mcs9F)xK%@+rps*ERbIB09c^lE%j1wD$$@Vynz<X6~&&kJWux}nyUQi#WdHlwrq*yB=cgE2)I)I~~^J#owi><AIR8;ayQ8UW0X9eVV)|Wxoq&?L0hUYK$JQYknX#5QSsuE9vj#|U{iME)OmN=}>WJ>UA?<VnN*-U%#<%P49XKKuI{glOlfcyFvQGZ#1&g_!%MTrX?)g;zrA;qv$2!_dOuAm9Al!yzm(&iNzG9Ot5zf|jvaq&shnFPxdIOB1yS6-P_vVu3MK+&YFq~*AHQ1|5L{5|=2etP9r?DLo%HA1R3n@HO*+|d}8j#oDxcwRaw_R<NBnsmJyC05AsVdq9xVGf%GDy>HIeOVm6>BJlm`zY+;o3sk<z)gq*CM^p_fy2$p7)cSS4J<Ki%1oCpDIp1^qmob^Z!0W;7vn?$YpEzO?dUJ}wq@EC$Pb|e4)6Y(7MHNxF?z?nb!W<)IIFz=j77%>l9B0#O$tloXL*0{mQIE&;@D9BMX#CHr_pRoP03|aQ}Ctg>;)t$gbW7FwMa3OQ1&Xx<SE}1xqZ?u`9Ngk<Wb&4vA&ik&DINmfQ(7j6w-?XP<jzO9)VV&z9?YMw(Jj%=RJ4=Xdn$rwf?CNK_iZX@KIIj(~7FX1C)l$xJnsxlEafrd4y%OKw=a~at|S|?!IF#0Qopzr5#%t9xOvLb}epKMLJ;1<gFNXu=@4AhLef_%pxLgjSW82+FvM2#FPwp$Y|N>&fsd;nODHZ5K~Gd&m@&@%_IiN2^c|yX4WMAfweNzR#s2p*W$kMgg&vs=w8F`XXfGUrf|@HNcU5sS>3j0`DJTla>k=w<g_K31&S<I?O~NlLrz_k7Z;N@*B|&HO9SV^)9Gpv`mT=fJf_X>A<q?rY=Qf;ZS&;axDj$ad90<q`jI)dU5xBPA1X+T!RWe=KvNqi`_}qR^{a$Rd8CwE;h|zVI@R}9Kw~;ZASCl}Cz^RRnY+6fzB@6C-KR9T08$;rAqW9N+2LC-wxy2`RyLUINb`ClyZeW8z)k^>Ux?><y?ilrioMAvdjb29DXh(~w!Zwrq`iHPEDs9FU<)R#bN-2Z_vmM$|0x<vUt8;mfSz!50X}FEE?{_U!zJn2S-#}$=MCQ68+%2|W;W3Udy(s88{^5|2-SKJI(d$flftjlo=F2J3i@@!m!&WbgOxb!r<Xd0Q98~+)Y}STOZ5e&j635fff=RLrRSS-D;%IP!nG-os&W@HBsqKqP=0g^{2Uy+JSyr0RTsrPY^qh={U=h&$hy%e+W;pguUO^|h1wY$(+8RkSv$$K&P~fncv38e+rJ3lbRkK~4gpfU4iRx#=i9u7D@Z@5I}SU()Eb|I@(Qx_n({J+Ocxu=sw^k#6B15YKO~U~WNkK1sUZu*MQIup1H!YwzFd-wW~r#}+M1>}DjF1Z)u3M4WCZJlg!uf=nU@Z~nFxF{0)+yRrdO&*Ax`5o_)HJ?el9p7$ts}Jg>J_`yk<UvXXFx1a}CTxQtk*$e^^B5?tGzEK?5>1gLiA_%3K*h`>L4r?xBkST^BuO{gV)+m!eqIRr^C`)%>xRR)+QIKW2BS8v%VHKSfmJ1%nm37LBpSG{+b6o4-IoK3@XUVY~uf`=^7&7r>7$0^YL9x9K03Wctvfv~&E`L{3FPpgf)(+8D+bo-DXDiNz3GHG3a@8D;b=>u4bd(RGeXVew2UhFhnJ3@s4@hoKCZF%UT<t6G@I^|msC%Wp*MI!HEnNnaSOd*ySh;15J6?xRJ=X|P01t19}xH;)#Y7eU!awe_({G4Kq)wG$BWj-H&cPE)K?tE-LyD(VdoRfFe?BZCRpOkc_T=9?E%zgizf){80IGp?~;NJSXv<YFSW&5`Mc!vi{URLGO1OCrQh>0fv0fSWZ@ay!{!So@GN;wIMkvBXkT8gv%HkSfEm;W>x(7y+_LpiMUksRmQlPA7U#q@U-VZOx!-&bsj(Fx9)LrC6?1yKO`>L-v)HZ?t*i!xEJ0Fg(J-D|8AhD6|BJ+$!iHa-#3nofII~F}JP-Bffz3`AAa~@^5}fgVsHTjZ05wbCvA_1O&LIiIa(2nL3MX(NR6-^g#id$m9pw+Z8j3*8`^`%N$Z}pNSXcu=c@f40kbh`~PGrLtC3&!NW>oM`=uVc-G9)=>H$dvNT*kLILNS;XVQ9F`*xE#r&vPc6N3=0!6U#=>(8By%nxVz%bWZVLW!8ya&bIJ3AZ`)1G_zr2T1d!e}tSa2hZkqG=6;@jb-Xf`C8LR9(L#9)SCc<mPn!*^bZNUzHl7c``0VndNvXKL4G#5q+0_^v<$ROnv5YY+$Hci|t`&0Rs<#BknU8>^Q=OmaY<O&Xfp5V;b9eW#oVo#+YbI^IVL4ooL`eecO^L6}r|ID8+EPe!R<G5}8w*3K2r9SPt&VoOTqt8Tk5=AKLS7nlm_BjyFR*N4EGnzv+y$^*v1uT{LeoGBCzXjc6K*Sq_=8=5I(A?O8*gwIpP4Cj?I{!C#BiCUOhV*-6>U5B0Ftzg0Ae>fyquXP`dyK(VDma_RvALiH(kE~LiCJZ@VryIU%5ZcS<f5#<l!I9n=yOB5Mtn8{APk@T?ME0M3lCO{C2D%*#zv5p;{jOTtl<a?$Lrd(c{EXIQYwP9hu#1G>(xe-fC`9e!(PIJRzCZfIGZ&1Ca^d}}{r3+^!*aVAW#Xs%Y5Na%(0@)0Qni2Y<lljt$a#lALeJCy~$i;u@D{I6<rTK-s)Ao5Vyo?SsJ??Fs_Hv={WqR05|E}(}K~-6f<OL}3A3fD)k5E{Zq_n{0l2EGauMcn)-H&A8$R`va0Um2cu~_(Hg1Nbj`9V^E_hTLzKrm;|T^qm)Q5aIEj7dKK88K`M|HiZxB1RPqmvjd1|AxkkDK%5<OhMSUZxV)r=y(iY**U4eRJx1&FB;Sls!IZB!s?n0z8iAF!g;8u^W9vlQ6Wy>PcopojF;KD)CebF=Up~zN6NMbt=3@jMLcZ-CZBj0hAC^G05$uJ(x2>%>4>|K%;ty%FN|sxEY;O&8}_BGtl6yDW|WoO=~7YpR6P`GzdaIN!yc2$YVqxkkzOYpbarzH)#f~NV!v|;C>`bkswq`3PD~|FG1PO%eRMwdb59#8BC1K+9zS(86<tJ6Sdl*-lFf839LkPQFYUr{L%dYTPHA_gt|=S?qI%p$lDiev0`XE?piO%cfWT+Nb^tHT;n#Ss!2z~|`>;sPOw`PMjfOX+)!WI;gGKPVsZt;uK10f>$4oGlFN7&e7GtqDjJ(&9uVyu(@3I<}tw#yhx{4AOt6TgiLSiQbOBQUBEX-<b*h43U4vc}Kn{#O|1#7_2Qzo`)Df`*rmC=)cApKQn#@>`SMdbuXO$Kt(kMSuOe@E_o*f=F=j)Rqf6~ZW$0tssid0nCJw)3@ufj(JJTCL0eJQL?4nSkAHA9iG*lb7XDTZ|JYv0)O>V5MEAo{|r$)yGFPz%W|@<w688s0)v+-_o!85e=;I&(EQJg@$EH!zpMq1@Z8Z@*GT~qZ?{(`OR0}V1nf=)JAyymc7}o%DAd%#=ywRD>2Vs##kRlP&b-1%+u{1f<XdGY`sj!k#;Lj<f5+u1=w5M(F-+wAAqg~>wUKonZ89c$NZ1@$w6eMF`3SC7_gR}FP-~e&0dx3mt+0*O)6ngrTw9T-f=OoAUW8Ubsgq-WS_4=4toJSx2Z|eKAmi-*FO+SA`QXYO~&^YiF}8S7zw1M%^b`6&7UeS(0Bl?;AK%wLX*1;GEgF8Wh!sn-|Plw<d*Jgh#6Ssso9KRJvv1`@7>t`eJ2FQDuXSL4IZ)HfkTI{!x4^;%pWKk^!ZiM`DP#HRfYp+-~*|k0|?dH!tPk7LSk|QIcy>m(>2#Y$t@x9@>zWAsV0cri6kj;4T0>f1)6CtQL|U<w~PhjxK9P^X9cn_dZCzFFIBCZv<8={qO2FNekc00vt;R~aRwsJf91C&^(&==M$bz+%p)9RB)M3m{7D0p7&IC>LXzVXJf(1v(7?#C)=i$G-z%HJamm)xR!eqb<;fMU$s4|%sbK0BxKpM!d3&NBu2Q^#VeFz|aOVO1R3k^K-MUnRGGvHZ@}d*5hu^lk>5Cx3(YMOZ{M*37AyDDZjEw<Xv9KR^UkwHEPKc;S8f5Bu*Gf~99NZUn?DZp`af=fJAfG{i?~z_18(0k-VB@9=rZpzwuK*v4Z~;h$VTn37ql9h89xYDWP1#+7mawnr!$<<9I!S}4KR_3%vmf;84^oJ1F$x;VVk)T$bjLkM+^d<x#jxO#k70}$5;>p}iPZ2ofW+tpW!$65AN#)Uaa$d>=BShWuSVH~tCg!&uHvn03eoxrxSE{-?Np?=O#|s)a^S}<@V`y)$=k?%hj2dkf*jJF0$n5EjpUAY&cE+B$7m1FW>qE@7K22!w_ktb<jenvFQlr&kd7B!j*SqFBqPb{9cvbJeUA(cwywGlI`Ze=h1*Sw^uFWP8$PE^ykm-C%Yd_Es#@d?L|<Y%#ICuSU-R)!>i>`)=&wX@B%;-CBP{}~#~#8s#V0xQ%e(1xch_oXcrnVa;Ik#8qWn}C^6Suv{e>8jYzehu<s!ox+hWs5O9P1s)!uP<--P9z0u!CljTTt0L&zc6h3sgcmHicT+nu_!7AumNBV-He3J=|(<+L$h-AW)mSl$h{LAO#l!c#Aa;g<VakfCSDG|#dA`UidbGe5&221j<m^>%}dIp4Y9yE}-TnCQx;moBCx)Qngp3W?x`PxK*?Pq!-KR!Ow;myN5Fpv#HKl{lfM*h>D&TeiiL>vtoI2QzR?av{&HAc~qLQ~qL{NPbR7p<$ORfL^`#2D=q{ECNy(m!Mth<f_Nz-)($Wcpun*euD(Q?i&#hC9v2#=BHn)(o@rNFkln|l>ba^(77pq+7Jq+iSD>Ys2unQjr=5wI~!;U?w*4O^sPV~M=_S9hkf=Y?x+R-B}ZvMl1MJh)7$}VJBn&NiHD>8xZI(_nHuPs(lTetIr-Z<>Py1in3H@wK{k*v<3j=%20-3w_swK4#TpoQilg=vCGp&AL+hD>GgXlA@Brs+l!9P!xc+?*?7gzvGH2P<u#pD){!Ya~^Z&g#r19(9S3UrkV6kWTrh*6_?sHH$#o~>A-M^5O!~Y_25BJdVTqv1f_Ll`QFG_n!DN<R7dJhmXE#*LP!=gSik+)G@0ESK+v?@b^p)RL7CzypxH1jc5$M)ES&?X(#T=KC5d&`HxD@3Rj>Qe!4Hfnw2Nf=`E5s)r-_51A_Jz<gPm*8uEA&tc+wsw0^0B_HwP7gWL#Oks?nB?<X5H%&uM9OM^PW;<ccrCys4$XSXP*Un@e~|*z@HzoUpWv>$UN<kWup-5qk)h&9oMH*3Ww-x+R!26W$N1_VrDVje<BptKTk4Us(01YNmfocw#sa<!!_N$r1}~4v(Ss|@P|xyWqX!rnM*4^IrhTDvyev5i8+gKx_qCA|o>W2tZF=vchIx(E89=Tq@rr!QA<SB%C#nf7FZ3%4WJz!~E`u+YO0N=55g7C=+i$pI_4_<F2LAYy;JamWoWbv-tZ{7(4DKxOaxEB=n20>lW+96Cs&bE9NOLfS69Te?Mol2nbGG_3)<zo8mqXCTE`oN9H<=Wz>?VQcNZ8GK#iy}5y&FAK+uT==XPsI}BVA6C{k=;u6j@l`*aO<E?47MZ`W@QP3G%=!=-?;h1x3OJNIRG(Yjy%wFx3}vX}Sw6cv~`RmY6L?C|UWlixa#kJ}+i0Odhgi3^-^Qhh${mTgN9IVes#U7lX|o24nVZ>q$nd2ocJx>cb<<Y-E7Bu3{HruDy+(TqFJ{3nin9bqZbH4Aqnh2Vp6<a4t~;#{!X{VRd21=NZ-zMP(RHU=u&eo3#E5Rsm5u;T@;sG$47l@UsXM6-PC@2MJ1(A;OBie3LKnHd25X6y^f7!UD_KF)zv@-zvj^#i0#%C)gG6$+AhM41>6eSJlK~!i&=?OZ*qS0gTDaovQ90CgEAI6alOjS&Vh<FwH*n0M#5&*8l(#uSZC-6<JZsGVv?wbmVi0<r4#0{l4WaQA*wF*E-f~A~g%dVn_1DHo8|}e6R^gqgg3?OLmnC%NoH;Ey@-~$mkT7RHpO=7=l|6DwH8UIi6@f8&<I=$zZ~Oi&iKG3^!s5*@Un8t!;C-Qc-2GE?Bv-QpR7Gjy6o#J!M~j{?{}|Z3sz&X!OgOWg`ve5xd2zu*j4smX}<9#C+s*%Wq%Mv_69N0ZQW7$^KN8DS`9EQq_$JpX~d#Cn5x{^!PzBw{07^8iu|68E+sBy)eYCSknwVqE-DOT<OKG_SmYfNR2!nf}Ja-ak{u8@QyKcei*iy@~15%BPhSnyZ|eL14K?T0`JKr9uGFR%#KVOTg`PN;@C9s_HkE{__yrVzp}F*yAp(Doc3Ow(@gnY)89|c6Z%@TJ4Lxny3h-83}7R%-GzJ*UdGa3t-`Oh1R)o3ZxDoR2xkZ}Wuq~)2T~MU0zg+KwNCV^Ea?_d`P?r^vX!;EY;`Mv*f$JQB(mV{p!IyezbwAs_@e}C69h7ijFdjz%#di14QwB<;M1h`Mn!@tlUtah@czg-*Y!D*8sJKdlHBs^=MX*P*@kDecMzeQX26r;-K2Y}0V2WPC{FT1*zF-p_hg1CBh-Fs6|?ZU>72lVVyw)@0)B-(>)$v5HG>`0T7(hZ`uYE%#3wVtni3Zjg|u*+1_!2DzL(HM2wR|e4Spm=89g)?txFUO+J990U}1EwL!7!j6qvHaFVPLd8}uLf>pE0Gp2ur$(Bms}Vg&aV-mB}bK(MB#Lf00?MX28M2fQmz%Lm6iF!7sjP;h^PYZ?VV@w27+d?}qra;0Uqhd?V;G^4j-OlDJonxz*>lgTb0?&|y*etRPx#0=|llVz~$RHhUN-^DH`5D}}xbeZ~FvgbYl0GPPs$9or>b`fK|;<O`l(5MOJm*gt&mANjK<wsgEe@G{an@P|;KajGttJhX<7d_j#H{TYE0oioKL<`6YSqX&2N<n9FYFt`%Ca6j=wZtPIk6j1%XW%1rgnGw*+}<v}Afnv{=g~<@9h+G1;@K?${s|;ZA%rTyv$E3g8NrMjSMt=-uetRm2JTWPjIoqwZ`e0Rvv(4`+Jy$l^<9$}dOu>zl-21)+1CQjt)^AbV5a#A$>`Y+sTin7?d@D}%UbVMCJa)YcRog0m1rkC+NjWT#@Vj^f7BqXmqy7-AA`Niu~6E)&Vzeh6O5z(SyY?Md>X%1wwZv8EwloAf`Dnm!;1Ua>UFx`2!@mkf|~nY1#m{-nt3KpTTFFYJ?NoAP2t)PvbywxQJKV|^_F@ze`nPbFBDc9XAcrcHy?{rtr%&XNj5HLES-+-yZ0eQ@;D0Vz>bZPpTI}{q>kEW7})}ZJnJOss!6~5hziIW)Z18SvgjMl6ga6a#$BaLFo42OGpQ1uGfAfdk6&y+m+p#&u!N8e<qi29a58Ai;(K7YMhLU<!!!PVeS%B!=cDVOvcs9+zO8H2^&a`F1h;3KKw-xclG(2@tH>6a*N;XdeI$ss&s$aNr7|RUvXU4xj+xI*D`P2X0j5ebY=-t-#R^RjkqGUg<l&5x_U!aj+vGs-tiWAmouMu|Y?MkPOVo~R$?X)ENTEd~pmv1m!Bz!h`1D5MF`Pbh&HZ#@ezVdj6r?TX3}4%TcqVr}vBVGWAd?8&Y7ls4RrNv9D|f&hc&^m7dao>6K6Y?_v<y0`i&*;wmC`9nk}N9-RVmw@A}5b}1Vl9oG7=)W`7(~lJFu!Ht}egb3D4|*5WM=13f;McpxFC2b{!JT7TUpWWRW%-Tae_+4qv5)_ANv?7YYyEV7u6tf*9g)5@W}tS0_51QKaNZa)})@eqb&!;kAe;g0{h+bIe+fZT%bs3_#3`Veo*Vyn_nApv{vIqelm-5CPFxuyZ9-8)rL!x)~Op7;*%I*`9HJBNYBm^hWgR?6Rr|9cj1VDxheH9w0*Tw)BG=*kSMpS<n1I1rWH8{5OK20gH+UR8^UI8JE-6{s}K4;9Xp-dQD`XDKByAPe1f|Jyg&~>mQ<TlzVXnod`%tEwKJuwTX?A+WP)0K4mnF(ivx|${?|F)^%GW_-0^*co7HZsXSEx!j@JE6OXmT3vBmo79rw6K1HkEjfm{r416T^Bk|P@UaSIv9se3If8&wMBRE?u8#0CjsH~`A*f#TR8Rr0G7nWRZqG6~=2N34Ii=hyyT(N>i0%0gxT{~scz%v%`;}>k@G*uMaB<tO{*)-vM;XabQ@h6I?sWXLZYiKWi7)fKS4vZ{6J4J77_v7?VmD4VGD2?%}vC!Mu1?m5qy&;VPOlX#xr3ADHz$6bLluFGQGjt+lhes%2Fd?Mb7WIP!)z?La?y=n;j#AL9)*;l}AJ*>!?>&o#U2Rw9wbCzjob<0ePs>|WW|YMIXt&+NZs2`^OZ2k(SDxFWboHM~1BS(Z4qf1+WFPXf-q*VtsY||yQC>OX6t~vujUm#iaJDdjzR2hc>)jkHm@jk5Z=N|FmlDYZJ={_E`Yl`4q<|g=PG~9U@sbWZm^w;Lby_@@8L-U0=T_Av`WbT2I6+tsd!&muTv~zm-Ku*CIaAC3^%kQC4c2FgAkP~EiyJypdUlV}sM^Snz(9)=o&E}ma1uzKI_vs=Ff5le-DR5x#~m%ThWtzu-{|&=w_{};Uum32lQf}^ysYo$oDZOs@a_q*DxmAoJef|p6(E4QEr1=uQkGp}+nXOG1h8=W;<GpQr>p7s3b9FyMp&^t;K{5}$^e=H{Hs~vn|CsYw;KeHIEHtRwZ1VUC7Ij`ds89hhm~3|{~y6>s_9R0fv+{doM+D1E`e8vhB@79qArS$`tB3n$mD-GZcGVai5>>ZuHzxwfgi2V4!bm7UY7X(=j+nQklj-mXsz-tM~%G5YFU}a{dEUPg*T8$#7$+v-37u<e6ZwxBF$x=k2FQ6cBpF#@5@E=^nn|I>Gh7iQrl*pLUl{De`za%k5g?FTqsOnZ?Ri^e|0c~0kIP35@nQZ=H3B1C`tt_GKnH0Q4MX@_?)ohVbA^B`8#zC#LXy{3aT%*KgYWTeM>H(mIb(jQgu>kkFO*6;-gxxb+B&DTUzLHvJh^e>WXEHl`@ldLC{cre?lq{<1Yh-NZY3PRoHhy1&PJJwcGTk%r}|ahTX`o#H(AJrK!!C_Ia6-|2wLHZoa2*8p<sCOH(FMZ=k+1Mu=aPqyzm_XYgk-$peMV=J?`9P64ktErZCu^BKY{#tl34N;T3Fo;NS6pAB(+bLxKh0e?YD{#+x1$Nvs`T>&6d@|0+i$%%<*jj0Q!3aihS+zv-!5(NM-N>un1p59O&&56mT$!?cssH(OqZm$E21SAdG8*(2$$r~1d)R3lic{n7Ok}}MDHbN3h<qtjHy=xSgKNWs)S$cRjlJ2VvvkM75Rf(18Zh|0lX+woTB2V0mkZ|SwX|FrRY^MNvXtxCb{G<ESLY{>4Y4gIhYcb?!GSUQ2Z!$!?ZTZ3F?A6~UNxiP!aF!pgEQ>8GD;VHR<&C;OF`z;DT{~OjE>FOdW{j3|>Fi9VnIK0|sw^`-Z#9g{AP7s(-nW`>jb{?=F3kIw$r~~C;-Z>?TXb6y5e$s<coWub%PolvFHXtx!a99e)!rB!sv?!d>ImqBjAPyn5=>|dnEy^Fe`j*topz=^*{#*gAWKHa@<I$5N2Hg822#_0t)8;*H3|>D2Ej(~2#*1Q71P8_+`=Ru1PY-v!DE&tE7oh1h6%IL?P3=W9R?2}x*13{nU4f%>~G|f&%v{6C2_EfREEhlWOgRQ^byb_oZ72DUAZefGDg6}h9rv=biad5IFJc_<U0eg)9D;ql-L>@kx8menekE+HA(X!j#KNGYJP#cV?aGf*@7yFF@^VYivwCfWREEIwsQ^4aFo7AU*Jd4SGDZ+2rcWWVde5&PfPE(ybw>sRXaT&+SZTWI5_n(%m+Zb;W9-B8gd{ODDfQ*(qMV%y-}WT3~s)4v$8!KhVm%*9qds^k=4e!UDtZ9#0&wFj^y<jE4mBmOt<#Gd|pd{i~QtZ>=pSPY|9fK84Uvqi6110;DMoylAxogMl?gs%KAlBxg#|4G(Kn(`ZZ;5c%czTuB#=bCJeQ**Uj0L22)AkEdx3)>P&*2S{4EA0bIk;t4>Qs@qvyd7@lprx}vW&2-_gs%N1KSmqXRJrw$FPW56t9CedSUlzEWGjskb9wL!Xs@X)qXL^p$E?XzL79BI_eg#gk?SJ*jADbQU1k%F@_>EREpUW{k*k%(<LAzt#tWNmdI7X|ywYa3)1!XN43!LgAiBVr*9Q(+nrGOL2o6KIUXnOzhh-Ni(*te-ZdwA7y~qwpdkL1K<%W61NqO1e+%Zm}S~loU*g6~m+WK+q~|EheoaBZi&Rf3r@`VC+QAVT@rMX}%p2I6fpayyDe?!2|3%+>lI9pqlt|VmJmaVYhORA%4=Aj(lVo<(so1mBt|LMu<*A(|Tv>PB0_pvgc*^u!Ak6tKU<}xHoE+SNLQ_4hgK{-iM$b{t~p}fpHKICIDD4_@=@ijnjVN+_u0G;gYG{rlg)D=uA`_Y?i~5K=6=7ASZ<mrhCA@8Hvg~l^0n=#}MI5up)MQon2Na-q0|dfrGv-zAEy}J+PT&L52S33$P&#rze8S8-65|dkOI=xOI52lukDOGXZ7`M~n=63#zKWq_)28;J}w*h~K|Qi|KmqVQL6~4S;2gd41hrh_y4X#C2CyEZKNIBZv+)u;=Kg;j0G(-Au&6I2<fv41Zi@tec_pwt!?}AIvKq9GoRD(fYozSGTNzhrh)s@K&b~NP`Kvs2M>dhF~Ri$h9b(e@`2YY0iS-bEiO}(Lz!InF-46G^$U;=+GRZPij_l(^E(m6#EKn86?mIBUuwviwTt>$dG0bq|CeoC-X~QVEZD`9~#z&XoaT`KLCcAVC)Trp@-O-76HlL`9Ii`>c=}Aj{_3+u#<xl2ta+`K$;l(8Jf;6<TunP;~V{fnig(77P+?tZ&`hnCBvn;5)ZaomWP`c7(&yg$Iy-sR{_i8S%=gJ_ZE4^-hIL?RHf8sz&Q!zxRl=7F>OV0MowL3b~^c@w6E*uX5k_F#CvbRUfa+?Zw%O&aLPS$Dg#i!pMqenW_>`Q1GLU_0GN>D!;eE)P4HH<G^Z#$`v2eqU{8))aOCTC^j4~7f~D~{w;=-e(xqM3iteg+b~4LqaXG_4n~f>M=bKHtleP>kIWlB~GG&^A{kZXjDqtv`mW*1!1dx3wA;qG}QJ5#FmMtZ#W#siyc!!5$o+QqN>T1EDdsZlL;ZmaDYFJek8VMOo7~?Nj!W?nGb#C|STShfg=#hCuXchT@nZ)DFpoO|=%n5pT2uQ!Kt4XxP^6Z%h5mP{I5+j{b4qK5z_@O1j``Ni%AC#THNf?3t?FWWM@l_;uH212<)k@vhISC8wsT#KXH6h!#*Hwi-rCUdLgJ>lrFM5bARg}qFb<+b@<U|0Gzp8@ZkPrjzc~jU|WgR|Jn~pYsN!0CadSfNwc$uvFr+~W4CTW<pnd4_qL{8cg_!w)Hnb3O-D&H8UhWy%6q*GaYbISzN0Oq$M<D!$8<t~T*41LApv6eJTt2d1KsEaf63N5s71kjs1^irf8Qcc7pPLviFaqx&oSqJ%N|EJ4sD)A*lkrjG!|JvTDjv*5$4<4M+&9v<P%hdbT8Gyq`Vl5Ku-a5*zJFrD<Igji|-s+*x+(!0iC%_4=QavCI8+Li?d@x`j71Da+D0y@UVLkMpsd&E$@uFD-%W+&Ct!^a!icH|UQzN;m2G3IiXZ?a9mVrCR>A%TT%7w@<c#wXim1Rw^b}eo`R61M|d&|`a61B1FrwODBdGMwpYwlmcReO5gQn@F3U-?iBTgGfogd}xcv2_0NLbr?(<E*e|0?Ra}sQ3@}Cd;x8S60nl1GPgku)@8tjy2sT9*>!s6jDmSYtyG1q70xka8l6k$>2X4x}feeY9DyJVE|J5%5H(w;jr!JAaB%Tc~MZ<fnjITbqzj=$>d*K{2`Lty96K!7QBSf4GVsHP@LcrAOY;~GV#`ykMvI`<Ym<So`PiN{_w~HNQ=zD!7MN=<GbDcM!TH=m)k4yyv<6?C?6;TOrzuz69MFHZVH*4#IZn?LX8?cR=4;#Es$Vc4gNBBw2N+FHrtPR;J~5h!cb}vY0G?9+Y>-;7#3&AL1Ndu(?pv3&67Ln;rK>?;2k@H&G+hx<x-yq7DhBseVr;)Le;yv;03cd8U{Pm7<gC%`F%zsV{jx1<e2o|l76JP5g62AG**uJnS52YDug#c-Ps+RM<A6Njcdh-#**5i)$Kud;Q>%*^oyqYLJ8!bjdD$b7_}n}b)fCa86?Db4S1^U$NwSY-~p%LH?1y~oQGkliZm~G@}-MSM{FUn;ILg`6QqCkGx33X3O38y$Gyn1S}wDdFFAA?nRcGWMrPGCB8+HNzNsWiNWKX=9>IwOvp-XY_bTnBXt6&SY$zra7%<<^yl-)f%wyN;8T9VK;HJL>aES#Fmvoh3XgHfx?*a0h;Fis?=l?I(C=BHWqYyG*b&GIqc#On<n+bQ)#)mi&&1abx3ejdHApW0Dsi+m{_7S>IvOp(d0yp8Jt1e^--ssea#F4<f57%ubuoIPEcoX9ahnns_5g9|Rjm33bDhgpZ{<1uBx*+tDbYKLBHmM3+;Q+Qcv@{TR+5jK{yq@Q(u$IehRh}9*F>S#+#c%8UvU_Nk?(Tg#fmU{R_X#CQYK)MC0000200Er<rU0h^`eWPDErXl)R>zjse|kHYo$|R%B7#Ld{8C#@W-&{({62~Er1q_?_S%i3v*3Qz<CL?7aHpkR)YE2{WMNA%65CtTALW1c>)5lc^Hv#m&F;_X!Y_^jP&~K0&*|Xt+2;ITugJycBCfVSRuQ+dx$nL-K(;zK3R^u^%>U-q>(kK40&%XokF8kV?Z2{45zno~u>ZaS7?v>n1sQ)A#!@}0rPOhKiOt-=#L&oW$5<?uWQ87L@p`#CiAc$2h?&%RbW3tq%=O~-3FjUj`<1P-)%-@>U$JFF@LIR07T#d-{Vx4$XXg6dw`0@-LN;QvwfHRsT~m79hubAxq0K5u2i3CpF_TPkT<PW(P}{b;;K6~z&gWv~rv0eCGg5j3P9zBkuM}aBV4z^2Mc+2A){qb@E6vlR*wUXdzOAmWiVBgH8j#3ndl~Kev^%->^lbjoZPFf1hbLQ{IioMk=9Bc7cK`RnJw`mxwF^85Ch6vizpD73JLpz!QYaE4VHyk;Mi<~#S)7toDS@6-ApTbn)U6ux)bb}=1*F}{tL61tot0k86NsGO3<`vD6{qx-Q|W~&55sHawjVorkh%Pjh!Mb5H3FQsO3!|B$}n!5Nhc2uJ_IB70T{teCqg=}W*kSF^cq>DvBbFN$Y?&Ge|~mNdJw)@({@(4iv26(E=4~>Qu7+^FV!4qk8CtkZL-lq+11u`zm!(lpd675(@U{Qe<#$%O4nIJnQ*oAWL4LccSu+mp+$;jdrhyxD2hv8iYp^kYsOfoN)_d115cfz6#I05uu^uOsH%P$h4txEQ5#(PSbg7j(%A%Nu#XQf<ABcnrTQuS*7OzSRhsHQ{l{Qkx+XV20g0-p#JIX8wV(mhKmZ^bk4OXZXfP0q<{%ns{gi=-lZz4M6hR>t>_C!YAq9v7MSvy%0t5gn08zSyMu=x+E!Ihw{wDzPNeM{Iz%hN)=fsL`hu9*b-jcIdW9!^;g!N-s+?R|ivGH5BONn1*W7J>9@zrp#vaH;>d6I%GLy`u*KO#x?V*G2SOu&Vx+X4UTj~oI0aB8(t0Q0A83y>(=nxYwP={0g0f6elRXp+TUCwKcV@A=*xmb{I>BcaVA<m&P~+;)FV5{T>RxFA+mDH#{vApo5e$z*C)M4R1z5Txg*j^wR5<)+4oBb&ftiRlexWX+cQEH1~Et(|b&)@_`!8bw<*u^;?S7H<rxrF2NO-64%zg5puX^|;tSP?s$eu0vNubcf5>e~xA-rDv*Zp@-JWIvh$w!7}aq@ykiSi03=^5;8cbbM*c0x>j4ekR9i6ZFK0Y3Ms_}&F&oP1Q1{s?+RrWloTdltgE}>9U1FOZpF;Z8fe0@rf=x;DQH1)6byEL^s4bC7oC860~CSe;cuofg_%@=mE)Kk3@-qo5gi;`b_j8TY{VrT9oA~l>;!HT-Oeg?!I>X381_8ASurcZmg*pflHBY}a}fI|n~vc#<jqmBdvq+PW2C^s&kd(T<J32ST8|$YULPfyxKm=LH%PNg1mEe+%UC2+K(@t7nJL?l*Z;QQY9)0p*B-AVEA`1u7EeVWC^~q6%wM6+Z@&5fI6%H$3O?2M2SsLOkFD366qGjMFNrIQhu#ey;)HdMKs<PGiR*C<K8WH`#S3JvmJDZJoa1~wQ9$p|I2FS`gizjoZfS;w)#{XncTLVMp<(Yp%mF}-!0AZ%V(qBQsoN<zo3Rv<F&#X$ldD0ij|&W13O0N)wXUb3k8qcnQzFv2=|w8BZ$JBI$v#qwy8uFBN^Bj(WDm8fDRGhr6zy4w^ql?AR!MgrkMsNyJksJl+QXO>vdC_z!u5fx1nIN0EeUtf#c`+hE+2(Nr8fp9HbRViTR|*_O<+Z}G{lLyVzAqz+FW4(cz0tCOLseG1W0jA$haCVR#~5#HZed)>Aur}4&x%0`*mXHHT0xM`Ul9F6iNm>V@&ND+&HJ6bJxh}ON&t{9rGBjO5~5kAtlQwXg>L@L=7!D;|FULlV6jW-yY<xuK%zq(hdDNjc>s|%8Nj|FoMKBJorlw!$*j$HP>UCEh|zW?ov>MDfYgBC)?EcOMd~2d&1#Z#>B14eWpdtF9(R?*GeG?D4~3;)V7hqcu#*GbXo}l+gXv^Ej6o;8XcM?ns_yE_lYbtR~MUvr5or>_~zNS!KO(tmEsBEL7`jHH{Bfn271^fii4IFt}708Ts3x$i&NY$N6g)4I@wVfqf!2WPG`&d+>lIr%&M1oEZKGFUxIZF;S`6lBgG<!8Ze^|C{=UjN|6E-hoy|Lt^<v7+?`ze>AXH)go!1H+p`#6@WN^-OILL6@=aQ!FSJsI6*)^BnAC!Em#+H1LLD$7^!yicjG*K|ThtR^!i?avD~I=Uiun8bJF3del25GcKcO9uCibdztM`?xLLbZY+8K}RlE<-_^7?~_YAuxvcoq^~A24$$u7#7t8n{jLUxY7!ws}4I>|>Okwz;giAFY+w3G$EomDVsKNOmN5GLA_wP0tEoiufHYN>TP<U00nV$_a4`*3=rsv99m~P8fuoko8A3&y=#~4x0mwY^8Po_|k%87BY*Y>~KFgxhnss**cUIdCx)@NR>r^-SQ?mZQw2N0npC;Nd9rCBJq6|OXZl+Kd;u>OCF#KUa4JS&i6wgYGbuz3Q4fW;Y!(~M5WDF<vXw{V;d-ueG*T{9f_lxzIm)0Xy&~8SWr&tVA1fIF<|>@NZ)CCE2bYs=2k!vJQ!s^1Y>|w6Bz|&Lugb+r;9F6DC5TEySlnwP8y|A707kHSE}a?hnay<D2bZU{v@)nh-itfSVC{|okQq<o~R1|^tn3;?}904!BLk<PlUlf9U-eyvF}V59Re3kb*>hGUiUohjahm^4LQ++17uF(*$B<BNoZna5<{a~jp}ts7(NO*7|<lICXBZFSV}GmF!VPfz#hX}tU?QYf4(pV{X)ooCo#ss!X)0EbJB)FvB%8aleqT&i2q{&(~I2%d|#OJadky3>i*U+K#5rgsSjMwb&%#ZRYX$Nj{TrjQE@ccwlQPT_$iO&eB7OF-*+&Ow*DSQfo?6+)N0@<JQa~ms!W&$xO60lx=jc^y5Ka_c5LRkSa$6jp=4oCD9=(#kT4<~D4j7DRvv5{hHS!Ly9nESQX}b=s5DIOCMBoeggfFE*IfRMb}R7`pQoU?Pgpm7OY{0;G;(aqy_`_jGMl!UhcomGj9tGncx?++l^H3Wb$Tg=8j=NUVu+>n7@ocFE*dwOG2jsPL91NMMQw2n&Sh|x)Xy5s0lqJw5m!sn3B?iseL!#C#S-93b*HRkRW71rg$dvDx;FTmfHsneDJmUy@T<W<QHVwV4d!xg=uz2~M!*PCB98bfR$D#&rR6jR{)<gss|s$45ub0dj6z5>I{%qzOXT1b`EH_l2o2~<-sK-!$HDhDy;StLc(jmOy<;XkV$W^;+0qTXTkivQ@LNZ_v)r=q$yWvrlj&FiKQ*`CESVXGR6H<6$xu<m0cb)?10rIL)emYpN&?*MCf={AF=n*YI4xeX8f*b%iwU=@qREl0^!l5lHpC`Om;IE%dRJv_N&rGy5^7Pvv56+MJX#z)_~EbBkxrEg7uAr+`Lkb-r$Ld~Q?3p(VEZsJoD7$uL0T2gqOEC0Jp%r`r@a%gVEsW=7~sm55mAiE@!>ocUOZ&=lfmE~Yc8@OmnNR94p{tcethBI)eJ@-?m4lP8SYkzJ}*d}2mq-@!EttqYzvEq3u;bReozL$t?n&~^QbDi!;w0zY%!-^5a>ChkdBdRHg=D*okRjXj}|ZWUNRl4Ohr*v$sjPytNpez+i$f`Yj`N|2JfD(bGkN7(Hm!pNL0yA4ZIL6(88BpH7GaBEi&5whUVJFnyV5R{!FUiZwp_oP>94|;Xr+Be#J)zQFrY!Y#mhIA&Y1$gJ(a;Vr>+3>o_zxM%vX{X%7WC9ph83hA9cz%y*GG*ZGueY9S5?NHtX9J_1VSH#ri(^@GB_1(ew%0tsA*jIVuwxUnztHS{LnyJ12AXe8ecfgI^Mwgc!I`iKu8(WV|85I0ddTLHCxw(LMqC*~tj*$`zgv0dLB8~OL+gGExKxdc5r(XoG@yGG8)2$fB38H;ZOv_+)c{+L3{HiGgL7ZS09-ge=tF~^zYN$o_%BTv~dr>1BaR8+!U2tu&j)OW;)Q(QB)t1fC!D39e0&PN$RofZt+s>Z*!3S_Z#7iN#!v+!%IQ4%svR@Q(2I5{p?ijfHYkIUXAug!&#ifmivOcS|Ruf%USBlCkigl0cQN`e`+(z}Q3A+#_3hDTU<e2j_!l}CahD0uQsN=ANyMM@bwNJ5s;&8N!#ZP}r7;Rg+D@s3<T;{J=VUPCaPOV5wD$s1WpC)kNQf-{Vftck3c3*~A>7ZXu%J2h2Hc*~`Ven10^H?Rt<wpZHt{%SQr+a_vXwU6Ljsk>|+>DA3bz<Wm=;MXoxj|9gP?bcEe)~5&*Dtvu`A85kt_!tL-vh6PzOB}i<p;;seima|bqZ?y^se}eeox4lg$(W@XhG@L{j+vnJe^;T+c%Afo>zIT{BXb>UQw2GV5AUkoK88JQgeMsW3L%l8ISLT})!A@Pd7Y0K)Q1#TO)E~D#9c=AJn*b@8q9M*KI(xiY4xuWf9c)LUm`cg?B*$iVD9?<Xeq`Qq)AN`8kicSNsW)|m*R#DssSppF~Mah@Ld0?v;&XMBoq!-log+Pi`VK?@hgm+OVoWuS2m`Z!7M#kC|Vgcnrc&m7NWtvpXi1!<(pSXfu9LxcM5A5Gu<-Z+7EU1<52A5LMH}dbBGrd<2b>>JbrJH%OX$t(#QW%#E*>L>LWGRDU!Z1GLBALTc{V>CcI}%LrV=vpj=t&K|WDrFIcx*!RT{<xjY+rVxL%AZijs`;Z@DMqlwozwssq5sOME_EMv`1Z!0Zrc=?mDuj3l~aqI{>4IZBK<wMuAMqd}j%m)%7HTZ#hJDu7++&Uipg*2!w03l+ejoQ<Vh)^5m`=9)+9D>g7_JiN6-XE`xE*HI#!VFe;x>kfC2an}p)4}JdL^+Z9!5Q|GaY8v8${%C5VYMsb=xXzIwJN2Nqa5IB9fdxGoO(cryglyY&v3z-udiR`?;d&HR2NTh<E}L2oCtB<^9c>k6(~|Hdf1XD!MSw#%dOAi@>h-nz?Q%DD@_EXQsvIUGcpI;;4KQL*)a(!@Nd(JtSRo@(;95!K+A<m+Vq4CpwEwziI7?midDAK?cmy`+lWbJtcM=;q40e8G3qAHB-c|*&bpcZ4^TWLQ!f8j&?9CkL6o94BLam;m21`I8O*d?KRyUTMrN~NE7-e!{9Dg8bb5n_3Hd2qAvZ-5gB~#qgx#$~EoI2AYFwR7Rpb6u=V^2kdi{Kv+Z=s0QM_6R>D-4Pl`lPupByqcqJ;%)FdD~$TLLp<)9xnlbXZf<PY~_G`DdKd@CDZROdswvn5nHts`N1eK<yN6^9pkCIBXjZ3+U~_tbSKoKj0ypYwYMj3W5^MIl%V!%4H;X^`f_R6IcgbCU6)C(eJ)W5!HhpB9+>81T08%1)T-`9Z(q?;_SXu80a^&hsU!f#a+PG#7Fso;cd#GPPV*@J5KL#=%sv$ZvfBIQoorlf5E{)P-BL){N@wgv|Lxu&Z#srEH{VgO>D7&*eD3dA7^Sn73M(Az)d}b>Di8q?!!e~Q66Kv^sdJN$k+kKfKH@Uf!l;1d7jI=B(kW*S-^f_x$(HT6^a7%)xeZpqK*7nKJ0~KkY)&Ca19Mcs!4_k^H1;@#)118p%*ixbge<qR>^8k@nYQ}XyAl9AR6`Fs@-JHMpTBn1%pz=o#;`TsA|}5qN>KTWD7E0Xk5F*U#v+8wpbS;Y_U^@@W!)Y{!^}UFJLHxtZd_K=Z6+O6DGE@!RMpEB&91mo$E%#oe7&}-KPCk6f{(su9WUB8l=TTr@G7O7TG}p(k*`DcE8$gHG_KynY7hiR{(Z_XUJS-r(Y-NO2L@x1RKZt-KIo582O*Oo(0>B=1wg|;F|-o0{w*A9rf~aH<K-%p4#S*4YO<4dAH;+&;znLG5km}-kGy0jyr5E^k|TwwX+V>ilr@~STGv{2_tj7FI;IBV`^=`YqDS6XB{jx5C3gk-+p$)i*x?^aqL(WRfnOFeK3@5!gpZvtLMO=6ReH(VUWX|&tR=u-gyD;ry)b^G&95Y>{B<Wp|3bY_25*mo`gOQ<l^rLvyR=ubxsOr-Dl>nJh8-NEorY1FX_=bmV?+1>MX+^3djhd;In#AD4-ZC)}wGP6?rtetB?3YOkL?l4`XnNh75fhnyI_R%7`CV88xSkR9?jY%On22M9b4uxtO2f%nwrQ`poJ}=wzUGl=;*vpn|TQ^0C2fL*s1sK}atjMDHND7~<b4#v6zbSN80!5`dwT5hzGiYw_$Pc(ZO>QbZJi1+ri%n6zzsl31Hnwg%IoIDBBnrSJ-8-(n{|IQs&|PF3w_CA<T_n+5S246$G=%RM+dFTNVkA)oU$_VuD|>@CeL=i4y=ev%G_@A1Euxv-6nxS^8GN6I#qgW`eN?))#i!g6_fjSVpa;>PIs@$tq>C{I>1masdf8wzU1&P%&Xj)E26`<}VeX2lzy8B6_O(|>{L|6!x?bQ;IA1Ff~x6Yng}YlXS)I(WKS!gOwEFi@Ja`=M)B86$A7nATps>PB54DPne<DTsDV8+;3hnN>(5URbo1#sxXRA`qjf$l>j73(*LTsrhD!J`rJDQP{mvsKB*+%z8}XqtcF~Yugp*@&-SmB7!K`Dx0SG*Sd$9_3L1%hQmaJfiDx|Pv#4YUI#9zw+%g0*`NuSu&dPp!>4N&p^_r51}E<Uuo{n5`%u_7UdvyMGxi4{3gf}Mi*MxwVEjyLFla)ZFC*tFn9VJIcFcWuQwElUfZY#JvB(Z_X(>C3_1D~@PCW9jVReS{mY4$-Fxz=HFbWl#I*4~|HO77`OzYGkv~K8#oZ-#%iFb_)Owz#q*pxJyFQwSXKop5I?{lLH@k1&1EE6In?(bpU8nHP;Mz=`He)W$vNb*-ybD-g=<mo}(YvUpaUkpUpzz1>JUFxc-gj%p=28=2|K@mv;Xu<&kuVDN32CgO3JXWH4uZ01W0o1R5WPh<gi{)Nf?DL+GGr0M({JON#NQ9+?C28Cg1j+!}J1K3!S=ig>-ebpP%Ft*6<;W<b=<hB#`tFAIu7f?gh9<T*M|zmX|B4D3g54n>!EK8AV9VE@T+}B3ftG#Qg(;C%KB#q95zW9>TtI7NubTXXMJ4(3%uU%y&q!APUNJu@AUJF)CQ}Izp0i`uz|d&LQw+#5sA_g@^sxWfbL*-d7l0;H)IB8zX{ag@lwraP+iGd@Q4`!1o^Zok?J-<b&;-mbHT=LEol`p^s~~vNMlm(*+9ut8_5=zij3)OGSWB^WUWEV%r(or{Vf;`DaPRvA79|j--tcjWW&i|RI1Ki%)Z%8r8P;Q;A5WEpQcrKqz`z|GQ^Q&sZX?zS;?=f7(W?_fw`oPU?Q4NrMySpDgT}|SOr0J&?aZ00+ft^RSkxOX<aJWzCO#i%2eEY1&_NmZSO5E#P5HkCUi_pca^DT#x{wH;oDr0QYc3z0RD3jS7v)}HzwJq6@+>6X%ZTC1_kT?LZu+n-6WSgH31%W$Nd+C>rh$?cK6>d=(t&D;l7|B9tZRYh*kWMmQ=40b(Il(^G*yySMHH2e*O{fZd<Ip?FUZMOeVt^(ex(;S0&G7+caI^`oPQ){<|_UQVJQ`ZL=VF*|1^RT^K}%%kLUqC)-d6Rwoaa8TdhO{tGx{Jf&^0Vy`UIHB5LaTTVL6~dJN9nHvtOCpJwvW3s~FcR!}wELkI=9Ub8frVMl=Xux4c77fDnjo0QllSSO`RN8!!I%J)1^lhPAV4I>_-IW;f%c^e^qxDCWlTk+S$Q4SC0v5k#5LUY!iiAfL4G;>nV?h1SHFaP@aRAo*f9v}dW2dI{5B!)#qD_80d>mSAjPUPffdu!D|LnV(R#Df&^wcu&N1(&9lc#y!Drhb)C6Fj9$c9hw%YR;$7qnsChGU)lJ4R@l=@?`Pt2Yo_Tnc$+~(QWm(1c|8=zVBSy=CvCH?<-cLO0F#1iKZ<{IV3F6A|6;_^vJS|SxJ;|CekeSZLuymR>M7)JN<t<_+wlgNJc>+Xr3A0`u(Ww|C&X!vi<vv13Dte%nSvVl4LQKnj)s<mbgxIIx>lV!IeUzR><b!<GJ~h6Y6bICDP>WT5isgKh|C9xK-Y0xE5>E$+AchbV$#!+pX$-nPS8pW|)0{b7u5En}4r4-@Zg;)u>E1!!KTW$r=mGK|otdlEvLXgiP~1sYq+K)7P-;Ooe#P`f}n}B6`tIk&(sSmlEJ_v={p!CCi?JZ+r@LUqm`YT&h?yGTwg^RO@gE8Fkh2HJ%%|ka0Ys&g-E=Wgb7=nvhLT%UAW|3i6nXvF7>Fm79*Fu|7o*)9pFgHiu<BhI{}&nr?;9{+j^;hkZ`k85B0r<Pa^cGxX+_G?EHqJSq0%HiSpmUB|Do<Ni%Q0fB~A$sgp}bhpNEE9PqOcLB13a={Ri+enEl=SYc+-S@iW0Ae@}dP49n^B1=_Ja-P1?0jFP)+*Rp2R2846ACNhv2VRLxp>1E9q1WBTE`TOMbF$bf=+jY9@y7+<#y-P_wquVSod1^!k@NuC1`#_v<xE1i2NeQcb?96qTq!cFr4M**!vfTz2T9<+4t_t2)+lJ3j$gcI#g{@utuh;fNRQe1OGtJ=N-kFQ<q_?kpoLx5k05D{qe5JV?E9=2lk4c2lbBIE;hakjQr5%Y7Pr;BGR^t)V5MhDVgpp*Kc2{#sW&GDnHvv-8?Y0E@<2;4~?oIvOFWPZQ4$%?7B6+{9r))@niTp$)LNgMqBr!k^X+r=$>n&rV@!x=VA!2Ww&2vtByRN9xx=1ORu?5h8hMXLsUT!`Zzy>cnxg>qtHb<^`o`;)4HO|uM02cqs@v8`4ujNngpKiz`MsmR#w!7ivgT$-gi{u>`JI$gTi9R1|CvnQMz1HX5t7B8i`{tjv`s?_$+HB7J-{hG!#V-bukT^dwX3mte&B5wf~g_3UMMC7i)btS$9qlGIJO|)N!d6e@_HIyY|=7<Niuk{$B#%G3x}{u=z|0mGgbLrp5sU<g=);gBH3CJwpSsRbr};olA8UO!HSCmmHVkmSn{6wyz4%r9)IbT?=AmNaTbAnw-=fOW>|Z9Wcz`7~>kSP@1|Il}=kxMfoAU5H&W~Sy)Kg0vLqIEx&yD20{CCeGs&}EGhJdS<J6*Lgbb*$rNe#&bDqDNzGt}d5$p-^8wWXyaC;Z%ae3^J_yjYq}-~V{w*}`R*KC^DxGRxFN!@h>Smkm7DH~;Zs<0jMa~o~-z!#a+uj?kSp@I??HLAiLcntAuS)i3%__SmtA(oy*4VzBDlHfEH75<U)TrCWvS;a}M%UT0v0htHcrCxxOjH`B<a-Gk8pv%$gBBZF=jJg^WN+dF4W-h4helXf5;_*QzS2Q!);eSJFg`w390Hl(=i9S3Bv8oieZ$f+{a>9%E%+u<r=~ju8Fq7xuU3%Y?f}G;cDHTKvs)_xWVM)XU$cxpWmM?#lUvoqu+N&=y_cG1s$o|}48(KN(78}v$3Z}yjsta^>)Z|G4^}*m7b~cpz|z{Zw0~fFv&=xjC{}2B6ZonFy^vG|^%dC~i(>fT#f%mh+GYk<5CZG9Vqmxo9|~{ii|}G~0<U-+{C?Hq#ZNj-B@#3YAhc9cVCERD3|6FnWnp<CLR3NqN6QHe94fr!Rmu~s6&5OB8rljD6B<_)$_Wt66srtKOi01v4U0v~1}%3HV<Y3WZ~ZJ)wcF})`UuRzn;ITSIbWqu0tFT@IH*!OiIr|M<FQJm1_}x2hJuzBSRMxmH3o{;!ZcVZSlx+=3WHEyDU~s=vQ-TWTwtNiDl0={(MphLt-vbY&X5F()e43f0vXHRpz=WnT+nNNQ#>FGh`bbyL7|JX5#tKBt=bLU(5>2ru4JPmO4%1s$fJWf?p_xrnJx+yN!$T;*(KyM^M{X0em1c57$K!4B9R80oDH*iWRobvXaxDxVU8?2lTu!nM0BwcXf*$3u`lN$$$H6vu11oi&Xip5_Y&f(o8jl)c+qF(Fp-0%_%`t6E~c7?54c?pKZ}7($3WT?LkuDJ<zN@n^IRfFayZrPIK>T6e?sqWFjv2^1iC;p7y>)|NT?W5DX}rpWt52F=we;ev=9mDinx34^4$RGBFB9=k!D1f>4#&E+XTg79}`r!DZ#!bIHDtYa5OS$B4{P|i9#ngbYr}(66SkPXs4Ra6-EAwt#RZ&Azg3X?Yd6)R3lR-(jieGl*xO)Ox?qWly9kZXZbBF^^bRb*j}Up8g)&`9o@@pa$Rn`o00)26ir?Wl?~nsc!?-R(L5fGJsdYeJ|eK&Ie9uSPKUgd>ExAeN~q%w5CJmb&{04NfUbl?FHN00XT2dGlEHLt1`Qyc4yBU<KsII7^JbyeQm{fB#@x0Cy+!aQ5fP98iAclM-CuL7YPQp#)ag1leMo3(Yt57Oika&}3(*adQ2|{u8tTkM%Z<IKUF?~hb-IS^V%_W+rnXITHe2Z@&TE@V3r&r4%~Gk3@0ZA49|X}6<=tlH-@cVDsSp*5F*9614U@tv!KrFX9w{LHO)q?dwR=L@zs34LT|`G@pvlRH>ve?n*pg-}S3BQ>+ov;sm-N$-J;hSo(n1TG3b$(vW=`&yW3UuQsI_L&S*>Rp{s2n0<O#j~|JlyLle0T<SV<<@?0MenyXSO;IzSGf%Y8sVctZ(vB=1snmm$3HqA+*D%mD#fJ#?l|?2rJz&wIdy>&7TzMm;u}OstwFb`!VhqHNbW-%WR;ghRbV&aWJ0`zEb*plUeIdA;1Ge<pHjgm;Idde&gILK^~8x9TX<^DcT@5s}PdK7yUx<5BvB*%{(~&vtq-f9y)tZd)^x-c$&Tq$2}nm5cztw{Nssu3MXkpfqcz+#xFcx89brn_eY3;TZUArgtktFTJ|8(R;J+baatuQ<R>QMk;5YKDKYy$VueGCyl1lI`PD@)b%MN{hcne8F-H4M6QculO-i_6yqqO5HJD}U-rF3t|_^><;0e?>zE{7?iISA(8hZc6eqHNtnbdLF6Vu^wNu5=)1i1uVEw-;RrIVREywrH;3X%OPNgP>JjBibE?2J}8Lo#{j7Ns<_%!L6T0h3@a^5{MP^{xI;)4d_&0+OO+B|BSWz9&P$(F=VWkso&pAkZa+~on@Cq3G>?qAY;yHH?4hQG@axK$}vR)O9&`*>gHe70qMKS|b|omwiZr5Nk;pXD|liA3UAH`Zl<3O%E-^b-Tm`jq~xLiY6Ui_2OoWT&-OOm%K|myi9ou;s2JMt|%nrpijKoQ_G?P<9CHZ`|!-PDgRvdvEXNQ0dJ^XjQ3J>Py;h=YI(GU%xukG79?nIEdf{pK-p+6)pg&luD0Y|E2ZI?RabIE+=gm0-)^$b<sy+tg>f=v<%DBsLkwV{pp1e6MM4z1jWiDAWFZVRVotX4~f0HlSq~npBeINe)Hc@N3e_S|2v({{d~u)W8G=~<(j;%<_Rd}Q)`MB4k@jCYcDJ`9IH(k0VBMkSO0WhZmayQeufo%Z>GQXyVGd9KD#rCvUBGzzhe^q8R3ob%Crvg1E~?Hq*_O91O#(101y%mM+7pFP$-nfKn$q+<RA$V$<#xO0(W3+3WOQUFk=`&1PA~K00amCy4O9}N%3Onm*HqHg)zhn0_QfHG2#z<jfwq{xHdv&&7_#lkt9c0`7YSi%ClS9A-jYkdxK-8<9-zuyVFuY2RwujUX+A%l$qGa_tU-ZG6S$gj*!5I0OIM`LGpNRm6sN>ZHnKnMsC5N974T8>ls<GmnfwoO(Df%w8ODiow&VScs!gN8*t97ZsD!3vrJ70jWdpxXsjGUKJX<*B?DsAg1RF3Wb!Twuq8uOSj||3t@?uBZFq2?lJ4J!Vgc*=iW?eRI%_JsAa-J;T?Jdia3I|IPS(D#bxj<5%R`iUr3b%q0U-sTqP$WdjbXUE(G*O>2wq%^Uspao;U#McYNd(1aTspwD_O_Q4I?->eNh>oYb@&b;@vl3wFc}^vnQMAWZTn%ZwydIYSksq#O$bZj9{A^jhjYKMi0=n5p5xmMO{W&Xqa?ZtuWt5dS-28R}uUNr5^DWkr<Ge6B)wDkWG}arzr&B?Vf@HT6xDV{_Hb+i11}HP{B}Cv0!nuUFUeS(3KV78dt<%g6|)z<Mv6=e*;$(sj84;>#o*M`7A}juppJN`kSCKo_i;EcE*716rrLGPHVQ}z1b&sXsRwQc)L5LRKk!FQAr$c)n^7Y0bVuh?$j9Z>srfoAw^XR4ZP%k0+(`B3)EjWK7x`Vc<Pii&pELGMPpULCqQuo-x80a7kK8XDfhFgkl3k!*`5;*c}@0YFd5!DJU1(6{~HMHh2vP_wUpiX6}T-Okua(lf_$?Cmg1C1(hHuFX+=0X`l9|yDIoB>oE^^7Xv}*|qO=dZ!RC);VD~~U`)Zu6eamkbLO9i1*EfdDk~i=FzGOX#sAj0B&BJQEDU1B!pHyeExJ!6LEV5{X96Ix}A|uQ!{NtMWyoBV(==bK4#sMc``f%sEAyH~i+GL`OCWJ{ZwCLx2ww<DHQbi9xI}8l_xCo3%usx>Hg=npH!wub{2WjGa4_drq3fFaCF<rRBvj%u>{vj_h1G}I6AUX^>&S8*P;?tBr+wH(u3;L~zCRnA<oXQLKH%OFGl_x$&?Pi5n9u`O1W*Ok*BU|uY;B*(eTuy#qvIm-qS2F&%wtk1rW!qfL>T$G`cnP>?+_qDB-7rlQSZ2fpl}z;vG{|Zv0rL{MR0*Tvh=QG@v_(f9qeuldy7qL!Lwl|^S5;3gWP5a7EuBUN2M4L!EDCdJ1H!78;pgY(z+02E!6latx)d?noyxYlqMsd)Jn^bT_6lsHyN*Es9|4R-LGZsoMB_gv+|ygMz@jn{ESjNi)G06F;iCvrgGOt5RFWpn6D)g~5Bc7C(chh51#@M)P$iVP+~;&yb9Jw0RKqo3=-N4yg9PD%)h3(1du%lP)RNhHxRJnGp}^hA9pz@C^ox&U+u*J>8JrZtoQpaQIy+^uK4a;A#$KS^{qpV`v!CzGWx1LWJT@;uaI+7UH$@gVWb(x!%Yx(T`6zYkV$|sPZmraxgw9D{k4KD-c!=hr+cAlRQr*EZD~uK%T07YUqCsKhXYO11QN9nApCf3w6M>Bz(*)@DTya!U-1>L=Z6{3%a?AMUA`mSW`l+-se7kJ4Vtb+j<`Lm!s8_Hr5oz_}YFzifT*JuK@O}?iek>7UeQ%x40RE||{x0g-_5D^Sb0DIH&99%Aa#p#t#H5sAnS&sKTiZ)Fs|f=|qzgaSjZRdcnXM<Qi+#@!q8fOt6?QB<C4D}ljxU2mX~`!%xQ#36RErA-Z!i`|%0hGYAVgBoUUknnfPjQ21JAu$lqWUBR*~Y_5yXP!9D9I_{T!@xQqBDbH>o8QmadXG@2Y#!C+(rAExs%@!!4*~ucFQoS&5-89s~~>)Y3^ffM)<KU=P8F)23Ozq6A(8qPj2jOt@fEgxjhl>rrub!?NScyJTjE{h|As*!7r7>pDk4=5!HIVJRX2vkwR>>G_*H^NWI5RnDx@i7v$xB>F_&*LZGK3vwH%!P|i4Rx2Rk8zwl}w*Sl4M<<(`xldM$cGz~e@lY<m49Z&JR^q!r;SC$GlfPAvgr7+tls#TJ%Hpi?5m&%hYB!CS9irB_QEqg;j@_DG6C#HD|9`5Vx2Yr*AY^+E-m;K>lY~q<CS5L`pr4Wx)r|8}PC|5&V=+afLOF+$qoyh*<#kwZxNseQ3+?o^OFj=*Te(SG7|Uu1<tn;ogxBoAU--#29@dQXJMESbmWv!r`L4CGoW<?TSK3+G!p~c*U-BcV6$3RoBYuqkjJ;yHHoso`5GHLzlVSEseGgK5`G&u<ONUYJng3lByxvCa8?CZg4X91zFZQ^|RA4~4LSDu_Q26rbY26@B{<7j2o)C^Yt!Vz@><W)rNBhjx+X!Q{EWv<)IB5=cy{jII%`MoW_lnwsL;Fq9A>wY+D7hZRnk8+%@v-8YHS?AXE8i+CXvK>5RUgVwoSrQe#V4}uOX7G}m8ZO(a8|$Dp`FHk_>}lZ_)%)40}CCxTfw@o$GI`07N5TfcVQNEm!8`YvJ6X3DK7Li7%4H`i>(3lKu~at@HX&pnKAD2<0LQwim85kdq|o_pj(j$vr)tK<CaHJ6B4fozs`esS8qj8G^XC|L|_RW6qAktmvz8_W2Bar=Z(0v{Pb~8O?Vreu7_;mmQqDuC-MsBbhRE0pbx@k=)yy?Y2g@_#<YN1Tb<&|_sml#8X{iGdf&oxtqXomvU505;+WPBe|tqYsn(MG{<1LN#`r7LBxqbE{VlBl5k<YIQi|jqvjvxNVzxqZzwH}yfGRC`pE|@!{>5F4XkCf`SDN2yC^Usi5{=o^>qt-A6o4k+J4F%9?7#h-f}deTQ~GQhhp~T~k95UKD?arNmI<4!r7NCI2b0neiyrQlnSPU#AE$d0TW;nrJq<Cf*58N(s~pG{f>gv!O#m)3x=IMjb0V5@X}Gr{M~od$-<#-@CNXXeKF$ysr4JJIe(sW_WDJ)QPtjRJwFJU{G#n2*MVqsF=P$iEmVH)h9=QieH8>$|Zg;oI>Ti^zS=aBFGrc8XrXm}=`ACt_B$Td%;w_TlQ`~i?acc%gm(6@zyi^Ucse%n}^h5c_^0f$ejIqCOO}OBJy6()GTV*q**JatJPa!ySc?pRXPSZr`KhnlO=35S$C6+k{{~mPpI468PbZmf6D>KFp7niiyaHNG;tnLCEbDW`JQOMWpz|((m(V|PRcpyRZ@MIja5Y=?EBQtWKC+aR}-av+PJg><tYkoOj;;%F#R<C9az^}kHffG!gX)>YrW{H#&-ux!xk6rt%btTd3n+MLP_LCGCFKeQAiZAofA%X7&#A28n04H{g{$&(#z@ryrd6ru;;tA@p6X>a(oqa!6JW$11_(VEm0>tHI>pr0bJYn&|yCft|Y*JLQGjt;@3crFa{Z_cOH<2BG^n1dpINWBw<rai7al#JvM-dqz$_+Q^+XxnZv|!Y5eq3?3v*!8L>x_TT72^Q12I*0{P6B)o6TRRcH|`<WQr;;rj$9#r0`CogkMslC>5_Rrg;h<(35{@;p-t{rSA(K*p(=BLtcLJKA3Ui@wgs(-@<9fHzB$P{WC>HupgCEgH`sxS7chO~a)bBqnN-c@E4rWZ_T0pO!4auQ_pcR}pO&R5fp#QAtArc!i>*`;RLBPMMF3m%W(aHq;36TRyjl0>13wq<!;LH;iOES^YJ9xzAHHeGyB1O(ejD+T1{GwzKQ(Y_gG?>3go>#h9Pt=|)^w7;iQ@!Wy1G7#N6D@~)ITU|eI*NT8*O2qs-Itml1Is3v$<Hkj5lGjRTG0rlttXC@ts+r+Oo)jWc2<KHSs=nb1_&XM#l#nom$#s!|pAl2J&KpTR4>i>Vb7c(CE)z>~ML-B}+18w0;@7-QY#5KBdlL78QxpG@7I_n}$=n5VycmHmeB#O`W}QSCRB9)QvRi6+#bS8})zvq?BP*b`cJ*ME*|Yi4t|9$zWu*r&HLSXI=sgX-X5Z*enn!l|Ban!ad5e>vQMQ(!fUxW5Ievw1=iR0+hiak>j=+5~u_!VV>I&c*~L@4ibE<s4ajrkK#aDN(R2O3rB|qlqR3%OuB|qa1;9;6)F4eE`}wAJgThC7QzAMk-`FuJr9O_SC;47io*_2JM9vElh8W)FSx}zq~(N7eb_rvn@IKhyEx8IkOdmU*|h-(v7_0LqPY8+&@t|-{#DQ);)ru#qT!RHAN6x!DAHOo==hzTAPMRoUvL74`=@U+_Nk1G$Z%9G>=U0kU%=iS3SSR4L9$P1q4w-^L_`0wu$0Uf?7Xa5A}Ew2#m9e)V3d+K<||r0D^1LYXZ9=8&6{(%22ngtg@};i_)q!OgI1bPfU!Vd=Jl-~kWAhrl%ZY$AE*nFhgc<lJKS|v2bTV7-p!|iur#ih;q*f}K9+jVNLNshHw#5s%snRSH763G1>#$whluMwON9z<<X`$0t1R8;vH+pHj%ENv*M4;$swBq&!dLc?I)e{bh|99bw-P#gj**Y~*`Fah*4L)*8W&wHMN;+rhkH-h>cOfdQY0y{Vx=aRJRA9bUdp#xQ8J;ZGRnS))VX``f6j?rh|Qf83(J(juc=2`w7(>Y5{K)-$hI&{oLtF!23@+ut5O85V&8mr?NAyy0?wnRPn3hINX1elMjpy5E>5r_dnXTKKF=5$=y=F^FDv=piBL*CMxf9&L>+lp<igz^V18jeOHFIjl>ka2E`Yq5Z0=M;2~5wyjAGYc@qrF<G~5PL0Kwa<h(I$xNeW&91Qv`qk+F#q0hqk0_ja!xYnTZtNlT3dhP5d6@MCyJBTjk5@{gQ`BF3q0z)^%2_E;2m0K(z_y`=$VlTogtr6MRveTiCy0l&~|1E~@PvVu_3(MBZMVoNEP@;&^b?SIMSs~9fv5agA+3jVboef)L^2$?Fl)u{&MlBXbJtcbK4B?;CTffMFk!xwR>5i!3n*e<|Gj6;=^f1u6&v^d&_Gpc;~wrY#K79bgDz)^;c2LG}r9wmF}is7yMQRjvzGAQZmV^Dc~h{<K)Yf^5Hr@f+nq@VG)s1l7TR`)z7=3<898mZ#IvU;MjD2~*4J)T6nG-J~oSynoY(h75Zybm6n7(})M4H8)~R#K9-yui|~6+ktfjw+4z=710&61uMWpan#R3co~8(v=i{z}Tb>W(k$~38GuI1REe0<C@qADo(UpXj4x(AO5!XLf^(m6fMO;2l(d$5|(->Tx}AGAYg(>5~(oYWmvO^{&<gTH$0Q4XjtP12WyICWhq);uO8%WA%ENI)Rf3y=9MAp_P=p}Xp0GD7*3gbdliVCn5rx6cZx9^;z7T47<B2w2G}+%gW`9WZ9Yt0U%qf}b^o+Fc+{mx5w6K}T-ZM796WRLmt~lG6M5o!k`l#%OeClKppZ^H)<}{!s)O&A%r&|%^$ZXPN#8o!@av&p%(DpNo!vYb+Z=12@<U1+qoo}|C<CO6{YqbdK6&>**39xO8rdBwRVM`hBpEU$hH5YtZOQ=zfDGv|-qke^q3UiN6>*<b-9F^Ws;>B;(Sq@k`3O7!sGWBiUsMJPR8u9>qMWf=_d3SjIos@Hf!qooXr`<+%ST;-C*Z;|10T^PWET9InOB9K8eso9>qF1mWu&?y27sjvQJw{u4NlB`#D!m6tMKMI&JE&}mr(Txs}v^!1j7<4v`C#o{_30JzEx*K0hQ9M2e+gcB?i~RCHnMoH`Gub9SqL==R}|^S5tUo>6<kUz*q#O)B@^P9P$p2&sNBo7Awo!lx-vfaLdKf$PkgfoG3k7D8`qr?v*6qX}VZts2s#vjEabK`Sp+Q@CK;b2#u1hnVg?!`DfhO+RwSFn;v^cgx|_%k1co6d(1$?`|x)d)MzHjn;MR=M4mS&j;Q_S&cMpWxPS31g1Ic%op`l^b>occIk8RUG}D$jE$miv9r(42Isb4;T*Ut0YKMt_VT7m)0v}jIln&5eX}Av*=$Kiac5WG-BH1Z;cG<bvx=|t^3a0{DDW?zM8hxy!CpR(B%P34@O<?De=Edxl5uvWhkyaPd!XIXCOfTN^-!mR!{xQ=_@dk<oj6wKogj<2HTZiLpWgYD+sJUwzC2~<_j@T(ASFE5RixKbOlmdNYjmvZ{D$CVtqNyKZef5H<Y$yXEz*GY!;^TXMkDe;)bWNzxpWvJ%whF*dWI2}H8-x}J>*zudvNjscL^xkSMKKJ)#thEeNFGOv1~4Z?f-UH!5(fNF`SUSKpS*wT1I0B_6XENGa?v#dmplI;JCRh>%$7tXkn)%IkZQ!8uJ0W2ooJaYR2*76a0-Zd{V?=>#aEuEv7Lz3h~$+`9+wp$t6!R<kRD{A<w5hDNwAX9<@%@fx)Znru}l9LJ7Z?Hvw&CzSpHRj1dR;7OK+px%<^qM@DC#Hgz#>+v0t*36I1$OaOP}Zz`bRruQB^mR=%7E<yW4=H#q@n!z83d>t%Na4Y{mK*k?Kg!DMzzA^{wx!w6^7hGJE311R@(jd)EDUvylBwNe7QvW;3cUP78OH&@MY9OG2RC6fZVPKJnupP0`N^6};f5fjxD?fi1f&(VxNOf~kCpB-y-vE_YN0QdgS#+&`>rTAmTKr^<W)h!TE!Ir|N4#dh57?}OrEV+;b#=Xkcni2!Bq!oOOVaWzkNSw58m@gC8L7TAeX#db3>63K#5N-hpbKp&<!1NoZdrUC0{JY~^wA&M*Ep|TPnR4Lm!k$vrM()AVgKrq)qc%gdCr(l-rKp^t{=qptpejjCJ%U7pp?|NE_dp9;xKQCQ0_TA-PlL!BW73<{=gQR51;9PC)dj)FsHf!><;5egm}iQ%m!FQmQ{oVI5Oqj7x)eYNHXtBcqXHggU-7$SaU=!+;jweU<;?dUz=Ue4+nf%j2Iz%iD~T*b36OLDRKqkkg`^(FqDqO(2(LkWh%DsyiU$RK&M<IlJfe9BF{7vI3OmfDAtceWlQR6z$9*yg4c39X>3B3CECpU?2c==E%k*S9-U}4aFh`Tj?Q&IzC2jv#9OXf(pn=$kk8LRxPG$`%K{f0&J9Gu;VnnM2O8w+xUes&Sd~$QU#;P6PZgZO2+4rR(q|}M5>bgyo^A=IEHFJhF>hUK#8?&5x*I2S;Fu2qxYM|cpist}=+71Dipj%DSi-l!q=}oG)>dL(Bx}j?Q%8C7M0#hnm?@6Yl<2{hdE5~}VUC>a$q5KINQ06)1wc-}zonf~-*&1<C!)j^Z&;t5xh~UHeN*+)yBev%qY3(q+*lGuS+SQdw<+GqCJ^o2<I2i*g;tDd<^diQyRg>8swq~?CIlOhzgxeFob_~Z?hidMzTlk1lB@f#u=<dFv5d@~DZpwmywdJIPF+M|cNL2KfRIicF&@HkUtM`4tP9x&8j2m|m!G1*IUV>BxUMu}wDisRP?c(vhDIzPOT#srlP|el7l)dU`&LbxbS;r2{69L)mJfwYKXaeG+hVXj`ks#h^rlM1b=TL-$3uqY9*2gkB<4-*(Jlf4evji7r^OB>W&`>=4xQ0T;WK&j0;cE@(EL{~(h{+KI?2{Z)|5A}d<1i+cAikP_rv%On18v!ufu}z|9(}^z!3gKWfIPp(mUJNI2WCQ5_<2$<im!D+J)pXlKMh$9{ACSfl;O*ih-VHQp^tx1gj;Saneb82r$>Byi%?;np5x~UAtV&WVM1c1yfBa%Z7oB!fwZ!d?<_^Ndd<cs1?+WUaef&9Gu3_uP$c6S9};9E`Z3Te*KJc?b-Tz2Or_bfaNbp_7+nF&UG*d}K7zj8ho8=22*L=J_51L=hL*_KsgXxRd^TP*cSY`m#;)xWN-SEw12%YBLj%*2tj9949w^MXD90|&Jg3G~fx;I=Bdbv4?5PMv7CnQj6ITqA)HJ_*fTP%r@MuJpGcp?xo-(P5ZyX4>7Ok?|Uov2uh!0Y)$XeIb3|^`m29(Bb;FC7*+c59xsaHh`{y07JuWDx?o!B{)gTI3&gqo#X(R;{<%XOUO*1N`rr`$aTU~K{wW7b7pbD^s>Ls60$T6Yg#M{tcbRZp2d*w%j$j-MzFw#d!A)v%SJ0kRJI-7yykpNKXk1B^rR&aH3XSr9IY<@%{-MH!;vzv#8lK@9}CC)aM^yz_+|il$tz@?6G|*0nwr-SEGzMB$DENxwK+#u`v?gGl_-5-NQ!6ow#urDCDQOEeFIeo?QqR4*09-f3tjTcsaumWu0UA;3(GK3}#(X%?JL%XlOvxDMsb%K$vl9^XSgLzPZgDK|z+jXj}AO(Zq6+){$<`j|p2a>=}$-VI)xYDva)Xx)zCJSIkhukx@NB#!}B{J<=<<HGPCTzhfDBL$5X;NZF#7v90B8xOY8_FMWC0VvaM8T!v8P+pW?Z$Ta+kb$XtqTV4y!yC}ZqdEdRRd}YDcz|weCRhTjr_6O9nv2^-GbtU_a`?!l08E};)>vn#@-S<Vf0o7*t*akM4AezEZZ!%x+(@zeF{CQMkC0i!5-khA4f{tyER!Vhz0A8|p3hp2=fOz1JXNf9K_2wW-9e(p!C(^bieZCcI<^P$?2m2#iJ69aL@7CjViQLBnFU(Mh2agw=BJGGTAzh4eSQb7tZUW@9m`K?V~S?8d6+yaGH*w}68kj&gAg;uh==(b$R0@a0dR|ue-b`PSWu!C#JJGYfSy{6rw4HUKw3rcPs#uH0{ZrKS@U$JC~*Q)eRs5ayno%9T@nXn<Xy*@txoO%xz4NfD?eGSLnE9mXrYbWQ`2y$f)^sCJWSfz<=7~S7hpne)ovV#$O2XlCWmt2Vv#_IXDDL#uH@AmAVo?)GwygY^dp3vX1kbwu$4!F)19jerh|hi!76G#BmOf;?p8Qfz!DU{vTOw<VLWpexPD1Y@i5!1G9wM?;}9Sf+?TvPrRtKmC61^dToB=mq_<aKG*SC0fVLN3n1>XHlp~VJ&Hyfi2%tXA@Nl)p2AZN?aIu<8_{XPFev-_pFjww)!BHE>mDkX8X$rS-RNQo1+np<vn7F1?sNuC|j*1wDxc)zs6#scq6SPG;xxf2J@kUnC5ERbSw~2;NS&<f`1#sD$(u(xVp|WPV6=iiV4#i2z0mFe;>43@RWeEDl3O(H=n6c$H^FqD@8Z9lgAUhRh$qbokKeUlUBTwVaY|MLk1xnD?;z@!BZ@XR2g>()*MAaHbEoiqH>`PgYZ+|ZX8>wH}hJ$eW_W{rq4l_an0hf4FWKyQMVM=p<^gjD=5d&Nv*&#2=4sD_;+?IG!{pvl&9oW-g$_XaJ0AU<~oiF1?k{pS!k#|}e*X8k1J6o}6_ypf)9QgT0nU|pB6p=c@Q+N|JLN{JC&ICZ7KEkDI1kQxYVzRTtdvfjrE4HbuF{jH1iaDL$vcsEpwdgB=kPu|bk;@J3;C>p6d2Mm_*aFLOYdKNo2fnsoksGXLMEX1tx$PnY&{en%P)B<J7qdp%9#%7#DRa3TGCGSIL46EB6k$tK2cxc;C7x_0C_&%UbmHm7VU0tIR`6ihWE};*h;K4mW4pOSlRNL*a-03+xzfp;PaQMyKC%;bAuVugm@9elN7UfRWEgZ8d;e1vxc6-WxZAPSmycM%7exkb0b((W-w(tG_H45?-O2*i9338C4+pJ&q$P!jN;=T9)4(9y<YCRojb~iuF2H{#Au#?*Uh7U7OC0jLu3^f5EG(>YMHw{&w@moQ9(2-iYqW7w;Lbo;!)FP(1Vq8~L+=Lt&4q(mKWvgn@=pScCXW%?cYLSE>l#O>tAYAtdF_2G9T2yR@Vl>UHTdANg^l~oowZv%5jyT+x;}vt=0d#*A1tyRfQ-hGs$GmCZh661(Ry}McMJTqNsc;;j*woG8}QR>unn+rA;P5Q_=dbS)LvC(5b6lJvpL7o2zu}8`(vH_O1{u1C;+pbLntn4lPs<nSmX+tlTqd^*?eZy0T&{~T=o&hWKZ)r*5`$7$c1nuBTWP2#jP%}q0Cey0!fGbaihOq%h{3pIKhu*pXj%A>B?mQ32is)*MPeQ^^_~?&oV^B+jS&O;halDMKO3<{P6X*tgPs=rZwu~J@=d;#5pHogJ6)FF)nwBRg<oMU8Wy|>S$|JR$*>I6Ww5I=S=_#gG+5onm48Xr+y7?R*&BlxjBSjj_-IsvlB$>JO)PqV_|(fk3pwkI&PQEWbU&>v~0q@kD$G65))o<X)C``vjmYT8dr9fZ(US@$qNW>DdsfWNdXm!bA=iycq00^fdv!zfQ#_|UIc;zVs)z^1B;B^dbFp<wEE-0WuQE(*CYM;OTpLo0$@tt{FzSjfj#Nk=?^+ka$bt+R4Ojz<(zKk!@@}~rHS!nFD2wYpBu4|Of>+@@KP`ifPz1f+(cOMuxcyh`j$IJ{c#Z+qNpmQoD}310j?1G7QjW7jdS^Mu~S#pDgfK48*2gt7^?7$>tE}2Ngo9Ba{7Z3R@&T|cir*4ybP1TbK1o3{hWXur|mv*y34^{EI(K8g<IEgEG52vp-F?vZQ9D6seA!4G#Xdz%BfFLA-YP!PWBl(<Ui*mb!n}DH-{?gKWgI9*$}#j<=tDx7OS!Ct@D3d4EU+a^GD${gR6W_M5(E`71`8!r3I=d8z^dEZLX7dPjRRnaE88{*Yn-PYbmG+d(&m(&J~qu_V7ZUOnd=~&#qh6hCzey8Yd|Fir2uz`2VY!cJ>LWv*$Gs4RI{`Pi8=CTe=q9{1Zx#W}>)i%?k^Gm{MogPdtEeHZ@=_yQ>Em7tN%Gfz*?*6N9n@>C$*tjj>cWm#+MbB>qimm<7G*Q5ic$RA4$sU8fu^wWC(FfurIYnwp6AptRfljzHTlv7R~OfJkDk071pglNw`!>!_A~B}xy3__hUe3V8u6b^EiGh6UBfAEATXcy8!H$P_BJL-Hk>K?csr7fP&V8#+#9vpk>-ZN8F-4MkhG8ii7AgDA;UQ6JN*Qmvk}T1ZU_i6s!p4s1F!(xh#QEBj@}n`<d1N+OacHZ)p149BYeUkrW2@+?IM@6feTqeh4o4NcLGzly@a9Gf?nV4`CaLRm$0GOK(HV-+sFb2yOEp=Q)X(_U|0vBBZU1+P23%XN8!q+2=)dX8t55TUPxPEKb+TEjjhqT+yB8be`BnARD#G9;s_VDOy%UQEw#P(|C*j}YEjK1dtD9pkE9a9x$PiK<zJ9^JSa#K(!&r>efVdfJ&eB(5#n3~|k4ut9Kb61ZZ9J_opxJ|YMi%SsEHtu8r8EM57^#XKmk-VW2uYEvGl4w7Q_gxvpJ<^;<5GA*PuWUr@!9kLOr;A9l&=%s7hS%cGp6-B+2-hN3zL;Y4@(bDeOFEtFg{XKt_7DXTm36cC-f->Tcp|&3Oa18dEpyx*iFLB0uO=iDwL3;0^3Lj89fleUL3Lv<y1N8_+#g4?{fRj2Pz<W}9jwfXk)ZAdKm;?lkgD+nogKhIdwIJ%-Hxd>sEL(@D;Cq0nZ?IuO)Mf~Od9W{Ah+=!s{Xide;8@JO*#JKKc_l6gU@}oEm=h0gmAKu0g;66t$8Ao-Ko3A)NfpFU`2jKmBdh)cIF5NdO}}A3__o+V+0;_@+w;Ou@R2$*1wmedo3>_z#s)iWwK?pQ|2{+@6~8(>iVRhte9!y?1aNvbAtUF(b(lC0k?F_HdC=Q^PS@{3z7%_VHygkgIPo+RS#83XUg41OEo8{)4DSq4fu>cPQZ&NPOikxJ^WK7-VeA93et2>}g|eKq$zEwGa2#d15TuFER1D=TsPnX`)h#zA!`bwsD$<6&gmY}#npsI908#&@kXUuDeW!W^Xyo8pdz(P?JU9x;HleBYq{HtXl?Q`s0-X#Fc4P6THsZ2Z7278P`XgaYyQpxh<~ITyZzn;@;W_h+Y%o4Z)+AvN?$4?E%Hh0(&*KR#Vmse3bP?c9=jWd2jgX9@xJVFl{G)f?@&l;dXqnE&At)-jc@tpWwkAPXKU}i?S@J|JBV{p1p-wJEjT|o(kK%|CMKi=Ik%@J20+_iTJkOL`nrP_};;>j7O3E@lJ#f|ZP$d{`%>MUgfxP*fjH%uD9t{wZE{+%*I~U|n0`-EtM7l?OR7OISjtXOF<%|-%+mj$Qa(}lL#T59;h>D#$KLlUJv43srROeJm)GKw(m9XwK6VWU|ZMX4vUN#a=IElANj^LACxFhoT0J;UGkwF0_CrIG6jL59-UYTkJ6qrwpyVk8T3^8u`LGaD+Hpnlsks~#F3;e!sKx`F3&6X|6$OERT&8FXKo;Yzl&eD1JO=I)CDrs-*2mU9oT8DVlksJ)%9e_vDZo0#LKPibBUG9ZKV(WgNv0~S7Cy2d_d7_Ib$n~B9ewnlT?s%0Dv4D+#yEJ4aoER2(ww$hX7Ef(ontz6!)9Q&+&r1ZttD%8tyE+<lmo|jWjE#sm(ULh9kJ-`&RAVDy8%hG(A&24AGQ+6?z={Xs!k(|?^#l8uw=oRPP@x|($s5ooZPGAXn($dp5@^c~rH~ePD%}$L3?CinXAh1ICAV|8@L%8&I#-cJ9mIt7GM=$VmwJM)*tYa6NSePM*BLiCVJ<6yC<~9Qg{0JVIjKLB8lYH4g}fo0ls5Tx;bVl%uqHay=i|lAh~&gd!6tVb`!hPQS|^*D9tsz{r|{O!@fnrL67b|J{5~>6^E)O~<}X?~#4fu|G<KT#Hl$8LqGce~iv=e-631K;3E4Mn2Qw@``7z&nUq35|nlt%#SfTN5M4!01MGFSm0sG+!#KOkoA9L_{bpynawkV|jfD)S6=ty`(kz2a0kfSB0GGA**QK<9JbpEK3>}ZCovSDXrl7hEAB1-{!Mh$tsehhBSSH@yEr)es9Z(Q7=BmRlS&D+rbmGeOf@R%{{pmEZjpT8T87tk9)5vYaX6b{HPVDUbF@2cUOt7ZSG`1%F&jhvC`vr*Tt*U)EYShQ&>07Ne57$Bm7BV6qXws5m{;kn3ft7=aN_PuKYwE#H&E$TB7k&h-l2*zFrC(`Z334m^+fRMmPI3@mhcJz=$t65aej&f5>suB;K351V10SAc}7Xxzf9qtsN39)cgi&E<lserS-$jI74y8{>tE#FjF2DTrUXO4C>;0Ol#YeR`c>#D4-s{=@(gIEVd&y@y+r(0SGH28hcbJnjLl8AZjI?_A@5cb3c7it_!6i7H2>?9rHsbDlB%lH+)__T!cz@<u+d@_Pm;03z-VrS5HPkq!OdT;qp_t1c#_^adEd%J0sicm4-=)h@UC0{z13_0e2jx9b1$;wo|=+Wm|pp{gE_>iF*ApW_)ZNvcc_fE-H?s~4=1Ej;4HzcYMj-mCdJc&)0<(!p|Y(S}oK8p;#6FIGe?_}>NR6IR^H=}Ygam_E8)62}{$;f^)0QhIhXtb77s@Q$)rR|B|W|2LHVbhP`ayAuXwiB{_z8HzGk07XcFq#P=j<$P-yB>J$=F~+e^`CU(*2Ej362|<6{P9#Uo3I&U%V&b|dj+yZg%gbKl_!48e;K;iK8CjdH&Z;%RKD_QydLhZ<sdtXDqaxRD~a_t;`4&jzpod3kM@FQ#e{*eGyQ$CrcU7XojZZ<RkM0Qi!YzR*kQ(Rkg>%2WZ*G(k6_7OWPX)^&(!Cd*N)yEL7J>Sl8w;B=ZBxpdN}n6BJ}G&Aw^$j1_!^-5192P=e%Jo&@T;(#~MJK@<H6cSn{#8)uOywR?FB$(D95?#_hTY8b^_0sIS~8QoGxA74n*J8`21Y8=9YLbInodvGLlPQHjh8DmY?s<WA0m!RB0~miU~_xsng%#?B=x5VD?o0zEdaBA6}ZN&L|JRS<8CqESEEkRgJvF`WpqMv8IR+=AW5?g5M@)W6TLU91*@z%RiRO+pnZ>`gb6-|mMdB`Hj2+>NYp@{qePFe-j<P@t4!LATu`Gzo!t2o;yYx*IGwP4fiw=1?VO;Bi1YeuM@4e(gTfMxQeSvGr_v+=dFIC(w1mk%Z^;l7S&GEfN7E)>we<Q2F8mg`1-l`)$G~TuqGLltY5tDZ?qugPZJ4?qh?U)197Ir^k+BKh2O;eLowlYeM$BELf!Hy~U#==O);btcezRd>fDvk8Vy62SB2|$*TU-^vhu_N=yH9_g<ba1dGf~v6P<vbW@~Ua-T&6Zw{Cs-%p?EcoQm1M=j7^TE?#bOcxprsztRcL^I$nMEk%o)xzhKU8#Y%;%ArfcjiuG5nQoJpXII%)t_Jrc}?}_=;31T(A}ikaS*Vy^jkNnimvZ|?Zso4EZduukP?#0;FN>&QzN8Zdq(v`B|uU3lA#28#Iy&pU`m!AA%EP4LJ+s-N=7qX<xRlr`7iSWqu<QFv{B89Rmi(KM#8Z&sb&jLP|;vz?I*ctVx;y3R2EF2C>$9%oZ^n(#=V^aP@_~c-sHM)vT}n^xyANspxug4TO(yrv;u&~b0zl_`s4G>@}&|>xqven4pwaf$>g-A)z-fMbfA2bmCX^dvm;QE!uBqtSQy)o&%&z4=Gd2;lE&4@#3wdn^!xQ<P8Vatuq9ERuC?IH^@gzHg6>^-lUvk+3z-m)XI2@nkMhxXCHnR3Nv`!YqQU;bH>Y$(uq!cLzzst@)LjMS7-L3VqDBgKp@GZ1gWx@mdVPJ8ivkPh5|$le-zi7^Fi$`ORichZ*179vy#fY^6v<clT~xk1PT+u1B<^Xin+m%$N5tsQP7LlmxfkB*5gZ3~a!7pC5AG9kJ5zv(H#mSqB)AyVBW!362;KBJ=?<Z!pA02PjL;c2afo&k5ldUtV3umQH*|yDIpYmVM1tTWgpd+ziq>5as7`Z#h<vaA>W()@Me%4xNR%%eK{EEpGIycMV)+OIj9m%QQDIGG?fUvqC|d&q4AK{sq^qYDuVYi$WReA5IJHtJZ%H&=Yk{m$nlu;^IDc7Z*DOPbVY%XANy<I9%7*NP!6Kg-TkCYAF*q%oUp#QpKVTK59DYu#(T3@7T)z*wr-ou9HHC3}`&YS6ARJVlL>eb04R_NSvFO}T_%)>Lwa<bvsPw{VlB=0w(Vm0<*CH)vHW_+^D)q>s^e)XxUUqW4D1{PYw?_)iDq^A8RL6rR-gOV;CW$<Vvb}-6_7gvnmO)xbop_T<J9%|_!-r=a1b9Y<#j!7;122D<LP^Ip1AoeH2R~^^8sSBOIQj6Ov?Lxl$G|eb`lF(FT7dx!26o}J)G>x{piCF*#d>NTp0(3(nr8-4{#^4g6+7#O(GIWHm2l3DFiXud%iDm&WbE0hbV}dCel*&Ed|Pzjg%MImoCq%EABA4ibOCY_#3Vx^ZnvP<Nxor1oxXKjccHZAMcU;_1Gj2uOP`+_^JIPCMoEKQ+po48vfu*I2GncU*o;Cd`Tk~I0{hMx5ZWFoi)mmY$V%w{fL6MGw@iRCtgn-<seAJljD5Qx8qeVz8a@f?1}<yXIR-IO048V7g7UvPLNkD(Y6uJtFh=v$kVe-R@H&v)#g0(sa>z$tU*>SJ)yPid&LCsJ!YoM8hBs$NLv*Jh*0CftFFxK9nzQlTKQ1j^#2w1HWj>Y)oJgt_o?m`r`zD{yui-_)l%2yz;=In$R;B#<a*jv*M<(fpssDZbGUD)m3_R4wus`zFEo>~Xxthoiqfu)=t__S0K-haecpPt*Wf`uQb3e4O={_KG0Cw+bL$m;-W%q$RFgIZ@Q!}x6;r~)$Ip2iR9YGgaHRScLk^f`5s3^9_z2<^mMO}ocBIN$A%Fj3I6>e<OmFr#VYU2MZCaRd^q$>ArK?!IYXN*pBy?~K&@Zrx&<s94Kqmx~{06yt54P_xk)A+0dO->w)_Rn;&^xeTYlrXa<s)UD5H|0ji78>eK?PhH=<JDYDK9YQ0gfE{Ag>5LY)wV~62MthFOB@ed?q|prAvIYRje#l4jY`wP?({~fT{Hnlbq*#eqv(#90>NfRww4?YU%?Xe{KM{1+==vkupKe<CLFW$825`_hUGxMhYg|G3IM04>fVl?N#r98D}eL;%PDXk01zmAa)d$Ih`_acXHGv98ltk(F5qQaHL_p=Op5^$%d7wY#%jO-1??Sm4A(Gc!B5+S)-Us7^I*7^ujIZ+cK4xA`~gwpBLh+&Z;Zs^0fi{v-cs}~t}UDhNU=o{$jPzV5i)idrN}G#7HCczL$Kw~q0Pw6hqhk|OvQi5m#u;U-8Lf}K3PT@kXX}y#sX+&?@dgN6Pd<@obfaNM$1{cw$_^L{y}itSB09vDvPnKflB*ArI+WK|C=zdhr?|8Nvg9MZQvI;h0KcQUyEGdGRm?>41s;7&`Y$0BEI;KJwMMJd8q}u(d_xlu8x09<Uosg?X@54@K@Jf-+%F^o|u{T&aPN_o<(F>;svI0e`Tm6?DxN}RBd9KFAs`oWCv1YWt6?$tFV`pLZQua6L-Dk4=L|V`wl5!C9>UiaO=mHIf}}fEyPOrvH3kqvIL|#+TDs#32uOSZ`9hccJ6Fj<v>j4cCV^vnYp{mESY?;{wmiHg*DTlMF1dM&RWQ!5L^R!_0Y>O7@VKvpeAenCAKf0$q-g7#+ILekdG|Fsy9(Nt0Wqt)mfd#YNg98hb?MF@SrNbkO}vXG0uSQ$)!!4dTm=z;a}JmLVfclzz{^qKxmvwzD^=gq}t0L7`q14TnEuH%l1oD7?C=Il9W7k*bExnsbiq)s^IYrzl$2Xeb3EK=XcK=$(DT@Z#l%Pc&v2+AWOh*o%=*3%D#CoTNtf~kuB5k`iZCd(kOUB@qk5FtJzaZ=VekB6+~ES$}H~dk_dpY`HzhSOrNMKREo!jKiA$-Hx<R${WfaeuDY;gMh#nG7gfVpLG9hD3SmQamnt+e3;I96v|w*Ng5Q6dAdTwO8La)!uwm{p+v)*4^J|jM%Ntr4UYegrPCmea6)jRj)JKOCSG=4x-}660W!uft6^e7K2`oX1>sy*CtxA`E{`Qtkr8fgyo1l;dMbGqF=n2MP^<Me?CD%$D6_~5fDdy9tVKAncS4d>DA#_PPrMyk)Pszg9uD)eh2biM4zqSo?nuI4#R#_v-c^z8$lQ7fXHaPYxRcEo*gXS(R$QzzYU1Tksc^kOGf3{K~_FB&}!rf1Hkn4tG5Y1=Kiww6VJD3=0%$7b($|Q>{Bh)H{#~JmANbsWB+)Gp3=5%n1MEg()R0y^a0+=Fqnfv{YMr!p-o{bQJ!XtHxPn4=6<plWOnfp#)&3)e^15f5oBSGkkXZfsuoLSGHs|{+)Jh5Ja<1V7!64MLu*8UiaScQ$+e8Pk&3H8E4EJ*N;v=1Ci;}h_NJ5#q3`hBb>IvoSqS8}<z$r|#QIluP<Qj>G}2AS-1(hsErR95_LG4&p~%q??4E|zIS8iR9%ba8D)&KyYL(icmM7@s!<FgSaP*?~$|91>Y`I04sF>V>6|rLHEvS6X<mm<Djd%4k3-G;D!g;%-e6z$&M$P0A%&l$*ZrB0*YENzcGrTO5a`>ko}v8#d{u`!j)CVu<Kzc!8YSr>GE>un($)ILKW=qn*Jy{X~-^hvoQ$L<`56`wgxOj3yJ!I8;D;y6xn1<+2riq^TyapL{mmMPcE|+Jw0_qYn6O*+>Udi9n$Bph%E#&T4KhZcpm=H!VFU_twG~)>C07Xr;}LeI4RR28KL1pFoWcoPY!5W}(B4?O6*<vVkpwQ&}{7BJ>$7o76Fma%@J;ige^|s+lrRe`ZG{6%={f7$WxWj56zPsT1Bto4^MnImvr~$eE#VeWe!$uew&5;@WaN%L%;(0p<MD0(JWsvq!@(lD97k8XrUUyc7E00>;KpRaak^vMo&ZwxV3$H?<L^k-$LaDL4xkcn>Fuc^AmFk`rCeX^t#T|90GNKUR9Ud-&f9oe-iy_27B_0rmJMrGNC(+8Fd;TABJ(8^OpHz7(4$_hIqK&hT@0p^gl^OWh71`B%0NXiGQ-@`;hjM?i!(u4FYd9+0Qt^gn<;<+cDNaCb(^CZiE^0j0?|;2CF+0Jj>il)5D52>tyIW(4nUHhxu#D9c_Q1q)MZB!mx1!r02v7@6w5PMa{4^nsWJj-<g7+fe(t7_E@i-82hanhWX;=}*XPaoeB`X1*IGltbOn6x=k(?R{#ZsC$}OH4CjK`2av9D;vEHL!3@>|E16zVcsR}oxt;K7$A*bP)_yTajVDA>R`EG27$+CvwA?|k~k1+U6`#?l_ghvPiJmnfcZX#7$ic_vI#eYJxv30qGJd$=khALu>%6WuJ~LB{g_v&Z&w`WRfyUlNplSNVRdrbb|5Ex#z&4+L>DD7^}AR@zt5@H#6$aCe}-`=2b(;Ir4z@bC?F3QFy_qu!in?1lQTY-e~cu;9Vvb!dZ31)<rm(70ZiTDt|rB+QAx0WhU}j25nR#gN$YYs%dzi8pzs(OIXIv&kjv!=;dDc#fE$uYsR7B-B4bCk$1U=?`;)a<yD&|ncPqba1JE&io8rEyTMcFI+fVW$wF(ewp!VbQa%I*L`=2yFs=1X5Q}6%&Fbce*{%uy340tmvF6&ol|7wXpH4#K~pE=}$h;3PuNBb(F{B;A`8}Zu?QMzB<(<`!|KK-tk*bcx1&v4%A0s;7qNSn*9FrsZ$uO6+k;wcY>&o1o+@8ac~oClHYZKgKHW~-vLAB__^I_9<uo3E4B;tx&Z87b5yZ^p1~oHz&F`e9x9AiWf202um=_qusG$@&<ALz9u3uM|Z4lrwBAC^*?8cr(qwqT@8yxEyuHQz4ZPyt%`Kr6zJY9s*ocgG9y`kUm<E?k!G*0=e5oX0KoJK|+#;s+CH}b3<HCU)O}%5P{<+`14$mWLCI-U`-^EKU5@%By44D(|&D#$-*A>{>&|!gD~JCTfk;DiIqi8&0U^cw>2RQvBpX-t@a?xPcA+~J94TgM=a6AT=u*8LI{hkO?yI7QjTajxE(CO;(3)?Le1nPIR%#{P=lPUWG>pSwvITurum_Zdmxr$E_I=hSxE}Da#r${MHVz@3;VR2ebHE5gWKC`X-_C5fWD$8_{jKZ;ZyicOvrlb=6EX%xdmHV_-CIV&5Ot5UScwomFEb<1%vk9?9KKzkxc<ML@~$*cQA;f^ha~M6;k;HpF#mGC@hlEFb@!o2S=4TrQ*DT2YY)k@=+m75Y4OfByFM^&2YiG&!JjgGy}xRWzSub<Pno{*)|!K{s4q5M=~e4etfJ3@=TH7{5mbUf?Xe7HE^iYw9yoX69X*ruC+Umd`F;|?UmVMn8Wg3gl}knNU$>GA4hnln^iX&Zed=%ZdVu2XGA=Cz1ezx%*_~^Ke*ktF7P^Nx*wPQKT^{m)^NFK{{-2Q<ks#gb;G}rG(gNc-SEZPu9hGHefxq-H-Fs&6sPZY+A*UTHGAt|i=6uCRIIx2fNYsxTgh=<Xy%u>8^nl$ud&&;y$RT3GDajLv><|8geZDCagro~X=+Uxyn#-RDjDl+h$p{~FQ8z~>arxizx*SDbR>n$<{Ig*FRo%JqE|2WFPNaq1@a3%IeXFY<jZ10oTRm|S{%?3TR>RWw$LHmMXu0%wMJ`a)yOQWk|}HNq>axPh55s)^;c+>i#V1Z@Ff$a#;Gq&rQ8Jk){<wvM$u{)72HZQPoy`A%1eBl2M88AVOV=`1Dk{FKr^0Pi*2Vob0sDT#}KFtD`ZO34u9pW_eRCuh!(Ty&^csW#q%(cOlS5;M268dV#g7yA|l4#6W|Wwoi4+g`KVK*tDQU<(t}KFnNL>a#QmY~%9`?4r8}!V`33TOzy1SyQ8@M+fefATI$z?b+aNwg7>_s<Uz-a$j10`VKfU*mInDXxVswb<T0{DteQ6yA;<ginZ{pgh7H&CXIET}xw_2%wgCrg-#x=jpOIx?CS3`t5c!D|As99O%GlRTfoC6huTd4TEEs)c4B;Tw3-5VZds{no?#70AA4BO7_Y5*H>pt?&r1<i{xqG{TLCjXk9GUjG7z#vUzYtP3=sM|>AK${26i3v<Z7e(vO_C#?N6;L(_H@mqQcLWbGWPk=T^Y%QjZpe0uHPO#W;>jl(Aha5?xY-Ooo&=(x(C0`nLlRy@%mrEN{bRO5GXrW`=rskw@QZeR-OHGki^QFb*^6Fc1I;{8+8JgD&{BBYO3yJp971oqm+9dr7smfcY{n~5aWYqojEF80l+#oME=>uLl~^Eb>x!KT$U6Xru(yar^)O3F0U>yUkwh%}4Bj4dxT4NGu)0f%<#xxKZbQrP(n|`p?<Kd2g|x@#vrbQ|Q2PVXk^H^WlnQuS2fureb$!tQGHEBFr%z#_X0lV#Dz3|7ly()RgjWS9_)Dl&1J>s@43k#`_Sg%O|C^K`-w1C<WH^Z$TpAuNDMYG3H=Uv+q)<x)=A{cF0(%H%gf|QYH9r0jGq4qk#ib=?<*lwcJ-y3up!I<0PGJH^_r%c-2IGjc;yHU3o31+X*dic4cQN!?v;~#ylr{hgNucm&>=>uJg0D?xHX2yK4LnxRbH}N4VDq92Z-<foN*F(!VC$rLSDP-mU(9kkxG7;f`kHY&Y`Y{7hi|<}qY0hINaX5j2C17sU4>`$*YFZIBzxbjG4NmaT;Ev8UZ(@A+Q6)i=@TPHIaDd=q@`>(jp`prq?swe4JfT9<S2b5{1DJW5XY+dO=93~-q9oLsDY<@*by@ApH5w-oE@bKS~I2liUT_oATs*8gN%C<fLho*>h>nIB`#OWtZD+C;uNhzoW99E9FgHdeUsm(k=QS*=TG)gpfc%SU2|A$1j0xpEX4Cqg0r2$-!Y^<!kbi3e7Fn%+aEn0WhJ}Ff->)|aJ6Om_iY}7DX1#tC^Mj+2iNJqr6!SNdoxHOF*Olj>I|f(P)=m-N31MRcAbAccX;9Xxi`9-{uXUX1aaIX<*X~aGWkoCMaWix@Z#?bJDtRqUCsx6^4b_g<<^%dcU#39MTISW)|*~!_^HOU(KpDb!OY(=U?(Po?9+mu%GAQ8Pf(i^YukA@P5=a=k>V=5NIuM#^B`~CRCu(l2p<ocA_$o46E&o_0^MG(2<nLeK6`a^Go3+yaT)`E;MOx_-eWQpuy<Gp?nZuox*upZe4bmKoW83yixIy62h+{Z{KgV9TU`R>(c-80e5gD_2I-3M+Z$rafs0*=$d<YnQ?ye_fRDlU&S_JDEL?8L_7Ec`^6!Q4ToR>;xljTG>WvYz??Qfd$~5?Rbn$vf@T<Lx@xvX&LmiB5HU{;6Hqzpdwu;)|U5QLE+2~ic0#*3m-81z{jb&;Ia}?p4yikDRd<FysYWAMcduXE9sIT_H^G$T4WIN!}3EOe1?*5`?#x=p_9b4hYHJOLr#Pje8bXk-HG;GSCnJeOm(QF@^tGsGX{6t)IRzDjN+j(uw35J0r4>%NbA*MUHFX!*bD^TDB{6|89=KmTuabc7(?#~!9yG#40r0>IGE0!S-f~@5P6F@KSY`GT*E(dR}XU($+jSFA{69%j#az0hP(0>87#=6AuoDor{X20w?t)29RSXA}eF@CFf^<vH`?5c!1f(y*z0Jno`evRSX-@u@&3dUM+S<H(Ar`GA9QgrCaBm@2Y>}cOpErzVOM>15cYwA0uSfSp!PMC3vs7@e-iu38pF8RP526)g)NXB}VvhbFSvNMhXjQ$XR&oA?c#hmE<k;@_1Ck|~`rn?WyL_{?T(x7%yp`|$qASeTY^3vnvHPaWvvK<H-9(~U7_x)AD8T2urRNYgPR4L`;pI~iX!FdjH{82+eUnulPFYO4$U|;Dq+1FeDQ-h`k5;I8A>~t}+p-}-{p}?CARnZN&C45qBWY764{gNurS6Co~ae^ho5*pohg51LkTq)@;i_&gcbV~05)wBNaNEk1q^h}&P?h^AdqTFzvaYP}b-w9Mvfq)4?bBNNYAxAZlhk#@Q&rbd!vh{KFRn(*u@PC<%N7X(z7#H@V?WI`Nh6Uxq$Z*v-BXga?-~%m3nAx>TLu|sJ<Km}r?R)Bt&*ERAsf+7dy%-)DvvG|a{@G(QEb9?Ge@<-uQ6B=N;NXhWcmF&AIAC1#CkEUeDe{2bjkp94Ar7|EThW0eYchImKEjWt50rTW8wsyI+$jv@We_VY2Etl3w?+7RY#m>}6eFJ?{=erwWtIUsv!za$xL4~*&*xXFd`~80yGFbyHj`#EG9t84CeE@Gdu(s&WPgA8?rBHpBQGi*9zNt~oVWprCB^3ob*$ge2@PMgIf@U``^9uuZpgEuQzm1Nte+4YtRF<QY!^h2^oxuxUaK;?aAFLFPuKd|9|h*Y^%;H>A#D<}zM7b2j&X$97<K$MJ<+N0Lz5{DU&OQ`Txoj4BnUihE3NZKJZW^L0XU6P9;9oezl2-$btL&oR>-G2vOWaAa5xvl1x8-Rck~&qO+H|J=y<f0GU^1R&V4lNT{b8Z;0IRK`5bB^yh+IPdQU=@ewKTG*u4~f;8G4YSHt#;Mc_vFL9D*<&Wt;fA}|)Ja*_S71Tj=Q2hM_tOM!WN>G{f#cd!AOLQewsdLtV3vC(-3f;-~S;}J)4l5UTdc<`y{Gs6X!rE~jAq3{#iBGIcfHp883;xJNmN^)I5BBlHLBcx%%=}%Dt;Zv<u;1X`zwc&76{2L?E)Hy@$o}uWzH}MLtnDgn_5&j{v>+3ElPT>hbdn7AOeBa=)0~_6)StM*^?qU@O+fOEamn>Q$dZ03EL~F>hOQ-v+X;^IRvtNj)h3z4m-llsKu-J#|M?Qx{(tW21tyH*kzUN814Ra9K41~CiuqNWY5Td#g30EwGvo#;jljwF^RoM?Tv9D3}cw`5OVKt+vUD7n4;25)%4{Tn|6BZDTK6_Yu@)}^|GI-i~=fSCK97kQLkXe6yn!mT_Vt!|xBS&r}y-zg1IZe8GrWSXEi}G2=#FTKppj4bqQYgj?uGv204~=JWY?I_rjL7XQRss21(YT=?t`W)siUt`}3<v0?Il?_bQIv#1TIenVtNE?&yV%gXkr!>CHAm&yb+;$I@Z-(-!vr5RH5k<iU^hiJQg$+Y$%!10Y5C*xK?KFB>siI4aqzz_lOHy-GFSlwZE%zM&rP6$lr-i2(=P8C5@k1MnT-}~wSJ5Ca0=L3vBSNe7EGA*6l(Q)9XWdn{9uWLOSzIT7~m7*{V71`Tg`Z)f*%Ae5~?=vRviByGxmDu_hokzeD$F#M?FvvZXFB`Iw@BkS$i_B5x4=gd3aL`Bw!0NHk9xt1lJWJ6lQ|FI#VFoYOHZ5iq{pJ9M!Iv)TGCyqrIs)(h3n=gB-G}@~gv(!VX`WEmr(S$EL=sIh%5q?z@LQyu;^i!vh140qC)Mb1G!1j3tKPvII+H7$3c0Y_rW6_)y3~nF@)5a{NwbwRsye-dOe#eMawNOyzx3$j8wE5GivzEMvJ>T7_C>&L(xtjI0_l#zQV~aZNUD@YHz23C~vqy+`^MhuhGLFl@EC!qi`|u*0M%QXnqwv7`WfDB$$38%7eyV##f?7$<L!f7bW;{15?ioE|gSmt%!bX?;(t2C4X5YPU*0?7bg@K9_MNOCU_s)G|EbB(x2H0_^6p(p2sbvr5wsc8nf2Nx{T3a4z<`0%ZXx9jk~$!YEo6i8ck-+X4it7+)DE<MKkD1RygX0vL89;``EbhAD{OKB5QW#o}_`JP!)AU~5pxNFf`*knvI{!T0KROJ`^UG7rpvP&69wt(h8-%1`<Hm7S6b)6kKM>eJeO*jC2qN~_L@ab*md8=;JD%zAkO@|d!<gLY(mt!DGy!8D2NN3R|25|3Nnnr(wZd%nO<_Ozwxi!ah_vYe=*2NRVOQGs{*QQXqk^27~Ua%K4rYgwsPKv~ZDK<lX0&)wn)tr;ciI;;5V#fEBeeu@X?V0w+xDxNnZ%T~}(4#I56>ltYFOLnUFX}+7&!e6j{eM11hdb|if8-5=(MOT`ZJX1EzcBPjjq>4qVMU`cQ>2XY^s3dq>KFVLQW5&<`<PqLg3FdR>0Qmil9%*giG;>Trg+$BvgO}dpztO%g|01%VBK>i%YZFvFK%{F%I0ct#aD~vK4k8)w%`j-j*-8__Io+cbbh-A|4c_(dP&ujn5;BjzsJpR^?aCJXY^%*^=>wT4^s~r72-6*Q)<d=LWGjlW0u~NL_oYs7wb2pEM@dKb)@Ji1&Ir(fRg9!%i4b{wjGU;>)~*FkchIk$U>RzhB*G->U?;CvkPv|%xp|Fg56HpWAk48@Dk#zC%ytNcFkpy%nPW56Lc}{aCLsQurtl`Hro%{LS$xkug^=KE_!6=!XgbL*Zg`}1+{m9PTc=4lre?8u3{HJz?FPVLS5^)ghwE`Zr@VBsFb;ne7!lRd|4p;U5bp=L&NK+j?8FTI%o^8lY#q3!#P2KX^0Skmi5Q<<cu?t9R^p!asm(L4L(bSNsMu`VC|(pMK#wm+krD7DTHV&B=u#Ga`|Fh1u&kTau)HQc1Q$F|&Bvm^#HZPRdF%zX<?a)U`S^l<<9GN)09@O}6+lkESDKi)=e6VjhxHK&HLklCy*R||e1T#d3xQ+UG=Y@RLOXYw9R#(2{pc?&#pmD@%ckCiiFNVgqqOi*KEQ|UOcXLAHP%G1&KNO1YrMmS9@a&@$BYTUp=9;kMTCXI<|cmDL71R9Tc{Rc*Llj=_c5<A9!c^#MQ3Ep7$6mD+Oj&s*=5XYW>%!{5H=Nh;PQN5m)pd@tDX|*Lm|;&qi@=mc~~4iu$04@dSPZ+b81%0Yb(hn@0WlU?wnPn1afh(4Pt}6?Yoq~RUZSNVck~zRvCtOg+<qq+0B}Ahjh#ankMF)#Q|m4ntnSMnvSeTpoF(G&!ypI2_b7l1dEpgQM~<yj<$*zp?8!&s-Gzq`ouYd;R<>(@ATWXP^V>(UAs8LtW)ntCau+ci=SDsHp<HGHOi(@?dI7&)j|hGHEIFy<xm%*;S+DQqg?BvJ<)`eOBlO>*N+C$S7+4QStM3s&l(VdCIB4dmlpi=wYS~{Hmn`^g7#oXBPX848a{4#!N4*9h2JIJ%46AS;~2<}3-!CBgqx{1A<WeLv5K*kZOr+s`^wZ47h_TtsVe_U>H&DrHYfO7cl<~6uZT-g$c>hK90mpX2Wru<>aZxe+mb|fC-mg^hEy)@O7<|c&CZHd=x14*9|7J1lRz=eb~qLcuZ;60&dlHzSv<mwEn_gy%NbJ{Fl1}z5O6Kb6}~hoWuJ^{oYbHnIDAuwaA8{fyqerFLAz8lEjH$00YwY0n`AtpLJCBhS9n%V&;CnwJl&CpX{t_>wV2q_@%aT!@OM9;V>ZpltKw6JOv3e0JG559w3$h!0)Q3ZP?|2~>{Jv@;hOv1ETTMFA4Vpl{{_pM8YS7`9D;`l*|`=6Vq>MQg|nF*O~G9iZs4=g_3Cy)dK6Bu4q^O&;);O``bmHl-ECktp1F4&OFvARjiD2YaMK`Dobivk^l}F%=wQC|3nbVv3+=z1$SkV;$*)U^t7WKA48m2Hg|&XN8&(IJ3|)t%fzl@5rHd+^uS$3nx?2Y_QxKP=p!}x^{~ORKM2ePG_2gqM4gjSI3}dc^rR`W=dpXf$`b2UQed@>(JB3dcnZIZU>S@1!pBeQ@CRpLL5JL5=tP;L23|ZSAv`<jLYs*Xm^pvCs0-34-X(KL(C8JK@Si5n@Lju~FDP&xDEKtMdUJ>Kt0z4Yme%b5t37viMX}B6~9=pT@o!9jvAm{00YU=`g;s3Pa#A0RaS^cikk*`$h+6a1Ym3Z;`WK9KrjoXx>W0>c4ZG`DuXA<N~w0Lzl@<6otxH1E)m}8aGUdL@SmGQP~1f-Vey6jxa%~u#Das^#LAP%ZvZ8>1dhDMek|FdhDcfz<Hd}(FTxkY0&Z!mB}40s4%yGt{tbf(iMQ0|V2kH(<!e(xb{*@S$a)kKcKG{G)39u&)y#`XfG!@xovDW<#wP{6&8B83xutu>(GiV4Hzr->cU2f#V(sJ2snB0&20v@HwfS)KL#dX{$%+S|%~Y;Ir`gQo&SDW~tPQcg5euAA3&%49xG!_uIMl2*$r?99+IU?Pj8!+P;XF+-Lk_itHZc2G+fvG2|#3CDdr%2I`vbkmoV#eiy6AJEs!5eTFPgEy3ojKf-CQkwcbI@wQ$BjnqQLyVyK{ZImw>PCEhxTYUtSv(zqewH~W=bRMtYOOrXU$PC4JERIDl+qHx?9A}a;OY6c*z6h*-eN?iuqO7JdgBl|VfU|HgdTn~%=2x*E|Rm6*;XTB-X&>|*y&KE;ncwvxS|UV%iSg{GAKutfq-BqN?=yb_!yGQPrfUY11i4&$`}wbee2(bT6-s#mIKAdlva~oe-Ikaciqhv!;B|>8e*oAJIzkh{nYW87wql|8_8u-W!669Q_-^}W_!t1Ng<`*(~6Ub1Y9-%h(LE{lWaWHVfUVtB=i&puwXzt4$YcLA&3YSQo|}R5|kd2dU~0B;%%jyrSD%Z(dN8KLrcP#1<A7_-9><9>R>PI=vx5`1Sar&Sh>XL+EG{Yv{i^3ZkQMvt&f=?BJ_%Od&QYNF)B8l&O`;W&p)Dq5b=v_m5(+Hd|UIS$^Sz@my8A}+N#1eunMT|!HdunYP{{|u<>E)O*(#m#DuR)f3V*D57y`#+()FKGhZyG8{`U*o>*4jq8gFsHciQ%mDPnA+CY`Q3?sI@dLtbyc;T7;NhiOh;k&Ko_vPCY|NWFGE+aa)d9$epoQ7LiAjbS0`F<;XoBye~KtsS(fNYyC3a&xHnf1%yYr3onBs@~ySXhv<vwsDZ1>6FR-_4uILtv_xyh|yWR(<_0bJ4rE40VsSlxYWAW!@tK<b6pDP;X{yNr^%GgcVkdxt;r$@6kInZUmT2_$@$Ni49_(KmPy`rvS-~2%QC#QWqDaSjm3)g$01{MC*Ov=d;nSL#Xq_PAj;YfF>rY7p4xKBg9CJ8D?9}3Vm~t0i+wYwh}Nk8iD1s|DtDLK|+oE|Ge>aT~=ubD;q(`R77qe!;D+jF)FCZ0XLz!ivkoUKqML0ilQf@m^-J<jwnM~h@_;Bk8DPbW4QfgrX$7#1>eUvZ==)4tCl)8j7Dd{7Z=(cWkFi0Z{}@aompV5GOLbvhP2BK)O1u!HdV%}pvFL6XA3O_ZjmH&9RLa*&xkVq0r>Px+$&gl;x)k_<4yHpKoFLJmhwZvNLO&U6yl1D83V>jBqtU#Tb!@A;Qp)~oH0-d_5km0YHW}_yW_pTHmfWk$T!Mgn1QipBkpOQ{0+fc0Q;OAiA`B055q7~=J24iL5+g%q69*3XQHA5U(#X`Ekj#CX%$`xSp#Xc>mwVO%E0K*oA=4(tn6uS)`4O|-QxKF=6JPI@Gi$a<`C&`n)|Rwl(1?kt*MG{cPlV$HbVZn+sOUo=2unzorWok!rd8yK=b%ts3YH%Eh<3mQnbjG#s6aG+*sfb5Xv~cH^Oa{i+PASP-OsLYQwQ1s%BC{$iRUkShN2~AK+)YF<=v&tizoQcjVkq;vC**b&jLAVL?!!TeA82K}U7<kEYcd1=DtoB%YY<RtDX6&1cmt9A5IbpPVy1ObpyZq~^|1OzR3uFov$cLd%ch>>{ESsHZgk=E#6WhI|HXD&ks=PcXMc*Fft90#m;)mcf}H-6HXCv<?Cpd{`Rj_O746Fn8-HW;8eMO^1<G%w)8yru2lDAYaD?Oss|1+H$2FQPy+gP<sQX=9lUeuWY^a_mVkX_=y49v821<bhU@~q<bTJWXw0^`;{LxeHMG)z2K3{Fb&A}4Q3rtJoB{X{Ic_C!bo|6A7!}H>SNG$g_4ZkOv9v6)1VhNL!+N3*L*l^Si48R$ggN;M*}dVbJCf&id<NR^gy6drEg16YBUVcByQ1%gQbu)WSDkfbPLSBJgP<h+iDVntf;_bk`RH8*~zLOYv&@<n>O6k<WD^6@e9lI7@>;cEfgd%=##;H%rnQ;7TLPeBV;jt=@^bBi<lnCb2uIq*sKh(UnZsLgU!cHEvK;wIc1Gxhp~?vhE>X?X!W{xJzH}=TctOppu!$c=VHMH{M5D`aW73`)IwWa&#!yc+SFFz0&=d{a+8r_ayf1_{&`GpSkL;Tz{reca;sqTAEY&JxK-9Au<VpEyN;@TNEZZmlD^3ij)W0bvrT5LpbttOToO^6hw>V$Wwg#$1A|c2c`0d2^?G%~$Et3pK@P60*}7PGE*G+$l_y{=T`Hwe6$`@&uK1#%w2{jiDAWo4H6Rw^tEjypy}DcJ!GO&?9%R^mRAYsZ&+V?x2Ll6A_WGO}ryj^fTeo^a3NzLK$>laE(0XPVI=?WNy`lCFq_u0ixxnA%g7SA(KX8$yyiKu%|GSq1j(5M>S_n(2fFf4pbyf4ESJ?l?R1Qt{4~yMVEaJw{T|Z_NMZ|zYsZH{Ii>aJB$()fxrqS0OPuQBx3;|()&nIDu^!R0VyxufA7134Kr-9q0dqG7Lo?1y8z->N2KdK6as(#Wv&+a;x#8`>82D%x9k_=nEJ7J(jdg0i-#ccjf{dvznC;;@IUplD}5E#^wCdOUOhCK7>^nvGc-?7(q;gS(Q^aSX&s2k_#8;iAneP%5*6@-VjXRL#N6T?O{rc;!Y$IT(|>V46_I8N5ORb|yox(+7&kn!*Xk+%(DZAcIR*U3MWH2m9HNWB#oHXHLIK$jq;$@R=_fi{*T_wbS$tFofgR&pzwM9Nh}^?i>)!{V3$1hQ+%a`h#hY*tw+J?{d-Gk8ywwz-X@A}Tqat1|Jo3-S7fC-luiknYiV@fuOHxf^Y_UwG|6G#Wf8Jv53%vX)4aj@dxTwST^j&uDu7o1_i)h8u6xl0a~G$=ii|R7G}Y>|yOz?sl6uOez=qtQMIKCcJBUhi8Jo6_&P{#Gt%+gMcYkS|>CRa$=opfKsyh#<e7g4=1YMGmv@oK7e{9ti$2gG@P-?abSUtKj^ZLfg|Y02Y?ouF>1%nL5Wnd&|3Ji>(EdniHo>sZsUCn?{+JfYB}iw5DT-YTCsc_h$;A4jq;-7R(nM>UVHvZVo!8AM7rmY<HJ=$>Jw7K_rVGDB!HrRufZz^)g&15QYL0G)$`=i0${ThqckQ)2Nb<BTsrtDT>N0(a+3&9yStu~%<mtRS*Ll<Iuyblk%`KJQ6~J5;9b6$=rv0a@>gTh?meZ@_M`I$mh(6)6&P~gB2Spb1RdShNZH4!O&zLQnr%H7Sq7zA%Lujin4nLPJ0~4tw$n_<rrTb?56ql8RV9Rqp&_~F9y3}ExC%ao83N>qO*E0-By;Vn7s3sJ2@)r@k>WE%<nK%DP$Xrrk;EY=YpY+c89JY_Zhk^Oh#2?xTW=$vOggL0h$ofu)r73i{yf~fgGjNE`HOEwP$EWRh0*aobL)^<uFFGj(102u+#IQlsqYPsI=R%Uh`vl)2!0=InlOLnVv5Eb>0o@X@QD5Jce%+ltO~de>bqh^I!L$~Otv;cTMc!zzRznI+9|XF+y1vXvWn1s!vOPkz`Kh)E##Z3ZqmA=&%zHxEE`erVj22KDBg*1!AXLt_TTL+(a4K2ub_9pkW)sU`n)TJ2Va!UI4?$k&0>qXqcSPA+_<fYJc{hePNv;9&7f<PA>5Q!NKl~THMI}h;zjxsHNTQCi@c=;FI+U5?$H*J2=TOPzp{Z3_a?%e3qghX5S~KeMX8}+d(%T882~jv%@Z}?OroJZJt4t8oslAE0;2CkkV;8j7t>vs5t^!tioku$%0sc908AADdu55z$nK@-+AxUy<k^+qT>b3Zt4}kh$Im7eJ_7rIi1Psj>F{9Od9SK(7Qk(IZ*sJED>2{o_*GAHQS<2sr^1j#cJf^p=~~lXLtQ0495Sikem*d|@GnO-SJloGlGf?}34x+Ea)lam=Sm$E3=zq|zp8R=mY3eS>vg<IZ3t>;65nw|5+7`AT<H!2!w3LlAuP}>(q`;oI|dHa<QwJ7g4Ca3a_hgA$*#~x00KdkfqbI=tX`^sbaWfH+O3ORYa0ku*!N<BVX;!CZRybHU25@yd4$PO53)yzBx72NJ}T?t7FyGlT`YB#3AP*<uKCI|=m)W-<)DysO|}NJZ|Gssox6bpb=_#g_~m%s`A`lI2)$fJ?AJql*zS}%tCSiU66m5ZQLVEnjB8`GLp&Yf)#KVT=gvKhaNEJ*)I-CJWIP{9BqG-CGANJ@Oo;{p!6_WJ#2jtzNsyIYRoq=^!UKVHzH-h8f+9H~ZkS1HeC(mwF$uD{d@0-}CXI^@7`?!l4SoPK*EQMt<w;@<PQq;hEAnGC4s%bRSXHb54U}EwQ+<;D>{E<h`VH!rcNhou+icX=B5|E6Oh0g{op~f^8(A})^2l;@*0P+}Vajp4E+t@vz+zoEMBbrR`B4BGnkCxjbp?b@^bI;TU^#;w^>!zdS@3{e?>Q1aTC&9V?#WIb<?qmk0GHp)gbCJ$y8>Rk`5fKf-zK?*JPhBmsnn2QIbP&NaUJzSOM?j^NXbSe_SQN9y2!y3BRPqOtJKs#_RZ6>^$rToD6Vn>E<Mj|0Z_h46`TE>_-xwX&&i~l$~)VLLHq#Vf56hZ&zz4f>bVFsFK6SP5+b}l3J3>$aVT_Jhu^3g=6R78kD<$ZwcSg2ZKNF|9A&kPpm-#yCr7j`ZCJ{z6HFTC1Xfm_i8&vCF*TyKtSqWFb-QMhgjPBlErewK=NlB{Qc)eKg(chUz$6k>v01xH2;tFBX?=4HvAm`+**&XH-gK>{sy`ZN&b?Qv!=2agu3>I)mNRB{RS^LauzMZJeO*MzyK1O{ylxLPR`AWQ2pT^XBwT;HPFX5*m!>8-YhmO>m4*smYASQ8exUV&TR&m5s<Eo!!NNF{f;p0bM5obvJm1u#mMi-o-S8#v^jVN&ewHB1yK%vbfaFCAh83l)fz`RYdr(Z#PTEe<Mw#vT@kohxOTp}?uvUV{seIl_+Ji8ZHef{*Tafucm9~LeZriI7SS18?20UKGYfN}54|k6dfEa0=1KYne_WGa_atIM2H@sN4X?v%ok|%3ZhAwIA3)L_>iGcNDrr~(ou7?7hp|Ai_xYkbRr8Bsi$S`w~#~`w@fJf33IkW@>7o~Eo6YPj*Z#@hoMvQ>f%Y$N6vES9eWqS(r1${0+Kdbrj&9;rtO~4psdujCYktdI?x1-d=%M(JSwePBxCS@<eG<N$&lnR(}ND1%b-#mMQNwsOOAF7dgBmNv9VzgHf0wXOJ<(Iq99P$$*&47euDcHnS!D+O{3s?$@m2Y?YQh0g*00%JFHi)!LZ60H!M~)@r0IxndtIT&k{DX?CU7&fSR^#5?c5R$;C#IC8Xx!b#%=aD(iki-@xpxWig9(=gHZ@SgSi*s?@D1Y|e=4-0gq{!sxQja^zc7N%C|mW31Kt)*tMwL7e!{uc?y8E>im?)X;?RG8<=(8Mhm7-xAZ6+5TL)`$h=rsb5Gy6^L<E@jA%?#2Ta9w*$)WfVh4kV~nJYrY;Nlcbx6gr)!216?VAM8>zR_5Y%F(1PAwBd;gZyz`n;ySt2``0fNMyo#gMv0f!K&IEZA`<qQ1*9O-Kwci_Pza6dG7fnwDNRn#8d<R?6dT5(by7addsh3BCl$|O{W>raw}%Ymw%+pw4_|(qY&J1f`XEKUbb2B!k;Q0XPO0Nv%PP&y9<pt1HU)@`e2@B8wO4jSx?_nKWzmhy<HE+GzRRcb%4DzMGY39@OrpZi>|bl5us{2He&w?Qx$^B!=0sjeANR;0|nveQlP&HJxIhT0!*>3lqpl8Mmr*t=D2b_!w>SX{;@3^F=s;4UFJ9l_AF%V<>|{RHMkQP&V9QdN)k(g(MK}E2r6PnJFXL8@Ww_&7KtdAlnP9&pz6Dig^1SQQeCu$14My6NAnVv!J!iZe|Bs8+6NA60}y}wPPHqhZQHiYkQRZfTo_5wP`=*Em}B0+stzrl^OBray9wgaaPw_1EsNU6T0qJN5it9mp%;naDE67XXH_VmT>Sc;+-7`z&*SPBF<!n<g0{A5%Cwr%CJINTrMTq2n1zh50Sen+=VUO%5<D>H&dbp*!B1Jyig6nPK7dlGWn&`oU1H0K9c8VH#fhfIEKB33qu^z5JL&Ug7A-SEE%sV)t($x}{o)3LtKjdQ91?4Q&7@)Npm3TY7juuA>q)mgv;dg0|Ma42kQbY+vg=WZVhPe8^p*rbolIIPTTMXmcPS#{pLx-n`>3fa>#ICC=H84*NFZT*{V}Hyp-o$k;j{juyo5P@9}!m@2BGp;U2|R>ptesu8&ElHp4l<cgf`gob0R1QsH`m0u=TSxgVhm0JnleUnFx1b#NW^pA$b#K6_#A5MkpLr!{|kW&O#1;#MW)l+?aS5Qam5ZhgV)t0tvJ_TIzT2LWVRXYB-WaYI_Y)B%#Em&tmoTX!cgE)0NQG{9<)mL@7ZhriWEyv#}8ic5L}hN>l$TmbeadT^EaUmjN4ajPXPB^jaIJS=dMV8m#8;K{r~oyjp*36RH%E+eL={;3DEosG=&Q88o^u?V-}azdK{z(2SKZ6FW=NAo;4*IvRt#Ez8I8OW%`9Zf<C^qWQm-*hdG3g=zE1j|se2w6<IvBmFR9twGLwZ2&5&@%`K9fX0mQuzYU(`>L<MN*7_^Gz^44riSaVVX77L3dGj+`DljGpk1FPlU~35MIE$Zo(hbZ^=KjFlc*GV3;!}0MLt#7opmjMt&Ty!qL>vJTGRsC5#8^sxnNc-GrAgCFg(b#%t12a3PH8?TPTen@2_6WhAs}#kDa4MyB=Fawc17k3qiY33Oe%V^ul+dmTiB+%HJglM!Sh2JZki_`<v@ehyfr}^Lq=f;!UWir35~&DWcNHhzGr+8!vExz({RM$=md|^zXqGDRzgp2LlnsDABda3<!vPSj9L2!kH*60VlW$I&<kI&;Iimv-jCaShHS75JgUDOUb=}Bo=C89R>~Dhr)XNTPWsEFhVa8xZ*<TgsWcoh$jT<juc7J-@!!L)?2a&i$_Rs>Kqlx*lZ7)Zgs{tt=xf)I1IEo25Ge=yta;KX^cdYTQu5d@HV{Q<_EMb#Q?%x?Q%DgD#*tc9C3?d$tuKvC!QRo;9JcE%lX6H(X~$jE-exEW@TPT4fIy9qHI^6TTdR1A;!rlpl{emL>^>Y?<8ABZE;Z6)1BccOxBjpVbt=;E_Uga(d!tZ(Z`z=S?@4XvxMV8AW<MO?FrL&V+r3lW!_&k)r`xCdV{5bUu*K|X(20Gz1Mss1kdg`=U2Qg_*;cfnWS<ArZ7U5(Lo}T4}*i8`nQZO&1o)!hCX;D6XAyfV!+)lc1NB=U8U(j?+)Qpa7EumQw6qj1|~)1X=|Z~^>~-(8@zgS9qHb=LrY#GNcR3;EQOAwK}@Dd)42eX`hyhk7&M(Ng&6iu*aPp6)lab?bLhOXPA!XGLXC$2S#z_RJ9t<W6Hg50C9n~<_tgcdM?8W@>AAgM|C%5v4RSVig4pHNR|z0i#yKV;Un>50VB#w1_<fcSc0$C~WJe=Dcs=dgO8juD1dyK=07oIsu$~&O)mLK6k6lVr3cr<k0Erc(YNMr48Q_dPhwieozN$?<a8g#h*j)ypQUk~tfa^<LyN`snEX-p)a4c@AHU<%WkIvBR_Vbx19E}T+P?Ixja>EA#k&Lu1NSUU<4_<f2np2KVt-fQJpho4?<s-+pXh0j*Of0iG#wMVkiR#i|kQ67=o;mRU$gqww!kX5$3;WEd#mr3k7_<zh^El)*L5t?j>is@;6szcK<D}q71O)NG0=5c8f{X-U_3PGBtnj=<Hq8dRC>OAZ?&ke4|L_#Hf{~dnj$})th$DM1!3Ss1*_Lv|oA+NMmYK89FM^4{U=KC{!(b-+qcei0wE%mal{4J<GyIeHY5z|@&C(=<4a3BIYDiPgWPl;1^FxKXmHll;afMDkoQJ*hp;cLoq?Kx{sCcYgSJH=jYcfiURGa#is-SFFE5@ZEVj;UI5Ilg3YF9EbG(}aocd65XMnt6ou!0C!kzTBgI&z2Kc9lVl#ds8+5WE1`7s0@MDmU2aagsJ%Nv_4*i6_}c%S^E!De&hhV!=+ZYyls5YDwMwV-t!>A_kX!w$w}LM}Xk!z%<NOH3}3XgA9t&osi|>y-<jb4_)f@wEmj-G%;TXi<8F>zFlW?st@cVguN#W9^=vBm$LzN{>0e~!VvDXyMOXd(utlrr#Cc8eewqXs4d)qY~tVQb;m+W|IO0CZ`S1CI%;Bp54OlBh7PZujFE+N$}F_J^tZXj0K4aAa!z?7E(q@%h2`E{J_D)XKCvQZ14u77Wwn4BWx#6%5JPod+p>(YjSr`Ex@?sO!JD;XfDuIGTKRtKf$mitl~jA@rlD+mlK)cxdRC)>OxVsg%YEY;_KnQNg=uRZrdbB*7r4jV5D~N#pRmm)Pbu^T0%{iNL-!9N%9-j)UWU5({Hk$hxhr9bF!ZVg%lpD-{uDU3$$<nc3E?P!Q%8N|cYFZI3Z3kEL4x9wn15-qNgID~iu`!uY<Qt*?yjVTkm`Q)%HJ#gImhn!k*`(<Y*x%QjDWVV8Od#VvATrS+bcdfsL3nQWL_q&Gw8N}`+9xJ{pC+_O&9C3zIuSgEc(iDUzG5-CfNi#1Q%t3KLA*T`x>#XZD!4YJMx=Z_YE=2h#6WO-$uu96l62rwV1WcOjy38V@n>Hi-0*hj>Zs8C3sPh>Z)0;JEK}iB!O|WDFnhy{y-Gt;Yag)K>X+<$Apanj(!d9HqSGJ#$qUQ^hHr%(4Q@al@~2YmgM@i2AgvgjVX$+cYd1!Z_4r5=qZFk1qTDFlJput;BbmM=!I+H3e3Kc$HdCUvA7p2E<l_3plP18-um?)tkFV;rr>~$bak+tx0Feylp>?t5JMOE{upD7xiKaLrva$}vH`BQGVyzA!ZKp4aae3Zcd7m>5FikTW=V&Pkc?>pf$n8oA?V!_zRKw4hfe9^u0E(MkcB7t%`YFcKk@UieC7v2<gKadyyk5UWbwYRSAVfUpo}v`n$0*NYy-lWAXQb+#F!rqV?u~YniAv?%jGjycS>C3VsDwXVOLd=A}%U&@o?z{nn+cVm?CdYsZ~NEFkDxYtuGRmw8kI)f--uBJ6&qXAZf~+9Vip7$~92{HPYpAjWX<-7BuatHa4e9i3g7bjb}=61xzo+1H-V9G)WUSISpYb)vFXGP1JmGKQpz^$Subv;cC?%#TyVY5=x5Yiit*nMnaf9G?llO&Q!iYi$~jhk>|_&{kzyKbpW7dr_<p`BhXRwOQ7Xi!jcl_(H$LyE|JJVR6ivmo>$=Sdu~yx0$~W0G^Y(N-E<)=Q?o#V6JmkGMd63fj*E}c&Z)H##gna}wCPg7L-YIi!Cz@<voiR$`@^>%{xtaS?&JJOpT>}zx8&!t*OlQmmX(Shn|#5L(U9S`FjSsD&!~nBC3^k4yzloV)@yAP2@^t*#)bvP-@5WY3%<zDU*9_{4uJgqF4a|Lu)oUq8@H9f*eDhhOMEY~gK>JiS@^kc2T_$&Al{=3DRiqGqsh@&#Ig`?Bt;{d)W?T~)WMOVfgzLOLjelRV%Qa*%gZm{cXbAmVHWlpgfExxQhj~<L57?$=FuTXayt9W7jAaJ3$s3ZYTArsgos2Ff$TzRPE|AIsJKv$j*Lb>gbiCX+R(_*pcuiAjRZK{wP!Ok>+W)%bD*_Lw@TqM63K?!8Rof-c+iA2nf2J9$$Ts)>&nfN>3~9*hYh+j1N|+_r<TYgug7Lx(aelmF`Tf%zX}#?Am2~W00_{zf(TJaK4>Vxq5wI<ryhVT4&Xx>-&+r80~&C!|Bjb|Ng;R=UTQlAvVySP!WBU!$iO+e4Iu*dC;OS-lRLSqM%dt?{4M$Nt;pZ)684ktrG^gb^;#7c7dA8u7^wv03rB+DFu-G<C<A;32!T3GgfgURgR6bip|p^Ni_THQ?+wk1pX1Mm{qy;JC|pYKWyo(oI#`6q<B`C0hD?(W7(X*0bl>mo=K&U${H9QiQ@%xm&M5(u>PSduqqJ#AJt4IS!7`*d&Dkd2M3qRm5~(?hw!u(Z!Za&TN~sSfYU%_RfTU`go(>s2=lqbS)G#!zlk9?|qtyq+(C9FlA*Gn8jRc4X^_B#ch0Ke?R8wb4ie56Hk1Cb17Y`>MJWezx6&#I<3x_euHb5JP5ujBO4#Sg!<3r`FK)|9S0nA2*iuZPAFch%jLNr?ktyQFx8g`9zN*baQCj=xl4ySeIsB-~<w4$LLLP?cIIp-pNxqUv30@Bc$2?>dbP8_sK#p)#jSEx$UP-sfhY`72h?laV|->X)PyA8Fac8ebSj=a4+c(mLj7qv4~_m4dqaja&|>yTwsl(_rsQbD}U%$T+OqFfbXx2G5CdwmMy->lBi2JCT~^`8BbX7kp0Y41IhDF;a-HJ)I%X{-4<(x{a%B_c9?Cdord9h51h(l(hm6Hq1PWX_Zk#RZ23g$ZX)X++!T0!cdOoO8o!xxgM7K6Z+UinDZ<6KzsC{Da@RojDjC?cat5loFCg4p7)Z;W`r&7cN*f97qez&{c7pO~*$EoeIg0lw2T=vY>Hgmvvf}O;0_lK*z(9@uBNx(>5F?kF}u5CZ+>Z;a;=jmRnU-)%|Zlx$#BVQu_W^*CuW_*0xK?(#iLa8|8DBEdT$lvzotp7-ad{7fRU=<^Jnh%gmL2bk=+AqCd9ebAR9U_tu*^t`+t5uV;@Fp=`@~{-i@#egAj$AV-#RKYlZJ<bBWk3q2vQH}8)@Ae53NNah&`wpK^}4Rn9@O1`!rM+vPc8TPjoH}0;+eXrhf^}65HdXz3LX+6XqzQva1FP+2q54sh7t@f1`2jm%c<meiDyL9H?j=T@#xr6+M<@<({ai&uKE@Z3Yv#+!ks)wexw_<;8r@SonOlA)<>esJ#RmS)Km%Sd1+4M7-66%>+t4J*blOj+wCp5}Y;9)}n3Dg7<(tR7Y^e1=yyO~#6?voHgtE05Mn@iZZ^-0_v(Gs>~egQn5Mv~EiAwvZ)QNZ!${8%(<l1<<KP8OIKqOzz&x+iS_AV2`4KmZgNl!yfKfG`%x(lE*Mek8#M&j{2*O2X!_;1q{5IKxql1kL~jh+#kmNQfE$@c7EUoVW#j{^E%!1NwBfT=?bb3?DL(9$d4=dZA2$(iHh!iez27o#EZ5-D<T-lYyE7lW&=wM%erD3pMchGBUb|)Uz7KBu%qiH{&!bG*WbtR;-yx)R@wm<Jc#f^ks^|eZx#+_U_tyRQ>-6Zxfz(qn%51-ZhkYhv=PThJbL-*w0}CZF~b5_!ae3bs7!L%xPcU?cpC*%G@baT9XW~#>t9j{#YVw{)4jzQU*`c&d|o|!d1yMUO<7wx&wD9Vw@zWk0p2HWGS4BinYkQXEG3EK;8i+me&;2UN}=f0h>-k#jyXKMW^T+%XU7*4(zmPu@G(3Yv-FETip)oHQ<*o!OcK|sqw0S1$6}3Zz(Qs*FND3Jd|chW-mlGM^-BAYo5uD#2#wOF4A}fskEu>LEt*n_|uzgtEQJyrfSErymza^aXzBMO(FfF`foxVotJf-@@qMIGNIlmSI42Io_U7LLA7@kF5>2jp<fEh{<Zk_H<DhdLRkt_)zQpi>Q4+^53_G7FVs#bd7z_R705~j$J}+R0bSQzTh$oMcJrSK8W>RpT}cbm(WgT8)yVe|6RIx`v`_pHz+D6&?We!nlpeLMu57f~=X)y!c`4>=3{y0)s(hqe&@ayq2(X@BYf#|Jf7$pB7r@!fuCbqTW|Ch61zyh<4L}#qsX~-e%YD^CHva8&(8i8bTr3gE`eQ=GAjV&pm*w!6@N0?<y6B%2X}6{)MMi_vjiV*Y1DC8>HB5bs;T{GEky?e=>!Zh*sL|T3PNu?<TKSJMrGvBJ{$n@t1!gi#w`8NL;VBy|@5j98SmF6DHm-3mu?v#xe2eGNu7560zySco$1ZO}2%`8dG-HGpjeErHg<yFTupwBiKKB6p+|I2?r}rHHC$`{RLh9B#kUbg`C!}gLyClW|hoX25+MahODHI(m4^R;(Yw6u0?E-B`eH2x!lK_!S103~%7=c=gY-B1C6Ag_+umtx?7AD@>OO{ZttKMXcuzKKd&;I{0)p2}`%~37zVFVliy|lk;s!bJkOj|<Bq?(unWHvaVyv43kh37Q{x@NTJ-8(ub)@baq(CC!atn#k00K^>(1^0`9L&pHn<)P$RJHJpcZMG|wFV7(R^li5l;t&Xlzbvw?6<HwsZL7-h+!(SHLEHGbm|$7~ESN&U*;13y7pO;tsfC44>3LH=i;qOzGO?r#-5Ul;b5c2PhVDO&=J9?~b>zI$3<j7$#FQD}KR~TMD{(qop)P7uODZ`y1_C}~&wrJ}mYah(wu~bE&gBN-7==02gf!qJ@ZP#L3OgE?J4Kg4bikH}LOmH*TOMo;h^;Au$EJinapvkDz*SVHl-S`g88KWpp4!@`#SGUrCsVcDKPgDJK;mlM#MT-O;3BX&n!txrKX9DDT4PqiK%n&DCOzMqu)?XZrEz*gS{mc^Bj0>a@cbVQ3V^)cH$lz7q%liQjCAly0O(h+y$t)1TC0!@>Ot4VD;01XC%TE_hI{E3=`8}cBKdg@VC?9th>~L*$)^3&#&j_`Dw_V5h?|YgaZihMguPhdJ-7084|wNsp%-DB_#~3LAlmCVd?QSk=c3n&^7G80ZK%wMxxgZ~uK`1c?po2bMp5Or6!!fIcZeb?#@Xc5_zVItn{u#c4yALy#Lp6%M%E)(Yoh|aS)_0mhEUYL>B_X&#m$L_4emu9YBLgP^?4d9`OX5}ZcxxZ0-Ek|KaA`j4es5_D`OI(r>}klkJR(`esz|cvDGgCuoS+!z=nSE?&*~p>SYX(w{%d65(GK?e5PyM1<bXDTuVK^w`nZtk-RZSdhw5X7>rk!TE!sbhlk0pu^QpGl5%wM5$FXX3)V(_1;^f4<^Fo}r3Bu_Oz|S&ih&5FmO9Y}<Ps?^7%z_jmXR%h$T55!+XgA86Mg&JkBh4z6^zdCET222k4l0bnOi^dRylu{aY2Y;JGKah?P)@~yQS>SQMIQSac0?<8fAI1&Yv!%RG36LNfo$MaD_b5_M4P-|39?Oy+6v?;iN-@HWkxx9nSR%OrU7b8lY&nn`wbhM5IL9(`5=J%-e?LaiZsIjD&Lpu&M%&KeHTE<>tr~9i0HNQ9*F?U<JgEp?Ay8u(huo)zyDp6S9?tAq9$iQd=6q5~_>4#C%~j$q@h^7vWB5tzWfX;jX1$aW`wQ*C+I0gs2nT1~KDp>q=*|L*^BKQpLwu1_;AdYq&H1s}trS<j}o^aY?2m7kqF{X+;K+ZW-hiu${4IwC4%*lc7Y_Sd(MVPIUIfGp%{+j3{45B9d<j5W%lD1Y%s#V5?o1)Q8|RPX6Ctd5-TU*Fh}-50JpDj^JVaA9A1MUU&R&P#S6KJ~~ZgFbzGa1?{(qg0sA62RZ{t-~LqugAC7S^;#=}J+ktk%@_ZLsTuv}=5jZVq#V%)C3ccCB2SIqR{37-G!I$4!+gpQEIK;78#g_L6p2;2sOBvL6q~S|y|?y<L6TY_d%$)Z+sF7oC3I621J<eohH~&gE)hWsrB<g+beR<xlA#1|{^ZKiw26$shK9DdikQ`o-Adsta4O-KsDUMSUJB>s<;@|>1D@(uENZlX)RLs^PO*cc*{ok#7nWGwyKCSZ4rME9xS^2079~ww_$~>MMh?AeW}--Yb$6J$pr;-};~|kdnWU`85uwYw?>2-^BV%F5CBI~5*8aB0DQncq_k?-jo-!W^s_ei;%)o8_5Zf88-)$?1>l!aZ5O-n4X|V$|#<kU!b|B#pXsi-5wUSAP0kc?oGtS_Me$Y9Mi7e!)Im(wlwXp>pg^n)2@1T6mZk(L)v5+<J0l|tOX`<T1s#GQ|P!1S5Ccl_13B$~ThZG*WM4YmR`<S7>=v70<(BPICrxny9RjEGu6fH{)9;mT%LVue@qfDI32oz4NtC;MHqD}MR0!j12v6f)AY>VBwwm^#9IE(qdq0rjXZfsDdBaa{}2OjpqQuC_D%@YFb!@|Lo(x@C8b$8bYyO|6g49q+Vam<KqiuEoy0gu-z_>qmmmNzLWqPl9`Li^u)Trg3V%^@1RLFyoW`jELQzrdY&dut05L`wFA$Su<{1p^oZe!pG29;>x_Q`frJ$K`?g(6j+{I>K>&Iuqd5PWA9AUD91&m<q}UNJKO3;UFwLvLVa6)jLDJm|rniw@AvPqoz;gM-ytf#|krErr1ucasy+{|FLxl6|DFK8AP#0o&V%i;iH8wgv9_~8UWBG7k{u)YOGI1?rTWstDG@Yz|OMvGm_*~tswVEDiKX$F*e9o5j9gYBve*fBg{>EQcmq{+|ryfq4AKy?XI`~)r!YlP5v&1dqsvI<51dtMFDmac~@X3+-?7ln1xX#oVa{V_?-pRGrB+1uLX(+`qE8GJZk&o@fMX}l9F+a0p6X&lM8D>hue(+m6#1}u!_#Jn~X#Mz{Y18X=b%@DZI$ev+zR4+0g;vvt9?mKc1FoVXr-cL-gt#f|j`+Xp34ZtIyjB+mii(07z-{+@K)KT;#~IAEImID0gWEsQlA&K$(xoPt8kBCM?>@^&A9qSnADPE`VgPo-^l(YUM9E1p(YFNZZR|a!_;rW7d7ePUGi3L2xDAh-tG%96JO+(qHQ-TJJRg)#%Q^>&AJeUFlav96BXF?xg-m2HlC$N?Rtpv>Bxzu=1}_u2Oj8mzF@Zv*z`d;u<%vC3-`J`E=;0!;d}+p*bjpt=J=xFyIB4w-`d-me}ddF;v)M?`Ok;p9wj-2bf4Vn1GYV8`_f?m9>Z=W<KpLSRZ>^;8DKjf>(W64Oz7N;3x_3#FR94f}OrB+Lx>u-0opeylykiSFJ;6eM8>%O-!-ubWj_nw#vExX+}2q(jPtYHB__<^1NXPi1poLhxi!EqSsGgbBo9+J+R7x4?s`r!8z1PGPYf%uIC#C$dam|f}HK_gV+$m#J&vr#NfXmNEMe{g4^5B%~kf4d3?eiQA9(-nyc@(b7f&%6RSpqER^&ru}1!|=X?+YBu)<GZn6708=_oF?xqCxP`rg~O>@?2=JNBEJywmHz*rh)h;3>eK~5-h6QKSIalcZTTge?_ssoRW<EX!|6kgE5=d8AhHb#I#WGX+oF2`txIUicYbJ^gn`~=f`Wv)}JN!AbtsIDSpEwrmRpKVdGk*50#2A0-|=pEB*9+^S{POvQJv%yk%7Es!E@!fDTXg;3xE-G>jnmTN4eA;f<Gir^-rmwW3FDB@$tZ3p}{eZ8{1K%9&v*$;gn(p+acVm4PtR-q)O<X0p)uXIx*1Sm;V{^#=V_eXk;XnPcd4)E6gDt#ggR3<8^F?s{xlw2tV)+vYePyJqQXwhev3)1_tvH__`DE%#x|h94u`W%&K%>4PqIicgl?I31+}i`$rePD_9+5RX3<oP%T~~0T;(+*1HKDi(UKosKKo9|?4hu2B2y+ml`B0imb#88q*RC!gwedt?rHtb_0Z>D}%Ayi*I>>@yTpeoUeCr~CZ!mOF_2^)zFVD(tdG$$oXB)6zkdXWsEyFzDR+AmZ4}-Mm=U<ClUVHF!so4>}Q?AMt9iK)(C>NqzS%`xgUmUeT@055}K7MTI`u;)GjXAX`Wql#zup691D2<w>5`7%&8wg|4e$$@Lx>)$OFeOghx!QnOcyGGNj)$s#r03{fN3gY#-TtUz4G*9kKI-&!E;hN53&*}Ux>uXqrC7~5L>K1tbd2924qrJ<Z7~FwP33~+r%8I-c!gmFyTY4o%}NqbLtGpw>2Z4)^s%c+oQZkOP*~mq0KQHobZ$PU_%d;vnTfu@R0^5OKiN72MKn>5`4!w=q3Ibc(h(b}ZVSicX``p2qh@3)-p)S+5ISge%ht8(Nm+*9?u&Hv&(e02#I{1lImNremOX6BzzaS9yRprvtR~i{*y*&jMiURVd;f<*4Gq46i7g^Cmmh|mh$xtIPYkAOet1Pl?i3Ku8d3o%?oS9O20R_R=`Xb~jXy(})N4n}S}Yxt(C%8kEP?etr(Z<WG~b$kC+E-P@2UK<@Dx=u&L(84$bvH@a6$I9Hwkx$bPO49WYzYrnfw$%TbnhSAc8vDcFY?LKO|71Fq$!qcl}HlP0{LkBex%|?=V91IO<-wOfV$3kM>N%!o;yqiY1QW7I}pMR<khpK6m+u`uM^eBcOO0It*rkR0MBvZuwzg4Rl-Jh6kxPJm-h{O?#`$gd67^24NYK?*#1Du~-GzGwxO)Z#{6F&hpz~yL0?w(=?`I&}lmco{6niHQ&;^0%<B{jAbFN%rI8RY>w5<m{JE1LeIICJ*EGKKgY{@H;po-Nu@FZ;~Ok4S5uC?oE?cT%zLm{mXZZim@D{b(z#g}nFwTX;0iK#s8G#%sEV}E7`KxG-_2#iNK-6ne1t~iNWK1JIw1W$lFY2IW-@J}R*OK7iE?5wkNqIjPFObCkLxQa3(&o!yrXqpj^Oo`JFLKI_xIrvAx5R4{?#PjHNE=+l{Jvi#eI~LAzt!lq+h?NvK!ab`$ar8EIAWqp$+x~19&8~5m_r{qxLu~jcFskRX{z8xDaunaN5(hXjB1rQ2w1wGH#KJ)R2bjBKJE?9R}K_UqG~$QJhob^Cjl6H;J*hy^l=NB6<JfjC{OE>Y~c)Vu7DjQNK@onEdt-TYzhd@_&W?c`cTL!(*0UXOt;YU9=q-6xgHDS>*)M)pIq&x~~hADke}I)K-raLc+r90_8EIE@w5NTVZ5vU-t{90KD%29M6PO26Ttjd*`UKhrGkg>Q3ZOr3T98<{oWyd0lYnWvM}U=zN6VJqz+k2E$Pg0igeI-&f01aK|_C-KZvrIIukj(O|+yP>Dna#eIK+;*igSlts2@%oNOXE40*>JXH6V=b3QKr)G-vcI7pKdL>b$ABY}FY3oNz_54_$#v)=5dt&{$=}Rg0S>#zcz7&8bjY^Gb2Yq3U0TC|7Rt2kjC!BbS2yG$CJNg&KrDCFTrUHxJC)o!D3j<K%LiO3-o=K2rINtz)`cJq^d(*5GC#UP=HY@}|w9QAFpFqty=sfwWizZFR(`gEnaN}4{SlOzwNR!uoS>=E)n=FVI-B+K4*Q+os`vMJ;4qHcvNySR9%sCr=bhuz`nUm}&lP36%Qw*Nci+(6zDu-=>B=}yJ2<XXZOG+v9+$$UdVpkrp0Uf4BlZhXY>bNbDFj#qEE_Gx>{v#Q(?y+TgGw>Dlrw7?qpDD$|F^0Am_20kDUL?&cIWx2FSTfl4#xegEWLtA+10PXE0O>JptPfm)b6^{~xb>Pgp01YXy~<jpvsfqr6Xz(xl2C{4&jDHRjPn(^*S}fp$Q0o(8o9*)=N0M5LvyM<ePq8@*5?{RGAw4tZYEjnwc(o%aG*u4M61wlGs$%!6p^6Fc>D|<+>_z!&YetSMX}&%m;ewkhKBG`<#|Uf;LU-zU?&-@{K;MrQXD8k8yEM+fBj1lRYH?my6!9y-?NCZFoB-OHwhe8b?<sz>-R!Ukn~5eX(w%NfFJ1R8Xm<-`(0Q%Cb8n8#G<bu9}~6qT$D-5to_8{p(8xN!=w(NHpwQ;E(UIo;^YK$juK?e4*x08y<m|E_3CZx4na(T+8UVjD&rfmpTetun58w9uf?@rE4T1`cx~d2TRWJpZ0&&>;nV5trADa~Z#m^3^=qIP)IKp`*r0<h4)b2;R*Fx=*Tf|4-FAU)IAcv2FrNqx(&!*RC0BMPpE3vO(`Vn>{mseA@N9f<MY}kM^<^;MoBgr4&focG`~n8J7>r=D9YFd#s>|aJYSQjJ%HZLgTP?YFDFUIf%Q<q#deuR3_@srG;{#7UT{wj_)`IQ?F9@2rmRZ;^m(<Vtv7a9nb3_jlZx0i~G`#oCu<Dw)r@!sM<1pt`$I6b&b#3IXT6$D;Ba@{27j;a7SPVg`R<5r*L^fo&i1_K>fTgt*ytL9}qWs%Ey00pQ4_mR`tvgkpW6{D$DGADb-6g&Nl&va#QrlDv=Ux$&eIuL0FTMZ7deJVb1nILM6pGO2E0uaE?W_J)ZZ$RkG*DUUIP-z~LNi)($ShcouLEJ=o`{E?ecz=dJ-8d&yu_w0`8d99-}jZWw0FPG`HPZ`&&pNUPCxpiRGr*8HgE{G-2@YgU}oP&bj||qheF;x(cVfE0Z1{N2~bR&@S2C0NR`qGYIUIdi;%TRl@pNXR6m`K!B0Z-8s!#k6JpjukrGjZv8TKbHWXGW9F(^xW)WlP;|gJC%5t;+5)++i8JRz!LkP^K3v@4|){75_Fb1uPwyoQwkycM#>YU4)O;S9FhIlo@Fi->P;Gdrqq6q$5Dy(w!xqkYid=Bn=%o^E1IYn#II9&{HVNkVkPl%JnQf?SiEBN86DJ|EqD8*Z+IOFp6yRyP~i9hoe0}N$0<_k~{ir6<aJ0`5|U5qA8u2|A5S<cY7l%_=&$@dsIWU$Q%ZZ+#<!_RBN6kgzhn>u-su_3xnB9QV;8kiiswT!Fw{Ah9xZWH2PiI!hJLRt%8z3^z#OZE~vNh1;J^d1_Fgga95TU6o9e^5a#jk2VD3`UiIV^Ofz3rJ71Q)TeROFLE;D9D?PXbozRd`6l<+emnn0mdd@c5N@<WTs}ysKZ%^y1?FvP}!Aa12DK&-aXG!^!jZZa>-dlr90lcn^ft!7T!~UpB$j2SDL?lcrC!?kcpd;^%4PWH?F3nzZ`~_ms25KxLm)R4O6@%ciJ>i02PEYoTAeFD-0IU@mH*94p(Z&xX$oC<UWhaH-8d!?4Yf}!VmJe#_`lMEP`nv#p%K7RRDxq5G?)j8nf?90xTtOH^w65`8DPoB7@Z^$Xhsew{Web64IS`A2Wy(%{^DPi@~Or`ydemPCIQM6fRczF_{tf8$V>8Uj0i2_}FX`jBXy>n0uC(nZK$>iA%^i<WK%0!_wUhy)Pm4x+sMCkd@KxBIYb}m@gmpm0@FZJ&$c*k2fy`M=wuxIn2T((SB53>G3OfKRc81y_X+sHKhf3{M8<pRg4wG!|aoo$?P5Gb@Mn|%Mgec#=nyi0%5!XJj82*VyFBO^*UnppeqrCWmMXBq-S|XcX-ay_hC_JdKH9Yk3Yp)irXl`JQ(&&)h_-KRK7aahEV9O&{I|j*(2H>dU^uj7@AhMA?!0gil~j$2|FDB8KDIsU46p;Gmuvec7ZwRFOY^nc&Lj%dcaUDzCdWo!>qm+K+PbEAUY&yC&)x*Ni5cq9EY>s>E^i5Nq6alO6Y+%T~ehg;Q^|vO9*E0xJ~75;OdGRytE5dBTHp<Tn=L+N)N{R$F*?VeRF>sYGi^$)xj|ss!AbZX7S6z#(4j3l%`K&a~-Acll{<|1t7l|y1C`kdI=s|b$&RP;T>|$#=VlL9+5jRV-;5f8fiG`?QwG^_!FH&KcE7SY#}Dy^YX9@PH|%!FXc$2O3g#h2Tt&w8!D)oe9?ur7(HwQu>`e8=eN(%3JC*X)%5_2+Su_Dn3GlCi(7AVEfd9nI3`Lp<>>LUu~R*23PJgX1u@|-WfUmnOThM4%mCkys#zpDpK~ZnzYu|7JC32`?dC~DqN=_%dC$IDP(na>fr=rADKMhSNp8))U9w<@{zFksF{K3_2%qsP(1|F1LV!H$=tmymRRqO!9!X!)ZP{cVW*y&2*7mPflm7X#PmJ%Zr7-`)V~)`7-2lc+GF8EN_Z)j{iZt&2NT}1j)ryJ#2`gv|@&4FPi+<?^<l^_6KJvq2)a>MMo&6PF?>ged?lRh<z*wLhh&N*Va#q(+5Q1q}>7Ha<b1H=j$xb>Y8?5}74QfWc`p-xLNohLFv*haUpN-m~L5=wvTv?_y1Yn%!d%Q;;7@!%M6yIdNFM^E_0ch;lYlGli7kmdob%AAMwq-=$x+mLDw@K93iTT%XEalp+iW_HT$-IbJ0LHXtf$KE2bYe8#SErYJ%Euouhs5YJzIy`gsnUL7vrF^GJE6k}*4r5?%*_DRB5D96;}F4G%|!&v)HCY@+-F@&qDQW2t=aJZjqxlLiPZ)ewl@D|7w+E0gN+6P=j`vOu+*2laRIiMW!GNie)YHK&{%zl4#y_9qIat_488og-n4&q3eO8__+V^~^(pvFL1W?j&F_cO)9%uiY9&FrX3!H;JY^MO)<<cEjn6ntK5lti1R~8N(k^VRpbR@yz&ks}taEPhi0yTquB2>r1Es8FC#HfZrVM#Hg*-@<SbgOZ!N1WSCTr=JIQHzS@n~UiSX8z1CuY~T(iFmUyS(Oil(8dD=I{ncpCP6ALkD9>J?FgAoi$Q&KybSM8=P4BxC#;O%C)>eoXAmMfDa*8A$C&}hIl{8B@(a2q1wozVdM&7(8aZgG+A%bQs0kg$C!(%NmisI6hiy<s3h=X;khE?DTXfwvT0`xWcgD%KGy=hhy85oYCer0(fyGOsK4lvN3o7->2scIf4|clN&+-}>iH~F^Y$y{sPIr>nE=%q&(nDe!UsFpEOJ0+ST*cXIJM~Nb(5={uC|+&MAY1nxv@Dlb>l?Cwd<WB_yjhv!Zr;d97KEW6E^U(SYAtLimO>vU{a;CTp=Vsg89!d-wOg};6xO35_E{H>jui=V3)_xS7w3O;1eGL(+<+M0>?0Eg}tetrbz!mzTQcsohuCi+jB2;bqp2zG-#CWQ*C87wU4Y{W3YSTNJGJj@|rY(d(h~~n9g;`LRS2PLz*X)#fL!@I-%>R12D+`H@`0}s7RCqF8EFAm{vvbjXzn;)Uy6DZ4)TWBhv4tAHX^Ukg4BK970VBfE9%DZx9;&DISO?mIp)ehqhK4gDK~m0>Nfg=7g4g?@l*{ubB^7j_xg-14|`I9__|@Z3KL==*srgb|diqj@ngv%(FPa5BZVY6J7IXu{yd7oPoMxB`NLu3%ug(79OkNCuh<>7>ODCq?~>9N2$Rdj_#^#gys=@@bD+?Cgrw5UPmxQ*XiC#9Bm3gfZVHOR7JXL3P&$&5n6c?-j6G5U<1R7OJ1eiz{}h2Syy-h;qQ19k_F9@X!J?18l{+R_*kgUt=Un1a)iX2pXz1hRb(#!BCLXUV)7@i_{9RscN}3lqet{X@m1pciV{hfeaIK1P9>R0r$y#UR_$Ftr&?32MwsFk1IAl_eycSWMJb?7bPssQ?-2k~yp`>u7lbi1OqYn>iLiX?Sly;PFyon?qv&>fT8srGvze$0YMI0~7$Ja(9Vn2k2~kvPFIfV!d|oogKtDFVyAIEj0Y_bb5`xe|?iJuH4c8K!cOioZ5)dRDIwRD~<(;=d4YS<u5jz7oy_;nX$4L&WuGXEweLo+nG-CS(mhy9>x)?41?HYOqRvx^PH6742<1Cu1v0qjoF@yNe<$Lqsd0}*M${f#@#Y%|y^@Aa&{cIdV83>p;@mgvstaE8sKbWVAKQy9z1S)c3K*gfDC+VU-&zzEHd6B4k@xWHgLYj|hUBIJxHWL#sfuw;vIiW`nU1!zC@kw}NrR!tYATYx*Sf?mp5z#N3IgZ6i1k8}7Vd?etbDLLCe>G9;aZqK-8|7Yp_jZbC52pzrj`N>EQn#?*kKo?8jvKulm9uowr91fRI%l!vLsuQU#uZ7as)sb+m;E)=Xom1VLUOK|#erZH?@BMrW)dPk3)QRg>1^z11(aGqC`P)s{k=~&j0Q52X3$1*eBlZ7nL{Wo^M-KdwJc>bu7F5DN8H2$e0?96My$BF?(#S#pq{lO7p`>V7Ic>Ao_jd}plM8s`;qu+B<NxSN(#jjz{%HRdJjYeS-BOifG6TBc)i@qAXM%M%er%M7fXq~NNw$9aoWLfq4cb<6ffn_R~4k+DKrEa_@RC_MHcoJxgCGDNu|Q|Wa)*rngD|nsI4HCc~!|%2c!wxegMwqFLeQb(ubfBWvaHsD}j#GyLM=)!b}?_hmJ^A`V;m2_?z{5I!*y?DYw#${B?NLx5-3v14@}d2@zS-TM^k8n^t8<)A>AEagM_kYfcd2db-GGmsLVYb?I9Uv~OUQJ*xF|vtjFyG9PCoadOWqR@p!p2i4iFg4xWRMUXQ^J|u`vYng1A(J=*Ea?$jJy+WqQ2Rqc@jE0I(3wYj@xkjpH)3)Dlk8`Wq*BCXK4u{7`I7l5I^2%Bea1FCo>cjIwcafwydtRS%(@H(reNEz$Nx<E1J3(dEFVGTr0~7Tu=DaBqAQ^PFKKoJR;bq^hOQ`*DybTszHO$!ZES1}MCHw%tE#9!DMuxM%Cm`u*9iyyD-Ci|q;WaR*oSu__12xXLKK*Ny3Lo8>4-r+8Yndu{P~kv4269AF<tXo?Z6$x`hwvI`bo$~j6!a*I9z3yfw{z%!g%{;_Ij6|MlqT*oiEDay{6tK*oXU=B3L_DzLge+Z012&=XC&kg<d<$F9-__#{x`SgjX>algzJYuD2$IkNm`xVsc$aehKPs>`vBT4w@z<Ex}@1z3?+;uOG%UpktINBVtRDDD73$9Nl?qJD{oe9Y>k5(|6}P6R39#ZT<r$;r}F$lAXD1fa>NbSv<Qw{)Z>_-J3my5xa`DF{Y&&3|JJW1NbFyu+QTPt<K8$WSZ?8*xE$z09kg;I)BpWJKf1HzE8%{6ThU`2Y0}Z9%+WJE#A0_g;-$zGz@5?TQa@><+TJ9TYTC%?4bEk0N&N8v_;00(glIJ|&-@;Nu8Smd2Tlop@j7*!K&qRw&RZb$sXYHD`i5(Sc@md4b_}4)>~`?a+Sz5s8{3d;(GgEEOEcW28r5=nXq_2btGhyZ2s&612}=toQ_!Z{GkrG7ml$ZbZQ)v%1?mdFnak|-zFAgsSNuuYNal7jb_WnXU|Ns9)u4B#+Zb1hw77*v)H*j8vCSZ-v1=$Ils4$=9v|g<5#nU!S1Z)|Z+6(HbGF4JlTPhvhn88*J$fBsRA_I52U|vt*Spfml;Bj-#z0T4jqV9bG}qCnTBs!=2C>XQAzDF>2RB>Wx^z!YsjjXPNnkRAwsPw%ADyLt^|z#Dm4DDW)T)#~k}gL@q-@JK^+<|ADwt`66~U9GhCgU+y;BNssn{F7{aan|Z<T_PXbyn!`o@>2YL5xEw-Ns)tqD^vKJ?PhdQYq1jKJ=Chg9cGA$4YJKAL_Hux#VW{@o(XY>;v_KTo$50Qnu8a@;O7TE3vPROIC_wF#8k2O8;t5DU%V-;B-D-Ap&Qx`-lq0mN?5P285f!7|^2=r)YUQtE}`M2DtSjTQ<H{Et~(5}2ybBJyfYG339Y_cJp(S+rrbnoaW*X-a7d-G)^?k8s}GYYvu@!f+cnkHCP4*4Lcvpla3kqIKPhVcYVsC|8z?K>uRobYYnwg{aT{CV+%1(7vrnUut6KuP)}HGyt-%=i8G;Dn5SvZ{O~;K0=1oHT=jy-$Kz<f6%Zyla8^S7Bs{F$RJK*5|K%YWM6Q9GIi}&yomMkT2#=XA41x8^ikd;rstesQt?b61EyQm#Hi&ZaG%91+<a#>`8lhbvdVl@jb9zO-WF9mtspZ1hXM44>v&=ZdN0$B0fKab=yx_^050y@j58!Q*}M|u;LnW0O=MczLA}!@fQ!Fn3eidDqw-WE(}P!4Z-D0voArsy7MTm9;v9-mT3frjI6EaQlKs)~LS&KBL4rnik@8J-RSZz4y02PHPjx|^^pg#pvpZp~#{F2aVKM~5v^t`o1C&Irt<F>499jwG)>T1|IYz+ORz^$0u>{?UQj@$$2%52B*r<v7(a&R+84M|kV_i1WWCWYy-<D9AK|I^qC!nT5OF`%5g3|74vX~8nCQoEt`y|2U|NU3LWu>{OrGKTU5>dC8QrL3<<YCn_92VOg_iTtR4<D9uqtC_!!!b-<=G8=`67Ig(oz*R1-%TzohHkS)^cyFSR6>o9sy=}i`o`zC671VaT?35_Z*)&xY-?{%0;3ua_0qHYeEuq}+(CfF0pNYIqe0^-ZInoH^*g2aHODU-7U~%LobO<=8zGzl=!irK#$9aED@#=*#2o_ewk`w8Xqs?LXgM~#EkB0i$KK0p#W_9$W4@TV?Vy|B{WlkmY2^uXh#f?qy7zF=Q}m>Vx{FRZp4{zmiarP-F(7_~I@nm8TyN4hM8a6i)YAh7tOE;IkOCR28ioRR|J-&%=eaK2+<9$%mh>VcH|+Q{LX9SNq9csdO2r_iTkSVHetq3^Uvr_?YN&Iik5jFp+o98SxB^kWWP3St;<2*Y{c@b(+zJsJ<$Mi?nx{KPSqtj_T~kYUp)O3PaFed$O&WsZF)c=Y_!rGatnA6G)DoWK$wjTm+RpWhxepVzOH@j_teFot*M}@lnfL@HMp)^h^;X<?Tj)^&3rOR7;n+$wwBU)_g!F-0o^-*paqih!xLdrW&O6ZUALg7FI-qCZJYH@Z!oF}(d}Qn(cx5+>KiC$I7k+0-DS8!m1X17X99q#OeNER!acHkjgH?n3u0%Ngj2>R`YVm;Y`?ZIP`uLAF5dA07OJ+ujQaW=CET3ZrQ1a%q)l5EjzUA_yYJHD_D{m~UJmZt@8E;7|9CKoH#CP&CI}#gvP5N4TNCa8ZmkRj3jagrX5Z1jw18xsb(}t&Wiu$<dux=4q_S~cjB%tC$r!ZG@C^K-3Ai(u8J@Ouk5U}_>Zl0`%2ivfm%~l>mCAzW)pQ5p|5yCB8+hqI>YHZii{XMm69st`pw-rs?e-&gbdP4oR?-Xj!f*OiPl}^lmCv>`#e0%Mwx0woLUZ=M*MJb-)hEpY_#n;3ZUq}}*`&13C*znn2w%uklZf3NJ<jj9|K{-o^;@or%3E_zW9rgo4(s|@LD7sKmw_Pc4Fx^Rz%bH{VV;&uM%M|Wzc|)ZLyA0$H#|m2BC4;2Tnf1@UM+2r(RHe=>WLj^;rI?E<k@-36Oc>rcvs7Q&DQGHOU`)umLQ9o3-qss?f7yuf#JjrODr7<+crmau?){oZt;A0ln4a@p7U4PTXHIg-9~7>SSrCV)_!jwCs!Qae@{w2#y~|}M3L7>o$MA=67-nxm&%!x*(P-*sBzdt8N?KvxL_mECnuxBu2x!10fGg7OqvVYT4iSxM@Wkk@qJ|o)p@AULZ#S4Sg%Pj=IPQD5sSWhO7`%Bufglup_$Bovk&$Fr=z@kY9fn~7n_qG{%LUX07E*L^UG?<k6mQez1=fgr3-{(cM`X$a^-Tt!Bt}_$;DvR~E}X)m?AV3VvQqz9&h{I?rYqitXx(W{G<87#8Kz0;SuNdFZ<8MJ)n|Y+;(Gd%rNHE4n@FpJ6Bsq6@?DQa#3^~*n^c{Nl0y=DjQPK}eOer8Y{vgxvWn20V)8^ZyDwTa>hKtGQ6zGBZ9q6yMvP-}^08>1mUwC{Eph3@Qc6@~s6y@{6J?C39xU_i#jDjlnEz_;E7`m>!XyQm1isE)>B3qkuxEy>6Wwt9;%rKI9Dm)k+^{v7W~bb_Jx4}~QKJmH+odF5Z%N>f$%!|=2P8kDn%y}+ymG2ZcK$>tt4CSs0UTkS0<~}=4qzZM8cO(GO#2f=23K&*(28926HAYnbjQBFQy~;)?g$+^I3yWBQgf$IP08vk>0>FDi`v9GWU<`*EIpXiE|N{xoEqz}RYjUA0V*!Twgw&v8vRvPq*ESs!5724G(gkq_Q1?V9prE*Fgi}=LXY%$v=4Da$;t?Kqejhh%`s16-jxu5v(WPAX<bD}?%7~AeRYy7s0)9e>H-{}5KU_qG_12zZdz<HJ*lEoYgsfT!-E3A$5_HT-~uYw)EQKrEmv@;GyD*XHIP4hIxjM8CWcwLcR7Mv<u2$C6x)lPN}bauhepgfdHYvrn?TgHKt+V9teE;ToJ|KnMy}F!^9)TG%>Lu&<Tw&f<piS;30--tIvJ}ZqeJNVm~LMU2Fg_TFQy)>lh_r6mG&_MDT5|?Be92lpRQOscdZcSqiF9*&+I)a#8aIG*;#MmF)aTpd72bUQ@5xFR7D9Grk98{-zo2?5PQobR@i-?=O3D)V5IU=w938oUrgjc^)U`?e1(Fjhn2G<z#<LhJ3+pllm<n9A5IL^?nm$R83Ku;7Nx=E&jEeodx~0?oS33=L!KR#9#`wV-6PElnu;I%Z&<|48;OO7lb~&f%qGMzLDO(F7-ke2{X}#kKHZpR_N1&hg%59Y>nJ+3t*v6T_HbrS8~zTETo+I?@Sh}z3H;;jV8BK{w^umxIiE6VR#8EM9YuzFIm2Io0cOulSgA%NnE*IJ>Nl!Jn@+ZyGv1aj_sP)VOWmsBL`u^RgAWC>ew@vHTLnNPPrpAQr2oUzP_wQda&lb`(M#$pR73_w(Dn$}E$8kZX#cl-w)jH$RB<rcs#rFdLsxW8H&+YZnSA$YCcjXoC$fA6v?{Sl$#-_nkg;9@7~@R^9N#Jmrav~V!u6T?W$S=Xvrz}NuPbtjj0d$Nmp1BcJjE@q%dR#cahU4TYhEyFjFk7>tfR@zVM|H%nbEIt9Wx@ZI6WUJz?@?cXa||bu=ZSZ99r;=hubf>*-&3Dl0T}C6~ogNZ2;4yBTiar)C`$*@V=pU!e7-e;$kAb4)f?y>}=UeM~!}=FlRSAutsijEBbj^G8SAgOAu#i6j9lr&3G3<{}X^P^9&%yR#B~lvE&(}M9S-Jg<XJrdI7_jc-Vi^vS|R|c4nU2Y^8BELq$5&&13F$rYJ1<-}2E8&f7lMMXgqEJZOm$x|eKEZ*`dBrd9S%hX~8YvWw8PDxG(Aq6gxFE@bp$mU*-VdKCV8+-DB&I8*Rnqu*wPdUb9=HiozMW1chDPm>wKHbPaV_^YbL6bq@iyHR?!A*43|9xV}gUARYKff7WV1x~b6&Ud@a(;N*Egk>%k9JiR~AaJu>H)!e{K>=Jva+*?8Rf0)}Fn?d7tPK%nN2<s|ICqc$yxKbRMD+tqHr(QFWDcbL4}p7WlZqd=AeP=&WU?I6a+@$d#^Er6-Fh<kM$KUc-~73!8A1~WLvoT-M24JKjcVU&#x8}I7dA2;0Pe=lgh7bdrs)e{`p|&2a!b|lEUqE4&)vq}!BosM@<6}q0F(S}lJ{jQya=1+H>zUsaVW!rxEVN$*HzOQBW+LHCFjfy$3m6egCd%ohALd10wZNrz_T+i<*+;@xIk6d6n4Q@&Y%3EHA<3-PoQZ=*0yqr^{66~kZV`2W`CwmRB=6?V^|ds-NFALKF=F2@(5rA3~vhJK<833M@x?6FOX;4C(1o6Y^>6OjU4A0N3-jhunuI#7`(K?U6j3H^A;uP?e(W1`yk1x2%hM5uD6NYnkmEPv)6vzd~N8OP%v$eofCNkc4@Fsuo!!c;@Ek?n3!;4#133>@?dK#Lm)wp@1FWXH44Rs&LH8hIc)8$uEz<SK<#5%6Jn<hhqMVjLautKqzSA$x--?smSJ;HL+7FNtXzm*Q5q>j(#KH31|-omU?n@RS3yS8<KWqA3Wh4akCohzJ^#>)R*4HZGNc&756LedxxLDQUtWOuE02;e(Hpn<Zg9~mq%EK=vACs|J2VVew1;v$8Zax6WtN#;U>2IAYwdt$lp1P+s3knLN44}ZYj!90?*8an0b-dQwRoeJy}#Mw{0BGcGcWCqX;=hN2i9={le>70J3%=wY$&Uq`C_?Vx-eNFpFoXRg6%yj(5DNQ1?X1e5ZwW)QUeumcB9+3BWTWPHY7`)iZ?F~252fQK}=AR-YbAKl<jG0D5u|CVx+5>SWSFnmDu2%=2U7b?%AsLnP&{E#s<^^+6%)9U0K7mN90BIQJ5Ve(9T089<3?tD~%u<#o!ew*HAj`oT0#re4;hrn=$Kmf_|_AzYv81h5IW=#w=+Xa`M4fUJ3l5C2(QZrop9j6)}=+2tO1B57R^F+IbB4bpTf&dG5_}l?Xh5FcDH8OA%?HJ(tZ2(1e!rR2qOh$Le6D1*khss&dgmI6sXS*LJ<A$Kt=~#nPA}`}Qn93R9WmT?(AP`uUXiw2NI$n^?d-twE8W&B8~+o;@*FBZ$p-mn#k*(2^aux6u@z7PgTN8oylZxy{6)=}yX{)$MuGI?<Y3r;i5qf|FnyL^c{dN{`qc1Qqstch14@Bf(HCNNX1#k$aTaYQAje(ya9az7nEg{_7F2d|xXJfEzP8c-KrOIC^QNoB$M_4TjaX;5nqNM0_PLITz{<^pu8Xub3;3FgeI?8ZJZ%Xu6@@wU;>KrU`{ld=!6GbG@Qv^R{UX!)utBh0Q=Vg5te7r-2CZRS2>jvmC^XHWoSFcyd4L`(&#POc4dq{$Whh^lZ!twRZAnIfG=9VGMuN=XV=7Ytx#ia5K|j<1V!r*}Y`PS_!SAGvK#z#Fi5wP7^w#h*;Uz0RWT^U%$hIW1j4GrQKl@WMkk12=O?_M=4QZ_()ZKJq!|{yK&~@IkVF&_J}&ii$P{=AF!t`{&~R{eh)p<ukEo4Q$t>l4WH0V2*EDh!))DVL^;Qp?{m#~CN0pzuu5UcMxc!&XLv)-<A64n=&?N>KcnmkHHNWld#RI_u~pLTK`Z7*XVB0RLq1Y)tu2!4mX~e8Wxaw#Xh6eMV>4%dol%C+csqM2L96jBNW58nMwsR9{92PQ(;mqR_Ra)Z^?=PLPa_bS7BE^x4E{cks?C<D@>xEcLJvgpnPW3&rna0QYGh_jUQKI<$Fq4hNK@r?mwA=|BF1g2XE7V=gJ;~lJ4XE#rfI1azxo?!Mj3jDp9uNw{81uMH}9I@qcX?fyDdKjBT=T_g<|$DRQ2J7_cVy5(84E!<z?68vS-TE4;Xj6Pta#(Vvqy%#t4a41PvAoJ9)PR7*VN!z6aR}6AQf5{*d1(HOg<)yJsEyqpm>0<7^bAAC)x#LeoSL629i4hgC(VILt>vJetHo*b5)Rc&ZxEFzb#=4@u`!sSR_^+4YqblZH-SHj2#s3=WT&c=n%LpqW&&h{QR4u)lv$K~NUTiw}5XDB~P7WUuj}PkOh+s1hB=Ut@T_ClpGXeXV26ZKOFgEEL#}w7*71rM|@ZvSd49=Z~@R%LUaEt&$@PoN-F{Uc6(=n)GJh2zSl`fUQyzDro`(0dHKpm;_0GMjR!zOq}6kiD6q1FiMqh3M%|iU?AcgoE=iHkFtdXSz7b)n8ndh$+-cV$%jtMm$lR2LAOPoSjozQ0zbch;Q^S0i>ol-HZtwA`_}Q1Z7%#n4YZk;w0tVatScpSUI#;XIx5%%Ncz;Hg|m70bRu&%-!-BpGN^f1QZkXM;Sw1X6T6+aP`*m!z?K3msmAvWc0nYWv|4RsM_(4zF%s1ye;n!zV1{%Ix!+1uMlD?WTVZg2D-cVm;V~B7pd$sGe07wuheGHs0M85>sABQFXHOxBl^i%GNBf)!ZJQCkKRX}FC#HZ_Wf$(Yr{ncVEWob^$<M5qRWOg1M$C$n(`I5;2Mk^94hjU8iiiv9la!>N%&;=zO|>Y|SOLam^CWx#cUo}s=g!hKF4b-bCkdGh=oMDITT91dn3-67cK&N-j0>k@N7Y@_Y#$;Jccs4JT<dT_N+f9X2|jvxs1qoh3+pv*6pr0cYAEtUqLG%euaQS;|Gw{nm~2Rd05qXsmvNK#!_p=sAjfAU@pM{ruqUDx3(jTJ1&%y@uUH1)9*fb&fjuRysp;mwz80ch{h7yM1R(Iq*O|}3x2b%WR*@67)r!^ZgR9a2)#5hMQiq}VIwjK|*`Hu{>3APN`gAl>pyAe}m?0M$p_O+*qBpzNdJPOF_hl&LY*T>D!$#ORNe`>gAeNIO`g68q%*))>fUVl90fKUikt2!K69ygVY$Q5@5=-IG4)Jmm3lcE1IPrd49$yKmf_PB6lL*B~kwW)V)Vl^~yg=p$F)w9CGj7vN6y(ZgejKFsk*BtB7tTRSOtCkK4$hH=5K2t)fwqQ+p?`Kuyg)f`8j0W>Nq6aiZeLNJ-GWu+*MDN4o`0}y7JK0u@*TZDm>0J^7FL_xhwpaTOoZvX*Crg#mOR_ITZA$kSyn_+O=R#g+<6IY*$-%y^zlIg0#0S%GkxlHV8|j7*WE_0xrmb+qOIg=$rkS(D+N&iTo;K6r!rtW=ee8^nAwMBbOBy{vx#RU2)f05RS~C_<iHzhK%Z^>z@*h3#MM+LXBtwp?2Oa$$bp)9=?wvsT=JN%)8*oA0b8y!cuk3s?!j;>RQ}Rm89?e;$c}B%L|j_D)*!Q@VQp7(VD!)P{9gH<%k#hW1xP192RrV*T$@6s3AV*q&&1WC49Cpl)70piQFgaQ!K?kGF*N=c-lSm{)_NA+Y>J@*h@~fm90DaY-vhQ$Bmx_g1Q<UvFl^3Tn6KRmL5Iiu>3E$(!X)8z#xcI=3iP$x?%25gq#&mKaGCR}(Yp&ugMXVv<Z(RqJ}Ib}i($0<F)O*^ek}=y;_HW272J#Qh1}aL`uG4=$HWoaK$o$(fZ1aq&N9eD?exRKlBP@)`MpEWe6SRsR0IxNrUQMAhCSB-T*)5iI5G&W9zy0AR&$aFG{k7?>-5VTbbf(Y$b_YVk3j*5LCg=d!9eU(V{M`(q?JWWfO4ZC=o8?t%io>{ZtFBg-N2cCGACC{7@glI|K6>@ZdR|?mzOu03F$Ozf7q`|rL|cRSR%e*iQml0tUsk{Z-?d^9yPy^0g`5W#$8lI-J}rTljI*!0Fc^wxu3^YSwgy^s=qP`e|0WcEKKV9a#;<Rc^qyPX*e&~KE{<cA3(nVddJkk%fJ%`QvZ}+Ry4MJb#CD4VL~kHQA(mJ2y*_F4A(^^kYEKIPQFP9P(2?^iGXyZi!_1I(f@vm7(8UAX_Lj+K->%PRb5pTN5=vfFH(`|w2qzvn(CfRsX{jg&$<d7ZEKtefSaZ(5rE=zM=*L(H0#AI%mRnsP7lYPlBt8=FQUjrmrO>#G3N@qpqE?2$PQ>@;ZXCIU}mXEF3!TL2fP|~m`~R21w?mFnu-PUHFZ<N;_+m{s!Qg{S*ut|3x$5^PDtAuAiEnJhwJt+xG1{cwhW1NWB~2Q#Mw>pv&^AeG&GSr3~*Sz1XMn#4afA4B$*uxJku<(#wTWs);RJ{!R4qb@{eI1&nE;ze|wp84Q5g%nMHay|L}yS#+-WfSubUVL0jL}Q;T2U)(ft0m;ocw1XVSFxfh`bh<wvq0UKbmeK;%X7v<hG+y|i;qzBi&m3p;5Ja=ECS$}KNkdzX5y>!LnJ@M*gAonVqURA^%olGiv@we3D{my6`?#JwdM3fdA<l(F#LBxwLA)LFR8wzif;Wh$>h@uR91y=KnNJbLZe@vL<&saa1jW;7zfp+-eDR5?+!Zc#w1#XDX;vYnJw-Gv)PO2J6o6#zK`3`&%mFl+^j=WOE@_)Op$j`eph;`Lc;N<YddBK9ISjfDiKQ35ekFt&2SgGjvRnA*`;C=aSJ<Tz{$~OpbloZ=wH#&rT_y2hFqiK)@Ynql0`Bb644cFmUC4^wv=_B9r?*-426Gfny@vMZ$r!csE?h~+Wv+MY7TDhXR+CM68$P9ip9?t#LxssJ@3Uhb_Vl>LfW4({&9d5t|xzP~VQ=E`^q%0S!TZ?B#pm!H#4k|8*5MxIo8$rjA=VhN*<RerjhXCCfy2M1O$PrDQQ8RDkduN2*0oX)asXk{LNOt*WD%dhlqQPb*b_va7ZHiye_@e%w!%Yv4WS!|NAKAKpoAYN62WqkxnT5MW;%&w%UJZsc1OsK%dihB#(sMVH8=@+*E#2+sXWlTYnM@iq!sK^P>BrmHsIiF}h#Lu|Lc-aOKUj10^-ZULNlmipSdO;wrrBAV(_VhTl(j#t&ZgVbo-q#nmVz!^#Qc+tBnfY3mF)bu*nJj?TZs|^>51=iYD;tlXC$9&I{mgs%bGA3WauE05iQ{5ue*CX>_Y9`(5-y1C{pDQ2+`+Dl;AYp!W8U!&`@j$#yAft9F8$eQo|Fb%&GyU?gpCDm3SP!NBV%A!~AIU4EWdyKW`2J@<ox$lo-TeHV#dxJcz-)sKI>~*8`R!QS(VuYUQ`LrFw$NXVH<0kGbKsSQDJl>v>>}(v$cm7CWOm9E&9Qk=jSr<>K9zuchx>8DG1CK)xmz8(M{I+N~gtmIoiiXn^>9b_7pZ07s*GuS5`F)OZFZPA!qOa|oux-YoGaq&*D1!@%ma8Hid*IB3DdWlS^&2zsJ4hauA&qI#j3FgV=_-SX^Y#cS_b!EX|yJ50=uj*h(DmKK>1R1;2}v=Sh!2?RDIuQDfa$1B$K62uC|{wwfmIEf8Nx|?gLWP~_zQzZG8$}RRIEk&rrGEr;ZF+<=A5x?v|Me*|~sk<)tk5Y|y1J^&Xuj;HT<6ASQ5zhGGzwI5XLOt^miqxu(A<R;Tc@}uC3bZ;9vSds5{n(03IRmp3(rhigWciAdWm$-H%UvP_NB4CeL(2!9J?E_MPP98`CCp#no^B#=^$AWs)piJWx>?CtO3LA_yEx0@jb3J(mCdENy}@4pe$yCzNNT#YvOsy&1p<{Ql7`@p6Sl`Jg<T!={k^99+-I7mjG=GP19j$PYH2-JaU92?TRa{j!<xODOWM16LEsX%?F!bHjnd&7AhMkSI^$6=@7cNeDVX^dqGYZd7+}dt%D-|RpiSu^UB6ZtIYP4tXi*Y>+y0D=Xq5GDZ}aa?)5~-~-Qk~YLSE1OHk2<7j#!MMkY!D_^#mZxx*=e@x2HhJ3fc<4z<|2X^ZU!LlKhfrjcMhbn&5NJtMsqh9^s4?0fG-|1T*vO`G`UpoDRVvriVN`nJHF@n{TMfE-AcyMdH3E9z{2(#IXMPs{=G`N4kn9q#waNegVW_Vyay<@&w0T*O0=hNITL%PitmHYvCN;>v_;_ZjXGa;G`YmnbDWtxQ*!!{5+i;^JBQ{2gZMN%^fA<!i44I%2uP(h2M&-yB3A5*eqdwz^CFduezchD}+x>qr0v|w1A>uZ_mFrEYoqr=5Uc}z!$cAw@IfInuKu4f~42;)dhf~>GACbvF0R1tixZV;d=uBrYcjEI6JU|9U{|-J3uHEH8}a7>L-IMAVbb|=m{1inr~*;C^ieB^mL<4v555nPQH59WvcT~nNR4R!NA$y$0eIvge4uz;Gu9}O8l&!7~%7P3K5L8k8p*OZQQS5H!BlzNtuvI?9of_?3`~Hz1px4lkjL<bPnRQ(+^hFVAp;u2=;gt0fSx}vaMn<B2D~|l-T*Yp)~wc|1P?439EexMtP5#X~SC66WY|Ag`GBa-uX2QIP1<L=+VZ{PW{z%S!aS*htd<D0mGt5gJ*Tq(7|TPf(8=znjzK}DgjX<+hFQlMKStgZWNx!-8@-(XJ#p6Yr??<hf;QaR*msgX>`K(R!`|5O=%r=W`mA*t#1??_G}Ov44`6D&CO`|2)jD_uNZY(SYieSJ9u>I6JM4Pu|MyzgGS6&cJLbyf&xhv?U5bSYwT<X)6K!#!OXuj52kQkY%Du@YbjtOsQ;#C>^?kbXzNBCYQpF_5`=3Q7|nFTe+oo$w|t@b&EMq<qYH3ed-y_|s_Cilg-(y-3p*1d?O;5}qKB~DBCnnSEYMnRpBm{4&)Z^UQCU{MB5-7+)v8}-YsD~ZHHl%!&g=wSe+zPoFm=)H62s6^8^RJXVHj#Z7>3Cw(F;=pae84E@v}|HzHyI_7V<p{ID>BhE49E*A#5+qR*iTF^CwFpNd<2RiRy+DRYWSiE#KnhirSYG^o1!__`=+c1VKw&p3Z%1X1M^vp0|RCrNo<uF)jRrT*D1}0DjORMTzqlrea&t`0)4AQHB({`#Apoa%6IBmNSBwGSOXG!<%)SD`clByK-65K)fGoq6*C7UxL?(Bp~l45qmN`*XW;&Dm$`?OeUcuJK&sY;99kbv)qfpXb}R7a|SBIPH1h0WlwjpyeMEz-HK9M+jo=V^P9sWxmm*)k8OcECKN$cn+uh^?5*Gl*3(fK;WQUH23CV8C}5eUG8&WUfkgb(bRH58vFymi#r?NHne?@5fI>KT0cXy%x~R9f%)4h{PyBd4T3{W92&sEOlqg#f3T8EB9tyi!AZD*es+h$U#!Z*2SKrb^O;q=P2ZdgCZFUK!pG?iS=B%m{NB($AK)Z=8I6=L|PpU=`kXR}wVi`Z>H>5)_BH<;{s%N?pxgO{38&I_byM2OA(q%O@KvtY|0xcSA0tM0d{mHKkTTC-dPKB3m@qk9?lZ_B^{pCP}4;dcJx<<T-j>d7)p>HZ2M=(dMSQ5kj;5M?@a^fU^BZ+M6rZbycV0=HPpDwc{C9!&pp!i1vv_4a?|7uplok&=%hE(sLgu&AS5F$!~h8%H_B8um!C7KA<;*!0Uz;yvsr*I<~PVK~bxG!1!@*(qkoY0Mh;z@eh(!ZQl3^*B0gFAJ`$izljSAx)DT7w<PLCllBCArLs{4&Q(h{6<vDbh$+g^V%v07!|<l);Lxm2jQNh?vcKP8T^jlOdaKOuw)<#LSS!n;k=Lq!n4&b5-{2=i_dqsn+h1ee1y@3F3x#ADjp&afu!svX+<&BM0qIT*Pi;I@li(`fE&07B1Y{9#z}DIzUAGoqK-Ay?dQMx^P!!Ti}>>p~gJU?9W<gYcfx<f3C@^MK50~BvvqO^LI^SeYRW=)*`j$5NcbK=LI@=Uk+oVZ>fzFaWSrRT<J$Qy{jBjTP<SQ>(G50XjLOzLqWAEc7k|A!kNmrR0Bat=tKVzO4n_$%(%e%#-dWF8p{xx4PPR75!i88gXD}Tjm=tX*$HoO^+M>e*Ud&a=@S?}qFyO#%YA<#)4%jjDR^+Xl6?@aftmPu!k|5#vm0LxSjVzJ<Uv7AB(vv9fZH3rghQSvyU7)S*>G!J*<RCKD`@rl(nH@!zg1s`(1RtYGU}vljA-V{6z`lYEmj%`Hq?Nl|AQn`UV}?M48J2}!jGH*o+imzup$Z<DX5waJvtf9q5SM*W2T(evLSbd(fjKPky1gnnV;p9Aol_@7VF$S013x}UjNZ=5S!8DLTA=guKRcN_bu%(5vl+Gt2TLP#GAF>D4znLKv;g*VR8f~Eg*v#0MH7}GWP9H5nLzly#PF#o`7mhExuJ;e?kXzUsX;<xpVb6G{q#U3(gMB#i1+MYwHyitEdrv9n_=x?k9`0`{p2^kCqOZ>_8M$vy=xZMVgEB#P#d>4<`z1Ng#LZQ?n<p|D6n55ygkVwhq5jaS8dVo{uP|kW%^j$sSmq!a0h!U)nm3XIchnXp^H$-~uHgfcP8uFhprtpwd_&Mq`n#I<HUxr9=B3Cdu8DA;dMy;-sw_9-}Gl3By3&GfB>Ux!dm!gKo~lNe#dNR<0L7%aNH#S@>egVq6W-6`3tQrpOhP>~n<G$Ck#SFv+_My!c-^thUl*Lh*eXR;tLEsCuvl$PAFlbSn^hSW><j4D_r(6gtgg6q7WQBBzu}Q#PO`LTb16Unb2VmgTsAmS@f?QNrReN};12tE@dxqshWwp7R;<T3Cp%fm6Dp|4Q-s?-S;vpf;w+HbUu0D@=|`VDxM|Jsi7MJ!+CA+9ecV+Bdhv=GF1Kzplyl4HL<ZU6~=R;v3@zJF+-|Z@Izm<NaiZq@6ElEs5AgF7vijldT}6mm^GOuW;@ZZTo8Gp*DbSYugdfFA?U_NhHJzpZSlOi<tbVLrZ48ey?)^XMt>p1G_2b`bVzHkU%OcSD11ORhejxJajVQWV?ow_5XE6(_Vrm%A07zHpoX?D?>14Yd3CEf#>(_wH7OswaL5;1?F;b=)oaT2-px|6XKsgMbm{x@3~9RLH=*DrIa}xHqy}Heo{DUP4f)9WY4wB*LErlOU>B(uHhoxUR5I{2K~#W9I9x!)fqu*V2ZX@;ySWcKv-ek{s*0-63Xohq>q^z_0?^fN-^8z=GeeW!{*e{w77&fa^eNi9*(aW@equF4e*I5p_oVmvbjiD-EMH!)LI6_)%uf}D+W`31rlp!^(1f229lUY+u*j`lf^e5;fYEpJShhsI}nvlDr|{Yk&af-dhZc(hZ2Cn$B9=<cUcq1sb*D$2FRcqxyV8rG?nE|;591wWc&CjC<ZD#4lyeky6cr?r4Y%4AfE3SxsJM&nM$9tPS{YjY?(5E>LI_Qs4PPrMS1nfS-2t94TR~;qifSgbQ)q9<n|;A1*bIxj?@cf_{nWtR5B@4pvW*o$B1j)@0HZ^wNp_h%8r5efNPj2b<?Kh8PZd0!LsTs{t-?^l$U{<Q4#p|_eZu`G-^pEHuKL`HH?rmExc;4<A?qEo+|><15r5r1b;?^v^dES2En-}!Ik>>{!yZ&Qn63sKo_(Fm}f?G8pj&mqrps28<LDKl8CWTr&ZrTzC&?;AeeNR!Q`wiX}ktmxs)YO!Iaa1Ab=Ipj8~&AO6VpNM<I(N>M2$;JBs#zmFVy~{NE+3!I2IHdC#%)IFNI%ubTx1src=UPt;!u?&;Y<>tNLMo?bp_R<cb#YuNJyrBbTqi1{}_Xwl_%B@5xNkM3_uO(_a1dB;7|a$wmr>kq8TCB$$6kdQ_m=h2k@<;CZaHHkhk%R+uJ`q=M|u(LMj6zuyQB&#<|Q<-VOb!zB93R5D&wqb<i{f=@`X|TKtr0)%#V6W#DEV(u{KCu3eiy1x==@tw{`pkZ{1S-S1PfqP>N{b0-2uX6eC!I(wH<*;Yykun!#c%VoXyxWnpq~ky`1?<Du?qeFSjCSu`uA?JNv=90RsN-v{~1K-a9YJ80s$gQNk-?(S|~j3F;8;J4cl*;YXK|TAiVyBog<p*(-u(2ym;n2V~Kjrn>A=@gpOK>MkVum9z){B{=#1*Q8uJh!ZO;6^-;%a(+`fA#1|5En6R0ewCvgwj$8_VMbWykU;u(RVu!;dvRbuW|D0&VguDEAzU(2Yg$+cRvlIrPb;@RyR3<K=Bma<{vqKxT6Ln<ebokz+?#1G63%$nT^Y(UAuyvr6DC9t$TRPQ1ZN+xH{6d@&{5e(iKz@~T0R)L${$|$B6~PLyL_uj4Kz$UY2!p)FB<_wi=rCb{8+naG_F?PmVo1b0So_PhZAb}tG0x!vh4MbAu>xLO9AESdH9IIXMeIFD`Yy&_4wk`Qt-4+)Hn3{Vz6hjQs37kFr>%rOBemwis$uNbSE!z@iL#wGk!Z}*EY%`vI>k*d^OxLEqv)VMwqybx6HDFE>i<z8ms?cE*5W`lK4Oaa`x$i_GYVVyP+|j{3fiU7rI;ZD5G7T4<-=+a-ni_9WK3=jXs5379M+toYS>h4t|-t3Sr#T$aSGc2t1xIe=B#kpewb0gXlRwKk%D_h$w@y5#z!y4n0x4uIs)iE?`HIrq3Ud&-_>R&il_u68&T5F;>!m8h(w)T+0Eo9gn{F0oD`Xkro%B2^7!79q^fr-<R{<|chKCl2l9@JfZBm0bQN3n;vy*F!IsZpU_9b>O|E_OTF~PM+;VTUIUR*9>#}i1r<U!hK*#sP!C1^dx35Z|%VDQ9M%C*4Qsdc=Mfhm)be1ba6s7h)-y93-zOrDTr8Ri;fyiy^oUV{}m^T(XYE3Voh!Q^s6Z5*PTSNF`s-KUlzhRzWUG6dGl1jes8(}D+5A<n+8zfms)ZtD1YZ+!BX>xVeQX#u8*PJy-Z}ic_q}YmH7YhJZbwIeAG>Z||=$n%&0q`&=`+!D;%|i_HfdK!m$PS-7ip`SyGS#+PL$3F{pz$C++VqV(tl?EyycpB6*&<}7EJZbt0(FhLBLbQHp=CwlkYQii9t&`){6hr*awuv&ac4o{(v5t4*;w5$O0Eu+wlGiYo31Cg2|N%!>g-Oa9L93+z+c>3x`ZzV$``O%2BlP>4bL%sd<oozp-_Rc1`kaX)p!g;_bz}Y9ar<Y30&x=e_JfXMg=Ta!j7MdK3P9S(TxR*#NJE%kOEX*6Y1o_w%WTV#wxnMg?f*3lxtqKPOk7No~`10;(!ZV6pxgV@~Inm2Imj+S(vmm=PMeQ{}mB{npue05W8fV^Q3*VLbf~F`WWy0qGiV*WTna-hWL4C*2rO<#BlN;8ZTaf9oiQB5x*O$^RcQM&K41ahCq)WB%EBN-akeD#wKg=Vd|ti=2{xtqoA9R0>lLl&LW-vz2f+#0s%n%4UWuCz+Bw6FdKXPHL5@z8>B7VEcBa{Yw2p5)rbMY37Xx|aS0yClyTK-KdmgWcCm0Bfbk*XHq^hnnP20rG25aD5)7+5kjEh!X*$<eO0SWAN@>oNe1v26C0M6ZvgQb+sIz;|Ni`$!%iCqD2*iW`Z2`T1AlE>Z6>t&l(zJ3NS&n3ki|=wq55j8Xpko9a1n?X=V_(c6TDdqD={zW@%nn*uW+0pnj4LfK+m8nAQduyTTc@4lr47ip<vGYHTq}(n6@c5-mW!lLS!G>TB!luat|%a|iclT^4gW^N{n4DsFn2p#?4%y!ZW-Mf?R!@tW+fJ_3pEwF*u!EQ&NvPa`SXUetSDQ^V~9x54E%v1KfcQ0^#lL*6orjj{YVWP;n$zA&I6gpycNAhqjqpb1MGhB77i9Idv{UEl#Vn}xe$%3-V<)vd;TWj+z=$QbvGpypOGuszo>7sb{;-12Jyh@CGt)J`Mj<UkiErACjG;rK0V4t>1xGsVvUZRzHdKsm8?>Fk_TCi+2dzEq0dHiY9l(-C30nb)^6iE{mMzU5HXRWQx5hpCdT(d!(Si0fH20>>`7D6H{=DEogy==M1;P5#I&EE^h*OV%nbhhHKb7Fa-gW*AK&GAaLK~OTuWwwo6fTCp~aMirg`327IEtXg7$rrTTZh}++?|2R+t~q5L2oT^koC<8jO<3%%@pxEA?=tOgVn=&=XwK_{bV|^&}9=`Rj(%z3(wlzX#bg7F#E7J%ae+hbV78<b1$(K^W!~m>;Nf1t&@?naD+QXM6TN3fq}^#zvK5ts|?mu~uS2-JFC~O?7Fn6WT9qM~jOd#UHKAw}y`!9kFOC>HOiiPmdvt+<@T=lhP)Aw`nsO6Fe@X%6;Q<ZpdAq5s6@*waBz*Z<iFO75T!*R4^z#2oGytb<3<G_BL+Vn4If<0Vd(4DSGPwIe5JUB#jy@(*K!k-a<>xI9c1!77&xsjhY@aBKk#2rLX=XIUzUEcJd07m5GFr5!aP;m0QMfD>hK2^3+M1*scipnN2`f07p}oFZ{||eWW_cDn!qxqcVh8UWbYOj}5PVJ<*0YW_Tk+mH$1do5azGkUt6OT<I~;ojLtJXZ4Gsh>!y0NV>NKE23B$bjL_dnuI>(?N*y(_@dCeY%TkX?`?AW<M}SZ`_##~o5BcS#lkga5T67OapJK!hp8Zy4|F@xhTYY3m14|tOY03*$kYR*mjhrJK{x9TcfG>#evS}oBn`E7&%0YY26X2Zi`nq&?~@KU!RG-X#4C1T2bM69X@2N{fJTt^izXO0|0Wf!9WJ{ZlB3=Uan;wW4nF>-JBZSncwq;Bw?e||$9&HU853w6`K4-;|34pkF+MnLu>*WztidPLlZ|ynG5C$U_<yjVBS5n8VoUzd1T3hqZMc}6tc|zoX?-Vdnf<y-If`N3?DI|Z|60<H<V}~+8wOy|@o_uA=;1<J-thXmo1f;aEP+8^dK2V!ksr6j#T{&l{LBZ{9pzqNcUfCBO5j;U^3jf@Z7kkm&bCmA7IEd{Im(IUVX@KU7=95Ku`>5c3vYb?H!%D1@G77dZmPJlM>8DWnla=Da5cv&;zB1Sr3j{KO(2`v+>rXpD?V5=dGPx*@<5tv2trj~3k<5831W2Q38E~czBshfD<T2Tkwfiv>?Nah)f*ksyC`uxQT+S?Hx&m3C#u-MZ@U)amLh6j1E1oN_%H{&E!H}HpprH;<~V1?QmjpQYQGY@k`OqC=cp_$PZ=|&e!hVJ&zd!RlKadv=;}Rb>S^Be-is&c92sjyzX62=7P3yZQK$l6a`<QgCyZ_z;C<Y)O3C~Eq76xjllMf-6%TJp_+hnaGm2Hnpc$N#j8udcY=X?-AxEvU`OA1uC}Y(qp2Vjdk}WTXeyR#fotMS%gTl08F82~MM{BHLt12$iwE`vI62Ia1aX<2wwcg}g!wX2YZLS|^If&c5c|0^}=hPM@Rgv_)5|u$dfV(^VDy>#xPlQ9<Rd}<&(9dM~8#mLle181`ga}^CTh4h^X(VqXDo)N3Y>kIw5Q2U97)`0`>z*(9@O+x33N}9)?1F}LVFrV;MIW=Ub@U80@~Rx*i@!BA=Gl8qD1sj_O3Z_vJMdk+7r8@`0q00ti$jMmXc*u?LoRDVh7W!5XCj=~zJxH&*aGnDD1QT?1(GbOvt^qqFeQXuUn~=X;RP$~`Q#nXyZ|O(cJdIz3va}6jo;)F=BjqTR(HAkdQSDxZa{}%Y8VxKaSm+{Yy7(&OM=NW!Q!O-G$M&BLUtV6J8|KuMd&>c-5}XN=Q(BsJa8p}(Cz*b8-Id{d?^zSa7xg5y99nsVs*YQybC?v5TlG$CB>>88v2XZ$LRX7P>HS%Y2xQ6(^|P1^iptRPS`q}yz%f7LdP;GM*j8?GkWiPBt#JwjfmxL5TL2-EA&G4aBETqYOwM7&Z%!dgbxaK)to~Wt0}Y^vxQ~0;!mh1@Fq<HAPnEIh7j51<|=qSE=4qQGIx&vjLo>py)LCMC}exdj=++er08|)DqJN+TRZ+J;49^Wa2>E3Fz-CAfjcuC9V4<Rbk*Xkm+joruNM8bUR_!%h>>JR&OY|{b>L_@N0`<km}0!6XnJH9(g8Q&(|LX!ZnITqc*=|3M;jd*vxSNtrpei~-vV`zI52@ou-f|^``kaQ!iEe!8I52oR9%%TH$i#(9kd~vwPpksQd8{5xLm4e-%-+I-T`N-!=hFqwEfH~&T0h!",533043),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109718},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
