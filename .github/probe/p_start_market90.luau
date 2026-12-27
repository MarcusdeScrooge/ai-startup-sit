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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpjw|D0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s6te?5Q?Wo)un-M#4*Z~hJwNCc7o~+!{bs8s>Xmm>s=D=5-ErC3>7$`*JR*^1+y1lvz<*7}>ag|-7&b8s45jUxsfsm-lu}BWL}H>Oq@skR=}+lTDLcCo{sZs>1_T-r%SHzd0c6OTL<!UX{-Vlz>(@Q2zO6HE+sBIMloR8Qmv)rW{=ZXAq{HyMTK{{q8=g<Y<Aw5ri&)-f;~}3Bh4)=N*K2JTT7Uuvs#6J#4YCHuV|}2lPVU$UlxSEr2tfuBWUIARWk3YBV$<afr_IKMsW4Xc02ovyG9+Mci-DL6ZcZ5hbK>%ct2i5B1|oaHO;7(YjD6PET>dO_>n?b8yxH+!$NS82RfeqbU@#;aBvJ+9I1e4oWg2xP9FJe8lL{n^tWy@8pe(i8rb+A>b~>|%vHJf>u8yq?zFutY&z>!7{A|-U|2~ai!aPBmz1CB!?~aX3SRc^c@PmD=+LismvhEBa+^XtWYyYLR_Pr*01q8srg}1oUpKYD?>7;@aeDJ~wet;7qR6jYH4c}_LHKp0=cUwUTY6#({GY@JBx;%5x(14L`wM<(pg<i_Gf)6ZQs4}cTEvhbIWlC1Wp0GB=mCBF6|Az8Ht6e#xzM^n^oQE>GoJE{{D>0_san6(>tHh7=Tk&Q&(lTcHKa*`TbqiIq(1H_KB-DF~wr+s2zC(<PaW5BJo;ibfIe!q5NiAy@`J*@(X;}_*js`6t&OV<r*1$iSe=duofmlcN=Fh`H4^|`Q+WY5<xJnvaTaucTK}39zM8K<IBSSv9^MYc0Mk$<C%+z5mnuxHHCP!#BoE&MS6kB{wrcRwZQk%_d!`D_iKZJ(|AUfc{!v+V94Fbs60OMk*Tx59g(AdD5NG`GkjMvK+S$r`m7!=Mr9f!kIsGOV0fD<JsVFN3ungNt<uB=k~t8K6SeF{7+4@CcWr|S}@O`Hx|3W%|)VOug~*=G}uiL%gy17)}mAy5HwUQ;+YkE>32N*iFpgjXNXrrXD(SSCPHrbNG#QtOyarfI?FI+O+pbY_^tUME&)7rM$&RX&2PT4O3TlhzU8X%MWoEUPaCPirM6wx#kbm_q6~@#Re&<z<;AAfSqsew86&Y2`PrTK~=U;oJBZTOASIpW&#~>g<THo7N*3-vnB;nl#<ylx?ZN1>V94A#j1jv!WJ8>TNikREsIiqj>ez8Qm#Slt@*ceUwLegeRPoWl_M>@<cq~l`7DFTe_NF`a%fJf{vT)2bi$m6l<lwcs8Dp;(t$xNCT8zq9`q8s(t<0tx{_nW-=I9<=c7j`1?27m=dM69lwq=9ue2IRWbt7P<S4CLq&r|g|;Ux#B`jIOw}XJ$uuQrju#@4NF)-;<nzfNifAdt$E%>a%5<DZ<N{aU0Np)f^nCy@Q7EN$bNJx&CUswnFulQW8eexDiDmDN)k7W;XyXY%2w!ReHde`@V4w8b$M}nR+hmi|ue4gN81#Zx`PW`9R<1_T0KBV&<>vG0TguD&n<l+x@G00*PU`VGp7ZijzRY!t^m4gKIjJUtM9O={JMOd^#TJ@EMM4P>Xn6fL?4UOP>h&#_%4Pc+H(iH8<ICw&%IlbZ?E8%!yYl6n)cf|B=QZ5awAMl#CDj`ACev(eL>5P2Il|<E@UNsqNU!IUcu}EP3P^sYTikwnOQ#|VPkf4ON(zv~Xql^er_}#a66R@MwpnjzF@<l%Vk_OW-ev{mFE)u~Z`EQXNiCBy=gWrkG{T*H-r*e$uiODG)uz4f{&3NhiSeb}%D-j1%+DJ(G-zBrx}!N%+H%48s^kxs$_9n9w583KI3sl`^IJlI@F3o-Gpa_`qLLa{wWiy$F5f`pgLj}EO$HFF^zl_yMaONj{DGSbUKNC$OoGGVG|9>9PyST7)9H`Qob*0PO;ud>IFIXasyd?CJVWa%9m_Bnt;_t0a5~IauQh|v`ePmqF^r<JJ~Iz8?85$G21Wda6c7X!H*XNvrYX&sF7fc-E|CrcPQhQxgVgA^g@OXapth~qMaFwIrYLA0C_oHM@GxIOQ-+i+C|pTA?H!!6r~3DKsWH4+>7&4|W`Sft!2=o11!vbQzke#Fv?NQhW&bC}mR`$p=kRn*l>K$n=;&%Lt7XKeU$2aAvs3+@ALl9%nG1n2R?qQSwIPV5Kw!tq*_#*D+vVXA1A!ze6#_r}{hO4%k#=pocE1++lOc63kq+!s5rQZ#EN8NF1!xm3FyzezF{yNEt%b<6QDgGdJPdB}gQpGz#44pklzO$VRF!iB&PhGHB`nk-Y<3xs^4sh#b73wD6m^;IP`{SJ%of3*#&ND};(fSRW$&u+D3xAd%dEUbRzy6Ddqh997&Ut1&1=V}@OTRCgy92Lov&lWfu`ap{Hl?5k8;vxgYhu(BO_Ffc;FgoDYdlYeU8^&S0gIQP69ecqmg%q$<aHWoI5A$17&XU`peS$r1GWLTW55s_0toovO11U1v?!UQgDKItPVgBk3;MySgFBG08fho^EB|#74k$v_xobm2aL;;{gW-tmX;TUhigDI-1G<E;Ktya_FQva{KJL)i#xpxOuTRa7jm0W`3NUW-N-BIL<<%W0R|(Ou)NklFku7{KBzL3AOtD^)e8<n3zk<Iv~ZF?bO4c|G8qrYbO+TfWCl}Fs<aTB%S-z(F*dxgt400MZ05Ld=#WwU^JRmgQC;g+=8O&x7fXA%bZ|IFCNZL5CQ<(|BaX@vVLAwfy7~|!t_ek#OoEiJTz^;S+CciULSm#z>?k!5i7pVP6M0M}_A)P(TQBhCE0<mj+xF#KWW`!677>^0CFW6E{+?JHuTt%!G=`W(B8W4{2S!70G;$7Dq67%8%7mg!nGC`VY^ikwke4PiCZ;Qsavm{4I>`zN3FQo&gVY?S>pBW*7^vtv1}LCIHqc3V<7rL=;K;<pWa>A8mSy#+Pbw(V<q_8jc}|vfB0Yb;?$bqb${Ol}dBX%P5V1f{hXa+s1Pibjfe8>0P{K7<CLxk5FGJGtTqC_j+=<1F5Me$Rh(xOLC})vSf1gIv-$x>mFnm-cCD}j!;ON6O%pslzb(cYXk~>l+k)XzF%gZDgr%<RhqHa+oKi+-7uge^L#c1cttkFPVbS!)87v^aza~S%i1&4ua?qq#1B$$qgh^M0^5DXu-q9SYEfiRygcg}&~3L%M{xPS#5z=0DeC?N$FRPX`^z<{!0(%}*D^2wCRw096gsmYp--`5nNFUq1OA?Z<fEI3dF%pJ-inFPtm;~m#ku)8*%4Dtc;0Y_XTHK<^yMH!N0xQ+x93W;2x4D!0l93YHywB%@LNmIuG1j0mWF_t}ea5;slD&~!5Bx;zkaLk5=q7Eska!FsJksQ*Zk>)_eJGj9qmt;)I#yKFzNp;$CF177A=@xSb#X12(0;+x?hCo}uu{weDY>{oHb&J$<MR#>H5JK$os5<IUkG>JtAlkb+A7(Sv?=^b9TrlFy93C@!KxI1T!;jt>$-d8i`t)R%0xyuQL82VVWDJOiY<gFPUM3==nYK9;fxTza<u!6;6&6uT6C-6HSmx}#*P~qFQ3fM+WoD;;&S>_2sf}XP0k-)t4c>{t%|{j6$9Y+3SJht#4+ljL$swE4Cz64uhVWKD$*i=dt;X-I5@9%qWJo$F2&ru<L8B2;Hk~qtwmeCp1S$wz-~{QCVod3!^McH&QMb}0FTPGp`T0*N_1tRb_uS~MTIR{B)WCCTAtp#UFj}I2t<>?q79Vf3Y9p#a$mb)|qY4N|83jLz5DcXVc@Rpe?fJFkNz5T9Oqtf&le|sM%ITS{(E1c#D~O|=*3w#wQ7N^H7Gn$_+5UTNNZr&lUhUS85dc;+fD!E2h&<9$#-FmI2N}PTpaLT&*exB6NTE4f|E*GP7%8JnOU3wYM4PyU;-NhXUeN$NIy6+g0|(8sF66b6{>zU_?Za57_mg&^qr@j_?6lIi^DF#VHYhND$IVi+y4b2oo06llTsWkE+d4J)Z6ev=)3{h{2M*Omqq4z)b$P9|&GGh5jl;HmNaO$9-g4A!l@?3tQ(_*?R{Ab2`wi>FU*n|MOV~2+-8>e)Qkvk+WQ%o5*)OG)6VhoRl-snmgA2a6a;L+sGAq(E6;lYUr06_yt8|mp`rp1E>*Z4MP1Y%A#nKH!Oho3n-mmJGiqJ%0R4f&YH_TuEzn1=VTsIJGZJk!Iq}AismUCj6470so$J<|9*)Fa}Dy6>$txBs%P+2s1R2P=DzxkxMA%<#O!Inv@lvVY2T;KmKJvV5tl}~kRbTot=jLADX<Y(4Ct?JwOnan1Y(K~Tl`;tyc<D`C}hB=%`>-T4~P1>TFNt~OU{r18<jH9G=TCHX?%Py@)IESL-9L>ZznT^wKmo}b|&M0wzrH#G5QyguT{{*NM*vpK%ohF-WL_<=KxZ*x(*3+TG#p!7-RhLo?s`7YB42^6*TxHwh?BQ`888Ar2hF80CcI76~C5@^2)DbCZ69!JtS+sGI?@Vpf;)P)_gCjnfis}RaVVI1SepSE>83X!M80Nbk6^5v~BwAb?4)t*apSG-xDF=5|75qYQZ{YZbjwE+ospwr~b;_|C<l#0ga%8RHI!t4wOu;MjipMN+t$>@Ri9Sju5%Qd1Lx^Qq%S}fO14El@+}hY_d=*SEogk%_cR0mCc**-f>2RS@-||HxL<kNz(2WinHa0l;(2+YjbfCdQ{F*Z=rz~YhYO|)pbd-<6N#5XK1E)rmDxd~on{)uORX}&F>kfl>URu$iD2e=)@!WVnf8rF$xH=KfgC8!Bw*Fw$G{}Np2lA2eeH?{>R|+s&WLVlP%Q$H9yViKE)LoTHr^%(6O}Y|Ex^hX$=~jw?>D=ZPo7y$Hs##%%RH@x7iUfVxA+3=xf{;*Eabel>%7-J4=fWZVm)Xnij2bs?3StdwcVuZrD}>+FwjhECRbQ}<RF!?-f+Y$~x>Z5}F|b51fHh^bQY$t5haxMm0GrymQBe|-itWscw5=kmHD2zhs_`^loLUJKWmW=ZCLk;C1Yr$cT1H2cWz5Ez%-sQX3DmjE@XCHd%X--u7K<f@yll{BC6f<YZBkry!&a8QK7~RQurelGP>C>f%pp-{<WuygrC~L_Go#8lWm{@Rz=V5|AEr=uClp*r69ILXV*E#|f#_;&C>hj|R4LnIv6|uv{>xV`E`2M;NeBMCusTD_J{SnCPAH`%Hit#UtzrDypA2c86i~aGQamX}C7;Krq+^3ekur(y==dEQe&1)!l2g}=Ddke1WD2@x{Ls>><4OfrXeAS}+B>=i(RezCFdxrUd@>k5e3LhMgKxO5%djCM%4DjF%E}WN8SxGik*MM4$#em!>ZtUVDz>8mfdB%NKmZsTl1L=-kW3(u72XGQqf62U4`j3mB?&|@2vL|s1|fsMfCvx(3@`uyNw=;B4{Ov5RO2Go-pfJI-TW|#JoeD43p869O@tqs_g6O9N{EbHq5H88dw^~;E~dWQ%r;8?&s)GJ6LdTkfD&mK4?y$uMS%Mo4J!{IRRUEEAo~Hd*gL-!z#bL%yl>FHl<GVIONt-gl?b!`vo!M4T%+;Q&T<#`6QctZ>w-=L6j>!My}mV$ex65c!LrytS#*##Nbl<3U~M}Q8HAUtC;Vszidck<*PSQQs1XXlcgU<2O_*yi$|})|Qc$s-I$>s7A^J4l6R=?kJU`>|@aB~xQ+T1r{O926mt=r`cYmI|!I>Wg556A!2g;)B=h?>6h-3JgMFm3^7A@Mr%odLO8Mrv=cd(jj0WFBp1^-4rrx)T@&(p6=?|pT_nHyUkW$#sdokm8(3byv<AIv6kgdxq%?&wF5v1+yL(Rx9Nmnctb<a9PYY&6b{74WkUcQAqV5?c0{9K<`le+b^mzPO5(@xqj+W+@=YMZtGQewGO4P0IwG{AXWj+@hx-{yO*;!0qN@-@z7;U*VzdO~H!>*fmQ}xwAc?v2<dVg9YQXO=x@-)fPsAs0=|az=vvD9@XF|&DK0{GQAiE2~Yy2?RA_bI^2r|kQ|IFV$6EaZm$tNsIX=BkzfDzeIE7&VuVQOhads4UI_zdgpu=?6PFnf8to?Uf&jgbWh#n^G3jj(#C&>E;8QnlPGNLP=k+zGHXLD4_6IEZAb@QYefG!~t@x<ZCQr4&uSl&01JECd6)aziY(8MeOc}kM|1IJy+k0y16_#cgs0Ze}g>2trLWfbq5iY@kH=Z3dP79;kex3@O#|&8L#ni#d(X&o+2#?}^(g`<#Q&)ar5uRR>!ftyi;Rz$A3;Rn#Nj}C94^~@-bwilbPYk}!6@eJ5ZD}rsYr?H1yZ^&bK@Lagd*$+F2r5^5-A*;bR@>4ZU6pxVT4pSu9g}$&4S(Qw0)}kBQ(Jb?O+Ao*s`dX$E(1X)g%%j2V0B;#rdb$^JNnA8)_=-%PQ$j@m(Pn<5ndXt-^@$?kVMSSvVP9OE~{<LMX;UQ&han{Sh+(l-jW7MekhG77I?$bB4<1_EuQ(r{w9f00wPRK8N<#_cEBsF+dDS7vZJPrTi?+h)?G;PRZ&r9bO$5hlL*0bw&_>I7I;d(xR*Lk84d$Q;*fI`sSo`F>KE!J#=ldLYbgl7fGZ&ky#3m3v~~Uq7{iW<+%3wjIpTp`+WL+uVr;5St%wn-s+LBp6k6&gcl3xStVx=6y0e$h&c<F0n$><7j#w5C1tx!+Ci}CCu{Kn?!^<W+xjdz(ipO<bEC0`z0BM`g2z4dHv!0-N!I6H)GH)d_&vq@7?u>>`{fk(M+yS$>Y*Xw%{c;qo4W=#kDDVVQM$Q5P4Bo9gaxCeBS(BG7|Hsj#@3mnX;3tRov9X6%YjnsH9ZMUyS5w#-4%vm@^zb0sgqWRCtr^{pn{T8`(bF`S7V#koM0qtqyadt)EDAVlZP5mWB2iv3;zd{;eb~f|RH6o@#}kbJK-i(_B5Vi8gt*L2s84f3-QK=&kS8y8;%gkfIOz-5V%=G7?TiI_*sYYWNrB`BfV2N7+P;)BxKOK5;zLLW)8Ws<V^_pMxJTTg3h6-M^Te(5wBoOlM9}#;)ZyWCN}15Hx`P~pi$@20;$5feIACePY!W8T|A?WLnE8+NVTV@4E!fIboronEOrW}jF}C2~N_?{$Mv$0j$P>esvR~`DthgO0MRH=5t`uJyv^YiFv$P=&_CTyFs7lUQ*O{W_?ILDt#5P<7&nnFo>=o`9&4D{CR?Q*$IwW8GB~<4zjP|&infT)VN7KapWQKb$COPrr$-<Lir>EZ<Vi(rg8(n1^Pc0ONICHwc7V{RnV!xj9Waj*_H*VWa*E^;tyXymwOSGPQQ4H0gUY`<r;eAp{ZgCHl2$gHwOyeHTk8z!-27+Cr!tXeSX3wo~i~?z^dunk)j+?#kIB%F*b&9VqjxS6ev3BeVEGaEB?2Z_3e6<McPYI~6J};V@*Gd+2E{>atn=`k#D+#G%US$K1EJ6}SvPvdfQqua(nefBFO%kC&BlVhM5A%>{$SJl1WHc&oGA0i%RjTph1?*jxUKeubq(^UJGX^yl*90f+40-91cl~ZmU;g^c0u!M%Ju76UPg;P3d!dCu4tEzo`wsB2;BZdTqwmHYHDNpmPpCj18V%8c|DyMh(Sb<8iWjR!^dU>RZs4aDqxegj+t9oK1Z|y%$F`fTk6}!)=9Z)+r>^&Pk^c{&B0`Ln2z=giJ&ggh^g@xAj#Tq!D+(kWHUfLpEUg2Km<MKO^?ti1WnU)qcy>di*w>a!Fh;c35TQ;2E|{VO<0}LS`)L0{sZ`OJ4&c?t_y{&eqgr<B540a9Fz$4tC`6EI|5Q>hnbCeKT;x(B=RI+}!BYlz&D!Y1+~*bVvk*up84<4{Kn5MkuOPsMH}LbJ;X%LXzKI*&Q-yyq3tVr-#}x|c9Gt!4V`IEyf`akgc;@SXQXE?L1KBb0Mdrb1APbD%opcEEwIB=M#z-=x|9P%}hd>9?a*V6_{}h}io?WV}ou#YIqb7qWF(=WLvdf@?OLqWrWe>gWWozcETbBnA%>F%Xbcc0MsO5Y?*`dWKY#L9NR|oP~ov#N{)$wvnr}mqz|IOJt@YdHV9#d?W`@v+cSN!0~m(6HTHpBApN(0sfMJ{;yq=r*v7a5tU;z2i=*?~7hbK{YjjY%6zN_MdZY5WwxjRDDwr92FeQ@~m)l&pU6!hskSw6RQtkT)_SznA-<oE<-sF3dJGAWhR+e(D6|D9vD`F}Y{91y6t$Da<PV`Uq7yF713_-4GP{yMdoMoT5bcXycXVg6kmSqqQ_z^pm?&fFT{oz6U@?sGA7CyB1vvOJy0^#K0G&TPSF;q*1ukS+ZKORD(kJ=MFs-7}QFfCOIuV1=L`#Ai2Kx0Zp>cdnH0yK#XnUe@v0ztnwmjHyCd<k!lCLuhF}B`WHpWp<Q&genz(%IT}nD5qhQ#g(YJyuh%-`RT{t#q5oJ6C5#va<~zy27XNtiocBn1UXyi?k4LMD(QMrpMh?)S&d9BL*#2em_HQuW?Ei|!Ih=BLd*$t5O)z3s7~^Gyd0-0&it?{%!AF4bY<b}o<^$*$=7>7`Ey00w4K*lubt&!Fpq}Lts5>ixtoPOv$^Lcv0bw?Wh0G#^zd3bvmX0Uq5x-*IYe*!~19WWDPWI9QHeeUlNf~AcbJf2V!a0<S!Gg#t3HD++gDiAdy&ju;X6-F~Qcqpn9G@SsCOE@y7i`2Y^Zns?h7S>WyIDr6DD;f`TnOk5pfGcM#<|D^wSAs_1E>p~GQKJg@=Z0-Dhd+4G2f7BHws!@p|KovfS_6djQvfygRF?-Fe^M^r!;~>D<rLNK8<jw#?C~{y6r!`IHCpe=nn6eFW_4BaaCvh`74ArvFTeq@;00}TgGO?!djh;aLOnZ{+$($<Ryy8ZoyJ7@7u1qZQH^JjH{}5fEMfh##$4j5yex4mt#;|bG33>x$m#Qw9=tyrS&x8_lXskN*=*%%TL&ecU2@F8ROK<eeGmC8!Kk<eg9Uzl3{U^Fwk|8d0+><uO}mF){XzmDy&2@*t_j0dA2!?*3loDWWg1%pt7Fk|1hbzPQ=M|xScv%h4}7Z0HkI-8J((2Xvinj(mBp}<S?-OJ&gy^GjLQg>BTxO&rM4HL;nq5@jB8gp<gxWk`P#kre=$j^o0+Kq(s|Z@MbC6K<txi?9#CpJ{9`6TP_hQi&`~~zmkOa*v7ejW_^BD!m!I)wO;O}t-2eC27cN}pOvew|FmVD2{Xl)fuokTFvTF9xi!;e4(ODPRi=!}lUCg%yNABO?|3DOg|E5b&R9s!KKWt*1_AGF)S@)}HE!&~a{mFryZvLGHg@Z$hj+5!$ln~U-Mrccc)OR$n2{_ghGKMcOPGej$cYydhU>Pt<Hqw9Gv@Wf{e}R0iU61WQQL^mun{u3jIg8uHlY4ccK31mpkQ=6kmzS4$Qbc*?eec>JKhIVzl+)PfnIya^pig#sDcoXf%KtsT4amuHOuk2xG5Qr2%6yLr~&13?C&G;G1%ll62hif0r#z9{bku$6z(OV%WbF4t%o6rnrtVhoJ9G$j}ZKp^RrPJt#O-yRn1o%esbgR6mHP1XHwgqus}T=E(wF7!fsEf7?jLp4D@QF<BASrfHXnw+|8bnHg#$$#Qr6VyOefvQc(l03XbYFAR^~}G=a|zVJD93MOK7&9S>ytTmgj}F_jcIhX)d4Tf?i1h0qv2u4~SpZF0)NfZ1YkavVG6<>RRJ1A(E?<!Ixw^LoOKCa2OA&4AA$;-_BbdEHzl1J`hLb)*8gdep_8_`n)D$K4}!)s(%P9I`oa8v7V8k;2=3U1ug>nh)*?{aoWhgqCx92#1b9yc!AiTyhBSe(Q_(Hb7??sT>vN3$`jKg$)q9EDJh^(v49-OXUKVOSG(j(zl{@W%YIbEEASGSIz-1>FQe5x(^G2?#iWkPoZ4I0xv)TXF3>v30&6*<RE(XiG)R6g{O4uayp8qMFTttZS$<%zmIj2D`dGgj{|<q@(Uk+Q%q&WSC7q483C|G=tX6Meg=^;wapNe3E~JknVRJTN&Y3|pW+IU%$^iyg!6)Nra_XFRLV?lz#_K2u=YMh5k60o;HO$O6Up!p=mOvrd5HYGb*0R#hbc)@@m;Y5c}zt&1I!1CJ@K%-m9v6ca+%Tc$i~P;HD?0758%kdiY{`Yc}w`gGX2TerMh&L(iXG`Bya}=fB@Cq_*<P*cGXoNF;0aiTZoX#B%AE)LC&Q+M_-0~xurlSN{FykJR^|SQTAY8h0W5TfDMU%i3RpMXy2f3XX9_IOa|X$z+W`_-l*p!#rI2#s+!m~tTdU_0zEG_KpmbL=Nls?&=MWMZXE6_JG&w-#<~~=O$_j6n5QhRb{PbnWhkkE3b4q}N0IuCHa)Y*oti5|x=vinSngT1OE|TN*vHle89|QISh&FG#-ffi`1*3~YN{>*e*xCS`JMvXPT1R0gkGG5027@#^RlzUBl-*bB+v|pHy<#(rBfHe(>BR1Xp1NSE&<7{*Y4=r;fKE&6Iaqn80v%v;Rv?f!4cn#rollRcq1cjz~hXha#Q)XyTuyS1}(Sf2Kj2)>p%_IK9QlIw>S7}DFoBN8%rfw$zdiD>gmb~_O8d3Ub=)a@%Vp4D93P=dt@;BQw*XyiDVuXn;l_4))hJnt;H0K4)d+nFZ2wa6(8B9DsXqKe?k`|p`|u^vn;AhMNTAnH*LW>G<?nz8AIfcLcoO{%CJO?iCPu=+9Z~JFgyQ%pvLKyP10g;-S}Q#Vi~)djiR{X)V+<bQINwQB_^~E`VkqMRRD8_fYg#(c<oL6a4Bj}^%%m4v9cp%amlYtRoT8yPEuH|>USEr2SqRVW*A9gy%k2?=KBu-2C@3s|A0ebg(8-Bgy(JI5AiitZCfGlz;!1?OrF>+<c3;nyba`>9JhcN69cEzoNkexu;tf5r&OK10|(*(d`x!W+nczCo9Ch04LRp?#6FN5I4zGU5J7DjT8|Squll2;^!e4QH8~jTtd9`0t?ISI)Lg3kQ4dbzs6s5)EYpO#MA$d8O;$9>h*Bu*zk6``>|(U|VY9BYjNQ_qE!%P2sLLB}L*i#%A!E&a8ylYu&-XV_hHo>*353e7kWL$rw>t7vO@OsfDBJO377%SS7WdJl!R0m*tNpz!T&F?w`p*WxCkqrCbjAM?LI>qMO=zZ^q^S~QQs41_vvK&?bwpD@4JrcOsCIy8&}A`qi-JhMEPb~RYXdpqf6f37#llT-o^DD(RE@TSo`I`fBu6!bL_juIZi}AdcUY1m4^J}#(0bFEzDOdS-(zI{1_QI-bisn(yTnzU$CF)1&ud{RX1YYFKl=nB@>w_3-#xr<$IKEyNYb+dIW-`(#3Qd?>?IotG4*R`RmMZL>GO;;2+3f6kDt#O1$sW4lm}s__JVVacyJ<;#jJ@<ZOu%R1a2xm2E>B~GR8rsI;lnfE#U2{F3j5aRMWt`D29P%<{;=c09sWxm63~B?~nHm-zf7#R6Fs&3^^gDr^K(M`wGaB0QMPG&2ADB&)V_dEHo+Rw50rThMz73>?<;oH!}-+={=uzVt<29hZn4X^BlWtG$E@z{|Bj*Sw*h0g$o?%F-4Sg$MmPPoEY_#Na;Afz!(=P4jt$+5ofr;<@d-$WfEy<(#a(mtGthaiix15a;%R7)4p>O;}BHN;3uH*R(5A&h`%CrUF-QA8a=lIvPch5mLP3tsRwU^walIGO<*`hb9`xGc>9Vr84kOg)ay(7YQ^Pbi0jj83ao0X_E{zR-%~LY;9sB@!yJc@le>sbS*|RaD0i?5B_{F8p7MK!Xhr8a^~bJl<wy1h3fZAMExX&24#k+PX(~U0cGI<2X-{i9TV1ug6ULyZCwg@{y14bYt77`4o?|*B$y8k#8052`J;O@0Yyv5XUyPX)qPkI{BPTfnCmY6sUT&aP+3^us%03O5G*zG-cl=#bZcOb!s;7ge0ITXr%|k-C?|56iuRjO5NlsCk02H%ji7Ky!G%a(~?_a-S2VG-^`~z@yfc7#9+7$=FZ#M}a?NxNOy1tEo>!c~Oj;W~*SXiu(VTGK`pbjpT%woBQCy8yk?Lquv?McZGrth)(33L(uwvhf(3~#oV=X$z(e?bQB)R`(~*Oa-xG*DlroGQ5XLdTt`8bI~bWAM#e4{<u&%X3#z_9qMpBIl}Ahp81;{{|L(z}bdV^WDTdnQt<*=h31m^uB3dU9{KA_@v|mQ@or^(eK&O6PcVSCAI{{dLJ7CoWTut^0mWgW+*UZSb!>yMVA^KdlaBnQ*!k|7!@Rsbc?{{jW=RTk|zo9BinQGoWu?+mts@uHD<2#b>ZQAPzm&TLH^JPyAU-anuGmp?Y#&<5?Wpf(P{!@H?L<CK>DZd$bS3jnz|LS(B7v8?$EFgHYbp=cBVCOD!8{~>c6H{tXm&oMkg>I*DV&!ge2Rmn28ens@@&Pt;j^n|3w-M8lvWen-jz<8Z-iIlwQ>@OUosL7vLrgg18K}Act1<Ni^tp`lcS1Y~}P?2!T>xE@7}usN}6YzpY`zj2z|xIcS3|Ud~jMy=VM&N7Hcn>L<sXrX&t(Le<y>EchZocUiL*i(T*xDx!cL#;_)pOBIQ}OpSMYQFKR0Q52Od#*epnooeX~3sr2M!|#l&-?zwrg1KndoW5mdXJBIdXK17L`2r;<ge<@c9|q8-e305?SqFd_v<sI4reUcvl9-jjWpoX+dLQFZJUD2y;$(jL&y7s=Dnw{kxQIRL9~bGbZXN{(5VcV!Q)j9IpW)1ssA+a4-cnSOFv~5;tgJ4Ewa6ovUR-kM!u%Wdse+!dP~@nySVniCOK?k>GIV#oL07FZ{z|_op^AO8+nd}3m%i`v2<lHdiG8@KZ+Z;JEqz0zB7Q+v!6nZDL%aiog-PD6MAIsPt9y0jEe}?SwpQiLw$|u9!t=i34q{}bQb|;8D_|6XsPJyX?5=@hDhE%{@?ketJon&L!DbkN#Gxrla0hgzg<{9#(t)NgV}NV~l_bi^EZY`cSY75`DHp_KAQgS|8G`|sF7nKuoaK;qEa0+D<V*Lmn$5c^0kXNPmbl1G-G<yDQp33>DaiJxlT<{TUy&8Issg1Rge}~#^$*Sp;?Mbv<*;0*ctGMp%48z<K+ynFq7|b<?+gxNcw!%c*quiiH7~i_tn<{B8wK69wxO-4?wa$jWEC1R-*)iH*VL-WhO>@%2mYf-{kSH&RN-~t3SZt0NWK`dPZBAF1#co&6sfb*FOtrBUhbGbKGp#nYI=R&z0ozEWkG$TeieE2m*i%J7~fTIR?fsBg?Y*PszqJ{PG_u#q(Urk8$~61a&Unqc3l)yl56ae-kl7r8}h+mu;}JQ2>1YnOd*-mnmCY;bx$>f@GLc%xHC-IE4RFUfJld^+n2a-@n|9H5<qQZJV{9_Lkv;*J^&4}Y8F>8Z*P3ohk-;kbLxFby8svq$%6~0-d>&(LOWuO?Py01O?GdlVX88{ZHD?Zw0nLC43ZoU(MqTpD7v04(QXUAQ4nlsWI)3Jr4Jst-6~Z>7Lskc8fKWI^CZ1t9=P~XU*_Lz$L0x+QYLjnp`(BqkxVrMf)<ZA4Q{nl*B4YE6TD=)yvJC%Zm7Hh_7yk^Rid+^YW8tvVVP+PR24jr$nq!A%cM9DJC`2=Q%`D8_8(nDlm#)72n`qr5-xTiz*1l=Ksjo(^sem+-2YE4vFYH{s#gR6o~HpQ$BX$7Y-3*&tL|DWBJ4UaU&>(!mSth$1JvfK+LAgQTb0lcg%4R=+yVEPBbS%5sTJZ7^)qDI{xQ>IFab&>8PF_O7Nu4dtY!e=e|=A0Yw!y<Tr+>p;s#XBq#=#Myi7wmJda-?>{KPlKI|D<uBz1lTCNEmp*SzfD}mDzd&iM0G7nMa91mEf7rUEXOcjgfyI_QRQ?Iamppq!SxJcB!0xDR8A#xQ%cuioD;feGj5`-2o9f$Pmov)6hCHX3dgLQTSg|+|Wgm9=2b+a-ltuhiD$Z4ZWm)Fz~?+&G#hzkiJ6cv7#vd}3S!yqnI$tN^`@hRn90s!AafpGYNzQ8{-8ZgPEur~vVRuqkqSx^8?1p<T3#6JaSdrpyiluuknn*mCyLMZ-oo|t{wMg0KL&c|Qdye=U12x!FjEco*0WQ6;~hUm-3QSDNfKr4)SI-m?Bv?G_yit1-Slg#u6Ax!?MTcz+YFytc}{uSTKK97FT^(U~hjZc4E7v1J>??iQr)|^FQKUyer#&u|;mv%qr8VwclWfkv(7t_Q+Zf@`#Nv=|%EV-%ZESI*h3h?sSfT?1oAvRviHKU!Odd)tOMc}H~B!QafEbg`s$C7=e1zmK~heg3Q7$_^rM`RMw^dH)|K+CputH=qXk<>;t(Fr>_qP&<o;iNB@bKG`M>&Vd{n^vjpA-yLA{DaNCmJ08GMn~vgD?e((arx4tEWb*Uihva72+<G7$pno3!FO$64u0wX7n4U1BM3%Iuzor9J&t=FKrLF}Jr`20MPH=Ennh!BaSfR(`kCm$_SSDkah!ne^fwwFXG6EU>Pet+++|NB_yF~e#YT{}i<jWVJ@Na)mf0awUE1gF@5pe+EB$uuLhUhM!!#w=oJje9HH~|INV}}h0x#Ws^-OG(fM}&TzS7+bhZ4HM_t`9g;PTf_!b%jY!36`u!4*VwbE)mn`4(xBg<vcGQdVWWSuz1Oc889WEA8|S?ny3gxe{|u{Xq)NXR7*aXj9=55#5R0?vrcDLzNET!5kOz<EUm5Q6Z_l31WUWRE)wybgGy9{&&(O|K^C`)sgjQWpA1_oiVS?M4ijCcF;@78)phq-Ml**bSmnDAKfkvhWewkI+D$?`LgMk{6FPEnL0hrLWTTs)Z0|GIr71RZ)7f=&`gk~225EiE7dT3gpN)Sw>^i0;C5pQI`Z=j0Fce%!O5;6eI-Au4*3|o2q(;&xpfHjf2bF&NC#l+HYBPvqs&cJqik<Q{VwB`R_4ZTo8Sm%O~aIlRYhj(uQ@x2MbOvvF_SJlPUCFYoIvxAJr{IZ_~+G&DbwB-JJBtJ@5KnS{B#;Gxh}htD)IO2G-3nX4I6A*@i0haife%Bthi;BskaK=r*os!rO1@>q_+4#e9Hn4?oZ|UoW}suSQPe=1@ljDaTE~W;kLrqO$T>c0Kfg?lqP)QitP)mrhsN?3oE$_6$eON^l|gf`mJ-Z-Dx-H{AOPdi3U{E1;CkW#k!)JiC5Hubz?IsSnJcR&cT{PirK;unc&8V-=Soib)gKw3=a1&Tjs%#`J+2?15c5o82z6vwKh^I``X{CMTf7R4F*y+X>}}BtsUARBg$~{t>Unq|Gn}V{?>S@<7!B?2<tPBKS&9A6M{REWSlOJ5=GEJe2yGyu|eGD<Th_=@5Fhs!gO<kW-X8SG10emtvb>eQ>%a6i`;cSY&GT>aTmXk)<Yn6623FMwhR`<M*}%k0Aq5Ca{pAA{Ny{%D`sF1nYi((93S>m@x`ro3<?53>drLRHlju6?ygp8;i>4c`q4vi&NAq~o5#gDDAamY9lyKLAC+uS;$?#h)<`Ypy|IU6OSQR*s^!#0BJ$5nK}C|g&cX}}-vZvJdQl9<wy06r+AX=5^G<AT9b-)5CddJZP+;B_&a=0=Np6ZXb)1Ts`D@t4t4+bbwZ~bY@+v&SBAn~-Z^fx*<dHRcUK+4P)4u2l869!Ga`TM<#gT*-OFhk?#nUWy7(&WP6Zd3|Zl~QrK_6*h_0ihUM92~HAU_+~N;z@Yj63Pf#$WXrR9^`CvQK7qQaDj{TAoC2*QQZ5<9?90@j>0d;;kIdH%<?D<C;x<s36^%E7hu|oiK^&#%z4lE%dmNFhUlywO7{xa#2{hmaV}rD?SfcSX21(ByyDl#R91%8r;HZUMfn;mV3=uFtC7~!93YjjwZgo=@D_wOuyEaeD!Q9e{y#RL2Ha2lJXJ&d8QA#T~pekjN2<<Mw-xs^yGy$VjDu|^vmSV7s}mYOYanU=WWWVIM?mLf($BTl8j0o?zVU}&=TE6cR|0Xa);;)h*ckFg5rWCXm8{m5Q`?dafD&G*RMt`K27H*X-Dc~`m?JDc@OuQO>Zpo;qC4Br?ZAU1ISdQ`=h~Xqc#-5N}G?2$<(oo7uWjS?&TiwZqOm4jimXz+_H;-HUJ3jZKwFkL?W~w(7n+ulnks?N>L^}q45}VJ|}#Ok*M|@=^qZEajuWPeK&RnXyQAc8>T9sRd~Wpuu@B^UCidXJPhA|i=E3f{Pk*sBXU=7*H%zJB$!_sL@*1Ij+~CAxS~lPxa#x*x%OK!@GP321K<z|pbh>N<>MdZGzBlbe4Cds9H}iDhZEO4Ye*LrjEttK?G6!KHUAa+Pm{fB-E)ERtp_I&P6xu`${I8VS7W~`Mu(kA(?K!b2l;2oNXy(!V%U%0Zg-<KyYOY&0%QIw<!LN@OjY}lE>PtpTpee2L0`-<3*a_0o7ty(=e>=4T1d6beF6vaRr(-!p^B%^cAaWB`PAnKM2W<B4&jmrwBYHzDYA*rP_&ai)G@s4@9K%ZVh^AzehgYIC@gDwp<p++-~l(|#ofk~B0VL$*A1#4$gy*bEeIYPZrDDM0;NymF>Ig?LQh$}TkL#tW5@uua?6I-H?SHw!YJY%mN65PMMo}uKD;iwwoM^@x<42slRBypJnz_PxeUQ>Dm}ZL2|Pld>w!VTzUk=fz~uDEV@yJ+GNdfGx}aXdzCFS_mYLY%oRy3P);CB5sAl={?>GcarT^=liyz#EfkSrwXuIJ;f_?ZQ259#q@jeQo7TNWU?nUDLB*O5)5=1SU0g(B~S18sfxn~jlk?K~8;@8QHE>)^o=3W&quF5m}TQJA5jc0vNOqxd^D$TIkmaR9m;RKiExG;*IRVkdKI;_vCW9^1%A_+QW*_UY`q4wE8f|H9h!l({INc35UvVL02bx_TsQnrPzy+PqjmTt+)ITmg-pXPw2OsLm*gjKl4iD5jE#{{lX;`;^|0#f}yg-eErCFLNhJC-XI-1`0Rs)1#uJ&D2w>)&w&_#=syOj5OWIt9LpZ4?u!se5%(%_5hg&TVjgaL&NoNJt19!r#yB_Ke*s<U#@tNbePw%xfx`gRM@X^DBLFFfpcQZ6NaAY`-c!Ll-`DvTwS3Pc)c$to|({9$K>0_9I!L7BK@sU@(9m_y~d7kZP^|G{y1fmtRtwbcOSw`}}8;2TB6xADShRx9U0>xoap#Y5#7h(5gMP!4;{?ddOX2dYnIthNUT9#OdIU)-pAlwv}t=>7k!PM5k`?;Dc(8(ex6P6I#h`Tmx6#3S<%xA>6olV7<3dP3z-OS$|9Ry&qavb^gS?Mu=N<2~k|0*gG8FEw@t*h`1D5ALTmQl_IVY(l2YV9z7+7$qP?W{PVY<Vyp_#FG&x?F<Tz{(L9JzmOcic-zbPZ;T^n=tLbxNEst(+I7$;hRc6=^*Z~7nJzdS4s*~dcGfL{;eY<x8_G)SG^JY|CT8Q!g3UPaI4DcUsOv#i5XiobhD>*+F66EtfsjUiXsOk>D&T|r^bl4bR?_Aox;l8ppV^Kd)?3Ic*<vbF;B7=909(cr_D6bk7RObbvvnyS2bW=2A8mW6?B;4W0#x$n`D#(UFM5ok_S_3)5jo<9Obk#_#E=iu6$*+`XX|9;|{%v0XhHMJQO&T({yU&^ZRlKmNd?;dsc9pVnNoplA@yt0T{hej4HNCH<S_<9j)6MhR3#*OEKX7O4MjFRM-n={Xent`?45HS^<DN<pbaPsGVgU6#lJ|M$b_=@L)_{rz17z$Z<ee}kei6hHfICF})g@+o?iU|)uHb|T(1@0p&M1iTF|0Z8^A)3TViUJ%lf@y|x_6vC{(_MmZUcf%R;I6E|NCA9#c3m|aAJ0h_YS?3Xb8Jxiwy3cRYz;`3g0pOqaF@;C9(Lx%@WEY0}B^V!IlrS(S(lno$gS8BYEC0aJz4OhQjO9h6KmXMB!Ge^!my&E7K^F0Yp!CL+oY=?SgoPujN^@5GFas5(j=$zrhi#@NY2^ko`AIgro!iTdSd}7CbIFFIG5BBd0PSeY?(C5DVsgy&EVn*$jKx+N==Oye4edQf0&I$-moZMf~IC2OeGc<V-e~3=4Ta->pfK!glEeJ6#is*G^A8==(s2@B(;BSV(h`X7dgOG8$tLlX2T|5dABkmnaWKB@J%!)5h$TzQSO^eQ#C^hRL#isQ+IgXsHbiAoZhNw1Or)@87Rt(hd%!Db)f1+gL7HNW>~rI4x^+X=U{QCtx|lbtAU}@sKG=*f<b%^C38<ee{qUi%)$+2nXEF`!@zqA2R!rkzM7{gd?YB;3~e#eet01CouCvLxv;kQm28hzJBZyzjgy~?{?|!xI)bAVJJY-OxoA=>_{n4pkKtauy+wy;<X((W=57UsqYrzBZ6yz*HIA?kFdiy!!l>_>k`BP0vwd9hxXc#>N0;0s~W(X-@S^&YhL;$@qJZy-CsRhfqz}h>Y;R&NhS8!E;Yt#|6|Cu^3VdxKgeTF^78(??8bu*$I?d?1jOFPti(C;l3?JH*x`Z@vV0p^1X?7p{x<qBN8SDF78{xEPYm^YFbBX#N!^*6T_M}WH4Pa9dV=R@gRMehs008526V8Xxk?Nh`C&C^$=daeKe$5@l#i_L;ES0X9B*Jpq{=3Wlpi#I08cwpWGcl<#+p+xWSH@RH$PT&%cvI5UX9dT;NzmU84y6QNw5+fW+N;?3%?LeF!D30-K%_zjK%e^EqNmdkFI1Kb0rutaLV(%u@6qs;uRR#O|gAoo^o*PYJb`BTFMHqB`LD3YGOj<0CXjEwAlz%Jg3>Vrbw%}@AMD}5h{?4W2@9F3{M%kAG2d6bEgCq3gL%xNK5M@a=Mw+Qy6E+hEri#5O)5jI3qmHU_I3G6C@qz$54QN6j2i5`9&y-9i>FG@c^-nuL(RM8Ruw2YdHco<XFyji%u|1<VA@4#tgr|F-~Pq1Jl2v`N3?07LI|b!D_@=;p2yWlQp?z&QhYBkoxaoJR*Wa6^x+#NC6egNhgJh&*;6(rPlpB$l#J${F5zl4h}n4+dws+8Wxvml?IPG`hY?E;9k0rb8|EmBw=WPbzGHCnAfG#Jp*o^8HVGi&rv!V{R4b<+5zWxWR*HiT;IB*R>?4e=`OjjLWiUPVFZkfRuS&)6g?^;MvxSNq#BlyK$@72e<!)XC#FQC*l*5D5EEs2hE^BdHfj#b5Rb4{w=+ZzXnenj@hIg2GFQk7$WX4*T=cSD=2Qz1DJh?dXgN42!>y1$fq!;+@Opg{g3d`fG#kH7!ry%RrI2gX4dgyFV_9G>)|N+C3iT9E{1^&L@$QtHihKz}#dvxVuhEJ@+@*fW4lRQ6j@{)v9l*je^A2iZh(Rwdh-VY*9M8}4-^`DJZfiUs&PjZ1E&t53&|+vUI$-KI4<^Peu@YsyntR9&ClZYx)+d61iz9>o`5QwKjxyBvfy<^c&JT|9y5c}2n+Yh`7}|Yw1WjD5SWnbYtXP1#r4BV_kPdtR$OgvSyJ>^OP0HwB$npo~4g*Rx9HlP5pS@;hLC>0BGUH(RWoladeKs3Y!P5rk-$3T=6c@E>>U9Kq{1Osez#g<*X9aU{Er*4FlR55t_KCw@E4h6ZH$I+_`;_9ngssP^TJ0*vST~ph6ll$wQ1WXc3eziq3;<TST^t<I-#j}N#$`xUlHNGZNyY*YQVm?D#H5xg=c)VUnTYD{fw_e4Q{g~bgF!^Jpz@wIE@t}>bEPPsV(Z#YU|T}~vY4K?_auSs2-T$brw$zpL+S{VISOsw%DZd}aUP49PgZ1t3He5&LGrnZTH;KtP?LfmR?Czzs8C&GyMJC2ACW0AXAX77t8T~Mzl1F{t~4%kk!Hh17p}S>cWqJ)bM@Z~chbOX(R1%{awB1bdTD;=;-nHf;)6rVCBVzp%^Ug&YOjCR$TJqk>7{H_V7$W~V{%e0`F(Pa)u)hRFfM-dib_o0TM;NzTJYwT@PlK9$(9qj)A~4JvcPr3)vtv=8y^&dU%C_gG?8%A{R=4wL1L4eZr;RrQW(cww~ITOWe(#s9kf^>!XobgZN@%U?4tKBy4QeUwCV~E83$YwJw^=9E5hv;LiS*+DFSEYTx?|a6`^sW5nfhD1%=-!^cRY8J>7zJ^|_<PK#6i3O*hD-@?@p=)yPP>EY_bqIbhcj2<2{mwMH+D$aB6a7RZ|9NxL0(QZZdjbxjdRCsK{v8Tts>Jn9>7Q^POUE!!AoAU9ql<B>)4P*qEV;rDLXZuR$>1G%t+$%LK|hpF;cU4GhCh&|v6<|0Usdl-xI(b}T!<;3FfDs?)?fYmW8p0(5WY5_Gvt4_%tVIB@2l7C6b$lVTc1O_s#Vh9&Xq1s_58H84k30R$yjAt}l6QV`J8$m9yf!x^l;slNn`^fJ9u9+ckW{c)Vd(vaRqx~5V;{a?B?>PJq&Xe$^j=~-U+phv<!tbk4gZ3Ks|I)5TA)Gc}3tnUfNv-p}(L!2nCD!JEql7q}YkUCiA`<TNp+|t=ZcE%~>&Ua9A8ZD_fkWX}We{BN-Kpe=g5ChIK6C{N21`7QuS0$F`i@1HeY`?&=3YQcceN!N_b_Vf-LT~xHfnrT>ddNqz5Udx22t*}+)d<<u~VWX>_~{G=mzLgl2E)HyNr*0ldyHgbbVw2oa~ATD-NqdIJ478H=AXQ&$|a)>k$5Knbe!Zg^Qc0a&z$}$xDdf|A8MNs%euI_GJy~>P*%cQ(EA(v<r_;q)PX<qSpET9QEMSZJ3>@y<EXb?(*_n&oERY>Y&*;H92-PXN^c>VBRYxzaLsbM<_PG3zBstTlIGy#)7$GKFz7k5P~vFV{oMZG+m_oqQ{d}J7RZpif6DtLa<){`<LiL!Mw-??6=X>$rx>`6J1cg*@ZL?Rnr%Zb#xnhl6md2nAkq$PTS!38NmVWB0OK*9z3Iz_4{hZXz`RqivdXI2Uiqtv#L@)iV5?UNYE<<cnMidjuc*6-gKhO>@SSk1zz`ofy}RVVchbzAKh4cTBv|sGNv@Fz7-Vt6hEOt-mNgdo38qK3?sY{gMk}Dgy_+C?fS4B@X&g$HTNn`pA$@kOl>Y<^}zUiCp>58iFX*FHSh;6He_d&$SbnmoUDZISh9T9tWMUIu=ozB>|yI|FxH(M^`^^%R!gP}RO!Xatc$EcVeWK!yTWXvPo146Jfv=0D-0|wXCo{wfqG|xd;}|LA<?;ifOpgbP<bro^wL?^rW4>bn=t!!=f487R~NB*^fD+K1hFouGXzbl7Dv?%3OVTdCWNX2UpABXkHqk0rm02))~Adp2NW38Iw<D0bbr|aGh=a?>zAfU!i`U?!B;}A%)tfsBCVj1`Q5dbit<mKLEtA2G74v10={m^#IpOH^<$Rz^phbRnE0!na~Tu(`N2oK!ifrAMM7_8rts#{MZvAiCH?d-;V61Otv5G6m$PL(!Tm71qh4`qaCkE+*nkFc_cl^EsfvUWBcx)w9jmWOneLPQEe5?Q^R~JXzI|u36e-ZB;#qT)bA?Y=U-!+Ejy>`ih@XTxhajtM3I!3kooc4hA`jzjOs_{A(*R|d+3tH`z?1v90F3$QwZ`~kh}jYGXN3SatN4rACkm{)0Y(w_pu9Q`4vIqYXmRqE5jai=U|mx<e)~2<fo3f~Ccps)2YB#$;j-gwG^-a6gi0Jx2%@kT$pdq6JEam(eBxXdJM8MOHx8gwvk8X48Tu=6ZG%L>$Xr8*sC;3o4Lje$gwER(D($_IVBSjA+{})th)0UHCCO4MH=W+TVE_z<RjGv2TWyWrs)(Er<xf>ZqW?{8A`Chs3Gzpb#eSCq5K$G2)DxslF>_<ewWqPJ&r1CkAvy+UoI)>=6@H^J*2Xn<P$V7sV7zRq9_A{2_niv8JxPy}J8quJ8hSW8TYyGjgCjFIj}QOF4^nvVQP3^`3_BwMCTIZSAk{Y^ayC`tT1>@Fak!P80tRJpsIa}%>i*~$llGK;!gG{5wtz~y1_KwWBYTNCUO9sUqn8j6JUTYr_`u#Pbfdb`+}&Y0kzk*C_5SJbbq?Im5JFS^DjO6Birh{RGij0QaGu{)2mED6CX{+PgZ;%86Hc6h!=03zn`6{h95MSu4eA2Nya;>@8M_gu`${K<16aK41XZ+&reM#T+59)r`{oy0kvhR-<{!T#Wu6y7Juzw29+n(T>!3!STyPzX(VF!id`m`^gfq`8_*~K1xFn-=<Tc8s%3@58Vi4en#ZgfHpT)>}Y@`Sm|5srt&6}eJ^|Nc*jK_2+x;w|nW*q-MGm0Ys2Xpde+0pYVm8KBwzi^iCr4!xK8c?gHeH^~)QeQ)CjHD=L3zxLkys|l;=r2uDw2W<EeE)iX&m+|*?!tVk|BhIyK5eImjt+xWfQwpa{=x1*-ZEg8E;ztu^P+Lyb$N5>a|1QzHVNj@;RQ{x)|#c|GD)ly5iqKwnS&W_j|0LZ{O25RkCim1UP=++2=_J(IU2;y6$)_v&DXecZd6(8e3`G|_musMNL=*RkuIS>ZMPrG+O!qAeISo%>}x~Y)5wiDJ-jx4*Z^09$<Js>U`;HpWK|q;)84V1A`@~~XMo&l)txhz-D?Nz;AE+tk@|3Gx>tj{{Z8w^;Aj)BDt%IHos`K;2E<V(Jk|2rd%Zk~gbsqp!ed!^@yg;!NAht@nvH(yx^WC1F>azOmhZl!BP74H%-T?$V9INa^&6os*Oir159@fd_{7MNS^vmLuw&;QK&Tq`>sWDpBh<ESj{=Q-)LSbw@r!8|%I89x2@<V-l3!DP-UbnxF^{INO^fufK=r^Bs)l7PNAnbtJV`F>(lqgdzX$Wr@|x5}sliNc)P-=$pMb26f1};}XM|ZY#+HwfP^!#qf(dnbSLIRY;jmfb(*GhX?3O{jxqR@sdPqmOK~b&BS6sseN_rQ2=X)|G6tIpP>aFb7)*W=T>>{3mT!a`xEi(QULz#Zzh`mg@jUY0_90_&D2aiCdS4fU1hBH*{s{Z9A!Os-66+teH2UbrUwhx{`aS`9W`rDX0b~Mfo-bmww2pjzkDR8lK5$}aoQo3-Lh+WrU#lWR7y!>52<S!l2)IuOy=-@2)^zbFXowcn_JSWb~VU%~cpaorKltjsN=?}af|8njL5=%JmuKNGjq9r)V1B!zpVCI&LBw6n=!c=wYFNwK(^nmOaUp-<bq;SK%MhRDPG$phw3fB7)0gES#`Vnc~-C&a@kYCsycMCf}-g)aw6cjMJ_lti6Vx*=9+GWC3g?iWYXt8D}vvIahd5@a=&gJ!PNC0-zgsKb52-Y(t)PUpBNb`jR#t6#DQVM~BWLh^RUmS0Zb$?o;M>nc();efSQqE&x=UWAS<CNUu<1^qYXvXKEYAK__f<Vkpo>uvQyb9=hN{9ni3GwCR1h>aI{``)*uI+ISVhwc&XAk#cm4*3F;%K7O2K*r&N~2|!ImIGg#qP7KCVWtwq4A`HlTTB2OEPt|Jv;+b9uQ)=G0B*?xe9Q}TB?N!u9Wj2bk#J%K~i)uW;d+QX`{THCWuJqyTEG9(8*QkUSj%Hxk|zqYxDlHv3&u=a@l42a1^QygA2-pEcC5W^DxRAU7ySRJ>PRb;-A{Jgbd}c2#RPMSYerme@yZv`LY2@#mUZ`0YvOokFveYdyPou7*X@q4z00-d?RjS+6pMW9Pmn^Alq2R^=Qtg2Th${pVP+iZAYS26EgxnJLwp3Y$6Yw!+-i^&;M_7;ZG;$a>n&?tY;jU=OJP*H*9D6mjt4FeRsMwq(r2+)j8!=IE3G-EqGM_BOJMV9!Rx6ZgDYkUTgO*s-{&bg3;cYN0LLx<%h7hfLNGPFCaC;8StG8#(Kpd2KF|66ebiY*n>S_X>cP=+6MpX$h+;nOVS~+DBgxC*Av~?Q;x{5alyxJ$IbPa*zMV?mzwfMge7~mF%5&GRV)cg7?0F(7*plxV4`KQFI>eeoB`lU)Q@)X?~wt5h9Hs6hf=N82sgXYmS6=a*VbFH+(EpvH+E6<^34Cb=(@qyf<w*9tGD`CaYZ#6k`4JBGm#6VN{SnR1bo0KWaI3-&2fm;#%}9`wNr=J4$KXv&#*0}Dy!Gh9;*>Pf!M89g@&uLkXWnIzE~5*h+2bMOpGS<r*L;5sI56u{A;fW4odVN3CV<7H*}#vqoPW6N}G=?w%^RH7JKSko);tHqljhVgoZ{@qG9FwtsFUY5dz=7Qfkp<=TaW(qWzQsdP^dk+iXDTs4=Me<nK~d_+@jHy}*pLV<ni>R8^1*J(peliSC-@j^w0V)R0p+kDsZigjY2?Qgq@4Y<c@dqabul+KnQ-n7HobNLyo<LEAB`*&#?~3(pCIZj$CSd(zU+>d!$K{|?iZU!UH(V~P;vE<C08Qn-3N7rHz#Y{d=?Lw8XCt?L{9P<vG`T{?%)1nur0ux;u=Lq89Z{#Z`Y0m_g@XB@s(MJu1Lu+z9<Om!5tu|qetgUsL{4(OLsLfdd(=V-~u{W@Z%qJS>p%BE<*04o3LH@Qv%uE7>;yX4W(O%we`EUN27#pgS2+aAuAYqO2sdrO1d>?x=N+7Pqr;nv2>M}N@JfwOS@9Ztm;+pJ_iMJB%``{}%O6!no%F89Xdl19DBBm|RFJhy$JxlUr}bXK3H9NovSH>&dI-Y>YOGnGxHXGnOO@X1CAb&UhyDEAy2b)50hN(uoUzQmh!*0P2ed!ZRE*WRk|uS?(#p26ckcV%{oa=D6qc=m$mb;sLem-_VyxGsDJvg`{azS4*>$vhIg19I4ZDQ_|C^f)IFC1mduR>?8d(qX%M`~Dq2)SY6h?-jX6BnA)gmi^q>s&N!pe;}q}<<W0<<|>K@Q1Dw@b|GIpj{f2A@z5zFY+{yMtKpE>?<2Y<agWDL2VRcmvo&GUfZU#@nV6>Er|<4$wc;e#{aRUo2VTP})G{YOtCF&R<uOen3p9d-mjvkKsDXm`1KbutQ0z^@oRzi_*<5FizTr~;?_`gUv$^mQU{`}RjnUJiLCMmcXuF|SOSa_2>~XCIRvB$lO3+^W%9NQxavZHZ+7es|cPjDSCYd;SnP?4xQ8mB079WKoIq&2eFZ#G)ob3a)BZq-yQyv)+Qy1xM2@wE*x$Pesnh2hScM#0h)j&L#SoE#kT#h6kjg96$oOX?#Z>&be_<V5w%G>CXdJ(H$SRCf2C=^T~s1uL^u~yO|RPS+su1_~b2oc|8>W<Rq(~Y)Q>Zk>;;G8ykWs2OZ!U7K6;L$UhCiVv8JI5MI{wBTyZE&Ds>Xw8p_b%+<1{76NJ`!7@;<&WOnW#vNAvYNew&MuDRox6sH>G_s{|cT<TW&)97{HUvCY3HK)w+Nqo_3l=V{F<WD`EjWtDSxvi2bjIm36SLAO7Rt-t|ZIt(10oV4kRWxB%h>dr`;;3MW}?P-A#hSOx2MS_wT5n{kPsXTezD($LiVZ_m)B7{y{ujZ|&WlvwMx{AoQGcR;z;Sw1v?j{%(uz=)C@$KSQV?<=6ccqVf0HaB7`56VTqim5ei3+LARh!44^mEI9KQ?iO<kvE<$a$!8?M*Eka%hKSk2=}h^Fi_)p?jLG+RNzIdSnvKn39HnJe?oiriW-Pn5RF5ly3q{2<V2>66d2nW41vq=-SQZt6`isT`O4J5q72YAr3+Mew50W}Df>{~!`!<6j>ITjr<u3AfFubERC9tclSvK&WIWp!55ZY&^@;2yv!H=1SLf=M8~n%KqLaxNQt}+S(xC={iXf#U6wpcRPbQ8|$V*Ajegw+tYoZ>8@eIdg-|c5Bf!7nWbqP<pq{4ZrMRL>p%v#3SzGY`oMXd{J^k=WKpQDz(K|wsXc`?W&jkoO9Eu5%&BGq&6Gq(bqWhF^u-1db=5RIa>XABMtuOz^YWbIGjo2I~GP_@}h`WVm=x$E4f;^m<+`!1B8l0TTuO9Iqj<hj_Ob^(EcXww+Pp{;0drj_xIK~buPxig(fVgQkgaQIJMw*mjx&QV$kaPQm2hxj;P13^kjw70dQ^EIh?H%dPKl~Cc$W{WBp2#-<A?GvQvN(2#m?f0blLL7x7MKypv#c=e%=rscJNO4G!1%k3BqNv*e(D>x(JxfqO+pn`0wp{ze?G3X{hZooz+0@*E3m>b4*$w*rjBPm_`;GuQVGtqyL&aneO5t{7d=%yonQaHe))cbF7%wdsnfq%T$R!X0WgC;7N1~-(WF6I_jl+AZy|17nlj}5#w&$oI0zuu`RUUPvK>+JYOc;cu8|+i#yDOJwtO0pcF^bQj?n{j@1X=e>GQswPb$9rFu{N_tH=;msvwh)3^7Bs&+P7+Yz&x6SKQE^nU{+0>o5R%V*;+o#w_s<ypI>nz>V}D=()-zuOEhF0!x)GRdFomPZx@r<eMJ!QFEL8x^}WO{wxu2qEhftWE%pI2H0n>}jt2cvxhan1pcjRz26J&m_yy;wB7g)Z8uSv&Bv2uCA`T`ZP<x6r`y5D_(l>ACeHiwsolEyZm=0m${JD1Qhonb{9j(ydx?bFTu|ZQfxoIV<oQ(P*(VkGQ^+Rn~Z^A{QE|8%`)s#-x37KA<E@x4&r6)Icy5~!bv5}F9G_etu4H-6Sbb6l&k|K$2@ccb4YCu7Ru)?5i%XfKaW`2O{olxK<6YJ?l6o6n%4h1fwTtK_ypTF75kuv`OS0WEE0*W_+Fg9SJ*&G9_RmI;BJzI?$KFvYyTFI1hgTD(KTx+Bt%@@=)PS~MXVuR8|EcAh;s0~Z66l3UckW+&pYOr#~Dv1rF)nEqXWJHGCikQY$2w`tgHB&>~ne{G7;SZKMDc2%Uih`uzZudv=JO(TU{L=>(=qjxBX?U+G9i@#44B5##YX7dI>{s$u!=!5+Qs1j<n9B!>7+3R9Z2qAy#p0jxFufk_iY2elI_x&yq&G=2*b3~p`1}(%m=E!MOjiKDmHHm6soyNUh#EnY+l)AW%DHMQsY!Km_{4~5`)EXzw`d)O)-71rS(&gNQ)NT5Daj*}BWrYh2E|*8M2NR)Qlle@_`kTg&<xIQ4+y?AY=&eMEn~eSRwUF9N>t$&neXAss|&H*nlosk#|<<NN*U}#=+Fa5po4{fouHfEE#tv{c{_cQr2b(YNpJIKvDwjlvCM78u^Sy~w?NM?cad<V!z~?viY}gB$#owIA=f4svYcF)n>H-EcW%lah|!tBVU8r(NN+oOB(^&vSwwvH>LY8}2xFPfoxChq_4Eh;>*T|xIM2(0%#N~I0?(qUoh*T52w^=&v>|B_xve!~X{#gh8AgBUAY}ts1~;>?vZ0V*RUSz$>5#Xgt_?%#d^1#zccBz+q<;@InAVT!Ad-*N*;wd$bu%Xj0QuND@a4LdP=S7@mpiP7j$$R{^&?J$45MnnrUqWE2K|IDBx*Va*uO)%y=!x0VUv|P#R9Gmc(EO5Mkq=`;5OAUF`1TM6zoV)Yw9PMBOs5v0-nqG2LyjyNJWmQ5ftqw<ym5&FfAVis>_Jp3+2<9)}T3zCKul4(NGEJiX9*$#DglH=R+f!wW(cN%ry5PNf3MHgY8x?XZB0Q_8i}`rSF)UR5Uvcnh5mGA1_G)$_1CbFh92F!?Q+?;e+&Q#w>*8fdkjzCLGZF9q+$$v@^|8Pm%%5*waBl&K7ElW@*n0mZ@q|acUk0IF?J%9IH%dq%G1q92HIS2McX=mI45TY(9>Pv+23iM2oEJ51%Fk-fEywSHP{o+8hdXLh;%&v#XtCvH+F;O7W!(V5hu#$P5`$?q4y>`?@ipx@{wDNX0@rZkIJ==(=WW^`s0wP)X-K-t?w*T;*uRLET=4$A$@xI6TvsR0`W~mgM6-w#vG}Eph_LUOfq9tZ`3YB(F^37x<wKZCp~w$8FX2%K@rGp6%4pfCf>O=5lan76_;p*25~W=fUbMBiDM1SGV#9YxKn(-lQ7bNlu)#WvM&+x`~k^Ri)2-6+1g4=~6ng9N4GYKvH}n2V&F=97U=|T@<0LzA0zoL~}k2qCf?;4gxIcDzVT#^PMJLUz3P5!Q;<?h{HM%=K5?E(e-pm6=m1H=?dr64SbZnMc$F@>Z{%F`{2mNd*zwxVg!KomK&Jkq?2j4Rm2yIo8FmOC;vJUT?sN}m3Acb?WQ|FWVgU@(HZKGo42drYC|&`JWf>;^th&|(Nu_U0cqOlo)}nq<F6U18DN+encDzJMDF!D^-g7umKRZHEia%EoX^Dd;1Xrfz_|cr$?gl}et}9h1C?r(By{4B;S>TmHqZCz8eF_ZI->!ajbK1Cqww#I6oix$C+!NsiDXOt@BN+sAD{=d;xxZb6dvQ4LS4I13qY#Y1EPhIUnqNX3&NO7fAZn*t!?QEl_;A_%W(1XLg76V5p4cSi}KLg2vF>K_X_GkOIL&m)he>6F?oqF-7W?n2-lFp%CphU9UXb@<7MkBApf;<{JYm#Ub8IcFxMeE#=Y*)jX)B*#l`+|D{SPQN}!GtSwEb@F=8D#U4BlTAjtBi@@eCs@n3deFiHBdz(hUd@6CI1|BYmuv4AK80*>39-rq&4OMw+ATR;{|w$NaM#L8=QN<}wnx2~OPfJ`>{{t)JrK~BAK`yi|_XM8LnC0~>axUe;xkM-%1%vSb`M0JfbnK;FFalx3l8*DpK{bl{Y@Uul<{r8zuR52S%MnMB7V1;=WF9=k>z{#l+Cw<|k(U}Y8Q}Tm%$Z|6u&Ikg?@1_HCvwJ&8fRZ>bGo=Y@y?wfQ|Nljx5i`Ltq$-N^|9l{gqY~qNp2GUoWty?mX7q3|cti^5vcS^kv7!}AF4*0SE>Kp8rNIsxX_9x<Hy{j4DinmPtLmP`0*wlGHzh}-4#J3&5lZyTb5_*{Kt5pg!>CFz`hi&jf*tlihaUEf%r@V7jHigIPL%?TGzwlpt_08jsX|4NDDZx&i8&)&2`WFR985zDw2`cKU<4>45~Pb8Zem~;*`5L2$wanblEyF|MQswJHWmpIB@pZAc%jpA^c8d>YsaYyyV}e?F>y&hWSLn)yJEdK^MuOS+vmWed3{7i!5y9e@-7<mBixFHetmt$%B!O=7a%?zIg;G>Fef`hdAKi1^W>2ljE2M+Gu-9Tq|Z|y+t(=vGWTqX*ew!R9es~xXa$cy;TNal3`;~}6YjoEe$NAW;IU{bt;6%RHQlue0!eO5>b#zj2UR<Q5!&?xMXnp}rf%^;g3&l=d3BnJqYUTIxaU4m>i2axgFR~{+eY6t0G>LU{;jcLR81z4sQxGNmO_bq>=Bxx%{P!q^%Fs4qDM#SKg2Pk6&ZI5{ZA?Kjh4Cv1%0S&4xdy)@j*53kLp$}+T{2HsMyee)rZ9Bsl7(0*|0N>h8zJH)mqy2mdW_Cw&55e%0dDz*-dJ~J}lcc6P%g;0!WbfpaY<oVt06G5Fir{Z*0(LnGJGUbOcJ85p5YXM@Rm9*alguw>^#tc?xH>%*GsFctJuODEA8f(*!|qV!%tPSA`~9kQHS0*R~5%0$?-fel#ev3)OSKzw`j{DR00w!VZ5pGlr$pAomKuz?B9`rYIh<Y>>VeL}02ljrQ?tqhwCMfJkH>k}u?b6?DMDmOBl}0dk~4J32=9xI+d?X{^qbh<Pi(cvCS!gkH*|YrIJp5(QfE!%r7^h|m%o=pJt^c35JsOI4#A)P<Rr9JVDdgcd}q=V*HYZdvmyt7)C!S0QCC#c0!{J32S6*u_5SbPvpUFf$U=M;J_y3*!b_r0^mYE<L&R@DxyOz6BMFLhWq~^|!*fKs;{`l|mUy#XDasDy>6ilTtP|$kRVR^X0&~Z5`A`<^C~P%v13*r2E1?6{bsIUR#jO&|@o|*0eKT)kxk6H*HHJ`XJsl>kDtypBzwm*X$4q*sv-n=Z0H0T)|fPuKm6sl*Cmvl7g^S3SxM&xyGqRN<3glZBMHfhBj1;4=jffk4<T*43HIQ!?Bk*N;gF|y+%gpZ`@PXHE{0|w#8uK0<pj>zL>82ZAcVLtjMcjo5WOt7e1_`n;@K@-~XsRxc!8@AP3bm_)p{l8Ml8tIe3VrugpbQ9L7`@{&hft>{u;qAQQrAS^c{X#9tAz8<n!yPt8dQlStZne;|{ED%2w8Yb#ctM#r?C2c+8IORN#X>K2ODQ!g)dsYq-_G(e*~2v{N_7l4}W!b_M#jhm30WVV>>l4t~dXd4>gnH6<F!nLXjKOoJ*VA1L%B)LzYNUzVvCmjjU1?IwojV5J^t|ay^V+?T2`B_Qhxv_pptS}P_o>+L3G_6u*_ww3BX$zKHs>jRBA2M=S?maw$L(z}0q7U2C!HNp5C_3o~)+!5X<JyyWNA!sA_;s_mj`Fi&#Km)jcv%Q-yj#f?v|iGDhQ1(_x6ZVl8sRN3A_)9h^A3Z)$87eHzHGV>uE2LDx*BCp7i%k0PajRC3ivP(b9JqaoX|uDY3Vjy>9vf)wmbAV$4jcGsAg6O!44_}m2y0vxcx(42EZeX-l@gpEpj7K(r2>2rPO+b!`<8a+m&>@i-JCPFJO$33En~vMp``K^DJUrWmvXIz<tr1uzG@0e&c3Wun6nQ{;;tkTo|2+Euq+_>5Hzdk3_7%AH(n*=^#90qY@KNF>rV%E2R;;x7WQw*H(=|lO)-3N>QvmHtRRV<=RH%2IE)7s6H{<IbVANjGPLRjnazHLm_cZU^|NizceTj?;$Tar(B+Regm`zmi1fO8L;W6>f%0Qm>otyiGhg;Y&v~oC;MY;2Px|#{sk&cnJS6EfXgrkON9JHEe@h)G3;KwPb5$itzYJ*)Z4QW<9CPBkV2d!dt_R?NJ~*>TASwd-Gn=Wl*P6K#Ve@;z^$00;H%!lku<NBKnkwhwl!s8WYNl&^{WMVaKG&*pAoyF8&U+hJyb{pW~0geLD{6eJVKT$n5nT{Pe&SoIgVE6)G_5(-RgWd6V36$CTX;gf1>OvJWW6c8DdpYwy43Et_8M^6+Mk6VCKv7(KYjh`;jH9_ki&sE(1jJN!kU6tlS&C*%{=$_i#a3ym}<x|IKpWhejZds;w2Je>#a+x27exT_>gRT&YH41)AdZ5t>d<Y+4vo?<g(S$28IpuR9X<vsknk2C=C4eEIOGL}5pMHkBTDA4hvCP*LkUf`O?iKs@A@)5mT#062PnEA@;}b%<^-B0J#LRm|vCwN}h4))zq$J*w(OgZFvT);;|>BAto2iHCyz!)u6tdgDKTIX&V;Zp`^60*d(MvV5c$wFC}9O{1B>x2W9WGS>O(l)rErwGh+xSXs)G$nL<&bYv5>KMZ6Npto*W!{CYz>}V-@sG;oPr53VLHtgH7VD{#u2}Ri|guJ_{bO|EtpatgyT!cD?(}jT)CYDeq$t|y(F7hO(v@(vcN@9#m%3A|4G-j#_Z8j_~3`wSyVocQC#vzS|1-ELv5+u-<1*WWDAfR+qaq}?jsmIv=K?t;oK)q7n=R=NUMIz!+e|o6$fUm~|iL-p%$(Hprm@A$k0&2)^<`qkI^F_tc;5}Z73~ll#%RL68W-Zcl+!BqR(Mnae4zX&avz^ga$RUnV2<igzkB6-8o!5))>9Si1C$j-F^`FPGmECY_tDQ5GHe0LOCvL+%6ZB}l?lf~9AGb+{KS0T>csB1&5T{GIH-GVNzX2rlD{YIoOCwu3kGq7kMlSB^^;r|T7lqi<9BbVj?5$u4870x=Jx_7XT9jqBIeXM*xU1_!^n%7Dvn%r%recYb<FfV%O=(f35jwisGv<zkB>y2FZ)TJ|={_QR%+f}pSM`5&|9sJk*{DJ;5A{ALzq*{1v-!KjHv`UkFp+MW6-@W2771y!J=xT%A;x>lmz?9TkWDBfL9kuKI#UkvSyTM|_64~C=-<RVnNV0}LV{l6+-1qC07A0K|1A$4SZ?17IgJnkiA@eIx#OqYvzdLjK=WwOtog}72C|NM2_$3Rlcu#CcGuTA8@AI?0|w*VV<$!`ktUj2FOZa0z!bhqBZzC`*vWgcV6nYu9$VuTE;xOkni@P@oLG%wR1aizC4BvVy#h`5X%(?uB`I-l7QKTA<6>X->|ags$I$K#VD$Qtg6Nxk6sjTa+41gr9Ckp;RGw!hO!VH%ca>1AvXV@9_bIT1fjk&Vu%PM^uv<Jb78s-U_;>wEY|d+^JAU^Dq!u{+Fv830x=}H|K@9}x1xl!EyfcDGZ!RIUwv|bN0lK8{msNfxblo2+ntS40rZls>$_J27YqzRk+O-w-jXUpIrGQ>CTx1!wX-P{in1BjdYe`XU*eoMAIO(YS`>+7Cv7y6S*D=_l@KH`L5NDOR*pIf*J0Q^{D9cPhX9$|D@-5vVio9F|NB0kc)nz|S$*K6<lA#}J_Hm}!;hc>GCBT27hqepYMP-BFKjP%_$vgA;Bx-nXnbCB{KpJP1F`^BMfCQVU{=weHZyXx~(67eK!9(WUd5yNujWzIqmTQejQ(;8ugOy){^=M*WXZ{$@nEARTS-`m6kAr}weQH>&ir5g7x8>pEF{m?x-c%jJp?8(5sJTH65wJ-&S)(hd>qp4b2>~x5nUzNRR$}>x*esm?@CW)E&RUYkSgs<T?<jJ<2}Uy~+KYEjYQrts#{=gN<ePO_1Khc0$A_%Xb?rbyQR(mHbvodK37N@v6#JNfSrVCiU4TPQ+E|qCCOHRn>i%I<nk(x!5%WCC&~2#|#rop+4hquDXW;z5y|x{je;!UA)wBO{^b4QIxphDYHSh<{t+{jW=!GGuo>qlXKvxJWr8nKz&+5QPJS0rWta2_Pvx#Bqeby{00Z=^EZm4qq8kVv`0tyKcY>jJ%nuQrDw~r}@YEWDG2$Qk}BjFv7lP{vAp;)ddrCOk0F-%n|)(rl%bkZ;cRj0d(+yV(CfX*IZ&9HO;&pVOsR6Dio4~@6+=lqCIq|G!&iW16n6?9B<_{sc$@!gxMm^jtVoGK6ij<j#BN@QHWsH{eLes=c?T1iS;-psIvMkVz3{?K;B+NIzD3S@!vpY+&gh)@iZPDpe`sL+#?n&3s{M;Pg5bYL9c6h+Ob6Mm=aFj8V|xXNS4KvZ-3BvTd(&nr)9$yP%G3qhp#K)*}_oGBXPQX!7hoO}iYZ}5GpxR7njvldoouOU!xD!pt8crmJT6DSB-p~HGLyvDQ6J(ukctAil1^JQ<lk;`~yEJL79QYp^jwC4v$<#;cqau~Ap)$P61bO=Xuw4u`{fe>s@V0)R%FIx?sD0X{2S@v5#(R+ohv#7MRRnN73;J4?Nv<)UzG`*mwmB?s}4Kn+*odg_s1p<WMK$%~IgGlDr2EFvjC(#&a$4FR*|6M>0EbV(kUPlgTMSHkWhE9rnaJu}X9U>)_t|286Cu5XGmQqww?jlb`{Davu^?{72Iapp4p67vzf&n7T){UE%4Oy1JW`MiCspxv(#|Yr1)xbPsk02+8qT)|nNzVUpTy@*y?xAfdr=_HI{9Y_%Az_K2IC2-O)Dn0r;f@1&AlJ~-OUf>=pbJ^8xZI0KpO&2{xQugyPbGJJGxXfrNx<RxT*TmS%crD=M;}EQe#ykZh)u>#26qG0=rdWVim0B(&Y>QP7_F(!;T<Jol=GYezvE_ix`?x<C67g&*JL!yMFGAvf`tNJ)!vxCygCH>MH{-X@<^SQ&d6a(IW(=Qug-5Yc@T$+>BncO($OpglO=qHJ}KNrYX5?9FCJ)9Y>Dodpya%p#4dSUcBd?Bt<blyAJGo9vs>uQw}u!omkoeNd6RH25Komcj7E`lW>t#<o<cYUSbY|IMb+iA?zUgz|E;o%4kKa)E-*Zp=~X7w6smAV%NzjeM|Y=zK-6It|2r4ua&=7Qg>TUOg^{c#g|gu92XLYgwW6fPQq0t^w1kXh3N#9P8to?CjHczt5hXR@!-qv|J@IRIU&eZTZ!Uk#Svl&~FmnVGM9C1TK(rA_QZLYe#bw~2`aBNvn{C&p(KOOkpi-oXe3DFf`ewK)*t+1Nn6>SS)WMS5sfc+q06<gS!@HRCQt9rGhIn~oH0X7UkJt^pFg8j66ru$H6BTAdo-jfn%NoQaSXj7QsnF^HW%X}=Gh@hdgSH1Hc|=UaK$)Y<eIy0&QY%=?4Vn^_KF>c!W1@4!Xa}zb9v<QtH_WCZB+Le8LFlmq1e7#sbtbK@qij_lsYdWE5SwcTqmNc{78wRT!6u+TxsqAJ-z=0ek~j}$Gd8i(>?`Fhk_6tmW*+>_llP&vVkIqzHnc;rVC6L;WoWtBAwVGvIxHKbu`~lCWtP+u1mYMrE=((rktoR%nrU{3F?mVr(k|j6%&V55fyWu9L&6TeaXtZh-8yWAoKA0yYEcv9gH~WH+Zr%cq<A1+=EwZ**l<&T^Or9Wd#_<$Y)Ot<j@mJ5cA?n7?5yn|r7=qAWVqnTTs5epX3qgcI#iIrhFM%cz|d+3AP%o<#7E(j!K)%ZpzWij5{9y=jW*Y^w51cMqh(wTZ!?)Df%sW2lYLpg?=^hK6IT+516Og#(alTvU@dH+nN|tlkQSqD&6MSy=y?w_G~p%RZ|9Hj^Ny;L4DqJ=k?E0Z91fRImn@T@uYIZ9pCjypQ(mw(R!HRk%KyOhIeg5^*{uIWdD@iWh(vy&aP{fILT`=_d(**c!jWx6U#LEZ*o#?VStz93=N(_;!(|soi<l?-2$2{FszNsw!NpIZIjij+YeBMBKGflG6!qJli@d)MF(@85S>dtj`=OA~AV$-{mN3s%2h!wlV4Nf5>u6|83*HUv*hODQf{3AGP8@z#fMbzatg6ETbW9{6h2?Vyi=y66IBI-v*Sd(yi52&@yv&nkQP}6Fp+KlfA_pjIx`Q@vs&O&`(>&+NP)~Yp$`w!>aT~n#Fv{7rU&AS6Q<?bfnqp3&T&*PY3`$CnciLpK2(*tYf(U#FY+r3h?RMTUi`>xW%tW;0hr)7N)wtX!cPRh#yLpeY?(2r89KtX6UyF18AqswVn6q|3B~y3gIJ`+tvY1z;|JmKn=G#${5P^OSRdIHe7CzZANic${k`EnM{!nS`P@|T^kI^a7jbT<)cEF;}jiGFm8LyEH0UPB~pKXvE(3fr^a()2}#4_}3>})J-o$}EchjP#|&z$^52h3Ftki|9bJo(mN=U={CnH%%!u56wzPcQqZX%5S<TiRUfcAD4<5QYq9WikMtTG|+S#E|sg(4Hs3PvefJfv1OZzQ9I(7}zECs+rA7#4yVJ-tIXvyN@xlnqvLd$2f;57*HL)l|oZIA~(RBc<YZzPJ56U{~IbkWOA5XVdNc~CnZ>R1jVtTkP_$@2<n_s98Vm(3(3fbSR%DMgmjrreQzgpFOPP);%or{6-lk015@G!UL~r=jKt|nkTH#*H+TSNko&!#g@_B=fQDcXhiJT_ai(WL9O31~i!oj@JIuX?E>YvD3I_V`b~Yn{!On5@I(Kf!HDk6#B4d&!3GM4A1kR8^=nnp2*oZ>jmnfP=;7tN|nXAG)TQ_@FQ&NVXOq{YTSh+HKb${}@9V%s4%7lK-;f2b&Y${SV&un2)_%anjyDad-g7&`ist#(_aY`W&JR}fuJU9P!Iz4O+N&X0&sHROev0l`R4OFqJ|3q)Ag%foiAq<AHJP%t0rGEJz!I%YTPRNpD!mm}Mt=R+hN2<yD$ZI&A{5=NRP+A1NOrU4s&C8W;)ArzqQTh<#&X6S@74l#EHD)lO{6}4A0mN5##71s7Tu}w`0Ac2NiY-xs`8$~WKS_ozGS``QCpxs67&A?9lY}^_Xk#h8KL^XPVFi`X)R>MX0zq7Z43c6mVTYWVJPFezvcHFGTti<+ya;&{gfJclru@&0!$63{hv<Wd#VwVXsYx$Q7m>0x)+oeATH`&?ZR(f8y{QPS)&vZ#Liwmy-GL!J>dXFVxt=+lmH6-=gbS#U+Q0?pmL@cvxc)n;06s;Y{?#`sKSzhN#HwW93T8LrsFaYnKB6v>0)g#*s-r;PID?^L>pDL9ICfxCtdq!JHoQz5H7b{$p-Z<&#2H*sb`b}JJ{bSTNG5~CDT>D#4~*m_p%;J&+#GwWl`8BS50D&CcqHbjC&LD_P5i@P+9A@l4vdci`QvXk!ic(wNxJl7ovC9%y2LRN-O0Ctl9nn$g)OQ7_6X-KJklPUc=m1R41dLO)(cQnG;M`w+&j`9^mX+dpp|y`Wg_VM#_IPyrEDe(e&#hLxnNj%l`oWQa_%zN9>$S~N|xbBPha-^2?L7d!uHSCp^Fvb;rjamFwZJxe{*935B;D8{SF??F@H#M2aa6Q@_aE4mWWnn5qG-~&fXnGckMQr^!aN;Eoe2Dy$OQtgz4U0B6g3SFHA8X6(HfD;stcb#iQ9`0X(BN<OCJ?y!T~Ux$9{3F9&>BOgwji$tRv8IDu?Qm?h1E<bD}?2$c-_m-C>m@EYr!O9n0)hKNaU{#sr3T}NCyjuXNBjX=yl6_@t;(20*yn*PCvoY~sz^Y4VHT)h8;sDqWDNEyo~BCo|TCV2Lu&)Oz#CN_MX$DVfWLPNV}bx%R_*eH!R1JO`0)!_z-^JN}!*5I2r7$iiFK>MxSO`0`pF-5Wbk4$C>U<R<DA3-_5x5vH+I%4eqDSeZqVZEuA8Iw&zcx_rVXP#K3qE{|6acr9-iWJA3h#x+Hm}d(^kd4lE`TY)JJ0tOLb8iqc!3_>9xp@pw*)z-AV<R)@*5m<QBN~%xbPhQZ5?Jx1x^o7_>IlrBBTqX|mmwR~!i$!XQ9Z-R#?n#StY5R$-K><Mkf}^@j)rmytBG;=yc#lVirO5CoWjQ1cJO}@Kgt$8Ft4_)GoS$ZH#82;h>@5`oY@tl+_-bx1o2D!RLs=Q=K5DB;U%S#c%UevCK}eHJ2LaSS0e`nG&yT528(YFI*fApG=fOooF878)u48v*XpEP+ZBxV<obPJ_qDO_jMYt&O87kAnNvLeUHM`cIC-Bs*n#Mz2KVL_M-cdLeoHaH4Xr>Z{N;&+&0W!Ytk#99_(3Hh$*bwgCbrl?_+Ku@kRdOb8V!2D){3z}C{!>0_zcMKG+7f-c()Z2%}`2a2fvLfCnuQO9k%qif1p=gYF9^jZcK?R915oYv=9Z1RCS$xztSyYiI^!CZo}D%_No{NiR5J5=nP>%)Wy~`1@ew<kr&!*d`)+9$=3qxkVLG1Y7-TzHDF4GK+Vy}6j#5bt~6@DN<ID(VqZ-#e4SPL93f4e6Z8dHcW}sEb)%yVR5r6>Cyt=^ge<;o2&ny`-p;A*nG(HwSqL1@fB{PZb?7~$d33z`T(KOo&Ri^W@|U+@j7+xN01)MJ-Jm|5wgJj9Sr{|kPUmJ)#)g(Z3DQPNA?0U966Gba!YK{XPlIqq<*v3M0egH)Ma$BJ4=#?V3didO2D9|m!(c{mF%f6=$U}l!!(ql8+*`mxIfa-+Q17r>&piQ#d`=Z7@NyDkWsahJ%@>T0yUoOwUiS8wGhlGI8b$(=e+xP@9(ZaH<8kXI^dM`G(((US-$ZAr)zbAR@>MWOK|;Y|I09y{DOSjA3ZVubxcIg}+Z}e1H9EZ6rPjSO-hOOWN!po28eA3-@ojn;S7QUX8+~-=1L1Vpav$qe7`NUYo#XTB+MR&j3p2n2(<xXApHI^v5fv^gr?i#8lR2|1^A5?Ef1_5WF*S!3u=OYKb4GB4DOEPh=5o?K?bU!BSU8mHiu8FfE4Y)|1zt#8C}5Wq9ZIc4ZG)f8m#lbqvF1aT7!yoHb1C?+YBld4xccg|gL5FX#ojH{pw^0@`4ho`NZB#;&A;PG7%Il>&Xf5^_~`_Fj?~x`|C7LH-{6lHi+c$=u#O^=9aqTlQ_djqL&<=6*Q_jb7U7K+`rUfF!dSmy$mM0UagBiqEcm7F%s!WJ<A2+y{}GSR{K-<Dx8OMgDDzV^MgNDM2JM3$HPnI+sX%G(;*eoP2G?~_Qz&DjBSaIsmr;@Rr*tB+ro$Z?QR=@w-^e$pEeOI|NUB&R<eQEr9_qBZg*>V2+mdZe@{y7vPzFF11j|S&tW96J^Sa3#jefF410cY0w!v#!XR{Cw$FnG?x1D@3@{*%ct<pYm0$U(MK3wCii$_A5i=s%Y)oTV<^JL^+Y?O`37ri8qiHl^eg>w$U<3bqRQ+|`=5Xz*r*79LB4kYAeZtI|m;X07sIwaiSJ-EE*rt@vGi~mSrz*e$-NRENzad^Iy?BvPv_U#XM`3FBqB81;l;-MsjIAmHIMN}|^Kg2YfG?%$0f2z3vj?(8U@e-&m0F5)&GaW}R3Bu{WXzzXIFN@Kpd!Ie}`lQ;=K<<6JvhUo2R<<&}P^vYFxl_Px=PwND-gJb^MM^t9bF`$;NZ8`JRFE1|vYw2?UZ<0#jMCTVr#LW85Z$X1hFaXax_drvrJTUlrdDU0VsO$;?4)Y*Tw}LS&v4Lhz^*+8mX4+Z=C*m;!uXMtcs)(wcJ`<)y8_)h8+ji8t0WbCHUYw(C=jyJRX_`=4rkEJxIaZ-9d{(*4)$d2;q{MuhPTfk`6*I1=wbEq0}Y$P!&U{lC5~gkucWvYaDAdnUW9)fGGvzgw(0ye+Xc>X8yApUYcsfRYzT0`alRn%LtP-vT&EE?Vy)jHwelB|BS=i!ZQnGKt%3Ta^x}ld`Z~{^>=}kOaNh|i0ZP<4GMa_z;$?J(U6%>WZg9<*A^qhgl-0k|I+`a*fKB;8XXXzND=f8v-J%AGk`EahiVtErv!RUMo`ZKHL-`s72uy+k>o}9lj0)&#*;1eRpkX3{a+vWU7+9xT#PFLa14K0Z)XQ5%1Mg)bS=q{tjm>8@MDO{f*4gh>y-C5niIy(ptW2OQLIVmB2~k#0e=nNr5Duj)E2#?2=Iu%1Z=QOhA5gpo9S2dOY4oJp0v0_@@ta=~JqcH!01gpXY!VjJXipf=`AY4@HvDe+hpBf}e%wQyu<=!AZ}%i50Y%==n~eAh?W10#g$#pImT>KzU5^R&A~UW@`YX)D^<LQuh;a}GAq)u4U;BjpQ3ZQ;bV(z_!m=rEuJM3)knLCpvKKqd40KkDM`B=`IaD~Ll*%S=D*>xROejtV55{~Zu_o791+Q@RQ}VTbE7ql#Twoji;8Noc=glw-!o2DL+h5EO1_Am28v&Mrqnwt%sPy7qY?{n@_7$N?_{l_6IxkgH`WSybeAt}dI5KnKv=xl`vEv28G8hJy8sv56b$hW9|K}X(YhZHiv{>T$kAXpdzWn<X&Is}LShi++dwiMn>u0lE%Y+q<TYc%1LNVlg`WvNoV(81RF6I5PCZqAI1`tLI@5(;cv{Zghdr|)aQ!uJU(#Mo;-;blMv*t{x*J-sr=VSZvFJ^xQQVl+BA*R@1pN)1g1_qvOEpNGqo9+?ZaKrO$2NVS;zF*^&Q$&X46<^|ir?bj!vr>Z%rL<h0Mj9u4?6KZ?ica>kiWT+p7u#;dm=$X)-ejq#Q^e0zWjAbJ;))><KXLpDyZ)71w6wQPZk0N|wc!@=luyy0Q)VgcTN%P{MD_sIJMo-yLi_!4dNAg!^@7IAyvUxHR=0#j-`46=#wlNp`h(HU;-A$ehAt@;*V)A>@7L|RoWQ^Q*6Ia@t$f`sxAv{_Ep}=x>*czn7?uj2^zGkCHE4<yQ;91PP3N4p?Zw4TT(RHq+Mia+xY5gR)i17=XtDXH2BvMcsjJ7?wDrt9otA!ur~huWzP0z^#7=32t4}IlM)@ZzN<26Dm09gYwIs!AYhU8~a(+en2uk01skFA%`B?fpyhv&z#TCwNx>qWzyIrk+Vr${ks^Lm|<JcM=s<&?Q2M$WG*XH%PJR^-5VF-^ARtf<<VD`vJv0p18<q`-Dl(p%dw>ONj1+3UHEoK%}b?f!b8(z>}BSwrU$st17R$&519!Sq2Jz~@*bXKqUSWi~K3nM>U5mu~OY!#GAiAGgZR=^7*ks?req*ALGQDW&;u^CaKnUuh*yRniyB2<;MNv7hJ79-*YZzd9nnFQ-<D)#N!R9?BHOG;#=S;jLV4?cB?X&E2E*RYRgGG68R22ZQlg(pd&U%i+~&EarPFj!z9S&1kxc08ek(6jy{oD`dsNhi?qAZ*WMGP6f-Kfd>e8CBIOYDD|8NxfB&s!H>WQ(BO49!};^wWQJ4x@Pz7_9MKuoc2mv<E<6f8XNx6U_keOR(rV)h<~eMUy3}T5tZtgMpO>vX8U9P6R!R4(K#)Ro21(2@+WmUHwyT*dZ)8i$JME&zDbHHh4x(&`)_#5IEqhRueR2VbIL(#wTou)MPN)ZwU)w*8_rrWE3q$&*r)xSAFdH>6BRL$(Z@ZC4hrl^`O`u1kv`n_0RspsAmD@rrk&K*N;MQzj)LlhiR$>Py|v?87olnd(Eb@E)gr~)TT1N;{elV205Eu=V!^3eS}m1b<5!8j7IbwYLkDc<2~oLiF;Xg{-TJpWrB-3TGTs^KydsYXRRC6?fD`g$duq{YwKsgZ>ho!pbOZ#D@Lp~GDXmB|*tqp6_GX=6r1kI1`xQ!xUaZ6wER9zO(?9?q7Lmz=B9TlYrje!(3ak!+#46^I1>(VwBnkVVRyY|^7Y&*XN@IgzS5PtlMt~>!jw7hiR{BaG!2d><CVYB$VqFk%YSr|{VP$B{Hw@q7f|Pu0#j2OQ{xq#`EiLjV(d?75J((sdQZ41b+|tnFXSb@toQAO7W;Ey%)29`PMNzmkiPe$HQ2+1E5%;x4sWDx_#g+jVBWcUqAA<^<A%Pta#DDTY(5o?ILk60prHT^2M8Y~mf_^`sf7oq=t~nVwkkjQrxP<;3p>a@+>QD-fZhh~DUbyc)2f%C!dp_eTSj9m`F?YlXBKSe(qkKgliSZB^R3GfdGtM9!dkM8$`4<$~ZlbfKv-TjTHR&rt-ri|+-}pLRdb|ctGrT11^JD($#9e28(8>$0T5QQez1r?u-3(k^3U#nA-yt2-nO2VjG>%(g+rsQV<flEKMGMxnYS~RMx{$skrniCIEx|b=TRe05xQP>Ls&sq{L`;q$JZ910B6<a^ppMpr!ZJsh+&P>r=Fn?T;AZki(8Kl0IV=z<>Z}8wO(9H;DvEw&g%J>CaF}8|PDu9Or1xIQD-Xk2ZH6ssv6}LVAHlsaKV&BKBF*{Vh7M|HXh{vg;+?c4dcoe#(R-<ZC4l$G`=!0UeXW9F6Aq;tcn1|{Q2xnl-_TKy`$~!d4nLvhJ-07`sc0dB?qfp?mW5i-85Jdka+NgOI0%zA3IZE<tas4Xo^RcnXdU*Rmz(3PS!N`O8QYwb6472q*~|z8egaEd_A>os*0)XPw`Mr}$h(Zv#{oG91o1T!bKFoS9jGpMP$Jt>I6~jz`2l**NYE<X-47`Ia$-uSi`WgPk-iIyc`}K;TKcWt697k)oCu4W<+AVmA_6jQ<V{{PA90d3!)EXGf9De!ACak=<ND1Ko$FpJuLq+Ekrc)4Ut`z-iDMe(nb6V`CH^VR(E$cjD|*yNPHX~}<`{788F3~94>zjEQPEe|Djk8Q38y;U^M>i#_$naRMoKLSeR?>7&TSgie;=z9UGxH^%n#%+k{OBRN7y-NVjtj3FN*Zjc*-DL4@f!|k9=vyt>O68z&i!#-_e?SrJ#BUda3)###nW*sJepUTsdEA!4}}O9sGtg$m!!l1tno@0d#Y<F3k^F!}ogKCGhO^2#qj;gY1Au&8;EE!!x=vB2%Kd3W#bbgG=1OUE3iu5G`~hM6e@dXr8J>oAg6~B{bH5!snGa!PjP9$8(<p*1(bTs>=Yj#|a&l1F^R}?`VHFuX`b22<V{I6$r-=%(xK@m%DoqD}sDexcTe7=79>j9I2TRB2{@0$ILHVB<|g0j6{8~%)Be`Vu}=qeZ{~Y<0QtEgwG+Lo&E|205r@6<yoOFRW>*gD(=e+WNLE&M2rXQ171O9SpP_Yk1M%q5jr}&sj@k)5h*0zQTEQEBu-4i!wF-{%GHV!wqGMw1TKb>(QgKzEVFdx;H7oW0`>-)BWOTl{M<g}3T9m(XwX25qQoUC%$3NBzWjXMWTPa7ro@sSqydX=NGFZhkn;BagCauKERu-!`=Bv`^)4PTB*goVQPo!z5l=bC*nGQoxiy9AJo4ZC&+$OuflCugR4yu$a_y@iW30xE7A|Q_S-MnZ+B{!#NEBm^bFafjptt&*Nbf^95CfUOohQCp{l1fsNuIVSbn=017U8i4T8DNEI#9(PD)8F*^QQi;W(R0a<?+Sg!uOZ@<Q^EGp3w7B<v4lE0^<#NE+VEuwcBwRi_F&g$2gD{Nb)Dba86{$(UJ@<690%&hVrA=2`KCz0Es50e+7SCx+Gp}?ztp(Ij^+JWhzwkcze_vcguhGiPp3o1ZtL-t^Fp{;`AR{uBG<We=be~2>{pVBa=~eR}CP|1>)JfMAbYv&<Gt?IT!1d!2;f$VaO?2kiXKKp!wGZA&~Cbi1X4Q54Y}L5VhrnUJ4;*vsaglW?zL+TX;Weg+z0C07M7}u5WD8nPF5+!l@28JPEdR;f3mO=uJ*9x?-t{-Klbf-MIA(%nNyE<d3S09(?KO=D9eD6cwKZpkJ&vno*+=Ys-ky--1e*0U~7J4<M)e+N9Hw$Tj3kQPbQ?Ox2p9O*`$bs7`p@P3R5N-R-=hB-f+9f~MyjX2T<VJan@b6yJl~yqHGsDNsk5tz>OJnU8s)VYtCz!_g$U+5|ZU{WZ2T3L^(nG~=V?MyQ}On}g_Xt07lx@W$WsN3II-7R;a!9eF^NPcaZE4GZDWUkNENkZtBegiECPENj4vq&{D|Ex(KYjm+_?GYE3}$#?sY2}80Vk3t1zi8`**s!X3Ve+SYVdy_P_<dx(UT9qGZOThg~&=MG(J#wqaY++Bcu+@R4zh3^3)tN|lQMAh<e)X9%F5~-^(6m*tMsc7BZDC}&RPz278_p%cY$r^?%M4%u6Lr8q#0}KTi*@f|f4GHvsim!0EAF5Q@-I0`FzJ=kTDg(y*UK;l>ZAhxM<@I#(-y~Qu#jq@XWcOlKVs}KL7o<<GDA$=YVE|nK3&9CUro^rj9c}-U7kuWcE{3jOQTU7CS)dcoX6p=G!@W-#r8uL`|W1uL*uj`>Idjw4%53UHm7$`^{&K&ohyE{q0hSV0D&MMI%{!$ut;CcL#3AN-wNAlZum{g@%C--efaCMPqWelQcGR6ozbSd512NfnA^Z3-XVK%SZdlLLh9>ihXXrn2f(EQ5yG2HGv{Cos(;AOWGf1_!W5njVs4|dFHA6?+>5&$RT@aNqZBu_6{YTkot-Z3!h;+!LsvjS=D}aNY=mCAUpKsOju@7f-Hipxq*@~$a|lV+ev$CLKFXo~4Xg!#I^8f7ttjz;)I+0gxk^~!{^rpsZ;if)^zkANG(@6F{ohTtVIi9<676U4+%d-z!^&4~VlRb??1&??X0;*NJj8NMM#PE*wNSo6?`2)!sX!GjV0gyw<V+);jc7-<pa&ReQ+vDN7P$>#j@rPc!zY$Vi|`tBXL=rbFrJQJIf|6v#wU6rj=Fe_k$b(zFZl0uF~HRcu)Cy1v~0S{06qvAx@(}^2WL*%zT@QumI%Zsf9w68=2qA7E9wFvpzuj1=0s|0lAM!3hUlW^9Yq!x>h^m62g@6}OySuZR3!Qxl<<kCI*cf)@7=`6zJ09x?ipIai?UexjLiUhSTJT(zcmbF{g`qzZd!zFCd-&M)Dj0&M5SvQi+Wa>mvsfGJg<m3-;zqW15y}tWRC!vD{^4lriykvkZcnTKgXzK_z)xA6vl4;`+od~%oqkDIz4i|9}kv5m1r$F2$(Xd3V98?tm&(n*4=5iLh30-G9^A4O|};9Y>=3cPHEP>qb#BSx=uS`viSd@v$=kdaOusib=#8_<9?8m74DK1yPH1i<siZAflg7Pz?t!~EoO-INAZ|{nuN1(1@dcemfuL4Nl9zOoiQXtVE7&{F!NO%*Ob4!4-M--yGh59mY2r`5bP2g36fzB{5C(!9P<&E#MK2K2KCwtWTr0n?!F#)QaN*TWmxZ!`Ej@Tc=0gnNgoQ~*sml-nReP;g27ahc{FG#gRGluBF}a%L9LntaD3y#GDQN>vLhLJG|Nn6gtfjB!nxmhjP3SZB#*soJ98SXE9!L}ukw=<82<L<h<EE8nY)OgvVJMC2j^b80Yd&HZ}id}uH+*!cC~RUBP)GeeUxV_SNGXGK?5M<!DSv0@XLAM2Qf|ysT$a5oir&!MZ-e3!h)lZd`EUVwupgyGj{c0d!z~qbYY_wsDy|y9x)6BtJKse1gmCWkWN_>*{oI6Ng{*{jM?SyC$hReDt%BH*>rhe#K8I=BfA-l0i;F^jl|8VB%N1Z?eH)dBXty~q)D`*{9Q!(j0fcGw2;GtU2W8F65xbLK+dLrpoBw!c#OuXL4h{Ke#<QttLv{|dMSH4xxFGzDf0EeIw!gqE{wX`G|tF=bdtc3V|x!s??Xo*)G3i}+o`{~!Ryk&^0Lucw>oX43<c`Cz*S1y90v^GutLxUSUM5keE?O%L@{DPRnM&gCOxG%P+}U@o)1)FRuhVY&BUh2sL~K{*lItVR!5m*69J+rjafAWP@E2(Q>=1O?^pjOT{xQlAT!&fK*>CG;~ae{Ryz^97P7jelS{XU`h$jSAbODh>1`Xg8`;JdI66^!qXU2;3C%`K>inRS`3R_!1lv=+N0Zmh@KCY^64_yBqIg0f#7*dqE*r^?t+TtFCn7ke1*2<SKmM?Ke|xe)a`<HqhD1%AK&DK?{ZH8ZxFPCI@8*u|xdC)rQqYpJ`*qlkO2_jiYIA2H^U}^?n$2Obp~H%`>N(M8w~-w`5VRWt_}Ynf_|;>F!?DT!3YE8}k2yc?eM1y(pWO-jXH@Dd+p3)DY_gCj#_USsEy{t<)WA^2h%_}U9|U6Z<<;^)dHT<=v9e#zRg9Kgx6^)r8sVE9Du5cKvNflRSgDI%)4BVqRP_{Mil<}{B}p`%A$7B_F3F(W?Xf^$eO_zV<$><I%zm{4!7d*lZ%3caou55!Np3*1?F!&57zM>>`({QCcYC*E{?55fX_kwcn>u}hRNXM;O<0vtGI5aMho9R%i+s(R(Q_!{1BDLsNL6d~N96(+?mT6zV_8R>WPYfUoM{5=W1GF8oDf{la@;pQV7-a>d!(?|F)2hwHzN$~#&Il2Q48;9*R8_g8*{|jXxp2`Ad%G;^=91_5!6S^Tzt%P*wutM!aLzn?-R#9Fi_TaFRtp?aKXv6wp<VzbNt*SwHW_S^sa)g7LVFuS=7j;Jt@v_`wQ|%{_~Sc+;Nh3chq7?%X9uKm#U#$eJlB_#W)vun0yTD1KDC!;9d!A3+w>MXW|p@ADX)I7WXgd2d>qO+cHGLAsUa`4+ZNkuZ_LS;SuM^39ou&8$7bO;1L-Y4_J|n03VXM_5(fW(iJbf@F+x9613`c7Nw%KMmPEEysu^*4k6f4*PzUl1DEc|ql)d`7&;P#|Gsx3(^$$QJ~wPHp^)eD<OED<K^dzI#>$1$Xxl`VqP+b;9>`)rO8{(>GYCC#NAorYZ8RBhY=?Uj&<9baI+?-7MS+woeZTUdE%zS{qn*r3_Z86wMJ7arodk%9!I>V7ACCP<M@)-`s#GaR#}a401w==J!X}xCibC!V;&CwY<Pb$?-1iNL&;|PIY7jRumsUwWQrWu-FtM53uMPgt137fna!wgvOHnzTj-PFgX~VWra4E{n9M!<$u=qm;+JFrH`T!df{>6k)6ZZq4LU}ioMnllWL9Dz%5w!nND3O7rAVG^YnShLz7>wnqMsRrRsQ{sdgOl)5wM}BAiDF?<BfEL{hP+v8Wik%muo4xy{L`W(kkiJMqeNakLxdxDSsUiLycBhC;@;RNHivz%43cTJF8Reb7^5X|vTmzrYYx;qQ}9Yw?=ZA!V_bllS49im2UpFmx`=hX<kStD`Wi_-47qevQMjA*QIOynXVca&bp24CwhUZi@tb+|F4}I5@N#kh9_mCyF=Sd;QQGt$q#SQ!xA4NZya3^Tn`;6-3ErCtuOZ&8^jLd#K>L-KZ<qhLDcK-QSTY)FY-HXgU6#7djGXwa@#~*z=vFln?`0jw@iDt6NsD;d`e>}}0CuE&l?@@r1-y&lM^Z?dg7AXEebi3HxE&-{M65Vlk1|l-XWg~jDK{D$z4~$;fS>`8JsET?ulvtWpjUN=J8(9Ca>IcfNnj{NXlR}>b8E2u-%C?&s_w=0Hmis*5>^Jv-sTOu`SH)s-9k5>E!6`4S?$@e59VBq2(gR_Ghiui8i=fE?=;7OP{G%$OBT#C#&)f!+#DM6w{t@DW6*)-{>yyf+ou-yK#2JIc!58xaX!g=AycWu^S0E_y&L~W^uQV#PjpzQPJ1Hr3brW(z3cU=D&^l!GuzPe{EW$umT((wAHuoRzlWMYJAbo@H;hCoYBY`8>-%Mkk|2ZFeq#BcRZTStTg`Mezr#pJIy8*-tklD~Cnvv^ZWqJs*P{sp=vt4EAVgHr<&`fQ<d?<d+9<`Pj~mrSy^q{CyFeq^$$rJwEWcV50xNaV1xn7|1wnfZ>Jq#SV*0bK(?_#oy$EzKtXQqCb2xouy9xfLC`?O66C)C_xg%Pc;!$SRugD$PTqxc!K@`I`c9if<;4tQkhfCy<9fL5{iCiTLyT&KC6E7<czWAQ2?8|JhoUkm!1i`=4$KKdH+|d2zG$VVMEQpn!Al}#<EB6XS){=$1MBoU?uDD<+a~7)w#%3Cv8wPrWM1IxY)o=uMlX9+*f^U$@aP3C7(ugI+H~@)7tK=Dbrf6{43hVzxU#-+2ovxq`XdNU-_3}PPiuDSo7?v(=jLhu1AwmS%-fLuvxuHkvapxQd410Bf=cqE+7f)RdreZZ#pX#kpOPltr0)?4DH;LaIZA4bvbaF>a$a07?>A$#1C~G6?Bd(z*47kHr*v_?y+k?8et2rl12_Bf%t0mgN<gOOA1^)L&ykwupQFOnko0l&kF7GC$_iPeQ#4tu!S-g6#xf(|YGBprObEJXL*j4mrN#GSWMZvES9`Si>WY(idB?y=Gexp%+DPC&9?8V=5?VB(&a~VGdeEiNCt~2HTEXe(xC9qOvg}Ihb_q~Z0{<kkDkYK6XhTNufhd1Cn&1wI7eq3W_VJCIdmUZM}mqtFP;_Yd`1zgyLW!Hlt-IW4Y6caw>{y0!3EB%%t*C%WP0EMqnVma3nWN&*(2jum1Q~{b7h@gyY92sR8%p;)lSnT_36hc&O&Cj_89xIbfz)+t5m{|cRHYSFyJCe8!(_(G2CQXb2)5TTvM{U$G1A!cQ`C%_hM!N<I1jHcrR1@j3w&6^^bNw*d<O<5O7zCTU{}C+35K`w+5lB?0vy{-ZR&W4UzuVmZJ}PK({Bdw*<&gzPM9GP4A)Yeisv4={9(9+Gl*ioN+^Um)!bhOCnl(_76g>(6w@Q{f9T-P#0h8Y~L8QrtA#+PCxc+ll6oYynuFtVJrYEVCU2MD_{8oySGhfNL;AZJ<#=8r!`(Q498_Q#TF5;o6WWBoc-t@X{mx`5*FoRfDTL(}Om&~A9bx{1~u&;ONy%X!SKgH^R1E^YuhFrM-0OYhpiZOk{1oU=Ngf}`ZLvzH3!Ki?W4n6r-iWiBRn)<c;Q3|XrY9m==2CY3HBY6_Vcx)^m`tjVxcsH*8czBpqu0CR4$e?LHpyz`^ksP#0y(#;LettPSf(2f+qg@824*S)eyR}iKeaJY2Kj?ia@T-^pl|Qub#nHclMrY$hc{pE}?nUnbUC4(Ker{Lp3}{Q4cCc}{RWh5)s(HWqBw)93RzliX`rT1yT;VGBO*RnQRk%Q|aZd75gyC#isI;hx`%T2pm?+lVT&Y9xVH*;7$tw>+EI!I%!5Yb~jUYCw^16uzL6`+PK`^ZGh<akQkNzw+MX@2zt!Ad{dC2}!U-{kpG0`(K;&fb9cq@f*0v~qG;3|S~2KjAa1#Mh*D~ib2yiR)?({x>%8mrFn%>^dcxlA}NsAsq2lc4zA-HU(zkz|dK)TQ9*AgG{+tx{%!3t95Rl!sv8CvZ9gSGgL>VlSvMLODl}HWDl4w~GIcJ{I~>C)SZ7zSrRx8ZA>>(Zy0;_w<jTJp0;^m4EFCk~UpU>}K>o{T<{Kvgxl!hBZj_Iql7VWS1_d`k@xL{mV>XUDnGaryigJ1MT=S$M1ZSX|KTlUcj_G{_Vv|08SwnvUb}F(nsc+XIx&POARoo0V)Fj^U{YPlS1+;b(VdoC>lzC|Dr*K34hoLS&#u^%XyHm%yezk%I5>Sns>6vmX5`AMk4_C0uI&7T%fs2ZRD#Q#qZ6-arPY!{px1RHj#m@D$CKAFCS7b)W%v03-T(fSns!+wtiNA02dGEf_JM@#XtwQbZ(d+c0BshBPz=Qj1=j30zP^0H}-*PrmTrL!a2LF`^_xu@R09D2a20+VKFh#exAvGR=TjJ0I|jZxE9c7;APG57J*R2A^tpR;^s<D7$*x4t8sY{x?D2)?Pu&g+G^iL;q$UcZT%$?o7x|_m<C=zUtgv%I49lva>n}%lp|uxQIm)eevBQI>mq{|mW|VuN*O}W|Ds}ZRY%G>gRlf;h!dXx1~?DYgOYO*td4dz4mg_NJLe254{+x&?;d+}ywnRUkO9#4M-MXLrO)6JpGX{^7WS53=rE-*`Yo`jxM^I^`T`Bhb2rE;V!3^8`m_0mndzvS%10E-(nue1YZM9%E_y~~>7FcR9QSN*#jec$Y|F)l3`uk=GsK#e^8CecQhlskECEO>&EUMx=NUlm+C<w%lIIPoy=Y(uzhoZ4!Yu*ZLjYG2H#h(|05t%&Bl>6=Rq1D*^T<WT<~SoGisNJ?i4jqcG<S`(bM0Ies+R*HRWd5cC7uqb?Vz@|vc{Gc2ekqt5PsT4y~}u2pIM=G6&4;~Ml_qv?4|WJV#H=~y<!7v(XM%~SY8~7*jJ{!3VIafBd|S?yC5Z<k`Atj)vHAonmrnQUvIKeQ&6iaq%Wg|A+8SKJEk>KI{i`JR$L*yGDvs=<2RKaSn6|iCKHN+Ba{aot!B#4C991SN4L`2(77d0TCbba7-O7n|FPq5XsH%E9Vgtj>w4BD0fQX861GMiB@4@PD)c6Ud<sq_!ESIVmvmGp%GWl}Xgm~eV7@*2{{^-mDid41sB);{<OR#ndz8m<uQ8XJNyDS0i68+tCxN)3l{+X0vDj*QRd^MNEVk?Xj@)Gi0sDF5^BIv4h$Ezn_h7*C&hfN>8sd5OtF@~zSUg&x2Gwh}?pGv$-~QmK2B`DP3r9z_$~|9TeVKy~R#zQ*Ux9A^J`$rU{qzTLOKbdReo>&a`1jF^?HEAY#Eg2)xuW3XySd-4ZNa+i8*lV=N_y%g0BXmQXH-P)K(9}Q*L1R{2iKrgu>#z=hzL25Kvt`VrkHyaP(VB4cy&j-tA4UG8F9znDfB~j$8I{Pw9d9QgVtBbG5li0ecuHqe7vtfk5MaNKLZBzHAb}I$r?>=!i<dX=vxY)hh<O?Y8xygh?XAPMs2bZV$-KZELkcLeY`-kC_i<ifr9L|jm}x0&cex{8wM7tS7k5}+Slr`O|&JhRb*EIP-5P?-W)1Te(Wzr*SMmghbJpNpA=p1h?Zzb#}hCc_Y$H1up1`!BlBf=jmBg>_*#EetmtpAx;cx2Vo3=Wu$VDsD6lOAMn{x}z!^M5YcNYNb^O@S;-<_*CHr%jPv>ERE74n6d?#^XkE%o9_A9?=ciZ=5d`Mf))1<SI1#~2_M1q<^zG<&b!XKI=?KKXZeqnj}0%N0g2rjJGNgBhQMa8NG!N?&jtVG_<uIF&X3@;EwFB*#*oao)_nrrGn@9wCnHDQ`ww-lHl)G8e@!;!2L7!s@mGIBckpN2gmW8wuHMu~Jx$*AbvF^;0b!9P$jNvDav$P#dgQq+d?4vH{k!7k|2u{XOz^Kv?A095v|eJ>ZE>?PySN(6gU_B;67AfRM)v*Y@(q$q()mehFlZxPBD)uSAT950Q7?^aW786dcqh6xCvyi7}j*^YwVVBACRVUJ)7q00Hy7%xZ&A6;`x$;|T@mp;BkZHJ$XNp+et$cB<(v;j>YvyI?-Ug*Hu+WWsEVh9x`lG?sz2LIw0#KEvk38-LMQ}y5Ox!BL{Y#+E{qQ4^u@MnrMe7y(aO65$GLf*v<kpy-dVIHpiv|__F!<r_ul+t?-GINqeYzbwl7JKpVm9V};dKf<#zottmc<P{t+}gDLUJLAkN!ZdRCoURUBli^U=dY%-Dscnu9gv4WW_gbcF>|{~7><5~VCdx`<7pj#TXzlv-cAF0$WNsg4+fOf6=Y%JtUpR8@KWwOWx`<D8rXsmb0pGIw5bF^=Wr+3{?oY~dnR-MnlJ)4H}t0~bl^q|WD%}{>k;!p8U%u~#N}b$H<(fqE(wjiwnUz$07B)&se+3c^aV%^!t-m|Ts`CBI%Ow<3RQu{rclDkNnuWQIE}&NAD1RW!PJ0LccO%sZK+tJ^6%!>29*eoN9p}3w-z`BpF}xuyx%wb(sN%qShkLx;}eCq;(QeBxi2v$bOnx%Ir9pGu|GH>e#m8CVSqQoB4SMfl_Xb6Y(<HL<}>EJaTYftO*n6A4e#9Eo<agWoe4Dg2MC~2a<H#S<3o4aLir;;*JwT}G|3K+2KL{v0kJiWP7KFr0*#m`1l7MNt&^w-p+iwrI;4P~9LA!}D@4eH{!ZR_fKwUgh441w9SoOs@Yu+BvZ~=Kl!~Zi`tAzARZ`>)Q;0hRT%k`j5U>q@qB>M1z^WWV-dRP&o$HhHz3-HW(ifX-=gL~67we8aVjG?dXZIlXP7a%_Zm6Ip$97czh9-j-xsn+*15>w9&_@xo9!d;{UP1yT3sMe_sZZO1P?CpK8Vnii<LJh7>R~7sP@{>pk`+A>Bn!CVA;aX`DT*i6&;cDsr3X|P{MgCg5r~;w7`8$VxiB^KI4)c#F@fU3Hf)@U3y<n9d_cZ1{+ea@!oAq3)(buOy%1K;LHv>U>yF=BiPH?f)p0okH3x=jB{h_l8oBUzu!Y=c=rrjYoswc>#c(jFNOiDX_i@o7hPz2!QjmTx#P}br08o7|BHHO+5Rc^EZZI4R9ZpH=mSRw^W%g)hW*BPtkilw0%f;FvnFuwgq#kG2c<P!l2f3_7T8G+b;6u8nMit4eq9A52v4RwH6;Rf&!&7Fv@}6PP`bG<JsG-Vn?R8x|L>#G>3Y;rjgpaLXL^|TcU<x`!V@>UIs`uDs9rA0A-I~9&Lq8u3lquWLaFHVw-G<2Q*70VX>;AzRgnk>`PI=Uo-!f?%mxhwX`F-rTcSBe=BJ-|q1!*s9thP<mtzj249a;TH)S}AefuD4&H1(euyBq>;t3!~*ZgX#!@w;V}(bU@%1|#@|YNt^ZU2F6<{*Z0(S3EkRs8{u>yYk*4Y3`T#n*#+giL~4&+zd({6#|0E+{JJVp)tAG0P&L;x>harVGoCbs51{Q0AxF7n06TEF7q0L#`@AusB%&J65vTujmzZ2TQ@p?LVO>E^R4HAT~V%LeyvftZbKL~ndSwFauHp!=Sug?^uq1VM+KwTaOdcXO6mX>O7nbxn)D`NUYZ4=?7IIKk&uso1AHU^Q_CW9I-VD?dd^VP1k=>|ca*1>-}rGAc~PX8l3w4L8_U?WgF{s<ATT;Q=%At+D(lj+vZ8cos8~6~Mu!Z_hmK1JpUhcw4ix2EK#<NBo~o<P7PLI-RAs7)6?e)qL%&89hO#J5%=vTCic!z3bqXjsE*czss5)#^88&?A;8B6NY*5w-7(OxyiXnlHtN|lQl4Uy~2mwT4Mj@t{LR5DHd0N<oQ1*lQV^;eFGxH4+wI&@;=+jLA=K!$B^-Pd*N}J@se*hzeOl(M7vmk}7RLbA~Ql`^7lsJwx^~qhjHfxuGzvR25i4EcSy*D4`SfF?cHV0gS6;ZQUvX=mg7HOfVxY2;$fD>s0ts3jjM~OT(;er()-wn_2Lo%tyqH6jgl5lC1i(^Qb>h*wA{PR8hKzE`M++DEPugUdlG7RR3@iwk)Myj@gToyeT+@|lR1Iru*#!?w~^r=IQ4+vkm-5C3BpzJd;^sgxqJ91c)GLKt{ilhunu}eE&zFU>3agOM0a$@|PZ#g&bXlS&XP_$v`DX<WcZJmc2#_9>V7NRC$2wEcxMpB9r8O#N0O;=hH>jDkCr!Io_3tE8f`H8QRd@rQXF}^eoB9VTy8O?m;6Db}CWj?y7r%l-k2#E^1w43^XMY?iUfOM-ByDJ2ac06#wFm(asg^%_kjLlB7qD1|wg%Hk=$MFI6&bh=gz5GzO9<`+tvu^HB4?<X>)^KO1mXI)rP%I<wGFIbB)Bn$xAQ~fpKcrJ3lN$?oCJCpgOJ1(c1vAJ6l>bSNd9d>HVpq0b1$Sin90G%V(1y|CLwJiT>mN?MdIk2WVhvO$q+*-F70RHbWAs*z_o8dQy3IFj(`J-Z8x`O0h|ogz1mHJGbNUY{>$4;8&j9-Ey&Ynoarow#MmnDcKGq%t7SMZO140G!ryu#KX)vk-z}hSTAefcDT0kZE{+NQk6GMN;<5U4pw?$N!mTw0-$@(B$5G7hS!^4i-M0HeD-xe9gFb+#(?>&+Jb8Zf<iap^O;vY*>qZuQ?g>)c6nlU<o5PaVCRp~(hQ*z}bGgVQ1X0H}>?1w^s_*&+>gVn@5pJT_~>W+yGmN-m(&-q;O==aQii@N(iIAF!5hjzj<<oV4Gcmn#oz?R)T^)V#Rc}}0u$vwmPk5Qli=zU#GwSf@*1ID<GsBSuOi(=>E-L(_@U~mN=oGWA^yJ&zPC-kFmdY5@H9nh6^Tt7+wp_!$3jwABsi%tFXiZCfAC~puWC^{a$RW(ntzw0Ph{FAPi4vXQ8dPsP^RcK&#k;25T*#nw})e)j=#&(yi%~)^6S11}Nk(yl5!h4}ui(z~idy+85J&BGhd1w|AK&scevy0$rw#Jw|88nROc02JrA@D?AAXx+sQ6t|Oz<P1wt_S4kYISO0!u67|Vm{|+A2AnoUgNq}3H#HjattCKFog&-IQy3o^^vc8^q}r&{=pz&zm;^JKd$n5Xf>B*FWVBAl;ngAV$dEGc?c09Y;3#e6<Dt99smYbI~-tFu>lbJ^4GRE<cAkS;$69Wb7l7i)f$o{zyUM>F#s_D1?2=mETm~584w@|!Xyba8-d;o(nLJH*5fM()A(9<d9C)Hd{*7KyolV1dnomn&|iiD_}1TDEps=mJNb^yrmXmz@!0}+SDMRt*m{b|NHEwc?*bHWlP#G`R?cB~JfB$d1h|D<ynk_NFQff_ye{tkT`6<t!0<>{?~RH0TIh(Xh0npmg~vg^M-Gt`O&Ao#`vM2xp6$zryJmcseb!}YdG*+Lx6Ha$zpFG1r(@Qe7ouk+!W4OacnY7%z>pfzBr!Vck^_N`sPR#y4#AYbFy#>9N|L4np-j#kl_aeJf))T=a=k2icauULx<!K&JE`<hj}WBc4cX`id3I2(h?OOFS<Z=+Do#BmpbF3!3)ge+Ob3U5wIuKsxnc3_9Nm!1lfd!5=(3J_icEKB$-V&N6uoWl-MXRbuzwxZx!_+k1@GAV9Y+I?p3t7Hm8}SuKpDWsvnXxoxig!AJs)XcUL7|n@*YlMq#09#auqfG>ydMO_W!-@FCaH53wdMp*{elEMIV+<&`I%{X7AiJ3SV)5h489E4+f&iP)A&z!UNU5o`E-xw14V<w8)Z#=0X=Mie~UN)bQQ32@liSyE9a8Smy!?P1W;oJm8UCZz(XP&kCiXP^R`y5JmsSD`1c(Ql2D?o<d{Z0?!@N#NLm62hMw#jnWk~)7$l*BNVF2CqXbUJ=0HhiJ%rv>*UTdG;?W;&f(OUcWiph-K@xHY4kP}<qkNQ%bg>-Mk02B2RakpV!Ceirh6O_2$cM<ZA%=tL^C+^%O$^cxHs_Err#=^@3D2kC3gE3idR(9ub%13^bX$REg<>4f&bYn0Ytfiv*ss_G?Z0mm6nldPmpk@T72Y;ILQ{IP?sdCu*HbQy`vf`*bkzRjHo$r6O({vGJ-LO*;;S9Hf)!(D1{N&Bhy$2T{Et+NwMKi4P>N*b%I6?Gobc>1=e=|DqSTfa-2r}nevdD*A`bYeHw6Rr46#Oc$Iuq>~%NOF3GIsPj04ubmtWh3DY!bj7xmYfUd<_qd{ha()J)^<+tRvSM0WRtZD3NWMmSk2t&;M4v#21>e_+E;~E6@EGTgS6<tMw02V+uQ_%2Gt!ijy%U+_w+G^9vwtnA>3*AUc+k|hdL~ay-@X$~R0JS9ZdPa)`psLMRc_*g0)*mbvfK8Lo;t_r4NfTf?c~HJhrX>m72yL8sK5{zaP72C`JL?$M?<au>lq+M>L08=mPD3^EhWuF!Fab)#SRz0WYl=DmKoJ1IUGvgY{`xCeI0&E`WQ4-=;sfzkSo+{^a09F@X(g}K$Sv_QUp_L)lu}BWwyThOPBs7l6aYN-0Sf{(0_lDqN6CWd;vG%q%CN8cov;7CI_tM*eeVk-kmsQeCV^Sfl50s_R?q*{bmevz2K{=c{9LcIKYw>G6-0q3G7sn4v|rAL{91GIInUL{49Or;2Pz0Is8An9eQ1MKWZ1<Q#kBupee3S*%&xnv-Vu@+0##rVnJ3h_Djs9`47)bAb8l>Q_!YYE*JlJQpgLEkxh~axi^F}+SDm-Fs=WTv@j?m1$vKtKOiW0|WZq@EHb3XSbNBi$r@lwR?I?~X1fsC$To=vjVOH$!b^oz5EB|}DbyY7F!ISajd)58F_ht60r(@L;NJ%537!N1QG!GD?*mHNh+ue`;4e?d?S(!Udr;ZT!M{O?8gbALIUmoWBy(9X=cg|O_(#!;f0ck>@OF5H_ad+BWYFn2rH{1KB?Y>!E)%8fXXM*ZxO$YN#e6CcBHf~d=?y0!>UcVDvMHnIz`-S})uv~oE%Xz<R=RBXCJLRo>e@n~m`AckbRa}(&v1VoTcmL;Jx8uJ43hIBUkf-9xG#?7jMKSC-OzijGZ*zBVY<;>HN~8{x)2z5AK-5M9x>$HH6_6&&IuaTz!zw%=3Z+E<;_bav*Uk+$^}F>mvO_x(>4JOLI(2{r9c%)&!6e!?PGwb`kX9;jD8cm2+;`Sa&D{*o%OR!9vtZX^r6Q#1JbLr@UWKZqi{iHBeRH+GZ2Zo2Cb=EEbNWaycz}p(Od96ttB;!aWE31-)VFOab(H>cm`m7bJR8kx_qy};A@ogs?hq*}>N{%Vx%#2Q=dM54!qkW2GogUc@w|s{aSoe4@5i_-uJ%(bfh{l|OQ_%S9(J<-1uG4)ZfJh0<B_-`L;(3SCVohUNmIQNYkca$CNj;H32m4Y-3Pm5*v6BEuFvm#PJI_?KM7G>FbSB3b4hq!o%7q*0U|>3>p6=BCWP5|CM0+)%C4(!>7A3VBr5(l-`7Q!$yZ5rFb>6Lf^q3gT`U`%XSEvgORM42w9+y_V`8;NvDWGUS+>$5p(;+vT5T=U<@yV2JI!ClY)1*0iFD2UPky}*BI?$BK$JzXf{ux<`tNo3K6G7zfuVyG5@O0A(n>5ma9@$(i=4UvNS;wa+eAk?;!%afO~wLY@@aPb-nRZ@x8_pi(a2O`9kbIZ&*hSO!DL_W&3ETc?q`1w5v-QFEG`a~eJFG<n0yY~)j6ww=4*840mkU+|6cMdY5#sv-FI7aMHn>K#Jj&9hW(x0bBf6B5L->x0}MEoVSg>=VO>=mKYn(Mt;lX2WA{4}(Z&SSMuNg@t_T(v=T%tsr6;<hYqFzyU@oA^t_$|L`g)mE^;O+%kII|xUjq>%qDC2cAOS$3$~3GE6cUn?b;@WAMy!zx62vKD1Y+cLsxV9!P7#Qn3`PW~G!w>Ufn<b}GJuH)I%pVLmOWrVNEt*N?ZJa0+c0Im)SzLaDySfW1|XoIG6^xj$|#nDO_pt_EK@mK4on~%mWRjXVTl|*pNnim!6O0zq(dYC5QPdN0Z=YB8HI~1L*XF;0oI6uCanku3oQj`7ZfNPCWn%Z41}Xm02q}(C@RqCp#);0h&)7;kA2uzT=i9|Grr2xUG-dkm!P{E;PCcUxT;PQ!}@$p-@d$r*MNkmH>TsUI9#Z6QGZ-K{&3zO6cJ2)->v&=#mDTL`ZH=%6&P-Z1`=D`Ip4Fpcjr}mQx7l=lJmztm!H3Lm8`90GH<3sk@^1TUsmUho3FkzmC0aDFMfHvy1D)~c5d#Ay3{7)+43&P?fTE%RM{6-DGuk_xVo#7*Ke$ib$MSWZ>0>n+G=3wy7_p!DslfZlh1>VCp{=1A0HbZAJs?of&Z&*VGC0x{{nCCw_|_JdmGi=x7ASEWLOvpfi@CISSaM_RN#?@kjw_wtMbBK_{BF~;OK%enR{^;)qQ`{A*q)QpVMmSF0J-yrPZuvz=dAyXk-DxgWtV?(WqZ*ZqHZuu#0Bn`Lqie{pG=hqBi^Xsp4MruMFG#w|8%nK?Gw1JJ-a9!oty9&%D&B>nXc-x^8$lM`4`LHNo55JBj0JEH~NY(u6z`Sf^cGLv{hG?%%KKtnYN)b2@j7?~S<c?5$5(b(fQ0S)X@5y?NE4YpUzj)?a@A-mEm4pSrJW>T2RXqw{;u@BY<gt7Gox?78^#TOa<aFaA5Tr_0rR|NTrv$C|9k&b!iY^|zW$@tvkVe8zV~_SMG4Rd;Sy_tf*1-{EWi#>Sx5(y$yf_;|o~4Kf~DyUK^Ut$ai@Zu_8QR9ePILmg=uA%Ox3P_V$FGsP(-w@oar2$;*0Sul)9ukG~FEh}_=I2dnsQ9uA``kIiz9$Y-!EK7vRG!r3yR1N0h<V%<|Ov@>65TR^nA{4|)1h*8_L@1-d1yP^u@@f%bf}%noEW)b8Bm|<ALl_OmF;s@hWKy83<FTA{)om_CH8dWq4I`@=o9j*yc3AkuS|l9H`z~9v*=0U<Y<`PQUm`MRyXL>Q{c_u#gJ%BAbzQCWZmz2Pf9v4RVRomgdU`i=R!BHr#VWBHrHw?KP7p1l0ugaKg<w!Z7*Hxy$+8-lsuG5X5{3pCnq`@qiNgRZqU1rTWLA71EbG)pEL5y!nJSW#WsOu0tc;6>B&Q6elC>m_qNfK7)(EBY0I?Ym4AB(`6;(zL5Frp<MKCCUf~r=7(gOpEDn{kO(u`=7tXLUs)TokG5e*fE5UBuATFcTfWl&nk#;F71)Dbb#0WqSXg;Yc+Bn=e_LZmW6!q!R36Gt22Xsv)#jasNQk&ehMWC8#P0P~^%C?pMug93>tNg=g*#3akm2ayIg(UJlg=Zr!Mz>EkC03-wiAP4}geFZYvi;qG}<3e7h8z7rmgCaCT6*kJ`J=>RKVhJw#oj#+_5_rM+J)8ryHI`4_TH3sTJL}J~PV1qeB?1(4X-IEk73S?28j=DctZJ7R7fZV>c)2+4%|Hjq#Z{83b#7y~xY^urW8I{V2CcbDVYFWp0K^s>`jy@T!|98;YWr?XEWsDcpjDzIyD;;610wpcTWAGi!x2^`(+`jgv^2OYn|J`Gy?uib1hkkwST~v9*wF1sRGB}jfCh93iAi>(Z|^u?6H_>fR~_R5ApX4*I1PN7hasS9WQ?%D_m3Cld?~j86IYK4fIgaFL$mW5^wTLAci-(U2wvcLbB5Lp;eZJfCE6E}>4kjMT2P1=09k&qlq#?;$Ycl&2$=`uuI)`TK!80rdqBfV{+7t1w6mcBo^{#{84LqRZG{sRW|Xxh$F^l?d+(VunF$NkZaM-1jtUGIa<xyh0ftvUbEj1gYBiZC!18`PvtsuA?xYM!1w31gQ4atf^TY`1MV&8~MXXKslvL`x2p6;~p`0%5oyG(6=e7OEO1-x)n+;&jDj_2Y07>|S0knF|^7|6Xg)$ytsg?4>0jD>9?6x`VwJ@`j+T+7xflyY6Q-Oq`_p<BHx?O}F4?sD_aW~18IGKhGEbT!1`K*i&Q|t4=ONw#+(UCev`p4^5CntUEyj@v9yY@(xpe%kx>x^3UJ|E0&pUBlM0B|Q3qM=D9E62-b-3xA;!Bgap5*muO4e=?$;*Y0aWO+=O2GT!Qb#{08b{bM49LMS8(Y44`*X-8WsSe7Wlo#CL!=-o3@SW1}3JFXKaZ?qWv|)GiK$XS=ids$$x49O&Rn@qzpo+2aNm7>Y50mlUtrf9E|KJRt#{|`A@&ubz^^)!kMTH7a9<iKd8Hz@jA*%V_bn9PQ&0v}pkk+?Jpo-~K2BX-NyMM~PblJhxIBnkX_ye=JW!Sahz~p3qBP)+M?I*>r(VmaV^>A7vBsmW}O2~&-H`K#{FoJoZ=;WUBNzQU@u)u{yK}t(CagEn<2I=IAiV)K{+m#{s6zl9XFpwEZ_L7m1WSO?_esW!VJVZ6v{ugrqbmcB92iZ)P>UO0p>m@npP94isDbL%ukQ}XLZedgx(P%V)j`jAP0v&#$*q{O<K@JzMmfJ!3;|N8ckgAeYo+^ZtO{b=TNo9KBLZEqF0}+SmW`Z<`_1PpA9-ou@H-O|o7r04XEGb&n5UZ0Gv1EA)iUHw;PPH6>xBKTt%|<9u&rAvI!L}R*A&Ginz_qc--+ZK*j;6uX`d3Z@K2_fn%u3|ocA?u-U5I9}s|vM~gPweKXB>$9zbsV{MZcRqRi}ixH%N-eKrhPaHrzC1e-Mxul^=jZPEaHvcX!|P`{bTywGU>p_6@wfJ=Wzxgb+(KhZQ%&n-Fs3*nN5-%EWB);xaT9_~yRFZV%!XmJg_-VGpX!FI>aXGo1glbuc^ai8_tM3*yU77u+s>^fy;Ls&pK(g!yC*22j%ivmga!BoRJ^7}&!dXhiO^RyGCr+yd_u;XD+Ux2O(a6d1E^7tBBdP%3Oa!u^^j2Uf29PUsjw<`BEJ98~v@xFc_HY6m?|;N!#wDX~l`t#B~0R((%7tvi!fC>3>@4Q>zDiM3#X`9<k%4Q8VhUqpzyD#-;QTlD&Y9XNKLpwtW4V4(vEi1~~mKu{9~?kdBXcd(cD0hv{pgx^=(Joa#cDomeU#F$;TnBlyL?*KI?52q?Cr%`oz5ifS)6_C^n#G{*0i5M@*Z`v>NGwFwizW+rHIE`iEXISYanR}y6Nr_=eU`QQX?4Ns6udlN}(rKm=jYMMhC-)b{j%_jM7$!z&pdx1pNE&YBM=qOF@`-}*P;4pz{NQ%Eq<rAE!ZKLhUBmE%HwW*i150Ros#Dm2?=dgWQ__UAz8A1^b?Vt?9ksPk$|Nlmr`s80AnWrO+bX-Tu!)X<csLLe(EoTCLpyIc01v{OfP25`pYn{Nt|}9$b&+5+rF+8E>yfAl&wfgT5u@c9q2zaY;ePPFwxk}N-vMjS0c88mDG08}JB3aD_Tx6QqQgqO4fK8^39#unUdO;^O85-g^~*L2Vv_>I>f1eO{h_*qVt$Sm()GgwXcl_P)nnuqSa&g|p9)sAe6ysPhrp>Pq>D#xcV2UDvs2t+Nof)#sQYu=4G<m`b~ld_SMb)O4L59iC~^R0D$o`8_9I5rH$|1{b>MBL-s_uLt6R3g#V2FLc--KqPZa0?5~U@si6hN%=QhIUwI+^isJY{m_HnEXnEbgnm8)?86ynBodqM`S3+1^tjAH%2>&1~z`S0yDs!#F4(qXH(>IU3dM?&^v*Z_@=Jz27}fNa!s5y2Y?_ay}9$29BPjA8QSo0gD9q9uvP@^mw%rqF}l|G4!{vpd=z$q8o8eY{Q88T9rd$ktI9E#}z361<C+huEk-(Xy^1zK$yzKi8`g4ccGcg;_^wa^ZO(jvgPQbl(WUV!1O*c3oxy?!Yk2{1Zy$9vcOwOp=?25Nt){wAvDN1%?<qhbiE|pv?e)E)MRbg#Z}ux<LcZ2+bJ%TkZ$;3v`xU>A6G1+XM6xfzZI9GO~^bSQruTbST|#C`T7XWEX~44D>OjFl$3oiDy<H0HD=MR>*Dxw^=c$)XZ^N)EEg`i<4M%Y(`#s^8yTl<)Hz8Sj-|`^i8<+qv*#-zYmlc*!iko%!t$6m!;?x1i<{YmSwqu0E4OPl@{LVpC&q$GrA8Wa{ZbVUSj=sxdoBhwo8@#Q~^^c1D(?ty{f{9BD_z2hC8U0qVAc*%e7pOq)&S3nPzvNM1Woo6l5v}f4CL1Czl*FvZZTbUNQ;aqR>V$-fqPUL%)1@`J4}=gzA<-br`r6HBymgPDS~up-4h3mk1F{%<5Ktir{VzK7)8H;}&K&{ofsbGI}Vn4;EZe8Stq(rKU$GSF~~fjJp@{va5|VBR%L@=~(DMUftEML;V!5pxvRTneZiR32RO7k{*Hoh+VZsd?L@3tr;hYTUQ6zluRg(ZXao+8>kD#d{9TyP8>IyvW06YgcBWmt0uWQ!MHjIyE8#q*~_bvupnO~8?_6ksFN51VhNGB$3k1x)Q&t_*eHKu^y;YU9wPDMf;)4{3?DUx7iS1%JApEDa)H9q{mx?Tc}gfa;cs2ms6Qfxl8_J=<i`63;PUtbB^SgnagchM&G!wn6G_a{#En=RHT>DN+DkpKuW=&n&bb+wEhQy<{eoDTqe>*l0Ig<hUE(Rq2`7n>iG|q6XHNVTN%slKlg{TuS{%hIj@B{Qmv|}Gaymk>kN`p(h2uiF{H`@g7IBrv3+YNYl4wk2O^^s%T1aXw9^+(SbGIJG<&dsIgP^H3r_yNdR0PgX_qfb5s#ug^t!TZk%aKc9gJML52T2562yXjVV4yWmm(0;h)f$pa(5YzuFRsjLj2D@0nJj0)I{=~NC+uW?-Mu(ub0iI(s(M$)qJ^Im#b4WY&zK@{Cy=eH3hR})`Wx~UR8L!rlH@1ePtoFAk0lQ7z67xB@J~QE?P_~02s5(7Gl%8M?YKR)<7Mf=(NHxa3~nLw-_h}{3r<ykZusH;A-yXpvPpV~3qU$Q%NdpygCI;3{%sJV9rSu_&f;57T}7}()_&{P;?HO31#TJB)sA(<D=mWQtHB2`v2&P;c5Re`$vIe18opXq!;N))vCn(y$?H<jDd09(=C^~IQZV1;1fv6&&N*G4&{5XEz_9r+V4!~J&HLQwI~$LTcV%9*Ene%jg+hVd;`7CELr~8=80tC<v`ttBr1Qjm7ORkcaq<dEJ1hf|=+s(|!M4Px7+%5>K>~No5;tE`e8=FkZ92$IM0%d}TmjHY&<Gb&)6i905^=>PaG;g|<LW>KiTfY)e5Rr_-n>6q*@W`1TSC~AbN}@k>GxU!@1{cob~iSz<3lJfn%-}Dk9UQFR2OXoXwUv%!S_@CAD3ngdNM9|jY=x<2qlg!&UL#gcmwsd#q(@sDQhSTy=K2@O`|WIQjuo$k7~w?VG_CZ&a!Z^HdPf}uun|^uvC}ujU<+!?IcuifG9dDvLM$2<U%_<0NxcP=Wz<YW$TrB;Tv@qEit5PVwK2AA?-}yc8o~MG>>a(!sa$)2q>D{_EZ=v#oWQit1(}p@Eb~p#m69jtM64#!?I&99qfXj)C8H13$>=urGjX{Zi>2AMtkyf01iFcl;#gwQxqElD}^G$WXf?!38o;mv6gF-rLGJV@}I*{?9V}tr2WL3lMw@G^uWQTfw(=GUC?kM+Eys5tcWC+2putEN403kPH_`mKS%c?&!;whcUOYM2px=Lg11zCI>gu2Jk^2~bSYF;V3|u{Ko;y{i6}3l=9oN&BDy@|pK8`<!@4v+;oA)wEqI5(@)<xqC>S2it}M>_t6RM()QfJ~SP&;Kc|)8+*oAITS}1zV4bIWSL>ml2Z&Rx#Olz!^{%Ul#ZmN%VwS2_&Q~vFj+caeJs>{MDsMt&85z`sl!SBe0+%lH)4HzKc`<Z>=nXVDOz1YlI1KrM<fbNWhUM=LPC-ME7TnK6iEG|PBxmE(0n0EVS+!aoUU>@-yg!NrOM<n6KOWYWo{6{q^{E{PmI5+se1Zu{jgNS9Z+!3bK(E@(h$3^*qRF2Sk58i~IY{7z;TwEV!t{{CKCXe#<Qe)#-{k+>%NdT@Uge8E67-t9BO%k}9ICn_*gy4-c{XuX<^?7cDX}GS-Lh19eqUgl|cBRzVI0=l+GjI_4V12d%3W;(<wKijJ(YQtF!Wql6C-{R_1eN1sYldXtc=!-WZPs%B@3il_(|Mxnkog(gDDvdTOMww;<`kSC;IhW*Lx%bgZF{O``W+$F<mB7PzFgz6D*|Tt9W@5h=Yqn8nLuggEJ0VjfMZjq;t3v%Jbj{=csv}|K6<NBg&KIFZ1p<6S&9B;wq7OpKk^D`klC01l-YAwow1dt4n4l)SZbLV1zAEk5caj}%Z6B2X1EDUI^hq*Z;g}<4XM4D(Clm8p}u#rmUbz67@90y1@t1rK2e^>Z`xqlN`JC1BT&5slzv6I#DZ|)bJ2)b-`9RP$KDR-B-RdF`9z0nopwevh7Edn1EID1x#daNn=<XmgO6}JvqE6fJg=tA%%2v#^&8K*1Ia8Li~#CCCZpT8kgpHEqgV`07eZ^7WOOLcY#~V^O+qA#OEWpuC<3(UC&%;p%&KOG-Do<62Q|GJ-^g1m(LA<L{+Jhv+)HxQiR;ndH(B<s`UqwU6IsP@(cs4cV8I;7dP@=f8jJQvEa0XL3q=VEIj{)jNDbv@BuR-z@onncF9hXR(~}eDDi!`Fljeip3B&F%2=hO`A;X=GSvYvvnYLGAz#XN#KY7j;Sb|^HKG38twmv8AR@g)oh{1S9%KiJYS7P|Y2~WHWk_OF5fk+W+pJp@(c~jlI+>VWOYGCbq(Op4HK*2?wX=t~9_%@&85KWBO)d+>ywMc#CS!&=pa9#EXo;F4lut*SUyo8Gut~qu217}3`i=|De`8@X#nSq}n?mX|F`y;W~A>KkQp$(T%dS@x`XEb6^O5Rcd>~f}ddq`7NCh*|yL_z8s0+0lg-@M)+xb+uL7n5<)Wr5k60K%AMGM`UGKxw)ZCckZ7%;6A57Uy>1Qvc?kVv@9Ohk|pjZ-nCEE+-B1vt1lj3ErnFbkjY(f}>s=^4D^Melo5*&JWv}-v1jwjw`B#jdI>H!Fg^m2CxMK1E63NtS^cMwA}8*Eag-15WIpSGVQ4arsI#CxD&XpNesPoCfRh7&zA&^xA8KFHS!;TDe)ITEYXWhJREGfVOQ{W=JV}MKeZ&y(cHxjRw-nj9yT%4)H%~RlU$5|zObWsbwlU=wDCwkT7r@lkaPi(mLh)_CN*e{lxbzh<tGu@;GaI$7v5-HK-FtWsBjWXZqMn!`3qY{S~4notKp$+vl`+_jS<`H6d@NXbB8RvCw@1e{V2VuD&td3m~eXrMduyL@hGI>QyC{V7c!{LNK*ZzpZg=4eJKCZw<<Hs5Y#Mgt=OlO1~&a{jR&H<{fBvdRge{r_n33dkyL@5OAoS=hEQ7u3t83&6`~YAQKwFt5^#FiI8kWacM5!GcoM$ku2KiwH|S|nw+`;PR}D_Pl@9A`|N0PrR6QjDJScQ@LvACu2DxL8b&;B_!MPZ{$#G(mON@d>oPZ@PDDC`9p33cRXz@47_4wyPdJD+QP`<F#y?T}S%A?UfM%$KSjtfMrHNvZAs3l34ii!Yue=Devuhw%6Z(J4hCPm5+eqyB&)N!3kW>S?2)<cZ&O?RxO&d@v-l+7OseKEV6iT;3@uC5%`tcgTV23*I)0!V7+jm!W%cdPw>waT5xTy<P&-G)<xw<T>y4JG>0$u*~?I&k{1<MiSaU3Ze>d66@Z;G{U@-5^0wX<sY0*fM+E7XC%r^=pW5&);e6b}pRovUUc>>|Xb#&a;*LA`OJu@_4YNY&~e$p1f)9ZyWtrC7bD;DuYnc&f#Ze`DU;&#N8+#WQJ;%4LoH*mcsv~`FAtuh3*HP9?!~YUrI$=#311T#_<ARlW0ID9NUbTZ(jDN@yG?FTj*b)ZqhBLTQb9AGB;jaP|jmx7CiQ!%4UxAVk71(N@kWo_VnU%F2YGQ^6nAnXPo($)rn%;1d$4(2cVkj=OAbH!(<m^CLjKyULJ9xLm<w&lTHK^RkN$2hlwK_zZC;bI5pq0#uK6kT$7+5naH%n39!o0>IWP`TUU0G8w^<|Yq{XVAyY>|3vF-W#-`&%#*5LxCmVuZKV^O=Kwz{U>qI^a66c!sEc5TjW>@U-q>(lP#?62#(h1@}12h<_?x<yWG6Z~Na6=`~XNrX)VmbqreQOr~E<T$*<KVA2lJW`8MXcQSYfogbZU;K1f_W$ZdVx`&z0&JQ4gjo|9r+0!jbU)W1F2)_MW7zy+auY6C;scK+-l|oq}CLDSg<}&3u|!9^K&lU!Vlw^<bo5aa<Uf?;TO?dL+4eU;09v7brypMSZaR|XWnb{cYhjb7dIk#`2r<&?*tBxd1+JAF(Vsh?Qkhv@tq0h;EXq-LUx6mBnKy_JqH2a$lQCK(4mIV3PO;kkb0bpj4QY1G$9lb^iibho%_4k)ufR65ogC@49O(Fx+n@Yh#L9PtUH&kwj!sedK{amt3b^y8}>FOPDA_O7C`z~*@D*nTXjVI7Mt<1MUURH<TrAP>o8Q1a{$Lq96tA_Y1eP%bH5cXn!F~%&ZDd5Uk(sp``9<Ee<)Nba1Y=SCd52)(g0a<4e#yy$9%x%QJ@qpj2n?J&kImV@6&1Z?v25#1^q24$>`|I^pR)Y2zsDu3QC@4uGdU0YZ1r~-lQKWj_DVag$_(rrsJMf#v8sz*hd$czr!a&L66Io2-rcH?<p9_^cwcXj^(Tjq&-D_*!%G14{t1aQ|3r}<>x7)l~r+|PxN#%sm63PDU9e~y6;|`HW}NSEiMw`_V<(ie_B}n+?6D~DaO8lDb`NpX|eWt;Nsl!lJ^*v1SGk?ToRwAlYLEr9x_@^D^!A=jV%7lFGG+sJ8`IGGIXo$jh@vM+n=`ShNt`{6U`U-`qB3|=&yHb3$k^2o%GXMjne$$<|!m4h<NF(U&lFi&-!kT-)Y=KK%NB%&YymT8yWX-gb2qn+=sseMz?r*2Z><Q&2(fwZ->apwllgTCOGg47*sKIa~y}X`k7Sj`j0hG0u3$LQ2uXe2!a3R3(&w@)OT=Ox6un8_daMj4NIBCxDwl64ca0Sf@fF&`2R@C6#Hpn*EU8UNs1=R<-TC+*j#Ouq;#9O<N105K*l@q;y!tT42A|>l7?Q3O@CWwQL?>cEP~jpqzxyLam-hct)l5!SedTXhKF_>^-31vu9>xIFoZQ!JYv{C<7Da5M99t+NIW%mg$cV55H=&X{?JN1WVnFw9z)?2)uG9MD@gc<MKBZ^)5X9G8nqP>V4F@%C|NlpNh;b_KY3IamGgG2|1}uVOD9sT&9IS^3G{{I8&;MsyC92kXKV)(WClKV8C(24ATx52R-d!jG|ncBRUAyn7GaXU9|~k)nHggGp2PkV8S^?^b<+{nw~@i+s+Bt$HhwSTYH9*2*k%J6Vt)|5;358hZ21HvxIx7S3%^{}7;rA3t_6k*-AKuja({-1E-ma+9e<o06s)>I@~thKH_+EzvHsB<;PepP>ee=@;vubj2zOSh!R}BQVp#XN430c=zrV%!@WTW~Zq1K9_G@1T$`5}`IEqBVL(_1+w%)?AZNyK|nL3-rxsPN;v~zS`H+>hS_z5%WRw?A!W}qcXT{{<d58A*&nWOvPj-6S-g)6$O$mn~DFeIF1#RQbTM1&=n0y4Tk_<eRYURJQxfmSKbr9Elfdidb|ta}SUm(5J+nNnxYNQJFN7=@QRP(7gM3SXOw0<Hif7M`7h*H+d57Jlj?-9?v+@cK20-8If`2oHc>8aU7YX99NFh~PYk_NAhz69vxmuT}+k=p1mF%5;&kYL5`8k=9T=YfpORcB=;~EnUIDWutxNEe~6Xyu<k1?6``!p=;s3IkXzV=(5vS7zu)`nIk5ld*7O-)@pNSzp{wsjy71LuNcV4`gQv@{^<HNjjLv^Ir36>?5hidkG9KCD#Eh@5ukm|Q~8Nm^V@zEHQnRqgA)0^QDMAUy|wy~-h9JLisEtsw#cUZm(p7f7E=1=pH?!pvdh-Cn`EneG15w+sha_m6lu6vR(&v&I4x{so~tT*xq$4OC_RejVs*>?y2M=;KYFEW*6@C8Yy>!NA(Hz{fM!HOEL~SxlJ$rH8&hzcP+D_P`=55Jyl$d}7??_EG=x|hYryiAmWUdQ5{WZrAnJE@f&*xcT_jQfg?(b~6=YMIy@0JYn&JZbX~Ay+W>uYA$kE|78(-?O@0BaJR<|{-Ept{hhN@?=^;}jd`SGw`7@(M~jmuKs{6cw=l>vIfMY_fIqI{*YnQu%Hx$6RV4N-vP8oz)xFS0%YsiIsH(<ld(#F@?#bH6|+(`TnO<RQX2_P{VccHs9>#icSPGg=5{28z0}H5oC+>1HRd3s3C42nPbd>85V==v2vp?K5Gq&|Xc{eJ62AhtW=b&u8}Fu*GM7m$SBKCyFEF{a!aiI~sn>q>fPHm%jkk&!HYDC*LKa4+u~Or9LzIq=48<yP()*{2v5l;Oe8Oay{JUJk-GiY+!g5rBrzhidc0y=q!ku7PA~Yh;ia2cqZZ%fA}iL-t_{~E$LSnrC^4xSP(^&ut-_#=e;s!pzU+nNje2D8ZhlzJsl7Na+=K({4RTecWky7sURZg4I`bJ2uf9R(-9J&l(&|+XN69)3DP=z7iR-nxfiEd>MT)_zx47~v%VO}t*X-dZrr%2xs_Qv(Uya|`F1Licy^21ZgvEZ#N=Ar&F=&KdT{fDYp}ujnWQq*87eFBU;TT3ls?+weg<_Tow?lEM}3R}#p;S>%nRbSySP7^9KB?vLIh@bCDETdtSVzQVSLYo12Lb2qlZQMTEhf%f4(q}#~dhE#LuvEub3RP$}wbO;ND@E-u6BwrnMvuXF`~}YApdaB=pm@Yu3*mLjo89=bX>DDKIu?q<wzgO0+pP_n@KY2PCR0vaIR};&K1lWpw4F9ShfV$v=fz9~pgIUfo{9Yp;#MZzCCMz`MEJZU8DuFbE8wCFyBP!j*s>05~Uo0DAy?0OTDZ@(al&2G<glUZ$@24RPCEAsiGg<9)bd=ye#rE13>*P(BV-(XzTBQ(igDFReM5@<lJA&QwF#{d1!GteF>XoywV+lKczz2ypknh8fy8nw~J~g&Jb4n}G2@CZZGSQQAh_mI0NvdW6PBM^J78ObJJ$L0%ghA!AZi8Z@uewMAl=5@MK`lIYvuNJ*P~Fo+^Qj_8h>hAmkz=q~tilkdE>8%EdHw0-dG-&gVWB*W{ZDqg?;g3kpQusGE;>0$i%_wg#e{)C2x?@>BV8LeUanZ{xWeW2Xc)#3I@>jv%1H1um#`VwW7e1j)*`c1uC1-!_}Puz<Gwbhk-DYkMH%$=?)jHt^iNKcM5zGA$|u**AZ7YlFUVd&~dxaGYv&qRmD;o;?<r0_uxu7lfOf<?;Pl`y=lLP2dbZjy2HrDc18m()6Z)<cUpWbiEoXU=<3MJdQVEv^U`m3#NXAn*E)3eqBr{1r+A5fZBdL=1vt0|kBR2*fjdAhXLh6|hi_#7s3AByCuP<&O*kDcxRqHJ&!78v}+03A>?I<771i>R31wqvoG+C>56rRu$zA6B4-n7j-}hML(H|gy7>L5I(*T=wWrx2!^wn*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`aT$iKs8c#xUmfG(5Ey8fjr2TEx|I&Yuu@9=meN3FkO+y$Nm>}z9wej4abGIhT^cYAG^D=^9%O<vqS{cnJg{r$;9uWm>LM&d0k<#M#wT)+o~jJ>e?_j~ah?DH(!Q})yy0UmKbYNrFfhSJf?^%cbSPRN0u*jOGOS$RtDJ4aF`g=x=s?LrC5(YnJ2VDd7NLM+u@4(Mr$00glVfdgWl*J(<{|<=YB~Pd=ml+U?!&F@m2g{JFYukDH>sOa&B}PYrS|Py5xo@^WqAGC_Y?{wPI^}j!vzLiP%^t78YUMJ(1RQEyjMHvOz%<$Ao~N&x!TI_hiInc4B1aL_i{x27wD7b^#djj4CAlbwk|P@2-)%vjr#2~cEO&3Xdvc5mgMboR1gnyd~Q9=(3`WALvjY>%03QEg~ldE(jIsMD)j{pl+Z&F4fvWwo`fWqL7vz0`EyxgHMo_H#+-r95X#Q;4lpcs1SAAqr75~dp|)Mu^Yz}8F38K7Rq0i}3G0Rrh~CXMJ*0dNIR_7R?Cfo@JQ}rR>9=T*GAf}4=si;DgwIClvQU4SCqPr#pUSJVnl*1j?uXGOxTUzs7W&Q-oRc>kAufGpqMH?9{9gG=x}Y{H#o;%}-Mm-Dryj+MfqO3r3CLucpC<cH3k)_1e=@><DJHK8vOMS$)+kmO1!i_B!^WyhC>_aAN<XFs=y+QlIg*fYctG=_8udJ*(L@K2D(-s1ysdr*E8-F202&}6DSXCZyL>NjQ4Bi+nQ#Lw0KP&Ds5Pqvn!k3y8(}VaM>ZEb`hj@}0vbQt!D1F;eG3`_5TUKal%@RyHY26U1tfi_PL&-yIKKlALFDFy<-fFURIn`$F05m}nhuaVeU%FW3leuYQVk9UXBqRR6F}MRwT6zUK+@CSuAUTxSXN9Q)?zR_Y?~W5tZp?{vchh11hW{Mgu~_x7nm^o57>NV3K?4@Wx#j%Ntng=Exw2;N>D_}cOu%KN5o=kqKByQd#M$$e?%q!p=R_S{aX2-HAwltbEum@64|~ON)}@YNGOO@MvV6~c#mBxkr+&v-q-GnR6Kvyg?Jo4uj^8Po+LK(>=&Y!q<%#%<0d9G(L*i+k!h|~!_jZ1U*@+MwRGQH1F3JPuas}>tdQl)85w>eZa5f6I&Sbf>evRW@T;Y9SXsrrGi%lp)o#7|BfH*7KD{1P>nk4SzMEqEAb{7}XGxt-_S@>=X^Rj6=m<(fhPyA#G!5aM`zso6vw_Au)v+2}>yGYe&7|F*b+}2Cb<1++$KW)8`nEoEEwXfL^gRRGx&(X2Y$2L6wD%!(31c1|TzW%(#$#D8V0qUNg;*z1{Trg=aU!?fH>|S%=zEUaE!QHMx*!t@tLqE0OgM|SB&4p*&qQ^suB6t&L)nxLO-%e9gnD;{f}}95|1qQE;M3Plh>`b8{vZY+<K9guedVqiK3{vVK3D^@c8R@JfN>1L$)-{CeYY6VGZYnncLt}WdaC>Rs4_y)N4M~Vk44=QSk5g?_L+tz$<jV7{rECn0@Nl-{3c~d|018Mt*wZC#pcx<G3#(3A=+~T{b1L<!y{_60Xwv1ii(v?-md`(4+%cqWS7xIg;zzHDzS<i>z`J6hr&H3Rl*S!cfSJOxIoZK-=m@!^KAntN73xFq6iq#>-{dvw?F|1X`JJ$cY?Im8*xvb^$Nt(y$sel*lb3&U>C7zhy>xxKe(sF%r#;*FtmWB^C4iPDG)~@i1!<tzGzk-gn-b}X{iQU<fJ0?+bzvUzQM<GC^7=`wS;Y@`U}N`%rs#+-2GsE_>w$IIm@vZyyCUYi1&d`49RqbeN5zOnW^la)oe7r)XPLYd6dI(q1sce5R!(!9UZ<J8b&PlfTbLaF1soX(gDtL0<|uS$b!Wa#x4T3`DI*Zdv1kDu<*eTyy99@l@J~(4{yBk6w+(um4!PXNy!mY7aYzIYkbmN2{7<BpWE)3mV`kuWF8ETloHt~HQ6xQ!>>tyR$}<b-}r^0q3ic7hh@UZDmxnmA`scyu7f${K+8Rit!>(*$=Fv9XDq{p9$c>4m)y7@`BkYF=2x8MBw_MS#(?aBw?#@Mo+3u?a#=6ky1U7`U%{cPru7Z!6ronts|J0D7e$7VuCIAUi7#3FS+|c#eNxj1&*(|}!n@qn+<$_Hz$+zs32)5(=Oqx(<#*~(tJcEpbN`{d?1(__mHII=04UBf-PHy;LH~{vpVgmNpg15)nLx+ftr-yrnFlT*Hm;%b{DY)+XL3&0#ZU$?^1dad-zIP6d=dKb>di_5d~R7RR5lyzZR+z7j{&qLn(#Jg;Ws*L=f^Lv-P>5UvS21p&^FgZr#J8valwI%1Q)QdXl#u4wLB`sY0J<E$SYrE5!E=y{r2xZl5;j2O|v=6F8??Hgdzfh9MK}>8VH7(5T?UeTI@?8*%-^A-QPM^qMiQ+CcPF^Sb3GMb%;n9fU+mz;tp0F-$eL(j`@{L_~yhCtpg{I+2|TZA}|<~qmzzw+Xf<&e9{Bg#l>Jvo%7s1+az2pj}bK{{6R}`98%|Px>h=iRp%>hkrr#Mvb&6cF!#0mosxU%#6$K;z!I_SM1Rr2Ro(Nr^P!DP8k2E)_3Pk##aj#}ZN1S4nHu<%#$>R<CT>3K!8bou!hHNCaL)hEHY)Wc*iW5XJIc8ZS7~lNd>$b5JXt!=f1tXHviMbKYOX8_y5g64OZv8jTiVN((+G6?7v#ftqKD;WORZY$*11O-!S7Uuz2W+KY`NsRvVJj!-dZLl0F~Zp8~V<(YTKOTKy6_#Vn5~jsRTK5{36yzA%;lI1L@~3iRvmxjtqtZfo5S$JAgqup}5+*2o1fnV6o5VJ-T_6fiM@Mj#cI_56CeGLcdS2I@o|t$0>2!X$2`tf5;(9hP3V0-mfjq!B=UsXS{!hk5c`Sgc0Yh9~vSHE~qI=(*X^gwA{OVUE+qLyMVt*kw_2-B+6p9wmjqb9KH-AF-Pu^`X`7AIP{1>>&eL%#V8s#3H&$JEM#Rp)XyBMNTiu&e0_S9&p9ZAZEZWjZW$3xIlcAQ#h9`<KZsQjDzb!%Ges3S$##km&EI^jzzSUHXzaq`86hPCrp9*TJiIiw(fcdXiHImBGKE3HJo3JKh++44g5`3%sl5`%mlF^UQjRIIge2U-(3UOHcp%bRu1aAQbULKmj|RjjO)9mW-i19Fr0pd3!ExkR_3hHr1ZrIf7`?M{w^BG;4(9`#)(uEXw80KIX<1pJqMZi8ss>HVS-+|{TqRMI-MX&k9Bz?ApUgmt%%PkGBdLi4ZjthxF0bI>0F?Gs6R1fKsh<568y<LS--si=M^}?LYew%vSx;O-`#)#+dQ7l{J4hxCt4j7NLZ|@b>Fil7SF*wo+~37K&1v2_oh>ws!pRt9^dgHu4z{0T(bqboOmC?$3p_J=6MQ{2uzwoNMG!1yo1mB%b}zO2&JFVLcA!BDIvjfx<i7kxB50-u^TJv{<P%jLW5uk?iDaWTjvW_c=9WTTM@+=7x2<{R#i5o2cl-WD^kl1%6gg_M;Jt*t6Toq=Ad}rm`l!50r4KUg?w#K)_j?ZGpA{T?ZkpvrgtXZ9NhNN5*H_(zx0gRABFG|&(cY-#d0vG5zKStPqJXf%`+BMCf+xa$&)ZmuskAIS26heeDAo?zhKLfp<~mHeLrMstq$@4d&Hf)Py6ep*)TT77*;cY8Fg_F*Hdp1xk}D(`>1TEq=5uV)h5$@Z{Vb0>(bi}ISt`)qB^5#XdV&+nQGrY^wt)e5KiP#;Vj~j)3QK@lmxtJ%#;ss{HBHYSA2m31WemDViIjkP1>OUZR;*Kr2**>b&|qN6Jq78e(&E@W+++%;zQ<y%Wslz`1O^)d%qz_J>1n#)ud6{;S0i5eXsny0WZZ-RI%*IM6tJa`4y>?f%1C9BNhX=(+=@tw6S)Ao0J;DXKhYfBrPjvq>MsqoQVu8aey)*b6_oxSH4|OQg;G%!iR7uZ*G~2d%9(XiHgzR3jVfl(<~7=gkZIQD!DR?}zN|z_LCBU;#<^3KD6e&V8rrJ}2^n*gpO8jv<9VuPn-cdEM5ZFhdiIghB^WnmpXgZ^UgbcZ<`GiHTMx<bmXC;)pg-rLe;b<Mj30(uB372CN0*WJ9g$$_l<azCFq2ErgO-i?IGjz1$)Lw%9X$Uz(bzK#!;i)HLGJE`?-@ySERv>}r(dERx7Xa07!@J5AE+qBQ{uf7Vu)<yqjlmW$$k?#_SLAMvBvKC$CTVQMS4aY1sU4hpDL9oG!<>K8P_PRq$|#_<kfY?HI$OVn7VO|7)A&Ok&rQQiW*^ryre`WiNjcg7<4~gbw;j`be~;4B_5K`*s-l)7@eTkJn+fj92U}S6%tmXX~RwFwXc=PxMagOUj1514cHT}Atj&aD{K4G^c4vr3LHYSV-IuQ#mPu!<q5P>0*mlPF)ab9VbUy4SlZ;F`C2sc(vTgsY#yuvk@1KYLt)v8dAaV-`d-LUF<l~JoRuu$5rzooiJ8mr8&gdEoP4S9C6n~zbJ^>cJ4i?-%DFlh9M(ol(R8C3#F%osDxH2XcQ)ITk{9eijbHU~G@C?mk%&?CTl6B%+~8^EWRKKHX%;Lg*X!fVHc8m;ZzO!kD@5~>q_O3AxrRqP;XxUr4}Q{0Iwv6o0RRYmfPgqhnu%~K*brY>@=>=X@$pPl{zSJ#3)5$6Tx=-f^~F{^5&y~(KFCv7<{!Z*`N$_-1D&^d6>&z#eAOwbvZ)4zLXP*;Le@x*adRUarA5RVdwSX2#g?f;GaT6{<Q>&njfISpi@0ODimi?^6V)Yy6CF$F9-)#{w*g0A1?&W28HR+Xu?KS5#Joo?(f2X&khhrC(kFpux^U4VC@d0xG!6-MQni>!D^1}HHRwDLXx0Q;hOMYWH)OSq0h59VK%gill@5us9#%T@@N$!^63nDh(%fm94v^+_F{yR2>Y(&F)h~_~D!Owap^FiJ(jl$R1+NT0e}7d?xedE?%O=t6NE8|mS!_a#=7q@wV#9wNV^graCBOFPn6)>%dhdB4Q~a5cNit?6&N0pd%?L!qGGyf3JtCs*`aqB)zK=iIH`D^r0H|SUNP<13B3D)yNTfjPefw!!C}N^DtdM!v_D-;qgWu?3=x927ZLc%QSmzTZ7c2hU=EvnY*z4PVYOt^*?2fM)y(8#%<j!;`F}*KZ*Q>_Zj^%<|Q0<&-U=Q1M&Jmk5AFJ-G{yuy&)IHks9w_5$zIM@zZc{5~JjJqV%C=A9RI3R-7kYr;YbPsm*f?qk9I`ImS2`X{GX1>B)%NkA_>;TdM&-$dxc>5yhRx_lp)#y&vXf&zdvy6CT)=k!Yg0~e)uK*!TlYLIccFJgyoIr7!yfoY$APN$MO*lt5(9{!-NX3H|G)cc%0YqZ=tjq)?T9k-ulluY$%wfqC8%uJpUR4O{T5hM`Oj-Tem@5(L{;l<^Wp8BxIyM`ug4Wp=faT?R9%s)D6-oRLhKT|s^};({M;9-KIo&4Rx=CbM#s|x6xVwlHdkXYiI)^XJIzQ2Im7GpodEp;1R8A1(w-e%P}sK}03>7RN&S$pJ?wbr6ERT{tk<cHM~Gc9Ug^q@c`<vr+Nfe-&8Wp#B8TmU{5j!kU$P<Pv9|<L;#{bIksqD=P_u^2fR=crWh7%_Uhakl&2jnMCC^n%?puynfhyAhi1h$`YuW2~<fC-v!a}6x5iPrMQ2srgJY8`wRzwe(!lnOOaD@DG-lEykrr%f8Z&_UrT>A5$lA3lDb2I1-xO2<{Df3R4)}nE@MDuf6h;GDI=5(;>swDTe=!9wb_2du^IBp)ZEg$|uY~O*=@E?_X-PPFTbcxOF&505A^e!zfq$<)CoC(MI#er>%cZ{gM62;X=c_i#~FAe3WwT46-80l9>FwnSv5)awDcwSOJ11O|y8#$^P=|^kCdy`RKKS^bz-`Wcjt%n>ekqXTXD#H3jyufghu7LG3EgN!kJ?>-dw%)fK0fCrgS-{*Ut>)O*b3+0VJbU8{x?ludAah3t^Jd@>z&Ed@rL7?FTv2v=@xm^a6XogZ6b=rd`^A5Tn1dcEEWmmYlj9@4i2H2nu&@Q_LOX1B2{`q980ZiLwb5vBa`923aw%qW#FugA2sIc(L)MY38aD&#i6>>ugHkP7mWHpaKnSydEM}`3&omH&Tw{KUG$}{~-@<c*oaoIPHrh}IJ{kG!1Mn1|_Ioux1Jq>@pyF~FKJP>FikQp~v1Fc`Sjau|1$|6~HQX)%Y^lb%KBEYjKNEm|aj_^0rPPWjY6)`j!gCDd8Kbo^bx#|IAVC+F?%09}O064$6{a`i<7UZv-6HGO2_^mbIjz{&vKs($Fn8fDO6`wyq|L$ql#R<)e~>7Mu7?>1MMWNJrn-j!X4|efl{iTbPEPK+5J)#^HUrj3%Jnin#1ciw+DW*RcmW}}b8(c~-U)!%eVt{>5?^ru@O&#A=JA69W<XCANbBR|sT?w)fzSx75E$ga1WO$Rz;3{ziXEy_bwHUnWG;HJTU^r%X&2c4ppC_$TZ3Ax?PXt4xu)jAgXuI=FL^+ae&fvTYAkWRS*>Nq4qBh#OsT(%;1#jb!Q4dpW1A2MEF(j?1)kRytm&~NC;BR&Cqb-OloYUz_lPo=QxC1ufQZZdhvZ5N>zh1jVM=tf=70}OW$Wu9TKav@AkkL8VE~Uma}atZZX0T6>l!{OS;WG+$TlnhwAn+W0AfyoQo!n1*JnFvi~UVuy+yDVrj@4|+wk1ly9vpp!!x|?{H+Do%-Hdx%L0|&0q(?s_)wXES`1q)X0m!HeIbVb7gPyHZ@3O+PZ^htXk4tH_gwW_!vy}xC%q{RDm7lLd>32?>7#-bl=Bm?ZR(Ikjv8uakoH(znK0z(8x|dJ)C{xVOh!gba;;YG>`+2llJ~lwB!MzJ7-OJ?H4Aa1Y&-A!LMmM2CM>W1DU=lVBEUivRnUN9bcXM3EO^DWUsa8KeLRmrk-q<j!sK7<LJaKSd>GvZ@^A_Z2*1Pgc#k4$M8syUJZF019gQF?4P=P2<bs<^(y5wgRGwFQC=k2d%48c$sXQ$sH>WPi9dZ96cen|H;b@mlNy0%n5!bu|y%aZD>%u0&MCqpC+dd<~BAPF|*tAE}2xGPpc>j*C8f0>7=0aS)*z%m6SU4yt3)c8-S>VhjsDT#^aFGalxsQa^PVZp9o}!9eFC@w5e>4h2=fNB4hYZFWz|x~FF`&$%7(gW!uoHnqOBSiD=R#iO`p^tGv+8cP1d=g$UGp4Jj*;apIwDM`=^a8SahApCx|(ds-Z$a25azbw2>69fkhh7MtYL{9)LS6D!7Y1;(SG|n{c$}t(~G`47w~o$EiHBaH@k%#K51UpY0;t4xeL|9Q}P<_Chmm|B|Lz%sIpsjkL5ko_0u9v5OKV8Ir`ao2!@$3u5M-EgV=mPJ6zTXgljLOm8hdMK}PT*@a?%U&K+|Y)G`j($l2|QXWhCNVR9S~o5{7b0$g=-bt0GMSFGTl;$fXmsAR)ZbV`@aCY8}Qu)Vo4AKMIxf3oUxan)t57<2BV@>mGgqwy&e5D$ErhWUjsD~xmSk<^`o!5r#wnXmqR?M~R4NdwwmNY+{GyFK|=DC8HX$(2lC=d1#gpWn23g_e!Zt%&03^-mkG0^{ZHo}CIHcMIIl1n)BIpaD(*;25DEeEjEMVCr6}8}TLmlKeR^Qc;Vk=DHQK?ouU@b8lgZRkKpX)7e@zsT@Oj{J&Mv>p_x91mfVWQAE^3R=~q6!5t%cqca$Svaqm*NwcLq`c=l1CJQ<f3xp3^XN(%AKy!*U+llfFvZ>*XH|0p41X6`Pe3MD5l*ow)29y<hz}1NZ7l)b6-Vgzdk_286*ox(0eq#Ea6V57q$H&1Hb5(;B)-#_o4b0#NzRd*nK!Ow5$zbsgM=bsp%m7?pqY(_DtKi`pn$VW->=4dHnfmp&P7zju#d!r!($spN<lTV+08muH9qA@6%&O^`okyO~g#kyQ@)~jUSl+MSlzM#m9qKSev`fK&J^`RQj`ugXhW*k7*P9MWK&3uPF<kNXjNNfhbO1g^C|kr(HCY#>I5<PeZfM{aMWdO~S(hhVgrVVT?JMwjh$E(~#N&o+h#mB80&0<Wn6V=bLX2KlMnOjd07&G+Dv$?)jfrt>xaN9&#T`$n0L%788%CjKaT3oG0n3}dLl}mZnt;$PS#31T#fjd{Eq80x1)&DLoc29>N_q<Jw=EC1lC+rz?E7*3^{9JP3<emN<|=+m_HjI%NM5x&zqFy)Qxb~9gz}gF(1fnmA|xG$Db&XpYu5)QVA&F0a_CREoV0_XhlNYUIT*#+M)c(3w2fFpyjd0ow5%`j4cD<SSZv=#8f~%vCUt0n6j@HSwGF@>wzNoWckgadDnSQ$t?A>q3y1WyDieu)@p&sPCnr2TBs_A*NGSaUI;Fmc)+lZDzmB!pBzZ*CBUN(gGFftGFNk>WP##ws7mEYJLCs~H&B-fA`pV1SICdBP#3;iS%VAJRF(@jmY*H$5WOqI0%IaFbGm)y3eHA6ieZqNRDon)^_8D&tpYAJBx_?7D_qFVjCZ9U3afJikHj>mzM}5*=Ax75Pj!OQ8LW}-JToGs(4D3L4P3l{bb0oDdezVF5f>see`Te@^56u{2IHBdqofyh&eA!OOr$a5hDC5lNvMZv*<>oilHyFN74r;O=vzO<L5-X7;xY%gW?47qiZ1S>3cA}$%V0|yEVp(w$d;!+>oet7pGg`G8aMtKM`VGXS#$dhxAfe%wLTQWZ=q94A)5ZS*xcjM_l(n9cKVZ~7_NJyfsKq@GNh5oDuDk|LAjxQPvoSc!Glq1s$t^mIV`&5NzVoO#vwI-j?Cxr4V1go^G|E6CS|`D`O%EZiBrd&{l20pZuvGe(3#=2Y&Nr50@F}3i*#~L}XvD_yECuveIF~stm96p74T<9iMemX+Y~^TcviARGbIYrMxRhSHGFs9R+{Xs;{{wj#Jl!B;>hjZT^+qJ%^FNn}EBP_S%iN+CN}(5-$9?Fm`l7fgSrio4H4m-B*D2j&R(`#}tnvJidph1c^pT6QB(znXn?!FVg3NX5En*^r@1MW-NzKqp-QdtDe9$Qj=-7{^QQ~tJDe+Q(*&k%@h`8!oFgvimM#J$djcVUtM@qX*l8*2}Z?!l}`g*El@mZGUW;%Y(_J~Gys>GJ#0QzWQi9Bj!Op9GG>1wHPkB1}*#rR>;SeGNo6T4D<2~t`WPC+dMsj(rwGOmz-e#mwQyxNZ&0ZWT)c73m%`<7Q;G@bRJT5XxS5IhXOj2$R{STfawA&Uokt<(6`&=`ysaLUYFW&Zpp&TN=95cVTtc1q^hxN!d2r_!kq$y@=1R|2XD(J(~dOlE2us2D8gyoUW0EL=hS2&ztzLc^lP$LpoPUjKW=pTW+`OM0D^*Rjl;m|{3WM0#cKjKtntdAPqA3}cK%n0Wyy1K$GX0+j|**_kPbJcx)BEGw(=y>@4WnL?ImKPLwh^@Y0FcHtU~EK7n<fcB^|>0uR3x>y#Z#Y*82gP#6m&l9t_fmm-O3KmQzKM}e%l4Y~mSepr(zR;7+M3l3~0`s!h84_7VdtlU`>}d(hwa=?u%MupEX`_eI9*2_39)@Kbh;1Yq7qn*IAymcr`7y#wRgWNvC7!T>fvI>zMRUobRON80eauwOpiDucFAHTt#_pX!K@q{Vfq?`^BoYjOSZRwbmHbVbov5T87)%k{Kmpqv3~a>=93m2zlkNa)fB_Ra|H4E3QBQWh>dhN-l9|&NPAF5sdGB=v)aYoTGyYYc_4hyzqf}rBqjbfR$fCvKuh!SqA-%J|T}n)E#I<pi)&YW|&B>+3U#Iv_As`$y*yv8>tTt^{{8LJ5<^2YPqyh(*%KV@IvN{Em#qt?Ic%T%=h3Q*5AP7Lx@J1se`&&_WhjPw2XK5`66xwvCD^^P(hUxplv^`y0BP#XDygxa}if_wsD*XY%f#RTkCn_iRmy!P=X}jifTQFV8m&XF8<M`XqK%BUD!!yiCjhJwCpbfR*BM3m^0MXzub!3XrNQ8t4M5F<xwcZE^2_g)Q2_78a`<=I54p4|t(6-8E@R&*@XmD=^i>JvGU_m6p@3gq_OXy^HaHxPmgF^dX+}2*|69W(xMBw+FvSNGy2-i;X&gntl@h}0xgSL;!llo5sj)_LjIs1dabvjbxAtbprt%a7R7c#E46T)DSp8*JWfJ4K<wT=ULB8>|J`_uvrhY3Gi07ip<iik!8ryj6CaG;R^2}Cq7Ism8oAmZSn$ho6sNfaKqS23eM$;%?xkkr1dKcNkx@nlf^tQ{3aL>5EU(rITU!GSi#6e18;`uy7O4<JN{U?n_9ex*_aGw3}@B+;-SZgM2)PpkK(yfiu;SNm1YulDvgIlJPT!?cS3(HV1eFs!9HTaKJE)qe7{B3Bxd<5fXMQ;GwCfXUA3fd@2T0TaN0LqsFO0|*m9I7lAk|2IBRfeTpRKtbfa<7h-F17Ls&EFdnFx$6>c_;1Xi=A51P)y%zfVQ${faB771W|EuCOvU0@U6qgwM6rw&C6n9t?^Ar}rsziM-n&MpMCH?0-+kiGRK<O7tW(aEhEOQls*Nt?-0r_;>iLZCTA&4cq?nM&Ut^v~Z=xb;ndyrmqeY$Dl5?*95m$e)R*&^IJk5w{q%KS>-SqL{zA3tkqocDYwzkPczM!i#x|Sc0?{Kt9!fGL9fsgi+A78cd{he^mOJieX+)vp}?qM)KW4u#ILlqQKb)T>PXwxZ6WXUsbAnn3BWylN$Bs*8e1x=^YGWUnVW3IrlHc`vQY^<pHbWOe4iKUFsr#NNI&+}`Uw&Kr>M(?!sJ%X#kSS>qZG9^bzDD)7DVUj|gy>W8Rt5M1%mxz=4sH>2sNZd4|c6l_8^l%C`Tt#|h9v71HILy4}l6&ouk+P>DCsw-gIR2Q^eVcyfEIlwB2B@-hmH4C7uCqk%=`dU^^7_MbL}6)+k{i*IqV@18IxIboYkyb?!$lU-8l{wklq-yXJZ$s=YFcCAuT=`ua>~iZpVfBbT!0{J?47im<Bu=7ilHq0w!9c>BVDPTsC*Aqrp*_fX^T}&EILvw8k4!2LXnW&r8S2HVnU`rz5R4layX%rN$L8qA67bDlcd*Zv)RXclw{MNBE1n($i?N*ySq=wvhgYC5kg#F6ly#ST@X<&NOQiV3|%DHE@#&sHhLzboT0|k9No=PYoj}Nr;LwE3NElV@k2jK72^nL@O5k0(0cCUd5BfzSuf{;7v-Yl4D=iZdO2#3Ha#+Le_&X*rw{kru7LSiVfHSHyA>XCM%OYBD8nwEYfYnR+wEnmGl~qsC}2j>SlzTm{=f#opyQ#y2rZ<Fbm^Z@jGyb$6rao{!>H`zvX5&a>(NvO)<|V44zn!F>V{oCj|4jxMRQ5+Wim@~d?70XH3sT-QTlRuI1v*XC!f#f^QjuQXQ@gg0WE-!WfkR9;p48)`mye+`h2>p{&c1)m6l~5mWi5WSr!Fend-Hxa+&8*Du+2xR~{C%CZ&RX{Z(a8W1fnXRj`7XWmQ&Fs=g>Ji=uiIRfBS5QB;<Mv9UPH%i7Xlwov+Nyg%B5gLe}gNK$?YELfjK>M2&LN>>$_F}kbts;+39`N2U?a4=(?Spo#|JXz)exeH3_k#Qi8%r%FU-Z&*!UABTC=xNUeRCT3V)#-O{&daM_j{NC`Qm&%A$I&%wrN{KW>XQ5@C7#jWMCEjU8Kr*jNoXh6`r-)#KX>q6*I=X7S}9MkI~kNHD2|l$adEkLv`0%Xo@>+HO_Nz4J$2+@bCSE{=dwPXKIwBa;y3wgb~ZV^KdCvE+$2$&Dg2qz!54aVJ}HMKye6qqzvko+;*>u-shGGf2p|<1MiI4+GuzuJNv}5gnKnh~tzl!(uMM<VF78S1zJAvg*UQNW)jc=rP;ys#bWv;T(Q_`Hr$TPi_I$5NFXqmjJ+QB(<LdSPihZh4a<SciNDn)Q<1T7bMu^KQ8Mb$=?c^?3ZZyx@>?U~}HW8XEfXq{Linhi>y%7Qe%}8}-wl`87pIWxgYHZ9~0?ruejFfdKb#-KLT7?Z#r{06DB}j6Hqs=%W2C`0VrZ}}E?Zc(qk@yH*qfme-gD=Y$V69zHuwZLh_FA+06D1cNwUjZL#*JTL-K)Fdrth(>`*wl3bA1|^49$gvm9d;*9c5{?jnxf)K3TN+d{exS-{~x4p9>PCAd(EFt8a|pU^*>>mOQJZ@gszQ^1I*++r>tDQRV7_0$D0}I*+ULPo?#zlG#{HUZG4};N@K;i$i}pZKt|96^)5z3L13EekE)U>EQH-^hV9J#`~yjVhXc_L~a@;G;cIhKYQy$e<Ea1pV$@PxYZ%x*Aan6XS{=A%Ky(~?XPqf`YU0TM_r8#X6ys*^1WNj|LDy*?RApzb)LY0AP&bzWz0|AT{l59Rpo^|q|FFXMFujN@TZ9&%Cj{u!ArA|vgRl~91cfn@Zf)9`Sk5nsh#t>PY_Xn2M`<{G$_E^d#T%bEuHl7^l#^cd%mq#;-^#BYads)_D*+#tavh@I>okl4=E)3Xj25OI*T!$4>kXq#b_y8<>JlgQ*7Pn%d20aPze_Qlm)k7dw#93O^S6>X3d@LE}1r^l&1IMJa%_$Yg_9!N$PQzJejz-ii?}j$^3T~>?PBdfvdH&&S_d|FE9?fbh*h*Ac&xXc|MUlVxcS8YB9bH9#@HJ>|61jB9uYBR7xhD-r`%my0jC<lwRwVUR!^<mtnqbc%M_nlbt9-t#?+6@th8|(kW8ObS<8<;(6=TFtMdJ_Vh91xpHRWxotAtQOI(kkth;ozRtLt1T3Qv!Y1!8WBqV~ibJa=F*+hRCj4q_DlAbn<-M^fj-1XF5KMHcj1q1u45A84RiQvg`PRBMR!!ioBiHp`N|a`4vQx6g^U00UtP0c?r72c-n$n)*@qB4c<bWW%wZ{sXlPfgI5=G6)5KQE}X}D;l{CUjL1<{0b6ge8?tl3a7y59vQBse*fC)tW7R<<rC8WzuDNgXCzXgmxH7*mHpC`=HE7aL%r$ik8{(|!;sQ|*#!(j$c*B0V0tFOG#&8q$^X1+&s<3lRgjsIH4MV}s~IZXjuwS<A?>rp>1e(O;vnEhpnlj{c)Dxc3_+4u#TaDDZl;i}J~q)ucyexR4`}M0J*u%b2c^qot~<s#Q9pdkG}h6{HH&7Q<s;V2B!K0c945SzzwYEYG5~g}a<}UC`t4c&@H43=FH|tj@z!9anW29{wuC$ipSqvV~P;>;Lib*$mM<Oan3OWmy$@mIHkvL(Ujrj6jBtNLEX9r#&7VJTwnUJ$ydVXPoyB@*o%(pFxb4XbYTYfu_4bWr#y3E0pvKl$A%573d_dK(A!!$sU@ts3cV^omdkfApyfc04O4pPDLV_Kn{~E5<gVr3Khzbgv7`!2}9BuWf&L`5D)+W01yBGn5GN^0-r_=o&Bxn<~k!cDH>@FqQ_^q4V<0<T^}GXfbDC_NQRQ|BLg}r0zP@W&KpuN@j33Sqa7E(C4wvm6mNO5p!b@}UZpezot8>Hx$<R}8ip^DQ@O^VPV)L^g`YnSiU7sPaY;oBZ<KCvPN=e~m9H{i%?{kj_3e_O^u<1}=Mw*r(x=K@>Zi!VItN&-*|L5r7v~SgOtsg-kc}G#WCQ*GW95r861sw=?2{$Hmlg7>4Ktu=ZkGfI-@w>sU3Z_&3&A+4YDXa6=7<Cb1IBHf=pyPw)OOxV6&3ne_I6=}e-=jxN@xRTKNl*5opGQ6pu!Nt^?UZgQ3F9I03T@S3(4Zwxt9yIy!hav;=CTs6#tsI9dn~DpgkO&W=rv%we42Jdy7`<m77sBMI(MeVIb0}tTFoe!WR)FC|Y)bb~bwJnu)@of~iizuDoKq1Oxj>;v#Y9bU7)De9{4}D(J_7c10ZZL{LCfBr7QJI2F|5LcZk5)1ydS;L<KKUKZKM3L@tC+;0CTkruS5(dG>E;Ulf2dm6_xOHz<{Z-u`QXdB`z*Q3dE(B(K%=5LTSgupK~7=eDmqJbc328%P5y~Wt6ctK5|$sRXD(EX%YFNV_+eTj@n26)nSu)Rx)cSZsuI8tvR-<Frjnr^kOvRf7oy3u)h>3c%ti5E|}F_oRQnpSgW{6a03#vax>6f*D_NxFbgu*`K46%nAgNgqheuoe(}2S<L5Xgqp}t~Yld-+S%<cr0@~uc&ve2k_Q8A@Ls3*9OH7`KmKMAk@gue{%7oCYa2D%%*|u%!#7v4VlhaB<n?F{WjW@Tl$4(a#&ZCIK1>IQC+;7s>h$7B`BPj!79H*<Zi3KK#BIIufzwcP8Z28yp9ISqa*O9tiuXw=NLuYyz*R+qm5>A8|dd=U2xW2ZcqvrwB6hjni?M)vk$GvORI~tf_MQK0M-IcRN#nkY=-lNC@TZzvc@+knh^3>#DdU^<~}RuC$Zz4+{JQDCTUzygBqEM@q*J<7Brcy5DG5;lfC*njP)mIb{$Yep3JJuj^~x?;pxWt6TgS+2nt113`<><6PL~!QYaXfQ-EL|GV355|BCCiJr5u~-M#MsGpdro?~8daZB>6&CXh06SP1@)Uppe!Zw#pWQKepqqG;|T44r+d==nd7dpKl1?#{&dTs}?(mpC_c_q}5gQu@n9UXpQRKF0a+a@R*ay%H@d$AL;oeA-zK+KMvQFx<aeWX<px&Fmrpol6ySAj&AF3OaQV2nZ2J73y)h7&KcyDz(W82c?I6+wY&QY7nRw00!ANAcUQnjNX?L;bjeTzlu?yDx7Bf&PJk#_ybGZq$I|Zs|AJ-z~zcriUeuP6tEB+jUXdzSdTa%MWd7@teel}<8!I4+{bFysJ7Vlv^uZ;^)q44<qCK5CZc_<mljuJ$Jav15)<GANQ4txH0ORdA^TJz%2#VP$%y20O7(`gK2n(x_Mf6~8YIU5zaSA#JM%OSw0>xQ>lV;GrnnxxVzX9jrbK6xgb@C1#E8R7b9n>cm&i~>jAL0eDA{mA-gw2cnQjfX3bUF>i~_H@d2*miL`1rR0q6Ac6Oh((t@Mp+AB}EhE_mrA2VL!@{1r<XRyN`_xX{Wh{#Q9{;&}mpHf&|7P9xcN^#s+$_i)9ql`6Pu;8m<br`w3sHXHxh+{mVE_XF&czB^wBVDq_%$WFH!Ipp)<fx#~NJ(_iqsC)w_lYD*V|M6ry0pl~@UJ@@Z=Sc&n&U^I|iYu)N5`K^qnSlK<4pFbse?|G_KnDSP2Jz3qG!5WF8%E9tVy0{>8!XP%CzpSxXSN%{rSw->ESKtua>LzOw|)jrc=lcU4F4Pb557|<?-v!!n=7gIh1N(1N13z`f)qX_AMKEaGA)qu$TTTAq}50C_@b917-nluh!C|T%3t?TiNbMnMa7d_HhONRmB#?HSO-w^?$XL>#Rrx?jGycR+%q_~CldLs)x=w4M_y&lQ9J;Qx-1UsoYA_1uTJ-}7G)zp2~41>$Ynl+$roQS@t>9z^`3%&IWW8oScI@__QrFgdXht$+4?QjPx8THJ45-%$mJ*pSg<s7r1n%To5#@T=I~h*VDYtxr|@;p>TSM8FvYcu#mj}NP>@!qQXea8uh(v`V6VC9T_3V<`wlf=bNhjrNTt;r$2HOwd3MOeXe%UP3^UII?p~^iWPxbnfaVU_fD1g>!ahJ<yS{7dHUbKvb3kD`Q0T;f24iS{cB*cNBf*AqJLSS(rz($y`JO=lot7QVU=5o-P$QD}4lEc0=DF<rckRR2*gvGXH<>W!)gI!1A*9?~93^}02*y~3KICzW2awde9pi}0Z|GVzW6IycGlqCK)O!P?ZHJl`356N8OgzB(`0<x$a=W`VN#tN(EfSq(M2v#@+iq!b>r~)IAIvBZu7K4?XW&U>OEQFAy{+HfV#T1QDb<+8ncEQfAxBtnB>RRmK_2V+=_a>Tnumy7B5Cvu?gtru!_G;BS@h1<1R5DK$Z?5fKy%eAl%2nKy`vNE>&LwtBkU}|_kKu~Q^NIpT9l6?b6&WEaWDie%@?-Y6+)bJ@U7^zoR%3qc2%d3W$}y3V4-u3XY~!nWmzova3+N!V;g6Rr5LgtPqBccWJy1d+1b{(NGRW{i^pbz<3DLManhwM@oCqKy{rsp7+qzzN4Mkg3+rrFS~Pv)CFJhyH;8@CP)hJ>ML#fNRF8@5lghWQl0U_ewZ-!5B)oTlVg)^sX{GgW8jYvm7GeD9I}yU(`VuAA*Jx1}o><xL%QC~HMD)fN;RVbk(oFN}W_KwFRK^9^KT@3RpF?i}G=cT@;beX3-UBV31(PQ>x~%7r)a5)3#@mKs*$d1oBQ;AS3L-jtBjCsBA9yaTYA?>CDrhks+fa;8tpM#Ljp$VHYyWDcQt8uu2_<Tf>Nidy&^PHgB%uOdY*mQ8+YyE4bnxRiw*De{y1!`B8SB!J4%1|;XSAL1=;6kNnpfgH?!iQi+C^<dZRa#1hs@k&`+-ua0xTp)XvzI!pzui}&zH900CC~>pKsLxF*waLWTSJ-3)O0rh|ym{9~n3n#<ESK!J{S>@u+bSKQfa46i;R>&wzBA-j*RHpSGu+7Df@N)appcZqB;cw1&giC?pgiXa~g#TqeiEnKPclTXbV+d1SGO(?eY9k>tXUCiZ<5OW|0OZOw*vEnV(QO}J(rmsXR>0&UUs-jj=b@1<-oJMAP{vvEr3uJT|bwuLLz{S70CN1xFllOSE1`DPo?YOCt?Pg5Me$-Er=amU%3JC-`?j^ie9qdZTsO~bO!635L(-U7ZbtXUCVRcHA^^rgKiH~l<SeC}1s=S0x2iHfX@d{<NUhm73}&QoAhJFtJg&JB-zR3KF~(I9eE@nnFSH6~Od9<tf>O}f_R#qNvc4!Nbe1R}Rgu%KdA83xC)0dEUP<}DO~u2btx=rLE^qgNLCdvDn%2Bjm6P5}AkKwm)~<I(gXr*mB<@CxV)f-LB1D<65L6j|$z({PE%Fx$*`ERI>o{^0S<fsLL;2ld0=`$#R35AD6h_f@8rHV#X#=Z6_JDJtphD$%@)6i%?#O9lt-ucHh+Q0fPzJAe&s<GF0pN7!jC3D<cGp<JJX^KLJ?QX2<`*(n=;r$xna*%^5PY|#yZU9l0^y?)JSV#EIdTQeBZJ&by42LL#JcB0mSTNBm~Z76ShRurY6)H6zw>M$(Lzm)2`Z=GCFcN0XZZO8v5#{5xTzGvXab-Mz#CO^B*pt-KLJ>+`!h?e1Jr0mG52|y~~`n7Arbnj$tBouQ>jVk{Y`z)qYjSq~YG$Eap$c}w7T<thbKzydJ?CPj;Pc#-jFrsnqQfkSP*&Fu;=A6c6?VYrzSriCj0pzmj0scE5YP>$#g8u+I^*ti*cS6v(0eiccP9W+{NZ0SzujN>ZBt)&GvaBS|h@ps5ffyMGOOi|{soqI-B9-d2qHUA%Kn^ubv1JO5q_pnhVD^q|Y|{sLB6lr0w2b!9P#qN7NmLDx@W!YnHmTK+WD$v30RuusczubkytOjqCok^*)5c->@U!qa5E668^HV)jayvfU>w<04d>9`1bb>)3MVp79q=pV%v%5gSCMC#t&UE<W=$kO@mT$OIr3zy#35VSZbjCezwFRR1nC$1oLdgl5Y~ktbPza4EMy(6e@nJl8Tr5f&a{?E4xx&B*8@K@oHa_Y0c7-D3=LdxR+6nm$`y%5uVq_ov{uW^*HPdyLkX0HTQ1QiShZ%aXa<6wX`sDFS9q<lkp>GEJG=e_k77RCZflioaD4Q573YHHS$g^V!V896_(svQrNXzJZh>ij9$JK#^o$1r?XVj{MSB7kAIrdPAs7YTzhy&$qr%>a`ganciWhuPmMoY%v<}=;USZ+epNFsZt8>SF&6T**R8JGG@%8n88x|1KES0WuUBf~vf?x3}u+qh%SOutak!$IP*pRaw2QKIj~E-(LY6D2bkllw77w6AXsaB@>D@Lp~tTJ4Z1My&H=y};PR8GV5PvkGtPLz~Qf-G{tIaKb4XgsJ8Pm#f~FsAmU5>h=@`p6J%C2@#u%VZs#5KnWM5qUdtZvBrn0Xu6MS4QzY4zI-*@)Q92&Blj?*h&;ia!j13O(=1M;KhF#F`$(%qMF$htW^-}R<NG57Ku&>Dexv>-@g;@o)xL`z&yCia34?A^p`zZE!)U5-0OaTqznuZJm5%6IpwfwPOL~a3-@?Ld!(5z>z*r&89x)oCVqK58tv=>tau(DT5A+cG;jw$OPA~jz0Hl5!zV+e6`Y(LCsOXjKY`Q1P2~a)WYs<iFsT^E+^en*kLqL#Ux90P(fH<VWzrV4#@J|y?AXS2peE;+Hr=E$;L;M$cqo%M0{h-V!2vP=PT)0kg@e72M;mV9KpS=UM95fNi1d%NP>($h*!S<Y&1C@P6x(&ob1jxuixO{&7WD_eBuQdYOsq8SRgP$^B183R{Sc05?;wL+8r&h`|WP5u?zWTSRxrAoVdi=WsY?n44RtEwtX<|bbczB%>ya!cvLP$rfFf~wS&RZqfRc?}nOL(a3rfjO2<;d!|%-TYm!vn211{UpcGmTz)k#O&GL}U1FraFltfqc`fK`^Gau99Jha!YGO8bs{B&d_GO@vnI+_jDnl8f$|_%?}^D-+y(J;^i`S$OE?eT<4;YR>YAiAlJ#+(qBA=xyqSy<6YnGPYqjCQy4`ck&~UprjfJNep=&|JWm0KzhmVlf(zw5YWUYrRld%XktS0h0qYR%`1D>>-%Tta1jK%W|LO1^g}jjV?cN{LC^Q^daoUZLCUVRFsD*b!p(nGIZPJr~_l6;zU#hb<x)($49Yw*6V^$6k53}MeEg!jPjI&!OPxkvg*_)yWhEkm3z;)Q_l@PZTlCmMS3#rnYS(JFJ{rWj9K9no$<hxg`dOtS`?t^|5NU<GN0;Zk1pkggWtl>(pjgS34aABHJoz6|AjAf3oh09f3JhOFUG*7Gq{D@=b;!DzE=ZNjEK_0CBf}M1)s`bX3B}*mY6GPXvaD!)d;eOZw!3cJc$F|=h%o?l=SLh}57Gu+C@Qp0x7z!L_SY1HXs3WI{OXWNtKmz2@38~J51UwA{-(zOrShiMJvAAa0%v%PExEg6cP}CU@NkUUH`g^ZwCR0sC%L+Z6R8mT9-j^Vb5LpqiIoA@TCU)3#;9t!dvN$tRv2*B>fBt>=mH?WS19&})#R_u{9gz=X`Mtsr(PT}XsQ)iC464?GLJ?(jdP1&$$S*yoWe%qKPa@wZsBMZn`BMt)lTNm``d#P#bgWKEnyOj~eY;Zcam=V6#!5hWyb)f=7#Xox;_vOmGE0<R`i90Q4nlp`inP;cp#ubefe1o}^_YWorG(Z>2<OliBN8G*e=@(MZ#pl=DPdDzWGjgFQGLaK;Jcs}Ts|TQZmIBc`!w(ztC**`T7)GS6xHSU(0l}JAi_j*K!Mlzi^Uu(=~>bS5}A$lPnJ>U3%l)l-)X{t_cVe|z8?c(JY#&>9;&P#Ll2ZJ?cE&qy$sXmFj5Qm0wW5*?@cE2)`ok~!zA{JUl8gK3AlfuypJqVOo>Vy5A)nH8YF~bwYu31d!9pnuvuvr5QMzREtlOaWqmrJ@`C#JlZ}Eei>nhsyesx7B{8pidNaAQlGtnl^t4(j3vnA=aS}<x{iNaNo`_OJ{}jchDuLKvzxJm2U?tD$*Q^Atp*3XQ{4l_Ynm(YE85GuwTPQJISrhpG$kB~aR2gc2TyiR(jnNqZdpBdK8m5qUpnTpBgg7(k>?Nj&$7LmfY6=l)nS?y7p|cX@(~>=6o6F{fZH|i80XVnJ826YID<T@vtFq7>H7unB-bdSmB)`(S7+m8U3tgQ8lDW27#lv!|c7|zb!aBIyw{CY^r;R4Mc#0ZZz}a6)2#ujaNjhbwvqpoiVVvKwCFMK_C$ny(>YB<PoSH88xKm4HJpvodI8I2M0(Ncn3&_ctpKADl%J^{^S;am+Y*8k8fikO~vrTV8KToJssHyg3vNgUJK|2@%FQyO~(>8ef6NrbM!6n5k_Pw#`B^aZkloSY6f&I|FZVhbVHoO|?RpKTj?m@%mX5irDK?1{OpSz4o$Uk6pk-%n9PlG`b_H~$Lf$QrVn-r@1DGO;;BQ>i}tWzm2Vi=3YIw2xu296u>zVSCC5)l26;MkE~m@?V$j8aEEGh`I04uc9BXpK-d4etb`{+I;Zq;EUF$9-O-@xd3<e`nU5zw<TVhQyxnCP+HZZ1@<H^j~BGDntRnZwI7xOVO3;)FuF+TAl{It!iP@Na0LFF=Rj{ecp8<(G;B*Vnt-9BCpt$2m<T~6PtrXle!G^323Q#FE=?UeK5+-3=$BwaC=)tznBH&m(><o46(e%AkC3SiY*$c?I0svGHp59ARLm;32ln>myLA1zYm<Bq_X>}O6oV2(?&qG+q`p=3^!ekAmF<4vS5+>RfHR=1t3Z9@?cAPJ926K9p&&jXbX|8gD4g>yY;vSA2ofGzNZ)`Z?ZL1HD@ctDaMli6nq0Jl<bmjNoP$bQ4)P+i+Z^_^>Ll0gp{Hx#*nfq`6W?R%p^=Q-mSgYv(reHRs)G^#FramhL)g@-dvW98AaekDacEWH(Jp{+&d^Rm|%&K14nN>28hC6!p}7F6>67fm8F=*x>qQVg*lJq&Evqb(x%oXI^L776xUKwBi4gfl-tz6jO8k!^Ir_^9eRO5G%VBNgXy4g1cw!;-Oo6MM;SEp82kJYpMWj<o#Lb{AJ9<^-UxGP=M&90hr*!;Z<6%@`k@tGH7>VR5n}Ew0L`(JrO@e)>T0_*av-d~J`&k_QqPD(lcQhK3YRGa&UR{=XKHeh7lno@Cos$$%pR>TR?NfHUSn&I(@Y?oBg{9MK~`M6%8J(jU=P;bSdFwYj7vnj!NiZ+)3qu92=Y*@K-NHu3_&5gvh0kvy^B)u0C6CC(h1jM1hKjN0wqp3S;}kjQUvjj1MtX%2-oasFtgH^5`?BCgzf{m@!0K2XnX>klAf0)z;2_#3fgQGax~W*VxZYRU;TMGOdk5b3mBwz)qdo@?0&c6a5b!%;W#Eobg--zQwIy8db=7F!vi9QS6k`%7EMP@Fc<>d092a77>E->RVa#`Luu(vGd?F?25xc7X?W2fFYvoTxbOR~k`4$Cvmk`*GIkULK$8B2o5{!F$zK3FO>BrC2_I{${PN4OFKsqNzw$H~NF?9|KwyPA9VU!gP&BC0sA{J-p@ILaka-dS;~sNT{n&v&2~uwS2-Ik43jPdhb)_lHYkvvy9Of;EpS%4K$N5%A{>VG+W<-$8Du35j*RFMgm-nZYa^qCaz1r}xLwpxG5nWkM5^H80bkpD_tBluY(|aocKK|xiqP?2(Yy-M*0%)Qb<;=iZjRGIWa=fL!R@w}YNDAv|!Gk5?GPOJ~rMJZ5c=d_Yaf|X1Zo3h$;B%iEapcM$&%Usj2<l8tEE0SFBRl{EqJgG~H`ovF7aO8M@Dh^gidV^EvmwOBoNz+}XjPNBpvMu5ppehdYLDX=%c~ZN-`%|CM?2Jo#M(wXJ&R}s7yzfqt)~m|YxqU?kO8;l!Ui&qcs9T@Y6{DLEFH*Bjxc{xHeOjhQfO<@Y;>a)oBC`Q1Q>C|Ns5EaV2k8917B``TH`fy2rQKY3qYd5=?r4CwN=m6(|ilU8qcN7WryFZfzFg8A!TZrdvgGkNVsrX^W-Z|y(K7^<f;JNbcxjNB=`nv(c=~ZvK)Rukm4d^uSaq(R_*HXF2Ow7@h10=vVg0<j^mXDHYdUzY$CrkdlsdSd3fTx0IRxs=kRX<3PXv7KU(AkmEfJ{I4qb`lr+OBYqKg(MFiQyt5aM7KJ=DUZ^v7b3wOM{t<o0;r}FvqHB%x47_=)X&Lh3e7+q>OzKGITpLXtFYq~<1SF?|3MX9AH6DGKkxN1K4%)NoVP(##Do(wzaA|c`F(xo(P9_k3wN9rVCYPlH0UaRsv&%VTIbv(@O^PIPG3VGpY5LOkDWDo!fIqDfxNC~yJ>2pW`*f<E4S)sUd(%8b@oJ8imD_+G@SmGyu9Nu5`0d>#nC_AZ0Hrf&?y)B0=Xm9nagVnRqVi5N?t$T1ISkT9HzL&Mp?!|>~S)0yMUBVWViSeSBG&jP)=7W2wY9Kbu4>lIBXI_#u6M2{~nhisfU)_f_RJKHdg_3uVQQ6(4=|`H=UjBB|6~JZix$KeIzf!zuv{$7i$03oBo3f|d7r{qSmD0X8g}^?$rL=qDTl?TX1IhdYl`#g@Sdp#7I1df%0lE3jq+;-h#v)r}5>@5l|8P{G9m1OlZ9|H+hi}t7Nyhv^Vfp0cZ2>n^g5A?-agh&@f?KQ^Xv7DB)L<aRRf>=>BX(gfR+6!U8YsCf)G<z%d^DF0EXG@V4~`@ng@yB}TqS-=;FQFuU_z=U|MV@Lf|qQB<tn<YCA!8|;EP6LMbpL^R?R*+E|<r8u{g&+%0rYfi@g&j;GdD&_KgW(zM;d|{i`o-M%2R4W3+|PH0K!i71#d{5b+OB06zTL&q~RgQ_D$u`NIrfb#C{rmc;QuYWWrik9KA#(RoN1!{&26gQdG-p;DuVB483Zz1he_yS2qUO%b5=1ch3PQ|M2NL7=b*kb22cC-grsV5F~m-+24h%AX^OxkxHxb6s2AU9hFHe^{i5GE9_)CvCSEZ(^d)_F9d@Q8msLW3A^Pi2b?^qS53}wfE-g(Xe7@$~1$eKKm%;x8Yf%`lkbve@;a8HV<fS0n-I@aMFu<9?`mfwFJwqG3Mr?daIvmuFs^JTp4o#ogqw+Pco*Y$5R0%#)_q#2~-f!D3<q7`W6a$AgB{MPv{^VHC##*$vI2lt#DhozU`Wg;`X%(M672@O3RHtB#HeN<Fx{UI%|42Qqy0x1$N&^-Z4bYkzWh1D(yhqRbn&&7LU};K{aJS^$B`?4I0pC`+C2ttNcWw{b@`u$?szGx|&=G!MJwL$Y{X)di>`bAw23f@RR0M?4+<Btdc@ife$xb!7pVLsa3hzqT$7h<Q$3{824O~Br<Vu?9pSI(lIY`asMxzZpbMHCkbSjjw~bo?;9!|q4D0uX{ym><uL*H+alE5OT~T|=y`vplp<U?i>|n^TToa6ujabj>Zd-xP&(zvIa7|j2s!U54_K@smXwm6A_B6)dsZCW<_4ek!)seAIb~zL%FIGg<Ra1BVY!{OKGq$^OP*|VMI&DE<YuIK2#1Skg154~-w?#un6agk)qjDL{qafJ0kVc=t1G`dykpi{q{QJoL!HGm?pfc)PP`UO`&9QsNVwvNz{Hq_SKdEu5K2Jr;Zv}{ieU^$=3atJq8vbMZ9|ik818UPjtmoey&x>e`&zy1Kklc4{0?oMWSAraVWxV%r|eOa2vEhUqzwXj=vF#1eP7DWxV8KIUP_3Jc3R3lN)gF1`imd+IC!rlC%~<MEiGm5LlIew6yrBsu8J#6=@Mdjg4F^fMea7os%7Q4f#LECgk-3O=a6o5h*VBwK4*TBaD||I5IfN@lw}Q^@BQ`dL`nrRFDDzb!EAgtM?9r(Hl(Eyx|O(|%JCCi!C)0pZ92(c2PHPvIhOb$KDleM?p1?goBrs#lMys+gO5bmFOY#a15?)|xXic%7x*}_86K{Y%H2u*T<5=O^|_Ie{der!^WO|-SbmTz$@nFZ7*nc_Kh{}AkCv;8lvN6O`0B~2IborFtnUKea_*-in~k!bMuqvNSUAS^Ez|(dZ~HbGT7l&CK5&9PeTYwocxv1^?cmtV#O6;(Y_K?9C(SJcpnVa=wI0)~%ZY2G;U)R5lk%sX<%?QGWkL<`Ao{8(8e^v_20m^|&o@yYaDeg)Rg;vV#N9*&(Q~{Kbqw$ba~53}IZrmou54iG9vuJospu0St*E9gAVY!&vDlH?wT8#vXNCfAuh(cRo`MzOX8Ay(@1K)JGGiS>asVhF@zkUmhabaY%5qWh^|lAf7+bQgO8<GQg-)Vx=>10ns!_Z|)(gIHO2F|WGMOFzJg;>rkEy)6s?|v}hxmPaJssTsaN-AQGKwgWIzLZcIa-)R4wt>WZ3?IG1Xr$s&p;&ZJz5W&-U)2`h?}`&qnh3LUA9L_iTg|;WNAB5r|L_P-A)*7_OaoJ`;Yk@_gaZhL#78`u;gKTDU`L`um<zg53MYoyUOlVj!6ImU%(r-INDplk|q>6<ls?Um+4gCgneG3%9e!)!I+h6e)Koj4TYa*DQyL-AXRlDxKSQ>*&{x^hEV)JNEUrYyuw!*RC^QMG_%b9Xamw_MjgkN+&85cvCXFQ1SA${WmD(?`q)t|Qka*x0TRT%A;43sNwn&zVYcI^x<>9?JL=VOZL{0y`oaB{lolSyBshG=X@^Tx@K7R=0fMa-#U<+)CLv8L?kXv!1o9r!`n911gRcy|J=E@dVdmY@eh(QltA}f*k$Wb12kDHJi~neq9vF?QK7BzzaS*vX?G~4{1rsNZ-YG&bSRt+1M@^<}^9GgmGOHgFmkJ2!cfy!22hQWeAaEFAx;{S>)c*C<52b0-OXQP>d6Ip-^|%t4qZM-<v}m6bVB@H0L#+_9FO=rhLGFllc|M$58HI*L6PZQHlfqm;_)Xyn130M`GPnRZwR+rb?{$?cE1xf-N^kuf6O4~8)huyZ1T<6Q;bnv|`X&Fpi-3ystIt;4L)ad#0l%gaFggv<mxBsZ@0B6~gx_{NHh~_%X1Hf6FZEg6yCdRmOJ27JmcN%Ya8{F`Wq_!G+Mw+US8`LgYNfzFS-;1FIl+y?(8!^F7jdto83OIXj(|qYz;4^8I$Ct=N8xMeexxjk>wnTKsJ|44(axVGJ-q;qPhlA}Rh^)D5`MnhzH_0~2C5bs=fx<A=yH4>P<}`W@-)6TU|@w>+QXXH<&!M{Rcs{A-d}x>4AE)&SI5~*yv$1^e_I*PjeLwj`m)}VuNlK$-nB$9V*d7&M`3bef6;VP>O_^Wsr$L%IhFmKI{J0I--BtC$kPbnu>`omLfVK@2xk-eKW`OUD#GOS`qztONRVx#Etqpi^3{5tTXy&)$f&KEL|iz~$cbGrKk!>_7*>`W>7kzRog3h0^8~X1&Nr+ax{taFbowOeHj%RGb)kbZbICceyN`wys`*WYx|ZG5bUfWNXX7qs3G(|OM=a>j`r2bzw*%OG6<K&wmT@TZj#p-C_t;wy;p&>*DBp;Huiox;5FN5xZgJT{404#<7lA7jZnyIRU(C=<AjoM$@7&z}y56f1&po1EI^rsd_)h$pl&`pe-p;THe(okpRH}5KDm{7=7vDwBaG|?b7tj5G7$aX;kRz>xNLrf5HQx-R^|j{S6|Q(1YL@B$Y0t&NGmgzeHC!=(^jnr?g@5s7H!>*HeqYjR<WCV18Zb^5uf0F3s7kLwUX+6Cu61+^WMdx#Wgg=f6el4M6$pu()_m*<ju1y#0jbx&`>2?Sw?*(MpxGqh#xj{WdfDLB^4i>?VJHOJ<1+JQc1k?)EUq92ow{%H=a0EQoz{MFx#6)SiADsPY+2HG7AZFRo4ye9hN*V&NdcV{@~mB^jt_Ri)lE_hMW_sYWNeAzYgE5TYjG(8fYy?UNDQ%7zD*SCw+-ncOYl6@w>zUR6-?LV=F3B$V%4A@b4VFYZvtByx*{kLJS8!^?VZN5$R!aJeo0T7uH6fGq%CT#%e4W_?FiQA;Pla3W2@07v`vDN@hVPBaswsaj>D=&%|>7gl_1KaD^g$wnU>;E53?c)m;X!#Q;r>HDxfTC4>J*SZX7EOtOdx%@`;)hNsADF1sMy&p`~IpDl_&GAUdRn6m?&nJ;CMx@;*_51D;#@)MW+zTTw`U=tcnzSu%NxLQ8Qn7eN9(o$g_o)AYgeXdWdv6uh+WO`ueSk*K@ZRDP4y8LT53Q%nY<c&eP^N_l(jyoQ3G0M{DvqRHc|&{jva{}AMkeh^Y6wz|RBdCrmf@^rN0&)cnuZO4x^VV8-rk8?jpLurDssZ^&4R)Um7z#<j!f$CH%5?BVU;+{_-a?S?00TJJmC=&kvmfAkOd8izGn9e5g-~?S1TAk-gta(`OhXPR{!-Moi={_JNnzCJ~F#JR#8oGkob}x2enc%o&Js3vEyeZ+KN*F9GM@4L7N*!c$PefcKa-Wh0Xcb8ppgv57Ht*S0^NQml?YHd<Im3)_p|0s{F-<9-w@|gTu^Y{=kEW)Z1KDVlJX({-s4vlUtFoD1dlACp>L2S#X3zL>K5P@g8ZG1<M581jO9pX8dgDqv^h~6Qd0XIVOPMo^66;8rP=O$RdQm@6!1>DsO?F>6<WZLg2AA8yDFX3Fyy%FhA#*>30b*F2RB|W)E&=ckR~9U+=7FkYmi|Mc+K$A*h-eiK#CG%&2=@z?G0=<}Zls1)z1*g;yu&PM94_3bkfAL$p?5fkQmH?FmR|*Y@k+TKb8{6)-$BQ@|BQw!Xp_SNsFx)t;RRWGj3L_$2QI?ehY|$W%Eq%Bs})S%p*g8h9-cr&hxaQI9fDXOZ^N^l9r);*?);D6a>ju(MIln5^nu_JN{R!7kjA}EQ5inDF^-8&pxyHNG`CElK3fN13{8qgx8cYxQw`T3STH}#B4z^6#cSkj_58LDzfV^os%CvvWq2YIZBaxOb6%9*vP)l#b5jQ+nr5HEKLyjTKFP;MO@X)Ut*|nv2L(A$DclLx{YN^lwEK%n&ms&D-av|&Sc4nx-6r*Bk~?S$aljXoa<>b_c1%o$p~aO%3TroW?uZ;=7DB+1PQ(=nlI^x5D~9;?7Vg18q}72i=ATqJOS_5lpeh=AqZ98~AtB@z?6Jo6ey`!U;3L_^iRdY`LE!zFc!ly3`xln~VkJThqg3#_qcH#j*I8Qg!}lKTUpL-;UWvG^XxF1n^et9q<$NIo`1E*lm1CH?6Fmq(SXq<nfNfAf&y8d-=cY|T8J~J`P;~d})|iyFNi~kZlL?`x)F5p+eaVqS);1|Bph46CZy1Tt5V^3MXQOC&oOMuaNmLuD_7nJOo8F&dVbJUJ@S*-&r!gf#05sOun|G8OO+6!;uEF^~cqW!fmOURKVw`lVEemz!UH+R4(_{hQ+-7MfTlA+^TUu(kH+ea&A%dXz2Y0C4BVhh{{JX975^Cal?Q(!M#j`U1GZtOx<e_*;+=Q9qiTCZu<G3qI!7*y}cn%s~jQ%~Uuf4-g<jHvlv5;s?mOUEgt#V-gZl)t_0jqkjpnDkI-{0DU$~QcCYsk2hc~tY`Z?t(<^b5lSUDo~G$3mc3oZ<{e_6_$99a-rnbErzgPaB{aef^p>^rSeo_P+0%a3!Ye)f#|gM?yGV=vG&$Feuoj%G-U3VhS^XC{I<mEb?QF-FLfto~8RdU{nNJr~<#7e2PM_lm#xL9)ZyS+k$nXFb~^8T2W7!PJ|P01bLH|3M(*Az1)s1sTdR(Rbr-=+bee6JCE2YRPVMC%6Tw;JQ37r8Y{|AIVv0>amvGAwpgf|r9>;RT9zR>VV$;agKwms4i%p;rUN>bZP8iYCCkI0HiaVn9jPIG+sl0N3FS&3;%;G|o<M7BSoefkqu3x+!jB-q*Eqt&-k@Wa&l<k5IuFfq#71Da;kA)GO@g?M<tZkW+BlpgHr;BdS%kw5In1#Au_z2>Fm|W1QF{SN9NqS-MqjUg6a;z>&LzJUWYZiwXIQtnjuS89j4b`g0L!ZcJ##z8P{e@`DJ;IBxwx5DQ)|88TpQmV4TIy4ckby+;<|rAokGH-fQiDZv)*)EJNKw}^!Pn8DeP|3TFBaMDaPCFnhti@<jJHs#UTtviH-BLYY3YCFS9-(az8S>NIXcM^<)iKm(Wf)8@7?>Ar5^Q`Z_Qp*k&xTSzy$ci<Ihu9|Lg_M7@BvgQY4LZ3Wg9Xr_UU3;~SsHNtAyn#NV>5m?MceyDAq0s5oo$0NUNA}CZE{41V>6kdZ714~)yS_bvNAdu-9OF29+=%y}LM+`pkN=bWh&}}(Z`jAdIhK{`z{}8=Yd?Ju_^X5@YLgsFq;G1<gkg8ub={tX#Iylg*3y96lxeY^o;ba@{7L{_0R4{H6#(|D?-pzNm5HnE?xs;xT*0WT^VA5e7r1BggSG$FIn?mR6=5`4EbS^VP>F-Fj!A(A>?%6!hfeV;2ze?-TaQ3t^BcS-Ks}5jdUt+}27aFLbsol#Uo@?&Lo;)a7H$}dL|J|8c`I=H`9pLGDYmu>JyqbT?9uL9fQjQQ%iy8?CGm(BE766M=f$GKumt8C*I``O`5G$9Gk9gt;;gKahA8n4MmRA+i_9AQt;M4VXGM&)GDN{jx1c`m&W{PmPch&$06kC_)2|Rh_{U_=|OG3daIaB-YMYV$7y=AlwA{wzx2+=xGe!hTGO3PJ-?k;+`hF(_AXk!_MM|>}Y_T;i!deJnFVWK1qq?s;dR)S1H<D_DPJX+3JA;{?bHh3$Htf?G@#HJBHo<ADFh|}g2%F#J6L}sem{noK`&Xl7Fi`yb#C;I3>X7JFewe^*o66J;_<@~J=|KBKAld+L(<|P`<eaQ8G_)KF(T;<NZ=fUm%O`1|bmJAr6$U=}30*al1m<^3^(SBJ^#Yg$;*0<wB>XjKwfBe!alA^F2HQgK(5a?sQ_BuP(4#Dj_wnDnEZ(*>oT$9!>C}*q;cv$ceNBPFY5x#!PEJ2Ze(uMs5q98V6AI4bYgcwE~M*$7rCW61XiEIQ;xi1vHh8j4;!dUD|pDD5DaJcA5hf&>SyvawZ<<SuYRne^57WG728yRhd^s0sbdqrERISKpa7s2NVnbGI)_10-nT$AhpxRsh_xKP?1rPiC?p%)zc&@7Sz3MWLoUldhsy!fQ?J{|PiYU!4<-E<oK5(61T!M&eMFAl@!Jy-7b!o_fW%@EzACEa@uq|so;m~Wsj>g-rW$e>5@IjN<l-1;MEoHxVa7)!~DAjb#G{SY4owkYO8TB3y}SbpM06_}e%ov*Z(m$cX4mx);$9SGR;sw(c<`u3plS;MWl0MN9O#s5NFm-8gpk`lQAVeMfG!36b)1>ST^VYf5x69eMzB#BoPm_eP4A634*JYxmQS-G>%*CgOn4m8U(P{Vp<Xn)|_C)T_ulq)T1Q#nbScKE4b9%ilxcI#S%xa(gfRwvr+usMD2vASJ43_<{RgjdKKrg!j0fzl9M9|l31oXcjG`hc^6Nm8l?S`H(qDQBI90z94p>`x3T>0jd57o1Xv2vGsf-{2P4VNF~n*Vv;|z^V`I)1%vL`{;^=QwvK$a<wkz-{6Nsq~OZBvl@55oW$bm+<RJ&bpSl-$&^Nf_D$EPvV|{vUksuaARk{!=~89YrQHpcBV;-Gv?Vg!^AGe=n6w^1AltP6BtPQ67lYqIklE5Htb#Z|ppzIr@bW9s{@^<*0r_mb;i`0XoPgNGiuk<T2dyJwh?8}pJoKFAOitzjp(Wq+OXN0w@;x3^Qa+f{%T`T?)P7zFa|Ig~1{`T~hK5x>Vk%wV4eJq@MD30a6yrRnCaMoD%b08c5;oZ3g`FyRr}r}AieJOc2#ERyL#~MS*RDz@FaSFMXP~EPszH_|9n-mF39u&~{tA71x6<pGz|1Oa0L&D#;yUdf%e;kKt}?(2td$UNNb9YEMS5UWHcu5zW|%eAQ<Al>gXBI(u)}2lH9C_J7|;Zk{r-R*1OxW3F|zDMzIsF$7#jS6I;7fNpd(6$YenI{yzN+R;Npp<IC&2gmLw8FE1m2Wx$EX#J11%vdL2SlTptsi47#r}=GSPGVhr8{NnVf=B{8|pSw|6Uum9+>J@YU5X41t$b}?y}^1gi@xTA9)MqpNm&sx4^!AyA1oe}@gRS=AN-UUSE2^Jtw0UNQgsRQ)4Krj;Js3I1#FY1#@_S_S(K$TtBpAVXLkXv=oBhpjs2r!MNX1pD#G>X7Mq<TbVA~KZTG%b-4EZ>~S;8CUUmIx%Ww7^B*%B1seRhrft!^&_>feC2FHElzOb$UW;5(&z4-d2<NebgtN4jN`>uWxU$p|O!0#&*F<mW?tT@3Q~h{xCXa3hZpqNKI!O2rDtRvn38Pc<|-4U3h9&`IFin*Aozf4k|;L{Og=T{;3=Ac(rxLB0T#vaxFEWWT)Pc3^@>Wlg{AHYW962HIg3l8x407(M){*qimz{N+j|XC;+l?+#iJ%foe1?suDjA2mscn-8&r%Wl*$)`R2D7w6u=p5H*#0?}^<RsM|QWF%He@x@<PC6_4V{%-Uj|OIukFE2exxvU|hWcu!1w=Eq9Ds=007A^PfKME~GA)l08SosRQg0PsO~B-6nNV4+;@Ahpcdn@TjkSisPqkG9ZGKgO~w{xTM9fkGGS-UN4(W-64_9^?dhH<i#r^IuQzd}LV2{qmYHqlf)Ip9;MO<}|H!PNNn4DX3N4!02Asg|*HFOcn^H!PK`i)S<r;@$jP}r{T{wUMwjB*)=IIjYWd?IFR8aYH@`b&lcpLh+Ee;^;a%GDpl-ah-_1Q(c#ja_$p72s|hL3-dauxXbaC@81_x<E<gEH)l@RY=O#xPiuIgC$d?`Ji5#bIzGTVP;LFv@jcCeiC5$1me6}dNK!?}iP+U=o-57hP#|PCl`fNNS0HHd2K0!59b-{D26pPGB<HQ^xend6oYeJ{zC)ykNjSwxCN6NPzKo<a#_rad)?{8KKds0}p<2z^x;(t}339unxO$s;KD{32Lh~HGw=jWk<stDjTuoZ={(4XDIHGu~u8sN9Hc-i>;*oCc9r={H#M)Wwdt|4v2{a{9dQ}3tT2k;Q|Pt-79Xfym1G}p+{M*<hgtw4Sye;qc#JUJN_T1a8qNjf-(a8kJN1F{L2%mEZp1dokuq@zzTrz#U7-9GKmZ>*zHzt5%$H}o#iQBMTlvwxzxoGmckv-{A8O)w=Rw8Ph}2;lQ(Dtz`@Jd9>{#_fDvUb}87bd^Zj;-qM%XnhbyPY}`-R_%tibC%#+QOnS>H=7B*13$&Zy^4roqsEmfU(t{__T!W)FIV0Kf+92%NdfT{X)(O$6PQhILtC^E9!Em$mT9D3?2qE+`JG8fAcSu~UE!NAVEBg$$*q)&d5?+^!ND)LpqAMnEJ2E^X=U>CaQk8NmTcewF<@lgi2<aR1^n|FY1h|$irRk~%Y7R2rU6zm*x@|4n{^O{gR!ChxrFeIw~d*wY?p?E3mx%3^?KoJ;@Pq^uAnqu^PirrA5z^&_HiSm#C+xNUeKRobAIh#*s`7+r-;q=8B!amq92Nkv9fhhHXZNC4nj{x6D(@OhM3-wu<(SiPyyt#;53Y_fKKMpAzTTRlaVk|crxi732z_%+vy<-S8Q3kc;v>SP}39{jKcYyzL_kT;hj?%=hq`vlAZ;+_}$wV>O<z7B82pc6d*z7o8^Y`l75)F=yaH()k3$9@!S)oizn&2iSZ^H=Pb!LL}x{Cb2)fz)IN~J3?#A*?K@K+F9j*i0KwT*8Yt{N5qEMKQ8Ko<W$^3yX<s8arBh>B_&Fj<%U~?^$P16H3n7Co%yrvbvD?iQx{?99T|swuPd&JodvZujCL}Zdqowh%((6Y`#kP?|bfgu^?fM?>|GA~YUn$bMD?PkcJD+M3p{_+;){)SQh4fwYMCL`KfPmKt{OjwYlwFIq!3;`^kg>_KnAN^b1J6hA$O=w9Y`H#S4E|zkZ6nugj&C}q#B6Cwee>MVQg8RVvk%k7@ghAt*DFXqqpcM+3RM<mP2HKN0Equ8TjqqCPomPZ&hd^Cbl~si<MAJB*~jxpg|mEcXPFENopLq1!yz~HbrOp#f#|Ht*E`w?%!AD18P7H2WAtW%vDLOgDwG#%GNz-!=JQthg*N9&VE{OV_+$>?#%dFkThflLA2xapnAA$_knkOrz}kt-e~C7g=lIF`>F)FH(1jIT`3hioh<vQrw1N}(MZa?e&bef6bjD!c$!wn)CL>4>Cg9e(Nny~m3au&{u@4GqXrk4;RPEhxAk#2xVnytX;NkgU#h%VbB{`mvLz`B~&2Z^8Lv+WBT8kxQCwIXML=VFK%@Zz3IhVUEtq!Yj=14e)_Kiu$X&U8>ou3$Ug|;M9XUA+dhJ$;lI=HMQJ=M*h%(9EI4J(MMCa8nVTw>xMmZB)}q-Ll#A_alGDxbA9IU}@49x1=w%^(ZHwI3bZ{A5BrqD<J$dr*vF0Eiyf4CirV066sbW&wrjK4SF!M%eyi<jNv8H@54)7scl6%Ewz*HPJ;Uz1s$O0#2C)!RU`{#fD7JeYG_=&A_KAL<b!ZD$kRQB7#4~^_laYlt{BgIc&=8z8iY{NX!wr7Ep34j_G8Qvu{SKHH4wkLUV;Uih7vdsTjLA=4*(CfnafSq#WWg^+%fH;$7{62{P8Sc=f=zRx9_9uFs}~n(+Y8O%ke3r6KwP^dx<znUYgoG~Db1&aPW;>;$pp(Bu~PHfNM29XMdRpcxh+>b3-T-4Dq!!!nq?WMZJ3Ya~{RA5i+`vC)S%m(C1eT+vkNnd~5|0+YcBwT{=fwtP&S6C;v^lSCteRdf9y6D7+OMGPm9WLO1D=4dj-AS~$)W9|Nb+^pk}p@0Y3322p)G%c0U)8L}cCU@@0^U9a59q;4b=n4%Hd3K_P8C|BXn_}skKF2F66cXtKx%KYb25J$*oenSa+R5$T0Ge`!lDDX5H#8mpXM#b;Ng8KY6h4vO4-sOc;D~k$BDw*Hsb^sY@p06qB<O7(G%I9*aH<)T_rr9#-y84lvMN_3Ru!_w&RL$ry-aio69HU^B!p?&8=Hg=C}|yC2uR>(SW-CzU{12y(5z(+gqJtOwj!zY>8OWlWyU{Cn|IDAL&ZE>Mxt`4Wx8S*lV<jN%+@@<i6iP*YOK|tpuOiqfsL_}?1#aj=Id^E{3x`x+n99rI5iBSN3;uiXT!5ur=vzK)z`(B$%@Y1p)d%<aDX~2tMi&-_58->6GLng&j`mG^@K?65yy%M>u$fJOkYWd&^OhRZFHhEgq>;aRJSveQ#ah;^XC_z*WrhcpGBZ_2%xJU_*wKiZ9ZBJTo4LloRu(s&x<My7^jgze0i&hw<XBHdj$?Q(r9?5Nut%CWRNc=`KZ81lWtLSos4a_rNc8}&D6H0ajMsfU{tjX@8cFCnhb144@!M=B!;{Li!eVB-cZE47AAgOGYbFpsD09SKX2|Zv#C(+DN*3T7q$4x2Kr^mFru@}Dj<X02b#_tf&_BY1inBL#WW*CDNht3wSo!FB(R6d%zUjS1~!@UP%@R!QqUXvz+21cJbqeKu9?|vMKIe?9SPyVz6l@piLRId0qx(VeBDCx%pHorXT2+#4K`b~GgAX61#5^!*PP|6dl97ljrc%ie^2V3A3Ez;c8qh+`GAHkhaQ$e-s^VnoG=Bbd3DdqB`l<8CFd{;bHX<Ro{1F6nfX%x*k0@v{=P*d@godQ6(oTTLlk?t1}W+a`9I9E*-mPpT|jwsYQ}T8Y-25)CKBV8X-F728#OEuM31Kbb?h=1^kAwi+eGr(#P(zo+tl;=h{_w?Du^Ed?Kc=O@T~A0?u)Z&`@li`R7sv?A_LBVXT5h)@KKVX7^k5sZ9tGNFbA593aRXH#r#|_xex-uHxWYia-61NBN`BUBlOXkKlT7s|4>A<*)HR5+Z=TcwjL%W&bm6?(HJ3$8~~9FVvoqNc-dII2W^}HfB86^?}3yxDn8gXipi7Eyy|M!WujzRnub<bqLjUvspiU+W0x)!J?xUdobc&is96IRN^1+q!056i#<l+~R2>zXEC1CT1UR1^>z}Go2g`0nW9?5@2=Wv9xK7>v+vN0^`lj40)XajQt}fU>6}i})=g*qx7WyP;EN8{?Zmy~Wl;VN<{pOY|>yL-HpyXZi)?$5$;ym<5F9>>6Y#f}|JRp9<%|xx#Elu9L`0Uyy#=Cpc>a)$#F;i&SFII{y7aW_k4%PxIh~5kMP&<~sMhqH_^l@&=yO<%}WbA%qmS}O!qOE%wqhQmVa#J<1dDE1`OI!VPa>S0PgcEAelNG>tZO(GiZ20;nS0#bVFS$}l0*2`=(URbk%M=e2_*6T+m7%>zhaXXE5Rg^+2<fW10MX5BIwAaJHc0f&76nBPuP`m=;!M4l6+q&g!V4lq5S2-wBY8fY#HWl<00wZ2CE(QNSWwuh;lD);>3y398+L5fybGH$Hzj4H3Fn@`FvEJpX99BodjN|7KW*}|d*tTq?U&h!t)1Kaece58es<OgQ`tG6{%LZ%m;T<<@8s*;d+sYwxc-_tvMN6ABIbYgntbZyE%DQ_<?e(8?K$(*Q#(mB(dLO7X`YYm*VBPmScd|ItgDj)0tHQFsLZH>r~{YGtNMlVz?1?Blvhn|hk~(|Mgdr|jb`~+rUMWWCM4j}OfVoH0wx&d;b0sp(>S@{i!=+2NWew3Ve)?4wfSA+Q+Dqjrz3G>^tXF<a`v|R|9gMykdxQBvcG10xo`d16*v1|vis|G-BwrGHD8@vCUR<OKgH$dU+(P0#fdp8as!qQ3w2<1piWe!REj7e)zEljHKamWyBaG{RSC7Q*&u+jO(-#F9f&|6ji*C$XsUstkUB^p7p-+LK#Y)#sEi0iqew;+6QTTk*Jk$T7NH7(up84IHojN4q@qLRcFvt&Bf=_6KE>zWy?woCz~C`(nf0lVxEjniz&ISoQI3al;g(QU^5z|s6BqVaRaLW)+{9|;FaBm(w#hb#nXU&^al8B@9F<;UD}H`mH5!Y8Vc3O*Mv2^{r||Vpmz|!Oq(#L<k;3KSJXCr!P$jp)Vfx937pT%`fhz1aSb?r9bbx?;KAx-kTvmlOe6GsFP(dr?kkBdl>{VHfDiLDgNufjt7UCViWICf(;!qT-OM`o;veZ_NBn5?ZazO+GIg(~Ug^)r_(gOmCObA30at0xSh>VB?A|inVB9bIYp##swiQ5%8XA^9)!2pmfM_uV5M+}AxK#2$FkAOr5+>MWT#A^|3^1v}6D<FCtT4i(Q0K_^eQ>xB=@-FR(x%)ZexhdEs6v%U!#;ZQhFP>Fb_+jES+Dqz44y??5pM()<80Y<LZ#swu!)hG#7NL9|E^~dm&S<-MSe`g+vPm3t`yb&Jj`u1lAOmzF{(PF)1-UI5#>xvd$8^0n&EU_wJ8;dB5fuPPqaGE6a4nW^oO9F9!&<ytU4t{WS-VLj4*Yql<j`j{ta7CzsyF=WLuwZXyXy@q4u`)JL1T5JD-a5D#0r?5t$prFK?1a8`w+R#HDHprOT{2b3`1j57LZPEb!-9Ko;07%x>GybPbx=U0-zqA#{wZi#Z5X<(9KYlM{YEF9#tjVMTrYb>jPcJccc=8a&F5zNa$%!)`LiP5<@)gpk!f?41#z}{M|}pxO|eo&E+TzXul~(7@q`^hd)WCHwl8jB`sq~<{sO#Dy>b#uPrqh91L@=_~Zb;r&;&Ni_$0oD}m02h!Z=Il+sjLrW28}3mp=XX@dBcn{d#|1*){zO7+dBv9iQDFm1V&gGW5^jT@O8T553X+W|1>9a_>J>dU4##2W++;TMHKCnpX_^c#iYW|Xy8OFDhGFJs_3ZiZWARVg-si^Y1OP+nGD%Vqv6H-+llW`-ooPsH|G_S{C`iHfQ>l`l@N0*@vNF->GayPB{T7EnO&rdZka$;#W&ps*{%H!Y0^?rbIev!pap?a!fROsL9~VPRPDrzpFJ9&d7XyBhrw1r+JF_>1vFGgXnz?9B{_LBx>7eE`TpoSYeIJsamnos^F9YWfgMscJR!RgL(CGK+~Dl)=!&vNUxG@(DfG&}BYU6Xg7^vPXbOmk@JY5^D;7Tk(0m4|$?RPA7pp!()YX0Y|{LevfR^u`eudGUzr31^qmbI#2ZR{BMz9s7=!xEUB8N(u9|itJlY;2P%ZLX3s(rH21y#cOM3Mf)rcY&ez|W+!ZC$rC`*(fDWR<3PW2^`g;@Kv`u(vmtaTHaCR8NaYSuf=2r`%oYy*Z0ds@Goy{wj&iiOj<k7`{7inih$%^=isHL5a!deu?qiz|#5q#CYjaebu1;y+0ux=9~DwE!dq;4K2YRmuJ|3qs$o730Qkl#kn^)Or#06Z||0i;h}ldgD5_y*2IH&X)0$knZp<H(kXwV=Q%rfrB_a>a`a1yZ*ZX@^}`g5RC6vLt(B$+CWKxSg{zok9JqlxH-JIS%v0KkRJV(GPq8^t(}f;=(>3maK6y#CJm-t$2IuXiU6mb?MUbc~Kbt$bLDyQP-~1q^W1Q-q{{SKweT4pd;u|5=w?bVpr@#-b0B}yE%hHQy=Hr*Z~z?Co7}&)|2+BgHv(#x&3o*s#e$IA4vRmGCeQhOVFqE(nMm6!J&?9#KB?No3woR8K}kqpcE^}$Az56ve*#NU>5ch57l)v8XrnrzFs}_ZyD1dzjQT(894aB_*n-kQX~-rTNwka{#>ptROG$3XT}}=-+Z2Gk|(2OD+#D6srh#Vg!a6oc2wq3S|*?in%W4#l)C(N>P`lDM03N{k=v-UC3nf7t~3qHqF*T?2S%U9{M-*vnC5I0J0RnaX~79Cpn{*$^|WTIb)dxN(UnC|^l#(I`T>z5bG>V;GDrf`T0aTdaA?ZjygwLfQGmaTvsohe{}%lbZ>auA8|#n4>K`c~tED5V!}AMNGJFCSw)%!-U6jkBCxqzyS*)}oORK%{lRY$m-^pKS28C<VS>%F}C2gy9BQ|H?1ebQ{Gx%)vy5OQTbVSE^A7V`|m;WoEaIXFA$-PZq&wrqn`t*T7CM*wqSRm7}i6lkBwja*dwF3Up<m8MPYLpxk%cWRggSB$>*u1mHmuxKZ>_P-i$PFUm+*CGd$K|=V)&$u|dKbP(VKn^nma*@$<TyG#Lrb$}VdLD$O>T;@qNXvv5SU%NxLnid*S;W!4G1#;4?T^$fY0s`@qpw_T$j6ii5<N$DE|lTh?Y^u4nyn6f%_5Rlz{y*aB+8=DRwBRR^O6{hsQPVkt2T&H*_8Miy$%q=)w5hn*J0WMNY_6mX40wlYaLmzHy9YWni1Q>IVpvzsl0df~CxPkk7xpQMn*c#IsR?j`tXnlqXbj@^L5u+SF9EG6`T2l`-&0^^;fgoT=@DIh@ijr`s^bCFimUWkO`&8da1eb0vc74}49ARYn{t`BZil;sDQ7^_AoqPgM^z5((X%@UT4_9Q?_IotDW8+<5w}EFlG@v<p;3!-k<#%*J&?ne#grHh*TMUzvrHw9jKqML5{0n|#x`_;1QO19^(_G7mg5KZk)$1dY?0gpvaGx%WUtQG_c(?KxNq3Gu^xMbLqzK$_b7=rCn`J$6Bb9i-~4oqTV?C8|4CmMXfk&*4v3VR;lV&+%EU>$rI4@^TGHmoa!-P~XzuLs2-%*F?wd_hWhK%x&)fI=LJf1X<1iLM_@rMe^Nb2qWK2a#YUn!nu!ka)YIi2YV$c#N7$vnZ=NC!rZJ(tMuLonX?FTh8dYrS_Leh1IpQ{NHDO<Zqfz=B`G#QBit7D0|*Mx+y!L_?pbhiR|t~b-QAll&G^yT!TA3{|H1YT&IM=%vIC(5o5XrRQHWWJ$C+o9$<21u)UB#)iD!punTUpWJZAlNvDGfmSnp?Ph?k1Wm0QYo*2d>LTg1gv)Lg#R`V9-KH!@yljfo5RO>MZsH>6BUux25bo^q?N<xyLA8IxS))ehN9W;1JM)mtoVp14&-FG+3slJs2(lamu{%&XmJ9e?+F+6AR5+ir5RA@sytx#v*f7ywBKJX9zw5L5w4(UUA15vsG0exD~5NLn!RESQjZQl&!S;rVdz5`)FV<FP~+`r(N#PJ)pN$VL*3m_r%yuz(atMHEYf;o)4k@PQ|e6Jh)Uzy*+vha*MN2gQS-B4n75FnnMhG(^#cgJA<iL;_`lAw3TS92-6^V}pPNWI^#j6CM~ibYXKOd4M1djpqb_3yOq;2?rCYA~E40RVE}Hm{_0*6BUU{s%X&QKo<`KRB#}}2{Zu%h7@6#kRpiZ0SBa7SedvXWQfm>P;CWThHfeM<m69y23@i@)Fx4?=)?k3<^~KLeZ2vvlf#Gx44OfidWby8-%S}{5MglgV8Wz?;YkT&QDG596$ihN5hV?f1;>JhNCQY@0pxkAE(sEaqd|j)hX-SEAkF5nu&Ag=6rhe|2_nZs01gWe0s?4w(uRRe1hO%EAky$~;NcN{cyvG`BPS_=Bv8#@GK4%%9+VKKHWEW-&^@3<CQS#WOs1So{Bj^Fx`1)P&@-7#Mxlh6Tnhxo#aYI35SR=Eb#x?V6!d5`9t_%msn}2gM1b)0KpT(}#ylq=DNR6|hm8d1q&O^W(D;ZlDg}Uu+;M<7p2`Ig3djkDjR}U$0+E9|^yooK8j*>{F(o7&G*$r^P*RdgNJtV%2dINaMA4DRaX~2BP>&TBbV&~uRz_Abl*K9I=do1$Y)aL7j2#5A@mM${3k45yPBffK1BWDoL6oVADy6h}J}4MyGK65Lq$f-1APmtAmIoI&QV>N*A19Qw7;Cg#K_waVfO*tHly>p-n6V{-$c7>aixWW+2tx+FHx+IltUyFh$~<{iogh3KSzwT*jEz1A*)y>1^u0Gb?BhOfcs7VIc);8)8}6}0myZqUBR#h$3l<AdM-+{8U|c-dNPsPAILZnClw;{6-6Ul)L>V$r_#1Vuq>RUT8UW$wuz(~T20kX1C_|GbY?Kq;px+TnPi3O%E~%4F@}?@ssW_X{^gR4y_Ls|()F5-%ZnaM)dmZA4p1VL`DimZKqA*#)v^-qULSg~rN#sl>Qy5Etu~hh2v_p9)3x>mz$z&+cbGeYE^gMaXLxO}A37O1cTm(`lCeA6IRCy{BKrBQ&AkImO;EpATD3ODaOu`eg!9(OESpw%tBbSJSNiha9naoBdnK&L0ASa<m9}iDQN2QLA=okzL2*@Skz@f<s(L^bgJgC4x9m%0UAnExKp?EA3vQ#*TfI6U#6D$rERtW-54wyhd0Va_H1`EpBaA43QNWhVxcw~sc;ABv696+&x@I0wf<={1x%$o;9GN1*}h7gGF!G;M3OehQ-6A0vOEJS27k3nc$9=N2X2PzN_pa4agQyvQf9|<rnkhtIym;!~ZO=bQlk*d*@ZgP`%dWOvQy88kW+U$w7i<b2R5EIqD_K00Q4NXQrzu~N`W4z3CMibBW8bqA^$Fz)~KtT~vq7HbmT`pLl$z(cn+<4|1nuVNCtY0I}DkNhPs`zQRfc9I%SA5tgvDgt3xZe%EhzP^I1vKr~1{#<5Mf*`$P|@1huuiMQ`vHlVLCt4G-y<T@Dx|{1gz=`IVY`8Nmeq(65sI6%#zl#>(p#`Vg9Q)*w=P9f%ggiib@3P*7f<b(mH9$G=1gqn+C+V`DsG)IcJ1?reP%c1tL3#?TdrnhwVCbNjajR36`RWr_l?=VwWeD2+D~y8pVxM0sK+hqYqU1aJWSm@MBKwGTYisrS;d>r<KeX#J{9Bkb*);jF#Gp>pMTG_!&Tcm%-ek<+H3FES5|htrdQ=uL)5i?>-*>X*}3+Tmyc1O_Re*`YE`Xo@^vepGwYRzsH>UkuI*^&W8LCqCbOZYj(}t<HXmEo=?kBSr3Wb+qG~4NChk4&+SmJ5?qAs++T!6dmt76wOJ+0FtJ*CW*|v=p5Bd64oj=n=TgA<~+T7Qn?%8f;;e9vH@KBMJ^DckNXoaoHT4rZy6j;ydSbwN^J>)~g?Bg@mvGnR!y@g!OYIi)d#O$-m+jer{9T9DpOHbd&rSIP_4=piMZ_N5ttyDa%LOtH0q1l=8Cf;<bkNc~~o40LLtz|}J%(HGwJ=T0>9v;nlRXbD5((?Rtn~Ptrz9H5j#8=}fUeiv^tkBk$mG5V*e%JNs?3sDxwd`iw&BVTMW8L8;4(q{00{T7!djl|o74CMv+Twh2A)j9NdRkZe-m)7Nvomv1H!tL8rrMRcrf6T>v{r7`P3APiAH-@_$!*;FTwE?YCTlBmGxEJq5r0<QskzFTd)3>lgH(%O?=PpV>R+DK)^yuCkuOox-kRF@L$ubL9%mM(^6%1G7YnlEz3*%9x~X@o%rfLMOx;apTiaFB?lfaG<-}Xqi2KU!vwT@n)n9R+ZrRruQMqw9ueOhtduVBwcwBpCt=rkA&n;F6s}lE#UBy{?#SQjxTT|_hhgfI(+9PZFm2FvW<?XN#8Orp<Hmg2eLwy(OHR|2-O1XadEq>~g-*+@!v^DH3)b7P*y!R$rab;emrb{<mWVE*BALi=a*432Lj*p3zteeZ+-!9{4cHQb})#;kz55LCNY|MMddzPAY+S^S|v~26EwantX;yOZFb=Y~T$K1tPR(*|lW-HBOyKBq)A*-hDO%2aZk2~*__3CO{s@1oc*1WG)+0_rR9UA|*s0Hcfs&Xf_%j9CM?7d}e@m0O~m5WL369*)$7gmR&h}e`J@?O{JA!q5~RWBaCQL)tCcF25fy}i8lrl#`V9bQXUyD(YvayMD)%h>nZtGm0e+`V<|Q!U==+C|&{3!PuqFKsAs(o$V(yyJ|F&e+(<4ckD?&}gouSi5a#Y&4r@*>|(6MZT)uY4RSb8JF=<k9SVv)66uiOKs#sYhFWsHFHus#k*_PwU5iTS1!y(t=n7H{vB&x-j(K7BHHHSm974e`BIBF6Vs0I7ESwnb=dFI<V369ygRcV+V&=*@wX5Aw$mU@#zSUSRZQelJ173HQcJCS(K5M<53Q|PRT=FtYqdJ<d2FqUdc0c5?eP`X_C0qm?~SaeeAU7|yR2XN3?-f&vts3ucb|C7Z>eP?^7TLcm9-g_uTE9%dCZz-%$#`bor|V+Tr+HI{B>2UoB7zx_Vl>>EiKbxyWHlpPHfC<cxG7NPP?IXULEEQlNB<St?5lI^{icYncQ3av+dfO-tt)6*=_x@_hFvq=D%0Hd#khD+p?{-Jhk(ga++x><4eW*@p{)f?G%5O&f3bCr^n|~&5Xq-@;xmr>xyUFCak4sU7M<X-D_>u`?lZu+fPihyyj(BA6lK7GB0jx|2Fl^-(zW=?tQWDu1)(iZ;4N=UgW&x&cfx|s~f9zYpxx>w-#~l+O*YF^%Swsyj5+SXqJ6jSG##*(^hRv?J~W~edTd|_1KOvlNHg-EHle$kIf{NH}xzpYpoX3^6X5RZ%5TmT`RuKH<zJiG4f$=m-cIQ4+}LlkIncBmHT>S-Hp77oWCU+uVt#4Hs@X|-`?RhE1Rim-x6BZwav8CJ~gY=UAw+pM$BC1)M7^M%>3D}vCe)zULmXY?b?@XYq`hUWL>T6ROHPx*5bRa-LvhvS=NbvRo(91N)MY&RcouytSSrdT9?<pwCl>0x8L$%<Fo$M+`Z?asU<SD9iLOR?!K0&Ys{65jMrWJdm+}DbGx{ke`9>E8Gk!7?RLAi`nHOB%D<hf);8bEcGp#gr+jRCv|Q9H#VgHMYWA;ow)<1%I%d9cZBMPU_Q;o5c*S~rYP~;ewOewYUG=7|7G8__@@~(l-)|)z=6-jvG!1og@$kxpm+$KRZIAo3R_~j~hiJD~$I7SL>N4YMUN-Kr*6mWwy1H!>>xsL^e{bSezD~UU?y;W!^i1&(S-Dz&xyqeryUM(as)w9cyNhMFw7cSETI17Rugu&t+x}Czu9|0sdyV(I>Y?^&qP5xaxsAKMhnQ_&d|qNE-*B@VExTFQsx6mqSoLi~UPP{!-qH4ZjoO80%h;M+m~E<W!!_Q!J7zpY?z~*y_qCIyv+_*~lX2SP-Bv$Q0!fI8?jlQyNaP2EZXqV=(PT8pu;BqAStuq%AruoR8=0-M$^s{Yu`mxzCOIC-8oHD~5|AaOK@K7gLRC;37Z1-v{c;Ntz|hT-InEOsbd1oZ9`k$MzhEp7l?f-ZY&tkNNI`nE01lSt;mSu4A|jE9$b(1}lHkekzzB#FVPPN+3rGeg5#U6TM#o2p<`QMp0TZAHEEtPJL4^|hf#`wsaj~eVI7t>R84H+9lq@6(WfD0W6br~O6AwlLvH&?04HXS3X+(ekJ%|zm7#9}}4@v<Hu<jztNjj-=CZcOVktj5eL<IyWo|HjZKpULJi9q2LdM+4P&WSCfp=~<3eKe^}Od?H0neaHzgn>**Oqh@mVaN=+SjYou!eE?15)T@jla%39&eeAI<~#c-6wLxdic^u`ka&OxrRQQ8$<TAv_ey;IMt~yCCh9{eB@CJfpbiIbu_1#+Dd_j(iJ+qs_Fev@4;YC}NrE;w09;TyqHbvOkRIh!u?Srbq2#A>^U;7>4Pk-E+z@H%6pSK()Ivf+)Gl3fjYdPM2RYek9F4{>l?hHl8*<W{n?xCqMi86|B1jzW<IM0I3C=HS0i;NS1`Whv$u1p|>uwhs!L744#m2qA@@t+p@AI8N0SnTE#8dbMX=eP&Gw`J3TPzc(d=ML@A_sAwG^J4}2rZhv3}8ESA&VrVSeGy1Q64i(w>S(QKuka(2!vEB$>L*y$D#sb*;t5DMXE>{LLABs&n_ffBqR$9OjHqB+{an^g#s7_6tG+rkf6ZRQ({2^#&W3=5>o&G$xARUEO0o8Mlu{YXo!epSS$}32qSapxWLf3KyZPP;lRmgWR#4gjtUYE34%xjla4uukK`al(1S$r5P2GS7|}FfX}}p785xNhh*E-)hX*m6TSlOf5)w$`!hwSc$pR?hAmQl1q47KzB^(zeB<Z50goLC62PFcruqdghAW0EONdh5BARRaWxOg~ZFqRI*0b)5RDbct*85~IyX*3oCG*O9#MMXuVAcNWPq`cTAqtQ4|>PTsmNKytS1AxbpGyx>g1hAP%P`P6?8IFPp2@6Gf;DP4VNMjRSL{L~FHkCNR5#jmeLcyS5RB+(JfheMkT%?hW^E}RD2@#2$35ln|fB_atvP?)77aSWIDAH6)#{r6tfvbG?UfCW)4X>TN+J+bxUG?mjCbL$mYE?F0>Rw<l*H#r<-C6wtBkySE+peMgVu6GN5(eiac}zH|p@X<^1;j<6E3mkHR78$Q1_}iW3;<CC5ugo*$~jcXilsrKIN{jf)!cvwVj6Ei5rLx3n``{8+ImC)gbEKLG^ij!!C9s$lc+)i35t^pXYiiJ&rl<2u$@C<Vq*Ey&k91~rK-&}6(T-3CM=L}P@zGDg#r?$vm|htluQ9jmCD7#!*UytiWBX<#l76dWIsE%^&!iR*X70PL~i5FgV5fM%(;sAEQNl&`wv5K>vr2(wmiN|)J0tDOx4}3sL5rk+n3w9W_|co%`$w-ePSB7;l1tpn}^A&s*L)pycJpqGuw4q-EO^U+f-8-x6i3|-0xPq{5iQQ4>{}dw|9Nv)o!I(@}(lyp<!OgZ5sC-t?k=~riFUQtBS4mM&&DI%QLKBZ!&T<U+V_s{`AblYsAFk^Qw^b&t~lYu3_puwGWvQZ?86)u^Ia+nU8GSxp(F={GPtbj`6N?AClX3%scPay>hwu+?|*8!^|fpV_m*hnZFgPIjB@q?AF={KtKQhQ=<?V8V?2|0(qRLNmhIh^kPd8$j$?_@F*0K!eR=9XvP>s6c{i=G9x2E0|0&gw7A+{-`+Y&Na@}-hof@dUWH8s<XVNfg&TLcRP>F?X;z9UN0|($d^%~oL}kQgn*ri^9E42s>HRL(Sl6X^)<zqxmoHD^4a_7V+KG5P&5Wk{;c&)S$0$_m^2fvscq9P!AtIt>l!ric`8-W8z|>|g!D_gq&k6Ukjzt^SiZ)J2c&oG|iBKUFUr0fx*1&?8xGfgIvHaLnPam5a!-A=dY&kz9g;=oUnuV}Lf#E>2d?eohDl+_i!!$k~YAhC1Ed296?W;^OoX^49Qp68hf@oygBsOSs0cH7JczVxY25}?X|5bLTK^FgaYo$3<AnISud<hp5R>nwd<9}<{hKh8uKC8ss<bc)i6iCX7CoD4=<i6CL4Yd7eYIC3P&>}*pOmB{A(=LR1*myf$zAF-UDr9W3vskI*2vG93LeyA*L?~x;5@cbuW{5CuXfF%z-9b;Rxl#n;HycU$5dUn35JP+snex)HH~e#iXZ-o>$+D2iMAY3SmK~r6DztkLxo6QTur#5tOPT{WGi5?G{9hOtpeYY93cgo-T7wF|5uU>5rv{haj1G(QG%<pJzaI&yTo}FEDy{zHZj2^*xo?^PZFQS|nrdlrihjAq1R4GaO0Lx`>43r#GKfM5(ONY1QD?sEf=G24(=B`&UixGm+ov?0J4P*l0<Cptc?DURE+|CMWpr0(uaS?T0yphMNUsl7SQ{qT{&Y(!TH^05e&+F=#7|c@hot1SAUtM+$&wf5m+~wmedxPpVQh)O*7QXvB%&t2z{?u5kID{*4O#oM{~Sa;-GC-lUf@Y*Z9pw~n^vGze!PG0R#=#S27w_-ym6iO2mW5C)Y09Dh>*?MrL^NW;123IHde;iF{_6NKx}&OY0Ez}u;W0FoyeIh1>0YaSuGl!0zZ!<mtRUH*RtXc>8eK{+?Jd~bpQ{^`qT+7nnDIUu2DPELIH@lhjHyVeSqqrfBm5SB~Ifa6gpCvP?e?%nD|SKmz$P2#=HV!n?Ni9sZAB4ZJiA0g^@eBc%%l!^W0EiPoLvuaN5Ay^onB243Xpg0s~eAYm6E)z&^Vryo+r>(|BYm5^(T29r~$@H%1zrZMi#<C{dIQSd9{%nu!@IJF~eympyB@71$vQI2UfEh-{mujxKMg0tO$}Tqq^o1*6U2L?fcwrt!FjyH^%8@9cHrZLlb^$_!VQIN<j6g*HJanfq~^q5quV+h|z#1#+w(0p)8mwfj`RcaIGiC906d{B%p&?~yf)!;3xB@@b!*1Be?q24NiqR8#D{3s);5^z^2ws-i|6NH~r`%cTkW^+Yh#$NC}*RU$_oKV^3BmgNE}TM4fA<wHUMqLX#F@!D94PE2vj{FiN6{5&#&1@VL-(-1C*v&u7$h?z;OP6LTft1TjFySzFRV)wr)mg~2v><FrkeCr134ap(b*>i0&GoQ!orom9RzL?LS-A4MvBP2Z7oL;by`OUIR{ND?fIY~$r0EmK20fal8Go4-)2ilz|fFSd}n)~pw)-;~q7(vHNBJ|Zt>+3;=<Ac3!<Mqf_gn}1oqBWcaHFNeI3T!$Fb3wq>e&Gs@^-rA{d^Amc_wj*;odXN)Xs_!i4p<vqxS<EJN~ZJ?eg!+v7{}pLqRM2`R`MYAniWZ=8@G}_>zCpHs~0t+ch-2fK`iVBAcOwS0~IF|DWQ9HC96acLuv9N?g17*IOepypv<C42HF$hP^J;#Kc7ueqi9Sr-TzAnq@#-b(-V^e0*8Q`DE?X7?5#rBVT?978$7!!4WIwa1sV+&crsoTIUoP2q_>;^boK^<<;5uGQe&~cJGUV4$dvxcz*jbF#i5xThlMkoO%PI`HbA4IvYTw-YLQW8Ey~wqV_^&ZQGhY`gX(10V9n76jXJ4StkoU2K3(7A2k;Zr&3O%!*={P=CCZ!Ay^SNGc}AEDDPmXTt%3w4N}&nTsuq1}^UbHqniz?@g$}SINY%}TQ-)dXBs&OHjR4%MOFBW=NIL?mhGn1sJ)I*0INzUtLx|-82{`ZKHd|;8nAjatH!$<;JAZM3T^moJC4KJ+!!^qen9As)0cs?Fr;M{AR!zc3I>ewXpTei_x!^m!FKSqrn-Kr39I@B*yqzZn<w-(LP4)#$Z5dE_kP(thzAhY!rpF&jJPHCI;sD>gOho|FK*31kIq@(7M@*m=P7CvqaBWD4E6AsExC#aBqj;Gj4pQr%{!uNt-hS!d0YEwA!<=Zi#0}rqn*4&ZUterXI;>6Q9<Atzt{S>w_guxE0{!})LWoRb`lkSVlFPy7J`&~{p<b_2ui8)4wZi1I-BV?AZ+Y3vi}F)ZJExzAM*cZS@@+za8Cf~Vk1c9Z3llk)SNQ*LAF{QEQ_vW7$w|pB<Tw3zwK%)mAw})A@tVuR&3Aa+&(jPzbu)YZwrJF7dCUymBK>c#B^Jw^i|~Tc)w7UD7&Ob#a5X)KlN!PRD5egtoRG-=Ka=_4tbJu8KpU<biPwM_gF3ni0J`x6W|y^@D;O!E`TZ+Ig1cQnxTE{2EJG6_tI#l4G&2~&vZW#_04c((w1TvJ{5lgsXZ{THX5!v78)f3DVL4Mw<JQq33bf;6lS&UM_xNC|dHMISyQn_w4$S1%2!$7b@g!X813A(-@=KjfhC86U4s;ZSyp@<+s#Hp7Wl|4_7VGLmX|ci41y4FmufU%B&7+BzT>tP)2*%cz7kQ|v%@p}534vnp6De4rk=I~y5fbiVIV&zwAr>|WkrRx`e>kgrk`o9k%Oc*-6A@pa<D<a3LnPub)ACJ;1LP9Jp=u;eQYhfNRSgxnBh0+94Nk5cV{QbC3iDov$bw0T;pt#^kLgVH%z^fz8gbjy-V4EKu)GMZ|FWP&jY*X{lG<WOnxex=A>Ny8gNu<zB9QE5F(KaDKqxB%80`e#Yin)A5^Oai=i)vGK+=*(EwF-4)f+aAoeki-Y~~ej<}F>3L@L}8sT3|Z1V}krVMJM7hg8ysq`W3l>LrP!eFw6_A;EE`agewi>!oBrN#Hmpa0qt5zk!qg!{mZM_6OZ9%=QOgF6=n+x&3&|B~XwPDKjC8w@{*Z4<@3*$?U`s7n0Nq*g?pP=9zd802b-Z<?=VTiDw|0i(akLLj5wYv0pRUgwNH`+`V?^s3;!;OgCD$>_)2@XAu&jW#798z<RctmwTR0%-UlxkcK=|z%abN$Dyr-a^or$;zKIXEeMb_f0(FhV<EJOtg8ATCUR6;gS8-@sJW4ckhwL?paSB?>^}3BCkq=CST@mo5=a#QkA+nq%yx4d@b<^4)oi%e5rp~LqdNTcOw)Xp3H}IkVbs0eacI}ufbw`UStJnu3imeLCgC5*EeJP*Qf3hkrNS-g*nXgF?h4u<XsuTfD`c>ZP=OSjV+y3oLWURzq3GgC-H)OS%LDhN&;ZRTILy2ku!FG&O1He8Mer+s?|G%u=9R8se#HhGz7yigy^in=gv{-tbKtiQZ8IAV+-8AbshI8*T-Fcn<gnG~5gO%$y2p}~pid>J39a_B7qZTmZ;{U3I`okDqr)-;WmgDrLoYF=U@1KafqG+#Wd*n&T&Ke#Fj4Gh{DK^lc=Hc0?KzJ*vRL+AX}YgL;qSEwO4EV&8G-aBW$S3uF5qPKAiKC{r7-&kZ8Iy9gR#YHi~)$oIye-tS=EuP<MttD8zmDxG%Kk+R3Foi>4HCD^&lKRdsG|siO^r2%m~sodHf`VY}YHzHF5lNs-@MrGMIC+2uxZzGwv1E{8%aU7$i56ZWAtrp64c8?X?hjH_APvc{I0hWZ%P;uW*LXEPodOJtl$Q5RN>na;;TRMjXb^vnw(aE3vQkY=;2NMD#eqdScJ9K)<G|<{~ct=4)6)>yg%I-QBo!w0B~2;xLG~ewNW$fQnM8Lg6QvnV8pJ6f7c<)64rwG^3(T>+VyEcNdV~J^i20^w||{TsMJ50!JNCFW|Nz7G;4ExE8JJFmSv{&gbu3jJXg9-XBGmSM{wd9(lE4i#73vvwtbE3LBtEla+rZ`3PKOc+t!G5AVAVEXtkF`~Ch1XmnT{+I6LQX0l&)t#j@NVla}{gW;FcmD$0RJot$c#_KL4cRM@vT*YBzOqn66bgwG-K=3%=ieXB2s1n#-Yyh2UN)F{Xxo?+rh-RJA&<vD%b~!LMDf8XN^bMw=vy8&c#pIA8JQ1DM>5h%4!)L-UDxYuA9E=8O6p@z!a{=>Arh>zeW1h0?4tN%nBnu!FtoDQ_I_I(|fWj<R`PhP0X7<mBNJtU(FvIfXX_vso7Q+e@M-KU$D$1=`#aAG*flo~N6re(Jc(tgcG^$7HM_YDRb)CFzaYA`YEvFAHS20eOHH6wx@l<?H*;?mzL#J}rs?pf}!V{?W0O<=lDS}Qy9Ct;fz@V&Z5x2vmww4S)gzOR%5`5;{^<47JzUP@Cg|0zYxRrOO^fqzmPLd%JaZ%ywSJ8z^7%<WrRnBi@TFzcMW2E~#UjZ2&wGNW>?r6<zSsh0h_)Q8iN5E5SVVuKnRgLn4gNOH98jUQ4YFuhaP*Z+e?n@1~y(?{-UMEXd977m{ZD<~nqP`Uc;(gWy7&Dn|_K<*7kQD?(FM!}~$3TvNxZpE*Fxtb%c|Jh;B>Us%P0Ii<)#+qL)N8|Kb)r|4!X>8<ZlQ=G1;0SX&1SbTq=1x+J{uW6{!HXO>o@?|@wl{keTpC%Z6E;jAi#}ar=xk(fZyF$`iZWb^ZCIp=D0C=Q51JePa?r}FF=_kh<ap)=;2mJO%EDUp&$=6>R`tl`2)^rFmFwj=f*TfFM^M9ykx;_MG)^%J@3H}Kt%Bq0z-I!FE|TP4|09wHU#7SIn5&2+Wq6e-o|#tFvEc=Z3G;d4%SUvq~%Z)wqFU+K-mJC9W!6to^`@i$s*1C4b@6F9X25NVIk;RHW`}9m>mGis7~;%$P;%EVX0={LF~Cp!eV;DG^X*x9z6Mx1n(-GoQSMYTvPWCYHItxd?DVdSp|lpjA9jzf)1w&-LtHHfScsJ`F8V@gzp1biQFxdnUE;Da6J*o5&zHAzJv<kM6QXZd@*-_sO7)h`dj-NGT${~bB_t_Viyc}DSq3nsX^n${s@*_cmsgXojL*yrVvO{I`GhnVmCE*f7xrFAX-!cx1m+!pP8FC|6YKgFn~O9T!kpqKyeD0L~&|`DNaG&&WkhQb)305JH)|u&MU;Jr$MqFU?{Z{1Z#X;M4q4$uAGg>sY4C=OC?YOsJtMp4xYw?lhUJNa{NtQ!B$?6IDuuTQ!DM9?pOtmj$gbGDfcK0J^$H?c*G;2a22y)b58#QyTI4u!@%1lK6m|mi-(1T%-guuYEFVm`UtFX!&?y@(-$>B4d2^}eqyvwRR8_1BX9z;5t>`M0#otm@NT5XTE5MY7Vu#B&KBC*C1EJ0u6bZ6dzCa^&<Y?6%YykKm=z=`kEMC~gvi`3_}V{cXs|?gDmku`dXS#DA9EL-g)}VyO`Z-?9{V3WLZok~d@O`d5`d=W5OEYx<(J49hrb>^wM~ZWCEazn?cT3;EBTTSSK0PVc<Rstql#Mvb0OEa28XCmQkRz%>nV*GJ&gg<6+duCc3&`y9)__k@CUzWPtma!KQuQ*TE{>^E%O3Ydx40!Ib(`4=V@j(6TR%h=nw#$oHZ`aSp|yZp_!I;AG+-tj{uBaNL?w!69(uc5b1cMh8s_-;1s5|oHnL8O|t6;ZT!U5cAIvEusGoZ($&aV5*3O%SJn7j(uLPYH%Bbf;6O=QcxncIW1;`eSx+Tian1_r&3fE)cHX73?vc5jSDRAVg_0Zg6B<(wLb>T;>%7^{O9L@n)Y*~oze&k@H$$HePAB~*5h_mS4Ya-9wC|A`Wd(6gt<%NqPKeJM<8PBs8g0^h!Y18K1SlP#>la(KC;4}Y<zJEulyoYoPH{w_q;P+<kI><RsIPE<E)X)GB3g~$#0<&2k#iOi_fY%5+LWiucW^v)G(U1fU~aVqS}8VNpd5j_U4fhgz1&{tqD#T3XfIKl6q9QybN&*}H4)fd9!`ML+7&ph3H|4|9gTr>EbE^b@M@>>cfOed6%}s%p}s=oqmX!yi~u?NC3rpC8l|P);1U~trmFx(_QjG6vBE+n>+=ag@}J|Kj%6D#Z@BrIS{GCLuFXSg&S4cE0K;`PFi0=%U+IMq?N9H)gfQ%)K^L9s<JU$Xj=p3JQ24N5`X2@8nX8?hOa}Mri$Z$M*T3$S+J$Ky^!+dIJ8a*#@rIrwbHI_1+75ITTC<0PY^lAnQGLzPt0eKvd1vX74@r(vSb%8n3>@?A9-ZO`RzBrhoX;BmF-{Fv{W!j4$xEmAN?ofTA2a!5g2S0@MTsRo28f7?f6Bos8@cX0MICptv7w8YrLMQYg`XtW(Skae5N*ZrXTQblld10P@$g5dGDs4*CWB;)mgq+2$CpLy(J31b5$v7}LdCp!0~{cHAW(Ej!S;m@#g3*I(Ln1E!T@d~qODwBJ=5){jY_wp(CGRxF~=@-{R&$a^ObryuRZZ4zwRkPQv~cN%ZT9?Q5X6>btPeBcPn)TWIMgk#n@Rfr@yfLz>&0EL~KAjYoC?6G8pC@@6R#I6=u4GQ481Xf4QS%8Qr!1faE5e0XMV7ar|u@^TQ#cJONt-7hAj*m^We!Wm1$W=F;6=kBScSB{VY@g0PbQJngSS07B|58<X(*f2uESy&AD_hnEClu7=yvBG`c+RoY1&t>nzDGz(LndPE4Bl4ic!(LoU_%yJju^`E@@6SOxhiJaB*qB{!ln?{DzA?Pks>-|w7gl&DAdsEYFh_3b#OkjYdynI110}~iBm49{STFlT~!j$4&LFmfWBzK5M*wuHCrd<UpM@bN0#dhrYGJh~OV=fGE_%mvj<&i!pVbC3-_iE*Lx>aTls#cWmP<O`;Guq)zA(q$<qo9uCb5RaNTu>Reki!rRN`^9xqejW|opISQ8OKd;wqL9CE@Bpa#cPo=At-k>8CV>X+PPJV$b3B8Op4uM{r_@Vo7eaA_x$JVHi1rb<^ZQ>*|$@Fol#uhWsOuPB@ATxbe%{u#wCCRC31MZnOFDay=Hd)J2{&Qj3`!n=WQj9l~yAEA>?F?$w~oUTrqPU(xS<Yy1Z39_;>kD*vdMt`sqdL{vm>({Gzrzh&j)>2U3O-PbAO=Zd2-q;I;I~2BI%BF@rlC_KUloC73N}>Hu_#ONsDAIoELKg<WpvT}^F!##Jpd==?J&F{kE19z0b%mC1%M337^Zg>T{FCd&6eQu^HsxF5tf!-PSDV30MxNFY-H6$<PLa?ZSVwj!FtbMn}!fvN{>%(KF0om(G3Mq@y<lh^a<(eL%LZ{49+bTN*%v!yE^A)DJOuWnBV3A%e@QlEek9$wCN_TzfS>HCWncD4DM+c(qkPan;uuqIYvku?Dr(8=`*fXXlKMc(`K3vN}G4?&4rQ41@t2ax4SQ=ntzn#F-hoUCI<oysdj=bJCulfg~wN({!(+B*f&<{qRAWG}Q`oMiT;`p-aQMo|<jx}Zk`IO@@wm5*L9qdpYGRLR=#8L1pgJP1}ZgB0h?J<C4;l@y@)dTnZEhCh6Z3>3iS@RdwYq{E#}GHS%{;0Vng<iRy@--u_=F`U$8_@bD%${XG($jtv?bQK5xcNLTSWMY0eBr5~a>jQU8Qu%CP=!vGc6D3b|-J?=AF6F1TXr%d)R^vay&OR*VN#F#`|Nh+qfMnUEKQ(H{(~HPlSv$x02T#}HbG>*y8h$h^-!ehtlR<;ll!R+oUbag|bX1n5iXf5-&O@Eb48Jcg>)G3<3h%`*vzpOwaSX;Syqt9opS{dRb;oI1n?!V9_(F2rELVqD!WU^ETSVU?8llsnf$ea$Xu2Hh5@tFIuLU@b$pZWL__wu`t06fl=k$)uo1}9{6`udZC`Ib(uIbrsy3nu0o#EZ#g{ir9!(75;Hj<cC60o)u=&AlY!OD2-(&VEOtX@QM{Gzs!0e})~y5IKF*x!)bw^0N~b|5<2n4#I7F*(Yc;JfJGhkzQOM^K1^WXs5I5@ZB($6#>RbUCGJko@$UquAk37P{>KPy$M3@H4+k0!u8aT;Ov%t%DJez<ikNcI2_)e-)0p`|!GwSaSmPyX}<*RTHt10h@me*hhynvB(1B7RwY>8^Qe!SqAG&G`Td|7|TQ$nl?bxA`Fg$zNb%Movj(;t}ZuEJ<687oU_8|;s@|TK*t*aG<JLTE_rqUlAr#DV5W-G+pzo##ca1+JgC-T5H{Z8lKg&hW5<_Y5O%vD7Vw%So@RSBgtR>@lxGE{52x`I)zVD3rIbglIN*UNIQ|+F>`+FZy3BOhlv>X5i0*KSQK-tH?<qF4+v>J8u~~NVsYm;;HbaRnDJQ=G^=N_JVqxa$6hfPFXkxp=&(9m}7Eh;B6bTJHeAj(*(MV!-Y1_^ocKIauFGW6;smfx99l!KNg&n*gNSeHa&%PDsL5kqjzq-oamP!)hFk~*s0Xv|}fBhk>1~kRMz83u5Q}(n;T26<*tJLF3++1xajFV?W$899=vM9&;$=1yVA<;xLbnVNG6pg)8wJ>wfP4`$0j!7-v`-p<Ojc3)(JQ}r^tWwi@>XE=ILWWKiK)+YAR-x$GJx^|6*KNX9<<SNao)B!W(ErAG6eD55*+;F1S2hGe*@@X#*lBG`@o$27cgzx1KDiL^k-dJ5s{snUfl-RBR`Rnc7BY|Q&1s=&kl<WC$u~C>g+ZJ3iQ;=Tjz_lMl>N8?+jl^gLIE?yQ}fN&GTQ?353UggfUSkl=0;L0AIu|Bi3nf}Ae$bfZbY<&A&-sI>@Z0$NER8#%ZNl8*~Zo+f37v;cUjfE=t}A<VyD}6#aaf^k_Yq!U(wzRo{VqA=Y0JBV<!wIYBVaZs8}{mW=b2;loqpWEJ0C~9IO5jm6-pav{ett!DT`-GaKgytK6TyKTne*vG>r}e8YCPTcI<ja$S^aH7OJi`Q0vY?o$zDwL!R~-Gl1>WZdI9l;1V7k+EzWs&j%oz(O@QR3A{~{LWWd+#RZ_7lfKp0i96)4BO)CzB2_^8$s&g2MJNbLGt1tFNFpcU4b+S^x8u<LQ~I{+##U5K1+=84#kSO(ek~^r`R?N<SpL3q?U&v&Pqa6hP;z0QVdbaC=l7}5lA7uxmZ(VD@ARHL+5Q&x^T#L_`b?i&ynm1PQC<maz<WmbfC4-ohWg1$Tw@S1Rnn%_%~{6qHaFf9UwZ6NU8e`>(Iyf+bkSX(z122++u<tD~$|NN=){|fK3{`4zwARl^~DsPCSg#b24eFinjC3p%pa?scaGsoZ|j>!iE6S8Knp`Y7pXvbmXr@6W4eX_2D{OkTo@G+>$6<E;0J@P)rbE*|1EpT!_YXIVo=L1$-lwm1WWCg+LLzH5psEi|zxDuM7B!voqLgu7d6wpI@M(W94}cB5n`BKvdJeBFuc>`$>!%xqB<SK*<9xTIfwDBD?5@EIFPI3-&Oo7AKxZLS^~>-9r8>*@{0aKC%qPh!DQ!vy83)Mypfu7%6_uhFhqfvS9;tVH*$xIY?mkt$b9QTjGeZreaN@wx3#JCCL*ln^w8rHWV_nTV!m`lMhRAG~h5@^u^BuD#EcmqCQFboRMw`5Y#xtlfnOBBL`Oj$|TtM#)kxMfDHRT>f=z#Ae(!Q7~RK4!^c)WAsj`vrLg=`h8+~z;M_heHqy9Gtj^YyyBr^O{jQ!bj+~A!C5Z9kH_OF4IT;FL!{~h^iFI&|Fbj5wGCWcau5I1)GY!P%z$U2-XGO7qXhqOxiVE@;5*PBxTXh>hlV&WN@0#{GLC*F-8@3?P!lKWfwGALuw<4)ZO}~sbyR>cA=@y8Hnss(gf=dSop*dq(+LY74_DNo1)Um|E=STsUOS&o{!E8PsZL7o{%e9eZHqSo+r}Yd58t)fM%Ved4>#L~?zLc$VjKCwzk0NwLsd;L|_0?lw(}b11Kz12*^;vmrS^;YYAfj2fH&*>#p`(bA!zN$wcI9Ebb5bLcgf~N)GrvdyWwz9tmI90sw7xF=@ix!2WY=Cdkynd)WEGSY*DDlUA_e=|e`f4{Hw+dQk^p^_pU*P6Bk@8LXIgNb9%y5U(SCKhW^vqN>&r9iKhYTk{{fkjy|$v-!PPAYOl$ZC5I-^GsO>X+GmC}}zlBSct2=EY1B1om=+U3Pi#>y-=jfZnZ2!T4I(Fbx-SrxWR5)=+1N6i$Gi&k<nPo5@PG!`s;WF|6?9qVb%?_NukD>{zOo#ndkyb+P;#vioz7M!X*L0|+d#HtS_ibdN_GS=T%N97mk|dY)au9@IqM7{6l@9+mi?u1^foOCHFeO`5(x$;}pdL(lDSK_`J{)AQ@>-Rf!2nP>Ih8ac;ZpHtVgSy*RZa87xqpuSO0q<BQzeEHnUv{MzL~dU)Phs=UO+jV3Mlwhy9^w#uV2q@gikqIJt19jWkAn?LS~0P51>H1YdbO&&k8eK*Jom+?LVYPBfCocD3L8ADw+YodsrKnES^R!vWW>6T8Y@&-QP0Di1&jj^tsPyo07F}|BA@CKNL}b9b1)-*atuNGP32=Mu%Z$Jy@@-%=!gmr(n&P>(6cH`IWY6Pl9(bj};VUnf88b18osc{+x}fo}yH9Ar}<a?U~Sq>k~)hKMq?ikX8RavHaio5et%B#Sq!uq0uk#SRh>xF)-5tQN28l<H2(B<xR*v{u}>=L0Sut#(>sXa*}~vwYe)aA^jJzbn^4^2F}JS*Rdx>gdRGcX}+v=fJ|Opzp-0&!;9}U+qHT?5EQ%Y11JOGwQp$&lv>rQefeN3VjtM}n)5@akIV&n@8Zda`$YGWC18l1LIHX`Pv`VE$6F_XYu;@~Mg$%F_1vj#1@~m6ZuiU99eg5KK3%^t0oEMuS^Kcxuvl@+%iur%`yazg7pABxFh2}Hw7i1!aey7_I-lo2p3Q1jBFQlvNjkwq`%;BL&yW_&X6>+)Nm1l#!Y!SL`vDsSIe8T$gxbN&f%gH>)Iknk@!Y<)vX*GEtu)vg;~8!`CW<o`oLZLtx0;RhEY5^N=jF@?=9uW{8{6FWb_UVV8Hy$<0N5la8WsB|WkXZ7-F0arG?rfd{$alxPZiY`+x`DsKvI9M&i{y>&XlXvRjMo)BEL9SfxjNLX}C+{EoLWK4}u%Y=VJv@A*-m&4>~0+b2GI<O(<$bM6LFMQc)*MC@w$K`;Rqno=kR|=;yNFo%CA(lX{oSB->OEx(`Rx!l@R(2qU^AWt~nhBA7~XLqi(<cvUj24jKb0q=lFJY0rVMEWnA6ZYMZqle`e_?HqYil97MNrczMjU^UR8w4p;uhLFW}`O^rjIOoy5k$oj~qdA#sHgGj92(=3`o%5UfmzFt+$QB+r&hK56qrE~k|2JMTVy2_Y(f0vf4TwF3#Za|-oYwyUK9h_aRMs{yd2yOn6;KadbXggz2_)`zMfDZPp$DGc&kYN;DXoQr#)6D(Z|JhOeT=pCQurA{Yx;qE(KPRBg8=g5($0x8Z^sV_;O;0py%hHMyH0%*7nMJ6zqr!iC=WL~Vldh~`t*>t@MLQDb0Gw~xcJg^bi!XuDoT{KeuXXTR}%@4QKg0UkYHwU9zQ1nS}E?+2?)Ja@9v)fF=*aJek{c8j5IQ;actVhxO>S~r^kEH3|VDHNpYyKf5#c_LjK#qxizsu1lZ+E26p&u^+Cmfl~ZpgjC{5{Jqmv|kVADMR56Nq7IG%hcwM-;qMYeU46>?ll{awW*U6G#*dy8`pS-S@6&&&78=LtD1ifZDTa!7j4mA8G_2QEbjL%`fnOw@5*;7~skw^rV0^Xh9S$=(cpOv95V0bRHrT9~XPNr2=&k+j!wi<YGuV!XP;@S-*=65ZZ3%YXx4WU$%@<KBzCn^u9Zz57o%Mg=2D#m{-Vfs~pNr9(;IY5ad)@;6QeYlmGVX<2%=I3(0nndVwC7K1kA6W~G?}2B;iEIR@<rgd*37~epUjQC&^+e@-1-by)KkT;6pS(0+(hi9r2wRvWZ(H)UA+piWmWdg=KPQ%Ntl;!wek_x<g^jM~D`y9sYLphD_4CGDf-dobb88yJ)hlN~Q8hVTobbm)2GQZqBH}#R?(yS$IeaPBx!X<Z&usHvWE=#~r#22(+fDnvOD3#7?PVU2N?6az7;!DGz`Qb4xeg%?MddtkD(DuQ&-j2-gytLQV@U;)At|6M3?*tH^sJ81GC3`45W!)Pd?sZ2$?kv}-#a0j2<SjC=qV`8)M$e|UU?&UHtff85Q)qvD?))fT^vOAX?elCPEoABP_Dsv#4}`{Nfr9o`&XW-3_oOQ%W%1Bg67;9S$F>(;3drgCtQARyu6gmYZt3>v;s~-*42D0p@?aY><yMm2=^@Lm&H6WJ*qE4jATY9=qw=1F+=hKf7U5-<GID?9~RWvY1~PBZVc^)$8y4hEvN}Bd|mnwUd23+`gFzGRsnpEwMKQEl*Umbd@L&JUTk{Q^;l{&&%UEn4Ln$rlBpuL8dX(FWqvuwaVI6c>T%!8f!9cEGPB@f;liEq>oZ3ShHx0OVs@h3CZ+4_YT{PZTT7m_%iGN$PsX}i;U@ob?SM-9S)F5(8zqCT*#}diySQpC<Wd^T#sbQ*D_5`_jsdw2w<{cfvDTuD>BB%X7LeX0^&R`&HOl0n<4nu8q(AUx$)amc9<lQbzGtRt){U?Kj3q_dExSgT8`#f}fLix^=gbMz?o2c+EqksIYNZ&^+0D2uHji^{=(taFP~<zMnvG=6?cGkW*~c0>Ai`d>V#|33whDMt9Yh-_#AyQ5o6iH@*+#$qMK5nfl^XoFV;ATHIo}`}u&BDqiC<{6=$Vvrj|Fv|!B<Zz!u3W4;3sW=OZ1L>gYQ9xGlo+inI8z3Nq1!+t;lLDLpWC!swe-*J}Anf#`UCm4sN5HuX&JqcX-;p;JhM~mO`97bb!gMYVvmYJ(&DIk1#`#STH8<g<^wnnW@+C<W=s%IcCiPX{wE-vW|x8LhfT4OvQr1IDN=6`7Z)DMc~pKZQ=gNi{V!fX=<YrJy1T8{CCs&?7QH&f922Fm~K-^A4@Ptg=^JqLkP6imSvBNMKUMDB%hy{R-@Rx?q&!?W)NDNH3t!zlc@!ZBsCcyhlsWmcB<?Jhj%eU-cI>fwhNu-1z#OFQXy&r#jlkdBx!jIJJ#j_#~J(omdL{CWWkoKii+6W?bdqy5*2j9nSoMpvA5pYd8u-DqreY!>AALTT8kAMg{{-Vd^#*LMckLSlv^7riJBBVu#>8Y(#a<*D4?r78v*JsS#7~-kU;)jzUGdTTeZicnVi*Lo!{SI2`haBtzZ_=o<LTy14{GTPTy%xd5d&5lMl@b5(9q)-|Aq$$9%E83FR*_QFFu263`B;d9u)G!Q_{hQNoE86eL+x%;4KYS8c5ZI-CaqdJ)$u`Y)Jt2v&KfRy1`|R(ACwjk$b9J9xQTF^S<aWjLH7Gef%Ej=n^>nY@o$o@e|ow$R|VqH>Ck%A;jY$@??6NYOe^di~`sf{|8bXpNFL;4io+TWQTAqw7r)M_WR9Y_xMYy;PhA6@cKB6bP2I4mUplq>P2~>sbDD<Z4J0oBnQJB?(BFGs92X%Sks5>f9PNTZPb`<<R)7ZSENFku231{l!!~tmRS|oEYXEdGFfyWA+G-1SG2rPCXq#PD9X%>`mQAwF|KLlna7hp`kSI#0VP)P{GCsQmB0DB!XlAz-12_Bt17^Iut{YnvwvYJNp)x<y}_MX|SA^f*oYmgCTTy{_Z~u47xpN5aPc+KqbIx*TKcPX|4o;lMZ|&vilyvBCfN)a*Y^(7uktc29Mjh$9HN!9AfX_J#A8F&_PN(tb-S(yiAEu*+{@kHoei0kgZ1x=s~F+M}&es#Yvi=v0sdF%I!c6&SpHPX`9sr#$iIjVhZtIoHAGb-beEwT@G>bqVOqx+tE%U)klz6{~)k7d~v@3jtM2~H%;dyqQau4tuxIA-j<LR<bt@f-wSmaYG_l<>Wj$J-+^7<s_znG`)kvikoppcWKd<#(3m7sOtz-#u>bl2r321qNOo^iQDOE>++!3L+gg_8+3mJ^|CH2D_Hk(bmJ{%fka~*O6761)Q0j>zluTi7lE+a1HnRF;0GofZ90tJ8OWZ2ae11PaD|BJ*FwKN}CQcIC-6?xwlU4b42HlE0I>_<z%ae$n4@})7HNlA7<P`RI-SjpYCQ!51N1}gIQbXEkkzFLAF0O0yh~D9tp!gNBS7ZG#7XCjUSo_p^<?L54R|=8v0}j69uc46-KU121%U!fX{aRen=V8hK@5g+n8Qrk*R4P+1ze1Bh{6MYazHCXzR=Wq`WZRp6jq)4gnrK{Wzx9sz#GQh{7st$R6`vZ70|IsGR?dPM-Gf2HW_7fy$={r6@uAmoDkdd1`{NCcV#4^V+U`D^f<zu7_H$>sfufJ49YtY^-L3|1L}m2PP@x4;Q){Wis{`-Nwk_|-P6X?IS$&iXlQ&&+9VkrHpOE_3zGd85@c4mR(;LPy<|PO0nK1P}=-2PM|09DH*V9%7pTRkdcNw`8NIwiQeshy!<itk_B0~4)%`?_yFn*i$f93l~@f?SH{m4omGV^}?8#h8%KQh|FS8ibJ+ErV<CP6}L@pT`H;qTrk<@8OQ=2KVMW<*0VzE=&9^A_;FNWr^DAxp5|+LFk&A}&cfP5%XiBIP5W$^lG0sx<YYYx}VI_KQ%!nM8wUX8}MNM&@_ZKd3AKB#kMNRsbm3>?{>AW8D9f2v?PGou2|>`&Pe)90C=B)_&Z0LeQi>ZxzP%nhs2-*nXP_X;}w@HBkpM_knCo_+O8LYeWQ(h4^62d;7d9MR)<sVJPWc{|3)jzM8(H|1$6wVJ(Gg;Ic(Hl;Uy((1)H62==+3UO7fWQbtpI<+$QH*r#59*1+4$vgpAP|4r3HoYOARMU}3*1|&Bm4sa2e8UJw%h>8v<enS=iACqJ@$n!|ukSu?+x|`De!whsTar-cW^@#(}uNJorrM;YCOGAxL8(@}|16TzbUZgp|zIsawG^F{JEauFPAr<q5GOd1ieEG9UA@rH*RqbTn^Ln*sBIX%?8RY|G)abM-fQBxX$5%@##De|+LLz^lRsba@bAip%U42apTs+n7;}hoCLZmK>hy8|wb&fVX5n@;V)C}065It1VvwBj`Vvg>@=<^=$soe#OKs8naf?*nHyn+Y^rt#{e;k~lPcc9_RW^76IslZBBF9wh30!Z`JLv&I*geO|FqQU<AM1F5%%d(3#x?)Z2{aw%;GUwWY1=E(D(U%<BAEj^1>!+^;8aEoAY{CWh`x03*#e`-^9YT>f{ImdoNovX0iUhdKPfmGlPHPDhZZUPXqS|!a%aNfM;AS1)9)FS_iPCpK5(g;N>w)H7u<48Sse6Y*obzQ$3oxe&|4S9rc<<8V3GyJMf3PQI3qb>$XRX3u57{0M=l0roSl3PrXZs>Cggun*GQP#kzVjA=eb)wi0hxZA{s6zIKbApl5u_H@7Ix!v*O>ruq4)M#dgAfQjD4CKwN=tYvb6t{u9lO%x+ktBZ-*onXiL|Xm9r}{DbqbZr!VhbX_#<3Z<Y=R1<+O>J2lijtkSy9c1|_wVygiq10I#gCEZn)Q#Dzps$|k}4Z9U(*>|iytduO_1400C&4y=E`q^xKIn6HU<lbRrw>~5&i15h&JL$-yknuD*)7zK62$elIr7I>2PLdskOWo>z75gQT^Kp7VUXMx{EBpCuT~}0A>cy6+Dyj^#wufsVy3LDR@jz}SAKsVpe^cKvAX%2L^U8f@Bl$ZYUYFO*Flfy!gZIjFG_w%Q`Z*Is<dBNWE>9*9wL=I7UrD1K6bLMy?*nZ<{1eXJ^MPmOSlMXwlYbL2dggeVj6pZwtfrC-7})&9J?~a=7q+!Bi=47bndd!S<$R~)I_R>CQZoUF_s24`pwWb7pf6yA;Tk-1rmN#<9+g>V&qe(I=ixM3vGqkx1M@<=4rl`C|7zDjK%tE+8PEnqT8Adpka%7}Yy``B_R3ovn}+!sY^<`8rYn{OsDtC%Gtk78vNL;xt_OyAVEP1@10^h~LwI20Z80ew-h@!2&@oKEW<(p-XL?Sz$FwL5+_AdVvJUC#4|okioYy3#mB<F6ES@FaXF6Df$lb?cpIdUxoL|AIS^8KY!a@w0QjM#pxj5J>0L|FLYgf#0*D$4F@*$`9B<6uDP9qR%Ul63E*W=GH<U6S~5=jt<Lac|3Wr$H&vbiNJUDkJ6;x|9KlIe-BuovSii7G|#kjN2zm&m0?<d~1YiQ!Ko;lUyBUH$*=g1<%ZIL)z7|IWkQ;%O(%Hr`A6Ps@dEI)R2^DW6i`0n>@!Z2My+CzONjBkOhOEJLKkp`@pve5&AH56Y!lp&h!ke#}(a6`~{Pa#_I5%08GY;NdVc>71vCBF0MDWz-OMZQe}0u-!@+oSHxGYEpkAEomZ(K4eW~RLta2SW)qvd&|Yn-$apyFB0S$iJD2yGn}KTW<t0~WS?zaiJPvvGvc58*lY+$gj+?pP!X%m<<RG{&1*6uCYHYa*9${)_P^!hh|+o5%D^Qo@#5?}xM6c@@yW;441P~9$kh#I7pX#}H}hM>W(t~0R)^nnUf@DEiJ(S+gf3FTckM8W&CtmTHVo<igMi~F!)k3=1owen#;!$w=Cxz#R%XnW{KG=l^XvqcA38upSe|TW70olkl3Z!hB9C--T=Z|f-wNkEoIx{OMAHw1pf_8`cP-9c>AZV0)IdoR+pi%ml(ZH%GYcE3Vv%?Y48sCl<O}F=@BSGQR<(mmr*O3FP6!c{|2DGVkU&N>s<ay|+BC$hLYo0GwPZ}XF1lfKjh=<K>EgeGLhR;@3wLc#q_>8-krJ9IDHpbhzUf7|;_-<EUHbNQ*>=Rf-~yx?EpOmm6v#52(q&so%$~?q4KxmD+6|}oR^irL!$JZ6)iNAz9!xx`XR7BL+cAd$D#hy?QLLK!W<~8jhLC#;(F22Vw+_#Z`*~3r($1;22_pysQL=1Kr7>lqOC<(rr&>M<aH{G>xmmpACjqmIu0zjl-Z=PI)4$W{jFcb`T;QcJ$f&2}e+LXNErHeVsWul(B5_vb>oK^A(utGeY1b%i+0W??+7VE0b`<GepRt;^a?>^CJ?UQfciHDcx{Zd1>96uKz+c4LR>2u5T0Sju)Fa=J8Bv0y#9H60Eu#OXV!7_vrM9!7KTp_V+n3T>*+UDtPtKh8MD{7h`j2MFf)@f*Mdg02C;nQ@*W@c}T?%Sf4hDSwjsdW`4BgG!QzxAT##J6yWdMOL1uO>YyS}=qx59`qvSO5x(WG<v0|Zp-Xt1S|(HJ=%X`yKLYJA>@K_05jo`pan0y2182x0*S;GEhyM*^W2vj#YegzZ{)FvQQy3YkFIL1JJ6mQ|SzRaH}|3{TM(d(i;rrH26+A>Tm?oI|92D+omtFvk)7s7PQIf?!b7o&FAcF;Fnl^G~F^ZhmPSR$9k$IQS4raFSWj^A>iilz2n^&kBt0O<``OHpw6?X872`4j}sgZEb(#reUp|{@1M37TIM~sZy&O4w7n6VEOk#vcGBhr*5y%k#(`Ee5kCQu1)6>zxcm8YkVp-$9X;3^op`gO}h_JHvx^7`g#O6A``+22@g@&0kaY3)@x3eZ(+KzQh%q=AE-46)Q25+8?v^x`v;eG1}aQ|-IB4J13B9na9k!$XAZ<K%z2&>X#e#Mhq-m0R@PiDZh~?(I#&N|=mR!xrF|KH{NUbQDeVD`Bt0Q1p=>*0Oy{vc3|MM4;E}%!p5(-S%;p_)q335;ZS2=Ee<A4Fm%-MukB=JE_mVc^;HIJQBRVAMuU4>HWM%hxYDkVoK>dVBGppPa3vHT0o$|#`(5}rG1{^}#hyhgTgs&ssK;s-Fiw!YUvH|b|Iw%??(Es<+19=xYWF`JCK(Bj0X8eEwNA!w7+DLsiR{@8+UlrQ!#|G5VS1bJ)qJF(->bpa(?aMUjfD>-~hjN)We~zKnj4DNk$IV|>u>Wwt*sp*tJ?uddUQa8;z+`3|1~{D7$cp4gvI<vN#Ybj`RlTO&9xU`fvW<WSBUj|$uFh>4%dD3hudhoPIGPGu3xzFNi4Q>1v;YKDCwWAq2%O=XI%cKEMKM+Lt_BmB_G|PzcYy}HEP>G?`IFCp?7OOj6X1*bwdCCf4s)-*6Slw1O|Bn9f)ij>4Q)+I!YmyL;A~)rAiXg)>da!rF$0)?`#HJ3e)^hyl*!aD-w2Lcwt=h;M==Hana_g;-Iq6ml%Lf|&2YN$gBBtJgeSmk1sD;05lo%RG1F&6rb+bDzcRAcXoXAtY~tPC>nu|O;oe$l3k@L6!NV*uxXyN<fW9ULf=YhaO7W9fc=c1_O*7HmCrPqq@ev5j;lPp1x%q3t?UL<|Ij8v=Pi+AE^Ja>GbyS7FoBb?{%y12GUiXHE2LOWQ--t>9WQ07q@0U|yV@Cg~5d4vF+>c*@rT=I(Bg0ZvXrcJbOZ@=a$>|?aJ~5l`oSt*<X-CVWp!F9)7GY_S{maIg07a2<j+ElbUqr^PDRGjRF7>}WV1@s(_9&gh_abl{iAC{uN~JEq47a0H`~we>S2(fJs8SNG;EG(5`Y-n99&_>Avz(y=+W)KZKiYrGb~zmkYp`cH^qtPb3`zGI6+uT?$u|9fbS%RTUiyR*L;9}|VEgAKEqB+-jS)_TPJguFLVYIxzecA8&ZNs&PEbywf0Vh}l)mk!$#>?*RiaAsIW!}iWVTr-1DZAnalFRp7>vhz$@RG7LyN8WC`w>%cf9Zq_R!4>aDA@B?o)!*3p-YXNoo}@slLpq<z$ai<tx2}42qa8_9ZfqKFT<yi(IIelyoNlz7b0TevXeeW2IsDL~T8`1s$uP>4*}Nw!^XE3&VO77-I>TfHM+tXAvsOZ42vy#BeM%h~Lr!n!HQ~QNR!if%I&|7?O8bJK`KoqoRoxrKlch=tM!v?6!ra$943oj{_(|Opr-`^sF?JA`m)2pffW)e-b$@0t*laLF<}+S-*pt^ockEglZN0EIEU?Auoml;Ma?tnW5XgIsZtB1Xg0AC!S<D@i_ZuuY)Z;k$r@gc=uU%&;>N2unv^HIArh*A3<t3Qwr!p;pWdpJu;Rr`h$9ty*u}myST1{D{M-vYVmdTvmfuvo4f9YzJNcqI?<U-8$_^mXA4H6j1w6R?eFoH%=xv%Da`MHikUPz$0pxdO_8AZ%;EoBFfN3s)j6seI6dgl=DmC_v_l_U49{=*9y>8uW+=+LeET?lF+0K*wVw96HCUk3M%Qp((xL56pjEnDmE<q|!<NPrfYNAgX!noMQaE?n!CnMUN#xG4VBLr{5MRelyeTFsvwlV$y$mPF0@Tl9W9V8FmaTsfE8dI6DV1~rKdU>5p8$1Ljg%|*@Q4{{EGjoH7GzO7#jP;^5-X~b$qz1aKkVU>e3aasSDAELiDK&4Gx=@yq5h^9Df)Ga{F@T_>*qCa&Tz|(5{>}dW8Bno<S98*K3=ZMF0pB1$KYrX$o@bw1~9`#bQ3nPT|!WD0qb8ACXg`t($s5WmVA}RhmyisDf0i6s1*a^ZM(y*$6SGBd6Lpk?Zp#zhmOpePZNX=S$zkZ^~Sw-*eH4MBKW1$Z#Yb}@JibX2%YM)9inTpzu{9*fUKkl0v$g6M<nauQ0#ELtPCw}R`zjDvKuVl>QezpP=Fm{wE4+|v2kgN(I0cT15MsZo7l=41=AkFfKjBeH0nGnY&@E1gJ)Rmo>Klx3lep)tRS%w?p6{c*=7|S`*RLCe(ifh2|Sa!fsO5Xo77rV1lYeIzBH3m^DA|VR|Adz!Wp2sKrf*;UGnBpv&mH(-q(H|lP084QZ#X=oDr6>5%UM80w`l;g`nq~xr_3v5);Rh{EyT6kDaqQr8=NA<6|&-`+0BNqB&e+MNkd9CzO@~>I^s{&%bV=7nRUJ_#CdZsif+9t0ZCpx*LQ^;)Y2s{{$O2wlXCu9}{f&IX+q;)Da1U#F~$x><b{#jTD(Jiv+u;c-){XjC`iL_#kRu>8G+o*n0R=QE1724*ieSe>AU}Zp|Yb{W|9iT#J;uzD>G~Y-nXCCm$Gww&yyJW}9@Z(lV?SC*^J4Po$EbZxK;^h}0h?G?O<NZ50ALmA!yPg{<h)IIPi{t2#VpVlbnGCzVV+9NCK3L=0RpbY#jEVM#@r55=JU2k#)KEDO@J`8#cl59@dM3{W*!k*(b{*4MsO{2(;T-yu#wD6smIUSZM%T2>KTOgcCY5xzkya$F$2a+0G1_;JS<8d7-<c+Duy+aQbd2vZz6*Ek~@;bEkt3u;(aOWU}s1~Cj*4baL4*wE^iCMdMV7lH#E@vLhm)`VG@c+<&MKTN1H78<0UEVw(!7uhnYgI$p8;kYa-ZsDP2*~_+NYvc!tH!ug}{fOrsv!4tC1f&<+U8%wGH)#xr_xpzysKi3O%X<OV6QOa!UO3o^68?g%Dlv#TIO2NRe}W=AE7se#4jENzjA5avu>`ctUq!B?$rl$0{|1nQfT;xv=_C*T{qgV_^aEC#D{B+K#c-QW)4;YPJ}1?Aj}$|WO(#3@Q}7MMt?i<RW4Vq+&DJFqqww3TsNtX_#|V`ytkydZ-xS@8l$1XLin1^xiR)$)624Rhgb(n!T7Zu^hs%nnfo*^SZN33o-{8c^B+YdUQ5#CS=r|i?RO!Z8v$}on)Y1x&HAKN{(*`YzU0q>m(`V~VGU<}{w-4O3yznG&zK_w35V`&1#SzF{Ox^5{CiC$ZRl$H1*$Eews9Zz0Enm|9_c#ew`Wx3pfg4q8vCofNUA4jdEtO%&Bz}PtQ&*+n_w`K}dT^_1r>!a>61B65wEd2oX^Q~#f{9vgarx?u9e*OJ??K{DrH;YymBTE#PU_4`2m#G$)rLHxmBshLKL{DRaEC!bTug}H0Zk!96qGVfByKRY3CnK0Fg}Q5e<G&Od@^TDf{nm|FrSHZ;ay_HBtW2^Gg`v;Q)U3eSdsv)G7&yex?c+6U*-Wp2K^8f&clN21mO(s0ITgNLY|tXOI5~I6h~uzCRm~ub$*41C3abRA~aZHy;Bh5M9gR*<^Ol4=sfns*&FuE_JO{YY3DQOx8<$OgX0!BGNjc2g~`g}k<tmC7fIFUSguVgC(5o_UsA1?W(+xXy_d|myLq(jjA3MqVzskLK#4b_Kz=0@$4+V1KRK;IcaspgBN(XC-9+g%UPo3{WuzGa_4(ezh%H+NBa56`2FGtmVEB;MG-gfS=T{0ROCZjW&jV&Exj_^<m~JP-@%q;DeVjD6(k9nD#Tmnl_Mg|09&7XEI>TSSP(mFe21Ed!fkTFzs$sz9QnRPA<PW7F>olQ>`(ccot1FI@y8%)<*kVeC!&oW+7Dwyo1<8mQ;y|T0Yes#T%BX-^C-Y&`eroP_N=Kv<QgP~@MO_r)i2g6-6Be`fYkY2$h=@EJC=Z{ps&HMX#cFuV@Dx0n!O<_p;`gy6>7?;&je{D{h%m>KmA}@H0F+exD9)2PmF&ZeVs7z!F;ygx4qCRSY9U~s4#id4z@5t==-NFohmKa_G3KDH-Ft886lN3LnVgnqka?QU(IaDuSh%50MxHZw4V9qRw{!`OB^Fvd0)&QK?yq0H>k10j83s*ZHkez(<~CjLrcvRzvhC!m?}s)3SN|bzB0-BH{~R@j<OqontTI814b?zon8@J8)}V8d+x^}iaGi@QWh7ao85gnliN6QNdjztQXABax+M{(%Ai^AZQIAA}9|wUP>ztXujowN{xc7@RsVx>Pj6-kvG%v2UFE{%867bEB>#A5kAsXgwocWGeY5ot5rJ*a}vE%K^dMowoENUR$5*rVD$||WfQAHv8n|Lzm6Fz^_w&KOS=>-DO<?NG<<pbcy(TEJCbs{k`a))j&@96?AqsDJ`-6^b1>&ntjwE?=qU+)C5HdCOH><j*zMP;6N1qJ9Cu%AiV5vCH_x!9^M1Z8Ar%^5a33t`)SH;*fa)XL0yDsd`fDl}6BOir`A%=VMuLL;Zd$l1$)ix&)4$~?G$S4%a9F9r`KgQgy4Ik}{ZlY%<#TCn+6apPPs=5{wqq5$^%NJRYceH4*hddV%b%B<I*_1Ik4N%)>stmO@exI<HYJ3c|hT6-%a+a)QWWzwo2Q}4y&0Z3INB2{LPfXB9vJ6t)LjZUVCu+yDSV9o(?RzA;MEEP6{Q9B~b#W0NqqvQfzR1!<nH<GCwYS2wQfNGV_ySr#hS~%V-vj@PS)m-9AlIiHwu`;$E<PjLI26!~2(AB<7Op>u(C=PjZXwZa`Dl-yGEop3N8i}V*ZGLxmpcLU2fbcwoBWCguT@|dzzlZHHxwe)6-XA-&;lfgAFv*&Y3b=ne2xxxf$OqQ+f_dCzp6It!in<0X1cVo%A}$3kB|=VL=aL|W(o)pV(Y3itX=p7E2?`^WsmR_@T$3ym$0rRUuIU#qU5{uyg<q%hT4q4#&v1qr$mK)%?l-fKDp=Z5y&BERuPXY5Af&}F6V}1|-c8veti_pts9EiOuJL)%JLmXlMkevE_C$mo(~H>PqM5YY00KGX*qG?*FohkuofpC(JCS1C3YgzHvZyP8jt&~0pcoVb5laoW65m0P%!jzC;T{st5En2sW|CJE+xYVQzfiwD%~PS}zXh=<A~g8K@Unjb!DXBFL(jh|v*P_{w44y*8DS8B10LZZ9*!=oOXFohTqRgPY)mf~*aHKhd_S0`G$q<10G=p(V!)khWHJRk)M_D_a7!V;>&u&Si*_e+<b)y%pa8n4Kqtl3QZwtB1kd%YFHeW((uxs%jJ&|;asi;!Nv_`&xDScIuVlm$lKeJ;+e#W&2=2u)Q~yaaP7Q=$HVcj(*&TL9jelS&O%WjLBKN*QYD0$ZeR<ahw%%7KQt*P8xj7k(TXkB29o)-<iHu2W1BIc^*+eL+Jcv?zenqtF@3s2v;!@2B?qU47*bk2CPF)aWh&O;*j1utIS35w$A5{*PY_B#ah9MsJkLsE-Zg*MY*)(2Q!Cc_VgI5eMORH`M(R6rTUBL{vb9W7{h>9bbF)TfkE!>>m!^wJ2GW4=v3w@EX+CA_qhtys+ua)@zk~&bNk>0TXn!bKY85^bMCHk-w?sr{syDEW2S=EYgIiQy!B#BGA&r2f9LIuyDHB0bV#?K2MEncM;>(Rd=2}PoU4M8Yp$^F!W0{h+c3iVNl#noYpB$x)XsJ02Xm2Nb53ed?ylX#nM>kAmhD5?x5cD~QDz(CN>4UjDFOlHJj|AoN#@?^iz{Na#^x!en0Z-`RYHCO)@(Ue-AGmD1S+@E+M<lnOFB5DsxJ0)C!9TjvjrD>I7vj9a`fz#Iqvh*DdG@w9e^+%=*0;ehMhyxgp2zP1TpmY4uWzsNZ^(6wJ#y0{kSe^mcrjDW!83tUPu?yiqk%T16zaprZmkfi`Aj?T1UoSO}SWpgmN|<E+reW(k8ge|!LCl$#<oKk>Ui|i-slgi;WOkaw|9O+3`ELB@U#pH4GtP<{yfG>Y1{Gb*qF!+T9uU@EgNjye6b^utyR&ww<9i5_U^5{~B|&o}azEBs%0|*&AfrUf(s#)g=PQoBUI~SK2SU_bDe^QaNA9xp5kibRUfL2SCnpdR`Q}$xJ>;E&UZ@D~YJC0u3@qY7<=DBCL+zYbOm5IFvnj19q^V1S0#%@_WYLRXPpzlCbzID1Zw<B+JeXUsb5iiX=~Q<jOIQDs!12Bm%EIb`>o?zj6tlHF-Xz%21&RY!U`{x4nP#nHup_z<`?@ybOF+U+!u)SXn7<Sd0502I&LjBXmj2A(g;#{T07S<!JLF{;WZ?+)vFMBE3Md}q-AUz#ymy}G3DTG6#S^z@z_se40;+E1KT^tm#QaGkcPMZtghxM2gMs)<fPWQv6W1WAMC#<ZU{;(5%xtoBFBR{-B@X1h)(_^(5%yUzG`QqkGDEP8%-{;iyX>%v^1ds>a<O<ly~z3(o75ZLQD!AcJ~%xPm_q`f14M-ya9Fiu%FlU~HAJ+k;-F+N5xDRXIf^jCP*6XF`FcI>&pN`|k#x9}yQQSJx_Wse*#s?!K>6*W6f!nsgAVzC!Ik7EQBMZ$_G*YQTTuAh9Xg&^;|(dQ+uNI_jz+ZjEWmplb+y4y)P0fwZP2j1s_V_7tdeve-JoFa8P1YlubhLoUzfrC81G>L@K33FyAdH|A*AO<JcEle@`kliIu((g+Jd?ew|&rtmsDjokr^>r9Vxh06&TKLu6Ks=M!H=h6<L0Mrjg7bfh)#YKeJ(ZITkmk#OYjb3uMbs6&%#3TQ)`w>-7rdj>41a2u-U5B9xZHc2HaaKbj;O(r^BTOOU$rac~~hTMKldCqr1%TCa(gc#Cz=G`Od$LF_#*Gg|!IyKy#v;_A>xA<JyNS{J7@qMS(10PrXmXSnY@rLG?zk?`G9Q=NVDe|>#giRd|C47iU8v?P6d?4-Lp`{=(o!KP0|+(0g&nl|EwO20H4wt34fG=ez+1yd3?k^rK_P-B9X(1k&^-~|}GP0a@ez0;2*4Awlg478Dna>(#i&csh-5md7Z4Er0=ND`d*JG85(es`#;K%x}JNCVODi<B(bSlRk|6p9tNvI!l<BS>3;yTJ8mLI<NKu>QmIHfo~NnyV`ZF6mu+kN#XaEGo1sD@qvTXy8*8!`7LFMev!6uIwoUlz#slz=MYk>PrV@K|+&|i)gos1%Ms+;g*mKpqAAe`5(~uE0;zY#ffA5|FLe^fcAWDlLsC`fs`Y3k>Qy_?=K$=`e{Ai!<{OM#g*CFLg!F?aV@QC$*Mu6#I#c%IPt|{9D%XKkTS#}4DZVV$NO-+*M$aAS~g|{Iam&;`3GV6mjB8=fRb$sLAGFF{}&ch*|1m<i%K=0WDVC@Zn~l+q=J0#K<_Lz*ZR|70X+WVx_Y2lqzt)M0`LV5U|EEziE==Q86V2!oO{~=%*#YTC=SRx#xAUs{rlu7(8060(8|DWl2951p&pd;_?oyhZYxKq=%WjMc>xAgbkfyZ0EQh%JS2e%gmrIV0p17!aV47gt^lHQj3EgTi}+0l^=JS%fS$R7Z>vw%4;xp{Fh=+HZI27Q2@29|t3F%;($U+o$S{avsfIxXBw?YR&es>k;xdoUGhuEtB(7K+?=tikWW>nu=*Ycla1d>?O3FN+xXbCxD--T}l<Xtx^a?Fuz?RV|EOPeEq~SzkJxI&^p2-w!TRXSp3f_mjZjmH3b;UJE$AGk%CmRlsrT0`vz3u1%UDd#M3$trd`&2KgGpr$B{es>xDW%9w0Lj4Ak1Tb>hU!N;c5=pztR4DlQNcOyb7v4$==h1=D}KP4q~BuRkJU)qe$tK8t3wxU%uqvtaePOHL4um|#cNs=&^3pD(b%Fo%pRJc`B(xJ!WPh+`$yt0Jr*ZVYGsQcHKI2iIHoSw9<w7sDzB1-^O?{kfg{`wyu!C_V0*&I=aLfk?!Z=U{UT)q+O_};=pc89PBDj>N(vJRY2x1RZ%H?r)fm~6tcbhOS3&^W1@9zzcy00rsO50PFGi2kHzlgp`_S;fEK>E;N_nx>xS$^wylnG?U#pLVP*_@Csy^om5oKNrH~}WLJUh$pzBWuAr7M)LqG8o>GL>*g<C>8~WGB>?<XKiJ+N}jX+f0dG2JNa}f&r{s;Fi$Lq5z%1n%I_kzrVz04|;$>4REl%HNo!wBE+$wzHF3lFT%~K=bToMU4&IqAy}*iX5N-sNlv}1WpGX2h#%qQ$s6zl80lXZ1H9K#1Vt;<#Z1#(K-fVS^YI)7oh~6*h>gzg)L1uGDcW6}r1Oeqgv7c1jA#8D3MvCxH44t&@J)2Sx;`9Yt_eZmiT6W~wmz&GIOhTS#mxPTmBh!ivVCOdePECpWqlQZ;>^sjKs{CJuqii`2+Du#pjW+C5{eorJMrQ!(<A9{PiZ4R`s5Cb73SS}3G}8!8UjJ^!}Rig(Gfup$6N-kC8o<+A+aaA6TgU9v&{J!V`+Iqy3!D_vxUfZF5rzJe1V0(1x_<Ez6Tlp%o2C`OK^IwVImeCNM~Hf>N10_1|I^WzxW~5_y|Au|B1G##eq5c9P3$S*&K8C>$=NgVYdppTyZH!KG>s#zXamuz!1#frTlk!tHziRy?o7sQ{7+<5Lqud@rcqxiD!Qwk2~1(^+6pqA7J1n@^vHpxz;U%60>dXU6cl#OTeZ}>@6<@_QVQ8q8DILqWBbi=7nz&$UY>*<A_vh6WYlTwF7J}>Im@Lwuj+?xB3jqp35j{ni7gR!^*{~i|pMa?X0E+JwDN(Lijj&JxqwBo#w;EN*~OE#BC8Pbh#xd#^5W*NBr5y{eR1(pfti+QBV#FsvOK*ll&y)GE_kKu>-2WN&(2*&s@aoZoo8}fi&PD<EaTg13=n&=acZSfCOiItJZgo?#|vcqgN-s2N{N@RE&yEj2CimkNB1z<@stzF0FE8ESqTUXyxk?bsE27G!nJpG2n4tJWvJrrB~lr<)~0KWQf+L3Qjty?I)S{-AC_H1g}qzB?&clOS<K1@~eW+Oz899ho62)I-Fn}TgiG%<?N_TK~MEHPO`~{afaOMR!%p-*o=Bmo!4MeOKukNE6A3ByduEjrj?12aUCigi!|KYZYp)=3<2Q;XzR$-!DfzW57vy~Ae^K^XYdI!a=k-uW=<A`%_L#D5LB5`SsOg)?Dm`x_k<Af3LAj|0Z$Nfb__?z_l^U9)UR=^lpp3cgATIz7j#ab-nvSoRJ=&;05G}}*Z&soRf=dr6nng`?PhIr35<5=Rkb&zCH*f~tAD{%_@gJ!wiWUb0qWL5A3-j0;ULj`9p-?7%JqK@&*%Kv=-HGV3jaX%>*k%xv$~8gRy4pMuNW|+kRKH8L)-+2@c{=cJt-?rfw{9{hV!KA=$tpWe2>e6bz^Tcv^Sht?C>3fR%c&@heXXvGQlEonG-kxq*17S4*dVLt3jp{F992CbXv!QqDblx#FTk4bn+V8oZ2l#-3ge?Z7~E+T#dnR(&!&SSKYfU%N-i4Txo@@%qEx@^;!SH<*lXqj)2gOP3|t5hr-1v4?7!iM`Gp*Nrb5gv+LASg2uAK>UyTqN-RrImxmsk6v8Vd1%quH!}tql7LRHTNGF<hO+(rC#71x&JCke-a6@b^)&l}|YY}QKs6sPxZX1Wm-Eia#Hyei!KnQ-oOmUpz;W;1%Oj~%{08G$OehyMv=m7bEASJB2U^(S_y{xHPZRw|BQ1imp^lk5XyW2D|mTI`It1ZeszPX8jgVH-w1socaXe9+c%AI)o>{G0KEZ4+A{SEZk7<{5pV!3MceopBeJz-8b3eOnXhon~N%_uUl4NAyqEWQA6dZf0|qW8}y;9~<y%uk4k{fs`xG^)dfDnPD30<_)edoW%O-M7Yj?4a(P!9o8Y0a6a0L=!MQPR|!p;B4S<;ta(ISPq0(SLC>yZhq2bJJKxwUob9|crnv<s}kMq1@XlZj+wFD9#S31C_q<=!!@(-2IXu#EzH-T1Mgv1c7$XZ7~)o4?~Z_kU<FO8-&>NPU#hpl2Ne`g683m1!qEhQR3bluJ=780M$egTcxyUC#bdkOgKd1AGQN`M90dg5_kx1<or0qpG#NbwKQ%7t)<4#aRwiwojQ7^U{S00*Y>X9g(&VYUg|nVuy2)cz!$TE?T<MTgMdG!qmv=odUva4Lf7&V{gKz9Ij2aNa4L=U)YwcZGRQ;66$cB(jK>jOlgQhisp!F0>qnC({!1*tkNQn4u7VzKbj&zcOfbND8$a`g|yQatb4|8P$VxaO~gP*+E-d4`?j19fu%1J!&Uye)?0Cj6M)O|+nZG6H1VW&E#>I-U+FHPjM(iLiLFklq|_F>|@A|i=BB_i?fE+Q$gOKes|l0O9<K|)F=L88rVw5OCdi6uj|FlhWuZVVE0qrxCrW~LGw8SpJ+q&TLWlv+;@Bs`ET+O9}s>qmk#Gd-9Xh+W}51VK2fUV9fn_v7{m+B^&^nnQXmf`tFvdo36amdmtOtDHUB3)8zwasd!}{y%}0lc<=a#?#TlN1fnp=p_f^jMvuM{!Ecvz0~en)f^Tj=jV&ZUFGHMjFYQh<pX@*ROQ#e6P<&{D5G{hMaj`N*R5hZn|&7zz}7vq+q=oYeSQt)yz4x1bFm#6+-YD=duyx)2mtBAXsOsm(<L?6vC(2kL`5u!rEv=|7FnOASepCjC<IA0vv3VuJ%Gn*<$_A6ekVsy@R`HTx%|^O2J(@Git17mcTm5Yl_EINlpvmD*JB$F5LsStrDc=euDQ`CbY3Oxrc3`n2_glBLIq%;&d6MJZTH2Bwb<gfyF}%T^X(R+l>Hc34-ym`$K*)7i(Tug{E>%Ae)Ul7{iqq)cJ30%$qNWsEg#**ZDgI;ZKNI4nTBZ=N0#%p<o0>5eo+TK!NF~FG$SkdhrQDt4Q0%`7Zk!9eM`3<9wumYkAq*@cdvW8fP{_@j>m9H2CB)CMLeP<uWg348U14GdD^ilC)6>Js%*e6krJ@ce*ux+L@zeo6~*k?pnwp!?0fB(>)*An9i$hptQ;|3UC@VOf}UAQ!=`0R4k@cehwBS$QzQX#s^j)DBYvk64k5LBr@_vZj{K!*z{>V7y8hh1sfVi4BdqmA`hcr`0?qn&;$MJw*B!e96P-TbNY*U0=q#BZU(`qEE7nJyp95l>uKt&tvo|B(Ya7mAzw{_8;gQ2$QkFC1k?aQmiiBu7u}xQBg;8gLFq=$NjY)45sf_s^70@i?s<;XY?g5AvzwwzS^Lm-w7zBYHR(c(V2DOufG;I7BL1VUptRq>S2|epmIHXz7pvfVI_;anB1axv~l%dP(qY}(v?>(4(gW483+#fDVXC(YYl>(#5hytJFIIhVvDzF)eu5^j4Wx-FE(hAvMJ~RH+3r*Njdjjbb4?FOub=MpG%u}qoWIZJZrO>p<GiRkHiiT>Bgo3VTg$|gaB{?GB6KEI^*Y`#+C71UO4ECKkJP@Vd0x$OOS};LF#gAa7`73?%z+HNUmy=#jS0QkA#Nc9^@X~&GvR0NRX@i{9tYTH<0^~@ZRo&T?7Ru}=J?40BU}3AFGLX}FM7_0k_5n#YpnTaBh?QLLl=Y)XcQJXcLqf1kmL2?eI=eL&m^-Xxzn%@aHH=xg+H?fh(~>vj`?8E!O5oqj`hm_7I1^RI4zz^R;<R4JtFYvT%DFs+QY0!lTUSNS#@6;xgnMnS_6^tJ4|>_c(U~!tuCtA0jM&S`sj0TFm<zgUH4$syBaDa;QgKCI3P8Um{k+{@PEZC)SJ1PrtTjuO+nJCJ8k@Nc5a_pJc4O)sjSmL!LPU-Wy-6zss4BlsNXL)g75(&#OB^Umi^mr?SG%&^Ws||X!d0=5Rdb$ncb~7+k>OMa+b6|a6G}BjkUlYn?sf__yV!wPXJO?A*#{QffOK1cO*mPbZCaK5twN8f>M%e`kRt6gx1cHq&TL#DTi{uRcOAr%OK6kP%3x0{J(kiiNkqZncX<kmLIu|C?KF!PK&MQL>(6^wpX5I&<LD6480I={c1%!2!U0@<t$+k#V5rpkW7^%CL;{{=ccAkzVRF>fXs#0fub#l+(=vsWwZKzQWq<A_Q5w2iiXYv~wtuP_7%HHmSqB{8W7?ay_W9jwDPY>zWu`Gb`(#bS%c#Usf7UGrB>H-vFRcu_k0wTIlPW!qn4xatsN3m`pk*h_&Z^WVxbi0#bZY%An!(0s71yhg`5yN97#<{aPy$D+S?T#{<dD3MA`98#UI~OQ*qxhHDnl)iG-nGAmb|OgN~~Un=Mj@u2t4_&{lZCYis=iy7^q%MIGFI4=>Z2pCHEc!iK7szJK~BR_y7nyX)Zr@#TE&{7188GNwjM?)?Am_mXHv}#RLmNy9R2XU<q|q-wd?QnQ&)<1)qKHxQe8X5Q*lUbmb1iM4()(Lm@a%-^A?hXIvl)qV+qf>SUKEp0sSh@@y@UMl^GHoz*<zCt>tKGs1DBnm~rVs#>BDvNp{Jb4p8C5qY6QieMH86q%|r{1t2|Qj{G^eN7`e^iY;tgI2%LtUD;{1p3kRV0`3R%i-G(?&&sAH+Uu*Zk@x@YP`CPbHXqvA;0^dn+JUtgax`T-ewg}R64V#Q}DbQiG+yk1o2j6ULZ-s3QUatV#*KDmSlcRtU{K?EaugvI{~%3*1g_Pb4Gy~vDP1h9byczu)_%@u1jLt{`x6CmGo0Tk27AR1bl0h&8uM++$!@^zh@&R639viV~B<~<`Q=2Hf|b_<1#ULcsmUf;134KcC~6u!WZ-F5zTl>)@{x?Qj|Rj{GvV2O~(ngV9nr{Z>eUknkY{M;LJNz^Tn2|TkHredW1Qr+s+0s_0H|EZZ-GzrMVd2tvpo5dK`1U^W;6oI~YiQLi^9XM-TPD3@vwlAI$P1(v}$}yN4MqC)ge8Um${<1<~W?Iq3_OO>B(#sRfEGI)51)-BWao@-Hcx1&W7D(lbDH2y*!DTs)CsEo=Xa?%Ii`Ki{e{ykC_MZe2Wjm6RK@o2PC^l0b#>l-ntZTJhvs#ycl`hhr~}X@wYWgd9S@AY3eDcQ<1$zm(&P#)yq(*@&$qU%H$@&z*hMR^oXq8@4oM4glw})O6sD%f3|#dKUUop_?Hk^+ED`ED^YWcWjKj3IdElSlknUeRrL{TQ!(|Qfg_EFo=G5jn<af<jQM7X*@=LZHp4?9MAZy215WPEC!vh+?wQj=P}wa+?uLhO-a6Cp;ZIs?vUaMeEW4IZ*Jq=z}R4l-=S{cs~8u9UPc91^^&KZ0kY%W3Q}`#e+N*jljr}cBM9WFmZKe3Gl7N^+1CXJyEBDVX-#>S(MCIQg<a#uUb%2*VgNNMhC7u+ilr~)bN3P>2uZC1lw(oCOLyb^vIT}a<dbGlmwdH?5q-kcd~}WAGCf`NF`0WrM?ouAV__ySrb=ZR=w@{m3fq2hR}=mC(#|a~o2sSG+-FJlQqduGpe5X7M6<$AIOh@P4-~}I;QE_DSyQ{?EoGaC0iU2IY%qFBVc?x*tWUOlii`O|yT)Z`pB6}E^QsU@4CxMHwPvH4t6U53#y67yaWKZynB@F?9cGi<7g8W$G=13ZTCdA$51NEa4L{Y7IhQ9IZ0IcZ;57%Md(VCx1YQ&L0AYBu6s&%g{=f%dO8_`D(FHJZRx0O;Calq(wf8`8-m@qAgd+3{2Iq1#o0|>HKM4NwZ^`N*x3l$>|Adts6LV$2T~>mPO1okLCil9?4ZYR+r_TS~Wx`U4qXiNY3~yFV%cp4Tp!>$Z@$<n^LT$TdTa>ON3@)LJ|M;uh3GZkGxc1qq^NsUFt`nYGEu5-ljc#1=?VJ$HSqSBV3VeYjE7k^<X#=ED76kyW0vySGBqB~plwO*|l;RA^J{H(#Nl@8Nx`%FQ+n*9`SS#Dy<jkQr8B(4TYS5r+%`q`k{{nzu*$wu0yMZsMqvAgrP%#~`<`}u_-gU&mb#O{9!=Xjo8PLexFgjt=#H#gOJYC-SZ0vfO6#hAHB-rp~-MJ>P(R>|t?K-)QuD4avA~bIhlPbZKVzQ8$RzM!!%0MHIXVL^S0O&iEPOScB?yD~G*^R@%RWzdQ1E<{wl@PunD(!@LrlqTIG7T(s4&H?a{qB;Y{6n?r5s$2XC}Mt;d!@3}u(dw0#9fw{73k{_M_IS{9gFU3pdp^jh2(d|dy!IQJ&3hz1PM^`=ii5@v|TH{>{mm8HcCvfK=2v|vKTC5bSP0lF6zZaZl(~zn5u%g?msU#bh}_NYvlyq{(=0GiDI8%HQ-KPzYIg6jfU-AE(xjUP8jqLd~&h}$ZPee40>LuD1w=LhbXo=`LnxE<SAw;)J>8P#0B-cI|Ir3TN6`>&@lC5Bv-DX#k!`**F*Qc91i3EU=mtRq;jn~2#E(#-U&SNu@go|7p=Kjk}O<ZrLl6MavzDK3jsm2rxwDfg$}MhKiASM5+tP*Saut$xBT<0iXI{vmjQ^X7C4_7R#!5CZ=^ef*cNXP7VrU!d`xPDng7PSo4Nu%dd)jv?#P&V0%IS21sUBbw|RauTTKAk^Rp%4F}^@urWBCAY3Z?$%}U0Ic+XuuyRN$HB*Loko)u+A6*~w^TA<^X)sH1v+5d$E5bBJhX%{Cz8r(N6SNHy6qtN1^$+{HJ5w^rx+FF7D1_VQKO7b?Z)lQ>{6FEeR1WKr#NJbz@hSUK73;+z^K?xF|TpD>n0u<o|@TO!7<{|(y=#!Bu$VWXK&gRBp<P~G?gBoA|F_~nNDWym&ciLOtO>h7RtEw{r7X-Kjums)B?KR&0)_?C|f4+Z=Tlew4wZ1MPWT+JG)I$Lu<i?o^M{rwqZz;N}4(<@TS7&DLtV(5esQ=FS>s<&{owtSTzwG+?udlar_#9-aAdbxVT+X@jT6Vu<f8GE7-#ROFkK6w8v%b6K+WzXKTeq+M@gD5<a`989m3~^@B`&VrtG|YCeIxr{>&8amL+6LiAEn!a-B#Oq+vV+@cEji&GL2onJj}WeGF0k9L1z=wr^}Ezw=NRpDEAnG!^zIgeft(HXmIzsIb3#S=b9V4Ymws>wWtB#w+5d!Mqwl_mbLHNIplxt&XDzCFYIRD_uf->hfUe}Gi3PS@-Ey=>{RvDwbc&$wZeY4yS%=e{n%0yu-8r*8SL%<++W*XZMUu?8j0d=lXF|u)`+KP=RS46$~sEmkT-%t$J8-pAoE^wqUHj<wbQoD={|O>VqYe;0Y1}e`%EvQiN5pkVB9I|#%-H7o2&f0s{fb@swQ&n7BQ@?t*p5!4!k(>yR4NhGwMM&lMHt3H)8wrHCVdp??L8vz1g_KR%X?OP1||8*41>j=f1ga88)xe)|T5B`%(yBpM&b|`L(*Yyx!O~XMV1NuHOqaoO5XJ_xkWbUS(Z>%sqA2+|-7Ktu0GdZ6@`nIDB!acCW`(vU7XbqJ2w>4>6_7CxXm!yHj4FDmx~Z)pA8ksg0B$JuZlYf9iZ)nSD8AO2dRP2=BH!|2Fq^{9yCC<uqTJ!S_{H=I>X2*xlTlu73<&bA;d^e}=p3W5<+P`s=Ub&-XUmcS0a&4U(<79c%Q*^mp;Q|4#>7^d91duTKk?t#!$5-`%zCeec`@*O-KhX!tSg9Bb;cj9HNqhj(E`YrNzEHq*Z|3VudrbvI0wzJsgXu(9{jcdQMk&UL|&7Y{I)fcxT?<ApzDUCZ6lF@05I+m3=GwQ;lUjctR1qZu!=i`vUQ<|^-}q_uA$W9OOe(UoiENZ4FNGcD*?s_L$0rvAKK8O6J#C^SLLP*zZwpfPad1i4~dkmcz}EJ<tuB6_kD7ZwM$WHAcGxIC;^D8}f*k{cEo3W>=Ig#*{7mDc~-hPh3f#SP?kHPYnKyWZXJgKwEObX~1XC`)%?e|y}l{BS37!S~*=2`0xAlLl^>RG8BHl*t0u9y)aDDzDNinTd;$&9usqbzT=}uHNPKe7m8(hR?6T-}^mb1?<+xk6n4Wvhe>^q_11|sLA^7YOqdR+;dI&RaX~m%c^W^+SG^>zs*@EHa}h9(9oc+tnk6_3N!mUC~R$L@M5tcv5}9pAQ_egVmG#2nNrIZO0T=)j0}sIK|zrgxqy_>YAMCYvR*2;v((7!>y5{>RVq;&9IsKt<KiN;5DlV1M13>}LXQ?JFbZiiH3_zfHc}{pWGEq(%w++or6qnsDTN|MjEECaQos^bh|8^W3iX|?ZD|t0u~{OMJ{!zL0k_qP6__Q)2naTT!*T2Sv8t(WD~DU#XnkAVE(2xyk1=MUY<&;olabt>{(5s8eg8dBIx`BEhXRY@Xc%A=ny3ONdK@UCs6AS=pu3m-F7%H5wQkMTXZDBBZl5E=tQFGc+Pj{a9qfO(=Dc8+*>N{sP!O$zKspZ&hvSb3?$#P~c1SMZcMi;xrR+imX}JCR8<P9n!Lz*uod*WQX#>drJ3}Pk##VC^uB?QN0~Z<nK7kEcv1~GrlvoxB%R~kf7Z`)Z$)I3iaiGB{BpgHsAWWqIqobifu`yvFLlha!1;aq66MCmW|5tJ9Dil}Y)}}P~?r}G`r*1>cuH8FNCX-4!a69<#4d3vP5_K{RSgB}bI#Ei<1*IZOv@D6sg91EO=+co=N8*wZ7L7*ppa2v;6r_stkSklZ1$jU+CFH~b)`fxLlFJh50WLBoXfO-1fX7lQS4M1NK_W#7jj1SlEaiD9&qRGws~J8`ggVLUUgr-gGou#t)|mKZ42!p6x&I+XZeaUW%C&}N(g;Ua-XKhf5!XtR2#5weqKPQ9B*k<rX_bnIQk<wbG;D%RSW;p+4=S!ol3=uOIF83w9I-i36*XpvU|Fkzg<mU3s?@=R24esVE~7MjBAwe~J9WFRK$ztzBeE1|J;?$T(MxGekJA#NS!$z7R=2j3WAS6o8p<|ORbbVaxOv*>hRiaxPZkS^o*pyy79mkfT3W5I08JptT_aW*7E%TR<3JDYBS%6`tX$b3R1iK%;X~nqks<|5B|&jMyxth9HQt8$Z0ZP_m28oOhT5r$77mJ{nuc;ba74NhVI#6o8`(CP2V!DkLfU@MoU&!+{+rIhrRn;;?+GS8o%PmZt}*t`X3K0>vsJ!`azQSnjNtI2XiUIpz!$&_gmec@Lr%2Q6*lMOeO1+H9Wep}iCQQ-q9suzP+*hW?P7E)wJfQbI;H<yaE64%BN|QIxX6ct&#sb0#v^qsos?9fel;tn)$^=Ve*O<tKy|O~MEOqCQ)M`9Od8Z<)z=DIfyOFW8`Nshh6-s%G6}sgN)=3|fdpwF#SKR&2)9Z>FbNA1VifAc1`9NxNWfsj(%^Bxs}hVcmQqLJU2>}?%(R@CsHzsV5)KTelN;<zp*Cizrh7+xj+8Tt6zBnZAkbRw51^=83<QdlTJI9bBociov``zgHt@F5fo!`mo0kE1kz&tErZeGRj2JOuDEG>WRg0b?EPvFRUXrGagK6bNHQNcV+N)$)B&xFPawep>I21A;F=k>#w5ZROQE@)YDOV7vX?44Zn11hpNz{X7#LRTTY=l}8A|^qiU@&1YSUgozN|p)O&8xpnsg>IzIJdK=t)$60mYO$0sZ@ZoI2ths5HTQ|jZ(F!WM)S)UR+6;j0I)i`ZjN`vkHUCP?W?3(L#|J7@W_Ag@mR`XVfDuPOitw1(MmaVg<(8UT)Y-HMdGveOKFJg}(0^)eZ7<&wu7;0iB=Bgl?rvbj+Q*`RVS170CLWQ^#CC*50{fX6<zh@^9t-Ia77Jn{c_Md;6SoCT}`6EeHe-3<wZ;aKi41HiMln*(xjhW^1?nwex1Vzq-yE{HL&{&$a?-N7gq5x;U;JQ<v4Tw14<Uh)mn+p}0@FLHX06(j-)L9!ORNm*TF6Z_6tPE4U<y+SQn~AY@zV;n=U=M<wLt-h&ubt3}C!^x&IToTd_qq1!=Lbu(CDr0ravT^hkSXAzH#OL`EOQ}86pIaLPOBxPX8I7P&zmDI^tp-Cp$mWm!CONtpPe$v@~RLa#P23V3L*+UgQI@<E%vB;PU5K*$$!$Va?RwZR5<A<SIAPEGS2oFSF79iZ)X6KJh3~UX+SxJF?(n@@0m3F4(bRBI~wTi2eau!(}9MPh{ztT^5KGa7*L<JQw0`kh3WC1f;AI}Ll+hWpQHsnDhOD2>62Q&~s1R9VLNB}$@4|sq8G9)0Z*5hKWRZ$eRq|Q|ri5E+(H0(+y3^F5U*o_Z~!Yqyl)+A0fLk}7ql^9Jfm6)+3Ml{)vX;mIiiw!^-D=>iAt`b7SMn>&{j8<Mix%pV)=dz(RI5gI0BG_DVV@XW301-D3QIi_B01?+(N|GESvb2&~)Oc^iP`M(j^)fgn@ks2Ir+T)W*vr9`VptGjr6DnNI=#Kr<x+vR86`z*g!<mlE%WMjt2ge*jKvJcu9VZFDx`{2OJd--(`pzN)f$v=umzUG2&Eox|MSA79ORB1`pYz3{d2xFYN)!_%;}nI3;X@`D)(yJUXGDNf~pK0{&d=?R*%`ercxPWjFHJxeI_c(F;9epg8}UI>XFFsai1KM+Uku&)@s$OfP#|GBT~=ssXo+dU2ghRttX9~*nMn$nPgfF*+j8U875ch<R6Z#s&O_}uzJ!^8crwInKV)Qa0)0SJQFerrRZYxegzdv3RPf_56416^Kg%iPQZBkwu%6@0~De@J~48jN@4Sfa<kcN8aqH!4;HcjBjEv~q+{`sGPxv+W-SeMgft!^Fb$0dhDOI@Wrjubn2=a4m#$9COKd=G)&1D?a4b<3wO(t{V`1Q3b&kabwF0k7q8^$RCCid=?NX9tJ(kBNwzX_svx-%bOT+v?VI`hVrZhRWZ2Pf|xS<r)B4o0YiTju`eBz@Mg<L;dbs6z8&9%xjIyB(G(kIE-VUZRf9-WrCnlL?EHQhe|L8t%~VucDBrzJrktpSac#%eY7CdxHRR$OY4q6wV1;DKer=|GEQQD9vd79ipy0#06JM>aQk<iKJ9jTVXcSeXziv6C&Uii#+8*%+t@*ITZ&vhwC{zoPylEUBTOxcFRXBt(m>B#<ZvwppDiJJUkvF+#%i(9Rkx-JRY~RMj+-qFPQ>{77gfYNv`yt+J{%0x53PB~4O9MnD*Y*hEmWO+MC|q+Cs(F*J!KJ}zmAm7FvYZE8^jt%$~9o4AS4C84S;c48IMghY=hl$_Qcp!kT;T%eFjJeE#Htl(rWq^1lPiL}IKNxfX6ive^Rxag%>qF%CPR7*C?Bcv)Jk*b`G0n0Wfx62~bGv%1KTnLGDrc?&IT)q=;ck^`VQSuW0^x&i!>wz;iL)w-!GemgUU7V4dk(!a0%jL2fMy-uev1`ZPJ??2ieeCg6K`}4;H*ru8^&vuX^a5id#)pL{q7^JS$gp%sYf(f%Q*%67_GKOoPl(d`CaN{k2`Lq^9T@IR6J#b;wG9l2O;nO@REvVr4XJG`bEPVZwiSh>DTa;C#=?j(BZEP#kP#t@Tn{WjM4^sFfnwbsIA9=BtPKms$6XgJAOJ_hBw*mt>8yP&lZi`01Bm>^WEeD;7@~+EP_EYgcA09c+88DWhX$iT@!UDEQ9(n|JZi8dbsPve>vOvA_O;)CzqT@TyV|z@TSC{y+ul87{oid(_d$JbTfakfZGLs`VSDZJUDxqL|8LyOyvqI0TR&f@y72LTTZZfWS(|GQn?u)s-{xE{yM5g49De^khOHlLkGFYW(`|>|Ub=S6{J;7j>;FUd%g>+dd+z3~Uz`0c>+Y|!ZhNq~bG{4TE%Po^R%PYy_wL+{`}uW!SNH$HUiaSSp0j$p=Ah%o4xbyp-`uv(`_3shd=Ps7@?&52r>*P_Vf*vG_2*Sp-PdJ)uz%N=eZM(>jx)smBrqyie4<Iz`_0~-YLpAYu3xvd_trH=9a>cjF)m!#;#{(mJ28Xv|K|4FY3tXiKo~6WRCFe21~8FPanMi}h$5uGN;haj{urZNpoa+zC>^QNjZG9=6eP>UGHr+t&s<{!49x=!IA{QZ1{x-n$pRJuf@tzo9Tqq^*Py#hkidul!Q#i_Z_VQYqGT;I<?N@`+Czwuw15;L5P%LO0J$LB^qX_GZyEsuTtg(#Up*ub>oTi2F|j(y>ya?1q$aHl&uTGxFx{9&TbBm0rG!j_(}+LU<#Ji=(9z|g%Df&e?>LAS<dgB0?OHuiYmul|h7~I`SD*k!5+!t+J+ku)Q@v_rl>zg#@~rekixkS3YkEs;od(i_iS6CFP%c1q%&m9Nt;*wx1FuTm6o&?vYacWAhHs_1)NUG4HJoGIl)d)Y_vyCYj}V+bte`M>xiQ6#q0AfmzjezXbo_SLG1R5|y`9dx(om`F`s$S%sa!TldG`&k-A{HxnY?rOnA=@T`FF~_C=-Wfs@x6hs|wjw00Ji9ZPGvh2PO?XAj|2TTq%U9&F^e8LCU$Ad%E76R37Cid*o*NZf#AB2=itmQO-dM>%P{ILEhYar;o9!DsxZ$u~nwqY&DeQUuFDWp90DSX*wfPWH*91cGj2mGPsb^u<6!0IC$z?%zE)sZr@Gd(?}5M6xo_dS;5jsQb!79U1?Zlx$m26)0I?*YMX1BzGY5`C;soeGSSzM((M+sZtjp$+5V3lWdU5JOep*vA=uy*_zjef&RYJz>6W##*DqVy!^s3v8sK|_^W%07F`bLdMJH496@~hEI0(sRs;-*>v$Cj^)>%@U0e}DiGyt<e02~~Yi6kP4K%RzK80Z^B;t5lV52VyUF&?Ra5OPKuf(#%S5D*wZ5C8xj7;>D?Wp|vaCf(_tCpaX3_KJcoE3Kt|iiOk%$WeW!oltx%>=`x}t01Vx;((lJ)`LtfAK3p%$joQ|MB$lSo5`Fd(CQk_sLl8(zte`uAePgVX0U%M7z-u|CFxC|R5jAaNx77^(_cJdq;*Tlf=?wAly0%9v+*dtb%$8J$B~8gqM5bfehS6(R*v@;SYdGYB(CI)4Srr3yCf8>atmELZ8NYH;puzK)1PdIBeyliFFHq{Y5v@-it9UJsd*pKrJC9|-5$R9P)cIQ*7zWnAyv#gom3o?QoHeJaDgEnp}Dqn$S!(Zv5Xmv`dG|f@*+YswSH+0JFgN6Y2|j+o8$`BVx`&$&E3Yv?S*!I5WiC771j1vDC)482L87n?_e$7bQu-j0r%?4Xt`L6FcAcNIYFRY6$GZjQ3!0qAuHHx1rcLImhRq_QFU40kn@yc(ps88+djC|wIy|<wJ9V51$nPYs~j!u@(tU>VdBb4NNXUl43&)G(GE-X&^2pq|DX(5<_(avMdpYjqU23RhT<UxBOd3|jiv-aK%F_??M$Y{m<+(bx#j9b%-e6==^D%Wv+*`AOrVGEJm>|<B&++v@uvFw;zPVUGT^K<;}qcd!zBAFE-l5)E0*-y_L%0f*1xImrL$l!ELcU7S0qB$un#gph7|vZ&%U2^`}VqmPA3&Qycx5`4#I9{6cwMnA2pU%Zb~o?PxS%qCCPKVrIr(H#I#KB0E=%X1&%F0i_ZZ<M4*zDYAiGNPgDg8{p|p6U_g>S2O=p40}N7DA}WHdo(}U*AT)84suzI)qoHy>mPUu?=oy@R`VLdxmZP`wwz2Wvrs`ZCFGIhDuF83H{$^{@%f@mYo{=6nofw3am+f3#PwjIr$&i{!T2_=tAk{3vSQKhnjhJRY<*kXoQs!sk>-pu`NlCA%xZUR0)%t0(DgeLQ=Kn3K|MEShamLk<;GD0?<Jv!S*jp4-7@~Y~`Mc(82Fyo882V~^{h?jS0nUEPy0))THeDc2UcntM%gaKn)oJor-0w=ZI{GEI!Io1ow_mh&g1nCoP6F-5Sd2zjhqXX&C3@ucW;XV1-@NK7agam2Xqg29r1&<C(b;e1TmfnxoRq0w6IrgIw^$MAP71ipXwihNI4x3x7#+1e=p2<=$UH+NV&in-px$;mFxMHb?6cq(d;3cMHZ_`q7%=A|tRK1ni~nRsv5$?IsGeE6{+ePFkfn-W=OK9PL}r7|CUafqd4@eaqYiI;Ivc_|#CaEPI9@tHRS*gm5<ab$OzzNM67(hN_DEpKyafTsOOfq5rR(ofAZ7mQUuyuWAI1ueadXbZ|8SNlaNW&8qY`A`Qv*U|q%~VpQsm<YK$)MxYJOrT3ITcLg*&`pFFvOELj|TcPc*}i8|6Z({PV>~p@YPe8ZHfVjZJPmgnx+%8#HIeUlk9D3PMhqtz)sLjPa0SX&^#GvHVg*GttEFg8%p-!vzDHp2TK>Hk6>yRp1t+A=YllkmsXRdEHwThF<aWdPwk4_+9HvF_(+cpU_@2YV}=0l3|I>6ljHBctFBoPhy7H^EA*VbODco`XQMe7{v<=P<gu#sM(hqg`wxRx}`Q*HD5+iSOzxo>=Xx1z0U>LtZAZh|M)7=YZ4)Xs^Lsxfl4zfWpo{@As<-?HpzaCxJ8fGQdVd%y#7^)`;%W}IXgm?a(2wLTKK(~inoGx%EJU}WGzx*z>R7YIs;6>SZ%&ptn%*z7NSP^o!Zt>+EihsrK8)08j+V&nQ1`$Pl7u2Zry@(&>6TyyR+JrEyMdd)(Etdw``=X7a2>YetczY>bmzvq)$_>WBN91T9H;=0ub_Y^R}(ojaV)8p`|TA!_uKgeDuC25#2L!LIJ<FNWJ>hf4HEsl0BZ4sFXz#W7v%3_a*dUbGWu%C7e{r2AxzIVnG9Wb5Y{00@oI^spmyXiUzD^aa|S?WeFjSx?XZPj1qgqj4CR0dTxxPe_CCY$vx)zlms_rs)t26(V6mf{u{Svl1cwo(#6O4ck=pYTZjc<>2Mo+4s~+Z8U%x|lTiOnG`k_5Z=*otnrA5am*z*L)}GD)H_7E?6&xLF=8>_{9&0{qTY?u`4SG7F7wF{#dSELpUUld4$4X>DRjv;i>QR?0)z%g;;WERI*(EBz2-44AHt?jR9aa?5My1==1oT2`?6&WXS3$OduqZp_zPu8qTw6He);AdXU0;YvvmXhehtdn}%b!xrXbSJ1GS)mw3xk=jf+k}3!c)5Eq?{dKwpzPIBfhBu?`4H%v}+T91a;GrZy0zc#;rkncp75Mf4^`(%>;hF-E!NX!ssvaCX9e`#<9W7MNytFMg$Wv1LZ^@J`&1n+sLj!99O3zuF<f%%ud2P2$)ag+LI6%x!Tb!-j6*q2*^N%SZ@;-`7?nU0bnUXV_^x0@i%EPKS;?pUxiaW$(X^;sc;C4-AEXhwg))KuOYz?F$oUPjSjv-r<gAB(+{)%U}*#nL;X3G7#RVKr%#{kC`xjok+jm=SN7vL`Bb)f4PIZ6x}q~a_Xp(-6z5Ygsv-+lqxr~;#X^L8DA-jEbhSf;qCd)Cq{X?R#*5EW_Mk4b_7oS?WrsgOYo@!VB$MBBvE6VCQNVvxuU}#%AyR;$o7(Z7YgVUrEUW(RsDAp*h<!N^&lxBvxS}-Cb^Q~GMpuV{0xL&kDFOMimdU11qb#c9C2J5P+_?J`0j^nbVVLU(C4TT2HJXeAL?FNbY^>!$l59n{UcDwl{LZqZWio5v3(8NJh($LxOAz$IU=e?p7Uyt|4^vf;Z@KA^8WpV%;rfdZBMq||O$4$Y9(mEbgoS-J_71G#1R~8p{!8P?uiIlMn(k+!RTx+*dSZ!FSjwQ^W58u4>N}J?Kkj*6p_boJguv;ox+!@k?Kiy<H5mmdM+giIGuKEsl0Ur3)2H!;lfpB|o4RdX5*#Xl{ZTG7OoAL+Zvq2s0~>~7j5zCYi{Pk~hxHMooeXAh9|QNrO%hxo+roDLA&1vQQd0k}HY$R_FUhqTS(L)R@FW3qP_jxUX|fkqPw3eIa4bAPJall$iC-)<YhfS7-X{P?nh+>}(FVljf@e;mF2jc&h^={)?Y2?E@8`V5uxLU=FD^|X0odsJ#z&O*c{P|}l1p{wMecZ#^mkB?5`~eiIe&1!*}7&h9?J`Bd5)ovu^r&i8M=JfSZU0?AVWlGapkeY--keBAP0|u%7!tS7XT>CaTP?WC`O!6<e8jddJ(Q30ztT>4P#W=w9yd)>T?TwcRfnMiSwNuvFW!^QlX!FN<!qxOlarPY1~<N9r7@4ULI-)J=k1N-7tnGlSBj|N|q7BN;5Q5eFbXxJwO69wrP-CmIhi`1zpb6*u+W37f=t!%+k0KzH83bwLwigk}}o;lF!*Zh0pm+?Z>8^+F^@yypwwu7?@1_zMe8t{ID-xxYoSP1U1FTC+&Hz%eML%sO!21nB`95LA;AOg7<V|4Z0s^!z0j9Wy_J6xn(yr<fvfqHzJUKiC&k@A+B$YJl%}T3R<9BrysW+zp&$vA~&|>8{sl_km_Iae?bx=wHmEB;aohbVZwbqp6jA8mm{IN=qhL{x+u)XDnqM~*NpFh@}}<Xdqgl((r8DtR@I=oLJRH4S)a^WP|e3#M)L(cMPTXG{1!C+(0~^(hzEk+v@@&^JuSFL-e|p3X_EXn%ZDLoQ^>OJYH+zixzy`?Q$LUMh4tQkUI$@WRW^lpIDvMLDM|IKhy8@Px!juqEHA6D<<^wOhY;3$kO~+mkjV4v5Wvz-WTF!T@7@bYiF){LmeyeoP=_B$H9Vc4KpKx6C534PQUO@G;PRWNQw~dbX7Sc%qBGS`=(5|@5bZGhNWgD*Vitr^>jy#%I{^@}#?oa!Te{X3KnTSf(cBR)<SGgi@0D=mTaZLa#7j&QJfpEvWcd>^y9QrB%x`gqLF|Y_q<H$5#4@CwUmJ;K0uG*%RyDe`;6Wb*c}MI`%grz(Cv73^8ocqGdJJ?4_tHDV9qe%Zg2jz~=Gh8Lc2J)qTB{?&Oq+RM35%ZE(SZo$g0Sl)fi23Cf6&RqV~}9ON)AlPHL04HGLo&C#McFQLB9)hJAQk2K&)PMqu_~WANXH%+7au1MWt_bG@0nC_2s<Al?V{XY(uXoeBK<ls!IOUk1(r^OS=57ugs%!evcIfg)BX@w6eQ?A5W?wRd;<=waPRDF*2aaR<_fxxUrdq8jM#s&;d9MNg$)rN)M|RBxQyh4`r_8X)rssiu``tzO(p~;Es`WbWaWOG)3+pQ=^7Y`%pAmuu)D}#_Asq<S=Q2$Uq6z-aAA$2{8}-%Hn_Y(C*sM1*QsQ7_||IM~tL*oCPmw6u-34WYN}zs50*X7&>7F=|ollw1}W+*4xEOM5sC247?<#H#*8|{s=p{)5zoR(Tb|15Ns+Hyyh7#HQ$;yQJ*?d4O>?7M<_WS8XAwn-nj#w;E-*+@nsG)AT2qRHgJJ|W~`at{HMUp!ckAU8VEs-^2i`O8YziA?x46F5bsBQdn+Vj-uIgC<o%Bfap==;Cn6-cYBu%T<$!MQErLj?-DPVWFY=SJnJPpvTvi2H1#DDZG(b|$*=vxLUZFJxWG9f*LeKy;E@zzD>DP^CgeQEEwAeLR;>Oq@noa0r-{r`wP9pl~TZDlkYy0DbCY(y(^R)g>u_ojX|Lsm!s;G__fy-z<#;S_i9?gOvF78-&fKZn|hSv-R$5sL|e=tk`I&RUQ0p-d0F^w2YCor#_Pe1xZ>#CBD5OE$(suQdo;6VTxKqXbr&c+nxllT!G^>=iA()qldt{6mvythH3m^TBBp)KrfHYRG{3Je8#;`%L>^6QE7^1N`j6&P-IC|vm`YXB=){zgDm3L0E!pnx}IZ{T@d@NR<DkAj&!pfD-D*r>0?JQ1zLy`Vsqk>nhz=*6>4QVJqCOUmyS>>7j*=+HtwZIe0lD617>TKLfClW~=y^u5{&eKCu1)Q%s4S}hb1N7^Nc^_vmS{wZAWCO$jBmRA-J89)blq@t;S>ZVA(idCcIb{9y1mm1=b6H9&%AYSnLsk%FggBW-p$4Y53jZ4y1@1f|dd2ooTB(sQU538A+$+;@@K=_xB!!LwbQLQz&cw|*wJ!TB;Ek$|nwQP^201y}sp=@kgvGx|9=2A~aur1q3aq^f7_(Ri|X;r#T>>RKO%`3Hu5xH!b9q*kvj<!S_oJC37W88crJ-(TiJdI#|U6Us{S1HpcHM9sr{$S`Ch>qIryu8Lqg?{!F^d}#~Us&Y&Y{}bhiB6(vwd8OH4YW_$P5TZN%q6~#ylYeB86u!+E*^hGmy0A>2vBzs$ze%OQtq?WocJL5Dr5CrnHwi-cJK16tQlUJIt-itg^pjqN1$;z5pr_4m#P2{V|b1r)NZ&-9CT_|oQ|VQHd287IphmCYA_#@+!aJ}@7OgLn5i4JWl%k2b#eL8%rilT2r{&s^wXB2ev28QsYLRn^XYu=LuseTh+-&yC66nbD<siznb&~pWwsL79hw7S;@hcXNm*r0?IArgAG999SMEyoU7$~`zKJu}n=f4c5;6@xD!a0uw5rJ|&tQU%mUSN`V|k7<QXPkgMePuz+^H0@PnGY|se;?rFVmM>36sPST$L96Eu$UjXF(%3mjE2nRIO<FlT77BAkeH{nN$p9kY(^d;tvA}h^yYsypx#2jvF_B4m2~4J=@}M?_DBF(165_y5pG>z-SgJ<uN!A2Fg<Q_sOlaBXpTJ`lKlKiY3V5_cY5#XyZp%PaRx2#7f>hc{dg@d^cj{i3zA@89F8RZoSbOdw=3LNvut$Q|bGhY!P@hoQG4(XpGJAM{uFy>jB$x_uaCEK<ffh<Nw&7(nc0EzB$#F^3cWz#EIU@XOpL3KjfP}3C&kV4F9OtT{;m6`G?p=An;JvKa|nNjS|`m{0QA7NwnG_uEu7D>6Bsk6pXVH3{@8<IP^~wEa)-DsU8L3<*z2E`yRD7k*VCjx`3OqSO_DE{W*O>7QSCAqf#yK8hZ9TV7GFBw!UvF?-SyI0w)&^^cm>c4j<9{vo~SA(#g@78@j@C*<K^NUKag#lZr1Y)NeA51@l_QK$o)~cZN|HfX8kBdqF*=*tsawzh*^W@Ow$LFx_kYrWz|$%A=tz(PP2+Dd7olm9m+VVNkufEqsjy7h&aN&p;bJ*8X=EltyjzZ?DbIeTfsMe{VDpzoKs<Kz*G6xXcm8wX@sg2~>)iNekB==aGV757d$;94FfSRk5F3H>1YEAEmAZg|nd*A!sY`4F5QOyGNEXqlJ`kcUo%q1=&HE-B7G?>QlQCXKN_*vgazCO0HL@C%8;Z-tV|e*FEIw0P-F2YOZjRzRL<OwK)b`IYglwCN3Fy3uA6FXC##(rhFdwu9HD_&`xjr(eB{MaC^&(BbQc2U6fXK)33w1i5wfW))~9*HphWgAL<8nEKhAksk>=oY60v4qM!s)xJOV>V$G?7)GcmmZ7TO#6tw(n%qYjDZ3!NIS0b(%CD!7=1V?+pJ+XaAz9=$ZhHe-m2FS-&f@9;^FsDqd>K^NNnYWgxHI8kA=jNZPtWds^3G&>LrfsjSFhBs?==*VUcJP4eGGa#Yi-axw0(~Au5j4k3TclVLc+_*I=OnR>lg5p{!;%^@yKWzNO_hbi(l*qOE9)#h^&R9<u{c|{_&CDfMLlwA+fGxM$@<?2`JaxZ$ia%Q>5dZ;kL6Z2P*`qF>FJE$63RHHEx{EJ5W+x-5*QlVoD$QZ$UtRRJ#(v{B_p}8wq@l^YhOY5A~uzNkC<>6useA5_G^&Mjng<PzDI{>ahuYTkE*4+A8p{@!aVbJM3WnD4he5|8l1Hg^D)B;obwZHMk_byAlQ=8H7S8$s6`HipsR!=+9hD;`?K|=Bof38^iDJ6rGca1V>!OmO39M*!6LsIH{sne=bcHv;#{_rN4k~Pdc%mJLYR%F<w$h|51%W>UhMH3kgy3}d(s-ns|HeX0~=aE?QIc=kpI93354ZiAaa_IO9htek-4|is{@rTRFf(xggZxXXDST*G0kbvZncavN94Kr1TQ0mQbLbrN_-f~{dWwY3;z%xENvT(?@gE%1@QB8&nj>a-Z<*8GQb14O0BjlN@Wk8G|+-Gye)4J6gmasEengeXEC5AL24}~_;{6@@+{U9Mwb@jF$UgRz$?0rJDeeaEQ~hvHE{GgAyOo;gn+Oh+oXQt6x)?drq9M2L%8<GWghL8VU}#9t(PA3lT6kiuAAbf30H+g7$>%RB9TQvPNaavLz1T9YIko&10h5;<%FPKbN#1RHagie?Fo)#D%pTPPjNc{j%Yvf65Pc-tslFAjxvxUX;(4c+|miLbxnv2RZ0+H&Gdk%kklS)v^|g4Zf!l~XXpf|OZY`9RJ?yu<|2bp^{hrKHdxk9A;~yr44Eas5Z(?LUc)Pkz@J=MZMoN!icJG#C`+)dsD=n?8Pm6!TqG@Y`QZ`wjZkSG2jiW1(7Dlp8V7)@k4@;x>&P2o4+pitS|&qy;wEYMcKR|AF4#;@q-XCA4tWaM(9W(cR#($wxiQ3}MYoW5Cd042xuz;u=>q~ip5^4w%E4)>pcuwzxnWW~D_wdtvOx6W7xT8MMqpl4`U5A=7}#!=#vq)Hx{0;8{)J_aBpjsr&e?%#491@-A-nPu_8#QE^9G7=i8a}Pw1y!mVy1eRznu2WNAL6~R^`hlI;q{f#``zJgiyJWo{L%mLnSG}zQ4_MLy&ca$$1oB7D!=ww*4?Vqu_G@L}e+6SuAqQ1}wmJW>7lHpFw6nwrcg^s5a?px!Etj*XCXLqYeCn{aT-*IrL<xIczon@e4hN6F5zDQ4Q%wlg)ZFa{~FDd|3@6ak|Z~_?8L?VQ?nIF;iM=QGwbTFPcR_&nY-KeZwm`iJA!#iIjPWxhOhDT@)O1sDwsNnC}qc)yQ9=7NlyWaF`Jkz_haqJmX2xAIk5C&Y?Ht3t!8txj07mi?iiNbeKeUX4ESeKOT6~-xNrI$ykwKmeX;jH5BE;8X&xp#@q4Dh?Mq#OQzhaO@l@n4I<)PgS}BMl-ckV+&co)3gD0gNRg7#vhCWMDHLmw{dzJ4E5@6=zph{dcOtg*5<4{vi#77{S@#LEy+Rv5^(sgjRY9AAI{7~RB(>!X(rDsabK+2JE)1M35+sh_`WwcHh9t`>C_6G2JSpsDh8iP#S#Q)j;V%vxnkVZf)%xHSf${;Fyij6Cf&p>s^ow;aeRxYTJU#ItPy+(C2DT$)|65AWcg~at*wvZ<zzK@Agmay3h~Bd%K%O)FXioo$V}(%yLGTS&Y-*?tvsylVxiu>2`Ii@V`!MLm)f}hz<}Y<O=@g?hS$a}n^q;)}A0t?gZ%Yi=I#9{78XF5(vW1;YH7}L*8zq1=_Bu_r&Myz9>*PGfIGqD1TKheUE6?WuqZri(04$B<@7YU4k{iK}GN~X6kNNBbQ{n;Hi?=>uKKxvB)>#ryZFWJgb%{1b4n7|BTiY?b3qiH~M=>hSKF$<<%^}xHBDA){`L&`*(dG_b@O_&Mtz2VN?>5Z$6-p>E05Z7&8Mo<PEJn+UNjp5wNb$24G9X$U^Tz;dvAxfrY5d8L3c-JoxVE%*e-)6*uxg=9H-j)mJTJTYH{qHZF)n*sMsln~!OC8=r{Z=|v%`Lj?8fSuy?QGf5y{8WUF<F;8H<s;qVDn4;pd^e=#h$|5P)3ZF;^JHPm+A42557T8K5>C^h?-PgrzB>cAV~(htrWuTWn*SqDXYax0AkuUmJ%>wIB@$o|!j{zR(Hq$+Yg4uz_kM>|Cv!3vkM9zl)&Ejf@vmv_|xyTcH$dkoNLT0_tL~>XC=ld6Sp!EG*{ux3x9J05kudF#*a)=rzF8GzU(12#U7{+8J7az}#r{d<ti52A%G777-kDsMCv8=db`x?2$NGFQNArEsaGW+xbyn><VOf|A(K}3D3v&d>A)t9G#!<256d}U1`C>bs1t30H<)tQr}+CS`p)w(ZZ@2jX8v!=JW;&Ku5-}fn+&aQ9<DvH%3f4A~#$_bQRJ)`X`FT9t{ipd@h-$wQPV~L9Sk7nG4b&pOr@TRKphp1z&ZANkJGS@2`*nE!-T33y;kyT&1yKPSUctjXNp3c9*mE-U8KdQ~_Y0rz$@uqFxT=H6@O<$$_J)!)feXR*G|H+%W`Nb_XZo`N(6pOT2X^I)N7rB8Y}jxQj(YuMGQ~d3fXxA5AvERi_!CFDq*hSFZh%NK`WBA$JN5hvq94F^vA9zE@waZO>GTS`0SrPFR#mgn<;tA^wB*Hm2krop)0V<G?1`%6GnAry)6@EgX9|=3~H?$?NC?c3lOKYha#|y-fJLFoU9jT}s9sMeoLwAy4l(a+U=PUz7qKn7f0@xHH^-0um-7JsGb8s!So!_iN^_VcS{8knZX(aJ=;Hl6B4Oc^z-u8qq)zM#&%aY6JvUXh(z?*sZ6@P}$%K82)YgfV9e+lo7Y}{NkHQ1rm?(py)dH;HJ&M8a%aeGGP$j(>EYJGBI>gAu%pw1Qq$=!e*KHAVU~KFchaOvUqfH;RHH!sGD{em<&V<z?u_x+RLU^ayBMk-15mKkWV?F{hdHm7$079N9>NVQSI!4%(Ye2k9s@g&NWNoiB=K$teW~lYW~ZAYV|c@W4g6!GMg}f-dDzzkqj3xD~Ue9(weWbnT4_IY{Ilra7=$_2CkY1KYIZ93HvHvE394MOL_t=Wd$k;S)!p7mQ`PJ=g{Z3P#pHF7z=wn1D>J!HCkQOl?>8>>&!YDzk{hu9{RK%E|dzE{uQ??hMa%*GEjQF4Q=O4ctWa6k;$+2*20hp$Ue=U45s2buifs_lA1N3?3%i#)vt+FycDDvbjZvk#95`!>d=HEnX}a>jMm$~1nT7slomm2`xiGY86{H;K4=1BH$XR(lu{7~YdoNka0hqDeM2<aF&2X~+M!@8RgbJ8Gg9(p+B_J->{?AKkG>0!JY?A=3>ar8Q6PwUQ{W`#1vYj77(n|JtVG_S;;cN`C@&k>v)Mq4_WRW0ei1|RD^0h|cfCoA=8I4-I01}a!Uai{h%g0L9%7f+zvK=~pS;l@*s=>`O43{>tM#nHj<afq{-mz=A-d|vUH&WUM+n>>jyx?6vb(k~Nk|^e`)m1J-e^Mo@%E_?Ct!jrupO<Y`9`1$F9v!bDv6V~qKbhOgj^B8Ue(YS*G`_a^;K&12+tgtP&;$6B=R0@hn*g0kjS1?;;2fv=q6|SzePHx@+ou|Y%1o<{t(*`Q+aF-g>G*nF<$eK4*B6B@5BD;tVdzr0;KU3Sw`KVom7KH6WPBAN_RzHCuEEW?y;Q4cwRxnQsSKlzm(cjhE+s<Yzx`7c(^B=$FgxuTT$jnNX1q~+O@=bEP}=pas>XoEGi#EGCH{jQUc_qU{03l(o$WFNe>5w*W7ViOqBTS)F`2&IxDGyF&0ra%c6#|GZhxVZ6l`FjLR`kaIw+-{@V1^hbJR~LQ3TU(kfmlT2)>WSmLJSn~nssB}7+wJ--+CvqdSFWV8Uoo0|^Spu6zW<c;dWA}`9Bk|sust8$oEWr1+*Yf5QFcM|rC*c79xzNE#}0c`^cAOtb*ZXP_1hh>o}&U)aJ_vY2apr9Lka~Pm@-b(F;Qb<`8RWQpMw=#oqX(O%>e;Lnzi@3QFRI3S3ig9fevBt25QnC6BEHc!p7uX$j*TuTy6?=&LJEbb<yvz_JnEVMN3E&D27gsaNeKI(xAOAxH6lXl(Uxe=w`oi7d?EO&|4O&lw7MbZfu^4ba3KM}VUU@8U&lZ{@h!R6w&Ab&4VO+W}h?R&?sDd3Y%3gGisD;FKWN$$wM5~~qv84#L9oEwKe40KIca!@9zo&%%A0^WWv)D*RaHU~v4%8!)%nq>h5T2BjV5#3jfH^IlYX3flbb6gv@9#Dfrobh_YhE$#$^;lJ8qYSNwuI_!Z(Y1asr(a!{(xT}EIx7+RpfvfzON6$ehCqy@{@MRfbah+orB#}b;K~bbe?7!yo_8hes+6~EJH7Mwf*u*m=ax77}-d;*dttVPOZIURKH)H0G#|okMT|5qJ5a`S>TXl=^YrFCVDU5Yyo+<1Hnk^F16Fcecr9Q6OY)&*y~{lO!$>Oj=iS`HMAGg0y{<P@l%!f;z{;~P7%ak!oiRb$LIj1hkGWG$ck8SpIdKO$xnz-iXV&W3yVhiB(MzFW)gQyiMd;mxx36|aw7}t)U_P9`o(fAPR#(hoEj`h_GpH--&?t^BEH8XQC5)vYQ~P7ek9oO_J@(;1YT;1B}z}Y%~3E#@U}Q}?j`zKpT-iLUIoP5#hX*xh2Iw$@eJ;B62;I~i0N&$M3e91&WN6R40*IWz3%pRffVVMIX)BwNfBxIRSYc)iq-erXL@VWa7|E(i9`9va-)*NDMu+3(9fziqtIrXa&o)Xyd5T8@~7q5-vj_QIjNq->k}ud&)_rMdl$J`>6<KAT>IPYy5Dq{-3#diDjaVQvsh;wsCeClJ_r?S8>q$fciiuA)B-zVxfXd*1liBvfeHf{$I94{?gyoW6l3zav_cpSXp+Gp?X)SShidogCsuY1oJMnVdU@LUqlY<&z#Akri7^m%J=<zrYRN}PP3?Te%9Wm`bEZyE8!~|I)2}x78M9FIjS_YXsneBxFZn9$)b+@9BjbmX33w39)P>k;wKzHt_;FPucEkW#u>3%@ygpAOW)IX(TR_?wQ2kLNQPTtWN1w&nEKBaZp!j+hXfD0Ckqqf@YEHwlWkW$iJJi%UmV<bHm!*-r;g$v7SB^TY=B19Ba_{@#fj2FjN2nB$r&`1mX){#iO#IS#25FXBp46YZD3BZ(fP_Oj8zatAJl6pd!5j=sl6+sz&kT1P@Ku4Njw@~4NHUj$>C!_=nj%|PrIBJ!^vM;gzG8{6R5ioe7eN}7a8y3<D_-=Gz_}qh$ET_bH#DXNE%$;<05R?1wNYy#uB92#bk*WI$7wE4yd&*j6@I)vZ;U<`>YUR92F!AMIMw|_R3NW=E<Jx>?r3%Ybf1#&_E|xDzV%^mg)`+%@7msNx_Zhw>$@s}+zw(?|L%k$&+<aknS%v~XO^R-AUk%&MbpoRq+QPpsJ7n~X!q_4L(qm5^wEtsyaGCPPMQ)+PikpTDm3?OKS8-{R%b#6ckHwJybPr-;1!Hp5&U`(e8=QB5GMo04neXMp`QjK7h|@JVb2>D6PVS;*b9u`kiR7XqP&h1cKiu&w9;$c8W5G;O4IZLoQiFoO557sB2f@3oQty=1<b+)T$MlzUu$<jN`k0BjLY?8-fOBW5o2qO#yj#ZiIT9n8IpT^(N5#C!(Lbf!WG|gciT(&oc5AUiK0j>luCp1E5*$2tKzn0pz$RH2H(3YbzL>#deumJqnsfGP(V~;O{)ShXmDLl6*QU%bz~LC?hLpT>0yDBr;*HPPQxOishY>MHkj%<Wo8=X<SUUy8nz9m3XGIBw_(GOqR%hD4?7<*2$?x%U4}t@3TI^f>K)UZ3<dV2zz*LCu-aedzxe&rt_Zt{qlElr+srJNpR1&!?e+Jsb&2|a{q=u&b>sgXtzMkz1R7Y{5Cu=gK-IV^1{Kd;;U|dXWr+`^3CKelnjAjVI|Uh5Td52Fr<<pOi<jDSBBnPnMp};S0~cPITO&$=_Zn%PD`soy_=?$_(d7~`!xHCUF!T_NGk$%NR62+KTd!I<g&a=@0=dT)w@9Q)w03H)93iEu^bh_VVk7Ci6G5=_b$Fs^<cT^IWOjF7pb(6_@F3DvJPj0ua{=G4Z$B4<_VsMkMN=3^-Y(jgbGdH|r;YWQGGqY!i6;utpYuazlPjsAi?^5`(x6|lYgJda%0Uh8-Yp>i_R!ry$Igyw9dNE>Z=B8$3G3k(j5A8p!3vfKpvyL}4BAHWK(^uxXQ7E{7YU5zD{8wLzNhusI6?T(?n_vb_JNnY(VSjnmKY6-d%lte{r`Z}7fnivbsh4}WuCVr8HU%npH?2)3e_2CL@?%L9eFyem>qXlcBRtO=$qT3q#2F$JVk=VLM57;-e2oXD^sJ;?^eO+#JI-F39OCgak7P=(&O<qZ!rNs)qWE==BVu6c-hOsjNbc9{=tk(alBF6D^C7)^dzN?B{)6kLB+~cwW7|++(3iU-1g!(9?k~<&Df2{Ff*U^f7}>sKQ*iKga;^qdOFfk0H#126CLRB;F4P>^~weU`BD)3NdU(pn_zr)0t{Rn16ZKY4jUp~4vX!VV&|#XP({pTQ9cyu4AIcn-hYJeopyBZBD7c~(8ZTihr{z3UdV=PJ(0!xtOVIFCAK|~=*@~JpSjss=H0}oxD$bohPk~zW7a)x{?k%_L>vzuFh76A@KPd5lhD2{At=S8RD}LUv8!+qMZHuD9<9md%NGRD{ITCy1>x!*Yt4UFk6IY^Gm9}kl#x<9tK_S5oub2+D!zkfP(iiIbdF%GBEdFu$T^}n*pNzwb_)$VOAHh?&Lf&H2Ua-=NQ(tR0$-Uji{HLmv%aes>!p34i1I{l4^qn^dGEgL0$dy$7{4gKImv>Zd~tkVqWMvqa`nM~(@)>I%;#{k4h$DloT$rFk4B9?XPm70Hhx%jda9YNgse^{UG4k!dj(tH*+sK7BH5|I2o^;2{konzCkn>{l&p0PHX5G<S&2*%P^KMsY8W8Q==~DV>6Oo0IOpJe))t{%SSH<+>|v<F!Ypkeh?0VKO!Eu-;%%7B!F7Fu?~R@pF)q}1o-zu3K;HOle{lIK<P4018au8;uCKNjewx1o(v=?1@I1)bH6!-y(|}5v`0|Fkz)WoJYG5;)yy?YI?CA%mkangY?xobzP84JaTdGoC>{`G3Z|Q-u>kIVD1_i%B`$jQXnK9&B%JyOK0a%lF3P{2<<s>705W0?;6JjM0kkR$L)N_q&`tJi+F$HA4@*+e7a0AJPy{1#?vcO2a3AL_ytm}n7VyqCtM<;Uc;*I&SSi8FvuAuk*G-^Y4Smnzv#(bC>9IsWUlS3hzOl_@~<u060;@z>7>K_Xvf(UF&qFs<RR5o49ED^$FVBuLPvtZX-X+u0xtz{p*(*^+5^JQM9VCh+qJW_ZWof_&VSoVjY1Xu6)hd{V`hZgwFamyeaGp_23(&&|$X`apVIBn=jw33sDPc1YPvOG&9CTlQ3{K`qOdtOlkW#ar9G>m;*KYXGEA#ge;aw7FKHN+4!+r4u3jec8R?b%<{(UF0ux0TYy3Ir_;iT*_{tl|{Rp-0mr@YbF<c9NlQ=RT35^A)F$L$DtAy>a}WfaxFrm&+nO42K2{FEW373Wpc%IcO0oT?G)2-Do3(iA>-v4vP#mxbBOO9;7x&Hf>0`I2dUWYl-EpN_U;TIBc&jBFPC@!+48XjA-^#4uQ*9gX58$4B5(fQ>r2r;YtADs=@J+<c#R5R9yN<2msw|*!N7mb9QAHbxb*lg6D!u+}CXdnSG09g}Av2X)qx;N8CbzfWx=OP=h2n@#hqTMEJ1h=NH(66+%6*h+LK8-c=0X+Pv_pTB^&;HgYx_Pv=%XZ9Xx6OiIUgDO-kkjXSQV<#Nav8o5@_+4a)kIvR|m`!{=DAb4l2DkM>L0VH`-nRw%kxvs_996ypLTX!{Pj7dziW3{S*8>8{iVoS@v2VsIDepKt~6|#~LE!2Sz87~ovXVSjP8){b?A^Dg#q#tQB_~3YLrzZ&((K#4~A0gWjWJwKY_3k`X;sqO<sLu!>Q^hzt>Z;(m?GW2h7tnivoF4{~rp=CLUYkcuNnmkdnN196La=x$X8*<XtV(Ix3P=|3_1PY^gU>l}Fu7_9U=_nH6gdt5Wm?J!jxDkh4o^VU(irLU%j2o2dwbp3t{e0ZwZVK7(29DLq({l*El~lE$-lV%$AE*0h0AuTJBvhyw!zYHu?zpGR;Wsk)E06sV5vsE)EQy%eIQGzY!43qbz|`2u&$a-HyqI7omK0z%!Ccx`N)RD3vk5{k7L0RqzO&}R>VF8k?vIa+u2kTSXi_Mi;r7KuJT8#tAWn05yRln612CC7FV=k6hosWdS%+u`IBg|p9XOEhsx+p7*F=x7CBE~s>9^H%4oBBG{{6xUCo2h;-@`SBYo`)^zb5q)r|9&I84vqW|sy~-NCYw8F1hBO)W!Wf8hB8i{Y57NHrn=(Kw^{4_oMTMfP@ZY$}UdF#z6v?BoSFsCKwdC=dc82(5>D+dn|D4Z`l@Pfk+-i20U!fg%yvY<4eLSC`3@L$P2acYTp0)Mw;4XfG&cl}DXaU6FkbLj#%U&-OjFgmGu~z<?4*83T0+)$E9BG^m8M4aE|vW!g~(9R4sQkbty*2U=@u+zKaT2Y$dxLIs8}B;f-n-;DUhY~Br0_rZ8U!Zl|NA`%)09@qrXJltT^D8Hski`;B*?qv$UP~4zp5K6cECvj|fQ9-*s6e0x4&~HpXL=?8{;NG<E4-qsss|uV8PKWpJ@U$_ArpN}h5OPY|5M9^Mi>zWk3}4@J=L>bN{rxilp_k#nYfE>oPfyDQP_X0Jlm#2ZL6i*DTUX+B^3Fxp0O<`7(o4ZGE}=OLH;KG(H(=jG3Pt{YB$)Ul8ijM8j5MvGptQYra@j~kvCgP0)oQ8-j}OGsjE_!5-I7Cmfscck@aRrEBX5G`sevY$3<#}q&Jp==Z~(gp`MI!x6wXXo&FBW~n8R+2{I`c<=p`^C%X#M#{CWs83^B8SmE5h(A_0AA!HRlCV30VueFeVY-^3QK-;@KcHjLyWJ5@s`FtK>rQX?4M-~zNjN%b`#o*Q8zIMg>%9HbZ`gT&kmTAg&|({T8h=6fnp6><4(T>D5T{do`>KIak(DbJiFJ%xz))Qw0>-e&%<XJYVVM;B@$b2kntz^pVT?`}^qx6#ylup^1W-F`ZLim$aNJ$IP?IjQ$Sk7VL+=_dqNcC3FQ`y(FZ8W7q>g(Qlq@RK_8Ud_ZffJ`cwGoj(1Ff5P2R-1-0qv@zRgpS`pTZUr>+>buVl*yRrI8|skIfY8%3=~kUAKYoN?9H0|cR&wgIZt#M03f9)|8)Mc>Lguwv-piKp#$_v_nf%!Q`?urNT3Gg8Gd{a)}akC?ecy(tC4(=IND~_?Hg!*5=HKogaS=aC<u=?)=u<FA$XpAa}#ai8H!Vwn*iX*$2;HaS=A{ZGy@#tzs-%-Ih`dEx?S|VD0M~-y;<nZsTr0SV1@KvIS3r#OYb7GTbKC{wh#qfJRtI<$|z_}J^>XdQP+}&JWGRS+fB4><~8wne3si_RY8mHGahDa*QUe(gUPh}H^%x8>izTs%~%YIWhk^?qCicbt-Vu^TdG#BHc<4~i*4eA%hYH@1v~=gCb!sl4uML+UBhFnSepO`e-V~k%rG}MbV;Uz4+LlVIA7bAGQh3VuB!*a;FD!+<5ZK?({(}C^vj>KDgbXIQzLO0oMV`+E1vN(N&vp^7E2N+aE&;$KoSU8HLJ&{4UGvR>KX5H#XzkMvE&N(*8qWlWS$X!R1$;!Jz|DWBh%2_`5m=eTwW&~PcxS`uS`W)eokRW)3!W0k`1?}9RidN`gncz7fBy<JJWS&d!sk#dhv$9Db*SkPs?Y&io>h01_rAK8q0H92(bDE?=J_+-~H^TGbo8zP19^|-K~JLX*@K2Qzhx;WU8&6U{b0Tu0vo<r+c{;e5x?HB40*h?TD=2@!=zn?ya@l&ZYg;M;L}GltzR3YqvH1b(S^Rl#Z&23Fi~pxb=j@CpadfR{t<n65KWAy5z>N(jnZ#Ex<Mz=_PJatp=KRwRW3E@6j@Q1Dt(XG#aL*O&Ix)9sQbLiEX`d#{{i8a>&plsTYL!3XS-u6vthMf$!odZQZ{*tt>nz%Ljz3T*=&|lj7h~gv1a43!Om(SecAzQZ@SYiinD09iGz6di!)Et9*zq3s#*MEsalzcnPNLt?3Shpskl+2KTlbvR#w$OM}MB?dGRY^Yl)9d4zb4!DIIkn=>z)y#FEa2f{x^5T?zxl~rK4tsV77$qsT*LoBiWDWe9H4Y=b)B|v-F(A!;&K_ozha~@D`wr?whA%Jj{r?$a%(K*8+Jb+X+2iv4@th1R5CCf5rAN}L&MZ3&3h0jT&3#@Ch4POPkx3QlY1lGh8@L+`Y0_LuS%k$C=S}z<s2KmS5?jJ`)e^jXAiG7p-GHk%N-@$q0xG-L07oAOBQEUih(V2QCQ*xCGXmg5S2+`96X$mI}S*cV0ybDtB%?YOp+o(bzC{3-zFskFb7x(;x-&u$+pAFwXIq-~7^kpt<0)@G5(wy`dLJg*(WoCWAohnGp-y`|T?_a7ze&>TDY1oR-5z_{DjYwR583aWajVO}c9nCAsQhaZIr-jqZwb<{DEu!%y0KoL6Wjn(=%2p*U=LtAbn0NQ5vntyO7LH(|Hw@WF91=oxv#ReyT38LbjjK&(rePO(shfh3<QA_7zN~snElE5gkz3v}F~ciwaUW#}a9+ul{fuVfnGFQ7DIwyR34@s0^=Gy+o>qe98aQlE-_0%C@XH3$_vp(a&!Zv4Em3^S8WTo>UFGutdIs6cmFT6qS&n*T+VEdbh8lfjeyxi}CJzoQC;SIR{^?pgi2z{k9M9!vwc?5ExBDYt=&?V_3JVvPk<tJPRRKTxnPBFftzAr2d_@Q~le~Hr!^-9%@|;4xrw?L+hI$m7&xlS0FApqZ_Zs(RKxRl{Z<TBZ{Uu00Q)rs{3ep;?m`ZC~)Q9`)y#Gr<MUwFU0g2@Si><%D5r7^7&$MA7kVEmpJGYXp!yVn=CQYndoQIHCXF`yz^Bhqq)M#xqr&+Xw!}s4TWgIBgrpa`0a)IaFrI7wb`i@>1BW8BqClrt&!%{0X3B42ow7;-ylbfb|&~@yS0K_(H{3|~J^}!vs|FnPs{DZ-FCaf2<F2*nnRz9M@7tQHXqoROsl&ruQ0np_@!=~0h-?Oo=%>7COE;NPE)7O_KNA@XIXvmiXB_g`;(2_y^4-SEYkXS8WLM=tmqlb29mTqz+N<r6p?+-z^4FO;YvVXB<idO&52Yaz3EGAIY<<UF@{KMgEHF8n#A`V8ns<v8JK<Nf+ChN^Jd201T#t3RU_)KB{=AXD`5E2#3tl$7`3oCxmuq7D`Q0N_Kh0aKrx;ir{R_V>jn-#yItXK{MdIXR`qf>pgS>Y2MM(5GN_;fl51<l4}AD63o4m)o=y`9mnVrvMVM{io$4BR`ngp~@J<$f@#oSF+^xO1UR-a}iXe0n8080~IG7D+V7ro#guf(2r&KTdqfBbqS5%|!h1034yt-b1UE<!GK2rq|^q7!Db1VmCa44~>EOPoBfyVoy>XKjn~Bli0gn4~5P5V3Ip4u{`l&Uog<PAx4dgqX!DyC@fGv6X@05dZ7yK!z7(cUiPH*nFuR8AuhG5iN+yO5ldP+sL`{e{N2#ycbLPA{x(gh-#WvTIqT7_R!udYRAZHT+NUvUJ_8@usVxApf7b%$|0CU`D%SnqMVynw-Z8krcE{wo3;Awgpo<1P1I0>?tiMYWK&1<WvBs>2nmS-KvI|xl_y59|5sE2OO_Lx%Fa>1Sii;j8N)P3LSJBi4Ko;VwVp99#|2&~42#uZ&k~u!4gs%z@3WBibB|1$ywtkXL#fg=u3<ts;<L<I_iXs3;9xaI(z-Ne+?&q@&x<Z>0GX;3WjjAV`NTle#KQyRs+o4478xL3t9f{kzn0M!zW*T7hdK0cQ>%;`OtQ*=1?*$jkT?}p>=V-&{61ej+9frAmM4h87inGhWnF~&&!93nxo3a%TNj9W|(CoJX(H-K^hsj6tA{f`G53w%V15Y0ohoO3k>mU(z{%0Dt@3;c@I9OyH@0oP#LtXS9Anc8`Zi?9mqQW3uKr+=DWIA7XZwheWYB#C>Y}l>!OqD~Y9}NOZhc0VsgyCh+q?;|wQUL9dCRPB7x?EaQyE)1%W6*>Y*%c3e;qB-{Aw4W}-G-<#@<Y7k1uwJ<h|XtgoxU0Xf~d-BZPw-?Li8!_s`0)xgNRNeApefwqKC}kiaA{5gk;?qFRKw`svxa7ilS`^t=1AvT0;Kkzzo6&$6NgJrYANExx;QH@KIc;9bNY|jwmJlYC(}g6z_8Fmpmg-(}3drppU3R>l-r((;1)Fvm!oZ=mQMBLM77OQ(?baJk0^;kkDzT7s0?gOw$h~xBs*QKG*q&54Eat+?M~qI%6-)%tFlgCK?Sf#7%U?M*f>$Fw?Pch&0AH`9;{1biSx#Q&pr2KQ~+gppr&L-jL)_3Iv?x8?s5Jq(%WF1E-Mr*}RV8ocPq&YSM(g0FG@<jBosLK%9ISQrh7}4|`aqN0QjvU6qba9cEdkm7swSHofo#ikHBTJ3=?)ijZK+jf)n2Ke8&;prC9}N74EgFw7V(9<UqYf@<i3&X>0T7^<HR9v_}JhmsKC{xFs4e>cds+Qn$LyIgzYDbRtZ)chwEbs<z}1&9&ZUD|GhU-ItwrvJ0x**>j@3-t4LK@z{DdWzavSgu#VOA(u@5!uN+!l7VGR72uDlOw&$Mgw^T!`FdmLyvOjI|2jjjeC&;$C>=^ZsER90ie85tbJA279O)lxnD*EFfk<+>*ruqGK^vOST`SDzmx8)DDmM_(6$q1#|crV!{Vy517A})b-sJu?HJ7j!1H@PeT%~kbaP;OA->MT=xO5}V&7}9N)rUv7FyPJ$Z4b{n!%zcaW~sH<){{|)+FFA_yvxts`0Z(@=StcCP;i0p51Bs$a`eVdwk{ue%&Hva!~0>qaO*vdZN?Qti!-n^3qN1ONtI2L@p+^KD0#E6oyLZvxM6MKN^kI!7>%PMEklpK<yS<)ppSHrf8psX)^nak<DwMZrfm;Ln)g<5OF68fNCw0f(DX7*e2M&Z2l!*;&!o7Kt-35<K$B`Yvxi18)(t`gz%*~kngM;9YIo2uXGthdcMabRy4ULg~1`+4%0%pYPaoPY?%ffiAuSsnr)I73I#-HeG1Z^__mk*`j$H=Vw00;R`vVCJt)vbJ~TVm1ixH}Ds`Yp;S|l#ckLx{lHikO*h=C9c=Cj6|Mo)46Ttkcj9;Q|&$*t+aX^#ywT;*ajZ@Vmx)S3~jG#Vqys)fSM7CiIr-LbpaCwv(n1X8Q4rkl+w!+Is=BT8fxb$KHV=xJcJyK@}R|#nE9fi_ust!b=E+RkM`uuOKqoA?k0Syl^$x148Bhsd$zaI;m>bNTGL6m!{F#XvYr^0q&%_gAn9<NHII}4kqu2d8sB>wFE$t*O+A;^8skN`!2n@2sIOX{xjJS?`U_3_WyF+9q}_o^QyV!G#6H-&GK7c2KQ`#0&F7jk2)=aA(A{T{zU*+%8Q9sUEjvY?n%35&5E&^EzNP#a<|zXqlV4!UEEuJra}!WlgNmyOC(Kc*;l8gH0e{s7H6bE{kxf9JPJIV=8`M~nu^e_8@?551DEkug&Cu!IEbL9GJ@tew)Q5w!CR*(1<-BvM%T0`?rnc$EDtAK!0fPBn`}Z^!ErYYlosgIQwn00YZ8z@PGqYX_TluS=OJnx1p${j_ZOr%Ebq9@~5RF0AvGR5Op!q2G>yX6#)Gh)lhrtd;_OpPNcF0`aMj7KT%+iZtsh;}@xkT)xD1Jio(_7-%tNV#3+I>ahw{SP27`ti!FZo54CPjte#15L2I&RnlS7wKZiE2Q@R`0MIm)Y9(j+u%;gJa^j%M>Cyolp}JZF6oq4KUT}QlXm%GBO;MqgBr2-#*+8`|98&DFKa+}yd+&GPDsU|<YS`<y883*oLAV_911!mN73LPx8;EbA9>>;h<$1*h9op?mxWAV7eN>SwqCle&TlNntvZFeGhqWwQ3^MBFMn1((5cNv54SZfeM1-Txg}bu<P)5^24(&aOJ<w=G^MBr9kE*t7lOr+6+O%;f-Y*@KT*Nlw$_KVI#kjF@W5}Yj-u9BZsa>P}<d!C`_MA8diH6J)-=JFRj*K-enc!+gg!VMe8N~=10pa@<3qv5;;qi4Ry%iddJcwDd({$EYVDn1bKH}g|lFOkFqNn@|r0Z#z^<uC9Q#y`I5%=dF^5o{aL1HgY_LLHGk(&^+W#D!bcMGKJaVL#6sSR>9n?+&dkVf?Of)2b!qHAT{C#unb0!*$X?<M72IRKMYw6I+^CG@!UhOHLc$dh;TV)6!$e=x621@4nn5?3+n<{M+Vvs2`#{Cvp5r2~K1qUJ9+S40yT79^D^lT}LC2AIjDqc#%o@j3R=LK)ub&ubL_VQS*N^*CK|9bgjmt)5fD=#GtNY`1K)E~T<veglzT3ka8^2rO3>q#Tj-UEan7usPgX1_qIM_PyX3un*;cgbQN@$QA|wShASBa?w@2V#m5lVI@Jk?>NzP+Di>XH0#(CW`S0DgVBrkp;i5+f)~PK2TQ4m4&=0)QZPh)xuhr68E*zDEsA+(AzsXW(#`zmYgv3mSj2BFDO%bK7MXj26XjfLe~x7}Z>KqCs<J7l<7#3!X9WOL9t1mvAodIp6)Wf@Us2H>aX7Z{;g%>ON|$!1bc^TJ-~@1jh6WD99e}>D$<wM>rNoN?7svgzvA>8T0ffKY@7Y0|4VAnHK~xu`$Jk&=^=$(R6+GhnpD*+fVI=P9jUPysqB*4h&}KQ5YUn=adeji&KM^gpF=iqndAQi0XQ9__725BR@a0i8wm}ecW-A7=$C~+&BhV-4tiRe*rRDaZ+Tw?7?4=~L?G4?GB;MS33rfqShHs;Jw7?do!Z%N$DU*bwl<#!C_vr0WD40Xu&ygsP>1Ci-a0A-_!=i96f%Oo(EY0yd8pBR8M(<(QVh`Y=$mA<4V96PSkfy5y9`;pG%r%-aQ(GcdrVz_ED~UN(=PSPq4r}{-Sl12`gU|K?QT=0U=U3Rt6FOg1SmBYgqX90X%HQJGvbi4^&9vr-!w<*Y9eXky&9x3NqKnzW)0Hsb?J2Q0evKCqe7%XTKwSZD*bg-yan1e9UtD`z2U6)oiIB<C+$aY|I%Cdr5YpIaS~Rjbo&LNOu4T5$u`LBfpu_DuEup$ZoLWFzNITvl#w`6q=%9)Nm2b14On+t7{Sg4krXM==u9uL=P)mA;(;e%bB4pze!&5Dckp}y&Q&MU~eN{ZLmMxY|jWLs5ahuVxTe8?3Bv)RkXtdtE7ZZyIPP2rxFM%}XP&Ix8RZwxw6$TPzCN^mB6w`$2v@H9?7x>j5_t_cyD4BJkr=^v|C^3gb6)%ai!OD}8K~D2?lP+V@QpzkLzpVV4scPbW0CCL%<qd}mceqWU_1%Gkl)3#}dCcy6;_abkf*hGKvBB%D>n1c0*FLOJ)hZ)QGk5mZ;A=$R{C$J_Ed=nso^K32^4v=WOfP=ju#tqke@MqhWay|DAqJ97{}vRt^y6Y6v&GpR9G?}2B+~HuMT1e?;`0?G&*wl*VnG~6osb1&z<Q;tU>IK8u^q!RauumA2BbFrHZTJ<*mR15q@bW$Ex~>TA(cv4s>sQrt=}U7D%~ao7tqWT&}uikP+ZB|4Zy@i3^1vS{--#nX`P`lhHC^CaG<u@g{S>{Durl*)(|0rXwK#%Zn=&ExbmM4d9$-k*JwQ3s%W)1TYZ}HJpK9=T;e+Jxl_-<s=meAEPdm}00l#lBX<hGby;AVsNEB#K6ii_Nx_?gR*Nmyx639sTvjqf9OUH&<OoBhSjB)`VZyy&*KiX`#b%w`D%*ZB$d7HniOs->sL-tqav$ne{>p14=4q)NH<hD`Zhy-VEU3|R{()a`Usf)?$F}R~@xeYneXr=JQ?->wCGdWq_JXzDY3{Y0+%~IIxn}25d&>zAlljJ9#f}()okbf<oTQaM|CdGjcKL<_Hu~=ZniU186&X202a%ruqmbYSn6fPYsHl$R@vucVo>%#75^#ohpM^3v+^o63XE+V<6D#6&OT?52T<`s^gi~H$0hUsgRC@dz@Q_gX_%$P;KJd~iypdH)DW_QoW{>VJFhJO&X@>V8iob4<W#a$~?D||y@=x>2N3nDzYUXHYvzTE&Wsm&S-PPQI^nM*SMP@&rCAiG#a$l32xo?vZ6I_Rt0}x@QZvYDKXm!9B?unt8F8)P0$4=3oesC>J_+R&6moR!JToNSzP_*6BUVJlvK`seN{+(VU$G6G8@qz8zc$f9M8hO8)Uwqp@A*FxHoZsut@!!2^cW4P<Qv5z7RR@^zr0pPi&Jm&G+k#TNTC==e;T6h|{|(7GHc>OkzdSLaam$%#4Sxw`jp#+zT0!O)!kOqh@I4rNtcvD#R9W&KOSwU9*0qDKV|k4`QDIF9hIYo$MfQYIgu#PWN<90ycs@i#)BD%itis+^>Xfg83&n$w1kDV@???+E+@$Mlc;!5Uv6#m#hDSt{iXRga`eJXG1NQYCJUoqrEc2z{0=X7k1|uR#(7Kx?@L)JxP6Z9_eF3)5;NrnJc7)p4%Q}mFMH|A{5FFlL%Zv<9+^7Pjpz&Qg;bq(-`%bNgLWya9eZt&W36h9!+Nlk;jU!06A4)8;sV{DPNpkTv+TsP?s!m78VU{$bSgIQ_#@(x7*U+qBd@5G-J6YIyxE#0geY*XuT7kaN`mhU)3FWK~tL&0gp8>nB-og0};(HlWCmmBT9f!pK;-{d_)=C&4zs@Jw81BCbE>){U;Od36`V&F7T*;2)s%+SZgtJHNK+sgO&~Gx(K;%#d<+22+*Eduz+v+Y~mX0PN?%vEX*7(-#mZgk&Nwl$lK1jb^7Q*@x))|!a^o>}3C0#+e%^StXO>FPI#7j+H@`GZy<&j^iQKSlT)n;X~C(w~|gLm!x0jch$UsZ|xu@V#tc`mCE5LW|!#`g&QubB_4J`&T<n?~0z{^C*{C=TQbdFFK02h1kXI7Mx7PHqKRpl@=Y-l<5MQSeIz9lI$MZIYQK+ZA>s$bodK`{K0c@={5TlaJGUFa|dD)JR(fPcKU*MI_^Cgag<EbRz(O;#5pq6&b18efd36SEq==0z4tlcDzY_h>7M+@PJj2Y@|+EUdHnMBjs!BgdB?m%X30k@M0Dy!CMi@dSBISh|85NNWu7mOms4LCn_WzS#qa_OSq1w-`$j<rL2;e%igov1jc1+lK&)>bZ@~8Fa;~_e&h|WCCEUP7}jWx`&t!VOd-{_xH=3w=T{U_XX<E^Zd^`vtS#SDWoOqVmIKFJLv@S7Y_Afh?X1N!K9xAqkhZ~E5-CD-9>ojt1ZaSU(bQP(fncL{?W{kRL3MkpFpbk*mpZb?!VjW9@rrDC)0^3g3E8huzqZ0hTr~5Nf|uzYkZlP0aATjD{xz5Fb8kIY0@Qli=co!1d2n2^PW94VG6ZAGaDg?+ztMTmBe8B<sgR*jf~-bJWwFZj@|LFCBu9qQ?BjLN_6A^z)tCLVUnN&C$4}5ovvdd2n~!;Lp4>XQ>o&|@VZIb;>Y*tkXgTdzFanTN^rAOyW3>}kF(smd31VM*wTV98o-0s$$h~v`Y~73Wmq9{YcJlH=yEWhUR8Ac5)`Fd4^B(s>8ax%TF)}&etTm8h-@$ulq8^M5ey&pjH;(moGr%}3-veEC>X1b47@p&Qha5pJUyqrvvjmm<$*DIeD%4$h^OC$dW4E~PjAn$y0F)5fC2)+((36?E?1$j&M)R!?82(=PsL>@L+z8yO^$7;oxjvB%rSYUq>Ep1OC#{F81wEJ<`9Q-OGZ8$NO=zK@2UsgD3o^+v+%Bm#|9AIl04wZ>iHfs@6l+4yHoyjtgGCZO_y{b<Qry%C=o9yWlkp=IxLHTsm`a+0hSRk0=$4R8AREX82e@Kzf21vAOroQldqhkMHvW|vLz49j{sFN~lH-3q1ys}a8kw;j_5%;)$pY2{H6EPf&aEdf8xd6<$GKVs9ZOZsRFiotD3{rWH*~0!F%<I+8Cav#eb>$9rZmQrJWiRBv_UixlDACHXf|H3co%bbic5`cZWZ(!(<!2{AdQ8BJh?<xAc*puN9?v0beC*Yjav*sXdcvJ0NW;|f@r@?*mJrkY%h|fU(JSMmS$+7e8r|h2;B@4Lwu{Cd%YYMJfP65tdLy$Ml3mrOM?RWdr*LeljQ@RCl8pY?$0MWGoMwy5M5)ERfS<CO*M-m+(O^J&e}v+Lnt+VoeW}gL%Q5F3_EyzyjO#m;GRDrtD=WBLYv=0#0XEIO4~A`07eLSlqh!`<~M(mDQsau-U0{>X#jOXSs}xoJl~c_|D_~4%Q43qXTcX>;`T*YsA4TmHU|M-5KGzN6Sj<1^+V~*V<gDB3!Pw0^8Pa}=K&K!57ZQ>D!y8M$<^CP2V*eDW7syO>0=zf5>!qEl<zjWuw`;QS=3#Gr8DfcJJTw;HQIVwn*u*+?yG~DpdnLwF~;XMK3@I@e*HdTQs6gx4m(gNi>{&uHLb0El)ui(eN+n6qLE}CJRLCoI%owE&@HgHxYskO-VjJCn`}C{ye8G*G~-x-xg?b(KkXVyE-viyQCp9uxd{f;gzw+mET|z|I~{eXXgkOcz}zrZa)~D_IwDBWIXS;?dj4+*$(lE1Y=RLYlh9-7TD7uN`8lqMhjDRRdde1l3L*OryG+nW=?L|3oi&v+u_;-sXPd@jqzCO3q|raW*$Mh<RTP3jK61o%L?9sy41=P|mj9%vZS+y`5&0TgdUgJK<Wc~}_cwMg;vKR4GUh-v9g@Hkf%T%Lt**WYyujaIiS)xHn<hgZk&-oM(HC2-T%{H_A``2B$GZI@PtF*8epUK|WFmR_ZM8N}oytOx)uA%znh4!xYYXpJ3+WUiMSKjPxcnb!sy3eO^HERc)`-w$SD+{G$Z1W#_Eh8QOZQ%k>?s#>v=CNUNr`!}lt0z_bE$#Tk39cU6GSW_N|bw}n<h2uLl}{jEEQ}<k&Z=<F+5-D@SOtMYWu`7sNK{GPQliKjlzuj+0MR7`(h%Lr<KjJT`)^EtfUSSD_?~w#zRr@E1|s<5}x)334`5J54{e>@)Ox*E)>)#p(a|Y0Af2Kh5QP-Wj#Szj{DF$9~%He9){8l=1?&2|DnJF>cN&mb|-^0>b7qJjD$E3BHrRU=0+it-xWN8z0W$#)VQ0t;b5xSqAWN>nS!+k(5fs@YWb|@2x3fHSf7T*#e@5t<&+9>KsU%8`b%p$En)kgi_%TB&SPs92IOx3r_QK0wX<i<r3^OCha6%-R7xjb2^2=*c1EGp0Bf3(`a{N9Sd^)Wh5`EedJqL#g%_<}5HU;a1$oMZWsMg)Qu=T9v^#F5vaTCAB6D3*g?55M=GJyWR_0Jc^fe1qF@>C$mQD(%#l&}+aVU#!8PB;#7uB#aD!H}@utaik3`8@VCxapYKATP*oEls(>>5nbw^U-T=*uI4aOTS}ilT&iDko7g**?dCWE@cht2DM_t9c{B*n$^Kg2zmx`&ty!VR=hj49bC6#Ez$rR3^xwd+^cL=2qYqgTh3ZMHb=BzHnUjUoNN^VyAuD#n;FNB>AHqW)oPyZyaXRyn-!B^V-7<=9m+1mXp-V>^7}JqCd$v8uO}FpG>qVhQ1%9%R3<u((4$(V}e2(dvcE2QZ-s-4<+BID1m<Ps;G{+u!%3$mZ?j8m8Ox$aNg*JZv^2PVRR3b?6KS9Q>fIOj#N>Fl!&_wd<68_Vv5Jf>>LI+hunJM9yeIJ`m)T1Wo5b){Br`whC6*|M3)G9e-Z3bGD4v-M>ftb82IHF3gsq2=sct?T7dQA8DBZN1OGlTQXXVa(JO)v%DBxz)1Kth$Hot7z^G_iO8e<M<Iicc25Pn;CGK0K&0N5R+nsUJW4Rv{=A09u@$`}?W+b@E8$ft%$dVr3_3JIeN(yBs8vAoMvXMXEF23dDdamN_G5#t+nng@5txZ=GUTvoamTDDWf}Zz{ks&m^p-`J<8a|*yywy^R5Xr+<aLB<MM1cu})-;t$oPr*UWig(HwalbOA^Mr-j!n6R@_uT)FZ8L+d-mJXFvM59yl<CIG#huRgx_=CKKgB{BTnQDCAdYpjg=i-&t=`qXWr*GE_{Mi4%%bg*>WMXUHVz6^+N^EP7_Blep~qTz&{eM4=iH97U1iELKc6HSw~IsJs+R6M7`t((Ay|Dvg#;1^O}D$W@g&1o&Bn7T+<6BmrO^kw#)y(VtY3$)`yBvJ~j&O;D!yI#~lDSKV!Uvioz_6LxEX!9$~8oO8%&y;taBM8t34*k#L6SQ-=Bp#0#8mv*TY-DZK7_QZM5%p|IpcqH12x&u~#y8roc_+?B2Se3KAjnw)WTjo>{vE8HH0Gr4-VD`&#E$V@^`a2Gr|0Dhu9(AsJ^V6v_<L?j15u!`XVE%+CO8qigGDuxYH-=n?+_)!@I8x%w79UnAJ(nM$!2$)e%_Pz|!5l?Q=n0&sI8y|>J`WGq)FT{!6eTVinY2F-T2R>v=sRVQJBSh<KdvXmXLyWUx*sERZT8Z3+L1x=6<qCbFUv>Ksknv_b^gYI9JsGK$vYU5~;r;K23+uYi>!Je~%sin=rXekeW@$|cWe{=q4+h2n7J;;OuE^>3plvNQ3)MCqyGo?z3#X@xWgQ#ixLZJ5&#IX(k3i0DlJgpx&wACnK$%O!KNi8HYKCz`0j^5HsMbVFz7`d1;iUkE&k7Px<LqSzQF*kdtV}oK0S5=_I0wdTMIyJ5H+X6%DhoqF1pG>jxeP$72AiKIq+crM#w<E6sYcxAxv8vLJh(?>m^binSp^9Req>@tUwl8VrT`kyR}>qeq~IDV+DnDozk?;L;6ow->MBW;@Vw(ylKxtw5S*yu8;&5b(%)DvbHH4-!2Y1p2|dcK+4Cjuk~o0lD>oEtnEYz-%D@Q92)eUdKdTu`kE9%%h$c2nSMP&yYA!<832)4STWzwDjdGF!0go&?U?A_{;Hw|kh@b1vj>49~EJUG6<jnrdbmY!HQ{=~g{a>Q&VQSKOl1iX!&t3eUK!wv4f*>I4u`z7g4@aKYds{XRK?~Nb-p7K+kF6!j-mMBw(nD_eJq>$e38(iE^{KuZc&Ys$Y1O#5zyLMUU--Gjl8G!j4!LbvOo*b0*D-2Q)Uc|m=Fto6S+1yLbbTMI!)$qLsiXJ|O8&@*rm|*dnw|V+;+qx@&|N7O*!BAScn)B}3gfg&FkTZiH;GA5;F1dnn{@D4ZI3-u`QSqt@)Q$3L$2bYj^FX}fQ$SbZ*^3c8iPTiiS22lR<RP<nKc=N^3sW;W+O+~OT#6{*XKy2Y&gP6I53!)&=SQter2u6gLe68Mn5}K5i4e)tiaNRkaByy6fkj8Htra~SdeeVQHI`fyVv%rkPue#rYwP(o8}=Fkm8Z<pe_-XHO`C{Q_}oQ9r{@bdK=<wn#=#!7q{n%EB0*#iRLI>g+J;TEw832`@*w2OI8jf7*ntNwn4MopA$nwSg4lre`GM0aF1ac&iOpP9+I*IZ6Rojv}%A^Uz7l2z2Gbh$|C+O^X`uK`2gaqY;x=pLqV%6!Nv*)3Kt$_Z5r_rfBS59$Ko35iZ+msUW<3^U;ray4IDF4S*z{>y-Of(T@FtQ1m3Dr$Ym=ZS`Pb_;)0{3Cg^_xrr`gkbPr>ff|h7N06OGxIC*svTVhp+axk3~&`GeP*n{dceDj&g!RZYQ7IR9*EkK#Go{G0bk?`mhPn8nwc~h&m{Ia1lglkWrT=8d;--k)hr*pWp@j#D+)7+I?s3|AH9wm2Kb<4-?xSdYzP~a0ifMXyr^n1Nj`oJzu7b^45=~>-_fD|1<DLt96IX1<Cwi-C+d~%gPJ1qO$oq$ICgg(~De#Ra#1q3O906ClIH=Vk0-zSKte+9F(7{+p$Q<20?{fv(+PWs#!P_&wtP!#oeNmwwoh_sK3aoq{)t(|Ram%RiZi0E=oET6a@r%)h*ugMF9q4|FmRtvim)XR}7xfJ^C?~YgF4FEtbiui)`f-&`P19cZ#Vy+C%%GXv2E*!`_yu5`EN&*DZUgD-5u-WPCR}JWvRvcJ$K@^t;Cu5QK`jpqdeG*v5rHwszM?k4&#2QFStT3!z>g5I-7XYH=p$d?D*46OX;bzU)wiFcfZOi|%UT9<jX3rrJRH(wwz6$9VN^Y7&Y?L7KIIazYeR^e*MM|B9_A&$URFZqH-@+;%>l<Er&p6>yeC06Pw^DP(FNuK8KWg`y4T5+JiyY@YsY%D)wts;Vc(k3>FhL@wWJc@_#9%E(ZdOsiC0h>2=sROL+`H1LDFlz(T}*`01!UfI7Dkp7Aca-8s*H(U7RQ0LrYgt2h>6*qj9g=c-%{ak-*7xw)d#+sZp7wX-FSInQ`?Wc0-ubNgMIJ^YKvc_AsWzVM0X_6xCd>wi1$yVvwu~V>|Ux`(Q(RhfmI?(j){t7M&A+q7=#Qgz2TobP<jsNN=K_*_Uvlr*>wfhq*0R%GwJgE!>G~~z(uHX6U*<SrA8%FdCoP+H{RvLD#`eRI%Y^Z`+o;*o2aB2imkwrjr44YDJGVx4YU3)T$=<|5@gAsT-d(-R_p{bXPO_2{X=P(ESCx17TkuZ%B;CT{RTZ_Y%noE5=og=W=XCNWOB6O82ub<VFrE)ge%{yHLD~~;M&Mcy&+x0U1hR{_Q;13$&uE-TaA068N!?1uxf-SUw2iM=BAc8^BC!>c(-aXxsnzqo9k*Jbd`;3;5fJe$|rU?@QkC)#IHd6VBL*94K4j_fKXc7S#ErBEQ2bkR`tz*2H(#CFxC{d*aB!=e<?XhtVvpV;2Hw3%?9h51fD9LQnt*5Xa#w}phVRGgoMU`BH+d_@qrTg{K!|J44knuaLdxAc<BW8{I4Bzg`jW5P21<``oHjbPy`z3GIF9il`wg8ZlHYYTvskPa5Di8;-T*r>G_Wa?-pkr*d@T1@ck;dS(h+?hVXO=$-&RjB|z#!fYUnEAU5D~i~4@h9y|e;#>=j-^@s{K*CE<uZ%WjWH)TRrHB%jxfo@bgFfiw`?+gnKbYjyyXjvU+-Kx&xDJ{zK#R3Yi(E$#*as(B8BDT2~69#Ic|FR`-XJ47*?D2PFC6!Q)%WqA=up&%ISajjb_wW3t(Me8ViPY|47R(2GMEFjpG;IY1cq&zNr$&Ai&G)vJwE1N_A4bmg8D*}$k#RH$cC4qSHUp}JBEKx!aY!4}ijk8_I<1Akflid_HjoW9j08YfG8916fI?m(#AyP0Ty0<d1Sm;Fk0;wa=#`v&NA!KNnxO(eegOcXaureJE$ed}iu~QnaS?GuR*U((BfDOUXfs<mVx(m9(;bt&;Cua$`~^f^{cF%dP=vCr3zEO{jHXvg7jt}YTx;SKkPgfm#QjZJ3cDe?jpRg_n8bAvu)Nhgc60n$2`ic1SY+jfU&_bL;&cwS7rz(M0CeI%4k9lPManz?IgxOJCZk~T;Bp2QIW<?-(&gy-`f3SU#_s?|bF0`^7K7_lv%XIbHZ5ev??(n{C>Yb`J+P^X!W{|w9%6)_oO4acR_dfAN~=+)W;U+E$SR6u>TlA4!3Bi`oVw8t{<My9tL|ii>LTvX$$%OGB`D({_j&Wr34kH+X14zNNESkYNS*o03eq|x^#Qi#@TawX!an4a2I%ycVu+!wRvMx<zX&pr+Txm|wcWIxrbUa0QHM~?#g;58?#LuA#pgn-Cs~I46a?s(FhI|TEo1e!flaaN=&h!@*!RJ%w1qkUro?m(DAVL-K3%y=EIfsh^Z53=U%0530biu>hFi`VO-g>!k+Y4wVe;AG<AdtEQrS_?ySDuXfuf7v?kxb>q(zQl9U~~jqcr+NzjwDb{4|3xX(-wyNvN$?TC-Y;1X)2HPSNfq^DI$2ejeeRNe6H$&5sVHuAL?}LRq8f40MDw)`WckRQ#~XktLVw%?oh&nr_&-3LLwh3CdM;;EwhAFs-ls&LwZAcYkKI8CIjabVH~ui3&0|gf$tvg_vL++B9Jj=0n;3{;g*95!WMG%^{q_-G^N&0|1DG=uzom+4#l<t{MB59WLF$j-i=lCl!uC1><xnOk;p<mY3~cDNqDWNh11zN3mMcM|vPRa7=M4F<}e4jmZo^prwR34ua_5v>6%+kml1OM7rahGCpfMFMeR*?9raByPh(!i*}451{2H;#>eVcn3s=fi7F2r4ad^34Q1&oEU4J!@*+b~JshQkvqZ%k8p1uaA4+YhoEJw(`UYQnOXg!J?!<mbdha=M33w1~I9v*bAeK$arQ#Ur`J(^jT)8-rho&ffO2Ny%9_?WL*N$u07`PV6m-`VP!p#E+VGD*DEt~uR#dXo7?4o(5naAq)M`%?|bF^w^`CQtNLt&G_qOR_~_@3w%%4D1L62F%k;p0d|SZH|cu*kBoJ2RW7@XI5<n%h?jY8SW^@1u4i7mu8nV1#!J2#(RAuzGn!pghJ6u|bKrb$dh!o^V508RqYCPUok%z}lo#qL1$%)ul})1g;#4+N3;gqf#_Y=dEQEA@V|8TO3{v4q|*Xa<g&@+d00FPeN<&_8PCBE?x|%>O;}Y8*%X%ixHuQxk_b0-;oE3La;rXiMlGWIRlQKlfBV`=aJ$}5;(q++s?MguZmXnJ<qS@@dJLI(j4yiU+C0TykECY5`r)&p^<(Li2;}?Vs-5p;(*O=G@akuf+%mp&nvO#<f}9sTL2oVc)PUAHH)}a4(ns03STB965hhU*_Lyv_9(u9X%kV=50HESDA}C-r_HAR*F_mUieXRm35epdKS7(2qPe)0?uZXJ_)oq)nmQxCvcSgN%BwX3T;eKtwDm47-Cbk!W_Rgp+8tT#eZr?+;Y<fRQ&}=0!Ui6Xf(t)8K30(>#Zg#;5vr1ItS{IB>fY?=@%m+A`%r879)TdUk34~Bm6A(i7D~6j+e-s%=+Udw#D}ptK-nc@32;L=8M4gq17PPtca-rwH&aIZEuvpQHlkQV7%^2)+!~?Kd@^LlAV(+`cahKJSOH$9a2bm>Q3)Gllo`)r0Kaz)g7f-ubXVx|EXfc>ImRa$Jgj99aQ^&0&D3p8z8S__uT%z2fbw%)`h+Hdq<ffg;I|Eeb_qlVNn1sl%?1CoX?V<<jtgR5hQ{MfgG(pnp1y^H!m=-_`3yeBWwavYG9#r;&@nq1#S$QN`)W_y$ZL$SXhpWmfroJHs`NUaPf~+ia#H%r+AEYdP_>0(yyf590sPu&rSvdy3>S~C>Wuh)VY<Ab>{qw%vL^O_6#xcAkrJW#Ou#p_EpVk9%Ag`8SKROqD$f&1jb}$AjZ-@oRTM5arZ8{{JO#&!GU^pBu!A^7vUWN=lSWvg=vUqjhT>YR4iE@t)}`8!i$PBSRQKXuqXd4+*HPiN$jkVQnCsHd_B2p1X(L>hlm3HE(~xm!{zb*Cw@VsO58DibLi8DM7%bL-f!Mxt{|7m-=sVnXa+b^O!e&~|EBz9Li2nsv3;2RuGL~0*(uoA7*BOtH1+#|tGW|JsPpjA&pF76L+0pwQE^c-h+F;0#>xvY(EqGTkRT{-<ih1CN2^pz@!9{)GWN;sZ<d%;>@|FQk#N^nGZCMjMtL-~i?4Wtxe*@1%!vGxh@_a@Di1Ggj?d^=k&8V*$aA(PdXlHmUL5|<cfVN?s*z(u4QLbu%+gA3qQdVzKj&GJ#<5qQ1RVsB|N5K#^*BD_m$>ZB~onbB6C=hp0i!gGO+j?wzd|)sWe@bb(u8|onuPG4Wx76s3<c;w)XTwlb-;KIyiW&Ta?^Cf5%W@O#AN42$$fLkDA#W+4Aq9f$m-A7JD19Ger*ou-3fnj|wtue8hU~D!ff7T2Gfcu;-n~a*VA^@KXLQLoXEDSg=B*CjPwSN^hA10k57@Wr1wt<M<9&Tc4JPBD^nUd*a|5y24xpKNd@ms=x(6y6ykkNL132>LcoG<(`xF2C^3#RnrhML+3N#SKcYr?18wSSk)`}tsbO{K@A75})KR)b6^3S(%hx~(bWRrp)CqNxnBJ4~NZPS<g?@qU*LU2Ld6fph?)q{Zz5n-+@>YqxgOSc(xIq2c7Yws8!K>1yFk1p&&B6AnndfVpR<ypzx;<b>(8jLgPYTi}@ggx-q;m#O4dUm+Kvb%CbZ^Xpq4Y`vjGh9-CiVrbZFjFT_K5lV99-{^9X|g)-dj93%t@C7U3R(|zTy_*R@!rm+MK+8_bN35s^iI<d;FA_|;|=W}L+}Z+xtej?V(cSnKkl*({L*5bQ6dpfA2htao^#C&QkcGpzbyKv&lOy+P=bUA{b6ByF~ddpeCEMkzcb!zHkg@>&L%RrKQ$Cwbuw;}XNL1xOWw}ta7=ps*5=;4I*}mh1y<z1Sd7bTzVwV}x7un@4V%QdVvVuR<D}D0wEZ_+5Vqa>X7#?z>-Njl<#!kl%K>NcZe0hc=GZ3HMq<77_4S9Nl$d4DpXsL&QFsL6uEha!4AB5s#stq3Oymi265DND!a;lRK(~YD!d&-Q?8Q$ZoXQTC37)bIiGsE2?B--+MaV1Vg6(x0coOsLX>sys8rAv0eC+?2fvT}V7^tq{-C{eFf^?V7-Z4y_btUt=C=ci>%7H)dWN>VKQGzr=xDG_5t^<ky&%U)Llh&Uq+>erM!=o{xdqP)~{6@?akbz=I#4kGJ_vnsrdmNaFlmGM;u!{$s2Ba!iQd;5zVXq*Q0CbK->@_J|>D;XOl5w8pWQ(si<v6iKWCN^B4|Pt<jjOiE<kyfGG}}?vwV8>RX58i8H%x}y=CDLBSGhyE#*h60Pwe_szj%dEUOifd`6<A<B9o}kP1R3CuT<q%YmoZ-e|M#?z=^Q96E#ieD?crka@@6?;LQ=cm$muo+G#)1_+L6wfp)H+qW1y5;vM5uX^;hc2#q7QTP6lQ(0&;2Uf0@M6}@7#EQPop!b=is1*UKk((@(is~|WXRpE(|AD9?V@NSl!>=>h7JB1%O2z3Rn?8-&wUGbM^gLba7n6VF4Y^(m6h5|3smr4uvecE+|E|C4on|UlTI>qd&{0^gk8l+!wC&Q*Mv%-%XUm^kuH1A;nZlxKX{6+gvN*kx)!oxzOnXax9A=Ha6GswEYs(_;zy0V&q$P|ubt4m-$F0R|`pRga`*mjMSY6MEr5a|C>-0Vj~rCB;&_r)u9ZakxVGM01tH0?fwzTR$%!Pjs781|kAl{7GA=v5%d&&Fgtw<=HjSZCR$2d%Bx0E*cFkR(Bndj4$3TouyW@hiTHtzs0@KJjh)g7An8JNGk-x}&~sGG(*jm!cm-v1Q+%j{)bZM}wFHM_CrEf)!4JGd1jI3U&+}&k0Jf{W+qgDwU$ZMIU)c693pAV_bCmC;QU&!@d8V-$v)bImlaKs^>Y1o*z(oDmSijmUN;1)YixU7*8?5CbwVosTfr+*FhW5QZaUYB^jon^P^E4bjfnX@gqy;Kp|f3O#Z{8`h!C@ii;rNpI7+=C+My^1&DN7wy1F!T}{@~Tf3;EW0ocFgF+_AS$t&(bTUZ+vTnbq#M=ts`|_!)IVy^y%L<_L01XR7DY0a3vI!fmhg#C9L<#ZTuud7|4^W<WV+o1*!jde}KG=20xZYnlkC*OIEX39jqeGzHYV*wu0k&zw5ZbOz$)jGOz*wkl;sB38K3y<~31_BOA5^CVt&QN=P`C{SgwC&QWf=SeQL%syDw?8~4m0!`R-c!!eMDam<RHZN)iIUjSmr0KyjEGuwN0gC<tkD(X~(<y_Og`)?h>i4z~pMKRS)U=GM05)tyI7lm3@|2C=Hz%V$g(bStNi6J|Wov;O#k@9DfCN;i#IO?qOGT01p`eN?jM5h(cWtvoyf~0Z{gXaf`VqSPvXWD@seH;}$O2XVG7FSTy{o$dpAFqffG5H#6Xdw+*CzMC;(iJ=Tk0aVDIwY1E)U410?QNkvl{p=&30`kKxtLpKH|#1gu7h$?23zu_(1Pf8vz->2W)aMfPoTsbOWV;gq>#I6~`qc$f59g&;|-HS7y65erRO%=lBhlbU+)B#XTZ8)5fujIE^`{CQd7x=amlP)v2`yYDPR^L;JUMVloo1ZTdz|r(}ZGq~HC707lvi(;`$ZCkVzk2f#R#~GU&uV0fhi~`oEV|@XOb53<nUB-az?4(z<F$u7n{Tkk5gMff&Tum2KTyU(g%F<~h2n%_jb=g9_+co~MUk7QB;4bHweF&H+bgAlk43G~_VzZ#v`Ct*8MWYiFq5$84(5KxSd0x)`i5-wMmac^M->YsFy!@yh!<`i8Z`+#m0JP2Jd$fdXu^UL2}5XFM(?VXm?xT?EpdTZa})wpD#ZF13(W5qNUlQ31e6%S*No|SnmVKlX5?pp_ZGm#LLeq5vl_cGVnqZh%E_@{YSf_H3G+t(bS7m#S}R~T%)XaC#Npzt*~F&8#y+Hb!DG10G=N<W(nJJ%#qb2Nx*om#0JR4V7enEiHE?^MPvl&8NQ<I$Aeo8)itR6lrZgcd)Kwg&bL7G*V7agvv=9EfdOR)@)xH+Oj0_L)#lSxl;4Qy02}%z@z;K^vs)E{OJylInFYrO&_Co)%0)@krkT~1dVxu^A2!$8sB~rJ+u#X4|Bem0n*HI)F)qaru-Q#mvvtcdNd~y7}$inF#)z1ZAaIlk;NpxN_e2u-ULA@-JG-<}%k&pyF96+58_iN%utDSSQXGrf+`&a`qB0x}36(TfeZeD-{SVw{TLF|Jdmt~I<Dai4OmWmJFopZ=FzAW@8T1hVjgm0~=FB}^^%6QHKMY3ua^u5j}j<a`syN;&FjJinWI_TpP;6g-Qv$+428@y2aX%U}qn-3m%I1M(flBgBJU!R|%h<x>|x6+!sU>PR@(Oby|%K!e@K0B74#<I|*L8TIio%f3QY}692xqyHt!k!moA2l17@M`ObR=q1ZT6HyMP^$EdGUt$+r=B<nA+sUJ;w`?*?i8v-8#oWsVT%;kFgZYLnwyG|)yQI#-y0+uM=O|H0SoEwo3%`uqe<ykC0n))LCH|dj25_mg-*=5apL-&MnPP-&9sdmf1tSJl~#$GoVZKj4f!;S=bI4<zquXY#7?!W0~C9z#FiPZvHyi(D;agQoc3bT*=qqd1GaO30+Qi%!F0ay2&+XwR72`SK%GvRD>D*3ol3PRriZM4L}L-Ai>X@yA!Om_fY}%oaAPtZSot^Si&*Qso^;R#02PaK=kqN8jM_N6roilaN^<Hjc-7?g@r?;zO;UCw;f&vr!fIhvP-(t3TXZleAuHKVu1#LG(SFjzv8f*W4nhGMw~Bl`Q^L_qmYf->xYf&`DhrBTF(IvKA<aYQq~x@mLmM{6Dnjg?`TV*Yg%GJ%z)=;h>Loiy3_z*%!_55^FX;)#Z#n67M)kR5F`6(fim@E*?SCWmOv@62V3Z)tNd~#56wUnmBeoten*#%q85c;r>J)wPm!bW|nr$kO2nMuQr;~3VVJVM8st>5(optIO$dcE~GlJzln)#Vh$d3V%OIaF@H23gQP~AI~ya~_+bXQqXjNo1r^H$(>gsPb7612ShWIYy`HWtT02s!zgNR3m0kFYa_&n(g}f@silzZN0~1yR0r$(GV}T$?KIUKu02c6519e1YgOh8-y|{-Ls6gEJd_!G~^HF5>#13$N2_WSYK(u$iA0s#Sc#Ug#Q&<$DZ;Xvk46b5rxh&)#?$;JO!}fhU^7wLk)7R-1{LE~rUCD42)a4(jO-FX4B$8LS5Hi@c2-nH;0>g$P?%C8@0n0zMt%FM|516}(APLxRe?jfKbbd`OGi<(&vT+a*m)_c5x8dMY6&D}}gtCaLlw49h5k5fVMCT)<X6Nv}LhC#W`l1$2-o;r9&%4C2uVFpFBi7LAM7m1~*0{}I2PX2N}e#9~5n+AxR!wQ(V5h*F?6f~&|Q3)u`=lHw3G454<~`mS((yA5-fD<w9Viw>oLB36Ixv<98#2y*1A{g>9LW{&AO>hm#kKJ#(ev`IR%NTRA*G+GhJqQcb~!A|;+E7Rw9hIUfv306dNL!giy?%Kub9{1Q~x~E)-Q?n&0mrNd_#Btaq+%j4UKoArdZB$&Lv3v|#UyoO&TuLz`;MtI!brKg7C=pd;0lN34Ep|s-g65pRXEj0^Xq(RJ2`UifMprnAnt<;*rY4MWkJdpGk{2C*oRZ!7dIcc&`aTvmwZr~y*PH7|kfc4M9p@T6bb}!(Lvk^mBZ-aJ<S6t-!Sn`;LDR6X$@x}n4hq#+c=uo$FVGI0OJo;D+UjQ)2u>=_FO87S7-)3Z?HNe*pamQVfITE-Yf<PED<Q71Xwp++FhFL_REiLv=$-2r3_-<%WS_C(rU(V5NEo2KMBwZFL_`V<TKG%ScAX?(1=#UFe@cDb1Cm;>OuCu&USPm?+%kpo82tHmLM<zKU2UWtle^a2LK<hJ*drll5`ua5libn)jz_Vt)Zh?kR;aD4BOi@RlxT+1h0*?>BN^{uX9aaS|E|$6N>%Y05~CS0?@*yV(d<*{O<Z5`9P3UQNyVlcICTqI_fi6bSX53vrgcf#fG2uvP`T@V`c=KD@E4R0%(j`6551sGqD^=bxhvh9j=ib0UY3d;<0Hl~jWv3NWh!qB_f?8NVr|ez>hj+G0C!h3!hfBhr#u#A7L%Iay3zvj((utpLrXAm5GQ+bms64c4t>7Ju>9qp{g5a6i_{b*TiA%aii)yKf4O=o0%6{ScUB{iPg>mGE=JQkEC!R7BtDX=U<j060&+^G0+wEcL6F3sN42<8g)VZB$3vQ8j1`+$eAALc(H{MJ(M<Tt6n=Zrf4q1PtWJt(eZSM(y^@PoerfAZu?cJXss~?-i;<H%A}6CRaE@1Da67}*MnF8u+CT^fYRnc8ppPXXV0f*i$*^MZ6p<1BRmNW+{mph-r1XKj@qxdLUVLigY;dDt0f$x(MTTuyOZJ>Lw5gLzx`80@C}<1rtwWXcF&DpCY!Fl*;UEFY7^702HX@-=D{4{28x>jIAj)ff&fiGMEUTK%>Y#?4mgYorW{6Y+5gfKL+4#tK_xuoF!0mnx5~Q1tca&N6(BTBmj7@aZ5`8}?geT@lf|cmqCdVpoE0Sx0v(eu=b^(Rvw{JDEMl<qeoyTfZkSyi!9!<rau4pPP_P|u)qaz{^VMmN?%?o5>_P5V2K1LJ^oq}wLi*B@gj&MrS4yR#9^Ap)YGL<f&`1i_bCY;y|1$(~FR9TodlFeTgJ(zd&&(Qw&7d4=U&(J2Q{=FyAY_(EbGeI7JGv3l7Adak=Q3uJREcdff>P5XBX-_(QvMGiDgr8<pLNSU{DOJd_R`r~!F1$lEt^{i^JpYrCh*SB7;4Ky{O{YXlg=-3_OP|7ZMWNj>Ec@|L-WeICj5X!Atv%bPfjm??*3~4MsKB+gVa!0@C+WmLg47+mUGzveSEO`8HTEguk=|nSE^`PU)JtWrW<eLOsljN+%dufeW8TfPsW8FG&4_a=z4Wlh8V)dN^c%CO-H5i@!;kW!10w}4LX$7%y*dDs0IvHK)1biU%<wHi!-*@ULAjfQ6-WBG%oKj}`{9^MPy;n~8(syh2^_}2H8VG~zIztu(C1voG%DICYRJ8_xOM1Z0CfY8PqGA0#52yldweK~P{B%`lu0Soz|TXVimSk0K8<LejGt)gB)vfdSD|FH)YtT<kU@vkAOM7(7P>1d8<I2M>a9J@+!q*@gN#&aek$X^GG>aiLMD|}FQ_eRS><0+!yZ3#i2}PIJq@M_Ef^6ueo_6#*C!;s+2j<LqhXlZ2nrGFE!ftQ0R}~k7a&xqVY9!BR1nL7PjR>z^EF*{Ls#+OI+nqL_8(%Y0}Kie>a@S0rOJA69a0GEG8mT!B}b!69gLGbbdm026S?L_!D&i>THEI8c_yn5v#@xAUJ}_!RNR=Ii$@Y6-4;VI%YmrNL6O6M@#v%lRMk`-`W_YrlVW`re!{}6VMRzi;h7kqGOLf=QTXIv`mSyd<e)ftaaqE|I~+Ex4Pp@hiN??J<CMSxH+C6Hh2WOiul~+xOzyw_A_f#d*3gyxO;F%2+5~z}mM=etpv^Nv-8wLp9w1bksu1t3Gc3YhxzTqb;kRN=cjKknCBEOaEz|+kq?C7~C0f%iSG_X(L0}nja&harj^AfCa@`>uYxZ_&t=in>%T!bRD)kJH69<mx!An&%J<bicQ=GuppXs46);DrmBA#>WzvoP;s>OW_Za5klaIixV=^@Gzcfp_LxqvBg)7w}PABPI@5fKDoCBrI0o9EP(J5$mV%(>2~AEmX!g_%|-v)!WzjDNnFX461zMcJn_ChbDpO2hk*4<fn%w2Dk;b%rP&LXQ0=Rf9oUadj1OIt4_g(UXy6|L69uDkf^i8gG6d+MsDgNBUZJ$Vx$P2jdwEQP-7X1VGO_5S^GiEWjnT#r#>v0|Y~|qZ~um7@;6Eo*9jkJRZewa$zb%;pbCw?zZ~TU#vIKbjl8q;}=_9w!Zg^H$CN<mactL;``Ip(ikm`u%pYc4P*L$MGY89YQ^Zd5m?1g(9!tJWc4sswF*H*RHxn|3s5I)pjXLH<fL71)ZGGLQ-~+>W_M1k!b+%E5hcahE(hXQ4J#)h4}3mBEf`s9!l3;@<1$6=q&Hn$07>2VxB}>^wTDo~(`X7NBKOH&ReEMT*R60{5v&@v-y{Q?D7rmNqP(f1Y>lvonIc&UBOiQTCffCo-FdoKgc4+~DGMZ;g!}{=;YZs{Dg=>@>zYg8IhqSa70vMXJ@Pi;am#Act;|%e*iuY@I{T3MdxG~y%%NY~2q01M@Sg&2>^l4N)FyOE;}3%}-;^U<k>n<Q!?~6m5Z_|76DI-ggbxn;f6qvde|+DMin#2EhGZV3WL=2=dH2{{$->s<oiaxEHessdd5(lq#ls`$>VWk?;E7C|ngowRciKWysYm2OQ_3Gq&fl!);H)Bt8FDzW3zvbgWSgpVVtiyERELf*k;W4tH;IEub3A?ju9VDLMu88a0h5AdW*M<nE3}s`CDw?@e)V^-;Ng=G4Tu=Ex&y{_0)#kQK3qpsDn8;Zy4TuHf2+vsIvc#!YuhFlz!%*-7I>rs{~}X@PbWZvM@S*sqv(BcNnyC*^um*mQGF5tY%C#x)X_fo(;@Vsi9vd0=vMK7_MRKz7_NP-D3t72KV5nz++F=^vJp<5loYahC|NjYCkXU6ebAZ{`?d^mLGR(lk^iDH>Si>_h}-docsqG`w>Q;ahhtFrST4xzv7Az2A0V#n2AaM=5s=>Ts$yN0E4xUF4pg+$9!_3S-D1`^3&0NKLN~feBNAz8BP6tRU1M;ROD*C;m-N4oD?C3R-BOSN*e%URpk@P(_&=RKWq|K+14xm3u#uPkQzwLv0g3n&uy18N66F$W44s*!SiEtRo>z(r)?T!ERFQEpb}-e(D>DmzGA|bE88Rb^blt!{&rkn+H^+7;l?(Ik__+4-fJxG(@1)P?K~eMLDJ0Ec*u`PFh*v<T>m0d3Vz`zlC5_+QXd#)B91QwRWe6i*f{cEm0bPHVqyG_dstsa*2&`tG!4`y@Ztx%#FRD91j>6Bwj)YO}4#w$T+k--mus+#0aV}I8f$Svons?miJ{xPOfuS@I=|%47L=3fiETdw^0F}3wK0A8aGfI;Zr>!s)9xmgFN&76^coPYilX^f`LJ$awrOQ^6`P-N+1P#=j<yQ{{3iEw@i~~6OCA=CG%X~t_XfTN^X$~Yxi;!*n{k3f2o|m85cE#;)dD){8(R4~;l<SH_9t;-`VAxs?JfZQqlw@QzB{^bKp+a?H8Sg)gAEumLYWrO;@g*=w-dF(i1PQ6OC1iwjf#Y=#Nstygg1IqxTL>ucC@UW>MmME#&b_VIa06Nh;op(ht=L3FXjE`A%+5hM^1)i^G(bR4hRkhUlAa{RPJj!D4^Jyli#7jg1u7QdX4U>e2>zE6R3Ush=)$PNTDXZaP@9qTrOFC1B<uzu<JwoJG?(VKT`C~3&)W`bLa-sTF$^fk&#HWbr<|n24CInXI#MKwMEXuh3D5uuE<nOPvh?$nTB@b1Q$F0}28M8LdLmPYdKs5OQCIlvFgeI?|3Y;9kKbE<J?MWieiP*P2}<JnNg;mgLwMa$IkP9A9zc&gFXqH%wflCCaa{fN!Eyt{By>g6aQSmba4>F)o3b2B68HdDM1+04oDT^M3_(5snjJ}lQ7k7mm0u9b?tDOjzaVQP-sc8x&plM~Mku@T&dJ)EgHKP3g33uDEuxq_p+-)ezZhPVmv!s|Z;?2OhNhBZ#6tmGDq;YP4#9R@<b)Y^aUHe=JnhxTz$(^A{5Fbw>B$Y!dP~@9XG3-$U1STg;yG<XDklcAe7MNPcu69iqkk>Qt&t+2o`+cCmKhUkYThV5kn^|RJL+Fqx*oUJfZ&P7o*)P}wKgW=rx-e5iob2al{Jlo;}?1mK<^K(wRS_vJ(;LvD^A7>jsS+$P%0lv{?>~J)>3j76eG@p08}gk>KgV@ckmzmcZ)cJVfYKY*erz$i)yM%dP^d*$640RXh!L>p=7Gath?JLk9(SiliIxh4)Pf@O)eo$`qIcfAS=@;7Qgq^^~kKvVJ~&UiLJ*^@!Jl2gaFfvoy8&Pn|*ka^SIsh5Pp~vs`a|^wVh-}CAIgt_NeiW;irxTS?B^j1{)>&ZF2E$K_Kj4Cq#WRBuxbx|0tHDHL#-)Ox+O!%)Whe>#Ctr8b<=*I`|zQX|`D?mt3uMmwrO5r35M24+ct~9ylqJl9&Uch#3&7_HcYK+A+jTv&lxSAl3*9=7;H>#8Vu}K8&g8QNz2Nemb5WMYV;LJs&JMd^@N90XWr*Mqe)r9$hu_^6kiNR*{>+j%_551VSblc$<TepM;<%XhWt{+YLjBuZ={>8*1k4k_u^vCW^j3XxWNQf}HL2SU5{MNoYtXOa%|7%|jCP7-8>iKO_Hj-|#Xnv*dhno0t5A4^iazlW>YKNvQKB$CsXsRX7fGWd0R8zFmwD0%D9E+<!$f2CmO1OU+aN{O0K-I26|e3Lzp{Kp;tok^{jspdcg(K#2t)nc|12#4F&xVcYl3M#vrKd9OWU95Q9ch^)0nNH7S#A|fJEHd-PH$*a9J0N@g!JdOoS1(XH3Nx{`fCrL@|bWCOa&M0>`CQtdDXzO`8pSbuy;UiMW%y|0TD`|B+c>i$7JkA9JrAi2kV^A`57ZAjWM2ZOo4nPSYXwp-gzWX`awohsH?yO&;Ow&e8`l$KjGeSv2iM3L6(vfrPNu`Z`vJ>W(V1l_uu*3(;hzP{L`L~7?!=YMAl1LvLPNJWVS>E0^M|rcoI({5YFXUZ|-*7y6$%s>4jJfofX6Er8GiQm5SCtV3JnZVHDTK;~5W0c8`}(uBY|K4(a&Kh2k@VKp&(yX1ysRm9muB^{mtsSS>8mzMT01qmDLaMgO3b;Nk}}U}Cp%e`^E%Nqs}!@1Ht8tCsNAN&m8+tN0aIJrs~bf*(TLkF-duEAfl_7(5#d<25f@JEtI0UUzItgyeMG$8QLprEV#!Z9Qb~8{5PgeSnj&e!y1!+kG@qPBP10!UNz@&+Ntfb`!tGaT?LCSl4E?2#;;M7uDEFtnFFMV7O>-}rH(%cSRi4kB&PA`|KiWDQKA-x(o$dS=XK`$i@o7yr+sf=;=y14>hU-*&Nt0YLNFN>+7NvRoEVKx5L|8~PZ`AjNTC0QpHpy~Z-fsTxoVmYXa=?HxfiN*>zyLxtnLL2-;K3xq#2~^029XB~99S?ppaKmTJXjzSi6#;lESMfd18ATD$pM1~3q%j11s)hIfKUJkkpT?A0fPsTh=GI%0wgeq@E}6K6fJPzfdM8HgGdrF5Sc`{2~fbngM$YRG$1iBMH)<215+db4^e~xgh&*bL{MDJHeTz#zWIN4?^*2au3Xz(SZl9t$J~_mZLQoI3*sND|Kfck|FZW&DAui<pG9=?iLhrw9t-6^%n=z+6W#q!wewWg7Bxv`KWL#6ZD#1a;yS15`cui7Ap>;mr^a|0&QXISU;VCkmp+*{XV;0CO?x(>4QqM5ccRK7y=i=oMU+|#>(jF}-8nFlet)+IaXGHhvd*0LIa`r67l@l7E+Tu+Tx8ByA(zsB8@V)*+M?9>tJ<~C=8*H@i4cf-PTe|t<R@Dd4OdjtiP&HUur%mI?pWtqiORvUj}dqMlv3Vh&FohWJTyG#xu&hX?I9WrRw|!_DomV)PAC$IN<_6Np(RH$*4DLs+<YCf>hg6hb+K#y$rRP*-kQ-w%0<^jfw34z!7<UHU4zQ7ArBE1Ib35CDiv$N?A`hkB@{_c{3}uX29X9_z=uE-TjXdhbt`&5u3nsMJVXT-2lG^-KiDp6+paE*)_K|CP;3OlN0TKy8&lkmCTXX1kSEegR)UN*H>Nta*Nh{ChVu=+5*v0cj=9&<7L-nT%A*a(#c^F63Y&dyU(D;`Q^dyYm+oq0Z0CkPkrpcwn|ewNjNDU*fw67UEcTh`YWg-$KgJY?(|5;ikmI^Ktf_AteWpz#7*mw6G|AFoy)CgB-`V%M-IqM7W`up;SRSYXhVL@#HDp2Z+`ci^KA$6Qx2-2>YNKL0d$mN}z0a|3*jOOEGTR;Kqff)>v*9d6EE0-<I&f&_X88Lc;dx*jYi&RPfhHy-)Lo!Qf&!n*#epsn5fspIROEyXk<Co@3Kv3bnFB(EK~yg1K>#8?P+%;=5uB(K7k3ZMahX#c*`Wp+L<=qgMHwnuG<<RD`Ia4Tahj7!;S-vHaR8OK%C!(^97F-)U~Y+yY$Z+Bw3o7DR&a^H?@w)eUILj<buVNIQQho`7V5x(gNrg`Xi$QJpjoH@88Sc;A`m>FvtQR_|NR9~2^!_-{0temL2aw~8Q5|znAL<9!*MX6ZL`F-&f|f;JXUN`j905)qSG!BIW6wd*_CSf*sjHMei~He+QsavKL4p-Un>_fR9v{L1vy!$l$(vs{G4G!J|h7UG7>P!NPvWl1Te@*00zXd6LnnWT)ghz)5J$L2l!*(DAa}_jR__yXv9TfFre~y<EkVTFMT1CG)_H{d}}Q=p6qffs;@7zm1H*qE{&!GJ-_;K)Z_T0h%AyKm+n_r_kSjS<AgfbJ>*rI0RtC%!rqHb*P>}?p&Ff2%h|h5KQTG=vK?vwXJa&q4sNz?*y@MMZT<yC&=6{wWl6xHtvbO(b3$AqJE@W%yt8?FzBV)F?U{+fK%~I}k%)r^8hC(!1rAIeXs{r{gH(V9QzS9~2nCQtfDk>1M4}1V1m>wSB~T=u*N?oCb-;juh{SVhlg1CG)6R5rP0{<Q=5_D$%(;)*8;hlVM){uk+3ONpcGIyr?Ed-RT5?vnco#d=Ca0s#i%Bq9!AL;e!$+~7^JaLRiqE0-a`>LTZ*TWgF=$0&mMEAJj41EFMieRHepV}*O5}Uns&;ufr%~LSM|hkLwu<X$Hl2<}HAKVpJkzX$9SwoeE@64wa{FTrLq=#*8;i7KirCteNT;8A8+Y`Vh<e?R?V8i;?@F%6%=YvgyQwnzzekJf8w|x-n^wXJJ0C;}5Sc^~1|F^*w)ThhgRE(Jn%ZY(X^?-vA?CLT*Ydl+$3}N<>ihLBHuK`Ono_pjDEYf1WXbe`Q!mWL>76LaG?lR?YqPlTY*ydz5DgILC6r9q(kPL|H5Y6-QKLyB>0FD`MmuS1Yi$wsH!IlSFzMQsH(+c3FPZ$ZdGh@9V@f@x{?deaJa{?yWazqjW+GbHXU)<VdL)q?U5&!#k?~wM9E{s(CED`zad%YWc`j5b-e5L1?xGq;*ih}SqwoIMi=Nt)rRJml5mQz%;Dh1PIZaY)O9!7L-5QMNKk}U0c<OXCdlFY4M;VK9n4yyp>b~RYxR78vmM;{<H-?6bmQiZ=Mm~Fdy<f}Cg&A9V*eXYed#0GIbw8X66VkD>TY5>oF|WsAv_wwTxb=nuL5Jxk+w7*Os^8j!5AQ1F{d_QDgoh&IJGN%~Eb&Q2migN4s3PMrb5+LIZKdwiGSXhvYk8QB4MWp$6eD8#D~`a^#Sj0)rS9e?kuK;P6e!eHZf+YEoy)OL%)7XA4Yiqbk#W@GZQ~9)pWAF4f0JGjgL(Al*Uio{ZMlDpsW@{jM?sHb9ts)pNPJk_1_%ugK@dSLFJ;z<2b?AImcRV#k(1rwNINzEIp6lR-@h%NQ)#=p*U&I(C#R;gXwleG?{O;D#^&#n!rQRnVMb>I<IgVEoozX5J4uq%wuo`qI&rCEFo);xHT8y4rfQbmiX~E$>|{NvMM4bVj+mEmn=>hulIpoywq;LU)#bLmyH@iXiwjFsms2CJdwCke)noisU+L6KC>NPqvrm0#{+t>9T1033s7vG6s2I&+ODBTuJT4yW?Y(^cw^h2nkI^7I?zihQX3<KVU4Qv`#j>|CoBdysR?^-qj~2z~+c>#7Cf{CoQ@o3(r?Z#7+uyG<80c#=Q!O)LePQN=$6JNm5{jT{)E-wVB0@C%$6U|dgj@7g?!|RZW?t8IGJ_!&_w6H4jgQU`-(Gg>vgON#O)*l};vkGhJ$BS(!NFYrEDOs*HVGVrp69}a1n6y_p>l4I^cPvO*xY=OFYaOlWC2y0j|#(!r|YqRd_2%Jh7k#&*daQMd5rzdED&3@QhEMmRXkPusLEj#*fUb7-{;RJ!Nh}uhyfxEL?SRSiAW+m9ECSS6uUUVfl+(A8asS$227+;u|cVCt2OkuXB-Xq4KfBT;KDlB9tc7l2}OK3w%dP)TQ_#dYJ=JS3`7Nb%>*4uZSoT;N}3dSm&$Ud2Md!2%f&$;5XDp~nve+<I#94s9V&1*r~>p1RYt~x(Oh604GDE2dM+G9aw6!Yi!81+4GRNx%<4GJqtNVtKsF%8HXhV?HcmrHuHrZx#>IgsCR8w<N(3VTf<O{H@BmR^mqh>&)d7MQU{)#A?nFgn;lfd>qoV^W7?`_o;n2dvKo%g>2Xm1Xii2pffdGOEkm3uct{$}!*|>%|QGggRR8Tlpg@OW7Y>$G`z!5>=6k`;Sah!u75DADxgeDXrL1Bq#w0J6<&FtwA$OAd>K%>}W1O!Py8|=3qsK!u+l`x3oVN`3A+)2`eE*26amcwjgtrI04NFo8`15!|)s#H!z)F}wUK#&vhD4`(Ga1uBV0ys!r0}gTuqtf9LOhD=?5$FQs9;J@O65&*QR7Bu7AB<9pnKo1^6OraZg+#;$N<>7EJ-`ld9*0Z?`ZxvgaS+ReN^?RHKoKks3l-*p280F#;85E*S#oN!e5l-GV=qbBiP@5D<<y<@*HLwINln!l`{alu_}r@*a<-Pr>gcThD@tAFosP=*)i>8#6fvTxHeWVd3Kc4x%c{D>^RqEj%_;wnqDa!?H}y`}?^ml!!_i1z4IOUKcw~0##hy#<#pRd?*`*ZYa#GeRJx{vS?Kllo^Qmq3kGel)jH$4b8h~lI8)SonEDUgvgogg;r{9hujwFe@QN+J2sqWSLhtI>Wi{U(m!<!bUj%#aow2ICY9C&YLp>|P}In<ch?OyF8X6r&pQlGG~E(Y_#lz4yd$Ktt&fLusi^sWbDaW*g;DEK4C)`mX0zB2YR%lFUCe`NGr#9ZfeY{X=k4P1eRx!e2p8#Q+qS(%ah@0ISYvM|Ogp-?L@XGDT?HzSapb?1TBNCg&+<AFgZ_^}8+BGOd!mlt8lFZm=*+Yzp=3v)rpfg&IZ=Ld1oT$G}U_!s9n@?!mqml-qj=Q>Q=dX<21u3yM5o~95CnIZO66d(!-ATEtAs!HkFn5dqdnE2epjhS`Xe#>ZAN7^=2XC=k83Q?iC_zEeZDp^YsQgqj&I{6vmlL|o^TB5306$e)~%svm05)qDuj>qGp@%X4%n~)+i&_$(!X*`^d4bFyUgTqvqhT~?EpIqDZQOLa<Km6as+{t2ow(P}~=r^weoT$ILh?mHcRl-fd#raD{lZd6sM~y`o=f7?7v6!-z{r<|I(6j03MPo*u%=|DF;1Zj;<zrskwV4c$m7?jr`q%TAMaw!B+ds+`ionspm^IwxI+iDsk)e=j5}nuPsJq(nnK)wQ$EMtNH=Xv^&Z-OsqRF_72coc)A;#TBE{Za>Z7i*^Mv9)Y7^iS)qSI2}H?KvDy$~YK5d%DMh34jUD$HDy{HN&3rix+E#{^_EfqH*$mw8J6o;%<5m?;Y8Ha9_1=(G<Zw%TL)zrUZ2zQ|Zx$RZIEZJ~q6?W#$vY4ZI(%^;NYx6|&F_@uRNy%L$0Eua6vrpyk$>MmSGyh}!=^qb1{UhU5PO?B~Ji`O2x^Bz6f$|to|U8Q6hhw9IrU(4A0rj8w{zZ?(q@|4=R3@9O0ka2gR+GenCp6GlymhFBb%`u(%Q7!tj*7}k72r4Sa;HcxO0_DS2suQAq5wHE;duzKk#e}45)3&W@xlO41KqPWtK_mkDskYJ78ei|@&c$hthUH3yDVm<)uVb!rGYh0a>UHRYLI+<{or$mM>zJ5~HF3}R9vijL{5rg7;jth|Dv=<bHh1*xZTs!oEE?>-rf8v@%j#~a^n1s?U%E$43KTN#H2v^6oJP=5+b+WK06_^REb0LQ3kV5|#%bJi5X*B)Ra8`^f^iZZZYVa-!vn(pj&_I5=ahm#MW|wQp$23k0TjV$+^-0Rk-!M`Ku&~l24$4QE+(Qy5;atOd^}qlDhN3j2=h=7hUGdI3>u8ZfvYeX4X9Kq2;qkaKtNeMAa_uHJdlYV5CnaE973eWp~qPiLkSiEMey+yP{P9C19^A=23Z(bz#6A>K*Hc4gE0t&1vN}{qQz9$@s$<O$29~ov#*FJ!NgqvfKp`Wm{`EWG0?;U&=he{xN`;n8@sWgp;4g$!6m9|{cKnBblVsD;ax*i>qImqxci7KBgtZf`Ed)K)a8sOx|*!K?yZ47I4(-es3AH#QZlu%Y`3YA&lK-2ZH|zQMsYn3)A!Flm%O-JyZuURZJ7pQE8-KO(4<HX3Kexd6&ToXIlbGfS?bzMY|lL$)S_xG|L!sa^3`Q%%DlLFxwG|cVSyM+2^k#V0YWrU+}1&vN-uPQX%9sJK?^V$9wrA7rB`k*T);sCFW~^Cqv9j$o?hQ30w}O{W_#}jS^kQq1`foDhX;s)O-v>$Aw?<KCXck&bywLWVaX(7$=deOl`TJOh7h!1n5k4u9F|J1+<olEmNsRa{|lR)tqaTV0{9?#$VP1MolW~0K0pgBtO_y)Unfhw{`^(N%ROZcAMJJ>d2Pmw5eC?Uy_{?T1`|o7K?BnR8mc#<xAf<T{%bzswbl<WH|Is3CK6-)W10(l-Fh<9VE(r+g}k0gDEoMh`y4NG>tdY7&6QH^;;r4x+Q|{?I{&Flt};`+Q|y^HdBStg<6ywRTD!)em@YzaK#+pK%Ga`0<7>BnsZ3es{N0(Fyy@I;9^+lRn7i==A0iTn+}_^?<0x)yN%XaBXQqv7ytJaydRW15Kba`k3{2AuLKi}tQ?OY!$>fuALYHpjNc!7$oNUEZ5n@o|NsUH>^SPi@so|hTr2<NgLk)(Q5xjOcqBOEnIsfi#t4vQVKHk>(qb+ZVe{{B~KFyySo?>M9C{^AXUL#j@dzv>knq22M)jJ*|?u62sE~mD(C@0#CHyY=qSlcz1i?jMtqfqc#Hoo@yY(xD9gIS2ej7p`Vd4^77*qE-PHuJO{24$eDZq-=wrn>a9$Q-*-{uwgcbS~_-u_QxW*zgwdBJ~2|B6)=Rn2f4J6h*CDn_N-}BlXN_oabWw{dJjBchg@_ou%R~Z_DXb+*k$ZXm;r5m)d!E(zfk)kVufi+Al?H5>1nLZq2yatu<P|edgZbArZnu0}`_c^0RJ>%9oA(zB%G*;`(K)zCN$~->iz?k6l?YiA!U}kTo|Kg^&~&Cvj~?@9oBojyLlM;uRMRO{Rw>LnYqobGgmuEKRFq!9vqq>x#Xxa_6awF6uAL%)D+kp2qT;;&C*n$8j09BW$}W8Zvw(o(>0DKqom5j)XWkDmo^(DF+1NoXn;+p)d+%DJ@%nTcwb(Sfh5?JrCq61SrM59@dZ3(Xp*sgNd+cNH|Lak~mjQW(J7*SN`nZQ5{oCwmO>_%=DrIO<>mI`kl(dR2C?W+GbQ+-XPQrIeiY-DCheZqLk`#7=2J1U+BhR7Z?f{4qD`r;6Mq5(YT{bg9~c)ip_#8EG#4($>AJ**{io4_s9W(<3YmB)+EmfI)kSCOiqtd^ImCBQ%ZQ@!!13WL_J~$NWw)o9e|=RFfbU2d@dIY#9;!Ih{uSkIj<+M${~beV*)-y>?klU=;a~BGSs1hL&fzbvt+-T2^kkeR!&Q3goejP&hxk^<~R}@O1D5Qz+CX0a}uO^U}0!d84VDsV!=sJ1(djuaaCC2sx!q(1w~H;w3(=sHF~nt6##$$0K-5492k>L#Nlu>9?&B_P#@G`iB*hH#IqnJAQT}X1PwI+AwVzyAP@im2mmNq82<9K1UU~B9ak^Ba$Y@(f0Kjow9anrDr(!D%HZ!I`3)4(O>d7jp8D%@X!qs00@IcTjef2AqqQ*3k>u+1Gc1>rezLS}eN@dPTa;UjSwPM0nq@QOG8*^~Op9EAlQ7XseGmY1XlfFkp2Dm4Wd{<*2aFj&Ks9XS`8cJ~ejF)?_Dtb71(GAs5)jWsKm}Z##MQ}VGuKg3gNuuq_PmMIOys1dDQZTpQvK$1L$W=<#GrBQozWutqu1MBb1Efu&}>8abU9V|hLE*<qQnQQ074$VU$TH+-4=hbI1<wouj?6>VKS@;3RtkCst>;`nCNr<Dta+0f+}J9P!KBzyS^2$ogDBwV%fYaTW&M~_{00>AK!kB7BpFT3j&wubED_p`WMv+dnjC1nAdJm{EmCy9ct^u)+&2b-W!5!W07)2RNb_)cFOXk>V8q>uLqJ9u*WNnPh5828QbX$|B_~a5dJvpitQLE_o+d9K(>^jGfuTW!-bPUmiy$Tg3;6eWe|p2b=3bnr3$sBhazBw!H^J^G^KFG90bj_3$JYlnY7Gx8%Q_UJ8Klo3Dw5lQFq(^Pqyscvb7uIxPAFvUSUUM2xWQIs(Pwm*Q$v;7>SDE941%jK)yySB#lu{yPtc&P3fdIw*X=h)RWh8Rgl_)wb&{Db54I}>K#IX7z(r5DQyRvd3QvUwp5P~p=l%xR**s2Uw|>6(XOw^?ZP|9#9#OS;+PaHnpa{0i^B~5bV&n(_4ncn_Fx;F8-nu28;DV{MwtSkTsWly^rFb$FKun7gJjRqhLkc2w+OEp&TZ;CQC5v;1Amo)$r7nk+k8Z^;SSoY+zeK?0|~$I=nMX!nE1!M75a)ZHo{LE;jX0}aI{f58SvSK00Hwr-24eg_Mi|<Sc2Jr_Vk}j)=Wj!7ipbP@_hi&F{a5miwL4vOH`4e=+Y4b4E$tYsv3k^aKgCdrQ?QJCoER&jV(s|Hsn^9h-pH6ma7PU9g->z#nj%6PTZfYuP$ORP2a|yL4tph4@21lp#=JBXX-OC<zj%TK*pn&VNa~_{2)`=ZgO&xWbr<9xN&AK2bMEbOS}b0ZsHj<AiDwGXEpM_+-4b5?3MV_%DUs$hed7TElRlz5WKw3b=@v;zVR3943JpBq-Yjv=|uqszN{VB(3h&xa%!XmICj=1h%ErXzDT5RG)UQaqD6rDtnV)HW)izs$-l<uDgH)%EsF|S<#w4f?h8aIXauJ?<u)*lN+5k|H}Vg5rW{*=4Lh>U7>Y4m*d*55h`byXa&RENTV7S`#xCRmh8!LCjDC(*?z;Er1@y4-K2a_&0PqI6iHJfJGK4Xq4Be12-!Xq>L0O@QPILxWpk>^%7Xs6D<Nko4#Lxo%Xde?C=Is;TGAo~<q@igeg)>oqK!_@N$PS`e$AQkRc4Vq)D(h|o9}swjHc;q}znuR{LxwB7RB4Y0dl_pzh{j$7zU@qoGzm=i{QtnCO_<`*(Va9={iE)KphY@>GT}{OiI;X97+GagB{9mTixCM}zIFmiT>#kugd=7fj@eSzZXh$97<nhYC#xYNgeFT{1d|!iZ8&mv5;ro*pHDdNFzxiTAJ!i&;x>FVHOL~%3_5D7ZL;m2#Q~RBoq%=r=x1&DPi9dp9A2ayzerZp!3BlU-dkDA3ePZV0%!EGyNPu8$OWmMh_w4OAFcWDBvXYK#vctjqV&xpqTC>`p+*=MFi`#pTSylYj5De-vAUbkwvsAyUMP>zkod22DA+$SpAmQM{ykaB^fne4bqVc4_<!ugFnyMQ5|Rvl!(u4;?<8THw#*vYFdw}0inJePh2cM1<L_LgXp+WKH{jdOr3S{;1o_lUKwwFUY1!xv*tR{`A=B&FFNch&QS6^dV!Gu@Y3tDM1k^3n2<fwg%^2G07LCCwHvs^hLhM*yf(+*4ml)sx_r<1cFS@ggf97g7;fEMWmf+bw5-9)#9ewl|7#41lzXpaI<ld4UNm)mB{;xUs%E6~?u3RAJgmpCMt_9GXzFo{&hra*mcCPUefbyf+U?7bpoAn{q>V6WVwe<UL{X5=)i^Eq<83|VTY!@A@JrV(_odc+ISF*1<c0Seyw4+FfSHtTB=3HPCUrk<lEX%WDJ}{z4n)TS|3nE|u?OU8)AQrvWM9%up4U|EJTfs!@)-REtPk@3&jnR;X>f1P4G(DxXKN@Vz0pl5-YI*J^;A+_44=n2jbFk2KRPZaYrPFfH79NyqBM`_E!{I-SNz2!iUl}#t2;29&91E%EF#^|^xJ*va)szRs8zSjs#sWg1@QKl?i}~t6Z)z`mqPIa|1U#C4)=TNBs-pWLOUJ4ZOzx4PLVCx*I559C<U0(bR2o--pLCWL|0+5^bvhgBi$-yTW}HR;pZ8!s+HNW7MZJ;=6=YhQv#vyIlr#@pYoa~}@_Hd8C_jM1%^QGeMGr@|tIPMcXx9w0()q!oGa;Jls8J~&$UtW3gpoqnz(_|bsU1d^U>uSgQ)AKZD^cW1uYMc3tfTK)Jj6%<$PI*HKu~1=b7of@x-L<~qJtKsXrU`A3HF|AOMbSw&)4E107MFj>{Bxco}~1;X;VX~4Axf7%!{>{))mJ8-UVQrhhak5&*W_hxW>e_QSbpj6uxrd+{^1`igaPu{F@iMc#b`o-AklF7(KB)jK*U+Z40IHtZz_aBJI~xQK=QnBpR)#h1jssN>8&ALx>jt#KviOv{M#DEy#2a(cZgq)?Ig%9;B%)k$B|<&|06dRDTm6f_Vmr8YC&xI=kTzRAdp3Ewz6lELx`CYna3<n3k&3KMbCaj}1-gJhf|~J%QmwF*>v4&ual)f~j;&u=cr9!wO{UBZbo|;!#r+az%z-#;C3zZd4DsJjO<mcA}5^rBN}+3FCHoCWjh+M8Df`kAig-6BTW)azHS+fYUD@E~BAzYr6DYoeJec%XNt;#8Vh#JlCp?#XL*3{aWpj7Qu5tSW?X`1w3DC6{xpT1p}Zzz<)$jzu!$N)I3y0kPe5*4iK;$iT-qeD1Z3Hr3=$b6#<rvm9n||i5j?L5r06mWEYdc8w^=@%sLMv+^p$a0}NsjP8d6)r2IQy)8GP-KMOZCl#`8=7bF1B#+|tmDP}s8gLD$H69-&YT$P_f0m!+SY*=Z!AO5|7a0Arq?5%z-vh!;P1yD%s^HlXV37>AOCb>%3qyw*vt59MBmCJ76q0FYXn>jqs146ijCp&ET&!e+j?$@GzJnudvQr`xAdhid-tZJ|EFr{Po7hgwClu0YmK8Ew<y$Ds6^o&fwZ`zCImZhLt>PyuveDVb%?J*ns-yJ!R6bb!gQE75exWG=P<N-HY3QWwu!wfCkx+JDj6{HPu(CgIa*_;NtXUaAqk%(h<WgXkXS^ld>K;v^9-&o;WL<%;CdSUd~3e>e5`o^r#*9{VA1uKG*$RkTY4Q7C(M;jqM-Ll^VTF9)OBR`^dr>yPMujX{Xs&PvGKIp6Vl${UInCuVX^TakrpLO8VNX)1+-}|h~yD(2G0=dgd00w%^f1qN&Y+f)zX-%f(A8OJ_yeYMbzIl`Dq;xmz<f>Rlqx?e@W14{n#$N1p<7p)B{Lq7b_o=2vImVf-yY0Wp5kp`JuPs$8B=$9e?D2ZX{?krcX8Wr7!_%eZ{1s+s5w$gdtL&I^aF#VyfQvG~?`k$dTvpKf=dRq8Ka}d9Dr9gLEb{9iGHqp0%rw)vl#4y=9XAVPKnZ{mj(k7`g(teAe<LQ_`zf%+2p&1+FjyVEX#Y0{;#sB@{z8%ViI-gPNOMW|n6~t?m+>O_CMbMS>T9d8_!o4@Ls`tGod=pjC_m{gf`+3U?9s!QX7c_972x`VNzn9Z&Oy--FwV5<$Vzg+6Kc=a%^|;>vh}0L<NZKL$rYaaG;+<?_?(Y*#Uj^JLT#mmijb+-a3542za&%rHtcIU+uO;PPNw{jQ1zIcuR{=T1P^RWq0**J=(rVN9c~hiTCbM}{6jVdY7!W{E!=!@WY94ko#=r1;C~wHW){LaKC4x4g|xyHNLF&6Mj!vndDtk4SBUF~>tUXF^xlI5)av`f?L56VLQSggBESvhQV8s2^{{KY1tK2Sf5BSj%la+0%s@#>EZAmxhjsV!i-^zd@!`V*+HR}YORoQv-HCgJRHC@HL|*p$R6LLbN~<a){yv$&$|8_0YPkI&V9EA}gmG#i3e#7ZFkS*HIgR|O0d^xQ>s&<5bMryUEvQA2Cj6a@M}q1yQ==u52PjqnZs%#5mwBMr8rL&slIGSRWz-aNxG0_>M`6hGfg?$hdXxTr^WiL>L-YH3_5!iUpC_@8t0L?}JXnoJpdoBH<9i@X!gp*9BVsr@GUwFBs%+QIgPaPS+t&dvy-VV3;wrzRKgQSY<*Fb&FwRDzEjyx;DXJvIm6eB0dUUvTbBs-XmvNFQ{bCrM|6C6)yEJdFKUF$*<4K0(4(NZ6Ng@MJkSryz&_${eIZ}*+1|>q@2a1FE?+{?XT=`pD)gh`)V3`Jo-^CvG%t5@U<mh9x<^{m)_Ln=M?Ow3YX>f994wfag5+jxiRb<oM_7HIk=o5I!HJTV?eqJ@d6fiq0>O^r=TW)J5!KrKZGfPgrgyFPcHT6vtW8qA<r5D7B2HLV@lo#J3vPf9XDG~}jtQIG?(cYM6cQjxHB)jM5y_MTY&*lZa2%XsEuFEgsT3C5zWz>UeYB^(tVPg#hMN*DyuCoOOJE0wdvNHMfwr}<c!?!r8ed{MrNE{XdWxw%9g}6yj@3M}@C#>)VK&8>7<~N_t?G<O+%GenCUh)(C44ba$jl<bz5xnLgxx+l-z>TVcUwy$7OaMgVU}3GuXaD;}Pmwd3dY>7ChpahhMcNt7WIB7v7F(hLteC5*DbT-yl^KK?jRnf_JRwD*WY%_B2(xJrJ4zX;=}<uCPU?XpCN~38D@wFdON#g4Zw!_~PNu2Li?%;k7~T-fibF$2QY52+i?BHavOzTJ37rOxt%>6(&gVc+Ybg48N9iRTO1Jh{I<ck(;}46@h=3W8)rv`I5(TkhE{_F=Q)<nZ$T5-AD$8I=ix{d9>jKaS4XQ!(T}KuZBo}ayP?}nZx+2LMBbkHwBn6ixlog2<1qNhYg1fg4Go49x0j&<*#^vn&I5!@dI2A8NXWS^p5V`U%*S3xw9)Zl52g^eGl}l7RP8Xm8ZZuytb=~wc7TkGBnfwFBA&v;d2!Nal8XgGTSEqr&jWVGU2q1bBDD$|vUXX3m@B<xkB+2#_C;bG0gK{NpcV(4_(*f4swI3`Qx*`g5V#ET`EfBj+H74vR*Ms^}T-4`f9g{?R`r`lu0`dfF*qjIelt)UjFs3C8c1{^B#L~knrL%Ezbj?AHF#%(&%9%zi!z<_!=|K$fL+Yys`(RZq8Mu;hmUC%KPMMlG37<_RRS)-rd6Hf7LTc*2G<lgb>UORVdQ5|`bg`1$<}-jW#=fy8vX8MvGvrzW2M1W(`POpy*~acgBzcTmBxo8ZB`-w#y8;%J-{KrJwq~Fy9FPG@$i-RK56R8PEQJq9CZpV}O}e%J8U7i)_o<}PQTm#g0zb}1f2;@^KxIu&%N+%F{%$^OFnl!8zk2a0Q0JgLH0M%dDdBFeXH0Sdt<9lDl)DQDP>6N)!V8pz@9-=m;SIsb6@*VGcv5*?3ulP602<FrOS#;?cG<Kk81Fj;9ugw{?E2I1KLM(DXmp8Y=y-N*_H4lLEQt%`CLeGkzwda`TLMANa7beC=R6eQUz_)wxQ+JVhu##S0Xc8~Bqg@mt0h$sxSKSMfLwa^c&MEh-bny|a*fiP&qZxHKCp#rGO4r2W)skZsUoQ;zDL{MbDbd9N}8bT3+~4rnlb$+Ruo>vVnSoCnJkwocNR*sF9W;~A(ao0DItu7mIZnhEYs#7py$R$x?D=-s%~LXVO<C!6Y5~TPTEbuGKJwcyj3w<RV%oW`TIH2*QSIG$7HyxrG*XAuI{dC?zb-1Ajb`CU^SA@xz3{!HS81-J068l0U$#B3SK`xK#tr-&ijH#DsIro#Tp*u!cpVc%7f!X^3EV(@xWcA&wY|U#qW6ZlQ!G;sj<2uPmTyO;SrREb8b)=4wn<-S5IXI&Z;sM7>|As@C2(w9dAyEq7#7v>UQPw<g<$`cdLj?ln}0rM+N6}XQtytm@<n4$jCE5x0scYH7*}obOs)=nyI$(&{`<o299GzVAuwP9Z3=;O<I@nHALD(b9SR1_aY_#9E5!)ltwu>aH}cV`lA0@J>n)n>xQp#@nF1}8&k#YRQC|s<0e>SPzO##0BQm$`a%MMT=mIL4C43>75~AM?)YDeqLv7qfKqtlSI4EzNM~q%mMJVrad`xs;!i6?HOtnjOn}o+VdWGGSrgDjMa?itoUNHZce7$fkVjr7mxYnjzXmtsye63pMOpF%LBw)c1nwiTtTvZ)WwtittuNl_<Ils{ENC#q2AD9_jzM;4O^DPqHN}5;;Y({43b9U<MXh+)8Eiz`97UjAMraDP-nI*PlU!Uu^pu{eEmV3CQWR8D7xuklV%3El2wFA_VT7x~kry_LoYxfGRxcd3d>~c1ted9B6>@l2gu-Vaq^MyPq*sColfkH>e`r61YOHe@jl-*^p5lfVZz<L=Ez5TM+O~8qdrCjURl+D8@{(aKHP?5`kKJU~ZG3rEgFb!eu?BfDN<q@tys7_b8yq8L;j{uo_g88GEHQi#78NG|eq5nWKU|_`v}5v|bC->vPiuL#g4sr`WJXpi7$uIlaGBRBKQbcjXyIFsm&>&chOHa|9rY<zM1KR&8j4k=Mw~R}wCwmZf-P`+{}G7Aqfq|aAFqNy6sU|#b94#yFF6C3q=}i^_!V`(mz5Ga%=t-7potNWUX{uEuZx?c)#QuBm1vS+veKILOpWEVghgo4C8AEotQQ^Asn8fkRdOPT&Kc(z-$hsqcQcEu1Bh83HnCtJa2RaXxrBW5)(|_RD+7AsQKcLR7&p{zNTYL3K)5A14yu*mhJox8az4rcen+J)o?Ky{H3Ct|n*GDc^YlW-bykt{KD}%?rlTcHJM#@bB%c@{u$9!KI%4{=c%EuCkZ-IAMy*+hZF`&9q!Gnlp$)ETCu<zM)GbYw<ks?Bi>u^a?#KvVHe>KY?Gc=@6vA22m=$hn{A@rqkTFj=XxUF(CplcJ;R-18(ZtZqqylorAw%k+=u6R!Ih+g~k9gUIl)nH2DRn~ACg!@az^i*b^$l1U$%Ve28uLkzaW$=E)ZkG+A`+JQvB;OJ7+@jc;xRbop>vn&2{x+>g3LHIx+}H=U3lhxcmL2#g@-upH30{Yp2!j&a4ZaWI5s2N_CzS$aCY1~bMu4bvTgsD61$+I5e&};>u;yg2QF*UC2q>*j9?dgyaFur+L4(Kj15tsUuyT_bL3AH2Z`jNmFy=^C2pLAKDflz-iSOQZj6Xq#C-j$>4Ke=N!}Xd$yY=&j03tSs{9jb;HS)*#J=;xo$}bt#Nysf>uEQnZr9ep{6FL_?v#ZC_os(bGf)(a0^u0`bx@+5%9kR*E`&&xpA|$ZgTvwHowJhCaHQxa#xL)np5dQyx^zppMDUV+W?_SvaPZbtG6)hgLh%Bt3cj+@3TrB~^qAttZR<*u_8X^93=#sz9;L0csYw|<sz63j#aZ#4{wt`8P@gHLhS%~+k3Y?@CUSlojL5MF%24kOZ*OlG<iiagjlsqD6?S7rUz(3|p9>Z0zQM~?jBE;5EAQpJ`V55^WtIS(OO?c_$2Z(8=YqTB<0Y~S?}-LC%|bQb*D0arA=`cpM(sp>223N^k8XEGPq!5N_ogP(L)z?>zA@U7yOA!A6^14tyy)$bHXt(;WX-rrll~xx{wl>J=mRQJ*`^T>%I_R}EE!J{YW_HNeTqA(+ULXkW2bg!pGug!prv9zd>@xmyAyuy;7+g1_4G>a0=NckC9cCVWWkp}Xxq_auLQVSQ_ysVPShQB(z4n9Ii)@ZhS}QrGJE-U!#`3+<^{z9LB6t8E9QSbVt*?xesPL<50ty>=Kv_8{>j=7ft6_S@<xb7mT3i_7ydIw{zh3Go@eJ{G6?0UB_<gyj+-`Km3F5jVyIa__7c16+5{Tc;4CideNKb1-h>Dx2IC?p$X(GjO&6crb@(`gSO(OxGr?}&x144D4PBR*P01tN1AZF0X}6X+%zF!lg3XEVs7R?AkNEuXYHK-$cdZrK3Yul?Q;;Fma`|wrbias|D(O}ywdVLb(5rT%*4X!*V~$~;MZ<B-1?5*V5=QNpd=s;)j*d3zKI8VgFGw_MO)GN?Y;X>X(05zj_*SvA0z^IiJA77J0;};hq!)y-o>O!CXw@%S`UH3(oPGzE8Y8IFg8@c*Q0<EFt(cIHIW;g8Fh1@jSwF`FUzQ9#Ee3pxo~-*fU*v$<6-7u)2_j~s>=bSy_^)8b5XP68nM;spK%SIu&;8HxAV4tIq%>BGfSBry+%@KN^@(r1QOn%`8@p|NE1hyEjA{$Fm;H@Oj~Jf~;NShUPafGfqt>R*j&=cm+qV20NTZexb3iB6kLaD;2u~#LV;M(0C;joF4nqm?VED%TYA0uW5>jaUH%fR)q5XH76RdSCHgh7ZcIr7c7%tXs{Sc=s;+w9&f3H!9o&^YNzjQZjFcPmi$_<kVJ{@i<jP_+xud~Pnh<(GO$RyP5WYcXY(cm+?UvBeHzkg7BQ(tB7{WS)3dxGWRp><GBTC&lE6^HU0CO9C`=d@_B*W<|%$uD*!Cq@7_U796>Gq64QBSMdc51pW2P+En9y#sW#`7>a=dOdo38eJ1Bv{fhHk7@jgU?W=4EqX<=3D2RxWm#<*pVP}v8v^@fM4!o1zDV%wKEaK2&5$mDBY-9IR|KvEj{1o3FL002xI?M?)!2{Ov&C?lZrRX<p)s*7yVXr3t6O_TD<hzZLBg@FeTsEz)!8iGE{ysayeg5Jd$w!C^`o%|anelE`T%Cb66?I;s{xa2;^roytLGVvaD~qUX<-0Lq9ErcdCN#wO1DpZX4U{-aR$i#ZaIcXILvzM=IM4?m*|Ykwb~aU*65btMj47QqscC?AFMj?E4X_O7qJPb_x%({Dp*N@aqpEEnXM=QW}iJkcg+FaK~X8yP1QD7T1_1Xy|bF4$A#1uQO70nQNLWl%(5`%>Rr5|E%sn1Iq~?x;VppwC*L}Tc3~D<xvzo1VOc&7F>{Rb1p9t^6t==D27)XKh(IusC4?Nlx71?Tq8V^`B;V2zt8A%vdkjZO9An?LO%>RJy9A3L?i0q}=5UN3;3wU4y~+pGlB&1sYuVddH@Mj!pJ1p5dDMGYG*tOm5%_A^^qIu)r9Y?hf{%QUX_k&=jYo(kg<caMA{Dctf@u%^H;;@<5@!2rz6wq|j4m94vviM%qpb>af%6>^Oeu5mC_7(|-}!YDXiI_Qcs)HUpR>{Ypi97tXmQk`(>;*zMoL5U52yjv6aPTe?Be=*1=UfZNo{P^{GgB-f2%fdcj-1lHbMZZc%r^Kh}|RMm+;2lUa@{CMBXNtae0bI=`bOpaT!I3wQkdD3UdwzbGA(s)%Qk`?GgqhOw!H6&sDMk^9?g_rgFw)Pg#tGT+>j~g>ikm2@Kso+6w;Bp|M?$oR|JqQd9nmRe%}*H-r5q<&A$k3`0~JnDOn=y1*1G2d>g^+Akz#3`lp+*6Wa1PUJ-ns*O?y(J&yD2-D0DMz12cDV*XU?7UJAXo`6X2uHQY&_H;|3H^egfxOU0JH+e%dCV#L?ywUm)FMF0T2%vHzG$SeHtKI*b)*%m7At>YqvG1K#E#Ij!}B02<53qpeme2D7cHlME3uVuK7V#c6GbHI8cp>Xxz`QYQi#rabK%J&5FSI$w1gS~254I2_OVV0f|^)*`sf_fQnvwg(f3A@sCSaPrLM>yOWv6?(fH?jT;4i}h%C#`7w01B3gDK`a0UM?5af4Baqb@GVSy^_vx#TQ9eY@sfn#$>&_{)0QPu;EHOQ-9(tIA!-i_$=Nl2cj$BH|s$LOzr_6cl+P)<h4m=%iPDt1wKjDL6ENe<9JZy^QPfKbEYyBm<T6SCSrl^G!@a#xf?MJ6iZtgOTp@qcCAUptT{Dc(&;iFPK5w61jovIy2K7t2(_X=40UASwcbN`VvD-OjA?e>IJ}mq)@NQ+YF9s)HyvJ1$$vpa0Nr6&C!iVc^zy<<cPD)dGY_T~KIPn@1vLIRq6m7_9*rKTvD1wfBR>%haxo0O36^S_>6SYAT~=Kb1#n*PMr^oQ=2{$SVu{>p|p(UCV)=bx<JQaDhvr+4?C>*_ymB<|f20hEe6p<#_D|M2#_g!l%uzbE3mhX9LJ;o1sU%S`;g#+BK9YAIa9)O!8C&v)1Af8EhcLESwU;hD}VI)ufF5kQIl!*Dlp?=63pT!^eP4;UV!veL76y^8p)b04<_dTMjXjz}!>er?qc_m^(u}_Av_Lm7L%TU+_lPTW}<5edNYNI?rQzHKv}*)JN)=mb$f%uX%NEc4i%nYo`F<RPR1M^G2rG32~e;y#i6?Iz6?+mG@J#sAr#i#j4A}0l|gRy=CkQmm_+^z<nZ86epQT%2Bo2VDdj|k5S+Je_Kh#d`^U#!P>)KSlhBgn$j%&t3!oUg>~>4JoporKLf~(j;cbmrQT}RjA{X;U%e;U1LEf)BF;8j8g7d^cGu#rn&cWMC?grC4YrDSW_qK-JsMmuKm0f>eVe`w<04S{;mTm!$>g8el6LjUq=KPz@)P}tw#M{YytLlY$$zm!r8zq^%uvuCo%oZ%f<~lvSm#L~G{zWVt7+TQW_RRRENVEb4CJ)nr{jJy7R)TLeNh*etj?ev-U8Xp%4Do2;t{D2x01d=-a*$|mu4Px<k^X)_o0rKJYh)d%{+0V!gH#SX$lh+(H<l80klXR2Fji{Iq1w~?FKXnmD8@U7(5OMyLu>Zc7*ZiD(K^d<>-rjle9MN{s|SzyuH0{A}amkVrrD#b+~GXmn&T}?O@29tiw5oQz`?O&w9;v3t-UdnwyJyyS*mH+O?|bR^z1Ga1pJYR>#PRwCsg9X)ZMf3}HCr6b~S49p2h$JW6Ti!0&ARi)lxDtst%#;r|F2-^Y)Ge_T4YQR&M1Gv0BbnHaQ!i>)|*ZW@sqGfvyc>QLWhw5%}!NLnB6?~J|zC=PL7)v?qKpGi;j_7&nt0Cnk)Xdb@+BH~#H>qHB2rWw2<V&5~=HflejHr>g=)Ipk#-s`Jwp|AaJ`wNB#+3F^jr7OpHy>tfT44a(*Frfp9T0!KP5I|K6j$nrQg-Aj>&Way;=<c*bRZ+VjR!-T$Ux47$laB}zs98palwhtU56MN9`6E$stu8Z?yFoe*UPR(w8aEs16`G7jX-Ez^HRU!(+|hlTjPCfL-V;)i@Ui)TY6(<LL^mF?4>lVYHP^uoxGE;Rwcys?6rORgKSoWe8VwSksp4*qOZA^GWUtbL@9ToYgFdz_m{SN@GgwJ20{|M8$eL>He|wGqgDT&l+7uU2mOK2Hc|nJBSVg^%#-5sIy|C<WQj136YmP9>e83jhJe_DMG4kWy#?Dj>Ww5?LcpJ!|vZ`guG}f1miLT&#XpRE5H5T1>%;)p|7Yro;ibzG(WN76b6l0{Lt*#-nn`QjSt<B(Z)k-ZrLFO~Gk9CbG56CEDf_vbb_g#?aq<kyDKGm=oj(r`^<*5!{QA}~=Cu>YbCo~rx*J;>a^&uhpW?op2R9?Wisu=KKc)S%Gw^WU3YBqMjP42hsVqy5bg$!kEtONLv?hWs_uX2Z9I|TpOY~EPJyAEWUkm21Gl!V_ncJdy_z7wv)kTF!60=eV&U6FCgh<q(+Q;uQo(=l?9&x_`+6F7#wVP+ZdXTwT;H<9GyTR2X;*Npq~)E~sfr;`beU3oL$MsVE_AT{n)9s<nhfm1CVPD&IerJYm!z)`s0%*z5O-X!^f*uuu4daaX_JB5|A56acjiU`~a8O4=3|LLAQK-svTo0c6aa&G2O=5cjd<fgCAlW6ByIJi}SFh+SD*;su4u;*W!GzUecBLsU%FtDKA@#@dJ<VG=J04Ua1pR2Fx5AbFY7=kxk$BDHHGWn>Vs-`Vk*zW6VgquPcyY11onq6Z)P=`la4i@R?KIz(0DFC+P{ZJJ+MZYK2_4UfydA+UavC&pxl>b!PJ0MLlFlO<llHSi0rAE*+wGP~p?d{9fp>nB37EBetffgX0*H!HmnlV_W7$l2E7jwpQW>lp)K3jsale{?Y1?)p70N7I2MGQ?pZa&4+WAtCj0zY|>Pz-s+$%^IY?%9a^ZiF^mG(l|H{{*1}9=!e4J6v@DRqk#yD5W*8|8!d%T2u!E{T4oQmQeb@n+{~;uTr0K*<5J~V;J;N(}=N1{P$1laqn*8_1!IoNRdbHVT8}I{a~@Ow;InZ#ig4Rkqykv?SQm8TF_8*__OnHNgb|><P5}k5xgfMr{pZWS!yotA+Vhdo9MOrby}gM-+!>pJN_zt>PHD2S0CJR=-4cOs0y1G|A64|R1}YRU>WNezQr4&=gB7Yo+JGG5v0B@|Al;tT0?)VMQ?&*?;-QNV#vxiIxVf02#)uMo0I!q|3?2p`KzuEGgUb*fwWvnJgG=KaWXWiina~ywZsI9$CmZqcWvzb4$Mq=uN%m+B0OsG=$GqprSmd9?~^1qUm(mF+npP{P2)xozICB@ZI4Cuj)A8rmPaU6LbrmJUPNcu!YxESnF-Q6NCs6_|Cavr6xXS0DUJaXumpVq{l@GYU^FOL&90`343DuQ*3@HP8yNmM5IGhdaR4V<JER*>*(n!felj4zu#a(GDyOO}6LU;Bd?T%D(ZmRYWQLkwjcBoZJi)ournadHd3p@(bz%H{d4e98ji;88ov&8*=%VhEwG2enoX6Jq$Eo?f#GCa>xpr*ZeB=f&of7!=Da<AwhZrNcW?UCRZQN_ZFb!v$;mBhZrH7ddswAKs!)mZYnp1imw67f|ttQJ0`-nD;pW6Mx@)=;KU8xd{FzZ=hyI>+j9Ys<Txd%{PyQF3Ud`T0Mdl{<SoYpAq)3>0+O_S7Ia@LE00k~0EZ%(|s^uf@mD_~Z42)pk7z#R}IP-nm&KZ-m6BufgNhC|PbtkGe6&<Jm);()yhZE8QYQUG4_<mXx9cS6OdeLIhB3ZFSQT})Cq_zIyegZP3YSh<_@Q4-DWi66G3!K85I!b%R~E2-kM@Vx!vF(0S5VmFDh<le?7STrhNp~Zj#b(Dr@S~bf)HbBeCB2z_s{YQAXD~3f2lP-Qm(AAV8S~l_Qz`;~D5DYL(r_vNcm`H2r-5j8s1`P`e+o+U5WKlEdwH;v-P=b<MhhC2J6~QXuG=$=kc)sp|LEVWd0Lh)G^V@cuX`FX03ja(aGy6~`$&G`<u!b?X;jeOasJ@wzJ-?K`#NF{S+=<Q>ID?HlIIEz_R+XMRVf(e!t+*UbY*j42-@sO(fyFEb_o;19(1wKBimw=->F#3}$U!MdspyfXOx~p0GJ$3JN?h(>vy(2x--sn$=k`%=gb4H@eoS*nR2{<PPof^Blz#o@v%CpCA?4DkC=!XlN^>yX$r164Scp#%6=#&Yh$STQLA2uy_#D?HooZ7xjWUXAIvH%#&@iI0oY)m9doI+2BHfX2JZiNuazYQR$S-JjRNMf{7E+=Z2q;_Jom49QKGHInR3{0J%za7eOSgBoVEGuIS0)Gon8SsKwR5yhO=Zk(i@2_R5v`R5GPf_@$tt5cu{>W>J9aG!1n4NL6AfeXGsF;F1_om%Tt6vrR25*eZl<lg`=R^z>Fo%A>l3j8Ci8}BflWkBi**QXU58hElOy~lrCp;4mHd#XDJBZ?T&AVb1*fIj2l&uXtE$r89ve|<xI>yn82{)XAIjG!#7ckRqqNCEQOF5+2x=6yyrihXE=2|86cw#t`MtxzGFVRq$p05+SM}SJq9{6ce6;vLYx*SZ@|i*zI0uVP{DI_9&E1E$0XJ%$9tTHP8}++(?sPsZxm8vycr-l@6pc9#!OCBzP(Mz=T`jT~GiDrA)L)2SrTM;4`e(qL##5NElOULC68(Yni&YXq!kmwh49)7Ryx7~j41##5<8BrFfoP>8(KP8WgJ8X$qiwTKpQ_Dc_zS5W(Y-4LQ3UG&JWi$s#Y~C889v1Y9ujp_G}aczcM;L+-4UwjEL$QA?v5eVs!umKUV+-tF$xeIoT|5+{PJ1I*DysDaCTQqSeC{V4OPMWz0kmL1oI1_<dF;Fqi7ejYt9i!aKuVw87$-rwY8d^*(7C^XkL~Qdyq_zAlNfCLfcIp8Sr!daN&<C`F%2{r(YR2@7e_c7Xjy_R~hazt`)T<1}f}Mh8~QwTO8tY=SCzXDO&*OHKYzXcXLEy8QXC5cA`n7@h{(nI7UP)OHri~$E}lcU`sPamp~D#zAR!jm$TvYNvI29XQF*Nd`$3W6}(vX2e~LP$i(4Y`k32IQz-T<CyL1ICnq05n1yH?_e*w;h1f(G%8b<-&xB7zW~eLLxklCDd#?HxE!EE|Z+`^+PEMk#o#Cb3>l)sb2P?oJNQs0=VM>Mv-FsBJzGfc(Z|woN0@4+5WkH|G)^uvtH}z}G$*TdTeeEm{Tp3QJRmD}}5b`2b4gS`IUH1G|&@$zf)Fmf81gd!-voQ(CDB4Cph``7)V|J_2Q^T%Bq|;l=xNDw$+-+PhO)7B9@&>xIz;-*K+nzhv#)4PQ4F9zd_t^%HLQ5gteNf?d2+F#>WtveXQ@i~!$07yOCXLR4rlbBZKD=4A{{K2D<Tx(xd^FDC5cvWOT|E0kV|k*Kc)A}gPt~QwR~dT$q0g72qrs`fzgmPy7>+j@ad0eRY=C4W3h3fS%DkRL&1*^#RS8+vB6ibW@T{Ng(nyx%W$T6riGZf>xA8PFnG`olY3F4{Ur9)kwzw0gdI(xIA)P<-D(R_sdB66<sB_{Od9ThP7xg;PC)n&mFNa{G^}}Xs4E<?1G#j@q69l7;agF9U(Ug11mKkO7s0u)ZA47L(agqmq?$kW$K$8MJS`Vg@9j1y6z7$~4!p>9?{;fLQWqJE|Gv=ZqOiOFHsSb^@J&AXVj}1*PNwa1lpwZ`pC9+P3Y@^kN-1oR4*1^NjNce-s85q>Y@l}??=G+g+DbV0zSl?m%npXIN@(CZU<f)Z`2u4Dh?;V%1qs?eyw9CVMg1*^<pJKa3K)c>b$S#B=p9Egpkm+BS!i!&!kN`qSKE3jowtg(p5JF<Pjyn>Ll{-@8t5D~7L7e5OYnYW*t1ekMv~7r#=?85gjPrYWVNs`FHXCw+7YA@rgupf{;bsXLU6q>DaFtbL9D7`wLU$M4Cc@PKR!=!%yE9MK^1%12l@LbSNb3`A@;ER$yC;2#Dux-do-@~7-~tX}HKAWvyE2s?$kI~j+y7Ev+Fs!fR(b&G50}Wy0?67kFkW5`#OzrFfWOv&(_}k>!GNH|a|hGqBg9im$GYpyqK#%*_9Z0^fSl<s5OJR*lz8(bo(akywB1=%MkNXc{#`3710m}Y8AXi>8)~l#IuUNxYMk_PRaU-(J`DwyJ2$TWYUdi3H_vAeSTdZYlb<8qT^<s~o+c<YLDr-ihA7k<*riihfR=Ys+gV<EC$Cg(x0Hqs9r<A#3oZpHQ)2~VXU8+oXHKhCw3gCmCg&uEe0&$*(j)7&YV(kR+)Zk({Ybx|6&BO^)-J=6o$XU|f$Ax6p_RGt7iAPDOHy{)SKM*O@pl(s_xnyk_j%8cntP^;%fc*$d3W{-YM5$(%B5uDzPqls>VMi`ZJQmf6}j~qXH?NSNWu2ye~NICfWRIRoq||vaML#i+at96fzsdbg8575Q4~f46~+8Se#8{+B}PpDWP{K4)l{7L{%SRyVdSJxYLH52C=pi#*99U)OR?;8@%ZA~CN*7XP1GXg%Xc0I2J$Zhoo6TWPqUCRcWwf{$CHry|06t>=}KBG(lGUvnhSc-{JF44M%+k&X=l(2pPhSqo)Duvo#y!I|Le7+Xna9YdX9C{uPEb+{-Z7|C>aLUIE3uppLh6;X1k3xrF;3*7efz-s01Z|di2Q4qd0fgZ!rUnjA?2mNerb-gv%iqWdRW|I3Vax9CC{Y7C=j%)>e=Jf>Wi(KuCSf=mA1j%19om=8(ni{R8-ypSB8ol5UUoFRDBFlFr>38B{~EQ=_X3tsc3a=zF%bK58+z;@^KrKj+m6hU^_<^>qIY)F}!Uo89nGoYXLam<>{@ki%mh+yGII{3;Mq=PzZAI03}W>!(F>k6$KSGN3QKbkdXmD<B_F5BkD}20@mRK*v~c`X$^5E@7EujzE>rTy`r#p$v(WAPn?Wpo`u@qfg9^FL>mJWjKl7T_?-fqA?E>hnw07`f}CMsz|T!0#VD8xyuNHrZ^zB=lNm!bnQ?;n*loSpD>Uy7zn2%noCzY*0+*m1vxCzwl+5eQ`mOJTBYR6$U%UB9-jvj*5FU~gtP(;z_2V|ni&AuEpsue(?&?X<Rl{0=pf4-C$8OGW;t~Fs?85aDYhs(k6qT09)bFb2noBik^JU{M2R-F%Z9u#&(zU4KeaNB2SwE@J!7~TG$uw6vOE%3EFRl_vo;S^Dr5*uQhfO;!lE7cY~nC5U-4{?3`7z74ySG?9BW?!8$=M~ta3iqVZterTCaps_5OzifZ=$O7O621-YfFP6X>cRh1{7Jn{o_5aDP3HRQuJXPI&BE&H0dX_FmIR2qeYER`mk)p6x26XcBG&pYZIj>mMnKW&iqk<NIEiKHRY^ek-3H%*%<#!MmZn2nXC!<53kygDcz~!VGWmm0Lb+1DN<W(2a?3V@lZg$1M>&nE}YB?2gVnE=)nDqJh)zV{mw>M5>?wmO#<)J`$&ONiR#LMKJ;G9aC>nZ3f8L7hwhtXDxlT?v1^;-4GCUG4~4MKLQB-1tauz0msqSDm1JNoyTR^F~D)Flwt0Vot3tQo*ZZ&#iI5t!r{V)_zG5#1L-7XnLKOVH$wX&k(-TsVEnU+*ivi3_K=`r=kA<K*i_fDkCyeSqwaH6o<1j;k*#2wOfY!3DA{nYM*!D;ijBlDNMS`Bl;Y0--RC4WWrR(DO1NmI$_sl19Uk%6&RsE~RU=7RMIC!J1a+VOIQGi;EN)GMJIBph-Th$1W-PGIT3SG;=Xj_xu9!$Y-CP2JR%T#zvD^$|%9TX0jQXk%g+m-8Sk@W}Q-NQTX#n?`L}|9XtQD=%F-$O{IJ1;Xglhd%2|^O?M4UzN)M>yE*{p7E;YJq~ph;Kt!)wJFHf^B(Jyy^_)Dl)+h;nhO`X$?c={BNG<l5nx=?t4niGda*`um=07uKh%L{Oee4m45xNI6G;67(-Eo?|s`v-3Py&7u~zS(FEWJe)YF)Z`$$#V${^q$(O1&nKab&|)2vQ$97B{S`iNTtKMiaTOO`^^pV0d~hb5#Em$YH1T~KQq6n}Y$xS&IH}#p5w8vG%N&0OeRYAMKIjMfW|%wH20%f6!5ykPxiDhYhldFln%O1QdHIrr({?PLdRdsr@KU;Hqewsl-Y+<410Iy-+C&*)e=8=uy(vt{qbT78gk+<6j(cOI{86U%liKw%Dk>aOy*qk3QlxnQv21fkS{>OVt=r=flHuME_`w_I0pPMihLkB{z#k01n2KJ(``|X)Bx26wowTniW5PtFc_6D@Vhog-kaK{AO-tJNPR+-5hTNz?T3fl&Z)i;5t{#qVkAMpvqzrJ?=MV?Xc+LhU?t53RGP^49)Go+A4APe7eeaYadp{hiat{jYm3Q{gjd65FpGj!D&JUxEyI+)UwXy3>)M1aDZFKII2vZeiG6{#~)19mhM}^3H$W*q>B^ZE)y0w-(YgH7(nSJ;-bJ`ZXs1wh(qFcQI*o?$dBULjlaj7W`T!m;(!Fx>VSUf}$ht0%m!3i7lUOK#g!mm*(dFDQfq>1v8fhg<q!ItfkJ}FFwgzD6s`s<9p)(W{+f-)}jlL{hHu~X{qf|4?~s~{%E#0t}!3D|pG_5swY5?~5_d&Sl%#&~KjUN|NZQ1X)`NSf%*k$P+VDN(VofJ=ovp{RkBH-ey7s6h}E4Eywbf0~Y`w8{rUgi-cyXAs1YciUI{&%m*<U_9<{FBPE!7%>zZ>>V&OD6E(4M<NY9{C<@P7~XJ3D&?t;9pUmT65-NJZO7eumt!H?RgKuDrDi7VU4AD@=nJq!Wdp3186eZ$=!5I^c0Ub!sH7Gapv=vbQ~<&L(<psJDpB5M9xuSFffA}Fn7H+9*ZXn6;|uE(NX}~HGB+RtISL60*rRUcUsYsXhoW~VP!ED@jJ%izhi3L;?6x{LGIZTk5t??uBJzaugEL7y?nO3(Nys_c9hRJ_TF`KH$f&|dhKLQBlvqm4wB2)D6ZAtY!J#+v3_o6%Cm*-!Vj##<^=7!Cc1sFml<6+lCZkFEa})wZoL(caH7M`(y827G1P;k<w5Eh**e^KoR7>v1m&@p+5J#`-Il=k-m#JTbT8ra0Ke4Vji$@+t4ii;DpI~D#>ql<j9K_Yv8YtygS<Vj}-5@sv+_hh(lbex)7Px}{M)Q286q-8c!G9Q$U3LPEd*wBI$bKu~7uw{^p%kVC;}kMB1VZN<9v%IpNOT*_2!A#wHK=m7vcZ4($5PgMLs_=irZ9u#YgeiX3h6f-9(5uTyJR<`wbPOmJW1&2>*5R_33$ugHzV)KpcPqsub2awrb1&RM^_GiH`H@A<(w~u3~`#xnMc~rLHihB6V<M;LwIEZR|t>KXg0PFtR#zevcNHz1QD5F>N5P$P_$f?%jevvZ)Dc42FEGwk+rt_7<trfG`P)gVeyIt00#o3XvUoc;Nz(-j`|}+@)}YeLTNx0>kuFpN9o#*j{8vk9h39LrlGX>nCr!|w@wg7)_EGc#4idE`8w1!CVOb&M*Dl%p2$Jew}9=~GkPs_0pt~pqy)VA+(gL%8R5%mLGS*%SPTC<DSqgvY>9CLtDsGy(jgaiEK*%a#|Snc8AHM8CSXK(n}5X_VX0JF-r>S^K5}qBc#HE>b-{1FCZ5h2&~STPosTR5fCsex0IZW-os1oRL3ezvI7lOBR@);+6L$<TB5<;&VQUwmP%03wH9W^{89Mi9B|5mS#ebM#Zdy>J5=<xe<U9v=3WYZt;YtWv#};x`CXIFS)4Cf%{L|lNVrN}ghKHV&8*<A(kmbhbbm_{uF_nF!NzY2wVM<k@h#3yKLuW<uF?PGxcf<8;&r^xY6Jr*&MG&1|sEIc7g;e_>(Z-m^;C79s08Q6O+6dN^oR)3blE}u<U28?4$pvlrs;@vh7U-d~@ZKjh^aXO*9^j9sT9AhK_sA^jZvycx0{k59N_WVLi~s#CX4>F)&{KTz93tgZ@IpN2ZwhnUpw47UKAlxsK8#>zfuHDg6t#FgeG{mRdY~1!Rncz(In{M=JD)(3LO3oEu4MuY{*;pHAoMt4<?%~5NIG*#Z3evN3#R9d%5UgPZA%cxn&L@}5YWkA^;1Ae0ztoNi)>1%4E~v46#i!$q+^MPDb3x#rVFqIi4XjsL|8Z(UlFt1hgb}`X>W1ztsrbva404hyV5~BLyDb^526@G*b_yzwocJ?Kv~!g7P5XaWH%GQ`(=(bbqmYN?Ww4535GA<81$5qJeF4QiIUeq454^I-Q=eu^gkQ4*{bzPcbGxQ%^)B5&HWU0f+$4_=|Btgv#r8bSn-Z$C$eIRNt_9?u>%j`j(sakBC6=&=q8AQ#@_|7P8ngld_RCYm#7GsO)d1}b|{4i;0Fjb>SRMkM_2hdpS)s1?X{s{+t6bkX4^;Jw#6VtB97S$RiF$=D?qvciS85%i+|o@X#7KwTr3k4mYD}4O0I`}GHZ(^V=s~sFw)%m#IKw{xL5*^P$+P(zN|&GOmP)<&rS?AG+_m0)PyY@e!D}1F`_PLuP8P$;Q9-<ycaTkOb-n5l;MmVAhSZZDh&DjaX0^ub28sr8Zxy~d>_{2!KG1P<5HVsACj`HFYw^#!NIW~KNt+mrr$HSoeLHQQ0f(!LtS}*{IYP|nH1LcA;l3);xYFLh+~l~HvO_QONnHVIm|OA0ht)**nnsw<GrR|7GSAPhuk7wYh#M=6T%J+4rcHy1znFFwGk4LJ7I|yQ;02e4&TN-JnlzA0PD?c{RR!pV6HE8B#+C=@0|M$m;zf>ob1h?i}{L0hX=_HFSxK^(x6C%j+!?^Iy^a3|3PqPg@$)R7w(X^35~zZzxFS-(Fsn3tRq&?LCCqACvq4#i*Nyk)H_=Rg^+A+k|H4W(xkWttz}1x{_Ansc27Uf+zX*+1vwQGq;|-Im3_Z|72io!_-7I9Sn+}-?|<s5NkZUuLSCk}JULNe&hLLlcf8@#=yQu{9R3CA8Ag~;aH5AlF?$zW&By#178;C*2l<bSS?po!l}13=eMU7T0F!$M{Z}v_XF^UB%GFw)GjTC@%!T!JSXPGA@E8sa|B>r#J&3MsY%+s!F6kWylq%pjs@9TyjaX-*q<gix{;fh~d5v&OK(?0ZjlhmTAKlR(Xjr$KjcKV4qTr8IHRw{9^*qeZtis9YOfhnKW1g8lR9Q3NJVlvE<)2$@$tT&oFN2xfSJ7Nd&2Ci<2Xr$wu^_HQ!lzT*6^KsR;s*f)(BK&pWYc}q!e8s{AiQdJ(q~Cd89Tn?hj>SXFW8Y{v0+%1W*zH?)bs6yQLN&7-!Ra2nefs-^Ajvu^iZJ0grOG6iIkErq9uqrAtgx+eJUKkK^o#!7t7;YE6rvvEC2aEiSv8k7$Efb?zPI@s$6y)0T0_bJSawZGRg_{7lGxzW!+*pA=qQo^t2Sp#lc-P>1&6Ycn6L}eQ7YHtWdKou12Zg1~n`qO_4VL|Ck}DxP!_1UVSFo-{Jyai*PZfd~|F<TmQR`kf*`b-$b>x2b??x_<=*8aG{vg)o8cVE@d}0sNhvd7MRsFiww_ghv#&Q+f+}H76!9@4RUs?;DzQ#)cJ2V=5|#GfOqMgblf->Hvyd`TkTYclq|ZE6To4qz3QVpefc2;fnpWGl_1gR$81O?E0CH|^8dSO$B?N43HA8;Z4}T1Nugd41m-+py|d{r-IM4t)g2V^f}Xwjs9$GWxf{xAG3BXnr@<rFA>`w55IU09t2R5IK1vpDl`e2fb;x|lMiF2d7+dCC_75qJ+s#Ph-{H{$_ZMvpzNw%2=p)!OsVTx1k~ng(knW5f<BBjaleXaVh56LOjPF6n)`krRbO9-xj8BtFTf{of`lN7P2GXRTua-n1%dTWa9pQhZJMqfRkprX?wREI1t23TmMgNq5Kk3`Ibpx5v6960V0}A~mP=nyIWH#oMCqerX#($Y~UaI8VUt2%TIsSsGUUgnz`xuy}i=EbT?L6Li!?shxur2H96Uj+LIi<9%KpVg^Ye{SHwjcYHmbnYDGPB|5_tsHfCsO2#j-?OQ<lWoi&SJRotK?u5mxA?_YA?k#b)=lCIrv94rT~)6A;E9FlfTcK#GsJzsIF<^c7?LzGvks?0pP}4d~fH*w>!ad&5?wASULq54T7*`sgux}Q6`VxS*I9BnRyzJ7JiO=mj=QT8uFbch%fG*Z)#r{;lkOb!|@PRw46j=pDA1HY(R6!Rxtm$D6fU)L&OWWiDwr>HYn7DW2Kno5FL3iKz!2!q)#ldcvtgHf9WU`CY?fbkg4kh7Y+teZT50MW!Tm0tC7T)XfS4G#ZlMDKjDA_Vv5JQ4xRh(^ov(yqwC-brSx#!<r>fp4CNz&LP;69;Auo?im=-qj%7hyi15J(L=cW=$A~orEGQ<+l?|~Bf&i<9f#8vU?1v{Q9jiQff+m8nG{!2K|If)0n_tj<7Ax<+GYwUG{%-x^&RNqo*$zz%D0f!<veC=bIZ_&*Ym2qzZE%CS=jkglR+Y*~K`A!$N&<guk3lF$gG-3$i$W)6$~G$D=acuq1UKNMwV^fLQEHh3JNwuaF3SiSHM<$ErZ(?!0l_?%i}#OZaLi0X#e87%c>q<a{>ETT2rrLaxvKwxYcS#XW%)|lN<_rvtobdcyK{dZ*}qUq+v8WC=|aw%ppAlzW$<G&@}MMx)>}KGE2Gv$k)Z5_|5_DjCEPSXO4lR~?pUQo<rc?>?lrpRp$25{+DJ=%4?gpnJTi3UrEl=gJSP}H7VDnG)twr!jT>XXMtym-l4!H~t==Hv(kiZLa%IdPxEm~uvSEWpaTk#7E^jjNS{XDC+zHflHE~Dd9jLXH-p|nbLdMA<g6LdWV=Wn8XZ~j*I&+Xa_6Yux_dMTAZ+yt*{at0$=eE22x6=Kd^@Qpj{s!)(kp1F@m)N&>tM@2f1}BDS@m8v6OPLZpxB4ApIS`$x9t76<)}^Ke9mXW`pHIqcEQNH8MIhvqJ<8|1LXi=$lc_k>YriMTxH0gdhXk)HoipK!G9@(3l#7xn36wyedg=Tf3@-EmL`o3XVbF?TqA8!B)3FwC(5&hfiq&5IBA1A7W1YO!g&)PU=O?CV<L-UMH7#W4l!55Rt>Z7B%sjg2nD@jq1Y(lER)oLsV*G*#UV)B<)<~|~D}Cp~;eiO!0a1F)Ck9n6L1?qaq(9#evyDXup&V#=fVD86jz$m;9y!ndo;j@$qBlXb`$-?pI07i6+5!R|G!?c32t)WCx6*(f%$JqILqdYcFd9V0Jwm9EWKk3P1bGSDu+2+YM>bx7mDggh_*7Uqu7MsLoyxC773<KW0Q&6;*z8$fr}J;98oHD_;v%Gxks0e_uK3LMJETyICyZiBNMOkB%Ki<+VWv@1xb00KKGrH;MJ-J%5KMwL%cJgp+p3pK0OV0A<66fEv>bcyEC&qAI+Cf-rq$IZC=fFbP`bC`gavmg6*?hW@2qA)0a`LzjR4f%u-(3Flop}B&;U+-6?eZfl~XZqVVFeet_$Nv?S3p)#W@{z=Tz=e_~>+y)HaGl=Dp&b+0&?>bvBiHEw^rtwM6gLsh*M4RBESgDKw;qTxrTwGAAS_zHS0OT8qrN;9nI;EN7<~`;7a+pyTs~DwY_}>19njfW1vqNCEikL(jl`P*ad3u29+90mU-zi{=Jcbs7Lb^Tc>R9R1#I{j7WVVKO-PD_mR%2Pmim(DkJR4l(j8AYomw^%Zqf!wb<!;i*~i<J`GBz9dcT3A462Y;M#lR^3id1GDZgN3WwoO(}sa14`_y`s3A)1&Y6ixriVu$PWk$;x60n0&#7fpHa@g?hNs7$w9xL7zr^%Lxpc)LEO@%uGJ|t(LRon*+v8_wo(A8Ll<yh#z%~haoXXZeez>JjYWCzi137n8z28)VP?`-(fCZkzQ`s{uY-)n?syyRo^M<(Bv5e}Bt%E-X&vk;!}(5teTZswIyrRe+<s%YCSNo`<=!nat+oErw!8(U!Q$W&ELL=e@(_$iW4>8%C9Z6Y^!XXq<5Z1^kmQFY9SbR-)5+WbLwzNk^MNa_&WN=_7#-I!bfO#vk3|J&5`?TujHCgzMkH`ynQggdx{FX}OM!>@86(RB39xatB7s@+7h}S?I$9v20Ws=B+dcRVL@c>gh6^3!8Lg0^)=S(fBC+DbM)cx=L@&YMg@viVSFuKz<<?C8w!>e3r1j;z`%WhRIc3#UC`xsu*iaM9*8@_S!*M3Imuv>Y9bE&e+A0bFW_)q}yM<LSESCz=2AM<2VMndu9S=G^koIpzyl%kBK0QU;KDaFW0}{1&Q^U*25c?oifZ`a9(Xhv_oMpB{XC=vkOmHIR@?QGIspxWTcE}nhFtJ0j%Y@L(-3F2bnO?5Zf85dccaF`K#{Iw4X{e+#5)7c;(`R=RSJHBGwArF!i5M(8WhmyKaXWv3hI+D|<+R<tRLG_ZG@y0r89lk_2Sz$9$2QSov8<1LXLUA+`0S=vy>Ef%{=%qt$Dwe=2J0x8D5|)n^;2dMLY1tBU6voN%c_jB3roUzw;V>u^pw=dnx`1iGKRXTQ-GBkw)zp;5U!?GMPkP}cOU&``O$D=#6=A+W3L8ms2xYp;NkrRBAT^{Zd~U}BT4}Rf)uM<uu}4JgS}NKvmf@l&oGD}-6wG>y{pP*T4t?h#}AT&gJJu_iqkoo&t<bsmfYz)n{&}6>}Di3AZ4>PsZiPxywQu?iEZJL{=|Crsx72@{=d{WnZGX`F_({Tj{sUB09HOz%Zve{>VjsCr<t`3mNQ3vY0n{A(!4Wi8ora?rnnur6tBmugpm79P3Ym9C!uUgJ?bl(3V&Lt*xmL>y`=!Q47w_RU)gjW5&;~DT14u$+)CbZO=++zu)<akO_jTV^?nK_;75Urlg9!v^zn)%I(mSAG!9Ww$X<a7jB%O=cA9Nz23OthW7?XI=E+{9%TGv>mN_r;%G&)1OAzKRai)p?x8(4AAp}d`KZ{tvL@jBc5%#G7baCc1hKL7*UV06}btm0x)o<JEpVEPKPv}7O!g#OhUMTH6#k|-wZ;qMxqj{MY)l<p{Kv0$s=B*1j2-r>}CZC*m%||c%mi5=&CO=pF<m<k^R{C&aQe?5IX(t7SN+q{zZ~=q+7LVFtX0F+hSR<xvtJSH|*-7G<1aPZ5b+@_v5O-;csQWYx8)y0MiUz9q9Ws6JYRE<iS;0*Y!<F&%0{h-fQ&*AO0)Ue^SQ`{>TEH;xjDwKP33}}~QTp*9$|s<HmorrX+J~I%7Y0*CSAm2NKrG=-2o4HG@upQ&5@1*-#W}sG*08I0mC4BeDPK7Fk1a61nh=h_L5Oh)-r^3J_O$Y8a$YiEJrKI1td!dM4d>`JfJSsq=(2Mbu$OOk6D(G3Lawt)vg7LA-t-}2rhqgji`mo=pWZ#SQTc!~cwnOrQ^DzbS>@J5zD)S>lwHiyV_%|b6hk$<uB-!%P0gXpuffI?co+w_RINWAI!o9FomVpYO6{O}SCX+HtXDbQZ<hR=9n>xf{iO;=!qZc0A1d^o>Q8dqbpOUpQ;>nM&i)!n%$1O(4JgoSz(QcFiF+rELcopyV#BlOSJYQ?TTKrmaIIGh%u+GJKgJd)01Fj?f8|}D%fq_^pCZtIW=9DD)zQ)^ES{qPH8M|VpP9fn%r6$t3_~E)P-utb4nAdMyZ7;I9L3AO^a#an&Ux4d8q9>NzQKl2ACfrl#|QCc3#JP#m(6232+Vtl1!dqX)2q_t7(PhAL`nDk&?O{f4UEYHXReqOWZ)-|BMg|Xv5&5VlOPMpFh7#CM*}KVz!+Y$#Q{oPuJUA-SxseRa6rKqN|rK)$;s)XxgQ1IW}p^F=1RMH$N6>{WoCqrEI1zB9L@j^X0F0D4gEA7;=giqX_o{B+4!=OP8IdnoxipC+cs#G@%3{p;?q?ji9m5l5J)*EqHvYToLkdbCj1IR8u>_|g&e0#o6kUkdH`{|Sq-8|$*K*ifPz?-4vi^>{6<?`7K;MtHF|RUIY4W<bOz>3iYGDsRFn(ovx4)Zf$bV{a(nx(Mqa=-(HGl@XTAa&*ttm24h<`0&q~HJE?Z^UXrQO?b@H9GUVKamdvC>>h%`vySK5de4yqz=!?kGw3}M|yY^hrY(*M;hqRYs9+U~<*PYJ-m>}|U<7%4ChQ8-ybHH*dStxLuq`@B}9_s5$xN|{!NFagj|hb{y-Z?0Zo(Z0DL<f0I{)dg#iO>|*qu~d_ZCL}w040llK%!0{STlve1(I&wyYi-D93K3;PZ?7~@o-#>Cf=<bmsuuD315*WKZU&%R+VcwNVvqTOSZePSUe{bg2zbVCND1{;FJQCz*>$5=`Jt|P-UZ<EU)2Pm4tV=*`vzwtTMv{+8{4*z_30;F1~|wmsEN4}w>eU$NK^soesgg{Hzk~yIa4pyDz$anYhD$`TWKcJjbLP_M+w!4BICvFxX})x<$4$7c=6evw__p%C5o@$HFPvoIr*?96haxz^{GFUn>D@R5#A*D^H8-HTrWuFR^s23bb6}M1#%vr*hF9suK>da@_(-4X_@UJ%P%Jk&_@J30otSn;SfFp96fNQL~Fq5zN`;sJQ!6lPN?1Gh|v?v5>_-+RdHYr%0a4I8=f`%q1?-6n4No@Jyr;3*uZF<H}X-z(d^|Am#ThF4qEtgW-}Z&?45{ZjH>6lh_~0yFQ`-<{OQ;fK0-@*%^hSAW6l3J`zTagbJjbhPB1C<hyK{=Xo*qnPFk>|xa_O0r!N|)kjxOQ1XJ=$NngI0x>%53vl?HPF`CRxIcO#`HXR7gdL|43R893^5hkGJ#+0EGPF$*?#pdy#|K<d!7_t@ElzSuqC@4dUq)rvk>=c9{!ji?IdCkeN=dH-04NuZK9!pr)*j<=Cf(TE|5sormdRz04$N3-UX~ntHLv=SBVS|tz$BoT})rtSl<zMZ05cVQ}<C$b$*qewZ@39BY)6NShRDcxto20Io3FEWePMACSr^zH@Q;NS(L1$MHN?qyP5yh_a`7!9p3rYYT23;w{P|FCgy?79`G29D*@uHPIz`?Np+s}apY4yiG%tByjU9p$&gxa1~5S!>cjS#J8o*uD;SIK%k)JAFcY_O;zZ}H^Yk5<0b=GoB>?oi=;uIol-Q(F)`MYhZhhRPk_U&Sq^H7YV@cWoJqD}(gECHmWA;XYa-+8IJyfLdAB$ZA50B>yc(nVx(pI$2unSX&KnHPbLi89LqP5k@c!oPEgG|2e@8fqj%O&9jy@VR=_e8xGL=mOgDxT>mQP+w@-MT$fI2Op8rTR&t}Zoi}_rq6~808xjTW@p|cmO=*d(z}Lnpu|_Kz<RuJ&F+#Ur<QFer%+WZ^3%PVcG4qQ;FkA?)!no_275M4;Q0R)ye(@QjES=bF3DY7DHI0U=TJtEM)fekjXK>Fy7)YYalRPy8kPM-=n(#O!;voO%!w)Jxb2A_{lhty<;coqjU(-)1Vv?OKu7<d!P_Eur!`XOMx@vgtmcqh09Z1)4Dxacc_d%8wbOrnD7`6;TpjAgb=1*TBm1L>g1C%D+7!MahH}VO?uph9;{@E5w=~!B6!R+M@bZ!2`H)>aQ<I!=EfIor-dMu{&S3k>vt7o^8F<~-Utp4Fw5<Clmh=A5_0fa1z;ZCH;)X1}ZFser9p(y_d6nws-qOH#IfK>}V`CDN<4@)ewoD~fx*~*C;PAUZ0L|=`ErZ|Onfr+g@>>}Ex+SxYxeMzc1_1Ha>{WAwJNkUr4Gd))JHHuUgF3xsrpH(>#%ma_y`NZIAVH`Pu_OR{`9683<YNLWkszWskVPu<!e{{b1zCe8oQu6P3V;@h;6%Z6iW5r^`#y!l~E{sfu3HZV(U$V;u(1_{KqrUfDBFgLOQq~XnN>R$0s34H2?(HYHB*TcO{K?Rh@AN?ghK1q^XEsnn&SkAr2L~Yvl|5~}{{@r|nNl_kBZNS66in%RK67!fqT|4f%rUW_bF<#znVfv7;m)}o*FhGB<Ct}KsJe9#9o<RXjDCB`&3$sf#MQ&xv1O@j=3NapcRk=E;;znW$Q70<Pyvx$F`FxY2KbSY<K+Rf+{3&hv&MQ<Z;fu?V-dLJ$8Yuz6m@eE4SuwMzsXtRiIK0{6Uke-Pd*LU2cV!+)#+_a*_GF%zLe)Exiy`>20EI{uTjV9jFO*g3-0+t9AFN8>^>A;z>?St%L9mALYHO?_oa+3$e4GGy?ilPwfRAjj6V@N#9>UB(&F#Xg(@1&&TdGpYmX*nbZOvy3ktS2Zrp)Ww`yUQQM1VB&lH4lW(Lr7UN;PYS}w&Q*m4lNzmtM$$7xMb-KS2sz+?DqybIZkq+RfY@G-&8`bJ|z-+Y$#V9s;);4~PgHIEp>fag!A@^rDz>M-hF0v7d^PR<cuGx{TaUcxDhW=Cg4ON2s6jHH`VD-ausB1_p>b^e*+3`XUT;&keV+&IKI69BmO7J(4pwE^3WvcSv2smid?i0%=VT|?~*<3Ce0+V6pJ<YCx!A7NV8lOco$c-&5f<OjiZMS505op=y1m{H@VnYld(7rybCqqaLnH{7?t_g@pw(*tMi*kY-xp^awmkyv}a_;h#a&l4!-I2Go|b<%kJX;9(T7Z!*NxTcq>1h|_~UL&-{2VFK!9aujy6}7E52qj6bW$C&sodd@9G1=hFphh|Ku~xY9h~Hf=iibV}(x(AvBy%*-0Ll0KWz&%Ww{HeSngcfFL5!8~BQA|PBY<%KF>@RNZn)WI_b+>-kN%?4)X1$7o)Az@;{75YdH+*AB`IkVz^G;{Da=C>G?t>Ld{WX<2ZZy3XdXru3Q!#c@$Wd|Me#}lj+5y{GT%`v)&+|&UXAiEYlI42iX|eLg{Itktr{6OuIV0<qp@WxMNPE5ZG(&`qdsS4l=WhKheDx!?uH}~39>HAZy?&RTb;^_Q9_yQXN+&_EQZ<x6Cy)XaP5#|XKajYM(heCaFF8C!)52FF&tTDxrlP1p)O$fXR7KJSQfrX+LEv*7L$PNSytO4#yKRdM}14NdAn(^?}QllMkm|WF(*qpk6MV~)A+K1>vkG@-CYNHAChJ(p`bT0;rIJ1`gnMQVtpjlZaj_Iub=sPfWZ_koxG!bLfsZdW3frB%iv!mDLOJX&8cb-aT&4WyNXAP3V4<&hO`1zCyj~UbAs>nFxt^S3c%ghtoLAswO*Fe?X6R$-@GpjpjS2Y@{$-d_^w5?*+fdo`EsrqNO2D5gAW<CJTR*CHzu3*QK-6*0laj{DMIYub8`u#4N?|r3HJT&Vr2kb`q>#gHbFcfD3>3js{@0pA-}DnZBpsxgmXDu8FB}OnF^mIDb^w7JWFS^E7!H{uKEhuiUlLeGgf?wM_3X^KMg288cAi3N+gh~wrfCuOuq*QUW;~UW=w)svID3>X@2g8iz2_a9_w^t67MWvQiCxIzkM&|O@XeNOaA3i^8jNm?3Yl0u28EugcO{ran9M#GM6tsS4VfMrrUP7R`>SIVx)H$!7wSu<&Rgw8LneVCz{=)$*FQaFkw`0fKU#Flz<kdb9EK}m;}$w+hXS0Dztd+jfTW9JUakg;NjLdqgsFEjg3r35dCib&0iR!LX`~h9tH<S{`3O*yj?{xqPxry3jq`IhHxH5$8e!g8T>C%kq%0c@Bh^b4m0-Du+v0sdgqz5N|}Vin?h?E%0Q6jHF-FzNQZMcvr6%<@i=LNCS;ESI7PT@FsLQRQkHVgt2G{3-Fkf)ap^xvi-vNACN5$aJ)O!oeD#w<W@#*V1X_i3J#v0JYM}&&IO(V5p?d(`QI=PV*>t*Jdqql#KQ9rp@EjcQd(X^7;sua0l2!HY6E1eGZUf{>ICizYI{}SbWbM{oi$c*e`Fh!BM{4@ePeBipck)4NH1(+EVlx@vt#fa#i)N(`=6gOMtzC{b{ewZe%P-l+M9R@^NVB;;Ww--_QT)kn;A_dAB0u6FIKO?a_Q?u4nD^%;t?nJvP{tHg7?i8u{ftJg5no#1J#}bd0lSbYo7J%k=agcvL`o-s=?K`iS;n&Y{EoVfo@p}sStW3WDbxyNenPmRGx(XPhlHv&{W9(QYui~a0Qq1(ArjckdX-!ojUL_W>t-i#l|;S>XkJT#Zv)@Q&8=#XG|)g%M00B>^tXwUQs}&!f*6W94Q5F$7nPGz>@dO}okt&%5_%_E?i@17dJy}Mp%nWJTDeAalXH-k(+3R6beXwWSV%@prVVuPK>3fANHE?H(x=AS*Pp2OcawC>%f8G*boUG23Q9#_VP)oUE+ro_y{$m;bi}*Dxrou_{6?+8Kc(?c_;5!Pi~o|W0CPRsI|1)(!1(1l!Rgy6FwJmR-V_;nSd}ltP$<k}=HnzRoefDs1MGP_5IU*<$ddPAViS-^3<7656ZDV7U<42b!I2UqW8iY{t*O^EKvmi<lKlbGXens*s^BZ#6AzGl9ajF2`g1x^uI^`z(&u~^XcXnCF#|d?rhfFSp=eMIa4ZfYmuOcskmxt(J9RM<UL5@J?1d4@^})53+7uKu!^LK5Sfeizg<IQMvBz@RtOBO5G=B^9IrQtUggJhb9wg4HM#qowbf2339{*j*e72Y*GwZ{pt{nS2S1wk~6po<KSL>~b3PAz|t5otjdCJ0}l$r^O5?eZ48XJz9x5dBMpCppX4AYK{RQGs{k+rBuLGJSWoRH8nKx8K1`->Q{&W~%$vY?^7c={e4l0L@CeiC-#y`XY4G-(k*w{D%KpuCPgtH1EyqPy<QC8hjt_84^uLUu9$0E(%S&KE2DDj!^*F=FMX*beT>GCThNc)NdBT8d*}i!}bBe`Z6Jpc{th62C~X<PSK{PW-Q$6b;}C4xQsEmq2w#biqN%WIbOjS|xGjq9vOt=Zkzi#A&X9mI`->pkc=n*PKJGRCZ4PCZzI~?m6CvkmwoXnxzF^GA<1Gs7!0ZiV{4@Gy!ATs2rL}40y2kxz$}K9BSbRVlt%<EO`hwsea}`935~|eu{?T`?qN6EY`r4JG)iNNnJA`r8NWATTj`|!ps>cseQnbB08T9#YxSZ6AGp+xN!3d8L<o?U{X`cq2644M)izp^PkL!R#;pc4-5<wc2z<sTtyExh+(9mdtA;W0f<K88a>u|5!wOr6e$yfXz81U`NtXaNaVjtqS}b4gfp>M-m03GJmJf;58!IK=!ysVCPAgu>5T8{T>q&^smWnj>GhxS@*T0A$G{7X8lv|}SSaK0)Toa5MC9w=m$=PEL~uNKe8S~M#_S}yx<b*{KK)zwRB2)ljF8nES$L%u*ziBB?y7qf&odH}y1=MejWfk3kTCelw2;;CGt&+CAeNOsMxGo4weGM7@E0tSwd2YVz=df13C6?(a}S5kLB*>!7l^wa;sJ7TvG81fL0t3CGigvFP_}|ooKx~~oj!o`PUn8dux68N4=L(VnaxEXK^-tmj5-IpwolekhN|#g$dG+mqy^b!{U1_p!>9jg5(#^hFnT#TCWjksFx1kkog(>{S0@fk{>c1qc~ZzY5XkB3*)AWKqLb!_k<v=RkkTX%33t%ZsNcpQ8U^VpQmt<Rlh`fIx(`6fkyK;b3m}D;rjjJhE8z2S>}5??`AyMi_06#0ZnPz_n|cWXLjyHk^YS?t-^(4S7-@x^pG!hd;i6gs!C}J@r6M(rYayBFn-@yEptvKaUz`qQW`kh<yCcl=XaWJ3!UsMa+lnOF-*Z@kjirxLpqf^aGZo6Clk!G!IZUS~V!I^RWW*2SlMW$kL8C=!5`G1}Mv>t$Q~rDh7S_nPhax&wg)TYV6H|%;m^WVsWICV!)6}19I|c6mW68`30dR&CLWiI(l<90jK*6R}0!g@_<1nlaE^~bSqB3`370vTN4^<gbeUrsj;hcLL`flb}lggm7QV!ZzVvfyHtp;rFgK-NTPrS-kF{_o#mq`3xVs*Xq;oeR+4Z=bOv4U?|&{A>3g)7+jL?~+5EeUCVP}SD9#A46JRt*hJMO>fA0ePR^PZM@^BMo(%*f95v2}4y#1Ot5!TO}e3803BhSv<+c_v<%1U9Oj;4cvhv9sWgZrueEwFeWa0wRJsBorLH1P2%L!i0bVW(1`CY`qc2JzbhSh*cyIAlB9)bL6|@lB;@UCJV9S|%}SMeoiOfa`V5F7&Q1T(B#oO*Vu{~1ZhEh4*oRGv(y%N%1}u}&7KNqbfO;@pPe0}@j2hA(%y47i_E|Jlq?vGWiWw7##0$uk#?ZZ!m|G7tfNh{Hkdeuk2onGJp^+j>mN+z`=*!S2&_8pj$iC37amGzrWaWBI$sq|FP*fp!)U;(U3;DHFkVU2Y;(VheSmlt@zZhdQWK(iWr`e|hyoT;H^gX#1@l8o!jIiXzq7%(&_L%8>@~#u!2SedEXl$3U5FlC>H|gUA^e+f)cZ^ex0nw>C4lcm>H^6|t4_DcIFF}I0^!S?|dz~##)*}R`yL_n%ZxW|ch?0hKic6drQM8u9mp&O=`OisitraNwJkdTB{(o>U<Cy#|vghQ7eRo*~Nb)Vikvy{wAuop9psyp~MFoK?XlHpX?qk&Yb~&XTkPNNoL}2)JKT~IN2hpAKv<0XUGZ5I%*n|RWIuVcVAqA0r2e1ik*=Q9V;Z4hNhJWYqWwbNcyq%Z$%U`hB3%{fPTCTvr{+zHfI_LIQ*JqLO?mX}GHEY*PPMreDx;jWCo9og$Ka4{4fams-#BCR!+5l|vRBVtk`?+DAhVjY$64Siie>dnuC0Z>Nm!g|jViCV)eTx@0rp&JQLpxPF^3aT1N}YVS=ZzGK-E1cEt|ZCu3{PMX-+YHZ@N#ZPNQ4*C&w*r0A=heHL{t`4bqDZ{^BC#3ULAI=u4zGS??U-;9RV?fLMYv;K>bz{+I|ZNj#xv&DtyBwiWv}Y@Y5+{ySlZ^hKHunPqpJ7S>?qElpT_cs9ViTUgS2hB9Sr`6qO%O9-}I#Q!iBSKCh6-H;eRopT50s9|m(cFNU0=7_A#3qctMjflBcmGC909k2?E6_fva-dxo9HY$O>!gRliK(bNtI-ILb!4U&#1Gz>$s!Mk(>gXDuV9VQOD2L3mzE;uyus_1`~hsHmW-W&U80URtqVW4^UBh}B8*D>Z~xMUZ%QFEXS-kn~7>lB4dA>&ouoVw*>$Z;&1o7}yw1fqk&4Cakq3|R4m8g8{;R{VgS+5A448kVd~Qn8F?ZFv6??`uqyRq}nNCQ64sU3x?ssM%#;)HJgbRhB8|rKo#x*ng9MCNHutDT*is_v?jf(;4G(-sft=knfIoE8Wsv^1_l0VV3x<iMrLz6zFRxrW^6_JjG!_)Nl$}tu^(0xI)SEpG$G){sme?1|!?1mHp_GSDJjBn#w~@H#x|~Gx#t}zIZph^@G@ROT19Zabc(!>csD$$b8REF1%ebMcP04p5LU5tOceeqfX*zeD{@S7Jgu-{vXc(hkssBgd9c%AY@f2#NQ$P>)L~@0$-WzaA&9_kz<1>4Kglc23fjKl_IUIK$K5z>wx_6ZEcTL`Oo2rzq1kfTDZ{rJreZ3^kmTk(Z(TEMG8=GkE3SE*%m>7G<U+0#5W1*;n;OZ|3zdc>M3O(Xzz7H#U$Z<w9@dQ&4a8KjZUqw7+r#{9oVef&nlZxS&};yu^F*!Kur$Rg76`w4+e|qart2R_|<$h%2e|*6iA&PW{F>$)s&jsaJMM=Jd~z#KKf`5;yeFI3{Kb!w_~T$Yb7l85l~LfPd4=8TR-<|`Ik1@&v5!e7>hDjuHY~aSjAw0%E;mZING@i15j#k;e<XKaPk`!r(y_0NU$uIUkLdJ`0w0(pkt5fn~pxpc&AE`A>a}G95U?lM|TdS$94N=xk(+RP~K>I-W$qK#{KeF9$m<lxsYM%3_9Jyc5-?V->59m5z6)30C(?vx43b==l%CBjZ)Ki)N2s58EtnsGl5#~_D}a97zU%axvb-Z#;Lx&@khD7Ju!SkY!J+_$CPI=Xdze-X~Q;DKz%f{m`|fA>YTN|FT^B``}Rn6+AeUg{{Ee4OtzLox8Ku$t=>MEVm6#1b3EO}GSWd`#2%He4t+zTQa420dbD=V#fxh-<0>oVm|#GPVZf6jylM{6be0DT^MnSK#942a9T#!`R~l%#vf3i@x!M2#A|T3EM=3hR0jFtdT4m$YrLI^e6FEx0T02ClxkSYANS-=?dQklp;&lFeu2`5ecDBOsAw*zuz-V(q*;A6%-^iTyJEg!0tgfz(M<E=>V2r<Kd<jZS(n!w&0*HMJAluw@rN|q?)?gqp>Q|7xADR1;tib4N$#)0!&X&&IT|^rpOT^9!QfwZHL90ik=DADg^Pri>g&l{0i;<v`knj(c1KuUO^xTVhG&h{MtFaGAul6$N3rS)1_Xg$ZNr+s}Vga50+@`<t0~(n+RcA0xc5dYpIYk(#Bj5>CMyfQSNQ_j8UK%`MWDN1LN#|7si69GbHbYek{==v#pNm#*WPi21h-?iXF%L$$%N0EynhDjfuCFN0b%hITggM<YhwFG99&z7=bB{hd0f#SIR6>tdP}4oYhZu3)^gC!!#wE~1{l2n^fmt^av7H}E!{I%g@|$`0-}5%%xvy~bUxd$M>0LZ)LB>5uxJNxcMEVq`*t8f>?oj`?Y1BgubDR(xl@E<{^Xk=60zFU#LR@>FXZjZi@on7okgH6?1@M@pri%@E(yY=abai;XCoW%;Zh^lWUnp1<wo1{+F3|-Cg5k?Dwfh1p_eU#A@aTde^rA7knpA%*H8ILUl(bYJGZe*<bo#z)g%F)A1*Nsx>ihoG%c^In3<kdhQw8fJn*sqBl#L;~Krwyd*5@wap+Zv3NLg#?pczZ}ZN|2Yk_H1fKmWfpgnaju)&739#&CmF6@><hjunVHaN1*-Zs`~Pj}oe~O>Hh-Zi&HJ>6sKJfRup#-baWaV`Hi|0Ic0Ed2Gd*-sJbm5fPJcby!qyF!pOM_@7E|A)5zDQJy^P-F6V^CfxfV@%sP<17K-17p}i7<qs8%OOa_PJ{bhYi4_cd^7QHOHv4If5nU5dGPUXZL0v0bK@1WeLpynLhMFWg<I2{UT&%zBwtZDAMj>2}ef8Q&PKW%ACO!x=(;Oh+|BnqNYgA~+&!<P*5nMmJ0l^W%c=kW`geDh>0k+dcO#tLUt}*;J4$wV9H0}~<M8eDw9L;v6saYV&xc{suUrXthWEVhcJOH_%>_GptT8+P87PC~9i=jK?vI!9t;#UW7p}XR2o6U>YP48^(Yd7mG^}pbmM5|=Zooys(LCK%aMj81QqDo<PE+`>b24vup)cjPyE3n)`(-)?Rk3$p6H}>NZ)8hBM)mvMBL(T~r)Z+QLLSlBA(@_fYk>6oY;mlbIs3e@L5=)@V3Cd-&E+kfzE)eG189UWIQR<F(^;Dn1<J@Taurp-DRQ!WDCwhQS%h@GMYnW#uf)3bxb_MR~%sH9k#dM`v^R)f6(~(+ld#eL?>w}Gp4BUjL3_Os2dEoVNlXqCy6t=~osQ_Za^0?xDT<FM4V4LUoLisL^V(IoNjx`{1yG05r_NTLcINsVVJ>XI_MtiFcNoh*>!KL>Ql@W*Va)Jj9#_tI#4>Gs_)Ql2{W+M?y5L?cTsY2$SY)T=ZT3oFKa}~@%!oyCJ$W0Dq$Y5V3?Q0uDjBv*>Sk~r6JVz#oF)@u!eOI)U$kL;fXHcDy@WZVaDS99jC3Jba4Pp?aU?hG?BIcxry(asY*L`+ylx;QIP!jntR44))=LU-K_@%wS9;}m319A(-v-&KBUx^ndLg%{bCb`4n!w$R-D!^IQVpyuSXXT4G8Tg=NE4jg5MRXUtgyvmx`mem|u);qZ7(p?S${*u|N&7Zn{(pg^9zxa;=30*#R4GzPC{O)AonwyJRT$0UuV*PFgec>=)Sw*(smqg_i_I;{LmMmli=!RCS&-pm;qHoaB$t}+jNB_5`-|wnsFRW63o^w?kXRMuNYs*W{}D>rfYE7XeOErN*;iTtNRm2`<iJ0QAWyy3qH8X*s@5GDa1M3sVtqhMm`1CK@r-F&ip>WI#nWI28<?(4&lz4wxM2CD1FGwn1GY}LT!^AgY_lA%h0!G>mR@IX$J4_E$_gQjrb&j4TBPI97`1O5ln-qjDHl(jY|s3^kk}72j|K++YsjIfIg4yL-m6U}AO2z)%$VfeI01&suHbA(49?2L+;rs*-{}zfk-DDN9D+%4lALCjs}KW*tOq~GxU{o|m8yo}R|4Ug!G`2667^%y5k?q!o`G#Mc@A_QN`?3gOy{v~7%$0w(~CpXyviad0b1klWqfPZKs4TM_oYe2|1T(dlF;YrV-=3mV>dl%grM_x6L*~v*}_gy5eCAJP(WR=B!%4SPI*n@4=rhjBwut!-?54)PY;ykaElonA$uDE$ll>pl@Q;R+MncgLHjnDZTcq9EL9sC72?N~V@e1<ONA9m`$i%Xe%!l}uSJKvB+<D<ME>RH-<qob5i2_q>OZ$8N0g}K4XeT7rH|2&3_VMFE^5v6BJPd|*dY|*<Ja#vfiN#Nz8p)Fg+|)bDndHA%%R)R$T49OA-r9IS@EpE)GElqQU8%(3wh#wA~;f#!iy@y#y;1A(Cvg`W(D{}yw@9~Adt0KpDyUHTU_Enx(6nsNYQZZQ>}^@9Xv1%{QR)ft1X|;n7|2~0y10C?ZHho;u(zI98az1AJNUL^^{`gPTCaF5R4{W#mG4I8!44|&44R3B7FVpn^MbQ*b;RTKLb`pMj`~Hz81MJ^?<onxssZ*e^7ZckA1C122#mSQ(JWSe{}o1&2_^6idnz`rUmI+ED|4+5wN2o7jBhO7x6-p?-oTFj9RHeoOt0;k2nz->2g+N6m-h~0Ri25?|+N0m5m))7b*p_z<Jytw)tudTO~^0UAZ>*Z+7n|4l@hAMH5_COB^O%UTR6p?mL{rB?pn}7MXXGL6@iSrdM}XAc|+Uq%Z_I^Bx|@IbEGsAi}8pl91f(XL}LCX6dbm@?oHTNEyr|z(x@(OubZJ6Q=fPh|Fnv#wr&G=%7~R;E;Iga;j+tW+_6H)_VOKkRgNbY@*gcpqO43(r*J;Am-XHej@MC^Dn`#8pIcD4kgJ(vZJ>S@Xh9i!mAfljy0jHju_;V!N{i&$y~dr@&QUvL*zgp_TczEha6D7$7T*-!CsU-D$vJ)Ti0o6XhaAXM%L8YwKm2WhnYTj*6PX$GM>lWg_=lp4|zH)q=G!0JazFp{uAY|1W{iFLB{3x-7&bgwMq@;rxB_`4BJ9KbMMk6mnuNh@y@prZf$`YPFV_Ve%reQhL}wgqMe@fJtd5tOEO8;Vt62flJGE%?VW{DZVR5kDCuu`LS%Cg)wuoJCqOe2_cDRu8I&1{1YkxpnBdoF5Gi0bZ(3x|b?VP4Mf0w{p9bIzD~K6_8Ly;4;IF0cjU0w~j2z4}vW;W>o|v&Ql6W<vSZp4&v4+oF_%)S*q9b{bh2E>D4+g!*i6^C5K|u0K?lxW;t&Lv*?v_xF<3;R1j>i-C>;Lf!Me1RQ#wb!eEDr=bKGdz2_qWf4O^I)IVtLW>p$pLLr0JB2(6C`p4-%5m29yg%%CZz@r~;dDuTD+13#q5dmeY4K{tsk?B=*fDU%I`;S7aNB%eG<SI%D)Be|xDA5Q-4R4l>PpeK-RW-im;+Md?Wrb|v;Y-NIs}jq|~?smq@hfM4}x-2SyMjPq(V@P<i0Rx8by$qW(@wwOb~yDQ1YF&FG$S5n=JgWyZFRmDPu4wmSjiW|Y~LaF!HX%!BT%8k}C*0zBUL>N~LqKZDf^T|7L9+~{*Um1%&zrO&+g%=_&1{cmuo;^*rN}`+?TSh}80TTV0BVtkO7R#Hf54xjR3w~)h84a->;7S1=8LS|jz2*wp%Gx*t*wP{81dG9}uGS?<WePeqmN!;CG(r-kRFQ0!KOq2RKk*c%@ivlo+{AP2a#of%Pl-kz<8%0Q`4?s*q-Ql3rDR~w;It@0^OUU@$gY?n%q3{k?uYqqO4@+`U<o^KYDh^m+->G)vGCJ961qbNNz}m@5N9AjgQnxg(WP>YNE|B^Kh$(6@a(qtVct=w4UCLzCH};?$y;Lh`0@;d0+jJD$($9bpbYjiEF-td6u^Zew7qH0nlatNR&hly6=?lf|4C2)?y^0aNPkBs>c$#%^emOyOxOkc*Kc(ps?-&wCiSSk(GA04(OBkv>Lmoe8k{|;)W!i}wU*-*Pg_|&laOA6M<lUlnmLkIjA(8>oH%O=t|VSHxiZ$=AAb~Mu;5rsTav&``~l-eR$F)D0b~oVjf)50+vZwRu?aoS2`EZ^0`yh|BtNx}<CT7KndP$`LCr@f{ix&I)r9vyEa3<^6Sg<NB#i@z69+h!pi*3Oxo`lIseq2ls8*;751=p$FqIdgehzr6`km+)Ncgq50IKZUIwo7)dDW)*r*L^;k7+0p)A@PGS=A`61pSk<j7Wt@3Bx>X?<3t@f~OSNA|4o2wZv!S<1F(3+LT|}6T&)8F^aSy5Le!H%l1`!V{X3!{fc$0$V!Fu*gTQglqt6?L{g<flzfKR-vV;V_d6yLsWWTs_266x4&Ey>m-fA?EE^yM=pF0lji<~!5MTxGNY%Zt)UsjM<~nTvT$DH&peWsOUMc3}>)Eo23Vq{?njPvS9KJrQd(+?|#=NhIc8cB0p*%lPbE(aa#obs9!W5Awgq>kadui=&PRGO$JTL(uF`$kh@KiE9et}To5D+^nhs#I>m;eKdriEFVJN4g{{3%25PirY2ivIe#Q9cDMq$PfK)0?zFuIA9#RSFAKf!v7(y1YOz8rFBSy@6cKCEURnwRqR4ErTA8R$~b3+1DSBnGh&U0`&N^{UN4?GLiC}j5C=Fc`6DnsnxjPhMSxMQBFO8c1>ghj5MlJr2VFbfI7>)MC-mS^u)1x#1dI-^)^d?9K%{bTb10V;$=k3eJwt=I3HddbI8%vsd#EjeU1khz!V~!cAZ~-7|d;%YorjP5vEYosv}u(v7*_efyAL)(e?CLV!*b7i;t8!iUU_yQZ)p%9f&O<!oGJMEyP1aK<(R(Ap0qL`HFaF)v2T<Ba+z06gw>4hAMkKs{aN0A#9F}{h?GZ&arC__5Gs;QipmmG2qU~rrBsvW1Dr?<)cuk(sh*QI>Ld#X%sUeg{(`VU#PT1J`GD9ph`{Ni8%A?<(D<YVAD$lFt)UeS0FB-^VQr;PAd4+t}O=#b6^-fgbs|seEp$U(?$&4dd;LNa$W!v-n)VKN42HBP(lQl_QGOs;b(+kMMvF6HGVmT>IEBYRbs?^J$4hK)!~3gmwri?m^M*+T3}gU)^958Mqe!o*+y}V_d1|i`e`SUcqcY1pt%oZ7+}6WqW8gb7*AnEKcIoIzk`hUK3Sd^sLq2}AQK*CkIZ#AiRWWD$Uq^ag$kk5dYPZ7OGKhcF*-2g2H%Tqr+~C*<AWN~HA@k&p5@Cr9#S|!lhynp$M%e=5h!D1_`ingL&*ElcumNDmSFnD55btoA|_)2je0r9o<kIsY<VELN0?@qd~oUR#?#8dmZm~re~&a(DkS!6(2Ry9(E@p(6O9j9r)nbu?q96q_rWW)t3&<7hyOR7!0k2mFrvQ^YYMTV6gWgjiZw_AH$?FPQ?R=9?qOMPW(fl&*ie>C?S4S~f=RgS5|AYzgUU+gYS#w;I;2%&%M7zmxLSqXV;X~7^lGlOBZ%w%s@RvkYi8uo6`%4?0}fF2*Wxa!&luj+#VSKfi;$MK@6SW9>BP5!W#0lDTr$Wh3@kZ*3uN1C+UJ*8{Ed?_T(mG>5g#XT&Xrb09d666RxZ84U!lFJ@VFa&0)|Yi8Vs7#NdHe&=#6khaYw=B1VLhgXf0AX7%KQRDDaaCoIJSKld(&iP;0CJi=iOVOvhM*Q$11Cqz$($oEmT8Wx}k`SRqgIzP*gafjWi|5WvWWC*L#(Wc=yq^y9jEhD*=9yo7XfFE}BKM?QD>G5l)IYL&=alS!%q+38N=8%hXVf-0<MIleJNn3B-yEAMzttlw~~IF<r{Bs~?!Ax=Wb(`quisqLGd_NvVTX{gDXZ2Hehe288eDf&@X$r2?(^u4(kuuT3F!1d3Pf-lH)^O!W<N(!^lXDY5&>e)G$I$XzEo9<XaX2^-1`~R7YIQyYSUAnfm363>8EfmmELYQ<_8j8ugeyBj37AZ!a-x<<?_+CJaIP;hP(cBPj#?}~oPK*r=6-6wrYhg$hJT*=Ur%06B(P`g=%gD=BAl_`c_!FqWhkz;K1Mys}ROE|<KXbp%G)2-k>;MLim;U=~6L;$MapXAL!n+BO$_T!%qj@=EDyX00FQF$~us%g$@fHfwRr{uY1qtrKZJgh7mLP)&xGw@MES2*FIA@Z$pH2bwh6Uua?Pkqbmvni=v&soYED@*xSOLw%MV^DN?q?u-2{1Ys+12m}7=EB(9M4quF^)ljK#&8X#3}dhlSt87Rt2wPgxc0@UbHaU?#pnj+rgv7OQU&QGF*>wx&sYf&jh}^3u(J#HvPAu-;cwlWk~`VAa}7`0IV#TMPDR?F;!#9bdbShWz!DCN}y$7-NJ7p#L1bER+!3yRW#43@M$)i$gHCa{S79w?xfIe58YlUPB6=lEUaX0L0*>I9NZE+1UOcrfVyS<zEh%UfGk!{bLtBxY?Q#lLMugY{#~{^&tb953-28}D91#<fw}x~7LQ)=%k+jk`*rhSmiZ9*Fhc>Wf{r~Sh?vjpX_bzmaqKu~8<)RaOen5Rh+dl?L6Sxg$l>1)Y|YTQD1GFg^&axge^ki?M77vk-3W=Zy|*G}5N8i1N|;zLtP9Z#Xt2)CC0K5kjFfV<3HP@dw3|!o^dXQQ^F5khf7ZpUTh^4b`p_b-u2e+sN>~a5xL-4?!$t66AYPl0c$umqLBtYk3m2KWih(~u%TK+utcw@Tm<gwuHmqzFVQG!*C`Rqd>#m&yeIqms!P*6<iey`<1tJifFEt`#;3rtR0r(FX(;Qo{O;aeJ>p1pPk&r}-K|jfpNY|x#R~KiD>ICc(D*>h1SRWk$7&aEQ@{(F^rqO2&wcc!H0a7Van!-<o7ag~rA<$F1!X~W$Cx$r)e13GbkMa5l6=?x`xam6}jnleu-+#wRZN@mW42TO9ZHRcZ(DJ>*7h#mqDOVH)ZT>c`bWD;wntwHb`4c;KzC@SHL)_qfcAfy#31sYqsvR{*dAXe0fRh(oT)o}Lr!6UX*?sQ)?nW#)9yWX3@S0l$T_$OB@=Y)YlxCyAF&xCc9AtW)Tf;2{gqK66U;<RfZ~_=oHJ#R6$2XL)utT$4J(j`K-Sm+J@L={a1-yh>Q7O(foBL<rTBpvQV$U$?m(UsMagZ?IA$pGG@W|{@&N8%rmfzH1-6P*%-Q*_5Kb}s`q1@5;>YN@30KFxnV-lM~+wkCvx-BrRUpT4_uK%P?C=(>d!|#N$c#h^Ng7^Fua7?7{1Zr8Ri&ypf0jGH>G2cO`9lkHWz}z4r%{Yh?y#t@`Dy-~b1&yb}m*4Cp*$hWByJmF|>ewcnqhaZTg;zxlcG{X*4X6*_=Y`G8bwVj4Y$$9h9+;KPP=>O?zG*M6Kq0_cUtf}NFMq)sU}y}$VQ>N)-UwzA2uS9aRXzxWrZ-2K3ep$tHW7^;5hz|s#6Kr-oh1-GMTg^DY}7LHTVBi{2-HYd<G@k#tDY6cF+kT5JYiz*g%5o@#?<CoDKY)q<6~6P)+HA7bbramoTp`m(G1n7Ickaey$ed{`H}fDD{ze&Od<mZ*9adRss;`qKeoPfdAx9}hIT0PJ9VgupxW5F+ZSl5MGRkuskF6)*~XiRo8)46Q2Pm8wI@^X%3b9^dXA2uY`9??pJi5NCuOheok8ykv_mF=a%bQy#BcK^Y0(CnR+cUj?+N}iu^I5C5ZUEoh((>&m!7U47=8Phqw(X7`Z07wV7ywEerF3cX88&=Zc!&Z<Xxno)ASUDHlu-y1w@VQeKxS;Fai-$8@@|JpVVD~e2{#WR&%-=q*#E-dai|Oj4+1waIrzel+ups)!7=cJ^Oez+j2}hG=1DLGcns8;;$_;@AtXT(W+JEv#j?@+qMsy(6WRgKjp^m=_>ih$(;(U{bh0-4wD#(eaacSCdRp*hx-Vlv0=NO&b+Eb>&BIvR$p6yK<zZNxp56Q)qt-dM>9TWaj6Cngc%*`A$4je+UKI&)4ztCOtMyDjwMqHao%L*sm7Hc$sR{#lSmNef^@d6GWot5-~OC!>hwP6)#v!(8Xc6(4ygp%$`))#fK^3k8_|*~lh72WV~Txvis{X!BDUzinH_DrQ|5oCo*axPravV(hU0#KV(l=b+#Y;D6c9iiZ0lU2_cZB98?<?ai(iBjtp||bbd{zB9?S5cD$2Pwq{FF!7C?~#qa;Pk*xgx15zN0VLML^j&kA{y?FlO8O-vzb)QE=ajtyrk-Pd2Onq?0}AY`pU#XWO^vm6f>8<~bLQwA4OAjD%bF-U!TyXN6RJti@tYL7F?#2_jk;T3vZSKx{JwPn(AdK^^aGFfSH$b?>2DiOGi5`Fd#2)H!xM{p59Bgr30jLit;kpQE2r&q3s97P>3bNENqH|WNBCE&|Yoz#r|mW6`tirUhww@*az_OcNsETaQ%ORS1+TCBHfh+7QHSKDRwt|UhUr*&~eG~ZEa0yGfyt%SH29f6=woIJc{=?`doQR*1uLejg4i%H5J#(HVIefiXju>Ru<U<<KPND_~yTR&~%IOUZLz&%`@)bU4S+I3Yo6sgBwux3@I;=QR<Yn3cLWhE)UiXuvZ%4tBE>F7b>{Ja$E>VgW&%E_2!j@$~k6~<>^1^Pib>Y3NUSszp5^{FUQeFmSWc1NC{|FWL~os&LK?4$I-Y&HnpVt#$Y)iiU3-CVx7>QaXK``KV2jy7{m`3i%t*okD@as{FbabfWE)*}avn`VpP0MByzdW_DjK64T5Xi_%9HYJRA4b4c3sV*n2o|`!Wm+x=+Ghx-d$@78~ocap<`?u=SAz@A`Imngi&O?h0R3!n=sy18zcy~C)G)@ds2~YNO8cj1hPndLwx%z)~a`D;3IkuW4ta)AW&{JuxTMl-kaoaRxKN0SjhRvhxuVeXdP+uDNc2Zg-h%in}F<VLR7dlm7;$G*`_r)Rk_!tF&apnf+Pt6S`>NxRanP|1e={!D)8e$DhWusoE3!thziCsGcnB^=1Kg0cEwa5hrm({f4{?A7+0Sy~a<%nSd+a6yw<Pzw+vH>-M1E{8QpOGCM1q`*63y_e~2XenlMFz+0(o*F@E~(5L(^3^?p)3FBBJ7pCE0a9Lt$9}M)3nkLCsEu4ye{bH6&z=uFu~}uo40JVU$j8*$DY8K1@*nJFe;e90<lOZV@T%hN96Rdf2eXt{Ev{Y4$%ymGVtK%{oZyP<j<r8Rp*mC{^ux>{P6CFc0Z`36`FA+G(AkL5j5~(yY1XDa2q2GqO$+qxhk=XJ&OCau16#kg~jcZ)28}d(n=2_dool3Rz;2BU&dwEKnBS?BCn(4is+M5MBKaPqgjEn)5`CC#$S-<LHOg(J3@$BZ926pNUl}(vMwdssgtT8Y-b`G3r%VgApr!KFml#4qNWTBkkXgQ3$i$Qxa_BU+dj+*030XdK0}zBCt+O<;-sfgWYc&J^A*lW5+u&~hsjH*ddl=ywtW@<H_5I+TmTe>)0)3X(X#pe9uB%VmTO2{fMD1BRYXCOyN-C;;Du>?aBAy%8p9z1zcg5Vl*c<S11oH~LEJBhV`h7)*U3LULzX!yUZBKMULa~Ig!so0Ft}p>44zEaj;cJ|Ptp;XH=K_Tgn5U0ko9jrBx(HX6&69kU0G+VBTZ+(t{R|Cj5rDDD~Ppi=U1U8Kly00LYf>{ygZ=fJh#{>hd}$;!xtWE8TFFR&CLH0U@21C#4qZ%lwy-WFaoln0JMp#_4ZC0%P%Fy_S}^4qUE_B>93Rg{0%O6MqpzJ30zsceq$Vme(SEnp_HckMRS2@_Uo|rp;(F(${bF=3BC{CO1z33cY>W8X>3Y7Io}4OnI1qjK-R9Om-c(pAcfFo5;lq`vm_bT<O&3{(muxgoPKk&i)*6b*{W^%gbcmWlFUuYh&wNUJ2%wRO1d@E?dciHQqb}?njs?lIo^_F=4g6``hWIVpc&tjdu=X1vOr_?-063R=#OvBJHf+V=(o00bIF7K-<K1TSjME)`G*I#U1F$+2wBjOCXqt;wIU{fuw+R)g3;y5oHm{z8RLY?*u1SlAQF`KlkSO5EjFvP7BQ+hYCmli$W<g7I{{QX1L^`<Eiu51sOABHwswKyJHBggfclybsz(<Qn<l!}0iKKLOqLW$QWBdf_4qLoMNt$t6a^sH0?PuQ0+j}ta2PWNaS#id4-XH08)h-XIKK{s;!H5VGYYr`%r{>{O3&j~e2gyAJ75kbhsoL0=5V>d$1*a@SU<KfIcenJSbU4=t;Pjc$oTyuAL&h%uD<XXs}XA0cu{1G*nI0&JZ?NK!a1S4`XWWWqN)fZ2WG4##N5+IJ-4H~yXAc~sxX*K1WDqu{#JBU>!%Kyz%T=HV+|*1P#Uf_8V`!|yxaNgy7WoxwRc~Fe>AEn$>BZEL&ftnaL0}jGnl`|Y<rXb>pDCw0N}1gh&fu0<HQ%~v#a@hRQ{VB84XSX&UNmjf;tAd9x#Xu<^pRUI0Ua0La_Gn>!P<Sfgxx>y_qRgu>3etQJLpgir*+J0$XsN3k1VD<f}1iSYLBVnTK`UwA)6{U<?g6vQ+T?E@Q^H-8!&~*WrQUp-$Xeg`E7z77)Ay@h9p*eQu#xIMwDxby2wsaVUy{8&EAepNj~@EW!|QQE|UR6{RHhq-Qb=RjdsKrUE_K!d<}O3tt>JsB3JIEsaJZWy7EFMtr%|<<g2NOW{uFG1iwT36|ilDu`N*;stv!k>xoU9>-wV0dcPa%w<x*U}%777BZtT)27s+_1i9G1hEOP#PgV-LCMyqMxv24dx#2{%X%2|e#^D=oa4IY;D^Iqu7qJr@+J%hSXEWUkb+>NJq3NEIR$wG>W1@``>JB!m{ab*Q4SE~2^R=51~&K`&Z{pXcS7~nGzcFk2;sU9@N&684a17zZS7hUt;U!+$sz(l_|8RR*BFsEVc1-@R1E@gVT@<cf*6FRg%XNTE{8tYbujmF{W=Eb5fRZG@l2e8X0a^Bvt)9ac#^o(#Abpy0<zB+Js)B;{PX9R!RPN>RG;)Psx5ad5$@heW>UcPoSP~I7Je9`J>&nwVx6mFF=5J0AjjmX7<?Y|BARP#yqTfl-s$m>yuSCob^F{@5Z#VVd?*3}sU$0+dLA0Z50IO9mqi#C)Zdmz6pF>cpaw})eawl#vEw8-cG$w>hP;umVDHJ9uxT$TA4>?3a3x#`yHl7}_pSO;Y+{Ywrg54%E0s!xDwS^($TfxBx{Vz`_%e=U9&;noyovDi^mBb-_}-siuH=)6^jNS7#Dg@c5JmT(NZf~WU%zl)UgHT0-c*=y6phBl;Ubu($}#08eRMU}{Z||FCFW+7Bv7kip)d-oup0Y_X*3lg6p_fSh-@NHBoc9cMUoALxuQ@Qb8i6!^LEE1W9Uqw4XX?#9!7cCtO-murjBPjoW)Tn&$&X$+|>?K6z~^|1x4yuV~@fl@C1|o9^_WnnczFY4y!82x|BqMVP|^YX<wTf?`6jsZeiQr7$TcU#OZ|v_A4!DU5}hy9Fy=lW)Af9OL=hE^TQbQ=v0sG(MwKOhq7*mk)2YtBKP;AJ4NgDrT_Sx<hTl*7$1$;&yL<5^M8HMH)m2>X<kQwDyd|jhD-wW*dufo^*_#KO&fLuF}EP<b^2^5rI*v6^bU4pB23>cXucL_jigh@7?a%oSX(aE1;iXz4%5MER5%W^i=kNkp)Z<kb~^FN7$y7Om|wF-h2n#=Mt&MGStI5sbgM-a8jjT`y?r@{3r%qRycJW$Psri8&V2qZF}QAB>)nQR(c7dEl&`J`TO?s@$|kuGh99w~dLj;63$`lm;XKE$2&KR2`i(9<kLTeKG!pK0uZ)>#YVXptTGE;#RXm;yjHuY7h}ED%<LAT0nJ5MnppU?$yG#bU&sAblOK;v7laNGr^~l2FlNe7azQ$vXMqALmw5m}ZyGG?`SQ^Y&TW!K-VaVZdY`K+Wht!+Qb5JH`3gtQ+3WY*(Tscq<^FeIWpelz*o1od&h!0+dhWK7e_7CH_Y81Q6G0D5PdVr{r2YmPrrL4VqcwekfN`}yDh3wuJ5u7`=%sgzvN;57y_KXw4r;N`V2p#)VZlZ)PRw*Tf_Wg5sCykBI`gmbsAwoC<AOPj8bH@H|INP7+>~%w<g+H%L`CzQ?AK&}NrDRBJoz$g`)2TmvSt&bw>n$OLsZcFt`L?ozv!{QYKR>>0kFw5b9m457D}B$n{pJX3S9aL3VbeLOwDn`8GQLNj5dShhjgsB|%Ngs(8hd)Jwwpfvrj~-RQ2Osv$|ob7Z6%e{XE&7}W3+X~$<<aXA)HQQ!w4CAoJ~LWGp&-w|5zvW?`WO2{n!=y!&b>|-TJH0!Ychu*dCodQc5d3rLZYDN?Iv|4yUAFEf|XXHO7At&iT+O^tJy4i&NowGbbdldHAzN=<q>lzdq+pjTdqy&jJP(zI+R7d}yJ4=%jK+2)|)<dMSwMUcOGVcyT8x%;E*c3yc@u1e;h65KZM$Fwm#CaCqQiuE=Q#!!G<LM#F`-0(y^K$wa2oH1woWea_951Wg1`U+K&$6$+a)5Y5v7!pzRZgho?UjX6pIrQL}(-AQGQ?Q2z@&&~H%{JIhcvc;H;q{wj|KC(VZ0B5~dlvY(0r7`NO{pjmH6<)}lJ7%7!w@cLrLGeBNuMatgsAEjtjv(upG4=W6YOXkb7{2qb%b=gN&gs}S2DQT^&~)^#L~>FU;i$IuA8U1-E>V~=DUR#(b*icpU|fbcj3x=+avV207@YgG1Kv14B_t%K4ExAWbT$-Mf~PCdZ6gQP5IWAx7xC0RVVat9#^I2@h#qAe=Fb_G*nHA*oTn19oW|DWW^wj6F@HQwPlXdVzQ*T`=$ne8V-4m7&N>9*$ael#YeQee_zR+Q{2uHQdW=umTFUQO#)sVVI^f_T;EC`c@I>%D&jSnWkmG!oU%|q&wb>Y*k}cOr<MVc)Q)j}|nRjK8T$nqP3-e^+Sd$6GVNN^F0UUt?cmp(`pr-=%G!!>*88`p|2n?d6Q9f|czySjW5Ed|n29Q>mnFeTplG3r|w0-E2WO-0}^|$`<WDH^kb!bAX5l|UE8T&>uV$7TxC;cbw|Ht{D23_9xenH=JJVUyJbF~HJUz@W|JFy%FYr!03Jq;p)xCD6&hK4Ia<hqdSEU;TqQE}aB*RhO72)^aCzFTn(aJs>Q0Q|O<vD^v=17sMq;a-OtYC!*%v!KaAk~-0$>bSw;yKF=8`rgJQnM^?SO@EHA#+dFHl0DQe#2n2g6>fdnEDZm~pv-mP%j1E|br|3g$iS;Kko{g|;%GePg44)Yto3mQf>3;I-OTh{$%E&>b1Ra!(15@K46?)Fa3CNEU-L&k2gF>6`1#VS&-hrhkn7`E;h~Jxc|vL5k?$ZMg0Dpi)Oluw9UmA+u!_9WJ_thl>{IXs$X#4+i%WWsp+O=O-OQc98)p1smHXvO*c(rq&3s59M@pZC6*hG{+rk&^zr*R$zDnhM6TWxYQ$AZ8M*k^k{0RBczDK|U25vtOV`!Lp(@$HThu`mQYlM@!<?b3=%J_EDNZDhg)mHcVY^9|gKh^`@rEMCc<w_@{bGq9G2Q;vu@}rgVz4Elw=WHo^(vJ+OoE<wtx*$RW2Z!S!@SrIjfr+4Cz?M$ZcOT7*umJJi!)Um;qd;LYAy&8WB3y9$v-*FecD7w0I(`s9sAw4A4FxxDlwtO$B;Wv%VQ4@A0EdG)f@6GCKmnEkCI%Obv$^+5JnnUXFd%>li3gQO^<d&I*rMVv#BC6fUxtRumBnO#t8sNxsAXjf1O*=0x4bbZU|_IHpQXWFm6iQ1wLc%(_43>~-{A+O{;0H<>9rC800009qd)*49ukcN@_;-b2x^qG55yrz(#ns-NQAYJNDAo~n8C&<LlhYp7#IK$001_}V?Nb>K@h&q;qitfMTX@8qp6bWaOI&!1kzv>G1D@Tr!9V+;LO}&hUhIP7-|qyti*fRnQ{Neul~WWs<mKF1}EFSq7XI8wiFj^ga%^&HrQ|=s_uiu;n{r^cOHWB{AJ#q@n`NkCtyusKIHD!YJ(>))|dTyR(?!ER#n8Lap2dAUcLYG8gqR?w##kO8lHv?(UZeJoICT(%+KAH<n*ESh%r9Hgu1S-(}50ed^d`V!-)=<NWBB2fgc5Srj~zpwlL2fh1-ojwVejtt65=wQ7JE#SnAnx0^P7SnXnHu-6o=pd?D}{S#W(8jtc_kruHkzkq8qT+smn49;`^DNLVN!IbAp@*p<znVz?4dFc4={zmz(G6M3N^#B7@jte6oZ&%8K_zDR9HvWzDwjE>T{^79N|m-dRS=>B(oi&UbLxtv1sU|s`R4Dz~fNv_}{1KX7x&rz>i8hjl|lfs@gR7WsVVehGCGZ*nFux^4hQ3PiDPOX{iYDHBwbKOm3a3v^@2PA4(bN#){VuK>pT?U}NL~^q<$Sm-atw@yxB*GSgzBa?6B1kORRFHdOHaNIH-1LR^A4LIS@N~_YzVtF2Yu`v}_}Z)mj}EYx{2z{~0aymia)?P3!f<W>L9roxUdqy2EWwPIzkTIuRE`Ta@qfWqOba$dL9QZxKg$K`{3TUfC^TVC_aWC|;*tCp(Fm7mBNd)J`cAoh=q1U-_?N=fk0LpNn}0kt6IUQmDn#z&-rm1pTp!QFjl?=?<){sPR>HN~bZjm!!`yD+rM*!Dyl@Mn=cm9fK?rTv;WmXAa7co@phgX~qZIu^ZUbt=!(0Hj<Nr1F^T7k{WbJ|Gp<%I+yPq(6+-;d3=;HZ(a*o20q4>W7{JSC25xNchX>yp3tz3PY!@@GD-laUSH+DVO!?7kFC|a(Zee*q=d}53Pobq~A3x)GsHTRs;&cT+{TmP+KdgQuAH_fa!$<9yG=d~_UWH&Yq3W-mJ-T#iI+NOnoDJ{)shGJ|zW|+KYBfj8JaV_aH5*(@rG7^w{P09uK6=$U@`00v{<9QwCGJoEF<k%cR(OV)-pOLZAv^5+qsVax&X7WL4C`06Dl&Q+)Y&JZnm$gNJNIP-7GQu#l?A7fQd7?p4)27)ec*@HdQta)P$uZWl+)1d2D$u-%a>N_EYLi6yNt;Nx8PQRc86~vV^iTh+qsv=;IJYZ?ClIMI^PZJUF1&&$23fV2kw*XDF+zzlTd{vu0zbU)M?XqC*(L%r6+@&^vp}iEy-j;HRCICN!|pg+MW*;obAU<0awi&CqLcY6n{D2ZI+>TgyT@6W@OJAHt1F}Rg_#5dXE-xg<N&VHTEb;AY#9tp831~iLYi$ST|ycN#U#M^Q+}jj#X#@@N+6!fjDS)ao<g#Ycpiimi16yHdDOjIvN$8ju`sf!uJ+>zQD^*tJN}x{C4rU016GKHr2Z}jxNgKCp!Ttco1vxlDW^bl3JjtEl>8Fb%%i)jh0#&{cC-lneB^JIHeJ~nj)-~rm;&-IUWG<L`|#~?4CN6>tKl06x?u<Af@vsLCHV#KpV~c;KuOT?n7bn#4F?MYp)v0kplzYoSr-Kqkgz>Rr$C7SFDthYMT{csVPeajGY`QXP@zG@N!L{L1>t7rK2+-Og(L%de*=oQAg=+W?{~%QpIQ2?pIaP<#AEr)liSqgOnmW&sS>oipdgRV9=+L^8EgJFf6dfm(6x^h9tEBR)6@{v2%ytutlWBanWQq48#<t@si+GLqLu`dS;~~?v0oR7%T8~Q1N(kOuMU{?#>N~%jYA6r`yO%le{{b6F`o9D<J&yG&3rDtw?KqdMUJ4?INO{Bu_}d4i$Ewv$0VO?Z=ks;cah<g3txI+%p9K7@EtB?0_&sAK^qDCc&4PqSyS9DeaMoWcf57&9b6hQ$O&#8YNX}5kpepd7yJ{Yh4&w3QU69T(|?$<30vaE9+x;D2*P4~OPggp{t!fW){9NjpN%FCQ*D(+TX!y$U4x%ermURe=gh^81ELDfgOSQGTJq*=zyj1A^)cv%zfLgb`(%%{-v&`jgtuhPKg9nS_f2@B>YceBH75s0y<k51_@^C+G)~LLCBPhBgaL9AEG1c*mrZU#dhZim5tS3tj;SZ?5SWuM!;f07W$(=oXH1X*2||G{{9G3}zxHaEaKqBeoF22c!b=)6g2*}4UW?UD4Ly0s2^2*Y*q?X8I*R$yVtG#w;73eF)bRvm<Qdk{fglW>XZI`TvSGtFQ5j?=S`I$NT^Wh{#N_Mez(tsvDH$G%P|$YS9;t=weB@GZ-OeTF5`}P7rNBu1fUIpfQo^$i@r!W0yxK|7>~Hpq`FSUIroFjC6qA#Hu`<ITmcE;A@7#da#atNyj4J?RiE174oYxafqI^=|7O5e8813TMra#5OYX<@9M?ZJAFxgIB)L9@z^Xa9cF_)v@KDNbx;~6@nb0<A#D3#WMZ^WEwDWTS=a;>bFME5}A=FDtx84-6$et<6PkY!xji{h&kg-lb7oA8}qINjT$S?ON_Rh=D=)KCkD+YsTG#o?uE^3VrEk<u04M#m-;GwpgJ!~sY5L`Sla?wO)PcnWEhE#LkT+A0l-#XIf_(sbpwZysmR(D!JQMqOq@RKkrjVu0tNlfdQ$vvL1pt>yN>W7r*$2Rxck4HmLS4SOV#R!sRS<krDw@j&|)NlJ<39SSm7BfWR)!#$X<<vqP_!r_4ngE-+pjAm>zVhEe&E=-war(ocQXba`-ZR40aT{5?dvkYGuG94mvTLVEr^SAC+;Tvmsb*qG!SxeB@Ei5dK-nrc>f9QH3^?i^tuq8rlzjB7OT%>9|Ry#UH1`IHI$^ffyEVRJWx(5Jg0!^!cQiYXHx=^axgmU+2#tz`@R3D;Og_MNj%+UKx+AkXYs#};k9fuvIf)Aulx3P0mNrB2Tm0+-2o+A6vdnsW;gv304+Wm=^S5-5t@6liGkwzQcRB_vBVt`c}vc*p<zBxxc$%&q@NYdIPt_&m0z}YBd=<ufDBvg<<9p@8rjlR4R<SIw2wT;5bM!Zy54s?StEm7Rxk`Iw01MfPdSd#==nB^5{G;hB!eZFftREC|-c{az&>im;k$yPj09y0uL7-5-ettM;hg`ttt=tw69Ww85q$5L@Ez6`3g(91+_<HXG9NxA?gy3GyHrG_LTd2VP|g=yV#8?q)RJ}U!Rygfp_?TD9qa}TVU7$-lWgxD<{BEa5fmDMURH^av7OEP@YoPQ?*C<yN=BBv}ObI3sAT}JYOyCyN+uzP`_u+nlWoz|eCnse~xK7*VyEt64|xyz(n^DITiU&)u>diA^e0B_GNv|n#|eRuDbg_#6o%!yv6U||_b%;61?U%G&x+7N=I(ho7!Xsj8t9AbP&=_J3^(r4f&Gu#%F&GXf9R4v#-xw#T$9kLmqqfb>A5TR*?rq@5(&8D3~<j)jv-%-ksZbVAs066VxOr~b8S~q;ml$Eh;iS^1Y9mVJ#DqZYlpAJPNfN!%Dxv~^0^ZyX@BGe8e>T;qh=1@Z|<yNSDaOa|sCNAUao;q8rgkHU9^Oj%eoEpgH;6z0Ne){jeF;07Q#iK^u3YCz)DiV0v)=pQWQjw5y%`nb`i&o;HiwZ3qc0R3O0}FRFkrJy3Pzc#Pw3ULy@^VPN#GACPWsX5!v64JHV3qer5F0$td`1``sGcl3dB8N-*6C33lo11MmH*u&2~B;_udoXVo<nIePu7i*xSh)2UF?f0531U|>}uiddG|8<pIA8VQ}*BM3U!Kly%Z3EQ&ANTj7W6AlG0j8yxKXfxt)vj%V|OOFO>qAv!94?xzXYdv=Ty26*H+H;AoW;BqWQo59sZ)4D?G-1+>_GHCzV=&$^s>9{gaz_S6?3bVg9!9obhZq0D>{l&4x$w3HBRO-xpqee2D}JsiwkdhU@E7JPr0z%QpwxX3e=8OLM)p{*dAd{~1vKapv2uf+;0CV`%X$l@XmP|__mt0RaNY6wn~l?M01-;72m{}P7P7FmyJd`4uWqOI;S+1frxfcQnc2%}PMb@^bS118*errLVQ3VRb^L9li?f0R%u${(if8OBMB1j%~i&F<eSi@#V+1pk3+hk;NnmxumfLW`AQJp#xO%+Q420S9>{@Etf<_hM(1;+sKY8X=2@klyKR)ICp|J9=HZ!`{F9Ne{kzq&GjLV6jtg3k5k|>F)5W090vSM%5+mh&3$aeF!4`I6fwd5pEYS^5&E@D)>)io?X?1UwR0hq;BwcMGPxJg~uR?Ffjp)BU;$OCTc+g<hGIUS3e_H4A-X%%_3P<pw3=vqz{t2vXpVu@;lT0W*{Yz2UnU&cXu-niT#gJph*)<bW#h!NXKjo_1md~eqkl7&#svXP6+l?h~d-2+)>9xE8#yFk6PRg9@=y7Lcy1=2~qzz>I@+|m+l(bU%nZQZXOhmhw!5|7;#oat#N`e0cy=ydhR^Q;~A0;OAUF}G&~b&O6in}QB00f`3fuF*!%*z>gecAP<Q!LO#<)Q=QJvWZ5JO4e3TeCSnY=dU=9?$Y}`lJ*wT3Yho#Q*gXG#Sci;Um$_f;8!ATGK{dV@&^ZcJn7!MgNNzW6l$)12;2MFKd&Ke&ey^0nP#0JsO%o+ZC(=kk}6Bw^|kM=@*XQVDww*s7yE!c-2TtWTmN)O`c_g%re`M?;s3VXMM99^AkBdmKEOs#ZNu$SuUN6`A+N{{Cuqwp%r8{?~Q?wMgqmRj7t;ZXPr+lb2FFQicJV?mXy1N~fao1|x2Y^lq14vL46${nk-XJk_k;%RbIm734xvTbgdelS`pPnSGtNTA)O^uwqZapR&4X6B?rAJq#NBJOx!k8ee;30MkzoedI;P`NLl+|BU&+288muUUyNYUT>1#*9p^qQ?-p;6cWD;CYO>%=8;$o|{j`m>-jGG3NLD;kya(X$Wd2MG#W46n0kY&O^q;fSeSXceKJqqI!dqDqU_v*qp1v%m(`*u@dEPg9rBy6F@yqA6(vW?{0cgHx-zSm^b<tbo7#E<L9jT(Et#Uy5ErW8}IFQfZAva$UHue(MD~ge+k{$lgq>L)iH-d`#XSS;`~hyK0$i0Drb~96kY$1IdZ@-AnQoqa<!)hP%&PeYSwIE4fpep^~&KX)dT%4<3JP25f&cT>>cQU(3ft37A@;_h&CIuyGF>U0Gxoq;d5ZNOL37L0{9CpgDs(%eX{Ed!CxRM5mdtS8<2~w!i(UeUDb3Ws*D&X1GgWyKMor;kAYQCOmvxnK!sx?qlt6Hci{N$y#IDn0YB=X#ABS&Qd+(mhFl{qmvnEU8<&xCA^@C#Wh-?9d>2Nn?!pi%#dg=-g9{x1;Rs4SYXg_As*H0yiAm$+Z4M2aYBkB7?(YEiH@wkdRU$iar$(%Uxd(3}#Tq68IpeRfWvzL}kWW9mH|^SeG$mI$2MK3wl*m^pr-hQ1-66??JE@vi2yz#hX3B>BH1!`(U#|r|lbfiQ%H!NBQ)fLw=R#y{7VNc|O|q-@Qt4uhv2p8UeDgnyZN<l(hiy*J1Lm8GY>Sa$;>jFX%0R>I=(GO3*xn-ie^e%h!olnv&vH|PFco7b=)-QSzP0pnxEdaqVbEcu7mi~?)TVqmT12YBFE-RuqfmU=oKExP(L;h>kR429ZXF^e>$7N%R)5jK4L_b;V@%p#0o~;Ju7pPtL-IL>Cnk=Zp0apzU}@gz$5Ji$P|D1><B=yr%|OIAnSau(e5nJ@q)Y>D$xjuYz_sX-=shFH^z<e!at|ycok53^XEG2JDNOjp!5#@6`IIHFCI6mTipGj%Ftre2oZxMK)4NaT49k{sFE}i+HL2J;SpTg;*-%le$^6R?S+;a(JrY|ZGdIeM{7pd3L>yc}oy>hH;s}1uj$%_HoK>DkwNI*a!{hx!tVbC6I1}GF8AAA>J>QFqwJ9EPBwdmTR($WAABoK7h3iI4aDs6C%Hvf@{W5L>r-~udDMsMb<_=noKDw~!5Z4`e(-@zE8KLWAp$ztDWVZ}D`P5oB1rC7CFT(JXfjGL=11Tq+WMBE`HPY62hRel)V5-Flp+4b^_$Cp3TSJ-IhJ|c)L1+T1)GX=ms(w9G)!6E+V);_Wz`tK4#U0ST7Rs|p<+PLPR$GEK^F#+=V;>5o#Q5}Z|HScCZM;y<R<DhZ`ZByCe4r@AT>luMEjQF$zAL%%fiZ@fk`)H^SI3drRGJOp)>8RJcXG_4h!;lmfiosn-bNu(5p!}`VyKI=KxGrzdAf<O8*VcisgGKD`dQimWrtBPZMklvW5`rQO}D#%4B(9$fOl9Xc$%p3C$0bBz9MAaoY3kXYG(ig#zdCMgp7_DUfOr}B-rPlfD0OD)R?KNF|l)*ogN?Ig_TFwx~h4Ya6pr0{b_0k9C&Y(W)vLV;}S%2-y=W9R*Q}j1A^eSwkwiS1VZ`&V9!ZZupIJoottE+1<TiwwwqfxZ{d>FEUILU%)8UFO$?IRvi>{V2DA#yQ5ZAG8hBEVWi~^2^@7S~gv``xP^+57cyZ(ARe>k~I=#^$DHKc|(Ud_2v2iJAB~P_Lo|N!e2JP5J2OWFbFebIdh_DEQd$sRjFyMT!8G4#OV)As#<<YOkuzNSQyqE$g>`4l*RHAO|DE55M9WM_ru}TUkn2#A-4O%`{9^l$j^Yz(!=<ED&<}x?^Y3&&FZg(Vtj#V4EYHTNoS$sDPn6(`U-;(R;l)}wRYnP1vB^7fnl8mJb$*OLCiU%AA>6X9CF0iArtV+FS&Y*!{I_r~GkGvJ9{&#VcO=K-(>E`810;5v%cE0hIC<1;Rb&F2ohG7yPExV3x$p@;6tUNYQJA&txa|oX!iO%;%srePBJp#b^5(~W{kE}^InB>__8AY7k2uZ44tMWE;16~Lw$fPTRrCAIrKe4zX@rGr#f!(8nEJMf*1En3Z8V%k=)GK51p)s0BE>mK20zDBrO=yhPan^Ho%u()03Jt{(r6GZ;a`W1eO1w2|qU+AYfjf-{S;0ojs6;G3BV3KMcaCK<lL*WE!^MpWci?zj9353AyXEMzkMv4LkfU%QofbT8v}=9JOd(bs^53L%2Ao2zM^X<{U762#JMhp`EPRUD#e~8_Hor+rMo8ec!cs>@id;<OGW5L2e{h)rLLV?!B5TebEx&9NXJ}<8aMVxU$=*d2nIf_fkyv8I=TY<?ayr?N6)J=@%;8ogn?-U`iKd^DTqT%<Ji{nhpI7Elxx*d7jCzhaY!r9xx(SzNN-yuF4l&GSmwuH?h)HqlcS0Ut@v5MGA-pEc!x|oIUeWLov&D8zm&00cUE*Q_Rh4}u@33KiGz-LU`W;p0yeY%J{ZN3s94c~*Yvm)&3oE4N%&lLPT+hhx>3fBZ)<g?$&8BNBkW09-5nMX0p{4wvockb=(JwZzAIKtqo0={EdLdq>dMQ=IFqBo=WnylMWTC$@HIO4@WRg)W${J)A@K1q45NEV7saVY?`&JI>4b-TgrN$&|vU}yLjR`;~{RS*lw|r~P9bsEt(fOV_`R%l9gJE1;NxQ+W**Hb+<3^~TPC(+a=&;AurX5&6%H`R)VK9TebLCL)#1gZ_2V!w|D049q(<(Zt5eXTcPe+RtecKYO`Ufq#yf@Yr4sS_4?qRcB(0Y?cWDCgz6#xli90C?f#zz6v=UEEw9L1TBWF+WEm2who#(OPm4+Jl%o?IFttT5OFG7XtmNbnRgKH0X%&G~mHT&ugQ*vH2QqXerAf73VLl%mhVTezY<Y<3LNgSi&i4gf?3oQ-LQcDyRtn(|(+vR0?k`2OE82pf?478(homkUtq=XdII0-m=BTfGKZxyV^A73J!upVmJ)(|Z3VG5nard_MJ4v%Ofu{N2c5S|wPCwzS@SD;0@RH6V~%lp^?Chezsb^v9;Qn6=6Qa#M@hwou{OCkz)C4AzWiYkF;=I?j#T!MYz79F2kp7cz?*c@+@NTsV>MF090Hwj?|WoUMhAM1E(H+d>Wo;v);#S3HUXrP(0~o*dK9q^fl~=~z8~nsgyk4^r6R-hK^G5Ch0US=#M4ryU|6L@p)U!eC>5TPjtjoSCXY(2U~wO_o=^K$$QB0q5=#6qT%Mm8r{06q_^%AdcLzt3FS6@jBR+0{KjmqQVLC?6~@%Tgr@hT-1pw+Gd{*@f`vwLyMCKF?I2QP6WwQ%;xWG`;{ud*S|lb0I=HA%Sv!sc@8-jfh~wsMXlAhb8?jgiP3@;T^hCD0k{;PhlD8MfjC4*mBBjE0{t^9TUG$ffMyneI51viYT59E#xHAz!h@dI^@@vr8BRf`i<&ZrqbCMhsAvKu@3M(Ij#P{FGfALuSlW<{V4B`D<r3FBfou23LboRf2#-~$Jp)ZV_Rg|Ea|GpKt^_pd1GE4D3OM<JGAgnfj_jw_O4P{MxgcuF)o(B>l!98q<b&d07^WjMKtP`o*bNUoJGznm-zCxBc>#dfM}c~R3v0b~1icBO&-G{Sd-DcExM1}iZMOWO&-oOgU%Yg8C;5?QDcuVOUzq*K)dIoGB1X?83s!1VMw8U0L~+f!%exR%60`Os3j|_55`drf64#(oGdOEkur&^$e1VDh2^9tbTJn0b%}xQ{|C|1T?N#kY9EauZ!M;wLv`-a==$*adGmK^^fs05Xp*?G1G2WR<8iSn-=uUhl>KD%Nsn_Cxyt>UuG(s9-f4g&~w6Vb9x$E)Si}Aw<&2~E4PFjIXSCzAh<9Om)Oq>?$$Uo<~a3VSjos0ujO1MTofg+PFWYDP1?2}PO0ue2cU^!@IKU(k#qA*JZU(MNT><r9{n`6M&v{{<Wtwm!}-4Fe|_#WrXAJ3X5jDAm*5gT!t^?q%Tz47$3b2VF2zoR8Jo{t2i{$R+-<QCfT5M@rb^ph4ki3CEA=M3Bvu{479S?f{wQue=?S&}AVEh?~uW>_1pYLjl)tpu?~34{V`gtX}UJ>b)hbg1`<0pW^V!b2y|)*^f79XfcK@P^1Ni3f=HpX`cvvh+ldxPkG#T1s2zun@Hay>{@e%H2jwqJdIPgoWLo!o}_6yx_QnA-AW##2skRrVB}kJkbtwD&;b<DfiV^z5B$F4Hx<I)(d1H4jAqU+{YL`k#!$YZ$c?EHin95gzz*J!_E|8R00~Mnh4agSo_TOzc5~dk67}KwZuy5KZ9El>o@XJ{3%T5+i7_R4{feIk>`$O45|kMml)v!E$)Q1nqqXJ{%YFE-YF4NxYA<=`AYB{&}&xb`=5B=@QrB(JP2$0BqFvhO{Cqhz8~&pml1Ml1?zc&3PQ>sW$<W4$c=8tPM6-}>MkcaWLlb92p;#iLb77IX~z#Xnm3dD&^Rd-yz-gs))4&PpGL`5!Gj+9v+4^@;Uz>AXT@>~;`X6OUO(1%qAJulT*CCidKypPgCI^I0|Q+7+{jAG;C>H=3P0+l7_#v4kYb#KyyI*=X2jLb4}ec-CmUCKFo3~i?|2z5u9})TL~P#On!FY`ay>ZxWGH)~PIl0w@PLXsBw_V^amC?HP@A@GE_Jfq0(q;Vl7t*3lqrw}yUq%j4bTs*rALFG(RU6E0P;l@6@!X8Utc&Rs<)TddA}~TD9@k*xelCZee^J7YSEdJMAy%1CCdp$Km`|mR>Ib)DXQOZDY>?+eb~qb0DubPWM2a~o9#KcUg154m_w@kX@G)uSK&y#V0LV;=SA^Y!p@^1UiWRXGF_8(c<_jQs0_?oEzGq2(Vg`GUq$w#giij}zfkD5J?Q_h-?Vcc4$OdE4)GzY;8eRTVDz5Lq1~!RFz|<@Qj;MC2{(-K7O*HIc$WIq1v&m+S_Cf*6{Jq*6Znv6!5jR_G#8k^+0W~szWUCtE%5X1MS;pDxi`(P4_tmjsmPDH=pL0AH@O+oaV>0N&IK%=q$nFeT@_)8{)_`EjOu$WFAw*jWCTf^s5BN>kJNkqqf?<&edoLr*8?Nu2MPWHJMiNHdTIzikDM|O9lrull*dkp70YR<Hy>7*mE$hS6!V`JFCq%*tR6XYw_Ee<!05)l!~w_7L4Oa(WsB<@@(d=N7f6=Z3<XnfB;NxFB!I0py#R>kbD6iT+)U%jRv{sTjzx->(0-j%vv{8qp?j&B8m<#4(;SEbkbl`4+|H38@peakM%Rcrh6bRHLe(#5mTqPj`N<wzFE|GrSP?8}5XA3ku=rd2RTwi()?I!$#@Rtm6u(co69l)7>-o%!!;Z$GNtIdr^e*@dtB!iO_)^Nr;jkJ_{mrSXtvo8S2bS=h<YX-WH&^4dWEcFsMBwT*CA5PWEYxxhR;uz+O;e^foidKs6UI5`WGbZm^H9x#Iz8ZNB_c8{5>O$cx5;=YFH&_O6`GwUZi{*w?r_FvM7~JYAsF6<^%NHlxWFR7VRmqoXr=7kA4VY||GA;VEJAyvGJONRZjb9-UA6Y}ib#4;zB5u_@e6dCkQJ%5O$?d|=AZbNzX_KZ$t*5LEj;c(4N-Scw?N0s29E?000Ngp9tY>@)Bv+hwe8UWyX{#ZNfSwD#v0XpMiJ2_0a)JU`3X!pGav0lKCGl*7CL$JA2s+1y;uv<!9o@_)+*{)(uywpUiMc4xCS|h6qh?KAd+WWL+~Dp*4JG)s3t_w|L3<q$v|$4tuX!JMguf@-G9$01GDn7)8wFvXL@a%2i-1tnd&htyoEMyLGe|faKk2^w0$kQPivBoUw~K%N}ht&O=Kqb{Jw%<VUd%?;i1>OI^rGtD2%*v$uDr!(88EY;81cR?}a7}R)~6oYDzhx%NV4bRd}8#5a!yxH_KpTTx(b`UU51>(I&6Wa1YW)X$1D8T8GRfm0E>Bo&R5sf}AJTru9v7q?!{(7m2SoqjrpeQhu+{Tj+I<lPM)ZXgzreBm`mMKqYFSw}EtjqYfTQe8JXGnGz5)qhe6~Td|l~#nWGz0xVRb?I3EcWKSfJ6t@p*suJ!}5ihqhH4VhQu?yxLf=Uxn8VVlBK6zf{f5*gGG3$nT7kNAs6AHQ$$DcSVgegC?#xJZ(-k0AXjLg9IIOrCrF;Tg~+PEDNj381*L)8$4m^%|PF#DH6NjCyEDY;YhRnTl)YfyqZmdv#)P;()jL5FG{${R0g5h$dKjb*Y(zZT(w0OJQ)H#qiI^}g&0y>pt-uVn7=E|^W{*_h2Y8#o1G-fSQ^jtglZl79;<YS~Hy*uDo8Rf3)2Vcveum{I2*V9KLOW9MiJtUt_zF2@6S$5B8hu)tA61_s(Y)LAtY11WMTM2T63SqtBguQ>|7ZoO82D@cm27+DBR<@)q@Een9ObIytF5Xw>Bri^M0%n>31A?%Z%t*am^s|4VQx2XzY)Ox4MY3qt=n_6*qwyoA_Tpxs&)TP;q_(&Y1NI(~TbwJ2OgEG1;|3oU!2v(0;lc)B3RltXwz1$*ll$&gB<rIoCJ1J12oIQ7}Yyt;Wn_^i}KqshEVpy;WwLJ7d0s;mckJ+@~3+7qHLYolN&_c!;(J(N?njK|z!PqNI9Su?*Zuam+6TxBxs6$(*eNUKKaci<E`}A-N(8*9&p$jF8xQ1MR%I+bS*}oXzm1x<~?6Y=8C3-qkadzq|ftID<Ftj5G^n*FHqa)Sq=4Sr)+flB)gnfV-(dKS2ms1~(+UHC6K03bLiG-U4AnCiqlNC!dnIrx8v%aQ{?+OM<(R&&}xMN!1Ij%YsAQ6G!o)_(Bn6%G@hwAnGjsb8qNQW|sCb9c@aR%_SS^-K5t(V-DOv|8WC*VRv)Jb%=Kk>Us2tAj0O2A8Y{SKD-f8Je~=o;I%h<luS`BH<M(n**NzxR3wuhtpUvo6I&+AVV6;@0EU!zK02qjo@s@SuA0{a2>Mvb=F@s4p!mlKQ^6+&Mh=T^uB~R0LX~{UiV<XC}l*f^2}$zKwH-nvlH4eBoq!tLM`;*5-@-GyC#sVN8<m%MSBkT;0VaI6L|!TIDKU&Fo3pl^#$qe)m96gk40lBfJY^&Oxj5&Rb%ow51-R7s981YkR4S2!8^imDPB8bfQQ+7rn<B?8s6G{n`l#BUZl+idpp#;9+&$9%qhL$&!OwtVf*#mVn0cTEUCo*t&xSr~`iEK=l)~Xy!t}e`0d_m_)MlwXi%igwuZ}%H;TuB#^Xw1Aa;#t_W%wvnr(r*l21iVVhfA*eHU$)&qp?`iFQ2TNOw_2mfiDk9(*(4#Tm$6&O~<jO*Lv>$&iI!QD4Gb^=CvAmK%uI{BuM5ay!tes?r6N9u&c{u6ix8X>P?Gd(u~hVp-9{slLJRQ+fTXi#I*%A|XcEVvFI6;%PPEizr!L44W|qDv0-6P2KMVGO?@DZ5=cu8KBEGy_-vuna0%idiIjL$tjw?W{^$j}>=G3tn!4!|@?_8Ko3Ubqa}2(Jdfo_O%<+$#+#tNV<C&r^W+=y5$<cK?_|v=|3gkK^mbwYGojtuFfWZ(@<Hd;{AHGQeh*WSl}1Z_!k<V+=`A@OodS`z?<N_ToJSrYJyE&dvFldJ}+Wpcn6w-Rh5C8_ToUoX_wjy^aDRhicDMtQ>zF<Q=dPHA22wb(I%5an~h7ebA0K-$uE`jQpZ-Za<>qlms$dj`C;-N?zFBmgjl*S6$+Rgx~)1V+rA%YJeX(tiAyU=!cdr&Vn*3Zqj$a^q!Yh3Hd)2<wR`b<N4E8g*VR7n9Zm3w@F;v2W0lk93EuTiOOPe9&!;{M<}1mZ36L;x?8_i@#a_BgN>EQa@L@yYMW}jErS$MCH~8=hDxQ;!0&fdd3Jk2Z`EUz2qE6n0n0;n*2Kwg%>Q|p;S_i6UVg$woE6kb7#>I75Y^)MV{ncGMv-iOr)@?)2tl44Ne^teK0<|>fWV?1(C2p19NUMk~HadHdE_XPfe6F`I*@(LuuAhU6P~b-dPDcqk<4F4i0x#?)picy?B}xjcvFliwgw}P(*I|S@3ht8}CI$1^@E$C#xQGy4pn4AOJ8``BL`ORTIReH!V$(@|{z{!GI>dbw{~!`d%t9e~%|uAtcT@0X?3z?wzPQ8mg7n43Tc%LJlLZ6OccH>ut5~$@L6#3J#Z{E?{>QkH0vO-q2vm-p389*31Tlbw+n{qH_hD@9Izx!`#H<`(;9wlZWCc5WESMPqBb%>~75|I}-f-(S`pFiRs}<-}ZE?@<CDR+WtfV`B$p|<nqDQR!N|4d@4NOOUKb>{3{L-F@%D&<A`l^-FZsW1avibif!qE#lz%ejl=h1|<R9ilyE9uv$qP7@|W9n;fneVGdt4~7p+KCPIdL86^cI?v6e8;wS)vx(!$r98pzkB-`-C;#uWB>(jLbV&P9wQ#(1pDK>9b{5_0k*#CqOatbniQuwI24{{m5UaL=;z6Eq}x7CF!Q-j#VXO8mx$z@>lrr0CQ7-`-(f_7vW^4kC`kZ3lgh6L$`My}yU6uS7q0b|;~6Y^6O%t6tfa}IjuH^Bui3`s+n-}Fjm0S@S>eq%^;Q}m5o)7eWsqU4cqqo{jpg}lVPt7s2Le;YS)GLFp^6uKr9GY7wkaY=HyWX5u#WKmY!8i4_;QPaYTe|X*wepC*FNOdP2=)Jwf{wEQ>R<bMp&G3Wi;3nhzUS0I-6cPo>094@%xs&-N;)=WB@!wEP4mQLD*8huuN;U!a<6CN=J4C^xr}4I!2EYs;xAFwH~I_#?v6dl)7L)f?KG##l4?~_u>Yvm5wNyRyiO?c$!T9UogD}XZvZhScu>o+!FZPEdFg%5vsWY`j=Qdo%z9CyRQ4B{k$y(b@4aox;tX+OUe($@_a_+?&*E>R54SqCXh>A8k$`gs)AuTbGLza=WIT2^a%7FH<&A!ymbs_p!IH<bu$q4x-=5FH(Vh1{>brA#pDXuJo&=ogZsP%&$XR8F^o%T#<xHt2xN`=?F08jrOvAR%#BGgvb5lBcxW#=?oXZW7kO48NWI|aFiRnL<N$*O21UY&YX#rD;0_*|<KrW_dl2S_^!~EOta<FWvC}BBViu<drJaORj|hI|#u<Ztrr!$^X&9-S0WU;8oCHoF7yPJ>8>khrM>wztWfsbh8E}tcRQzc6*_%Pi`>sc7@`B)uGU*2GYG|4{@5n*8E=y{0jPE2Y7m}Up@xDm0Cm!kkb9t-N_&3lS8%l=UGT(y!pt|scChh_pgp@@xnA8pJYu3kMBu|JVdv+M)bli8kv%<3>NP-<zJSz%y+bDj0Z8r=`9GPzgI4d$=X}LE{QCcPk*h*Sv{c5saKcOlTpgJ@3ID^43C&CemTXW_elXUBtUo6WV{DjIbH0ovD4nD#2H9X$3khhA(YXeSC5G}$5TXnYDUBzZ6Z`t7ekP)bgTi;5<Z=7g<@7PSCV0DmM)_1=a5K04<#~9IpJ4(q?Wv-i}EDMxl6bJ<!?7$1Ea$l^SSO!DALdkNiY?g~>)T#<feI!;1M~er6mG_bL0^f(;7yWX%=YW3AW&ecl4R~6?pa9>vmpNJGGHIS1C_MQ53gdTz{1TT%i5-ZmAbLbZ0MnCukd~L|yAGbrUB=v2E9e96a=l{3oO?qhijARv7LiWsRsQ2^3iG$_yl)idvgp!7@EE;(U@H35x<TX8wEw6tdchsNts++}QceWi|92{(phGl^Q^uD~YBZk2l&CKSPk*R>cI&G%T)}kM^_2-zVmw2y^=+FA(Q>ncCB(?7@RW)S+k*5oJH<j!@WM}AmTfT-pt0{ML_h?nZUcT>O)HzF*5J^RwO<{>uPLx6gWyQPV@cH?L04Zg#%XPk6L(noAEt%c89;Je1cSb&*gUu@K2IYxQq-Z!^9<k&D!+cZ>K?&3qf+0^g(p(r5W-_$<cT|m^o@X{1K=?32EA4mD;mGTOpePkcs`ZU=D_2?9h&@!r4QQyz(>jr5rZz!M=Xc9{`nxZ)InDn7h)AAn(cCwq>3k(uYsmq!qk$YblxmQ@zq6n8F=+K%HUP_Na3|LdJM-bgi~E=EMpUG7ST{pb50><ifqs%q&0mJVR(sqAF2mnN4nj|u<p{H|CgVgSXwNebc$ujZ@tOzkWqnYCX<8Pi&U7a6OdD!R2d)W@Lr%wb*X%qMSnBGf{x;`u}Iz2fi#7Q%h!bQI+)28-&bxDzuKefe6fvjV&E>IKfRLtMu3v&LRgxo(7OYE-C5jO6^rdtwLmI1563zVFttYxT?ayJ`nVu+5eGx`jRidv+o>{k-QDNluYTnU-fmIwP(K!JXYIS-m8c8arTEjYTgaHi)#TeWV^Yuqsw^ujz|i%d;xkva#^vvD(F8u_+X(;`L@^0XbW?yXV23)RJemlA@UGFc;=zT|aLLnT7MJ919EGtXPKPXnazv=3hO-S?)8gos%ZYWcNgUhT%`FidB9jAo7lZT79BAC9MQ}*$Ps@uP+~~Lp&uVS>@d9Kt9MqMn#?=&tgZ)-MEeCmcruo?koY7*l?sg5q3^-1uw>(ooB3|egvkf-fVwF*Rq(tuuU65NOW6P66Nh%kov5~u?DDo6dhx8VC?g0u7pRT&0X<|_Z193>a2*?5~7fG3ort;m^(}<zS>wvV-h?tF<)+^Bxknm!^08yY5ee-OR(vI_CJu*d+YmY-#`K8$tK4Yb(BdVxl3pOBL!^PNXl>n`gnxfv($>=4sWcA!fTGpdHU0xt8dAA|pR>OO;ZQZw-S8)F%LqS!2KYhRE)l}^CB>_mBzAO;?765>Z{A<y!vD3faPHAGdH4pvrKvVBVJz;$fW%9_$DM1`lc27;MT7(|<VO5Idle9P>_|wvuNS_+UWH6`P_V={?;daXeLpT981RnfI)(fDOBW(u!0XZbXU&5CqJsEw{0uKSj?(3E@+LH@#^@MF93S6fd*{e)M9dfOVgZ7_{%z`l(D2b_EbyB%%vP(eqNmsP`Mt@pM`Z@_aHMf8HibsHh-izb+b4sDf=253;XPmU4nK!~6Qr_+mtBjyU-YnJ|xRu&Y*PjKWC9ZQ9I;@rx!GB^1;Wy~IBSVJij+AT`DKGOBsDD@HIa+@r$Q^V@W<@M5d(T=sikSpMffo0)j`UnWp&|oZ;s8JVVnk-CiI1a}VUfTCIK_ln{VkcLBYQ-+WyW()V-mCO{%3;Z5CIL;Wc_>e8JG#=49DmZH@vsxLYSAxIE8_si$Gvq5b3?e&cc|>0bj78r@>@taj896KM+kwPZT`S<o#^=p>?}k^{ALr;a+dlI?=`%>6KFk)#1H}fE_zHJHP`#4RtR-zSK>i=REi}1zbhjrnAtGgh`G8pf3K=i9-s9+Y54TQ;Uu<3EMKa#|YItchtyYni)?u7hkQYBja~c%6smxgQT|**$RsmXPua4a^EsU=h1$^iDgJ9#+iHm4V0uH5~qR|inK?HBHc5!{0XqD6i}BzNMgAhmOM@q=rQtG(_CtjOK!R4ym(B6j)yWn&pp0#x{@uK74K<Xx#Su_8Y`6@M9W7kH^=@Wf}08MQO=cF1d`k)<MlWld@*BWaN9^2j^K2xP@^DG1N=Lhu2y1XZat%6kA_rMuZFA0!puyyHKVawBOjb&BRg_nK3gQQ<y2dUv@Wv;JCs@JN9VQ=0o-Q=(?qe#P%Y-DAE1pRX~_4Pvo|Jp9`vSc$xP#Ig1y>a0d5w94&ts^jA>HS)DGU>SD(y+pgtSAF@6~NzY-*(3nL3iWEbG5$Q}cql5V(MRe6+p7g9MA+6RTP=4W>v8IhHkR$hlLV-g%h)Qt2+FLV1TM=shzp>aNEEV7{&yj-RHUM<Di*x>gpMhzeRhRz?J2Izv&c))3o0$^zAgK7%1kt@rOR(d&iX4NOmVraIa1T2zF@iSI7rR#3=ehzipg0X~x-debvm}B2-?1+h7hL-(Hu6=Plg#0=A#6x_Yf4A@UOzBh_dZMec)&x?p@26t<Y<vu=pqZ`@IdD@iVbXO_iy30^EPeEKaPh|gA1p*ao*y9dM;?z1Dd+d(rx|_J&eWL|H7uTB$c>X>Y-l+5Sc<~{h9n36AHk#yPpfaJiRB@gW!>Q567h|nz|i==%Xq8DWhqplb;03$dOd|!mHxtc(Y%hlT-G^_Z$e+BxCh^@VM10a**3B_cTfONFNiZff~pg7MQI{)toP1BVAqAVzBgG;@P$V@w027~ccXYKP>3C4s3r&ue5AB3!Kr_>8`{)pQgkh|&KAB%f*A8MGDEc!yZQrIs)>RKkIbO0GE>nV)}00~yh<s;i8hrNcXGtOQHeLOMJb_^MGt#4Qa2;ap`Nvp49X$Q#W`xCX{SaB%cLI<6f!OMsBz@@&2^H1#{;G;4{SKUOG7;6ZUCzt<Hk7&I0EZRi*slqd_v#h&JfQGn#e7j^_R2@4k0<0*F@)>xE<^05|N|^3Y`!s;1l|6j~Ker`12P`A~xBUu{V;EJh?I!++qOEQZuWqjM}S1`XE0vXgRm22PqRl4SnY%x+GPt<lm#Bsnm)>=pGwdlh1n5rr=BmoR9}gvXUvpy-=g~!RF2fj<1bT=!A^%_2C4a-Cfox)$^Qxj-FoY=Y|7rV&&{>=E~A#Yym%Wb7BH{k43JgNPM_i-WNjm71-Y4lN2~h$|p0BcDZ|zq8X>4JW5Y58*sg$#3{Em(!O8Low?S83G#dRO`uZaE0z)F#kZ9Lyaj(MLK-37+bQweeN{$C)dFiSXOd%ZBPt@GIFf0`q}e`>>%6-c0AVy}r8B>JHvp&+)h-pKpM8c3W<XS^aQ*RUR2i+#NR8k6KqBdePdniVw;H<1h~57~t7Y}Zc%J;?SsW;fghwYZJ6e%?v@nXmIcJUNr(!)$@?FZY`b)=O665B_wrKCOay3S?BqvPm9qESKSZfxgh<<;`4lV>yfl;V4f1(XUD#v^7A@ITSiRDV?htY$$*Lyl)mL004%En`6=Bkp6_H;$}9UOvgQ3lGE`$UH!1rwTGTIa&1AFoS@w0R(y85+DapvQ=T2CW?%1=$6{OfK!TQ;@5e6Xz)Xl<ti4dq~nY9S`TOb@EbmSrjYM18G1llC3F7L|8Yjt2P&u-IR+a!p-;ka2Bo%`Onu!@S4dY?!0utk+f3U1dDkZ#g^By2s5l^@N~sKY}(P$2I3g9W2YjM`eE6cAh3EYl=?Z*!CFTXESahJZK~nbksdj~Ao(F-&P#!4qp#tr2W0bBPxjD9>;4r5;u=q&=PaXo13@^-4R++gEy;&IR99MuImCXjEcAz!?N0@d^R!NJu7w<TRqIcGsS7ko8a3}5Kq%o{*6%9_w~t3E5{{?FnZICZ0Y(aH1Z+qAl)}o8J`sjC#R!@vFMLFbpU&JjeEo?|7Bo{P*$dx2U?lVoAXHZqXL(J;|FwWdTNoPIA2;&~$v%S1sOG~_2KhyrD8j&`5}bGW_&hJf3n$%1oRGqIk%=vH_VY@!+EnSMudvfZbRbeg{Y>To20YJ)bV5$Y?uIl+&@|}H4B8x0*o!;9p|#5Myjjo68sR|@B3U+P-4np~3O_))QWVW}!<}K-3z|_^#c+Q)#etV!>x!oZ^adAM$rok^XTj;<KYjdcuD+%2;(kP@oc5^rKET%mso1)uytEq2>E%T_cQ6F4g_&9@4c8f*L3vEE&l|@Qx<uMBOSS;ptXpmHFbZz{;At7jl%A-poGUpLb_oStCk(2$IQptk!u|va>Fi_+O>7t(uj<zR4cdGdG+7srV|*9r(7Cs|eldOu56!7U5H)9-*p5X|8EWaI@8WV9Sl73H>vK_m!NZ9Vx3bC29FanD0UDe);WpkOTi4XBoXT57>50h}33m_~?O*W$1f@q-8tja_%TW=Rsi$1p&qkvyfimTDPe@HX@-GGnILC}njYC`sIULy$WGJZ5h0G&ZWCz*|5$0`YIjggjMIvsK8bOpBP))CFe$BNavXLe#kRChLK8GO*23f@fG<FZ=)N%;{Y+pkVo@tzVhQQG1y{0f-glatHf6FBy4+2F?S)sK3(`^qr`vPMTY<c9NNU-T6ss=y7DODY@W0MGJ`ooBS$|rYIXEs5d5%%Jv%tpgK_^mLU&zCyBctu-HZlDvyzTwN>o{ZknFLx1o+nM&kFzd#Ua@(n0ej(==GabXc^$rcqXYZWO1^2JM$QYVl#Vt$DacwNnw^gP0uJlkVDo+cbj0t$dI;yL`m{+#=>0L;uhQU8XCzdtl2#APat~DMPtBiBQu>PHJBH(P7n>4_|Y;t6Su(KXrg3IAUsYAtFjT~}wckrk6@y_5jdeD4XQ+`w<rxq$fS(r>iGN$(?y=3C9wOj#<v{s_Ps%ZgFIU5#Y$n!dB(G_brClzfITOe_&quO%wd`+qYpiHCF!_!1?QedI0Mbug}<SV~$MVd8xm6p?YV9o1)>3!$yKBWcfcfNr*$_<{+=^2Jxw%r9|YJBO9og!e#!OxPaDLw+>+qEeg(~BfCe4x~(m?2m<g;UgjWYK+;x?8fM3d6ttS1h6CUw*@%EC1i3aFE_VxEfwywVMI&avbE2vCOQfOtCDR925_z(qCO$xq38Vbu9dkGg;;vpPq@#7rU-P_P-#dO*2k3w*mgfa-LWqa?@=g>O+o8J--s!>Tg7AA?<WYV^@R@0@za=T(hdUc0@A!pZu&kA}qp!!&No?B={&pf8{bmS$2_Yp`<r3I8>t|Q4{}q)bMjanx$quTti!<g&Fl0m8Kf6@5jczVUVFU5xovfO<pF~(|JW<Zd{o3T6U(^%l~ey@16a^YhcpKlpk%cNJeF+eml_a0StM!d~0p6Dr=h^mbzr#orxB5JQbLGZ0)KzWki=9Zt}gX#dy*eNB_X353Ebyxhz(_W;y_js<kJ@TY=XDMR{JX`guTlvZVfQ4V>axYifD}t@~gct>n>DNTbt8NS6X<CVHIm!fbQ9$t|V6h#(46<;rx4H3ciAmr87*G9803+n@YfJy!-RgJ=3`zd@Y{!ZPh$i>kMKEyaWg3IZRx3)ymeuAA9L>4MQ7#eH&o$k-uAJ+}2g@3G;I<BRCK>^Sw3qhjWt(Eb*I{9rI&ni|DQ9jJ6$cC|aCRb{Bz06<KgDD}gESfzl2a|rF%^L^e3#ump*kxu>CkYxa_a{ij1pRq*9-01o;O4boI0cU*;;oY61sp&2nrJ}d<%f!9$`2hDogX>uv33tb8lsFho5l9wn8lp~lbpPdSkQNTib2b^_Jv!yuW8X~T=>%%u9m#VKXD#^A7{xK@jXI+%QM{|is9kq$e}w-2z|#r_xd+_vE<AAVNt?_6Va-XRVGOrUE<;k;Hx1tmtx?Me8yP|x`%I-H)+DMcC*k-Z;)$i_z$!ijSED-Fi_u4y3iT8*IhPWNA1?KL?=zVfly5AF^OPee#+e_d#Cn;z<fyij3O4Xe;dW@{2<a)(4Af4>kW+QeCV0tCH1u$}fB7WFhQstgd{0F74mjdoQRPphJeQYubZ6m=9MEBBa8w^SUNVYn%rgqNr-*x3ibkMQ^@PcrKa3QtmFRxW!Yp5J&^}&Mt5dU|JDe1;wnl=@f_Q!?l>8Kqk0<PqZreeVRncv$(SGE4G6#pdE`X+y$UF_|GzFVumup5)*BVhTaiMDra-vyWlSeEikC%|0a!Ffwa}7_m6T_gaWq(gVF(t)>0}V|lr2!uYCPIPcKC53|oQ^&y#%PH&6oV8fy6D;^(Z+u+n&FsY`)8d!GLrba7TL!XfQ2IBiSgN_T0}Sq6cj~j+74QCf|<D7s!$KbdZXDRjAnWi8<&S4L}m@;7@nM7>yD)RmoLxcDo5|g!cY!6Yjp+tUB3$8e5*fTmenik=hBf{0AKd|8apRLJ_m$u2}n6TbOB~cF{62vZ-WBSf&_l_%!N%tpQi2yWRoCuWdOyAWx+he&-Ir7Nl1d=5wTzA;x{Kh`{c1CHHPpu0#GVF*`6y=Ro4qFV6B^Z+$VQ#l%DKU9KY}Hfu!Mpre!SQ)MaTp(Z%DV1I#|bfmAakdyt=rof0za1|ArlLW>9ktU+|`DhTWImN~afa#5(lDDX)RFCfro5{bmMf9U=I(ADq-p2l`BOA(9|-lYa%S*9pJSw}%dv@D^C5+Ihdw*<UQzy2%F$9f!Xi+l&5?xE%d*IxfFlvxH|a5??k1Dem%;$96Z^^58Zu&@gc(Kgmb$RN;L**2aJ|6<UeOu+FOw$i5vXs1B^gB)F?^WWT=>ll?;QG9@&Y=x7}=5nY!ndk8Pq=Ch7Obudncqoz7r?{%fH^k3mEqT-{GBXmfr&EcmMouvq68?}EQ@jNiDgT!;SO{&>g})K7C{b&3%XZIVv(v=d8WN{LkCJa#vCaolMDNE8z^4nDF?Y2RUeV{H@1pq}g#KT-Hy_i;EVVH-T%Pyo<F%9-im+no0Qkv=vYY%(tOjjtmg<|VH!jes63cgLfYY26eA`UA`Y7V)i_B|C@YdS4pC-ue>CvDYtw1Y%h}dU&<Cni=NyBP?2q_9vQc2nARh?AQl2|1nX(eiC1^F^gXQwigggHD6H*u+td;8bLsnk(3ykymZBV#3!PYWuXGsQqxs{=vmuG8eGU%#;9c^cSJ=~s0kx4PDk0}o8Y!bDYTNl8}mdilVwHNUW#R2X;-jyd7fv!{iOPQ}cJygB+OEZ`DaR9+^~&u8g@RbcQH9lf17)f-0k9vYM6C7a6X&}k#et2o9)fv%FHWQ}u~#cGdqT&t4AG<_Ep_L7SeWWSRJ^;=r9Prd$qCAPpeUM(^G;-F4XKiqMz?ZmEEXI^U!$<ZR@%g4<8b>+=%<z`*-U7*v647-O(gmeR}O#>m$GR>>Ck^j_Q#NT?{D@TP;Xqw)90a1yS6T-g#N6QTRGmN;!Bsf6UN0EAjALf95EDTQwnMAp2{|b`RYQ^^<y{+iTU>U}r4;c6iw4@o*D${`%T{RuBhXO3jT)!c0STmc=a9YvmLq6perkW6QHjaDGl22ogS6y=dmx9Ttt`H*?nwZ}3>#s-(ZJ<?wv{>nkT6{dv{yP}lty>{>E2zak$kW3IoGGwi+8{__ke#%0a=Jth7u|#B=0Mb~r#)Y(9t`!CvT}pR<Rp-#{6N*JVqFj!T-e{&;QFH@=d9n!KFDNkDHlnZ_|)b!gzC#^P7e~I`4X}!93+pd4+czGI+)sHA^P<YtF>U%Skq06$8mLOq%4sK)dtN^<Fm=KU(K4oz6W_hq3Dm)-jP61WpW{v$jCL7ek`SQLr7x)<l4kpU}0H{&D>J!6GN5ys?c3<wT;JIP6+CIzi>_2b>ADe#17E&TMgl`Iv`(DGE>t0nAz-b=wWEwBj1e?1%lTwoeoD=Cmsv-FR8b4IDM*9Na_feUq2p>-urpqFuSvd{K5f?lUjKvDdTD0lUOU*hFMuKd7kO40$9=8L_1fo#JTy9ZZg+Il~&&Qt|)U*UHglU$^D|FPizqLjL{DzRKNW!L!=zTaj&Y*2+jW&K<0Ol>SI5FN_+w=3y3^$ph(ycilSN}|Lh3xqiSL7y&{=lrt4H9V~hlt6T&oJbN(^arT7}SO1AvwGWgGn@tw7h&<I^VV-kTaJtCk)mawu+^kD5g*nDqCz=nuEM~WX!wKo%jDnl1~C_{Y?#Jt7{qd<aS_1n?Uf7oPypYpY26+lgfk{UBS+sh8cU^z(oULdPytbE&#914FXy^_iJmb>#oXz<aY&(I%TsIz{()=oV&XqFU&SXF)WgZ>~2)`*2AKvunCm-u(GUsMcwZ_{yDVNmH#{#e8L{i<kix*tIRz5-YT@tI55U%KKd1BM0s2b{FhN=0E_MXg+fti)J(9yj#1mZF4@xE`_(&mYuwtpP+xDcqrYd`HeE>KZ;_&7a$O1pC8F@D26UuZBJjYR_iZoTfBinJGzH{tG~;F21d;$KM2>|J{3?#<#{dqmMy8ScUu{4{n8ylg{_SZ(gqXTAjS@j<C7aBq1c9T2G}R$5gE`#d5<aBYJ6&L5ybqHRt#*?9l@hCK`xTlC#iq-ZDWnZ<r!RQ(H<FvjYjO24h#!r$OH4$}2}~#v*6q*nwIkPmUeU^L!DM((1BYBb3n;F_A{>XWDvijq53N@kx=~sa&NUg=W?M;CH41xyE8`C#1#SF9D)r)vu4*fLs9Nztdb(%zZ4pPFfqvZ*yd@nLs!LGxK_c{*BHchX{8rpdut2p~jG*GIbUr&Z3BMC2FH@dnIC!Cgk%YP=s)nhKoSTm(p<{`C7!fX^@#y6i$9+hFD!#-ByhhFvY59#9JwM&f-ml@LDFZ^da(|d4mdESSp<SyM0C3mqL%o#K~8m<{J#ZOrYiweaO}o%UhCyE(v~=_<4-c#w?bTr5&92{9{woRJ_#~4SU=jR8R)6JPS`c=RbtWQ)A2?Bo6KRVPB9H0q&)_3#>fg(++Pd6MpbF*MXvQL+W?FJUWqy*pP`=`$(=cu$(X2e<JL6^sCqz4vJ`EwAD<D86Cg`f_=vKga`Emum|+lk|#xy)g6fL-I=*7SUErEq(IY?d{+dO3jP~@T^1+nhaW#I^nFaNn=IiL%A^4X&5eB>WKQV_lJEoBXahL81ULC49K+Fkr9-q0+*G)`jp`Bz{Z_yX?VE=TmX8N%vN}?lUsS9o*C)0jXaN8NwSW$WMS0sSEnNmj-5jcV{lTMOt&P2a7o}jBxB8P2g<Aeg28lUhL2i}KBv79?n=CH#lk_}jIAoB!hkAbxod7nCSMsHJ2Z~IZeW29#w@-3Mqsy5a=f_t-bEK-l%K_O!ezF|~C)x_SUsMpN^ASW2eA1O*<vIW{Kr4baa`M&scD88cXkC!I6ly<%P?vMd3FnLLb1=Nep*@_v19qaHgqlwMvao_C$Xd{}D4zpu5W}cf24?RPf@OL3Z?a!>E>=%Tyd{_N+R7$+I6S>;^NBPcJgCWe{)}V=tLKr+XLmY#fx)=gd_{VoO!qC*Qi&a(Dee<6=aM^@;$r4d2#FkhizY`+Zz5YC+*l3jDhP(}Wdbj5pn`h$690M&Z6oBOq-9X{Y3E7(v4oPqcf9^K-^pU6VmY@AI(=s)FiLu#C#I-peHzD5PRAs2&j6t%#l~~Dd?$>M<+K9HpDfA3l6f|iy8!hxiBzypWgB)@@#&y-H?|!+vGPYm1{OaSsQdyU1{tQ5e)_u!A~gWIhmjPnrgH6AKjlMY%vm(5EGFd#V|ZCFB#AS)kLg^yP(${7E08xnpc#e#V&HargV-HZP?B4Nffjm-U}6qKG_G*eWP^MUv306-fg7RQm$mjqnvfDbLG{0O7kz}n#XcxW7Nmtd#X7U8p~_1rot$#F10Q%#OQ&zrOhmn6nj}vXHOAF3@tFuZV+~GYgny`}vwdZq8TS56Qb~}tFxIEbZ)HwOy0VHHuIba7Z@as%y}I~`CQ;ZHmuY8WW8$r0RE4BXlF3Sb2;i-W@E8Y}1qmQvzu-Qi{H5O<gv~?};T9`fvP%t|%1jrzOnI(U&E*;4l4i~b$mp7caG?*n3`xC;>$Tl$x1h=2#kiCw2KO%IC}V18KLTabwDNecAcb{!<VyaqRV`mT=k*K<{QNFI9#+8kS&bk86lxBAxAOpz!wm0G()9m7ixp`-`Ac)2doT}`g|D%yti6ukefmrFU`r87Kicdw^^{bHL0LMwQQW#7F0KA+DgfszJXNhzkh6T9N}GnuGttEN7kR}fdPTFYg#+)+oBZQ%v$gpaKcvs{$8N>5?a~ZgFgRo_Z2)}UE`BU4ewA-8FLb^wjxH(*cE6b1s09o?DsZ{3(>M=XgymQzz8i1ZNg2e1fxMJpkHlqY;tRfi#-sP<;I+#o5Ns>eg9xq<?zr=6*BLXoZns$FI&;%KK%8x?_I|An*PoSg5Y&EZpnG{uKSa8r*kwX{06>DG(!M1hB8iC6g`5CCa6}(JsTgHN6yJ`>oN4wS`;9TBAUHyz?3XGnU;!^|hcZ>6Gwvj=r(FFOJ$bvIJdr!Lh9``F)%6-X1#cn5NqZ(~iUaLe8baZi9De1}9I#Le5ePb4!Vkuo=)9a!AE?y>N|bie5`ePrmz4}?Dt}Y*Oc^NMa>zg<oEj%OW=c6#3na#N*yenKjM0S~8!8J2Qw!+#4nE^)FpY>kW+k-+%qdtgr^I3n5v`MsKU-5-5VK-5uaM{cESy_ppYM!MBnXrFu)sYnAJSl@2Ib3(p2}JysT1NO)%zl?%$LOg=M^ia+d0dQHk&%9*w6?Iex`rfIRrGKJw1kr)gC65mn>Al4_=d!1iaA3A0r#Mq*oFg>Pqm;tC%#zSJ^3p5@;RZ=5%<L^ve(qdM;`#OS;7U|1`%ix6z2DLLk)0JcK9Z2NkEsccgV6ROxDOEWWYBt3NwV7TWJX3qU)l{{*7B==dWtnL(@JETPfzxzM~L;J4+Bp>~TL23w)+r=ptk%l_I!>>siYq*A*8Anb&$1aYA{$-u!{^}F+tiYC^F##9I-dk8-btuQ30moo2b2+8`R&oJ0wK|GQ0$S_VFCXr>{eDnvw6>FOguHhM<gzXqKU+cj(nX?}g*UlR_KYN(3t_yQn+$h;_3&^RAEL8#~u6zoH0OLjYd3&m3qdp<Ig6e@`RXGY40e~hJQi~D=@|;KH>Lr&~NU{5aQt{Y-4{AjKst`%c=VZL1s9Z}8rnfL8%s|Qp{>#L$<+xfE;XtPgt2V)bn~^dc<wM7PS3S$Fr7S0nVzy`-=2)oVYe|tOY7pc*l}pt*A+*XG5tT=X|5)xgA_qKJKnQ9@R&-EGM^{Bf(hP#8U@Fg(N%q35##hLt>*R~dpsURedbD0{@hzS;%KevlUy}f1`}_78q3ZjLf-Q9CXIBE0dBjc&CHw}<a-6YKdzz172m1fCEWr0Cgp4K}(u&W9K9YD$N>`TDMh~WMf)&K9u_F_K%hqggfyidNN`(af9s(JWUn(YU1<(Nca04>QZhV}>ntED1iN_6!)gk4J(nrg4(9(t|3W^7UBmn*1c*%3oqlSP8^d@xLz~}bmc5<MZ!{zVNs6&k@2}$c>v0wWUnLg9ihvOLrUWe=n;N1y9Gb4rR02G?qJN8xu=NpSy4vzjapJTuU`>y4{gh>BL$)oplfTd4ib@tRIz@YvN^*X}|2EM8E(0jR$j?i{N<!M`o5wGL3DXzQInJ^4-muI2ZXhSFl<gXKiWaN9>BFxV*+8>ybt3XJ$bYNYcB&vdw(#DbpyKgpEzmW1r7-@`55U?dPdWD8^7FPb-iU8RP40B1h7JDEI9A9%5rkMApsx;G%oa43we>2eF%ol(`h&ykgIuPNvv#j~MqXHaWEUQ}nfD(5~TRj}<F$}lCP_j3lefUzHHOUglIZQ&+rHf>%p!p~B1U0OUY(o&6%GqK#<WTvek9s;mkLZBI>|HL=b_w`-HkLLwnsE<GLA&D}86z&Ixp~Ltv4u~qc;-r;-V%Sx!0VA5-RI(e^Cd2LyDFxH(EK?dP&VLyK$fL2Eoyb$&JZ#<sJGoO1vI9?wOm;RX=%XhG_n^2l3uy5SkqpCs5q5X6gMRf5c7a%YcZ<7%Ai`95I}-an7&@cv6$LmQRgE%1!bHFz}2XUT4(n`gqFSexGyq{w&rdowT@~~(zT7C&lN3fR`x40+PSObhZH&ztAf>Vgo<En5BnSZ&hFLE+!XKlu&$xuKk6M{<UA|SkYI|qfU{T=gNC&IXHrbW$|>G#RgC@cN@+?b-xx`q`Sz>*V52ek4R$clh3&Mp#%QNt!W@;;c|lvHRSP)43(wob2Os@b))om*Ir;bF?~Mx}U^o+=zwYB~d2C^goEO}%#*bVWqcT=&`f!?BBADPEVJ*PP+MXSzbRQ?jNJ=?I?+G*wwapzR$7bUALl1Pz1~cLrY${W#IIw}{7up-6X?PQea!p*ACuzU9k9aEU8&92hNms|BB$OGme~&%`8F*Aiiop*9cU*=MxcY>bH=z!LD4<|=`COc_CG14xAz}XdaWJv!nJ!c58({-khtS|hxN$ggize6Cnmuu)7r^F6w73e*izIRdz?Dr%u7WH1h_<K)4K<kIR|eKK=B1^;LD~ncl>vaJuD#5#G9wSVJQd6=gLkB7)`ODGIf*EAYKDyq;CWDrl&{P_6!)FzX0<zU<af;mI7B4|=8oh!ll2TN6iaNNLeslK67l0vzU;LhK&~SUZCt9Ll_{M&7<I-fm9n64T)~K;cB%BGuhhb}DgavA+g@n~K5&{h+4Eq~tiA+&k*(aX7Z%W8j4QWZle3QMJ!;DEwB+MfZCPa<C^?@qdDw-TYv=bM+73b5b^gWba2?v66T-kmd-itB`xRnxQ&V9j$hHQtCvZqG)u*Tq?+S#ltM(gUZd8;N=j0^^%ZU5<5r)YYZNfWC7|b3{E+}ae;f=%7j*QSok+*maWktV1xcAT&&8S|YSVEYpX*s?<TSTBOhaazD?o2%^o|@1Zeh;2%Xt4T7Bw13qu@&+<SpD_k(pR!9<jMkZf5WOu#KnY#4(d;|CQ27H!jb1zaM0`~BMq$iE`knnroW+~zF=7Tb*3E@<iGOS>i9^;Lwy4n`m2Em?@rRz_$Ep!xUelHMgVfDB#8G|TaSsHPhr9XKTjCBNOg<`i)c{QrO#@<(CP6M1=@_1gP1MmIy0MpLWZoPSj(|ze;5!rn0)4Z*qHFK3JN65##?-``%|@_%E2XMlmmV;p^75FQmNYm&g{~UZ<7^6m<YGJHi4Q;Fo#~eP<5e#iMxa3-W2~*Va;@QLAsZT$TT2zgc}sj2qUVc6J6_!s-2H^N&`*#SDpDB>u)(Fs6d(iDbS-3ZsZJyAm2i(dAJV`QDeDw)yV1(Afk_Vz`-^6`t<J>b6l@Pbwc%}fmUER&CW;IAm+InK^-VoaxAh&DLwZ?)<x<0>5gzblgLIEtbxVC)nL;N4l^tD5)SdIYB)59o*tryigB*xpfs}OV<A&pp#JhuQaE)_vLxIEAKNov`U9ZgmoBW<F&rnDa$$XS08gz}@lZoGN#xu9cuLS-M1@-=QSA@$5i!_`qa9bK$D%rOc)N*ieLx?QJu(kU#v=Nc(U(+Z0(emzJu#FVrq+EuyBHgF{hOTN(}ZJ;x!a&?+?#`S+YsER2z!&49t_J2bkw<1^9}<z9>v5&s8TZA*4&^<nJ0ph!>&`Srz5)0m2joL88&%GbRCL>xFC$QZ9gMha=R95$1)uZb)H2EfE+KA$Z02$JF8JE9R)PUM8PHM2je$;a<%rUkpb!moNZKEKE+WuK{(UI%!L>WC6}Zjpo=JXnq<mRu_65#GCyE3>zye~ej{`a0;FVC@hCn|6SaU*@QLia@w&&{z&$q)CQ0BP!KS&?HD8nT-y6<FZtPr0o~JI*32kGW>3Ih9rmBT;-{y}C>v%zJ<}g{;C2GjFcr7cab#d4j!Wpj!T3-n<tyjmUtWtBm;i9sT3Gmc_V|KfgqBH}!`6nHL2bCI8VrX`FL%c-}24T%^`Y}dp_1{+ju_3nrp|6zM#dMoFh<B`dRQ^I=%Py5YERd(;h>>PQI1Or0i>rnHDSkZ(rl5oXL&cKOb21qO@{|V;HldQ%R$-3b!+E9W^l?I~J_uhmc+ejx`sg+W&NbWSfn%#by0||j=d1k(qr6A;v^ng>d|>4^-JYeu5$iwFJ*J1l4H!VcO2?i!&KVFGy+CJ2;WA?l0hO*i!E4(es@7r`{8`oW7a%TJ|HLDL!nr`r*ygyNur+oW$SWN$&;3M0ppl7x^P;oA`O{ryhvA_Zci);)^6CIN{<+41{eT<pcXD5^+CQ$j6?w6t9(*ypU=1Kf63K*j=4IV|9e-^iO9W?0Pg;|uBo|UISG)`4I{ME3TO#=ZPszEOfT9tOS&y*2?PJetILRaIA4(__LrJI;v?TK5$P6-Rt}_VR^q-`#f+tF8jJLJqwV7-Ig+C60kw1zkXz%tQ(^_y!y9MW-b4f_Z;48svcwFi4pgtEwlj>S;OH*m2o8H~d@wS(mejD^g$~=^;K=Sy(0#uZ$8lc@tm+UphsgSH<*DLh*P-zwgJI^4;fCSliV?hO;SDi^K_Tcw?XLhNalaI?g-iC3xQwG)ck+e}@GN#uN#tX)y4OdwdzK)++|HSe-l)tMq%8taTu5B`$YhPl;*Xiq(QpA+Nus{VE74+ht()ZD!{95{JeT<;+>Vu}$0LLLX*CUmo9@3}10!RVRL1Ddwt5rB;ynsm>R!o<(pXCr79|>_n1F$7_CH_6?am(OlOrp}D>qw-X0Q@#1P7t<p`Q~0I)c^sf$p2@kJ!bzwLW*A1`okdseAGY>U-x>4*<}nYF!WSSnq5w;1=EZ;3H*9p?P)WHD@<)*nyPQ`A`_a<KMw9nKO)e!0OJvICu8KPfyDJ=X2lY5*rkgmC)hWKWN?7ik6QIigdYK@yy068`)iO7GhOSP$drj=8t0-RmoBzLt#XvR(M@J|z558F8~)qdS4lkB>a}d#Q#&bDfiNYYZ8=}U#Gj#9+hNSWa#-*RhOg0kqm9g;riN3wZUTyF3IvZ6^TX2yD|Lc2N9tISKOi(8QbH!{a#jKe?`;`n5DuT98ltfEKf=4Ty})|s&%f9BzV)-82B!yJbZiF2B4bdD4lsL7W^9>P6oCOS&au0>f*6@qf;M~rvTUBH*n8`%Y#MvTdp>~6W)??3th(yMAMS?lS@jF2kBE4B#8Em(E#MHcXzYPcI#|KOFC!$QG*#=6Z>fo)?rU4+g$bL-l6jYJ_&UM9ta>4<ed-)LAg?Nm);df|VE_5ROtwO%|HATLXd`J3p0$D8@c?8nY_$7)U>f)p+(d~Y1gXL*-UL|I+X&#SLYj^TBpH~@wHz%r$=G38iz@;R6lFM~|4?v=>B4&1v}){?0gCu%DM6aTzE2zmX}l)^`nRmKrKL*DYzZCqOgm!>2_2vfMim6i-@TS!PvFQN3ASnQQ!78?an9zR93w}`fd*Y6u?2D_P&r62N&;CWblhegLE78wiM_~e>Jt=1$H(Fr2vCXEC+vTq3)sl^1u2Ud;1;KaQuDxEc<-67G#Zg%ciDmjW=D5_GOE!iEr-&B)lNWyjR&QKD{d&9JmzbMU7iy+5{%Do!!74B;q&ZvOT|V<iX0W*!YrPE8t&2s2O&#+I6w#seNvuv>zTVLobdEW6(?~ekN&EE53i5~fcwW%J0xxX=ifz0G5XZf<>&os8A0OT2Y8EYVWl5THNn13XAD=voU0a|ck+#e<)g%0C3}oVyde1Rv!z6zP0hBoVkcWk#9RX}>?B(?>D%MAZ;-8>XuRQAL5$BwZ-_-j**)bcg1hwpqM-30wbq9WkuA2i7LvmRn;o~sUkl7PZ{4NcinhZhro$Ic6kH(8yrVrs#1O#(-kT!vd*NKAhgt{6c$NbJ7&I`u20~h*w%=bq&joO$-qSA%-CWqNq0=eyHb-t(Hn&=2|9*}6Mg-RZ#55grDPL&izW~8`Hqu?=!=v*fP?zKB;7XXxN&!lCxE4LYRB;<98j&3U1m-^xLG2XB2$km`Mtgdv8j$=bkO8M;VG2Nipa5b*#;(Zj?wyfu$p1-;BtZ}ahe;?GI{}0NVF9ySUXpUGP4NS;tXT%QbW4~P|G0hHmeH~%OiR-545ha1^y_$LKFGFl-D9ntA^p&ATv{<9n9~=kU{w)zZ~NJ^HpX}UJM}xgrJQ|hzh~>SE%pCtGv;Jzy(zVHa&Vj6c4JZgFR}g3d|#}>Y38l9jo*r%>6mU2cevbtKZm|mt~Kl6+Vf^|nFiC}WGb5|TI;&?IW5L8l2~D$-}$6b?5GxyMTj~7(#QTj>#Ug0uD4=pRcr0-2Kn_A>hnJ>p{SV<DKWhBr<X$I_a@y*HSsmyBhuzFuRHZjiHWmkNxkCw8wf?rcPnPBd%csh0=svR?%!=I%^X(T_e<T<+IIe=EU8b!1_2vO3OkU))4uu3d@vxbSRpf;&d!{+teTiRl2T1>R7{&hihX|6I=$&T=d-?BKfj3@7aRegboX@ZaTHTJltS-5EkXRmjD`&#V#jo=a32tmK$IX{lT<>my%LUyX&aqNU6-~J*d<ZR0l1m^#l#I3@5K!h4=Rrvxx6OtTfJzUm88x^6Op`ANJt2TO{KDtw2x&wX(K8=TIsy4gn*<iP<bK^8k`t#dEG%u`&zV>cZy1(4Yn?4kne$k10N)lNi|w^nuZdwbR}O&1`OPWN+D2S!ks#*k-RR15-F&F5{*Q&qyoWOFfMJXx_#T|6S-J%EA0N1!R$_5f=Vfvj1=%Z+Kb1{T<TUTlh)FaG?hrmNre(^pJ=MEcpwsI>b#VK5YT;*kp&;n14LmPy-ev@axGnj&{tBuXrvWV$tC55N}5O76lf>aNsAz5HgzN~MWp&x+K5ZArMMM)y%bsNNHcAujzz_#B9uTcT?JDY`gloU{+E+g+Ng3Xp*iPso6AekMoMKkKn!+`9za8Sc))n_fgT<glo&NZIKzTD!JJX!rY_v4%ZDH!4KCe8M+|*DC@5nO$mQp$=O^efy;#Re){aJmffW@vhsu<tM%4(-Ih{ID##YSz7EEOknzrkNVIY`^bML3~l*N&ZrMnRT6bsfSzqFHMe-lqyR!S+15?^>pj7^9mPCT#xBw=~zR1o+9#&}2BpvZI}@o5tTNa+;|p!O{mxz5r!_Ldf`$#kuqh7ltZ1564aMu|0%6D{ZJa0CdD(nTAKgLNYNP~9Rhnxq`XGcaQ;Mf1{f4lKorBylr!LoJFzBxpf`kq-kF2`B+AC`m_tLX1h^K*WJar_&h{1|OOGCKFw&&VwR#{rTE_CywvitWK*_*0DPIuFWcCl+yY7@?5ljtkvg~H@kd_C-ge$OZhSO%(L%{+=nse`kc!_mNd`oA1%$<#(1$?4waYYfxLg;;_NbWWW4nncsZ@MVq4M9Yu!iKc3e2J{vT!8$R*2MIL)%$hI(^_W(OT3WyCbQu2j|#mBpYke_7jQ)htOV(-e_-nrmZa7wWa~vWsmxWTv^iQ{B2qQ{T(likGN6i<}iz7^zEE?9Q7YC8nP7^h+hp)k=)>yUn@QOdnJ1x!u1`i*e4@<y-fUm9|pqd3g)C$D}?zbW%LMeyF4#)mA${sE6h+Q+w-s>y(ap%@KLMxlpiFhNareV!WtjBoqu|@ldX4(QEC!e?8-On9PdVAY%ZBnti4-SBf#e7?*e+kU-iNPkb${_R8o<v;F%M%WJW}?z3lpYu}P?{cp9HoS#{Z@uUrVfM>AJSRDhyrDDu<`PZN3Z#o|<SzX)n#J)=0a>`3#VqCtjI7YFoN<Yx{GfvgAo1^6b1TldSMB;hyfe>JcMp_ZSlqruz6(S2Mkm#Tv<I775S}7D1tiGW(<B(YsEA}W!Wk@~&jw`4{*LXst0RRD`PyiSpl#1lRa4;H8lO#;@1EfMq(+f{V)KDc2G%%%{VusMbzyJUs000Q>>!ix*6bmHp%^u!f=PCsZt5cbfouYygU@VyyAMvmB1+bG<`>9>Gc@=CKG9Zjk>59Y<_&T}t;tq7#=5@AwYWo4VgBJQ3yvIOG>Xtl_5JA$CC+iUkj<3~UfSDVyPR0GY2wre03Y?FyFh27oDhP1PXJDAhO?vVy)^AQK>J!O~PGP`(kN9|>^uhR@gA{x)Ny7GH<8~-e^BRxT;j>501V{1B2pM^kONcer0yHinqY^4YDumJ_hmHW1o^qm8z3Lp6=5g5M4ocsEqQ$xfEH?kGRy4&Qtj|F?zqku*Uo@}Ri2h0JrJbbQm^#eUtRn;}lg}E6Of>b+QI6Yo<Qa1{wg!@~pCkMbCWHLdluJbp$MwKcxl3Nr=u1&1;8RV2I+e_%Jk=DRf0%mwCk#F5p+gW~#|WBNk{SIIlmH7-ImEY%9rADT|Cm8ebVMi&0K#o68OH@TJ>J9&Y5i7Z0++vPGp5z`0^0Y+Wm1!y=w!pK2N(apcj+cmcME7RnwcYeCMA3Sfx11c(CST9{CDX`!x)ais&v#x!3A_yLDpBEwW!IUJ^F-u>mQZvBn-)XUq28AV<aLHyscxU?KgOVP3+P?!8yf?%!bn&_J`wr9BfPg>!_N%_-H^MxZ#B>PC$p%0&-~nCang+s3B(a<M2F@NtJ3bgxDgAfEC<&rR|%>f+K`qK8;1j&)_l7kq~vq;}oR|R#n$bQRAyjFGuvmOXA@KSQ-5HxFB0lj-T0xmazY;iZ|%l3=FV9DRNWYeYBB(ox-DV!Q2Zz6LO!m{Ar7)$vnl}zbPDoUH*u*B*RkWK*Tuq6wz9%Q!9n>U%k5?%CKi7DHyQ;z{J()0OWlz$Zp&3RZl~f`XkK5QR-<`eUN!2(4dIvEU$mbEN&y!()xdBT}dZqP;j}Tf_NuRi?QBY7`>4Ng>?c@fT5I`#tb4<5~|PP@$k_lS`V}(Nsog$MA;;qQZ-cZGud;jD46ixfxUHmUlkUr>=+B}I;k~-j}S}^3ME(vXye0BCSY3%;XLSo_{E(Lc3X-%OAnTufF;GFFc$>BCykBJ)8$c5Tw-<38<kdgpJ@%A`YzcEUez(MB&)iVC8UCqMVh&xr--8BZDkfgX}OYU;ju5)B3p1(B*>eY*z|7OZBa3YvY^z06Io1h|2D>sGwRb7r2@FU%DnPoXnguAEzffUn)q)svh8S&nDf{`JNB_0WnZ__-VF_a%|h;$VXiac&z4Ru*EpzKz~7U+RO9f{)DHC9-Q!?ug4dI0DO&|8{UVr)*T$-mC1;#^Ad6_7V*rNCJB`oj-udPgNZCzZRN6N0?PQ5XSyp`fV_qKJXx{X6npjaIfKY}@ZosX{mZo~)tQVnIlD5%kGIZ?{e=22ONXEH*6I$5>9&rS5-)rEwywR@%+j+NyfnoC~CNy%XNOvx`!L22$5L1D29T4Uw#4e)Pi)wO6A)!cXE|;JubcA$a04+JSCn#wnN?W5c(uT(#*33ceR7<E%@F844FV3x0)1@q|8!4|MSIahLfXMnIUv^6(FqMHF7?^P6m&PQ{dIDJcmbP-nc9YB`;wJItRTgDu@|;~}3+Br4Wv|==bv#Q|>i8qxgvM~O;8E7h#W46g`zFD$R{gvg98y_{n$YqtYpd(JxCkODtLiTitUhXL^VRB+@A1Jv$}Ck*NjC>{xx&%=CXq&Og$W7)m5aLQyQ2KFO0osjlG|97q?}tvBVH*nSN59;!$tm_V>lEFj?5Aem4XHyISH>#U+5Gtyl7!+GyEndK9XWc&^EJ|Bfp4rd>bSe*uxU_JURx30#2=dT835`b$!uPflHR0C1(6%fV3Y~fLo)Upr0y;=tn4O@@)A<SY5@|8+!#!;wOGMri5z<=907>y0UZ~51%1B((9mdP#)fAKs6uqPIm&+VgMu}ObSu*&0`#E+tWb7q98aPkWboP!xti=j~eT*?}O1FCbhM`Jv=oR4cN|5`JGi!h+5q7fc;jRwdSS!5dFv;AVoSr!MWOygivop;G4{NE{Nfc#U*s?D{rk5F~ie%1ZY&HD~AC*^n?7Q-ulusscndM_}L+x={;?<IbJB7l_n(?h-s-<S4Ah~*HD8KI5P#MI|>eogAgy86xly`np!fp1G|e>Q2{ae_ZDUe46p~c87#JNHM|$_?FhZV^~1m4cn?GBcZsWlu75F;A<!C%2RtTElUok!XyfH?Sn}d&r$rljYeDSB69m21ttW{VSEPb(Z|oSTB^82;GMORVw(JAAH2@1`EvjESN|A7Y?2I1^D66@u7&dbC<CO9l{Mn`zY$0PhOPQ~hD1gPgnvT?gz>Tc;;Fv_6%#CpMl7K$#2Z8;4!m?k*9oM%}(v_Y3v|HdJ<D7UZSkY-<yXH-rADG?p`ha#OK%qf!Vp$#iuzfPs-6{YI4%!SDwDIa{A~2<(oJ-FcVX2h)N4Ye-gR|u79Gw(8t;V>2yF<F6)s;u1*;t@N^S~(ud-4j|DooRdNW)w9&CNnxbtS}*D=M6xzUCQu)nuv;2x&Cd{H2nUg`(u;d_jmd4?LAQb0XTNb&t3(N!k52DJn7KbMZ(;d6eOvMu=5W8X(j!ii2-b7={9Jd`!OYEa%K$5;TdXC~bs4wc)Sf6gYAo5Wo`x#6)%AUP|9tYc)0a%y1m+NvNL0rm4Z%NEcKgg(<)6fZA%p25qy6W{|o22=pLr3?iOlYM7S~8PFj$IdMDStMoJNZ@Le2sZHQ?S}m3XefVU5(AtSp4owiE9}evn60wGTJrUU>hwP=I7bi--)5^fi9-hW`YlS&W0!BKs1;8y9l&H<K_yoYO5;Hy=YDmYI2jX+xx9^Z#B)lfK0Rpp$Q)VLM+qtjSs&**+1qco@wRDMZs^aG&ht88Gg;#Jq@Y*5tl)w@TrrBf1fsAKUyUwSTx`zzKkz3Vx6bpC2J9-y|qM;eMLN#pg-$qSy?O*DIUIU=aQ>(-Rpdj$}$v~X<=E+uaxMcVX5~?+u@lE$V`t)?oGaKj=)4KWuL3{Ib|Bgp#50j@pU*-c&)hTcg?v;Y&FDyn1Rs%YOESPpI^>V`Fe{_mscCbpLu0*>z*6LM&kbJ&$do7hSjFe=LyivMM+Bv}ly4FVHDmw|vZT<jWDarJnyc;cIe6o4HZdrV&@D&q-#=hqUi(at%?V?tsc&l_bb<Y#Sdv}BMHwGqwIV|Wy$+^V*-wK<L_TXxAdyuzN6Fr6@tya%)UJ@p50ez^&t?zXPG})ig)b^tommefACvvbQZ6bG>OHzNM*S?UJ5Z)M<WMo`=qJdT*o!`@q2tev!+YP6`grb8z9ss8%3QvF|z_y(Bf_6&RNDqv>HS4@b&fN<+!rd722bmX6^{ZSUtvX=eJLc&+MaxQa(h*NI6C+{i>g3IJD(e^@>2{i8Gtn4mN=D(dVF5oCublXl6~Khpz%AlQ1xT64?<t+PNu~sGE4O55lJmS@oWZxaNplpS#?V!gNCib5f@7po9B~62E|+b(3e+_#xS0-|5g3x%L>a<2TkQYXtSDx64bBx~T`i9*K*+CFU~}i3qWX%UCZ7RJoRgst9=$Klif{K!sN+HJD<b`Y6Axo`KB*5)Wc`@m@PX8woF{Lb8tT3pViS$sJSZMRmb`>&b7<4djK9L)R&-FV5Gc9H3s~16K*&Ig2_><Ke|zwQ@eB0|0cv|Y>O!;_YLlrbHE+JYQ}UW3i0rX|wS7r4IY?&6L5SSSqa=--+oKpHGFsqE;Ja>+GfUo5oht+FsuIc&C5PaS<3Q_ec;r>}iCHsmz6-@VRJuqW()B+!tn*g|2@e}HOzfaIvNH<iqq%2S(3SL+y_T3JA0eDiLSvx~h)RN;5oyqf)8N^oIz3Dvj151dIa0l>XdyOQ>KAMt+#aO(C#-B2rmfStvJBARGG3N$<?@vVnK-@e9~@E>n1xMx<3tl6RTvw_OM(y%SL8-}a+JjC)y=AMpx<a7Uj7pG?E-9z#hqTEXg8-+kuXLJq2;^Ve>A#|Y<;}*e5C<`xF!3vB2FMBkV_y~frDdXadf%egxp_X4q&?}zD$WdAhEZ+^*&QQast{8h;9<nl2l1IP^>z>Mi8?oVv(D1KnR}J3ij8-DN)Wo8h9ar2(yHPgCUB*>rhX_gHY??^YcNgHLIZ_#%bu@CsE8$2JkZy(uRWYn6ym#TTMeolVa^rI}n9bP*YC>KoVawHOUX)l%1wiz2V)!4<yLXA>4OO4G~^Nw;0EWLa$m-$5~<lE$@@C?Lcmpg4HDLxe_PxrZkY?Cx!3#Zs*Bo0*xF*U>LEjKjDDZ!3ko@Uc%a?CgyjBF6s_mc;q0(1&5v08Wmst@L2cndIQyg#p@L$>qPKB&n0rJf3OJ(+XMq2HDl=UA=hMdlBn$}HF)68=V$U<+)CFiitT#b5GrtF4T?=uX2n(8bcQ`t*?b{ofFcK({kX=2|5ZWAs38N60stwa!_fgH2XCw=kFnq^hqY1I5KuAhf%&0Tx<fgw;6CSc>WiU&F$j0zS$uBHmJ-Jb*bXEC$_Qs{k{1<{Qgv>Gm?GA!gya6q!*GJW_)VP&O&pIH_rV?&e4ceMAq*3k--v0%DUCE+j*k!DrG@U1zD^n9RZ^@AVbF3o4L`|{5zp_aU$Q3Br(rwEekD?s)<75?SCF9qsW)2Zmzy6%{4g_D?c!jXwUE>P(QNzQRpu2og$xRrL2{7cfGBF^YOO`dkDj%kU8@407R3ZfVhMZ4QWYgqtmxgDN_Uev^j23t^IEIO$J}xr;Wi}Vq1iGc3ge5qu^^vJR^bZpfU+!=l5d4UU7oEvwcjzxl3AsNsOO}U6%q%K6s&?oo8+Gro0nkxg!fcft9be7W^R8z4IMeAQCW%?=b@J>UMJK48-hM)Cm1~;&RyRm7C4p*$jjU9*f;WLFqktAF2-q2mu*fD6W6rKd*)u5{Qa730{&-Rn46ZmWHd94I(AN>-<_Y;V&kh;`^zbH<l`(_3I&e>`}smNNBdeC+XBLyXl`^5Yz7j(UDDdOJ@7NgvJk?GW!XlK3HMF*INcrPja}Cmyh-_s*b2!=mC8^HSg7kofjdflIP7+y@gIk{VH9`WKmI1uUkC5qYjM{iC?bf)Na>>$XY_gt1RnzS=M-c#p3q@tzztYQ&E?mbNj`Iza|KFNRUY1{sk;PxJO=q53+V_R{DaOoeUQsnf~N>$oEIcOXU<L(;6xt198+;v1K?LiC6}y^g|b;-LqOUPW|Rx^N#Q(;{qcor*|q*Pg*n>9cMSix>#2+nU!}WmT8ruz8gBvgvm$~G8*hhnQrIPeVxB)G*D<%N3S_o<CnGsVJR&nwpJp-W0#LuU-eLo3;j1mzKI}pq62)80tbq0NKBZ1gMM5Y>HY_+5l;8LmGKLU`>4Z;#1ydJ=D&?2Tj{`^QXr%T?GZ(Yn6dZZyt)J`r9t=A7N-7CN;Ql~<nZ3j|1acJ|56l7PT-fAKh_wHd(29#%&9?Ez;2I&BEoJpY8J4m8(AnBdY!WwD9kKxikHzii7p{8gzz^p02}0FeJRJ6Do}Mnqa9aavG+VG1{O-><gDJxZ6$gfZ$z<}ze??i&945ao>E^s-C<|N+Tp~qDTK6<TGA(&w)q1pNnY)C;QgjM(jKC3t?!^e&02R5|n_-7GiPa+gdtX5beI}57pY`X*{|5Z_ZiM6Z97977Xd$S73u6H^F<{Q#s3I)MO2&xCk{yPTMY&8BM*3a5$Fb27*@k#${ZXOy`V($>b}kxKJ76h~tdeP>_~nu}-1{?Fn5xe_=A$yOoS@ii8+%W#S-3(ACPvXm(2Xqym>W+a!kLYhU{wH3JmNaH3mV|6m7+xM$BaP5_}0~dB7)sE&G)&sXoY2qX-P~iB@`(JoGI$g)Pek^*9ep+1A%*MEqn^zQ-*l3Q9H8$@ORB9?IvS1xk~RMn%CB_rRaED``E-Fa8iEm3kC=<$H=PvR<4P8hYgCkK83A$4FUqNEl4BeWo+H5sq<S&;zxxI5l{cK)!>Go_35Nc7l)5cfSy{O3KUmps}8TwL|j2sAy{?-K13_fM<C<`LpJXu8jb1-KdsMoQp`iLtrk5{W<oF~MyDayk!or{xHPOMhy+$V&od-jz#=O|=Q7Qxq_%>rqg|@vk?);*rCXoV+SEx}o=<JVxPJ9XcM}d84m`-!JMn~^RIxd$un@{DxU9ny8~W2%%$DHWp=c*gd|@AGg5Lf%*@EUSdnIW6l38!CW)I+f%ico<_C~r@lbFUrWCkDUfSX;!Y;MoLg6VJ1KsZt%{?J6gqu}o62(pb`S)hCg101X%3;s8vu@W0tGAlz4pK0`6NANGThln|2k;4@Qt9HPJlu^$HdQoP_SBpBKA&E)Iz*t1OTuU!>Q3O&+<yZ`g9EF6Kq(b+mbjM^-YqTF^E?##D2se#>X8k^w7>0s`O<*d!GrHSIK^SiV-4oKbayHvY_7~N94sM_Pnfym_H3$G~Y}*6lVpNp;)$pEfosDu?cbpd;LmoGlQwCR&Pq8}apq;c_;$O6zOlH1YkGm&J)PU&nfh>@FnT%(l=b-n*;SZZ3QUGf&Izcu`=D7^Lj*PnVtUE9swY?%tJX&K`mJA7jS{I1YG+-TZ;+n>Arl_WkjK#7OiiE*cN%F;vZ=51%ug>Diqrx_7&hB^EiE)V!1JPMlUo-;IXlsayxA~KSb;V$qF{}C!l5i*9o;(+TwGRTXG*332hjv_uHw?NG+)G(Fo`Sd{_@Y2GVH}*Z4!IFmwkf+6l}P1zpN|kb%*xAl0HLB9j9C$vfjXR<O|d`ZPNv!WD(Ruwks~ACK_zJCw8C3WVcrxtntU+HKBseqA_I=oO+iaa>aZF7A85+@N45@CYN_SJ*|I`aG&x?2JcuUG$)V@b>@hyO5r_Ap_AnA#g)k#tJJ&-a`|LO>ec7|Fl+0NM+h0$9m>DAYn^Tm6<IiW4(^=v;fv{D%z6GF90zi->fJ{@84^aNd_bovoZ>%&z%!Bryj8feV3CPkc07&%e;@c-CFjbu!#I2gkaJAMhw04P&NhIr~Da}|24~pfrlqBJNcW%_f`$b$N(;q#qc9g1o8tm6(FHI|yqn2Zj!E_M!#>j%`UZ5-JGpJq)(sDwoIAZr{0i3KgLV+<D61q=gyXIB*6O+yAZVgqNb+2nWP%z!mhByr(vOhPhTjH{M;Dmc3QFp6Bu(gVsr08cG$!O0=b>md#PUptrtuJ~P1~%LV!PiIZ9-L%nXqg>#^i!`PMm~^!O)^}jb(ScB)w#wZTGxfQrRP6jO0hc^{KokqJYJL5_V))(D>S)%&o9>6TD6NR+moKtWr;%22Q9ej5|(o+G4nek98=7rLnt7g>OqC`QA)(PahR6@7J+kEDi;s+N_)W4lH}p8oG1BN5wZLCA`3*qVgxVgsHu3FMi}`AG~-o!`#6Y}A$941{@m#run$O4EEP<s3$$O3NHG+NP5%e{&iV`MYMa%@Zq@!?aroX_0V0GpB}3LsLhTO4H{P6bg1U89xo;qfzKHzqbefcM`CiVe;+Rre0~UKEK_Mf-05mb1%IaX3A^K@#0l0hX3M>TSNWI&GIrRRBLa7>9a~_*?{P~KAB&>5&3C{+Dwm_KdpV}KP7Ml6nWirK~0);ij4D2(4_NJT?z^MvBB5u;lgrZi!{o-k-0C$Pgs)v0t>@mi0bf^V4O;0AGvU*DhdtfRuHY=`#a)9!l4FKcv>%<T}y`b19Ke+U*4n`C(6nhGpSOvddqL)EEp#`4!HFx*RwuA<@E>NpiNW_m_*GDCYVDmPjn&%_A)nm1!yWO!4Nb*TI^heye%cDmUhx%y&wF|b!u;F?8O4fvcBY+~z^r_XX^jX&oVC6rD_k3_}GPU!Sct%?ba-*0IO=<@w)j6h;C-iQdtI<tHN8?uT2LcNH0xCfTFNgt)-lBB56Zem+;%|l}Iu}o`>G-Mg%r1)7nFJ-ZGm;{_hTZLyle(TR$N$`>I_a9a;A&$lP(`%u&8~XO2Fd#>_ANophNf^Y4$vhbgBZUJN%CpbCI)$F9PvxMq~%H*>|TWZ7GaMhfSW@Bpy7<8mfr7nh7(FnaH#TKT6>qFk)?blRI~<z>I-)=g#=AvIQOg)oI?O`1K@{sqz8cJoF+IW|6%pN&i4OK4+c<)(mgnlHibf(*JDNTXxfS1k-vx$F~n&dlD)F4xOA5g!u@m1us$n}AaU=64xd`%A7xUR=qUMfvB|K%odd5$RFpy(&V~};VAyX~AR#6%!GQgbo}w;%+7u{E<Dkn~T0)9b4dkE1k6ZKh72;gOb{uF15h^l-mjEKQoZTpYBZ$5n6Br~mv*E%?rgsp(qVuW#+PJIXJhxeK;Cos(%ZZeocFs5ZM=0pRhpHDA@{lGD5%%X6NvXkv!BomYD!oxYcn6q$I0$yPMZN2aB=rV&q5TUX14@Vuxl_LM15tFmN>w3Q6E+m5yA`ZkL(hjC{dv}ZCDo)W?Hp=7D&IdV`mnA9bJM(2M-Fl*W>&HITl{o#;PbcVn1ub5Sg0a>oFJpxw!V=>h{8APmwT7~4wc<Nb1o0QzrX1uJ@5{;wwvl<9uX~<%<d?$cj=D5g-UF24(Gw+mzQBFAh?>)6yZ22!-?J<=V4z+T4zO>jLTFegA3RSa>rza_Py&$XT;g77o>G<!e7Y^XDKa=awQ{2;0q5r#USq)2tN@VEvO{<7ub}ryle{Du$39yiu9`uKo;ko5j_Qp{l+~RHF0ab%pL!l@+<Q}2fCEFOX789yYY-QCv7xth-b>R6er<(D8+$z3`Vd_h~6av2FhsEmn{P+HJ}jRyMxGgc-5$5V3=BC65E;nR4Evv!AU!Ix3iv%wr}!U=FK^MPV>Dm;Pd!(>og0|!r-)hd{Y|XSXm<BKsJOh$Lc@hKG=eTc0??|y0oJIEDf)=pqQfoLIrD<ELyK4xM{#)X@dI9JC6B|O*&x^!X^?7R5ss#Ld_oN_KJ#ygYt)&sL@6)qPhTUfNfm|5X;EJT&`g=E~9=cC~w%VS8)zsnQn(Pr5Ml6krD_m$5gj>wu)a#1(3{4s}Yq3*DY21go(?_M7tx@Jc$JNF}HVtU>mv9ncxGQ+s~Nonx@jlb?_=9n_zmVkJSJkq*pB?noqlxc_k$V-Qn#=8y>E3&zuKyz$uopXD3Rv)?Nl{z^)o=n|I1tbA629)@GhHIEVDCH7rO=XvB=8WhkQ9spGdnNO^RoFkd(eBSv<ANH$OGBh4n!^wl~n1(x|$Tbr_uv{5jXVuN=@f$3jyEl3=zO#x5!ZJS`Z;u3xrWRFnZ$Jh0o2NGiTXTQxCmnc+ICkQbYq|_0}K4otCWrz1e@MtaGdi7TZ2Tgjf599Dx*oXK01A2*H!_RvbWTiEp=Hp2A=-ellEFd9lP-9^AY$0rYE3{zFeeSgx_lep2nj*rM8n_`mk2&l&q)0ys`i8S^OK+aBy5m9)CBuz3tP(Y%?~`y!RMg_JTAi$EV_3|OgK32gl0$u^71w1U!>*PA+*CxV+Rr1u`y)u{F57WvYZs(O!m&jJKed&h1fo#$8Jk?W!t=n&)NBA=6@CXu9GlU+vsNQsrac}OPs|&eqS}K#`5&}~$N11Fa!2>x>_90B+;k%HAhRP9(R<sVgr36R$I}~yWu{2Xlx;@*0O`y*u0ul<Yl7%V(s|}eQ{avK>GyfbV{9Cm{p^+alA{Drz`0>c;jT>^cn{HRXe>snV1&KG@zvtAD=eBA<zfE#wQCE2H+$eBWMX+4Zcsuo)wZ1k_4oRPX*B8w0qg<ps$AXyK#$UHon*u(6?P({!$>ueY0ng})80?mL>QkF_8mFLYusBR*7mYOW;Q@rzP3xAgUi%N%ikVjk_s7dV67N0U9mP-Kn!!IsN<G`Fi8)t5@W}kT{}3v;fc<~8ELxkN|ZtbgcIU>zgnR-%4mCg-$JOP_xJRaj(465F=N|V7SCq81^dXFYelBITD@eG?>uDksVXO^F!2-7q}305mDmeeUW&ftOEKG+A_m=eO<RXNzo9lG;m<$;D$V-iBnTGFB?~p7UoaunDNLWBLici+3(FNrRbo}g>P-;BocJH=Dxt8a+LPZL<N{KMFYp|Q;;!rotS4OPsY6&+r-G02IwTk{r2Uos`&Pqz`@m^gG}gE$(m;bs3`dcMr`G=AXv&Yr=mJjcRHr<)%#`*{P=Tyt2K7KVx^#5;Ih4!xRc}iGSpHB5tXb+c=c{&3EOgVzswzQ@XC6f;0>2C_xqxnXP?j7!6}T&~r!9bimYwnWcElyLVb04G%MH$2ekG7YTS*${7tA-7UwAmpZyByR!$V!DSpB8w6w=-Yw5kg|vFt8co-D#^dte)oZI%E-h%NMwy|Ct?pj;O?rl&YniB?njx{>J?2uGKuKIXh@Wh4ydg{VDe;|C$rZf|y(1Q&O_=iCl{3{`$)!ek~MK;Ui*@;yjT%jejI_r2g6sIioPno^5pXpVx2#Uqj3l9pFxpU5jj*qc>bgg|DP0;#rep1&6#MKf1<73mRMm+CL9HuYk47d;EAPL6d5Re)AqAn{3YnE@kz@Ls<6yKK4twJCs&YOXp`|9=QuDV-n~6zmgKzgKmKkW72tVOyy`dH?4H5eOXOC=NbVof;<Yq1{toRCk<%spy~nw|or!(|ZzWhhnfMrd1<lFhG^W(lF%|(^b%7_*K$KidKz?)w9`(4{uwDb?)qs2(j6sD|$Ec05(p2{_m60Va`M;lh&aBvx*%#l%+9bCkTldF2g<`atZRJsc6d<%s2Z$i|Qh_grzkfrAYA<IajZ3P5*P$L;w=Z*V~Eomn~Efi3Z&rEPdYtO*lMl0o=sl5Qw@gxX%_bHVlV|OH<7CaMmcv%IcF>iIK_J-yBN}gfk}zI7Sq-Rl?}ynIc5cqD54t!HL8F(aOIV`n0!8s@|O{1GCWwLK}rGg{;djbw@31$PkMBy%DU-RB2H7gpH1C2v^7KB_)A?6K54$&DgSO1+n~<IM6B>e$<9ETVIB)!0_kYIlLk~<`gLm7FIr_D#)Atix`$tfU-II5Nc#XLI#^M{3;w{j*scGNN$szqY-VMSjRI=x<+azHztA^t*Ho@jANdbZG@iptXl6$qESL(E!$vC4jq=Ok^u@Jh|;~K)KNNj+XsXmSEAUo5utX^=^#i@gE#q_fFU-9MYU`Wy=e^)|0CurnFq)Zc3`qQ5%c=T?G8eLR0tQs+wO$q_X1~1*gSLKmWv!%UCA|+fTFbl-faxnM;zt4dTk3CsFnp~t`fJKTW=mzC8IPDR?JWsggT_U`d>Qxrsg;JlDVB{_27Sc$--WirXqHKITtAg2dHOx_WFMC0cGPM<(;-lL_+ItIW!F*<|?Q5uH9}~2zPoC)FE#J1NJKgPbcpH57vT!0q1EgKTFP9G{4WyHG@8duV%|+&diT4z`dfRUg9V|$fyWmEb}oE0x8od9k3MsTGnqdykudEIuOMRu>EodT`-}nCfI)@{hts6q$Yr)f~VvpD?uNuVfWev*Xce&1Bla8P&jm^8^@N{w@%tb=C8SFWB887Kgc6GIrHnnWz7-1#lM&INRA$9B&O7sXRfA=iHif*h~NS4OEy3v@H>hlTx05wvQY{dUf5|}V(PR<=FZxEPo^a$WMx0QgC_Fz_0xF4zY`V-D|Rsu3S|Tbdgw~JP1j*o;_$G+Ssu0u4a`@Za*$BYOus_E3$w*~0k}o1Dg?Ui5G+jaa-0s#KsS+1WD}C~<suh>5!Pj8l^IE0Ml$;dd&Nde;G3#q`Gy^B#y-q3g(Zk*IPh=4NP<zyEv1wxC6PProku|S8y1K6Oilxs0+a&V0+`<`<c>aGX|iYzGy)pZr6}f>mYcEE{n3}<DRW6&j2+urq`8sN7IL9boT!G~DOgZYfMU;%Q-)ECVaxcyCToyL)1cC|FVj3<*6h0CirrnN$Lr3AWa6{2ct(JzZ&?R`_=td#GjTZX@6)ugC5<z><e1ri$=wt5>!DKED5F<KnW_r<!{09GW*qxnaaS}-XO?{LR%par7WwGAyDd}ZEq7^d<D%BCb#<ikE$Ua*A0MWL{i^h3SlF?a756ZY`iGS5|Jn6?H^uZU;+dR6DC|P+O~JIi+nu0%#ID9Brq$i_i7m%$z(u+AIo5r#2FbE%gz*M@jNfQPpJEte!3e=NEiAqAU>%)MX^n1++uuW(x%_G+NK(!scZCzEG#~vp>5~<<KYx{5QtM17%~JT*r8{ecG0Un$IJ2xLjq;5qZU&90S^sBsPBu*lziug}QAuB!QsSt83aYn_e>P>1mchA^(>#SxD%UAi>C9DBc)rTixBFg~(b0C6^`xK@bI-Yb%pBm9gsNr_moZUy^0>F#BV-%#XjJN{x~$#l_IzfS5nb3Fk@lM3O0h#VbFZEjJC@9jvCYKOUbVz^wPiUi^h>cb$fUlpV1zVU>_lyA=%cxq^Yn~wa#yR!j9gy~V_o+F3p0~uqE5(aDF0r~g{+CSxDp){jWgXx*v0P3&8#%cXipk>W_Ys#Bj!*>?!uWlXGSn?r9+^;Zl*_lF*I}5r8R3<eesP(RVDJ?=wAAncQfxAjYf|_&sh%3$cu5X<FvHzD%9?pUlqF@&20`Nq9cBCRfIgvr6zSHt-B^`Dsj1+o~}d&1d<$Vjn$s^cpBs^3`A-Wvv4X6EA?cdW1z_+s?_y+1s@QdFqI#AiPYY=Yl;h>;Zx933~jeYqTplG{eWQ2WDJFv0^OI>Qc2}I36vx)A*w`49Y8kYyYy8WY4+l0&PcQF@cHrizd2`?J&t@mY2>cf?d-gKx5HGrr19M!Wl&d|5mHtOPzz9+j&-^w%QDaYr6@*voq*i7(mC5ss-adR(teq&{+ac*PT%L0MatG$YGs8FtDW*~Tdxv2$HC0!M-z@DYD}xKGuji4#e|8EW^+vvb-E+)yW%>%L~uqad3r4&!j>&U#B;O1J|`%Kf0WUdC>Eb3Uy8_u9sY^E{GM+yLh7?G<0{>$_s`fg6P=8BA0<^!d^7X?#oEUma^phuCWdcSlnWN>)EMSc74+5`)Xn$0iJ~xfZ8})}$+Dfh0^R12ypT>Y;;7FijI$S6k3WUrXn6a*2JtpgBFz?old{?~o1`jx*3y$8jHIp9xf#C9i^g%EaTm#TFEiQMQ;c*qB}(4aF*`e}8LjTVjV#GFb)TX6@9#$g3osDk01}!J860ndBtV!ALuA9iXi>x7*n9h#!K%$YnW!v-F?IQJnOVxj9{hgw3J~Ux%H|UHf+M1T(;sM>C<;D{M}yg$*}5@NcY{z~`is%B*5wx0_%36ePHIWV_IuVdL$f)je9Y6XH8XLOU~K(ebv|cRH_fS8&t&G482taI-5FJSQmB<ajZq;9OFSN0>6whpZ0_Breqa;1>oP9fO7Lnv@uVuZRW6kcZ=kbQww9HxW?g0GFKQqV1v^^iBHt3)w=NPwm2g7^0FX31I_1Wc6o*|Y7+T+BDk%QHmqXb=Y}2v$fk|4=x|~1dwi2kfiB1Z$X(NoVW)ga=GtOA!e`euyuO8i-0~0>X#`e(UuN!YGcAgHI;0ac!NN)0;61$hThY4McYpZX|%H{rRC<0djFza0rU#PW4fg6)@Not?l?}<pEQg>+LHZi?p5HipB7Z@**Erfc{23G*Q=b>-_VS=}+V(9JVMPwW>p}mgGtNiEl`{$%Ul#qRZlwubGC1Fxc0rgIhEaKOo0YyEp;>RW-A)%9^SYFUsH|Z6ZpNTtBuN4@<6^Y8EO**>W<zN~Xr%lAf<kQp#E3nhpOoK{|to;nws1@7j^XV{fqA9?oj;XtE_no?1#C4#%;~GGks3}9Olp2HLO-WPtZXZ6u;(Hgg;GuG&TdB}Mc!S;dCs>O}R4S=xibp2t;iqxdIZ^ORZ>Ez%XVFGj`mdva@AsdiXR@J3htK_%e*Dk3Rh3cE{*O{N<WQ0`k&sLz7s^Tlq=UWR8=xAXJ)|aW+h=qMNCDJxZ5nI2G-xr`=)byjl8@Zf>$($r7>{6&Mkc@z|KD2s{+NpyGZBi9<3NMtAj7Wt5s9D{`59sYf{YSO>DI5G?HTMED+<b|D6Ks!|4(Z&-~A=kf*S{n#u;aPdqTyZ=Jyu>)m^>hVE9<u#tCSoy7HO9I76+oQNYTAu51vIED}|eIzlwSfJRn*EWp4ACBXdm4-q8b0c3#%{>56tp{d6<fY`w~QtTX7;Gj=XxIh>5NJu?`!oh}$WZFdHZx?j8?s&MV!Jz@`2la&pkpdT{5O!)vkb&H|p@R@qBkN#<6<D|kp{Vcy2QPRK!Uh{0c7hR1=z(HD0uR`QooGIB`M_IGCDMIreTvAXy2EH)m{U?dlv>!t<iaGKYs2`oP^A`?i@C&tenFvfQIVno#ptp!;?d|qCsbTlmr#I0-5xKkch(7ZT^~LnurXfFm;PR>SNATJGKcj0@8lp|jg5^FAM=8MXgo%IY<M(;vO~rV$uWKAbKMp0sy^opHD)j#_J{Po2!R7QF&+^KQ&W!FxEXS{2*nNJ>t-<S)x`u93wKQ#-p+jf{7aS3>cBbOO{ovUNc;k|g2S|s>3lH!UZVRL#^m~=7XzbT?sX}dxh5@yzygFr2I*K+#{SQ$JHp;OOtpA3^TV%=(laq>laCJ$5RfS(LJ_fj8mqW_QYYcoxBGrbaLx;L5Lgz|3(F53M@@7vLO$&%YAcB#HKJ+(WA_BIX;!6o>{+P{nXI}k#Q{H?(bk_0<t73YqHWaC-EljWHd|;j(|DwFgI2vKl7ePJlhnVFCYn?<(c@_U{1nwqQ789=qDTPIB8C!1S}--TRV;8tqIx0!T}r21lV%PP=z?&<3zZC)^}GN802!v~R@9yT`^1T<F~(Ylje0@Z>lkXpgu8;VFJ1LzEr$7Bmzc2~{O%kJm4aedg}@>M!i*175=-n)DPi^>AJQ2iq#DM;(dN&|M(g1`dnlZk2q~q6@;x+4+LUR1jD@Aoib3~&wUkfeSNW9Wa__w>Zbw8rP&Kq>%=)BfZ?<!mVa?WMGb)beUroVcdyGA=CT1D*(SLZ!{@8h4AS%0Ng!o$O>OCR$_EWLhF?#H5GOf??8P%stDd*4U2w$XmgpPg7hpWq&8!>8ZmXT%1=L|}|=061H&k~FE#R)8AjhvC4A?jz@Es2tDXgFq#Z>!r_n<sp(k-2v}cZQVmb;nt2+Q%Qi>HOQ=lXV}B@nyD)VTwAr4lVffdoyhfLH5L_`kNTXqVJj*H@}Oj#N76}cTVs+ywEu^YNn<-e69|ZQgu)~whG0Fe0*2f`q8X-9{5(Qmls4Su`Y&DOB<!ct$R%zu}$TH4YqMA+)?p7S0zQwFp$ofd6}6oOQJClK$^qP;rR_CXY#K&sB{^N<pdN7gD?Ob93m0O<MCiP8qLx))DM(F2-Av>ga{*+fKZCZAQnOy<P2eeh`>MrgFymD+N9EY>kqX4fR8z7zdcv;!7|8~Q>gwV`@~!Jz>7yH`^k_&XdpTPTYhXSbf4IG3qLqGm_9Wau6KjNj)4`)BG7{p>LRrK?IO-O+<&7>qr{<|FHq>27c#ec@7?->I_@oEblUL}ASx`7nRR$Wl}PZ^4E$zP!Nppdd~Qu%>h1J4dogj8RoVG`{n4u1uH_1pGzl`7V@k|$tZBG(VqYYMhe}dw9}Xe<PYzn_%<bM8f?!6!MOYw$mE-chRHPb^&`T<43<kARBU3M_Y7GF$CTWlQ@JQ5oJQElqhJ{4#-i!>*qgF?PD+xu5WTd#pfdBI2acRN;41@{!g>dFkN}X?F1yRU{J<$|}AGVWUw9i}Kj$?Fkr*d22(^r3(AWzkNibm)yoKs^|y)iVcX4h$3bF>!4hO3ZV*WIRkI~kcIfWHpG_b;&Dzy}YhsF-_QOvauBMB_y&5OAU4U&oe^fyetY8Ss%4#^bxV7xpegQz#^`?Bih5Azk?^A<4rpohY>*l4LS}doRo(W>He-YMNEFRHxSz_EYM52^a}>N&akyte}%lq5w^yTj_N-cksQF+*M2$v!7o@91O6kx7cnra`OYe5mb}X6t3c);zPPK;pFkWebYKfS!^}Pw;V0?IO7&W(CKy_xenYDTU^d-oTZI(>%A`gn$*7RJou&CK#($p5>df?xq;YQD+}KW7W8#cm0IYNfMl63pGc9Kf5H2?%_X~Z6CDF0w({$ZUHnC_=4M96EoDp!rr$Q`ou{@XMeqp*BE)l!(LmatMBthH;}pw?$Ogn*Q{*B{JlOVEI-;77FP1riD&<)o%demaSlfmO-+GYmz-f4ko-Dd+oEWz6q*h0K?I=Sg)fJ{Xii5l%rBHEg+n-_Y!toxfgKsp2{dx|x%d%N_Cs>4DAQ~$-o;wNgWjeX1xVcK9nE(SV9u9cis4vQE7gmK+F3hV%C}s&hHw-6rELk5_kW=-;rBZ_1AkZt~9+J(fXKkiB4HFBL;ZMM9b>C_3!qHgL_rcWUF3-n&ZOi<Mdu`tx3P2o~@!Hj8vS-dG7;zNP8{c=k)8Asn#gNIaj;#$2n=5&nu8>>Z42Gb9vUxh90cvB43$d^E$T6J+--vqTr|pp(3dlzw$4<!0njh&ICC)`^_q(+aj?tr?Q%Jld{A8x`7iU;Igq%p~lvQQaFe-wi8+JSaE&>P-<2hMeXXAo```Cz}Y=&3EZGn*|^Kgr!SvIr~jtg9`!xG4(z9WkftrlDeGad;13ao%jICt|!amnkzz$c|1uc!$d@lEd{RTl}#Fq_S!p$dn8McPn4*kYf1r9nc#u3DeJ_e>3k&J76{q)0B5HZ~^D)Z7j`oSuezRSj#n?2UUl9+<nY&cZdryYbYpLgCY6ZH-AyT3^6bL|A=BPOgZ<jo%DYTLoi+1?7EL3u4gNk?RFSIdXES?kR}bFN4Uw5g0FWG<}DpNW$h}%vYl6o;K-o7-9?<!gPFumxOS$-}~8GA8i4M=L!qdH$weU{yI+bWg{S5W$~8+imwpBU`CNrMeJf-DLM2X8vT9{rCbCBW7bXC=1@x}N$E6#+`Zz_-L$-0l)&pZrtNsn^-yxY<espxvag22!xw_wj@|_8uc!!Jfs>N8l#-&<bwlJM|D=T)kZ!D|y<d}CRY~|Zre1B5IQ24g4w|zrTsr6(_I!BPmX@K)2*9AU34IMWb3=LC5M4~*N}B@Dy=}CmpNoFZGYgji;B16`A(kp=0{<T6d}+ipyHL(bFHEWtfTobkVBZK~jcVXy0S?hQtYeK80fq1?_PUp$0(zR3W*PA0x|`Y^K<a3Vxq#RS=`_Q0>z2X>3!1ke58z+~u`7`E_>RO?3=HjZZhpwb(k>kxxokYVH2+YyqaDS_#x{{j3@+RtI9gmB*;W<13}GF!l5ZY3*xg6p*xU`0axE&>)rPtzw;cxOL?pr+GV4&)JJ7>zQNSmb$Yu++2jwEjtlgC_Fuu_Dp@f3cyf=0&2%~apie}HO*HFT|XP%<VTO^w2zMb95B*hm)&)s|%u4ipE&(H5g8-snwC~G=nSrcev#;jOgi;c>c5y#EWzN(zLJ6hz9_>RPc%?w7`Tfjink?0kv?alg9(b$&+BUt13y4&BvWB&VUEslrYhy9@?C`YYwJj*9|jPfz)?vf;{N?{c}s2dTG{5Q}x?61})D=T#@MhFz<^#B!_b~1J{jc9rr=)61G@35djC$-nm(!9ay%LXZEN5)!z=?SdkEl7B*0c>n8;-)GIXdt0{w$@`^>95tD7Hy>Z0mY}bYCXnZbx&B+a-+WEMW-WE=svX`4zj1piYktR;E$jBP|GzU#>m9~ZwRtNJvv4?d#(&md2$su7s}prhqkvy(-rYchLPG=KfYx6;pW#N>3;$%a2LjjK(*1Qd2^~ZNT3+D&<W}Qhn>gY|C_{FO9t;TIj+;Ok{y2eEizT@94D0|r+hl#`WYDT8W5EHK~#_XFwX$ee=beGgsYo7AG5J_JbJODmp7!Q4re6aGRwP;$%&W|xTKHW+^PaCe<oWCV=ZhFR5bMKRJn$W4rh8PGMyEiSs|(8Q?bhg`vsaMoYt*0KKSZ2`R+~)8^I!UF!dgqms{jUm2GAP)akA0YW41$LZEVh?V5O_ZE;cvW-19J;m)fneDuPD0a`VedDCADrmGt3!-xK1YM!EQP%g=yv21X|mqbSwXoF~V81Y673^(9}s3kAT@l9!BqEV4q5n>#SeG+uJbmxl9Y+yUA-z|A}=g)3~D!8gpSBH|lb9(#-GR3|#U@mHHaf@?ufB>weLhzqbfxnW}v3(RmXt0db&v1h#0a`T*Cv*DRh^staChr1)*cRb<bpYU_i?MBP$RwxfR1+XoJlIJbhtjfd4fItV`CDx^Qo8bW$PZ(K45)2<&O0=PDhwZ_F2Fjzdn5KOu6AdnRu_03yc5YK?+*B9)w2DEkZ1Wch35mTt)KT;@}{k1cJcRGSUS>SqFaq(Xw*k51``es7o{e)C{%J~J=VjP7DCL#g{s_U0SN!$Z{xUCSZ1*;Z({j&4)#ZX1zT-<u+fFUrd1&2&MJW%qZs>PN{UNbsPQB%DSA&nEqX83au<Vdmm<HJsV+1V|4VAEnU>7H@nk*G4ta`g2PGMiA>8+nbJX&!<Zl;5j088P3FClmih|D>X77kSY*R_W(9VBdHt*}myX!t$8+k!r2X|@VY4e?tqodf~YVy4di(Pxo0zGanFr<`RcQsw`8UVE!IEgUVi<DT|6S@?i)3%}*{P<mN$5gjak?QQ)2ZyXzPn`RH%mEAy5m>m;<xG!&*}_PeGj_qQ@G~EvKeDdk@4nrX;Q70EH=>W`1^I98MovDNu@5(w8}(BGHaYyi+vDPl;E6twJ(G4(^$am!@6TNNhlQ}$7Clf6%|-*tqoIa@yFlYRxWpU-AP)|2@99!B6{MF+^VhRtk1L233Kzu>w(4p@50$$4^PJK`Z(kYEuIm`r(V?a%v@Ex_g_j0_RZtIJy<gh8V?5LDA5E5wbZ@Q;+Kwtj1`GgWq-&|5@*&d;z=UMgO1~;6-kEj+Pqx`kO)^X70(?xwO1R?KS{;^d@M7N0<9iCp0^;kRd$bZajvFNdGWAk^>KHz^V#Yak#Poo;n+^zF?;55eP_5*vM1s!2g*PH~6B@8$q=NNfrJOPWY367LS!`4X00@-%d<dw;BusOdRec9xD6nJa^z2F&j@Q!wvWW(r?`X-yvnfh5xf3;54r`$x@a{du4#oDQ_3q6f%B)MXPmMR_^YDY^ZdBOqJ-*SO?S{9BMs`P~16NgKFLc(w<m+gRyWlzhVD<;~`t8Q;IWGk$5M8GpZk^$-*_QH`TOoO4Nd|ddv61tJp7!9DdLbx?@cV1i6G{IEobeWK--YZLrDl=ob72?KlYEkyhP^<Z(p<s%LRTVH8Ko8qmRvNru<%u`f!h-RyZAdSg+#fEajyW>jJl_w`J^zKF3lH=xWp9Ur%OU`m6wU2*>x*RJin`6#@@?v#m)sn-&`%uYJAiAp4Srk9oHmO{bImOtDGVm%>IzRAWcP5pOX-j97}&vMuu}|9PJJ>?=tJPTHs!2u_5lCyBJ_-NVjR7HiDmHRwn9^`Yewv$y3A4wd%&>wGRkfzIFWX86G93c93ykL8*Z8&=tfxvF&f0+WC7}mJD8>+UMR>pD{POV9YWGdg{MD&)aeqtUZYbpwj+AuAyjqbJ;vE%x=g2I=~>}=*`H+O_&#Y)$Z*caeLDfDEyEWfTy>pWZcuV^hGXCSftb{kN(aP@$J%nQK93o3SCpg7+E>MbSZgnX3J9pb8)3`EHM`j-)ELn<BsT>m9Z*MVf?(b9niE}yH-XS$>p`Rsm^{9_~1^=W9Gm*HFH1dJM5&NcTXWNr45s5>l3YxvuatHk+hXcCbi*uW)rSOniM1weuNDhY%U9H(~w}nzu3}pnqebLrXpKCMY)3Arp?JK%hGj+PrZvzeSrt#gd#1lfz{QxLUAV96hKrIbP<`4*nW4|+%(q<h}imVYes|P_V8;23I@yiP>(|28l=DB9rqx0Pw76s!|x5&5gxugVQ<Q)tSO8hwEIB=KLp#5BFZC+Ia_#%1#MvY2tg+ZRlq&6q|Y`m0{l1ToaP^M*PLW?(S<UWbQjOYQB^^n8b9j>a8DKa1Dg*5{cP2sfu8<oZ2LehKo-14;swI<fhYS~F}Tydl}`}4v2K7Q>S`Rm@|hbXm^k(Ai+zpHG^}1B=eCED$Jt#jEqU&K_G}vQe#-7)PSin;neF79m=#X`sW=KzFr);0P})NY8jFpwG~<ci7>B_UgS$O`Sy<-Y9#1z+mUmf>iIg=w^1WsMRoD+m2LlR%Y%OW#H51F4B3mRq8zNrC{}g&H41|&tfE#ROp>5e}O|*Q)5keqLGgx8LTLwfihCye$GI1$%)L_D8;LAjWqPl&6y~S;+w!3J5E~C)qA;w+=BdXX@yGaoR{Y9xhn5s%}(-G!LciUE8Y_MqR7=AfqG$DQ7h2t=`xXQ81!#ltoNlw1I0Ya-s^JCJkP)0Gkt9N8U&4~B08QZ3OJSN|;+%tK=nrnWY-_6eL{NYd*Ab#;Yz0cvGB&D>mIiL@HDE0MfNgxF7|5FX@K+l^1%g5T+&RM0!7+@LT{EJ|G*dI)c^n3@@B$}UA-DXzmou_5E+A<nulN!s{&9=vmIXVE6%TBFMHa3HkwvT@wp(67vo(tXJEF*8rWDpfT4BSJ!CT?%PM#>e9x$3o_B7Jo9CL{Np3*0raqI}cyq`=@c^zdMmh`j`_b|8UZiUHl)q+@-;1_{iHF@n)rH$`yQec5n|R@CyI+yLv4l0*Plz)lYl3Ri>GmP23)OW4nh?FuhC&k>gwx8NSdfI+A8Fak+EyU@@12DH1<BOuQhnEc5>2>?T5y{~!n`+wP_Q^Un&rKEb#?w$I(6c*&vq1XN`OM#=7E1Z_w9)&79sXzYEd`^nux!Qb`Z(mO@xw3Y|#V-lgl$X9OALq@{twI{@Yv}H1EryyzBxMKn(^`Q{161oiP1ISK<U-eHS6|i*duK_~evIzOK%H@N=6i2)h{C=v86@F(zu<QdgDy_jl9jjc@9+qgtNgUZ>vr)3Ale96Zcl~@;oAb^-L`Vs^bPw1$Er-Wzti@pxWS@3p#sKQ|HuWB{)%pVW4J1!4EzlZUDefc-9f9F(E4NQXR4N51J1U)+K6$pJ8>1|NGNq&qBWD?OUOWCi)HDLHG{4paiI8{byUO~Q`Qb+GA+I!41izRmI+9}SM$fpmi2<p$1nOkvMKoEA+L*FL8G21$#hzv)5C;gTz@ZP%?e{m4)njhwh6>RLn>92HUQg}TMC}c*~2XHtG5|0<6F`ij2K)B-ecjkzTkqsw=cbfsqw_y;yIkOS=1zzrwxi!ARjBvl$SF84}h;*0?^iRP|xBCw8mn=g?opy1pP8jOE*1zq#}YioA-gJ>(GL)WiI7+6})2KLE*i3n9s2EKk|PkSbH|=G!!14nrGOnJNtXO<~i1=hGVCD%Gdd!nLWTa<k2*`DaIr2{M{DzV0x}0>{&N5_nV~4%2jB+X~5$I5z+*U3w!r`A2J;;%H$FR8Xx#u??yLqps3|wf{Q;CQ9qwu9`;0eJaAl_LO+yDuo{_<`!yr~V>vRgaD*}Dv{QqmUBDO!=~UHFtZTjqn1j*YXP%CWcuz*qq9b}(bZkZwDgk`^_BOK7i4Hh7u{_q(`4Mff%(km&Ax?AN%ggvXVB6NCD=P)QEc4Tv_>$fx1bA`FbAZ~;>|qUBsTRJxM@Etokw=TTKRchaXr|D0($$Jr`gjr_RtBr0t|cv+%>g0IC&xue+%kmhp2pn{oG59C<deAQ6y(nL<T*!OEshj?fq+ueypZw39dKF5vwT2v*HiA>W;nMQsynLN{sV`48C<9d^Wf(VfGnb%o4m4oLNss&_!KT==g}$cOc%2KYAQ-%URCPGAq?xNzkn6kQNQ4R!W7E^Jgyz&7XPR-=@wuXD({#RC`F?McfXk(i@11fWq$8ZMS0u@WnXn2W3a}>ub3P9yZgsEWO$T<s8KdH8A-KpB;f{7Mn9Z+R9h~V;Z8tt3qCDxW+SN>=_b`<ns6P$(=?`&ifJkrc{)IaEo?39$WP}$vL}fnx=)ZjOY60eij&woB0Q1?^CWVg%asYd@5g9kP@Pp}a*&7Fln}Sm9eaGHetOJ)5w?tutQd(YAwM68wVpzBi+!RbauqOFcoWkQ3ig%vFWo{dsy6?Y4AW+~<_G&(Ou!WmMd_3M&yrHy={nTyxt~e7Vo;G82n=vb-f@m@>Q&H5@dYV_0$*c40CRzD_de4yk!kzjPFH&+_=)}Q51C}+3+rWv(`2QI{ZEge=EEdBu!VcqS|YTwp;FMO8hP&RNOqsOPE#<Yvn_r(ljGl7HpcP1@v!v4ALRHZ3|X)$qEF3`Q!$QbD5tEvy&BV;vL@n#;6<YBX!^b?I@raPRbaBYudC&@cCaW+a;MYBB{=R6G~(gmkreqxb3FpBqxz>cRJ%(WfyQgJ&vv@dooNP=5OS=0h;M!p*FisjVFfs4hDtQBfdC?#u%C(>#5G*XE@ScqX95?cEoDZ%t?*rO-hVr~m%eIZED*Te<llg7=(}A83lcKqIF$xj-c?}YP5mACap^sO!8b!Rq15z2dt2nD#}}9&xHjNh-x%P&SA{bScB#x<E69;LFy5+;!C2G=bQf6u!CiFHZb8E723D<l;46y|%O_InL<i%Omr!93V@g0UN3dwanv;@Or6G=_?-%gZDI!IfpMJ&2O2{e<V0lu3bN{o4BD$Uiim*mNV|(8^4Lh1yRS@5{xwHEzDa9t4Ma~fD?}=E@qmL-EE$fc;FPx$K@33n$xe4;guchLxh_egB@h}OY;<SO^y`0sLa64Patiz^#BRH|Sk*7+mkEo~nyRdX+h_E~WGhmUJ#+(W#g{8H;FP%<rO^40~ex!)&>rl19>h@=Oz=~>YcHCZ7z_ezfOYEow5=`F`rBe2iV9`PifWvElhOJ=&K}n$%J!l@KC7udXO;c;)Z9F{j66(7Y@MoRfZYIC9^Wx+M&>Bni-$Z-}T^M@1I<8j(t!z{>9OX5kcz0rv4N06`hSC1q#(E7?RgM1MQ*!(4bRDrf4zz-u?&eZ@*W9UZ=U_R&(_CMvRjy;C-7xCC;A53ilIRtkK|?}$3vG%QzL!Q>N6EoQOq%^A&40F1dQt?oQbrV`1nIweAfTunhRT21UN+?U09D7+0;uuzUM5bV2T{*<`Uv1~irOYiZ+lMZr3JdBtw(Z33ahVe1c2shsP*@4RdcXo>a_{tyxH~xz{>F|s)spBZvj#Fop{~fP4gsjz7kL@=o!t+1G9|P@@ks-$Af8mC-nU6b7i4RtOfY`uDE6PBLcV8j5G~iwX0v-oRj`%F~O#_rFJq+48qCqpM-8xYFf6Tj6F&U54F_+wWFXp;;ahY@G6+m#Mad#>lcTcPu4{J&AV_u^d&PxrWh(qnap;rG&TmM>rECX4f}pq2Asi5EMZ{v;L?KFExlIIB$|%RvrlgLpU0c%SXRb!p^)uAHJS7V_(>4=LBB4KXSN>oo&c5gEjlfk9>`fmQJaQWnYN&Ozo)75iOqO!x_URG8Q_x&m&TkljNFu8K%N|Z*h=@w!nDWwYjh~Q+j*mxCXc=?d>p-9a?ibv4$o|l8i1{&hqIw{Pj}R1ef!rFeU%wOe6N7vlhXL-zj#2>?Ed*K!84$LD13#9JC+y|X&*qrkgtOv3Vm$O#WHR=gHGqHsJIX<8eD;{q{Bh=@`e3X2@+);bEqQRpmv31-nUxu{3#BcLUmcKBx6;!*pw7^Ka}xA#mqDJJg<Q;==>N@<E?ep$#Q7zfxi7_>wJswVGs^#&Kftv4Q|tENj*IodJv#_qw__)r2^%PR6lTMz{IlG1(u*$uj4<<n)JA`VwsgXCPVm(#?JM4<DE&Wg^KQ;hw<&07P$U=4flzt3E-dI$_%%dCTF&3{J4j>plQVs)7YR0A^pU=%K4wui|<w^J7@V`dlSe}`rghXHruag;ECZd!>aq@Zv&`G&x&;<HL{=XNM`hovnk((A*FE6KvAwWRWZ<T4=lKQ%4$+_tnV@=E(<;@z1Jy22htJSKc1|-izA?vp9+Tm4!rr3xwsI*W%8hF%2SYCtP-K~m{GQMlobeyAhe>CTM8{NIi8#-uLMW@znaa2=`ZBjq3bDdTr1M{nvYgYUDd#7gqC4FQ=CDza#Fzg5n9K|zJGft2cQLCe@k{XFo*znvTy@!#5MpRN3!xHjoj7c5ZMOCiAjDC_%)u}kOuj!L<X+s5fzOCEowTU^x==03&c^&_Cw)n+Us!bi{$ft1taP=NNM?Tckv3|v3ST{>dCerq7)H(jt{M0(*iv5Mf(rk28l5jMJYg=fh|H!T*M5TP))21qu7O|A~2-Kkp+}=SwPZ)hNz{)fJh)%%aiw21VxsJ^Uzg--b=QDM;0kyS`slKt4BXl%8JuSt!DZ#dPnHx<Igj^-vO62J%Y#be26sS0P%^cM(X?D8ZU2~7TtcK5}lPEjBGo29&;0@9lDrl4vrw$GiYr&e{t!Jf0n6P4C%xsy`gbGVu)J1d`D}{O*>k3CngK!KQMxL(ks(~n4EgG_a+!KY+Nu9TidqaR#&_|#Iv?VZZUip(cFSwu+RM6LY&zsJ(R}oGi<Q}AW=%1e##QiPm;MU;8|G&1_C<yVDQdeN4~Y~G&tUJjKJs!N*6hgs6H(@!$eelO;6-m$l)6b7&4vdQ97Co<8$Y_l#wFkh;BLlMMH+fb}>#9>u4l%IUOYcrVX<wG>b$du`@?@&6pIPs`B|2V|FwJuR$bjUCGgvK}Fh@zo@<R&d{OaPF_dmlg=<@$m1hlO9Q~fi6_UeWRZBHbk1^T?p~<Md0AeCCM!L1?*rKz-*YW5k`3$NaKymSPwHWxVzg=~c&VTRxq?O=z}n&79AL8kN~H*uuJR3o*A={as(H2n0NMDyt!vF@$zCLjSce6~FsRs_1T{81yJ6bFa1rTHB@JLsV~w+CFvnp#a3QE;=-{Su5ZgY}rU95XozJyY_)_YE#?Lji2ITQE3ZUPma00A;Fkn%Qqz9s9m4}d;bbFU<LgT5Rf=(;YGD8314WNYJi!xi+9eIkJ_q)(3Gc~ZMi&d8Jg{$$NqSsU9dsZpcFIpITEBc!k>CxN3KCklmcC(h*QJSaFq`ZgIJe!J+Qv2|hvM4pSctQ3%lzVLAQCnf>oVSpnTMf2@-Q}Dkw8}?S+1{#C(S1<_lWvIbEMiGP@(zyyAn-Nxd}pY3+r$ce1VSNX7L|wL4xE0kn4nzF+nQ5);7H(bmg4E~J0I(NZ35VHvTH*^KCfeWVcJ7aW-E}p(8W~bFD5U1+G&!^D66fFn=oh9)~Al~wPA^)qQ_DeNoQve%yA!NHMzYXeI5%C-JD$cthl|D;$ShEENBu^^6F!kEF?RSyf>U}R++B;&7KOfV2?LmEA*^a5;56OB)|T6Qjl=_6Mq)Ov_CF=v=SoFCM}o~Y|N%e^u3_TA9Dh)?L_M0vlqYqp;?NQ^OnvFOPDeVKIV$Sgm}kSzGJv4llh^jO|G>i?~^RJFFH`<NH*9QChPx?sk~kMdB9iTdSeG}M%`K~-!#FAQEikvfbS3ngOZ9JggMp68Ava<D&OKvo+NlNe@$4pPViNn*MwyGnwd2#qwYnx>t*?{2%e4{-KfwU0bI-=0F&Lc0|Ujo6q7KX&vb4NzUz#7mdwpa=__bts^jP2KQyhH?xeI?Q;YsHyYmate>t@fCcj3JW44Ko3G>*&!DxaO!5&^`URltMf&O$c=@6OZY-&s^U@1Q`v0cE7=}f46+<~h4%aC4cu79y7fJHlMHiXI0?qDpq(jjd<y%(`|^fqtMHnZF04*~5V2K-?2XI)P0wo4tcZ6Rs<g6sP<6V*yS_8v?C!K;`i6a_du^t<2PSP{)Gox8M+vn>{J$u)8b9kr^@P%4lp5R8EFl>`Mwn$-Rr7b6De^jnp{DC+0ar%jnph)Pd)@hh?*a+eG00fT)DE%_G6<`Xi1$FI@`B479G_k%tbCZYcY<fK1@Jz27ol*Ru*D+rj9HEs|&Q5Y3(lPG-csjSIgC&bG%XkZ`I(sqmUY9Cmu?`$=O$MP6Oa<WqMzXdVOV{ssgZSBdQ67RypALGeAPk>*fQu~ohjF6EdTq89thV;kB0Wh+Z;P`NzY*2slPro*mN~||q2g9)!Ic1Og5_~<GKhSH6@azLgG3dEgm6$<BD{*HjSL?559;j=<%or?-+btgmpid4LcJx?xR@z+7IwoN{K<EB9K#6^L9OeYB$T#lu(e_zP{ZHC_*JxAhh(eb?k*Z2U2vjq+McxBC^2=?Dy^gY*mxpIeRp*$5M+L@ECl5;DA69H)281J>p|Gyhn>~EbM_Z`Ez#^}yV%-PD5lY%w->Dsk#Mt48Oe?pWqI*32(~erHbI-C_)o3L9I;UzhT+$~U9|Y?M%xIX;+UjRiampRTL}t^UGw1{y&P1^^Sdi3bDYd-lWBmg3cw_ruO}pJ(3qpL5(!&5$-Em;P`a;m(aXUi#8|g5ANYY!QBA-%c^d2adR2dECEa;5LTp&%h)%NsQO2jb1l_p19NOdXAn7YFGl%dae86$N~A!k0(_LJsp!<BRf&WlVBiLSw9#p>&s&G`phK#7W1wYf+)vm}N>Mva&v*vY0epgV3^CG^SCDWI&WqX5`YtHXY=khQiY*nlUdbQ7|}%2F582+2}pnV7fe+LGS_N&DASRHa$?3M;t0?Z6n&CMb>951#Jk;$z|Y83_iH0jm>IUl$Ox7rp5_!?2y$bec;bHOcg0%ot1JbPiZ18(IyaBe`!|Nns3Q3?K->;xp~FC>!H6T&e)Di*dDJ877Kx9u0B0_GDVh8)M?FpLTv15^&#@>US<88ooA9S~cr194T1=<H}(!MY+Vds*}2CFmi?Dl7#?L+o=PjT->ru8%dz>!V8clEHI5r0@wMz@u-%(ttNuJW`#RMx8dHLy97U<J5^7)N;#TkrQC)cqqWYE!GD0Dg7wt3GFn>a6Imc@a_e~tlpNKMOe(#bZ|Y~6^YpNlx5gaBmB>kSXHhnLCAFKZ<0CcWlh9_SDA_PZk+8!!BC+QH)1&=BHt~eUVC(%fP0`I=PgI^sduOIp=ms~|4fDz_B5MjuL#EMcikBk)!_6XS`8VY`$AR8|CG%a@VqmqdHL5_J<BMiuOyy8w0f8Io32yOa-?l=EKg9|+8y;4L=x}Z^!idM|7>MoGmuNHf2kkJu4P*F2IZLReIlQPteM&ljyrC@Pquwb+d$a18qFUljC+ee<YVAVA&qer(mmZhU=!cGm%9vPN%$i-Ao>7yInkak=KVRT^9-~_q+M7yj>xUw$&M<<kN|=^t-;8*gI76cVdJtsOSk}xL)rOBp&E$M}HPCkNEtwNmnVz1z$>Aw$fU;uwptpq(_&MJ$-hBN`1=&vYjr7YJX;4W1pvO9r^FO7a$Nr}xTvLp;Tbum^^kg%4t{m|ySw#dw`;FsR1|I@-V8L=s2(U^8=e#5B+sv%$W$bWCi@Tmo`9iI1xZlh<Hdnzpc+F_i6ds&@+6SgE>>PA4Kz*4@8b~=wLP1|9Y)D~9pr1!ovs9ce|38_Po+EhwTsHM*P7J}>2YvcAME>4|oh{){=~pRF`_=Jp8RVODNx|V5yuJ|=H!v4a*boyLHC+3s1a>ZgzG36_cLFikfpQ*6%|D>!EfJ<|CWG0)NNM)go?f@9jwS{Xy4idpzJ0I5d$4y`wkKF4SNb-nj?<ONc9y%AZ&sCP4mUdT@5q&wXp>vKrWbR3icvr!*I~Hl+v<EI|GoQ#M#XeonR|chV1o#W-8pOcuK*|5^NHealf6-zjemM7-QB+L)pEPLU#i1jr<xe$x(ilrprB)AtQev$JOrV&-#D1Mq;;Xy;=wQOC)S2F?}6A)^fTHPkTSd2451{Z(Bqj_&{evYL=lku%qN+nAtF-kkzosg&*cb+J7pE5wjQsAAt4KFojcD06KaXHc?93*>sL?MQG}5_I@CV&cCXI<gdc&fqhhsZT0cOJB(+muOe8H%1pnrm9mViwwyk#>v8uX&aofEkj*L!mG|RaeH>&l<A<4-<e0w2s#T5z&@QZLxf3tOoWdrv3w5^Uib|1LqMj(>z-$#E86ASZJ2(zmO-qn~eby&JfHJ*FvK&LPHn-V4!c^NFv;8~I{fiHs6xv9{>D)yKS*@1qn*!X{;)9`i<)j9OND1u)&R<I{h@HMeyN30nLXEzd5(xoE<^8WXhGEj4tZ{r}o6rnoo@)QoJyw9kJDvA*iydMR_NTz}VHk$6(2;c)U6y0A!^`C@&eKC)?7Sfm4eZs3vDZ*jtBbJje;>Jvf)?f`%EuHqLX?X_>MI&UKb`^)~V=&Cjng~6W?3+9&Mcr(U9ew{N*_z<S=qx8<=6gs5+iveTNH1V}9<-}#LPhiCsuL#8PuJXLe~~U`U&egj>lVxRV({;lR7Sn#kLLoWC|AC?w@6Y!$vX>_HMvQFPu));x)CHh)%DQ$keKt+D^RD~PL%loE7@w{{@XUq>zRW4nDGd6^R>*LR)Ju(Gp(UDom5~n@KbrV#*kxe*E4hAN&1OOIzz*&!7!vB2rHK?cJDx=cx$*_5lNl4FiSGh;&D>inLcdo{6jvYjp(W+GE6Me`W?x=5=)n(i$k7`U&$<sr2}T;1hFEKzX_dDJs>CNY=-V-j-u8L*G=LuevZ64`+}GRtEC+f&F$|gtG79EtmAY=fVM*H21)PA$|(nd<C)_em%TNGt8xPDT4J7k`uf0T5FIwq?(?a;;rrn@Gm;PoAGdW^B}q!HH=R54_QEQ2sUpL9atU9QUxDC%IB@a$d?aqro1b5nuc7qlI#aD$370Dm2AF)QcS}6tGMqNv$i}Npb4CQZH@P|he>nguQZ=tDMYc4^qRxpY&B(Q)H2<oeKy--MsIX^*pbgAMGjoA_UsY%@+<XF|d#whAAqO7z5Gs?Lpm1e^gW#<0X*SrEOU%KR5=~|_Q>r|xj6sGUi--%bC5L=VA%rb@4`6E^^PN{Mci)^=sgoOD9Sz>bWPD4gEoyQ-i$!&qCMsK!Tu)918zI;K!UF>GmuURQYkY3EPkBdpXFIyD))8_Ry){d@SD;Q(uF9E|oBFUUI5D$xsx^Nbang?a(x6@fxUq?4r%?5@Ow+tzQw#|g$ArfZd_-m*l6dZAP{vV0A?!wmG%mvUa%a>H;f4y=pko@t?qr)qmyA>g6BDWaCoUZN8be?LO%p+1@Ukzm;C5T<)Qc_s*+X7a*c*z|3*M=?p$B;I4EuzFiotHvGe>F)ss?1yfIWS~bX3t{QZ$O7hrai+tJ8#3lp$c(#WsTj>Z4Ep;=O)^&O9xWO$idrVbd2c&G^6Z_7|_oLM>I5r_~7ZG%xLn8v1K=sNy{;lOM+MiQ^l-?`(H7FPlKIg{UzM{e6!E4<VmL4C85nTvQ|LZ7!27&hl~8s?3KnqtDp9mGv+Brpp2=ItcgkoDLV0#eHQe+=t{Pz+Ng8ue&NEShOj6x#8}`cnoi>qef`1>6}jtfVmseeQSAZ&MbR9m)Db<GueN(qb+2;XsJfAUKe^TVkcJJ9&C4{Vk7Vyxe3iL8fi(~;5RTNSlctICCdGohy5a7)4QI+wet;&pOZ;J<jQsv|0J?-c0P&pa-%5tNE2`4q$sfh67#@}`3EOTf{JRl#Xlot`2dAHJ;C&iNq<o6T~>f;?05cz1>`4A)JKE9(dDob?<KaQ1Zhau`18d|RbvO63dZq+i<ZP@H&%iXMD<Fiansu!%hhs@bab57DnkVv#T{58(Z;7g3WhM!7d+yN5;qgYdy<T1Ms8qr*{3P2H@mNmpn%XAr`N9KS#(>oW0}_(Xz(}W3e=>q8ym6~<+1{ME|1BwkU(oUzZ=0g-2zg#$Z_#P5$3MZ<}>hMVubz)-!oX_j!jTM%hN>&!1`=Wg0Fn^<l$^%NAP{k_El_F4+#y}G!p;nRA}n$2EcXNs!2;qVWLP`FIdUp*I^-Gm@VIi^H>xJ6a|uPf&Vf0{Sj3-bmpNvSJGS~iIwRq5;D`>WZ3<v;XyS@>cOiCa=$U8C~^4w#K7e#omg`cOOAT7oW9p3*G~HQMrpmuAQC`XfPo-e&r?v1(N|g#^<jUI=qJB}C?;PlI#duMc#IPaSX<BbfZN9*1W}%C%a4c#xr%CYAkdR1VAFtm{;CH4qf%Po7uCH($~s=ftb_d*AASTLY}UCe1FDdTDWVNaL{IP#mxxx$0GZ4V6T~IgrhvlKgjrYlGST`!xN}GquA${y@A$|iry{mExKWq|2|dA@Nr^?rJ%3p(>z96Bh^B}R<g@xcjPK*;hPG#9mH46r6>RU;kaSIqG6Z)E2M7!|BrQDg_<}fUd|%Naq&~(ZE`eY^Kgw$HTH!du2q|scExH_vB8+BTDChVIR7ojP3}Z@SL<fx5KA0OS*GR>5Jf0AHs&P#WH=NSmQnr{x%KMT@T~eKE-pPFZ4xD4G<0f5Yx<o2!e`nc(uUCyPHW%r+A8d_(ahzu?<51e5HbGLe2pg4$jyfcO145Cv`k;Jl9Kupxu3G%;qS@NASsjpYg7LW1nnF#bx8)1~%UAp3lrko|ybLv~5Cvl$xMygC+Fo{D1$e3o-a6}^_;TuPKp`QhUeD)<+{i}aWLYkZxT+YRoaa>3n)0?SJ!1Bv7?fs}Le4S&%esWWGRW2DW>*-N3~HTbvg;{7)8l3`foa6GqqmIQE1ynx>=zoM{qx&fsf|lte<7k$TUazbHsui0y$=LUh5KZRi5A9pfPzf961Z`(Jy4k1oyJrS)Kn8cJC)OSdv1vwCE#eI2_*j6R2Bo;unk*NNo~X`#gT;^P354#0^CDIS(6*akuHQU_c~Llq|gS8oWR*@%ly7nN^kFQTK$JOy*$ECBc1l8lJ+stpPk<K!MKm-&xE5PhKf$u7opNtn8{}f?=vrXY$Q~}5h6IF6BX4uHp+2h;UXb^aY`>BzY641qJ46&yeI;*yj7(-5r{V?>(|T(TyfXwA@ul&8k@&SFK%kkJ_Cb#C^_^iOSBzOI`|B}NtRLFo;hL$w{Tq>N5%g-#DGMXDTdI^<;kUePXkp5KJx=TflDn3&6eWwJ)7oDHz}P!l932F7<tcfQFRtq&)Wnwx=PZ&3ne7<AweGH6}@OSeqXZSd-hM{)lOQs>6VM|HnkQ)V^LeSeB3vegksdpSyv=!+z6iHbB$OW?KRfygyI&IVVAIt9$E&7P!9n@?xXdMM7AJ~YCtD)VsYscv23kevl_UU%b~hLRV8{c!V~i`f;S5-7)_ffPR<a-t$^n!8V`XOl!2v(t@<?{G&x@~i;OFy;(#f)=CpL(OBhOJF8eY(dHYPA5{!9R;XL+iGl^fuS*d2_%?J;faHif8zcQYU49;}tJjTP8?I_((#VD)V@q$6&lElQ9|7WF|e=kp_k!Ot>ei|?VZK(-3(@{884y;G9(i0pA%th_Qt{HBawg`v}Ab8CQ!D6_W>S1Q;5f>|SM?tU|u{ZLv3WeU{Bjr!799d%GkylYp4WhMZkwavHRFTR_VhxBKtDKWUi4`>Jphgjg5yz7#tu&#2=;Ow6%bK#or2)be%>wYy&E#vY{*C0)X#I9~CyEyd9S+YZWzYmDxANcR&hbL~6sc!^T43;17)hQxxJcNBI8(yM3{i`{<DvIgXZ>L^(ct#*cmY|Qo3hKdHsf&K9chqC9_mH{XaGenA?6#02*Zb<d)^*M&>vPqtYPh~{Xz%col52yognrU2{}j@cuiMVyA;|8Ebi8EIFON8AuEI{TM$wLiPn)E-=)LR#ROjS*VIJrksPS+y`q0?9EJ4#iZU`qO`{xFR6!IifS_Hzp+uP~aD%mJI-?r!NSt(TQ<wlN3Lls*O<1moIHpti=Q=D7^wZ0|u?{~yj@Cf|c&gs6+LD6n+2KslhyEYM{js^z2uuXS4hh#q)06(EB3*W>C{`6DCalJAMIStM3-8Pr_ud{g#3;BBwGYVk@cxI%oR~#2MDmB|;uE_OKGqFw2a_JKuhX_XD6DHtQtS(^5xJ8h7`(~C4SiHAZ-D4?_Am!d4su#`tPo|P8$wFB5PsLf_HbRYsmOzeon@&{Ck9ju-S$R!>4l7X?m-;SO2=4q0|K3dsbcj>7?7LfO+rbKmNl3&fH4&!!<oP8rz{CYL(>#OVm{o^D~zYr;S-|Dg^~oyC(A7N0ZowjCfQ%#BralC4}ff>Sbl*s@~nr0+H;40e^F_K^?c2O$u9U?Sf8>#PrWa){GOs8vQ{rU-0DJo`{<DWdXLjAtO_ulP7-LMg%&zmp$N42hqH@n3F6a~(vfcqo?0pEpp$EV%OOj|MSUK*sZq4g>X?N(8_0#3lyFT{uc;LWvS@#9T2s@-wDJX8$`x8>h)mbk37eU6OmtioHk-6;Pzu`6EXnaea^=?1K8i$QjY#!Rm641QEkpr!KqZzLfV(|7php4_*ZP8Xwy4RG^;!_RT?4g&jhqy>e{`$>26C8kPGik@I<KkojvDjIQ%r}I2p+{KaV(r5DsYVG)dnt`8K9u)9!Mbn*7)BUT5hi;S+kRlUzRkq{BUuA1J}wgLX>o$yp&mpc+KN_80`={XR<Zf&ckRUkg2~|GFj8BdbP8cIGUw+`RsJ&V!7m$M6Rj+#w}hN^O)2Gyo$^SwU+r$CByxDVvATo1Y3)FD*DPZh3gI>dPW4{WV`^B5y#lKJ9hm$ZbCSqL$4HSvt6mHw%RO=Hlzir$Bs(rKcU0wDcs-dUh!<|LN~6R+>%S+g5HkSAoM&LPvGyW;alja7DYLy)@Oy4(9@;W2bziIs%lbC&v0L}RIj!}osOn<ToH9Qt1TD1BlyG)_QZpnpJ<_uL2dO(J@T5DkD{kX#^LK;)8!zMc%|4D8#MO@RImXS;wf*fOP`4pI@$J9fV;$P+#NKAEZVHs`>Ab%*bHLr)s?{y8v$)-;cK*cdqmip-4{(Ik{>Ow2*U5bw<cOZPh#3+19O#)NYE(*A<M8an5R;j;^E=jaBldWYo1tQP-=x-#xMH1b)fr^*gfwx7ARhFy?RL*S*ooyMcT6g%HujjUK89if9}AW;Ad`%1c=il8AEOrVlxOVL7)6=5B)jgjw&2hpXa^x<hSA{wt&ewvnhqIh`t2b)qRldFb}JH*OFAWBUAS+v}v#QXm|r^=_?ItYcx}}E|1k>JMK8HHaaUV%}UARnDkK~n(8+e{rAGP<7#pPr1X>9d2j)GqcIHU;W+X~jo(iQo;Uec3+y~&Hw=I9l!`cZNd81|Mcits?rS7<jgIWx+IA*Uae-JBn2#xxPJ>{Hac%C(s4Xbnway|PnzUwiF6G==@!*lY;$iBE)oz}e2x!>7>Z1yNk^_a@lHJBW$vc@N<p5WFTKH~C2uz-<k;-Z+hh~D~K*xhzS~~NJNCo`3LXmlHkd)?g3Lz~DB0%R;e53ru7>Vu`CQ&H6OEdxiQ4ppnsn)RN3Z!=A1S}QFt}UL^vfj1t3ednYGi&h<vxJ?GWdODJ7Ipy5`^$ABXEjg&JrbZr9^w;DL)II@KjaxbvKk^+@g{21cV87BS!6qy1%{ht;Tp(-wk#B|qc`NxT12ug4cKDWd7%P3!_6m)G(3F(=2O&-NZl6dauvWGAQ|>NtQu-l>g{g))!lM#TrKj_zpccvB*1-Mda7+M=6oavT26z2@0~_W5x(N#oOr>pQ6NDV1`+I;NCSYtE;3^fZ7ydxjbW4RU$6?^;@{M6`2ompSE_GK2HpxZCwoM=ajSPqxT5JT0WZ2_CPIWrIz22bAh{%yYA=CuVnb7tbZ#li-brsTf-}$`AVXbULwU=$tpSAy*`Yll<TTKk)P3E~Uuin-%3ww-0d;sN^sNA@wlLIzBV%bC^4yJyI@F^_i}?6(iRlQsDZY~ME#8JJBy$3nnV>LYH8P5K%ghDy%v4U&<y@FQvG^`MuuN>L+u>oM+i_bxBaP+H^fD-31cGn~V0P|G8s8$r@bIE|m9a2bYC3B;(;Kz~(r2MDS|;LHS@k_y&vk8Z%oM*$iVrD{W<%xUUNhKuN3#wiK-n33(-9zZ)!4R^rsE~o+u2@$Y1go=Z&My`XvjhUj#@u_wut(yh2=-y%H#U8d+qh4z@g3*Jy|sVIR8IE@Y}B)z^_6As2d%JFexl!3RONpuf88UCRcA{e7vJ5ZrnRn3>gVd{ENrq{ev*-2nEPH1dPt2;gI8RbT4dyP55jfomJ`qqpElS0vu11zTcrs0#2-!LXF5ZaolyK8vPb)&)^)tPYm@OXB!z$`x{ft>rdgsrEfSSEz2VTnmVaeP=8R?6p{S_cW|2F8m#D}loWq_Z~Y}}AUj$~!iAq{2A&Qs8^LWNJjF6qk7@^d`!CQQqMT?1L*VjyUES`w1Pld^0HqMcea^ii(vhRs2A_+Jnh6bgXtOPc-{s-yhMtHvjp%`GEE}^_>6>M$GFPY|*lAFz2HE8{iz%Q~D*d5>MzO33_IoiKp7=5OrfojpZJr3>k|M*B;A(TbA8{CETiPY>WGHBu9ivL+M8v)ur0v&zR*dX8v(gV6X*sb;kg7Ohc^r8vQ^%oDZkbS;(9sRLVcJQNHhsl{ND%vU0}id_(b<snrZH^>oF!peFqOqtXW&hQDr_su_l>@R+V@O1^#xZd=Zxs>-8r*jols4u@l)MUkHCy3O4OI(J%Fl*JDyco?g~9%KlwCGyA8(XTdl}@3JI*L=CluMzFD~ay#!%U1S{eZK;y2+wI7>C-~rq`d}w42H^au$<1T3u@E<^3BoxiK(wM<q48bJu5yYqzv_iMnvkO_K*q3kfGta=ODhi9Y#oAONz_eX3!u>jci=i0bPt!p+XQV(unFRhy{Nv`<jK+`P=ySTI<5f!m7*>?z3(<W@fZyv(z{ZnN{G^@ET1Q_Tfoxq`GlRv2S+G(%N~MAcXVF``lFBe-kvuzrWx-jMY3UyR7o?mAln%s*QrM&JfYM(aG(A2|Fl1tx3RJR;G>3H-U)VOw+|kyf#~rzg5q;Cc;WU#KEyzE2F_}|^?Y=P5TAD{}KsX&>{bl=gdv9W4hmRQ~8r*h(pIgj@KQ+T#dev{HkC?&iW_;LUgNyTbqAw8$8sfXC#JWy~-AG_?5UIx~`<YiFp6F<?8kTup3PC3Dj+&(DVY`W5m*hT6^I6`o_)ucELj~f=B>i$}OmVp;J#)V|0-GdRl{oJ5(JTgMdB2Gdq!6L&6%5xmPIaY|UtEdtITUU)C$J9-5Gt4g>~||*$W*!qF&X}o^_Bx)zv{PYUg3E1W`W|ks0*Q*h|V5#c_?`sMW`$2EDK;A2TbCzPO3%GFFh|8)IvQBZFs!XnFmAERWF%Bc~-FSg2j9>W3bU*HP(SKCv2Lk@@Tj!B>S*sl^JSbi8Tn1jtfX94KVv2HfQuVl+h>5uuXK>NC%}sz|2_ecIpCC)HT%15gk?A6%((O!==f1jOmjiuhJydBY6MjW<)9<sK-zxk)r~`fH}g4R#I;xi9Z~0nm^OOly>hIAW}PB>taA!@@(X&Mi&+%x`UrBAe@$xOTl+FwxK%xWtY*)O0?bNy^=y#3kR=(j1=5y<Zq4^m%r*NU5T@EvV<u9K*58NW2M$05#rt28i0c6;+3-Vf)U=I|A!Ul=?szA*l>XuXd8M%<@lRmJs}`;2FVh5a!N-Y=2d#gD;cUQuaQ={a<a0FD;{N0kr%(7PZeVZO-0egpXcYENOELx`d1yk(bc!0iKB=MR$WtRz}RVb#_EpL(R80}uqM8No^27>z$0vTs3Pz{s+B(~eByZA&jf)910ttRZk<)eYO=rX<XBLa)m<)~qUUnHCDevOBS-FrLESwPkz0-eo))Q!?d88yQ1AEK655kSUQe9vFNLr87n~kqJ^8pkrHRFBfd-TzHC`r(fnkuBAiV=jeG0%Sk5^0ad(rQ;1S<*)TR^k=|Ie-z^|Okb3R<WE?b52mbd5^T-l&u*kMf{(dFW8wFA_1~qFhhRW}#v~&oN!|1Zcy=%E0E=GcQh@**#vO@gO_4$M*S^lzI8cHHgdPvKLg+cb+%JVPjmvV7_f=Y)@PEkXL&qk6i;B3{M6RYIm%~bb~5XF=q|M%k1#&rdg*p;`FE4RP2-cPAu_L*sEXl+)B3Eu*UxO`^m+z>>!{t55Us{8av(9hNg(s1-pLr6N*7yJWhI&2>VTG1fVCe@tj`=m;rsrce7W@xET2kW!pruV<mXxJfVw$CgESNM)CBc_On@2hK*W2gv_>?NSg*v`u`*a6}TxfVf9UYQz2FFP2t&EjV;b2R@L-gTpT|CQsLc{=Sh06WBR<X_4x|iibg^CgriTBg1Dbr38PI}m#i_)m;qa-n^A=a_3*^G<(3IZ1X|r&zszvT*#37g+KI3YnsS5bjwg0nD>0nc`bzQQ{=%R+KPIB$uK+k;DTj%or2{c^)rcKdF+#|Iz^Oj=Nirs8brMdfA?@JlQ5h24*0M+hu*6KNkQ>TR;#V+6Aca^&>rgErxMd#RyW8SynC~|dxmP9hQ8suLCx$~H><FSKF^OkEqqFhu#-!|}?5jax*;F<nF=$ypv4PG(VXQ_+wq->+_7g^6^l#D)TZ=B0PVi++pfkaBJ}16E>?eo^JRV3tJOQvkFWaxc>w<UJm<lW%Ks_vB;2u#PNwnZ^1|Ao3UKF0FluJwnCB9&n*a@xZ4&Ri}TN@VsAYrz*^+n}A!P;Rai6y&PQE@7WMJLVDke2=tL&Pe;GL(?tEN9WSTh42p`})c2U8%#0&!t@fH+{)j2Ct7#7Pyf{*hlwOqsV}T=cQH`nVp;<N~FkvxZ(skjHt7LW`fxh)dA~})QfNe4rXHFOctrt;Ow{oxeXCITzK|{;ys`lc1OM*VJt3Z^o&(0>RA{Xo}1j!)pnq2vn+H+4O}Y}SATjT{Zi)~JtMkU_D51z-sZ(Z<bKX1SfEHs=%mSG!oJ9>yBV->MobcdDA+@aNlZ+p9l@wOM{yFG|Bo|!vg5}=I}K;oZwR21rMHo9nHVW|iT1)qz)L1elrZyoF{{#dtIttUR>)AZ^Z^)SMp&Subs9cVoPz36s~{M$#XFXec<n1tP-^R0kqLBgSN;9v6Il@PK`|bS{O4G;t4I5Yyt}To^aBgxatKlMu5<gEaf2oc`&btb`@aj1RCM8u;lGuhkGNLhk#~6(S?@1K@Og&@^XrCrXGcC$S4TtdLnlRVw4zqf5%9CBVuQMJe{$dU2uGnPngn;6$8>&_Fs+}V8WsaMp{fS<znb82v~9T(Gr8{eU!w~%<V<iFs+TGV0m0Iw19!ft{)I}HNVwBON?u&@k_?D#+_VX17*+Puf@UIM+{P@Op&I~HU8ne|u^21xlnMeRE&;QU2KjA#RFmkH3Y<ML5WNb}&G^zEx6_-g;`Tn8d)vwC36CjmJ9lZq!&Sm_D6@<we#a}C^ocG(_UE2GmMEk`@qSl~oCKk!YT*g`MP}q4bBoh-MgXY7BcVjF0bUbUwyNKfQOaD;)`~&i|LS8;jOIbLTud!Or~a=Bet@3oNV#}<n&ZudHj^v?XfPxak}mqw3qg^jC_vJ*3p}Hsi_;~Qg4shgc!K<DS7*1$_UJT8VHsLLT*5amIQA^ABYn8R@60ae#<1y&%W%4V;M9o7{T{sb+K*9IE;utYyZ%ILZ1Dn)ks5l8Eg6RyX6Q?hU!z^l&KVYgv)QySaqjGMEOEn?EF6*ek6#6?5;Z+gIC7<XIN^9Fm0`jW$W~m7zym*4Xg?s~@YRJQcvM7!EkvN+Ly-6}W%2JDLsNjjVF+lY($tC^BrW&>g^pAr&VJB%KpD`sY_;dzjidkHapC2#d8u9B{OdqF;b}#6fNd$C;OYt`*Tkdl>V#7I;SJ0Y)Fk4|{}3cHh~$yYhe)JBKlzaMw=FpGM9stMEpp|-R-D~$TE^fLD$N8hO5!txGSltKFx@`JvTWp;w4XQ9c&X3anwpsEIUQqnU2U($FsH9RlwQCwR=XdB10I3|^!|}p(XXibcjNLyto%bxpeyJ4P?43N6h!Z#wcs;&I|WcJl}ZSr&?WsO0i#Pa)F)5Wnih_7KBl1Y>9%EJ2mv{SO9gQIaYhz(B@m<(kw&F+F})-68LJEgDd4bkiIbE$B_m?#Ar^iZK$^RtR9@WX!Kkd*GuE{WkIRD6=r7eod1+^i%Y?SA?U{iT*=pUiJENY-A=_Fa#<B46kIGNOZ?(172Dq+Yt#KkWgO<=mL^~4j3z(tJuvRF=caqsE7v<-z2@4hC+ax-SZzX<YiBg6>vq2H0g@LS%uK=<nBrJ9ZM_ntFsr+#;61Iv*Q!E^QyAIh;p$gzX<1901XeX(0c^}XmfoBbOQY8d?M=8iNTcFaAQz@~((Bk;e&CC<{Wt`JEpWE%YI95ycy<}!4>#lVaRHoe_<StT#EO{Hv%qIe4MslTJ_N5hmg*2n^f3fXKi2ay~&PoDKAKhutlasH(%HEBBO037~dhf^h-Ll{c$a&vDc_#}-5mbevmu(iTm`h*-H_Gps-~=;4!ssvf7yQ$%;K|B}5P9zZ<ZO(#6yGf?AtII@c|9j$F4KOTJ}Lp+(WY28TPo1#GiK?jgO<~dR1#WwkyfF#$=JehLS;wCZnz@VWN|~yvFVVVf2R7p-J<o@0I%|yblvR0*Bm;#LO<~NrkjBP9e@Yus0grDn_)baI4Tk3)MCx~woT!YOeIh>C2xh$GMC3h=5lt^(LFX=9}rNW_X&&^A_3Xs1SQ?s{qbO)X$QPg@x-fPVAtfr>JsC9!E?8CT|9F-(xx!Dlel;~(L=qJ2EjX6z%KSAz3kpkZ%O$W{#E9%c$TW}GryvqMH>?hmW7JEMLC;<er;`djx@S3V91FmxK|<G|5UeOG;g7jFy2+e+N4R3n_(s_-Oz{z+7rZp>5Rdl6CwlH$GhH#U}3Ceh}@-d{8U%aQhj1B_4f)UjSjfMuE%EFvQ!OX)*R(b^p|X7TnegJ5JgUrpG5tJ9t7P;w}e%D4;aEVH|a1@ry~lwaP!UPE_#v)W4xbBA%gkPn5kGZSvp!Q>+3mn4D$=@J3`RmO!5KTu<|t%l4@w4h;60vx(IHpFewo!V)x(4npr-`Y!N+@^kgJbf2<u=yMJ_EvulVq1Dgl~kY80zSJ#oU9THUTO-F1{o}0ZZ$J1@6jCS(ucq*tYR2^^y_@jaW`^^aB+RR5N`$F6Xx~dmBEM*w|AL+*nb8q%5kxV?aYO8ZpPPer^%cWCeNa!g5_RQ7Wk^MgO#;`oxEug*8Z2R}1&o{eLOLT391P34x3mmL>3RDJg2dn8+&*ZX<w@p#ZniC@moSm|X4@hem8?g`1HAq|2q6FDk@lf&wQzJeN(a;I%6EXhd;P_tL-w}eZ5JkCV>P1oo1dB~DKo>#bPLzD#=_lX>sqR#m7X-!qBV6s_bEL14`eME7y%1Pw1D|4*B`lk2M+G4SAnJI;750xAv}>HFTo_NUbsg_nx|*a2{M$;>@Inpm$9g`HAk)(AE_Tq2YjZQyiHc(+QW3#;aqDeN`7YXImAMCMukYhfBxe!C)+KH;vS3p8ed;tdD#9P0fQr6-M@V>Y&3|NrzZ$s8p&<7Ja(5Ws5SF=Q#V3?N%9c~75Jw4;9-qB&rJ2*^HRC91X<&6cO;~QSz<UES!O8tY5->lk#qX*0$LS_um5STtiQq_&%jei5^goL28UKFhT;Y8OoZQ%(%`$gGDX0!D;9?avG8S_}pS@o+9tehhk?WA5Hj+D&6BBPK+UiRN1#)A0GOY<j7-36!>)tHFqpJ6DIDy8jGmdnuUg65=P&+;v^EV;jMQo!@5VZxe^}Z6_K0<j_ShgL&V)%liss`jhWo9@)AaG<Sye!iykNI_@r!gxE&XnEk&@^+K(+ssfxt6*-kXAHTK{{AN&TFZY?)nnzSQ#oiS`x10^oF3B=+H-aQydZ)+IZTP;gUYcrW<gS-+6k{BSLpecsM$xyy*#?5d1q-OAPY<cNuzvFjQQ)2`uPO&)%2T(0Xy@(ADmg!-4(`plVF{+lF(kTZ)i7HTBwqmsl{|zgZIp8#g#ghkpE;Te5Stc4wViCzx7vmL6De=wLEUkYJucmr81Z7%oxMo)Y!W9I_lo?c4OcvTg|}5WH}@Kon_?fI&wJHU@*4?-<jOT56Eg7LiXlx}{i<_ufD9gJ8BlYCOI2@|<#qa%LF>1H(#%eF`Ge{7t2QK<?MgGfos*U(hDiMaQt}e#%p292>Lc0-pH=MsVgAX!HkQ-e^Cy`D>%Gm>`p=rzz7jE;RGTW~0*-oEz}}6_~_2?Yj&rai;tz#SvQum;CR`!q1~xvAQvKKel3ZIbey(P!@<wbNal~mshcx-9DALt62T-2lElURje`xgNwevJ^!<ZKPD+r0+^(a#&EW_k2}g*Ht@XEJ0L>5N#n$h6kC>HDTR5Z=G>j*ZS5?zgxz4lNQs{8sDB`-t48~OzWgBTDCqkGqj^tfek!Mq2R4FVtof`|j47nJz6_|T8x#MFR{#S611o)?7=FWQC11zdTxrY@l*iGSy~PPxor)>Lmk?CHpCSb8qX;D6y(u^R>?{;H8#d+g5sS}eifnBG01<r??N&vMMYajD;E6La8=Oi*DK+AwcfW?8?=yy4XeDbTbDtA$)hHJhLgSBS>DqaG<x28de}8AH$CW91#MMh>i;u$#Di~3k>>)3Le2Bx=@PhAZ2u5<Nw$QU|wc-a2dCEHQ1`=;;FHNU2Wriu7tgWX*jjnM_fAX*DP27%oEtk?Iza+W}cr^l~Zx-oB2rpUYAc)KmOlXc)tAVtVi0K~33RDUVH$zD5;P1XRs;yZ75T^t2odAKX0;I^SRHO$!VyAD`^ZU6khjCf9L^DUCZMqC)@DX6E=JZW`ypGj{!$r@rFcQ-6V&Q>O{cG<_#t=xT+(v7~6@iYfn8~}-v!`gxF^OEi_f)9YM~V6j`VIDoAZjf?O9MM2k!Ua=e2Gdx!!DP_hx=5d6Fv$7#4d4)w8DVi8Lh9zE&GMbV1J!|Cu1}{p6~*1bFBMrZG4EiZ1}z;nBItt)FI9+LY3}1fJV;LiyZcS7lZDMTq(46M(GtV{yx=p)|m2pTm^@r-&niQs&ZV*bMN@Tpv)$c>Oq-F6}%Pkrq#LpUSpONpP#tntN@&4$_&-<SC6T^Jl+4Fo`vnST(kh{OVth2LSD+ZeJh_i`6E!R``l0?#d?7nVdB1LmxdHLRfeps7wZWM^30$;)!dZt+Y*dCg0sk2b5Jw4Ska|eG}+><!bAHQ6MzrDDTVy7w^7^z)UkJEA6X(bF?oT-y8M($tQU}_aBW?*MwXE!q8IK3Ylg2PiYcupNL-TrexgJ=X`isd2xWOI^yj#(6cG4zzt^HE{5}Nshn%0c6k<s`-hmfKLj;1Q%ne4RDpN>kA?D!%<xOM-uzzIown^)B>A6YD^a5<fC>rCpgkukgUh^Ih1IvW!0~&{Bx~E*UG~|b`M~mj`w{p^H>6n#UgVE#~7bQ)KG9fK3zxl&JB)Gp6)kCHby594m_~k0!JaGQZEJyi>9nbD37y0XvSTNP+Qj`rU>k`GX>9GamIq)#a1lEev{&-DY6Q#7xGtEpBDRwsHH|syux4DxwOxzV2mf!+OpbRL-K)IT&HOu=v1vw?e33bxZ0_P=3ySGac(pQ7Qb-ktTp_esDZc@X&;JT8dmgW1bHsa0Uxz9$T<Q12&efBCL9X6K0Z>do23&9J1uuC9G1M^f8zI<I3`O1FQ7H7-!h`dz2k*P({EVSDc8VMIbkrg(ec<t|bkC#ui6mZx<t(u&$!D{T*9W|SV(CcZJwnY(<^Cg&b9}%;BkPSlJ3|X*iw@%S#+uCi^@959Q*T*!DmV*{+ZH~y|37#q%vzbne2rLzi(;bHQDC6?WE>h{gAh^io5h9aNikM*~3@b<-R5+nXtAR#Ss;;4icAV%uw)$%D7nx~kreS-6wkU#n3~;8xQ<uuLVx6b-I;rUw-b}Pw87?f)9GT#O-%ufKg0N{a@D?l|HpB_~$J~+X=~^0H7h_u#CIOdQ2|pbjP=j9zk5K#QOK-+$X6Mc9u#Ohr$;(W1mq{};!rcc%g9sBLp=g%n$^3>TsAD_P)pec6?owjoWCn`n7pp8sBe;V<b!E##MZ7_bP3m@D8Cu>iLyL|FY&_6D6wC}w58)*c3i{2ty5(>d^_6@SQ&0=z8EaeoMk`%<G(=?#n7pxetbm3x$68hs@%$#nKJW|IK5~?p)$!n(G2NlXqqTmn^qmU*W8fD9&;kXRrgE2p56U7XrkrxL$uh31ffTF=MG{(r)}avDguJlT!E&f%Ynq3_YeW&iRw5J#C^$AX?pVj|HJX%iD*T~oqw=o!(7RDcC+%2myi%PrM%zvfd8D#RIet3XN$Xh|12vBidpfh_k!nv7Jl5q=|8Gy;AqLsbGw+Ocbc7em=1?lpNd|tJ$OIapgY37nQ~aF^sKZpbf{U=jIJ1MHz?DK*iW(ey6C%giHV|1<I&PRhvuPjdb<QK-V@6(m=N(vS7V{-mKCNE+U8&2|FI&S_!WU(iVT{vgqXvKuA?^aQWc%Z#^l6$ah@oxOORnWLL?|FMX9cNo&6j*GYeZ;<Uax58hXBSSh%aRbFwqbs5v~sX(2CX1@W^aI9N=u;MB?iVR)sa~%Y&X`ill+j`67?p-_7=o%rb|U8-beSTHioiW%R770={qr2`2=J$|!qN251SToA_|^X22zsvV$gMzZuNZdt{`jzvYx<Y5SCYVGOYkxL9t6LAE<kP6HcKuG%A<nQ$!71$fRJE4ZW1=qv1CPCN~!77c2);Bd0+R9`AqLH1si1zkb$v*|7oZf~jHAkw*e%Tl(g-ex@8r}j7M8%jGE{R-9958I?v3qL8P$|s1{4fN%lb_&cA0m3=%)#+j)oX2-i5|ae%a3Oh?+d6<ZCW?N2s|wjQAZorbEkN1B^N|T)hC>~N#k$U2cDSh^LlQnQ<ElX79>K38*cZ!cuvXr?hM=4Wb^Q=+THz=CEwYlckWC;C#?L?5CyqQb`*Yf%k+nDJa#yAwE<lpI=`?&g=w2x9qDl?mj2wOK<6oL#Ye**<JZw@Y9UEIeszgUvyY6aXCnWBPFB|_NUm|DiY)AIA?0yaw9NO<YN6T`7Ljd)RE{lA0DK&&%I|G?zyGLV5+L284=-nrT({N7-k7oPE+}L8_>NZ@TFzibUd{D0ryKnB-9lk1J(Knbti4Qt5WR(qJ$d1Q{)_^6Gd_dwQHc$v(o&fMMyygjR8VyXuDGijXstu0=A7K2i<Dcn-3`cC1#a_peC|Do~)!AOP-%gB~D1W*K$aM$Q<aK{=L|K{C<H1v=BHwhPNeRHGT>n9?8$`R${k~r|qjE6fesj8SzC>^#ky-xgoux@>yLkTQ%97vD+zCAV8a6h>VV+$G;@dU*3S+fF=1GeH7{V$uNgu6d==B*n35`hAE#=-EyQ{}b!$^CVPj(5S-Yj1jmBHu$&v=-5??Py`=4@NBg?PD0!b@2$V1|qYa49W91FC4@C`1TM+(+4vQ%b;i0o&pN3H-D@ujXPm5gvW_UDEYZ&nSmqYoKSKA$*4Ej5ofiO@O?q4TYyHGFp@fPOs<cP`r68VNgWq4$6m)t=#tDPwFCOKUlzW7cl^gp$CfuMcm}FOh)6lFE#|1T*vDV6P5m9;u}|M$`}}$DUfIx*MOWAFziaJT?B1hmmh*7Ge<4715~+W%}Ra-G=IM~o)uUQc=CUc0IXve2JsVtG%-lvGg7dF*F@MDY<eII9q4#(_V|(x;SXB;j$)5yuK3=Yh4lhAK3%A?KdLGO5KMc1$V&KwBkU16Wp5OAKb_|1W6~nDSJz;lP?J1EAOM#Dn?+y%Q1Rtw!PhmU+2W8R!UEZ%%c6A}lIy^>+3FG#rYH`!5yvjYO=QznQum^z-_;f<bognLHqV;Q5mjww1$sr5Vs_>*sABvRFg6#ee~M&{CHMB?vtA45>1|O54R*j4F!}4G)-=M8vT<ft?Uu|aXI@|<eP>g*je^4e(E#9H$nB@8?3U;ErQ;KKZFJ)L<}eQ{VK_<(`edQh9aHmC`)3U0e9rMCf*fhbE{-Gd0tFAxsm9k>0xQo~j>wcp=Re=d>-l(h0y5=udgKN|jh>g&(mkJ0mqpwu2gN7Dt@9HowG8m<B}IW#r~(fBT77_}9>A`TLA%#5>Y2yR1w-&LJ}$1Vu`#Rgh{e8)>?X$pKa4F(@>CHBmNV3@hVO0!n?GT#k{eh@4wmEKgX4%cU3L%b89;zL4+yqX2O-``b^@~Du&0O;i1I3O1Bf~@Nc=h?%~9qF;}h%IK(;$U@*1a>8-;jEVMseOUaUgGvz_|WGWPZSz5K8-bZCby7!!*&Bgg{`+$cD><O@3y{WA&@&g@|*SU(1tHVK-jCY&aJvY9myJ5{PnjI+z>Wc9|`%)I0}s=3fcNx|umx~#1jO*2I0!CJz!{hH_zK&t;H@EKyIIfsi(>?5g(fD+$|^+{arx2+HRq)akjcL<5flGpV@0#LOteh0A&3<QB;=c?8&{>1(LqGPqN02&4VVu?=-m4xej-ioipCumHGTVJFl_Nkpc{Gb9W<rKPq7~v$zK=0&sO&L1+FLd!7^P6Lalq{Qnifc@c)qxy90U9#uI#CXlE3$8*Sf_;W9nU9;R)MJ1gL<nfu|)FSkuyXJn18k^7|-$ppO8ALRm;G}#aGj|gCwTewQHO&{HGTnL-QLVh>ZzBt)}OJ?R*n4xYEZ;0T~c8FpXy?Nc^~z#YiKm6C^;`1kxtRrSS~Aef3ie9Bh|h|3C*cBW?G`GK7UL<yCXW02m;nBmav0Zd;nIuE)F%K><Fp<0;gBZr_}L6v#;;4VW&b1dbAkic6WQOAyo2ah?!lzuh^d>=6<BH1iRy%%0%1^KHh-jq}N>A_9Ii^g4cV3I&A?)fR!XXmX~!nHkbU6;t8$|66<%RQDtwv+O{y!FYv^8s5ImRnB2uE^mcl-NV?{+uARem&Sjikd^Gwb;SAW74Sf3i`0YZx-D<ob$Y7Nn9%4VQQN1_%AJ*#uxJ<Dt2cdx418Ak<No|$X_2xn>?=>9x!NmX_gcCsg|?4B5qj=jVaGhZ(|Cxc!vHouGKlroqXj(tNf{8{%Rqt$nFwj1O+!m%W}#D*KxVlou!u&QRNqgo3(70-TDaNZ1FjZ4_WPek>PU)ES8H3!_&^5lUQsHZ^MlD<<Rdve87cUwmSUIG-boq+5GE5acu1fo3)~!+N@tIUw8ih`b6^Y{L%WYpT4KS{FqKFCZ25J4XYkgFRRDDK8pq>U2^%}SDA%~D>OYGc-WfS&?ks~&9QQ-UtcfrqG&ZoPTRKeH9n`=M6O(LBZxHYjm33V1-)CMg7Z@cx5Ys>LQ%e+`J^qoE57wGyimNmgj0_l7c-vLj-Er?jAOw9X3$dFTQS?KyE?7~nwgr;7iIh6sib$Tre%z4;?<zg>^yT`gmVR?$bL%o2A%vuTfG=r`%`iknsjuI(Z6fE=-Vq7h%xA>uYa!hBj8V04K7D`8f$jMgnx2#|TcSMu$Rw7K%15!VWKg<L4Wb>S;6*?I#d*Yf5&{^#Pc@l@^37CdO((G7I6jXAxrW!ZBY#dWB84m^)K@xY8mT#r!Fu%QQy}_60ZB%JpXyv8?9Zz>yKQs3ELCX?Y|*_HV%3dPCFtZ^H0Mx(((~TMgI6{2&`&3vEgIg4O&i*qlYOcxsMi4MSa;}DKHv#BF3R-fgf)CdB2;`CeZ|S(2XjL@SW<DHm4JZswoWg6Xcn9cOJh2p6BcuxRTDnksL76_E4B9(RG}RJKm@QVp@=9%6;Ws#A`Ld-5hzyRMk}*3yy7z-IjSRTV+VJDlR(3Ej_Vk{w!DufGK@@jc%?)9$nx&3ywLaSKD<|Y;?h^I3@v??OG;nB386FXwXS^31~9sAMV)Q4eO6z!?&_;7@--zogp~`w2JHlLFV^Gj3=*`7!>1Zzl(NZ^nO}W@O3hj?;dXujc>|i0Z$#!F{+>v_y>(XMK3w{JMZl#*6?QnOwP7XdrHiTG<58?80UIx=Qz_SlI99<#YPD(TkL~VsDSxNy+R`yCu^ib<7~8xoFS)x1MMWPLs=cH`=g4t-lI>cZ58fDUI&y%$L`gBJtkfBy+4S_bD{q0qRhiAqaJs47WlFaZ043-N@UQHiOxLpuq>u2!EZYur_ymnx-Cbu1<%?+it9j5Ujg2V65#=g^Olp7|Abd#NjpCHr@W}Q8i_dfgmuft(%5iidSOztgtrgmyo^sIu7I^c(&cyz5aCE4I3kLgA(kCI-N{O}8yE#Pjmh7K+)j2sj8VFZfr^-0o5p=0q^F^*?9vmk?#c)+=60Qs-FvSCRcjvjHIhq5kfBah%sYaU=S*QjGu`W`0(0V73nF<+pzU{Pg<cwg0s?Pg{UAzy)AuhiFNgP7j(7Xu$B_N;M6tb<fZ>tIm*+FUa*mEh**L-}WJj9&usGq5#w}qxkvMLwhA3?v#tIAwm(;LpOB4fx?ddZMaoj+8u%9LHQXaMOFM1aA6c1~hTJg>^i4x1F-O~ckpT!bB8%^e+62=WlvmlC_xd-`GsjktQkysfFYo=-DA-yTi!V2{{?4G()QB{+cn=?^d=ZANxc$X{&gX#n{Ss%9p>L_kAdY5K=F3u4bZJ7(6@*j;&O!0^Jq(t}gjJ2>cw4w$)Sz)zY_g@ZZ<NBo?~HR^!<Pi3`a-GW_ZF_F=$>k$iXp8u1MGA;m?V{pd8ir(^Q2yxj8Q~|UG3NO+4Yb-gUiM_*Amjf!FAhOFaVhoN98G^(BJzaIUW-1RdkM^wvSmhBDP8?6!X8u;l>^kE@c68hnATsMFd(2R38+vpF#4Z~q?E29f!^OT@QAmU~XUqW5ZS(mUS8$Dzg$q&?2~@kY?(8DZZYPsP2n%uMSE{y?V#t{OIFz=REewX3^f?!G;3`0y&CA;MJ1^rdb95&qu3VibX!V=brE~i1RsGnAIDO26A-yo2(CCDKuiP=~^sQF}t<&2sirhh+w$jvsty8H_w)h}bwn!Q@uG3<g;gW|xvZ1Uk#J|l+;~NI+RPKUX{GqLiVZctM7wmKr#GZjvTLSBm9)HW{tZ9AUN8i0r(9@wRnp!*L7iG!X4VEa}c&HHpffWDOEh|ICP`Db8BVhv*4gI<@X6megjyz+4ZjxHu*+E2ZtHeJC{5A#o#SWrkC&{Jh?5CqnMR&fB{)sh6G&&QnDWQaY*bqwoc#plF<WL%<lZj`&kDWW&*b8=M?zT3$uJA{~Iphq-BMroX7-S-xf@%oIs*QhBBK)!SnvB)MdHkTE^?-?<2?2N`hk1sR*w`JQK98`FzV?`j7!a~}%VWFFE!M7qbRV`86%;@Nb@qcHUXWRH-9auK!B?dOic+iVJF>SRl&7q5<-G*&WGcaBK^Y1`Rm!$!Lk_HY3kfVv%TQ_xIL0y96%1>ca=Wz5dw)G4`Gf*(0NW<OgXsw%-?j5Npizk`$Lp%XaF*>Axw#DjU4iW8;gK>>H}P}<;?e%GgdF+v(`gw!Mgg%VydbxgDxSO4Zk3N=j#t7rI+{NorZWQ$>qaArdf^oT=qNv5ZttC`qpBH;yITMXm{u`1$K8M!W>@|wF8B>h!3h4NF_xs&Sdhc!4Eo0LLN?>C(8z2F%^`t85_h)2vfdR7`e0OYQ;IkDxE4MaJjK&saOUG~IVgrozMH`p%(C2yq;FHV3y^aH3AB%X5od?9kq1cjf`xU$dn=LHLx=XgN6u@ii(^4<72zhoEm`0dbI8IQRNpb8NDkqV?FJ`8Pl4zZ$FBBY269jAcsXGyo>fQ;%ujGR=~I#1w=%=3s32m5hX@}05Flt#uj1%6YXvacf*Wa827g-B9xXjo!K7)Ox=;+BUIzh_FN;UNZ1*n&nVbI~jp9TtD0r))b<*%-8Xo8W_{@D~{Zg@|5(mXD>ed(py)f<XBt>^cleoKDBFNR64?|yn6c*hIOIwM?&>&*(>unEm1WtX%$*Mqkd4*`hi+qe2rwy)aEJ<>NqkY7A==Ne(ZQP^X*d5|JlL~336eN%TBteL}yV}UYO(5G5rbG*6MK^!0BPo*@Ic?ldbe61_Sb>m-jZiJ($1?>2<GU;dWzuzIGj#}H^(;H>u<ApLi-*jFP521E$V)q&0|5iPnJZ7*^IwV3?}|iGK;@icIZOc(ksMjRv2AbfC3h?h3d2++V(Cm`VehaUdl!=Y9Ct>|`y4kT7ao;;j>us$dE#$9=2TN*2>FTWyTXU<Y+zD!Ts~|?O>lqmxRmcSDUYB{PO>U}s}@R+tZ<4}9>&e@cQBog3Gy9WhSR!DX{O0ACPNDK%Evx(p1Vn4O=27q@u));oI1nS*l7>TJ`wOS1vjRp=SfGVI}+W^6uriCbMj_^zX>SpXgE%p5kxTCkm(^PbFo!w%w?f8^UK72b`cbI&<$zFf~^P)gCJ7}{b`ljY)M)Or)KpK4CFV2m(vl52FYRzgrfoM?*}xNXMvC-w7!e9Vjh5X{{8|5sZ^yQPvbqeo~aOeIpD;Qlz>>>p>iszew`d@BXJc8BB=8+lr!_>ph-TVt4R_Z*AWkN5>U2^D6ScuWZ`dKt7Y{Yq1m7mZl5O8@5LZmU`1Mkx{a<F0fHg^<2wp6@oVW@l{ysNn+Aae=>9THsX+7Vt1-pT-n(wUc#4`rmGo7vWg-_m%~@BIQr2fTN{|8x@;5^{_zoXy3{$hG@dJoUMj*Lw)Ex^=V+G-^UssJtRp%Nj-8W|)<kd}Cp`gL_AUc*~9%{xxBXa>z?a{I!p>RX(11w<pmcQHlr|smGs|AL82Ydi02b1(f#QlM)M{eYt{h^M*7Ma*K#gSna-wX{be>;^5DK{p;ROa->I-jl3#GEe$-@eNj_Bo^u7Sel3winED3t~4AU`?skLcIzPUIFSXTZVz~8@hGTf}x7}$-+JDlgMuGOE3nG<y&1f+i{7IDKkw4Sab^MuSihqcPG7|C6hG%ge;4S4|FLO(U>Zb&nrZ0JK4gT86`Om;!}f-KdhsrYD$>H!N7P{D%xUn-iF;V7dW<h>lwQcRvj{LlXFQIu8Ohsz-9mIsb~-{sp%e8^j1t<pMq~Xn4Z-Y?$)f83<r9Bi78m~miU$2Jz`pwJCK_N5I8Q0MsunLY!eu#9qr`6TV`hKhB&XQl_`_#Iox>Lw#;Ow{s7{^Q*R@<W|@AGbsL%O)ksVoOs=I^$J@;_>wtDJkb_aA>Y`;VT(6YBHwLybk(G!34qYH1C1|-qwH|ftFpN}H<PL{(QZwrWZUgwInME^{afehh(X!n<!dw;RdiaU@mrsoX=7glqI#8@$|10NyN*eQh6Z^k*<Z8cT1TfO%fMmwOZ#L-Et$Lv*Rm;Qr)SAa02w~UzU30qR)Ms!@C|`qd<VoAj{#}$sswb#_x|~x91XIY4ey3!ilpwi;7RLoX!6PMh$x`8)do$((tby-WWQu9CmmFh}$uUQ?uN{IYSW!5|_$-#@=E(m5pF{==6$5!ty+;q~YQl~Pz|=+r9*GOa(kJXHU0eT;4}aIrSxdfr{}OibI!Qh&t0^|m8+O%-K_PAfnH7nRgq)>)qPyEH#aWlwe}Vf<+w#~MuGLLMlI#pE-LdPVaq*SkA7(e@fCxZ|9yRF)vem%VHVy7vpRTN$nRA=JPY9ZEtLwX=3BLOhqaC1C>ryI>TidDy%=JO*UA5vo)QBNWEAeI%?{%aa3>{KKQatREpj<T;WT;7=Bmyl1Ny%uf%5Zila##zQvX7wK)m`E9sumk&K)=1bn}L%Nwp^&n8h815RMhuIeeT6W^7#eIxGwAUISU~BrA&y*S&-}Clwx;^tdrLz9*PVFG?>4y2DwnjziWHEWhIKy9t$f&UrazaM()k%io|*8hl~Fk?dLPRvM*{XOA++x-j>;X{rpG#RZ-wrfVjY*99XzSDuDodS_7m?X~*?N&4e||Fj?XTYN?nRnk5vf-wZ7N`MaZ8YTFCUnV&Ta2(@O~r?&LmB%kOKaWuk>waw6$wan_ycR2PPv25GNNYUbWZ$w&%hs$3pO^4q<0%8-lSR(^<<DhNGsvP-N_o3BH8u$Q_lVbagdT{Ih*TJ=b>N+tc|LmlA5}s^5moK;Z@*V;$3j-ONe_^|#SU*Qg1R4%wtwMU_dOPV<D}Zyvn@A*q)TpGG9N<F$0z<VtqyVumP}#KO%~xT(F1hT4v?+GaGun)o(=K{SzRXT)?VR};!%bW`Th*wkk4an1SmfDi2@C6NHR!bMU|-<<V99wjnh>elvKZjkz@?>8Q_st}&gi#Q018**D_UEb&(g^Xd^VL`ZEyT?*d>~<$QA(dy;R+Bd~UG|ePqGBUF@xn-Comr%~xUax1QhFt#NHc`9I}VLwe?-tV@BmW4FE*Trfmnf(cT%pI|^_L45`tR5{e$gJa<r7t&8aRw_p5vch<6^3_D>0k_doe-iqn)==~Wm$$*WWhR&htfN)l%+!mr9tEQMuu;$^n0lR!Yt%QnhDE`LmymXqJY;V{b>Xz0!3&@b*<@&#;C4RXf-CE$R~LUDFnIld?V3z|FXm;+9Xq_qk03&CYD@pOpb-6$Q_?+Xf=7x$C7Ak>m?jDh4bR5nzL~^jk!AVzt^)bZmG*>6WH{aV%sdLeGAGfE0?$fEap_OBXo@E8*)@##+syUztcl$OFex!+%ZoI%3F;Ih)Erm()8njA8(QBUd!jq2(1>?fzY{trw?>$l)=x--#iIhGAL<Sja2QRBS48MWSMgNbmH@iEbT2JXg1w<}U&Jw;mOVE-K)+07_A%6^o8KNNLK_Jb`7fYwvk#4QzG)Q9T!Niv;jso*_!Y2QWJaoeCn?)ku}QqEM$WgK8ITRczlo_zNI`TNX?Zu{DzHe8?Fb@g7vKSSMHhF8rMCdI!twCC^&Z{wU<mgx!OSTAgK!M(Kw-gbWFDv?5kB;S4cgIGqU<eGG`xn_TvX|aE33VJF;**KNwoNSg&oazQN+iHB!5x*fqRM)S0Wb9(x3kPdw&@}+*w07;d|z+Dw*KW2bm01e8TE!qM4%%v7tE#4_ZTuVe4jgCzvn)m-22}>h{C9vK~PPCR=}-oaB%ZLbk>GzDy|&y&-<+xx5yI7=oyQRx6h;A<Z1xsLUPZspFT^t~_;;PBjVuGsRvaL7R(j5Og~P?^N}1cOXt4STv^-XtE+<18P+O4AigmeoaEIR&08;R4PG>#@}{;psapC*Nx!rOZ!VJ+z(Qso18_(uT%2mGW1d|1QLmFmmykO5^cmPbIk`7Byc0n({I(K;Qt~lVO{R(Ar}*Wo6O#3ktdrpqg#B>J&GP2SwO%MSs0~c>%L3n($6SLuC}omu3U~9anyz-x~K!fPW|SEkBWdY6x{KLmAb`=?F0E%U$}QLxFxcUP@Dr!-4B*h<wUon!$`ggj1_j+6_zwoH@z)(fQLiDg}+}VqW?%oI8-=>WU3X}H>^Ufk!h$E>ZPtkSw2UlwFMXKn{{fAajAiuKC3epODvUQF;xlFU+x<~u$5^84#=pR!xnnN3BQs7#}q6Q4sV2vvC6~`U6p(SGbmuHJpiOl{FFri1CO~;o(DPn3fu}>y$acjL~LF;@v{D)aC>+tvIy|C%2+Pcid#+*L-7q^?JG3$m@D^#V}3@T08fpGaf_OvcY&Es0T~T+xu1yLg~Y*AP}K_;tiqFdh-zbaqM8gEvGAr}yxw`CW0k6Ck%$NYlM%<THh+ZZJf=qv(uO3ekc0$h!p}y)V)2p=U?k)S{jn$%m4Ts!4!hn?%FVS7U+Dmaa!?-yB^W@qi0zDMx3XJyudawWl`W01tW%w%^WN$g|M6lAwlN0&)L+4f@S7>*Da!#XVI4Cg`!<N8*Dtd(<CVUcSD`qIcTRzUVJ2z>;_9-HBTDRoU|^Lsh7)BK)zdA{=Bep7)i>>7AkJ$B%?>O9d+nVcO8DMwQrUv&T~Ee980N{smSN9@F^L+3Sd8Pg)Fec@HnItFej1c3FHsPr)(N(g3?m1oO~N_<{Tp#as8W86`MIisfZ1NqXYG-FM6aVnqkH6UOCcg^8&J*0XofWX$&90f0q7)E>TTq~-db!!0qt_nc|9g-(3JUDL^Ush6Q7jbQp))lB)+v-(h!iig!VgN<_)-#jD`>E$)`^&F*`OZtp^`T>S3E9SY3Y5sk0Z5*Uu_y><ZHwnz_%ckf*r!drVWIFI<&@ALXA%!jg!apt!LnofWL2%nJ2C+?0xVXvFK`$I15G{o&OEVrK)PsKhAHTelyWu2N#$RL>zH(IJM128zZTmtHv+acjPQwTocpz$2tKyEllHRHxJ?xtNYkK-46G($tXBx{LK(qRH2`e4JI112`x&cG4v;$xRD(^(4s*ggs#v^B99cRFaAql3>A$pYp|YUmKFjWuuYP0{9D`Z2MMZ7$Dp(%z8Z}V#ypCq!4lHn^^5r7wQvC6;0s_{YG$oq^ex?)}j2i&6w~5wA+XnSAKeni)+A<DORkiKS_j!{?gMbdLOi<xo=AGS)we)&^VsZq=uHFr)Jw~RQ)te`sEMj27|aLR!4ei8em0He!6%*sF|(4B#Cnd+2X#F$yx&5RV9{!u%%6T4JtZm?D41EYjUhU%#`1zghX4-Q~XfK7zr<Z_>{6WkA_#w&X08f$s4MQ$;tJG9%Fe(fa0h98bHlQ@jl`L=FQ>>noL~W*{PYr{W*4tl}bUpNf2_D&UBB9mL2_eDPA?wOq?4X+XlGjM<>Ywg~E=&ve>k89hzjMb<6g)cfx%<ST}|-VNWB<XIImR-bK4g6x+ss^wxxgMEju&bhp1qE^K`Wx*HeGY@a0<QTf<~OK?-@+c>`9K{&o_dv77F@Yk)^=>X`5LF67_RUmE&6y4~0y4*vFv6i(Jja4Irso^Dhc5${DM_&=QHhFH?7$UAJAzqe5VW#timt+<6*?;QTvA!)OWQ2s!(RQAAeeKT4HAiKGuPA}4r$i7wP{wblFJI7dX|S%+EMzCnfwM8B5QeQ7$`<p=9Jc-yD>LXIjW5CE>qFT)#RoOwc<7(E_#=lEO@oQ|wqu&L3No2x0(g#YA}XU{uOK$kSZumpdug@6FjOMn1BYTyBt{dH8Tfc5MDTH$d!h?_w15U9g_2hNhtqpMgg+mODAk2XVxce^iLA;2rQD)jQb_ca?qN9Q4KKC=Q1csdj~X;dTWdfJrU=C{jK&LaRfO*|MXyq(ZsI!}V3ipxVtG2KPF{;J4ip8~n90FNx{+?)Cs{Wu<O;b9y;0x*9Y(y+H+fa1#TqUo6KNG4y&}}_zpo+1_(*XSPkWuD+naYrE+){U3eA(m*4A37$v}sP0sO;H6>>xoEYVyVO2(FG)`5$B*OzG1pVHJzU@7GmSPtu#iwt~lzyM%=lHeEs_)SJq+@~#*pTk)bjf9!Vmq&ZrM{<~@uEh8?M5T#d{f`I@-vYn<0++7qDOAp(a<q{~@ahYZ*#nf@NM%#7z~gIzUzOle$0lJ9h~uPI^Dw&<1i0r63VmLzSe=7_^_R=NW6D|Xm4d2JrU8v$Jq%`$ByP*MQ;IK|`{M0IDNTcn)H|2~(7P=mNHkiQSx1KqyO~%B6_BR@twm+^fsDjZu47X0nNSv?QISi_phsWL=!4FvtKhoWbn@dsglrp@=>ScCHBN*!)V;{%<6hm%(tX5MJyW*#90?-mjIM80Mh7D1>ie(=ztpm@TlCGc5ob!e?1+_5#^v!fgCpFHU0@@Ph^QqzQ$;goJxyP}N&K!$z@)~Yz}?A}L+Dyl@2gVQ&2D#_4t)8EijxiXRtTC4<;h$B6C26;XVKR@r>RH5N5@O0K`=6WNtt8wKu_Db!5n;$9xaPN)OUA`a;OAX;||L3WhcFR?xk=6bIn&%ZkmRxPDU(6f-ttQ^3l~HKjH0SsAPn&<QQ^xL&&Q+mh;#EYf)}`S0I~j_lSR@`A|z1A)CL=A`tubMp(b&5!hE~y;*Z%?jpOaU4SZl)-vviZt0PiWleN}oqJ}#-5|A;^pV6nFSl5VJ(Jtv(z!75f*vlJu<`&I+9^&#xQUp>S0Mf4NA!m%RZUo%0*gP5V{!K)=SldS4ywAnYq&QcZ`n<&5C~*tBDVWUGlMmvNG)X#)9&n{$<1c}l$C!etn}2T_PNZqq2(k?mVyRmy%A-7U^So9wo>FTG7cXjN?-sDf+r~2RkG;*8u8%C_n{lQw$=PvpV@iy=lLm#04Zw+V^`%TNM(BW0;nP{8WBC$49u_DY8g)HSGS?3dlcnmrI4UMUsdNd^#&A(QXds**IJFy^7u>;g2P(f;Sw|dj|0uoqc;Ed#WGXcSavB8oNjtvu3t6#o-X6}DE43-EPTAui9~)U?9Uh>ld&N1IGQ7B2{x1WNN029>nLYtkeNq+R6~#Mi;@*#nTuW!P{V+iGbuZ~pSlF6gj$rzgEDIC(lZEQj`*pt_%XASz-$UIWQ@vi@~!eBUB0{i%oX`o&9fv%v#r|EfHuq!->o?PC=Ix=b~SL7f#7WEsuRd)j_Syr_$f3z;jJ@mTAuTOs-wcd)BAno4F#qN1$+#3%CVAtWVpfChQU>&3FKiU!tuq-0;lYMm%sr9`ivw8zuIYJQu`WAl&$F7qS7$c!i1#-LB;AnivFvPR>Mn5f}s}4u^h<xq|*Y}A{>y5QfbW`5>QR_{eYmK3CT9hIG5SpnRZ5*3I$T)iWp;w$7j#$BSxserj2vKpzop0+cJ?}m{Me`^N~x2(oPLpl15=b<KmpU!VUtJ##M2!HXE+UO2nt)PeJh-$!|uo6>DiJ;2@Xu)LgZ!9;%ZM6z#O!9?Jy}7n$F<h*+USiuFYtI(v5Q8=lL213~6d(GwM@k<)<n(%At`%gXtCDdBqTvP8W`_bXzUbY3mig)O?fka2s_==s^>KrToffncS}w#=9tJ1gRK$<O!a(edo3TnMKu@4|O_V5FQ5wD}{sh(?)9Kn%{Wh<e-8P@JT?41!4HisO3F+0qmpiye$H+VL848Ql2hl$MtA(Lf8ThsY<K84HHd@`uCDQ_Au%K(F1t6R0O%K&{F+qX$R?%oB`@;;$9aOHiv2^@3S5b*o+KnTcE!4Z!7Gy|^c4-`>N~!T#)|p<u7q_h8rDlWORU^o5|&07ZO@7m-0J(3Yh&w`WR}N_-HIO<GENt=7cY7d^8CsXdsHf+C1cv>Wga5D5s+Mmt$O6byx1iIz4Jq8-fEWQL#7K<6`)0m<0+Z2LgSCFtoae`Fu;yLS-7rkos(z71^Xd4rZ~<B@g`K9f#`u#0#pbM6>n-M(Nckj2-54y~G?R5+U3V1NxWCn<M#i_OJXK@K;3Ib0yA0?CVwpjyM^4F`t-{k`C}*zpbOWC#gBgP_8@m8>K^`hSRNr6hO66eQe-d^_%C;#4@9uo5{%W&pn^1LG(!XTV~}rWG^^;~?0B@yn+sgvse3lj3za53%Z)&vTf6ZmE`ZXefgbP{NK`7q3k0#os5)S~eAzDO^D*(&|oqc@F?U2Qr=37+!9|`k<NbJv4+{oRO*WsGvwCHPfV}3ffmiV~2dSb6h2A9{v!#TClmefw+gJ8LYE+NQ0GWIpi?$p(8a2Z<j~g_)tPncUM)%!UZiPXwhuNHVmW~^5kSA4au$~sEUbf=thGikd1u^ZOn;c2quv)U-W<|5=jf3)l9k^hXA&vcP${1+Y}J#4FKFtDr&S3b?)qTf@Q4y!$cQf4o&LPCcArQ<o6~D4+#Q<fPsQ+0A&Db0PZ(e;TT5U6WNhFr0ErVt%!xWp-?C~7YYH;a+I2u-RLb%wd&nUGRg2_(aX0|Rc0l{leiZbqw4+Ck}`-DHFn8XYGv_tven7f1JUQG{upDfVtyT|btg}(SgVPL@k*6J@<*GurIC{7GqbuF-(qc~mcGT}#_`@OnkahxQnk*v_HjTf7}%Ie66D@Tx*m>c%2;M*n>H2QyFbnBHLBt>n5ypm7W$Z`eTOi`*!`E9Mk_QtO_^VR>h4q3R7|6)y!Ivb{~DK;Y;#n;O$u{jh_i~uMq^0suQ4Uz%umyp2D8v$ze%mh@5MVIgb-sX-lJF`q!U&~q}3~v+*$7UVwUx@vBP@LqpUYktv1uQZF4V-keQ6bGyl5PAeSC~9ED2x9%V%df}>6V1vLitZJVAq?A<s89zEL=3mT#?S6|R0UhuP#PA15NJM93r?^B=-5EQ(`!X+W#(gc@+284r}!F^%sdwhIU`5yQ!8mmoTxiN#ol~=x`lWM-O_Y{u@<C&5@9LV8tF4Hu+4<b2vYtriTOT2Tu#4>~A=@|01y^~6Xy}UDgHlws>R<tCZl~kYTd?hPDD_OH*icp4<jfy~Mhge}B>BmL}Zec|E9!|};hSWSPD}gvv4_J$hR7rsuM3gw9SWggAPzu{o9@cB&%LD4}CSz4%92g7S9ad88p+b)!84y2`A7P>6=Pvs}6u@aD_ra@rJF5zHyd|fxp1Z#zHDWJDL}VTcx6{nXoU$;NpA?8LFh@85({b{co(Rbf3RUJ#6wFmJp@H;g5aJu4fatn90yNt8<K;cc8=@P0qFJN2o!&WQphVj<Y)no6v8gCEL$&jvD!qNOcvGrZZ^ewK1!V7(!pKJP*#;Z&F7N|5gOr=tgerIu;Y8`GKZ%i|h&9{ITUWOTXwQ0i8K*tMRx6Tt_y<U-Vfk=Q{@Wxlv0;(LZDo9~;4zFatNzIP0fJa5!|Lp4*ag*G6C@_CHVf2m+rn?S8eokYE3cj0b|b9c<<8FwiROcu_3u6(z@Q^8!aJb6?&wtYuGc`sYqVztiA+STy|dZwvOlEZ5sbhDcn3LpJj5FXxx6jaF7a4@2c4q^`Pkkoz5{{pj4I~nI%H|l%4!lmkYMWEnLDYJdz>Li>}vT3QCBB7c_Kxn*xY!SgrjVXq<n%)*~+%%Hw4%~X}Qi=|G9<+KbhdHW&oUi?Dki`uHU1vE5~7Wq{KmWHcOW<JbZwGtWbaK6H54HOp%!|plv?E?XS?m_IEE=fC&}C?!iQwZ6r6w-BTi}u5310RsVK3)8bB9A<3ez(B&m5{>X`nHx+>VZxQ4mu|5|wPmykJW2?^FAeoC4(!I-RroZBmSNZdGk^2@g@$y`PM}2!Ly0Qz49(B>)k-On2MRj?+w%&B4RNp~e?`zNzFw_E3*DgBPX~aBHdyaOfN^R!DdMVkG{S_bZi<QC{%r)A_LDeX5KZI+fCu+1Su4q5p6ewJG($#3)N+AtF_e5N<cSBF+TXRv-DabRhbaj<oCj*K8P;(WwI1vQu8eN>>+u)6;istnAC1)T`n#dl$bj)}y{Zj5dAQoOwP=WqO+W%phdPbA%jce4rB~ia)$}qM0&XrnJ$NHuNz6Yd5)z<@t`S!x&-DBw8B&I~;Pj`6Gbr&60=TqHi<dLy_-i9|3>Hq$vlL;hhq6LlnjbAl)WLl$0aA>JL4&riw1f$j?_!4t(Ro@h?^WG0Jb@{kJDjS=n#<*3*t0*91;$5_<RSu&1og@VlQW+M=XxRlCo};oiq`6RguxsNrol7(Ylfn%LdnwIXtKcNYMs96kzq815$}xI?I>qkV{U9&Br#nrz#J)_K*4E(MJutb|YjsHY?^}@HF3hW%kLES|jGBfX*rX5nxcfJa<xELIL7R$1Ju+m!I9Zhwbd}8w=%G^=STzBNq=Q@p+Vv5<+ad%)swn~izG;_7yW4Y9yJLmYnD~4}h{2g>Qf~mfb8vud1hULQfOJI7L1&fl)$B>PyR1I71uE4gg*pbJ03f%CSjSTQ*HE0mMs_hAB*VFcY-n}lH%#g-oe7`2tnIqVujm1E|HF8iMAmnJ?cZ)hc4fASgk-a<#YK$C(CFOh5=xFY=nRbmOiMZYh(M`hDQ$KHtng;A1*4n<wwa;ef{1Igp@{Y3&>N1+uoAvb76)^_GjPJO2Km~rej6B1nv4h(4?!#eCHqpa{eXM}RH9FrytomMFIlEV6I+l;2gDM`f!H5k>|2%4hVht#>U71<cdoWnRfe%(w^|ai&7E^3Y&G9Wy}}WUuWv9EW$~KkpZP^Y31)yoFKk_Sl4;Hk?&*=PwF6H1g^1pdzA_{2b48sprMDFKI?Bt~4<+Qaobwh~)6l9+eEl0*uFel5EsBFqRjxmgWo^q`c1aekj;K&{ujM~qX;n^>zMW^tM+^1VUk^noWwNmQi9u&#Vg!ZpLYcP*^fy<P0jc?MSj626hsYZoec%of2qPugTFR{h8!vxgZ%e~k0Enl`UMcjuWMn>8aaq8w)G7Z4^5HE90I1vqakn6v<6ix<4s`GLhWE3W4Eis0cCiA{m12-LLN=9!1S#qb^oQgP*7qQpvX%vEAwNKAi*R=9!-8`397*ucTOks4K@kHBpuw5fggDFnO2G&}L*Vm!@s?xhCA?JXN3vEU%>@_$nXn&yS*PGxt4ueoB08jE(dryvk>&(mz+{X@McPQp2F>?jgq1q8iH(`$XjX(Ap8ad`m`Gpm`TG&2VN2@sZ6ixH+!_4x1IjjKx-o6q!kd&7o|E1oB5=pB1`4M(+z^}K<s1~N8w`I9fBWXrg=P@U0n1k`7xG$E%o;ZI)sYwAwzkoc3vq}6VYfPEW7{#)o^3Q|iIv%>4GtiZ-3+^jdyOl`m*Ws@^3}D(I#K?J1p)=fyh(zCf{NK4=R#X+hm@lCh|nqgUiEHOWsjV-Bkj;X&ML#%6@JP4v$cE$(MF}lfAisyH&#pH^}tjrdW29_&#ozpItdxz=i#e^pYVVRKhjbFqeLV!gwrrKKU$8Q;Bs<3^Y2qWSpVR}nP-KqmIiV%tu{Bw62(ZSf$<M_>nb$RzlJZm1}41+=Jo2Ae?UKDcrvUT;3hO&E%?>_iSFFm$p)x^k@rqA9PhL-+!<JYbZdzDRI^ohGS6It)iO<4p7V2pB1a7-mVl#~M%GDOnlY6NO*yxTV_L0i)m07D*WOY81$#T$1Olo`cCm2Ivrt3Bwk*exniz_3Tv`45i}VDo;Ixd<Zm`meNO7T2iU6<+4!5P6N)MBwRL<ycq?^8&e68o7WFFQwZWi<@P&WHHgc8@1FeZp=r6Q=m&`=osu6N>k9Jd!|)*Pf;Uf$xo>jb`&K|}6>z(Zgy<kIO0)d|Ut{3)3mG^Q)@<3+W{l1v%?a(-l1pIDWRRp9Txz{+qiZ$-khncKq!#+t5pxKUZ#uUODj7kBC6j>w7SoHutqJ;F5zkZB8KL~62R^uAsqRTs_%vB_GtQtQqEchGb*G_kkq-NpHj6L!^?m2`anM!?C=I9wjF-cuG~q5V->_F^Mdzt@d$ARQw3ocd&taQ|UK>e3HAJ+Om_ScbB_CL)fL6KAmoib&1FGxD+R?;V;C8GfM^tH9|(cCx4_&jv^+1PTg}c-PJa*-AiM(o+@6fu_6zHoMB_Y0c!R{9y}<`IxxWIo35SM?;G0e3V7vN%*ViMDGlS6uo`Ak(gg|+MA_t=n5(!KPmk_K22=b+m~w=N9&_<KX$^iZ%~30T!Xg8-fIyN;<SO{sdxSdL6X8zn*=fxWGl|^G+B@<ZWIwD2iy6+Sp%$EsDDraeNnQSW`oGKofcwTSgKp3(@pCOR7c{!a5ujH;pmx{XB!U=;#HKOH*`d)=XfD3!I6O9<p8@7`z*OqieB+T{UE>aHv$+$kdDC8cEWJSu<Zn(ubg>c)M69pwP-)w7@>n)AJAtS7b!Rz`}y`_4Q~4ID54Yv`TA8-z<RYUcFtv4(<a!na<yNe6ka2t1&HsEL0RwUFFi>tWIz5V1E%n!0PTj+E9f>dl*F4ZI+cT2O4xMIHqqHaJex{=?_b!BQ>F6{>C$|+)nL#xVw!3Nla*B!dNB{R6iQWw3Vl9ehRrb@VOYCpylsTuKuoaF!Q0a%oiKGP)aS6TXd%X!A<|LD5)2g~=Y`K&Y;bzu%M7rr+{iNxpw1wMD8?v0RQTp;=PZng|9^T!<+L?4#o&UX_2GummPK)qzFZx6P9&9wUo|x3$$~?5U*#UE!EU4Sg&0WXIezisj_WVUIaE43chtK8gK}|J_8!|sOg}jV#Ie{_@5c$=BH{Y9MH@u{())uREeldjECt|=qz;HNmvOgW<PBhW%?+3h;561Ci(y+C#1!D;Zd6|3tbl)M3PZEAy}%@GVQA^sA*u}^vD$hc7^&FMv_PNk*Kz+BFr+jGY#9*o)%X225C3GR+3=#Y!Ji@)jYj?_%J@Sy-J>*zjdarU#72v6B5Jt1+r$J8?(1WZg1l&s67hMrD*e<VPfh3I^G`FxR(AwX_ZwViNy-x7sW+h(f434ww+tx~ph~T0n9CgVthV~AuJp=D`0k<)e2JeofmqvIz4?mV>*YfEzJohbxhFdCTQ+#Mb`k!cs@;HF9pzIF6C2^hBB&b&xsqdTiP!%XCr|a&p&taP;NeGwyPNmv_K9`_&Rb!C-|pMcFK>YlvYHczHs@-pxr#3x_RhFYq<lt=xF%53u=~A&-(j|o8vSrcYV4xH5RBex4|4x0wi>>%?sEg3F(=1b{dn7VlK5L+?}zVsec$|P9Um7`vW&|sLB8k=;({5?t?wHi6gXi{r_)@YYg*?-UsZW*h$H3kCsBu%cXqqjW0Aj%+DIUV1{_!H#P(=aSvT-GMfSWKVLrua8-$5cRRG|q`jL4PraKrO$OIf~hLY<`ECYI7-rL}c-zN6(&)(ILlzw{W@MF1xg26BD&2kUC9nn%buXPcRxmmjj_D@I73qJOkRwXa`R281qOdbQ+fTO_c8L}>AmN&vsruJgGSZSe($=xm!5?+EMf^ILS&#MHbskfqlwj;0LRt#GsJn=}xV(a-h{D>{TqiA|U<PkcNRWMnJK}mBWY7O&=o&3LsH?vZqVrWjaUsq^Q{Uys=QRD7G8HqxY3&!Z>_$D`nR3g|I32Ls>np~)RKF~#7LDB*Nt!aqdJA)@{K#)aSr%h(kRGcyeGAy3Pzm8S##6BmyfNnDLub)_jh)PwkIaY)a^3*<JLrK%wDtFh*1Q=8&jK93=k!;n>SK3DLN=;tg$cecA|6r23$Ev)#Thj?@Kv?apd&wyp<VCg5>#2}_(yiN{xa{E&yN3`Bo=@oo9!AMkW}0e!sMPdT<#{KXr2%RR<G(k_haa<JWEaf*z-ZtO(=F(2P+_Ci!N@%PM<;ba%Y#0JTwHCo|H7IkbNA3CsF;}WoG$!*WXh1cEsW$Mm1DV)Zy8a?j1pNcsN7q^{6(2-M@58&!0{S-uIn2>`;VmMqyiTrWmoMk0D2S@Eu^Od>ONIAKmbdK)B!xlFW6o7x7aTLSmV7XYJh!VzeSb-ujGI$Y~;a_s;Y9!W01Yuc0#+9GNqJK<d-}9q1y%N|A*Iy5LN?H133e$xf(n;s7tvOTA$Nvo49g`lP1eIvP3E_z1xt9G#xd}CNk;I_B+Uo)7w?;m5YS54J1a5+K~{LifgE&eEvz)Y!Du?ZL~>HBzhwi>kf*bN&o8!0;sB7vY+b0Uf*A7w@p*@9P;%hKCP?XyGjIV90rSmh|%oLoUNo*QbNMgdvURJ!Gw5<*F?Wp_;`yctk!QU_{}W-u?0*0B&}1oTffC){q|xSIc9k5djFo(o~q8UO|_jj#@uG>c0!JPf)baooBVpdyRa&Vh=u;uXNT=<Au1E7$ux1_D2i%b5Q75Bjxa4U#plYQNZnu(GQbQJFi=~lE%bKU+V%5myZ-z&^eyeKKS_Gcc+5yp^2dDtW5#pE(wq7j;AM3bT%3ANU4!Amkj(&v2vp&MldbX|-85weT`+nm*!)HiNH(QBRSE&b3+s?M1U`Lr&>~TnyC9-a{#(%Nd!4QYX)2boo<-4Ul2WlIDmWc+G?AjoZO~LioQj;N&?qAn!ZhqQOqeyWEsZp*kEPadJ7)iADojKiO`=q^>7lhOQdL)DlbjeizmKox$--v=@o462%3O3H+k=mf_E9`2f{|sIkD(}nexLOZvd7S*D5X16D)%1c>kR%{lGHBB#i_`O$H7D0wJ~)Dt<2|SX5xAOoQH|JR%13;Y#U75Jfen^6%KC%29W|ngOJTZgNP8ZL9BmI<LAdq6O?+BnN3tK1F*0fNPhO3`9C*arvDWB(|K86pu*1PF4HCLdv6sTn2?05XuYaGKGi6%@_{zozqadsJ8=7@AYLvGXWDGD^SmBpXIPg=M%o;081%rf5yRzCZQ$JoXWP)M>-9etJ>8NA1_)WS4?f5N+ISn<zKfgbt84Hf)K>S6x%oPUa9P=Iv@+D%kg|8opR~R1PThC)pW7{8pGC_70<?Pc9@?O~L)W(M3t@i8!G+%Ry`8)Auj?$1B5HAE&au9R@5_=Mr|F;r=zR75eRaGef7*wf-_e0Enn;9+YN5o0GBPWj5m^}-7f=R-Nq~tO#|F9(qlqWiMnRMQm8I_IW!)+=Dk4oJS2t8Zy(%s=+(LsUV$id!II`fRMx(K)xMmS)#lnF_HjBtZt_zWc2K#Q+F|$(I=};LcpcrU6EN2TX1UamZ1eUN58L<r!kpa6H9oU0}2oDq!Za}K022Pr6+nuO$=(a1Jysso*N&U*&t<smKiosL-s!EwR>*(?_wU3&XCAVDdw9Vhr>+E#Pw>?#ka+B*o2>aW2M3pq!uvLxrelvA!r)8_bppSLIeYYR8K+lj#NpdVXn?>wAlQHqsS)@!eko`U}QVbeA4ZZ<HgXPlsVqoI)iCHaI!=QjbFdGaM7BCVcVsQZj!=4BcAwWqGqsH`DPoK8YAs23|!=nt4cJyQ>5~C$X#86O)B2XoIk^#a*9B4(Gii)*1@<4>)b>x<c5gm_@R6Zg)E<dKnY~G91j>xJGN25@4P@12NnNjm-I<s5s%-g<#y58NbO|Rb{>(XykZinx-lY4nxHo#h+bo!8bQ1q_fHb|iFJOcV<&HQnunqNJZuHAsU^LGJru~E@%&RyW9^{I{RhgwUnp4YRdJJ+9n+?YPg`Fj$opT!h{?BTS}&6=?=!GZTx47_OeCUxC!w{mTo__Q67hunKN+x+VKXs@cGS)TA&jlFJ-)nHDDgm-SGz^g&5tl(oBuQiOfXL$y9sXj6p8Ot*i>zHOJR41)!PgmQ6(WT0qqgNpVcKwcA5$ymMo~D>`W$@W*30`xML4MD#epA@kib$R;$bZ(=KOK7>t80v%a|X8VOy*TF_Sb#lf<>}7Yul{BqSa~Kg9OA8MI2Dn&1AuYlj(6KA^F}Q4mpE^%$3>lYC4@KyYE{sqxh@k!Nz1JIM>RgoL^N>KUP@Q%b;D2FHMK*L_&50vnb?+37E_TWDy~&C)Ap`vWFUauNl<;?x-U!*O@M4+>cpya@y&GHVs9I2N1HOR^hCzJhsc*v#J#hT#Ldnv56>aGr<An#s;EnVgwVLNa0AzCMTv>UvKlBRyC#1Ea7NB9gJ3IC$Fp=xhVvzuptfv89}g=*3IK`@-?@r@FxkBCLBG?c6WehZ94$_w-Rseb=1twz^a#A&k+U|zvdWNj$cz~FOQ8XoXCL~){54ua5nm=;i0u&W;_a{p!lVr=(mlhca-%!QZz12!=0J+Hn(f=;H@QW$h98_diw`Xqitr8<!acBpDS#~n*4|r3IL&zMbnnMW)GZAejD|+MdC_+rPBc)nCH;)_AQg^?u%y~oqNCj#}+el*tC0}k-zK}te49kh#`(g*F)>0_f#cW1spXqTRZLBckB3f{aJIKvwaDZ^`VYIrpmHCPWRMByk22B+Xl#Cbu<~$&FaQATW5cCNDP&YQ8bRa%l)qzeC{+_+<C`6lXyV-X?n`FH<>h72c4NGyt>}r?vhU3t^Igcl1QeX9#39#c9NY;lvh&qZZd%re%w4c>G!{}gsXO6mL8niPwz?I^!VRt<(mv&?3g5Of*PC*tp`GZ0tE_d17osOBoH1vfbbw%RiFvnV+0cj4KW}d5CmC75FR`U;Q_`$%%7kWEK_8$#ARXFSQeyVAR;lbNL(0NN3cYTWkD<#OI#fY1&s-i2P#aEi0P?2-*?)!pEW{M4-b+=V+IP7$K&C^)7FW%^!o61Sxe8au_B`TsxaX{WDzOU5IM*qay%f^<AE=%lq1bXJ9+nYef${5yNp>|a{E|XO1Xk;{bTkPFMDvvAPKv^%b-feW0lHd%CBi@XU&mt18siwc6A?X@@C%>mpp^M56@h}I@T5}C@S$GgVAwKskW-Ix~(SNuliqK|2|8d&nwAG|GPYS)bx{Sdj7VzpX4k}ZL*F%JC)R(my&B3NST=s_r=Msj^a(?G$kmON4s9+5aC?rQKIRSurtu=oS(Z(re(}m-{h;NjMw&VWl~AbH>|#mauUg^Rur6|KJV=Ho^_Yz!0Mc)pkv*XTf^jj8X3tYit5Ldy;(B@sZ=f8Usq*4`P1vUt>m%h>(zPa8dpEXwyRQ8c(<-rKnNfQeZIRoOJ1~)bxZu-lX6354su&==q>Rhzny!Vdn;{MyAeM}$(93x>|Lrp-%9ylgWk_~y>?S}DoHRSa)?Z-FX3Nl6L9;8!Bc^jy?&L(jUhvuweQo2HR5&6UYxKTZQ+5?*}Xm0vaS2X^;@cKFRQzCj9cnLqJ`Jo=2RB(1M3||P9WN8dI1Y0#<zYPYn)7QV)yopC^>f3v*fQ)elN##MO@$ON7L007HR?#0c2$+^RB>UFcnK;D8$Qz#lj$<0#9f0s)Fa@a-oR8g#rTctwbysFagLztR6D9)s6(tEEAWjVldzYRiFtnCTKi7<Xb2SmIW3q*~#D7c^-|&iol2r9#}-i^SD?sW-6?WNb~^G=yHh_GDhHu5kcj7C=n(mHZ&$=M?~g&GG@&9BozPxELe~o(KP|XL@R=^JduZPOb}mVT+I4nq|1qq$hwG8EgG=(z$_x`(UyA}MRh@nkTZLT#^n(+X3UHoYeAkBu_6=@NW4rcEQhDch(=ZqIFJh{l?XBefCv#20gMDJDM23jOuzvMasdO0F@m)+;=7TFF;}FL6<B}+9Po$=CZGf;AoEDTKm;2P2T-5^ae)R##p=Y$iXde!n9QogxH1s|G+3SJ@Jz&sv;bMGqS3injSWOJXfU<L5yF82G!Os@h=+;*3zqS=G<nl=<%d*NNvM|KYiV0=q`CVoRqnx!IA-aZW-nVuySu;I?m6MZ_SH+SwXL)Jearl>jHT{p9qCK_otau`U8_39ReO8)vFnd@cUM${E<qvJ{nf8Mp;}}2@5W6dr9AoK-?!B+)DyxU53u0QjQ^tw0Eke5b@x5qE-_Bp-lJsJ?ydcE77Wmj7xI8)LP<7+%vC!11(%`5xu*BOtqfw1ch>(b;bZ=Mq4%Q8>#C_|QFlb7L7~luI!bkxn~e(xDkGRusSytCUoxp2<<3$i@iyIMN%3yo<g0B{rzh>9vwAZD`U|<$RlQwf2R)yD-^8_smV2#ACC?>2?=p9cbtC8d7!D;yOF>i?vuygN7Q3oiKYIVIRKaSZnEDCD&nrj6qXr?`s5yurhZ+QEqbPz_)dAETL>^8xHKC{wvO!375OqNuPDfp<+eSk<*O^+PAfn1M-6&F0%iezd{m<SPwzj@Xj@Lc+`rkEwb*+)EOXQI%IZ$%vs}><^jda!vMF~|7w4q2e4u?cd6!&|@R=v!*Z~Kwl)%O^5&iSg-|97{oBj}#}GHV_`XWvct{nx{_VjX+`%o&6%K}CjR`#`#_JxikvWuN3FljpQ;Yj^aUywP{-x_ig?Q8i8H);9O1x4R43`{lapG4DHjP$fjrXeF(a`SHq)sXJpgdCVYHb-8>W=emE4;;90xWEMQSq5*;=0pm~r7!r_;Bm#**p2%qwa(;C<f_dA3;*_k{g9`wTQu-`CSRRF!l#GE(d&z(Q1QMjv^>CE;I`SE62>Gs&DO}AVrmNH_?p1dGh|wba*ZVMeue$EG!*T%#UIdmdESZ|SG>-!JA$;^K0PE#Fl3Jo8<OE!7`vF`|SUnTXf6*Z0^fXM0C+%b_FGO1f_W_RE2l^s>AgBDhOv=(JTUG6l&I7nH24%bjkiZl3`u6$SqWGE~I|9B5NQhz%TerkQA(p@!X(+JN83$kep~S-4tTlR+x|VXo<a=xvN1P9v8YYA=x5^saP9^e53cuz{IEH8U=S_|VS&2Lf`RFsQ_(8Ub6X(H{!Uq{m`>v5PtI>3f<<f7oZC%4+p`NNG8PE3;%)#eH>p=A|lSOR>56TUK0I^w@2WtLEV!iq#O_TeXI-yo{e&tN!V+RQ;fz~jXV%YlkoFMxF$FhiSvlxBpC5b(aJm5BfP>r7)X)i?Ubm8Qy6S{K!g<8R?{xt}|4x~X^-m-t9_Pz@9Ja6<lDw)*Su2~!t#t*{Ll5i*%i&-(`(;yzceOHWf_1^wh$d=|}qEfGLn}Qj_RX$mUz6`NM5Z&aFusgu6gTt7vX?>hvv2xarU*OzmmeLNQ@5yRkQGt<@vN#oVt(L=eYkdhR&mYmBzQ}doojT96ldkj|EuF-|iOiG~0dn!-pNgid`Z>EuGwho@*BZEqYJ}OxKw~WR6W0)OfK80o05q#uO&C+K;ij|#xf+8NcSCTswMvLKS!b|eXTZv2%H&F-^P#oIm!U%<{8yDqDd=Hz)l<3RnbF#)4S2WrxO1}SFRwm^fF8yyF0XSu2vKH*9~=qf{EI1eg~}t(xsjarI1^I4lNLx)hke{Vg$)55*pqO{x6k#7g6|UwX+Mtgdf<e@0816YbNweiddq8j=D{@%35{_z&0(PmjJ~rR^4^RNIISM5aMBaJ>hF218Nkl=>a+TojE-H+X9Q9kzo-0Hyn!V7s2Q-?qcSTcuYf2{A=*~*7i9YP<`D=r-8b&`Szrv0S>M;+A1~UDEU(yO=n-8Q6En{`kIgeYvq5`DFR4aPZd4t0W&HGyKdmT)85uu+{>M9&$X<spxKO3&ISw~+12pi3JIJ^&T9-*XoO-K+sRb!k`7D927^b<2@1;;DWfXes&{BxfjHCR1)}~rt&|%V5QQ7?K4cRvQ$Acg82h?Ov4`<=QI}1jq`F{Et&snE~0bR<uGF~x?@F*fKFV4~Y{KprH<NARwGHlI9gn#BU?5yh`MGiiT&KGodcdnFA>H!baUiiIQ3+ju}`(JqS?3IO{&iz<0S{L&wJEJB~Oer?($Jv5LVnDm5I|lS&#55nuggk^nzm&Ov5B%3{>oP@rmZBR5(oKBbA@OSpOo|h5A{2^RDEo7uP_UZrv&R6f`A~84c7VKbx{r}J#sFoolZqW4rx9!6mh}PqnpnqrP_SUt!~4vvm^DJ;)CMHAQD!4Lb2fDd;hp~iz5N#0%gc@n`@gz-srS7((MUiz#<g}DvJ^wS4h+o=H@-~;aB-3IC7F<{(V!M9&}?w~C+yZwkUBwu1Lqi1JG5>CMS`0C8)q8{;j3&_n#M$(;gGF)Mw}SPhd{ruo@N?WQa0&g@=LWO%Gu#6ar4yTpR>q17M1nb21n5^9WOc<OOES?@iN&Hj==;N>-5xtu!^i{sWl`+xc(84`zL<02fv^Uq1dBtP@4XliO!|Nt$Ne%v$2@dMMIag<Ts-IX9mco$4Mojf7=12O{*h$@YS(3dkrZ%76z&eyfdBWtUV#?f)8HK5o`A}dChivNiu5Zy_cq+&`7K$W^Oi&;)}=P0T~N@;reK8iw^9c1XtMt!j9#iX<Y|B_6V*}5!Wn_+c;tjr1pV*s8)ltrExp_Y7zG;ZV&P`O}6f=Mmq4L_aDG(!jpGuFoUJtnA|`@`RIvI-*%oNt_WCaU7K5m<{UE1B-IJ8aZ+GUH#8rOI4p)CWEWn!z@;cT4=3=Iu0T4fcgS>xJyxLQNdCjWZRrgz8$e013tjcwvE?#s6Qyq=`Y<Dve=k-s#akw+p(Z0+OC2ohRX`H|05bm{+#M2}5y>}ilDHp=smh|dzYwsGe+R}=530l7NEC;Zp;Qy)i!qs7S+kvL*J@?w7m*HraFtx{KaNGg&z)TpTN-@+G_B9veVEcnrdG(F!b;&u-n+#>cv{&!ox&QaNE&Ky|CXU>7}TbNVDzquhRhSY50>$pU?(mtU8%}Plp@~>@l+H>k7iyW*GXzM^|cvcFxa^SF0&d{#?)+gNQkOXkgFmvKEqgR7gZID!;*W3<gpwq@h4R;FO?}d@BpJKP*qfPqM0huvE!yD!5#GwJi{WYy3(*G5pIvQ2r*MBd#Q8O^Wl~v!9p`LGx3lW>PW#G31iE7AuC~5s;k2hwAYy4N3oxd#c1N6tO|Z&Y*oq53R|`EzIH4UdA&KRf$0-S0dWsfF#1-~{Dzrb6Z8>lRS-2SlzuqhOgf4a#Zm0W*wI>zjJhCAfPD?HJr=mb8Z!vBP%m_Wy?}2-^e?xZEcSwYVGkolUz;7)z;M5+rm71uM-(DE-`sR2b-jEoCB6b|j1#%-IODz8s5jTSbvlhQQXGW?+z};tWiZ)l<r!$(ujB#JsN>^;%~yb1-3J|%;$?f<HaKUMWcEOpn~Z@aWuUKr5^18bxUEu7PpuVuySwSab;3{UK<d5gclQ><Pj>x3>(4q<m}k6BF%xL8vCb_^(0R^RX#&z)!xby&udhR__!H2Bk(<Higd@6eY~iMiTN`H1Gnwvqg63yYC=`z-oFPW+_2Gw!vu-{!>vMme3279;RF&V_aa<=lJ%zr)g@iO-EXFd`%GhT!|F3`hJskj_%5|<*ciRDIGejCWVfkpII@Z@k0`X6$&=sU;4gCgbOtq@sn)PMY_9P1*kMayRfP7}ntgyQV(eoquha!J((%%YOPbl)RY(JwViAW0h_qNuG@@(oi_#w$?_=2dju)9_?uvG244jlVyY*(Ey?c0%Y&1gkKaJh6#OhlXyo(a(5?e?f<i*I<lD19E)I=M!rCN)6V3RtVTOr%8r*(K+ML}#-A5&f4P$TloS#rb#PBKst36)(jp!dtBp!en5h<8+H(yT&-ywU%|K`FcL%L9HeTvfc+0H$;B7A8u*mP|Pn*FaS!|Oh=KT>5LX$EV(&d!G^&Y*EnXcdXGLtD0yo{p&b+dS(3SxmT~4)acLV&Y7JI2=Zdll>N<{rPQe+HCfJAE$dHxU;3r%{;wc6K^o=!(bN#kGSdk}nN5J9TTNl_CAAMFpxWNN<oJas3VsM(_wH#k=bygQ8Se8#eRTzP~EI1QyuV5o!2^B<E2aGj3gma4iv^h*3T(NGeZ1W(Tqy#F#^A9Pv#dB~G{)Px#*#=?Dq%*zu9_E`dRiH)x#Gk0W<#6A(uq!*YZ%|HKX;_k##94bcR|;C6+j4h#sJhiLu0Qg7=xwYCW7K()-OvE22VC+NGUTP_?>U9D+TVjh%iPkI(6p|txOjs#&%No_kQG;I@fp?zxF;;exuaHf$QL7y5W?!m<14(2ZXH^WEocN>gYm1sf|l8xP^GaZN_s-nY$I(s9`9H}Mr3zoepNrIrwqrrQug8R2)~+)p=Am>Q~+l&AQ$xi@b6e~`Hc38VzR@nKXDVSytr72N1sm^?Q3^dIG?)WFP+OmL9@i4)1;zI?$_-n{QIjn-Vm;ijX%PhECl0=8H@CuQ8hJe1!%z<7M7mhQ=j=bE{gXE;FT43c?rocB+`foAT9auARX90%YNdzs7+M&oDGj*F|SXkOsRESg+>QQxE$}Y*V;ki@d?nhI%Cr5iuNn@%yxXXu03dtk??XWrIpz>(?hLLlIt!4O2K@zf)gYL-~={^LXQYJ4a!wFx>Q`mn*!&`#^04gil@6I!PX-uw5H0&S#$vMw?zA9@-lYUkE2R3GaK^Yv-T3l2@X!&NJ|1!^x&utB+z_=WQeEUp%bjdT$Ks6qS^9>Cj*HJD&x-9(r^f$npNU}tjT@Nl}=N!wx(Hf$Y_3ogVv$GQwrAR{Uo8n5nixJ3sC;)c=icjJd1x&hJPjIFcNazz3eRJt<ei62H{i$O`}ta4qxe`7UC#;+I__yxP5-DMQuacWzceMX4=;k{Rnsh8oH3tqZ@C9U;!_v#E_t!>jRaJBD8k7$;yGyjDx>^jxp<n|KoxCVYswwhmo;}=ZRhdd@$%Em4cTN#~s7154j2Q#L_!NOFNERxX%U%QKLHb*nqDdTSFTPn+PsQ6@TB8Ua>4(WVjG^VBFl)LP-f5p_eN6c-zmxHpd!fKaXAt?Tsm~?oGsh`qZvTUYtG=tFC$|fcjMLvhz=G`aO_MJ&tO2fw4Kz)Oo$B8#OV@{JqBgNHF!s1MI&HvIkg{myv9luz{?v<YHYd8|Qbk6DZU7lJMFLH)G+Fzih1;!rQb-_aiidJ4kTvM<{iBQl38%uj@eO9V483EHZhpb~+;Dkp_3l70hSQ;oyym15;jHd1h#=A<G@q!t^TZG~sFiq6=VN6nwlNhXRfLWXban`h2M5S@Ro)VW_~NPuKf}%*m{-;*?)C869mQ4C6Hb-NDx1Xe|&;NKGj93J*loC8~R++c10*yb3^saZK*{Vh<>w!UtVQ9;vVe>KM7Fn>y&jP0gOx963K(O$qTZyVS`UTuTwXnEW*qVKkGytk``k+G5V2*EgwK7tqg`B)YH{Lt>m|Ls(GqO1Q&k+=m_MY3b)kfZ^C$Bvk`B!aD3-T_CFm`{xQD5%!)yJDQ9}w2I!dC!O4yPEg7?Vv-|vfoAzY`L(!rer+Xz#3**p1~s%zq0|3)0ZO&v%mf{MJWgj7HYwt4$?p^$r<@aQkCyu9G8mDnrRRqYSH*jbgg4guZ-~K515?3D2q+(xiU5phFhcp@<WiQ^@uD~<uM7+O5S_>O1-K1tY;(zB1FEU26UXgGz%fE{fYX(f>W}^c%GIu2j0`>~5DbTiv);hj!lG&py$AZ;qgwlB0oQRy{{cQJ6mMI|rcXCKR_@P~UAo`fRCYj-BJz(eg1&JY@7MgO_M>`vg)E=cfSBU+3N1~nm}awUyQ?;OY3Em?;{Bp=t^Gq}Yb_{qWe_FJ!4PAl2tPX)_lG_~1P8?0`Pd*wLygPLlCp?s3go?M0zE7(L^OuOlK9E28MEz8@<(SnriQ`ii8muBQM0%PyFVNENAz|;l!-&V(`52B@`0blmaC%@(3lQNlHH34!Z>%t(LFfQyt-d^Zol?dg)hsL=H_<8WBqTMko1gQcwYArSG6K-^KxKv;H<(@SL%|j&me<%@85(3eY%@if2ggcKSu7Hn=~v`Sx|p<c=uP3fX)WDRJwSob7UskDRjbn`WVM%sYpubI(KiOtE`rWo)>nkT-ib;1|9x($XzPrS_?RT9j>C+^|=+nT0U{lg>#?YRg6Rqxb0pI`kZ-wj>o;C(<heH{BzELk^(z=n{MVkYc|Fq9%(rm{@mU170Kfu4KWmSDH&;{wwRJ-vz1NlGX$%b!KPLb_jlqr0G>+RMy^C5)3}9}d6EESrPE#^Gk!q$#edzgcq-`Wm*oCsFoW9>=W=$6i_^mHI|^!ww}sss0b0zoH{8-Q;jK?f%hC;(ej(!FX;BH1Nk07WX`ukaL9P^=NhR0Mo+gAbp<xa9HE4j4@UPCWzMOmemhij=+i_(!+A#28c5MOlNTQ7q>2(9A1r`@>i*i=zgu2H<$tc*a{(jeH7n!F6WJP$jki1+3Mko^<>25gD_#NAdjShO3Bmy*ML~}r6tP~0zmrRT76`14WC`q*@>lT7JPAcW9cI~WjSL3J5$j!!;(VQOWbbqga^Z{y(3kIZCLy(rjOAKc;pca>+ORYG*c5IbX?@UMeO4HuZ(GFhOZ(0XsUAG#Z;}8cY2rPDJa{;e4fx2)RSYe-^CP>uR7CX=)&9G2$GB-)K^QroxUXoCW2{M?O8z(}APT`I~ihuTTZ%XE)D+B0qT6xl&5FBKML_yk7tIfkL2gw}Mrq~XV6d5S!lTS*CN}DS{j)lFyw291GAQWS&k)8^Di7EfZkc&ruKaDhTgEMUkbU+Bj5K&}nSd|=FrjfT<fS?bmJ(F;eD{FU1Mbz$|aun8T%8`RYeZWgZu}|%3O_WO#YxpK^Dg94wJ<Yn!HPM;6-11#X{1036J`ro*j#M{`HJW}bxo-90K_Y~h*1{0H;t3d=cS)M7ObnXtDqnU?HD`hLCp=zIu-xKy^?R`Kg%;les^YuGxe4T+F-6n=3XMJ~Co5@y+%rItE%KgaD2X;WYur>XNbR&e5(CRJfo~faCI!0KCK;f5oJyePbQ~E>0Di)lkQC6~*^h8Y(N~{XVbfvL+8nso-7qk~=r!Jk`);nyI|AN)s$U2U!dj2&C^skhKjcLmvVvo=4;TM}zJRH{JH0!dqKv}}b8fFsAIC2fWxEwuB*R5$xm0~x&uL8^z%kU_wq6t4FWacxmHYM*XB+}>La-8f>tUo_ffw{gz}s=R8{8vfcU?SqGdQ2@O@5WD1zGg39N>YuJ9?uY*UMv>TaM7)%QRhX;JV)(g%SwF3l0|U%9dt3IEbv-=3e!1+l_)DB5vGQevye<9(eLw^wVC>l3^$j9cT2|*+!|Ao+n-4cecIFw?d8M9;S7++a-BtQbAkP*$$T>)4iT;f;7d*K2Ut~Hr(lB{n@CSxWLeY_<6NW6Re(QiGc-YyM={+W|M2dViKZpMy&7Sby+WzPt^dV97|>|UT!#tr7g;!$;n>M<fzN*<G}d%xLkYKCyiX?-2uf5GQnz=9>;PRtjB4>M&*Q#X5FUQP2^O5bGU5pgjhMD>%YO37N2eTGZsv%vY^5Ay2oRkw&{qMc|CnVnw^OF9kn<Hn^Vn|tW;>59T)dH6r?%vVian|-)EeDm+x6+8yX}zS=a$sno#KdmtQ7G40C^3rc*>fifud<zBi2%xu;Fo21J<iJ3KH^NN;Xp^zOt;(QFQQIrg$Vh+{BkK(SJIm^Cxv`X?|OI|T)LYXT49nX1c{p*w`1!&>RV36#U0uIi}n^SMl)HdF2_)#EqZ;}LKMPTAUm;APv|x33qA>I1n_>H#?7O#1+jpMm$UiTxE%Sy<iqf1*CA7m(|j){{MLTI2PXpgl{we=__Pa^9dwLpU!%UH}h-vf=hSuGa{=*zw(jiRw@zHlZWtQRg<_s0RUKPmx2nze{PkWF1frS}s}jW<x<>8<?zOVudUY3qi8}#v?36N9Nv;YkXsk*n<Ms-3K91izx*)w~$#9pHpGVlKBw6UPlRbHT(*fay#~YI#C%0?ULzgsr;v5|FztJLjj{``&qhW#~2^Isb*IdN#oWa7i|$e*pL8R<|-*~>M_bkHFd2%s8iQOQ>x0XZTOR1Y<khBmDX4be#03wY-XA*__tWk-Diqw`g46Zm(Q?iX-DgptMyl!vMOXwa7O-8al--Gm{w#Vf|OfU5b@l3)R99}0t!=@VO1=i;C*E*3k0IYNgSFbV8^l&OIaKDfvKx8u!S?w&{Er$O{4oqEaYONQ~kKD7b8|P_r#{CVSyu{>qeN)1zF*hBKxV&W}FP7In93b%(d1EmN5;j(&k#XS5E@^e+x;C!7;<CQ^YO)PzI*NpFe=$w}9|}jsQze&RZ*Gh$c=jWOZtObLrtIiWbH^`j&^qI^Dp3jd$m(oT2i*95XI5T&Cvoa_<GuZzuf>^8A*;odwnJLlu6G4$Vbp6M|^VJ-^zXG*Xmns#c`3sT86BlaY6ogiuSP_x9qi&C?espLNaVai5pmw#$G7taAswd(%{eUOKhgpKjm8HNDAja64%s@R?z(5IzpX0)qdhqKWM6JT06;`f5R>xVmlk`iZH+Zm80P1qANMA1QAx7pUN`Jn12X^S8C*B7J81p_7=~!ez~_1AsB5Bb|7JU}p+&D^vw)Hc6hCg;*?%&ync)@c<-O34;s8*;-IR(4?mSe$`W71JTw3H)x~2!5_<LWHxtYdXtI`gaP<nvbBdpH8T4H{5%2TZxpKyln;{uG|YO%HpAtlfuvD^_3LaCNc~pP+8wLIKtDS(K$oXo<Xl{7lXc&O!hA3?A0fT>_sDs0Zm2~u(#YAYb`9ANthQZ!1|ZtQf^GT*v@-i__PC`E7aP4?qP^15Z_Ppu!?IpW4;|()vQ7X5!wl@#U1O<@ZOwG;_KDQBaqx~e*UL+L3S7j0H8MYA$F2w$<8jg-!w+w_qO0aj#kG<P0L*&hKVwsxNsPakoLP@XdGKu8v;H8(f&JTw+o#-X$JZAO^U@m^5x{-8yi|~1<!|1cf$b^50(JgSzO3;+%c!pPyfqEM=WN2uR25GBU*a>=50YK?BR}IgTak)CFuVc{L0Z3&cx!OZ*^3VY1Inc+Ijr^&de;v+dL{w5rVh*o>{P(8rx94spgQ#+5(WqMWaqx97IvNjX#GQs8j;5&X4rJCWtoXB`+%(ga!1yOH^G_&_(T^OaLc<fap2QhCGt-MDQE+{V~LsRT16meN4JqpSW$#Pgp#YEfmf!$?NOKRViSEJ;>tlBEo^(}hYpwT3XNo)!poRdl)_T~pyZ7~<T4&6%`hP9q7`~D8%4?xxpJ5pz{4#w3(ZD>WriIIEX~aPFdG>aMCd2jJ0oLi@{p*UHn3h@_Id7bAI>bmnpAu#lC4G;tVdV^)iY7`9vTIf%^63*5&o;)KGGO3^BXAKbD#LCfAvlRuH5DD9adWrt2?MbRBpE#4_waGiP4gecUV}kYHEQipc!*<135$?zVmZG-Vdk<n*AY@UsvNwiSq@&4RFp2Ez(wz=1+c<g!rwOMS+}PdwG0#!C$O(7s6s0r)=39p7KXlc>a+D<5|-l+=vlHlqSX2QXStfM==aBHzK#aS*nkh1Jj|Z56?XrL39F+x48<VQu(bO+d<%;P`O-pFX{^o3>EqP3GeGLe&PQxH~bJz$Z-BJw*m!xk~pkMwwH6tm865JU3=N46fXeA6o7E;rDk84j<JgvB60&>Tr9z6&5yr9v2-6lWr)ig<XbftY@KG-w<qW5O8HnM?BWQQGeS5*s9KOpS7x#P#fdF9inEwH=wq#WHHJyFJr$++4Y8J)hw4DTC@geA0%KA$z$(lf*7e1!$NOMvED{mtR2JFclar8~PUhSpoYVRU;68uXv+gr!>gBD05p{$WdA5$zel%Y!ZYo?2FZ3T*nU^@Xj0YZXUWbqAUA?->3r@CQr6sb#g2*adU{jsESkDh*T=^moD(K_2(CY}QUP7OrmI*<pwtK)#4^khb`tq|oIP2b9#s@!{!UY0VjWzzIBiWhaNVZ1PDYa+yM}ZU5b2~#KHu!I60J_0En2#Pxy<^^#gE2DIPmUliy91|~7%Co_I9#%B4@{+~RzUn;iNS0r@CMjsxWfOu3$Jv`kOGeXW*(!L;+%}f(gEhL$YoOI_hAP`=CNnVG9uf%y);e1<gol(VDy_RluV=Om?xLVv=<SeT+@qV_vy=-nZe8u4**AIWfV^m1v4qdVc^)4e$zGGpwV_y(fPFYUTs|!3yeXLGZ0FvQkqPkEwfKF|ExV_SWnL%Xje(>mIP_rxotg*&q~cX;rUB4CSbhlz?cHALiQGOOM!G>42y>aFUct|MHum8xRj|qqoH2w7k+Q=x8CR2zpP$ZPfd;L?7Ab!S!6dk5BhM@6c{Isz$`1J6|<KaCsk-{DXo+hu?T)Bld^9F(s2?uefOw%weOl5!7|*pVOqOwY3MEe&S%MtBD08vq9?jy%muJ<oiY5=s7lnpZpx#w4-xUEME&guG&Rk1ytMmsoGm`rU4_LJ*An_>|B2^bngM8dq3zyoL^dYO)zkC%C4v*&AD;ddfHW|tfg}f?&++w^mkS|5ZCO88BZiyHY9q%sJK~QVqf-oud2AxTSzrpc_=O;K_JQ)@$iGaxLslDD5Fkka5#~}Ec|bjdC3U9zn(&Z{^RrDd*ncLs=vM#$r-XS7uy}>TCZ6IR-Wd{`)GI0y4iKJwN+J{Em`^A7jic2xky#vVY!ZDDa7P1VK3o1sM-+lx$Ot^=5JKuViqi<jcr%Pc@Fx6cK=CsRQH}zmAGmoq?n<Hu*Hq1s#Qf72CNmRh1PUdZIb8%raau^Bp@#cy&=<}R?p6sG$nGSM8^T}c*RN`M&~u(^U}F(CXYYEnsoVpq#9U-~<uu!hBY0_dzc>=zu<Px3m=#Bq{|=}C$=`FIM`=PvG+vOaGf3KGbhav;Dq21dcWeo%<J$Hz%s+*|$sO~qM{kIE{++CJ<|-)OMW-oSLYwaopdjFTfYqGuEqG+|%E*r(iPJWD01ueG_bNV7GF#f}@XSw1IlA4w4~G3|XB$Pf{$bp^f!t$(Mzu|)R;N>aEq;XEWmK}m1*8~2u;J!Z-I+qE9stf_M6$h>0ggW6-GrR0Eoa+7yX~WLlC*lf9MYo{0gkI=m>hIoS1?D2YtGkgQ8o)ZM6GNp5KPO8>m5T`Z7+QO&|hlmhwNZ%A5&mpW4t{``ME)*Vz@~)i*6B#J?CMTm_NTKXC_ey$%e9X6$pb~)8G~Kqz1cn!1iW|04!z$u|=F*uB*QJg5i`Abqp3SFEH8*x3dXG6U>d&#|agWOrTO*?o@Cl95Mi6K)iM1SEn6;*zzmTRq#pmh@P+bC8(yLf@W?=beMl(001!A-F%7|FfD5&D{Hd0ldETq{I)8y)S#Y3x1R`}e7|@>J=>ACcp%(C+j9~}a=PLy_L*-GF;I~AIUdm5>iVN|+$qwmXS&JCaPWQ1S=u%-bY2crwlf%r*t3|>rLD#ZQiCAY6kqvCK|y<+k1DFG+%wPB!p+cv&P;K}Ss9@jswBhyGfvu|5@$3%=TW53TBAHYcp9%Nxu`k7WIyC<Zl_UpzD<vB^%};mRVV?F_UCGf-zlH@sZ<||D-LYl(o8TAYmIzU<vmNE<>7iYc<>y$dI?kRMD`yHx@RhjnUOTP`mzas&Ci~gZv?z_PUEz0xVn<jOQ)M?VLon4#2!roeQ=bXB|0NIP#0qc(Gh*|`Nb}+j!(UZB;x*#j$3s|^{Y0dv>cL)dtx0DCMHmi8Y$_%u+t22SRW#B5nM!0U6SDzV+Lug-iq8_Q94&!?`o;8TKO-052RghcI0f5jgVC=D<td%K5_#!AnZ`7GefZbxJOJ2EvEMRUXQi6h6K>!eR)EPgj-=xMCU<=73}Us+n86;7m0bTMIVS|Hm#cJQG9OkR4q&=zPExRH8W9!BDKaK62d`U@925`GPdaO$gfNr3|Z1qAWR#t>lk0GXx(hz0coAT@%_dn)R5+=)@shf{(NOtP-_SPXWT+!r#w>|j+kGFt*O9yK`)_{CcW5DKCUuy#_^Ev9iSyX`2kWl{Dzz=Qu2wP^FvHuo&)>H>ClPgfFuSOK*oJEnLr{-Y0)8JC@BmFf$UhLpaeRo#4R*^tN)iC;O1HLa#P?#CyOw7OPDBiWOlS@GT$Oa52N;>Omfvkz9gGc&uLBhW+xa#w9R%gQlH&Z?<r!1LATd$7$t39Erur=ek>Oxnu%eK#*#{Ld6e?-KxvRLfG#|Q9GxXYppdMgv=C60aNb1-{(Jn-9FJk2h!)0jNfsJ}SJ?LQ(Gp5w({|KM>W3qt*=!PIdY_Az$WctrosbGE54;2K4hV}fhXkc8&iPlsZPDn<K{;zt;pez3YvB@T$399qPr|wYq*U-j?r%WDz-+J36hR9`_#6<kt}4h_fY`bE_`2#w#g3#?9TYB}-d~q~CrY`pT-;_!goUgtzM+;K^m=ZMh)ewP*#KUhD}fk#5#(O70MSc=MNBWYM(h=tOzaf#yM6&NohB!1R3bpwjHaSW1hn`814m=bA|ug8iQ}Jg%mx+4+L$$~=gPJ$hxQhCEzhti5PbNbNki4Bn=&KcaVo+Fj~hvSeWiQBfkXD0HD!ZsFa<+7a7~2avOGAMSGt?XFmk=rn<0q-rFtiBC~8rX^ZM<D?gD5@!+MDW0dtO#JWe}9?qO>J1>MRA@#iVmd!H#9(Cq+)oQFc>2nJoCA`(iFpfjjg5na9X(1fv2TkR9X4-N~u#nO18hMv6YI@v2pjDP5)14Bv0?kBe#@h$svM@qZX@3gAAKg6d^@hsVj?PEjcL&ZT-cXERHhdiRN8H8^Dtf6!4*s~=IR$Cuu>`NG<|KJ^NIt4paiodx{Wj1E)g9O3Po<qg2wC~e|3)<_Cb1tQ*_Ll}zIoa($C*Y{hJC~egLK8cyW?ihu>?ta%EwfgF;+SsECoZG4j4h)ZYSjRTx^kNH=u@d(4j-%iPpX0s?6DyMDFL6%hd#MHNz;Rx$hEUDGQcy#V;#fCo0L&Fr8P>H%?et6dk>tJT^?=y4Ai1op>l;Bx5zd?R6vd77S$$P{*L|up5k8bEyU3D`a1#`&dM`^)`_f8B55PLk|BKoNtPBd#xOdf!b<sU<PjFyWdrS}oxGU7^dQ>VjbK7s6cvX+^&58EcP{NtnuO3g0^4wU>w@oO{fMg~1eV4;)~>EBenk%51T^Y|41UdvR8xa;j5aSAJM^JsiwAga{U<hCVNpQ&2t^+14L?d}C9v=_Hv&fns|uY0pif!{ft`gpj;~dR)1svrs7%^ltlp^+maT^2a<yvB)nErGEk;K4`_G{@hnPDBwv7WrchU^1Q$AJwPTz`2MQkQSGUR&P=7q9y<yRF2sZKTP6TWtYnu9`?KfeRL8Lu8>TuFBDuMu;Ls1NX}xL7!VQ1YH-SJ-&SqM}*T3vyr<??9ZkKO*6f1zNZ&+Ixku`L^aA7*i;?zs+sOCB|5snCnW~=sVj|(Y4eX#0Gk8Prq}XSvjJ`2?-b^6G?G+9xZeN;TgiBKq=Uu<|tw0!XC}6rA#+h;%AisYtK_~xmbO+h;(Y>5*V&WY64tqP|G{GkTLou+BLi~{>+7Ir9jpV(tvSSDH-D@;YgO;xUqHwYQ5veB}~)Nv+>B<Bi@5LGbxua1TYQP35%UD4a?yLONvPNfBu-o4K4QeHEm5)6$(**@)O}zrSH=@K4nPu=ar6|VyTn1xvo0u#b^oRsv`0l;jI$Ze8-|wFg<}@JlNBKJ+R}UKxNQO@+|&TAYUj2G2CIQr8i*?UVERM*3Jxvx<pV_H8-S9kj3mv^X*eu&4g^V3_*t~6VXYrW3)}Qbmpc{!iff2@{=xr(jW`Q`zVa1nYTn1$<4y^A3hAMQ4l4oLB1Grukh6H5FCKyG`xaonJR3XI<Qcx$>oP27&%kKWeJr8t~lhX2%I8b>ISF)KtR?7i!X{~P_JEq%oFmU4x+K7?bENzw7jQ>S5*{{o<4vO;-V9(inBF#5={#^9>PSBY@@Ub>4|_ayQzqf;>dfD0jK;z8ft#4(Ni7@WKC2`X{fLY=VH3Rfe0XrwOk#b3&ig0V!7c6GXH)7rrN55Fx{@kch~(FI3=u4&c}7{ycjXvjE2_8iR(^#N~ToR#TEkGvN(nQ&z4c$Gf6<3-7(O`h^AI$H%{2s!J-Vn^R`V%QT!c~vZhKaGF)b@BMm`0$}UCu*SnB-gLhzAlX!KKir=&XY)n2BN%ie0x-ef5glUA3Vwkd?qzY6x|Hx4fW9_st*PBPaFSbXk=umbIWJak5ch@UK+H!9Qs<|JAH0M|$S@`J*dVzF`7&?B{Z*08I*#ET;OZ!U0A>ZVnGKwPA%Y*1v0JEKdo=Vtda2tiE8#9mqEwuI<%`^1?@6nX^kf?<zz0Jr=LE<MB|0-VHEgg+<<&Y`tkcoyK(l0(-Au8U1-ZSt6gV_-z&bZhFtqjy<h=v{+WUWctO+IirDdjb4+hF;Gg^oJY{!2#b>pBofwD!O8H~3B`fO&g){$8|Mn<!i(Ij$HXcW#`NqZRB5HJv)7r%Xp{-Z<658#qmfftS)VEFp_KXzCuC3*1U!mfu7Wl;<ji-E57jTYT3nx0$S;{pr%1g-nJ8sPX|)5rqX-q9QmzpHkI4JV@THS=VroIEWJ2x<0;p0O@w4z}`#RR|g$qo=%q`r4@RPBer)U4w-b_o5`57%h~W<T9G#8{ncQNh|gvzg_AbK3ud#zMac=VJyz|#D><D5k-awZ?aIOXX5gkdps@_ouM@{x!<R6vJo-X-q_N8yz^-2gv}JHvpVaEv2Q^{7Xnj`+!#M0m9#!@%%+XQp>1kNtmmxcP+YAuCJzNYBx2Y=i0)+5dfMD0TG`IAVOw0G(0Rt^m*$4m-)C|0N8-8j~=sZLi7-T%?KnWaN!3t}k2!ShDcua^j0^VE-%bO^5U^obCRg%;UgFNT|AgkiQ|4?x^IC2m162EQU^0oyUhHVinM*cJVS8Gi9JJR0Z-8S?JcC{U%UA+4AY&1Xcuhvz>f|byGbu^x_qoL6fF&OG;qfZ}Igx<DdtRF!8$Zt$(Qxfk6)Q=V|MZKjuH;jLAT_eI1R-&JGxRe7K9j8KLE>$Rf*UsY$S#wV2+I@B-4Xt5O3t8BtfSD_Ai!$UD24Ex<CC!5F&u`#tl39*3wpmuk)Zter5=Yq`RCO3e79SaBd3F7X4qRPt$SL<52-liOfF)ejY$K(H)h5V!jV_w+{FxDe=MfToJY8>iCsZg)Tf5AT!Y)MNKf!+lz$~~Kg|Z|wT3Xok3fkRUSc+SL+s3ceY13&N4qUt?vJ`$}YaARlFrWb_DV*fIv}joA*bDU#r`o|pH9tG*a|LC8S!){<)ss<ul4lDAvPdEFL*-m3v=uR0pA(WL%>bd3fVo9cL2WD6hVIxn8tZyid9z{s@rH&-?+A=S5qI59^vA5syGR57UoIGKHR(?#9olzGxteJUT?(R%nEzlja2a0CxXL4DTsUd}QAi4A!tNN&tESG79#BmL>X4dEL}9Dk6uSmbs+E;2)o@S(R?aURQnT?ozo6GUx}8)hw<qCY{-p4=ldf)^c-h++L-a#~kj=8h5il4M*8FfI>zsa(QYqOQI~5D{a%&r_+W-~=avRiI-7ZGZk9~ibAwSAv-SG>ol_)L^7o=)_?Z>SVK$tM5+Ux!ol4>a)%O+QnmjWNv*x>i`L|Uh|q1-a}H#Nk23YBIrU8Dd*PGeeBlVGN=*lIMjwk0hK;l6d>%4BB0BOOhnKPJClh|OIbN>>~0E;LxU>KN!cz~s(877$X;rxkc$UZOA!0TUn6NWQI@xjJ2gG=rZ*0_6#aotky77k*rv1EcK0*JrUn57A}k457<ldpKK=6bzcx0%Hy;HVsvWHkDu=80eMbyz<vo$}i3-bQ^VnGMhXikmSDs%%Oftfc%qJYv$HUTn~8!rFkh88S*KiYJ7CX_BTxm|IzAw51(h;FaTDDA*wf}#UQ~Ft(F1OSNmrJoLO4-qpcjb?EsJ0m<#${m>x?Uo?r)R%eewt9(5ev!`#heRTgXCBTUH_o)-zx3Hf@+6h;khNtWM5%HuXNOJFR~Q~3}O03lKWmPw2Nq^>vB8I^e^=U%3L==zX7(LWRR?G|fzEuP$WzP6qCdzPg3lC5S$oY-LaF5qZ!=)Pv@*QX3%p#>m5wsWFW$SOctl-eeugEMyYq6G>%ImWZp(<jYfJ%f5wQ*f|w{eRQj-tM1-**8_=M6%e2_H{K1=If_g=}d{5=3IHB@<(N9gUYG?B2kyx22Eq1={rI0*^<mkHEfe_g*&4zn%HEh2M(FJaohbx%r7~f;rES^X=Yz4^+y{ryHOA;r61XWX;-q&kiA}paeTR0@i-h;i!j0jEOC|3JC#yMo^`A*xO-cZQG%Sfdf`%>d~pAIF_YMV`Px+y!g5hJ-$zOaL$halOGU!Raggq<a%(K&l2jV4?z4hrzO#YRrQ1??14E)Tv>nB=Xn|$1i79*TCHP_e3v!H+N2cwexv@oSFGT&t&vL{#K8upjeBJyJe}!pq(PrE9l*wmM727;`5q?@=;|4=GZjg?P`D(+-k%!sc+rjVUO$h4Crht>%pBPwoV&&urGiEx}sH@m>!qUKIrrRXzA*ln%1`59s-bL8Hsb1j9WOscL%XbDD0J!fs(jOz@f``bd=V#v~bR;ytb2`m??&ZsUz>Y5OfaE~{UY?VVe(69EPxp}AEN~Os76a3I7KaIF;5QsV)gwPxX;aatYrKcBq_aWY2Ne$Rd3?4kpvQ~=F$KtWejWyHEYPZwve-a4gr5Kj*)}REs76r05Myvx-r__fX3KZo7A_neuTf-k5AWY|z$ddV9UjaDBcwRk2g+4JE;)1xv>R@Z2QjaD$bJg!hC99i&!QA&eF4EcDeA{!?-18Bc2`?sZ~zL2=KkJ{+-pwAiK@;hluES7y5AKnn-{cHo`Iidus-M;)?oSt1R}9(Bohw2Iv%;_1&=CnsQwuusf}d$`A(~>b$4z=Kij~N2^s1Oe_fe*HB474ZZcOP0Z5^5wi^3yuzyYW8lEwBHCPA`o{AbHSpMBs@7$qwgudOjryOmYMK9!%xc)=PFUPm&0kfzYOTs{ER9lLc7G&-Lb|2i`&Z*KUw!5Y1P#TA_`-Y+jjsjlIe*Dsj!|wHI*bUl(BtWe?&HAcVd+!{vdi~GX<5ZW8Y9&0mn%^%P{8N|<s9O|q+?3DBtQ924*C};ylQP+q5p!vQc)<OZT;JQ6XujqAXZusn!;a+3yJ8k3jYWY$7WUj?G*n37hSZRU%Ow_95PTNhh_Wrebr#spYXUGy1HM3rLtB!ftSWzKJfG>Zv3j$rrvsL<%OazQ*;^3_)IRs9D{7#NfuRCq!29B81JLQ`Ftb9amojbcuxvt!<w&oRkVy}(A(<;A>Q>h2kioS&B~sBGRZA*%!lI%(i+#r}B^LIF=+f!-KT3W=JEFrnCnZJ@d7%L$WCG^}v5Gb!AfRSODKJABnxOW;@^YCbTcdPNMKLhrih?}c-EZf$(yO$@8hi~@D8!u{iIL*y?$@5N9^D_g1HqnxK4W0=sv`gjjLb{VE%^##*w!hLce*%$rQ#X>#eC5(?JsJ__#AFKFoOi*Z3!Bp@<`<pT2)y@dk~>gQ9o^UZ0Q5>V$?`MEh@SnC63A>G3OYBms$K5xcJyK^A9(TGat&D5QB5=AV>RVAKUmb$cP@As!f;&w_H<PdO@7zn*fjnI$&6VvGk=x&K6T)h!u#SNvF5mHdQ|y6z+mo^}35#Wqc4JuFbryjLNtrov;ubDMGix6|~T|gdw6M1Q}!BICkm;P|%|D_F5)zNRLY%Dyj9rvlz7gdf;-or#bX@$W%+VGQ0D;80Pw{Uguf9;u4fF+10riSq#!<h5z{WVeP?i2PbwLiCBz(73<CKwERQ*MsHBgRK_KLq)+x9(3(_cy$+ibxxFdxDJ;jgrQiNABR39{IE~^w?m)VMPpz~XYN}KV)7CK$5yTWbABCQUO>{%<AGW!A5UqWMUlb5m&{Z@P$5S~z_!&6kE}agT3?j`ucU7710R_{8QQBxM%>ZTXRc4-4lX@h7LMXfFSXW^3B=85_fXQ3nF!*^(i6pDAQ5exPXpSQqyd#Rqdwp~&Tjp!G!3sxk7oJ$AEaJ6<_t09!ix%@GixC&T1EURxvVs~OS>fF2Qx<=SmSK;tO7lMP^58An_HnK=l_u+`ag&`(5W_EW*Q?rYFNS!byXm4Rvoy6*{Ky(?R%NB7%%C!dGWS`nsOlPE8m_?ldn62N#{&OO=Kg(()VqUq4qwtBcTM9RU`JGn)jD~~K9mF~1)GvxT@a67q!^q#5>Owi+X<_QC=<$PX$#r0dw#d3{_Frk##>Y}EErv7bo%(&jkH1|meeG<bmQ>wz5UiuFGkXoaQwL6X!m-i887D0!Jg(Q!xyEFFSO~Ebo)}cn9<f+N89IAz=1M2=8UZ~X`H6i0E(|BY#HRY26B%D$LS-+H3s7v-~w6*4iPW{7c>)0i!Y;!C2t?M3K9(6w~Or|^o@sOCI+I9IQ|*}nynk6hpqfgcQKhn?y*jJt4fv!L1t|74h_#p{d2J>#flzE#ytg&wPIN*$aFc*0+AF@xDkw_W&Lr!D5L^MpT>h^-D_0e0JxOGwr;hDU2N^M1`YxAHq(1m>3W)zOOZ)t#OQrEP9=EoPvEi+qIUFNt7(-^5*neq>A<~2B3l19i#9YNQ}Cw<K({7Ob&3KEOi!|=L9ixEauwP}xro66TnNt`9v!uxziq!;MGp!TXHAbUG%o#hfXH|DtpHcJ9tVVD&p|F?H`jE9zHfB@Iekeca+%ZMR2VPAelQ>qsar+BBdH{yN6@(h&c0937{)_1?cd&7<Br%DILZ0Yv}Lt=kF*KozfUvYp{DgN6Z+L-U?qlz!?8asgl{Q5oQmQCYJjiztD<_Wb!Qy?T#*y`KFt<y4PH-J{O<X2whMUtI?&CYCBKE4fhu36(%|PExur7Lr^(l;!p~KeD~>4o;t^-;E7}ud&{x!pDX;z#hl}~YAnV2o5019P$giRK5o$f*b{ofD<e7&E{y-Lv>n+gsB%iOq`#&JOB00%JT$m;r=NzyW4ET`QV<-0#G?ku*iO_2dZ;){{+MU!;kgF-8bG|j(x>CC#*cVYB`13LGmFunvdN8CE5q`pkK)}F)4f3wnJp7_b#RwvFROk*&%cClKyppmM;(eON6scyPLe>awWD}#QUZH{^9_TsPWG(TvhGK73c~ySRr|aNPIl$D&<29&B-cvP;WIx+5e^F<mO`Y{i(%Lw`dCwDczK(Us^3A@vm6mk?DXk>~vj|HgI|8E7wAq+2*H=AEqmb&Pd1+JRtz!)CFapj8PTWPe6A7!(lba;?xz$0^p5&A^&c1;?T$_!OU<~+rw)!JfM@~NIRWs|^pP6&uC=u;4dTlI0ZAOu@!L){i;d4{jP*7^us(VZOmmAamQ{N+yqw0w&`K}$*DW&1iVIm%Q&TlC@5zf*7ZzPx_#pxM)E71gd)Sw=9httY*WArmMIfQ}g1P2~E69|o{L8*N(N{LXwbxA**oh&%2nIOI1Sd>dWpLu`Z$>nOwUC|5MVB3OBf1QJ|+zW(mpCW;Q1GD?w<P&-r=4ZHrE{u*f`A{N2ycNxxKmZ18xp^`mw_BdEhYLV0m6c~e&jyH~z-H|Z1h;<7B^N(&Ebq582700H{FCv&A#U?mpS}@kGxn>dAY3baS1*-XfY=`L5p=67v!7d{o+@0}{)9{9(-1ZipC|rz<60P8B3}*!N$LYY4Eyee9d_Z<*}_dvg9NE*oPFaH#5UwcEvW9yAs>TH-rL@XEj8NBXp;i=atw$h*kSRGfbvnj-)x~5f5@O$^=RhuQ02Ir8H<PibL#U`6tfn=ddVPG^o`_6gqV&nO|W1*BBqN=^{u5Mj9T<y_?lB(##|a|4Pk$e#*o}7J)R{Ef%bz`mz^cVg(k?L{}Y*7pWo!lsoz5AG7uIk9=WG(wlJ!zQxDH7F}qn;RTV^`>0FSp5l>P05{fmlVj{-2Nrya)+baDYvH!U<_i7Zg&BWFl49WqR*-pV`RaPQS&Lc`O=EVT8H5LhhzskoI_Xg*Qs=O2EX{^_nkSZ0Oghwy?Qg8+El<(Gu6M!$dPgcxmJAR65p6lm)ZJlW@ps5;DVS;t6ONiq*3~tCzwOvj81|6jes-raxHD*abSr20kVI3H|gI@Rv16>104SLGA5hW|b8H$monj;}Y2^GK>8#j3*IkXV;95>dHHEF%k;PLrY#H4YsF1vE9`MR%@@)(K%IHU$-LdYq#K=un6+R}B#5UGxN>=M`s_TSF6eBf1-!R8ui7j^l_2BK%@p*y7<#qfNPAJb<T-fABt67KgzL+C4Visfse|3jNpH~(_y6v^Up2!uqWPt3yFgIUy$HIg8B(^CANnu_|poVwbIn0a>Z+@H2GapaFpy+u4ic=S9wGLpiSm19C%f?i4CL=(@*J=9h<mTm}YR9*Q@cV*{~m8cr6P$*vi`lAJeir*7;58j+5i?)UbTN@Bg`jj*fOigRX`uJmHqz0-7^RNiZm*lY@f@>yn>AfILJZ6qyp>52?hw9#emU#}<kO`LcdQG)(NF9q<@oA*bI!gtSe*t!2JuOhjDb;Q&B%75koJkuff#pAL1V`ALo=Nh`ZEtqvr<E7+OgJ{;n%htT)%F0v&tMrs?ej3M96!3BzpB<O4RrQ`CrQENXr<qcwURwLH#MPNdwR|?f~xPF!A(JJ#a393=0D&H?G43CHd=uMV8?4BXVWI^ZAz)6ajolhy0_KdV?W7JAPbd_+l^~6N(l&<Bqy-fR!vwou`OtW26L^8KvY)hK1uMirU;M7y_8~11nY}sii|-f4k$<yNpL<?K4lX91GvSEA{l{jAU38U_&fW;Jf&yp_p7iU5_wF?Lr_}?ppoW(+AU^>WjFr!Q~eoQx0MeNt`+>YO23on8X^OVNJA6m+sCkS-ZVG!aK2I@vp4&zT*}T6fT9TS;SopAhN4_XHlYIpZr@-%PMJC%jBQ*P&2<*J;qPIlYncyjXv4CnWZ|Xc{afS;J7|}*nb)QsxK~8l_&`N{#KOt2jKr&lRz^VgV3I4fr+5OyT*jwf=v0ql4Y8)EnVA1pbI64W*-&e)q$3v<uzq+*zp#k)6r6&BkK!{(#~?4DlaS9bGCRFWxv)j#ZANktBc}1!c-f98dh@|xx&jBnjU&|&{oi(;BScPM(Q@ecR|X?gg-hHm9p_O99J`c4>j<dgnRh%S*$wCO4_)akKvGBr@pBf54{hj^?keR7s=|D{7oY=jV<ZQZY0}$i6I~T?>(}3&C8)ITbChLqw+!ttM1TaZXkhUW=d1V{o4H3@6N!SMX;Z(p8nj=aZmk&<j?W$N{6n(~3Ft)AHyjwRp_yhRIA0^1hB8kdP@=>pQO+2%bIN=;N5F-I3uVPuLzxbbx-9JNP*?v1A>#D~zST4nR&)yfx-s{M{Ylk96Y*O8Nx8uQsEJHHf$mhDVi6rvdj0~Jk=jDg5r{5dCH5Ew*f1uDu8V*E+!{Lo3NX!w+!IBl05CJo2}^343Q@qL+=myAsr%q@a#U?U9QT`fg%o3Ub72xO2=UcsTn+QgRg3{}mkC%Oc_s5yeCahCb~^0Ox$yeNsdVNX@I2%mu?{)W%~=1|=j2(k@6fK$;i*W^IR~`DKvB1yhV$ZDp4cU!%!8`+cDUJzsGVc)PqDnyztc`d&2p28d?Y7O0%4haeJBFG<<)Mb#s3Rr9#xnpD377g-;k9s?u-SR?6ZY<y4V+By|o{7-WOG-mE6FUXe_&~ICeMeg`UJ|WkQq#i^&%c*hkjt(7rSx`8ynf-k(MCr&woF#0gFG-n_oEhu;W4ici$jo+KvBw$1!ED@H{yp_(WjbxyZWeg-r`e9YOow#s8<Ssv6~F!*Dj%VopsteD(`AVTZO@d@#}el<4DK-3hkZ6nlH9d&BBf~Z3KjpAWRMzUMb=6`Ga*h)6QA}$pK1+K$m*y@(z>=j42N&jqIZI^vQ=J3n^>dOpZ26&0<*HbZtDhG&CBh37)a$Xl$lA9B<%)b36b2urmdp4yx4<9joQuYst{+K}hbblU%+f!fN<*|FMfuY%>DMwPsS1Yp;iw>;O)4xfi(%3!K>pH8ol*(I=Jkv{Edzux~T>U1yDy@<pwo;nt2x#`i<T`UPJhLx{K<4%G`zqZ0p>1Eiq4tJ>9`SrcPxX7j7AFJ+dz=<*tq|KKfXP|iZkU&)`{?RDr(0rLaOvXha+@R36@!5L`l3W_7hVEmTUc&LdacoHi$VIQ#Y8z<A_LbZ=J7E|N(`i!&|I#|<vG3;>_J%v$3a6}wZ15%g63xo+mKVpPmzl^n<rw1LSP7ZN+taga9W6P;>-%WGB>wdgxRJniQ5CtK=t~5c$SN0vn30|(IOS;Ik^m0KoD{`w9t0s$OrvYwT#<K6`yIeqC6;kIKD;JI?aCXvB1jsplkE-L35jX>Y793JTzPqYRRv3y2?kO5`u=VP3shXK$Z`oo<JX_P=(1l72A$Hw*8Y=f+T~lGX$!pG1_@l-|%5SdjGMw-d!~{&n}x!he;**_OQ5;Vwien)8)LG!mcP1gkr_6(w0{EeH4lR9)DH!;|w#uvn?M(Q8%wLqwuT|0(TB%uW@6EQN`Vdk1<*l*o+%DGg;2Ku8PDwk>6CU`#7lf&UUwVdF78A*s%#>xeBNdQ1uM7jzacHPiNh5vm#zY0;{qVp%dF!44J}2)EFuj6nY3}?pibYr&P!It0`hKxS?RdNuqtVm59OKCJhtzXo9n7_bXx@*KphqOWlx|*|rayBKPcYKLST%K5WpZu>QJRy1iZW-^eDFg-th5D{bQ_t1ixlE-f<g;x~X!`z%7r_SZxq3+&Vh{z75mGXyvo_UX$nJd`;bK@A158!`J?hvkhbu%h;U><Yg&GdLdhdqRuh2PaR3nZ6luY@nwvPs9V@cUQXq3QKT13~qJ-pxl#DV*@o-68TgmpM_#Iw5|%${=})pa#U3rG03P;6{+_!bxBwj!V3h0TIOc<(bX5|boLif%+iQxqwQf}iD{P1Qh_T@YkdnWXz|aPNZPyl1f0tVu2ojvLansO;PjhX3#U+_93k0|^LF8iMv_umb<Js|uJ!UP+8`)OJi)Q=DZO65$6Mv6a>`?x@%JJI^3((jMN{M^GRbdmuHO0ojX1zzYoGrbh*j5FfW`-pYIxl>XLHMEHa?N2JIMZfH$o=0aAhFnXgQ>Wxi@vjzP+RY$`IRq?7*+R+NHX`ivM?mHgmN;tx7yLdtk`O?fM500kkF}is1#|8}kKmDOrx6-r;5^%E7|(k?sPc^o%4=03SybEzv0$Fga_8WamIf1(U4|G`~mfdb(7jpIG^mdg-rief#P@y(z2Zyqy?XQ&IPyaZeJMaTf3Mi8(AT5zjFD-*>8Rs%H>bqYe8nVz))nGkOFZ2DA|Ck&J~-G7pkFpuJ=V7a<s_5mcAgt1fh0>Z{tvE(s2~T#Y$F<=s$}<9+O%vdOGU-c(!GL{ur(G%5aw_;SW=NAcl*TqICPOf{RisI^xldn1ELUF2Zk;6chLr5x*>WJwuBN|W?0`DZ3p{rI{lBkMu2p)$}h`cf;biD<|>Q2Mv2oa`~Pi84~sa&D+Ye7i5k0I>B2Y#A@t4^FKGJP=&0#bBRp7724fX+;LIzB*n~`Wa#@wDl2Pet59RA<6_0EvA1W3a4(wX%5stJocgqFt`s>r~%D8p_4hZ{|0~X5mZJxxW-w>j$8McRSWpsu#_;`3JvY=vjsmO0M{ND>snGEIfheVcGu{KvhE}Zf~2$MBP#G*S$i>^f2>Cth<+@h6IvBRHIXts%P5ki^}qH<tRn`!&vBby4MjBGJ2oYsEI+VX$Ht>1L`j5fvR^&<;W*n~DI0inAPefqdjcU+!ePlmQ3(J5O4X5ja;PCaCH1|Cw<j2f5I3|H0{19u=kaWLy<B)wqvKsPB)J|Cyfo*xDDLDofSu`4H|q`<G4};yZ_B_X>GV^7tDcmAlkXfK-4ek@?(XG{Fe`@fab>{cMfi=Fd%3f8o$Vt*7Pw?;o>BZ?7GQ<ac*8wn53XLRwi}|Bh)6s1l)qe>5*g9OXTno~pHTzckf2Sk3-hSpvql4_3YW52oJ7k?m{nFCQSdNFFsad%ezmCoHhyRCrk72b&U47qbg5TSHF{G0K-a(Oy5K~QYXigIjSZfs0W<Wj7^=umIw~#BwLatVtkEVwT;5dBx#YU{u$U-uk}DM$B|Z2GER}#O6%ZKXv_=PfYB?ZJu8@;Jn?Lras23n%fYOfKFv*zLCk6fc3@)=)vADibvmj3k&PB46lLmFd<O7V9L}pt@Dm6V5W9)*4N`Z$lqQFeVYsEb^btb@bVV#^S3Ci^MF+)ezT8odx9i>!&xR1b<6&)L`zN}%ytGvn9Jew~{S`!tSVw{8z8P@+So~C-_-b>9|LLkOr#<|azr5IWAYlFH2*zAY(S+PVvh;`%}<k*X@V8ULU$f$7c0bV}Z;LXN}aN4TwTk~Fcq84+?F2$x2Gn`%rC>s(fKld{P?Q6sl($Q5BZ1XU+Xp3tT7|`k%T9(f5zkPqlkkKCUe<w!>2Vy+@qv-qjEk>yVgfycdq!v62xrH#+!e(lnK1Ifu)geggQpLBTt_2^R-x)fO0U+>b3+dYth#lRNii$F-XXX}VX?i@jD2H8|+tNE1u(RUE&}%8mYVqN7$V1x%QnMfdVmIY`qCmwKo$x}hy{N9ypaY6C_U%GKCIv(i!`?>~txgu`tHBDP6L~Nu7KZk`RR-v1QsSxBRn7*CVAV!b(_`STvruIzBJRhT>6|f(<51l!cQr^i>LnXWVV>uZGW4qjy;{>@S&0eSp=NkYv0w2B`Xg2#OGpQcMb)5%oPW3<(uD{U^-<VJ#H>pPLQ_pJ1n{V@^<C?;1kBiC1n$~#8EPyHta|j((;WdE>|cl!^esQIQIp7VU3ygzNk!n}2;J$(m;VP1_O}m=d;A<~C@6j1TTA?Pd}W-1dR(Mb`SHNOhY`v|WZ8rK$P{agges)wmaEPJn}}diAK75O46?FM?W<c^i-X|ib(pD1gEyjg37uDh#wN+-Nd)Y0&Hg?RpDvE4sg|HplsbL`WK~>noePCx6jnkL7slT?=d=NUMZ8_*jB+bl6PqCU)Fuam9n4Vf92-D6C%nQf{s2w)PHnq2f@!Q_yMQg!H@%B*+rEoEMdSGKm7)8)B?W<cmITJRy~%Le$kYq1j~9R!CTsB#h*s&y6*D?&;(sH;Hc=%5h+oS)A2jt-0s3WcEqtB>gV!22dX#qIfCJzwv#&I~u4SbE7fJJg<fwC6#_rk0Y{1X-qAnopZKK1BP}CeQ{#1ZyDi=@WLfEdN1o=Dml{wyM15S9~Bn=C!6Uu~w2whcC&<6}*{hgypZpa=jF#=0E<dJ$djFIu-?VgMWH5aSExE=c)R`RZCcQYY+*ry6`2$47X2%d@=X#%m)udDPtRQ-H3T10Cmf(FEq|Gxv{j~kvE7{&iQ@jLaz>CX$$fAqX&5qrL$9`h=`ZZUA^pzK=lI(FP3Pvav1(~!$$nO->1csE#C0!#=xnfqm)l|h*ozR7OClH%*-Xl&GfzKI4o^w%9qXd3<BqX?3qP(XmUAX%Wf=V8+m$)k0#&xIG7;PDGa`M~EDt@dg(ohKIgj<kI$kj@uITq&6=l}E;dE10BN8>F9f{bM>9<hEdY01^oqtxu77<ntCP*vFrt=h>O#$gQ#ng<g`A&+In~2(T@JFYSENelCVt^DQ0$ZqI1JcVW<CkM*4*Ed`q9-j0-rR7b`vhuuw?STne2iqyCYMi^7Q=&`B2AkJy{g)R-HuFPXR$*qV&5jy4Etnq(<66&;(aMrYJE=znHOo@axo>KKDp8PcZ0-{o-j^nZNqJR;T5Cu98r!BDL@!z8)c0-1Uz>8m9H`@gDOagI6-9J#$I^+wG0W?9`suEF4e?cvltaCY1U8P^RV7(2qI)^ak;6Bn$LKI!g*!)NGIK~2b<?9)gScM9F#03<iTo!8@S_tjbPT!RGDNfyDjoND=Yc$}5mAARE9WCcGnBK#KMCn;lpwLe2-lck3C#`0XF%P-ZS6q;66d!>_2PX-487}-366;eN?CD2@XWU<(<uHk<T2xE<kM@45aXppVBWZnC>%UEjXa1Xtep;dr<oIogmW8xq3dr<|1t}SYl#FUg>d^|cr4+=7S|PtGye6_mA3|rI3cFsSmqsJJTB-AzzZcQ9?jV7WxjM7cgY0{mRi|99NVjRxNwNEi6=kZ%bTHiX_Mv|)O+V%<?S%)hOJesey!)CGE=MXN#DL?w6=bStVr(6ez|#$5&t1jZsSdsiY23FzkL!acaw1s48f{ZgZQ76|btzRt>-LNLwCp6mA^On#c<H}l%svUo23zK~)oA&vR&iK%7=@N|ud3HBPK)2Mi3(o}yTqSz-4&)Jj}@Dt5@Y?hjo!5qrr5%~5lK4X!-ACq%!ude;S)%KoIv&oQ`b(I0-N}PSuakg1m`D=4>>1oLkU@ecVx9~COab@OSj=v8OVORRiPJOGt8Z?5l03vtd%C-Zs(&n;A)8XZu5{|Fhx|}(<OXejHANk+RsfB3Y@~Z>9SOI$B^7mcso&3C5Cwk%1^!-%@@yN-*kmee*#>XNz(t#!15WilOlnwND@Pj5Az?>D;?RlKg)@Fw4UZo>;X3K5I`5<N!~Ouy2p(c%22*x{XZAVhZjC-;o3leE>Lk?jFP)wN);>~LKbMgxDy6-^bw9lO3dl+<PX7rmvK^Z&lNxw`HktO%r4J)>GdzH`2=MR%qtjrEkwC3f5vBdd?Ch-W@Ol=<Rlq`N`3)ni@=*m%rkMItt}(bhESMKt@t%^Vq(Y0v)eDJ9D&Ut-4|-R33iBPh4Q){?izmx0W()kAY)^1ZlWItyu*>zW8LbHV>ZJly34yQ=cg$GC136IT4{0^yv<#aO@Ye$MBmjTWzH(pW&UZ=lr?4E&Y@#$FVmoDwU4J7Rjp=Tuj@W-)MYhIdO9g2<Z>ID2kx4960}kW-*D|o-&kEeusDiUzs{iTg9lhaK=Ba7(45+#dV$zp>YpuQKQyCUWT~~k72SMyex^N<H59Tx8L(Zf9Ke4K??oMlbnXZt5a>m;6q{}{)?nCaI2X)4ZaI~}*0xwIflf<C3FIiDKglAN8ci0YH3qaFXWG*TSm_rVkC^v<efGfy_!qB#ejxX2NJDPu(a|46jitp=s+@&ht9k@#*W?I7go$45Ll65hH`W#{sVyg$h81VY-8xQYj-1|H#KCJqpe3N~YjwKe&@dhMy~frc8hHc@-$x4ZAOn%N6{Y9XZC?6hXm<XIyfm`>|5j$8{6wV`3{fl%a{(SQCrM@CewKiP;59xxWYKH)kr}B0^%SnNLeWaNrXzAbR!3#Of1UF{as-2&9*|GdCGYN7n0;`6J*)!mWlf*hq!8%|{Wunm_Qf?cb$D<8Z+FLb8(xeG7}e0>S6Zi1*vy^A*icw3?_#`e?I^4YQoPp4HD-p8p+lAzfW7M-Y^cqBx`z85e-rc}S5H!Y#!MOIjJ9{dCc@-<Hg=Qo%*PQ(04OkKAu4m$&kIL%jBecnUX2mKitC^lQSdsEM?eR9U$tF&DcpGS^(kQes(sv`J2jG`q%8lY<C{RQc|tRQfwDY_)y<pCd#h)7SnD}PBY^@Z$}jO;&70R=Gptyln7s`#)^|(bKPV+v$$=3UMe0TM{psw>o>o1f-`ZjsjX1zz46qC7%LK=}q#TC1GKRW=q>;mug;F^-yQ%OOWsvVh>o~c>@g}KG6<1>+=y$Eb&$OcFezJrZ(1iu(C{rr^K^+DZbHLfoo4ucS<$*Dq_2q^nv7QHK0km-Nt0aq6ccAvGU1Mt#Ni{TYbON5_k>TS<apfTvKbq+p4hG<`^Jb;%%I$3uF9^FB`dY$UrL3XZLI%m!Qy1WrS=w}evi)k^vT2@sdmsj7HU@U~0a@x8MX<399SLGLAjN|AKgvK5dQmr4%MLY*$519MT(VA>mI}KLS)A*5^o?i4!jLcd<m<P#yLJa~!mhUZyk#TRf1Sf!w|p+MnrwBYO^Oe&0F_{qc-4>q|B!r0O9+Um1V=e+fb?2Dj14mdjjr^UeoGzTkIsV@unVeSfU7eA%%}%k0+<Qz00~)l7{Oazgf1R<GyIAwMs%KYAly{$Jr|v(uSj%ol_*3mj%YH@aREkVdmmHB^pX||_Y_`78?+?bw9E~K1ZvCvTPrW><LF!f*h3m@=WXr+AOfbwJ+2`7SVA(F;ki(Xf(l8i><Y8rCKyiK{eN?230oCL?p8^?@aSh+dI>9rX<iJzk~tb8)F0&z<jR3e$|FOjY;<FH?b!7|YzJehE(M3~@fLE=If#qWO7i;6*d%C#3ePf1M5__pRyFz-DuR>HK2*JnEci$IFH#`-ZPwR-IFSevaGZ^bJbK)_alX<*Y_7qi4iaWtK&~)Cr!VX-^Mp%rUEX8K(+~afd*zNwxYg^-)A)f7Q1BORQTvhLBpQO}Ki)H1>|`3~KB!8vBlJMc9Frn^E-5`CX3bHS$jtGEC6Kw|l2~Te!xZUwG$6Mm-Xzfnc+8j{S`{!@K5ao4Zwgegu8S<(k4GLXUYkY_bFDtBA;0UJ*gpTTrS5F9h+2T&#_(-ZEQ7-$tXNx}pv1tE+y6Yl;++N?1=qeS*LESx4w;zJ`9w?bxkDw;{0qBqDxHph8H(C5(@kn|D2?o9ibrqBjaL|37>EakTnVR<J(0X73&$a!`JQ{RJy(F!+0ux-JFNJlxX?x3{}*orKAEvUG`mgn;Vu*P8=fKAQ1E(pllO1~z)dAq-DW#W0xi0l>Ur$ca37)j>V$YZS@D3$<dz3dY+mL9kx=-7Qc(|QwwXY4H^l`4z)a)qaPZ~%BDkXg<{1R17^&pE3qf2*dypTuAg;2}@SzmNUfa1*PaT!FM0=0l%T!8=Ut&MZtHT+2!+8(}t5DlH*exgGk1nVu-Nb9lo0M;bDMBm^4@0l*p`g$M;;)osY!Ox!W*vo1cw{XgFE$bqZTvPM5ZLrt8~=g30o(LjvVnUtrwI3HF3D`5to-6<Xf9WFXfsw+)UYIjnr?Kw=X_iHFTa@=&3&-VfLvS5`(0vg53mu6m%9+gwh@O3=Q)WX1YQBza1l}{gAxycw`#{l$lJ^wnH)mC!Q4IkjEav=geE%v3rpuDN$V+SB8BU9x%S{NUJfUdWI}@uvsFfe;_y(Tg_WzYy9D}#k!F3byuV-(Xup9oLHAT^FI=m=G6`@^YfcqXDAKMQngjxfCj9P0VxC|HwE$M)Y(v>|6dmo8o@j}4fB}`?MBlF&A#y5y?VQ+q^b3s#Geh@N8k^k*i*-}4G9_c<<|U+hvEEerwROp9BbkoUhb677eKryTFkCp)Zu^4VUHeBS8c7}he*oZi<*(YSZrqtQy&yH4Q-RLK4LWA-tnYv}KM)I`XK^*jcT4U`wG>w+%DoQDMuKe#q63p*%8b0WD3ewC<~%gPEcYY6B57d@8Ulb`{0KP7qM+kZ{ebbBVp<zVc4!Kc-NGQJ^SCn@fF80!LR7qPw>}|*A=9N&;X)3zYJygT!4y&6i8>U?UUFV!I@HG%u<GLFu$D5%TS2l+_*((!FfO^wp3*c}3Vly(3OKpUi#*R9T}kBr3J4t|BG~@_i_e}zBIP;TH&dvZR}u=Js*7D>e=4pg%u8;6_15YF4;yVQ;HVbp?1i%~)-|00W79C*IGfSgM?jg~??$hfE<_S{yI@yglzw29i&2>S=l@h+#W#lnQ3BFr!!}0sAq{*;*DjiFcmo^<ap<bJtFeN0kQhze6%`!};Hz!bDkOF8`(P0AN_FxOP8|Ab&N(!8=YOZns<^(^+ovZ|j;B^b6EA(;kMrLB_-u38huZJ1qo&hxDbSWPnQ1R5t@T&w_|DQkY8BNDQVP^%Skp`a5XmypCF>J`_8}=N#ff0qo*2tk3pnC`HbqVEy406HPy2}qb+iU}St)R+fGEo;ERuSM!Z-6`*67J~;E%vBh$FUZmlZL{sN1@2z>3wf8wLi7*ZB(serMx+jVAWah~l#wGd}e9jV2$&<q<}eCi_G~*b`nKgS>Km_9_pu3<|Yfg0{4Da}J#!6`GG-A7-0qbkNyA?MWW#b2s0{O;)M^rI0{(23D&4k@uMtx4zZRy2M+bEc3Oo2;XzEsMpNp0a9?;T63>D|54FuzSZfahc_A8c$VvoOZts><z`BcS#rc_Y>K5%p8_oDTcYVtIcXnglgY4AiN;T{dQ<dMOv3}4hIo(L?iKZ8)<t6l?M5v|ne0mHR3M-?BYd1O4(9MAZGb#10;DIfMfpN(Ja<eNi`(o(3cIyvFj%G{fsz_{3PBPq^jf|wgNV!~k1DUUynzM3-`!J`v1Gpgm9Z+1`UP>}a$km!<@CrMhCX#8VRVxEe6lyuK7rtRtm)3qsO=zINUy`kdav4s8mjT~rB*Zkj3*bEw1Ud%9vh+HRdq8Z)+&Q5HQGej8(7xW^Te$N-9G0JGBh|lk;7<bzZ(+2Pq+S(2(oODZ#)G)GfG4u1Yb32OUc0c3{606vd~DiBbeNR9!q#$eq65FNLfo`qT_23?Ld!^l+uUHOvy~A%(S+S7ninRam_N^Ivd7#)>^o+JqDhCDO%!fIReIg@_5A$$+*v#Ewy-exrkru+S66^Z?*q_RwFgLDp~T%fs8H>)Bjp+uA#`rZHUlW@~&La4%59^fRKi?c!s{E+)5xLWchEDr8K!jRaPx_oIWrlnYeCu#0hwwqk=65kl)I>Y!5?<QU+E6S6raH4Q5*)t&Q7Bm2=r@8xN>uo(U}9F$NwRKJ$H-Ek1aY(R>fEwXvzJ4GsupMcT{cq8%=`I?j!b_y8K#b68q0Jp+-Y1&1xNm;{@CZq(a3DtaKNLasAkzwc=gJVRV2^SYm1{>MhB1iQak=0Hx9?Ojc=6f!c4<8Z8fU&<<-a0xb-!hq5gXS5f&9k7Im6g4xsEQr<?(R>VprItmt!-&NP+(Zo1ouOS(Au9bOhIR+x<;Wv7G$s9L1q#5+I}HlB^iQRew}B^gsK={U)h@J$W$zr)I(jVS<%Cmnw50w{w+(2WP}NNLx^&D6s3Lgt?$1oh*5p=_>4f~$I2`KVE%G0(C8OkX0`HKEpM*wOy4+dG$g(!(%3V7QsHBm2L~4UyeLFvGE5@=mq>GSj*>87`g4^YD9Fy$q<o`&iV5Uznm4Fz=c2D4O{Cis@q>X(6X(>TuRen&mf@7f!hajn`wKT40F9mB`pKeR8ObRPHAd)LT1`q>EQ8u*vd&qVG63l#M`f4?ghwHl9VQSk9iN}YLIdNykY2JY5Qx~^t7jCuXW62f<^Z?bn{<YK`if$a8U#qt)wf6<tr#tIyina~NSsH;CD43jea9-e8DxrQBdZgWd(EEr8Z}>U2NJI)HVqum=v`7mDaVJ4nod;|Nr^Z2_PC@&*#RBd^awjp%7m=_AiXrSPjcLkQ1N;y;7ct~u!MqUXa@1eM4_mB`P0VNwE6=5Fc>F)O++j9PTC7ygXC#%2T;9M*0TuQ@o?uy<Zj5<Du={TsVAKJ98w6P~atXv;gl&|))lQpB*vvY@tI~$Cv-Hxc?u2GVg2F{g9%tLJ2$-M1C?PKa{@&X_^GNhykBO*VQ-F7+Pee;2r=<+W7?@gfU32;ZF;SzQJr^6izR|v7iA?lNQ*y>bZ#ImZ{Q>FYzwRcQ!i&Aw`GgX2;xZ|h*;=}UHjGYoyEaTpQHb)Y_ny~vMgDl{mE(*SJdvaxGa5?MblfMigv3B$cctgykas~Lw8lyhLLd$(Va)n4q0LV_2!MyTvzpZI>_N8n5a)L^>Uw|w{@pI3%!A^%vi96SF}A67@(7v>idct+zCG^P=j$4_nf4?tPb(+0#$znx@y5?yL(N%k)5J6(WTI}brFQl^wX<9%h$E`+g+6|wx;WX`>~6o`(uDu_H}kO&f?UsxTN6$2KN9qiEw^VtxV;qw>(G7QL>0tKxnl5Uc>_Zh_)$_cvvFCavvjrrVbZHoY0(5x@}<QxLQPf_Rf&Jqz{ioX-F2(9jGHUvS#HU6!5Oo#{1fDIA0js{XPxtjX=*4rY4qNP1{@B-KEK(la|PDap^-DP*+${ji%RM!B~YY^N>ZQ8DEk>Fhh^T{X0DPv>~e0o1T9MmW-BbF0)OHnm>Wu$xYQw15PGN(#qk*G&c=cQAe=0<4nbJ}wkm79qr%$8pfCVH0{SJs-x;-q{aO@M*w`UP3h7r6)&W?~U7kd?36vb@up1Sg0@%!`_R?j<1~G;j`WOs=*-P?Eq15i1ep#2}yd>n0K~h7!n#vE9%oYoNRgrK%C)ayZA0)z0gh`jWFgR)&0=YI<isT4TioR!<5E7(P<cAX?6$)Im2WW$P#&QEfT0N*!XM5@P-B-w^ZLppvVC1t4MjJoXTXqTbOl%g4^h!f_@_R14hp?;8GdC`xbI$`k_J$!i>Dnj=3N{kmgOJHW1V6h$nu(w6v3LYt0>TwK9EMCp=gPVVel26s8o+oTUrxr3Q8h(y;{!h=4;|milN=10P&=z+*eJ^S*(RlCjShy(xJld5u*wj;fYqD-jP7cBd_HA58s^q|;7z+f7GBj3P|smEt}p0s`e)p-lxGxlxWPYl8Tuf!qW!#m-=DNWlUEAH5)aqlK&;NX?M7eJBrJ`Mgs4j`CCbk9MNW$T+qMytTooM2W37?{5xXfJi+9tIrubmbxh@dl(1X0p`!VX7Eu+m0-HsTn^zXsbP1Nz4VytPI5kb`WQU?zEsjQ$jKTS=VDnK(ard*V^0OZBeXSQFFr8ZQqtxuqouA_WE?-GE7hm2hA*=Pc!#%ig>bFFo?dpdh(8U@RF2xqfU*6HArr~i#eVF`=!Y6n7()9g^vSfw0BbAl#N(=h?9-xt=0IUef5)qzCBCoPPhQ96z;YLVXifM#;`+@hwi=<N0y%{w}hP3*qu*b5iw(>4JpKVjFPd-K%|Fw`HID|yG()<QZjn?s~~fh^05ph%18syp2Q%mDM>I*p7oga-l?>r?NPWmI#tfwJ4B{(^}lT*P$+U%K>b$7rhafCj(cy}Q*#^LDBjdsO48CS7{oWI#mP#}IOahz3lddqkTt@cH4Nj_E4nCJd*EW17`jSaDt|tQmA>t!EB-KAaqB`$3zv3!1%T{C!D-`kfe96Hfsc!QMho{`%)jJ81Z02A%jdvxuc~6$`ze4dYWwrbi@!4*bUI^p%w#+a1=ocyw>kX*25Hkf-|<^f(N1V!ix~+954N`LG^!>O?IxM1R@NQINO{<L-g0WylTx(#zXrUWFYOA(4Yzo5M9{NV$E;4pMu6_X&U6kdt{M`@mQH%Asq;H?^-VRA6oDsq>5^U9uh8K)*@5&JZX+luN(Y+jVf8fC}|V$rIbL5*BS&dUV%!mXK8eHZv9m1=rYUe=oQ2@LFQ)R=fp6e(XKn1e%5wTZ-r9R(=$|$q7z61o1(bf}rEhA3+da!-ONktF6h=N$ew}3IY&26Y5FO7E&DQ+tnQ*c<+MisrdW?#@D%dq9y|gDy>cUZcMXgs09}vPN1J4yM^s#61NXk)Kb)v<KZorm`9nGRr1m$XEfRxb;?#`rRiQA&_rboaQ{V|eT+D$;(6iu0#hFPv|Aka&+CW*jia|@Rgl2Crvcu(GrPWs>aI-Y(+eeY0{Kn~r_^dyLK^>9R3Z>B)oiiBhmh4c!pZVWi*`43owlM_ph+{MKrN<Jn=CPH?2?$e*g$*PO0th(dhHHqxkrlT7$<O;%*pHLn0El+aN^mTa79ct>H}3^lr_K<<c|aT=0O*Uq?lJa07P9ayr0jPW-#g~>`V*}q`T8+g_4!Pjs@sg1S`zLq+YU^3s(rLP-c_vHAET%att?j80z*aK~yDDcf;ADwgt;G45^3kkzItk3yNhhjgHAH6*h-%9r6GcPI*fkV5X;x3#CO4zipbcZZeN>%f1z9i-KRO98yfzY5(mvM*K^2yE>dInff=`$!V_*XawEgpJ5vtVPXcoO$5CMRF?r;*#OT8dZ)mx%c9>(l;$c8+9!RqsKi+=M&liA5$GjhW%nzS+k5;<vm|<ik%-iOYV_Cec3(s&3!&z{sJ8(0uj=ymZPEcr)2J7G<9rFjY}2n$SDDol$o-~V$nt%I$BZ{R2gCY<=4k_-*F}TQbX2x$Q;MTs5Id~^rd0qnXLJdcUaBs1-WU}s^Ownl=4?+^EWrxQKwsCzIFLC9+@3&b&MuL}&=K2R=|P(8YWNRbX%^$H7(6Z@LqSOdJfRy-vD8ScW`oIdq2g@KBWtmHWveSX@u+AsE`>*-;eti!1uo=Wxju@>Q{Q1ITg@4%;6!*CyFe;^k%ouKH!8#@Lm{?5l~X7FYt(zyPC$(p{8GcSTE9$hz$sW7+r3{-M!G*63(d-{-sIBH6k$bB0V5h7BndY(%W*8<b&VnN^W*<VxfzLrPxC9H^oI51{7%I(?ES}GZnV*%vB1U=_H(sgV5x^Ib_2(~L;9}3cof%7|26Ew7SI=MB>;A;jbTOoCXzeGOF&OH&~iPt>+3&Jl73&@T)lX>*{tlBkh~ZW{!9o(qz7%TO9?8ZM0Mkul^{JbmCZ&ny^|dS?%Xx^R;+twKH;cq-9_6DAMDPj!mcR+gtZbO*}?Vv^7Ra@m1JV7Zw3t!{CxrHXj~IK0F~1L{QvHM9480H$|J<i06p!K6uukIqywT1L)QUJ<T-Q@s{L2)L64MDrj%0hHbsspqV4+shu5zVL;(>2Cjlpa*oB!)Ckzyd4a5ZvQK8yLq?P<*BPW%yFzUo^t4qYm>NGPueCvutov6km9l1>E^KqYdg&rBL#fEXwcKOggBiBn+Q7>~eI;m2stzjx5NIDvsXfOsRHC?95RADAlGhL*UmJkTE5(<5?m)0Rf1*QQ5QjEho^VIUB)=~i}@mj8|s<5oe=H#FS6oA?UQ5L2=R`i&amCcc?^`xo`np!fgHOp!j_Oo3c2>n~~J`77|^@;B9P<r@$T0DH`^)*TBl*kRur8l&5FWKMc%)C`KXNXLxl-3`ka$Ooo95*dX_2iuD0*$e(>6rQsPF7eaM3;3-FSB%->2x|4%gRcRl&W1TvjNpY)X-JWiw~CyY_e2sg=({b^rSQMq#zcPrsxb&84LCKWFanQ1W5q{ddB92QO*nmnHa^;DFqKMgzrTO-9@>trHt|A>y|6^C3OET`^A6mkIs@ga!43QkEiXV^M0?;<9l`;HS#)^ZsB|PLM362+?-&5a$v&%!2u2-7j~Dv5<d9s-1@RV_r4oK=Unc;gBsgoTo+yBWoDN$zQ23Xov-VVxR;2~(Sg8;fRf^%lM?-%d3W7Kk5azfC}Zs9b#M1xea|Z$e6k}ysO_@*N!jnQ>{b59(ZAtGj=Odp&0)ftp|DVAUhRX$=yMG}h0HPW!G-~Ciw(amd#P1%HUF9i+lob1ZC)uEvj!gUHcgI@=4vZ3Ky9ctGDE0ibq`v9lfyp|H81xxpDRSCg`Y0zsx+{$H(%I0kucHa7#cs<6kGzUrx^ePM50+u^%vbEK)_q!GViE6?dp;%U5P%xH%^YQ6Ke;H7cnxAhfO^G$(n=*9IdRjdQ?2B5w81|ThmCw>^eV{NF;g^pX-*X;%+Tet*f+!_{0(-wQE{TolvFAnwcl(cEcn~I~X`MmQN<~64JLARwT<hWS|Uyh7=&188t1mEsZ!@@{sov>?1>oI6eX~&1POGAhIkAD*;qq<_q>2je0`hcw~IN&rf>0bnE@j`Mz`t<@&~@K!KA01c)qyT#g@~gB|5Ve$H?EouO>!;*+ocIhS4%I}d?pgQ8%=?#FfxGJH@*m%8iha$RJPYx3jQZO6wS9X_cJT{}NZe;(hpgwQ=0-#WL0@0{l)-whgYNGbu<$%7P=4-8AUv%B)~GxTqc|Dv;eUzbtexg(5FpOov{nRG73$8cr8?p|JQ38{4Nmm%aApFh@+Y2^3#SuT_-;Y-;24(_u{?tPfWmCpOjavefvfB3GQ!;>zb|Fc`>eRqB>FV1lHT{62Ep_IHUcilPq2L6^%JPQzDClfQ!N~aLjIadOT0uq#z>P1DPHJ7^)@r}gPrLh6+z=jF52piMI%$n9*CSV2>GN?T^rO~)I{<iU4KmVV*xq-s9@-nlg@rT(w?tI_o0~MkFdYn~7pi-*&JGQhXriA(6p$;2CqQC(MC@2m(4-}BVRDh{~wNUr!?3gIB2nJ<Z%>=<!iF`#Ob(RO2EUs(jjj8oF$Cp<zTu7U9B+?Of(gKittR&gDp_vf?AQ2EGqd)){91n<O0%0^9je{KD(+ACIQ9tcs+4LWpUVe=!9tq<34QyzgeIIM3!_1Qzx;nzY#!xAsu4M59S}BPu!g_}yZBMP9%gj!MY$xS~D82o#1?jpT0RBjMrquuw1BPUxgRF7^_v^53amlnJ0`tV6zHDemHpHll*VAofr2tr9HS%yNI|~&fFqxJ&I)E{6;BOMIpH)`JDA*AplJofuKrYr6TCh|f2ZAaT1LU22nCd*d9@amS%g=CIpRwIE5ik;oYg$}ws(_IfYo?{!Xlr5jPSTlM71n+bs?!uCv`z3PDx?dMd}+r(EOiT2wR}yMA_}=Jc^%M6WKBl7KvgFEaJ=$sg+}FwQWPQb%0j6H5`Qbpx^VxAbPsUV`T#q|rN|lKKgR&V;og8N3TBuQ@LP4r0({1v=2R$a_MnW*e=>ONv6>-t4=2&-B<ZTlxPfWLQ4I;0vwda^D&}E`PYXhcV<Qm5A<6>8$iXIU7xRK}9(${b#whTX6a<jpI8^b4dATX^`&ORM;%yL-O-PNa4D@gHfEA2wv(Ic#Nk=zVYg=RlI#3Xe%$~{|?{M#zZTYZG>(BB)Vkk1N*-T5W6vb*a+g$iJLSR2Q!{P3?$_wKl)m;+1{I#OKd3p0D=x~6>xj=#9TivuC6ktFp^&S;4lgfyGo1A=LVdJz!MD$7J5&(AmUdLk*%0zVAahkn1`<pI49@F1Dkd9Opko_cRBl#}<&+h+p9U_&QvQlCGi8~#^em}eU+Sb`D#y~#X+%7MeMzH<RQdF}M&T6>$$<Rt3KHC|8Oxo(4j2d|Q=-P$Z;HD}2)_ehLkLN@eq*`4488JsS+}5fanmaqr%4~;)-iGCC?Q|m%v~2(Y;`3O8G<YX5;i6wmGY=@ud-xThnDB~+ZAS|9)lO0$sRWWn=%m(1YU>_f!35&@0YgoDqCL7B(|@TOF&c}OX!zi!%kQS_+t7v2t?A_C084;v6nQ-Fwf07g9>><d2Z)k5mBNF?73fFtNdP2`cH=uS3NE&cdGjo9;gREP^+lFR>Ti7{gr&V0J1MJuDiWoEE9__v*Qp3|Eye*D(%1e{qqOPF`sGAn|3TNtPSv{y^NZ)b;52BU9dMO?SKDhbBCh*TFRHLsyQ-)2KV&nc1+MjqM@L%@uR?iMto{!{d7U~ORsqkT{`ko-+`t<$ot#G<<+nc^?3PQQtm`QCwZoGfRcHfpg>p8H>FnqpHNA_vq*8tj=sqt&zJOPDI_O8CY{^g-ATz=BG+X$lFdscEO45bHY_bW1#Ss|o;2Q3MG+^|610&7Q-8=&J_6i#Y$O6uJr+nTBb1dD|ucIq@6yo8s+5$j!E`?y-eIf{aK@(lHL*XQa(So$|eDvc%RjT#c=ZFh>x41~$H|g^LMn`JfbXQ;$uyzeMPm4FxVZ0k&Nx47cCoymD3Q<*3b!lz0XBb~5MuF~NRF;cpB@Z1iq19Ogb9wQAJVRkP>0BK4T5qEF{bAk4-iWEZ1q5YjJ5e+A0(4dtCshdh<%mVFgA>A_D4?J(Fpvsm!kkJu^a8Qi5ffgdYy`TBtw(p%5XA)Sw?a$#PG!C%gCP$qoT&!CPPi(v-clYrhT>y)KHk~ryXzFGxl3P_<L&`av4VMa0SIK=(|j+(Sg!i()PX8Q2NO?~$&P8txdkCjJ86?rV~{0T_J?6KWnr-R_f>R>ntCzI1Y97Ph%e-y0EE+LU(wmb<qn4CxL?vf$lpskVikX!l%Kx0-uY+*T-n@BrX6l1t{#aK3c<AbO*0Yh=@f*fcWh>fqUXSrmC2}c_MVX`@<2JmATd)cHqf81t}wJp>!UG;OHQA)%pD@g1c}v@u51cqg}tbQ$bH>=d%|)l@k5nU3gw`P^60TqF4hCj!}#S&md$`bY^(*OL~-RblN!*6j#0Kjq?%{mq!|L(;Xd>l!L=}-=&j`H7A_e1U&U@MvAJr4Zmoi9mi>y$v!peB3Ymhm&>qiIV7wb)usC68mIyx@-%P5^M-2u}3tA7rsGu(pKgD!s42i;18P-*J)O+X~Dij~ehQhzcrjYbEiMUttlKK#jDzmf>vNiXgHv>o1)r0!N%^v9aqrt91^d-W=E7)jaMix{0jLhC~;<HIqDz=+k^4;<;JBf)$-VX0<)|jpUp|C4(=)>&F&ppd@V8}OBXs#-7A4FRM^B}B5WdKK4+qQZZLML_^*?}6yXCW%}HM$BzSr7#xc8<yx#QJn$hjSKlngUTZ(ln{X>rgD6|9-ufAF3O6Stga-b<$@ppX0kFpnQ4Cp&?ZH3J?KIaSP@C9ji+>Lvj`fdRM&OG3<X0_li9nHpLfU_q-_LvQ%NcQaZP)A~dhSVC$ezbR(2&dEI?(L>u`N=D7fOjti{-3NtS$&By`3*s`oX&+4)W`9Q~@(YB_g56WZotuf%=?%0#xjlKbDvHR3BLbM$bgQW2MAIza60vTaWW6^oH9(wR}?H`P>ZD2HC_gSyuUD3wILyWx<;A_b1m~wf3l06@H+B`Z8knEHG6a-=4v;G7NeU#nq24TLKBtEkCCOxoBLyM42)<V6cg%Jf=Ot-{FYJ+Xys6Tee+$>TvHxWoh%Dg2HZJ=dKyX07fuY<h-U6Yjhxz99+vLX!t<7frrWrxx?yV0O_afvrDJ%sMHW+k}rJAORKV}tlMmWso#Z8V9oKh3Y}Muz}aeP4(HJuk(?TTi)ZVRvvtV4I9W9`EZjrkZDkXxPRw-;3;i=2<d{0<esxK0@>8NtJ}4&y6r-gn;W&aGG8~u-fJxa3v&%9>^QAI<)hSy0g&<9s5zc2l_vE5WN(}rdv*YNxK*lo3wI!D~0HFl9uWFLP5^U(jAjqtMn2}<SaS@66iE-Aft6Pih^8r6J0+#S^m)ZpP4m$rIm&70>S-<fUDidf%csy$|L%Z2lPxO91y1?)`W9NWxZ_lzWpn>rgy$$%|y0)#7sm*>%uOW{RbU`)m^-Cbb){<^n?Ui8f&5vyd;{abGeBEWio}Y{kF9#D{5VCkK>Oy5V$=1G6jY4;*okyLEnZ<7kMq7k$Q8#Yw{)R_n&gJgtYC18m`@Hk$Qn8frAyg^=UW)Huf1e%o%d{Gzxgpm(z1h<zY2&f0YzmtEyi$)Y}~bhsOBFKW#(He^JHJN*jTf1q>SU#0`^3mONwd`Be`v!E{;i`|cknkW9X?%23Mw(JSzuBsA#1IkHIhTsU12xCzUWdONu)<QL*phQzLn=i#ti-%K8r`?R#UJ>lej?4&A?s*tpp%ZOwt|3~IKdflo-VhTFDBMWse$7uf0Y=RX$W_ZmuhHQUp?_~uL(vo~f?)XMO8EXu88`0LW4b3jG^G;&6nID;jpx}L~K{#;TuZ0lX`Ec3-T@zMCU{k6le2Mc{NM%(qH6=i)Y6_TtF0*d?&8c<+TF}GsNRP*qwFQ{D!s+D#as@ylg|;u3$Pq_0`<DaO#2Jl=+EMSl*_f#nLU566OLaej7X^F{(54P7$`6jktD-WY4X<|p&LXL9LUUvRrv$Jkb}LjgCEc{k;6kl}Cx{=6sMSW<)R2Mz==~%ZN8xZ8&wJ^J27u$fuv}HXJwIT}8}9N*Y+TV$A%2-pyF<sdOb$5WDxO7_smN9PzzNyATL=I|FL<l(uimO>%^VC>7VJtUr8~->ZWT(EE!d0S23Mo6a5b0xa5Z6A2Iu{kGtNsKR!yT5LWIOW4ojf1w};u)1HUl0z!@?JB8<Y-(Vrm}vGRRQ;<DmZ^OE<vXvWdM;OhDoqW#r4_%n@u?#6XLWW2m#&)J01^FL>HOAe9BP3T!L-2;k>Ct>@L-p)RQVIUF+10oF71JZi#Kfw^^+FM}KV~%$)YN+Mr3X_0YljV4q%7oQm5k8=!)N@~6gMJ~mcQ*6knyZ(tD9PfLnSd-qKDlSZ&ZM@0`th}1?{TpPqb#+BeniA?z6@3h5wJ)H42^G~QPiXP)9w)9p|$X$9yX>@(r|Qfq95KZ$o-xIVUO=hC^XiT)4K=39#TbOc-vxt44=a2Bi$q7{7tDFk$(ZqhJLz8YWcyq+TRxcpx6Tpt~F3Pp_MOQMX5)yeJQDvl!4Wb=}x>Is#0^M-E#10V;*BF4QOcxFH-aDlm;pUVP+jo2*@Wjr_Cw_7l7+Bz+8+GuHq~Ckd-&HHE-@*@ud*(Ku1MvNyX^lH2KC^X_vk?aDJON%V+4ii>*Ht3%=4wjOobdFi>M+!{H|-E*<kd&7wx_v!TTDH;tKBCFZ8d%W(=b_LPTt60@iI{}JaBYaz_Fg*xQ)U&^>pUG9h~21)oGt_KpBRUPgUDq=JN#&_Dch+3vg6^4N`#7}(M%N$U`<f{a&wtkc-5!+E4?Nb$BI}!kEmE5mYSpAKyGF3|C3H@t4`EabKLBe}CuDtle?QLbenujlTNPOGuUO!td@cJMI$ixr6-7PBS^aRa_zj=oLFS)_m2y+LXBI8xdOdg3o)<k5Y=FV*!yMt&jQ$ko{E=k@*G78~0Z6IJZSuzXm0aRKLj=E*rLN7(>|3a+#c1;&yN3XJ4@pkRnKvaye<B0Ar&|5_(upJH_WJ2s!T-;!<HmBN=!G*b~iXe{XL@gZ_ui*>d3q$Bwt|YgPW=(s}76h4S<av38kP#-IFPkq~So1hb@oIR%=FQ?~6Ns+HDWA?q8spe5vvpH_ki`ql;!q0*rnnN)iA=5l_pd*BLReFz$ZfaE9Ns|RBW7loj@;&N79#EAQJL67T){;b!0{HNt8yS)PZz*>?CKgEYEmr7@PtG8cY)jA;NY+pXg{7~MKIcn`p=#4MrA{;zp#y67;|Xnm0%0NVG&fW(oSY;Q4muxUl*V4uo`^?XeA`$k?;Ph5|T<}co*OO;q^y?YwfQ4)9-36C!E8m&Ah)U59IwRUKaw#RxB=f*Vo}i9A)Dt?T*PQdqM(LU18p;YizqiHIV^2ku>Ij7Xbe5R5Ul%v{0>?qrn33YD2E)hb#WzM*VG85AlZKy?Utr7Ky2Ag}yJc)=L~q4<6L=1=!`62f7aPw|e>)V?Wy)Hav#jVw+s5WNb#gP13R~1bTGy*WG(*(b5{O<Lc0tRa4v5ISO&b(O=Oos?rscr1G~aiE0%=vnowGb5YjDEzzAtTC}d1Av|we#7=k8!0h1DYv}ut->T%MUZmTP9@qb&AiO%>=2VWy3SC`NLrFw}rn!w*<RFW_)n0u<bzTzAvV%@HQMmX8u8)JnvL_OSpp|y{ono!>s~Sn4NGq1FXu>~mgI=YK(ImW3VJj0zXQmk_dIbbndLOM2sq0$D{WiWzjj*hI6Z!`fpx0h!33TicbuyynoQMH<<K*RI#4^WDHY;>ZX=FB^sKOFNG4pG6VUP0x6cE$RM-#wyqCg1kWkLTn>eJyCQ}nMHl=|XgWW^9EP;hWjowZ_1Ln(?1q4sz0JQIaYaQE0zc>x1WgADvzDWf^jL7O$n2M)Y^?K_fnLu<N2n7B-FpsgGN+%EwDtKJIppQ?qoJc^2X0)w7JJ3tb(AxXhD6P{$#!PN@X$P=I1Pb};xXZEHXqm%0l5l#C~6M*~MPoCHeiD_lV@`%!#S~Q7`P_2g1=AfPi!`oFPuBH?<_K&!x<deqH+t^jJ>>t(?!~S`0^FS)NuIuocu3G{ne7Ux4V&cCd+O23>C6NCo^V2f?c$2Mdi^~Ay4F8F#p=6%FUk<h(mLmi@E646|jriu1el|LrBTb&L&t#{YPw;nx`~B7Zv|)-E`nWTh%!bU#|9t<n(wa8a6y_P`;r)W0B+RjZ9$~A`pfGr1)MaRP3WN-&xf$lneo6?E$g`(Hj#hmCXC2-J(Xn`RzoKJ#+R)B@-0+e(hx`VOd{*QC_|CL~KMpUw>~s#*FDA-`A%w5Af)T*>&@~hD?<I{lL%;Mv4t0{po(6GWK%o}K)E}Tb4`rfZpYGY+z72|*t{YFapdi@`SPq8f(FTU|y2pQu2w?aed*TC*rf4e2&azMubcHR^`PL2cpK@Algoht2?{G6X(m9@uac&Q1MTK^L7T*Q)eGhDgk~>ip2KiAMRx!c_<bla7vD>q0SJ0#NwL!8fnvn%2<|CmayVs231ajLd`~Xm$(;LNO#$g;{CPW{Mw)GYTo-HT~W$YN)8)WA>8KqDVwgz9cnwlFF34tRO^KEHI1}5G;#7NYwCzG$KH$H?kX!vO#4fOXyW-hdzf3W6kyT=`Q%^MT&Tb54?ag}`$r8fM6B+n0O6aF-nt;CXsxgu=n4agd<camqg_*xa7cN_tNF7;WS;D1Fa3Ewtt89y40GK_~!S{R!p%U;@;q6X9yMUA1z9@(#d?W)l@4{qXXp079F?F>~(xB0<Q6@~=gDeT49lts`IWcMajQ464HZHkszeA@oxz(!p<F@j@0rU*lLR<iZ~MLf8}497P!WJg37bao*n#DMBJI^Cnef8a&vBF3fS>Z~O6UQW6NP&U?jSC(tCQK-?RpdSH&ncsR7kob5Q#)R++`3O~(c{dPCodsc8gMpA?zDqef!;q;3Ki8tN*{ljumBdo!YAXNoU)Heik^(C^cc@JM_y)y3c7;p*FViFtDN>kvlV(8UCIaNMze-=YTKS<A!(tUpYh07LvfD4peTCM#K>Cla$?kvtFsY$$Y*Z&T+BuJ+m)`&IA$w|6c9t2=!`{)FxD;q!wj2ckS-6casZY&;g1K2=;drwOmc<^ic?U{RkIEBEa?}+MWZ<h0YUlJAcTuBZ9Ae;#0_><_nWw^=-vsEuQqsLEh<3xwpi9TtGNQAWT_2{qR2p}@F@Uy@^ZZ@rUIrE>Xeq%BE$nDei_YPL<~q+rK6bSd4I7RVmM8cd4$>NbT9$@;s!@25T^v@%wGFcvF{Vt$XfOWtMiw>FnEwu1=h(5FF7+S5<}>8Tl>B4DDnL8R4gN~*fulP>@tVgYA;|!p2aQ_$^D%stV|q3AtL{kU3;N(9r6LRggsFHi!tYWUk!gt@#Rai<fMF>wWc?SkyrS0^bCTm`Kn(P*uy_1MRT*!)D@QFK5qX33JMjPpw@&QZ9MPp4vha=)O!h-D99&16VvE7R26l9e%{#g)m>kDpffyTcJdz|8d_w~+H7TG!#y?z9z{$xW;)$oeNBe14m18c~(6S6}Zb6PX=?52yNUmm#Uc~Y}uTw54FaiFcgW@n7PpE0!nObi95zGPH5o90-60ZCJmL@-bA7}Db(xyyt^RbYP^QYvj!n6z=QuVk;cIokt2`wDcp4Kug#kgA)l#a92!*PEWN2c`&K75Qmc#Nk)(to$_ty^Y~Yk9TV#2kHH6)59`f)??PajU4>7O5CBHwr;$M+{fer`trP7h&ciWg{xF3iN86O0LS30t?JTyt1tX(3o=WX)~udUQWO)Fi1JCqMttIL|3Tib6G1&m`O1Er0t(o)bY{mm2qJ_jGco43>zW{03I2?RdQ@W!v{a9{x2#scz|P}BkXE5?=zyy5Fn$lfqf1YI9usGMVxw+5)lEJYYaT+0pTZP=Ua!5mKMTMvOp6DtmUzj8&08P@;|7(teFQIa0*<9dyd@%C8JVFLVt1?sC22ImIUnREZPTd3}W6Q6L&z%d<i#*w2d^r0OUrqcJW(^XPm5$_SBK}XTD0|r^YNM(tf0C5@b?Zd5-@$MSES9>2h!GK>1oplO)v4K&wd@0{}x+AL#vw{U4anplrwnKcT%WeoU6Vrl4&qfgd3n=CH_7rtzIWt~-&b@4^(VI|!6-i2F_Gj+g}$<ao4onfZPWZ0_`&Bzw{Mkm|XI!^p=FT2FW<FtSb;$#63$DM`*3UD@o5)z!W)pg-d^Pbjj*d!uHmkRmiD{ge^tb1SMZX@4Xb<KA6F1b@-<1w)+LXLE;8e6S71Oho`P1zy5VTJS29#vO99-=Cgq#P6DdtwJct1?#MI0KV<*Ut)gwy;A(xM+-sA90PF4HlT&{)dlZOubKlUaDY;W1(NpexaR0i?O#_((TD-ezRs8?jytY3cw5x{9yy``$CY^|e`@vR&r!BRlsKnBk&{IhYy;U6!e(FkQu{K5j;EWB=mO^jRJWtLFCw+g8wM-dt$a0kAFB`%#&Jn~-#<Qs!z3rle5<m}AE0xj9nKP6=1PdGW!2D;88$hO!guCb1ji1qS15E!rA>^ae|7-Ub${|mB}+uMCcvYNg4piD3PYfL+n!^iIWNgJB?PHt=QXS#xappIw|+_@i8dU^MY9lGXBKz)_+)ExYIJB*4Hccy@W`dXQ0Zz8)hc7w2>Tum49}OQ&bPRl2ULGrNZXdS;_||O$ftOlPh|7m?Ln!QI3_kgLwM@%gqj(-RxSIxk<Ul_2=-=LoohcPMxkhH)VzC7qZ#@xUc6v@!~8J-Xpf5#jac@Fi`c3w)OHPW8NSq3^kv+c3z1*+`%a^S?w9DhV!gyHag4R!`K9~BdM_CHwUiNmCJh|EnF!o@7ebH`$-+BP2OZ4xv8B5Bk+yq+i>&7bnT81mZztSpBgHQM11=ZV{Pt=|Albk1q5)EHHIv=o;S}PffZ?>L(vVP3PEhB-Ew;`UoMIuTJ}J{K$^~l=b=kE0HQbDQGY)x-fUAc~IMqGb4=_Fo(JNgwouHCrDHc=~U|C+PvKx!QPG+!FFhQV4460Wr#!RNuvozZzGuaME2|IDdHt9^G$P{AJ2cS6{>FcD@+}lGi<vy3)esq1DfNUUo-V;F^GgCRtRVN;bSs*d+)Es!YrYhjR`y|XX9#Em3HLeccOrkP4b+D{OB;;AfM1AkT6v|s~1B08H34#KBHLifrUp^mO?A8jcF=GvbDus?UzG?eKzle^cH4o19$V7SkA)1PNp9<P6_z%GG=>%4bY}%pu$T#p@QkXqMbyql*CAj39DgUoXUXXT9Ty-e25KR#@dlYwSJ+aqv%D}I;g&s!ePO>qMU&jdAiL;K&dNrz%x7j?z_Co+;M1*M-3NCIPhc-ph?TMKHQqHONhD>6KTSzqZvxO4+xSlW~o=}PfMJeQ0I${akf*!xwbk9UZV~N*Y1F54`i>C(QA?Sqb5K*bFWK!)C&{>F%elB?OV)Z5l##xw+i9GqWbD%YB@8_fl8GFr{K|=X2ceV!K_>e#$h`<<ah#)0Q2)@_y5`xQ1@;n#Bg@5`nhRp*k)=Yz(A+tb3DayhP6oEB2Fg_9aIP{p6tHHZVfL0DkwBiYd7ZEwI`;Aafoz@kA7HAkWsO#5=0TKjamAg0z;!MvVL2;IE6>?iHvqvyeL@G$@;v2CCG~tu-b$jymy@OP?<#J%xzIvbLP!`SKyXH*c2QhipQ8|**#ZBfI&Q&v*z1mptPL?^Aj{bBbNy^Edm1ahWvbn?_t)xnceqg|wYKd*fpA<SsiwF=0Bo%D}obU;hi*6p(Oq&qk2-m*U{6|3jos}{-;!r>dLcwPeHm_-J20sPz<GSPy#nnAdu7x*aVt!JrQX}tc@-TK8KN5xzJ>)@niFXWzsW9WNM$zPRSCno{U>(rUtR|`|TLWXkNmb%t1q&Z;3Rph%c%U4d`Ll<g$*U2vh(+BP(#SsBZU?6%&8qm6RRV%$Hoq4`qBB#o=EiFY;fCTt<lcyBBN%8{dk68<M;Kgs+rd*M-b3of26OTO9Ag3Kmt34RvarU$UMzgtL(q-!?!jA<QM!^rfTNrG&!aVJ+_jtW8qzZ@nhKb@RbG{j!^KgS=!;>_)g)sRrvQ5-=`m`+_{%wxkJTJ`ZCJmPFw1a|m$fzo&%*HawFEu|{-EzXRY6FOoRD3po?s#M<<H@`t}-LgBH%JWs$O8uK^U0TrxgRl*GLk}I+IWW?|hp8x5%keCOGXzN|AF9HyRUoEep4ja3%Rr`&UWC>&%%oN^CTu{L@AQ*i@x?x%6DmbBKqQJwH7<ZPbbor27d|Zb)DVqhM3>W0F#8>Hi^mnfMvps{7b!WxGcwBed~gl`Jf%f&{_?7=xU_8u?ZOMu2m&uVd1p6D48_U@)w@w6H1euB_Y<G|YcZHZlWDOHUzBs%-&sW3FVxIcJ}1z&IdqdQ^1K{X#$rx%0{y(ioPiAjlQ^!BD60Jx?ncbF6m>cTq1!wDQW3X)DFTVB|hFl!5r|J_my2$^>9lv2zqwfyqJ#Z?Vl~>|n8LTqm2s4)tE&jU(iv!i@)bgxqsO4}3Qla)gB-g_xSF)M+>ZYsih6e`3IPGZ~=IQo!`ZUYq0$Pt1qFpjJ4XfGopL0O&wU9*JF)L(5fsPi<3r=ZIEa3ZR7R9O&9K4w*Fr(aG=cB%28}!(hy@Qw7ZmoaF1{AI;aeinCrUL{~cAQPg0y7U1D45V6G!_&ApvUnF{)>t`tyYd>E3?Wvaj2os$p5xRTCL5TFEobq>hoM%2F)4J@S&H9pE`hfNri2oNb6DE~bVP<GuU`TbwpHF=0`y@pBIA~Y^?SCmRfCwLB-$i5fn23n3G9$=fK4h45gtfuTq4OnG_<9+vB2lu``Ko8$ZA(RP23p;h%O=S;@CfthwkJszU~>yuH;E_SUF<k(yUCz^XBk2as!koEPjQf@0^e6La;gl_s|DL?ovkE<$Vhx&7bFQqH%uhlFvjx_f@DFI%Gk6_xjsqrnE|r-OW^VvFaa@d@OxDoo~^{CBiXSD>ah!`_!T2uojJ%nEk>>+0MZ&VRX4)_<)GNZstAB_a#6oVE&`_P$>tJ{w<Y{6(Zk4zgk-R=AuD)g?N-+(h6oBX$RM-Sg(=r3SkL9^|F6xzsCM$OTt8~uul)~SCnCU;qsxp91gW$XV8bjp_dmn9@_-h`BHSM2?>TC(MXzlfF0ll}uo!T1K!Qwd3)8<Ks9wdrG}FaPqf_!8xZmto^11PU`B|ZntyQ&*|8aNfs^7!GS77mg4+Mmck)8|V8l0obr;CG_=oyR<CUR$-HetoUdwXRDLxuArAgHRLcUCAfuy+al|C3ta3{^mC>PJBaUIxEa8a|zhPVGLj^%O4EjBoTXh|xYP9efXvaHCuCNkB_In@#<7bWWgYRTeTnVl#4>Goi>>dGHwd#}e!$*@*1yFRGRQGmb@ymgAQX%fDc`4L1NE+(YY!4)Bn>W2AoAe67uieDdZH_w(rmf>Bx@0*p2a(tD@?m#Uu&{g4$;5~-HB*1vL~FxiCOFmxQ#{<@sCfMC`C9M(5SR6%7SidqT1Wym=#)}0yv{t=XUBjSXc$9VWGZ@15ZG`|UA=|H|?&%puwOC!w(7Lw*6aV$V37f$RvC+4){;^{+3aRNRt`Ti7WC$?Y4imH&Izwx=ATw!Cy-l^W3i7grWtimul6#?gg7{Tt5aouu(543dW2d5hHAT}hFk%gwyEBy!MoK>1UI|Xw(qw#?HfLsJsmGHyG4dp2$a%-?zn*h2FkV7p}hoRc&aNf~PlYelPJTf5jly<(jz*1+RWARiRdDFlg=wp%FuoPcCa&h@Xm-weebO|TuqzP>HUTGFrma{#22X+Bj3k*9V)OODgjM)U{;9W8I7*w|_#%&1G+XCCxeNzdYn3Ol+ol^<{VJO=ubAH+pIjH9G1@k%7JC89urYpk8!3dw?Jr?gZY4Wf)I(pzYZFB*mX<E-#oGsIguh<rv#dc+E3rZO_S-?%@-iV80LV>Q9p^-62QK`=V8HgEOrNqQf0+9N{wti-)KGq**owOUr8RXVg+pva4-$+?r>dBp}pNV9*aTy{R0}|21#l;p7ly;D)e$UFPfJBOrW(j82IE(ew$OpSaKqAC$P&oMShydNBd7o{(7tk{&YZ;%DbhCybp_7%J!w{iw?xSX*8!mUIr$>ni_x(~AQSz>R5KlW5+;X;%LFfc^kIYvd<u*c$4-W=d&BKk=qOwk1<{|M^sJ%Dc@%1foJA$;S41kOi2nhVg)Q}2OOr2va)VM3YkMoL?N57y&Sho}ROyz&D=LodWiDw8E95mt4GOKy^Eh8Y~BYE<$JB@k%lV7$ePNyd6C_e-!`JWs;0H7GJw(brtq_=~N$*xH|wdAdEqhr8)U^TrO5gCW_9jdhE0WM${BRXek>~+E!(~t~`QW3Y_PgHU_X93iBiolO9LY5Ey@yMrbp`nQOmMe+Rxon)be-1OiA3eZG4Hg^AVYY|JRFEj7C(FCj0av#PkVFhKuAuWlCWwG%e-YhSkXnQI(VU8FpqqM6y51Ax_g)Zzx<omG2a~u+bbID=7E}2+f*&)&mp)U}MKw}or35D5f%6bZz0XS@2c$@O02UTZcP?Ly=4v)i^L)vuJp~z`28wmF_Q%wURjG$~Q!p`vpA0^PvJ%(0g)llzA8rFai8$6bs(W%-V8`$fFsXbpI*veep1I3L#yI3Z(zw)i=OxyR7v+DTuVeX*gAq_c7@CA7NYyYvsHpj$!mJk(R)V0w4dqN>Yj?iE|HS)cnYOUp0TErc4}+oHE%B-zsZ2?x)=nq8_(%@p+b5*>6D+4L=wGAE6%lXPSHZa9t`sM-Ww|m_&lmD?E&SJsfRvbfI{3u3aLxyFO(c$C>Mz&+?us{BQJnW4M;5;%4C=%a$Nc3J*K)mg76L%YeE$vD;Kw^Wo$%sSOLPrc%HuAF7sxj7gZc#|vuNAQ-)B+$tb=n#ih5;K%-!{zaV+*qQXKUoo`l}xny7xE!i+yWQIFM~cQW4{s80^1zp(6x^IslVRKDz*!1WmMq~V%HZ+#>EF4(M_`7?FnqmUv<UBRK=OWw(?Tk2+MQEmMl=M3>p!q$2Zj3}Dy=~Wg%u<eX)zJ|k%$-r;3_YMp#*j3BYKwBxM8=c288yA`iBG&KFOX=6k0!FdSA__#0vxmIq%Kpl;J?<R*<!W6WIueZqbo_veR*hW4sQ3m&&oxY^?giqs_1h~Z^Lbb)z*r>}RV2!Ih2Z$mxIXnYmltC1T?Z!z+s<xDBc|aCugFG+LEEk|LiKi_br?1)%X&Y@9a){oLpK4(nFv0xOk9G)GK4#@DOKF_&p|&sN=hy(seshVzj}otd9#P}SP5ia_LJ=pkEWwAUnmBi!3I9R^U6CovE2GCb&3y7D3J%g)Y6+32DoQQcP=dSLO@HK3RSLUjUc{N!*Ae6dzck@jyCIYNQV~#%i&5Vz;@Vg;LUMGmwD(Z&|K^SdXkRfBJieBMh7pdh8{Q>Le-Ee6#z%#eqIVB^Ap6FHbBwGMS*k_U-pzCXU_H7&%)b`Ei|ra+Wt4d<5h{W!{@&qudWlvH>A*hcI7uIE=cxH9~&ALWq$$eiO4uV0fDJG8-a75B#t1rF?cT24mK?1YT(9%c;T3ne`dW{Ew#7@3-hlpPF9x_z%ep+t0n4^dE9GNZY5{}#O+yI8FHakd^*Cfl*=}h!ipdFto>Smfv(Dhj=qj6*5tf9WUsioShXoMwRYeC+O3DXb;vH?Ii{i8V$UZ^dA0^a=MsZrYs|WrM@Txsru!Qw*198>UB(OX5;1J@6|UF#rR89F0rOX66hy<_V-v@h#}qEl@Cf4)$xgU)Fvlv2>j2g*C+F-EN#6&Dou^@-ymGT@79<yf&HAa(q?vL^Dn=kI8C(6UceiAN$%A{}wEXF9%#Lzc-7?JmFqzJGbRhToRJLu`rLIr+mJI!J_e|8KWT#m`HiN=kN*zbH8Bwvet47*ufUt<6A%qm>^qPx`rWw;N^CUUIGzRe?>o=1;;Kp)4V>so5FK&V_mEj{wpS5vZO|N5kBuHx*iRFD9wbnI0_OxwOxjHlgf@ELJ#bP@%&Lr?8o~Ug;nW|%Q3A;+1H7T2)2vXOzT^b(u7f%b_{-+nWa<}+*?L}dJo>Z`dSWXYyqtQM}OOKuf%nuO!Y7ly}H5b>rrRIj9I5~gPD}@96fb4P>0r_VC{b&{j>+biuV}2O=Ehu93w<;98g?A&^DZuOW?tu_XK)7No14;;Jdju|q6G6WQmx%(1GnGTqDy{R8z@jh2_!#T*SWrvZ@DP6m5+#hLcA|8DKftE6SBS`P_(Uy*lsXvL?h1VbI$rv^75C4GPU3=w?mmkqYCY?_B|cInGOJbX9aG7WzfJX`S`L-O&Ng%>O9&vEuqXIT>z#MY3mek+ZA+Vc#U5-Iy`l&sUKk>%#lZ-5c<3VH^F<a;R782N7kW2;Ow|}NS0{Vu#29fZWC%|fZ9h=%No;bI5l1rYW^*_U?ICB`JVxQjGL##eS11ge><UD~>nv4a!SBUk-TqQ&6=lx|#3|^7_2uy^d0AZR0(#$=DMG-~P_+SY5wq*8L(KhjGnH(%kX57q-}{?}b(AZr{@~)rK~U8yD5&b*67GjZ%B7XPGtyfoLgIo17C{gM0H&G&kOF}MYy#TGBX!sypxOX&sGtUdC)gV`ujb*b4<{%CG-Ixf3#-|~G^OKpG;9*ja*_|)yOi_Ws@o@y)*qKAyK^u*--X3@aVq9#vetMv{vHs*;=0%4(c15Q9LmC8rF7(CaA0(}hZKZHeU$8Ve3iN#-jMjcS_epf?#C2Or7wYiR8BT#(=!?2Y1a8LJWLAxxd<P^=kMQy6%@|h+>k5ln_TxARUz!5^NpxClJw|uDginj%m>WHuxnhBjL-eKdwcfk!$@G;fQWsX^j6y=+@}_?QPHldirzGs3d*Ufs;a6&6p&F>BUi*me>AAir^7;il<!9Pmv2!$78evqp~3P2sZ_6c4C=zuNU5BPN+~r~OzNLe*$^TBbw%9Z<9ico2OH?GG3d+e-DRl6rxw-5VB&nHyqI)?(1}!53rpdgQ+DNm2o@QY1RBy)LPrm_Dg|iZ((!;)Agtko48~><wh0#GhI~oif{o~7B_zS6Y$1axf(2yTT?h1{&ldsNe55Fa|5VO!!T^~Lg+OEZ2=M{K0S!c9hAL(34;u%}O9dm?IADYNY(BHnUxDf%gOJdLW^h`nHJDms&(Hyg4ASYP4;s;<l(jw}EdW(KG<)kKP`syowLUmQ(-1;e6(T1WZZ$zALlq)}4oc{p;D4l*#>_Jt=}##AtE5p@3+sf?Jz8q1$N7}jOgf})zj{WeOY1*n{QvnhR+!C~lujx`w9NibcWbMiP|7U6tqxySYqLlpj1bay>+(N)3gP_t6}6LA3Z+NSGKWuH#`@M@KFz##1?{_pGFm!c+B&D4mP!eI0Xs9)$nAh}@!^0w{iD4Tbt*&iq0KT=N4iV<6S`YzA&5!z5O(f70P8lpr1THD7{Y$CUE6lK(1$P&O+pzLx;)<UT_3v9L-(o7#3Q=?y1k%d^e@)w6r;77)2GuZl-@Oi)Jp0!lkT-Abtq?rHQJcjf43QZ|C-JDRn9tT7NLbP&KmtxMV~aj{pyuk=#-H<jP_+lq0d<>E2Y=!QPK&s5fTs&g~F7@D37~HB8Wjw_g+3>Q7BKL;cy=K4kAKwFBa_frY;nU@)o!!C|o;-Sr$E~#I#Exy&NNEd@q5`OkuR76&pl(*m4?&VOHe%?ggR)@)ihbCy|J{BFS&yrhY>ULWBi{f{H_Rm2*S2KC4hh8hdmdNn<!MNH57%sG?(70M<PL0sspr0MdLn^azEM%`LqpW~E~+v1+*qKXlA$TItMHPo`edjVd6CdC(Y8me1HDPv1zVBY8%Yd=iO7NfHT?EZzULX}<+o@;Q2kXy!<6QZFxQlkeZKx{DQm7@yXBT0Yc>JTcA3qSMhTsl1x|S;4y8>j8-uV=aL3U`qoOL+C^Sd99nm^3m=`(>h*Q;etXV5)u1rz`=a!^lj~Gc?bULs-#r{J(3D?W+P8D(*%WvgQKVCf;@ahAechopt>4ZAXL<)R2I;El*<AdEjh)>1yjPes+n0Nz@IpuK$=CLOq`)~_$mb$W<IH$Vr0$dceHtZHIzreG$jtlAyVRICebEMsYOZ^<pjmm0?mL$W%`4nFcf{(#-*NycSZIV^i|I4Go<#L5@D_xl+W>>rA_hq|FNS>&s@62&uC#q*<2W!nKUMPWTHbAb5_udOlDZhrBAt(=NV}rjs+pDQbAS0P*qN2v+?Ml+Uoad%SW`aSWE#ECvit;uEr>j$nq*xX3<XRnVl2X4`lb@38lR@cu8z(i@Qc`Dz%BLW5L+ESLXy@XGRhnu8D)gHG%_tjBzZnj^)^9k6tYQhJQ(LXbuiNf&=xoLxrwNvqd$RH(OT*&c|AFyRC&;i1RmVLw}u2rU&S#T<za{J-^nLl#&^p?;#CyPe{Hhm<-Hgw8EK>L-9o31GR)x>Tiw+`vqP^mkZ_a;xXNnPvhm3T!+9@$Vlwz-rL5P4eT_O6KS3}>SErzoza|l^7cqPYStlLa?!TX(+TBU>fTev`@UoKE?;I+PCFsQpxh|o80BLwGwGPq3){#EyFa&>$j8UUjlo!4l{lG1_Xx?w9E4Q%CLwpqr0fS(N_9%*`7o9b`If|`?fKr)mKGH*zrOj9RyV-DN2hZaKNjjMA;FrXcut-VX%dfwQQ9f{CuL$x55tW1PwUy}{C*#?EH(f7%sN@1t3``wQ8Q3a_t}vx{K7Gub!3dk!xc(?x6cAKjPLZl2LsUY*rPKBV{}MgeAWF$`Xr24{j6oQ6V8to#<xu?;eYQBWNipL{AgVsBakibP^TiK&%$nB>PHnut7W84Vf>8LB^D(tIaW{$h`mKXFz;1Pl}ZQv04@&3;ZXE)q2A_gP7)7Ce*-y%Dq3DnNQ5VU#f3#}jfyTzv7pS1#)psMjT4kiy<*l#zxLP1AdWt1Ps%aNGW!$;F`suvO^&enEq9es_2~oTlyftbBzY0BMaem3PwBi$s*>sjq>}M0P$$HPXT-zHjA(Q17;-Y76Gmnaz@r5v5DSqYA=Xn|@oo4#<p!)J7em|OZ4-9v7<Pb>&YHQaQE=2CkB$^zg#R?oN1yuzNeN=)YVJp)xt;5gP|O?=#vUCOo$*O*8ymNxOfRAS@}%%EIiKVR$4hZ4Afx#f&>4M2Bu~BL(gRfB1#%5?moa9{BuiJr?b$Y4=$<+(sbH=X?a>knNkTH}Q1iVTr*raDT~S~g?x#gKM({^(r`Op!wh@L14+V_elf}aPB_}m=ESXMJV=`?arPAgp(WMgaaUR>|>A1Lk5rUaYoF-kaiF8qNw`8(hYBRYM&KbS`p=*8&v0n~CYT<-(vMY_Qh+UV<g*K(VLrizk6u$(u@e+S!v<^J4izI_>Rss`}MX!sMGS`KbG*{-*oarLzVEywB7vnB=rVbc>$C~5Cxv@lliS`oomPQZdm)wK#5m37RJ4%^bDwQC~_iUv#$yk)Bxl*Z+G8ZXCdzi505|~&Q^ohukEYn4oE}C?4C8kma001bRVJh`CT`Ckd)QRt#Lmf#cHgrg&YefxWSEG}?*|xhFbDAVnV<<*CwboAZRbBNdUQhxT$aG02skswP#s#xK34+0pNF*k~Od`1)^6~M`S?)f}vAd15`<}NBr~?8~o^Q4~l8weYy09k*To2EwE4Ndzj{*d;q$Z)ZT^5(8+%}3k@6T!0oW@~O$=a}O{<T?{<Ie{LT{puIobiDsA+9rkDsg%6fQdYKz)Y0mutqo!?=sTo|2E91ahF56{(KNXb4{#i;!@cKF=&#FF6f=2H>~fwOktg%OeTwKi^;;FE|<nyYpyks)2<6*Ho$<3nYb80xr;4Kgo!E`y_V*XSTtr05u2+*ktj66Ot_NEw8T7bV-pDy930j);)X&YzOEZ-jwhI@^eO?Mb*PkA+AW#^008s=!$1HW91%z)@_0NLOOhavlpl10%F~KZCDb?}i$gTTkc>1&A)~+mz`y{5001=baexW4l^*t<&)%@GWHNWYYtBD`BF_4^-e*2a*#*sL&KF*x#itu;ix>}OFn5h`ZcWoQ#R6p>aFZXEe%(C}-dtkTM!nh-Lj@0#t6sfgTNMp^htHw!DvI-g&j{s)AZWMoU64dUB?qywd}?d4gZgGUYhp5&x6zd|i((XgBkoRp&C4zk8OY5?ss{w3E!Y@I12l|ImkLGo)IH@luHBAt@A^JlxNrvG2!2-l`Zx|_d;xLgl)ey^p#Nchif!S#bg*ItF6(}h*t)<rqal10q)b%*&rAz*9L1|d0WZ>k9^oE*CRwhYu|dx2k?fUg?WXKlPh0o+Gm0-AR%X9|Nl$R`b9?&Gv)A$Y-%afJe8cf5*(0gwaGDU0T|y6|21ZeMzLh8SH#ch;F|1ZkA}-)42WKNj4C~}vBAcahpu=TXtXQ;}@VyN6jo&t>R60FvA0wctSxJoU3*(BmxiuEv$w&&d5SqcC+$r@_&}xnFaGPo>;w?}r>4itoJtSgJl3N9$NYXnvCgb{$_XI*|Uy{4kkI>EfO4J3J`xX_ud{CK%IHc;kLCMjby9h}A9=?%Y46(@g-MFj(9z^m9{J-=rKmx@fNW8DyK8lq}MqGYq^%*r1;hI(th{PM`uYc{R@>R%^`aiZHu}mZ{lbL0(jbDzGu9B6Tl;KUs`t-ILWnl1?RHDCP88A6@M=ynS)@Hp@KMkX{-}TZJ&ag`GshH-;F5l@1sASvh^vRj<h-3GTn1kqx%8Aq&bGzzYkG*#l7g>RMdUN_M;(pM@2vxaYna2hkP?B3ALzYVdcx0%T<6W9|>UWTzJeQ|326|u2P<3cpz)7TWpXa-cyP9%9cTdj6tWU_XqU!VNBH=AqdPB~?+3kQ%kle0uF(2+`sqn*Lj8yM*!xp6S{e|R0wHP;jm>{d~g7>OQ-+eU=RdWk`%`nFTdSd>n`)|3U57~wf2E#f(*!+?qhzcFSYGHSQg2%xZhdlHFW!<5R*&$(`#B)N|XQR`Xx8Lai796m}pgB;;MQ2rZY?iZlC(PMWEO7Y*tGB;>d2d`MI0uv<Z5k7xUs(uU@_l{pwxmNZu$u(?-XvqMW-oU{i4Iegcn-pTC%s2dgGG-E_kY2|Bj~;rkZLQ$r~_1w+<5d2$MHw2&MMQYTWXZRv8tG4DbM;0rKeR%Z&a&Nm$hoYA86^dRxMg-3t#qkEhT`t`YN-m0s*0!WE)<NTRrGNWEe{fku6<b#O@6Z-&8kW6G&Ap>}j$>n#&V^GPbCd-)<(7yQrCEIr(+DpG)B%5mOi-d?3Etf+<WN1&Rf)+f_|sOa?H<X#ygVF(N?LQlw5h#PYZEPa+7)syivhZ|owWMPtxydK3GphyC=k)%IVJr5@@hl*^4rXKqYWRlBNijDlPgr<q*3Ekw4D?Ank*BUhxMep=ZD%kvP-ZQ#BWpKPmK{=sT~^Zu$GT%p&0)yZ(;5;AeCMy-w<3Q*RDEA0?}vURN1(8)x0(_!iUpia9r6c>aOCmd6+-q()V0VEc&(z|vlk}B9|sOTWh@D;{Fap@|^2K<DTs=iiN4T5vBXK~~S9MOw$OP0)h&i)Y^oJbByY~GC9R%h8>RQO(qm3zky<J+*Q^{el^im1w(x7I5KGZ9tN%<_z-L0T&(ZlS3gL_>Gr6`%kfShBkB=mQ&T+@eYNwl7rOfMdg{&K2Ufx&TX}em>Lv(P8|;m${awms+Qf6;~aWP(*f37Cg2N_q%Z1d%~nW68N>&hL~%cFgo(bv%J$viL|7&n;r%+Nq%f|Fy|AC0SAu7$<UEVqI!|0MLy;4;xpgIt#AS$gJ>~XFNspxUYY$K(TtFLc{^A}BS^RnYZXgk6)jMJ0f&PfIcY~ErE9iDRp-EVwlNjoq<A^cho%%$>Iz2?{V;F}wWUx~n46AIe)&HU`0(9jO9WR2|HaK<q}fq8N@5@M8(ZSs@hL^!#l5%z4JC8nC1D7YxH?{c6wSuHl9(dpZ@t6sER`%d$%`#DJF`+kb=(Bz$<YS3o<|oK(gza=)c%JC^O*X#CmXjl$mmQvXu&`Yh;IZ*6nZ=$8r`#!p0m6MlEXyR0*3MmdrdbsHYXs}>F$cZC}zE0_@a^09TWHp?JoQE#J(BsD`9M~PQ2!XV{h?z&jaBbZh-pyy9o*4`H`W0o$n^zZ@^gI;xgMJ<7FC1psm9xZjeOUSI4(L&b`C&X{vN3&`K@QN}X*kIyx6ECO;`IgNQ@jKxLE|`fZ8-VntkDNw6$uS&+(5Z9%2LLCv(_DgRmbAeD#<#;l1pg+{(A77oMnS#J^=o2Q??Q7ISXTcp9DLCU-i^RQl-GN8eZh})(tun0X00<a;`B(NP%uf+1P<6vpIcGEB4ptPKa+~<~T$;yDa7=?U$CiVqu_0HDZib7m-PdJuk#~q@w5gLztAK4r-MyI<1sXl7JYU9&tgW5wm95z%;Zc78*Ax?PWsd;w4x1AH6{fe@i_a&(6sJ%TCsQi90ELH5?Gr`hvg1PtI;e)09Fggk;ESA`}P2SrEjlQ~--lHuovc$!0ya$h2wUuy?hHr3Wu;d2%VzsxgH#qaA))$J3MO$HQK<K@m<PRJhv4`LRKW_Q^z*hsvTU=@T7<Uk}XW?%jCDmXaPVMDLb7RmbpYRlVfbKSLj%?-eJyF6r&b>j^pK7$6G8OdS1rqFIZOUvoy&+IpBF6;E3YA6H0Z27z)o6P_c0JZ|qaF498_#vsfs@H=GjaWz=9yY6?ZXkUN)o>r3AcH{i0d>TRBMUUpy)1H<nC0BSdCKRm20i=L;<|L`tzQj1+w=$!DB5Rv@>ISW(P1(UD+OkH)%#8J<@teRW;6X10@3i8q)c&ySWf`)uvSN*8*wq7EP>+FU(AP;v>WdI|<}yvk!L=_*fP@;1}Ivx1Lb|?iC$QK~!kxMGEOy9^QcB7pFfym-IG}@92}HqDn7}U~RRgH3)TdIug5;T%XG8d__$aDLP*-=A?X>nOo_Jj0(%Qc;}K>yE~Y;hYsxutV}z~Vj9+x4E4sPM`WPH4<B38?<)Ng6KriKV}pPg!r85zgO{p-T&nZ~)9Z$f0QHY3F@h^=79K@En>1&cWrmrX3bUTq-<-|mRd7+7L`j{8!yZ)%<N$4JNr>R?RFeC4Kc`Bif`De1Hpd8qEQ=<_-@(P)i8uAIEl0NE!+za}pr3RN5ElREC710b!86wv%+Ee()Yl*nm1`3!8$;WA%+>%RD@n1t+&kcJXgF08SrGYRKrelNdW@|XwkkCJvV~%ZZJXb6)(v}KrYO)EJ#xh@?HoYNN_YMf>23*nSm>dMRANCS=69!XQn)2Te0PdE!8+u>B$={|KRNve+0v}6#`{nK7XcGfJwtDU9VK#tVW5Gw^M__4V#X;@J%iQ80&*Nz@0B>$G7!ES&~$}OOyrH5B1l6=c8+;D{B#No2#$3%6Fz8}QprHS?ihegG3KN^sBCdm&Vl<F7n<UBB_B~ltvBs6sp=I*suVQ4$yp{%h&U+lfQu$fh3UCwGjndw$@Ic0kDED8l;%(u`adSNj3Fyr*xU<{sJXMkW1s56p@i;cjcT3MA_R^!;oJtVRn)ntA_?2pBoAd^&jp`FpmD4MjRFOMhNdUgltJW=4-g6wy1RBB=vTOe7lL3|tuOgAW~ogEdC{5lRG4Q?IE9$G-%arKUv{m5tvx#rNr{*I&O5GXy|%z5B+HlNiU0G1^5avQ0Ys7L9BJkmo+7=QlAQpk4;oo&XT-3>h+L5nXIK`_M9iy~KelwbwH>xe@V*FQqWg4UiSHU3Okh(i=SYtwm{Es2!N1}js;>322+#{{NCojo2@n$Y=?i3==xn4Sv||Y@O1&(`bzM81*nN|tXGf!sZ#^Bys)TG2@1}V>DT*4-l<tp{^P}*vNI0ECm?5GwhWo%1UqXW#rXMTh1g^Gz_IBM-WZGKIyEF(mxmmMz8B#}sGc?^pu{Jf(k*cA~$Nk{Fq3{dX`$h$O$8^Z@v(q+;DW4TDx}b5~TdEI^+B>IP<()VMbY+o~BFL4;65t8$ZlKS^aD=}Kd8`fT$Ac#GUfY=$g;uv-UW3vxbZ+W2jHI^Ev>b|G0ekpEauY7&5*VWXEBlFujQxA-+S88t0UXbet(=r*ZW%8*2vN%Xw?Dt^g6E~aJ6*H`N&#sK`~RLj1GU0BZy)E!as*)932zWfHMg~SxrP~`H^!Z7=ch|4s)7qlaBy1M5!kbJY{XE1h0*qm+XBc91wC`RBv;h23{HNYo@4%ayaI+k84gFNPY(aij1!VrpnpX8*^<xql{(}J4E@!($}Ayt*{TYfN0y{|GWOGw7dtljX9MAsK=bfTwwYJ^^CfiyNL(9ncH=8wU~K4LoB;fFn?7giRzIm-iZNhiR)iyaV4Ex>WJjY*K9FjO3-*ToSOk}Ms2h;t^1f{4i@Z4d_zCl4KgpvJof5sC&0z=a8ayZGKoNi;ViFL&72+?E;fRq$_aZ`_)wQ$G<I#=n;ZP|iZ6_1LMr;!$u%>X>nrrV^gRj#1xY^&-Bg`5Z2L)w>r1@yf$<bf4EzCX$B8aZJgyIjN5<C`b6k1GPvz9dTJ)vwkH%d0rGhS0iOol^*tauk}aB=5f?7D!H%f9qGd8|kJYaUN>@bK7m$%so&GS;Ry3oU7cE2B@sLu&Fa$pI;WkWO55UIGpLhed)3)Eb?Z5Qya{q^aDM)BFBoVG}2QX@AwdP7Azj>2{aKbY72xMnLC2rTsB;Df@bSVpt6pq}TjfOh&Gi3a<HX?PRT<q$e}2i67AWux4hS+7VVb(H*w)O1p$iX6z<1nYqP%+N)XVStG|M6wUbT5SC=U$h3jZ3@O#kmqcooIUOR%fJ!`6EUa9ZFA!j86(NQ4kz`w$IqovqoXDs9y-W|FjZ`+#KR2IY%y9Q(m7{Eu{^j!}f-MB5z{?5zqm<qn`wN$M9?=9Bu9v3b<d2$*QEu-blQb5M5*xvw5zbN@N&dK(MNo)`lxwXyyH6(T&mDKD&QG~j#Fwky36>4`Vp2QNXv%Jutv4MgkxORfpccQJB1n`H4>Ty@gTiI*!Z*kgJ1f_WePT`^=h<2r+<SqZXuUIyUWfLN_6o=xhwZNv111S26!pbVK!z-3N?mK38#mzs_AD<1k>ks;FrK=kLyVo51Pbq`GR!VyOvnxfg^qoZF9wj*OWvbYBifJ<4vCEAb%E$;cDO_O(xmJWF_}3W9AYA9(N92o27dyY(j|I|<ulRL3r~c+_KS#?Mg6)0Ie;uSTh7;c<q<szG0hb2h`aU6M#A^onIK{%J$qXx8J>uA0{?<{7{U|mW5DL4{Kz%J^=sX`nSB@790vj9dqxFoNCS5^l~M*4HZiq%&mNX<w-7)~VIv6Ufo|XES*E=C7FJURntEbqIX_Fez)6fz6;qK4xQK|1tegzb@SmG%R5!zVqT7<Vu{W7`;qpWtmgR_10i%hWnj3GoT80m()TgGAglC>Ys*`s%>&;j&xfH4?VD^^ZEij`AjzQPuP)5TNMXdc92yLa+f<iPAp}wToM0FI%zDh`NgLPY;fa&Te|M3>~;3bv%6C8O#x>bO--$~^%gsvWs*+u-!|4*Ha+sO<DYZTD`qJ<V;Og~A3*zV6qMN6`wNbzJCr;@&;gnn?BJTv4Q@7VUtqGPuf8qC-FJ2RPqptITUfMJ<X$c`7vIP?@OWT5SZ=rp1dD(py*dj^mOz51C=fM3n+p8Nz)a~G+Vc1C|wC=t-D3%vYdBLIdbHFSrVUYhs?CAlKmDh`CRI@3ZEnxsYAFOGNz!=%e#+Dc8tqPAx<L}6ODXPYnreE|1US^w!97TynktkLY7lCxD_&`Ht7-64#<f&={brX*E9pxBO&RvMF&{R(r(Ctw<V5ugz6U%fV{8)-vF1QB3R*?;w`Wh)R(mSYtGX~S|h0}7`V#@SeGNE<R^M8w!L_`;VWJ`o-cfEOiT9=12T`vha}3Ni^!Y<oMleamt8a#PsyO!T*KoBoHdoK<ltAP@kbt|!t3#35iy9^%a|tQlQhdet%#Drm&Gm>EY|s8f*ag{EEMmk-%1L!R>(uu?e$+TK$Z^i1ERlSNHN1cVwi`Dj~AFGu0$FL-y{PX3*IC4A?q19`7Ex1|LRk(9+`e=<}+e9hpnthIw0G%H_GPDhJY;zj+w4xC-}&*5eZtN7|F6aGF}Z12yF7v~!VU2isP^3F!^{m{l#NCuWs>XH8xB0zc2VZ+$}8#p-cW_U8DH;hhF;_GL)yz<3@#mI||K}N9)SaAB}qY6s4Vv}Gy0(EC@o>oo^?o^0$;}hTgwb59)JOqp3hl`N!%WnVdU>eIJ5k~`t4g+}jrL(dPgBON`kr4zykJMJSB3g!lm}jGD*|p-D-%3__@ordTLom%>u{CtrJ)()dROKR9Kz{@z%Y<Gl+d6RSQSY9OjX?#Nh4)nZnuwPb+uuPk97Z!(4cT7Dc&Vz+-dY)_g94xpJw0SGi)-21Ey}w=UT~B0AlI##XdfNwLa|KGPH*!aFPaLs)zvV?zFP{I<R@Q*>jzOITzPKc9ud3cqf|JN>{c`>YV|ats_J$kl+yQ`f>#4fF~6B)2p{HMuzeCP%slRch<3(gyX%ifQHo<lu|@#|(g}dt08|&NSjEn=ncpe8x#k?`tpWJ2%&UjLTh1MNu!Rl`XHt-L$-6mf{ZshHNtHqs+<d^9ng_+UZs`#Y@RPx7pi*LE;Eo>rm1%hEU4~U*k#3Yei15r%VUIN~jjZQ<@mbog!ru4Q)5Z$8v|z~XAB(i$hdbZaYt@}XSpkN}2eo+Dq^HJJXFD`e-v~4Fk~OKy6h^P91+tH>lmsYAB(}u^QAgutqU%;9V?3M%cZdIjyE5ek*Cp&(?TC_&0&|&s9V-}csH=g<5$H#T14%#2E+?K*ZB~v)IeN1j_$7w!{!TC)Jk1%<Bk{-=^Z!yfhw<nd*+8r2i?}Di6c(1HUxj`rz-~dzbr1?r+cq3((2fz+hhijV!Mwr1@$Z_mhlrJ@^HZkfLk}m#O+dw;PF8<6F>x}}P^Q080hb=5pkOltAtRFTEo%Biu*++M#E5;Yve>>c{o|&SF;btV#I<N2<@<Kwl6#xp(GE+vgf&=vC2a3NQ6H5be%wO6I#Xnxbmm7eh1LnXDx2lm-v|vz`rF>yNVRwcR01DA&^1qL0<16sJ?R6^zypQCxYUn*&<g>xHU?cJsaupHZ_!?b>+yFSEzQVmd6ovcNRb9Pn|grr?GmSk)nX{r<Lv_4ySaRd-}zLuXP^33H#(0aEci&MAG&3&Ku_*w0$Gexp#cRfNYgCVdX<bayw)3?zFgS3!qu4FarFw9X=%-=mFB)!-Oshyd&BjzTTR<6YZ=MFwhY@t_-lYm_tpz1d5g+rI8-i@FK*zhnJsj4z~_LOO?oT%T6!$E3&^e_pO6a*)uK%~1$#Q8&JZg&b**Z=DaZD}Ry@6&;6;0Q_9x2&u&^@wxDP}i<dL>9hRX6VT5T}VnhwKJVP^J_cLaOhMh(F$Z<DIx0NW~AgGek?q?@^>KiX18bE~f5R-l@r3oU5WJZw<gBS;Lvb&*VI&c#1+OmpM>1|x6?j%5skhbdq8V?asIL!JCGwpztiS0NF0Px4yHJU!$qCKx;%VM;RfH867tOgnVJw8}XM8d}h&N+3Y{7`zR;DE;r>pml5ivP)GjT6^FNfd^8A*5GhLk95zvHlsf5O2&)uD_7W-@@fbc8icbiK0rm-g*HQO@+d?m1Bs(8Aj^UEUbOqy3sr_d@*y(0f0>{wB*gbYF*?OKH4IX*mOJcT#Qoi%hIgh^w&!arz%k-WzRTD;vr-Ujuz3=fEvQxJ*FYj0-^q}#_?!|EWCbQksbelx4Q|@y`WFE&e5{fleOC~ZD!4etLv+k{RfQu7cDi)0xd9Z&D5RO_NIRWt(!li=E>yPZAgn`@8rhSMKsysPDS4@QUzg1jd+YfHwxUPcG)MkzpQOIc%54axZ^n_){8Ms<9>N>(Nf?DGM66QQ(mwv;BrM1OpZRWH66hf)I}4@pSz2S#4&hR^Y4Z_ux0Wql87ls%B{aYme&f0x8+tR4FtMOE1MOFZYHyd+P6*l_Q+Us*-3lyEza!1!$?StfUBE5zzeq^&#TVLey#yEN|AoA}gZLg{n=miYdHLAf^i%rwXmq0@K}jTHH1v1fY%W}fyI@gUX|-{49Nb6~nRhRlG69zsx7dVUkWBYJE#(@o<$ttsq<~1kQ`*T$LF?_qBt2AXao#qeDGiAmozP<6ORD9j8=1F2!X{8Py+_<BeNRTWy%|MuosLJnhnE;F1GyNqQo1d+_}hA_{Z20l(@Qmt1KlAd9^Fw=s5}Z|<er1)g#SQ2vKYkHbd<*v6y0C1`Otw|Ji@ce{^u&GNPjCtn6~X<EXYjvk07HZ#>M>ME2n7bRN*i9Z-}D+jM$>^+hQ`cNpZ6?k@Vjp$0-Qg0x{}y*WGeb{m;|9;DYPpVs}ahcb5&9aj&PrZwi2*A1B}uoOaUx0oTK6iikT~N1`>QIwDVX;mXaSA=oitteaAuI6%oHTv3Zzr|V571xBQlkRID1<F-v&zMOq~HRxJe^(+ZtZ_1IRvsf<<uBjk~$sz!7^}z=TYud#R*&ogqjsj1c$5$Liz4*e~3i(fb+MwTr=vKk%iE_nJnJ;bM;~crh4Ap%@ET#>C@vWu3>3_~0zSto*iZRtsOx5eQ8tA~uSIIa^L>pw~idmdFlrNayo`~3bT)y_%pTu@vfV19yl8!kuur;b6j7i*>r9F()UhsEwbm^EAeRhb0uE~Ot+fITZrwSKzM*f;F&sD;Oc<_~Ti9)9Ju83kB=pine0AwZ%u4%pdh&k3;aSg;U4a>izC3?aE0p5}#@JyzPQCEYvaE2vp?8*MexG2#1lb1JbQF24Vp+wwZT3RR*X304=<}mt4O%Xu$Eao6J#$BiY5UO3U!Q+^a0^0;GJay2Ma;pb}zP4D3$oD#P<(EYlC}RxBCH|5n0ey91@4ph(=*a<<|FRfw;J4BE7Q*3Cz$9VFIXE+~B!^`ly!C)5%5;tG|2$z(Cn|~<vT%E>?=w~n&>}=_ejK-|xd)wL&#W{d2KhHbu20g?w{2xN-gVXL0&)jT<D{?%-H4$Mo9)<tohFQ-TkmTKx1*f}0(A4$TSU~V?r@?1HEKC$JKaTyEsj~zc&=<jE~3Kis(O8pSz+}?>9XvH>MCS-8lNOHn+Nc=pk|X0O*xs=c%Z#HQQoC!J4fD@N0zD3ZG}#yL#%Oav120kvK(y9viHtkxj1qzdR7u?&|oj#QG%capIkD=1IS)sB4_<T9z2@RYy?x5fZqogSDvqbWRA9lgV&mgBe;&)#xSa(h(<1g^g-qDt|ZXFHBJ`#$LLXW;72{5<_UR&M1uJuNcg9X&_o|)yepveuHXS<4M}UCyVN+`lnSo0ulSa{f_hRM$XUKbkok|AQ>3T@CHq5$RrdwHR%8KyS+oYSDc+co9o_BBq%w{&ziI#_^2ZzB!Kzs#+4*P0`aps0{T6nRSOrX6OY7i){aSlc3@=IV(Thkur*IfVFn>lvNO1zI@wKm<x)`b~4`c}!nuLlE4+vsA!aV7e0V-6CN$0RsFn|=TvIJxy3WdK$a-=FdKF``)U#mh&kciO(`so^r{)Fcj1eXS^u1u2fG3oja*UFBkwrnOXMmW%uLe}jy>RFcDxTU?^vV~tV7n)8Cj?<FCehKwzQE$SGVKxM`spWL&I+2@Q18Agw%obC_=jowRf(a_zaX~Kd2~gV&^5!$7lgrz2L^`~ai34(Q0Pm_we>fl%IUtZNQn|fh+w7=Z0`!EiZK^}??O;3dAqgDSf>wpxW_#@yGYHxOKZp$Bp+lYO3)SyQ-&z}J?|o5S>%w0_sVPhJcdcj-=J=47zy(Je`{1WdSsG3WCD(8nGVk|YhW<l&)N9&Bg&Al>utWf`(tinzL_2cL(8h{|Xfv_|wF#}TnQ~~O3Zj!RlWb^B`+f$dd1*=u?dZ>SXv2KYrkC-L_e3GR?2{@7_`j>!`$Rb?rEFMje1k%}fLYY{btl=~H}J(o3rR^_{n|2^euGg)H6G~F2qqfG?J28$h-KIKr(K9*xbAz17HKJwu{zqMqb6AEk>szsn0t~!Z!LPiBy5S{Y9vc;(9xWhLy{sX8{c!xnCZN&ay=(D-y$N+>|~XL;vo0`kPm7NilyrXwF{$a#%W=Xk4)>#ZrMC#(zX$07X<)4E(6efkXn6q6m|41HbIAEodSfW?jony!q)G(_KhXE7pasMypopvu~$j7wEPZ)iBbal3qSh?H;7eulj&32_T>^Nh^YN;(1BQhB9KFdlVv`6<2}2q<81E|d#ij!tsZOa{HHs?OELj4)ToQw#9lbrU9#ZuVeJFaCIv>1u3`G@OR>3UU-Fb*KN=sYg2pyCnBk1W6L*u?(junK`@1H#Z4x`hE6Q?s^%Cn07rL9X_kHJ)&h|LCeH~>+(_g1KFxM{@Q0zShk&>GFJCg*6X{c{i^7n(<Ge*xAATZC-*y1X#qnoFxyC$KSae+(A7xX+wnWzR<dx0D3lo`FYpf3!Xj_2Re$CmV-k4#-`@RV^%dX3t+{n>HUtL*znRWH5TE`rAC*9lUBe-0RS2%Mr=BUQ<;w__snitMqTwfs%CZ%qWQQon$k7bCov+Uiq9$!=9XDU|!q$r9+jQO;*Rm48+R?Y`B!>rU~ip+SL-HTvDSUrGiM7FAgpRr!I1MpBSW8Dfu3zTz55bTqwPRI?y_fe0wY`PloY2Ts9X(0~Bv`|)YK12F$tc9G@svV>Z}S?cK{;19$LA)NIVFP+4G{Tb?8VK#?zYT-ULa`WBlDf89(#LooMCTApgCj-PN_ufN`s(~DrUwd5iC~gLA$_aSB43{IA2v))hS~C`c4RJ%6p{&YMG~-#qUZ{RuFIa>VieKW(V7dU-*}Fa_qBB^-1w3sn_rQf>W#i>Z?tQ2r=tl&=5l_TNS~M_Zak1jqy0cbOEmAUg2Y(I~<7wm6n-Bn2kWZRq0J$t2(Qi1k13`1S#`x~#IVj;hFD44*l94A{m2S<M#3~DPxWazZ>3%LF!}cKjR_>l2$aK9`tmI;BIk_M{CXujzxYNHhS913-0gE)n%tkvpHqbXN=yWZ_B~{_cyj!BdR)w0;83ZLkG0xluR-r^pZw^b~2$uRnuzk;i)y)~omQ;Y)S7Z$b$;+~IOJLgpGD~vVqn{l{Fq~<nI)u-0^Qch`x<6Xu-$Kac354R^o;IwCgVOBQ63)eb=`|(>$oHQ!BHpQ$_>DyQL^u~MvyMNuu3RFNW2!tz=52iKC&YQM;)3(Y=BcKY(if-A7dT<7|L2lK^w}5Gx{bnSTdpHf(5NCQZxSc&zv4%s(Nxt4($~fpSOl2nfD{5u0ZjVZ-V3l=Dy9fr+gsMAxwk(J9|vh1Nk-;hPb@~EE+JgvtX4<2fYqP&)_>=-)@l+${&5ZZ^CJV%P;6gNN(p--QL(Z6F@#E<9MPARGukwVBEk*c$&p<q%btyrBjCo%uOxCfluhg_A<v06IPs;}-~$Dpxa7(OEqRHcL;x!3a1%jgA|blfHkhic0D;eJA*#9B;|(yh>y)<qm~LYq&(A#|b5Ggr;*`>9nOPzndOR!<ubjsvOM<!<)XG~)ON^D!Pwg3kYpf)i#TzSe+Yor?hOFdla%Yn_Ke?-Xq|N%Hq3?Pou#_MCXQA$~V-e5DnNoLrTtZOedk1)e+}Bj`ql;9|Wsps10%#vAv@r3<FC`HGX&O{AYPJLtOz#XoKBzh@ezKx#$6EMB_BRcXOpNCDuUuQj@{(_yYwUpaZ~AN~15?#bWkgS*xG?LXXRMAizulR_;{(6V;CVwCgZ^XcT-!tQHacEa4gW0#0d_`Oj34x0>}@#~Y$Ml7f^H*LBxPJ*Dd;HJ31z+5>6iQ*k<oLW@(0r4{MV(3paq3m5jGC42(?V#fp9aEGZewq5KweQx`I>Eak{CVMI&5=0lm((S#sK==Vg?&Tn2Y042w(ikt#E~-ffX#7#Z(*TNOmh#4CZ`8rrigBmRoMB^*xPS>!-Fv7d-_RPtRuh|DREhDpen?)LUmg*S_4$z1|e$yufw4Z=>k5>e3)dB*_^pZ9$<3g$g$gI3c~yZ~G4j{>y@qXR=1RC@P$t^M!rV474kLv_CE>@jIO9MBZd8Ut%*)-DE_euhz!oo;c?xWSeQ76gX3Q)1!kXuQBtIzEpKNjP1lm+JHt05rKr_a$H4OB+T*62V@R##HXN&9*D_hBnSZ8bwcuu78Gc!(0qi)v&YHMm0DPY`oXMo;8JRjZP;yz^p9c5$c$FLRP)1nvG7Fu5{y9omPRkIArmoPW@q|q$li88F>kCzwKQb#bjiy<e}-=gV`~-i!$200UyKtQ+aMzLg}uB1)?FCnNRl04`Hr=T_7Rux|^4tl}}rzZISv&$V1Dlo#aw~K?P(zK{}kB<Ik?5qy7DR9SN24<<eZY4v>ezfScl9kDH@?NSUAAYLUNR4^+HL8QX7OyM77AKfu8{?2IBZyvrn9kecK2W8>Y^$n>xz9T-2tXnKTYiJsH_Vt-590&3`_oF`?{lkoFIMh+r4S+N00ZBTf^ElxYR3AW*K^xqT)=Vy-P;m;YNCucC<>!sr#=i{^8L%g2T<`mG$E8-K8R!WHhD~_fzCFLMPHkrh2W-*J-AR#4ipl8t0gO_s`(e{*FQaM~mn&$sY8yk-Xvi2e|3!7>|mJB7uhSy+{ry$V)o>*Kt!&~)bs35{vjEO!ZIH2N(u<AD1710s7ZEm|-K9c0W$a1BPA}>zFW1<4}UIgKi!kkzWVZF>fz{nDjCoL*aFi9*!zW?`(x9XXP2kp9GQTC{W!;>*Mo1RNI;>aJx@WcscnZ#g@Jh_xY*ilpydislwU+E07BPsJr|0+?$WWYu^xYqWlOei?%wi10bPECMn{kqV!XA1Y%^Bh67pS9wICa9wTU%@hhedGXz*f%;8N*sD!4LM7UIG$IMmCWJ8$`Yg-ey279N2Vg7Wv@;U^B_rF%!z#$O0N#7!<}Q3A~N1%JxUY1D@3vkTF(B=gz%<z3bF~qdnru^KO?>CTo|3~gZ@Swuy+r}^)F38nKvp^D24GKpv;H+%ih~USIpNf?xGf~_Pd=O?IXx6)G1KOVkA(LO}e?o!>Kgq_O;sFjJnbEqXxMa2B~hm#KE9`<qq?Lh3<Kp!{=(AD>!DlKwWM~`vznq64DiV5l7WHyCNCNau7(AHifq2U)2k7g0kU<Z3gy^mB(+Afix)gMGD|D#cM7&mp1V2;1N$Dhx0M&ejaHmfleZ1WIc~Cqnj`z>q_&w5Gh%=(rDG{4t8X<T(DB2C(~a=|Hw2zdW8Z)8lR}tX0%*E8~;mS&`<s5p2C(fv}<kl=3(#xPuNTuN6VuRTJ<RismNad*ydM>0nJDtv=H(KCdfggbhw{(yc2b7E1|<#@aJ(FMD9y;1h5FFmgWJPw-jNTj#)Tbc~=&1Xzz!+<BQP~!T6Ce%<ppLfXkyf2BfUT(c3NEOE5}f{9n!yaexWw$TJ)si{)BX$1~1fhWJj^c9<PD1>`QU^-4Oq6Wp5JuLa&o6jgldBMA)l5Fwk@U@U#@N?JVmsy+$$^g8R79lVAoF<<k+2l`X^it`E}K+_b&D&9prFj=d4zHk$|NluGj`HKw@$IK&eX}Xi4y%GqtbW0wA8_UB2X*(PW3ydRyXu&liU{$OjD9aWr?l#*8ohkTMb@*mN;*M@3(wtrp0JX;(=0mZMFG&iAgPUC*U{sKb!L`p5?*kulfoO&sqW42B-X^zBS_#kpux62Y!WYoG@3UrP%L@a<8U-B$+S1pJWEl^IwH_2wS8yE6%{*mG%Z_%i_A657j~XB#?FAsEP{8}n5N+eYQ0tV8DpMV$?*tUFId6)g!lU&ay-sqtLda?#Tta*l9^*o(xw%onZOm!B8%P`A?ag+mQFH`I3CWa%DYo;ZIt<7vjF7W|#EcwpYuQpsl4?&WD80|T-sN%|cQZ53qn5|%nW?1<IIBj%cKa0XL`Evk!WH`cmq-X5sM4kN2~b1|#OFETDtQ&ubDWFzGl`09A)sU?^m9;2d{o4`AJj!$p71+Xw7+>#<%((JUJlt>sl*}TJQ4UVGa3lXf4)oGE=;%A;&4EucpM#yy6i6`imW@E(c_E~SCsw#o%*40Bop!$$pwaT312fQ@koMEUmXpChp!1x0_B8V{cAjk$xyw1j#c;UD8N8)>TYL736K~#>Rm)aPg1kGOe|DSsAA}9b&+E=3g5od@ng{k7ocU`(6h-kiFTXh+hqHg=<(L9A{H+XIo2t+jHBx26n+N5p?Ts#tPR|jP73GR!4pz$L#^BhZGguHZFHY*wCEBA3AjS|nHxf)-<@r?)yR^^75PO$LQGXH?ITL#%!0f}0~}Ny02MAU1QIh4VW?%nP*aKh_WbQ@A2=(|{tM=p{x)&;)<=D06C9G@HHMKJJr#{o=>UMJol1^>^-;`jnGA1jvgHY$(|d4@m3!RMC?N`h_gmNNZiDE+fT4|gCf6CyYR-YaY)B~998bgp$MkaGoS!5T@{^d|e(T7~>g^H~lz*dL&7-L!O{8Us+(5zzs=2d4#2&zP4CiigcZ|ZTztbjue}nJ4G5`q=>{%{{WoxRaKUjxlRwLhirMs{J)w9>r8A};YSM+0dI5s~b(0n7Dd+~=@`pkG^277IsxBVv4&O(Jg;5M|_bzhnDILdU{#6yQSx-QtxOq_RQK2ee?2Nqzvz(H^zF#(9#4Ja=^3;pG##J!rLuwneCFs8O3&d&9laA@9zsd39$g0yEAo|iJ=&Zwb%>YqXdDb+hMSF(84s9`-Hhg9Y~zd%S4@rsN?W9ArZq@r|t@@u9$>BrerlxVDSZFHt-im<_h2_rsu(70o>L#NX(r<7S!YD!TBHE+<kdu;)fR$~;{8W9oR2)-1^3y2bd@?i=$Z0WB%Mu9tA-;bgE(@L7q0cSkpaLEWHRP$O1l>|XL{|FgNdbPS}ra31ukh?Nd$NF+BCKu-u&oJiU6^>0%SZorxO*p>8y-v(cph<Bh`|g8VS{mDE2nE-53%;O91gX3QsetH*4ZtNQi<1fhQ$*J&Tdjw&a`M;eDWxOKz2{xu9xWseE|k9c&FRDr$?d#-JGyV(50A4N8r{%lubk308abFyPu+^Ir-V{vKy|TN{o|qmbS2fa%kz)R-IHl)DtM~J4J7szrjmt4*&az`)#?dU5Uit2g%3|?;p_=YlYuiekd2BvLQOjc94!>cP^vQg6}Y)}C1?2a5d@+cjAQI4lja2Xm>vCOPVwXvVqPY^ZWHPjJ~n;2Oj9zUXYsk6I@IWxfUIx^a08ZSS8l(i6GN47B3my#Q0{E;C>s_`09gU7F!CPdI(dVCk(rz}XLx_5!Ey;B>sp$wgcyr|QfVHh{g{uC?ZuzQ`3X_6Fjpr6A8!8qFO2<ApeT$03JOhTLX>?PF?Yh@5ozMT-lxKm6H1}2BE#HxV-^Dwk~?an6a6A*-qn=+!WWu>XnkdY0!uJ}R-Z9`dR__u1$s-Uq|N0IQDv6{*^qBeP5u(Vn;1A8>SVnojV{U|rv9SgOFsd2=r_p8MzjYc!o45YYf>+If*yzB@2m^3A)Oj&eFBLgzG1%A>k}^C^$8u(oPUC}C~)D*4QO8+OX86vUIP6X+4a?G>=W8ccK{{v@Rs_g3pLhJ`}~ym2^Ye3bQN-Df}bq^+c!=^VhEHjVCik^HN$Upv`Zd(_9mdGQQ9Rjwq@c|Z~11bkLxg08e8EWN~1172xZJWIFsQYy%WJ9q~q!EU@8GQ@PcFoBb8_}O_&AqtyWIy=djT*s>Uut@t+(m?2szB=^2!1M=;$XjF@_w!T<J}6v3%PWWG|3uO^ewB#&`uNC=qBe$3pG*$a(RM)y^O6BHhduV5Uj#0NUO!u8uCqT}J~d$u42x?(NV)PWu4ON&rhm&h)eO{o{IvmtkfET<T&VkD8%N5X#P3ac~+mv}Q@4%|uOXdy3VgLT*X!_pz@awARd*`HSI4`~OhFpv`Bg3TiQS>y;Ge`t~i1rSLh*hvS|pQ}<5bjCRXUQ6<(RPwx047QpZr|BnycK-RBaPttbOYe@XL^ZN-N9)#~5OA3(1nBncXEcg5uHzb~>Xj|y!3U3XM{WACEViX*8^+p6;}Q+*cCz5YvW0mX!wp)koFMj{Sw#|{g)jzq4%tGc4p6ae9s$)zIr!O?T(5(2+e-zq>6UF5B#mH=89GY&`o-4zD-E`<c*)dc!LzC)T;H`qUm2V&M`8W0fhA>$TK%#S*O^1Qw5y+NOr-$xcjf$JXuyrv)Oc#4JxcEzDo3G>J|>W$C<1Rj9aVa0Bbk(hcGNr}W^c4KilkXnWh!DF)$J1DBCt`g)<N$t<)J|*Z2V+@oO?SU8Uk=`P(ZQqJ`k*D467T!>GEY>7<A)BNvVo<$&&6uSau&ZLO2``4sNWtL^6q!;awjkRqty3)AWtLcdq&?Bln6^H@sXfzzWia<BX%?&Vk-Y`+E_W5r(gk=frlFi-4S$-E_uvr%m||T-B)0MOq%5Vwdq|Jm)rRYn#}|Cg4Cm!W8mKtq`*J`Z=oAt7VN2?Tl41oBp;tW<^P~3G9ft_bURmJwx!ol4dwJE%7!+Ktz?lj4m!>lq@M%9X|A};w@D~Se68^meP*6jJ24-Nxt&!DP(@&{V>x#+*>T=JWL0K|E%Ni``7-<%w1PhCjlwy9rm?)Kf|sFB`p=Btu&muw-Sdvci=rpXOj^!9-dG4o`D&S5suW9WdU;VrKi74KWoX;W*d!-$}lr!lH{Ny*@9DKwT3{qXBRI3;w^@ubf~Tr_t|#g`pY4N=&qS>uEMo`OIAd6c}ln=1X>{`=psh=_cG#_1&E6s2|LIhG{YwJRrP!*7%JKBK@j=Q?Z96`l!U3v8zrltEkREB%C*UYDqI^b=F*wBx0gJ~icUDB0GCRqz)<hLQ~hh*?=wm=cV@4EAzKN`KS1=aqN_PaEV4j1nCr)TM)RLj+tQr0^vOI(NLvuM&i`1j)w?2SU)qwc^m+C^Pl$dk2hC!h;E)9WeitQ9l&z(K{2mR>7`!ey2p>4ejv%vaY?D%&v}{W$L(`A2XF$cICX{JzRVi47Qb{!1>fto56ITRKtYpEgcwQR=ovUlMVIF@c=_ts)i;KfU2XHs~35umualiDvWwAaa9KC96Mz74jN@Ry1vIq<ifqvVNO`4Ds2plyaJSd)qMM;_VhWX$3qw_s#g#Ji#XRJABTXR&>(`3*<-GfJ-0R}DMjiQXdB7OwS8=o1N)BS{S-@8%TECz{^*V6+688*&ej`MT+DWz-_T?!C{QS@`gd7+t~6Ti_>xA8n-OVAR9Rxci}ag8Of@ISf!oOfH>!L4LWgPHm}KJ@o%(t}I~pZSoz&V68$4fxS^r;({Sj9}EZI0pu}C~Rx61C2kHUCyDNIJhB7$&vb|sM@wfOWt`!8vGUJKxNw`Q!=x$v1L%-1^w7tV`eDG3V)cJ2}yc?)7*!?aqf*LL0W3Qh!ef>t_FRf!R1+NY7)%&Z5v_JFzfh|s*N5u#13s9s&Pd$848Z0A6x4@0GP>o#OQd|Uz<p`h3nr7B+xWk6UPz{C&Pt}$b6i*%pWS>QixqZs$x@vdq9kzq630Mj!i|>1)7kvl7+ZNGUYT(SXp0&Gt6g5Y1hE^2WTny?AsE$g}pj^j!61veAD&t;1!Q^1IJ0q|I+~aIwW?#hJo1ZBjgCVS!1prFLl=dH(p=LAXZ)1zUl!t6dsaU*d9<d+t@0Di6KP-;M?K?y)uKy$Ke3!9vqQCNr{p#7b#Mt2YjX+Vx5e_S0iv*S<3LF$MSGNy)Pa_dNNI`HHE8gJ^$2%^2@wkag|B%4G(e5$GRm6$0F6zqsJlqS%=CB_9{`5K^8iB$&Ym{8#({I<XY`CI}j;3%K;Rr%>4MgRPcmOiA4rMftCc9vv$utNF?pB0VC;TPK<cXzR^oG!-t^H7$CF&5ecqPu>2|~ZQ~k{!vpOE;Lb*y1Oi&1WIG~c6RpJHLi5TD8Lg>cN~uiF%o*%P(s;e&iT)3s!REk$z-3dl*95ottDo><dx0zX5;>M4MbUvki&H>#iGF*bm_A{c_e}7-dA-%h%s7jCz?A!CKXAu<U9zN*rMl`0Vm#vmr%mH4{&<z2mcfzX7K~_jqHp~Z8sSSsUk)h<LJ`IB>@n7>FB)^XG>ma}!B8rsV$<x#kP(}*(=j~bvA4Zx%w9h>lcwEfF^nb72ojLYge3Dg$K~}HiQ67N9QkoRe*+HlreMFhv)?72Ytb}OZyu~es)XL6H)ta8#lca43&ogK!i80Rd$(H+B)TL`Ve}J0&xr8syfAc^F!otv$udu@miN?Y1k=WGf|N0Q>{R=HdR`Z&&pUcoKUQM>3*#HKQ}g)6;xSDaYHQON!UA}jv$`-5*bpED-i_#0ky}M5+}J&jfy-KvA2%iXif}b^_bL$Jd}N~>V}Y{pppsID3OVMWIS8vCUlWBrFsc|Uf8xKj|M}(>L8-mWygs6#8FS}TzqbQ7v}g}GTVCf(2qTQkO8rENcrRo7nvvQCzyTdG#Y=>Xsz}dlsxpYsyARi350VFM&GhQ5WGyA!Q|Z8teC|z)ImTU7qF05CIg;8VnODlMO!W)CMlQcIqsvn>Xs)%>;s8aOn$z4-V+~t)>s_n2^w)Xzeh`CjTm38(mmvEfB@`5(0%Ago{hWPsK#0j|F8nGSs$AxoKTCQfxkN`!^CJWbFd@Y>_v;GEr42H)-}nvSof1UO-c#as?hBQ;6%mlP4Qkk(O7#C%@|Xo=<P=43a_F!79n6wyn6}9@GVx;c5X!A#8BOMjLqsTm@<#S#gd1BrgD8Oi+Nn4@Uh1-uX*#bhUf*erdq^obXF73<{u=MYYk`Mmgp*;mE$)ex2XCO~=GdBdr|Uds9M7a^f5}19o79^r&bbFMLZI)2)moL)=^R+JR{{6<eqCScgRVqqZ&Bi{Os_m~7R*05R{?BfR$vX07YObEG?D2fNNmD|e$$9KR(0}rMFrdbM|-H=w~n~%fSSc;{bsaceX=Rk*S_d|9q;{Wo5CaG%!8f#nb>#yxzx#en`eq^z=}t<`j*85eDB^xA8;IK?#Ea;Qcpp<TpM|Yfh^2Xf#XZH{@3k-4c>b}LE}PYP<6B9U$-0XzX}9_@sK892IMAJ;lsUN2b~_koQ}&MGxCGX6xm$QLQ3!*;r1HjjrBoe0N>MF93oniSX)X8eP?~?6yk{hO;PUzyb^PharDPcB_<${f;Ikqklak?LMw6OztIUl_8ID?Ae9qD*Q$vdg_mteUt4#5H`g2#K&STBKB-*LyP&a03YAI;2T33uJ9zhxkE+!5)j#CN3M|=F?jCebs&zz!A``NgZ2O?HDRqD6*N`gv7n&BFQUph?f><z0)`F04n;&Yb862NZW^c%J)V{CTmEof3z3MDxnG}=Romu=#AVhkSPx1GNOfI<!YM86V_)A%grK7I5i3p^C+7Cd;ZlWEfWTy2=P3rI$dck_+rr$-if)Hm-bR<rsCX57gd1_`hyZY<%{NhL~POIOK2w8itEteNwlN$e~K}UiPRKt}`wW<^NPd#R~Q1u%3RA`Mv8;8Hjfa`}uP-_bQrUb7fY4CIT0eluSTV^gXI;IP&>B;s&g+I6-%Lw*h8qk~ykZuq*uoqwwMf7ugBiF;C`O@G5)z2K<R8F`be;OfvgO`F0sf<qC7K^UA>?=SV@|6*}co;M|=~kMG<10kfD1M;ISScAw<vI}SflZT@4t8wwN^od|?APAqH4mV=oA5>}4n7;;{S*;cnM*M!UHThmDaP{bEwzBW2-{>&*YwL5O07}-q934wCp1@P5QEk)!xD(FzegNn1|VZS7x`>f;A6vkPLI)Tb2OPr)G?%v^i%Pe8HhEQ7Rx7RR*--`2=c$CV)1IHgC|CN4TpKx8vdaE<xbt@v0u0N$)QY~PYxJvRhSWe$RSkh5dS~C=>DPdOS*vh$r?^$V~tpc4;9W)C{LG!DSlp!F}@fA^<xB8mUuS-*sHo{s&i-jE=-;q;O4181Vh}*pw5O+XQnb7vIhJ+MTy4xKQ>%%-H1JQpcX30oT+;Fx)DFzQ!ds*!)^r;Z#?bS5IQ*H-HAzwIU;Ic>`6%~v5Gi20PD8!n|rOg5tXID6#ny@3xCv5nNzK71*lK8(D&%H$9)mACSQV~QP}-Oqj9EX`KkA?0(V}jm9{rhLppABWz|}Ai*dhuRS6KeSC8>+i>}UOYJHm^%CD9sYO!G#XuqNw;^d1iCNeTKxa6h9sB<fZNTJWZYz}IQRC1>bYUH$H6NGOMy8#2-+p${tdz18mybzI9(x@AuK-RPfv1>P0orq!^K%iSJD{ix2o|J-rt0$O{P8+kL;OiT&n-5U9bd&RU+Hn6f=x&HT3qCLW)iBAW{L0q=i<a`U#(oVueCemqA3b?*7a`f%$wYajkQInEAhSD2fd{T;4(&fGG(>0q9Rvw<?yMT>yi8Or=Yqmw9Jwb}A}GIgU_a;AEaz0`g6wlnmXbr=wJF8`OOk37E;-)@@+|qFydcuPb>sr+A}t~p<<e+?G?Ax4LlH#pQjqY33wn&>9(tWjO=chBduDrusxhT=m=Ob&sm18I)QX1gOj|K4c%>EWiVxz14CQK=rZ*V9u%bxfL72BNymzzfNZ3>Y=TLX3^5@TWFyIin1S`y=5%OBN%KXC>%{}ERG;NUxL7yOemipGi#?oh5sR#(B9FO#)e^+x|6IBEj$=N_dS!9JZEGJ#UvfrBegU(vx05C<kcK?fvP5%mAM>epP1}cZw5lV!UqE$8tIXIu~kxx|tHB-zUFP%02;e-33_&In^plc*6Q^>*iyGOR~Mjd^aBk_3Aerg*|oAIaC_!{T7hNl+W^4vKY!HvgF4&d>SIk9>DMIF7>jy|B#sKMg`9Efn)I$CKHRNEYr=E}bS1PkPMWSQ+R&1dPHbu?rNDV2!rZpxAdFoOi)%ud|b4F>0b5wqp1?JfGL@FL*XJCu)|sw+e4{`46oiyc6UQzoIrx5sq)QA>Bp)&z4V^_7^Dl{57__LrRAF-KtXy~y?}u(9e#bTH<p5BdR@ucom|D5@46Kz$$rkLywcBN}@fSAhDx)4MPosDGQMFiwlDl(!llyS=fz(`s?(-1)AvfKI~`Rwum=z#Jy*@3>SNxxi9PzL8pqTy{k+Eix*6EK{SGM9OrZjd8u7?+9}hO_$xUJSrhVeQQi#tyxEhenH7?^x=k1zV&k);awHzWRd0JQ@(JA2y>&Q0mn1vRbCLO2u?|QV7=NSN_f=|v~5N|PA74+y#^uS9=#=zUoZvqr0EJOVk;Fr6I8#Ls~NTq>{Z?9e@a0TrkR?<dto9>cA3=hmuCr6nADN}SQP@7X~bkZ+Y167Wok_Hy{g}LC@959nNbA6mSw}>n{z#eU0!1K@m+<9LXn8=Ax{d#P)u^%pTPbJNlzF8+^R!d)wVU2m7az8E20M$HP+r{VYzT~lfL?XMvl|35Bv_U1xBrK>5p+l!wcwKDlAUes?aTNnzEn+m#~1rfF0$sPMFVYCwU*0xDBp1L$#?Oy%$>LP>y#0V(1rQr7j2V8*f<>O(VIRuxp$B=P8>jBV9G+ebMEoIOTqnOPLd$wIC`SZYeOY9f*fh$i_9p?1(IjvnE=2FiGUSm>QAD_#zDD5@y@)-A&!2*bMS4jgwUpJXZ)xAW~P5PCqt_^T0ydV;|B1SkI$8f{$XE&RD)zS|bVt5g--Pcyk}U@R`kKEua-gg9`X84H5^}Pq-1#`3+3{O7G3$OGy@(@}5nosGwn@jZ?^zb6`xqMO?_h7|cL<R&_I`Oi3=CyM&x8{9^qTuZl^&su$%JhAM7LtRhoVBt+;%x%b~#@K>}KBCtf!xqHMAql2K>MOL*IoQEK8;`9P>m!u2WGn;*|LTEIzfu;-8b(_4)Sl3YB<k5TQS@|Zkdqk^Yp9Bh=R9l*i@7x8!8_yx6)}5umoWlSBCug|HQ+F-{+r{dZj=eq4#gLL--RnI!e1lBA6aR+u;zYb9)ih+A8cO&E0Q@UDQab^ST`uGyv(ynI?`6D8a2fIf-|4Qg<BTfJ+)jsOQxMC}_)eY(xKmF={Y>YS;JJVIyS>9Ca#XZ{4PBf}21iZ(wzCnkCx8Bl*>y#C5);2*sbYr4kBdg&3M`)sZ?Gh?IOG}AnQj(*ZFI~8VS*^NabTp%qA4^7bA5m0(jM+?sum8L5DsW!2DS@4$416?d3I2-u01$At6ZMfP-@)+>7vO*oO5|zUNrn&Odc*27=d<i03X$svenK%H8K`RXhF{pC=+$29-JPJXOwU*k@iT%&32vqzpe)bYk|OQIF<Pvi8mOo0Z+gZRHTZ}|L@Si+%Q1yz*zSr7plTIJlKyXe_WO+v2rJS&|I%v`jWWP!}oy}|0PDN>?HvDgJX>EeaseJ#>b)h=1R#AQlZ*T5oCn!BE}2g4k26{eigI%Fwxke3SB-T$zd$a3^1%=Zx6A6pHb-4<bh`9HSu~yar$|q?nqtsy1n0Uv>9ziEVPB`+J1FvOjBf|X~r2Yi#w0C(o&DMcwV5!8TMRpR|gwbE~(iWhPp^~&P2gVwpO!H7ueg`4yd2p%vnZ(M7pL`_IlOkX(K$F+T0Af55Emcfq+hxG;zt8k7`Brq|FLeFC|uNOG_%%)W)4?BRwV_6CBt#DZdfo`?p)af2#Yp-{NIj9VBjDFswT<&;2tXBA$Pzhr-x1-c~FhtUAJntPOw)fK7wE4|^f9fPr$L6>bn@7%b|+6QaKb8RO(j=wP#d-_QEeArq#)w%vt%^BP4#Gv$8dIf=wzcXxW*ajtyhrnli_0t4p@@J1_+J;Dt{`&coOH^~yDj#W8`cq4mNpwAJ4fk3Q>n<615n>m&0%X<!8WqUoibg3%y)t_Tw5SFKmX|*19YR~&xzfhpc|6WR?-82A1!--mB)@7H3#c6**q(tEoE@T#l`k^*vpskjvL?Pv3Zr+^4o@*UnlDCVRwwrKt5=|FHF!H6N=p$h_vj4MONX)Hije^!J1byTs`xB;bnFh;`rS0Rp7f|(F8-WOfQ@ZCbN27q{D87@Q2r_OLxQd_-Y6VymSpYcAS|->kK-0C<yKu%b&BbEEGjoB>PGk`t^65&;aw${{mUS$1;x4B}Kp!N|#3e#Cnn`Gaxf*iXu|iP56Ye03_*?8ZP0oZyTU^T?S@hlaO9hT^usYMKqpbnAT;IlV$$No(83Vc;jV;9pG0}SMj_j%d#3zV&?PdD5VU_vML<5JeWhMv&PP#5-HED%qz<{Y0g6XNbnQB;Ftaj<LRl$h_BvxbBOlb(MO&XJCR#hps)NNG~>(XP2K4z?hky7z6p+e&bWy1hFB01SZBDnDdp0ZmW3sriA_lP^txt}%RyQu7G^b@kxRh{!BJCb6bRPKsDpQ#v263yePwZ-(!X%6T{o#`Xx@@okv$ra-QkTuH(XnFG7FPa7Orbilm;BCPedvSv1iCs$^+ml#3634{KqOf<>IqEyVUiLg@Mi04U7}L2}U~P$FT&pWR&C;Keu8F1}l$DrLD5i)^PFA=(UTTY~_7|j^!tPv=>pU&>jP{grr|_Kn$F1|Fr4>Wk{6N+eR+B@X<$K8>1!GV3q|kCkeSiWk?^q0U?{eIYS|#!BJ~&4h*f5o2VW?FG0ELKT3dG`I+t7@NS8sCztUy)#;urtqX#k0E{P7vWkih0v{J~kJ>DA4U+pxjFm~BTC1+cM6kj8@$L`Gfr3VyS(O+HZeO&}lx#Ze-*4(##MgbZT{kp6-YY{V(gG72#{#hhV2uK3zA`<GxxW}=JM&J137%zD%yR$Z#FjA02SW0yg`7tv{X=STF16Kfa5g5vJ=4fyd=sS>}<VHMy?YkT22J6OolhSy{WZJ~>aeE9DAEDx%R!$!&Gl2wQrDru}x-)RaVL+tv4yT*KYhko+hjeh(3JU7)Jv=B*+xoCsUm>0)s#z+EN4Z(ccHz+O0XNBxo-*n~jrZ6r_e&O_Sg=g^qQJp0UHTOo+5mznwtO7;7d;dK|3Pfi$2pyY*kje4*Svo@AJwYLxO=HkVv;^%v1$4zC#0rG@;p7-t;8_6=kYi*v8X&z$k{p4vzX|oB8qtTmWB|}C$tp{Gw5H&-pbA>;mSRDG8N;#o!&=c^(bjxjEUn1HWjVXMnNv<ffn2S-lktYJ!3wfNAnR<m;Y((us|MjTS*J!s6;K4w@fABR-SgB2KN*B@)h^dUE}DH`UOm`{3jkDIgTV^BG#E{k4lr1d&m#}SOrxGB<QyRZH%T&Rg@b~*V@Dfg4r7s(u9miS{}M)O_Y~YVR2~{6ELOpWYFiP9*+tZn_eQE7r-zU^h6*>U?fC~oa>Mf5Wbt|SpV`yL+5B=D5*A^EpGEeZT}m9}<CO$9DIBeP4`^&(`{b2L1A>dQqiQQ)ozexT0GxbONr+avhqky0G7cOG1o>08MQS}>P|1)1q1iQN!z?5tpjD%nQXVA}pZTp$f#&2?1w6WD4!vf0v721;WP$v%Sx?%><)-7`m5&H*t3}Od%*mM(kYV3Cs65zRGpA8;ZQ`ZoQ3kflpuo(-#34w+QJo-qF1F&1w?6GJd`-83d4aUaan+j&>xdM<8VGTUdi{f`X^RyfyR~-M22r^X?%D2cm0VgorD8m@B#lkC84FKRyT6#+08)?noDlHoC=Ey-18R1jSh<X{Vld`QqLhS5*0u1zio<!6VAmTLJy`-F^A!U<KOP2P=tn*2<e}?#dHKY4IR?fEp=<5DB!KB)-eJ&XZ|R{``>a)_B$15fyvGv?PL<Qk`;)uV_a|G6diP-WUr=qpP5Q21eHb?4+gXCC6&+UjhJpqS1-x7$n-xh)$2HBXiY0fhU#c4I<*9x84+8@|>_N;rT+LDjEp@7%gHzbaT*a=A%VKzHOG-bS6*-#%9_wcgN<d94N(~J-y<(wygo4e5|6;hbPrV?PBh7kP;i>%ns$Kb_r~!7wDmBhStC5}vkG7EK?5WuLnr%<HM)W47>X-S1aDKu)6Q&EWmHu0lKG!K-lm<bTx^)6ZbMQO{-(`E)f{Nt>+%du!$y_u9xV^&E^fW^6kx)M)(>`2?bfArpw4U;-np!IvHhz#72U96<_H?^K$t&@#iIedj8kI<nQBkecjpLTn$6s{SY4oG_!61gaW#SBix7_Tl7EjOrFe}0OrJvY*k|ttLr+U==^n}HD-o8NuVBs?wG=Vj9|Js-P+|r65O(O;V+;3_ao`ik4;U^L5M5?7b@)Mma6`=pXv!tboAmmXcB|QcGD~8C(vHZKDHTG2Yn|ID~=sn@CT3)hPE{~Ydb7u|7Mi-5m>vpuf${8N5Nd*m(KtD9#^%xgDv92CVq)kN~6}H$k0Fb6Xb-d0x)bd*JuAxN*)v8T3_;`6~ZOz;2C?NMm0iGrkC5}UkoD*kXr=6U+W>oo~sZ7FHXmHUxl|u>RnhEWq#8kPN_;8h5YAjgDQdiDADuJJk%SThJhAl>#Owbt(BGbxoZc~f}i~U<DPXmj8gN)!TD_b>W>bt5<Tg=4FLoSnTb##vtkKTJU?)>SOfaZtY&|odRg1Lnm4L*E?+@4p-l-ahgmNodj<Y?2Oeot9sLnZ77o~oxEDC6Et^nPfdG;pd@H)qj_h(d(|(^Ak{>?imBv)7*6)Lt{6>ZeChTKve9XkO2eq%&!cVZ|*`+I6uzw<SYhn{NF)GYOJ5Di=w#nQi6&5T9H+zP#2ybo`kr#L)M%K4==fNWcxc*f|LFO|R*X4rNy_ZG^@xS_<~bs@?{&r&Kh*A%T*U2W;z0Is#h%g!#SrKZ@`&>?95&t6Nq`6=d)rn7(SAPf~_1a(#bb2xD933+ObV%CBL>bbI?y0Pkys_x(LLb>$_n<}J=47111U=tg{zunLG*-kEe)d_*m5)eZ!?N=yy#`5*J<lU9a2<F>B`9XJQ#7EWLyz;Y(&C%#?)1pHYfXy`Lt`(($cGqIC1mjXMQsidIbDQF+uIWE(R`V^&K>UJw&fk6B>mXNDN09(o!VIg4L1@Q#rCoQ1uy`h{Ul2!?=NsWw3osGxUvl=mjBtE>Ei~?H4a|3uN@2|XUH|QAmWIhkTRRrcQl{HF{VO!%y;Un`qQiis6phh-5BeFgI2|2``-D)6-I07TL<SVFtIP=H)K#rsuTKg7M5HHw$MsS2J3CR~pPrO7RBmqdu2lNU;yc&e*Fl;R6nlQiwdMa$afJl$RRKithZ=dUwwOyE9nGfBqUH&as<iaej6mHAF(L;IS1eewAhH^7jc4$l?T_67Z3AJem1y#815zZJC0%iDp7VN^A@=1_B&BbotU^lw_T{F{{9WuRSN`?Zk7VxA>56Q?zC&XiwIuQ2ZtM*rq5udcr=}~CZ2N0EvG?@^Z$af&e7b|dt(FtL>*<I!C4zszgH}?N8Z3z?sOopC`Lq)hS|MogbdS{vv>dS#fdzMMcT870YL8fwvOe2=_P$)SjIVUtfG^1EHhckJ8G21G=?;n3a!TTTiUp=BeJ3EJn4U6Ha<7~3%%PG|I#VbRQVIxVS`P8RIPNA|!<XWL*V8zpW)lxHcKoFTbO`qYFwDHZDc&sT!4P*JY+$@m@^U8cUCgA>@fcf{fk48Cu7;#I8(*wbX%Bc6wJI9`Qj67;K+0XWM9?RaH!_k|R>@;gpv114sm6bvb=3T&8`DK|n_zjEj{DGfN3=RSY<d`kVu|=CY(Y%yB9D1-k(LC*3)A>Vu4X)~)_3Jqld_}+a2+>Ha@L920%rs#e)s<R4M7PK41+m(wKl3h@Yp9<BYpx#(QqgU>v55sQM=z+nk;oaN4ol{|LNDrYM#F=uL4_+J<}RK<Jm{_krdkdfhla<1+of}}Mr?yz+*Nl%3_t?Q2;Zj^`D`@g%tFYnz~#`6quUoG@N29&Q&W@(8o8Um*LpN$n2w1o+M}j{J+Udo5M2){OMz54K?-f}eb6M3Yj-WKa87cWhT|g?*+YABBr+O@)7}LRHRe{rfXcrcbDnhP@%q>JNCUjn=Vrg!?O+*|c!^7@f70T95PPDg1YWtu3qTV`X^(JgBVS4&DO$uc`w*I-qZMGd1>t&v=rr}7{WW#0%xHiE^vKXx_1-`Dg^-IeOu|tGCUFFxA~bw=b6$ebW!EE$0rxS_;xCha49K8yHMEtXE^akHaC+j_8am6&itr9F;uUMI4f=YD2AFTI%YZ?wUj^_*)&@)jR2c;70O>A9&`yS`4G8!^EJhf&K#rixVI+E1jBQ@v7;M{CwNqfNE~q!C>a~34WwOR|lz03v?39S??%pX$6B5$8eU~`E7mtFg4G8A~>;l*V)mnG$+pAg<KlZhRVWzh0G8ysfLaQ|i4u`W<RUIa5y85BDwpzQ!&Wbk}>cnip7Rwhfw5jvij4BI;rIKJ$l~tYdUBb?dyute-1)1u4k%AA-r*f9VA?@Q*#aKf18y>Dt<%<Mnk?_I}#o;s(m5A8big7BtG2PWT6gBY!jOOupDq}JhRH4Bw59aY;FpmQUt1MoRGpT9RkLg8+iMmOZg~2*zm;nE&qzCVZ$uKOD!4cXE9xzXP@yRgf!(}^S8uqCyU@j28rFGb2u`ESxpu-+drQJhG!&9-q_u#pzXE`=1RH&$EwTdbV5F?PM@?ernmX6e2jturZY{m25gGtm37#@$u<MEItEZ5a~Xq<X+uB|Zb9okmbhA<5^#NihXi}y&X6jkMz4<bZ3sGx`-L6Ja#DIy&f>LD9;;(fo5cP0GaZR;_DyzMR#1U=q%j4IFy`69#U8T{P4#hg|h(_arcg1a3bc2E7CdojZv-2=j5O+3jc4I(bq(10{FNP~0`#u`0>qhHV#Y;XP;oFLa)3t?brt-*PT&q8aB@*sXYS25xDTA=}kQPs*}df&X(jGY~ajFynDEDIdgWAkeGw6PkUY7%%p*&XmYQ-I>q)1BDm2=KnVd|6#tSv6_43JoAaX|*JQvLMZ7c1KqoK`Mt4WK>bH?*U?L(lTrWCFnp0Bz&>me3$U!tE_$Q{#uQP&L5oO+<r7d4W^Nvf%y2HhhD`rSi`KtNRH02jEWT>q<VMnIhZDX9^*($`ak|Wy5ueWcbTJc?t7+mO8VLVOPtQ`3?JS4Ubu7mi=Vv-lr+L0BXmy3(%Vs7M}F?(?4G?4QW}|**?wVyO531J{$1PAW92eFpnlUqmgFA<bW-x0QT~MdlA)7OIKB%O=Mx6wa8@&6nyTRm?2<8oy=q`-(7?lka-9u~r*#vkHGA<i|Ga|*4bq1W+wm{z0(E_$_2CMQb*+`hsKcYG>VDLZDgl9l0)j>5qmo#osnpVH9>hDfT1lmk#i(FpOlUM!1yur8nm#a~)j%2%iI|9(fJJt9sxp|g)PzxxI#eCG-<dnSd6Yy>DlaoORo*a9ObV4AXthumTWjgvR9%H?HTpvalRheArN*2I3?K;R4tKUA#GswH3SA#WA}E<ctAN4Ql9xPHwWv(Cg1xHRYQ<{XU95f7s&W9bG{C4}@TXL%wPUF)7K^27OiV0f5P&99sh};jxtJiY7qQ<xU|(SN;d*pn7*t911M76!!q?YAs%a~Ti;r3@C<?<W86T_!fq?}NDhr_oX&H#eLj}Nt0ft#rss#@muml2w$b>5Sc-NS#EFWer)ykI4v=68{K~k&3r?!kkJMe_`Q74h;B#h9<frsx=cK~+TL{cObcqY9=j}h2G5V&UnpAG{*f&)BY0nj~rv|T_>1!VA0G8LgY7#lMKG~n+t009I50zerE_&$OXWPo|j01miVqESdd32h<(1C3&cp3q)GJC;d55CO`BG6^1JiY*jqgKi{YNg?=94>Vw6`o|9@vj_mtCU8O0Jirt+QI+{waGj?dKAxcB(ZQ7H4+26GCy<$fgm4g%_#zOKNh$M92oxw>LJ5T;c@rneU?jPWQhq8iL^>j~_~eYV;p=wV@SlqmlMlT{NQe-EkA8$reLBebYx&$`w{y<PcM;mqFiAp3sch$WaQ=k;Z9$VUsr+_-9w&7jne-g|rqR)-S;PePix7Hz9b?PtroShjqxGkR^Bcx0ojwX*&yJHu=e$Ds&tG)ZXMHa^_nvcdx;rVGw)6S4VaEx-{lYKapMQ*y{%m*g{mp+bz5T`Rj!<6shjUWs-sO}NI*yah2;;Y$vZuxcg%@&urgWG66vFA?qz_X6HzB34zu}}W&UQ+fx^U6sjB;io8Sh2HVJHJ!Ca{>r$Z!S^Cr4!*Y5!G0rlSrWnKc0!mwkSXbBa$%%a0QCXF;=@&1TcG$~kEAa})#ubwjNB;Lf4w$Si{v){LdviYrKr7`9V$<zQNTh7z-ws%@K1#5l)-fvqQtWp;MHDq_j&_Y0)%KuV-UHk%DCkZ7F1%Du0h38DkyeQQq>Dxyb0C5c2F`Wk*PjI=s%5J54KNtnU`ga|)~ptt}+1(^gXx|U6PuH|zL-}@P<bQ_Y4)S-)UKI!O$61vkVKfX&T9m1X#L`XoO-c-gZ+vih<amJ^!e>w-DiyvXXi_<~sUiPEz!JqX1O$lko_dTh6lFD~4zNY?Sl>W}4ob>s0=|Yxf;jEU{BBa3$oA|G?+Cm%ZES7QVhD8PI)C{bHO<glMcoHGO6c7{#(<G<NW-3Z47C}@?6BdZF9!+q3q&UihPx7o0x^^<&k=Y1k6AS~wF&#LXLlBXuHFxDETo~x?W8CU9uJV}-lce*P4JV}hF8b5wU{CBFOOFowfT%23No!?QxrMc%+6t)}8y9At5{Zb6A_70SKmuFfAfpf?<X1KL8M^<72p<v}P>?h%6h%=?Q6CkXUcwXDku<6fbKNRh3{I)KZ%S=DB(T6hEm0GRa-C|e%of%;K89@-%9g2#g>O~N<jn^k+TD_$4|n@FOcM4zPX{~S!%JcT&VQonwvtR6QNsf{#?bAIkWTyVISG!fo=<?H-qVZM!m8Gg0o#Aq>S+k!;C3GOoEx@^@5=D});Dmk?K$rY)vwWo4Sd$9iL8-GZbqZg@&q%evi}k4?H&R=sg2KHFQ8LI_b4ig1{6;%Qpj*&9|iYP7Yq!HX`=zDn15+J=X$o24cy%jf-S|o6cvI5OhmE=CzQGfgqT1Yoy;I2l1Wo0^e6A!^M6l9VkY}VUiR*&e@`@xyNv}87vadnWfPh~2nX3oqCaoN9gBuTK`mrd!5yIno~};q*l*ZM!l3~zWMQTpOy_>sYqiHFoYP~pc_J~3xL!cGXg?W*X5OH-<L_ELfB0a}K)bQ&pMA=A6GGYB>Sr(fLyk$>6}!cO^e+#)n0MdHEbe0uj|nOsqz`5h(*_7TQj1}&8Sh{F)T|#iruBB?SJhixYvVa5li<6>&^?FmhglOs?4x1fg_)oxr+p8%<bRBZ8@Af!=^z+>P(vHihy!CeU$)wg248G;!5qdw2kEO5RRyhU3!lYKVwN@PV6fOZ@AU3q_?>ucv0rU7eHySes0d4SF!02?v3@Z>OkC_T|ASZ+S}N4mg(@(Mr>hoP6~htEo=!2IO3o7;4l4syY~nGBD+m76=%x)U`&>{QP$VjQ8fU~&F&0S&CA0Pl)rW_9m_sNVjVh`G79y2MoMGt)=X5Q9+?N;oqv$ynVw5$!x%<f(3by8c%#en9g(e1x?(hJ4*s#mbn*ny4pmH%)3^Xx`T3d~=S7j}n4fG-H6^&s{6)L!bN5yEf@^N4|D9Y13AzpSCJVc57s@xQ<s1mA1*Ed`pSOKm~=2Ghg1E;yszBKmv2y|_(3>!>ceph?eWOa0NGd)-{$cJ=CyzdwFE57?_y;JY#wSq7}q=#v@pmR_5gw(N)-s^b&ajCa#tY8ppXp}&;dT7+oVzADRED)r+HVlGX8892rOE+VD*zk5xS<5QrnmREb#Iuk!8Y$<63<(U{D<Fo!L_zUw2p?ZFoNR>i+k5}o=&V`2zp!j8^9PnqEh*MH3M2IBpY?Mz5FQ(%Gx^UgSw83s-<;rc58Vava9^;;k3J6Pa)Isd(kG17!<WzHJ>Hfe*^drNzTvF(@)HL0@=bS;zT*kkDbJtqQR&>TvR~YgvHsgj*_URZ!^S4bnGE&Jdn}(XF46RFzM=`#4btFn9<mTxoVCzZisOAs1FiX}<XC#C5dZ)H0E0jP7#uhxl8A%RU?__6NYZ>1B1n?S&cq0VrGP|;$S9bB8N-lqfB}Jm0T@jK07)fi$4F1KndCCT>06hPG+uaX#HWyuvX23}U^edeVI!IHW*_OjYpUef@`k8xO}sT=?y&@w%mJ%wlMZdN$hRt+z4#UR(636vrpf4{r+nro8HJ>S%B7HmzN%>?G2Xt`MZ+9uAX%tbbiE$I$2m#}f&+8&*f1IpJQc9P#>iq<vY_%{m`|o%3ZCc#i4^icgaM7}?Mr(`E!wYtw?G*n=Bt4@8m>EnA7xZ`E%_g-yB#AN#Vv%42SOY*hh%upQE&G=EySCJHXefdWr`mP5m-3CGQ^o!6qCFA#`Dd7>`r8h4kO48Gj3IMcAuTrFm`E0ujq^<g@4VFLsY1`;3jjig?iH+l@rVds3lJ=ur3|0Q%{mP0xDED=GW;#{xn^6{)&TIFi|L=5Hq+?jQA;qE;3)6A+T>PBpecoI7dyZOQp4hxTyJb*r7hmGW$hy9;UullcWt;M*w@o^kUW*LnsCc@n4`W9Pfr!K-tk$>oiX(&nn|ipXBV8f->-AoO(%%?(C})xJET+s$jUcuvgkoSfx$gh(JTZ0fIVq@P~k&N{rRXapP|{_8AwR+5XCTFz2EShwdPHsm{$AB{4`gL8N`11RXd5(M^Lqk{G$-M$`IdAc+St_3&b;4U7ziqyztm(PHy*P;}WQZUZRxjcSN7;HJlu*j;QQ+r_LY$Y=DW+68QW?W<Kj>M?GO2M)e{Wqu)8N(Qw++1?o$1}G|U8fZnFOONJM+0qY^g#BtXcMYLHX;VP*jP<A^T3Xno7wpd5JO%^vl!dXwXMq6=lM<sp7T3f8!C6=MOP44M<dxBYn0?-^xeSo_jc^!O8?pYcBWFaJ3hM)uuRw6GYiLgC+n04<O7<NJnZ+&jv!yBuC5I+c$x@rXf~{%v&oR!c)ifybG<{Y|&;HEuErlf(>2LURR(Z@kz{a9VQ|yKYq$#AKDQtp`>K2DC6%$Hm0T>P|h~;OXv&#l#Y~K{-iYA<3jwtMQl0CqA<}k~d0KaQSOLPT&FPmsU9ivzE3E|1*VIAy&LgrQ>z7t8Fv*jd4=By|#e+vylY0E1rp!#X~g#kD?WSzV_O7qAhfHeGLqA=iT3FzlL^yg;_Go!2;DmPh>;!+|`UwOyx?gq}J8}bdV$=nN|mG!yD7f5|`Jww2)qbigES!7KdR%Bg@y)_Cqy>$r={F3Zam?+NhsCqq)t!zQ1<EB~=blIOEBdgWQ!uDXBjQ3)l2&kaK7D-Rdzl;U{Y%6hSzSsL&B&6dk-SQix91VQ%l2VbYikqNZ_8|}<(1&ss<AClPHg?5OW|y%f7HC0(nJZURl)NNW4fGQ@X5s=ZS2HVG%%S>ddW%A>29~2>4sP)O3TjhT6SH{4H+XR&awdZI8R9fBsOvFgN3{Q8CDC$v!j2t4_1A<A_K1^R6_qO7TydjE0@U0xHbo+i&almajUg&dK<g=8lgJoLoHfjbOSI4qIg!VgLjGh4B+NcjcPhkI{8@`rU4H>;>l9>)TJRgWSUi--S#4xPAAM?d+8@chi;%y@6syQ|>_fS)$B?fdj}f932iY&NS=I~p<z7RxeW`pCu&2e)5E)gD(i8$<E+4W&w%HtKW<M7;MM5%Cwk~!GI8YY5?Iwqr6^dt}5rU?o;h%U5qd@b39lS<?OY^K4ImFL}s~u8FBeqsrA!%{ryM=J0vmv=wMf9n$P+WjDL7v`W6~_OM8pY^N$>MT!6|&2v_xDdRp=5tUbQ}UrCM*jbk(*TN`5-ViXGp1hqG}(Wd6_My&-SpaRV8Asf+kOJ+e+7zsDTM%%|t@^rx16=L@$9M;1RQ<3TiU~6!Ey`wn3D6sn8E-CurT=;I|NPprL}H;RO>aJ7ST*zD;w3iKgf?*@U1nsr~phFKM2JY-SS3UV9KMs9><HVsS_8s3a%~?Z2JK$wGI2Fss7%3^kIau~~A#`maEOxTH4ntW61kOUIbbg7HBk0uU}Z`4(5ToOicx26Uwj`yWoqH2K+wEpxmK%q4r`jMLvd<`IolV-NSXfoVljzy4?a8@4m7lS5H-XR1vTs@>tyxum?Lxq&9nF91<p2{o3Qu!Z0{+Pi9(*pkNr6d4I3Kxzr7%8pTgxPANmikO971S}uh0mVlc&hWd=??G;l+?(czM|SWx2jZ0x`sWyo__&d}a+38;XCxYWYK4cN+Lu(%6uHGEd39I`qE2VnmH)JL*NQz{a|hmG)!ou#LM}HFhIWyDVl0TlFtP5ECCQU#(PfIUiyvgJvp-g>{;QXM&wu)}wNIabUII22)d+X7!uh-Er>eZ=IBf8+EdJrd`D?ExAp?#`o{e-1gI}>qbR^xu0Zkb!oOuQVoYAGyWf2c2bM3j>0^pp2D=;@sX*ys2?_LP4VXJIr?9#KRgwZgUvY_f-vq2C6_`z}aNGb@-rxP>EVNiDLKCE~vgd}@^=bWnF%_W-fOUJ_g13&^XZ&fA{jzlMyxGv?2P%(fgODOd+WdC7;J;<m!`+8P5=3%c^tl&vwyFfBAX3&ZlDWWSY1f7*Xov8evy|4gMqUraA%>xxrEea(1rv-2i&_a3>Su-tb*Q;w{c-f6CIR_`9l}mQqh7cZ<e~GRf!v^A6NHA%()~D=d!G`LJtRz#!Pz+SR%^WD!NV{&Q8-pT1HYPk4`w2RI2^PL$woDqCp`;FbaBhI1WL%#XV!)L`OCXr7uiIL2WT!-KKp>{iglL~ONIBMsHf90DN8mqL$4;08aaU`LOT4l6{~Wh}ahOY)24nN9)@-!`1wg+Sq(bQt7|-OLHzez|or=>1+))9jLE3hCop4jA;3J2wt39Db_F&y1`F1n=tVko6Y1VaHmRWwR5q1uw-e7h^P=HV7`+4@0)!t}t!(B%0oMxL~q!mHee_&-?<{}U5DO9nQjd)IzJH4}yNK|{#l;wEVv-Y*1(oB68%`mCtU~N9n-$38ZIB4F(3+Zz(vwqIsM*+z|i@;>+#?u_CG*fJ`<#*Uo7zO)?TjKwYan2>QOoVrWgbrFjm>8AE2S|!v0h*<X2cT}^;~=$Eg6fC7%eYSGW!#(J>MK|jM0v4W^Ksk6rFp}6X<9&LeJf+t&xwZeDZ`cv9_vLiN>i5h&xczDGsgAW#J~;R1M(&OZ*1KigDEZ~;TWfaomos*ThP`nr}<a?@wJgk*;X>(_E(ELklcmclIcB?D*C+tFrDvlm6+MTg0r<I0eq7q<N_z!oO_d05Zc-YQ}<Z4Bx~w?<P;P&J973|y^%dWM`Zw8*9`B_uM$K3fAj>0DMB4iOi3&U8U#nCqwZ<p(A1%tEhbzks1>Lv`{pZLqIc0`>BjW`?7P!L(N8y=@?nfn$GACIvytX#(z1*chJ62Zksx{kE2OB#7he+VRAfq~Xv-SJDWXeou~sQMQg$VxO-H{euEgY396UdG*s3JgJITU6H}I6;z-zl%iOknROY1*Q;XHbTQ5(q^*L-_H@d>(%DDzMzH>X^e!_??tdP9ejgdXeR>I<{oMmNpyY*&*~Zo`cA*bhfP2SKa)ddFQjY+476(PKS|r>{1)${^TtluBqC>+DMaYgl8g{6um#hbeSOOArdP^(dTU7%(B3ibl^8{C^tYToc$+X^KxM`s6qPyG^|s^Rvy&HXJu50u2BP%S%AN%v3J=Ddpg*Yzv9t{6a&WKww4}6&0K`^TLn^PZ3HIE66#dLuoL7TGlv^X8L8sIwS<dB29DWD+C+lOZd*${4cPcLfvYh(fl`6x&M!@0ArU8+QKB0F(A~k{@b^%4sa((E~~%(JgVzk1KkphTPL+ULj6g9*6+%P46HDl8<`U@O3tFa3;nn>ufx}8pqRgv08{t{H)iD75n~xGP5l8I4wwt_0!)05>6n>6Eq9=~1nx1@C|@DhtXKyxjE7JX=SfR@7MS;jnG(MLcaW7aBWG%oye`{}Ybp!{bc{@8%sWow{VzdlyD?Rj1y>dXY+0BL^G%{o`tZ)d|A^1c(1vbjg&xFwhF)SdG8SmqDjdWi?$T(&yb&ntA9Ofb74tw809u841unf|6N%qAbp<dXd!buMjR|~Q^_6DZZf)#fxqlt#^37YFq!i~K#{l}*hl2qlc;U<y24Id05iN=rZVIkuL#nqSQPeudTU_$8f8j>oSXLdpLI1(IDBBh-+cyHGa#|&}4?@QVLZ&>@PUJ~LX*|X9UaD)JbQGWGfilv-QPO@PNeKz&{WaEXnD`cW`*FL?%0k7Q7I%~Z0;!2Xq-*N(;E+VL1~k$!M#KzHe*B4d%Ag*fVH&AuvZ2XcY?X{64MELnG1gR4j#+C`5F+N=|00sE)?E|wX>)U&(MZgKn~)fjNx2bjH8!z$zxEo!0};3Q9@U>UA9N(uTH)2r`F4rmr;GkTk(edA?XT+ykbUXOT+7cF91y2VYsuwpRZ$C=V<L99wN^6ua=ndFtooraY;==7aA(<jQMkdT0|5F8d<_tmq?B!9$Irf_=yl)$jW6e|kT_N(Z3U>}m8eXU1GlZY#hf<)(N!>pxxUz-kvhxW@<#y->#4b<NBWqqE%Uccw-{M$)3`pjV`f#4XKWY78V-%*rhdf1{uA5n=^1yn7E}mH$D0<#!zQmb^Xx>+V<g!i!wL|*h0qbWQE?66dqfc5eZjkg9m)cnNly2}K*>I(Bq3<v`N*OFbF~0~IgbN4kLCu3MHsWV23VAPaYKF6Lgh5cEB4%-r+xCmF;JU`XTSp+tx$ZZ98JTKTHLe1E|(JU^wy83dx!4F+fOm3k@1`9$cM)D(X!1LLnt`-;`QB~F#7egg+DXZa)}|Y9usbxhT_POEyJ-nrM@PWT*E;IAyj`dMJ->B5r!^Pashz8N9C)&F99Qe`3}xP!=u=_dxRPLR%V3lt5>8m>Q7fi&N)Il6)&52+1i7J$GQ66$gDssh*HBjYDRrBkFqdWWBDaC6A-rv<K+k*_AjDm(Y~>l0cZ}928KUsUK*u+Pz2)dG#XLsk`SGOk(j)hNoT)08%gh;g9$I}<qh7YL6jI0Cg}>^^;CkpmNv`7kE8&+APKFmIY}}2t23B!x!-pSVfKT^a*(AtazOT1uOfal4w8Ik?a|q@`0RmQ^xb(RmzaP3`iBUkQ*n`VIhLzWMG=AgZfqADKTb8D?L3J!J*8t6Jq!9rI3YQ8J6exnIYb*C@jRZ}xvN+X<6uJiK5ZglN#>qhZa?#$HHRcBkMx!j3wE@uQj`yhdo>2lAy{9`1phMop&(%n6Nb65HH4`iok>)<0e@VXg1T??{81>CLGcj3R{;5>LdHM=NTuX-h^k&;L>tK~8P9N1f|D>aEPI2qRSjwcq)MwV#`~W9TdQMA@D%Cl6VaoVig2{5ym65aocZ$}y^=dwnAk&hG@=IMMEHk!19TK0+A1%kHT=q2;oN|?m)<=3=NkCA`kCdfgX}n}dE>17tKVzgA9rH5y2q6gJZ3>Aq3MKDts>n76s1$ZBU8EzEQ3oq_@jz(D&=wq{jTDi6x8gUj!AYp-J(g{%<AU?uyX18IpYVZE2V)0<CQS%`J>lx_!GsVNzK&BttFf3lw;7!W{wgC(g10%9Q({;D!0;n1dv3$&KAYjpFUGQ^q1(>qDH_#kFBk?_QeGI1n-i>oQv-k-X~=qsA_f2XW5>e>^j{$W;Z~oWkq&IrH;7U)z_S##$#)MhJl{)hn7S{z}`AnV##dacQids%bei|O>6&GpowP&!yCPqDTJ2W8xe5P1@8}>>icx!#RJXzMJNCyg4#i?`<k<p-1w2<^^hwq9z~mCY@v7EqI1;YlrZpGB)W6VMf!W%$dZB=K&MQR6c=lZOmW!=Ian}c)Z|c0gu*Vl#b!1a4U85To0G_LX^_Zj*M#!|B8uUP*|aL(N}cCr00~0kHpr7)Snm(I;NzhLR(RrgECvMoxc@v?5*GypgLJ$oCv$e1Q5`O=2{y1-D<MF@h=~9!v?6Wzts6z9agB-)|M7iRbi&&0@9L148bsL?r24hK#8`u2sK}$Wj4RUz7inEjzIF7%2Kwj0R1FJZ6EwHf6VwBChsUGS<7}^yY*aG`DXZgdI{d*4kSzuajND`FB6f-=_b^o&lJiYhV4yn?*%Q1D>p#S6!=jx^5;ic{G{%xzRf&5ueu@kWnIt#VT18F6*w1N2Vq37uG#H$GfEFuNM<e16Ri7fwLzlM@Io0=vjkn*^n$^PnP>|e$LHli=p@Xh+#Fc9VHsm;FRyH&MBoRj!>_4uf9xi9L==`%9`#z=&r#1gOBb3>z3w5vvAwnjVV!En4qHn2TlfzRn<ug}J>j<=C{Ll#`V)~Y8k)2mGlnm|gNVR~2_YXGz9BkO~@lM`92hmf%m<IqgAwnmOdjt**5!xM7f>qb##S-uTNRG7<zB|5e5L4#a(i2jUJ{7i*2+{;rVmcGQ&R82wK)(c6k1-r<e4Y=kHLkuwPV7V|L^T%#AY0rX53^_+g^&Oc3a?ikP`cxqNVK5UK7ZBZa?<iyi&%&!5cZu)lwB`?3~-B~qb^noNDpzMGwqN`Fp1>}3|ekF=aB$I?bM0X>k6dMyx<yG@T@{cXyQ+(X_Zky*`Poc(S^<+YNwN%B}4@MVi*q-=sBsOp%UKTf-w2%vqA}P4ix|%jh=mpfNz_C?TWGi>@E0xGINFI_`HD=$&wC&Ev3B+IxgSoC28+-C!gSQ4HRV6?KHzg&Ya9r=3x1PPiDfv7B4#&$SVQjMP96xc$eHcX~dR&6DeEXCjK4$M)R@6RZd}>wP`C$uq2Egl37$i$cy{V<i%FCt4UK!@d|mHnAg`}b^-}w&vCEysttrfAoUK&{HI>G^3Xk?nBX_f#ahZQ=?O<_7E^*Wj;%B|U=ExCG|<bQ%K;!tcZ|Q5#vRPS0n!=}1I|Pqe)ZLWn@YgWJ(z|8ZQy^@3^{Y<gSSTk5^z(7`4p~P-&`0X-R_V>hRTj!g;$ElJvMR+xX<csNLc?R;^v9L4GiT6U1&K&j@=j#^k;{%ztnDc=1+huC(>svGzU3Y9!{zI0>vqAYH|nQ-0wEOm%W?lnQ);T@c#{!<AM93-7~#MMoch9gOJ6P!mg1E;EYkR(1=#vWCRjf)SP0^w`T#%XMIn1>QPLH))HBfrRv+`gOjXEW7+Tl{}zM!ADA3+E~yQ2+F0{hooyzn%FW9wiYO(UsH>69nD#_#5kDI}M$PqvE13SNWkD!?q`#s+ev;fN1V0$5x2ofllZhjCSBa7U5BIe=H?m;-6=hhgL;h7ZJ}?>;QWkLkU%Ce}ogDT#?yogCXCw66Ptb_l75e$efeN4j`1)tQTHvRN?Pw5*<P7F>Q&1TRIV3vwHj2rs(tKX!*SQ};)-&^YTl`(3@IS`y>{Vq*neZKKxRn6<3>*A+tZsg0n53#j2Saz99UlX+UWN!v($&ThpV<>hi1+k<5qQRdEjz-J@RJ;fexFz$&!!;rsK;E(d+-(1-qdxkx~XpMClz$1d*UH800|92>tXc7K=&$e+ix9{^t>H&5hm0sXpT;ycx8SnJaQ|#gD%UHe$#-=5tK2`HC2XOCVS-ihcGbSdv)r5bOu$yu@1Q>)_8nxPQ@)ps{=Q?>;A%X-?Y;I>@QTnd<gW2RjV}+cc~E(h}=gq2eO2lMMpA5O#Zbzf0p?N7KEX(S~rRr6Tl}Q?{&U=hC);*{)UO-kNSX`^9z>;CQX>I+0fZ*Ic0ye#OawxxwR~#4ezjC)`4!&7)G-XNCegz8~nwfkBbE{ov^7xKbwX*yFe&H%9)Un0>_j1n3V!6jyWp)WTAz{J?R7A*-ON1tsVLQi~gKWGcxN@JPlAhB;l6kZ!$Dqw(2%SDUOBo@%H=A-P!{Le&Mor@&isM<3`bDz$0*b1{e5=E14K1>DuaR)iwA~yej5GQcC)`h#R!a*7-Fx^vxJesO_<F@NxNO6C`~VoWt%1ktI_EtGCrU!cCGwiuiyEpq0XBL~m7_WAP==%wWjYa|i!fQj|!hFN@igQ-&zfV{EScR{~DFHpGvhl2n)xNL@ha!C=C4le^IIyfXq(;l+k9@KIQW?;foAOz`(EL`#&*%9VbVtXav!WSfkU605E?w6!J*Fa$81bXy$qJu9Z}yyZLoQFm6zRKqWXwC33BJ1FJ{dZ{p+RPBXg#e*wr^EUDj4gF(3LKk0fW&h%vWh>5ttOS&qxqqO>*TyS4YA12q{m+tycf>Zq$8oG5?Re4R^m_5zW@u-)KkYOoWv-3_t~X*A<?O0Ih&jgwIEi?}g?RsB1F@z#uRvQ-YyW87g|IBOc$DbQjgaQ0Fn~z=uYexsq){IG65n~M2|;B4QlxzUx4IFP&u%a|BTkb34O6HC%HRFJpi5L|ZRv(#Ozv%LNgrTqWzX-}ADe$Evc@qGq+jlK7ST*Qx>&EnhwrFe>g)uN-h?FL(l^eqbUB`F!{(-39phQ7JO(+Lz*6=N&vk%?=vIjSzL6V=upv4hog~}{v4z;Ap~1?>c_X<MoUMybF$A`o%@LP2M=J*5AE;uRr|ZI5i>yByPl7Wj8KTlFrcak5fw{nBv>d%b%Ew5gP$<+9FtSdfOZpa-|K*!R4F7Q){Xq~i<NTm}gP_0x^eLdUD&QpVX#G<cp%#oNQW^?{Yer8P*Ec`nPmBxY;_h~<Nfv-&SX(HBj6laMF!?DFDP?~oobI=>Pg1TOHg2q3hCFtDqRf$nA>c&Q1wtBD2LUXvNa2-qZ&VRa8bRc|PMFjs@X)+AXODmCIV9yCjtQ~+q&e6vv{M|5>}r(%4o0{1se|Hgok!!9+J+^{TZE`z3TG5{jFtgbdXCHq3=(X@!8MCFn}G7!C0V9KqR@tc0nb+v{sw6({Dfo)&;I%9H<|RPyj4-mKbD9c31)i6DStRNaDrZ@$9*3rlas?rNix;w(DIMfRm3HSy4yPUUM+K+*3Gddo$$gn(by^vE1Dp#K(}ZYEHq`j%sMZm{ns@Jf7V*w=|{aqP=^mZNxeM0RL~+jSPQT9fgdb<0JUp;v)yJ8NP0Rd6)rEJ`__~Z3Bq3Je7#Pu^h3Zu7Oqnk1dP)Qo%-L7=^tY+%rBRbi(*w|vV)H3X?jVNhVi1Mrs<H4-HAfYET`N^Exh`>S*Qa5-f%Jn;6&abB#V_fga;%0Qb<j#R_22wK$7bdH`A?Op8ZB{G=N=yu9QH*qrpuKuxeX^iXiU^hCLPQ(0R*NfI$jL5)INM*G$2h5chUXE-j6dA8wd@-xS{O@6?j(9$P?^<Pxx`GYs;-=%T*}=*_^oSb8Iym>UKYbaa43pGr|6r{3Jnj5+SLPQ;_yfa&k7$!Z!LZ^Nlo(Lr?xgtA8|pp`mirxEzw<S1w#u0BqkHW48uZ^A7c01)Do+QhnJ210?h1Hmd{Ba#_sfMWc1E{?!-bV<S(H-1N+M3-674qX-<4|#=Wn)mCG&oh28B$3%x*N`4%O=%_O;t8YP(_1F9$ASTu<IlmQa{xQ^6k1E-Lx5gh4jAZb=*L4EBqrjKLNK5UNP9Gpvleo_tVBBuACG3aRifpNGGVaXHlwZitZI&<D9L#Q9GHl9`G~W$rblw4i*<F=e;%9}W?96tG00c-y5}R$c!6em@XDE);3daStCoA5v!R>>2B>l~Z+cCC_CJ01g|jbhKbtZ^e*smeyu~GZ$_dVFfp3?L6_+(|{yG);X&TXRLw(+N+FQ~WCYcC~D;sCTgFljHjV*@Gmxp3}7fKz`!P^fz!QLZ4AvyEbN9I>oLyeulrrUT2I}bo$%A@bWXGosRrtMpg7jYWfR4t)g6}+GHM(c8^fw!wgYHTq#!XF#We55k<LqQqAtGbmjn?}?d&drZi#NF=z64kiw$0S(dWpJ_#0_7u~DA`*y7wpZ7pKvWeRVmf6AAdwR+XR=umT)Q`xMhu@;^=qQi~#@4Akgke50&fpAuMX=irU<ScLziX&sM3q5L6a%M~;pEDFp6q^V3F}HV~q&MiEcp^k17ws14p7d_0qp<3}iXRtDq;9jY{HumCmgZ#6Z<EOUND@9dLUe~b~DeFYbru^r)is(@7PiGZH`Q`W)r;b!%mHl6F{Zzi~+<WZwVjBtpSu15*fz<*=^;HN#kig$=qL~5duXr&eDzBKv?^E@YabI%vtAV;=7>^{CL%)y1SR1;U`hnGm2;ocJT*teFY!gD26k%_lw{gUb9s^x6@`G`R82eOy#j5qIQ{OaITo6z?c1@Ab8#J*>r^=E^`fIB)BBQfh--LcD9J>hyyQBPs87i;a>-r^O8!)>oIA`E4)z$p+z@9-!YfljkF99$0G3)luiI#zm7iquPjVvr2>hgRWVJ=!4ehwl~_?a;v%5c;;h=i#XkVXoh=0&`blBeuW#Ymq3@oNo3*7P}@Q6j!UsyqlP&_-eFx>_l;;nwRL8CKv0UqOB6S_P-^lB$`=?Y}AiE`;Xp@=1N<L^-G#MGbsOwMW`6%6R90~`{<W)P1Zo-ry$?H7b$>Y0IoPd6GC8;)D_1b#^AWfdN8f5Nhe6+0vM1rjsX~s?sXmp;`Z_ggkrf)XT+W5Md8w}7PsPdGyOmp+^X}!g~&oM{rSY>+E(S($AX2IJUD2AX8|!O)wV#x5=T@qm0&5RX876aXRLw@!lq_TEbG+ZmFRL(+`(@76Y{%}309Gx%?Isg6(#35$0S`6upC>-$;#N>j}Dy@mm(2uWya7H3QgzhcZ^CqY^Iq^YVjvG!-%UynM48Y-mPc?e@N>)^2$DLv~H_aH(Nn+FFm^pF2IbbO_pYt)dP5`qdKZ1%(JXuAh%grJY_{;$h=$>Ez!Db@gf<9ML<eLaNFt8=~l_ex&pZ;>pm1sZ_mx}rJguO!*qMIfLVA-I4508N*Cm+9kdTj#8G$03_Qcbv4BQY_iU7psa6QX9dBbF(tQOfB+0BOP2a}b0)b}xGDpf7G;!=-|8Tot%W_O+Wig600|@<zz6)WNLlG&Fa761rdIe_Qbq-;0Fa%VN0y{Jr!m&+2ug_dN;$KNDlFP=Dd?v7P-sj#NBeleLU5_!vqAbMX*wR=~A%%x?z-PXZhzl(F*n2B%p)7gesL_$!e(Qk{yQJdlZNj9qAeVyFwgGr!6QVe(5IN8Khs2p%U4TNpNnsR8LA_D35@I_T<bIjrixQHFTis`GsGuXW?$J|~*HKqopt1`wapKE-)j=`SE+?nuhC6`=1bLPM=EF^VE!v}Hegh${h9CRMy}{KfhuP9f8}npc?O!HdrWO3i2x-><x`V%ELW<d)<1e)E9%h9=2Pd_kiC?9_{?oI7R}`~OU`8w=zJ&<mDghb>&d<%B(F(0jtX?%($dI8#MTNAJGa6(`>k=^d*3bFzqekl*AqRB|u%xv@Qe(CzH3Cbt(bBRRz7Lb@Pxo{08Fm_|(*Y+}zjp8O8zK4x9MHF<MH|Y(@J$SOsZUVT)uK&28C}s?7PL*;dMzDe4g{(YFfBgqrJ(%5v#;;vINF8w&1pTvEa!oYFyq$u-*Ry?oY`(nH_dXuyhS@zaI&gPqH=~JIJHhb{RG%X3%Jv2q(cy!dd|Fq;HCvU=t$*Ck5b=_$?|K<7TMmgP@IC^fnha1ypxt`b_R%%NG|3mCe+)cz>BgPz?(WlKDxhu=1uCHGb=}M&^D78b!jfhHlbOdat6Ks6J^A_aX!#QKXGzN?(ml74Wr~22So?O{PhuUECfISGd&7iBTOk+KyiFt?Za0%K-Hf4h1)qu4+meRI(65he|=bdixtNa5BRU9_yu7YuHB>`eD!rVH*Tbr2uBk0&dA#u*t19FudJliA}ayPZv;6}p-U%k7);E(dnYi@ODi2Y(i2L2Spr<Yev=$;#GJl(2#3Nu9qQ%<YK5<j5m*(GY4%`{nTVHwUs-PV`1GyvYw59l(?f31cbE5>Bl6Dcc+Wm%W{N7|DNHVZxZg6oBlo)g<;J4Nf2rf^IZbiVe~`aQ83Ly%VLbMyQeyFf=+`Q|n|!I7W95x|4Zt72Q}5yilJsqB*P!)9I4P8OBnuE0c-2%b<v0;wx)g%C3EU~B*sl*EI%kgyD|qTfa>$3?g+d=UJXxJ|0CN$HrpdVxOZ=I<Vy{OZlSZ0RNJ0-e$S|cv#njGitzP<Mw$y-tR`LKI(?9%I8a1UQq$3Gm`a-hQG<k5re0~e<-7;l&m|<HmiqpRI^H-qPg1NoSW^>d6`NwFWHw^TnHVh{7aTtgjf4c^w6v&0bgv@%o@X`9&y;U;!B_`0&@td=Zrhbf~CtYaH{|_u+@aDatF`37RrX7%0wJO*QLa9H%cGMrL*fBD0Ish$7b+D5<9c)Q7NI<>$Hy#*muQ0<0k|da>8acqdCx7);m&p|GZ5UN&trD@sD9v7#Uv-EvuF4bR&!_#Qzr9Bh&^L~Jvr#sT0kej%0+URg=51gHO@BH60t3WuqP&;<CuANt74!q4d@>&AiLakdgIbTD5(E=~SsC8?FIuoWF695OnP2@<?&efz(wZ<7koNVd7{|~u)UY=8J+6dAhTo)S=@MAyaXMlBU%f0X7qThslHdsZ0uAJxA=jw}z)4zg-U-_D9wKa_M1i}sD$d+x)tDwZCR_|Lm3(H1IghL&+zF=Zx1?APSXP#<R2AW?bh>Ck$Wtw2R2Q0B-twhRxokKiQkM7XpG_?{(0obc3A2hwyv)rCTM9SBDC&at>-8$B#HNptqB-u1ikUop?V_h@rHX0gb<Zd$)P0;Xh?ztnmr}W`5F{{l$W&r3!8E`<_#7qzsg6zgGXYm>u&7e8RywV0Ln!_;iGx2+o8G7_aX76pte{fPUs%T*8seBVf2|dHSKed-%_&j{#GQt<+*fHtY5)L7^%@om1T8GIF<SaF2b>-7=krtz15lB)5ON3FTcET;8U$}yFMIk~C9e}U>mh{%C}J^+R-PXoXUnu`O7!ll+jlI^D{S&#V31Qn7V(L*-qi}}Fjn9VhNC441R=<Wu1<SVyX}+uda5xDkQ9#(0QzsjXw4DtZ(wX!jRkmRQHR){Jaa~?!dz%W)R_=rwUNqRL&wI}Haf#omC5{1RaiYf;{<_%K2>N6MV|I`l%V`mYVWf^S2>WAk|N29M%Tr1g@Jn|AKfE@oz5qc&E@TW{y|pgVws#uu0+Do(>>RY9T@hem{a6iWR*=AUSAZ<y*C0g)5}KCq%?^7xvYYFhfqiVo(?L_>uXJm*S+VZAE)FL5fi?hg6!MKIAHWhDG#9scO^50Q3G$a;ncMOI12K?=<2o)w5SCG4$XY+luk0er+7PdXM2%FQFO|R1XrvH3qwX-!P%!icWl6Uk^7iYRiEcj^(i|R!O|v1G{_z|ItS+$2MEDctf4(-)oYFHsqXnM31Zby1pW4;tq6%Dp0K<>wOFLtx=JA#N9QFL!TB4+(J;bhzM-Hq1n%Vwd1Nae&RMEDYTCp~OL)D{Z%JDjh)Z}63u}e$e6JFw6Wj875Fq1*KL)1GeWUABBJHOw=Fl7{`r%Pl!2Q3BImr7CrC1fX^COdia&S>hU1KioFAkT4oHIClp4}UT57}OKm(jqY09D#leAKmB&*0=RnM4$7fvm`(&-{Q!OL^kOdVZ+nNqYtiP%0W8l?2bW4m^d+$&$WM?T5<~f~<PW^||ne5p!pG*mNd^+xwA-UN{nID)K;hBy9!j?}~I41M5Hk)&(@IR~k==xY-m0=^GB#E3v1DR&YpX4`LRhF&)Hs?m6%zNVW2xNeaboq5G4*U6`cggor3H06&Rp4rtVyN4M$NSBDaE?`0FuowX86-2xd}d#Vt>pDz`#N#EMicaQ32EpdYh<yGYxTU|1D?`70sKL#L*YUH*@dJ!s7mD~XSYI_#ey`Y)iExwdHObJ)%K8lQa1@@O3n}0deM75c8R2JQ!dok;?E*QlfuhmQjvS<0)=PWa1US$o7pF#Y8uUZ_lF-)#37K$nHSh{f3;dM8l_hopR23&-_+-O0f<O(+En(T~I;c4F6n=f<Upnv~6jqeUV<i&yoe5%tg1elPRGB;bO3%;W&Ta8uNGd1M+N4lhS$b9PfV<I5!;1;JI3Ec};{`x81hG#;{7<HpnBnrAIKw2*{k&M}tOIe7FK+oB*q)+@&X4|mJa3*QAN4^GS0DsvGlPX2kHsC0r%h-yGh9G(P4-OP~<Xs}3?hQDP6OgCFmZ6Z12G5>)I%uGsNOa*TIJ*X7v%2+Nfp+qmrfQFjqM~;a9{LUG&Dap$=3H8sC!43$ToPBdRlg;Xg{fT|wF7p2HzHJrMsaJ+R&GNB!*uH2X!Tm%6R7!9ZrciNPg86@-c=k{FIP${O(4C7w7cR`{O$5<ctM<8RYX8{L-ScH$b8)THaVhc31^{6;rAhqc437k<SZ^xYmk0tY^h#DsG7T+%9W_+{y8+zY!`gO%#Boeh}?jwQHR;CxJQSOC)MjJ6nb2ojUEhl5mkF3acg-KDGnu@hpUAV#}^RhuK8^O9kDOTMNk`UmrMdywW1ylNtqu#r*V-YQ02{w_WS6ZbGLQ&1qyl(a$e0}v?MVJNcEk#>Anha6Ufx#=_YHY;cqBYYP}UGQF8HywW`qa$;g2C^~S<Qi1P<ptwUNsMBnE6Lmm?8F?0qfgKCJJpyFg&Z}jn7>2HgieQIzEV<K{=dt6h%IQpe?r)y(bhGZSj-9k|GQ}x|n)?Ek6F3OEks^o<$K%NQ$f(I-nMp%qOV#Fdy2W<J3+?h(iR0j1UBtK^&PP_ax4`VTk4N>63Qwv;j)6K_|M~BfZHmvhUF=gF+-M;1UI8@uMJHM#r(Q`;dPI#Wnu%0lV5&>^b-1Z>e3*z$h_<~jjk-n(Uy&T>ZG{EubXZ#nz5C5wDB$+bYLjT`SvGKX()Qock841HrC+1IqHPx2J^~c$`KV}PlU|Y~gF(emadSCrh4&XnYn+WO)*s{L<+@nQ2S+e4TWeJDlv_Sl2aO*E7u{Ru@e(!BTRD7b=6DO;;VtnN3sN0&hMKW0c58YeBVIePHdK)`6Yx2f0N&FnR<pcf~(<)E=%om8;uDucNJJDsZ3NgT6TSgDKS2m<U|9J0YWH$ZY&G}4bJn32SKhVgUNOzlZR_o36=#PWob-gBb;hA9;z(3uvP}k(;3`735breyr6hpVd4>EEg3|G~SDg(+&mxdm<&oKC^;VguQi7}%T1fsp8eB;U|!z8Bs6=wKWyasKxIwgk3bnZW!8EY&!l1k$rbzg)l!{wV7HUSh_&`Sez*OZ}kB!Qx(D{6m44$r-l6z=ZB|Nj}g?$jRbY?Af3#S)~GsOyr7YF8|kyyDr`GcBqet)|bB-Y9sIzDP$q4xrlBsprUtr&TXfxsQk!*+`&i{KSXbZ;7Yo*|v*%6AU3iR+`w92460j;s@d8LaN7PaW`r`X<agXc&x`q`H2^RI1~+z(}@7&a<*k9ZNrIc4AznL)_EPI^gg3y43R&p;_YUgt!93}UZ3s^4aKW$Z+%1($+4$3vaEn`U#(0No1swkc8vPEJP~J5frp8B+A!^;Y*C*q;h3tzmzp_HOc7u>g_~Fjp&koX!WY{R%n|1}hZH+Ya5#p^m-9ouEDJ&5FU%}CHsL1abAWJnFLU9?u;pRM6>ozqT@p>VlX>)`G^pZI-!+34NhrAi-3?Q!Z<KNTq7zjohrJ@iTQ3H6?mWc}vI~U(u$a{tQ}f<6&YP+obO7{F6dpvAxqt&(8r>&UaY&)32seljbH_A~(EO6vfu#MKJ@x;~8;;zXg0KMJ9|ilXPpNgPWyscAq(CiF9mOC*#-Mw>J>}|ee1e5;v8`HCoC`%);aJDPs&Srcftp9Scv?Jj_gf3uZhBpNdd2_cgqVu7-QD)7*jo@vi6(~$BI1q0S?j~t&(E5QB>Ry^b1*%`X-!wl$x3dN1uM~A1JY}an5x|LGk19QpSrM05V7F+M-YiQF4KaDB~p8?z3dk{dQF?g($S)UVZaAKqQAlF`?9^X`io&e4RrtkR*;yx!FhQ)V%M4(@2v<zG4$ZbA=~%dNDn1xn6CAof=0AMwmLgu%Wjp{_9wcr#OblDeG2a^3+JyxRTbj>N%uP=+)cPg1f;UYl9U==Yp$Ec^SOCM%lFD8uQC;1jlCWFuj~g+)>1~gTHCLe-_6(nJ#%7r39ux0-amEJIR>chQz(&S5!j>FL|m3~^d-RO{M$HPs;Xy{RSKIWi(`G|8rsn%b(heYhAxifYogF5jpI;9qYLNwBH?n#a&X)Oe5HP@l>y3Od01g-97sGov&ICvE|;y!ym-ci0bHb0n)AvC$=U7$vwbe`tO_cOKpoTHlLXYX`p7O%jPh4`*st4L{3U;z#M~nF(u4?$7PxuTEtUiKRO`Z-lf>?gSVQbiA>ifr-c&ekhc<hSB$QvtMoIinN-o3NB}(2+OuC(2gH{8@NLzzjvZ@1luQF>$C9bM?#LqlWF42aZi_EP`vx|L2Ue!`VzykI#<d&Gyiwf<rktZ2n;)H|R(R}oVx-L?>+_AWxa>h$s!SjFD)R{{lWU!9rJ?z2EDGfjD!MUvyie8A@Nze{YQhzU9I|RVsXh=@G>I~9bgSk<s#(Ug8u_ZLG`va=U(&RL|q8|5_9lVBU@}9F1HdRo>xlW2qCu8{APkui*X4S^ft+WFbB<s}zr<r_S3}z{llr7EmpyZ~EnSdn1L+z<Yf*xDI?W%E0Ya+*O-j&kHS0nB8g8yzj1NVCtwV@vNG4Eqt@sI`YqpF2ZO_RxJbQS61n!8GtQRwxNN^)#3<~H?IBG~?>>jC3-6H%P2OW#HMVl^6p`i94>vufo555!w5FS<~VoA!es`yQn1V!{uhKvUlPaII?|VibV927u0w(Gch`lcjG))b?6$qmyOUT3I{W%J#An{Vd0Vw-xAmAxn=~K4wIaCP1lIdT=s(b?NaGq^w+eWZ+o{{wnw_J!mqp2Um8SB`Q5uIxcTYkCh)uDvYZO4Xhz>;txO+Qw*?WDMhbE9YM_uiSASMvstL#j3S&glP*?JeVmsOMBVQ$lkjC={mJ)~n4!VvSmQe2KuUP2em46f$j0ER!xnU0vp0-*I*`DMUKO&;PRFj&kOoa=|0MK}J?#`WU%E1}2vBnm9lrSSpIxzt9x{#1wdIIi`W^q<o$sz5mQ|iX|Enuma}S6bx9R5%OKdddi7Vrha!BvuxgoiMWdAoEYP34Cj>$sHrnu>!Ox65~R-c^6OS{x!%;ZMK$m($CFx0Q(=b@zC!SAT^Y{RIsZ5b)-U^%P~hIlc<sk6bOGI_ESsocGsTOCz2LEjUoW(61bAOBHjtHT8}7zC`|T;LYoP;!Mqb-!LFn_ry1XRAXir+l3_7&gCF416YgnL&u_;!2ZT6EnhuA7==&pD4SLthzwk+}xS8*=b9R1lMh>Xl`{oV0^)O$W0>eNc9Hs-tO@VEO0vFyiULsd*YZBy>SQbVXtVQ2sK<CaLH7Ml0q^;h2$sON7m>8w~4zTG2+t%p4bZV2eZ>5<(r_mS6QUD+JOZowp|!PHYGW=7TyD&T*nR61L9sPz`fBHPEGu#npI4Tk~Z9ZgBzj=gDbDLxWxCSgBWvt8CD^bQLI36G}ccLl|Ct59T}cNwg>Z-Qjy`=A(SL|VT%-|1~7~$HoG6N5?xeKXCV0FRiA_j)G2>V$02=Rp~8S7Sp<V}5TKp-fzRqn3@^YcjHD=x(Zz(pE~4eXPhe0z$K`1~mhNUWF#QsI8B%zFmLO~%xt{^ga+3gzCNP97zw*^yt2~5<ZFqimIuS4UMv^<xyhM{6)dt^Ib>sv059%4^KozRo6&^+o{*TMgrvFIgF9Ddv8wZ}7=1KGIiHyp4n5QH(`#3tv^9_st^}`FgE{S~=UHIL@Dp6cA+Aw~Cm7Ct}PP8~SWj}ya1vK!W3*FVd({XgwzxuA;ZrICiYP@e6H3s<r?HQALLQWA>eK71lspvUvx)Dr4HSZX!J{^nX+)j59#I&3{{cdEQ;A4^9<x3frjh%dfTe(P~Qy2QvJiKQr_E@(TngPY8BeE!(;E|4)6+j2EMTYvYJiNn!uUEjh_h8R$Ooh&e2vRF-5k7>WC@8k9=_k;IowR!1XWz=gs&{9sut4(Us)HWO->(&*l-dAIOMM>Z<EystNDE-+8qeLO{~Z<{4#Va~w9i%Hfp{m{`CEa)$6g*<cXm(=#Xe|dKfS|0RSf`UI;169suDqKI^j`wRj0TSsP37;(-O>$4ufY2NdJJDg!qJ9cnCHU#$E%;Gf~!AD}kW^s4IbRL30SztOSp?BEr#>AS@{9&b9DZWrc4D_5g7UWp4YcRAN97w^t)=Ssw~2Aq2@@B#T_!)gyX{h;3d3M<W%xIjDB#!2){y)sPga)3MY*W6}hla_&=x%VV*JL7U2~K)MsluwBuSeMUNZRSHm<2s)=4KFH}_n+U0v@582eHPW~z!nH*6Sf}st>(f`9gY(~FJ_u1}wj?ic=v{foybjb;*4oldKwpuZ)#j%!(NUe0gG96RYE-<J>x$N5vkTo7t<IA=*{guyA9t@|ha&IJ$>}H^6A*d$42MZR`@jDoQ$86-{#dXa^4j8#?)~(!*HloT9#=_ZUWislR$~e)eMo&2TuDObc~!$M5(pkJ)fi9b-{3960T|<TyPL_cgFT)C<=mHEhHje{W@l8%cbsBMVRP<F>{L&rMI9TfW*%WM8$(F(h&}LK6~En&Cpm6c;prm3Z&qmtxcJ&T6JVr%b7C~`46V#+)TCiYRhU9Bz`cx&*ksq^;CyRp_$=YW@x(kXPV4kE;vg8`&kk#sN-oe~lm-e7D)=`2PLV{AZ%Q;a05v)h{v}kvCzY-t@C|4!Su`9{ggy?0wUnV2e5$=Pfw4vfqCKGZ!X2?KtVDE~rGbT>5}XNj0lwd{yslR#02KsGLn?a*QG+kUj716y9VHPzanfudDs`#grTXFYniJw6{uN6sT%hd|PwRxB0Z+jL4L6=hc;G$+^U5Gwr$9az7+8%71hyOn)jj6T_YA(pYd(6T9KA!7u!+=h6@QA{_HO$*{%R`16$2pQJ;Wp;=F-_9z>PTSj`X$u$1}nIiFs$e3mDS1UfCH94K0_NSE+se+4gEt2#lmII{Ox2goDT-wu-Vl<|kg$7h5KKc}!fN%-c;GQLg&+P896*M<><#=%fuXCCTV(Oy**wXu6nQ?45}et!IeQR0}5>4bBZ(JH$M`fMg28Q4zby2vG8Y;oK9|j-;{y*ui<^NyJt*e^p28gAWS?rHhc*GK{#8wJrZ`z@^VcAp8r4Yp<MQRyQc0JGZdCkQ#Be*#13dd)TeQKIgT82RSTs)u6o+B>a^6C$)l`34;GLcaEu|Eqa3w(W?Qitu*BYX2^9YTyGaxmE7!V%eYQY{+V-)`*U@k_hq#_tG9aH*}L-L9nq=EZSA2h?J#X>@KDy}76g)1(80O18jbzfXPjjYCZ;)8C5(Nwc_Q6ct}50G^{oVmexeQ%u;#?L7U>|_K}xk-?O?`CmDHGHL!We9F=Rn{4(<x9HxPfC82NAzn9+(eCJMzUT>qTO83wnsZ{30R^dHPAtVs}e%N|}aq7WW`Fr&s!%uM?aWekz^r}8RJ?m<P5Rss854$o9KT>t5=ued}m!o+#EtPB3Scz6VJ??Cu6o&v4%yF$x;3~7TQs0FSdu_z7+u`U)MUR8Y4uKq64LG&}D*{Q~?^mNEZ3;rg;qfR&n?F_&AGtNW>Iyh&%A5B}Cnpg`_0LHxye?s#Yl)|Mw66O;a#sGCt{xCi4v!dpIXLQ_eO|`A4T{=}z%5{X7Z$oAYIek-4l)Cv3ZOX&A>3VIUiaAZVbvkt;(-FeWeG%qd{A-qP^Tg4iTITk@TV)W|(+{zXqxLJ6=Wf<<xBgAr61|QVv%5a__#y5Yu%o5FW#^fxn;1=+z!=cJVLveUx`VEcnFH12NiMy?g_mz26MQ@_IL5d>YP<%k2#3IIpK<IvG2AsiAPa&w_n89AQqsE3!wTpxxh|#oI*>SASh%m;o@&Y|Y4R1NCwS?-7<jnw%OYKUx<xruIlfLYz(;C{|2_F}40`cFM~;s9!}Eu<-ftxCW$0-Z)CqHs@$oEIMzbKpz&WfgWd)K``C4va#r!KeNzs8<5UhZR+1WUnt{^XUnq-TMSlOFb5Ug5U)Jd5n-Rb?P$=Q~uD0ED=z$ok7W{f-++6NwVq>z!K)=c9QG-NM)4wr=IlfHfV&dXS743oTVB{iSo<UR7g%Ng1pFXLuu%y>D>z(sn4cT>Znm-G4S@TSKF_eArM2rb^cpd}r8>6h3X?;_kB=&=$i{U81MYD3c7G)MVtw%NiHptLy+wAZh7U7ZU$E${d-Gz~0o`$pl(?D=y5iDA0+P{aDZG6@eWwrL_BMTragJLw!Rq$3;POb#3=aCM@nAs_zbw+a&3(pK~>@zRU~Nw&`sGKOgw<ZKuy+fVLx+N={p>ihP!sAuPCHjhfUb<h`S0ju`on2}h@7A@{Y8Xq`kuK}lpMDvL-FnT(p*_`oxZtpgF^5!|v82V4}>?>{IPKwqiEvl)`X#=|w&1vP($P<&LtTiX4AdCs534q3xKpw|YKWvEwKPbOwkp3&?LIgGcE>PS>4x{*RkF9@R9KY!euHFzpFAE2QyP>goiW%4OP#Md*sd64eMLD*J-Lv?h<e~}#12x;mRD8<gr<8DO-8LO`HD0NoO2yD4+iNpO<&Vk};Yi;m;=DL;4SE~(vEp!wgAz2&ixVhVf2=o5mWw87H;1U>NeKlnNbOOq9PSL-W<r1>hz8CUu-)rC-1K=^v7W3FX_uBg_v5%2m@4IwSHQ56A{ty27PU_N4uH^8&P!79tFV4hb^-qw34KIJ)Uz9+NO--F&ML(ddNOBWF-ceHw3t!HX0pg#Y%tZLQXtb-gQpu2Xh4i?n(~gKpk(%*cC&=F4bq<{Nd`@WP=r_j?@0DujI6WMJN$Q-L&eu1Df@QWd;}G3SO*=!m#?0p-lw;U)eVy4Q??<x$VVP1S#1-CXhtvceqHmETK<Ti>?%EDGvOF!yV(Q+q(H=%@jgVVIu5C7BT}BMD<W-@PT+zvM8e!(PKpQEz@BV0vqX~hW%cDoTel#h;iM7lT_#3=RYNuG_cfF&1jlFWZ5yoh2@JlqrLBmjW+4d5r&I0;C=-i``hE)R2c@N#U4Vku>T+_pUbW6P+2Eij%Sm}RR2j~|4Bnq+LJKkRQORL3LLXYb+Ldp_$k8@OxtgO&OS5A(b|2<K;br8-xVYifSip1C@D`c|)V0c@rw2zRX{rp7wAPD*NMsopo2UqjZ3as4DQ!h%%prMb=ka*BC<+%A<j(qBsDd9@=6p#8?UQ^K{gNN-(htkl*{A7>W{DRwhY;M?mSjMTk-7)%(GQx~w47dp|Dk1RQ4`?Hnp{r}WI6Pzs8)-wVU~AUj~~$YNjZsYoG<gJxJXTp{V1@Pd2!}a#7dK6wj~RYePkiYUxL|>61)Rx&>>>!#TdB}Bpx&hQCgwJW!BYb_v{toWG|yN%R^a66t=TQo!)KfHe&{C$IXP<>Y6)(v7$+Hw`l0cL0=uXi~#R55{%WPuy!|losvM5tc*xOiweyUXv_{ZLjm)Wx%_|=A=2jRLMhnZg5~%>Iq^}mBsX-c+B{N2c<gVE_$YZpT|M+zuephtLg@@L9c+KzY+xZ@t1W*3*#v;f$&dzvRL10Zpe38oDEDRcq(+$ij9Hv>pnZ_f`o%M`g7jISh?B^#OF+TNFL=!f&TQ`u4vgu>Ak>RujJx7}acJrhqO25-kgcCF@noc7mcX>?^QWE_9FbY>50q+Kr&@b&I-l9rC#L!2)CnH6+X)P@d0h~-B*pSlLM_MeJWm04hAkV2YH*zp(1Qb`Az?WcGX|3YZpnrk8XB%EF($&fTI3JYK4vj?y+Z1H)XtScWrEHzgdhgWvtHV<o9PvH6#!u+z@ivej{OR*>txzo_|yB!+K`o295c}Etcq)~pxS<T5L;}0>{A^mH<m}l<-{Gv<mX}x(!1W*oh{^di6bQE2PHnmi%bxLDw$l*MM3_*fC!>Hj9?Cl!<^61B=TfKg!R)MGQ`IVHXStjp2TbnI><jgFzvgghgo<0p9@dS03SAbzB=%jsJ(Y5H&*E4%9tn&^dUg6AKa{UEWEQ0$L|A6?NV!4Ll4ndNB$EkfoD;3IIAY%)*zSDI)(PDZcSCz#R?;jOpez0T6JHE2Bnt@|AYv4h0tYWO3XqMdcp#EJrj1e(e_+g&xGHU=2}#)vk3Vp^QVtFLl%lJ*&U)*ns(gDF*+&hbF$^?Gqbp200w!D`SUJ|V>C+W0pXLLK<T~nCTT!aUxKWNjkh<N#rLRvxsjT4W-gZcI;4b>kXHGh5w!H4-sgo@!<GRW_%f5+DqXX_Py+iyt+d25EG-|ndGhy2pv8suXuPdy?!IAAo>;LC{1|G=G=VjQ3?jWb(94#qLt)tO%qnJo^P)qTy3Zn3Lnoba&<2)he@Zx29(7}ae}OvcB}30h`M1g4sY}WdB0$RL6*6tW?~L+8cUixKrn0r%<t5>y?<Ges)25^r8l@PsL7RxVd>K=~L89)WZZa8j$=;sv8o<IaVVNh9^s4`4F+Qi2IP)?kj@7aZo$yY0meEo>Cw_BZEAhh+W4E+N=h=|!%YthgNu_|W#S=A}(X?UNrykJsD9rEvN0KdieTYJ2It)<d6IlRz_6FHZVER0)I^*ks+*TM<Z3#3o);Mns0s*W|-9p^QJ_2MB1iN`ddx`5j9Yb3{PpzS-qy=N>lpcdNMOUy!JrJwQls<G};p$BHtKk*W1fq_jhG#OMEqPUH@t%pq?9-uQ-Wxm$Mnd&b!j}k_%=<_?jn*6q_1`S|RCwirCDH`_6OX8LKG^>P_e{r!dN=05!FTF6RWW_b(M^YoJK^%CnH2!s(J%rz?zK2~4zp8*^GdhMfC;Sv#F(zrnvdf~&*FT^^%cZtctR_dX`t~(Z$$C7Y)=7ud!ZSf=!946#*p}tzKc>71+5a96SCbCmBe{9Ln1@2_+v@FJ@r4$zdI8?!rVzMHp`+f4UDLVm1R_WuCGx_$>b%v#lu1<$r#Z8kk<2Y6GK)qnjd7Zl)O@Kno=r_iotWrVrfdXzzD)X5u|61eu>9!L2AqDH$&V{mRZ`LSQ~=h#`(_x0593o7Mb|~1#w^R^q6)3qu*yIIKa;!ke>C(GsV-z$(|I@m8^IQgMitlF~tZ6n+W7NAiXF9(fI`#yO=aMykRI56>Ag`rRIK&O+rb{fs}QD{OK4Ve)iVAoI!Ggod~8VAguvi?1WoCGIMx#g4-VrInY6}n&!~0@8VIEY~Y{WwWkfEKXlST0j4=M_Y#K&nis0kz*%c9V4qeV$p<9zu&Tb7TLkBKW~JHV9IOm3G_iU|ZiPY<V}NFI>h7rzZj^=}oj4>+A=8Ud@qCX}2^pNy&>=b_qBfrpFtBh^qBd?^V=vf5p*19}20KOH@R2=hjqqH2t58mJjz$Au1#_b7NcME3*ZJv;4rb=1RgOF``2J~7+@lun>9%10;pxLvqn=+HarM3*$?{a#BG~MA^msMf*AggD;noj6gOHb(e3yZA<?qLl(vJ(hkZ6VaWzT*mqtz=rCZ!6K{l2kiOA#pu*!k?T6H>G!WJ!|Y<a;27ihRkR<VX|5;B2%5Ur9hutE5t=XU>-9Wy_{(dnfq=E7qVxq!S}xtx4JrS;L69M)#>A%L}F0)QT#~!bZ*tjFQ@SB{3vtDgwo49Ofj{tmS0sK|<tZ#crOj1fO}p-brB#OAvGlnN{^*AeUu>L&F1ZhtRU!YFc!hB24uU@t_uPyasfqOt~u%<#MOcu{Y-nQxEhGX{rFTrf{fGOzUwCI-3}SkE5HA=FcJ4MWM79zxyi&5DJl9k`Iz#GdFjjs(&Wz_frEs%9}>2lbUigipa|&n6mYPn`a;I&>6%wRB_R4;Lv4N4^l6S+C}gQT#mJIs4@qf1p)Ik;3&Tin5cf2E3tN{2$ta6s1*1Ms*Q$UHH~axhPZk!hs;Iqo7a!f`0^Zkvy^{fNo2u{v60p4TvYp9Rd?^FwCUDfp!6<&uXuu9{OtYIvXZ_1V-h9%VwA`*;wP{@Q7hCp<&B)ozonUdfac~N4L6Q9q~|QKp^PD{JJAi7Ym>HaJ2LZagBbpBV+aessLtS#(>L3Db_l34B_Axw*}lz;wm7cSd1=`$B7is*+)oRN;oh1kwZ)3C(-q6$A$<0LPCM94N#R1>i83}d-r+n{3>Us>s)7Z6q(@NHBc6AQ_VK<LfNpuCamT8RE;=nz?zi$Sln{X}`mM^4Br)&A$SsA(5Zw|id)a}-btyLcLb|X(=*_2(an(yg1%^vATb$iLp3VSXcZg3h3XqR>y}czg<W<o-1!#W}T?flPdEGTf?=0J7)MMzkmEdiq#FBIiw-rb?^M$927|LXPjE;S#nc607On5?aYPH+9M`~A%EE^+f!pm}Jk9~^>gn1&SA4m(|*<o$xdfSHjJ+v^c+wT3-eT?>^Pq7uQw&9=$l?FI=;H2gs2^PQ7=|Xg?J&*YSQlV~3O<PtV>v{waW`|2_ZhOBT4wN^j=;U05GJk#?w0$+^1x-ZxvZxbganH&ilu~G84RRF@Xn$4vU#R2^Ujyk!FIQ~ZkTCSa&}18`p&P`o0qw#km`DGzLuVOOC{n&R<H4@wW3?KF^xw~wiy!HZcF%H}uDKFY*JEzGl=4=5-4V8!6z)NDC;>(}61JPhTPqe;(*S%5?kAtiUo0~eRwP4w#`njbZ6YLK@c2FN{^qk7b!8Z!HuC%0gn>b-7pQL{E&?=~q_;-~z$QbRw;>2>z*0x304&fBpC&SLxi|%5&S(%BQKr`A?Y}Af14lR&N|uCc#uYCel-?}<jPh$>5sdKQAHw6pH1{AN);H7nr#<Wb2wFGTH1&Tn-NQ^F*1WId!E;i@c9d#@B$#Z^&YoKE2_)a$MhHE-1RX&iOtOx0R3NYdlEzDQy7poVk)*L{zTCgA4nUMyOQe()22oTeS9-=IrNKEK@N#w=Iwx7}Ra2SF2LE%FZp&SBSYQ8_p*q=!hOOEfu<I(2A)T2YVMM>oIFS~rjh!?|c)$D*4kxkX*YgWpEuyuSa6y?etZ9}B2RT>(9ok^owD+Fpf7jYtqOdAc_n8Z6<w~tCR;VA-KFP#ujIdwSMXPZcbe*7uO?YK@Qy0o{Be}C18<Pr_P%!DFBn(J_cEw0otQ0HJw(59i0ktlWSx7F2cBGk5xCW%Q0&EpwU<2W*L0{pld@ax^@xbd4y=>%g3K3O`U$m27`%@zY!Ajme5?f4)a?T?-7!9ulzsuZhbH8hfn)<TofZU!vhiIa4O~3oAP9OIg+qg-?E(O|hO4wFG2uVORT^So!;TPM0nf#H(CaNmHULHc_l|;{%G&Tomq)UvVP=A!4{_ORU5Xsq!Z&WiGQp{?j*AEwh+V(v-uLH*0X2yvwjRA*II#0y!o4t%*SXtcmc0U2{u%d|qY4C*Mw{Idk3h;;eU|&-PKq*;Sb@ONFpsuUb`3bMMXOS+K^DKj&a;3hQqoCkBe6jy~f%bH#Yy&kV5{GImPnaT{cjbv^M)7?Kf>dV-LPW0$<xqR!5)~XjunFMLp+<Cg<`sR(n`YnZnvy?nta_nr-s+1l<=%Gy-Q(CMI&d&;BYBRFFU}SWZZ#rITXhPqKW-RLLAr84`$(=1&}YfSD~*Eyhs{J7PD4b;SCET(n^L+MKC{gjG?Dm4+*#5I5wYY-?hi7i6w9$erag5vj8rxh_?)9-a-aMjlkqdmEN5y03}?<~+l3JPx_!9rTp7aPnDBi@0CFM)FIn5IImn>-5!_Qe*7#f>GC{M<-EVYn>6tvB)(r*sg)>V6GD{HlIS;H$Q_!(e*(orN^+N{1DoKV`gik!YFP)vO)w~UYn=;k_+m#kSv6{Wq3iC6YcPN_WqxK&>=~lc)vW5ZZY#?o{Ekuh1sSARSwQ}ZUIGiD+$Sctb(2aP)0;ucSll$*Vm~EAa7Uai(*?<gnSy~Vf(jsfs`$}K74lUuEt1$|OeP$wE0c;&K7c|Vy)?jKU6Zg=lh5H|`4<(JicJOyrdIGyQ>T+>yrKnwUB+lN)b}$P1Ao`OpZGWMI8zcnTj{iLGsG*E@q(QxkG|2#B;@N6Bx!;9hS0s|4S2D;5Ig@=jiw(3wB5q*+^K9kt`jZyUcq>H)LEC5I*8uxQxRs}b00?>V@Y6uFV{D`<EpUi#+O3TG-X*34X*=o~&Yz#S@=4mSL@C%?u2jTe9PCS9{lAPNEEZW^-D7Kt6q{pF<trZ-!FMT7GxnVkuj&}f3k7#jFHLJ()Of=aQYW}nU?*6^-XbB49qgfsoS;nd7{Y}u-9AXs1=^nByi7^Dk!_x))=FBNq%!8@iQWz24VqVzeY(@JJ~b%abWN?W=d~zBGoKwbZnI(vgi`HhjWy>kb3krmXq8t2+FMg-9!~qIFj@Ftb{i+%Zfk_;76U7^44X0-hG<C6B>0sR2WwFJhqdO8<$l~a!7D#<3afOWl4Lh0bGD%&DHoCxnw?QP=I!?#0dLnGg%pC%Bi;TOC=h+9fC4KC?I`~70Sb+3kf%ji4F%67#$O3^k!;_nE=Q=1L9$r{qP9~}P_h>-La5_eIckW_%b{~m_|0}$H{+9d0x+8lw#MX`ieHXwm!8XYG-<hquiN>G=z-u*lz#7*_Q80z@yi{6MHDQ3!9I7df<XQEJwvc{Y^MQC#CEarGDZxT>?F{YS}zm2T;^`dmNe!Niv139C}qr&Uk<z<-WdOu9JZX{zgr=fQLnOIw}(qA<2k33F8vARUtWx`;ZBl=7;h59UHST8SJ++^inq5q$h^{9#j<&*X>R2nSV~VV2B;Ek?$DuA!uO*<CT5l>A$0R%31|z1BaiX!s$G+?*#rUtA<FJV#dxM2_;XK&lLS93WR%lu7c8gO6}T-ndErKJ?PYqBStBritwiI-NC7B;Pvyep^~e@tw=r~C6&9U+tYNA5QXOk&r6!3shHxwijJ`x=;RhxCgHyWG3F{4Cf8A25?;HDsb?u^-i)|B1PT`VVH^`0CGPjC#Nke+Br}h2{)Uog-h7$}AGYbtw>(fBFr<P>838dpMoVVqyPn&rIr6+m-dW2^k80P70uVo;RS6=&2&P?x$INL*VNSRhxn5-{ugO)uDak<9y29p#rLoHy>m%+vv6_YyixP~jOuO;5bB^pT@FyN46)p*zr#8BRM^rY_UPF>y0`l>X`tDvNayN1i|NqA6H+57^pi2xc6+r!rA;2SEF>>5Hxi5@%~6idpec#V_Pd+K4jWX|uPe`)K|N2c%=)-hU3xB4&e*3a)k;3Whbf$j=_w4^Es1CirjN`?e;w}u+KDUXtOnA?}qKm~W9e1#tG(!~B5Zsmou<*I`v5-_;_QPg(pI#qCtKc>J6kW%t90OTktipj1)D7dP8Uh!Z=(aCS<0-l_#8IS>RWUOINPcl$2G(lHH03H5=Cs?E|<`Fn7%-JY-3ddY<GQB+84**aYhXXa)BIsxxep{nh<wxF3=G?$UJwjaXd)Bf#q1-Nj1HuLSL@(s7MUkbUweY6UGK&lAyi?)&CC=g!ze~Hw@_y?EwQk*P=Io+WZ{0k^d+jqvB)hIV(YsN&gkRtAfEz7bm(<?K;euDw1>I`6IIdE{{k0xdqeMjchXNMPw{m*v5Q+3D9*F`7e^3BIC0fDjC^hjk>#x*&%&*8LaZA=|x<pkeYj@;%L^tidl2@UvM_(LvKUkzjc#=9_TW-f!Ac!a%sB|PHR9i#bB%a&*UITn<kA(D~bfz_en83`MUUeqB#j?WS3AoW+g#4!_U<Q8A3XF%U?NsI4!IofH&W`dS_B(O`>JTafHRzGO;ziA^t?iC(j%$>n_AW$We|??4PM>#;%|bmB-$q6zG%i8&P_j5pDFT&t$dzq(+^aWW4M|dqt5T>c6c@w6Iw;^o!leHd^<s^`Z*#@ggCHCpfM1oqNPk+3+=`aEA#ZZAGoPz84g}+Rm6WM!&pj0*0lPk#Jq*ElWH}VgMuRWa-<z5l9QZ?#NE5&;0M^^ta|ghULg~{OLotuU2@p99Q%?16m&52pwzVHk_Yg52`xIl!0G*6uuLJJDSx0~wWRf54px`$a#q?$O-gPnr=u7d#3$|?rY|rBO-~7PUe$SyqrZ|uL6E0YRLeDt!$eI|BNbWOp&@Sy1!{JZed1>f&S<NW;&+y0Orr&u#v^=7|2Jz8eZ_Y9ukJ@l!cCed2Fy?px*aUK{HfDn-JOQ79KRU_*bFqRBdF6z&3dCPimw{<dV3KI*b&dM5l(dGX*l$ur)}Y;Qk!A&x4SY}z{7-kUMP{qR>3b`#@yHy5TqiazoAtpY!P^A=5P?N3gicHNy`2Owz0K*BJLjKctA613YRCW+z<9y3D!99Y9+~Sc=0*b8lFZJGJ%Q6U*SkKCb%?4DTeB^`!8<itvvsd8;02uOC};#yGHosn(Yq6jcr%NY(fCZafvunPiwCV-XDw&ESF>fRE8G?kzrE6pY2}3=NE1X5(d+k|VS*dLJ?B~EmiQ4T%;6z+qGF>Wg{*(sl!4en`v?BnU`FA<0z)+s{?)_t^1o<dj!#b{K=6SE7>TseazR?B>7f&6eXJH|{#Ui?9)ac%aU0o(TsvB;*kma~Il;jBJ1Lh8WM7WSsJQV*CTT!`7Yen1ZW!jsu%Br>IU`4@B&3$m0dUAZRC$;k6hXL~dQE|Sf6<_6h2bd44k#YSEM5Jjw8%p7rIjQ1a)8GB<Nc(RBiR<K;zz926@?HkOvtdVoFv)ZBbM5to8NXB94|t@P7_E4-hqX<MvG-ukLl;-xL1Ux2G5yg*=M&82|vb>f`08`tiov01?opYwv{>jhc}q89h%D|p<?bj%xyck*Beq%ZU2yop;{xH(&1KO=l~I`Vlv8#q69}n3+C`!0o*zSM{Zhuq0$q(5zMlTU^Wn2VBP6NVxuGv59%wPSW>qVmYmz$Anc<Q?%c207mA6GJ{4;tyadMk(j)XmK<b!&W6Jy*<a`Wphd6y!5EUo5gE<xTYuX^Sq6|=H@)HYm82szv?j~dWvC^gP$@((}!~6u~qo06`vUIy$gxVx-y4V11BznT>w?acESaFm!=wl(}SkJp}rIdnFgCW31CYbBg<=R{1>1HI>G+lXZKBc03WaQK0H4sc_Zp#q*ww?`(Wg;N~uG%~w39rHA<e-D}p#T-=02izjw<CsuM<hDIIQU-HKO}aIkjd|uX5nl-2xY;m<y_5TF(2eQ#l?-HT0b=2MNh`KLP4~@XPigGLZv{8fDAdldxk<JeQVi}W0i#5M}>mI^0ZNBR->i#RFA-+<rC&y1V5z<&_oZV5d>PmC*ih14p9?g^n|f*GQuG}5)O0dtcm4kU%qCpfUHS;CD=(#)<NVnMP{z0rM7AO6_{s({07$CQIk%r>~9v$30j4{F7jC`hoMhv|E7v)#DEP1-a3F{;UD3m2Vr<|ipl|M#!T6#11CNqjIGbXP?>n|u2H}}c==c}MLXh<ig?BWUu%Z{@zJ^+4ieaAlkB;o;skVt`#Y&L(CCBJXvV7s!oiEvMr#QXmm11S(<3Ay_8-Kcbe*4j$-zN9<!!+r_7i~8rvk%FL!DZOuK3U63hD|gC^xt@K!*Mhh!o#IKX=IB<2!H^%5bC)<Q3c<Z=noPksxe#$|?qX2Jz)-lA)Y7f?0ul4$gtl<*et#f=iAQe({Y_XMEF4)*D^^>PBI8V}1P;e=VlzwDxUmAolX#<XS&mqH&?q@wK>vCG{<z<l&1}zd<f$m&>J*1iEhYWkfxw6b_t7NGtEhw>`M>Jc3y>D>>-m%-N{D88z-l$E2w+e@@WcYRO1C0uU#~pv>-&cLKQsC-Tz8z9AoE<jkPiz=rZ0O~WI5((>>g{%0h=MEl#a$9G_MdvfgaB?>x3_tw3RpbS$SUg9V$w&JD&2N%)>dUaQ2jgnii#h|J;&U1igXL-Ijsmf04fxU4tw;9QL3}O*j_HS9^ONVBOqkWJJYREAfCVJrg=Cjx+#8bQ@bO;~n;A4F?EMFEu<oIJf^>s9ZJ($!<Y<%!rRZad`1ozVzS$aPFaCt7vK(#<yAzdRlcjCDY4Mf8!)A(uQF}ffVo{H>?Hr?3<J^REFu$KS%9tKg><O76|$l}pu7~a7K>mG!~-y|wkpuU5+dR4Xj46{uXShH2ym9n`=f6z63-{iD*C0gYo1%?qtC;!J0tER39z;hDJ9<Awzlg`Fpu2)ONL3z+CVlp9lv8D?~4-V$D&Vru?kQ?(s`-({@fV*?)9tW3nwFA`U(I|XIv7OeZ_b(qj_$Ev46DI>(1O875mgpTk&42ZtCdfZxO!n)9cgvSUDKfKTSJ>J$7FbFwz-tyiY7=Dr{Nv60?m+4Dr=63lO5}S@V|t<;^<^P6Rd|pvz7-*Ys!)WNd*)KM!pxYu^Ff_Ay|z>!;=Dw+%~#ttueCLPYPP3F#-t-{_Icw)K%BIXeaTKTKR)zl&fv>|uDc14BaC5Kwt(?ATL>8r>Wevt?^&O{d%XbAc3>K%!mN8v<TXeW<djlAw;lu7k4oU+6_4GDDhcZ9dMl<dVmJvL)VI=8=@TQH$(w=7qs|2fcB|c*(w1<F5+T4i9B1Ra9Z*y?OL4Y$R2qUOY!i$Jgt5h#Z;BX~9F244xfN_2^e~gJL4xdfbAW5@q`%+ciJVL>@FG*darN)6p0s=%{dbB)<x*h361gn=?hQF_9}#%z66(!=)?<v&6(p3ge;X7^rZK7@(Gm-7ezx39MZS*&PHg!;H8{-{EH15>MOFV1aG4`<U=?@W3+c{*g1P5^Oj?MhczJ3G^$Qt4XLTrb8!uOYra^!j#uAJImT7CfbF$;aq@wa9$Ht~$?Uwai*4T2~o;dEDDlDoO%$F{Ce?tEML17?pX*rq}A_Wei>R2()3cdRRUU6)(5+Fs6-a?Qp2_qSy4Ro<S6fhyOZtEmHS0!zfCaP0&H5*y8ZuvzNrU`lWZ9Aup=dVmr<rUjym6B&Z#~;Tikk4t|&2w~+(?A6eD*uXXO7gfQGH5>$Bf#iNBU<LVq|EcgEbgd1j1F649s4-|h=FVz^kQWAg71o>K0xIV6oH&${Xun6(<TAVqy@=zG?nTLFS?9totl}#iTT)PM0PG$=(4k1wsUgwI)Cj3VmFWS2wJp3`fGu$(<aTKP%akrJJ)~f7fDygO8QXfvO^QLF|>SbJSNp_Q=gxb2mU8c08aH1+NGpsMAPZMJnjv`Pr3o~?{r(BNUWhr5I|<F$1ww^sa7Iw&JRd---?87;hX*i%W+x=!QRXxXLa}m{vOn-pkGss^ODo6cKBdF;VBskHazRn>-)nLu@KYc+KNz+xc(Oe;6UfL=~*AKuw#+5vnb@n0ZAi{!MG~aWgFq<VG!_x>?1kBMf}3GVfgR_@4GNpaMq!0X3{emZ2@LyUPa_uo&XHT_>^!h*h;rT5^P5SM$bh$P)`T(orgpMDTLRFUd)ESBtt?o-Jtra9Iz+%79Y>)X-4DK6QM3L16;W4-h)mpHiibS(mo;9KZvzVi;o`c0()2NE(uD_X8d@awAQ{3l%T|?KMCKK^9+(E*g;EDZN+^Pz_(@(x(R_T4%4?vkc25d37~ne^V%V@mmJWW@;V5?08($LMU*@EqhD<XX3fGrTw1I1AqRj)p7+^kfREXV0kne^Vw)SvAUs`7_Ri&J;AF3NA2Nd5Pz&-%4z%`sXzH<z#%;y%E-KD1)uMVdv}rC4e`;UsN)~aL81`~_vMWP9_W_e1tUCx5_gAfOLO9%LaL-`FkqfsyEnMd~8^X&AC2)<SUa&GEc5rSKWK&q`*bXQa2h|}4!~i>_1Gwq7>h0FlP}NVN0kjfs@MED4UVxW{a!W?F)#u{4TogNXSIs)|cy+u*Rq&e1%fN&CrT8rU=Ma)zjgS+M{Wy1S8-}hcL!uAjsY)t9-x3m=U*xPVCUjYe<QzCjNx*TXcGmHz#yXxXaPAl95c6PV8!A5wkz9F`=#gBEpu6(YRLpaYZP~$Cvk_~st?}MymPOR}NyuY`Kv7{gl41Ia6aVVnW5-fAg)W6eNHwBT)43hT7TExU(sU)X(4<w@F>Ya>t}ov|##6mw0%gwl_vPa6^~K!yFVHFM_naWCuhZL9t_jfM5k&}s3|YGB12N4`hdD$}ZYb&9J?6)@%6$Pw=)snO?)6h7Hy|cmfZ&uk+r%HXC8#Xsz)<#~!tUB+txid#xp`q=*zf(DK^jVzm00$%XeDZ?AExJ~Se@k97;1qqd_NM1pBTV5oT;eoCvC))f6%B;eR3hBy-@gz<#F=uuCV_XaY7=imo(OV6v=(V?PpjKSApGnbVt-baG#730oRRJ0Is9hr_=62-B->dWe{p6Nykhyw+jqjc>$L4Qm;uJW8p7+H3d~kl|({OE#C3yz;<XS&#6QJ@>kQ1t<Fld)-w>4@MPk?e|CTKL5bxAvQ_#U@!d7nyn<kbkKPbB@Spjq@yJYWTHy#dV6a1rmES2=FB+N4WUVeyv3BW4*<0WqHQ^+1h~*$P$er^j+~D<`LRwN~dOQ^tFf2C*LDGW0hHk!{r26Q}A@e!|sr3VWc}67Z7+r|sTh7z6kbYGa5o%XG2;y$b;55m<^5rP3DJ?8i`_i2Y41g<R-Ca7Fgl`-O##9HxFw=<=$iA=D-ki+u-VOn(;X=#UFN<pAm1wz~nrl!XDc(0HdWEu2jz?u_@AYI+DksNnO5*;57GjB|upT3GA=T*4_VE#lJ^5q*aD`bFnlKC4USXbdd>!Merxu{sbrQV->$=AMdi;RifeNmacR`JLOiq5UvBLua2faz(=j}7HCix(<P3wYh0fpw1K!1D-_?Zmg+bfltK2PqFg5cc4GsAuo&4$UMo|lq+^??=FY~YgrJ)8pfMzo+3kI&SZB`_iU6Dkn>p8~vVVf?K^;nlK`aD}}?2$Pc8k3lb&dvHFd>hV3Q!rTNFY!_tm*Q;&8kN4XC=ur*T2oCch#@czO$qBojCSaQhH~^x88W8Ivn_NUO<M>FqX~!L1`s%6^U8I%Q4x$Se0SZ~L4Up^Fc~a>xvD0_p1LE?c(&bXiI@`)CgV8!n{>|wF4&Ioo@xqrz+2JIGO|r{;T)O|p`0eb(7e;2K_hoNfr|9+Pj`nfBnQf%%P(@hlm?PCy$j(=86yroK)HOE$mbCn6b$d7D4Qo>g6D5~GzGY|ICU`wfOkc7FaY~tJ8E>D1LJv4YuH~M{Yr#-n)g@{P4#Ra5C*V2BUBXp}>s!u|4Mwcn5N*l-CblZA{EU#x;CJN!Y?m^ZM(k!X1Q4I()48j`-sVL0njz5(Fh1cp#OpGiDJavBd}D0QTQHcKK$VeXI-v8$(|JqS?xqKXzIW^zS|WZmT;g<1M?6NskqkrHG!GplOH(%*`i09^aTXUmA}R#WD$7KeBV&G{1{(UjB>QP7mP`@Y_YGUB$6Kr(Mm?Cpx{Yd41-amxtX|;~2W3pwBk*F+%cLjT-{DwQM^p{UkEo3qmhhfKN?5}3J+h~^Va;M;YYx>c8>R1!bffr6IgkUG5WV;HYU|kXR&#)GjId;k>iccRJ9>gDC!l~&AvYZJQVkr4ETFh5GbP_|8U7-#^HaMO=_o%pp)w)SY2C$Z=%mq%<88>@AXA#%U`qa=;N(7w;tn;y&Z&S~_4c-PG70Ax8PEaC9IamxYI;Hlp&n_0*Vl421mNIv$68Ca3>w0G%|b|nQ?LQ9VpT@jKkYj|r-n`;e+?_5^+xUAQ%CZvaE51$CsNnDbN@!{8&x=Ta44XU=`Kr#;hZ7+JfNDd{xnTpLrzE&ec)y`roxDyyUdwK(8O{7S#mL}#f^!MiIm2W9+;)nO`ebJ*Oex0G5zvh=PEhU092*wS-`$TE`zetvA=|5{VI{!2^yqo+?pp0Q5V-Zn8O4r3D5~^Ze#e2>ajMK6Dl(<2wexW6UV2KnOJug9snA797Q7hFl*`!l!Vp60F&*61a$*kz)5sL8-h;Cij^x0tDo^qG2#$O_Xp)vGlCD?5p@IanRo;070HQ}AQJ6Iz6NEEy+30SgA(t1>)ewHnlvQA)a7XF5$g469z>X8%VWDolZnc1vF&sle;f&Cbz_}f{5l5#PqRkBqiMw+F-p`})vRix3X7Eb)B8ey4js8#!W1b*{ch{Er;-S;@*^3eAE7*cQx->p4j{%aW*%c5k@(;aJos%+qQ!b8W^BhZC4wm$1`1<qgG0E5Px#FM6lK{QZ+CDnt3?2m)e(Sl6QM4=CkX^IpI8BYz?JxoyDRvR5LtmUiD8ZSW!F%}J4ynb+@M|MA#{hU`3ji_W5;XRJ&q}1lQTNCM?7CX6)Dme?#m5`S?+lT4uFI?FpTkHe(*=fQOPwx6&Nt<9^d@*HFzyBqJuu)Fa1W9cq9l@t;LUWAc!dK=JdvWN}s6tW622k%-1B2hdatvv7lYkO)KWq9?8~6j!&1vGe$t`G<7YhMR;Pg^{Vw0GP_#K6Mk^#=SyIzo2jF99p!TCSToOgtyrfR1$Esnps}A6U>Zneaq{RBUfpjK5J9lB*@-Cdw@YbD8B&3%BmF-(XmnI$Z(Fb^3m804Wdw-dHy|S4SdY@Ryfk1X+sfEJU$i#JOc4SuQ-r%;4ZpF5NK_6~8r&h-2c8+v;}kP~eJn^%&{Vk%FyW^V!R6Y(W@hPu!9>o{NgT#QP(OCjDH;E8AiH^u^Qfi9Z9j3%k259w`qvU4b;%qkmz1Y6o*=Xk{$pSdM?#^&sP1tlK&{FPv9ZlV0=c!MfN@QwN&)9l|M7zMZ3{vL+(TSUn2T{FAN6Re186(S3#;0Ld;F4|!WdtqzzH?32OWw#-pT-`<;hlKh3v2sV3}4#j&2N?8~_Vtu*KQJvxgb#e<5hVIzOH)g;5S#;e5sjrVGH^4+J{TvQF59X!bF`6RS^q@8E)j%rn+F1;CX!$I^k=&B-MfA|qv}W8NDsk{T)mo`Ag{<!VF7q%y{`0Lobv>`J{7;8PlLDuv#Mkg{_5ZbR}=Y^eOWd7D&=BAl~wdk6@!BM&MD7~j&eM3ESvYNKrfn@KV>)|f^^M^}}Wjl+r(&PGMMqC>~cr2)i&eZprno!C&w(OeqPaD+RLY){6^uOX#PiauRsW-LWEI`;6vrW}H0?^%d3^YoN#`p<6x?KCchgMX43ON(p0e6-jxn~&yj7}J{LLp#w#CKOqvaD;qF&q&%Jm%A@0kB`F-*n#f@J(z#cj_?KYl6M?}Tt4TLE#s_p2Q<sdvW>QRYTW`B&_>5!5d2hK8USY^#8kqUo2HBJf8M+T^LG#5g8Oy0$p+8&@pHk<z+FJ6Go$`FLC9g|7v_565XgAlxLH9ZeM1<fX@!;w5S}F#n(*cCRPCgAlm=^n7)TuiF$^U3)@5%}ugr=^%=rkCpH4GY+<LGKOG+=A*yY_v*o=+^*o>N9gm=5o7ee)KJc49v$A~>)!jxRA*J-9@Gt_-$oE<l~859QOFur1qIcz(4A~wd-5b0c)v~nKVx(gAZU4P5PRfDWIMMppmX~Nx}2z46!^3LHFM6h+FN&AVD$_{!qGK28rms|}itq8Ig6ueSWt3)Fhuj5!zT59H&TGLgkeDErW!RSX);WLjM1D^Yv`OpXkuFP+6v+E;8mDWIzdn@>3m<XT^6ZD;n1o$XV#;kldc)0KeXU`aR(%f*#E_B10jj8MHMMZCcc-jNf*kLMnRNJ4KYClUBqNehEt6NffcYb9^t=;!Z4+@loqUc}`6J1-xSQ0&9xM7=;OjJ8fQdLu+Q-^c>U<mDwAkL7#s5hJ^UW0(T<uBYCAI>}FFB-9RGl@{=4(T;l-hqUnz1)O`iw0pgj3(S-x&mkE(u-EN{FBi%arF~kLPV3HNgmh$tkKn>mDmqoDRlPCK`xGlEfQKzN;fzBM2Qe|wRzC-)09k<4A2P>n<r)v0aR9t3~@JdzYhxV{A0_7kk<Fic@iyaIWR3u#1Gw^e{qWWT2W9Poyo7{UVQE7tf=PDVXzXu2cDOR9C-}C;G;`@EG31?V$+>fP+J;4@!*NqHRNed8TtU%Ho%)}F@SgMQF!EP&C%GV`*(%(XXHm}@gaxEzbF`p)ifU<(xG@Y%XV7%bh|6;N`n@$hbEgWtD9?hDw05z(fZpc!V*0IkQUQRE>g9M;dKd?Y_=uI>C>{<*6K<<`DY6R9yVbl5fp`bq(A<7BFBUrR)ALOq|~%aZem9n<}&7FCqy}DEv+$((vA_I?3aFJ$Df3+_>3ps*o>oDT}Y*2&i)HIkx(j52QQ%+nS-6tcfyp+80_{~VCUOFjN`}-ZwsPQv@HJf4%vJE#Cb=9DtG||DGQXxIV`Fkbj*~EIU!`gCzIVio@+Xfyw!1(q9zA^3Y6@(C=v2?>;`?j!W@KK@93D0xm?Euk?fcOL_jt5sQQ=+dy$EfDNq!{G(`22>prB;a}Iq<THfI`r8dM{Ut;t0GNy$BD6!Zq`a;slvY7`_A8|2QSf#1~6-o(pQ+`VKf=wcj{-P>IW6+ub;bsi2IXebT&_e;pnC@wiuR8lrxB`XOmb6~uP&Zo8S<`C-XF;Rav>x{U2kXdD4f}g+oGIPp;sw#*F0BVC1S^bQ8-bJgFnlv~8NCZE=qfTG$LMSy^D?+OrQ#;mKFLKzQ#$sEwO^%BU==JM`YiFsb?zsd*e%4v4{{umiYJH;Wo*)T&`AA`{IO(h!Rr3Z0<mEAn1>xj88~RI1W0GS<(zoBjqd4S1GOi`0{<+VYr5%X<0~VxG}p9#tkS{vd}iiqh%p5s3g3(Cf_XixQ_K{Sh|Tf!jR69H1}>gR3ne2~ud@O~j3JjySLvp5Rl<@iohj7~^bn=je;(d5;F>i9D+S3+-+tN);k((a7{Z!jW@}Rha%-ovd-zi}jpoyEpoG+x5~qs(d?fm)Cev)`_D#!IE;c+EdWar*n+!cr%b6<E-*w|cNk2dFXZ<BrN~pbG9|BuLb|Vffe*j6!+5@4QoYKH~uoB&~8|}~;U$z)v-^MD9EJE*NC=-zu<BkF7zxp6WwH3#7BC{JLj_MpGGcAG@Cu0|Zjc6Sej?dMPS`@j~KW5E(9<trDEfDRgdXg8!MzfpVG(4_D#eS|tr6Yd5F3LcGj+YRQYz8h3SxhkKoMwnSI6SHgMHO)6Ly&fy9>qk9VoEzCr+L4c5b3vLN%%X6#d51Y_Q`!x_wU=u;SW9_uO(I#aol9gftO^L`LN`{{Z(_;Cmezt2HX8I#nCm-2MzOTjW#nAO8>duL&)WVIBw<ulB1w%Pp5facxUv<geK+xYjuRsT!#Ggpi@hbU-w)jJFwy)>Rw7prAA5d8E`MO(N%m8W|py@Z0H{gV}m=v0Lo<+M(Y9#Lo30;@OTl0ta1<o?^qZpOePvn7&2(@02u--&a5z`k1`4&O5lfD2Y?a#WmlSJ%Q{M*jhKWho$$f|EG_k&nliHUPg)WC;qTWE>sUc+(MLG%c3A%A$|s{54FJL#&L<s0dBLS;zw?0f`uLfYXLSQa_Ggcver3Zd@0{jdmfD<qfiU0V5tWjprb7eQK^VHgDheJQaci~gMwq2Cu~As*S=>VTk^f&Li0-p~I+(}g3%S0G$4DF677mVK^}rs4<3+2ec}{L50B>XV&+?Qt9uu+_nFKeB31jd~oaTow5|vn6Zjsc)*eX~S!zS!Ptqz_lT=3?wSbuWb7Iw&r=U_O~oCY-9$xrjry!<qBIxnyL+V{|8Ado3qA5XjXr6FO|m)Y0binI$%L?VllGNt1;?$k4V%Jvl(yJU4Qg5<B2H`+eNHEs#G=j3SvHp|&vA@w5BKCqkoAOk$PEWx>%6as)d`d`CWm*^E?n8xpc(RN`ikEo^8`6~ao1{PgBAs_aLy34`=-!8FFV-TUn3Buk4DW%_YnywcTnIm4YY@?8z!izT4brd8**FS}dnF!n(dT(Tl0>@s!?>v{3t}b|z=)mqM@G-5rXw~c~?ojXptX+u9L)u&*YY52b>mCHU$dCSTNFRhEok`3Xpym=%b3DCyfiN8(H40`y#uH4V76T$>t><8D1rnzo(NIz7@H=b}q}yOoYziU(D?SpGzI6aR&VT~BU7^nU^G)6J0Ozh6BK^mqj6`E}^dN{2YKgn7yAzdc$Af?NN7OlX?1#S1S`Sdbb=#YC$ud#p_o&jm^n~N8UfvK$G`0+#!lY&ioZEs0viYY_mmh`WY-5&2R72W7>H)wt8|VWFk$N}ysh@%7`>?Y?2B*~T!EE#GxILn=cmbr3MM{wd7(5yj&PM(aNO7oGPGbHDZntN&0s15^0OoH_<f7mS`NJJo#H6!qeS14+*RuKl6v7R$?%h?=#Jdr^**}z})Y7GqT9s>^4<OH)!>g0b2Ls;iwj3a&#*OPJEMaywY5V~P@W&Y<&xzG?@>5+rG^@7M>%$=cYNN&G9Fhn205=qX!y*%59PpF=o$S2ZJrJsQ2`UDOmq?<KNJ6L*NrFC(H0u|_zvW8{8<aq~L2Zcuqncrbvgt3X<n)y!rg{wSl@~I-rBxJIA2Zk^e6uXJcQJ(JdH!f}>4SW1lF{+w*YhbV!N{pu2y1>g2kvvgj45!)c0A($Du4XoETKw~G+ZxbOI$yff_Zdp@?42ba9r4zPPb-^d7#-X1rYF~5c3R>i6_2oAA$HP0#1rzE0VpBBKA`YY8WM<LeWF|Uuy7L2>2m~87NMY_mg{%1>HU_wtQhgm0<^8ri;9HT<pJWVu_Am<A<A|RuZ}~Hd91C{h1`e?`L+$;gq`&3_J2P{VMoj;BaTlTOy7!%1gjMK!+n6*0Dl=D)&KYDT(jUQqnNc+vEc%ZKE`}waveNNfmVMzr)(S)7^8fW@IH{Jk^aJ?lvuvV{-WINN{|x*+(KQXLmo*ywmaHpu<Tqn-_4gc<70^sig!1|3|pYdisWhgJJKtP;ve6RD;zlzjf=!@{YLm<L(Qh8z8+S`+>w?Mu+~%a#1{9$Le<x#>F@DFy1Tu2@h^m;=?lWvtHLm-0=+SN}B*oah=ZQlrT@j6gqf`LWW|Pf>tn5A)o?Nw(s1J0j2E!#GfUnSaIgR3J$eVN3w+J4SdOTlLP4-4;QExc1^<ucM&Xhe?mna!^PF3>_144+kYUW>#99xq#@!5u~exTsMBPXaz34=>(6PB+ZJ&26um>pOSx2e-3}WdCo7%)Z?k#pMg%x#7-W@(c)3k`Ze2e<-GdQO6;2(yNa@MHF0`}jPF1og6^#WMT0G4IZ$xB0iG&sy)B>6xBlZf15LwHfzlO~=rsgPb+$@&(V^USmFb~64CX&WANC-!WtUL<$RKy3^YgX5;f_fIQ+%*My;b@VfS^?awuRRLF(TzZi1PxB5Wt?AC8DuyFY9M_xL-0(drVT8TMFR<$qb;H_$?;Quvi%7k#%}fd_^$L#4X#$l{5gxQqlB&JGpZlc11GY3(@x2dI}wso4+)0F;lZLpKLZy7F9Y3>-Lr!vLPU1?(fLC(X8p~@fA;&4Oi%o7+<Zz_!i`NFG%W1IHHqVCaUoNYNG8gG$$<StQ&M$_S4R%Ps@q*iBLWje9PNxkG&+V6E2OPDO^vDFB10UP<(ev8aGG8-r4#Sl?8maf?5&<w)wx5~)-yQmB$wesom<SEn99b4$Uia|<Xagmk};!)UC%u%j!n?Ga4=crBQvGWX;!_aH7_idS~jR>6cZI)G$GPJtkuM@+A~RbCL4eNpylV_pepsA^P_T6r#j-j$}dr|E<YtI^i|HV&oh&O5ogA6Y)PstX4=JA#kfe4P7-@SL{&rDUG7$ixiA&2P-AO75l@51v#QIh5)>Ak+t^@~M#Z2@BXZ%5H9!Wz)QAXzKsRWw14MpCI$=_*P7>>M%eF=TMJs{F%kuHh&D^N8QuHVQB5;Ao0u1cpmke}cB6fbS&86MyWhLoznHv|_4GR~oI!wZED-3``abanUlclY$MY1dpv>dgS8)1xcUB#=IlSLYlu`9WSv|&M7$whz6BPO7z2}Kn|6|f3(P0P*-Hk$d_jH!Z;N7f8fM&=}>zZ8ro88o4kTGh-%v6Jl~G&?dAyJi}MVz!jiZcAgF)`HoJRfigMF?>T)G<TH(i2*|q5Ocz$%*AUG%UFkJ=HhK=o0Vln91~YA9X&BjtEmr*WW52|M#qfk&+O36f*F!2u`xl0b%V~1)YA|FBDBb1vKq8Q6yZSwpMb)FMWB;^Ud4GXerhPqJ0L_rq0;E#HTTH#jY?3+K*evUlx;LqGcnC3qBblVADtxTgr-bJvX~7Y5;!svriMeoG5C5==xRfinQQGwG?hu%2-;y12u#A5#iDT<Q)2)NHk~p&%<ZGjmwo;764F2dnp8AVOL-tko(BOeB;i_{zxxO5<ML6jG!<)V?chOm$FTU{^A1YkE5oPK4b`hb03dzpep+^r+K!^DT)NG)**NK3E4TO<>g&qKWnlwj@bG4{&+0Mi<&<-=F{NsO9(0pr!n-P6>)~eYo@=aS@5Ms-$9_<qYMLIK5#ov83{F)fczQUt{W4uLE*aBvSzSw+c$@|x21}{BGqb9jso7Z$t}qrQ8N=9MAICVmJz+qtO$?2tqJwN&&zZZ53;u9ZQ9j1NdQGebn|O~8zE8^EU{S4X*&IrhyHeMy0`(?Jb#l{cI*_hb5XDjH)UhaC)yM0I_(ZLyJe+-{nW|Fe4WH>W!HTlrKuS@*oVE5^N@o|SOl1ISsvx(j<{ksXr92eN=+arOju~s3JD)!HR@6XY<Wh%Pc`_MoKb%tUbz9tPRaK0vpQ>%~qcWn%(qH;AG9s!Vl`6}amdDI=G!Q%rt*&|~XlPQ(A{-Oak7+%YLn8H%s+vAD8s;FvBH_Zq!-a(hiFtdwXZ}0`I>?+^_ha1@+?&k?5CqUDKdK>6&IXv978>u=gk_D*pScCcJ&kbRi=L7?t?0#W$&ra-FnfmhW3QV|PP%4Mq}!1~5fnw84rCEBLuND`7%YWCiOwPKDCLn&YLzjA%}yKhmXw3bb;am`po5%q<r*tSquM6L0Gbt6+3gBtM(+^JX>u+kQ-vLCW`5V0#(mBz&OG7<)iDS_#1MBy<28(?(y=9I3};7EA(}E0WF}UrFd=>~Vih2W54NxhYasK^IVC(A5DZw;XdGxfY)rr&U>al`D3nRbNKXLpxxxS<_uio}2*OD4K*K`C0b;VM$(S4!TB%bG?iw<R0n03ADGUZ;7u~KbA{Gs1gQ;VInz@cxOqQ)KmtHfns>!OqxkLH0Ei#mcdPveox{###Y4ROE_Qwr=YcXzESm(x4w%49>-A#Fa?2!_=o$Gg#78`$b@QE`ykuMn{zBjwrT>7K9IC%=o=kMP|mhU~XOE-}*N+=MI9ZM#WA%x^1-mwN5beJ?}3I8QA@=HqhLr2Jy$Wj6yy64a%dkoQ>H|HRc6v^a4=q}^qe$1SsOujuQqraB^9wI*OMsav4d617EL+|(OT=aKtcW_CR5EIFRLp)O??A|5x=#t_d9E5BvzV^DgF*9@LSd>hjBu<#(<b!Yy8Mc=YFhYrQ=bY>3>_JGPBtEb+<9CKlzBh3W6DcJD?@s;#iLI6@0))z=9gO@m{zK?2M`N{bV&Y*qtWq>eGc^qylhU32(@%?$x`?zvmM`>$89i|ei_SBf5=5~UBU7z)3ZtWgMVrVrTQ#RQ?XlIw$HbzT*pK~Ht*T!8ZPE~60%V`ERBve_A0QK!i4O{0StcgdpFw|dI4i$e)icbebUlOT3*bPh<{0dk(MM!2_AR}w35lN>8m<qHh@FSS!|_&hb}3q0aW}`u{s0f)*H5z5@HmX4v131LQXQz<%THD0>Aof>%EK<pJMr|&J(At<A|4F+EmlK6b~_86HAG#Y*q&qO=kxOt_i;F!#~QZ?=lPo&`)5d|qhn$YLh_!Z{6a`1m=l61s2a2}7AC>!#cFg?^i5_mnU3<y4}HrGp*#Hd=-hR;<7cnGQTlV;GCJ5?bMSp@%|+-fIV#05F-%O0fl&9av&v#g#*v6r$E-Zm_t&i#Jv^eu^_L)_wdU;x`KWF`?g#&Ui`y!32O<xAfC2gxkc34$v5`W`Km&mTd7xi)fFuDxq5?@s(j@s%i2^!Vu&B%s&bpTo<q)M+NQIi1N$IMjm9%{-)okcUV5?z<RCJ0a(Sv{mqSZhJb|WGt9z;_FWt*L@tw<2kx*`Oz%GA+xbTkvHc%`x``t4)cmvb9CS2Y=jMZn5pnU_n*)D;_*4hLd8T0!x-FsDXiSvbRbi*;)0I#<g=*S9I4Q1SCAcGbc0_2O&LJ?ZbYwaU<YZ-%d~7zbTHM+=tiJ1`9$(}G1TB%w`{Jt%;Y_5&W#0UH*vfWl>|hsWfxS@ny)I@!E0Y(l37QH5F%fgMx+ZcM!|{~AZHx!!djTPwRXU&r;!;-kJrg(|X!iNP7mm6#@uKC=i6s0Jp|Xf&Bj#YLm}k1M-^*(>_JU00yR3-_!YvgZu@qu$;H2<%4!{P?3|JTTwdOOa-`fwqZ~YypLB71}{kMS{98VkVkRR!#HYeMWw<zZcb$U|?WSt1<Us)dkzDVMhAGQsF@yq-uyn4w6WbsFaO$I_$HVn*|iQ6FaIB=Vpgh_trX{PIQ@UC~edXQOYCxkzizx1x~+v=g#pzZV$F=f8Ec?*V_3@cTK*2ub+JJKQ;&7xyR3+eA(P?U3%!vJr!cR*kFt=I`7v0{-4}-(O-n@Prhbv@B95ncQ0M?i}5`+2%m#aw!7xm(!EL9&aSyh68y)SBwOs(ocp_bF5TU0&`Ahidnh5l=I9Pa$q!wW?OMm~*4kmShVGkeu0a_evy<%d9d?v5_U}s)E*pIC^-2`~qI~ycboQLj$M)hv*ktqj7o~jY9yBQ5gZ%hO2YbEb)_|Mq*x<*w4ZXX2<@@euW;`uA;`{KB?=|NfAGCJzV&R|K4CQ)qaEM5lEC>)9I3933h%jh`$!aj|R1Kzy$nS;^81cA(zT*SJ(XinLaJVl7?u5<)3ao>f94x?mh69R!$*V@CvqcmX+TzCOUW`mklzOZgq0xX9$U1J;QH3V7JoK_C%hJURikvT%=yq&Jb(t=ULN}WTY(fMF`^{bJHir`@^}_ZVy1ISO-SIj0PkZM6f`ein>+eA93$d7}c~6IhupAF!+$N`l$wrvOeUPw}OjQKxlM?~u`rQ4uraY$LRr}8)Gs3hgQ^AA@vRpwmfx%;nq-)pFIbTWa$gsuu9{+=EKY{*{^6lbPwV~}jiJLTTuZ2XBHdj^Z5Ze3Dyv2V=(q<6l39BcpjxfF0@WXMoHJjr(`1CZ~I_0~{i&?9^nWpkz=hbV~1f^N;^r@tifk;+S;ITL!3~PC8s*g24B9NV6Jt9)=-*aCSoylq5X&uB6q|t0eqtWmL%wt#;-=YeQEHXh#2^S(BTisb5(SS5E7!mGSyJo;59AwC-wKNtMZDcZ!iI$t6<Idr5I4BN|XroLwQ-@@)df2-lLjju84AB<RaG7)S))c|98yj=uBVAwtD{TM)D<wby4;IjXxegL(N+d{A!bWgZ4FK3oIOgWl{oM71!;TYUd{H%C^xbRC<8287oHK&#-owJleqWe?^1q8rh!-ff75Q9PUtiG;z@W>kRg8tv4t**3zsTngn?en*ji^+Z=`jKTL688$Pyier6G_DJU@Q_z<1kRfJ@ny-63R|R$%2J=K#Zs$ltCH9kYS*}0Ko`ok^}%=QvihY3xiuj_X-xRb-;KUkOhA=A~#T#^XTZzGpgr>Dx5Gsv@za4)0><x30YaXP;VTfcM7{}fTn*!T}nxtR=o}G;&do}+^D~7*!JIf-D^!ISVmnG;myjAX43kg!F_co+1_r*OQ0HU2;ZrB&_aH)zzqs*Cup47;<!{uo#(R)Z8OYb1#Z!l0~xeUTKW!(wX!Mt4lUnyrt}ryURK*6`@{npTD`gfLKttmzy27FF)xa}GD5Gt@&coSACy3FJ9BPCL-^5rx8gEPVqAE?84paJIAEaTU`fr1KHY0;e?3&Ge8^HOU|i=xy8Wku=ee#5hq!QP3662>whP;SfLct{futIm^BU*<KNBmRGdf-HD`uWABpe#r^8NeH>#s+z%X;H~wiX(amE>(L1t|YU8P(ml)V#Ux99r~1piY~I==G#kmC&c_r#9wr;ap_Qz@eXQ<z9k0q9M)G&ht66f%Q_$SiaYV8(zC31Xp&?UG#3z1W!p#v2s(x4i6np9>>hYXna7YYUF8nj_r|!aJ@#us)4AiRO}?wAyqCl_48VQvNx)}{?GQo*C0%A!=0TXWT`m(m+c9-HSVii3<{6`t5yj|I|VQXh;`=l0DU2csK?>SONGzUg^Z}=Mo8S3ka)+Xn7U%uu%(1Z>CjK47im2KpkdA05M6n)w}YU6moqo>^ia(Fp}f;N@wZ&??dVNu_D%DSPV*B<?Ly68j5*3e_H$_+Tp!wRVSj>$wMGVq4nG*Wx%j>ZPHw*TB}jX`m6PtZ(^F{Ij;bIes75?O3RHmg#Wd)dHu8}l*(6KY0|mSaRRy05LxW_Y4mNG=21V1+k!)MGS#(U~vHUI}%ACbX$ZL2ATF`UEm9?H02ehPemPO)%I;fYO*+`X2LO6hu?BSZC={C1~3X3kC^AV9S<~_~vIh(0B&0pK*xD}=vaVe-OZVGf4=BOiQ&rVO!W)gRp>03LRNn+`+F25M2sHBsJMKPtxNn7lyOhsSScn*eWS7TPIYRwBq5`l7eMz=KCriE@CfpAK-w6s7497g!d_DU_-DtGHZoduTzoc3pHnh#$S`Xlyvnh3vL_QA?tgKR@oh)WM|pa6sedIx|+N7MYw)TRxBskb+Xh<H6MKWmoj6F{b%1&v_ql*OcB=qdt=PA6Js8X<`nMcJl~vwZ8yRG|=*V7D|DXFy)7iK@_9X93!zdGgAa5GYC2#ccSnVwC}{ZpSe<hI{R{qSBKAoTmOpuAvU+?PAdZv9tQQ1`1@lfS4Ro{!nj=#f~mebvQyV=o+k-qZ7*-{YF-H@;}NzdK{ujxR29Sq`Jn91GZMHMY<+G?r3b>Y0SETcui)RUV!rqhO`*K_1)Qomz?)VNL~u$9*JqZx_yb6e)xV1Lu#u`1sCVG3<{~Ygn;$f2LX!O*mF_d-m_ww#e)RHWU94%^!ey#)7WhrqQ2ZFa2k7h6wT%g6IV#btn1?(yka<;9{?&+`C1B=y?%(Mz>>R;Rvunb^4Lm0ycvBrhe#kT23u(}@{Mg-lQXMnyLvhBYg(&x;WS)1F3uWC6mAm(+?8<!4et15kgo|tQGcM97_A3!LuoySB7r22TMQ(arn%b`AIBPzFx=~L_eSAc6rDC^vtNfGyj!mvu<hfxDzW@=){nbhz&7eX)&O>E6I0uRbz-C&&Li)o#i|A{DPUaO2aIbfYX>2@R4^^Wht;}=%_5wKjCK!Ti<l<@{gjjiHAbuZtuGcTS#a1Yaja${<wF=s^Wosnc`Tj@9PCt8kwO>b(&sZF>utO38SeUH560)(#}0Cf8`Ed1vdS?I7;jlzqq_tzBZmxCS}{c$Fpv(KiA{mydp&BvTRP|+gPI~rd!oBQrNk6iB7=&a5VXyQa~#xsg`lNk`K245k1Zq6ENny52S8?{Uf<>7J{T|(Eqv8A5GROnG!MN_hz+ovFjG`)WiNP4K{EvNlO-JOER-$KU8ja30nf4ibD4TsJEcc5FDQV^Aw2Tf)m+F5d%$@%GwojP6PT3nk~b3;QLQiW6`cGCvB`X&7-vRvzdvq~l|7?~&2jwAEiOAFSON?F6qnkb9kBMH3Je%Sa1c_NkCo;X6UfUE9l7dqtHh2MSU83edvup@kqZ$i{L=FSjGI$lenrS9B-o?f^2T&+!X^H!PPZ6M*<}<XD^T|v1~L$KCp&m7Dr3;giRG3%(uk&#T7RTGMkV5?TfW8wg{<GXN7a79gA4*pR7nF{qkWQvS<1q^RIw1Q{1(YGe}HsarEas0q%yfJ_x?F#<3Y5g!l(yb_4xV(e<V?~Z1`5$`keky@nxi@Md4{?c~{^cw4h`}dl(N+5eEPb8XUjQ9)CWvXm_RT=LTu7y;43UMK6wIV+;-|rAO*9&%B2Cd^))aDl4ghnG0pQ!v8=8eA5Gp_&$4QuJ}3r59hXvj?k=@<3}$7@MF`@>kFXR<&@qiGV45}GJ8yHuMI2R)+!;B8McNaJ6jvsF%anwY{K6}NE^2p150P@l1N?e;_|O<%ORUH(Y1jb#RW3=delg4kGU!6#w1h<&fc@d)t<Up8J3uef7RYjDgmbuCyK&u57XT@Lp2WL$LR+C__xsrn8~ysRTJ#@5kM{RGFtDRt<Ji_5q7`whN0vRkXVPXPQ5J@2{c+Vb<XR6768><Jc;_7$D8e;0Af~d=_=GNV_X))M0V)9FfYI(EyEOdCaOz-OW}wRWMh2(_#lX?JWDwxEvR(m*ig^3J{<^$DX~DFZud+_>57aEpCqSLpWlmM&%Q$`b3F~#4c<gqK#ev(r3;t&W(MGVMqtuUH@yqXN&pCA_z$_2;&~`JY3Cu5T75c<pmw?r&}@3U4CE;=-%7E7^Sm1E{;#N{np<>>8WYN_!?u|X6PCh6S^Z0EjquvKxG>`7<h<3s2zYEMwsYC3a)Xk0lHNAX7ysOb4gf&{W=YEJza$?OE!O5*0n%vl^oql(qZoaKy$BSlb%i7nS`;q!u`A518{Ve!Q2Ur~;ha>vumiNm-pvw~+c3;2+&8Eh`@Ke;st9U-Q~(k}7Zd}}{^2HWhfMnPXpTn-IM_8wY^TIk6ehC%pBj<u(Woa)42_{6eN_;>=daNbA)#Ka55IvD^#(_c1c2B(;h{|oFC<4c%tX{^m}gLDf2ceZKz<DW5-gkgO^Zz{=syT!TsxCCX@9i01k&V&;NcXXHI3ogaQ&Nlu&}8-iva0K8X%o>CYuCT$T0H@1zI`$9W8SBu>xBX1t*>Ome@*Y`BY5DJYix|POiw%4Mqt*#a~2si&zZ^&{2g=@(T2k{E;4#bq)e@M5*>ghEnAXJ4`tn1^PI2^(Yp>q<P%x2*Cv(FcHmiBe~ZSbCvhgS~(0j63rV1VQ4KCe=iUA=)x-=08ve^!Tw2&*r@cNT#Y;vaq|&;Il+jv)2N-qP>p&c6OlSZN)~)k3wfC+*TBS{yd{EWgf94p{|NEqeG8{jQ7drs+1dx{fi-yGqOI}=tYJcp)L=MW_M@skz#mNrm0%6$b{)og;4AWFmz4Bn%-qD!(Y{*gAOue53nxdVKL2D*)~pe_9&L1OhI9=kXZ!$oJ(B-qsezS-?Nep(=o{u?L6Pz!2NRY}&=;z+Ewt^Bz*UdugqY#*G0?gnI-|!%-VJv?q;8z1m~^MsJ)ic9To*<`nNLiaZ~;NHbDCu}9-9$naSk<{?1<1R9}=mmfT?3&nI3TIOmz>B;N-O-uCUtg%Vt2RCmm6vDPT9n?Bf31m_9d65(Q>-PmH5~mzPDS0yCz!pcI%z$QYP$of(*+Fa2NZog5uV{M)lddjq_rf0mT`x~$KP-*AT+It8yHxu?8Sm9UsWWj+wA)W)9V8zS|D<dKBXwE%4el0q(jF1up=gd4M_EwuOy{?8``2V~BpTf$co9<Zu+$)y3brZdD?-WYiyIP9HL8-)-S!D_X~?e%s2<u-%u#no-N7fUs*ME40^)X^5M7a@^q6zG4#di0#vrfncxlbr|qNPA`ql?Tu);(#ug*x0>xd+R>J$j%JpU)@pziz(C0hDqO8b_8NhsF?YVNHqJyJIyP)P@HWJ#QTuek2);``}%U<;`tgfa+metOMY|7Q07>2=6uNfZ4Ayr#(8P&CxwxsHWv1M)2G6{RVN_%8))k9f=FOftR<uQ(QClM`2m2l%8U?11om^UO_&`TD3D1c^7>Kt5Z$`k`!JUryKNeaEj{oYfSA$#oSeOI@ay8yI~RMF!ujYF>on;b_)z_EFs?L@#XUx0TLzJyk2nqqU8X~)t|EyWISr56?WsXGueS(!4HpkXYhMsU18F#9>ir*1XqL=B?1p)S32=VEq4r-w)^SH+AavB5v+)*4PW?EG>!B==7>EKSI+0JRqWN5Bt%tgku+|iYo1!;_(c`%hmfivP0KKo!6YF(MmM!oQ)d5IRAaWPQz>1(W5>`G$CIHc%D3C^Jy*cOvp#s|eohZ*{0tzbMj)gn3E0jrmhhGhr#L1K@0KmkMD^&4#%NK|SZ0J(aF`ZyMJaN2B%5#$o6z2gEOs6#HF|Df2lqhamSLckJ(cV7St3oT_fy4k%@d&goMv@#71LO^X;WOujzYjsLH!LGn5w`w8!B&)+aDmNWely}yz%aJ}>|nmUC<S`VD&&Wl5ulckud7J?#f_%2)3bSpL~J7!2d>(oHZlvs27ooufOc5RGsgk#lZv@uerNcUS@I?_Cb0;;KO-&i7+Pi8p%!}JN|>E?P?`wi>ZIFq0G(psVswtZs5TLrv!8-|M+HCH@O46a5J0|}>VEhjnwd(~^C(B@Pc7gw+p=P1h}3aN>-H7!U?D>UqeO6{{rAX;1~hWVyscJwmf|Vbk1&qVN_JKk0UFs=ZTKeKCeWrsEhLnleYx(<L{WeQ1TE35$B)rlQL+<lB~JJ@bWhT3<MY;6k!Zs*SwYYZ(BSSM!z3ZQy7K18PY~?`cTo##OrEF4kr_W<8_oO};Ns?3hu2}gQZRO7_npm)%K+0b_Pp*E=H~X^T6(bg$SlQBNQMHL&_DXX1+^i~L*RzuMV}v<;{|2##nM2qLUA~<hGX-wcpM~sEO8|j5fuOLiUH2I5@;RG4@~>0XKIajlLKc;H2F=CQx#l%Y;vQFwe^5i=3tw1wM~J2OQj}4W}GVvzF|YFdCVmrS)>rQ4J&wzu>WLE&!5=-OXgmHOPo`+@@dPCO!tQ&!`vua(>;BsgYM^80~xQz%ioAS;ODomudya}I$fCRl(i|i2(HYwvIbo!itM9vy@g4|T#0IB!y`h!ogruQg%($hB1_Av+)OYCg`qVCNwIT+o)C&^X1`+NV0*39i2#w>YP<M!9_E;=J_i)fcItMM()~d?+>aEvRc|_pBvt~NDRGv{PdSID4b?)8Z7Nq9bx)gqRT?K2wJYhB1!rVSd?3{Ji@iM8A8M29SxPTzyN^3u-gdDIvo|34No{01B%kig?6L$QM!|v{ZAh4B*)JlddC$@vNaRd)3w4f>23Dw-U8`_Km5%+Ep`yu!4W-<kaWNxx{$+=<X)PzxAP<E1xDAh1+!qv&iH-k4;P$d$Yvh~NO?rXy+tapUBJae1X~bNF+j@vyDq_k`t%{0y-w@Yn#t^cf02QJH{7o~Ah39hfh3)<2`puB*@NB%W`>>C~i(EE3V)7?8NCa%&?QtUDA8J^`Wej}~!X@jzkz@FY@k?X|6zbCr#ZQrm@GEOD2QPk?s&~`;=oQu_z@?&iq@Wna=nmJ&!Dke&wR@LRG|1|;WXTAeSp3b+aEON!yely8@Gfhy;|~()DMso(lfQVWVh3K2dS_lVpOT{$m1YA%ylp1zb+@PFV_D{I-qLT+AS)G2#vPSm6y}hGKKJn0v$!%K@^A*Jya_w|hO<#AC+*jBPyvYv71f1A_`7G4+$eikmP35reoXrVL?}nNJhuA%#ERz1f2xH1!Krmh|H%DphVf13>DaA|HJmm(>w|?J6nS~q_V(`@jLlv>LB<KEBe0Mo|C<M4-D!+*i6_@xZ8rfQj^V6W1RMVqii)iv(W!qgblZYxRsU(lF$WE4nRNFb1Q4eoHsI_uM%IOazfwLs)heE|hzDiU)9NmK+?0#GEu=mkfs`$oOf(qR%8Dx#WGC9i7+fR)uj+^<Vj}9Q2ejHfwR3b;udI-?&7jU}Z7QTR^$4(D(QadZv@bBWz}4z73)hR%)&^8}n?T<Snz3-tkEF;LBpyNhBz9%fpA9i|2FQHKHK3N5G~>b`+#Wf-vK+}cA8x+Bhc&DO&7D4x_4STA82-I<DeTUAS`i2UECS8aIs)@zPwKzx!c>!nkb^seXCBa9WFQJOU_0q*WhpFIhdE*WWuS?}4+V6tssa15XJ?9Pd64G8c37iG;}aEt)*6jmT^_^2ShFKM(^|@D1)4ZoUE?fzDS+{10oKJ8J@hmLq5~mF2HN-hCc0(%3E?|0b1yOg8#`6kSZkhV2=wQ2>Nc=0CR%pL@|2Uu3|{{ql_fS>ss~DDWa{<tU4Ob#MKIJ#2LOt^TdA370M?Aapz8xKNoB&XAXd)f;f*)|vfm{58{O;bOyi#9Ixs4}1Daqq;l5H&HSiG(Zs}e}I}K8RRh(of4$N+zDYW}jTqOJuGD-)Fkgo9V9T92z49SInSsbg~E(e5R`TgQ9ipHiu8YM51hujr?xiM5X>eY5y+4vi_$ujR5n@nH)xb1~k6qW!tGclDO6J=qZL8mTizfzGQIvbo@2uN{VJ%-R*%_EHUoDN3F8Cyj5xYc<&oHQDDhbF(q=U-e*W3d&<f3I6y^`D95KV<NU^j^V4r4$z6&_nuC+;No#w*>SWr3h=T26wTB`_kxdkyY-vFn|0EcU<ki1$b*&u9huSV@IkHiAGZJn%Y8~Yun0fL%cXNQ>`*8q0AUG)M!JVrXFF1dkQ%A4z@;@`;ZAHQ7<jKj>vWFL=%t&%Eraz);2ew0;JeK)V-ss3n=A0WSKiqlf{*psnI`lo0^U|U7(7zC~|iL{j%L*zNA`DTEK=np26{o^rD^rWoSK44d9e6R@rwYf{`SNB4Dri7l7NzC+&cg0`mPYb0S>y@A{c1=xq>!q~X&+`)hY{R~<lS4KGyLH#^T~I$M!@Bdl>0%{0eZY<#VKhno^Y3A41<<i!H&K$>$@;FBV$vI&HJM$8vnT}O8D&7+>QYV{m3T*%fUWH1&dfTau`^&^~#LI%)+>2b9WYWC@>ppGz<d~MChP$B9}MH!rSV-H#iCPe4vg}FYCDT(Am;zbr8lpT7EaSO<X0~iQ0b+{HHi}$lGWs%`gF&1wRK%btA?T%7tAFk5v9TWC@qo~OUwL5%nb)yQB#*>R}Lse|MzElR_50ls8#Sp$O1skSI;@*KElILWe$M!FEZQYO`R~p+DLt2;TylK|FgFjfLV|l7~JOeu{A?w|fM&gdCS%LJkPin}VAAwWmau2V0`cM^~gtj*}<pIx8kYSyZNow<pUDtXS8JmIj-pL*tk$aABmF{(F%>ioEq5Tf)iYkq=$uS#xfgTpv&0@vmf31633?qriE+{=QF{uJkF7M#2i<tw+ZQPYtp_N;+f>3E8IkDuEd$z|x02O&U_r_~Yg&ei3VJukLI*K*1%mwnCmpPRa90nC(;rQ!Njg1W+c+$Y6A*L;Fk*!8d3rmtGrd4_kT6&h=qOSuQ@=F>OKE{$nA4C$+W17y3qAyseEcqb=hOr`b^(}yTX4Nt_+W8Wt;XZ~*PYWe}DQjSTr*@|7MmS3KVKSto7$KVKpQ34uQ|LmO%tqJ9HVC&fVGQolNl9zc)h2gE8Yx&=)qs37a>O_q&?4n;!E@v_-8JAXVajERiUmQQT;hDLOmX}801xYhm#P*#px~n#UN=~rZa&JTI5_hG>I{x=D$jF`m9C&4{!_dy>W*h!8v|q?h)%buk8PZ{hXY7~3`JY~`aK+rL~ZgG_y*XKVlBLeuopmXh&089{cM+tYUK#rRcqs=OS6CHzR~>{ag2l!j<p<J)a5<7s^!5;#Q4iD9WTry@3WqF?<7ke71>w|F=@Q@osW0#PBLD89GqXX#Sh&uH5~6af+^~17^|yUZu5@jq2K5v&^Bzj+Ah|3iE!3$a4QJJ(D(EMx{*=HDH!L12LlP^4|pfY$<*U~G$6J=GHI#*54a4IQ7ap94H<Aw9Mw6=TGmO<8wNzI_|Abv-#H5h@k+2-9-mWN@j%g{kyU$mZ9FM8Y58zG47u|d*XPQ1!lx_zs><1^l3;>UJGyMZ^gLSWC}6-2d$Im{cj~vKpb1JWCsiiiP5fV-LaNpB|5Zr$?Zg}WSr7s?7FeLb$Z@B5AK9_#vZ1cLV)<SSpDYQXVfloUa?kA`oe{gsZb$*oh!e%YpQ#XLx9FDYJLA1d7J=mfC0uPbDAa{+!R*|=tDu}+GYW?mNYwav<9GA%1N2Uh?P-W)TNJ22Ni?Alu3Pw(Y1tFxDwl|6wqwQr5V?J0Vl;UaHqmp=cb?Jk1@R5A5`DuW#Q2->Qp(P)tq;#{hT6)@0ZKwWJCqIu8K@t?_ruzx0G7M_B>y-sB4_x-!?^xr_W$j3gPW4Dg5#K7;&1DXGiXMtaCle&y4h2k|9#pf*nm<B(0bP;rF+F3M=3t#iB1p<IL`$?A5u?x7=6N2G+@k{!@VtU;U{}lWSae3nZ0kuRLA)cnca<-m9t}l<2^bT7hM3U1N*bB=x{;JOn^468Nn6zprs1e8dzSJ<zYTF#%KgqxhHtsBJCs$;15JX+aYq0;UUSLq!h7Knkm#vNdtKnzE3@b>Ys<!?Y{rz4i@hwaxx0(1hao0GBz-FP71}4N7h&aN?K`yI@n&Wl%bHVnn1Dqzc40C06_Qvh4+J5c!@~gXeELrN*3<pa(dH~w*%R7u3t>=)$>>>=0anZC2DG1x?Vn~kkPgReK&qwk5$mBL>^skYnr@Y1r_GJgM8(ipf%1_597eMsMrb{O~?S)+k*|$bdJS%(#k>{J?U`_(eP%k=Uw0MGcePRhTZJOVb`Ij)d?{*N<Ygu3of(#oyjZFkEH_Mw6tq`7ocHf$Rx8LH?p+_CK2@F=v{d$x1z(CkTF+Rg?ItRIMlb|nVICU0j0!I&ajT{oSq+p#G*J_%$AyE9wvd~d^0;THu&RL+q0aU7%CUYn3ixg6#!p5$^NP@><+d?v=q^+frs;cZ0#+ns!7yn)Av~jlqy#@ygHY}<y{Fmno*?fA>Qr~&vfnIT%nbW3B0N>%E+_<OB*D9=12|i7I{Jz2ZF>IH`4!z{-_9U+dt^0!!JnaQ*?DQe}Enc3Q9p^ZInt&dN85~rsDuW6ozpII${Ph7*;6~Q(t46Vvv9*7uz2fIACFh%d9LuXdv7pZG&sh0M%GPYq+~Z2VF%R7w`ckbRN?h5s3pCf*tut%lk;Q=n@O}xR;lhhwl40#m9mxcqWMSg`{F3DN3o@FH-Tcbf(5%&t8^HR{NZoy#Y1FLyySk$}*Rl&_Zk-E7fADi>g2ig>XIL3pc`DK&%1gm1+ot1@%hu%_sDS6aZ=AguPkdX3s<KN@@r8j;t}2L#bv8BF6`!-~}FocF+MDL5+KO?IKIlA}A9tlw%ztMeZmCQDeI}G6JN4r!@r|pi#(}J}Bq#K_*#d#ctAYP<N9euV9Swk5GF`s~`b~&rBm!ks)!H6ys@hB)uERyO(zIUepqh-l$1|3nL$^X2<U7tyqevLVhWQ+ulQj3cjQ&+H;{qmkc*QVRlIu0ZXDaka@Ea0K+{&*$<u?2<47e)Pxm`rG;(6*0nYh>Z7bUy)IU{vpk${rhL1R*zwEy)bQnOUv!R#!KydwD@wMyVv%_u7LDJuq>n8nM{!#L<iQY@m@@TZJq762Bv<S_F<$<!L!}AK&MGWi8vp>Uy5sH@mQZZqF&FlCe}N(NSZ$%*1|xb=c$R3gdsV2@VV%i*$Qs=Amf68%T*~!?owOrvP%6~=r%d1o#^*3{65eK};3l*5_X|0*D(UteJvB%sW;2C-B~Ym^SAVcqf233UMuKHUJq9x83Tp_4_)#=i=)t#Oy*v7>*AGE}xm@Q)HZz4)5NwPNXA8VlQwqA0e>KM87PLKL3E0k9j%KKC8|Y!i3E&O6pl^vG#b(Noyw6N<=YzT|$Fn}T0P;OX7^)+BCj5%p+HLGkRczH^`k=$Rut7%4csisqqL|P^+MfnK$CrIoA+HK(9ikFb_$S>dM{>y8`U07n3AJ_2H$YpisE1WzM2qJllCTYoKO8)@7C32NeSgHPnjV7GH?2uIGbZwfgzq1%qF_wK|JjI)(1(2uQ&AFQP|>-O&UqI&<d;^8=0hzUiH`KZ9sb9!N6D@Z=J~!v`YV0u4T?n=;hAoe4mgIhzEcpR3o?zwP=!6jEbhEBAzpyea4DnBX$hrW&k0E4pP9c}4!&d{^en31VN?tK%dte#{TpnCP+2IKd>DZO$|)6W&IGvw#8BX=K3WQD_lt_L#GrssNfsEDo|+MfjX%44G7gQ_D_Fg<{4?@T?=FK3*;$H$1LXTako5pLg`r@daeRfb8$cL;v5t-6ShMwn1q@Xvg7BN-s4<GE0*$)Wh<I!Sf1I8v#u>2_Y)BcH2*zd5(%*cS`EImm=+TVjMWH-%m_nGkLmXx9A&yubT1$r_0ig_rZJE*5I9gPuTU{g*O1Q@gs+o-<uVmt^%TJqeNbc6?u+D7x;EMVYAe40BsN`F9Dm#CMMX_XD;qA;tj<`+h*;h!Xpz617LFLU%-l($b_NL%B+;yB2eP3gfQ&FIt_v^i-tE}8ePK%i!0B-R|UtW6Ra~bKWqCb9^^2aB4`L{C$yA9|2>pFPV5s`h9%mrv1XwnnI-e<w)Uusk+-rtye7DA#rEc|DpQOfwdipB&N4XeXwQa?h=OJI{X9($oT)CcI>jDOx>qF%6XB+^Yy)edW6I@N$Q+KANd8H)q#K5H9})S<+_CvD396Szz2>W_Z#Y<Sr8E=f14bgdA_1%n8-5ddV%nVYgPAI)VOs5KQgbyS>fG}-;9n;?9_hPF8kI;hBy!^y0Z2R!q12pyS<RzcgugLi_-SK_kiNRfw1VSYHJS!*)E74=nVba1nGL{+I#%(@I>*pc8<)i92N<&0CNO!$pA5C^gHK88L!iSs<3BJ5h1CPX*ZE`dO)S<<^&5yi|^o|8kZ9&_d*Bx#~PCs6T+qV*_#;(u7?E${V3kuVhyBWp=V;`xmO`lzu2|3aukw$l_X)5L^)JEM?7xoN~)ArP_xJwv%UF@-yE9$>UEtv7#$qxL_jHhw;WzxPvvZT<)aD>t5>xi(SvTVz>=5z~r((1u6>4-JN3zK342=HVM40TwLj>+DEP+N4#4JeQ_I2asw$OAWY+vq-xI$j~}V)!ZMLG6Kp%L>@q<uY+2nxX*S0u-cHUZQW^(e`IK&NXp<w5;#<!FgkawVnJnJunV+!4F%V`WtLCyzZs*N60A8_V09=}ISpk${qqY$z*v{r&LRbV%Rzx)OlsqjA|S>U+_cgSVbC~@7NeHS(1prCvL#5Pp8~y#m0|6dq_V!z2*URbHVG+~1SLW;PvY0TJ`<6L8C;YRU1LGLf-WrIw$vi)>KjdvlNRV30d8zP09CyZMT9~bQpm-wS`FRGG)da%Pi$C6OXAUm#N+XH+G?Z90POJngTBtJ{!kE1$qhT}!Zi7V65M5Q+KY0q&enmZTCUoK|Fg^uZdoyX;%3dsvy5KK_TP!~08m}q*pQ@SYea|I`gzjh8gj!nd(*}Y#iEqdewL=CP$<7&gA9yVa4l<G{{G@Df2oo41q@Kt3)&kRkx*bIEj)vOIfFGd$N&(t6~@<pp;VVgT~X`|Fi3Ku5J$kHO56yMRLRbIZG=b5tQB<VQyRW9s!dnDcsgoTh?sI&h7U_uvgj_#E~lu#1d>jTWrxj5n2~a+F{IkflLi2;*R)faE){wmToCL;J_}Tkim26dL7>l!j`j*c4X<uE&rs<OgNa5#)wo(Ko}Uq(JR}TMGi)4_$v7DAMm0`Lomg=6-d4?Oa;sNUUFvKRpBaGAs*(Ffd5d`0)yW3sU@8<fTYzF$w7TDpA**)1w#@EpXAd{dS|!e>fZ@s5V37+AI}5)~IUZhFH^C1mteMeRo`(WBM@ax<(*K!H<x>YW;rr&XpX4QzNP{`SNm3r!;Z^tdGe+tC|Fxg5fcpQE36kMO<PfRN)LlM}&L=^GBs_4c*|}%11?*izR>5DDei2SnUi0H;!EWc?%{2Tj5qOE+5~3fpu$_XhIq3GQqk~*haoB%qT17YhtY0jWUOR4j(AAqIVi%HlX_K;1X=H_a(Nugj`){`QLmLvVp(G^Sg!Ldv`?807tMJJhH8g_0D%V^O%H~c@kv6GCMbQmu;?Nsrji^ip7VK|$k<^QYgN4pJ;cUZ?rQZ$KfF2wV)<_tuv~;!Xgn(FCamDf$t3(paf`jemmq#4_kwfSb<H0HhsKeVh+pMsFB@ZJHr<)(hxktJnaDAb!u(A2o*uTLzs+o&$b~MJcFC!J=BX&AZ>Ppy*=iBXB%wOJNAAVT+KbZ$-<cat@eb2CF#CMuMMbQsZPY_B}#w3eFvkL20IY$NYeCJeFQ)!YYP1&`FJq@UVF#m_yeJSV<W93eHFN-1&a~V)r;9#jg51b?t8<bKUBx53Xr_hjhHWi6CA7nwLJKbfBB&5vV*g&ngmm}A)TCN@v1=6mWhMk?c%y0-oRxaJ1;csIgw3OE<6CAMpc6=OrzM3h8b3q3{HWm{eKsI+qqlIPL<oMB#5$rQhz-W64V1wjdau?%_H~MT!ZD$ff_1YK-H$N-JutrUaP{cI*91{`mB^=fjVuWMW%ML^2L&61Ll2T4A5^~w$$-7(27WztJ9RjMc8<G&F<=jv(Wv;L>xM_8C{au<1PF)x}>wm0e2pxr`x76}L2#96`1Z?NEB&}vzyLoy6npphNBtjygf>@$;r1kn3)2GgHvX=I+&U7U%*_=f7NxZ%dq9#6wbsQT>YPgQ}8ph>w;P8mPG6*fv!32w_a4NhY{;{fe9^L=q_cz>dBQ9BgNPwTG73RMa-#Vdtkg|0gcKShN`uL;c$%fmtoI|B@;v))0E>xrBQut8wG0;&sZV>jLLXsJCUrNW5DLEH&5X=um#R3XX9Rs*rbSAGTjQSIl1@)sNXbgEP$Ui|u@B&$Kx(4u3wGUd1dWn_U)Aod;zl6OpvKfnEB~u1iFg2J{xPIr(;uqp-7eTf)$bC@FTPC*hSay3ZY6<M>rcQg<dj<5<3RM>@(d$dUtWsb(s}lLUc8fh%E;vmrs2P$W5k;kCuPvTEv3Wu-AcMmv7Pu3MOp&jkM<AgWAxWUM5lbSV^NWfkTr&&|(abJBya+xGH;%`r_I_F}!abPprQpHEaf&}6jOve>CqRTi`27ljonT#~J1#M8Zk@~8>2v|gRTPNjTiI5{s+-+4`2bKVYqWxP1e`A6(my!@kCR<c`Pn@oZ@|SNrd_D*{|w|yz;#J0vaHd1w%LvW96wxZO71ty8k!#}OE!No`z4DA)zv}uA#)is9vAJbXK>;LI?;|^kTRd%$TmcBQw_^X#lo=nL~@nd^7D$GblJqA+tS#FVTrWWPw^VtPBHVAoEaboqiK3nQ`XTo*4{{vibBK@fuD!r<hcfBwf&@tB^;30ld71@7&zYhwi~{i!-erU<Aut6TMd}y84}ANN?>jdxg1iZnbH904Fe$1j<AMyg{|;eM8wk&_?3;_A}E4P<mMX+dXIy&x5<p7f`pmTVs}L%d>XPDbsNQOfpWZ*1f19d1F*}0uU5nyzir(%ZV9eZjvG^>RSTan%E8yU0_B9udR+k=iA;fS#~;E4xZ5Fb@$8#;_@k=-E{_wsAG6U|5pg1;4C-FT_s>Y?Z|xeeXzp0Y5HPZ2DX;k<Ad_t`Nvr#>evWPPO^z#+UtNj)BC!@HSQW3m!v2HDtinmi!rXvIo$viv&!MTT66~fScB_xo!KZ)FPdPh>EX_I>wY%C@V8Zf)ZoY1RzAD+cs<v}!spAq9f^75Jm@Evq7_Sm_{x?#=BO0jU-kG5j-nBoKc-To<$_DQd=PTu99EzlHXB|2!<w5c$WxFdUfkgiP>1daGQh_(*gdp4RiBcaIU=mXlm9WTKkBZ4<5bFM5iLodj`3bG*b!a+3S=&VxyrK}*gLUdz#CV(O4;@fu^tT*eoF0qf0SU*Rr6GGV(Mz%zM<kD1l!BjBzd6<mRhFM_6I|+sc5GZQjj>(4obeoy;-Do*@D;pY1GwM!D>h;Qh<sVT!cp4fa78Q+JrT?7UiyhIo8A;pnN1vg4c|;&vEacs5+V{?>xa!><V4RYW_`4aQ0prRfz$}5H0)h-0^oQAnzbvm!>cNZY+1;1=RuL7$JPDHvf`@8O`NcJVRxPpL2+o2Nvhc=Q9hv_4GSR#+D6^B6uv0CWB+2%G4^}u0~%L9CAu^0u#j5%j@4I^%{5WT*TB;LN#Z`Cl6{gI)YT5KqRaC4dM+jUoCL=TbLZA9rK8L%jJ5gF_@@SZbcf#Fu+JqXMw93T#Rcb|QJ=cxb88BWrHi=-XPbsdFpBg9T?j<I$^@E-EY{$clRmjb1irq(25f$YzU%_^Bb=qEn9mcZuQO>#C*n{i1M#K@uczSH%yx-gSA??|_<J&O5%`psR=+oTC}{W(H-ygme^#YeM^pmG_PH0sc%PLaPBYIGf4KU!<RKD))bZXqdN!ki#20@xltq{9kP|zzr=Q#){>KAQEw(Q4B=m&~CyI5?+5ptDHCK;edy<6;E}F|lAA|W1g;DRju7Sh;mheE`ER$&kpuQ{?hDIA5%C|T*u@`TplO$7|9K>jAM|($_N4tA5x`M<}b4H;Ev-bt6)Z!`Iyo#Wh%th*5W_=WcTRD;=V`TjYU6>Ep6iZ`DrN87V+K_%_Z=;emRc<7h31lX2jHVxEE97%lycQBOV_F0S$B7$3>m47eeMDYp?rL|$nGW97dF=!9Y2QD?Fh_#I1b=A`oohY3RWQZagJ<Yw^=pv*jXXcbi$9FnYnb9=&)hdGA!k;S;+_0NW8ct<HL3l7N|*`e-?8Xn8r++On7sf|NIOAs-VV5o3m$<=AJx6<k$-1<p$=gOhlYQjj7CtVxrGt1sLP2Ql#z#N7GT4b4HN65C7hDS;CcBNVJW%Da4ReCo)(&vGU>)1XLXilm~|iJ0c`F=LCP~iwDEjb!*WzZ?uh}LeXe8r9^)0|mTc3Nf#To*&ytxBOyOya_~QJ>q4EYbm8m4TlFPetLCAygMCH1`muvv7WDHG0UGf$v4ibRC!&cJ3NQcY{2D?PK@NcwusgJAR2Wn(<pbs!O-0)TXn_}nwZIoLbVd%>EvVwa?;4{*cn)66`JReew3aHsz`Jk^}&Ew7*OC~yTn%N;3kfUzJHcU|fn~&wv4I)LtR<`NH<1b3eCvqn_CIzlx?G4FHjMdeS(EEhokmkx%*XO5vBQHnCA2O_-P(;=lT$sqz;0wBPM_tNCC0`JIcmeo?gPuM1v^PiXOm6l^yas3^R<UBv8tEDT<m?fyjDWlU4};X`TV7C%|0uv&f+C^Oiqn=<5m{qch_lJf%hXDgTT!GOP$;yRh&XEBhvS&V%TF!73!-Bo716b}`M>JyX1E^3CCLhFxk8*PVX7i|6Cpt)xDU`3Op^^@j!X72LYMLkqys?+SZ&DsaU*g0wL@i?Nrf}%=|n0!2SrFzpQ3W(%hUXjilcXx(`YQ~@}$x6=%dUQWZCm@!fl9H>Bg;1`Rx9Jqc8YMFhejww!pG4$9cT=wM^k|>Nuplpc86szk`-hhTc8Nt5G|Kt7EK{fu`>vnevI;PqTtYKysRmS(>@q0jiX=NY;r1Esezq!G>>zLDOG`ij>u2PA$iBBmpsZ@u9g?gz{%Uh-LN)nw(ii`#s0cb+mF4n*9f_Q$5$UAQJDW_$$_ckWkb+9x8B%7_NBW*gdgNZ-rlQB-R%0OkWap6tvy*hqhnv8bp@|yxa?8e<tP^#hJwtM<uOrA`CKWLWvQps9|ik$&p7tMFkn*-*^hg8K5=l84%-4RC=5ro{FN`LaUe7mY21lfCI@oo#Yt3N%O5*x>PyAhg3n0@glul!%H^2m?S4;lhO1|dvsg_>LQ~4G!Qn6h|U!~zR4+K;=xunK~hv<7DwC`b_B6Ou}=r0_jjn{R@Jiw{mwS5QF|iBH`P@GI<YNs)sHIk&SL7NFSki$4<#J8B**FAmib4<xoq6B;Qttm$%lkpaTIVMTySZ7b*^6boAVu^5Z0@P#BNeAII*$tLNp3gJgqs|(iwnX8G>DAY5<UT+^Fh)M*@z;j2oh_2@S`(!Cf*IY{>l*Q*=v&M!beRz<64b(;N>sv~McH>z)R6Bh+m+(&1G~Fmu)I8w%}3&UbdssBx^AbxNmzX5qtGi`W@77F3IPPB)%e2@n({_f5qEos>uC!1xpo*oP@VNR+Fs=Kp<0k1dW$uB&T2nE=c;yTn6injP+fxD2x*L_+2CHAV&r%3a49LAcr8J|YckE2%>lzq^z?<M$`z{NGW?vqYHtyVa>3vMj7r5p$96<8}%!iT28h&SF{pC9gAj09#HX1ZpTj1RKay8HQQ30e>M+ZyYE#%U?FoUmvA72bE88tuBo44%GHWvN}nush{JGGhUOlyrTWd#=Xqb9x)l2dqATG0QVD~HQKM8z1>>~hC-+cap#rxU+@nDm0W2LaGR>cp#4r6@Bky3(<-<r(s6G=uRvOuwbab0tek!VoR$3e(Jy_V2D9fma&73x_W7Tkw)1D9_%yQ~#7*mSW)baEyvc%fbrj|C7W?jmUa2AHg7gn5Zv0~c>#-fb6!#cTuTt>h7P7GmtaJu3Hpxm4%pn042RXFh=7cI-js9R+L>gL@4-^Q~=2o;MT`t^_VmTjM#|-S41{2Kb1^6Wt&j7Bo<EqaBXQGWKTmWxHRe{=&s?qbcs>TpTO^bEtKz;4erL$`<-;*CzF5@mEJRyZbPgp<?llOXZ6W8EGOwGgV8#BiXV$@c_N*rZ)Y*NAXs%EeR&{cAqR)deH_qInO{?1J|GZi8|q{NU_BTCE{=CjgHIdLuuxzJ*=y_8A2KKecntq}NMC~<|?Y)ED6M5y8PRL+LG3}IJAcCtur8Wm%z<`fZ0a&pp$z(9h_LuGiA-{4#Rih%<bK5TtjM-c=u_bLA-a`aFh&}opYNA76Nk%rvw+6V&50d%{|i_@Nknt`AC%(-pU-!>t_9)+SDp(<3DZFHxw1|0;Cq$ryjbzA6~8+C@KDA>Z#O5>1FMgj45vahO#kJr;nV|F^<agV9i5~Y49G*m^QiT#5|)tquUgQt|)46DuK&3^I95iLid;h&NdkQc)iK5k+@7)0<?J+L@(FM}syehNTeRj@DImjTo75<SLGOGs~ozK{=olhRi4|A|M9x?f-Za)OOBp6c&6ecgA&AV!W*u@H0cs%o|=((n4&PXxf0{giFTWQa8_%C<yaSi?sxV2ik*4bt`><csBW(7=yD_{>~^rx)5sDa_uayEp<0uq$mSk<0Lm$L0#{RZc`O2$+WUmsw0VR}We7{jdk%#TmX`5z)4I3CEm*b*Z|9ti@a0?y;g~m?mopzE_JFo3c~!hdz<rdx{MXW`W|7x^$nB#);KDB`+bPf&Su8|My|>iT5X7-0B;Yt)>5mB{DV#6O;66fF*G3&%ot+!S)o^ndw7QaxPxQZrDsZ^cVVw-N1WV1Cf0@N4W9y`KW67-lei~jLuSm2^VAd{HliHT+WqXF{^2e;U}!hH9ciir0hYwqeXL!{XLUwZ@T5B+mGh)p1oR0@i@*<J%CNtFgR1LbBwlOe=2$tFF^zT@fQ~DRvU(*sA}PaY*nk(u<YlxsySV58zTo2_ST7YXg|3Pl|t&`Hbss|SAu$c?L_%o!_ngGyB5_cib~#@zs9+%s(}%{PdnrF_0eHALN2l%5sx;l&#Ph?Y*)M4=_noTNv#~F-jLAL(cEIZJRPU!Fl5zk(y2!said?4FNZeWW5`xDp+m~nI8^Yx=Yk<**(pdRO<OWSX~@8c%AXt)y}L36vPaVQLv{V<aem750VKgF>fbg%hYfeRrZ9Ua%vS*EDB>LbhM604vmvrD&4hb*^LG};dEXEYPQ${(V_nuJ-+wk*RFU#HMu7NzBQZ*pkJxdVneq6w>@uEaXmd_t;RD*c)*NgwVv&xsG;``d{HO`~pSN?|kxZblEvXZ+HIL{rp@OSbMDU6%xXVF+#si%5uUgY`b<^Sj3~;U7C#)UAr%GvuJ~8xhUZJ&STBI;w<;yh)q}9tPGf&WD(C7tU%GqqK3~=V5VxAG$8*}>AydfMT$X8hqyZfr{<uZou;W<-Ha((dOqJb+uzaUN_8u!u!?BtFzmuYxy1#8x{<(q~YMi`sp^)6O>tj2{Vji0YY<vz${n*MtyIdg%9Si3doJQT4XJ|F?;U7e02juQ>6(uyur3O}d=kDyN(5hbnsdrk+UO^IqqGI#czwjg>(iLe$rkvEhBe``3JG7SaX7MrfljAT^U75s5y^a2jjShj4(wkUubhj)+WicXc-GN0*2dZ&S>-6iLUr?F&CIU-=lP=#on>+)}gj4E)c?tr_q+K)9LfIzOoT0X*MoC~ERq6ICq&PP1m5VNJ2R8n>Mk574Bg{p8I8J%rl3gw}%ezwfS4V0E@A;%3CGbHdOUepn17d}!ObowN)hCDFu6=Q{grK03bF(JI!r(sM^11}Bi0QY+EO*-&cl>e*(fI|Rpqeb2Rzb2F?IxiXg`wYe6EFqnk5zfI1y$X8Zg*MTd0*6yPwUI&!jYiw(-Je5t>nxP$uvT8j$T3p>VXStz4h*=Bscv4Dyu|G=KJXx;S$pnXw7$pz8SBrg0t1|2gE!N#(Bgf$Q>9ah+pA|9GKmzZiY~_6V^$m-sk@)0?wFN#s~iL%TeqYnusD#aBTFD59261?)=UQ8T#9PK!yel_05+M+pDFa+waei=<92F`PZVkk)w;=q3iz+akV;?J#i)g!3jWK-1lj<Ix%iks`c+P(gZ%~1m!#XJ`KB#`IL^B4gHB{<JVp(VCCSrUDz09VpM$tOr_>KLC1yW5MJ<G>sam#j*B(}FTsl3-3lVWaO=Lca#db0L8_PINtYl*JM%|sliIikQZO|w54e|VhzDR)!!B<k(TEJ<%<GIZNR>Uw=<C=%l@W}~T_<<W&tOzAJ!W}v6!g8G{>LFxAwhGSpk75$hXWO61YVs2(5UH2N)4(MRN}M$p9{kt<iDHD%9a=z1rJ$J=h67I)Lzx57bzu*A#6}3qJ`vikHLwGc(l}_BjoW>S;v{%FekBDS`5d+T0Wp5AptJIF_|J}#)|LI@9X$Z92IG|Lzhu|v<$TsNa{%Te!tG4UDyV^YM}?kI_k{>%W85%^Iu|I-2|@vFG=)G3%kk>;^wfILM8&bkf|?|h|2}`mAQq}C#IgP_-%K_K9NM<=PS3VsINK_zu1w@uD^it=Bh0Xu-j^|>p#{A~xw4p1EnS8#kSm!duE|cIzRK}e%q3L^vksrZIaJ6S7x!J*h-ic&J90Z{I@+g{Dr?rS_iELPg@DzJg}78)W)e}u#Mf)G?YTokwnnk!uQSYe_Tk?SRaDs&Fzr83psAQtQ~SfFge5)AtvbS1`XBA9n)w7=kTEd}lPqkm08O(znK0q1n$w4*oSvoqnZ6Q!1J}bWz3BxZmd#ZnmW4z#3xY}i<M-@$(v5`1_?;99Kd>LdZjBxd1$AeU<n0umU9l#Cu{0?3Y<(ak2v}$NMHaW9jGGF71Fq})Yf9DXXWLCjC$2*nmp**C<`MJYF=%d=0hZG98jrXg;3s^*xVH{^ZqxN`Q!B#Xv(5Z{ML@YguZi@^+xPBJ*6E?F^`R8eVL79A(h;~Y(auF1q!f-=nDrznP7sDRc9M|H;DbX;OK#!EW}G%H0HY>YN-nhj;$#g_h79;O*oZNyNWa)w4fMgOJ=U?i=EZXGC9{L`W)Lq$Tjb^fzxni{;LaV|pSApPi-WONzZKZkqH7GR{t?v*uuuY;&9&WCDhV2hgfC5<@N%gT0q%OxXu5#V*js`pdzNnq2DV^7=);?R8R8%TRgdFjC?~ka(y{37wB(yAX~@XE!46)l91bD@oWtUGzHsv~dVOS`yxPOiGhSDl2q+z0O$7X3a_VUkaTKhWWHTuXZ=*J*8<etdRV(pstzXgMzX|MQ{g|oK#!ac+83fvLod|BwU>z$5oRzV<*@y=U+|#Mv>*SV55Y?<XPBCX|cR6D+`@J1?2#!beF#Vxc#U#8B#5my`9B{{s`8Ea4uEfKVvZ_2w4MN9|#S2sXE@1HJvWD^1)uuD5KQ<9ORkbX94_Q*c<oSvHSMb6lHXAp0#FZ7x8ax$3?c(9i0o-DqPkia4iX{W8)HM{RuCI=_6R#wj0YtJwT(;wIz!s;#`uk&IjR0IIG(B-pr{e~}30W)oi#XbO=WX@`QJ9__PW7NTEK7h?zsTk47H}c|X)g$m%Ns~d*Ud&G<9F|p6F1K#uTwfPgBZaPMKp(gm$9<AK3fyqDOa{W>!ffTduy%QDM8}A2zb?=!wS6P1WxBpk~QenJl73&=L33hkVj$3bur%?b}$RhPHzkZ3`8nwddaY5JE_x+Z}I%?n2^QMd`TdHgwdJK!1@F=m@0^#8zt31py}8}-E-3+5&37g4hB3z0?fpkjjdq*)C1eIz5Yf17QIM<u_A=O={?`05$mEh4taxu#5>mV$#}E(C2M4HeHHD85)I|Vq^G~gLRlfW-Cw3a`k8J?styQnzB;sIfK2w-6U`a)V<LDAfTXLj@h&I{dO##Gz5(cu;&2*aq<y&0+`ZqSQi`cHg!!5b_|{*-+`JvR`C1^A48fUEC0EBuVz%nJ$v|Sa^k4af6S1>cV&n}%<3Yr)YD)&^+$+I*HQm<y0tDY`z2Z*N8?5~A`#{3eI?J{kGzBCMU*R<Cm{{7|UPA^P%V<JCp>^GK{m`IPPqmQGdWH)JL-`L6X$y2gJ8z5|fKDC(F}bV!zlgUOwr8stiC&3BqsL#?;8|@gG>!j8W(xYas2+vyV5pw^HZyB{(^%ye6O?IC=rGWM_Jj(6a>Bd0Qq9t)S4ku$;_|UL0<Ppc6q0@iAfj<exr_}4P+ciha^?6Znp!|rKT^>MVD*ftm7C7rz=G^i0)465TkU$7QMOYl=0Wbgph&_AeLj75mk(d!CV+DhVvU^DI6Gi}?sHf1s4ZBpMZ61|0N;Q?+yGlY<z`TWqmvt;$+c<D(F4@U@@Mq#8Kn%_v`IwiS7uw^Gp?58vC|puIELX_%8XqGgv*Jqj%X>T(E<|~wc{bCXvK3Mg~kuF*8^icBcxy!dBPR@79)sZF9*y$N5tm3RQ}B$k7qsP3+J6ar8MR{`zH<AjryOQXv9U~08TU%4`0*>8B4MZBwqY=(nit*3uA8{IWL#Mfc-#fqCm|v7ZNOLttTJU9{HCULbbE}vtJr$)t7?_)JJrL^jq?)<fvB-=wC>_a;ea?H$|`Ptq^K{p>@!9v){>KTbeL)Ywf1(`HTp5cExs(k&r9W48^N=6a{7^WIhiGIy<InMm#%XA)?MjH=%h9WZV@T);#b&m`~SLQ8TpfCehMQiYfS?DZuK|h`V?_Tp1$*nHtw#VyJjIMW)is(ja6jU-pubb3{Hor;{QNvKT%^&gb%ei&JUU2a*wE(Lpnzg~kARj1%4}qB(UueO%MBG1Ou+8tc(mkSQDYWyc{;vS>9<SH(pot3-!`+?#r8S7_W}O)r>Dn0fDuJj8vDB_~;5a6JIjX%NaL<JSlD8z$PDeM7uGuhh6dgEHl)$qwOp>x^|HrsQn74P{^iMD~$V8VRph%)5k0WbW=pFrSntf9P{|1^xrhCqd}qGB+m5HA6S!3M4EKYBbT{7@Fep6$^SD?hv%mc0(2oj<n?g7Pj8}_`D?c_H-lw75-%o780I3nT@^&z7USBXfnl?pP)ol;0<#R@hB562>r0}x>2{~71pN*cdE{-Bz2vbYnw!_kQ$tfShc8f3#R?)2z!LIxEw}G{z5-2jUHdgUe6E>>Rqb=ov{ov)ibNaPUEj2fE3F{mz&5eA6Fb|IDkz)+S$o_31UDY4S3%0j%ex$y3!WeOuC*{4%uxycs@L7AP4w;9Lv5YE!&`V$2_ZK?4x98aS0VuZfR!?$kf~!$xOkXqgBnxakRJ{rnYxglY{f~5;K^1^t$=EZ`8hgu<f@YeIu-5+3aoT^V=&V5IN50qP=i&`*z9qTyd4E&Uo%u^Jl^C{&nBbgoK~l(#VT0^5*gs&t#XLQWUwYycU!z0!_|kDHIub>SY>fJhM{Vf}}Zl^_Q?vmDZ?n^);_4pu$~yMpVcYQ6O)2H@D56VyiDVOCS&HZ5R^qvzGhUuV-MY1}`YgYbHW;+|(oJg1M&2$~3rgm7s^MnPR!~%N%Uzr*mB(Jw#6ziRGk1@*Up-AOfJ~V}^l!5SwZW3Mt$e7vQqASxv5urE2+zDwrT8<bt-l^f1c44n8VGI{2u2-C2HS3c!3kamWjS=|zbp2#TRyg1_GqbycGbwR_;x7H8jv6r$Z-^;=zVH?#XCndNXl->&i{XWH3MuAnB$8IIgd!a$U(+xAi}NCob-fbx4eQJkGh@1Ybmqd2HwDV}Llgg^^yOZ9l6&xaBU#d1quk}(HI)$3I!f%D?MVM$5I{&|#dB+tYwU*JxoI6Vccgh|q24H4M|thUK1&V_4*cyrCf6K=eSXw3B1u}G8O)>La@(e6Azys}XZc?vQ>cnOu}KOrRU7Q&W;k@<x%vSBA9ArS_nEdNDOe;X9$A*gyD(oB^e!f!EV_&v8QCf(T3xeUfn$9j?iAq^82;~Y1ZtW~xH2mQIZZ@6Q?R0PyAvmQ4ReBd$!%iR>P5qe==c_vU0>QO^*ity-YZCeOxLV>geT22Rn-;W5YhwSNrviy@=XNBp1%@*$)QOqRhE_l$KUaBjXxzc5vOlDR@0vC-UWoDrTF1i8)DRy~$vdahu<|sS|F^sNOhlHd2;3dVA8sa1BTg$Mp&eD)K^fWf_tYJQ=YQdB#SdH&kCu{#*DVOv>@;j;EO5)|Gz{ith0ljgo_48o((%$wV^;qUwOavjDutAjCP>Ta~JBhLf9Ic3GnG2R<RRntMvz(h(vZjvB^nO}WIxH25YlrU<SD+?q=v(qobbcOVeMN$f6IGpoU(Hq?q>R`YiGr}omqaus?8YPVr$$z-?#jE!P3;~gMZJ%ocI<5(c<Z07XT=*%Y^~<B^~2w|jWq{zUPG#x>pn+-Su`L4&qk+bQTY$NnJCe9&@P)GJOKU+Dfh}^Hvpyk@xbN`eQ#bz;Z5C|&?kIuQ=uS6Xoa`%y4eZeJpqbE?$dY8iR&c(g_zl)m<vshDUx62fiQj1r7??#MP<LqRd|GRuN}G@W{g?05E2k?B6JOHO{;qJ5DQN1+1wXChQzv<i3V<fX&N9Lii~_J5v2`8O9=>`6r`VQV2jaSs&F9!*Et-|i8(}hO-jGja>}ux^8yeLi9O;-wrwjhBQ<Uu`mP{(e*?bUz2a-OrJW=fL|p!6oN2sJ7Hei=1LF#1xFmJH5<AYt>f{!&ZxmN1Ro23U2@{C9s@o7pdZ>`YMh7WBrvz;nhuEGr+rf=A&EdNBo^V?2aKMq6Fwxk@9pHZdWw0mDrnBgq!l-dp^6fqwV%tG&iz?lr#X~B*>&qX<3j7}8U)5<y96l=Z*<1eb5>%Hj6U(Xk^`|Q8>9AZDDOyaTUqq)Ixie`pZlzHK65KX1>2xbpK+;9J((LK8IVE;z;boV)dJYbQu5@IHM-wnns{yH-OoSzn_+&IMby}JPbb9CVQ+DXu$2~3N`uud1+y&KZg#s0y;iRdz?UZ0hj5@Nt7^$A=tu#lwSFW(HHcaVj3i_yUio6Y)s+~|x8VGdRQWd-uY@OR$Bu$d&qPbfq{h(u+6aOpfVcvC1e8_L<2u*wy-Qk`Y^F4ys8$NA)n$R+>uyfzySIjD@X(-lpMAE}s!XF!45JlQc9qu}C_vxqJ0+o!{ItH*k-84{Gk)pY62Y}<rSHdSE(93)_GojybHJl)r{3@o<Lli2K^Kceu;X?f}3RkKT2Oc4V+82W&%@uhgY~WBntX(`E_HJD@iN#$r;hc-a7B%t;02v8d-B84bVZK5u39-&!tJ>^oijx{`cQ^P;<)|yx$27J%*_N6{eZ2P4#cJk@%Tx7)4p~*>3d8E|!jh8n*2SM+x(y7Io&rU}D{m2HLBkX!4hjLrsQBXplwSl4croP~cBZ+@nGvSf)RGxoXsnNGVm{xf5%%=wNfEj>lFmQ{CVRdNcw(~F$n<6w2f%@vt&Oa|qX={=ppq}#^Y5OZufwEM7*pXVO8-b&N}W2Zc;l}cI~+%75V}2FgWt`%7(zj&l>bF~WLPVX<(IDnNAp0mtd!_$xceC;-oN7)<0s5<<O@DngMLeWwt4}6pIAs$o!m6MR=n^ykhtsjziWk?yOeWtBXtDR*WGBPC3Y{!R0XLDy4>3ldx^X-`Ij@jn?tK}7NF)?`Aqid|JNNc0VWJq?A<Mt=LHY*dy*>H-NYYs!FE4A@;Ku@9Lh)qXZJ2txIYnd1hJ>nv}@wh8H1kG8;Y|X;S)jDsLP()h4BdQ=_T)MB#$-T5l9Zvyz1E?1YYF`|C~FW72O4|BRu>Yga@zSC7oci4T?fK&=?vc51J@t*~XY4F5eIm{lDEGTil7>q_`-p2T_S23;MAl>QokIPw-^9?(h7iIJdZ%nE%3@8m4xmf~Ov8#zk*1l6z0&YT(25V=+DLyl$HRBvixuU#hw@UpLzoFm%~9aLI@OtFaVUnC-8L3oi#brO@~M&>u0Dm3xlC?a=`yU~$(=t0ag4&U(PaHbxoIk*2ZlW;}ym3}SLR!|G1fcwvOHvRamHlGl}TaRwwn2Ekom<OP=oGuUCGBMzQT2(0;~)E|NAr7D7geQ5$97ruC=Mp_>Nr!H&<#jgq$HQ{H29}c<Y$|wTvX;=stKniPDm=A@(g620emLe;otjr>z<b4G&{WxGMJs@<~6Y(5j7p=Q`I*mE==Qbx%R0&f(erTZtTNf7*F#Pv$CA3?c<ii9*n$p`)={iRy{9+$?V~U^@BF5@kt~R97{6miQp12wqwI{%=7R9wk`YVqwc(}3MxjJLtO2!BW;pzy@Q%k10MILiQul!NYoj%(8le&`Co>-TbqRe(2@+{_oY($gd%~Oc}#K`uT0CJ+UdiaaO`BMYlV(2a=V#d#Z)3;(JrCa(T(n+r=kyzm%{%fND%WUh6LUK|_?Y&RYO-L<Y!JRG(-95*TVqXU_9i5y81pKN!DfYuKJtDh3L^SwF@8sGp5)-TIu!0HjPrc|i`sgbt(EglGtn)eBMua_yY+Q%|BODP3QK!cBzfRO)$8GqvS1P)iC)xEju#!%JvOmt3nx(43AWSP~co$4r-%Ei?Dk&NX09>6s<|rPWcW*cXm6XfLhmp6UYoqXuCaOo>Do3R-8DQ9ylWG%<EK)F>qv=ulh|Ptw#O02J4;}wlHBP&AeD!bkNoWIvHyz1#hoBsbG%az+^Qs7BF``gi-U4ohXesv)W5QG=y!Iqw1BIqs&TWXIEkE4>C9UTX@8l}kn|b#;vab^Y7kio+qXOV2B#Hi0Q~C@6i<8SRjus`PPnW<+e=_HIA$hDupl0iBwwjxVEYc4<PAa%+L?6#cG$a<+jTP(`Sqtr;bX4B}YFOJV@PiASuHHh8$b;<4C8%qe7#|4h28*XTDmD2xg6ET%Awc>Y3y}8NxXpW#z&=<A(Os>r^6KsuZ4J#1bziCyxgDWESTUZ~*rnPq!>hm3wFgscY6%$?KNWWtB8+m|l5M6M^k<-_AKY0j<;|d!w7)}-6Y{~4RU9E;zDCxm8w{PaDG_$mzC1NxZbWZF7yQ=KcIr^piUP8IpuR_`-4ky!wZM|Cxq;kN1su?1?+DOlG+$M6y`x>~=diO&(j8G(vO?D;?Gg*&&-UwbRYT|MT*kJjjhq<r$DX?bZxqd6_4*hq`WmIjt!AJ=lG4f!h`4-LD~KgeXXiT>4DA_SM0@ndqJ#GXxg+JX4m}|EcfHKA?`G1<OmWYKyaQO~R{Dc-d;r&JRUnkT#bCoF^o4Q=EWv{;z{c`U1`=7p=gy$Ir7)(5{0zYE0p@W-VA$mQE7Y1x_%+vNFqhWFzj8C4@+-u3Fy1<CuKf=5Q&;8@WdajEcXv&SJ+<o9Lbb1WzYx!W=13Nmnq9|^Hx^_a%KR>KO@sUXT64jzRK*{3)#)RX8hO$OUcuNMdin~SibGIqbGr5W7zvo~vY|UxJ~ICAUGlwWvdS_$V=qm-mP2yf3@J}-R3B9BE$jt6bW7d=g17(<c5>8<oY4Qbn<q~}s@>NYXK^IhsD40J534)R^6whh8mGYeBMs|GoWFHI?6_i<3K8|&5n_68J`}>=#m^Z1{y@LZ9l^!d-s43ZZePm1J#BR;xmL0Dj#m=MQ!@beNbtRqZ|l3@{|7h!GT6@?w&xwWCv%Li{^n4}Rgy9h9m!cx+_S(jFQ;CkLFh_}N9Fu}e$bQM`kg}kM*e=rTm-&^<OO^p2?srJGo;&P1Dm?_-eivX|9GhGpO59&O{%!5m%D*!M?iyqf5^W==7Q!;^Qj$djF=EH46(9(en~`lMSin%hO@&EZFi(uj^!8d?+$ulcN)(|D8|`;`ycI*+FR$pD6wa3Ucv_S+ZpH@54!3IM0}P0!~aTy6;mySj+}T7@4C)l%(o!I&joYS|MS#+f>G))Gvc*-IJ%!MMP7x4K+hxkoChP{JOg12qCM-EsM6CzC@5hTDSfo05m+)m(J{>$c?cDm6VBe>;&1T3f~g6+jt{X@ad@7d&Hb6Ni?gQ{VT))lI|f8>05lqCCg{tkirxZ+gsp-h`DGZA8N3jnBimBhNl4O~%omGy+`gFDEkZ?tj%oedbF?qyHQPN~RpwFLF#^MQDjsz~brS^pD#HmMBL?mW$;<4hIHNlz=y(QtMW<tgRAp7|cQoY7(4euI77_%|CMM#M2nIdJ4Sjju#7WMf;)J*)&}ydT8Iz0ey8G0jDy^h*igUNnEty_(F{f=Qj~;&2WZO9yJhtHZ#<M4+#ulEr76zH<d(;FhsNo*50SB1I>`Z)b{=F2CoJFM7gFG*3gbQLkSvlipQDQU5fKua}0)>0WV5F%LnfcHp?exdgjWMVsss`KHm<jM%@z{7#<(7r~^0wQF%42dk4pmJ<l%P50J;+;YN=?td+Ju(`rQ=~Y%4rMZs{Z&GYz~BM&NbY+d5o4f1HU5#Trt^#(^W{d=N3LVuSo(WT@Bdgw~;30tiDu8-L<ZiG|r4LD%vwQI}X!eRajk~6@M!zUM(_ur(Zox=xuRvPSmKA!(io-0~4TXJ#FYFQRSSJ_g+;QKMoQDK%;eN*z*xcp2J7nznDCe3`xQ*VHG+x*Pah)W^IA8ZXwu(!8W-^1h|rY2cHQd!}z^hf?ONmCGS{4v$S=sHyj21I7JZj>micjCoLf6&e3Q5CEv3PM`BRPCUiv;2uP`ff#eaj7@b%x=B{<dg2EhtWB0lfD5}^)=lC)Y)wi`^!|WXxsOwIs$BpZ5E^rF;Nb9R_ARq5Dq^Aj;gwL-yV#S%IX@gv1tqOY#B9BPIsH=^xQ<8{VomyZgdU0RLsXI9dhA0bGLj@4R!tZC<#((>oM^W}>PiNY`KH|uQGPG67d#R7j-omx@mJ5}n?)2%`xk`)m=)x!IR=&3id*aIl2lO8XzYBv2eBYx>q#(U}x<j)Cjm8e88r}b-T1ONesr@H<Lz2VlpSyy@Pi^=cf;>UzLv$-l-@ac0CU%FJ&-iG=MyPe_j6q?p*&DP#(priB3(T`(t<GjWV9f~&Bk{13V!hA8`DuYsPSXt_s>>MPK2aEOu)}!gZ1NUDPY!ieE{PNn2a>73g|d{v2k9Y0OY(U@q)r%ek&rWfSq|4FN!R>^BjV@KT>GYwOu+SI6D-pGeG)GhE$K#HdBpS(SD%e+&c|oIbfURMYCevL<rlnGhG$?-u?gahI`#k_t7AQVvZbvAd3D?<>!~uiCsLC}hEaK8VM>X&rk({zkI=wQA@bFRhS*-Zj6tgihLddL`OJBJrC-Q;burO=PMAg{PR8vNJ2`6F%>U-RGHwAhB15RGNQz2Y{)=Z*Ps)uvH%}`(6v%i8nYAcz<QMbEinAjNL;DfyMf2>oRZ~6j(?2i;0dk}p7*wyMU9Rb7wc`$n8=8usO`*#%S*DdG;PC!E)#Cwa1V|9g*>ZbcJ0G$B7BUm^yj2{90trD4dwoJQf%jRSz_YJIeQx>zUFRcUjSJ7QWB&ogy9aNp)Rt>zY&%@qUrG!o`L#D0Bg8@Xb9yBMtwjtPc*2O}Kk8u=FI2wEHmIzHLZGjQFsYGrhWG4<0+Z4+CtwN37=;J6_Mezl|78fIT9gn)D-2`7Ac|d#_j_WZk?{eAi|-{oIO0XI-^_DXj}%nE2NYXrO&`bEc5o_-l|pTCr5>C(4t}=i%tX@+t?X@|zG_^9S*im6Llz0u<0WW;X>Tu3|3dA8e6XRT{KyK`F>h30S#CJCHrj+M2RLJ0qs|RCcU`bjB(}2WThm$)5L~Re*0u_z!Pnf}GPy9v=4BR>(!(#LmbA5t#_Djd2sQ8yMi35coi=2FzUdF|@M+YvgNWxyT*f|`1q0zjdaj>^Lfww8HqOF;8^jA4J&=ZS-P>E&Df|~us>Oa&|AFWfmZ|k(A3kR;Zx0DC;tCNju4Pe!KLxakk6Ohw3v03kvbbE3m}@}=^j^pwm0i~|plC{`%PRJUrqu$A!1Bt&r@&{G_OpR>z^<@3WZH<AF9Zj|{*y9wOYiRC;R>}M)p!l83CN8m>))1q>(0*Tp<G;T-Qpd_t1qC1B`|THjHW<C(p5$zWkbkMV#sTycsLwSsg?z9Sxo5a;{pCZJ}K91;Y6g<*XC))By-dJH!fDgCs{Pl(T?L|SIhvkT;<j0xk}WRzM`R2T+ntXEfeqbX{~hSrdeQ~yg<@rwNzT<?p@G3*|yTs{ehNiS^WaQ&8dq0<FheT9=IHUm}zo*Ur9)D1@*V!jY>(l+jw*$My>XNC_C(mN^4%giV%h6r>KqQ`d>}Ui2EHTMZaRoPH#OC?>GT1d;p;v@T#wGAJ^m0mPq_|%xOi#2dJx8|C!qo&mf|q7aOE1F=I?f=%t`h$Uw{Fl08av^*SALo=GFx)cWaKxjkQB5O}8wpBcO#oBNl7;uxSpl36u=p=#-=CwPr-m7_K&5cNv%!Si*R^&iK&VAuwL3dFSX{Z;2Ph+0=Wq_-|pR|$p0d87rx<;zdiaWs*0&stS<9d1oUUD%9xK2TlVQE?1^;z-mlzbjS+oAn!b30{>x=oA;-6Vd19i|E^B4hvB{_z&7B>44^y5MUEJ9N!PbLvFj$(d*GV96^&rBhbB*6Np`lhkm{hEK{P7V`Pkw_0Eb%oxwY_VF4}=^WX=-UYh8>FL+>sWJnSJgF6@D_DI4D3Ze#Eo8YLAhfG|vQkdmh5sHy|6i01~Ky5rGL+`lIvNWE|xgkGx#n52+vmT!P9?i@K+AqzZfYd1m6@4WmF2*L(74N7fc8NCGp<6cOt#U7s`!QD+o2#eA8>X!M?ScwZm?-klfvHXc`Z4{=GMET!6GAlV)q?496O@V<{-tpB^5S(gv`$Uul74c(Hn-Bqtg|jooB=sAp8{^RRY5n-D(&|Wh64(bG%jsm@fJ%`AmRe_7S;YPVdUH`Sts1#m@CxiQ!TOnL&_RI;cTb~J9(j59gK^Ek^7yCg2Zg?NR@{8X^VvJ@wkLU1?nGKyAZ?=#+fo&*K6eHu%X^9p94}(SQbsECSphHiX>U0l&zxKINK2Mz2%EvRsjG|M*dKfu&I7xvu0FBlFl!h0TJTN-UZ?M!Cp(zFxJSz)GqR_sYd4j_MHQ6*+l%!fjP<JMZuPm*oPUUrn5BXuR}vr4A?{L6+lR-)=L&%^VYs!X(y|lvx)_9Nk$1h8_RtxTb+II+Q284-jaj#oz+%ApG7a;==W-&m$iUC6)!xur=2=P6Q+$;qa}_E)Bvs4Rblecn~u%lxIq7`wgO|luDnz0MTwT};Pz#apA))=PHy;3Q5mrKYXYj|p$kE>20OY>s!7`RP>CxX_MZy8S(03Qlm)b$5@#Y&msNAoFxaG9g~cWn=?^Y&F4}SsL5WRGQ$27KTva(P@g^+~^IbWfG)G2UQj@bP9DOI)deSwlZVYz?G}b1C^zB$`xMa_#mw#n>nG<AMm}$ZV*c6g_@_Y|9^O_~4KES;a7GApV(=2WQ@pBm<#nNZ;Ca~KIfNyWsL|O(YS|O?Wpg(@M1d+XP)?E5+03PpR0^@d5-z=|%p)-GTIPF9feytiy<zR_hHk)R>G-ClEZ!pP<!Qh<lm`M3Wo@On{3Q}o765t2}g3gx`Qmv#pb79S>@Bt>vj*Nq__*s<r1B*lofEA>L&qAn;ItZI-wlk(%Mv<^|7XN8=q-y8YJMGzN(l(pEO5BfL>@h>>BU{p3rBdu2*x%Mi14yFc%SAw>ac*3`A!Mu$XsK&|G@T%Rc~#ivfMOWg{nPz5aQAff1>-Xm{Py?`g}#0SfE5!KwA|NnL$Z!G6t)6XXD}>8=+0=<JSoE?7^}YVvqYZQ+4!!IcL%i~E0_%qLA6NYmYq%%_(&+l!2UZQKYt|>93~Gppq&8JjPKT*$h1+=Z0+QsT>~T+4R}0sZ>^Dh-KdJ)Pfek9Ybj=*7R8xqg1QUre9v&uKB6zV6T_0}>2C4pKtifmCw`xUsGOnWq@3Wh%@3@NykP>hXH0_~r|GkD2caM|4WKsNh4>nxMUWHh@W(>oL3oT!Co8BESgS89MVct#0lIKFg-8JvJkoT6I1p4!--$Zfk_`L5H>U#>j9JP9RqCZY%%(^V^kN9{Tv=<5j1_%X?YoV>PbB9BC36aW#Uon=ZR)qC6pnB%OoW!Zl}j<E^}^hQY!|uKbLUpHZ3f#tz=E|R14(#-%&_JQQxcPZ%20t!abD_;ZaDx%1QGglhC&@;=UQ2BRB`U?MUlXDLYY&RNw>s-rXOl?DLFcmHDYr<{N!rwCdx78M#9W>Zs44s@-nZZF!&Lq(z@0`yZ}6W?(iO2`J>>7tgGZwYR3ReZyTXwVlYqK<G9j;Bc|~WBC@4m_6@V#E0%&g9d#AWeLQtX=%}+KtU$8|`h>Ur3<BAj-0{^wzp0v#r$4p8@{y0DZ|MU<s6oT$$G-j6LUUqdK4`7C%vsF8(RYTv;5NjG`(voOen0?xV<CS71*5<`FJR9r!P+;Q+RUqnvaV$_L>}6D0hn|~M-bs{M84WSaFjZ10(PJ#K}EAqmb*rA<HoUbbt{X{lHXtmJ50A_w;eDcXJ!j+@Tv`QW&z}3p+g*ZoNjNyB|j?*^Rb`aN9vwcpvUH1Eh^_;G6H?`be1fManDP%a9OOHBrcChn_3!RHcg|T;cmA;M*PJF^y66NPd_i3+$ncRqPCWT+8vWE7efvTE~y@ianzkB0@Ih#ji+auB8=>z<>X4&{QzDoiFrI{;hJH`f69w<-Eivn9o!^>ZW+M2=h@n6ZWaEY&h1wUv}NQu!?=9zl&f?^W(H<2tl1L1EMs=@&SUb5+?{$OE?W6o?S9vPZ3+<CE(~5$pz)Q0^W-5Dm=?6u!X5-<(c391Ml>=`Iqcj5&J&^NYCFV1OMnVee|~wKO%F`6upFR`C`v(h!Up|V&}L06%GRdfQ;G{vnqr3rh`K4UGX-wN3teu#nvMLDl3_TbyYMT^m+^bN!=#J6sQB(jAqt}@y03*q<f-8%w4BKpn3krAde=L)>Ui%Okb$t4;LQ6&Tb?P7sHs-&Bm?61v{^FA(jX|tc{dVG2h-{tI$+o+E4`OJO2MFWe}Yd&+U@Y9ROtx~jD=Jx`sOFQHp2SZ4WV>#%jy7bSlU`l`{mV8$LQa`6hU>O9hR1^Rl75Ab)Wt1kE71gxuIW_`S=|yF2Xw-L6TFZ0H@ysQl4dkA?}H^JjLmM6YKDlRW|!dvY^DgJcRnWNx?<lYT{DVxw3=`r~6h#8iMJnlSa)9_e(`nbSC#rhZo6Yt)m*fAmF3}$@obkksrk#fAhA?Lj|f~K$?f*D)&l_k$6XdzHAOVE)X-Ut0B!a#=@P_$Wi&1;+vt0>|<++(u6_wNW}%J*6THi$%pVcQh|6!{g%b$(^B8{(_z8eyA_By9Os`%`CZd4bDJGOHlcA+S|C>;3nXBfD0O1wd4wBH3xuVvV6UHPFMlLR588R&fxfHz&<edS7NP*;<O;<KlJ5PfwmbM~0X~vDK{T8t7F5zEL|c+NGT$XQBEe3o{Sh=#hmdQS)aMBJR}^w79&CxSFQFBj4!vHuiu!bU6{qBXiEBpy2$mj~&9=_TBhS2ufL!=MQncV3;fBCstltxigbT-ls`k-D{Gg<O{}n+)9aj0}XF`J8A^Q+F1=v~e3-c``QNTPcH23W?SB{%heht+{*krUD*QnBkJC(tOewk^5aCXLmHA}Q@F|gTbJUchb#;SFa{@voBO0H!o*5nJXCU<J4>@m(H=))d=VO^2OwpC<1wMm{@?vTrI-B5q`-o%U6LtM2ySzhWHdiNkhCW<)^XVmby5;oaU*zq<go!wP>zw|EWPn@1drze_&#rzaJ2CYHxinFZmN+8kpkDj+DJacuJO7o<5X$K>_XoeF@nV}r%B>!PUxb#rkCRJZX2q~D;994dvZj;X7fQ$QXhlrhs%VuoEHD+L^7q?`*6M`B(f+wH(#)pXr>&$R|avY##JrALP=??8!iB&M)C|$cnP&<i{DEd%JfQgduLY4<Eg+fhIT3P5J5YWKg!WWn&yq*e0hjxZOT+t9HlrFFf_FKb<r_rqDs!}-s<cwx{@RIBVABDjqA?2ukXb$aECOFZ!Ls>D!HD=M0+N#SP#3?h?N5*&L6VH-b<5(Jcsz@J%=mJN#iq<H@bs$^l^|i3`lG+Tz_iR>_=oUIo(KOsdMsYofQ9QJw6LIakB*^f0N#h{&=O#+4z!?6-(08nQ-Zy~~ZvYJNc8wL=101!X?gY9`AXBEI8u|(MjM1nXv6X3N<|x_5)gOu{ibmn;_gMAB9J{{2(OD5|?I~7pYtc<VC+q3tuBjjU;R>Am-O;5D2S(`B1%Z8vO6F^B`w}<my6)igLsZySuGA@+#$BN_w?26pt6GIs_d)PDDEvR`1;z3|)KyA`t^Ch)M_Kr_9Q#Hx7|U(V0d#5-WVIe<h(}{;%_{HsO;2E>!H|sx3fdM2<OdXZf6sHN_l)fS8q7p?XZ`=ksd-VL*-xtdKjb_ovfk1dEwRy4z9cZ5PWg)xI^Smk<iT5G>`;iLoqa+k&>giHDFED?H|j{3?lagnEGeU^ww$As51N&bw)affji{H5cMTgV3D4UtDMi;0c8mC-IMM$(mi#i$iSrZV<JZNcf>}nNuAG_Al@qA@08t}S&Eie&(<fU$QUpXt0DlSW&WK-$*bJ}R6tt#pqh#tDgnK$S00uU-WVg^JRlb1)@U>;^#CSuCLorq$iqn(R#|oXH$&f*rL1qp}tnO)eUSS9`DbkP?@FhZ`d@2R;?H*}<bnMlD*`2WOj2+*~O5)$z`HCb?;{`lQq9y3W^yV(ZJ_q3sY$*h-7||cx*=@NWnk+E*Al+I?EO9_6B@wK8o#DvG2Zx5kJ#LtCtjy<f#G=u1<w^<WB;Bscr22R%!`v3}I&4wo8Q`rhD@KQhFjx@JrOHVUSoJVBHB8w%aaXW}S|PUDu!+>!PARXxm{yyO2A~Wm!a0qnkyOa%#Zv=r;(5Y9ULu}%OxBYX;o(#2^tzz+T;E9$6X`8~o<wIzPB_RAs?Trn2cNw%*H4&PaTt)?&+cH8Fr8yQ_F9oLpLR8rUW#`dPd0>qoSPU)6P@Cho+mBz_y^|^%t}RVPtyMQ8yNLU=y5$x4&{9Bm63eywxzN_i2{xSD73lOITmQS%;T=Yf=c!;7TW`MwW1=^MKzjG>hXSI?*POTYtXYo*>4RZh?!ZRFv8|$|E(d0MNQ^4E!+!E^)!U}@VJnD5~j*D(o6Zy3QvlBC86$O5;AEkyjD;wTkfDw`2w|58RtR9X*?o?V|mNU<f<!AGtQ`7+`P8y0xJcD?Ag-^7)vOpEdgFWPpQS%i>HX>22cEuwUvXXhH=5keh)Vb9{;s^uuuu^sUH5}Y%dlij^38%>VX%LtU&BnVaKuY0+uSE+8Cy8|28)V@ObVX&R^Dx2)`_L!VxhD2Z)O}zCuf|%nJ<0JR$cHIafJ(6i>17JS8bxTaty=mKmeXx!z3y0>hcqT(+xZb4scFtPlj7jw;u&-T8o5YlQ45F@XeGeeo<Y^J(39lofKozf7ADiWNV4aVMk1j40&3LYpCvxwt%S4o7M3GHsSTy^PDc<3{=Y@Ut!-35RTskF99D3UO9f2oPEFyB_wBU539JXRs&dW_=`Td)NF!6R*_?od&eWS^s38Rgaw1L`szPnpw0PM!+wqa=+*tMrO0PzU2H>#V>$9Hk>#}F-g<Pdo&k5Jqzsw0aOR61s3%%Jz-!|IKEbddGUbM5=eR&FM)9qRZF@O8!;C@>dbytBji>Kfdaf9qF;d8as$bbM!&bRPMZ4NajRH-N&WylQUyAT+`Trabr+}xt@@XdD;Bw!MN<w;PWp*%+ZBg^d@`gS%B2+{an^gsTITij@o3}(d;blvvIPy6dI~{>i~hg8EPl;$;8909VK4fhwbNJDYO4vr285!?t;$o**tu2u=m0Zg%}V~#Qu-5ahFiSz7oL<uEl+gt2b5&(%KX1rh`hRLg8s&U7b8+A%ZGgn59%7tT)da-IAR+ulU+ra76oK&2i4jH-L$E8?d`=mZM@s5>N(^j8Uky#Ib_09ymY+}yp_<FHKF_gu4+&y@2zcxTw!AjTgYwD6$H|_eCgbCTIm3R#IEPo&pk1Evq#oH>N=v@J}iTAKgdES*Go;e&_gKHdJbqKnY3HeR~ajWR3j4leqI`hjjTnW|7cK6f2Q*wrO(8;7|@QQrepLQ<T=KF)|&Af1qfgkc>6))ehm9X{gpUUSe%Sf+gTMg@uIqY{N0kz2j-e!=-jP&yi`65$Y1ucLh^!1G^Bs+tsBnIu5pgVAPhf}i)S;xcUAR${4}jirppy)_-KT>pE?JGiV3HT9m3*!eGfPU;NSqUI9=cs((>Jj#o68U!P&rcP<IH!bN_~XdU<qPacz1~`WBY2tcsb{WDj}KlC%ovqnMywY4jdua|v4h{OmOW1=|_K6P)}Yt4QM>78!84e0|wGpRO`GvzwsgjzlQBW6m6h=lcN6bUOIdJ^ZY(ny225><ThpnH87VGx@BQx9XDO%lFp@!QdJptY;R}WS$BB??j!T`TL<cXdlNz(<3=j;A@a!%0ZC`oE(eK8HQ6kKEWD_Lun2GG#vZDYFf}(>s`BsGN-=x6d7=*2@Y;<3gglUUa?5!+ErNN)|4%m=yV3^>R!SRbb;1H&hfHHnxS6TLbEOf@Et7>&?d_Zfow8o3{{<YYpSW$MF)NR^J*t`%MmzT&SQ(xLtnP_HvOoUytpRjioq<jakf*;zQJ0)zEf8S4iwPAa!?wc(9EB@3L9i8>VLxQGE;owX>RY8PRG4IxLU5ZO&$yrV|^RQ*rnEOQUjNRlFKOaG*G8;lq_tpHQf{D@;bLpJ1qPhyKW~>lLwSVUPHr=1R5tz5;osZ#Xi!8V3~DIU<oO&!_|EHeDU!se^H9ZqB5!AH`vUEdLAd!<9lBnd)*=FKMS_mF#HPb2!ah*2y(c&OI=nypa=-Gn+lfB%N{rw5Hf(Z?SSAtVGDjis=)WK1ASbP+D~P+gwvDk6P$jAmZ$>Qh*e%ChwBN-CSy-Z-^!@ONlxmcL%Ci)pl3llqj=%7Nwx_VTj1GGQEM9Y*l9Tt*FH}IcvSb1w?oujD)#1Apk}bp#WZsd*?z>Ve@Y}FoBQLgBx&(_ZtO{T1y~_aV3$f6!$Q+y@|OyemvDA_$-}bI%I@A1xZ$paH`Jx))lP<KWaE)H#>A@Mj5`%)4@c{>nZUObc(pVk_$Rmm3WU%$-$X0nyg4Jbs@Fof=RAj4_`vX#*yF$=@}UV;>7KEZ4=i%ZB1nmK_882BFHzNC9)#{H(5+8Sa*Q}O`HK*oLQElE#=QPDfA1M})#<Q1-HbfQDmtx}Hc1nVuf$5Zc6k`bX@x84ouO6NbglFT5Lus;2ug%wPT%hs-38e+5PoomUP2pkAOlDY6ImiP5-Ql8G@(1*X5gsf-=M0G%189aOJKxIE4M%jMwS8R{oI?TjSrpw8>Qo2#JLa5Jn+~BTjGVrXVSe21+R&T(I+CXTvH>e0gzMLH({~Y<o2^PTC2h*yy=R!y)0k>U##knLgL0vksOeRT%cy0^e=|ueg%Vt&V*Z%Rp{yYF6=OrHxH;m6W0yA!IFv_gWnGSo%-TaINi<B%L*KZ@1(N(R@K_o!ml9mPt2Te`S?&x1|s?QMJ}szWnmpK_%cjm&)kMKtcsjRH*F!WJ%4TJYwG-3SSkuy%Y94#I1k%ZSY0(!z*Q5Jt(cYZ8+6jG5x*wZ3xyPiC)%%)Lt()KC^RHSAP^ZBy*fB`2ppj!aI3F4FQ2*878i9X;1QL^ow5%8fa9alveDvPaVc|lYGxkSS04aC%R&agm)+YNB7k)31O@7)eM!uZuh5wea7<s#0z}Ug*>({r`T{{q+2~kiuf2TNU{Ltnnd%pq0Dz58Vn6#i2T7(@xe;ABIpz~oA}qsLePUk`1rkWrWZ=<eaZiezb3jtqh^-X)+YYg;9AI$<a`#yz&Y9c*n3p8nG%6#E4hOv^1B)d$Mf3W2Vn}v$e(pv-WhM^-#5G{M|CR<jQbb2yqtefg(#q?I-h)Z%z7Sd($GaE`VGw2Wr*hxF<KHwunIm8(X@vg1{J3P23{aNTw|2M9(`iTRm##f`v(z+--C$%e^bmPf&wBa7YL(JEkrmkbq;y&GE`ga6f#~KFY8>|HaY4F8qHx|rnjBvV2C5X<oC#*;s&VfkS8X97s$AlGtehF<*=or^<wx)^+fyQM1CU_j<5}>-#Lk;g8t6uF!ej*Fj5T8eD}lH_)u$ZW<d4CX>pHx-fM^+}pQTE_f5`A2oLtLe9B~4?`{N|h24I=?Q=-nPR%)q{o_(?DMhL?ld)ZZC6Pr!d2Tac^YD<5T2cR3k6i-e0XymGC-9+!Vn)!8T(-dNJ14^U0uB%+5u8Dy&IRlk5)fP``B!;Q2L}`tg?*-pBcZR?6wyE-@9ZT#YY4+h#Wr!(klf->99&K8G+o#?2Mo28GKIXd@unwDJ`wn7Gn6wzK70IYr9!mRqB_5W>`N#_YP9-+z6H?;qmINY00AI4+!$6FZ`8Trce>avVXBv9wSf)1lqX>Ym50n@VOEpGCb7<M)C^x*_;lMN)tG}9HN7Rw7R9cE9UMOH+UPMmS;vRTUgEG*z@UG}>MH(ylS4BZQ2s{{e1(7VBoO(4Lhqodgm5j2c<9+$PUfEWJtoYUwH894H1&{EU9}tA8)eYjuXh$Y>UVqgG;cR$9=dCd4RfGn1nxcjo7$hf(a-wMDH-MdyHWDgVYQ5!cetIAY<#E?6mh?>XC|B?}FBmL%dB5XJB(x2}{~gbM2^b~}5sW;H2s`zc;!aZpw#)PD3zhnd9GO|}!6p6dD*$XTF62BWI*_P~X$4b{|NVZE3i3xp0T*jSsY0KHSKIDUWpq~tjYV($K}KE8EKkG)GE86qf~V&wn6^&$@o#SLsUD+eovm}`>f{@RWZr53hKrMFl(CaR+_6<&NeSsR(_0rx^EG5?)ZEI1sBxyS4nJG@@Zv;)oA#X17>#{!(MJM{c@B!ZAFiK=0Aq)?ylwi|e=R{|lbmXr+fY=(CTWNul|}#o!PbTIO}y-n1vV<7`J@?=e}g@(@s92x=&6*pTdWv2R{ck+igg7Bs~NfZMUIVJaZ#%xkOJkobgG24%Cn<q^L1)#qq*?&P?1I4oRbA}xp0UlBjJLP2;&7x*EIFFm#V^#Q0R}zd>Q;=PFE03k_x+Y+Q*^Sbs*5=;pw4#y8Fa{rpQk$>T!(*`$CzHNasPsfJ>?T_WAL#XYWI>mo8}Lp%v>Sv#<1kh(E89;xPsjE2l#woq1LkSPS?BG#rmQzBee%)w^5XfuzAu{}VTZio+a_-akl9!XS~dlqi~;vkd=%d{$l(#HM^ckh~ny@==?#qeBO|H1LD_th9{<COO;iTO>%(RuI;;Ti+MQIrRxzubdOe&y3c9!8+%rQ1njF)*AYS7F}-qTC-N1>f3oy?KTTyj0Z(|!1&PC=DZIa!8wWri^l5scO6QEHkvG#Di6u3UH7ZZzk_Htd7hcP9#hYZs|UtrBvsLyzoz{i9ld*jixs>TJ%>kOy%_*+48UTPL}n3MF5icnMK{AM&Ap}3u)PS`v^=^ioWSd*o>ciTCbmZ60lHOF*XI(y3SfUyZ|mCOc#a*iPK1nQnk-8n5IR4&L<~CQ`}{_|*OA9<2+KEewL3P@VJ?L_4xlVzo$|UwWk##Y(8_29*ol++=E6y=wqIfa+s*0}RQ&j!LA`)%;0Eh%ngxd_RbP8*PE#$Arefw#@t~o5S;T%O8buc|*PD`+#vF-<1a8d#D(u%S-}!>EI!e0|;GV$Md}Lz;{*yv7w5mjuY%?bQWw0w0l%?e&VXKRd)Aa#~5pXgAJ2r9#XZg<QCDv(H&0IW0>4<EQs;s}l8}NCh{rF?WebpDOA}HmP-w`NZ4t6)OvMo>Mc=)#JSt3M5FqIxddF<7xJgnejvOl79ap>PCV}{|hS<5$@@FjqUR)W$v27pg|9k62PC{W2rlGK9qwStJae({C(;=>q`enGR2{Z1RG#MGK$W-{a94-q8U&8n=`#Q|@DaVuCny*pd;rr3pB*QIt^kqeV<gW8(JY$~*n$lyt6l6M$EOlU=Ggmv>ns;R2om^Qa#?EX6}iP&ZDT1sBt5pb|(Q8a~9QVs8fFhjN2Rq5fIN_dSS9Nm~`rrA*?Nad!$eCX<C!w_U}zexrDC!iM@5jQ<>@PF-wmfS}V9%7;l`OSUH_ZVfPs!Pt#7U@%Se5<tOpC!z(GLjBX<p`n-XOfdtvheenF}+{0+v5=YSA~Yi-^*cMfF+6{vZsqzk-2qLJzkjK2!dmC=>Ul6dy(QaSU^wMG`{H+@`ZWQ{kes<VV=O-9#h>(jazTD+T!>C&xqpP6m!BT`02=kBjDI7+Nd1|C{PrWOh=W(-?R~Yk6zRzsz-Hn>TWjsh`e8f4c_^bFs45hvTWa(lfFF-_3+6a#@*Xyx*+)MfkzyqTSH3vI<-;hOQGNb&|KiOB0jAruNgsF&TK`yiNgHVOXwGhFH1cK%tuNPg7?&>W^frZCsuyR;Srwk5_xVpJDL(qm&;M9^`8kdX%tG_O`T4g1R7~rfU~?vm2Fm;gZs0HV%rmx39yM({mcC~)q}x{elCupfm1>u+S8ZQuv!$B&r&D{6=jD5i6KsN6_YJxHRnph&by!7kaoj|rZDI3DDjHG#7(&BX<<$lh%VAVEglNEje>4asPp|xsQ!~-iroT!Dz-(3DQ~uNU1^7?P$Lrcbx4$Yk}=Z&2$^@*8<=pf>J`@^ApIwt{I8XZNS`EX#j*uX7SM4#q^f<g6e<yQpZq5KvJp$SvnIzv?)R*LEEgIND?FQ8hp=^*?_o2MZv*g>9gvVQknLxnW=2M!FNnti9gTxQb%sd>`^%}Fx>;wYup%qN!W&XiIGFVI0df?z!AY3n<H`Jh3+>w$Pv-`9^i@#dz~+z!aNfhLLUBpGLKVh8f)q}Cxg<<<#TzQ5#pkCjeTuuFYXMw@06H48{2d3SV3>r7&$NI*yhgVy_Czx<@*q7Y0gcSzj7{soy?xM~*~(o-aPx@$a4^Zw==Bof1||wwDK~8y0nn?CqX;9bN~gRtrYd>sd+EE2y8|}<{)}Las40Sy4C+R;7=~Pg=<z)p_BR{$=ADbqFpY-0Pk3o08)jUktv^hII@z<(X{@>j_?qmw{X%L524R1VSsVUcAs9#-&xOQUr=tzCE9tEvsoo{kDRW^=Bf#^_c@*!K+jxpoRdg1&+wCyA{`ja;saJ#Vo!M-x8Kc`m=99oKsc38J^Ca<9Ybp<ZOEY>hLDU?nPm_GEYS7$A<ZjVa+*<)EC;1{CAX#BK1xhKEati!xaH9h*rA#TwR3?rvX8-_JKvxt33jzoNGbKU;q*_m=K2NK-j=h@2Y`$YJ8cGkj>xo_}mP@&sGpc7OWg?Oyaf3wi97q;@Mcs5kxR`%3DQMO2H~FJVJ*ad?n)%R$GPa!ZI3Y>(G}$v%w?rD9DZP9!U=@;*KkYLwzgDJFsIzkD6grUCOyau|r<0*!dzu>|L>3pv<;*5lh|;w--+u8qHZ-*%$r_M?<}u00QTnq_MAlbY+0<-w-;z{u&D6_EE(aPRV-21mJs3XTh-ZdfeWYqAKFN`mcio!*-m69q?j%=?#3Vd&1OHMUp0P>nOsAfrWLh#yc*djYtQLh(!>lP)R_z-}W;Dl>uUv;3Ks6<T^=LCL+7Ba1qgGy386r~`k7adC_$HTwfd`}gD3?zAEbk7f=#*ExiZ<<oQKM0fI^$`8l*sWaYSm>V51s_8;$e{xFqqBENW1W1h7Y20`8033&0*a`Cazahg+F$wG{k9xYDj3xa!_IxJ4nZR<$KTi)o!BdUffK|czLU_)N0hpgARrVA}Gswq6<<CmsGWkeCPBpAyQ4Wl|_npt!BfU%ygqm$!V{=Cb$P2Fl<hS6+Tkd1{P_VLcU|nj!N`K%j}F#DDknq(_B;%E#@I*=*T`sM|!_VsKyf||GgE7Pi9q|EPZhkQ?ba{5?xV5GNc-l&@6SXX-{OxE?kj`Vc}ZaL!>jQJmv`*n@?<tot?w!XI=f5AfeaGF0#zxw7)Xm1y|w++c57pRYDz-W@-~%r(&6CRS)fysSZi)n_{UWvj-i<_0EMBi5e}JWGU&+x4(zy(2%EFCPe?drKqRn;`?Mr7$XxgxR#l56rCD>i}S81b;}-EKaR8^K9M9#nXmFqUrOXMB%%xMUNk&ic#TP<jfvcmjrn$Kti5GUVoSV&T+ZC7>q0*WRZ3<uB5`Xnscmt8N!OZ57NRec6OpCqq>4r1QZ|DKopwv9V8{Ji6@{A_zNG~{np=sOG6P}dR3<K8ovQLOBzykHWE8}qQcY={S47@~jNMD6XmbW3&PeeyBg6^A(=yIdH^sKE6H!iA&2l}TNxZg)W_rWOkVa_wI_g`6=n7dK<FzPsD(5q+3$a8d3E_l?L9MFyby{$>GK}iA#wS0tyG5=P&0n&8)6h(LLXO15rE=jZ=<}V7!a!H4JPf}?RBi1;Gv%$9c!Y>m(gzzQV(A)+oUJ8fOhd6FAwG7Ja}qC1uKU3_7$8I;d$dvFp2J^+U6x1^(e70=i>I36Gcjr%{F;}e6yXF9RIMw7E5{AsgcWN=={4j?X@W9m%&2gnN0RxaixZsDr<;6Q_7QrJ{uB9wtU4*G5i!w9#5aVVIpwVo4{cEcT|rryHb%*`IP%$Au3z3VsU?rtVj5e@!adkBrF-0(5%Q(T6S0l-b!A$e&yZE6zEngdlF0MOq_pggK~<j2JsF{8$QqfDIv*;<rIKm2-G{_7ifL529>WY<vJ*RebfQZ0(0tmd;D|ky*IXXsXGW}J9yA)|eylScCls<7G_77bzq&;2x;}Hne8n;nQFY=Osj^3%DGr}*^4F=Re6l@K99f^yKjX%(2xr!_w%P2E;@nqVX+9??432X`gha1-H>@A85u$5VLRlA8p`ohNqTc1yZ<{tEE6-syJ)}{N67f!1eKZuKx}L}fwPwl?DI)Tsx$>E?pN%MZLrv{Nq*i1y$~QEuPL)TGg)Yy;j5z5_50B$=nF$gx!|lZ&66s~iLfZM#Wg{+9q>3S=>1MrDxXQG-^sAndPgcGqQzt_oiB=`ydLoBJ(aouKPW@WHc=zOQ$|IqQPf3_Ij&L)QJ?M||bge>4rZSg~L*z+ow%sE9WrP#O)%IfFIYK5l#kgRDW##%}{JLds-=rC-6~&v*BI2Ygs#Fn4q^K)b*fA-QyFOD?pN+^pZP#cO6`Gk8N1+!-6v!p*{btDXxkY5UyqF6l+BQ?1M>a{gQAk3}lBx2_GBDg$iC)jfBObnM$DS5)$dBVG4YZKmq0JQHQd^n7h@^CrD7^A?Zc@dIrz#7}NHYju1G;x)HszW^8WO&y2og4j3WOGh=Fws{mPuP7u~o>+0tNvL7t;b6P!VE*yf6TbbqNO!4r{;y2Zs_k@Sp?>APfM)3a}so0Tw_gSs37i$l!puV1e~sAfO$=0vQ%8DD(m&b~wwz%nNd11(0yiz}tlp&=d+d9K_+l02U+;wQv#)Fo6UBE{s3|0UN*q0~Qv%2#_$s2LligWx8Mo(}D{l5QVUOxDP$Q9vC=;5W)f>gb>08JM3V>!2$tc!Xbco517DUnNv)O5lEoG1prpqK!Xf0xB!9#S{n>$P#FvczrYrFKtf$O3<VkvQbGzf&?hdGP{IZV3Klp_U6#6o^C+n>S^A%0YxuJIlC?o%j)Kg_$f#a5&feT2DbFj)nr4;pJ43%w^&gvVb5--z8eg+rr@7;cp7B)4zh|1JJJDry&5D$XvqKtgDw)XQ(l_XxX-$Lr*bc;4Mfi^k>%maci+udCJj0;Vs=`knuK2j`rXDF;s)#3K6psWd&#QinsA&7kRi%npPGrVT%SXnTgv4BovnWeiGZO8j%$brnzdHHXQ*r$AQQaSwCfu&8Y2i9E*U)|DGW8NEGRZGhm6LoG!!=|qQnZ$%Mo-PKSgA|A3=^`jtuaqTs%=tl80e~#PpzjG<Ciuh!+CuuL@ScuI(yZryhb-u^C_u|<&hY^?-#Z(>LD|xeyWyY&Zv7t_13s!A`eMu?8-1zB+2$O)YBu<Q?0%(ub-sqaY`qWzo!w6ZJK#e61k@)M#qJrHjOUR<TcaKm_*}C#VlsG-l3UZMKdy{sK{i>VOObMo;<;!#M!yZx|PR7dZI;5CPz1A1&{KmBra|1$AJQ)gaHf`hRNY@VWJ0Gg^20_6afen9hwLYhsMB=5G;m~5YSLOW*Be)00RI3fU%(-Ac1=j_W3C))fdGA`4dFB<~+oxTlqp=!P}JslMqT$W?3!So}*(9@S%TqUJ3JW9&)ou;P%##n$hKF2Q|48hVQC>bEKTs{*cG=nUG^PTDLSULr9*5q0@TRb53m6p=ufeOkFF@yFQ~+Cn^&peIi8i(n;$6y&!<2NG}BkC`2dZN`PibZ*l8f-8IpMpf?v*aFbkOg5-|?$^b5doB?>IdhbD&5K?7x?3w;wG&BssW}Kq<`KshP{N!DT|J8DEr%<4}%%|!Kd@U;xdhBdQvf}?vP3h7Vk@q8BoP+{hO%H4$++x(l(-OQE)`w>j09$l824q68d-6-XhZrY3{JrZPIUQ=f=V@HV-__DoF9lU0$OR3M>NrxOf%3*AM{L{Rl@I*r4M>k37?o4&qK}q>KCZNHM?=1baAM)000dscMt&k=W{blop+dgFTD7JEEEQ~Q?mJQ>70X;(D<(^3f|l+r$ESRXlfr&FD-?1&*pkpv&d#%+`zY|G$8$K1)4V+9BjQc*?Utt;+uLseU}z=G;(~Yn4&bp|4;0YNqIFF2%bq@(H~oQm2?X1(^tTj7Uok4V`lAf~ZZZ%H&I};{f9o559F--f=1B+32&%!HE~oDh58F)hz6xCHb9U=ePiTma_4sI<|Cv>^Q4#lkTHqDu(5ayU7=V}s+pl-bn)y_fc}vif8i>RKfUKD#aUv=X1jt!51Ve-|^ZJGJ<s`nJe@w$bTe&Cx|1V2a(^LSS2s$h1T8b*rp+vZO5iF-7)!!=F!4yX%UuB`?qu{`=Nm@4vdsX;>(6Gyu*1YR0Pt^j2H3ziL?OLHBJsl$BJoYA8yg}%Nkk_wKNa8le#w7(T;Vt3dTS{rT;Q{SM*yq^{mY~N|p%=pQ;L})JgpzGeJY9`}Ix7h#|H|Ho_>4&BW4br@(YQX`gIR);k=O{9YxYy)MQ4?>9K+`h&KCXZA8JQJ5dPjVymys2B6s`c3A%wy^_<_>+#b4sE3kaILwK`EByfW!tkYl6Y7(inB;c5Nv(}h4uLNwA<DGCUmv#YcK};QycR7Q2P5Gg@A2j=BvSr2LKStxhDONnQy*$+jTPV%o28WJPgNdQ&aJiJ6=C8B23D_-fH#S8$M5-i&qInk4SI1&2eh0$DYVMq2TbsE+K)UyZB2<nIiMt~)K)h_l@_V<A)xP0Dku&mC=P}h0{tD;7u7-!Iu%gTE576xwwJvD3v3I*we4}pS!%3#Hi3`2JC+O`gF3e1_^Rke71GjfkGxJ<@SybcRl&KkO&D^Tk(g4I#(`WvL5l*6u-2koTn3x37tcvM5aJ!AWycK+=)Am1<tyq++N9*+oggIyvp=e~lrh(g!>=@CPc_jR)vczARFC!Alo(dpxF{3jvLlEDz1$Ecb<1GIuGeKc++}cROg2N=ZwR+rprH(x`S&9oZe>qeMO}%x+9ZOp~U1NRdzIiGGiLb{wh)*UNbTpXDZdqj?xK>NFAeaMDXWtO`gR{@~VY`VeqRPzqpb*;I{8<vPWpgNf+uX7Am802Z;bO2WFd6cM9lBKE=<k4(>_eCA!#%UZ>4y!4wKR%#eB6VpvP~Z)K`k$-upJV5iw+~`O!^7N-@)oCs7I>;A{y9aa$T+=qwhN%LW}%4rEpku`1{>r;D0v^K(@K=f@)%w%H^|4iS}#zTUdUw5SVF%aFrSIXDI%yR{t(m9KO7`RWcz_ToXJ1-Hbcd!i@A4Vq<PIF6d4M{SAQ-Hde6X?*abh!{fb%+lM?vEXP?Psr=}bl<BU=y&o$=uslvv1b7`d@%&NlogN4l0o^#3O_YXyD_!1U7awM^YK~Ot!0mWTYs+(Qv)$u`gP9g|8k9)K6|s&v;E2p#CB2C{q)9~NSLMj6CbgniQ)|XE&k~(y^g=$t<uxkmZZsl?Gn`qxwluhhk_ULaXWS+sk?qL#_3X~KUn(G?SKXf24!P87KMln9`EXUkZRLb6llM+R#`@^+#32EqC#~r10Mc~_l%TRC#Nk>J(H0iVTG90^Lc>4!XEWR~N1_$jnk6#@x;f*Rn`}EhP||WDFn?i1;qz?5T`i8yNDB8F<lQfWhT#1nQY$a#;cR4GK7o;uh?KvoOP}Y)vxvfA2Z}@=e=}Tikf~Hh6G>5Sm2iiUx)e#N8?t5`!M7YWI2)(lhH^P{f@^%<{PrpP9&VGiu;PNI&^w0cM{$Q|tldO`QLi5gfTH&=|2c}Hni-;yZMN{hR*s8G=6N{041x^LK^JnLI?mNKe5|No-aWLHg=K0W)+6*%ytfY~&ND-3&R1JMg4&o;7jEan+K6xqKLnGIv+=P-$chKsrB2WmFb_)FG{?>9P{pc(#tb10AZ@2D`hAhrt;dIng(Z#C%P|>B!`}<u5#bQcrc7H(^ZQWS*;u}yOHm=SD$L5)AsGRxtYK^j((w<Cm@)NK#VECA)oRKRMLkFBDUfjK@Fss~!jVzXLc2jBCd*#9@Q2{L#Yz}_ox64wME~^aDdG33Sey0!8kv$|zkkt@<ZdME7fEp_Q_cX?utX~ypb`Lf($JZO8Jw69FC&v!EU(wSxuQh3>GB9#lO|fc?J}Z(nf}C4X|jSrX2e0JJa+f9U386h%9w@jTa%3@c!Q!xGU>D%BPbxk9OfqjIStA)8<n_!V1C}>Ag|SugCGZHM1@Z-!}uSN8x^ALx&JyD`e9$bpDOdh>4rHcLckw1zSI%1&uE7l_thks9;vN`^kj8|zMKmX@cY3hbY&>PT>#B{mg<os*e+vTMu`<ARqG?ED&!-ko?ioVMrG$?iuB(H1yh4uXcwYxt~JDeJ^1ZPqN+V0y3~d{DZ*G8iFUM{@H8!#P7pb=thN<TrnJ6Y)nKwR-kA3%3vPEL$&YK)^;1PuCzgy{<a1^#NJAw`DL=(z#*`H%@6^RY_zal(osK=6Ru))+6;ykUOi&~|`LOjs3^izf2M=WQa-Xdu%~Q#+?_-7}{bc7Kt5Um#+6?8wP9Q%i3Ju2MRF#SbuP%jVenaE)V>PH4W|u<lm#T5~OKpi-T_*5MVN4{eH^k6SSH^ZzO+WYoo^({)nj$eD)w8Tk@n#PdurxEGxu+(#G=jY1b!@O2^J6?&y~15q;_VW;_FsxJ^l3zJlGmu_Y5=H>St!dYHA~4rSxSkY$(Ei)Se$G*nduNW`-)hA{0`F}RLkf-JzTT;zagDdLH2*f0eljaN0~%LF&@5n(H}7LnWqB#=$LR#DEO)5w|p3O0RZTl1^`NIoO<&pg0>cgwyZ)y)t;CvK+}bGC^s;|idooj253#RdG@VtG&c#}Y`hEN8KA?WI$n=n<5M+@!Wmd1q~lWuTJ%{}bswPxP=rsaeHvN!OtJf!(w#hq*|P({0Q8k5$01~3oSn`pek<j843R8sisJ-@WR5KcVC2$RIP7Opf%eS7W$lhGSvY4nCP=|+u90-rV<a1n3H@u}H_8OB)Nn#S-W<UwJ6{$2=_eT_ic4xta6x?d&sjEbt7Wl`evqM+886)mm+sXV1DH$F(9B0vJ_a}e(@&W@l!OE%@#*I3e2`u?1RB}jn0Wn-t1L#|m|NZ3Q^qcW96#`pnWRVCIq?d>GOrcJhZWBOdKD-cCR-$REIW^vw|$}HlMWH5s;fKP;yH#l?MCfOxKsrIPEVQ!BVQQ}by~Md0R2^OLCAHrz`Tc|z^XV2Q}Oy2zid3<>7xM20gMU`j7|#Jstk;Uq=1r}zn1dk#Ce%x5n~#Oo!?G1DX2^XWpP6dfMN3m|K3zQCm@?c86GDBuwkzG=|G(}JO!f^is0Vi{hxkGRG+qoxPF+0e_NM1*Ai5ETQG_5ayC4kHH=;8gXI(y_@JGj!}yvcuuMkXuVPh0YHnwPSOklPV`RNt2AdROEMlTCHE<RqYsRBCL0?>`O33D}kiPm%K8T=D__+jG(FsV4DA0@pEm!Ou>cJ$d?)uoLUc8rwfj7js1nN;QfP3|*@vT&J(qtwaBT|&k-1nHmGDnjI=^M<kRA4y@IQRw@RcL4NZD?{tHZ{d^Xq)eT;OP5`*7NdUw}e(VGIlm<Z#u3gY+a}W{yOMSeww#_q)xHhX({$vjo&y`;o?tI>!IXFumT?&yc#%PIgN#bT*bTt161~*QO%q5m1#3NMAT=cwWrOO2#p5;^`bc5TFr5@een7MwynB3Fv`4Sub>I2hg@Hmoni5LxiesaNK-kle7&iFf>tI7%2qqI2_4k1d6iy}sP8Rz{f`23UFXT3d5tx8&!xJ5KoGUCGNi3pG0;M1b_lYaPQB5or-q4ypg@r@sDk=IIUr!}`htnbl?dk0tiCcgYhF@ijx15I5g#P=Q?0rpEYQqj@Y=qXH19g@>lLd=b8YbT1JyEu8UD<xseY~|Bb|n3LaIOMF4a-E4)2V(F3J?1r{zflJUA1P;8Pb8%wq_~yL%rm?}4}3s|TkI-cW}CM?g-hk*daR)MAsR9UzM}QMF?AW_g>Tw_@P{R0Np-S(V35SE$)&x1Xvm<d;^615N{rsXeOm-ofxuS#;S@RIOz}tN`mJNSTbI_^QXT{yPXz@w$FwmuB{DT826xkL|hIQf}>yupo)obq{&URHjF`iKb>>&?c6Ca)YW*TJewrNSUFPsdcx4da5g~L%_)o_k5B46pZL!deClWrDiY(S;-ri&qY66Q0GJr^QP1FKgkoI$ga!`!~H<v9G0)HHM7j7r7EqX`w=kJ{49%0#T34PpR_g&>OKIhA&eDn&K4;I%;>0>A<RBBr^!6{*T#+a5Z4Y1z)?@J(uw|yHXi`?)%_Oi@;&^o9q@|1!FTKV%_Zuurrxh1%yH-$S@LWA=CE1_2)GP#AZMj<{m7|vRh(lWq|Es>4e-vHs|X4*RacFf$Ig*UG2&@h{EkZ^VFYjKr8PAWuF|fnftNy)NWMP8e-7+kTJLY|pBwAJAV~&@WK9Y6;rO~QFpbuIEge!iVdWOm%u(_4rsls6cMp`ldY+3JIox=FYV@{^@{vVL<(hK?3B*K)?@zQ@5IYM5aKF8Dn9Xuf%t=zCyq$8%vlZB*#{YDn)u-M-)WL2d9-Bsh`N<tEbt(@0)+|n*LMt%F9Q>#}=f@A=$Xs|F7`WODc%inNXxdx@wFjI35C;2{JLR%WD9y6dS7l2hP<!6i{}iYmdrf`K96`DIn1VvGX}c<)FPUqR^a960z<XROAphe6D2>6X{Wt;$2qx%2Ol=3R%2=O%WWs{zo5jd7{CU;+qc)&Up^Wxifw={z2wId2EcqXPfP~bU6;cfON=CrCI90nq+b<H1xJHoP2cv!#wL+u0gr28Wnnv6lV<NK6Kwl%*msSy48)O-QHdsTG2Nx*Ij#30EX0J-2JTA0V+ZT>r07>*uh?P&T%zj>MYPEaUF1ApD*oa)PTJ6!XAn-vqrnX?F{->kO(f~yCHPTX+j(J*$|25uT15MpZHJPBy%C@p#9o{cfJF`r4ax>j30a}Zo+7O1KpdcJFYIV6;=xAZk{jtxfVC!zNCHeYuxRIPifX%yrmN=9tMnHU}G$Z}}!~I}-V;lku*u|q*yEy(OhQyauGyO^J!GC#`@F9>A7d>;rB+Dg?-!$>0id=c7yYOO4&tgPdLNYklplK`G7n(+>YW+^H@z%f_^hDEmgV=g37pKi0;v0;4kG+3KTkaNG^rDxk6)4SjldR}1T!Z4#)fyLqJw2d|n!0IdilS~fsMLdGkm$o_to_M*Z5rktLwQB+Pu>{l2n!ekENdqcMyq{-0zqotJ!(`Tbl<_~IrW<U=~|q!q*$i1vXhHwi|gaOgX`T8TIl}}fZqdR$e#;G_8VB;BCl)Le0-((tTG`Dp?M1axG~oL$l4AKeX5wWuiy=50iWy}_@Q&g@)<weJDLO$U53{M5%}i0L6!(Xv%$)&&?&SA29di_&rKWdEil7x1RA#M`CtvSMBD4V1`-?00w5W{3FP!lAV;E0a73$l$BOIg|1n7$8|WD(is%a0k3;egtLa-^`8LT;ffV=k;o5^z9wE~R@DRakNo^gd*PA++E**-3dY6T42-Nl?A`|UfpieAJRAtRYG-Mrdf#p;2fpBQ0<|q<sXpwog*x0SMYvqmsnM#E4Xh-XSUt-!GGg!7paQI$Qf&?gN(_Q-ixjE34;<KQg%Il-cVj?SQrgE(Zgm4fVXXe)+eu%W!sVX~b?g;wgRa34I4YI3v*^kHy4ArifEZA6p=ePxyi`Bc;x?PcRTezifvFFuts_()!?jKi7B_;^!7S<*E{w01_Z?AFaEO-+1I$Q&N97o>FdjmN33g}oea=5$tsjdrD^uHwn_&y-)W_88(6Ty-;TG+dTX>J}(;Rtfmai~<T_Ck0)A42X4{2md1FYyFB6p~Ym`R&b81YJ1d5H=G}*<x2Ld$KRvg#oW5S(+WSVL%yH6|{U`8+!IW)1PiG9yt%GeUew0>>wnNw0(aV0Klxr9eMz=k(LBohW|E~rmD=B8qK%a!Y_$N4};#Sh!6^+hfef0LT2fW53VI0RuYn4x0lio>D@`K{Z&54CdOK5{#sWmg%zY_M93BqlWBzqCUhcsuW;TPIR1;kbAO4MTKzoza~S+&@ET3{5HiS<Cym!hgyk<x^Xf0;L+I_YXTW-lN~gHZ8q4$0_xxs9GBohXV8T>#j0SQ==TVM=JEnz6LMz`8;W2J#H=BsnB0gUkJ-5a%0fz-n3SDJzc0auJG)b(U$ULL)0a0Hu{jR|~d_1df_0U|3zslVK>@D^Nh(2tB{<H&Rk<8@ot(MqsQ&U%{6+(A`hRNw7Sa4|Wv(!9q*yO}G&Iyd1)fjO~Rq6xsi%`~j#asF$uQ<dWYz}hawGDgJuOeR5gMNpbrIV6ZL)WTssLv-Jx}PbeAd@AWkNzYWQ4L?AmjvzpX|Yf|iKlhvNke01dK?c?1%8yPWk1Ak$kREwXbHVXVQiynGBz=Rhn7?3i!Hf<D%*i{iA#H)D8@!<2Z(r8RM~MoHrmTZ3m%+_-lLpd^eBhp!CcV5HYcSh?!9s4txM&z`-MKIihEAN)PrKsqI=Ba9lO)zE#~MM{wY5><*&s2{1kGik=l!3d>Ew152@@r;AnJYnNnwEEzbrF6#}_YfW?GrD#AIpvuz#ABE3));Mnkh3g9On9EdsyY?aniL2c-V7gh03kArQgH<JZXROsKyt>=VJE@(vHT?X~&lm`=K&6<DS=kpH&8dZ<U@1bszC2{klCzv@@NlOko;N6YH|0#hSAfg{-2KU5Ze$fnX#lzYgEp1%3qP<}(56;eTG_)n9`9ed%`;3R@t`*gNx?P{30bSW$`hUlD&Sy04q0jI5TB&-50a{dhcLwYpu+r48W**F~{fjIQV1Vf1Iw)vfYFr<@c%GAY&G>@XU^l%5YZpz`V8`RZ9<(yi23u)m(>y3DZR(Cz5sxYV(t}RpmToi$Q9hI0Lf-?ifpF2*o=g2qroQ!7Y$N7K@gx;{bseBPoK^!nOU|_wGAJPf{v8_5zpa_!+)6tGHsa~Zo&Ia>wU<mi8!Pdo!C@CWe8YlR^5E5+i1N((to*?9pmew52TmNEn89JK{RZ33cP0Vsw4#WuPsdQUR#Lrkp@1hl$g=k>SP1`>nPe;u0H6d{CMCwilYxBF6HWe#y4Y1MIDb{ygDg_>x%0-g+ORznoZZ%`LC;0l>lSISit>$jL&ekPln2eJww&!VrzSQ7dWfr(LQ6GD_VeWiK(%Z@+X>vxpFWaU5;81U(hiK|<P`t_A`LF&7EsK;9j_g@Pva0<yka3~m;H!52KZ24_+(z2wwYzhbQ+nu!|cY~vdxYQrvlkR5MX&~#7O-mxedFcswJm)AQY;rC+6W<)J(PWDpZ*J(SvHE?eAvgdR=G)(WeP2w7(tM&JdT91Dny@4wr#`3Ja-F1xuqo_oUaLyKx%+Jz%X)4$Kd<@4{1b>upG_>@L8;=)9Rm_kl2o$$=a{p9<T@7pkeKbn{%CUd8x1<og%xWRM#Z$%$6X0Wb)I{UdF$8xP9I<pTr*Am@Rq^G<LR#D8m+Fa`m^^ENMXkNt4&fJ2s*g|8Am?kiB=fDc~C2*}fLC6SRHpsOL@Jtp2QgY+*TD*toYx!~H`k&a{~txWp{)HBdf7bsQ99Bcrf1VxLYvZUU(cR(383OEK{>^#~t0F)p<v*PEP%cTV{rGW@}U!;=1`-)a2lG)$=c}Np0IfG~UU&{`F%!-|<Q#2Ia3piGiznBo9`SA6M(muxKa9WvBH(g1=enmtt#Mc()#U{$GZoIrRsadikmkt2tK-bky{(7^aJ}he(U5{K2<HZ1#$9BU2roAxM4kvDS^6oMR!SdM#TPRF8l`9E67XUu8gHUm|HsI7Ovw&8QlV#@Yyp@#}a75btMzA&iT9_zHs&GXRH57^ck<v)<hb376SV2!RY2F7Ns6$kyD?m*@bTnuczBlOka>^2;V`d(eU;Xt$wdpeNl*v6*<jp1V$IOcSA|m7^`CkqtbqRm>=^6{e$${{tFtMY7gCE)wQ{lJ~?uFm+Abc}~E`+RPndW7fD3ig*N+ZbZg7F?c{1i~P_&=p)IfMi8bgzLEBrju}{C~u~E7|%*J?6EIBPf&?K|H<i1d00H%uRa2yA#^WR$#jbjm=RKQAO0$iS4^3!_5!pJ?{64p<Nhtr7q+JX!h~+{+s=0jWkj=DBcY;ax#D&<uz5Ud?o=^Q1;cWy=VZ^0Ab71Irk=431&w!jEO&X=Ou#G2^1F?Pi^8?IlhNEga=JuJgAN4MJxFcywM;r84b;PFh!R}wQ2m5_e?A#(W2o#QLnX%IUA7{c(myjsRBJ}hOWIyXse?ey~d=LEfl)b9^tFHP7e4<Th_G#>HJRySM3he^w+IK(b>PpO#>04;qiZ{_JU$)bfm%veEeWhGVj*UnFSbLoobeE+98pZbSzlOpuburN0qcx^A~+m`TgxsI;MkX?}R*zq1Balq#@gXJOL*EI}dm~BP*rJD-HeYKpXqVc>y@a1R(qX@Q1TYw-~O=5~tSbtjSc=$%H-XClKHGlT{pa$kqB#w#_+IVr~k<@E>K9SRSlM*s==Irq;O-SHCoeFf9`bN729j6h}LX0|zt8xlxS6X?~)8M|0@B1(&^)!ryhmr>yfi-xS6Kp)^~&<GA?HeOp<Rrc&q)`AAr5_dZE(UXlXFBcW{cK*A}c<2U|p;4JW&s8J-kq_0O1{CL6Ralol*HqpifYIon3nML5jZ3EUo0YMpBf~Z3|-u&>Uu=$2PZGktphJw2XmKk=b)>Kd(!b=<DQisqcbIj3y(@{uRtSLMStR^<AQwrvYpn4X_Z4)+CY)bkjabUt)YmfzNqDbiLdA~C&rv&5uR`~Hphw}n0%VB=7*=Y|?eO|J6E9xr*xDg&J+mN?Zj<Q=FwXoO>!R&~w!LB@lv!qgrm-)AM9(<%U`+YLaiZ}%a9f`;$o<0?s5&G@K!K+-BA>avGkRcIj2!7N3G=xGk*H8sbZmn;B_1^YWMdGF0ZgxL`SLN&?LVV3It~x_p62{tvIq2PyRWuGKk3ktRqx&;D-K4~y<cx7{lTwKuqVcGJ3^@YIB~g`TnODAHDv#zBw3$6os)KVA5%6sh5giHkUlYM!HGpPBeEnSHU7C@({Pf}XHP;<Eu`UoVO(i3Gp%#EiQRT6|bayuqyyoN$g<077{xM2yoia_6uEn<vE(Y)W#D^xWhKZS=nsRXNG-3qa@0yk6Z!nX!f48_Vg1>vGsDRO;(0+E+@1DU>yV~Z6U^}xwbloX=nlI{)Fx#M{FTzmnZgAU={TH9eCco9Iy@`%wBo>VE$!=*9Hi6YJWT65#o(uFDmvfs~AtkYdrp8nn<6Pe;wrA@+H<Egc02sHb%Ojq|%jZXt=O<x3c{P>oHWrWCmQ`W+8u}&1%tWdLq6-OHKP0rs$QS}mdaP?l&T8asbYjVNHfNN53yD@?1*&8GWMkgvpf&-;0h*Wm6|n0b?TS3dkjbN*XspW=09fvgIk*dbiFi%vBI9`2<Xo`RfAE*oylYji2$FojDeAzb!OmPX099L)>1HzNYHaP5rWg}}c|`YJG>~`y8={Keroz&XbhwcF^y|I$_mA18x`fi?Gox(c5a<YC0|*5?y3z2B@h`UqxH4bQp>{gb)lha&2b?5~^#CLlLh1q0^%gpc&ydx8TSAZI+~jT3QG-;q%r@5f)EkJ6go&0bL?`+Q$2}IKiFR-w)8Sies4i;1M7YI5q0YbwHdr{_<9qe0nf|$%#0Pa<RP&AJ*{>nR>)dtB<q`qj&Pe?vZ>Va9A$~XpZ<-}xAm*0P%UR^|t1!|37eMh!IV-K>D5E<T=3~?=Raty6PyzWl`oQG+C<~`bD$!Qc!9uU(A(8sp?ri`Ep_<#q`r+5hIaR`mRJTAC;OH$#5^QXZ7`nZxYND`cb2+j|_`zk5iI0?M=%Y?o83$Knj^<;6yeR3PWi8h?bJg!K6Q%)zBl+yliA8E=EmLug(&BCUatoUKYyj7psc3ZL0w~Gcl92sBpYJ>3<6m?g%GKD{uYRXaGh%aWX9itWOIb#V|IJ-$bL;7wxWOZWsZ8tzaz`u|MsWt>m|yf5xNZ~#&h$WiFMC7m)-=5#dc*F0ao6&G4vo`wmzX@TY?u680@}Pn?kryY*{=H2XA}U1Zy+`{?L%mP#g;=Xwkhp5`f12MbgDoRqgAmzK!%vL*pG+Ww<vtZ{RRpN8KdgglkTF}24vKiB-XOIItyPS=FtI8lA7AtD3*)hPxiz%fn<C<C=ay7$c!BlN`>D&+=qqK_&AI*mw0Kzmh=NzX(IxA%0oniP)pmwP_L|FK-xR^9r;$Dee3%g^j{)`&jcVc(2ChL74d%;FpA%7+hr31R$;}-*K9|Bt3@@I-$Rc;S?}E&7>Nn6jK)7kNRAgv45qjUkB)@@#7WQ3{-Moz_%4cP=k3(>3w#9fwW5R;rhbwJpT&F!@d*5)ErHY*q$Fko?KSet(%NK9l{YO<0!Ga?^o|k1_L^hybf8r03`dSQ7;88668RQx#B&0t<|3E9EL+o3;6;y{4&Scv4+B%vm)Hn45*;{tz@4}m*O&WnKS^U%w3&4Bci1H^3~VIv1-spPxkn-RH6%FP3&U{3DTI=r+#FGr+s)OK5f@HI(O5?9sufG6H&5KDOqi-vv^3pUQ=!3yrCO^3HS!-2-tW~mUk)8;W=HOwJ4jk_%ZDpT<tl`&*qN;YZiTQAHedj$?62PtMe?IFpD3kUU9yaiDSp|J?T-hd95c9(xcaV2p`10;jt@wrvHFfu{_e&nhDXN}m7*;7e{-bX1r3WYh$P!gcUdCK7TawHzs{@!{<~ce;;AT5D8;B96=_Y4iQPw5HK4F1W-{%wkUL?5DrNh>>O^=o8+Vnm>(V-l$hVLdc?tx80xH4aAuPZW)jYtuW=8$Ksr-9hSyLclrn*K{C3r%ULW&TQlGv23hinMbBnT!ER3P~Q4FWU*D>=T7Z<*ehkWFJVA!m(_a}A$4N{*EKKT3}8-7aglCX3^+INQ=SPW%bWfG7YHyN_}g|EQ%I7i=${_y3YZ^svkS=)UpA1#h4YY{TuKiuB!Qch~*D|Dnf+^EXT*+(d1$u03nRh2lGW9k&9_hVKtyzxOUeZ`L#Vi=XaA_tE`<0-5T!Rt@ZT^hx(e8<WTs@_P@vTRJ&u%M6y$pNEF;XLL`#2cvY2pPR;iW{AObI_TWVj~Ez<c3MFgNC05~!i9;10SS*+pGd7PimwG|3YoIi?FVClhXYtI)&4$q8R7|b|FCuQzH|6Ix;uE1LfH*zjPYlDa2A;Gy$TAaVz(a@O&MqV02`AqzS-~N{P_L*VvMr6Sb@FJo6g?(68k-u-B13{e{QyH*_ke(^q1{UJ$i&3JHqeh-spax;|@Q5StAHg6h%>xS`nA`SYKkS%nBv}#6y~W_#;CFx{1wCY?uWHP}Q)bO_Ng^+iW=HlQ4S6p7V8$Jd7%^H_zhjf##h4pv_c`=<ZREPsV?bOf_H2DBpiOXB^#usoj11#4%3ydmu`8JY95GTg1h-2mliijeY&@&tU8*q0bk)+C2AQ@aV7(3_H?v=5yCt<9kSk9b4(}zE$^!u^bS{*@~L#2Wn}pQ~?MxN08UwUe?qqBGV<qB{t|{R(#2VSr^b-*AET47F}Zv2}}YXdq5X>{g$;bNJpki6*(Rlil%8E0SmkG<53}SJoWlSoF6Z2jX4P)f=`W*b^P`?6SNT9s9HI_p=IEI8m=4;`|ZNqYNCR3YOoI;&jbSq7*qosc&HZuSU|@+xhnx4AdxJF3(acFa#$9Gx{-aN)ScQi@iZuuiwoY}g_WgQnuJ#})eM~qe6bmZ?SUvT0YSk52%Z>0-N5c3!N7nAaez+Uju?9>W~yu+iv8;|-r6ZSq7DHnKukO}<LKt~!@A?gGIz(K@<d&Ke&-Fo_8_oNgwV-$>fS3jL+J9oKa|H}g5odxCG=R1jH?=xMOOfCT^UxrzF9Q;W^lD4s8vC8oHk8F*!rM+KIc+@PA=yCeZKc1giI&T2Wd0>=h@Ol=lnSsWqkLh`<(FULpuFwJ1RZ?d<vz5(Z!biZ^9Yli|wqoghKew@wxBcC*R9AU%!KK^W33xngAlPK)Q3skMQ43N8jJ$ox^U>{X3j;W%cX@%6}dETedTN?x=rD`3}JXg+Kq>-R!5*VWi&9(e5c_bQmX%6u$YMN9gy?yT5}`HX5UJG;)XIPdewQdkGXC4+vk*?w$>4oCP9CIO5;zOd7?v_fJY+7^}6a%A&Cj5eu@~#aeGZwF?9`30>-iBEEk<-3#2&L*;NNDktOd_8v<A?g%^8YEV{TDg&Zq(iD#f4~&&VQR^~x*0fSnU+F_+L)q}=y4a>aYJb+Sgu+#1)yu-xKaNcUX;xDg!tgOtFBlcxN@Ke=rPZRr=2B7NxGbH@+p?cY60&F;F4{czAm1X}NovPjM55THVIoQ)oQ7c-4X?dpQnb%83W8K3Dxwvhk+{FgxiJ|PJT<y@x}vB$O%t{K&;d=78hO<klJ{IYovM1Q?VjxuS>3SB^k67VsZkU;E)}y_Z?>p7x;R56qE`5cc=;Lc@<J>-kxY1g^nP8wiP~xtYZB3@)Iu_r2*2u8Yg=4BNLUFHm^Yd)fl*W}V$=l0K8#(HNwgKBf&qgC3(`)Wqp0^>0|LMVgw@tJKrr_dMM!|bLNiC;1Rd^pc;B$AV#6q^XY-7nr>d^WS~8gleATi$xg?Ue*fp^x5WARJ&KYOm4=zO;N(DtRRjEv-F_BE93|p&7grdT6RWSA+b;ZxBie*|cZKkL03-Htq^CKvlFe)-&U~mOP!e9zd9Fj(<bymoyUDQp<U`mH~BP|BQ;7rY6^d_p;wbb;g%HW#{vw=fZIg*fI8c70x2lkE;2?+^{qw0z$TqVpNy-Urqp%@cY*Tq$ail_}QB~dK0$w(QdfjicU;wqD2$YQXSVE}4%hlWXpB|W9BG!q?<9M4IbPBVAfL)77liAHDQ3Sfe}y?TJwhyf83Rs#zLK%f;zx@V2)QqkyeLn)yeG)Tz0B<hZ2!clG5oOfXSUZk4R2o)O@Ve{Cs-7_OU!N+2;P}M!=;L3!C!eMi^!6niLiF3QiF=j12&pmr(G<Y(Zysr_q-Li5ror#5?x{n*3t7dQpd&FX~NGJ~WNI)#I6NFus#)b1Jl!yf-YudT0c^byyI$RfrF|Mk`A*%n9g#&bPfUGM2gM+!}M`C0zCRvxd+<>6>=-*Q*3kgkH8y6Rii+ZsWvJbKtioGVZyWiwlmcfZXne3!ii8|(aq$c4sq*&%{$<}dO_?+};WFO|tL7@a;(fjL1#-2xbHio`>Dx1wRJId6f_%twP(La!<$I(rB+x<mjFQ(Qom>MHH!AK=lwSwVE`Xt#28>{SO{=Cai!j0djQgR<-q#t{rsPUwI&++O;9;Xc-n=%Ya%VwLfxkHXGIf&;sS38q4(v)%dzebs3k2(}B{72gAaXW4aou`x9BWKf$k@Y`k6-A8N(f5{mN2zJW-h;lIGUvEGEHj=mz5U*iM#VN{Se3y*j?T>4r$_(rjLclMlX?19sgEe1K)$wn#)uo8i@PPX0TOk<c&K7j9D%CHUX7}5$Q7<~5rivPD-4V}SuFK~1`X}nPM#*QJedd<5wRC`u9dlSvx~eNk6qHG7`ZH#=Niq!_~KBob{PHYQjJb`%SdhNHJnJOwD+kt69D5t03aTa$s-bZJRS`)AdTaF1Y$^3435R=p;9~&;SdBe6c~n#0s{a85e5kWQGqQ|RG^yXFzHTD{cuUu6q|JVLTNjyQwL`2TE^{>pi!rp<rWcJNja$k;nv{A55~C<FT?wz0sZjR*v_6r+@T5@m7Z$^rIcPB;Kap{lV$g+v*|iK;2tp4%B4Z(LeQbPn+!D<1d)ze&F(c6Bp8yHNXIf-JHe~2sG`WizWJ!TB15d<LXuK+PWS$&aZuH)sQZf9KiM2FDmmDd_yQ~n64x4-&{|!}Q@gOrXdIG);~?@Q?@V`=MH08cJy{J!*n{ku206VwKryTopsf~ZO9IeVM6%#W`kKIj-~@%vVW6$!dSCpT2>x!?Ut93?*G+rdmw>hAIsv=beDj0Kk!851umLsnS+r6IZEOwntg^9{m`fq+EL9*_J+3|_bKK=E$r=S}NZA6JmfEcEInP0l_Bg~n5BO~%FJM2v(1lbf<_&PSe6QnKKj1bV-I9Tm#;A`WP^Bx-D7BVJ6x|(1zgqd{)wKi<u$WnRd285^z>Y8oJK|}X3_iWtWo|l92fkzY8#Ol+58Ki2aNX4Ml-u2;&6Ig!L_<9EDiKGMXWGPPJX(4cP`yLZf@I_id2kjY02&zd4jAY5GbSIJu?Axyp>(ztE5^}*hWCDWS0AN;@r{e6hobD_h{J&`q>Ce4Pu@QMAGtUpEHYfOJB}<TudBG@Xqn`-A~lJY0=1;`pvU~)jp7W4f9eiH0X>fVOd8ko&$}wcB8Ytyvsqp-=G|@^CIvSiP8H`$qnb6(%#@<A@KXRyLsE{8gGeNMCEEm1<R|9un7!t{<hy!moC=1q%w{J+B=qlPq%qFsiBV?+jP-}Pyo5-+^%*2S6&W6}p}c0rS$v9}1j95@`59(6n$|F*dO4sJlP(QaeFG;2EU9aHt8cDrx)%dapl21R=dehr<=yE@SU*+(HjWn^d6=GNLVvaGe1)hN!Q?^&qVACPRy<i3Ea8q1kYhtv-G9ZIDm#^IxT%@zneyK@X|i=U-y$+`V~5731yyeU+h}9Zs$Ly6Okwdr*n2n1sOLETX#5qWdOksk%IfSVehqi+uXzKfd}abVuKtU_6)XJn?tlrcc!SF#j4y+H6}W@21aKF-I)pbE9O^8QE>p+Fx-I-^9ckU2$vV=S*I)(irZUjYfK!=BjXVl4@IJcNs}Z4VNlditLNX9fT-UWp*6|PKo<wAZSfv$pYspgqpJf%LJninum2Zu*X%u0rYNhLU<mrLdGG+y?%=wvfDAT{(P>rL&Q#6?A?^1uP$zqmrdYVsKB6|esM@{A~e+23=RNakAEaMvMXreb+<Sn$qwvDmX?-ZyonU-ss;bd<@c`?YKGI*iQc|57%ek!Bua^2Hjs$CnjjuRUha3+tlJWMI2Savd6W5vY}PCaoG_bOc?k>k!!&bH9V4!9=WN<dG~aI2dT=DX<p!tCz+zJtry6O<pI63_)mbOD5=z{Nl}T){<dHivn#lA8%&JbU*_34(0_bWwsX6V<&Vf;_+X(2P*6L?@RzF18W)V-!Y~%}Gdjko3-RN7!T3ZyDC~-ABsC!pY$*yJjczcjHJy>S^ODUg?4S{~%uZ#D%eWcL{LfFt7?Tt(;vq>Fk1R1fif%Q*E3m$0`uIT6fXez22ZeElPX3%k2@iThS{~%&GSws;*29{$Y8fJwgfP!R78q6tnbBRuRUk6Ua>;+sO3aoUw%v4mPG$g~NmuY{7pwDEqrKC=p}8qm>@vHmH3lq`M)2FJvvEFO}m{gUbfPj~JBK+rCO5;of=%L|QX@u%aduTvMf0=0Wgm)%xEAkdPVBl-ij~bkkZP_}IM+vEe#WY~azGk1+RR<{l115Fu`6H|X;so&t+j>dQeblUQdpQzK0DD!{FR#W(1$s@HgDyUqMU0I^Z;MaRA{rmv1_<hVXCHs(+_kH4@fzrzhXN>p=FqIfwPK#?gV8+JW1-m+@G`%|h!Z3S0g(D6d)-ol-LHy9W_2)-8>t=NiKU{pUx1S>DL(E#2|fixEgVKx&21B~h=#s@}Gf~y0gWnz1R*I!gsP>#qJf5N~hPzOeNjZ_NAMA1@jnK;6XE&g>(j4nbVdYGuEYeR_9-kmU-kRL`fo3}}6Dl~Xel%g&D7BCK)(YSbCx^5}e8v_e{-@bQp%EF&GKGm%ue&87(yF#1TOu>Y56YT>;T4Y<NWC&uAeI>wzYzR7}uhru1_+~6*P=H>N#GxM{ASZ4`qCFf`BnM^b`GX>MheC*iyN^|ejU+KrJj$%JAkm;KZ~#jY|6f8qI*MBpHm<PiG9${npjj{wu4;`(+HqB;y@sd%dfLZQ#HLYuE6u#Q1<|3a&@o}l_M|T)4wBmX-lmAq_4aehYgOXv$!paCIerbY@XA*dBnZ=EAZGzY(Q1N<De8HIDX{$#GoACLnRjz)=dhUE@w<1?kgbkBfy`i$PM{_6yOBUpyXH4&zE{)+&~yldw(P7Od2;aZI>@)Wj8tiwfJ*{QE={QHi|8^Tss@Qkke2*{dnS$jJm!TnR!a(g1=v!1<!U@JRZ19~-)@K^95AO&lRuk?1Dmz0L?cfJ?@IMc^7s8=1L|*!k07mX7dG#xKK`G;jIaf?wu@!lKL8$4sF*_)b)TS1G(tvI2&D8c-YBE`Mn&d6`IARoA3<dGhNH*AFOX!_fy_IX88{vFPsC0w<2YgDTdT$5VZ>&HvxR4%`JYX%b!)|W&T4N%Uk%=b&}m6Fgh9Z71xhchE$yu0Xh#P2kaKs3S&C0!Rn5I5w6*o|g@7o0h|0Ut!b~W30<Bq#E_?DZgu}6<z-WhJ9B<tMQR+96ynvqHBG@cAF<Ai5A#up)X2*Qiwe|Yd_->^-8vM1n!HS4>?w26?-Q2S@c*QpRa?vs@Tp^<TVSS{Xk{3wo5i*+y&ZpTx7<(YavH%MkjKa=qp|R*rEN>TS&v{A)oEsv0ngA<Tr*C+#Jmsb}19J#D0dW6L)xL(m7sALw0E5_uY1rb;NiuNA4&C#!lDCiw73_P&(FYpARD^y(gG843k8Uh@mQCpFw_SWwpg-**jjI&B#=|U2p<fFIP$fBXWh;)?eEv3`Zg0~i3dOsyh6<q<5&h<XQ~zjW$<e1!w*FBG9s0}~fjE|C5L8RihvI1l;oJdW`@Ac6_XdQ2Id`Rf9?>IZRc?&qIu0STtI1AJlf)&RgeFu%7~*<j31$z5;>PJDmzOJ}q%aWd?=k?R)rW_@l-;^WNKP2QF+?IqUZPOs3U02#S-bLJ?up=u<5o;f>$VapqDEsJ2qdL|nj*+(S~MbWfb@~OcqA4;9H=wgRb&$$NT=|i53<!~?!>1rdg|tZ{mAUR(>c>__eqiir&b$BTiat_CkfmyuspyT4+%Kijp~h`{}?=RU1iT-LFreo58Q{7ELU3<P?2jHmE(j>ji#v#M_((uF`6bM?%_z%$?n>aH*3exrGC<HcaZb|bX539JofHHNW;ho4H<%<d1S<y(zhW|P>dF`XB(qeC|~1d!UP6jK!4YVlK=={0+sDM8mas|Cfh>XD}M>}bkLPaKtVMOSJO@!(!tj{^jczR0H+i>?V`%9-hXW@p)&}+#`g7EjU1+9diT`?+se$T5`vWS0q$)uR~eiXglldNcbup6qWB_q($NBtq7{u7Vu;XW+r1RyL3ncW<Dpf%efVVkAT|`4mS-Dc*-Z0MF>cJ_>~ukm2_&(on>LoTW~*p7PvrjZQl|8v);C8kIdm87Oa}RlYNlH={V242L|BvOnDO*$>zY&N3(~qO<=+=^!OhqnWVzzY6b+QY+5o*Ps{(IVSY+Dijd7^<41V>!_fvHCUJ%%$k9Ux~p8~q~abZtQ97X(Cr#coi*g}~upbE#honY}=g%X@%zlOGDxCoey0R9bc1T9hKD+p3kkc$)VR>9m<v`7#pkmwd&1_h%ZQK^f8!TSI6jGD|0zWWAIi)pv+?{ZK7dGJXu8*TX|WN!wDS+|N50Lz_z(WUYZb-}Zqv3=pOVd8_{ue&;0SNij`>xD}`vqU|)xM@StvxiX%02{*L;GV)MS~ybY_B=c1H49mj(JZlfz;iD=MSF+TJ^p(r+Kop$#;4o}sC7N^UbDn~fD-#Arc^i%IiF1TY6DwDD#z`yCaBhu_s!}hjS(w<19t}p!qPSx2s5HS%Cwlk8cPJjEPC!J@oOGBDr#1NbkX<35%ScfEFBOnugH}U&aVCCmK@1i90l$^BcQQ$z~4!~c{GAX{<p<P(9Axqd#<i0Z~?G7g|)Y`(`s^qGO1%LhA#OBfQX5YFc>G!sjvc(U;;9f<8JopA2wNcSKZcWT(Pm%$WRQl`yI_1d%>8;)Mo_;i9yIfG8hswXS3Ghaj8PWw5vGAMC{a~;GM)JwnC@Vk7&YBzfI%0W$^VE94t1m8gnpbGU_n`;`EzSXI@vnTHIDIBOqeQlqig&cMrCF)1JiM?>@sbgkvQmKTJT6S-(k9@cVrzK!sOM>|2xDLI8wiZq~eN9jDpo5=&dseR^aRQ4mu0jVF`Df_aw<;GLffaBMuw)bi@~@ixmGuBiWi7K_ze{W^(^4QU=hqJ4U77tNZwq%_&va5gTps+$ZV@aR?u0YVmkp!=5J)_Iwh)F-dWOp>O7owFTpeCQ<ah@jbjnjl-?$lQu|uyKJQTmZ|mzDMzqDSBWPTmpmM?}H(|EKlQqifVXNH<4oWumRQgy(fCDSi#n^4R|F(z{hBa*cXha<Fnwm9_M##yY^FEo>#2YKW(2p(e|!*4qj4vF375P<XDf4yP~d-K_T1pz_RS9Lxad$Fa>Gmk8!lT!Z|n)li#z^9N=AuNZ|Xo2nj*5IJ&C}bpa0PYp`}G$B`3DeP&S4S0W^ed6jtgCPU9W(SX9;nP}5->_tqBffY}=zw|jG6~v}0uWo2Cek=7o9^w`{tT?HVX~T@%fX|%vnkDejPDSYgkqbX42YS$oc*vkF0tOpvz|g5ws(LCE?*1I)S@`NubXtBTu1_)^zh<pr$3sN(s1=nii~+%K_VQ9ZbJ#{lNkg*F;-iT_LE*4uBV(QuvkmmRWcF2*t5}zHym*Qd8F`T^pZ}rGuRJ}%_^gc{;ng66nMK%@z|lkeb0tjK=p|M|eiM!<u9#RvxEu(*JOauW^*0HJ!vwjYw6YBy>6i%00!{}>HZVG%HaUvL0O9mtX22Zo0C3yPdM}=1U4L!je8pVO9_;%PA^A)VjENU8<uMNjR7iG}W(2#&Di0VZmf4+=_@IDUhy;P1`llx>(H6xjq}NNeE)5%#e4*qEJ5@^hnV4$1F(SjGOOlu|6fGLnnJS09Xd=O<T$&B-Ib-o{=;yWxEgX-Bvl_xoCAu#AHkJo<%)(wqA?L!v6U}ztoq}S}rAHr7!%*lzcZ{45r=jbC7Saw#1C~|@D3;o~@*Xywp%5`eS5D48%PL>07wC<lCVQ8%M*Xs^UFmUeek_zJ@40uB$S7M$?aBMfE~bsr>r3c$hD#a^ZMxY}Q{N`qgm<XIfe#K<hV2()$0%QHX4PG+MQtmA#07Jvvm_anRncA-3uKAfnoN6Z<Q7)CyC0@sV{y1IOkhkRbiyDb`^k8gMuO4_4#!r)K{lM`=+q)bbfknd_Rw)282|pcb13jmTITtfyz&1c887J@yOBfJY;f<nPTf;l)h;wrNAO_K+IkjooO!MPgj1i(T;}&QOQkGHNkuR-6(1J!xU31Vh!4+SbSO<pE>RVq)(HixPfa{C8f805<d)QWMJbLaUUGOd=HSDUdm&Zw{}+BWlrgO{vO|(W#^j)GR-I_uv%LbV&lz+rFk>-s86f=wTr!eE?%yN%$CBLX6OpI{lo!+v{qk!jQK1g{S_QyI)^95m$wClTlL;%u5l!6uH5wbQqrCRbn!nP=mad9VgDr{jI(zU^usB9GjiKIH>t9=7LJ>t+lP(}Nh*w4xjpMb0`Ib#8c4Do!SemE4;Fp_5Q84mZ%?|)Gnid^j9Dz0WsuLS*MGaT5qnnINc=^4hk^Z<|TL%>#k^%_hK;uz{;<)!Zsar18ij7BjivOuLA{$%RJ|t>T+QSI8+FL?SK|F3sNEk<Vbk~t8EF(JLk+id{k!z{ceUh=uh^x)7>chVKf;Ku2IG<3tAqt<_z~KEwe=?&4hnT}oHHzUbmG}`YG<MoRG+3uMH!i7dhuHD`hXHM2o8X5(a3RnZN8nk0IFlcf-0Uu52aTtr$)nKmV!a2xY3@BKIPvYJ#*v)_u>l-&oBJfJrzSNES0!8v<go7}C#|W8NywnR%@b0fM3kTXr}+xc@n~J!SQs#GnBenYQFUz-|G}!`j4?r9n=t{oy#ihbi5e&E?Y=QAL1TOze`jwM3tL8ICy6Jf40qz2VR&us9xV;Q{GqbR8*YSh4$u%71e3F3SPfF85$iW9EjSWkYswZ#idp!InjZ2nN6??ZsrU}?jdQ2<E<^}<cn^d}Kzh%rZ^mIO6cq;Zxt@O6Irbd>im@p+oQzhjkJO3*kjeIVlDh}B>T~1;Fx#VJf||pU;g2N*txFL>L7XQH$!|9OOQ#|j;9`X;U-h3k^g)H7%!wT-<0cR{gDgYPBff1~ENsqJIz|#W5Y0PcO^rd8YbG%Gg*n}<YoX^{K2QTyHV4thAPe)mBJAW#mE(Pm!_=JT&mI*P%zN3?dT#uirhS_JIDr&^1lj5iBTbRUM$K~L`5ONMkKm%j(Qi+48XkM>@AcZ3hWs4Nf7jG?%Sc5-l1L^6L$;iqQr~8vOGCd;k{{Tl!<jTQajQKEYJZJ~W8lpw!0k4DeUD&?THFKGnh;_pGJ&C}Eb+)Rn2IG{Oz&%8-kw<o`y0BRq?z(A7w}VF%_@^}r+?1YzVN_zwqf2)1be)RcX5BIdgS>UHK4<^*%UOI#xcH30cphXcxIec_VdGrV@--!s!p-ysi6<tFb`O`Ooye+7MDCOEMCa7rQ!|mdz39?pc`3JCB0?fXWd5`Z9Gh-A{$8%4Otr0BhZG!bUe`Pa3I*rp$N1ZiuiV+=SG7dK1HY#)K0@P;`n+%1V#^(&=wme7(;%a*m2_Mo*y8D!B_PHe!HgCX&%8!Jv!TI7~#*HFefO5<GKvtVW_IY&LApf8^8^~q)=JwY<MUMggIgv_R46Z>j@b!k4nFBQo&2X8KzTnQ`vV&eq5Te2aqr&n27)&y0rak4{nsRCP-R1ZZGmd$+79hkX${2Vfw18=V=#JoMi(A*VX<EX;3c?1{-1%<$fYKEsq|*Q%XkcaxW=?U;P1?$s<exS{i_t#$uX^$4cV4)=2F-$Hoa%s7LlCDCP3pWY0m#pX|;SA)n6cmAF??I~2mvW5=Lyzwj{|QQhfLFCuG+LmEnj>N=u<G9_w>V9968#Jg_<NxttVQvnQHGi`#(X{$?4^9{XW=Y7N0lXqW4tJDXB=VDWLfId9!1(*pt-Kfc=K)5SgB5W>r*OzJJFH;xcwdAU=2BSuAla?X-azUCDj#K^V(oq+96M$|~wXjDFm`v{)&Hme9*LB_^vRs%=BS31(o7`s?8j|6J*AUYIRHN&7o6oHeP9Q^kFGeV8Du!p<WSv@tBbFERyn&hT?zt~Y>g~_F>&<$-^85#d%cv+^GMCa+nISrh;#!_+VwRYM?VyP`t2zf+F(s?I%WlO;mMO6tYN{g-O!RHU{#b}r?Bq9xyMuV%TglG&)~yRpgFDCYO00!yT`Ivy-cfj}_o?E!!1RY=T47oIKGdLU1EEINGb>$ipdllHzZP~0+}(IB595(%%l+h`;%fMqE|g&5vlSDPSGYJ>K?8-xYqv2}?~c?I(-f*gc*W7e=!AhPGp_h_m5ZLizlDe(T&FH?&<5v3f=sU-zeDChvQ~CZo2(D4`7l|vBlIYJh=kQW7flk%gv0j-4_O2$Hg<^oWbcK?bRm1q_d?PyWO`^^Tr*`b;k=(ph+!41Ud;dLs9HFiIb;9CFg-k#p2KP?7lns{nSFchW41{hUJi!T!A1>C-tKIiB*31|w3@0PAITKIx@#=%<ZCrei*rZ{c&loVnm9|080(9{{F;2|>f-!|Rh^Hcfj>&r8wRua$sORlAjZSpmreb0+^Y_c)(Ou+n@IW8m4O*Uu<^fdsy*O}oY~YV$DvTirgt+Eo>Ds<*G!dq_Xuf?w{DxR_t3lchG~!xY;@Mpm|<1sYc=KzieQMVx+4wM&1un;H98Ro=M)t!6I!22E6P>bBV4tLIau=fOo}i?<M*8|s^(-qxG+F=YL30&x=}LnfsVxDMF};h5UhEY?UL_Lp2yb|#>k>23%#G#tWwo7Jqmw7xuQ^`JwEoV^5mFS1o+R{WJCA_?aaJ&3U|x6B&09V5kO1jWfr+6Y+K%AH*2j|Y5)aaIQysbMbzgZCdPJ@98WAyuu9BpY!Q#``%=d!6NP$9MY2rm0d@y+CqF=TtvE{i^!>wQlOiCt($T?{V<*W>%o57(+Z*q>44vkV@=19+zNc+|P9vw2OH7O^WY;XxPl(5#rxSW9&AQ#U$<1v$=Z<oxQZi^x@IbBMAU_n^tU+|r9_lca$;brwrAO#2e<Eqs)RGSYJu$#~CcZD2(^6-D7x9LdDg`jS|HFt4T}~58p%lsGSW&qXUhd5%uG7$`7#d3zpSfUf0oWth{LV8&t=uQ^OTYbcTlo(oYW%*Gn~L<k2Zgr(9aJ%bIY@IX-jC^PONm2+bR@o^0&U!DoMi3~_3#X)=fAh**6c#4B0Mzp`p2(q;Z?m??ShW5I_2qN{F+G8%g9NX0Q$v|?WSFa`C)2*wQGn%Btv}KAhw)5Tc8fRe0$9MSh|Y`=iwV!N_%m0k;H1hiRFXM6~gJPa<zGp8$huWvt3SWusw+Sr5DDp*4KMN3#{`Pz3b4X%<%{P(7P}Tcf?1*c4bbhUAI9I#_$u!8D&sJgZ$l(yWQ7!rPn_p>_I<tPf^E*yGb*J*#7{#QU^Lu=ZxYaUiO)uaCLQwFy$M?cnl$k-1>(+ojQD9`_wl+E!E`|fR1b~VAVJSY@ph*$kk6#qc9F4&LOekh+cMPt4SBGxj;2I{((&~0h|v%{0raDSr`I#_x%Pyg-eP4uihpI7x3-@b3myulZeM<BncsEfGrhH0cpTh@!Wt@mVVxE|7;*y2`a%`>W{=P0A=a72%LY8H`or7yxpc|{Yd|BR-%GMI_bQG6-E}`m&n^G*yU|Eu-4?KSFxuc9Bm%|KxUg;wCwzTZ16=(L4>tol1rUOm5sxbUf5w-WQUdG5ryB(hb<fkEz3sSJ1wjxpLAW3wBV++g%L#<!Z|M_P7qCLmebf+0DW5(e9-g0CM9GrBK1kcPfa7*uITGsd8+s=A>5WpItjuw2k8IShAD)JUrQ`AF}&U&&VjS@2_wEy4GQAKw;mgiobq>HhmR<&{Oofor4N#UjqnzRiSQgbVVth*QNX4VaPi~+^Pm%IOv5hkJOiHTsDGXuVaO*2GjhhH6zV%ZTy;{Ow6(SC<4LuC30osbsemV}c|*?Gn;J4Yj#R>JNA#%(8~p5A=FDvn2=h*~sILe*lAX8y(9+8HC;g4;;K~$d(P1z@J+Wl^^N|y0B83ZnT~NW%hZw%ZsH}SXq0JV#<3&BkOvfhsVG9>a%kU17I<wd{BxhV^^~45w`rPYGA#KNvbwwuL_;)B-v`^yg`v+v95#7QMo1RrgKBP_TX=ji+ryyk&YIT7#2kgT+QAOrWf?+JbQvlnsadfmwqEfneWR&?hhs1oNIxuwqDV_Qhz$ihBB8mpjS?*X5@Q7z$SzZStAx;r(Xm`>sO80=R7xOktNhP(|n~2<Ai*6y6%Oxdsf?+{pn}*aOL25w<5sxt<i1^OZTZ>`0EDyOvL05=}c@$r5@&Hd!vWi+~(-hAX9s1Nmd9NpsqRXWz``YOAJCF8X7`A`4Dn}nNXPhT~w2anuicz6#l8uQ7&qpfNJO9J<^B)y<B!WUlz(2=Uoo~hItC+%rTe=G1_7(FT4jx#8xq1y8d?u}+&Bkl{*vAFMvVUyVf}yyib|}Y$JTqBbL4?2_nAt^NQIfMj#6D9M!)N!Ze5mn0o^(#iYR<$RT!PM345p;UP_rk$AtlO#pz^e9S&yR(ZH$=ghKk*@hrAF8Si9f>i+^B;RnC4Nk*f73xy&Fmn&tD*y$~-@iAjA)>P~aUwn{*Uw8E^~i;!V;PsQ!8DWpfRf)BD&ERB{e5KH)2Iq`cH{O=$hOC%A$w(w3NJs6KB(wEL5Fty~7q|D;#Xj3UmH@_{QKq#BP0(uN3CS?jf$6&Tz+nVL|)@@bFtXt&XBj|RAf%}h5D<>_~KC6Rvo`xB5r5J&y*(${VdoWkXMsX%_F>+HTmrJ+%g#ikorAfjBkC6^WDr@a-hpLpY?RT27VsZ%!Sx=wz6m}q|7vGxK4qH|v^AgdGp+1E&AR*`E*C_q#U_<_~-gu;Z&C1UZ`AH}Gb(HuAGaKaYKI=jd?-5&Z2L9p6aV^c;orxm28s=-bKX@EJ;A0N!dDT%}&kcOz77r`Vilm`J9YMQT{nHFcC5%}dyr6m?R;4`oPMgr`Bwm{=Ff~?H55w<Q^S_a|g;1|>;3wRa=X0kITQ5|Baj?vn6;GV4_lpoXITqsA#G4tRCbv+4S4>1hk;hOR#}aJ(^NQrJL^ds@a^~335WRt^J0XWXbnktf`Y;+{fqf<lPPqnKex{dlEcHvmF=ti3ZaBu7eSN^s0=X`9MMIt^7yj(`>LDc-wkAI=l+hj%*-Q&L^?a2PMKScX^|ztgl<r`S$cuSivSE;m#N2irU0IPAWpNO%7E>q90GY02=+zv=<&1f^&tIOz$GDHX_*BZE=|nw(<1xM@OSB@y`r!W%fO652a3F;#c;7f#`Tc!M_^7!0Esa+2O-5y$p{So$!!8&V)a;%lJre~r2SW5Ix{m48c<W!8p6)Og^bW_mmBt4i`t%xx`*@?`QL&mF(!jU@(s6Pm)_hqQLDz_H9x{RK1EA{l{U<W9--%pL;?~iD;JDKCJ~&e(O*@lsB4+>IKv@PW1KLi*@Z+z-w*GlhYxYsuN@6<^^<On=o!`b(@llsyaeSUA@i5#2G2ng#TkY;K>sXD<8$S%T+)Uy_sGVmn5NnO0mS9o~?X7~w-tP#zJ5JOZMn;a{u+8Ev2=$$Tu_H$4r)NpVh^-R5D5~5?0rK?JZN}RPP^G+RrA|ZCGydx|qzv*QWTb0%+nY)U44K|aP(k?-rk6!)3ruW8Sdz!d2A+hCKP){?t$p*Dd^`3y^&%#gsbcLa`OQWXy90a#^G{Ec32SY6roxbeiesP*Z8CCvXBB+8rX8lfWHA3Zcd20IOCz-KD;V(<vZpmPUvh&>Cy1DI8xaVWw#E_%7U@(?5nhHC@M#b!rJwRRfP=4p>F}2o;*4xkzECl$gP-e7M5Q;Y9>OXO)$5%?Bq@4;6x%!u9LQ&^5Q^1`R#SW$>V{y31<v@q*_B_@Dw$K6RIX@JE@@d$T#Y?hS=*irm>;)uZ@<WjEsfZXW)ow$19Sufr{mSt13XKo<g|1Gq_(G5BhVJkcB~qMo`l0T1i8~_4lBsfn;%k!*qXw2zHd};++0~CFdemEG!AaMjuB$~-C6dsNjm*|sUb<Q9et?vl88jvz9b=H5|#?Jv|KN^cbn-9(uXL8v3mJ8HD6>o>~em-ENUqh=gju?H|05gqmPnru%u7~Kh6fpdzmeSd*=ZP4)mG{e3H4wMDbguK;T{q&R!3q;gQkO{EBQdAzZH#PoDB<BDW*${~m}8P9CA1D8`0j64^QdxY{wvhXsF;KqCpWj>n|+h7|?44J~78fO`zK0Kz{3le$W%E6jdO9IdNNKD&ERt~edW75!_Ggf_VpNQ9>aa$SMgmLKx!$C!%{Z$*>70gFJ#R-6w8SX{<<H*H1-HcZ|k;yKvbaXZcVZ^yvk9&XQ+q!$W)x|HNejuN-YWN_6N^ZM&C<c&h)xj|{`zT(U|0fR$m7fli#)F?BZvbqT`D{f~l^!WnRc2ade4<0xtlaIth_a2VUY_>hCE?XnBa~@qHC$h^LPy~%?Zzz<F6m(G-TTHyg%0L8h(l?iXP1g{<cg=tCnDBoOC9EI>4ctG2<jEd+Lg>%PV}bTZciS;Xn6(Q{20_{y<KfEEy=)*ZU-5?OZ^>$yk<up#2gGu8+U~6&x6mnMA^w6p5tpL|xZP#*-HD{zec*r#@XpZ{f{+PSZ$E;uP<?!`8p4E*9P>At-9NMf4hq2M3t7*L)m2)jj)Q!>CtzFwg|&Hfs|>!dB5$9j<^e`B!Gf{sS3i-V$LI^H|0$$PU$6C~fSzzAKxfdRNC;)H4Hu?ouzYPcz&o0_H#tPhFxf=WTq2k8EynM=5%za6bWO)=sexr3^cmew6tZ=LBbLG^219b#4?J~@{nGImJKS?#sHv#AYLECcqbyQ-iqc!b0~&Kuo5H=yCQ>2EO{%KLkF?_FdfqeR!TqJWIG)QUo<{GFLN7)V?5AuCoSeKf!rYmAXK)WJ(Dc#ONv`$Ww4HJ%z2e$_vEWh{(rY#ZU|<(S#GI=8Cs(6zwwmt1>~yDgHKXK&u`~=au<3n_h|5~QCo2)sRn}P~&I7VaG|beHdFP@OjbZ^|TM)k#kc>`H{C8~)9WFQwiXvk_y{t0AaD@c%`HPEEhu>CFz8QhF0^MWUOV2`_&U$*eNBBAyWSc5kBk2yr#y|SL-{+a)64zV<3u@jv0&7pP$i?M+xr%@We45IJGgN181w;GlH1X~ciU98jJ?6`V2I=K!Oy;WHm04l(QA;Z~tu&6h`>&0lb|R0GROD&EAMJ(4*r%E!L?ksWP~py(V0IO}La+YGVfX^{Ko{R<S)8U=GbNb@bSYi<eKk?0nj~(F-!^Rwvk{LAE*->TiLIIoAB~KId6M;K?g7zN>SeH;jERQZ^+bm7`aolp0Upvs&e5uN6uG)oMrhTID8CMpWs1}(4y@z<X=%Y9PUh(wfr`^$HA$-q_^%iqEySy%v=Y?@WJO}&JHRzv5DCXdnU_veeo3p_eE=0$3lOQO=ZhadSvRsOgM5}N7C^sR7ecI8>g^d_#V>UC73h4$L~(PZ=2wvcU1U_<CQA`c2>IyWO1S{0HBr<%sb*Leq6ZN?)_k#*M^UMJ7Qss^W?{a$&h=O$T2Me8+diq5QP$=Yt&vFIU(UA9pi60V;~nV5yVjdnE?{d)MB78&O3OavdE=84l+v49!@@J66qpfo1BY@dP!>7n-mQlp$fuiI=flw(uwIz-ghKwEhjeG%!;-l4X>Iq}&P71Z7fUvo+Fu6bu-!rHF{>UupozSGFxsvN0J<JJ9a+Xmxn)hfaEBuY8xgmQPwD?dSf^}L;EJXz%{xkZy2G>fkw(9N#+N0HfIJ(V-F)r|xWa_~fr`+hVh6b`vFrlDj?l^b?YtG1lA9U7wZc8?JSY$L?w#!v@G|2-4?bz_H8`<q5NEgujlR$qKt$vo;#mRqA8DAR--!{xQvY$3y8haZL&~p8+oH+oEyZv7dZ|$TJ8DChN<V8)0H21OdE5;m^_0!?z+1oovCxSd8!C2t;iaYPi8W7_2n1|m+!=1<z&3+Zw6A%-UcL^@-@%xz#gxhzYYQaB$hv;a%3cPTQ`id81FKm20VeZ*&&TcP>kItQ8h6;7!2um_1_zI9+1mN-RHT7-ni~0{dDWO{6gM*5GzefhM8F!dAz2Et=91P@<Qif$YZU{1i_{wBM?i<~ve|xm;E;bSyJYGimr>t7S?a-jOAnmX!}t>Vlsyhy<6~~vwu+ltD)VgZfq_U69@Gsjm1A5K88^g)OjKI>M-S+o5-BNcVjRS7oBHrH_TORjGf0nzGoINHlxwS!#dk2LHaP4T`q8|NC%e*yh0roJ2Qva5C+I-l&tKzDi9xLTiq@Hlz6Q(U>`z^95g7|hLMFpP&CtI2WWHVEqE>mKGaHw+ae=k;wHoo5uKeQGso^}hOGfvX9?r=)rMOUx;`H#4e^%YXLRH@!=?f^ZKQmcwkH85_64=01icnJXFaE-n?;nY6CNfk&M!Z_1*u3M9soC%Pf0&cu_hX7Z#F!gR1RKEhP#7Yu5T*9~K?J?w`+H0(M9^v&E@=zyI_--W{i~T`r65rL6J4F=<C~)ZM24M{nNn#E`Co3R`&SpYN)y&0Wbn8tCv1?1PWju-!RCd0*yS*HQy2R}&!tj20b9#;$aW-s>_LMGCZA?c_n`8r(=}zw+84T1pW!R8Gs^RC7fn`>8hDW;QLsQ;9fcuwMq~}wCO7lBl&`lEb)@QfRQth0aG&9r&8+%wcNOqDPoVRK^n^B>WlsEl4uR5XjYGW{p-s0n;VCVxHROH^kG+!8hS`W}Qrhb_-Jy!Edk<Dr9ADYYwhOJG<FlGwIB|=YqSh(GJF#mDTSQc4hf7YkVyVE=W()M%b^}nLY!mT!(Z#zgoNUn%|4!To6UhOARJq^W@EBOV-_7YKf|oQjp}Zm)#vm9jZMA}k%pRI7_NvQ!@z5Gs4P_jw0p;c>v4^YZ%wct-V$@G?@K`dzCdt}XW79p95a?kHlp;A*d#S4i3=PkOO_og0hT|}L5(75OpvdT3dCB!M+&Io?27U}l$NL?A@?rC=QaKL(4_zdTgH)VCXP&N$Zd^N$21fDJI;(}ctZXuI{$+xUcKd81>o~0{xr=B#q!JrUJ`p1A7G$U7)8FbVBC=qxE8qhm0to7`S4p?DG9`-+YK8D;RaT)nrKPj@8Kq1-$WD2VXojb>YH#WCB*QWCqR7}_do3!t`Bi;dRg}|^W6c$Dw=FBYlUb=-$%YhxN9-FUVJYu=aU6jR>>+)=78bzfx}(aQ>HAE&npyYV(lW{TmpRPlNK6h$W+23LX?ei<^?V(c|0?&YTvsC-*xm>b79IA43OeD%g$BuigskgSPB_SX{nTL{;+afM61Hi?N<9Kw#Jxz{p|_jj_lhFl0Yr>(%+g+rHUH*Cix)sNfF|N)%O{~(sD2Cxkg>{hG^B~$kO{esvqt9w!=9Rr5X?y@$>+Tr+pzELz*ymICA`5uhj)PV=XLPG@d5XNLI+KLRrJrau)+;9!dl=wsh}}J?Py`wKB<uNosGjLqNbX24vNGw(YGTDlAdb1ksARfC9WA{xHbGn{hF9P#(v8v7$v$|&~O&Y3w;O0u;^uIofFpJYAQ;Wz~uYo7oR07WQsFz^ZZx8Ey=u6S~SwU#DEFu`D!B<-Tj#~G>?fwlR=mtQ#4Zwx`YO{T&HeMDf+e992_SYUs^(QkiMm^ko0!Lh?xrJvjwgYwQ+aP^KdNU4a~$Y2t%nUfS)i@``C?4HK(+Nm^`mN5zcudppw4G7LKA;5i?~C?18Y9`OI7zkQEENbNA5*6XysK(j)A3dQM*jYQSInq8j5}#Ao>61iiy&OyK*rSI8!+0TApksk&*cig+o&2Pb6Qk)bPf&y6Wz8&pTV#&%b-OIRZ8EBG*r0oAS=wRsA(r#iQOUIn1Zf)tEYM!F&-Rg08BL%1V0)64;yBjDD$2BU1g2BRa<WHJsg{KN&tdydN=TV-dvO|h-{;u*nLb1~s+K(+p;GRB$$y?(JXGaKM|>Jx8o+`mnZv)H};Z_7GaxN_gk96KvPj&7AehZkfcSzJ4Wz7NH*_y=aQlmZKfF46AWFUf53_0@<^TGb&Tj@OjNMr`F0qbaF(3@0@8JwD{MZsTfqADrKXpiL|IUhGkC*w6XijVWA~0aw9PRq6RfONi|djb=o@=3C<C_SiI{>$Pd1rzK(&3<TJkyuvfZ13Yt!chh%w*9dNS@ep1-Vi!k6;kPgxrWAC%mtsWz63P-Q18YT`y~Z^fB3#`D5e~0QT)R`iqp@z>-^um855b~kN27h%uW+;7DS@@vGR7Q<R8WU#=<b};#`B_9g5a2x8%`ZtQu&!@)QM3e$5@cnXMpv@js5ix-uf^v!y%57cENoEK?dvGxv1P7M4b$CW#cbhC?wRRMI^{Fa5GM{?~hL=sfaQmZSz+ZS0`&UC+=4gg{IKQq^mq|TWGJ}Em#D{z{Qe_F*gQLN_Lq-80I_jqaEdLyBvOc^|<%zR;I@y24PC2cBwNfkIQQueAZ^P(3f2Y0(jtfco3y*+%xT`U#Zet({eD_5d)IHklL8L4R_ku2mpuf92%kWz!x$!PZnQ%KoI;y`W@hiKOAv%fN>P|lk=wIEdEQjUqJFbxiAGo0JQBDHIT>-NA!ES!@zN(?3q$IXG#dwY#n<~a=RfXd3%FwAY(RR2H?D0ycNqgBT$Mp0j3m3?N^k<v)5J;^8#n0okqa}czjnXTyc!<`=F+IWp}t|*+tSKje+oaieu?}cX3GL*Lz?21z@_oo~f7WCAj*|!DXVwT_DdMkR+-2D|8Qh7v*y#NgdpW&}m+z=_R>HrQLP0M;Mfp17>SPZJvls2iviBCe>{!1Mi`p;B`*ug-DS3=&R^>Y=pJi{501xSme0nCATX?w-t=%7;gyD1KLSoXEew|y6Oh(BQ<*2qSYURoxfZf`CgLM?Ip0?UgbJX&Ux<}zx}~{>R~~=H)$qmtL-`QyQabmh$(S6*wcWL0;>Z80io5evv-)XcAe6-dEwqtCEhW{a7W@K!ze8~#b>lSGBrJ>T-P+6K&&-dBu{Irp4j4R7u;^)1pV+9?lL_0^n^5cI3`uzD_4dpHZRuR=Kve&Ncd#73Y~vv$-UUX5$@a9y$t!J0wEyRdw(U&>q}>V+_cw<G=oEkXvm!8ZDbzPbri__U^ZSCU#f#%{hTuxbXspebH=JZiP#t%^-remmMr`nE{-yoYqNnL`hH;!HrR@YFk!P$i2+r)mrSH-Fr@*3K`^5xP?A}z{^PY#9Jc4Ma#I(<8Uh3+1!Z=Fr#TYp=0LHN?Y@bNo-sG?tsZs+t)#zJPWp83vH*p>>YHPPHbc9>=A$pM4IQ22E(<&SXk?#AcuLAW6UiE0K%pB$AC2L4AOS{=N;m=$3Os*y&<IWns3eR9iiZBk0**391&nN9q2rU#FoAc&i@@ebWtu&<1*`L0U<hTX`Y;z}Ruk}&F0pH}i_eN_j|_hRM9nTfoq}?nRZWdrfOwKSl}pr_cZx_b5nC7vQ^sn&Fot0sSo4=(CM{|~s%Jqbz;H?i0whoMKT(UKkkUA|lz`GqPd|a1Z*sACD*+(3f{_uee8Dm{>lfv}TV)krFC@WFe0G?8vV4P-;S-$VJ*;A}ba8T}4gY!J8u5R)Q;Tg61GVW{=gU*OTTHD>nP#^hEHj63YuE#c7bQ5@I+bSGaqK5J9l2+gcy|DYALuko<e{thcPH?g2(2P$*+9P7(=G{!4{jhSAXW;QHRqHH&=S``@nZ{4nR|pK;Uh_fo!|yS<x<GgCQ+cD4O?*-U@&ow;V=LIMQNCV6X0tgY1=IO3JAj}16Ji&xACkg#(pO3O4%0>HUvVCN?@eHHtCmNl1Ky7@MUo-6s;yoJtaCnIgd<gk%$T!3XgzzfK}p{Wq;{1C61f|Rkb9lSN6PH+6aL`I(`7AZ94*v8)E-8<Bj&57rMyRyh)Bn#8H<fS9I}8?Y3GJsnM37V5cQCW<}fq!eb~oW(;-n#OZM)V?!u<D!@c>fJ$Ad^Y#ql@stH5^9XIMS5h5vIo1c>E$=GzL|R_|D^t;8*C%C}o8Ifgi77M3^mifV39J>ZOHr;s7ydvz0jxyX?ovv_H%&vVq5{_T+g$9eLHe@we<Fm*M&lF=q^flbg|7E&`C^q=QqiD(zh9puRdj)}F}zTHEw=*=PJ4Z4t>+hh%OV&YK1Hy!^i|Mi<Y$FN8B&h(#sUTwH8iPDrbw1Dc~%`o*dKiMx>o4cP~4nxL6+a+Ikfc0j+#*o0z|h$M2|Z^O}e|nHWJ7UaSAL1BM-p62P{m$-$>|cGYgrY2N3vKj7QmclDgfq${Qz$X841q7lGikewrhc(7TNALB)l0AT4;N!R<B6*Fk7v#umJ<!S5`gjBhZ9c9V;RV>_zpTNou@5GObX6xdO5+USNSgCvifcO6YZDw;Jn?&W)M8Ns22`bF36Lde7vvkA1fOsI6vHjo6+7QBc-YQ>LH_4frpt*HQhd(KGdgSl)Rz?D|dULMU}(QMhQK8aR^W|rP3MK-y702lGk6!y0N5FskFLx7LhNrzHqzuR9<_#;-h>0s)JWItx9QJ9#&l6n^d?II4m;>1Vj+$bE%@6T1>EmKPD9gMV@ydRweUqYZ;2{6qC+N`bGF8VR&ULv+wfMug6CSW#JC`sT5lY*A;smW>4D?xq6-~k@lW4jJQeV`0ELb1j?ZhOC95Ue6{5eLbql_+(@(y7CnUIJVvoGyiMzT_iQrQu@qnfL4Ny`}$i&|3td17E^8rL4PMv>1)hxkIoEjU(5FHs<twq?IA9lPzVo1)N#!je?zd&L;ys&$<O1P!Hbw)`MGC+^ftOh<EP%9QP{Yo$wf`wk@->$NqoRl&_aY$x0uCJ<BmrO1aKMdtDQZrvF)Zo9q@Ezgd!*V6Is(g?a*=qT!K?yHUn#bief&!3*%3K3|K*Oz#?nBu-CEbzwdzd_qmmTB5DGd~KpKp~ZQZdKQ1@9v~Cq;EdBHlCYc4pwmi>?3FOvms3G2$0a)E;7{@f7BH}PdW=q>1vgU1_TxpiAQGM;B&(v?l=~<Il(nem?NANx8(H;~loiHZc*r4zqN7?WC#snQxeg`)Ye19OiUu;oOg5CdeC~EK2Atu0PeUVwzVX8|Z~eFhmsI8n)<Ff&Okf?UYq)q1g;p6suT2QUjztiUU&A+$EtQRrMyDkeR|ek=`qqnOe|9>F8Cf5fpQhDnCK+s|;u$u>7_MUR|A*+L>Y~KsjFRnaX{Ec#HT$<vMgWreE<hGZC1e&$4wRBxD$XK>FqD9Z6Vo$W#TdiYi^8LDy4p2PrV}yFid<2U?#uaW^>+!7zr0;f1o2Z<&?1CwatK^rRog((2s-Fuc-F|Zs#g}}ICk(rXc<n>MWFdDBDIn%=nuV7VyC#1QBT}cn}Uc4e{7tKWAe_;!4g;Y+nvCfeF=h>?nt3KpAbA||HjbWj}ZtvijC}7XJZSCINxEbloWl7o#!0k0UvBj^rbK)W-&2hj*!)fRBsenAYyo82f7Q)SJb>#5#K&zGU#NkkYi8v9E1}PvoRxkRI0pFm|t+rCRI@zGgO-bA`dY6C9@dwJAi5oaWXM}39G3+;|?RZ_@4-9_Uf=IRaPA7neZK;Xh0AC-EeybZX0M|@Q<x${-6T<>PG%ZkZM3C@qn@;GcUt(y4pX*O~luYft?pi7Bc-GH&pt;G_HqIz^HXW^ls_J_wf$fNW7*Zq#CTMrlgDSzwEda(b^-dJ5`Ngto*w^(gEK{SRG%)H6N;;6+pP9jbXyP2Z{m$eVglcco55?@xBq^JPHH-5}OTK;s)=(fxrfT?Nxu{1-ODZyL4k)Y{iomu#C(!^KRrh;NyZsmy2S+FA__`oOdzQ0hK9M(0D8iMXPY9EE#x)13s!?>mpM{j7_-S4UeiR>xEk&`G;Sih{|{=EJZte@p(vE#c*JV{@E#i)1DtETA!Mxf~{$cGmIr9G8GINYu<#&kqJ3bYMA?`BmfiQg|MFE_RLTlk{!+hjX~ouopL81#I3$wdGv6w`@SdzzQ_8Yw*Igt9+<8w8pf)*GHn9Clr_-5GI=F$@tpq>t8lw54BO}Sg=x{N?_Xd!snW$@rVW@AJA3G|kdk%EvwmN1d!!=uMVRmkj#H>=?NSVLttV!y2+-GEice4ASV5^Wm(OD_$22FA3DDyu>So$faE%6NhQx_2B|Tmm+tG9nV5!cPXPyDu==*b3-Tlw7iXIAt^f-NX7t7#Lyqov-;L64k{;apSf6z-lOTKu<41C?(NX^;33+klB&;f(ZOzO04B)E(reoNMs<H2zEB-dRbJWbr^)EZi1n)XJw%chQ^%Xl1cc%)2U{!yCnU9NM7l-=4jGR{zR&6+3EN^S`RFvkKhOIWJdC6@iTy#fIYgj&2vi~Tp2#(mzug0U4=hz=C9MZ~aS+S5#1`@`!M3D>=VUGBl_;acC~k&<4v!g|!|2k|i8<p29nwVG=13oejRXZq)P7m*d%LpCI(ULWc*J?^}3&7QdM^|{>x2{=4@ye>o2A>)Iem6SqsKpq@fO8i#>OC$Sq#y-$Y=mWzBeF4a_GT{D_Fo8mGOd}#=WwY<%=uSi`JpHK66*~`#vODciQ54=P7tO;1D**P_J9fXe<q(AG7SaBdS7bg;%qX}~n2^22YVqXJ4s_H4hAt6GeV1!(&%ppHJe^5Ynk15Mv*uu$rLjBVkDu#D$C%s<&}yI(63laQTb$Ti3GP|IIC!JZ8aAyuhOb7b);xK2Z@ndrE+h--7SWEgZn3U%w9BW4D*p?l@{s+qUWh_liYLLo%X3f!>sz`_<<<PAd6w7BUzy^G#Cb%$Lsrhq4TyVZ9*}PLV6&n4N1`+ZxazHSe8wR8D?D(Z*K&pwPqqo5e6`JAjKRT|6|?Jz?0-)y%m*BaL$7foEtPrm8ue_*<eMXE+#h5nXqn7G{&!5!pzpHs8O^<v6S+;`i|&~4VX9a@i%xd9V<)lf{zW}|Pl<O6^^KUA43DdJ%ND;{^?DXKu!Qh((Djq6vRRU72&95kl*YqJ>6FH2vol*sENvy|@wvK&A_Ju}7vGZfovq}$L11<v(K9YsU*1je;ss^}k%-vMs1RKF!1cO=u;dh&f%Y>1z+5Ar+TvN(eBv9fee9``;`>98tI5DGwvE1)^YZ>?ze{zU#hJr!`LNhB1Hb@*Dm&NxDH}BC7u3$~)`bmI66T6>feV|-D0k#2kkkh=L^H!E7_?yN!TYYlZ_7<gyBWQYiTuX3E-u0IyKR<M1PlQK;NI&xRk<bq*u^1dUf8}*xVj-eA<w3$v0@fFA>oF1<BRESnDL(o<>*YVyK~P}%$8zR(XeFgSij&8ql+|3=xmDW*UN<YUPD~(HETCW%lr+`L`(x8;1&jc@J57^MEh78=vc2!8+N%yr(|3>0~maS=yvbZWF8^N(te}+Ehk2@R-%FBOl4T!$!0T|&<}+k=hR#MvC2i<kud@m<0BbXK}B@1p<%k|gT&5<T}kKa46ro?vL&f5T*fDvgapk8uuiQ!s`(;W2?KTjWec{37~g$AHJqD0l0DMVJM}dvfum_j`Wk;UJ@aMnM-1wvhK0&^C6H{l@+uxI*F-wN*+#3fI|{Ng#s|R9U~Wq08vua?N_h7`oiJlmk|Uzem3iJ;GTBZygXYKNJMdG;!fNA|uE~AuVaAWb_~hv_hSHbNv~InB`MgPh%R}S<z$*?U?5RP`8Z&@}EEVK}-~rE#H|T(g#&#G?<x5co*HH$MHokHYIuy#tTfr1Z!lflwIt<}v*A?ECh8kJmtphqI>XZaxTNat_u;1Zm;is)gafOZrc%CVHTG6zn9&M2A)fIzkE+@;!JzXiAWAHFBliXM@Fb|UHs0HDtHsBzHhgmx-(+nyNRuPyN$mQ=Q6F}*t?{)4%3bec*o;Ry0_qoSlFT$j`#>5EVTfBdZi9nBisR}8nf$dx7uslHz$K6I|jELnt9ERyY$b||H^)92bGvAPsbSECmLVntTq@~VWQI;1!0SR;jJwu-DMd?0dcMBQfOG?3{fHOQ|54dK9t>w`=(qgzW{|yrl1;sYhuwx8AN2={kz^UMHgq@trYFKbb(*{f`3sm!;6UNujQQMHj7~(s9Y2>5omT$&};4}s$82vhhrX^?U?l6Nlm+Q-ru!EMQtC^4cxNF{=G5F-O90HbcUxJVd4HIbXLE(xAE*iE}<SW_JIHzBr5iR!X^-hHeOV^B`6UOt&WjVL(Mf|Y{O{CE?;d=KsHIaQ!c~wQ82@ymED++5ji_2={-QMjCr?~&cR~EiRgMw))sKXy}0Vr_aq$m8qTYe;zVTtH`ck5-mY)+2+Lj(*2&W}v|##0q}QuPt-2;g5Z+ut)y%WOR>GWEHCP0wYFh`nwQ!mcQ<YVWREL0F%9T@YYu03k)M2G~8|=w|Xu#-ZIA&bM(@r*5Eb*h1|P`@5)g5a~%?km}it-Q7|L5A4O=M?7*M;18H!hnf_ad+4~NHeV%J{7`8l9u12bX$~PsJ#ZnZ4P}B7I~9x)!M&YBG#BiOY}(?)BHg&6PP74896ZREnsiDTd<s#LAPtyL#$?vu1u<U$H9;%+z^59P5I6l{eipWP!Pj%P7R&$%as2=1C;5guoaz^l)Nt+xpr_CI-GAfXn+|yKn@gIpQGcM>cGw?_Jk;E`%xaaXN@>3TC$n032{+&jp;}F^gP5m#6~ird3!9~<&`NjIE@_Lo(#|tpIZed4oL<>6{G!1}M_Oixcj3jfuj|0=`JsK|tDd&fAsfQ~9&CBtDfo<2S-~uS`t4H<@ulp}(>l)sV2T{yKMtX5zFSe}oKW{E{|D+#6>df}N8+s;9*_E1&>NrB9Tic(bdRpPq8sd8w9K<uT&zX8fH6Jb)?!nRsSg864h|U+nL<b*gBxpj1KQXMr(;G<dIG>7DwblJ<WbQ2QcF&d)fw&j01AhPS)S13!g94>)(9zt|Ks>ia3rHDCyhj|1&`;KPsTi0ZLW^j>RF<ivFI`KKrbqC4Kpdy$$(bw7;{l)4eYM3(A7jaxp|4<p?@l{Ux-0k%A+U(aXJ);q#?Z}>!Y^Q$p|y0e}urWD7p-!9nA&maj??E*Xcx%@l??;?AnSA+2i&KU(zk3dqI>?8&5fCpjFjm9+_#<it!M@{>@Zjza}<-yO$|UlCoZhrA=)cz#?q^Htkpm6E737UMV1R+2js05_9a>5s{6yEbqk{=@EJ#e#*DT)Nru28SkmAvE7OW6J_c*^wXP1%r#Dju?#VY$9>BXOU;{`#wl11^NJ;WI4aPa=X`No2^>qrW`^@BG_uU?s#^o{fBL6QX}FXu646h-T{92W9iTkQg9lG@Gc3CSGxc6@)MsSmS`Ejlw~mf$QEXXTwyOA%pEKAcxwhk55a3)cs;5K1MtK{IFm7!iVmXUxJ$wVh)133;JKk?byhs-7a=boAtB+W}LvZ5ps>3Os+6wDk3vm%#D<{UA?2KHHEu-1&M`AB`z&fnBkI=txD}Q{sItgSmR{aDXT^4RP1yFN;3ZApW;0~6Bxc8N%#jpsQ&6P4sml#XuOj`Xdqko)X*4VSmNh-SW0o`OY)(MwYQ!7vlXAZ1557vO1ZZWV&KTL|<Bw%pUr*lV!)HDbw%J<OzkH%<F_X7XWQ8x@wt?%s?OMSiCUKTQpT7eY{OmtAtnRHEqPk>A=)fQKVgo!SOA;DtRFsNz40@{bmQvxKhI($u}gcgMPQz!VcYO?1_Hj_Mj&{=;)M(x2E*OT!A?<z*S<tVqGRP_1Gi*Qk10RzlOwI{X*5P@zAsdmz`@Y{r%L()+fgvM!v2DuvWT<&Olbkp21TjqcX|IcMysRhe~e5J)sfcP-{btOl~^6^fAQ1rtxcbJCb4-Elj?1-DMY>NbB+ng|hIlS>{f>4PAV(R(^W`#2caj4<*uqMir5%3L~L(h<7a_yEpamI~6q>hSMd6nnsJ=m&pZh&5AcWh@s3VHNgD`ND+0CuU~<6;^i0z8BO2A*9jFp+bBNycXcFls!{ShnKGM5(73AJR_|H(Vz|q)akRk|^Z!3VUHd4g~{F08ao>0Q!2{aW2gp#eR<-)jwTp$rs4T=A2OcmU+^sQm2O<;l2r5<nBvi?!p0F_Egnwh7PyslrikN$1W2m^J4QPr=#_ZGkU;sDjdYahmsW@0}3b_2Z<n4L8v5DCQl*ALHPOnLZ4c4`Of_wKfEZ;=7dk3cWA<Oj8Nq}WcC<c-^;FPGL}n{m-@-J?48=GS~;~p|HF^}Am=?0D-WI7Hf_@tCPNi_9?(T0gxDo?;bp9%bNp^fvFcQ5fVs4cpZ+DkTU_2NMeLc^UY>7IqrxZcamFEeCza5r!x%vGseuLtif?ugy8g<k*v|tI%B?S2OVhp3ya%8MFk{gXuJqORdL9IEL~F6I$09TR;S))4l9Q|=$UD{k?keF&Mj}!I5;C%FW|n2G<<XA>hN-Fs#>P~bD3LyWieA};x!K{g6NSULgRDME+X1tnA#(97EJ{Tr3P}ht0|i1N6U+oMk|ar`1HmSsB#`@K?Gu}50nYPf5v9Aqv!bwAi-!t`hKAH4U0*8=rRz(_D&oY`DQ6%VB4RcR>Xb}`JoPV9;jY464VCSi99+cpf8pNZHM2*o1bB9gU)=)Yth~sK^Kb~dIVy=^$LQaI7wI`c2hjEI5pP1eS3USZUlV0p0rhCv@~XgH^U<PKR+M3y?Rvu4$g3YYC?qusGeN&5bL?|2t%x&Rl&T-*7{x5X%9?R*eVq`aA*(zT2wm+4xLp`7OX5s;NbOWYM_%4A<)m1ERRjxnxCVliR^Qe6P4SSi-J>{rLYa&=3OEXa%1|(@TgO4I>sR@stZb$zYzJ}_*|R{_Sd%zFpN1@a|1-xJ84x28TpyRjFL?zx7|CC@Wty4D4SPQ14OcQxkcV8_j{`|CLsPn91a?I31#jVz5yG<Q;ZPD1SS|2*)}&;mCRmBI^zlHBWz3II=_bSO(6PmF1~!6@{2_67MAYs9!EjN}kLbxQ6FIibc+D`d#+nF?k^rh!;8-H6>)b=t8r+jq!2l?iO%1F7tL++MGJUn2*GlGQsM<#~S4y^QABW4$5~<!1hxBWT>XF?33Awe#g!O5O!<$)D5I!|w=6px}gBtAF)QX{tDzHG(o6PE(jjk5%QhC}(o!%j}GiM^T0LOR*a?Avk{N1q)<8{~5tz!$3_QQ3k1yzt`o$OZa$T7ZeBZ$l}p9mQUiX%WqZ@>LOY6l-Gs1@?M8WpMymb(nA^U$PoD#CNJJ`xy~v_}JBzjW}nlE}ZYyf`x~le_j*v^4L9_hG3**FLbIX&}-3(pDjZ+<?06xUnpho~{1`o`PZr0d;Y~FcF`cfVt{ZX~mw@N>pFnE8ofgmZeoIXDd6VH98tu3(>NVPiDTCN}E@Z+br=6cBj6EeoD7gq5Tk(eH@;mU!h~!*gSFtM%>{V%){n9E}I+WOMP74O8m&6S0CxHPLUgi>Nz@n1k($2s=QX4e^z88P(xYrgZva`FIchN_Mp!hx~MiXw)@1wcl&rU0#+fqM>JmJG^E=&Sd~w|MuI3gJsHwc((;#yeH~?3@=-^i5mYnj3tCq+qp!P|IdX}Rlk@{uoK77bZXG3^N*ZhnKr}HJN6mY28*1yh4wR?MZ9K^VFiZ8l>YsRRv0MZ<g{xMWbST2sgJ<)wd4ls){5m1;N2B*I;}1<4%Kx%%^AuOaZO!KE6jp5mSn;LQItLH2TRq^7nK~LB(&(w0@-I=QXpijIR3c1p1Fd#XPDGXNTMrFR3XnvxFt&*w^q6-k$e%UkuNDS~l)r&rX(E&wnKB3SN;x>pTQIxsV=_AMKTao3L~#?HZ`jVTEZ1YwItiO!pO?v8$Z!6{D!iz6aGc6DVgzKELl4kUc+?nhRD@>|^r%SA+9>}AAM7L3wtl)`6SEuv_d{)Z8-)n-;o&kinCX@7ZIFiS=w!n(VL#UKKY6afbDPvA{ipC%ZmMGjy>A$Z>s!e)$}m<v%zlZgW>pcLF40c2^Xp%3bLxGfcxs{Bxfg)6S9(@gatMrw)<GD9Q8@;?<q8*@+}_7v&~lZ2#i&ruKYmWbTdZ-vE4UMJ)g7AZShv|LYP7@cYJnUm6x)8z0KJZjnO`xj%Ys7iGoAi)1!1$?WFN?K<+|ITUaCN-P>eyBMaP9g^w6qOi1wi8flKYv2uz3Ox*7}m2dIn@NV<K=zvDO14+dw=C%1s<&@{>qCT&v|!(@w~zTwvn2aA($fp0L$(!!3J?tH-!M({nuOTGo7Z$5Rkx+7K!3d@~>=~c9(J8bw1A`uU!2c+c$2qNks)QUR2s1KK%6$Q*|m+E@y`(rF%Ez)^JRlqsp9S_iWmp;`-tWZAa4DY}cw;Hj~4+Ut*5-mVK3lO<*=u<U8zRJ)|k!k{l!4D^xz&OH7S#sPlq~V4^FzLx^;^sxUTWa9+^AZ{L&Qx{EoK07ThKf3+v<=0hbgydo-$bn7XR-x(8_>9ANt>8S$Zl~I-eB7i7Rbl5jr~(Tc}QV3_!|o2Y&1Hw%<7C{I|siU1$Gjw?6zDtJ$HryH0vVsTbsbE%AuDo5onOl2A%5B=?Jq8f^@p5xE;Rj?l2%m`tDq(fE|V>id$vGUbpB{CUYG|8^;rF7$UBx{7*u!toAZSQ%n5r=6Exp??vs-W%&@zK#QjkZPQ`HZ2PWrR!ISRKsIvz<0O)d2<B|8xa0U*Xgdh>+Q1IeMxq^{7%)3WA{{ABJYHR8%yhKh?ePo$DThMMBhbcjv!9{!BHG`VTu=bZp~E2M4-8dCfbT^4cb=rjFSn7X2XavRqk=HYYd*mJ`P7G<v1jlbpI8J8eYU`-o@VRn5gZI*r_YWs*PvT?eM#X7chm4I50v3aENLdJ$EznB%cqza!dad)L}?LXmJjo(9-z>vSiI%AW*dZkS8Dlem^w<M;?60F*@hN8kZE{F%23Buj+%Uf@-NP;<cQwBOSq|3{LN3=r-9VusIq!F(MkB`$b1yuDX3#_M{RH$lDJ$So1d4dc5?(~%<^~ie*+-#q?zR}0m3*L?L|?wc~vJ-!FAibBB%&XP}T*xN!uh!#F}emYY-iZIt<KMFRyTLE*3)vKMlZGq?!xG!ehnn1|VL$&+99elh0>Xi?6;INnhN?fxc*)nw>|>`F<GSGMYo_|6G{SLak9L8Y<E5Uu!fTlz^4(w*E5IlgmSCZ0NA{HD>C^Cy^z;C|T!N1l%$0^Qht-FYUnRcu{=M=9#<Mtl0ROv3VVAL{gv(K5W>&SK{~((OT1o#5+T>6?jHc9qiL!0MoJJV8Cd|)Ni6)4M%{wVp>z&s|c#wlK$M{OOZ3h+*Gh&)v|6P;_ZgE(l-znF9I<Ywc+sY7SH{kOVP5&l0}L_t2YWQuq=x?#w4!!t0OVPwgS1{pp7UYQUhD1#;NOS@Q^tBI%ukjUj#4S%QWSO+h9@dcuT6l=H5#-;0-1$yLP~^>B=GmQ52On8(joM#$%OcSP{l+$xfUR*e#iGA@1%NZ{-vZu@Ot}2U_hWBjfPP23q*pIrZIH&{s}DrhY&-h#i`WQFed}UUQ2+;gP}(Yb(!NG9G|1woXqE*$HV=2d|o~1}<BLi5+DUP5L+@S9vpi;$6D{!!cMt+)~c)CjY<bj(U;i{ecF7KMq;WGK)?UDxz8k#3d5pvS~)jq1g7Y{<CXDZu~-sJko<&X5-=mUkn2vfe*v7yNRkP{x+~Bcg>d*?7u7l&`f2<NLl#yhHuHFJ5~aEuZ8r=+BMTZ-2Y;?#R9Jka+X=mA5T~YNf^`@iE5OvZU;B@f-=C_CMBQwEbNPax6hbh8w!nG9a;YwJ#!cAlHJJNRYQ-XLKDI_M`i(*?g}vv1iPJ&q>>_eAoV3rjwCa+KnY!T%8L?g650(#<PBcNg&msgHIknenB-5H^JNLgkZ}F+-uwd&!Es_;`(2s~^<C4aEsIA92sbEccJB16fB1Uq3KSQlla)WSA_i%Us+7_&rR%oanmlQOa>6s|@NRMpGF2tP&{W654<M116rkGpre>G6F>Y%<6*UPXW)G!jiQ9Ss5a6s7@Vhm`mnq+QPa8lkfr!@|yjNX*YF`V}#@<7XJd0D)JhltiR7oJ}>BbpubJuxlmtw=UX`KXY+SVgAbx^rY*4+kC3$jF@dHO?V933BZIsn?kHdnV);+a@lJ6tyFNx2Dx1==TeuT4WJV;+@RwroP*3cTwRnY4Yk(z;NMPvH@;lr=}cP3j*H+YfRtL^FFLa6Ic^j;s;m+WQ5PeTVp9ER$!7f{rY4#%tvd_Qq1uhL2J^Qc~$i=hC4-k*%&(9BYek`WV7ifn<AYz?jBoQ9@C0UguS{l``g)U;9tC)I*Z@{Q@@FsJnfD&fkVd=U;)U$5qrBvQr{JqEv<*r89z;+}9ZmKi&tlt1^V206KY@3cj!iq}t2yDM<JT%nPVdIK!Q;7s6MT3D|<u_KnLze$q_m=mmbeUn{s2?jdFc{<>x{KLdaO1h5tt<ri8~(<*Om8k&=$hDK55KF{|;5KRh|ARtE2LvxzFfO>1{-*8E!L_6_%6`%MW%o8@>I6@JuKdV6x*P2;L&(fNBe^~yO?bNJsL7<ADiig<@JL3!%K}5NFDXhN}wxh_wkoMMQL9&WIj?fOOfUiLwIYuFAsse!oWV-b9cQiq=Sh59~ou<t>QKW-P<z&Fns7)l%3fg2*-5>Oa2AQDDRnDzTwggkO#rHV5wpOIwcyeEPjj$=QEcY*MBjq-(MDd+v(cl`(^4>EmYw<{lM9Sh_IaUMrSMDU`+dPkPosmPXIWReE_{Q>4wEwrDF}D4?8V7y^4a~$3>><P?)=4Gh<vL59h;k4Tt-)fUy@`;`@R_*ePmH-Ji@r#cv<vq+OK4BsRS2B&Cd27ko34o!M9{IAW5-_Ex-i8M?;z0({pJSfUj_f0GmU*|OFh*<HicJe@sb3D<s_gjNzMY)AVN&cLV`+OHnVHk?^mfW&UzdnHi3?I-jIykA0U{<w3l**6!`QU&h=ApWJP2n!cfJAkumw30R9*bIkpZh;r#4?r;Ho_bPgDflzFTnM1(9QEmw>lSFFcHjIQ^iqoQ<#-1<yV<->B4Fjvfaw0wLYkGDdzpUr<jlAj}RP~0ZxY*~v8EZV&GkI00^lWN%7M(h!GV-u+C@VMy-fu_>J`e?cKv#oJz#he2|*K9tNd+i`OrY16+Bi&%^AnS4fF5TK63_YBB7^gn*07_nBUpWi6VCM*I?*7J<6-CsyUiJmvFrO}YMv#$1zc3cVM*V<JrD$lN7uA&$4j0eMfn>{ivcVTew@o!@RtHiBk><(xMV{@T&bF@L1)~jT(DLeN$cb&?(N^wT+?UbD2bviLv>0uuD(K@kC=YrZzGv5OoSk0|#T%Y3`z<3!ysc+dg+Iz{nz2V9Obo8bJhtvo0%F5oAkv3;c3{}BJb4df;sXk}tRhO_kZL+G%s>d^$#K(nkYph8?&9TFlGFde=;y#mWq1S^anYf0s7$!o9X6~x9Eb|tc<#d>>}1O=Ws)fq**iCJ%W!K3Gt5E^zd-^b0t^D(w6|ZUG=fS-YCkbdzTA`O?PG0j^mmKhd)|8Gww{7lh=>V*kJa)%9uoR=T<GK6r*^8%RK&PsStomuy#vu3hJ)o`g_$RTccB=TFVatNXEKt52r)A)WStgE!Q)VEM}CSJmo@P`?0XjzVm``PT1g?}Fv9M>(BK67PZ*dOk`ogwJj`Uk!NZHc@X7qL3{KEM!DcEvT#)TdwYcy=MB$<V$_glCwzFc!gBOm%3mq1(UF%0>s+~^f=q12x$3+Ot@lE+9U|8|NWcCs#x=xFiZE6D-veROMnHpf8hY{wRSs4^E9n0GdwY(J+w(EkqxTwGe7}=Ymn>ULLCNoi@vm1E(RxT>G;;=6n4G#kkc2~H(?NDyk_GK$GrS|AI$x84nT`UJQuy~QZeR(XM#oHL_sdCM!MhfaeBk60%t%G{J%nFlcy7Z|*w+#*x5RIL|p)uq8#(PK&Ed>-eqATfe?WG2LOb(wJTS(Lqqc$h)$cPTWEHImPxK9|kj_(ckh?~YS>Bi>aDQ3oQ+qOY9jgf{_Dq*4z@5&jGJ0`ydM+ex0I^_*!4<^l!Eif!jNJvZ*yo_dQsMzJn?N33AF)`I{UbV-(6Ijq*MTbD;iE4Yp(l2IdvMMKR6sjH-jBYH&+DPqU*(5AA9+0=)(SBApor!^r^hl%*F2@3CU}u}?7_^%MnWOh;L`Ndj`e|D>;@Q+IlQfgq$n_aEf^nd=QX6r)3<Nt{(0Yb-9@};Dv-&Fm%}KG|t46d|P3hhWR4cUP?{XW+RVA3Qm9ti6AR;QQdiK#PB>EN7B`Dge+OD2UQ+gsA=wT0+b*ah$F+%++#_seAD~W6*WQAnaNcGuABAp;Sk$`=j)IFVSRj&?anFxhcPqurnZp8@cAjg3`P;yS{N)Wf)w#tdSKq@DdQ)i{>TB=Mslvh<d8jVU>icBS?z7r8k6;%kWl-*icWS5G*vxWb`&K7c@k*>9_cHO6YsZpsb;owu~r1H$|b)|!dV16p8JF{H=<|$povp`EVoIv)ZTiZw-)w-)v8RJzFBpQT7Q03*B;K5T-Y2ayFG7%AOMHXU=kX-e{@-kYU#u$0163bhuBt#uo07*!tgJS@cMwhZ6o=cw^<E$gk*?ejT075=p%Lk>wEjRVNVI-v!$c~!!D(@8DC?^7hKxu5c`)5v5y)^psl0IFxC6GjEz45dl$HGDyk<8#dbs#j4WfTG75jl1*n6*ixzX_Q)3XQU4mzmFcT9K(ys=dJ4q#dcnhvA3<=G$d9ZEsCZ?A^Z|!$8IdOgQ_Sy#6wAa(9&3`Lfy4=ePk1@;4R+W?W27<BlsVE_%ie^*QrqUYpp-$_T~pCS>S<wG$nf(2+B0o&ok3aQ`MH({Is;6*Pqo#;KnG;YFOYMdw=(A;M)vp$qo8_A;Fk+`V^}>B@f>)2Ig5N@m=;Nnk-W-&{qBZ4g2$Wd|IPs}?c;c5Ow28cE6QrUeRBwu#}HSk$B|A0!U=FU7c4&F)xnzXs=j^p_KsCY(xz1w{2}LLD|s4&6!Pt6l>&=I{Ix#DTrMP&-pY4O#8_syHV1%QqKlA=TD<i!x5?*tWm1LRUmYPpAKXZ2#bKG;vo72U6^byw7(LlO_64b%ZJhI-shmC`5<ytW;OGs%lkRmSfrNFhEX_t^|S~LhJ)Qt3r5U?Y=FQN}GzM_0o2!o@mb)-%AxE#Unk1<IjcMt}&$z%xz(e*0UD<IdD-XANu1-{chLXzkF77!%PTlrZ)XldJes5NeM<TA90yn#38$N(I~SEf%+ZWWxf0_3pKmx<ZQB{5ZJIB5fCS@0sG#r$w_x=EhW~!4xf6j+(ux^f9g%;%F>%CEZhR1)k^P_MbAE+Qs}MGcR8|1vSmxhD52!oribmCHNsQ^TGO_5*$0{yu5@kUus@R~_5#mwT#03&Xq*B^5RPDr0HXuob5{-A*^FY1--LQ#^X$4sftqTGYDk3fUghM$mM1rc{7?Zk^qE%@A|VQtlw=zc)fNm0U8<%ttD-8ZZ)O=?3PuWKZcRw^u^d+|&5}y>bb_S)&|#XoyC6U*24yTegq4&jCnwt#J=#X|u5e2y9Y&*SO`l!3+!!-k73HK}qtGZmtQhR-u}C~MoKVe3ObUJp01^Vk<0gQ`&kwR8Kw3D?ZV!n(dr~g;)*8=;^W7tts-EpVI;AnSl}Ohjl2Xlo=-3L=h3}137Dvf0d4nP!p>d<`^!d@De)!ycbm)dJTXxQz4<S}P?;joH_4zOXk%hdP4oRBBt(PZ8`oyKAeaW+BZa%`Q+KRJ4s`}U=ZR-9jnQNK}E@0vBtirySa_4T~O)(MgXN-?F&-WzizAmZcN#%xm{6{&AM<S6nPVE6r0JCyVw(O<_9`(rn`@$XlTjM<Etk&h6bJOm=0{O51nWfutK<IzH+)Vx{DM!E9H@W@*eQmo@h|y0R_ukvPJEpAI2su-!6Z2X2)A%ns{m-9XWta?od>=q?gGU(Oc?JtYrj+c^=RZ@|)NZww?i^)ToJgZ-4Rz2*KsdQ$hcXV#%Ou69M*U^2stxS8?$ILz=Z*+T`Td(pk*Woee7ciJlmvgbTKU^+{uy(`Wi9=Gm$4`J@%^HHb*A{5TJq@<GpLwf(h}5oV5a<(YF2CuCnaH0!ODU@9n@_(o&4JT4ldPuuY9fFT|(OP*L_KHeLH{tZc(;jRUx#n>;wF(CkKETIgoB&?`76H#&Jdm0IOH`I%g&A631T3Zt{Glm9iBWH{Xe&Pz~QTaDBe&fUOazbUIgW00M(B01y%mM<g<lOe7Lx97Y6x1ObWC$rFS{fiogcAr%CTH3X3%7yuXm5Fh}_TF5(d4euiR4Kc;Bs`OdYLqmsYePgkmg^B6vFh-dFWSS~_2)z_W%;^ZOU~fE7Md->&=*eFnVrI;8kAzQzbrP|}ECHI-yFxD>BDgi4QSxhCWm{9<{wN<5`l{uj>Tin6#yqvm4B4tCc=miCum;xU4QqqQo|}vCdLM~sCCS`H0Ss|*6&ziv6%<IkL>~6ZNILg=x{7njV3T`)Lit4c;6%rP25cTYtvQFW@8wZeRkiqrOFuWySBs@sCzqN^dnDE9*<b%Aci;##r|A_6OagRFI6aaNIl^J|`mSFG(rkYrJO!Yq(FQDY*a}3KZ{if~&(*;tAH0=8B%G`fIQGUbsM3ZEzSR-ThN}N@<%X9B<%tWi&5cGYMF)y4#@(eGzLOG<`30P+4x?J}_!JA>`x*>O@v6`-L-UN5wh*s62sWFc+YjqDJN?nLHUQa`IvQJK$MvvXzIzaKOqUw6{uG=E9IK!Er+w^6OL4E`A%yf$IFj1Vls)JV>vb0>Kml@10v{paUt<SRFWf3$TBzG=^>+2wf`oDiKq9oBXu@7%RQ)qyC5zo3(OyM(9O%MB@VT*b=P_#Gu_o<qnrbv;X|x1xIfN?U%Nb<^#OQ>Kia_J!9e98(X{W*}m_^vzr|7%d9H>EY-v>)G3aa8(N;c|xogExI+taS|tzobd?!+Z))w*><!`_@BN_8m7*h(itSwN+ErQjrn;q7QjPC5iH3&a&yKA+(w<$qd}jJ#PHC;Li*<L1^vhMm6i7y@b(_j~6!5wMz<y`WM|HW9tHr+nYofsEAZEzYEysB;RzHrkCFgC{i?(6vBq0XdDjyjkc-QCPGv%SU?Fv1D&;_XjzTkPxX22t_Bd-DtF(ky0<_L%!xi=pIc0T6vc*(DWIg5aG`<P}xujyIoOeyY@D?$Hg#keWk=;S?|Zyo&B8AzfmcQ6e<KuwyRlKJ{=GY&!iIm-47}wp6_IH&zMK}=KF0QjPy<M-s{I8nphT>hFySCsz*raWD?C=UB?BQL#k$ePE|I)U+YWPQdDIaz?<mPxYU|jC;H3t9Vr>?Q-4raPV@^<A5ax!0zOBkE%A7I!OxSKYCW3@iGu~K^qeTqyAn@1lb6=d=YyR637Uz$aG;W8m43!2g2M445>JaEns3HtJed-GdO=V!RfOY}{e12q1+-w7dzK?38k3qyp|C^LV9*mA_+cRzx>~^29O#FI@ZRce_Kki1<psNbUkoOp(^LYr0oEGe%0ln^6O&I?iOg-N9g8lLV|jj76~c_cmsobsD3JWR`raHNBybXaE?%!2@<XjLF-)Lq;veaSvHMApGewT6xYF~_4g_aEE)pjR;bU5)mey4lZm6GTP7{gup#26@xC;1+LDUXU?G#DnaQK+9-LJ(m6T=_p-baXeT;$J+-~nqf`i;^A`ZP19eudHknqQ%^htJ_ybM?xOi6ePfrZ;?Kb$u5d-Gwxl%Ma}Bf#BlJ!++dEzoVtBOxN9dTtx#O-}j8jwrO71ktS0qGiX7NOx+o1y4uO!JZ8C+Z=&L9!NEvrO-Cyth{Aw(?Y)H6_Z&7?MQgbb@1^SudayD$fMVVD6y|HK8meAKoGZ65Z%wcvT-$NbEsNPsDx1U=6*(TKL!_P^*Du&CPuJlx;PbX(5m){b2*-R*!g+l$16Z_hz@ifRMV(3<JbaWOHGJx!$J&1rl|e2F0I?GCY5zrUcbZL@2U@iXE1k=ONr!c;?i)r`q6U=lorCcpQ+in6WaC~`M8oqfxfKtenTr$(&XL?*t^jDC`1tDvS6h?Ym_lgxssq@;R3?L9Ed6Kfg#ox<F7}Q2={vLVTun3{n?)hGiOHI7ih_Fx3YZ64a7c2*Y>~M*vTXQniPQ~3r@627)QOIUh-SRo#WRBL^TU)0qw@(Zob0`5R#>q$g)Nk*fkWl|F{0ebU&f7z0XpbBI1W~BJ(}bJ8OO}mvN^d>g;0k6I-SXH_QZMLsxDxLq52^8ir7nZJH5CX*72`sY~*UFzXzP@SQ3rCwN7UqE6g+_7u9E-$W~A8mZF8u1)P`B2*Oe^6GAg&P8EUM7%1I%N${nEE^<~ks!_oRThDrmeU}g-6+VIj?=PM@zMoMrUyMX~<xV`99>?!giKh&nK$JI9hE2QI@I^s66mN|Ka7b`H@LV~NdQ!vk6)Bz_e-?bsF$DmzpXW+p*4&8yCI*7q?<x`DUG+=)q~s7_3$ZMp;WE`SU9sT2Sc$7H6a)`X>fj_GK<EMTp+hjiX}hXlYk}7kWi2m#CSb7HgWJ6%J5zzXDQCb-v}9(F{h{}3Leyh4z3bctS)gm=2}_{>%zZ!@1fD<0GrwNAs>s*q<ljr)n~21CA3k&28r$vK?%c*M_hSJGZWxAi+omtuJ9N^g!F_^{XeV5E?T0%3`lGBh%HF+wf&Z|n9Q}QoBpmYd!3yxgXN$A)jJVJ6b=(cQ?64{wHp&4yU+!+nri6%`d!c@+V{0l43lMC1u1Q%yd6W2;Fd<#aJuyznDXtmfQjUb^Bw;cA3WjoyC!;o@n7r5Fy`e~H_!YDxZG`#j8Ewrrp~zU4<e*&R^l*Jh0bPY3*O0SjmhU=S?<~gvSl}JKX1R(Zm#@&;3xyvBW8}$?l?5KC@kjhz@@F)PW%AjGw9l9XK(tq8FR3rnwKw0`cLoF)<*fYg;$^<EZyRnI%=IER<aF#oBvYY*mJ7=i_h9q(z^4^Z9If@kV>}@|bav5ffwTLvW*y;~E3;u&qX9ul1?-c?x$D*Sz-ep2jqsjOdyD?Mc^w~aJ{lztSY!=>%{S<SbF+5dbF5resqrD)D%yfRlp-gsn#RRX<nOqAyeX5XT%mAofoG%7#$`cMlkf1uvPTCbJNa(;=)R#euZY!r9wLmx+>X1N+&0)U43m^vly`w~mEpZOH~<6W30vfDUm(tmeup1nfss{AiQAEnqzRPTia0VG7q6d@dGtFW$c{|adCbM?RVB9O)SDXquOw=<A;y5qZNNEh$d;DJ4Z5{Fpg)Ku==tpRkZE*F1ro0l$bz-I8j{HvXRsMAbvrjL@P?(SxTv)wQ~abk^ZAK}fcmjsz3|LVJfB2%CQkGSlfvPn3$D$8b@05ud;x^Dq43H!EJ35vR*^JBbUs{(LUIgdGnR3RvqFNnO#!CsQd+j2Iv}6?iy~q~Lns2Q%r~nd(-f2>8n~$+k-oGk18-myih^0+fBTh!lf#JS^|N7){lAS&bH%4BK4k*S#EGr3ho1$8Ns+^%(|60!-$d?5+r7y#H=9dOC8yQg9+CW&17R+ZTC%ChhKoN=3E81SMA6(3(n938-tp!4CW_Jo-&?yPN0F!Wv7p|e`#w-I!sUo~in4~<#IOHo5F&O`H|Oxq*V17u`B_SNNFHX?#tBEb-F+O}ub~`G<nMsWB=$yUFtTCtONz@?DAk4fTjcJ;{QXcQqZ!;>HnV5(68>cN1(AOv2<4x%uV%ZW!j8DL{DPJ0tuto?mCdNvWf4jBAUFf|5)uTQ=8AGQ(uRGIQ%;B_8aa3854w7VElNFfYJj~f)X5G7SCH6DiG-L<6M@Y-oS~UfSJms3@BiZ7qKm2^kf4D+6&$i4YdX}C83>^V=vi+bhYbBZ4;0IiU%C=MwZ(+pRkKFUSInBg2_?_;FU)(CeCLGD{SCO*n)OyXkkI<(G4PrF<e}EfuIwH8%RCd1%)Nj_L+oD?IX<H-1ZHIDQ5Z5>%l(gd;xDul?$qSY<c~EjP~};8NrFfFA+=x&KcR#^;c?+#BqWY(QsQD~{3I=^yn?MmKHS!sXd5P?pHLMCyXrSy;jbocQcHi7ni1k?R3_~l<>f~!HCV;ey|H!nzvk)0>+D9!@n62ETKbjlmH^GgL@Rh@iF=@SFz>XCV?Dz{lmY%7Kx8Ly<~_&AG{dJG^s)?`xc{&k)OQyknS*?q=NDD-<R#78%7B#*f>%b?BoRn-@)%5WLI}O%{uJLeJ+0*i_{=le$c8JrZ{_WIh=1`S5|eHptT2CCRzU(7Pljkn(d6>2>=d-k4mOHZvFeQpL=k|^Y}cE$ZCK#P>Q3Aa3?wlbiQ8eA)*a%TW^=BPs_;h<9}%Hq(EH2$P34iP_ybfN)WHS;gtCMugqy}C$jRFEaq*LE>=E||t=2DC*kUvjc~JdiACz2--f9{Y-%n7+e5+ciP2xRbOO5Zz3fPt<97x7Fkbi>TvBHb-A~6v?;5>rTZpr9w3l9&A36KJm98dw!5WPls_tL=SNG>^&Df9Nr_jZFATFoWu{IRIXoTl0&smwB*!WVHDEs$A-<lh0ZH-0LT!m+WjlU^aq0BrOAFS6ZxSctyD;k}eUrSe4IS=i<lnXotuyMy)RnT9m@5sQ-ok*?BM00mZ#wy+Dib81P8LJQ+iUCXtH>YN>ZZ`g5c5)FweVZty^WD5*p`3DD_|0!xNAYD~B5KGB>?Ud!z!vge^0O3p#j8bru;h)ft{R%9`iiEsLS+6pJI`hbM0h%5;Lw{5j_iaUC2XB`4z<rY#!~P4d68h1q#inW4JEN&c?f<(b=U0CHjUm3Y0aNT~B%`3*2@N1R#H;`R{X@t)2X3?pBl^WZ2PQAAiG%*`1p#tV?y(9daJT{5Y{r(#*o2N=)xsL!vrY`yD~Q5}gw0;|tzUi3{u$9wiY&-D=ZjVfHTi_4aunY2p9YO~YVT@Q%V!H1bGSLYm2GfHmum{eiK%oW`W;_6uzJr+2*9PzAk4hJ^#hX5PvV_=1@IhPh#JI3@}GHK$6C$l2hrbL6-2IaZQrCH=-4o7hCI50h|E|h${2S=t=C+T2q6~VDnC-Liwq)E@Gt*TK(Pv<`;rA+mDl}b%jg2HPRV8TJD~hx53@5cff>1#MFArrQ_nG0HShfyl4rgh=&s=kVNwpO=YuBptj->cEs=6g-4H9OK*>|SsrAy$s1=a}OqEB*ACVMyPx#O3+J%t2li9EwC;gfbNQ(*;NuvMi9*m?45XGeX-80WBN9>RywG`t&qN@s}Wf9IDwemzoPhBgvqKF|zc}3uKD>B9;A;vc_2B_^0#qVWZ-@6X6sh0|f^8>}w9&Rr9*hJ=+`H#G5&37e0dWg%_H^$}&)Q}7Ca}ZGB8rggRD01Mp14$=%e3XiynU^G;F2MvAjM&21gv9{d+BA~8r^Xt;1i8?Zjs<2~OzaiM<cw0BNMd;&30o8~fVU|}`YjCVyE`DmaUl1~k4VdF)-i3|k$he<T`hqJ=w*S_odA0ulx%AwvbgZ3+Dkb#{JU*v4@i22)&&zicV}&Dy>a}mEf9`saI3g_l7FS3dTczj8VCudVgv=VnGRnhRU<ljUl6DOw-^`YCVz2EenR5ehcl|YWUPWjUKpqXT8p6!{^$QPO%KC+8O4jOtAKMuKrkrV^)Zr<51|}c$fdX~wct*4Khk+Ub_M>Tz03WT696;AlZ;fd3}~LH`V>deL0c!G{tRkbj@<Ykj4A<h3wR$8xT!|A2MrQ&ZLFRrZ9RacVXY`=ykb@w)tUpW$Ao-c^Bxuux%c=bu#&DsI|r;HZ75i%tU`cds}|V<LK&w$f+;eijfbZHWWV7C*&ltKJ)(saM^VB*jS<__L+fcvFM>D|giVaVfD(rP9{O)duKl1)9+R-f6dbQAl0_yO!@YV;xq$pZtH2W>f0kE<DBu4+fQS@>%ebEMc>5G+pO`mz*uO6>+7J-^o?PEDyc=*QVHu60JJiZ!>YDfhyVc9)>Znn_Lnic1rUzjA44o@8w;h%dh7TnAiZl%lR9PY=bwWB7Sfi6Xr4C%ZWKP!oJ~Ke)<zVaXMwEw6VV=c7-q~1#u|QVyn0iQyW3;q72z5Z-*h~7M^~u$NU9Bw7B9q-+Nj$-eCfAT<1FB(IG^r0DC}cR_c*oQHyK1v>3yAw%!|el@tlElij}92`oMJ#kaM&U3_yQpOr#clkNu>?Vy7@6ypL3+0OvkO{d}i)Yvn1ISgjgJ`8~8A~e60m{IP<2qQ!B9l*FNNVD~41n)dB9WAp)`h$iazM9`PwJ-zuPx7Ea=H+)IXf{AP;t<e?vt386(Y3wfiyDMVI5hXPhg^R3;IP)ZDng{$)ECD*73JUU)Dqn)jRYPZhCk*RMMKL5q{DJ6wb|I;B)K71>L3}3dg94WSuEWlYV_(q0AYRl>MSmwE2aOFUNfKOM8B@A_gSRtsON!Nw{_}>qJs<uK)qcyGkL=S&f1h)3yUlpwfVCleb1ZU6IeFY`PoDc6qfrY5iW68^)5MgO4-XI(ihvue-l?&Vc;?4=?Qn5Rc*#Oq<7;Lm}DkpB*9MB?V^I_m8<4on@uHXXm|1~;HT!axsT@W~cHDt&D9j4(xp!keYQPR%g;i;b;&wZ8^HrpJ62*`gb5DA&}0kB5@AbOHh42v3taaIBwX&yVwRT(MOr4XHD^;wve#1b<c^ZZedhcG8+;u78@LI7g~{)S<xz@WLq_?xlP`W3X?HR&d@I5S7xDX=S6gdr;yFY=TUnq!RxwSSal^@`9G0@0HCL3B%$0kTf20U7ZroR`*9c?Df#ob#t5i07ao7)rHc3BN(|a&*&uA>2$F0*9L~D@5@Q=*CRWyGNc-L}P&yB91P|rxGk)e*BqJ(kI`(^}!)cl)Lb`L%E2axywby(DgQ|^S32Y6G+UPJ&Ysb{_&k7REL&p1r^-21KNNXM?Z|ZFR{-PHRg+0ev#HP<8grtGTckER?vejG%aMF58bKscDb&zUVDLSBewk?#?J4X?Vz5^0IRPGz}#T}yNcU*RI{A$0m_VsO*Xu{cI=f|%K1k9Fbrz8*Wq4wB}8KOhf`k1gEEpj+%t?45(Fk8+s3Nw8MLt&D<MAV6r`BhAc+JgObL@`)227ocLz}Z3O3?&u%$7#s<qOMu0*3?!If~X%#EQLB*!?eaVdR)R0=~haxBc*4@UUrk`WVO)A9WBpza-yzL^>=lb<7NyyQm!ve@74oQ*uy>LvMi#Y{7HL8)7zvC}5grVgdb5`2#>uxT+Q!S0r1Ynp^HEQzju%x%dAOGxB-9Y0^+)j<d#-<ke#4epaz?V;QP5=rJw$H?>>UBna^ssE41Iq{+s=XdQn;em4?a>5?w*Cy0Mg@JEq(WADMXiun8D&16$rv9}Edq6XiYCOU|!0X@Wl;JlE;#Q~-r~v1YoTtgd8l(9pWpYJT=>kCTnW=c-qpzps5#{+2eCC;;+6zO+U-0uOc3}GuD7qAd5bauvXpKsE_xK90l7*6(89WGG634-J1dv{83Dg{rT?1f*!aJcFB7U5sfy2UlH-$DF#+05C@)4FEd^g4QpNk&}`rsHig>^&=DWIUIh6+10Bq6l-nf5aL-xGW?2q@OUV$<;nAS^{MXP>2Ee?`VgG~NqbYG957GPfaB9o*gihZE)Js!(S(;y0ek6b5SzzDNx~H5Ix7tYgFg080JmSk{0sNr-iGTgJ8zW4)o$)Viqq47meIWI_F!i4Jc^DYkacYLj~WW@lrdQ}0@vY?&iiYT7kW$G+k!Kyb5f+r`(d*b-I=c@lp%spqPD>23E8HTEkf?z;ssMZWb^&J>dO5I$P{tcP$xLk^x(CuqdP`{36sTc7Iu1p<u$MRJW4)4;)rQ*B*G*S&Q>tBgLLcMxlb4UFAL%%@RXnOQ!I<<euW<Q^xJ>WUZ!<|k%0Xj)Qqd(<`8p_AjRiw|zku_|UL5;x@M9-o4bU={DSH083nuiyiusYy>+P~Cx=6ddETs-(vd{`L2Y*%=6MIODXw4~%O>aEvq#E+VELO}v-bf{E2itxKi2*SRepLn>vjQVjc1eGA0Ql}pNAr5sL27Y#{kAI;-*+ax?>KFeqd@T11_ds;~lK+)%-N5pejfP*u<F!U}D^PLg-zZ1q~H;=(`SD0P7je?^Fc@~omg{;M9s|AI&HQ-qcQnWPBDQLGZIi&0og_c6$K`cR&Y69*NsFCZ~lAeo4RzDtn+}^>2`7l5Q6qHi%t+ue}WUvZ9i{O3o*D<IKsOkB$AIl;8)VYE(<V&~BnZum=Ula7e<yMmk-x61PtmJ4PDvZ!S5I5m;LZL`ZNc}YzCNiV3WengSEjr0F%aNj7vk}<-dRxPRUKYRv=ZyhWWIPi<(tp%Q)_-Mj0?ezzF2tLu^jQ{xN~Mav6(<>?p76y-o!fm7_?)a#itt&#kNRt51Y)5YAv7dpqq(#zwod4yO)gQxqSX%AfL4444n?vad1O68nc-57G&u9i7$Xl3KNTHSg_g5b5&F1#21QL=?Iz)Besc<r;x+e1`6y>BZBRUAvH`vk4mT_<fZZR-fXx!?r06db2WAhv1Tc(GEv116*j!7)yprX(>R9V>dg5BuQi4>!b7Ta6$0-OkL%DwRkO41Gx8z2=8rvVZdu)I;1nP)+7xB#HQ7a&dlF4UXE$}*!8k1Z-#rOcf{>7f3#vg2XRQguKA43zR4w`$%oJ|E0^OXr0hgqCkuYYIZSQN|Ar@8~m@H+n@G(!nhAf8}y76T8Tufp^EaXry<qcU12+bO!~wXWR79jTLk;abM(pc9Wj{G%ikPv{BhAzw*qwc_P755qI9*SJ(Kb*Oh#Zl^(MpSDrO8QCMWOdONpyhKShluiT7BqpQ|<>8YxPe_jM5zSDNPOPJiQCn9|2uMw2_$;R_LGpb}I~I9oUS9kL?M)SxF&(+vF|Ln67vPJ0*rdp#jTP%Ki#Dzv{5P3i;Lu&5WC0E`7w*D4GJUhbYKmLS#-1f*hL)lEHwk2m(vLZ|V@qVrwI^B>0&IALf%&!{h*BNTgvbLfTQfB<z<P&V<~OytUKElNidrB(VpR8%dlxk}6{--jG&p;fhJjY49z+I#sE1IE><)UQ?^YVpP4J^!!O^lX#Mi%)h-FHV_?Dt0mQNp!hlD}wva4{w%^d{F-NEF>!Q3SJ$FP%Ox@iG<6pt-^Zoh_RRLYH^7@0=-I|W)JM!<$*AghdYwLYs>d4305smrW!k2R-sAH|;893s#6nfIbVk$oZjb5jFjMr`(*5f5bk0o+`je}Y^RzMupH#8{zs0Eo31U=QH@fe?z|f08BM3qY_>hc!<U^$)Ky)i<d9<DF$EUy(8>w(L44wQ6%Oap@es$viq}9Xial-~?Ox?`XNKQ$gXuCl8ZQb~yryIu4a^11K8>L12ItVv<A5-{gpSHmJJpwU@UXK)xG8wBrt#(m94XM_?%b$SDu4%AHFmnDm_~k?Pz%1^dL1+?5Hbia+1LUkj9UdFH-wZIkGMhqznxjAYfv<quL}rQ{8O4wp`mIAjTe&4d$gvqA+lh$=|IbawF(d;A8+agan&8Q5UxuUONJiK~Ix0rsFR+AL^x!#Fg`Pi(U(%#|`<)~HP}%WF_n3__xDwA^%Cf=-ThaiEz}0>f+IIf@vDRs0{)h5qxLCul9{<U;n5vyZG`7bxtdZ(aULjW#H0!EeDwFezP=p7W`!`C3utt$jl$2@EhC^%Wg3ft(>|eOBnFS{jTE>}HGOyOR5pr6t%L@gZiljp&0eIpFiOl$n}RFArvSY}cL`x#ca*<;zIt$eE|sHfdMSO`X2hh5Y<`nb?Md$-#t`VBph&4}d;7%y}9JeBn)F|CpjLD9zo`Ti%BYhj4i=4tdLZXtPs=M@0D3uSOc&0i;eSCzu~L590_Xaru#C+7?G7p5e0B7esmdoOiZdG<<;SGxq&JADNfpIGs-&fiJvC5j{6HjX?rHH_gMfGjhUo$YQUv`+*#vq1A0lYAoq~<9kkLrKsknT~YK+LP+XMITNp;efhJ%7)0JR)ep|nqudAX2Qlbns!m3_$Vgn!MTXBEas$-Cd)UIPL2W-mGL3%S^8T?mi<+Q5^ivekQKSw?uDhkF)Jo8uzNu)i)4S4gLXMo_!7#2_N4aUtO(S=6XO}zg+HyMkIdr8HfKMHZIBeup*oBBxO+zc>#Ti5m2qMEMDE78PRj}N*N#t$^h%euA6?`Zev@;QlK~vgc-`gv*6}HNPk>+ynND~kgx0WnV6P1*NXS9LAS&~QUkqpncj=SJdNeHOJsAgY4M+7Sv?o6&>#(yj<kh0%0iUGIGi_J+#pck<qCFI*t;J`pMhmQbq)rx|tUcHs|YYU^Y&ekLmTYm{yg7UZC*ZBIM=~^NoeFxPya-DoDg^k+<0S#MekmNzb7B)J~ovHNuFgxx^T%S-E<|0o_9xT!hK&1gkwTrDW<}$%op@pZZJLf-bNX^co8KjrA0)A>Zum;!|3&La{pH<!({ioVK4)==PiR8VsRvJ^x{qd!2<wbT16oBc;A*2+w!;1?IEK&i8lQHHEv78x|fKz&y%fB+2P!a(*p?TpT@+}}_N@##+aoZ&}2r%D7<eMP}+>!3r@^;iP?uMV)DAc-L^5yb@gto&nG|<^2J)M>N=Liz2+I6{7O-@*&sjj#^ewbqmp{%&FQ5*g2^xTzUmvl}f9*jesAD1a9^yGNIPWKK%x3)FfHw>_7OF3ZIc@w5WqFdXN?1o`)R=)=NqemoV2ow+`;ybr9o!yXH-oaU*u^=DMs}j_ijtga@mHQJBl{~VqEVS3E#H0|UxAGeqmLS5>xN>j#xupY`pnKp(c24_G3b-s^u3(Y^7ovZ1FA$~{ya)jCG7uaH+*<{?0~uSa(elQn-ya$m*>++t5BBFTWu-?9z!aG2k4TtAJL$C3ZFJB&FU340Q(OusIl|75#iW<A%wV#YA}4&$cGv||4I+McDJ2JQd!LAJh_KS4YAapyExU{zcDXdPR#nIpD9D`;uE;jMgv&`@<uc=9*18ZVJh#Oz*3=0w^y?XYe>KttP9%ty$^9f;_|DRjb=%8%53IJ#X{)REb9_!Y?Li->JHd<>%U5tOtn|;^M6a7)c+;VB-){v?Dqq0<rWspoJ;Udy5Z#?HDVdb+`F|EkNLnk}nnUH!&#LU`>=Bv}%R5%a_D8|noBn^t3m~E@kNgU!Bd&5f5T&k)E6b*G-AVC%BBJ*Jd2^jeaEgOLhynD?yhiR8&kaFF*gq{BKdz{{%O1wXla*e8q8>Hy+OSZ<UE>Q%qIiwD7|**-Xs@Ra&7Q7JZ%jwWBPF^evD?}f(fV!Pc+4X?5$#$N#SQDD)Y0XMFEq}k4U9FpGU_6rnR*yVn<rdiQ07RNsCNf3^6h3RDb*gSd6U{^L3UcAj7v!`Fz1=BiyS3%uQk+AdgU9McA^DP+U;6LpzKR*ZO({_NMcKX%y5BAMeyG`ciX)Zr3~EoUfyzQC<0hY@n@?B3l_(}R1Iz84XT51B~%Q*@@4lt2FA%3GBC~d98P7sJfI|PzH)*MooPM02&LM3v93!+4~|}?Z1r>xjVmd{tl5ze*fnRQWvf=MET3i#nKV%n=O?OR+~+W?iTY2@=^K`3DK2=2-i#W3URW{g6cg}OloaL|*I*6Qm@+GrRgO+(mD4a*c@%XHKQq>-nW|_S@6GEjsEoN_Fa^4kU6LRvES(T~PA@7(gjY!?A0Qzm-%kq8!3BY(g%QTCWSs$2hBM-L3!cKim$uLEr)ZJ$34{kNA3K|fW1MJHGDWoqE1ttDM3cy)MPa6!+s1uyebSlTl(@Fq8pQR<V1wXFOyGJmKo-FDeMFG<EQ@KGtzSuym=dg&E>9@9y&cN98b%(n4wAa|u<!R>76J<QG6|$K7!Qo-NU70PaFPjh#K^Vn&V$okh9ZS}<r{~q@l-2tu9RW+8w|J0{s*|y!Ws~T%u9)&Od0WA(c}+%fDZP4knH0}m1*<d9kY{Eklr{{;VF^Mz!4li1#ocrKwVX|_c2r4ZBhravByS_c$#YjwZ<@3r~#=2xhvX|!9Hv$p%C@ejr9Zz==Loo_zGYu=xksT#SQ^X9&F?aQTX0-`0Jw%7Yl~R835EipA7_9o)e{lTz7ck#qCyIRL;_;V&`ld=%MH<i#H5?2cT<U=-xlTam+f?^mm*SYsFT5+0??r#x|F(9#`rnNsve4ru_+VyEZ0m^&3{|zdwkeDSq_|9x|LQ`3CS0km`)dhs=P3YYlOzzx0pKc@XJtq3gG}d?{CZxcT2Zl&CvW9IEymI{x2TC@uQVkWgtlt0_$r{7YZy9G~7BBiD?5VDQfr#PW*R_S&G34dvxxogRUy8^JkW=h+CWTYEC;l+)K$<oDBr(`rhxS@{Y;H@_)#<vQ0GQ$12|OyHVzn>xBMUkZJj(A;p+iF1u3MKF^l%vT-?Ph4zJPh5Jd6h8^_y{62x<0lTmY$J!`GZH^J1T)Vdc*O^2O%gi7t=zg+9=l6eJ01=rwiAURZj84s9^vSrkmDapb|j|C2f5SW2LPr<i)p?NK~8hS6JWS)O|o-ev}C;`@YL5LWw{mITslN*j+e6;#R@ZtHpVI;fpsxGnCZ<JPv%pV=U-Z^4L8a%p?Kh=Y2ixfY^d_@%?W;UY0c>FEqgSmB|UCLZ|qzse-@}0#K`R)F`#-AlshVMDrRMrK-ivyT_Z^D)*^_%R~u9?>QPKP5y!p=ZJqj`N(lhH$6SfPPMd;<5)^UserJo(T;maSq-P!qfutUh2Nb#$Nh1SIm7E}KX&K+CzB`O+1_vmli#xuqDC1w8`9YwN@HP(LSR+R=^cEa_-xqBaL9;D)s>cIY19(k$HFh^~>{zCA_-bIDySl#Kh#3@qrnS!HVS->Wa2Loz((b53Cx2416kS*nw7}K|zg~6MBqnHTcsK!wM9lSm4J(<mtIEksl^BJ=zulQ+gig#=dAXb{jevi*kI#9-^J&eA6TlZT0-<4o$h0~>V`Cnk&5RvHaCTu-jA>ZJY6*Cyw~;UlCEe`BFs!}Ia3@d+@t{gb{k8b~z^)x^3?DMHaA=dfsWh*ew9u{aJiy7gWrwZtcOxlZu&0j>n?f^r=jq|U;BahlwOuKKn8+;w#vX~Pe!k`%D9_-~RM+GBRhXOz%1jY8!rf~j9;qzj^fywMQY>RU*$@^=oAg^k894;jlw-Ylc5%Z&d017j$+>|28Q-YZiZ(3(n%}2|V@u!h8G_0KkmvP29{~pV7!%(4nynn!_gyC%n`VA5skhL!c*L?}y+jSpP8ZBZ$PL@T&X;395LWLiQmTKDUL%`i(CMx2lNeB#4p={bA0{AbZ|wYDl*g&Nn|RF^V!9g0LGgGv5HX@~UD7**lO|=pnIW~Ha5d8b)JL+jV7Mi>O>)x!c-!<WV9&F0@__VF{NVSK#c-3RDSfZAzJqtE6D|9;WAxACgEFcwW10lb1rKDtnHjI0H#!`y7CaOVlHG#Ejrh%NhQCKwt#!rl7xW%kZKlr`b+5gK?l{Au#GL{_<VnH+iC`YWYA~>cpSe%sy_BsAH~rWGT@xHAfSJE|u@Y%M()Q4by|9*Ov!})ZbYB2MlBvHbE8^KP3K6ZntDGJ6Qo6h(o^=(NM-u@Dh6NY1qT<WxXG0V4;~<MT@gZk=sGn<iZDC;p<VEtE3X22VtDwx02W>Zk!S(u4;t*m=>$);-AaoGtfQY&xAp9|x7I2N}hj`9<Juwm?O1qBBKLf8laa}$dhgbwL4hDiG13DEvWydnbgo97nIS-^%bxcl19Ot{hyeHb(((dh#Ixz07!BbOA>=VD~SXpg1Ij+uanga&+rqu7HgJiU0j;C)CI7o&x=8K+rt_Atz(IP%{H3LLQE7e8}mH+!xZl$j00;YEq3Znwk6y7qKew73JbkP@Q<+=?h6%hEC!FM=Lr{L|`+Yc2_(7_*IaWVrfFWDrQf#j*!Vxa#w+~Yl3%du3k811F+5Wfvn_840UAHgkbDl%;+q|W>`qPiYIk)kI06_t%Pd4$V8*fPB7;zIO4>4wm#k1*v9bDaiwdO?O25Jnv{!9czONezS(jQ1)Nzvo|uF20ZPBOssYKr)TL^65u2@2*J@Wq1Hy5K+I1b@Zh2g3;g73#PAn!5m0oV1!u<0E|;7FbU6{K=smuUa;}eCop=L`HMC7vc4jf06ijjVHTOK8{n&aLG!u-c0^D-tB-plGzk6SU1wPYjR=;T_MecU&twJ(|K|sc+9u}&Vl3=knmEWBKz#B++&^6MSk^{{yIS?gm_o2)8KuOVr4Y2ENYUmiS31<L-wKMnCddsoLSPomrWW;BQ}#`~hR!JC@q+G-*a~u|>A|8o@5(TH9^qU`>~Z6^-U@`Y_nyFg1BVbalYdeWsN$v|4$V_NKe}T>gyq20Aeb5{MiaLM&yEcUFq&-tUd6gtIs}2aohh2M7TiIz8Wxk^?uU@_cY-rcT-LbCkkedARE#+&aGYyEw}d1V4t>iIQqj4(%So6`!v*waOeN+PIPg|%8Wt?uOJt^@bIv?y)f4A&7gumkVC#+}!Of{r4OHND76*u0V*|9v@<m1zT0{%@ZDLTkikROt(`hTG<kJujRk?I>A4%=_?(~YCmZi4zG=i)q_$;KZ73$aAf>?QMMUf*{k6_ni{b)S#ZD@>mpimwT)QR?P7Wq%p*61EZ4buPQ-^){#2>iM!&t|Wm?pD#0Eb_KFBn0`7=uCH=ct<*FF}AdfdA2iMi4jx_!d8fm>|KZ^^kb^U&EqXn!Cmn)$_+qI&-iY1T~@L9v)XmJLs=%N{?vN7*r0JY8!8+G+7`^#O@c(%y?1i)82!pt62OOYtEhC!(fz3r|E_)V@I!4tQT9uQ5^jiT4>HS?!@8yUBO2mB+#y#!ATE^(8eY@CraLe@rl^Z~YPPV-&TDZbaFq#CuYE!o3s%xTk_&}SYTrg>hzS&hBSCNIYH_Ynuag35l%B+!{3V<aZ`3M>u<01^Xb=jTF$zWN8C0L^P)|`WyH2yvRVtQ?-Xp_nf=wU^rjuwc?fXg$#4=rkIpP~TqAXI{r$S0rY8&zmSuHn54Y@ISTNNb27$>9YU!QjZFt!&ah;sB=1HE8#2>Szc&-Kc33)<jX3Gp<NRi5=x3iMsMz5Z}gK|N?RD0c82Ds>6u69)#I7vh2KT3(I`WHpQ4$ipr?a9Mh6zUxtMtxIy{jD^+`<{BvO6y^R2ML?U^EaSnzd;PBeeg_`L`xWS2^pG7BI4UU;&1;`Xom!5%7=4IS5*M7@3!7&ISGqc36J`1V@u{#gMFH>zjgW{uUkqo2wafwAgCb3mLZIsB-~(1cs2OTD#Mne(njZ~@q8gZ_8x+qx-cX3hWI00BP{bO$?(TzH&B=!d%KES3cyojfLQF&I_}mDxjz^Yb7iU=%j(}^di+JyCM;SENcMF9^l|B$wD*VVX$6E2q*i@a&Sm5(do)jxAxu$DGlwOpE6{BvBfY#Xs&JYqr&Og+La<i=bA=`1t%kwzD{T(V5Ve=UW{hSY&M`?$jgGRKW?@!!!gy>U4VGT@SS<U{XgcB$NN_5zaQ$h_1=(4~To$m$cW9+^58H~b|UPzN%Y)O&Ma|{r&_W$xgkFZjYEXwJMyX0p_90#RabnIsMpc$beG%M|R(Bymn1GyBD6H)fSL8JPKr_)N1?o*xk^wJ=!(?|I5Jq7`X$*|N^YdbJRJ!z=qh|GXEB?Q4$97&qlcP$=#$c`boP@F56gJ1JfQI1961`M=z;k2L_qik5hfc1-QM;#6Z(*U|>2hsTLY?vZD53gtk1jx$Wx%CVm^UU|W;GMkvl2y9$w=m+^2IW6iA-r{ACO5-VRvDfj#pzQ*0?Z`tNm3$ir;t99e847g`qmZJb-+|F&@E3Iv{eHz>GNkXkKu=l%hbiS{As&U9$ZvyF1`LE$!G>je$NapVBZ4)I`1*Jn5HhyTM4lrFiEf9Iunb@`i7*C>Ry!vIKDj)ZQ9|S4GRm@^<UPMI0iM70Vw`C3$T^qI6niKKRh5YCPov~kjAK9l;1%1AbL<%a}u?EeIqKnR;y0rgpFkqfv_N9ZQpqZ4N;?pSoe~h%=<X2(0sykWnNkVtqc|U#eS^X;zT|QFcv^>?CJYiTN5kdk9(n?M~e(<BN_gFIR_y0BQxW^)LmcyH*qa|?9(7&<KJ;>aF#u=g*B1ys*%NhTmu|1Kv;i1ZyXOQV(He3b3cNxX>@?L03z;TAhG+SVTJ*PZf=TRhT&p@@PDa%b-t3MJHlRM^_TT;2G++^Qc>)sx#l9hL|undrPt|Qm6C7NYnHO4OK4r{a^L?eo~oEM+g0vAK?wze9E{Fk^`DV~7Xv>f$T`;j7bCkUzzn2ImCglHG#&>UXq0yV`_I()S*k||Y*NDbJW-WQbh0ToLbgz-?$kKewxV9mspKP3<3(y_6i~!QiR;?J9Nsc;R9(YKH=3WpdoY}dSu`9#L{3pU80>m5N;soQ1Zrw94H!i|V#+Tz53-fY;S55s^ya^tNai4sn;k4-49f|sj2=V1^D;Rn`|a8JnypBjpsF_AF_|(S$yuR<@3x)7=K(Ln#wUjWl!plEmdlXnheO$cG|rN|ObZ|j6=Kc^kUC!e|E1J`Asck4r(?`xIjeNq=*0Z8nZyouv1F3_MRIx^`lJ@{h>w7gRqu@nEVfgK?{-uW?jqB|Vgo6$NW!j(l@=l0v7>aIp>HJTba;d<e~ywPSHWw)z?EPA$GvRT2<XRVG*`*86#vif{!`|FX6im+Y9o=E2*}i*c}5AnR1jkNpUmtJ@>jK|#bA|!v2+KOXfUNG>X~m`7^K99Y!1yK&r%HZE0O}mig#O!O4>3qvie3~PjY@C3ZsY!{$t<E!=c;<KrEU)ZBSQtD@^2tNnLxO$6fowwTJh;_)|n?R=sn4?0cT|vN&-7)4qSD;3MoGr7L-{($lf3V8k@G1L0z29($;e>T}1Sjm^@YU9T%bx;)c9hjd<v+_QGUM}e2Q8zM7XW+eQR_&rW?Fr+!=xD{p+9Bq7Wt=iE%cZ9rhAeVE4B2&EE+&K;m&IcM^<v&q9#Wc_g0HNiqVGbTa+mqL&y^PG@92*U49{j(yFBy{Y6@H90pMaqFj;d;kj+$kQP^0x)ownCf$&N2uIt4n6D)>UsZN|g65v>MLk>Vn2+jph@36GGb+bPLmkYWI#2Pm27#E|j<`|-({YZB$siyqVcU+Trk(HV3}$$J5tfrYzD1k&OPo`?KC)il0s8v)+!XCz$qYr8cAU(#dEA%iS|xpmHSRHAmvdntv{&hnB>V6Trk)we;xLlhq@Dy+Fr2|tM{Wne*MR#VQ(UMa~BF}7E}YMJQ&I-y+h*p}y;cT}Rpj7`^uH?R03Pia&`T-d)ayHQZvY*lgDaL%R5j?99GL6{ayT91?W9~Y!qcIwn&{|nrpxXku?(C+y)JMr>94g(eQ3!Rg*`VgW;JmgD>a-tQlyyn>aheFu4ENw(_Zh6T-kbV4?R;AtO@)+OTVpBnW1aKxOfWQw<VFZoXD}i2DmcJ~u)=z=eMSA+X)-YYCSUtouxJ`9Q+^b@aMTE^6uvsv9s9mOL&aX?%_J*2?P&#NN^?n`tJuE=9r+E%>g{)Z&b^6z(={S|Af__=cXT~6|$el$%?#0%#XVU%D-?(lqhV-14n^wiGWcwzDCt^!qA!QP9mSG^N5WdhHB4Uh-=J703+}^lmicI^Y60{L)V{E0!y5Rl3!y~=)Qp_SmPJN{0rW4bOVNP!bq}+GYEB7seqBrSA8UUjIm?d1V>@4^UF0Iq}@RYz3fOdgWODsr;w+_TuBqwY*e8NOvi_Rqlu^>wsX^TlPt&o5O?&94f>7iKZz;w*WzOt8_8_|$mCepkgymi=l6{M+)3pqe}+_wd6??KCqG8bI}n=sOtbno{su3*EN1E618;%WK&d6W5rx@V4^f^-EFk--j8aL-K_(hZw+HLkr<%h}IqfFYEN23UfF7TBfk)@;hiIHPQnGNy%c^GZ)7OiN}@%YSR9p{fS@vw!1aNq_p1X{IIfh%T80axngk3a11-=pi=&bp?&+0q4kfCda+V_y9u-#HsoXO@Z-H;*SPH(&kx1KR0dm_@8Oh<h;LUQ!1>!`YjhO*8)@Vd^U4k#~wXCXbmV36e~w_n~V2JTF*BPAaC^6a1&Ok#S>Q2W=0>a&q#Ku4$fduGw@Cn23@l-_D_2TvL#u#7HLyi2x}sWgT)>dH&G7es3agAvr9D-@#NkSDd1I9$XiMvVhfy`S$AWd@W!wS!q25iivi+hss{8+Sr|*z(PS#I<)&Ott@SQYF8}$Jal^<^WO_7SS(L@Bayj-+OzC0{8-r03z7)!|IQE8!a?Lk+f|SaE?J&ystVH2GoK~!Nf!CEB=X!>5X5;h`#O)S)r9Zewc`J015Dg{*&nq6NKXD)Dqo0)Vfr4q6e2l?}3sd+;*!-^#Q;#;oDRvjT2>y3T>=;P?rS0+UM8}c*VI+Peh+f7#85@iT`zfINB%nLE7C;LSW1eKQWb~?l(jHFttdU1hzZ!y++9Bql`2DVZHP$b)U&ul@|4@$Fl0j=nfe*XI@SxIo_3AC8ts9!KKyg9v(O`t_c4RHOl~DCyhXzt}?s{o^J((>qH~)f}W<&|Kw;MYJH)hJ-pD>!f$DXCJ(5lS?vmx0x@-}kuSL9v`PIJWNE@{MsgR)@~X+jl5s<*RNH$PMdNPZcBHa^GI!`zNr1GCn#&(>9u#ud%dnbQL>n?|;e7~E{aWw6IJpr7bqgt582s%h-3P+d_zXMuk8tF-?s26`2}>X4D<n5nSRK;!h}*>-;!Q53o^U0lVK#$runEyrFH57l>l!qn}-vW7KhKT0KtV4!IpFk$SS{e>2hfv0j%5dJaq2uvjV@!Vr3WK|ybK^Q>Ro%U+dznTUFyZO-6(~N*{<S`TImNpvuiUf+SBO~tv3QRq>v=fQFPbpnOf|(jpAuS#5$R^%mTI-J0YSzR|lPqcFvurW#7~iH&YwA=DmHXBwd2MY>1!~Y=$LH1T8fEUpFX=e4)cYYnsbUr?yrHSSL23rXVEty>w>RPsPK2oLvz58vbu4R7bj=b9mu|<s5n<yx)cgf}dPM_j>h79|?HI%95YDqc5ZFy27)MtwjA2_nWL~RIa4HN1XNUB{R({vU_w>#5C}WDP*{YcNqjA!Wwm0nj#-`ILhL?6mXzHH#Fl+^Roa2su7*;-rutgbq4aefW<U&p|eGKC!l98GR3L;9k85TDboWw_u9b8~Zb{fMY0(6!KAr&!Z?r5;o*ExQN03n?xcY-fG6|IN#7Ca3Fg5Qy$*I)CXf*?}0GW^_b_{-^CZIy-yTsOh?JbC17!t~+7B#-=|Ite5KYq3@OH2_c+Hm&3@ZaD>o0~gBxw=;><i_Dn_dCG6Ahv0CZwJj~12MIbke;8|}Q;QrChai-*-`5x5ShhSZ9z_|GprvzmC;%bPRPvOX#Yt>SAx)zOd0WZc_^Gx6IoKwtL-)ca0>|7Z1c8iB6KZm)RO`u5E2ZIrzMM{dl%%c!$8*lJ=MEB}zzrp8WCUv=cHy5Bia!BTyA@Hd1uF~ux6j|<-N#QaG4a641q{Pk2GhM+Guy-5n_4nI#itMMkQFBYedbnDj`#(CK?M*Hg>8&x9UvMPiwbu}#Chco_SUQ9qh6ViGtd5#M2-5n;l|vaL(fz+J4xiSCs`SG4kVYwc=seZY%3U&77jL!->;E)k^m#W!WVGC;6Az=z||SP(HX+YTBdH-+8l_YjzGbBW#lo;>TWMf(a?S=m<}18)mcH#%AH7V0jQp}tDC2Fygx7B+Is8d28QROZnu>NURzD~J+gU+FOps~GKcorlpSed{a#HQ;u|3gV%DaOp)%<TnGMi+BwV^3;g&!k9d##|Gb+?})WITi<VUA^a^d;pV1DT&$4waK*TWmcR|P?zy>D9#IDs=qAft9Q1c!ns`i0qQN}^17O&Y)AtjS#Cm-m%$V*pSZXAk*M-d`KJCmo5=*<9QDD|1r}kNO97|AIVUT7gu-$FmoupL}X2Xp-Cu%jtu{8w<$C8e(8r<RaG;wOXZ3vzk^esyZlZ|5bbQ5z0*c5~&qhzm!PkLi|zbz@Vv!TflD{p?0sqHthn6Tj_X-^!B6j;v0vtox;UoSR=atn<GBZj0T0pww-6L%0S?lSYTf*cywrMSGjumR7{L$F(-r0fpQh_4JH!uM<NIwp%FX8tct`K_d38Gf=rho&J5>Mr2k-^ET;z<ry-xr%8C0&-<37>g+_Nsd-4nFSHB*Htv}%ybOfA?;tk&Mnr@qRdt(ssCBA?PIy4R_bB7$fhYU;S3yRS}p=%uJd$iIzbT!#dDiu23<*dPS#s(a2rrBf-`wg-NjJ}!=?73}j8?0fwQ*gpw)F@tAMt?x6dz=HNfgI|tISItK97zII*u5cHY75;ZdTh+b41>L_T^>*s9H=BIr)W7~BbtEuCGv;X&o~PBnye{~COX<P;s`o$1aPR%lj9^DOq7XIBYZt+wbBH%A}X8R{0X3H01OmB1FyF|4-__J#p08|Bv{As$v6-V4cX#s1}pdSVI^oia?O?vUp_2BuMPSvoAH^$=Ye4Ab#ytRE543e%sLn2oSf{@TOtL`B@oXU-~n`e@3x|#Cq1N>w`EXzNc@EnHxfj~vr>_Mu1%1E?g5IQ%nBT*#E_@QaBiz@Cpftr05j~JJqb&QPsq6NHuxlgWuN@pDq<^&8b<eh_o~WIJx#Z*Whn5}SM5WQo6kZ;Z}6-GoTBjRt>Iz&8(b<E6s^49J*>J`DOECQYhXa1%|fnZC(RUB;7F`0s~F)`epU1(*Q$Z}7Z|qX6)}A5b?5)~8^|~B+o>3Y;(_x)a!U#=^yF4VQGz07e*b1%0uc-^Fq2_mD7vZfhp2(AhpcIZF)J6e{?OA~iHVj1qPsdt0+JF3a2Sk}C3&aCrEKEr#1o5v$lS&MZjUY=O4(^r5LpL`O~#qwoKP5NlR1_$7jVw^5v12Tl@4iHbS-cgDUOOs>KtDo?Yr6%a;1t{Y=WB-e`Js_GQ+k@2I8Rdn=G}X^QeGa?Ol+%h|jCg666{3r6JkHZe0!j3zp#<Yy3K0S=EMDT}7W|W0VsRpc5F%Wz%LC{zx+k-8KMjH77FkDfB}H3PF(XvTjxyxEpM>vrb-k`u0S~3_mB-WmncHRj``UU8j79hpGb?ecd5;y@|348wG2<i9{(0mNKiEK(#YP>z#a)40I8he9AYGeVU#9vObf^zGYJ;{i|yz%Vb0tvQWaF1fNa&>KHD4gx;&5a$zI@n7?@*WrcCXh?;k3;i|Lz<UMb}6bM1YC^M|j<1UmHs7a8qy~z-gnA+V3n0l%5kTZWP#R7Hi@7EjkbLS^obVn0gbS3`}2Sd80t`I8ZFIF~@tpdQCv9tJ|mX%$OE#~A^;ABdRmMGn@3K@!OD*A68m)dZe8j}YpkVJz;eusda1n99(JD;ir3zte0HpkPp(+r#-2t-PX9d&U%{4M9fRNYIs$5zz#kTb3R%{3D>+gZokUTSSLQ7mV#P`bG$&tK`W=nfov1_^yEh9ve5E&tuf<)<5wh8^)<;N;Y{rXpCq^$Ujc%u|*avDIa{@^c0$AAO$Tk937J_l7v+z{OXJqK&$LB-*Jr5SyL$E;Al~1Rpnidw3yCK;H||FA4rYxnluBoVQ2b?@)hMlmW+hP~!EdlMCHt{BQ@rP(!k<!f5ViL%cZDAu?9jJj)U0jeZde%+Y_fJfj8FSOzJ~CWLFW*#cDa88UQ5vrM9e&}^@1vnmE3nQj|P?NF6=+w@&sl|{|UYJ%jMx1!Z0%mX+R&sPqdb5S->swV?*EX0wcvz?pUwQ5%ON?(Wwe>{SVcWt%_I0H;DEI9ZiOm_e-;NKB~(y|BOKT;dC;nx^31ST_v{%lQV=d}N+>U*l#mt~+w5R>PGv+sOp_X1%vM`j7<o<-Di0W8Br!z+o1ZIwu<D4^C5sKjyLL}0C%8uXk(RP+T-Ri|BrUo5XS%{i@DP3sZdQ(KI2OH%EkafPcJ*m@QG8ZpYkwj^*i(?yG-bWeT?#Q51^ez$AOFxZ|GP*v2_4NN_T`r+0IcPFA611T=fjw?&y1CKB%K`Zf$_3F%GkJp))4g!p=CjNer%=?MI%=?9xC%(=P&0CDSl;A{<Zxmz{?W;njauV~OGUBo`dBNs|T-hE34J|(B-1>gD!5I)5X@k=K4S34Q%?%`8*u08)xX=0MNSQnR6PR1tPb+?Xp~tZ=Wd2hFL#ZWZI8@mwAakRm`h0}}Z!+4@BQX8xNwGrq1g`XJQOTu@fj5j3Ch1Bj=4J=E$7tj#ue&Tr-Lm9haStfZGKnE!xRB-ode^%k<^@N&QT_Zr%A&rL&k7p{GXkFw^_)QrHIWB^MU5;w`O%WCPsEC%rcc4`dy-wJFw-4_Z9iHd#;T4Gx91{bO8SgUVDEtsRvlpy#i|-{`5>7D)ytzVJXSRp@bXX1UC;H@aBaX1ayi6q55hnT57N2Jk1ZuSCdjA@u5f*r+zG&gLaUF|P9D+dev)^T{4Qt`svt9ZD>z6p>*;S9UP!<6Vb2?wWqI{+p2DoWPO+kYAeu~b8w9={CFARtE3_xr|6{hVT+4tEzkC#y?>!ml`ErzPOKD_3&WMZSFlm${BV`u86We#BJz#>m+1DtaYT6M@B-#~;w)b!}5Zp0hNk_Sw7S?YKLgOgfyvBp{7~SO9Hsq*0ODnOZse>&+A`c=8v<rgQ{3405*D6LAbs5d@=_XCvlxcYeeX@6wp&LNf%Mi1+d86lz(J#uTXZIPu_huc#YfLLjK+~(!n$D?P=?(?YM4NfY)F|aJx~BO{WK>^LwNE0WU5^s_;P+ZJxu69w@(y@MpZGw<kEKmRIQXKR2M#;;F}m)uN{awLx~R^lQHby+A<(OP5+d|j?pa~=rSJoL+h7x)X}{FcYjoe?G?N|Xo)J-iv5=Ju`MeTD7hfE>A!A5{@b=K-l_99{{bPdO|Mp5R8ujtfdBz!c#M{6l4u8_VkCuSL`K@Qh8DL6X@MVWW9NR_bRYozx-D~1F7;H*%T|f#d(BF@)feEkvN=fLRYBhrsN!zXn4mXkBz*tk~R&pE+Z28`BVQ`~ur(?}{>Blav8^Jq;2h#Tl44n8b!c!bJx-_#$vdP@l7Y+u`m?Ut?!XeHF$YG7}=0K)%x-STta#nxiUWj;LJAqA^>29JS9aO8^vrVKt@3efB0=$*?Jhj_U0+FHUA9j{KYhdvo?yf{aiKRKL=7a8ZZWpKuXa_<|TK9x<&x@JV3{YDoOtZJbn5ku8t9J8>{DUKAb=QVY1Bge0$Io_jo4W8gzDl*7RoJJAd&7<St#o=g^8Dw0zx;rM6zZARaYvw^&$=e2gzn3XIyM)D+;-qva5F5ao;Aj{nTIln+$FaPlc5z&%nEY)Ksoa0A7F>w`9~wo5qJScC#Ve4f{@u)&D-F<gDKucxo8llIf9f4b(^q9JZ8=>A^1SmV3bq>yFb@R`7_625Q&j#nV;u_8CF&uU==e^!T<j89=32~AOHxSp@aMfUEqn7RHOSR3h&|)r6FgTjkbJYe~abe6xmu4hkHLkFqP7?S_|s+`Rr-=K{F00rAWfm0lpFkOaXh}s&Xf4@gNi-p&A6<>iB;pu~(sf!*=(=#|~X}*2ARW=EHc>N$or?;}ia8zzv4X!!KLy|5}o>!N!}^xK<ybs0#9iGiAvFvBT~(o)l5=2z!-D&BI*!UNtp+*JFii{6nUN_WD;8)Z<HsVs%4wIBV=}&Ukd`C-?Bf{`iAzc*^h?xDUH9r$T<oSn~vzZLsW5(<3oF#HbrC&g4B-aHpbH`uLsp+b6=DV-{)znuz_-yX;D(@TpojI%$=z+^&$ZT$N@^Eo)>GnoC8_qc7vZ(I{e-O=CRO-Ed<5iu2ynzs1xy6cckY<tQ}jFBjNhMT)dg7xvg&fU;b``7&-I&(dPqVX~Z-w?|dhz<hon-W;ca<MGu8RdkrN_T4%`D!xzHTV+!K(vK0*B~hVofoTF}ZMruJ-|?T&k-3bBdcwne!ZgHAzXGW&P$&k@V6PcaRs-c&6-^{$tk03})0lc&Oh<M2$}nfHOURQDGSe2ow5un+Z(XKKB`NMvClC)kE_b=vaG=Gk2F%7g)Bwti7j+VFS17if8yj#itPEJ;paFZyX}~%^Wm_w|xK)@AM|`1A^Xp+`y(S~pTE>{%2<5Z+>KqBkBjMH#%0PUrj!pOd(iGH>I&^dpSG>Gct7dULU#lm3#lG~FFaI$qnha~&g;VR;t}@u^hmO)0eRUf`(aJ&-oU_vN0q~sjqbh^IL3z$!8Zt_>b5>R8#qPg2|2hxMFgi(8q(uHbLP-Vf<sfVqxt@W2f5{H_f91Qia6IQF)(36xtMVV==jQJd?Lb=7l3vV)K{)9pHK<}yc7?J`I2W>x*<7mhL}PVr&(d9}1Yvp_$FhPr82<f@>1b_Hjo$%K;WlKff|uySZG`tnp+p%;kscD$wRIylLxwaXoPs~YDTR=t4n7-D(hm6tXP+iuxsXRIq~#hH_nh_bj5(=YrCpwwsJq9Ft(}Scc-qK&=>rL<_Olp_khD9D)I+1ZlLr)W6tJHlazpBL0vpYre4=!${2LKRH*}CJ&U9I#nuqvDPHYrv*ODoB)r?HA=rzs<p@nrY>gp*rMAr{nc>!u~ZSXd22{yY4TJ+hoy+t8XFvMr(dQSx!?k+k25dU%$?<O#HXeBHQQ*sXvBRD8N#CFBAI%F5od6DY4yFaU~^DK0dX0b+$)_7$#gJq2?tDhDEd32uB8<6yA!(X~1s<kwKQ=sF&_iafex&|S1c5;FOv&J{9Y8?P7>gAPX`m>#F3h|y@)TqeZ9Q>ZvsU<xwcFxNzz&(vF1n~qW7CjzgkrCX9Xw_Z&2bHq?_E%MIz%uqMi}9L64qWPdYL+JglNqu9(9ah%e(ru+%<Ky;8~>MY=x%K=A%NuIz1E4jdfrbC@LgC5HTL&e*`60yGJC2(VPzqt7*<6f1-0;KIn4)oE%Sb~5)Q>Dz$wb6RPXn?_9Lsb7(-bVRtb@Xj7*I`A-&F+Cq9dBP@#uDN4;l_N$F7fdhSCBi^S$l`~riNX)ga7DyL;v`IL$Fk%K)yl8iyloQ|;}fM1_!^L7T-Wp>w0n~=U2tS9K9qVRoP1{0rGJz&#^M#QE@GupQ;Sezv=R1S8L>SWnj3P#KSSCS|1n&1xHS)>XQa+0vYv0;B>Qp(~g<$zCjZ!6xb45JNU*7X6qiKE;*I_3aPoy)x9A<tOT?9OGcqxOi7aBSv3WxT*bNW%`n=yD*Ww!g4yYr64zJC;8Zh=&R(iIali()BRC(;u{SPAwtBEpUd6PSuP|Q?YytwXR~B9xJQVC?u*fsM)ijtrluA%cuo1FRQu`Lr;~}QF5(<_Ei(2x`eMA@c!sCe&tqg!>np0{?-r!atVq-RB64Z$1CYwpkeL69cZ7?6&dy{!0_eCvkn~HFP*N6YI(%+Y@APaNKhX;;!c&C74kYY)u`gIvUamHW4p3^;^r86MWV}}m3k~2>{f8U<(vOVE?3zS3YF2)a}S|J|41#;t~#+vZbp)mx!JH8+YwQGE$&{~!yucTDOTx6r$#+O?N_V<vxn`zSTJh)1Wac>;dU%eVMdrSsOjaMDG@-uwet{gCd?PU0x4ymfQp$M&<}h#iv{6QZSj+ir(vqQ6gf)Nn1>~bHh5h#<INRx5NVF#X?q&>SEz02b}CFT>x8Qo9dnMKifID5`zB({)<2FeK4!>7rXFfTs|?K2Gs#=sui`kA+$Epv1V&MQb2Ea7LXh<tOorMo?2r#C$vV!}K9rfvwXO(0Ep_a8&FoYKxhmQ~f1A^5V?vN9#DR5`@h6E(3K`WWabes)!fZ^n-gPh8G1WGPQ7OWmgRDD4Le$mCou(jo^R1tpz{65(|DHrcRO=?cMoOf%TJ?K+tMY_3-d}2H0q7pO04yz)HcOX2sI=LtM2WKKt|6NSZApS*{51W46OF=vNLjE3K9>6c15L1Q%uZO{9hBP32Tl5WNRH@>jEumJ?8)l+>wfT)_7mM_Dn-AcR`?f2o}TR?p~S^RR(Fr~6BOjN^h`2&N>2n$X4HTLid)B$3np+FyTQdnNbOwOW89DfuOV<RGsdI^h&8SqN73<3dG^KEaCU5-MzWuU7QDW91YAFkiLNf_D*SOP2o_6^J@j8hb#y6}!W#kI+ag|kJ{hsVreSMJIT@C{mL6fou44nmiC|uR9C^NMJ}$?JRm@-Ikm@++OjEpRCjuZ#%yc>{^=2iEB63BLfPfKHo!Vl+lpKwOK`!J4VU7rLJ#5l)hjfeEYKF<c`7!tsJ_}2;b7_UsC*VIK?k}DshKu*;ciGY$a*dVl9GNcQ7qt2lYiDO$fzsjsLd__q@SrH*i4Gfu!+qs8D3}!!>E-K*wa<@*gYU4sQw1V$`Zt`d5$5AN)$<FKcL>_EBKM=Yu@(zP1&B`~sa4H>!EeI4d9Kc{^jR2EgC>-|EUzasyApt@N!$+0yElrBWkI=r&w^toUb=w&qDzuq+#la3Rc1*AeF3u=Lv5q6Yu*omKp!yu25^vZ3@c2PDcGX}{TM^{@KI0845qlV9}<94tccGTck_2Fi@qapp5@lb?UV1k3Rgh)mx_+#7O8K9N+c0{%1rqgKE+FmEue<d+l<%)tIl2y-Z%~PhrJOdf|AaDGaSIT^<89aBXX?<`hFM3p7Nc}%>YiESl}3*H>^^d5LW*Ft_%d9o&4cx<%SO+LVYG&IX__k3!IGULiT9=JE65Dx!ee-U`&2%66${tI`1R7g<%+Z;<iInG*Z^=e7>J*9wnOY&eq6AX)4pHgn5>lEs=&vt^g~f^F7~j+(p7xW-%a8)ojcW4{g}JUnYsaghMXa#g4mX)u#}G2py?GDzFJEev<mPO!DWpN}H7SFIBW{9=V~8FtCEvSfO@NU|r*2-81?ofn^8Nt@#eQgy!0tu71*%!%cFS=r#K3ny~!m75nxIB&1n%!gM+k)&0T$h*A&%^8k{MN*4IG6ibsuAEHC}W1Ls+Ru!tis!Y`wyi`v(@fJHrj*l>R_4tt^GW5Fmzyhs5SY>W-RFtZ7_+or-+$!AteOWb+YWh5DYr6If3Ku@S2I^hLVr0j}JJnhkv}Yni`sEgg=C&#XTE21f_miU(vs3qGolW}Sl)CK){`s+Z_nY<G_-|dN8{)_gXj`{H!HpR>vwL}4(^pL}XR_qYgaxmiSs+Lt;C?V3K8J@q#HK>vJW8o&)wy5CTui-1L)X@_lwDjEGWQ`s?n~mEn3-)_O8nR-2w}w!WbS8qkKbwI0Kn9MUjj7bSQ~rJ^FxVf1nAVrvn!x^>Y@=(l<W?_MgY!FMBN9)d~Vpab)DyVw9-){XttT^5!4|*LSEIVlG)Zvp>Js9Lb`L*t_CJmqhL9Ie+4u6kT^#E=)Bgta#d<Gm5nt7i%4k5%E&E4j0)c5icP%kvVq0l5a#vP%C~1u06Qnnj+7V{8c&HZ9~CU;V`%?nyQ88B0AGM_UPdR3H(VDsY>mzWDK23+`a){2Z-#9^CbK|RnZI%vL;cG`)FgOI)>rmWV21%wXWNznMI(uI9RLD6@<kbn1EuNhxH?%W+G~dM#T$9UfP0yNmg_@7e^(&JQpgZ@JO&VzNJuPxwiv#?&n-YZAYxz^6a!vM!?BU|w2b#Y-K<SO7;n72@Bt&tW=qq2c^86Nb&NIX5}U+JAB|z6&EYuA2D1fQL<#&~zKx1pUy^2FSdOrOp&`72vxaLW;Il9=E5>?4Zy1H+tl;T$)`263`q}Zn<~XrZ&`?fcz9te#%N~{KqVFYT&7^iMyW56=+Yv&~-Fn@R&acWB$S-M_z9_Ui8wB$D{>yUPyYfaw)M`cRTaoK8%Fj(-{Q*&#Pp_QdHpazV90y960B37qmmo5Vm*IqfgQuKk|K&eOXF3XC6BjehG&$<X-6&N`=Ci`<h`%Wy@S$|FaeYKb<@_J1s<#uP><TA_&2~G5`gYA^)!sS$_;>xBe|Q)ixbmka&G8+HE6lbJx^f6-KT6+)fmRToGS*qhko2Bn25pezT27pmtLiln%nL-Ten%|>v>(Y3@%Ocw7a9DW0lFRQC%Bfo(-iYUj`oyc5~}GLEvP9p!aB&e-~t5J7;6<=DUw^hTxitZV6XK{b?GZvDE*@aQTHFQW|4L?EjL`K_V7h>Z-*XPtxNe)WmZj5i@m!S)YdM{2l;|-Y>xI-IITJGWle_KQnve}X63Z{yR@xGNuxKn#fzw1P}XMX*7GoEz7aO2uBaFJA8pC#1O|Q1md)EL7t$j=5^$<g-!G_U4Wn)nlIRD6#mt(t*p3LgeP$n&YNqzK%8tQ|sKC8kIHO~xVaLb#x%l;_EjHi86I1ml&M4lks8mS}MSlT(ItF-j<}BJGu&(rMSzHhXfTLuEO%KH!jztAsHd^e1N+FHG<|opPb2b5>+>z`M=~JDtO1X=yUVyruYMReT(#okmVUOplUBL-|Dz6>Um*Ok$`d`>`&;Kyh8hWeT1G%W!g}1YmH#~8x?D|>~?DVWs3bRaD$F1Twqd__*!L2}-fYeSWvnx~8r*!cHV9_@fZj2dGHMgW^1?fZK*g4{U^Pn!Y49Z2+h|?eHt(Rb4I)JMiRb{H1Gu5zMX#2~;b3!4XR=|OEv>hjfsaOmLaqVy#IvAnfeW4=IuK@H%JeSlPvg+<>4^nLAyC%cFqZ+GTdv0G{e6VzfvKRC2aVmn`zjYfCQq;#9t1UMz1q!}&;rth_vUh9`Qv!CaDHjxKZdd*!`eBMJ-)&(n{P(>acrJogtHs!IO+~EOKUK|+UMc;Xx^gtxKLA#b;yE|2@A@>OJ|dh7(sqdNA56}fTgDkV$kbRrrrR(eTr>XyA)vx1tF?LjFsnvy3Y>}{ypX33Qt4hoMGZx*<oVxLIY5o7I)keI<vq>28kcdbSXyJh8NZT%S{`}Az*l-9+dRfh`WMXeK2}k{=s&*%r9w2#HA?1>b~Om{z@}pdM#z1~y{^-hRQ;hROs_lL=u6+oEAZ>{c%dnLytB>5I*|Dbo5Glspqzd(xZqju3tD|WS!;<ZtC!Ms7$b8X4}T!MZQyG|{0*dT-h`yV0`DwPgJapvCQ%P`i9Jn@dTtB;3t2+KYvFjoicaH`TX~RDuF$UknGa;dF`pC6q$SI%FNp<MWkF)Riy_a1>rUEnJ*z}iygpYYXR}>i>l@zHn{^$yN5hP@OMWaHT?%0G$ARcEcyKZ_3LmkSewL2;h7zPdyN(ZHTK@g0eNw}1j#_MJN$W1PT?|K6CwC1V)+}X5wH-piT+GaB>$<^;@0woa9d?D34Tc0AlU!dnPa{B!RlNueN=~Za8l072-^i0Bd5K2N^n}Tz-akaW5xeN{vlLF@<N_@5$Ny^~VzMLXQ`WKyix^$tW}As9Ec7Z|>_*biMuJA1Wp48y!#{j0Q?*>?9*GTTs9L3bFcBmELmIn^nyrFG)L#><Gv|pkDpF5;bBOtH)}H7SPU8DgV(dRRk>P8AmIDVE@^c7HrbhhIv&tn2KzGG%y6H0u5XqHB=>?;}@UwbLJ7S?0k-(bt?_Ysg*T!*vS18aYe^Dw6I+^h2g5%X<;s`9k?!v~g-405j)#OdV2am8)%`CTEjD-nN(CclrlxduD)NxX4X<NV|udHNpDMoE76D%^wor(rAiEXCfrmM1mpPD&UT&1pxx*@CQ{z<Loxr#lO4DoGZ?>7;WNiy0$7os-0f;J~7ka~k~yVjR*qsW@Ua1xK8`B$&IW>y|t+{=U<A!6Q7#&(T_DCrb112QR+FCnsuPuAhd9XN_2^GSY7of2^*$X!gD@B6n7FH3)U0S#KQA>mCOm8mb&nSeWoAr&zqa|@~LBS#Z#XI@NEi=ze<?G;{Tzi^jdOvAH+zJpe(Sgj8dbvBZ%ZJ_}|@yPE>9Hu*mHsad<DvYc`x-c2wpPk_DBBzCAQxP?(>=d(b3?f*K`o^mlnMxsrKuE(Ojj8*8=PZFDFJxY~ckq={_&gc&h6@k5n43|-7=2(Cm(<nB1gqsrZLNM(ZkjrscLSTru2COwbBcl{K#$dwAZ)o8=|j{CN*=O^rz)^?Q6M3Z6!eoNVrkL85+5HPn}{^mnhJnJ{0g-|2~@$>0m4DD8xTOv@@imA!d`2A3gNz<p+b&lMBmMxZAqdpZd@1>n!t-Xf$60u&*FRym=}4yB8dtR<%NT%VWfYVvul3S`q`JQPdBIUPE{4Y{C!|(<ij;-BG99&uUarW!C`q<IohaHG1}{`Oix==v)a$7!jC_8CbuqHwSIgJ4&ZlqEM9`%`PS&di;Ze>e!CG#MHAsCRz=?_g_`4?t2?MN#LGbMs+zIcMeoEC8oozu0OU0bK5s;>KA5s`YYAq=2xx1uEf65mChf6yC>)UE+vCdutYs{@<gazJ67*3(#Gq=GORGPkFO`Ax-xk#NHrLjgIP?^DO=EgsaZRRYiOZ5*V!ZHAxn#fu+0<>^E{;kAjZ@acO}FMF{VsKVCYU&IUGo*yPz7R82uxU%Mx6%lZ|H&P<F3_#$z0rFz;ry_>2O27gj_B|;_DR-+g)3oEh&r)6}l`Zs=?Xh#kGNUJ5Lw)gmLXj+yNg(*zeqQ>SGvr8Gn!X6LDVy6X3}SrpyMJ;8Y7+G>!<3Ab85MD$b--<3T|>U-{VsA$unwE||GC{`QdTn6ua%fHch}62>(EtY28n1`p4yb`7|GUy>NTNw}K;6xmZv@7y!pRh4jn0Lo5%+)t`MR}`b2evjjOA>$C}HtXQE7}YZh6CF4e$_EgfMb-sQd9QL>Y1!iIFrD~aR~j&ez}j56Bd=Af|53~h6(y+W=>uGy7#8Sg!n7QA#Kv|qDt2Dyb#{G3LZ=la9%|n-gQLcCV)|fnNSF_pVA^o&!V5T`vip0<Bq`+arY&2qhF&bk8(uW%sMlSB;*$fTZ1iFehEBi|IlN=FlX&tjWfo}OJaM*&gu<st>i2QNz@ATAbjk;&s#-rs&L#_N)<3?9nkoluL`C{k3b*^wxEB9BAGN4gL7-L6&OO0JIC+#y9Ps_e=QMi1K{YJp1&MexXx_JWb@1{cJH|T7re!4Xk*GacU*?0QT{(A8xR;;HXDTZo!XY2)m^u)%tkOWMHM=H9gI3{JbBU1sj}0<%8LEz!g=N}INk=43*vwb039)#c(hhel6}YCI%aW_Yd1GBmuKwrH48Ai}2Sc98J9=(>EC-U=X+?xMU`Xrw?o|;KsH-L@$l#7g<AL717(p3N#ol`4f}7<scVRU_q}D7aLKwpPOjET~`9YkQGwTO&RgJHP$Si}yz{-);hfa?0DC|w&X}P-ic!@7zC)|P(^Kc2`-%Sj7QD0v?Rjf$Znv9*>H42I`^(5pJ50rwQpPDJ}-9BMV64ut>aoK~GR1FwmUWB%{B0yV^GEmSqyjgCnS0k?yZgqX&f75Ly^D6t~9?NeRX~Ti-wrFf^h7r;WQI;FtQ@7vt&Qr<LjTsC}PU;J7Fv<}Di;9_y<IB5l8Nv&N%t^Dg0(5?d-)c0&B7QtZkrf*rogSW`C9}AQ!{tCQ9nUcJFnEPA4XU^5cu{5g@&)PJLqcC}b1|Z`nwyVuTli`Oyal#bb}toq!kqQSlpbz*0#ynlcTJa+y$MtM+n=J8zzpn5m@44rl@r8Oo3<oCxXk<cQzIe<egy=Kj#zbmojI9X-$j}*NWd&bpSXyeCTKjKp<rNT4B%c8nVtlIdCb+*LmE>vi~{IUt`eev*LIs#w|8cIfQs5(U^=3baf5GbZ_Icnwv~-;-2KOl@*Y@<I%8M6yM+3I2$w=*ED&QXp-kUUNRuSyRJc|`50nAi13R3zFluMCUNz?2yNx>2*5^I>DOrQPUUgel47TV8hr|7q6MG?DHC7Q*l<8I<@L(wqp)2iJSs~I|BEW(V`O(6f)i^3WS;eg=Tv+^_xx%ZsQCwuxH#rsw+xX+`ikhNGi^eiSjyBXn?<}vF$Tz(<>Gz`1ekmJKA`;g71Go_i-KvdfOB=TJv+tg@sixk#Z{&X(%y&<MEe}wQS~YOWJ`ZJzB2MC@Z;>lj<W+6WEHIzs>Im((t3*TfFDV-VBngI75u7kVT}hfR3%2;;pQk+jn>Di8UTK25D@uR^pD_KpQl4rd{-%+vPwLclTkWKcu1}xVRX@01D=rwM6sauu!wYmNF?tVHhGSKuWh1pKn5rC99nM&~hshp5>IM!+E{FJ*{R16F&Ek=5C{v~=GVM$u&AsR141dzY_s3{9s=_Ewx0`bU0Y{Lrm!=a?%EL~8n)~_`B*_>F=pV_t5wv9;?Xpg$!JCZ8ClXO3e<9Fr1<CJZ&mo$1>m<?IAWRQB9o0(MhYLuE*V&HkWFNFF4*<mD2&x^LwzRg54k><F$`Nc7ZSeuCjN#_Rtd7*?`GDj++D~T?{x{!XX<5{|ti@CQg+SRa3VN>$H)ns^8*~cY%d#&gkXwq^OCDF>ijnb!XK!mmQ<^(P8(=szOOea{;4E-_4FI$KJ|~IJOz^85Z(fcPVhdbFYZbT1_i-o{xoi?r%vQgQq)L!=be$NtjalMP0hhSX`am;__Af#sy?VIT89#LWoWYN)>UWbI7B#?RNh9r`b6QO<Srj$WNoO8fP@Qtxby1}#gHB)radRmI&2;E*`xXeGCLt|RsHRi2T#Be$@Lu#NJ`U@OKq@;pK0G7h7|8Z}y%ncK5Yl$WaE2}?&uL~ZkBEM=BUE&(UXqt!s!ej-F6shLXDTL$q4l5JG9#9iO{^?9)9AueYX(RI1M%E}S()(My%K-8CnDJ@Tvi}CZjI0#6-1+N2h|D*_lS+yknc$09Y~RRs0>fOo--2sbmUWiU>785$j5b(B>LHU7mAb+mp+QsQ&9Uk$2tK*a+ijck`cEbok|ZKi_M%yOsu2jJ0VTyu!rmL7^;iizlwqWEXHg!w=UKOdlos7ZpUiZJ?N$sEl<{;Lqe5}ymk@AABBoIilC@U?ZZSD1bZOV+jlI78`^vlmcUN+GstnZ23KQ-xApQw{`NgA$$1+ZUG({Hjo3$rfnlzTd|coZcv!TO+?)}pFluVhWWKHe3R>gx?Q@RCj_@!%H{E^JfwoG^gpp`?!e651y_;Z4h}j$r)^~oy?q4vvK4C6>al3yV@Uc8KHv-ORQ+fnZhWA$PWiXzGTUb!*>g!Y8PXMGCOECOX3)m6;?gCU$P;4i<ky2+owzsn%nPPmPTKg?*jhOFGK4ThPhe(c{s-zL`=AnEx3riqqx|EtHf6igy3sP&}i?RB3l?D6GkN?iyeNge{dT?N13Ke@X!JU4SHfoW9k0*$z(9Vg6W22iOaA<&$`bOy{@wag6!PJIZhW3I%YUh>6k7Nc2A^@xso`7pI6Y}94u8huH)W|dPT)XXk?IcjMUR9#VxfhDuYe6D~+Nk`32Es!@dD|_^xe6GeR|JxPL_nua>jeWkA<jD{OX}nfoU*OAL?$fWCBe6Iq$i_h@}P0HGjg<E4vgcFnqw_!WMlI>Qyv>Kijt~mfX=L2wcz+45VlkSh;!|7FE*+`80&PzU1(2Gh-W9B9mT-6>;!vLQru~I|2&uV2s^NrbWj*DD+;1yuRgaV9_@&6k`B;%SW3hZa;W!Pw)Sm7p+wT%$O0z5rPVO963GS<=oP5<2V$BRSQV}JFj8fS#`{5nCgRP@qVLp-zIV#Fn`&wc6A(%KN;8Dk<moA-D|o$szF7!Cx`U!$5nc4rDtywzZC;X(Hhu95`Y!UO1#ys*{GQe=Gfj@E@^MvS7M>G80`$A=JMw&3l_LZ3cL-mCtHcsbWmrw<z}%jB+FxjYJ)Zo015&WI&UEiwW=q=$xV_8fm4X$}Aly?lKNrcQ#6kKz1`K9P@HcxS?ScHqRIH0ZmSA29RdYpsp~m@u?6oN!cL-4wL}?bJO7I{y?MsGIe?0<E={ezkof|+>2Xbg_f-uR`RNtW`36c~dQtI$KeBuJ{D*JT1QbJu@lbw$o@#^2#$MKU~??0Ln|Luj8#eQlyPG9*fcXla4DehM0F!CXQ)aIWWWB@Vtj4cNws@g&xm@+GfN|!;6)CV~Oj{T6X1xG?F3ZpR;oE5jE8&gH=&MFkW*ZIr_jo67uxXIcz`8*J4v3qH9`X<Dupbf8!W6c(h3tN5vL2b_CFvl$)d5S=T&anEiLd@|q0R_g?7l1*M6*_wsy8k0bqlIJy<mdV!Z`4|5rd*dO1J-#Q1e(|_a%a3dw>vVc=i0dBI4}ZwJ*2?MLZJ)h@}KE-DJeF1UYe)jPCFSbV6*S$Jx~6J6e_{GneO6eOCS+X_Fe)97pc=NG3?EIvTLO)vjt%0U*sSHpJC7oX<+7|jm{QNYpK}lQ_gU+pCOs-mD2vT(nL?l*g!CpPnAIGuKyQc`=sBY&h9h$+m|>IC%ekSq<d)E>_$>b6{4s{R;nr4<lcoCl||-FeKRSjZa4IE*HEx9uc*g7fD3DPOBfo1s&GoFH=u<?#SO5q5Lk_Vp&8M*!zW>2KeT;#lphdW0*^ajU>-U*>-0FVGFQT`h4REJSw^dpnAHWIJ&oA0Gdf$>2cBB8?tTn}WLSx0m*m4ac$WIkPy$TDELL+UChebmqbTDSvfRIyGtg&P>cOAxY=;jJ!>wT6Gk&O!>ujU0fg?h|RF4l3$2t5m3aB$)oXr>v;ZRZcH*AvN(aYxa2BIuY{@_2jg}aPR{3N|Vuh5A6-WvE#W^!=(niOyeE%Mou!?l;mI&4mH=1-SHG*b+q`s}*RDR;#6$-a?R+^>|+h9r2V6`7Dnq(?|ad;~|C^tu_ube;!HS$Ns#LsFeCTci%}W<{(tvXhKfK9qW(zsjScu=l%hDBB+7{}h0pbs~_>yVz!=Z$#N2CQ=+QZSA27%fReqHJ65Td6r`3+HB^j_`a7d%_4f}{b3|HQ>BfU5hFhHL*tf6p`gI477*SS9{GdgoE8TX+!i`Vp`?yM$ffb|Acb`D;Jw7}`6Xp&f=O%X6h&1kaRzW<ckVjS@{{U5a#c<d{V`{EQIRik{hBp$#UqF|*lbN(-l;A@(i<8+Hq_*C&@?Uyzy3KAyM3*{MEwO6aab4Y<i1aUDI)qZD_@iqZ%s-IVhBEEvOe%of7A5L*=CH|m>GT9zS(kL17=-fVvE=|Jq#*1Hq&2QYGh`A@+G-j_Gd!c<qTQnKolwgi>d@w%_!a7)1orTZp~s5A+!7eBACY<ZS~RdV=j#e0Sc(%0ufvWd~nmVa;(MBtoNd7U?4n`4WmdX*I3f@3#x7$YXCzypa1!7iM%PRZIrrnXNWQ@TZKTnDu0zD|C2b0890##CntKjUApx^y*`?~Ts@bS1}uJ|{=P+Cp=I9^FQxc0+f#p+jju#wU9cx{^CX3T3`yeS{V$qi?^u1!h65hMQM+kH{4Jk=es{Ina1ZxS*&>iA2ckr?X2@&YDf2a(7<!N_&ONzX(<g`T-C@cN*&GRKEke$|SBDYdVq!rMa-GazW$ufD%c%n8Ns&ZT@I|z3RC1s_p?-q5<TOr=p$Xaa4P#1gauI75=(9soQq}5FZrh|Z16YkKtitR^;ACUQ(8DRs=xBGNnJk>><iQ>@f*VMA1L5{)U4+iKlKsy$w<(#YdWD}?D_7wl1QRU%?(zF9>4ygS!z&5d{-|@*W^i2%ThA#QEyJ}bbasdoV;2zra$4f@|2%jM5c`6$Faa-J%o`eHC@ukWDl@B}3Cj`Rrq8E#Q{n<L<ml+-!<W2irf(LY2&Vqb8$V8%%>Y<gc}#;&2y`05!Le-(A-<WtWC_OvYdBg#AT<&1tVa@@{pd(RARf<8F`K{`>L5>~S$Ji{68q>zN7H9`Hpfz5ba$NWBX5d&?vVbi%)|p~di;o;>T=Tr@)0v1J(@)!<elE+7;iF;Y&;od2F?h1aq$qGi5chY<MC<_sZS?~94qUF%54r1%Oh<_%vW!;2FUG|`l)`2K4b>$*!m$URoa9%6D530aJk^2kss$qn!&@?aXo%!0#SUWcv+k@B)2m!HaTB^JePM6J&eFV;@L|-wJ5_%^~Opa|Lx{_^ywW2xrAN~xF9D$Sv&GLb@P^-gB+G$gSx1M^Fgai12d<<us)gE#nX@@+@86gi1atTbdcEBdjANJM#_)S|8%C9TgQ{sLv5R~OP2xZ^{PaAR{s-d()HtUUO3{kSv*{T2_|JRGQ&iyIxP=^joD92!lCv5cc(6w4+c<a84XNC5hI;P{S`w$@S$3oNjTJsao9Vx+44Za*o}>p?v}$CQXDa44g?qDu|73KFz_PjF4o+9ixa`_W7R89P)~ZFzm2>>fRX`cWK+BL7&q1%$h8OhZM&#cJ|06@Hu*~`iW5r*esl5Z5^CtMIqg-W8hA@)BYKdC^(xA$kVa@Kry()2hVs&-F4KeXK@9W{dl)W9WG&S`kZc)Df#OoL5t!HeCOqLoji37qc*{5(j;BP|s+0nYpyne79G7cBNE1qy8&(QsWEtN5nP(=ggvQopOMX(#Dr$|6Y?76D+5bMq*2`Rx37s!=ku%|=+54V-XPSCorh+H44azGe{Un0+-yBK9kDRZ}Lh8E?<*$3)swCs>7m}Md&vg2hj6pY0y`1{_!E=K*+`X(C4-x0cI`omgx(MWp!R<H$MvyRU!bpwy$*pD1kiv<IqU;+3!PEMTy50%5_KO_qUIfNc0k>zTHt-_Ec1fqk?oLf@(!}(Iz8+R&7r=o<SvYsO2LIQ+14e4k^+Jy8l^j?s>KSRmjQ;Ej7S}nY^83RLs|V+i$XMA$IQh6$F+Qnu(O2Rwx`@+jLw;me<cr0+w+uv7yDamAXKkU$fc`^qAe>UQzioGZ5nKSY{jtfx$Bg@?!e#B&Xb4_X-#>6yTI<9y(nk_n9NWpw{8mj<#3x{_j|?qX7uTmCFhVy5)+`xC`d;Cut}uabLX0)4c~c_JF{%zg?p9jyV;Jruvqi=^x+wYqg@*DEP9Q^7lg|{&HmZCBOiL`uX_H&~1^`d_5#Zy{S~921E6*68|Gdh!haC8YccsY+b2PqSp|-ij-vB{3j>a^<A}TZ0s=Sd26EZ-FEhq89a*gN~u5Vti2AU_^KIWN|`rb19Gh;#fYN@`{G^?>Sij+nHMdmij9_Zl!$`Dq(z-(GYWyN&SQ-m_sQNAl(*UNh2G^$aq)4kF=Z!Q2V;5HnwH77qu78dPVqMu9XeU)+ug1r-^1Te+9yO+m;NrQspETpFugWZX6fl_hNi;5Nkk7h5e7DZmscnTi_UTPV}Bhd_yJH)dTn&FFY;ut9}qFcJv2S>ti!BBz$O$H%hM4;DFicmbEzoqtiY_-KI4V=H5Dva$O5VC?ujMc3$t6a``Z?h`wQK0QfguDC^#H0h97t;q|E6g~=6+w)2e`6m=idm;i$sjw|fvC14Ad=MXst2_yDoP{Uj=5NLc@oDwKJF-G%sWWY^!}bF0u@`PkwW0f87d;bR++p5lpjd?ZWCS<6)0)wqo^)nfq4TZLlC&0Ks;MC7+N5yA3AW1#chu`h6!!LXI_NekYbTBCl#PHv1{Do7G>S+$Vxg4K2N1-pD5h<7H9FJXr$!kFa?kWvq{dpc|$K?r2CbzWfoE^_UnZ1nk5<3kOZ+wsVgnkyxH5k=n})?1RPsF?8?e1YM*O3Sq6U+6xQHa;qgHiaor-h3YLsheLa8oNZ^xdpE6`cP=uTb6R79ww&^A>_{rD`ONXX@RR)T29MgaOnG<#CC%d!=lI4>KK3_Mg#M4)l0rQvfuTb(@9i&b1@%a`VIv+?2+1OR4-Q?UZ<SVy%BN~t_dDqp*I+mHX>Gz}C6_hQcsvS_XBeq{{Jdbn%IQaJn?ClzM>`uAG<>^5gxRJ~z3b<8~6FEyJN=Sv9rsxM1C9VRRU}kg>$F5L_>?F{kwuzytYWx|=lhfjBtj4JTIx*p<R`JYZ7QFeJ012^Groep4AN8)+DoFVEvm|#EbkXn$jgJ;;3VyuRq_9)?y+w6P<W1Q4rx~Hl$5Z|VJz&FOG3_?2yBuj%aK%;AERgK)$LQI6CCi`=sw)9l9Xi5+NR9_iq(X}kK0X-^Ie;4@ZOqb!C#%ePew!m+$yKLmt`9E|u@q|VR_mTmm0bv6*M^Yd?25-0ei<&<M6PC01{hP_+SBDxw%i@=>@=<gKj;Mkm;))KN28i;-AXV$qIJ8Y)eiLD3d@H~=T=r_5SZqt-v+z=&fJw6K810O?4G9dkbWVG-efADOt{;rTP~IYZMp2~ZQy1Ru+Q|*W8mDFDpdldkDUSjV!&6+K!|i1J0<P=0_u|78bIK1YIEp?YvBsazL3YW4ap%rHd>q*Zl`qyak95b&G*!Wlkbw?3@d8;E1zOZnNmtA5_{9On)v%M#u$q*^8%&;s{yV76P-?n0_$YtL=q7fA2HUwTc4F(SF99i-CIOZFw=!fXtBmYvFMeB`mdCtNPIpEiX$H|I2e)y;+4a=K;F#IKi#Y1N5<%%YW|0*Ph}<ett}#wJ<sE*c%nxl<SmI3alG2vr_yZMrru(GLUJR8LeV6n*#?AZJ{R$mnfbYhAMGN#6h*$Aip3K(El@G1yV<adqC^vx46%f;Fas@wqEN(;$h{Rc3TGn2b-AS)Y;1uJpHd^Ot%$djxW<MFY>4tC#t)MT7v+*hcqY0$u26<u(L$!VOva)_841y`km*P#RRNMa@xU-F6iJbUNmYU_a$?PCiliyJr>`M3P^i*<>|rU*c9=KdU7$mZZpDQ*b>QrJWE!WVIIZMbywb@Q-CN2;7G>S;zk0lp2mn(Q5fO2mo5;H)f5fedp^uDI9-J8hU6ll-A1NkWQ~cGruH-~<4`GU;w1I`2N>rp~0mX)6frBOeqhp7LkB~;GwGhU^)=HYRfJery^H*qPvo^G{d%EA9de+nYzpH=I<7w;Ln&G;JtexwdPTN8XwI3HQV8Bq>s6ZMhf+&?n)A7O4-6Uhf;?hn#_nqbLt?N%t1_W}=?yxw(pTA*tLX7QC_+Fp35r14#DXBc?-d6r%r(0!R^;}6%BNU16SAo(iO^#6HXd6;d3D@BylQD_Y$A?AK!GV#HL1V+m0+@?p*!5h)tFKmfEoUGZW?_y&_G<VIv$d6-uWz<kzjnCc?6X$a?D7k<KKn`1bim-4m_!6HnTDuUnVBU=g@)wl(8%C-XJ?bpMg~R(CiJnP07rLn<lWs=)s3qlXzfa+Qm}+fAbWQCZ5={nKp747Xdt8EsesVVZ50iX4+sm<Kx)+RcDm4|Wzui8A8)Ej)Ch5AIAMi<3pRihJOG0CR`7g3V4pxyz`*ypOAkI42mTJ9d&@l^(0~K|uT~w9GJ+@JVRB;tDR);9a)JzcU!@^Pu<aoKu5(bOuBZ{FehWT)wH~zIK66872i?O2Iwr?zxqJ5@d=(ZLHZlwdC55kLGjSNeZO4)UJOh9}A1;6}B5H%Hd9o^LAPbg^A@*kl#cN%)9*<|+<MDVf4PmpcuhWkT3oV_#N+T8*XJNr-Oy-O5FU_ke379fFfHJlzTY|C!N(&4lic*a2f|I5Z3X3Xgl||EBrYu2<737rD2htRif(t$oCB@DMjEZlJA5o0jMaBgpr%Zzfk))y~A}=yNgd!+0(xjmP@tEGCkaS|oIMGsFsF?BOBrP9L=Jdf(O9&7lJV0bBHWeDG3rV)|(Nq@!8Z}W}Hga%$B#adZSac|G+1OCwoJNfc#w#?K#12}cz$$9kl`%?AZaAN)Z8j}qNW}8_Bqbx4Gewj(RaG^?>2#aN!zBr{M&iK(NlFq2jZ&d`iLew(OAshVQDj%=torNvtZ6-yr^=oTli9>=YjX!C<l)U88`9-abFXLjKMsXBG&5dpU-+`*ss1)hm!DOOcNepC-Gi#aWA3ney3e1meT`-WHGsKIv)pgTD~hc-qouiTP?j8`Ow?9#mYSrLi%uj8wUM1dLL`qAb*4z9M53}aiKHSSp-@gh#1KXUM+Sx@M%hBwC(0OOjGD~~hVAEW8*_ou3#$r<Y%n>z^KZ=Epj*D^Xzw;MpA%5j;ehlGOeGQ`6b~J+k!!M$>0FU4lRCM8h=&E=d*?O{2gyS%WU_eaxKvb*w_1iuQ4~c{6!X93P@j9w5VrnP)}?uxjiua<8~VZue*e=4T`yet|4u85_bG?@LdUHRA-_ZYPqlP+sr*-2&T;kHtp#28w`x15&AU&nmyTaMbDQUoEz7lo?M^-aGv$2WLa6_qcloWlUw!os$65337Q`#d9m0hmS!W=aTKx7k-u=521sz+y54!c>IzL-apQ`55Z;Eod)TcgE+7G&h7PNldS`d4GYb~oER_*VdxAj^rZfI>lex2XGioLmE@4oU|2jaRxUbFC9v&l9~2w&CL;`iGMEoFD;>5*Y&rM6wA5nfhy2D1kVv17-o3E%hsL)K14Z0QL_ij-QTM2&+*nG@Pnji7|kj38m6fC6?aJHvKRwV!!cbD=uu?iN32HMfS|meWPcJi*Yp!Cm(PbUMugMn?vXDFA5%hl|l;(IyE7q9Ld>x+iY{AV2`4KmZgLl!yfKfG`w^(lE;Nek36WP>IsRNy5fJaTJ(>P=-eoW()%i5W|2F)DSfQ>G+Dg40i>cXT}rb287RSK@rPS0KQm|<kFBsL&v8C(0bY{V<T(G?cuwNz-moMlllATBzsQjH1MMz$5unZE0yR%8r2RX9Zg4E$+&4YUp91M3Tw^@)C@su`Ys9ueTgEqZ&JjV-B$J<I#8le!IyVWog1>e11%em%{#J&1h1X}6vKr3_XeZvD?%0f$(+ng@Z7pRih_l#+!=IQs|~MfVZ~+sD6qAQuIwQo(rLoG#Otn8SGs<Q9Jd1`0`c3$E8@<b4m(GblLcbc4a;A4oBkij-|GO~miy>tFJw}0h@t2;#bD!|#cj|xfzJ8($?J5Wh18CszIN@v<i{@TpgQorydB)gO3+eQ1xnHpO#gwQe#Xfs6vIPNT4Z)}#pXClh1$&1?xxp62iO4<uPAIVwLQwM!=&-_D%7g6iImCFacsZ3)k`VZ(Bn2izxe*xgi`0#B7#RP2cj^c@O!HRqN#_Iw;U$wx{8!P&s^RtH$B<49p4_JNhDPm+kh%bOja;;3d8PUqA=y9X(zNC%vV?CXvE)G;cWHI>UtJc^}pCo*{NVJ9IC?V#lWO|su{fMLLc#k`hpMpgam?u5r8PA{VsOV#$>f=2tv<S&{Kg<9GNUJ0Q$)vB#5K;SAKx*0f6gF28F@$WutqT;;?4+(BCQN;rKO;?e#3f0JN+*Rf6G|+-Kyg@rToTD0al)8i};(4@wsdHbA8E@{50ohf!?d<s1=@W?gy$6dDBfNg^>`fIgaKht0=C=2L*;rByf$I_EJWr0Q-ZZzdecQgA8tIf<1vh~3Eh3{jYdZ#D``8`_{5KmKdpQl4C6CptSiyW=3&9e*kck51_L{l&*F)=mpjbx_AQSHsQzZHB~$6PO^VUA^_dQhg_8N(W`m?WaL-g5)h%Sdu-FCW=cHYG#Z%&LHB|t9O5nyZ!4VQzTiap*hU7776=jgDp6s@?-=koTh!mW1R!Gbz`GM=|*K}pqCPWQ{rdwp5C)0dhhGzt4N_eL7<F({OmZm3g#Fp_>2PnK@TpP?V$(BHkw=hY*I3qM9mEHNLEp?Tw@5j?(RXkJvwi!(bBy!&MB)3<nP8p@=k;b_G{09V}Q~nz~tEwzcVUrx+*0b&vJSC3cFo#lncpQ)@|F5+-3jUN|+1amd{e;+lJ1C;A!>VQ46KkOifZ;pt2RV0Wjo&oVP^~-$XadB#|-<?r+6H$BRZYZcQ3(QT-UXkuy{?5@15+**R7JU|JnwiN$J#hWBPzZeyn$2=y5|`4x({obAOam4NgQE?0)58O$Sq)3}%bW9x=lJk#9VL9`6m02&$!`N?48d9^hr?0=c@loF~DGSd8kn5j}eV&{fW#BfV@Y76HUvp3nCHPtHbbp73e=T>VpTdio&E&?Q=XMA4u1IP)4Xw2Y52{axzefAv)YeWKDqN6uVVHht8`6znAVFRfbxZq>632ug14RGd8WF}QymAj<+Yj$s;wFk-i6L*lhQhv9l6f&_TcK^%(y&H+wl3#Yuo40<HDEy<S-ZU0ArpMD!smOPQxLG%cep-x0SaT1r(aTmo2(iV5-p4l4lgre_4sb`ki7;C}m#0INWS%*%qLLu41oQXXsF*lJ8b!?;V&C3USO6xpF_~42pyV!n76RBoInpx6zH<}fr%1aGRS^?d{{U?kEF7!FyxSM8Omr@aOe{fgtr*e5k_euYrC;y^5zv#PZ_@xsyT_2(z`ym}JGED|AVeFX`l~$5<nQ@at=#JN*#OEm`04>05!<hw58F^#Ux?OogUU>dMDX!Uv2ja5*U;rc`*_-&BT0kwD!1vPKi<P{JOXPeh|pX<tbA=H1l|(LEp`vRUT9>&bVN*$t&P3t&kkHl#BC5TFY^DH3r@6@z&7xsA|=+vOYOgMqy<FzR9(kf@B=#0&VJMLG8a<i5R;wdPE9GLQou%L_>ZwF#k?GKsgn+Oyj5w5J0Vcq(p+YO*HelfNLwoMlcj0WSuec%H8nMGXyJ<JSN)qb>;8WL&E2Mvqv9k(LogNZaee>vikCof#rn*MuAA`!D8fndQm0E3+J|q$%X9M2=i~?n$6HlJAOCJS-pc(*G$5x$C2c_PXJprjhNCxj&M;{uN4_LB7e`(Zrdc4llLw_9NC;5eJLWh`B+G!+UuZfx0f(z{#kVcK74zATJqwu=wTvoKryxfDT37t0xh7|MDko5nby5I_`eC~DrJh%ZaMgP=*^$gon)!51*+>?c+cKyrpkZULrsoO$6MT27u_i}HS)~&>^s^g7<oeqEj(jnEF6XvA5Yui3OFkb_m+3F3sp+pYC|?htgNgzaBYC8bldyUoY&lX`6Y#U3AEt@=IE^7PP2`vbCEj$MKnpd2qQvz18%6L}4(Dt7WxNv9<{kgVi!l24O}AH9BsZdAO79A1WQs94!RcP(v@*YV()<Gt7&>%1H+njV770~zZ{jVF7sJatdn)b!RuVEBdsx5C7>@z5O7n)4!CmhD5Mo}OyNc;-tWlBirm_N7G7rJ?F<jYoI+f$ihM{d2MJ%vOsMVY;P_@7>tb;xJUSiI{OPL@mAD-eara9U)X~{zV4vvAMMX6t73hPt2*@N=Ahq_q=gCR4n7S&i>KIsTB*a^LNW!Vt&>Fz7)!f-fv#KS;$GS6aK&mhi{&A1Kk7>O4+ae0?SopmPW-5r7}yBKX=4y42if~a=1K&Rmbhsel{?sdZ*j(Y25zxNf6m$o`VqrJ9KX{RawJY!>RW)c}XWP7m#(KzjLHVj!ntT~(SLS{e<NQ0bQ9-D*m*4sF~;xX!KV9UUYUlO!<#Hvsx6|*m<S-~&<O#V6R`5@@UE>KB{;o35ri@xjR80yn9gSSB?VJg+8W6H94%~NX*Fz6q9Xw<lJ8CJvT+Z8FTC<9P8Tx3^Xs#X~`WVRTj4LwM<hqH{~8!BE)Jj@%Eg?bT`r(i!TEI-|o+B}uBK1>M?bmq;}izm8G(ajKRV4xeK5R&ckPpmk-2}HeGMUdF&h<KA&1YL=zTk!v1k86suyr`i;G@}lxlGm6Eb@}b&jJH;tE^k=}%a(bVf@zHbk8gpJ$BG({r9bx?&^%D>%O{{6S8yDv%>;nVsXp~8c}dV0f<m+57LgVU90)588Lwn+g}{g}{WlMsjSTZlsF6_P(Xd-YW93U6SWHiMazkjBe=2&C{aX)DG#H8{GyXI0gpcNZA$$cCfd4N{B7VS61@cWrb~WVGRW8l>u(Oo!j8s~qR=gicKBA4W7)Jama^O0IZOBU7g{RZrl>ziNv@~aOXf@R3dg{S{wc;^Kle@)muc#uJ9+XDzTmaPk*caJ}S`Yu>^OsVI(hgo@etiVhif+4{ul<^bG14naD_Y_~@)lFU8YQC$!_OU{OfIAl9XwP4R1q72FhMlVn=A<b0ATYix*w^c4X=t$+;}0x{J{ZXW>15NADsr%LJ%dSL!hY*!9@cSXe+WBS3jW%8<hS)E~Mx-rhAWN4G&r7F2Ko(ESiv3>MH+{3aIx2`I|FQlZ550T#15U??=5hts;*Mw`X<tL=0g7O+n=?3v%$XSO#DEe^lxIr)lKtQwN8o8>}X3#A!o7r?smm{ST1_00P}*-Z-CU)JVVbaQG=R;r{*yS9xdK_G|e7r47~%yn3{TVHMLWdbgcucm91YX?3eyOZbK-`GnCS;s-%ZQ{}rcTR|p~Foc)P#nK2k<7?*YX#p_QlVa~@aRmnxiEs~;NOmy+i*F&ccQb;}0^Mc44_dILcU!Y3LCpod`s&Igw6l093Gw+Hp4f?WUe?7+Hc_Y@VX*ydv)ijSJ<WRidE3n`#p~xm(lYf<&W)x?y8(dy@Gh@GZ8yV{K4jYj-r10fp&Ctog63I79MVgqEV^=>*0>%@-No46R_epwZ~!SO6V=PvaxI8m(-KQ%I7>|b%L3KnlB=;jM9f^3m@?TDHZ=tYI?i0F+^#F5;+o|e5z__Uy-FF5KhU$S+Ct}K{^}MIbIuY{R>Dm~VCUD1wbqn-ZNdC5-_|2?)UJ%bzl_hOcE1P-nQsHsmJj#h$eb(Op*3}H0T{;O$rAYCC`x9Xb!el9pkOL^GO`?^9qxQ+>2p89TRDWd_ZD5E7ALHst*BE)h?!_xb$L!oWmL@Jt8Gi(MAY51`pEnfa9_*vleLv<s=Sf_!grsop!u(?m#C;Mh#J@m`zYD4Ar=mdy02h}>ZS&-c$4@v<L_;hyB7kW--ur8+?}$`-Edn9*4foHUsXw49q3gx+M6mdwy5%{e+z;zcAoyIL!s^IV@>T+t4ia%YXOdcb4^Pr{$m0GHdK<G6ygKUG{{NR3S$2yPR8}Zgt8YLD=+jr;rM5WO}#-vWrN}M{a_$y425uwk<t7RCny5vI$-CDqdb2SRmnp<>N5Zp@dN}=Sm2XINKTA-hPYbdI1F(IU8o_-IP0;K`jvBHphdqb7kEk=WWJwD87Fd{dNFfvuuio3%r*R%z*1A)c~U;shTBgRNH(UH;VW-zEranPNm>~4FUkhg9)Lc&Ku}VG+p?mg(xZbidUGqgH>mBKs6FjY*{t$0W<%L79t63DCwFhUkQZSA&f%A8@Q%dCiAI5tO4>Er7Ss+4k1ot@hC7j+2Mf;)|JX6m)Q|OW?uCZ!yz3TNRjh0Ph49hXulM5bMn5+8#fN*fxm__65koW~r*{YZrZ|*7ntI$p&1}j_qrQveVoR5T6$GZ3+38z8f%9!~Zg`LQVbBd+Qj(i^lvN@3VF=(ejPQ52JB63BI5Q;PNv31;8vbNRqZGmxdQ2RU_R4C{K(idNt@61!CV$3xs(fe$Mc(aF5SjsmR!5y%tBsUJ>g^soNB=!d8%c~XVi+3URVJQWQ(7#KiSIUwQE^S2o+8s}>t;=y->&(CY>Z}|u!&(uW)?hT0TIyvoEs4&vEc7^lk{71AZv&{a`x9gCI<F1b{|``aFjgb+w9swS1oq=M`+xVmDTdK&m<NRtC^0bnIPw_neHjbWnmy>$~f~#st8gAQ^bOdy%Msi#fmHl{(Ne)+iX4|hOMbkO?W_nX*;mi3x6mKP>9R{;I6+T5~OHdd|9`JC*J`k^B4;+oE3_Z8Js->4p77~{09-oaO0rD04uC8fXo38oxZWlu}zeA7Y>7|9F@=s&22pll!9(cs^NjUhUXuK`h{zCp)faq!yr@@_)f!aRJ7y2JTcF$>OUN}U-<34bsV2x(;Un(@SS!62u2n<&A)nI=}g7zO)P}+FN`HYnqz9ur4$9upa&~%NNIM%nB%bC-E51}U#SfK_XhWutLA1e&C|IqOd-e!f@Eh3(;q`LDO0GFx%R+6tKeD;Db!LPs+=q|qI)v$mt58@9aq)GM|<QF>X6^rq3Q3rVP?5AK*c72TmE~vDBKV8u*!hiKbMW<<ERSCF}7Zgf}wSV4m<fu(X7bnzH3lg#9%nwUQPMB=AK+284V<L?FT#={tM!Zbc+@hbK^q1e&Lx7W}Ruh=zzUmK}7;5qG`k|&lUws)-lAV3v|4=kr4L;w@__UqX*ng@_%Yt*A=;04I4`qxp2GGL2hk=2K+@E1#@crbBU?STf4D%)W<>TknH6e1^IL)AyZU!k-<;6Q$JZACTz5Jt-ow4f`5hae=U>3;+XZ@+0&q8E_wonKJ{p=R6#9sRWF47`?@AkG2+F3ZGC<rzYkuomv?1#iM<KjfssAsx(6}^`1cO*!ZTtraAR1K>l}srA$Q8G5KF>TsUb(Ve`ph<uczEq4$23Q*dN`UXCZ`SY%1!(7y4`Q{gdZOxwC%!;noBz4Onf5zc8UJ^i6y}ap#Xeao6)$md6$fGnL`oPHPu_97@LVJh+aOoJ`@BU6C3a?X^OF_0c0qwjyz=7q|3jL`1yDPt482z9#XHhbv0s>k(kqD5z397M8Ubu(D%X`>;}Ua+#-3p&C)wp+69xibLd>3OE&?Bpsyu0_fr*TV{XY<VIvT2boH_Ny*@@<Be<>PX21^ZAlQ^u+7JvHb_kz6g>I63y~(F<unbHbK?juP}{e%Ws`AyvCF{>n`{LxI@3cE%GZxH;|mMqQLLj?lN4NDSw}1!(U0P4yD-U=m@Xc=u<<&jSA?MeUomdGlEA>a{PK<+a7p6+iLY=2h!S;PrX6P^8<(#D({cDm!omc~q|}il`41VIy3dxS&A=BGfgXfPZSNEhF_uAF)D8bKa{-#~#Qj8d5h=kKH+KCXSist(4fBsF!luU(W2MJM1_vgm5L>VL@YMf)zSoVblpRZwP;riUR}z{qe=e8Z8M##O^ArIcmmJ<FwK0o<L9U34hp5yq^U;6Jp<g7@B*X6LZRTF>%r%>YVWEgxg{-o_Rw=G2P&|W7(fG3`xR=QN9i_~9mRML+n6PGGln!^$ewKoyR{^4yB)6mdO<xdgoU+hBTij5-nr9LDLM*j^xlket4=0kr3JS`9lbpk1d$+Ft{I2{133Xx<CM(iM1@JfaTwC-_+Pnp;Kp|FaO7!`f^eR!)siF+Co2vyEhmI_ed?a;IRj`_HkRWhVsrDG2b86!=I|Ng$=z^tLsFb&H4U{kiuW4YQ%yVxfwFa-KOew87V=blzQn^9>yX_Bm=-SfhO5Fx(eotrqE;UG^jvSPK!PA4208EUDrtKWWa3-mBZdyDzzO+7R&#RYq!}(`Z=HwIJqY65dpyUD+!Gba0^qxiEx_Psk%)*Ai9rG5)ouPu8%4S~<wE0W;jC(K=F2cC!+7Z8<M~8VtGi}`6!I_<oOIEw|E-xYYca?hYbgxQK20yb<_V59A&k<rigcZ?0f){cU*A07Ym>UGMe!km4#aieAqS^ygVTO037*=z0_2_I%d9dA_mXhpPd0n3wpf(w`)LoLw`O%Mj)e>A})r$PO1jUB5*8!*OH?U?c2`{a|m8gGij~3NK!P*B_adiiBbL^Hdk`;b(S$A>JKiQX+KF9Wrzqw9C1>Cyk+DhmDn0nEdMuO<l4|2vI<g1J}l+BWDYipXC#WYYq<2ZA7_(J8ZIeZHi_}7!eKv~2ym%b;_7dyD2Y+gyzRw^}q2j3?xS<bj09`=jl#{D4~tk8bMqEx+n99ujD54p+bitEhujW{{WdWQl$AI|Iz4*@AKEap$#J>i`VFOYgmOVtj;`iEWC*{UT#Qcaa{7L*lXW+aq#+Lw!MkdFj@Ak`^Df{e6EbqHNulo5h4s8|dEv*m~3wnVA3v@GN=w-7>YlL=igI#XN%M1F%-EfdsrX_l<swft%Ob3fL^EMr#<OBgJmGd#f$G0_@FFIBHHeKmegL@f^sZ;X1d!8H@@%y7yWUh`0|fSv{Mow_`=J5;O23AKi26!SVK;|)lXuci!?pfa@QU&yVoS%7EI+@7b|PhhR@x|>!MRSf-#PiAOpN)PWPz@9P=H*AuEFwL=KQO{V09Y(+fvO36;kxxuPB1rKTbWBFkTJBa6`_cYaZj<^SBrO%+iL{ykWk>}nP0+HEm?Qzw>7xFNWH-_gwkW*Q`%Ho&df$=^OBc20I#sa3cblH*Ol9!IEWL?5ps`IRrla(!eMSiDY+HjU13D(30&OpiGNz_Cxz78ce$w@>I<l+H4P4z?X+X@g$k?>z%qpUp)V(7i^?2UVJ0Dn}gS60<X7L}e1n^xe@$Y2ex&N9}{MBG9*uWFZf<_mju7u47ZmN=_^fQo?6a>kqG-zH8gD}ydP_#6SR$a%CWR#CG&Z6o2KZz872NUife`}1V2w>5#7Dib-STqHCpsB$+*pe`>Jn(>J#|x2IghwY~cHWVJZ`j>J#Ja`OJ`Rv>whznzb!x72MR*xxaB`pZ7I0xt`#=y;<(m{>f@pk0JSgTbRqy@vn%K2@vM`^Im@S#A9)eWyOpQMUL$(>`W?0=Lq{^aNrYkFR%|#?;uCtb3v@3&wS**!8FGFOw2#)qo74Z^V7g1;#A?baYJwL6Qcr-76XVuaQuq_uLm)mBnC=up{#H@dJm`U?0wx6Mkw-MTkDZIh+)wM0yd2WY#tyodiRkg5#jJCbtIoViC=L{J43siGkL+pErD07{-X^F+byJsq~_(h`poLHNh(Dp)hS?0*|(_ZP>S^wSotX355gZ6`{A?oh8%YJ!*6x3n$AV0T(GHaYh%(H%R3{hS~4fQhshDuQfVkVw1bw~1PHX-s*7a@J_51Cy6QEm7Lo9~Qnj+nm0r2<#wGuq5aMN$cA*kU0&FkA0aN<9PTIn+Rw7N|34K?I20uu-(+F_C|i0B_yR>~B#+CL~k`IbcJ@OhU}+J{@6Wl%EHT>2so7$NV|j3#=Ca6BfhEw>51m!SJfi1m|VcLu}sER)VQl;|}y8#}!^p9Zsolyg3j*fmqQy1<39qTjGlD<+!j*LT#M&CAN}DHS<_*l_3O(wg@dI+nCVStsamuQG)V8XU)!0AR!~as<>KKNJ0T~eAVk?>(yK#s2H%rM3#yio#8b$ZbdE9vAG#_Oz35jfx<7o{=WD!fZB&?7D(rl0A)`oMCfD(XWVkT$rC(HRdyin^->E)LU2ol;+TrVOgtiDkz2QJm)z^np%9!Y26XEG;;KC^ba3q@2q3eMe%C|8ZYg8Ma5&QcbsNb<5LS)`NzI6_0wi_ws!z)AEFio5r)b{PT0USrL4{P+<DK6J0qW7L^+%p(?oCQ0KF63pTetT}Kdt32W*?U;Z+e*zn^E&~eRB3TJm&QV5ocbs`PIS#rGt1d#?O(^^faPS?b`lzxN7cSiyO*_n`Dh7|1!>HOTDVZX@8`sKg@06>Y;<J0B8o~k3)i#O&4u|nQOiYcnIv1Cd~xiTlw~-Oote04Dgovz}MsSjvsM>Nw;iMRlXH&a-VKs)0evWYmhOejc(f+XK!J7u_^zH)WiZO3PsV0yrz>*-&G36JYt57(J-!@ncaFS;tT7+Gk<wcXtS)|0I<SHHlJDm>py-B^q<vqh=2qi%sTvj*1eRNqH0=U6a1NDo`rg0wXXpdl>dH{_uj__%a`0->@=!I^o7)Pe=UsIwX|!$BG{A4Ri9G3vAHYCSD*$CUTM{v-e+1H&;L1+6&}_H%FjNHKliEM1ez;Nfo-`j(PholpMda=&tTbTpi|xWc2)90$hF0_kmhIW!kPt`)}adZPA|ziUv5XNt?N{=sdbW*vXgJ(p+hly*L2F9p<3c3G|>ZpSd);%*ww}{ZD-=q&fxHZ=KM-{ytcTsJj674>4$ehxKmCBW&@OCNK5*I8H{T^$8?}ukR>@$I7P$_PJwQ#r4{a=wa7r6c-UJ2MM8dFZYp_0Bqf(rYQ!x#p&DyFP2?)hgzZ`ZnQQ=Qh3rRxV=P3acqGz!3awy!Kn^UpxUnc&id6uCtPM#G@ElV*(ra10OM8~@0QfZ2o%Kh4+5Mu0b=0F$OF?DlI{8kHfFPeKsOMY!h;nE4MvV*=d2ycF9eFx59sDo@o6QfX4Hjnfs8UPhu}X<oXTfz-q(q$#&l;PJb<YW?Y1ak(C5CMf)N9%l;UEm$C)jsqF}0RZ4ktcTAgI!}T#-b6EdRvC_rd|ua3TU-;B$!T>q%uXb797OD_cEmL<EKaKnKjM*f2y;xWRmy@cFCxyIpG8nI#n6UJ*i9PpI}j5h>UTqPAI^z$4dddh4Dr#85zJyvhr3%@MtE)47q#%1YH>tLA7~@mY!r-9sH$0Po%Z=JC?X2cWd`f?KF#t95EV1C2#NEq!rmD-B_0BSkvv0NQ-!E%ggjL%2dAIi<LM6ELDb;-O|@Hdu^5#%pQZQw}T?P&fOP2{G_J+B#!^n-5Dx|6E!QP)(A(Fq>cB0AFQvZ9dbs)Vn8P?Rp6FSvvP2lqNTEt@$;jj`kfh(A8HG61~6sE7G=bDmCQiy!k=snC(wAqeou}8vLMbS3K@BPtL$4PFy46wv~0A;1E65eUb07sht3_R(T_Q`>m-S`pm`1=E>=Pd|N|23@?_FmNIcrw>Vr!=YN4;IHOc82u)wuNzcSdVKw+<qTsBlHuvO&hu{39t;%c6H~}$N0c!$mnmmWaLbvWXGIfSnl*@3d1lcQUB=z>CuOM}*i7A;D{Zq=Zcd;&GO$5a*MPnFXW&LSD&Kd)w_nP?S%-_2Ket0XUJ})x^?U;QadQxFdYA)NR|6|6ul212v`v_u;OEWWp6|l=B{$RoWCGkMvx586s)Tm?$&+_?>9QXa0cU^}{GThL&;>u)kp#?>M&RIuJLa_2;sAC3HOgKRi9%s>=F@X?E!teQZ8#|3nmN<xi?NMFDV!;hQUsXNEwkDhSeWMyO`heybItTW6a8YVH_`}{zAgjT-tiqV(_*duuCf^yFa&b^Oq*s=e7`f|LAU)}`^AgJ7KR`*Cs42PfrJ<-Ho(j905ose(e}(}C`#n9$4%N+EygkcWqLSkIdzM9XzQuF_rulB>CT;>@|DD{g=kr|WRpY!%RJBSU#Hv;=14=LyQQ#egeqC0+A6j`C#@!q^v)<aw6Y3Q`v2~y#3~!u3`EArGlIKlxD^Z^O4Cvo-|1JsKo66!wWSny0_*`0pzsfn&ye4baQ8!$%aH?Y<&B(c*e;S>TxrmUQlUa_465>1fmk}^INXbIEs(e#z>`6@fFoFS$H1*owqG!W|x=08<8ztk*SfIx{ghH3a5awTXIW{w49+ESMTSkB%!N(OJ77ebupr$0wv%Z&wYaBW0ElcDMUJiatGbWA4z_)3hPKHiWicchNGT73)M|7$cK=DSvGt^avuiO*=DTlz;SGjm_oy39!Z4HXyw6tTPpscVCzLcHsrKDdp49FLN{APF}n_-Job&N+wrGVYZatow00mc$&pMu2U<C<Oqa1^Ls37lCj^-Xx5f`LNx)UCvf`=E|RQR$&&bTfGi@{CB%=}#y4ac!!3I>>%(=~COQ{PX0fYm&Ef<Et|H9|f|eW0A0nU4qx~#rZr~WsVPu@k|h+O2XiCEh@Qrv=yd{%+|mnbd-&_`N`JFj*c_mIr$tamhC?{2h{mi0Y7GbJCC#fKZ<)!8#_r><BSRuQjq55ABNQB2D@N~rW+1HG23=mN;gu~KifuyJ+4>PXpG3nDsGAA*adpk_?=CHkfNa(2C_kY9bF;P@q1oOIp<0VqSsnQvTi5RR=Z(VmT<Tt@Q6j!ch7n26JY`9tpDs+jK^!fU128e53p_UXw^8ym(LX5N-4n{7}F{bTiQ%G3#|E(Uh0_2>f`KX*5>U9Q_JbIfJ3!}^JtRkU!@rJx!+*>d7af5DyVP{a49c})X}!L8Tui;CN;X)vlt3-dp{2rTh+C5{jb4`-#V64R7Xe?w35Uz`}{#ak*=+}*x5v7BoNiPyN(ec5p7Tl2}1ye7aEBZ(Rc#>|JZ$vKzbk{>hVD+EX|+DO`XNmx0kUYD!PPy7~Pdy+rN;$*X*<e8y!msI(ghgmQZeinY}1bVSl+L0V%g`-Y!jJyOVA7K1;U~`Eb_TYEQbqI_h}qtnZ}lxwvfsGlJC?#~2f(Kn4w?vz<<<uZZ?u-}-Rqh=od}w(Ce-ZZS^vGk3!#t`WM}3og8Q)F1wf0Nq*gl_(><jkPgO@;J_=`so?|QmFgx-latOzuB5~DTm^J+O>s|YGP+ofpgllivN?(_fM#xK&)uMx;7l@BIcX}N5vQK{NV(_xzY1nFr)-4{^uHlYasrKp<l<ef|tG8b6GnpW;~VRZ!I&f5?xvp+jPa&VT0DwDYd%##zTl>rPfz^$_CuoN+qkl2~lFeySdR$>#l^e!hfsGcJ3EBoVP1GqipWES*f~n+dY^_M_&T8IwxO@+g@jJ5kAx^Z8Ks^t)8)0Mj7-9SZ$Ao;Cls*uJTUkv_4fGHVe*nPqN8LTYImU6_}sbcW<G5J{{~JIX-ntPg#PiNaqXrwD!AUp!^v+8Wjt*-NUGo8LC9v=vCTgZQB~@<P_7~Dq#WGXJGWU?vK&zAd0_r_o{pf&84dsn8&VV!U%r*_$H*C7_iNkMuL3$T^P<kfAtP7fCfM_EH-X+WJ9a$MNZ(rNSodGc&YZG?0Q@L+dric`Qmm``hn|T3(iH@oeDInL#sJw#>%59OU|o}^!j%{ShCSLHE%$-<N<k!FXbo)3@!OLTAoA5Fq<@e>h_ED?p2{d_S=TB^wrM|bS~1CG(Xi1+Viwk*x^<#8U^NeQo6a~i~^blh88lG^j}L|+U!){PDEBPF`Uz&SK%{2V(9y6HTauTB$v`sbm~LuiBoyc-*eNHT7ht|d;}l5Q7>|A2UAN>3ypQk5w@R)g}xG&nElTzr}fJKA4B~yXaY!HapIerSg5wleziJ9rFLRph3~N#DfihnzI`!2{W=+tlrS%+NDI~T{K498106kf`p>`yAins!!68#zBssHv?9r8S>LJ$F%m|2ve~DDg(L5QummWBbGs3fm0R7zR6PJ${hRqDm?q&`vXPC3_#Fs^+0=-Vpdc*Y=c|nHHZC@mi=we$3mMGKhDD?*zL}sREfC<&LxiZ=^*(y?R8?;5jZM;+4W9W32Y4Px7NZtKWMRbulJy(^5e&-0v`nm#(%u1-3gyvt?77<;X%dp4QpC7LWiy#L{{%}R)!&H~Gna@<GE8p5wx7K+$+4wr&_2s(L9;*x{{Xt7BBC0V!8C$j0CgnA>F(`*PBj_dP`2=e#>E!Kk5iO%Mq`OEB#@LvR)5IYD|M_D8hNM2Mdx52X6(as&BEk$4Yir&~Kn)K?TCYb)JI!QauLzn(gLP_e3JAaMqdk?C_|f}6TAC*j+O9NU&!EA>Qe;3Zi*j7Cf!$GiSXys)$Re1Cm%4qZCMUJO#OpdMkign*bKzg;ToR&>oPaohy7p8x@m1)j4Ll{-t4z8^Ei(M!o}9kc06m#~G@cHMXGN6rt2D?C=As4wX<<j0{Z46e+>txnDW$KZbC2Pk#aJT0Zw=ZA{slmLNck-8nC3=asV4|=jn{5FWyaP_^Nk57$G&a($3BeM{lDdKj+4Nc3TCY==vLl8bZ~6O6CfUTf<Eb?hpYc$CJLwf_@qP0F>ydcAM{@s7&xLJZ2XU0@wjh}#2Az5sUQi4W`(OWfnWn}{RpGKh7iwL$_aN+s4e?Pdhy5Y;pB|~NCR(T>x+~uiGf1*-#gp>WgN?02Q{xhs0}cWgH=x;&zXI=3S4=~vz&c+kk)F^wk*X<0ulSEe2tfKOh-h)_oqJqnpy&cy7U>^X0O<o1PxvsTCDxJ3oSygvWb>bOUFEhDr#+Pb}nt?{%pwmuPHIJNHDyIc}UhwU^7qx;!1{AZ}ozQGdxN~Vb!?OF<L3&+&i01Z5ya#sNFmHeF%2)bQZ7N^DcB3DVg&U2h>A=$E#2S$}U_598ev^UtRO?2ejRI!2zc9sMp0uv)%i>q1i0yWx7_yVX^Al3#Gx=CgSm)+u@}ei-)k$sQp#s#=fnA_`CeNq%eX7ip9e)Ql2%uRB;F|LYv7V&9~T)RE0nkJc7b7$&6dhoAIDdh1*DMrnb%K*OBJ1SL)W%5&W@?M^xyzHpb)=LLSH33ApS2HW;4x#^&Q1VRa!2mgmNPAK|C3o$6ezw#+UcodBedg~+2&M2*DX?dD}X+=q!pX`b`A@nkhS68tp6-)RMjZF|QbAI9EQy2n~u_-)wm`>4&tD64?aPcxLm7M^C?6H62DQ8%gl_l!>E$@A7Dww-1E^15yyLFtmg$+0$QaYph+1Vk5A_|?D_eB7CqfosQT=*cJ$$u@uAh3a78g|g{7BZO@X2-x54NC)Jyytxou{i{iX$<#P5=dAi417_T9HsRhEYG4|lizfMBScA&DRFD*9W_{52Xuvp%s;Gm6JoON9k#})R<im4DMHF6}WT`}8yY5SvdNRnmlLS+0oXANT{?|C%`*z{D^&vu#SqV%f=DRdXH6VxegzwrpV`V0tGfm4Rw{jj~05J<M1}dh$9<!W8j$J+{P7Ound?rd}Y}g~n58)i<Z<wA5+2qv+N_~*L+U4`C5N)x59v?LEy<2(CfPercNoSr2N5439GysFAT$d*`SXfV_`-Xn+!534g0EA$K$llGh{(aC1hwYh?42r-!UHuKDM9dnxx*^zy|4pFHCtl=oX}o~bi7snb>9Cyin|8HqNXT;Q<u%E9oW}wu$=xLBRW-_kzb@=K$ImHpSI2)zOF#PIa_(gSHlr9LL+dzQqKOZB+M6b^NwqZXuFdGgmyQ9R7<&4>J1sb-3h`EF(=fKDLi``;=P3lMoAjOuSwqryJcqxxX0%wf*go{#jw&wZ6#Wx7wp(;z>VHJPsFvg~L{}IvMu44=K2{S>OUzo!4P17y6fLwMR0lWCiIPTWez2I>i%zS;lE0?-D*8$zW0xS4kFT*yy3FYWc4i{$q!^AtoD~xO`s=3UX4Z%{59My<IcmxYMqubeq8uePttHJLlOf)u8=PuHlixv3J#rc*VmxhAHb@aD9UtLPfH*wR2Cx}2ib|MDrM(eE3{Ws|G_{0&Wtoc!?AQl;q-tPh8lk-dhfD?#Hg{sYQL^lmlxDEXg}I60WtsbZ_P~@UM6xv=TH=ebUUu_xzyrvzNsumr7CV&{YswmRfyVGFjXv?Zlt#6v!4M7wqru4_&@p`)_TjygEWXc;qB76_z&wd_S3;4&Ld%(+)+rig&uZCpda^pGSY%c;9L{N&YBei1EXtJYB=&Khpw(#v7G)beg8*M!B`i=Zppb*k)a%LojG>4OyC~L92kkazCJftRz1@yEhdHcry7+-GeSlG^x<5Hj4BC?s`h;wgi@F_D8%<@8`ASx8YX=zQT7z!TLbt>0RXr!+u>g`22Ixo(ykq~!m_`_VhLQ)0_FV=|rhH%Q{9tmhE1FpQD}j`^w|HxcV@9Sc)=G~x`1dG!naMM6iwdz*J#E=xZc-gfcS_!vMxWFz3IP=&+JLDAzLSN!O6)#rQDN^v7Lsl$3VM^55>D<#z{P~zt)UqiXh&)gRf=J;2t`nZ@+?6VPwEAV-t0|GT=yi2^qGp`MlH9o=g)CK;d}BXlbnVk<pw&-DLrzUdrO_u7PR~@_}_nVni!8**x?RnN4*6S8KG0GC>Cb$8yON&gZOMoTI@lvxm@_XyR4((P;A{wqP6RoIm_YAa`>ZwB7w@0Kvw>T(m{$1xYb?<LvT-?0jr`x*t=}P-G<>EJirjL3G-tFV<x6eF!M%)ZKhMpy^^=nZ=Y`K_EMK>sHC)mwnCw4R+_U3b652t=;)azWbwZ{WT;*Cubgg)giI&x?G$mr53~_9Ijcq24YVsyK5JbrKb;Pkc2#)0$yL`C=+FwycQf|-v?eYz@q1eG07*);Q*xX=8OEOH4vcm?<9O5}Ug@jmey;j#^cs)uX^m)5Bm5LO8DfJPU8Rj2GoD&2PdSh_pm`X^buoEq+Sr*_EJ>qDr=u9k=`)Y7;TrKT@H^R#%*1ps=-$Pi#?bX#fE!vV<Du0r2WcZ)YLg$pV2x4e6fNH8(zsklX|xZyyYoI!J0ZKOKIE7oeYpc}qu6tJ+Utn)D0c^K<mO)b+jfCsS)a(aV9yC>Q5VtMK)mr-20c;#$E#-pArFa~SBAlew5rNMZ?SFc>*={B#dOa7!@Q=gfU_rg&cD6v)q9BagnRCs9ZV6@@OSZ95m>f;<U*@ekOys}9110ysrwwJ<)*~vP7|}tUnX)i{gd*pkF$Y%Lw8qV%Q~i=^<H~~XB_)%uN|jFJQWCUvno+_j=&1WxyCK$BJF1a62c&Qq)c7E%I+yo<+r=Kv?GO(Vdi%QBGf{-r}+UTgBu8(ZlW}tx6HQC8VHDo(IRljV`L}b2E8H*P0qZ%{fWnET^*hhWOsu39T&=OKk;KwMVh<0*9Q=?(wRT)uMYWHX1?5MNE0i<_cD7oziYu;y)V3Exg6z2{d<g)!GY3HUNGHe!|b^+VemRz<Lbv7Bq>7-*&23?>asR0(ereI8{5AYWPmo!U-;NVd&`qs8UqTeAw+|_ZDQ|qqZXhaRPvI|E?KusX(4P7a8O%_o>rZl9)XB)ri@ih&x>R^ZRtAa61Gnv-UF}*O$*h+It5Hvs$gapuax8Rlzap(fZw+Td)jjHi|MDO?ZAMhajR{K4(rXfB%!OWEXw|@4LHSh@{Qq`4Ba~LgW8_QQRxw&P5<4b*FWbNBu68-<L}Zl{w9uBD{PtE2G-Ht+@V<qo3Je80#Lg&XF-$=gAIp}#Gm9(g$aYCv=n%vQTuLFmvyj=EM%_%x&^h3C{XYxcAe7|2rMp;O*=}H7zOKi!KR#8V?<0iDvSZji!U8P@_&fjXNFEFDo{oxeofzGXPxjX#`(14oIi+_TR7b4=TVE%Ur5okg48`PG1c0dBN7@5rDo-qx?H%O%tvpc^bWw_R=rA6QLlm{MX*Etp{WK#@vWrdw)MW=Hc(33;E*BE7!&HgEClu{j&ONlu2=r5z$A>?w(5b4J)UWyyobe*q}*|1xJ5CPLzj73`N*=2YJprZH42x9^*~Rf-S7<i9b=j#SbU&5F;SC8S225KqNc^9uB;2N#SR?Yv>aY~GJqol^g8g%X)PBcGA?EcePMB}dTuY4=;gu{0&?{<h63B9slWm)SU$vBZRTwUUyhnLeRCCE$84avwrogMq~f6kdyw=gtb8WeA(K`BPn3O3OT%^R=B|UTVrI1`BC9^_=Co?TOYNU+-9~sgXC-U^snF)mtI&?Mp*-S4R9qBh3f*T3sZ|M@LSJzN3Q^3LqLms*r@1p!UK|ju((d-w+$X38yZozA7+*Mf1vaK6oj*>NebpdN4B7!ZN^M%Ylukv&vWD=I0_XjEq>6?UV}26A3P>*ZjKviM4oaA)t`EttXdvq<_ypWU%Y=sp8Y9PwB+@pGTAJRdh>rwforrUKp#qDq5---Il;!pi0ENk_#{2P@zasX@d(0L`g*1ux^R&z?es&y0!`f_^3kQYGVmuCqDVt=MK`NTcqlLJTK8RludhT0a(PSq##R_|#-J57Vu2V$=>)@oa4GK2mAW8tm9+XdczL<0C_mp5*2ja@5fM^i488zu*2W_l%5g)9oVP5wUK=^Jq3=D+IWFg<o+^~A3^(Fw?cD4$7&VpA>+tLZQYyuB8c+j7Q#$JI!@-A}lZf-8hU^lu!6SS9`;^urIBtGiDOmnm1=lt*V0K;@9XJAeVwZM7rO*EuPR1r>Whdc*?t7SnB43G0fk)KwzQ7i(gXezhT0($O=I_$J8Im542V@y73U0jEofm;UqZ3b;%@A?<#-OKk_P)J;Kb`yk>jODZyXrMEYz%70KT!B^6b`+pMT)_VJ?5<S2;{xv$NT_oB1z{g%m_#|Rn@$=uSk3$mZs0U~7oE;{k(-$$0Q*JXA9nb_zCtH$w!K{;@XsUsY=dT$NNOpIirzLG;T%(bhiUOlyf__UwKz+GKr2^{b3?<*faVKZu07I4qxZy!!B~R$3Z7)SRw?0!<~LIrozamjY&k{|S*s+G3$NR*2YNv+G-2aYV;~!NozaK*xRYEcg394p@cDrHjGE<9`&#o}j9${)<(<)c=)Pv%rxy|b=%NM3_}ss3LyJ{qrO9XIoeYo9Y&E<zYU`Xhip-)3q3L%RPBYJZF{&KZFVDCFrLt|^6thlB@XTs^$2j%DwB}fGo_-T#yeAKll^DHoI7$HQE?g5lsKgkAJL^-h%V*R*F|WLfK<=9GeklPiqQ+!!VZAkR*i7l?3+)}(1Wjf)7374`7^&Z+paE`KCGU`s-;}EBs)?N>14@@F09KY#uYb9``!SHr-3k=S%?6?6BYg(|gej=7uYIV(>bWT^_gTnukrbr8giE;1s{tBPs!@qR;(SV&Mx`fq!aq}8taZzLk-*;=H#BC_g~I}|Om*~-NYZ(FR0KEG$#Q$DfqfJ+C`^WY6TkUs<W`UBr!)AAhf8}tnzU(s_5E$5M?tlpz*R+iTVqsqxti}>W+x>4kjQ;`S}oN?a;ztZP64YIPq)mIsOcMF$tpnFY9}d#Ca|92rw&+2P=Y7Gp(I#@(~rb~Z96h2RoW@2^JD)4k#n%-NPRxa7Sds9%o~^m%JBLb6<UnLjh2JkiK~#sa`Tjc6e1`#_`NI-2&Ch9y!o61+djFs22^b0Obia71vhQuP(e5=DZ%ox8`|lBzf365s$LBI&J)ixS(f*%JSUNR+j=Dd6G;RTdB9DQ3D`n`0LOuV=d7dv#y1G+j$}w`r0N{aaGeq(WIaBBp-%NLq#JjBtAH?ShqvEK7Wi9XxTFSHviJ}kpTYUpjWUrYgusHCO!j~=OlZ#zL?L_Qm|U=ixfa?=5tx5kKDK|-1BART(6>DZUJ6)1?Rp~R1bkVAdo*bT7vJPGSD5vp&egD>t-z9tN-}*ryXBMXt<2<5h*FQ0zPIcGw1=1w3;x2{SzN&-{`}x9&d2ac!m3hhfbbYy42$Cpnat$BurGF`QX<VB4}tx!=ukK`j`v3?RKjL5HZR9;fWjQn^P2Jo$Ih5BaQrh-r5(4|xQ5!t?LsKV>fR$C7%WXeXLoHH%BC;@@(_z8lt+uQ<sfRh*<1>`C=$feg5@VnfiO}xNP}b*GTpl5Yc=Ron0aAMQL?#w6zHIJn?5F@rK!QTp3*V<!j3ecL~XMtHDBSq`vmGoW{s@7NL*G~zk3@HkfWN^7*;|xPvtF57_%ez)xbF7LJaj&HYH{rRu*;{>0t;hew-}+S5iI346;@YxVueCh5_lP>r`s>PBRCRGn!0Uxm7u|p%mS_jPh9)tNlYNkK;b7;TM#&5CYElC=@7dAZmaEF~^(-<^^J$sy2;=NE#aW$HtyMQg#cg@Z_V!IeHVeh&fUkB6CPSim9<Nrpazy9?m|RMkSRa(I7oUX6a<Gi!O{xdmZ%YpU%`~X&<7M-+_4q^Fx;h8EdnN-Mhaxvs3x*+71qOC2wlDYikV8^%K#15?Oce3B1JR<p&@~`Y4b*VNv-`m_CU*Fk_MU)ZIPqPvK-8qVeQfxP^01fj^Whw^rbU+ZwPw=doNcFzoL!@*u7*OFW8~#unsZFkT!}8w2px4bXR$pY_G+_PDw;$(cAs$%JuY9v3j5ce26A$OU=Kb#za>h2k*WuCtF%&PW}KO|4&F$_KC`Hw%^7o{iq}X0qm95)F&Ak_IDVp15@7`<57A-xoK1!Z+BF`*Ljxkfu)+XN`&L1TfeZk53baYDPBN7A3E?&Bf649Y&D$(o}0ux|uaX#odx#YBvO8XqFnV8^q-IGmM4it7kUiHP0zbw0m+{!x8uNF6NxMz@NrHj8`Xt_IJwzHr70|#8MkB&Alq~CQZ^%y{#vXK)kI!#cE<|!%ev(D=)!*jS7dF*hA-V?$me!+1rd@d_en*iIDj>_d1iIS(Olna}c=tg2O_UHkt?yd&kOrXW_jJ&>21?ujy^)8lFGw6~&Q^wE7Aw$Ch460^9I+Qa?by`k+e*NRP~O4KyDfAe167tOj$kQ+;a_zt~iUARm;u|DjKUzk2@G58Tyh2z4%I`u9z)E->n~Pip1u1-p=XO&z>+6HUmrtUX%4s*cv?i#QcAhRJy|`PxP=g|!_bY#^HX30Dp&$ue#jA8Mcm@uMC85g!*d@)9pQc4ujRiYhdJk}9hg=!&I<u36H<u<7Esk0AvS0o2D-Y13-}DZwQfh?r93TrIOm`GI-Hc6*%LQhJ^emLc~f@#q9bJ~f5wMTuKK0cSwoBm>kT_D>@2<x3JMnJW4R;2;KqQOY!nFg79Z0?Jem8pT1>+~OP>_Bjnj*LkMmFinw14d9huA<weaQ2>DVOIJn!3d|j$=*0<+zgpN<8s07*K7LBc48F^U^5il$O$UvcOY4F^QVjPx@T7#p@-1!2QrXgi1ziDn&)9pAtb_cA&<r#Z1m?SEQyakp$Ao-0At$ejV#%;1^s&3LwKv=BMK%rr>f=t)QoouR`nAY#Z5$Jb`^2B}4gF!zM8RQ*r|KC&nUXfNQ8{FPITq)(Sk@bvznC&^<Pa?_N4?!2W;r|ut_RJdR?aUoZ$+|#wBP!}yH5`?_3E>*lo5nTx~(Z6zb+!O?FNP9)m{YPtP0NM9xFsBicLSGU;rEFfu=$;D0jSp0)zrfJP75jd_Mi*h-XKM`fVc(jY>xEUu7%pk#_yQxF?M1eMg9N3`Ehvp`{pa?uE7)5VJR#p|o@o4_bo+h+epaVBD>(A;g~yr3mH~it?Tc+P6I7TM`RjFTyw+W6c21-Ap>p{KKM5;IQ@K(A@%uzz~_KKe%n@cHyuzWYqAF*&lZ=8~~XqrNyllkXP)j{Aua|_>Pu_K6NP(IQ619-MC)W2Qlv>jLUoL!L*+%YgG_@m8)J4Y%iEC6EbGw^#*|xl47;%MqBmzj`_QHJcFzh({uvl(}J>Xcv`(`zV%9j9XX?ZFNsR5Cqm&D?|*lkjDOoRF#)5JUCWC^=*~n%vDNOOxB)!=-?Utbc25aY=Y7VQ*p0_QAB}DK<0d4clO+eUwE$WH0VXGNsbopaekBr-dp$y)u6-IIK!{&%1G@fmNkdW{5X~h~TW@5cml1aPz%i<%h{raaT=Wzw@aLaz2Bm6z(VCgK6n{b^VDo=MHxclFbpTdAjQhpgq<;nupty2Hn66v2zVCmEX<4{gK-AS+SAxU>!bNBQdOWm+wB@LE;M@3Eb@ZbVBuIWKDdnSwZ#>wjZnlvcs=Z<D2u~mizE=PAJE`wBGuqMKPcu7qb3)+smlFEZUCMMlDi~wW&m?HL7092eFVeD^RO#<Wa^1(EH!JfsAc4jE3{i-#Iu^;ln-0JEXhBAp?mx%Ie<<vreo3sSD-l8JR+Z&>4v`89K-l3=M2TmO7BZLXF|}bs=fto}INYl+-4mX8s;_F18WYeME*6d>V<vx@1Ll{5=ik`TzGobS9E-B>lNfctksA_I3B)O+sNqhmxCShZQX{983OVc%AU&b}Z0$&gF;_sDSd$Rvk#?@e$cx=3!0eVgj1dV&wd*5UD{+U6o6>ijMX!-T2t!kvLxPYs?Ac*$`-8J%Jpf2qL4?ix;iJwULDgs{wY?0qn6fp`&S}Lqe4Rr=JZWKQ40@OX0F4&m@b`&RpAflc%Qp^exSM!m)L)G=x#`}nD$gjbM4)@Th$=yx!Nk#+e~GtmYSD0!I`L5ERuTd$4q#&hm3iekUb~r>V3rvD--N4%lkh;YHCNG6m{5tE{KB_f{;;3%$~)M~WH;X(ZIl>@IHUkm6r-DRanp={F6!c4?wXQgSk<;K4wc8z2$W*@4`s%xjIEn<B0V{dA?f|91xt9)6gjvI@@31Z71xTiIR=Ksi`kk&vRrarGV~~hbBTT&)mJSr(j4^jq({2(qH1hbZ$o|Wykh}WpJ9?v6@*MNH@{A$C5NKA@htD(m`b+6wb@SJm<;uAFwHH7q+t-PNk}&?;EJ;RFb2LJVH>kf*oDb=5m7e^Gfh2q)ovgFYi80h(PgVx$X1<uTphxBO71qz<SsiYx5VzZ!s@Y6@1F*=Q>Wx%@ya6iEC7oTd`2rcE0;C@SH5-fK`W22QKe$JerbhuL|73JfwBd+abyruM#>L+(tpJ*ogV|<PQuwWq)(E+z4rjbXl@MDSnf(&Xv<iB3P6uw&qsZ%h#dSf8Gg0Sui$dETTx^d#MP<IGm!JT!d1a4IKyXu;Dj-PF$Hc}Kj>AZLq?_OA=83oiZfU$8jKK0p{N6|_ZQ;PbaO`xxS<praZ-rvjCjHhQ7+<}69!kIc6nMSIGuig6m~b-p$b?_W>$g}&N5BUQ$2GX$xBs4yC0se)bj?_f9{YRo0Cf-|90Jki2vB2G)^x53%^CkH!BKnV{E|uP@+;XFSLq!G9i4z<fpm>q6LKa^_KUw0nr^dL|H+43|}}5bDQ8OX!4nV7dU#D-zYQ}O~)V`MDb5T{`UJ;?%f-H*ts%A!D4~EGl&=~?&wYKoRp*<oPKhC1!S=73T?rH#8@77O@%VLRZl=>iskKxeR9dOE^D3A%6vTb7z4;IKQ4TyMcC++1`h=WYU0EFpbLKlRB&KhJ(60)1RK0t(a0s$h2gPB&%GxsHp8N-#}FbHc{At*gE-SK$xsar+Q|jAyHrKMdLu+OK%+yXQy-GLpd=L`!u$5Amo6h=C6QnZ-=m(|u#9>_6*XtAO`FNPxJDPwn#Ls<kMWaRe;qg0S@0&&$l|lnSW(pUtd<*yV>1QK1&QOC5NimPfOsL>E9+evamiy)D7;+TJa4@-yi$m%i}}Doxu0LRFdjx4ee2%pUHU>(E&;2uLC;^y2gOF34dR0VgmS96n;L*(mxKN*pEmk9G=N?Q&0YG$?GGaM>oe@2$t+_BKjT3#lw?ng*g?F$s&+8k9J3t+eFF0!YSu+$xyf5k2sQ%Kyy;!;V?s2vB@mK17|m@#*pvXHOB^0C6hpf4h44?#9A8ME0kcED7m8HHTYN9nSPEa5Gi9gY!(*2@1oCxHODA9f-g0SR^M$4H>MaygS-nMIAUCU}ew{CPVb~_`!jPlu1dRSI$SK0qg}L2@p($<X48(F_h&?V0BcVGl1Xfb?Lf8{O3WR#->3o#!-?N+___h~I3+!|<_QF-wh+|>ihvkn{>_*Wo-CLpsrP9~+Z3kEM9>L2O#s_>agx*MBTB6SBytP)90x(>4D|WFobn`HShM!=_kcvG3BIA(GmiG&9XB$PV_tmsehLOAbQ2hQXWGZb|7Xqsypu6hfymXu^b2NNc{@okM{$RnXuQPg;;OLQ*=)L5qo(!|K)8|vg&$~k=HxQqJH?K5sjcwwj^#BNM-m`crmon@W+R1q2X@$xQXS39;CAPIan=3xQadwiM6;JQj$d+R=C#Wj1P)TRK6+FShHwp!p=4QuBYY;UyEYtRB#)OI>!Fn~Ihr}b+r80SO|20%5o$;D@5bj?PC(X1=R&NoUch7iF?|45jnm7!}go{Cx{Ik^ivI=BK87{RzYp+LY+r<?QD3>c=Zz)>G52U(?vrY`MIHB>KC^4T&K&U$7FY@IkwkU&oTR*AVD1O8;h=_Iaq}q_m=ZH>Tn6^E;8<BBwzGwqFC)jPH=;T7is{s;mvdGh-PU9hn*59*!Wq3!;@Ef&izQx0d&?kcsGMaNBJ_>ad%z7w2-E6Y@N6<F~97iD2I#^D_{%9LnOh2}-Zs6L4=_9_7aV=2KpVPfAuO%fdc#MAgM+4A)reMyotA^Tma99m<FQ0^=C=0+FN&=F?Z;)aa&(jf21ORb~^elm&0;pPfMzT7!Q}5v}QSr-0CRlMo&lig4ZDmV8b7~lH3bYOG>=`LR2PH^}^(`h)jX<Vio`fu^{H%ysIc7o;rVvDtLi!cG4w?smO9V4*taujT8uUpU$IbfNE^<4QChd|;U-dVn7(;RnJA%4#AhP1&s(9F1$DL8rMcm`(1^|nM>;{28z%^3h3q3jjE%hfE2W?D#V7GDq+8<H+*(Xhw9^ADbu(l0#KuFsu5?d?o?&|!f3x}2$ft|Et!#pmwtOd(&leAOp>1*;X(aVz+f{#qsp<Z@P=h@O4tl5N^hS0s5W-nOa$$&4)V&2*~y)&+8T;301^seowt=mL!>oB{GxdI!fMo%>yJ1f2+$z<C;)rYktv<Gd3;_1PJ!~}-u%t)oA>JK3{8rmYb5!kU;gTze~CuXf3*$Mx7^#b;~*9^$uWcw|AguPM}tow$HOvC9fp#bG70Qw+`0cI-034>5S_awd=(NS42=Rv7JBm-F9zcG#8qC=iA?#vc}`#U>Vwvw#_`}^VN)2rDWz$+VuE(J?a=f9-gn5dCkDYZE>5h@J?8A`&@Z%>jCUVkO~8$LJWy__+)c>X(0QqTgc7cMfsmMye&s$N5R<&!R%vb2^BSs6x;Uw<N{V$)`Rwkadtn@u;?xn}@=js=bW(T`m>qY(jRUnC9pFY>Qj+5s_}-%Hni@=y|c)P4gF1p<Ju4=2Lph(TI<?`HsqRw%^mTbm+yjJ!wMJ6e!{YDq2rN|gQtC7}CUxj#y|_oAVRey1)QHZ((#uAp0r*M_TjC_GxI7i71eFx}!M;tgvv=ex<t6J*?_JmmRcA9G?wYo-q;7S;|Scbrp&O<q5iOnni>xu6utzG8f#_fntlU!;vvIlklW%ALZLhquw%I_~N$4eqkZdM5A*RXYIq8~AGEu`Do%Fma=?fI(ZTUX`Zy!Az3b6oC-eG3t!1+o8s;v~B;NUU<6Omu~yriO|jL9Of1VP~Zii#Qy0UQWnWfS>RLy3f!~BL5dvM#+w-cW$e;86r8+Mfmi;O<7-QoOh~s+XO$`;099w>0M`JSOeF=<HA@RO<B<Tehtg?MCMKCqlR_!ofU<!nLJDBoPeGdNF3Ul>E6;8!(cX^7910x`w5)vw(PT?qp09#D+$_Wf!724qkV!Gj*Wq$fIgBYn7`JJa6=sH4a&c%mc6$|Sl2f!h6oF|!TVlnk8<kVI$g2$#)r?(DA*~WR#$_H^K>t#12xoZ!+$Cvu30f5pyI}aLyluBU%0rU;3cZ=4ZKeDfn(Yy#=GGAuON1ffBw{Vy#|RwRY@LPZqrQ;LTIRi85wHQ-AP(%N$n_5~l_62=Q?Ar}3suoFM;@(ka57op<l%pv%W3aN)6cEBi3oy6TkEH_%GUbnOQGktrfY3gP<A5tGS2rDMLZrHhC?3XkMt1#=qN-N9$x1z2~1hP$)i%{`o>7pi~D!stThej^-ZcM7PsxR9cr7gS5cD%>2_gS8V#Z=mp)dj$i2Y`nChfx-ihmTt$_9m^A@?~992*jTOgf1Q}YeowkpMVmz#Uu#5C-XqG>zH1c2g2u!rO2?Aj3Q5i-EHNAEEaq>#-H$9C;Zu;$h>u&TaHW?tf#@&b_946Gi%*32mnXtYw?mg6A4Nh+SGmBO>Z;AaP-Mo5LvcooCfl3VZna<2<IF+NUOt$oi*98Wo`#2H|J)o7J0<kOm#H^Gd5l27BuH%ze(;mL|qWa#o&mYH!#cB}b(2Pt#3q`VbRPA*}?kCDREbkxHWZIPRW@QU*Hv!Zarl3!|C&7)J(8FCt6GRXI&2ZeoW2$YX6DEK+qxKMyoAcP|83OYu=bv;sSm#-ZuJrRFKy+<>{SJX{8%Nzu<WC0-4Sr8?h$~`Ybc}CT?{k<z&{TmM@lNFm~t6~5`PG5KxU&oKDS$nSfr3Y_tP7MAG;xskM5TXM}kI|JXxBdY^NwsdDO@S8C4%D7=(rNtHaE}IDN^RH~Uo;{HMV*#>qjU$+!+}ieJP0PLx|AplvJWVW1;Jzx<39k%r5S#rEfk>(h=zc&MAW~mW<H8OhLs56b@;zi)|VqT3G&*v^9f|WB!+o`Ay52fm(Rad5M0o+*Vg^j)Hl6+iL7MVoi#l21PxRH&k+M?fZXqL#}lgXR~X$ppgXAzE9b{Gr`^Mnob{2|FPAuS`SKr)bDT#(x-pM-L$<G4EE0rv#wen{JI0u;ozwpN9d-G*DMiuH>po*x?Te>yXt!j<hW9(RR2s5#7jW<Fod846O9{L-^%Q8%A4+EUDtZxyB9zR22MJWbuo4I53VB`vjzaoh?r|lOE(dep-ql)JNWm}jSsUhNLeS5YZh7{nxnG5P|FQayHTbt_u}MI6W~%&0DcO}p>5Q*7AObZR@vV$bmPtb4y&XRSDL3wK8kme$G#_~VVb>9D=xK|~VP0sabjDJ8&D$VoX+Moxkc@!&7mpGM7ps8PB~c1W`B_Gjfc4>y>rFrGj?5P;YL&1VskH1{o^WOH{fgb)SlIxAN`4*Qlbc$#tiBwk5wmVt<oQA!Q7vI0O4$_VHtRHEl|+<_?C3sZ$bFoRoUb~voDSb@QtxJQ*ZQ}{Qi^ezDcDF&cCv>YfX<(4;9TO29L{W<@#~yg_5sgTiv&;u`O(`ja;~@*hZ1_FRg`)Mr3hfZ#&GYB2-IP)0XJaG(BsfVTUSS9#@ffRhFenKE?YSiQz)-)X{_mMSK=$fP{UL)Q!d|w+H)~haj@Unt4+6s;_z0jF-0J4ZOaT8aAF|zs-#wRST(TS))1;E?}Evx7ZPn3%~B3gY^I>;W%yClG(vKyPji`oe|_uxR{t_3<gz<uR9YNJ-A7EJzn|(?G2>cOAC{5X*r#0@sS1XWH({wNZ(txAvKR(U=P<i5pnZZX53%MURfAKpc?AVp&9X3E^HSJ7tiqy2K+aQ_y#O;|Xf#n<Yn11DMwm&8@~LrxF(yQGcqoP5ed6;@W!MbNr~R~{h$2eZkd2yRbn&&XAMtIotJO@dBaAA(Ql!Y>n+_L5$U`+IcUA9om!A}3+`)OZ2MlY9K#zfA5Q-}sei0OWz_(s7u-8$#Ca1o+9O&@_F4`N<prg4TD$_HXf7$*XbTk?cP-6!D&A?J!4y1s_NJ5=oZan*O;~s5GXZd=eDAM?Rrx(;sM8P7I7R{p*NN!ta_X@l@x-s@;)HLF4K>Q3|F|TX7H3WiF{k&8C4Tlu0>o3eXf5i7`U=Ag8oS!yG<i<icp7>OKwE<g`%F}156tY`#&7nbdv_=mTF-BEgEKsj`jKAFoGDg@~wVYH6sDnX?y$BUngcwEzFZ->~zdeZ-o3-O*x<<8zZNHg@QbT;a*T>*jL!+>GQA{aHtjrSVz9SI@Y65jf0x0>r(@LNr!@cAl3%vLFPaFW`c+Yw&VnJ!hjTFCB{V0qLUIS$k=9yZj>nU!02Tt*M-QSbLgZDddxZIVVOk;s^7HpPKQ!2pNbIcK!fxEDBN}yE3LlaIl!|;0VLTu9dn$LIj-v(UnYq6LZRkB=3<$EroTK&Y0iv{xrdv6vYp9WUVT9XT%$h!x`2XlW54ehE?din651mMepC|kv1iy~HB6FzkreiX)Ro=%c><n)V1$G@Vrg=MnCBE%jr<~%pvtQqW%QlGy&!Dt->LYENTsf(Y-yQVf9_(J7s9V>GNJGd+yF}D1#^U=%G<Hr?&XQ0G){A$nS!o2%a7&Iy##Rq5S?vcY+tfg>nas@zK=Ewx;^}oj@LIr{eeTRmVPG~RAwu{_&Gb&S{>Kmk8ZWbJBmTNg?Md@RwX7^!k%o<>u;;Mi(tqh`e65%?a_z+R{_3vEIFU4NWwzpzwhLv_8FC`iRbgr|MUPV9ig`6qlBi#5wS*Lrq=IBn5jeE~YEu#tO6~>`|4K!Bc3L5+W&0VBgA$VuVBXFU4<vQ}>+6UI$UrsJqtr&FNor3_>YBLtnoE}d8Vz=YL5@kBu0<i`XpY%YP!rAN^z?jM#V%0jOk1j2Md|jS%18l9da#V!8t1T)-Gp>rdEJ)kpX|w{Lz$%L(1{!XM@I-#5dxqKh;c6T1G1jR?moC#6oseTKiq=IYO?HtZH3P!N;qmxVB>=&FbMhE^5_I4|ioVKK^nqk`iekyFer|^i`4fV5N+LX&j=dGVL8A@0qCrSs{0f(&W$i91Y)aLdcq0VRs`u0y_8ucZaPCdH*(yp&g>~er?!TOGvkGPS*hD-4@e&zhfP8jcH)L-DrJ(*{wCcL99z-FF<E-u@XHq&pb5Btz(aVEuJ9~T%OX%-aDYcOTbxDu14mIgtr~i5~n;<w&qLhPuC};H^4`qB}XaRCkMrltvM&IxhsCJ5cT8V(~_OY$~q@-Ww#V{Lju3rPAW|srG&BE|5*B{Bk6rxw6KI73(jk5V=5C}I!GrZYZOq}lu+V}0<@?G3WljTCBc*l|8nEgL!W7}W{-c>O3X;3pjJ>;n`$B!WN1S?e@nc}^=5}57$RzvD6-_M}T23cGzy-vs%&-&uGq%nL*YQR|#2KEKF6x7)O5vA!(F5z&e=$>60Yw&nBMwO!0zpHbxHZd2vIq4Z17HMA|K8<U~YcJ{$8?`de83S*0G_F!frH>JPhyr0;0KdwYl;XBCrp*f`Cb?R1?i+8nA&DwRq;@=O1r`B&3nWf2<QpJU1w-i}Jgmj4TW%Gx`M6<o<TJ(#5N%$Sqs5N*g4d7$A!E)Ww9l0G7U$#)C#wz3143nVqtkmuME_k%rI-F*n~?Mo)8rK>Wg-^jRWM98<wC}B8*R8!d0s0`W>m!E%;uFV03@f&)qcmVZ*`G8hG_Y8bf*x@X_#2#-Po0<Cpvgz>}`aI`QMXvlXw*o5{ZzODm_NQGsl7F^p+=z5K<%}aTg^RsM3SJKz$-Loj&o@{#Gk+_@ec@AX(xT5Aez9ALqLS{!>Tff)z#pD;KUmgV-l{h}ezA3QR4j{NT3JO4ye@QfYNoL2uq*?@aDNk~;u~CAw+ua91jP-t$?mMggZ1{CP2@9m8o8#A4<=ko%Z`?CJ9)$c=rw3ghSn^6<Zv(5MLV?a_p$&E`pAYbdLfLpszuA+7cGsw0fQ>Ag@|oi6NwLRQGo`k2$MLZ$<a>$tQfd69?@J=xNvJ!*h2Of+~$JcH#{>}|iXi2n}`bcB~|JlK-@nE(L|whI^2g|$&lJ<ZqRmf=iSDR{?)X5W<({eNC*kMO3;%nbuDy7_n=Ai8i7y)y7RnwzZVhS)=c{@W8IcKLf39v3Xo6sejI@;hL>koU3{%(w<v8IX^Ph_;P)i#h!9Iogzwj|T-zEKhevk4yN=EMn!6D=pUX{qHF3%M?)oH$zOtjvi5R0Bpt>9Dr1F>=7<(A}Re~BHY9WLv%yl`-kF#TQiGk)5z+0yA4lY`g;JuOH{omKpq@|WYk20R@Oq;!#Q56-D&`2++3AShx8*TaaD>R@W7IaQ^5&4XW&=Mg`B72+847=@z5%mgS0Ic%04KSHnh%h4w=PVn>ckFnb;M^IEJyPY;AvJ?4*8Xga4s0YXT+rNkkCXT@e?wup~zJ@H|P!*nTtmjW5Jtf&FAlhxC*j1t~^+JuvnTIGc`V119fxe{aaRPHGX^r+7kB{2o>Vl2fcz!&`9X7Nlaiz#J5V$2V{*8!blxp<1gB;G!YQp>=tE^i#*eQW=ss%@lerH)hPdaI65JoL$Vdmn1Ki_|?8)Ymv8YbK{>GUb?ESGW~#CM%)I>bJ65Fr)^O(MY845U;y+1l-;FN=@R&PIwx`0&&&cwKa*uxZYJ)0Cg%%qMetg7O3rUSBK=lRu|`L9<Kf_2BnSIAF+QuVFMPh_<N2#=J;-`A*hE9Rh8YacEc)>UzR)wGA}<z&ukeb{$b`N3qX=rimzd{J?to|Uo@0jv1e{2s7GsD=(3h%#G#p<-U>{oI&jdN;FZYb5wE+A9mcQ$@K!Q*J(UJ}nnAruPUgQxiHN4j}B75fDc7mf5To+!Pd5t^PCij`axBCTjIr?(uR60xpS`?<9lKqQy(Mz(%U+ppFCU0y+lbWX$L|m182eJKv7oJ)`?_ul>lGbycBSt_2*BJ;U%P+ByDlm~PWkSbI2|902XHD|KL}UN}",532710),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",32826},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88616},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109708},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
task.spawn(function()local hall=workspace:WaitForChild("NYDHall_yard",180)for k=1,Market.STANDS do local p=hall and hall:WaitForChild("Lot"..k,60)if p then p:WaitForChild("Look",10)end end board()end)Atelier.marketBoard=board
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
do local n=0 workspace:GetAttributeChangedSignal("NYDProbe"):Connect(function()n+=1 end)workspace:SetAttribute("NYDProbe",1)wait_(.3)report("MARKET90 does the signal come here",n)end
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
