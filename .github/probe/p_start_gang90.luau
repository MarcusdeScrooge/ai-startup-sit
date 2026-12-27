local PART={start=true,gang90=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpb<A70JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s41EMTgt1Chz>sE~11O53@UJM0)ylnBGyyc76Ns_r##~iO+WId_cKVNRKQ<A`So>DCq5m~FE^caE7zWM^01w7@9YxqNND?WfOd?xS5|UgYmT_H0(Qy^$0;dFO1fK+)hYwTZ!R5v`=0^L(+_*S3*kx{1<gehYr~!!>6ad3^6s##iiBmY5R#oDK6GD)I2qZ4iHxN(|A%p~28cxuFY5-OY6NDG8X=(7n$lmDSAyZ{CA11~<z>}h8Fq4wCf#_z%wh=?AODw}&<ex2Xj?0D)7kK`@aG+#ZT%Nh^iw=#8#WgM+9Ft><7*%qEcaE45hjocC9)v<}JqQ$LrRcInfE&|rEF3y;5J1D;B1#zlpD(h+&y$<tg+F6UyY4C0)>f;vQ|>ygHUIy-8z;07MU4Nw%N)EhV^U7mjmf#h&1QmpMiOznc-+L;VR(TG9k5a(GB(&59q$5xU!LvB6BywVXBdG7670PBWodu}d9n#NMryM;VJysLkst$WL}mm%J!2#WlijQkfJuG(^I2b}Qv0ZG<;LwCGo6js=-(bKwF@zcc|_|GrAPezeU^r;@h})t1_)Z9@6+&Tu+u0cb-anCQY?%x%JaIQM3ryex~=M|>3Oa8lH&P4vhmcH29G(N^INxGF@3Guy7`_G0R@|qSNqNFhJVg1#7azpyUS1Z7;jwlPo}wRXaHwfPBHf9?#0e=B)o+M$N+}V8sE2`=k-*I1t~~C3@uCrln4ROkrC_i^X8r3yD$HlEm=V>rTlp2L0&=F+#51Du-F+}Y{r;!IZD@p1W>?WX=ve6SU%#~Rh>|`61&uu%7@5*mz9%w!?sqvMd27fk7B>QMPL40wZ86|9a}@!h!63<D7R~fSDNvEt@`QYFIeuv3sP{6fVmXS7(-J0Q(9mP?o!chyZ48<_eKb<ZhNEHW7WabD|h7VY?4B1?elx<4D++i4|a7nK=BB3d-Oi(Wte7j`}yHQU?q*lUO@-<M+grvgycBjpka@2w&Gg6b}Oyn>=f#annYPiv#HFQ&Zd`MNk_l4tCVl2H)|H_G?($U58}fI9z5tkgTsal3<6wiU~#cjDlRlWWNeU6q>4=;DfZPxSyxz!MWr=Q*!eJ(TkXa|pu`DE;6Mv3hrqoXuHw2qw{^cg_Y!R{(S!fHC-hRsPn}R^iPRb1bS|AV?YF6Os<JeFpv<>10v6;aI)&pCKP!d5Hv%L`Oe+D`Z}$-?7YY*0jPS3uZcg{<WH0%jr^*=NT1|6gtV9bAgIgLbYl@KZ=K9v{w0S~!4#MTvbvZ}THs^|=o^Sn%rhsm(zWm8)#Vodj1y~f{w=_^)bA8u%^XE2x`I$baFHZ>f&wRIT*m^?bZu60(Z<5!=Ccj;^)h`ynV7?&22w+gPwQiR5iWsR8ob|nXL@~$w!ab#mLMv<TIohK=(pK8)$|`7kiJT9Tt1MjqT*CZvH--kd3!HY<Ng$Emuii?}Y3tg`tN%R_5eKq*sk*nc?>73FJA89?naN-zuAgni>-X=jYYMG7JAFLTc%m=#OC$uOk%$_OQQ;t?a$T%hV!}>H#_|yFWSp{hM+|`=2!f#L^VuH>%~$dfCzV^7@bfqo8cz&4=e!t=BLGg6OTq3NMro&m;pifaZ!llR=;24YGRILoL!Jn<@j_C{uUode9Nsif!!?74Z6GIkJCa)He2nkZ{~LYXS-g#I29S?O#zzw=M_MIE2?*v&K>p+2o83P4Izl%{N>gmkd1QBX%hgUTS1x|ZV+{IkxOvSvTVM(fY1VqeW9R>gUEX=}OSz51PbmPhr~n~)W~d$Fw$iuNsYa!bO>lvb5k2!Ap;qut=g;9<yA0GQ)`Bg*L%C^MC>kzSk`oo+Lk9<y*<r&bUKN$g_5RoK)@{UGsh=YbL&u0w<a%CwKikLhW8pxN^qqFOvQ|ZhPn)eAmgT}x=X=I>lkX?e24lv>k~?g$E*TXL9pqWLoU?O$=Iq9iJ-@v4-*%tBJ2S3X*E?;^ye;GVvtIdKVyhohd-W`7i{-d(W{PWvqNlxFev7ZLoSV98Cs*@^vBj;pxIUM;kKzwgQ2|7(q-!_r-_Mk<_`9u6tjVvW*J|&i+|<@yzSgfBcl2H^ms;)B><>!$nVB7&&D+(MyMi@B2`0GYCg-xF>gMB#-(sm;y2o@Ah8CB8wbRzhO?{s__pWEg)vwl8KfBMo-?UdY=PWg?cXQC6PS!J&Mp3$=Oqi6<RSK1tn|p*-R4ADOs=seXySLNpydsH5U!vJ60aeVF!K|P6&gU+eiJPc(dAiKH(p<%o@$EM6?1b_aUDee)oHMXqi=|lm)ul~^d?VxRm>n*$-61X3#zlAEsBntanxk-)e@l0<zcDy)ka79o9loLBmW$R{Wp7+694J-3Uh}q4OYgjOzXgPc4=AU3M%E}(Satg>*SKF7HaFmG%nsM1(eQDVJVwi!gx^NnAGyIKW=ZMUB08OplTxC8_Q%>DkAJE*!JiiN%KEnWiJzxq;SfzXFE;1u%(P6>JnJ4goe=YQVysD-=Vu>WW|_pw(`p}R8J7La3kiLf66qnM-E<Gw#_!!27y0nv!#LrDUcqyhM&0iFrGf*@0DH#TrBV)aeO1^#aDW-0pkcqtQwH1=mBu8`r$_JY;W>`8<XUoCX_RE#c7142;R6{BCaq(xj{mpTn!$YamH(~Q`Eu7a=cnz|(CUx7?T$DNmbVM~_c5m3&U&op>}P(Khy8&_O0DM@FYNLoS0B<N?k!rZ@(%kjY4#yS;0i=~%%AVz7DpSl5q(aMVt+EA2jh68$D$G>!LqGY-xJV=QcUa(CN)^XHs3&K+sHB7Zek`oI?7b&L1y??A`0fV#}%%YgS7TejVom#4`nvYh?MWFhZzimQKTr$xQG0=48}SqliSz9wn_AuqP0bAB2w_J&=y;HORaFktR3YqvjwKpbvLoomwb51mYVR8mS^l3b)d1nD@QBDr&vvJv%zSDd`QTxAs<Xl&G+W(l>3h8qFbYiRu2O@Mx)X65VPs@czb(N*9OIQl$&2mKkcnwC+4uFvu^%(q_VD%V`E8=$AuN7Fg=$C<cBw<o+;$2!BjxoOOlBhW(W(3oDlcUW!i=X=I!~}`EHBX^7D;GNi`0-q{cU5C@<vrRTzn_AUB1kYt}Sv!$v>!jNeKjW|>0GF4=7gMJkAG5s?&U=hw}g*$o?Emc??*s^nHB;(m1y-$p0_NXVLCy1M1+%TdRxxc^oA>YkBn*HUkK<3{;f7t6~LJs|mh^9vz_VEH9;TH)&4U$P|G>byocU<OwR2)Jyexo#zw|B};!3({}49IQ(s=}Pv@b39|w<r;B^71oFvk=m^UqE#z_G!rOS&VuwNvF*a6(JriOt#0>#yae(cZi#7c<#l~^3rp73qFy?gwUTL+d9xA>cRJV7=%>+Bp^ycx3<(%mq6w!vB=SuC>b|`)F29_;z?ItS`Cb!1fxA?XQ^>;+$rsu<ppd&3|1@tN9A6vC28ASCt9zEqude97e5K;z9JUzo$hQ@jUu@bZ^RQtnYqe14xGLJYq>ufx<;7MaH_Y$VRx%P9Ka4~=Fhs8cw+QcW`c7Sr<9Jz-l;e#l?UIk|YR;`+UK^geQqh%L$%HPS9hb%x`bTJKJl`SAXJ#g!%!J3>?9IlQUl?k@$cQo-%evJPIUyml!z2>99KB5V`53}B@_wCEOf^xbHG@cmfiR)SJBj3ry;L|{p)X(IE@zQFe|<}>WQ)Zj`Zm7MJ#x!)BiBa6cN-}_LAOXG_5Sd%a4C*PlS7UeAp*=YRn;k@Ntuyex6l9;+iJ#i!uH-MRGr`j0utI9Ob*b$P8f!j+%hl;LkKv)K{j%Nd*gX$0&-+BolgEHd0m&Me8iHRaF0Gu$V*+<NS*sLx~DKwYHO-dZVo7T0mmXe&j&gI3LZdF0umrBV8qm1TLh=#Y)j0Lrlw98eIwV05@9|U2n4M?+M5&danxvh96=DA@UTQg_MD>}eLj~P#B-2`8{{K91UCpujp&!SNf)V5$TcE&kyWja9K+4w7^T^M-J0z~(wS+WCzg4B?Qg=rQhXDif2r$(Az?fwju+n2$Am|oO!gLnFrRRTlVbt{0XZcwaDoInP(lSItl$C*Vjuw-P&k-6JdU_ir%WidteUNHI*x9E`=Tv!63IvIq4+=(xjnQwTLftoS{rYFczk%skg2H|EE#gqmZZ!Vk}#nV2Lo-8=+@={VJ3%H4wqLwg&RO1482)rTjPUEDr8x7Z!{y3%M8WDV7L@Hh={dC9213X5Eq4b2b>wo4N_ZVV?;KSLylZm2=itb?(xIJMJv_qUGnVI-j41L%2fgc23Q^gZNPm&Q!52^Zi=1p#T~tKPeRP2ky2)uSmBX}d^C<e_uwMt8MC}A|B30`mx~3po8yDsA5{BV`||1ZglOYyZ>RM%jv}#-&Oc}k$!yF=2+fKZmZBCyyV}-G86x|s)mgC+OtW+dT(TLcedxNk_@a-trAL~i8CSJz=Wp$5Ke?)tj6BFTW41}oX0n^3N%z!Z6dPvw2;##8(Fw9aHl>l1ktvsw!*fK-HJ>_6-#bf$*}%z=Iw~n|_FF-t5OAMTd%`cVUP%GV1Pr85XT4hA%U#QTSi9Ys>#0^ewwm(x|K96yINSGMNOdQM(hcHS?P~IBUdaO{Xeed2Qf8Mj*6lVA#+;<L**?`yyU(q@nM?WDEB)|&x08hO?C%*-hYnIk2~|QlhxA!^mp<>4b?Gl)LRV_Hwy`wLn2Tvh=DT?|-dAitnCJU`JIVR{u!pzSr+kjF({Gk=4K#ZuDRxS4{Zbw)9@0|dipfatQ^MZf_Bp%MM2QqLQNELOH*M<*?pwDct7;O|>L$SrNq)C|bxdc&+p3Wh88EHx{W-Y736IUzPWb9{z7D@!*AXtPAlt7<Q{y7R1SiZ5{yRG5iMN>=e(R<&Nup2Et|X}=0s=CCVO$;<nJo%2QIpAJ`uo^q;_BaQH{Rv8I_THu@gV8Do*)Qifq<mPGxuLXAQ2XZmHemZ&MCE7hfs<pHF6R5CW$QC`R3fY0tG}Kb`gc`efjlk?v29qd=pBVb%M<2;}{Iv&~ba-f<`3z?yVk;xAC3S*^VQ4cZi2!DN>jT4><~eLNfUX0L8>ZL~#jVP61pK0bt?>nP!+UaXgvK2=a4bL}Wf+Cnc@ZTsOuYTOKMg&W2KJ*Xdjona&nb;qY<K#2By22qTz4C3K)N!R40<zQX0AXroXVo(7QE-h>VUWpWLq7h-dU024KPf77ZaN}@0<4NuiAlH2H)#q==uMx{pXa*trzjhbpEr5)w&OZSo5(Z&(Yb)}&H6ZzpG!ZJHGZGJFcF%fox-s(Ovl*a@CVwSLy<v!tYL!rz>b0-tC+Mw+z`8eU=ghuNG1RdDU2}OQgQ-e`-cS4e1`m@t|FHYsTP0mwxvzzaU3?3TBDVAZQ{7uiSPMeK+YM*5y$;P;k-yT2IrZ|%nOZLZP>da7ryiCSN6Scn)uY~#dMG9SBIi!sUC!<NsIW$V&0zs^U+1C7IB+t}<<KCQ;$H9$<5i3R@05<@^>jI!__7-c#L}HfZ8k|~7gPq8(+c+Tj2|)%g*kB2y4Qjj(eHYM9!?puNlpulNfE8rN1aM2>Bm78^Xn}-_v%!QqJM|%fg3srLvBC?bloZ?Oh;1CBMuiGd9TY0XVNs+$6X4_n?hojVARQ?{aFeEQI)=D7F?K+*<D&{qMZ`h+Wr^aK$#goCBQvo&dxJjexK9oaXCuTDeLB_jZ#fFKRJu3UU8P=qF$M3@UKw@P49d-@Sc<N%d3>R0TC<O4e`2q$d3M=8zIAF8=ex}fZ$EABv<ptCKsU3sV2kTk=jMIYmvTjr1@`M@*;Y^MCbc}ur4{`zwPi8AmC6OKjI806XUF5;O{o!GbS=ii*F5j$7h_YdHxu2Hp2gK#Tzj4RR@_&6xfR?7#o`?t9c*-y<78^X#Stl!BVMu1@4rW+kla+LkkC=qqV7vN9Sr3mZlLVGu)uikj*Sj3QkMftx9<xErDG%85=fue)tXNjf#J~ZiafR5-xVl<uqvA)gHq{`aV!2gO0l4wrE;`ludS%$%2PD9-QDPrVj%?+jJN;`7$89iRH#4(G^#X_o0M+y;G>(!IkV8iOlr&BiAPf6Wb&~LN4ei0YB?8J$PvY}D5z9dI<ljIpdbK~KmZsTkw_%+m`os%_2CCZ1IrP}4}`Q3C6b6}5TY;=8H9`i12RAWFu(u+T5E1Ffqnq2H}P{VsNS)&oH=NKD^?EQm;HBCgYm~X6R;z>cD8r>KPu9(+ndC`7tct#r?9}FAnV#s-V%n(1lYV)ccC_^`G>3@zXeD_FuH+3{2g)4-A3oK$hb@Tz~uEB_i9D`4>`rm^r;RXw69X=UX&OrU9U#cy|R5a;!5zv2UZk4r7W7y;t~{x^^ZOPM9Wg(vS~z9)X`m@)D;snWZ@Y{s*7gICL&q3iyQ9&0tKA>!qM-$dV^JhT{%9M7vg=_l<~6e(XTTP4n;U&e-gTqS)O_MdeC(26=?Oe{p)zni4$>p;iKFqwq3M7a*OEQH!PqyR4QNj!LKMzX(FPQ_?9Qz+EghiG1t6%jb2hXKnxdEQ0wBPm6BZK9l{6ZLxBRn2<ngx*pohy17qc))Y7zsW%#Hxm4}~K#{1{pTR(3IbAG1&*WmSm;k9tpMTIe(Z?R6?rcLtAM<({Sm})*S{k7xUF`m!1A$Eq<y(_D8Dl`*T0@sDh{OY-w1>Uk*vJ(`YPDV;cNLb!=1q*{Mf)^qKRbfvu$O)`+X{=XGz{g!Z_1%`*rT(0$;+p_@!Tv2%3s|plpD-;U0q?^z8^<m6Cr)N{%D}tsxktsk3W%%QWsb;tE#Wol=}T~FH!wrg2A%q6*hGOaAT!w{Xd8?c_(QQkyM=4sljmuq$N31fT=1XWYLtrJfAhDaQwJMFqw_cIOLYk9fBrkw$h8b58Mlz9V5<!sr$%{#Q5yt$l_ftfi?mF8c~~wT-9>ag)XET>$$`FZ<&j<Kq48wL%C}_is2!m-eohbkcWI+#GW!?0o=J$N$s{9*9I}>3%k}Zx0LHkwN+Lx-)7>2X?VZ<&Qmm?<o}(&65lI9d>-iO{?^6NS$e_xUt(p!Yuvz2Sff`A2Xmkjfny>xCj~R~naSlX*ttLti?OWB|q)MG|7Ep&RYupWDWOokm6mf`G1A55+h<SNUFuk?mMAc)It}DzUXetz8{YVX7BY?^%@P|{4!hlGtP<X~6Y2TBVHN#`gjFsK$;o62Q@;k_S#h3WxW~D7zcGv3;tTYy$4T}Iu1Ol>?pu@b!C(z@=4wRvok=&^YbVcWy3Z6guWjbLN;7FqcVFsggKMtDu%T2kT=ySNaTj(0#LDIT&7b*2YU)2fN6O-$&KpRg|!bG?xn`UO}|ME2NsX%Q3N*I+mReB!L_DQATvYsWz#(yM<{S4_tmnythfX4vzMmL(F?z;0Oo{)b8Z3#uhLtqAVqAzjJ@pGYhzT)~Rw*qw*h_a_AS~p~z=L<G>0(7JqkEL~_X}VW5aH4KYPvA&?`&qhjNOf&XgJ!yksDj8J2@qBvfeS(^+NV^LvwX!PhHoW(tvS8ObM@odrHP;Xtn)=L(?l}djGX-wX5O_znt%O*E`9srL_{NS=js=}v`wHg#_F&SB!;)qXw)W|ni6SK=`M@-aVJ2Wgs8LW`5u5ZWV+`&G%Gz)E&2Rnl?ZfHv2jl?(mou()A1H;<npr4`9WgRY(pa!ty36D%mq?+Q~J4cw9dJ~k1~044qae?Y>A4v>rbC~jl)*kabz507r08JtUkv!VI?0+2s_28Wg%<Mfim8Tx}jMB6)lNG2eJ1#Umj`(wFM56Zc~*NI1*Y`xylaUSeK=WeBWXUqnwz0<^)E3jIi8FQ24QNr8|-m#*@h4j!}eGvcjmtOT1XR7!9?hR)4VChD$jx0Yw`UfT##n(7j!r28Cg{{mBs*ln;8q@uhZ2B=R0k@EoSlPUa+y2%Wccaky+#<e!UJH=LrXoUX(WIk**)Kd<le?sAm_s@F%xJRZe}jgMTW@SS##^Q*+O5Y)l<f{ik2d9K5^fQrm-PussllR?N3NO?#JGn1ERKtj0)u6XsNA%*I(KN0K%yXe+hD)5pY3Z?abB=h2fnf5Rk)Uz*Zj=X)gd#kQ6cM%0V>Q%&1mvB<`@1ldRJcg;y)4AhqJ}kJg#h)3ows=Ii;hq9<s$~QkGt#1>xyr;xpXYvXTVrGwa6OPgZ^_<_a7q(V3A9$3G)hQ$bv2GRVS+$I0>Qbzx5w%>ylA!sAo8A&7i-l;ZYSP_=LsthM+^>jHot0~nTU9RG>ijeR(vmz(sLd;iL50_g)-*Cl+AFS;r+m<%p+-=YT(&f0xXM<6;=6a;@*KiZ%JT;V|g>2NqynCCs!C8GSu=836B=BL03E23ZDdY3^eL?uI2jhR1vNg_fKCTy00o&OM69BBo5pWc!Hu=d$nSU;%W_Py;ANl8WO+)D_}u)6yaW-8@vjh%4OgUTwUYdG94zOlT4=L(29e_W}4B^G9u^dJ)D^JasM|Lh+D}W8Yl6H6y~XmC*MNg+%07-t%k3kl|C)1BF@UzDhMB94*wz^<i~~g!Z7iJl6NB>nMXWYNGCn@FDJw`Ev!dK;(3UM-+J`YOCqTqsO*{H9z9qrPJ_LNIuw>}<8#){v+Zy9xM)Sk8Y1it(c;&K1j5Tu37L|z9>>|U0Xg?T8nYzv%&d_T1@2!OkeTYx22%5Y=3j=CXhO`eYtxSX%1jhg?t<GZGXSi(hF{Z$%!S_w#3?VVp&I!M(l@wD_>DCJdf=81UF^z8LZLmky0Alk%@s2J|6A5rEB9{_0eom-b(X7W_@IO9yccR7zWko2^O1!w#Z?_MP<p94pktHX?u@QFkyz$Bg=u+kMfzDvKC+Zpn3v@YpZ2OCQF`vcs3GH_biJ9E<vc>h%3SN>WY(HP0*MHC(OfJP3XIWcvPI-6ASEjZ%)uKFuxBTs48M@_ssd1}bC@Ghd<*jKu+<@H9L_ic`NP8rqCQw|bsQQ<`cPBX8FWhq>n^m4K;(me85O?^Atf=%f4Q@<$?Me;2B%M@=OwnVR135Yug?H=5r}my=~Cr$=*FxCQMK%;+}0q-k&#JpKWVA$7!Jo3Y^h1KnH6X#T74FTgQnk??{j$r-~&J%Mr^43V+Y^%g=nxehCD-d8kpCeG2!80&Sq{3i)qGbI<_0lGz|v2Z+D{J2f(-v%>_Gj86U}aU)zC-#HIKjSu(%@5ZVe|43;d|?A<-Gv9*W0n_!?{j=OCvVv>?%{=UdOwEqBQFzH%i))9HK5mU?EWia=J)9U18CI6<dJSCF@6{Q`H29%2Pg)nU(Iz<Cy(m3N$ix<%m|FJIl_`lCX%z>IqQmBn~@t~vybzN~&F;A=BPmw>Y;8mg{nv7ibo};qf$?~A0m@F*A1$^LDdNxS|+&pVeq4CO<cHmqmZ+PnnHM9mTZ-*(=z^meIQQ<M=FW#%NV%HKV<DogU+Z(MJB{QyFvP%_BELQO+3lq2!F;WQGf1fI`zWy)j3GDCv!ZTMa>-7uzpf;j!FF+w#CW#HSNl(lPF1Ttjj^9$!;qWzEm4o>v=!d&cnq+rhQU{7~q@)xqabaAGCi+5EsXOMd2N(ZcJYK9--06897uHIcB+WPtG^L#~vMgOGfJ;>b%*3AaZL+w1^oLxF5Ox9M^*fg4SRJLpjM!y}0Qi3e(KPK1Q```tzFemzs};FhT`=;8m?{s5_6A0wQ1T-&Wr&dfP9ikQVZozOzLi%R<uci9u;`;2TqibaO@m?|x$s_)h>ZnQ)C07<5S!zg<i(WRpS@G4y0Mo-z{N6%$(O907f1F|&C}J>#@dj{^Tp=V=)rcGAMh{>qE$!h##nXxyP-hIPXHFQi}IF_lXt1Iz+X^k(5YAXStlI=NXMK0aHQhpU=3>83%JoHlVY8cimp8&mQA1lf<m+vga%Ytv=N#B99bA3NCWIq4JoOJ=Vi?;2whkMyA=#5D`7B<4nm5nZEZyLq~+62i%HQk@Olk<JMgUffU5QxB6!4e%tC}&`*I{T(hA(5Z#R}ft*f2M1s(OJ?O5&1+_ssmk#z8%nG+-Ai@!$F6ly4bj7ZguDRj;66zfc>w$1H|rw06Wm6dJVp;5hDZz)D9)VqvQgG}(<54KV#GZ3>Uj?8$_kuMO4J}2lB**R@mX&K|IkGjdjYIkv!0rhiEJ9Q@mI`)?t^A}Cv_y&Pw+h~qlXT<AMl?xU<RbWs%N3CcJQcXvk)m|ATg`kPLOL(Cj4n|FJmIs~$(nUT>>aKb07@!%h#{m|bOaJ1V7;IR|SM#T6Lo|#a%0sC{!g*-sot1-hc2K~rW0YjU)kWAykE!Kp6sYC*d*;&dQCKerzWZ9eX1+}*UaP>(+m%k%%{!Vh%H&BK9hH7^k1kZEz8Sq0n(jPzvjEyFg|yn`b)X!pgNUbjDbJ&xDDIKo3j_~>>Hi(?C)up=F3xCbL!KxHorI{DC}r*~oUr2(*v809wfMG03K$na|GFgMp<K6|hu$Z0epU;?*m*viNU#rZ3t}jWZL9AnoHtU%Dnd&caC6s>Ux#IifFK6w4e(rXCyo!8v`hVND19p*GT~ldp^Z)|D1wZWDmj(lUsvhiPWF<OZzo`*n>#dk=)Jr6_Cf@`IMKxhZ-v4~@GQoe+(W+vS6%Nbml^?{zjrPiT)`cR8<o%FZvKmrSata{l}>1^Hwq)$#2Wi=EX(2rY)y!prfpm+bLel&lAPGT)j3~Tm^i}<pa4O@hEH)vbMhbfeS&n&1?S)LCxi-6W}Xqdy%t65YDlP6RI%>yDYafT$mjOII1soi^vs9Cep?~*Zq9W@8{Vv09nf!e@=F&Fc~Cd~Pz8*VxeJ#s;EMz?aUnX~1dvQjgnf}g?EXPG=}Bwlg|7HY6O)j$M=c5FEs;B{v|Hj3nC7>{-oK@z9cP&`hFta@<iKqu@yue?zdcu4zi)KP6F(^GP%H_c6vj~T9BiQ|aa@-auX+qYpaAal*y2_`iR4wB^T}^^oBaDcnfp&wI;_}zVr#{22HX4P<^YJp1C!7WO+vE_u>zu3r}Zcjhl<p@bO~(Wt-1FDWR6F2^cW1msTWTp_96Q_zqgTsREMGT!JuuSd=IOkzLdZMBfc4u1r%UX9-h>3>Y5nSp!5AT!~hoBxV#zfXk_(Jh#haJ_O=5Ps1E_zoIN5%!Ff7|%P5mA@tVmy@gI{=HFlEg(&~OOR%Y%Cq76xkv{!ux<mrNPxVjnsJsz<CK1g<Cvy)l6^2K=Yv*4!^S#QbQ(vU?)=RB7p?;!&M!3wNTw=W@wOzsl7WL$pn<;vd6Xu-Dwf`H4(6Q2-?lx3mJxJfUQjrzzBR;Cfw9%+0Ose@J+1CVO1_l{xz+Qrw#96b#-a!B5+gJGd6%$|N?g!S+`%)4}C=%fOQqX!2BFL~lxT?MnSRiekqZA^ad#nR3_erk#rAXpb0WkD~Ua778zQXYp1FOVp>==g8!nwz6r<cE$bV5e-q!e$eg4<Q<Fyyig~j=W0E$Hh*`JRm6;rdH8<Nf8tC9hS=_$grj@QcR29w>&;8wJ7GNkE`cE{rr5O1y`e(T|C5Hh)B8;5e?+Raq(tL*+vZ!!u*6PEkol1E|XIVC;Qa753sC!4eGZX|LBUV4fHMDs^zYyFHQ?8gS|R(VIWkneiCXsKnfe^2I1??nHqp?U14~npbn$)4QNcQOrjQKxt{dea$Sj~EnHd^Zy4;i(%*Qm2?D0o*8tW|7{4@EQ5pP!?w=K|6in{;VE4cbdCDeu;Yx<hAh~lFGdU851)c~KRG5jscLfLN!@$;~Y8?QsI4)49yQyRS2@l!L7(7Ye5PEa3Lf3XN@3CCL|4mCV%v8iy8gG^LN<<HV&xN{yY981<m6bT>E={fV=s)cHkAdKKN_$oinB!>KZ>vyMm$1vSEaB5j9rDn@&%B|G@z+#u4lXV08s;4EK<6a-bS0@Ni!Mr&ar)lTa;1=Ozsl(%f^-Z)t(>7xwlDr*-X|=a!mY*}tzXO!R;CO8ddpXB%=s=Xhu{k|1+ubQ9k(RyL(_SCIT$DN-@Giu<#X~F@Z?5DjmsF<tJn#4{6ofO_*3UOvNVGS-PLjdBn|$2knBC-rIdgzP$aUtLHwykm-pMD6KN}oafH3RVc4{VKGqHc$UNamZQvNns<WeXTnVnsjY_uV^0v!H7++<iIt&QmYkS#~5;4_}!$KqltS1Nn+m2Gdle7uUl56X<ZE4o&mGED$ZHPc5jI^ryb#`dO@hVwwq-&rDm)^B{wBPd=*LUuTmc`$O9h)A*2%LX&AAU#;EJ26!vGypYuNu596d3KzOSL9~oN&{G10fsdx(wCFU`EP`NH@S2K2m}fLw72z2{Rg0cjGB@B|xw_x|&?l)rgrwOxCz?D9iQ}wo?CVtm?hqUE~`GfePSf=!fdoV?=3Ij4NW#NSv2Q7cRv49k&!#!Ehju6zFlCOu-zT=(V=CJBQ1et5T<9`gh$R{nzL_1UBO~_=e8qZ`U*DK#CTOAKw&1)I~cIPxk95Q4-=rYaPvlTPY@ag?JvX9mG<Lg1*G%M%AVHn}zu&w$u7h@KPxC>@PdpRSASZ9(JAFX_nj8N>V}R*GTe+Ca0;n6#&WMFg4=!ohw~uz3a%%O;58A!IR2c!JL6|sQwB*NWcWU78D6naDKar6(sHMd7VJ8e_#z>i8?v!M*p{tw*>68izLr}C*y0GfiLDRVMPM;ci>B7G1Y-K$3;E3n^^*Z5z>F6PH%3u<;(7uz*_=*#;X5rh%2#Jw(@Nb#!fUhZ0Wt-V~={(DqLZa(9Rd`i8kBlpSq+HbH9a^r?pqyDGD7ia!jLyws`}R%?_Ow3XXNmDYq+yyMnnaeE~0!i@CEKiN*eQA<bW{dA+JH9G8|&&*N@2<v)|7EJa6vBFU6tLrU79#Nm)G-X45$3yHg4Nb~yu|G#u3N><?d1{;Ykr_+8=`S0Q@of-%KaZ7;~-2#VOR2#pRoT-w4`n+Bhs?uRu7?pV{Xu+oE$dUDxeRRVH>D)C@b6snAG>%W60JMijQ798jK`2xcE5-O>b|4YfA$yCN%NKD8r~CJMWen|12yIGS#oC@WbW}XKqH^EngD>;?+k&7RdPT~9y`mxk@sZ|f&1G06lJK`=a{x%v_Rt8IY)tN+8A?W~fQA$uGjr=ScksCx{E%4gRSQN)mNE#OZIY?D{JAhk%jhbPp)}@JNS8iiV1yuJQW34yz0_g6W!|e**+pPFYgV^qrrtUd8!(!F?0K<A56dyg9(FQCo~eeo0tz7Hj{x`W)m#AtV2U=bfp`%)dv9?Y`^Dl^WYB-FpFq)((GgH|j@SyB$$P~pJDQ4R);z=o=LI(0kB~M`_YU)V`})C{j@$jpE(PhZV`>pd7jB{WSe{w4rIynlpRNxk_gfOP(=NJU*tTE{f9(Th-kRQB3q#ACSK9hwi~<G$(nt)e>C;v$N`@*(G8+f46vA|G45I=#Q>9k*XpZ2^O8ysGyqzh_WsXqticrs3TtbIYLIDJ&{9i)JWJ3o4to_RTe*(xYdIAmztaSW4j2ey1!y2?q!##3ghZhA)&PK{wAjLH(U=}i+AbbOCtv8ezQXwK<dLJB+i*rt}raS-ONBA7leIN{@K@x!ehcVW~KS5No@&-vQP1(gn;%Cxuax|@8Y6oRHP}Bt2erh`*XLVejq>np^1$?fk8^5TIJH}cBcn~VWevq4RH1p<$V%d^@wY8ES4#&z^lrlZuzPiN;Vwis#6r^e1^rS^r?gqJpqsXnxR<*zt!h{blgA+$9Ch)TR$;C3@yj=YM1b540L&JxUvk%Xgsc4~<%}+yxn$?aZJ7&+FRk(PrT~yeh)&t};3sSNDbi(^ynuWJ0-7#i;`KIX|_(3lu;i*7y2`J%xG(5H6%n`wbFu$outghDl4dvVhrFI36Famz^cKWexWKCFX7JGJU=F1zrjl$$R+(q|fp`fUQRoRW8gww6%*Y?)#0ti2XE)qy)#SOM9^=EKsS30*EV%x;i<>NXZBff{5s9bD&mIVCSJ|!{m6REX>DCyDBXyYKc*}CmUhjY{S(h{TR%O{W+He{%(lU54c0pZdxT@p^<nVjY?Sh?L5D1p3e_x_|_u%i=77HKLGc!OlLQsWyj>ZYx*q!E)K?;5X^v&*O0-~2#@IEjvNh5nu6`#+n3=lPLeccV!oj7G~!;(2Deonv-IAnM@0UJ8^L8V6*tZ^hI*;5w``5>q+EXVa?>K9!0bwhxR^5U!<OJpv9Ppj-0C*5+E2G-#J*(1zzox1ho;=l3em7inXrpp4QIpwFZa8l9JJ$B^_^#N7t4u0=dhC+zm>mtW|P2;(}rlYKoR2{;StVQ5bso;DOUoS>n&M21$Wh@Rg`1hYHuEMYo#zE+e$<T7W@p7iSWKRo&4(^2Hr95+Jy?6We+20Q+fbq6Ei!hN46D=bRq@K!UJt|7v=psCVOgHfrZ4J%9fVga39INoN2M;4coeFV44qzp_xxAgvc981aJP5HogbTGr$&gledh&==b)aHnRtK5*Tf=EY@NMkaKjsX!2Sb`j1!KWTXdz9dKz=QV5RP#$2&;y9_COdpQ++xO!u-*$Q^Hj_HUlzEa{#o~&mc}k5fTpkhg;L!kyVt1x0{Sbmz(xNL5oQ%(9qe(8wA>JGB*U?wv_uhkV~YBeZI(DPP*ytR6Hg)G3mLo>koNDq5=}eQOD(E)Vg1uX4Rzcw+5vxnZ7I{`im@&Tif*sh7QRRyGw&ijs96I=T-(i*RSjla?AH}!N%JlcXe1!IEN)Ot&ECVsOZAChVS4sQdtLA`0u2;rllWwqwHtIk$Xg9?zq$y6xs>(LiMN-~0iJr@%FR<JwX7vJL}M-n3x$?G6dAEugX4d`;AeU%INag7xk%U8N-Z;zfloIk6uQ7Lict#g$L`_BSbCY10tc<qYgnZuHGTs8?6{}b*$)&Wxubr2_T&oVANyqLIOT9XT&dy_CswJ^r`b*+q!yL?#V}=ce*krC-uLZi^eIP<*96`RJ|t)dIVk33_-bsjdUpc}Jh&Nme}S`oUMA+D3;s`b${2R4hG-KPxgShOl)rLJbhNac-O4bN`~84_cdanv9DQF;|DSzwM-<eW^$<BpXeA{OFqai#9imSgiF?ksArAQ6d`7GlTQH$LC!-^*p<*nEf2(@~v-~4gv5lXn<?5Tn?PNrnoqy+JHq~c=tT#bJ>`CzLv0`#oeBjtH5Y8__ILFOdxZnXi--vXql06|<w{D=saMu<K0>t*B_3}fdLxi&borQr9e|?37UlqPNRi_R@4bzJaKw{soTOy*aXAZ3^Ry5n(qb?|^1e2{xrn~Qn5|QfZbU%gM(zNNFD8DpF-v4Wj{0{@GE3A|VBUeNQK~{<^6X0v6porj>(c&Qx(}oU!(b5<OicqI6>^3rshC3LLx|vDDV+C0pYxu>GmvoQg>WoCZV&pr|%q@hT%>C-zn={#Ewk$<GI-Ml!=}9$T^f<E1;<&9{AE<dn)P^it2k;m?717SHV5!I*JQoiv5&GABNct1ecz!~CZk9Bdt81TYUn8+ouJi46-<wH=fjBZ7mMpSl+|~S<0^1@X=WvA(nU1QM2qCg_Dd5vOQZ5zg*{?FZP1B_uu6tyVg(y0@tWKVa^RPK?K~`5Q{cpMZri5~xz{n|hq_wHzQf#avgh4r-0<voin3&%n;6wiP93Klm$j^`~qvQQ?n8ph`FC-wYl2)3W+GSet*e0jIeOLOSH}$C$kb%-12yea5QwZ^A9IWeu+pHYH1<8)G%YL+;p=iq7mPnTqiQ<OJkEt}vyJhrE8t+iD2SWjm)I(}K2~j+PyLlzukW1PM%CJk1jOdYYS>$5|(QnVFtamHejh9v)OUVBZ4-l+V^XWx|5L8w`ei5`sToR-!8yJu=tEH#Ekd6@$92_XqONW6*U~#6j%UYe*6drs2uDFEw$rNx1!mMGG_I0`@%g1{q`egqxK}6|Q1ZwvcK*o0nlv<}H#*U<K3Qz~l9UTE(`qez5T?Jc&Adb1n8%IX0V70`kzA_SH6UiXuW4^-0m{&42-&!Esq<}V_LigAM?ud~NfVUV~;h;sxXB45_ND-ntN)|;ZSrFG4<0S&4Xd`TiR}o|+pGv_@zU;ZkuPK6Ypjs`^2+*s2v4c?g^+lQAG}F^a0tHq0=go0!gPPhMp^EWzG(AcEOxOgd8;2wZ76jE^ZDm<13VzR_F(g$7V6SLX$;34W6v4;jN06SiM7<p{RoJ=x>U96aDd*UxXA6Yr(J}ZaOGk}%`qC{5r#iLNmMFMyV9yxhFWt6T-HLgZ?xb3XsKG%<r~J|NqjYT~s>=6e(3UI!pkNg4h<;|dD0HWWSHSasCrW6RiWGANt7*g0u(r4>_h63FN83+wtzwd_=nn>kFyLdlm3(=Us-VX8a6?yYur7_TG!1<utupfn+LI=Bj!=0lFR|hT2HHaJ!z}!*p~CX|<p*5F)3YU;z4*t;cVXrXVKIh7+xgKhRT&4+j>kB3lD4ToXDW*+wD_=(K*iHL{smZnT)5S_UVy(XC7=$8GQTyr=fe<i5Ijw{((=3Ft{fvSTjtO$Zc<#jnT2f;Q~2<`cKoi`_J19IuJU94dH=9JuUHW>Fj-?4jE@K{QsrkH$eQHV->}f)yW4{cLW#~jnBSsK?HLidq?KY1WOsOIuD0^jxGadL0S_X6ujEZAJ%=ecd!K`4Z}O(yUMv{i87!s}CoUO}Lm_f7#mL3xxjk)n!JZ@AZm?_DACv~d{ejIi+Or2~1S{qU)j>E>hACfgXmfWKvj5BMuP(t!Srjr>G~^0cm&7`_V7F|pg7H`pFD_MLK|0#QK#qMFNIwFYLahQIX_Bylxe9Zs>qO0lg$Ae})|+876$wW(+idxgvSZOwK?P71YOJJ;PB3or&h&P5FrmM5PSFU6pr}bGT2VqUTIbWY^5HgQU}r+2)!`Sdl7L~anyW7;-8t?|d|;^~2LTkYp&X94g3jQGLc%aBgMm1yIt>7tjxYjNz1=~N2|O6jfDw3Vb1b@Z75KNfz_xb06Pi&hRa6FmG9|gPFS$0AKzl{n08l>)6}BFMuB^gm8Q=L~@Z_j&un@_ZKX4gKm6_uagJB7(#WLwbX^p<0Km>F$vlp@(L4_K5$ku0`BreXeq>_?*Af0#sA(E0u$Ed7GAVu&^iks2WqkD-(FH$jaL0kQ@J;oHQJHeM7MW$?KGR$GWR%2zb2nlXcF22Yt7-lh_^Pl=ZL;USDl~g!bC#uolcMpHV@Ot168Jd>Iym}X&ewj+yN_~yk;n0U#Cg3J@y<^ef2d$M6I1ppa$2E~DhozqA-O`*)5%}Izx${;WVOiD8se_i0ZU!vi^!;GwBzr5*>Segn8r38v=%JlZtASREeFlpbvMPO=Ekz&?v?_&ckleyi2zOo@oxDLQi6Go`X(?Czl2%={Rcx@(<N%fmp{`{ZlJ}?2o3&si0D`g%<fQ2zj5#i5%SdizP=Zj?Dn$u9YLQ_Q#?74(=Scz|8DTt~=FU<RCM@slDd|%$Ss4#5Y2)3Rs*}FA!0O0YcL+HIcj;kT?o@g5+jR0;133GD#z(2BJg>jy8l6lmIfYDSxcszKGNt|s6|<82nJlhu7qTa`?!HCn>e$wV7E`V+QlS&qUH@hEL|_2mS9HEkHQjMewmv7rnSH}=h_B?Oal}5k9<}SC9ax?I*o)|~q$fgusI@S-TLT=TfpJuNqWJkJ3oJ&kf|P34AHExD@^hg%Berq*P3K5!Tx(*o=^extl588qI3tJ7MS5cp<}+E=QyV$Y=9Tqx{GOV+NV&)^oFsT6F0pmjFm?#gEHq~2w3lTOqZM6&LOL|*K#d=@4kL*D6s6_*7b&xoM4v;N(-9AO>*CqZ3|_)CTfXVsA`YVi#}l>!sPUbRubqXchWTWixl!-YDk*IDJR8N_Q^+j5J*f*o{0vsJheSGwJ=Nr%Q)KOuRh2}16Nzw>gGF}WD0!63rwIW~8B~owCl?rM$0eOU?6KmvGRXLBPZo7mD;soKn=&W5rm`De?&0He8u{WMqLxcgX2b%MSqCbR$Jga{c;^#fiHKLcz7{$*bizr?{-gq&M{Lk2mPi6bc)NcK2$_qmG(e#<Pf;(Jh`GBz#S7+wk0H&ZcAY9M+ns9z9Ozjo_uH8i5}Cf=6a&_+oOL`po9A_>K?_2yTVLTrGVuY!auz`5lJA_WtQg?5E-jp~X2dI|^nYMAHS8hCy!7FU+Bv^-lV;vxWT_&ys<e4L_FkC_Km5P7QV)La<Q3F=&shm6h_*SCqPr^enNGhMNcC5t0ashIKCr;BTFDT5X|R^OnxV5H-8SnSskES7*!q1e)&i$s2nKR3<%*&%bylP1dpGVnFYZQ!MlK+R5PK4TQ*d5fgAq*nA9Q^j9FRalg52*EfW-zoJzXgy@ZxLGkK6=(t|bU{_+phr`Qgv!`Wq-4Z=Co_cez1WCjWr9i>k|A0D2`c#vk00tj8$4b^A(~1cM6UjnDCE1c2w#$w(L2IvcI*NS|)6=@v~x3jz3syg6`TP{D7PXQ=629QdU5LOpc7QxU83T$4OCIivyzjKwFOyZ{cRS*9b(UbseHb2tH@AMAIqp@$5My;X;^xpX#vD=Uf}nkU<Y@P~T7#^k$-M%uBt%N{<kvDTcQ0dyBb7$^AM!h@I7@a9ugLnE3no{s>xE2?ixT3qv4QBq0EJM>Rz9q&~(;U9x^^j!WsvzTh(8Pnan|2-;Xl-z<qnvnWDZ-oQ{1Qo`>zCB3MR9z!)Q8Rf?jHxn~KJ3I1vn=T0USccAtZjM~Zf)I<=zGoi6L$|&>S2z8ceplkLTD*nrvy+O9o^yc97g~VP7H0TWYNRBfIH;6<pD{a?HwIMMv9LsZ&iMDS9nK#>sFpf>cQ<CchEG84?PyN@_<GlI*1u1h6a1$xzdTZ;B(F%=m#9qV<L_Cy%WbeOPzhB=plsDTIJvl1<Lk2#GqA;`abc!R#(&vSxX8@mp@A$j<H>hI|x%1D#R{x1nn2VyEVT$l@j4DzAVj4!Qq_?doil9<NT_Fdbq?GSTSXoXP)`=hEk*5PC6^{lnH$|1v}7NuP+?L%m&}xyZH7wv|+1<#@4YqTWpbXX|);7crpWgJoA2;v$aOUfWv`A<_)J9c)&qE19X?5GwobFEA2YpbD;i>kWST@k{jhBdVy%c?>R8-2C-~QD*PZIA>;LnOj_fE%t2?`XSKCQYIg;u8WlM_zcauTA?H+>$0@hr#H7soGJcl?PMZNZsqWW3{b=-4?T=K_RZ+}iUTcAR!(NTupk(OzOw!PL#wib+R@fULBWplva4<LIr2$BAsrL@o@EX3Y*-ViY7FIE1+>~GQm?87E`=gfrfhPe-(9MS8i&LR>kjP=82_#9E3^PHo6FJ{J_a8cJaxa3JSHzzdKl%X&AHVQyGR@mUb73zBDVrNjDoL@C7Yq+N$QS?_zyjC(`-QhKhz@bUQ!N|jLN*K+k(a7lCP~8b5#J)E-Z;`bndZo^KjdHKYajw8G^JN5ZzXWQ8K^f+NPL&Sy#kA86{)Uxm&!W_^>nH{jIVA9)B#A_JgXX^laTy8U@kD>)8;oXOD_q;2XHh44QayCYBzvj(*#i>9`nmngLLGR;J5Sm6YIDzB9MR4e4H_U7!VQ`4P0baP7T8|<PIS6Lt8aoMXGI{V2R^zCWX5EysbdwEz8aTi4O$RU5tmA>G>Q0OprbnHW_cIS6W_#v>7?y5TAB;?YIYzx#6p9GQ4)L{OgzZ)iRdJ&{3;3AlUS&@no$TfRl>E0dIPKZdgz>a}FPrrDD)aQ_I9GD;aw=n(hZU(sLOUrH>cM?GkYv6dgjhT`abxCA4Aopj34r8sh8RO7qgG^WLipouGfk=ZtJ!=uhj*5Yezo(Z@_lx~$G*6oGFf_NI2x7yft3&geH;i<EK-!t{w9Xtub(jA?_qVB3tGxoubX%&NTXIoU+37%>wmNu=JIdI0T*8mEC8zs7BNKO{Cu3$(`D6)0pD6NtpkC?684&b^;GB7oMps1IP+!6e;PB>0#Ct%FNg0<TKc9&(sgFE{H))fpDnl_{(V6XN;8S(4FP?l8|+y4Sg>waWyrg}%qaH=tekQ7|ctYIrCf(y-WZHiA*oDVT|cy`34^(l@t0L7ESXYdmD_Dy7c{hj%x-x7$fUFI8NvBa0tM3~CAYtPh-6eX`H7V$Q5i*)b-LMm}r*y|5!$k~*q=`o)b4?J?58v9wr_CDQ|~Cs;Yr6?UA8V?X&q7?n2+!g24==AJXOCI8Hw-3V_$vU$=P;G%UAN~2%y@D{$y-c+C&G|hC6;o00t<aR1EcyS4;v4^}H!t1bbzeUcAgG9$Hh(MEjm&$j!b@al1QotxG7%5P;dw1PPeh0`ET3+|3s~DV%bua)_G7)MoU=XN{pJ19QR1CK<)pC%)a#ebx-SuqqM?16L?1!}#wyIR$wZ&Sn0qaO~`+v~jTem84-k3G7)0hivLa?^%IHZfBxyZM~0060G*-&otNqNJ8(^>UU7q-=3DTC`36a!Lmrga*i#)jGT*GyfwpSD<Jb?u;Eeq#`?q3`2Qz!p;pU8u%j4-1A(NDdcNFLo{VlC^pCDg4)l&B#*gXMeC7UI`QFZsDRS`mDZ6!(3Q)H3}KsZT4hkQoo;Vaqly8ZP&Dv`C`amAOWLL5X$+>Mr;IGfCO#qT2euasyoY9?<i-N&I;rVZxOu2f_<3h{l&FANCc<h*ffEv@g+mdq$6*sA$#Z&rACE;<avqWD>49>yvm&V*<eV(A{UZR;XL&#O}8BU<(RR>_d}OI58KAeNxOLIyV&Opv>*ie0aByPbwpnCIieUw$?+$!s)f&`>c1o=@THICDcR>vgS|r=a+Nyt@iE?F(`4%axF}GXQ~;O{LvtVua)M*iaDByS8ZKbbNiy_r!|Nv{*ApZMGf*EvzlYhUknCK##fiKYaJ@G=zl#y|g$bHiFrVr9wv)<P2b(ZX8yc|5E+rByNa9LFyJNUC!5KYdD>UUxhBMrkhlSR#ZpCC&9;(HbD?M7BQ5npOe62H!P)<;ahuKbGO24z3$h(Cl^674|@r2sWM7kt`;$U(zXS2tg(Cv+vl8NPPStFasPUq3|EF6S-PDrvf!!S^Tpu(@yqK;PmtG$AQ5Uqn6gn>U$Hhz}TBk_rv{5HF{jEx?-j)`q36SHG+yt-|KhS(*CJ@LjnRM)}gTt8)h+A1dZ0Vx}z^0^^4cMZ)4<Qz)t{ISf_VTGKGcDpVmux7Y><Ai?rQ|qctqN~>(kf#HW!G&MMO8<y=W%qHbE9w{8ED4-Y8Z?4&Gx${25K;mYLrke3U*CE+cs~4ev8qo8F^>Eq^_WG@e{e2Uoi&vaQQfS_=-5iE`0w|;;WtqK(i@=KLEsI0c5*Af)5BltCFSgvHkam)cdy;lCvl7=Pw)fb+jTI}0^0lH*y>p%!c$C7;4~ZDntwl77W>F=tdOAnJ~jX!(`=fMi-OZ@2IatNs4{mbcfjz3qGHZNJAjDeo3S%zj<CZ^p<|2_5(d-9dNMFYCK)@$wc1u?Kk}Xc0>p<k5E>&2XffN|r{_UtHe;ye8z;fTJJU}a2z1XOM`&teS-5xgd|kA0xeXL?L7FZm*{bW+;wun+aGzp;Igt#A=CNOzr}qMZBzb3@Gz6#DD`aMdnEgF1Fa9d46lHB+6jB3e&xBsJ2vG_+E;G|PTBfzRo3}lCR<JtIDfNQk#q(PL*zt+}3pp9i1a97s8ace5m@GStV2f-tzLeUmMBC0;xu81?j-iP?47WVqH0ct(IJFO4oPUKsQ#@w6WtQM_3n{wNU8WR;!Y9@uj=m4jFzYJjZnoz7EVPC8zf3`+)|S2G6ZlqbJX`aH;)`uI8*KTSu)}q_iyj%%U4u9m-2=4jmd719W%kr6ZILwZ;#4tfUMnL-Q17c{fV}wNr<G#~egf-31ViqRM=_5fVUi{iiD0N>AaDRQ*e)M260l_ZZS+KpicNm6gdDM?HQr>!<4#NBn1E|TQ2njQtM59NCuS|eKj>=tiUYL6(z0<@kRpiJ08Lsotppjqb1&&o38GLHSv5FKo}y?jrEpplMsbN+gaL$eppEq2BJ4R)$+kZ|%x+vn_#g?+A7YV6%X6A8S}Z?!yCJ|AP3<C0I3(KTHj|r1F|IzuKTWmc(EM#K%Y&^_D5<q)z)`isiW6Tr-3!}Qba$x2!xCvrac2wWG*3M`fl!g{@|!>Uf-yAc)lsL1PPH}X=!se(V<W8%-odv}1Z&7yy5r^ZXud{FCcfd!gOjXskov=EfgWFP%#!DsQ$Vam02<yZHgP0@GWIVv%vVKNS?UzFhcBFLc}axs)w#y3F^5)zMaG|0PF9jeOJd>(kpN*e!~hv<>)NQ2Pf;lp{KotgGyQ9wmI)+*J)WCF({Ig~VywZ5gl(~xiHIs-5EK_B;pdy(^wj}h_<<BxW6ySsOArFLZ(5_q2nQck66ecV?C+V&b_JRhGkuK8Y2B4HtMUNX0Wry9O1D$tE~PyU&*n~)Zl>c5pSTkwT7{wwopZzED(A_fbqFe0K98{vPvmril@CD&IW-|VqleeAJ^Zo2vnrnPPFhDfGJ-M(<p5*+ceaQ+L;0}aB6bHU!I^bffbgrXB8u;rHPvDs<_k5O8bv`D&>j*v*QWURe4>hfJO`(%gBWgtx0F?9vZn=DMq9zfWr^%fCJ%g~AXTnl7j*1O0Zrxe%M!n8X=TV(d39Q8i)oqX2?i>O!ar8VD7@XruH|cMM}UH1T*S}K3c;AAbebtCiR26zjfCh`Z$$*#O^WLq=cR0?$$wX2Y&E^hnuwHK-)w38OTin@6lUGvcQf>H)Q1k;MjR~a12gsHCVTT0^Gh;4{{Ry?hr7X|5iT9!cyx2<!E>)*u9DE8!=BEoTbB;2p>ia>PH?k5P$|J-BO{d4keV<#PTd3kt|OT`AJh~1NCwsvgH4AW&U3%%#VX<^#r3v$iomF6{?#4Z7Ezbp_D8bLz0qR4MDN1kfnrsZ8T)I_4q^!AHGj<1OS#iHn}00OjAO<HeGO1s@FIY;FN-Bmmcf2;U6ykL>#@bYcd|%PdjXAX0t1j)2RRnA8bK1wK4Cp%tp}Ji`RH0KvR9rAD?Y_<6`*(f)1&A362Pbyg${4k@uxsM3W)CjtT1uYae^{OZ~Jtj2_czc{sopPpwqO)Lk&XZ1F06>QQn2$`X7XzxaI=-0ea5%aRhbAp1I#x33O=UKKP0s*v<>qd^&X>tRYCjDx^UsxYFV=75V1zRp1TcP?&<UG?<(}vQROR2iYG>9MV$g7cM!k(X9c-`ChZ3L&}!z&~(++I-0RG+~kM@0EZj@H#VOPg2r>5pGe9?SRck5QcCYl7<rK-bGVx%0O~{YSu?c7h;ZMETLtmLOXndD_s#g4bvfd^3H{eI>Igihc>RMs@&o>&)F@Wn3;e?JvxDAA0KpKj4xt<$LJmbOjEP&6_s_u7lJC)0><8PP+nkZ*_`2sVGLyaIf4RU0$*0k_i58tZx|%nIuiwY~qZ1WjWvGa5ZWnj3qAXI?EC#L`DcPCCf39<d%eNTd#&RUD7!j+ZmfS4557f2<DnHys8D_kF%iF!`l^JZodQ&;STgWk=o!EMGY+Mni-GLhs#xzon%s#jYe@f@HYZb%lSJ}nGn}U36g(IcTS4P2-f$Ie(keSU$LTmKA7+{2^ZP5dwj^aM$7#bOhg9>e6n6F(0O;?cfZK=B_Mx(cmA@2Yo<+Nb?NwjSh<oNv{nGHH6yUp9UJ8x!Vvw8-KR<SxWq$Y0^rb3-qrg^t5(iFxxi05s7P`R>roMX<71p{x~lc`@dN4LtSnx_pD2T|R~#s&|5m75(SbTD7m>Mn9v11cBO8hBZQ^ALhnJ%?0DmuHmx*f&ZFVaDv~%-U=js98%bOR!VR+pMz2``ephwb{v?Ok2tC$X)X%e|H%))#xB8DS;u+Y(O`4N+vqeUQo=ITb~f0d}v|(P3Vn&>LmX$ZMf?6YOwj>Hm6c?fjcP3aD@z}QOP5j51<BEq6)eb^$UOd9-XuSHhw00Y1L+sL!DLWYA+r~HWj}sY6LaEbq+y0gdWj8TZ+VIHlK~p8^3`(_nqUk@yRn(OzFE7R9mLC#i6#gGcveLwK0L->nBK}2U8hG_ZVcP`7f52!LYVPYJj|QlF!6DXfGyVlnIo~`mEerCVHWn80Ijh@m?r>c@D9Wz0e@7kNv;vXa<CEv!91kW1jW#!hL6;oeCFk;2I%}!hbnE_cgq?+Gmrx%VpEMtvrw5+9N`2>^!4%?ILxJQXr|W3XIy<$l|AMetH34WRVvB*W^9Enurua@*;2E=fI)1gU%wZ+g31L>>AsejRqYeHq89t?Vlp!WW^sNb6AM*SUdd!i&AdTC$2uQfiz`%m(p8>_;W;_BO)ntcD6;nCRe;0irLxAbQ%2kFWk|=`M6gtLUKZtJ6&D6>}tBO#O%i3Gf1=Qd-Ba38d`YO0)9dOMCV4MBCz_Fq}LwnzD?!nCXNFM@*G2)2*`x&_EV%1pF+`6`rx$*t0QRMM#KWk0D88xTC*^%jf8?pZgT**+lxCHvx$|IM6a_CA|r#&k+*<BoUsc0&jLS0gLQ0(90UfXIJfxn<i@;00!yDES6^XGVRxe-d~n7LSHB(fJpX!~nPwXV`jl(gh$}TtV+BoNhyBu(#Q~V__-7i44%NehCcwUm43x>CAky%XQl)aq_Q|14kLi27LcTo_NwI)pELdMT$*+3ij_~yq^t2O2-lo#<Zw5jL<D^3mS4k>{2QqWJmx)IS5VgRrueDk7`_pO0kV{;=l22-W*b;*=-;<atsgGQ@s+42V5R6sz$#(wgykRSh*{@P3+ika=p3Y5LHTp>qR8Hh=pbh<82FKUZ_f`=AGDWbiSRK+gv$vdlkq+>XF0D7vv8G_OP$xBOMM#&P9%<_)hOVPTXjV3YBvNn`?Rk-OUd^#kNqfa^(PIO6jV*LBST`$IJG%>Ze4m3MaODXM&m|+oLOqM>q*$P$Z!O_BjCJ{M@4YaP^-BPRh$z*croCEqoibJ_8Yp0Y0;l4PaokQRcUxy4GiT6OCmO-3-X@o$RJRAw{~;eFAmn^_qNLPPp?{2b3O+yb69!W;!)pWUy&3+qbQ(GjMHZQ6)qA4C?|5}>8F|>J_itSD>R#-ak3i7@KJd{pvsIOF|1{(H)wkHGw)))p%zyrS&Q-&ZoRH-r&RZkzt^YNcGn9ne69z0_?fVK~Wo<T)YCXQWT3<;3pK~&`aR-9;W>X*NXF<ZuQMl1rdQh{vRde8t>QaB+%-5h+FP80Oj(uEecu=I<V4T!vx~!Z_js>Mt*QQ3w4<Y<?zl13+-u6w;d<7WgA3ZJ}tw1@qc4=5#$sUaMS!1t69C=ws(u6!jP|vu6zn9?w2+StxlbR1Sl%@Uv&_4=dcrb*r$0hXN6jqJyIt;amMYD|d54a1%E%T1zE$A9Tf}tcOmGoY_T)pK*0(8e9DN!!)b^~OrIi4w}P@wlT?4`VA_)Lp1j%CtaOipN3@fw<$tYBHb8C|--%&=FI_T+Jg5yhL+ZxdS%#!#m-S2Z1xUqc2S-V?n|<x{WICF>#X8DcM%3{0|hhgQN*{9vmg3W}QEkP*@0EK|!shPd&Uy??HHY3h^jXzTQq4kgJI&ED8Qy^bNs6eEIdKDzrRT-bmYASxeiRDqu^$4Ux!Cj(~}FX`V|qu1$$ylX^xVHVx2N3)pYpdOcRu(i^>vwMf`Xwbr`6>D+()Im^7ZLvgj5>W$?6(hl(@ou#M!IlH4Clw%SPRZ<&V(FK>tURzv%$tYO-RpkoAm`dAr2tm6_ELg^A|EaD!4U{j7iinH@iu7<`Jv0<6!EtZ*$P7zbh5ho0^eu6B@u;|48D-%5$-TA5Y4K=e9z$jv);4@Uf~jkKc$C5SC}q7+$@GdWVkZR6q7rLm<`I26pNc);Ie$EOT5>p<VXvMoFV!6t|%9kg|laKu4;M;D1a1ox9Pb@7lApxP`<obj%*U!ShC}{(yw@ey<;t^0}1rlQqPW-|CVP|bCFgs;>z9AOna*OsMc3>5pgrThj(}pJk9}^;AY+8sn_A#$@zG1KZTEv_P&0c$H)DPPlZ4rHe|E>r{*+~SGFf<sNS+i&DS1&Z(Yb}hF}A}ge)nRbhYEN#3e!uZnCEx3!=|Iq>1LCQ8EcrlE%s2Jsa2-1bd@juu+yN2bzB}Vtl_TCbYONMpJo(A=F<K8|`qIN2zL3X;ppA^298<!chXO8~RuXPy?1#06G*n5CQQ?&I_yvoezVxTat(7nD;?cneSlSd}+@CO(5i4C<4l(Bre+2jx;Tlf!~7D0?yEAc;iS!VsZtXiQkhJvC@Hoz!-%cqis}>NCoJAQb3P=!j*zTihhEx{Q`+Mr{I7G>7WD+YD^Bk6?8}ivse6M2gG4qy?qk=ScwhkKrvM~``%+$9p_KBRUf#QKAgL-%|65z5V0lMb27Y`plQHc4a}ca`$@729O9Jx#}U9r9#TM=gD8(Bm-l_TR|f=jmM&M($v|%IUpP%Z8?l!JRvZ8*3jz=*&}w4q*PsvKHkdHmH`&;1Y@aZs<t%<9FzA$A-xL(tJ;ryFe`6%x)CKf3X<OeG0~OX`_Dz<!H=FoZGbAI5`+Y15@(B4QNDeW^W6*!B2~wvwUZfwo7XwBpcau^vE9vH(q?}}S4Q#J5f443*Wwx;G>nH{SWqxB!z-b?y`QZ+}(29obOaXFOdwTgPo!Z%JxInDoY_Aaqf#<>%`_ZKdh2&?Q2O8;6SgpHh)A{L!oOTeM7-toCK$7~gnLCQgV^u+(2^utVCayowPx(2-{uOef8d-oj;Si-Sg1Is!M#pw)nY$vp6niwhNx5B4($QRsl7vyWaXwtcfd&ILI3{-I017)4<u@$<#k?fKdD0Ys{%GM6A>~Oa44nCdfq{f54gv+*oW@`V!!w+58e=ICJd#ZbTk|6E#b}DZV>F3dhzNJmMneXeggf8@RR)zrZ6e_Z5eCG=avW^pAH{dhXZvaAuL!_E4eSFuekilqDv9Au*PYhV;pD-_Sw1E!aEf7-w;=L61|~K*k`Jg-{hq-^;5KG7cK0!SS@gU(mXWUWkfHRaMh1Fv!&cfMyO}=?-K@MU-!r0!QfJV_9o`J(bKcx7yHTTVu@tY;3l37fUqAuPE8|3@)Fo*HiEviK#~+F^!p+8!j&|DEyMcMLHBto~onGyF8qPeNF`HSJDu{#*SZUV?tmq|zJE_TnY*YH_W$qqL*We;CRe}#;$&{2Rz*k~C-mfcqWL74WFwZ87wTj=;N0%CUs8ITlE8r#t@m3%r>;6LlC7qwU><Cj(HtrB9HFR-7nVt_e>?1|e=6%NcJ>r32J<v7T9bv!^Uy!KHOO|_apzt%`{SND0eN>7HYY8{V>C-2hFdrETZtOr#x&Brmq)$*7ZC#W{UFbr<$K;Hhx}$2UK)&9i1c<w{*6Lj!X+bVN0nOWayDSKI{<72W?lz8<g)1|N8FYA+5eumDdrY>0<fL#4pcXY#Qrz5I4tFP{;Wjk!HGZIENT?`x(A2$>IBb~>t1w<O4o(O|TG&O1WR;2um{gS=l6fb(Cere(Eq~m2J}15ec%6X<+n@SJE(3F;J5h`dApl<Q_NRMF++!=g&OG}qhBDFts@}XeG1kP&P1dXJDP}l9Hhwrf5dtm~8T-%Q7=myVrp9M$HgP!ZI(F0*agwV{dLs9O0`H5USz<-OM2%_1Vl%_)<0k5o*aw){*u1?j3=sR&82yVWf1uuBkX7}g6#o0lPUV*LS<^dv4w!FD&Enr9bIVi)ZBY9gT)aK|ZmXuKju4esB>)#d2d(T`0fo3$x$qcdjzsCMdf02?w};}!g_CI?3cgdYbU29OUW-r3(<+_9ty%I&e!WZKc`YCV!}@L)hhzGiX{W-J42wDq8gDnrD@RA_!DUV+J5<qhJzbu)ckVE7AS6l^-qQLth^QP?UTNiFwj@8^j-pWaTw5?~n+3oHvru~vBe0#Zn#}6dF~Len9b2-X&}dtEL$(l5%pz~cii{#5*U}G2&K6NiDyS8vRPf`}vULW^)$N4)ceBK&X$s72Wu0m4$qo7!1WQpCjgMTc+3-?@t1ir4n+(BRq4$CxX*@yn+;E)S7}%g*`rEl7sf?cZ{E%`A@Ud0q4P}D$^=2U@jenulGP^0h@6gAXY*fqcpWIjV@ur{*pB=q&5R;o%G{ZCsYV(NvQ<xF6<#ZD3A17T|NEvbXYi6IJ%ZlkEx|V*ENNB|WLMDZ<@Z{T?H~l=N%VEE}-keOa955gq6s%BSk;esXE|XP!zV`~L*POuUc7<^mLsb(XMzqf^!bvUaY<rlVsAS~O_FnW_L3E;dSgWH^g5Mnq0~A3$^@Vw<+6BefiPD93-C)|&lhyU8k!88-)Su)#V4EBW72lk-hF+Y=GhyQ}kVTnEyMcH}q4a#!H6@PzO0~C_>0h#WtZ%$cUAY`>*|vcJ;n<TDjBMbc!ZLM+e>!2GtG^6R^}>!n6N-8rrfP0=`DuU<g9xq=7C}_pKdnrP)}=a&v+KiB>huA7ppH2ZYp1%Z1rb`UI#F@N{+00|vXZ!!0CI?vXdr`)A>>pFg%7(I5SqLvVCfQhfQxV)K`qj51bt%z^~b(r6R5w~Hv#{%>kRoYTc9P{^TYX0<!3zf0uU|UDe#VVo-}?Pg$xwHzaE&0k#BW$?eDDrrQHyPblQ9ryzm@kU2o8)L|QFEtc?yw2jX<i)=@GAfxh>lC$(U=vurf%$g(gPZ2tNyhbq1#2#&<Ne#Q}nasaMAlt7aPyL1?_Lmfi;*(5}8e}&-AT|k?=+D3tU=$`e?9dZtvsPQe-8A<tC-_)ApVcNgk4dRcnQ?Mr77>K861?VVA7@Qcpd|Z8#w{^vFeS`*_9F7TF9oDpPCJQ26Si%_1bPsU#@Z)Zo(wjSji{r0yQ~f5{ONhMn1wKMhX%kuZ<rM0wOx6IVG*q<o6pyw-m4<9v()rRb=OL!syb4nrxN0D|t?f<Eka9<qTC?kFvUD`=8b&rSZcrlM52HaIC{lfwp0y2I<tPv1Q@NTwjjYW?gEC}W$Vfk#E&}pJ-_NQSW_LprXOOr>u)05Om$+NOc7hActO(9&7Cl)QT_}Hxgmmau?=R$KbPMn#N$s#O0e#BNr04GzjS0M1`2BHe&^DzrZ|97`2PxGrhK0^As_2W)Vi)<-%<Z>?bU73tBV=tl;<9OZ)0Q%Gv`}T&QvCu(TE4}_>6T|d{%P8CRI&QRdeg{#Yl#S|5MCv_cSg=`ZuJvrTJX{U4DV7R1TcQr(he+u2i9|@yH`1VPFW&kYI6yzUE}jP;h8H>6wd(Nhri)sL!7DvuQ>INv=R!$l2w1RDh^!<;5(?04Z2?KbKP;RH$@Fv_n1DQsCQ#i1*8Ur5v5Bz3T=$Y)VVgXJw?D;&9QJ48{wuzy)P2v<XcGzN&o(ayh0BUlt-IWlTNxeU4T>C)NHZKw=2L??da80%kbJDvUTB$AgEupVN??oa;7IY0j3HHY$o16po}l;Ts;g}lx46SoMI&FAW*lZ_)7*Dg~dg*znmtEdYri?z7i-j2a34Yr`kZ~OV(Zx%k|?7Y79BZh&t=KaNQ~@mX-c2R3o&fkNR-H#b4!HQ=CEP4?WtQC#t(DFTI&5;_s>w1-hzJZ6(ISQD%#@v~K?3%5L-o+l5&d^>ejm=gk;z14xUYXKpBxsuxP!H9zTg2^}rX;!iG{nEuk2H*b!d-gkBp0V9<aUz(#pEPPBQFmIj+?Dn{WNJJjzY_h_q5Ea1fn3;wKc>ryr0W{!feJR7ncA2pWci!g%cJZNCU*nN6MneROEdms;;>#!bDX{Ja*u>a_;_4VUCbYz(#mQS*;Fu|Z{7o779oTw-dA9sWfFl{?!@>K7Q;M^-s$Om&RA4|!?2%p+AI!1g6vP0@$#}E4f7h+PK@a5%O|TPAuDCj98{_~6vW9bF*9&Q5u)|U(j%rh*bo55=dB<LJsdP+uJd$gcgxI&-bM-EU0YhLUNF`*w-Dz}IEph=U|EX$;-kxd`q3DQBkP|V6_B&xfL|rUXPoOr%R*@+mgT^u=EA@MX=nTq83jHNk_@}m5o6^{5k@m;4;|b7}GFRE%Qz~ZYN%kwJF+Egf=;4iQ0Ud##<;uYc9Q;#%%)omOg0@3392*G`qoLb_VEhUCZ0eBf1{pU+TPYI(Feq+Ch4Q6&_d76>ESde7<|r7;t}01$TewiN><7#N%E=$NUqWy2$aA`_g}uk`{??U-bcf|4!9Dr!{n_a286ZE~1a|d{mrz_Oa*-g*q#Z6niT=1dSPP6iR~p?JoGtuD7<U&AcjR~e!l-|9OnVdM7YrElE%7lbphuqil}_abutV25s%ZO6MLutm_;03|&EU5p?*tR%AG1mFJukp*VloRo%*~kUL5;L>!Od`^3FyD>mWKB$=Vw;1VCA%ND@GyYawrdx1z;VOv^pskh#-o37KrtjqoQ>Df6}EihmIQc#;zG1kEyBXGLG>E<A}%1I2#}iCdrp&OfOfdlpz}8!r|RZY;{W)ptfvUSop3yH4tLsf{LQFaG6ofYbE$Zd&$KRXATos!$D8*z?nYvTrg1m&3vWGw+*BAdc9Qzf~dK~iO&wqmjOTNiv!GVUL^Ofn{UnqK2jrjlhigHZtWFoIa(U`lLoqohNF_4d70ssHeeg!3*$)Gtf4uA(+Gqkwl;`3ra>qoP-r1szLu9$Zk6@Qw|s5l{-eK)#I?4L-=+I$>+xeznzlnX59INVeQs!d8sCU(hS%4J4drSm{~6f~tot#ytc^qHxI3ED-ywIWRd!;n%uU8pJD~tGxHz@*Qy&j3_iAdB?lcH6N7~3$m_Eg{<zlj~0omCJN3~qyy`GIkf(9Y7@ZhYhcqMGodih9Fwuyd9-8u$|7&lQA%lp2g5R#>oYVAx#DJ4YB_r@I8W97!Ft##Zz_}m}Y8543V@7U>+*;6h0>qv3^T+{Ym4?^)jii{K?^(AWy{Tiihg1FQ7>|YbQw_gO!Sf?oo(sC}wUOnL4sv!H8f1bh%PXY#ZF!263$AkD6@P^dE)E1MAbRpyCdqBG5#Yk;FW}yHX@#XU*v|DzVaD&>g%d~4X?AdI)^eGV(xMhppoF5$S9#V1L7plLWwJ7xiCB2Kiqb-?|WrXVu6;*ah>kg{7>>^G<E`=Dq78(B(LkYiNianMzMl>|Uz%X&Ag$J}sDx@k=+{{$bRd(gw`S&T@ii9bQ|7#%v?Rc}Q0E{EAesGkIofl`ro86Hd!un(&MSAQOh<l-RlrOw*G}bk=Vw@w43V#PiT#~wLIsqv5ba1df?fDX#=dcSgK4Z(A=alysYEdsULZYm?^e<k!-w*eMr6s)ERY3o^$r79q2?bmcF&vvCjnKO{BlVvUO2Xek{a_~KSDz)5AhcnTQK(9aRj!s<z|Ot|WHBg+enf(Ix1PyFkrz7RZfy=qIS=|J3PhNVd*R<W5~*o_3u<_TsXj72z*sXhbvnaWeoHld1W45l1cS$!P-6sTQ2k8FZ*V^vmwkW17`fZ9l=@hZsCCB4Vd5iWRn@OS){Rm=YXbDCl<inpbEz14oKobHe6pBQwEH}Ab;@1gL2$W~_60xiNd<yEC1eSzgzRv1f>Y#NHb3HAck6M(v4#f4+1-0_cVn(c;yfvJa{dsC(%fGHPO+j_vDSH}sRR}W7%}VMw5Mq*B$=YX9<zZdB?#f)sAnK<^a^mfCDl%Q4wLhcx~eI{0V_JQ%x=@?OrX4QsfbAMUw|^E>y%D(3g&C5%ASNlG4q9GV|<Yv%eG75LlPGDr3wlYvg%7i)nT1)U_X-c>qzE)Y$~<O4(ZL0(JO>JPr>UBk1OFL`BDf}w3D4_r+~<-o(T4$#;B3ZHMZvMJy2sw{X*Qvv>gnc++Y-XLB2}HqJ`W|Z%3U)n$w9S)Q(`IG-e2Rfzmc0%!wR6hw=K$?*G5Zzdt>W%b~TGW6n6>o`?9}-xQtq4-<{<dFn(<xamf5Yh6_+g7hq|hR<_=f0M`w=RvG}b&JBt^;+v)bWUq~G)B7-kEA#uEs|rsrC>}HVDQ2W@yC}~#I$pRQtaaqU1&%3f|K`vOoN+YX*=U9x_6|12TF&8X1tAQE?jh6PkDKMO*%d@dfY?;zz$`Px@=0H1eWYX#<VFM4Pc>AY&=fHL0gq4hl%pUY;F~EGv@y;Q9jziy-EfM`UFWfCrGtiBV6ak(?mz0fVQj8a);;6?wZEy<zDpbWY;UUjx?$>uP*LmxzlJguq%Y;%tV%xDp`gA((D7qnvE0nHfI-B>v>xTYNsi@_9!>7i;uQm4_RF6OzbOs;x=-wP$O4eC$Yv#Ghn3=BU%nB1~Hm0uK2+kyf&#*^RHP^NtEcE5t3<YG3bKMV@eg?WHp}`Y`rkIHuiLtp%<g*M-i*UsTVD?iH3uVx8lfgM@7v0O5H^fgG+gwMf=kO%$9dGw+$Z6QDesR3FS*wtM}z7S%KBwj+Zy7OR6BheJ+mpGut)V_037?*TBz!$ZJzkIb*8X$asN^lJoZKM!{T^U>!wVAaNZ)jJ5`c431-%9~b$|7MCT8)+7;a_8d$<ou5My{T-)UegK`1$Ak&WUDVL;rA+Cu6}sxfFgO|*M!P}*9R9Z^r&dM1^w$hcBj^?XFln<GG}?&Glpku)nKNrNI<SybE84R83Yfu-Bh_IKjh)lf&KQG(AmgW$63&SGI^iW*@#{30Dq~&3Xic&5Fe$^;6Y_TnAOTwqTbxH7n<jFO(5Y_b6rTfb7xr*{j^Q>k?VSg?(^H5AsUcR=!|9C|e}9f3FJ|GaJDhp1u~{*EN=<$X<>~zJD5w$bT<+7zCAGQ9%n2roJU74MbDbn=I=e%fHp`FyZ&VM@y=A^xvWQJZVu&kEkZVSXx(q^dMEM+%HO^?*3X1?QyTm&bYnfz=J(bZi;9Ft;x_q369X#H%uFIArmuKI;pS=uUcbuGnr2abrm+e;|+rGf!D*+hOy~D;kAgleCvKPZ19q0B@Li$J`HW5<|9=6+}??2BDbrpX2UfFv@#=Roms-9b5Xr6%e6k|SCF#5%BuI}Lhm%Ft^7v#$0;4l1FZro)gV1%-q8m7K}YE0L3I1gkx&~vm@TM0J(%I)AZ;Avv`bkKBHgPi2DT`ME-;H+8IFY@G6S3dez2;W2|fg)a@NKjRdsw%EHz%2-Z%--aDu|hQ>$Loyp4L6bhW%g2>Ehrx_J4saU7&6`nAWKt3*@9y0drKjh3D+)Qt<fe`fwrGliI}+);n7ahrobm~Rf(iFxx~q9iPjewsrkffaX}P`{f@|ZN*@a&)9|pnIAvIx@@9&dx=1rYh&%u&TK-cIT}oJdZ^4XTQ{}l3(ZkctB{MB*Y;@{09@psM<61+^;!5)X-$t{lCs_RkEi*U8LO}&VT}lcXS``+7deZ@;eY&i{N4zmpx4ZsDH(H6FqqerfSK8>u^mDI71soy*rDwEQ*cN!{9HX9G`g{kF#(@ovv?R>lyQIKpC@Q~vBtwNtY-#D!L<J5P?lvC`w!?g@-XE9-r`;s>T6`{DY&P<^*OL-DD_sy->#Pc%@-mA)HbG2Q#0)$ymVVrc(_c-FJz(7u|6$OK?T-doO54{kPq2EpOYwq-C}a`}$1FC0RtBiha_b9U34b1x@d-Zf!(hN2($wkS%+MAxii1pz0L7pwZtJ)Fw4Muh<Xi4oJ{^p~fErCOJdhkmAKD;y9_=rd(ww`UMQr?na>rLOP@J~Z;@0byhTL&VFN+*1mg2m~@287g9N*ot{;FGS2@@;ApsVz7pV4tv4Yd-Kceo(dEBc>2sQ#>+zP*8>5zs8?&v*#aXsIvcBJl<Fj6DTIIA{0_JOXHJr)=!~;%@3K0}M#R00})RX?B+(k0@_^wr+(ZS(C0|?%TaH{elJboM78zKn4L)p6$tjDA}}ABE`nYXc)*vq?*df@W<n#6UgdP#RXj{i3UOa@XXm;(24Zt=^WjuqofCW4A7ZoIsy#o7=C2mPs&!p+7pu#xt-LflJQda#~1K3*LK&w>du;uT0h+T&t3~Zr<T4!WOy$5V$Vt1Y}w@#ob-ActLF^NSPgIv3JAcso(hd1en4wa83h(zJBAx?;ZI=orofz6wepwriRhTZwYsU;<DoI2T_`^#Z!oi$#G=9ExYz-9VSz$s+Z9x;?X)*{WO1rMEQ-u?CxuBuD^UaC@CKu9XZ^3eNa_o4bJ@jjf4pl0A)$z~w}~PSG^txQiY@+ae(`9tW#yOsN2SZ{6H>TJ)Wk9E_XU6X9D9-7HGsDgaP-7ltwC#~SQwGzby+h;w0!_{dh%{xCdk<Bm$4;UF8$%?hP|cq2575ns(8T>jMdrL4I+M4Z#fKq*8sN|c*y)v!5rj+aA6q&g$ac;@d2bog{(pJi;atZ`%aI138aQ{p2<!s(NZlkgAQrm;my$A1=Rs^by`c?^Hh+bpzd{*XS!lSfOVB7^gsd*R@?DihD)=8u?tk=!sn9r)k2;GS#2_zxA#MKQ@>wy&k!S7qd*brz3|d}`6sFNP5F7ia3f)67kUGXJQHJb6l+bmmTyli1{v=iuQ-o&qbCKi^sHn}4H@Mg2H->dyB5{+!d!em83fV~8l_?V$+8PTsfRZ$7R|vf)`onF+AMN!gWjOr`;mO^MS-osLtJ5F!7<ViK!g*G1O<8sgiLM`2h$6vJ?xs=QvjRW&uph&7<PA@%ReE^NntMAx%QxkkVOb~snBqL>iFc+L3aQ$ZzUO@O!pzdHldp62bWWC&PKvtDkXplE?uuve7!PXmSSMbPtM%w-WMgthAo4E#D;guX4oL<OFt8YiX_LtGjm)_00mmY3Po(*?~<IEkwif3LV?wpxE~QwAOk}-6fleu3GD`Z{^Bl2HMp0*()Yj!5WEr9*q}l_atw4@RZv4T+Ul=qXbuEgm8bMH_>{1LgGLHq`2t<zBn9y$MN~+HTOZhs+VGWSJccfT+!~ltgPCWnlp>5)3p2nbBUs6;ko;<eQ1}*2gc=H+8FxwDZLr>xdKNvUqLV^QyC05cW>6;h=cTY<Q~|9|wd1<#6x^75vQE}<`|mn#zmhajCa!hx`*8^1+&)myb<IPe`3`+46o1Nt^!8|1MER@5!*2H|y%~mJD{3#}^Go0$zKEx9vIfk~)lyjbeiMGdHBY9y8PAIJ^i{>Do6srX6FI2uArO7uEp@P)RA8pPGGWT3q!7&}E{{l|tjYEnCGR=eHr}d4*CT27S8{Qj<(!=j;D70YKfE6;8D2+r2;mRcRpA9V!z;;q8{*n(JE+Bj1_&IKI4p8ri4pYD!Abu*hTET8|Ec2gw)G^0{wt2WHMVuJMkKgcrf6Q-YZ*qhz-TVlB;l#UXAe-1E`VN%<vuzo*CiKno=`9pwkt|=nhG9RzSH!fK@uZKsU9UIcCisZBK|`4xwk|P1N_eQyzIMrdK}nwa#B;A=cPc3M%mDyWU<tSm%vSguo@%dk}imp_II(wendd|=wW&o*#LsUk}a%EQ^-`2Mv=?Av8^cHh5>pG9rf}ZUJ9R3?WYQM@}qU1WRW^+YPw~$+sT%I5^SB+a&0BFLeKYd?daD~tnO?5h|Mr2QMHv*L+91tG~v5UO;-kRI!G6CLwPK$&MGsg;N$_n4~NT<yONx<ecYIsgXI_V90>@fUIbGD#IgV2xrTc{>^Fr}^%2EHas6X8dj?9=^2UI#i0HkfeESm$nzPL0!harNm4Kw!2{J-lX~|(eR1mYcT7HX#a&RLFqT^yP1?uIreyLK;X<fDm4rV2lqSG`dVyO}FW)fg*a2dJzzKeFACCo8oP+rYyLs*&-a1GPJ0iC$3e*MOTX>|&f$!92cC=?`@g__YU?GwSmRV^z{eL=v-awr;RF&vGwJ6wmSq6z;Xq8)AV0PK*h$H=(SpG*Cth|K@tV**@T4Y2AaxJ9VVnWQcnTwCULwTDa=p!Tm6ZIl&Us#i}HCL_-M3)*;JH_lf#4#X8wL1@SAYlf6ZSEX9*h~W&9=(fk(ZQ83h0S7pLwm0*!1;JqsWtx|A!}i>gjChY_vu?zboK)E>P)Wr)h10m?6?FVUFSNpgOLqQwsAB!Hi1npsqjVTh{#2#iyyclF0tR92#09M0Sm*h3lWofCKJXc>qPWc_YlEN3nr2TnX=me^SUU2ll#Z`5X9t!pb<f6+`kEg|#0SztL#fVDpN7!@MX1;}o%c^PkM6+$%%MgJz+|0d%-b_R+p1MEX^{tb{5l}Qcs_(lQtm-?J-t%r*|Bd{>zru=2xM%LZ?avz_wE-yIFs?9`Tn~43xFM#1WanBb=n;>vc+c82xcDne_@XE0-1FsS5lsK(^`M6yGl4EhB|!a?JT&OfEi6TrmBs-qNb=am0epH&4lTmE|>lvueq%045sDDHh?H1w|`EDr;?$iK-7uMixGlxWs&^xlsRZHSb%<c`T{M!zNI|_NwZ3VZ{&|m1o1sKACxFKxGqLIlLDGX!3;BF?|UP9LYm0qbmeR!EwTC^%g_G_=wY|w8oy4;k8vWQoVpMiz*Vh1&;p2`vAyg`YTQ+SnsGR@t-&MkC_4g{L4A><aIlF8-2IiS@`SMw1onJ{3$lT2R~CqBl{!-E-*!y*lp)#(*Lh(z`hIik#!q@{iSz~_4={7wyVo(Vc`WB<M?5;l{O(YNBOyxTLiuukV>Azy;MPuLDa=4)gd=hqWKJ+5$hxNT!OKCj$r;<=D(U-x-FZ0m=3T7(8;Q;US(HB(j@y*q-%6=Vu|H5Ikt{|wpFvlO+iSE}lN%LZ*S0pQCfm0?Wz2h$Q<vxV={7NE3M?@vUrY+P3JA^=`p`;d_530$xyJFQrQ*ByVMp$Uxt(bCYd<jaY_U-Pg~%z<nvIR1iGvGR;C>DZ0xA^XsHnuzzw~Kz_*{mP{9xa++zE#>gJ8(JNip5*xQ|IgNj!?0c*3e-0o}aC{vu$|e&IZ+y&_#YA3R5*#CWr(62CgH&DiA`J-!&ck^%y*u=LAZ(X;{rc9qeADJ!&Vu*(Ubv|aV43&YYw!4Y-U^|n}WqXNaIWNXy97;(Ub5_=%ds^K<}4^(|Js*bB4&_qBGXActC!-kVt`kfQ;RL<0?=7KRn!RySGD%Ss0tp>r??x%{FGZ~c;@`Jd;G{j_^X=(?U0L_jdebSI!&T<v(ozR_MWE+w+tZ+AK!;C&{kzi{AF`gm{y^W*WK_{4Y%vacjT=s7h7d~N>86>peN{2H~^4XJpL?6w=BI3f_Apw4$s1+al&DJn@R{mLe+ZBc}z2vxvRQw%hu%Iak`f@WV9u~qJ$f1!aT^_}HW9nn?;bb7oa;Dn|hN!wv^eAZ{cs$=Tn1UGDfF;(l;xq^^AILKu3rthhJYS2@U6+84==QPBYcqK?-hr~BT^B8K&EamlEj|ojR6&bI=S6JCa5%?3&`*?b?`~(XOIN~f^bHi?*@fv}pAEb4$s{7ue@5OSl(?78peeN(2AQya5=17N>qvXZ-E_3FWT(*ciQ0T4wOcUp4^7J9TP2ha%KE;c?)9Sij*p~@4fj}maEhL=)_%=~iV2QzQDC%Y&|<et9GS5XO%<C930FyFsfl)B*$gvjndxI7!QjIwfQm@F!-+xYOkmk#gI#Mj7+TR0PAMs>W6=DLr|;pJV#VIJDkh*<I2&nJ;*8)0CE!5kE7(pGLxU5`T{^w0=WIdrkX2sW{-h*;&0zb{U|ud%a(4gG1K_5h0h=6lmxIh0pPdG&D*(M!8U(7M_|~$)d@qiTf73Kl#;-Y(IXP@EMCS9PP~unP0TvK$&!7m<M;a8-b$5^73>0u<R<1<7TVd->-5f;7mWi(M#y7%JVB8O!y~_}xT;U+yajWS0p1m%p8pTo+tZB)@t^7hLr{GI(Z4YwG6zj4YtfRjQ6wJMLHqC3LbHhta_En^Z!0Ze&BPKk;i5t0K9nhi#UZnNXvq$fzfU5H?sJAIp3^CLh^al#WQ+lYlZ7g-~e7#WW3MreEv$0nm{yCA)3+IZ~0XXXEFTe;qub&~x*XC4Mr$8+2muzkwJ8nd$Wq37M@(yZKz6_%CVq3GZ@E-lI0rkG4Zn)qOR_&adiLwz1HtkpR`!eRFMb!o=hz?S)jFU|#r`o)vfX!%ouUZh?Q2Ts<E{wq1OiQJJ2A~a=J@+UPRLJzoWw5{Xn6kw{MSt2B_!h3mVq_U&y4g2RqPTO#tA^bpre0kjz@)%r5`N?Uto9J?KjMXAFq=V3A}k!-zTFeYBT)K!t@z>?g!kaz9KxR+o5BWeA>qq!KI=dvN-w+79>soUIH_xLNn4Z;h-6#kP{gpd0`AjjT<fVIRXKbqCPG=wL(vWO(o&ap#AZvMwDm(bD@WvVso4T}iMgqD5OUGa7K~jQy`a}@0|1_7(SS+#x2gz(=2>V{2095+chM)*g|+vjLj-hvpzwg8NgLvm#1do-9FE;OvuI5>c2^RW%!Iil7KA56tFYKT@b9AJ1;{PV@#6P~(HzF@9(LHF2uWD6fbC7NB2+30K{}qD$^zVYh9q8_*J2IIeJ_q4zG0XH@EkckHv-!Xx+D>;S0qD2--^oH0<9;e@RrXA0s^jiwn3lY*{m&Jq`J^QfY!lMO`6kv-e#z$*Hb|QK7NR~HLGu&bRbi-AW+xv+K57RUHmv5lj?U=^C&_fa}~mWIsTo@{2~7Uj1W`rw0bxlxiK~AOX9z!=Dp<CJAi|?J3gz6!b0HQz^Wh<yai83+Tr2ztR>wmuxtx~6QVa}{YWJN##XLiSk{&8v$3+JFapR|Lb6Ze0BzNd#CXIXo#Aq%+<LL20xujga7s=(q7f9{PW0-gtr~(9Bw6SbqgczCz)zgZl}qHl#=qLAer~2AUwgV4sR)u~t`!kS5AB*ke->B2B{+jOMP9OYZa<#?x$c3_`fX2Us#HXkb_=j@heSXv*hKA{PJpo!@^RQj${JVy3U$5=okW@7Rm{m3F*?y{OQ>1YvG3C-5}r`Tmjx{KnS8`P&EeKdA@0T=<*caEQj*!VjVgRA;4X%mw(X$Gi6|1_mdjBL)$4L3acd>X1y>GXp0Y5KX=TgX)j}e;?`xA!kX_IXDFECam8byBHeusNS;wv)(d^RA)YGnqKpHh>MFBe%opPYt<L@@C2}WTP1})y-AiLsE6BYxPh^4qMl;BHvf$cgKy;)N*^C`V5oB8DZNNm)b%J@4MgCcnb?cxhpMg(unjz({OD4{H5Jreh?XX$T6+n|i<t%^1}wTW1}rX``SxhvezsYYxC8rk|twx_?elNg8YD53S)jkL-xgah_>ESd%*SNvqYQ0U=>S4Sc=wVd?6o_i{oRO|e~z~p8?JdTzVjNPgTaJaseP@Abbgg0Oy3)-zKPt2_9SBO^}9G@dvr)oum;davAJpDPD4uQDQjZ6Ol(~N)I;Xe@^J>sUrn6pX*1j}2HptQ@j1fE2(rJ2B6sD5yp)?4a|U$}+u5C`B`*~2H1JmBOI$R@yM1TqO4x4R75aMc|6P$?<WP`BabK-p+W?AyaIyI7_Di&b^f{9;pi5=5y%i}VDI96Aiglm>pdCZSG}CA@Or$SZPb(>NMPkuNeyS`NS<NUF-Q*>HoYBVp2JH?eeUg*0v~xTx`BkN~(WK&XC!ex)77%@s`-9i#OJG14Yp_8f&z4>`Q;MZ^rU>7oAyy&n5H+48ZO<JQvxeprSGS2DZtmowFE5Ea^i9D6A;*yN^{`w^>|G^8hgOBg-Ts=XvVMA~p?JCT`?K{-Ze)CKQ9j#HgGZ@KO1wOc7qW(Q`>p1HDBP`JTtJ7=vni&?d=wBbw>gf?GnTHuc*v!uXZsaWChY-%S1r>m$Ge|2a-7ZN^_Hlw&}g)Od*ySiqLQrz|Hbs=<fLhM%>>yaC5CBeoOCCTGGn{kz9pky{VdqUW7&*{JLf`&=fDD&`4McD`AGWH1tX@E>4%)8p*%~uN<{lPV!707TpKLYodb!CiR#ea2weWFFSQD0l$^FDWZb-5{L0d&VRgE90#lWw{d%(YQ125GfZp8cu?jJLy=@W<c5OlV$$prVXzLpgY|rdjdZFS&tNzR^CJ=VO_ugWj3B1IeoUgx7Tcu?ro5N#6_E88xCb*jy{QGe@~UKO=6r?$N-efs`Q9vzK}aILW@pNNcI>F8Fg+Y?-14G{!m9PF$4;5Z%09V2V}{AEsL)AZo9?lRsH7g}s>;TP_M$n_f!&3|K*&*eS)U9&o1;)>yyt0`2grO0iuaDG_cKLj%diMXxOE|ETz*pyLgI;Ps=$`ZqNcsz~lx;oZzQ?19QuI?psFdZ?D~rl458C7IUl)AEFYAsR{4CgIX<w0I3Ih!phr<NB2k=WWxKY4<>-7MSlaLec9gzG91lBnavUGWkmUGJ;}mJ0ZrirKdn7x`c3-)%{8UsaIAst>U@tJF^_g2mYScDE+{+A=ZK%cUWhYzrEMF9vPMXBugHfz6wEB@l<WH%vEe~4pjGpVF9kQq0_dm6SqYb5k)URYn3kS2cgg_k!VjeD>k4nC(Rb`mhLCwyzGUe8)L!Bvfo9?X+F2O?T4Cuyr1mQ#YP4U@XF}n#sc0{dCdIZKDowuhkri74c=j8G>sT&K?voGv_XL*!6vHT*!%qvvXKl@WXx8`ZnksL5qr6@f)Ai^XB2577*QQqsXVa$Ak6F6?}#%Ayl!C$_-%S|5M0xf+K5$Yi2!*k6Am#3C^KmAzy}z#UD7sePN(Sz=;3h2>g?1F0+N41&>|!)Xhd!$=D&r_!tozPczgJ>YUDA<RlzeIMVdIlc;-xgQtruTNJMLRAp0Z!X3cW|_mXSikm>WVdZ6Jo@p#!u2XZhbGxCXIGbUh@M6zEOV40KV7X`dY4nds`Kd~vplPyieQjRi^Uup?4w0XLNYJBE1K>i<JE00Zuo+gi~SUDas%bjQ6I$#Ik_(SH_AnO_Q!l5ZMs{-BW3Ui{;o6-elb>J~)f&?<F>`O@5ESS2VwV#w&2v5Bmx~N`<C2vR&M;7F+ZD)vbVFsG%WAdRIWR#C&EnAF8I7s98rRZrW_8n5HbLsuSR2{Kqc~6Tiu_vfHs;ej?bSnY)_W%J5OYi%<2j))I4a@$bw2i;ullY{|WN4I>(4(ug@%x3J_yfi%zNyZ{sV2>-&MM$Y%4?-WX75D>tC8n7s8^sPQqp)cL+oi(#OwCQ-w{_Xg-gge3oQH!h<yfx;xOqXEms7Zo}j4dKPtbX2sfim<9MY8YNb8RKUISvCC<WC1nsz^8qd!(vsm=Jl9z^HH7EEIM8OC8VHzMo(b$v<cAVzqZ!p4y?{mzB@V3CWup0N8%apXzV<g}LQ9Y7Cwm*ix;??M9o}tilpLAXwC!(GEQ^MD{3`1iXZuOfLHEU06IIxGK<6`Q_5NLop*rfi4(Bz|qd-?>0;8_8CQ*KV#h~O!)n}uXqPv;noAogvr^tyd+{_g{4GWT$80AEzEC%UUdCXTT!?9);uAmjfdz;FY+`2r5kWGEW~OV6jzjeYM3hjkLJ25MN+zGHHH<lt4bXE6Hc;2Xzb%RhIV=uqi(NEYB285x`<<CtV!WL3lu>Om&GkinUQ$cr+?Jf$euA|kfB5zMk1mgQyUTvxk_5)W#O5bkUZz%zy}IYB5Y_yRL&jSoi}x4r8<Uf1EYKw8`Hv4$+P4Y7Ae*5IQ)foD0KHdwTB6FvPX`<8`qWnIGPUqtRSMWUuMQ6Kzf^5dJqzt_%34xgJM)^}UMB0Z$^Im+-$Ccbs-`t1^oC;x`pL#v^P(p20T>Y#|xO0^o^!4scTRSvu`PPuDW3_YFlSkXC6hM`=v;cFf&n826xk<!wY?9-*`QL)Lr{O_Yi4r$6kg9u^ui^j-<d8oiYj*zO8W}#CO>9Z{-#l(@?EimrMfzD&=?S6?$&Z|xsl83o>s$E+!`u6)HoPmzr!nyh8>J@VX0Z@@Qzf}qGEl9>`{8?uPYY}-1AWQ*x&ZJ(FbqTe*HQ4xHtL!eqh`4|YQV(X9l!+#dC;Vv;5WIVt+LIE9s++};(M8$H`dfKn4VtfJ$%;&&%>VshN3>Ea+NiM%nW`@VC1Zt#M#oK~2E=&Rv>bIrB2jn%zKBOp#OChnI*+e2<c=KBYHodF>afJ90+CpYHi`u41tC~m3`?q>w@H4lb_p+<c)EHiMP;Hq$%LeDk*l|@%RGvS->yg*?75wWpl$|!RNg&|ig}Hd?gDCv;6;W=cW&{*-Cz`kzXTv0Eo_+RJsa}YA_T+MpeAwG!k>znW&^NN|4~hwLvS~!rlcf+GZ9;KbMyg>q`+^zf}K&|Q=&xX;>O4my6YMC;AOuflsEvB+jP*H*<dY*Ms=`(#wRKbrR_T8*2^Q+48BQdb9G_#+L})+%g__uR{Jv|nZ>_lPl5ju=TkN#1?&61DBfav0AAOE@mx;wZrqlxq&LvEdFX<z{4G*Wx{G~%6apq;F*?l!3Q$<4pIQPMu506BSsRSTNaE290wEFaC0~zrAs6Y@XbTD+r#KxF7x>0yBWRChY=!cjIG9V3DmDVG;4hzRzzj$p1I<j~``w9gX&^W)U)0UL#=6+T5VagvX4LFMvC8Z;%0Vh8N@!)cWXYT}aIU7w1xh+5kcfuRJimgW@y`K<pTLMf;FK||9zG!bBP9`vvdL`;*D~9n6R4x*cMXr3ktU<~`R)jOS<mM+wBs9BB8&s8;?9lCN%(jw(4m=x3E+|zt8Ouy<(}wy05c%tP2MHL3&H2Tu95=dt^RqVp&6V`fDl$j#;LE3Rq&sq>0?!1Xl<-d<o{~^Wc71s%FEeV|C;hNYQv$#_d;Fw>CuIX9G`mAL)D}t+km@J28h@TPGP-TP`U3q-q?qm9!DrKvi1nF7^q*NHxt3zrvRQ6ULWfxS+>7%dE+Rw+scc)hlj8X9uQdpx3Kg>Y(nGJrUM8t53&x3<ZwQnBjnT3NJ{I$4eYT?0VR)!CdiyPd{&^x0=!sNfCWfQ<W>sHnGlwQ9;0s5=x;A|n9L9>?6$mfB+cfsmY#NjFegEdQ$|S#jo;LxWWcI<;K<OB^vKecz&3(6c#8qbWVLJ25oWXu@vJuGCVja^Nx~bnlp*hs$!rm6UwH%ph!DuXnvA;HdC`^?sm=M0XvyKj@=_Js-3sbZVgYFLMy1o&v5s7bU$(v$Dft)$2SAuTJC>7av~%3LJtvui*BAd;)}5upQ4)+OK89+0b_5Ib?HF1hf~o@#>DJWHW$cho%i)H_DDI6REvX>DVwaUq`7$#ekqiK)!lk8cP@mDxE-rEo0vM!bEZNx0SlB(~1GD1g3^E^e@{2pn?i`?JHSXm6ZGR`Ze7`a^X4PF8CtaR%_F2&!ZpI(lq^#IA)h|Hc7`DnL0YYQx2lCJ%`Iw<NOcpSW!%gAF9*TT{T=PLjOX}LpZ0Zq1mE~Qq56P?xjNy63R=3_QghgTijiwR>CGm(}fb7KkUK(>WBXjR>=ov_sZ@5B^cMVUfpIF`($F78wpqC>!X^!G}a@g%BBdv)gRMA1rW!uy_I|1<W1jv<=Er3^%Xz4kG6EDzJViGejNWSzM(>nTs2S4k%>e0Or;b)t64)$CjnmjIx=~;*)s=PQl<DJ=&*-N%0YB8y*Kw{kv*r-p~Jyx#}%MGP60=Y;8NRl(qK5-=C89ETY!9N6O(TevJMPnFv6LXiWs?cTYHAglTW%z-}DcgdTLZdhLC$ZasQue@1Sjt&isH~S2Ssukq`xi|w1R}H?h8kE9&v(GrK?XXGQv_PU1X?h2vplD{hb=_%&lp0rn#oquiz3*dKC3zk>2CpYB2Wl{=uq~)VT-h0WB()@vliim(i|CnElS(Xp1D6#edb3#l+y{;W6Flo0_f!kJyCCnT<J+{4~dLOe+az{<?*QY|GK|1a0yL6s!$6EzPiKevU%VNR3Ir3=AWnV3PqOxvdKTvWDt>4oe5yj0cB!<(?pph8c7Az3+BBNydE2Zs60uH2`CW^!u4jDl<Sxs_RRDQv?j6r9<j$YbRE$|=(Hh(@pv(1_)IVcvLrr&9)#O(snkqON@=2qlv=Qcj>f?nH-T<rz7*1%iuP+wGgKKxL_JUk=HOB1`=?R#bfIjC9}Yr0K!r@LL~!^t0kFg<zmEX8H}Z6izEO@jWMQJTlDSqeixJ0!gruQJ5=lG+2Dww6c>2Z!7b=GBI5dpj2Bz<wdH(Y4CGe>6g7ZwKbPMk|!!)x???dRb@^3uJ89b7sc+B-cUQUuwnN46lv4>gd`7*@-yMU5MqKtav^e|h*?;4#QA_?n2^ihz0{4^ulRyQ`MmOkE@)-On#j`5^B`zvV5k|k8=DD|&LIBU)$H`oMaUs`kYi^f@4ph*#Yv$k<R1NH!6R}V{CQQ_Czg4=B@62d8^hAgBsuOG?PRm*F!(Df|m!^)O+<cUeL<VAX}vhVW>pm=NSV7`!C?;-rEKNG-gs^a>$4JI%|25qPB2Ed&84++u0DI+aA7vo2XXoQL|+J(;Z?n886Xp<SAqm6-}6-Na_5G*1L?T)4>0qObB6bMk1>41nAd`=fnYm0@588w}oRbUC;9%QAbBLTjU>%+oI@&P7acVgiLoF#!MDLRs4DwL2YW-wLGqPhw-##E3Q;M6z~BZ4z&NZ5D%zIJ>YKl6vPG2a{f2InKDIi+;%2P1J9!LOfxCuHOTZzW_stb|NuKR$!JNX3}B+0%X2$g+@FGIdV&6l!xC+CD4j0Gh_5JiM8Mq3BD8QzWt~^T3%5-+wTx5JO1&73A(0YwL?0VmUmS3=F_b>w+?ea^JbfzUAr2+y6`by_1GyQ=L#En{MF9v>2Ruk0^p(*XM(=lSjl<96KX^hXL^_TlhdW4BKT49lY<1CBMzDK{&z9U`ld3IpC<oETG4i%qZ976?8!mCcV%(YD@^}cb;P9>JSMdFh57(yEWa&*(f-#CL<N=3{x8$m;$rrj#EdlQul<6H^q5`a@|<r<M2i`<k1u@Hr_gg+O#Lc{~3OCFDi20a9f}10`e|s+_H$t;$b+#t2r5eL%0dXONJ>oQ-vFzUn8b3wkPofqBx#t#G3BF&Fc%zClsFCs#~}h->_&_$>m*?MCz0uo_?zV)`cGHq$0NE8)2F2@PY4ZlfJ{Nqfsh%^Lz)UnE$&5hMhHeA5ZWHqO%VE$}6-UINyAaVsI$50#o?2C(@a_g6grU3qI-hCbitI23<BG9|yr0Tugn2JYsA1==oSHgax2bXYt3oKnAq|8=`EJtq_uXESZu1aG*H3XKu&0<Iimby#y)jIzI3LOJwm-u$!laCSaJT>$>{|eG%*XOtE}7&W~ts(Le}J&eT0-pa8z!tfq-B?+_BfN7KfaL?oAVEQp<%i1jZ!5kL_JFykq#c<4=0^EaL=;M*@Pz+b}JRTCyGVwE*S=&5r;-y&}x9B5YE_GrTy%pCFr9r>O!<=YKmwHMUeNwqzSqW2UFq2s+7FuI`*|Bf^ukFZaul0ep(!&6Si^7fyRhn5@YqTH<;s)g4!`a6~h<FT?+g{rI4$kb0r+6X{Mh44Y5tUp#5N`vRqaNMZ0E8|VTj@VLowj%Yx84*=|alL%QJhk<-nh^|4#94OokiOP99KHtk2Cz_6;hqRAJD$~ZAEP`U(8MXU96hl*qey@7<)U#1GZCcM2R`N<m^$MO69CD#f{tbnJgXPuQTGj6xwShFfK#h4cxMUJqRPkbt3aTDldTwzqUotA)_68ip@ssuo3>c&UYp2*38U!jte`VtKgy}3^X#2Aj)lJX;$BQw<FMV$2pV(piF84^5BJKRfF21wB=dywo*>@iiTdH<6hH(a({#SF3U|aQsv6=5PKL|zL-L=$@hNFAr3lEdbqV|!MsU$dDtMNiFzHzJBqj#~97<EfI6j!0$CO%ym){kNwo5(-idMGY;9urjP#j#$;u1?x2`ACqM|&7pP3aHyI`p%lIgpZK{}*~#ZAG-oiEvk>Y>e3EKk<MKAjaGCGykJ!blyH^YHX_ib>OqFdXJXIy=)E)-pG{G75<Vd4UkO4WB?OuR%tp5XQQ=wx3K3hz`vpM8mF`|>VXLzyghbi4~sO2zb($7kjLYWOsSSzV9&tHygACE|DQU8c2bXeWiN<Sl(g46WMYxQam}c^%3`A<(M0WKP-Rh5qKItwa7adz_aC2c*bRD?gJ2etqE`v>9Y@oLnp55WmgN3zK`>_e=t&XGfKi3%;*ttO)BEncz+@FgKfR@q4tRt%m_4oEEN+KKT2#p+K)ybC4F<9BRAZdLFXZBf#CU<xBk|^<Ak`Y0_Je!-taBqZd|UTL;RxhJVKTSooTK3-Aq>)Kk*RVBVB%UUm$7gI3A)j?b=X#L9rSM<b#7!m_{S%q^D5QFD@u`&QN})O&%n>&@FFJ+N&Tfx@(;K7gU?(<2xX@vqP*h~Vx%_6s$ha&!DO2>*TIZ`s;j`s(r0zzrM(tOjk9S?$2RwZ5Q&aM_CD(`i_oUKn7zC{weM%tc(bXp?{A=$t{LCU)tW%=gv4zJ7KWrXC;W0@v5wCbT2j+Ltj#3~QVB-3lBL>H?_{Z>^j-5Qz9rz$(XS-RihHrb-kw{jO1-tw<ZPn}oW#;jD#JVnsP<`nIEXArZWY6t(NwA2*6nSi9Z8+9w`qBhJ*sP0kh9J<(xZPVN&U{I7pNx+a8|ksXu#CT8AKb`qv#X^i)8tOJykzE`{U-Z|1%{&X$l5CGCn^lY*WyKm|0th<LK*3%47xHV7lb~^2gynW`W;w&J||2;2g}xg{if6F4v6;0C?!-QA@<D3+!f7G~(~B^@B>SfI+GV67#?9ZyP;o&|p%zII(4Y;n}lvhS?9^w*n{^C2EYwW?8<_800}JWdfqx>@y~0*W?na=U>q_=SfO@Q#R3ArE^ybM@L|1RD<Gzq{fDl2dUz0sH11k!JEjU_(pPssUX04%_LK$0y->PfM=}u_*hU5d4JXpCaaYUKYtmKLBp^0c&oGUd~ydV+uJdy_^bx>o)7CfAbM2`DeRl*Fn*quNm|!5pv*{!g2MD6M04rHp=f0#RnTmbpCt6=DGvPr01MG8h{E7TPy9Bq=&69;jF9MQ82|;jjJPh8Frh|!^LTD;YA?p{%i|wtz3VE+J=F<otOI*vo`hEvsoK2xVy<x?B|uu}801;%jOFY)L$D{Gaca^(uq3Xh%0^<01278_KydupCG4vz*lUj-jSSD01#NR}6~u#UM{SV3*x}7UQ?z*92Dasa+yReN_G6Qqu*hSw=X6X-!fzzjm>5RrtE-=$sn#!NU8;~@Y%9quwNqfOE&2)-tONqO*1RP};B2U-1AuuLcndNV1_6VTp9T<ffW+N1Zlw<E#OvSJ4QBkou3s54g2g|_CW3Re;AN62rIaG0+_{Ono8)4QG3LgY5Lf~$0%!sf?-<2cS_Q<7$Mt^IFCYo<JH>7;_rmlkHO*IL-1(j-wH&UzNK8h#aa;Nw&N%deW73TvI-`#AoWx$-`yZridT3fjk-vA%@1Oi)<}yeAjl2f+YNqF}f4;oFR=)MV$h`ZDTejY1FUg+Q@_Y#C$k+Uw9XnHpPFrU(m&|+Fo0|w-UXxK&f^}h1CiMl0FHjdGF8?n>9aDAAy6pR9;Gr|Vd~&m<jk^?$DdRczPn}<$#T{#$5J;xfnnYBjfd~^(OiYL@6ZiMnvcr{uetFDtXEsyz%hL>l`<yWqLW&J8Ws4(&1KVua<gOgGH=Q!4g(i0U=&s3|+?JVJsnkR0+={xEPKzVR(@5LbG8fe)is!#2_d3<nPLo6-3FAC$U>s_MaVGV){v6});>FN(x8<WYb1UO--l<A}exPVh%zQ^GbV3+KGHc&Y`2&r{QleaK(54+ZW(w${zfDoOhok=l4@PG*0cC+m&~lViO%9|AJKzU9oy<T=35SIbhm2)arQw3=0>z5GQB9&y*0e})glRxvpk!!xG6`Z$P-S3P9uXx&#7*dh5#gsrNF2@v1rDU`V<}@cK1T?VqNo6m9}L6+hdBtjpbEi;nx{ervl)jo>F7MFO&gFxCxil0DriX)gHTFD)e@y4L#66avT!ZRM47-UU@&ZrlA-Y^T;nrtx&aO)i+92{timc_l}N@04+a&+qN1@-%wCnDz`&63fGac;6%`UJHq}ORF#(}zR}C&DBG@z&8+%0|Bm-OO12BL=RUv@_20;iE5ReE&EGY<*4=Xy8e5jGnk`R&dsYs#^j#N-<yAUoTNZQ+ok%^l$SZEbKLx+o;lC$cApHDVV8#HJ{89YmwC56&pA4@5U2h-5-L>}hALp6o1lB}?{r-2}c!@(c|2T%kBLo$s>!^8isT+5j{2GW*iEo2%@Lqo!_7C+RriDZ046wMI?A4t?(ZQG1k9h`~-^#+QS!k(P^Qxevg>n^>U>;7)tZ`!RcUvtLyT;qD}Hx*)iyIE!WM1*8@?r-jLMa>S0-EPZf64$Y_z=YMi*=F0+{6G&1_w(Oo`HN+xzqeH(PSSpkX{Kr_Qf-m&i}uU7M%SqrUkbA`j<E#h^2-`+x@8WHzZ>WC1?1gzbW6tfFRr+p>w0E;oYB|JePbHND_sdVyhRQe=~o;cu7>hDcc8k*t)A|5?K9@+n=Pk0Et$0ZeW{mixAY_{6Li;ny(A;4pj(IQxhK`VZ9kc^l}Yx--)rA8)|`=hZr^>WD>wDc_&DyBZ_O5Gc~n-_qPsxl@|Z3(Z>E!3B~;S2kfV>2oV9+D(1uOIK+&LNtPP04!?BKed)2CHtP+ek|NK^!kigYk>Xg^E^-n*Ma(w!kW&LiChjEzIMd7=>#n+l_D=d+#%<P-Nni#o?GJOgYw*lnT60FrCJksPLt;DWdS}k9ZXiTy`^HbDs-rH4WX}l`wvK`}gw#%sR+SHPZdRZ)iuYagO@u)z#mk7`V;<T!gxGBsgclNMSQxQ$zz(O-2svuJVO)3z90ICig0f!L?S{slBtof$LlCr(+H|9BUz~MeCo%LhfT5HQ(_1P;fXR2{v+x4F0*n}UB5645aW*s3SO;d)&j}H+ML}*b_XY;i%q>H8Oxm$$;MJk%TqzQ6iu$m&L1rB*gxUrT9B|*v(gQrQ6$3jpc5D^w+Y*2U}%qN#9lt@S(1yTeu3d;IZ>d;WCAP<X{2VxrwJ61<p702O0O;EE=tg1F7s9}e*@d0%>8rfk(18$&*w1KRHtP^Em#&5^rSPS}me5y~!1v~WAvm53l0#BUkwmYUexv)bQ(bUk9fdul8*vjXqt+nJEm3esAxxHlSvD9Uj`yQ5dq>Q(leKU4uFZua_5|Q?qzJF8aK_ne(@18o`S?rX=Q`3v-KfgIYyYq67Yr83)6p^V>L@0G@A$=?kP(-6(@G#HA=7FLhmB;46qa$Jw!2vdqfD9<GzU<wNDGx*};tn)>?R1Aton;U)OaP;9OQstCQ)hM#U<W7zG@zuN+c~kDcD@G$7%d=!3wTH;B%~t)=X))w#+=O`>g!D^gJ&+A+s5lObTA+Szy}nNL6$f!)tqX4?>fy^xsw}^00$^*Z{3_Up1_-@<8^Z^Y4|23t8uH-bb6^!K#0_tR~8baj|WAml{}=54~o_n#)J>b28=afRTCzVhDv=vD&9~5g_Vu$*5UjAi0<I=j6yXE6uEZnF<jDeiG+mYQ(<J79>mCkSR@}7B$9mK2yZh85BDU*k}^`Ow)&}v2LX+IC@9*5SW=1n*xIY^vod!`NID|!FRElV6cr5yhGyfJhxvZ*t@&&3oUb;f5)C3ugo#arin2s9#@(qZu1m~Ke2?1ho7Giak92DqMBO}5k<m1OP)W6Dw?%d8p4v9w>vuNS42=vAd!_Z8fThBhtvK&@?VRVcbEmw__qSu&J%5>@s9ao>`!mhT&EGlQ>-M&<|04R|XrsBPSWG~Wpt)!!^IXf;@4a7SckkBvbU7UsIv%HaQE3n%qL_$qnV`W?5hg4wDkzx9SY$3V5!Ncvzc@bB_Eudxx72U!=f+Sw3l=!;Rn{W}grFjWk)g;?fQt{R2O`)}0+qD%&D?j^PR-qPT<4$eUe~$ISLNs5?wNbnzE4%%e>=_Qs+<}uY;0UWlKDJ-!9-4Dv5*kCMASC2$W&|~U@SBhkDKzZYy0h;d;8YU{idt?>TCa=tG51sT*)}5U8}$4U3K^7nD2JCb*@BziJ;8YB}ia27z-*UQ25jJ*RJZF%+7JX$FIKcv%l9p^Zk=r)z<8ubzf^Q|5`HX`kljGb^IG04z{2H$V7<T;xD4c*kVJ$1C2%HqGH)hSS&Qvho@@KWX-$U`dVKbTh7<l&b`a#{PAnH_tt&yKVIjI+m)Gn%U$+sY0WAPh(|K8Wr?QZ>$e5f(D<SBpxX*RwZh&!h#FIY#OC56;)#i8RM|{mRA?GhEH;@75l>cAW1ZDfBh~=0is*<UjIf%li3ci)Dky55k}9jkKBAV(taLRjg-8St6a!%ZAQ}>hLsEf6nq`5e{Rik!Xwx4HAUQ{N<6rGHWt@e_DxLspfo*A(x0p7sYDO;xq2zUe5X~if0cE`7jx9^EBF9vn*j7SWr{!m`^uj?~)=FIBm;(hpFIwdQk>&Dsi>U5>jkcMKr-<CXK!*+y>B{A<0P(yiCo#wfrmQQha|;z#p`69{{bJo^+Dux-uY0cXVh{pd!svkDkcw`STCt?2^1y5ZeV53ZY#8J5n1L6)@O0+&bqsf$0;gX3b@Iyx?1!*YGG5L2Pp6HNfJQrN=e3@+)rS33=9PhsV9P?HJeZUW*WJ*vT`2&`^eFl;<~MBX&!`9P$j>5@0K%dSCFlz69tC<X?S0!Bi^4SmfOW<rB6B@-$9YRD1AsOdg{mBanb(es)rSM~1u@pI<b?;fm4-{uZt=>m_XSU;D~C*5uR-gvJiJmdT}ocTB6?@d!_J+@OsTG)vJ<YMa7YPPyD5-x%b~6&Cy3wZ_qq}+tz$NM_4qBNJIqn!rF3x@ce1WPq0IYK($56x^@W+%K{J47i=XBf4_UrmAQSl!Q$K2ct_s;zmHxg(Hm)ouK@=idqQ1H%8HHox5wy3>$HN4VG?BB03^!7)qeWxBUW2io&kU6!&dT<QU%$Wigw;nA|9X`p(kM=3cI_M!vb+9_S9{H)xtNIxYtc(9sq%Q(;7IhVAI6dDbCYZKlpOQVr<%7Ombu(Fyfod{7j7jn3JpyAi7A092IQ=wSfUvmbC__zL5N0~*0^jKVS?K0ei0ZFKHs?Kb1EZ1L!`I7yc_+!^Det@AG=@lcR5(44Cw~81D7H@h66zyn&IsXx?R=ocCPhu@)QdC;LKd{mqTnUct#op60%TO{RKq^;3TdGi>hx@R1(l9`VYJ7az~vA@_{L&h~5gB?1(B1<rvM5Zobnk6_`o`EI<L|sYTN(@1SeL=PlL$!g4|5*;beol=5uB)EC`{0mmu2?xrp&8j`2zZ)<k5HH7=@Lyxj+^DoE|@AmXv&;?#bWqT5=My0z1GxX|l7Qd?)cbt69fgpFH-6dJUv60<-5cWxwt1|jmjn4|-7T-O`Qou_xpqH1E8pwGH6~seO;h%U46y)463M=b>$-&z-WjTPzGE@?mJBDXm5!VHHTOxf=GgOfP23mmT1{AwZ+fRbQmERde3=hzbxl67n&2dgvc2{e>eNQjK*V`Q&|A7fYX*ix#ct;Th>&RYlf(ScGo<kS`{bf!lKWCt<vDK=ccVgb8+2(%>?%G==UuKgUsNzqe4p-9%s6iES4c0<m2Hu_Cpv=v&?nj|^v2~Sg<{W9uZ_X^Yg`&-UoReQmuRx16HaeTPsNXG(bfEy|<RYqKoBofRWON1RT(mp@!vQ&eIr6t?^8xQW54fe;_<jPV@Rcs*v!*27aq<}GfV1%i49^mTjpqs|Jbm1o>4q-qkv&5O&R$bE$hB62YiDuj8y!6|NXBI^%wkxJ%Z=|z6gJ18wlazuCytv5u$yranC5)8WVX&WnJ%V@O2`hT3$)&V^v*QSh=5}MKD8%?6xWI_%OR%({@#NH&TZ5nXWk_z+_=^zXl|L><4~NJlgxlSoNKe1cLxpoO+9XEH^U`Ki9)Q;?eFjiAH73DXC@6I5|^*i^4f>iL>p!mt~L}QD<l`(HaC^FJycV<y#S1<KqU`3@jGCqG?qoXX1rSiNFH*O+E*)#VkGcjZ4o=ur=uJQET+lKN(KnJS76*!YWqH~i%B;!>TQB|91&!%1lVT{#DI-PjG?n9SB}8kwMA?>6v~b3dVK6V*4s7t3Pez`vojCSaCP)|0HT*9=s|FzkEafQf}L;Srnzd=LE4pQhk6pQ<OZdB5*C938cw5x2grVqa$N}SSR;W^?E@s8eP!2eanM2^Zi0FeK>D*8`k<U{Bh#!ZsfR4<;^?p;do*wkD@~>R{nIi%KU5ZXtM(Ttxp3Cl-x$f4q{ZwRJZQv9EYtni-;GSQhu#t2wYPUA8WHIq4{@W^FLK|MD2-GZAp>l1Ex{vOok~n@lmxES(J;J1)Wl<Xz+I<XTzV_UF=bd1=t)8G51t$;dyufN`*bl4mh0WbFmy!}zvtS&NUK*)E@PkXnfS%0lVnE07$t-|0!>F_2_Rm%xY6HtD{o4FF5+#Uk;9u*{Lz;vqLnTbnYL4Y&#J5%&XnFJC$XO>QqD~h4U_Fz6pgraEJ#sgwbX|i%Jhu8G?Yw29PK6xlqq2sG6?y+ribJ1fG$|EKhzP#e*1-y%7ob~iO7X7n8KF}174&r+bkuo?(?8Brl&B7u<X_jt(4%Xpz;#*Mz9Af00Ama_@PlnA+%<OCzn&F0C{(51u1M@G=3sVry5xE>VS$5UU$Ncqf9KnVeb<#QvKh}ucflkpr9FU+^I-le6tK*wGgOg(uCYoD`|rd&=gXqkdZMK{#wTSJLucBzriKt#!Jh(86hk_SL{mcSHV4D!K+}n4$2a(d`QkjRuYHnsTcV^<$55{Lc(*G#(^+G=;yuJ{nLWOH*J$ol!WEJ8t$jixv6_bPKEzd7F?1?c>`F;dy|ZPi0{xEjZvKjAgsN7SU_kXfpA>>trZ{XH5hpTpeGjSAG6MHV#(ldg~HGugQ9|$FZ6R6R9{@anDRngrd8bbUN#XKo6%trHW84DFcFZUl;2^i!t`Fe{v5|L{4FQ=4AI0=xlwzdI(HrC2xCi7u-2Ry<Yq^kfT`=sNqM7xPTQWXV>gk{eLkyhsM*zA&<;nO6lg)C2k?#rQt9rv;-yOGQWiD!e=)EL>)4S{_E34*{ck`L-2x835apozA|zy#@f+yM{d<SftK<?dC5&JaymPE|+D*h)H$9uZGbYx6MQcSMoT`BHb#a62QUrcmsIngqnr#N}K`o0iEhj7BAUt5?h@AH2Q5P&lxcnrjR&GpfvIG2P!L*J2HASn$Kc>9|?lPQP4_OaZB46qkP_}K!%{1PIw^C66O&z!rG2mrjJy90Lr>1t)jnaB{_H2%V_7u(f_rykA$xpLn09AM?h;$K%o2`;S2ccnIxxFgVK`l=g_B-(rqWb*Rz*)qJW*tS2%vN^_%$8nuHYLtE=mY1*pSLe<eMf(RD~Eg^-$GNuaV*d7!XtoO!7pd-qiXknPVXrG*C4f1@UG7v#rc*Ro69++jL4HIPN+@{s)8a%Ta`L1HEQ$*)g1uIQ(?9Y@*K_w(RKrLxkyB%&STpc=dPiIhdkS(?SJz7;dRyOwJt|9CNFV_(xW^Nyn3nBIN2*DO{HK+0SRgiP3)jY5sTII=56D9HL|#_Edaes1O#d0jZrPKr$F4=CRK9*$DM|HrPlp?#i`xJH_RJau~ge@JoSqi0LVV&sl8C2<@H9t+u=N)!!wzm9fYh78K2S)6>=P)Dw)O;kmVcy#ZGBtT>OjfTI*P&Y(h8nvKPz?z;}62K&^<XlrBkN>oB_4Ygl`jCB*~T3_vfpipb+sX$Nxzt4I_xE=rjLshYDoZi*{LNd<Nz#;XoxwKRVQk`dgs!t96Bom-|sfjQd*4N65I*YL$id%O!m@$!C%J+xb{{~FkxF9iWY(ny+-5dK2m+isCOT68}>DE0}nKU#Y28|Fi6)FQwvl|6kpNHbA{*O9IPvcGx8RGr4SB!iK=z%Z|HYqTF<q02tjwzt*^-uY4Dywns!Ifu?v)zeQe%^R+`v-w6#&trkVcNFD1q;ns1ApdZH0PO}0<b?l)?JZrgaV-DXP|3zx_oAx|w?b5ODM1^<Uh5@p-tJ*^qsI^!-a`m(5H7$Qs#WAl#}35KrSq!uD$%$ym{Q_?SX?4;;XbN1=`#lK3sqIG0r>_li$Oy==VXD=lGr27q^zit!fG0l!#*X&k=<cCh4KZ?8MXi5f^2WQ$4@M3S1m|J4#l51QI4gaYY5^{c)w99ERRt*%Ft_0wz5(1M$J8`_-8ezz?6OMMiVo$c+Xx!!dHRJklp{pdiy-;cp<qFo5B|@s;~#el~hFNkM)?yX>u|)Vuj}sb<e&78cb-g3)tzHExV8Z@`f~kN%pZ3%SF3;x88CRGjQeKf<O991CQ>;IA|>?Nx)@5c3r^Os?~NymfSCZmj>Xw2C1erP~3+MYD8pt0YB*s<?dALJ=PIy5bBHOifR@l)JIRcrSxZ>i{;CR(C%MBb(%UgR$D@b34rdX@xgC}=!kB)wi^BqB4QMYbx|T6koQK1Ue#h)(82-{8DC9px31Vbh?s<~V|tFJuAltA9{!J=^eKDaQ{6!gj%WavKQ5YX-KN-T%&?=$tig_Q6q#*6wu|E6om=rb(3NZLVXQiyy7{Hx!BK&C2#mY2nd3~7aABpGM3dWhJALPV^sUY!RatnLAR@|a))7CJ4F^*PWM7Un^!8AFxBh=uVJ5F4X?;oQ;!;5SU_gZh%-!Dw<|91;FNuAp|L)PP#<et=B!vtXhcH_LY(4%l6BZQ?!W~;c8Ub8kg!W7oJjuDCo(!ZL?i52@eL@d}VOjFX1MC~5r93VP>lm(7OjEkS6-i};+Au5nk_F1rX=?xK>Blvmof0#Y_?M32fjBSjH}@!<hGMRdvL}k&YrrYf(zt4JoW?pEES<_WiUr$`?9%0nOTsB{NuR*xUfDbp3XN!3BxLv;Z`XGU*he|lEicA@Z-S#&GoliRsSFN$zD@Vk5#TT^c!X8sNa$YLz_}b(wk(>V#?_H#!c?sh*4v7e+9jcn4rxs>fD=}#X8YP}K7h{kw|^+|0uDDS&`BL`Ak}}vTCBZ#q*!rn1iIj9A!zdU7vU$5(2AlcQ%EphIEK#hNXD`YeZlZXGLH3_ABwl>-&e?7N5Zx<4cf}C>n@;@q3*K*KS}HL7{wAptP4HS^#$8xC+Ztjf~Cq4!hu{wocXhAQ8`@^L19sxAzdbynOucQh|%-8z~UYhdfKC}OgD6?sa;PuZbK7^8(oRGYL=;uQBVtf6}!|L;JQwN$d>d#k9R(c0rjBh74T~Cu$>evKNbfs#Io<RU=mPzHzkX(8V*1bNSCEUakOLMII;^+;q<WsO($O`o(A)};yVrLz}Zd%a7A+IG-N`NnA4DwQNwhh8YZ&Ye`*MbqfS#pHl7;RvV>tu=}(O5R0_&qY?xFB<&1|$GT16Uo~%?^Xh8bXP{Cy9bszpI1h&77K8mKb_1iTZ7me3IS=GL9cE9JE$JY!?Bkn~QwDhmO(oNPj7+!@AZzO$5A$r5(z~~h}+n4yvHrf|X0&Sq2j~e&@5&+3%rrB|pNaYKB7Bd>YkuJG5pX5rQo-<daLW{W=NW}Y$q!rpQkXWN_I7&hl7|?ZHvT^-EYbu=BJ8zDy=q3R|LXR$hR&!R*N>|vi3j;O}yO4gK2P!^Mu%I-hA-6~4J$93|#^pV9X7mSaOj}^7X60E0|EN*8+d7me%ZJ2{rc)tXA7Ag`)-KwMcWa42yzxHSY$X5sPnl$%z~MVF)tLzpk)OD4nb?3V#ZQ=fD?I?WkM-wE=3emfRYj#n`?%KGZ~P&u)9Cq(fC5?T0e!E$eI&X2m0vEPAQ~r$(;BWvSA;mRYqNmM>_<W)+`9?BUzbT&E${F*VS`9Z&I=YYsIvqHK?MtrMpq*UKlD`&zg?=x#cHRyl^u=|=FWUhtb>A^_8bg#5o@OG(WqQEBy5IAdsK<8OqYWbb$`qTfgpJ@XJ@{Wa$ux*Iv9k5c|Q2&L`g8bVF4j@HGW)?%y}#dL<3E7FP@+a5c$S+B{%`RU`8(AerN@#y$uFK1qMtq8DTg-ha{+#^pJ|%M+zZPbbjXWMAU6VzOimT5<*{k8SNOxQ+c$4ctVrkPm><z7H|cXP0SK(IW%hR*poczUw8inSXB@P8h|+i41L0PCXY*nqF2ZN1U(fp?e?4X?8uf8!6lZ2H)>MMgyTVSOCEsOJ&Hy6MR*h;t&~-`MPk$P;fT>(YFsy-Z)Y??mRl6Uf9a;uuoTrY$<7r?^dTJd;(bqQeORt1=QBXT+R$B+cgGMAf%lO}>KjFJ1zHNJTHx_yODo|j4)))o|DeceamI$6wap{RzfX4^H~QoK#$|%1^UaU`!h?zwmv-D@+!gi*U-5!Ti)UoPE-dyfC)+DrMbzjn{*XTGOB(L4A;itF8Q$zV<kE(pOU2|=@v<+UsxCe!8#`bK)4}v0i`i%S2!s<8Rcw6=`zFUn>}Qd~C3AVK+yKLbf<M2ElyNv666|X&KalT7z((`RxUk?a)GC8;8<(4!z7jxS*n{#?93r9+C;a+v{rzdllZQc8?O$2s+$<%2YO40aswBend73&em-p4y^m+~8`4Z|Cda-OgyR)TXwgBnRikJ3S`_2c{gCZtuMIA*XuJSK4{f2H3uQ`5kBlxLQ@3H#{Ohx@$9Xo>5P!u1mdsHL>DEC@3!GgRyUz>Ws>sjw}XtUh9Xd(&bC0lOLtSe?T_+DF^=UdU$j>MS}h8!;LoRZ}8a8j4J{MPjh$?+~**LMJ(1N;pUuNYmRd3E;+BJooy!i&Xg1N6_ZJ2i^)2MaCEO;9Ih*sa?<vI`CVgrtg+{#zZyD{Lz{kpe)X%07X&Eo`}wE4;0H#4**Z#J<Kq_a`0rsH$qFR+IkF$=Pd@1TdBuMqgl-M(E0O0V~5zp8YqXL`qd*Ct6T^T0kO42?F`%h2Y8=F(%;rhu5?mRR@U>89|`&q1diq91$>fTD-hcYC;KV59?~)hDi1Q#HwBw{ezTAfI3Ec9Y+s+bN-QS^=yX(3}>*0k=iV!2TgM5fBE9G3w=b?gG&{l=;pq5s31!}slYIjvF40bAxTxvKa5xBOZ@{VtheLXU<a>m_jpZ#<4;bUfh54oL%Wg4q`N>0_F{y7>IsN26XM9NG)BQQ*fYXbqFDxr98nsV9F9A!w*>`SQM$Hp_s)1tKS*tG-^#LKkH7%V3*-b|n;_;f6t1iR5q*fsFw!1HXy-Bq&<d)%$#%jwNUVkpGm>G$Tmphb=j1t=*#p%@%t}`pmt!^Js9@n}5;M`mR5u)dyR4Ns^^{Q;WmPXsw%4yfNOg>_O>X<x#UPT$p~?X*aT0N|2^|;%@gzR<2A=pVQCa=?5E+g^eE^HDq2gLI)6Y?Wf4-0%MJE++I%Q61>;NTJCIVoKgCXISgt2JJR@@Q^2x9lqh2S$dngNl*g)TEEwJtva8(Jz{WwpqRN$5mSINUt4YSgh+na|)*8*%iKU(b*N1rwUFC6T1fgkXpr8EKUw;r)jrLflv+554(e00paGJV2h%4n6>?KRraC=rcz6P1Dgv+W#2N2$3kq!XcxF^i!gws6uv0KL5QbA`NzqKKa-P9)iMuwgsq=nUDGcxr0&aS5_V=mqJ#wh^Zi)^9F!?!Am^b8vkS-v-m4YGYRDZh8}xW02>;MHdZ$_Um?_LJhqsbH;lo$ppxfIy}07yLj?Smig(yug8p6yf6N!}Tw#2JdTQgc^9K(r*+C(HI+yuGHr*`E$6LY21w%H)4gb0$$c3VORocp^%So-d=p@&A4(?Unrm@9$PZ&m{b^<|@{nLc<9fG7SOelJqd=m<Z9?O3#PD2Jj(MZab|DOoQIJ0!%I?rV7XFXo=_x^xi$e>Qb5Qrb9XKk4!bh-34s5wd@TdpRv)B)o`fb8P0bqz0dki_ibRhFZ<ky}#&c)yR>RIP_OPlB53$2A?8Vc?U{sc`=|32r))g~xI>^yOwpmoNP#JW%oY*8GInH+1>dOTKkGc1?u?KHYk1`4^w=%Y^McO2<HfnLnKet1wTrvXf$*C_e8n5_8zh=+x3D0Zu8a1C`~XaJ-?a-N+QaMa4r1>ge4NM^Zswk<nk_2_NrWg|IEY2WVcxMDOY=92Z>qO>S>NGcU9%wqiE?I^DE)AxGH%p$yq7z3EfQ_#WKo<p~+=puE*-^@>d*vovRuYP{{41bam@dD1C|Kws9a)9F`Q0|V`y`Cf1bXuhQcI}C=;SBkqjOjmBPZ|u7k7QOiX=wrfc)8rA@K#TK?q_oR$<S^fXn7ri?zm{<&I^l%nG{h3{cO}XN$i=udt9mxFzpAj^;n?2@DmJ8)O&Spamu28gWJlbF`k|}$t5Bzynh5G{WJ*;=Pay!&CCV#$-oQ&590t>*!T`AqD3Imw|8GGr^kIJTjkR<g@PfQ7WDm5l?-W%nJojt1$Cm|C>3II45fX_aTf0jnvevWiAiLVZ%a9~zAy9!KCI#5qm9ZP$#ZzKW2BcXDx4y~qMjN(M#{(S3R)p|b6zrX$-^-V1b-%Rq(M0*-rhhJC0G;Y%Xb&CyuoYR3j><Kv+yuKAzr%uMP2>RGgcQ1Z@%*5ER4q|dD=XbnrBi1Ro@fzv_`&D<9n-3KUBcX9bh+$|<U1X|Y3h|rYWHX*Wc(b^y1$5(8gyX!!yOv-B2y=X0FbK98H@qTA5SAG42`))4Cn@|PO5_o(+&vX1>d3i`=`H<;sR51>>PAl7bMRyu~$H3&s)p@>bqZ;l#Yn8a4QkB={6sDFvl^U1j{=FDy!dLoc5Jk8oC>V1sOWUVFXm+<AJSbQ5}2>Rv+^lYJY>uOOOtBAg$97pC%+o&8uz;Xgd+d8Z32}1k0L_U+ozCX+CJ~6`X6Trvrfmx%b*`RSFd}-^BJtCSdkg6~5H@!hhLWB5sXXM((Z}80jYP_V1g(4(189o6Vn3ecrvOYmld~bGT$=uqO&A5}q5fjAj$nb=@rx1k__(`0r0wnZyYI75{@(A|~+E3n^<TD9$0sCUbQ69cf>&q_WFrdlx&m!(XYBt?~tmfMQ9eoVEG6i2;PFrR1g7s;s&e7>0qvTiDR+P`cxlCi;JZjxWqhuH!6VK=_v9eT@Cx-?UGS^V4<4tx?)s=9ipPh@A81W6VXIUMaTOgfSK1ChqnzN#hv7G_%Se*QNas0=<|kmXzG2+Sx)cv#0#N0!N!=;^;I1T|NQ%i6_;}2Q6shFeqJREP+OAHpY9=$@YH6@nfJ8(Dy=kc<?O+`jr?AJLYz{W=^agx&Tp-It7TP1=?Y2l#vbK&Lm>I<zTFOVo?{Jo#HY68gzQ=S4kEgT#QM>f~x$S@S0J4k!ip~5Mk>qD^W3y@v<n7LR0&~#y(9x|J)ksPf$kXBdys?`=+*NCWf$G;J656SHYi8J2L*?tf}CDl<hodc&k9;&qe|UGUPmQ0pBFB=sH)&JY3XkE%(w?S>ov+WUkAVfPr@q?eSR<FvH^eU%&Jrf`*Oi*j^{62^H)}CGEvU*->G4<v;6QBERYez`-2?mOf(CmVjiO%XeJW7|{AcKK9d=#sF6MFzbq`+u5cI|GBiZrbwNfli{~d?DF!SDOAn+85>8k`kVjgB)PovkAE%6i;;l~Zf#7zM-7btGlFupq{tiT0AxJ4LhqMw>YkA7V`!n91`mxK<6J<L{kp7B8X&j2&9#GOu13`ZZw6d|n1MrF;9nC$MR^*dZ^J;h3LlJ;LlstTU}Vc9I<k)mC(@pP;bDHMM8?y*f&!J8%{>noFz_*8EH&dbC8wyW5i)Z!ADv`eZGQ|VuXS{}F;35@bdAf6{DXRS-{gA_*&Z;d8te9BOtz-Kg@ls>pslVm$`6jqejBt@*V1pv^m^>6+IyHOTI6ezd`?8Rk8)jeih4-|`4KOnbdRJ57VhIb5I!j#Z;R7E=iptS<5MyexE&`oZ<#AKS7~p&9Bx3s3K;^(kK7vUW2p+@BC;a7j<iU(sNMp@o9w_y?`<dVz-l50pqWsHTO;vSuC~3;qx8qVc+f6Q7I6kp$aJ}Atg;_N`lwTMhGMD>%Ct?gwdSE)4C)_*5=A_u+g=KtT)QE~yUFKf>jD0UW!n`S=csRHo#dV6B!D9cFE`$AA~eI*K3^e;7wODC`D2Q<-WrbT7RZxvYEQ0sAqZM9+#X$U7kZnryDX-4xte%LFrI!g!g+tou|bm@vBlkvklC69t!W2d^PNe7Dh5dWGqS|q^L<vmu*5yQAhf$HL8le#F$BCSVKD>>i*+GH;QHQer+!v(yYB54%NRYzuyg~4r6!aDmuVh+_u*zY^u}zYR0BiNcQRi+1$?)9E{JZ&I<r-ExxEyh+KJy?>hN%3{C&M;zMcf5rsb!}bFx2H_Uo<b`jy^Rz659teB(ne@}H7g(_JA`XA7{@Ub^{}l<ycqo+E}yNj5IyOy-Yp3?$khL!bCi9}wvRLlf=XSzLKTm`lVo?XcT?R+ChgSk;pob*`&3K$}&(-0)DeZei_MW>a*|9p%lCjLDzm=nhlRXY>vw3a5rvP;UNh9~<|2hm8&`e5j!#m*;(6Qtn0pyi}gD^#^M(8g^^ys#oO+^bVeCD94&^zR=t^pkuvlkSe5cTzJ2WjN)t|?FJTbmma)AuX5eY9BzBu&nz~JEYWqAzSzt6MEi*8!<26yihA{ijT5KEJ!*;KSU=4Bn)wT*IvQLg1uy;x<kV~ygR(5;Q-r<i+^f<oDK=m2eYKItIeEWNHs&Y(QsEV2hlQhtNL3AyzoM^7FH}|%<4=0?3!ET6cHi;7d<t@50&>Y>n~ycsb|9fX5;NuV)EBx>p`X51xSjC4r4N%w+NF$E+P<cDq^leQt$MK4j-2EQrUx@iodUifbKehC9QcakOxF`#sWf}Sq>EDGkwW&JTT~787(xzn;)3#$vI^DGBa7PZgU>=EY@F1Wg<Rr3p5%dHT{}{Fmzlh>pd_h`r*Yw4XdA&&)`w+x4syqW$(yY7%<Z<c;YixHqt`GSukPj9()x%H{XsGqT2ZJ=mb~BPQ1JaFgwdX7Wqid?ZMO8ILSul|ik|J$<LKeNocpwCF*>GHRZTY&C*eG8*wMiXuvwgVs?^yb<`_)kNvp~8m}0j*wM_Z1YfACK)c@%$(r)isVyI`vUMKdUCq?K^%Rw=`7Aob)o!V)0LK}vU;DQB%5&H%k%wiPXXk#?T>q9FhfG;MSTC^Xi-^T{g%vw_eal|CAVonWI9tA`mn88mCbVw%PMY|1j@&rfBzR9V0RYU3~VV6c?jC4rhxhTSJ!IV!n*3T9ypKqASo%-@KY$5))Rs)*8&VDWWLB(2ghEkh_Ik<3d7|!k8DWeCkDrk`)7vBMHmc_3+fbiCAP_JJMyKa3Zl|eWL2`?8e;+}9-{i-an;U$}4%PNBPuQ>9d$R(hPkGj(T2XSV4ys5l66Z7i|CqPa|ute?yTm(m<I61fu3nA8&F@yG^<nq6*0&j1&2<_<#4+u_g^A^y8fWk7t2ja<<WA*zE$`P^9clpVfk_UuBO9m+>RUJ-Uzr-M2d0<y@D*vfaEw0AIz0z^nKGywYB)(yx^Nm<r3k;uf0&DqV4Tvm;21!9<V%rKh_n~-%GY0S~f!b;gJ^4XBvUS=rtX%AvjRD=l(HYtdhba*x9Hs854m48Tnua#!&%hjnixe1TaUnFq^|Ccx|8T<6rV0CUq^(j!fD=}BW1sM7Z*r!<i3aUEdA5D5B#8FzvX7ZuO$f0!1r}QnB^T)sS(o1GBbR%AeOJ~qPq_0LIl2~PGoKAQUpv2!eo_Xi0=O((ysaLZM2HuC9KrP;&UbWE0a+5Y3{;{1z+HSE!31_whdNC{;Y8E~l3XR)gT?Y%u4;PUj>qkx-ja_yKfG|$wF$zEQum}O;XQxDCj6shNp_<ad9F|H77Ygvu|1t-q}CeMLQJ0Z6yt7OIvUU$?d#Hzb7467ZMx$ZtY7Pzz#z&y@&W5rMHsGcg8;9rRbHDKO-{RyXteL~SaVf0|2Sb&G?xXg7IZ*a<_(&aoNliT>@mD2Kp8A6nmun9M7u5~gLwTfj9z84_I7#({w6q^Vkli-CsrG+yt+g-^AW^qqyn;4exi_JrYeRrcFf~D7H(?e0hWk>t%9(76M4%ByM`N36QEQjzO*{m;K)d`l(M`VKJZ<5xbY2X;bv}BPA}Pm$$G6M2IAraM=)NOyEhG3y#hx{vIB2gNsDhpXk#L9uK2)nM?O_LuF*-sqwo>X+i^!KYmyrQj;F1~Ce-pEG$e1*qYeJoIEuFJ`aIE>gt}6vH?MRWem}J>^gha`=@oNgxCx}K!mi3=Y$WZe(VuVO-n)W-T!J04%|cYh=Hhi_LMrCaE>fK>)N-VqSs->ZkdqjmBTLHaHc{?n1}PlUpL9EJh3o${^&x2JI|kIVS8(LDb?jkGF$Gx-@U=ad?CV#w%H)n9Y7<`=X*6RGpc7(>BfF0VA$GpIC5+i<PK0L6Va09s-1y4n3TzeOZ01PKXnIwIv?M1CTfX8~2pt7Iwh-$9N(C;fBoQBbUsT<tPy*r3-%#z#pJ8-`KL*<P=33BV%7lH#-Nj4btjt5|(u30X&RQtn1mk26i~L=+EeNGsynN?NoYdFh#uRZD;D~O%J573b>EpWeffi|SB)Bk3UbF}0(tvlbs0qFX<7f`h%gP&;Vy0#&1Z<zL9cOvkH)C&Zl(;-kgoFqMLLwuX0+~67IVM1nHuJE~a~%T-#F%prT-TVymS7WF@f?+;V&TNN^pP;uFnZQ*F-}uv8L}mh{*ZFNkb!-U{PBIzN77syJpm=)5bXq4uv&4JY7t3MVjk&l#?=73yMKYN+OSHUS5c<Jolfhasl7lkT!FOa{#)vTDdPVFndQB^3pAymAVMd0Aa$;Kkg7=-xAaKMm~)$JI|;Op9aPky!)T!1DM|)F!b=`VK?_>KUSMB>4m-*tmn)&y#B%EYf{bj+o2swCbUjT?rB$)VdL*p;S<Y5TO3-A{3Qq1fvwKS}9Hiv2+FV3aqQ3O%(`&1BBV5X_YycR<&D-dJVYsviG*mZR=gvKkhs5N*hItgD2b`cPTS)NAQT?IqOK*zF4HFNS1#k4V<Qj?QgAooPHN0DoQcy`WaoFCV6e5RNm%U~D(1H1l8UIsF-_Y`Z9&X!c)tt;r8xFMPP*&_{8_Y-Y15kwRTBIRmU;oJPoQ;Ep)aigi#wmkMTYbTcDT6OiRPDqA>L6pmSG_Q=#(}@JxU4HUuBq#hXX>g6+&v&b@=-q#PnN^OHz^?mn;ovc%sN_0R8?~kuoiH(`fcp+ebfcI3ZYl_YyyT<c!xxEPU6`taxNFTw)o;cFye94izQ61Nujv$Hh^n5Y&r;2+&7LIC6;#mv;VK+b7xc$`^gL$*5vcii(*M!QTWSTQ2EJ3@@w}Hj!QwT=N!0+B<_e?o#xZ`B=8c3+t!)cEJAAV5_GT}uks3IR7c+MTq#`QWw!R<@HN5<Pk$hR!a~oM8$ox;{6E(&AEKPpknlDIrBV-nFU(}IBrz~SNId*@oQ~ott`52b3lpP8PAo_YX9Dgm?&^>~=yOh;FfKF*05k?pw0Z8?(7K^-be?^-%O!kUhV+hRDm!fXAF2C0<zV_VA*T&eB1}7wMt0%1QM8RmXnXsy6Jk;kXUbI>g?bFyEoH{nAbvdP1^-pSZt{rRpX==f&0R<$BNm@taF)d5?1ch50wxByqO^Zn{vlmbV7p4)vJqm4h7FEXL6i-)f7l7yAZv%}uK};@>DtD(pMl-XccPZ<OC7)W0ZajTfXjLz3*dHCyDF7+@K^KDoPE5TV69?{RvW8_+L(v;+z3)lbkmX(c21QWvUmAjTj>>5Fr<gqpnA(!MQ(SS`ncigv3<}-DpnZ>kgT{nh#;-ZHr>Q@Wy}?biZQ2zq;7^NrwJJ^I+(g?j=RqsV>I;94n&$?Sje+)A6yQLmt{_l2KW{PC^9%dUdb0XzT&-RMYE{82!9_@^vh>ukHS7)QLcYeqy{dOsIuH2buA6Fdn^(V)Yau+B{1g<G7L0&L>p06eKZEt*nwkRWMLt?A$Nr-weWeesAyS5l@k0QjEVxm$w~mV&dc)4oItr%%Wf~)!Upu*QCzZf_~HJ%o3iiicBRzevTRNpRXu14L!W9(_;rXeNJ1NN^{TnRYv^0mC~?_c?HPxsFF!0AxYufz-+Q_LvxpD#?(IomO;#+{(vcHwqj1KV#APZ=)F;a`>7MN^M}D!NB@I1;Ce6GohM0x2jK9z&U5kmu5&?Or;gDC?d5RyX6|HR*O7*wxfK^3o$TlZz>l)RurIP<45*TP-s5FaC8WSR)&F+{FvT5T0;R=Fg<X#yUaRvF~YT1K)TYm8e<31HiPWFS7KGi|TN&pH-<52(x&jbSSzvRX+fO#Oi7(mAZEJ}e)1qkvvns1=j=<M_p_?1IjNQu7TZ(CJ)8VTK?_U~0JlA-AU-?~F-z{pl~o^oO`MCNJ0;RXMA=ImF1+V(H4^Lt}WwnG;g0}bx><6$c1^mg!X=kqjn{ZN21y8GQs$?Ky~N`d1Cg<8s55%&pIPhiS+@jS^TrOgitrLfY2^ow`d!V=7)?tt_wrb;f`ff}tLb;>MC=sa4K2BdLZT6w|=JG+ZBh&SxW&9AD_E4sgsd#cfL77Nq}5vYlfN%htAx1qcTOXc;DzwI=FW|F;z8^c;}KZsbU8P4!@*)cG|0$OX=9x)Ys2h`+r){6nEI7}1g7{^EcO8HmgMN-!XrafsLf+S=wBuJ{qi{Zoa;JpO#s!}y3xh4^zSgR@`K>m7e_w4o^V&l)Q?ufYL<Gg358gli!rGT?ep_wjBD~{Gtw$Wg3J#h;lfx1iu7xtz4^2WLz#rdQMZW*$$MF0<ALiVFrR=i$K0E}Q;7Y(uTr_{(=OkqBa`uWkfk6~aR2i!_E`aB|F6xbH{**$lTs#7DmJ4;xr2XQRD8$NrncgK5>6BK!cDFV=qDuLF3bRb+071EIeD(8Xb58`p8-ssJ7@~OSn&euHEg3ltE*7iP8>9dlr2+7SSir#Ns>Wu2b<dl$>2BO03412OSwJ%fqq1A|!Yur=7Au6lf#7P#Ac1PN<4`zmiCPf`E95L#|n_Nu6KMnCepw%?u?1e^`!}qrcfu`G7l0R_V+@|B}A2E(H*|q~Q9>kTz)3Z5tNO-lz&zX30Ie6IR%1?#tuby(g@!jf?0b@nma9L8aJ+4%sznRx)i{X0Y_9S;r0?gvA<zAKKc_{h#;QD1@pqo^`HpZtv?F83|CuyMR`~AwH)_?LkXQjBm-99wUhz(OIviOkakZG6`v_EIOk1JPtbIK5CgYi6zN5(y^AjyJ6zXpgwLv}2|-0?U0p6SFUPf$_<{>;a44M_Ar4OGe?P(ZZ)&6ORSE{^vOYOH1<a?igeaaTmyS#W$}A28=qSq^DnT)O%Ws-egjjExRpc%DWrq%-+GtK0IK>@`J^2O(R?X*fV*z_n;3c;Xd($pA(NlLHV|7<&wyqzqwJb<jvH1y={%P}QnBmAPM3>s26z!GiW*>J0R}Ih$K#_Jf^)?0`a&fWU6zow2&javWda&cyZXhx_kG`A_1T+e!{mowD2>i}?6&c+Ql&*Dl93j>Z1cBzYcCNO%0xdupjJ!zNV>BY|#P(VP&SkXhj_$1dB1Hm1x2LeS@6=<u-i1=A<*qrQ(7N?5g-HGqJ_!f3YlsugzVu*2GhLxWiE`jw2FiXY^l9?8?FxRZO|%y{p*5WJj@mJ&~Td2ZMC8Tbr*6wIX#lFW6A-9r@lr2LisAbe~KP6mCTSuWT1U`!zhjtmhALic=y3C%Sw5Sx675j@B`hky$?{KTA&$x}myGzU7=?5vC?+{FXg#VGe^m!S%^7`4hAPh|9ocyjaL+4Tk^u2EUaiueS(e?B)Tn^lD1|DK$KQRnQHG&+V5`7(@=nxNU<@lo`=qfx+{mZZ-^(-U&_Y>KpeuWA6(P9+VohMEy5Dol!{_vO8U)Q2d4l>)u!z!$q&<B!E{(kaSXeXxSa0=xDj>@#wPz<(*Ijw15k<rQn_JnYz{WONkyG}ERr*7{;T3n==;k|u{-NIwyDUAn8bNp(MzkUZ$-%x;wj*G+72W6{b4cNtFjvo3i0Z6jFeO1F#2u1^b<O+(9R-CF3LZs_cX!=9|S$37Zf;Q(^SZtYf%Tq2<dx>?<~vlo8cC~XK)vRPBNdavS(gsNUQ^Xi!iR2l-1m26o+w%GUYp`<Zv^(iFQ@4V)ng|0}wV}ZBO4o*h6;)Xra+}VNB`-Hb%Kb=K8_47(LrIwRP?vfA3o7ArWhuoDCB&bwB1%%WbVl(TN{LLRO^;@1uY6JV!i4QYY?+r`H10say(t!!}c}PhdDy^-2`A69lNFR5kzROQ<Yf~RpIDhTLI76Y*Bc9s}0l=v1ix{VCcn@76w7q)ncww^;Id%`F^&$B<wcmJqR7*m28O*Q2;3g+<hmB^_?X|OU2!BW_Ms)-N+;quOt{Z3=ynE2$Opwq3_tx#|>0n#3?=hYU?`DIB>79%<dNN8#hwvID>OVs(S_K1C>xINcBSSn7D-0+Oj{{-XyeO=?md|XAjqd$cz8EhW*$q*~EmE?A+0fEhLMX)R)da;KBO=6LDpi#$%@n!m=~iUoGe{6H8e^U-GL-tkfWJ<TnzZuFR;fJKOLn~!O(x{dL9RS;RxQJG-;L(5&vnI*?)R~Ft}cQpIy@aiz&=Vdmk$odO##yV4}#@^Lo{D!1w4>IR!H-(-{U_7tl?7(MpZ_}=IdFYr5c6dlONd$MiVVzWWsxbvAs7M`Dj9sWCj1pr+;aI$`#>LH8&zR77g1lB<1xiA;;`r14H+`T_8=%03UvfeS20B-fZ$Y9R~q#)6fL^v(JW6j|l@ty&!jT`6xghCmg~;`Jc{9&ASuV2%jn4-1_smwa~L`>+|vL34RFGXdl^EW`|Z=KncK^vbP7r81YD_E5n|JK+I*YiumQO<Cb<f2KwU;h{f_$648|9*Y|hc13nojS%j2`K4^k2pn*EK%vg(799GBJL9Wn6q<M`)a$d@fqFjm(lrG!O9xTh~dgPrnwPI?(z?R&z?F$}X^uB+HU_Rx!#b_}W)@_h7;%=FMHYtKYj}9gBM9)TVmr@$m%AVow^gN`R*<)~tK@DVU!qz!@&ytK_2+S9y=0-W;*`x~j7GCZv_HKx(e%91h^;8LJmbQxxf+1MF<+>MIx^HWDv%zCVA&=XoQ6TW4AFJl*9T~$LNk-?egDQh2hKu)TFbMbSt2c7tQL&<@L({iEm4{g~8Mba}cMSd|Za^9t*ug{~KWwi&Ih@l#hnLY`blfZn>ZDBwMpn%eoKFc4b7ozN!|V3R-@IgyEZI{6oY)S}u*&>-Vok61NZB(Z*y_tq<J}yAM~H{P7iRpX7&PGFJ~6<5-AY9XeE~2QTQ$yMXI&8%!W)|-OizzQsPEfY$bkt-FcJW(67m4#NF0oxHq@9bp|bW9*Lndewx|rETlUN_<~1Zyn#)iW7EB@}5(>qs2Ejl3W9{~;MIsyoyi4NFT@;gA(3wW2i{W~a^FZIjPe_Gxp9I6)QD(b(aOxdm84iE;+Yg;q6sjNl$92~*=`0YF&rJZYxoHw(vQ}#5VkHaBxhEnz6g`GTuZ{{2Mrt1eoxYDk^y7ERQF9bFSgYQT>c~D;0vwe4Za>6EK6(9E)D_YiH8D_d`E46k!7IVDdb!g9oF*{0NbG0}Tr(4WC*sSIuFlYFtb1(ZNKscTk7F_)SWuzZ19(}@@Bkp|k^?}>lzejlve42x<Hp<3x+rJez!+I66a5?y1Gi>zU0lW!l@(+S*X#bUnmF^V+6<m$Z=<~X6`~7+!Z>MN&A|shw^-)G?xDY$3VWAEpG6+^*o~7%9nCkaoUS~8&&#B_F{by|@j(s?K9#3&=Ga3U$k=k$4h_Gum{iH30uhu?&<<&#Xs=9+D3v3jiYou^G4l3%i2tfl*WM2~-9X&AgJfkiz0rG{iyK{t6mD<_rTtUjOYnyOlwc9D%0KY<yQ?fAIghFv<v+3jb|ovXPyasmXvKc_UjRl7FyamBuB@oh$#Gr!eOdYtN#f6!iEll$zMX^tBY6SUU6uFrqI<u}()t44tJXb_MaoaXmZ$^Y61&w8bO*KeiqWsJQ-InmoQL+_3AbGe0@lsKCYyNX*&>vANP`JQUO@D{bbSGrrorGy!Q>?P$-S)sNHs{*RlK;DbR5|+B>OH-Bf24Ay1Fm56ntfMn_Gd~Z$?;WbX&Z2TgSu*R2%@&ISC_zXqqof=by2ww~mEY3+r5Q4wG@vGW%iWt}=C3&DH<N`0E{C{X7FBAdMZY*c57O!)9lXIeP*UK)@~~1xDAXHi9AEh}&g6X>J8lG#aKCh0rnhzO8P+kPP58laG=`kdIw$#0{KWYXD%)a`!_f{g8-)HLXA}xj0+%LM~hr7e|7bfNMdFxAqNOQ<M_O7cIm3mTkj%MKtmTUxx%i;9uTF<a_dkmYR(cBwT(J{M-UMtZ_v~&`ioC9RS~8P}9J}JXttlp-4nzZbB-L;qGAsVG)+~ypB^C2*+`1)NvS=uc}e-X1uedlv2thSqa&#{0=nmf-8K@01k}=CIngoAUvo?!~}$ds6%AJ1Vjo52nxva0oSG>jyk$;+KTqkExy(ew)+Yq7Ou$f=U<4_*S|%r=n9PiLgkW$#s)>i$9X~Y!^g@Gy!xzczSz7=Z!42K?TVSOF+5=*Ns8UP)w$fu8|f+r!e#>rZ*TfA*Y;*~cbRyhA>pF6I~()7D%Ik96LWE~QLosFwn^0<Rc@+Xv?C^Cq?2M*Sn9qzRsFeWcua%{Q-?`43bF5{ml!=eCWRX|x5vJfs8I;+bs@n4A!FlEo(~^BbolTg`Vf7vZoE>Yg$SG}<>FdHqGBuOF13nkUv7mgCK)3cTs%55Dv)eEJfZ@m2+JJ<X+`(JAN$d2AErL^BkeL34RNvYA`Y`oS?5X0mQPZB(n(61K2Ss?Lk1;#mjV$HU3-0An+lAK4Gv`$k*<JHfx%?pZ&>l3IGc=a)w~`_a99cHU>ehd3<(qwez<qj7gI5<=U#8$0fiZ}iNG;ENL1WQ;$hOwWpE@W437;58x7sFCZ>u>#iH0uXwU=?42`z6R%E|P#SN9BH)GPTQ)|7@i%aEP=C79$l+E7a7v=#6M?!?7eW9k9oS5{)o2`(6v5|q%SH<O3?O}`e&J&R5?ai2sjY*fWt!4d?6p7)G0HFedLqfs?8XK!8s9-krwb~&SXn1W*R!9pL8x$Ve6l<AYZdX`zk9>>flo#0;jSUAA1q$0~XRX3PLjBWi)EYBw9&j+G3y+M<Gv?S-a5fnm9FK{kadqB%S5726BvfoFY%n5B4mSF{xp19;SRvVIF-1nlSg`Q0$k=#LVT0ny8mYR~lhDY)gl@cETo6Se(a~WvHW4IbNLcV~Vk#&)MAmspS+0|mt)FyK1sfzJr5*{T6A+lvNiUcvLI{*nDyFW;>n%(>tzhxs_IKTvOR+(KsA6z*U?^^ot)1=PYpE(OV+|2fazdh_lEPs{g~$MbdjiKAgwF#Y*^vTVNnGS2DN=y5j0=hhBserV*Ft@_sbWljiio5X0M|}$F&h;X_X@jQT*d3%)JyH$Mp>~4F_VQU!iK{k;aFiou_$h_>7F;geb*aQ1HvY4zrEJw3ejlaMbsaHlweE`ntNIn89|$Tvs^aQr%a3CY<fbAwb2OTT-nKKdP_!5Q*C|$>43>_fU(G!C|H;xEGYkVd$w!)%eAA}H2{M%RctsWoz}(ui$7xGt?nN;E)OOdKq^)P<6`1$nisdRzuBuANI<Oh(AYTGP#nb}#U1l|-T2$5@?>E<H9r?CZtmJ%UiS{nMuaItHRdhLr9ZUAd-%3f;Q)d;1fmIyAhNFwradw?6F8eGD{i6NE5C4ebB~zc6P7!VjtLtFoDC0+X+m32^hNH~ly}wiY#kZ5_B$0I0*uDQ!I-8Wn}Q7&FP>K|{1ewSn3Qyw?*QY$g-eTz=DWRSv%=m~ZOrSnUNDt05jHGnOclRr*+seB$6mRa&+b)5jubHzHaJ<)ir;R<b*KG3&ff%t$%cztY((I2Fd&%4H*1#@QB~XW0cLC4@V(f%F7xnk@9?~G8@bo^I`wv)ebLt9uD5OXe|@txZ!T}Q@~Y;0H%-r-PeWtN#KhkJ*!#|}?e6j0EOT-Dx$CQXUNijdSF5GnjBT^Ox~clZw9VdZJ!@y@-SAhnRqal_rlzGP+v?QZ+*Q-vyrP{?_okSgiJJfJ-*~p$-}hzTyxU6LH9b6j^BQ~q&efT_$@k4|TbbGTes^{nc4q&_y*#rt?A*@o`}PkyWM64#XV$#7vHN;i+B>%wC-*fb_VvEDp4sbct(`fWuf1t)xqjEDnVb0C)|H%{mfu#)WB#4IXZw|XXW5%+e=nl_eQ4Td=gn2TX6wpLUER#gHpXSc&0}YC8?Nu=I&N>8?U!xw+V^!!`|9N;+Fm<td3CG)Y~P33s+PC6WWN5wyuP*DxBf2A@@w7ROuLVJ@7MgqJ=)#x`#nA89$KOuFK<Q1?#6|fi?5l9*t@nWH8ZV|6WhLs*H&CiO#IvKo~ZYKx3&MxHy^q4c-eZ@4106+>-i(zKHrJhcfPaY^^MuviWmJd*LQJ$$Dd)RZLZbb=hJhhuFXBP_0}(I{GxSl<{lsZdK>%BjPsYj<kje{--SPQYyN#%r}diU)zI*}sd-+%el{=7R?`p+N*kmG3_eU)GlP){r3`&IBlJO|hU&vJ0;!P?%I>00bAbh*Z9e?xP)S&rC|FDz9EuVVlD_iWR+2m>jtHAX&Lm-i4h)?xTx=jzY^2hZBoGS@#siORJBGy+;ktr^vXl7PvhuX3mB&ni0;2@X1CI*~!ww7wr=o9x!h;SB1$=~rM+fHVVSy20EifF5i#trmq_IJ9JmcZ>4I3t;77<BPvFd@GSZG1@fzpcyOl&^=Y4Y95HO+;_UuTwiy1!lvbsg$*#P50??(vW!9{$|DFk+eQRPX=Zs%9SaVwMY%LP+XSE}Bk9WjZ5JM$_r2gghz>9tdM1NeogVlM;<d34;<PNhvBtV}kNPchKU5Bz2Ta2I!QO61{XJ$t7y=VJ{sM318In&O`>u<$)$LIFiYXLYad=A`=;vj7FLT6xc5@F!@8E3F)U%&q30N5>c2C_!SoDnH2~CCMZc8Qbr!7Mmls(GMy8R%SpzCMX5k5Pej5Jkz`gN7ZOu?B-invTs$a6K}X{PqMl~xahV_i0EUROL27wkUPjac7s+LWB-7EjWL!F(C?rKgM`O0Pz(s-*NTq~K5{T0*$q7K>!WwWm6BZyIBpg6As0kDaoRAd{9a8Srfo!nA111mw4L}kq6-b;%YLLO<WMDWK(WcZO1%w9)1!Y2!Kq5FeJ~$Z|HdZD8aiSR!z={AmFce@#0MADT2g3*F0>cCa0!ShlFiz4$WKbu8>hOW#>5vi;q5~(ltL1$m_bPJ!oSVmeOFdQDqTbL})2<aZ-r>GivC*=#?Qr$)#r?|UK2)okXS?{!j$e%1$9HAqJY2cBe7^iuIaS_5(f3OuKIB`wj<nyqet3*}Yc=A_qgupX$Ni!@r|rLAKYV_dS6TaVv0^`2cP$sM)h&gnd(3Bgd_L8**RI~y%g#n#OI&U=v%6mMqAA`Gf2*e2sPEG~E@x}=HYUEmnD_r4wl-d`ZtOM2^YXEOtABR=;$qFa?~QM|HuF|;e_P$A-tF#T@}51RrQ2)u{rHxTyUu)Dxt)u9@%1+C&8p42ic2wB&%SW&>eY9>-DQlf+xCv}ZP<y-+WDXFxvcY-wu-A!+wpRJ_4yX2Hse{}_w~*;-n`zl?bTznys!U?`{r)6{Qa)iZT9(=i2TfkmgRAE;a=w<-w;o+k1y5wXT0v^|DL_lmhpY*ZuYxP^S?V?|LXCNBUC=^ZC%O9$1g9w!&BXL9Nogab=5EIm6xi!^qA*Jm-Ft2Ys~nYTC*+1n_(|Z<~(nti^#WY-CL>0oA`5Y=jy^$##Y_6yUR##sm8tZzqQ4)-YvuE)_wW(r}@3iUbhf+7oNV;dSzecaY4I>duh0^)v^;WGdo$c6Y<Py&AR!=y~(-mZhNacSveE)`a|pN+jVEXrSjX?wp1-I|BI3ruXX<4oVk0Mhu2HxRWA?MF6Sll^6|3U)ze<bhsgWQNITlRA@6Npa)f{8F>n2AUdhK^m%7d0y+maE?bh-)Oj~!lx4M?z>B7y{2vL{WpR3o3$+~H`+x*qbi+Zh%{$_16%v)!!GU|J=kNJrzyMMd5`%YQydT)Kyi)NS4_xHF_v9nVVqvh1(-Q3G7J!~{?mH9O7yIxNh?r&e+KiA&x)@IgS)gzict(Dp%{GXAr^~%Lacdd7%>ss&fOL3j${%o4bhq$(V$Gq#*PP_Mazw++UIazTn)9z<$$xtpHE*jo#b+7xnrf&Yw?Apr<HQLPX!`$eKhS{g<R2kpc9O)ZU&5<=<Zj>0UuUiXm-MYQ)BD}_2OU}K85h6ys?i{slbi2`Rug?2BS}T_k@f7yje(U>mvvv7)mz%cPW_Xuh#=rjNrXDdj-^SSg3elsILINTR0r{XnMIsa^6Amd#L}Y@LDR~|V3l0S-kM|riIdRZOexQibL+X$wW}b-&4d%gT7eo`L@*HJHP%<dVNH4$3u)Kso7eUZcO~lKg7Xw6yq(CW2DfUt_0jZ26Wu65aUB@CM3G%S=NGSDWayPn6rqLoz8ixTwP9m0kG@)xn3?4|M9t9~VM3Z4zIfD=o3AIsDpcIi55vkLn$+)y=q=;w1!wWj6Zh?!7dY+o4zN&-CBZWGe6p>7KSYQ}so=!_k$7O>i^E@6rs8x?f3Q-*riGd3V)FDwWdZH+hSfGb<p|T<ZMGyrOERtkr$HEdtEGZ?5goVRN$E87sCDUQaJTD;&R09r>Mh!TOWL!c*LPC^+6o_VJ0#Zp4@sKi+(QxQ&u1NEutVOxBs3%24m87hoba*(4C_E@29vFa}EJ_@cMn^;;B&4H}M)NdAkYqu+@Ej4vBtn%mDA{L2=7AzYLMEUS;8_6Dnb5dscqU3hLKr-ek{sj$ttgg`W+m!GCy<LenXpjd<Kq}!Qcfl^oSdA5oKQGX6{wFB3=xvFLV<~<qfsF)bTp_1E0E-(Awsc8E9yc>=3&u*WFF~4g$OrV5m74#S%Z$o#iersxtv_U7~pyK$DjcS%JESINe%R(7F)Iu!d!=j=O#k30f@vkcpga&B&kKRa6x4dp&+?*Qy?LkmR4L?tjWS+1z_#Rvz!)cbHUSAP+%X4i`8|pnJmsel#-wW4fsfW1&7un)Pov5iRUoLCZVVjlot*fP&68i8i7=c2BV@6D#SG-nmvuCMdKne0=+;jkc)^K`GS^^3!MxZPNS-UvQb@~*~*TVs-?CY4#|Ujw(H8#pB&DEijD5l5ai@RT}QKA>ti?;5+0O{;E%uQaquqt#YRSoNL0XACb5BGfjLYDObF>75}}lOkt9iyB-?Fic{x!pY9wUhg@Ugtz*XF<9h&!n8`ITKh)cT+&PGHcuQ`qHG$EufuvD2RBdH7~YD7v|`Cy_V@y2i<`nXdSr@%=)c<Cl9wBjBZ78_2*hSkJVP8|~_&g5XFYIkfPOca<185`)=*xDYjFmb3=Qx{)p0iohfQS4&A1yq<iu5p)Iw@9SO*hsj*SWx#~YPa){BVmHB5KY%Yz(y}yBQMBHWKh`9P<s>UL$Be01O|*GNz!QmkWrbyWV~b^+=Vh!AT3>$7Z4Qo4RFo@8_a`V2?VT6n39WqVgR$@b%+5V9Q-68IxrrWAecY~j>2p}0v#9-AAndjrUxk`lBA-LkO>PK84X6KvCwo{AdKaH^&j~#@USAaMDHjG5R#5g^rD-%2r^+qk;}rwX*;~CpT>rV$4)qkT~mUj7LCRt;zB24!BmJ&qzDVe@@U^s#Y&#UTe?@n>$du1s75kR#^llU1xj*}Pyw-<lC&tsQiJCoPe>Y3CQ|fa5<+Dz2@=4I2!aDJU;>*CjEBZX1kT1H!~SDJP=O3o*l<ig6$wmaCcyzFzyJvora`QKXFbI0vZvuTKL57d%!Ssvx6Ju&{vw|(x9Yl|ogQ&7dp#3Z&AKnY@NIu{-rDzVVITjypuD})UW>2yHSJrec}_fCX~*M#@6}xV*Zsd+?@#fKxtPCnSF`c7cRkl~BCB5Ujtx7HSAV6Q;r(z^_q*0}<sEOCbMpbBXsDF(?AN6t0006*f&d^ekjkVop`-_yr1n%J%M=LJgw^OIM=}r^WE_A27!Uve004pjfA@{$y{H9Q#Ss{T^P!`C!>^Yvr9r6%0Cnmk4Qp+sILq1l?myvbH=S>)0nm~G@xuuX>{~htqJ$i!<h~H&w~EUsmZ}t4q-~5czS|L&zRr2T!Qui#6?osVNmMC!v%r11M<67qtP7p)u!Bpw{T)AHdK@RJ+VdtY3nV`NQPDlN+%Ys%pVFE5ZmakJ*x4jaHQ&ba^3;9|H0E`T#=%}4HBks9P1Y~lL2*`6hzqP*@X-0gIt6Tl?XmO`41dU`RXPS)-(ALmcR2NIQi%+@eU_N%@o|zQfQSWhbh}lfngFdSu;K)>2A)A!4Zj!?e9u=$#T#$4EY<Mepkt)*LJXYdYj|<Fok`H*CgH?@+6;%_XVc|Yl!~zLD3yn8%NCj83dZh|Z0E6n<QeUXtHx`upqOHM9+peT^|6b~a-Ma%J>*0{F{5<)5lgo-fcz^KeCCtJ<h}_Xby-ZMxxDjXO>K3-I&55YWHR>u_#d8@PJqDA*U1T>zhUBwI6mtS!1cUGMc}~SnWWdw<y#3uyM0OCrZ;nNhHantih~}a02Ed4JXPIKGv}8T9T7P>GFTgYBu_vxtyh<n6Xu3Zobyl_E{cWqGrh1uEx(y(7%mr`b%C4)ViD}U0&Ni%!QzaoKtq8WVIaZ(QbqEeLtokQ#wGm-2%8Hpscn-0>ZmHkQ6^$<K%rXTL-CAQ;WDTlfGV3V+(ErFD4lw@QZ^1Iq3M__IDk*|<)dzZlAJ-byN6Dq?^Ns=^pE##fQOa=!CN-cEac9O>)x#DV^ni0N$L6BRmXv`xWKk~o!bylUsgG3DNzqDNqOT2%BXi#%$>l_wqpCJhEK~(A#_<b|6ux9Cv16coqu!-qe?;TI&h2F)^vO(R%woa{@XVB>fLQKCC5Qv&HQD}5DlLxBSrw>Ssy?EjrKCCnyI3ovQ>L2?h#4z)|2Exl~s*Rf<yCuG7-$YRC*AwyIvHLMKVUsN@XjDKv`CfL7=7_Qw%er`hh3{BBzo^PuW}+#edV0U@MPUX(}BN*^ZwcQb!|d%H$!78fi9q5i_Ug=_+^fC+JF&i2w&Ej%Ii+#lG84)~NB+c2l03HAVFhO)f;s+W-PdvUc>JQUKX*Wwfg~8bk4OMj@GduK}eh%k}QY@zH~g{P6XR5UIjQ;_E;{o~l$!g_BM)1QcC(4(mk;2H{x&$?az&9xYicOSt9y0q|D-vic1a;GagccyD%?kx>>?$U|3$5QwQ#(@sYQ=Zzd4Ukr=)Asi6}BpDuxUt3G3O^GW*lV|_dhnr>MeKvl?X1+jsF^9}zHe{XA2sPY4ZzOOK^(KQ9yhjFb;0%;V+0dRHfS84~DBG7MqvGrTa_a;15AT(t`V*~kS0o*5%XsK;21lR^|6bPFv0m^ycCn3j-%zn<v0p=IKdm#%46F;sO}C&ot&XoByL~s(Pc?-7rcvCAC<h$Yz$3hS9P9&jk(2-+gkd2-6?IiXdTh)=T~J6hX(UByk!CI(!J7zcC;-w!z)}fD5ZsD#hvEJck)Kgz9Yl#*PQWVwgPIdzm%N63F3cEx;45!+O<-@5J*wODDdAiw0jN?dTJLbI8au!&KL=DNtn%GbkF?0eCy4LUH`b*h`WwW7-sLY!wv~Rco1fFK%+R>!$?aEM?BZL(?CYlFi9+~nbnTmaW@KkH@^gBApDQe`atl8hjH?q4d1NV}6(sTD+x`t7FDw*efZU^H9Zbx`^$A#BJCm;gffv;^3F&~$8g3vo#VbNFsI69y&j+fwI12!p@>#$Z#&?+|ZCm2ZGZ=*rITI$xOcQ%sq4Vr^%1Oi6=FS80*dj8pGv}LXL6&mtr~;}u`KOm`wUrVY;WccrJ}FuY@GTQ-NGX)ha{QN-;*n1>HBOA#D}r6E7Hp*V2%=nqzz!lTHjhp2(k+90Im6`~`iALMEUD^Vh<D9kuXea-&9@IU-Z6Qf;!`Zcz{vBWUq)d<nt|(2j0dPc)o6L}Xo*z;9~u%iZZXMF7%r3M7(ti9gAazLM`8Z$qrp8KHpmj?wN@568P5<Lyl35!mOCg&Vv&E{5mb+h0ov-x>Wv8b06r}J_1Jf-5NQF+3d{URrKL;rH#ip|+eDu_5$K*Mz?(pVdVq{GY0Qb(TqC)3|65ormQJ2kB3n-M5W`V<*+NW1{M}oyIzpZis$g}vfm~pL{tCHy+B0HcC9{sQVK{9#9ho5bqPS`LBDY~DH>Q0`{s$9gwrbfBzOR`uQ)2Tz@C6$=s8XS=DMwhCxdefc-8+C4$3jjGT_0*C>hhN+VH?a9ug*b?-s{N<KW=XT1kw9;WD@jt?dmn!768%=-?;5|v5o8PzHa9xCO}La+*dswS0pcJ6Bt<q27tveuK<!a$YrC#`P9W=g$JQNxPhDZZcLe4m03t7WIWz=>&YnX>t2OAM}Y7lh0T{q$OlLcmdUP7_cOWdKl{kCM7BND<Unx2AK3O%5{0#-*NEzSUzXaz8G|0VI*BT_oR%bNo_$W&&F|VM*Op_{E)}hVs!$&j9Sa>_KF_bDPLX$Rg63XV3aLTiHpik!ZoQtS%dYpYEX<S*y+%;{zpoqTc`Fs2`yMv78eepI*a9X0JvRw8)KK8ApyokE0RR?~M?4x_-NKd;2S<gsm=#hVr?ck-kUdnoT!B7lsUVd|;XwVL@)2Nlk&f^Jr1DpSosf8s$O_`q(p$YsWEE7+C$b?JRCwDv64}hhVN!4z%fHotmx6EM8hm^vI6a-kCeUH+65u3}@H`1!O@6(PQpM}4!~N`4<t;WpW_B@C0kCD+pkf14QOy20bxQr&*)RwPo$W(pKF0QxB$KiK^dSANSncW)sqKAx0tV8NWc=rUomMcthDO+E5a3co*x6^|ZM=ZU-TFoi*+7&{I-&38Ear{1e;cu{AIHWbZz0dMOq=qQ5qX9cxGXQoGu$F3k8Yy;#OeSe(DAPsE36^z=Uc(vH!<DN*4QI~h8>#<mc-r}J8U3LDZpbK9-p<RIs01i6gFzsw6(Lhl_}BIi3UqkY`7ecA5(<*u{N!$#%*7Vd35PTIv+BlO=cUxFYC(=AR4-Zo(_AA3w4eF-!h{&ahg1jJfz|BS*jyUt`4Ppw$FF0xX>}8f=WM97B|ggoSg`H=aC?c&40st2TDOA_q#D+Hb~en>4y`v&1r+<Ic>Voc0qaL2H?G+jcyb8I(HU`p}_(GhFj=gDeQk#h)9;KT`%^IigZmfDB~_cZ6Jt$l3sB68FLHJr;50)YU-a2es0*E`INsR+?rye@@8@dCbaU+cx5f;3)JWNn1=n~&gC0U6Nnd2L2~mB7>danj&Nld_A){)se9a6GU(Uk>WT=Td(HhZAVp+Nwk}W)Gz(^~sPt^?`A&Zus!Q}4b7lf!;jG&Z98gthJSa*DWHlQj&Pf4|uq5wV=sQ0*xRLM(X=r&8_|y+T0DuFk^||{0-z><R-bK->XmKnv!>e+e03rk|$Pf;_1%Ml!YNbW$IpM3kd~}-p0CaZorxb7v2$)4d9a_W7r{~u!Y+`j<vu!b&q%*4mYDe7tnGta7ePM0}JiJxadN!l<Q}|HOTk(#91aj8x7Wv-%MX(8OnUkUA04YqVNoStEcV5_s?9Y)oa3&}M2ur_4)hEkS^(KyP-{63u06$~@Yg4lt*Hof*p6Fp`U(RYITPXfr_nR3uiBL|W9i>V{05`u;f8PA9Rwjv?y8vJ1T9D9B@=n{3=~Vm&mG=anxLVZqG;3!szL{Reg}vEX@DT6=E(8NaOpYpbBxO;6K<fttlMsNQYONs&E1sGbV<MixxQ(LhR?KflAQkEhmi|Wt=2;_YYJre;z{-Upy95k-Z{>#A%8r=#?1bo>QQv}sJ)jZY&CF7hh6%fe|Az&wIvNg$&4^5X;XxW6%pcq%t@;|T(&C?{rBB1&28gJ^4#qdT1rMTz1{>+OCOBrj0W%XmP3Wm8IxzMrl?Bm>CqHS(gVNNZgwocNaveBhq7edx8GXKhU~Rtd{CcRc_=-WC(%kD=nl@5`J9{kJK%3*j{OXfTgU~y0f+MYuq2%}ymX;6}DFDcBp9W);giH~?4k#Hsp(Lytn9Xp<2EF4SG~IE+6)o1TV|gJ_sPu|-Lg7fZZ$@ffCUWZFOmoDbN#TL6sc!Z(js|R7L_P|6CIO(E^9$t#<q4$qHFblQ3;iAM^C3!yHc97jjQ44rv!vsiz6yZNXy7%oeIVgB04CeeffxB*(JXQH5uEwN0mU0p7lo%!C-PhUHTVr;SK~&omdk~u+;ik8I{+>fK5v>W)Tmou8uX2A%M~oST_1pgP_0$>py9e|PYyNABxTrtfHVY^R{N0>+*Xq~AJWc-dwnm*zu6K2BZ}&-wU%8QNf%nrQt{D@_S&4sPGe!62pHDnOjKOR;Lw-OVL!Fh2IF1&;(!fu&%}M7-)BVnCM$@?URoJ3ef~1l+Oli@jqk#k!oe)17TdGofZpyDX79(v%O;%;ulFsrjAj#R)VVC0m)c+k6A+)IY?&Hro{q{>>zrtm*w^2D9PfNw?96&~AXzM#I+17j1PW#1YO)^=Y2zdQqE|q4s^aTac3R*;TJenOnxim!8NqlZ<B`I7fhOxc1vZy!74WpZjudDEr;t+S(wspdA-ttDHa|$Dht;Gp6G5hbngWAKEbijbSw0It84UMc-km+M3$6#jE+0%BYa=aN6#P2hZSygPE1Y_8oN(>E;<;g;NKb?9-thxp8FWIctWg@p92DvRXsISu>TWcVtu}1hi+Jq8Lyk78eVn^R62Kt`Em|EEfIQ=DgwaW2%*7J)$lvt>C&T5_d#*@QSag?ht92GWKN5W=cZo9yG|<`CMu&jwb+9F2NINE5fLH1z?cfdxXFO&;$$Y=uw1cjZc7lq)dP|J|!!XYymTKzNN-qc|QbqQcCKy1A;FCVq-CnSqo~fGA+en!pA0aa%ckQ48V8Bn0OONwN&tN<BahY+7R=01=P~0f6UysOxP3Ojyw!OGC->!UmEhaCc*GcRKw$DYDu%IFIhs4+r0oYeF&2=+QJ>{0scaknr1ZMyV()V8R1aou~7HD=)4!ak;hp~+RU@%9dEnqcpmAMotuj6K7TSG}IJvmoMitr~1Lbssrjg=ZAKOkhW`F##i67`3G<L6z4`-A~&YhIIKwAQ2h2f5FlgdXQh*&_+4woXHY0)R=<p5`{EB*)<j+sDA$_t^cUEjU*pAarfc24R?0v`i`VW3@_6NT^=GAt^IJ7R^dd4?-PH-pc;*YX5s&l*Z3#kg4hbO?2V^UBA*}OFiM%@rbQmJtjW$!$uzs%B>L}sktPPiNs}|L9C`_GaNP~b5v$m!2$^%2Jim2y_rX3jc{o<A&pllk?m4J3k{y5prz32Dee&wcXN2g-KtB=qYYaGWtq{%+I6Gq^iAXCp}4{go#1!xXl(=O#-NT_*t43%E#DYT-G^efWY2EEKK_3@gAynCKf6VTs}i};)|M0;&A0_^&;Ud^4-G4*{HTqe|KQTos*;5=RJSw%XTGxgUb-8Wm1s`ZtdI%p>c+?JWgCz%A+tgl2w~yc*w%p$sJPxJ1VrFxM&wO?DY#bHTc@Msh%mcr+ScTI`V{xbTG`p3R{7vKP=?}tz8LXw05DDQ#)S1t_Qa0n7F|Zf7}ZuGTQe^q#o}A8)s^h0*U`0|*#1#yNZdbTY$Y{{iyqM&{NNHN%iZvRn$Ixdp3K<s%?j66<aB^aSBB@69jocck(Gj0&N=h(-^5MG${rLCOfR+X@3baw2{vQ&{Ur}{2-6VyPHQIK1UU8HN}}NNha~*~`-e}TMRe&9EUTXfVbMRg`5q-R6;&7mPbvMEX;Gygro!|TSKh|N0TV*zr4Aen-{{m#{6+I+lEE%92}3SO^KwfW*U1xfTmC$w)m+imG{Tziju};~&-)-il!puqq{m+0Rua9vi;6I1kTc-T3JO9zy~{X!;3bhfWy@4I8XS1g>4}`aE&JoWS_ES&_HwYsw6Kg8uo5_~6Yvj0#z1Zy!A6K6&O$<}cAls)=^7@N8Oxr4(|p)VIGfbup|n@hA_K4Q!)Lu%=TWae-!QD_D%#pcV`PqJ)h2J_x#EZ!e2A)D$|hQ9HrrXw^1O8w^ue}OJCD}D!Gbk}v8%Xp$i3)Ddv^Fh+x(tbyC3pUe%S}h@ADC2lrs~S;Q`Os8}e2K@Q`xP$`$kdScLpA3#P|6X{J<)WSaR>Qn7urSCHryA<d7ly?|y{*s#W8%hCKab^mIY*bV^;<1lfIPGu#)#73-j<IhH{Gj5rIgn>br(88-8t@qXLgs-Bb#Ad%X!G7wbHuduRi1xi`EI9H+T@UZtM;+iMo&)MTeh|7=x|U^1w=*EC_wEuhljNx(HdLUD3+Z2Er^%y`BAjF3=7RDkqyWBA6EboST9?>}2*I#H?aqtE9!A$c#z;U$%*dl+Y<JDpLtmP7v(m$NfNlB#rkz!vZLQkE^2vA)SUF~KaZC&P9`JXg0()Jf3UA8DIiXq|F;T`?nux5h2vYV28Z}oc9h|h!qDMbh`H80gmtzN5I9Xf3j)yKu`o8u*+4!h%LeF_Mr>4nAc+)+-_p##2;k)|Ph%LrGNNp<m$s-FVkYov;hcj~?)1DR<s)%Gt$DiBgQRO6P+++!U&%G}2Yfc|HDOQ4)W&Pznr*>SIiftun*-w^NWLR|5Y-P6d8c)c-aH{q%7CRGLYQ(h-E!$;bM-mmX546+utwbZ?1f9igxR%7b1|2GPoeTJmHqoOUQC3SZES7wQncX%~4Il3$BoMKQ?Qa=o1sl?o8)5?+!tuPel&LMlFJgyK35WRjnAle>dUG*{rk!h>XulUPOhB(vX$O<;DbkWEAeR+#207^O%+;;>y-r|6WkEnZ;3G86a+(X_d6W?#f^FC&`pwK#A;Esih5NKP)Cd;6O^czaF}Af3l|(Q;dH(um@2W|yIn_bsaH=O07TC8pkvuncS*F#QWJRUc@1bhS(_y=9=^;&86QRvBEL11n=8c+?Vo(1W7>f(bCFa-n{8;V%cSG;aAP3(kM&<-#T6B*4e$dNP#2>?@oVku)z@7{i;izfMKjQa;3&aks{)XHjiSU(BSXsG~fC_D(?WdB$BIbLBBGZae9iKaff6awKnr5-A?Y1#Vr8D7_hYDle=GvuI*c0Bi+}9S31mG>zjPM9ba^#BEkiB@lz`Ak>YH;xm8i$p$b7l{$e7m3=@vn(wrPBB#P=D2<1}bLWbXl0@CtCEeZ5s149%Zv@dbh2_Usg5wPUztPpLVkXhz)2BxI(9;+cbzH$xJ_+a?b#HfcANJ?O4^%hV!+2Y_YTTLsmIx+4RZx&t9>(h|qvX{A)LyWLb;4m`&Yn)yf@srxkA*p=~HN{-NODs%}wfb?0LM9O#zd{5trLLN&9d7>|}^tzHB7GV_1<1s*l9PAMtKCPRp+ogrSN1Rz)z{BDWAm~q8ImGrcscS|5nK)IXgG%18Nm<|JDI;tahZivvQL72HqU4cB9GJh_dSM!G*6|mZSC^y-gCIF=Qw~o!`v0huTBIKDZ$rjGj^@N>UJPgDr+tMrZI}D*H>M=Ov6zG9_rdbM0)LanrVo5c@8aTDVtQbkgUliHLA2xfjHY$cNZxl}qnS*gdzB#S0?Jb@17(Kt1xB}GY(vLd%kh-%WLqQ@SZD=|sZs%o|piLJIS@K}V<kZcv$-D-7zyWIjGGLSIro%@`!3&F+nvWU-j|0cPrz_JnlUPCB!~^Yr9Z$cK4_t<r23$#dG$Plb5)GnxtP!N4X`}c+B3lfaGicaQmOF4jN|oQj$w%`=IBD>XZ)MjG9^E?Y{-=25XjJqrDIBc3$z`3<NisnEhXEtge~j-Js{2h6x4!ww=GRBq_AYgYsn)D3;ZHc}*Ez-78t)9zXJq*5%c%)|U`vED`nn<T6d2JSS}=<7BS>Jf{v@1Gy9~FGvS;LrYA8Lr93SpC<&%W;fOG=wM~R3B0?$P%4+bi}`UU+0oBiv0t~+eClaoS^%e+ygUH|chBCD*tzV=-N!(-*agz5z%==6=}Y5fRofowtcU|P7mF0l94+RB#V@H|aX^x7$3u~g}!uGYpOk^X)epHG+v7AaU)JvfpNBd}<DHURUs2yj(r*{q>}iRX<#$8~)3oCaB4j<PkbIn^9FWdwZ$LC*sHa}KcTbu*m!c#_-9l~jw)(nKmt5Ml|$ieX%1hVh(1I#oZqoAexl1HuFCnY){t^vA&+m~C{f4=7Sn)84W10a>jLf*>(2$L2BR5u#mlr=4Lu_S`+aU<~6-&BIH$TFSbiSG-7{K7$!QMX>~znp)9IO+s8ncuouRjHDTBYm7EhYN35oy3R%s%++v$)vTK#N=~wHw;Ts~3FS+B&yPxMYjtxWY37=_m#`xs=1qFN@`?YXo{O&!X;8$ZK4At>6hW4R6{{X}ThK8Y8e$(Xf7~_ug>F%{(3zuM{y+Z064I>SD#}STg3y?AxrSQ56S}c0sHrIr_7!r@>|3qdJVhvg4(R*M|Ml6-bBJV81hVSD2mw7jrm_@60P-86s0Bk+zVT65xhaL!501_?RUs*XeT7A@;~3Sn7YlaTl~GBiW}_e1^`{QYfH3>Un{W5T0{cCyyDZiQB{KY6>i;L$ZmfVauuHe;zKJ8EkrB6$=iv#q-?5Snnq0t0l;Yk|?#V^GH!96#^Z+G|7CPsDl2?YWPbNukQx1o$`P>vtrT8lp&DwpBdC_ik1MS>;=E8a<xNp<W9v&B4vQpIj7Td+K)1p#hD=3+hyc94v>$+|yvGDH{Ze$UnsjZc<4Zer!Uuy}%kcOBW+eo?v^y_f!t?-B?Eu9I~=?;%?r7pL__JEkhr=WCf8GeDPGU2zdoBp#dhRYlAP>OyCgLWsi0B8|ldgZKUJs@iM$~+yau4!2rIX|v#LQ~&liAgEK8OT*)lQQ#=yf-ZL;!1qkQYT|Em~6j#ze_~P=Cpc`rIS=BQ@=q&w3f|+Z&p?~FP(*i+8`5_ui7e<UR;U*+oCvv4Za)QYP@ZVuZY1_i1@V7pJ%3svH$ZXOyy$7XQ&fSbM7`P4-w(B;J^0#W=}*)3NH7v@|^Un<*0;ltB};AknagMf21!pjZk@L>A?aqxm#OS<|!qj)ux-uU1AU7-UP1sW+jHrTsFiR4!MX34I>a_aFeTDrXfscx?K5I{YVle8eEPj)Fu)Iplw26{AIan`^ZfVF7(tp>Cd?a3nxy>3L1Vbad7(tRpBp#HIWpw+{c(zi}#=ZUr{~0F2s}PcYO+ko9Al!;XKBGR%!T3tT(d+b6sMwK9Rg-2_KcQm`$$X`f0QCGlTo-mf$A_+pDk#G<3;gemWL{j`Z#<Q8Jyy00;3Pl3%{LqKTp%hqHoD-qa)<V#sQ+d=C6ufNX;sdqkA-?TD++MruZ1#Ob+}Q5V)Da{k{6Scr=d!`GoqbTT@JPwvp$i5VuC_<_+SwqyuaoqAC{wtlFRoSZa~*jN|N(PMKGhIzoKbCbX?FwGCL;aa4?&g=zf?dx?W$mU&yV0-dz<{5K1q?H70&a(ULpR$Nv>?p_Md1KP6wh@<_ty+=0>mNigh~jmUS}Mn3Kk8H>tC>`~Vu7h_U-PUo1Hzar@wuexQm(k?T+_;|AuB;N^sj!1XZ4z<>;?6#ywCTKWGoyw=1{~%;OI+NdBVu=G|;lwN$Lysi0bmyIRsIsldDf)bh9o<eqPL(7jAJmufZq|-p)2pcN$q1_Zc^TA9bj8A#OMZOmLOCe{G=z0Ng|n27j{Wo?r^N@?ykEnn;4T1JWwpFr}()iEOy363lZIVKb?wwu(iuh3ZQ}k@6^gvq>9zDak|x8D$1WMXPtVLdbh{zM~9p(hIYvtPNPy0~$$4BLe#`jUn78>IwG*%@|#nf-oODw$tYfRIrBS*%Xag6HKbw(_ntK3L@ek0e;B_4>(i>KXFOoz}+l0bcfOB<Q4{O$k~HKiAjkEoc(ss=YX$ZR!vod`b<C>7PFrN^O*$IND4(3Kt}NfBP{sK+d&pxe_@CS`9_dIvmq`s6Hqf4c9Q3!>H5~)YLzf=+=W*rNg_`tm)sLtNdz<|a5LSE3V&+;Y3KNTbTYA8sCJDF`gNbxkCrm|a%iX>6uq`o5%g#Pj>TE#cT|Se&=y!_I=Vo6ojDmp$Li16EAANsKn+H<TYy7_>AHN0g9pm6VS>h@#AarnmFVLOJv1<(p6Po$d&E9Z;z7gwuO0vPCTg+QVfIIw@5{Ybg9|_!8GwG(V!`F{mJMfjt+VFV;wxo&asp8Mf0~o>?8ONePO-42(=!d@Zuu1;thKZyho?A^)^WE#+RJ7IAqCGVK0UIN^{~*kM8Z)ZZ8!rU_?W_a6u=8Ru>l!3=qjofr^z_dM3$;$@=H4uQ<?<AnNk0XJ`_Xur1&Dj@viB^GS*i~FM-LH>g6PTz`4w4Rkt5noeD%lQD$vap75XcCtiE|W|1*K%X%+-b2t{A7i)fji?+a@YaN&dMW(cxH51_P*kq(6QCoJ4p%Rq9sSHEM<#9l#^TtG+P&~fXjhq(hsVBnUXc%lVuLhkpqvxVA|LXT1?RT_!MA1_#5#S<KGAVj@h>JYbay1)^(?DqFGncG3U#~#X4_ZzchwM_7cy|OID`D`S;@nlp-RYME%I<ZhlU0k;9gZXq+5J)4a%ag6Nd;0YA;Nf({!N!!6y7gMI?ZeOllD)YSaD?pE^Rugr~qi{CU|2Hw!KX*DTFJU7%_mLxx@eiDnaoKr73U_Y9;w0D-))=O6$|=2Nn0k7?PLJhldG2rmn7E!fEA$q-tE-<0R-2S52vwo8PI{xAC3P)ZLn|tWmqz836>#lBCmxsu5{7L;L(jChPwWc@%H1@9<S|Ij(MBNWb+<gZC@VqxuM#c<nRJGccCA(&`(4+zs{=I$CshxkP5_a^iOa*7>Q3DB0eMKM0M~n61V&2#$LUNkMl0xeaMJ&`6?iYwi@Y%O;FfWb60pM33dKhIcv-VI(d?J;8C%9RRJBpl8y0@kUY^BG$Am8oI8?Tv@yRww3XJX$S#LP#}_ZKrDKcCWSvL^FdZSe!xcOr4<;id@c<xWwhoNH<T+sgm~9PzpR36D3fB^yllB~KvZqzZjK<zeHa8kOd%&XLWM!(Ib>@3{ynjkCmz0rKZC_&asrCm*=Q{fg+DS6?E_zV2Z};uku-kcJOmV9SFOG6_eqPeH9iPir}cC$hDOLrf}C0KO5$QA2pRI^t@uRx<e$ClQ!WFS3WKjip$R7>+~psyM#;h{rsS=F6n_xg(a814!uq+;CtbJ-mj<`b^dr~0ZQV`*z{>{XZhvt~WXD(NubWozVa@f&D4j@99oP4ddNPwRIv69i=ptR6lq%zyX&AMMVr&d$#qhq61()o{Yq+jhLVyz+trv%@jc^k(HGzkANQ{I|i}7{`rX}(*RauqloP$d27S#oYVGoxfWMzL$GHGGMqNBWZ;#^Isft3&(a2XMmMfsn6WP^lbyf$%#QwoHQU*V;EWW?00JuF3s?U#z$?gK0z59y+HS!TQu<IV!{z|GDZe_UN-74aPwx3!@DKzNX{Rkzg}`5g8*m#`C3VUtpPJeU!k67_iY*?%u!9*vC$JwTzMh@C)RcyGjxa`&ks_(rdI!n26*$4B`zObC>K;*QM&#t;M?EAvT02Mj~!VKRgb)EQhVpGriqC~pCE_EGWL#&vQ&I8|@T+j>M;VM+N|*RFQApS(r;c8G}-yrLSoU(=@AE%EJ*7KUz)exU@|edstOYS5zF1oU3d`QSTbJ`)H6R8Sk%X}?b<zsZITzd?C9vhH8@)1>y1#IYFfSY(Jr<tU&iX=#`LbL;}o;9#H~VA37n13Ta3(yhW7PFy1Oglk+U-4BSVLYVoIa|{8M#{*h|9?I%7X_$K>355Z=O#bH&eGMUCu{Sb#ZX<)v8yuGa++u`7LiAmNqFXG=0JVRmdef?DoR3=-51D%F=4l|mZgB4m^<n0|L+~%_ZQT7VwLsEuYe-oZsKLS`wO5mkf^0$X;t8NEdmyi-bJpSvnLX@Wg03?+;e}?igdg!RT%A1gnbR{XfAJ#@mF$44sTASEBlp5}5`5~L!O@}(Qfx%$0Xd&yivFuWL^hzYo~D$>WJIE0A5!?%H+=ahPEvTw_3wMn+@Zi)D8Hp64<+`dMnThB9Y)1L!s0*bi!ysU&y0et4t_Xq*Bya*Ru7De-y@7cIz>XxLY)lTsQ0>Z|Au1+-5+Xd8yM0qngp=-$!1Yrycz=NfRd9`E^L0-O}^DUL<7X1g+*nvIM3OF#^BC|_Kp;i_7*U`QJPqaOAl4Lve^!rJ^&L$(M~vi!c>{yjT97X5;~eF)O17c#mbY21zHx4Zi5%jSvqY>4tDMKSVP0FK>7sUE;}=XSUrp%wjJ)Z4hwJ44I_6orX~lwSYZ@fjbVht?9a9Tz;Gd;<NDWlASFgyl*{l-z<b}vmy0M2;VB}~_(U9TYY~xa*kK;x_1}8O`u_Di!+-tE`fvCA;D5Kang0tx=o3h(br(T8<30Q3XHbx@JY&4e;FZm`7*Z|OmCL`<YOAbxfei`q$nbg6mMZ9xj2wDvBSeo&7_EXcF5+9Q=#86!K%jlA>mB{ppV$1hAN;y+_cm933qQPkBX@<=L&nS+zo!M_AQ~KQ5OQj=4QAyVmd5GIQrR2Y1nYfDvGuf<nd|W;{CYc@y(%Q`TWYg?I>=o6D5V@GduOYM+AYEWZX!+Vj#(9H20edx`_D5m-gq2P&{Qwmd#(8<lh!Q4wa@x&&t=VKxdOr9YUJtL=S*FcrBNfNpg~(jT1Gcp$mZO#D?+Siy9zGtM1JP6<Qo`eS({OhXB4j?zaDsOm)1HAD~ftVGl`#;+FT?S-(FAhPxAH$iPdu}NRx3gw&$5JxMhb?+agFAnM41W{2h>c%cNKZQzCh9xaCxb_tj_rMXv}TZxRi?W}A>qg~1yDzLJK$pjVu~pzeqFTKMwGiQ9`Jb}##Lj!TLe&vA+gPkI1P6Z$mn!^bsyM<?tiPk2<u&<0Cd@qk0|>*Y;r3AW(;Qryc_`DJbX?@E*fs0GWZvaKG&7I1EIdRPYxkI~$lVGKZC7#?Z0j#8+Dv-3q{z1tFyk}$`ngs}bbM6p+1EwBU|{-`BRykf!e9xu5Ghh!xGu285Gg3`n<_TGa>Z6AUY)vQD@LHp(v{VZDJTc1mia3rZuR(c1g2GG<pO%B5|AU$KtW(o(ItH2iaMbC*=f~eqM9x_FBt~$#0p%yC5hbW~@Y0Ytn2|HAbzBEg17ajqh>IT(FM2=v{t9DytC|b{AuJia1eCovIv*<x%k__u%j&c2=&Nmk3qn^xC5{w*M9`5A+K19XXOQ+qpM+CLbz{dG$g~+AQlF3hUcFwYk)LzBrfuxczg+>0{X&{O@%f)1I4rqN35$!cN#~B0@%rrLkCd~iQo?V5b<@rUb6JG5CCis3wRVtA<c4Y`>o2-Y$@)X9@img=G0dX`*WVB}vzz~v%(X0?)<jr<E?%+{!6q%fP3yzd!Lyx;*Dz1*cb86=!46lS5Up1s2I_eA}9`%&_<N6fEfNAS`-9C%DBVy^&MzzuYOtS2iLK1^*Ts{ZL(y<&V26z?&s?Zz>r*tRIb&wfAelW`*6^f@%!?`-T^Gw}Y<<y6TRM8ruvrFgMT7)k+*`GQrYUpIYuVLcOFSGYqhcMRaY&5JG9=U|PnOzoY?o9wB;7~$g@*9Kx-V>kD<8Ab)1*9E^KJ#CUtBsJ?ZPM#<nLZTGXToZnGLGsB6ilm4yk8EI#4?;(({51_vKcDQJodVgk}0nYqw@X!Kr$YN;t5lBpfIs-b6m-<0oun!Fe}mYp=dFQPKm+5)QRpq2Gc1BWlt;=&LoGIIpo#0do$*{4C=_M**4di(_4C~e8){AAkG3T`Wq+9ZFykyv}JXA$;+VILCF|bpyTrN8T>KlW`1h3Im>iB&J&Wng<Cu2c2zDfScu+ddK&|aJrBf$v4H!1<JjeP)nG8`uyPH$R5@;C(jZKuZl6RatC<?U*_<yqLR$lEyv)R8t;y-Rizv6~EPC18Qh7>A1dC?m2(4>SG`2nQE9Q4<|94*#&`UW$HRF;R(J8LI!hU~Sd0o<~L9b}lSSVX{)s;4c(ihhAm#hch&y$fz;hk>3W9tkZXB7yKO6FtBOA5;_G{`!HKDX-)D%(n=fp9|~0v{%Wtt`G@SdZ`N=R)CQgA=C=FWN?xQ-aV_&l%xfr|)^jo1~1s35c)1#AR*Xbhw})ChIq$DSR!;xw?^j3(d0=xUq+Lk*o6Rf_#qbS9cqqIWHp%g|xE*(dZc?FtzQ%pyA@#GMCO7U0*(o3-sI>E>Pg4+cX!tAD3&hK`AlUZV#iCQ3ZbPL9P^kgY}gVL%cDMx?qdQ2CTAtOfUqTZ0HgB0vL1?3ap;wh04QJhuHatGkWVY<9wD#X{@?`@-aESM2PfY0HtL>P{RS=_6iMD9RC9zlBkegYrJv{T>2HbO2_*iFS~Px3$2NMnTMAmG~^48PsdB4gD~`@CDGQ$e&=h3T}v?E`3Q7XWTLV#8~uI5Gu<U@<SHhS+mUkS7kWYM=U}w{d3>>tBn+w${2R_J&KmeoyE!T%u|=(}9x!FNPNhgLZY@ff9V0$9&sBT7F0%<W4(EFiM#uo7q9z}Wg;$cM+)|r1QJcYVckyf8__?4F67q2qx~+2;o?~v_=7W(H;V{ujO!7b&Fz%?WCJvpZS}cdn+x?2VR~1>E06O@d#Z-fvKOhQ&-GK!xGK88I3+Z>As2rYb*#>w>)fF6j%1YJli_&8M*(Rq}80x$wcB<wYzZKy_w^y#q1r8{dxgOZnjh?aO>biq57FxI=M0b+0hZK!#fafnX=(!)UL@3vW6<TH|#z=3GMmmu3$2^aACb-ZAsr?*~%fgyxJN5GsM!xqlcBAta><1Jci(W61Mbs=;(~VcqjtkC87bLWB&L7}egM6NbTLVo1D-0=S1Q-SRPj3&WNgRVGCA7PUJ#FYmahgGBn2qNj<eMU&K^$zA<V*jRg|g7n?wf}R^fTrQRg>@d&!sImuuZDveD;UL`I}47Lu|tuS3%lw0mx21z;jK&Kp#EuI<qja?^9(ND~HSJ&c+-LQog{<3_?<kGI?HeZP;@;FdTVsC%sOf=Rgf+%1)i(xB&sy*?M#-(B|w3I4Y4<NwLg9^#AWCpBMRP{8_1G&$C%Hf`-M?&dPDnH=b&s;I$(UCkS$m<d7K!t$GTlxbjn%#0GlIsxK~eE#E}@J?71p7=W@gF}rI%&dnOT-(gOTwUjV?Izr#9gcB^Rs{vJ{4v%L0>*OZRX6b;z_!up3sb#@r=6AxK<=P}o`j9x~{1Y@sg9o-qu+xs5pvh_h8VankVI@O6wg#n__kx68d7A>j-*DzHO2HrzL7au+!|n=2mr1M?kQXaGpZ)M~;JFoaL5Mg3)T=HHh+VeWoC7Kl5M}cVI=1^k8!k0!R7z$G9s#8_?D#46ZY@ag7a@S&IDw}{&EB0srh~ZpSF+o-trZ@9RxFgY&tNgT>=9`Rm;J@qfJD*^sx${=5u`}i_jDu9(%7yyGNUMyPJ%Ob2*8OV3)ny<*T4Xk?XpPG4~VtI{bGzg=9W;+@4zstlmcLymcMu?eVW4k;^=C2PsmkVC9MX!xCnKQS)yoR-6RqXZryQPwcrK;sI~>&Pj5nLLTAF-3>qQU*6pvp%H^yt%uFBnz(u=nsvI>4z0ZK&Kqk2Zy1MCk4GvIx%hTY5{uxsRX`gZj`&`rlx~LuE0Un^i79rbAM*7N+hil5=Mn1?>J!J*p{bC)AgO`lVj9wFtZPsaV<4-wL=D5HF?KlG42Y@j)13~LNZQ<Iuwl6>cA&<&IL^XZ#5Q3E?{UUrR`VswG5G7o){3(;_WEbRdND_#qqU1g`08GH?Et=};(98D>-ltaHkQ89W=tpT{0KFTb2gMZNw)4^5x?KEyXeMVYh;La0KqFdk>0?mcrR6pr0C>k4&@DMkQ!`;EmVzT>X>IWhTOpU+K3g|q559*dVZNaS=ga$}$i^PZ!4bW;1xI;LIf-JDhy!zsw2jpnIA=?2a6s`bf}<hKN_ewq`Mb<o{){pfL`C?mXpahD-sHel?tu8n$cE~+1NMT-R|8Rj3WoPyu)laWhT9G(dVC6Wy1vA18Y+yg-?sk@#xRukMDm5$$l&;;2!VM#-kA5vB{N)9yO6+zZju48#BZXJ*wyA60dlcMez(LxD6y2VI@4Co@g7O@fHnZ|wBLz+7>ccnO4y3USF&AB03cFJfb{H@v&y?HFHEV-9fv7A9CVYb*RLFn=}!o^pS(YZe@ky1hM|Yqz}m$mCrXuU^9{Zy13dM`==*1Nm&$katD140bKPO%BkNCZ2$Mt0_&$F_|6m8Kz?gqjK77rpv7}php~B>o7xI#RAJIs!As%ha?bI)=-odo;k(SW}u1e_CoxyCH&Y!TSD7(&y>GTzOjy+#*P;zhNbf4OvO4-TnjZGOc`g~km4^R=K0vbhDK)PZ<7~CYl3jw{u$W7*~Rs)N~Ll}6p<`XPgGlxkhR~Bb8<7`W&&!+*i)AYkHuX<rh$XO=McN`bpmKmbZ?=z$rpr`ibdSJ!mR2x;w!rom{ckdWfb#>j~WhS(GxP=qH$oit2RIhjHbdRUbYh^-f2w>sjjhJ>&#LG1i-co2u0&^9@%J~9Y)8$1R!q4jt)DOP^vKR)6XYblzy#UL91G+snf@9Xrnd!2WSVg!<m67jL3^+@4s%=Kt@1GlG3wc5-GBvS6Y>^nG6}eCaQPKXtRRdo_y`xF6uN)ElEZ&pSN+feTeeEF=k6iRsOxj2Op>XZaq!-~}+3O$*y_<?sQ$o2VApIdLUxeYd<g`@(evlQF&Wl6t7cq~!l4x3YM&eiOwHsOM4mXX?3;o?a5laLQD}o{}#7_Awhn{`6eUoFhH+f}UntE3GEj8U9M=5v@v5r)FP~-1~BYX7V<v&qvkMQ*su}7NonEUdh7WK#=@aZ0zDrQbuYV2ff89-{GqUX#)Nl5=a3}oYuG5PPZ;xGkhZfQ70I<JS{CY20EK@RKAvS_BpQqO(A1oxYQ95`M1Fi<cczeD!Z5+;;nXh*P~ArgO_$cL2;ZepDbt+P3?#P&UfTzBZ|lBa-sTX-Ez3r?8NDQ_!^Rj3+AEr^0jvOtgxd3}*?xfRYPHAJk<UxJbn#ppql-=q*Xp!Qi@ujiBi+^qy0*HaAgAr==!;hJ^;+m>P}AO{0h2-G|`fYK`X!Ep&2{N&;kB$_jDQw2uZFlh9?hDo!PN#EXZYj1DBLErv9gD{7k&KcUv5=<8CqFDK)v409o-J8zBL-{H6MIs@5Z1t})mBX0sP_0b^s63E>@Mar-VzoI1LN>UsqJ5;Q8ke9un}W6iP%|uaLQTTgg11xfv*bl4CjkO@KgRGp6;H72TMR3m)|)l0jj~m!n2bW49m?2Qvf9UxRuP0HpHwr5+reqU@;7vk-PniM@Q{BHpvZRmXTuoi>@tB~7nP=|{wYzfT~XyZ`?dPEr~emTH=@YG6+FH+y2i|JfwhzYG=3ljG!{jlm?l?0rZn58GV711)Zf7G+nWka5B)m#%1#Dn0AM}hNl-ln3e`(*O0pi+r8Ld2vrvIEq$SPM<G=d--2$D<HN7lMA$N1=F((9VFGiPB?j)}qw{01@+PSo!#NW1$qX0ru_~Z8z5|Mw2lrjU`Qx)+++X9p0?0yyrK&Ms}sXFdv{Mn|+(;m8Qa0tv4L`|>Aw2KJ9*%Or}%S38(u0)Y%+&62<@d>e7pPqRf!$WWPMaXhthw35D_?Sk>MwO<FcwrP~f7jz_qMR`^^X=BE&j9-k0qlwmHz31867n5W2sBymJtRvKSh1=^4jLk4?J0B^-6_7xm|b5G(h?pSr!N95(_Kt7q3IzP)MwpHcSkcICtyU)C(Y>@zn6s!Z7=d@y=_uj&FoiZw70FPJ_{gj+0fEbEGev(1tN=bUHW+djF*z2m#qV_fS3}+{wxE>@<+DMbsYq;u`&&O3c2U9jsgp2p3UP|x+Mx%0Izxg5{&&Y#cG(+YALyLm`owFRK+P9v?>_^5Tj4)ULF#|U>T3;1g-dK0lm~LG$`tfz54+35;+<UB|yC1zFI_IV_<VYymZ1!Y#QLqg~z@I<;Myc%|Iin6Ol9M!Yk=!sl`=6%I}PPV4D{N2&NVc__eLS4Eni_g>ZI`v2)M7WT4v;y>CVo-Bf=@?~~i1N+{BA2m;AYMIVM8(Z4%Hk2s?*<7Sib0AVPt@h)3$(uN~Ya>Rdtuw^pozeiE&=S6LZJE$uW-TPwuwOom%Pu&t2&8)@8q*nuR;i<hpo9gDt#r`6{&Gax4PZS@fr!G}QIqMo!@si4nNb}TSv~s6nJXT8X!gUMu(Ua3IUu70a2uwa{kZ2ICRQ|2cXAYJ)hu^zJxo!G~kINYqlyqO*tVG#R3pEcqxu-Q9(BIw9*SI$HoA00}C7^(3QjI}7RYd6q3)TF%vBh3lhjld7Nzwq`eC$do;(+nIw?+I!9v3ha{9QMB!u2Ffx>1fODglMGsB;Efw+HDwgGbJ$3k89SmX+GPDybV2!BN;0J?A{ngP@69vOX7rPEGCN(K4Ilx1#q%)s`WW;S&~6Q|q>tRXX!n+f|BElb557=s_0~ivFC(gwk|bFZmG(Ch<eCiNyx402m#9ptlDxFudQX(fq<fEVO85X&ob0Ee-$bsa9W0BTX{01b{%5Yzm)LU1O!Iw@MhrRazMFS<Z)YswFYvu@E!Y%*j->HiWRB18ZZ0EYZnk4mF6axd!_(Cmk*Ks8~N=!%oxUve+qbm9o=8qlUd9E5xT7IYZkvwKg+bg%hERroHtcU1}Hv6L_3T)9wDU#CsxnnG98t%J^2QJnJRKKe)D7q%dCjgDc>+cx4N;bauzNGq%yu$@HD7@&5tIZbMw0v*}y@R!l0b$+fVXA7ozQvkk8XWmTQ3j<JR0TZEr)8x`<u60+gep?_@`H+utMpn8^TVXwd2`y6dqA^y&Cjb(tyR{n|V+gEJ|16e0K3d|K+nLoGJ>UgDla3~fN5h}N!zwkOxV-T3^tyeyJzh3VeARAN;(E?P?Pq`yk14Nv`c^AeF@MyG)Z-sf?Gq5bBR@NGqGnl*yH?W#~9bsOU^58al645)St!P(>L!6umFQ=iLvamDO`|OYpoqCQMJ>&@%3&Q^GKr|_c;Bq1jgSuzd-Q)CSku_9W`vXS&O(-$q^@#bz$T(}}#nj?eLO5&`rOzQ20Eai236g1}aW*GQR(fi`hiw%?mKe_-l`M{mBvR}(4s=Uw#R?`Y@fwt8W}#_!7rNz+Y*3(H?OdS@WKaop_*;byCev=)cH)ZrbA(DjJK{h^X!k!Af3_mhc%5}`_mGZO1@y*-1P1*(jTCOl;dImCloDpSwaIOi7nkj&jP-J_AO(yf19E5oObtZv)_a0xExnrtuPmf==csHPTjtk*RRP06wysY0>*iklmL2DJ_*k%yu8T#PNdFvX{A}anE$Xx^sQ*ocX<dltrr<8sh3m$iebIJW4VEFejf&mK-GP8StGz3DWAMkIrSVOz8_Wx41gYrDkZKc4SSN+u<$_l<B6~#hR-GndSB|fO2y5Fv!dL_w48C4<{%X{0D4i^sf%&c0CeNSo&bw5u3!15+0v#K)rj%Ciqha<G^jiJ&&eQ?ea+GJzAG)U`X-ENV)a;YN7poHaO(J44!`*SNJSFnKW@vt_V-(5s32r9?EYtwE8%iVCI>}wEqln##@|7SGK?%nr1`x~<%JRtE3hK}6%p@=ZFsyT4AI1nk##!L4$3-6^iq$ODg5-56+E*aVrEnuGkO~vQKBF|4Y=PcgHhC!z)@T5yG-63R4vq78Lg4iba~-S{9<5Loe%+w&_NH0A-JB0k1fJlHd4;>1-QZl<sh1mFM^}8b0TiHH$!ex!4N+ySh8yer`-o4=(ycxv%oO^5m~2L};&7&H>{34;lRdUM-jR0P@{seTDvOC9jEK-P=?EVKZbsZ00pL&p%{DS!EJP{m8>v?ok_st?mRH8R&f@wJ5!fk=Vc%@>g%gg<yFY|^--VY6#y3Do+_8n_0|{+j$$5PE*7ARYV#d39QOII}j=-tb3wXW9n>m8?O+ssX@C19p;k>R?W#uToPSoqDK8n*z<;MPgA|`*f;{fu#<bo<4H#GKkAQfq1=TQiUEY>!>0S+3oaHu}@ACVQV$+D>Vc`2X>!Hst%GT2m_?9WqY3k5=b%7E&y+yJc2UAO3WQR|13mM0tdgH|+6U3+k5M+RP(PoC7)6MfQ(_P=+!M0Az}KSK*eeo&1|gdLJ|!hamLh@Y!}Iy6|M{us`T90{B|N0^@Iauw7-B7cV4P@^Y_Mw`J+QlT`ll%S(tklGZMczOwpkOtCSfPMz?1F3y*fd$g>+Ct9Iz)7-|_jtOFgKzfJJAi+8UMmLGcIl&-y`!(rV9ZlQc}8NXtx*(Yxp06euLT!bVx7=%v!sr(?m#%uNGp!xuoM$kS`tIo-pV=}<=?|f9rCM)Eb?6^dg<}EZxBQ(>i(CJ9leE0zhbMgP*-N&89~ziao6P7CBesH4YtinM4NTpjL6Iy^nwJ$#I|x{)MCHCws&Ke@NQbEThhFs#$#Mf1&6rD^SVGXE4N702OJ33yP4%Pjm5B=Fmbzt8R_k0i|i12fJjnG%X+Fx1W1aX#Nck1)#o7W#_DvOa{3D2xGZlZj_s8{_aH^LFFDbL>;HZg5~X(4P_Go`iOSZD2Cq1L6Q&0;-NkYO7>jsbEU*n478J?TIj}H?k=)Bq`AP}?<J-WQUo6W<XHOoQD-_%|nVS!6Oc>lA2G#$Q9hSz~tiwUEJ5ymvjGTj;`QfwN;wtH~a$%Ihe(O`yF5HIgCFk+!Q0}+O?A7z388*8MR=`=9RM#p7<uw}JA?3<4TNer3ky>B&J-(YT2~fDGT#24}k^z!3HWnhDgDiq-m3mmMD^#pn1-QmRpimacnry*@LyfnVp%rTfj-ND-d{MaKlm@l-19ymkU=H@LM+$Ew?H!VCVS~`>WhkFy>E)L@Vz~<6QcK$HOl|n6rqZXSfV+-RtZzbrK%M{X^_0U+_Q_M+c21WibO0Eio(RAi+L|;ajHxP+7Z}{7kyhOU7vncY@qB7Ww&djCf~ytb9%gbzOxAX1RL0voRlS?m!%H9aVro^X1?c0~z$?vRQ|ODo8w5a6czl}Y?GxO`7Q>S*z8L@yGtc@h7NRZM9oSMq!Fu-66w#t*IhYbWrp1k%16hSIna;!_HQAt(?tVv56Mv^D?PmQ$t|UHMgJtJeU(Jv0GwdP}suEFj)6c`3<^b)I2cyU&Rvc_%7K?LYXC`@F0Y$?o$|)3)16lWJ9k{-I2_>N|DV<1d^pXQ7U1$x;G$f9ROqtmvhdt|)w9)#5D&10{N~9sVF~}@RarJLbO7di4l<@}2L*Z%KHj+|^@il}HJ*qx{Ebv-*ot($!LkRyA%TGR8l+&imov}h1IkgK@Q$dEx8R628a2$V1Yaj1lidAL)RM?)lR%}A?1-6CctOh=}UBkTkS5PdTpRrxdV3aqV|BhObP(y7WYfGkt%DzB`&la7NB{+N;z9^)w15ez_6)8G`{>>&wI|L9k=)r^Taa=mCI&=jF{ovPrtB#+9hs9&T1w26N=!Ujo=o*geUCqVMNe<4VqL(OYaum){OXE{fvO;O!7&xfvIfj0J<NMlauNTq*&RqP0dO5L0QZK6#_$N1L11Q{%F$Xgux}o}jmdDEW%u*B>Kt~*@Le`|718=(uM{he)!hqrxFeo3oN?OTy+ggtpam-62i29ah9XlIqNatd=gc=PtmX^A5LdnWP@vPQbOw0t523{aD;K{wUNB_Knd(82Uv(}6;;XPW4I#MfXCz@PVE$IN{A2#PJpJH_<aicl*DL$y%i^I2wubE)6BZ}+R6B|Ll{j3N#rp|}9aN%^XrDmYkZqMG-Z&(3+L<7<1I!@Tq&G0pBL#rt`{f*qnO)JpK{0o+apWV*a0TBb~2D)5!)!csI62?>tzoi9#vOxjr<m}*h#sl?bKET!H1zxMZ_mhIK=qckjTRnxhoYkK;xL(LzW&8`sCR2(@N!C1OFhvjtnlpA_*3IZ*kEa-EISZ!qB{AM9i%VRGgKVUjcFNiU&A%eQD>gKU-eQ1Bxv6r{;FSBgg$f9a*dU64v^Ycq;jBAni5yb309CXjag^~}nNJgL=R5n7p51DOxtt<1GLBuUTp={D1IA2SadhL5n~g@S%s^^EArYe67Q3kv1sbely2dB#1uZvaWF$)5YduRvYzk7SH4`(T*pJ2c#NHPg=@~E-1k}=>I!+a!ff<paeqlYJ>9`txD1)9I5G(^-4}?@1-SF>15mM>^ZYz$#d;%53Z1w%%iCo!jA;wf;yfeOD@YiSZWlAIu4c0q|{KJlhBXF>EsT1`gJ{{sqP_k8SzVEDG{w>evog~<}u~pQ~&s0a5SWLHIXXh2;yyor{sUqchAW~|H&oyy|mlJd#Mr>!{=U}zkUkU(HHTqLp=;FR>lrJW@(MwYr(K4n@&HEblhOZ@DpfSFmi4QY`Gi(j0&0b_CMR}sa>!6w$nY>q(hZaJ05R%>s@lClX_4Zb<CWHw2jf#wM=fp0Sb5Y1|4<lkThCye3b6J#1A!;!cOls)TUsdD<QO^t(4dEoVkd0+9C5~oQhnyhELt_hd`!}mUJM3jrL_&{hWXaVzA?z?ZMb66X#@T!BiwrA|kUzCI*`RDpcnDV(sTq5eZMS{YP43U+suV>DcmxwUkDIz6hppkDc>nYt0C9#X1qH^>6vy)=w4}GR)245XoNEChElGlOyyEiYnQ=kKSDAvKb~DpUrsjwS;sI|;n-eE{2+B-Pq)_HqGOKnMCOjgO_>tM9Wu9(0xx57ecE#rFQw&u1Gxqfv`B`v@U4;4)N{kD7f}-)XceqMxWTjNx@d>@%%rY^ZsD*JVSZTXAi%t3@W~&s5MosjS2>$c{`19sAX=*X5VTH0rO`hgV7WW@WA<O%!id_;~ZdWLSYWQ^;&5Qag(2z;XT<mP-&t}Tti-G#c+1)q_C>grH?Tc@;WJBz<y1($=3eAYb<naWIQE=jjY2J+$r04S1B6R?9Q<^ZB^%U_5c9-6M56)3i!8Vw(-&x}j1>TVXDLt+6gE13v&n)n4mLSG0Lp6Q(cZnsz`@k;gAY;uASv0;K^p236z<c7PhavRQIAZEENo68j=D@*d93e*eB1%J0;5UI-FNqTBgWxu5)^&N@i%%OH8@d4FTL1o1jcMzif(%C`A~RZ<g3pSWwGHf}q-dt2#TT5h*_$BD!n*0)ZT@u>$l|TO_<P<%2}Ab^N=C<_Pp?f+l&DwJ1w!`Hq~W|>9JA8WRx#Tjt&EatrbE-adWiwzylf2@1~Nl%yjOcP!;~{^mX0@jd0A=ZdK&|V2{;P~yu<DPFekh+{BXSJpm1{F(D?6dNtwn)*cG8^_yn)%J!mU}gd5q{5}ThbIX+2>ZtIbFR1IFt!(+~^sfZ;)FD$Lv(P55GCcsf3*u;;fvkPC04c2zxqJ>4kF87LMdyu`k=;FS!cQu}K=~aZ1KsJC&dJGvz5CcFe)88LPOk^<Xki@|w9Jc|&%XQZ~s%v7ujEdBHR_x3M(Qf~N+Q)<beyooQ$kY}Hw^+P!S$`RF2{kRy3DB)6i6yaT0)EjVz0{%8$tht}H-Nv*XX6fi1-<$sdxd?|1Dsc&Tj{h7jCjoJDtveDRD*07RARWlBCc`+^WMMZ!rBhASvhsT@z|&LGCn>$GyV>dN+KH@vb7-zzS}1K33`vS5zT!V3^m=5cVUU2B%p33;H19!Y>CpOWr`aO2^phI)BnB$oS8)^oJu*4jJ>DKTLmXr#esfaqWOxDSuirPSE23I0Kwm6kqSXaGUsF;hFhB?UYMwpa?sVs?9faR6V8ypR#MpUOm0uU$@^9qNnM2CI%~p0W7qHs@)|hAKX-t;s%)n5Vmxi`%Fx98tmK~tBSa}7p;LzWV;0^o12Nc-0#W+cd<7^v32{-)v~<=`_HUCQTF`aYT6y(&D-M+wGn#><p7RyUueSQKh1m>cnp|8_-Kc9}c<Qt=fQ?0=uYn|ZTrEJXyV6w@ni~8&k2)$#O{$>*Yy94UUXlNCEv;R<kXCU0vYcpH7Z}qfO4r)<fdX$F@peIrz`I{f#VBUG9iqAt9AWDTP_*WJh>>etR7PMj_iN?M^xjX9D~gQ~pwYj5b181a!R}VT2%{DjS`E?G>K&X^8A;v>W7PnDqNF%Ch-J(VLJ&e4kp*+HUV0!b`>jh)C8@>gZ9la@M2u6^saM2i9a!7i5+J&TNCMN|%7REpz3Yl9s$E8)nJ*tF_Qp9#`N&kO54efo4N&q_jOh|fJEyR72tm>kODf9q%pR!gGbqHX0V>J7BQ@}9i1XOX!{U;$YA^m_@7NQnfc`94er5LL1poj<K-sh8!~jnbQp)6(Y`7plB_f*$9;PZG0ww}e0+0uBkQGtpOP}peH${SBXHI}IZT1@<TZrvRccL?Bo)lj9R1(jZ9U7vA01z|VcJ)3q2ExU3i9LdaOI-rL3llK<;v;1Ie@VsuMsI%?CArxsWG_?SC{*qG!VFXB{zBGTedy$Mv~sshRFn556bfIx)oKt@B2^4&qp?wCCMAg)tXKE%7XE9txo|f3jZL{`{ORbsOZ@qvxbKD3=IrQaGFqXpoZ0>N{5Y3zHFqEHfgMITAjwZ*hFI=FYUn8GiQ$4Zo%@k<u8^re#MB+6)L}C^>1EhTh$nn1NF1Ae_~1GV+r_X=*$|a7h=)AAMkj0?F}|?CY<#r7=keU^hl>v#t<n9JPs%%CS0wFiZnn8d<#XkI#z{dUV$p_q>JF3sJeo(A(4xWaqxK?7BAIBJE-FkcQpenw2#2|X5?M4IJ8GEA*3(&)I7aB)Lh3TY?3kn@`0|3yD=U3hFhP;1W5Y;xWY|D~!Z#*G#o2K6LhBSqA+@UI4iJL6*=VC34b94iK^#U|j=SeEnzS5=L$TV$pTsd=&B5qlj%4LaKMItZ0cnmxf$m7zp4pc+=jBvdB?CQRGyHI|+aAzcHVV^6yzY2zBKpykqh$t+7K|LXu;Jw>t=*}s(wf>}Y|h7FWvKGbKQ<}eq$d;Z7=0ogWwaH(q_r8PLcMY}bNujEqmgIAZ^t|9f~K?D8Q&>LvSx~w^dtFE_gHPA1W64^FIW0OmxCI5;Gi9FAR(2xfkwk!s_K$y(`!yeX*gA5{^oQS%GIE$LND_!eaU2?rVqx_O97J-;vknB|9Ria5cKvKHdgC;Je{My;=>rRgzlvKN4VNK7rnh|8|#a01v_u=-o_rAwAPhvzqV9wMLd)kr$YguaN1#=6s|Q&V$!`?2uYo`-L%KrYLM(a(x1}hbXLOFB*f0TV^y+f-`!%4SF>x*{NT?H3%<{DbNMtJ-((k^K1u7Z;g35B2#JSj0-zz0Uz2BT6v@8AwH(DzHa1_vER4?jH5KuEvUraNq`Bp;>u*glomOiR0(H-9x`n;kjSgGGx;CzPY?q46WNqmjTMp*Vohz(-d3_&^Uhk*aErqK=cHdbJJB8w{VKTx-tEl|gH`diQ$dnn(D<+#QhX@Z`2C#s@qJ)?&^k>3{F&@wh8<~uRk45Hs;ltc^WL;6%l()l^5Kal7>Tfk&xS&8DqmRAmk8_W80}c6Nfk`MIl>y+P`eR|C?G>xzD_a~MzQ!U*Xr8Mw1k@CpF^UM$W2~wiV^L#Z14YhI-SlD<!-#}&;Y&n!>Snm-JM7w?L0+~@7)In`Lg5f)DpyoDIY!JPlA1jXrfRZef%%Sb58u*NrZ5%Odm0V-t*I|$fD*B=>OHcgal(hMk;x9yF2wmUNQILkXP^vGJefzu#qyX&$4IO(lEh-dy5x8WxXy=?%f!eM2+t2J0&y0S?uNpHVzL}7B3)<PtO2TuK%ps!cbBRD7h!-jKmZJafN%lA!h=r?3yDY5+zTn4B>;G!5juF47&H<ONOHXAc*dGF6{$GurZxRWbg*cW-H|63OlA%iL79#m?T9SxU{AR?q$$k;0<l>;tjLsH!PcW`nvwx{$k{@GX~M^y!`wj7$VRWGS;%=(>2}j|aG+#KhR9I^5#@;DfidAKj<ZEF!&N3=JiXC~&~R|DL8NIWqA2rh*I4;!j}MCuAN-9aIZp10QX3LuO*um#rS1s~C_n*C6Gg%X4P;3w<OU7xv0@iho-p~70csis-LVO~QYwmV^BvZ{G3FO8isP9~9B*>i<iO-8V#~=474m{+J)L9Ak*>(_0YMPN=#;R10jqVzf+8I;I0goWhEb19^?20d<?ia?CRk6jsYTQDE|<$?YG|rdB9Wy<78ijm4YDve?keB{$5&&{SDuKV9Q`{FUCoV&qb84{Tvb5}T+}ic$dD_B2NyhsUa+EeXbW>5IB+ITd@z{iD~fyPC`W@i-sBpU%2%(_4n2Y59+-49p4{-)qV&Y((u<PAqV(EwDaPkgj+g8h3<iUN8ncSI`bdq#d*D4)L2ZH@m<mjrzUrsCA*ce=4K=3oBT1~1I7-s6D2gJ-n<S896V$4Ub3l!18HbWua-tbY2lRUS3CfqIE|TO`tAZZ%s3?M>o}zX@Jw-%O1mq&1&g3SFfT9(7G>5DD!CrnidSbjg?16)C4memVe*poL%Ei(y7Fgf`g9RAm2Pz;~@lp+8l!7H;k|*l|Uul2R8u3qhDV{A^Nb0TDdiCj5*0=ZKYq6wp`jpiEw7AZQU1EFZw9)IuJ}rh-(%Mq~q;2Ix>K>=R%US1@vwHO?Bb*izE-#cm<)k;xI=#w@-K)p?)n(gjrKQ-`DeZh1{U@asUi>~Q#cr>y@JeVUrPsQ=KVg&>_uDxC<Bd|r==XY+71tly_ITaKb}3<ejqSYfW0kPNYOB8ZI$@^J)^F@9t<#Bs1sY@qAP`VM19z=a^OGNl5#zh{<jLax+m$D<2><r@-mK$4bmo+HY9n-=A3Bn0Gz{I0F#q&++r!Kcjkoa)CL=0H0-=%U2E>EAiGn6KtjeDJdeg)rW*9FN3S~71{7W2vezpB{Rw=K$0Srhu0D%DxXdvP1z0<3_b;|kJ{#R*n%dhlC{L?nQ^)dBYue}aL=_1KQ-Kd2<;r>Oe>M*N-(S~L7Chu6Sbc{@*a1y$OtQkaNKAZX-vw?~KXM#^yPw8XQQJai;a%DG2o;|0d=Y=$f-OajI#+unUGsFX=NkAIJgpdy<zD=l*JlO@NwN5Intg})uCPf<dH8tBHBF-OjFX)O&E5?_>V;b><eJQ?n!DK-1j16+yulQ1@9;?N8&Rd<%Tj}Fz?`4o*1$axbt#&d{dL^A0OF00g)56(cZ^cqlEHAYIlLn~N^s7ZB8vrOs<4^!BBoYoqBAGxB#2DuuWMm4I$`A#_;4F$$(ivqKm;n(G00009006m-Ebb<B7}SYsjeh^D?wy5n((RGya!`wNHoCvXJIrGt8ZDsUrv^`JDB&}U2J@(3*$_K4o<tt-j%<2Ylo8Byh4=cogKbe$X7c_bD_a4lYiOeZ{tt@&YQdrU(|D{ukX`+w!rgz0qAg+h1)zR#s*u9>4MRG2ncctnh9AJep3Y;nM@(k3vWzVM(i;?mFnyg10_M^dej`+!fm6t<@0`KM{=oR2yDY<JOVVxmGO4k(+k-9de8i3WwAm(xmPQ{Mm^Y#P(3r)8j`&QHDlFp>dG3^{<<NY<nXlAj9s`|ALLg0AN805xbc`n)pnm0%59n6HF6pD^9<kY+3Oz{Hn(_@skHQz}g61vcGPAn4mR?TJ<`$d%m`vciF@6An${0}yO!20|JC>OnZ`Ca)4}^IUPj4D5I*Tq=WGAU>*X3!x#I$eV%7@c5GVRXL9a7uLUh?NW#GW)V2(xRTI*!~7sY5~k>O}(R;c*o`B;=OD4M)wY(1FN0uZM`zS#y7=RFNX&p8zw~_U#?aGx)}_JLO)Mux~#}tRo0lWjhHP^<<l4k~+dYsAUiuZjRG3cj`BlloeF+pyVX@x5}^VcGAx|tKH6{>4U9vaTfL;TI3+v0(Sof&d8i>j7bs<BsA=luwmMP>mOf}-CIV?m(ZVe1^)milktlCjr@cg=k15>DdH@YO!#Z2XK-Umy7LSLr7bN`!3-OwQB1Ji5aFw1uG^{$wU2${hJF53bql&*-Gnq~7eb_r3FK`QS9$IThCBq@#2V)&3A}<(-}}>*B88cO+ACN}3(05vwAIQKFw=>URc4is;4Z${fhr&k-pUILS6;`esRAPl!D^)EoE#gBTKkNJ3Mu|yez75$2xBqySG`yG`>%(S@5es!D4E+ie|c!J^@SW~fJBKFnBI^*7{W|%CJ}46zZL57D>p%fuV_*N5_d`v&mbVP33DSHTIJTpX`iL%4B4!TY5qPYrNU7<W`FCs`Jr+0YjZDC#ky?M*E6r{EzSj<rOLOGp@3L@<3>Kf$9t|5LJC`a^0n5{;2UspOz>Oltz(eG_66LCt2EF(Emb$gM|qY4gfC>OTwhRM>zU`you7t@z~0DuNnTTERCRDp;6+tSf;zQ}J#bgnmnTECrzG?|{9onN^a{NCso@wE+e*r&tSsfCxDn1o@>=w{@nt|Bp^JWUs1}Iif8Z;Pi5F%|1$n2&4A5G)&t6iDs{5STU2gMNfKH0B5f<AVpTS{-vW$~*Pn`&S%)_Mq34Kfy8Cstoji($ZxCUpR1S(#>bf8C2Ka63Kdz8je+n}QbpWye!WN~(zvO(=A-uP4uT#ts9{wg1Jbd!|#!#y5bHksIxo;4I(Gqrr&jJzot9B=4qj6`bri@Xq?%&vDGJ3ZucKaF)aD!wo&O}H&z!nz0$liYzf>-;bu??6}-^ygsSCXO~jjTXS9Q$#KWtP>gaKhsGD`;tW8f5#4I14$%^_%TLnm2x=^8ll&`bA}`M2wTFQ#vSVtFC<>>3NHlK48bhkXyD5TB8)5dDV)G#g^xhFU{N(lI)I9%u9prw2`Z?<Zt{J;QbON*)(gqBVy})7Cjg#-4#v17v~IUBg8R}><lEygS-+RsCGyCEK?ge0OGon=X6I$i6C$PZrKvPJo3MX})=JZoYaLn+GKGXxVD_`YK?q$4z?r2F*37UL4Zj1EUxOdNL>ZB?<6j~4;vZiT-uh4xHUK1Oi(CW`it4o?(hgbO#YbV(@!9`=Hvz0=uG|l7XI`S{GLYHINt^#<z;7dRa!VbgOUiV`1m}f^VyTNpsd|*?q|4?LGi&AJ0fMsi*LF4us!+4>0F*$o4n^_jOSrP`5~xUHKyg!?^Lmmt+VFj`AGEp%s*ATF9PS{wvr3pX{#>)~JrCja#>nuxe*mMv8edh3e+U-L_g<uVRc`L0@eRg<h149efcBz#pJ=2$*q#&WvDur+jtlgmFwDf{nKT0n8lS9i22bV5hJR(_`V-gN4NYccWWPrO_u}{l#~9v!b#zf%G{dVN<$OyM4dDdG;}klXhn&#}M<{kZRZpl$0e9g8%p7fLP2l@A++}*TXC;Lwdk4Nye&mCW38b*$>%0_%C_m>-^a+EZ&-XlO>jRNM=GX3AnGdmW>YBwlC>6o9MU_^rQ9_cmo8u8DUzb1`)Ds?PQ3MVIk1kWqlAl!reIj7~8E>0}*KDjR807C+t_V2wBMnwT>jgoX5TR9>9yaZdVe`Ym;gFD)>t|{;*m!?|sjSE)<`Ze7Hz1;+y0q=9gw(GJC)>p<K@AXhM1-B-#PD+K#E<|?YU?N1`cMErI16ER*s$PnLcm1nCH$#G(5DmlDd$-sy{}?ro77@m{o-emA{S5GDOz!QThU!iv;AeAlbt-EO+X?Boc{M@ZmQtQFE*P}B3C&q%(#eK+N>`(Gt!8sC?Eof(fKd9cFO6XrzB`MjZax<p?gdSz1n4O<7nomv)oz~Vbw$=VT5$y2@JqD#>`Q%WjhDkf6P1G+NXq8RBm`Fv|z5$F2-jHSP}7`4F>F>NB@+x-pEehNZ8TCvoaU-|71(5la%{vZ_ckMLSbb!U4!caVZ6sJ?>y`PbcStJRMI5c-Z<I#A{hvs-XN_8Y>HI~8+98kU2~%xpuG!*Pbu`pNdUu^i%96SvPKR{et4wRMUz4E(;JoVaqE)5q>4QLYKLO{^g~P{vCBC~7ExBuUXpT9)kK7!$BAqvKx>$&7p=dFIE*3+0h?+Y&g_~7FSN1EtpzdDwsin!bLH~O)Jip*B;iu0RST3$J^KD2(F{XBg9h&O&3=4_0iV1H!r;q9iOlOu;(VbwI%zIp{gF=K7N2eoX(C&U)<g<b#vz3prQ(Z+7r{`jIgziZv4Wpahe~j;7~iQ+gv>QzOk0o9t4AAcL_DSWz{U;NDWC)HVWkmYh>+5ZJE>xCsxn<IJisy^(~Rw$$6fJTr#EdaLPjJB>~^cjNqz{^Q(rMaFP%^CJ-z~S2*Aj)2?XMFCh5d#&CoeBTOLa_mgbPNGoR0&5J$No3ziT^mwUu3^4KGE^I3+=>kx_b)Pwo!Oo_-S%K?C3Evi6y8mj$cO%K&pQTEtCr1$zjWIVltDbsJ?p)t5$Z;^>WxJhHm-mfiPxlb^y73<CY%=0#<F3E^wVIgIJ=8k4?)bQYir3Rgd)FF}fJqk=|sKR#0Xe9OhsnFgmUENLq0afRA{D;5JQXV^R<L4lV5{HY;=x)XU7&*ABvjCNc8K})au@5_#{a8=1#xv6%FG;?ZMh>Q8?rhf>!ALhlA7Q7Z0Yu;KZ`|MTFS-`1n0;8N#?aM<AVpxH+Y#4-dymX}!UB8@N`IjOw98wQnrt68MxxUU$Hp-q*_9TTn@aHLgPZ2-6Mzh$E50J*!iC+x?V!6oib2g$YBQO$pCRT$Znog4@{MJ$M8fs+3f)#44^wiZ(o_lVLpD(5#&8tMq7!TtXapt$0F+py>jlNp*b#Zuk2~R=ZMt{E4m&5%?ps^sK;2oN#{0O1&e=P72dIB%>0>{DLW%Q}--->TX*gr}?tl7!7Qa?B7g}UqR^J8-E3V)JMSQfKy^TpN#bo<<@)RTmvGB8)5?e!$gvMB1Ua9YV@soxu&N5meKJmY3%gTg~AuES^>M{0OSgv6`Bhx2Qq3NdC1~J<inuF_s;s<757FXxKO8M4o5cM!wn_hN1N#`!WchD0WFf##?oO}@-sYN6%kB>sw*Nl1-wS$(z!jtsfNbqDES?UhQXsD_yq?r}d+>BAcd_`B{XE`YD-XR@DO^lvCY_^Dd^sp6yNlE({Y3ez3bAo{_^QfU%TVobn(#c0&6tp{gSph~CAJkmfORp=Bl0cg{ve6koLNZz`eTiT<YJjyoy&9oA0wsPt)!jItK-(lXG!F=TAyy?SZcW^hljWb|s`^VoEa;b9Y0bls4wJ=#&*IM5*O#=@2bb_MuCUDYSWX2IJ$D*GT+VOfP?+;j0rnlvtR#MLa+=VH*|XSiz`F1o@PE}qX8O#AD6|N<U|mraruxt7qYI8s(i<pw_tu1ocpHbWuYms#9ySKg6vY_trooKQG9GV>wun^8>VRQ4CxLFq`WaUg5>ybBjGD4tCf>tHGCelIshUc!p(d&kCwyEwN+MzQ5s-fs^Lzv!vNZ*5TVPqU6TEFcEWJ1@GMSgQXr4wCVtwzW&tP7*lPn>UDFuF|!^V?KtUTyH>JAS-GeJf`x{k(+3ax9aU~o;&$La1F9P;Ci?=p8xtkxZ?pFn0F;w;!SOg2lbCmZ1%4u$>>#C$iZ_-Q5ZzllG5$rYckmCCiiynKRgD<ioTi2adWg3Lj*%4yz`gQ21EbVyw`OA`$qE($LISF>iM3a2K^tacv?zWr<xYFx*(VV6L30cZ&-99Ca2w_E7j!U=f`q)0;_3nuhfPTZp`Ec9$X(p>@3bo5CKmET2W3&>+Xnzk&Bi8OvxWxWu{GEUq3$TQ_)&ur&UQ%Ho_7Q3Mx@ayFd9w5B{tu8va5_XqI8qOs4URZpfPG?Ctu+}j@EUyW>GUBeS=3OS|Oxb!9I+%T<W#9os9w|+D5v@%RXxn_jZg$D0`((uF2o8>ixu7al+%v4$u^BsUQ%9#~<X^FcLa@1F_rL=D6`F-A{spi+yCbaPb7KLd{L3VA3It6&Hw1uU*pWj~BAcp-B<Uc-Qu52YzWaem6N#I3G}B=6x=NHkrE7Q|`Z&m@lWX#U>m-)zCctxCS&!5+>Wj{fpg%2S1+HCNWlZm$;zk%?-q5DVL|YNr>6FER(V8a2q%>h<#VbB4ZW*=^N4)}%P~e_uDLxQh+&dXMOJ-(`JJ&e}p!-DVs?aQm1hJU0?(_h0bnF5(QPkIpN!y|!hDJiy8l8r{y+Wq~dctOkxEFn^EJX?(05~>ln`sFZ2sZ;^i^p^l?lq|nT%|h2+P1H^R#L-M-%MeU6eC`g$cAGh0J;D?fkzu1N<`UEJRaog<f{f?c>{P8D`O_K`4(mF^8i&5p}#~0XIIAXlW+3>RpW<zc-jhusfqck{G5g<n~p*5wOU(!uEkS5jcO3+qKzSJ(9kVwc5QgrNhvNKnl8p@Q>q^_lc^FO#<JIHmosklRzndG$40*%3ms0*vW3vHL$4BVk6M3U$Co=iE_X^AK7qSf&eDLF4BT9ef;-vX06an_0U%_EosbtW{WESLMs_9ix4eV8nXAJJ@zPj<ifa_R<_*Bgp54i?ln4-B3MZ;>eeBaze>OXY%emMm%;YFrCsveE57%<o;L6?A#NPDX1<|D>v5?mP7y#w!N@wHrx%hLoDr+f2S}j9+D3LXJQLyE|ydG0%5;DO6Np`U0N4Y)AXkSxIUp1t*J~eXBF?3rgd~G890a?c7KuKv<guMTx3&;UTzh<Pn2OSUEuHD9TOs?sBRtrNz{O{xYnI%f%sIto!|7jvB4n`P1{)nOamfKEF$inVjJEDyY3DpSL{1|YIr8pyy888#!KfMQ#p|7n_VG+TMgwPY_*@<zkdKpov$A=E>RWzFDw&sY4r7i$rnl(_ee4kzCiwIrvsWDCWq{5}18v(Lv8-n&hPC;TSME8)MU^wW;%Jno);3QJloAG^$mP<uGCH2kbJfBYaa~s5<Si>G~UmZL*W!Y7~TjQ@_^_ZPv@cW^ocRFEwwFCf{=&{<)x>!55;u<M*;w?%smF>STOl;iebnYs1tPdQp0gUr{Y;Qc&OowN#T}g?2>|F6b{q*w3#*j_X2cfXn@W!;FMYzk+tp_Kd{=~+XS-1ht(DoLv0Ou?KLG0V_=lPp;h=_mT!Q!HvC-_o8-c&O7if58y8kdjQt*%F;R7tF$$*3PB0Yk|Xpt#NoSjn))EI&V9hFNTBBE`fS8x*71QnQJzA}<fWu|`?r;lUU(15)WyVGVrP2A2u@ohRKf^O98mPYkw!tI`A-K;7TsrvmM<tkewIhdm<|pKP`9MB<nq!*;0KKwFxiM0QCzr^)kylsa6e!;^8Jk_;F?y}TlC>cqtuS{qaD)vPu*Ie21AUE=V-tv3c8^|%#BFQZG0o5@7XeAiK}W5@*GG^;55>47Vq!9s;dJ0Xok?7jNYGP?N6dExMMF+wYcf)>sXt+?NDbkphOBJTJA5^i6k8I8Ll-m89PJ3x9#bz)HGP(=4;BNy{4rj95&Dv*#GX9;fP4{E>N7(7lHpv`ah-Q@h5F?9?@^wZ9la57RE2*~{ATp_*}3)c{f+JJ!%?ccrck?xDNZ_@hnMd42)ZBC5|d5Vl84*<*?7kV9<Ccd63xF;9VB~c|5=SLW5cf8Rv%Dr+$9Gtb<(wY~+#2k)w^0(ig)!q~q7-HuX=dQ!AR~l|BO@5<vc4>boNtCi*Eeb0$<w{5SZZ;3l5AcA)6F&>2APJnnNT9dWLp3*gX-fCYqOp$tbh0$9GB!iU7IsM>;@H+vym|H`@X3zr#23qpowe9MHF<3Pb9PdAuGS?#tBDn=y%tuN*a1LvMe#5=g46H<Pee;o%Z6Z|R<V~b#_9J7^hR!V3{wTOQx&hA5~=8_e)}=0-HB7CEd|KT4ZfOL?$|xUt=Q=n*Uei6MRXg{4ivqOhmE2sRpj?xHwju+<aN@~QYv^~k}6na#mMFmE68Ac*)qnf5H}W5zeBrZ5<3jG1hRQ9SnFXpdWLhF5E+5xpcSUhE%kLltsU4gNL!1lins&lSy~+;|8&j~a}?&6pO>OXIMBJspI_{gYQaHM>2o3b(~d7B%c*WtNZc{}9!sNsf|bC@@xJlG{K#m3jh~tmYp*CxeZx6D4#Grtq_nT-p+B5YP6Xj(h5vuzb%|#i<cDjE><QhW-*?_(BAFMXXNgo_RE&Niysu;i$CB0Ho+84y1(=&}{RXWPs&`Dj4tau^K^=~DypoB)P1|S|_{R#A?A%4)j+Ne7(h3QgL0MB~PjMG;$tAB-Uu*O<W}NkYEWxqN|H9-R1FZNPC|`PhQsA{2mds(~P`HN>+l2hy*JM6&upW&#bw2k6PW>T~`xiMktyH83r*v@W=g{FHUn*AFv1-`;DN?m1r8VqO)tGmmf;k4YueBHSw4Z1WzF0t=D3PaFjQFFX6vK+wl_eO<0_Zu_uPh85T?r$S2IEPaSwu|{&_9hD|KWTZ&n%2Lb_XjMZof7)cCC&f{N@MoR?!E_j5T8mW~Xa-Hp`VZsv4sS?Wi;IvP!NS(`*>?4p`8b%`ESBK7RoeI(+BsXVrxDvbg|0eUVyp2zij~tPJq!We?iN%;qCFM~HQE&g~jSj!At(MEc!8KP@iOU6sIZX?qmo;NPO!waT$j-{FwV!p&}-!&^pD<DVbaUAy&nyW90Pj8i@RbS7X-kg`9czB{@SR{C2+uk%4y4CnXyT{$-vNfs5V3=NV8u(iQ4)gtK;NYRXwMRbg1nAMhm7l+u>vt<<b(UK8m_Sv2hFo_>1h#GHEdLym#q&dN~l}RRB6<?(IU{G~&N3^GH8l$%mk2yy`D%yqnHNEJ^I7%f2q^f`}^rYMIwqOX4^=Xug83}pNglYypn+!<cf$VeWRYt0V&WjwjfQoA_I94BxSQc)5Wyz*0+)q7TQFBuB`h@>Uab$Df*Ths>l^Hn60q+{$kS)OCw}Qh=I?IsAy9YV7sVAdZQSCrdhC!>4kj<~_raqO3xk*PYzX!v;R-A(|p})$kCtUb=3G-R3D6;XXvSh>Vm}GttQ+6SG9sKFWJEJ-^0RS&Yc?E5%7GxT!Ne{)o2mH{dJ13V-5nl}!qn#>v#kh&&va>3R0y3)AN9Kdm(z?A{a<cWomwkQ^tSG?kbSi2x%SP1?8%{7RzJqZ<_b@4T9P;EK_ljf&eze<g>dmPeilU2L>wCWykh*2dE>NYJ-$YK|0Cu<C=Snh?bhQZJX7Um%B8ROYKTr!(lD6crmdtnL81XyG$Sj9+5W7NYxBLy@BkpgK8&n3=O=g;m<{S!fht1!eV*G=Oon2&G(h%t+2%;<4!W~zK@R()El76K+*QB7oyk86}jtP|1-^0%5>^P9MTdnCV;`4(s*;c;~ZuBKAnxf^z0(PVd%~R1K5HeaAu)oBpmZM#bK{N2rz-KffgqnS-vi8Wx*z3ScVE4xn=4nM)39Dg}>2K;+3Rlv%5i6G}$}x;EbGu6J^NU%&qb?v<ykDJqPzIVG&VeG;H6N(xDtFHuz*-u+CUj#)P8e{Hv=#1+*^J?+)d0vm{4t!M)D~vg?WnO@Rum&*h6sF2fypvM^dQgMZyIGF7hXRNqMl%61fu=X9R%y7E=HV1Y}(eO=IAeK?J6e$%rwhKOAo7zVZocRMfE|m+)Y*>a~F4Dg*1TFgVr1CA?-GdaHB0X@t=62QGEsapDGK4wcLV5Fv6}}I5};#Q!2ecI*5KsVhSW1qc0HVxVw+=elG<;t~TH#GO6LZ?HVB~t!09cFG2`nLX1atPp#uW=|pABGC@5X_*6oE`<J6{&JZ1D^Lno4<uQ5Cf0uHQMyeglxnn#80?nIoI1UkrF2vPhrC@<S1uC_&-vQB<S6e9G&d`x{FdL$B0A->uUhQO5>4;GLq13RqKY%~Z8%{$sa0ttbb{hn+pC6(Mo)qYBK?K{?w;LD%?fVycPX5BhUxw}IG2bn@_{$XZ<w%@^VKzj5HER%;=rjjtd4)MDoIYBBJE#s+@xM1AR+lSqJ&}S5v5{6k_rRM4Dcv7IRkSq3eugiuG@asYSXw>r@nVN~+?)>=`6r<scqW3lSJ{)c>RjtO<U#<44Jjv2<)CT<?H%2B5rl}J<)j`k13FBDS*^0GcTw;0!g>5H9B2L@<*@<j;gHcpwbaaz9Z3Qo7IVx=zaBL49w7${yWrIrcZKG8z@iJpI&jdV({Wqz5dymrE5Oq}d~xK@9|vCOk_h5Y4L_0qk0Oi(1mT0Q8E@l*cXJ!j(C!nGi{n)v?rjK7rV7r&KeS@aTt>#x3vTc|Y}ey!3{}-WWQ-=m151a3AhF))MrKi=1EX@92>rv3U!Y&~4;e61maxBL2agQSLM^c9eCc{ha=i8@iDB33k%Y#I=0$g;7@N=HLsi59M+zKd1_Mcs2);c1oa1#PCa^*W7E!YLbo#I<Q>$Jmr&$#QLp;G|UJWj<9?#TuO3PG=m3#oaF5H%_dFvIgc?(c=94Rl(T~rmFB=}@%*JFxXu4Fx+M}CnFlw!m0Sfz{=`te54wKqAg93j|zGNgb4ckqb(#_%kt9_#RgcLA%AI_Y71e}y^4!UtL825zq*wlsuqjx@x!e(T&+PSCs!I&~HGp|zwi=y;O3aC*zy6ikh{Y?@EMX51lwt6jlxvgvIi(Glkej`+p;x|9E26AOf7pM8WzLalHRb0|kL;ktDO<p$&&<v<bS$?`$T2<-zsUP^-`Nk{lhq@@IemS!^SwJXn8)0bFX$44>9yLl@!lNWRoVKo-XK|!m8MLh$gl<-O4=tJT>u;Nh}PZW1V6<g5f5@mY1Qe8YLr#1jc=>1h=^y-X)vX}NWZcFjf8#xm}XRBXrSREfN4!Ln$-6b8FM}0iudvN>jUKbjt;%R%;-M1JW9lU5xAlZD){hj&*8$N!(e~OuwYnlmi5R2?#DDzjRmj;!d*s$b6^5-bj?sYPf=FuC{?$8RTGbk_n75n6h_a^P^654SUNI0*od|OR$w^Yw;Uu!O~`~8yQUX<4QxSzpj{z2Oq12)gk*1$}L2LD0Oes8E4OrbF_i;Q%2grg!=5tUDYJ4hU4__o87R+#@7%O`H_3%E^*l%D(+y*?v!ZXWGK_dN(^gTZGUDME$Su***AOvV6iqH=4ggE*gg7nl89Os4iKnLttu7R6H!OZ<|UsV*bIfGO<#skro0USbp0s|XgJ7RL7Biwr=6^pDe_I$3gDz8%AE(K^p33Pu<+l|9HO5?_+qJI2i5QpHZEgNMMNaD9ySa5UIB4}Deo|8^k$;e_}@ulBR=`KIbPK)n1>!&l4gYG~O89uit!`QVpG2IX`Y341r6`ZAcw71Jy=dKd$X>huP@=jPa3deanckfkD{^k=F;&|wjTdwEee`#%r^q^~=)dJENa#Q9(@3<~{pZB}<vwFT4)7#oo=AnkVh!txZ%ald9LIBpwTv+lj&Dv>R>fi~XMQysmCVjHcvF?t-IQlGg?IcY_#5%F{|@=sQ%e)fRcEua`N2PmzohZL<#S4*J&NF#18!nAs(X6j75DI=$A`4GYic^eO^6g<6AVp1&4oPeW%e9(gkjki$N4XAF>m(X({K*N7fUScjhm%(l6`nIbOisRt8ETW!)OUtJ|L=)jI$+dciJ!`Hu(xbna1+u9z&M`V;i(dz-Dm|d>`eS<|1fJ-*pt>_qrxNsPK3S$>`zGzGW8F(4UW^G|zFkapU5%vFHVz6OWT{|&mFNfE5GLwQJ){vRb}<|Pt6B}HLVz1EP^v68^%pl|1zuDX(xKo&J18R&S#azpF{P$MDAILb072Z4;{ZQ23I?5oSNxZ<Z@Y`eN$;m*JHrIhSAtQ$T`E$Afjrj&N-0i-thPA9UPPe`ymVLeS3e!PLOGYy=L`(;8pz)lJUlV}Ggx$Ricshe2EXFwrV4y=Xi~?hl7H*>YBVjnBS(eO9h}x#>qB}N-}|JCD<*KoFE^v%AzUV+T6nwVeMAsrPYikDcD)LxJdZ_Y2gE2WOGnl2(3)9CNN$JY3(6NOab<nkcA*KyQB<J}Aq~Yb59K}-U%J<85a?e@6Dr7M#p?=4KyJ+?N)8~gNMk1@W(GMXafivbo);ESeVrhCZS1+AheliPHhz+x%~T}tltFD09*eY+b1IO{-R_fV?xkEK_qxyOb5&%c)3W<0JID{Bwfv~lP`%Q1Dg{AVsZCZ6jVJS{9QXKg<%=+7Xoy8US7XVQ+|3)eW#z+s_HodV;|YocE;%&wL&k{iT?F(Xw&NRyjI|2pcc*0Lw5E*wR<^hgCJ04gM?i;+M!-&7Sx-UW301(r6j2p>QeqC8IW`R}@kubbRJ?wzf?}E;%DcBTplpYa3ha_OusDOP*mM|ZGz8aUoVZUE)1~rv0n`)vZ-X&xB=zOB`*uG!!$6l;=bE#`1hSfxmc}2ery}3wDuZR!Ssp%saz06lW)bIixh^gHbS|Rtz^6xH?kZMOvA)GE-VmvOQyvOF_bLuF#hxPZl|%82JGDCqlD(`H5fb}8$7|c%3L<JRQ6@uU73;Em;b}&ak1MI6w8OS=25P3%fD9rqi0arxRdE{Lrn-ESD+-*}{5G1T7E0V6Wsv0ZP`bItyNU4CJMD94kUcvOI=Tw`;rNJ7MKy=CZjHQvGJFUk1IKMM5*`O%4`;kxS~IOCC#MM4%l#_!{gy1u=HoC!!a$xged>Q@#gBm}C1Nq`>s>PxIkrH9D&58G9eNUduk;^tsKn3`*$cekLV;xG5{ld5Z}6%tmrZo5tDQ{|%~5`*NO?vKH`_RhGn2FeDZ(@AaH505I%pW9aXABu%Jt+Lm<VNn5F*m7T=N4oAAy)lYT%>8z4A0lLafgmLl!_cI8_@+{r$@H>>L}mxkj5?$Nft2F(y68i3V}Fl)_cZU1%^5K9uxn(YdoMQaP3aAoE3i8^BS>l1Va78HN%bFSty0A(_}75H%547Z7Zy=Kljf;WV3i#C1|@P-_eEUCOuetPdeXByUZUrGw1B!aT3$d=GBMvWz!$?$Ty89mjQ^ztT&Bjo!HzBo?ew={m;sv58vnn1Q$f7GnQ5z{6F8Y3)eEAR`%FF8ABL)bVg_QR^iCfptq?Z5d^{7oUMRkf)(|h)d)sU<*QV@jddA9MXz&Cbf=0gF-_6x+KBJX9T?mHFJ9vI&ZY%-LRO|OKGOTJui7jbH?h|e{84^Y2y;5FL@|3c0?*uJ1&b3lRr27DY85mH?7&GCeb#A1|6V2)DOr@X$0*#q0E>4H(X&{4!!bRAL&Fn9}N(`H0^eYJoG#!3A(p&fd7^xZmwHev@ryyI1aX<9zxOwnC2B7cIdjI2i;9q)kBd)j#0{{g;*kFQ^3NIlblOzF3>@(mi1nG9hJ(oiA%52pPzaJV_8eK#kF3D#;7s5%VE0wk{{hkiHa0uZk@;UkCN15QYdaJIip@f+&Ii(+T-v<>F}<uMpWpnv~khd)XRwxhvrDQTWHs*1H0BGF_6_Yq6`>n0BkP1!cXHSUqX)fJ-`nR3b*KSqrBo>1g(-P2ihf$w2277ZoEkK6m$)bI@Fi{Na6`E{Q@ih{`-dk84nA4ItLtCVW-HbdO`Cxd498956yaYRV~!#C8{L5as&^cgv`nENWZ_qPzUwX!*cV>HCq7X*p$xBzIslEkkfRij+2`RH6=)1k1{?MnJEUwWi^oJ8pDh7E-{P=_(mb&ghlD;g4DJu7*kLFBykb;!#Kj&m{Jc$l&Gwc)zdlxCr+sbln8B;w|Gir4b8o<dU<xDxVh0qVo6f6Vpuw{<8aTfg{+C6URt2x#qN^7I4v87r8JCiAwYPTjtWZ66QT+H3bN#Aebj0WiGXmmaY|LELeG|TQ>T^PAc|jT5R^VE+gVqG<;kAK##}}bjQgODydZz{O~-Pcv$Sb0GEj)w7$fp=uO!umsJBvN*w)<mYD7e@-oo=B`pmGla@kYhTr{}x34T%#xhX>U(xlC(fOb2XJ~2d4+8lj&?m+}ZfQN1qMEon0v*au9pw~0}f?tk^5+f84s5p+^dWx$NKR7n-71kv>5ES1R7T!p|Lu6-j^!k}$YW)ql_l2_=r}|{SAARIv<sL`r$r`d4Ec4Ko5m(PmcOul*VlB;Y<amv^WumSPyA{PDy3CLIMczS5av#QG)gXuwn%MX;iZ{=L2O;)Tl8+7qamuF@aq8{A6X(*zjBtTrvNRxcbtd=ihlhBzOm6N#Hwtn46lUI;QxdP5We4OssQcXc^W|1wp#`;F(|CLm!bpx*6~Y-k3lKK4+b^4WW89)RBt#DtviB}C#Rp$`b;XNH5x$0mFve%?HQztGH6@Ecjn|Tqb`1TX5^0LP{ZhJ(iagthb_e@Qz0uT)etF!f?PU5v9#ZS{@?ly-eF@5sCl?#7Dm?hws!4>~UDAiqmHbG1q}OC?1hs*m+r!hRPXFu$jci5$$Tg`_#;ZTA&W|YZ&PnbE(%I;N=9^L(xuPaaqo{Mf#bj2(xO`(WT+|~QU)9K>X^0mw?}B3$fVFg5j6PAvVq;gu-=$#1xW814qcXsM1dyB<a;%bezo*-rKi?;qFB29y>I209@eK$`ncFDfELk$jqEtgR%q2d>ccFW<oN2m25%_RA%&1;k_vwx-=?98kcgJy+ac#Bv8X4e<+CR>sQRd=h6Z>xt2|<@YfJXn*<W(!!T1UnFVbR-zNR^A#&64v%RhciQ^YWngrzrCSQ1c@W>;|IT#<@<Rp_Z=M`qyd5DnT-=u!!w@8ama&4Qqp8aZec_a-Igbi;>((lo)>BT%~?`rKqg7!}MD4!^XNj)5~AV<Q!Vi1A}Gbqbq$4yAR2T=5-5{4{Oo9L&SnEaWAIZr|2iy9<Z)s1r(f(A)JIH5V<{wS&0mUqYxKN-KTT`;zkl+=^=ulfn`?Od>qfZAKGX_PU{T2P}i!q7=)C|yFkxv4BNa0HJuQ|#v>Y9vx7%{F)n_^sI9o)*0DH0*5;XQl#lzsOvC`S5Y;D(+SXePgaLZvZ#(;}EaAhJSF0V%k+h?7qzqCKNOZD@Js{v9%FU(~UI6mXSINPb*Fq}-&yEb~7BIS!5@HB3fsI~rxB%B9WDSc8?#q}(EKp1Ty`r720KYR49Q)1VB{0#4lrasB$~NH*t0;_3aODMA0hqhUtg=-(>|f7vj$-8r{B++W^r4+{Q|Im~n7YG@ll=J_SFEmul2F@58o=g92Tcy{u@<-s3le-0bjZrI3QgX<oJ8mz-l3u!{8i3|wpt*DqT0{4c+^05zU0H4kzHSEM}jDoA;@f~6zSs<4p|kYaJY4{&MvW`xt-BG4ko~bY?3kxNH`KVb<VXR3#N%#qL~1l+%SS)I=~_PUM__|HS6J(K{$}8gW{AlXQvd6OJ77WQM*bse3yZL&fc%SzK@L>{%zSa^U9DX6>`3(a2HueJ<_?X^}OhL7TxeXBFL>`t+e5^SY%Jgy)=cp$i>vw+fBzz_OGEuKEwi5ZgapLIT;qRV*yTt)d`Z)ZPQi~xQi{tU=HN`0U?M#ddP(KyK`MszLlWE<0>H!lrUI@ji`QA!XakIo=c4A3BqRkeM#|(#geNR*7YLRK*FdLpHQqZutdBA(wg_`4QKyC^X|(8(rt;mxFe(6kut0Mg%zBT9v8lIj6io{OxUZPGPyUfjVwgnWDMqzw<(Z=Lr)?_cW{ji2(mUej7$A)Lg<w=NDH0z)RALuGmjE^6gB{KjQn&)K4px)dDFv-4HTA>sG?;_4&;!$9xt<yj6UDghq_9qvB&@cz+V1tLM=CX?CIRB2+kM512KmrpCv9rIEkyawoq5072o7!@=`hi>o=|1iC)imhp5=f`=us3FVgfhNYcSum3svY!tJPtZynmn3uxT63Tx`IGG9If4W84Z=Y(m(UXix<t?oE{I&9Ci(>#=e)+a_sUSQwLU#K;5>;Nnz+LdKz7W1~qz&<{vqvB$zm6(f4YkJ^sl?Ej;JUBGsxV!bJZopp`MT0^jP6vghXzXAC`gz<ID8N$A1B1I86pl7wnc6n4W=r|5;8lrdwnmC1Wp`EZOnO-aL0C2gTxJ1Y0a*bwWVx=BNOQB(ZKc1lwR-j1x7<db<LvYeM}@~T@wa_9HBzl~THk8rxLZFvx2jc+Hg5yQqQTB_Twf#W(fN<5V;TyDFd>Y4Xj0BcVkxb-^X}WO-{~DpwP~?vpvU9cctG8Iy(3K0sD|JEeeM58)Th5!C~P>H2g#+OkK}2C^~}z1zWGS5Yd(@{G0uH98;}8lr_<qVxXwnyc^Wz!j>8~v4agzkfYqTJ&GjkjC~2Qv)Zqb9N~|1o{bis6hh3>F8)#BKWtM!O#OJx8Yu2=9P^dRu6*9-l3m6Q-Cxiigbd5p9=VRd<j2v!m$S^fpnYvR95FsL6u7E&v7U@VH=<#E1-deTIQUnh4@q7I>>(@6twd<!_pY>X+X%$;4Jlyr$^vz<s(d|;dFmNt5q`|N7PA&fU;>lzz+&E=r?kfg6%uE8r)AIBHp6JyX;0k5*)w!g>sv>p-VBLx<RgxI#WMX#5XdjyhbiF#BM<-}rd5Z=A6Z?u6XjS6k3by*;6v&bcCwj*26LF|AI$AviV9%e#{-9(JmgB5?o=3Wx1)-InQ<Hc)d7n->Yx`NYTCFJA!!+U;Wf4iKMGhb`d1@$;tB$?GQXQWdVI>BU;pAx|PpeL=x(9|Y$Dp+V86dE7=3;S3%1rqq43Hzq(BM$8`<OPG82fUEm2UDaIyz~QDh`S1feN$%Im+Zwu=Fc&o)>3DM6saQ*%p^(6O!3`NyJhNxHi~o`3??+H2>V%|H`o*&mE2Ye)hAJUOFqr^PM(ywmIKc*R(pV|E5-3?|f}Or)igpM&0)IKWv@iO0Bnf*H$_;is9(||7xe@xKQX;j&I)aq}F2bj684izLMU1(Y0Q&eOvwia&$U}H#_+4tPOYjZG@>~TDQv4>c(-Z_8RF@j+<4Z4cE^9ixE*vUz;D@g|O<N)I*x$g&|qBP#+8RHRKF^`T3w*lv$$BL_$DD(*qJjL|P;SM1qL&=VU9T%B=D@y}G1ytX{pdmxg1|CysHp<8I&XZ(x&bQduEI%%d?$r4qI%1zs2!(p|FWooDavFQz`1kp>6q>hIZ=<7!|B7&sH;g-*33tz~no*b`hm<s^$2%c)Yf65nx7jOB{mWUgQ^%e=yJ%HO^Us>OO$a%?ZQ=JSW8`)-VOepk0i?{C`AN$W=O_E;5F9hXV=li-voDjKm&NvS&3@guy1mE<YskJE(20f}L@2wof=&TjRy+SAAy8WQ{@e|&WpVSHGbKrA6mCu(G2xf?a;;;ujC)336>opqbizR*I8+a1CSe)M*X_&<9JCHAFobW=`<=TFz7?fL%Flq027G6;fh@|A9jO(+!$DXpTd*z-Kkra(5^YmC^SWa3z6!aUCl88ByHq-qPoJn<9&j1?)GI%kZmN_8Kfi1J?00QCndl}$EsCP5Tw)zOilI>rl=Dn+|bL6c93kP)9KK@*3U7~j{Bi4^sR6iHAEKtjUFcru>8IG#*j9!`dZNs#B_Tzze9Y(Ob7DX5^(Xh{$X)folqT!{xJd9PQujW=1b#B_d@u3fTbk-pOA5LWJp<<GWStM%WNPDy+ICO1~@>v}BnVvM=K`~Dc*Em}FuWxM#i865}q>CbyXbzC4Tw_@$A8x^~=2#B1o%wu%9H)IKxHuA<QmsT;lQv~`0H#RmVF~cTMj=mTX0Rhn=dFm;UVa9-|6cq+GVtb}9uf91gvM3{yk&%&887KMC>V_+Ud-KW5G&mx(GILU6Ij5wP8e#i3mF;<yI2~$@-(kfw#)Jfx?|GhgWmnH?SY<+jP7kA%%sZWG=Q55&lPOghgvtjNG~ZEvA~=h!RkufeldoeciBdU_>Zs&)TfW&q0ss?Y7$6#v2SgHyI8U=QOMb-SNsq@-<D)n!78FBL2xMr;I71jfWM*b$XwZNFK(;|Is?zv6WHQJUxPw>sD5`&(JyELLQhO@u7+w982n@~I=vu7E)F`7X+G!L25s_O+ZT6!$2ir-XnZtf>pKFr6#z&-YD^HmT#|wHwGrVTAiN<)O{tF&Jc72W=*tGfC=8M`%6~E>x=Tsn4AA9iT@$`&TkqNNcaVMDPn~=b6B=^Ikvelo$Ev5}5?9!f?l5RKAtVWgyRsChPC)}U!<&7BOGI*x+)iT^k1M_2PAnXL<MI4f)OirqJICxT?KIla+>uqhrd`FYIU+UzVC*Z{ffJ=i?=zIEQ_u)TTl&HWFBN71cP#i&DS1ptmEZ}Skw}Mb#6Pof5wRi5g;uLp7opi8#sJMjjP&BMr`{*8$aTMWI{nVNp&j@lVLUj@in`ZRp4o*4}osbSu-G6pb6Gueu3ZAgH%TD9-QHl|zZJ;bPv8u9Xp_CI9dWD%8&6MpI%<=ncM>@%#ZQ)V-8G_(=Qp#Uagr%e^M?dK^Dz28rkIXIapU*|fw*wRHsoHs)&JE0@Es44OMAsOJId}vF#+W%<4ze+o<lZg{IOJW8B=e}~=n==SSoqKeHP2ayhSJyTL%4*Nh=rCE0h5rS){tneu7G=;n4!sEgV|YZ4q^x;SA}C)+wm`TqS_x(ohxp>f}Wub8IA4;!Osa=3r$TTLq-Nm*=9cVOn~>c0dy_~mf>wtb{uE#6G#t?Yy{yY9}W@)_(tn=Af+5h*dx(+C2L6sl=m=4Bisu^ngmT5B$9^Sf{qs#yrXiYksCQirdk!`Cq(bRjWfvtgvRfVY%Dri^4LX8WxZ9qw5<=sTVlh9r(Gnq1FA9E^f!OV-=s`XF>m;TK(zANlkYGl(!*R+qeQbrCN$7(m^~eXMJN8A>#j-WpTMOZeuKXvlHQ3VyDadLNjN1qvM7j0T7ca<`<JBMI+alD1-H65E@M0`7`EXsfct;A?_Sv9?zYVhm8fO}0L`4m<aB<QIRz33InZ<UvlkN=FBCm-@~~=ERoWd~7d$i!at}xMf29jlK`nH3vdKhloV#blb=M?%!q$?jUxVr>6}!9S7L#TAY0!QU@~!WgAHCo5K1M_qEKZ$#!nhenZ?i&2pk<bZuNFKg9{5RstEDoH1P0YUjx2IAN1e<X(9<2HV9%i%Rt}iC3<GTF%|{6=7oId4w35rTt6Z;^H<DRJ+R)7^n<}fb=3O+B7M6RJcmNt&flpk)nJz&cAY$ttJOb&`0JwzCUTw<6yb;?4npc2c22GAaRpk0>X@8~|xyGJ~e|LAb%K{wl45N)x*yMJ!m3Hi}Cbp-qDSiQYc-fh;#SGA3PBq&qa7EieU-N@9AC&ik>Cw+TQMObPPtG0|;U84JU_frL?aqJaQlmmC+h|WumWe_qwXxpVpcjTR6+?=?6-}UX^~|MUY$C_%^&O4p^s1THvWl?g$Y^w`Api4He#Z*ps-hW!kcoPDeXO|eP2`H}!!r|o9LD!PSE1avJLeQMTeJRGRz!r!>BS>(Q8BpNV3s?@*_f8lVUiq%oY$5^4&uwWMVntckanIxhZBt}P|TpB9$6|s?>oh+sI6Yff;czX>Yp@be6FSl7=BtVB&9vf?NQ>G)moJi_@5Zd@1HO)-8zp6{#9BNW=I<ky;hD9h6v6zg{<}7KCmw5!)o31TeL1nFPFdrGy3=xFwNhcXv^G#r@B*(Y*Y|fS}jP9aEs*N)y@mDMWrwNFrmm4u#7J1(+P65OlCbj!<%ot-05&UEsIFi_H?Vu1!1m}xS42LRwCvrNm}w}-bMfnwZk_`)4{&Myy4yh2Zitvf7V8JpPkM42l1sTq}~?X`;2(xlIh;}Sr=i1zB;=OULc1tCl_;1oK`-Ad#RfUW;r>~B<Nf=O^fQ7D8&%1h(3SU$Zt?%^CSI+@xy^YjtYbNE`dZ9Ak0Aj{`FxXKmxtWtwsZ5@4(mv?f&_$sl9eL4$s#9!iqeBn=yEyy)2I1Ou3`#dEG_IYTMntt~kU8XKeYNNd<SK_wXm)Q3e<E%R_HtBYO{?<v_)I7w9d%iLVX>+DMOve>+@BQVrTrUnv?)3U72>QeDMqx80T(VS<2uCJZF%ZI_oNaLF|Rcr&hyk^j6z(~2p*kbs(sK@n*T8^KUM$sM8x6{rdUL{6llnG85QAuSusf|PmEG;J)Hd@_oK#_KjAXEE5NC~6TV!ro`w#XvxE-zZt)H#vsE-W~#j;hBCr|I4u5xuU|BKhrRJPV;Z|I;9_T=J5zki-;G&FSP6$*dDk{r>YcoxY;y~ORM<2Vw$81xL==`;?U^bfPIm$O|llGwym_@&hwJ$YK*y#MiaUUnm?=C5nzcDq$*)~Ah7KY_=tglloNGv5K;t>$n>wkirK^rPrFx@-|$gA;(88Ap9Iw=O{sN_2F|Z>xSXLZaUWT>>bK8x1E`RbS!bmB!KYU9mGJL%7*DK`#Vc@mLr|1mRP>NV>f&%45N^B%go1%Of90;@tW9$KE<s8*)A-VB4&9RVqia$&3U~|TZLnW@=&ghKiZq5S@Vy2C^6*ULc~Xwig33t<A$L6PkqDWaPh>RT#OlG8G%wc^9=$v93>u<w<yg|m+&b+krmTtjD%Lv+DcmJNQ6o^(tkj@@7Jo`M;bQLIn%WLfD7HY;QZV*96(iN9+x|(wi7)0_sOfV3^Zx9ys<3RjzlY+FC@%(V7Dor#Wj<WcU`Ikitg&sqN`RhV+Vj6nJGm$bns&e0gD3BUYwMXI4j+eG{_L#Rj`9ox7aScwd~Maag1E=fankk>+jpJ^n-o3wQik9wVhuH8-_wlxAHB05A?ZnDQIuFG@Q{wv$Ps^`eQ<9#saW5YNEyrpMa6l582hE-xo+8nbk_RS{T$(+6@G)!$tC}bu+2(Zp(B?eR#E(F$H0t9*VD7=U!=MIy8ml^Hy^w#5WGc_%fVQMnrCl?H&@SBB4x}?NF0>uhjb=<yuV^m7{YePutO*WnAG`s;oJ##>0C?stt#_8^4tVTL{|Cj;)IMxw=I}_fTl{qBJq~-yuH#8&DIfovko0=Uy%&6>bKj6J`;@u;b#G&Q_$6Be<JrMiRDJAyj?}iM3m1GI~mL;<!P5XOUQU7ys-URjGJrkO#(ze^|IXv{~uvrdMe_HmZA*ZuqJ_1an`A=^3~Y(af7_1l;`-F5gYNynyre%aI_u2kdilpb_qwy@`EsqZU)IzHnZ?dU5lAm96Kdo=k{4}mfsfg%tSMPlG;#<EA$)%s!T^H)ynipT07i9Z2<g0M$r(-$;w@VkXqt(_9(qJ`<71_w)`tJZzbN24jSBhG@Ei6{kp&6r$LRgQHTSC!a$Z$m++}&(ulE076E9=#qqQXPGR^*9yyr1Q&S|q>8_8>=MKG4j6v8_iWanMk6BW6XKMW|Avo%({0-y^bxb{61&uprv3bWX>bp5%V^ea6lw+cV=mK=8gu)wSlLs&$E;S#G2Bn`N)_9)UB(zaH%Axftr_h~|MgL}{A?R<!kR%o{cc`i-S7)(DA>}JK(%{ocBxl9p)_+$;+0}t7zo8Bufs++L2e_^zc#Tw_<Uh1;Q|>XNuA#(nm3QoA^hd|ANV1)>RKftD9i$8)Tf-I>+RU@7>>&oqj{6*7&2T|$x?>hJn?w*1=9V*7#X?{QPIgOg1#1TlMMVAsR!1L)Q3mk@lK=1M^1%j@A~P>Exy@A95xUy&5Z3$Q4^1Ck&qZMJ(@AkTon3Ga)e_foRvK1~50scG^}+R9Z$b9e5<@(SLpbzhwd8GQoa@a+(K_e0f@t+D`~5+9s^vY{2lT);R-lcxu;0%T$3{CYVyUQ_FLKCn4NEpH(&sMw!<yb%)H$s`BNpKAFF4f$c@Yuh`UPMD4d7RVDJ^n9gdQKtaSr>ov+FXE<B9{68Dj&^Z-du33Q+CY++1C{8}g(<2z&T2UYCln188%EG&Q<7#|t2-g2z^G0ZRP@jFSvhAjBC47GV4+LR`7>d{+S79fOp_V~hC0Lp>-L4&Y!;n{D-{^~1;&b~m^#-j*oA8*mU7)taVMNJntTV#Po@sfK=A&V;R=zSkE!7xr}aOvn}?A5T})zH0f)En*rzBYj6$*N5$^?Z}hK{Y)!XCUD<7fZD4$8O{m=szs+@?Pb~0@S$vRhBS8r(uEK74OY;AtwGEeBCpesc*VNno6>QBU1c8O0C{^KJE}QHwM$il?hWQkvg(sZLRW3gSC=SqOtOkpF(J7=NRqK5=LtzN+b`B3YuCP741CVx=?p|W(<Mfr#qTC2NoX4g>$|iKVt;jU4iG1IW}YH2X33EuP*9Wmcuk%RU4`~9n(<WU{Gkc4kL3VABTPr#;7F{}B02fz8Km^6(Yz_;7^uJY;3krCUWLQXr=ZK_Mz|rc!dTnDV1FBWAT^*Du+`Ci5fXu328;pm>kfewQ%k6%a9~IiiytoFUeM-Q`r)#IyIDm-eB1@&Nn+;O_>ZobaYPtv8`J7>ezd(HzQrQ5f9(`KTdDcbjU69tg7}O2h%Aa(%EiJrg}Flgs9y#r2222dW+Bv%a(M<5oly32GKHxqpUudKd<4}ZjSMQ~)mmuYHe>WM@2>jC53p_l%tE`>@@C2JH<k0S4gs50?Ezo9O-4}OX1|=r(YKT?J0hjGpq890=NFB~Ws?dOSj`EBmReC+J$V@n$Q#9|S!s7Z?c9kgaL_=XFl<|-IdyKqbp9diH;egvqo66Dsjt`QBum8Fy2=i>f07nf^cPulI~dPPM-*n+_Kbr0wzY{~Sl0(J=9&mJE$Bq~T6johe5Sh57d!eHD~vBlX?11CzX_zq5EW1X<zzNlKuHw_Z^|{d84*MFs=ZD^QIxVjC<afwONT^C!{8&7cUQXLxARfyP0cU_%|PMwqHjHj{D+#p?phXH&Od1+@j?8e!=4W3C!^9Lf$mDfZQrWBbuO~z7<_f!Zy~Z7@ZaOPgl5SR=OxZtzG|zw)9j3Qto%0U<?`Xi`-^!}9oymOk)OCtt%By~b8siPWk1_H*AbjW&F(Q>u9sDCeCUM|lmz0)W(b=80@|P7@+sqz8KRd;9=N0%YyfF`S>O?w5sHl}WWwmdywrzdHy=vj0q_+s`~~N+h!Sp-jKSgq&Z)wtE6kR}AVFdSDCEK!N`xf^pSu?{qS}Z4@HoP(T8F*_M76+Ph_`@EZHyU$_<?7Xu&?-x@mziyY2_X(dA6sKcEiI%kFzvbARk8<!-Nd9$bhr<ED#GSw>s_Z^YBQqFB^<t$4y7Bk8j-z{%`kVfo3bv9H?A_BNI9UD!lz(K$Wvn075s$ix}1%P=_;|03MEeY6|w)op!#>B-qEAGN-R<Juzu;60sRgIg*|WFuSX`hzVnUcW>`mSVzk5yImQLW)mHtRvIi(FYrBw4PnE_fW5phBi-;zs2;HDMBx;&FfQ@@riRsKTINz<Kz)yLd)Y%QX-amMu*<c@FAARmp-<e8p4Uv;e?}Qw^z`vb^#BHbygv&FVzV5Ckl|ilNV@@?a@^A~zGe~<%^f$LV90=>j|JAFWKLy75p`nNhL^TWsdM+B3@2#lL8{C&bB4SpXRI#538i%gZSJ~+uJ>j_>Y}hgB<yX&e1F<V85%~n(;(IqDtPrz1_o^PLi5%!+?nqkFw_E942+bYahrSxLHGr|Z>S4bC@7Wck~<L?ui`?0!lp`*nh<j}RI;pA6b(r16kx-l*b})a`RZS2t!RNMDvF*H+t$Oml-X+`UV?<ra8TXiz?g$5O89?TZXW);m~_gzV&$Z{xp_u;9?$p^G)`5fVjzg3@*wsfVoJt`mon`fT6(HgoKm^7QVa9c?I`_kaAcgz7po243)5cMERgyEgEq0R;tPqTfHJ{qYa~>>1`?-ipV5t<b`2Hr#9LmCPI2V?bT1qfe=|$*v%ta7sReFxIu1w^Sep!$t`u}v1Le0B`X{sNiC@d?9J+U^wEb0?4Ja?$tiSE$O-JoVKo(5WcPsnmVM8Mq|0Ko;?wl}HcQkVrMU^276H3nnQ(_3ZTpshW35tVC$%-Ux2gbj%XYrtDa2RLDKMiH)I0S;jKT`YqVsIlSrw9n5EpC)8d4*<#w+;EpUBt<eltk#y`9x<cX<=k@+@FJ7z+i;|2z~+($}cC51#Ry*DJfw%+ArJD>%dekG65xu^z*6t*#%PDOW)op8n;z_ZnLtbVUNyDbSF@%n{mLQ?D^k5<s<N-)v?c5`S`P<*xfe}Xbkvhlr*mhe?QkdM|UHq)5L4_>KKbvBxe*!lwq~#A?6hTNQczcE%p91f!b?|yq}P1>?g!3rqO=TQ+~Hw<lL6i_kh(oN8cJ>ts~U=`~>fN#GD+!iQHlGpFZhQxj#@5ap*AS$pLybpzQQ|_%}mip#A1=!I&v=lcv?IN?f+D;ERhK<EtMCFm-@lU_gpYHFHLTvJ+30@q-;mjt~(eyvTe-u6JA^0us9lDy?5^vO>SjTX!SfDV{`nE{nKgf}pVONa_w{!)+sSW@B3`VpO=Mn?2~~WBT|KD)$rZet!i8t27LopqdO#xptjy#s0B2S{VW)$2vO<_d9sWGmMo(q{-7P%vo;}-Q+x~iJ{5^S2{qdNI=@vpKbUSfkiL;x~=ZmZ)1P~A^;%~{OE6A81Kpx_EW9`iMGT^zV$9|L5VC7<e8q+*dh-*ss2J10G@p>2+Ti(Ne%}d0kPgGfwn)x;`Mm)pSrwFo>2E+g9F~}?mgAa0o8Pqc5XuxcYb7c4(K;`^*z6{;~;^5Y^O?5^~LaHtBKs~x}r0$CR3=b4--HF5ecNNL?i&3MI@-}aMy}R&<#LGkN~kskbt|L#?C<?EnZi(kU8|rFa}Akq%cVGn5m>B1IiY%9J9_zY211s84AflxFQQ)KN1$q<k-YGpb~UKScbDYfF_n8J#Ht_hL%_{QS-&1WzMN00vaDh<>-p6@^`d1riU!yM<Ch$`=j=583xLDx^wQM1XuxjxnsN%Tzy7D22s1CrEnPG<tJOm-2`-Ya-ux~?>X(exBVI&O6LHL6}96lO0wFJ*eco?OjP9kOMxum_O2VaiJw4y;C1eY-)SA&@5;_O-P+i25daaxXpN6WQ#dtOJ(>}uL@_L}3U3F-+V**br#Y}bO)%%0S#nLkUNrxB3dH78lY{R2bm6)u{YSGgAdk$zR2L4!xV_+ZD~?CfJSok)Bo1&XuT6#%N{sT_HH`28Bkv`x#HIhd3Kl@gQ~|=Mvl@l2;Vm{fi%m$~MamibwOdS5Fj!L$B94uhJFw_tcT!Y-BZ5hW^?>a``!bTATMSk4QeuIo=WAyo-7z(h&Oyzv#kWP`=c|%`<+;xn_5TDNZd>jdsqs9&(*g_-l>aa2^cTg6xUk{iRI8f~knBD%{?&rFbUX?kB9Hu3ldGEe%957_W_Csg_}O{<*wj~bo&hQlBbS^E7|yC>w8H&pUfsZz*`sKlv2^`F`{kAFTBU=eV^fb~QB848QDCgo|I)dg-bzp?uSI|83tU<xOw{bncZ(6~QiDTSLD5OQb45l>X}a;ssY3#x4%gJ<Vd;@>Jz0NL)j!&-Pf08ZlZp5BW|&6%fW(O+p)tXe`O#b-6{t9Vji1YX6Rdu<JZGn)A8|DtTfdM|hHsHGiKO6JlO}x*0H6wSce1Viufn$T%FT9%sj=yg63Lh!Qh}96mwl_SPkUj+`E_;$*`Ukh`@Pl$*$)Be%bi5Z0P;{mD`*9ymzfxu0??-*rrADdLdV36qPy4*6FM0g%D_ddBNB6%Y!CR~u*o9q`%|!_V+}s1p}-s&d&p-}lr_1H%0-Zj#atpn7MQd;R>=Lb<!jd+eYq2O%~MOu82BTl>&?JS7OO^JJ;3Q#Xr3y}8H{0mQJiTg*d|r0VxwXF95Lsy9|pAhm=#P@c<*3fAHtxjFa-NoBbuP1=SS)Zd~_$r*rogM8|bak9Rz2`0WP)!FB!s<rEzId8^9pSP$em&g{tn1PYVR0U3&WVtg^7@7+Tg4j}#9fe-G-&2IP^siOp`;`$)gxZDL&GPDX-l8!+IPAqqK++xSKWLx%GvBw9ha8o?Mq7v>GgT_GKoZ2xA=2Z|#jB7i>gx|Z;E|DVp;z&Y5Q^wSKtolq*tBxmC!<ZRqH`zUx_n>oM5Kk>oc7G2nkX}JD8mISfaqo$_Xe&xZGUdlv_zehL|-Bk?kv{cY%P=i~;2o-*Ks%XvXOF$~rZ3krYkg1NLQvAg1CTHisbcBFMqO1$sNizdftKSZ?=I0s38$1JyBS>i)REr|omF+H@@b6kt#h{DqSm`E%`kj9`<qP{TJb=hb4x-baURY-Z&5M<E2yqr<?>m09@Vz@p6Aw69;Mfuhhtc!J0YX$JCH%>30fK`tPbjn&q)-9WZLKjw;n+oXd}1Y8ZjHT$g79~43W`B;tV5K%SQR`>$$?Axy>5FKWtBzaR4Lxc`|Oy<M#2TX{QKqv4<J{wA^H4H3l5bY)PLIUyz?>5<R~|9u0O-&Pp<IsUd^U0pD6HTb)ur{(0DD=j;g0Gnc4*nmnS$h=NXE8OoQRA<-KE)vOLy`K9kXY4U0FT*Bf%n0ffG>sE#7oQ8aM?VS(&%fClP~1En5gZ!<R&u_^)xuGGl|N0Kt7b!^3ku-^VK-@l(7z=JOxF|uPV{rzDh9^}~+S%sYYO71#(!^zAlSq>3NL(v7NX-A-_v*HoP1O_38%I_9Lwdu$gcuiBiKscDWW%|YjK?Skb`oz(z>yA0t4&2ueY;D<Wh|5cGjnL%BWKbK9E#;Gf5ZBS8q9DZFKrOaTK8F>t^Sm<wa~{^Bfp@AS&1Lh<ot4AJ5NL8qC{<_mt<RPp&%y(;`a4SNWM7FJQ(&4;ttI}57I5cllt(<HZyyv-5N#llJj0ekCJo4vnr7ih(-Iqm6rn??e`GzWt_s2-ZF4CKC_6lUP0?C?Z<brKQ@>Ey+m2?YM`(JKJQhXIj&gxD-G<ys$3$GMb1*@TSDkSVnL(}iC&Y7e<mY9}q5JUIu5iBSU`rL@Nf_BrMCjz16}c7x(y(X}Mu+fH2JO}4VL}jdjahJ9b>9hQ&!C2B1LF)jGZL!1&kk~i7%RB9$2BWVn@vC6sFDQg=cBzK1>swfZC;)%*K+3jK4(`FQgj`I<4o+0A;a=+{brL#Ej;0`@B9#e82W)=0Jr_AxvF0b*+(>cOnTSY??@fC59Gx>jO#~&t6(<Z(k)fzR1DP<A((jw8@{W_+A|*^|0C);-JNA;>f+5!w_5P_WeCkj%VDU*wNdBl_Jm~29cAF^&T85E&ro?TWEmze=eDGOA57&DX+;f3*uz9Fs@fg0TOg`dnYi3M{ka9o%8ma$J)wW7@nqR|$AgdMX;g$ZiYI|&`GBekR`Tv#mdMDTH9h?T-{K3;>rC;qNdEq<3yzf}Cl={BvmD7+#LUAjDWd3#nzYvVKKuC)jf=9c5T-W1lcwmw&Ty;SV!5DFj%ok6$iu5#<lVlsLq^O1ebt+Io`lBQWtoF&E{ie}>~zs@_Mm6U2elbPgJ)E1zhq0~<JWa#EbAb^xQL8<7w~x3_2sz+J0nUhG?N-}-yz4F{sgs$%%|CZN2IVyHOJBZtOoBu39q0NO0*^kz<E@RFs>K%YQ5(hp;|Rc=?*1V=-Z!;l7-^E<*na|g|1+MS28aDK}LnC`rF2x;Zi#&x)q|gWd{(tPM&H~$12Fnl_PgIX66?smX(WJc4sM6X-s)m-9{7Qid{3Pypl{};#p);{!WpO$I=ty6LPRIpJ6aSoQXwcMP^)<#$3kE0S{C<?RC$*h=2o3!Gh1I6E_aYKa3%~c9fOGnik9?#uSC50h84krm*W5moX9Qs6QBusmX=;3NY1+q(gY;mQ>A1ufobWpBLX4s4v;zx*kvpQ@foDWqa2FyYSf)YjE(A#Ngc|wuo$5J&gIJxMmx~pB8l`vC<I<dJ-IBhs=&Wca#k8K8KJ5=VA1cG5PqDH5lwbzL0(-JXV^_HJMBH9(2i%8em{OHdmgLZQ)tiG(>a2FZGOEAqV)$sD|N<1F#N3<`29GDFJI}zY8FLR`8K4V6dt^>#qYZZw+&OA~pH-#IH-krr)IbmdP+LTaNYNJ`Xp_k7p%#5EG91ELDr0)u?J#%>C!SfZkB=K>bw7f2B=WCUG>Cj0G4N!5~lwh@deL3qrtvAlQT{(Q{#o%yrZwP?;sf7sar7$4h{I%%<))#fUtN@YFKuRE^h&bHyIzTriv^T`sKb!c11IR~Azi5C~ede4r}Omz+98G^Z#?G>O;n49Xo>uwp6PY(tZJ07GpfVMDvwR<rZ%e>tQgC)D0wwFe2dOhXL*HH=_|2BW*J_oaGKF_p#`ro&dp4qe=P0mWbnIMp23Leq6;!pU8>bix~nk*iv(;F}^qKzOXgq5upHA>mHKxl9>k%9)JXAGtxSBc-(yC-ElfR0ZxTxHP1nSE#?YZqG<rCSBDJIsN78#Px6H_jJiA2)71YBC~A7+)$r2p|IjN?F4+1(%pQ5hNX>z_hr%VZV$)m0A{F#1o5Wyml1VFxrNFyL0P*47k4cI1?h{aQQk{@U!nV_vl~xZK^naH3Xv+Af>;k`QGlIf>%Xl~ZCeJusH}e0t|+<3!qjV7$YSEga8gP(mlEQ-ZKiAowVGni{r9Cl*sa^9T0QV+9(b0_4)&*0gJJrzGB8Ek0o%Kcgrz>!@6!7KPbb$VMS%ux1`97lAHnf{B??F{zj^n+c#78-9<N$oae>aHIfGKtt$7(=77M0S80ijSwAwXg<vjE$ip4Ze3s$(51Xb(Y3rIc~@ICV=VGoAci@b5RNw}(~Zwv#d;U8&A9aGE*dpJXl&c;ObiI7W|NI={agzw6+An%8#=XFGGhX+xr{soEGNYYF&h46O>=N3a@wnc(Y>P}X|eEL+mn`(f}UddL>e+!a%AAO&=qI+~N<_EA<)j<1xwlR3_jzNzUzs0YVv_-Y$*~CDPJ2{yMFs>vhu=MKL{+X>{J!J_MxZqdT$97k?R_LWco&Pm`=M+tY!DZ>uhrdjlhU4XBgVtOKej|?Pmk>01F!_r4lD8u*nwYGf*ulVEPgIkf1K^8gU`{-8!4Ni}RuAe&C@Vv8BX&pJ_{L6nz6lAy&_dZNy@I=fbymi}q&<9>c4|F(aQ->q*@3-P+boHpivOH=y*lcL+SI5gzLKP<g1FC%$Tb+3{ydxMEpTKTJdRn>P&g1SxBF6_(Y|=Rg!qcQCYDld57S%Z8Av4wve0~)eb!OzpWCyCLHUwqyX${xvY+=IK@HHDpES%t#3%y-ghMz20b=3EV@IFkW4uq7o$`_vyxfL~+#q^ky`VR~;lB}Y$>qIm!sk3fe)h^(0{q@Ymvs$ATQGziIOtiov%SJRL3lBk)rN_|t=a-r-tKn{k^&kUleB<-ZrjxYW^GkoI%_N$5}dNPQ!0R>_$B)yna4#-)ahpE{*iM=?37hX>LSji{%s^y7nqL7RH(Pzatso>GESn;COXe(NjoT!Gnke@3!7}>NNfEPCO^$38V1za%p>TNKt}(AIlT!<9wgmrR5FIQ@JcY5h>w<<EWiyPSL8Ur!&e<1*$)lqH|9~yhG@_ZB(pG8w&g^8YaJmGj}t^vJdOhb7b!}M1XSM?j8%G^10I%W95%#^FWZde4bI-y*8qqKy}`kR`X1X2kqu!wdundz^>J)OWh)GG7y^Vs=rjReY++!W*4>ivQp_mh4@Eb=fsC$wl+Wp#!Z<&b(JmhrcRYJSec*{0s&%Xg@^YnhG%=1LCgbPk73)&10FkF06}BTQz!BB3ErfGh;)|VI(ZZK4P5kiBp?FLvMar;iIP+5+VWCG!tS*>Fzw%rnjTj6JeTX!1FtTNPgJ)x~y=0*a@b36q&A=vYoOY-84vAM&f4h_ltwxO+F%4>MwLsane~Y;^J%Vhh$An$w{~C)Np^Ua8Ai84G{55AyuL=;6I^PdGq5oW&>hlcc2t5S8fam%zDoh9FQ5pW(Z7v$)JdmL$Do6get1uK>)7+Vioq9E~?31C3RSLlbXgb->>h+#t`hSxR(%T8GX&)KVLAfh9+okq&FVZ05OK`S<<nMXEX<To3^Io(?KkTrh;fTsyMi2|4lGb`eVZxvo)}DP>I@M^;J{=I1O{Dd9-QLXEx~0|R{`aGJgwOER-S$6ckufGbB^lq>&vgEozIs2l8l_vGCu(mK?mu3?3<>qG1-uBIKIYgOM_~?p*3wk7e|3KBEC#_2<b!O}FJ!ECGw5U}!9Ys?q7KESG95^AbU49^7hx1_U0@g-!i^Ggce8a0VXs(PhUjQAmYv_-*w0D<M9Vf^bxx-o=9S3~IISeZRq*M9D1FGX#zPT5nL2*)H0zj|7-Kcl9sGPzSahV^Vqnv>1==J{sp4p78-aj4N)zxW_)7B2z(DMZ29kYHRN9*}xwL2DT%$QwMWVBsxKp0Dr<+rWQYWA@He7A5kAJ~v+R0@5!nL4J78Z>;V~i~(wGja#)@ig5_ZhhPK@$h6o)2Yx`n1>uXmrKa4TmT?9mWSP*W;@{{+lojvXy${(7;+>CEm^9j+9BhQ(NrFnxU3jr<zezZkZAIe|vn?6`nL_AW1;%Nr4v}0YyF|YSl82_9RTE`qV~2!_z(CiIY*|Xu1Oj5%fX<dKWn%As}_K97>ggm;e)purYJ9X|Cc@$|O@t$;rR?5dek)ZUs~V?*Zunr?tZRI2u@*ZWhyh<Q+pKXbM_BBSaj|oUam+P6wK>JqxKSW$~{;)lYCkvQOn1X$)mbrc_*tDOsPA;wKYtaD;d!E{X5H;F_l{XXn~c&SGZzVGT}DCS<I`rUp4|Tx3)~^jG1x{C3hf#VVu8C$#F!k2!Qn_*LT~cVY&GNJD<;VYJCC4y~4XJF)X5EX`tu&_{--HWj3aRCL})^uv4ghQuNgP3KPHWF4k6LSjm>8bgtwHYnzXM_tmtL=_~#sFpn<#-+rzC~YmD@pRdjO4`#KJ173AP62i4<`Hac4aAzXdHiVj$o$k`MJVVYHKW7?HDV>>!#M~TI5-v#5h4NvE(B|uR`fMVyl&LEUipr5#hPfZcPe|0Tu#&0dwgDDp-W{(=&>PJH!iBGYNx7+x%vl9RLq#OjTWrMtKmS0$3HB$WWhpNz<@z85QA^wf})rRh9iaxF8qQx6o?>fiMu3Hh6ojL{-NqWQC!xih)s8%CDs|&St;pVDYPs1DP-crvPh#S#~$~-40RqG9gf0aVKKS@0u8(iae*wD2L}-vFl2@vc94nMgM*l8F(5(aG_MRoM6!tfj>AO|j1d(!!lC$$aM(-(B$QCX943vK)f%F-nZ2)Qke@gs3z>mnK_&R$;J^R^L@=SDL4Xeq6(}4gTu{LWU>d%mK;aM{91eKk5CVk*AZUQXK>z_J7=S_t0Js!p2iaf(2OLnCP(gzlfI<ZV05Bkg0X&#MK?6fDAOscwKmZ|dFyVv9ASwhfp+W@#9@4Zek!w>)WoTA=9e5a>#sldvbE90WxOqxt)Y``-m&ZLP5+VyzMO;KN;;-oUL`klg$?7V{(@trfMVU)T6v-(^qK97;tY>AZjdeMrhU-1!NsBH0d4kn4ix;WoBegyCPL$2e(#T}4Tcmdg^3*<zI>n^c$!fGthV`5io7T;6Ei0Rg=~@j2Ti;J|+8@^HtBtyH6jPz0lE1@r6kVhK$401Cr;$i3#P;WMh_*O$G)Ko35hD8X5I&H)i%OK}7oOB{qWz1IM?9T$uhy(iwFal=xE`Y5ULhj={TyXXoE7P=skMlbl^1jFk!Xy}qW+XKBH?aEO4m1?q?PsL`sqQI!U^bQl)n1j<h5BEnK3`sM@^W{&LySFka0>V+}Y*~#rst$zFJqQDHi!i^vxe~_YwZwn&wX<9zRi~+PpL}PWg{9S;{KPOP7U6J(D$mi99Hj(GDFMZzyWCV-5DA+<O=HB*PpIox0JZR<Z9;PDFMZN)>TN#MMnXTCagx0SF%WY7)#AFb1}u<ESAM3RAz&-p9_3<y%Tb#vf^hmHaD2hBr4JVV#OTLL{U|KQM$;RO83vp*a_Rov3Kx+bg3=E^`u@{T+!m{6UM+VIpdk(K-ASOH37CxVpT&+N_T+i3CY2ZmdmBETrsGsi>Mf(Rk{$j(kL$`4x?lZHup7M)AZUtFd(IR4mUlMmno5!+JF_Zt->g@9i4VL=;I(N_C<!BO~$km*o|FE3=SNY+ho?B6OQ1MI;zgA_;ODc`20`##lni@<ikOmwXshkrf4f2{P3+6|cp7>hR@KBB|k1?G09yX~ZNO#iXIg$rs7APMy{*I+6ctlop*t*g9$0YKLr*A(97`{EAUluH`5<nj5CS#=R=Tq0HP7dP{B^5z>RY4?8JNMuH{YBBC=h#_J;fkBKT7A>r;ZmAxu#g&bsDhwAwzmzl2SDJB<7BZ+oH@rOhqWOA!w)`cA-lBu97s_jDZWJubSurn1CHO?(PZ5%}mM^-~@D}wH+#F;7MH}1w|A(z_Da%TN0W|5VL)3YRIs<@23XU%$!LQ*zrgtG@xrJa$#*@U>3*~~aD^hd_^PT|TbYBo-(`j~ekrP}N?=8(xbbC<|-sYtOrrN>w~Sy9Ci$HX(Gt>!>=YKdE$DZO7`-nHoz^;PCnV$Pgs#&1a)GvnYW?Cy%NJmF#?BGU(rd~1_a{8EOeBwhDceGPgsi<~D@o~fxV#f_z6xeqN<s_4Tg%FyU;il(tC7Vpg2wEPN}L#_*jrT7&C7dEiqK>`R=prC};bUc-*0;DD-Q(uM<D(^$%C@~djgsU=<%<W0MVRO6H89XtL6GN0zEB@HSl0#Hg-4_bZr&=;()tg^}-a%$!Ar;*fTN|l`{-69cWDGL{5wRtVajZE^@t2dQMsiN6R&`c35{i(TBr5B4U$`+7LJC!CIzvZD)tQ^B`S496uXE*-G#*rxep(}BilWvpe9-MMk-BAzXRi^aZ&Ku{&Cv2rUNw>3X^arL$kh;{nK&iW1-<E4EV&JtWss?urK6eXLWY7yRZ@x7A`=TaDvLSMCPql9j%<u+|Jw^qgEW8cNJzbiFoUUP(af|cqQlv{-6i&#hd4WhrTpl0=(UzEl{PLDVsm8N;CwYv<x#>?xMRM?MqR63NX)2__BE$QY|^Ic>XfkILax8C_#7Q*YsllQ8dHQSsAjR~Kbf_}JW4nzvHmrLnW0m9!!gyxRJt<V)z?#YBu1kKaap1}WTu&kXW7IlWz)X(+v!C<HU4u_q6<kx2O6$~=RBl~<?ZuF6_K2Np4r5M4`OAC$|9mmIyNO7&5}kfqYn&|gTs$?$}3tCstH;-6*GR6Ii{qFwcx6jUPiWQ)XW&AOeZ)ol%AvVB&3ikcWka1mazBA!{~LYe5dim^a{C?Z&r-_)v95UH35(7s03~fY_2l^GgSc)6bi!u0zr}lQIZdY!;F*3izL&S91e}bdJKgm0>lslBmk0`k^ulA030Y2n`_SlID&Mwoyop;nGCmkn|sohK2Sab*7f6(Y$j1b84#_o)~vI5CA3KXCMb6$LU$0J%t`#%!L$+olhh_pqqY<9)CNHDGq#LAv5%#m{cIX)qb$tmjq7!^X#JeA?X}(Lq5m<Q(?EK)hYbGsnMZ_}wU?(h5OsR<d|j#@osc5rJH~aTCfm5aG)j>Nw%mRW!Apoy{qUnulUz|#H5+PrAz=j4?hC-Igaf@e+wm}iJoab!2%mm`#SrlYv;;uw&zxdlx7oNWWg$Bku>{2PVnA&1ss*}S5eq8i-X8eX0Rs8S39~q>qImK5WmDJ#(svQpJ|G(i1x!lCQ3^Py5<=-xw21v|;}7D`r7d&OrgzzMNRaTUSOWicY990|0e#;K$J;8c=JjJ7k}l17?l5WvM`VJsjk9hLkYJgM2=~BR@jZhV_H&D65c!VytdIPAHt7P4tGWw_LG?{C20sqKL%rMi9JE)|ta!U)fGz}eqP<8dhiAwOXS2>p*t9OW+9|4e*w=!daPl_7j&3FBKGbch?AX{tP4CocyR8(i$2hOJlqh6jbZR;J-);uiNZPgQdD-vBY}3e=`$%rQWw+lz<RRS|OkNg18%t>R=mW{~HdO6UG_#|zMCZR-VLvmxBoFU!oy~h7E-+w!Zmx<?PNTI1Sb(eqmy3UP9B4R;06uQDlUOnGyP;AcSI4`zqcl`|Q!8j8idxCL)%3U&wvQiD++z=H!N3`>>^_c1!7AQaa|?h<?^BtCLG?-ZVHmYuQUDf4WS7V_9r(j(PwlA!7TtH055ocTMiC-uL9i(gJ)P{UU*f;86O2vBcOg_)EaZtyVv3($<Ea*}xP)e42vD(?A3MI{=S;T)`$`6*d05qK#od9rt5WnZb=(K{VaL4Wz}aE2yw!!J_7Y<AvW+{A&qOxk=o@(5D}lo5DV!Xvpa3ZS8n^BjgcI}V!J2<S9p6`&tK7svN`q&h`UmytUB*i=K@LmW)n_Z|CiR)8xxm9^Q{hGsTJt3n4qj1GBY-T1cH)uvLir&j?oMjylVFN?7p^xIgMVG(iegCaq)Xf3DALr?=J8?=N!2Hl+vmdm6oAiV)C<Ee0Te6BrhJ8wr?hE#$mlbzX4a!%FLPf+s`sC0YJKJLD-MHZE1AjC4Gb)!I*v_ah7P@N{Y|Jrv!61<PKi`o7n8da%U+Gvnu&-20`Vo^Sy5YMGJB*2daE4y>_+q`EN?lxa~K|u(r6gPPUiU2PaQ>uo7*OuxDeBb1Fgj!DrMM8mc;J@m*fv-w5w?d0K;v}{L|u^aSM|9SRH7;fY8g=UY03p!1<$qsg_4q){sc-TakR{duOfcdG}52ZvoLkXlwGP(nT_D-Ea_fK`3!nHs;;@tQeS&j>OA5l!!KxE{EwR2sm1)0_15O!jr`Y)J>GLSs4<>*pB}-!nDIODJZ<x2PM6*<FIGlf`%|mA+4U~RKNN|zel1O0_-qYU{MC1!6&kE)KU><6+;OCweVg5@MB)zQ%?UV0spL(p&oo6CLd3$0jEs<I@}C^UL%_zTVAf@#ID9){l=mh9|Gt9U@)WG7YE!HpCoHqh?oB~=0lbwUX;U#Rt!$VV>vmIl-w~nb%lHu>7FNBE(vSPp)SNa61wU6%$Mm!NCqQ+YSePIC)KZwPQb6M<*C4D(r0C)APlY`z3yDOa%^>AntTzbf7N2?tT%B}9d085_PgZlO1g?7QSZ^STF`Rn$9}`c>GdFyLddTtQv;}xDRE@i0G$yA*~ivQ&o;=&+1@CMhK*f5G2f7~`Vi=BiY!H$7U0Z#lxox$-fJ9>$Pm^y(?bh-51V8%99E|-=~5XgnkK{R&LHA}?I*_p(GEN}PrQ`xZ#oR38;p}sgu^}--^5xWJFoi?!cT%q2h5Y9Pv9bKkuW-wc?DS*L-Gduy*82Sw(Cb9gF19%Ah=kR@Y5&s0X(5}cu<C#WZ=2xHy9lAnDvto>(&C?8f$c7`&(&Lek>2}#x=dmc`W`k&yY$}HS$<fifx7H{t`gDl{l}x4dI_&QBl0FY_FlOg){i#@PRv1bx*$7U>yD({fi+RF<nGg`d0TsZ12a~n=NCqL(TYk`&<^xiW&olQ7WM1becUb7IZvRi|2r8j1&v7t2w#iz2F%6I^0HVl$f=qX8yy>&RFie%VInBBgZzG<v?#7SUfn+k_B0v-09A<osd%%Hsil<&8f4c4)bkkv$WSEz=!+o&zv8gleVH^U_Q9ADT`siXgAaLG!K6#L>bZ?G%lvpaJA~(B6dQweaP448hbSubV`aVHAzGMB^R_K!9X?7D-=ZX?)I#T&K7a?uZm17iqtsxa)DEEo<OkVxl91<S>?2%xyBoXPi#J*a?N^mMW$w<!^HAGj_%5!-QT{r{N7;Gi3v^(lG-ye6<zs;R%F@pqi!>cd~KIADu3{M3#>^V4#AbU8_#12*Q>zd;k+s|l>9Ps>`C56r?RW{1>l}+WjNRBiK+mb3<(qybNR?c06Qwr;2b+&%6j$<X5nEEeNTgdY>*M<KhjS(oybcs4kCZVVI!>v$OBEH({=U|Z#T`0#;Vt9wWrnP`xQk&v~C@BHJ{s-FZ3*y#U2;ixSAXWK6jX?`BJaD!USSRe!JQ1An+$PwePf~3SL#A*WkAr<lyjs=31!J#gvDp1}_TPa%Ah9Uh`@tI4Sf5Fj?ExD)%_Ngvbr(WNewtGZit0#N~SIi;7vob=u8kAtnl)tK;qoftjIarnZSdjYJfho|Y1)LtR$<V41CTSya*)Qb55@e6b_O3d<e8Dnx){R+{6R8-V%W(P~zB@~b@-!{sb%5s_=ugoV>)9n6rn>dA834#o9$wC{wbo^bJ<_%o}~2Tm1)6kcS^&3T(R9Vc~E*;!iS$eOp&94**Yds#t^6@xul8ckk3bQ{v@KoK=2^!{8+@n0r+2xHxYHUFvmd9d422~8)uwBSXsF_BxmnhPv*(KO?N*ha=xw_46^{I7keaLZA5*uAo4p~>k?Se|Gt;J!2V-BbSldh9IODl+kv1eaEDb$rC%^>YIq$}AvS&3tV79Xy!zQcV>v0OA0VvfsKJMhhTUDwKzd<pobx!#XwpySz#=Ht{tx)~3C+8Yh7d<aI_{SmAh`1l1Pb@IyR|@k@^8=TRc~*WAqO<h{Y~7vl&z3GVQqQ?I+o33yJCeNcBVd;*3~xgqG~%u9RcZBq*1WTW8=6-adwSlGWZ;%P|qcbG77ZiG8T)W4jv?dds$0?ei^yTNG~CQ0EP<Nywq>fv9zi}N?UJs}_@RT01#Fi&)F`ES~`AZRJM&vZZYja;Yh%0X-ZCbAnA0FNj2@s+6`ZssL;OPADI1uOCJ$Iz`b^f*+uX!?>Z;OR%^dakVWpkfe)f&~;g^Ntt9m<n#!==5YfL)bQx8|FPBHMBsyAEE3uP#=-abomz3KM=Zz<a2wq?}5BW5b6Gju{H|jenRG$kixz?bY2Q7tdO?<gklMJXD|t>f*h#Xg#r_5G_~ku1@iQQBMK??0k>KGdwMHOecme>9p2M%92G)+P0ics75X0%P*7k5LppeyXjn4(EAGLPfSr<Mq4s;L4@yb(t0kzrTc*@IbSsJXFWSB1s?^t5Xobd6F7|*ep2t6c4KRuE0u0B~?KH!py>BoNT|Yb3OjqoR_p!%qieyduP5I!_CPYp+qY9|)v3Nc$1=24NiQqW)p>)%SJuv~_q>o5`UT=_g;d(t~z;Ipr6LWxLe1pH3y?F26fZG4J1M92xlx07X-O~T?<JR5rOQ5}mUt1rxv9YbQ+$|bvqTgp5_<+{4DwXa~FGitg6Qn^calY&$RQ9_#AB1}-6mgVycf@or)QoFwrN>}ARG|cBY}NBoE=v4Kw=fc@b4%qce{^q{g3Qy=4A;^eRs1^DA0ZX9uycQ+z|oKG?_gJcKp@$cAcvyabEP+mj$GP}kKku^H8Q}_`V&@Yn?7qT!o1qJDO28hWOoAV5UP)1D529;w}AqY`U9VT^EXd-ej7g-HJ$&~F*`%p(d3{$)^Xkbe;KTIo|YRvH*y%+%g9kN{lGAMbKM7Hd~7Zd3V+`PyNxp$@qa$|LG<VNG8>eYxrUnu{>2*syMLoYZRI|EuU$2NG>Jh1;{x{2T<#;V=wjP!y3H<A#DA~)H|I&X)A%-2%zkp0<YYz6KB<%bEQBIojrs-@ild3)_gV!TvL99i__qo?I~V|RJZJ1ywon-=$Y3eia8psT1$j$FEM7CjqK2!w1c9f3n!gp|?+Ssjpqo3UX{|B;?ydg0Tr<}+zwc*;5oHJS-$a^D=1KtaPd^H;5mI=>;=^oyzIhdgEdtm9j%LumapEhR^iS&MZyWy-)-sfV<L?WZy&Qmg<c<XdbN7=H%te?o66%#$#&uvh$Nf=nBxPB8g+%|R%2&>Xkm$&)>*S!SWftHf$f>0NV#>UEtHB2P83YKAIjFjd&@%!wH^88oh-Lr`srB2yw7nZFHLPsR0CL_280u(vd369JdP^&BNb9~?Y<KfP>hlYgSp6TAVCR1J*g~!P`c(v=z`vx?Hc`0J!&&x)7^R|N41tdrRvx$1m%9`F!5AU=Lrwy|>|}=3JaO-9I`Q+^-SLD`>2Q$Mxi}5<MA)!uvRL>;81O@FR94dX;yazcol90QZ;-pUL|PHBj1~CcV*_zlQ0jO$o*Sj%6S&>F4@@VQl<dGtO9uz->B3HVIx0HR8^SYiZVs?plY}SrqPffR7HhP$CQbgL)f~E?YfBqUTRIutT-feP>AREt6t{pum>QmJXMqKMiMOCMpDwGX4q+y2-OE@d1(w&A2=JsQCpfY(9i}pfI;5yJf2}(*Q~^`#eAyIDvdXgd2Y})Ley?HIyijlYjs*DLUWiY*OhE*=LxobrA29AMkF4@w^J3UP*ko)WQta|bC%j4*17zUbWfBil=j7wy5Y`YLTe|rsGP5A&79pW)y?X(m4&;-6k!ESBtp&5ZZDE>x=F3ok1k+o$o%O^s+!?!(ZrLiWSB{`LB+F_4?%DbBR{Mbhjg=maa#|>pOOmmg#l4#V!^}|y0I&wal6}fSKf9)eQt%S3%Vi|sO%H?pAN7IEC3jVpV>j6pRZ__6u#Hoecw*te_-3hss(`o*!xPSaHji2?wE!hw{F8YDUQig}kpS=fD2)@xQyZt#QFOqKK@O#2Q2R-?>$q-%W5Kn3bYx;q@3;G4BUaM#d^nJaNWI)JRVOZC#^T`)iM-sND>;yxeLRy)>r3x*E+|*dRnnM^yg472yKrT0L94zDC=>{4GZ)OnoKdvlQ$fAUMGy$IA=XXb914Zs^QZK>MK>9pf5xG!X!H{Qrf8*wc)E{4`mtHCN}7&TiK^#4gTxfJbv27dC0AzkP1h0Mx#T*CvJ<KqP{q4NtDgI<6*^Q$>LQz(d5_02j>mh;F7fdHVZ!MVZ01Go0rQ?h2h>ga)44{`Ua^Q|>>V6khX&WSKQFY6XyMFg<yFQhgZV@;Y$!%-vRH3W$CBjP8f!Y5%=z(pERhGQc7S=4uuU%A1C#NH><-r?*eEp4^wbb903_8jS$j-0XWoTw&b=bG`-NGkm@~m`4mBI_^m-QlVZ>lbk}Vy=&K1g;A%0BFlbnXza6l%lemKqFgRKNuzZ4B~%<F4ODrS1{TjbH7-<a;5)-%))aD6G4<LxqJ245d^L6BXz>!Dlr7<B_1mii`9JJt64U~HzId>M8{e5FbQ!6P70`?h!_BYeEt2U`5(1pwaxzU!uccOB7)iQpqhhI#PE3v-L7m^D+<FYVuo6|p0rDNf}Z^Bwg}`s3aG7=ifrdt^~yv<%O|YGFUhw?_Bsm5Yne;dN=RwqdmpJrb9zgZoQwG#C8CVJpBnQz?oNH)Yo{McB3Q%>-`LRt^|v<dkc2AACVgETS)CZ4<*W`E=5XFM_vFI{zq&B)>?3YNVf&d==*la!ujVnEjFJazu62FmMfC%42(>iOU&S5-wq4CCW4O$!YUSbU+i+i$8kuo@PrUd^8x{({>qLg4HgrmuKFTYjL-a>EOK@3cH$0yEqzWqWPXm8FUpnV{ut;BCjvhc5|SL^Dat{hn^dJ`%9*{aw<e)E7is{%!Aja0lf)f>=#b581c*SvO_F-2VOfHi<Pr87{8Bk=(5u$usrMmB3yRt;*dP|Sjp`;Es-kDSBoYQe629#y@M8px`WFjy?OLxXU;R}7}91WLF-2gV?*r5tTp4BpN;6Y$ilJV4QkXEpwRSfL1i^y5AhT&ZzqJ`?>{<OgrmKnebegbVI{4JML{P32h?Tr#l^PK?Kgl*bn&2%B+kv5!t9!n5zfzCf>>utHo`_6n(HhVg3qPSpR3sRp@|^33l^+^c#?W)!LoLx@MTTR%E@&GI#*~;8&0cX;bLwzwTazdhLg;LFu-^QG2bb3g^^f_S9oOnn!2u|_J&xH+bopx^|)s`g}8Bxaw(*(csrSX`3NLv38NU(rJ0gqx}7-tWPquDqMV=jqbG6si#9?*Z+dtz!ms~Y({QH*LpdUru9{H?Wx7M|mjjH_M79oukT{Nsd(8eQ9b;1W*oM-hv`?o}N1TKv5|Li?8J2min=WGS((i>tsiu$u*Y?)`wqGJ-&Du5zGE%a9!sDozd_#*wV<MCod$HQQ_$OEF$c~kTJ6qz)%dKZ^)=5n%;*3Ln<IKuCku}CpbgL%Of>j!lL1oU%vk)!j_T=m2I);jgD}ZkiM7!CY5<|Y4cUtNl`R&RpqRdsGO92b&<HoP<%zHiMjdi)$CGv~r4ZRe%i!tk{wMEWot{e|o=!5oZBi(mEhYHKyL{Pc}`1GO>WIY2wM78r+x6sRP14uJr{w<W!pBXcnKoq57V0<mBx*Dpgsxic4be?wE0C|@N1MsuFz)}zkkod1KhN#T~HWXCc7$L|B8e!owjUB9E=$`HMC&Ik$GPNG$L8$h#^)3(r5VqgGM5uB#dp9Emp{>+Z460b!(@Oq1;ee&SyDdf~Zn|bBoWEwZLr#)WWyz%OvE=+y$oIVrA8l^`+3gjGWL2*UxOcSAcXqyb#D7sx3iERrzLzvt>q*-bwRuhZ4^Vaz7A=?cT)C2&fO1A}$PGY`IK*D_Rr$8REJOO!=l)!R5CA^xc#M##`Tnyq?bUb!1hPYh!odJ|N(WS6rjqwO%uDS@`ya+sU-MaR%7nq?qGpgw{cp+vCXmrDW7}Wn?`bKm1yL0@IH4TR<?cL|y(R930;1+G3JDe3@3rub4gC4-YxCoE++Vh9`wePZ`%X4cPkpNpNAP;^)2^y*&>u8lB~zR1=P7hKYJwWvYG<ZP{QRIz6D>dqe}!E`6UGf8jS+Us$;fi!8;Q49K)k5pHEUSl=Qt?ZZTEMjbWq)e<XMSX0Wt<VejmteG>mWViZC~+uVEDq;RaQumHTz*fa0rF#(31vWdZtOq|5suO<Kk&c7CsGX>tB+KWS#BqVKr)*BGqKICkt61f&PBT?9=9D+HK9cxnpqhgU!nDEkcKVyL*0`RC))E)l)8we~Okg-VBjz@i11?kYQ`ScX{ccRztkmOj721Z&cK14L~E0FBpCb0Sjo9Jx=h$tf-9bDjsvPM~n;=(qI(?s=&NBOdw7FffPSGYJeg>Q@;rV&HILPK)0@^lowi0UiR&RSl=iu$$#Sp)Cg7AhO+rjHYc+^n{8GXyk7{Yt+}z5@s)I(mrM%IY*tY0T3SHVhT|+f1M_3<87|BAy^;`#~L37js(CGKoAAqBM1n_V7YQ4bwHDT&ho!KOw=)j)6=B9g@+LP#z6uIzqOzSG5~A_XSjp7bPNJ4BPr&alAo(d@pFL{6(Lt`=-%OMS*GYY7&#2IM~qUs%O(4c;Ey668$jiI1Oiq#m+h12skS2p7*6-5gaWWA{9^(VFphC5pl3UgFRJyA_5^>TG43aZvfuwx4nCRJKo<ab=4H$PLGX$HDBpB=b~>edn{~?zLCcLG>i|i&f{}lA4h4h4w@UH+pG0J5n(7mzVL$qSLj7;Hi*$Byl7P8LtT~FjB^RLB?U;xEjRWv2oHk_C5)-Y;6}jy9p9`OR7ASsuHW|7}_b<P{_WA>8r%wmRB8(i$NkC6Bq`E{(n|4x$I|w}LH61p$RG}S12fjX#|Hqq_^mpHv2&Z=GPx#?Nm1O9DuB{zboNjN~LOE3a`{ruR^ZQfrJIiwISt)5w$s?O+YgW5~rVU*qUVn5*;&BRcRQ8Tf>9FEcS2C3DG7TSNkJEf<>-+Om|CDgWBHM}%N#&!LO`@58os2Mqe5pxjRKy?cOJhR%**JL{*<wOsle9H`->yr3KaWSFVqe0pQ7uYaS{nsThfAox9d0SUy!0Z#Eh@19SI+L7C^4&#Xpl!>T?U3t*am$qDWQpl$skfN$U*3=dbObBc;Ov!(4_IOCM}8u+}uxV1&IvrWLSzp`SeP&0hIP8_@{qeR+@0d(<49_o%t1il7KM++#*JbwVEJYcL(0E5|J|yYOw!#)PsaTZq*I|_7*#HRN5_$Kea@_DKSwlPcr3UVeFrRSGC+6_90>U+a<Nb`_L5II`sGA(CQm{QZ<@t1$3c=-k%HI$QpcHG^aPjyAMlC7Z*AJz-Hoj#aF3k!+!7dxoaWx<@ocq7M*G9pupDeU0e_{&L%W{{vNY=UW)Cz6sNG#0aZrQsPZPi6Q>}f_@Ki-SPCZ{nbqkl1K<xFr+JBdE)JmgQ|#Ptfe2kSzdaN;c(c!XuCpAOWt|;|eo*Tyf%c*V{|^=VgbSsWQ%UNff1ILbrAvV{^wGb4w-i{quVdGM2hO>FnqbLdeUCQdCa#7|RL-78%>{_21*i*`5p-M3A|(&v^8I*8>4`Y34t3Jr2l1+!GgkMOVMaZmAXfm+BHsP?S+9SH+ZDb2!JWf`y|Q(`S27Z+lZJ^s*2m*Vv6t(2OokF1N_<n=aD5c@Day$$mj@hjYajQf7OkF=ErNRj^06g0rLa^SRs^(sNO_IG3<NPu*a)*K1colK``4U;ELNZU)N3X;(5s3Mt(AW#xacWS<qrtw^_g1_niW{knl4U1l`A<Q80ubTP1(fs4p|uvUWzU5U4o+&pBG_MO0~^lL>68lRe2=+I>k=OXQYmOno1wYN=14_jE?({gx7DP*wIB{G_>riEQ(yU8*FpC6RL-x{X=8B%nt%#Y-CK~#G2=T+RDEQe5Gu2NB^jYI1&_TVhDAfNFW|fV1s>F9-dO#$$|*FJgp%90IpRM#AN#!zo^!1k>gi}8`xfxcb&jSB4*}YXPFV5|5kkI9j2H|opPP*1m_~1U($;}FC{fyDz1=}W2>KE`;#aA5uqeZa;Jn4%LuXggGfavBSgGaFeD8#lYzL4A*~-N8>J;0{Ez49KOS*zK^q226B&c)zTcll0-57<EIFtKktYL)s^TvDN4A}xpn^6;{6|pH6_l>2hU+%3l9mTL9E3@xhNE5nsbXNv6<Sn!;shJcISpEA<cP3@@^839xpttkZ!F0yDv_{*DV{WRt;KvMPUeHiccs<J4u0z4pGI+>OvLlt$Lc<s-lS5El2ZCE%^6QF*LQt9iPl-~4BbZJeDF84O4k|v+9aR=ScYxDNz?D~L@SBOTSJQv+x183W(gULMqJ4C)Tj!7C>$4kED3AW%(d|FnA3(XOF%+pQxCVemDWTOQ<2Rq$`yS`Zl}R(F#vk-?qn&;r^T~1&a_zt>rwv9<<&fd+^0=rdo7d~uM!cMzax-<-@xjh^hl*i7-iL`hC|16Lxh2{6&Z6N`QlTJ4(5|P#<?MD&e5wG{CXRlQ}^9yEc@bE!eP*(3)Zr%TD$758dNuEmrP?H1Mz6@OXCAt;}ie_CNf%eBVvv73KIu>oUtGFT^UOrwB{^WBgq%EWfm2?FwlqdR#|1j(AI`}*|P#8e=m6hCkA=R?0LmnkvPA!bX{!NnHpT-o9Y6hg7$}_s6<JfnIAx~Uh5jC^@RhKC?PD^_+ZQ|tzyJ=!1bTtkGE}Z22?GAGb|8oEP-_KS3&XUx)B%5=^mB!DKIs`LMY<HU*dRbebA3-n~RuDd_CuFE}sT@J>tiuI_{CkEjc#!>;OagYap=L#rhrLb$Hxt?dUNAd}~rG@lHtQ5uh%tI^WUy2H3s4OF1o2pdDs}<f7SRm@k`*tRBD)YS9CoV*-n)v9$q0V;paQts8iZtf{$vE3MK{f}NZkWsI#GQ`Rie@86@AmZQ8j)s?wF?6Kl?2ouT9BYCpq4Rt?$^T)#Tm-98(ZUk-)?IYp{++1E@_8cbjqc5tb15!;V99W}rZ*<#pCGDRtND8(I>>&=^;9&W&&#P8N+A!E`spN1b><crR8m1|Dg}w<;58<i~Y}<zriQCy*X;|u~c!0g3$0ce|7L8UE?iYWOrtd$O)Kl&}3?H%1lB=c8yM&2{I1|s1S+&}=eIScgGq}40OGRqMgo6&86_PziDF+<=HQ?WbwU@t0Q8ek06D{MDVdi5qK_&r@U`P=3PW)I5xgHff=spb!>^d<N9mc4!7OPC(CqmpWRp)=m$(dA61d4H$K|T;irl<`7005j*q6h#0bi&$4|5`1Acxu|%(9yq$%-Ga$gmi?*U4;sBqQ`f4_f8o>o03pDg=i!I0D#~?L<Fw`6a@ZNLyV};Dc{56dSqnq1|MJ?HOTBnRioS==VQ;sY5dUFkZR^YpxPcQqDUMZA%x2sj@13XOcLu9UvEITS=EDsiw*>sQ6#t<iUiVyg~Im;Lu8>Wyo0iE)WL3_1HFjHSUQB{Uz`f?VluS}w)^OE>2s*Bojr=0tG}=D(I#iJmGrG`N3n&-M0DB31Hl^82Wt@aUEpvohcj{RCZRdN=xCxFA@we%sVH{1Xrg;78kvpdZUqUD;9)R|MN*tELBhBgoN*Qv6(P=WmJG^rIfEr2$c-wJ#iJ$~74b4&Bt3{cK$tM!3IYV)fy)Xg6Ibbw4rqw*|4JbaK^RTkN0>ZNFoo438YDo`xRMr_56>b541T`m7*isQLQZS+=#)cGEsHG($hB^Q7PSf2OhhD@h~U)c{+w^x^G8wMU&Qnv3UL)hx<c!={(HA1RUV}%5^+Tw_{YsTMb_6I+V9yA!MoPw+J4L&R>;$cVq17PV3Wb5nHHj9IofyKJSQrGpGSl+k*>Axx=j52xPr##K0a9+lvK6{aYDPm7NqpJ7HlcrkT-p^*-U?Kt1ZitV2hRgt;n*RibV3!O~_sv<W_Iqg(?+7_~SG04lfc>yXgk_K6qeR@AAocWQG5fzD}g@-TI6+((jIRPx;eU+Oll{4q)Jkhz4UbNN@MrP_}}`vNmHAan^s;C3vG4Y4c?1k`y0}J{u08dcO?`KNYN#*5~+Ab9ZhQH5^!&c$)+^kqBF47HAd~l?25u8J8=#SyZrtO(eC)_lbm)U<(WCR$PnEymL<!pcGJmIRzv#3N$xRh6KeN1btiq;nN_>B;$g(9m~f@g~O>Bo2*B%IE@LV;xH3R1#z7fSt=E%!x|Nz55`;$#Z7f6T>X(@2)^$COC6lHVCq;4*n+6j>2&Ub%L$#SMe5S5^E#l<t4tsu5;W!pK-cH;T$R=+plbs9@B{?<d_0$QH5L}2ii!`ns{yg*!y3<pFliqaih1CrVIdHx;#zgFbuEhxz`7s{i;9Y?V4*x3OXtpFSy5vR<_mwgqI#i1XpAib36_D&L_*}7(y*#XVIqQ2Fb0OLbl%G4P9zjea=D%h$~bW$XziRtkthueFfqWroe6g?QEO3S8_taaFcHxr3I@O=W(l}ra$Q*7wIK6<y!#3s%C?q1blQ~Zv8R=lGO-Z0v<;`MbwWAkgizZ0a?%N<R!AX))#1Oxo>1g>^seocdi0(!NECoMA`0%9h}gbgaJ8ah!OhnS7A{k9BaQ=!fdz$dLlC?RN2EU*$OwDrcwmaqby4Y*9`Q9^=?4k~(zKOI>a{I|6!vvMpuqtI4-FzHs)TMqklWxPf+A$8Ri$6)_gLXd^}Zq|CTM-`cZh(D&k$bPY9Ps62^b<E8azlc4#?oh&kFGD3OGk1uA_tfMH3f>r#$qR)EnBnALg{S&G!H5d=&Tpv|X!|lSX$tTTbZqXZ4qn&g#==l+#japL`t<dsJ?6zJx-KvC5w`#!73YKEJJ`554-=?>c3Z&}-AMbm=rsiBcOO<<?YJuIjW@WR$fhjh6bnmB#*H+Rm?5PTCM5wGn!EloNWJu*#0nMzz}K@zyr~?bN<)S8;Z}scE}x73QRq^e34Nr5#6hcIp%Y!eL4p;k5p<U&e>;Q^H7oi{SNGS|PNw;d7RyQZ=vAztZ{kJGzbWr&CI4|C|=~%UR#PrPklwVy2hfU0cEyr;RkWja9n)`*i2%E^KT*d3gMcv(h;!^ynR>%b0L6_YqF>p?Aklm^?YM)0Q>f1=GG)w0wQQg;LJkt70dV4gJY>`tngf{jq2O&g2a_6HU0Hs^M&`Df>nE(BotJt9y5?7G?X2W=9CR)_3gK-`pe*-#($bzu3?JIU30@czE=jHl1kgJt?*S(J`1gZS4PUx3Hs}EMxl>8PYkOUHaSjE*nDsINQ(G)>3JE%K9|6r2anPOE~|jr0lHGtw+j-I3ulHEw%6cO?%E}=XQt|LVx@y%;aWupxHnjW1~-Xd{`}voHlkXF0%?J!NosL+22AGgD_MY<QBDd7{>L^+aeT|wwylue@^=i4h-)_-hF;`IH${}HonUy`=71Td-i{gwZGaJ;heBrrEg{Y%Rt(%9&<MR$Fp{I`IRaC$Ql^|gb{}Eqx`;;zOLTB%34`k7+KuU^f|fp*IYucb4uvZsgw%dA``B!)=T-#mo=DW-rZ_Yx55oDQ?2tkTRko<Mh9uVW3=#RY+dDdv{U590b-5>Bp!U^sD3$SwcpJ@LYA*71)oQm0pf<yFZ^VH;=jBd8#QBfti7DfP>Pg{4dP~@Ot_|I<>T)5HtV;^`Mp*7C>DhtTn@3u$K(N20PzEE_qIseXxKCM5GHrSnv2jf7Fzsn6uP%<UJKobqvGr7_-t4#$)K1GTLNRH5c3ZwOncao?iXW_qPIF_b!w@<j&`=UgrT9eyNwmnj|{(Bzu;ymt@1sX<X<p2yaR*e8=}_+1_%l3w6djyN}%MzAQLc?_ur@C7Tv$m>9Kvn*rw6erw+5uSSMQz8)MU-{r(cSwNee9E?rW`;M3hb-xn20CG4-=-YoP-F>I5w=U!BYPjlnbW`KBbaOm0Jmf9L6|3CeqZEOc<D;ponho#mc9@T*x;cK&ByOfU*LOXv(7~-pZ_-F72cl#pIdZe+&2s@qDN+v@Jq3MXoo`}?1=SLPid<{y5mpH~Hg2N-$$zUB=QeiF<TUs@_?MbwZ$HzuR;dvPric8V4C<7gu>m%dCka4*x)&Uw#sLlpEE0xHWk_IXH*s%f1D(OcDNn3j8Uq)HyGcYhn_~E0pwN8iXP;EnGT_nC;)GnHcF&Lp;RNbmsDhd{mTBriTOcOPVrNWfzx-JC^d~iM(m9gN)utlT@GX`HYXcYy83b!ii1|AMBt3?hVwRX%Ly$gf|b}`_)D3T&?pc}WDoOAn+UX+##Ek>7<+Wvp8*%>_-)t^Fpckqw3+78B82s@mNo@(j@P^2cbmTgD7+ng;>CJB(Dizw7sTOf^jJIZDEf&%fosMz8e$=yaVW-q0pC>05koB~ZT6HyU-g^H@Rkm_md4x^gl;_4tkv;LfCUU0>y7-gh7mjC3D;I7js+vrfDI}cZs%iV|KZ~3UHd1O#~`sRE3c>)#k?U_FQ^oh~FYKn8JHYQe_=syZ`jkTs))#yweHm8U3*kG55B`svV84SK?+?XK)iUEIcJ}MTw9~NbC8P5BRmV@v;+OBVk70n7H3?s|se4=gza?U|dgDgN%e=0sv<vt8QZ!@{LxL_V>eX^g=S)HY{GE!ROgA0zP(MF$y?`P!rEPdQ6#m*0=_`IJZ;uhgxOvyZL@Hpr|U_#gn1D+3;12c5w*%r?4xJ2-K?QRbQxfClB5s6@kL88X2VSxe8AEkRo<aVv%Yl_S&hvPjg)l9gq`{7_o+WNDZ<+5R#YHFA@bJd$E*%aNl?5DFzZNSCo?US26Iokbp`b-{2znew_(SXMdw2y1CgK?n-;fE3ZUM8_F6D%^pF6I;5M0&f)!$82eQAl$q4ooyGkoZ&%8;bX~G>XQ1llPcuELHMDYO*GOwjzpZ&KE$IrQwgqWII|`>!v_%{p;qx>pBv5Xs6TKoEDvkYOnJ;QM*>>f_)1MU7Lm6_C)N73H?SebiW+m518`0XURq5pwfFg?(OK0jWxVuzl}Imv`Jl?Dr3{-JfN5wPcA;cjcOHhROOzzU@jxwmib_o?!8=%sJY6`gUWE4?57yGsYQ4{930n*lv+IIr02n0yqBqBd4g*gQF|B+<5G|zF?C3^pQwphbzx)lt`6HZc1U@4O`Duzla${qzEj$<0hyM$9R;`@5ohRnL&D4;{JuTKE|-l4r#{`I&qsB*i*uF-x60s-jtqxm!*WqPpHrxiZp(0!8Xw^Qc0*pqqemOx#fMaTPxprH+fJ_%x(MylIl0#V_>jVPudyqo)yB%S()Y2QzSHK@C0qNpGp6iK1~)q&ejQiU*UgvEK%l67yi}dliw(zB%H$f*xRl7H_Is>jqmBA(o#O@rq#PqO!m3M10TTjPKmvFH3;;<&fVEVU7)NW3a?Ujt*;^*uN_8a;?h6bO56sb2aK93BRs&f)xFEYZWZ?nXRFZq6isbSIxd|6XX=>DF1MkEQk(hX-n1RE`Vnr|kjv7}wjNw$5Q^DMeaUPJT)k^|Qg)tRd5yIqRCimj&Axv&-?iia4-fKp`mgAPtU~~of7B=iBwV~?s%#99u?Gze=OL>@rMiV`{t56-M_^tl$?J@R*AMd|+FCcfuQ*#<jGF@W|e|_>xp*aZc0_YuR(^A^e_gL$@btmn|3+n3cid3btucuqW_|Fnb=r-0#Js-WHNB?_4?1q4Bw*qL=o-p)Z*5-D6?@gFC6z76+n*<O@!p2s6CR_#1oRfSEw&)2>MK|E=0!O;8DsU){Yq6W0I24SNhcDde^XYG4YHi<?;j$GbN%h2Waz3F^@EN{=7N^Ty84de<Y;rA00~wZ$1Iw<wcgAW!qp?uPlQ@|T%Oyz((+)ZuAfQg2N?>Ee$8CvoBZ~g$4-6+_3<iUNuR(MQJOW{1NcJvhHaP6Uja64`9Rdk?EGnMIBXxK{q{bfAC0$q=<kn4dSyQ<a&Z!vbn<VBa*C>Q{Qz^WAOZl$tke?{#q^sS9R`G4_jxG46k}wxGe=g(GXd2wEe~S;c;V{!o^7->f-{*eXIaqOF&E-0Mt-#S-NfU)+tj}9=^vuos^?g7fqBULM3sNzJiKKzd-fVet>;w>m76`c^A$+ICA`!?D3xU3_FV&)>lbd}P+HGC2$U){pD5w}R8e6f-fL2jJm|Q7AhB+97p_~!L#(}<-<w}j2f#hl^%0;dvLj`xOPspt`rY4-!E9GjXRII_7D<gx0!*OBU4W<?__wX=HGqGlJE9b3X+brUI6Rq7RS|<ma**VA)bvc%6az0Uxo8rrYlqX=<Z#OnE3R5EQO)$5^55rQMSc6@k0$ixBg9=wy!WRWjFuI*aftiQ77)m!wcfYH-)Fsr+kw}U{oPkj4T#3@$I-y?JR2q$|k-2a%*a{U3R~J^?l}f}x01X0_uE6Scg(2Ur7*?Tfi-o&0eBlI6Zc7kBNP;)yWiZSHEe{i6SQOz9M<kcZ0ajhkCB!UrK{77oUR-8C6@^^sQnu|XyLn^`l)tdLk8v;-g8|a1c0*ouFJ<x^WHQp}qhL>uop}hMM?O8a^d`}-D}C=@h+|XQ!SUdSw5v}j{Z6lxc6k0rB^l6M<~rbITv6t39x|c`N-%16N*b#2C++$_tF14+{(V+!p@y@g`($R2S8J1SK7{+f{0JYxK-3};jg-k`rWCO=sPtC)!I}X80002PFaR7L6iGw^c|4wGS-RK<R04|9$<AZcNHrQ&0VU%YYm6emfB*=L2!ufb03j{ZsJz$O1t6-3tAf)DKrgn%n%b7XMS?33J(o2z3ZO7A+(Cj<?yTKubQ1Rp#AddhoVunG6UEj_x~ZecBubu}OGut-TmL&3F_&IFL)2@*+~@tyg3;dkQ-TzU@wn0;bn)k2;CBQso)94+9OJQ6e-b7H9gVnW<TKO=<q6d}Q>HLNgHP+UhQ^XmQ&`2ho&lHQ9bXH#t8m|?oY*1)RkZ-qU-h)YKGWzWUso1MQyb0!jFg#gBSpi%;7Q`AFCPVek`50QkjeVm@@(04Dnp~vlT<^9YJZLX3GZKaMI?g=O4@J^GqZ}*9MO-q2Q85eN3FDNs9hcm@&9X9FQ9b-YhPNc;Ay@9SEDS}b8>|rAfG8UWF#f9Jfu12iJ{&pHyCV%5<RzM0t}o!mh{9iFvJ)FcSH(oZLqhfsO_1)Mv=~<`ailou@9SJ2Z<R^oFkH<2O^v?_$En}93J0#Vd2UYPL;I>QujP?p@$Tq#ZAqXDIHTS{R1|~*?|&1j~E|3j%6aT=83!%`#=ryN<fahKu4sjcUtH(oC^xp$C>>O{_)C<x*Ekma#QOc+D4Fv!)c9vcNsD?ew7DPk5A8|u*n6f(Zx-y9MVwy_FxyRu6L2p55^;b@VAHXZDS{H%+!IECHwX149>6~ZoxG#bcK*UN=x+9Mx0@yBYBWisewVY2Ggz<V00wxqKd{{-C^G1?vifJMfad(0r9cpQKPq$Vl-6mbiA99hQ|8t{5+nQ>jfe~QTIOBtB(w0?i?n!9cpzJGE_h?hKFFdA6A?tcUO#3$*$2)ZAVLUV|vmkL3yEqo4fGu=uA=RpPMV^?S2rbxSUk+Xr4p1JW)M<z=B>(@S_T1F2<ahv^Sm$utd=jIa3#ysVE(^WZMl%mYtWRbYvR`7gVWGGsRZ9E6#H)Fj=uheq)8}2f!D0Pd3b;Q|ph-!P!skbe_$i22cX$yph2OZ=+cQJ|5h)H5V0{;V-XE#9mRrT}TBmZk&1pwPIcZXm^)G+T}~xxGwIW{)uXtTb37~*q@=7eC-h;eC*UgUlvhas6_L8A=w??$RKDoCdpiPIhG~R_flHgGm5T;c(B=pO+((zKF8FBPr~p6P1khf)BL$o|1pl|J<NZ)N?nu@)jVpm0|~0<qjo~)MvbfW5QR{xss=3+N5u~W(D%>ZSPQ`g9BZBCRWDc=_QA#co`xc|c6QWPrErSA2TuA9q(KE-72O=cCIzf*=I?UEy0957*{&(H@hk<NZJdO7eL2wDNn%&5P!kCIH+&H>qUb8dglAtVqWI{|AZs}s@Aa4c0QcLb!7sG-hb+LQERG7x)_x$S#QfxMYwU}P#Shof<-+m8Y4Y+!Z4~WqI40|6n?0=kdK%3xBCF-(NIQOedBK)18`CUJa1v{nBxGW|YZTT_hylBxWa%)3X&f)8Br+#auvc3H9Wgej+gC}z+^g{4!f`<JQ(A<n!s2vO{tv4P3lrbILAq1=6Fa{WFQ|s(DIan7b64qkIl2&A_LNcd0inw$x4|V%A?08k(9$(YV85Ex@UO{Bd|jFQ84U<>bTgtfJuqmxCjPLw1WYQM6O7f(W?nA_?4BM!3TYYqP#`6MLPYy+{eUUuHNpB_k1c)SHDrZW@PtQJv}(}8d}e5Q_-;MKI-LD{ryxOymz=Dm4??G7Eg_ca0y3{Um-^I^O|Bon+9~OyfrgB9f%{1|>&%@}5O*U%X2ErJ!^tnWA!<bg@Hp|ki+lZJdGFd6u36vv@u&^#u*olfh5BGH*l(>m;tmxxtJ>O><*sNx74BGw^#cLYmq?2xg)ZPcRE(}+cPnPbD$ucBq**Zat=J*{1kSD*MbiX8)$>`NtV4`<3!$7s>!8w*ZUVbMm>@Ws;-BQP0b%sSZ){q|n3(Zb*GrKvVpi~&Jk7MBgJ^l348kncFd;84kwLNs9QG>@#cnD^I+V%db88qoML!&)1<7-g6FGtHY2P|bU1kuY`KZ?o!1fn?I$#oYc2U}Q@r6{j(Rh(NDvk>~^!oLP<Jyyrtz_t>=eeHJ`AXvB@W!M~(2m2;2(ScVxyvK$Kp<$)@`dNCl0xyibuL7qIb9G$hHlP?K)4FLCC5UC8Z7j}p$Gn_s7*sGwF4v4V$rd-E9G5{7l#(VZlRstr6ywpKET{;xV&_G-)hfbql|ZqDik7IAp(R8jzcA9=uTA5<)8^c+s&AL&v~8KR(5^LwB}13>71-Ay%hk{|2$j9Ewo5uD8c!|TPR!{zUv7UB-$U+gh4nV4#xc9!uE6trL88N>s(xA`UVR&zO<||RjS#>c{AkcT=tWjFMy9D=^P<tH;A`G$JJe~!i`~y>+Ps7Gz~VR@I0|ovMqsNy9Q7NoCmYiJw3{fH`_4w4XUN_4f0-l*Y8GY##eQ`r@H+Uq7E%?4dHK3yp$UeVt8s@fhZIy)xwswH`5ZKSVz{Xd{FI5?xZQxi0MbNgdKQM+mR%}z@39P?8jwm;qK(|tX{!S6@S6zP1J2MXjU;cgu1Hmh&*i1$S`KT9L^7;NYfU?d0Lwa-AQ2KWtjyVd?8p+DDdzX(_9t9)EbbidiB|4Z->RP<zPB&3LsJpw}j<16LM6_d85=qcMf@r`fRS6#!Kr{-n*>b*tU(h&i=1InbL}C)C>~0L=TU9_q;X59Un8FY%D)}CGQUs8Mp`I1Q(w1&l4cmdBAU>e*=~(zLy>%ERzqgQ~Vq8;qx>G5DqJc+5D;l%IK_`Y0KPWTAa%^#3}(-43fVS8$p%e1mKHMgb2|cF}qDf<s*p239w-Kh4d>Q^l7hX<Qnmw4ll^l+Gq(8ZD?a?v=I84wzOUnEjFbAEG>mx+=OuvJ$IVq3EZT^KsSGFwudR6=oPAh!Dtz`hv+>Y$3As9(pj3}kFkOL{4INFz=1nhWFZ6Y*}f@0J3sxNlE7jNUqvc}2!I}^kpAHlC*A0tA{3;8W}Q+GO=t&YLZQ?dK@j#$obm_4wn5N?d$^pb0DQcqib9cOHY2?kx~s_K>QD_Zzs|=SBa|SHI9L|cyE>yz(q~bPdkhWe0W{k&l>mmx>~I0&D4HZe(BFMX@~~Fi34=;t+h4In7<oUczQ*|34kSRfe}^g*7`Gw@Dgr-1y@U!y!H}fo=ygEEFOKqVIJf_JL5yf%8q_T`5*`>lfI3`~=o<SqRkCukQKtf?BSLZdHcr&l?qA2TD5OI9&Rj$Yq(cXu{tQr)vco&m(H|=3oP;`d_B-8M-|f>ukn)Ai<Oz2v`36E=!zi;J<1oB_S<u(-*!Ew`UP2&)0@_REx$bw`L;wW@8JhrOLprd*V0pD6UWcH$$kai4uhnN|6e~xp;U={gf&liVQk(MkyKaw9f$^MEWu%>jg0kxslM69HWatFT0)?jfh>1fS&G@BPx%RTe7sNT3U4Txqk4$*jIhMr?Wk6Js3nGyZVFY+Z5Wor>h`>{RAQnwMBjzvz$KdvmzTRMFBw@C5`FK6#48xjP63Tj3w@4sJTCiTFB6==3Sbr>|mLDbZ!u$*E5Uz&fuGjn1(h1OBJRP|s{%>&6a6(S?HQ+cmB6#7@W|QJT?;$d@Gj~RL-LZF;@=$(3)=5--T>d6CXroA{9(n>#dBj516UZr^3Pg|7Ow-((djH<(Gk78?D%6Bp#}HD0tTbNF7-wE@OHjKQoem0j4e5At3NGpB<qjL37m9{D@<?9ahyHDUB7sJHO*9}3zCu!?K1=3L>ic;$6VC?7#LJw?Df|<m@d%LG7bz3D+9^-$`0chOeayf`Fg-bo*@8}JClbt;R1$ws?rQzMr^aMfX!0KhY|27r()}xCx?L5CroQe!c`u5R_?j(&3cV6yC$9Z4nx};x@VfT;GkWw8*7Xf>%<_IPs||fHHv++`yQ{b9CQ1Xbq&1vMgf~16vKGGAgW-win~P}EDr66|ksENpDaMK2>yhhZCL93<@!w)b8#vu_2$N1Uzc>~K1TtN?m}fyO7lhTwd)}ZJLQcH`v9iAKA6$!qMEr*GtW{yq^gcOM`bZtlU3f-;$hP~mMV(33QSVksPicM3<I`t!KDA*wY~C%PGuaRRV7C{;cF(^!XDmkW8P4{uG^OdYu9w=|OQp)yYKq#n@|ZlrWdby!m<U?pCbyD2t3YSNU0h>`{+R%Ge-Q?`m~w7z@ss4&6d=8RTsm$hgWw#e-Db{V=Ur!P1Xi=tQ(PG5N92Y6^GY{C(~*CS!7)Uw?acU$`~a(Wxh1U*Gfjo)p41w!16Gbul*Ysn=NW%?`9M9(aoLLDucbms)e*GjAo!%^5i>X1_=e`_|ENugIX%BT4a*w8G6`V?!UjxVn|R_FY&ewd5Zrbi1{f3Y$D|Lct`ouD-Y7%5UIch6(6ZLVcp)zQD&EP00<64VW?0&(&jA0!fA1VzeCYFSI%M+Hnx+_UUB2UNa>7A7H+<8^$>1^=!DOfv{*n-;)2wn8eo8dCB3E;YG*c0E`d|(pnGd$`U65Sbrh0_2)L7LD^VhqL<m<4k9i?<+l>s<kj?GD5OMGf#YJf0@sc67mjkim*7*>A6y?g>}^C!Ld7S;NWdDqdm620dnvuEKfjc7C;0XA;L(tOQB#2$?X#$IdAD>5pV)Quq8Lb3H(h|?o0;5%eW+q9@o%M-WH^5;TCu4I^WQpn;7Ap{5j?Ak#DfTo)?sXc#sv#2N>eUb#5TAwJe%HYxMrK<BBOJgVzlYzP4Y*_hPwDc~Rp-{V__iHl9dC)Ms?S&R<V$8%Bb6dDL@aR5lac?7WRelJD0(z$iPunc;nwf6}XzmCWC5XsDp;)3AO&N^LA%L!6QUL<<_MjbT3=#;a(0DekR)`}24iKdBcTLr=42y*@vRVe)WbD{)Gb>9LX6_UH!{OGN+3cx3G@=XCuIdfnBY1DOekcXj06@S4B8o=I8drH<Ga_6#*%IWaf$I-PWG7Upgv7q2uopHcT}kQ+f-a1?3>Tf&TyZ&svgma6R*-^9{IoeaGKAdeSu_O^2T`dTf1>9TeAC0JGB?O51RY7M#K7yo@5Nn_fY(mOmk-Z5edMVb0m3XU%Y@gwZsHDI3;|3I)BbpU0Hg{EI9Qu}9r~B4APe>2oHb;`Rdg%FyM_$6RxX4*ghmulZW_(oTY0`B-}!~pTwm<DV2f-H{sA!ATDI5lPO??q{yb433X|{txvMhlVE77`{iPf~;v_Gso1FSS422Cww@=y(m>GAuDRndUlXv&)L6}u<&m{@_(s0Yuyx><*#)=<h9DK2o9Qzs3#3369c_UiHaU?wJT<f4rVEnn{-6J{ddS}fo%l%71;d_xciM*4Bym6wi%Nh?Q1gp(wob;yN%O6KC-DR)v$`R;)P%;#Xo*9f6&3qnUFpT)mrcm-zd*Tmdoi9t4pM{QxTkGzMz;9l?omqwD!DVECKtV$9gPLp1ywcqTd__1HLcf}ls$w-*8i+wC<Uan45@c169r4W2i7--`W%VlS9t$!965A{Alo=77WCv5-nfg-D3R^K1b6eE4CJO!krHpEm&?%4q5R7}3|Fq(G%Z4Rsg%-xURms->R^8y%Of0#bhq2X}@)w7EM^xc7S|80Vj+V|5DVrtmWOF_>G94`WsCjp&LjNMSqfd(wBav4$1Z1c&b%~n94GIC$U%0gDrm5OhY0WGPagR6tEKUFqxCr+@tT0S$Fz}Abd!e|Cff7^5Ghg_kV_n2lRR6|^wFV0StWFKsl>4&*7OBcquFP?v>60G#zRU%(&#*#ezR(&M>B7Un1R;5#VsKE5J>Uz-@`N52w>xbC<H*&^j+70yf8pUa9)(qq{cB97Xr=FblpLXDM+J&v9t{Es`q@pbM%)Xe5yvrIRaOdB(Qt!fll5YmFS`0=u?RI)_)HD>=C8We1q2n#Q09QPjVc4tbW0oz{6QA*fWT0gx(hQY?Csr!H>*3L%vuhE0o#H~8EtA_o7FHuX>@ws@TXHSD6kk!_NsKk6TgGT<7g6{$e$q?J$jrP6!(t3<&{)rf&E~Do<c4ZA(2A!pqIBsC%w{#jCMgs7F`--!}0^*B0((6A5UJgf4wl#%0#)xgE``mS)uHde6%hU_R{6$3Jw`Gk<3hjj@ElzH#-!5hdl{UJcH#@FSd6bK2)7sgGpu#w>;6Tv|!-b5YHSHdq)(|{4DT8CKzgG`h~)^%QiTdO!Y?UGl43ZAueyKsZWP25lhP9kchLS#JOSn9R?1CzfBYB&de}vy2brbt9Dn;i1A!K)oF|_oq^zVYO9M7en%M0vypDF7{&X-I?abM`$_OgyJM0&8M@FWd<H>#XOOg#L+_6u1cF#k81&3~aOnn&NxN)o*}`9s%LtXobjBoz5~gsHu<Ih?ix5K~%c~o;F>(!$N*5-z-O^7MH9?T-=`3a@7zA)m3J)qe>>2%j3DPk^PP(Z$7KzHcA-G_*-NGpf`&apVNn8e>iB^lA&vz&xZOZsXZDdy6wTVRJ`;M(S9Zx%ygTL|dQs_lwTbB!WE;7>~yj5>SnM_Ws<Wb0_XTl54>OD1s%jz5rVJ-m?4$|$8+b6y`%1IKS4A!~eC^XK3j=c_|RxLtpXnI1cY=g0Mhz}lS1?NSgTqDC+m*>GS*W1GI6t2EZSt$Q=|GpD4Li99kF!xMe`ka<N50E>Jd6CuF>{A&m*`8Y_$&l$3>HP|D<?S%Z^Rww&Uolm#OveoZLWVA@0EDLjO`$eR6sG{H3D1-Q_;s(0GrKu`WXS9gQl`5S{x`%&AIf=>q;4Ccz(;<F#!M;sExdq8G+Rs113C~yXhW@C@p*{&eTsu>+}x`{MCUK$-^yIjl8JOhB}FxKv-pf1qz13EsMh=vMZSdc)zTuZGydmb3{?nsTs-SpN{lLU^O#lk(ZovaSlovQqZGcY1>KJ*Lu<Esi4F}UO#m+y`az+!4w#kLRD9Z;weTU44=|t#3X*<Hh52dmAT5C4yiPL?4Gat?4fZHu{AqwNEoV%8kfhz?mi#gNjGgB*3kAhDF*L+*7UmV#@#Yt%kfCromNrEivqXNeM4HaG9-A60wfL!R5{ndfWMm-)6eaLrI^Tt@U`jiR2jn&i9h~j!C{B@2z4#(c<rgSn8x1cQ|75T)A2Q2HoT`iS$mGx@W-)`x)=km1{B9-K{K3=`tAOGF`FV@b4~#0*#tqG|74Jt(v4+2-sycL5sNkbxyT$`yxC-Q37HIg=dS3$d5y9gFCe2w25&)eZbW1r`I~kf3UTy_(H}r*xndeJI7=$^jh{i;)3T-0+V|jPNuf+4zuzgC0>o%=$rvY9U^^CQ%+E=b@(Gi;tAhPF(*P%cL0g$-b#FY9p8Z@q8$T|?S_9##EsWWJ;89UPOIM@H~hn?>mm^*(QwJ)JV#bes2+}99EnAoVo{yA7nu4N1!>%!UP^$m1^tH5wws@m!H<8V@^({#nPNoy+h&37hun;W$Nc*~wSZ<!>8em|H_s;_fA`Yw2fXd8aYLlZ>g7Btv)$PuI^mIN70;zQauA){KPqDcT+@VgjQKKS<n(zBYPO^|d}uv_Z)r+eC%$9Txd{JL<=6{zY?8vkf@RZyLeXJLbQX)VQke_2NGu()=qy`fLRrbCvY=oj3c{t0NT92QjQ65p?jgM@B@skXt8H-&#5rd!%)rfd#`x-FIQhf*|xplpNQw*L!F8Zlic*e2<|Y^Ee1x^}Twcu|)Uf#hQzYbJJ>F?D^1lJHeAw(gKQF<DX}ll6ch|34&hFPcA-zQLip!=y(wYVSGOn5sv!k%Y<x5!uFTabe(^lq|^he6~Rt{U~ssMQq|e&8jkd`9Xn(@*&O4D&WqA7^?$S8BQXGz5`pXK_WHhvns_0vXYn7{vitjO7Z_yfImrYV{*MXPRW{l)^^UO=c#%FkqSDUbxsvi-#f0c{42F>{Y2KsDG7r-1RC{$oYDcaZ6LJqW!&b#^@F%Hbphkf>mh$6ve&H+wD;md<~Eg;BT<`>p9Ov1`kK8^wABEWhgVriRl1r4(248M44cNR3d2nBP8BAe(d|^&DD2Dx6YlXKA|1Z4J4=&Me2wDK-!o$+XJk>J=H9csVmpXE=^0GzSB`w^ZJeI{%yCSQa%;RYM~V3Qx!z5o8z6wy{+bB~HD`_7!0Y+U^5A}tDJY>V06qYy3W}xHST*gMZ4>;0S|o-M9uHG2f$ob%ce(wT;;4e(C_uGSou@!LML3!({sBjyGp*e2m(jPQIIFbFBfDeB2U-G<*t%q{k>gUf$PxmfgIe_s*h@-NAjp#pnP%4cyri(u7{oY?PgeHpI=;W$oN6{<O&w>-0}PoA4TfOx5C$+Zz@PNXwQS{qlS`Q?oc`O>`_VRhnMx{UkL@CPFRbBBij?-~%r}Fe!R=koM}`DZmUw|G&f_B*Iq{5-m&37EWsmjsnv0Z*%%jA1CZC3UTG2a2F=Aua>@f*d*rWxlFT$-;G=pzg9AIj=C8<6dtF*)<Tx(1`4(dMOfa)ffN+c&*VGSf~bK+RbiFAOZ3@zrNXF763<jf9V9O~Z%qEQZdlB`D+z--92g;^-}vCayMS>6kWIA~l83MUr)w;2Nn3q#lxl6YA5b5-pvCOl~NfgXKpw?w>ROCSEccHcdLFF2|tYhD5Q5sUl)mF%cqyJRi14S~$3QZrwri@;t9pF{Br2rt6XdEsv7f5_29AY*J#;sic4q7znv+=op&YO|3ZWNmUBifiV7cpAYit}wxt`iR4?3<Fs{1ERf*ZfdCl{Nxm{MyQ@58kQoyh3eLhDc5^ug3pQwDUQi8)&na7<j=_rnlMy{5%simCG<-=_+-rvP{y&qW<?-Khhw#*KBoqvXZefH)h{f>#ek|(B91#z@8_t)W%ui}7SA@>ASFb6ZVHA40=JU5v>*wOJA<r!rsP)>znDB0X}DZ^G0AH<IyJIHNi_ygtjIOA^!P4^0kCxsbBK2HmCyt3A8d=-NDc33O7?pe|Dau)3fsp~Nf*Ve8+FqOu+zuUuK5tX(xH2Rt>&);ZcsxXEXb9ilvO&iR2Y^?M=eMA<3o1|4-LcB@I5&$G4F(I>TzCi9et+Nw|b+55p!(37TVxZNNvM*SsMtwhCy78J6NvkkaAo}9o`!zadSu-83rOd+D9P-U>^Yic|Ak5Ft(!S0zxe74hFhPP3%}BRnZpEI334PC!BuhK8?*Gs<0rd`~dVq`_MwW^}t)A?gPx!MC5X{{2<s;UoMnM{ou`zj~0cvGmug<L-83S`TrgUBP=Rf>%|MF1@dz*_5*{<)t^)8=5aU2h{bUV>b{zI#UU=i<PAZx7K}GjM1>OF&ZwxzBW{coVxlEPL@J^k;crn+HDmz4e<Y?$cqyPuG(l7<R>^uXfQuS^J@g&n8KAI1`aL@kXVV|=p-1$}@G(TNT774Nf{sU5KmNr845~z9eZe0dDK{bLf748oOVzqh<{ovH_!!MfeS+nPNXjhsCqd{hs?dtgFJCTQW7`vA?zdtnJ+3+*vNub%<*Pk_3~diiES|`*m#Pg1LG%R}@%YB8P+C6K^ELunh}8txRY}i9B1s%6-?4h{723l~FbDCU!;TKnPu&>YfOWt+Lf<<`%X_n(=2RUG^{0UK_rSkIH@GN>{9P<yb!I{M+f`l<{c1c05FJ?vEi02r(#p1%#IUMSlwU%L>A)FQYInroxV^wh`1tI&RBZGF&4(49INWQ{pp-(;@5?LR_JgeEaHJE)z_D}3o&-k;TDL@$%>eJ|cGp<I<KB#JOR?qV-FBVn3Q&JP6hGox@_#I@)z++5`Q#v8_lE1wfziK7j6oeC4W;H!Ba-?DQ)=0@T!|cGr06&3Fn*`OsSb$+EPw@RQ*VI=i-i!XSM9Fy$riB5W_ds8LO3ToX(;R|9FQDCEt4MPKi2b)kd4QE%iAww4}I4;R%-wLrzlx1Yd4!3pUEz^P4BW>(reNmcdJxXLrs7eTj2+zc~_bdVIp=YVt#~fP~p!CNQnXx8_eoIiIJQZ*+8Cpvy>|BO3C&p`CaIFqqQ?iJc9J%C3^U}@=OVk!*REyt6{m6rkC&=t^5j9wWS|mSTnksg2RPc+)mfBsK7xnxcwtMX4%*aw^B245`{5B!|Nez6JS1~3H`uYrFNzTJUe`F_@Wp6zJ>cSVEF!z3j&)PCY*|2FTCsqO+p?VNW&4CJJb!2fz+n|<ch<<;|i$7<n5GWPKA8ZX+{0o!DmkN`9OeabFCn;AT^>ckOi$^19hZy7%$XV3}Hxettkwie>Z*>n2BTvJBBKvfGMN{aBHpvf+&^nt|ASKMzu$RsN}5>9)N;O5Z#;K1*=XCZW|{YVt|z{{&4v~53@Q0A%;5}7I2iVy$hY~`E~w=Lxq49g1%w%abtKOoxc(#9R%!bL#mHwTQ{wi*VU&#&r_5yEtj}c&mD3OR(op~X4RDqaHuNGwcG`n>+Zoc(bN+(zs|}nlVYEbtu|S&Z-Pv2YgWP|$&wc&&<jKLG#2x{!t(d3+ob#;EjJ6#)m8e%$RB(IPG(@l4$`d+;YZy{qFzm6Vp(ddrgCuc<sw=pSR}V~_%XkHd7)f#y{YSI>0mFPzPCfAvt%nxB;ozq^abl~rzx88!>lnEyuJm&C>7A!!Z*r%)2iGNL*UD@#tLqtiYM>H*4K9VrdX6d`T7qth0p^VJ<(xwYJinW5D|7*5FMswOJt^~MK{4q^XwO+6W96XOAfd3=dSz;Ms!Y)!0jmU3{+tJ<0(<WLVaaf87krRCv%wxqVfSYBj|kl3RZYSNs*A}FU&Ce$=!7Wq$cIBxd&0Mp{Q<cELoGT+-lNX$S<r$l04VU1EF0s{`#o}VpeyexdY7i>!=qAd*3Xv!km_l;&s!xO$M3ZI#Lxt4;1nZZuO2-Kj3epnse*!Qu#&0K%0<$_TZ8?fxYfTEaAQ|fs~yex{1oSv@322J@gy#lLsAyWNm!1Z$z>E)9;PF{$THSHxyqxgwWc*A*cRz&;KVFw0jgTy<&MvGBY#1w6q;+w?(p{d^j+*uZ&qXYi~vW52ZAw!feu1xP#ypf47MVD#PFW)(Db-uVwD}@j8>(?*-!i%HpQY6<674hNX~9ZH$FMnq2!D(@`NwX$h?!=pt`IC&B`tl}pD<o=(+^sOaQ$N2}1KQip~0LZKKtk|5qdAs7h|gqulcqb29rwIwjzknof8FiwV<j7e-?W~Z+=fG5*DD0hgeZWyjL$u1(23mR;*_&Yd*3swKsZ4>32U)^yS$5){;emT0?SJV-v43XmgS{w!Pgns2Mub3dxQ&uxZ-aFMCS_#1N{!`<|ox;q10#_XBFsk?>y4|S6Qcr#Hp?DxkZ_yAI<PDWm-x#u!=A=(uGh_6+bL<)f#f#I>iiVMeU4k`nD>*N_pH*XkG8#hIB{Y?C)?}TaB&*FJLRW8g`VLN?S=G4esk)9sv32E7L4u}O7@&|ipB7`dye1H?CJ&L+3u)Av4K=wdJJL&^U=+!s9^U{#(MeOky9t0)t`11o7D)YBp?bwOdA~I^nk2YeGsmdf+qa`EWuir+|9$GsyF^(ylNZAJSuUw>bf?$s$_TRB*N>a%e$NFj)wjqGM#U{h{8H1B4im6pE2De@CcQW3ubp5a)g9`qD(gQtg3qic^86*8=<xyWlT}hfZ=R+4X62tZNq}8^sR;G2aiA+?8Ket6usoWkN>odcY6h}ELgYS}rIBey4Oc2i;<BX(NklDSi;_rev6y{^o$k4eOA^OP6E%C9VK()2Gn==^!g2}77X38B;_U%G80|rE;zC;mgj8LMe^1oZDLT0aJjo{lgw%)H&zrEaRdCx#;Uq7E<ol;Pv~?0#W<fGMp(}<61r#%_;CFqznjP(Or8^|O`hrZEgswwIiPBiLN+%0<owu*DInYujCBe)7uz~?>%hmw@M?X^#(4+^@V?}(Aa}C=@4DBSXHJVst+wJpSui6%3&P(&(I8#_T+%k1zM$|D&zGt+Z6}{L59NU5F5eoZil}HxzmKM5x3Ih>N+aMGYDRT23IR$y{H9$&@7`X~MCFW{Zko8AisynQIA$j+FxCyC(Uid-YlgyAEXv!CRF%i|%MuXZ4ABCeCTNIo{_we5k!b8@5X7tU`<MuIKL-zwbt)caDRK?5OKwNSudg<me1iq6xT@FQl({7tF_uC#?%DgQBQj=9Gtx!&R!|5WEUqNXL@il1w21|<HOT&p@B~zG#0JKVjIe-PN^#_IhwmiS}B*3<-*UdTQzruVn67lsbAZhvG5&ZytR=mMvn&)aSRb|zO4yJp3slp~AWP4XZeZI@lfy25_0k0hiv+QKZ&vonk7OCv<fV>NK$n8De3ngZ$aKp$PUH8!qIaz|XcS7ocvB3`-OOVD9u|5VEXV~|(bCz@v5sR`X{XaY-h{h`eHev7*P?sgA@u!~jx&oX_a^OC<nEn~9ki;dS+!~h#B;qwFi1lUvW4wLraecs;EXMfQB|ui*tGDJ3Yuh6eP_M}7%(->IjRwPJL0S*%6a-WR#es%r%mk6r^3axo9;jBDGJc*0JeH|Zzm2igI@!A;CK_goQLIcn+bkPo*-MK^xRU9qmQu!yM4z_A;^Ypxl10P~b@=D#Pt!V}Ti##-av&4b;!3~vM<V9<BwY&`)W=iQow9p-Nla((53*vCn(zASP)+97$c)*kzfmYpT(c&zc*0ln3oXM1TN$dl<XlArEt9G$%;YUlU7>}o<U#4^o-!13iOB4Wi2F9oCZ5t5XnCAgM$$&EMHNz>ozrXtWbt*FhT;-&ZEhv*H-<_?bKr4Ry>oKO5rZI#xCrApfYE=+vTA6I5Cm;ddTtrXpj6QMR|lKXJqhpSU*f9SK*7>PS}0R&st9w<@oC-h7n;+{o4}JHm;#C9phxr!IbD5ZAblPg9G11wfQ`WkUX}EGGKMo=<;(5GPdF7U_w7xy;DbW+CFv{>oHazUfz!#LPNlx=n_k8a-YM^W;Q-uG{JExDSR-urt<_~5Dl`$42Nb|)wjMwrAL%?U`tFVi5Y~!Xn33)PnO&L`tWPhWM9ZW4P!ycy<(9#-wVKr&RhHY;u~6kVnru&jTp(|<AD*xs74l<)b54we61va>WXSY?nB_dYhS~vM1)5b>tIfLB_D^ICrl74JN$KJ-7Pb<Umk21<?5eQw$Q@aybXW*C<k)Vq^-F91>uE0(3e<M25i>zRrnbabliSIZ@;`k2UV=$MGJ7s|py(EzVX)@&wrEkpb5_Vy3fNyG-TTTMH~l(BDI(M?@btL#nUo6%BoIw@A8oI?bu7(It-v_RT#3DQ4Wx-FEFT&B37?w}ftoPQz0H=4&Qsi12`Wv49|M?8=IkXNThY-j8E({U53V?v9V8Sbl`&E<La+pSEMAL9mZ}C$5%Dlb+?KJjh0qf+l-3N%`YU_?U1euY6(n~`qLn$bP6YUvE$HB$4^aJi(~js~tJx56vI*V(O9YY=z%cYxaCz7jwJtttW(!}#aBt0wo@fPtF@>Jdiv)|vei@ITnn1YlL<)Vhw8vNy=&t&6&?5bC1c~oS9w)Xt$L@>CP`OG?HsT|K{u}H5O@<r>pJ_>A9n$jx%x~@5W$OJ3V^*lkp!`PYF4iqTU&GfaCUt!b;9h=nA_ux9^zu>f_BEo`@|Y+SE^=BkSd-Gw^~Jas!}lrIJ6gh5<fp{Vu^gJ}adL^jf7+1zQZqf4P`k)_yDLp<wMN7zYmy55jH1^f$Cx!=lJ7ei*s55>F}7_g24~gQf@Ot4mNfwSUT5o=l)+P6SoSo`vcO!lR{XD`nN%@qsnM@IdntxL?KKjnTCXm85f;lQ;go?_I-{hSXnF#OA%ztAE6^5sf)1|q*MfKg;MQNMbgCS}_x?{5SU_=@QgDRHAe-IR8GvON=b^&SSjR!55a;g=PZaQ3hYcEc$~+u&6cs9~{ZnpQdx)>%1EuzwGL>+pNek*}Xqt5@gtH}5V+VAjZxdcx>(WHE|0z^pMC*K8D>EP$o1Z$PzNwwcs+}_EkPqs=pH45GZpBy_F}EW^sbSe~3b=ucv(!<R5?E*Q)!|tM9To1{>o3zm$OJjBq@gs;d!+ZD6<0Rh8O#1+s77jbN%WI;f-(k2<4}J4njKIvh5hS}-$&14$h*v}$zskWz25d~X$j^nmbR+GQhjlZ6D^-7Pm2JW9-V^Nwb$0L>zEQRTg03~FYgz5V_#-jR1oS(SQ53%_EQg}!;#dpN@G2?*fuf@k9c9k@R;r0kBXTQmZgacvK$D$*wK<mWqdx&uLdn=WrDUC{vpEbQXj|f3ubBvxge(@c6D~C_*QKa@*jKNVW#!qU&mqQ%qy5@Z8G1(tbjRjW($w4%v9GZ#N#I!nQ38FJ;oGi#8B1a2zV!uM2a^fh=0&h#wq8hI8+T&*(=@~6-?k;ULpyNpOc<jq1E3o4mN1yqHNyq!#5W5i~#GgQhV<97~s|}Pe+vlRFE^t!%2)6$~aOM4{i_H5n;0BMveCgV9BB{%jttTu2*o`6B{zzIjIr&L>#?~;FXdJ*T@>OE$!0XF9e|=X>t~AkG7~6tRG(Zl{T~a|9AYc?(}Ma!5g<6Qq^W&w*HMDy#dqW*-+}G@9a89Ya0-=B}&}?sWpq|g%3O9^kX?JD$Za=wPL+V)O#d8&;k(cZOGyY?^x9<P$dPHOnCcEH!}L4XH<Mc;d-vja2HP;K%hlZlhzU!R=ipyw@bCZKBnir!pQIkzo<}qGb<jjEw@@-!XSBlE4U@_20Wmyp*6RqlB1x<SXi>!uts}o6nGE$+(`nrT#=vJKls%2gni*@7-G>RcSWYbM!kbj@&DR3W93T+P$^!Pk}CvvY@z*ixlD4F??In$xB!x$FMS@9&L@{lOkQe{a6K&bS@KM>{nuS}s`E$?tMxfj@B&W`sGY?hoOKLJz9HiNlpHVlLA{MKA}fp=H?OskF*D9~t-n-VqgQ&`=aTZ_Y8&`JuoSQOvF3vZ%D+It4c`c;^Kcx%y>X0>t0IUC<C=DWr@+4(cHWO>QQUWy-pRS-HWG1-eJev5fp}ojl+kfMQ3@_`*VM}uOh}cSxp|uR^BGRcO2fu3)J0_*j&G8)B`b#37lQPO&8EeiNp#)LnhBI5Gx0dV33zh!`C<2<BC6peWQCa_UO0dRs~9}!<hK<#f&Oc1G0eF8-u4n8e99o)NE(>;^B^=4O~BF1z-%>X;LAWAspMi~Gu*pfc_6~kFI+gh_#k$7w7;nv=FRaw1;dOg-LMpB&+*%mxr4!E{dHCh3AL1~mH4zaX0}cXLs3}haos8oNQQd{r{f2=Cu2}4cyo+z_}={}o32Y<7at(f%+s*!4{0HtrKL~iHsAg+9AhvckTg11dJ<~Tz6h&>YC93TN?qq`q~pahQyWXYTf|+@TFQs;K+Z17`4UBJ(SA25b1Cm1OAk`b5cyExQnBi4O?mR6p#pEbRDSqOVj|Nxdxt?(+V3d`(<wgSU{(q6z!;xML~`<PcZ`WgX*DPYFBgL@13}eb+i)h4DixN|Laj>*h(mjBoU0RC?wJhpUp_gkU7`PuOoTBT-{oua0Zm9nu{2Xs{6m)ZQk7kP*Jon3YWNZfbT6w;QJ*_rm+5mo%Ft;Xzn2bTmo|;%F2~8r79bL-bm~%Z=nGkT6bWunGj3S1mYZ`dUJ3?5S<anN>1Tw8*?^So5{5)2=yY??coid`I^pda2dNu2@}iw&ZpR~^7);7LAoi>48rkQXh_R+JhJ_L|Nedd+2jUlo|MD&#(}4K5?~^1BedYe1<AuPuwiW~dDT9q!Xg}I{zHY2+tOU$_%~~G|(|`1qNMehB;e`FFY2pcX=!-nPXVj<KsezLA6TDZ|y~Q1<jr+oHTg**l@o>m7WD!G<#Se&4`Nf=7RXHBLLJ#W|m89!yH9!?fVl5>ap8>u@FrqoBS*d0x^Gx!l!2`IfC5K(GpC9u8OKf4}s>OJX_qpj^f&xNWKrE8JXtmYfGXY1}WXLa=3=BCaS6UT~m(MQ}@%YpMKxz!z-lk(uf3+}`e#xxE5;{sh9`!YHq*xjaDS3U4BgzI6oTLG7i&>Y_7UnC~+Fp<^I-1dYXY<6W1}U#xx-hS9FDX@rI6V&*n`Z$C{RpYj^V`|Qt;45UM5s@;vaB<6)<X;x6pyh(a;db81UE=AB~xe0>SrC?TZnVr!27?>yUP`~;d2xcO-Z^If9o;2vzo@f7hb5dpv&WB+v{l?DtY4be@K~ycPZOPY`hijg^mVUlt=m@N%g=$2zp$-1yuDZ2)U;(X2F8uid)NTvd3d}KrlPb(L{<g(whczB{p{9sBkHvJf<-{VojgPaCBTl5z&T$BcZq&HVvbwaRYXZ#BP;{fb80l>zL%!R;6&qa6ar4J*;#bj;2jv{{}Dx(>nDqe7Y2xM1!TEDUb7XtCPZ#K!s=o1f>|A*nbp_>d3>lT~Imj(14bhMaj4^mo<n}@ieYTI9|oW{1fdr$Rb~D(hs4vC#b9{Gf6*;<cISfF7<36p0JN?YW|A`4A~PaOnR^Cw!t^2c7NQVpwW5&7(?T!s?c@MA85pBpfdl8cvk*EK(B|OlAf-C&q#Bi9Uz<&ey&pSAC?C0UZD|iLLahZJ!WrT0RfPL0IlZv1xZ~f^@+gruh2cMsWFxpGZm|MgWEi^;MHerKq2b9gd)c9k}$l9XlWnGyqd4w1wKzz%<Lu9LC}SBB3ZZ|3!<R=2=G}T4Cfmkr4x4YR4+SMi4ywl*^XD64*>AGi1=3U(q8p%4^6eQwYd@l>xQ;XP|)!$;cN^4dJ+Jn$E*H@5<1QNs`&wfjTx)Xr@Yd@#0+?^4`=;b0s-lG&HA}J<CSV|%f&QH?iE)5_R9@aTmaU4>W(1yWrPl5c*Powwx#&pcLrT}EufKtn3F=H+@T7a;wt8LDc3g{vhl6_i@J6KOzc%Giv;ep__ZAvP)W{k9e|Dc*fOlVr|Z>HlwIbaA5+a$za$EsZ_chGjt7}UXG9(Mq=t@Nwm*e34Es0t`dW=&_68bQr<I%kD&YK+1O4dRHXIIGakX`V*X#aFgq*^XHwnPV!VVz6>M>PTV;RM9#n$!gv9J3?DknQwW6rl!ircqJ9`MiyK4qHedS1!lGIvw^>bxTBUPvZi8EW(`1}u}&^QfVwqk<;y={YNK-zIo_ePzkwB&-!3qpSy5WuYvbs7z+i7s1aX0DvXK|9J=8b6{2JD7>`kCRwGMWrFp&)cnCTy8Q6Ls&oOk2y1R)`MXfPhGf3Wx$gLO;qv)hGJd*_TS#ZyYZT*C64MM&FLPyMKO4e;iFeg@{-nw^(x%gr<Ttr*Qa0UwvrZ|)jm=*_n|#)$MsT@I=WQW2Ox0`6P4k;bUdGN11|(<cRS7fA=n<16wU61$u?&0Ymw;Sln`K@lO>A6iPpR|R8opLk4eilbMx0^V<Zd;Egl5z{^M)cK{IlOxhmxDR;J~KRRXI+og{2kxg!h3FEM6_ZO{i?trjIrxe}QI#bu)V!e(;g|t892@Irzgt1XX)l)n5e-4%b6ttZ5$DI?-Am)6-324SyxUV+g`l)~YK;!19KaJ~I=}7UWGwi4p_ADH@M@z#SkIiI~VM1)T|$0s8F>N5Qd+7hxft|22MV2x9(+(f>l<!6Y@(i%G4MQbOm=IoF)6a~NE1>CFUWj|Yulr001J-dmhnV3!a}5`LR?372SCO_y*mxFWiQKYa+o(4hwC0atCWFY|)bK)E!=b;Uc6xZYNWI1;O-Hjb=06CywmsRJFGNVTJwIrM$dusqt{u#g$+3MIcVtMiVe&%b<eMzwHsfNHKxT7?^eWd}e!$FE<mRol+~hRF8(Fk>bATE!~LKtS>%ObOX(`Ab%Q`=7q^+~g!m-NUZ<c-A1aolZvC3aa0(RMnhj`&FFw+g{%0SG?Ev_WB1>VKz5B<+j0|_0(xI@Fq<7Wkrlbk~ghD8>vLVT39IQL}g`z0;r*L0EB3U0*aAR$Z3RgngI1`yU|a;8jk3ZX&d;_D^Vv(shl!ls5l-k0J2m%>+js`vNsqWS<D-_h-fpbrF`B=Qm;R0$6KL2s(JF$_{l!>dp*qv5nNY++G|4;ifsFk<m9|k(<>E=n0er@jBqrNdSZ>nS(tOf?jd)vIT3{21lOXyytNqYW^}U1XfoRz$U%3wFCS7%xH*<z{EVW;)f4~siM$XLslWip@x=)`qhNyY8e2Hi(ex&j;VJm~>L4^W-vNXzqeq~!n3PU61^VQqF>F8jeyh+4g(cdc1_nNnxC3DyO{DNM<2sYyH+o1!sms)<myMt>?+Rxb+fDkzbHP;sry#Y1`LJVr(!-iq-}gz%p;05)6~rybz3sfv1;E(xvbMfJNED0$k((Bll|`gc>I0&)!?&-U3%H>sb)`SNv?C_8W@%{K5DGFBvwbyLYnvrHn-wjGA_}4R^R47A?%kLd&u5zQOhOpEDTp7JFeaW)E@N$P<LqMp=o67@Fy3=ri3M{8N{JP5P)|{QeoOq?!1&EejpEzOx!|JM2(p~Q3$7(*^z;32ht4*d4PYl(Cpn}4naYwm9JTF@1AI612;u^eP5Sg0<|wKl9(AG@`@MldW2ZyLq=&J;RQP|NuQfj~!)hzda5~D3W8PJ0FXs_0W1;|NNRpAeLTk2<SCnEj{lI=9W6fe5K!r}04_RVShX5~5yy-Yt?ZKhzAycj-1O8Z_Nz-cWcUrPEz0bcWr7M+sASV;$mZ(_bCSQ~2T3`uwR&yXsJbe89`^;@FeVXo))!~KHZhg4EA^~`|i5{vC&P{E`x`6DVvO}di%*0SG*-7I`yv{F>!ekE6U3%FFmIAM!DH25dTJTUlR3varQ<a#M7k1)EO<^ApF7(F4$Z1q<hO<TD(-VTg8I)?Doia-;^Z;iM?`%EdDMfR%V+q6{kZdqMr`HPea+{X6<lfQ$TH48=RP+Far(LcVGWMhgRLW9Ipn07ko}nFA>xkNR)raWcvS_c<KgPtXTYt2W3syb>9z@WmmcswDilJq#IGij#Lsu|qT=d98^P0Yz`Bz?#b{_uPf*LmZ<P7E3juxMqo8=H91q^UnHi?6Y>#9rHwRr~IV~y>P+(=Cmwdl+WYBuDL!zN>t`FAbiU+79G69ptQ(IfmOd4sJVvgu5_v4EQyo~M6M5N~GgYaX?WOBW2a2;xmI02UaYi(M@OxaeS(T#hhO9yUYnprkCi8ltRE6mdqy+4sO)=l95fovc*Wi!WZ`8BHjX2;|(N%Yzk_qUm(5*(PG)h3I7QVfhZk{GgHEsw8YH;|m>)xPVJ9UZq{UI<G3Kygd_fk%N`MZsl0z<Gynw0-+E%JeyosMZ!Iv+8Z37bnw(Slq8hn=J2)`3;7k0TBV;~H=rJ{n<<C5L-|4vQSlV`Op-6cISKv#Dv-!RR1unLr4$ESb|2{o-2ez&d;dr$_ADfn7N7-SW-21e<X`g@2Xk19PgKEWM2W{6pKmrOH))Rw319;40CU<N09q{0{$0)HnA0wz8%p(39<@X<!LU>VEZbZxjy^Jo9{=rb9!=qjuRJQ(TlH$V0IQ(8U5Vq~ObgMNj2Vkmm3HT>b{fr7&vPaNuDE+Lp$Y@3lY47nPsg@YWO+COYS2%y(v5ftc8j{#bo7YxGJE?_d)Iet&g`RHAeW-ZrTLOP^mn&+fbBARJWPCx9<Smac`UJ25E~ORv#WrXoa~N$IPa$B#NSXlW3s)AT7?nXf)T9|TANP>zd_Ro_rht^?u!V7$6bZXY!g6als=Nhz-K)j1YGgsKv_ZPS>i%0aZHV`IqkOb0PoJOG{e@`+#M0#vOF?D6PI3=kQeB?=NM;w+n{Nez%G%rRntH&`23c3W7elEviY?%&NuBMos@)p6HW@t_E62Ye9)9RMwDe{Ksym*Zj(_c<tchqskwvcF~Z^$$u3uL>@G4qHJ`Hg+>^LbM^4HDvi8dI2F|uns8sp)0s)_%MlU_Ah!#cXs#=2|7rK@=Bv^HOdo{7|RRHLMBBir(YO6Q3P4r4T=%7L=gWmxQ6g?Rv7M>m&X%v~A)}(O5nZorHcs7m|8?9HE=;|C$FIhVb&txbFkFAxrj$oEpi$$?66@y$1D+NHczxNtN;HT@53fCg1#3%I>H~nNK!3Q&qaQ&C`Lu~FthO_zC6tkXgX-B>9W$XyCaKJ%b1S<^q_zuHA(1@Jef!FDpT;`iHGnH`miy9FYuEZ_)EC?j9H27I%$b)M+w}dPv)>tjm3*wHhV(ZCsM=8#ZzuqBzv$XzgzKC4c3gMXMT?K>^@zWHM13w4I;0=R|{y^*?9uW3Z{!HYhu%Aesu-nrzR-`t_Z?57&^BiCY5+@of<t)orvG#n8(v2``XO7*<z9NA;3x|me!;2YE{EiEvjG>7gznTfkMU@L0D69RK;{$uD^{BcWBDH;ODHwJ&C{1Juo5wPJwWV6ptEQVti!j0Ewp}jM<IA7c^(EEFP~<fgbok9~G-Y{Xf0?tffB+KEQa81h!C&Nk(F$S#exk=f_hT6HDsD}9E_E}cG|7GlKWsy(<Hx+xNoa<+b<k@6B%bZfp@0Fg|0K;k9|VN~qw^RH(Ir=o#UNjp4+RlEt$(2y)HcW}?AuU*kQ@EDTB!gqtmEYL)B3@K4zUUYTyGx5kyR8e1*+V9bz%+!{PX5;5*P&aH-6(4wj1~HGJgkDU<(xA0e6&lI9A@)(IW`r2?zxmAK0oKe{hV7PhNwg@8@|rqlDH%n(er6VduhdBYioY-RZj(f}rch0fr}3rvq%$2y+Wj|2U&A9g_u{Q^SL?0=*7<^tUU}^@eYd%-J>Dt|PozJ}c?AEG#^!ZlW1q&6{h00vr@{cu|ZUOm;F{x;H=ne0VeRvb5UD4D0GY;zMi$YuCwB;TG@AWAw;-N>@cZ+%G@S3WluhZrE_X%kGdQKi}~!P9v%856~svGZaljluue!#+#lWjF1blJQc=mlBo`+{MySl`Xw0ajFm*ZV9;<A9c2p$&}r@&bn=VV=lxtEyh0P@6cFe`_rRx{@Y#R|`?S&CpVv_{n-|MHxa&2<f7MBHqHsm?RWDf=Bfpxos&DOO^JqkZ)(dP_hutt<WGB)y8r5o>p&IEDC&(J3Bp*xe;b{A&xQJOQ=$nuG;;t_gS3%sNGFS^7Pj@RBK)n-q<V7Vptv^P_!%;r`$3yXS-2hiu1^TYVK{+s)m%=HI;j^Cn6XXE4xnIID@t|G1gW+1aXtLNwe<YlW3@nG3wfkTN3)n&KWK)b7ft1&_mlyc7;pb^#=`l%^^D+1kySBJjl@r21AiRT9fTP^geDBuZF;^d4$?6g1o&8EM;Llj$%zC^iO&SrcQz~-R0WZL_c%GZd_NNN@+qN_DXhjs1OciC(5i_lsf#woZOov<|w?}vmC1xtzzkN;YR$o9bQRR)4TKPmQH)Lu7EF+Ny%@tSgZ2rDjoO*IH0<cX%O?-)k7gpw@mucnkYC24CO^3qRG)i)th6GinEcaeyWZ(ukOLSgkGJPAV*%fMHSGe`#_X!N@am4H$0akHJ6Lk%Wl@WiH$+&)j(yFiQuV=mMNf(PdQ@eM*9tj~S2g-6%-W-vdOEq7+&KAIqms<ZSh!xil@(lxDA;2N3w39w!qu&U5hZm#s*$-oQud7m4HPc25;Di=}qOTyW6%>V(kp3;PrT@UfRfP+T{QN~E!P_!BS>7?<5)^)_eAHDnWLIJZ?`mXv2EKE(j~N5AVpH?aBo*+|ma4SixG%Z>!Ntj6c{PZ`=&anX+BuAZtueo1`HV#0IE6o9yhCUxJln%cQLQpOyN~uet20j1hKEH>Go5WEF{r1#%<x`djp0W#^lvqTr3ptC6=Gn%>&I>OO$z%C>wQARAfq9?{gMx|mrprWI=c2-S8Bj`BtCh}Ay3l}I&`5krasa8t;?{u=Rsd8u7;kmNIywU#*bC)HER8qOwVWyPytZQ1^}H26s6}+cFav7y#-f%S+|k{x+Ex(Z8{;l$gl_giKp(bT5=KJYzU?32T<(9@6U&5e3Q|j#et&;1*_78lYFO!ku2CPV6sE|m4odeC0f=~dKVYH*F*aHu@8<x-N1{sn0^cQ%kR9m&XdU?uV$*J=qNf{=-R35R5@cZ_z4y3?tgTzn80%TO*j=<V2gi#PbU>8yf<IRH1xxWWpJI=OdR)gXrhF8hR(<^JX#Q#u#Ga%Hn1sW`b5J>!A=1ZmKIfXb4LG=<>{@y)p?j@$-{y|naNp0WT-v40TZ&W5mAYyQ4HNTAzh8p8eBtD;EM-eSR0HIG;$Nlum$3&<=jD(khAkJyn=!NNt--la1IlOz<jd!f3W%xK)rmipO?-JE<=qWFhk%2tKplO(ryDVgY2%b-7~q3!Ju;6<N`bvpZ?DvPRC4@TTn#_0vW-`hI-qj2z_~_=)n;mD9r*KDjEuacgz~3IljEq^by4&$fppOPRGzT$9y2t=5CcT?n){ZDnlV<Gu+?p-^-dTaG)MSay4dl8;122!LkO`iacvkiJsyM#T3uX4>Vz>3<IF~TI22jyu(B5&JVzjBe&U6IqVq@<{@=}rs{GyqTsQG*)kY{a43T#6Hi@~(F4bX73EPK@)p+EXR%iH6>j@cF_%R%8YSGCmm(Oj;w=X<5z#t+aj$w&E36}{m2%m=U5d1areo5zv*LY?9h5->gAVZx-NIsi80{WwOOs3?4<Xy9d~SGbFCABoIFQ=Ln-5}j0_zc~2|-Y82aiZ5cCurV`5Q#4Pz7i(?7le<*yYsnVXu6se!DRrfMN0k-YYO^^mBp!L%Z$6d(QnO>jmrmeAz&mruWSj_?@wgZ^}frF^M#(8Y}mEHy`;eD{zy=nQY+U%)VWhw){#u*j}#~ppFKaA}CS3_Pw(;2zF+|ZmG94oHF?jl$k??Pn930IA*cNpRjuTFkO^J<YK52?n#5CyEp8BkW#^~MZIr3jhV(+WGmN<IU7FMmXVKuMNCKgjE!IEGvADla{QFXE{j88=;#d%uf#m?ZW5<n9s+1ANbbp9){8(Uj8xOe-UX=Cr0D%@iF1w>h9D5*LJs)F*ZjTp#Z?MSKuCie%$Sp>ExWq#Kz>rZw*xM0Tw>;zRs(Y8K|~%!X?qurk1BUNXWjso&O}~=S!wQuneU|>++Dl^ij8Ksf{15dpL?@0+?i<@LT2ftUwc*S1QT^VY&;zxgIxvO7R0*aQO^D3tl8vaQ7w?{LcpVR8XnE%B0IBHEYo@V!?SQl*sidNzf1mny)5I1``3cgj9ij&J_<#^8u8UIb77$YTz$<{PE?n*s7g#dzz6W!ON9%Jf`Hf=RMNNgiwzF2;}G6FFHs*1#;S<>FnT)O@0v++VP;O|Zzn#tF&lz8wJomqie%xlhN5zTdpOu*&LqMuJidnYs};RGmMm)wq>=2!&U%JAy}}yc+o&BK?AY{@Ow=wXAOk-Tf)+@GICJw)NH{DCG!M$E2omh}1T6&)Uzk;Vw2_=c2)?v6mJLfu+Y0D!t*9y-8!OWwQ-16PO2jJ3p!ap2Wt<oI_JV{)=BC9u*KHq{Xcr>lni&1BfEfzh4^Mpl-+cHEDi^t^Qa8*E;}o~~3gEVtCGY06PXv~XlC6*U^JAOtSXzyhM;APmC5Tw=ty~s3L+_f?MV1g&Q>6N+IdssgFn_fwq+Dv%--x?Z5g9#e4yiV^^dTgf%`P^+T8Vb2QN?1y0Asqw0^g0{ioiTE_x6nJs|mK-OQd96sR3?2EF|2}s6|(fu%%zWc(#qaWRS*;cCSz5e&P@ZEcH(jmo8lVY1>o&(77ZT(mS1ZI3fjn<dHbsS3@Y=grcRfb@FB9uGlPnXc@4^s7@aC$f(EeX=e^EvlT2Eunz&&kR0qqs<Z78wjc^}E&d5wH!ZF;m9Kq%Sr>Vy4JI8a`ffxo!aOoJ3o6de9Q!%I&07N8c&`p*k-z0BR^_`s9kdH5fyI{dnaMw|ahz2t_Htcba?>Vw`6~PP*n+S0Q8u?QgCCm0F4~H?PQEp+bdStV07+|2+a%Ri_#|ov*?6pZ5W=Bd&iFVCqM+HY<Sd<vEVm4-qEWUNJJtFmr$cl(N={H%s6AvX&&1wmM!yzep<L=Y9HpOYfMf@TL4M^um|1<rtv}}Yl_woBREIvfLMNd`aqR~~`15*0d`T?JZNUgZm_r0|4J+dL6F|&7V3q)mNoLI;@e@;Yx_?9EKWm+-7$ED=_K;3`ePo|J4*xz_%o@_f(tujLYB-x9?(><6m2UYNNG=FzDAC+wCIxHXiPCF^E*7oImSY6U^u<pF9!lte^)JEk%b$#g4j^OMC%7w<kcrgG3Zej8G<>0ietZxO|Nr?y2qOW?VU+tNRwW_J=Cvtf2Tw2^&;zGHyp3T+3PpZMV-I84jlO)LyKD^$Aas*0&rUKU(*VQ=X8qK0;F2?a$>2g4Er#LoMWkVVdzlJd!OvcP8Q@L}&^$CWife-e1Xt_8F@4Y`gD{u}7#DEtVsHNC0h5>-ls-9NgkV@307ug~g;kR7YVYCGb;=eYo*J!BWNJpx@oqa2+RKNuxJSKH@@DvwuBMMPs_{>y9Fdihcb-YeyeP#C%3wsC8KoEqR8KNkp5<f|^kl!eKoZV)L+T(-(F82EHZhjxYJ$}wL0evE!{4qh!--YGO&ycl@KuXeT&QM<!q~_bZ1M~V8Ku~U;t-4Ts+|aMSJ=KCFB4%w=_@2{2ugiSEcUe%3_67qWR6w)rmQ2ja=77W_{YpM%-6BmCS~s;ovLbP-&Y}v<h0JHW2LW5n?B+U4Jn}~)D;DWKpl2CwY#c&H0&}(r(C>Jvl3D+93C>raTs#TkiY&D6d+4b^xCL^vc@t=Z4mnHm8FaHn>3wJoXsF;axp_;C`IN(-WRQradZ(hz6UqN6l53KbYxHcf!J!~;nu{In(J6Jp^@viP8K0O>)GQ}?apf+fSmq43~Ps=yJzfbavfQ+@{HR4uTg<+aH0}47bBN6+6Z1pAzpZ(w<-qZhlNiLam8}bVUH!sgHbU8HH5j4cCko%hq{8rNku%QQPNon4H6YSqqMfZK#4@L!=XG~3w=o?gbo%R?Mj#geAKM2WaaBzeU8CyvUnx!kgO;T;gBgBLug0Ydo4E+5rRk-W<F{6PeyDK((Rv<S$+3HVnT4hx_$4(5BSC;)B8M<Kdc?lcC*(v$FtESjCL*E+hm8KO5<P7dI;YCCwb`rkW96xIN?BSR)DgsBViqXE9r%viQ4{sB>BTbM4j!N_WiD56rlQKsO=UezDpB4nY2%>H<f(_GvGUglZvG>kn9#x`FN2*L_?D!vA&U7JX0BlM-p`!{-xf#AQ_Yu%qYysLA}6GvYBujxx`gXX?k_E9*2q^Y9rQX;$@Uy%Ty!Wdb%ozijBwG(<jY&cw;|_%t$IMl@pZQV})fwQClpfwBRlcmKwRX1WpF=$dP_IMc3cSi`Q0taf?KM$l3Mx+eaH)92=h$>t$W~vhl(N!gLC+rbaFvEb)e3>`T|NR7`r4_{b5#piFv6&s$Fg{8ywpkVGwyR&pgeE^>3bL(&<IRq>3)HCjt7y3(H%&8%GI!4H#u_=``$>iiJ#&+kOIow#uG(tgp=0Vph$RvW&SOGZX=aHep-Np<|3x$O*_jpXsYYGZL3-k9xTZHuL1z+k7A&SAwKcSM@EsvARrY%tqtmB4|#l0!L-UQ+?wCAiTZf$dQbg%o31EB2gT+a%p3oxim_erU7OTSpY>yVr|Z>=qDC!cPRGjYp+C-v}2%rQM>&HVUY^(ULdJ%(#&vO2%xq*Fl>(A#tM0$Uv&L)yE=<YV$@0Xy->%;cfRTAeCJsy#EX)tLu|21UXMfJ=FK(M0l0s|2H0|Gjy!Nw2EANJB$4+W|z|E-v3s^WHcjx)e*F2EXnE|3P@9H(iQE}g5gYsBLIv@j@Vr@nC1mH6MH1e{wYS~1zT3OZLJ=(wM&F>$_gG%Gm7T7vV+n&7qn~~ILhf0PJkNhT@eps+2d?f%ioaofNs%2peO3byMYm(0sdfj_MWm<L&dmxYg)+X;;hy63LGPkX4G-=NL>DXE5%neG%1n}Pdi0U0m4%2OX6eH6HrQ*?N@zPRehzy-nf#8!O#RBK#A;|Z^#3|qJwrC7^yf;F<i?OqFYg5cZ|FrWhlZK0XVWXH*H&8AkcwMsC3XB@UD>_)~)V@nZ3IHq*<oi9Kl%~cZ?pH$~m8zp+#0|o+N^p^~>bi2N+A#QS+k9{M2x?<4s`S9c&N2o`(dY;N;iDaFw2$*u!%j7SxmtbFAHnp@PB3cntwNC@vtg6bih!0H1(&_>_pCD3X|APl9?MLn@`^j?y_GDg999TY6{tML{Jg12rMa@)cO$I>EqIPc~_NA1O{KbM7BAma2{PNj8Aq;x<$d16~b0hBFPyVskEqn|&zpq8M$S6r~J2OnC_8;|%O&OCry9@S7raVb-9?D$rNFAKx{7H8S8qstG_t&u8xXj7^g>X7!Z4LT(gLm)j_*H0lH6=EqE5_})mNs`>)X)-F~cnwoOFAeSgeke(YFG^!f)Gorx^qna6on~*fR*(vV3Veds5l||O`vyGAglte68Aj+VI-r1kmC?*F!?IJVgPrB;Xsp~HM%DmkSEztdWmRiFA-=K>7`<JRLL7X@RGhK4V<zdaS(gmDxG9PoKcCm>>8^Brwh$Ggvhu7_R^d&9~C+M|XK1p<?*|`9ch-TUl1hW)~JRKAf@Ym0hmZ%0!T(mCLw}(}42)ACelC^L&Z59%lcuozd2-OyM?wzI}Evp{}f)J;lxGZ|&0S-Y}^K0=00rFFlvzY*p^Z5)SX5@_7dH;Rrp<C8JBV#pyU)$|}6K=R`n%b|F<!ce?l;+uoZXL=)4-D1fR4C$B!4?6&y9q=hp;<pp2jK_Rk?>{LwnDvBlM3GYmawgLgB4TWGr%&g!bM2ewGto12;L6)vE>F`T6J}D?#unBfYHSK>`9i7=g;2hoqNz)*an@zI{f0mLa6KIXhodq>A&Z6Qk@Cs3~m4hne$-BCF$YFa`ch>3u?N&Ca=;-Z__0{4kU;Vtb&lmE#spaYAY|La%YM3z<iD<^`nD!mSG~_WD5W2P4?GcfY~e%)uQZmlN@Ofwu0W4_;-$ckUODxeM}QdhP1Gc|8w+*kzoyEU=liQsW|ll5T?n?Wb40jdw&%ZHN(f7Gl!Zjt!f4(w}nb^*xuj|C8=kXVuR6h))Ac`9~$J+j->y=>uZ9}?4&~R0kD=G2??#7S@R?@@d3mb++-AopL_`N@-KszcRG%u$T1C@F4DXA3pPFFR!g*cQu5_=HTW29W7v`KuvKFEag!SSNJ7OxjYfc~AyY>~!eo_9LVdF!q5=nZk#49Y<9$0xWRhKP3~WJPQ^+CmeAtN<0wWcxCJCJ_!6AAztUe2uoJL%Tn#xjRb+kXkflT2~&!#I9U|d}vXA*w5Rw_jCD$>BT?ml^kN??ZX+Uj{L)v7Vjo9NI)^|Gg^2gy`1C8Kqnay2u<psdf!z@B^KhW20lqCzrvhXn#9A#Q+{{8(>xjUckfi_fLg9L;J`Ma%v^9Ysoel&Jt_V&obxJ))S-<^Fi|_r$@C$T5$=5x{qO_(uig?>gb<mL@ooMh;^X{Xb?!Oj_y<zgu$LZPp}JK8XbR)aJ3~dq$x3<CDfT`D#ow+dK%!x)3>LDTmg|SJk&PAl=Aq8`g@;pT$DS^jHZ!bPzu<I#tsUCrJSGeN#vp^#B+8W&FVm_csrF#g62pdxjQv!7&ilWK)$^j3)!3W0#!^bUbmoIUdZchvQp$rNFc!g^o`HILXYAuuQa7tH!0bO{yZYr~3OtMK%FS1FWPDu7@b32<(0NXak~Balp6WUn4vHS!!k|w0bQ(K0LX=FS>>9bfgUYi&+Gp%NT-3FhR6y(dU;*q5q5NB?CjEK75lgHFAb`AT8i~3FAX+CAVeh67fp+zCFTWi<|&DluTql-36L(ruu)9J*G~=C`1z|(POd`H0t+!5V{jrwpijq-?<^j?Vtr|^Qg~s@9~C?EhD_F|LS4FF&v|>VjAqRa@v1=Aam^)SpULxgz!$M6`W9cdy8a!p!Q7c9mne`TO9jR9HfG@+#N{Lcq=toK?^lmS1{V-!jCuB<?Lt3y_LTV-4bpED0G^S<ZKD_r+$C=Cjm+GM=y$Zz#>Vy^8G!2Eu@R49b4BFN7Pm<A<oQIWO(C{gX<&$*#9oVqe|}`@C8&G@eCN?LEBh-W{oovpSseFU0F;22I!CNP%35S-NA9a=zwX;rro*3=bdV{0x(}dcQaHtxDhY~XOq$6ZWat@iBj+Q&4Sj)lskjL*eq<q$nzq3SfL^u3Y~c@$MTcxyaeTe;8j=8Z3`lpr0}Q|ZvZ{Pgo4Z|B4J$VEXG5x$w4DW>`X%T<1-LoGY3L7t`bG`PyG$2x04f?bwMs>;)~inO{<czdFRliF)f?U8J9_ECi<U7fIzbbi?JQfN~0KJ1z*QtZsG>)DP&6vlhNl0`%(#0H>}ux*zPCB>puaSqo{c=3dj<i5L2|HL{^$ZkAUI<HDzzVY{8h9ZP|83<ZmhVXnbpuCUJ-Bif|qbQxD+8S`J2CM0|i`<V2F(RCDI1FtPp{Lge@`)qN@5@3x6n!XUk70q!gk61FcJA=SX)?jen!MUQ80jQ?u3ro&hl-IRt~;BdX4ek__&soBe4$0ni@jS3&bTpUD<d_XImrqj`rZ6oDKPC-(P+qi&m<!OcItoe~EP>cwLt9D}${9p^JP&Y-HLPixFa7~nPt;N-ssyoC`B|f*UvtIO}z1?oxLj?%v@;0Y-53Xf4_5dIGXO$1<IgnT~gUu(Bem6;Kl)l5z3o<3aGRXS(sx@E3r&=mCRl-ff7{VyAC*m0O5>E<It&os-i+p$q^g<h9m2vg!IQFXG5@<k!D7pSaOQ11?_nnaAE&=~I^KkPZ)iz@jCC~svtp56AH-MO&UE8z@``kT2jK|kW<9pBl2tIVw8R04~r^9Vv&FHhxC8Gt{7xI>|BJZl~<^k041z9TbdN%Nhw}<LCa*JykPSzkkcrh)~Sk4$}k)ia2`kF?6PF&;g#?cMjiu5OTn@X0p4~1h=VFQPD2;9eob!=ygvDg;bV<v{xs&`U}Cza|#gQx3KJ4)F4+K_>gE;6}n;?pLea&&-{hfBT~uH@1=N*9D&ofN%#p4fvMYD{c3Z+y_6^Z(d8>i4>IownCdhbQ_^kaXrrX9@8i9st`Ezg0o3yB@UT=kpFgqZgvJR;0AOmT2bOPDVpVz+5+!4)o+N^zguNO0eFF+${p|+&+Ul?W1h*|J3gm)xl8i3#8gC^ui*G>N=m#M)vTQrKV;SwirsFiVVJ^hkD%O;&M_u`}dPi0j9|ZIixRa?;k>&Kg41LRo7!(o7`UN-VIxiPO8I)J>Odz44zw@pdri0pB!A^t_Sirb9b=p$=5Ta04b@qbnSsM?140o1zyk^^)bLC`vv9VT7f|5f}Mc6$*{vzROd$tA5ja662X)spl62I_tv%1GjN!@$rpLvaaFI(!nEWn<WTueN{}A?z@rNEV2(1uh*cm8eLz5Mg1`qX9iz_pnn2bX#2UdpKP+_;PgkTb#*{}b2D~dq$D?&onWgN$!N|+EbG;A1fg2nBI|~oAZ=`%XiJLvgO~J5@)R7>M35HYQ0LM?V>nhrg4bV1BC>c-?QL=|3AG@So2cpTo<HTC{VUs4j8nostmytZAvp<Curagod=`o&NV?Tq|y050phb*}jw;4Y_c_3nt{luptmxNkga*XZS4!R%c;Qk67Lodbyv|tP#Zf#mJ#`ofrrR-OK)93#aw@RLRG^-EvN83{$6@Ra?FM@2=D&1>3esrl6M&)d&>Lzzc22`e<+FFT<#kS2%dTs{j(WH96%}U6h+-FMA#`$s(NW5vohY?Q12hvO})pLR~UmT-~txGx+)A>m3??X>S<0=nLqx(FKUWlnplwg&f#Lo%$H^!pPJ4Krj@-0hC4wz68<OzAi)S7@tDXUlj()qFJvyY94!GejM;F%w?A`8~k$wF9Z(5h{guk%V(k%8PdZ2Y1S752Y&gg)=JeHAmqnF_3J)c&9)MbFdL*g>1VDI8snlv&ti5Gr;1Kf=@7THfFNrTv6E<^O7iMYz~p*(Af>xUNkSs#hlUtP)l#3<>;Gu$E=GSY}1E?6Qszv`uVk%ixaY<EL?Dfl+O-hfvo)H{vC7PL|q`LEa2ji%bNx{ac}f2qYq&(fO0Lw59@N9Ilsz{oJ7^eq2p~_%c%@Kg7Q!P!L1>ai$zJ_7-}2c*ZZYCo4@HcTRU#Haj8*0<e2v)3egG!Ic)-B~8(0#tu*of1QCzYocw8f=?|z8lb`_il^|)Ploqe=&-t<CVwD+xw9aZYav-zX|bua7#{gu-k%U{b<Iz6Qd(S+;JC&xhd;vBwa*;E7_x3DY6yk;np38!Li(Xb1YzznTMOS0Kb$Q6^;2Hl*;+J|<aE>>wG}j7m(s*48hgit?lqz@Dsb1X=ky|~0?+_!cB7-IXf1zN_Gcbj<J50KJ0y*~2ca+<Oh8^3p^^cdcnBY}FcBiWHhsAY$vw!I^Rm-7r|i(NA+q1Vvw(Bc4Nz2hOr8j7mRj;$t3V5qcrVFWp(qOtA7QcsOW?QTlnlKai3mwMsb2Epcex4b2p(jm#*UvnM8uBi!6I1_<O4gp*w~4byHYOy<p^$NFkm0f<H(h}4j|WvLJyd*_2L*Qh6dFg9#Z#3M4D&{9g}=5!qb9}i1<{wwxJIII`r=uv=49^2c+mvVWL_$Enp%`%*RU=lo|7$!L~DRSC*Wj<J<Zj@S2fUUObJbcsBYJ*rz#OkfdAHrYtfglXi}G*)Dsn)|inDka@O*zmyxW1%G@?0^**tK|htf^q{l(t3vj^ghWY|a-kX}lxw!s&|wHp>6F^gTwrGbYzw!`MaH71E(rGHTm~N)T`17qx3qaVjoJGBYcu<G!(Eipd}qCu^qq?~uf(h@0f*YxTi1laB<sgHg#N?HH*Gk)i*Uh@fB;&4ek4Ldsk6aLqKXgm(^?V<&1y=iI?|{0g_q}mFG3a))=`P}W2asCc*Ud#ndY;KmO2mzIIiV*2&!nhv+ARJ!9tZ76U`^+?!>b9fJz>Le|dS7uqsG09xeeJ%j)4!oWK_ZCW_<{6)b}jCND#%gyofI4q{{y`P1;zX$5ad7s^YY(4hXkS<G2Qk{5K0pe-EqE`Wxdae&&hW{Ag3tYBWPFRJ?2p^+}eBO(Ph?G`M}zga$l?RwGA2|b|<AOhhD0Mc2`UcJ~3lq!`K%e>!@eVVp4&EOj&kXI7Xu3BqfL&|W(3uV+m5egVrL~GE2IP3fk^_xy|T}E;BbFR?&{XCkXPt!Ef$2Z2dI<T~cvaS;yA~m|mU<p_yGx{iBf#DhR4}3agCY#{IMBdJdWYUeMyq_5<4$xqnytlK_yVY2{7(j;P9b4EDE>iN-TMApANQCK4arVH@4{kB7$-jQLWWY}ZRhemo#eC;bqX0<i?*CG#=%_{?5Ru#_AqXH<gMU6TJ6EwG*V>7*I}qi&e7-jq%QV=-WPg#~AO9(^Ek`msGe59AoQrhD%&qUD1OyrR@{a%>*ldO4F&YjFrp|u~(WuMwsHmgaG_IBxg0%<AT4h-T^ydtm^n+TnYtxQ!-8?x6-Fvg#`c8c(7+}7roBSInW;cb{$M)tFv~dK?qtX>pKvx9OEPyORsd-KAndURyAzuez;;pG@3NDyIw&(O)8Go;ZP^}vlV$%l%W;LZwka4sKplT@WagQI-B0zWh6K)9MGax~7S4^{Y+khH(Of!dpOTO8~le=~upruFeo$#8gAtsTTgn%0G?^GDU^rj^Igs`2mHfhMejIh4bDN&e(IZE=+)QCZ*FWNkbyibzl)Iuv@95bNMlo3yvWN64cnmFH2JZiwpIgmKTkA?u$rC=oT^cp72iHQqgQJ8myIH%%CNs-DIDHIe%@ra7ptkx6#2-taNTI8SsK#BOC+z_iGZoIF({L;B!pZAuyxZA~US9H`@4U6rb@MEtGezWEUk%`kkjWCm3t9vXGrvFgSrpdDQQ>Z$xa^9{_8-o@gdm&UYl~pVBdkB*=2Kul~8O+G8KYVhOP7BlIj85VE(H}x9PZIS?=)`FIv%7rx36itq%ddFXQ3^MeALvkThv8h!7XG#q)Mz#{#Wy(r8dn#_go}PbXVt??B*L17JX}*?IL#qEhGNQl&51<Rf98h=v4)2uKyOm7<~1meOrx8Op|JNmi)szJDiWa9_OFKoOS%B)4)SHn7DAj9K+d%$b15u)9Z`W+k+hOw){wJxrXroWw|O(+HO&E;curkDfN9h?szg~EuePLU7~OlwRwMa)fn`+B&koGd>aNrS*ujKLV91fO$S;kY$xs9||7}1~3?_NzmdY-bscXhGdG=|~l-S^K0Rs;Jui$r&b~NFU%bYzEGPa-`<H5N$yYiHTf?_xjDUQ;}V=x(&gb~Xrcah>**jS}-Qj|oKmZC`xgha58;SGBt!Ur9hop6VU#A3#HQ*uCZi9uS-A=o4t0{*yaF6|v*N^ct+tQ_TQM76@?;D+jgiA1PA<mfSpsaknLFS?W)vGyKeMm6&y3dfg){2G&4%8_0-LsC?SlNLWj&IX#vBkd|+x0tx?%OG`SRN+9#q_?k4LEKj}+b$mH@FZ=X)Z!Hwsy9j+pADdZY(~JFS(Qm8k+xbQMSM8f@RVAG5w~@nF1im%y(Ws2l0<Uffy_LR96C*n#JrX^h~7zEID~KrRxvnm`hS>@4-)rEw*R<XSOm)FR`IStpj<6dJRu4MmncdF6K&y4oEZK=l7GM@LSFJ`Vkm&%q&K!uf>DDrkZM5?5PqA$Ws1vwzp{xj)zF|{sd5G7OZn+W9Gl%pq;aN(gnGu0Jpi(5tM%xfr!=fR)dbQepaKTq`W`#9mM6nKf$uODy0`~MBX$$aHb%Kk<c|_0Ci1|x#$drgR21?6F+;-;EdVxV*T;W37G@PVn+pChsY2^+v!xH_NN(HP{>ZW#UV9zE3}~-f;jago=35f<8q9@Jy52GK*9#EkF;5nWX|bZ*570y6D{>1%KZ7#63kmdtTXF&Zjx%?KcM$Y9SJ5*WY>reQG3S_~Q~W(vb)@LRII{wVXshMHtQ4#4$5F9cr$Den^?`C*UXd*LmAE;tG~B$BP4g>nuwfJ7liX`z-$2mazRH1rEOfV)?Lr}gRLt^R;Vm>p6p*}w&=5rG9x&|cYc!i&<1ou!*bcMer=fxHx?r*~-U)c<T_N-jJ!dn8J<)>@^P6KV>vH;mnH?7RM5R503vx{5n1AXv@+`r$jF#N1mo5!=|1%)m=?34<2sVwabyS22`A?2wk~0@Bg*h<jn^`d(48v=#upE~<V8uSi#N4*sjTf_)mG%ev%&9$9ACrw4gDbO!$q%JJO<gRYzhYNp)+4N+XCamKl5|b&e_)uZy)!A}y!tqp63BMRMF5K;mK;3>i5dvhtR8GH_UY(+el4W^=DG*;KFuv$?0Z=9PiL58_S6D^w&dZ>I`V9eYwc)ep2W|y$X=NiCQAJeUF|uV0IfZG{NC<Jpddojk=VU|^AlP`Z+vUC(vEm7dnY1Gs00xwz%n`psEDO1-ao;xV9IAvFc*kiSKK9CSN&hO`_%B=1%-D{^!ZHot_aM!iOsVj)1zLXY)ckpSeihGbv*$NT$1yJaxT2$*&(9Om0e!_ma;kW>fmN%f}gVqArUVdR8FQr=I_kMqIqiyUY_UBLO!7BtY0ra_4n5iCeUG>j;^b1210Fal0J6<u_;OGW3X_#${0-BgHI%uySpsscFEmyg?(h8&T!O(s|qs&PcT;uov=goLKm^T=**oQ3Jf81S8Fu2PT3L$jz6)VpG|6iPE4QqHJD`-FE5sa6uA`9txk6+L`(Ejn5%{7S11f7P8#IoWj0^HG-j&*806+Dh4p|ZSCWV(6)X<nNqa7fT#OGFRX*;)z?l8rMO0Gc6+A6ZT6c+W=rpVr;y|H&Q*Exl>idP)JAXD^QYhPV@6a|dJ#h8NXWO!WfsxZm%i@H&WZ<WVL5l&#i5f$w)G7|Z=ft!S72>#|)5H}v3cg>w0+l?lc0nfy&?&?cE5d+5d2JClc|>icPcI5lVscbI^LIR#0NJ-HGdy?2yTWO_o2>U-vm3}mX5;F!tFU4Ymu_o_8dap10G7{n9Y$)tBjw6<{{l<W)U#HcLWW};{6-1P5xi<GNHzSH$1~Ew1H=1Gi$<1FjcY>IPx;MDIW?SmSK7i}p_jytA%H?Y+PS2thaiH0pLKm0v%Ae6QXrMSAmH8th<H0j1_5ztu4c!)!yhsqaFIxDWfW@32uyX>f%-z#fGrkqNcmL~rQkah*(o(@yqkS&gQkFlsn4bqA2-w3PbR`GJ6=iKQOrMdNEv|ugF%28UugEe2ASWLOh3VI2~jp!$2ks8UbG2qNgvcTEWr8_1irF^ez;YUOb_l<2>GE#cAZutHR|gI8#YyLjA;lJ!FP4M<ZZU%{r8CeE9?OPuy1Olhwz9Qv<p!eyCOMD&3Mmavxq3W{~V_`b`rx31ggKNJn9P84OLd-P?R>UgeY^iK)$2HE&SPzenn`SAqv%s^Bp#Ld>AQR3p$4O#_YyeMkv9nE~8mM1Y??gZ=dHbEn)>>z~<zzhur%}qHiX35+brqF;(|ZeCogdyR5zH?gAOs!=a!G=<v%}eU{t@ph?bqvm;s(7!Pls+-(n;7*e!@JqP5b{|B@$AO<)gifD?Yb9ZdCOvtSx?`tSg*NFTc3x~xnS@2SNB>*3wp|lym3kq+zJ%H%&8#%-fgqVZ=%@DgW5J{J^_SwQa3NLM(6ftP#M&utGXpEP7;<Sh8%Yfo6+eC4qzbTFhPxIp3dww%F+=n>I52q044vn^Tuc5vfB3R=y18G@m_~6a!)L~-%rJ9;RiZ4jzKa<t$OOFW2@f&U0_riVS1ej5$l&3jms|p-Fy?A|v-J?eAcYjZK#3Lf(N~DSTYMLC_<zhXC25%F1K>gOTQB-ES=55w1y0gWSe$*^CyrriTeNiJVg142-iLpMI{`>C{lm;2%;8x1PLLSZ9t<148$!vB359d4Z(AG*31T!#sVA%dDsk%TVAd5rK^0Dj+bd+#un4B2QjltKz`WhOXsxwqhYo;D-9@vjz8d){51vO$Ik@7fy@IcAMQ0Xe$Pm=Z2ToTw<rhbXgaQL^Br?zTxy<}MDbUVvx*Gew=A<DLQPyRZE8x`TfT=1o?<s{08)CE?c0O%u*rnti}#22^7?hCr;Vb$dY{_l(SM8j?DF2XLB*7)G4=y^qJFA%YqGeneGDk)*QX;v%N8n8Io1xUp?rJIvyo1mr5Sd(xZ@#ylp@`N)0IuGtK8=$%yPiDX=1Y6GF)0~a%9HEV!Tn)788^UrOXOgLsv2-t#A4@KzCat`9Ngb~VO~*z_D&whj=Eef}=G>v;ah$WO-aP4eUal?`3IRDOw>E`n)OC~U6B>$<#5XC<mab-ZTp9>tQOC*nXI#lzghOAz=|KNU)Z=stQ<fKVnx6<5E65YIPL|o{7>RUHf16wkZ8ELHCT$aeQU~bM6I&H4KhY%x-;x-h;;7_1#kE6;WzHkXiNZWdY6p}mfM!KAqOdtQYeT`&*xVwDgUY?mrX#id0g6Ymak(2tbF0m0)v@UfIaYRS3EAX$dA%ygmSTdU+C~jtOeQHC_$9_N5%#-0Y=ug3)^UlkU;ihz=HsKshyQ5~quZ%GAwO)vNShluDCUlQoE7g;U?9j<0<5sDeOm?w&bHyTt_B*}84DlU!GhoGbKfAhPjII*_J+<j+}v^k>%so9HZwbOFsdBDwCf0Bkj%P&$cGT1Pp_SD**$$C>r^McA^P~GLSV;#4h7R?3N|zMTO>FcobZc6h1p*h?|0b6={m65FR?ppam%$AA(KqQqe~49T?OW(b0L52avQeSrh1i)6_(ItoDb<lsViu-^9LUDDMcMR1M4B>v*rfFpUbJ?FF1-{vWnnNh@~-;9~g7i$D|>!4WV4bZvgQv@y|fGYt-q^)Af*%jiIhHE2OvD%T$sOq)m1*1=(Kvv;Sl6K&j9B4)Ld?GRR5ClR<{^1)gpm0)^>hNc%mTTkC-rDn`w_V$1nSAWCR~?fZvf^hqWf0LybO@F7Kil!uGG406V(^gRl#u3rNz-l}&}VGA=~Da3j0hA;VaPYDbWunJ_vwi2Rlx%1ThWaKrV)J4e(WudFwSyAj?SUzy1R~PXf5H;+xk*}bJ(eZxzb5P83mxmB<=Wha1vMlbFzqjtLv)*PF6USc$E@;dXjR0(MDYlq2Fo7fmWqry7BI)i<WsxbqgwM;1maU|p(~u|xT1mYR--5jEv$FV)S0h#`bR`I{4wu(5(*efp!00J21~*XfVyZkvT=>X$QRKFLP@aZBcLBQp<o-8Zh#?jBpy&0B?tPBi%WMXhsnF-XQcLr8YT6;X8ija+!O!KagW{x3NZ(XE>P(Lpg>xbRr6Y8;Ym%$2BkW8aq#|OfIZCjk)yx*Bb{S6?ZeT!I#6jPv*)~G@K(RshSMOCM-|3dl9IQ<Na!{MuC^KgArjRGL18-k3gh`2VFnh+WQd7vm1O}xQOyjzyWb%DYolnNvUYrq8-9_xBy4mb#{Der6{uaaY5AA+R5#7Q=-S=>bhP;nOR&afvyyx$;`yU)(()kU~zdvw5*82SSsuT%QWiDID+H|27_QpLxiV<=!ZvCs}czZMZ?@o@CAgK26*Z39x=^UG+mAKc3LeR(nzuc_QNMQ-V*`iftY!rVR;QOUWAy7X}L*2i?5W~0gmIuSj$W}-hHav8KHgKbKm*BK?#|GkMcX|f5ZO;-9CP5t}nc@NnZ{%~G;XIDa?VP@;_cJbRnW5PamPjzQMs0CD@w_9rFp1v*<vQNNo1NHoKT_`ATTVYXd4_5F2En^&u74o&Bvf468}Zybc7P!U;5n(|G*OMCqewD?Jx^R8;79VM>q&7wlg_2M?9*(_)q~@B^=Ua}G_`J9xw_pGME{h=V10ri9^TsR?6*DK>06_M+hYEL<zMO6PZ`Y`tO@wD$d-Y4wYlD3_<nJF<+aQ#xRuR^V8548_LA58h=io6*09_WE9Aq;x|C5TQ3WX99HNO1jy&p!N=|yROA2i=AYHh=P~j})o0aN+csAZ2fT9edN3ZXw9cxxdU!WrTXp2LwjapJsc=jkzW^i#1hd2I%M^XTz>#g<@J|@A3z(6?C%b`pauW@u|UPf$w2f0WAkcaG5?2ROGXTt$62NW&7wcTWrwJFIg4nu`GIDfa7vXhD3;D}ZRSg#N5SgP`snIRc9gRlyLTw!lLvc09e#};Qu-|=b)QLOv0=1<g*aG%fD58z<1!T-6?j#G-@U3r*ufins!<-e`3N68;0@hvl?+n#3ZrzA9n<xWLGqR;-i0fGb_&L5o`N&lUfrQp`I!XxZp@-RxGdmO{KbmIK+!@8E)bab3v)+B=e!k3#<xvYm*@+oN`j6`3DMo4>@#I|c`Pkxz!gx86}dw^3kRbZz}(tQBA_))`fTi4|>O(LBkD?B6WqfFG*erO9Q7hS)WJA=~U1^@F(!(3(SMpC<#1jv+viqwBKpfYM4BKW8b1lFiHps1~T1)z+b?jKMZTV%*pWE26{9f3-sihfTSlk2OvvP}Oz;Rp{Yg2ErNs*ybfkdcr%1_xZzRVC}R@i>a@@VE`E4{l3fsSJK;SrS-P5wQ%sb$0!>v?lo=(BR0U2LB2&Ab^B?%dn=E^LIguOH?UNMg|oA7%;mdnq;!T!Whe}4{XQ*S-y474YNkOfHDilrVST$Sc5s}zQi;n+ER(TWqm)6?(CLb{w$a}{&oui2W14X<o1g%yzBrh_`XL1HC5WTuOk?kZ8k2Rx%m%5wOcHcZ6)7!D!(9%o2Xb8`hlD#;A(iOJrw0xangqsPZ2ZCQdlb3sL@@#D}rk#ja|Dw$goZk9fPRKv5%Sy*N*W`?%ng6)NZi07-F-^G{(n_@by}r5>1y*ejD{jb#_h0%&#bf1UNLe>~PcOjWlIVIz<v;@xuqU?*<qFo0-OSYSrb#_dg8zGSm>2l^wt0qUwzp2$Cc(A!zw-z$@>`RrbzRk|-V<Z_WX`Y99YJP=*VLrc3NAg5M?9(;1=107*EpPDk9N?hj!h&j!}3nw6LCu^yduQ$Qs4-ORv!iIW16-IOFV_e6K)H9W&QA^V6lIkaab-rRX-PZnib4;~3@N(jJI0l3y~e*(>CcQZ-A?mCUE`xgo#9CNz8hQFmwQm4hj%~9)>J2sR>*$MB8NM8%2_%~q$kBNkulM6MC?0sV33qHE#+-)6##$3!-c>e5-F>}DR7LM{X`R1llCfe*PO3AezuWY?Z*P99(lTbJ)U{pM_)O-yeJC%3f8Z|)SSqO<4P_10d_)*=1IR+f*L2eTfE;TxjkI}rEqz1{ODfiMWksNKrb+AwC20SNZ=0!rOAIeVob;aHfWT_13V_GrN3qhi9f^#GvG<HH^QKO`Me#Wxln<+WblsLXbkmOU%K~Z=_rQr`sspWtS`Aq1G*{B2%RJ@e^hfUgIKVYMA!v(juwo6ud=St;FddBr~w-#pwDj;4P^q4erP+ji~hv#%UMsF;9Lv;v<=qyyYgJnQP$TwV-bB~qUtwBvW8-!K*;q8MjcAcq(zLC@#4vT1O0(t%Ar8Z%BE2J0n8mVlAJ<pIY7bvCAqA|>&SaglScY``{w^`(e*(9vxIf~O<2$gv`ZD42!1V%wnuc07?Ah=l2vO!TjLhX!<N)#Nj(BF%jDm9Wt(GoAYoUFB%8y&hfx=P2<ZP~2R2+aMTRc};GqESAP3m`fUq*RHfi2FDso2WxdfUOH17JYzh<5JOVdBXd{B;ooRp&6_x?K#4WfuagV(hBOe^R4|=F@>aM;sR2={}(od6=zr?P^>|KhIBesqD?j4@-v#jy&zMS+A<_0T#iqi^IV@G67n#kSk6brbvdb9oq%s!*%T|J7m_E&vof}FNWa75zXz=0?4%m#D(JlVd^`09EABZ6lsv#2i9rAP!puVNLL+MAidJ@2kOyRlzqfP|=|eXXUMMk2D=bZEd-!`TGBgk3&|&#^6!)_P)qd6_vRnZp!uObu0bK#KtGaM8q8-AOUsd&G!^XO>1ptDK3NSU*gKE<(ZN?fdZ3-2B3Y3*35-l6Q@Le0KP(V~<)Lzzz?A{u9HL3-scr||?9x-RAUT_(^B>=yMGM@bVgN-S!0<%o8k%$SiveK<8wKh6{46=c1UTz=T6dzk|;$lU%7qH`$VNanA&u!_kkw%|b9nVyqdp_*ISUqQioX)AiSmpRZl<-dUABC|6H+>`{ijCJSv*6WAJW}!^U#0<=28?iEn+}IjTo-6kWc?@=WHkgJQk`3MdcUC=TlHO&;uGXj57d1N5<iPx^sKFtR9&Dzm0D97&DkQcSvM^3L(MwDli*qhgsXj<<TSMm8RSCo5D-fhK6h?m1g^#s5@~oUw5?J;mIsez7V95|b3B95;ZY2QWmVHv9W`}VI%VsS5a<}?=XM=YYN|$DTlJJSO-Rz4l(-h(XJrRQY?4g&cDz9+_8T32VvgzB>Z~pydv#8E*(T7<5ZVuasDQG_1Y*?yoJb>RiA&Xa(l06KVPEj?fTY35&XN=tBNPn1#+v9qGdjK-dSM~UDp;<l&*r>L0H%rKCb$lgX_JiDe|1h~aj;|CLN4onGX?>&G^XTWP*js_b!&#EHTnTkFNPc_IhN&_#ef~aq9|Or!LI_Remvlm{fGM~0kt18gQe$am}F-EL7F>u7O`erK;UaXmmks`Pwe)xlYEnCz{m-w@)RLnvHwB;useY?o1Hk{$8`>@IEMW_c&&sS>Rbg9zYo}=YuX#reRUy>`!+x*-3)rQbwNWbNpiYh4u%XS+L)8m*R2FgwJC%`9wHPHg~Dku3<SKv6xpnE=)OH<FtM#tGuYk;oSe$e*xf==SK9!b{NU=6^TiH(H}WfKUxZSzp#4mH{3_DSTYqZ7fxpyH4mSb{{zfbV=Mb-7a!10aa_aT*0#`<<3K9Wq-T(?p5Dhk9P16A|3<GCDKm=4gW_4M#o{CVkfd=U-jgB6_@^?%VGBbktGD(?IN-2rlxk*lu45kcR0?z=q0J;FqP{#Se;6!1)gFT2qwpAlB7Ij7W(?VGmFiaE^48feYc=?469p_o>45EXJTF2q)@jIV%jNT|-1H$zt7l-1PLL8P(97#9StsInbwjmoRakHqAj58I%kq^_Mc<2F|^SG-@+;UVR$p?w>P$6f^7h+AKT>CUG5quTT+hl5xsokiPNU<go(3zyVKn=&F(8`S_L%wvp3F74fK@o(UjO5!$piBkE1VKdv4TQu1fZ%PLoizoKsFlD0(*rYzGI&;yPLSnv5NlNxdK;=Kl~tA7elcB&`ApB+#J0>KgCq9uj1p<<CUrZ3)r&DFQMUgZE)j4lMG`-V3|C<k_Z11mgvkCkeN{8nx@D_+7e!90xMvl{joX>aOd2XQOlk2Hb?R`qdt`GqrkkCcOy}!ho-4-P+;q1&ieqi=-PC&bWM*yU_!m;&-E_;#+csyM$(ybq_&{J$kRamVbls7*a-A*PDl4<i)sC#SvsSskx=bziFR7)k7Q)bu;P-=p3H#51>pKk323}tLFx#Na>#LmGU1z7L`@Nmcno^-qb{TGN1oB)?djCpm|7asAdS|XF-^G>wUAa+;EXrM3wyKZa5h6~o6;%=(hzvL$%gHzyQs+{epQ#Iodl<L!rr26UX_6{OUO>KETXRE%`QpNP+?~X_ZM9R5H#gs#VpUb;O<7aBt=8gk{>8B9j5v|qhr!EM^(wbcs%-kY#llh>vTEdgeBUDr2STz7*%lDx0BGSj{Vr(84&+~pO&+K>;Z1OPZ8kqlJp|W!2e082a9#-k(?dYwW0(G7oa>i1AmMGIA976AlU&v_p;w^-PRXm8D1e;xoDLdX?`bl<RELF_hEfaON(&Vg*9Lzg27|%2bVD(y%*z_cCI$_Bpv5NNt6Ic{JWIiOUM09#fB~7wvoN)C<b;nI=v5=Dl1x)bgQ<BGoQ!;lkbi43kebYT=AMxNoVs#+Z;q74k%d>CZpl*d#AU^-UBgsQ?e*d52j``#t;TGd?&^uWtkgGYI@=@wV=w?PP*6}L5sPHfFbl&t_ybbq?JL?*rqRbI0pYjoj)34snJg54*wPUSz~x5*aVo7O9a`hTho<YvH<&WpL%@Db-<kZA3yUJso#1%#rYYt<k{UH!Y}6*&By4__Dje7hX>%T+L>BK_iDmyD#=lu4w}+mu4Hrz6PQqw4a9<%za&i`UK->IM2rY)TzQnG1k7uPZI4&o0(V+F~<7=FaRGOpa7&G8W-fonH*Om#BzEj>~@X^X%Nuf5a7oLbgpHz~E7_=nyL2yRfVDd)*b2J+oZ=QAM4&-~o7JAi}Ie>sRgM9z%0$+F(PE;|hG5;!^7*-8|5;;A_7vL92Gd3^8V_A&Hj)*-jBxc{I%}4(J2ZV5l_k<Ij1SJd_^={_?*?V&y*|h`NnB!%BQg~k>XTwD+2&A*ozl?*Vxw9}x7G66<2CzUttA)S<Y5bg}YR_CZWx7uIkm2lFlf*525N%25B;q3HRd@A1;TCU0Hf#IjgdyiGb_S_cGa-#Qlmo%;bchwz!4h&pZG^E!(eY_Q5G2#te%2UQi8_D*-AY&H53T7p33BwuK#g^NqEYP;VMo?iZF3%8j}z<>KxzOPY?3-`XMZ)&$yZ80OzwgDq?_Rr&|p$}2LTUJOzrRY2nR>wM}^u)ivB^KEa`mR>x5m&<vL?AFgsT!%^Hw_@q8l~*hEP#Fc5h`;Q7(Ko4)FMV0Ky1cqxzAukTx4@mBJopm5iL;2g5-rL_!N3!<l`RxStJ8t@;3X(4aG{?vKo*21|oO=6G5RTHJl)z;_BRLp>O!~`0vp)j0Aw<Si}aya{i^Ncrn)~mvzvUrd^KFDLJrb4VYae`HBxn12|C;?vj9EZ6_vVQ;_+}F>#-7g#jPG~=oBn&k!0bsq?ptBC(RVoPNvZEcS89b|TRXl=_F(ScAA(^^jLFgBc&lKEuAF)9%??r`U3=SZ&aEPZ3r?o+EF`Y|&QDkb_E(cEDQ=oSoD=HbK$zkUJT4=hpO-<zF#R-ge+mS~|8fX?nZKrbI2Xidf^v^EsOkXL<ku1|ZEOFH_<o5(UL)uU~_?MSDsie<JL4T2A_}4^;&z6wwmV`;ER!fm*(3Sr5Q^6_t4s%(c<JC1{Kusqa&BbH!xXaN%=mgn`O0JunWZGw2)$u`|isjWq$XuAL8D{gWOmrABbzH#y$Btis?m*)TVff^*IaSd~>nMOA6s2~a-Y(h|WFsI*VfKLiPv8q!G?=$Z?m8;Dcid|()ch2U^sI+?e-;^inh9EMkRhO?pScuu)uveZ2$Xj$&r+#1NmP+j{Hi@ybihd>{$W7_CQRpC?(QxJqK|K9#*)fHlP4i^dl9+)2&TDd?z<pKtobHf9<Kyl&((MwG6qQz;;w2koo8@4xsv#g5?`LujAVu(;;|iqEw?(wN+;0<KAmwfy+8h1HVIq|!M1Xv4<Kp3eD%=C4K)BqAgblG{7H+v2pA}6YHtYx8I}qjNU@^U6mQkLnR^m5*8@A(l>=dk+_TN{_P!ZQdj{UiOeRrZnnVvjQVO%gfgmV5O)S8bf6L-c4E=AXSmJNY!!|4qvsmXxn1T+;1rfRfPu@)x7QUOl^Lh%XCkQ+v_ioV2WrWL|Xu<_+(==ltphHfH$A<HSpk)+*gVqHpzI?Fl@4j0B2(&4a8eD}QmNt4pQ#*j#W({owfEe4__>9@24=LoAz7fq=o(eyp*BvPli2kFxMId(7^$?X2i$)1~2uw83Bz0)D!(L<45OaoM@+laX6b$)xpCBEl*^XeeYpSOKX#ESw>8?jfT7FX8V+t#WPVt2Ki>*EVe-^$HE2A1MAfWZUJuq(N(794-DwPlMV7t@}i@+gtYlq8h{@Hu5-Y{7S<_fMbfoy-_n)=!QPS>`cY`V#V3+A@nfv&DS?rcC^fIe=&zL%wGsV#3p6BQHq!FSFDxn9eDs)<)w1^ulgmMZ60cL%MjbZtt8O6AM#h&9%q2%GmkNn!NZp}#XPp0{Xi1A(7=%M;xC-dsXtM&Bkt%c}uqXO0liQUxrphIB}i2Esj#Ck0WHI1*eqakLt%*nZM(_J@OaPF>BFMMJBIAg^Eo{z1A<B|k5tg;sEPK5FX)87R#1qF8a_DqKe5?2s$e)pI4dO76SUQ&=Xp=XadPb?@zU0LMpMHo2<_p}5DT+Gen=gw5!N(<k?D=H{lE8A)HnRN@ET>twJ#+9}?CL`-Wk+Wzq3*wb3jrSG!a6(I#gXyVuaeVy^35mwqDyCYu#WO=$kk?(H)a3X-0Llm@23aL0K=)C45*ZiDAH=D{u6a^*q+%nHV(Gom3T%mBuCxsRa6P!5Z_=%w*xj{*78ScRt!9bpEC5erIwmG?G6@RQ>>%2~);~ZOkcy9AllcM`d#=qr$Zf!eDg~21pJ;0BX=O74I!)Fu4T!a_l^Yl9v1*jY^q3Epbc4&>{e(nNpqoeVo&xfRjwrdH&;i)(umTtiV+_;X@Q=b#Os7$)JHkWYF?ZRvFYwAu@1d_eh2oga%mZE_vwxm0OM?Cqh6o*#iC<Pej@hzb^$h4)Q@Bm>HD3gG_$rm~+xd+8jifAezx7f2Vk_)JJD@KlevFfPe6X`2r!f_hA)2R=x#BCar07s>IwurXS&L~OOS_b-2{{Jh4JH1YM^7&?epZoWLvyLer3%wFIKfp~^bc4Bs?JhPW<vkrsk!2(Bm5|(bPS`qsik!S8a&?`fHeH;S(Qqo57mtq%au}sF*h~oJUwRYvDS_Vk-4zesG9>bSBb1{xhXp-_iW+IlDeMRnK3AU+-(wDVvI#j((0ZJ!B239)HLQktTUkYP{J<jvVQFHw93<mXtjhK9>Fu;92gijlNVtRwh@&^@oIxF?85y)&{l*s&dFD64Ool)vbY!M3g*lM_Tq6H^dJEvBZJXdh3BzH5en0n6749K}YX{GD6??1Hem!?Bd+>sR7BX^hx9~vR6gYe-DQ5KM05oEg$Oa6$yt+quR*fMN<lT4(<E=%i;`q4SGc4$aQEj9ajBdG&bQzX?AuN&>&`*hq?FN(S6IsIxuAp$yq~xYWC0n@lS6lidi#CW}rgUk7qman$#8x^aCJ0D~L}oFt!89T@$eRR=kb{~K!rN<m{Anf|of@WP1#g%`aKL{8an~DL(SD-@>*t<!&JFzDZrgYccVAra7!WCB)@2eIy9xgZo3#hA3#sj~7Tc7N+16Ipe}=A(x&$DkLbdTvswgrTUC(M%#l^Co4M~KY8X&tW7((KJi8Z|H37o-7nw@(s`HWJC%v2C>E6NYaSmymUhl^a56rXfd-Vh_c$LSrOwd#EMK#c<6>gg1^+8*gxEHLLP;AN8`OPr!(R(1@^2$OE%wTUEU?%*&=VL#d#Zfkory_Xx%c(m{r!cx-x+MjDaXH!BYn3QK(4J}8VCP$?lqXh%gnXLpZJJMA&(68t=eT|;H_WFbQp3%LXK8|6Gje4B7xXyrO*d=T$^_@drwLkekBw^Q540dx8eNPOOx;zTm0FE#=IdNeq#^tZ^p1J-`kCRmnv*<3nI>-Chjj5ATY^og9Uk;Mo&b~iXb3;&Rg$Z&Lp87~(n#2DD`d)!A0#L|O^hj&mM^-F~mjn6~q{Wn6ma<W8)nkQrZSvL<j9&&{n@94eY5dRiYrREt$R72UI}ICseCSM?fT^oLfAS+JJftt1Z0!^52nZ8W>nX~b9$+_FlN%pU0fh|CjB(6lY0Uww&GW)q82>JFa8^6KGCJzL&`6{r#FH-_y;dqyOi{_N)G);0+mMk|LoJwA^x#Mq6yTfAE{~Gl(T9S4Lg!K&CWVah7%Yx1^^4XPed?ga?aYTMvmcK^)2s@R!{oL|zRD>)(+|q@p^A6YEiDf<j38(iNywDzZCY=XXb{2Y8kCNPs!T9nA>OeVtwuu<`V^_Y7F}vfN1$k${aUAyca!n9AZxQKQC3mcelPr5!+@E_Y@ekX(Aq1u!%wyf%%H?*Q^d~Rryp&%oXN(s$5q^x7fpqMTcSi;58XJ21*1L5vT|idjDk{uz1*hvH(t~`o7Kys3XaP=aT97ysER<1!!!9+Vi5wfe%sLJY^d}jgJMuX;F<qQ)QEtsPx=wE|CZ$Q;WOolc7-MYAaTX|;9SodqW54EpxzX6G-+=p={lf65G)2(h<dt)S*YFg+B+&(%aB*YdZy?Ft%b~Ue!oN=vWu-9$EC*w?t`;y_!zbIK3f9+TcwqMD==IrCL!3#Y{^Rzepv*NQLob$>->Vjl#rap7^epKr?r1jTzMf<p#xO+1dtSx*IBa2K_>yb9x0L(+k7U4DPav+owtrc_Svd&(1#LNo5Mn{VMd$%7oVp3t$!Ha?IBnujL)g>*3uMJazMC-D73D?6>3F*(dI^e^S%`f57!t<F*VG8DF!Gp^u-_pGA5>Gu^8klv^YFYk&Ra~5cK#p=D#zO+4n@of_Ro66{t{sJ7#I^x-1}UHq1g9Fb1JR{J!iK=5+^j2SWCC$#3W6W3cK)dtYzYk9pX?9)QN`QCVGJw;?H%^a0$ZBu?9Tw~m&13`(_B6g68x3;~D`cy;xlT$1DyG+;DeoB`y5BfKP8MF?#XwS#oG5IP-6*s@96l!!!UX*(%!@N0q)xCI)3;I*LZA^Fn@tdpb4Tf*V6k?_au=3Lm*mA#?}P}q>(oM?@Gm}?Y^ScBKgb*!whR*MINi3hb=q$2>|9h1UFnKFX;z9XCb<>BBO;Qg2**gXRi*{SRd7N9gYoH~f%^f5!-sknt^S@<0IQHK|ebGiTp?n$4lm$LWQD2*GC?ZUDz5C!Dp|AU|A1kcBPeB?J_j#BVrfWtJudZh(^>mI};fLq}b#h#s@!z1!M!(b6{3Jv9e86EXy7Jv=}bPX(qB%J_-tFRc5EGTkg6X~i@^-w<n*7`JD;O7f<%B-~ma>XcidQ*|X4$Z>9kh*m_d(ZI2Z-Q+l<fLy6cK2t<Fd62JGsc6m5|uP48y==G<>g^gc0P=dHr@icab5x9pJ9}rYo3>m@|wbq^vU!H#XU22ZYTwx8SRd*mHEOAePZ)4&m}&b2^^89K{Q8!BHYEo2`W9~oOw|B!<Q!ax$<i!jP$;S9F=hWl30~^R*xHjhC9+%s#R)KEE}uw$M$Wi1++#^L!MkpCCscTJP+(rHtCp>ujst9v77@N#O~tr^?1XlfHoj|Sf`Hx&pFW%2H17}Am#$|soKlr`BE2(b}FG#t5NiJo($DON+M^^u<&ic$pdqR5DRyM+fP&CM12#oR-cu22UKm%JhyB+tz?LP;8y8K8JessDvf%DacgV*V<@2C?@<B*HPMa$H|*BAWvDvx1l$!(`hXPVK0~HcdVZPCq`Hg8WT5`dJz8^A;QF50I#e9T#Hm9d4KS-aQII7CGJ+=g!@p-=9G@Y>kr|3JQXnl{ukJ3~ITUqwh`k3z3y3dQ0~g*zE4eHtUrpqb6Om7mw)~yI(;FYGV@K>}w_VrS6)S5CO{wnfn7c@plqqes)Mw}GYybIA{Zy4#vSV6kRWNrjfEulg=OP_0>QS0%fTbnZS2GJar<ut@qc9%zqZv4A-c<Vo@E;b_yjCvi0&n~YU=tcp$+Sd6E?CCCOP#yVU!oZ2V<8sy(G1v*>PTxfCoxRv1+M?BqiGH%Dm>KH^l-dX2=U)+>m4VS;&42{&ip6AZRpQ4!33!;inP8#wpvA|Co97qmrliZ*2df>4IY9<*^Vmm>WGHb_$e3-I<$;9#M#u9r+GP&IGgTa&))nd44pHAT2K`(LbIkXQDVeEMekH|gW*G!ZEYYEkK00iI=F*t3=z`KUU2Tk-prX!`XUX@sO^_r@nF2!wKA#n`z~kYA!Apj!1$WdfFOPxTTEg;xYYriIo7A}RiuWR$I2Zo>9T<n%?9?hU8d&dryqjbGrDD7=1tnczS!^LTwq)XF32W{$UV416N`oY1@8Lv$yoBh7K<WFI7?N?M9VJhMk|f<CrNuByj4Fosu;6=Br*5Lp0R~SNSFEg3dt*bf32U(SxoRejzN7`0VeZe+u4?SGy=``#h?c(y>xo6p6O3i%N2>!t6Y7N&Pk+wznZE?xZA)$v=gD_RqPRDKxhJkwChRrMIFOMt(@oYTeLXIPqDa*CKX?925$_pz+;mtbZ#Drvyg|q#t&clK4ex$^W^JWY#Lw7Lf1Xyq?#7~`R<sY<SRH%$ao?P+j%g=7V&9?!4>ho25X;MT^UvZ>#+r~4~aZX3dcMx${dGOY^u6gyRDBl&QHirV9S@~-xyNKm3tTyoGwWb<he`s)WyH_uq?d9zOV%o#CM^_h7Jf=r3G6RBD7c*2b7;ySX4k8puM7;`<!sG(HZ*M7E`85Msh<6^8u0QL?@&wl?nXwrlbhRe^~(H)`}#6Cczn+*OEc5hGgh;aD(o_M<Q=iirGDo=W@GP-Lv19)_!k>Yhf!TPP+5&FG8efSv77K(+m2U3mgeT=3X6G!Grxsn_<E7>2<SFF*DH(vpE#Z&Jj@yfD~dbifV^t)n>=jxJ>jFmM^2}Tk1;^pmIZiP|V{-1vDl#)Qi>URFOBTrpRVfXH)Q<<*|qEc~_+p&dZcsg6W?&X#@8*%&eLrV`ZeT`S_nIpiSc`coF>P>WkuogZ_sX2&Cx`w=<nBv6zk@g+Tz1raYjxOTPk{(O`(enX~au<K77iq7qdWD6o^<vX^TS6&qW3DrHB9&<u2d+ETD+hj02ONi%E2-8x?`qm<15qhxEz89x$4m}6KrC-R5^^Byd8$d!^SSkCWpU`}LF)xQs*&Xalgn1oBK8(qRjZdz;B-A%w?i*ZJC(3bFTeXEN%NRLn8_Xi5}!Snc|1R@9Q@%Zo{tV28-E#Jc-dpyNouMYU8s^ei`^E{0-e2j!S*k)kE8g#oemHVVwdKVRfaU>k#FRnOs>sIo!-@_#U$L}3O?<Op1pGtdXIIvnffdOwY@$!cjN_P`NFoLX0NuAs0bgH|J5vO*frjb0tN8987?vbFbc)M9J6{XBiAH)}cH<t^sgkO-s4~k>!gVO()NzSk$sqXu_H+=a|J@oNIRc%4hft<uz0o!iqP7E=3xJV%_lR8;g=MKwpAzUnl^5YA%l~YlaJgX){TcoWNWi#L7lPIQ<=FP@V`TB^~@pdnR$B79Qh$UK||K=zlV(@mJIWv=kS=+@Dn5_c2?!q^zO~miR7{@8e=lqGGP5bGsxI`(mkA5I}6c{UQckA5k&*cHq<#eP{5cDC^P_biZ!4|9Exz3cZI&_Z)3D$@|Y&ZHHPAM+-0sUXqrkplg36a~(&)Xl@C0|&SMUZ8{zD%l{2b_x|wr9i=?!C)WtkjJb>>za1w)t;5$}T+V2sIqd!_=&Up~5pltnkzt)^bo&&EK%!?5Hz%1m*(rLK93zh6Y&$j1#Kdk?wW{iLJ-vgM`>BM>JKzAza!r=^>e2^AoH1fzyV#m0w<VhSkdkL{80V*vFU!J96J(xTwp=L(RH;xXF2*wrCuXL>**2D${>#&!*rg3mqlI7Ag;w{gP}Kq;@@EnnmzK*TfbGCgF->wIw)`2{>W(2|EgdL@@V2240_e5wjD`d<&-E?lUT>tm%CI5urFEdb<h7;Oiwd&}?fj--ARxHB!SeoQ8s&cMPfX3`aS?OZMa@T)?uxcjcI00ph)=DRkd`KDD9gJi1HKcB)RMESn)-uHctbFi4(6z9|iE-2^O0mT^KO&BVyk6i*?51U3h(!Z(3axRV(rJm3q#;~m%CxG8ahgI(W)8&Zqxa9K}^ebG#>*y=-;Xk5)Qter%_MwD<OA4U}C{zwj(W}Rb~iaR$fuoiUnf<gj_CV|)1@R=1c%?M9d4cBs<jq(UQ;_g*}`}(}lX!@yh7#uJz7qSOI-9P0nz1H=y9YU{CW~X~k;@W2!?Rn-8ds&w65&$Weq4PsCI)+%&_T4Fgw}aSJ-+w}7vmntG%<031C)H71kR7w(BCVpfq24o>t?jIe@x5<?IkllRecg4#>p>^>bfshYv6dl8Q*+Nq5)_`z>RHI<j=j{+ODPltyn=Bn_N)ij>u~D^BH5tWIgc#c`)T{gY2ALui0Tc?1oCQQ3>L<JWq@%4MEQ<m8k;e+_XBFm2}?d8M{1J;!AJ-|2tWt|<apruxo|2Q%GMU;bbR&u_0-pOF;A}=I^MPsA|MR6DJdyQ_Fp0i?Ykrn1Yjiq9;*bC1a$<T%^`<5>%_-HJ*RG+Iiy9y71fChOo2;-4&;t?u9c`6Ec+O7*H0<sUCr!Q3?Lew^IX%`-u4nrhLy@Ep$ZaCClrZ9C8An{&@v+#YwKEHhpf7Mr7m{OKbfNLtr<<ETy$L(nax~9h6E4o8)^eb?jb66xW*<_EY`y8-TD(H6iH6}E73~=NCGY>wwTdc>Q?lAT*Wxqc!&pJ9L!UR{$RtXZF`$(otGL69egyI!m}~O{b-VQatC=Ltz;$0SaV~lV|yKOl-M}u@TK5b%Q1Ji1*KD-@@SKRaa>o1!e*b_SLAi^DPrUHOB)&6xuH*_#frqHo-&ikJ%yRfwuxn*iLRzEYo30LsSc;_j@=-~b#+)%-#GeAn@%vMNO5VBrNeq#Vl%$8?{m8^c~s2^8$Z*q=JG%lGQP{K*N_FtbNj|v`+SbL-L{^jsf~*1?DZ0L_ddtEVRL!#%H&+w?m!)V8>bJ)S%9d@SrVFnJalO0X7~#M;elXK##$K~ct8>)P^iN|4@Ct&7>om9CMGJN%gC_E2_7June10ZAzRLH0AUZ6%Xt<+#D@Z75T4*fm2hzf(HxgK)sY=qkRUp64=73*Dq0%8IQ9HroaSU!xCGr0VSvheEtUo_Kop=1=9cKlR#Hh>Q&h~3`2frZzdyC@c?x7c)xD7ALp6J%MHMKxXu}2wf@+{yD1i+dAPA5KAkf*bYqJ0TdZ>tu&fl<s8`QR%zkx01BC?v$YPbvr+BVAw$BHkC@oM!;blN2%r{x}<U8$Cj?OLAm+fbEjS7cxH`A_}&TDg#+;=)}m7e~XHOTu||cs09T=x8|3Mst_-@ij!@*S_)ApoR#lAvHu;E=7b)r5Y|Z9BQ~qrBYE3T#QF~c|E&sqZ;~hZ8DB(uJ@+H`Gye|IJ|&S0fHh#JR%%uu;>s`>Ox|pVXRSV=hEPy;XzvT##xle@PJN5cCcthli}{1hjCaoR)r^m9FMwikR!r4^0{F7Tu`ht!I8nCFcJVk8Z<C~K3s)|i&F?hNO*YYpf+4&_XY$92OtZK2D*_#S%BfP6gU9M$WZAFDFzxyxK9g(iAx3Y0BvlXV%wgn4ogI)?cor)j*g3k!-Y2|;P`O4U=49tDw2`FLn}ICKIh~5|2{5i<4k0^|Lj^L(`3)z6#p|B!}NyE$+ltR>Lc?v=F9iZ`mO(&ZmK5gzBgO%Y>3%h|5<8F?pI{YzOinN|DBBaQaN3Bx!dojYh&w;x#ns*!`yDo{CGK4{}a9Gf8$T}_C|kQ)@(l&Ge27~nK#zVo!OpKGaD+RqW*g8GTqn5>`csmZ=0Qry%n1oGwt@u)ITp-zUDKdZu8c9Kh?EU+i_8QTibq3&wfor#C+V(?9|R@+|Ige0>%dm4LqX9=C3w$#K$QJ<@H@;?%4=EI^gp}Ku|<wDGZg%xNLNS`=4?CGP3oI0YEUIXk;=HaH*hSnp`9SJfJ4EX(hN#AA%mIHX<Z|fs_%MmaWEFYD2`LLN1g*5q>p73t(IjIN$(*0tAw1iYRLV1&_#anouUpta0TQP!P}gwy*vEZTXx^+tvL>!>FB{n$n`BQCn)}d&j9*+utXJ$HDP1qr(yLr#stn)^?Io+hXRhb>dRbL=Mm4Yw8W9Ow}yA6-%Th*~xlTOL9ld%ec*%luAkUTrGFCWlvqz<+i<=-&im#QC&`jye{Tx43F_weWmsCS%jEdvrkRIT>d#T{I!VA_)(a~u~9S4VoL{t?KogKu($jAZ>w~DKhq#P?zihQX3<KVU4Qv`#j=-qoBdx}Nk3i`qi^Hn=9m}W6c6L+>FlNN_V??N40>*6s*OxoUzj=J@m3+Xgg!Kl+T%(^M2U9!n0FIy(O0<_*EyMaUDrtrepv3?e^8B&&JW*ScI&d`T-Y>|x|V}7je6{;%YuWsepy%+vWajIdMKU?7b4KxK11c)9_cT#WU;yVAYa_Y3CIG0DosZv!i%Ttu|#MZ!-<qo><}HsJjVWJ7Q|MqRGxoX6;IVZs&ZHb_KX$k_xZDlkN}|oq5xz8<N*Q`h~xppRd_R0v5OKqMAY7{Mh~Bxxk<s*NGC~2?Q~3K{mv+NGfbZHJJHtjbUtwrf<i~6keTuHxmVKCc<>(LF!DGT5hztkSdKx-&|N$bC18bw0~kON5H#tjP2c?-?LMX1yR&|YGEEyX>7(Y8&j=eztd*i2dBm+*w9!v?!rUSxFxLsD=wLYkdH6T~){u&1sFso>(#M9A=%-_rxA)Ca-c+xSUq;gl7r)7P5|b0Byclz-X6Er8GiQp6SCx<hKs1$5*-%0`)^Yc>`fM#5bI+aJ8`&--{dDy+b?rVcYl<DFS-tF~*id5ns*RG?P7K|Yy+U;*=G;w5ndh{Voi56Gm2lcLDzc3>>1ZUPa=QXou8JZCrna;fVn8?2C?^_m+r^uUP9LC@SxQVemquJTu{WhxgK>&|^-_rHh<LrDUg_J!lAmy-lJ?*s`WCS?Mbd<If6GQ`J~@k;q|wxqs5@$tF2xyz+ppBxdlX3-{iToMs&nB)t}*5Q)L(R(^_u2hG;hAV_p3agIh~7M{6|}7!{<}~x3iu9;w;A&8K2fLvwxw};WQeqJJnv&Bv%bm2M5bVX&yfdA(Sy;p=c8q59N*ezEEp<(BCFmZp+)v-<>n}4@?RWP$mv01PKs0h$fQ;4jMF=IG7MTXwcvQg9DQS8Xy1&B$_}#aA0Z>4Pe0nNx?(_QG-YT5C{%9NWcMP00U5fpaCR800FW91OyKnL<>yO0R{~em`n&FNrV7o^57Q000j^V8Z1~KAuvG_OxA)40sx2zg1`YJf=nJLIIxY^-Pbq&&+a|T-mddD7}naW+c7t#eOoKH=7RW#>c4p3$iM8p5{h*z=VuX}d?4)E5Ql~GALfXRr-|<Vp32&yCdupvEh^DwhR!RlbE>XCm7E(kK*xS+jJM$&F=XVc-}Ua&C-dg)IuWyJ5|_xc3306D_1=kk(;1p$5T(|_`t)o~_YM(BzrWjqj<0B0XHNT^jjX{y+zfFM*?S^$z6!aN{@ci<iPRRQ#$VO01$dW?OzAh3>%H2Y`<n{my%w)Ma_2pIrnai9lnmog{kijN7^{vNslOZ#^YWC+a2QZRdH}}Vg=&kzzIme4;as-+fi%Z-=0~;Y&syt;;vuN0T!W*Is|P3_wo)F+hx$dl_IvNG?b;Ock*-bKwyNbep>707^Z@--+h}TyulI2W<1}Yuxl&<@ruTJjc7ZmeUWYm;Xz(@FnfRK%j)}=w6Zf3&(L(d<@S=ssf+VR#f_U28x3}%LYqK=ijTYrxR`*M#-!=CA(miTYP8OANv$2_<GwjD>7~lbh0VWs*fPi5D1Q-U$Kp8tx$5qb7>;64Wd{k3_KlY76ZTQg`A)$g!U{r>I%Hxfzl2p88lE$egl5ef0#*<xcMfLS%wvy~-0MlqX(4!v5A4O!56#2SeUETkg_}C~xo$DTQ_NA}V4H;bQ341R#T}#u@q8go3%h|h5KQTG=vK>kQXJ;Bk2RB<cY_&t>HvfV?w1nEox`+&I)e#b!Q{ocYNtF!Yoz2tpwV5$*ADI@QAh2Ko1fpQUf(8p5U@(c0;J^b2DS-qN1Tp{z2}m9|h#Ej3(S&Tmd8$kZ6p82cBd=r?AV2^j@toSE@q_8KGu>QM^nR*&-TORq?ql}ma%rDYzGr^+y2O{}O~>Z2`{#da$ywpzUDQyUoQ^gxMiHr4L?EE<;iK5kc{99D#qZF1IegEE=Y4y-pQ=GE8nZ;fgsfYHDDS^U6e;3<RxO$e<a^tyc8NKsQ6fA}2b+b(X*8RTMx$Dy;d(yOtb-aYk!gpp-j>@jhan@hsf|I}F-2@`N~F_Iy^TBiOGLfy$9B!>_4ihCJ!ZD2=h#h^(ch!R^-V^x)~21XvjHT5Nd!Rv;@V+re^@`rnwO`keP)*i`S<lRzeTu~-~Bms=cYdM>s@T-#cMUCY`szPcSp#Q=>?}^A{eK4q9oH)#+t0ng3-WzXS4c#e{4LQmr&AtX_Uxv%>`SHCW)kTElwNlq^+&BMeVRTn8S&rYg^`M?f)g~vU&3Q^kYgrrT)^Ccz8MZVCcGfX5v0;mcGy<iR9>N6gCbR4<>_?xt&&`El(eJM=74?LY3kSkqj9QqZ&upQ0+$`tfTM#*o&Upl%?jQ{t;7FHQ=KG(>YC2YfA^8yEU2TAM(77r;bLmCvo+0G;&c6Gjviy9kQi(jYs2xBBHT;p(MUD8y793)b0%V?D6$}EjJiuZ0TXE93}3VVzSola4Jkl$Ifo)CH2O<94^z6rE1(dgY!T~H`!)4MOFRQ9(;ILDetF)5hpk(GQMMLw$BouRAia2-Hs|U9y3>EeBD;+PAwztRlSyn+1N6gj-wb6(_irfo-Tg)CoXk2H;IHn=Qu#2u5xqZSadMQJ~0pD&Nb9#&c%qM7H=DO(D~dZ!|}I!#SHW4&##*uy~ecV{xPQF%(WZ^Ju320$ccxd!*U!F8xJ+`KrJt2)`<wtl6lKt{`JVo?r@}?nja8mAqe9#A`YcHpblUjc+NTL(L`7pn$*aKgvEiAAPXpQA>*pB#8qdCmGfj46)hnWVX)v(>f7p#{`L`P1HVDWAOu`c>s)&t2xTNR(c#!`{~d1K*dMD6X8T7ZD$r|2bR@OOPpBwqR^VMK%bg%BOdu{7_jo*1q*Bp*OsL?2f<<|#(BYs8&@)sR7*D3T5OFY2s0-0^;U1C`K_^{gxz;dT5U7hRjnljeO^wGR1H@Q{2QfSu4ug`Mg}M%x!8lOGgi7YAOhh0+k4HoV2#E^2E&+Hb4-h1P$ZCb!m0;0WxNwxx(9qDpiiXHtxNvCUi9i-4R7d0@D-|cvWYa(c6(GeIPF+1J10=&W%!vZTsKJ7gu__f6kYalkk&TQA3a1#OfDy+z=<%R<P)uk-&;&)rWunpYR5+X2(;trqVi2KG>~R8uD4-1Nw;QO&(1w+8LK#m)wKmC}BuxloA#q|kk;YmlQa}_Dj}8k+L3yfDIR#OtphpCPoQX#Y)c^)3!U@1Z>K<3|a1jz9brlG7;c<tjk5cDynQ$yREIv4nQYtcWR4Ni6%>@gJi4LTgfFO&&3UC|_BNd24$0>=9dt5G5EEJj(`T%`c85Sy$1{fR=AVY2AWXY+?65<{kdr8Vp%$8&;r|zV`jw&@(W9%~{lHhZ%X2{uEDyyS&CQ4oAosP;_eRJ(a5hIFf^JTN8P{F~hJ}&Y6Yz$R%%KxJ%lJxjZz0>vk)nafkq_2h!CulficI(BSOYX(xnE2SGG;=vAYn7fSUFvq61giPew);ojpE9L*u}FoTRDnptogfn&WKrNCijDs0r{9hujwFe@QN+J2sqWSLhtI>Wn{htl@TLXTacxy}roiC6nMLiQD08SWv)jGeN6cS|lH?OM)|C<}g85)lyubHjc`ha%7Zex2>v>!pjtEBuf8^NO&?nbd#(rk`{<-;&jGl{_>zs~_m<%(4Gk1I6exv5@A}cd;|Gm<^RhOkus1=wKLczJ46UffG6QMEW0hY$$pg|}2u@651X)5~5gRtb6e3GW^2v-*-f<efECLjvu7Y#-!s)&Dao+B^Tzj&E3Gk>nbw5?Z)2j}{Q?BZ!E!H^kZPelQu5FvqSbWv4G*TzKk<iwn~F|#h)ZyD`sNZW?$tfZ?F6`G5$kQ6FeOA=Ca*P}Z5Qz2-hB`S+mad2hB?6Uw#G2v`zJRCY24jmS26H?>|bWyR0G#s1`4u_-Ra3U49aokMulWV&^3b~i#hmX0F#r$m9i!0G@UIv_~i+G7FStZ;K$Y>I=H2J8pD0BYX79Y!$t?c(#{)C=QPcIrX@?>U+1TL|88M)<SUfZ>q43Cwf>Am{b^O!};Iu-v>uFwZ(gE4O$<}{XP1Or21q)BvMo1^Y($7kY*l^>gO+ud~9UpuQBjKg>!3QHMg?hb-cl&NiVX^k~f^pwq<!lj8$OZ^D3MT@--AkGj4AlO24^Ewq`u1Wq=R8@pQ9TFa!5$gTDUFzR+=er&=RS~((jmQd}_94Vpdo2I=v(XnBYYQ1<f&!7dNvvt|{XWegl=QdL?v(hXwQju<BQ0A#|AS4L9lSiRx(in^s{*J*RSI>jD*ylhI>SH!7#NdD#PN7E91#>jjvv&436%>_#G_Cp92f#h2pVdLB0@3%00000005WEYM=XVQZf-GH&+HVc(fq1XmDcZ@hx>nEs|S{@rq_o;xNIZ+{{w0-os(b8Kgunz}HC#6aAF{dcMK0QgOe!z{U0QmLHwV^7pH-d2uj<Lv6*EhzAx|$8ZC@A+bI4h1TE%6EK1d*gqMD1yjg5-XCkxGr^%hWFCl!v$6$6OAZsk;e2@V<jC@G6kn*vs#nA8xE&WWUl!RTy`UX38Df+;1%mw{(FE6%&YGcJn;q*87MSJN4ajB%w_x#RpAoF5b2j9K$^&iLS-WflylFfUgttK$Uh^ZIYGd9hz2&8ot)NuVL%*Rj5aE_|Pk@D)I4Xl`aX(GZatiAyYH1b$ld%Lnu6~aD4WI>IwLVu9gBhw=5lHH>e(eeWyn`Hz*E)bxZmW<pu<Vql)b?a`g0U9kH7X^m%r+)scCpV>&C|pPI?3LsWM4C}9$SKQAE&ml6*E1C47)Hge0d5udhL{23_D*_?fN2KCu_lusySP01o?CLo|VpeM|PoX@Adf<Cf!T`>vK1o7#w0)pq+6}F>kqx>1G;+ZHAM@D*Aw#YiCJfj!9}eN7@9_>n@ZAiIt2f><L=x{-67W0{Nc1e#J7HhMBUEbb&$ie-w!%Og(^#?Glq|`8`fd?)6*2a{*&%pX)U)ZUL#W!8s6d4={^xzH`EMn+8L#OO4#RXWDg~VL1q1pl%O;yf^a1CJ9mK$`3scw<bZwcH?+6juF%ftd_BphJt>9AwSQJpCBrJ_wDHE`Txvm@IozxW1mn}BoaOVrIbVxic7X<LjS`qZwwa>Q&5v*eI-SB7P7Zrs!Y}Ctw$zNQr_D##Ggh5Bxs?gKvkn5oL23)k4=ZKI}ug5ssGp>?uz1QVIIP-$XrdgM9U<H9rQzG1C;@Wj#Zj2C`{O`q-PIAra?1@)oj$WAY!W-G+sw|LX@C;>))5-P{p!(MGc|J63+)~U|w-zx-fMo8cz=$XBy#ME9^g0Zf2jdB*c&sA{a-^)zDD6x*2X}cb;Erl(>sthOg4uS`Jgi9m;A^WqGgXj=fm3v1{{=CK45kIyKBup*LfeiThOY6Es`GY>{G&PmS$k*RF$(mh$M0O<~>~v&8_*B9U$!%_g>8+7E^$tAH)Sydf|whnQi?l`ZOUOMViCm(r2z*OaB;=n3<saEg79h-#X!>3oLTGa|=7MI?>x+eLf}Zp^`s_vbk-CY|0LZyMzil@c`AsMIl{2|0mTSZrRP4no~%eLRY9y~AKV1`#px?x^c|mO>%ZLMYI2QF3xoDfftP!K9ogc)IW<m0jA>Zoxi<u~ISaI<!a~4*gE5-drnV(pW^j_DZzYtq*z1aWtz*=EO31h4xKrn1bF>lxrH)$mWbe#4^;tmZcupfTL`HA$mr)fcuB;?cQ70?53!03Lu$>sT6E-Y}yWoXzD8dqHB(*oN|m4MJVzKaiQ36h;EtIjXF3jj{Yr&1C>y<{=V9XhlV?fS%l)FgJw|PO-LwxyN_N^2Su?=*7(yX%9fI%D7X}*i&K=HqN=|bu0JC?L_q&_n=x4aL@7#G9UAIz574H+LA$sp)Sh#&T+|<uTh-h@ygdP<ruAqLU5%*^xpOBSXvwWQLXD#7DL~OMcsN!5GT!@f3Usybc%j*nHR~IV_?5ly3l%=gYGpia6E+Bfu%=&x!gX1KaW{s246Z?5eTA&O4&H0jKpnS9`8W_Qbwq$BUGuT5Y2;|5|8!OPB!=T~Equa#rTIm$c#FqL%u?hcv5VnQT;OliQ7XT-FnuASSF|IL=qwOcQ15t<Y8~b89Iq_xNE^Q$aBzg)a%$zX1Y5&I8bj=^3Sn82QW~o6`@Nup;r<NwT_u(0$fuwqXt6m*1O-R(T~?@xa~1cwGT})<7tIS>nwJvRJK}hu2Ii^hK>+9G57+uoC6^e_Fz{Dq^O(NK<|1H6nso+z#${1kN<oy}$>9;>e9Iv&@Y+a1l8gmYd<{L5^Xwdv4`aKME=!4Y(EL?8(;Ucn$I7jM;kacnKEI{e{#sKWzF&w~P1@`-d(v7+wuq!bj2{!+tb&(4`-8Ou<~(uuie5W*(-KSjeJ2Uj>?i7PW*CW>Hj7Jkwn1zvAIeOi!JY}Ah|IpPD0z))^?R<yE&9*TDir<*8c$9VO!gJ-0>(4<u9!E8;hxkM#uQWZIOtwzIqsU7{%^$%z_qC>-~&OQU{-+C%#PNtfpK1q&#<;U;5_`9R+Xc~@dM71VW7ibkc=;+pykZVXqTKayeuOfFvB2tq2PvocmjiRWOnPCQy;Iz+0$Ez-Zf9+T^hJvP%3a$<Zin284SDZZO@9?#_B}Q{6@!!`}TsP=%vT*zGwJa2ueF|ncP$*li&W_Ng04?Q--_DuS5Tf9Nr8;|G(Op6OYSNZsVK^M84YA#WP|W%gb&ho-Cu~l}t)}>CyYWfIMYi8cqf8SL=y{nZD7a0TvObhEV20sW7IY!05@P4^!-*qLF2N#s1wpJDVr0c9N33<{XwS5hy7rZ9H(y1;q_Qntg6)MG1@3_}#yb`W&r#9OtK}m~$%Lu5o_o>zq3^->d9UP<<)%S(@FF%dv|moZ7QByZ$sH&GNTp!h<_$nt<k1O!+2TrZpQ1%hFN!7|!<?rzT*sPTkaWXi{58+cWuMho#s6lmh6(*qI{WM^dNz2=Cc9V<uLF$+QLo>Ch;&>+x=rvY~k>Y4#ujnm!+lq|_;%ZPdFV_jcS6u8<iT(0vy;1A4V6zDn<~asPoM{Wn~UL+>zEPAg2U{H#YSKxxe^kdd(Sz1w9l?F5>XjPo$p(j#^rGY3<n&|SEM?B|eV;__hV?@unez4*5X3EC*h0-!u5-HRpCBP7<~*p=0>a^XcD)u5cn4rY1!(`UuNYC8+pZjh*|-O~blCY*SynPa9An&vpoi({ZDLTa$Np=03&6XPRfyvo{obStimin@tz6W!9d)l-jTn>SD8b>Qs5xuIFw2<1;SgfSj{v?m>blB{dwpRd=saA6+A+LtdZy)v2~$P$wWtpCL~ZC~RKR@(p~9!kh>12Pw9;7_z1GWM)5!CyniX(AlepiNL>jVsY*AS_8r$KvbFe;m!K_2pO^fQRW1_Qh6`Q1d2uo@vz|h}~I*MkNY?cVXKX10gjM8RJHU_uH$&OoZ#V8b?{Ks=ZG^pFV@-=0C3f@3RKsmFH_YEZNi2&&z@AE*}V^udt~|konnqOVrd5$c9sbfknx>j%RsncV=C&y{FuDXywPKV=5m9;nDSUH+iOd<_5Z!*_!T|BVKXHALU}{@W_&`8VbU6eq2rAk9aq9VPcBjT2WYP+x`xoTs>MZNHqulMTDZ)k}OmEN*8xR^-cyhVc)SzecmOfCeL(TT}W3EB3rMZbW<e|g;ccfyGv{<@27TaBk2*WdbSuiql^wTDcJOUCkYoB0QO#i37TXLhF)XvRYFS_Q1$^YKmO7adUrIag1eu_9x>m&gtbiP;YZfKAUi_7KYLBh?an)w`ex~jC&D<u-2-*BY?sY3J|RwNl9@t$MlIU%^3TI?^wbrg^DKG($z#gp&NWc*coHEp*z`|iL@1@jG}FFP*STJ_N8E{#VVYXt=NXB>edmrTPe_cX{TVtHzV)J3G_as3MS^AES1@x$SIZZcPK<qN9ESYc-z|Q_3%iZ>r3?6klvf1kkToiodNlLPqc-lyZ!iN-jF>Gvu?;noTEZdNoCU<f;0UHa8|bBI5`ZQ?U8o>Q4o-j^11asA0cR_$q{^hpE_fDu)&l@8KNS}E$j~00zo;(MOPWMygrSD)K1Ellv|VyNaqjuDK5Aod#gYG1KhtLfcD1|4`83lF6w(R?J-acZz|=4$Gu24-nf`BY(+!ZyHdmN>7G&%&CxD81eY9`vo6Cea84!h+PDTEI<zv(7NY~RyCCI`O=ot%6pF}%?%M+8#OAr&9n`Mho2ri+~D2&!x{~~w;V+_oW7aqCh3@57h>&XhXtIfmD!%ahiF0NWyInp;?AnRoscbR~o9uDZbdA_HH`KCzLW&&M_2*F}8pdC&Ln@hhj*5AxvU2|CEyf(T7<8a%RuGYYpkqA-+daNC$tj^xCPqGzgB$8!0=*)n|ZgGIAPumgsk~~qSMw7=6!<1{+WSI<|KIi7=p;SeXod;v7p$Cnxh;l`4H;Lqz*$`N?$vZoq3-id1!ucr{aV|lTp%NKrZb@Te(;-V0xME6U5^q*Vu2PX2F-cf2E_zrrEC)^;g7Ou%%#r;Pp<i^i8&CsX0*DoaUaROF>p<=l2Cb=0sXCd%0%~|8K|mo5w9FNG4P}4Tk4Nr|j7?($K+qE&!c<ew<sBZ8Ml;0b%-deMIR&Y|NuhcH<=&$TM4N<L;}f>>>(nAe;@ZEm-Wa$Srd00O;y3o#d3kAe%;ocx*@B-NQ9PxL`*HoQQkc}2$<i%TUI9!L4EkdtUYRNy2XeMVtc<l>G<M~wv<sD&)X<RW<roxmjX>%`$UvZOxJbe2oJ+5l#!*asd#Cr?DB1v-6_Jd<gjr)>t(#+4-JStaujdPbAV(@g#9(y4V&^!@r3xcfh7@sGiiF{4DrM~Z$M#Mmg`NZ)2ME?}ijd2KMVt>-5DmG8vLv5n);D5dk;qcRJ>c+J#fD|EV7<_2#ZKCs3u~#am99|ME3)oW7*zV4WMfysG@m~kf=<bXZyy1S@e~OpKqd9q#~nQ%3=9Geyaq<t?W&|fGZk~%ISBC~HTci)=MY-etCUq<W7yGP>UO+p`vyK-Yx=c9KTv&k`9vYHSud<}l@_L{Qk<%`uQj5f-CVmtEAyR}YPp#z&6R}4jBeGJg5Qr3l-@cN(ZH_{(*Q)7M9HLiSqr*GKg@1M@m47-g?S$+ChAYP1#x!mIHyH<wi#s$geJaNfhK|Khw2q;9vTt#H(08H=rmTIA^YCF>esiAv)i&Z5pCZyuML}uJ2Op?X#YJ`F|2V^vQ(bx0BAz;$UH}X7xXV1o?~U$WwS$h3;Pk22S^XyFDf;D$gZ<fr&^o~@{Q+j>1MQ8@1ZH5w`Kx`4@e{+-#kq8Mb~E1A!R<0i4$xi%qLC2w`pB7r-tpO`8-OBydn7Bv;O(xiOGjFFyI0Bp~M+Rfi?hc$S)+Qs=f>4uvW1M(;B$x6!m=jd3cf-r|l6>y(*X-c%2t*yb0kF@!l@C0jFZQ<)^IN--?>Nt${S;QONKbhWyu&<NhsDNl>Pvne%!%R@ty(-5s4XGC1V_SZ=6pHo9jw+sWb)%3*JK^Mn6+$Z<eI;>+B&7IqBw)B=uh_p>*<lLs7?+o%1a922&ZCUdfTi6p?mgp36icEOHEG^ISYBjUd5X>AP~NRYq4U4=NhF$G+BpEAHrW5P|Knkg-SJF_*p%F4Bjp4xKjTu``VK&V8<xMH(0C};n#ye5MGct*GHGbOd_voOlV^)tb(2B9cNomXc=kIpfGFqKJ@NepPd$637L@Q}PGfXeoYAvCT;qG7Fyb#i7a9K#gfg39^&6ql1^F|wPH7d28r(<P1@1&*6nnsZ=3O&#+ykwmSTrY$&HV_uy;>7Ou%D@vY=#<!{s9A{YINBdxFc1hnBCS#TARHgnZldZLq+)5~d3l&ENDCzQ)s9iXMGWD{@#Aw3`(*pw5-%Fl=JQGz;flpCv9g~C~w40X)(+()QlEjrnbSIKJ4*nt00P*Oy0Xw`{GR-!E*jK3FprRJ+G|m1_$D3(K6N1Dj-(zP`#E?g~)#k_`ZDWDpeo^m$T`q+VwvAz-xOaeMP^w<C8Ob()^t}xcP<%k}RO%ZY`@rS*T7=7t*^ZL-F8@QcQch>nQa4VOyZi~tr3)}Al?^2=^O+*v?7_9m6`Y1WP%`_dNpm5TG3&PfP`19UN~~!!k20V;P{OduMz@~OeM=hfkjI+>$<9k`JQaO_iyS>F0nJy2<*`-dmP4c+3gl1H%^@#-$f3<2xx2A<gziFT&9~dME1Sq86hDwG@oX2_K#k?*s1&edezAkbrb7ZRj6@~&Gg97^n8~~6(3=1X2MG>G<_X)pE)^HKYIZ`9$DYkX!tF&N{2*oeBidvjU4E;!rbypwvb6@ixnA$NlwIJEVH@o$SjL)$>rM@GKTcjo_Xcq^ubvZ}kl%p%#kCdYv0VyPM9$)d!&r-ni_j;4Sls&~Hv}Eo)mH_m@{8HdPm?&1u?E7iUm(EEm`e*d#%~3lKUIpF&ehV7mPmbaTjEt{dXUS_ZVMf=+1!UiX-0F(DT=428qqgAxcEtV>-K6f<=Ih^(Q{Cg-T&)V0$J-G%ChvEvSgC498gWrxSxEuXroORo!x}3-3oGQI^NM=y0bhM@YWB{biQYZR`l(A1psn19d#$UeQ<bVu*uaQaXyJ+D58vpAHU&z8ctw?BzDC+q&gGWOn9tlWaE8MN*W0#OKS~ux#B`h&4p7MrORcb^8vT&+xOa)-Z7s&(rP0vMotwHjr_VTc+*L=;ZP$*Q`;rT4^O3W)T<E^Bq4Spl-8nHSb$s$O4k;2+<_MCn8LeQ)k=Gpxu&~sZ>i7K?Z&?-uFcs}7m4hl<C6E^RP#hSP@iLLAI|80p=%*4vVj`o&2AIv95MyIB+Om!zcDO)N>%(gpt8&AW<&*PiD@5Q?6VT=!lM(^fJ++F&rN_P;cWqkISxx1mdS*`uJc)emkTdzeyWE2)-mzkWdH*=+v<EL3G6<gm2sCT)t-Pj{CMd2nByQ#w63=1jAr>6V%*^5e#6!(a-pO=Uh{dfav7WiXeBOP*IICzHs~%{tP<FedzjAQ{1j@N&E^^etuaBls%9En^wSDFA#UAo<9%lxv_t}($_?D*pPS_d#I)Px+(1Kpgqmk1>TIKuP(*-&z=FQdEJn)mF?(Sy+YR^GSEgf^Cx%06$4TtCKs(y30kP4?^ES{q_@H|M1!#mu@;<P}-L<u3YjkQ{>g_ASlbF<|SM3AX!;<>X9eRC2*FYe@>Vd#`S`E^CJ|k^We_tRzPJo~JUAYQbtMNZ!#S9Zj40_fso?$4QdSHm>U`=6Y9@P0c<kK0Z<-!o`eE2IwN0ArTKPdr~F&P>FgJ`MZxG7s5+|<cME`{TG;aViH;ZHWuD(D<1cpl&71{r5A>8}B$e8Io~qcRPtsBI0^5uy+gBNW)=FZ~6e#wh3qMNvK}70rLi7bpK^2C`J*MbaGTuWboz0qq07l?WM5#z#SrU@U-~P3$eVeJdV~3b5DYVp%%uGnCl7Y!JnX1IFK9wr&UMI!LWB8!aRkGh_f0z;!XluI&~I6#ZPxgD-JBytI<6GOgg+lGlz5p|FDbmQTlya1u~wBI^q8u*{L0nLh5l#A*Bl(Hkl3f)@H_<Atq&@s1i!WRcRD2q#iv2P0%0n<*4WR0GW6C5U3k-^IjF8JTvu&4BxZ+(1}Q`>e|Cki!P%LxfuRWJ8}wS2J@y!(tNKr@_&ly2l)7+ee4Cm8wV-KG_RTI~kBExVQi*cHRq1z~5u`{h`1s7R`j0!hnb}(_tss+G63c7XbrCLSCO_Bqxwa7D5sV5AGk9wMH#8u0r<Hm7#`HSSv<N_$+C*I~*EwWP))O$Rh)iej)N+c<2LoV9<w*F>-+O3Ph_g^w6Kj{J+7;iCP-+VK=@Hr&aIMDDe5x0ojM^miqz^dh@(+>{k|s|7>liQQo<rX8?j;fez{i0_3-n^D-%1@Ar!%xbLIw6Hso^BG~lfWE_ZOZ~;jRlYlQwnAw16B41e3Zy<oL)8RIYH?Hwd*eGF#y9HA{OF`~$htvoWawp{4GDvKpa~Ozm51peB0@&QV)Nin1E_8h%Pts6UemmYpVG3+h@u@d|TeHL#9iEc8S#aUdWJZw+SvDO*I$U;^@`K=JmCQTg;+Dp@2}isVuKiosv;-%@^^vaVAmnaEi5zxdTQ0z`5a*Pj5VD#LDFV(fM8rL~GMu~UzfG3O_w<`I%i(@ju%AmyYKLR2M*IESOdM6=U#H^F#S5nHf7+NP32p3zEJJNEccNm*`k#S=9H1l4?r#1hrlCVM(xVVz$C-+r?2j2;a5WwC7%bK>!VL0<JZ4pkEzBALuJ_a;NT6v@&QGskSDeXEPbi04p5MV)xho3`)?tAgD1paJi}??(v$Z95Wv9t(6<m@D9e|d=af~uc_LW#?$WiyQas8b@Wy=Y-2!F>VFJAQqwxhR1x3?Z-!R_Y8^u87-ghE;mC>3Um9;Gvj|8iWW_@KOY&ulBId;|65qns!B<XPm*CwbymCYfBVXacroAFAmAU5ZI8Y%3Ar@@?D|o2G1aGynl><QY@hH128PuJv{lqnhdBvm{r>&cX3R(k#Ni*GTc#GOWE>N34g`t2u;Gob$aenkW&Z!hN4z6D)&z7)Fg?Ita<)f^aW-C&<+lB}qelDv;bD-2hc5$;ZEe=!Tai$BGW_`R!vEptbkz1Lbb>L3S8|hx`0*&{TLEmlLW;;Gy5L3S+P%*j>~p<Qd}P;0^-mD@_=ACk}<acA!#5pjoC|T}-<SEm+MqMXbaBG2W1IN2biZ*-W&Rj0?OJAyfN}32n<;GjxN{iif!0#M;=yRCx@tqn*BVg-occkyfXHs%0MXf{#M7**pS|y3x*U8)NmYURX1`Ko~4XHLmlk!0616KKO4n-tFRufOdJ7bX=K>Tl+doNbV6Oq+}44oPLgu+AD&jRvQ2*7=Q<HgUT%$<qI(?Q5(4zC7rpOb`04RNQjO9_t#jLv=$l#LHy?l1A`6fnqi6V$TW;mF6do_zVt)4@@Zj{7gOhyJ5kJP4k0(eL1;)?V_bGZJ(VmBE1h^LU6J|18clABFt#b@0uLrQ?vs%QB!^cJf?t%eRr3_{F+-5aq;`fa)Ny3MLbBO098h80qj2HQ7s1rSJKqD?)`qhWbd#kJj}HJ!TeNT-5|IM16zx(&Ts7Aevh2wbl>_^aEGAxQP2>PQqCQ62@ai<P>u_xeOeKBlwyG;5Qo>&YUQMCDpKQ=^(V6@?<wVdh!}u@g&igru4D;6OMaTbA)hp`v?qfi<OnSOv(>+7Z(Z?Ir77&K3WwAU_v_N!ply)7o0a#|GvVPt6j8CD=+99SryKv5UUE+1}SH3hNtz=Ei88SLp3SNGR9E_z>uu@Yky1Bq3<s3T)zp2&~K<s1|{9tzScQKRLxhWpiWT$7Yl<2@rD`m(5+?Zw7)7<9<uVm21n&S@lzI6&r4T4P4QWv)1But6X`*(^>FY|l@VBzN_-lYj0LIb^Pf+EGq<Ttf)BizaLT|8>GyyYbJ^GvqH0t5uYYz20q7w}r$q6H*%n+y;GEIw)t`Zr<jaEirBcRg4iYhS_YA4^$?)d8lz#2@NUrx_hobzM%vAwQ}utlXCiyPE24q}&oUw9Y^rs2TYl984gl;ab<+a37++yK!vX3NCtzP_AjY1|)#nJtAN&DdPenjR@1ouie29EZ9N>n9x9kd3$<{m{J^G#AKne-oPN}YT*q8A^OLhe3BAg<%wl95kb>PK*_8pH=RKKV)?dMx#!Mwk3RD^{C(`4)$b;UH!-MWKkS!{0A_7HKtp$JbF#b%ZBS31eq4-;rIJm3-BTmw(oFoWbr>34<{8ya51T1p`}0SN_n;NrfP8C98{ARYbr_f>33SA#9SAl1O}Lsk?{Vd`c`kG5-!M3In1phCU`q)ARp$1M-7p9bj9od_f0%2qLh;MgO4<}a#Hy@?yr*l7zmM#1QcBbK)eq@X?M)C+K^ENn7y@|+=^FL&*y!S_q){X^s=|Nm8Cv;oR*_0?5>Z#M(xQ(s@gaMSE)38BvO9Go#=c)E^I9G<RCzf!c;-2>@7uU;342mzH%i9#R*VHR%IeWtpv}smdQ$-NQQ>Nn>q`EB#9%>|L0X-Q`^$J2f0MPvg29Twy--c(AUHHmhFUxC{p_4CKAfE4Md!UWmRdft(~SoNEaaX5f8mYr^4`PV(%X#ksQsM~^$f7Pqg&}$&teMH9sXpzS8)2`{Y%VK+~mCpstq?CqZlIlTPcYxWksI**wxSe|3|lnF9__?tqZh;e#Rv2pO4KPDK*nt7Xc!c?fvJ4LJ?13;n+A;_uUf()Nt^jCzHi47n%t-@*?R&2y#&&NT7D~DIX4je{i`vfOLYm4m(~1(+1`9FFKw8uFR^Ip;#qUcjgjJwPi(bLg2^7?fHUfs=0eZ&yDzd4rM`fOS|J|Ap9_7=va!xGzSuszgmP(z8E0_0$xGELiIKQ^nS5ykdK3OYn0vth(UqKLud_X(y8wq*{0cpP7SnehOszLIih?ApHuVS;+&Rz)0^<yd8Q9%1OX0FZ58b*nhMzf6+@Vt+iy}2e9H>fIj11f%NRuV;{$`V3&J+}B-NKN65DL$I`WSNxKN96`KLOT%L3@}*i?4vR>XxK0qD0ffzAH?or;K|>f5Cp7;i(Ga+$G0xZ-n8-=PR%ykZo^BS8ziD+Aa7K}#bDaGOqn_^nm!61D1DAZUPg2wZyqa8wVz08eF7rnP%a(ctjj-<$@N>8K|sHto_Tj0#=zXy`^B_h0b5xVR;+Ps6(Dn-vI?lEpXNLA<?o`!`marTQXN_V_?__fw>Dcz_ZH1(nowZQH2w$3iqXr^4-=rnki%opO`f%t)lrD;^;BG@@q#rcz^YYjT&C7P~qf9Z5~DcB)C^GkO>|Oqu#Lkz9Z4M)1+fW6pJ+RiSq|4QA|9*e?a0l{ZxQWxUi2Yeff`R+z#TfL}dm2&8Mc3rT_u1+5(jOh#pqX2ABL1fZ8;p8c%o=jr|<+&ij8I^6y0Ui0M`DjootZzXVqkzc)aaluwyQ8&{9L?d;l)`TBt#tHGsW?~nawH0CIwN}yVczPNob!0gL9Tlgkz})swaI@;JQ$HRq8aL*};cX#51{Q>G+s+elEk8d*&cF98=Wj8Kh@VSTcF01753d5k(q-Y)Db&!uq%vDJV*Z9B6AKUp3KW;@`H0CGrx*N?>kRwp-j_a%I=p?{__6=R>`Wwz#x*Y3*E?~lJ;->9j@9Uy=ljTFljX%A;Ur?;Ibl~T$)f<fLlD*JbJeLc-oTv9-s%@kSn+p@npUsB^mJao(qKw(qs6~EuzU!nqcPuDxDq8BBVba7{ZwjnB#XqvlFoVxnCfKSiJ84}-gzvFt1@Hl38S-p$do8o|6{Q?K!T8HiIMCF*N7A@EaR1H2H^m8z7%+Now1QTP#hX(B@*~1f2pTE*DV2vXyir&*G8Q%5Orw~ZWZW4uaMD7z;C_eMMWg+9@q$ToM3_{0Iz^HP3cwl1s45U9Df_|SCFgAa^8zmHU2rPYAPj>ey8(LQ#F0#%?K-v8@|QFosv!PdC(0}O-e`5Pcwzoviq8ClYk4CDy9vxiW1U}XihsG4?Pgb-|X<ZF+2O1QY!PoZE-zH)P|@Ui%tgY%{GD0|1?HZ5nozuY)99Mfwe;oOU$($$p&Z6<(lzf(Rh+jFQFsz(crZWL~t@4G@}1#6dhsy_H+Kyq@a?9OfY^~Pk&fXC`rq-qr(;yB*M1%lA$m%*VuVG8ibJTEvLFI^^l#|X+SfoXRvY8PlhZC$lt_ys|tMN8;g`+*t6wcwe>Z;{V&YVI}QOV5?II7L{a=L-<~oygzCB)r?ONy16E~b-PZ{R80IiKp{=EUmm|e!9W2yMrb5h~u+_iThQPz5D%yo}P9F4|!lTKjh%0J9jYR|-lWmW!91+n@IQ<2{D^!VY%<v_E4AY{8idF7diT84=-s)!Cmp$h*Y&4KgB|8=MtBRPGfzC4xLHB=nd?>cBU2!Xc=3KhA$>JlOcX2M<5@S?iJF;xrixr9!_H6V{Jh7o3=@G-vo(qI@Kz}Rho9my2jtKJGxe);75Wt(yG*mnR;-N)54X9)m6)ZrG0&UMVT+#$&()@fUN6zfKxKz1g){Bt4?oR+4o5#*<%2(<u5DnLG4(YCbM5<*VwoJQ{bU)(hNfH4bcqk%+v)sz_a!p{cP~bzYhbFJPKzM&+6KY2RlKYMYG??R+Fn#oV97{N@^hh)UlYw!X;_NgNWd`^D_kC9`yXMJW50`HxNvt}riOPCngr#$LmvpA5$+uYZ{5uFspJ>JrK@GK+h5V)(7J2$py#OCfdh2tD>d2XQtA2`R-<X!xy?Y1ZTE?NOd%R5N>FmWgyg8!Ux8~(rRQo3*fI?Y52VVDR5HOxdM7*7xn&@6?f%Vs$CO_Bv<jsE#<m#a@De?oXNkxIdrV_j|xPZcaQ%vpP%r)BVLlaG$)&#Z{C^b^iB$4I;g{V3eqIQ00xiqtsYMMruBkS&}H!7jNpgwr!+bx7Vi<`dNHF>=xP;Um&Rmp8g04Hs%tvTpQz|?d`L&<*puid5eUcgrhQ3eEMyqv9Shdy{;SjDs^wBbjd@HBMv?mV?Xp>uB<LnQ&k{-k8-MP*m6j#rty?x#TH;R?3EXKF(50b&y;e(*M3!L-M$Pn&#E0HXqAI)X~6oZoPYUK=;!9ifmqCyl*KvzxTnstdW!0?Dq%D{E735cBDz_*u+ZLp<|tseP0W>}Cd!c#)1GebNZDCh|DMK1>mvS(@-AN-+3)!-LB@_GA>WChBg{Ama)=fP*{Z>yPTr5@tr{l`-3av;T2b(<LK0tRv)b%`7Q7JF>ad{!7=7MBab8rb(fRsVkJ@j*X3*DxnFXR{gaYVq`+*zChO3mkN%ps_vZ@3PAxu>xJ_=*b=;Qt>!kH9?HRWrJ6HyUn9KkUZCnMR3847aBwc0cV}ot0GXNdAp{&%OD9+ulmUQuPnhMIAS28VE-)O1q3<1UhxZ>mWu>zB;oA5v`oG{1ishFRo{%-u6IK5P=9v0W9omm};mg)d7k^wr-gOXW_7V=tuuaNTrRz>IBf*K1X714CC6qN8lT{{yi^;#hazNHK2w!74U0$bc7SiB(CTSE6u&Y;bt-37^0d=`j(phGP$_S_d^;sx`$r#XUPET}m2)yUFT1?D^bUTil?J_`TloMIhJ-V4|poE2Zgliu32lavfI_nCT1op6*$qIDVeiWXs*<#Dy5US4TqZq_XUicTm#WhNxZBC@>D$}Gz%&u7Qt0?)UMgq~yfn~Ja4;j@1h1->D5G|FgT5|-i2x7_6<iL=|XiF-zD7apu7PqDZM3x8Jz}%)%B-o!S;sVO8;Ns9$X|@@@y;Uc0UT_!bi!#KpU!e)?2u;zVhyA)!CDRKpTLDjMYYBh+eJ5=!d{Dx&tT--`5zOclZNwr8RdLghwW$V7xBnkisk;y9|8<Mll96TFB`x-~UVQ-=zrAfggJHlpL>s4;P>r%&y3Lu%23TKfR+i$S$LI*FgGzvWr~@1VENqJ7un2n2BPVo-oWp}PUMBi!X5XqwN)r;yJ*FK*9j|t#153zd<<q|b>r4Vmt?~ib6e7chR$i$-`OzdD0sSIYs_ND2Pgn)x^bJ5uI>;;Z#Xc~JSZis^kez-egwQDN-b$#odO?`Y55(K6%7gYt<(&cNq(TIt6u<pydn<55j0f6r#<qcFH4AX?Oi&}{N=!^TVdq-~M0K-9Lzf!jL~EuPtChK<7Q?zKN3@q_Iv2s<o*tX25tzp-+|h75$ertAkYjlJBjR_AKu}=33Ljy1L&3>6xrCz4XhB7Uhx1!g4UaI8)}P0eUX=7AD7PfLDJi%!LPf)Q)U%1a2s}E5jf?(V#oIE8L<YZ{te|hZ;K@sqDvghP&m6t1mC|1W&SY7as`21oF!-T%`5vREnI#*cA+F+RaV8E@CEM_L;17Y9O-pu8ZcepA#KML<dEUW~3Ocfvqq-Cd^k(Sr=ja@RZn(1+%Q&p(IwNndg;{!1_3cxTS)zuPPnsdfVDL2mC+(w1y2eKDl-9!}Z8Y=;R-z?LJ({6lUFOhN>rdZaprW23Dkj*nSZe(efvE$I{JPYbvM|xa>`6c~vBR!_DAo+&Mv&b19Ux%>=54WAopAQ08rW!t0WJ3ohl+v20yo)60YGydQl#os;m=Na4AG@54${}Gy?9XryxM@1H1A^xKm`6?r^Xe+Ke@zFHZSRB>=0ZL9s>O<3LrgHhvqwMaQou8aaduTc+k2SD#9H|MAmM&C#?(np>oQ5Y>*R&^THtIXaaxR>bE^%^g6ds$lZUE!lnEQtuG|}aBYzvpRWHP!s~q0j4cg6WunbN7Yl+~%Q)DcE(koBzr`%RXvGbH|7;@=i{=TWbqD(}5MgN1wwGv&2tBPMo1pkWAzCmwJzf)DEGyYiyQr75!FC;ab4e*((`swtXa{v@I6jxVJb@^o=;_Qtbc^-S#{!M6xXC(3MM8Ji#<954J^#1tzde@FqczjcfXJR{Wf_sxP>CcJ);O^(;>*^_vd4EE&=|L9>Via}()};U2m;}3$&&n-65L4Gm(XkSti~uTRcdJs1g$0L)9UK_muJ4snlhJxbU4Pe@oKu0+l$wEt(P;$Ajfft9cT|cM5kQVQm+EWG)@||qS0Vs(g<vIdb!BQc=>)tAz)r;XA)ZGUm3!3Az&5;WY+|P)2#?X*N3dl2NlX=VzaH7j3CfNW(7h`PWh1R0ng%rd%A-w+qjthsTmM*5h}ri$4ny*n8k;$srW>k0jb*Y)Q&@^pZ<36l-`l-e&A{VEv-hquV=xkRq2evb8`v{q;()sj#GMy!rrG&Rv-`d6=c}Sx!6`6gw5X&fz-lM1Hb`IW{ijZhHivOn_+L<kNx?Yr98j1&T-V`E@*9z$v3L#><-T3LeMmaMZgfIUn^^t>x$=FiN7#OC6)&G6%!tXKuia9wE!$RIJpzK&R`^y55}3_haJj)B#2cjip0JedaPP}?%xUxJn*o5arS69uGSE0IIE4qhI=&*)jJkqcQo5l&D5f8Wr(&BOP8)nl7r#nkR<K^r%pn;8Z$kueSMBpmJDZauFa|}Y4-zd?tETQg)ojDK!I5|PDc*sTGgf?5^tgUJ_)k@fq#^}IFo_;t|gj4_Q%sw0)ke=D6yE^m<2O-*2v^50NFs#mz<um8O?Q=f$x1mq8u_^O2L6^DeMy_Okz8BqW$CwWSB3OKN&9hgb%{Vu+V|wj6F2uf6Ifk#zDwjWh+{*djV;~Q7oHl5kg3E6a*T0KBqfaQ7d3v=6Ko0+^i!wqmqyC57(>_d=AHDaet_qx`hFBSHp@P;F1&iB#i!0r;=kLrQXcDAKWH-l!~~&+R|XU!&K=T;u^)wSN@9VN5&p6Uu;>P7#_22=t6ZAbVHIw;EH`*A^bqd+g&ukFa<_A@e;k5<TfVB@8}N~?lYYR2?J2Xoz(6&7TJ|{QkRZ%bn%+HU4I?TW!Wg`c1EJ3^?{Zy4k$w(!#tEeu)OZmw*j=dD0(x7<5ET!Jj^?yUcTt8v*X|-#y5u!Im&&OQTPkfg*q6`6*mBK`dQA`q9*YPEXdy)xF-irAJxK&JB=XZ8zKckHID%#>aQE(AVW)Wc(oj)?60kGyW_l#PC_&7EwW;aHr~NDBVP_Y1@Jv)CuO4n+&2rRJ(#u59yAx@H0X$h8?gLzLUFo~GU*_rR=~Qf(g{Jt!$N;9jz_rVH2eLG=&xKH#7ItEYB6J@RU#}q-{zlNn!)n&N6gwj?cfljB?xyAP6Sel*A=!KT^}!mUzLuHM$9A3bq$rMjell6IS`!~e+h<(MI$2XdiV<g0gvO?wFyDU);2>NM5({k!`3Xj(#(V%1a!WW$WfsjLl|!6!1hlr^Pt07i)>u#YLjEbJyN`$uTC$88aYqU>{%~rkgsD@r|~CIg}5)&A@kEU{kleZcUO6{p#?r5rSX%&LXp9#ZLODZB64l*)n&;pV7iC38)yVI$_RZdDlkNL3i2#*9bHJ@1~4fT&Cvk*>j{@FV<c>>84$@F<VhxCte6~eN$ZSooBr#}@l0^Tt<45`+2eflkCdiJw=P8l7;{?hSGvf1-RhyFq}MB&hz$u7m_1j}Tos+{lQKAU@Bou#_Ij=j+<|z!eIFc{p;FCpqVOW==x7eJz+%Vi<MPYmAcZzp5D_AXlv~ZHXoI6Hx^3lXB(#;yOf<jR8h4b(&q*6)EsgIAQ>fux0t+Gmv4iprOdD}aXXV=@lpy=q@x$E1P-ifq@o5S;IfUnoV<H<xy8^!)WPj0c*#T?}o6an`HC$-v00Rb^s-6N1#5YNO5^iNNIf3kXX%7PmJt|9zEog85icg3MI69ehUG`WW^Jt+LpW@2~4tnR=>yFW2JLEK*9g54uy4>%FqmMD#Ue?FtK~tI#Qy!mbJb=hpQah0Yx`b|=jmBckSjOPD$ay-_*x*wQFXAp|Lw6N_5EZaU*Q%o-<dF_`x8nCm;Csy<?I=G5DEBpEQ<!1RdrK*4>!0aF-e;E(OAVFqL2=MHXt;i}X_t~v%W-DF_4y?!AA%}~TcCW)#vpE`)P)rGj2anEu{ioM%#}DWNZGJJwl79!8=bUM`uPg%nIJ3(8p@CN>2S+xNM@^MHc`6!!<jmrc%x1C3Opz0W2{G4A5vBUI3p^o#p3!pJ3pJlp|V!S>LT&*IY;!<hQ)^v;yo%PjZ;bJRU<~rycmArTAagVjd^gB9pVN94d&~0$X^uctMyprHg@x~fI|(&W&X(b;x)^6@wh~HPlp4HC%s=D0(4ZZ;wYp5S$%8P{@ie>>A8M&r;5MrFqk^MXBwm0jSWUfxmn*6I}}4cSTfIMH!0j|nGX|2jtn|-ppYs>0(85sVm71j+(bsqBzT3!=iVqj3{KerAR#<38D~WHM`PHyIfBUV^xwRyF*=mVQ19V0Fw##i+|1k6i4j<1&ew<pkf?+s799g>hl=>W0*>Yj@m#H^umVkqktWrrch;X(7$KZS720pA3?0(E;KNzUv_VLVsT7ngPN8LlUG_lKDZ*ZZ!Iu3=iQ$|VH6B@^HCy>5E;WkDU2%nDIa)&`ovd#9>ZymUs#x%wZ-w+;<Wf6oVar3DaiHbLJwS}BlUL$uI@-0pBDMsSTY*UH<@W&zJ~LAaUNFK)mgl>FQ0yAj2JC1t;H&LTCSZ1pEJOBMXpNpJql+m!JJN?~2zocM1|K9)Q?%A1=$-m^1ODSz_-2(8CTt;~f%h24`eFdN=D6f)Co-n%zOy+O%di<FjAE9%gR8%Lb^P{&e*QY69`nsTnB>b#>AJD0p`M8<6)U2CV;eP#(Q3~EGo4Nt;Qgdo6P9+1K4;l0!36*?g~Z1ePrm-B_vslCvqy)7EHK5a0Lkyo4PJ+z5cLo!AEaLneV^RUGTo4W>Jyqn&4_*_*Kg3H%KMhvNqf!O@Inu-CDGF?@^K$uHK;Ed50z%_d=VElVIW0$-%T+=k)**4=W<c}M2!tI%*%O{At{w*qV>ih5m=)Oc7t30MuS!ejP6VZsmI50|Clbrv4w@!h*8);avlKw7#0ao{GhJXSU~@8=iYjfdGfiQd1&c1+*@I)p&+b|I~+}Nbf))FDLx(XIGxLtbYX6k^!(E$|H;(ufCceiniXIgOM9sY=c)-lcYip23k9Z8?8=ZL=s&DN3UP0b0N;E}sZ>b1NqB%gZ$CmOVLY<XKT23C5-)~nGkw<lqjVUNg+Z`0Vb~Zr)x9+eHqBiF+eM*1V52Ps?_Rax(mnM6$qi~{VU&t6a>~_Bp|8456M`cJlV(r+zQEMi%^Hdyl>o=i8*=GzMH5cHVY`qPBY?y~_w2{&=Vje6ZKY-iih3{IzBGu@7pmFcc9zqztdFZe{go6hT~*%Duf-B$*o(agaTXVPBL-;mGH+&#870@41&oB(H<G#n^e?B}of?)mf?^k~vBoLhiMErd!i|z<=7Lh%Wc2uNDK`=|b`;o_++zPAk@Uzw{LIng(VVPNLJB;~lWRgM_5cwJhF5B2#Ns`!e1!!K=%NMe*WsWUCzoxA5>Wt^@u%#MXkyt>qrmp-$g}zz{pEKTrCj#pfA<fg{wAc<pdO$doA!KOv9Dt4`U)$SWyUUXSNyZn|Kqb#UGWvEaa+v#hX6qZ`Hq$|L`Qs)l5`C?%KiPXs#3I=OQtx7oLmCuj_A;X_T)`pq$x|{M4<pSQ<jL_7vh|)fvN~Mkw7Cf30<E<z2)ox{5tx3)2AcYhtTX951o|_UL+T`eN<R`;*}CyGEF=q?x<XwGX~?Zc=gq^Q~cCY8)D3*H$8cCw|YJExQtG4Q?5tDz5H+Z+zr#f=liZz>LCS>g`TSmh`T*4H(WDkTcp4XO9JYA_!L1;FFk=g+G2~dD1^?!tq}9sRr*FQ1xDQrUh@-~5rd3Yo4gD>4_>&0P;*6(p@eDDP<q^1Bafm{f*L(qdJzu_<Oz@>2BD*GvF7&~^U%Woh!j;c93q^gUd^d$V#XQ1+__Ly%RgB0-*3|0y-sINuFg$GS&Hi%hL8q*N?z_C+a>kDvb))3!u(8zr#5#aDI(X1zSeExAOe`{@i8qLF}JYDwF8P+_UWT~u1XVbU{_f=$*3z!x{Vxa>n^{KYP|AfQn!9JYd=#kfyCHXstPS^B(sxvJj81G7T~cSz&ahr0AxZ@vW`uTFQbEke)=%Xg7d@RavtHurUY^KKnFvaO)P5$u^=9O>Ff+Bk>X~_Msqq$jGS^GbBgtT`cktwmf867DYM~hyTuwg)2ljP3)`piDB~r3FLTJg(-J^-PtgxaHsKQjngmFA)M~v3^CpLdG#FUu)qdRhgjX64IDh2xZh3gfIC{$IDrA0-3uh-yg^}t?!HA$qdWJjA3Gk{15Zae@EC8(wVN0>wOx<^bB_~Q_y#UCGmr6+z_!Y?bI7YChIkQbMYn?GH`aa)M5jVxsfe}MZI(e}Z#rGNxRKs0i<AYYxQ%F=xQ-ZVVh%!)({aU&r!ZIkNb_ghus}ZM@$gDM(FH8^?KAKoOpr8U@I%7rZ8{ZWv!EB|^D^Ly3<&uib=;W{>xg56fD&H=DZT|S){(3~n3}{rKMmC@RuGNv@;g&xy1{O4B-1>-)6@f0P?up?Q1=yP}lOc^EQd1LkF2WV85{%_DClFvVB#G}*>OvL!5$!@^O*0pC4#T43DuPAqV|URhYV|<9R1qXACX3jG+x9lH-HfK*&Y+^T9Ar_Vjm<Ku0WW`Jnw2bcEfbZm!mL-BuMw;^%IYSXhkKmaG-y2;L=k*sgI<*zF8smeCxVlPOO1p5LA<iI<&8brXyw*$01$~?v=it%4@aL0>?(Z^)NNqHOsUC(Fi`|!w7OxMmndGqHg2F~iRlewR;sj3alIegJO!TIkWFTD##b%Um{6=k)a_}eKRmN<+8_xcD!x%bKEAu@QNtm8*BJ1yzWj|ONsiF^lYyF+kf+(0)V@lumB946Zrqcpz7bK$O?soDj+-G8OM-TA)4s3do=%H$U|BE=l#|h}3rqWeF<`p&|Ik~bYao9n!;Q$>lZd!Tv*Y$D<{=>3FLJKrSa)e+!ai`$Mzp$o8_Ab65dRn}k+NbqI80IWh3L~9dkR*WfR3HfmJcbpUOS+}{Kh$|P7XS4H<v{+Ej5irb$oH6(b})_?eoRCFqLLgHKo&TZZ;K;yA$_4nL#9(Kn7{Tk~oNxO^iUK7%)1?LWgj0Un(Wspg}I@LNJk19LC3UH)jx}&@qk>14^md5L~zM??gafB4e(6$A%PfY5to&l4L20=@E9KyM&?&izLodNI*kzhf6q&C{~xj@FL7s{tQ~Tz7YHPJn=FpSpVP-;|#xx66=@nf}id}1^Di>ha>qAA0{v6T>Wmq;H4l{%@aGT3a@+&u|uAN(p-k%Iq?~Ow`b~13P8k*a&AF1VuvRCQ{2SLZ*Pz84#1Jgj)W81CmzZa0>_(n&bN$KPR)}%iSqts;$HX_`mgH>Ea49YR>tDChj)DzVDIp&q_4hqW?7?C;9XZ~A{h~v4xYm(WCVDwnxxNk@%To>7SiFKl^M;A%Qeis;OCe&{x-ic6DmZtjG)v|^GcTS>jy2qtug!TZa%a#!EsMBW+^p{n|I!~5DLD1>31ce;|%`9v-5fC5dN@-b5kI#e1SGcNazscI(!k)LaV9|0cM`ZX(#jQjLS+dj1&M}&^oT;6+_Ucp+|LOZgrULl>>o}**B~L*36A!hQ<xZI+?bs`$cScNE-cVcIYFk%;tuIo+Lwbt9iX%B#Y54j01wI`HAK+_Pjjxyw3ZvaIHawV0GFonrk>MR1ADr$l?6821P*|Z-{KV&u~W|#dncO)!Gc!8O+~P;Ia0M&5hZYWa)*%PDw>mr*A<8W=ng&K{kOx_rho!yjMShCi!rg4$g;N=lm`j8i$@=715tX5AqM*dE?f@fP;p^1)3c_(&0=cIwn0?knH|5N)NPycZIidod*!{WgH8dQyusiHI9vX6C&*WqXLly56xRGhP)z*er>h0R%nA=hW|bn8dg4&)VWM;ZMeROH*`#tV*3746R-~yy7XXcT%XH$;1pU1tE@fHOPlv%WO|bqL|#N_p)65(x3w1<b~8rRJRz%dLcT}hZMwC%3;`Bx$g;%TP1N=4qzlmwv;^WYjSK%FFCa=<3VE|8+kLo=$@Gs=VRAnLT0?-5q^4yH-kDb@QBF-cMK(1#*z%04VVITOZn*U$zvsH1P>MKisu<eN??GfwFCde?-BrbzKl!TNq}I^_LmID1a;Ukx*fNs>U|{|S$gqTe=%5J6M+Ho{Whi{zr(Wz@pN)J#neK3Boj|%{LtG7d6Q2x%cAsKHnnZzkpG4b$pyfq<Ppcx$!xMkjBc5*I{*v|<r~#?jqGO^(h7jvrw*W1U8q3+|>V!0(`q46Pn)DRgsYw4G`r+y+o^IM+mm$#+F6ce{$11dW%xa;O=?eRyOOWcY&w4W1Y!j+5a>GX~bu8;}(V>q4AKK{?hKW5iK8!qmjj$RuZQg|iQfY?Si_&IYOAQ;26D70<%=E}-cC-XZ{y!6gOX0<mF@_0761JE5-ki8j{=eszQhW77OS9R(o4!hnMc<XHn9Yw`^<IFrQp$o}N(L<$085fWV)__?&)67U#gO%bV98&87xJH^@0=A&oG(a~Bl>vkod!cb0gvxHkFZZ;*vb(8*31UuM0Au;cw^|<Gn8-1y(O=_D9Du#;%7P>KHa+PCX5!l3dY%?T<d}5duIv7feUKhmuqRXBE6&Dnb4;8c88b=8SQRoc@I(={Cr#6bZNA#>RY!mD&*Uf`8QMs!9aSfJd%b=0s!Jpz=nvW+6`^tN;JhK2g>(FNJ-<aJ(Bpg3*syHe^(t7sFp*(dpcu{q-wqTD^9OD_UI0_MSw48jLPRh-#AdIBS@1T{XFM%#kJG8N=`YZ3Xo19cv3~Ix&@kUa<H&O(4Z=+^=8X)5eNN3K+|QvBO-#EApkfPqWtBkdZ!W8LUYlAH@+79iqiy`<9(|2F2eDs`I+mVE2=PhB!s3YAM`}H&RBIj5g%(Jo`Y+)Ilc`?NIf|Or~O!}$^)zG-SMcv!x$0V@3SnyO_MapxqtwYUj|8<n{cV~Qfv+Ualjo14Y?BIk#c`Kb#z}#+jq_AY+>EqMY0oFB3RT)V)MvjTK9;=p1TM=5A3*Vv11opHwlV7iENXb<On5e*zPqwn)^=bYD@*`m3#^&BPs9t)j@eO6Jm@zEX_`z(sZi%^M_HVsvryp&Yd8Utr5l|37(Y9NWBn>1Y?yzvB4vfj3I4G(gj2XJlqJFk)et<{)5)k>Y`{i6TjMqM7CuZF+0QltSfqaz6h;cU0=-(zdBCX*aqDZ=sJ2G9-Cj;a}Pv4fs7xusQVu6F-`aT9b()?<?kR)88;_L{cN*|nOS!f(TET2+F^2>5}G;G-$!l&!rU0$7h&0A>2W`65rumjagW01p!pPcCc7BEyfFW#->65pIZlWiRXeiod69OMz->u^5Ubwj5y1i>p&keunoF7H3vd%eP0J7RV{DxvzN^EsJ^xFT?egH=sD#3Xu(bf%3?aJZh<JR-@7>2x<+5m12n=5=3NIQ$SJM5*5~jYaD`}}KIpSIzNu3_1QUT~>X&}95E1&Ww8a7p#Gq{%$i3*NLCc6Y&$T!vm2kz;k`aVyWa}`o!Mw&6TDCR9Cw%NXAP&F7}`uTN8gXFu%)pe41BYqz~>n2(#a(E}4(z0>GbZ5VCHVU|vZFF$)iX{ehrCV2+S5lJBvWFu=ZW~kn0pKdTpJP*RdT0EWk9tgkqB~r@*-O7h)c^EITj4y2r1IopXt#s04!5`uPQL13H~`C(^yr-rQvRyJa4929&Zm%odsxByDo;N`Z&S$FRyr0k$#^(@>yT?DFvMi@F<2lE#8C56XB?(9?H8-bh;3i%g-D1RVPD%gpwl6Tqsa@xOf?)r>i>hBlC?t^qV(yJ4aC7uuqZhC8&A%UT`F>+A;7j`QS<|OA~1#{&H;K!h$dDd4KK_S0=C&qG?5B8Xd*r!D4+H0HnsypY7zj9pln><3l$p1!K_uO>d;H(5D)-GRQv<oh)d)GvTcQ2Fyy`Cz=gXhV!QrV!X&m1@qXt<O$$!^uQtk?Z#F6p(&yfUU@<@j$V~OYk?#!4-7u=5W_%c;P)=JMj#v^O<gNR*<ptzDnRumzXvChFb;#)`6ZuH>uqSusCIOYga#b?!;Bvb<MXcM#rpo}rEPSw7wSP`+hIkH13pR*zBdp))hK#7fJ>-Mvk@5fBUa~Z?IffCi#pY8;M4#^DWG+~!D|Mg4?B_~H+K$^>Ke)RQY+Nl+Hr}w~f#mb)T*p1rXAXA?TS%ZO9V<uoNMbiuI_61W3vzrJHiDB#CEbLUo!g5_AVgSX8XiQG4n9|x6>trW(GjYnCz_HV15FN5>CGY5aDoE{<JSl(QyE+(HKTGVh*5bE#6@rW3aZ^xG$jM5)@<R0t_E{R{?Hj1ALel^88E4&z-^<H5!#Od9dBNEGGs#Bwb4SUFO^J*dU=$x3)L7FJ=}Sb{w-v+gw2<>LBt?!PD<q)HK(w%*F5bN+mr?;A*;U(#p@qNR8jlm+z^D{y)@<Z;7FzzPyiT}mS<SjOY-7db~gP{2s!LZ0~%>NJWxQnYQkcv2Fr>$ZwK(fzAL#wor<7vcFF0xRNlT*D(!`zY+%mCtSo<)2dnmNW97;U0w-z+vym`Yw3xvzYmtNo)@r6lbHtL}&@A<O)<Gg1H=j#)+QIs|pWJ+VbLuXTvyxXF#rw@dqm!RDQjlYoN#m%<;c|h$hzyJZjufl_R-7ynOCX1NEvcX%p`T5GI&G@|-N$wNQ0D=XCbyFuPE!L+N^dpCnn`cC&K+=i^=)H!>{>7&C78y%i4j0)I>#mfLi^JYc@0cgLQREUNSa_7$^ljA%K?a|TashrL;@1lZR;SZqZdlB6H8>OT&i_FAd&$@Edz0A06AKR|GyjO$Hi0m+q1V{EcOHM+QG<7jUgUt4wx;+?X?Nbr=wVw6BAV$z-PGb6#(zN;<k`lKx$1M&FK*Jk#?WfC<Rt>B*MTZMTHpSS*7{}=iJU3XjORzpBacZZ7|H>^6AHrP8cEnd1l;a!*jr?P%7+aVCsxD3_OtR2fh3^jo&QtA>cXwTLu#?6@>qKcwZ2@_?m)ZRuH-~eW=-ShV70y?aOrjG~)g?g2mY>Qig%fBXm&%2`OTux>H-3I74IT5UUsI={pu0<%uF?4cs22BXZY9K<XV;IN##ixH?*1!)RZ_*`^=hY`wRkaV{Pva*PkbVqWVv&mOrtrH{xB&sub1C5fgbPVrx{e*+2qkB+^OkeS*Bf544N@kX9n@<Cv8-)FZwy%@E&_l15}U0A-T<l|@W{03ou9KIYU$bzkG&?-Vva6`1)kdZ?JL}c^00%Aou2d1i!tE)yrg8$_|?^EqaI}7uu4BL9H^^4gP(mg9y6U(AEh#!G`PWsfMzm9Z?hmU^zfT|YO3qVwm4TV-<&5sg$CA4*73RwpQq|Bn*gPUs9H>h@w=kDhpoz3g=eqP{a@4ucQ7+k#~$v9=FGnL@0fGaLXc>1t!ULap%OOy~l(^`d!WErrk8YUp39^h$}6RBVI+}`KN`#?GvB#X+L;<X;1K+#l!|M9GV!*vp*RxDC{Kt=%NBp2PF<g?+0^mU7=3`W>g4W4*js7Fwftl+v*k0|Iu_|1WCmCet^*Sao87RNjI6&6sXMt}46k!+Q-`Vww=(I2ONB00P)^jOObT_HjeJ^o5lElWf=hd!($)y;L@4bm=89__R49BP!l+43(0dFYP5)Ns1Gu13fxd+{P|rTy3}OxVL?u+(dks*{9WG-I(rSk-;GK^mhaFx%6k<u5?xhHW)}hl{j_qg-ZScO#BzRI1b9HyKE01M$`l;qy`uZHEB}am&rE{1L#UJ?}5w0f-OVHJKlun1|51+MDFt6R#*B8f(O@F8TNagTbz_E!Qs2=L4TmTW%oy?|}wA8%rpu$0iQoEi5u`(C?$X_oyRkXrKs}4AxY=YmJE*i(irFsR=V;$sMt;8qgQnqLg8PCu1QE<>7p(i}v|X>t7N?`5pv0pWm0x;4Zc*HRO`sy2?i|)492XG~P=Utm{1IyEt!cPLWeq5XMJ<dkKtsn<fzLaOp}^Bs*hfk|c@YP~&Q(!!*X6g^|(_n80|9PwxbLb2y-J6SYqu+DPv*G3^=D-cZPZ89HYw=V%ZhV74>2Xy!Wi%nqd+FsOPBz=u}7GX&47Bxr$O9l^K>lwlqnTp^4w;TS`knDMbB(PZj(4b@zjv4KtXl{`quGW}Cm%t((Dw3H@40lAgjH(qmE8-EepEl`dlUF?7vk5{eN|H%s0>fziNqrN;WG1WUhq`peY<IjX=93N<6c@ap@7VxU1ZOX*6uwfAyBnX#Hi54WsS`cRFA=|Hi_)N9qxRigk9M(zg!(nll5jj{)NNi~e$5*sia$FpcXf@Pn(bMQ>``ZB#*iOW||BWEiY_H$&_ChuZ82c)XK*DZuquwnn=eJ89vNr+e(^9;Zs6@bjtz(>rPD49N`iIp@Yb=>THL%4#ljyFbJ&(CCbati1y*LBDM2!^-DI=q+)>rcdv)j7;t<&lym`56|rCi%)!4*MH45GP$dh?Taet2Zcn;<Fs7tmjLAsz-7sUOB`Or8Lll)J?_F+OG-+&Hf%%)BMoH3|#Nl__+;N((6IeHaaT8$e}hbta^!uF}~Yo~^VMhp_K>NZFwmoK>G($*7@~wR(SJwWSf#g_KI?Z28k3pvV)i;WWme1IJBnmt7xcxo4E9(qm^1C6#{zY=qOS3sp+$Yz<B}rP@z<l0bH+8M6O_b?iRQca5YC;2x5w;7!z&gom3@jz$R|)&^sDXskrt@ey$?f~nAS&^Wr2uiEH-3FF7S4h6p5_P*;KWvPJ?W81~|j>vlp4L<naR4E{5|B^dF=p2;?euh1{RS*eW_)Xh8><pXfmO#Z7#zUY5W_=~_mC)AqISEhM?@C*1)FMl%$1W9{<q*=p{!JGmu&($~QdRN|tPP{qFaXcjxrFwsK>`x6wgH4y$-6*NiqiQ^GU+vTi9~y*&5@KrL<8#K?6%<Jij`GRSH|j;@uwJrFpl+U5funv_n^$kin`o@i)=$-<D$U#Ze8o`JYmr}0i=OXfZVFNguCqHGG!EZ$?`#R)O@s+A9aTNLb&sXB_9FFjJyG=XB?nIaR5>YD$O=mh68}H0^7JuK|)oK1L{}6G^Rq-^nf>%-|6uHi@(0oLlwQ&pC#Dcs>(Ef&d&>Ro`wQpIzP(Fsz&)rFg`hPh*XqH!2D^uSnZ?=o=Sl&yuc*Y5`snkK9>K3FYv2u5!Tg<QC30(G)no&Y#gw+Z2K*t52#}jZYy^vHs$Ost3g7lprX$Zxh*`O@||H42kK0yWW8%4ObAW@74Dfs93+BdJHUKFXsn<7oE&%{zF;H2IwveGHOMV^oi=<f(@%z2o$k2a2XoTstYA+IEqqb)33bwQUmyM6G+{*6_f?$m)0}iDPmP*exY<$Mjo~CyME#m*-X(2t*5+?IdP4BP1z^K~g3|(zso~MRgi7ND)LGXqBVl9$te=|CnYE#*%TdX2&zjUazgmj0Xml)LByWL*bjZ(cj7b>C13B#6n6NA=M3G3q@&XR+K-qWqy#ZX!CGgGsF^l)TEdyb6iC%|yvc8DTVIk0x1ak3bQ*H`h>_1`p<he4OOn^Ke7ngKvT*ijml2VYLTY$Df2M3JYRVDpBSGV&zD_)`%(iWn@SdGN;3AQSkWqtW!rKIfzZu9(Plueg01+vBY;l<%dj!PThe5p^71cMIN2<K2Lmk)`!Et5`aV>D(3-*z3zY8oqAPBdrS$Q6fA4_}PjAcdlM5fe!8vWla=pos=z23(ZyJ<dYQN>_+X+tJLQqW)hIO{^A_f^S5UXuO0XeT~n)V~)KZ)m#Am`nD;@{tZ+ws_U9V$^KD~6!^Uu4a{a_1K4N~r_EAy`6|>?x{kl+);<uYQB0~tBIotW^6v^-@@qz1rJxQ?qenFI>m`t0gu#xY0&p%Z`zVmrp|j82Os)z(fojWX!JIWlz=sapLj1|m?^<q;V7>l_s!U#h-0p3`Z$y>;URV$Tf*@gO$EU8*xPr8{L^Yy1MZAIypA|lm_L6oJi4f=^Mwd=%ml8KI@}@unz0hxl%f`~QV6i5}HL~h}e(=*JNP=P5EWC3clp|n#-B|B~s39v=#}rTl>G$V7qoL2+6S(4edJDe8ll`Gz=aBM5mkx>*;;c}iM_Xv*hwl<Yn#GI`&|j>B8n&IywP-868qzWE5;&SgOC1kc8lYRXhNC5W#?R`OF}kbtBm4m9{eXCFc<Y~FI?1O!YQMQO-+)FLoMYw?rAqcA$lwtwIt(<pg6xK~l>=2%p^CpRW|a!%{TgtiVe6nw9<om3voz0aM*$ZUlly(AhhrWUKk>2tn|7Uhjbw}`7_rvO9H1!u3{k7cnnoB{X@-EQ=7@>`>amv3&@W1l&}Eon{h<CuBH>~vppd`_D(kXqwGG{O2${x~s+lt5s;qVoGX^*G)m$S-^4Aqrv3~}Q%t+2<KB0V?HbB)R+=Y8IAMlJ`O~9=(^mzsOMf-VroXt7DysyEQA^h!X3A$&2<zU@O*~^-C<RxZ%0~&>kx}u|`Mv^UXPD`tzR5SgJlt;IWuMn+Nc)X21D??^qtrpD*;>l4JE)zmmexK~}6wz&hiilJo4Ryt=D(os?>pdu}r;$sWKGj{Jk*$JVGh(m?YZ#zc-VbQmODbZg774R*MS)?O{@P@Whk}@jf&j)Yp1h-ht)!u7ryuC*X_%gYdkLv<LQx7HkNn+1ASC;sUxD2PG{_vO`9}Bqh8P4c;R4o^JB}?PNlAD}<sF45)+>%}{-+t8l77aKij%<OX<=r!XZfasvuevB4F$9&o6Mr%Sw+~hEk@8PS!N7h&!6^-EP<VG&h^i<vQm(_u3e7KE2;Xz&r}Sp)Egp~N?hl*HeIoT9+49x?vH1(d%QhenO}W%-zK2e48B&-ip|zADOk$E<oSN68fO=YnR${!aQ%S7C*b8A&C0vh)ChO1YYe+ictb<~9*YyT04@uD5>5$7Y|s7Z|9`|~^W-YvYBoar347y15DamHcz!tM^I?RwxgUR;@$8#1X#mFw{ChwXzUcK6a(roly9uaD5WE3S^FsdUQ%Xk=*6Imst`93LC@zU~h2QkqAu%Gj-SAtD5~PT}_st{=TPvNZR??Zdk(5cC0;&@hQ0aCvuB=N2c*JxHK24WMf_|)k&@beP_^V4`$b$ixS6p^A>jA@SH-h8Z=stI1Kp-yhiL~{f83D>0C0_8FZKxqNCyEv!xBC(fxg0#23u)PpV}$D?#$V8k>zzQ|?xK2^?AL#N{b@aHE|p1;GvyY`MQmlsD(W3Fq$@I(3<nJ+t6e*gQi4GO>lUN!5uYBj%$dm}n2R}GuuOy8i3|w3{x>va)(Q0A0PftLUnf345^M(8>f!RTl*_S~_#seO4vO%$EcJsDP3+Q>vW`-}x)V?$C2Opzbg=pPqVGJ%-(`MN?_g8zAo?xB<xkJ}`h`TNHzc!Pzr!rBL*z{h1%V2s_6!*U^_aa==`$L;#_8F(WW>cXacx2BwVw!*+O1`-{{57gfrCWKK>jP<EZ>@=O2QzjkG=6C6Fu9jHA2M|m0hBo3G>1_bXi{`;_M8@lEKLSHdi~ryT$qMm)7aCKxW4GC}1~RW|&TgDQEP<Mx3xh1eq%#(iq-;P4tdN!G}-0Hb-Lpl)(ui`K*ClWWtoRKgcdW3W;T{xVFY^dG>WvWvdY;sTNHQNHkRN=pI7z8lkTs=vhIkXx#-};0S?bsqOP0KYdF#aM%_^<V4HjG=*-q4tGBl50YqR=%*@)WIvh@T0DZNPKqwEb|}7#osSU^Wph|N)ajMHe}e;=gEh7rYl6|dAFPw9iw@p%1bS)!+Jwa{F$PjT9mUGp=FC1qYt6Zb%X>#J-D)>3w|8pNX3X+>715(;_lQRdT0uK}ah(*l+KGbof13h4CTX|ke>uSPi4&DSPhACZLka9`0+u4IursI~#fb7!IJI>rZ?GtGyT(czT6|;o8`1(8(d2lb!VAQQH$l57j5((Pu}7dZrb6v;AmDP4wx=QuA37lHAcP7eM7s?qSt41Z(;DP~)&#m|Xx^#t44!HS3~c}p@jmW=>!4N@#kse6e;IJ-)H$ix2qqngI+r{SlHqnmPa+%;p*hMmNBbwxO%2?83=c6)Zmx>z3FYK7kG{|6^uP_!Ej1UD*bu{wC!e0Sz~ueR$rm{Nhb4&tK{5n>C+?i*Xyy}qd2g9xzVJpdxdxJdwpJN%@|Loc_zuEtf!VA`MaV&Xb_Z&|tNhz!6*R;SV{)mkGI$*4nat{7lawZ$nZxTx8rLK<&~Izj8&EI2&x>w<{0x|k;7Hp*c@QX>!F0;0J$Ajgb_*eLT}+k2z2pUb12DCLiS{VpfFihDARs#av%q4YI=!i&NBUG)G<q0LM^?0?bj9_4AbLn0j=wjD=Sp`idH==KQC+Qwj+!++Yk*^{t^*3fw8IM@LU9a&Q*GsPYH~g#(xj<Ew)xZ{K_ogx%Z##SVJvEX^DfM*=O^+@tiWSyFi9UcdS&`fs9Ji!zp>>>2g;L%?r0}wen5vBfY)Z5yPa;!UuH-=fEOuS_BN$VBup-aE85reDtfYbS3=YP(sSml#mx;v^;x;B6O*M%v^-#C=#c5ryE9l8i)`K#RDwX$VWs`V`<%~^*i5z*gEkrrv;q?KrQxJn=z?4JqWq{@{meN68?Saw0kegs*nWk9%h3tNEDlnLStvz;iQ(#E5}B~Q8w}JjsvyEAhVLcxX?wpaAJCB{a}G*_lu|%t6Gv|dShq&EVh)GrGTPAfWd?!xPnJFRaJg;B+S{CRVzziA$hc-A<YS@NDlO))wD;oJP8boPwGf4-&(_(~RgWKOw-FD5P$MVQ=z@XS&$k<YHqNzqfR8Y$3)>;;j4n#FAzWo}^)+;aXkVet$?70oO?*Gf8evl`F5ZEGz^p@i#J24OzWV<(vDaFYdE15=24qSp%?BBFwg5<+wSPs`NTl?+AaUAOaa~@Gk9^M3`Sd<CD(m^-WNx+$Bk2(;lr4}&!K;dHHt-}>0z*?s9aBQ^U1l|#x^6q4Xm<YJotpkm<>J6drvH>HF&xCWj<ustDQWOQ{~-z@z*grddJmb7^PtT?_<CaQ{bwlaHyr}Cs<SyTXHm|jnuI(Jw5Uajo>8h~4JDLOy1`$T+D5Z?XGP$^wh5tT5PT=LNa2R+hz;Yd-WN)(8gLI}Gh{1O#g}7(4;ha#i<E{JrVNx)E{@0KAEd78rnM7rdQ7s2`T=K>iNmNM!YJ@`UEN4%(Uyti=}BY8Wx{6*s8xAc5h5y>74z&p1aIm5pC^5r#DYMZ5zeC*M&C^@I}wYEI#@VN!z0)74NCPa`5TLLOc=1=dQ(EYq7siRhwTUe=adsBfs76i{@hRQ<QBcN`Pc``gSOjGt|S_YD-E4#THGts1V|e-iiEhAjbNbg767~+>1S!F5Ie;BOIGiKf@K&k*rhLxR|uEeOQqic211HL5{S_#=l2|VX;YI7U^lLA)8mhX(yp(8q9uM%VaBS;zk5@9?X_g7OqEQ0dA>PEB&Shk1wjv*?UPI2b1zhISrE36<#Q{*1&mMh{?!jk_%d%hXZ@_ki&HUf^;ws}usb3@{>$DAbS_U%Q7L`EeoZkbghBPDw`ryYyBWUd)uqf!_W@%ed~D`6`3m1CcDfhm7+y&hh_3#)I{o31g91&nMbj_*IpDfRXJ&-C2rZwKeRi7?MC=;dNJ&&hDMN(996@%UYWerV*1Tz^#oIYu3;fVO-=!nCDN(w&E7QpyEw-qVAad1ixBysvI3@y43|A@i>~|W?m7T{l>n+~&tDpY^U3|7U#~^3LnnxH94f0drRtdLFq_Cf;@qAvCXlgby)FG^NY5P@@(zbwQoVbYCpj^LDrUILIy)gQI7ebm4n4MQMH~fFp+`vP1i3dp_TD>OC$49s&)}W$H)XQZ6Dl1zT;Ur?1<*$gJA+_kY$j#!i+M)sY=i^Br`vy!LG1veaE?+h{(_i&vq-+ESu}!N!BN}-Wj3~Sl%{u1vSF6b2o-MRg)+aan`c~Ome?9l#H<9+elIk++As(L5t9@ox`hpR~ErZv}I(P+F?n6KzTy|?LRqYp7!&ChIc(1CymzPtvL@E$F=tLKcd7FrxdRQe@#*Y7maST9<4lOe9;n)6dyN&GMq6B-Vkvoptlnrp~dWSYL>p$=!o0QP(npg`pwu$ZL=Z=9hE@2R&xXvl0#D4RH>(@FxG0br8kW)gNj&n&_K8)}tqoG7#e!hQMn_UB=NJf#oj>9dYQO^f)FTIjHDs@FGZ^y|H9e8dOfBNJXglKEqagotrn>5hN*_1C)C;g9**kClwtWM5V4hisQgs*O1H6<({lU^i`nnj~>*{j>zyC5R~>RvMV3<2L53hQoQnV!OM(=a#8LpUSuAkXK{On0bG6p8dIAVHPD3naU1T-69MYt8?Z)Ux@C@oo)qELzESaJH`bgouK$yN++#z?5Y9;Dg(MUYx89W%En3DpL6z{b*Ye++E{-K}MRTmpb$Q$wygcr+7i8rEHZTrVvt3B?RD#3p2Q9x+bXdFsGy=Lf&~CA4=vO#w5@`jgVFRv!z=EiI_}=C=;E|db)}jX)1h@UXN^R+fT13Pkthx6kTd^K)XC3*YJGwUJe2G5V3Im;2PJ9MvmtG%YIBOr8Vnf)ujqHAG;AK5nE4a(;RQ__pE%nIqUXHfL=Xm%`6l>o9j3JipWnWaKSDFv4#UL@ZznKaU7xTJ_k##fWBY!8btG6hh-aDn54Gc@b5RlYWv#6t1<AA*}2QbrXx>wyK&)kGE@V+&idDLUf&+7I2Mx}=JCkS(qBxRKrlxqG0Dn?aBkXgof&R*+LjHG@lX+^xL_VJ_j1}f{2%`$ubH);o_UXg2(uZ7wtd6VEjgN_`Acf>v&Ur5_=>}}d>P2XIFKIS>m5ZuzDzW^0L_#9)<T*~vaq%I%ppm}nDl|a@&L~zM(`2g1r6B)Q4s#n#RRC9>{H!B8eBNk#*;#0MxX@taeDDYW?6m`Q6gpwB~U1jT%o1}G5M)NiaRiq<2)>T&}M7WUFqpt7W$&7kcX@^E%j6Eq&^@-&3^g;8sg2pjk#DE1)MAnEC=appf>s8_MhaPIqZWeoXIsbnX?00{mzM@;T)oqib(qi7UIP`Bdsc_(nj(~sIcAy8dW1TIIEV5?R1()%yh3pg_=<bm(ne^>1?c|U)v#;gh!#ZlWa_4xS!+ofv{}Oz}o^VahwD;uDpy*Kd%s~Bor}nHo7>t%>Zx0)3unVD{TjZ3!oUs=p0GY{J%IYnC}E7^FEfWYR;5hcfPn>{p5!das|6&MirSKYAOzX*$0nyGB8AcXh1Eg{UMZ_joGSUj62`fpW9$G_FeT$OOFSY$f=e4QEv`Ns3e;u66J1VTlY%QWe`8p$Scz8uTat34K{3|&v*xEya~On_ztXoS4OLjwNMp7z&a-gP**`f$%sP0GB{+deXYQBHe@N;y9_nd;0-y$2kSN~HICQ`c(|O~8^G8M;6NbIcK5eT%KqHTH)Per#GjRxej%_dmyFr9!zw#;DN7keXaURIUL@I(IVOv!5?0PoQ7O`h!+cuSlyC#ox$6VVWOk0g362kOug@6sHXL`l4$N9zyp4p-!l4^`dSN2V)_tM4>Jb{i>7yZjvxncEX6O`feCxt#6qlNW<`rvuZD*pntn?4+y_Bo(g@IHg5nLiP)qT1rsD;9kaM|}>w{ov5?h|mKPnt37+x*n!8Aa=}_bbngWmC%a0R(k$s}ER;x(jV@+hr#<;!E2OR`qs*bF9^8<8vT+5vU@i8XcL#6JCKz_;#RPF(BE^fvE3*&IX}6%=%K#lnx?*K<Gm+RZfI8jIQ5#tu!_~u%Axy*(#Xwm|lIe1DK6@O<rm8w{pcdrd6vqCt<WGA~%+s;2E)|=|sMyya=6Ud+H)<kSnR#u(;|t0;%Q@#+pOS6`N^xD{of*m7X|bS<ipjP9nXg2<kS!xYnTcQ~@|*o8RuJWL+T-#f+;RVLP)<c(#9TVQ&FdO_H**<tm!%8&;r(u)C^Q{h?bU2fN*tb)8uyY`Ta&(FB&6QkD-fMrX-mnR4%KtGm{+jSqV2v$vGi&V+B*$0(#|jAiubN+$$?sEBf0uww-qc1dgUav!o?TIM(<EOG})d|Sd<8H#c)hH5WPF05Z1S$fcWTM>yTe`H)lXIk*3)es;?m(zpZR;3mjXGo>kur55*t4s$bUWO~pE%?O<uH@@X_2Gbxd3(7ZF97GSHlqlJM@%??S=9fU&IM$LWzBgAW}nFH)!F!~Wt=<g(b_2O8$YojT$VWRP`~4)WvJ@G(L%!1_0n>OCIvxX616`CBhGV%lb7hAHlFTx$vtKM#a~McR6jHka$t#^vHvky2ZHHtZuBa?1{w{B(~#B_nv!Y}egMM!)<$yyI}r%T6%{}MPfabPruByk2X86J41YFs2>BA+_i}^|QmoW)DbO|a>c+$V%bZ<P<S6)}m?2Sdamrks`kN9Nu!Kkh@os?N`$aTUE`E#s<F7PaK=A0|Hwyp`)#R+eElC5U-4IATKaNH8Mq%juzOIKv<JTc0iKfX-F*k2X7iDiVYT>&u`(X(n1uE(<Jj%miQep=5=4n(XbhFnLrG{i>U=&s`QF)6kpeB(Tg^1^RvZa2mnqNjySP5*w;}oYXJ<bIrvZf))VcS<pE|LgtNR;`vO`cw~&ckw1L+-Z_%s5>+d5a#iTU}_Nb^Yrg?u%b!O*%q940cTAMa65CYf^Cyv{Uy?usY~CDh%wXM#%wSiVjqp%f%{lIABIK%Iem3tkR{pTs9ot5~(o=5~|i3!2VP~Qtzz-?~Fr`As%IQt8AInyh9hz0KH`+ZD3?fna%^sX!VL!g5y)_nsO%-ZOEpTm#s^{3Zr3B^W3j|RK}o{<^PYP9KBB`f!;GgNr7KS%i%!Oe;`9;r5wDMsDx1x<NLmU_G8<4bGVCsN_kSHB;;3jC;<(On~Or@iY>HAsh*dE6z!{;m1|kZ(n<t7d@tv4C{EZTDypcS>ABHG|1e$fCBfX-IPu+-Vm&Obs2s{Sy52bCBoisOayLHk?&PbTZ9y*pD~F}tPbf{h7Cxwuol5t4qP`pZ_(&9J81VeKr@8qmshX!VBTQ=dkqPeF8meUM8AmbmZ7o3)S{;gd!;5_F1UPYn6K_A}hOv8Pzq5OXe8;1W{MMQPz5##65BW<}JQ0NJzs^A>O#7=PC>ss9FAV6Bsj(Zl_hXO202D=aCjYY0FzK{#rdxFY%uo1*&^F6V2-*}l(6;%zLW+j-bW^OGcV|A_$o?N97NMWUE2MI|L6o(sOoAxT?ep~BG_=pJO#}!uX)Gl|<<C;xlIp_|LoDTm7na^!>DSq<o%liaI_QryfeuI*4=q+JI)BckB2bUjEoaH%>j#rNKsJN7TAh=)Mu*YmbrZfr=zPTaJw>2`tCdsf1+>iMU?{2(dV^d<rwNqZ0z4CJ0^bPJ-(q6!A_Z=~N~%31qXbo)W=vqQMO<Hs2Phz~8!Tst%Rw4+lY>&I7!MI?aVYK{PnyOdbB{Ka>luNSC$Uck4AlT~k~r{oMfp2OB~^ME4|7{kT2V7r`nkztBTlBk@fNA7g#J(2Vnw%%6lqrqs?`p)cKUFCEsG;R8eujs+b?&~>_}X6m+`O(nHAj(N~U0kpG~}sk$}35ei$Q^0#AWV!)sSQU87&BV#)G@j&kVlin#c5kk1eyIM;sDy)OHZh*b5;NU(TBJ##jd*77qMaN5KL?s;Vs#5|2=lCoFNs+GUIfT6Yk{#B!CDZm~Q2*Ac4Vo8$Me655JLg>IS%ZUuwn%q_MOgUmojBN&jESN9e<I<UvpW|V)hB2eXY`GvEk!cai5WGEpVmdJM(x@FP;YSy_0$A*G?&m;@eL$R<<w-eCf|?~e1nU$9tvW!M=;D_+#kTm-J~1G-!oqh*^OU;G*-JtGhGP9rA$3zykQv^*7*VqYus%X=V3-6cn3ufKO;5e2-!@e6g1nh#n~#CZ!!QfQVp!b7JHu-M0MMpl!@x_%i3g7uK$V2BmSW?R$shOctaC|O7#y0SvF+dP8%-p+)tPIvj0F=#SaKj!i<0)ko`qx1j-fcP{AMq*y%aVkM9^N!LLe?4Tp;iUm>VG|N6&g4;GHBhAzC)-T|)KD$-QN4=#ik-*oxftAqIS4BZHA7M0$^I{|dym?J7Q^tc<T327i`vj0;CBZz*psy;KWrk~xg&PPTKJ!3>)(xrIrtFCr7`L&JXR@_{fLjW#@6G9ZagkYu{S@CfXOYw(y(*)XN2JW$vRidjAxBQr+B3B?2<8zOVz>Ya#4>$@;U-k_~afIvHLVc1=hRMaAAXN725S;E+lT*^TUE6Plu&7+*%S@jMBV|-p7q6$6uUC$lHI5P6E{CkmQxI3j8Jk+-WHTnZ2;jwKRvci&~Z56akrUrRVGNc3@mX9Bw)BL+;y{;NW+8LM8SR@v5HdEkwzJc~*ouGCgOTa}W>|=n*5Z;%kY!+|YCpug;y_kWT1>jTljNWBi#~D_2Jprq|lSt0H_?_SlC_)45$Jx{jhFNSmf+n}D3kf;8`2I$k)i05L*&M3teB_B@oLsM`g!N(EHvfhL{y?=cwY(Z+QwL#pp8s1y5&zW?iCgC4u@rusUeI%0H0E-csEf=3N}`LcHC8#X3e~gV9Y{H;?YkqQp8kj?Y1FDJR(rV6#v=8}e+$(JWJS>hJnf04SN1Jvs`=yEV-SD|dP~pn1bP~;M}EtCCk2vxUjH*sX;UJZMl`tGM0wKdT&dmSeChfb<m;eztg1)h9Z8_-V@i(c>Y*KB^e*>uzyfF$>)e`{@ln8<Pszu>`o^z=mK{5ZzD^9Nz8BCZ>Y?5&tyXCs5r(f|4ZqG$B5X*GlEkz^0{}*XeYs?+!9h_dm4L-hGZSR1K4A~luC`+ez>k(zcPA8K+q9lhh+zSMNDVAq9;KygEi6Vl+K6UQFN81@mZ+~d@;ynS1nLW|#nfnQJu=K3G0O(=Jj`#oY=Brg4iU!m?}%kcGQW-t%UmVcB(0L_l7`1V2$qDXwiZQ(A#60CH01E&<^*A&LAnodTsr9Tx*2w1`W(wvu+#D4j%O`A!;A(KPbIl|>ehh>nYCxvs|#E7vu@C7xqBdC16dBt4Kb;Pmx>}!W)ioH%>_LKWN`d;nj%(zj$QENoF6G1?}%ByVp1$X;AEo9(wA#4M8LLPGW;#QC`^2F+^0%Dtsenj8@H9;MMyaCF|5d+{|1GO{xl5zyL>*h0AFHx{AdK4a~VK5AWJoE01OZi3_yUs8I#@KR@v?Ma4P-AW>#c<-}imrRbMFgChhUc?wwMm^p>>LUy3~-02CYs&jS$z1q2)zW(Wj?DtQnN4!^(;{?L>`DtLV9{|pVV!9n3Qbo!H}zlZb1#}7v+sHO=6rZTnb|H+X)=hPqUIUPqRpQEVEAAk`W5IQo`DPvQQ^D#mt;DMVMTELC{+BeRg@6Ox5Ou2ca8=>j(LC6pSuW@|XZ-4?E8lVFdV7P#?%g8Kg%LyT$(|dAk@FA7(88SF5Jm~E>x_#MDMci{n=@vsbU&F&sUdi7UK7`SoViZ!j)}j@=Ix>2U6uQDIKz|A6u8Mw#&v|#f3E?-Sv~7)PXgo?cYOLqa5KOJh0qAgP$3@}N{kiS%;h%&v#%^!;&31n8gYRIZ(18)4450m;o1xf(^f@U$DPw6zsTeYrLg$ky`tqc)4h~DYMn&;K{2@-|1IO32fk84<hg~aTWT>z(_akE+*K_Bp_|p0kaj@C0_Ua4c%QUHdS-w2xjzIVS(7N<At(-A7eSf~|xk<>OPDW`?W>4K4l@n6l1^IDXz9gl*k>MoL7GXw4)X(PknvxeXzrzEi{;)kdRcHr~4`wXrbfbz2_C6Qr!vimE3YSiAPuXW=q5N5FnWjlJA2a%xK7Y2pdp)vOEi6}zi^2s--JMrFKgp3k%=s9;Z&vZ<N0olejw$amQ?ye+Di)*y`{ahaItooGgIw?hR#@|~h&76rQ%-*f+y7fmUze|)-%09NeCLc0fSGqEPB<5$g#Qlo>Ca9>13y5Ib3x%bC@?ro32B7<9cgrhm;3Wc*+FP_06~ET_#lS!Mf&V;n?kvhO6K?Gm)p^OdYcaCjL;XHa-nqU``~&~1%>PJi!iEi2U=pW4bmfI89!1OnaOy0<fK9)>fTf=t9jpB#eTP~M9~)>JfPn0<${tzhp~56__I&P-Q63bj7DECbzV%wzL?c~RABmU;;_h<T4!rS-G<#@HXd}vU?v#|NFDP$5;lAc)ZyVhJp2P~8Yg|1u(%hk|F^9{|Dr%euojH2z1UbL^Kr$Cic~HVbC=o<N-I~?t$Eg*OU^f^<h9QqIy(EdfGR$-N>T3l<?ia`UJo9k^-(SAWW*Id>(hCm$3}~}8RtK1xjUx3u~T>vBla#BN3@eLEG>&jGFK718rO7=cxXgKL<6QV5)-%M`#xqTV;sOV!UBI&x**$u<*N)myJ1U(_PIPVFmwZS++bWl*oHNkJ2iq;ScVB6mW73dlDbt?RH_H1HuFN}6=83rylMH7WKej*`c`6b;oHlShqW{Dm~8xpuitbL#Ztix7mJcdI3`Diy_<@q0!peMZYPMn$LQRq`;BDIhVveY*wtFPP4A<;_uhlm%?M{>BNK@%ujo|Ssc##_*lXD$j*XT0vNbi!beY<08*Z8;E)Ud9qob-yCoRWZ?F!n-2xlWjI0&NnfFOu{|30#k#f~ldm_cq;pPe8Gz>R&h8&S{mJajJ|Rg9yPuwC4jKs*aP^{E&ivL!&}u<#2}fl>#4;3@rqQiy9~RvYXD43gij1s@ChIXD}Q<0^eK)xbh{piD(VDbUT2Oq5krl175IeeyjTX~{}}sJ}3PW>?p)wU24Uwx{r*m>A4#Mh*5a$OK)%_d?f`jl*;tEf2`U>D0)Ca9W*sHXDy+*sx!*afDdxve=44IQyC-j@(GgLDp!Z57qJ5(2!UN)q!U-n`z6UH=q4d9UT@3pLg^c*-YhRs^sj3T2Q0&|CBZvo3W3>i8hLD7P6p?2*yzoAl}$mN~P8SHZqd{Bnc1|Mtvo0S3W7(Dc8pkMxqtHW<U}Z%;8dw9hMHuTm4iXY-AL)7C)!jlU$?J#waU6X_+c*EM;*Rk_6{)IGpuO<P+;n)Dz=P#8dR9r#Y=ToYidcrgbx42bsus!>8@3@nncabujsLFn5ZLyQ@m!nM}qz);a5yz4kgHimhGE0<nlDwnhls#v~3Sp;H&bCMuaF=@qGHc@(L`=pCv@O04>9REf&9Nj4-dF5X^17%c#X!6-?u1tT-rNk-jpbU1b|BI+3OVn-5)cI@hM$K6_FItf}Erdq{Zv|2GV2Ta_hwFxHx%tC9)7r$EqLwP3!g0a%3VMG)Rh_gI$7pzSkewzSM>qJ7r;$E$_Dbu#>ddubYScjOcrwd^aYE6KsEQE~+h*Y`kWf}IVv|Vd5t!biIGn0JpX7fNfna9p|+qE`U#Fui%mj@!Deq8pl(?t=bB#x|B8T6pW)so(+2!)zCCLGRuu4CfLE-ug8tVg|mR?(PTRAqsklm%m&Cg?C&Pi6D$*5)+m=1r}Y!&!#3-c;6O=|$=XXG*YCQQV-HCwR4j00A#D!!EF(k$~mBN5WOg?M%U`2{P$=5^IG}MOp&HUI5?{O$NdN!m0`}KxNnq1&qY53}DWT&&ar3CYOzEUQ6SA|K95#rDM6gOPSX*$h(36C-ZBChGzwCPW!`FaPaqr4qr+dRSsqqnp=S~ODOrF+v#h%-<Jjdom0tAM&#@oQ*meewhbMO(IcI%nbLn3=IG1~l6XscvAZ_0V8`Nrbn&%!Gi}>E*0Xy*oc|9k=($!y9YO~qbW%PyV?^Z@Fad%C3J%V+c3e&I>xH7Te$+aEqJSX*g@@?+qvHV*P+&HA)Ryc#8T#+W{iZ+ydN-Xi(&yovyaTPO<?*G~f)Oe5Jna$zk80*z7>C2Tu(jz)`&m_JdX2bo+uey|RyWf{&~fyxSNH6war9(c3)UBjXxp`tql4-#jn!xitv7G0x}uJA#@Lpv=sn94#U{I2q$Y9ZqqHTIdLLQ3>?K|(^?8-^7Le3sk4&Ib52Ze3B|H^+4cmD-W@KbcG^>B1e>xsDV<$D^J^I|+YNCt0=U_5<esVPw3S`LSIih(MJ6=*+(MjrgTEYp%ma5AzyzC~6-A*RZ^vO;=-|_U^;q13H?J6|N6B7@7yv^o(&XE6B_|~?$@*bu09bHrfjzwK?APTlwim0w;w%$K_%_2uG7Yt=ZERr_Ut%riPPixTjSqR%{09k&MC;F35LFm?EK!e(#T9$dD-m9EfH*2!ks;r}R#HgX6F(VC)W|ycv88ubeHcV_?Yq2|7yzN-*1bVK$%(`oKoT(CHND`2RQK6799z-s@uX1Kz#<At_*v<ov<}pnjN~2&h;k4bfs3uk0%_+9DT70R&MopN@x~vC^t&XgYjt3SV78doxqGJJBSXex*B9_i&mvgzS)trLI;>T^lbzT{D)?Ckk)`g;@9I%yb<D)c8yIdTv#zj-rdv@c|5QvIiw#AmatOm=mAUiivIrZV#%CXPla3)mUSR|H>efoK<I`eDYhcQbZvxJU?#q$slRz<3Egjc35=&tReAcB37>xJT3z0iaL&|1#_O#a7_mYz2sx!z-s(5NEJ&PD3vDbJR=-!<uJ)1QAQBdg<!G`HRE>6-C^P>S^-U_vQT==o}}am(-AEdo7tJsGX%FA}Y$BFQsyd=90Ck)70(rD!Zxc2iMwEY1jI+16TcAG^g=`w59wTTVo5P}9frEUGs8$?Xhbl+pOSgZ~n3X1ngKX-4ln&fj(!S#U;Hlin1ISTMCU9puNVMbyXvrDOe=e8h-CsZVs=EG<`cD&^`#+cS$Y;?Pa?&LWnzB4n02vEGpdaUhFlDacY9P2zEsR_~DAq;h?hAPGo<A37}iRITtelL>2<)U&X6kv=3KjbCt<BNvL{!PJo=^Gp^jh<ZV88ckGtr?jL8nK4@nMj7u-j$qb1X>F9=O>RvSQ&G(@&NSP$i9?w%(^^ci=nS(Fh0+#N;Zmg6(KyOwvU|By%5%9~E^Rpxn~3P5)tNS&2n$xhD4X7SO@MgU5UzF`?Qz~_Rn?Zo)ykoWHX3Y#<5|1bM60MMQcy&%vJJIsqj7yMm&@hh*lm^^P!EVMx(P~<ME&TGWTb9b4U>q;)0vfFSVSh{Zs9Mw)^m$lFv>_oTkjx|*?h=OU+WrzkmM#BZ!&^gYku^ct-8REtmpy~$judlOtfP$&PX}bv!EcWO(=*}A`>i4I7tFTl_sF76HC(dL0I+U<D)jk>O+_O$em(2UHzyCXzKGA6b9hRlm=5j8Vb-zBt)$oy=aQssYgYV7D4$uN4?W}S69cwy;`S<1%o4+j#U)dHK~{+a+AQ-5v$RnyoK?g&Xx?*Y(<(Hu^9;oGL^y>{(#e9fX_J%49X-C5m^3OKc`zw<nNfOnh8`b4lV+yYFHcsgaQsMUkZitR3dlB7=n&ci3rOV9UJoG_-;M*oo@d@JN(HT9nyYaM?f06V{d_cpg8?K#oCLd0V|{~a;J{A1&lCJA(_fvNzNreWN0E)Qypw)C9T$c4coHJCY?@fm%cBhqdxsfrtwjCPrKP8L+Yl4(M5O7{vvdAK7Z~A<@W{br_R*}K}(Xb+_Afz2R#hb-mm%5`5q<HeQ*AQ@S8^Ya`|6QI+<rLg;c)pp9wTW`s6>|DWl66nJGg85OgH$rw}&JjZ|`s55gB^|GI?n{d<=R4KPGdC{6)~cX<~Z7akISutDi6)ZrRHs5l2nATr!6umHos&xYXM5tw$I-2IZqM;-XKZh{Amjt92mu~Us`c1dU~5K+-2Kqw#pg|gc~lXT>O126?FWHz2otu;fU)`$uM18`(GXh?7zI4Wd8G@h+gR*7(}tDzQr&E~83<b!iD4-7a^r<f%KkRVx8It&E23FmTCNjpOD%?wmyZ1%R0@b+ehaK27^bw3@1>&|ofwq{5Jyzd{>NYLj~Y8bwM@neM}{N9fHLp#FGLvKGJgznU}W3L!fhvRgMfPnCorvL>U#u?+ke$V4$$no;*$fw@0GK9{5Hut;c4nw#u=Zume{m7Er8&0|GP5D9JY&@7$E^Im%dVG=lW5@ocAK{FVvU}tgr)<_RZGZbd-(2?h&!3D@LOT0j!f$?#m2UVgA1>2w7=QN9f05^VvSmN%QPNEXBV{*72%%F4-{YfD!pQMG3H$%)j30N>NuhgW`On|i`QwxQuUAeezx!vD-0vyNNBiG&mY@?ZQ>N^uQ=gDs?Dogc%P*yz%ToID*oSgTclHQnPt1l#?fKvCJ;rvvNcXrMV4erPo#<eJPJ74s&h8x2o{sB8wLl6B)EhSS`R&vxB%_4!-TV1uSvQqQty`N~Naf&cs6|+duol5_EDjYh(V<Z<8_tu5L_iLSD)KyOV`bJ&BoNi>N95e977h)k!`+KgnvVA^r$Gk=(W{VmX=q&5q+_B3Vwl+7hl8V|gTrB~Z34Kk%5mvnHA*=Du~Ktm@7r2G0<tEkbeH)#n*jg>03@?O03aTcjRfL=I2@;O8fYK1fe4g}&_wiTDIOK!Bx4zBh%%&z01S)(0000bVZyVXMg|*3FASA*Sa}N~x6po8)(r)+V56KV@S6+Oof@L}BN}^nZgP|VAqW9w7?g9;R}_Ch$nN|km1xN&`9P=JfbFeD$H3<Qu1tMr7U0%YE#^Zas(gU>+jWI!z95gR3hg;)Q&4C7rrBf}|9?`yZqfJGb;{zxGEdqR)v#zpHPd>m>H3+O1Ui$~7Epw!2n!g*?-me+Dbr$)?z<4A?6hMA*as`}bqBTHKIX*R98g$V27v2e@%dKG&>#=N&-wA~;-BJM0<@t*=LiB#tkGF}+aT$*z^BxICh1yx)8nYz{2Qk*_$nzj=kSdpzROD!_(pA7n333tr=GN!Fvsn|L-yHu5581;zrSci8}5j#etlXYlObcis50gL$GJ#RMX--gOo6s4QEWRcT^t0%A-ay6g&pw`B%SaDH|g(7TLjaw%HmGv2!*??p;7@WQ*m@w;T8qNJLhSaR5;px^C$2}>JF!4FrNEQ(B(dJp0*Fa$u3`uw&v`7a!kx9JgwmUo*uWCgF(5-PyXWY4@53v4crDehBuQS=RWcUOB0~Ub&T(w;wx*jLYmup0v1h&`0{?#TBxk-{1NSp8PMV=0EHhvfm60uFol>|z?dVD=34mNWCq-EKFu|(U~2c1(@qHLqoBjQeb!O=7oO$OJeWSB<2ma5^E@y)Ai{?3s`~-w&SHanq9F1d{UAPN!jQz-;KBOc<f4w6c{Jofg2i1j&&EUcEx9DP%d-&Y(z)QTN^3-3g6u~*64P1r=dOTpwfaer%H!<W_~lN{|8*Z_iWx+}<Ipg2OJ8SiFWrRJx!#BX=5GMYX0_gQ&Q}Flr2&8ieL4`<hIZ2@dE_eK{djWvnVuV(P_xrAbxH_J(~D(Qn;R>56WhYT!-URY-+3^HORnii3vuhTl+SZiISST;Uw3ng=B#WGhB|lvo{!e-5V2e`iyo;2gp5K8H}7;7a$P|0W2IRW0QU13p`kDkHy|;ii_?TY;GqYGS}!bqr$&=d+SJ>(XI8Mu6rFw{PG`_kcvWeATIBwRutgfWeh17r!<rcFZ5WR)w0WIF@Y)^PDoN7E*)u?9&`MyWBJIlmNP?_U*bO`$(HI`%s79VNQo}BZd#VwlQ`L3MSUjXXL9SAI6A$eYypi&_b%{OD5i!SzXu`MP&Y@2@D<HL#Y}1QPJB5DI?C=-3f@*tu+t~F?oekSobkK&E83LJzG_8S9C;D3wd^JkCK#&;K5=qxG7T4j5-O?+;d_7cF_=C=hWd>`pl7qA<G$1)v^Ijz+%pX2wG#e5N)0n3n28dDx8gD>>3#(k~!hf~A<&L~rA>bU-xMi=xmjVIJKyfBBFY5KITPIc7q#dQj4<uOE*13tA0*^YC05@E|mpwz9Qc6pvNIk$F{;AAXg*FTTT2$?zMk6eTf|029In^M5*&<f#mN{2|Bqubjjne9-xDuIR4YE<+_?5>DC#ykBIu5@|i|7l^AlE8d74=a#UyzrYmIDr8e1qb!S@Jz7GHzanXwf9DgIOqmG#VqOOdlJK43*W7b8_6Vd`thPS2913kA?g$In47+=&h#P`m{9i9zN1lM%Astov|KVi#2EdSwk-{G^`Wb<0o+h9=@?uKnDfzL^92!whDio=QhCxfdqF3@@l4PwR}iCvzxWjDNULDc6~W*EF!pg2dk{p;20TZYGBfYo96JHXtN+BWJH>$5lKe|%)gA;1AUrebwjZVLy}v|QFdA|4asKPbMpqdf0IX}`h6EQ!RAqgOlK8!{Epmj<N*jg_oBU|CDq<-F)U;>AWJ3`n45)SA~AVy?C$G_g4&=EBr!k4twzfoVY|%nJ>pG%Icg%eOZMP4^4aOQt*lypgmZHNDXVKU`b9siE*nA4Oh8{U8m{J1r+zy$mCBcm<3|*cCb|HQwH}j`8D<a;mz(5e8c|}q4U~>gbi+z_N%<vB#Tk&;hEZ?pYLhKrtGNKRy%6tAh%PyrtCqA2MGa4eD%ucz@RjGCaGB88QMA3Bs&r0FY;zERA^{e?a@!cUJG(+r<3NW>R0nzNF8H*Q`lu*NXgg<^HNgeDGtothUJE;qSCEv2YMK~=rHxTY@jO(Lg6HNX{k~LnYS+bwd0x>)o~=My^N(D%cwTTe9;jC1EPDB3^k7@-P~(*m1DsW`yGdFaUeH}(rwL_;GQ~VgG{(m5i~xACD62fY)ULN1!rU`4mys{BaC@IJ|K1j%Q(<+zAOW1}BM;`Tq8kP&!9n82o#URXT*SYeD2e`EcK}Cxiij$16u60yLI9RA<Nv42R!Iy-vaF?nUO>s1ehC<=*Lz<LI^b~aFmImeK3L#Ac?aB@F`@h2Hf5|wW(IsPvkoh|ONcB@>1h~!Qw+x)8dhsP*Q=G)j4F^4+a_c3=p<g@YW=}zh$bdHq&=OH*$8G@yMb6R6NRYeBI{Vvke<~yzzQLSBgF5+q5@!M0u*})RBdazjxs((sH^-?w=vl=8%#jf61|9YAZ=58-=X^s+yXnZ^>(#ypmWGziaBSMAQK%NhVYpa6IOzr=6F$eBdfSSd`Q&DfTQt2mMC{A*s)<7++h#`kcD8wnd3x3j}ny*DN>hi2cCk=;QNu#{7Eq$PkPjHPuPvLB6Wy?0lNtRc2%S+5%T)s*Vmy=#-a@m2aZ4$BV}MJiHRf&hpYpEy1&OWu{#3K!b{$4f=2}b6TawGo4iX8q!U<%zE?!k;!pt|)C^NgU~C8uJ06)@Fi~!ckp3zocEyVNbZ1+*X>Hiq_YHWgxoe~Xg)Lt~zTXyN63OBUsB{Nxu8Cp~G9omSL2XX+Oh)=q=dj<3Jm|kIfjSSLl@5|%yu#^^Bz4Dx@Vf-q(L&hb9P==ne?AoCbrXon;mCRjx&L&x2!BBjX@q>}Umo&AmBHxlh|P_YXadxnG40)X9EoQ`7E3|xvt_5@j8bI4Qy2dMO3N*5AjZU+%c_rKElFJk57i1hX~)v29IoByEnron;DE6oCIB={;$>dGWsM+dOFt}X{=7~u`MT}9ue9uCp$Xi7!rkxK1oeFQVZiYK;V_GyAYE1pcs-yWZT+nMx%si|ksvsXN6n=2_m~!#Xn9~ty_K}r-S?EbP`eeDmuv+3<#3RKntn)eAy4Bo-aS8znER&79RSmjlWmy4hds5PRSY(zuAvB8<gFd?MKT&+Wd}L>^(}rg47L2kq74Ftbg<Q};<yGCN^pkBWKB`fmChgf$^MnP=cAN7j4OBZJL`#TcR)^i-l}wa&a!O-g9$dJrTzNkamE6z5T!B?c~JrvG;n4n_ytdQv*Gw1MePv~m1|g+LQ!XgMDlj-n=FPi>|gs^0R6RE@gZbyq3SV1oV2(x<Q6B%xOpX!F*iB-F$TMZ=osrG)*9m`mkfi=%v3Dp8VsssQ#@dYWMw|A>m0}la59f}9$lmi6#O*God+AOszB(dex|fURo-8B|ACIEACIk@ZaaSHdX+X+RjrtN{f~NjDb4wL>G<IRP`5gS^!Ty#mPCLE(b>>E`i%7kpM|EpJ$qA$-(7o?FSS1eWHnB)>h)wuZ{QMNi$nBv^qeD2y8+=v+-X-EM8F#tE>*K++i50?f1oDLuA&J7Ts{H;lw?@wMZ<TXAc7a&$(pnbau9YKbA%QZs32tt!r>MM7{<6b8&T95nz}8alYLRq7r)(xod{y|^_zl`$?ys=(r%5y5p^R*yMY@g_Xjbr%ZDwr!H@(dyqkd>fs2vR#CydU;dsJ%jqGOLAc>_`W1vz|TAmQYte<o<K_0_KIr#%ZmC{t!4BQDr2>D?MDaD@9UC#^40!apiylJB<tg6`g8O)?n5<JI&O|hQ$o^Er1xf>33_-`hA+No*LY21U8O|gY_0(swuNO-4to<MzMy+`e;dYU>Yo&OML#UznXV@~T6kKZBuw?7FQSV(uVO>=6*t{(iisjt^Hr^yxTNdk3-Ci7rHLSjt1HZ!|qrOxcC%tx9m8)e8l0i*1`%>&!I6R~~P^uR4sHEjVc6T89Ptqdrn9(~}@>+&A(%a2mb&;VH2@+_$97^X%I1^aNcHMSbhhF`;3lM<agxZ#*&;K`I4BMC?%`6X9BHAKa%l^0rR899+m1=-w0KGc!KWK)6e=+plpEW8?4Kf_IXFVf9`<Mc9;BUnD?SRfC&=_&oZ2Np4<exlTV0_AJRot>PtYBn#vRQN5!@{<-gxA+WSli#Q)l5f#}5PT-YK<SOeI6GR#4TTOx&m0nzewbXTgC#I@5GhxJOIog|6&KWC@MR%xp5V|Cr9+k2l9sI}Z&PscHCYPptRGzM^Pz&F%bW^76ldw9^>o`Bn%LAXa)N+}Fmax9z`NpB#LoWuCB>XeI0gAqw(pqeh4cMqEL<S@3=qFM8Q}O~y}q}CZfgi~WSmkORR7-2FDRJ}5!VGf!CvO3M&vcBVr1O1Q?J9cQ;oo>#T}F@eO$EaP~9GQj8Z;@Iz!jhLRon<Ys#KdjcV1N!Z(5~3tIDsfOt9Bk(7^CvNPo8$)c?+6P*h}TBijOwLF1|_zEKjTZ5!o*@Zm@@DLYNk+bICQj0&9t1;72WaaCz;Xh;8#*v|JEr8Ez<zPqP){hC65>N*ahLaMd1L6a4XAsAoVZIP>t%{IuuZ+whVh}oJ#{P)V-4AtZ?%Mn_^;{{ZGy_6?bsUMDYO{gaTK-?FCU-6^@gKzoz`-Tuh%_Q)zLSd+L|w{d8l6a;*A4B^@USCuJ=)Gw16dA;I_$?J!X+Ag#!Llzyj>QC0Dm6<6vi^|%DEc9YxIZvx+OEm2~ypo<5am|3}eA3WYY+Ed3y~y!XESloX>ei$y8OBiJHsJ>ahpkto*&URL#c(1)FsI&ru$5KwBe4r{H^!t6K7X8}iFojXI(d3v{-%TWLy7DCvib!HuGtIA`rU7yghhmhUue#kX+X+SzItR1sR4r>fbKhas`0+e_STvd{t8018T<Ybj(iO{j$4sg;dz-CFJNW?KY*?%otB5Fvn$FI=EmL17|BGhrbyB(<vaQ6zk&C47?s72B;qvppLus<4QUMi@w*{|@yD+F%LMv)E&lr*%z_5)mVuyK&>klzU@O0%9r7HQ7P%=Sw;kG`*}W$A->l$G1QspWQaNh)=E1%<x6u^2eF<?DX%o1Jb|UtT;b{eB|cXb|z+@;V`)McCg+h>EkI?mY8;gjs7$hCo2k#WeCYt-TaIPLK4!)-}5VHqY9#0O-;^Bj5$r~GOtH4%x(U@rjc-Nm9w<}gd_n`D;x<A@Re=>Kj*qd3h@m?kC7J4iYHDnswxb5!p-eSmpkVuKS+`+;Tuf%D~~;9!5Jm?@`mgxO1Dg9Ly7u;Ia?Ky;XCW(?dAx)5_bl6lS_i7`-19fu~?B<!!r56UWdUcMaaE@vH@BRdiM<M6{URU98H*!DzRLFwkBK`8fQ74_MDgIh-O%oh7yZ)|7jL{(+)}H=gpb`wr4u&W&lDiTBEhLh&g8DuF1MON5#29JoSiwyKRm;%041amt{Jp9$o0uU+f{~D6~n(0ZJRuTHmrC3|0sKcaz@%=OR&)F2HJ#=9BCWFM35(ot$nNR3ym8JMzlZ33PB+MUz>X3zWHRCa-T!F5^HXKzmALg4sdj=ds5C><0z*`!OteyGWkXg%l;yQ>=J1^4^P{e;rvtXUNeUo+SCRh<+*)^i!Nw>Prz)jH23!QXb|GY52?U=PzlaaA6lBaOIP#<;9eU4K-u+^)-Ss#if)9kMqTk(Cv%ucj_J{EsTPS?%szjM-Fy6Y_8Y)Ob8>YCRM`54TCu{@1LRbD81X~47<_80Eu&G@);L3j~W;TYb}o3wOC8f`S3BDg#lIsZ5sumwymg;Fu@T#_paPU{IAh`uqC-yZJ<D8kNlh3I{#WPF;k(Snva#9<e6t!+-%A+TW4xD$7yB~^eoCpkS*X>i$f58_Aoh0%`g8}$Muht)o-c!T5LFS1v>64K-h5uF-ii_#YG+=rf$vo9G&P*S+_xUTxSv8#$<M|vi6ZSRHPFy;WT#`XM)8YXcHyG>AB53$M;+|sgr2QSfT+Ly>Fzs<`Z8Mi`D>}eD9~D&BEVp*>wH03NF_w>vUsRl8!6WEf<&G!Ex2{G0Oyi+1N`!vXc#mwD~=$!M&le1SBZ}ji}O2n`%7XlFS4_BbACXLxhTkJt{xfy+U4R0;56gUYvz%c)}hvRGU8LcL5~aWcY}_?57mXKD<#@lws@Rl#JcA)a{@XA3-lN65ElXWlP~jMQvFfNaOKu!xXkB_bv1XMsE>7&Ck#&j0H_^5m>#dm`PDz!Bo`MwxJdedGcy|oP>bYf&5POlW^47aEWOC)3j8qoUux8o;DqcZ`Bax78Gzk5eF<aEDB@GTYfD%KqAQ|+!o7tItxS51<0CL6T)I!w2d>AhO{oilvbl)$;8Zxf#2jftY;48-P=2HG%l})&2BC9lnf3nGT10?)K9Xy`^95K=(HVd`^_<gT&hkNN=JV&sELaSK}bJqdXs9pK|O$&%1*YwK<#MMb5u{aMLCVxeJN_6azv`q$7Yn^$2eVN2dYN4Obq;aP(4~zDHoZ2r%8cvw>okSTYV}WE_J|)9ht5_1OW<?M_~PnUCKl}E=1KcT8gm0_zpEGZ;H1FVfFEW+i#>474Vmh34sfe{O=o508Q>`_!7s!!xra`BKDw8(My7Fl*b9`$_qAJLR3UQi%3QHCb)Uv4sY;av79F*id8~W11@kDMSl)fzcOv;@GIkws-a_8y;XoBp<jki#I%l6-{WYQp~WhCV?|sx)dN?}P(Mrv!@&)g8>>0K=glIFgTI(1;0UsS_%QMOLCyd~9&%HgXih++60a=n78F$=r{vJ7$hpzsPmPf%mz{kfEteaV;!|MSY2($0^Iz0k2RuL!&IpXoiyq0PME|$W@`V`y91s@(AcVjAt;^|ik$%@7q5h2a9ELz})NT2*7aA3zFFciZw?H6TBI*T%FY!KewF7)vgy{JPWex!D;bIz?bQi5FwgpM0`)_->SRp2d1pK-;afj8K5v^ar+tH`;^=9HHR2l@x1@`cHu}8dzTz@&j+Yd+ln&<8jpQr8Wy*{@tzDA)p$~%<Kd5D(uhg4Y%EKR_~+06pR?ww`OWi|xs9}?Q?$9t_dbKK9ps{!r;YiYxMV><EXU?b!Q5^DW*G?j&!tDQHe6^GB@KAG4TrzruQGvE~cEtE900x8TM`D#TVTg*peHQPew1*zV(%ni%5tEF6n?~EE*iu!8~e#2_uQ#3sW8BC>8JNG4qf(?Aq=_U6#o&R{kMga3P@B;#ih?6XZBT(?h#?K~c=63%c#cIS~2~b=KDJQ9oGUPeV)4p^bTI?bTwi3`etfyE#gw<!cMr~PHjm4zsl8KdbU@VwnbGVA>xvkwwNYm0M3T_a#rto)9S3BvURwV`)E3yTTKpv<?zIqqOa^)RnHrO369MmsrSbSjDP#}EY;(M|bHO=5)YKLIi^yknh8co152~9m17QdB?$?Uw~_7=Xdrz(^@5b9MIqZ0a|J@u=URcce7R&Ij#<&aIrJ*Q7L$fQ1CsHf2%<M%|oJ_^2BlFYUes-y^kLlUoc&XrNx;3y><u*-t<qK$i6Tm?R21s=N*&1PFy5=F>wTuMP-5S=gHQXlN;b0tTf>nt0r{tfM7fQJOzX<BOv?L@s3BxLsP`tju*0~uZlDnX!=S(*0Raj1h!rcdygYFbrH>Zc|;9I@s;?t06^a%t%Ed0F%}YKJP*m>_R;Gn=yX7h87^$pO%k*Oqx)(iO;vC!97vs-bxy$`9>LsmPVHFt;)R0DojoE)d>->Ca@iAd1H(qBSYjE(r4zy^i&-{F{1`fkQt2D;Djz`(DZNhYVZ5)x%+`{G$K&8f5sfEpd2-IV~whL2GuL&t%3@T7LcGgxIyqNKZe!Otj3G(f`%tfnlQJ?!*VSz?LI|S8gV9tLs2vy_c?EJ-irJSu|J7Cj{6jcm`7k8L%U!6(KDJDX~}YRq27xfFEDcsu&;L;EkTQFhCtIQdY!Jr-1#TA;I1)v-4*pJ*qrBbaX;+YV~10V-liMO^DfkjFo~l*C>TZc17g`RYz{N6ig-!wm%@`0NG?1;kp-mt=Znj*Q<}mz&h8C#dT2`?sguZx5$ufeY`00MOd&jL@vKquM*b82@k?tA5;d$+6%MC7<BLRW!&8XsmmeT>NXVGv^Rra>lNCWoHI{Vi-LVzSx{UrOCfq^ICRXzOi7<1W!9vS7U2+M6BI1q5mT)`MoErqO)bLcO9c^XLJARTuHr|(CYj6H;A}c|q@TvywFv#Zx}w0DD!I#G*hh@tSSwwxxlxl!PBOXI?syQsIA?b3SkiVI@Ud#<iJrDYu$1a|DlgsjVRM8+9D+m^$a$!z{6`x?sch%|CXS9q7y&^3)qdcG9n`3@(>^(c8#)3oKoO69m@CGSrCbKA$gdojnyGKE7AGJK>BJf@%m!P?XOkfuJCFnpp$91(z{{T3d$MI*pYx=2Xf6$?-m455l;gKS08(iQFFwutZLU{wi&e=dln9Fy7c_od5vAijGix`dSqi$2>9IMeWj8E<OGiRr?q)ADT0jglG!b<auz*44*qKFqls#oV0v(Q{MbJ!xj?brO<4=RH0v>p^$M)k`E5^p1C~^?WeGyzjpY#h_6g#gUO=@K*ruXK1tm^7*GWSxh`n3Ao>Tgw@zwJ@hJ*e{H3nwGhyJ<BdknFePONtr2#>94zq#Z2xVD(l~-86Zb)0zHyJ<9Gm2fjQ?l!)q7RHa8(%Upxo5-}wr{7e6bW06uBQVX^D0k`wk;i}Wu&jX2$O9XrFgT3M^qYGRv9%h-R#C8hbjg4)Bv7e?bX5nU%`r{9@ii2FB?y8UHVsVZ^#i>CD<A-K7!6~+`n+P`p?>}u{vQul~Sq8ocnsAH^m9y_~ZvmZYgT4hw0MVDE9)EA^)aCMBw(e0AyH#(HloG=kpiVXZRYb&)@Sb;D`UDf4shM`77b^=T3oU);jfx$Gvs;VD2a5tVP&?|N;)*`!Uj|Yly$|}26yJL~Ahc&o`yR`INWQcmlZk^EfUMpg;I>BwK0UT6>oFURx+B=7`;0P()|lP%%#3^{Bb@WX<Lt(A48!6YWupN5d%-^4uuQrS$Vb7LCh6xF04f2%Pl5C<GRt{zy@JEBXxrm(+FQ^asgHh?L$7?|3%H5;S)xl2%H+iAh9>n|B5GzgrSICG{inPtHJ<1a<}%;y%OGIfQE4#Jaym4$(d(yj52&LglH#M1L+X+mEPA5O&@an^Y9_{idMrCqtPvwB)z=q+hKyi2Pp`<fz@}D{rF4SCe<BMQ2}0I^E2?|n##Dpj*my|!)<VN$O3=uhim3v){uslKCrg_`^r^<$LD*V_Kd~+=t^!0>2}#67OhL_5GVu3?3RrIlk}6_OE&w3v<%yL4Z75ELts6bN-*K2st>}tAev(mPZTbE=e&<bj|MG+Iwlaq27-|7wZ8}%*Be!FOwuxwJm}W?!QQm~Z!`@Hfs2v5M^xdnE=xP?9HBduwmCR;WWVo0m>QIB1`^F@-2rKE{$L>d@Wbia0pzsY?zAg1uZ@<ihx)}oWi%{@Uj#wTFYh<!-dJ_WyG#?0##ASVur-uu}Sh@lQi0=c;RMZ*bG2b3G+%&KcxbY~ssqkb5PLCEwiR%Gp`YB)<IJj!K(m*wsI$I6K06=bzC_zh_)*=M?zVU*SU#}JK3bsX8_EHJ_-u7woT6U<mbLgb@&|avRT^TT&=@}xc5_a^jOC%vmcyi-OGJ_Vv8mFITTU5nV8F!7ND!%7NEW9{gI#~pj%rV*olyIx0Lbe(<(`}(D_w>%NLZ&rfwfmI?jKEpmG?7clWL}jsoh)-|u|SoBbqCC*9H2caE|s_FxjN~_1)HLm2b)kp<beY^s~7#r{IF=SPiX9(p9uHKT5`>nAid()?WV2-a+YpZ@uiOqF&q{_iv)fwOd`F)+59^FD+2eK?yjVuks~WH*H`&@m?-}j_c#+RA)3UDL8&B6hx9mpUBMt*E4T+UCWOV%^coITHS1&v2mXXB*YPkFSY)*E0d%>!hnzN&;=LEkx9uY#x&Z!#chq4S(Mje=5B~J8X~Vr@a8jtaMqFT+mhAzj)3-pp2Y~j@skDd1RV?;6#&~-)JP0${Y+~2Gaf<kHodWolMmM=j%~wF1yy+HsxD%Age#UraGjuKS&=Oww?iX4fe(9zMB8S+ffZUhR>`ySeY0Io*3-j?>7_nBB({sKAjKpXu3yiyhXM>k)D$nRB2=R_;=l8Y1{HEs(WjnsK(?v?uoog(KX95F+_@RzKiMEdfV5K+H6G{*w4Z6SK)=({kqcV5t{l=OBwd4DI*`8+M{H#OXx}4c@T#QSo9R#n(zXaT5#XOnSD%)I%f|=<a?_|bCbk~gct7*7FswZ9MzkMJZ6DJ&;*NF%Gwbhe~zqqH0VNyuAce0&gqg%2dk02LAf4l)P2G&170V!_xY0--AdFZGCERv?hWmICYjc9DFUb%Q18#-WxI>q*es%N9QKt^!X>63<M(t%y|!t&NxtbWHR&&WS~K#JNM>-5ub3!*FRs@goPBd)E7KDSuOP!ME~9H6eNaOIs+yO4Df|8tR#{7^*-V`U+HV9ORu);G#)?g#Lt(HT89%^2#5AQxHc+@C^MF?#*H-O<F7c?%OuMj(Nxgj@ifNw^Wp^$&4j2ALumVWxg`1nghg^vKfnOO~RJib~$1*4k~CsTDuqL6AB_-&H^vBfP@z8_K=(jWePeiNod9I4p^b;wX%C)JXf@@S)ZF+`}Iz9lM5?32?S(2ru}Qdm&IF5!!SE1x>f4b2@EV)*{Mx$IIDyFfcY<qcZ4VON0BTYkiUSwC6qyyyB~i^l!L!%psKci)dRVBt)@-->lic<bHxJT(ek<(Z^ag4f7I3&>?KZG==Sk6ly>@fsQd-(2Jc^1{AYS4#bCeS%!%|)a>TSh^~SGDO3j`>(mKcM8~s0bLgsOaO@plyKwPKRlVo1^-=XL(&vpV0w;DcS>A_QEex5n@Cyv(rwgqhJI~nLyA<EZgZESC6=6XXD2g!y->H$98wd3Ru-!+N)_(038os}`K5Bin3!J0zI1+9P?qUM6#`FcBI@A^j&*t+<!v}NWI_H5{m_PfH5M{Bs?lg4|lioCL$i4|RfK`I&v0RHMUfB|z1gr3-RPn-+)SCx*xK8R89qpOZbk6W#PM|L3YlU;1JVQscXjnBk4?M2ub$b@8S?UWxt9yDU3~v25G|C!bhVEF!l`l|-bCRNKJA(&zwT-mEaCW0xis)+(hw5~_(Ugths(A~z-w7rUMSnLcwJI~SPbwi<aGq_WvM-_+U<?m-XA<JeJSq=MWGQ&L+)crA{Z}`5<>U;5flBmB_gwIk`jOt#W(@_zi;Ve|PfyG3_lQN)QTA0l2qHOVwgAQ(e5i=M9~G=KdJT1)AS9f+0184k+7vHLS)k*58!C<q1+9N|2-L(<_1k;20~w)<^RlwMh@P<;p{ou?Xx>O9M`3QYKA5e!S&^8U^ej{jKyV}+ti}qi+gQ*s21b>xR1|lN#Bgx0@(UkOPD!f3uhmxf>}Im0Aw)|~#hFajI)MaYL9FCOT`P>~hW4YG4#q6nQ&P*EaI@-+CEDn&OE`c06WQ;DUT@GkqB}fcx!o3^5k>wrqNvHv;<WemQvUs`z4DW=yu`%j@V%Pw85~o1&rV~vmg;N#B+?TUq~9i+Gpfpp_G|!qAB9RBurXVlYl3mbnRd{s=K@IGD&uG+Jv9l0mX|A4>?#L0u%GkD=SkoCwPNPDuf@Ve7d;VQJ4Y36SjdtJLr<I$$CV)rG^NY~Xhxmf&tML_tlLe3ruT^4BIB0Nt!OSL{Xi0ukfD*p5E~zgkxP+p(19AIQanxJF6$KUG9M-sLSChphiqOHS@Ron5!z*B?8%NmT@@Ii1kI%?MA@77B-po!<d4J|(VxMz%>b+insCBrIf}4#LwcgC!NBf)uqBF0mvht>sl!!WF0wYhWC}II0H&xJ0p!NG>g#x!(G@(;5ZR+8+ajUH1cHX5@Dv<|t<{xfwmLQ<NFOs<-iUzV=u^tms2M_?A&%hW7eioh;UdA?p0FXotW=cZW?#bte*d_Yg6Qn5tPK+0Og8>c#A1Vk^)yu$ZUGLqulq!gf4fv%HMxO4BMV3FelYp28(yaV1h?0|I7ZUt4`NA$t}`UFF&d?Rrw7rqwWfF-fo6nh`DJ3LoWpYRZj0YM++4BIG4MNb^HvbJtpv=c^=;WyFz|d`ASRG|UErYmG0sD&lPq9Ca_!FtOOzIrZNfyG;nzwtHw9>v;26QEA6NjD@KaBD6o3>Dtpyv6sm;{7cj}@=_ADbUU$FiV>le67Cm0N0peTg6QSI#xo+F~!Nj%M6Eg|cW<Xk?Asfzvbo<@wUXyZUwtrOAIJj2g+5yyBh(7{(Ce8_8K*aJ$4Q*ExfRu0u1(;*zlO6}tg07}V+<Ck~LzCXd;+Z$xPe7cme2`hqmFw;TVr73rPB_4T<?UF??j<eZ>gD1H&0`C{j+VdqHFc$=A`tk;zNJII769#=~9<G8XF6u52sFDKzT@%I7s+n~;{L&OM56>YaIV~(s4e=0d{unr7%wwYryA2B*z1AAWeux}-0j@_7XIftELYS6UanhES*T<UFD<M`zWRJFtEl%)N&5?OT@M{deGhxx%1SAV`D?GWl%N@Nu+0mO3eYLN*jG3q6bp+1#a>8sv|F8&E$*|t-%j=hSSBH^pN>mZNZ`I;B4sb8Mbf(L*8tO&XZDwsN{UA$;IU+H6<oRX$2z{$8KM_Z9unxNZgO{CazffASd_kS#WZ5U2<>X`VNCrhe!l|^@<8kKYtq*%a<Dvemow>|7V4iasdM2A*JKH!YQ#M{?sdTw4OkP`xy8!)SHatPo7MEFw9e_)+JKn;?^<-aY-52XkmnrTpZ@{($Mn-ozc(r2Xy|;_HFSLRt5)TXWh0-Y56=r8mD&H#1R)3xmfnYRm&9Zwl>UNLi<^Cdl%iyN-?qOF<=9~!k{#_@9VvEpkPDPtGKjC<)q&0~ByPeYgY&93yas{?CK%$IAK0Tvo?c1dN;jps5d{Fr-*y${~Hm+1Wqp4eK0gLZ(*<9;D07Qi^B?I1pZS;7{ZW{ZD^9D!!EZxdXdo?C^RYzj`7%h;KLhZAp4b)mO$9aIAA9vT7(A0`~i0Ep~Ie4rqJ)36dqFjd(%3+|P-Bo>q^acrTjvF_e3k0zOPtYiRXeOo>vv-7(5P-CEH`;YEa^K)IX4s@GG%+Sa8znrx+=2Y3_!_ZA8$WW^5EXjTNJyEPU&fYza609|$T)$-cP^Sw<U}PCldRStxWNSImZG4SXo{lLr6)7-nm5+s^?9Tmy)}dwC|Tgww-nGui);3wAyZ?mjTlh=q6w+h{@lVF`8N1PCcqD=%-3Mi%BlDV4Lg!rOsf(W!6h%5lbIA!&8G2)gMh$0sxdP*pgfs59UlxKNKln&WBDi(ebkf&i2<@fkZ2)DMn5GC(&YCIQ)#dp<0|<p!jrGYuNYB`751nuw%-->gF4B{n-`Bbgo}O3nf8TTxdDgue9`@zwqC*xhgkR$%uqy1#{iQ}{}ohQG=>y?qd|qR^aaBzcohk(X%Jsn65;O_Zzk%DrftX03znL@puq}+d%MMOQCtDMn~=E_RN~4y1b~-b0;?9f^0U_dj+&;@Wx(CoE3kwK1G1a0umQUYbuXeVU~`sY;wdUVl$MB|W=UN_ujBM|U3r8WC3Fa69psQrHZNVO7Tz~lolP*Ib%Bj}IwJBMAas$~Zzh9A3QYz?A`EL@6m<*8b=}n(PEKC17+9K4>5-(pb69G%#zwKodD7=(UG<HYS<0JE$j0JgMmqNSK_g~TxHxR40xn*P@g;>FuJ#qd#dEe!445Q(a++Q_e20=p(u5h`*2&eOXf<jF6=I1j_-G(XOpL%P!jjS|sc6m_ZcRrFgf0$hltzqg#-FcrlqCtd8wNm!Pw*Qo+qER14@H?NR=+(y+U1vKA$i7r8X!~k84uC{(H-J*CxidMuha~pvy+HVw<OgQAAYt*ds<vf*z#`ht<?=L!@6}#JFlEQB||P(<vw+W=+(>m>DvHSp1$k@ers4nMz3XYpR*HWb7vp3-?trX$4JvhMGwRE@zSIjl(UaKrc@G{%4&p`^uzM%gqw7}9vJY_l|uh^8Z*692fVJR^=|vdM0L^r&k3*+BpdmE4U*=jeF`>*w|_inbdP@gq;Wh{!Sb&@kkRB^z$^*-gs8ea4TZ9m$!;&#)<l&6<p~zZokB_2-z#{!fHKf`s&8~f%>R#sEknHToF?>kG_&X>=b*``{MESfDrb2#o!af=49e*z#zT6t`yT8hXv+`AI+7b-+pW@Qxt+KWJ%vfvav*9UL)@E#j_VZUFfCx@W)0Lc58H<@XC68(DEi--gCvs(zq5<&uv66u_uD18hgVEb3!C@6&_y^5-!WDg%VRJ(#2O1M@5t$)@T7$@;ltb`<6C7vV44>(kK<btG!DubQIn>>q)$62(9B}eBL{|W)dQNBYdnRxU)M`u9Dbz3@uY=4=W+abqbD%PBk-&}Qhz6!RG+APqPfRsZ-*A;ZXrR%CKS%OQRqZpoDt!?7^x0yCIV<%v-2Pp0P2Bz;_^Xu)qQJ+f9D`WqgIah@_zj&3Sf<kMhkdni&99NzCd*QId$a3oMx_nMzBYvBO`WpI$mY2wj-nP_w7kZ`CR6Xp5Ee!`dbvh&O#|+kop&$)%|!P+h0)Z@PZyBFfj(zPE9UUWg;nL?)c?lQ{WRTP)LR-;m-NZ@|c~hN9D0&b9PrQ;j)#g$74G{9zOVnd+pC@2DeDi<+z)38EPb<R*H7;gU_@&$1sUl>0%nrC>w0nMQ(3`x*lytzF<<Bbtwr8798Kfs1bqGRWu%j6BRHSA8XX@LrKgk(wr7_)6BYtbTl>;xx*PGBzcbM>Xtk9BW@Frty8Lw5GC>c@RImZnflvjnj0+C)?z@awcR*Lg?!s?%;Ku%K|cd7sj<%^;H%Shkk4Y-z@t2ixnxa`HQ2552xT%?k^H;=@m;wZSW=I@uwUTmR9}u<{TR@xf5V=tc}VHwAK?&qe-Ix%e!%7Z2!0YpIjG1P`R3|Oh25_pKar<D>+*yOl^t|zCpX~S%dM8V$EC@QwP~M4fcZz^q(x1X=mKdN^DS?r9EM(4q?*n2$SrNsIxVrdnc4u&N)N95mQ0d;Kd-{+-YLE3mAY8Z*p&j&zA9I|xPLWvO^aQ^W$z<b8sfI_{6&0BSiZE9+<)?2=S$3)5ekJdYoP<m_r+nB`^04MdT!H!egu1*Qdq#PsP7rAIGE0{4Z`2ub47T806BhORqlo!-)_!0kUv)hB)o2CE=95Ubdxk50YE^%B(hKdgBfw7`}c#62mhO>rxdkjo}Ixg3JzTry?F*yWdLtL9-79iS7Nj(G+Yz0C*hB!t5mNNy(6R2%7pT*FGeb7V%{1gSvj9=EVJ`63D7SFCprAeOq>|Epc1J)zX#Tvh)%d<zI8ssu0Em@(Ob6iQ;M?zfw3L~@I*1enE>6QCH@1em7vc#g=}r3ZaWi+45K9D%VJxzI~|9mh$tXr$&5*s8MNSG2MFQl#*~lWK9GShdlY9omCW*a;~G&(J((ifV<m$#W**g_yeOaq!kma$Q;{}BDPJ`G3r->N<D+mvpYeuJnT!QKRawMzzP)s&Fn75n+p#O2lX?NMIz<p<Ly9T%w%-|54NN<nwa>H@)NDdckuMX$syqH)6Pd$y3N0To#S~gQEKydA2J}-?1l_XIL~xXr@Epr%-^>9p0kt8Pk()c3h#OVYE}z$@u7L7&`*a<dq}7-IR!6!V9o7pyqrTRm3G(fbpJ{Y1(y&xAnLMahKAm;gp)x_9hGQfWA|rc1oYLio6$V}d1?Rq^RPQqX6rWzyuY?cyt(CJond>ZFR?2djn;eo3^t1XGfyA$xPvwQ&`>Id#(TNFnOX``Kq;`3EkwO-SxIButmk$uU3B{?m>-c!T&UIl>6Q;{g!;y>1IIq~hGhe@*QhWQfRNFKXzmrblulcI|ltK#D;?5+n;kLT?^5XlZu$g9h{H)U{uPoIFxJqa2>a80zdB&RSQ!e&tKEnnxrYKZ<{RyU38F<G^jm>=EJL#55JKYJl_T4TLJNiRQGO=Qux%_fkbSrxfFBO<0wxWL3H<iFSUs};mg?pTgOerVmFL=MCG~Q@jO^&eO{}@3HPWZaQOgB7Nt!XGl6#b<LT!@tlEJ7Xq5^W*sk--Bn{4FdGuv~U(?8piJs@-3(EWBDCZ0XHRH2{{85nUmA2jO;WNakUXc+stEwYT+(>s)yD<9ZSz>bxsuhAb-$s3CHrk$A@@_--g+_DwrMAjmZ`fs714CCrRNIwVz12Sjk!LSDgcSp@pi1J^Vi7;tXNh(HTm_t0EmzbU8YSSY@%hl6$H$e(Y|rru1xbZ5c{BGd|T)909{@3(xEg_)Ub!m!)+38GDnHn7u>jZ74I)1J%Pgp0Xj0m^`ikVMvGJi(-l$=9ViWF6@-D@N=O3A=fPj5hW4y{bsIi`A2}J_zg?;zAVZ3DhK;CD2QEz)30CkqhRLe5FJ6zd9^Y90!x3v0m9itzeU<-6^%T(Cn5$JLxYGKtsxG@G%4S35SdY4Hv=*;7B!s<0%937r9!1GJqNY3&Brmpt7hR!q65Sp{B_TtVrRXGyM%3|LrH2tre4EF;WkNh;ai5u4+;*_l#IXQb4sY4CU+xYk390k3S=-kwRWZ@*?CDVF*yG&P((7CNE+voWxC>c&+auh|zJ@`jvY4q}os4u0x6iMr1_&%;^ve*pCl^Xb38$8}ggT+W<c^ByvdEUM%#6)GAM*X0j~1(+5>JlKDJNpMVEf5Duiv;v!5p&@;!qkT9xo();H2UVl>Rt?Mc+zzQyMQyxhboIAURf4&~std%bHbvKFV!D&1ad`nHhvCVS1^iekHp+!22w_;lBIu+6xt`cZNc^pHI#EQ(hjoPf13IMj5iP~U$6yN%2*Dg|1qFGsnlR5P763TI$jMc?609A3#{)vjz*`_U$*dDNV)n)x#s`;qfWNScL*}Tw^?A{*w%kopOb7B>-)12wnb}X{-ko+gTw=NfVbv@u)XBG7qfu9JUgH1Ja$_k~Pj(C<g5tq%$x@+ndNoB`GNx`Ia@*Ye^BT_sC0{r7c8|*Capt*<_&{Gkd{Bx5nnlcsN6B<oC@+<}kIL3^=f<uS_xmDN^EUDL@6EX{MW(VgPQpDR-IJfyyHdNe(S_H9TL-o88^|frVVe>a?!BqTIqB%@d1hV|BUUq;?!g8evY*8cnp853pdVzt%J9%O1n`)5A|IQ=<4FXk4Ss8Nsdu<P=`vP$$$mYmHLU+?QRoi~-Q<6I}vrY0*(~~BCahiOXI%OodhIF5gBpZ$6;LBpgX<zE-nJY4CMuARh)|@Zr?4jxDWR@e;fur%k5Pyv!3A9sb`6H)3W|F{k2M#@2Iq%Flm$F}d%VRiw*;}@%@q<~gDOVLAvyyXGNuKzgvH|dJ^r&v;V_wI?Pktf07Zmw7`)BZ)14BlFQCefTSo=12BWs1z`dj9CxM?vsNJ5UxJ9_RwQ{mF>q54z3RwF0G?uxuMGEOC&O%GnrVcLkQ{iIL9Jqur<fytmgw|z-mpjJ~<!B{H+Wz{qrQ_hwp4dt(kUvzgH4yK}a#%@Tv>&T<re4i!p11N8#N7I7@oYXICv;bWT<#L4&SM*)8iPLh@3tWCZ^<Kw|)R%oh`Oeodjx~d~<uryN%TV1V)MC;bJ4Jkv7n~)fq4*30i)&LfWsf46zCmo8+He8J4o(|SkwrC8>QW;s{upx9%FdH&{z)->%K8896;As8K}h%oUbao)UE*NhF(}T87E)}4Re_RNRo8WG>rd}#Sl2?@IFoXG^N!13^kP|0*iQznYMP;;IVA8q%j;kzAvfz50vw`jhPgkJt+*Fjn^dEhv;#$e9>4<6!6j71WQ|B*|FfP|357+NGq@`2e$vlnXid1x;*=?*r%;mcF|3fUA|8p;JWBjdEKNx>2V57enZk^6ouaI!Q<ErT?Un{f(uv?Y;G$MCxn?=9KCen5lHSVCjJ>qi#^yVYH**b4k^<$W#nKzA!PGAZ5W0?0hFkuw`m74kX2%X(vTA1v6AnfRFIKh|mzgs1^$vIJxvj?y=}Wx7;?h6XrTky^oYH1G0*uI7lVU+&#LJ~T4^sj2fMT#DC2mauNv_sZd6TXCSRXUw(K}qXqBBH8fit2#PHADbIJ=1prTB>;hI#Rn=}FWSTyZbuG#6zW2JyCE`M1toi2*Y7^jiD<dD=qY+NTDi-oDI=i5Xl9J~ay23VXNBRG-pyr~Qcgq{x`qcpmQ9Mg+Y#(j6aJ%tm6zZA;k}^M1nooiF4KE8VluD4{ygjBR<H-MM3xp+jJWm@<h{${^xf0xm&CXk+5<vv6Q6Y`zpWaElH7X5eb(ud4Y6mWHH_ZY=+59Ze_TV2ltBN^`U+_C+IQ^xAqUPz8?%1P=JVp4E5ZHcyQb7osTw&4x`^)ai@vH^c@3fCFCoc6W0x5V`g^%OsXg!ya_U+@ZpGGJh1<;^?_iIeaAm@9L4Dju6{ll-?f%ExDX~pbP7c2NssJ(eghmi6rX5@CeD}U@1GD;oGV;R*bND0Hg^xjnxrV64}>JLf~d%?WHI7D*nZ5?@o4h)kg;k^+cH*iMf=YAO-uvJejAPZ@i83v?eECnRD~b^cr)Gp+hHCY_Lqv+Mz;6$kU}6XeEO%t180&c<Hy$+~IQ35><>%2h+RIo|g0-(4xJfg-_%?T%O=)7l|`IMu&ax);@6jWE8nE&uVT5Ebe<J8eyeA7n3((7+JDbSNk=$C139u`}n0+XLdg~a8kVOGX-G<-S(j{{Mj8JC%!{oY)1iBMa5R5<U{4cGYQ<~fUoOq=Qq};Df=8tS2H5IxETc)7nWo287<E>d4v==dDqUB%e}%|eR!%R8wMq6_R|NfDd`#xWV30-0thug6AIPp74*yb=~&?v9+t?vVkl9h=<b8Qcgg;<afZV?J01*}&Pe=S*C%M#Pq1(iPtc$C)fR@!u%O^X({^*26W)mHqykk?tZi(0u5G4mV&l^ILFCt9jj8_W6m%pFeYt{6t|atMUVF+-YO}7>@3dC|gtYpz!Mb`$y<9p#3jm$|Q)6ds<Z~#He*+oTL#4o<QtW7JHPi$`$smCh-Ez@R$fpJOvX0O8&<mh9vn-fs5V*d<zBow`iAU@Qcd=@dpJI6|DqRJ08?h)ApKR|>i0FEu8?fdLJnxb_@032tQy9O={DITRF-96#XDYCymf`W_qk|9ug9B1CW#-^hrua+9kS*{)Pzn(uOavNa##sYQpJ&RsvB^b_BVRGiCo$^)0>DWmc&&Zu?+;<FhD+cnj_=}lp-}txEHll^l^BH~TO+9U%g8j*OhjxMa=?rB>v!_sST8<XlJADhS;cC>oxr~fw{PGD^!vXVa{OE@0QI<<ya~<#8LO}%THNx6iUPgHZR4r&SAv-d3mkD_D_lT8JALWL=jd+Df0N{#A*hUmA}{92t~puzTux1vd5-xf{oELinjqE!9!k>s6qn{i5d9<8lDm2(IU|wwRGYZS$PpsOc|T+@#ruka^0HEf$kHYi{f(nVb#CplZ1+`ScDRwPNh@YhV&xmwl01+S*4^6R5nV{voTil+h(0%ACmY#A7yp0tP?&a>F%JfiC47T9-!3IU5mr1M0Lu7qsrl5z3Q)bKQ2n*_b^@(xY$08lP3vDpx6L=z+a`|I#bbs9;H_;xZ+`5az6`n%2|(EIuy4>?SN^3XO<yxF<P*r5*2|7ub?cKlVwDI{s|@>KNH3$XoeH^eWzNC!#4Y{E_m5qivK<A;;#;ShjBAv9v%!~WLh-GuRhgj2*J*OpudmnvodyJ@^s7q2EmPaz0gLpo7pca!q^MN9zCQTX=l`37xP;ddD<@5CaI(DURP3Wa=fjG?0$+p{)r^ZsG(P}|1XnuRiViquPR|J=e@}o(@{;CZbtsV`?bSGpiB4C^g~5zn$zoM%I@zR>b=vzb822&?C-}cpcj~ucv$<YmWhFj<Z9P=#ev8WhJ&ynf_ktr7wYqs)Qy@oUM81AF=JS?EWvk0NlCT1uN;M4g-!f_eSeyDtT-Y?XwUK0?HZ5?~BUm}%e?xOO^M!y)EK(Kr%zuzGEG)zLFDB^#{(Jb<Bi}Gb{3n~?Od*pgTl+g!oR)V`r}o*3P7Ic4!Q297`bnI{SBiLi;JZ_e2Na-S3PaZzOB;^l;?A(A82j+JM+?_YsCzb!@?IlI<JMO#DE>Ku`KzvMi0UvYUg7Jn0g6fSx2_2E*21h9tk9l&s<_0qLRc%}#Qz<p*iQgMV!_ljNa5B_0>#OFiRZ4o2M6YS)VQ7ozEX=9NLa$-25%fm-YunUKxhl=!eWqxJ&&<d1D!Aj;qEa5bGAiL+@e{CHmAQT-=aBnkr3u7WR<LtJjr}$W2)|8sxb@E(nDOY)s(_DnZ)vrBMvV2sUQ3uH2;myc*{iG?DXq9MG9)nKT=Sq0YQz>g;YjOuBn}|l%9<mjRE@j(q`Ypvi9ZXR$-o4XX>lccGl81-lUumXwy4)Nk@#lx1x?c{wBKlkHhN5ea%>=<m|^3*x?`zLz_fwH^dNf9$HI>lZxnY02qBqBc8)4t~&jzj<D_c@o>bhpLYfmx%QAPZf}dLo}jTauH!vLYldy6%3{d#RnIEH<~Y@EIsrbMn_qO3DUH6g@+5X~lS6qKEm}VjFB<zj7M_P0{fNRO?*|=nm9eIKRlSU3ex$&`5eAJz`Uz{`6I(Ki$Y}<Ombjn@sU`Ja8v!lmR;}!XlgVOr9ViBl5#l-grtwPhDYu>lz6K4^``cVj{&_{dtrik2&?PP>5r6F?f>XpE;>bioRy78jnAj1pj_C7Z@y=Cy8?8}g{6i1;P=X<l*Y{u)s1i`UMSAMbnw0t}Ux%#1uL&-xVL?UqVx$;K4)Wd`%IZ0mf%oepWz3`(Z~)(0bP@{<2t>nYn8k9`S^02lClvftnFS%ds^0pFf6%<uF>u1l5&~tF{a(c&PG~y7I1F-b-^aXLjzrr4$NLe4=@ZXIkZ9&&+@n`qje>cA|Lc=hDqj?6ucAk8E-NusoyQHmEvM+_f2{}j1KWq>u5}tCM~Y84PWVVx>arG)x%uPcbc_9gO;9DWZdOA*n`#fb)||?1Sj>ceTK+~LQ6)YKThH$Y-$~1RB*v%CRiQ5v$@B_2KY8$%m`nQd!Oudj##NoXn5ivt3r~mupRiV_CBRe#ZpG@vEhBf)AXSOR|5WbyZ`ord8YZ|BQj&v*%HeN<RKH=`gr*Rwo<s+dTMb55(vO3@^UNy{-i!xk8@&S`BoR64L+80AP=@NhyJl3XDq_MLG1s&Yy)_J?&>!ZxNLn-s%~C_-cZveJO5#~2B-LLY1|%J;ew4KVg#uvpzH&_g^|3H4>57!!41orl7s8pUnb(`2AI5@_i@-Jk6#;A&Ys`Z|w{xN?6h(|Ni3okCD3KOvQkWmX?g*zlxClpd$s7mLQA>=Q2+W+u?tQA@#CKs_Pc>4>6sy>XT*bsWTsIYw*D`(5hp4N}d$~j*r4FBe7h7DsT=tmFc)pWhz5(fV2Wnc_w`pDFz9qlv5`ssGIZrZef5r8-wBhDGxNK@Y6|0T0pWZtIm1BVZv*7y7*$wODDGS*Rh)-}W+m~wa05>1G8&}@_l@3pl(|GU~=?X>XvFlfVc~RjNv7e)=y;`n|7v}@<pTNl-JvnxU$ckvUiPTJsM+eXbiH-3+DMmfP`}_a3p(REB)g4$u-Dz@HXe^(LD8^+c`8<Nki0GSfUDPHzg&#9n=y*)=ELl=5T!IG}<jRk`%6#S!CE*3t)CPLxlGWrh#UMoUWgTL@fHUFlW91+q>2(1!wl@!N-NJ<KL}I#%N^**Q5|p?y0BoTaFl7)_-YlitGB~BpK_Ahd8GVV`*n@j8iWBqpoQ#<0@b@ve7-V$~Sc7b4^$D(!#jp=m&w~kv3~Bd(@9&bSWYYjhzB6~A3P`h^lq&kLB&SxooOt5=nnkD%C_%V?wo)WH^F4W@fR+0TIs!c_g6IwZ7zvD3IY1n;B8abCZ9<<fo;->s`YBr7%U#-TlRzk*w7mi673jk(yi%cEpS|&MqArA*YWdZ01<mKR+SE5bhc*aL)R_ab#~MOlx#K?pUzBvKr!d}<r}7$a6Wx3~Wo@}MksUlh%z1v<gyzuaks~;FD!qVYerVQ1J)o!KTz){wxR0mz2`X`#4t(Qcc_=JLE_h2=j+)((1rP2;8dOrwhVM}oUMxWc73wAG_CswW@uH;1pzI@zC-Gtlr2^Zy;w{z5<B^I9Z5fn9ZY2<=V4ufSQP0*DS<S)RTjaKm1C$h#<8DoL!rm;`97y5EET%l0%v=Bunr)EssVpX$I{Apuy4z@nMuh#{m{g;f<QE8MkYVD>r@t&AQXA1dETV8lE7zL!(>KK3I*ZViVWg;FI4x^L)^!FBF&!l?)WEHFM-k2sNUV_87<h!eQ3M`jDv?}+!9qQ5F!SSiG){Pf1V+9NSe@c?0T0nF6AeKY4g4tnI;xFhchP@ANg6_0=TomUo6A*RNa^GympReF!xcPzGo3^f7^X?WG_g-y9TT64Z!^}g(oOk<YC8RU<jg{k^ClH!S&JAv-S{YMqonIn%+S0~EBW2srRUWhOf+4<GIVDr6Pr$N4Y4jHjY+0f@>dwrnuyFeh%Cq&0yZCxFUsF?z(IJpxr9qpq(YY(DHV?{CB+x_QMK^Q2yZlV6Od7$iQeL8xd4(r71tZN*S?7+r%RutWex7FbEGV_W6goGc~N=%lptks7jp6Zu*jFMJ>BaWXzE8eA|BS<_%V+_4@bg8q_SxR3J9a_Kv~nsf3sFb^yE#S^SsU+P^_zsCAjt)dbgP`0|tvjC{1m%&-$mN>J0ek(M@m@_HaV=u3Z3544(Xql!Ev!>qfLST%L!fFTe13jLj=px|Vu)IWlr;|7}}uY(a!nIDY&svT9w*&;=DG+1wl8&nx4{g5$3W)ysXDZyDpuN(4A@I7dYR!wm~wj_h#G!*XLe9>n){;WVd*K4Cy?MX(303=Mln_lv6cp5GI}tqS;UB`%20^~K$U2En;9L&NQ6R}7s)x(BGUExWy}*U9Eji5djpXCHJwqv-~b3KqMJY!6^2D4OA0#y~~{4|HJx;MyEr`zO`atcVJ`BQkB8y|LqGOu+;Pa}P<bOi&h(0^1?-Dzrj&Li+?%RYT9tPbJTBcgWxwz`yDmV8Fo}H5`tfX)~!p`_+M9VSF2^T$)}iDTP=AN%r;w*i1Ykq^Y)T>(LZt7->YHi2DUb8a<UUDN&*fgl=`n05hE0AUbkLIdB#rIUJqi{4>V5#*G$E2nTZu#P`l$BidjZp*_YW2L$UCqdFH7i!H^UxgNh-Q&J#i3FZ|V_kIrfEvZChR4oz&6F)3Cm^SD%Xj%>WyMK5pdo4-d<&R|cFB09#KhVK>6*nfPxg%Fl{uDJ>VZqJxhnPcfA|JQ+nOFy*V|vK~JN)3WC~<@rhV^6khnHOc4G!TDJoAc4!|zr0_`pJ3htM+}ASFF;4~Mpk%E~fX;y%B=$G~bd;*jnkf8+!LA?3}AU*!|ix|FJPohvCfVpn2yQ#{fva_#r(rk;PtX$l=viA-8(viK+*wy+k$bT9DR!ZCXt2#0|f(e|sbz;ns*+Jm`2#1B$gOf4Z32wm~DP@UdD%>+eWHH-=^)(4|h$ZdNqKgCs@6Vyx0@6(554eGlXe6k>tNEl1{E+JFi(w9EElHl}cn+~2VBcuu2FKFhm{VL7!li|7ZhR!1%=7Q?N<PtZQ_PQ<QRIE#t%?WirCDMTLMEtx?LL>E;NbZ95z;u<Pi$nmB#zL4yi5Sm$+kCm?W)V_sYL$v7^z>}4Gor+ioPN&hD_Y*Q+%UbXB%v>)tl;B{7$y#)wC4QE3Up;nesD9U&QpfkGs3wj*|mUa@8XVm&^C{3hhb?+acflZZbQ$#7mPx%%32>P!Nq?RAw3$+JXoLtwel-E(6FQPQ^jTiL6c~5$CF78Vpe(6l%>n*qH?a+<`8<;UXJ!Hnl)nkv%H5Uk;F&qTQ|bw_ay~e^v-WDuPO8BSqnq?4fN%-jh#_b=z^E%|7f!SuZ>_EO<9OO6WRDk6EXw7RZ<Ha1WX535K)bNU`#F4*`Q#Qn(b-=B)InwRfOo$qHrtJSd6(L;`EcwoWnP@E#k#v35rZ1)rrzK<~az9(0~bwNP{E*`q(iOhD8#G05McNgtY-{cH3>q0T7(K>D)Ai8q0|_sf)$$`w=huj92x^Gc*OBHYb38C!);EbEX4C<6LjVFGnrLQ>St;_g^l$CQCqeEvvRg+DnQaO`;W+t^%^^Q#SzywKLG`3ndshqtZz4n|*XW!9`sEw>9Ea$LHR-)~EB`V7OJDg-eZ4u|KiD4qr$H=WWaBtFhDh0n1!G2<epr3&fLz6`UzO%01Y?zRh<FDMW+`tdR+-Zpn<K&@hOZo<FY$kRYvw(COBC&w;?jvpHL-@kd8h+S(E3m^koP5e@$10wDHr#}8Boj{fcJ7=L$+=<wo+RLfu}abac!4l6hYdmC(6f#$OTUn-O>SwfqONnr2Nb^J?6{vjkm4ZMNc5GI<6Uraber2K&u^*D(hk$}Shw_vsHg6)IPSc*4{;~wxA?T!>OLR^+UY{$f73+GFu3mrYZEpW;S*CSfp@5YDn6)$*un@9<v`8nXDEUy3eS!!ciJk@o()?_)TN7EMtG#-L#Us(mo(%kF>ZZGFcuk1mru}^`h4Jxasa!!$IKK+3m2nfjfF*4{X83<0W7VGQ$_)DfXSk$qJPC=&=0l2n3iPPDcG@)ey`aq7X35vLzNr9spOmuB`XaPYx&B{JVF6yGXm=L6+dR2pJprazV!qZFxg0tKEGdGJ}2!3j4*hPfni~DEA1M=Y!7vSPs9=eh?<@Y`0t&rl)w8eN2eN&n+`NmnPW5<5igb%M{2Lna0mRr{t%?u_CsB#Qg&`!H*0Y~vNe;N45)h;UQn}n}U{;TmPjl3aXXb8_8_g&8qW?_vghizEHl3Z}9Z1FUGq^6eUiWnV%W5CI5nq3$jnv-Mxr5ro^2uuyN?VOTh&CT)Q26Wqk8Nt=rRF>M%Q+ccWMA&UKJyV8q%^~K=U&t8eschMJivA_L9*Z)e%vkArggeOFqcYYYVh!AC4I`j|CJuf=r3|8&1#|Ipah@$<dl6Czo%Q2}vGQhuOr=YN&9V+5fgj<v;YgBAw$r-C#FaUL&3|RhSK${)ClY`wRS4&TD<u(BQE4P-1mRbL(Iu6o*?|()2f51dK$G7N6N${IsxIvb{Vao5(lh=n8SO+O%3m|iCEdFejO2^&hhn`G-DtWK12L^xmI*Pf!LEO68AD+8K=fdV@mOg5R!I6k3Y4F{o&g|Nf#$}g;<7SHq`yW7Sf!d4)Wy>np=g(?_WMfBL8}5#tb_VnXW*fz87D)QK{LoD2syHK`FepK{nc_|c7>dEz4fSx9~&eeXA;XQivbHklO`uG)C4-e*RgF5r2Y19p9$At**O6jn7N-a$BdgGCbwKv*ekxRVPqx`3C8^t)dsFW-1SPn0rpu%mc+roJh6<J$&U~KvqjQ>XTj6#;JKEPHa(_wc-pH1t%|(G!BD0UI01TeA=WgbZWF~4GgW!yYV>SHfwnkjXQ6CoYF_DT7;pQEJk_YNh#-+@66MCa<aKcLQ;thN$uty;^`cFNRgKQYgu8vvpJ;2EQP2oH&#mvE`%R`3xb$5F!N{4f!yrAtVD2MKJD`&r(q}8{k&OHL2Jqvr1`6*^0w}(TJ8Vn#B_#&xaH%ZUd#nwOnfhrl)OqAnFS!tOjHZM{15|f%R!it4wNv!-85svLEzEV!?)!uqNkn_U;>ur6Ay3XfqaSu<eD<3SX<_35K8yXS)@Ndn1&kW7w@jl{)UlKmd%&Z+knFg-^$;e*qOQ5Bv;=d30xyuROE5``A$jESuP3S5wJ%5qWn4Kqk~-oD{V<?}4U<1>ot4MHqwv>2v%FPjB8TxU0txQah5jnETmy^j`H&Ev&}bcQfCtN1zFk>l{RuG8=K{d)8hAkUJ&U;pU5S1|<E3Fx+;W;#MVw9MxlKSFce3Q9mu~2c`{PfYGZG5h?Ji~#*^mmBl49KfWbSr3%*tGPuz1rN<H@0?1?Zt-IoElViOl*;%zFq%UocHGj_1^tgkJgQ!&8tC1qx3vuXZzrLxqfrctHp7*-8)(`>7_OW7{7r`K|3N+~U4!e}n`PGg2HR!OC&$dgt>Al>A2@sGaN)!a+%Y<SH3`?yBsFF~rd>L&+=D>aLd!V<Y{)p%J__;hdNU8?@_QI;`6a!hPZ~emGcdSaF7q9Ow^YQ~*b)kdg=$VV=T%JEBDLMBs8rernk1NaV4SwNea*=laOK!)8O=AS2QA>Bv^yE~(nFQ-Yzke31g|SLC4iw41?~)i{EVV*EPMafye)7|xzt2YnGXKqSDYxJu(wS<H!}`Gm||AXq5*8yXjSX>c=3rrwH;Dmp{10SmZZoq)+<MCWk!HnE<b;*;j07RrK8xaaM%Z@q#0O?gmE0(VVp+ELmbi%7pmI2YV%=OPoAI`~d#L)y%-8PKRzEtvageq2Y#YXZ$-PVGz7n0@hzP}v6Ouz7?t0u;1fiBzmt`lbv?$$UejvS1zHe?KBMx6?E&$jxSv0T1e8AcG^%?+x)3DjCEshxB8**Q!@v0o+H(0%TcJYVhfT=V0sp^HGU~hE;Z@_VBYjgHVjLpKw}BgDQQ+`X`?HBbWx6shnQPx}KB4;DM*StYQ;5NnV9HQyxwiJSXiF8rFmML4yZZD#aBYR0EvLhIfFf>ctLscuCf3>A@&AsGhd%5JW#&uAQX!F97TMkI18LxEMnUL>lQCj^l&^f%yPBaT%Xq))4UM2Tz@Cfl#%^xZt;6RkT1v!E{e#LU5W34OwlDY?G=3E!kf2_O|V35Yif%_nSv`wt+w0rR-<T9;)j*ouR1JBc~x}J1`jV#vM=Y<7(IEGsPh<Qb>|7)|b%$f^Q<%@YX!AIk)lGWwN+)hXn64S<0f2dXmLwA=hPf_D3a>lk*fx)I^U)xSR2)t^OY&u*OCnF_{5R88k~aouH*}A3tk!NpqY*gwubz$!dPA`IhOf6|l|V0=oQO1a^KDLEV<yg8=K1Yy}jYtM9_XGz%)hyOt2B|AAfx`jEv|Mg8-v9nMNjpY@Mq70%IdX-2n{c|TSljq||*Z8B92pli~F>x}nQNS@)na7=z68izGI&p2a1TQ=Uuud3KoXR^EY;CCXnc^<@)Gvz(pFzz19OpfRhj*yxv_cX#Jz-X#rmenL&fM-%&k)jS|c9)GpLgECenPt!1x3c1U|Mj}0#8exMtb(12L$HYQYdb@JEyS;f3~FwDj2b1tak$HR<R~bB^vzd5AI7=Ct(V-kiVqnxFp0ws(q6)|2Lknk5GP0iRbp4+zxO-+GIFfCJTXX;V5_f8kGB~~gD@4BSM|bL$*&^1;75emXR?u`1L!NWKX{Hzbw+S|_=@q>%q~NRz)YnIg4uO<ttsZxNeb2<7k(QwaA1s~txbIc5qZ~g^*Fej`zWC8?u>`(oeTuehl%T-n-x3D;r1?8PjKlR618yKs%q797W`=A@IJOU)kg>)rdX(lMb;_W#yI^QRu>S3T5r)>M$dltp8Jf5ZUnbyy(IF`>b1)8ZcS1O3PGNDv$T8&g&(Apw=0=}#puDy<6jH##yK({L>kt&V+u5^DX2T<!}oR=*zyT}j^fz4{^T@o#7CLDi+>3?y<^{~co@A0%@#$3{}HXw_QJp<ek$Mo`|N^oIp7|6rNZD6OZ{;bo%pgd<k-?&;Q<5PGY?MbI$%;L6<SEf8D(Umf>G<V(=_%ppEH2#$t(yztTNY^C+>zrUJ;c=kBBIF5U$D$8Nz|aH1>`*9V~U-;+kGnIaBKp#ZnVX_a&_o_vG%eBrfs|igUz@)kermq-L@M@&{S829(Zw?EuZ(Gw(uX+lBGJejd>rgtmbkYak?HbglbrcuzO3eNYFH3#b%Up4rs0tHzgelQi87P)9I1+hP_r$wUHKr%?h8l=tv~{*^!%fQ2!$QEBWo3UzX)1Vos^zP)0b#MP57{aaS!(o#pvY!L`!PW#<Lj~t*JMztW!-o2I!Pawt~RoXOxQ&E0KtenU>ImJ<O$WPWcMqUHu%wai5ca(%r73sJMJVMg91(ScevCl|iUNN0JDg>maPuR8b7?8WROso{)j$3{Ur7p&L;n*`j(P)yDyUPwEFnjh5mElCAupE02);)n1ES`8JbFp(dd7Re{o1GK*mN3=&O|_iU3D;pWc$FNT1P?l?0JAIsYFIKC96YW!!vQPI#YrWsmwfIfcH!xvS1`r0Jm^*b30{v%!2Qgr<&hBoWA3EwuO8j|xlU(6EM^7+8zWo%>yJ-`eG#y1X8$lw3eJWOx1Cr%N*D~Ojjjkr2tKk~N)&UG2~=wC$qI>>dysJ_xxZ<*$E(92+Z>737*8OG@ovP0vMb7-fJ}k=rT+#S-h@VLeJE?v(zUf593~Lo@iG3+J1wRkUm7XeURgaIYW67SLfKrO#Tg<l1PdUFv|zs%ohUt^ba0Hb+yNY-fmvuEd-<o<4)%F2fh#SCei43iu<shGdd<2izg-!(Wg+`JH%=UJO$QL^bkGBJrI-H)2+m(6JsBTv^btfdL;G;qaYPxJ;V+YG(AdGh<7!q=&R0Y61K=QdTxX}b6SZw$4E{@%{2qmLYDJ@s^m|WoXbT!yf$6&jje%Bul(lBgk%a2BpHm*}B3U5cKk7Qk#%?XfH=rhZ&9aQ-G79kjLyK6!NkH67Jun7ly3{1#PMKPpv@;vV`(t7eP$lO7SlTz*n?xj07PDC?gB1ke1l*i{d;wR=adlf6|2k^4a5*TOn7@(^&&#b9(K3IP^P1Bo$R-6QA{^H?*`4Uze!uOSpp@5vW;4vE=IH6$U)J;I5}#E8GiUIAyaI;Zc6$0alG4WOs=E@%`#A*)Kw?KxhHq3%>T+gD^Z_bT2Ez1t5i1FkehO?S*zj6`Y~J@RH^?&n(trH3`hJZFG+7-E0+-I`=AFFDEmUXa5V91USC~=!jeAudYMXy+&3DQ_2O+&iq&yMTR_xi%D4f)Fez5%6ieww?uT0}phk2tM+hO*<rx+j^f9|?6c0LspHR~LZhRPU@Q!T!7DR`L;pS%W<FZ~_{VOXo9aDP5jq?~coW2|t3vddadDJ;nWq}i6{*R~>)7L#tX>;}V{HR>Yq-kv$>-HhAzFxjq=TDIvXj@!52%d2cewy`X)+N!7Keyw;Uf{~~hXXSEX2l8HmuH)Ld=zgjIw+!nf(TIpes3NcJQz^Iy>p7=H;GFu;j5~xPVJLiOr}hu#l<tU5wWa!a2u&+tu%2F&efY+Fn(q3>wl2KJm^N|$U-kG^b3P^(uxukk>IA}84aJKuq*+;T8VO37=A<jNjWPxHu7p#-dpYs<V{L75wi*w)L$V|aHo`LoWSb)=%zYf);jiYL<SaGCHd_=|+(E;Vn+@*@LBazbeZPW_iFKIDLkWLoHTZ{BQYA4Ghf>MOfaP5X49|lR`zHXfH-SKNNmA2E(;2!{b8S^8(mFx=UM-?CX)8O6AdpyfRL@X!c@zUo_(Ydg4Y!t8VXS%S*h4-E(^M<@i{Y_dzSX5;P$E84DuUmL1WQ;kIkuu__9y?ZjT%hD-MAB#<)2i>74`svu3zn#k|YM$%hp@W@MTyWYt(;`Y1mE9k&rCy59#MPGg3#Fv&QFZ#F=>JAso8_Wo8KYBe%J@DN>*KW5dFQ&WGAn%k8Fo8w5|!6<%*9PCtJbm;sU!Xco=FkRAgtDm!bM)~-}r%c<!T2eGqELF|79(Gii(`yl1(i7tcr48nEvW>Sw=AHJ^fDN99tS%3=Jz;^ju=nJG*Q0Pr@k=|z-O7QNf-4sXmoE*b|ZTY+vJk%I&lM?@nMPBX;`3PXPTfR%1VYl`yAf;}6)*}m+u<l*_B3{*a;VA1HQ1w#R!9^h=B*aQfhIMqxcWk(ZE(N_RlG(uzXc=Mniow*~m_6{42p-@vFE=>H6avgwi(n>4gGtMZo{8EIglNi}+@Wh7hcIuo6Vc3Xbb7Q7fOT;(6e`UZ=l?8chzU<3?RCK3)b<{`u%CfPp2?v{N^sBL7I^OhCJi64lU8`Yn(D4-=}L5L3hPu;<IrW5O*N_KO|c^;VByXQRJ(wBe**s%JuzF_>_bk&E0TBaTeuqTBHRM*|D4Q#+i+xs<J=-Wc|M`xH{0o@54=AbBRoEuge9G&BsvQ7w%6WgeSyrgOn^}~?pdM#$sxly5MKO_-`-Z#F@d%;A6C`|glG8sz}ac&G^E4l4}!uWE)o3?MLmPxFx6ke2C+epRD3<6$z6tRECNzMgyK)wBD|0wgNGZdd#u5U)SB>Vp6ZbJ4Xp4_aVNKt%664LFE#OI4UBrBc3}MftuS2Ao2%q$tGs13g!MaB*rqhKMi$Knk8?%xMp+_rbZe~^F<GC+Rpy*;`-B?Fu7=8|J{JOeMwR{oo2J{In+>676_CaVXHx3J3&s8tj|PN1o^oiW^E4nj0{Sdrv%-J+Kpni2E|72v6NL4pTrfL+X)*!s|Hox}$<Ff7GuKWzKe+<OY2Zi%2MF3t(GN4SVAJ+#Gu$q>9PLQD<7U@`(ZW|wPPDjkH;4(8(HwjOKy!6n^so-E{p09#Ga{huMN?#;8*5YJ!_Df69rIcGZ1j+?q(;Eva}As&R>HH70I-^f$f>(gFA|%Zsg`!$A>+%VNJUX2*$K|2Gh71#1_p;xma`#y=q*w~(@4F7b{Ifxi`5ODL@5+o)A%C~3dZ7AU|V0g8l6KDnTv9_ph-h%NDM8S6u;UZdNwAEajU1=J$DoR81DDeW6i-F*{z!j4kEq}TG{OH<3w%5m7G0bh}>>Abra=R(#9KnUwN0~9`rmS_4AUh$q7-ltbm|HBnnSEfDnm%VpQPwUmenV*)_lPwj&rJh7+Il3My6AEI(v1whV!KkIXzx<rrqOK9?b%J&Y3N03ZD4$-3fI5W7co_>pRFarmXogQ{<OFhOm%r1YY#kPHg~;TYQ)(}t3;!q)230}y`600|x(;BaIE$nEOk$Ve;s3>NLekFA>1e{{A@Q?1u&fLjJKM-xU0!BQX{Nl5MZvqbX{Z2T6BzB`s8muvOAkjsAg{`LnM35J}LFpPl0=$|wBiwLTM#E1^+lp%#qsHB$nMcZA_-hICA@B)xct&)AkT)~4@ueGS!SewCG-OQg@3)inO^4>K78zU?$lzquvqOMi}2QhKWr~=@}?jI*P_gdc+kuE8kW!lBA<Zn4K2rV<*`KA%UFjBEemuW1*vsy}ti6q}y-KSQt)kV@4gVP&HBhy@A2$AVOF%AunXQmiY3lHugX1*&ggXy_SUurO9BwhgkWT?*=A-@T9V6II{XK2c_#KJs5q%4A^UHT_tUK{o~hY4aSqV*f_he7lB5Ti-mPP-P)8W>Japfihpvli^-N!7&!OGpYeELFBXqnuvx9yN{DA(;d-#(n)*MfH$n6_1TbzN&e1V#rD2_Gl(h4gZaP_p&*2v5ARL_x>CZkzBx>mk+=I%jJ|VRjy72$U}Q~i5SFF05CYCRj-M8)_D81_(ocu3ze`W55CJiU+aM&uu{d=P|R(Y>;<oTlM3pDs(|ls=+LhL%blG+9gHs@exX%i`Z9<Bqi3bCoXM+tcP!By5H;B?Wvd25xI0E}hY`xiBd8;T7?u;#Mid7Abq;7SIF8PKM-9cpMwSJ!;osP4VwYkbZ)1>726je)ol3IhXRUy37q1N~HhJ^DM-d*NnL1TgKSp+AwYLWpcKdCr2KyvV!&Rrgn%ty~R<<<0L;c7PHt?{oknCnQLg$$wGK447HvCWN*k1az65}Ie?p5g90MXv{z|7h9JshSKLjM^{H&`)EB_d)tCz%&E<?}riqTsjrqIt0t94+~jQ|>;=7LgW`jm`2-%bQHXH(1n<92ZW)lPNyKjlOD&5nZBI6S*v-xJe{Z6`mC0FutkJvN^3k&J1KiVo>4Pm8a7!VUtjg04dLL+=udOQ8362_2TXaG4Q|+$<6SPtQ*9?3YZQG1Mj_n;`5=BKiVkV?3OWKpq1wuJ@R9Jcgk<y{c=r*_o>Hc+OvNJpO57O-#7Ab`3hni+s~rIr}4??mG51*3;R$`f{)y#63_zr@E@o^e@b333AF0YJ((?OBtUAjGmfOAipnM-wb8As;s_em2vKZgR&^MAJKv3`1qymf1H8u*wZ?o5I$C#CzceSN+A?2#DjI2i>BGi*P1=9@CXrdcYr^(OIeh-|Gqmj88sG@)Nduo9rx@r{J~#x&cv27o=zpr!T=`?Cz9a(yaIlSEFKf+(L2(J0q@~=?dEZ>K`9q}uj9}b{5GbJH6_qz42jrc?c^JVvXAb6~qX*Idav)xIt?+A9n}vtt50CU9-6OoEk-Tgk!52W86FOf|O1yuqn;go*V%k|AJA}=Xege`L1(CgNQW<>sC#8V97fgah^ZhJ{X3%lw@@B3MgSD7F!`2+uoJ<6J!HvNbAw?%f9T86>C-Z^NnX#^z=6Y(dt+XK_WC}IhCzQu)m8m|s2{2mw+Pb9^On&gL9>wPCz!==Uz*XQ<XdlQX^u8kFT|p2bo!86R5o_jC&494on>)=Ta~BytFdZ%9fO*Bgm~}G+*gD{9)p~@qGm1o>X`hCxi*wL6%HI`=9dQkqUOf8I%|S`kN8)y#GdDtG)s-CJ#*rxmY8fZ&nl%U6kL2HRE%Rr6Hd|)kBqAx;hu%@S`(sALhbJ@R;Q>y!)px*DV6xo_P@Saq;DN}?BcF=tmKAA01ri;bOzia~fE{t}P$7W8_GjcE|G{R}E6iL<U;{RD{?t@AG^a$<IclDZ1}XDF3Pp1NJIO;(T{NdZu+eBq=K&t80d50WoMj%|S{8c71QMt<C=@k&D=vye$x)c$`5=)b^?j3YLpn!iVG3N{7ySjwSzaN@!nk^LpRD;bE`cv>IB)jItpvK*^5L@_eOb`d#)jH;n?dTG&f9f00bB$H#nb(c9^YKWOK}0mGY&+OEiA#eDJmqySya>}g5S}4DPvRVGA{F!z5=7uKJI|)PUW@rCt}7WKk4%9Z1?Xml4#~0%J2v*%+b^~<e3&A_=%c*ARTr>&gMx>t6|QWw5`dMYq~m|KSsAIF*(J|DT~pX7{I*TU!G>$4YUcynG-iR%UZM&Yt4l!Q0Q*EM2v-N0#I{6vxCgf048+NxksQ*97p|e>nj;v*X+scC&7!ov|tH!yeOM+rjS*)&535xX|w#GlTuRTyUNs*LJuv#$$iBeE$oguSz+ex`TntT8?Di~pqKE9K%p1=C92Dnkt?IV-=-EdtY{V1z;cpuvQ102z<m<hsTV4<tOfVYwlc8AiH$>_Jh4cy5Gbab8THe>f_n365}%ZT005PzQZ>JKYGtp;&xx@yKA-;+fHQ15Np0MShjulaUr4goF!q`d(OngV{#1g9S-^U>JluWnS2%@bGPOC)!XL7(Yejm<Xol9=ApzNP2k6CIJ?DVm6}Y@LMAH5(oH_FybCk^8k%bkT2I3DPaO<XS1)1Av57>s>476I&(@G6kyoa_iSh*JR7qu7VYOXL=LU)Q$hj64!M&l{L5d+!q8Rd(D29AeGbI9{K1Wr@xf8L=*sSxyAdvKh9*}?b&2O=b42E;F6!A=we=M{;^i^C~fdPQ+eM6jBhPSPS8RkgeT8eyZZ=)dboJI->1gJhNIls+qx^i|4a%qMwAF_o-HVN;4B>yjA(*dW%qoi3o~VcWR)jJf$4S0|?8#k@AY@qk6E{ELfPE+=ImGou0GQ}m$+;Rq`MexdyHRnL=~erA7@dHK#iZC;_)i9igsnSS9?Dpp#jL1#ybym}#k7#x(@$j$pWH)Pvo_&|^LNs|6vuksTR4(htJ-Ec%4T*@sfb{Z_@zKSS;#B&1C{Up{-O&2$f=0SZ@D-!3mjHv{j9@4=+fIO!foQ~%J)om%(#Iyv*4tGWixI`xZp4m7}U3XAPBw!e*ayE%&(1fq5^l(E=OJntB9<0hu%pW|?!Uwb^&$uQ|^3SG{;o<IHPlCg8k-dk{49{3{J5L9|jA@WhC03HZopn2e-nO2Ii(?284r|rGZ2*hYADSF~vqo<A-#yn>1;2(s$zQa;VFU|GSe(P1tr@Ho4gii4;;rfQLjvGqN{0^+lhMkoP2soyiGFLn_xaSBaQd3S0Y6SrkAWQxpweGY%jE&=q(S(w5%bYlb@d{p;L5@B(4yMOQo_fa&zR%}TBM=XD|bsr(TJ^=7yc~^$%bb+n>PeEt{{v$VWskFA5M--0Z=k8ErBJSZAa5eVSw%pcu3gsXW3VA|Jk#Ckw({4!<V#d=BI{u&w{doU9x0pM(tZzR4<)WGd!K}{yEA-@~KgO{<<yI!;d{ghLO+iUX7B1uJ-jM^%dNGmPTYPdN$CZo$0reKSg1)(i>r;6AqR3*41R*YL7kqpa<FSq@ob%1*J2*Dmn1d1cas_@9fbzihmM>Vk#B}YrNa}?n1`Ssx0<pl@`K4<-?59-*I|DCW?T}lnnxejyE$VId>FGWviZ~qC)Ku#AI1N{{(1v5X%%mo8cLYP4H@EZe;Fz4sCOA$0}O`W-{>P(#By?U3Zs!{#4d$&_V+n*O}z=z0MPadh-Oa=y<?TVJSl37NmH5LpicR_V-0hdfT8m75|Al4SM5PrGWoLot?qJae%uZe|&OwXw|*xCsnow3C5g<yd)9i&Lb$frdfmHV_-QkYxT4~aB@|ufblg4!IxOg-+4VDA`=lPcDKt*lg~O*?1mke)<U@E5|s$({%^;Ns6<#F7bVYBxqDVd{O|I{L1*x-YMyJWOB=J|ZD~0M1J)uS>^739WJaX@KHGc>O=taaO;vKC;n-)2(Fk(`SD2FRN&4@IN0JaDV|dq#PsVe*F%<+oRixs0JgY@ttm{O|z{5bqUDTc|SGC-U)%W-=;QV2v+v2Z91tvmtpy=P2tK+Ge5Dm?vVhSKgaV7#D<<m-{%`%9oOkh%|AUYC|SrhX`Mcy!PY0KT8yBS7C9gke5(P8A>udx;4yg->8QL6p<IZ`w%0nU+tgU#JonJsPh5G>xj^XC>e3xo_|05%uZHfh#IMTo*QHBw++!uQ{->crZztT6G+KG^Wta>@X(E1?OM^)9@C_qzNyqNnbtP^8kk+M+;&bYVktEX6wPQ1)bF1U@U!-uP6|{;$*5R0B-CxZCpasolM<QjIJ0<E;r5KIco(4OFmmI_FddQ-1#(w}Q?{<1(5Duct!qhL>8dSjgmAR_E{C()DXo<{2pIhEjo-3`jMR3qCa(Mx;|!<CQ+=vW9el(1HMLqTc@`4l*F6)3gG>?hlJJT5Np~XDUvhe1yVc|0p6AZ5#5?cFz$(ziOvweG39E*NiM#U=T<Ad5_oG)n-HtZ{ed2J<z=k4pt7qkNVKp%?}H-hQ%`KBeokunv$th6>Nd?`_E0_x<Z-Q{&*6?I)KCD=0+FGa0vo9-%ZQ8jSQ~t7gH&rER~;xBxqugplvd*{-<>tnrFTwT#2(pbgfS(om9he(uGA(b-7(9(bkK)blQV4tkR%j=o-o~zK^g7@@CdchpDsNhH>(^nP9M;<`PazkwXtga|1HR!z<+qFz(uJh*0M=8-e)X_-(BWga$I`FcG4RWRrAx+vG03--w}7TJ{eTQ67W}ud@o8_X*K=Oh>QW_T?M=q&_jsz-CjA>T;wnOC_jQFUE*Cz?ireSBAaK^3q6^R{#%J1(!8rFP$yTL)xoyycXA3ciNE}UwFn~ag|tbCcA_)aDxUnqy22e^)5z+JE%xMaU^M`)v&MYL+Sj`%vupUBda5UqUf9O-YF*w#UovI?ap67I!Q63Y2{cTfqyw3$$f*%A_?lNNz->a8COT?#~d)~=Q)L?ek}XsDh8laxOnozy>;#iKEZA5V!+Bc&9tL6oGW>NJOe0)9-4PypVPio;E<x{Lg4{-iotoqW{t2txr7VbKd!5}Taa9qy&rwdA4Jb61GK}VqDnq+T}MxUS1<?ZabhvpLBQ?Wk$@h}2K1oclkkRc;|D5>xbq4ty_2W&ru<GHGQ`%d2@N(biV(Nw`TE1v3f6&>yj{+dt3(0_3=l{}=1=Gze=%#?_nogZDUSgsy!P%^OGhBxc5OuFf6DIS$N*-b=I(F`7N8<iAY6ifJ(aMk)~iTj7s5}<Qv@P)OW<Mp3$c<LiIMV^n1O!>y^jC$x%5lqeWke6<`eWkI}Ue(=>w(mTBx6q@r!#Ee6&U@QB-KW#}oj!t==fp-#DNcWD*=3Y_-xJP0Ha>1x`d2tPvmSU%^Ls`V1g6_${v({w{_Qr}uAz$s3Ezf_la9_Ak32%ii#bIS_qc)o#{mDEc_-<ib0Q*x;ouZk$3t-MoC5pP_?=S_wmM2auNa_&%BC^hTH5)e$N2dm=L2jO^mynTDtU4ZL3i-*jS&@o5C&qgz^Gz%6xnjRW8Gmo|HBH`sL~*GL!i&V31_6uqTe8}JHRz-C<8WO)#T5v7=>^hwKV-g*EJN=Z5R2tJ<duK63|`jk)?)jpr^j-5KkJ~f<oOTLzs;rkGf+F|}2Tsqw{7oS(MW#$^dR$^ezngyS`8Mf#ip=E=s0+W~o(up-uC+Roa(yr9UiD9;WzRY#G<d_vBG5&($9xYhe`cdY86JmeoFU~u~3>EshtIq+go&H192?Z-r0hjMG7J1YPKAAJm7!7~jvhqBG5wk%ENTD&Qw|3mL9jF{T-P9?X9;lMoK-VV2@u;(dtgX3p1axVLP>h%aIl-=uaj8u4xzP5(q4e^qZkn{Zxx2|MKkw+eG<aeX;k@x%%uT!UnN!}!Fl=B>eD{jfRpZUh<F&T-*3i*fX?B6~GMW@%rUk_=3TI;8X17JG%cQw{QcH@jOI$T5)cX0p!gK8KtX>?cUQk*j<iW>&$xPy0b-b}nYCmqn`GTaZ)@)_2sSUZY41Ht58(%v+3gF+<-@)gTRa_0fU422gtvOxZKUUq4K?uMLbM)3=;Tqj-4@SS<1GTOQN(Ih7W~a^|_BHcpNpBs^S+SQ92Ql!p=&{`&`LY9kt0+QNNN6!53vfY1B6S778&-IkQM3f#2Jn#bZMnZK53T|qpOj{^2xw8gNn^%*2z>GzZ-6-qh`Gzpw-Psp3{h=yxAJe)U&Q#B0DkwUt@A@Aro3z_zjGzvw`{Y1gMQS~ITGlUdLtT>^axKW_f6I_&&zs5=rB>>JT$)3Gaht2#)K5wpp8;zY|wt)I&%lRZn5<do7PUHWrI0e>%osYa;5pEqqg5`*hJ612y2scw<mGILo0H_S_?jfLxM;9rqsk)WO)$#dZNe-(e31!+fKakXLi5zpML`VLCu@``p)}nb+6l_T^|0-<#tjan?YD{sJ>xP0|Gmz6AzAhJhdg&3T46+62MKdX329JL>~MhqCdmOh%gcqmJ8oK7-%|V-++o=z|#q!9#*W-S%~@GE5=m?7NP~_qE|B~tYrz8#k7C7KBu$XH=zI+gF;4vr|>5@uh$HL1F#fe=^1ea|KcpL2_S)HlrbG~J*>ulfIT}DKJ4sPSyaWu=9^obBB9;-mc=jvrq?*9c<pJd!&YaL|8{xnXMk`Lsfobtn$Y>t@T@p#$ffnr%%*zQc~e&dn(X1`Y@w^~&R}f$bC|*zBt;Pylx|1MNa`AW=RQy$IBS4Xaj|57rHCPFKg{s!=Foat@9K<umok?Kv79V{9%aym8O?lw9kB|4UjZx}TF57$wtXEOsZdE+cC%Lo7u%@<V6^S&bQd0|9rRSGE~d6=s_p2w&pQjMec7b8a5OI5NBw4rW^;ux1x*a+vKWA!#EHkRf^PvnC*NBO?ZQNCg-)sh4hxPp1<KRQlkofL17RxyFc4%tU<1J}Eg`J<8KV|MiUdQ$BmI_7u~MZzSTP)>#4RRQ7gu02(WSPup_8Kj{SIgPrG945Rdhb=ssg!PGnVn*y6iVQ`V)-FkjEr%JcBCVBLZJ^HhrtbaDYFjz`#eg9CNwO*_w!mKMK7>K12tz;T)4k`)@vt`w?ah%l9fc!y#%u1gCW$50X~Sy1?0}IDwS8PL!QIM&i_~3A9^Xa=bc5R({lIZq_B>nrJ&}1SbuX@TR^Yx(BDAb|gM*j@g{`bqm!|8k5?XuN^=kGs0GF&Yse>kZe@u)t#DOh)}^s!qFknzfD{Ip->u|V8QSdkvtuygK>06t7$#LoD~DG0TYEfy}HQu96?Ja=?ZRel`IY(L}ca_z?dxFVnmgv4cisQVeKYBx&BdA`A1!ihkHbW^tZfeh;m*b6acpc?6>4F{*CZ3Skl1yx82qST-M>h9hP`@3kWktb=97E>Z4*g%0=!|8x;ja4FRb?Oj86HeFEdAFfj+=td;TtDOO5A*lCYd1L3R_x(Wm>Du*^UeqR3{ZO&A=!|u+ZW(TCTsyXm#uobpMhGBPRkO;0CwY=^w!OhDOo1kZx&Vy)*cU|yCbmHGN%06dS3aaaP_hUMms2Z`z=xD^qJzHRmLR77E8X=@(==hdk3NXO=8uz`m06=TN($=GMuVu>yP=|kSJQ7JEG<e-2e?0rTPijv27F^ysQ6tjNPtKONx#b03=pM=-8mG@nE!e;(JuFb~`)olma)&FeUf@^}HRvN^K^W_W%9>D%UeS(co&FK3Hwww~Y(TYxc#IDB2c5w7$jFK4j(hG49^FMf1_yzKH>IKRP?(?yH57Dr<FIx@5&fsKV+cxeD(aCFH}i_V^0Z+6ublI12jEDcx%r%^{UnjXO^Vn}u+EjY&$Cz)2dIK&5MC$|?u2nWGuitEG43=Uk-#wWyI$I>Fg`m_Tj|Pw&}x-^{%#l@X)n1nJ?>(F5UUFk7?Yt$q}*FDa|R<AkP!`bhOH@Cm|CVb_5pJByhv^;m^819&M_;Gl+ETmG&Gz4FpyX7`RhT6o?Xkub3r%|Z;!z2qT&CPrqP<Din$f$E`}lH)N#Dl&2wWSKH;I}*CWv3G-d-N<og&Guci<?uXarVlvl#mnLP5W1haP0BO-ess98ANW5Wh?92rqfGsybA-D{oOaF+4x+~6}{Q>T!4h##6J@ofNVH-P5o)n=R+Ns4<6{u%8zkSflwWFHV9-hmU`46nw%xr)`I)_d!C2;h17;0=RNnF30k|5Cs6_)K2!9iCmc#x*{`2i3>NXUoepizAK`zE_}m&a=mKxH9R~0P2~8Kdrhb<$y>}y0_T7!bO+f@Yg3BAPR{mo;|8qHJF~~wa2ILPQPuI#e6`7T43s7YFOLiCnamP_SNBfX$woc-$3I}T<@7sE*hvRBvtBdr)Jt7C<V**o>UEm#@VL6@wTY*VDq`Fid?OrjG5!K@v7YIOmA%5BYnLzb?344$M$&{7DMS<D1)s^nH;_bR3frz5-Gj%iGDq;Szp~*S`TybpW;wyz<$vp^4g<s-X?^)0jV8|@+63jF}AqXv>U@mI&%7p8U~^aq+R&w9DW%K=q&(V!i$@%Gl-A30An*Z87s|rsOiJR%)a4#(D2sH%)>f6JJBsZ=+KfXjP-gmD>o`E-YaCnYoa3UF_0fXkJM4AtmBh|JX+Q+97w3_I)%mNhlHu>+<@xYS!1WGXc-H94$k3`ptYU*CnT}V+tkV&QQjYybVeD-!d34&xzZ8RPD18HY4h+fa~`<7uqU@?d??$yHy0hi?KK%|FR7**9VdN=3$%7x!m=mQcrV_hrImA@3Bw`AcwbrT)7?(vAWAcd=QqUdz5N!Lh!J)jXXE?K0RNBC*hW?};~c%=TH?^E(6oY^TXFnm%AOfB?)u2;fp-~A4K+)f>WA$+V}b#SU$n0hsMz5%D-#5Ah4?D-I*>N*NBKiU+^huat%Z0mWHm*^@H5o*2Om+}+<J4mMH-L7p;fn}*M4_%UKVlcCO`JdF<k1zfE<a9Te!rCfxn9!QwO|S)CM!y3ECvoaaR23@qee?EJf{huyTkB9|6IESbjtZ8OJg*paf%V(l(n_%mDR<>>xAp`v&O^@uGa6RdRn0D<BP3X~-AlOv*V8+(CUb8AbY_=qDH;;e+3S`Vy#0u&+VL{v0(PBly7q4{#ML5VqjnAQhg;$o>%Hrw>siK4ao;6beh5FLYd`C;scoj|aVXS<q-91omJhrOXo4B_nJ4wg1T+0rA;$+PNu+4@(8!v3Zf7b8tev(8`(!hV?@Aw@Iyu!q<_7S+<2O*6PMcd596udmGyM9U!qbM0ne6%*v{%lxcMC8xwuTcf~XXXEn0ick<zH|2snma9L8BHW^x-2gO9~sMR$@AZEE6xwTEaR;`H@5qY17`*<`WkOA2c6LbULA}xYMNA0fw169M~hrM+&%K;u>p%{8qAZkoDBklkmKhdyX>qAUh$h@!{DmBZv<qh~Ue94M^mtAAqn~h~~^nJBa(og2>9Y$j{HYNqY{{m8un-g33(K_H=%I1xIeXes&lYI;Kg5LX$V{hN%*kxkIFzkj(Q<fk9zDpb582zoiZOXB2e0l-v`B-aiRRYIG8&fPpcs9Um<|fh(zFl>HYp1Ea>U9{1e=HN+CFRXjjo^SGP&e)cJp?N0fg43ST=W$trJW1>$RnJ*%wYgRys|8BYk_rmaH~h;jI}>@L%hnWsDQ1IsIyKieY&fUB>RWv*1*q0?o$rfzFU`uT&6ltRXal=fLkpT#z?Q+g5mo-_LTH$b1W7;Leqc6gCf|C_k7-W-p1e$%wv6Z<9ee0fc}Pz9=xG64z`~llk@ti9_<+mTL``Wy(#KrFI;trSxOEKbycMGRgv-l7+w1$1=e=M9T<L2(ceRLL$9tolDA#_7v(fYIW|@24qPcB$1JuO>5XWGgAo*?mU+6<uKsKtqnAsRG}Y`4I_K*!UlGBO;$zShgN#tfF-<*IMkV|F;~^NHe1hX{{XTR85V*1ni(~qs))P_>k^hpK8~7U+ikT{9Il@uJXI13)_2}cm2x3cvCx|rQ!Mj~J=jtcatGl!S4cX!PPxYQ^Q86}Fw;--rPSMBVbd*H?9_*CoxcXPjW{^!yql9Al-;FYii*|FXdG2E;MFxBi;|_;?hbfF@1S&DfI8@+nhSLTx%wWO{GtA%)HXxxJ50b!}?N`J+une?_L_AOijN;!KZO{VvH$&_mY4XE=sj7lGI*lq-MJ--=_ouSEyLYCvO%f3y7%@c>X4n|R3jvV>YXeaOCONm}H8W*ofAuJn={^b@-7Wq4<GhZ_oYgw_h%Spa@uUZQJkDjj9(8+kCO~imco9RVK|C_9KOd|OA{!1C;^~mh2iGB*k__BNq)|qA!N{isF9`8L=+ohNv?3qT3Ch)}5yW$4CYJ`}gK5y9VS`P`V*_%DMmE@W;o+Q*kPWs8(E#M?5c+H|fB`Zxc(e`zbcsr?kN25%Oap8@7-JBL$dEw=h=@ptbK<$KOf%y7AOf`pD4?^+KpJoe(ZM|P0{M6{nTErNOvBO0kPrq~a&O2cL^&c22~IjEABw;3KRrkf=CPoYgAf-NK9>vS(~&sDa}pA{N<1J}XoH4N2n%JJjYuOsMm`vjj)><2;-CRz|N3AXE;>{=3e3m_!oh}vQe|`;J0+eG8Bs_G<pTKt2{8eEG9lLoWW(XYLfEAdBNp+1d^$8C(aFW>SZqL@k7_?1ky6ejvH|goggPLN5DbcEgor0ofdYd5*21BSLpvWCDdl%ICLb{y5Rl}7gRWK37Ell=DBR1Ka1<1ii*Sm#mXdKTPT!s+aF-t6f#9a>j#Hdgtt7k!n0v&6Nq0<{KEnTPm$l<-jYGCLzoj{ASLxQTlwzM?-5;fm-Tcf~9@{9Bf{8LC8r59?Y+kmceJ60O{P*crddDc+(tgL)W!LHdvf^vuSiR@0Q%ZCy+_iGAng7RIzol<`OYkXut+nsBcaeVQ=G{sM_uI#!6HIBgblPzxJDIxktL(ASyxOc+m$F_6F&=eTeq#>@o7b}uI1yw(%D3~cze_6VowBK=x6xXw?Z&uuQ1<wLhJe62l{Cb7tCcT5pbWoTIjQ&5HwR>6BCY%M4akcf$LaI~mwx4(2IPBtQgx?RS|PaZ6^QQNUFpOg*mpa<PTEzzoFkx#b`65-8>g!{4}P}AB548{VtXSb*;97*i7RnV3U@Z@5YJ@=rP6!8TcSqq8(I48RQjB68)MsVHJvXz)*J%kG;kNLgUfKviICc5&-zV2B<osLwR*PF#(k%q&|{Nso2RWmk0{v)=y~&ix;>r|lgER#*J5iN`l2yF4InDSTH!&_NrT8AICQ9(nAA>s0YibAn5ek42Zgj(mRuS@oKR}LsYU$KC1SkqmJCYj*WvWA>w8plSf?sART|uukj|JTD1{b@*RS1K?L&(HXN6QHo#qL@Vj&#yQ#V9awTlwJNpbY-p1%xQU4x1;R!O}H)cAfnmuyX(rV_TPY7<Ln>TF3+Ro(zc3#}HU`A{9_=X^~RMbUV!40R7#*~%x`a?;V(#*bQ_#z~Z((3B&!{wy1b>7+kcSJ~1biE1aRy542MP)L$EAPi;oEihYP6$*vm!{9_smStv%DYm54^(}qc{qpKsS#wR<Bmt@$AIT;kPQOv7v^4QlH7Z0UYc!ogSTbVDbfG@Y;WRc;7M9Z36J?~!8a2hyEv#{_%bu$q#rW>b(*(*{yDWb)>8G}t8pRO=BqB8!A8M)^ovM$8l_h3s@(T6p8jAiWcYBkjJHJkQAqdj#wdcbT<DHJLbUWk3w8ne!d&QViJpaz?xZR)1dN0P+<5%~I8Y`Xi^07IJiAwDSr;yX-Wy*P_(}@`;1+BEoig}q>B+=fqwNyrjpSCogkEW|>1A;OH^(T)$@5&$>5RQB{rZ#P@*1mOo-&1lMN#Fz)JfMxI#B^Th_TCQ{5g2ZEz4F>RX|*S4IdOga@<v<XTX!k(*ZM7b^|!RbC_iWIUOC&f1()K5FSQ<}bU<$;J-+pyc*=(%t!X=!@M*jqWwbM8<njH(;e?q+&!FpP4Inz9j@=R^E(3=lgmV~-i--xgf%`zk_U^~n@$i+Psg45?Ec4$(K>;}v8fYVP)T>#uM8wpim*N9R!kF;rBUoN$f?{Iuy<j{}{Jgxx{GAqBPN)qY+T-979x{e>Mm5^PFpmb`_Hci5p!}T3X2KxE07W|P{ZnH3UF4DWa42k$v<iQ$(yCv*jE;29>0Z3nP4PmG7edCxU2r5c5k9C;5-{LQc;Bc%Ac-!H3Nbpp6=wYkU&qrZzg|*uDXA%~v<Xa*0w5=a_u{3V^{O>htO^xkbWPPf@X&ljS?k{5UI>tHxMYIE7j{q|n@hls_AuT?<dea=ucy%vF&!)}COnKBAgfT4#d+}@Z)5>t1BeZkN=q0XDzbZ(HPeabl7V>o@l=U036ZEe!A`JjImr-B)kz1Zqay0*GEMrAQkODX?D6N7&Z(Rq<G<Gu%eKG4zIzxyN!#gL69^n9me~K*iE(|;Ua!`S6D1<rw_h*zh^_c6wHZFj*6nqBRod##xwT?qy<(F4pOZ5uFFqxia9djv*+uWhx?j#ybIzJ74UKi5zS;h;oaulYEwY(B-Ztym2Vs}rCMr7ShOn`RWzB&u83&$XZ&OQC?reHTpAw@?$u!wgp_MB$y=AI8^7PZrwqLE3d<ik~zHVXK_S$;gJqzI&t2_PBho3P(aOg0h;lsrPMFni}116DC;K(RYXi&$_o_F@tVo4f#q&aK7{3;b{N!laH`Qp9m4lv7Mo&7@ODsDgzsY9$a=i-Yv7Yk?I7O1;1&rgR^QkbfodRM+rdE3bK(BOWzO)b?@O6N;_?Rzb)JFJHtR+qwwx>KX{!fvrpIIR#={C{|5?Y&H8Nz)pyQKzNlJ~Mh;e8kf&7HrYTIcvQ^2Ac9jkz+QB`SSK?Ey-O{m1sPTI8i4V%1L%@-)SAn3&UKr&hb4Xe(W3@jsq=N002@j7fq5S3CUztBog()cke$}lSd<38XD?t&?W_`YVvneHo`h<mDXq}mQluQXLNa~r1Hvtiz9WvF5UZCo~w-<!hj<xx<qsamy~zzJrtB|!POmB_?jhu$kwy623^x8lzpbpM>f|{c8iESA((91vRSKAFZPrhXxPR;m&V$tF|_of(Ds{JdeZZ$LN8!zIw>PMnTX@T!hMR;V4;&CPD(SGmdUukw@9N{_N<a-59#wsi~r|{oZT&Y<~R{7r}X<gO_HL=&oY)R)AQUx?w~zwsR@5NsSc$?7EM^+r;O4pPfgV|X*j4as%ly3Q`IY}UqT6#=hdyyB6@D2oJ>#xR<A&k{r{Vq!YtDMak!oB<9X9Y&LXe2caL~pT2)W0y?TA3-X1l*har1%g>H3ct23-^A?s;aZ#@_a)vprI5>eQ&G*Co+0^<#Vlr*NBdhPJzv_AjhiOu?~e0^ifJQ!9V(hBE|?a<+UJuCKCY0KNyig?zeOs|a6+Uqe=YnxU%VW_=+Sjf?K|LOINZ8XNenMezHbe<$0Q}q{don`N7*N0scnJhE?NZN)g$?jfBTQ4bj^h;Xj?wluzmbk5LTCvf4O=<ShS}7vq@savnOcc%Kc9C=U#YXl*p;0#}zbm)g^xvB-pd4ERy8iOnNcQJia@CZ2Z@xD@OQSuCt0NbL9CyM8EoMn_K94IIEFwl+(8Bti51oELr4~3~E5!OH3{)rrb?x8?lLGQl5CP|)OY&uRbad1!`%&lKn@)-o_K)r$KR6<{3l8=M4^R3aee{P#_mnf%WyzLte0;c0%M#vn!4^~JWjYFq+Ym$MI>=t9qp2`*ZFnP#*4?=~x9-l6MRZ$a3@OdE=uSqCf_oYs?Q+gKZ^V)<H2?${NE0YaCRfJOus#|7h=l?IjYcNz-lk2?`zq<B&BZ*uU!^s==<;wK*M}Ab_<sL3-Oi3KJ^t&*Rr;roC5b|+{V(V2m~k`HIyzcMj#I*9JnsQCC#5@~OaKsID3wNADAg6QL>2nKKE0zeHEva9YC-FTVuwN*5aG(l7{9+20+kjN((x0f2iB@+heKk`@pR+kgDDX}r(>_4w%gcON-oZKwce)p{Zsrw-~Fcp;q?htl~hvscm(Nn`n|&dxbEvy30~gDG67Y(mYmusPjD~okSH;rr4(??$01Ed784*kV623}p#z2!0R4B23?Kjo85}q~ly`JOJD36sE|{hi*(@l*gC6lfg=N^0(jMFiDOiEjG7kA!#&Xu0i-}??F!5gCejox;0U~G<m|_qBfq6j%6_}_PTLBG3OhpM42*FMgF5tlkEPw$C#0wQT0UGE)45|Y}fPqz6ApJlp6<*eDl#;(vPr^~T?om>e_ee-8j8NXkN9A>Bs*FMh#f?x(s`oso=#`L?iV2BHNT_lWdZEx`ASP9RrRpmL`*dIYq<*4Ctg5Qe*@#VH)+?R<^!I!Hy7y>gJ=X8fv?3*AE?n?{L32jN<-!BTg^P}HT1<IiR<yTts@%a;U8gj6u-YW<`#4Hz@7z};$A9f2b}!=YE5*gPTJB)++9^NpIV}IASblwvvjgShMm41aV5x+;!dqpvP<E<q3#StLQ%bFcnF*U#`LJWE`3bY;)#<a!cZc<1EnPg!DQVz1xQm-`Eie6xwbt!Vkd(CoiLddkls2aIQZYu>hIU?mi@mYehq75&AD(c<^Tv<&J5Gwu$Bq5Y=$R>6r!PAshT;pR5|3P>5hFU6Z0Zz{rkexLUMo<fa?VGc12XpP3>=(nzv_Tg3jT6RJgSz2)Py7)IcnZh>*qIpOkv|f4DGwqy?Q^DT`g$D1H|x<y1i_n@GBU@XE8NG0Kpcq9;l=^>8%<700M(R03049lgPu-U^tj1S(@nw)S<{z3lJs5a3va5u^>f4(ildJ0t6sHA`k`v06!E!sXuZ`4cZ_jy4M-j;qbel@ncnLX=(dryWb6{AbsUa(bc=+S<uvTXg$PQr<vEXt**d$F}o6@_-U9pe6GxuoamoPG;EY{Qgk6?mS^KS0HXh^QK<W58q^4^b)Hf>8|Dw##gk&w*%8M^KxtxPKBLr7<PWg!$E!OKe3(rI=eL;#xchE!N@P*FH-foAS?q*MtJbSL>=(0Qr7oG<Z~p4NGKA4MQY<C>H3#ycZl|pW!+=sHMqB3-y1My5QG+jmTO39@fV>*TDiXjlS2Q&9Hc`=9^Zt?oX|YVh)Xvr`>k8&mT}>&kVgRaI5IHykuZDHkvP};jHUNoiTJpZhj-5szE;KbH6k}=>7WsI~r4xn6U;-1OrtkSlx)1&2sT>-wu*nV+-*V<OwA@W%k`qsii2=U6jNU^AV>z&H&CwO(8=Vq1ViAJdZ$#i#Bk0~d@KuIv&e2E=d*4MsZcjf#Df25Z1Wz2-<cvfWUZ-qRV@l5d8z>0tLjvzT<8w+Zq%Yx}rw1z@aQ*haemjSoCO5=_x`E={VvMB2>>@(RV0woZyumk-QWA}adW_8Fao#nThq70kiaxi?mIE3bgCSW9tvP80Jbmqd6!^Yr8I{e2o){lOAC*m+jV<7Zq#)1H$BJjW6yk{m@Vys(1x~H_%=|o@wX~O<1Sm)n_@733Yu*gM#~`h9E(AOl2RQJtLdTEW?{bU#M}Oea6d7%Af?zgD)Jy8Oz&VWqL~~LdjqYq@)iXdGL-~&o!No4tvMCSD0-Nyf9X9nci1ntrxqCbwEx6`0A)HrW)AbC^pn3BMY|Yo%(O<)xNQT1eBE_j{b?5|Cf5;RBP8dv~5%DXK4nCDb@Jl=kA{)wVpUc?35N&7<LFF7YHbr5SjFWgtQSdeDgxClW9HL3d$^S(IabX75XE`^V;j0I#+|KjKC7ue65K&bza)BnfGbA#Q+ug>W*CrD_p^6p#D^TZo#-X2>^btd!awA${jI`8WSpLMuB%G14?lA0DKdN@7CDH`E;}X%h8Kt+T;l!H^EHs{otP;v5<NT#Ia>vfL{{#Dhu(;7zPmW9;Og*+a?{}mvaJe6()0NDE9?2J9n6uGsw9Y?NSJ#&XzW2nfG5BMei!rVl@tP)Y(yVCnsEdy?Nlg<rY}ddq<;e2$Z*(olcKt=ccu&mYNz<-Vl#Vof07-^gv@wYr(tD1;U6v`p%H-Q?4-UMr+70!jU3x1LwEE$1woLryqt_*q!1Lfl&O6J?t7PEOd)W3$s<<b(X=(Xm3!52EQ!`BF(<UTTB27YI`7$Eku#NH6Jn&jf(Ew34zN6*4XT*v;k1t9s;8_Khj8j`M(aG9%j^gO{$(4ufK|T7Tm0iaeF^!HODfsnjTiBpHHsXfv%k%kW-@nt;7d5a9=NYU=nbp8}qHa=;u{QVS0Z(Zc@Gi#9?IRVL33zlVTX;Po-kEbDUILX|Is#<jp=M*!GDQ=PtcpTu#2mC{98J=&jNFqG%y)y^-Ly}|b%*-{muHY0@Iz$nS($@grpizyIq2Ou3+mq74nG#Y<n{&?LB{1*camT_f=bKcd?H~u>~Q+_C##~i()V5GRiIl;jx1?tg<u`qg5S`9fNQQa@C!AvFNl63D=Uo5z%Ta0v}C59+#w(c`qr%{4(Ex>94!NrXjW!r5bMbkB+U?0Vt{z9Xc+}7M$#|#&F(sUv*s`CT7(YGNza>qcgk)TYrCW*MOE^6Qsrskvq=Leg&88_E#VTVXe)^WmH#2Te<rW4k9R@lLG8s+iGO*4OX)8UKdQg%*lJ+S|KsA+Ccb+xJX)!h5C%QbN$#p%)t7(YG5;2DnJkA$2-b@>59D(9SkR_u{gM|p?T3~X{<?#7!f=9tH7r^rX1VqTQ%a_oS%+D)BDohNpByvkmyJ#3(Xf&{&%0-Ga}ON3elam^C|W~#fD><NE{Z%PTY`(C@#0{;mwu0QWD5>W`Xrir(JIv>Cq-2~dHVQrxwS*HW#te}CAD-Hf$qrzBA(;?&<TH3B4eWGK!k&MmgmEQ_Cq`i;bKS6NH^~V>2AMIx#s1~4z<9=%9<Y%IE`nS53GA#o8F7MI6os~F3tIN`?M6As#7Lb^^#rPg^^5Ea4J$4hcnd0)HjZwdXSl|*UZ7b+CgL3LQfWrdF%Py2jfs7b!WHQidpL(P}x7c9Pk7_Q3Cy@!el!W%C|wHMO+@>Qk!6oh9@Tb28PAGtulJ2gbkW%QWCl~%yWlM)LO_P1T?BhyaP18MHQhyt6qFMEBX)L<m+;q%R>e~J8rV?!eB4>{BTf9ZGHK8FI$py{@(kMlq|GkL7o9UJcJHi?5wX6J3qPjkzo}Cwsa}_M`?vK1zjR-n6x$@X&T!&26V9kr=T#K`aw4G%yqOJSp=H+M%zqJus%XIAe4?QZe}{bRDVR|{D^Y@e4|hFatOtHsqLyqK8Wr9_@J+<OXHrE<OqfvmbSHrl@Jm{b-1WyW%-U>&<{RzbT6!74pk4hyYXDckk8^M8G_GiaH+3Y+${AjP_mgbayX5}&r;Ht?LN2W0U_OHJuc6<+W1D#^ma5zBeuzA(@9!3&c&<E%!=Tl7!-Fv0@7}tWCTNFEH^c@93KRVF!4uSXW)0}W}7-t4c54&2`bL=dJJQ`PNPZK95(%;iDa`8#K|G~1U4&~=aZZUhvRiR{(6(&Bw!1C(%Pcw<3Lz1ugKy50nA_+N4|~wu}~5yPV{Wk;R$CggSbQgp`zu}y#G0pi6;^_YW!r#`?%MGCQCBFYZ+A8n9U_|=GRn$%lmg4IY~~At&%xf=uz%I2ZtsTy_!rU6?~V0yDgWe;G0KZee3GGQ!f}sk1bJ2zKoNrz=8wCKmcnirB>jy_!L1E{Wjr8geG^R`V~UxL(5(hJbK8g8S+OVd({f90|(*jluKXN{3ksW1!HtycdCusEE813=cyf+@i3|#$D08?o*5IoCs(V0;FpWO?(=f*Reuz8CzT>c3uV1KV^7qjcyWZk(1j`jVO4es$TiMSJTQBjzADhVNN0w|CI~#q@oEh1h4QBq=7F_Dh}6>*P4pEP%QAseha{9I=DDilP4AIuLfT^lVoC^dgPcmj-HL<0Vq151M`|2OU<mDc63=l6Ol>IwWg557h%6bedgwRg5|Rq%@yL!6Dw}*8hFhrJXwR71Ves2IuB7@D6ps%Z5*z_oN1fo~>P;$be@^K%W?0!Na)$6cEUZ+3an4gMBT?F98v{uxLTUQGkRqYfc;A+G?4~5-^##|APlTCTTW<VVhjS|4QLH}d-y%1Yaeu+8KE|E}wP1?U>V$A?tQ&eJ9Yo_5?#jQuYS)dvW{ICn8N5)}pt3z~p}Co?yLP)=h&XpK24DHw?al>Eo`|-%ja^f5mBbG*qQ(97=ju7wRrVciN!uDR!wTkUeXciC2oT51Znh=e9rWo4hQr2hNuaVLaJ!xNMVJz`m$R1K&?Ba-ik})u?xU}ownhs*I6OyoN3F75wV_N~Z3)z;A7&bEXZNXk4J7mW90ko`?3>(uW1lX&+IVLI`?P*&l~*H4wDsvXFq6&DqHLsz;Rtf*JNvLcrBdMmM{pA3fBGNNr|eb5=B{6}xvm@hvq4WGeR_Rn05s8SiZH}30JKGFFqMK9UP*qdAxk7pOq&kcF^_Cy@N>j0)BtwKdQ1P7*(m;t4Ck5hJ1GfD>etAzhhuVwL$7Nxz<WDQ28*mJvo;=vMK|tx9zuKVMq`JawC9_;Rl{Jjhmz2S72oHxr2}QqHH`%9h=+9`l~xK{>os42<Iyt)OLQ6dgeH3iRTqs2oXqC4{bD#7NzJ&J6tMCcmrk9A4NlGppuqn~KGP#r=RH853xw<HPX0qE(S$xwsitI1MhnJoUB=$?aU!=qN@Fo+Tx7NmG9pA1BU*fMZw|_icieEz<W%B~2sENgVDZIK#5^ZVwSd_XE+x>jKR}E15+HOwTGI&7i@vB1WwK6^fvnEr-B^+iq_E4fUDv2$+hU-@{xND&NLq2Ro2rgyaS(Vxb7^KCDiSDvP@V0_GY`|sU@D+IOH%Q}3h8v(dNX%4JE=8f0oWd3mQSk2JlND8L+F`=5Bw~|F!pA^9s+TuJ{59&pc|c?>HZ$vQJ5`MiVpvqsD2D*Fc`#`l=*)r#R9_1foVKbebhf8H350o1l;T>E-MF(M=|Vx4w~lT<!)C7Yy)kPDGXS7O=cwV#2EP}&77Rk*jS8$Y_pnAllLqXB3>ymi=vO0Rgs&#$MH2x5k}hrGvcUQ=($G(mFt`syKly1oFyZ!L;5|T6o`5hQJ))@ExBc9PeV;vv?APxP?KMAbsS0ec<V^DDJ5S0=m0!0lc9|lK+A8>1ISZ-RWwZ{)bR=BV(gpo;A3Z7+^`Zx%7{{gkf%M&y3xbEM}zYx<R!{da$_GO8QHMRLKRN^Q9+X8tO?Yh5(>Xz17RpMcTYa?_W|uRBq%zH3<+6$c|lpm=!deOBs?-<aQ0K}NK#1B^xb*8VMAH5Ho6G6OJ=E+6D@69N0B^7n+aggf1t^Qk(B7-D1rXVI4tRnQ<T7BsB<%1QNlLFISq%F`v%Z5_2Gog)0ETeF_$>5Xv01MxLSOqm!R;@Wa#+N@gIFzG~;R|_v*(YP$Q4VQh3VxR?Rr#{tM!?==cL41xr-S-3S(fc^nDpg`*Jww5Bd`Rm7O)KW2g11!lmI*+N4GP)xZ;62VenL<x%ni@(1*StZJ(hN>(h`tS)3gio4nOmpk;<?Bn!Pl|PQNs9f@_(g7^!|+PxukNFDs{`zo+7lYoa=<g}e@JBPZnHFb{XG7yb{(gwhM~j0ZK=X16jchdjgs-Qhs<FvXEo1?rCWpm0{xd6w4ev1kUwB9W=q0@GUPvpGE=*Tg_&>1l!d>@+DB0(GfhKR^Y|khA6^Ds?&DIv7f^D)(L{^x$!w#c1R=KMfVzk({x2Xr&!FIxjSINqudPO8&sv^U*#(U(Y~=tnr}vdj!sqg1FX5{-^Xi$KK6d0E?@@daD<Q^Cs2iH{p%s|9P()gOLGz-9fxu1a=i5v!r5$CJ|D3tv%BXl?Q3>idh1C3vn!iw}0)=Zs57&`do2uaS7A>l7HU%zUEi-LPltL?oMAlV>#WPJ(8C^oJJ-V+Aa0wi0ARfPwT-++pUeU{_@vGLZRuU~lgCz5cgcW0hscuie^hi4SnntBN+Zwlt_ZPIkox1?#vx~(&`G4&AQp-#^j@GJ?&br#{4yAcP5hLVEG?;l5M+^5fD%c=;uT>w`j*h2k9!T5$)@JVnG|t!etWDUnxk~CDglI+V0}n1RVk_MTS=voe#jKn?n90SqxU3xL^RTvcWYez^GN|u`-Q8I^j`+)>%D|3QK>FkWMC$qxToyYWgQKb`=oU4DYu)AL4?X=Ok3c|2td2nNr1Z6as(c5t^mujROu_)t5y!~N&{j!udDBE7l|Y)vZr|xu2{+sA=;=XcU?+9`&t>(D13->9yFA;D?QeNMv+iBN!3FT|13f>+0fKoYeFSZ;Ew#i`NqfVx8lQSA3$eZo)jO%mX8_fM3%7l=Vpr(nvX;7*)wjLfoeyMp(6}LYXtW1g5TXs6@pa})67^*~%?E!xv~s{D4lA~r4PdiOp8kQgv6{!`QJ+`V*JJ%)VCO7T_9$&nGWzR_3~JjWVuRT9%2w@%ftfb@xlC<1J<>n1OTG<7y2A+8<k|qByzws}PFb4SP<FF1xyWYlq93*f{HF?TdD!(t&KqdyI8UmaOU;Ap@r#qKJnY8Qz&E@72HGzjUn${7CTb1FFt`yQ9mhmyn$*qohZ>L5X~bNS;;y^NL%A4*Hj@o!c5c8uZl8nls>Fv{=u7z^x8zdHJ{*$ML{EN3v=HB}S`u!@VpuP|>F>B5+qypmPLtb1nm5I`M6Kxq=uoM;aNhK`!vXQB<%ru`QMx{T(zO^~T)&YPzy`(Lo#2gXtDjx<t-Pn#t}u!RIe&k|D*lXAy(Mf};`6xSi<w%1snXa>a%L1d0mzwZQbDO~3(QW87<P+HT#i-$&DFl58i=2mO=2(zS+g4z>=^#C2L9P0EOO4uKaWiouXc<0%2o4P^8EuV58(VHpA-{`yET52&FRmYsmj&UJLFUwNqKr`s$AEdnu+d%8Xn}tb>I~eH~bL&T~^;X;yN}MIxRKSjXPF-BjAg58r?f)3Ap-|#^iJ8s0`CMzt+?<fnGc8Ax_2qYYW)4knem2R~7-B*{b91T{}0DM(JV--XQs+ENM3+@+Y@YNh)9R%u#k-F#M2?TrigVXo&cTm-DS9JeAdrSC9y(Wf-Iq(=xTXVTXt^Elu#jlpru<ua}ZM>=6HFE$U?;12`X3Zp480vn~_E^T4w#wyToE#scK62C7x-@a_tTQLo%49+;8;d8MRUI;1lN*0f|OHhchnF@>4PgL5ecQ8phr0?3&Q-y@v}UUntMlF){dp_vHF)FvdZAQ)%NpnMcyT<w3aYsHY602+Nn{@&zOM1m=zE-A1~lQlCGMv&AXVS#7%1giW#B~g-Qm*q}YUB0ipA^v6{7Z3qb?TqrxzlCj3{}YiTgU+HmKv^)Z(^()Xx~lv}g*7SUR=hH(l+>Y+qDu~{GKZxO`RFo7q?wA{bm-hw>=L9~lmlYso7ggIE6A}Lsn}57hE|m`s>O8ihnk-JavuwWCO?_zQl5O2XkPzE{DZcP>q&tjcmjGS2DcixkT?DyDIW2H*>ath8b9>Pw*oOT$ru?OaqRYtV{0ck;Bs7~z$$S?3ZZ6O=Yz_G{>9N^h5aG!)P6oN$TZ^HYDo+BVtQk|R~XoJDNo#luv=$j-(X!QhAkei&(`4N;ah0jM*AkMJ*k|?=D{k9qaUr~A<BUJ)v)|B4*;|Has88&Wm4hiQ+*}#F${89ADN<ePHm0bRfXq#;=|s5Jo4v=&?5?y@EF1T-VH|&fA4j03w$LqKTvNe)aa_hUl49wUiV$kGzs&y8dSf?{pA|!M-3YF)`q~6%TH7yxn=({5)+!OJ3l#vKilBIQaUJ)252g!mNWDRA5p@}56uHN9W${Kzyc{W`IrKL%pCdXNdfm>l|DQL)<OcvsCcSzdLC?Fbk{Fv69UaZg37{0Q&)4bO$vA=kzh&<3xeqGYuK^BM1o2eHZ@O7@=`sQEpMR@>a)CxP0ei6-5i_8B+KDtFs#5Voseq0-B)5_n?oT`F30{@LxTsolzBLoZA$#U(Cjvf@SZq8qRXpc8aOGn-PhZ~iCWqTLYYn)@9v~xREa3uL>l_j&z{Jkm|S78LEae~^q|ECvvjb&n<CbQvS@-^(_32#XCI{?X3kEsP!3Y6flt?JA1<@`zp-@_UzE^HWR-Sqr9dXMDvbS;_zkr2*-M&nGoK?z1iQX#w}Lt$OC8rNu=Hqo#?z&c%kVB?JBf3jMP+>j$)M=2ns1Hck!ZSBTi};XR)syag7svs-Ts6iOHib)d$d3cyT~=mJi0s;{-hF(+Tr#*dCJ=@YXyD_eiw{ILzs^7*reH*z`PZzHHGf;c8m*#_jvo(w*khP;3Su3p==?TWScP!7|bnuGt?exZb8nQJk~%}Ok%Q7jFEP0PXi^|(M#;5D{_|tF<i9kPND`djlT&{Ak|G2N=LAswntoFe6|+7ECcU?N6AtMzEZk`wqUDuSLF}+)AF47lM-VZI=#QqGbw@2l%9F0bU9J?tbl&2#sS_k4_Rqh!KNjXCgG@Mvp*QyKeaXP%^mX6!*WVJa<PdG&g5bJwscC-+!taPm!`T6bRtOHe__ApQ%+<c@G)4ZgPSPx6VKeTc!e=rulmij5wj}0nFd>^`wz=|oD>3~oR}zDi{O*783~yOEebViN<x;3rvNar^2}T<g)1gdM@>@ig}VuFCAlGMY`u<CTv4XCV*n`4BnV>ZwiC=n0=nOUR-Gn!omg=H(IDPtd3oXyIk~0a3eKqqZ@VIw^IU)Nj1{UF_t=L%5NZbx>?ey{ov9%Ooz6GNdc%Px%4)i61j6xV%)Q2KW?fvy;fg(g%EJ(86i&H93t6~j!m9EgTX!%Dk6r%~R4tUJz+o>qEiEaDA`w!iL2rRKzDVqAU<}TNpu-NubEa>q@<!)Hg(P_BtZZ#9SiOxbGjoA)k^^Jw!O2Dkvone!GyI8Yd(lB@FknIlJIi*#0|XDH(aSKb?Xm>Y%HGnZ5j8Hh;8fWM_YwcPxz$f9>8V?&^0m4GWbPcMhqeZ8Gl+SteG5-N{o84V=+h9HqiZV$bWENt3}O8OI@CST+d${EC0z;*78~bL-#)aZR{M!9xX~-{DsiDYnUINsyD0EbM@rmybz)bN>YSKI6i^t0VuY-sc&tLK%1fuAAS~Rakh5TP-k*E%(YaHGaA<6NHZ2YUy&<9fO>id!+6qoGKt1`Skk^=)uJb?|yMli0e-Gyz$^ce4lwCwlew%%3j5`{BjV|swn|s=+ktO6mR`_1K->TBC4+N|g_DX%ma^4w&%WNHO`)m|zSqc=P#j9tJuzN?<xL8|>@fqP0HN|~PHcUQDg@29LH(jju7uP-E1+}f#?d`c`50MQW8#*v@6dpI|?qnfy+>!FsMpXxa|E&gD7wPt5?V^$Ah-~|7?G+ydDxeUMGl)+)Yw<Rq(cBOrqe=3?Fi=X^@sVGjGN&8uqNP6Kvin-6wT0Eos9FEt7`R1iFhFVYRm|eeyJ{>gA=Mlr)gH?uQqpQ>=s=P$vK0Cvqn=o6L!F;YOr!FoOT*{p5$V?~dFRdX^37lrIv-6Q`?!*h3Q-um?2bXT%kJQ+FOj?{Z5y`)pYvFl#^&3yw_WW>^|5<pFf2+WRNBgxg$6ZqQ#w->FUbQrHOe{_9VaxOO=pa{U(gXhwfOqA&|7)80Iabb5&m9qY%USd-2-@tsM1a~X+$Ur^?_Y~Ob8=T*M^e}DUJQyCIO$5D1Octs%Jp{$UyKTIwUbZ&^)qr$j1`#NKv6Pe39f|uZB?FRC~q6DGSc|tjwd9>rJv#My{<yO^re%PMMFE<<!9yvUAEQbB(JF4uC{bG?^3=gwGYJfNZLy<7W|Rb8;A}3Bc@DJT=Bw6j5mnVn}O!cMsicN)2P*3}L)OFFC}cd1N)ajlvW~9a=1_6MXPgP8dAShKgJT4a`;*!xPPPmXKVSuye&>ed*h5&yT3ME0_ab3R2(Q()k%a644_7^Jwe?KX3bZCT9#vt8r+Nn$$z9$7O7Ab7-mv2p>?aLSZP&oxjT%Fr`t}szWnE6q4CWQ*ZlR!zye9aIYfvQRTr~dSe`9^eL!D%G=M1iSDoCeUjEFWx58&Wue^aszj@uhYg7Fju4cto3dj{fw{a`*SeN=RLZH$Ai!EsD}3wuqQyV&2Rtg?sv!9*P}OS~UJj9WClzaTkd-Yl@IBc;!6Y{SH;#vyq!fjHqL=KZYQv+|75x)R6ryq}#+wh8!68Y#Cx=HxJIC77ZWSxDIZ;82BfbdDMPG|bbwhYKz^ZzMzd`P$Eunm3TXykt=uM*zE#7awqEUL36AC;YTo$sRhcEUZtg(3W3&wq|c&SG@8A3=IoH#KA`Gbynf?~n&NsR$K7}kq$0S{_w0?HyO1v2)q0cnM<9N>Kc1GzlBJv@UPf?;SUNr#Tr>wI_zH0^ud**SNpeMohsyat*Ura3|Fe~nbnR72y67!ykpI{8;)RRe;KMs-SpigSeF)kUA`RpJsXZ4p}&=wsf)td)s<Hy^?4L5FWC^H5Q~KkZ;S^k~LeLz@JspbBwBPZncYY9emfqGg%JiEPa1X%;f9xV*Bs7o5ET7#p?5;eP3?`UGXlrg^PWGol3uSwZ5pdVzvHbZ7-K1cY<;?}?9`1)&wzMcd>*$MENR;KcL{b^O;KND{>yJWdYvjmQ~lG-d4%>jKCAd%`0Z?|x$txB2?G=9utgc4lOE8u1j<Fyx(T%3sOMJJ{wkWFJl9hR(N86}1XLM9Za>OE!!adUY6G{Nqr77oFR0_SoWUB|FagRI|}CPLw&p?iiD3Cq^$1;pL9Ejb$D&p=g5cta@odSUQ$Q9XRx9@h^R%rDU)Wq6A>aG>OO9=EzGh(^&uWn7$c+@pzEZxxW{X>bh3-8cSY@Dr%71#Km;hy(_<(&)#;ul7Vx$Lf5P2#*7a=ZNX|cE0*8B0WDZ~-QgLzEZ7cVd|*f|M_VkT?|1v1JbkW7=-#2(ql!YXW$-5#BLxV()CeAB*vJ}%+Pkn~&tL&HIV5brHjE-+@frO6i&FQWt@hNC40$iEHE}JioTYLxzY%)s3!?c4bD1ucx0WZzcCL|`)Cs_-AkmxBrJG(KDqV^KS2cQ>U=(U`4yIB_1XVM=$!|x8HNYb)9S~F4G%>Pl)XgKsK1&YpWBJ6+%(UNI{SAb!KDHlu6Fs6X${BY0F?f{Q$|TG#_GGQ~J6};$%?h{;>6)%KZc8A)T{{rru8sn0+q7Oee1};yECmZ!By*QDMC+wq-E2WaN%z-+b`j%O3%bNT6e&<IjCtqZ;vsG>sM{SyVysXg?3*C^0izqea$T9gA~Mib>8uqhI%Y0`TUJ%_96zXdFhg!z+smHVChvdYe0$mCYHGtLt!{Dhd5E<g;EWVwaBV<A;KYOMheD}Q;T}o}wo62?F%fi8M}u4F13l8{J1dcfw+9@FQq6<vt)=o<ai2Y^CysHX8O`)AbHqo3GO6u)eY$jx8QjQ9X{^~unWVlRXtRkec}^QWT~`DDuIzPUAKEF(#MRygVF#u%lc;<>Ryn&=X}Qsyb*!Esx6>6!eQ4Xtrwl|lL2L2apPjO(Ius?xM4|TYtpZxM8!B;ZkLlL<q&_gvbPj~Kh;#zxh*C4~$x$P>3QQn~+#;>wc`^NM@wlrDDiZi%Cjfv_M@$@1wS-vkQvx!cX{Bm#g_%IU2Boq6k9hbFBGjZ1pxgJ+*s}~sR`Oi~1$RKMwL2l6*9y1kXUwrg|G?l$iv)6=?D3032(l*;f<RmEA$NaC;H8SnMnU#OBc3E}U90@4b1<R8>;p!J`Bw6ZELzH#H=Cd!(J>Ix@i}#tM25xA$&RxP{X7fTM&h#S-xRlMzd!5jn<#kl&n?RaI^Ai^_}D9Gp1@NFq*M^n{#1%{f(>mN-l+fsDzu1mdNaieIs)g?V32z|F0N|H3NM+Nk>2?pm6OePsIX^vA<MZfVo4K$*=C#4FVtx{y{ed$l4T4=<?)wH2^W)$R#W#G=>Od_SJ_L`2Z}vBNMn=?S0;TfCsJ>GC~qKU6iO9scz;L+D^e1jL`P*k-JD?V8G8=QAM-yGO;vXN2yt?Mubr*4O7UoN2}i^-_UlPV<z+tQ>|+mry|%$J|5ZUaGnuu|JG=~oq)f(_mv)$I*9$S7(=<Ek-Ayy1r^Or6j-dt_7P5-39w}NZ1B_3i$^6D6VngTh6|@+iMcu4Gpkea>U@8K&m7Qr=tB?AVTwKCAW|1kfNk$Kff6ptlUb<XMCNC>7I*g7DmIwS7n4*DULJl(!U7%zpJIChC%j{^h%&@*R3>fTXy@<qMzX3Tzk7!sDrfq%3zd~r(UOgbJbPC?BgGtTWE|3+6KTj_zLy96#XV|6M`OL-AxLV0_gA<`5L~2g_sNeWDybm;bvDm15Wo2<8iM~6x;jnKp0ip7_!#t#u<9=c$Dct~y22m13iq#tfP$y8sA3k`MVuJ<tC&TwH4dkc11?6NZHd6m<!L;wp4Ir&<hAvBKQL^SO(VTxtKE@p*8s)X*pf@KxOwzZbd;FK+Voy4TpdXt$zttHM%~o|K_)E(eJjSx30!5)-R3J0jZssea&9eF;M;*(I^XfZdCAd}j;53%`e+oIbLae{GA-=8)H-g<zguh^S@nrWctYkL5o-k;VCb~1$GnSB_47_IMQ8*hg5sF6X`!}7ABLT^fQh9AUI?KZX_-Z|#bvxxwJZ$Nypl$K#fG5Kr4F$|^K97fI=7O>vpPTV+z4XFTvmaDc*9e1sKXNc8q!nPR+^E)fUU-&Nr#d7AEv#eaPQ8)geb5z#ReCot>}}}g?~Fc=$dwvIS7*pH01mm?!Fb*3R<b+DDNqF_Ut)04lm*y1pQGT~t4%tyu7T-@EqLA_lQS*AkPU}~N;#OO;*)FYP9QNk^6G=2*KvZ>A-I}S^e@A;Ncvwn1vvQX7>9$Riu$hM0a%DSSd(7tuKq_&<wKv58jY0Cm8K9w93@EN6iAlvXG(Nbtno}y6(b&FE6f12hP%*(XL_FN=>O6+CKUGVS1=8RnzdK%`2m7VFy2I6LOQPGW@x8Mj!HI#6yxw#u`?xQdnl%mKJd2chIdD5QLC-{Y-j{QTXP5X{935cpDU9Vg=d?PbYJ`bY=t~}l~spFZi;^Q3cN9gx#$R=P?VELa<)QiA`HgRcpElnPCRQeoYi4iX<PL>56YhaoNW*~I%zRPPIiEm`1f>pqMHGOui##u4vwy4-kbx30!*|gV`OpJJ8_B!l04s=&2lY6xvh?|Lt)hsmMj7apwYf4d!PdS5x=^#)Nuz*g0Cn$Xsd@7%D#*lwt`JM2qWfny>7;aJd$-i-V-Rp8Zx9KE(*!+u*aUzhx(-P7mGX^B%;<K+rjvlIo}=g76Moa1#ldyiX0Hx!2wgnhF473vJ9T)xhhGz4Jl<am1|ln+G+1<oL@`qd7$=a7A<*V?VRvZ8+4aK<XGXeg{pCGaGD(ApXjI?Ni;fCJ2cVBBtrl!Av0va?8^)k8^n^0C-Tssz~U3DDj_`gC=w0Aar`o?29cz=Jre+kP;4Ebxgkr%#i83>4W0ui8R%6vWqg-0kJICOwMtdngS(jw0_v(h2OF(eR)->tA3g3dtMAUzc^$X4C}KL)=0jOnHsM6`7hOuJRgHEz-TV~ok#xWU9yK=JG40X`H4(t#*wPirp#V;gd~IBV1-`qKW?G-wYisSeV9}ai$qVm+_rs=b1pPc+n_(#0VUIaD!N6)RY@bzRvHaq_&N_ta#6J)=n^u7x(~}3N5H!j87Ps`sOuq~ZWcoEn{Rx&$?S>=@UzZp2auSuB%9O^1YTTf7^nS;f3yr~&v|DG#V1qI;m8+yV(hlbmdwnv2{z1NPH|wJ%-?uA=rL+vmgf5W*4MtSL_eJ<um7>A-eeJdRm=Ap4%1fv#+%B7;#v6N*5(M@&+tCZut~!d{9<m5DcxN0Q+(Y41oUFi>EkrEEc9JL$gmW~qb{gai8~b1+eM5Fc??5t7joJJq@#74mSp*N2CP9}`h(sb*2z&-8_K{y|qpO(XmriM-M)1G5kz&@ydb%hS=iCs&9@McWUvV;qUw%41w4N=bijw(pGK&bS=mz)g1W<pmiV}Xw45fojm~+0^R%!dY*GB??!q7~-9}&}#ZEDvLqb4e5Uwy$#*>1>9vE^lO-%$Lh2N`qjF^pV+P5bUY9<<E1KOY;2Nw(MX^qIl6vR%epX)VZdIG{m(b)^e<5^<(SuC_7Qfv0rvM!q)7l0~R&9S#aqOe=qg(-jPwDKZ=YQ(ase!;)I1icDG|>O7Q2mLO)-RkFb7s+cdh(ETrxLLskoN+Aeb5=65f6_Rn~!`bp3=d`#6X2Fbrc2MsUP1Q6WR4D3L(13tZ9s-t!S(+LO-=fw3>!IC{-aX$|T=APDNjF_%9mmJEttv~F^5H#JRUa<h$2Cc_h7k)7v6sTevt(#ZLgzf1bJ+;A>55(6jb=WjqsIjG_16PJJq;D?Gj#gAM~4J%jeKe7ZCp$=m`L5oe$rv^OVix_66*;OU`2;pfRXluUGIz%=j6tH&SgMZw?oQUb&ms9rZ`jxezR5%F_jG;E(uIGA`NxO2@AdwcuzpwGuA|oFT9J%`H|q>eZ`{~iWkx!axxo--#}*7!~EY^$04V3)XIw9@yw8=W+dRxWlk1SE8bWu(*M0EUs8-T=ryz|9@|bSpqant^x89u{tfi>o2%sl38d6jxf$)w!j%1pE4c~(j}$aAdBbxT>rBNcQ2buEG?>6?H)N5&s4r0xGxLE`Yxy4sA{(j^yhO&Q1vSjYinfatE?Y=1JOC?WV&@|@)yYHqam53HvfWrFCJO;jY%gPRYd<A<O9NI)xVBxhkp{Cwu;a$BKO9T28n1|&vcD(l%AaG4Ti9EcON0s~d8@z#f9Cf|G<|&|vBxz$YHvv*&ath7|2XDu2;ysQXjLk^dZD{9e<V;nBHw_cg9+xI<Jc4Fob<Y$z?RwESWHW(Z9vp}?gKfoOa$yfcW;Kgl&d2Rbo+V=$m}a&)^wwE%#*EMG`alCCT5BlXgDp$_X{QxlU8!;(^JX0Qh=lg=!yb7aD3q`Wckn#JK|?Qd60Fp)>Z#fd>K^rx<In2@daFEU|*7n_XVeQ^47YD6Kb1eUa%7h(i>DUtK!$IJ1DoBWEDA;u<Djs88~CJ-<|CZ`F>==a(KkaL6ZJy=oLzP87m1c$As~B<wp-hamSLpqy~7wXCa3Ne57$@kGD7sY1~9{DIosQ*e`(!3RwhpsSE9c6EBF*F7=Uy1!<u9va%}JYcY+_Ia_v0q^xR6GIia|TsEgvlJfu>a3PZIwI81cwM47c48jhKs@cF8)(*E0q2d;y7u~!x9z{au!)nes1ora9HlWJxvJjU9#D32fw%f?7qpRI%|EO_;om)(rQX-lsa8@*t&ZJ@P67dw|28Uhn?q&Rcxh_@xsR-7w6cJ=nn>l8Zq+yAuv!MhOJZ=Eil!a>=p<O1!&Y|A)_)8a~4FGo1+ZIVsqW~Us<cU1nadL<iWQ#RHgR*m1;fC8Ov=xkatQ)F1PFJ?X3_O>`xELbH{zvzm>hW8ats5L2g^0lAZ4x{81VZ7LvB9=|wA`EdF{tyVyuJ5458`PSp36Ef8iCjs_6OmTkS5WL$5a2NRUlzo*<%-Go(cC&>&XFH#4j1KrqMHlpYMvrj*1=Ro_W+c8r8<QQMIww#`M#ONuqohdKrX=ln|>o_O+iQTtr+kR!rtT<mv^P{JSyW(qjM>;WrTsa#jMth+&YcC(@}m(0#bJXglsG0k4ZU*D>ohu5_(Fz!D<`@JFXI{s#+G!1Uf+x_*p=DhcG2#hSEmUENIq@(AtFA}BoMA(`ZTSKVX|urQofX0Rxt$cQTuYEBSt(Z}5o)qANVm6+-Rh#0TDJx1`3b)*w6R@Sc|+Zp^8o3}su$FZCg=<H<rtXxTL<I`q(!IDmxPZ17l(@{^5pl8X;Xrh@<ML~6h7K#in)rkr1fwbBJeXMguTE+(WKLpl>sTu{Fn#0)RajgLC)|D(CYtj=U`ppdiN>s47b|<ugAEY|Zz(-+*YJG<exEvP?lo*y*>FCnZgQ?YQjn0N^lsWvE(?A?Gm^!fUHKY>lN1?F~fV7?r5mEj4EH5DF0v^yt8l}7DfqX7%L^MJlt624iAax>0cghfYr6CBTxI0v##X^4<<Ki=J5#zC$H`#rxO3mLFotEd8q%b4LMYdUK7>iOhtG_SnfQperC=V1=boN$tWh+WBHlgp-z1y3gfi??zA}>!BgAdvidpDt7Vb_+b+aqWHEdfh)Y-aMq-|+Q-a-3&Xa-*$s`j8<tKzmhkrf<q!xG-lN1qSL2(h6YA$%cdJLWA-K>_ho*h=sSkt9!3x8ePu$8S-8c7`K$QB9guJmi7$1z6hSp=<VO=8yB06?gG`MIJOJh78FcM$yrnVu=9paS{%v~&Lw`Q!^8(3*F(il>9DIp;+f7C0=J(4^xH;*>#^Zg&r-p_fDc2IBX||g?5I!Kb#(djE`kBT@L6fsht;hFC!LuujAOz&5aKodq#kk$-)MJ$pXhI9nmYY#0_|Y>A5vWC$gj$t=Vl;Dxx1z)SYU>`(P>z<%lmoU)u~pZ3|;-2u9j)u*3is7ND!7v_E^OR+m+7f1$Jf&H6h{jn#G_m^aME@WV?yj73*|jVe$Ri4PCJsH3CGN(K(Q}UsJ>On!vbQF;cV`UOQn>9ec`?a2m#F=g~mPaax0Mi#6rhC!qU6qz{4x7ngXtJK*YyMSSRiu7h;yx>NB`ot<PK#)^e~imF}4X4P$YhReWz+nG-|(a!jUX^Aw~=I}uddhnVAv=Om@$WCIjdkN5%M#&CIgtN~V^mby!iQ<uz0G~TNOrC2LM|YTMIU&f)L_nP;d@knl5%NzE=muOK!>=FJ(<n2Dy6aW%o-Z*+q=1*txYLiXbSIuB%tz&EEO!#H(i`p>;z*v|3Ium<`wDlpA?njMB@Zz~@{?Yz`t!9TNd+-USCIt|oqLzV8>7nhg5PPmrB*L9MMXpP06aL%7UJ@^$cDA8B!;4%k#^Oij^z(I0Z0m4#$r*?u2HZJ7~J1kHoG7@@j}xRl(4?8&9Bu0{|J2|{D$bB)@L5Te^_8NK*K@9JM%bjMn52D=}%#=UPj+b<2TtKbtur>ff=EQ*RQJ&12-oRfOV<s%P!G_r7&XD7=spzSvTJ#bjyr~N57y6dOHE@k24i)1I!n%3M(lnnduhjasvirXYl00<$O`act8#Yjum%Ozyu(=Wd19uX_!C*+mw|tJj|0j0Pa}VA_Z}T0;S@Yz$HZ}i8p$9ek|8NBpp|Xhj9aw4p@&G)HcOF;#`iz!<Y^QPCnIeXg{VZJ`l{b80afWgHI0P4~Ts8-@U}m-^ZlY0$+W2KmVTmjZXkJk9Zar0Fd?N*C^Mnv$@A11JMiA#8#pu-Ri)+N89RstC<qial-~<3L^1Mn_k_E+lpU3K_jBLHe>Vc7oBAxyI7+ORVm^76PYT!Z&K{`ruF^oPQ>lK?M_-L;cQ`V0cM81yV9$XmecA)So&-z`BjZd=0Y^bjgd0iRL?jFg|=vQaI&rUV_ys^FZBiIiPmQRDE1a5546P)m-y=6A-f$n^P=V|V&&jH2X+gnX@@BvCluD7uc+3Be`blOTz5I5Q{IaIyOq<QHlzvwMF!NP8KC@n(oC=wfZ`#eGi4mOQLe7$caEw;F=3*#n`-Et8T|J84rl_hU2en3U*qf4Betdup)^|2TsI*-s}zjIv2)r@Yzl55TP(=)L?Gxzt2tJGcNDYThn*K{pg<GN=5R;+5jAzqbGF9}0j649ScNA-hdlC$Si|96McRl8HcSJUNn`-vb)d~hnK$O7#Rvnr%m;1Sxbe8*aVrJSw99M|^Cn@~DbwQ+^UcqlI5y9YP}sux!rx|CE6`?ODv1<D!j1sFRB8;8M36lo#0$V6C6}ZV8$$K_Pjgnz4OH#=cx37A*KQ9+ojKm|DBSh?X(}Dfa(sTp05vZz4=9Ulqp(@50<`u0sn6gSpmWP`VqZvh2dv`#*Fi~I3HP0NP$C8J9S^>U8hKSJq!`%t&hNSmnXjNM>|m<JlRu3^Fjg^JtagLK*4Wbt@8%K~W8lK2#HI&SbkaD(jXy=|n+O$T5<1mK+_R`Dr}S1d75GruZ_q_Und%e=E~PR2vP1x&<OVCi12Zz#(IOc`SF~S9<4%F-9cEC1w+eKK3Q6z%rlET%PO1|zhmT%ce9z3!KFM6zRd|ezvv#K?1xX8Y32f{yTz7y;RP%-tL2D+MSncA0v-!ZwSewXF3uS;}?2A|@2<<pwk+B0()g-W<38)6)rLh=#@M@<&I3g~={(=tN!sU*S9mO7Xaay%_WiXZ%$M_e+Tevi3G+YcbyD*YH+~FeBx^Hdezd)n{CC%7h+z(h5(U|K}s)3+}MZzJcU5ZONZNG`=d3NSSn?#=ao9Aou$&7R;_X-xc+lq(^!X*ka8>%igFVeJ3-7^EF|I4cavAiepVbG%@enh%8!RE*Nmt8yOfUA3l$t2%4huOwsZ)<DeLS9DyMg+RDLlYS1&J@POF<Y{uPOwIKE6^g<EMtOA7yk`QlGdcBV-rSiH`4``$C&$U(;xd?!pf9N?t+Y>c5`7au-xlv!3S-9#frfCzOq_``T+2VUmeES`H?|=nt%l5J+L(c=XVDB7V?k4RN7g!d%~70WeQ}w=D>Po040Bs2PRSev)7^lgN5O0(YIf<nOH~0nt`=6yU7Q4I7&Fm*P%YeI~d6(dO#)x@D*Alt?f0ZAsk__27_wasNIA@2dX;EpFl<WCB9|wfp5|NxCWxQwKO=h%O6)l8o;AG@gm~^{l6-0blDOC=Z#z9Fcc(M1d`{`IRJuIW~V40LM&<aQYHi;uwpGDOc^p{U<U~k*_xJ+suH^uEw|UFhWiWD&<gZwtB5V4h?xGjlH!lZ{$?^Nm$#nkFii2b_b{gw0<kb1{aD-hX6^C%N!5jV1aofTP)<4JN4E<2irAZjq@j0}WS(|?xZ%=+98ro)%@0nIG%-o`#*~S@=B8Brh6E@Ihs$=6rJ0d~al*A2j(&#y&qQC@apocWBMXR!vCFZ@nwMn790c=|6mAq$ET|B5hnO-cV7oI$C!fS<Mvtw|w4wxmWL?ww8#zXoBss2;tj&afx-W2{iaqM*<uhe}HX&x6{ped2eMPfN{)2b5b<ywdjqPSmrMt#eX$RCD5;(2fjp)?H2`-jrhG3jc_LQsl)=e<_V_zcK?sUYb4g8*EbE{zLHQB|l4p;XFFby2gll6gx!yoR-SH3N{_arG{cZD7BmFmxYpeVn9alm9d4S->--sqzfGzYwD=MOb%X~G1n5s^VpxPxLv0KOiKIBS!u`}Q7bV9OpZVl_i<g*U$QKFf(nHM}-5z#T7o(AMW*lPJO{-#4fXJ2M^DoDkcyC?Bmn+$O8HhA{9EBw>~cKoVY~u3rcyN2nu>U>gJ^Zys>f+ttEmlW<}<2|EyYQ<4ecp)z49J6<5hK+xTlrE(%Hrp!(j+@w2i!ZOP5F0E~qc?KGJCz+GNh%Cl`1T)n=l6U0313#l{2HfmcfljVPzu8Tc6oiN#!5&N$@&f8q9(9V96^KEt5kLJSIHNg88qHGM6mE9QQO|^DG0eba6G@?BVTq-8m&QgS`3|*YrB<fGchuVQ9FX@>QXALGjp{Vt?7wZ539|)W&PHXj?nqxx)h#N6($HZ#iFVJN>uF!o5B39L;f{MI1+A^#4diNq7}<PY^UP8jK2(ID*44cI)B-nPsgX1UMY|TPN9G8Ms_9KG*hhMA&b)}gv9z(dZ)iKv%8Wy*z%vefCN|KCqoX8zAeey?781g`l)gPp@IzRf#QlSycD9Zw4XG6C78!?U055g>ezBUO1*A!EqWH#}7C3qp*gsJ2j@h!&W~G1|_(!lCTEkGvy|ac*kr*sb{YCm2<OYZRNP`;aTP%O&^*Vr6$-b{~hK@NJtbFQD=e3WSVC&q8rfs`+Tgh4%3PnTGo;9aFaUcWous#2dG@vRobb+drxw&K{GuwgHszkwS{^7WeGR7h8ED!T3QA1Uw5VcFcCI-4B8VLW>os-ED@3i707F)y1G_LOB(%c2AIkYjwA&CHe0e9(ogFg#dqk25yXlpRL&?h^hPem*lSf&`4BoF5~<!$8sDG%B-0$*^Ub?zx%mrTCBon{8!0fGKsxAc2-M$zgGOU@JT>0R}pjrQ_1yN5rf6w&_(GH7OUg8-PH;z)ap3i&)DH`f7?(aO@7iOsuqD<gYYorQF_dBs9(%5nlW$KsVHi$dj<lEncqt5Rru6h=ow*ISE3cmp0AU=F-|AT-pB6(eMp$cT~%XnWQEm*8&5x^cO$t!g%%mkheXHe^IZ#;nW{8S8N~OP85q*2+x9pXj&8K`?t_dY{kSSim41Q;P)KX2a$a=yIixq7YnSBz)mPkzsIm;^kT2YVVW@Aam^!A|;%60*5Q!p9LlJ%7)pBiL`S-Pq_SLlfA4mrg~xV(VPRfSsr)lDT#h_b^9<HhujcPA|DHeu+UqvPD#W@dRWGU*=g>OquFWdCmiDJw6pT;w1~wmxGcvlyh0uA^zzYV_B9`n?A_wm8#;x&ZOKj?X1)d6n(E9g+ll(Los2(Lpm7E3ZvJe`MZf+n#*fZ~QJ{}Ql6(J6LOjX~Ya1+_43uaiOTuy)uLUW93RJin7J0&45)+NQQok90HPJS*i{S;Cpf3nPC9CxH9QN+1<ftHo_{OT2Cf{pH?M3$^KRTCXR5dy!UISC`J`CHET6wUn4Ld1$;GISc^9mc#BG+Ly=o)Ru!b7R@a5x-vX($B7kdbmKJasrkHJvv`Xu}9>j>2A<qy9r>1Mz=m14r>3)>5B@U}|95Zo<I+oixjL8L=5W7N`FM8OeZmMQeisW}yCf5bCC7CcenYHHezMnO|i8_5Nc;3qp}R0ByII0HtLmC-o@Hi|A09;%rEW4i6_86X3GgvNJ%61G|AKE~^3`wGcXBKae75LF0RH+s#RgamkzK^ROAO#Abwzx1HKDrd#gJgMcL>A$NFo3_T<sREv0KzkpyZfAT$6mJD4`dBT%-o&?faKrK`AQS%$j45hO<&f}l=!GY*$M5Qkr?*i>6MQ^SBV;%L%3$_4M*-IwP*iMWaXmI0a-VNmXuuLsLO;LZGq=T`CjGfE>_M?lsChb`x1BtssN~;sw<7O)63d6aHsf5-uzjyBz(g}Ma-V*A`2e&y$N}Ifkfq7wOK^IB%4l*6+J&MUQpYWoaK<E1%!rm(gKL{I5o3sv%rn&>oD@}-x)!Ry~n;?H>$$snBhh#e2G3zOZuE`FPGeTs6$S)sDX~oR&9$WX4(o(RhAScWp<`U4eBEDbj!#1o!Ulk9$g8X>U(V{`s*!L|9pt^+wX>bYedKC>857q*`v6f1A4~`p$f1dpDGxB_ZK;w<E$FQ8J1?57kp#G>Jrdan(h<OJzJnt($M)4{3IvdA?>v6SmCod^2Ufwg-fQVSrP%+5r4|M9S#yL#1rXLZ~BHs#hC@L9lT)oqjKaqvnB-_U@`7{c3Rg{@7FSRAiLE(!>xVFe1PqWmCGnM3O^Oe9g{V)HBo)nw6g@hsF$foiE^MbW`W)-<7L2SNd2BOVMnn<CO2W6-&()e-Y1Y=(o35CQt#HH}iQ*|Oc%@pfH^|^<8BBl-6P<;PA<ps%rg_<k0e(1l6BK}dLghGYK$2o2fE0JmY&>fTC0861Ao(qHcc0`GpHtD@*%J;4X2_1n3Tp@Jus=8pd2OS~8ds2WGteKe0Tg()Fra#DsN%*F_k#zq77d24-Nn>6vrO`D?4PWzH`VDJ$jrkSh@%T{mJ_M=L_{hsZYHpoO(6q9F3`_c>m<D~Q7XZ5Y0*{ILF)v5a)G=P!?B(8h&hUw4k7?3q+S;FNW$L}?rlCO4vTnX>cG#P_1xC$PFEc2Mu?-GA2-PsQ4#gxbNHe;bh^a9GBoF=(8)MKLFgA$p_8_OZQe%lpKxyh1pKkD_`BOOs0CT=94#{zRV!sCf27I11^2k=^7(&bg<xB9pr;sJA^z2E0k4BF<L~{jfeVP&`feTbl81IC?M~+F9l2|*&=N@=Qv2ZzrZzZLugB#h!qa~?9!gV_SER!o--W#>FE5|XmiB2wDlX?#^2v+Re@n$*m3Mdd$J#Y3=;NA#ZrC}w567+JQTAm8vy(#6=EGK4~BE0v{2QbH?22y2*m8+}Y#aJ{QYmO8-P)EnAAbx+a;0JQyi?fTH<QXLa*SR}+)1wlTp7qZH1H%Y?K@`jD#_%RDvje+G2N#Z-tFg3%KlTt;L%kY>0biO{EK<~V20zK8)q(P-JwOP(ze1(7`WS%^$~oO6>xt-jGxX9e&B_m|F<_C4-3FYi;^Mq8gQdAs2Oy<gDE*ztjgCIj{lt{dIMqEg8ZJJOP6+M2`<^dw@)mGRP+e-Qma6g)&mm>%WY!Nu$htgPo*3ArN|awGA5qHQiV>fvpjumZmbU2<Wrb$mpR`C7GUO#l>U&SB#hlD!f{AL2S`N`Nj>w<Ju%H*A)(&i6%o3j*x2ja*9ziU@s9Gk<!vVl}Qz}U0{U{^26N?qxq#O!XI=o^#$~SXeDcXv$y}+q{E-Su?n#Q9fes~Kk{HOA_JOq+;gi1H7qr!pkm#|)Xlw(YkpMA4Uh1+sb!0u~F|3IgF!6LSt6SnA(D2rjPGpws!X-R2j^B5RqhGjoHgh;JfWxWmIRnGL<esZ6WvPL&sVV6<ynGexbvy7v{ltWBW+Qq!E&~s(d)-i*}_7FYppL7=?ECG}Ym71v&EP6@)R~$rL52sme-7tmUG)rR;oFH;;*yhjaVcrG6+~X|&-(Xs7xfU``)*-Zd@s~UsU~f#dP-Oqrmf8L>I>3aP1GP9tf1?NcWSj-QSG}4;{&!-jpo5*uqD>%}lXZr9A-@v#Bagz)JbeKLVNV^5)uop5flVnMP&{qxr@Z6_%{V=|PD4BH=2Z}%_7Ipy(2>d4v;|1}OFX6x#bbO(%BHZLcSU}RIx~vNoB;bnM2QqEygAC*G~04^H5NNXfZaxsrsprMa4Yz@*g!rBj<1Qfvw9dfmSL0eRYd%(R={=S680mCD^qT6%N3m)Q)fvjxt!@YIt%@!FlavP_Pc_H@xX}?emkB419!DTp1-;+#9F1O0FagF{w9@~wxHg5)5q|-Pwfyr&WYRK{~FDv)tuab2i<-7U^UFu>K9LgndoZC0)Jp;yIN`-VT30IOL$Gu`&qZIq(8elDXr2;&1wI2F;j?7oFFj6)#(d$%b-etJLvXJP1ty{nPAZgE0=#}cq7WZb;JJ=rhQg*LJRhDvel=G%1J67$}b+M!lzlc&!Gre+%APA0E3)$s4(WJu=06T_C&NjIvKC@a^bZEk!!UjU)x$%f|W&|m|1cfIb=3uR?b_WI)49PSf7u>&f49&&nbkwK4F`#uf|EbUrv(o&B;Lp9i;}hB*Q5=FdT1~(o=QTHXe$qL3NJFQetKK=`7Nro*C#w=^25|B58Na%_4p8^H4Bg!GUJom#L>dnaLuKuC|S3H0yTq4(wrjZOP)}#>AEw3R>Xm<&1$%ye|vF?AqjrkpP8b1)5}GHxgHJ+rHiUeWJ_B^gwWT_z3=#h~i?dKvf*d8XNRbpKNN*+~20=Ju`X^1G2rCVSjB{`Hu=4$&?AbdU!+-dXlY#JysyHQvg9IX(lnVz<Mr%jJ4mGG!;lZ>`9C`TE*}lSlLZdx!CEaW3v}7lIT)hGYy5>&f||9Exatytr1`M_qKH6+ep>~3BO3*$C2r9orFKGTl5@a2nTMJLb6{+tHn#PUYU%YEAN1SLcUs{2-!>8Qv6u{tZ$-{wL`t$C7)(V3MmBd@4x|Whp`EY&zpHEjIA(G-V%XLvapd}|8;?~{CPyn_vQZ8(dJGHl!1eRGA)S9;-K_&yKrs`OpYw0kE2m)?xaZS5(9>P8z_cNIVS9^suH0TPjGwC_J0|jhzF{bk$q32isx88jZ$@_MStTtwbl`&R2@@_V^24JfaB7Nx2*a3^hzMfJD-PfLwG@$P{VLywH;YeGF49LV|pFd?CF*10-4T@kZFoPQ~C6(ndCPR|0ZKi=th0|dR1PtQcSu<Vj4zD^b!whH5FfK(U9HpScluPzFx90Ux}!RzaREEjC6o($%pBYeWE$A@))}Dku75Z{o&Tp(36`$SBK6l+#kN%jdT*B*y%P;s!zc(wxJTYxYT`_yT*ey0WD>w2PNRpJDq0eIODBpa(3)R%HnydB6JjmD;qJ5BA}=#4T|kB(@+eGcrogMrv|tZaMP{syjvw0GBiR@j-berpYH?EAywvBS#95ZY6l7mMl#z2EcSG?Ml)16HEIO&!%ll3G>26`W7v7nC~cpVT>KR+>BUt9=JrVgyaPe}7?=D75#6U*??(~@+xFddJ|(#;QUKqzkRy9x?+>lG1e)HsKe{dm!{}kmuTj_yf*$&1hIOhTKcHDD_^?GWXv58(vJe@+GB&!*QF)tKq4uOkzFNsc@>TcB>|oy++<^?dK5Nenq&Jh85|r$$88qg}=a~;ApQWn_e~f3b>|zcvBLjefNn|-OVje9Q8(1L&gkQNc{|AZbCVq*$-U-<jXcc1$brV}|Y>;?yCPd0&atAJ&f;#I>^}=(tQ33>sxRkcCSiU|{XCkBY?P_#Qz5KR~ZkRl!F-Ab{e@!do9EAz#9GU1-p~DmeA%AYsrdgoOj`+&fs#8W#{_FiyySWk<>opHnB83(dMgi4u`~i?Zfs{!1AE_L`r1Z~PmjaBZl*#UQs8naJC9V#OC~6r=qqLY~<x<d~Ch^BttNsoCnZ^qHxNQ#sW@6h#>>Y>{#0(8u<OeyJTHDB;gXQ#wktAD9q^an}x6~$G+j}@PHt3(GYC}7^2m)`X{aO>WjSn0OuIoZ5-RcT#Ecupi*m{(VCHjtnoI}|7=kKX<71k|hWOWs!n;n!Jbvv+|ncjBbVsOFT(k~B0uhC366*1pr8YKfMudBz6<9aM+{aqpZ{+tjU3rtwS$FLt369?{fj`$eMf#4oveiEkMFxqXHt%OD#TsWZvM4Af6Ae31ZENC*k1|Ds}-4mZdEj>m(>(G9@+WMQ&J}aw?$97RqOt!`i{5WNO=K@B8mpGz$&Gg4Oh|-iogeMOBWVNDORzx+!5fXoO6+&jlui>nSf+%oAXEY#EV>iHIu1k=`B#`){TJC~p@Vy51f?{S1yC1^xBYwB4%^DPb?Dskk5tHfB2htL%1t^sfHNKonii#eVO%DtyiE2wiUq;(!Ic>2fN(VM`!4Y92B3#OVUyo<v4`|fw9)~;90i1DA7_SnnnYI}EjQC&Sb#`~I>?&JWs#Df`orUGSPZa+m9v28Uo}hQnzjK5qCKYIwg#b&ko-&B^ZD!Gv7tmwIwh-gALZVf``~m~XOjIT7>RXr+h}iX6#;UxoCnBo~k61pOZPS`VA72kIV8dBXb6`?5+6_PEqP{suWkRAiVL}L^mnS>>4RKzDNkmAEB{<@xenoMn%jTII(cpu;WPzZ+s<0i&WI1pY687}pmQm?M)#799fL0|3W{pWfi|p?s`Z~%tx)-l22oa-a0|fCz#7y*TGX~T!Fw;?qq<sf>8|2XpY{;?g6_sdKQ*;E&E^Pw<eKuahQl8GBjje_f*Mq4DeZv7G@1&Jv#(|jlvd?`->e$CLHa_}YPax#N1@iw>HyuD$IQMk48^wt>JX2Ew;^XAqV|+z<VUZkuV*h*>z#<MA;Z2)mt5h+V<gx^`d7+VEVd61*f32>kL+%6mpG_$FO(39WZ<a7!+X&;nEDr%khx0iE#x!1%^m3nwC-YgWSO{hZb|Q1x1cOkd>P$V6$Ld%EZk2>f^MsV%r?HA8KD4&O$Ehzl<SivEDjoZzw6S5=A&LBfU=Zf*ARCE@GOJ%t5)60`OZko6hTo)$`DmQ20$<1%M}zx<(HwUfX3B+^SV}~KlpIF?*0Yy&=e~_8zsMH$w-^^@v}zP@CCY2t+yH)9b{k-ft441}!8KxJnkC%o?^O_?znrv+COq2S<&dR@%V(>FmVjrtcBIAEr_^t?Wvd!p`c)g}qE;lBt?%_pG@@z~c3z+W95Ps&WK;}^vGTFClKBEYu}VAz&9*%}GafW6*;h|PE0|cUFl|4Fg#TN-Q{4EbF}QB^QB7soRE<f@em%s3+*ih@uIIKiw!aT3PhB_{YShQ?OB@H+Bqm5Qt!f`w=^s$&Xs}xf)qy5KUzltpK2sWc^t#gaDikKgpOLQ*fv<l%!3-!&Ix5b&n_4%~<a1<4-ku`L1gOtM$7m6JHEk2~x|((^l~)yI&;8@J?rWTu2c5OMrxs~3t)E!kJkg$g&O!Ji$c7_zF@+e7k*1I9<Dr`v-n6>m-oE1xS3C@|3P@L_p_XQ1M1G_BYAD&)a*J8RZ4TiWyp)S3PN|QReH^zr&mE?Vh$1DFmnNck?tIH7j|%eb8yy=giwoNsd_#)0r4lbkyW_Qp$9J&Xl(6rV*5e04?;E<|i#=|o*Cm=&ta}{jH--j+u@{5tO0Rfr<6Yromax)Q3C5O_sBovqsX>b;{)ZGFXqxtlp1p4BO{1)rk~vJE<Y^^~f@mfcgs{L`j}Krktq3qMN(4C}67*BWh)SL@RA~t&moAT<NHR4ov=gP!ZdDh1y4w$R$_Fi~VVROfEle~~UD2d;K4=$AsZT8~4+r;3yS0GL+)(S$RFkl`Xu{AAD8}Y<JhWF|_^wkjE1@P7r-cJc8I+bRiGm<aC?ov9OmGb?*@~JvI`{=;@_ur;w0SW$$}Z3$wHHNGukyE;>hcGXkI)(a2s2{&<&jK2x`U$n-d5LzcW1tcnewQ$d1`J0*X&l4aGQp$d;nS%hej(caTW|^@-{Y0vX=ZsE~#6h?zbnoZ%EF<CsxY!BLg9-0aLm$#)~&lJ~~sBa?0eNAZIU%kvpH^Ql2luAGO0omg=r)qfr_@$Cu&IP!-sck7k&2&*pMc<<Us0AA#n}DBnYGQ_`Z%$SKI+GkpujO0q`j&e*d^c>7_Zm>`6ydm0`{AHKDPArhqVthq8K2-CbGL~qD6)A*E&z!7LL+foG(vR>gzg}~_4^2i{4Bisd=+oT9!Lpzw^Q7sK(Qfz^$%x8YXMR-d=ASqI+ri}T7_D3O2GK_QSD(Gp|Y>N;LGZk4^2Z=zAhp<8;GGU+#u;T=$hWr+}N%@tJ&;+D$hBW==2qiPYPjvoN9XgQ3uP%hWLsXX<yI{Z;;6PSsen9LfEAEW3k7g(WccxooiBmRF2@eFz86Z#J%a_=}dq1FnQaAY3k@;Bi>XgK-RClw%xJ^EM@kEOg2laLh@q_X?UI0RhNKe|0Z>DIy*y|(B?6>}0GJKLG##TTkM%`Qv{s&JYo*=5by>dBagF9je?oqR`-kG$1;hDLJuv5yy64y!wEL8}BzXJK-IU^r$@E>$N0<hmPd3H@@kg(LN`3W#oZmd2;w$X08SBfwK*&D%AclnJFQJ;<wsG*f`326aYM__J!dNW*S%HEb3`$R&i@mtGybnTpDBuzWWYFYHK1aY2sw!EGl?IWr)Kfr@FFAebF*%^*1!i1~A9okoD0_(6YT9nXMzEZ)(S;yfVYpUsCpEI%lH2A$STsDx~+LdMr_-0ol{r!X$150Nl#mI+ja{|<a$>x6F^06gcH94*t?9$?qmQ7@`2Trd~9+UByUcqY5nb;f-VLo>~2B0yUvecCnxylH`4ZvV9FA$OL*b2C%)-LTV3G-PX>4%g%XU2jRN;GBqbAgyhdOA{}s}AN$*|kMZnMSvlC+=^{{i>CGeO}r(zY;GL9-=-aR{0?jM)QgfPB-|x)w92tDSsR|ph7Cyzb-N}nO6MGhDKF-&M(8UBJaumfR7%bIK$e<t3XW2Pbw-JW@PdlApU|KMel7hqv&+z0i|7aZUiz%(Lo*Q5yPTLMW{yWMXIR&yd_NPRBv=H!78EF`gKqkNMyPrLeNLFm3ca6rj0s|_2C_(GT*iYy?@JhqnLAn1+fN5l3&@@p-NyYX87=}Zt<w3nB(r}$(1Q`+B%U=S|bwyjXO21Q2kVCy{5N({=qMf@{_E0_NY@Tm^ca?GxSi-A^Wl924CA|R*75yey3Za7w>XRHU2yAU+AFDh?4s&YAzFN2*NNji^3EipE#CBH!bTa6tJYAy3(*xa?&Cy(4y`6K>Ukc9RQ~4A-aOXtt2pyii<!<5cDd&>`~zp>g_UV4;95`AU{u=H%a_do^~DH*O0IE1ULpmJ!0FIwCxaco^kc$yUZE1L*!<H3*(hs$fz4%5okXS9}Y%g>q3^VzIl}jh@m6_OQ@~#@st9J`k7ej)K3krPAh?mQ8!m-Ir#xY@q-JG?UsmYT!ff!vDdy`wwlt@GIwe{smV~H&DI-Z2U<<2Ee57E7SVi*AvB(|jglS6+5#7-z}=9<odTCwo!GaQ%i-9iSZtX6A?>_`Lq<OHA5{m3NqZfBz27B*^rrhc<-;=}>AOAZvlgmmes_Y#sEbsRtRx5{u`CYq!Db1rpt`8e%Q*FR$iqj-FRWU!=AZ)^Q-2_Xm)E#6>B|R;_NTOv#sEpXJ#tXJ@p;QC!TWq5E$DPGD2REj0WMZURYkSLoOkwG@Ot7)>2U-2JRZEAiGOMM!2isC<%B-iS|UD{YvB7e#53KtTna{!nc`XcDmC0b`T1@3GGiv)>E_>=l*fJMHPPS;)@{Op6HIGN5!|1&n|%ijEd<*}dSMSvhBpWk8IKYkEV-Usg*9UpBCgvQas;Z+wp<XxA0?laY&Ip;`^Qo31juPE9Y==HJ}_|okJ$E@M$%zc_Tp7a%Zx^>tk9U+XE_7YL4`?Vl}Aq5m~txyUh2_Zd$SK4Wb=jtDHlwjkbOxAIypx<<6yQ&$Cq}C8O>E4XEgzBCaC#dFPkJoV~NN!nxvgMl>_&I+J<0BI~A*476?&M3b+>1j2z`88bBI)#}w*g9GTrvL&y4qa$b|k%jgb~BIa2-7K%jB0IL-(S#o9QA&wg2s&Btz7~dUbm2ZJuGI*M;OnV`xw+aB<5z^U;2F(><v{cu<G%N7?shiM#(yX)+(EOj4W;N^97`_w1`lyTW&E&6B1?JTs%+iEjnRQl&c75x}_sdAqs<cMfM?a-X(y9gMT_we+uM%*X5Vpb^Q*k(_vLezLJYxSkB~>vp^v^5Hgd8gp+B65QEAnW8UC|Mu7m^l7ydJQ*v|q!K<k@EN#{s*-QOp{BmU;1fFq-lvTm4x15h5Y5T2-g~HA!O2_WEyhf1X?+ghK~xs6HN5XH*SX1AH4!h#8T9Q^VK%)n*$zEHJzvVuvMe++u*;c8gia0PL84O-nG)F`rDUS%{AL;~1sNJPg!?*p}aUV)U2niV};2X8RJo4={M|qp$Ms_Df;Z(wpKR4~4f3_05kYB>WzCr-zNM5uf@^-->j5D;q7Ai3or73t@qCH_OWMGoq;7&n^>rznQH^q1K%l-9rt9DgBM9GuwY!?+bOma!1fMqoKb)RHE!Rf^E$n`a>BWJEq{QT-$=kqY3(E1`Y7~?=cp5I8brj8X*gt%;~S!XDZo|uF+OqT-rnnMi&DR$!iMom$jL>_fx^3f$Bk3vKUQQutDY>G-xE1lq*Q3v@TdqZpkf-j**R>|Jw{ans0>HQ83ud(oK0wHToFDK;b2qvC-6fZF{Z<rvd%Un<|q#V5Q|L+7Wa9ix}!Bv3qGDjGso;qmjwp#!?fKE$rP?4dIx+j~M@g*r!!LBBNVpFSrEgnaocL&F84N=k)R0o^W+$8zX`j%OjzcP&vOVG6jooZ4N#fy*($<4sJmHVSA~UtHgVw?3^6)pr8W^f=2~>SG|!HE1aQ0PyF0wrg^MC$X}v*eTiUTv~fkOhDuoPYc|bP3rU5JW4yBz=dRH?qsjSg?oMyHu`;~l)UUd-Aw^%N<#irb%DRR1(f1kk?Mc4z)5PBu+c$~nQ<X8$c?z1G@!HVeTEOom{pSmNBplH?ek@)sj#|(d$iNB;V5HDUY@ETY-os)(6(8ZaF7A^0eEQOzVdIe1f+Vt>URr^w3k9m=wzJ2Z4Z@yu&l(dp6KU5|f(t?%Q~<gs)19~fdhRN))}@&TH%=e1Yp*l>ib{os=rydNb%$S{VQ*?~E0nMTv{<G_nlJnLO}mU_{taVc{oi7m%)tJH%-U%)Mqxc*fey%LMqV-mLDNWRIpkr=1_lRNL*eFlYwT{{rs_Xf|KI*Mbf#1#%ox{>zg#n<48bg-P~uY4*evXZ0(M$(PlV2$W86c$0k(ve-W_nHGN}%Uxs(i_Jcc%6>0c!AmZ*+S^u6--nV7+Y+l5oWoH`~D%L*unh*b1!kr0Vd6jM}9tVAOyZ5P^%XsATW!Xn|zm6~?L{kp3z<_IQ2FF1_C-VET{+ZjvEze1~kyXYyLp3%>eUfm=;H~xsF+qzXnbLVr=&bKo-6Gl;xzjO)*<MrCUycU@341!_5Cvj>ZDqFzImAsL0K-Lr$R3Y2r_*XvHQ%0xeDN1QvU@ihXNsW)5ae~4uqE^Qkbf>WOIhpcvy*xT%|3#&i=Bv)&VUdH5ul&@N7dg!vMtnF=)(wEuaMByH%j8Sb$2hx;*TksSu`$2sN)vznG7rMzsK8@bF~5N+2$I)pdlUy+uj4GBl}KJF1r+rSd9!4kN(lxl&&r0XKujJGU=NaAM5-5heEYB%oM|QUh0&;vkd{Ci1<ZmcEZ(Txaisr&lB62e=TS=40$9g_k}e=k>XtyJ%i>XBk601OXS+3^RsJR)q-C9Vl@Yx!mRgK9jme+oYOtJQZEen`6EYlKKA?D@%>A9oTwN}U=*m%mT}61nMFeo~<IjCD8bcGaSqT<Ay@m3lw%ECZJdk|2nc1^MRY=RMtX?jK5X)QTxJ1l}DbAE7Sz(Qjry5AC^>q^FjzAY{AGzKnCiDh3LE)h^sf#{WH%n7UcMjtT>8g@GGW>`Iuf+ycTx3FDvVDFKZeI!xZpj3e!sr5@gix8j1d&gSgC<)3VuwiokPvPN91BY`155dUC7$#OQ0L%K(5}Txv*XGPecZNSLBR`buZ{miK<$TCxJ~sD`eCDreh@}Y;xWHW@-N6x1rtAt9|u!10)si}ZKSd+?oU0l(O%(OR5{$2_c>tE2LaQqZ`WcF&bF$E&@j%Ut8?3LMCoin93IAr+OAK8SY$i0)U66(xYj)DzW#Q_6HKZBeOz+6wJNEs#dQj>AF8uf6nr0|%lRFU5=%gV!y1Nyp+2O+xA14)CXXG~F1b|pi<hK`xsT5z0QN#!In3ap-svaRHTJA#)BCK4Pcy`sXPk}p?h9pCYEm2tH7%`oRa%eb*HE`3ez;R`Xc!E1qe&#Yxu;2H#}>0|a}{+hX8OJ5EUf^AaQn76f1=DN0pED&#WX)u{#I)(F@9pL3Q_yvh(j*5a(vxUfhJErtTV=o8M5S%q@G2a(p?MmA5WC<+Px<WEuN=>r@<SWjb#<6PKg<SZNuY(TOncrkCL(u+S?!`VD%nE;pR89s>mC;_HoK>Tk--;D;JS7oh+NLOrjv*U2p0hmcotfa(tNNk-h}aA|&BIZ31lheYDwS#jve!mwYojrHZ%UNXAJ4RhZ4`-E(o9e12lPCC?|kPUu2|;KFhO`XNnas^h8v2@0_WF{I-?_Cy#%K`Bo_BdRU5`KNLT&cYcbF@(Aunjs{FZ@cAmgLok?pn+WwOVeSMg66yn*(J`U55K~#sF^iuf|-`h=<-70v`5Wd2(7jxJD_4C{{6SgPG*^t7wv-(4j;jmVCKZU1?66PoTM0CpA@}U_63QgW<1LB9dwBGMH)Qnjp86TD~yo<i6BhwcJ9yNaaS)3rzBn@P_6rGED6w^N5#P~?~|+!_+J3mq^ZH1496*bXVE6Mw;CLd!=S1pOm(m0ZC~LcD`ulm=jyJvtcbM1LX0FfOh2g%)nPZ2fIEPMM|S%+2@i8`n?QCcEtXjN<b-%|-3cK{G(k!>&Q251k1|<4RoEku?1jEwY-+%hXkaEkRD)e>#WYJoM#|O#FqCyADyGXj0nn<U!Oo#3zOk}Td`th}gV2-8YgTPYaW+wonXE-Szp6EpLt%#j>W+N;sQji}=4|9JQ<A6gD#l}<9rl(ID2@OuKX%&6c&@hV=(kdHuu+`rszzOf`3880?n$9sJmX8K9Sr^{tEtETrSTy10kHGLDkT9>czhaihkIy#)BesJmi~g&*JhL4TpPV(g|9h~UdKj?{_!PfKU-IZBShNU^3>R5KC)JC9u5L&D_9DO5m~`XgrmrU>1Po(C_Kwcq$q<SA=Rh{aoahLeHv3Ye2kORN-KSa(Uq)%I7+`euw$|c^h;yurIR4F%`>YjWp{c{S4BA<pTwb4&@eu*FU2E5CGT_Vn_i&!GN)Fk09QdXbq5l|d+a;@jXaRRpe=~3<QXyfZYA=M_H}BSbC6$K6KfO9TB{p`mo$xBz+i~t9QM8rj#hro<o2V1Ms;!fsUK`qnut(_LQ-1M`#NsvvdkKn2D5Q#RRisn&M%=GT7l|7>4%eL%+Wz64S;KdYIR`DY}0Fh;lb&eoddDAMp9D~ioGE>awBX0y8FTzek%t_hYj2o^<m9ZLs>C2)P<!y@xo|V$E{b$nN|F)YiT-Q>SGR5Y6fb9IQY@-cGfA|z)W(Jx0o-Lk&2GrdmH(SSAw{<Zb<`Sdh(i_Ik&jMxnHj))>RUv3OpTxOQc#Gac^BN=WKZe!&DBs8P}f?NQso`6vAIDF$c2Y8MBfMPTvPMTizr<C{eBYz~G!x=oZ09-yuvS$j=~;9%;Vtx%*`x@SqnJ(L4brld<e4#rU{gF7+FUkO<0o2j!{3#jPRUEF;c>-Z7q%<x_38Mw;;Rm*UxqZhcX3Cbu)0I!dtbgc4c^S!`5pkKthWVZA~EwK-}H699->B({#4cdt)2Jh*uvW9(vGp1Z3wrO!2rNRtyO!9}{ZH3mqzh<wTajy`ne7@G{r|H8Fu;`^EmOK{g^pdBYXvXk}6_{^K}g#r%y(`0B!Uuq<}6R(PtFE#>A>?aZM$Vkj*L!Vvun+_{GBV|ZFE&;uS21-vBm5gyl+(aWZFwZVdQ@{k_YVQMdN9xZmT8MF;`k#m`ZVzMz3hSZ9v<4|WM+-DKv%A*cxeVoTB{Pv`&rD<vuTc(ofvrWOMq$I=lpw=%McHUkP7Y$#jd4Hw<v!x!McktP2O!p1JT-CD22b^ngqf^~mK(SS(rqz9LK8*tnj6@K<FU^G|F~!!@(hA$`{vk1?j50>(BS`U0d~+J;?>wgcJ!7s^E2CLPN4sR2&6(<iYgi7KCAZCNExe*EOIeUXNcK3gPod@N<?rU?FmSLf>~nT;}C)HTH4dFDb#erXHwAK5OZcPfEs%EG>Vzg06tV5Zz%LLKrEB{R^L!^Qv7@bwzfnnHmRoopa|DQndA#Nl}>(C?>{wQ%McjrV92+!hX}Ewm<nWseX8$_<6PbG()UT+b|6-k!m>&HxdJVCNP3Y#0oXC`ZbKA&feI@aV;EViywquYU;v_VRG0Eo6X&;&E^+~0xX(e9ghZy%8ed->?3nNGd^6$+tUfD9yJLNzr$mf~{y_*P4)B6^94{Zj-8UTg5}exxMBRC5m*<A+P`3zUKX8MyK(IBabedgOWSLAy?+|3c3lamZB~b>)U=Hn7k;YNLfg?iLba2xyDHdcgW<3-PI$0sFjlzK7j9rJnhxd{q1#<;gb4~`I2mP7ABa5CzTjNqn1Xn1OAeoUySiR}F=ves&JOh*|dWSAScn5ADF!sgArLs!pSmn51d8xqoS)B<HFv0YVlEy3Pm?`A=d-*O!o;?a%l_v}(^z%YOSPp5z&oMHB%$Lz$wkEQ}4(Y>G6*#1{gvaRU>M?XdJ=mK4g8RYdkD1BOE>3E*=Ca-&?S*_cF=q}NMF@q3K{^ocfJg?&)zC@F%ROMtf`0<?7M-Nj#A4W!M>RpDSkd1y6<3pWs9h91^I~exCzj_tH2ILMS8W+13*-I&SP)K)t8g-UKvT=*^397-zvrXVK4HgHeyg;w?yE<#BDw)&iB$xk36HaaS_y`YcrR;Ao%hG@Fo&r?-$gm8utmHe2t5e-I+^=t9jvpRu)qkh|Gw!S+flb*hPZov-=Mw0;J`U}5vw_|)Np$KaD8yzllV%l-!IfM;r}qg2c&E@j0W#f5a%rT<*iwtBra~YUx8Bxq{hNWD5DhE&|iXc6b37URY2$?S}PSCoB<BEt+d8%k6s4N1%$xwSvJURX9t+cp}R%!vAY_BcGn$jRVSkclFJ!lxddES0NmN2X(oupjei;<+bGXEcoDFS-%$L!$F}Pj77^NK(Db24bD6z`bK}a*l0q4cQ;``r;szq2=3WcQXt<Nkx&rW2butd3rM(1bL<VIU3#a2O{-LaKQp3cc(!dc0e_mJso#UA76EOABb(mh~4M03H+IPu$3gzI?O&YTySV$KX77KY&f9yJo$horq{Xs_~_}+v6o8VN&v#T`!ZyKfgS0Zm=1hpi7!$zsNuZk{#55?3^iBw}!S(~{-l9R<ll$u)nE{2Oj>c_0B3to#dTU^wKjXiddqDy^w5{VKa@uFO)%WYV13WC^#AY=@$!)(K+<_e}s-CFr&;2*$^YBbR~MVZcQmmZek-1U>D>?}{7%vmLsE8LIH@4J`ifIw&q9B_aE_p-2AN=Avr;xg-ut4d!`RM4_THUxCcl?^|n##ZwS5Z7ym<iOw|_#yp)*DxLWLEm<QxHp$g!5(<h#zPs7)1VJk7OctN%V%jaWw@X=;1HmLOg1!NQJI+o7%Q)Ia~>TeRTtyBNYQnzdy^nVE!mH2cADLcQ3AR8naYAj;KCqUvA%DB1UNqsh@ln4Yni|AE5t#9!5004f6||O2f*37jsehP^bmCHOIHL<49(elRiv3^r4R95hKIqktqkgyU99|)C;@etY152(98~@46&r5r{9I&~5~>RVwI>Y$#V^KuSJ)qgiK)ZPgQ!#n9@DRTZ6f!{rG_jtX=F+IsB+NL5ay08L^RUTqOJ@en`fbPJB$Uc)F>`Sdej6o*SD1KhzM-hP(Sx;8<|zC0`cZbp354-fOBc+SO>vhzK$4}G61<ktAS6){<OqH)s))>z$O==7B`uYxQcxsWnkOV2G=ob-^URH_oe**9}Gl6$H-xxD>pH(cgx0HcW6JaVI5Q06Ved<N^7?Y;ry<+`cbOQ#ZF12LERy{v0ut8^7z;!FYE-BbbFXc>&6NVqzZxxv0x{a1Fr%iLns+w$er6qqdvKkOh35_mf0tN!J;K8Gd7IObl{MGRaIab7_drTO`%LcPYBY{JL>O)cF{R2DTI(b;?>Gs=KD8h2_#ZlJ0GzN)f8notgA4IZ~_j&18;?bC&rTvcE61omMwP+9s)$M$~}dO;VHiDiFe{b7WGn3{dL+zLkh8bCI9$^kacr?CctZK@gYL}jg;I;j5RbFkB>$>X4ryh?)am~=^s4;5`<j*RYhRDknU$`LW!B6&yo%U#JPeLFPNa2EgN{i?IolF*;=e*2LDKU9KGk-<Pt=ls%wyyg-$FY9u%`v)?z}@Pg1~*dh)O?r_c)lB0gDCbWGbKa04SI>q5~o&N{*!b`~$>%D_HFZyxx4m_Q5@3r-*_YdK2M=wQ=t1KlNrwlYL^t&Ah8CkpNX_#^o@km>?}B5aFgOpsAI6{Ci8c44VfE|27SJuIY((OpB&%Hp)fhYsKbJpz$DcMm2rDy@gWlPxt8=^{fSwHulcWFh>6p0~vx^FdOmL0;ssHYLV$>Rw7%f9K(O8$617$4k5m%}iNjB$Qz;5T(>mlnZQaio)4XX+s$k+|DlQhMf}p7tR?DjENg%Y*(H$<)hYZw4=KPmwz1wdR5gH4iea;zxh9z5LHsc81j)KEz#P@+grFHl&Yt)qWntDvzJ(*Nf)k-Iahk>QiR7-H&^If1o%t5g>&E_Hwwcx#kO>blq2u6hGc}nxa>9%d{D8sD>6ASgF&>ZwGWY!Il8k&49$z2c>-Kifp*TEFo`KBxdIo4zmeQJ9Wf}>ah$j*bOb}GY@YwjHmT5Is!(s%Hp7wW6?&k_mFWG0i1geYN*;}?QR_zjxtEs1NbKv&jMOzE4$bGY>`^I#^S)9Hrtboh*Zjb?hhXVUtrnI)>n0~-<M2T=4mf?@fjU9uqY}B8c~m+w06oz60|md>EW!{52kn8ecPz|Qn5Fpw2-mB_f4NZ0RR3*|$@N@9qND6XYm*#1YN(fHiV)}c4hNSciCW5V#)q#&95kvwF)EXcXT>Y*m+3G4JLNz!u*YyZi2cUM!pj$o2RnAGUTiiOgAm0LUeQ2sg6aqznQTbx^l6MMh!DZOvb&m9Yk}_i#jasGZH_p})v|wD$Xh}V^RbkB!c@rTA-uIMHc9*UVI-M3Yw9XAk|cN*-+a+WHL&is6kku+9c#%>&@%Zx`jfA<B9U^_;9lv)gH2hVYxIP7T{^4ueg-DxQkr(VT^|CT6953NVWui~pJIO6n6}O?X6<pi2k<tgtXj`qH5kijpP0y>5&EeG(qRLzO%HwsTPlIY!br>m!z_ZyfnToP)Mstg7EX8(?pLysyG0hres5AB>NG~|dQn9{x@si&KafN0MYE5uT82QF4vXh5tbs_TI7W;H4s}uNm#sq#puuqWf%#=!8tXD_HA89DhN0qs<6QxFP6#|1_~sUCcc^^ZZIu&gQD*`64a!y+k>gLNk4u*yq~yIHt`Du*6w7E(DD3t6kj@69I&Ec$HY&2JVP|&*`Dfwb{N0ewp|Ci(bg3HL>ghoH6(MujNv;yv3WJz0o4l{u`%oMk_4mQR6k`=l*4W6vxkhk#%4QoJ3?L*#pZqhSOa%#JN#uVo6Nl?V$v4bu40q8c2Dz5rb$e9iehCqaFpUgx7#ED;YVn@ZN9K=ThevHA0Y%yJu}I%Lc-#V}V~<UVvE=+Ew=oFLXaQiYYHkHC0t!cnYua+?CRFdPOk9GvM{ncOdD`uz6~uHqYvI}=B%8un<)(`+u78q%)_+0N&JP+Ra?j1Lq<QEH1~7;<y{0#7boibD^!K03J?-cCHfldpnpazE;6@1xKdGIvRPSX%uJhjw>}mv=QSLYl{Xv7q1Ot_#1RoazmTlo4%@_CURV6HjO<rW7)m~HAkp7g%oEOF4nJ^_Cl$5l&4WCLW1EK3?M@*UYCZ3>eWNX79nw;Lv`Cm5p_^%p!OZcx)Gx_49yLWYn8P-K_?lcw)LN3q(d6Je1M3~ef2zL<<NCIGUCIC)(1}u}_6gGns#x_AQ#CL^OygVERr94@rwFW)eT7xECX#1?!TVd3H+<(ByZl((dzkkU57bN{Z_k-bi0&RJ42seQYX?luf0|(4bAes5waN$UNA0yBPX)B&!N)O?l4QAM6X4d8=RtT4MY7L8_44B(83kxWFllE7C;g$0!<Yo-#Q;vEtls7BbAts*qkNsVgf(iKa(23)X0}p9wu4Bn*AhS3zq}Dulxsa}jA9uMy#2<{&OSmJoN|Fg}BYeA(M=)@1X6^@&OjjUlXsu86FOJ(8<8Weg34a{Hyi}sRlhVagqo^tRujSRiuDpFC^^FqVK(0MA1*??=sQ|6=Av!<|#6g%VOw~K;%)J$9vnVufN`EY&m>(fwU=QdN0wya5n?L~rX=Ctvg)L$GS?H!PKsuM3XZgG`-%XYDArnb63)S(C7IG+N9%zkRxD|>5rY7uZvi4K5Wf|$u1R347P0A!P=P|FV-TO{5V~t_8VG1&7Qa%EazVG`SS3MMw%T^BUUS#$jpq^kZ#Ri&m9ujeR0pppx)kLJIgA)z3($g>x8*WYOHzY!oU)bGE$W};s-8pa9l5}YzsV|Da)%7N~!vT3FsU>)H;W$ElJm?|@?99M~jo^SEm1KNRCKgtwO)VHKnSuOBFY5p#)ZO#qrvOn_goUE^POWz<_2l^bsve91%^2VH4X>IX&j`#Z*(1bw8;khho2L&xXzXYW!C_%VnFtRmqrsmqfuyvU!Y14uBi>=g{jsAk^@j!N&L9&)!HDLUc6e@vdWX7ihP6!QJXOZ@Juvv^k!9<Mim%4OX%T$G(&*1D(fA}cggDFU7-O&40!emWY%~VG->npVS6xuZSOB4eHN+Op&Yyq{;V`g~^X9!|zOyf#SjMpF)kalRZ`oM0M!TJpX5k?7#7ts0Rye7y&N9WeP6t^F##3ahQCXL<UMuoDY%yPP9GIEzJ!+>IAofU6z{~Nk+jh1JKTIl@SHI$l8*X<y%TrSiO|+4sNJ(jMU*z8P5!>i4X@Udd+``7}-6=j5tV6Rias#7>`i%zgp<X4AP5yMyuyolBS_0b7+`~c0KXY7$1J22^S51_z*j|A4fSEpoO;c0W8Yy6Nt4Y>_KSb(YYp`9>HG0KyDUK+B_2P}>d(i@Q)g*?_?P=W~rqUAuTgxSyO2%i_fhDL_JIh&zuNG>bVh_(KV8cMKR!VExVXChm5tf5odYbYq7|Kic%FNCFgqi(;sDacu7^=+%Ap!{^JYwIcnx)wzDt%zxgW^@G|4BU2wGxoR^<QB^cu!@Jo^%_Y)>(rUxeu+<M-yEcWEFA?xPCWXV3ka`e%dP|p)yFtks*8(5^_^T_y_|Kr23c_{PwBz9|hiUa$S1i3DylRWT^}zz2O4%h|Z9Ovs0mqAJWF8QhUMf@Uv=EHOP(i6<(YS7gg=W4E?AgIM=?NQFoV+%ACJ(<Y*VZmOJ>fmhaqEUl1r%nHXC)bA`MC?WEIyB`Ey$lBhHZc}%VAO_8?uZ#?BnxH4i3-O0DCH7b-3JK>JH_h$X@eXTJ4J<B*ug)qhjf~ivcPBP6>SR~{`m$LPH1JFBj$ImDtYD9RS7wKqzH3jQd{y;u2*)bbWVLBVDej$<qC|LWLqR3Ukj_e_R4Ccjv6c`(?Gu*OB><T<LMvX9!?6v&`0G>T;!c0tGk_@_UraFj89({{1?80F`KyeSc_x$qM74#flt`oC-cd--h82a^>(Bf2pUHkq7;)h?HSMP{2o;1HDdfiJSQL~9I2;21cf_N@KT0;CW22{6*1J*XstE<JEE07t0$By+{Nta1fV*1|M^{Mb19+4-yO0!F^1RjyNPKbc}9cKTnjQP9wO+q%k--)N_zVlc;W=Nx1oJ{u@+DF#c9!(|F>VQoO0{Tn>%W{eckDkbuv{JiQwr|L)?$TF?)MI1{uH67S{W<c$8*&p^e+<e`JnNIwu|jJ8v{o6zU~5$fbsCupjTOvntMe&E)>YH1iGuL%#OKPZ)SvO}P=0BV{;5N}m(fjTX=T}MSORyU7>{A_aHYG-+nQj^&^2)L?^hULR|w9W<yNyhnV|-C^M*rOkjobk^HP8O(FvUF$EWm|fhjfAp$f#Pcc=&3>QcJp%Y$47(!K2_qyL{mo_491?N^-_1hZt*l-jRm;NDS=l09YsH<wUamj2SisWAH$dv?JzX#8204==7hALan3TyAii<s&sUUY<z9|AeR3@}mz{fXn=uU&gwSPwJ1trSNu}P(fT7Q{R<P)X4{4Nj2c{1vhQTqi`g(7TvrS<(~G%^ual_kjkD9FEXJ5E4U=*nBn?X27EBr5j99`SRiHk<(nImM7u2YeAvAvv<eOmV_w1~7`WF#E(K{NpP@CM=rUDnHPGarUVUQSn)^az;$SJe&?ZwY)%Gbw*bA$~2{!$z7*H+uFbo$*4$j<&2Sc8be_8kiG3XDia;ImFNwFjt5Hq0F7F&E!F54hNF1#aONjO`j6z<7YqI%hmu0J^xSaDlHK&aTaRR8k3Hy|zS&S96N*2Mo47|}~4;>rO$)kA7*-Gh)$71aGW*HzuG{;&Kvo#}QGF(x&P)lFtr%0Q}WrKO?RQIl6e|5mD8LegA?QL6`hYt><r;ThNCC>Bd3xcJ>-fWK3f=QT<xt8=YV=_>WMtRhGXg=su41yK{j7TLF5FM*%rT-pf2;ATveQ~7F3plkE7MG~!5b$ShCI^IzuRc(~cf01|7;ysgSiK4@4{GLS6Oht=vOi?^5qAkN&Qx-}@Oe);smtM*p`mB5;)QV4ErA^Ya-?x?+2-Qz|cZ?9<c)}>AgDONEJ=WN{;b!rl>6Q-x`h{tiQ|fo3`qW0R2wfCB3Ym*%xK8*DcVv{1FmB}4WvFyKd}KqVR9TG16MM<Tz%6O9Q#)_DC~r|25}U9#Zl4#bhVL8E6&OR_Kl3UA)14x9!0+TkC<IWm*M@k2J{0akL?R>+8LZ0w+c_9vRO1S=&q14Wj6<s>)|ou-n-Z+xrpRC(p1b-i<Jbq%cGC#?@++vA=u%Ar?QH-dh>k2qk^vPkimHbtHr=U2RG{(k9%Wfagedpi>erO5CKS82FxKNC3e%qnoqq!rThn=vj5j17J37{{eK3-iZ=7B5R2BUh1pnMD(ckL}l`xVy{=1DFxOA08l=z}$AB?pzj9PL0)eD<2QwPF}Ifk}&t-*V9Se0MZFi<fgU<fl4<cqfc_I1y1IEq~F7*K?N`x}HM5@9R&{S$KwFu37G%VF0IhCkZI<Ciy3RRR!hTem~g2$_lsZ|@q@Etn_OOjSteZJ@geWA*%N9^f4w1f+4EiiC!Qw`eXs_cn=r3Z`dEWoOLf3ot8xcc-WzTAHjv7@G4s!a(BD>m{&Y)LJgzGGblWWD9fT1@L)r0~%ObmI&WV(t15$3^0+1x=`4#6C3ho<cRVXRGIA>6Y74`z{Vn|ARiM=N6amMunyHmCe6KRrQnX{Kg^@=^zIXc)6EeM;vXpqmaZDf$PRffPom};L+S;Dt<eFG&gNG9*a9L8B)pXRKG_I{<WJ*t+UUML>!!3eBFJPYplju6cS?G{mMTpM;R%C_1c|xupHV2KZ=^c%aijCHcyvWMKDu%=P>OI`8c~k6fCZBZGrhRh?sGiG-?m>Ur9VNKjFk)Vp$`~!m!@T=mX8@whwa8p;{iSW@K=I0=XM)nUryptYw1|YM{s9GTn;zC4t;a75R}j-ce7%J==?FM3#KB1*t8C|`~<5DxdQR5ThJY?qI?eT-u>ERko+lFv*!)@-Nf3|knak!tDoUMej(3PP-)!63VcxW|7pe{o$=>u#MT^eFcEk8;8p&aH_fEke>q4Wradv{A>?q;znKGc-tm3%;*eRXDxtRzc;MW*e6@d)^P^8utANhC@pu}E*ZGF!pn^)eXTf8{3H6AzX~OcT>5a%Jq8_BQkoEFuVNDXaL)F1fQmU|WZ7;mbJfud*A7MfRCGo-?U?etK3U-&kf<YgwU&@LNu7<E6NFW8uG$A44o-d&AYpoplGPtAyHW1F0Pq1qh(=2wYyO36|1ukH3qHJ3AaUrV@Je#(X1=lxtTQ{jtDhz_SlGgk^%AmUXj3;|M7}*>5h&<s0#e%9jzZa3c-PJ0D?2T4s2G@lW;=rMX%~jxw+2*Y^!e)R(Boa^thR7lSS=TanFw7T%7W5eg03mT!Re|t;-Qe#ne)>Z1zhX_s;MB-YU-TWv@|;Nxmyo&Oa3k!MK5-Nh5X*cF9;@_2n3R<{*g3-YtxUS5vrsVe=RPkHNs+;JmS?aB7K44eAh#63pQ8n8W51N7uso-7J>Hgc!|1=7hqJ)g+Wolny>ffAmzm7`ms)B_5oiQAbUk(HE2A39N=AOO_%DJQ3*!Zy#Hy*<QSC-6DcjH%YQ7sjpdP&RwbLv!Tn7=66!;~`KXxDP+wjuAxX1}L@`ALtbsw~i<Mm(|hYCABZ~r!BgfD`g?I2H?y9=%!E3==Us<8ciC>({5;j8-!cGeAyj=+1MfsyNXJjT_ZB=9T~!+Vg2uf`nY5@_r+2ja6UFaCT_AfJfGF{FH@s*&M5Q<L%BsoVAzpRJ`?N#n@)7X6wB*@TmCXH9ElPmz~c4~Q_Ito;9uMCEnX4@7CPd|Cjqr71Iq*KqM{eJWlpl}Cay^_UqPAX@{cuy1uMv2c(g>o|;~!?olO+5xZ45rN+l)l?gC8C|W0V@VX|&^I#yR2o*7v@rTs<#X691f*ANi$FMbVu)p!V%R!A?kPA%gM*tEJEssCFJvLb(r-zQoGtjC*aT83%3E<qsZq98yl9Oih%A?Vy4ZXfy8ROmTXYes=gdWp;W12j%{-A(0T=WkDnZHyGxpa1l_R$%&89dENCE)frjNdpyV^`d1$acHA!r~%jhoE%)xDsLCmyzqv!2LD*)%r?NvL{ChgCwE^LDe?4S87e!n%8e!dw4tx5PS%QG?P<`j&GblZEUosnQC<1u3@p22&Y;Z>UMGZRb47p<_6d6O8Zrix60hh!(nJ?NR2)PEsnTtVYh~p_1f8cq43{XzzYBXH<n)2v}A3`ioRmXXe8lc|FJ_)-vHoSBS$2wv7S!dv*v2i3f4h53PMf6evj1CJJ982MKpz(hV2G;9marCqiS+?QfPgUF#4>XEl9{>OL56FA`AxFz2xi^9a(bts59&*nvlZIus;oenEuaQ}+On!AI2G0qSvJ6*=IN#tks6Kf{->K;j61VO+%^Z4m#@kEe*IA?)FGj0kS-_MI3e(@k}4cW<uz-Vkdbl!Gxw<{0BW0ZIWw0an7tHW*r`bW*=;U;G$v!PCxKt9|=T<$tzG<!|`Ll*L{stzehsvea*jRKN010M73UDK=5!q+-g6V3q*>>&hIo-b)3efW`DNJTZzp&H|VFY`4@}qjwZmSuFOyU;EkHBO7m(<E1oeo}9Hy5=fr1l7HVbB9BWB=CQ#uTF6y5S{AnVpG={~&@n4#8_7InmXo`*)=De3f~Wk(6z7||kO!U&8#Q(|!SJSH5<MA7s;`y|;ixi%7rP$9F{^AvO`%5vg$$TMY53?yqL(#%;472YTJ5VALB}9Ctl-aa-S%BlE}B+Gh*6&%+mA1gO%~5PnLa@=fv9M@tuW{I#H^DmlvkcNkXY0|?qHxM02b$LLSx4_50MvpJ5;w#^cX*&j(aC+&qP0=l--s-MN-RSL3;1fR2Ll`-hshjRHzVrLJoK~KDE2ORF$5MXZO4TNoy&Wx=>YpDP0A0)Xj7OENq;TS_*xnOAaJ;=TQA#m;~n3Exs=7RVRPPBn<hNr5JwevSwh&@bQQ!a95DK&4SqMwe?1~#i(&&%WPHp_)%p0MBAsi?Z01=G<b=-B!OfQNg6RA0?}dvL`xf<DMe2ZOw@ns^DlRJV|+N-Lx~lWg>^g=006j%qAca;-y8Grh#WTb7aqxkgyoq@8y)SFq)u@Q!?NyZQK*I~=${l-B7I0rO&?A)50=J^gK}VRYn9hOeR(aF@@}w%+w9v2qnO8idskX`pjPh6>Rno|-@f=^N!MvHl+;hlYyC?f*S{J{&N-Xpj=}+-fGZbUERJ<v(faJ`g5H&Nt7YOUAMppNPfFe93cV~h-hXLTx0c1Z)v<*D4mqA4TwgfJ8bSEjT1YK@Y%jmyd!_eY(1g)DFIKC3YZFvlfdLCUDSD#rNS7lrO&gY-b?O+5`re;p_Zn>Dw+pLt`eXW>M)OW`(TltPQKO+7nroW6dFRtP=TtM5(_l4T`;q(q%#67EA{xKwKa!2eLCBqoBY8xUlVYz8p=n$as8LB^6p?rUkYUtlauj;(RFi4?Rum_>x)-SPtytD&+>VY=o&HplvWW%xH6>fA*1-nJ8c5dKLp#F!A%r=Dxm{|cOlh!Y7FuIcvWeys<#iD(ddke}DQ`CMp+gC2<!7JBrI~r!TeiD~)ZSLsvN<sa>4eH1F7q|*+o#|ft4>-=<qtmxf_jC7g345A-6p`y)+ayAI`WJ+XOd1zwz5>U+@a#b$$%-lLSyUGRkl+9zosk#e|CL0nl%kGtxG6&#_OUJSM1vEJakPzFc*aG1>b8sWI=u{e=+J86tXxY6y)UDaoH_teV(Zw)n5kxEKbIOvV_F?WVl7%B$}+;J8!-8W0f2qM^_4mRXH+vEC^);M(akuQ0Q&&k&zMak{+BHkAmmYqcGkd=(%&?#V2?JjAN=2h^abWjADYA;7V(`>`zIcS_)h~gF%A?l?E3E4K5H69H`sn7>)WR8#YwU%O%%q6lR`dvg7L`o!LQz8!;IZBdKN#*Kct+8Z%p&^HF_#d^DJ*(3Jp+)N7JvpFiWLNW5Y;$#Qzc>-JI<DX;44C?OyBh~{j+DkgKga~W=v;r^36le^)SRaI3Q_CmLXtBP9CGC*1<h05M#hdm_;>^g4?N3@?g)cFUhnJ4G>dG}To;?{|9<lm{eXG&jnB8$e@jcG7?st`zpdfelh-zR7O0+ivbL|JQ-5)A;8KmZsV5DCQLh%gil$7!6%A1R)3=LHiy7-B{}7M3+HgyuwVkzA<)<2ZG3pJuk=J)sT;psz3V!=cQcT${wzplL_1!l|ktUHbWm*8W^3J5TfF35#-U;3!;qDA2SwEYJh2T8?aJNlb~y1$!RLGNkPm#<0C9EgMq!g;~8jGs7%K2R|G@?_p`fadlB@lnHWels*ti5rQoA%!e0=DFItb3?QN-L0$L+Jo2Mfmeqs^d1m3P6$vYUwnBglMF3}3nB-*-?x&z2FA9j#mmwy|A#2kEi{YqV1~Fhy9Vx)ph`GzN5TuSItzA<XhIwU2jJ-(*RVN3s4oL-TQ^AFXVmr3$MSZ%m&2ws(`U38_&nB(drHdsehUtbOz~shA+tTc-cBPDI-prC|dlb-;c4O#aY~O^}8S^%kOCDsq49Chkego3W3lv`VGI3(JjcI?}aT+Tk2-1amJl%tV$`B^KYc~e^<E}JEoD&uiL-bSh$D*Z&Bmad2Q!v7!z~NWzziC^hRT^H<bK7iPD`5`z%d4yG>M3VuL>Kbv6Jg!6lujlP>N<aWl)h37>IC)LA}1?u`#W}9YN_Si>uk}rMF~;G^m<{SL_&T!A_!>&<$Y0KV0d7@{_KFgbI|*Q9w)j)VhkOzyH>?$vQ;M_kj*UUvtkQLK@fr>!SKnFqcTXJShEIk=X_kZCSzch$$ABsM)v9z=ouZrH_$lOqNE-&`d!HtMLU7~_+^4~hW8CWd9@wm)KN(90Wzryor7|4AbFl>pEoC4e`I5uxXR#Iu&~r%u6D~bSW7Uxsu+*oCTok`#^qV*@Ef(MHFd!i3NzBGT_vFzwZL#EUOXdW1U<hfm41I5Jg2bGeH<2Z)1F$&u%Aehxk+OQwP1bT>pAf+-C*KbyZM&HL-iu~Tj2GRf34Ypn(v3aD42%|s>4rLQR~&Jq4h~|7J_9eelb!|T0iR}_=eXzn~?pIotFXhZV=&(Wbp`QDlzpd>J3*yRP{ipY|Bh5PiJ-lHgb?%LHQ&8b^&$G6q#Qw!<_s{sP_~zOcEh62a=Xo=YWEwMnm1;K=NjR7yUUa)|Tk3{#QUAhL&>YHA6E<dx21Z2jKqOj2nfLhB@B!aCqGkYox;o3M7?SU;*5i6gFm1ox~*<KQSq}QWd77!%GGVu5`_L!7A<JKw|^YVdoIhnkoo+K>P&x2&)g&yZeJkZl+J1=!xsu7YV9s(-V$SxzTtOVq;^>uIbS(ky_T7znr-VhkDidTpeGIskeYjX1QoCKVc9jgIHsK^5WkZ2SlG3B>2-7i|^!<$Rk$$2ezT~LM@vEpvq`4V+?`$SPFX*GEe41EV2DfxLO<T_Zbx*$exkH;7(1_26EtC)D&_hBSIf0*YHJ$6NRbT1Fwo%5$&4OiXt)CAbg%c=|@PRMWIFiD!*!QjLunePuc`|7+c1zgDMs$hLM-FYQMzo4WEYG_6<~eF+s$wP%WjL_McV7Ls-qs;=K4w+{Ka}rF*tsI6fan7ys@q0fvWk5!eB4?U7D}jbHUeOrr%8q|8KowyVve!T+2MpDP06>WbvHP$FszLh0M`$;A8r-sr>{WN&)E?QL*>AFOz*>mXi>Rv1daKoX{LcivgAy7v!3Mk_alM14BB=ZTP&;@jq7ZjZ7zB?X{dilA&`QbSNdua?uS$a!q==O+oA>SDmN2Ol%{cl|pYj(j+UB)bDt!g&`7uf+(|hp+u|PN;ypGm$KTF+l*Oyx&>}<KAh68zyTA;|7yC_PGxscNGM8;$@Yys=DpnN#i+i1CkZozuMR;&X*H&aV&ThKNw;YVwGPE!y<h}#+}BthCDG;pwJ|pQqro}a0Zn2uKS8?X`J4F_29}BURG~Ge7e{Qecu=*iY`yv5gcY^@%woL|M}1Y6KO$X47<Q`r_Om&@*I(qvX<_IH6nK6goTg#5UYeq(;K;Gp=v}p&KPUd>o)QiXXkI(Kol-u(p9u>;cABvdy;2%y7?zlL&vCOC<tV+2DpMzCox$7swNjk<2%IuZ?rmwy9|y&^u_!;m2xgi(-fW17mWGW-2ijS24v0!u>ep;NOKt0|DIHly;k~~=Wx^)Y$Q|r$Y)Fqr?@_brR;-yzCHoyk@%MIP7W1LBud3>&)>z4hPWO@2RMD|n)N?oJ)a8Wt(5d2I@2m49yM8^q2AR+op~m>GY_R3+YJQaGE)oV-bV!K;L<82DJuDz!!o6N%s{5NzL~~2j^C?bJ7V=-v>a7Vx9VV;1rOog5hQzA7c|_3j5v(H`})=s@XjqEnp%lE0LRWrR^@zqnq$Yk8!Li`<T?30_25U5J-ROamz-NYeI3aDGE*yJIp%C@xxhs0l;J;HkZnZ9S2bk2cJ_<Sl{XwCAX+WA08o|@C$&u*w4=rifkEp}aXvcAECGz6v%QWrGsNnkC~xgAD(Z@bef!l|g2>s_%A>t8-7plgatRh6(3PJUa2t>KR>zVKLSY+g13ExZoE18ptdIqsHEUxpAZg)3rMferjt><8m~Jww{(=9E79X?0UM9})*)G@(_xAs0oLVr?%4Y~`>oR<^2o1XZ&OG79zR<SqY1W`;?pu;0oGjL208vm^)OW2W%(hS-11gozm{>}(mMp7;eFZcKUw{u1m^=&xk7BtFh7t)*hkA9~!7PF9=r}uCp}{BMYh-S}B+@`Pzex&EO5kJfQpzmBd<_U-5T3Eh3dPgfp>0=#d}~2bnv!7-b_ip9QQNB9dcUP`&+n?&DAE;DRSDWeu`4)hNZp8|_QUf`>lM}A4EBe2(Q1Zk2F)+j&>*@gOt5t!Ckg3~uvWKCcsr(UU?5Qeslx1lAN6vMlqU7*>vWi7=oCF3N)k`DCP=ID@iiN|ilaXOT7UzsYO6olNZdv$eQ7FM2fC#A_1OP=hpha~iu+gS*TSwqA7+YL%w!eM#VFIAXM&BzNtsXwz@%5z0m=M%rW5i#;TjHDKj0V%lt~G+Sstt=8vhsu-<Ae{S7HY=j$TRs%^4Z4DpUpsW$Gm!6msY-x4=I)`F1zZpLj1`cgK8A(mVN|CY#hS<S?;<RA_OurG%=>g{T(w#8g0rLyTYU+&L+RTFeiAzNN(ze>GB$V#j~JE^>&1E@<Dtc+qf`HHSoVwy0nv#hQ2ti03<5suq&5w-=|?C>#QlK{BW^dmbxzdj8psRpbisEqclWoWD8hOEUALnJp1XJ7q-ckFW+0m_eDwt!70K`m=jZ8F9Hl*ZmWyqqU^oZ=32=Gt8imcW~8~0Pv3UgWdpB7{q#9k=1QONR(&OxMudB7j!9B%#0?m6>gK)ex2d=D_B&uT*wbo(bcZiZ+c!pF8)*J>L#Ft5GKTxk=w3818nD5UBtBSb%=qsJ5boI+|#P)D(4~CG^;xDbqW4xKLRBLu#;#&f&FSEhr-m=D|V)FL}^pT^Cmp{n~$y;Cj!tvg&MrsRRZGuIrU$^(xw8`e?R?^T&_}Ddjiz9(jrvUhfDn*o}dQ&1WC@|$L~ksr$Gu>=wT6!5ckIBClFdE`*l48{rW!b#^?`DB`sKJ2X~;VY9P}<Nfc`44)pM0xn*Am#_L3e@<7pB$UJ|IIST0U-cKIg*lt2D)oji8Cz9fJ94OEercs5G{c^__y5o%eXaS=8!MS^VVxAe*(uI#gJlouYt@IuIyeviYM&A8hs$zZ_c|G<?$I@H*)$I<DEAT0Qv<^=gW0Cqt%4~zqAe_;MDa<llOngW10D)`%wOvL736~*jX5ZW5Pn$HFU{;YqrT!9`%FhiCwjU|#N+zMc04S}82cOT%Fbt#`K_@NywP?+xeyvReotUfb2bb=V4^pi59)T=+u)ceU-#M}yg54*YZ7+D9a@9hTrpK+Fpb*TIV)cG;$%&RAYAL?oRCtLb1D#pR#NIBu!noA}o5h1Up(Q+gFFw{VUf7D~;fn4sL3i_;>TaJL-n*Yzy!qw@>Jj{)N8<x~GC4C@s)70&{MHqV**f?_^14OkAOl+Fu!HO}dYs~1#R)a_-AU41(Al^u*>OaJi1pskUKe^*3I-P=rs_uDXa&<D^6JFUClWEg*i+wS)Kj@}h&z@t$tm)hoFKHh@DzdZgjpZ`_&$W@y$o;KxEGNmWH;Ij<r)E=yFe<*@OrJ^l8Xk+lKN;y&1Px~n$1?BOIt6WRnl3Gy?s}gx{rFlFMu`Y=|>PrB6ffOPT*YXP@l4?7yJAo`n?q=InGBV)J#e(pQ$Tyy){kx%mI9y`8qo#A03p?#!J_h9?wTbU^^7)B(LZ4`TSET^kyPNY}fa!V9A-QD-nSa5Z=5~apM8VTZrkaD7h%XlV%%G+rEVhFPsA)?~DG$O8bCE8ivq2VXf~~W2L5-W@{~OyCQTHBU0b`c)<(299wk;*ag*3F`07lix+~J@(ZpnfPr6A3+sf)86!ysBBC2>pn2AYF%}pR#2GQtir0gOa$Exq;v%wUQ>O-spD(+2siR0cMu^y{l7jcHxG-s&)u9bIuaWOaVSXM?BA*N@MIJQ$qhIahE-d@~!(tkTMQ0MnL?8R1VNW+2R9wtsj!g;cW>9YpP_wp2vxoKDD&1&sxIF$ududb?KyE9hwq6yEVuEWa3agx&FVjFf!$xW_;Tv|5{%!R0K;UMhq}bDGI^phA^X7P5(L)#`7OYbLCO}?7&WRs?-KcrsDHO0~P3mxZBF0e<l`dcWP534>o%3pZy#Ee3r|Yj(OEokjEE~oNbNq^ZxsfKFpaBsNH-%(1Du?JKu0(qVi6hMN7}9=qgz{lq*MEOWc3Ir<7;}x4U+y)6w%OrY_A*SP<9|1sA7>kj1QF5}I5f(lit3z4D}q!rOF`6-R05*NmQ4Pe-e4xTZX;_0gvQ$NqT*J@OL=x&nTk#5%6-14lFMl7*$XJa@Qj)EI<N`=9pxo$g2UcGy8#~2{jTo4u9H-DK(^Bn4H^j+#kPx`Ccz7LmN&z5Qnfx2GV+H(bdR<<Saq`IbB*@dBzy^XchOf#Zu1$i*goAHRcnc7O6g}e1vgy3|AdCvtQ<k+=1L29t>ywa_6DDxa49iP%Yuslem;I?U1VcADn)&@tV<;=F4a2cOI+S%VjcSGZ;s^X!Vl#fIPRRih$7){nef@VjPQFhaOSz{_{@G9dn7vWpzb8dRjNWw6kkz3#wKSOzZ;}#%a8V`L^06k_NR8^&TQC#;P*xAH#zV@0L`mPo3b}muj1Se#4+9uQuL@1lm|)%b`J0MyUsR3qmPfI=8I@BC-9|9J~#NHMWb`CLEeBPO<5H#M9~5l)X(t)sX0!qFDs|U<y%2Y<+$`F$d+tK9QKa7-@e|1o0FfJbQ*LMO<yuh3RiAfK1fBp{xGzqy@y>KT;vy});EaX$o>jk@i>oSNmr$#FrW9~FtO*fhHOTuIs=|gfIz$l>Fy66SyKLx(c6Hj9zb-Lw;>4lht9qk7M-vCrho4E(O5nvQ1)p}0YBNB4(2O=P+SmUsUDnc{)yKm_-j9Lwa|NVRKnlRr1t<IU`u%Y1Faj!^8BYLL%dQNP;!D}T8GP|jWf7>@UlwNoRimI%axK(E2F`aByX!n`5sjUxAOMJhp<I`6f!RvVW$(>83RVDw8{;S=8=42UVlZ%=E(uN;y`m}ehs5&wW3Ae-;J^lQD&6gD~KkY<KANvzY?KiR8=!cYeXF0o4AwIDXI!^&{|LA6d0^iV>IV)9d<HP7MyE(WjKEt`yDG{bv7MW09wiU?;G(`B1-hVInUcCWIp@I2@y$JBBzXuzU&6-@9~$lGGD*d%${~Iypp9CHIf&nB^E{ty=Likk(qS88aqbqtnA6{8-!WRJnTs*{jXi+c>q9VRiape2$3QAbQkyr%2U~CO6Ehw{i_PaE|_H}#KHD|wUQ5+*{fw&dw$T3xTo9hKqia14z!ww{_rzl2Z{apr*P9_r+burr~u<0iUbw!6K2+hAtQ4Sx?SO%Chz5J4D!2<Xnux?v=G!aXfYkcB3OqjA$4&);-Bkz9MCo;X?0ZrAEf@Z7{6pG7zg`l%JpNi{<w=dXt6!l^9N=SJ3dhTPMw<Kt;4>LFmYVNYN1JX8gP6(zx%%G9G=3kaEq(wL#+k@UBV7OW)ke66d<%jD9Fl-p2A_&1zoyG9I*K^8J=D`xP>j*+j~8ApG8>GE{*{D!UER2tSKju1pPImZNn;?cgq^zdXZ{Q+qt&uf_Id*wsVW?$KFhalPlP&osikZlvKV@CwJ-c0w!q>7Nk}&tR(Yenkw^*sl79%zzlzjxPcH>4iPS<M$$|fF%zc&_-Ci4p}e%%8U~R~5+0ZSNL0-K91#asByG2+o%wM5(FN9DF>9i}4$DBZyXDgW%+nzz&=DS!+>|eG^6&oF21Ll3VLz#puiHMHa66@UCa~je3m?M$36V6cOu6X2Zy`K2CK($;tu|v2d!QWoM6nKnlJ9h>Cf{ZwlaIiUNGtvOxL^K*jcn++J6<M6hR=;AqgBA<LeRf13!#`f-p|N^NAQ`)&C9*0JCHPye}TT9gQvi^@^nJK3<-9k6g}KuDM?Q~%-PGLGtZ)xY0<ESUQ>vjQsE`wN3iMhza<N?*LtJ^M#Ye(*sZt&-_CK@Xu3LtkLGf$fK|cAcDIqHeE5i=&y+@SCCe%D)7>m5qmW9jQ6PQxGK0Q-eY<?ntw!wqTgqG!_kb-c`7+K+<9tywFAq#AM0WJ~C3%pHhv9j;#2mW;j@Ih6zLf_^?$$|t){{KTk}YmX5xc|9d!aEKbqNuz1SXL4tH&-FqJnSyp5nDK9tPJE9T=SFw<RO^bOB*-ymaYSS|=h{9tE;sW#rqmf7nbMay>@T{fW*+%}8`I`=EZNE@R49j145&1`&5U$TJZ1aEH(D-mk7$&39+3A-+Hq!Y5@3vjIg`ys=WKSkA8)nD1coiB<t_G-Um%4TNLBIknTY2$vx0Jdr$iEtB3BM+4&8ZlNt;V3$4)@Sfrc)1pkc@SQj%y}a69F-tYnFq*03DvU%T8r6@(N=Y-+pjTA>5SUeGX|wD!q?VBk&yLx?^_`Mfku)EeV&2ie=6j^f%W$vy-QEg_KQsQYx<q!$dE*hc4*JoFZMV_eqqqvk-*x$>;h?fYKHAl?)#bsEhEcYTM)c=4c)Bp;$~SVZlRz3#kNmVaB%T7s2t@Jscv;{hQAWw3$j^Rb6v8Gw3Ulh*OMa=$V*lc<h=-UHX-<g&Duhv`B+ZK*A1y}g!Xs4z7YE)r5%BGlxJIZU&2S#*o?*Vh;uK|WNT6OAIBmmH%VeV?LAtt@$PivN@T4u!04j9u21Y*snTJR>DRsACP5AUzfXKUAN=Pt0n>EM2QvO<Z6eZjiKu#wOuGx2Se4V}LGdVD-^MpT&SQl{Pb@F_}2G|kn>9tp(y#~$LafVESh+EKEnPu1;pE0aBo?gn=M2`IIV+UjjbDt4DRxom(Y^JNN!I-rMExt>I7(VErbtxj7bCOYaJH&Q7L*#Q4NEbPwk3&jPzlj_hnJ5QOgEDt`F$;!%zhvD@+PE|Kext3yw?NJVrYIEpKpmX59WC%>DG<)9@rMP9k|Wf>j8bjosalpPH2NPJ!EO?DOacXGb^mqSv6M`;)9FbGdPTJtX?bdXtOfLJd|(zk_WmMns`a<A+jq+$;0q;rjGn#zmsJF)z?KqFm6C<T>jA*`<GCp};6|#xf@1A$)dgX?F?Dr+qTs;ZITa^p7+cf0w_(HkU78)05dee0Ci691$yLJJ0k5&anZ8>*V9D234K7?Y&(4YlbTmc3LQEBSD?DbD-_nRZ?4mUrfbJH#7@k<Jz`kAOa5spLQ<_KD!nuQG2m_oU_zHW8$kD@qJ4+W&s;||KAZ}M%ybIq>A=B(FV%K&UHNE%(O8{<0P`UE3<m>gTL||yodBa0bmi{I>S{LW}8UQf89g$ZaWgDxOWxzggr_Z>Hc7t3cZAM3N*8G+_fwq4*B<<d;R4doR+33c@ViFT^sFe%^<0{+2;-2>S!Q`M>n=v8Rwa$1Lp#3tul#WGUly5Jg?Poy(m8Xdldoml)?B<E`WG+v_-aOs?R9a>mzQTIG|6S}TfxG!f&zD69%eMmQn4gfIrO(X15`Bs2o39a0QhV|tI$siWy-0#VYPh(*B;SlM>(mjiBEiCKEvo3ci-i%Yz4;E>Utq%&_X%4tUDyvK*Aj$|nhc&%yjh0$9O(`z^VLwWmK;diZE#yZ0G-!%YjYx5MRp!SC+j*uWO$xFoXl&ro-!pf%?$h?u?_454K4EqyO#|r)sA{dO4Sos%ZVZL*&&JRy~saE$%05iJ#XzkYzbf#Jm}TX-vit~omx+Bew7BW2G&Mt>6p%3rsO{56;4}EX^5(%g5YXC<-V4Bhn3NoGr+87wR<QrEop}tdZM0}@$qFZe&LY2<w$t_q=`TB`2M2~2{+s<7rfR{m;_qj>sq1+&1Q8pRhQxw`{8xgbpZ0>@exa=uHX~RyNw8kyR)t26~C-lG|HTyi@=ih^>io98d%e7FsT=uzC(-A-|X_2>yqrJJs+oHNAb{TF)Tmm4+9`c#+5GbW|IM8_TviGYV++-0C+{&4l$NDfKU_SU&xRi@+T11LCExc2dk1=bvFH`2G|ABWn#6*;iGALZQvbwH;v^&<x`60?G*vJ@!;0v<2oLLdhPf6_6Sr1aQKtnY$#4V-b^upIswqv?NsmGa9dafGcV|CIJ+tdb$lK_FwV2VIa3fuH0FaF!aQQfWocjS`pSTfgiA;*`BM%Qagd1?sLZYqhd>s$qDyLq7dGp*-tBk?dSkI>dlsq~7DL61{Ok$vd@RUB_PGl45PD1O<ZQzHfQ14EMI9AHDU(ueq&3AKD{qYkt5HeCK1(=-K-j(t=>a==mypQT6ONJWfal&c7W;-gI;{hufPbZ)o%pju?E}87&($S_ujN>q?zIl}PzcEYppKhyL?;4?2|+$)-7&lE_;q!)IOB?Sf$M=0!hrWS<ZzX0x%We$a-}fU(gNjH3pG)-0CKXVAizgSt%qZhQ=@<yJ)=nsaSz)KU7H<Zr=a2_HejjwSExt`!frht1akN&9NfKkbv)7=O@2a_|FggRMYtV!d^o~JEoQkBI)QXijK4os%O#rEcqX$(_5r%`v3-D+mMLXmyIEw^YwPfH`RT-A^K#AE&;IO_>K44QJyMgQG7kGbl1|N54@v9#Via@Z2OJNIp9<g*-9HKfw;Qw~!+&x)zIls>p*;L(OXSr*BDH1?J+@%}L`RFwfkz~uhcOcSwH9A*wH5rPLN1__@UH-Hz!(l{li{=^rD6)L;(XHWF#+E{>5Yr>EeYQ`RR8M&^~@6o*&Bm{84cRAzW|Z={cY-8m_)1ryCkU}YwO7;O1%c?H1)j7*8olLq}9km{;tgf_oepx;gio*+WZmYZ1e%m2)4;HWXPli2r$iYkj`nyo6a#cSTy}pNKHA2l3{C=A!tv-$zLXn0YD2kz3XV`LlrFW<N6Tdn<Q5wR!eO9IY{?aU_Qjut@d-Og*MYaAjo}CTBk|DShb{XU>1Nw0zaX6<a@(qYj=649U3~894XWM7k`cxC8iIiaHM0I@qaje3_w(C71hs@gf)()juf*UpM-HAK8J8Z`g$<Zs)I<gFQ(q4-?LBH&3V>XRV%}|08zrTS-0|)(D-bVY24sMN(o>as&@!OzgGQKt8!tHtaGq(Qjt(_5ZHR;;Hh8r)2pCRz2C@>(OV7dfo>s>K)inHh&x!d_k@wauR(u+KD}zQjsP5va07iOToe0D8Y5qJsX?Gx3$Fz45XL@W9aDPuY=^Xd{XY9Ny_KMc@K_`;!`Dv(680?<>6Ns+PE--X?-scM&U;Ox&XW=20G#L_Y%`!*e7i_{j-<d8M8ArMvl{M<`cwX*k3a8{WWY)tbL?<vW$z!{TTx)kFS0hM_WfePU982;FIbNeVHWvdZ5WSQ={=dV*vn{8WN_D)U=ksPQQ{y=$pxvqs+bhp0|j*yc4>83fRgJk23w`B_PfQRd6Up`T~IZwnV8EBK|h{Fa9*0;N&3#_gMZIZo|l31vXm!ujG;}9#aVrCn817RUcZ$z_o^R)FpFAJ$c8+E_aRPGS?arFvmz*<pVYC2CVXt`Zt%T%y`~2jl0!B)_yctb$mQxv<2;`9hs;%l-Ctj8=B32g@TL#o3wi_q0seQE|E-75Cbc^n2k^U8A&V1C_)bIZkC&RJJ-~Ih!CD#{dSli((hJ@%W3y>?djY+jv*6VyUE*(_FBBb$R?lUZdF$*{?HvF{ZH}HXvSB5M;iTF<+9LvQdfJ4at6+ARA@&)T7I6GJ8{?K*?XlT;BEIT`Lex4A$Mflf@*}5CL~}>Jn%T<g8(b7B91G`ahwu2dx{{dz;(SSA5BW$c(-f!tpQ;-gWr78<0fFkI>iNWt5=auoI+1(IbRp~nrM-<7LC|i=v=N-9ubHq6T%ltz)4Sc_uuMVjK*I_m20zk}Bb$uE;2aWkuvl#I{%uH+tXXxd8{9!FK3MohW+~s{Yju1KH(+m^J4`EJU_XUdHXf)}YT8&NPL!?WhY_PmsT!oZ9~qNzd-M&;jTi#mxsQ9Q@ufgy>b>I^BnD8rLbc<yp)g*EZJ%Vs?F<o8t`Azv&@?c?h6s>4F2$fNp@4(7_<Y3E6TWKpo+^16ZA8>y@;R+B=8AF>(V`4hSCZl0pT+8=d1^D*y%6?fBY!n~DACU%8#M3q*X_nvyjcyy`h!)-oLZtuF?eo&j_(V(SJ;3gT0YLKvg8dMOnme0G(O9BkXA6Nd?zsab~78G@gsd#fA?$*@Qz^QV^*o_oX)n_9CQ+ze@0{%;aZIXx1d-D1r7hj@HdbxaDBF%#k!3?BwF~Nd_NsHPDZ;dDk4S0os9p=epc85$Zv)O0?=MB6BeiCaFIczS+s~(akdI|4zpA!z2M!XEFvw}x{1d8fkIyDYKGgEbfCu~C^}4@EtCnA@XTP^O%NX#mx_w;Q^qX`;Myc>QPyTLyNG3W2pB<u`2Q@5m>wyD4vAijH_lI=H+EaKynDDsvnc%90ny}j-d$s)(RA6tHT+$~9c`&>$(=tWf#z$PKUZdAcK07-sm}--2we4t{t_mzuy8ZmV*Ou!UESO_@$5=e_65uJtW2rm6lj!2nCAu<>bU#G)r$zZ5)I(q;S%&b3b1b1zUDbAS{xF2oF9#3(xeZ#j3(c!6jU_NqV=<~)XxLW2=+2WvWc(CFW}mK6mEJkByBCVAZ^44CnX)P3ka<Eg#AuvNTiJ1H<J+`_>ra$MKM`>>&dMR8nf=!@{4SrQJIXKxAMC0U^(WSoVfx1tBum*{s?yjX?CDruoqFf(WS%N!&p%_p%nz54!JJfD4aqUb%`hWtve?!DFiNHr<a6g(qQ@j2ZkH!r!cxZbi$}P;-JL|fJd=z(1{*KDye6d`njtH?DR-@#(E~dY*5k&HgJH;&x8*!?sO_flvS#9;Ov4^BWKBij7%R4-y#BX9$n#d()LJHsiFESgxq^l;QMO-&*9!Vj#93(i;H=~zTBwkP8|`4UeN07zCQ6g%KuQqC>$f9l&y`miBd+0t9y4AiZAGcGT%_Tq2r4q+(~sGjV%Zq#XKc<ANsXsjD+F)U)t>qrZQcngS;1ht;XOIOZ6>&U>D~HxDa4D{A5)K+Y7*@+kV`hfye$p?jw`$ccK~<d(3wy?ba;%jJarT`f{W0^@Yo5pb<4hM^`)h`daO;y#rI|sakO%a3z~BJJ#Tz*Cmt_j#OP!D>MRfAtkXu&e9)JK{}Yf11SmYP7yECjeEEdxIh45M4`JqS|Noh)c;F1@Gbxr3S)F@Pff@qBGMC<c0|*G@u<-zv|j4zI_~B5YzwDQz!(_DHX$33Q>hZo_(fg975p)%A9@^sq{{FezD1x(*Wg&t6Bcf0BNx!V9X-=l7QMzl{`j_=2WeIqmIt%4Km|68yi|dIkiBlwKpQXvmyDZGOHoS+_j=9}rYm!u-IVo6#g{sEOg^GALkrNB|CAr0AdUXB3R9hK9!5*gn+9&c+8gz#Eq;k4c!te^+fja@FD-jDXggi(@B8UHG-JR9Uke)vYwEd;++TFTuTmE-(g*gZ+1n)6tbBG<PE;~Z_=Qwp2JZUE_uF(_1<p$%Xq+w5;%(gI5=Cvnq!WK?K>ZJ$1=$nxkYR;ws(xxQ<!Q1T*%46r&D&&Ly)_)WV=snu+ht%7lGm!yi>}c$AR7ujLK_4Z(Oqo<ARSTU^<J7xC@09-2e;9uoGA132}W9v{wDE-HjrLfs`Rw?d&fP}%eL%-ZnWMj&tfuMLzW5J1jlbC`5d5z@4cfz<Kx1|5lIE6M4qc74$hh<9UC$!pDeL{ls=vWl$F6%g42>Z#^wkR=KbQL7DP5AT2C{{4#KWSO<|KbSFoRNReSVK(b>F$1Od5gSjPAfZz*O-D?czr*z3gGRyqY^t#enm-35o*9bAZybBX67fHbL`o4lYDg=ldG|2E}a&kS3dh<VrH${%UDy{erJbr`0!{@N_CJ$zv|g(<Beh0Hz1U6LT(fT=(&_7XC8P>L2hw?S}_*W87S5V>#DWQHsbWuJXP4h4_>d7oQ9lef@~2;M8j2u9iRWd2!lu#oaQg9F?@qnbXj4BdJ27R-A36mE@C6yC6hE#Uekj|-R=>PA+MLORh4->|hcGit1xYJ-MTfhLvNl=7okc?oD6Cx=OlZ4ygGW-EAa5_dEOBW|@ggB&gN&f>S~Es}%bDFR18S~E1i>fWgY!{0zGd=G1Pz;{ZLt!Ho{Y?+s!a`g-!-1S;X31;ZY3fl2|g(e`*!s9tw84mBi5tE$S5NVfW?mH|DS#w@Sgp+P5dyTf4e-%VU%isz1;U(}pmfym8%O~q5z~kS2)`Oju$Fv_jirMhg>P3D!ebw>pg_&{cKbOUG?7oNB5^+sN%MwcDbHPz7$#2=}0PxdWf8?LDDbLZyh$$a6R;CZM(3D?Vic^*&{Oj$5>Pb-s{w*M`dW_>dwK*T8A}r-yW9jwJ;0cFH5R=8Y-5W`@e~ZGCI^E(^kL!?-moBy_X-dWTvU%N<-Ry0LXYXYxzV2t3F1cr#*pB90bPr>iuX1gE1rP%P{_IIP+H&9oAdK(lrAAg!E@-8hxXBr$qK1OZ^U7CFP<WKze#xYVXdjD{-2U)4IX>@u_7jT+WN@7-=QE34Aoafd4sW{Do_vAn3{do}S3E^K(oKb5fFyu6h}&u8afI|8F$^QA45-%Mk&#Wk{i(rAq5*XCiv6=G>Ltdo0u&5@uJ2qKL9+b5iXCshybNqAWEvCw1lz4M-Jv<yk1-7lB>AclE=<uCgv-!MyhaJd#z0Fpby2E83tNQbi(nYmXwx9kt{bTHH>C<9pn-F21QjN`4F514@`T@-5qkh6ikPLlkF|u(#39a_3Yf+e_~h|YrBwuri_|Fa3Lyn7hd;2K;E(P+yTYs!!hKaZL2Q%9P89mppZtS>+8K(n#5xD;t5frE+tp+dUGDc(*JGv=$_gt}c=_6@tgxN=y~Xtf&~N6{vWmWSGmMgU90S2g9}u5dyF{@-NrxgFu3GW6)&hY{Ax;mV8Knd~ZCOp`Ycy=+be-7Mx5MBcX;y9ns*?_%$_rID7M*>ft>I_5i7biCaWF00N;Ut(F;fen6*U$VB%g5k2MVOeF7;hiOZ@QX*zJ>f`k2Ex(>^;n0#8Y;M3c##!@vRfa=nVJ+K;++gRVnakrSsRQC4(@Qg-FR(=T2KoQ*ynH3#SVSy_`bk}3?!PKLp!&(WWhuKMo@2s-$I?NM2c?cBaI2*i1EZn6lpcxiFUKZrJ4BtL)#Df*oZuI<^*Wi2KxC4<H@#*BTTJ^(*jiUR%3x<&_Iz^^$IH^+#-&l=gQDnG1CvIShS%hxA;XPy^n2Ma;*<(>w{A(&$j%S*0c>GadqM5wR(qgT_~mV++)j*4uy&jGhMBc2VA+V#^mcVP88z5r?+AVQfL-dG6OL))!Ny33~Mf=5A4qT;)tGdxi@?W~%#4HchiJQo9rE8*ea05-)+`cB^}eVfcVCkC^wlxc%Nnysw_dz&N6cEAJFh|iNH5-Z?12<ss82E3kVNG7W0_WAh#X`E?)5_kP!R=ECq4h|IoGYas0`Z>UVhTNn0(^6}b#>5dOcdtP2qufF7_3)M*CYAMzDP0>rC)j#VoEbQ;yQxu-y3M+2Szu0N``l`GL5V>$1UA4Y-tD+?SyO?2BpxXC<GQC<oK6>r51JTYVUNU6aN2#eL@7l$LUB^Rseg~C(5F^VphL@n1hf8Yza+$V|D3p%#bvv0^<^JSE0nLZCVF`+QNl9zIBT76<ET~;6dHVrT4G(P@Ok^!UJr@)jt*2#atIxFGMZbZ|GfyuwQyf*7Rr{|Swn~FSA?<*n>53xt;ZsH2K9x>7mAi1n+P9#3)0y?Vwm@EB9^Hcn1JI6n0Z{MLfEy-(1HM?Hv*UC%><|!q~<+ejJwvJo3Pp|S7(A-{z)(FxG@js2=2%q4)*EMQietjt%MK-y)bAKV*Y~9?_+T-fHQ4ZFOC9K&dOH*_1Jeo@r$d6euICn`o*M}%jHpzVyB#}*#Lan?=6R!!+l<QdOu>YD@VtXdGElj-KhKO&ZHx=R*lcMJ0RzK$D01-2DPY~(ipaBLx47&j-e{7>>KB5iZ=JJeTY-}W8j`YEu$t<Nsxdn!`?-4m;s;^R|fyy8<F{;EjRUzGFvy3%kCCp2z@yzxsDD50<?(xBhejLNG}w)PTMhqo3gQX1fXes<OSjeD#4N~8GB0%t<W25*qb$}sbi@=Ia8vv<=v5*{S)giN2CHEXXSs)0Lr$;1KSL`A-cW|lY5n{7fbuQx{vd3BR(`X5bFMk6P1L)oRwgRYYY1-#^jiqaMOp%WuO-T(Jl%aE!_k|mRKwNXZH&vu5prN>oMMWEwIV-(7G#S?8E?1bZniG1!+hWVAKoYKke&D6ko8O8yXvU9x##W3LgmNXU!kgKBJnQ@+BLjKp8Cx29}?S%JhtG!po9%(pM1>tLwPFj!NNQbp{P&eL%dVQMoLQdSW)~wo#0lS_Aw$iY#BUubawh1Yq-^brC&d4=hb{D(zbWScCL!EKeV8dEbO(K=&+!-36R@1)*z_=3EeTWCo?Z?XN@P1kJiNGiJ9K1_nD0THIC(;+yiu7(F@e+-1UfVO?NURZ~ta^U8Bx{JYdajI&@_S=%4LEx)Gv<XCXmjv7iTOY=v)NNcL!RkMCZ`T6T_2Gqqq=|n=BE(xH8Q5J6PfNe7vm<Mzj!SbCu8+_}Ts>6kQ3j=ZElz6^9qT$TCiOE*2Z+h?=Ba1XFnvwgZq$D?D=D2t4<VL_Pb0_9_wHg_G;te|ktfSgF=0Hl|ai|!qLm0c6ajfjKYZO*MKG82<e)d=t{55~th6mUyp6_W}erb1BsL^4aX4;R;8hzP<fMiuZ$_9Wh>`Xg@<RWHbr8z^x4?g~)GY%{l4rA$a`4q>c{KAHLQMtsy_|ySRO(J100ff~;@NdBnO$(Shu%s})^@KkDF_67(`pOf$VP9nS86DaNZL*zx8*8|&G&a)A$uj|nqP^Iu29-+f%@*w_d|AF<bv9wn=^CBQ(8Zxu;1sFMcW|xW5DQzO`o-yNYiA5Q6gNlt`lZbv13ZRCv8bf9U|&`FfQ7cm9?T3Dp_+3}E3XI6*AJ&){Fu8XR{m!VE{33kaJ6m~xg$8Q`vTic6WF^Q0}xBCR!rgcT~u%IQzWaENKNd;g?SuFPnNywc{FdF+*;4&X`Zy#_ZFT0Su0%1ZHKpFOlfMxyGABQ`NSIEVdF41sG+q6Ds~~sJ`1By>6?3iI?D9p>r6UfR%i(&3nJfptkH-6&Pid%c_!c9QAqBK+YEU_%=|6to6VqHvZTpd(xc^#qepB`NT0-rm<LpG>xNm|ppMV$u)Ll2a4xgsIKb5?H{;==chR(+R>>H!fJ3|~++B~fm49CwR|+fsi{&D8g;mn+?^By5ee=P{3#w7KD$Ab<qnJq!7WR>aHp0Dm^*ybH$PTJLJX&&BbHx8RO@(K%cZnC2QP_axn4lt(4d*{OtG{K4XKkaYc)S(DQVwXN3~Cf08p6o*O?1#-wH+_&#9O)Syv#nrMIeca4A1H&bRP;yjm1#Hfs3LdXLxC@IqC(SgwU4F$MgF>{Q%w3{<d%+@9@9TE%%vo!OoC%$3EYT_nJ)HjLbDFZZx?3RU!so8N^<166<Tgve$5wzxko3c0VIt%Qemiw-p~YSHZ!C!s^P5`vC4Ta;$TN(cy*ulQ-x5F7~F;;_K~-Pk}h~&w|p|HvObrAHp+9JG&)^qED*@d4x}<F*jL~75Ka_``_gVG>V?2ntd2MG&0wP>u5nt^j!vq4Z=F?={-|zknW21p%74`$jr^7-Q)v=H>qj6d@!c`)O=I~S6R!5e%+TJ$rJ&2b|`;}uecp%0@sx9w$iH<Baa^ahQ0Yz2>sm(3B^QgJ?FaEVzs-_5L*k0(H8<H)S`APt=Ytv0B9Qk^=8e%fwBJz@2c;_!3^lqU7QKV_~q*QOFT_io1z8vMPZy5Sc_!P6I(jhO^;C~-A>!7Las|Sia)I-0EJQMwM$*ApV?kqfP*!JFtGLSp4?Ryz~jHwX6^Om1KRjA|IX|Gc|w4HAn39(>t7b+wH=HDmQ~sS>{Q?{f~Ki}V~SZ}zXqDZ%4a|~*yZel=Yc&0;T771Q;%P<$693}fsIR>FKanO)Z0waBPEwF#BIZm)TI!ASH)mjmsgfqN8bBuI(O_Z5;|b$+Qb3!Wg2A)sp<lIVycZEtH~M%UFB(XDa@hqX#ejenUDe_5+*%#NiTa3A_7t+ncmYuSeL|XxH5yEQE4954}qFQC+VyGnaRD?{Ba{wif`6&tjuiTi5Y3|k}p%bNDmB9J8Xorwb4`4MIre{@#QOF7S*c5jLCYuDK?kJ0a#^Rr)t(zm(P{W+0Kl?p{XdbF|0U(nNup=>;3x8Usf&Rjaw9)AabvZV&{YU9!^47Id2(<gx7IDP<uI*0(!joY(-BNbkedpX_+Kj^C)Vjm+ZrkFoe~EzKBzEUH%YlJ+-m;rdKfQ8JhtWvq4!K%v|O(xDrd)N8|<n*<|Nn?)Yxg1#LbU_r0W5jS@1QeI?c5F?x|02_7al&D8L?sO|3=+HA#Ds{kIq+l0@yERe2Z-qQ1=k~`PRA_<^Z0%1B|uxm7*!kzU6slP5e$r&Q%7i;S_OogP`aG8mnI3nd*xhG5mcLEOvkx|T4kt>RZz?NaQkrJ4KX+R($a9lGK^q|dlpKTWIxVjM4N_$wc_%z&#ZSV^R7Jda6v8Kg3Lg*9`C+2N*T?D(V#P%P1#In$QB?7y=!@yWzo6<aNDxQ?hkg;s}#UuEUL{w*1KVK@86TLxoCPP~~eBQAHzI=#-@=C))o3y#kYK}*k-|&fy)!a;gsNQ0Spx6jDhC{jV1^5;B)B<rJ7rb{G-=XZu)BQIOvD`<;{gNi2M}X@YE(}8Xa!(=qN{nks86c=-q)7?lGCug9U%i=}V$@{B09tfR)S!UvET=vRaW;BhYK9qraY?v5rB@*8|F@m0mv=T!55>LV6A|@vn(hwGz^)BPsLafy!!xM7bMg?9N1!GjfWoJn*7Ma06cAm3PK82e5s?ak@5)Sqj4@a}1$jfw(V-GK?;XNJ7*3R4#0)=@GfYW=`!L6iw+hN?3n|iRL9p}fAB)qII0m`@V>0RY3xln4CJ6UIb))VKV{%N2T+)CT!i~5H+4PD^nshp=(w6eqbDxJvSX9TA8pc6dk3*>(ZIa+LA)GlyA@KyANYvS%m=Qq^DK}3Bcc5h?EM)M9Q|q7S>nBNO9m>|IHn*&3*j+bN!?&^Xr<^M21*{S}#{nQKwCEXgeIxC&xa3HOSk8dxugN9+N`#lceC1ubjM{{*n?}=^o|ud^7ipSQljERHf6yqDaso>51SmN$i8vhq5=Jnjnh}L?B_t~b(?WHq2VT1#6gaK19_2wYhuH4kV#e8Jk}0K>BEOW`&u}a-P_7CNbpmn%ZUXA3j?_u-j?yv@l?BfR^EPirDVP+bps27;n4nTUoRF-l;P=c2d9@m<@vHQlSuy+<Bhy(f#2;ylsjVFYqFh<ATy7sAs@@;s#!PMOx-sSyIhFD4>gYu}vTky1baz2X6Al&FHGTVWGo7GFkW3M$H;F{TsosW#gS;&5J2MuT7z@4x`=DWQnmSEiv&+VgeZQ&p_p{>+scJt2IY&Pn(1ZF}tNUZYS6b*J_J<7hu^^)*@4Dk5<H0pfpyA+9n2^Cn`6e+f_aW6=kOdgm)zE+~Cyy$C=YsZQ-S9p=-K#{>p#tEL4*CPY%2{11<y<awq8c^1TyS!sDlRg-GM8s^L4~+ntjq;gT;#HV=~y6CA*S8SYbw`8^Rn!gd2^vqu{;_yxoD9)N@b>YU@-GM8P}#2@1*ZBCYnV2mdrf_VEYI0rEl@hdJekp*ICPPZIu6GzA?!O^D~j$zvP=ehnOu?nG3vV5P)QNHkQpCh3FaNsA%3j^Oh%-VhaZLG>oM^g*=xGQZlOvFnBB=Gzi!bXcN!G(<YRETk8vXOdX0I#EQGDf|4OX1vLP!vuD<>EZsF&y;m7$Wa|$_RhAgmp>`#O^u61~$HN9}P!2S()Jsj8*dLcPNlVx`_vB7>j@afZnRrwl&61h=s(;H?WjNqU-i2X~#DlJfj3yIeRUw)w1aGQmf3_Ot_t?^Z??gBl9z!m(<yN)K($lr)?<Kpp-PY>zJ>6uAfpZ;Bc9OYc{gASDyL8S{x}$PKPiIRxLjnxo?DddrFC%dG=Id;l*{$!Pf4F2WpT2JC&8|Dw)qSX44p|Ayy86%7;Q)-YL6`m{|ITv9uMHHWyLRBXGG^U0OP8KuClAo=`Y%`}V4x&6=Q19K^Bt35P<E#^T*+5CYnV~H;oruxQLg_Z5^fYr=P`eg`tqhT_13h!3Cuo9$NZ|2Yb~1EnV~z~tQh6>>}-;iM7gNO*QmyxxkI~S7aJmYFQ>+;Hla{@&pN(Y9DK#uQ<VwfuwX$ohlNWHi_ED>?NhTgmQ<OnJy=uoG1yMefXYEz;6lTam2|S_j1_!ykG=iIHNE9)OgX@v06=fFvmG64e$zF!>|HO%Ys?%Rp1Gl}-4z!waGM!32n<elaS{}c$66lFlb8vBe^c~J!3Okh4ej)Ud#rPru3i{>C)Hn8HfhhwKelj4aGjJW7hRG*{h`3h9Mx8r44oC&pcpJl120Iha8x)L&)aNt8naI34m<zMUb-_cc5tZ8QXgCXWyqLem+xTMc_<!0KwgcKQA&BHs#~L(l*?0U;!%NF6NRbpa1aB=nP46UDlpH)11A`)h&)^UN0V5Rz8l%4j_xg;JU92*mI^#}G78{QKqrk`KbpaBPBWiJkq1rtxQ#7;$n6$r3ow6;baT&(cllv6eH{|0{pJ!Vx8KrHU6jm|aUPUfN?TDfx_m*nqtv5?pP+?>tAz!>wvF6P)b}&#$Y|ZWjFp#N1Bq@8A3L4=n%lL3gnOxSIUVH~dA7GwM;tV%)>U!1$Y50nj&<SZvaEswyHR%cmMu2BNaChUz=notc%FPR15Q{djvZd;>(i6iAV9KFOek0#F0`Gq@Z&iX`*Wm#BT+JtKT{uTt1G11qG)|P9S|a7w_4mzH|Z8}i4+#9m#SY84vWhAp=dcxAK6a8>3YArBat%Jnm@VJlC4^0Rf<kh2L^JD*=%hR7l~-5Bze)xZ$?(%sLR-xTEu2&c%M7QEw}N*<>!DJQi+70<u-33hm%lC`qZ^E8Asi)@@@M2k$YAj{#;uLl6dqq)r8ohnN#!PDd0HA(Yv!Z@=G6MhSr;-Tz<>k+osF!F|-hL?qzN66;hTW)wRA0nR+;nc|(%pEA;Li|Fzfrt?bDy*Chl!3oF7Q%Jj&(LaJcX7lVf4D0_ZN+xB1~nQ`mq+FYxS**_B0gDW)e^>#OxG;G>EIewKiW!-G2j%~x#hNprjDlaBmTYz%6fm1_%w2S}(-0;SYWA-+mDSFX%b3c$<C;39{xzw>#ht7X?^+-2nC;8TNyPJ|^?3WA{NEjqWsH2V(p(1Pql|Tmy;oxDg?ulR$5fYHFn05e2iW)d*(xy74>*riq%IRH-xCF81CO0V^iX;Xu*_Whb%}gi$NL^itz9iCxoUWvi@;XD$_`ywj<w$Z87rBi09((f)&y!Ft4AZ<Mt20Z-G*YG=4+&8hx>fmEr5%T$MP_SVb6BYOY_^gm$78O|^GFypXc~Bfi3ZA{Yu&IsjiW_1RBgkep}~UT!J@(jZZu8PWS)uVfr*0W>42zD&!*`Uf%=p)A|IUO)o@hcM#GI~V*zD3IF!}kgJW44M=i|7g;MHJfWyP{aw>ToWPtc1L5PD7hyGwAuTH?s@G$8kb4iCiCcF(kh|i@->|Lj}ceT0nBrUa>acj}DxAU7Soimr)oiYZ@xutr$f^=S}WADzIy~lDDTv%{S8z;53M&-gx^dlab-eprx=H-g3%b9bvojbM=sU<q6w7HL7RrRrV)v4-t)myWF86kmO8flEX5YKHayV<(wmpPf~P_=sWi|YKDWZf$-dkhsnX8WCw-6k&Np>V)NuF9pUcFZI)iu<})xdJT(o$`_4S-xN8)g#Bu6P)qmy7}3ksa+O<VfStUU70UXkII~NJepMQC|~aqDWVH@aRl9EN+W%Br*2(U+Z)E2Z>FD+bnLNAhV7d*ai8thYEw|n6vBy6ABpQEMibMCjgkF{K#K$$vuOLI>astx_wDkjwCfM&jG_R@qsS$${WP^s_j-4y)zs$ZZYU#WPX1MeB9X|W-|1Vgi|7<dT7o2Z)AXkO<&7NV>fSc85_juD|Dxv6f8?WIcc+ahr__r3{>czUTthB;9gFLzra?nPLqlQMh$@r_ga;2GJXo3wQbG3wf!_u`n1DErgRvkyXb{2!ivb9rOGpWxScz7p@~Dah#{;IKoJ#@+im5`8@zA*PR4S^Wl2Lh7hlBzsL=6t2&vvcuvMKxKGa*SxKoo5sG$v&a0)Y_l$vHJcp8h<QG34v{TsWk9=ELXiV61c?mUA#34@iRq@}Tuex$B}!C-2tIU$?kr{8&`kZZhQb7g9;C^qBHr_G*<$^kYs0)mCK=<r#(YEZ5a0Ubvk-@L?Q9mtHj$qM~Nz9O;O&*DB$xBdB9s0ppS2*!XZP$!t<vm7-La*gc<JeIdqgDdLbvuDa7pBA=q@`<0a+>V?{*ZW})&h(8{ozAy-zT&z?z?R-XrB1r>b02mGsj|2jNM4$+2j&XjXi&d^;@OIGAieS#`1zZg70Bn|3NQP`m3nq&dHv<f1fW0d5^IfTVh3qu8J*L30j1gdvGW-Vpit&?b0=UKc^xS%ua7l&lDRVJnd!+2F3WP<id+-XFqpsa@WBbU87+Qsa7($#3t}Cti1LJf8bu76&uQb{VOg7Gt3&M@S;M6x^O)xK8u7B{)aL7Qx08RRhUz|qG9b3g$5gk+^dcML*&;iBXpm{54FtmUHlwh(Z6f0s`a(tL9tx3|(t)7GSTTq#UfYlP+a2~|=Pf=v^S+KOtn;oOauAdr`)1qLpn1TdRTY-!ZRG;SNh@DObok+W$0VnH-gL4eBw1CUz^K$UAo$5ryU}8e2YBjvS8U&x0_ySFe1KPtsQm4+xp4CDNUq=g4HN`(?m4#+ONpxoIIERA@{a5pub3{tf8pdfCr#-IZ8qL+f_CrJEc1UCLZOZ#rcNwrWhEln-f5wbsC!Z~&e1YP^7#0I*CU8Wv3f}~C&ziJ6AYLs4Tmh~go6<Yi|LI|RriPeP5<*<eHXp7RU5EKH!E@v^YU}JNa~Zt`b#q>rt878<lq8TncJf(bFro)_F{luo#wvrJ?b6DZ<2@uV?q};@Mu()XvmtqxLmK3!phGGbfzj1S(K?(?U-#jYA(BSu&VMQ_3b&!lAVun};G!xDzuLE6Els`k{POgHbbfY)JTLErOnO;0WG|1ABT#)}hYodW2}0{@Q;LhQy&llVw6=yIwD4X&BSm7maG+>CMBi0R_nygES5Xp)RM4V&i)Em?W-=O|nmjeO!;`(O;F+3P6u3x}6rO}UXxKY~huVzfYItNUQ$$0S0Bl;*#xF9)x)m+WKs)eSB{!Gf_)r>RgQ_*RyWXDw*#~M(3BWnFko+m{Y6B-G60wn2U|&!(=+OL0Y)Esej52UMUUrXQdvNk&QkTwgOs!J#>d)yxOn)ZO0m)6F^L{{Dj0OOXedJ7lLYQe`RN{4|FxtiBV~&ERbiJZ%p<%E8XK#R;pXOy%a@WbSnoQtKOv%lX_d>9NLSYm!l<`J2(G1F_6cYX2-^2t1+O|6udotfm-<vI-2zf95)~uvWdz+($)v|!=2%5<zF+vtto>@FRqFx~kr3?=>rCVTh5Uw?PF>k6k%DZ^Lf55NC$75tq0}Bbc-iHR66>8xxX*KO^7m_t|p8?lE26z&L{G!F{-O;~u$54go2R3W+&IpShK!WNg&aqbMY|*skAOvd<;Xb(IoP<jth5Bezj)irfBz)jw(%*olfU(NZ#CnFRIyoTIR}}_xfH;tS+*I}bVh6cpf~amhsb58pBd2yIE)H@@?3Aoy-B4D-dv$1e(k0$`Z-5&ccLF%{A~V4xB+*Op$1}Y=nb>Q%N9??T^FIkOrA+2dR01r%nVV82@GX9S#?e&hBGYK22KuL1bAvu(t)pf&lu+YhvmAn$J2PQCl@D(((%LaPNHGbMoDprccq4_cw=-gZWJod7O_{I_o@Lkpmo;JBmj_chE1iEB<-`~#%*b6C4p{ocErMG1<h*=)ku88cX$Y4%SY^&#IgfK{$USbwx1dWXA^sfa^xjK?26R*arT?Lj<^+R2w@3gbGUy957ZKgD^h3h>OQ{kF-n`s`ZmP87rbR<vb#C`cB;!jutC~@oviof<DF{+XWf-2)X89-Vs!jmnR4DLCwyN=%ruk4ROiE~s)9OKwIKTzrxB%909J|X|+nC|~ZOP~*jN5<lj&(ZKTa}_WxJ`>@#3F>O@UtJd^xM++$-;$4>kob|{VLFP`BOQ`?>8Vov5$2wxyppbZ&p3NSikxy+Du!<i3Fc<Kf*^`#%(axMmNBg9vrmp8sWF6(qZx5V|zboRv*}m3~Bxem=^5Pd$~FdT{ZDXXPL-=iW(lHjB#(feQ~PP8d$bf&<le1aP^WDw$X;};dCJog%NIiHb$>tITDSkXW<k(`3G#P3J@VlAfQR{({LEJ;hBKGOBNQ9bXHTFIenpjAQn)@P-v-Wr@CkI$Q8QFN)4xdUThrnuIwz1AW0Xfs|T9$^Y0=u7q(m)E+M`)+h}|vP2b5_Q=}qnSN%LTOl@`is;+bs6x78rXq$&gn;L{@w4G<{xUG`y4d4;^znf95Fbt7?7JC~WC2C3ateeYXV%#czr@+qvuK#0aBL~!nv38SzNi!F$aM<ke&RMtYWEifh)fHVCc7R=AOp_i$0$O|cyHk$ZgfKi40S``cRw}38ad}157IGQ#ig4ZfXtc*Z6!dlytiw4S5%NZiofy40=+b-jV#Jl4hnQuW3r9(ZAf<Hq0irGQ8MMNN<tmb7Gu*K$O%4q29oW^*p2)qjK=@r1xK<dxKhL~Ze1!t%ZBAZZVvLV-BkDx6d&ja=SxawHOhB(;=z-+vK4<u;5S4~xB9m<Bx@d&43e(#ffrC7v#1%Mkpfq_?O`KH<tfa@u#jrBi6V1s9mtb(MuL-nThpo8bLKu^P2*i+Y3`62ws|5B;ZD-s^9>?9(G|3WwZ?cYPDfU=@30ri>Y}}Ui*lM6olFFqC08Hm}!cHel2Yz_jIGx$}-yBZ*QcL6Zg7z|1g)xeMS)y@Op(!fyCjiNAS=kON9%^C>)>RU{oG)rzB~BJWy;b;|kBd%?hZU%3k-Z{C1Y!6JoLenmRNzlV=WMKC=OdUZ;Xlm5=e>_b!*dy<E`6&ikcMO-W--lw`aXn(5h<>g^|Yu&A_Xfw*-aW&N^h?a7*VVx%b$a}203pqk`x3uM2U=zlee*4ID~&#kjShCVlm|VLBjCfA^=I=N*3@xkeSB>c%gi(@k6txm?z@1gU%_}1i5l`2g%D!02Kg`Te@INn0dSO+NEWtLf*F~4l`{6%6WwL-W2{^MWM*`B?!@TwNO=E088v~>yP3PA%euun<k_e3v*`iMWhTzzJC{-0`?uG>!{J<21etWHlQ^sREA@ju0nvw&PzEr0(@z-Td1?#jT*uqfTU7wCx^DWTOYc&fb}MVH1hd?NxKt_re|AdjTkbXdMGPO)wjiYg#HsOBR6N#d&6re>r?ntgP@Ib$k(YUL-^;dOGyF!JBqoc8W<UlvX=XVpnxM}O6V7MAsmKx_`#Ow$s`rofo7d0l4=ouoOQlegu}!`dIDuC*;Zh9{y7L9=CRWvuGhQ<zcn1KhR`2uwqL*+?Yr>N?X3!?N$u+Sq*aFoOtw5dg3=*f6%&1~>NGZYXZ-luh^2jn-67<tP!*zdN082FI|Qy(fOjRfiQ(Hmhxl&#0@`iuPBaVR;nc;Z9Q#p2xQtCk#u1X>sX$k8T&@IZb0-HT(2oB==wZ0U-4mko9Ugcr>tIAM_S#ME;0u`nNrs|lybPexq?e9aaL#V?LJ9z}3DjQ4*wg-VjJHo7a1A=hGM*p$w<nmpz5Md)D8V+#u95hXF)a0L46G(cd4-k&AM&eACw~s}sTLk^EI?FYN)N&bSweKM8$2#_RzkSqOteZ$S86w+tLOC5%S&`Kl4iKn?k8JsK%r(>fNB{q9ntZFm1F`Au**a>3KEi6+N>={2*rpJh<`EpYJbvo2#9i6JLr*nI>!tt5A>W+u{|!i%%tmICUwg`WoJ&>Dz^RZMcdqnLy8t>oM0nfBby@J%A8c}Q3)c&%xMOVvJE3s59Ky}^WvsCf|SP8zmxJ?L$ojxar&7S)4<A1gI&Vlv@PMfpVUt!Mrz!B$^I@R%st#4MXD@VSf;ZwJUS>)c%4qB0|jC(Bl85JtP&YGfmkg~AWB0u&5imO)3Sa5-Jq<7TsU><{OA?JebN$z;vq^O6OCQ7>0&{cwNUL_ED-ycP<RyIe4+uIxJKPGQD6$5ts2wu?V^0Lw3hlqm+pq7^?|HJ^ypiMZ6x_a8X?C~{=D!DhEL;o9)P&$4eavr5Ye~Xr;C#z04(vAl3G}a_OH^YFDnhCOT;krTpQ?pQ4!p=6|?qnvX8_Nur{T8H&FIIqsOh3q+s2G_W0ulD+#slNSQ(g$`;XVfyGe8Er`m$T9XL_wncX%D6p|WJFo~z13|>zM##@A3?2~smRFhz<{%gcjz`V{({P)WI$lRV4kFQ{@3_5+K|J`T2KVFLZ**UN@=XxRy>@>`mjra7PIQ~ZY|ubXJddW6e8(~~zBpMS6n|$x9F~NQWr1sh?bIBEqBs}V`~cJ~5u`Ykymb$Wov}C7uK&vv2Lh`=VQZj$g*KdzP?R-O1P4oSQ*51z27rHn&h=lffNC?W^rj1Sa85OdiK6VNiTG71n_$)|35wz|s_F7<ra;aSBB!pLQ$yQSqcw|=%xDJqp9ID!ilWxG@))`)1*9^qvr2xv#@13aslAgl3g_+mrRvZ1FYj^{2z|NmxY@{+o9#rrTT(Q%59%sOWe__nMhT7rb}?cGg_Ea`+EXx5zK>T;aq9ewYSr<j4zdB4%5;?*XIJ?Npc0AYZ8<2*EaxMiZ^pmQ>?r=-l#;6a^*21soD`z(>I$qgfW3`kh&{FmXO{i*9YZHzHSTYEfY=8!0m;^XRIF0MtrfSrMOX}0AyZ4@PE`c$_Wg<Xe_UqBBLc8iM=ouoNY!vOm0P3nFix3j;5!mYs!hqqLwu!BXGiKjhSz*`YD1OV4RBNQ-t#ls#1eaeFt&R<i)t`T$`xB;O=ZJ>%WUyxU5zPyn|7qP(CEEn#uvZ2iyWt`F>zWNX09>>+7>Vk$6FR*sX}R0$T2k@v{3ttryA+075hI-*JRBo_>h3lIAVF&klTeH&U4shJa|YGD@9pgCdd$)28$?Xz`}tVuy#^@AQjW7!=ViXs)m8}IZ9WUuCM%xKZQ<37hh&`E&^r!55T7&sPeX^yq0FRc*^x~BY>HgA&?<o!c>hpUD5iuMD8D>6skQuLmY5m$IPPwsI;gO#N1dNAb{${*?@3n%MC4dceI_pD2ch0e;3Ne5(6ff=6d;?fL74=hl9}DoOX57v>%)Y%KpoX9MWdwdeSS5imW7SbB)BgZX+fAuqA71Z;=vVGU*5)Rcohy&_UOpd9vSw5&_wB*vDX>>am8(;;HhEW!t&dBTB@*ENaHu@erox>PJhx_q9#Gre&zLkO0_YyH#jO_6=&k)C3nDny~{0EfCYmX+otwoM>j#GvJDv3bll5sF@n>Eyt6Ty{SJUlKejObD~jD%yrdjr%cq4E0wny{|QUCfSl?d`Qy}5)HFt%tO|0Umw;5NIj8-5sOZFFk-@KTB7154qv8lu$>U>nZ#I_A%o~M$w!`KdC9*4$9*u>@2IY*3`en3Z<b|x`aFAL&<sWEdi64Fclahj{vjY90ea4dF7P7nbG^I=}!2Q9H&J6_SLw+ly|93GGklk;HljJ09Bz%7y{BV`Q1_t+LrLpZkJ4)sY8S69UCK&m7GEt~V7I!lWmU#=N<nJN#1A9*7?<0?-*~RkhL>m$j_0G>?C4amVB`tNjv0waE*l<Ui)~!_PFsOFhyr4t+v@pjF2!OavJrfhM!pUtr+x0Z~Cw>#;G{aET<qpOK8%eD6TEdKJJ%H9#1Q=y$jG3KoeyEac7qTY8Z#jNf?6_19zcO3H@GDj%%X=yAyDargKs}qG;Q4mykK1>rj;qY??9;rhy%0=W+U@e(Po4z$<vmyQ3)DJ1Re<<r<u4#~F}yOgCf`q<Fm8ijR1V_5t!^rE-yB{pc4#)C3+ci^xPU(vs{xsk=&5qS`Q0#pL6fRV60wB&5E6jdt;N&>kU&>xzGYE)_aQ(`simw27veK7?`1ED1d)OfqrCfp4d#E7LatIg%2;xZ99{|9TDBEj%qtmCaMz!9$NBlflrGi>EqI4z)3YGZ;|e9aYc4U^0EI+z7c`1GK~KA!y66l)RN`+2f7X7wAH1cqc=>sDg-YMB2qh~ZaH?`688Ik=HmPsbHld2lQ?CeQXfebm&WJNN`kkAmf3`umiP_>Ds_uPxH4azHOq;HF14v$|wi^0x!m1wZH#}2yHOUAhJQW@z*u1-~hY8WK``C3eJY|}#kuhZ4l>C3q7jtbzCCt*)_}&cYd$gqh$$RD=j#=j`?#$9*vHX@!Vbhq(=&_2@FA6j~a}`S_!o1JBQAp7X-hgd)#xrrPoMh)n^F#n?(x{5<*;*t1er@KThEYI8hIrtnrcUMp5Jq2Te9z6GWz${EH5_mP+=b<OL}QZ6mNSiZY?g<K&X=RaAW0g40)vY8EK9W7Dsa=^kVn*#E>{G5U@fV+nN5$M7CS2f*vUJ55sDbEEFE7}bCB_TSW}=os|tL;qIwo_PW;)5nAP@KOO}Vy>&Kwr_sax+B?B>p5Xz#w7<U|QLLp(K&m@%7!@G{=nt}LAFFGW+fue*fBoR?sU?({%!Z38L+)|su763Gz7W32OL+6Ml;G7^n0(<^6;8G^|F36W?BLP7hDRW&g#MJ~O_*gdUOwLZKC=oM|C>Y~zly^R%$0SR%_6tK@Ek4MRq$v)9;A`)R=svo+{8agk&&rs*<UT|}owo(LunJ@T)%lQjcIAMr;%45F_@aB_U-NqU6b?x+(gjMigfdapI?EExQQ1U$7O}3{5bZh$^rhi6`mG>jiY_F#94C>e;TXKiEFNlHJZu``58{nm4wX;f!MTADWB4|$ZNdyPd~{HiqXL8|aH~r%oUp`lsECz&SZ#)6RZ3h`g+8$o7R%`Lcq5%E0S7Hx?o~DNh<&rCSj1TKx0R3>+N9Gtp#eqcZdyTWG{6`l4MGq%_H*b{gM)(h&l{{|iiJE~UWZ9f0leM@iFm*b;2P)9;gIQ3Yh?&$`eG>PXI1C91LAeCz+@MT9~orAVudf&?e(+=aEE+(d!*cq$A9RTzrB3-JST1_L#m8Ze@Q%DJfO3vbo)Dqp}}o4YV<12kc_linEn{YP(vH{f7~fv1NULJ>VFzn3kt0t+@hsZ43R)RIW$^^U<kQw*+Fb}KEGH{TqmojO&sSqejI1u<TpD#o(xRZI+c0NFettlZK2;o2MANI@^V{Ejv@IIW_ICr*MZYma8`7>OdWy$<L3q?5>3v=s~*u<dt4ylY*1{{Yo@o<vS=5Ay|DLP41Jo=nAZZnLkEf13+7&yA})9V#!h=>(=-@N<;?#oCH^7q!?X_(%{$;_Gaa<8u~BD;CPyaf2A9h-hAAf5o3dG6%&<y#MP1S8gtb2WNDbLmJ(tGJ;Jb$M`Lh{O)wO^r{0;QC!&BD51-3Cs^nJ^2nCR<_z%AESnnopnPELZAwK-zKlY~1>$$wWXIpG)U(#x|Gr~}o7z-nB`>^9oY)^t2MzmrI<VcGGP#d!;=R*RgT9lLQ-ux`C0ubpn_XKK8Fhw2SYn#F@3$_-rBgH?C|+Qau8SdYGF=s5k+UXtNlh%9C=t@XF!lInS&jKiGa))~-SQ(6EG6Ajx6nSUc{+S_sZo^j2_n8kj98-fQ1#_|O%8B7=mxeND4;X#6x``SGoLRfw{(8SQ{i11&v*4dmxRL`nc_bziuWUTAdxBg^r2-w{3cUXT$9uHh+U$c8?ix;nemJv5|!PVpf1|lMjDj$GKJM_mLQTRZzw&Fo&@z>aIaAGYbE$ougqP6Z2YFi4uS9_?ZN#AO_Kcm!mLuD$de18LQFlct5mnYilc|%ep8gNOui9~Gu`#suFhD;MOMNo1pTba`dje&lVHJ@PZEwfT|M)}~M2QGL|fF2D9KWDt6TLBK*j<XgKr)pft>zajWR$GAdbDcj3N8y9$sBWZQN_}K>N3+b$Ov|#eO;wyxh6WWx;6t|vfv2mHp&sGUKb*>a0-~XZkiLHzYE3POl|SxUc;q$=>+5I}of4lGe1}5rd+*S1h1ZqX1B{}_u+V)A;W$(z@lXS#zNM7)8P@_hIz4IAHXV{JTs4fI5cInWfDeT5(CR=2pJk9183y_o6_Do7JAS1YWS{Z^sjhXd`mS(B(Ke5$Z(jpcjA5z(UJU&D>jD?!Yyk$ORyaP|o@#50t}f~Ni+1~ABh{HN5vYMI%dWSi$4bJkK)^pZz9QukG0B+z6}JJf3S{^Y<TOtfy_<>@5A*1;0dE+R8&#ZCC&*Q%M2DCjxHb1(EKgs=@cZ*SIyBde?bL(Ir3h7j8@!<a3yLJKpW1^4nhZo56;8$3z-I=lELKXQZeb)Q^yq|g@4+*+O-EKUHr*?9An^d66C`UrnAf29I+Y>kVSX+i{=5Q2ioAUW*}*$i!%eoo&5V1%nMl)FjufH&dQ)sUo_Eoe457X`d*rk}G%OPx4h)OH6-gvu#J*j6!b7^^DjK1y6N(AkN-gP_bzw{aPCKC?nNCNnhbQ@&;73mm67eJ}v{&}+(!;}T1f*w3t>^b2c>tD3L^sh{8|a!}14_ApE{j)gQPyS%lnh%VNQfjh{Vsx*>`H$xMTpC6z5moT2)r&n(J{8Si@=m(4&0lFGud<LIXf#!_Lr12SZr|)kUa-91bOnXRds+fn{@y5vjlSdV%5zG9%^$SY(1g(eRNBipujpw30p;hI|4K=JrQLpuVDCIpa+w3tTg57(j(pcwnV<{j%pPWTts^glF;G6SgeWivL5DeS29EkYbB!0EfIhn9bN1|01n){F`FZoPR-QP1%SF0cp>!CmVE+Ne*vKBg4+)Bmc^?bGxpm9xL$Pbe^vbzVmtmS(r-jZ2HMpWE!T?XD^pPzkl4c*1Oj#CNaq&o>k1d$FX7_CNvDqDjQ{^hw+e&HzLyz68ma`~lwjX6g0-{7m7W6EuW8Xy|A|Vg#D*cr$vqx4gAwm<Yr__^>(+r#!Bq1cBAK#cv5yc^re}Hve9Lg9K7-_hNPo!VDa~C@Pn`BYm(5Q|FR$O|l3~a6z=}QukzUw>U@IQ?rVH%PuB~f~Ui9#8;u9&euSd1yq~(%EW9{51(;m5u2?xDYKkICv`nCe0|HbFF=C_HG(`}A)6MGrkM%1Trw&T>*PCeq&n0C-tg?<o4-8lkd15!cz5`HwYZ*0ab`iQ~Qmbe-gkGT2Zke9FbV#BMKiEV6fB8LI9Z4Cnxu!N5kJz~GR9%IbsW2?a#a4+9Ydm5%Sg!(OYS&T<7ktn#1c-|KM3n;+n;K?E|elmVaxCQpG5?wc)3%E~>-kre|*V}k=G``60BU_3ls(~N5h;Hd!%yyPBs2P-DFltOok)0vB;b%f9=Z_ly3B7n~QU*c_2-Bfa<B&Bn1zHIQCW%Of77zS;V|ThH`7|1cIKN^!HBQ?>b7y<L?uK}Itabn<$bc*!VwV=kN<&7%89w7pasiJeT3k=CX__SF@>xaMz{C;CY@g3jje1ymx>K)F{QL*u1LBMvTg|*9`CwaT$cnt2LdPw{e>m09Er48!A{<>7aYA0w=X_!NW{Ww)Mp971v{a^%S}`QwOp!s2YftDTR7YhJ@Shv8i^)vh)ny+=O94BrG=(w*WRn7B6Vj@=cdH^xwxmL8&M!?pQRtI;npJEOs?fjaRRgx-$)a9^_u+q0RP(6T2I!DJPMs^0eYo*6a*aktB0N)3ib<9F+v3hjD|9bFN$)}iY$O{@@c|H5P>V-aZDZK8-U>VlXUbcIWuFN<)>#4)*$c4q)>9yHPA|MU?dI7V77|PSCM;jv2+mFc1x>OF9y<$^;mX<GOytt6iy=qAyFD;b)?ge$O%E8ya{Rt%!&0*(GvS*v2{3}9l}a|&w(M_8sR@l0RJoQB7O9^@gHdSDcZKUH4%=7Y#Kd3n%c{;3W^b8!k2b;BVo6O3r?0m<ds~Il{23<&vc%G*-PoyDN-&B^%IZ|aYCqr#p3q-37@0VtEwWN6kpw1dN(&YDv?fI%_PYQgGR93hfF=zjftP<ll;Sr#Kot%}00hE;*h51AZPv~6md-**p)yI%Ofd750D2(6%$)b!X=i6_)BE4Y`a~gbjoH^bUNAzH;a$;YN&qY-4UH*j9|Oy|(Ok*H@@MkQ#P=8Hubut}h)IY%e6O_x5&`CgjC3Jx2GZ8Rf65g1>CO!wduA9=L|Qb8zgkFFJs&`$4eLRXQBKJ}w#ZRC#4c&F<xR`DSHPY1p-z36nUgWfn2V^^ONj1Wu(7liF$IWB_MUnPx*D1_e4ajLZv0yaRaQf?p>#yD<D4p%{g9?J!>aZ4fXPp{T|tpbD=)x1OAKU&v$#r;y{5=@MzSm)({G}@)LbsQFNh7-6^)P+A=QG^z^y#ToSeWe5-*dY42n|~(7QW6Qc?aD5h~{Rh-u>CbzqXkh9medqtd^bevzvGIqL+R{{0Pdo8^_%er!C&K@Q|LAVbRJ;=|7-6%}vRr7S)fiW0HUFP4$sGT(uo!v~=3y}{xQ5d=2GHs#)IP2dy^pSMOB1Bk{AO5Vy7o#R^tMhO1Sp(47C^o_s6^!;XDBu;c}2U0n!K9ndMk|+a=nXsEaA0t41fD2{ZsiCxjN15-w?qXW~6Tb+_*@CN9czi`<SdV73f7qV{=xaiESARn2VE~j+%Jf3_%AF`8+GrZ#1xAQ5Z0L-oo?k?4wzmvSCbd1u4}2cgg8&}T#Y0{oX`%ptBBuuCyL1b=jd$$Bzs#v$;c@T@Z*RK$<$Q&VXJ&Olw#1q`L^#~)G<B}r4U~Qvt#N3ttH+8jVQ0f82cDl7%x^X&IQ{_N5cLtk5Rh)B%Wt124~0e0PPd1V1h<=wgVt|~hJ`eoUtO7r38sTTZMBLYZX)pA3GV)kn1Czt;JAuG<|fq)QO>8l4@;NlM!1jFn~?mq7Nmp!D}6rNnfJLEH_`ZTF|_yXE}88@sQfC(G<P$hn(@ALqvG~GdV_A_pMWTDA`ZJR+Df0|O%IWn1emA$zTi?Qa5AJW;`R}z0nN-GD?NDIG#!;Jjz%jPJ^Q&__Bgm-zJXqlsC@D}A)>Em)cJRcYRYRVNNRd{IRvhhr~=NW{NNa^wQI!Yf1F<X+tYsXcwxXnYYnmfh9n)Kj&rM!{xv9cSH{0g&Oj=ymYKnv_fqp$d@+@<BXRCWw$3!#!oe=733r$-mYHkch@Ya(AOEZy-a9Gzhm?MlsD8oE&r+EqdMhc9_4H*G-O^6MvO@0pTn8-E2%Fx>CQ(TP-kE5!LkY{$yY<M)^c7d&erAD-&GuO(tF+dwBu%meAU#+zbuK1mtLNCwQ@$XdFRg!eZ9E-nR$zc*G$HjAx=+T=g{-f}X}vOTYZkm=(xwv~e!Vw6y5f)%D={rh{f4i*6}q%^py%p+<+;9V>mT$M*<DC_jhx=H`wO&S51nNp8*bO)e=JwDJW_=;7s|yoIlejf(5Qo#&@e2#o*#*$1uR!z<cxWW<W4oy7C2)R@Zg?OD1MPXEjn@7N62`Y0o&)qOj8!v;H%F-82O=?dGTS`Hs$CjI2E}gxhxwzK@_F5Kz8I*1xhuKjf?0aAM@ldd<rYLHzK-NiDJR0)pC!BuAo378fNY}^gN`?(zs30(EqKoDhJNda#=KNT6;?iM3JMeeZ@THKfaX3ZR9)q^wTG=90~4U7KkSeX9!QWxmcGxEWB!aC0k<t-&V-B3o)r&-W4!cQt0X@_7F60rl=J~++XBSVQuCQ504`8_lVSEcbK7|*NY%zM0K4aGjh)ga^Oz(COK|!>{}e<e2LNAg&fpz`GePt>v|B0m%LI!yD`cZG*#HpT|D@M0P$*qgshS)#5q6nsG|fvnf$Dj+^~t)Lc^+9B2<2x#6u(?A{(J3K@o=%bC+)hZc5#Qr<gJ(-rM1h6HV=HSm_uHVy>F7;}cw4yZ;{R0EPqfg60k3K#}u~Wi(g4DMx31MWFwoXY4ezZf8mpE0yhYr=HhJ#fbH)sAiK%+m?746QGA^ia>SyYg!sSb|VC1u`}_!0tgMQ^ktCnU=I8TnFWuxV<udO3!4d{dhMy{ik@x8@v`rqF2(>(HVOZIbIwji&jUQM1sv=OcV`xsTkK@MdFZd))u3uXU)^A@4@fdfC=Nl+Q-SI!oavU+uF5e}HiJq^J(Pu)<ni<_0t|98H`saCi=e?-BjK8*y$TvnFztg`hGWcWyKVsm?ZuopNSo`QfV7Orw91`Zen?LnoMuI>9vtczi;&j+4jHb)k;Fl(vYfg_(IYKdPf$}ljIsZ9E711Go5@d=oX2|RcLAg2*$!BH4ef|9$>3<N&Iwlfet@ymKCyZzs}4p7y|qcIDBZ;b(XDtEVj|f&$Zz}IdQ6<)$UzuQixK&`|8z#Vy*9$ec(c3o7+h!6-KKw>|6>Q0afR%yB_0ELzQL$+oox|-?8UrEfyV*>W#+HNrC~V+y<@Sri~|nO@0yFL6fKfMU_&0#wM3i20Nm_>l${M6)iQhswCRtc`h=<8KcV}R5$Stv?eMYo^jwUb^Hp&)&2a5HBh4f><7&K9^Kk<7kH^#OjPJ|3X)|%LMmzTJKcwyAGm;1*(|{0p90Uy~i2%nPkYm~<m7FOsCVPE+q5D#{Di7F_-H_XB%yuhp`J&M1<9^Csn<|%6Em)HsrT9%!{42s2j9V?o3o%_t;zdlQ-GGr)uW%t^2HaBQ3(LVnXOz}&>m80H2O`QOjrjj(_zw(OT$Bs-ppHfvSS0#~6+FZaL>4HS8$FKn<Z`0CELsi*wTWmqc^E)!Jqm2%9b?5QU%U-O&RRIw&&?6Spp?>MAm@t3XHLI4#zO6m=x@W*P7aYGK&{2XCjvgTSWk0J4g9gU&+6dlupk=nwo}RHp(1Z6f?J^S@IaIEtW&XVcExCauPb0{1gJ*>vCc6Ccw>+irg7~)$~tBsgon=AkEnoi)z|w!7-Ue&KxAYQ4_K?}PZP1{@kH5Jn(WnkVI3u^{A}X<asr}v*zvFVXZ+~BbpVfI!heKvgkf+v2G8I~tt%a01ugRyL<mC0E?H|T(Lo!fZcCN{3Y(sum>6mG?C;PoLmMi_Jrc4LNLqf=E>zLz;B_=OuLnslsq$My>AQ`^L4VX|<$$T??rfZ-Ors^8oqGB;nvzZX4td&Jde{WLdj%0Bg(!BeWHw&BZ?4))o6@Ba-wv{XlFRq3;D2fX@+EB<?g8^a^GX~<Lqv{<SfK~-m+Mm^Z?qrcsgca6#{DHI`Pa49H@JTz)mh7>NEgpT%O98t(MJF~@DR*lbp2nU&%dSI=|Za*RbH_`WCL9y)Lo4>R6qLqKW05RdyVUU;Sr5~Jk&t20^U9q;-|byD$it`@r<p}4iNA4VQ^n6)%JmwC_#I(3crya;0lsTge$xd*5ho`0n)%73MYT!B*W(K`5F8Th+M#VNB)~+plkBT##si<ta$IYYDKk*yg@LLWDFb=P<ci@U<AP^y05*|G)=4-LK=JsltsSuBnj0@^psepUgvt8oHsFOa7b-s7l)hj(xFD1QYctIHd9u3+64J>;Ss@llfAn~E^AXN+oll39@aH7+`qv*O&NO7Rhq?6gP7-xPoLMA;*sHZ7U2U}l?+RyY~BuPb&MC>5u7<wQI!+_6+Cy37wtEowc#Lcd-Z2)>I_5F;+lfE*aX@_G63b5Ncn*_6chrH*h>e1i@=dnsO4AOj=-)|546~xC4Vc^9iyw!<Rd|@2^_dR`03F1JYK9)=?JN%D5#b`7Se<Ou0@)-?x2dam;gi2L73p153WM5!ZmyrMFv2daD^;7qQ%B_iqj*Y%FNu(F73fCK5nq2<~Dvu8|)N`ICM-qGI;ReT^Hplw3fOVQXwK!9ySUsY(<<eoQ;a|S`-{m2(j<`B-AJnX&Ls!tJHQfF0K=-4mt$@w_;Y>Bc}3pk;xJXom3F@Fn+4GB=(Q_;Sa60rQO_5W~S1fOQ>+I45k{GB*Z2kUwFooaTycOqFdMcfUJB3D^V_NPRXo{N%{j9_|pGF#;Dp{c;_F6;jCCdv^X|DCXrByDICsLAEQQn-iPbICxMnSa&5Q_brfezd+e#zAq;4@M2PJBmSk)?LF9;AdPNz?ii6`wz;uMxkI)(#wht`y_$72+P}jQG3-R~(mT}tfxXxC2sDO>b=-N;w=tK0x={82~6^xyhkytsKnBdMX*)X`wq_V*>#jU%=Y2ofVu&POfXVk8QLREs!GU?!xda#qs+<YLjE@VoRl%Nrvy8i(}GA@YNeFMb=)|n<!%l{zfQvvWG1+$4kN6PJN2{%E2sy~C_Jj_7f+0`9oBE+$d`nxpRyJ1_Qshpe!HWsj$`gUC<d;2zJM_TvC8>U@mOR^}nmIS;fkml~R%xo!IpG*LCCQITYR9ArsF|$sU{eK;By|^SxaP-YyMzH!R;Gg1)$+%0F=T#pQTp=u+N&wtN_LZ2Ucmn$iA~6Icc~4K1<eqoTwoY#<^9!h8+jRdTXf!LM{}o^}1&k+LwZkjR1W}KLF()?KI1TT=OvCeax`R;T#}HOjsspC2f5_1!f3k;-@L|bH@@UM4;V}I0d`~{7=JqNqw}ZCBiwsfiU#9i+ea;z&#&%PO@THj55{PwwIi~s$?B^k9F_BIYY7oowqXbSr&ZpEsaA@?jyi;*b2)(4ws;7CDu=Cv~F^iY&)(VGC64#0!WXDTdYPKB!Ik`DmlD`OQr3|hiz(DKR{4YZ*nG(E^>)0);GanndPjBSURuo-+^sl|j(D?cTh9Whf&`SVJcm<%T;b8$KlKXY}Fbox%{zwT1>A>YH+Iwl6u7E{)iI_gsNLP6ibCvwfN>WG+*y~6O4YHV-{wXcEcejXnFo;AjE#;8N$d?sr?hgb&?}cYJm0P7@cAsNQ-qc?tAfONlKHZZR`_Z!aWnMg-Zr#&@Y=P<C<4Tg_6bTfBoIA{=G*kUFW)T!cWe+uTK~vz3EAGUY21Scpg$8lHlo@)2DrM@*5sx7^dK8M#kj~BMvjZw#pG>A4rz_I)?^{2Z7`Ja}*dR#)Ry9*PM<=~BJUEdG81apqp|dA#87ZFhJ$}kMq(cN;;_6b+Cg?E<sI-EAO_C-UU%;8@1Z7sF8Z9k2wfM3zz>#^C283hlZ9vuG@G%G8NV5h}tCpkbik8GNGvu}F&s<{_TFMd^RE&bGSd$zSDxsZ_-SF#tN(*a#;xRH6L-(Y-OB~^6ag)KEKb{iBL`Z>jN7d1J|2aA<Oq&@VQe9f?o{1Nq>i`Ze2=@m9$rKVma2uQ)Kk|%m%Rh@=qNE{lTjal&msS#aD&(V*diYxZp^}~X{}}q)MDI_*E)kJMy2lFC^!k838IrVhW=m~MX>e%{T91N=uO2V)EI|(uoKIz^k@k5(NZ79wXdRY|O9dMwz@M3N-RV~DwX8Zp$Sb8AhH;SC<%%SkdIX(SS1NrtA5o)}_{ta2m5Fp+*eEsHChlJX$^#kjc5a1573C*jCBi!qVQ%iq{7z|0zu@1)dg2fkzycTqNjRKs%Frf7NeYpo6&Suhzm|7-@~hGZg!H8&E4XRHLN?kld0|A$vQx!1%Hd`x&OLQryL9d1{U+UFEsUI3cpV9*WJqg<DkbjzKO$ZAgxTchp4~+{;lm}X^^CXYQs)x}12agv6`ri!VuCdh7i?LiR_S3BV<$O1X%9tQLeLAlZOYEAQ{7Tll;AM!=cy_pMt|(Qvk!5s28N#UcQ$%Hu2CL?c+zb<(*`G-^;|6Bdqn~&o}m3)456^WsT*=bsoxKYS|x8cF|{~k38zv~&lf`eMFFupW74Ugpyo5(s%QqM--A{u<k?F3J<z@g|Hy^}$>eJ-JL=J#Gzs<#W(c?#0L&7eEp!tD4{mTfhVl^WzkZ?oaPrB7TUL_0KvlxULi_y^OoUNh$V{9sdW8W!K0>QVIXLy-{4pHtG6o6roM2Q;zsGBeZ5%p9yM7QFT~GkVs0M?qAu6S1W%E?6*f7?g&2UfyZu5)44hEixM8%2E&)V4%EinLoYBXY#!xy`a6uCWt%CW^vaf=~Pq`^wj1XCe_W!cyd$rb352r}e#V`iTYxUB=mkBo=)(O=r!45?A%((RO==Lp$=vD??mk;4?wT!d^&WlJcAQ;1~!Sy^AEDEYTs6T|JkI>xWLgP5u@J^iX`HSqe4`xsJ}CAbh<)JQf74#yAjBpg-;#<e}Q1B<`0vzTBJJFD!S+3mx1sz6a^5pHNYwS(lMk>dzIgJWx+_si>26O`P{1^#edz9E+jW{SxETEcc+a{$2@?11_o4(tf9NZspx`Axb_(YIkI%w5FyLcdjdv9<-s))aC@<LGkilKDtu#TZf+2DH`P@ARcs`bozlGME2-$YA@O8Q&;^u>IHI#rIJ3(Wf8!rKzISjfIBf8G*bsNdZS;lOO)jDv!k6v86j@)Sf|zSqWy)wqvU~X^Ds<tu^PJfCB#2h1rb;SE}zVJ-SgNe;_!oN?{8!`|!42F{^G%u}>am4})o0qs;$r;n{n3qMQ#vG)OLtYdoLU&J35HC9ytUxP(Ur)!|qN#tcCHkJs5H`h@#2V&&uc|MI)w&I6xE5ODh5h>hm`?T)n_E_dU@s(7ZAW7r;rA+j^*hisv?uUVg}!(yNT9>xyk<IkwZ&xX!#5_Y-_6Ehey7KOR?w8rbN!)QtU^3rmyX+Ok;-m<(h>_IyCjy5O8Ebs4YGGQ2kc$wQ~%u6I?Bv|omdP%Mh&^I*`m>f)Mw_uFLUKY82jyT3)40Vr;*I1-$IX+bw!FMJefn?~VZcBUVFXQLy(_m3vf7C~JHbh0OE&u2-GGc1uiMDobg5meifLHM5?fLZ#Bj`G4MIk4C8abl;d!Ai+1L-yOOFss)+bn^_I|aUJDM|LqC9_zwz&OgEme+a|_mH^QP329vR2bXhLi!WIAt%YqumQ%fZh)tK<6%v~DI09P`ztialhqyjtZ?ChV5qLt|Ir)G8gx=C`rc277sK>eFf3(2=}((5n3Xfec4X{5C@Y>!Pu4YDNG|Vv^Fq*qJ--}Va7G7Hf3<BbbY+oYTe(ko>M;zTWPJ}9;+{2zgB~3Ey_xp9Zw4mu2g5FNU5{j|J~T8i!NzQx3=o`>5>A(t+hOayO@pn+3*s=dF);2E#PHN8!`6Q2Sc^SLWEKSf!z^Io#S^|-Y@}%!V~VuA%f4V*PNX{I3*Is9tDX@=hJ5qMS-v&yYefLR>?-NwEuKmIxFfC_K9{4N#K}jm&S^?F088^9n@e9Fvf&R!G^F*5nEiH?1BXd}*8>Y`4FD;nXZzdg07rmC208=-u+DJDqn?Qvz#Vr7UO2qNERS|Ehd$PuQ6CZ<aR$y|k_619PIH>XM`l#AL??0xil%Ljre-oHsxw7gZL&zAHp2U~fjDxTB#TpMOYP^spz|VolEET?yQRUcue(nS0`{vdxlHv%1IZ=BNur8{Hfck4<5|p;7*5yzr#WLvYa2%LQcdFX>t}d)3HF7iu?>EEufu;_ug3$~6`CK<BOOylxG}vQQ#|-vGjdfI!?5?LOUQyCpe<=i4b5xlh%~TbjexzDu&5DeW!^Z@Uq$c`e1^(Im?g<bm%0K`6M}trkS`K#pwyWN6l_aNK`fh)j}CI#mUhmJ!2iFz`xN1Fgf8bPdA_D!z^>e_67Q8AO*EaLKM$saw&3P<aiR>tBh3HtovboRbl*TKv}$W|IsUh#hBCLNM<doF%A3qAW>^AhBNxbi&MF<4Zkqw8{^LapeYeNf_JIjdm(Nu}Ot-3WalS=RxyMKj*1V?4#$4fz+JLslPwfAH_=l1<bwuq~FA;rN6*G2NByd}2jxHtsC|g5*qB9L-6lEEIwufKJ7SQoyTZm}5hbB<Vi=1~Vy?)^7VFsE_Ra4r}Wy&lQW!DZzCVgwolF^m8B=SAP>rLSg<@5M?@odjPaN24b(WJwec@!jFl<|MrM4+i8vJuU^X}=^hV}GS*Bp(VSyCbCsDFA4w)_Vet&>Gh=BBx%)ju!XRyF7>yxrRomIUHXW9C+CrniJO-=D%IC2|c0XOwhTTLxF&AB6$18@TD7(@Pifec7-#5H08`TL9mYI!~d{cT!5nC(oU`8cmh72@ZC}|DD8tyA54>1{2=}CMh<7s4d-Dpn4#owXXh9ZZF*WB0M9aeyb*jWAXu>S;hD>|x(MGrVD|!)jD-lQLet@17#H0_%%TI)qbY6!o-@~HZThdrje<3mML6!c5hBoq<{W1OxM+-ML-Xim;z7n*$~BgKP~(SA`d3YM{Y{(6+5CYmH^`5Pd4D2ibzf0Je7VbahIE9hABNL4ip>^;n39Aj^HJ9a!4LCG5;6kavsH;29Kw0uMdRK_A)%rj!;aJ0!3hmVPm%t9GF;npQb;h*cs8L{+_w=KO}!VQT4bogiel6qq3#`^TYdb5A_V;&C&Y|+{a(0^(97fm@wkNw!BK?pZ8RtZF!}rrA~86@QWZB=I?2r4@u(2m%g-W%84j38+0?P>8CP;DIbFakCTn5x7kUk%04b-`P8RYk7Gb@lm29w^mxJp3`Bd&{cL~v!OB=(}Qw&DWiC~oIG+dNFRN`41OJSnt>iw&s4Yy=}l~XBWAf~Af3@+sox<TBCYSoO(2b6yxwD&!WHj_*$d9OE1G2&ki{b7OVBJ)ISHQ9A>lfr{#GD_e2WG2^8>ia%X(%1%b6^X@B0S8nuKc2$R60cU%T5m~7H^|8u1~Q##oY5dF+w)=0^9o1)#L-D6D!_%=`#mnUkP%SQPfu|Hn8l>aa{jVa)VCn4I`OI+n$qP*)LLfzJ2Z3%5Cz$AI1O?UeRn{Qgf3mA=NUy9vdyFGIy#bwV*D>z*1k`qltM<}l*&4;2ntVl$jvSMREwSvC`Vk$)P)^v<lHJ%{l9ZFH@mSL>Wl`PhIGcc$qf6Pmf6%bdbQ~a(z@@GsKP$@;8ho?FcVLNQw45*cNz#^NFy-Y7|Vxj<%3!SZTiCo$PSOAO5m;+6|C-vH4%R5-Z6ltZOvCmEZ&)e`O1}A%n@oF`W7uxLH4MBzsa|j)z>SjC)pgk7m8L^`g)0T>HD#?`IZlr>#obMbHzrG{DWq88hW*ESFPZ?an7$*K}eCh)T=9=W-~xAo=cZ?TP-_s)ENzd981zShOaMW7@8bWck-HgbZw=}C*J+Cg?6{bX{1a#RJ<a5`4tD=ea4>(vCSHzb_fFCSziuS&aN4I59(HK8%V_(?QQ@L;SI|P!TGR}S&gPW4x*;nl^CD)_{Lu^`|>PCKMA<KA?~C~pB2lwlKRXCSp^Ev?!&fNx+@I<9wjH}=2K4q(RU2m;Lwts+NXVf&U>UZef>fk-ho*rzdR4%H&(t?)^~|tpNR7XWD%~kYtcieOBqtI5b_#cb+8djAHap+CFV5_+I(m7j7j%G@3}q`R2SSGrzt2li2Ba3Br;_pe+ut0L7^r>HkBrRdagZMKiz0}Aj1&Lj_sbI_H<q}4bafjV%5nm5v)qa=;Z{fImRd5Rgyc9=ODm+FfBsVI>$Wvbmhor(WM}+#UF!FEQM21TfuO252GHBmx&o~uH515ZPXj&i1J)VR|XUFHOq_zAk=n<ixEQ%Lr&<CLn^E19ti6r>pQ{RM0Wy<YgveNtf-PNMj~ymTUK#AIy3+@o_WxkO`7q1#;5BUoXwp<i<DKqaBnRdjPtNfmK}#VSBRdJT|3*~`Td5LU>{@{5b1xz>vw`JNMb;mR&P{2E!HhQ)5D`ecb=i`mf^rUITTUfM2U`SryV)0JdF77CncLAB=ypq)=9I7yP#}Jl6{p-@o#ZQ;AP1KIKtXQ&NX|gb#`k#AwwOwoj^R=@M*>a<YtUwqd2SI)i{Egt;Y8Lcv-yKBXQJ=5_?GeSvMMTib)cedyg(RbHm<RErt%s)~&eEp){_z)H-YVEN(@JYzRspq;e(hnSps;DH}Dxvnp9m-<<O+y^YF234{uGT2V123K)2eWVUCPQOe_$EDnSy-2-n6)N3m~Y2;kC)dp>-oM(E0ORd23%IEIxvY-dAG8(A^ED)Qt+Q<h&IY6&^yVuajE!nvrBd$S)nH-`|%j)1ay3$#Rd>DQc(nhv+R*K%p$tm^r*AqN<1kd7y#k}OO=JtaGt#!^{$P5#7nTTUk;VA@~#Yy6Ee4qYmt1uC^uR^V^DTHJ%vK-JIBEAQjs2M~@iU>c3*i*~nKjBEq2do`wh+wn$ja21I_0plmL;7;0NbM5I{(S)~zzYErf=k${%-?Oe4?3s?Rmlbn2DEczb%(5vo|igugfy2O$kQf~ojh3RE-KlVzN08+r&&(ChW9Mir!}c6NydV`g*;5{H!t$-r%qm=A_eB~(Vtw6(6oTFBFoZk@M6NY;84+m$WqGLU%owv8!BK|oB7;+wo`WNBgF0CKe}PDQvClZy8`tqQx_03=@=AL9Ix0Og*M`*Rm%#9zN8Q$EsrWRc`SxL7X0xSdl_1h;q<w3WmXlV9)Uz-N1%i$MNMhdRYZB(Bxr~$<E3#vJN_ofHPqHN&wvi1oycdJQ`<1)QwM;hm+~r%G?Q7B=qaiUzan2RwGUxj6?x%PLsxv!pX%yuLRnPcmo#DmL&ALMkl~IaUI(?gPzUWugV;vV@Fsv$3;FWoIy~%G>Ko7T9mEYS2>y83*!(2x1+Ti>j~a{B3+dUG8IOq6LZA}p{_`>O0o{NbYD^~P7&^i%H>ZZqO0uzrQ!VP@Fy*-2+^vBCwZnLtv>2u|W+W|$T=;>v0T=eDJrlE*DnNVFZ1?v&;JpsS=n9#{=3*4PP}`?iracFjWK&xR8(+(CXH`TEs53NA){2Lu@fzAz5HR{PQvy>${iR(4ioK#(`k3^xDPX|Wj+0B2?E^<dLPaqX%vW<-<KzY6#iRB*3Gr-wG(r$_pQtjW<+PX;<5_Zh-l20ygirN^*Spvp`4h#(EV(1|UAoF-sO6ZuKTN#mE=mK15MLLKotF^)t5lMSB*j;$_C~#f188}Mfev&fm`8XBrQjN(WVJ+Sf%~&kIrFl@THPSdRd3^8Ql`uvjMhU6Mb(JITRV^{pbJqL=%CmhC|EJokUZvCK~e3{(r@3!_LEInL&($5Np$0L2>D>+AlGm-%Q(%g6Q-@G8};u_ym#D*g$bfy>U#`bG;Ny$IEH+;$KW)<<Lxd|;+w_f^Bzn^<?`=sJ#j6!W>AjKdOsbsS3&qz08@%F+n`Cs>!2+Kcv2SEJI%A7YdF+n9;GSWDWlSqMX@IFI~%M472Bj!E3$Db_W0#?hb~BG78+YYcC3jJ2FW<&pICSe`$<Eqw-LqTa7OuJY;H1eO&zF|oVcL6cvMxlNbRA50Fz!IH~BJ!7S1jl!SdEBrryd^<LJgm&{c{v3t+Jx@MAB>IbdDVS@)M>(DNhu5n)gl>l1`wW3oQ?SLFiDt14kXm#h^B%>Y0h&=cZkzV8;FujNV+A5Sq6{lKyk(+Y>sC4nSPLKz|*cIx4&fLe@qFSQnPP!3p59~+5b*CW5wOYIiYFY7qY(_#K1N~*%Ee)+AD$(nM)Ruwn5?v1+zgjQbDo!S^}>draJ`U2@_+=^t@V4{Gb{Y@K)w0Oh3$d<xF?TFg`o@ws6kP1lZyxZAuH&=$dSzigfaY^EdmqnOeFeSGb5FD)7MvCJ~%(5w$E_aSNP6y6L4$=M1r9BXaMM@N0GLQ;$La#$0vQV~;@rlp`Bt2g!R-V9CLg;~k=~Z0~-6s@jtTzU5rH_|@16o2gRr%uw9rkx1Z?dNh7M)^dEFL!M$ojcQRC9=O$hT+<?I^9;5Ex+h_<usUT#e!4JSbqQx-sr{763PcNv5_&F^oBU%5@x(Ml-UpI8R26)C(zQfQXN!-SCFyzRzjnHWvw2lelVwGhoHKj~jjIOMo>-9??JbR;1YkFTWHWWZQO3rY=TOz_9)M(slSpLr%cAm>s)tI)>{+$vl>bK_iXemvoA3AlDxcdhIU2tEACe1CDJ)^9wcbh?jG}+U;pZqZz?H3vSBeX=fT=)WR4=x-7L&<?tG9&}ah6r8%9z*E(dZ!^;i}knD%6es)t}qqy{+w-H3x%tK_d2`|z0dXvz9FJi#L1?7bRDqp9mmUV1koTf*v6SQgkfZYCtQkfTFS-4#w{0LgR=*O52t>`ZDt3Uuz&U_@Prv^K_e+~7{7se)BXMgOaM523}oTE`7%yig%4+9SVKb<RW$3|-zbsWqglfB$n#S1k;bchH$q5xXa?0+JSsgt(X4=3vv?Ggr&bBv2(*QKan5|>>hh>5RH_4ti}iyT2Jyc^zmtBb-%yhB`8WA-PzG=94hqNK;{*hxYTy1{tbcrwp&Y-NJ0Y&qdPJ)Y8R%|eTaBuq2b%o#Y7@xO3)q3s&2;V!iGQm63+iLx=jDPNZ~wljJ-tuxJR9lby6(})@oL!>7UHer8y;u!S<h{O(bC~qtRQ2A)slMLaKaDofz8%lSyc<;YNj~Jpptl=}16;?~`D6#g}qL2@mXK@5&-!af#VKu(o#(M#y$e`}Hq=&rBHSN@#0n06gdT^)>y$=}KM&@N+7+`+OA+n+ywX~M4vQ9bnxfO{g*N)nt<V3&j0*)R^@(+#MnYgh=rRt<=68_j76TCN1<s6r#$>0HjvJ6XT?qoD}Gp#kt?ujEa1mY&|yWg6)(XuSpqtr*tn=IrKK%fm`H3Ug?G6%vOHSlrVOuSWl2|OT)n#3I)8v!)lZSlv0<UQSS3Hsc^dh$32jUMheZ$j5VaioI?JoVGq3M$RTk+Zm8Zz_-E5`x=?mE0(5@%ylxE5j6~p_j<&)-xltW^Ky8WM$~`5NH-`ZKoPWy*?Hn#6Vya93=#rD(y8(&`_wR0{~xqa12{pO|QWI0C8QB-e>eQ+8|B=itn)$8k(jbouDMupVKUDI4~jN6q|^@XhD@yrj%rgjB;m3M_le-%^>%Dg)#$A13m*m0~{O<#|Ie`t2k3bVksifRSOPAP>o|^9EnZV(UGFek#;yVL#L-BX*i_KMzg^OVjuw!=QbyZR!}q`2~iLkjD|{~n1=ej0&+MM6k>Wb>;NW^M(pucNFN?g$3s!h9IZSy7y+d*GmMRNI$jhCe=Rhb?}9=kh^<%(5fCB`4SkLc1p{f5Lq|H2B+<k)gv<&WO#?`XG<~o+Lmx&`T^y{vJf8W{nc^BENgEmx5eP-mpxQEQ>eMM!7z!CANKlmNOVL0Vt3Vvmv^**1@0{$tjq_SQnN!6+=3I}9#wv~GQB96Psgq$Nl_`O&r$nAfr%u(0!Wbnn4Xo-=)bv<<*aRt~m5MZ@5;mL^4MEtLAkYUmv_efPjR3=<MnKe@DU4}F!I>m9r?QHpCYXQ;I_O}U6&ecyp@||w%G5y#Ffb*ELOR%JZd5`ZP>6BnWT8p`7i=^qXr@L%DAqWl(FgCmpyA@;;@q1UFf_P8;R6PZOa=+uo^n?#;wAdNmzYe(g6WEkU18UJtulXCGB8SJlnTB!@{(>*UAM=~{JahSseI`^^B0EP>)7FQ<mdeUx4laDx4!l*{{9|@D-3(rH@@54%o8hQkFC2qgK^S5tmVtk-uJfivIWMu=l;!Zuf@2&kB{$|`&d`1NnpwVi2G~r|N21K_`GF~k~`0wmv!%#zSi!}eS{zb==hkLC{=0Ema@UjT0E2dEccXM;y?E`t4;5%|C;bkWo#autr#y)>`Y_6UELb0iM3eY>Py#~nvi@<z^I0{7+nn$+`q*l12OKIOy*TGmB((Gn|2;DwD=6W%cw1!#)vg51om0JUf=bG?m?>?N54Er3+US7*NkPh;>s%jn481)mM`f1pp(tK7=wYsUQ@U6;$~+uuBYaYT*=7H1@ka(fq9bto{0Q%9WK7yhRbrxb+GulE{k_JSZ+f#!ChUo=5|omL3e|7a?*1dYiCk|fpB!`3I@Z)`L=vbOvPz)$Nv6r?<{+Je=G1Yj4<{;bmzaY_gdz;yvpc_rEl~ZH)XqIYms_uw&sW36U$`t!JUk#U@n-~?;V_JZV<lXuatRXY!X7~ym0>^H+FqV`0e?<lK7$rA{uHI*y;!c01_f1bDBQdAKgz(^i#OZ`!X$gQci4%sV^r(&BCPcP%5wh2N}><STM$-HyXAfLq#X*wSe-VgVz0J#`G=Bt#dPph={nQ=QdR`@ng(0t(%m2c*Nlmv1(E*S&&953T2L*+lxh%ijXj392*VA$D_X>mO`Tuq3LJ<V2L7Vrbe0`*p7rMI?@olEwl}ZBvNS!HtWhjgkqEjPK3|=G`9(b-qfICA>+Swe%Y_3+kWm`I)!q3<96s!3BbvTrT}s|dVB{VgfB{m{LR15o1uKp#h3s5UCZYE^>>Mxr(khiRQTBS_?&|bAIjKLcbi+Ti`;QBFSuOzx_$B4W5bu)(7k47+27IKlMuRx@wfRo=w11~__J8Zkb&8NaJ<*t?q6J8xDftF3EM@v|D=r3<-aFas!QnHTfUF({5&>G=2)@t==C}2`n@ac_|EP{h0c-Jv2+W)-&?2_uE@&)7#9;R3<?uK9uMx8y%Iijc5ZvQ-@U&Fp>r+Q-9e47V_X+q<YnfT4<G!uDx<eMC;4N$UYD_SUl5Rjj0P1A7a15b8L_>Yceh>aDCO@)8RJ{t?$`ZR-+85jFJI(``dYsCQoetdZ<YNywm;~x((bv8qJRMuiqt%rS+x-Tw)hn?$A=H3vn)R7Y`IOQ_^&N>-V<&;WE^T%85-sgEb*6BA)2e~B0;(&Rxwl5u{!T;zcfM2UqqUfduvmrWM&7yuBe(qaBx4a+K)s{ghj0y1mpK`u!F~_zeQ*zC8O5yM0WB)IX)0JB(|Yo7xz{%QWC03BX&Dg6i$k8_9l@uk{E|H<T0hq#%;V6T5y1|_&_}Ld5mD2it00cCh0Rnp^>Vj%GySXNJAlv)i6d{Qk7ICQ!6PES?KU|IvkH@qxmoq5H>(GFhn7)W#*{EC)P2+Kmp%TX{M=ZCXi-Op~GfJGbO5N3o7uzoHVmS^HdtC>IJ40V-&@z=95(x5Vk+b>y*w-?DmGzWV7io@r>&~3(H*O2lIFz-Iw+KX6BVJO>?GbRLWq_LpG|4n-rxwa!&PvhEUXWEV&3Lr<Q@B%etRAGD68@GF09qERc#bjBjS}w1D9vF((M5(VeqRmDS?^Hk6s+klDD{y#_{X7TEN)IL#22A?=)+4Ue9@lMy_^<JpYlgTAnz8+r7Wx!~`%UC*&|Z5uat6${AcGegXdZ9-y7lu#7ty_HO@MADK8LS+!rx#-LeTM!6in)GYCZFhBHi!Gx;<fHL)<UgZS6s9B1kU_mtR7FKRIu*-^q9}@@Fi^0dD3qBYLqix-D70~De$5vLn42#Vbir6K65}kKkY^LO!kI?_|FcApN_<Ov75`<649!g|?*jZ9e;{)3aoaTW+>m!!uzCEKC|7U-67t6Qd&v8a7x~WJTd4$W;9@~F0HZ-3(1!t$*clvvBLw8xIQN1MIyw?Mry@F|xt}BOAqmOuz;=5uQ6O%BBa*sTh^W1F{_uSGP5+Mh`vVY2=m_}*cyK^qxX2{H!-e33*!}b(!-8{AF2h2`6#9fbK6@~6K!Fe=91oq#Nj*9-KK+0L4d~u?#0AFN*Bzq*Is&2%=poDHfMwNXi?O-q2~wphA0rfipd3K4fWkll4yFx4MvnP?{0A4x_q-hYpX(@Hbmw-TeEIvF|0C>mzmns^_iefC{g~PLUv$v9|NT3J21;g^QM&7fk0pHX+;i@E<u)_qch31S_0m7S>wOF1I{xh!SuQs}+^Ce3yzTnQcWxQo+vRt={UE(#LYWmZm<tQjcl7%`;_M`ZCn4P1j@|9bmd<lR!cIOr!}iC~KQ>G6Z5h>@UxX3rOS!#IBb|%!8LoW)-dkSo@Thd}%MkL%@8=L2jr`Bfa-m!aUBb8S;5xVDw+=ON_hs`sv)qQTxgEND4SLz~+nwDquXpoze462|w`6uPLMeGy?sjwR3;K>+SX`jcEX*c>jf^0u&bb>dDp)QuCJrVEFxGM}ioRr1kJlvFgo`y?B^5JUjCpWq5)^Xhb$pU#bu;!yf_LxReeP9)2e_xa%xp0pF_}fX-oHjj5w?5BIZYFjO03;6rPWAtK?@R)!2}E!7Z@@bDp)`U05X7ff(xi~ZSE!#Sp?)_QVc_(nnXlIMAT6xB$~MHF<<YgJ9Aw1lmQ2U%^3=!XZNkLbWU6n-K(_U@04MGzimB<HG7rkh}i0fr_<VIwApMpjvxVIfq+cU!7;T@`-~(H*R$jqja0NJ$jAqC#udyZs^&>JnB`(|_>WziSjNaT`>l9<&rvxxCSq^>)t@~Gp=1lw@U{vkXU{2P$&|97bOb`Q(=uhQO}d)ez18~yv9YIU5;;5@i&lw3Fn|D|T;Lv&h`?rDdNBtA*WEqFHp0HkNzMw<o)8sRNW4bDdu;@{5=!vM^+qh75RniOk+?>9#M+UGk&bIb0<_vqf=A}tk;zlX1c*d}=gMb}YBYLJO1RJO8=-sIzYlvis{gw7=;D(PO6HaDc{xINj_uJOJ}2FK9^a0rxBibM$BoZ<@AvDT<c9CoJyNoJW8By84sMVv7B)$10$m)^6EV+d&dE|Li-jvZI9wpd>&YNZj>@U7P8^oW(mu?Tic7D{sxIo@mS(>D$>G|$!Czx<EIG#By{fAxnn0|&JTA+s9`iOOG(tS>!-!@?LNZMfi9hZWS)J6#aIrjq0+}?nQ^bm4bp20DO6FyvVGgnd^3ycg5>Rg~D?&9>AbcQzN7<xMl!~jBX|J{=do9*htgZ>hZmr)aydtP0O7yi6^~S=0PGG9mpO%1hzW2)nR5CT2nD8^<s4_==WhttfFO$nB?r9>@ysR$n^)}lqn+d5$NSiqrkGbU$s@|`U{XIQq$ODc!L7q1|)rXD;R$+)%Ffy`uSfg6O32A0XquKCaiclmHWy=-Vz*+g@Sw4*w7{@F2N04JsJ~rXuA}TyMa8L(<*d)<l7Rv_ItTaGP(?W4XvspMkV5l^D6B6)tTu~0I4mh5;cEUY;JF(35x<(OzIk*$lR+LoUG&@T^O{a&YSuBqc94-zYBbYKh@fe{WBPdJC#HbHyfNJVc5YyC|zOgD}P7PzV0waTwnS04PeJ~cGYi5s|e6_4I^V7GzaC<N8PddsX(Rp~{Awo+;=t#xA@)ocyq-8!^W&@RIR1kp?%_f8f0u-eJin=f)d_EpFCatuEloKNPa5yKLjAl|{!URer0Lp1ZZsc_Gsqt`C7ZwT1IuaQYR)npimW{TdPCK;fk}foDPRp7IHFX4{Q4o{4B?GQIs6;rKC7J;M004l10<%B>7#I-9MDlPr8V$23lJh+jVu(`-Pz7kwN-Qo#Llnu7m~qA^zyORC3<#P80Bz`Zt2DxF0;O<4^sk=5S#nO$VLL_$z!_8b*Uju7!}y$Rxe#8!GGzs_WELHokc@SSK{0+(<&n!lhyXZm*mwdyI=!i{76<KXM<;}yTk~$|;sQ!TO{Qu5mu{?hGyu|T;Dp+w85%WYgPTMWCeL0HjX}k7G7W!R14jtS<8BY2g<t|I+YsC~-LAY0ak;suTnlJdK8&O*s8-}I0wty>ASiqhIw(|lO@!z&@PQ|m2>fYC^MVC=+3^0JU-PP?AHJ~zj74E?B@9c(b=<wPZVon43WAwV7>yF=?xy{hQY$YdF`-|A!~e=V+8-ayYmGlEB$N3x^Mmh<kJ5*Pb7s>_-;c!;<XXRdU{7EQ^FMkHw%QL+aZ^iVy#Pj;vq_ulKwN>{L0^<&=yg|CEirIBT}i^sfr8Z(VE+BCG{U2AZCS%!H5K#w2y&^Q{+^bScoGj!5!(dic*%NrCi1S}0W)cl7&{Z~4cpDOF&PG-5_QHLiKKJMcG|^EmE44BJ#W`PZlcb_(G^4uh|>U>KHT5xJ$|}^c%I@f%Fg>#o3tZ`2APO0416wzvZzUpZEiu?vF+UHRzlFI&g=YWp=)6w&c|mI3<?dc%+Hk3oxXP1>YHahjv*{iNn6(8EdR5`ivl*P;v1(55mu)+aFqdkZS@AaRNMzgLyfj+F3DNmbEAyuZ0yA|fa8i6P<C!@_FG~UPcMw~J$8StQg8{~1;3LuJ=TnVBAzS<19lKz%2I99+I?HG<M!sl&t`}+sakZArU{ZN1w?CHRVSCTiI5v-dTP+ye?ynTabuvpOzp**!N*Q8?lRsnN42zTv}WAvfYI5TUquFFC;`q3%D0|C2Wp78Yq8_>>9HlClh69+F$<2TO_UO`ti1LKGR%8In0|K_Zj`*)@*A3vAv*EZ^&>I<`x-L1ymK%bX|4lOS@G>Amn;d45-^pI&e7n&4@u55Z9jm^iKHD5$%46kCr0gY=-7bYfZgWio@*xJVRnH9F~SVv_$5uhFlRxocBZ1rmAxwv{u~{3N5G}mx^MaBBS$A@jD2~4rv<Pmszf6FrgOOGUF2t`1x}xz1VST{=;v3#VqS7R^H^PGlBC|(i*|qMmq#bndB{V|4zog+vH8$h1R0U#D((?NcC$iwo9{-xV)$8=Gu(u9wQjS)ynO-y2CE#FisBsK<tdC2H=kl$C+L`gw9g+97QRTq%Q!BaJ5kNv#@9)%g0erMxG>MIi$NCn*fK{#)B)n7L>36HMX(!XGyaw(Iw_=&I1YlE$!yDy5QZ2!^HX;<8=&T<6r@Zou=Z0++etShH;sngRR^wyS4Vu#ThmndW`)Nuoy@Lc#!0YG_>8b|F02w}=pkstpyn{Jvh|+Ds=8JcQ8RG_Sd3&!Js#W58XqRJPICd;F!>~BNTk`g7;C&|AGC#gAYbm+Sb$RL#pmPqzSJfboYnGS`|~t`A_o*nlVtSs*GO_YROKUU5}@=Nj?>|U1HOOiP&@+(T9b&3MSz0U-cPBR_&CnfCZnYBJSQDqXfJwEp=Q%gu8y*GsUXJSd10C_GX#VMEj`l?7p6629J=%=&dQ;v&;9|TNXMB8Ju1w&B9`Ce3qpzGF6Awf7#Q|AzD6zaNNP~u4%Nyx3tlmntHR0?FeZeM(_W)uRW^1M{vh|Va0gQ|#V8#9$VNhpw2EFPbk)19G<5Z($gQ{i?K}TlyF$kqP-bl~Ym;<@?KZ64RIiu_<eOPVHZPBA>Xco^)$gdr!1H((a@H=ya!;1S5k@tn=msWrBiuE2Boy0yo{$um=!|j&Bl~g~`+;|QGbdw9Os%k397Do5ZHS5pt8NxC>rcSa%X5Hp4YUD{j@_cvjz!dj&Hf9I?z=afrCb6G`t1E#0{Yf%!phbfg@WJK$VEJ1|5Cjo2NAkT4$C8?#C&iv40UFf5(rMuyh|YW2$Cj2Ul5zbJip#*fEyeb$$EGd1-aXh(>>t6t|!=QCw@|gdgXGgxw8%lD^K&gefPDVmC{R)gSMlGiJ+#cZIS4!;s%*T%!AKHBldhOW;iOHyTR~YB{}V%2V&W4QBin-nPm8J=eb0Dz2@)@ScUn+fOZmgjq2Q2>?sCRg<j8YP0HxIqTip&(SRgwn{S-zEHRY2&kQN6_iF>v_A8i78!A*x$V--4_l<n~i88f>vFIcrB$+170``{7Sk+Qx!vaJRXa)yvN`M&0pc?3v4ma=E&fXAg7%((ZeTmf3=+9owH;*U03v=j}?A37F7~%b`sCaH@+wxBlgSLd8_&gTFKQ$`$qo1lJhdmdnp;wWy8EcN0kbn%GfxZTdlg=eBAajA$_+InXjAFKXF#FjXw2_NFI40?IlGA)>N)u8UNfu`#M}G^5wpzbH#u4GuO;AXIUQql9ran#CVJ9SZ2Pn8l{k;#se|laMhRPX>055?KlC1fggbYH^jDHf11+rS*m}zz;Hhq^-)e$KreCbvp3w4Zpc(ADnK8dX<h>7@j$O^a;6TTFeW8b;efE&mfpf*8YcSZ_&{hx}aFf&JVc>_{@vdrK_pn!NZ+3KbmE62Q6S1cic<DN(8y+2qkH-++>r=D)aA<^ya8=$`RnHz!CFxAi_tDLqm*&J-Cr|!bbUqV$hK)F>=3tj?vR}@X__&;9SQRd%N2v(D9ph;KCPZmm;)GZylpeJYvZXks!6Feb4xF<YJ25agB8+FAIhVB?7A}Rm}sk#hTAnscAoMG-`_=aXEjj>-rn$zqt=NW9yr%4pTye8CY7#O&dn$L=-sk+g$_`6J<Y9yHGeK<q(h2`oBrR!EPz9*ctQ~kr{EEbU>S-}LLo?z6F7pMB<&B>98bxq`#el-Ite<RDVG~g0=FD{Y_Zd@N(9uct@L+zy|w#A087y<#<ob#wMI?{wf|7K0Fe$51;IvSVx4Br~L#Q)(`g)}Bgi*7~wrFtV0V>!h9tPN}QrW}T@sPan&*F>cCF3T<~@eee3%lKH^J!MVAT|ykTzPpY7xV(EUwt?!)XaV5+f%n3nY4JjK;S`|$FJgY+Apo5I;c{{|Xa{mDDB!|PZ4pjmFZxL^@1@Jhubn0+1Jfm*CYA$F6S{)v)kKzIaJ$hxPt(iUiATV2E|6XbS|7&tG(or6K0`@xP*ZQ^yv83wKlw7$#8Gg4?T9=NVI;FW-lB2R5{8s@^(t4|n?ZbmjuOZNVn3wzWKNhR#?(SSn9aWR64v!foQ)Ip#_|d-C#y1cc@QQGF^WO-NJ!%E%7fK}#K{!A6-?s9I7!27z~ZWQmwup)!c+}@3q@Kv8cdUFcIi7(=Ft=59St#KG!skQixa{Bbu!P4#*)cW{+2}I`N0CySh;3SHX8|cDzcu6@Rq^{_7&ejPTU{j6|~wG_W+3dCfR~E+7%C>PKP2YYfY&NUE*_TKMm_~U2WWLP&svu;!Y!HpF|_fmDq(2RU6KVImE67sl{^V)2&nUCKexpAaK$YKT=bU{*W(NCAE|gk2i}@9ySj8FAB0!ivW=t0=jgtsYi=TLiC*@u=kmKe<cTPia~3_$AR+Xa)7`X6RsaZ^7U@NO6*0J;%I>DLJOKZv=FzR@r<UF#^bE<s$K>Cb7QEpYqFikvaBh+T^JwK@o+5KtrPLB))p`|h6}WM;1USv%(O@_y}}sVTM-!YfB=<X^8&OY<uK2#HM0(O0>D&s8@0<8jM7NqJoCzTzNYYXf3<~`Dwe-;WAIEWGS~lG8Y+YJ?kFU(YoJrvh1UlzBVL(1aVdR2XH1m_^XJ9>!KeuL5wDmV6PAWjuKK1w|4(TRcy_)@N^C~_+XWGEqb@DO;;Ju<wX(<R9&K>}L`7K50bpNh<Ed5HRI)E{OC5+AfCCK0nN3aq6g^+5Zop2Ln7p9q1{PK62Tho(bq}HYgj5cCaXc)(@z0XIsRxFK@HwcIgZU@V8}l!)5>0~k`uK0S@@fFV+=dk+N6pTG(@2%RFv<#JwUL*E<}5=%c9UIQj%#J5!8;JDIV{&&Q{1aRb)%mdHcx3A!DC#+AkX#`Qlqw8(gyR{Rk+uSxj6<IEsCDRZ_k#cPI{!3qr2@^<Z2;@TK?4ng3!%(yk9y8BKJGi#pOM@P^JgMhj5C23xWviApmO}_lSq%N#^BJETKPzuZL&?Gcq&5^_w|FT4?aEbsTyB&A-6hwa)59(K3IBhr6uLFbbg>B|Eg0HT4ND{b4ixfM7^1WQ08re@2RDm`r0MQ&~|oh#YsOXXWGl2+q}H><o5=)~B)|gMnh_g7IiO8T`68?h65EP@IJleKn}4^|lMsJDLzmwb5LnijoOjG9xOTr-U#em==OTyEl?A%vf8NmRKB2;->Gxf5L<}tH{2B$0ggB2*MY;UFIdElFPd6BYi4t39>}3i1rnz#j8T_-W-g3(@qZ}fD;)hfKfSJz~qHrHUIkdOGqUdCvyW}P)Cvl4l6pUAO<-n$&LC!kp_43xiQkbHm{v^PEBmcJlrf?AX(08EFjmo2j{CVIoHLasJ(@gQ#@=!6V^324q%i~MkSKt)gobq55Jo6j#&wFC}DpjTejn(GCo>%P|9%eBWww1u2i5hjdE48EQ3_qv9~&WC;IfKQ&xT+o;<6Ee&=eIZH>o}r*ynX;1$HcPy%q;GX>?oR7GF<8?spc+mB8()_SkZmGX$TAgT-=Ag=jsrA?Zol?84Z5Hp0(VI6y1X~Q25_v2S1(ViHVwlLN^?XCPk0(z5~fkF=idGT4W#8gw6n+n1RO<F#BVMd1&g2hn=sSPj;0=>4Y5DELgd2sHAIX;LW?MA9nq&kRYKSN%qOBn(%x`j;qGOAc&O%xL^c^ouXAmI8$Zv24myEV9etHSi3sXw@*lY^W7Af@25sk0Zw6iBKq2YcM9Q>b~3W7@VZM+A^52;k2SkAC1?7NJi(etML<O7%?~CA5^!?%o$?s0eO7la#LJ<Q&~p1({i<Z5fi@<@eClF@LC}cHiL5kWVPzG}}X3IK3Y$frQuH50Ab*zuNGHN$X;*5+;}%0XP1sVSwZ7RvT+>z>|4@mbbQ&_!V26v;z?E1^VH{HohH(>*g0Q@N8Jf?}9Gc0!C!26IYFgI$LJ53;ZgT<$#;Cb>K=B;1K0+5r|h4LM&N`Q<5O;!qgeo%Wx(|oRoGS*k(a%-b20`ty>VUuFVn2{-B_)`yQb2-lf1<QttoPKyIXo@2@E%Hu%UjCfBTi>B5rwZs4rf_cO#`>l#LN;D$nZ<S5{j*d-4)W-$4r6axxc<;QJA{)(eIAHv%N6G|rex=qp39`JWL#7=glbdf{B@3QoI(rS3P7Tp(nE4^1uE19aPzUzO=yz&dbHd^&qzJXmh=2yR$h(m*t^yotuCc2_JiC~46WMGC&Uf)>PQX^xMFF#<X2@5jLflQ!CqU?p|rPC8SITjfOg|}odxwR6mCy_J;X)t~y<7Y&Wwk5HNnm&+z#x%hNzX*{+(H7x1X?xj#92>MdfxEFbi3eIx_IOlg=B31o!{L=57F*-&6y%vwnKQ<Xq;<VxWd8#bY#ulmT$WNVxZo_mkc7P13vPoEZDa{~iXH_mNO^}iF71VR)`bm!(<J-m;jfXgeHOn2Q!>kbqb}dNRM}9Lt<{xVhM@0XN@o1;RZ1;`Yt0rO(5|?Z3~{p>zZ9KjNFf}GE{^|#F<O1)$Jrc*h(jSmXpo8@E;+`SIBrQDrMYk4c33-m^Xi#U*KHDpH*rRxU{OpLM1`|lPJwAF@L}>u7S=F026@=LrQcBe?-J6rNKFOLVcAMTO<g{fj#NwF;{lTa7kj^eL*t;7y+ll=n@LeaFFbvg9{fKGJUfvMojziI+O}J{Cy-Y@-422g=|BNU40d*k&`(eF#kJ3ycnR;5Shz6CgBEKd?~bud1w(CGI>+}xXN<x`4r(b~c=w~PH@8xwaGU%56jrxd+tP3J6v1<Jw*v^M-N`Q53kXUwLnTEWwsXwK;$Ve-k0y3>*h3jBHgUVP^~NW&LHvX{GHxGZ%<W8RZl!o=fuYFZdA4SP2*$-qV<JU-FT=ZLnEL|YAx`Y@65*lh(8FL=Mp%)5J~4(*!=}X^Cu@&zua-pY;-hcc_oMFO6D@!n^G(#CQba6=GKF@$;Em~WduDYR!a*llqWf}?Ce>7TeC*lIX|)gGJv|^Bz8?h9)2*eJV$|`qd3I2tD3DhGYGSRyiQOC!#bmYPScNd<b}t{_<+4OxoO3$NBb?TYzKI+s9<l9xLr^LA+q)Cwl$ggSKP8~e4OC*fh{$mdk=3>;(Q9AI-;u>5hZ4ofMJ8E4dzMJUG>A-_7RsVWgFJ>nTH99~SLy&#wx{QdE44LlL?MP|pGxI*NnJhCrsXAH)L?Oh5@_e)yix9NA?{k=qZUK+8tRPs*Hwufk2-_ie`<^Soi1YL`Sv8atzMc&s8cVZD6+wNO6cxBSgl?`26ZJ@;3|s{k@}$C5^*F#wHGCh$`pfO&T<fh%M6FDzRDT~{FzTyz+0JCMq&rx>o+ZlV>~98R#fes>lVT4m4g<o9Z)m7<Zro7>upS-+P}#YEJPN+T4lk+I16L@etqvd&RlAx)*8?xHo%ET+`du7H}VVL7HR4r9Q+t7>C{tSmwO=EGw8k?^>MzO>i@Z2Nbu$nl!C^TEWd6}f1XbmBLt`FA`h`(7*ptS6<&M2f$3DF=JcL{%!>?}_p`YG#E#%oNcq|qw3mq92PmK}G(Q|o7vSw3;T`r_sXz}2JcZ4h3XXv8<k$yKmzV>PHN*})`2W9L^IG8>3r8pX#WOT4!az(BNIps2oq0Bn^i19Ty<KR33HOy?8@Lq*Jp*Ai2{Bg5T#>M%V~kZtphi_*`0UU3vC2s{Lg5HKN;c|1s4fjw$%PIotyA|8xrUjxe}EZU^N(=hs(=ed^DPJg<^0){$lzF^GW${{rS`MiZVngyYDMFjWsJ7Ai?&!SQC0UzjIwYPnJ?!m{9&S2W3#f9tB&5@C?eki+Ajbn`>A%Ul|lMRP3xn-u!r@Su6{vn3YN|4>F~Qx&A13AYTub^b_m{=NjZzJfLAY%7(@DgBA3lxr&|APLAOMUsLs&?mHEKnh3FZQrT+DXs&D||I~HFL>uiz{jIH_jH_9+8QkMFj%uC?2gRDh^54piE6iX}Hi_~lV{-SPYZ&#h>Rq}LkHJ!bZCcbjLR<rmbi>6CM0H|^6;30X9q!y4N3~ykvVnbG=Jbnui2bS!68qa~tVo^D3)2ZFcUU5wRj2ndylrUBrC#s~u342h|qz6eWo4k?^4Z(`J7ju~pkS$Kw(ME#Lo|C@=L{`c@#h5$z8*z&KMYXWL+}tD+Hwvd1wyL9IqanZ_Psnp^kj$-jgVTsGNkkm~Opw8Ui~J;R{bJ*FjwPcS=17=HW@89tY4GA>Jtk&AMJyl1SP}$n0{2@QS{7F~xcNPTsv(yzG~^F0$=pl51R-|oIU$zY9PC7Om%yu#Re07>D353Q|1%ABhYr95J4+HN+%$$?F6Q{xG&&Lm@lq?rxz?D+mwZ4!wv);>cXOn@Ts@QeJ122rAI=qSih~Hor<cLNh7gRTGN|?k9CeElP52ud!foB~#tt^qC%H4cJNy)tU3wKUwJ^O~=Mhib{*@<=&cJBk%!)aX8Q5~tJW4Q&{sUmzmqcgS@NT#QDv%ui_U0mw8a=l8mhB56R94zXbh2<?GOVfUFqBDl)oL_Mw5~|~3oDrQwbis`A={k(%dA%QelBLf-6N9=%RNFES}W6)+gj~`39^0NTB3F#d$#@RY6|XP<TjDP(BRaUMpoy(pOnIneaRWr6;&LlBGhu)B@+aR9_H$sU36eIByXkGr|3dNu%vlu3V>{ImtfcCag`$W$rTZ?jI1C{%%X4+9_QZ3yl~q1BZ1T#MrLGdLT9d=OLs`e8qvEU+5E9z7_nL1S$W0R)Dq0fzc3ML<%>^+&}hoBP`hLwnM_V`#iKwB19?>9X+wCQIh6b8W)xV)hHwyo(`-DjdTlD&&a)&eR!vPbB1!iK(7X4l+0L(r6WOm&rV_r1&M%0=re?rjME4YzG}lfCEu|8@kOAPD`2t9m7U`bikTlSJBt3EoaH5Z?NF2_~87dwhZug^_reTR!W%ug*#)NOl&k7<Fh{2t>R=m5HqSGv_R4Zr|f6O5=w(DU4Z%|sXg3w`zrgyo<cgL?3vK@Pz+rgqjI!CUA5kcH{SRqFvVs+tc@()rpFV9uG)uIW7(Ms~E*>4ZgIX^3-=K3;a9w8h8-g~_!DhIHL^#&@mkws~<91;oA6>O?9*0oX^u&e9Z?=&)C9_;EmJb`pXsC0%$U{eJu;Orzc;7GrZd;kFYo-r%ldsfE>bR9%la%807i!qU>upA$B4e*Yxj@ERPMtoYJS_YqxJH@E|FXs}Fr)ZkT;rU>tj(499P?bX>k(~sL&Jtd`mVoBA23L^f(g<d(sfp(Fk0Jujxw3$u!GiA59>IOkBG8-Blv#pP>TK?oe3b?-qXZm%CuYnjgXgCa-^r}q=`cNLB6^c}Fpr(4l_8d^`V6SWBCX*mvH;-QhjjY67rZFa1dd{7;IdAZoT*o}!$dQkIf$t!MnFCowim^U9yaotK|BR6ixG|~h*d4hl+D1o0OV<*V4$|Qk6_sh78!Wmcx?vJo;BpMd1Y>-;U8KzmsfMdL#2sv&6O6LX-I?B{k8&Zz-e}Trk6%uw!D&a<X9rNs>sEkjM9f?1o1=~HP2{HKuEzqRhpR?+0Ff<qBD$IWBdl1Y$)It6B)MXxLC`#ZpX3TwTA9QRu!M;g)1{?ZcXllJj<>QMWhRG>W6x$R5DI_pc3=SaS8_K@)`oud45Y;FQ5f<Y)cC&y_J5P38pU=_YQj-d!cM}cBK#*j-@7MdA12t!IJ|25<g*jle+C|R#|eejaaI)&5pn$?)DRn+J(Ljyq2PFp^B_x%i1tVDU*noU8ZC>Bd-QQP*H~MeVr8WQ895eU*^gelD_(bJng%z$7<_Y@Fdnr@c_6+Hi2Qy)yJ8vLf`AiLHn!8j)KF*sQAYSm^xzqs&H|zrmtJ|Xv<v-QZ$9@N-!7+P_WlY;}hwm;K}9Mp#J8wMwR~WDn2nRC9v@7hYxYc%7TX_uUU}og}hL>z3u(?!v;6fMK9i$%8%_+hNt|<T#|eeV%_7Il6k!$o^+u}{0#3!f>@mGWy6DlBX7c#$C1oj!MxQmo0ikO**v0l^ga?m@=E0AV!|aviSE*Yu+3m-HClV};v?W`mXvzoqrmCJ;{lLsOi<(nXhQqk97HcRWV6|%$l@TYfR)q0=Mehjw;ekCz_qW<Y{Ph98P1@4Hj_v}`$U_y$U|4sn01R-ZKN@}f%>QF23o0-U8;IC&ee2(swS?oRHkQ-QXj*U6caVkzC{u&u}9hPH(XIQJ{M>#X-kk3^lFSgpxouHYEkX31eNXS)de<5FW8jLp7&5_`Pe2!$B_a;|8l`TZ|L5X)*D1v$s)Ktx(7oGOcnUaiRlyay$}BF>2^{(>=jtV>`TH`g?lj7QZ+C-Rw?P&R|+u0l{Db?-lt$Jga@MeH>O-r`?|#4UbdYPgWm{nCZZ#1YoG&V8y?^jA0drihJOhLNq+R5k(z+ms4%YKbXWomVxi~!WGMvFWEXK*n>#gl_R}<Ps5*)6BUeC(C8vN^R{R_10l4^_eBdYk*A>%4jAy~E(ivhOB{ZoIvE(rv!(x-|!!MZp!7Qg5>3T52B&2FHVx*|%Q;4GH{{7f{J1x+uA@ZAm9_We&ejm902H$th?7(l?_h9bKc{;E7h;@cU5!dUtere`WdeIQ*g7I{cWeeo>4KTH3%I<dlSVd|<{X&RugEE0L^^}BsJYR+9da*&M1>7z-|2cZVvQ`m*4wFuhBaskomx6bt1P~j?fB(Dopx;<V{_t2|N_J|7LAK!!Gz{bt?9xgAjO7ic=7DXJBAnu<l>HZ~!pdR`sCYOOiQ;E;A=^Ig^Ov7e%;Y5*T8oH4dzVSGKxWA1+REpd&Wja|FpAc5BXT~ByGN6+F>GEXmf-*%Isr}zGm{0c&l#Q`?vHd*IcmUO2HV;!Mne;|g}Sj~c5X~VAkt3A8Ats)`=!!C7#&Go;OwG=%Zno(xObiZbGSh2g4Jn}f?I5D_fZ#a+gY4XKf}>kxgar<hBs(?eR%~CCfvl_FmWHQ8<Y+}myfgtWXwRdYW2WnrIX%N$ZQ3JR4#AAgSAWzB-u<RKG4@h5w<Gju^`_6a_jp~32Khe%LGVn^)l|)>8(Qtvitpr$o+(;Yyju8N?QqUur`S;pf*4Z03ze%&EAXV0%j*Xk#S3vq1?hA%TSVAP%}<d=$pFQQ=hnBhxq+T4ZItBUK>*bNlNiLbjB8i;@yli$ytOPmu15-Q3n2|BA_&_Glu(*_8sm(Z;Y2np|`6LQBsTU&T@ocCU)uDO05f=8gz<#cu<Gzh_;6wmaI}%^@lhN!W|jY%Wv~(T5F4*-E-zhzu2bz)5#mrB3o0i)9HvMrTy)=L<^I@fELF{QOm8aEqGFkqGKg9q&Zy(*UI=M?;PCPE?~*2{I2g{NQ!^Z3x-|h{yT*(VaobXD2Os4+>uv&CeVFJ+WBvnUSKAOV)fb>M2MW?Ie(@$1sskdJNY@00dRp|cj|yG;GGB=VA;H_!B_#4YdYTLHX<)B79(6G7goh0yWx-^-|j5kpkrurj&m<AM1q&Z=jlw|qomp&uyKO%hTLkY5SH)+ZIFHZ7F>TPpM$Y&3Cprsyj%#CvJTE*CR4vh6MKTW;>+W5>jg_QmT)<wEt?U%p}pW&=T$QZK@d}-*Y#%%a^}-24taG=JV9`9I9)^tNk~}s40Kwd>IX&7bc?yh%9oC71xq=QB#mIRg4)u@l%AVrjh5k-+SZX+!u+O;MaCW&bgF5Ri4X>%B^XtoL@l<-EAaWErtC>Z<&+lTeVIhnyv+hUT@3Z~{0U!o(jS0VZ<0&Bu-_}iIn&>*D~3s>+2UK9Szm780WqmFbx<(BBxy<NY+N9oW;uX*nmp)7BM#pbx9D#xrjKboC-8bA)l0{#B&K8O*ru{nm(e<4{;r@&_Og>8I=FP5$JMa!Ei&468`j{ciW_tjFupEJtd=SzfL2CwhEj~;WxJ?DfAOAEaO)hI&-YX3s{Npx!+0)o<3{(=1S=MvQiGgItltuHBi~wsv@te$P72;I>PZw3c!zD!a+iR3)F_B|`QQg+h=Y+2nlf4$D4;APR1g)fjUrmuT=sTu!UAXT3%30uN<#pK10BB<#ss#P?H|k#sGeblj18L+l-V|5iGxifVrE^SL@&nRXHc`5KM-I6lR$cdaw|SQ8qo3MN*H9{ATxjvSO`Bq2NB{4h2)3XNnzNs*jL=N=4e;c$__s>bL6o>rn)CFZ8YUhKCVHLFJh(8ogFGgY*4$vTO#+pZo!)@RS(&3PK7sDJKx^)Ip4*Bui|HpO#$(Ri2?9;<5}jfs<}o0=R(46=sC1|P@iWCCLzswy4SQH-r-UHz2UE~KbP*JJ6Ig4U0Uj}*))n{jkjerSBE;^|Mh$U4y^u>X{jsE${M1e-U_GwS3i&kGD+WKJTCseSCJ3>hR_S-<Me}w+=?6qp%L|jlnu`4bIy*C_3pu!4XH8E6OC4TPeW@l0b&JvAAUFj3tAAfukOgSGhlp?v~lQWe{ZX8^-mC)1Yp6M$vTNXLQ~+h@C$9(GXnQhBBJ^EqfRke|7U<5D7}sc2{Ns_dD&`1Nv_Qn${HHlASvXBEbC@(#{iFv$zRMcut8N(<gMdzcbw3}&<1Zd3E|*R)zkwy<NZPBcz+GRHZ>Xy&;~%mxQV=@dlu+Cj6)c@sBZ}QR!9)5B!TEkgtE_Ln=oh<w!$kTErsL%>=-GT;ny~t&u=Cy9l=Jlk=qZOMAW+WMlQzbVagnn!cF$}T*2^bG)A4=bDqU!c8qbBQ?3J{MG^S<i*{!@#1Za~B!nl0cB`UujpegX;F)&7xsY{4HhQcslyFFpS|12WyH(dv7h!@7lq2n#>2lg4jB-b?WF&yl*wSWe76(P5Rck8c6(!YvCR<zxq?OYVtk9Lx1d%3+-E++b3gMrP_3V6H>pK4X(#G1_GwP^~OusoOGTg3%z(dA09onI-O&My&&A{zESD3k!IHEIl^cO@cz7KH>@6%oU8W{uU0{Z01)k_KMA`rj{B6%nJ{=tLvBkRX*%r5r9d@dw=IP6}@GHa|<IOk7k@^xE4G)am3J|>1BJux430r!9+owQ=0gy%_{Ye095zPT_<KFoWUjNdwk%LstoJ??nIH$<v01|WW%=)uvCz{2Ds>bYKCxjVZ+;0UqGGKUdBIMn56bG=)-tcqa9D_crr)j6|kMiEn`^%{F(`*fInpP+WaU>7c&37|mVL5mNoBfcJZu$%G`Do;nsK+}UEmstIZjNWk}$!j-DZWYbc0qqSF^XWga0Q&etopqj?wHGvfsqP${V3%+eFFFc~f>Se)!ow-{eGcG<TIZOr)T~CyR^aJfOVuQ39zl*5AN76u3i6XLtcF!AmG`fzDgPj&z!1}YL<4L!C==yq|L|}<{##&&0#mRd&I_*;x3GaA517EfBHnOO^}TN7&KL=*)%%Hl`B=cp;Jihct$wZ`mgD5^6*eLBmmzBJDNGFoBSb(#ogDcc;<8SMYlu$kZA^*Z)~wB@{duq5J5^w8i(Fw!Sz4_IFYA2|bwdubq9aZ>0xE2MZI+RXk>Bybz<5%yEQ+ur1nbP%%iA+O@Y70(p2&mZJeSrbd+O5zxE~jz#^>$Oa{=Z*P=hZx-Q2Eiojxa8!ldb9Tm<)<`eJ~?`##0bmEQ)Y0-Yi=4y4inyoWHNI+5T7K}yyyH2DYm7u=7Ld;jfXt^cPgy*Vi^#~v0K)*>P=TjFj4`ct0h{{)F2K)CCzD=<StO|lJo5(h5^Rz(ivq`KDUK^f1`L5cleL(QbgFR!)WUH4+a@%R?M#ID9Wf)A!kziZyDM}hV46nK)%k2nls>O*n-fQD=KJEJ83A+q|e_d`#Qq8wn1_CmC|k}Bmj#|f&K8f6hcp4v@jEeVuDb(uKrGujfNi3M$B5JOv0&e4j2OU{1t#nWZJ;3$glm$$8~<o=!2vMT06=Gi#P7CB1h1X%BB2Hs-&tfMt&*Ia!qXw=-&jJ7#wjePG*Vj9y1ZA(<}AaXFJ>&~8LWKT?3BA$w-7b&x0{`<aSAO;AsPL9t)jmUF_g{q|@wTPg3e|i2Ic5}7&^r=UB^rVH4yk^ZqAJd#B1si5-$uyH<rWXN+bcT#fZ<3zb2&5$74NmrF8`A$GKFL4AjK&`g{!U#;^?H-uZ5nlk!42>rQV>eo<xLV6Do-!h9OgKIrUENztQUdEER{z&lZeU*BevKD1Of4sX>R+Xgcy+}7So&6B3B3zvNnfc%2Nw}fjT|X5$U$yD`<K{l`2UG)2%2$0ERC_-#>el)s-ta=Ea)hQgl0*(v8?9N)&!xc{8j4;Ug?TGh{+&u>{Y64gD{Ca1!jW=UW@=<AHx&+!~Ka1YXvK{`RRd0GEFm2_Sq^=e_e7&9}6Zk~_nYX7-Iu90gwoV2)(Aq-H=#MD%uJB0&^6IrSpvMo@anafk~jccDO{_zPB`jkv)~B*Il;-lTaLoj)5CwP!CeyI%Z)6%vKV3KtFVsMcR+6WrjxT$JBDWsj)!U*0t8*`n=XwNazQ;RrUA@dF{T@%hFW;ZKMsrP(c-K8-jqL~-e(@5evGE+5!*)=+w%go@%tppT_0>@jSVHW!K1g^vgv03^!^LSe+VI;ZFbWb8dJ8rTLpm<|ZYw0+dFB-EAm&bg|54$3V3IVZj~@!w@pj)7&Ba%5St9=|qd;p(7;q;5K8H9^450b8H%G0CEFhI+O=`xzB%riiYOhD|Uhdj&P1IYS8?sSQVeh)nBshkRcZ(uM*|i*wSYIc{Vt35Bsh4hZ^qs~Xi~AwkOIOwg~(hRRKLG`T__E9<>+V#Oo+glR6H+*bw`fJ1z(#`phZEjdNn3DN)H)0l6hk2^F=S|B+khXWK1<e1|nk*!poaGGjIZ2E^>p->WHNy6O!pcB<HAC3y#g>0*1f-^e)1jN6Q{E8Rly~A?|m11F^qGi*MZW55EUdhSO40a^<XeZXy6f47Avq@+nWU%7(UKQ-Ysbh3ieCX?(-wE(*59uvxPyRPvgor!DNcW)0rkesDROSowuhB-D`0-0$z-Q0}2)-y|Vz<7t^GRZ4Y?CkxY%=F}trXyNpiN9>u(e>@F=m16CtlVYFj&8SAq)(M*%~wO;~X;hOeT=PZOQ&&gwd(yeD*+Lhegs@YTuue2obx6I5p4761#~W(Y`f8yoq;uR>~>_?H*foH6hy)-=h=)+1kEI^H?4PdC-C~wyeinW^FQ!zoQo@RU{?Gc!DJ%F78R~`K#fN((uB?taF!6Ao_LJdMTF?#`)r5!tGk<Sw6PGhg_jvB^J^GX@rNKA~|j(a$#=Hz`)DU!%<xGNM{qfrYq+(#XKz0o1Sk-S%{quj&!u$YDGQQr_i@--Kz`)HNuersCn;$nS&H?7jgYg5XrQ6DZ}XYW@ynK9tn-cBWZ5~{WTWXj$NcX+Jq(5a5q3MMCs4<=k~)5@Mw$o{%Ti(&94NUU8duwl=nl*6AZMD=H0wla@m`951j__n+Rmb7iy*a22FxGg#d0su=}uV(|XnZ(>mtnG_+NE<c24B^Dn1Ec8Wbr=dB`Y4!V>$LYw#vrM{`ff&j^`J;gxlvD(FE6}?T6IPvO_QidKcJr~h>5oYMOviw-!eL#_}IQxX%ui<NOd>~!U29GuGQ-$Vr!Mc~*7Zd#gvVA$lQbZ6;#4pI9RMvU-RyJm0VyG(+Zfy)(!}<ys2f`}}xk9XqETyT{GF@SQqG8)kp6t@vAN`QrFIHfEfwNkWVM^YR`2~@6RUkSm7K|=dJEkW$1l!Ax7Dq$QRD3;<Ei@E>4@NH+FQuPCoCJnVdh?Pn1fBowj4R<)4HyMw0)O;m5COV@zMch%*9U^&A4P{zgb%D`iMQnX_jbt~zSO($`zN9)qwhy+t<5yhV`Oz)gG^E_b>FecnO3I64}aBe3R_x-I!_hjq1IHEJ}t{&h2mQ>^Gi8~G=bw0I`>#{P`C(}Y3GlJxLP1m!OZ9huUWH9ErDFI%@(V<?`>EH2Q+@g9pTM71Na9)0D4|D0%4&Yk(5DQuz*jo<J@9f%r=lc-&STXJMU(LeLvSa-9&e58Cmpe=_?)qVMb@y3$8Xqq|_%AI<_J>T!2g;P!1nydl37CL*-3KbjZLAi5AJ<!i?hsd%3CkH$L9cV!8n=n;th;5lG15jm?lv_u%Yf$wWEVnf}93RHx_+x%vv!-qk)QFY+OLYj5OC2JCpk*_<ln#1yCcBXfwiV&E5CiWeHU;4FidApVJH-T|Z-U3xQQlu>~BWWh)AOzm_yqA{Rq_#kxHM&4P!U0g(39WmTJqPt)@am9{ORobzrDvU0B(`M5){7YA^A(QD*fmJH4h#W%N=Dn|oqdmQyKPlCqvJxc!f)9_#rqM2s)_gY7g&^xSmynm8%+O>s0@a)d2RuxFI!I$3AN!1dhoe7{(T<KEUHGv1-1MBjm04g4o>jCL72MTw5fjLU+lji_y=&tvWZK~>eAsQRZPG~eE?1l&zALhjiRW^~KrYU-IHB~HhuH`nfmi;FLnPU>cE$bpo<ORMPJ;Qcwl+2_2o%qijE35I0HmYmfP|^Q5Eo&Y@oI&q%UV-9+R*JjcLK?YTbHnH6dQQ?@Zno+h#y<09w08nX?`BMUVVQ{O+=7v?8cSEC`oLw*w?f66_3ctJ`q{IX$+SlLt{;uSxfo4r^44YIBB<Yw4Ms~t~w5zA#Jg@7z2WxStno2P-XO%?EEzMpk(pR65523Xa`f$?_qljjffLH)DB8tt1#7y`Il@1at{tH6l1@t9ImvySM59i@t_X3GO@}pM(_`XWHK87MT+Tr)QjaP!)do>G=;o=sIN+RlXrpUOs@FIj>6}^_!XxUNzPQi5CME<nUG{Vc46hzW`AmBg=sFpXhb}z8WE^4ePmgbKtj&&@FvtlEP-V!HU1uo?K+(I7%9Z+4FtdkU|~S81VfXH%;y?m7Q#(W>gYWqh2XdhtCvc4f=9R|KW7KN@YfoB%kXF+*slvcul0B$k!t<+b4+5Ll3a_nK>CI&qubOL-i<N}L|()2pcX^@Fx(n-HTa){lMGF4?Yt^K>(he1XJEU@K!Lt-Ds#mXJV2*ILhsoK1~}J%+^I0uThtu$$ZxpJ0{mzjQICn32Pn3s(L`kE@#(BvtgDa;WZn<JW+ntRQJ_O#v69ks(v*tr*!`|BkO=QK8%<{w#JLS>)NBGHwMLukPLxi`m}bTbVk*6|6C5S0xZLbdZ)pFHz(1S0?xsEk?q3GPC>KyOb(eV(0EqFpQ=*tjI@k6j)m^nw#Kcaw`=c=B#Db}oShYpc7{N($55%x^SunByxGVasH1?8~X+9975bGcL2|cIp1-7%X$en;na0euR5a9)QWVitt-lRT$&7;jJIJ3u1f_@-3bVTADfna&_ys6r_f22!wERA8}zUL6jYRsradpDf-Fyct``(_e`4fglz2KXp!y<?lhd#3-zAB=S~E_pGfc{Vj!*S=^l<W0NyzI$}B@&_e{1!bZsN)#L89)-d%j%-#%5f_TQ_@UVteV&L#nPmi%#~k^9Q3gPy(kaHI31whxAMOrvogOG^O-{d@w-Te?nAo&j!OpGlYQFi7`>>QX9kPQ#<-9%KG2a7Dh=WB<43+lhC*zx8S>}U*JWpZMfTJHCx<f&t9#b1;RX7KI=vFwC$|ez|-{Yhp;Wx_Me@ICc6OVmoiyve&?jC=Ju0=*ab>T)05b-o9R`B+cAyQ(rMKNcdDS;SW^tk-2GMvg)Bp2cR^1L|hjz<~{6U#WJEEuI=S&;l^b|>bZl{+x$zA-dJp}P+t7Q8<wlQ0ax(L|S91&C0syPVns&58dbDhO)`Qw+_K4Fv4WK3iMs(<JKWlyT|&!U?O;H7{P%`lz%0b#}R4T_DM-sO0x3oo2^5E^f((FCiTIuonRVEWm)~LY;reHV@BG3xEyK;qIw{j=F~DPV6D~`y8GkcuNJ;t7Dl}WkvUz8*rU?`*8%kJ8#oHj<iNr{mr-IjyjrESh2rEDQ6Xchb^l1d4nxWBQxl1H`?s#K1tcB?>hh|63EW<qxDTHGCO68c}AlcGRQ~dFPv7N3CMSL9vctleh!1TY5)3I+gUj1gV+Nb;1zq!0&V>X1in;yopzU>*zEj0pC12+xlj8vDbt`=_L!e&phRpZ00kHp6FQMu*Oew%{tzdm8%f%M+lA3$q{_p@26I%*;MN~$NmL-IwN3P(A}eosi#FnG_)qT$1Kb;GhHjop#kFUea9yMXpbuIXUIOL&Qa26i9yOnVsWhR(1p^0amcfr1IdvCb(^8@NRYQ}Q{b|ZwH};0R=<B{3;kippYVr?F3!ZDE1e-4keQw*wBh?h9qhUN7_}*1=qnFPlmB2EZGYJI&yHx(qRtH0B2zW?Av&@RDZ)dt4(ck2)+q0)rH!wP-5h)_5WzZSR)!U{luS=5#F!t=E1>3#kp;t^=p6Qo6xtIkyW}=w;Yu3nDZ-h)qo3;_pI&1U>Q^%V;{UBj!2Ihaj*32qRi{lIE@(;rA)CULc+0^opl*Dm7=|Va~pP30;Af2_6T7E<B;Tr!fYb{Y284(E14}~ddR2dOi^mljz7+eb7g0>B6iQS<Q6eg;i!@0Q?lr-_LXHjeoF6x`y);iLAakPhaHVQtI1Wx{lLJOzz{cvBC-?8Vl5*{%MpaP(f89N~|*OO@SpQcyf_6n0d4Y#G(pC=q9LmWN@F?gwz(^aMts2ZAoRS;am)vs9H+o1v{c>xG38kDyG+80MU*$AYE1;h<DktOS6fEd3Xq%)>VS?BYB9I0gHNm<6C>@mG4-$Vj>|I{PNc+YXKGuTallH_;gp(1`67dCWsH7Xw2<>JhMQQ@y8efqdx1wc9hny1QnH|EGxvSfR}<~x#ZRXH)8X9vh0@ymIOKeREyCLZf8wi}x@^-O#T5_?+a8wejC!Y9-k))h`NiCQk!2BK+o?_9vzrrWXEqGaYXiP7)F=pz~*AT-`?hRx~V#7<I0$dp`@YUXDCpJoO2OVQAqRnQ4>t{&}_SQlWnP1VZ?&^3$1L~U6>BR@ejIhfPoX3pUzvgXUUXN#{D@95axnmX_Zh!nD!fj%{s5pbxyyb5@;K6P#R&1=qo!_mL83dW#MZ!559{<^*8XhW`k14An_k*lAxbumm!=zR$%pfHLI(+%TfmY_c`Oy%locH9<m8cOMrFgT-83-NaA%t^1cd>r7&s}&cSx<s$06-&qgABH8U`*2t3d)-w!j@b`Pd-HdE2>LgfX;;I){^no#ZFn{GidRFB9<L^!&Vc>4Id9p-`I8#8GAX3E(b$DZuTageHuywGuFfDh@T4eS)p}uwg<rmhNZeJ2HN$gymsPmns|2OlLX-&&4`Zj%&f&Q37eqc{+jDMFdi&?B(Iu~@#)AeIQ1H=I{g(E9+AlOc$(<&W4Fkf0c0E#D@;*Bv<l1Didd3|;LHV!@w<{?@zsXkMUDyy@=S6gCM^DbNc+Kd`#oosZ2G`F8uR501M5YJY4?$Uvl4(gH0f$Ery~^jz8l<cs3u6+&p_v7?2|;eNZGtvmU87Rn4k(jCfm8j3FYHx`vm~JC;>|&vz(LMy1!5dO<*twoQ;x-u1j}3%JppM8jMe+JCMF36i}UZLCo8KJhCNiJ3$+zyh@1XyV-T7iJ@}|m(&1JR!9Gf%#@13+<x-}ns_{Vs$x+SBh3WRdr?or%RNUc%hVa?V2d7urLT1l8fWR4_fHQ64wzZxWnW^N`v~X=+^g|Zao~`oSoW+YlX@QU0ypzg~9p})EYsT`vqCx4~{NkYn15OLYc|@Ao^MJ|c78b17gkl~Nml4w=&0<meZ%{5jMvaFvEJpF<Mc>d2`0>MJ6;t4!glL=-Z42$JEz*HNR|SPKDhY>5Xh;ffnN}g4*u%qIRHf(wtiGGyA`S$ZDl2}R-8Avz9*2WUoU{Q{#`xMEbJ>n+YF~@^KuA1%vSa`}#yYgp%1yqkCuoj(DkgNPfdubmx$-`;+dDqvHFNk%P~zKj_wNZU(RGv;1Qa*<b}3g>)Ce&Vjq~azz<A@~h{_MlZ)jL)PU50}to@M|wL2%;*nqylI1$D=Z<*pv6rrFFX$2u<*An`;2R>L30`!*oDtdWKxi8EO<8=rLbB>j{;No@0Kcb9rcih+>1FI^UVGC&IEGTTRi*VImdB<wU2si7ZhC#I8M3;0pa19%-7lu_VV?VWCBTZXeE(iu_U@PYpW)37G8fvx;A~oU^9<MwvOl}s+Z1R~NM`ic<NNxO*Wj4)J8f0LgSxH(rwiNeRI;qJe$rI>N4w}|XBAm8cw<{b7oFOou_a*-UXDCEJ0-2HB>k9g2A2>|0fl3Fb^|uckS6od+z9tNQ)|u#$fB!iC*$LX!f&|7dRUEzTh59=l-%D8;34~)dR=lM`?pH|OfwKds9G!-8U8{+B#C#p+|5wp0i3BY{Cf@7apIxD8O&Xu%9`WFzoNKKqj-?-!C2U#a+-o5DGph1@!l0%xEjR;W@s4*T(!A(wHj#<D7=6KinpeH}&CyjoP5_OGj6Ic-UId5%PV0Fp0=FqGKohBL&;UGjr1tRRH-GRScsVQPJ(D`R`3DH6E-CtIrL`?_%;u;=T>%z#yJ6*m&L|SB&PFQk*LyXG;dWd+DHlQwoAGlc9d!;}kBR-d&9(fIlw<OE9lVBK+f$}jNxa|{Qw>SqS`~?yALRFuAk_eZrtHT3Ew_x0J9(XDSG*>sAUyl^W7j)Kn)eSyKPz0v`=$nNO1G6|HSu<*{U|H0^+~an5o$?w8?(bfYJCmb`tAO_V5Q~Lokml*egoA*S0dXZvxT6&w)x%Et;UZVF_5o?_4Os`1_E!HF%te#LX}iV15z1`d&M#q#kH0%Dc8D=0ye*@S$Htr#4-Kc+Oe7lCq`A)*dL|IA5GK~6TR2T){Deu(<gvfIvq`=jVG$WX%rhT>p5NTsU8QEQ^2c(aNw+-gUG(uzWyivPc-^5cc~}eBx{kT1470{fzF++vZWH0pL_Wp#VCrOV8!hG6t0IgM+OWnmD7>y^d<q~J9Sxp^ySJ*!aQA<rt}qp+X5*n^b3uw4it7o@{{aTm2J}&;oInW64_3!bfHFiai}$8Pq{gBYONaGwM%kJ@t>Fg)5cF;^!*aE5ssy}M4YzgQrIZSX!Ll{PoLJ?cgS1=_%$vaa}D@ljTx}&tDpH;<P;A3^W7eRkU+++!=cV@S=7^O)^eSRXBF|LGEEg|9LhZqZd%5OXyR$QI0=9p9mbe40_fr21!3X`86&hIj>Scacw&<x*y==G`aaE_d7A#05lIk^ATI~~52SE}xoNU<T%I1ds6VVUUd;?5Wnmt@d$40H&mDRYn<wsB$y%aH;LXmHknNc3;;POcBn>c6d4qD6#{5I+xMzJHpT}V?y5OZzI}%SH2WPVq=LY%YWQ=ETp2q5YUU~L9LpT@{$>E}VWNGihDaP2$&H^L%2AuJ>?+GVUl7}HB<Gu`mF9%vHMSp&rqC`Y|JAE4|^N1UdrO0{ND>-AB<^iULvug4Dy6j+3K8nE$j7^D1$({4?$mxnBDQ?Ld;SS-nN)k1Du+;iy07-P5hyUCKhbIe7a&Bk4_{g&33F={ykIi982p8T!QDy+Rr46-%9==~2kzdi~uV6Cj&g#hN)tR1(Tv~+_d>rWnK=Jg4;ziqpc!FnG$FI=V!hvMK0fTIV7S0L#6iNh_DsMqk8X85yU?6j7kgnTbNG!9shhjGBZf<h;^?M{jhUdYMkNR!N&g`98uM^dra|3cPt$A7i{PqWG?Z7A#aw*pd@tx-Z?YW=EG%K;ZVJ;eldINLA{gUjNA*HP<&vqZd9$oNd`R4E;ndUn*g~crmLS>7G1uSTVC3Cv8sHX<m6-Ui@WR)v15Uy5l?Rn6ezF7J`>F-WjXwoshVjvEwK<S>y-CbEzP?7X$G8&NjLt95Jdic0k`=bF-EAqsgam`DJ1;k-fSpQ1Y11p#zzL~)Bh~|Q>n@I_?p*n6+_eb#OU?yZ|;!>$P2MfJ(C%prXE^Ee1>YA()YD8VoCr9Abx5jx^e4NfdA)!LKP<7tH8>CWF2$)&pf%RedNx6uDAr%V_t3^(;c?`r?5_`=R<vNMEK47z@C9G(5sI@!j8x(i!ijs<4CYmr_q(IG}I4g|<4#)@KDpPp1=JC*q#RuQCR+-GX-+sre7+Qrt>2F?>(;NXrMzamF!5LGd&Y2>b2?NAOR)MWD+qOLuJB3cbFkQ|I^a14{%QsO2{M6{~=Fam$lQ%$NS%8x-6JY?<1C)uyQe9D45jaGHn!g?+E=n8jff(9H1Ky-kN-O7W-V`5$1=Qo!w06^J&?RSV_3+?}U>_ErRc;^OsL#ZYqWzK#m@G;rXnmv)q1cEZ-^1YpKzQDIeH8g9I%PQYAWtH<TBN1?DQ+5isj|Xx@8VdD*xjeafZ|YK49w#1DY7__^w2x_ItP#8X-WTeGh!e|RPqA@tNnX4F(@9h2dKOQz06}25=4Oi09hwKpRupfa9)%B!fmMxv_1$^+5$tEsxc4DQ2Z)WnKllbbwT|lHlybS!b@mkF^A)WKHr}}`sZDd=lH8t!>*fTM~Rt;8A<vf@OZ(Molx){qboF7sEp(s2KF5eh@(wk{lTmjJ1)nL1H4O>9IA+cyby8Vk|d6NV@O;oCXN1Z_;Bq5C%k3LlREm|+fP+hu3hc}78qPWiya%KQ(s<Wa+z`HMLgewoWar|*kQ98weria3S}Z!e_G-_B*p|uGd}1F5><QvGH3ANs^q-X=BBLT=L4!YXGG_!qFeZy<0{Al(9^3A<+QM?%G=^x3PpF8psAlFH&g){z+0&A*%)LAs5AbJB*EO4rw;kvuURTDg>#U+s#t(IzgXlQ@Q<QBKQ*XOb3v~iAh@dAbnjKf2(d3xPyqw05YZY#QB{H)EY3W{POudqjcG#FF6NZUB?W+iQDx^9`@+~cfey9j++>Z?KNWJH^tH9RjSu(TJ1&OnV@GI#VLoI8VDRw=O)e>>e8eB<|GzSXL*aP%pIt2psz(G40WwSvtog*iZj|3wT{Gk{ax6F3y5Q;ztxps_-^=-Ek%EpQ1{w-rUy>(N4JNu^{*BNUnpxJjQ>t{B<lRlUGHNQx$0wfxqAm}kBrJ~4K75pl;b%<9_}xG@J{cNhs_l3AO7WsuUK?-r_CofPY<@?&@f#@|X-s#UPE#tJL^5fHqw%YM-)<CT8r(Y)6oe-!D`^JOCTSc%{kR(VJpe`Oz`qz2;AT)Z^$)^@kY)cAbXwKG21*+GZRB80>-)xW4gAa#=rVPX5VtS)<Gt>tySyM%5cf$4Lml33?O6;7#;IBVfRF1ivZ91Y6QU=0taHT~?ih#??j*!5p#7NoAz3K;`It>Oi_9RS5y3H1u2`i@WYpZMEBq?&X7n-QRwbh8g$P{8f>T>=8LGv<wjs^s1R_e{mG`a%ZZqkQgH^QozjGa|yS5Ky;car!>Sa0|AbY4^;_i5RDRM;{G}f78D=r@cf|gzeHR8Ed<6*-2t^7wo8WYGBjzG1{`b)}r3$RkKWtuzgxc3aV+~JF4pg$Z7uA9Wq>ivGs6o+US0%)@*%Lm#9<5eLv_=a6-->Z9K<lQ5iKzakY?x-yo5&z5_#;j-oZZ*-zViNh}2Tpydu|89H*NHiJ<9%O$Kp2vCHA{qb4<fECtR^;@1<2JXc4yvAsq8qs;;pllmQ^DAR0i%j>s%Ge%@Yl%mGPI5U94eB&ZptX&S2-SK~b4Q!gT&6AI&($VXxFr?N8z?M_Bk7f^Ev{{D{VEI;WlirmC^n5iTBs8wSp<sW5jSbJoaw6jy@22KBzj#q)r+GYsMUY^x2fXJ9^h%K7k{Z%Gd=wS<FEf9MFq{@SV;r}OYKp?fzU4Y0i5OxW|oV;o|N+NcVg??E+_>*7`m1|1X;YLd5S@QCJe_6K&c)ze&)4bHiD;#S2a85rD3jD5eUbeR8w`W|LnV#7I(*zcycexkki7Dg|H**`-YA-)2HqT-Hy^byI10#moUaGu%PQGTSoo;*WVuSJ<B6b`%=t~{jJwsgR09pVGJTB=VaU+E~2Yr`zx5jH{&@wgFUUO+W1Bxxxq8HccQa*Kk-1&i~_LZ4Ls7v=)G4?);8$*;MYDP)|sF=}iNLG@JLupbQ3pP}cvx;8-_=~5ubPk<+1`!uvHhCiA0p)k3wAaSH#8&punuaDZ4Nd{+2&=ESZac#m+`fj6Q+ZoE{O!eN0(4^gKGvz$$yFK;#sKR=nnk_4md1nUhp{^oXFD7fE;1|q--w|~Pw;(6%ntBk@7Vexoz>A3$!ea->_H0@5nu$A3Xm~^q_QpQA;hqqTd9Se%Xu(_rXu_=<gx=5^_$t$Ajq<l0-7gqM4K<IBJ2Lg%jEF#*yl=;igN;jmj*dsQNPjzI8hnHJvOc95@=@zlJcyHbP5EPzd@<NL_0ysDD4A-U08%K`Sc$Lk&!q1woCepp*pv-P+0Qi`O28&9Yu`wMye+CGwpf{R4ZorlN~>cN(zha@e=>tA<vL2f@op^rF6dK-V=duaPrNlEFs0!2DMigj+QAWP(4&y|yu^J!I40>0T#HtTQH^cWpj&pTU1hq;joNjfD@i&sX2Ijg9iA{S3t=`ks$Q}kuf*#XKo>SSc9S!cozj2l>_r?QlO{n8Vw59-HiAiTxyrsIIJoRkY%@G8r=M-C70$65HHeLwaT+E7&v2_F@o!^IM8I;?gHQlDh%^DSJR*^{ThDt%gwF?gD!rXh@kQ%x)f>e0n})R~6j(uDs4;P^ubyBE%draJEd^>PXu(8kKXjcLfi#+LN~vz6=ZoIqu6*k|FbH2g)Xlkt2DtFre#{RV^0Oml-6%-3%n?o$&G<vNL6e<*l8hZGs+W?~(#9(RY#O%t<~^pRN{Y6`fN<5RZHLb+l<pQ0%nkt4lE87AM4%|#oT9s9>~ZjpYloH!$Uyq<EERhMy66nz?lbM119K38pDCGoUG0g&`PL_ArdQ)OKPs$KQ>!)isMatkNYLPCZh&%42Lp=bKI0@tk<l{)fj75c@%XY86je=L!(;uV8sb3@3l(kzLx}1&P&zzgw1=pztm$I$g}MP$BNHZX5>A=4zxdp)1jwY>4k$+X_NnHXTh?;98(IMCjw2QZ1%!sUK%-~91+I{m8GIruOr%k!uTQ>87;}Sub<WxF860!3VsFw~LSanBSG+?RQ}<L7I17{i@@VgQ`p_I|ZNK!QK>&P*$<OFGmmJ=R;MXy~JQ?9QGH^x79=&-CeLGL(V}`}AE$Q#1>30xJ?3W}@ZYX1lFzky(=mk7C3_S+I(keNd+?`!;d3~>@<Abv@FVNa_Pr!YIVAKWSnblA8A0*%!B7#Vhzyux7ZPI5vcOe?aX-tCXKveL|xWEf2NtuM?@}c9;vyZonJ!@*k(NN?lIU1-<H5(3M&-IAcJMl>O1G5B12_UwgP0@0JH=H4{66AM6O6BVR<DrDb$`@DS#}1ogJpPUaji*|&VZk8ro;pATXO1-r^;tCn<QMMBq$N=lQs9AEw7O%)#woq5I^PltsG$rk1jd=JOr{&S&}&Om_=RW%KN0|HU|@ui(KqlfTvAAMupGhL$kNBnewl%Wa>!cwSjm`Ut!M6LdXb!!_X8P0U=~1-`q4BQnbz(%2_ni&ut^oVL;2lyJO`(h3&LS#Yh5Sf!7$2D-;Fz@eZp%E(9`kRPoHCWF4!R~tH5*LEBS3W;^pHFF(1XC5weWD&&q;1iGAC)=VSBnAVv$z1C8;r03tRldHl;|$HTfp1RPcN<cJcz6gU*KbD<;Ez-K2NASa<9lZ319jF&M}O#$Ev)LxoqN!-@kD~hbg36b=j?}#s0uq{BTD9}COjA?K_j6o&>6<t3ZRh|2Z$kG*Cter5sS#s-sk|QDD$>mgbm)$*chD^V42g3EC9@Gb(V*pWN00Jgu-OHH)WKBX!iLIYrTl|Qk_NkKD0Al{_%K>C45wZx#(#_N~D5)9!XFh*K>3Dpjw?=y5Q-!8Q$SPPRekQuN%~zhcHoQO-_U>hvb2L2KoCDjdtv1)(I`U1B7bkmm#NAFixZk^ri4pl!AoOGU!0G_~8jPG4IJ76H+e>y@2cCrb0wl@Y#oAEFvMH4XW(5DRmMpYWv`inA-=4H@hLzIa5H7yd1iRzxKt?9$jr4<b930D7J;({ptA|9Feh3-CVw89SO}C+D6^`f^b5}OKngp(JPNu(B|A2D#+`tLP$P%7+sx~sLq~sLX5IKvtN_{Pez%&aEGLw1+W$Xlt;Z{9?`Xj<wQBYS%<(*$NtH>dqyqi)RSY4&%12{~5nGw43-65!31&M_t{q=ZzLjqjRy;;Abm==@g07^(@d;AjyC)q0kP(&BrIXYhVz`3veDb^chJkMq{@&~Y%@jrKGr0Ulie2c&yxPgGs80qrDngA=aj0!>qL#~F=mWd2q(O#_>ADdV{1F0Z)q%5y$c*=^C7|5u@{!gW*Q-+u#H4TmeF<XZFU}-9Mpgc8zku9fCFQ0k$%CjN$+RSo<ZsZ?+VkW|#6q}lk1WFZJ<pW=KVTMD2CN#{$qenV_c0|@KH_A_YAnWNjo?|1$Tk-=2SzTyvLo9(c;2U&@BJdFZj*Lt>?iVFEY0KaowthY(pa`X9J2Dw}-0h*#U#9U=H5CP*m_)Y3wfw693aOY-qKA+>?F6B-pdzqGEI5QAb32ACq_<X<y9~vo1+`Pd#t*B{oj2L-HwWSXqB3{22PF8Bpl)B`JEXWK!H^j}@lZ(GGS<WoY4Sno|2f@LJG4=s?dU(?50#s;0*w&qY%DEq#eW~aYsyjB`qaCR8+GE^g;l6fvxh|}gCGL1Yh@hWN5BD@ZoB_b1DHBM9mr9J0OFcn;+`YttimML3}#!8#tF*A#)#EGg*QTOfS%eY_khhr_WBM)hqE0t5`(qz&Od(}L~hwNO=NS-&kTg|d?`x;HR3bj*jMLsh$xHfhDscu4<rh#F7eGpoDzODI}_NHh17halH2CyBX%X^3Kw!BX)WmgJ(U87Kv~>A_TnasBdjnzSiH4G+f;NXlkii#6Bd~ZBS5x;v%$d}G%aviEcv_*Djr^*x4FMFq4(9|dTpP;saHB&h`n0rP$E6m#;zY|pw+TtK)NgN@G&53JZ!(fo64~P`x4v4EtUy|4H3Om_xMaojUy>x1Si2u`ns)oVD+#0$81Yyayi4?uWCc@+gb_A>SsNP<XT6O*20WUB!|GjG+DUa2E;hwbgG9STP-G&j|kC!@a^>u<h$1FkVFxAa7YavN4aiFxQ`p}F(5P>)sycMx|zUe(N5+lhhK!-T!h;~@2=u3S#voiDE|c-0Qc^&jlMV)g!yb4FQFzRM=~Ed3gr<}Hw+jE+T6ItEu_^MMjlfagW9{ootnNn-5p7rz>u0@gSf!|nBu9>#d|rFgd4xTCVP#atnqg=PwN%|*;EQ2%Q<c>L!x8CTL)=8I^b%w9nI+N_K^Y@cHQ{Um-Mtf#W$!Kbl$%J@&BY80tPq_ovj-U3tRDEZQN_89m>vE3^QPb(X<5)|9RQCZ5_CG?^1^MB!CqobsVOPR|~S4s%GPd>L>VqHYfPiof+lXmo2{t#<PQ>M^Ltf4iW7j)ha&a%*ycMFbIKzWCXJ`ScroTqb)+1PvYHtG8=q4=5THrl8BrTSDfDP1g_vQSTqqGB&7lEP@(1;=q?aI!C`ca-}E3NN||!BJyRkv6*MxxTbR_LN$F4xZ~BrjGCCqIs}-0i3T+`y^*t+r9H+phfKDx?^IROU;I3%v8S8{b9X!Z58#or+nWm1TYT+zm(=wSQeuR9OE3>)B>4hO6^%3cxq~gxMu=B~A>2E;}Ajr$-tvO|i_zY|)GRMh{M;<4&vF#;I1g;zR^h<93<2>c=5zckOQrg(CHB@B$PiHlw35!eW>4vhPV4hFk7d-iW87jcAdI3>lBLnd8VJ<z0K8GJu;wmfY<iy(Tt9UepxqgEG)ROwAd~>x&IQAViPDraw6Zw{0A*gq!h)dV`gHS+E<}N$M*|liS-`8D9995Cy(gh`Jyp9#d0b5W+?}WnWM|^QcUw(1sR(@v{04C;h$pC+THepFZ{v9sqY6wgolb<q>%>aDvk4chf!k3@HV#TwD3rmWnGVUTb{fKMfpFHdn)o)2}f5zR*pQbUgnd(8^uTJyL2G#jcW{+hkKYwh51;Q7s1P+4{?_#(LdIJU0yO+(a<k7@Hk8&a*?F!yXXnBL%twK*})8u;E=ZP&Si!Dyq8x5Qg)LPaFmNX;v-Qa%OH1J5U|1K#PRHmk7<+~KfAid=CLKm2PA`<R6g6h|60VHCXqLswavyX3a<@|+X3<VCvnzgzQB}A>W9X}qTr;#|!9G~^*M^H}s#RiEQZ}+Na{&5cmI8zA}jYI)gC?6kY>GKJ4*|>XegyDRTZTw!BS#Z9YiWPF0-gY&<`v#-eVLY!a>-$Re-|GB2G&4PJkl^=7<Ptb7Tk=3cR4!~}LZ6HRBo{86>}ukT7x}9>6z$D+pNHWPdUrD!Ogy5Gj`#{P^t_lk{VMNq!bx|nFG;weP)A`4t-#ai2#NvlEV-K7Ny9B1(+q`*>jfK4WOe%+IBE~4BA%#?Wn9HU$-tgi)0JaAye6=tTv4oM_RcUDk^%X1NBKGcCyv7ozgK8-;6#b4>NFLqVru|VTObFY0*yhS6un1OFh^g@o={?Du2<FzFN8*I9NlRTUbo<<Rb_+E06U;M4*oZ1L;bANn*<BU?bIg%4J)Ew@au`ZhLuC1c+MH8o?vlugxOY#g*k<B0FJ@CpRPJ8?kYeeYax5#zPNY=md7tHPMZ`^(5T6KVatY-dHs-pUlcU8#LdrJVZ@;ZDt3f@a_I`C7=+&N*30Dm6*k@=)m+#QmNhvChwN-u53JsUrk=WbFyf0vh(p#lCz<=)&Xp$~vA4z(3_fJ6dCcz~5+Inc_5L}@w*I8&r6}Y|h-;HDDWG1sT(*c8zV;$XKnSi)Hch;4W`XJ%Y#37@;Dlg#b4a1gSz+yT)RJN%(3`c{(Om;|e>i(<L1vzA*5OW*#+V~qF{mPC6s124yhXN^$8vqO%-`GS6=i_%G9vmBvj=#ean?FGwe4V~JRijev~;{fP1X5Ow$Gx4gL+h@0+F{_pmJ?t8cE&&$%tjr=Y%VBWv+{w=D}!}S-TEEZi6(LwKj4d=!oUqYLx$$7ap;jWdK1ADciU=&4qmddr9jJ$8vQ%HS2l?dun17gj%%22nV{L3s#&Ng1)Yq-ZuA=7FSbpNpiKTZX#PMf?Rptj`_g&QB`epud`l0!0jS{>!u65`JRG7Y9aJ^P?A3adVzEm%r*i6?<9n3MCKy(-U1#EK>~8*?khY8Y<YHh&jJBpe*<V1E9+M9x{_rK!0ZSo-dyd#ndiH)+o^fdsT(1Q)r6}a@jT5ZrqFxjT$U+<=S^x&cxapn9lBc6oNoly!9uLEV==E7^lXV9gtq|cl2DVeL@Ch%;a7?m0GwgsRPFjwK?iI1Kl&g&za-wQDaZbqa3T!S6s^y&D5qySHv=z?(VN$jnp<^y@tE|cxYi3evA;&nfg-HMQ1xg&8&mYoZ(;L@z8!FrZXBrn<<^BjB4Z#;TAWa*b2)v)dcKl{BOXx)6{dHJ;l{=ZUCr#$CxdZbwnGjgY1@I_og|=Q86I2)<~N6xJv?kP?_;zd28JqgPKC0RQ)_{qjLukeCirDq>{bw8tEEJZ<bfh@#-RuJtBVm><pv91-(df<K=x3U|F3w&q6cplGnQxUB@_e&#jJgCk?%b|`H(e4G_d&<E{Jvb<!ZF%O)7&VF?#>SR1^i;x*iV@Ux2h;B!dUb6Fo20_TVlC9|8%$S&2qkOT2{160z<Z0LuwNS+4wl@iGq2Uq^XT<hJ4_T4lMnby(S#E8)vIrE_qSxSrgqe&;F=K+PDbvFMiquls9}dE1crnsdx*4|oPehfw%en<8B-X{c-{{Nfn~RfBjdbZtyEph?3q(=@chWK!D3rSc)!Iw8=_RooHZsmPzC2HRf(>p|^C-6YE(pOUA3ARX&``jV|$**OALST%^{A~jM1L@ci*m)fHd(KQzCXOv%(;(bTgs%K{n)i;R4GQn)C!ZP3h2Ov7L^uVr1kWtYmFw?n@or#%5h^v~Gm?oA866l505K9KqbZ1gJf{U%=ep~EFGg-M%7ZD5%OkPVSXWk2s>xBNy?u5Fm{=u(o69gMdV1PMDl@Hoqpt%b=$Bn%$t77A@{Vc#U<L~3`E*u7kN7hmKfEXok?-hfj1>ExtvNdHf*{Medr!Z5~vQLK49m8589XEd`{vLC7@EtULw-*=eR_%%XAy|rbsUb*M38LK?6DSI?MYV)%E$sZx_sc>(zhw7(fPTNRv-8FMr3U0ZX?rZ3U8dmlwkwA};~J?W=x~$JFue0TQ-MqM5uP;$(_LDuaYLj5TMS&o1WR5emP@c{QR;N3gh!J{NAU4!oe(Wj7k}*;yv%G`up8^SMg{gVI1-Bge^QkM&2q1LGDlPyjXv6d6VHz%n$UbP_G9pweN4K1bjJf)<EH=7NPuq_gYQcJ4G}&dIUh|YWYW%KS4sDL-0u{0%1fIDDglr`v+FT}pK=s}T9tBp^@K_QCq2PcEK&U3mLc!VeVI19kqLve<?q}=j?QxQ;td_#jrCSZ_XJY<mm$`AK)uKMc>z)=jNSP<6qVXhVi2K+H~bNfn%Ok_W@Zoq9gyrP)Z35$!nZfy6oEMG`SO0B)sCURQ9GOiS#F!<{$iA&)`YR2q6uTHV<0P1L*h}Ae4Rb35Ev@1B;<>dKZMjmKgUSOBC-sxbKIQdkjm-ny1Nz^-&dTqA-BFsu@vj=1&Rw+w(`ZmSu{D-iNddtYI77>CZ$rC;~wxCK<iPhH(E^pji~JOdMep{{u{wTA`FqZd@r_e+Ri>(=h1yS<-2RPF9oVHQ86@p1R`dfog*Up#}}aJnuIUf1Dmfk{}P`8?s*4HneZ&>(6Zd_Mk+NA^~i*9g(pyD(&)Gq;u@gASLEgN4-UBTx{k1H$Dcfip?D`ECpdJ@z`QKb6*O~f+GF-Weq+!8$6N<DPweKukP2aV^axVvbzk2Iq;r5>s17R_lsZE0J%CY+s^z)%;0S0gwy5$3MedDEwdD8Wf~DQI-eKJ}Qd3xSeU_FX>$$WP>~r$LE1IlLITEvPBUhWrHV$*yQ%_J<7O>2=P(hzxHk;}H%S)RI=rMwi1paqi=0#a-Z-^=D;<zLj*rW?eSKwVgJ7xNKwM0Ruv+PF5*gm~}0=1OUaa`Hyxw(p@+WM<vb0^Ff$zyYRjjN$iRy}D=-z0)43qimawjdl`%As*FLFFYAhPI?i@w_4fI(=DEIki$zag3ACLDq48Ti6@nF3e6+fKyKf{WIH&l4<nPknXsD&clC>8+;H4r4XS#`v%!7j~vQNQo(u`<j;DTs~n>)nB+PlInKb4jp0<4Lwhj=C9>s8lJlc>Ym$gk^ja~C87J7(!xchAR$F?Y35o*z25KVUVaX3F?M=_==NNm;ipu*8y#7?j!b)S=D*zw3?Z<}w<rrVKYz<(Zt6-qZ3`Vpvs+zh??4x=1!QUE&V!eG^ZFxV@+kHYdB(0@FM~JZe`{W2VW#CaE*uXLnOZ7V;JNZ;xrGHSxTakj*25$46bPjk+OVqKI@uXc3dEQrJ6N|<PnE=t>?8j>7nPhRz3)D#e4yf|jGnbdAzd8h$sXsjq;04<2w^G>gtyqd;x^qNw3`~9QOzKiR4ul`-12O&Tz&&#TZUF=&-#@4dlzAZR;5@L6Kdf+-{dIpLfnD%P7JJyJF1kJO3Zf37ktkCalfKL~Vnlb1TExHDKh(lq66D7^#t1$|T2Azxe*VT%ce2X=aHTCw>_2V~VG$IRoZSMZ;YC@DbTUROf=}E-eamh)%tF&Q9lhfyh>UgagN^(qSeIW*FPm}_P3TpZ^HeU|+wRNkSz=^3%apHx$*|@=aq>~Bny2Khkx5m@aaX~FgGM)LP*p3JCAES^7_XsC8muY;)-(m`V8Jxat2)+G%|VI~AQ-7NQSRt@`fO8QRWBAnsgPc48kup|FL@nxs+6Xj2hntmh=7z;4OiTo%$T7}l$C84yE2gQ%2`GH<o27@j@HuCDuNTaR+V`M;E;R-*rG=wPE(Is6Lqpcigk?$yM|dPc%z>k4=qA#A=Sevn|9pF&p~00v7lP*5Ow+S0INE{@GNlGdKnD0Y%k^_dI4h*{g`f95__5UzK0h^GXxJ{<6%x!g~&x5M~|j4+?+nsbF~LsGd@bO`6deAF;Wk)NpEgiaT<nl>o`geJRBt%>XyuppW$M3fWIrs^~#^FjF@5%oZttrudsTPJ$%kyC2af9<+fwcNm<GonL>?s7q>7j=TJ3luXU4W_=+&Af3W%09XxE;nLaIcC9DU|RAtXHHWjRE<^4KW{7fxAtrYQe*K+Sl*!A1OzL*M5bLo~QF9}0~K+14=5w7`V>YmI}KVg=BNJaD6@R&B5#9{ft9*0#v(>nAC&iFFQYN~c}?YPPlLR6`8oF*YZ7GB>T13dQlnBl^|V>}(Uh-}(lS?$CDs2d^+hUY8O7h9(z5zD{M&h0zcLTBQ{sy4P@hrRUK&TN=Z)kY(wBlGxYDtzZ4S)SVfOh(8r($lCzFUZIXUj6}@1ha>{2WRn-4DEhw*dk@AjK1mTS-iTMANZ=++%FDum9)z%aOxM~_+~-T5)7T(6bqVgte)+8^j2)e<^dbM?PkeC<L|Eh?@FDJ<5R4qT^6+)^7fKZE0LO7O9(+p2nvdXFen$SyVl_56gPy3TL8czMkyUyTZg>XZa;6$^S<Z1kr_rbM*=2%BN#`!P6?Z!71besK6}pqOC?Cn@B+g+S^#0(U3<vJocOQ7)UkZ8Un6VlYcQeXi2y;7iy)Wd^2&e0O^UY&yU+L}x|qF=HPi{UQTf(?S4qZd(4sbQQOYh~WW3qC+3zU4c|@hg31+5?D|ops$WJE_)#tHOKd|g&UN>W7<uAC3)a>?(gGXrwqhMuFyEZ_gUYJMgN62|BqknZ6%1Jc3sT=w{Z|olz=-YEV%29BT8&+=TeHZ5qN=9S061#hWzQW%td8$|S3Mk%lugg#&eS6_wI4eQ*2!-Pr`ED?fVg`FV;A&Bf<1}dWza$hF)WfdDbgdoIc>-&a^@&{rF3!eOXdW+sw&q04{XSmLh5yq5C7{`rlAEBIQRpke`tWu0IYHelB2^BP18(XBB11LgSRPKQA?qXzUC~vBj!{+)Ei}cJ=%pL0E(UVih!uhA7Q|YL&^wVA(9Cyqv1X>O182&EK3tAJ=1vQQBcig3!8UxeKWVQWYutg2Dkc{BhGZmWXsqTj0mnT5D;dk)k>=K@=&nr$b~*^Q-huU*XofzPynO6U+msh;-ByMSelaJO-rKCE!cGot&fvm>^V`;^8W#hAFOgSPf%p=qlfbnOo+AB5%O*U$yTo@{Pgf}F^qT%y_+sD^fg*~OPV2Ve(*b%hXFK*<)H(4uPH(L;Y*;>gU#SIE{0wRB4UUe5XROre=eALbu+SJU5pk4u1%O>ANDH7PmN!8YQI<hD|IM0;i-c1UVlv6JcZfsG_n*YA2m7J51XBKR2}QS*MV<2Y@2;apOn@;M^WdYk2j>tD4nV*_!te3HT0NcyeKBT;Ti!Wa$HhLCwJzA~tHRN|7mjM&-!%F-ghjJTd?lhWLWLdCh1+V*@=CVx^A<0&wo{^ETj7&D9Y}ahC+$phR~-kY@Wt7>7G+njgnWELtadLpfq9Fh!s;72)zoP;prT{Xic}bj!bhrJY{D7dNH=O5^bJDqHNi2Mk41bvft#QVdyEuX`B{uxOl(f|xxl47;la^KY=|jbXah?1XYDWg%!5>YA5#fb&1+1S?>ymVjgJ`JnbrJkEO%IHeLze}IKi(8E$tz$sBQyB#(QNOK400iuT{Mz7i6Hn?`*Hwjk)OaQ~hCXZmR^{RNduE?cw(H1X9N{v!4$yg~P^FKlj$me|p5O$qex)a<Hx>89*K1v(55Pm)K;ECXb_<y9RcCXzKiL>OKI@qBbMpE+Qxym^$wyLV|vjJzyblj{KBpIr{Xqd)5`cIKLP>9VZ1Ysf=d8SGP@2S(#0e)ZL`-qa?y(z~Vk#DEam}uO&>cG9dHjXE+(gW%2{<&4Fi-;@_0VgFz@Pc;jCVJujvFK4`?rK3HmDx=PA0;c3Cm0|ASIq!jVwjAoH#$+K^O&c)<Oi#K#KRN#S+kn16*z^txosxmd-9X+_UP6;$~bgCAzS_gCkQZr)8LcRz=i25MGO^8p{R-s5}+72OK?EMG|@PPoyE`%+xk5Slkr=Pz1)NH>Fx{^6`32~)expS7aR9`PB--{)TnpIrZYfvjdCg(f#w_vE-A7-qmiX;{Xa1~_lSx|P&aDZoi57z0a61GV|e{fBjN`g$WxcF{?k(CC+<ZWNDi%+0Pm@JjFir>5U%EX2zEW;lO@(~|_c50xzYR*jhdjAFBP}rZ{F|@_bX@qtm#Ae0EBYG@6jtVN$D?&r+3Fvs7GLp1C0rgL<V4R_rzUpkaEbld>J2Rd?TrtdH;1g((Kt@BY5QJV0<|ZHAzl5Dvd3jD4Rw4@o^PTti!rO)$h`R8^#<(e|lkN6#ftyGU=%7HQRY60+{XS|hB7?&Q1VawuO*Vu!TQtz2mr3otY--<~`#L}nausM46DnKKuL6753KmXMT|yspvg}BaZs^}v1pQxkxBNuzhhDxSPTDpw_NgAm^&kK>hIVax)h1~O{Q(KSPqO6N!IY!}fViV?E4c}b*dxV^>>_agzX@PCAV%<GC@dHjP`R)u+k#D5cpcbV4_3E68bz2+oG}ZCnUOTP)-zq|!`OJ@iOmUUYcYX^`Li(-IMB_MBfXR<*Z4m0tHlyhR|0A#Fq4#1i@0#)J5WhSCJ0_#EL)KjE2s-XX&l}gWa)>931|&>+4q=_{HYbMb`9N=i)QPWYEltcetJkb3Z%ZGqs`r5`tOxtY8&z+bz<#%%Qp71jIq8%@fMS&9-X>nr>P1vQBFtLDA1E}Y%w%cLT{p`h)^%IxUj&?$`uqSJkee3Uhcwe*UbMop;egP%DI)$N}n+2!st)$p(Bwwx`%>uxO3*<9DjS$4nC$AE~HxLqzTORBJ7Up!i-VB11`!<_;Z#WvB=(P<m(bh7t=_Kn=GhQHujox;wsoq2Bp#}H~(A5fgMw??Ms>{s8Y8Ou%_feINf7~R!j&qFW!rSMW`Tx|K$Fm7PBkhG~@b2Pd_-zr#rEtma^60e3ZZ*vtw_VBRI$VE;VI2;1V80tZkZ?t}+5Y{MC*quS$~Z&n>k@o$6%=Bn;fFY5f`%z;N{cX0g8FlzV4*-c7sfN-1j$gE!0DeLy!fG80gePUTo!Xu7_B(XVs_2}+xe<^KJZq#ZKf43Hdfc%kWn5dP4QbqVA+{jovaO`DAt`qPFE_{^aG0O_V}A`;WkG7~TF>p1Iz^v`-wFa)Gh4pT4Ti2J@T_xu|l7gTfli6Z!i3`qC3m1g)zMMRR0?*lN<G|U!>oK)jzkatYK)vMi6291j@?so9G_M4WsUADUBaRzZP?0pxhdhQll=dO#hBo+4N)5K!D&(<qhL<VLnHgni)J1<nv&PxJT;)eZ~y_F{fol+YF1oJ5r_wr<hlQIB)76?z^+5qy_kSN?ZYTt0kX@g{#Y14*Eq!6|>=!T)v*3xDNkT)>)@9RXS5eSWO^N}6{zQjW6Vid%q)lMx!v4}6mf#^VW#ay5^h%z|t%?3wuv#?fvsdj3`M1s}sjWL^C%V-qV>+i@xvOeS{qIjp)!!!}!3%TCf{>u$Uvm#KgiJw@X*1I3J#y$~q8c9-N7Taj!WFzpeh6h<7#6lM8;2nv8k9iCDS;)j>`PSkKo2is6FbYnX{+5Kr_114bMvD<G5WEeyInzH0gy4w^oBx$A{TZu{qya9T0gJZC*UE5sy1%TU1v7}`LVF~qlV@bvHq4ko=pvVFWn{=C?R^BkTjws3On{Q|ve#)w6qfqN_guK0Y`QxKSY2u96*6!Ky8FeZmKbw6&OQ}o1a)CMMeVhly+yqJ(H%1Cl*JAu{+(69PJ2;O0egxw2rtN<k|K0usM+nPadt9rgxXKlrw*rdf#FLG%G+u>v7N#;s_lb)YZPY;z@tHMx8JHyY*&DK`gg<|x7*#o=&(muJS=bX1@~s5${k~}=*Is6KWV$}jZn*p4{3IhMA+#4FJ11OyRRGy#WTc<pg7!Xm$$RCv*zu*mk8c=Ct!>|ZX7!>BeQv_^yC-OrVW}U)7=tfVBo^uey){yX<aF_x3lsslpV)?{`Gc(C3#p<L0;F}^U8?Irh9uMjl-B9TD$pm<oZy3#-&tTJv96{w*r}xudd3H_67GoTS%@hC{Y_2sXPLi@58#R%VJh_3Z$GoW&^xDFIS-zFrdj<<Y#gi<?GXq@ga(IZJ$rNxRrOD*<TDJ82|J*LS(Oc94mf*ukR@Df5q;)|NFl3-CjZ_@JpCrq5iylw!uAPL|S8v2BSAY5bIP4XL*@1N)ag8i4eIn6kCH0Y;&chR6N*@)wjwObi~Dr>A9{h9jBFL%D3Btddd3!t0kE`58}&&$56eYmI;HXOtFo>!oL%8+AVD&6Gb_~qx%SH)|!~aol2!>RR}rLUW^C%4_44>tn>k9z0HSG63xa%xT9C$?O~~jb?Gx^hVZ9bD~%F^y28^g9JTa(_EyxYY`Y~>_{}Fg!Y*=5b5l?-lL!N5{}+q?$Iq2=SxSgAJOLig3?yhxaIOeqVgJs5jp`F{icW7?PZU?vx~YE&zp%6jPiFB#YMlI}A*_fX-{ymwWP{T??(q0O#!mK(PgFaf^?%OuQP|hPv5$*euZeTF-=^F|{5qOBUPdzWMzKBub7bP!YgZEBf4dCw1SES*Hyv^b5!c`uC0uviE2x4426b_eArMDWVQA7>A$)b6;q2-&M_deci2ZbiXBd<Ir^{3MS3zj7m3JHpIg8n|0LmW6xabsgUZrxV+q_(%ipXF?!s9aEq(W5UQAZzvx^R;T)aMr1%Uh?)loW1yOiU{eT8p5Dvk%zJIAr))m%!am#ZNlXeL9!t78lx|b^93h7cXhKk~tX!`TL5SdC<l?Co6uW49QA=pL;3t%Y*`e!iZ)Z6q>WPQX!Uw0V2!E8k$}6!EE9K>2(xtDv~<oLSc}WQd=<vjqVN+!lsQl^;@<^$M324E>rYnZ7)9EFib}dTVZEM%BPi^p$no`fBl#S-Wq5vqkJ01lh-}P4|j#xLT(!zI;;fFezuR)z|{EX2oT6#K*)c90O#81<(!|0_B7bmI@J7I=?MfBEobwnO@~GKy6NuV`#R7wgt-rznHGImYwqgzSOAmbr0-5s-TLg#B=no33XDgGUZUOvthD8!x(ahOQly&x5Wm?l>IBSW1ZkD5P&;w{_TOJK=?iS7zsPt%&jWKC9zb@*-5E(f9Zu-8;rM=DA#r+fLGMp1Jl}x1<-tnl<H#l;Y_D6?!tu=03GVKr7epe&xBpx}Ju1|fDlxo(z&d17${WZP72=nt(-5NXU$NuYeTMd^llZfR)nzvgD4H@iov?&tWD0dw=mXTOF&r=p5w0-ikr>X8w<*~$0WORyt<@6*ZE9BXkHJtqoVI3&LTmg6lR;^!#N5g0s8qls4DfNu;U1({Bhwz>;|Rccqu9Bpc+D|z50I}mwEddE$YUy~#HZU9Q$H&j8o-Kwpx<C7+#Ky9Z5V`h@xE`O*bYV<H;~@Xd$g4x(E$?0h-aRiZO4N4gNwB7XMkOd5b^>(L{{Cpe+w@zTxBlay;9MS??OSEj9-#7M3Tp-DD)oPLt!LcE%vx^`m8<OKEb*+GGr7zJ+#rDor?HWfSj*;;~0b+$ws9=;DK(p^H<I071~OUBG3??{Wol9^J~VxBsaB>R)i#b>|6g!iiG|5AaWmY_eegk09ajmt_GrxJyu>SAh_}uV{Xz`k6=Z2{-s#u@y^Hq<5%K|(NRG5k^}Z1*89H>y-<IKx$gH34j?-x6;m?2jtxDuegyGWm4EC?48yOK%St&sSS9rSI@nlBEa93J03}~Y@P=?30qz{EQV)`FV!+l7HK|j8jem%z>E<yB3R|x=R2qpb4HApw-5m+r9Ry1*mlD0F?%3nZWEaD=X~@54sGv=lJ}M?O7AgXUULujqVnr$vB9v1M8i)f17mm6t7Mt*A>s-0T(W1JCi`d~3VueOvr(kZ((xj-Vrzm-3L*&vDC(RD9^rBUMFw;dgRB1WPECc+O#R<*qlw}5q$wo74NSMv83gR;CBDi)l)v^E}IBn7L>e^==hkGcqfb66?vXrbZx^)?0*|DC9gZDhIyksxqSbO24yxYHQ^2=lcbOX3gaMhoCC$Zez3Gtl_vLf|6C@E37gBlO^-0AL*wst%Y2cx*=P^ki%ITtUL-+kq)F!xjS0lA^sGkc|a7iX(DKUf_L&iOfu^hl)HBtQB~wCZJA#VFu>d7QxDuY29a=CW{;Je-$5XM^646q#I29B>h%qELR*)?im_zigFZ2vZ_5UN<Y-c-irE2u*)3)Fb33g!1;G0AR5Efd0PFi!G^KhTR)3h1Nwy28jo(x|e^_|H0I=Pa5Rl#@@st0dysZUjN(6y2@H&3P+~)@*XMPz6^PgzwJHhU)<4T7gUPKwe-aWt*CXPKhy-ZCx1#{E|)9cf-$i5;>O=Xo!3yxw>d#wVz~20s80yD2}0<aja4E}y!S?X7XvVT^m6Z(FbVFDNhJOaH=?;@)q$tTDs+f}O1Eb6sQ`6Y|1Vy9U>|fw9wBl$6(ScsIaQ=km&du|UK+Co#eGiKGv0Ty)ElQ6c<%@cByVNM7l&ff;|A8U;ob6a_3R}c&Uj2<n^&vfM|5dbUSBI^l}3`yNJLhX1!mHj(|QSDj0RWaA!lX0=B1qz<O|L7Rd5#Qv~drCO)nf*RKid015tM%7#}=j3Nrpc)mY=@KN5<hI09OuPZIYKe-s2hZME~fv!VJlgFg>5^>GYx>i<xM23qH){jm7S<yGJhbGqW{3}*S!v1(R1&?OMRi(4?828;tXO}N4&@4+_*WyrIT|K=FcOD8gnr$F7zL%uY5#_v0VqO7s!YLg;k-9|Ts%LHK>wZHXyRA8owqRURT9-2prfO3If9M`p9B=8IzLp)?3nF}Q%Xo#Q#GuwvqR5m8N_lv(r%_L5}{jEcPm3~!zni-S@10mK`N}K7EXZ9Yzf3BW#)#>>-+BFip<wIF^F0AW|Pm|{Sz;j+QF#LG`N@Ju%O5s}+Ym;=}Ef$Y-Uh-AQoiM@y!}VVE3?O<fyzyIVzt4XTM$Rf$({l;EYS-DroDrb;frEOurXP$$967Ws(n?krWZXt=$B{;mOeL7>NJ5Gkgfi0c-CUvFLvBKSUsgTK0)9AC6NwoN{W;gpOfe`b?E+u)X0I5lLe;o*lOl!Gb!x$uKqz~sh}X)~=Nth|FE5u!dkx1)2Sm6lRNSUoLX+8V(t{$+@Mx-_ZPjj=Z{wIN9;elo2srgLZ2t;!&`2kUA`U+5@pxHYIzpvtOF&mcGu&KmXC2?v8903mToGs;-f_AesmaCSHyw@agQABccbwV>Ty5YmKym~H%%xU&K6wfs=uEO?P1vT0V^H|yZuwU*43H9bO+fF#A!zt3+n?#M5JZ&{BH?8u+2JQL8;|*ZYtQ;LkWuB%j<#tOW(6FB17x}^f1xr8VM1l45jTXe(vA4iNCRFC4u=3@_%9U2?~I9ZGZ=BkO~mnR65XyQ$T~7TJbmHM{Fk^Ox5i55BTy8G9#XJh!+qZM3+~6-R@oxv9rvJ8_zRK!iiHPG+qu?$EJ_cu_abc`8u}_4uD9mONw=MTyr`&uqDJgE+`7iYEbvM4ACemYhQan3br4yW@j{9Eu%t~1$X4Y<MEmB$U0VW9FiLwl_AeoTlRxu@-uG7X+&i*r=_*jErkuIc_JSvpHmM*O_u$r?Kgf7w>uS8mk9li5K>#*6-#M$OqvUaJ#rZP7D&?Bq`aba6kM*|E?(`4Ky_3lO`JutJ%hbZAs;?jdVW--b>~0|^rV$LjIgIY?RH|<k&axx<#xcO)M?ALXTvs@^IcVDoF{hl6&mvO&#@Fm|0-B|;9zGChh}!@Jxaocd0U!VX#toCpj~dVu__0L*uf=S*M&KA&UOz-laq$}4|A+Bz64{$8xFxsjpsxS`Pywm}%K_j4-2om|><E0DCMyw2F(Em5BJ&)&O@~ERCM#9yS}IZZ&WSTSa{5k7J#1!AZ*Gat!#B+-yvqVR%J2G2dEH9kAa4{0Z^FTpeTi-16~(3`iLHpf&(9PNoZ`SI9Jr@0*LfB12xlJkjvi*-hn~sqQ__f3-bo@r<%Pkx02P&7y}Z)zPm^2htc35=PIbv2wqNA}ae0U<nkzLExglldkVf-&%|=seS{;_<=(H?uy!LU;8ZElU{Ag6DekpYfYfI8G<Kl*QB)WW&GCPE8KGZjm#Uxc&3RxA_d3>jR3RCLW)-2yE<f(ltS$nBF=L18oP}gc7QY%>sDSq!M32me)m6U=T7Z<Pna%p&#dYi(10?N=z(@8SYi66;Y|7>EID8q!UPkrUZa$!G$sHObMr?A_G1!{ki_a~lc14>GKV|?>%^|0d^q5$-rt|TeCiVU02<~tR%v9nt0TK~&%AMU27g#9nI!SH>5S|Os`{g<Lol;x^6)P_m&OX>C64b*{NTJqYL&8DYm`za-(%x8T{<y*9Z3fZ*MhO<^Wv8-~UR8}nQtZ;hCZKdwKU#VFob}6V|K9w0oX*8W*qi0cJcGMT90l$eB7`CZ!$R3S5XuwU=xW~$y$3cskN{O~vvg3&432h0>m*oG>yI(s^U(|X|OwBv(?WlRY3ZG?J*cqI9giB-H>Ss6(n(+@)Mf81Hh8_#TKrEUN@kID#sA1lNTIOM16*mith+fi&e2K5)7IEpP(7QfOt{MIrPBU=UJbv2OqU<UcXz#y5!(>g%kRB_)DH}yFk=r78S1J_`=6PHq(oviciQc4<j_8Rt2iF|j<B*|E!zfU|;1HYUd9x}Ls&iHO-W{)=56R{6<fxi3SNJydraZoek?vSQovC(e#rJvju@d5wOa9cH#R)IlvS+iI9LYd9bW>?DE*Fo-)1E0oP;QNji;ppiSwadk=22z&ja}K5Wp0CcM;C<QnmzLL$N|}6^YKc)DwLdLS!63aE9^Doz81q=Ur%4-UByb%n-*aZyZ^8V#^zkO8Qptw=B+Y|M98s$%XktJutP$kV{?%bO+<;Owqi+NN^Z?vUnXWvPa2&wKmeH+i7o|qQqDSyNFF(RI&lnomOY6++_qVwTQ-ZvS+DBKtLRlntX_A61{qSY8hp6;I)WXrqXMzTDUhY=CO`tmn`Q^a15$`u#JGhUiS<T7L7}{!h~7l*bUOWV3{Op&F@?AVES;Q2cvJU}@1A6=2s~|Xk8nnCA%ZX+bqZj3aQOqmLuZ)2bZaqdFOq0aqfq*{47zl13sQm!Ab>!+7SB38mHO{v8^N};er%1umD&s8315uFNR$C={VVO*EHMm7XLYqC$CXNq3JS4((bH=Gk{HZ+=?t@BK8IS0X@hO5E>sFnZK+A3e&PQcC^gOL@tDG&eS4ay#lK)3u0%2TV+LxPs!Md%hdQy_`godintd-tF-#BBq#Ft<90$jP!#hX~5l6K#*|ZbQV8dI8TP4Zugr%RZzvQ<zJh;SQyHQmNS@OCX14&HAxB;?)ae&ikLA7APwn6HKLpszI$|j~On8TWKUgE%A>aV0H{s@WL%o8e4VqYtP4!xdKgv25pJNAs272ipUxpLFPvuRP$z^wBh*DJB4G-uWtP$6eBCzHt?x6#QP8_0EQI$&E=MEKUHz#u@#5Vt+#KKGqiY!&^n6}slhhXI6lX5bK>H=xH}VYvX616~&WWie;3VK>~YmNV@eEMpv4Cx5O@LzT<>a0`bfZ7CoR?|A2oX|B%(;*bfHWR7o8Ci=p$kG!x7%;Q0V1cM6sW3hC<Mm^qLwe5p5+lFaq8n(%BEh7*GDi5?}xp)MBp$b`WOwEtcn<^!l*d3E$*VwjW)E|HO`9oTe>#i3J{JAf5?!k3k9Yt9JNhr>Va}&BrHF}CXlOcBtw`kw!aL|U6(W1)Ys_21#vJ~ZMdJ3VZ#?IkwaX$c;C|V3ag^QD~zOGMO&sNoe@<%3-lfCjlRt?^F1Gz5up&l^c=q#^_=9p@97X$*igvDVPmfgbWj3PoICNa#Cn8cD1^v0-voJOtySzINBIX@A!<ir;Qo|8WlIxUC$0}M^4B}lkKodCyUnkJQ=*m9B+U09WSzj7PLs;VIn2R4q)I{AP!u!`zhr<q_eV;T+$3JS&LOd*;8p=DTvNy$H|$<Vo5gW=euD=_<*e2_gX7=~fk#{lT+%y8na9Ix1s<zC`Cg59wqxuc;Kjm1;^$q}NgnIs5c5J8DRz=H<}6FdR~wMmhNyzRI3Zt4DayWX_xJ!@BRb~oD|je?>`-4^@B6vJ(O3NM%2sqanFZnuZy^(p$bT6}Se>Gm`ba)*V71q`BVXuQaaNcCQvF=gPGN|^9Y>gdZmWz{*?v2-}+?o`3{!a4UKfq&NOmdZ?7h<I@Dr<r1bv_v_QK=vKY8Kb9-1f!?)W&|%Z@Z}We4Vwd~WEi?F5&%UI0K-547#xuY<neGc7z?5#PE|hyf=E(|P(_HrQY<J0V-yT=l!3@FQUC@B1S3EI02R1N;Uf@Aa)9D?&H_YinV7Or0cdxYMI38F{Nv5o?JT;fK+}6Hj4L`BP9o%USIQ(H@DYFQ^qb%L4Gt&5s!q$KznINO4~)3VEPwU0-LZ`l+AHYHF4^a7KXHDn0}Ng7VQ+`f<gV&Rn`|d@1&3$G2`9uZ8&GlFfXk=)w#^Hvi5~utRoJsE5AAe|;Z!Y~788Ib8O0?;b`FgyfIiVSi`cC%Xl31!U>X|<<{+`v`-dlz8`61rQXf8nkGd6jay}3Zngiuc6i3azAxwNwOk=HymxwaJG)&*)tB%?2{V`%xx-zqgo>OQs97DH>2&db<*)+p1%79)>KcTD-1FBJSCui(+pu<~^D)Gkj!9wAzg+lq@Oz&_aRF-qoaSbTi_KBBtX(hgA1&B2pCLw!%tT$vz-9c${2rrdx=DL=^c5R&QcfvVMB(KdWt0*x^`?SLi1SJ}S6$*W%9w8Q&#4!Q>+58mw#KNR>Qh;orSQY5}1dg<~P|-lKCAxhC`d;oQq$rJ$wBIYW3Md~~px`xierJ(0AN0eD`+=fTyieZLC-c63v)$hs&ZELZr8<p(WCY*c-bW<;0^6`9maOX`6$gc|xgaK3P4=y&K7mln0GPuGeuf62i7JZK66hwP@KS^1q9(-0gw=Ix!dU_eZ_)`2QJ6xIuTCcd2Qh;Puhdr7nQ~!7=HAkt+Y9(BUT1?o89cyJa}-<ISidi%Tm^YuNLVW`L7%|xx)saZ02|`ob_QK={)u2#Xt)iI%0p_72KVVW#GeqlR*k}tnLy87x6J*(^0AyKfF9(FmIVj+u9=wfQ4KrXaImE}d2w;$1jY{ew_C})86T@zDzD}UxL(X3bvERs<d`L?N6}MkEMk9M>32{`o<Yp{-GCG66NBDRA;>)qWgZR%@qZH3pl*YL^8D72R{Dbuk|0e9c3+pscj72$;a*aZ*KR^StYwJZ3EE7VoCaTK`6^Gcd`c69SwWdYQ?ehBu9puu+;O@azKuDouT13nr_NtS1gM+A*F?v^iK0#uzU39f9&b^uT{>PCSj|JF76sr#eQPjzd!i3Fh=AGq&gGs+*RXwAu3}Pr2g(Vl2kz>d5?sNK;04Vp4(4%c8nm~W8ebmrJyOnrOi<xk7Ee0TWR&Jp7I(Tm7`bC0^5XY>$oY&M?`WP&R6g7^DP$aJIeQ=eBh2s82)7Kxcaq(1`T_j_1)aaEgS-wuh6x5Qu~Aqk#jXPP0n(*Ybw4s1C#P+T;i|XBbKV!r5~w&K)(&+`2r9+QmLh9s6N^Udvt<2WDk>7!-bo$Q@aZT=^hoY^7WwaHk<gByetoF-kM)<aJh!Nz#~|xfxTB%A!f97M8GHRLEB#C@BJ640gfkv~0&~19WNU%{AsuY6?p|F74qS2W)aZZnF}kpaw>{Z>Hjhw*=EcGzOyqI;E`g|GR{$+HvhZLThF4hd@PlwQIf?5EM0yYxKJfN_vu)E9Yj%our4N_sA3Ay76nx(<DwB}1z*AB3MV1f>YJwE;4kr=m(U#<#)VarP?v%HdEFAP|i<yveG3Ny%gAZ2ZIujZJCl!c!p&gmo{@TA2bx$jnbd3zCixq)<I<%d3ht?Ca@CTbLi)Rkbw<f`lijbxip3WauPm|0)V$KolAtR{3q3o3IxCjrY{{pve3-BxAN8SW2KmQ#A-|tZQ`QuCGRUp-0qn2K1N6Nm3h6mr!jH{3Ut11MBoBPgrwu;4>w7fqc&&jo=3eh$=x@8=0yKJ@g@!8D=YNT7b-7cZOcngHO{pM08k`3@h|1u2T4N8KYKy<<^58p~~R$m8N#=5>(n(&qBwHM1JfFuSc=Tw+ekRqN#np`-gwhz~H()}oRAF@nVpJYH?N4<3kqiBcA!GBiD13s~2F?l;PJy!NPFsa%(lorh?8VLbvRh;$lc66YsWQGb?Q)$SGu$C}h2V?!27c;aEIikw3&MgMxnA}{xI`r&Je*G(#q<_MJi=Aow`BGCv<O&yVjl?BBkqR8i=%qkKRVs-Hy*Ko@Yh<?<OmH_JoF1cx&Yjre1#Tuv*2E}Xno2BCqq1?AQ&e?aBC-AZ!>JNlP~yT7BdWRxL?KH}FigZ2?2iQN;9D#(){c)w6?}TO1pGbYwx9!3f7!Ef&@|Z4a&rV*nVi~yNuDK#OfsabfD$m)Zma6DhVPpAyl|&lTj3#nzP8AF1?T>Ig?E5UqP4Y97T5@tYW47}5dMGSisiye&=nE)lOV9fo@96%C^UW8WwK~xuY>HlYPd0hc&&a|S*MtF84+37UF6x>c2IHXpN~}KVz<32+Zxl5duP?NG<16a4e24Lf~N2aI^jU2AzjEx(dLt84lvTGtCnWyQbs)S!Odw8g}e#pasN4hoRN=4FIvN71gKelNZkoPkh%ZAQr%SFbx_9*Dmpcq{(L`=XmO2j%gfxHkB3H*;c^0lOv|*+=_RlAcby%3peWy@MY})d0(%)w;z6MmC#ND5`!E>0SE<(aQ0Qc;LvtfFj&@y>l5bj{-6jwEEl&8hdXaXiO=pCCkzcU)hWGb3Dp_2*hfoX`h$M4n)B1|5hMbDu8}7MsKsa?vl-U*uY#0=Z13`$FCO^)ogB>aO@>fl=TeZAPV?y=q#(rp|dt+L?S||HOQlyB5sLKlZp`fsSlnB7DvD^NIK4RZvkzaNcEaiao6UTt63iV_LLBpC5paQv()8I65;of0(Qw>gK?0dAfWZ8VLhpcD;j>beIl3Er*(XsxQj69b{URnu4tpKO{tq$tph{Jk#BxpPJPLgV<{4I+Bv2`<Y#~jm7?pWK;iE>7YRnCsO=8eF@-NP$6bwU+2;7j)v;l?7iD=ns1>~ecq&@ahG%}RbUPZ}Y89TlLYQGbD&E++@cv+bgF&0AUBx5qd3XX%7MJBA5xMZA5A3<ChXpZ`XRJcNzH=DZAn7)jPEU1Wz3=IIydKpI&XLM*NIe8@YXLD2jBX(Pudi`}+^`TipijRkvAzxHzZ#{k=lsh7XtcKU)`YY1AjflXnyQH5L_uPgujbryv~r_q-1Y3&dfyFzH8s8fH3NA-46rw>s8g7ivI#T`{E)i)gO0GI}bS6+yrr$s?pK;vbXC|5eidW-&S>_GG=$d>a`hi(8PlB<5jLJZ+19b|&ro@$p)14qAbEYRw@fz~B;qXN7Qlp9@8Z9`f-!?&|@t8H7aJl-WwKn4AV@=9Wdz|5cB^c+HQH#B)7Nvw0$jV5%#8dBja&qCq^XkJ3Z`PGuub$~8w0=Wa7A%w$jAkdD<<Lnr@dUL<1f!JgZ+z^|-t<dx~38Unn7}`}A&A~k9Y!hgV6&kUE-#YIh5kJs=pF}!V2ow?aJXwpcyW(HL9y_w@R_apl3#qDBs#L0tV^<D=L29}Z8j#YO=ok-NQ4hawImQ#g#jE-1c;scy@A{1DI3j>}?3anz*LSzQ)OU*<u)YYqlVHm@TM$p^IzTIO>PkuPe~AHZSvEreq4!$my%(dc>jt#33-FTCFKYapT7tsMV4rB8*Pn7Tw^}+;)$mj-V@Ja|V<;poD{=2D!?GOacd~jj4yL3?8Ja{GQahM^OD}*#(WuDUPi~-=?_;bl+PM%8z)<eO<#&08v#=}DMyk+OFWb;y6)C^L{AVB#337E^X;+zlV7Cm@*siNrz>BM~KhW-B-B*YQX3%m0r2`I_+YJd`-2rDnt8Y&o3&xMRLxoQ@PC{4VCh!P&fIJk+%Pw(){3T~&OL?Ud<rzj$KAF_Me^;NSLWxU&ZY8Dv_)Z&(s-VIr6m{bE`hWD)xO(Pyx^fT>DI_cb<~LKN7nRLJkF5@;viHMbd&wzFE!VXmEek!LUNMu*J$U`0LRt<<do0mgj#f7Z0D^YEGMr!eSRH;<XuXbFsr3bId3&XxF}9G}w|JgbF88a}h)}C~SQYm)gwx_{m@gPXq3}>twJ**&c_3W1S9WPKslClX9h&kAJ^oQiB{00ZpuLfp-`yJ`tAq>rT)!=<kz}x1dK57tKy&f5W$GpKmqM;qmgcea7*?60+hE822(|dQD?`1SOaiJ|H23j$ggwo};Bg-2Ilp11kiEit&hc;Ac0RStlkD`{uvyoS*su2pXbe;+8&C$7GBRoGOTgZs$Oz5D_H*kqdXfB)AxR1&=7IxD-O!d}F6ebKpww5Y-1LcwF9`w8-jQAQvw?P)eCn{Q?VAkjOS9V~d6dUDa44gx>Eik=I?D-+H624mt^SVy>n(h~bx>GQ2P90x@&Lm4Y4&5f%ZWQUz{Grj571z;1P$9awfW0uP1=uz2K`8^hBE|5`5~s+c~i-uQJrQ9oaxcz&ES^D+Q1eX!Oos_G}p8fj4nraRbCf?&1<{Xg>wvrBW#0AYqV=B95`{}I~WJzK%-JJCG<K|!Yc!)bx`pQ`-2ktk2P)cr71bAZDA7_Hy?)Xn>TQAb}}DEHoY%0Z>-U=bx98QHF`7aNYIdOSaYzFN{5-}AtZ~rNee+9$=?z(KSkTq40-=6FJZC}C6I%&M%V;8;;7^GY<(w{={>{l(<tZ<X6CiF2Nx|ERPaniD}iOWZH8Ao_tZ-_J&}FF9NECc%HC^u!CppICFRcuxf?{hBZ2NB;35sX84N%LCP8%eZj5a}TApw%-g{}uW*p7D8I5OhEgTXxuC{VG#@iF1GhD{a6E}p#i}pR_;Xr-=8?Eo6Z^-e|w`NnSMv+qar~fos9VE@CZWpcH<sIT26jlMN5K=%{=FPm94-8~zvsk!b!l;<lA_(t#Y;DhKS!E3&;HGs*)w&fl3pLqHg`W=UF<CQ#Lqe%24zqM4RUbrtAQk!TB4PtlO{v47#k!GJNVneY*s`(e0}5<biz)}o044zS#yw3?P4Eb#A{=B|GEUX|ZC)MS%kwCZ$R`(#lF&?PfeecIsxtcgg6qD9<fUfZ4b>rt<Q^*j<dWB2ghVIOXL&A=+zkmEt{co{54tA!0V(rPWp;)ZaGl+Lu%6sN%g7KB=!Byci-elE5(214qU7>rl^n`BuecFfOHNoCVk^x;xPwzE1L$P+LUBK}b$;%Xhzhx-W|8r?syu&>?AI^m$&M$_@xLMjN52~$95y%<hL4HUCCvdyLC#ZHz||eJb<uS~6l%CN>v1ZKP~#lATWCG>+-EF#n00$&8pm{%#(WJlQ|esLM;rv+U!2JF>tWcsprt`z-D)JT<xKPe_`8?$B?Kq0D`7y?kt%6x9yUZXxyFI3PN04$I-%xmjD}b}c*UI9mPaktwRE=mej0Fy^)@~PtdU1yB!V>T@ZNyl&?RWc1WAZ_Zvag>i4|Tq?s8di!9^kUGoF6dVInpD%{bMRwF7s=-r#xDdt-bR$(c7nB=C>056Yf)at16$A;zrzR<-gd=I@rPx*T>rXxBc?p_o<-8qpm2WZTRRY&+Xve;i)ex}ktw+`zvA-)fBlchibAl23HK)$C}q7nZ1R&3?&Q&rJGSQe#ok;kNcVn;?P7{75RgycN2P6;M|z42^$<W<3UEBzuE9io?D+WRkVbn8Ai;0z+XmB@(x5<9rP`VoH#;Vy<O#tPKLctn(98xJfG}wv>CJJehiaj}XlHVN2py;av(N3H=S|pAPB~zc@4?@Q#SUnH!jwoTU4p+FI%2!FU*=uD>$#hGcY_$mnCGEzu%hxL*IxXKrEv$AAPxKn-KqQ&3mOo#YyjAuz<`?rwk57I;k`(KS5Zt^6h<Ua>J#&Cw5NpnsI6IfmoD;Z3CZLuLhNRx=P!;K#CUc^TIF(lU~oD6+M3vFdUtcah*)O|~+%JWoutgtebKxvO*yu{$UIlI1Y{B6YU!NTV)0Ho<egQ|g;W*<HgvG{`0e$_jxkTfH&~ucvPRP!eQkS1!ZgRr7I_Xr<Jtqj_aGE?Y6O*cNOl3PgCG-6#-G2SCK75oJo({ndb^Y%7iM`G(se`y~%p{a@+7+I3@nQ%>cnbc&H=QF~@SjRRHv`86dO@Tp2|5>=Ilpj@tF5N4L0pSw~Y9cxV<BK^T$r($?<M7E_>F;a_Cw-x9|4stVmat0J1wE=A*mlO)+r6IH<`Hvhw2MKBh&)suOuwNw!p>6wy<o=fPLClIVay54VYw=d;?ZYn!Bk13pnRtMgORQhVR0rMr2@UJIhNfmFDV3dgky1z~LcQ)TY>AaYnwCko{tCJ7PKe935&{o*F!lg=MS}rnVV|8Q)Ca@tfHHWVb~^keD~&#e00sl_00(Lji(LnhP_sFp-U+AE-iN)kMo2J$%*nZekuyCEySWB?p~iX43T4~?MMA0&@DL2pD3d^h5L5;w3%{{dIjP7C0e(tXj-{NtC8W$(#<rn6jz*Qm*Et(CWbN@Y;1B?02bfh1FTTZ(iISwSEe%g2Hsmmvq$X&Xxgk{jcI;C$!fmQpS|oHly2M6?*<jg0V#^9Cd!LGvgg1;lMU40FMVOZO{P>E|+EvtP^}`zz3XMqm(ih{&X%${%b*97F8ykeA21`sqi|eC&H1RQ)k7j51i#5kuySW{i@J%F~5zaE75!2wAyS{kHLmmz2%J-WFPF4oYM=^5AKNlepK^GV0^{~55{)OO1kMq4730OemJcuy*rEBT4ORW$^2{!&tCqNv%G=-GzUK5dfeQlFN+4lw4g2h2<B&g#`{j)(3V5Ju!h+2Z6@mdnJ!fX0E7_~-5i{XKuAQl1*=3G4tb2qJXHIfX3=O9`5D{-9%CRJ~(c%Gk+sP-Mw4pVLgEEGxVKw(^gynD%;#T_7*^Fguj?)vj5R9`bj&_heb*d-<mv)A=<P4d|c!&e?b=LUxoF$9bHO8t3QuRpO&#*&AGu2Nd%3fbyUsR)<f!u6_w&?Af?U}Nm!zBvh10?oW&+=2=W9w|b!;<V9<o~q1%rSU6z!^!}Hq)LS6?bRxB&Ez!^E5`j~4)QjiN~IH9p(k{nBK3M-<b>k6JLY8%Vj#l&0uo(X!z!(do_ihHYB*qg4vXuZi{1FBRt9hP8yer=fIS-HxakeMYuX#^H)7~pMpsIR*wG8peWzUR8ruGRQ2W_^kx`Y^R(C1RH$54&`FD8V<w4nyQ2VCrVN#B78Jlc{*DyG&n({9?oa1dgfEE&ng_c7452rfdpuqyBkRrxMYvrX7xsq>U5u)5yd!?7dmC#I6kdS$CMS=za5CSos%UMG7qM62Y<>*hWUcjq>Dg$T|P&Odhw&)OI_K!~tohju^E>7ImxG5<^8d|uxYbq|aPw2&I2qa2|VJFNEBF!KYEXzgdpnDGg!2x*wf@}c-2R{Ft2onk~XzUQjw^c|q!FUjJg0!JdMotprE4$8yi-vxJM&TxKqD1t`_d>o<G}LE7QW&oS?<^EO`tVT*PmDcMo@SO|1(<4s$XwOsyyK1H$(2pDV=wN5S?QlKIx?gWSysX*BS$pVv34=HTlfJCyz){jDNNKf+VjUwrYt9JuH&f{kz1)OxSEHh8~`AZHkZ;<Jr-Vg33Az{C27!b+3ePuTRpY31qg;T-IiieG-ae4{d1ii3F&Wu6zT-W6s1$K8J}GS=47vla;Pe;!4IW<3qRSH=qeq5azOEj+u=5SoVs301!`{K7vg)SdU<$uG=otSdgz=m9y10HKo%<h*?rz~+0boCREh$Le}+QZ-e+~*<xu!vfJ91$^2`j6Dt@L@nJ6ce74TQG+Xrw>_vvbg+_<QLu`q=)3$Awz<U00WAH$gI<N_HT6GR8I$=2Y(aX~7uFZJ+mOogWwPL?T*7yllj4(6Rvda`sjJf&l<d79EZ;%yZo@$fRJ^%nqRdRc^pq?l#LbW~CL8H|$4u!bm<j_qilsqiCBBIEr><&nlr_JEMaLwlJWH<R>ifpSbAHpnA70iJNKgLjTc^n-L=wtz(o{gi-RAoNpDSe+jVrK2WZMCEIy%-dyCT<3g%7p@a{A$8pdf|-tCm;sm3>0m#tBFA#nU3@wfip?t}nOLz&E;2Z!{FvCVauJ2nP$9~PkiRkHerA2nIgf(?Ic8iBL3C8lO=%BC$|A@ime1CG_eU|01-oPK+s(_MyRDA_ef5`X?Md6{8VwiV_OW4syJeFfVY>NtD~?(wKk7ER>R|PnE|{wzF-3BeO|P;GF7vQ{W16_VAJuF541fh{Zt-L|v<tBqW>x@Y48xL1n2smhEtZ(cF>b`QPkQV@_Q~}!<42Q$?I77EI1ceb_}4tD7<LU7W|IaPa;u$oR^?}GXf&UG8r4}_3VbrP1ht4A)mBwl@_*Ac%Jo)!zE8T3#QDBY+~n*v(|@*+!Y4mI__JX&F%k{msbj&?>~(|+`v>NwtOdFN7;hRlOP2`lb#x%3!3?m0ec4uNT$;eIOqHfSjkloj@|72g>WUNdS-5M<!f=x_e+Ac`Tp7E5)^(-;pi3Xcs9?_^v&o8m**2|Q8N_rw06p*LxbvNJC#u2OelA_5LqYqx?7{?eys&j-fIT6S{DaALe+3fxU|24{YrQKU0cppU2)-1im@0kDnb5B$kHa{@76wmev7A94yTd*y&z(Da{lQvTZ)rHQ9KjxQudA@j!B}poHP&*-3kw+!M)tLt#^@Tx2N>o>Q$*Md8~&#p=pdJ?f_~48b}Hov$XQSzGs3`r80F!PLW$Y(o_x08k}Scb-ksn+`oej-n4*ksk!f=!kUyevuQaclNy9za6fd$NB-?&o#IhlQp^QFCiVZ1Hu_0$+r;5fQ#2|)jh{B{?2sLDbzIOzMfH&rA2w`qUv`~WA=-BWpv7e&lt63gZsS6{t4N@42?*KfI`X*=Uu$>PzDWo8`{toNzjo$ggdftAK`I~cEq}K*=tThbQ9~ydrzh^fuS-o%?R7y;t1Ci0)IQY2|S>;p7L@$wU@B_e%<nTlQiBC<ZCIL1>)Wd0_;K5FLq7Ijew57|+5OM2d)BN8eK@3RiQ9yspeE2SA9!J_j)dIk=0+i_R#J|jn$mDn<^>{YMcy`~P^X3qcqC${4n=tTaBJLowkv$^h)kQ#xvE8vuib)furbb>N7YOE5SVuGs06S3PE#c3U2muZD`Dui|o}V@z_2uo)-u-DA2%Dl+j;G=KQjy@ym)Y%UAYl+US&`(FvXt<_?zS^6ul5yJ;*{i|JY}6ZZ!>(1W3mP4t`ffu{7}vw3Y{nzKnKFkk21iMkkgyHK85O-MPJ=;RuYLkOwjl<HjQyu<2Pz`Xs{Jka0BlaIH4N$SKVO^BD7r=&XB>8>LN(@wnh>71`MzBB{B<n!?TTo<M1DDq0}c_3f$RGp;RZit%3YT{894QmET!U^<^lFWJ|hIb`<WIxw;<|sd%FgjtVM+XZOYBp+;qpX5@VcJA~jX#L+jQeuOHd$<KoC&=`q<oc?aSfXGg>7!<Q$%9&3+izFg@@;NiR6%(GhG&mh}m^q%8>^4=?CR8emrj}%&Um9SPdq8j4hF3|rzPEZP>KyTesHUm~7|JM9K(2Z?@4;mPUEE|eUfkzAqAo?pPzX2YdJe_7+sczhm{P}nlZIw252xJG<+ag7<EHi$Ei_AZX;;mY%_Idk|EMr$2ScQ#DlZ45%pk(qusVJo`G4S6JyJEF7-Kd`MwO(G!)^9Gz)m!M&wzB<lhS}jUXKo>x)B+oQKnOto2|bFT=v9g1U}6cp#8lQ(3Vo@na>y{rUxdEZ+~?zCoKK{9NZ8;lvfN-r6XWw8;&x}wNd>mS3-AyFjR6exEZ~jy(xyc7sT%Wcwr^U#II}54Gs#&_7N6N^m#JBYVa{wo%fLRF*%^h-kdYb<7_!91g?igc!Y6KF70>Xi!YcBp&UZc2hll^fLbD1lO_@;)g?D9N`UE>8pmvKOUn(zhEoC9jM(U{KQWb4Yi^n5U~7TP$sZJQ(O1Y<_>3hxS!`ex5r!cCQHO&cq%%4h<vFmIdQ{StD`wH@^+R_+?+f~7+&jRwe_5oXEIp<@#nOOYWy|U=f)oVOwg2b3h!WR_JyN(gqfPV6Zd=@JlzzQ#fXhsLL4Om(mj#Lz#ZFe#D0J6fd-?1n;T=UU+#h?yYhk(%-CjX(?&5xOC;HiAl%hwz&_eia67h6#o6d!T7g;PD!8gAC7ix8)o_Kjib_UR96Rbb87yPj-v*z2RNFMNsCpw4BY-LJKf%LpYNSqKF)^$yK`%hhJQ-&_?V+>uQqw0$J0orrb5y$uZGu7e=-TgBx4ePXYj#d~8$u^zpQV+5cH1T>WSKATO|HJ&FWIAW}I?+7G@#DF}gM7|6Z%yLYG%mFiFw6gQ*oU5uM#3RRj|65NqzJ^Pbp(vyAjN03H%N*0GZY-4`L>Ya?qB}%{agq_d&rNyZS=>*o4sNDTloo}^i<+CXX07Bt_|HH6U@p<19Q1fe{;%I<!>2!xQW07>s#h3oQP?lLg{FGPH})J`oxOyh_wm+py1MjD!L^IS|G1*JUP$e2@M4GX2SSvfffXdzCWn1v<#%s7e1w2zJN;6RM(ebB8ddLZ|Z$!>1W8NJRK=RK4m}W%HFm*+eeIduwHYewCfIhpq)B?`a_uw!42Y&1H)jEH00F-Pu%<^b$Shsq1?F)>LMjc{^zJ(TzJCBsFX1-WN4<;3V0$ct3*UsAj1W4Jl@A^10rNCm;B{6>ze?MGXJKfG&$C(mNxSMU~VGTxK2VWLX^%AxI|si0dP%8jcCxEA$G8(yewF>WKoR>#r36yq7o)Z5VJ^wQ>C4eEglyNeH>B)CdBURaG4X9$jseTP2~?$Rzm`Q_56ZT-e?=G&jrC49{GeS5o52!aMu_TFg_de`&(WaH@T+5-`!&bZ&<veu|azhR3I@)zE=+<Rz~Y(jWQ_?i^9$GxuWDyC+)V~#eyiP&`2x-O>H>(MgJ^F4Fu*gqjY5)NHMVA*mTmp=%s#%4CwNaj&p%HmL3DEDGh^6t3rWy`kvk!Zz*Ja9#Lp3SokI*!E<E49zSl3ml=7~3WraYn2G6A%!~8V!2A_hq`Ne+H34u2HUv_@Fi|aiW(k_RA}>4wE0czl)4j2??Q+G(GC3<Gi)rVzv)HjC#xT|+Sdeyz%zi18-{4}^+l?G!9gpM$Z|na+B{ZYtzNF$Ol0rN?dp-07I7JNotpe|F#vW$y+0~vz)oOw*r$&e|tdv}$Fo|=p!eyteSlVd+o*mha$7)U)QaXAcXs4-#NI={~<6c)7GBn=JfeQIAx*7bna2e!Xcq-Nnb1I>N#~C~%w3j4W0_5NUb+BbP_9b_7BxJ=qxYK{s4fZYX^4k3d1!pZ($)|RvYHC3hb^oUb@P8X_RE0rfGLmn-C;%EEuibyA_t2p$4h8_9uI|hHrJ@|sAO1dAjX!jteFLlFSl8GWJCgn?=|jCBTjso~gqOo+>6?vgep7O?c_k=Q?s0vIZOCL`h}Be6e6bXm;JTy7h0nDar43LgtyMC5QKUNTBR&<ued5|TLIPfFEBK1?WgkHY^9VFtFRXkFIzyv7;?)YpE4CYou+*E_Tm%BaE|#x8#=|^4;K@pG<?gv6i3Ku47aSkl)LCa0`Hh&NFsrlo5betXi^iWsZ%*h@<+y1#4}kL|ofy&+f>)3~-&&TuU86T{!8v;!)ajMmHPYh4J8<48f^nG3)8B1jl`mK}C#r@x)dz%ieMCNKj{0)MG?d&ZdAFf73pUz(NcZ1RI(;)FAGm^%{y^~8LVyF0!H%)_ObNn4%fsXIfnImm^6t=>zk)d-i4&;@lHD)n7y}1QQPUhOC)jyJHa0Su#o@5p`ij(iN~?1&n)yTFUr-4p@Ylw9`r(BrI^S2}9hdI(QoC*Nhnpzq_3Co>Jm`oJ#3@PRV@T@=aw|H7aIJ5%Sb~IG@p59JT%9`goW>&qaO0c1s(gJ{rN1$o<Eqk<mCE)}m*7?DM#if)W_i`&^P0EJt3F@a9uxdKZxG<z{Hl^xk$`|qk}WRBs6AMAvW!I$k^Ps4NAIRVVrs!J1Ec_p=qa!;eJMjv!S!n;p>9xwM9VrHeQpBVjS4MeQ=x_i!9jz~RM;7XFAE~tRcf0|#$em|FU1>9BEzgjO;39Y^C$HWFb<TloJ7aR21JTd$k4a$ryATtc80f=;9p^*9?I4#m+7H1i*Ku{QdLZ&&@7S@;x4Tv9JM72h)>}rSK6UYtL(>QJs>+B7~#Y=+mbiWgZ6UV#%d^6yM<#FT8>=c-ruU#>f*Hlu55Is9a`pk9j?5Y%xYg=Gd(!lsnu%ZGJE1O(BhST{iaudFA{5#>z)eR#Nncft8);aV`UTvSAje$CoJEU>!bP*gj-$~%S_OUUIR;Da^>gj`N-k~dPu!hG;YHBtM)?m_wqIfJGME#N6c>$d7<;8nr!}BpA>u_RpMRttX9d^hEQEtsvF@158Vtk1`kt^@00gYfI4o_N%E5yO6s6vu~mcM#D}{;sck<A6Z_d}`2`?z-p8nur-O<k54KRg<H}Jv?W;@SaQp;@X#gSqf!EHPYw0k$=TFqVlaEBQQ`)&6`j{k%y*VJ~0pfuEj^w1Ekl?v`TlOhm7k81J?`tb-A<rNPVp4oP`;izmibMul_w3riC75HyH#AiIWEE6c0ruugGHya5u6eWjg0VA62r<NarSc&J>MuFn73@72JfO&A#Fyp=)u*S#e^A5Wn`28XR>+RYO)RO|9loMO6_7BL;uiSSRSD`ISV2Pv0C|xWni5M@?{Cs<l#miv7X9f^ZqJ$~oDZF1sF`UPR1gt2y!Z?e!5Za(RU++6!pG=;Pw+j5&+HYJhU7wT8m$`*q9Q^9h29p4Mj5P}-9*rx<mf(!0eYvxZhpr`x>!iX%D}~+7h6IweEFv|m^lzsyNfn^l--G&_%k->;@X_^*#CIId0lurw}kV&r$0X`ptTO_uaozSF#_C*&$_5PL5%^l!{P86^rs1|e5_BS>u~(MF@2G+G(%x&5c@|5#2u>0C>5A`T*g&P#%RO(mY51wew3^Pck-%%!4cJWtRW5+8CgE*zj`~QbU|gzs=%h0bgyEdFe=#f@<U~l@br&Qxmeyr8s2y*_i<I=dWR{a0M=mqHp+p|TmepqLqfpd1wfq}3rVYkJ;}9mPv+o@<iwrOeYPc~I&+y6?d|2)L#v%<w)h4qRnF~lA&b}_MP*Z{9Es6RePt9KSD>(;nwPc?bU4UisJ6ro72q}`e|NAP51D~$=XBe#(zV`PvRN}ARY70w&10oa{S*cuPBsN&N4v1T<A#rR?I+M0QaHVI1UUI?HbOMOtzH)G9FZLE&GsISL%pq}ZTRD&=wQh%P*rY^sTbi)ykWn~4i^QK?g8od+RGnE8J9g31wPN^@AW+j5Oi?~BXZnpJaZO1dm3?r;{x2?6wQ$oi>bzI=qM`Dy!m3YMeN%m8RpzyRJp~C3a0>O|D!;Hv%yV8z)>#dmHjIw80lVFW}PoPO>0lvph(!$mm6)W=YNl{!^WKSti2iU_cPDPt@JtofdO9p?&ct)-i=6S|DaP0bQ;uhmmFBSs*tkz;8Cr#oF|i{+ygQ1J4zt?l{xxxk*=M&FobsJapVW??Yx+u6oQkMz{aWvCLd@51Sl5HhjGn?Myr<6z+bJ7=6g#GeDO(2+k+k<VK7#}?P7nZ5yXcufwR%C_a4?WPVQb0!-k!dV{W97j@8OLP&Lu?#dMSk2QyASC*_)x!w8pF-?S8<{!JTUx5))6Gv@czM3F-4&tl%pdChz%J&9A1e8cR#2x~(LCcgQh{lAs3wp@IhCnfW3kau?pr(pTVEn{w#_PXL0()u)lMMVsBw-4RHudM@>tMGlTCy-8mzO{x|rL=LJ;*cqEeD1={jFQhg1)W9cRSzhgL||XXVGvyk*nl+PEs4myfN%9138xA;f<TxOZU!npS;!K@p0P4fCuZib{f%t03i$L;MA~}d;Ln$+;T44`V|w6;?7l{Q1aa(g?XJQx)K<rADk8%IipB4;r@vEm*$_p%#PFnJ8tIW3MjB`u)hc}<7dITh88(o=3|E2t^{^_gZ$ALUN7wz+LfCm&Uc>EFdV%-mSCUYq@EJgSr4sdpu$SLTY9>#A$^5%%){H0((-8;P1+%Pr@~EBFm0UB+P*4EQKWJVhCQ$-9gjoGod5&x9=84-cknrk&s#V%_A5gi|oK5L4oa4kWe&d9FvBy4UvH@CFDtOTJaLn!<%6)zeJbXcJ=Rn&bQyPVKYci?`NZhnt(yR|edhlsRs?N#&@PLaFOfu^gznSqDns<<2lqcJLJH*bXu8cn>8gW`y7<juklnDXW%JM!vilYQ7&zjwyRU00TbmhGbepab-VMP+JZjx6mut#~RMY4sgqBy}_X${g#s&^uo|648;PIPfy2<X>L38TZ#XsmzuH(^a$4dj2L>`BMx+<OR%bHDZv!Hc2;0r{@E^ek$yWKm3Vv4s@|TuyX3p*%(%<Waf2ShFpT0WhD)*yZMNa@0;ysh<<+1ZbqvVN9+_knJ)6&QH#&uRaE;8|e=2lTfM${?U1Kz=JR28gjiULY_!+mW1dW_ZEMgyWqTaJ`rTU!%hY2k&+S;&(jwVT6(@&it`QrOH}rPHDBrO7QYco^G2hfzSb0oWfRsF(B$dSqy?v(<;p+a@5kputZ)vk#f*ne3l|h)d>IUCNS}uVDEK$m22kKF;Sii_ecP=e*y-l*-(_tJ;G7|HauoC%1<k0M!YTK|91e<Jk6phZ;qKU%vb<~BQJBcH^p~#aF!y%m1Bpx{tTKZq!~rWwa<&BnWwKbbgS$W^Xo6DH-wm;?4k3<(HZ}y?c_W1m=LopR*vgRHoJW=#UFgvxN^k+1_-}F(7mf+gT|cI8#j9ig8*kkwxyJ$Ao`D}wdT~F;cLI5or@iDacIx4If$jz&?e{I6G|T>fAq|AiurAY<GkDlmPJaR|<4p8d+USa63J#U=oVD{U#Sa~b11dN<E#(oI)Ru3=kbJ?J_<X+w2aW<E<|I$f$FYp0@I2){^D=y~j6%mx#nHd#hbNj5#V!jd))EFk=krRTJ`w{1AT@qsHXGep`+xX<OHvzIc81C99lrYifzViB6Zn0^%;Wwsld1>gUfX3BhAiI=?8%?7q5W$&osQz|VbX<^D1d=n7aa2g)w9f89gUj!tSL+cQ0y{Z(i!5BlC#Y0<9WY0Q#T89`di7R)TGO(*Uk4q6bqh_Fi;fA5H}IX_yHoCG#rzJjbB8kW9j-V^uQFx0dPmu?6zY>U?VgGKhU~xpv`XYIE}AtXqZ;3GDR+rY(cb=NYbn{KqPqTvnfg-9P>(-zfZAAP$!;?IeDKZD_BGb`V><(q^l!T=>ku{s1S09zJu>98&;|HZ*k)Qtjo^1D38OKf@%wTeR$Y=34_2c*^_|1SwPTM8Y0Pq)YM)Q8{GtQl(=Zw1d{my7YQinUplQWkoJm5@m5$4d>Y8)eo-uMf7k60Gx+b4!)J}T=t#e`Kr4DmQ!2ew#r2qASgj&Nui5)Fd8{QBNF%;yl=Nq&N8?Dvsqg}^N|`4z>?<6N54*y3CR&q${@a?oea1iS)GTy1xEvHjjC@{|1pl_sb$Qu_WPJ0bzIxdl6%u5SBOcN$tQV~BVJZ|UNkLZN<UG(EqO|V!7xBJz)PwbaM_`_S`)q=J?RN%ZBQWC8KF1>1u`t#4s=%AU^taz9x;(bzDg1K1)TJt~>U+q<yn_IvXb~tj=!T61O3k(Z<%lPxAV^X!+pD|dI_r0KARy*PW)*>xYheX%4*064oigh{F*ag0eUZ#XOF0;|m`<T55Qt4PD5}B9Bm{XHL?t_;OM!hkWI_hn#u%J=fsV%dQSC<^bRTUf;G3iEjwgm44<#`C#a^C8S=hn6#wf1LK?C9x)`C;Vqskcf@Cx}DuL%YA2T*O!&f5x+r56-*_7D6iK&4-b<8mXibP*PeY{$2PXnd`>nfg&J+UtulYjVzXd}(n^faWKLg7woT3d8bu(Nu#c+<N<-M9WUspuiZ+7}3`H4-xXH-bL*B<U8V#`k@i}uCp|V>5k8U&q<~}k>0e?@WMeHf-fU;zLg(Ia$P?MqYl&z3fpcFptt8fAw^1g2U`ajY_QR-4UBuJLDLn&V+V0Bite`h92u^4@=-qq2KwhDi{&s|$_Eu8#^j{(7o9~Iq_W<UdiH*9>eg_!>9KyX%6o6(_X7W;e3(!!qhky!b9!ye*lIZd;O7N3?I(;qB_e9xSQfH>!6_+h&7`?-0aAj2hkgw6E};4_pi#8DKLgOl>o6!mjTuTkBmpu;2J*K>7VN_;E{kERu;zcd747iarXG<aw=8%CR`xpqphKwYnKxd9?==9mkfENeW3V*H3>Z~gJV*T`4`Sb3CKaybhKIz=VZcoG1t;`Vw?nf}X}ql_nqkJKVZ@TJ<q>8wPeEs7zvH25Lf>gG<Z=#Hz7T-k7qZcau2W%i#_BVbl#=Ubcmg~%v$pIAAq`&S!S)$rn*u?gm7wruigEx9Td6cV6fdCFKgfhT#1<(LJ_DOpD-%jirMWmF`d}FGex?o5L_L{419XO_eOlrK2tWgH->m+BxJHHb6S+11edBd-^*ZPT>5JN-N9@Ewb(m8mC?7OX$mc1I1=#-d+4U)<Mq31EgY)Uw2F3$7%!wum7~bH2YinKUqJht`Mg(q{o{gsRG&j@6$yne9+!&Dy=>~oC6&jyJ61w4ydz&ZqW*2*cal1lSf{~)&4knB_U%ecmwY)zaE&$)h^3}H5E;S;8;mdUk=~9*mjHCyc+C1LO<)t%PM%Ipbh@)lHXQAH8<W9~qRJD9)!!`0c#=tI>LmKp6jXj^~)wHtYTNCk7y~(B9A|k5_7x=n5$tLB5(<`*ytDNMyu-=whJY=dYhW^N10eLk8un?fkY&FZc+nm4|z0Hdw`-Zn&y`QI=T&&`qt4PFs(55{PH_rKQJeI^6%cv|H-TR?2QXyHZzSOHVsF;8<rD=qL{$q3Ge8%wB+;W&5Qo4I<SgtF^&|>&;V@M0^0`)j`^SPhPt-iP04l-G2CZ`DSg6Zy;E+69yaBW0OI?vJ7OyYvZtt`1uc3|t$Navy%LTkxAEI2EzhC$6QVJHX5TN^&mgouB@K?K}LS$13V^fxBAyf5D9c|zEYzwkBu?LDsR_WR2PpwP?_oQMgs_C|T&4OwqWkI0aK=)xqb*$U%jGq!Es){k$o4bjDV9n9jXIx=ekna&#E-_V1UWLDp@2U-Mhv6$h42O-zpW)e;5pc`FfdJ*+DY9TQ!ocCA5+s3&<!90FrKHLUY`*8i`3)ds_w!&ax(AbTVNl2@<K&fVoop4W|{uYQ92qpi6TO+(bwZR%Dn=sQhA7prX6u5g2KnenKun77b&H?g(po>wgNzTxi-*viQ=Iqtm8EmP^tFC|jIeP+OesxftNgZ92d-|x%Cqo<E3h(Cxx9~Zb+B|2?5^g}0!O5`jRLTG`7Eh30T<m>@x59#A6o4VJnPF@XReT!vrTV5PwO#+p-}fsUerE52;_jch?t%hefD5UeI;Fn?j6pYminoF9M}%PpqhF1q)Si2-u^zTCdf^VlS!*c_S&|qYC6D?>j>$y5+q8`FgFJU-aR`qY)QX!+n5ueY%#H%wGl6uhpko!T29sk;zYe|;9V_3NJfqsqQlG2zUE;K{KE02aEc^~G&Y6;tyxtfC`YkVqG5s~eKr8>kxN(yJR_0EB5#3gR8ARyl00$h;prIvf2qSt2Fi3JPF2fF)8Yvq<1Y9?U&tRC3CyEqe!sYx2WdFGd(UV@nGJYLXTvXvvHRO{IIf7ec-8aQ)^#?02AwLD-Lo)v`{Vz7H7z_KP9b6CXlKdVQ1m~`|JaTUdS&@TZRl<fJ06Ad!$eCM^YG*dh6VCw&Z|hFddgNwG{3AmHkp7YWRtG3ARw|jrCFo*GO%xs)fo%an*kUO!AT*ZN*vF@WFyCtc!mhekggrO?T2-6B=VrE?PM_yZ&_+r`%cm&>ly{djG~21z;jeOcdftuf+w*(JseQDQdF{sU-G&7tlkp>x3Mjmj`(Yq3<9x)Upo26`K;~D+!V@p`m@iQ-Z<(>U!%!`SlW>_E^PK+DAR()p6^&JTU2oIyyUnPUdE4GeVWkTZ8sKzqg|JcH^11XS2aIrx58SwCOZyz4jxa;--%1)dU2{SK8Hh-*xp?SX^vX}oOivWO-?QUu)lxyoB;r@t$Uhk33NveD0LvcOAD4pG!X9;pVFU!k5bFmE-K16{RchD|b;Z{cH`(HY5;w6g4k(sdH$=9tqV}Ye8VS?{hZ>RI3hTsl!CSC3nFL+51h4F__X57odT~b~|5%zp${alKgX^FSFV=uQoR`Ccml60F7p`)GVE6FQN{{>@$KNx!Y{Z0QD)zwa&oJ%lhiMK06m(9=rRXAu7A<)tc2VYkHFgohhsthry-e*PCko7(x~YRx2C*wQej2b0zAKe3!sA@cwxo7SF#I5aUVL!42^FYiBa?{{Lk@Wyzk$pEtXm-7?>@;U1ajYz6E|@QKP0fDrxfW@1`1f!D{FNF)62VgIn;16SStCmZ5-f~a29Vi)LpQ2%p11TjAvWWiuds#;Ri!m;`Mt^p$SH1BKfZKfaMU5)V03-fHS&zEZzSLK)|cyq7DzKnD1JKE6HxUv=0*kNGa1wE0;$Ke6G)<t~YK$u+4<n9TKTzP|9mCUaM+1Ok4b{*<6+@-G5*kv7{a6xU}S!^%1Px+g#Q>1V+fn>pa~M-V|)Y7fT@yD$Q*BW3_6+G?W0klKPVV4?$J8P|eR$j<0r#S5{4%26}fZA$b{4@&3@z28<LwF4uLPa097jo9x@b^~zAxEt5L!L4(1~On3Ua16Qoyb+&lArI2W3a69-fT_hych%mV3!hMgJDDNO3nutH{&AV~gd<E+kDhu`}9ov(jK-O-L&Ue~>4F7O4SZ^zQsc%l88+nxT?n*r{!6h;mYw3bC5M>G@XXAPKkK|d2!y52JmKIZBH~KJ%J5^UjQ52HQ!<pa*e)GG~YIzqVb7qhO*xc0X**nGWxpj+Thbfi>^XR}_icx+b8<7HI>7oXPuLsU3^-!K(l51+woxK*Mi<ZI{QDK0Np!=jTJ0y-w1hJgQ@|c2J!tIqj^kQLCR0zQ`f8*7bfq&iBn|4AJKYUFGtw6wuyb5MCzVdt%!C#P5i8Cc1F|H}x4{mBlx!QS4Vx}j@8LF6Kck8owWjRBS>j}2a;I1U@w%K9NlZcz`iFpQ2)*x8p*kJ_2PK1A$2|VpSduM?Wnx<6!r5L_x&<>{{J64r-!m0xaynTg3Z85_=zo}56CNk}%=Xj_VzomU78z4FfT{~6HCQ;*!CRUD!+sAR7(qPD90RT-WaFC~F$@p<+{(QH1;9-Z{iz_NtURd&nArq=L=p7+Wt6TLhcmO!(v$BVu-CiRHwNN7@F-4G%Giy(G>fD}V90#Ms%Fa_zSA=Q|OQ*?gh^ORLpx(j?##v2ifcaa=`;3Xp<DLD+?1xU^XtsaNpYtZWMjV7$5I5H7^<diTb0k*cSdpoZIb82rupPPkIT-Sya6@M{yM0OQD12ARuX2@(GIh=(&Z|PNa?u7r7}Id&H8jf2v3`s<ko&1vqSJe@3%3Q}ZD;419~IMBGH*=`tDCXeZ;*9<pvxvdc^X3{&KII*Zq~lES|+Ttb8NK3#E)G)h<sIyEUESGVgzW<z`<}HCO{D;6E^d)oZePuKBV;(;|pS@8=9+p*+;oGhR?Z|-+N2YZBB9d*FZ&}45gfHnXxjPK<Al00gPcyI>+k4nb%8dQ>NmrM;1{^Yiz>IljU?0yQl}mZ9&+QfR!(__Tio%2&hWIvy(i<GRukdJmg_SEBPb1?XZdO?(1M+(t#UCDF%W?;=V)g9WAe0g-X#a7aA^B5zqn(I``GiL)7L9PC@yRwdQd<a~#ALZdsS|$ZTkbL=6P2YKTE5g%ZY1SHdZ(*U}6h;UuiMc_60@D%19&fyXV5C)SgRx-UiIbY!!7<Q!%GU8t?dio4y5+nJ?aR|n=9#i8_HXPlq)>Y7CCy5aJjt_s?u(?n{#m$$8r<!k`35=(PAoBIYPWPG50TjuTGq=T;S;B~X&a@AqG0SKF+$TZ7Fu7LCK&z8_=CDtFMi1~xc0r~4q%oNfY5(#kEtZ;uDA@udAL0#*IM1cqfGiI-SAW|U$+$VMgbJ(}604g`tEY3nsB*}lo4kL}vp{xLb&cW}}wL*phX6_p8P`+_O)aZwvNrN1vchvwV<PS`Cg>~(p?E9d^7*HPd?tvXMkAb<&(iS|fVy;~iKTG+ck?f?Nt{@2_+#{q3gnxp~_}bEHU943G1i7Bu+(m_zD+o5AFotsp50%ZvBtuv#_^1^1qa0b4hT6|gl310)%5|y&WUCgGc!tr(O6m$lw}8W<(uOLFlo|Yzuqzm?YmMM}dU~c@F`V(FIB)Q^$SkXLKJ{g8(`puzvrZ=`jzgV+SVHx<XlX*G(>7ecQwxpJ)wWW*G&J5hnr&6X7&D`y;JZ97<2o%sW<hN%49p+4CwsK#=<h%&!xrRltjt)+o9jvQA-2-nB-QvJw)q%1NT6wjEnFS^{s~*R4@tDCH4qAU)Gyor+)vOccw}U-zz*Tp7xcd;xXCuK-5Z&9ZQNf0<WE`j<h9+s;j%C7-Bm}+?gDBv<TKJ`#n<p885%&eNa11k^%|%4;0NDDaDNI|U-<HEqAhVav?B9Iv=~`><O(gAN<Op(1&K-M{&r~N_kM_{c~P4TEtKj%v{t0ET$k}_d!n`S#_D4NUa!?`6L8Bb#Tb$uUz3eRgW2Zybr%x&?Rqiog_Mh{X;21JSuoi497ZYr%(>g49&x`9XX_dY0ROcahy@=o7fmG$L60^*scCI}>-kG503k{du@>pQ!g?jW8t9VyWQ9)h0jLto4El4db*ne%xSk%@w~j&6Y<cXU6*~UgB|~jau~brpT6p?^ar*T1kp(%k5pLcU+}1_wh5@kFDS!+Csh>fQW*pkZ5a^KQQz&L#uQPvw_~Pj@nqw<&mr4)Lm%pG!?zNyWZNz~gQU78%i_uQQ&0>u=k)zbEdAa1mhjA|ODRj_<j0RS(ycnQ+dl?PrUIG5H(iL?#57}5AtixUsuL489x`1G4!#@I(%?o8nKjdb_V4%@8!QbLi>{@nkPfGB$cnw<65p%mSoWB}QZcGid=oibs`m9Pru@-nml{c@BGcLnijIdR{FRbRaBgD;0+eLi#x0*wk*2b#F9-tsT8>+u&k|!~R&vqq0tfy8*^k4!F*BxanGU7VQT$(Cb5{eL4vvhc|%2F3OJ3of6Q?;E&MlTn%3*+$kJSBP@q2Ah&d1_Nn+0~$4O^qv)%{Y^l>PDlg)g1ziKv()TRpHZ*KTSS0rlQ!0V=_gWia2Sd^H_1n0r$LhpD)c?qwV*@#!E5vDYfi&4mJhgmJZ(y!a>Sv=TkpRR$%8_zg_P%k~Xv*u(7)Hjg#2S0M?=i?yzbRtdvM9RkDQK<0Fjgv}^9^=%N;+_XQlFRNJu^hab4)ztT_#rugx&VIXJz(s&WUVv2;y$Sl$Ozu{m03z3ttATQU{eyZ8n9$`*~7&Xy-B0u*rU?}akHJ7Ogj4{s`dx<58`St*Z7CFS=i^~qG-h=j80xS=na)hi$B4PLj0fAs$y0Og6s|q-p=@nwXuD%2*tZ}2lFDGO$kpPyqTql!;8T`Y5mo9ZZ`Y=dYvOGzwO+O7iumjHaL~zqGlS57`Rtx2w)Lzx1+E6$A-&%~!)l=0&fP5hT(UP&`vgrgi{?L+w_IDYG-RldW4XxjYLK(@(@S+_<ADZ;#1?pz9Uu*Q|CQA;Hj?9%yogM>4@1~^WHf-rvYOp4K)=%2$?~^N$vSCuKS~2uqOQ;6WcQfhyGlZY20?+&5(BP*+Nf8a|hoD5@90C?fVrp-W4LH(M`$6!c@L+S}46<G-2<mI@hlAbAN~>jUJ6$siutK4qB_f>VwW3HU|HbBUFkNS5KIA`C0p>#&#j7?+>wtuhug?XsVjD9J<m;CkF^^PBNGE|m8O~PA<d2cvm);q(TBV1$yctfLLNX8PxnK&xPYviS9eWy-f*)r5{{w<VnO?B1ZKQIJ@j4n8g%>FX6X&4*VueDad_YqI(+PKzz_f}<pYPoYxXoe${1e}dZwnRvCze7;1xPY0;`W?x4hWx7A?7|FO+(0k)_Vrt&f|lYA~nK%_Rqv3qNWkQf^tg4BT^}5XP1yFVU!gAfzR-~IW%i-a83@85qhxN2_Iqk8(jTG-T-XEu2_qmI87^%xs_%pHo)ZwE&vyzMtvo)qr=`y>=1>pecQ-rxB=0)*^(M_!J=Nk5PP@z&L1?YeSVttLFhfDVo;})2h$g7=$XgwFJ29coGL-~GJ^BdTc3`2UHYZ=>p|poaVDs|F0mUT+st}hu8%v|h5I?n<m2CL3_0{@&o5v3t96zxEj#Y<*f<k~+U3ohQNCN|KINh-+(7#E%Gr+CBmz$hvWgle$^23*0^lM=B^l0+kPy+UV&tEhMUT<TiAOv5$xqtfs6jHhmEU{iwk|dTzJZ&u2g$!(OGN3KsCFa}J>&VpNTEVm{jQ9=j1-LzJ=;s=hQjdrpW$U~Zs*%X=BwKM+s_0Tb6NyCIQrN_`B)TKZ8cruM&(*Gj#LVV2CqVaE_Tk@flg=&(zB(=g1Aj}D&kyJ$T-5-f-D+7(^Mc92CBq}>seO^CE^vhNwWntm5pzN7e(k_gqscP_IP=Y1D9)e?yT;zV2Oki*V>EjS!^S<Js+ZIzL^*U(Bq;#R-TcM>s#*Q<gtz%lCIdkXDxYsmkgA1S_6s_3Ps)`bsLt$rdd;$f@pGfLy@LMCvN+w<OW2J0L;!AJ`@VZEw`bwDF|M0BJHmcwO&2JFf&{F^t|S=cV98p8_m3RUS}_vP{0FB5Ix(#nlf8Z2A7}Thb5!?oYQ8o!V_`=i$+GVL<Km0@s=GKBiJOjQ|0?Q77749+{dKL7x4ibbb#b%FGOQDpTB1Vo4_Gv)L@ZfR*AQN%eav)DyoXEvu~qAcHnDVR>!=D3inh{2NhwjdSSY%Or^!T`a3mCN0=XQK?xr{gMxAR<3~>U)sTt~+h5K|x7>aGcVKFZC4$K-__G%;kIB}xW9p51687(qbCd0*dli2b4KQdvcqu>hx#F=(&uAMskE%zX5Dp3>{Sk_XiiCECPW}H1d<urN7uJeD3xE!_0q`9cDt6wb_uw6P6Vd~J<2Rf(&+gFzf7aZB6Tjwq@%n(acf0%g(f~w3VZ}WD5gCT02`lCFcmi#_^S@3#bx8;3=Q~u-4Q}6a#i8~iR+K>LPV(kSMEZk%?&;3~ASSD8T-*>SRS8_o0h)JQ7CZ2=r~^>%U7l3NBC~`@Y~StOP-FTy$G^vUK6gMXdS(~S3{JSs=8c7vQYM*FWVZ67QE599**tEhG&ccv0a^i*t_Z=|=)!=%*M1O@Q0sk0#Gzoo&=eg!Rl|h=GIw1Fupn%#6nkCORd*qZlltO^3jm~{AhVpvoz`Hdvx(d9lE{vCG;y<Opr*4;%9(J6kbGGFhQryw%{SUdlxvi3Qz=37G*XLD&Pd<G_qb^$`?+?AC@4Lo9sg0D9ODe1gv{|hcXtUxr3fjDlJAtt$J_q1=X1aJLrGbg^xI!t6!h;$qtm8Z$Mz4#e~$3Q_+<6T5K8E@_LM*SeXNoxqz~VG@jJS6ec6!Vi<D=DFuFtNE+?}~`RH?=P2aybzaNJ<)C{>}eA@G|$7VPiw&ce!zW3rw2;Dy?eQ%ai&i9Rz&iJvPobpYU5dDyxFjF$i*Ytn-PYR!M!}*l{>-UqwI3H8GSI8sB8RZ;lv~>?Y{3IZk(lP5Qt5#I%lmc=lAd?kON(yG6ie#zkbQ0rIo_1(DJRKvM#yMAED~obhm0eE<V5Qf*OIj6pZRA$hWmR33-D**#6aiXASIE_xYOkt;tQwiX%A!tnvy`<i9tkm>B`wLxls3j~?%-7dCezC$u^cdPHN~kHtd@W_XTWV>)v7hCmUAw%P8GvEVnhc_Kqd>50@X?qVIq;JvUoO>2?$bBG#~?(yHr9mhHEIkW(xm8C$8U7kl{Gln2M^WjAXfoZ^LC^mBTurQ>`V}m1Uq6m@L&{kN^ZjDOnlTDC6bjD)7P}%Su2s0f@(LIt(-;b#rQenPVcD-A&cHqEY2Qt~#=*bpTAYMg!h}-B72xX`;*5P>7<RLy!Y|!_+OTYn$Y3M)abZpQD2HXW@_pPdCvoEPT-L%o?Ot2{|*UIMJ4W+^`%@aJvc?FW^GVsPoM)VyHNQUIB)Ojs37bA1`9f3nt!c>)Os6u{M+>3YBGh`MtYC!Aa!62gM?~uIt+CRI{o#JF>1}!AQH+Rg*JuNmXW*l;s?Z5)(CbRVcc(s<rN-INsP<=CG3H_VT!Ije4@d37^1Y){rnT`yMw(CE{T3^l%gQZ){M0HZ)at*rrl3aljbP_TA0+v~umxKUy3HS;Te0rW@-tGR)#wd8_-?`tm-bWuL!PhrApPiyISqTcZy!R|`5n2$g3Z%!e8?mPuoVtIEvGj9brc49InBC_iryJ1-ZTq=ue9(cuUC9Jsc!BFO{@4t|#1^}xi$q*9sCVD<(Jbbs@?<k<J#XJqc$b=TDbgGZx%exuYi-`So<ms&@&*&b)3y|p{!hEQsvCLh#5t=TE}^H?eDDkv0Ovzpy(adT~>+IRfdH<8<6OA>u9moXcxOo?Nw4N{eH&Ec?(3w_zE6{9dCLjl98JJnPD2>E<MN<gQI+LV+I#>G-mi6`tLI(h3=BGDwd39D&0@HIm~J<@X`N8_~l9tB0?_L#%2q^cv+X?FEhBOntDP*En63x)4b`;mII&3-&WGz-%4SrB4C`#?p1@}ZzV3H?2UJtI@;DkvE#zsESCbUI%?Go7+yvy_tm-%QZ)5%NEq$~fiY*_1!d*mS<0?*AS;{%eoZpL)v&sl)F{yWx~iUxfW8l~7XI4kLV&VT_X7`Q@b0OCn3OT1~l<63bedryJ9%RVtBOrn%GzC7_H{S29voy}Ht}TgS(KIvkIxlGVtKFiL5rz*JM71Sajxcv?DgoC6=qo%L1Hh-F3*O4^p0WVFlyEpJO1CX@B{VLq~P^6VX>!+PYP9*q_y-_NJp9=R#>nYFLv=-H`*X*?!1oWwA9UpX*WGb&4j2fI5rA0669!GbIh*#sUMNsPZRliaKnnK~&N0SEv9gFpZn9wZV?#Ia~B6eWqKNIr&qH1^>UeR9t0st>KVZIDNFYZFpzvnN6CS;G)w-cujdL?3f<!)zXZop<%+7t)BP=@r=X-x3MHhfh6!d2LuJczxr1A{E4Un>E#NK9t+G$Pdq0ot@I|(O-60Zb7Z%$iMJlRsIDbXk1q!5q!03$4M1QRm|e#BF@N%8rZvw%C9H}`#V+w9^Z&O@v=)NeHc>(y|?c%PaIZG0o3DNwOLH6AJZlmT8lXndP|1FI~$(!V%9X+MzFI=V`wN~kbJ02fRm(Kh&}1r6}I2PqUymp=*2H@27vONma0F?4BHfKSpXdY{;-Podk3An{@m}P|9PovxDKbt{eR>iPLV|nxaXYy_fmpx2%<->_%7*Eb-e#`_h8oMz%zF-Z4x)c53kSvMX(em(vpQJ9N1^7W<}gTGm!;0D+La1uh?IX5M8s4<q_Wfh@AM*#@Ry1b(E}*8343MHd=MvjP2l=yz&@_kQpP%D3XYMJW!q_qSk8XRjppihxTbeK!p$p9?L)c2pKiSL8PY~Uy5*WsYhaPf%JW(?cFAxcR0hgK&<n=^!;x<uLWWYovl*T0*c4zyl)sVyS8D_{f)x_>f>*u7&U-iXpxYX?-x!<pdGPFAbq_78mg`-%fQ=@2YS*Jh4Ft<c^EKzZ(Ks|u~e@Q7+0-IJ%hNT5#WF-ZBrk^OW!?!%U~U*q>dB&5fM_*H+<p)xc_CCi0W1XMO33r*V2MWJ)gY6$UCegRI^rz4l+u!n)BBTA}LjQ72}^3f567QSp;G{0=k)pgNtvuPoOyLRfbDDpaPoy7XJbwWV?xWKlz`+9C?rr1SjoJ9%mJ$eJ7mOx=}Kj-@#)>(|%q{Vb^c6pKu<&W-jtqv^A%KNNXOZ0E^dfFlC081ctTU?0W^DIs7KNZB1Y)KQy^MS;t4q%Gs3S;YEUxTmxBd_>0vbEj7_xKS4O3QG{m|uQ-`T%hJ1s8q*|~gpDC44WFT+?=T~@baLSOEvNDWdhn%dN<|oUNEa<2xKv9DD#mI#pr9Y9#4T<}S;<%b3~I60=F3o)FheNgoj1YRlB^*=5u4hetMjCSPmik#!%EjEW<vGVd7i4aDyG@%o?5WGeS}~X^PnR~sazF;`kHbw6|8#@1h@yyfukdp+BrY#z*Su2P^wua)asTHik&7g<0oo?8`Y>EP^<MBRLx7!&+-`N`-btBQ`$(^HfOg7nIPvz3hg+l!8rH9jJ*l~Af(<d5d}go4C5H($C<;I{qE<pP`A3M7<VXp2dlQ=T2mWq*@`SJA%%uwC#=!Gf<lO}7<S6Dh_4>dz#1l6{%U)NWU=h;`X5<DNXWW+)miWG!aOk|k%qC+f(lL|$cL)a9td|^`}+C|=?%aik535n2Y`8<W6W?cd{>RJ?p3TqSo#HX46J8ds1q1z;>v2E;(N^)R<?3<OfrNoSN>69b?A)26$%(s-6#}&+ncEb?Vrz}pQT0{Aap4y5?pIfHU`cZxK-KMJ>u7C5Ru%2-|mM#$j6Iie-kWRq&7XBdF@?+A;uIob!>}VzX`39R|O|Fk3e$oWq5QcuU}t@Rrqdc;mG01#;19AOGX#@uKVz-!|Pn;fA8B$$o?e<F$NytNK-Mmw`&Uf?RYC1e&ZX!aZm_GS4+z*Vl4yUSc;JhsZQ^yns&@@d&x&pY@KcePg)c92C2H6LsOk(y8%Z>$l<!E`W!}@pR)rGOYK-hgzT-+xjsEl%_Oc7s@+4CdgV#G>b~eDLB1La#XqIC6?w))6vnKi7K>o5t8|jleq3S^gTFy+tAtlZ{so;OZ7*j?Gt<s_&XW76sdZ3l!sxYrOOD<^TxxqPLaQ<Ny-Wxyu_vzw0Rom98J2tQ^VO%oXdetR#|NP3yNR-H_Rnn`gB?vwidD;<zls@1#YOdXkGMo-(YGW-&EQbXiC$v(nB#T#L<2iPdujIbQDv>;46X_yBub+eQbi6_rwBC4K`<{2^8-wx^xqP|xuPM6B#gK9s8+b0ywVr581oW^zpCB>BslzG1p8T@gU+Ptuph}|3`Y{0io6US3Dn&BJR-eP-1_Ce)vvwvv+)$7n@w(zj;?OKhdo7W3JyWQl4i-r_aG_2YqTv8A*nsunP9HNEOafdxNAy?oKO>&2Dp}}=0u5l^XN8ZeRUW5=zCe`xkHtts9Uh3wMQ`VEAOR>OVYdc_tH|$Tw!nalB-nZ(N>Y$SU+vl0XznL#oQ?EDA6J6MCEb=K~K%&Lh=Pw_im_C=2k3R+xb!ZNJwXY*?RLYJ2#zdCMlIgcWNJLefDFcxcfE2Knj_euYI1mG?_mIr{f=t^2)2$WH!c$D~p27N{lrRhvL1?2zoykzLx<Vp=gd4_?}$Z56UDv!wx+C+q-*s1rDI@zti~Q<wM{wSO7Rz{X=$(#L#Rr!X@&Z;K0?nf&?@om%JoAX&q-EbPSmYH1;Km6M=*dhev<>TyVogd&?MfHj5-m-4s9qKzW)*n&A~xL}neDe{5tT{=D#e*k6c}oZllKffAp;yq-!rC2ECm6ynMtjZXt;B|eq{X^y;f&ZnIL=NAAd>TqeKWuvXxlRlldohMRQ{;r-~&kj|$Yko&N`3+OG*bkiP8_aXHAtjD%2&GS${!rUy7`64|N-6uADxNSk21f(HF$_m9>d^F7J{1O&x24$-+{|=vwD?-d16KQ|*tU&ks#9#*%}RpROOFdn@ugm$?6SPh^i9DuybO(kiinNf(6E+?m@jpG8@MQ1xwFtH5WAM6kydCl300_Vp%;+CU}SIIhH^G{(cFX78PGX20{t4idL}GXd8#>GQzP?Ct!RNBDgX2G>KQ#QnS`F+y9kBdkWIF}*%j|3Yj+o4*M^A@PRRi71f9Rz<ANxcw!J59R?Z@m6H@czEoofzCr1Uqi)ejx7<aik`(TRj&pPkkEvI&wjPZXbhTT_m-~vS#fV#S7x~L}o1UBIXE-SeJ#abDEA;1<u;g!ePML5iJS}{XfywNw4{*Wg5_86W3lmRqEj%Ma`Uvo4{ZD|yWo&5`L0Ru|8Wj-z}v<dw_fz|a<ErWN*lx`t(ZSue#R_m_ordv9;sg$h00z{=CAUa?%l!V395%&_obYSFP0@zdms3xd4A^X}Bv9i~oc`_EGWVAxwnhL-Yv(A321~GL@8Uo@ySg>xs+w$e`h^p1r9XJZ~5FJj)F_GsYSpjfQd4M+wE-Q)m&RR-8z5tTNq%UFvGsoIo1GA5QFn=}tuvN7mz?Ott=>Prn6+b3NH5!f}FJt%#iTR_Gt$MX`{gD~>hq&OUwp|!0M%jfJS*w2tf&bKg3Nyr1tXY{p2W}DH)*kun2Tl$W7l@yl`1%3aNaP@^Cl0qDCPCZQBQC2qRrpz{!|YK5@tf?@hi<InFkjhl*z=tVG<oap63>fUcFF%DQDya?`3vH<XtgEy)pXgPg%}JFR1*j0E1TOAfcVHV5}hXW6z!r<p2V!!A82VzB=sFjD};x51W1eEMSFdW*E5qA-9KGJpss<<8J7EU{!t`krP$x9J;+prgnJco6b#T-jvLFjh7F^x8nRQEm{HF_L72SKaiQ{|Fj?ilB30fB#V)y8pcBJS*P|pujWuGpDW&mXeLA_BL2>hf1OKdKyEo<->gYl{-bGpesAzn8^3U4I5(@Pp8U8F>-SL;+IU?2zw@c8nqRvMu+^*O_d4+&l!L&s?T2r2*xKRvJ`r?iDRiK*NDN)LYUwSW6^@)h*%1G=qe&U<H--u5R*%s=0n;D^9RGQcz4aV*@1(%YV3yFuxFwW-sg0$T+<FS(jW&KP7WYcIcO()187sV~hE)S=m1-#DLYbppPqxo43V+;PQ#N5pat!5|yz&;KcTJ)=InDo(uN{+p*k)<@keSPB-8xW7KWM`x8=ZOLa_42UD(*~eUG8Os27LThs<*AwLVnPgNPPjpw5DHYmN>yST4jplJuaW|5+Z>KL&vJg9FxW(u&#J`6!p619tN<b0+{;w_*aOg3<;B}Tq|Ksg-O-%-kp|R!tM4vmwxyF0n^K2pogB=Hz)Zbq(9+JcM9?cJ1dbcE#+a*n(r~tFwQ~pbLizl_Vdeq_Y*BQh(1k;!oFclQeoP+>J%;dYW6_ZIOM6aqOK%vtWkq3azdsT-Sf5hMRd$d~mPkPsb0*>tp=qG=y*;|>A6J5fn4sobkem#?pu!Eu!}?{O%ZqNCASPPeanoF*-)@$=mU5>5jhZx-87aK?C?4Ljl@hyloRa;G!U^ibvZtOk`z3Wpmga8cjnfX-L6a51Kvb+mpAE=qH4axLm2Wp`+|Abom%hc)`yUu7;<(fbLWxQ3PjZnebOfC?G)qU4hM56pLBjqfX<y6s((2Eer!|x^j;Nqn?uNZ~nRKN!Mc!Kjs9|8logw+Y-Z&{GX;_`~A0=kkq(>c?Ajq!7;CddFpd{%ryMKyMmb(wA$-P=*SS|SL6D}g$d<R4}*OD}6cy)5=DxMGE(IMZPl{l4Ixf-%P`u{5g4HsP_Pc0G9OE0sp45vNR9dDY+u^i4M?&#?PY%i8bx)sD!YoeKDNBT0CIYVsb&Z251${Ky!gT%2Ud@5{WG3S@ymi<T+^tF#^6YE2-E+T^L_?kdGBn)o$XkRG<YuNyGSiUa47+2yAFQs88uS;C3G7Qf;QLKxUjB{Q*;mB-P!^qABGP{D*Ay680{Yg9oTV1p7z~uiL03+BdQo+RA=4kQ|zcfUIWrI@!b?4K-kD|QrUm#h*k=2m(DFn0pzD~QR#nV2o;atlvqfz4XQ~rfZg%lU>CcE9%Ec2_z_z|l?H?lfsBE62_WF=@>a1_YcCcLqYJU>PyrrFv5idMDc9bm!iXXJuRtwojTNy^g%Ut$$aB|6mU&2pPkD%){=hvkeU#oY5g$Wxb&1JN_<&<XdGOin{M?k56&cfzidIK@^rVI*yJX*7q}4UT@~pshMX_r&aT)B$>r3px%8t?T}a8sb45?VkAriDgH=LbSo>jAwHrDAuhbPRyS%oZET4ANsSZV`yL6zf075{eXv0J_83c_MVhAdH2vnQ}!2~Br0QvaY=%|>Ty+pP{()I-$ahs*hG$zuOHd-1OA)h5Zte)sGoY+aHFwx1yxz_T+}1*sbw<5MkRe0N4zUu7DDJvDvi$ef@7|yqNnZmqlXO!n+W{`1OxA+3s+MF>Ng&#tg00z@DRV2^1=W=m)br7vu_h+pCSC30(s2dS5aM)B}Td6HMl#X84Vfk4oQ6yTy5`s8=mwt*ADG$i|!?i`dO$7e&+VBi@+zfJYYosOXr#beB#u`Gx%g<5K0R^$;02X`)jZhe4^<zP)kVUKJ|Oj*YQpKo|N85`>?J~=}>@LP~iZqVoDynhEn+b&4k931kruJzMF@dkpTb<1?VD+Dk+A@a$Xs4nuHG&))%H%V`5E)3B}hz8>!cF_0x)uKtl|_ZzIwX$yReTGch-IbQ==CGLvQ{6$VMo4nq6Sg;q86ICL_pf~(&gll%PmlT@Z8HQLAK_dR0Q7?!{J*6#q3Wz}Yj|Eiv>PzFS;TMYGfS{|D6x0ZdS38Zx#b|*Jbvi_!Hj;o{T01z56g-HM8UFKMH`{b(Jw1T|AO-UlDL6b`!*nKcRvxo#IXGh6n{brFNWqj%GY6VRS;Kd+|pB3J`$(5ZL;ez2VG(j#4M#MnXrQ+hh@lW;&O~fEzP|4~|IClep>O>fb`MR{2VF+FRD>UH>2h@~vqWDF{z$5M51zEYS4^2pE)5s?LIDnY_)ZL8>)dlwCo(6NpF4kh?Uk_qT2dvv?8Tif|M&w<adKA&M8yY2`#7r`-6OM{K(3nKM@qhQQbIrvNAF>Wv{MDfmBbi+xIjn7pHSU5N*Z+_h8Mjzbk3!%0?B8(vCNTLWB<W4@z=(<c68_5-w!v8U?%_kY0u5*bO8ZpAd81vNnjTF@Rs(DJHr)RN2SCr@74L6x^ghf)*jIj$s6Y<C0<#4eA<r`ij%HW7lwD9EJ%{s2QZVG%QMDyr@xSwFD5n>1_O-$QpXefjbOyQ~uX;t8ex3JYJ`Cy47!`)wWD<O_JD_%|5crI)en0~j%LM9Ywp<ngcez&n%LP(bPpb&5XQI;>HPfVmFC7byXHCibkrR91Sr8#$9)#}9RVZK7wPC}4K@3kDr_1(&4|p;eWm?!<q8+qsS4ZLJNa0>{iCD7EExxlYxk+?M>$Isv;u4=;yh!le04tlPh;mfo2RY^P`?Q3dpD$Dl)jvwmm?VzZ%0>155^VlXn^yf3?78VbJ7K|jtL(o@%s>NiM<}oO@>#NY|GrD5vz1<UQ+wY;ltuGFYOgao#)QuP^#Q#-RU%ZkX>ec)kiVn1qnR8e3u4`E5)&*62AsqdgU>>CmzZKI+1SAg+}V*ri6``@=y=a`*kN-mwE~NESCa)Y5k+=oRv4dGGBVWvWx^dAXT1`Hd!OsvTPp8-C{C@Al6aXg)Ey#%PwkFeLH2QE(eAKNO)SO=APKQR6B?F3g{%NQX#*4w^?3`QXS1P`bpX2```n}TqAGO4>^5IUGslBYkUNpF?`|<}wRqBQXNTJ=cF-&P>YdMc)sQUH;mXm^Dv>%3&`IA_9iSPZy4%A~OMpB=06a_J{~>h}LOkA~6PJ-(;2KbK*9Z}+#(mWPTR9FrUx-JWl>lffDtDR^$o*#rMnfl^E4)@<59Dv6r076}%P0uc_dgWM3PB!A<;n=lv?~`)<*yr_u+58|V9?sP=he=9ET~b_BUO<)=?NS3;-<l~vVP(ZnJjylwdvp$ND;z5VE~z2l_DMY!X}L-<_eQzGjQD>=6==kj@XpTO&YsI6iX(95EVSUeEO_%G!7Q?BZxR=i-Qqo+?9Vv)nH-%T3g@|C@PXaZ{21l)<+LD$!L~VRxuuix`JEW{rat<rR1a@u`0m%N8>dnqR6W@olcK20W1f{;o#6`)%QQdl~3EAKU^%wRoj=td%PbTg=7Tk<dsA%3sJ^qHGN>EPgF<2eM#v5u4<l<Kn71!jX=ZB91wk>#<+LVXTr_EY)^p#;Qb8)wIaiO8%6AnlLHOh(Ea@t#6$||)M9Gp57r?<CdJCSVNCXjyN{5^DqcN8mVV!yWEi*v_#LA>(%qQ240whOS&e$JVQ;>yLJ;&`E=g<*?{UC!YsJ`KJ0fN=$J(dOJ&nc?Gl1`BUiaXp0V9J7s+$#-5fS7t9F1$e8f&v)2^G|)N*@b+Oj^rUfpQeBj{~k{DOzc)t@iRD#-d3e9x>B6kK*}oj3B{t4O;6>_#}jadq4m3BBD;feF&I9UG{EPgFiZ>h7_7OXd<NgWNYtR`cm=*>#2#E6UO1qQY`exp<cFabm+AB!_!Gu#O(#`f4IyClS!UB(XUei2F7OsLAMT5-TT6Mioqwuns2p~gMNszdN%Q?tWFVy8E(HNe>Gyb7y=&ls$_yUw^9Jl$0_(LLYTJzn3gS!$b4=U58TytOIAf18m3F`Ds^xDmHVKY1pcK?$$#spXoNtb2SM50;7>e{FF0xTk{Dgs%+H*(rd(A_J5h*$e>$7*r?XYaDVv9|F)|lZlcos7Zm(0AV)XjOsI$OHT~NJ&1Zks>%OsF685OZIGr(>iKb(6M?obsx0FTahXOy<SL+T23D|}c)cIC<ADfiS1S@%2c24z#Ggs@~Vf*dvdH`hVyUA=`@V@H;?#hBD{xS^6N?6B9+9&?fCjzE0nn9|cSm1-w87XqJ{D|9rhDCzM&JFfw4E%lXGOfc3HxLGc+{{OS<*?*lk(HB5Ap3c>C?+g0!Ok?#H*}LMy+gwG4+e$!Ph6^)@*oM1{Cf-RzdIvXU0rVu*guj+M$X8@;e^2{}#unc#ZdS2Mty5A>aHDuorWH-%E$Ee<2M4N{M-S?TTS*l=HWqBhRc98YGvUEdegpZ(iRcc;)(nC=kx(eg!$r4jIT?4Wz=7pyf9eA&1?hy__1{BPzY#piKRzn`#7wk3ql|Ia{#2pjWKC2=A09Bo<?8IT;rB&%af`Fao81|eWwzkaiNhm-M@9G+F_>Y0etl@mk2P&Dj9cLH1P1?*r`62@be7XM^6Ia3hDJYwngute%^5_#VZm!}cm#;EuyMJq4|Nw(amRtiGK;E>SsS&Ghk^;C#GlRlo63D@kNWb7kFiKSp3_PXusu=>-kBlxUsKnuwv^6!mk$xS@><A=u&VF<iK6BFWjEbnTvWZ5A;yqYHAFc+$SI-2kpl?BxA^>!Z{>+2r}|p;|E;pEtw%I5!cdDFC>l<P7V%wQ+uUB?J+p^?^I$^U2*9RFf1@mQ)Lk^XnVj$otY99<PP+H6PR!}g$)Q03!9~iqw230F%8s#G{}CTx4nhIQ?sFlB74y{?0R}-By3Y}?>`EFf*;)0j$X(%`4*;vfnhT-z1K(f)7USBD@e)i7{9fS;BAvhaqUos8nxtamk;M@|eDdQArpPoMc_j)3?{v_355);Db8E9`5N0F7U3l^`A__8?&xh5rtf03l-|rTF@n1!e6e-OLQlcjgGQu1eD)2yMC@KG5E86l3z|h4-!7GKNkKT{+nX^RELdSQ5J}P#eJ4V@st-%MQC8Suiz_cy1LvFCn(R_jYNyy#~Wk1qiCt&^qNe%2ck)HS8l|YBZ%OI`HYI`}jkSz_wyTxQJ%0J-O@xjxDi$tACgcdf3TZ}{R`4U6o+Xy)aI#z;pBZ+>6qFZ{~qQiU|n-uV*1HhazJ?GadSmy!_*?WH+n#RRDW<!93@A;z%!eQnMsRpgS&K16zdQ&VsObHA3fA<_y(mz+nnJ64G_;J-#g8~1-@zE36_KE3lTxw<lN&24i8^hG8$XSxG?Njb{Fs-w)_}#%H)??^tmZB0evAjn*jZ`~rSeh@&jSTnE8^52-*AUFGh1$X}Bt4zR*}nKrzIXlXcrzL3%$*TDuanuh^TJJ~glmf2v@xujfN5oG1OZc?Jf0Jqpfxf)6Re3!aEZH}5qrvlqbI+pGyfIauL!F6GEfX6hspRTEetYo?tar8q+WzFarg$Kdxc^#A2V`>t}+69nDVgmk50dc+-~u`&BaUvhDF<^>wL<~r<BCkI;}hCGG6K9O6ARwE#YRM$glb)LLSvU5QofxJrSd=la-BQQ1}myIO5u+`%}HpWNlC?+fAc=4pWK(Ba-7d))BV`i8Enp5k#|O3s}cGm#GN7d7>v1M5;^6^sR_E+LdCyh_y@8Cq;{JQGeW>csK{4&Abm!;vZu!RdzwxQ3)fJkg8|-)s!%Tt#oEFR%qaP3++idbf-nP>e!$bH^RP(hBFMAO&P3|vB>~pRR5GW@)?x8-f6eSVQqu>=c!`Qau5+AuJFG3-ixp~cjgW$cX<$&$EY`#T{e=HM9g&%E_^Ayr>Ok&);~f<A$ZDGA-b53d7u^Edl=E|KJpIH{2OhOHKg^UdgeE&8)gH#2?V=91fVKE>=}Zr1b*LB&>&fqaxyJ|L8Qc#55SC!mf3(qvXOI%9F|z$mjkwL21LVwA{KV7RRa5XYGU07cC`@8qleoz3;z?)0&7d7-==0!2+B7nya*_hi)mdE6_AxYQk;zd0p5KGgST#PAK5yCDdR$z;%+EgoIw@5K-Gg5I`UB+f}9Awv-)aAJ~-pzdyW&-9<8>$I%ck10ld%zTrXHYHh|JH0t=FQM`@=abM163_2zrMXXDDH_2)QnzuEjlO|+BMHUW%_l{}>~sv~=-%hpbW8vWz^*lc|uR6z)sT~WGIu_hlwPm`b3>*qCof@JE7!1Nw7#~!TxmeeE0VckINfo65zG~WJ`|J9DP@Glz&VXjVf;gHy?XuQP%BQ5WCMj_xvO34J*h~Dp!d(oWU|4{&QX2$7D@ytz5QcD^n|H=Z?U&4VOrRN4p(IIx~>XzIf39yYqWUkO^an==#hwBP)G-T1N<e`5g=xu+*rHA&q&02pZqCL%R;TogB;%WN6#ox7-WUXs2paXkGHbY=3j9atXff|TnV2PAuZO{x?!>ph_CS@`*!Vfehgq#b68n*2kXa_x!V;vJIN#wVx>PKqw#GX_;qUzkZ^6+i4*PM{KES+Aa<>v?L4bJ2%0YMW$O@PTU5$XYPr8$uRE%^kkkY?6XYV6zZ5*bTQX`ko^wK(zMCNT^k#|i6~FreVVFSwc$+;qIb)l88IJ!rhh&73S&T^{gyL=+{3Birp~AbOY5utqSA(eYfH3EpLY@uyQ;6O2>^{OL3L)dM!4zs?j73j73ySDq817ObpIM5txd^y3xa&eh%q(o-#r$ZIMwYf4B_tH=5zfdg!?#w)|8LCwVIl^gtFmB%d7Q<9}_L+!j2DuDPoh7h!feAdeywLQJkDU~5#0$41kiN9abu4hl1Q#`%Lc2u%BB8!1;fGe&Wfa>RK2G@nHr<`h=y0Pi{yG-ja;C^n6L1O5A-9$q9>-d}<{r1GCLZmndB4#?)V+9!#1w>Tcfr~j@I_-Q;lbVwa=AKcP#auleYC3vIso&YydXRt3&FS9({mgpY|G5zO7~#vz=c|Lpv$?nKj$<udoEH;?h5jO}_k-K^SXkwk78XkGID<Vq@j;K0q1j_E6~VJ;GQnAsxHZUyE;_~2<!*D;){zWrjmnAE1X^{aCK{Aq9vO@X&J5vxKs+%^D#+GD2=z-Twr!0dHL+2$DNRkI+F>~5qX{E^w3v4B_9a_=!%9aRG`ang%6_g_34Z2Ot{930`NsS?*dnZ2F9Cq?*%MsL?;Mu~w1W5)0b=9PgV^zf?GttkNjXC<viL$Isbw`GBbh9;GTQ9tQ&%IBxie5QH@Q`oY;zL@Qmln)@iXL?XK{1hUqFGZH{m0fZN=a28Wxm)SouJgafFHr437vP@|)#`Jb?Wu6#kt#h-`4`cL)YYxQKPon9h>8whM<dL7?8rZnQXWG#_=zD1xgz(Q@|!xw523R(U!g)23)kmFISs`5lCe(hTx@Nhqx8$<J80DcG{46k`b2CbBhOtO}U3hHy}w)M8E->N86`SRijLvnx5h!XISQL24;l*-T^Qaha^Zcnd_&(Zrooz0*JK-^#-GZiSA%vze$<3eI~Z)dKRUCxaNIabVp|Jz>&07^(XoJgesQD}$6y7@(kH0bp|bc-a78`nasgG4{%Cu^7W|i5?ju$a1X*SiF)toZQzr#0XpxyDmc~5?7*~T6dy*YW<?n1_$A@$XA6aqJ;J4KrA^^8tH8ycV~CMR9EOX5Go4I&)huP^0BfI?<pU5oE{wW9?NT3TU0nXd=a~3p1#CD<27lJ{|4kw$!RVq_cY--0bF(Q!K5=aJ=Wqha${av-?{M_7SkgcLkoEER=7L}W(6!c5Jo=Yu`Q0E!?2aic{PGOfst|oF{E>}CiuFMdGQqy{aVClqCh^&Osc&jzZLQg0|x`1f9IGcv4&Sbhe`b8iKEqm3A&bVCt|x6l@JhX^$Z0)@!bLXS`CL<Xm{phJhqcKFkPO0sKAInfLh+QbN!3y8IsrQo}bXg(G947Cr6_1|7aPN(Y*e>!e2_k2{v&WehngU{-iajMN1GFMfk%U)lTTUMQTgE-*ItYl~dS0W^p!tsN>%ffVg_8O;EN16a=&e<>7R9N6%#Ubnutqbq~0RmEsBEM3R)^N~Xpl16Q`GonjP$F#=^8VtV-l(D|j6K<k<hziH?Z6=xL9q2{^TP0*xffrNK~{FEOsroBZh57Tmtm<U)XV99`qKB51=i#b$JaGyp)ZglA&0TYV#UGSpp2{qa!_9QVB>XQ!IK+<^4C3|RqY@rxEa8{ba7HQ?K`GA7Yp4AI-J8zu1S;_b~X)5D(6t0e&Thq<Nn5>yRmOWjen9AU*s2o~S==B1q46l2O@?E3#4`WB{Zaxh&Iyxy(Em)j^7o0SlHDsiNg;bvK(MX;gLDKkc6DiF(dm~`K=Y+9H{;O86`F|BU-sY$l19>?6{(X4dW3Tr_Suii@iASoTh+i5o3gb_*U~bqVIQBb=c{|Z;sRdM^<%bu8(8M=u(g0jNXp$qgiywLp(Gs}YJsTuLP+!?WDL71a^No^Qr5HvU^4U4gO@T>%N^b=xj(K7z@o*_->z){5YjqJ9mhZyP)&!NhG@LCQ7sIAY!rT-*`&v^D@poImvUQJU#U3Mqg)UG<ejiFb)rtg_g;qQf7D|%dX~dA5i3w?+ah{Y%vUZcA1X7r{5xaSREz0J>#D@wAV5y^AA}iJDEpi1VIJ8-QyR^;iug!1>CBRgdTD-t_96PA))K~cl1ZZS<0L}r&;0J0sX_$aXC>|OYOFV%<jwdv58zmCH{2ba_6nTsBGrrQ>LfOqF`B9Q=igJevW%Jpdu_}Cw%jrqQT=_?M5vCY4r&KSfdFsY{pN3{5U>9vY;5UR?fO^@<9@i)SDu#{&>khl07uIXQQF!@-4gJ1aV)0WEUWvK!P~c-i;~qoRE@caf;-ZE*WYl=yTz}NnMai*uCZY?QA`1$ZjezNSzuGgly5?@OZ@SY<lwN$lSLUEs&YMOx(rYhod`Za(M%~vD?;CD`PK45?jFIp76KU22_)GbtRpV%2>NMsui3(D_Q}s`Cf9asx4*P;_9A`!x0K(FXe>84s`WE)NoiSIoZ3kgK+k6@HgvaeV-0QhZ5d@S9E~JK{e6K;2qOxl2>5_eDXp%jEG6-_D6mp@YL>VBBcil(1!iDUds(7qU&4@ldu6y^?Ki>Z^&^<63Bdp@+BI6>>-Xh-ug9tpm-+DA8i6JL|;HEIJ=&W4Nmw2!Qn$6i-CH&qA{eBu2rEH2PFifl2QQ`eleh*-2i)JZCVfko>TR??|&<fwJz}<<_$ynZ2BPJZaqX?7HHL}9J1wfTlEXj6gs;x5>JzaaQOs4+_g4CKt?IdGjNk~Gg9Sc1|e^tbKGm<X6LSXH+L_{v(6LDo-TG*MLN$k9}Z5Y|(#iVR|_mB258kaV~*6UsmU!YNGI@E3$`f*2I!HJwM{C}M<l^s|rzFYcl0)<0IB#4>#95c?M?AHl{<Si|oE_6Ker_h1P_Yb_(h%nz23Wb#LS%ih6ENr}jKT5jXU+lIKD%r$W4o4_Xaho=DJ<my=W3o**t%K}sTP^Vg?y*pIL^#X17De`Eyydj`+A(yHX8x1p2u3u}f-{%KYcxZ2<pSSDqBpsB1rxvkayNk+2rx=wVY^e_9GKWN(TJ&lLMyrg!7>wVMLy><&wT806=48_NBi?GmKF~YM}~%MBU7)T3`O9;fIWqARi>3o-u5&IFdei{4MeDf<P%#7U|Ak)HkEOt;*_{KfuJ&eom#im2IpcD910a+a)tZL;mB4f`YhZ!?APbvDcpCXaED<6oe;U))amf*`x+rZt52v+Z8N8%$z;{n+jbm(PF2{hHcqe=%f{IuL<>Fv1jE}5T-<9yS<Hkf?I`#Z$gWtW@sfUyYq5oNY7Bk8*gsMSwa>Jr<CR4Lk(bVRdY<g2vH2^o(sCQR&d%B-NNF-F_zkFZYwEiFz4SW`wZz6nY?W8QuC9O#>I^JmESfT%!otv+J!xWiEW1T$G7?C?jy&rsYO$49n@O=@RkO@9K;stBu?7piy*D>6LTjsb2&>?9q50cdX_79)%GHnjSu*7oqn#mj$BJVHr<t>1)1tV#>05K$DBOhqjfsLKZpA1rDF9O7en!F<EyW#eE9ItJ;NS`wQE~xsnJ~AFV?OmJV5?{YOn{9C(-dd(Z9-p4<9p`xvVp-FfKe$v+j8s)P{4E+Q1Eu7V%?6Pb5=pi(RH@YTxM^ZAHbtiv8PQ&I_}AP1xz$lklbHA4eQ=>U}n-t4vbBX37so$LIFf6%7W@@0I^3glM<oeL}dcli$DOmQaPB?u*(mT*uBS71oLE1S=IBSS-g_#Z#23!Qp5&yF$gYHa9cY7s{>|WX-23n-4BOdbe`@&RC`QVSV6ZY?$`p;A-zeK^m#J0Xy0^+0_c1F*7x8Hz&%+RwD}Y7pa41884s`M>_~|o=e0pE7plInLsXC!zF4z-a(j`M!~vEnz@Zq+6I~t7%VOf03{jXsXw}&qsAnp66}45aAi%8!Hf}O2YQKeT0h?YZDJ0sp>E3x`;H$KpmH!4)^<oFm_c+FNhZ`edB>l*7s<t3fsYb+es}2+imzxk-D9H{m=mhcr&MYn2-s2F^W;1ao(hzy)D*~ck5BZB2Zf|rA$V{@qJ8yPEq%LWg`(MUX&{l1jXivl%#@CHLKCN|3)?nXb?)?n2c1=ydaMAh5c7c*#p&UXvKY}oECP&W@guFy?Cg-^|Ll_ibf-@42L_GCjrJ`9{_jl6UolXAS>4u5>nxiE>nI$;-J(hr@Ru8el>J)nk_#wkyQFO;8z~2@YN@xD<q<O=J*=4Ll+LgxHZ<TMU4CW`?J2y3JtoDyR<gG}TEKh)+Y+N?hCfsPP33b-;;Z8cUkD$|uZUk@^R0|$r=)S84qoHv%W?Y(cz7aOrt|EZ;a|>!BZkV=2Z^EOdu{M0(nYFrdv88FsHq6%4X=+iE>7h9n&`-&S{K8+&^uN{!y4{o1rM@;r<gPXn;l04U#Tk7XTH#x_qaPR$SwU9de<pX-FQZhc(O11lGAM6iP{pI%@A&B}N=eYM1R1bs$__X222D=H?e#^Jtu=msQoA9%De!>+?o7D#*}f5m%C9F73h@}Ujwt0An~sz=IRuzWFC&U~A(}=yzq$lu<2SBXl6jk53iRq$%Vd?fDOz9HN{!YbtPtzo$JQb!Cc|n=P`*Cmcm1C}?K=~{s^gXyTJWG4c6RLz@k%hlBiOM3Oi+zILb8mt4L1*RC{GRy;h?t!tlxFQGn|zvo4J8~HGl$JoUbLlHd$pl$<x*i{|%Z)P5X4&u_ASbE}X3v-t$_lqnQgFak0@N3`^;|{IO;WCs;6P*}HNXfyGu3xKGs%9ZWX=m*3)~AKe;}s>Q$$tw*I)+>06VngrBxVyt6Kb<Eb3QQhwwC&uFkRk17SsHC^$B+*_Q9C9slqTiXUBdh&hQ~q|-QMM4?9^u&^Gn7aa6;OCdA4jPiA3%^)(|cNk)(}%%%Kw#j7m@b5>asy??2@hZB5EhaODS%2B|@lY<vyclUKE|9%y;83cgCmLNx;-H*e~QN$1hK^W1p+&XgqQV*V>y3@j!SdN{joYlVCh`c>7MkWFD64V4o4GP;URYo^9-r-H8xP1e>w*av%nTIwR2OufGY|E%;Jpt;QrmG2#K1l#sQ9M)8N+evFs0ww$d7-;8=2R|TQtWs65)I%y6~s8x9JU86h79%7)$D|Z$Ch*sD*RnTSyI>@;ox5{L5)!D$bKJZG9Q3H2Lx~DzS$>f`*02en4I3aY)V+jNph!q}7xU1%npxA^G6vC$NRmJSn_WEgY!wC&M79z^&WeScT`U*}Kn}~2Xx%Y~mFkkDB?BT|!2`JmA(8J~Bczv<=J~YgqkF0%6+Sz-*0JblN>`g*LR4lp28N_AP2PHq@gwyH7>Xt8U-O?;%!+Ankm->a-hF>Uo<dzuSKpZTWi7(dm2<bnb=AH_Iw$K#}Z7^)PVFx4o0XR(zyqMf*q+=KkVCE{HZd?YCnR@s=%(C_ywsRKU7`WIwuTZGH30{Srp)c803s=xiL5Q`9WywOchEKhBNmge21&4ee?9@?uQD=f(Sgs|oZ6ew;QUbsMvO7KCs@{O^+xE*A>sDO>WL>Bj<>kDk=)Q`p`czjv!fXcBYjS}`ulBO#b}WX<V|Mj1r=*Y^o^clvN?vFr#q@c2)R;p*7_PJ{@i_{<o&8Z-Ik&n2cni^IV)&^Erh)Goe6$P@BpH#ZFC_u=xlhuNeZ(V6J7#wjA=ARUO1`oOyaZzZ=3Dvmthtn60RjfvQ#%gQ!lzh{Dbi$xyiuAxO~lzzsF>}_0SfMj)<Q(k0B`96oQbp<kSVz6Si_8(h!QG9K_27<9i|^o#_e6q8aRwcE<4%^#}_@B6rGkQHz<$;lbXylT3Q-D8CqHu)!<BtofL@55#rEo9Kua-%5b}A4hXC46Rpc#(~zZg(1QG-r3=@a({bqfxtv9lHy3vu&NkPBj^w%y=Iwgqay?P{_f9fMM7jW+=xIE-jlJ(tuo^8Kwxs0)#MM>RMG$$oBIi<y#kXEm%Mp<osQ~on8|Ys8GJ5&}z)}Gk1}ea>8m!_Krtq)OS}g6xd<}9*?6!PbmH?Ns>Ra?gDu&%xIV!X_bjIml3#*=ko{-H5H(PG~p96y`aY+fFWfZpp$@ab~4FoBnGI}Z|)*4|I$hD?gI@ZcqMstP&J31<HOptobzBhk0bq79f6N?arJ6nfOlHcA6s0gT#TO*6SEecX@0Hiq);MgL(YOhAl9Ir)nxB6nPK?`c%;M*i*x&<1vKA43=Nj*EbqYlMe!?r%D9aqk@s=&VikM~FcTYBD7U-56{P3cNuY%v|ydB9R0oJM+W-9A{f-+TKeHyL?dN#a15+f`EFs=XbAgj05{&g|hu^^tZc8X57v<W4)4gK;=(MJOL|Tfp77Ag5G7R>j?iGeBASG2Ln+e3esm>n&nK;PrAQooKPPEa`PBrffe2aC(54al7R}Xy7aW#|&D^k776Yja(7EZ+ov?h5&ylj#<GIvjE?$*f{60T<s+Va&@xSz@Ts)8r1q1SasHsaLVLjGeg>qOm%nolOwM<U2*0<YX1}Gx#P5N@8zeB7hC(WIgj;M>L24eiEw2BILF&Gk+H>6w@<i^WyEX{&Jz@EIg^7qhpnB@q#O$8RLH*$kG!WaWlFN8*~RAvnanjziG4#IshGBD1p!3Ks1ubT|I?tixZBd?eA{C7cqsI18;Bv)rtVA<9DYyFMd*5*in7Wdf}SW?+4}#Xp~nJMPx`hud};ZK40hTw6W%uoUQde|?JL$$>YlM{z&FVg*AXpfLWE@tlEtenY+q~6I+x1$L<b%6k7rS4P2;h#x1vgKDr$M+Xu1vDf9P$zCzxA;Ipe#kt%`1`E#Q4C@|0;73PJb~M2M%;PB_DNdLMdRbI6ThCqBX)O?-5Ul8Y3|;YB*<u|2;J{@Gwyb6^uwH6b<D8RF&5YhlKfClWyJPg#bP_r}ZZ0-dG@ChqRB+NA}qX4MTFn!~DXmKbuC<o^y(F5j5q4QzQP<dRXbaEL`6x9*XNlFfMmNxM9qVNRMCnuN&~awG)_Km-rq9Mo{F!yHeM-re+j3LNpGZ3_wx3?u}4{3I<x083`v2Ar$v`}2R+?!Vsy0M^`w{Gs5#q7p4)1@smCfyZX-%wnT)YTmDg7DyKg<!-O+osus%8>Lnu{{LV7zY?|r&jPXn6hal4KisqtV@qmrtaSoP78PrUW?FDpK1IFNwMsna<WPLKIKqW*=&V^GMpvP+u~}wEiuO6&7ynxta=5Wn<!tkOm4zLs9!v<du~^QPrM4o&lf@>Su_eApVU<v|vrpOxExw#(fhs0g{G4}sS4{YY9ATf@W(wW0nb?`>VW)}-9Pw(_8?!?)Sqv}pL&~$0N80Csa2C%;ZM3R|Wt=^oI*u}&CE3QpI@L+uP0SWmzDVP+Hvo$X!~wFPGDpfln`)svFd&$<%~KuF0^NcK1A!pwg7btjLOelf$8)-tL+%Qc{qpmhjgE50C4WEpGDWGmA#>HJ%`;skeZf(EZ0z#$Uc{CXK$t|;btKV8YO5t|qpXdyLBDE;fM^L;^Z<e%P=EkIVD^F=%VwH55@&h&MYw1Bc%$C@><5B}0zu%i_Kk+&B50ROrPj)XtXZPnG7BBlX_$tw)MeNtXhqRVXtjJ36Tw(7u8(v<yzh;AlmC8N@6=m*tsM!S5VW*g@jZB1x*^oEf*{0z{&Jt<4#Ay;;7lf?Q!9l`wb%t&or-E0?o{o<g6aJArj!m0FUEvPSe@D>DuraiinEa=B(7^xOe}zahz^3t0mQc%yoAlMVP%}(z28<otC|%2=CG~I6&x1z<zU~VQN9Hw5?%UZd-Z1$k$rwHJJQ(o&;9t}1*30-Gm7wie68Ye#X*J?W?7{Y+utvrQC1FDEGiK4c7w;heDU!eXRVdDSpI_3U!?zd#&yc`XN2@}ZdjeYabsfrx0kXny+n@}UoO-y5c2grX`ksY`F^5KcPEo&Uu}$(XKj2H@_3)piON2|#B+$xM_(^5M`47-VlWttgi+5sli{PCPN%!Fs>3~VfN@#wY^)awwG>m8+o-u_HM2<aIbJS8L<P-1)Z|lL#0@PhwzBrUR*+=Ba>qMw!-+(zz&epwX-T4QFzlMqP|TW%J$;%ae4&^rcquB=wAADh;Mm<v%<aCD+Ab2l(QEv1d=@?*-sR?<SSG|+QQ@kM)!4RiO#E{Tmt&yrgH)x+7uH(=9I#6JpjvpTskc6bow86$5;H(H%Z8OxIXm$*KMQ~bJfPt!Ux|SG#laPN<5WEIR(P5!wc-I>L8+|eaac=^aG+zU&~{FW^0->2P}(PoT6#=*UUO28Pdcd8N&BE-o*pw*Oqh6z^QHT$s*x0d6oHGVtx~u~z^Rbc5NoIiLO-1=SUO##(L#<;Na~_TwH5DXsH!7<@QUh1hU(u8H;zuBYR6Sve{JWan1Vf6g7>3^Z4KxVB~|8)Fe&Kh0a71s%1p>NVdp$uGZV66U$rPrvY;w0sZ{G!qXJQ=^NPz=T+}F3FP76T4OS-=4`iG#Y;|cr9t{A3$M9$l&LBb1z~LXTFgO7$^&u&Vp9xsA$omTi0)Swx)F9u#Lq2CA_G(lUE_l{)vW#*WN2)3)8&7DdNv)BFqB5BYQx`xG78wYLnsp$=#xsUxc^9lqZH+-vT?fGstjA#v9OfK_lEqEkTyH7Or~8HWyTY(mG8`sRtt6`ANP}tmGz5U7N%Va%!Uit1{Z=N?sOJmhwI3U;p_G47?FF|HvX)bMb7&x1xe-#_@v7LR8Lg+0Lvc8f#^~E`%Dz^*1XST`!8Jb3;V|s|DS7)U#`(J1r9|?I6!vIt)>0VL_|xt@${L?@>Rh2z4`NW|v8al{nvBnc-uOx~>H4u?{|Z&nR5bNd;cXmweBw4RnJ0(o+#h=_>D`PodPke15c4N;okaYz78rwO)_mr)Eq^1tjR4(If&GGZyXc>NUjJr{SFcnpcH-~3nqs%INWTJIW8Pi(7bX`n1qulu1Ov#nW#tTPX96x(%m#k-fP3eA=pNIFa;F3<x=oVPolfnbDh1VR#!DytEfr~WCrQgLZ6rmK<nct9jG9rU%AkNFk;sf6y=SYRu2$^YUEXn@d#6>r+Hafl6J0Ti-&TCRmu&adN<ma5PQvVxNR{9-P^k%wl5}^&_?*-`-$~xR)bHA;paH3)cF87^?~+M;I)m3&^<)tem0^&foFt+~Ev4ilA_%A{PSV-c&9&CaX9H2-UY0G`G*mp`8eAMQ43S8UWF{Ga3wDG9QiSh`xG1_XXt0?eVSqe%GflOSSZlvx_~@6b6u1muxVl^-S6Oxo<G?snhsa%Y2Zo}sRjGKZ(^-#N@BebJIwn(LEXFj2rimJQ6vmeQvfl;Yo3mm9f4`>m$tPoU_XvF14`F+Z4&&p^*KjiY;~jlaNE<TYd&l{nzKq2AfRU#1C4_M{mGI~6r*cLhv9ZVO3xYuijP70TVtBl7dO?WI*^oxu8+=~<m`$+@UQzz_)5(Us_%AYGG=e?kb^X&R+hw~LBM<mwr1PcImk=^#`-?C@iZxK#vafduJI49&+n?dFNg)rc;UTaiSV#Eu`uQ{x8zO{0H|3M={kq$IjBa8NiOokxB9)N%S6>fO$Tcr4evC1?d?z8;#AZW(yN2J_qf$O1!-G=H{ptvt0h^H7PvMLYA+Mdo7bk=catN!R3H|lM80+UA44Vo3h!2ZhF%>cr40|+R3RDAdNUGEBPu*O426!VgNBeM*TH-2Y?2LU$y}MN1)P-+$)RUVw%GzcvyeLX~S4%ZZ4u>ce?PPO`cjN!%UW4wUn4;VOZG24SdXZE-kRGIIP}wxjp{Whr<YQ2xd$5^UP@M#nsdOt<EpJq-6PUIbrJ{n)LRB+L52P&WwWvmnK_RruF5Be=C1n}mn>%#{Bnw=?01GV<<|LND(nhNwbI^%C5kp=C9AKINFp)%)X`(RDPCEf3sTm!PkV@4@)mj;nh^k&{wauD%+82^ob-@GS+Ct5ce3p7hQep`>fcfD;LIa6<h_H9u#u5e@?y7AwikyV<WEY;SMv|9Enq(P15cjtjE4VhRx{iCeEDEJoDjAeZNIV?~dsf2YLKSMwHVyNQ1~L3qTmH5hX8GA8K(JaqHQl=Ce3MhYD@q!@l&@_^62A8Z_xBR7=&&cI>4O)Sg^P-D4;(=}sy0RgcKTcZV<Ld#9uh#Pw8g-nFgUzlS-6qD_sYal4w9rw06|B$4gI-&ufUEhUrX{uj&MHT{;5iz?NWWihJkY-Cc>I-foi<#iSmS^It$x9KwvkQEXy((iAt71IGMUc_e(f@kM4jsCn9wImy_R@hxVVWpa2drpk>4P7mN#h4^A1g!#=8_E&&975gwySGJUS)Yr3n>su2EH=_eTSge5Tw3W};d7el?9fW0kLhfgpi0#bMi)`CM~z-9znN}uz1TmlF_J-gVqHv{kgdmfKRsysN=zN%(yg~65k?{=1ZSCWS<+M;OGIf@Dwimt=#6h-u2rPy#aBh}=)j}j9dYOf}huHn2%;Ej_2f65C!wG9_A7E`C*sdn3~jou<ENmaX4q&V|L%WFlIg|*a0tF~DndEt1fYF=TygVts&YvFX!y<gBRMO{{f=|o#q-`>3^oziy|s*FW|in5~EtQX}s`r_(Sxy-h$R`aQ8ROKpHZj%<O3vK(?TAz&OSqzF>N$Ib(w`N(>(O}(ut!1T=9BpA+snIxgDOkHsLp6+=@njA@8}agfB6w7*bq<RfEr?<a?hI)^!?Gw)mbnEF6o`ol4HFX@Cingx<!i2Zxo_t#ojZhochvzBuWzj6n5yLfKoBIOKmZ&ZoCyT-Xfzh3X`1NO2QrjE(ieOaf|dAyW)}ajXmyLYN!(>6RA6^ab8lmGvx*0DPi_xsc8+Ot_n><1Ql*qb2SHy-Y2gH^Hm{00h{{~C+pa$_<JG11C93L!!G8a)hJBEa9}f_Prz1;fHM%QgQjG(JBDWgyVKE+zeqXQ#n~W-}si1YX%$;}erM6MtMlFTB>k7`s?qH~NH79`C#hE(Y4jv2j$2QZJY^x2Eq*}${QxMl~%;ql)vh8(b$0aZ9vAdW!s<zFTTz=~VxTA>4exx^<$A_oBv)H@SPoOX)vt|Pt(GXIm(&1a;Z+<ND`?t5auK@oklL1DBGh$9u+pfE?8f8yP!x}tiiubB#q7Md3!(G8`Rk#R&lvhkrv=nVn>*fL<mIa2)v;^ucTlgJc*qS?37_r$Tk#rahYl@QYx2z3V%07wIwBD+sCFpXlXqrJNsTQ#Uu;>b7n(dqG{YVU-!!8N&8h0|JDPQ))@fOZ&uZHf$T$PdQDWf{-6nG}psp#CG`VQe<7Kzd{(8o*<H%iSwIEV_~mIH0zy20Jw2K2#OwT6myl+V?I*bf0|aN6=hDo`S^(viIR?F0^(l}0FraZ2R@obb1uy(%o;%foE`)!o;Hjyatnu$EL>NZUx=_TMQ}b!J8QXp1q62TBcmB+K)<oE#Q$@UT6t`<)kp3qRU=Yw`dMeL~mHvl;pup+WNz%1T3u!n8y@Ok6nhlvuM`VJe0PY?D*`-FzbVO0jhTJ%5oT5oBcQ2E%yP$@?0k%!GnJ3%?4MCm4e8qF@7LjDvVgu)bDU;@D2<Mh=AJRa6l#7hob8-q6O_ig~&75Z5C5Ljob$&9F`xE~*{}n8=DZ12pl*A=4J|A_{`T%5)d0GwEBgl-6;hQ6S?@9nWZ+dru&HxrN)m$uXmSCIonVc>zL%?-*Sx&V-BT>r;!@^DGzbehTJg1qjB}3PeCkx7G_nprd`@=yMfD2&)3KgG@epzu+i7WdPa)3Hvj7=dwyGX-U=xAl6wTo#9xV8*tMHEW8A_>)ozg#dPsqRfjIx<}qXPMq&4)h7(C4YAF)T0G~ffuFNp4>hviz!P&<z2%qGG9(e2apL%4FmAaD?UYbCi=1QzheNy<7n0kkcn%sm?9h(pew88NzjO$>)v3SE8XB(s6`5Ljod3Zr=d{y2)x<B>z+u??9Tmtn>;24}%On(=6>wst!z}A`KM1jcA?nh@$4JXQS4hZ$<_iY*3sWK9m!ih8w00`os2LApTN@hy4rSM&(<P^WdzWh*Cc2Rf?83x>_aHK#nu1;7CsD~WG5;8&{_lF3vHb_;58eogE6ywxMR7;SyhtvNXY{tk2D2A(;B*4Oq%Ur<qD>%z<<kv2QEb5wj3E|r=4xfkheXsW=?c5!u6k@{y<I`eS7kh-^mrK!19d!<h`+GW#p351W{0j<H$&kt3Iqat;Ik%&AhPFori7U2<6c>3nU$sR5qZflDINAuIB4GLjR1*3P0}`6~hz~)6XQ-EBJbtgf*9Xjpsd7r^Iy!!%BPcTmVzAjzB<SByasDS=*I>m3U7N+ZWjaj`AbLoF$i1ob3uEz3%!L&I;!3hw;S~YYz{0dF1HR^DH7Y3C%gi{~>kxx4)DC+FIuP)7(EcK8<Yq%;9l-nV)NYpp%n-sC6338Mll>kGz3MuHdJ%J37rR9_u2)IC;7@>~mm)3KlWs#?oKeG4O0<v_$tMo2C@HH~_@qHj{=Y5NKWwl0R`QF7zfWZ}Pv<1MYmCVBsN1X~Cag7XaVi86e8ql(XqS{Wu*gLeVKi}XaYZV!t{QqhNM0|Ix7hvYg&v10JG^>(z-Ov2)I|kDU7<M(xTZqyHwc^~VlZ^jGyp^=g{{ETMl`@Le2C%Qy4X}EM-Si7bbkjK)}{j-r3iDK#TY{(Xmqd{!5VXIAxObfkvXBiE7;5mzPcvNziY#dBL!EAV+!h+YGFJ^J$URWP>`TuwaZ%a$Y`hP{fFuSZaYxgUzsO-f0Qag%|j>_h;}qq|NO`t4SUb>Gm*<sT;l-NtYy|YBt#ZD)QbZY#u61K&Q-osppW||v+Vg0#4FLM<k5{&RA$<qP5^wztUo1W9dDJfYW{?54r^0~)9hvhfXf!EgB}yX`d~YbE$TYQjk_9((uDI?U0B`z6T@V5)!ELaGLB1SD6`FbD;ZvJ!E~I!{<lU2hX8yQ@2(b|%hmpw)3DpO><gZv^OZn=c4$TaMLm>$s3-c{y|clJ0*My=8_Rv=q^fQd6@s+fa|3RdJ7H7e`nkxuK}GnQ91Kv1iKy|%BP!Z_?6?hJ0(7wqp3F4*=sr~pFNz(1>;d%F{#HIJoexmM!`x<)p_8dnk`9%V=w@*eVp0vwS+`aBV1g#!ya3e{x<GoxvNWGj9Zk%AO!An-;1wEJ;qG3)5z8X7vwRbAX$;}aVnOwambrduJ-*-#D~2<>II#`&xm&O#Cih5kPPVA6n=u57>K>bor0os-uXi9IK8Q*t0~;LxuN;{3>BfnxQX-~6Aun7FB~Fk3dp5ByiYUhzhXu&)r$^|UyN#TvW(!y;X@v9>F8AU}b$z8U7wzu-7G1`eQChjUNcB^1i}geKwRAA6_fkBUl8~PxsBNxb@2?9>B^BqT3$Qq({5SmE4fvcA1sDq6tzFt0h(`K5U$l6Y#zMM7;?LM0>P}2l{N?3BFP>39TJmvvJ0e!bbI(MZ_8B&+vKZ|kL|tWt!AOcW;aifz^hLO+$H6aH#ti-61%gC4v!Y@ZB+g%F@=qt?Z=LMvO=jU^#s(a7C8oam;ydtgGD%p}C+&g#SR66hpugxL7Oq%a@m@I?6}Zg*dle}tt^ndRLHgoztX>-auE8MYKh^E&MkxkJf5<?kGr=b(8)n~Mkc5y)K0p(>#H33pOu#n#+WWXo?N_eRcZt0tS@^-CRY&?Vn7bP?Dkkf-b{MdHYf#)a_Hy^YdefuYC~=3%@7TPCDHzkw-~oU+)@^RbeAk=T9EM|{4;7c;Y@bK1Jr?w-0aB)V3qgt0K}x-B{3yD=FG=dg=;WDo@xZ{Q{EjCQ{fqkO8~PUIjWgENo5J=cGe0rPP(qwb$lMO4Za?V9ROnG1`+)?tcPCNPck*uLu8`%NV|iDz(Z*vv_Zh|+0wtVbAuhM2x|5?sZJ4}0^aqKHhz+a1;f6;5@rRAY?_-|?lL2c9c4l?q&Xd;Q?h9rQQ`b(ZoS5+W@&F+|=idC-_!=eIw8un*J9-&WT;4Q&G@D%y?wzd|HITA8RQQ$3tm)Hat}ud1onc)qd#8vhv_h`+t7M;75h~bho;UC5?5GrGw|OzDu*C-G+0-ZGEpy?B<qddwEt~KfULJ#M8<UwviM|cV#SD1)gbsgY#*4~vwyi3)$3X*lkuk5Bywe!sWFe3t$~RO$^Q0%1?C(kia1Wv(c<a1Kw{Zg9n4g^1VTW~02pSxR%t`u^4m}c@?~+{j97T#8d2kl|p++{AD^jCGtKZq*6g1a#<FWKer`ye!^|Cz@+eqWH%>rdjJ*2!2s^*@R|G5e=Pdk059`XF6vjFom2Sg}t&OXenvTWEl>3DZ*`{ulVces3F?<6%cc1`r=7vV%F+Tt~CL!sZ4E(>J#i<iT3QN#R!hK5PKSmuI;K|l@SQCB|dx_c{WGh81{&%I`5)-CRvO>0lDJ-M$zVUk;nL&ru&_Jv@3w;m|)@Be3gYvl6Gin;X;_(_^l__pS4$&QE@!=lbui!T8btLR2KIiRf4V!-RJ-5?z2mjZqYF)xtG)go26EyMYG1Ir+Zlu6#P(`AOSBjwIUqEGlhc)EGqEVvIPAiOx)Ffg97?c#yZScq*zeskM&kwuX@G&{~@@A-8~JVzL`=@C()@g-@-N(GayvM%(2b-`-%FdLPo2(n19!!WBN{cFY7q@AZme|*7~JoMY~*$Cw}+IP6qlNw#$6rzxlxhZtEt&@_`KrcASd%zuB9Wt_e1a0I=(uF%R2aW}+fH7p+&}rs_1DsOPqO54kv}}zj%#+FV7|?$im7A(7ICY+7umWQ50`{7z%cS=rh#9vFdNeaZOpZhV7^+!F_}vq{;A)<&1*@n+Wn38yg!V<vhMEe{_=^t@M6aIET(v@`I-+BXxoj2dPgKAh=pUZNf^<Z8N%A3DSYtA=V-Xf)tb&yu_Go1mA>=zEbg08^&AH2?pP&Lfa5l!k)y>e7%IuMGJ}N!jv8NU3Ee-6ckHux7Dkb`66(@d<K}ox6jh6~Y=A^pR7;Tc}e8kQ3!ZX$6b0bQ#qm8a?xKP9q-3>qzNUY)R#oyT@687LaPcfAOrql6oV2@8*4FIY@L;tpQZUqk;`0p@ekQxUuzZsx4z=nr`ll}-zWRL`3uuzpeE%>q@s~aXpe3xHE3VU4OrQH7*gt>zgJ9<!HykN#<e%~FAZWpV%p(q|ChF9Gr?n}|K@LYx!zz;-nn3m2UZS<FV8C)nJUbyj9JZl0!7MUAjP7Do-byr_9D{M#}?6^9bg-(49{lLICn-dBT$G5=_(uE@tbtTm0Z=^G?so<>D;G4P^jj)aF%u!D4o$u5d4cgqCGZX+cJTpt`hmwf(&x&`Ypp%Y59xJc>o&$1~fdB_3mUOB-hp>0@n>)4;C^4?CVT=L}*ktzy>3^fD5YmIZBJ>Ke>G`ms{-9ZpCxRx&JwLfLx))RPT>Ml~lHh+K(#dp(cCH-J^9!ppc9dDkt;R=4=3{4$U%KHj>+~_1b&hylh=F*pL?ckcQ($ZYk7gXCtc7O?d315$zRG{Y-hWUs;~+#s4Y9hofp%cslg=VYDxUlv8rE6!y75O-$7WthSd=J=%+VlJ12Oajz7g&GUcM1pu74tE$TIsC)gQ?ZJ7>DD#^8osB4zrG7zBVjSwhwC^yy~+K{7Ng(Wz>@&sc762TY$q+BEf<Lrop|e7H8uvZbE49T;|?k@0VDLkKedC$MPPCzDBp?RB9d^VUZ`3K3I_$OX-Yh?RT*fx6@OO94;y#y74M?SvN@eZgn!LGET0`h!tOK*6DcmJCm*Hq-i>4M;?r@qBv07;|pbozD0qN~(nonX!%FR%t+TPEf<Iy5SKJ-{S0g44gKaAD98aqE!Wk2J6b_X_0TWFqB4#wS&vJN|(ZJdU=p+pK=*ljp#<oczkMMJId~T&?`>(74d7tIz7hU3wl;qLG>~+i)m7E?p6LEVnJ6$Pizh5pMKc{5S2SS+~nno?LjeYP)z}LJ|aGudFlce!Dts=OffE#2iT|Fr!GALfVMu4eZmcVwoaFtOg@zqdCZ7mzash-twyAH&O#zQPA-iI9B;q*xI|Yp58^T&W7vu^A36WSR-{jSINtwYj#QPmb`EMFEbvMqeUeAbLqfMQI&%7FgQMc7BAsrN;z3hg+gA8*2)ssBw3avxHV7NsJXY3Y!6sYK+<r4;<F(bh*$$9IavXoWH`7Ra0Qp^<FW<auc;+!>R-(f8iiYi9(Qv)vAvI!sXY*2ub!%;XRNp6BHAG7xG(=Rw0wS@w1=~$C1kfgXT59?@?A9VD!f^`8uT2;ip3R6UucS1iatYN+<QMjX$Hd7hG%$}=qfXrazGN?1S*)fwo$Gx$P9k?a#baLMg;b0wUcS(xK+oVb6liXVXA#k~#9;|^g2QEJ{1@4BI~b%t1sNeFqp^&^Ehl`%TX<+QmV$pV?m}=B?8bVu+Bf}(mv&7SVG9Hd76%MROi8LKHU19j0T6QL#A0n|Gv>5oDnU1uYPCXkhz##`q5jwt))9`@MF^Q9Qt^Ie+loD=j00z=GwVInXI$f?pC{xI+v4ae{|Q^%Si)U+XmyTf^J$atf3!pv)MbJSVO7QujtJXu(JwI<?%Xq9uES^Nm$n;ZSkXU)mhCPY?Q5*iw>@wmKi)@0ith}&pHAxR7)+RqMAEVfALnwYqBB|nqmZS-HP?Sa?(#iI=UoSdQHXSPWPx)@-p77xjmLw(74qO8oQ^}}G>B2Oa<u_&TSI(urkrfx15Rd7dmbdBw89K({U}-;2N$hE2)g#wyDfDPLFxLsZcj1Xu&ZE`!cE|aluPt3vOO}CYXm*o|MzzJTe!+!{%ibdzM6<2E%Z44GAZ41!Q`TJB$P?4vhi0Oo65CE9JX@IRjJGxUvEAnEcVJc^E{76j^4ydo2Glv<Jjo8(0tgY6%C2+V|Aokk|Plx@m!#Owz#ZRq@kjW9VW@xQTc{rbk91lKo(k<e_&sqX`%lM-YlxTY(3S6nc=}XTob|m%$d6$>0QF%gy~Ra|KvDKb$c^>@Z40e4aX}T>M-_Ug9PQg6;1;HGO1L#<5qG&2Kq`dZIo}C*Eb_|Z;3b8<Tuk5bc&7AN#TWmuqY-*Iy=3Yr-Y&?QXc>pF3j!QEX*_2rZ&iE6NRBfg4UWvU!MvtBgln}08IXECrB`av0Q?YuH8Ms%EVk&#dcz2>@&`GFwW+NWrH)H_`SKPh2K^)*QR7(`UT(b*(B#YaDCy$1~w^=>HF1TOpgQSt5=AreHH436cbk_&gj_bn)LIefoV7|BdRAFBWVZva*xab%cSm!^KZJpG@(v}**uPyV|CD6R5)b8^F3C?QwnL8-`kv}3m@WjtF~sK-G9%3bhE{(8&cyoJ;+@*dWdpmK^<Nm!fvloH~II13`FBb6gLnP37~UB?j7A>>Mq;9f#C(t%t^>{mX}+ibTyh1d0~qRP|fBta<H)kRcuVQY}z>9eexA`>~Uh<rt#?E8#=9zoPVDBlS%TwfKfpezY5czy%{X}!OeagTsM{dC<=jHxq`~_f!gEzEz2esaMZdF@w87PNHLkIUi}}BQ*Q;{b6g2~Tb%23q_RFpqv=A#TT(@i=@Ij1$CsK$BqT2Uq*mD>C60z1U5W!}y#k4-<Qe0INLZH4m>dE=y7vR3#lH0EoUNi9K@|fQ0^a`?Rpu!~C~JNong7oN1jjLpS7x+{Frg#h!U{Q}HSVYw2cdKorI04@fE!)xPs^V(789Kg?5`6#MlwDkbcZ{H1V=K}=Jl>s#0g<TM_Kf090w!pD=rY0hSezXz)3EcJ&ZiScwX-8Y?W{~eI~V&SVNU<5xPZe1!b^>19aBi)Sx$(6Eqyx36$i51Dg+CYE0pja9WVwhX&yx``V+9&bdzj#CXr2nZd@_wutjIf49PT)pBj7vRqA2i<7lswWMK-F*0oP%9cG%aDGB&S5Fh9x~?Wj#6D{A182beu_<Oc$3T|tpmqd}?@+A~8lAnRA6;+$m?|_6OUWBbiEdbaY8)aU8CYzuay66~yT^^;P+SmRX2xbMe(@;2Wi+rtnVgbG%y{8yN*|bw_u$aPeUUgSLVr@htE*wkYb`AM_<U|=pVO1U9dnxVO&az%S%qJ-QHzz1E=NUEPFGLrG?_o7U^G{N=Yc9dpygEl=~u5efmY~L7LTI5!c=h941I96){%JdOIKidMJkUZD_jhmJO%&^$gLv|@KGQVSoT%;q}BiiGDl<QUBzNnK&T_6WBVl=^bx>jI~aKKgL&ROPfT*~ge3;;FTrtxP!$QR9Qgxgg1)5Hnh;HZ8zymcXcGmc`Shr-=jYrZf_a~xu5`(WN>e~+ybYs}9A>qfp2BxfBS%yO&UiYV<WC1^_!tU|m7O@b|3!&O(9c8DHYWS!HoNt<Y}RF<aBB%jlNG{DNYVW=WHvN_Z<K$F;b<v%v{<>4dW3}{LISJYh++<?dNG`EGz?yOJ7}?+f*)XwP}x}qK_kaQC1qJ7yq2n;UWNf1=q@cQIJ_j%V`5*z9GvlyTm#0IP|sVlqrUs!K^-ZMJ;eP{`h!9y?sETSWX=+5dIOun+IqVM_d*sO+@pmt_hMSmYz>-=W|<@RwwhB)N`HA!8+gqoG(QKQorjffA9vZD$z9el;<M06v6qG@;yHLMVh7?8lJJRgB<xj+sHU!1xj8zi21N2)bpV`2Z$MCo*r*OJnCJ9saPi#~IA`>o9VR&K`->n|0bmPnK8bN`5xE@U%T+g-r^g^lb7x*x@~7sF8wfWTJmg|xqjQ>K*6Xe8UTUksJ&#f~1ZAmdptr`~Arq&Eoc1A5U>M692}(^)>V%;dS|nFHLKD_AmObI*@9hjhvNmrFEtO!Nqb+{~wK|neQdMxM$Hk%LS;p1_Fp<(@c9C}29a~rlcYG|Ev-4Rq1ctZE_04EszI_LC?H+db@_`*5Zl5dsL?VY9>vrFU!AO^_vGhH{Yvi$XXf|%U@TqKS&>}FmKjh`CFb;}&&|kXfXzW)Gbjn<J5f7WDkLmM72lER+g1R=x_F|o=Va&1W?zC;~E0bi@<l`N*RZ$${pg8dp&l|~9Pd$L1l58O+*?KDHt8qR{@4_ZOQZVne<i$CzjM&#*-?g`9?sGSj(zoit+&c_dMaRu9wzKauQ_vqerMmMpw9e#7xRhW`Vj8$4#7bA>9@y!A6hvQ8IY#1E%{m7y^Ah+vr&Z?l?HvB%;JqGJ&dhlxU46vIz2D7&8s>L-Q_KM*9(@*9B~!A&=0dVrVbbpk<4^OpA7@%^&yDrW6u<-H^1=X|4jr@N`vQgXM{!{it;Q`7ameu~2^Wq~HQ9P64tkl-5ubh5U}=Xw>b^&-Q-}pO+$*}d;U;Us4KS_;DaG$_yMN=59)N(Xra%t7eB3ZQIY!a1C+`&BhPQfxUVD_Yj(YGp6v5Adms6Zfnp{+R%L`T_{s!{u$h9M)=Uf)*&Gn5PuPM!)kBcCahz3^Gw5*q|&s~CN%DJntf<)qDiAz@X1ri(M*sFma*1!)I!@=d5%tO~jb`hX~4}h(|J??>F+p=@RGVb9`@J2ph7>`nODZ{pQew+g?qv#*+oGgcHDA56iylI*M>&a?x5J)-@E2*{t)HS(?Mm-(>7eMjEFy>4XC?x3GMEUBk5}C5i+&A!F=tmMfFq!@h{6ao9lQ?P!sW)XFFm-N~@aP`Aq)pCCVBY?Krk?Vx;5aZ+QFhu?12viJL1%-d4l4w6U%mS*pd5wvs1XOTnA|=FKk3|xy|XQW74R>{FTk3S9jC#Js4M#OrH6bVc`-G<!M^1Fy%nf1_ikujey#4f45pb&8K+a7%3IQIa;;c1@mRPyFL5atqm^+rHvRfDhsn5}2Pk{*pW7PS09k<DS6r2PgO~qke}#DfxN^&>aZHl_3c>o0X~R_W*?`xv!AJ;DsBur-$ui&atroA+(IDUeP`c$IU>{wy?-^qRFH+T{jXQb?80K+d=d4$yC`RBkM*gw_&q`6F(@<5*XtSG()u1>i4<GKt&DP#GD(jS@=#C4C`3Jo-PiP6gvF|#RN>llt;a@XxBEJ|%s7q&|(DfsM2(~3kjrPtWxzbd^>UaueV(_jiwc-u1&^u78uFjn!uZ{l2`cAlKyJKMXZ6_+2-_!f+n#8_-UPu&g8K~s0L#~LtMy+asaj?z!%jF-nM=Piz65I-m9MDne)7H3(GufbZvMEyLs&{LW0XdcbG=Ac?QaqbU(qsmfqo}i-CBxF@aRz(GzdW@WHDv>s+4yQ>={cKdGV%XXo`)1w^6+;wE@@WFhpf@US0E!NvvR}23}7M__GEqT%8S5}?!c`Czwq7(9`(jl*91y+yR!v~JAGdePmB|%?b{a-Hpv1V1L<*p?`dix#EOw^ZVRugz>AWg?vzCxGUxvqrL-+SCuI_m38|8?98*cE&dQY4gg9FCNdAKkSPiOV)kl0~>k4K<Tf8~l#kZm%{EgV*+bw>l^F4f#=H$#{?$pO`$g^X&lgA+h6W&m~x}$ba#txrDwUC`kH6x!jvJmycx3JI{fyZ~kA?plyr{m+>uUOjvTmq131!chY52d@h4`QkP5qDLc1IgK%FX>sooG<m#_Q)6#Ay4qClVm1+FwZwdR<a14{*N3pwnkJMR%FR+<sv9EWeT&3LWab5O=CI@Jb9dHo-x$fLbSD5xsa#Ju`(WpyuZvGzZ{GR9k-vD_5zisM12E|W1V3Ls}+LxhL;P#Gcs#>%)%CvuTGJIY$_anB(UMi4B9vz@5QM=>$8%XLQQ<cL%ox&VB|~Ql>7b%IG}T*gxd&21taeok%(|v9P>D-V%MuLJQ+T&oF+-=664NHymh*;aRk8(;G)b2!0;a*_!P=#cv=uy8wuHs`0I8A7IuO8od`-`(j&D15$1m;7%tZE5RgU+h$5u2qQ4V^N==FAP|$N!?*WKsh<@0zdJA9XtrDVv?Vw+^Tyz~X8%+e4;(AXEtO?Y)1#|vbggq=yoh75Y56lm~b`~GJUVv~KxUSO#y7>$sS<>7DzZ@Qe0HtsyU6?7SeDKy;13ct}yB)g=m>QcXbgTVlScATv5JrR$GNF31I+TstgTRv(csVfRdF=CbCK-d&J7IEg`=v_T>q}g9y1=??&U5<C8+t18My-QR&cx#07+9WZZDwabd_(yYg&xg*HX6yALl}nIbQ=n@05@w6eF_<d8Y6Xil(&Z!7v3&rJ%6oI>5Zr3Dal~$Ub=2IYK(AldpoLUR;hYDZEt)RCMilsme^~`A%muYWeN<NdOB7g0p5uzPQInz6<bU=%(Ys(t=~5|XOs$Tr4$Z8$Rd04jC6B78Suy|^;$D&wcd>(A$n}39RQoI>Qz9hLJhS_sD)vDOhOo<aas#REWeqhHL6ogvVR@IhTmQ;@Sz9w>3*_UW+g-UDglQ8Z(hwC_yCE@QDHLvJLZIt7&v?9y5omhCq%`!Ab`7I-Y#7Sdf((MMsyuHQn?eWUrs5@M|Mdsjy!f0Kf+9L=kopQeX^T3$_{@wfmAuZ?@3XR#S7Q(QW~?qPnV&<Uup2#UlP+kKdHTwQ6T0_Ocl(HMeB$^mfNl9y4Fx$NK>GrsP%axRlq1KmEwwWGT|)HoXuH1-rMa%hdNfi!3*{0!&Jp{DPeILc;GFmAl!#zg^A~<-i`0`ffTwYf(>Jq64{3V?-HnO72b1|%_+QjCiaYxGr|g*`F0}G)VWLa3T4sc4@`Zt!OTU)VSs`XGF?Iu>t-1`HbNvrPDJwAF_L2t5oXr_L=oxsnJPr2xP{0(CWgpZOVu6#s@R1n!bWBpMs6L=1Ohxjn25O9|7hN3vRTVE-1+VNCp2r3E&@*4v$7i>0d&0@3$m2ttfRbGU8me{)MbZa0(k_km$#txSOq$1(SY1stv?{&JwPrQl+>Sqb>^xHSV0Qj3zQk|zK+L05hf?)5-(lG44oPHG>r?b=9zN7#)Y27w_@9kXzHxPDL)Dn$WD^44{73%`4^M<=`qYr)C7pJcxtl<AsTPj+dGN=ts3Qve`3gR>iF4z2*hDMfHr<Aq4a3^2;BP=w7_0qR&OyFL$tSQpdNy91EN91%rc1xwZ$S1y!-qjFGj6KQ7Jo-#54j;#AS}JTeW7@95sXkr7Cy^j$^UL8yBv4TkVT-P^tu5%>auCy<Nobv8nQ>cwiWr1ELg*l?M{r7P}h>lriC~U|fD-o=E}(RdeAe$Pe<y?v%HScjGf)&b~d<;lK_jI-CJtvPSV@>YNwSRTmW47|lxfvkT5+)cQ*u*3?@k6l!CX9Kg#!QSxVbhC=ycJZ8=~WR}EMh@w7;{_0Vph!2Kgv%`)T;C4&Zw^DyB8xONT7gV%#4uNY9%&RCm=DVEWA_RcN#lqBGQ<jlH8Y4)|-<fXSs=)Y^R)_}i6`|IgxHF%bKmke?&<O!CTr3WnX!=I3raQN$^z9D>f1Ds^hCx`MAh*fRZVcJd=mjXOo~Q5}RUsn9sT55zPXmZr7Lonn%qm!Sw~dR%Qjz1+cVTA9-0)$MVZ_+>`#Cv^;%3HNmoAIl$h4si>-)c_rJA}csBqa^Du;#@MQOQGmlc$UO;n6k-NrUji%bsc*vP!!;SrNeq|-)o9N48peXcioq~q2oe;$j)6Zl#>1)Rx*(Us@9I*VVrlXIj>t%{$KY<|#dP{lqJRY~Ox6LXkY5$^%SS1}F2=}|pCQ}Krqf~s>FPEO^mU!y45!;DI#=r9SO5oL3PHmUEpS|fntV4j%xf2(YiWXP`c`;_;Z5*=t@S(grbPV1ltJaT{0Byndol;{S)$I@wh3aFRRr6m|Tk+uA61znlBOM_g)JRQHEpad$^5%C$GHHFPiY@5;62b(bh>P#eioi|^~!qQsfA=tz1goJgH3(eOeph`6ml-SZEdC??xS1y(XbeF{B5=({Zn81mffIfO$D|;U{T|(AGxud%Qfby_49g};RbDu`AC?B@A6Zuu!CIudn^=(?}af=5J0Gv#bzE&r9Zn$mwJhvcK1__Q}<gbVgz^njRb1%d5IJc?L3>3YmA<um2H%awT9Wh|9GJ0DSJrXjI1l+zL;eiA5${*rj8S>TX8D?oN;pf9fS@}M8@~c{A0IR{&vhE4HE>Z>wlEdFKgQ3?=b9{Yf*2pDCZT_8J8--2zuPE);Bezr~b<O>Fw+)$HSUc7!FU#S$&eRfoYK#;^pVeMrQ`-wbDiPbl^2@~iHiM<75-IaaLryGRm|~wXC0-b{FuVwD77;;CjdWAbG<V57nwFhfKHB8V^tfoK&pM=GkHk?F>F<$3KRDWCA(qj^C)nGW!cG2oJ*Tr(ni)TCAsHEzf`xmxT~zhnBGXw0E&NyMZ%k9ZQ|Ghq4|&oKAqZ(WP8pNZe8VXQ<lx^THA^eGSd8=NWi0)@nMB2E<~@OPllgF3cx-2qjydXIm_sZ0MzhaK7w3m#!ISHeOrzxR;`2`8wyz@+3~ze{ZqQ9i1k={*;H@k6BDSjnO$F5MZEW5pPl^8xr%%?b?%^dH8mw!pt<2*KSvSxGrQ@-Z;m)Sq>j$&=bCpxv>>Tp?zLL6poF_9*g+c{O!F*BiK2dlEv0v7Y6UHAnlQ=8fnIG!2W%jArJL)*z?bNu1C;BfB@)vDj#hY%@yx`k)5Ii@*KujWcEff`snnrjc8^k$;`I!`A<J%`iH9#{n1{3sy$}-&Xtwi5AB~p2azvH;OAdsG@qC!%&fGlyR6_XS4I1bh)Z<YT>ki{JZjq$IJ6IPoLpHwvK97krqdLj>TJFe!`h{$9N8Jzb|tASiK5C%5&?J{CIYw-|yvkt<@0y=H{&<`8!-x#5gh)Vh3d3k^Cv4jZVI5;?UbPQYE7-?Y!@uOqoH8G^wB3^0j_DRQM`;h^uaT<Cl#2Q|es0m81x5;~~DNGQGgpWlq2BUY5YJezqYIFpi$BBj59OMxIZjh2p5dB^X>dl1%yrz-$?tnA=@u2yIjK$s3y%9Jh16&#N!aWxj!t#)!<Jw5+5VqPRY+SA)J}ZM+BtAFy06<>_vY|62@oGGt=jbe?!v2Ii*L_yHPL$!oGQbahN)Uw6BU=pj9yf#?vn}|ruQ|>AHnd-7q%y!zJKp$CR*Eobdksq)TB^|@@AO7g4O;jVAk&n@siG~FCvWiTzFnp|h;JQMiOXAmgmR8dSTRVRb5E)*rB>NLR6d8UyiVF$-;^?BJJ5Ls@U$JVKq(?CH1=e5e^21(o7QJ`<pBNEaJ;<0kqJ5(G|=>w0in|%4f^gxLR91w9AeKj?QihV1yhJi3Y-?=>9&K^qd!=5ozTT{wiMhtVS&QVxjrbAZXdwDCuT2N3$F+fZs~EkOQA{p(wMB!?)(#*-ix8WVf5aI(rFc`lfTkopN~QpHh@4rKO)2_^8Qy*PHb$0EmungkJpr80tY2OtYDx*{T9Kkx0Ni+^v*DMn6BuTsAsC;H;w?sJ^4y`ym0S@>Bx*c$w|`SP%->o;f-eNh0KzZs!NQ(1}O=?tsAntN?Vi$t^_-1GH7S+tV7gPGoRLIDA?sD;qD5nJ(E@Yl35%w<ha&^(jo0}Q5Fk?0_<9bMMf}}l6D=VqO9N=oQI7t7?U@*IfxAWU{;g?3MD8<Qdy(a;&0=DLK(i8&atr#o^H(6r6dZ$qhUIQ@+qWgsalfi3~t{syMP6dw~j$;BEisRfd3HP6p5%^1p^cR$b_(_4sm3mi=Ai+jg*!~CLX{IOL=8v2!sE1Pi%^NFkQI`3|Pci2IXnMBV|Y8&;K261m*275F3RBTeFm+Iid*fwSg~Sp<w&%5=G~X7wRnH4c%WziCu`LDy&fF)l5@yFQu+9>e|JSYLJVZ8%K#doF0y0ZkfT&S{pX#R$al@;2>80L8*5?k)fRWa}}_-8PsfuNTfZHJ(E+t6jMeXaf^4I_Jn0ntQ93fMcq&a-JXI1m#23Sy){}9tVh=^<ffV7fYz+lFm2WOYh`bg%u9>1?$m&J7pPZ~=~S0_=>zu9{klF=SZCtFlFiCONggwh&Ra{peXW5{CT0EA6O}@n5ks=Hq_Ny20=IF!AO<{vO9R<vT4viRIO>S)2P`v}Nr7bB@I&Hv*EZm{O{Rq5>RepwlIJkbxa%-vPUCr<XGL0SS+G)5Qa3Ue22FT%<KgIUN)K@>nJXG*Lt13Q$<OFeKwg121nHYRgqm7&RNv;>gzC~R$&Xtb{N)*<{MulMGp!NxPU9sD%xfP2itoIQN$EirsrT~L(x3N7F&fx}Nm5Bw(3$c=U}|odcXm^qpLA~xOXZ6d;j`}0E^(2IJPH6LmD1g+^n&0D%2JC%^cGOHvXH;WUU#bee(c~~a&LG?W#%|wPpBEWsc<HFgGJ6f0RHq#4c?*)<{dE-qnVQjr6LF5Xm;EAB$gZl{BNg5-kDyzo?9FpA5Vxlm8hZWpYxDl;C_RPmll6e!@_g(%jt#FKQa-8wzT#XJ9=-%Dy-iL5kOjojLy);*roW}12Aa=K)q0#u-oCuXt&r2Mq>O@YQaN$j`+Id!}p=2YJH#qCN0^>h%qB|2B=~T_LmlUuyk0TNH3k2qG|GOd@j{jnkKP?rXjY!@BV%wu6~OoIZ1sFVGhtQwr5}-L4idt-<Z>JVT0#kG9f1>`5$wQ7Vjd!q<IqM!ZUu6e42n2nD6oVSi+om9&b~%c=BF|NDUjm#L!#8t%5Ee{s=V$`_RTUCYu(+#eco``O4ilwjCu6h*-iuBVMRvnuq#+6jy#ptf;;z(UvmDwyOF_2;BctpG6r!@-H@oo;)1?VwK?03-PAEHZYGq1j%<O8*ew7rI{TjroZWX<fUj7bXc?uq{0m4pmAbL)M_H8m>KFuj+W3PC~mDe1PWnL{Gn{^gDn-W!L&DR#3WxgSLuPy&JJ?Z6F}jip3UExjW1_xEy4q&FvIwaU<%;i<4k>^Rq=5u1s<;jmq7Ed;KuM)g5x-+(!)%W`}urN3*;?%lAQu^sUR~_|8FWjw!HUOzgxBKd-O4@VGb0F_MtSC2ySIa!UJt_83uWEmPOApW`goo@-x?U1Wr{>)kNp&<qXdYpot12JaV!Sya_X7Jk~I0SEk0~ekyXV%jVYPXr7w6kk&zJ9U`Sx45Jh~wQgbc+JM=wP}%JE*Chqd%7cfzaM$NE4JO2RGYnGv`vwz2QUgxV1`_~5W@l@|^YNenm!>7_GI)B)MCew5N;XG+i4|)N9}wS&P=dWhHjK#{=b5L7(~dYdbvkw~Uu*1Ap_!B#*V`FA2~@RUUVf!^SUDa@BwKZZSUo)yy{AR~8m0j@wHC2haW3)P&A84m5$aD1>89x4ZLr}!zi7Pq8eAt4Fr;pWl`g=9dzApf22HYb_Zx<3258st&ODF6$Zoz?$;6uZK_fh*Nfes~k`5c1nNGL8@phD<<>!tLp#=v~<A-Yo*CjwPQ)daaH=BftlTu#5ND?{@dxt|9|G?1yqwr`Suz>$&@(e|iXsx<3vhHgQ4rSq(253zs2dRU++~;-1>XeDkn3BuC^e#b~2e|lm44gm>t(6P+S>MVR1miuFo<adPaJ|CxVzQFD>_PxgRe=(+&7uN9FJTZZOzrufSkm3K8?)3|2kKe0?%0d`dgw*g;-NPSZdGuL6NYlSQ~NQ1>b?WFk{%cG%1X%P+c-RFLZcA+6|yW&y6YQS6u|Xu+rV+8Y(|}k;r=d9+(bo#Q&LI#ieGn@vd%<MT+KnMPZrXqWfAwAp*#}TQ)e{Oa`*_m?m*L4>h~V#&C-?0-8?uHV*(}G{_`OXsOSbJAv4IggK6j62WP%MOfeVci^{%-JWoM7^n0HeS|RMzsnOOa@pQ!8k>ne5OXN7v(&oLBkp2(ea0PbC6Wk7nOFMl6x&-9doinfJ)@nz1RJ=b1%JgWz+(Ky%mEd2Phng%sm3q~hge*LsK`&jsdJNx-4BT@XO*25d)e9ylUISUeVU5{N4p`_Rhq$Wgq#{j6GG$^ywQleM57MMadLE(F>HjJzIRmWa7+<1!4f-DuqraT%#1wi0#1)`yD#`AXu|&5NQt;77T8|R-8D~R0KI?6!h_=XPU}(4W!n4UZ8Qf$)M?44Hp2Z_R=C&)6Q7!>R7s>K1b*4Y;jS-~vnjooX{?tv!LDW3#ca#1#3&!TaMT4}`V|e>pMZc)KZApe&{}(Ia4iPmz;>5pL=|fbZ2I?c@p{WYAiW@|s#=^+y<!{tYZG0u+ZjE~4Rk-mIvbL<i&4{sPTv1GBIW{5D6bJ=4@TUCJrB7=|2?$EMd!TG3m8sWn-`seWd>gFTw+ZVKRh%hQi*j%usJ8V1(V|HD*R&S!+(&K^vq1zIa9pWbLIJjL!(>Jv5|H-}nf$bNKfh&3!k--oR|`fKW@rD$Sc{L~X0`258P9gItL|P6m+r|n4I-paXHdUNXiG+6Xs(GAS$s4xLcxGxhtz$Ek0MP^Eus*Id2TmGIpu%cQve`^j%@+iJpT1TA1Bk@w{{MkqN9VcQR1<#A^TsMC^e8s>G`gNByqf8_Bqj}d8;fHaj0S%-hb3M6OMId7u%oPpm&Bd*uZC{ouf5{Y2$AC>DQ~Z((McSM_w>!8JA#eHutX<^*nMfK@J2R7n!(FD8C?qnjvd#ho>D~d7v}P@9M}RWA+O&HAppqkUtf_fw)CU;%^U;IXFXWHJMBOlO9#i>G==axtzX23|ih9Mx&wcwgPJSuf32gJhuY`Ff1%rGl=MU$wlhVAgB^Vh0re_ftF~d>uT9lU3S#$xPk12^gd!;?79526kt40e+kMe(=L%Uoyt)sn760|x;Qw=j@y^AVfYxlMch_F$Pw!bpxM@(l^9fz1qCOdkn-#7!clw=Yurkh!Y8*vJFvR&`i!i{%C3MQlm8X|teK$k@Vr^W@jr4)U0ED_lrEzCLndD9*kuYwT_V7Wuth_0^ik@sB-iB@V(8&PBhomARv8$8hV<3%NCraaCt^rUrA!=7HGHc$=)zW&1epx}*e9yttZ8wQZ8tS(h?u6l1~>;J2zMfJo?UJ2Yollk_fP8Cq|3wB|8llrqc9=6O4Es-^#Y@O7zq_XcAlAJOv|a%$lbfpe|F<g%SHz$cQQl*w2xDQrQ64E3lBU$fEd`j_AE)51xC~i01j4@D7)cjPYkj)&1BM27;)Em_!s2`y1QtCcAGFs%Q$#v#6@w(eCPFK5wLJV>5o8g82qbeZJj!@6FbwXEQ4;Q3gjPEpHl|LfAFy(r_@Nan1CBA{W3<QGrgC9B_n0h#TtF&Ev1;x*?4pWYkO8-7I>>91Wng}31?zP$7JaDh0&TpQ!7<ZafH`4zmyq+V(DIO4c>T>re7wjg<*D(MJ1Za^QJwTAadOlv4aUspy;R+XUKgKrYk@4i8M;RLW@*sm2j99Z+MMBtz`9;pm7^b<ttH3o;4~ViPqD8rjV*hW@jvV+KDFr{Y3LF6_trfu!Itcq*KlduE12NVtig$0|dv|Ago|@M21T=zoLF)D7j2VtapD~6sDX5$8K`eL<)?&X7D`ij{&!UiP$H>JcSbATx}S8GTg)~IiN*x2PC6fiYd$%D6r_mAz9YLW9B^k=xSJquC{FjgO>+os3NJY*A?V{B|z9Uog2$?(^~*^S!+TJfW|?cideZ;6yMwUk8#0S-bB3>Cu4S#Zl-WAPUVEjin*!TT!j|H6TPyZqY@?<jOBO%(|4luAAiLTn*^wjbGS9C2=TZHJ<7vBR=9Uzfja52d#ZN1exjO4H$b$2y`od7RXNGr1=JR-%pun6e@n2rj!US}oNxZ(D}<yZF$1#{)y!S~h3%H}1m>eSF4XKpE#o>xV3R?CU??s&zD<z;#tDd*Thl2Sb~X!w8lxBy=_Dhem)dSJ8AJLHltM(-%Pw)CE@+aJc4UlkTjv1BDa%Cc*Cb-JWXRNEC1g_Cf-^I5{&OzXyoSaT#rzL@30v-*IE%b@%XD?n#ElTJB`S!@-=0OqrChEyr(C}ZXE5vobF&Wuz9|V*AM{im1fiv{eKLEj&My=8`|u%_4D$r-72!%bxK$Ptp=-^XYCoG4w(|0H85xHb3Dlh;+sQWgD&w<o=<3P*J76Q%x?L|j^i=R#FJ<3F&b{z*cRyre?#u>Z?FocLa;sUOPT+r<%_4nJfUP8<fTGtO?QFX@QNnJzolNPc1rkIj9*&@B|6HatK^H7EwL_csVq6@26ORnqRRL@E{43DBBnWvFj#`cawj$59q184dGO}ld#o~)}!DXK=iV6{V%9Jvx!L-enoyeXf?cX`0`(z$<4@zs!?p%}v#Dxd{u=?5V3dz&;3E`$_J-J*j>)_~`*<lXJQZcaz{<Jy7_mt>87=$)AMtvOpnb>pbn^{Bk0tP1<V3q}L1hH6g3XlL_>-WvVC;hR|a?m&&gVNx=FkytU7$6^C9Dr%L878Xh#bBO4)&=c0M!*j%CM&RZO*@}vKrsW%Q~o;-F{Y3?#n~ilv%F}HSPLGrNuI$)0xEd0>ZxAdx%IJ<$b7bsbvDa^hnCvbBO)XD_$Y<w=yNKkB%V5HVWl&JL1Rf+-;D#OnpFi0_J)3LGx^PaZzZ}!bl##J`XGum1Ebb@uzke!t)y_+HD4|AAU4O?4fU}UISEAQ))b2S3-!m_7~sx`rGGS8qjL`nUm&0TFL>{}Ir>Px0*y(?B2W*D8DQb4cE@tbj%dL$7|VH!f#+GL==i1@i%WKez!f-4);YLC=Aw46%IG?YjoEpm<D<P4!h1p*{iC3h05<V#kIzX{W_U$cBIAyRO?8b1HDKT!qDH}&iMSl^VZ)2jhoItJOQwr0FdnS9Vych{*hgD60G&Gwj|(fNnYsvoHWF1CJ16=sfN?V26Ni9LY(}z*dV{~=(VmS?*r*?@B1&}C)Vzh=v*mM$&b}u?!&5@RSa{W$A}eKQxxVnMYIIzQ3XofHipwWdWcXnBhVfd(RmI4*T}d0Ceq%7e*odkoklj}G#Dv6JRXc`54x4qv;anhKtXW?9^$DMkAlE$d8;`7;!sOunr9wq?aS`mjw<Mz_{_7(VI{YNTm%$C7)O=A!fm|gEQ*$8-nIo@lW;<!~h)NiwTGi3}et}9vRP>XaYIUY;wrr{!*&#eX^)(a44eVK?<rv4R4Ylm$NXS+m#m<d*<<&-;7@o@!(_sg?_#9R7i)<oA*fpT&60`N^r5&UP67Xh<j|(Qq%AJ{bKb~2twxS%vf<eel)6W^p8I}K(2zH}OZ#iFKg$oipg0$iLI+{n~j4q%eEN1&AI&K4h7y)m>9C_Io0+brPI)njzbs}3MTsWkHl!B=zhSCkyk#p(-KWGzO7?7g>C9}s42v_MjGRYt&5rF|m$Bd=}X*2`tPsu**`?n$1+itMNkMRyLmiSokq16?Qj>Po+M7C;PHm5w*Vs=DHP`nv#RS&308FFCicfYc1ag}t)C!064IL|Z<j;zsEJ?M>OR-jt%cM9Xs0%k3I=22<^A|=(`j`*TKzVWmx^6Bs=j}18p1<D|7h6}|r%xej8Qsn3K0__1lQ4)L)+c5|?1kHBv-V^<jiWj@d_Q6Mi6}A+y<8jxc$8;LKcOZ$3{tNY7CxSi+@^g&o;ogyrb1N^qRxrP00CKLy`PLTx38&CrA&<aqt(5P>Wy8Y$D1YaoP1*?sU#(Yw6Ay1B&FfPry`?8^lwrzY!WO#$$=ZP$8S#q+2UVl3<dm(O{@V6?aG)39Wv4l}xL*<LFO@WPH8#Ulyp098?yYeY34>r=9!D*Mzr}e<a+jk2FjTngn+?iHB4H-*9|kFsLKe?blN;DM@;ES7&?G9S(t0;?NSP8_tbvtc>;&!f&!DN9*certLarPXs5a%!^%^>|o8CJG&b2tz<%p}X$nR=$qcFOctRQ?VzsH%AE-{M+wSE-x*npyNEw<h~b!CD99!{Xk8?F4XHrlFqy<@WpqOgLK=*QUZVR1B~TG2oZ=BK9({wDqg7k`|)$bLSU@Zrz_$zH7VR)#19g9QGGBN^#5@T7o)PxwAID!yo)pLBhf^3Pj@{^OSE0h~^02$|N!z==Afe?=65bQ-EhEmf=PWS0^@YZg4toF#&x<1^4lb+BUuQyW33MVZ2&eiKMMfC*S<kJjO7S#L1Ch0CaF*()DpB{sL=&*vm17r9VVN_TjE&deS1tvYKJrk9gOFcbHSQj<X@_eYEup;&X18tuD`DP#olpL0ZhT|w!aT#88xRqYxcla^RHFKST9J3^SUT`?q-dSh)sO5J0O#zd1p<=^r*#A>obUMo>1<z=5MqN!T!I+Tb!3(v7e5{xoiT14W0N-4bbo`8rO4G1V}$!og3W>rq$Vic^pL5UVEC^=hf0|B2<Ji>vb1%lRP((85G-jAg88#{^xq%SBctWdpsNE8I0T(O5BtllxT%E5aUplzAf5PiH;jD<>KDz%ryEe@#!Lh|H<lplfZb%XFJlbbn$-X+M!lmNCI?aQwVPUl=Nc!~P-c`EMnzs$AgCoc@GFq@msAOxN{6ahN;S1Fn?J0bvqMWR0)MhwFMLRD+kNSvOT^v4RDp$<Ty@-tK6)|z3&jR1C*tt<H!(k5VBm&k>?*(euHE<eFwMo=o+ylYfV^iFlSuU~JpK@2;gf;BGMb`7}gHcl8+W@C+(lJ4E&nv+~B8*7?K&`su9+$yVTQi`xgy;)Zl(zeQIkD4nh&mDs7$nFHadw=IeJ3;)GN83<6x8H?i$PvZVcYY9`<zW*c4?Aa*a@F1G@t2M}0EO&f33{ScjLT1fGHA_+DifJ@cK~7AanI`)OEDyCR_ncVsN)p3zz$4pptW>zA-hav3X316x{K+MGIQ0V%GDgiR5MuMDJ|bYVK;D@*DrA;9sIP;_04;mP(uxP{LD8JG@Z7N7>5`kndH#hK3-MGqwgv~`SGCkb!Q>G6ETS<)mMq0DDWy|>Er#giYBEI=|e;&TDW`ovbKaLnNUusH7LYK14W^ff?d$xLnL}eE}Dy1<>`HSuJhnTc7u0LX1|G&Uyf>Z`)TL-1gE##mc9AyiT<Xo`pv?*9B_nWy#dy8T~a)b<+!JczJL&~GSU^}LrOCaBo#`&9Sp?ecEg+&<1cEImmjCspfHhD{OqxccZ%<XixP%OZ;WBm(GdFi60gy~`21)Ym0#5Njh!OzFb0TM$4ayT?i{G=rQaruE>jf?{VaLL2&+)cV47J()Z4h)Nbw+|>0kXGt@ekG-PZ>VQiR%liaab^RPk=Sp8DT~lcRs|0Vf-E>}W&Hm@Rd|5r3iH@VnoAIU~C+nsIX>DuAggJrqEVJX4x2p1kB!&Bm^qL)cJO{F8q{|D`0<l#&5_Dd}LVvi4ezYa<CE>@C19Nw{dVFm24x2F7_U`CSOmwAGRZ3N9DV2M;LF`koup`;3h7j+qH#6XO3-3fs0T>4?}kG0A!4kabF9q{K#le@Vc7ItBQY(0J6pq>FKllS3iUafYmNry1(bNWqjIy^(CgbdSllSx6a`v<F5hZzxwn_nKH(dQmGm@2C!P34ljm@|mtb<=O;5apETIxFl&{=e;zY>R%Vs3eFi8x^j*ZS576o53q)aWENDpPm68c9(FYe0oEq4yLM_zWQFj$?Lq6{EuT|5OSu1Y6`;5AkhJ$UP0X~!fY0rsRm>FHad1c{M9rF&(^vr{G#S|eGsr{&kWkG83x;8M+C~<k9}yby(kX~|=cf4;Vt0VqWx_&e^f=v~#P_}D3-tK1-tjn3^Pv-GS6rN)4#F1rtq{cVzdyL76Yqf)eipz7Ar>X!<LN1#L9nVm!>x>u7&IJsGBEvEn}3NB>!#%@kP;lmSiH)*3G(WWk6YGt*uwMYfR|oYj0q1}NX;TjD<?0Y)uY{1oASBkE*=s(LAh45iDa{#AYOf`>SyyOKw_MffG;8%F(;(v#M3xW)I~h`cUezJ-wq#BC+mEzr+7XIx{$BbH?f}~v%*0ZsXjl9L%1Z&+(pXFVT1ue?`{Wc71KFOiLXWPKh}&GJ!#%M^JHzo$;sc%h&hl*>9^oKhCZ4Ra}guS`HYy;BjC80@BN)>L%hY;8K}~@xuCGl)xC0<-cVKilxEP<H^ywp!mcA^kwKsw?UZ`_UEDj8uZcCpRyfhOhEv4W8c@`%xm~_B@K#Z0@tU^wGmCoiIv;FYSW0jw42{lSzD8wL@wOyHUG9X;p%rx%6uvF<>{p)M?O?_^cyJnj5pFHju{t@J%BqxSpc6MQh~ew2-9q*mI)TL$N})XgB#kI@$v2}nMS{jNRLGja;3+^{km}#VzKR?DS|yNI$@!0;9Ob!}5hYF&ETz>1uOikZ*S_79TS*I~4*~mCG!^#S^aB8>Y~;O{%Fkc#o5CjxOf*J-a1i1nj*E~VmRX;{%=>*5m$bsj+w&9wnx`1YwN0qd(w;FI!1cl`K)}xgk!5+6blfb}f(k+U=umlww@)9CE;?i<mS%Wd<Cj4R4HtDo>Q*=!(n;E;VXU~J7Z({sW+Z6tE6WUdeAeZu^l)^Ymc_K>smZt$kDHy7KdgB79kLz2I>{Ui%UOLB)yQ%m`p184R{rWN11@qd-&|3n<LN*6!sY6u(*WCe>)Si*s=kvNJ|)`v%|O~!EXb*x`QXA}^p)!i;$PLQchK`ZRUBtb(qz{jX@vOe!#F4YJ(7CNq8?}m^K2kT-HNaX=aISsNe}Bnodk)uB;~%5P-CQG|JG`b-D)LKfcr|{FX^}3{W6}>^wwaL24t|@lonq+l?e|Y0Zl3{M9Dq2dRIf=`h=17EC`xKF6RfIY_4vj6-<EK38_Iuzai7*Y~vkk*ZR8PX|x)))GW7h0}ViXYOj9H|G#-DeqZMR>QOquUT}Dp&aZ5XRudo$O2pdRyNI0hxsCg1XER_;!2iT$c@u7j+rzxECw);%fDTfFz5K15{V%Mz)OjT6wubJFFsS-`*ok<*>uy#@Uygf=ZJG=z6O~YQBkLhlO9OP%G_~t~d<=>DUZSdpPB3V1u3htr39zfDtHR=~F1D;h*#lhe2%}60ZYv^%G1x;xuBj`&SmUbc-1EJ%8as&}nOk*yD|$0%t<pth6*WjhGk}GHzRs3z0f*2S_nc`Xy0oY!s4{d479$d18okFtbYd%^e*!X|o<B`QN?VAlIP#9_S@{nf(0A283kZIrtpwODy!C2a@WX!j#FxlepkEqfdKRCGdr_>g{))&<0Y}N`Xg^?#ykS0zkofGE)5^;%(NM;<H#D3VJ}{2&Ll}xrvLSov3%13eXpK#mcg#@Y5IK7qoEu&yvE@Vvn)ez$OAzkhfz+B#KMHAy+R5X}?mFz-0C$S-_CdBM8}gB`+P2~^bV>TQ*I#XbnN`WRd~8ozy=Oxp(;R5@h}qGC)=fTpW<cS026;pK9mF^=?%RRkyUTZ$%}?n`qBC_9819H7#RJT3aCjmF;A_(ZpSxFd4f8&wg-ENA`DRvJ?LOyYp}h6u;>(~EJ_vtF3CTZV!H^k6uy_~gRLzeK9m;;d7+4#5jpD6AhFJw|CU8<FzWFd=t$jjjh}qLU+|bzdCvt0nR`GYO7s`Bk?;#q{xCsuKQ7N3$xZH9C+O=DD<JL*$I}z&{+Ur8$4cdm*x~EODNEE)_B=yDQ1MG|{1aK!O3fLOlj3M&$Dt?wyt3X)#c6_xHdG70Rs`r@)yFy!XTJMm7#@|a5lL5pm%t*Nuv$J3=9KHitn1nqLsB&~PJY_3GH6I+ag6^NdFp()1a&7MHl?KI${ZzVKJ4{}fX25zukkQv@H%bZg0(35Wl&49Y-jf$lEv{)d=-8v*dgXrMXO(pmoTiD{(!2(VA4xfUJs@g0S^|BF@xg-Lnn34LJ_nR?dN+L>1=}cJZV`tx%^NsobB@R1_4vY9*Qs|X&<DZx8HO8sM^O5>q9=#4`_vJ038WZ-cBcZKc-e=BAxI`z2RaDo9}vhd90Ty;Fk@CENK=JOf|DZIXOw>2PO8Gu*ikYQ5H}B0U5q`T-DMb$;Uq27A;+Uf&@*2)#jpE~pJx-h3D$?e^N&WYJL<6mI5^inRaJ8!>qj1i-@3Ho(ytWPU}aqs&E2y7*+BxTZx`9tj=ROFMWJ(K=U|7zio6AOc*+=c)LxUH>rGw)Q{2mC_<iEL`)0r+yD;^klFm#!8A?WejJ(kZ$9}WYR8$|1U7pPlwo6N?ZX)8Jum}p6(3Yi%iXr`$dTf;-_sS6dSahr!JmQJ8MXI}q8N<U03#qcGlUQe5!Auk!RULFnEN=xkY)L0M6Jrzg6M`-lQ+Tt{r}52Od`3+U=&&1lgTch~omTV4OjGqf$V!=AHqhE>)f>GtTkBdtmEQQJ^(nbSiHn%idvS~oBAX`aY0l8z=cXTINFT%GxkxQSiF7GVbjSPbG+=9aP(h5^4K&D&HDa!nenQGemRa$h?&@jdIWzvl((y_ek00$G`1O1(F+t<QvtxzWNyNnc6A^ONNRVoD=6Ze;W)z~_f2OHjRruVR4y{?41?=3iVg0cNH(rdV0cqd@I)m-MFe>g}FhC0?+)%wDCWP-5!%)tOKn(%-df+83P2Ly`dw3e^<DbH5Va6|8Zg{RU$QNQ&brk}?Ny*>t=1AoOp@uktq|#$+zmP5~vIho~;S(m>ZPW&d;2g(kG<cP(YtvXmRNI22aBMkceJ}l19(r~Aa`oLYG~tPWq@R}tjrAkM@5%MTAtru{_WR**2p|Fq?TZmWBdS%e%2DrNh)ACx`Kr<=HebcX>s^XnQAuT|)WRPSJX}#WqtBJV!<?O922_200qC~?&;j_B-rnD`mTqm|`M0DfNkjNTpy>ce`l^C}Sf#jbXLBN@5cG*PK+EhII6P;#TF*VHegQeaS9lD2JI^^_yj)X9WY5VV7nCxXKk>^0XcjddIP3>K+S)7#H!P(bkX+s7CdKfQZtPb-usF-K`^*Y+PTl~_Uko=rlGV{sfr`n%MD-`pdOwO}d!gdZo$M1J<v~D7!x!$)33Q>*(}~vzlNm8_cnjs(11$A#FqcltyQqcG5w&_Vx&FSRZF-~3!8vO*f`4BJTyhTs{1f%9k-W_zv|ENRU2A%?RB2RJ^OWJ~cRgP;>naMX{a5cTD<SHW1!Y+*5jrJbZF($%f!#O71x{<I#3hO}MXVYOu2R=Ill2t8=Jty?*urn9(z{TwLa2p|)p9_k%Z*3-p741IO`?p)wc$S#+a;lt8#jb6Oh!S|SkXSPGc_NvKCH1VcxGI=V#AxTiIy?_VpJ*jRx+x_iSj(=A%2j%ze6fY1*~R2W!$Oeq+#`-?VFCSF#X)I_r0cwX*0z50h?TzxAYfv02T#QapKD-a~cyvy-)AY%KTcQY3I&M0+Q0iT;I4xO;pE!mqMkVZ698>Hb<pdi3K-k-9Nvre}-TC+j!-P1Qs7fIN66@%3!ZB3c3DnJaU>*+NU@6MoJddU*>xcun?PL^nIFx?Em=3j3g?Dhtfa2!NZktzEok}jbnosf=Zy=B|&647fe$9h=|dd|Hd`_OCw;imEp`z7PYB4T9*X-&xk=_sRs7i4%vMirCRtM;$aAb>eWQsh}u4%R>;zY7}QHe<TS4B0~cvf_G}A{ihfk27?OV_7sQIg2E!g8lAX!v*Utm_4a6MJh{LpUU!>M6<;yfQB>_)kYWzc`B%JjHVj#7+VfYyJ?WEu9@1Q|AGl7Iz41=OcXeiSZdVZOZT&yTZj7HxL1{`T)rN$+B%Zr24gC)wNtXbTqXF7*>D~ehWv<T???dNWBG6)oN$5VBzZ6fZdrjbwmwclxuVSDnR-9u7;Z6PzK7+mg@T{D0U#wC--1P>C|fWiXu<Dar$bc6h*hky$@`&^-0f*%{n<oe`S2G*zseFmcrS4mH1@f!{>02%ap6jfPcl}<nB_*85aXz5X6b9JOFg=D~Lz;pxMX_K*ACAlLJQ>*bfFkD!rIT82%M57hjv~e!14xbtM)M9;sgZA9r(29M!>QjWpd|xjvEnJ_<03K}GQq}Y?!?}SYlAK^^Zgr?sRnkywl~V--1k{`ATS<8?TiGZ!^U0;8{}Ous<!$B<DWXzNH!h=dpuHi9E#ev5bEuK?*K=&l<KC^xxlJhB*s0F;YL)kwxh;Y=Pjg}Ihe}mc=kUZ#m(00+G7~MBf@xmF|4k!Kdl?meq}Lyl_p6f^KV5;YTNN_1(|(y=ca0#8quK+aSoq2D1(2WcpU3rDu&--$#83}n367ldTV5O=&wC&8Hd@I}57=a#MAyt7nvQ*~sUAq0V}(3i(ph9>$+09)z~}L(@p^-vtl$lK*N|Dx{hQv5EVu1=G~pnP0|tq2DNWbhWO(=m>3w;buubWFpd94r<s)9yj*g(@+65c;Yx9`DGs!{YsYqZ+%RpEMI}a|-qdq~`h6hFmAU|i+4UD6inM)<Cpxng{Ar^0!ytAqVRB>9j^TJwgw#!&!C`uqi(AK88-;JPilqeR>F!+o(ln^!;fG!n>WTiv*N8#VEGn*_`CeM%7!-=a`NMm?bQKmma{tj{PJ;254=!%x+F|5904<`lSXmupBq!V88gF4X-)>THQv<M8@+&#MQT8LNRc?R%Xk=WWQ1fe!{eI{&6JoZuiKliq59^49c$U2aH)u&rq>B!&t;Ur=_vBmm(<Gqd&Zev^D=!M<EjGoO>czyu6T|t-lve=9k_FXGEDKMNk8J^2a+Qoix2U=UvajRI(J!?jR6T=NH-L3}?5v0D_sTo`?w@=O9e)mB?U|GbvOf-T%Vio7XgvTHx9tAn-@GG$gZkgw78Jv;jN+kJ|c)$aR5dc$aSdUbtl4P>H@pA+8P*9G&8tFJ)lugtRSO)>f1m3ri(?pi<pQowQ!a92Ku=_)_LD{hWnp44Vk_PI>(lfcQ=O00lPfn%Kd=OGT8t=9<nIrzu=~)Dcf@CUvSlQ^+Yd9?6<yp%_Yw_&&QN|1&+l=GYB-j(^qAgI_fA&x8>|Y=(6p0B`{*&s-AO!)0PH@yiUX1jOA9%AA&_SX5OIIM8QH$FQGUFhQ5+q5CsH{;7OK)es6}@=ga%Q|qcB#vCuR5*FDT!-=%3R{XZ?q}ih)O8+K#T@0mUJ-^@%00oX(U_KHZ~&P6LSF48?WDGDUrR~#(>SmwG}=|wb->oQ;ZjbmL8r|j@3~0(XmG}9gpgODo0X2h&FBpp+SaYnpD{T1G>q`(WD56|0~_lGDH7sh#}CBPyD_-b5KYOqXfci!9T`%vig?0$-q2?v05mXGZck9H=XQ})q_vdRJBEKn@YmFy5a@+#R>xfSQZUOJ)=>@-BxpTf5GlX6emfU0m!5GKzdWH_#a4{`bJvFtLT%{<kr&^Gj87E(A6FJxV3XzUi?|`3^(3aA!^pbd^+ND1f1Bh&C79vf+AD7>!_ktP#a2n-F<?#^>m(|x%;dCj5l<c%x^wHjQyiRaP*y3>DwJcRllT%-MxLK3!=xK+2SDH8e+-UDLT-X{({S3l7Ok=G!;@_t3ZZ0t1A-dBl4@;P!Te|Q2!+GFe#A;Ud0s8KvW=-=p!bFQ+UKn1dipb(QcSiwxv?>UqEJ}JCv9j9NRt#gsPz+!JL`0_pdUH_W4Np?b*N+U@WS>!EJo1huVww6h|2_1;N#2%UjX#3KssKL-+<NvJF#-Wx#XECR;jeZZ*SBqo3Sm?FI)7VfWu$@*jbVt9upx@V^H3Y~a8%#!7sRpRN<AW6UK|-)9bEo7I*}pRvzYK7{c=RM<p1r4HLi?{Q5J(966-*}yC^s@`FF0G~<WbiX!FMEbztF4l_q$&6x-H>m1dM#*I4ryD2tHLP{mS@XI$eETeqtYOp?i)O}(j?bEw@2O18*#K<I{>Eg?9rim|Gb5zXc~xhD2#>>{346(*Hs&M_wc#_qP?ePd`&m@n>rFdeR2;>+I0>a#J$Vrz<9!Q=>fFv8eMRxWV{<<P0IvnB*jCb*IIl5{AO#+0?oAW5@P>#`%6{JKbA_8wE>J}X*P{{C-*Es6W+zSzj23|GHMk{hFISt92W5~pjy(>Wv5W52+b8SHmV5mZpGWKA$0tAM&N86^Fj0e2rnY4zSOf&wI%8Q?&e3#Z<jGUN*QR!HCuHNR&j`1ONFa!yfbUw1*hxo0PvmUaf!Q!mR=DU4lQo#i_J_b^!{k=#{==H7lwDUk)KxbTv&n02-$v2E?98eWnntlJ<XCCcxzMoD=~0<AE4^tf^65#{l3r+P9Pk`<C<UzL20J&ZQsLrudmtb$BtIsVVm9QzHOm@neC)QEd^PM6fm>6=CyAD{ro`j7eB#M8sOAzr$0c0VvTxlKg&AKmEwo9dC;Efra|7x3yditM3~EGWNa)+gOI@(Z&qHE^LV10W>B%+ab5zo+Rppm>Yrt%T9EzU<HdecjZ?ed}OF8@cD^fx+O2aIp(M2UWkrx_;Wk<ruDuLj7*hn~@b*;O?9B3k0AT6rT03qhwL0Zd^v^;i?hH?-Kr~t#RcsE%P@WSAJOy7n)U793dC<8<o38;vK+7q;*txkAr^8h`r29l!@eMc}}p!$!J|JC2^;j>w}g)mJZL@jfy3{N5I&GIZv@%(9HP^n+~_@F`r;?J*OoQY*%a+iGZyw8vQWNp!<24sixSQTB%pPjM|yR_mfx_=T?3ccY{q4?mYP-~&e<c`u2gaiSSr_ZD=o!s%3WRNEmq8nq==|NVSE-v>f0R;db3h2T4(@>25lmb<gugwtKS_@g0B}IBiO>>t@D+8g|e9hURcA2LaMruDyq1~D!7OZ23O=6H|)?@J~1}g3^Q2*mSbe~XmU~nhiQ~k3FhxAF0+$n@c1Vl6@N^MjLU!!+3RRHeIPfB}HSH++k`J|C@Kx`d*&BM9}H1+@Fuy{+19j=AFY!}6Ou(_;fMR&5cppM>*hZr?)!q5&r2@@y;qB~t4>fySgFwpmpB;WiH)09%-X|S6Qc&Af~smp;xPdIUFK(RZ{Koo#*7*Djh7;o4>m!}XVqc7<$VA;Z>RxH%Rbv2$e_zoGn2*L7v;3O#3J0s&|y5*h*3KE{A|GDp8dZkli4~XXDPAGtE3LKxBS9PG07OFePE|s-zFz`&36+0T1Mg*9<DuATCW5;rE)-m+y6sk+!IN}kb{<h1O0XDtSA>&4Hu1{siNt)^Jus|&YVw$@K%_hR#P6X4S?-0T)E^{9RW`{eLUNe<E+4Mc6HH}0a$Km*>28SM}56&Kwz0zeVfMAiN-LYqdiJ4RO<dx=NH)M~P5_)LzV6f3scj&p8P~#R5z~Mvap$wF~Y%tyHQ-th1;ns3Q&DBX>66Xbk8E2yNt{&|v)$4LhbF-BWDt?(JVMKed2Nj~M2KfGy^yIq94Kh_?I5;d40u-26L5xdQnJ=EejC<~6(BbzkbAnL*-$bFt(-Fa(WGjD0ef0aZMPud86{Nb95ztxA|GS|sny9*bPiQjF`Q!^om-fA^Z+@Numvt-<W$=eAY&R=XHeqqFB|XKpfdhYWdnwYm>hNlOn9^TdSmV{zuNJ&i_5+boZjEW!-jGcZuvlj%RG4D4VphyAV!=Pg$_$zB&4Gvso#QNp`5Bb02A+4M1lMqJO;D!B5O6nBT2f*dq2<_VyJs|=_1%)VfflU5IT<xL<sqpmyq`!mQ$-MSV^`|>(OO5-Kh;=cxSVEk<c<INRGaE=%o=&$9OpuGn+S^VP1C4U*Tb2ez`EER(GEx)JA%dP^9md68IoO-m+F}0j++7@sQ%*cs6{`{5SNp8hA21zv#0dkMB*$l+fY3ob9wXN#5G+C%_jh#F!i6hv0=nw-ddal{RP-q^e0o)?KcvgN?L1V#j_MWqNy#%{?zHKK>k))i9*x85tREiTfY8EJVG?jsg&3Zen@{g)rV}4E2jqR^$aypMm1BKFmmRqr?ZfHJL=3}q)zkGWJXl!VrLR3%VO6GCWl`a@GS5>np{QuNeqfn_&Q)Gs&nLpo^Xsz@)hA~sMIC|hm=<ITio#2LRjbn_^MqveQM+p7Y-07>rvcZ@t<F#7?tx_WUg%?JFWE=|0$kC_P1B#5MeUmjnE~zsfnKR1zqvXl!{eUofc=lmKD>-dRW$6iIS_}ktevIrEByGOu|?&k+6s}ggbJgXUQSJiN~W>!UhHf^sbq#L6qr_{0FqNzOG`h%p^EsT)`B0C6l~50(vnMfEy5cMW2s@fn*ZI_7f{<K0r1jFMwQQ6D(MVxqIc}%;TsmDGCuj!jY4$2ZAu}(05E~Bm%1}xliJ+2%G>ztzxfD5rRwS7}$cDqcI2w>tHepS1kjM;^|nzo~6y-KjdX?e)f7><^=`jTAn!5<8Pi;jYgHRw|m>FSt1=@|CAqaNHZysIkhevU-Ki}-Qj(_KzRvcoF?5D03$|WHI|dG#pSw-IXYCilIM36ni7;iYB5!Xlu_TheH;JHo3(!Ql4sdg&PNj`lXptpgF}x{n5N&4tch>p<CT2>V;79uxVEmGa{8uY&G??C!u(HDSGwo!++gw8Sy@?8XSmpDC$$yBijBYK4(9~x-J<J+TyYZS{*iuIF9JoL9tX|x669I-HHtBi&$ASeKN_s$>gBsD`9vYLm!E*=2UaDu9d==j(_O3on(`KI{O1THe)Yt)H_9e(#hgcx7)fD_Tiq+68C4Dk6=g7L?ioxtqe~5ax>HX0_B7W5RZoGNP(DuBJKx3^zMy%+TA5*_A$Dtu(U|)|8oTQ*A;{zW(c|(+Dss$!6LWtUn2No;tiLCUbY*w$G^A?9xIl~G({b8=phF-g`~<p@M*!H}Xt@bg1CacZg59F*A53ab#5rj1!wP5Mx>p-q@I-YNVw@P`xgzEtMAt9`U7jJ`!Xs%vPyngi_3E3RN0+CTSI8`y7K%Rf30VS2X9iiDoNEA}ZZ}2B9-IgqE?MIZ5uBh@k>~;jHjwfQX*<o<y~?gGHUO*$OESfdl0o$;%z=VwY1cYBL=;E)W1{u4e?_yqV9_@&%>->Ul*O=z;RYB&#&vH*NH%(=jU?0hc3UeCKw3{K2vGV=h}zO7($S5m1SLRxO8-0S*vUzdK5lKHjSV)B<>9u<LUN(?%HJ}VNL$?naznpY;*WCUVm$P_V@P(%b}CF4aH9f(M+EM&>xEmCf`2;{T$K$??FQ=(=M$z`W(5jiv}Rq}vaIkk8DRrK6pi9G1qJwUzL#WkUah%;EDHHKv^Mz3DaslR0@88)L)Ougy5c=szg#!>|2-fvQ9G$Ab0S#J>R?f%8SAq&!xYCs^GJT4mff3Se)AeDB>5CG%N+bcq9yn+(X$QI9BPy%5BNzyF$<%FN1wAiS8KYc(!~_PJJF7gSpeP`_2C3aIz|VYii*kOIx%!-m8uuD1>ujuJ9*3a0e{)^dNzpdx?@esor=5OhMm>Y0-5(#W~$Fq1BGPRFagirA{hcxQ^M)PPsIj0_Bhh`M%ZJ*mAc5-niM}%P^989?t~7rmxi}NTbFJ&2pZ*UWUaNWt-!rki+Lb9S^Fnbek4^L6aI0Z*Oh8To&Vs@c0&cqc1FmJJJF_pQ8JLwE<U9kkQI~+sUspM6j3v|)5nfa5AuYs40vc+c)R*IF_hDz0)?Uz<!~ZbVp-NGcv8XLqlKrYrZ!v3xOvb9m{9gF*KI}bV#(4?ss8La5}l&ootE|J1flN5bFc<AV$q~Ejx;a%zUZPKdIASYQF+5^sfx*IlT#ST8v0XOSJ7f^S2TAKm4?mkzag#C<pUP1Y$#h6lMp+XihXdlDp5>`cC)6eqCppOd7Qc}`v@mDk|8eo>cZkPnMIWR0HB*w3EO$}7%;t|+?8ZY>){y-voS<Bo#EL!<SF;x{`C+Cia4VXjre*QyI3_`7iKHK9<A-G75UEK;ByrG(KKeOv;A$hsdb%roi$~n6{$G#gHt`kcW*;9B$c7`l#2i93n0>T`T-5|%L+!06QwOpucrBIe`_0P%tY`9Wx{d*r!F(mbeB?&ohsX$2);#VC}=PDNsr2blZ@UHDf0C4B=JE(f{v%v<+o+x^U_VfK&_)JAlBJDcM63tr>TVUyk-_S)>H7I=IUc)TXk}Oy{=Y_T@JJbxFKag%xC=%e|>=CCrELtpMCrn<gJ0WU?$kf+YAwZ(oW5Hdq6f0ztj!aQsPvEXwQvqF3r_p%Nap;bLE$m+~71a^2lk-|CgypWHTAeZC=>L_ri>t`G@Tq<r4J5Oe5&mQL;iDTr{YHmY4`ys`1V|iOsZ{{lDBS%tu$KZIb+sZ3a&(#0EN!O(qf?#}@lvq1INRs_LCMTA+QhC4eIeQV-_v@x}k)zGrA$zeS}-OTI(1S&c*sv^2f3M8{J2m;qEJltKqlI$4GDKo<b*#`OZ*ZrDV{cbV+~nAl>WI7m%tKF)Qe$*aY-Tv+a>E^xW)tqu_>K3B&eye}+g0wce0>D~$h|5Nln+zMUsFx4CPQB*s|EiSpnzYe2sj;aH1sQ(ZnN=Azo&_*C0AT1Mbf`Hm!ZB!l;F>;|H2~SaJm!!^<?jmk^peGHKbx1Je2_XTWuX*W>3H$=ekE_}26iPWQF};lGrzQ>qUGw6qfpDYC)=2jQ5i@r36LdgR&Gon_Oe3MlW>%MKt3)dx3u<wTu{I_perOF0;S1l*F5=`WaYrIAH8sa4jVKo!XNfVN5F0(TMpqUS*IorER!U85qk3-53XWuPE4<>IuQCyob<qnGiBqH7AFm_$=}RPr2!6h9kx1QgNp6>_qTazAi@H1AmdfOBP;X--J6vw0NjdOhwO;hxV88|-qY_^bC_^x1<toW<+*$N^ct98~r%|L$D`Gdm)MiajrqzM}GGD-)I)NyY7?YiyHZb*_{jz*+08LCjmj!`stub9%Mz?L2F|v3~nm(zlyw@_%NEGfqT$!X`{dmNr$&$;`>$o*7K$klnC$^Li&$`+S;$+^(NbPvWij}<u+7Wcpd<}AYB#rON;YGp@>;g<Br{2S$vp#i{5JUpQ6I%9jO#t{DS1LA*=3azF3bIHI*qD1}fclQ3a@^%QdoP{GczFdpptig*PQXTG3_oN7g5qEn_bNk|S{Lxts~?AZ|Blt$wkuA9#BZi6Uo7q;>qdr#kSWr|193UwcGtA!o<-2Yhbb>5U);=^;ur<xjQr8LJ}fn^W`>MfSi@v+Px*5Eg}Y3>0{}@!Wf1$mS|eZo9b7ZzN3m<}turKC@d8^?T9NLmKMk`vFNYc`2W{FTXAeFebJBZ{uRwQ*QeR_Qfch*8TYj>}HwlFag45G@8?r3>*VDNMx9zzE-3j7=VWyfFMj9U!egDqTE4QH}1iqjdIc#Q{?AM+xS?@XF=7lZ1!8vIVOGLuNcB27LUT&!cv+~~~=?#XHlvW}}Vel?Not(j2nEN%ifK5MIT8=PLN8HH{<oV%8gKr7EtUWXQvY$PlEdnoqq#@=Xa>0|*SSv;XWKIq^TDAI-;7z`Z{g1QBXUh&?O}UkmZbtR~eVnVFx~-7M@O9DVcRWval)byU0ZqEZv=!tK%(Yu)b(wW(7D!Z%_Lf2s%zU^?F^84hbupDgAXaXGR{E?%qQe}11r{o8I8an|W?SJ13~puC)i(;OQK;G=bBNzZfX*OAW5NK0T(TN=Wzm=IMpj71U!1_0gg3ylhcx)tZquDAJ*OJ)=Oz(g0hCfQ(iQxpxVD#*w2-`UH$x4u^*!SPKY<lDLgZ)!g7E?TTRe<pWDji>IombNWv$+ApkpTD98_}+(2Uy5Sgv1o{HMWj0A1SeW#|Ds$?@IeK@vRdKqg4&gd4Pq0s@L8Dc~=ZE*G%Kr5yZGy*g1ky952M<U9q0=9-S{c6#0PmokrZ=Pl@R>DulFXQ?M%(>BIeV<2ElALH=no<);)sS^#}%X2KW%=G0sNfe|3JVH7~lgDXor2%X?Nn9I=ihVv@rqt8V(<^k1pn=}Et-_~#g2e#dmB(xqq=?>^s66nfh@H=9d3MLERdyWNpmov;Tt?NjaW^2=oL7C2G=NA!O&4h2n_TeOI%kS4GyV63p1PTBJwwy7{}5>6(_oOs_cDxVxlI-UkFIc!V2$55lrtV2-|vtEzy#E;x9)Bdz=g7p48xDE^zu!cB5Wa29gcJK<CK^`k~is1=IZ(zUgeS<7C^V$lvKGj_(=g^gnU>qG|J@A3JDbjx!8|Brwyfu7#9|iV%w0oY?pG*%e2^lJA7#`-z+-M3!c$K!l}sfYt!CLy63algd2V$Zd=T#c2a+PaT3{sB1yU<lp|m}ZHEp+WP;6yFS?-8u*(DhoLcl={8oXY((X36w0LAND@K9Z?NN2%U<LvEKvMk#UZPTiVF=`5T}F`UbHY|ve&0GgI1v1K8dZl@*aUUX>j`RY@eawN?{RiVV|1$-B`d3w+Vu0`0%Vv66OP<7jRbaiPwp91I>!0zuVAJ7iX#e^u>LtB7+SQQ%8d<3p2n`HR@>Nj&!h-TL7F6qnp@RWANxhGsGl-6$r6Lp6wm@ib=)Wp+e2L>edr1rlB2qCc=7i0Uz-%}*A9{kV-S;Im~;U9952O9VB;7^XLX}Ihz1&+di><I?n6o{ilaXSu<wCy@UrHoWQ5XGl_`f)AWp=fM9qxKjObe#HaWcBcs>Kzw6=q`Tpv2~MbtNx7OPK1!^WUx+f)k>um9$8ppP3EANz&(1wr)q5HrKjCWx3}yoXP$vFW^H=s?wpzgTmolP$MeiI^H73}Q;=Z0Q^+*r39mCW4%SmB`J6`!g1U3EWzOv%?Hn8=unyMaQ+Nkfl5k60Ihm01S)UV>IV;^QCe)fvV!60cA0qC$b#0dgL!yxkmkfwOodX0V3#BVAu5mcz}cqUFWfGgJcEgqdLK>E=`BLJJWLaJ&y!m45-dcz2!j)4VfYX3s%C_ravJ-x@##dg_2KXvv&qPRp%{BNFe&fHjpMbJw@x%DBRBSm*l5km?&I6RO9Nu7la&xdHiHvZ6p2T0NE$=9n&0%H*m2m8A0Aq+S7qLRzuPr>TsUmG#V)J)$QoPh@466r7T6l1s^<N;6G?P<%x3vVoB}Ql{lZ=-|&wu`bo+<+~N5hO*)k9!73<Wo1|&0udpUuln~8s4I%LMofpAY{a2GX8}SOjH8FpFFoS%7^Evk9x!D{71a{S#p7w_t(8}}q;7NkFiQjD5EJ^P*QrV~cd>p&fT3`-j1va6Vy~_dNXt6QI#x{3v0SBJafLNd!c^HYSfz>L3o_j2229?17=om6D<>PMW1=}#KEat0AcKx(N!6Yj2(9s^@l_=uJmO*p(DZ(~nu>S)Q_QXjBhN=Z!;FTfA*02uxVR!bgwHqD$$(86t;H>C#5Ww=dUAmujPLZ0QJ0S0V8~9D|ZVKe7gt+zp3n@o^_k*=(o{kJX!I%VKf+>}%ksIv@LdAj<p`|7xQ3|4oUOkIBgZ5Q2I<!?T+JC@`EVY+Ceg-rujAfGv{C!!?A8c~tT=EzMA<pKk(A!LMl^c&&6xEb`T2CVrXXuHvCjRd|`Zt$=3()_ml$B8W`d`7Ce$oyo#5fdF=b?u~14+8<jwW)Q?Sp+o7{BT1#;$B)*RukEDT0q-YD9{=^B<OiN2XI1fv#us8m(;n{q}@60+fcH9XT)os1Nu4%dVzODb~aqn+a<Ni>m*Sucmu%8jRmo&Sx$ELH+Qko;j)4#rkv>o;H5xtWpUnP2532tdhOY$c<0!O88qRlT5c34B2B;e|(t>4(g$#li<1%*QX;Kd#NOVI;LyO{_shql3d%~AFfZGrY!5%5}t}W;KQv%n%XNOs-XQy1s!&a9x`1Zp%GCGQ$&oaSAq5x((!oW+tG%up^>0;><C{A^<(x?wQvryEPMLB0rJO=%Q*MI8uDP?BU7!1LHC}_sYO`lwSXfi9iKAAGxxSF?gXr^=w)~64?EkZ{p-K<3xP1d8$G;=wNS)esv`u}?_T1-z2XazgN%_PrCWdkTi*j-!fY(L8&hKd@RKi4ugS6#MLGUxqQ2*H9CEC}oC1@^rR!{HCyPN9<Lp9tO{8f2bw*zAuprhf{h)lK`L{{bRT{<rWyO!zi(&$b)XZNJl{>q@B=T~+q-lcVS$Kva2CJ&sHqHY)P+`?azV5p^6A``gh3x|DX@^2HJ@p6}2Lv(6a7*PeS&H|_-6AW+6BB9a13VF*BYd`Hhej+oD*GunRRJDB=li$7nz$m=kc70YzT97fs^V3S59O)^kqfCo8El=2Q$tqq!ApfbdJjHsX*O}BuL?ir{pgTCMNskPNhBNuVx;g9Mot5lfXuSi6$Ae^gwH&3W?bdM-&$l+)lDR$^~JPu%8gajyA(J2%N{2l(7s4mG$rOlt}ZzB5=<n$NiB4ioJO!NylfL1A`2Vt?m;+*)CoS}CKF{)xe`GoyDlYJ$xLI!W!c)rlGutG3~!zaK<TF#y#Lgl%zSMTb*G7gHQt1fY}~fKqiH^LpC?x#)dLcbJV<DplpzU8&_Comy4aO+_Eo-FRiRO2B}C24ZJvevT|En<cIMmp|5-_R2eUqWzIW@<&N(d3iXNYF4DAHnryV?{%;jCc?GNtKj&1(qoO6VQQ!qE&W%eH%2sE90m2!%r`9~W)gss>DkvVR?(Q00b9?(z#3nQT^9}tzZfvBnqB2$n*3je?Lk0@UG#>_G1uJppltiEGT*M9?bV;a`2Hw@%*c-fYC4z|`@gNi*yi{a^jfgss(Cm}{N>!`=NoLPJ--C1YHK~jAq5u>$n7T1+?X*!HF<&PNWz)G>8lbK5yHh^gdN{F^WH1bAnD(N!Cespc%N*9q+bRQbx`Zzajuw(|e<=?cx!rDglRiy;UltC`XvKS&Yuh_KcjK@wFFiz}aoW5rQbt&SRgBU@QqYyZRF_7>TTH*L1D<Vvqz6g@5d=sU?>Wp7rPN7Q3C*=`zNDrX<0m_*IO=>3c-(=PEiIFvRMIp4N>%`^y1`|-g_)>;&w{7}l0a(V;LV@-mI{EX=-v_l&RzboEG&=Vgd6C1J#>!KuN##c~gDeaggCZ9t(&!4SlB|k!RL)bQ4%k5=7|wXXBvay=c|{I;d=ktfsV1EFVEJirF<2x>94KV+_!%Y4A@wt@5hQZ_nC)u50c_<J74<-dONs$z%dyMOu|4KikT!!rVBswTAr3bzQ%F$=fdvC;lOxmwY4Rk6R19AFeD#D(ivPN+IP;Gs+Z{<+ddB2`IA++dkH8D*hZ*H?V5PK{YLwi94(m(ANDg(&>*?rQ;#@Fsj`Y<1z>Z3?6%ZS>&bR{NY8ON(`0#pbhmlUNzaac%>;381zeP!xJC#zjJQSf|8F(<leE30NEye-aUj7w3uz@*gX%sK~?_BSrDA|!*ywIJv8!guF2Y;+`jPg@5hc9gE^Bt|<czzN8G7|YUZjfmS_C-12rD|jx&W6;8IvhjhG!3`ZYSZ6sLG=K5+ZuKQr|J$MSuB{tcr=npp+_RUGVLbll`QLOtk!OH@)x<HFLuwurKE^(@H$)CY>G;fUPDG0dp0I|i(SZ18p$LLq>NgF4vdF5?f!CUaWB8nkkx%-(Rl~y9%evfa8f{(?i>IA(~Evu(ECdDV(A|^LcPgEC9MNA_*8HWc}VGQ$r*TWSmN#D38=`u4^pO)2(`FK6I^Q!A*!1-CC;4&sdsaopnZ=y70-LP2{Rj7Y58z&K&S$1%g`M&g94NtRF$G1r21<NP`U5Ubs88QU3)r!n;)5%b}2OMaAdLV?mKy&zRe!a*T^sW69Tr+<I}U*dY{UeTTV*$p0d-+&Iq=J=SX6cxB*O>Qs6_<7zPyUax&0cwHyz{NqoZRa0vrwASvxl4u0TzwTVn&NPaXkt5}yk%7ndl+k$NIHpe-9qX0`NV>MA_1R*IYLyroLMr(FY{~w(D&9WQI#*^pZbq^t)ahMt=!>iM1g54+f9G~})Dp9#vu++%U%=m8o+x_V?E}S&n_Va^Wj=VMFi;v|)OTe)fkakID$y}o%*Cick@o@tJYR^sA9-YQ;*Hk;MOo*|cVJFS<-Bo%A??-AglxkWCFFRX;z2pNyjPq74d8w{6Om+fUs_`9{JOHXwIBJAPkjiGR*z-JAAX7{eRYJjNdB0v7EzYHe^sW}kwZ$b7{_nut2t~hiD!B$;HJl6&jWlm~NS;(gu;0E(OqBz>%I&3>UB(Pj<q1x_#jP55&~6Yv)ufoo0ixPZb~Ku8@|D1rM=Dhs<t8V_;c%KqfV@}`XroP6DzooHq}9%$qTa-t17Zn@sT5rZmaDjTRpNgd0rpDK?U5vX<D=Ca1w}ZRYq064!FzbHW-_t|tl){{iGI)xU!$}OxJG}gUq{UH*<agreG>1Fv9s7eY3dn632UuKy5+6`dWzS;4s;*Q)Yec99}G*zP*Lmv+~O4mL|_+Fif<4MWRl`jlU}(yO&5`>galSea9R;<Cx-dS$(_?#Ic|eMd=6P(+ltTN!sAhsw-g+XAr-^Dji|r37A6<#N~uE5-oE-v7ROcZ*^=iYn(mn9Up8Xh-m|i~1J$*O?9T|i<JTX1ybyyVGXw(g2&Rk-v~zihjo)K?^u}XL7pZ%7);{u<qcD_id-WAj>4Q-V1tR*-{>uo6JIibt|FQjCy;BS?cc9@>icFD^a?p9@gXQRdP;KJOxVwe49cp8X0h$TA=OHV^X)agG0+24J*xbMUNEC6j;<^NpjNS;?=hcuhS|+9!Ur#PZoTx>p=7GbfIc)v<X<H5s|189`3G{a<TZml-|EAX%%|Tj>^r@a&Z!k8o)Obg7MIH|yKdw^F{v(n257@`(c9t^?kB=N^V!}C-nm8<B4UR654~EK`nt~#^b_3^@Gbo!){kj;;^Oqb$qcXcr2dSM-q8^Z+h*jgel|Qc)y(;hhLUIvIe?IZrwON^;W4OpQkG^9os)KM%y-n9JL0lEP6zHd^*>7Au$km=zpQ%}LOYAk+Wfc2V${@N{2~FH81z*UI$p?{b8Ip4x1^Hd-*qFBO#AJ+|CY=k#3sST{WuPGyx}E2XF2*Z5HYb{ZksOJ9hLQ6UWogA_y;~3m{=flef&d3_v~7u1mwka8FF3oaufdG{U@Xltss!-pM(<RIn`ilwf!wmodb&WyDTDQ*aH`#1wHQe?V**5H1ULO7oz@H@(iMomTleW{y1Jj=I58BkL`}B?iyf<F2k#{QCW=d9FcHf@C64B6)WI_-CJQJc$`XL`v8h7b;SpkRj$GdQ2Emy%X4bp0b0CPNe$SD@ABUm;vVW*1!<KcO%+m$4L=W@zi>`=z%b`e^NO+&7HS7iYWOW3QzQYH!PA&Fmy1+9`K-<p%7KzU^JSFE<mYgY&t|=1S3mB?(za{h-Pb`*V8_$-;jujCeAi+|GBc;2{<k>!b1puDOTa6lDrSV%&hS(MSkk15zZ4)^QI*u5CHMWi-#`t=Sig0M0S=<F0)I4DhekrJ9xmlvKgJJrY<@lpCGVn%5qh^xrR@7`jQI#+1tP50lAjVFF*yDmLcInbOwB&auIDq(TsS6+clue?oUgif4(c_KW4>JL9b?IleIB8=7urAor1W(a|Y%)>p!ieruy=@ZD9Ao`!fx0iV`9KF}(+I`w;m&^J$>K7~a%aOMR#gs$XzwZ^0tOB?O^VS9$jDlKcd!t<CJ_`B8X{+;t|Tpo!~3>WxJmmA(`NFTHlxExIYMjoM4eeqDmIo_m1RaV{CTA7gq{we{`{%#;Q{eiSN@L2$4mN@2OziIMXNettj^_lsZ^-!r9qn(iMcZ98MKeI)u?p%I}jKnU>vW_Z&3d3+2;4wN87hs1tey9KV$?<r;C51i<@~fK(2CWmYeP^$W%G3U3Dq>Rcr*U)q$1R0QsUtHLb#RXsW5tpLZhMaDfutuiU?5hr2NsrtfA85^sDJr<^+)tj2%ZVP!|10RRFvjyZ)8Ky6ZILju*|9Z3#tR1g6wOc)L{5Ra%0fK>%}7b;+M_-|e1?S)erwas8*_0Ssiex?Fc^%`c;%HFgy@_W-JQP>aw06=gc%K*~=-2k#te;$z<v)BEobYFqPlPxRPAf}u0a@W%Cp#2V3TVNwwKe35imav+r4`=b?=~ZX$Qq>T0@_F+;2YW1txdY%`N0b#&_#CbwAzv-Z^13eR;DeJ(x~xn4D}{{5Gr34Xk+Q0Irm&zGs5OevMHviY+Zo`6z)NF9dRS#Lna;kiKr8w6obL1AY4q6L@xA+frj^UsUC}sUgmKD;5Joz^t4EjOOp?pQ8#C&DcE>nc<t_)5@>KR&=jYfY{e0+B_Q$}0upf7W0vh?aBNnq(X}%~YcuMd$$c7I4{^P_#t%$-l2?1eeZ`2z|wmIYNXdUg-Ipg1|r2m9F_dQnMLX=%tuusQHpIrJD9ln+_mY0j{h~ULQN>eoiqN^%*_i{rZr4$5dJJg(~^OVpP&cV_7=V~OvH15c-#!hv3JWkqBw_(;-Z~DXR0=hKJg+cth%UCylIB67ILj05llT9-Lg)SNw5QAnKmkaw#_S<!F^{la%)Tg$+<l`4eSPDir`zz@uRX6utIc%56`zPtyKpg4C56%ZCtuH1?dxkt(VXMuNoCu$!M`Wj*c^_}I*4|FT{5d+4kX<NE`?zu=TV1GfEaTIzkEFHFro%w3f}{{9V6RZgJ_TP&_lD`zs~<a#(TgIDh7o8qnrGRNlJ?-C^kAu*U?gj)Dh!Z{bgetBCmxYUrlS%+wg6X&^G!#!rqOWHgiJ>Ijpf(xFZb)ZI24DoS+|?XQ#r|gHUr2oi0V`+EOZqJtJaNdQ-#A5LLweAaO8spj$FWSAcKa=5tK-!U_>egS2zqJz(#^oHzD29H?|coN~tBOwba^|9S<@Wjfe^*3}zu^N~5Hc%S7#`)r!VrvXCUcb{&Y_h(9%IpS2pL(Y8GoNzvO<mOboY)?_uzZZ;Rra#4UEdhBKBQzAy1CzL&XBg=o?RL18a@LhZmidXE0bp4&^IaBb41ifnnTQKJUr3|ZzA;A|Cly`#iDheC0UatX^uk`p2yF$JU$@ryD>IP()2$mY+7lBzMpGoT2G)89%ZTcppRLb`g6?}>5Pb(f;&e(*7Qc|J>d{9CPlC&@~wob9l6VM_3k0RSIw9nGo5{rGTBv|=56F>l?Kma5jl}KdKP$UqEM#4ZA`~fCFY~l{Go?ski-anY60S%7XH5p5~VOoN*l{;vw_cYJ(JZg0<iRhw%8i8?pW_E$;pefuZ4Wf7=c;D)L^wa(W(MI+B5;{H~IZ$8@b_2stLS~;*U*>Wi%uiu0%Q+j6_sy6P!(UG&F14Mjrugs50rHsdOHV@us*t<6&l$)~M@R+(zRstQ;+@{%9?77x0$3V^MNhk$Kqk@-2<Zf}BDqguQn0NGZpw`*`0C9#)(4zTwuXptUPJ>taF@6uPFJ~vny4PKn}{oL?nlTrBQ6fI4<RKPTjW7l+I#|8dvBYHc6yCDd17%>ERNE8f8EWP<@)**BDUQCL3-|<-wb)o2qtJZ?I^R7qR_O}!8Wcb65kd>1>&e!;5NeUBL)yvXH~L`v7lEZ-}pmPi?UkU<~icHlT0%~ZSqie$SF`=nS~%P0uRDkbKfXowpf@a&l4(@22wrq6O%q!icxGM(M;~BZ3J~!LP+ou;4*}!`}pbve_EoDkp%A3HF-+6ILi>C7A2CI^>+9lsE3kMJYp)HV!#u$^12C~orOelM_-pxbS0!$U2s+<g3XQu$QTi0dXHqXL37a}kX5QfRC?I7w~5Mx8~&h})<#`a=tH~26L37%4kxgg9w7kV(U)FYP`T*`!52W)PML3Xm396OQ7kKFTN`xU77{`>7{rX}j6)mCqvrHaHNAfm<nM>Aj6rz2Jg2UlaQVHrWde7ZXl5vl^dcem!UZ5cZG05W7ci1i!S1fb{49PgTbz_OV0YN!O7Kx=iXw6cY^1w^iZxaq$zcq!`O97MbY-3$S&97nNWzIg&{{7~V@AEgKEoVL<54yic-OhDM%<Q0nuwOXy90GV3V=!yZBqTM`m{Y4zHB+~RFFMyhl^R5Xr06^K?P9w!Ei9nG=vdQ6c`kO%Iweo9R!g{Gem@vLe!mU1N!W$C_u7BU8!pN#ph9!iIMAVsho24rGN2u#0*xnBDt}CWDf<PH#!)tE>7#7Ny+&op=3|&=qQo66vJ-_g%pop<or0lkJPTGD3pAs#{vx)Y94?*McQ8}BH%1iqxt^zD!s}rP>Y&g%6zNH8A<-r!#rC{QtBT;#WK4%1?#<%`Cm+Y7>OS9#<|>Z1#3wdjq`mhys-d46whW!w)tn6PrQp&vIl__6Y>Om$Vyy{R>5St6zbs$H!~V$tLzyV@tZB&tJ0iBG9`s`v=m|$qdh)umTKK(PN;a@f<x>VWqPBlqC^V+i=q?G##7JO&GWEXs~*wAt|S+>N!pe@aa4tQtn-@cCjj|WVqQB#D5zf*{NnkGb-0>P=v*J(g|hJmi+s?F*uDr+LPr?#=a$S=)mFYZ=<h3P76s%VBXtr_CE+t;-Sh=WtMHeXNjTpkJw1&yvmr!s@|``)aGeavPd!+)sRSxU+N6(>wgD6Du?lX$aWe&g!<HiOsT_V(FiSG$q`SWwSqa^kig|!1f;cI%))|gDE5We2%EVprrEq{$*V(*{N<RRo^pd*HRb!?o_O;p4t88V5+GB&gP((jEipxxz=uaXsyP#Glx)8g8aNIq_xwC%`tpeuGqo)<E#M{%}(2Fe|{Tng}h^+c`U_IA3#g`sludHJ~Dgky>4!~HwG~!dw2uCZVb<{DD(iTXyZ<eW?4b*F&U?K>UoTLAykC2mmjRmoy+NFcbwj>0)ph5otl2_peOPaJ&s!#b{mMd;@7{^wGaM&#7_JRYwv3mSVb&&#?x<4a+26%O)mPqiA!71ki*Jsu?Wk=!A-E`0iG?ZxYKtM`?U-|%6b{!dNC_K6rzyHJ}sjM+AFW}yD3Ra~(%j!E1DO@#ol#G!L7z0xK5j35e*t>!1Xv2*|6&>9vnCFAlz}IfdQdSdFelmktBb;V^4Np+%-c}Fw_|Xv&Yhy^HpTLq1U73FHQmZNk9_QlNmaH(hU%JkK#hf6bASJk&@h!vs`8|F9J0fUrI(%c1zazcf7uuVv*Kg3?Jebnn%6e&UT|561dQT7z67TyQqrDZC0YKA3ecJ<nyZZ)wb5r=FB=(e7>>ihysrg{)SKE8;0uksN)njs@s~Rd_kwR+px$LU<4b8XImsU&g)!7tW!9$n0Jg=EN5UCzZ=8Wp)WC*V*SLvOu#P_^T{g=>D7p#eIFM*3yw^@WxTsO2d)<XeBfjTe^UR;je^<=8CpmR;u{iyJTwhy7>){DGI&4Gzr(D)nc#!j#yV;9KsJ-&(YSY_J3?4-h11FbV%B@JfTkp~x{0`p6<YZedxs9$0!|3y88S;?)(ICeDq?(}dm^BT9!*SbJ+eja^u%lnz8&ycypma{E^*U}7PtXH*`EX-$hpR;VM(g2|YpsBkH_QMww!wsdQ$%u)}_W{dJCxtM2z`nL_qIXn~@=r1nmLA#RbjxM$V_dz~+tRSRdWd(>9Y*_da_;+SHPhp2M|+mxMvxUNm-Gqr(8ogz&bmu`Z@RE8XQaN5R2dX{N6O$IrGzp$p^sYBslghrC+>o6B*$Fa))a#PVtL4d^!=U&gVBHH(6ohh<isAL+SdoxU@XJFMbukv1s5u3+e!<6Jqv{zh%6+E%Vp=I0YQjvPwSKL!6nt39B&B!zjGt3-X45@<4OOCw9&DVo#2tE10Fr_%8Rc7IZ_&JR6b5lfiRb-S0ReXq4!T5J5W4htH21Ar%TKo$qGem*5O)13UO#k6)u=sqzYBkvLz5~O!IWr>X-@-4@i#pxAGj!1!?qvM7CcV(PZ}0G$W%|tIRp0f$DhB^&!)O^RVEVY9oQ!iy1A4l7O~B;25X9DBq#kyOwceN-h559FPYVu@`^_^b_}>LZssb1{>xJL@A%ftXBRK3@U1y__}JMzkrY_nvyo*FrICsPs3H?ZX8)b*fe}E8YI-#^79WtQ^`jza043-1D7KcK2I!q+JA^~O+&z#ww#3;vts6z#gvBsb8R7y?n7sNwvsfk7x7HQ<CI51gw6QJ9KMbGN*-o78{AKDgobGVp5*sPZwdx%(z{lOtOZ?!pwqqrA1u`fK@=suG)up8QgTNQDj3!f-VgF}H522AO_B#23DB5~&w``=--I3~3c$&2+OJNPXMePG0d4Cx+w&&-T>f^Vqy!3R1l{wAava?>R-_BCOpS?lyKR&(z>Jb@WMf(Q$W4&2K`U5T`1Cv9`<7&UGi~@jHvo&g9p)I1WaJlj7}hL~Qn{k2K|9ZRmB|(Yyq>xV2qcgkC@>U0Tyf!SJ<UU?UU^OC2PSv{A1rcd80}R&a@L?iNS6Hb56PmeEF4yG`7W`b|22V5Z~cHan!3N%*bSFoQwan%oc2{P;MjCpKGvBG*qURQ*#kBOzW8?TrZPjXEaZm`Z#FY`1OdrIEH}*Yh|B(^bN2YaaAAsX!TEenfUD+|csKnDlTs0+u!#7)%s;w=KDagkjqe3;d*07)$S|+4j_HMHY7*8FgmJ90gBcrTp)S~m%tRMLRXR>r+oJCXmF>hhn|)~EWy1Gb<KX5@gJ2j+P>`f8Cs-<1RO@nf8^xVnE7>0;RhzIlo&bkA%vGP<1aiCV+<57XF&z{K0k<kSc9Bq`jHYs0c+I#D@iR~@m*xq4kC!L4#H*UqW>k9`z4G}0KfQgiaB5>&n5Pt=S{8KE`%$g-tiYhki=A%apm?xq3x^^3o@}0doFGWDED!+)kNInLhpAtW`ISH?r3xzKx(79|?O%5D!WAYR{9f6GdllPf8K6;M`su05ps+e#PDGeIfG*N)h_Z@(vGAA>@;k+D*A6yEHt2BT9aH~V6ev4#cg&Rxn~THH5fN!m921+pwnhG?D|WMh*8W&fVNCe%lwo`%LN_FV?|7_Vf*B9z#|wUQf^_!fex2KX%AevvB4nPB3I)-5L?YQdw$z4O;Wm@eMU;>#hcqSie-i~1FCqLiI+)W0$jg{)eLg6oc47TllpQGuH7@C48<3kXGT16l%@k~!!WL^X0u+P4l^quMFwFvs$QvzY7{dbODTK;Q&JXuzo2y)w|IxGlkmKbghN2d5aFI9ugq5g06|xY^adh+0=eJK}p~D1iUu6qD6HEved{XUOSQ)Y`9D^ip4vm5X<W;Mr9kMw!Anojm!r&rw&a<mr3|+{WA!#ilEAIs{(G3^stuT3FCA06J`a-^Xf;**O@aj(Id%m;Ec5AuD#T}nruoxRuvfht+OZyre%H~gG!NN%r%;Y0;=0S4mERxJbId}HdocOGJID0Ju7?H<C5wEKN?%#jeF%Vys@3f?ugNk%5>5w1%e0@Xx;M5|ZESG_FYl)-Qx^=ynA{4s~k@N6DK{G~R;r{XHan9tC_+Y%XCR{0-aq)~XdRGEm)+n4PjVR<jfM7Xl#-q!)7DBFR1|@jONy5_fDvEWXa9jDKH3wtn-=1Dm=8BICZg}bL#0P$HGZxeQ=;Q4mjeqk4B4>)&k{F5u60${5G*v7KgTpb{k{p?`JiLJqx9=Loa)l0kI@`(W@s2hSzeswjXVJ1G4FotggJx14>he^h>IHSr)VvXL27TnxKY%M4Km_>N?y!nNGwi;ECrs=Z8qR(wa?Ul=U<>z%Ofdr<Iq<T*+bGIZtb%g7jV}@BleXwUcAQFcxU#PS6hButwu~MnFy9TJi@c@BXY!FQ3TPSZ01I&j{n%s~cjr~*D+BQClueW1%=0*Yp|_U#F8S_d;tqB(-y<cj!He>sS!6h^M!>J?yN1yw<(GVuPDMW`(|rPF9zv;|(SZGNhe11$V<$D=@*+t-e*r*>0U&i<5S$XQOqgH00P-}Wd>Dg42^0+#WHr<bA{;2Tsa+>X0Z5;EAu?Pn-f6V@v#B`$2xd{MEg`*$-YY~N6*S5R0Zkn1yS)Lh<0F!`AWmkfpcYy8r3a@`e$^Nbx2@IoT4f{L$;l}1#cwiOmU3wgcu-j6>y6@BdUVZ#3xn25**4pyhLkg$3lB(<pcy2gMb9I8$a8dy^)t_zWHai^r%3~|`VidLV_l4!n!;8~{=+_>%d=oC;u?B=M0YVd(YOH%a5o{COy<e$ronufsXP58yOFyzE13BHN*24rg=O$4ynfw&_n~Y{abUa<#W~)CSu}DZ*OeDC+XB~?_3EWC8??$)31LQ~Z|)ylC;m||7};^Qe|UtuJSY=<VGZW8>vE!I8%eP5W!nIkR@lgZbdh2OsQYnM{f|;QA?$ohrnBnD%mDbEZXk8U!7eJP`*H4mtY5y^hBWOgEr3K<VsPxOB&<!p`_hpcgP>dljBOwW*pesChVAVM3b%{iIwCPpK&A=wiH}PEo+z*d{RZJKU6eW$Tf3X@*I|<q@={{ogyGcro0DvTD!NoOKs22V;%nKzy(wW|nEh@}tt{N_pE!>l-&<~lL?Dd9>pX_kb;nF_p0t=NR?ii~Q??Go&BmhhTsq-VU;mnj7=UT}P|o?%npRvD^bm#)x3)%fj1XmxSZUhe%?4dIOpu+^YxBQjdVlT1nk$iS@Xxfhy9MCllrw~*g3N|!)dGzxV?<`q81I`y=#!J&$gh;ChZ|-+zl8n#GB#PJb{9|1A+KP}^K^l6t4hmGRSt~)unb9GhN#4<ATeDEpF0pl`&`P+W44xBXLl97(Ga7wlh29QrFkIEu#{qXk#~$0eP|+6mg<qJ5WA!{aS8dRL;#mL*$XyL-l}30p(kC(TlhIGWaMQxY4e<A7h29BA?Trv9yMYEE*|n5Grp{9PtQgsQsALoi6>LW9g9E@v4hx&GkMveU@JFw!;~XJXylV9moOvr%hz(dgg+FyZ0;=6sKIL%z?l{Vsh1Qway6TQP!Xr}I4agurO3T{8xYG#gJRP+R&>wh&8awbuc{aWN7(0Tgb?`Fldg}3i?qZRxp^egxRUtEw@TL#-E*(#4g10&x`~W%gmNWu!<2xGRJ9@(bCXHsD}PkQU>7+o8w9{JtIF`69rGy7<`<oMT7fuN2@00&lx5;Kct<1_hFPezCfcp~$z6_FM;<9N-Rnxz1}g0ZMznk)DQQ06ZZa>@E<{e!NaKdN>}Jd6(ysjFjvYnnqlR5`rg(}-FNS)80hhVtspgjzFw0&TrD~zV1*5IuzfvobJA_F2H6y*D6|g?I4byV}HSD{kdg0F{Z4p64@7>5*ib0Io#z(v{j6If+`f904OPc7zFOe`np2(koUDEL**v=L|f`_1`E_k)g3?xtp33%1{>`PY!;OBn42N^&{LQB52Ik+e&r(!iR@k_e=4XkTkpegU$o$t0YS3N%5TiY=vdC}dJH$Y8CUJp*PUqke}Z@6bT?HGqS?Z$mpkEroxjdo}cEGke&FlVhFmAt?}EqUZr3wLOOB!LiRJmeoXy5EBr1N!4B6IjUPe0&sCY<lF?XaD1TX-~UWV#P(B&`#X;ShC|MONNLQvBJ5}q1^6sVG;>mtq)JixjOUEqg9RV9@TDG9-q*8kZ*^arwn)S&|dMmPY9_wN$4r~5WYu)4F^x<#g14EAhTEP0lW@=ucJ-D!a19|`!2?R#5z(f<^X^Of8R}cYnvr0U_YKO3Uod;WoJ<N_ey@I&MTAe5FyHq5Sk_*+@$ikeJDO6i57=%aN;!)4EQ4*LV8OPM}i0W(aIWI3g}?7GGnYJ==f&m_il&gbZskaV8Ka^PdARUhWr}5({&>oCU1*S3a9F<n!?8yZsfE8vE+VBsvcWtV$?dh&~a^K|4=u|i0B&@`Fy(P3&BKTu*@1kW}ubV^=z}}N$=39x;hsn+uk6`qk;$`;J`0$yQ$%p`aFUrIS!<prwCtHeQb&VK+JW?l*C3t(*CFare_eT@X_s3G&Fql!gcEe)JM?`gs=Ei#_n0y3dbDhxs~&2Y+#-C1!sKHe@enaT_~1@X<B*|ZATHVq%|u6GjXfnUT~Z`0}t?f;E1l|vU41X-*k2AXyic%pjj=)MmqB*w6SInZeE3M6uxLMy$*&*`j{P$3QDPb^0<zur8BT7$j;@VLJ%>*<OfSB!qKFu)T4EJAs0?hx54=2!^0Hd_HlQMm#TcSeE`(dA&G<y%#IF2G2jUwYry9#UD0*h8~i+l`*aM*n=v&{Nj4@$p?CNX;lkQPC0lzERLEQCJr`H#pI^k2&*uYj_x3&Q>o?a3W?&*b+)IM0ffku<bJF+De{@|5lTzw&l@(6MeHChs<~vj|-vlplE=L$=<dnr?dq5#0EZqHt-82NmFvj1)z&+t{4bcz+xM!)G<Vum*OUCZlgw_p~)AnS2xTX0$&e5N?|INx)qMb?wTB+X+lri9um7z1gUqZy83f4VH%+Uk$R;r4KFc`rzyD%aqr15IqijZ#0Ap)jsQtlLN+W<U26#7C~M3ybPlv*dZfqixTMYhCyYLnRhNo=b8$TW)Tx(PD<JC7b2sk>W}Hd=xGRsFGi>~6j}t%j72M$g)Zpjg#t9M{3dX?|iz`$$D<g!7&cDl7P>=UVb@4Cobvi0<Y*SkWNoXRbX9+<XbPIGju_pymF7^hd;gx5>Y65@c3FrlMOs{s#gh(LBXpqE^~W(&GdAFipl25#q+_QWKk+7+~@N(7vHGtt(+cC+FY7Ev~`c9=<W!&*&nk1^!i669W{BJ=cITM&~|HT;F}Osc-_e<`ju68>%?@7@Y4jZ_yo=^l>L3X%xC^BCj0_Vv7?RD<!iZBGF0GQVdR!*V1^17YchB$fP3oiR0Z}Q}l2|cIk<^fKUs;jaZqMMBPryM-;;K1P|5-5&{U=s9h>SP+{=Kq=P=xrpRC*sZ6N<0Jk?Dz>caN9Il=bUyjEo6B9Y6VL~pj{UAVe$Pnae4>v4OI4~mWK!z^s%J8474^_0#E`G{+ieLeQzs>M1CN>Jb4~S6ucBfKLs<K}_iFpMw%6G(OETsjVLq5j}!lQ;x`%=Q$VoECcK;C3(WqMIBPI~i{PdwtDR!bd}r+4}kxk3^tFKv7OA?#`><>-WkG7SW%EIPCGxCnfSuMIVuO<!C7N#G*lWHX_9w74g9XDw||6Si4$rmL%pW!!r4=FUmKrNi>cJN&CA&I@%=?4@AUkT#4`&mC;#JZOvi-(%2|Rw_rftq}4d80x*?6CNmA!@;&ZabEsEq0$7loK@~|Z6-kH9{;)_)<D4EwH+tm;KdN?CAnyF9wQ)CdzSd+Vq2)+7_cXOkn5{^tDcS7%%E$Ic2bUD5t#jB{-GOO!-1_Q%%_Axmuz__FoY<s)b3?^N|sF9&FK0SZt&*S{?XR{gemwffrVte7ix}3tm!?(x2d(TmT&3P7E5e$f7$?036nND!z8GJEN%1(W6Vo6C0(F=&qj}`LIFf9!5Cs()NH=nW^2rNqWUHmaICdSk({zFFNX=nkVNfCS2!tb1{nWBhCYPfIlry*cYn|jimg7yA++ZmE2MEUmIO{CvNiZfxvda%QnRXl<U;@jn<#k-E0{jDNsb9x2j8jZLVH~^4{qyq8e-)*s>L%Qa&>dkJ_UiC3eL0vAH+l}oIgryPn(^bxkar<qGPv~?XOJv&Ngn2AgstXT9l+wP{F&&zVmK3@;j7!4RW<h5{sAGqW{NB-6yZU$N0WIUwhu)NsIjr-<#f4B&K0z?$m(xLKdLhv*0V8rF%O)(+bEyUm1YwmYv^qy8u7_?s6o{L3~O#Jyz=nEY+gp`dD)5{&hBbP#N1X-`8|lIcX!%dCl$sk_CM#wv-&yJxzlS3M&e<HwxzZ1v8>M8EAFh&Zp6Jg}#B7@#OwHx^J097Qs^xlDa-{ZavU&2@1|Rj`uf~7YKtJ2DQ^TVs<Jk1bQe&pmiyTzCfFL8SYs_)bb<X=l2X^I3uDj4W;!iLi9XZH0pPGK^rY$$-mXR@GI#LYXiyN;%Mi$IHqIMz6KZ!=q?x=mA*L{X)AmCy0;O`Put$o0x03Hz{;fj3hIF5+>bh*&(;E53%?CyC;gI@{9^6PX0^7cq?l`|otfw<H=+A{I4Q5f$)g@rz{c`GtNK0PIvm6=;<0F&X`5bM4hmGdccQLZ&Yc|o--Hm2ia%Oy$xR9|(zH<iA-w42v8?6vPKU-EhTs4@9Vrrxampldr%8Gsuy+sGbn>(c-u>;6=fV%8hr-S#-bxukprX-^i$<$qG`fe><R!r-Z=7BWy>XPHKY;t^O^r5&<>g3E9pMg!;v!Yncx|Fh7McYsY?-nfO43~s`wi0M?VpR6T$x0AbQI!O>Gcuf$f{Vk5GbuEz(kfVD`-=JqYLw`)huFgl*h@M?8T?gL6{MU?g@=Md3;F9q=%CSqj@@|bqacQdh~L42;-e&sv#F`?iA@oIgBK(TP2&qU{qfooPFFlFY!eYl$p0%8FuP?>7FR4CfDPHEz^Xu2Og4Ggg!=%okU($x`cNv3JP%;!HGZ}X^Kf+$%zu`YM_%Nt-Rz6GbA}cL5HOFhfZTuRM|hU%p1H%(O7~}kBkS-j~w;e1B{~vI&=;pjV-7VyIdA4MAj*d2XqttBXManCj<n#5wQyQf<Hj330o`T3@6YqaE1IXr-5%T(rwf)l%bp2Biu&Y_MJ&t4i(c{e$b{^P!F^&VJZRyS;LkGkjfsGuQ_6*zHHS!$e*hv^Yfa<p4A@k3TG1wcv7KUmjzs78y50x3MC@sC%1!aqPS<fURa|rU>nuV+5cRwRK%sBN7^`)QLuDmSY=l|ENB)w4TB`BCu+#j0oqn0UBTASWm%OxVLACsLpylX$k^7oK6@_)N9KsJ-xx~`lh7h^r9*n?U@&Z+u-vsyP12>^fYEZS*Dnd}1S^ZXq}1F7X%5334S2CB28J@VH&TMu?`Pe-h8`D9i*<~pSHO-HtSz-;uDeI4;-tIzMlhUK2Y{p(1ae9GkN`QlNY-u}LF%C$vqTZTFS&|dZ%&U!9vz@eCvJy1K>CHV<%CAii8Z{+#be$F>T<WB$TzLQ3L$Sax3}O$7X+NE>#G9$iPWB!Cy}*6Z^1*=!_^aRnF7Y*tpi@RW#X+zyVAp2{HE0oOC*+bg)AW{6oh%dx~hx=aeWiI^y@P&7oC*D(-#osMekirTqsZ>4?KhUc|pS3jy;LZ6lypBRjo^lw1_nt7?W}$HG08YMe~=0s|XycZS0>{()oW!w+TVB0W78fx`{v$9}run1F<NIs7A5EejKrk8YyK;Nv6^gr`-nt03a$5K>_^$^#DYM?7|h97#6OzJw!T_%441^f{e{cEH=eZm=_jSNMW^zYueF=eCF}nU6+}rY|&ERzt^cH@zj3sRjt-yexO5#LKZrpnPiAg=45>PFcVJ`e0@QA_m=1uD^66B%-rJ|y^s|tRXxKCad4P^gE*AXL`=3UeHQ7<xMnV$n)rg~p^A>FW*KcF<7~sml@iMoJ;D{Naz<6OKGY!tmdxkVfP<c@ei1h`1sO_mdYF+~yr-&;Bao?o;_>oKLn}PeK!`^&C3@I!d#HD7#D+lNgBIv7xKO{CK@rGY8m!QALzIAr5D4%DSYUw!Dqujv1QQ&9LIfy8kbnULP{4qO1_XFOU;q*}l#oDm2fUDg3m^c{7Fu{XK?WF5IKTvAz<Kx#^I(Ar0bH;_1rG#pAOH_Kf&(113UmMx3K$?%aoCS?>9o)C?vRR3c{RgTv}qrV8jWhy8BYyTBFC$!RUaD32Ty`k@vw*p8*n<CnUQwkhZ#PI%H`9%={67R9x`#gqAL8cOQj)B8&pFQG-Wv`F^fG&$9m;^&-&GFqUv7UOv-q9t2u?GR-;ZH^xy!21Z6o-v_XpDlB$-G@0|W6M5>9lvPcoH)ogf^sb9L$rR20%rt+HLAb7xGb8?X3BV~Eu4n<m~knb3?qY}N*GJAYNL5Yv;{WKSqM2k|$Jfs{tvX9Y`-Y*iW@kGggOL41*GKo)S)rBm5aT8O=OUf1*H|^9!OLRpM$&l)&F<pdasdG*H-*56qm3mO=jx_V33uSCM#d1APNFuKGG}$v%w?rD9DZM%xRv{_*(?0X^Yh@~hIxB~M;RAWiEQ#+*oKA*@ZF`y<Aw(7z$K}i>R*2HIHeZo`q=>IRjtxz1NOA|Hpm|I(a+Ln;a`{ALeWjI6O?~Jad$t@$s<>wAWhJl41C5Ze2G5W_IDEVj&kVczNYzk$k|Qnex;6j3SB)IpNv@cPk(h)>?!dp4hi7aOYwAp=o}y%0GD~>Iqv@;`g;2w+DOFbO8%bs~r`F0>u7_%%ni9c!v>6wDE+0mcMy<T6vJ8=_i^sCIjtSr7ay9^A4D|U<M&UqLsXPq7L{x3<Lo?;Amw1GTRni9=C1U9sip<E*))F$NL$M<vK6a9G5-&`y`@wk7AVeX1v{B-o!(W75mPisYwtE%L;;E+iOpG{gy>kae_(0XVLb!5V11GFlD@v~^$&u0oWzLw1;elRBB=gH6XJ+-h$){x>p$F+dk$;d?Cq*?PCR&O3hR`#oycOc1ElO8VYQt8hjZreKawz1pwOqfvWl~EXvBfmDl!be+GZUc(sn(OJ&(kWdW3Og0+Z}tS=umpdC(89iFBQwBT+JEPGn6tBNs+igVoi|eVKtIPUr{%05H9AQObS{xhnlQoCtJa7IOC%c5Euwc0-<>#hmkQz;RD<>AYz~zry*FBeId*i@8)^X18=JEXFC{8Z8c&&NGbi)mzr__xc3Zg=Y;c|d$qn#8U?W+jbW()+F{oT>n0BX!-osZ0r48UDXMlDHjSf2B2z3_<g&jIT7b`aW9?)?n;T~^#jG)!tcBT=thNlhOmQklY=ST=Pk9rn;IfF?C}?<aLLG@pdUzFe!R@JmdOHC2Ks1W_-V6a=zZ-$eX`%w)-NNArAa68AHp_Z%mw~RJggmQaYp7n~8S?4AyKCQ3V9%Lc(XX@bxCxJ$x54<v5w8Xl!OaBJ1L5xm81lgRsdRn(+|V*96U0L~y<_}D?)#rVX3%0KIu@-5d;nuS><?j!M&_gZaPa~9`XuV%=K0mR8ROr@;*3Qf;Nu1CtH(OaVQOZEEWc+o<2e#<11^@ZE*0ce5z23XWHiQaI5H&}OlbiD{Le8-cn9ey3h5;Sz^1h~V6aO`DY|653lv&1_k(|Q03bofQHYl^dcp@h&Pq#XIn~)4-2{Mh{b!cr=g-UaScWORN66ubO7a&|)a;Pb9%~h8R?;&s@QZDSIFMO4nmS-Ud-H`zR<c}m1gskHse#f};fqhlJL>N9q(C1p(cj0ksh|RY(!}oqx4#Rg2?=t|i_P6u%i5>G+JW37$E;*UhM<lOiWyV=WXvpQRXg1sp#ZXc_i*RLgj>Io?#ck**Qnl{dte2Vq>TlHJ5KIv-shzwNej>~ZE_(n!oM<=1dO0ei$R=Kq{$=I!0|^<5;Cw>MkJGy@St;86qUnAIr=$~pjc9q8?O35|6AhvSANu+k63NIlnAzakOi8H;UPP0HYhYLkWc8F<_!7h84DDa1Hz?HA{OZhByme@HcBJBLjSVe@nDGXLK>5p{>y|>CUxja4Z@7uyzya@g}SxUC!a+Yj)9-<F*uvB^+4xfjmf=ZwDqC-a37kvP>?AX6?ViUy1o!(ZeCC(DeRVmmu-S)V=D>csvxJ1-hVe4ZaxI>0N-HbtYfJp^rYD=p#J(7*AmJtWkdIlDcV#4m~wc{^;O_Bpo-H_yCp)11&2{{d5)L+_clUHm*CO8nz+JFpxai&6FpuVbHW7Ojrh77jgyec5Bf$qcTPr&vmTA<2B;PpZvtUvfTRb}@Ov<?8QqPIPzgLnbPE?C^r&QL?VLqhtGiJx=KgG@ZgxB0rn((0;5W{!yXT<qDF)C-9q2Q-q!C5EfCe{ls1uD0|2p>1b7)Md0EZg>f2|R@Dj33)Z@LwO$wwwA8BMEo3Zv;^Bq92L^jpNC4+f6Py`ws&LkrD2Aw{-bR{{9u@7#mO^IAzdUP<(q2%{|0>KBMsn*c2M0Dk8r=C*(<A@HVkntJlKbu$0QQ~*RkeX<!0u}s?Vhq5GRfD<#<o8A(m3;{&KfP^fUL~FKl;cN2VOv$t`4iVyiePWJ^5eKO=dcE(Axi2!JU3;_Z0kQ{BfC)F00pF$0CsI?0fw|HoXzBELyk(e^CdcW$W0?+W@0jEUo|DK?pAClehUpY4#mD*X8c?($sHx4l<aZpM<Gq>5*g~n{dZNoC_oOX*f(U-McI5(P`jk#PwExYoY+{`^T&FDna&gZXGyJMnysALNBkd+mAOcm*vEcn%gMyb>ffEP@=(SZQ@8$?f<yqdwOn3sZ5qZi$m_n^~OeeKWO5_W^A7J}ZRi<$(m=<CxU^(?$jxgFAkg<&H-77%f{P3ou^1Qp1D0GRmBP>Nz<q?BcmC$%yD13|tAKgePjd(cq))iS18@GW}Bv0;l7Gr~EmM_2)3PF-Au|up{2Rj5YnghEESDKv#u>7}Gw;~-|u7KUYr<Qki3Ohe}q_ScSmx01s)0}Gb9e+s{kf%g0)X;rGxM;%h{~1RJM+#H&wxIC@d4L?&<tB9ItnDjb94bThT2+}$S+K)>C1MF|5ltcz8GV(4KmR}qMg&Awy2*M1@I&D%1b*s-+iYB#3P!ZT(|{dQ?Id4HaCd|p=e(jMv-ta<07OLMFipBx(@i$m(mkGFxP^(40K~3?9Y1IU=Ko7;7HqKavwbOxi+~5KJ;Vh(D2?{>3cb=WIBi!^AOr=Dv^Yq>;U`x4Vo4Fw_>9sQ3uJc}?{-xJ$p?8Wzo&PT6B7u=TQIQE;&K-j6|3{eiUv^6#cjsrt5Phtl2{h<VJc?lCq%vc@MfxGd}XYnt}pSLtn?k$@fCzTNSZo(+m6QtZnYM8_Uz;T%y&N%qUBPp4~Bo_sEp4BV61N<CHaBreG&v41bhjW(I9DUDm=O7Ugzvo9HEp;h8*ln$3jJ(cTo3cOQ_Oi!2n3h4Rg#2*!|=rM4AUx&c#g$h!Mjqj;kgjnC^gUaQM=VnYDcn6)OrkYSOAit4@}tCKCZ?e^$OU$UFTmqM~;cqtMx>X!=^FNwCcvq@@#O#zHNyRss+x2vt+`4;Ft8(tesIC0F>M3hv5>9mGp8VqiT+$rmE^Z3dGIjp8iZG{Z|BBgvTI*z=>deAN(B$4@OeADWnOa@B~59>GzA#js@X?xPTV;m4|n{vSo0$wEoUAPY8JIbA}%y_TlIH#fkbQbRwO;9U0|RNSgAm6xFiP^U$zG#jFzbAT8;5I!<emRnB9G0W#Sy1@?(AS$1b3MO+DipS3Jq28<avLFjj0CIC&!QAy#76;oW(3Tlzp8l4MM9SDZOo9mUaoVmn93Ml@R81!^b^8Vd0lluAEIr$Hhl*Ck=^vKFm?@EjSmClC{ZN%4^P|45GWXeKhDv2{UcOe(=0oKgF8!i3VHB_sk|CZ-V56k94vo9XJ-iJnxALh!7Qo2kw9LS`iIE(Y4#|I}bS`tYWr?2F<aYZVRV`9hvK9_Yjz^cEr4B{`*xuZKRXNdOMhDZ@vIw7okZFw43y32C(=$+AbO>nELyfcC9)b(q+CyNr-R9$J=@UA4rz=WKS%i3(YAzz$#gr>?t0pn3{z5VewC8gpZROz;bmKGUP}epB{!<m`y~8|JkfW9~cox7QW^3!m<l+*ll#L{qCN@v&L$Z@L?%Ku_;5BI^iC?=!%u5GFB;nT<c_of;-HF&xaUlJ@D?b=nbTGG4VRaMw!DWq29|L`fpeBFn56DUvYuLIwXaVAtv;ZXDcS%#4xceR?tP|Z%zV_uWVUx~;e{?{LWwr+l8cgwQ%h#p_tSS=u{M!)&2vWJaEz+X{)Ke?RDJcWMgz`T^DwR}8O%aq(Itu)0;fBvbMGN?FN&!4uWD-G8jlk=59@?1t9fI*$*6)Cbv@f)4u=QDAvaCQGjhtE%s(DjQbK3O{1HW{z2$Pa*9SGH;5W*u$owbC#cwPxN5q24ZuEeq>KAYD2rWUs@zV-V45wF)*UV_<3H2Hd<hqy1>?_szdmRmI1mGeCY_L$<5^4hyiitX-!{)C%aX}C$<@R|FAmq#@6!NpcU8*#A@+Ih*S^}jn1$8J;1d?V9^ngxQhmZUnX9eMQWz}Y*x@wt+ub;&la;04!20~lwvjXVqM|7=t;Quge#i$C$>4Dc4Lm%*j%YW+LlmZL2VlCh;$sr64#Eb_h4%h*RpX|nsu36kN}iJp}u{BQX;_bkD_ac;;$mv`BO$`1CtLp(FHXxt}5ja-pogN8zzTBg8a6@4VZvQjkB{aIn4GvT!Co-7rCr)ImVuGXiu`B7WCo>zYG2}xWRhov>>d<`0R-WUGOR1>eFvw4LETo<A(y|-!v^^uf5*Gn<IdQ>sMApc|9M5`8ZCkDT=vF4IN&D&8cOM)TD8Rf-o{a`FD%FH%~I?(Hqk3hv2f>C!sUbZHiIHj%F`r5{FDUu!LbAz^Rm^qByg3j@(wVnAS9&Brem?R!fa@$YoeQ|H9E&l+^!yE0e?%xn*HObwy*AVVq!rOeLnp0>cXoE-djVk(_(JgpRnSoC)#;Z%ErNmP&1edRV`p%3<2-J>syb64)+Y~9-eClg)5D%nF_{Q<1J^!{JQZZ$#0V-#Q&MTYgyUwtk{-~mgQ^{k}ASeIBJIi>vuM3++pyn1jleJ`w2U84_JseFcRbe{^ZK@!+#f6CYCU$KJ47!Mddk$^q!rw_athXJ(A&)p1nm-qn4kE!ms;#bk?~KaUQjVDa?e<Htev9`$)w72%{9U3W69d6QI;ZyQski$coZQ$yNkyf%nMx?71F4NqZ~E=14F4Ve6$~lq6@2ZJN`rBO^2u3i<5kKJ_1c}R|AGrqC|1n^$Lo<0c+~&u$@vCDE4AiD%`_?!G_b96C03?&>2j;GIz%RbbP|^QpSU5Ya!!gz2=Oj|r_LUVm?Qc&)pGoMQ>;7C8Lzn(%HDgIo(#5K=-GV#X1JPyOBl7((1*)yNAeR)U3-ltMD~f%H;dfwY64`adbIIY0e_4BSG#Z*IP^Z15)lUJ0By*GlDw4hkt(`NOaSv$(R@mn^OB-EE)!HK0{rpusqJtk#n{ff2gn3u$~FeH+G^Q(#8<QxV<HfDw1TooKf#lbR+iZfQ644~GF(=)rYiNwTizCvug}wqL^PJAUvSQX+X@GLfsUk6IO0e3HF-vc3h;2z^|xxLlR(N;@D6jr?i_RBSan+*KMuT6!+su$A5l$fHPYQG8ci6Ns9}gbh1U8Kg7boD8ix|{l&flTaBRgud6a)Pw(tqvM&NqRR~2Hz>vx+)poNA@aoPxl(+hf>5S`b3Rjd=1!(|_ap|LS*1XcL6Wc*tc6o+EkDg(MC=i(cLRAAt6Q4ue;ilQ}#u1{p0N;^D2yPY<pVMA3^#Bwn^4KeeDB)0I3ZE|duyRKZcu#G8+z;ZXB1UaiI)IwVV8Z<REKQBlhqS5Eoq$~jdGyrIICz)>Z_yTRUyIwxfH}`6~wL0*q$1+typ3Pdg!Gg?nK&L;XfX7X3G4Roat4=(j&&PjIVBP1K^?n-4$}9eleKYCju$qL4sQpx=njB*@V7td!M3tO{F%2)}FW>kBw;+DEp8!8=63GM&yi2XERw64q9?HwHydp8^y<Sw}<^J$Zw+1aHQ?@rkyIBC999xM-!y6j|AllftxY6ys!KXQUs{}+SQ%&TfuZiB6jh&|<LMqG&%9w?ExDYo-KD}mwT)E?7skX#DqLSaQC1dB*L&PF^O_up+QC?Esunp~*q0u)Ph?E*311n0KS!dj`WM|gvI2-1$BP?BU9HEA5hs3O&Kq9vp4%~^Uf+RcE<G^O(y^uN(3SzYQ#0}2%pouw1sloueT$rZWjH37$){r6$j|sQRk-mQv9mb~F!yHa&Q`RKhD-a|{Q7AUQngAdPU#l_l{2g3cU8B7URWf!AZLGNFe6bh?mqs&WUz`O@G$3oo3M7|e2pQFoU-uwh$O<CR&M2VTLIDw|;W9UUIVPuja4QiDmE;hyPz^Funke`f>N)yA1%GZnD{8_jbE-gB)Gqa!LEpNYbekaN!s{lKVXUhCx*U9|1Jt7c3Zo1X6riObIbbLNz{iS+lr58DQwYEr0T%%t0UH4_vZ%VXv?||HUrNZuR;A2WQ7SAe&7xolk$|JvW|;R2?MCimB;$s(#2T_}LD)+=WvI@u6e}ZAvHlNm(Ye(RbWB|j^XDvKs$0ZDY^AstQbH%3lY<_o@(Rc&BMymQxbf7tjiMb{Y=S!FVkM-%w0j{lng>o25s17ZH_0r>8bd|fV1!?0BnsQ=_6Ve?I3<n%F?kZgsWZ<^6_YyYwjm@QE`J~Ix?{nZpWz@TSDB1RMIe_gquRDyAqw=SQ0)tkwsrbTD$c0k=sF~HBz=2zV6kqw*D*{ZCKo42jKPeJ<o)E@F_mjSFF{s0&<fwobe%qeVq${$7#ll;>PNXbCv&$u$@0EE43R9sp)#qc4*?S9r93hBYi#VOT+fDw8^*=+3H3;jOe7*?Q8*qAZ$rh22{Ph|D+~E&$i@*-il`Nf97Zt_9jyz7AP({<3^1U?a2mnvl;V=5?$9@3RKA*DA&dEB=DNsyF`Ph#kP#`T_I&DypQ}htJSI$Thm1n<jzR;@>CyQ>tYM#SaPw0fM(}_nzazpP1>>YHijZ7_P$QmUOcN+@n|1m-I!p_#F1FArie#xF(^DYI$@vj{5boQ=?fkNr`U7L?s|cA<g`P<SO6U=YIskig7KewUME6A<AHrp>Hb-T7bu6Z>gv&b}a!zrCKH7;H1Du2kkb%2~XXLYV+Z=gu`jMD1{9{HxD)G#hiH1k}EFB1rh6|X}d0?Y|VZ-SRyoe+la-r}UhPVu|h+=6hA^Kc@67D13Y>WCri3cytaCBg6bB{!?Sq*cTJ?OjMJV6%Hla4D5q1thc!3~dxq-==U3x!Bd1wW>H)tE{cIZlHz)d?l^e-=VpX2|%04`J1dkaqg<uqSC5g*0`%btp_uM0Tv2h#)oVp^C;V_F(1k5HM5@7SZ2v7uML&v0R*(5lJk<Occz_^M!up<Y`Gh=8eSAjPVV!FbpHYs3fMLU=(JtUTXLzDDfo`k<NpYIz+1@{-6f(M16e|2?<HVw`QJUh^B}`J2<Y8b#I^<DwPl*A=rxODEuO;cqn>Q-78_?NFp-|qI=<3WddjT2u|#b9%)ES-Oew>+#C91c2TT<kQo9U&g>JR^ru2pl!g?{3l$;cn8Gx&u_bIFL)jytYE0FRo-ni`jrf$cb_Z^;7)4Rc4lY>u(oH<|h{#&DmsVyby+~t%6$@gD%wxka;jv{j2{Qu{gq+f#ZLI$KM1)Ki0&%8iztI!H>>j>Y?xvnc^2c0)Vvf%A!&q3@<9cKq4K2ayr*(}$ih^$XRPeN)?ZH);GX76D=4}47E)Ojx@QfsBLAcfaD#j&xHtSS6?PbQ0_x{qZkKZKkV1!+y^mv7ZA_OBJ;_xAz;C)lSS()GnL2f!f_|DuG^I;+(9tLvu>D1FfmV|1-nZ`{TLS+3TjOQ5^o<_Wv=Ejz@GN(g`u&m?6o4K|$v#-+F=ijA!XD}Xzo2V0Ji>=)OgM|qoNDL+fVNo8al9r?gbMO%YSrCkaAq+=Q3PKrTh*rc9MI;gt5uuVi0CH-J9tGW!qZMINTjRi94y-y2e<pb4fkQNmGVGM*Q>ty$W1+{gIOUaV1QK>}nl54}ejW$uSowoyFw&SGr6zKYHP3X4D@bb<ARVS5R6jKDk!eQ@R9GRFV7<uglgHZnv2Kxi0Kp>;qVGkXx>?Yj)&}T4TdyU<;6$%O&m-9gPhXU^>S)asL50I50Y)MXoeE9B3C8hdv&lY9uM;`!iEhT^k>Q$TzzN<lW6hY&o=^!*c#WtTE07H#?tXr<Ycw3j?EaQQI||>1dmFX;?n6+OV>FOcMICY9-^2Xp_D73@1}cOcR9AygpSnNBA8Kw?%-J(Z#e8wplJ6%czHoSBYSje%dE-mJkTe^uY>PC-Ciw5cqh(4@d@Jv5gKK@i0l@EvbE(T{$MNM|K-ZrUFz%SKB*Vapk{|I%syY6MvE^5wC!=EP1&v(YtL>%+pE?S<IVHq5$^7kV+BPH&38$9R*rJjOZfF_h<Tg{6a)SJrWi?_vS^njAWyKYjabxG7dQA@yU?_5ZyIQo0>Qs=C%{;?f;ZGUIeg6VU@5>5CG<65xe4vGbVv&b~uMaB-gm!t0rE?@jf}zGS?*Lx*AonR4Wd26Vejo0Wbl^JwEN%rCcBmm2s#JcwKxohwrwv44yqYJ}*%vCZKGrL%BmY9Tuc~3HQk!rS(Nl%cVD*|lG^s0HeN^;+@2jIopisq*E1l;)kR*{wGq@%92agA_iryWD?i~9G0xL9DfsfPJbqJ*>!7(EYB(H1B)i50QERd7cc%GQSNs3N>@_mvPW}Im<2<gx>t;SvdlR*oQZo>Mg)jzDs77FtI?=(QHpeAAxwY7DDacSQf;`5jh_R%r$YYu+K`fWbLlm_7J#inNR{Pku~Pv9Q#yu!l=wbsZi*w1IQD>v+~*0X5E>C2iZc=lC6X>PVZtbjJedzVH5)j@tJAg5|HpU|`)8sMoLC{2MXs9stC(fnw^Cp$PXnr*f9XVr^jy#*LRe&@<T49V{bg_@MXIk1Wi04_~|(iI937mfkK)JztN``K<`dq$L5%aO+{d}lbsD0meONy9kAd+3-5GATC7_aXxQkdGJdSIVq-lK%Y7D1B93m4Z8y;g95&ToFQ6ZS;dTmAR&rDuBt@jj{N-B+cUzLgjHrNw%NTos<MUknpG5Bl%G6-b71m;<aFJvml6lZmTFp8M_?h8G-E_lOo23*7y#*HLv-7P#X7|Djon_|3s~_OSQaFTa!-~UyM6$izlZt?nXVOpP&K6lo9R-qn(SL7t33%N5$2N$LP9BXWoQdU{w<7DxL{iq`<SP9|e96`cn{W>?dHu(}38Lf&~`*wFyH`GPh9{oup9#^lKd_1sSH$EL5Q$H-mgZ{udO#wJYnp+<@Ih)}PLGNALop<Q@cf3-Eu6KwzJ?XZXL_#d2Fi5m$fSG(MOmUC!)SI$`Wq2bLR+@FeXtT#0f`o{!LW7tXJSV4lQ}V<F=^fMkUbwAp;7#;$%1Q^V>Qx$YMbnPKL_#l{!@UiS+BZUP7r%9|v}ogR?3r&p*CL^C1-)KhzTUT%)n<;9Cp7!qDD5vaFN@b~J0@2$ivX+j1ujBXTdU-x*WM$yFTGYxK^DFkv9%#06<c^@1Qnq-MBYc}g>cjA6@1pSuQgB90qYP9Oc*k!Kp`64y!>O$Cbd(fYRJrDR%O9&Z3OJb~5DFvqk=KNhCJ*1P3FL1S4rb7tO*?Syx{NWwK9Be_OM4Z${CK>&eatb0s<&Gpzh{&ES`tcUhj+;3KN++y`Rf8y_WVQqri-B6=`ed~;O+IyaZCLEmG>pm@8!*sUs{Wwp(oPP2tnukp5HzvBt>gNGh=<ns-e+D~J+*gS*bj)Dq)MUMnvu6I^uL54#y{_kwmo%;CIrQG4N?X5t~gwC?x4y<gkwa@Z`OmE8?%>e79qQW?de2P;}6>_lmX4~2!`rwFy>t!1A)aRQr^a)AEA3f%!xl)HA$WUIW;sSK;8#R-Oq@3ed3~6jPo^;G?@1@5es~RhJ^lQv$qCK_ThWLs+J}mM1nUc9&`l6S2L+Dkd4|t;n4x|Cz`68dcDsxp;T8a4<OnjcLb}!)$0|=7-jmWS_An4AL77wU@=B>aHjho9|`=P5-JO}Kp@cjb_EH6aXflERje}w0s3zENB`4ezFBCf>*L+h)$uR*J4Uf2-fulbw1R9xRu09>ejN}eoZP5l^j74>1JY7ym3*GA&^C2Ak1E8;CqGknA{Z(0?S(2jt($=vB!Rp!q->w*pkrZ&S#{IRVdSw&lb4yftIW0&5tiyklNUzsSb{;9Ac2_p)mg)_75v3iz{ere2cU5xt#D4*A|C-$N%V5-*%$A0z7KM3fcwVL-^G#QXiw=~p+Ai@ufRS$HL^=fX+Lv-kX|6VTL;e|uMS`ueswy>Ml+(PUxO-v{7MjT(~XlUv@x5=GSa}}7+lIk>CylxtHp}_Asf3Y@gB21!6{_L8OG8vStN}9y7Wm?^Pj8yXv<*Jp{IQDEeZag-@Q@Nf3zwe>#3b2<1Lq_Li=O*#7tkKb@nqKgiKg_+TK4ZOqqeeaJLou>UArI+Tl_H2(RBZas)|MD);cECj2Zq-0Z0^3(<unYw4gkO+z8Yszzfy<tSn+8b=NLQ?XXl_XMN5a#17sY1EEu#FEKVzwvuZoV*~OBV+z(s60nO1H{Q(C+@(Kf1v_YXOwD>(0Jm59XzZ8POaaAs!V-+!JZYvKP9TiJ*FNlj*!tiMv%x^jLM_(ZpnN<Nsm7cYVS>j04x7&;9P9pj!k6(M_jQh6Cy0r55}vatlwT?!m`R|h_e~`amhdGv381&n|%rlY@DL6Mi-a>7T-=nQril7i?A{Juo^&><zM!TaJa6q!utr3|5bMQxTNq-T4`ps=ZO-Sk`DTgaeaXp%-R-~@t_22&GzG>S9bIrNV)n|qMXgeLRA}aWFH|3atXP^>9vv18Huj;*(0@upr5V!1$*{C<}bqlx;DHUAUpl1QI@8j_3KYdd8tmc5bm#o_X=(BRtlyGTvmqqg8k|qOzjLak>zH3l0+jd!qHGEw!9KWx9o(}&q6qdL4>M1Cp6mN!W{Bd+~Fk4A~b8mhqX*in63um3)7Is#|?#lSK}q`#mnN8&Um<7CT`eAN2j=9Kx!#|l_K?C#NH*OLNAS$jkP7?c_hys>V)R>&Em<H@HUt=XxeHUMlmNw^XTa{IG$)FUSzC<Pj60(1mc5$e~&F%y^7jGj=AU=wgsiuH{l<{g)YMq(iH#~+NuK>DJL(AT5X-wgBrTfCu*-n((Wb0JSfVmH$QpUp~D+Mj$&EniZR;0N#26QuY0UOz`BF5{|fb*Y)V_SBca%av9b|Qx&_h44aOyH2<7)I--3BSnEdBv0jxyN|1EVnzRJKVXQo3)aQcrk#=1JPVyU5<IV$`5WSt9q8{a@Hevaj*CfvKS1fh@-tswToJXgkIMS3!<{0lVWFli9y9rc`W@^I0l1tV~6uIC0QbP2?~GER`#TMOV50jGTvz62^5Gz+8XYHh7}qWlmQOkM}QYAK?1(0*9%JuGVtbzKXPH3fp0>%%2!eY`(l1b9eTYEgY1i0GTnKU23;^0+aAFHWY9$Z(suScg~;M-{J&=%ReeMMs}51|sN6(=HN_(EjucMgFqVTq|$8MH6j!v>adiHBTL>f`!XU$M-64u7C)e0-+@vXjh1-CY1-V%gRQcV^f9I0%GO^G*IW)AiyEP9@te@XYmPczv%eNZfQ_|#f{-ZHuhM)!qnf#et7pSqEhVAttZu`1#UU>Breu?)t2>LaH#rQ2$#16v8Naxv<F%A11Z}HuwYgl9j^I({H?s}Z7qNrEZIEVkNy=o(kpDSK?1(pfCZYa7-kSGNkLyhS83+vAuT+&+@t^+nJZ4{LckZl<TfCfY{L$vvubgP##urVY)9A$o4^#eh*vB-(3gcuHoPUylAD7Ug9>c*&*dv7p@-QsrRd^C?(?v@lU!V6mwP+X75;4oH2<(W^sL)Nx}0F{{<<SgCr=RG)!Qr(auTP&sjsjIp<qSyL$48nqc`@Un6s4Tx7Tf1frvCAsX-Qv&m-4li#5DfKT7Tm5{EW$i`B_y^T33UNFJxpJ7>Ui8^9gGiHX(Ml7DR0XSxfY_YUD+@_P~$c2!8fsULNrT_3`pLedTFDJo5Dn{i?n!{75~yKZPuG?-*5L2M$=r$-4Y;OZ<)d|LTT79Kf6yMe%nEqd|Q!1KHf6UC#klYLih%5M2|J#Qpdo$NnlOjuM!8Ki;sj!K^KocF>h#diMkFug?;JkST+qhDIUv5?qMXscz$ZH|Ewc}@2SG$%{PZ^5z9>!4;VE|L@DsPhHnY%Jmw*-<GY4;J{P@u-4RrX1we0kInlC%!Q9%^o)d;>Ea9@!(167}VU*dk_wd2bKpkfffIuCfjk^_fs}RRggkQ4eH8^i8e|8J{Ad>#NBZ!*GN>C0_8S<%=kyL<CEhatIh*g8P%T}hy^_~8<St4659jiSO`&Yxk8Crl9m2MT-l0l->>T(e)HV%Kxq&>itI%XLeV@p3YsGZODXq(NAwQe(#LimkI%95T`g0@NZT<yzCZRZj}5wCp!9zqNjLt1+KVBE2-3p>>E1e!GdjPc)M5WC_ZWs|yu%7yXlUfdNp<<lQ6^BLK(0ou7p0b#JoFxZo`VAcmV&L6o{s&7hPkMSe=A`H1lRAjL(%DfNUrESLF0-V9MzBWMj-kS)<m;*42>>m<hnyOO-7!Zdj!OzGRuk?MZz0i7Ra__pHMvg!tL;hapOg~*ews{8%@7)iHpu65<T?TY0l83rMaNUYTq*A4KDf-xjS7~Pml)-Ejl(gT`H~_UAyl~BwszyGxBdYxXl@$HGuV0zs^*eXn%gR0nGeQXa}UCmkNTwO4d19cIyHdFS@BUf_3?+&QvxJwXqFK0@-RUpXs4dsoOZ(06(UDFF5`-MmVztL`EwwB>|P0$SH7p-(i23=6-LToms8XjP2TM`T)&!EC7~#<#QyKYcb$E1ekxoGs9s^%UkaeNLOzEOZ>I(BA?YFLDS&-6F7V`hW0!($DGhV6n$15LiG@QcdZ3}V1RoDXJgt!V59I+2QY<2QFz}xf;l*sz#)YyGzyp<N#0+~X!d_Mnr(>#441GWlhVhiK#P2~uM2Y)b-Sv{Z&JysnRuke(>Z0We&Ib^%gVbP=m7*@0Sbhq6)LdOQ97gICo_;lYH+Do4*&oFWXNcAO<+bg*)1s{e-oR~{tx;O<R6?1GyzWmOaUt8>Q&ILNXop#TCytd&^lK_K2>PZm<A&%gx17jrhFbx(z8vF=EBiLC=m^W55@%#qnCh2gu?^f;?F?i#84vtr@7dgZ95y+5Ew`W2nfgq8XCtEbR45xZ*-x;>iy^YDS-loia6QOz--8fFtKaHUt?i>LuW9Chh{0mlB}3+Ot$jvr#7373Wf^v<;A+1FTHQ+I?mkWZui{f*_&&7Dem4YC;mO>o-6+9wJ?zxk$1f=_FlKS{En;6y;#{s{I%WA{LP%Wmb2F`%wEXMs~>qWdnLQGuYK-j<mC6o{%^(P<+w7{uX8=K()>$N6|Z%B?|a>M`QC3gqJ18&JMKP(Yn7#|`F)<wjk(x8@B4ABX8ZQ>x^~`P^kvMy-CtGqQ%q&l{9^C5+=u_`5j)%zl?NP!Y*MC5N(NcR(o9x&mQs-y8}Y&VV!z|n-KqDz{1nf-8XP1VDcwSr_kI<E)y28@Z}YSBGHrLe()Qp>&^}%gEu?Q3{cb(;bM?>9Pad5;{SX&6Hd|k_-Co+I*3`6WC$^RzSs2J<GMNmojz!4s<w7*p?eQKW2__QKqzYCvc(7h@@`7`@@BoT5Mo}0MT&vX|zpwMF>-*n}2qarPO!zqaf$D+&9~Vj^n}|l;g}vUnmEZIB%{;}6wN_vbH4ib?{hFzw9ko#-Wzmt8MSu&7h_si8dEvfx#^1gTXZ7S#Vtf|O$){ZuMZGCul;lyesUpM`=};t?ByBR7C`2Z$D9TVsn3+XlFV$)$e`I_-M`uOdU8je*n%P=W0Z?h>On+H-nljb%n9CdEFtkV<w&C!wuub}SKG2dvp!Bhy9uJ3!F1gp2=ZD6Nx-ic@F~Wt#`I(3Mm&=h+)nP9@)phsojoiO_@%}DKxWto0Oyzd9x?NY>2??&N>e8H0p;BQ^|GWF+)lVS-!z^<DBtvaTwYlz?xHp^4hPspx=s+D6(n+Wgqe3KDITVF#=*`8~O>Vu{`LT%@@e-T}&O>;KI8i-Lv-VW$<#w6vy{Rc(4m+3*38h1#&Q+0gW?W35On{4&HlrQ6nY2tgE~(?$%=8YH$IvrdQ&~rcaUhUOLXMq69*!wJi8rN$n0c9uo&3qM)y%P6=W@|~bey10<h@QF&>tuB?WQ*4UG6O@JMwi~vo$LyMmCwENW+)9))99_WV9`|-Q>G-^<U>E=AEi=K^$*>>-sLYtFp9PooU7%Y`wCgdbS4<28ZjxX5v7Ci31TZWH2}|p|a6KAd1w|s|4JVcvn%n4Ivto5d}h77(E2g))FgqQRjsCiJC7E^K+eQNia}~A|{f`L=nklK$Hf{)mTK*A*I6bX>+mR$2dq39twp62pVh(JOB}42(ZCw>Fpu|RsaJdWx$|1*Xd9?od{8CLkvfhFbZ?=L~w9)bXZC$v28xohr+Ogfr&JnSg?*XVyvDCii-#eDke4zV+bmhh{IPh;Xr|%s92agO82EDg7M%y8&ZBqlkB7)K(UkvurP7)j8INt6e6KoC7DGh8<AZ^3DZ(h@v4e}^fa^j;nGA4Xw2xFiVw%LalwJ<mkvE0%7|_vFdG*I$j%3oPV^zw#u+9J8bt^q1xlhY7ZOsm?2G?t;i@N*#Khm-X14YA%j=9Y?fYC?6<4{vQ}+@7Ial&}%yqgPJ3kk@a%-Po?(=tVA6}xvSj?H$t9hB$H+_HaQ@J^d$cih01cL>LcAd?c`nnRgl8StaH52(g`Q}L>>;aE9s00@Kz7zoSVE`By4$9*}c{mMY5KQyn2h^cQ6phV<M}kT$Fho-n&Onf{$|#@!43r2EMga5(k^#tvCA_}E;To|1mKuUW{!JTcvUUH@^reioxo3L<1hl%|(=4-PW%v@=5-EBt%;V2{qLfcl@+@wYx(Ca?Tb7gZK22Px!}SGIz?s;6>;qi7WyW?&SI}N5z)`xgJIqjxG+O*~Mp?28Nce%X$@Qv$0-NYoU6E^93>+RqY<@yvGw8Hh^uiTgvC0_ETH!JPJqdqX1w5py;pNJK41CgBSapJc0m^W;8cCoXcgFS};-3PFA8C`Bz|%6o&&2k6>Kf8^{CJjCMoRPNXNp$K_i+3wc<{#175m9=mVClm@Ui~DR~OCeL6eFBA0ZzXe<*B51?zIx%GTUjB2fKA>dv&0gHjq~B08vfo=VA9$CjKam0;EuiXx?T{h$V5_KFkm3h}vDvD9KFvm+RK$Mtm>{Lu6}zn{Ue!-9scmfNz_`OOv54rq~TRO9pJp6L=d_^oMbupDZ~nxb%7KFFF6*202oE=aGn1~6$;Ta&v5I*FHs__GHQ`L}{hYY%;m8d%WP9!#|K#8i8b17c9om{&<4nIdf~a92*nLR+KGKm^}|HjkVNbtH;FHC1D!!T@{7KPBR-u&FYLjg*BCmvFl~T%A^H^I+*2`bxR-NVQlJ;MB%N`&B$0w~;iyX$K&*!p*sQxfn9&=<iprZKv!imZN&!nF%z)8l^Qs9ll*K7B)o&u%9zN!|GYzTXC*c1EMpC%M5c7SlZ+oVK`?0#qiUmd0hM?o%iYKE$NhLg<@9HgAe_;y8D@`Vvgi+DF6R4kq;gLj!M#o!1Y@wk@PQ9xa#PSq?F4i1;9~w<VLX;Ey=V<zy|!(r;RJgOnZbe?;N|Y+l--{|H3>$`m+;GP!He@S0Ta^VYm!Q@Ch79FPKv^)lC5^|Cw-|CPty6fUBU`$?mD7|F0E%q0XW%8d5s!%sY50a~-w~5AAjqH?x5i8eyqJ4ZkjT1z$LIR593D*DWfNl2C^B7w3F4&+GA?PX`ygalg;~tU)6o1D^pDh!@DS&vE93GsePFTCtZQ`<#QdM2p?bA0<?sQnWTz54p9!B?zuMkLkz)db^_*YNsL5xxmk6H*qz^yXR1Qx@s2CG3LGLHmE$Mqp@P{EsV|H%K?YwCTphHySr}nMc0eptYD6PLP|t814YV5JiBmkikFVsDU4kOlM28hDi<#CDP6Hypi!g>n*K{|0eILfR-Vg?GdLViZZOQ9a35+U$2PUeJ&T4*h1eUeDMf(sQX2Z&uo|F8FvQ_-g-Dq_R4Lo5oA*#DC}j<#o~&VcdzA3_Us0N2b!WU2qH{uDB4Sq({piOYdgxyf%^27t83R0~L{>4}!E{bod~F-JPyXZ^Y;MtB*-&{wD#zr~lsS%2WbhOjcx2Is&DKKtIQ2U~Mi{SBVKn_I(v=_HJm(th@pe?Bb#OT+nK&7e3CfH2X+}0OI$y5rGH!XqhGgcW@pfAxUOvrMKL=4819}DABSe&;2KNkdOLw3T(IA?cpF6n_4a!R2*V`zD;=wZ+bP_U@RuSOJ&JlQo;Vta9jpy|Ze$!nQxvHp!5s(E?0Q_%Zp!tkQ-R3n(&>(}0L4wZ9T%*Pj<VKce(bxF^*q81oBRu4%G_Iy!=`E0%&;~gN-AB~PfoSG|nGWX#tVPZjp#Q7Yt8xW~RqPk13yV1Rjudoc7fS=lu{~K=eJ-nv`P%NVGU3^|C#l?Y&cu4W1mQC2l-_Q#aW7LdJVeBpnzFRrSPS2rW(EU+4WI$OY_dscfzLMsT{2dkq{iokZ*WI$1xk&A0|9w9(-OKz-<9j|IYv+aG`zBkx?Na<8=2^V@loy2?a;@c4-^yhVpa68+sKNA%m{Y?UGPDHghJlJ?%d8or0vAKlOjShjz^)KEbqI?Gy5`B35&`T_T#wXfL5(p+PZ71*?=8fuLZmJwO|Klbzi`LR!sC>*02Ab5EnvGegjClvGjjYWw}qx8Q47kh2EC2xfCj-X`T*Zn$=0-&c*$$E@`L`GlxbaoMQZmz7*~W4Ln@cdXZ;z5al2^#NPU+quW+l`FjOoIUOFrRIn-^TvAiZy~QvRha=t~dh94*h{X%Mdq%QOy8)_3(l`<`?!_j8P;b>d^@}Wpt8SGJ1H6GP3E7TTGd)4e*@d^cdu>#T3<<G(#G|}E_gkB5u*Uoa7xU>PXt;1fEhK29;Xih3$h)e6H`p^2%rpogG8y3GqVsUdpiZLBO&Zp=@JF?9`;INLX97P$9yZyVH`ZXuKA_K57r5aoA!PP>SIIPT_{39Hf;lvLIpVB1I&7LQua57l><NT0<C0Lhwgad!8KHDNe=f;R>h|2mwl!yFl=G{>`1EQmwL+_6mOF(-{PL9FECJxD_jsp*(Cg$FjGblv+a5}13d*F9?C^@3xe&Su!7GxjYDe<DkvLXqcxV<2XCX<Dn0))iY|4BmzK*XH>ERK?gVV=Gz^QAcrI~yz6Z|nh9)`H?<Zht*4lKQC@!!Wg{|$oqs4q={jz(Y-Y*tNrM$tVL5FydbrR#hwxJgPvjkJ`78t~Jy+mL()?09eLVe#_M=!?&30pn}PB*8fIyPfReP*Lm>hR?W_#LXNd(v*-*uyS+p^eEDp(hzY@gJB_FI=Q}6FoN!Mqa}OSzcU1z@{R@(QewfR(VPowu{6XS0WGK-XXsw4&W%2)TtfVi_zQ6uoDP+XJY`ReLK)Qsd3gpF7CfK7{_k)F&70w@;elNkzI{VRW*T&la(94Hgo9Z|ymYZgLXAEmp+p-uS)!}$>{DGu46f{5{@ps$lV3F_-YXGUP0^b4RW8~VU3KtQmieRr!UD89*AG$d12UyF+UJ+Q%29^f<=>-M1-+Hr3U@4mCrl;anYwiLxTMpe(6YgkDeH=;1(dXjtD3?_C_f!Zl}=2{jlu5>h<>BCq2npR*+x%@S?&(=tID1IhOv{e_{srQ2+zLs0q1(fVG=8h`LGA}_P?~k$z*<Cki?xCcHaqkZ;MNnYG{fh{#(NX<Al7mJtfuklnLtzJLX8w8|%2ZO$FK9joFD0@EdXnwwrQh_E6SMV%0co0%ekHdTj)gnK@GgvepO8tHMRzI5ysgkQ;Amm+D5fo8m5w;o|!m$J+nbafrjOf4PnWFyMWkfe$c8a1+2mH^$<EkiAz<60QBMWJQLYGHye{Rr@4x%nJu!lDt$uuRa074^j?nVDYG#B{J#|80*Lc*A8Yl^-y2gB5l~G1)cwf*VdwJnrod2cJ6jqhP>s&V_Ik|D{!YT-uR_SZ7PAu=;%Y*;x6BRYV^Rxq)P&4eRgS3e}PK6hX|PN8P=(+oN4cEZVJQozb(Yl^O@37-MEgw^(Y?Zq8P`ho_-{$UyXj$0fl^BPS<59*eyPhUIJ&?i(g)YU@7i~jU8yO=ugi{7GIBHt;-?tBeodn;_F(acO(Jf1#-6<+65waK%?R8lV_zt)G;~vE1>RBZ1du@pFc82LKa3EdZBanS<)sOND2w=Ye)9|r1B=P#DEWTn1^PaG3b(^S0n&9WCdSpqMj4F>B$txM#FV{7rv$!fK`4|{?H-Yeo&6pbs5<hsOL}4drOmHg0V+o;M#c06&>^Hu`Gum5I|;;E$*mFODRM;pDB?MsEjPB>m`Hcw*LujEDT%ckf-?*fghqDSc--0=8icMb#t|1W$Y%VcRdGhuBDzxp;poWT}~qT-X+zlWVGKn4%&>in{(atiQ3Sy!w)SOzz<6@jKma9x78+VECT#~Z-yIm!A`&hrbZpOaG^lL*)BkEMNwv`WdZAu<OBq#9$q9c+5N%x>2a9YyWzV2^YLrV@@>twb`{w|F;jgjux3jLP?po$#r*|g3w+67e~e5WMnj<Dl!s)^qKrVS$i=xTO6yHDDTrN*7^YbY-5NECK^&~_4|i}{oPt9yBu=oiE*Uf~J+=P)=dc>4%@!{4sX0xWSj0CuQoMCiB9?{`C9QOGYAl8qWx1`gKG=Xs&D}G*2#r~uAeRAUJjiPpvDoOvfmD_M>nDa%JfWwUTS82($!C?3dyaaMW38<|JH&&I9CNJEY+fN#I9oE+xeOWGiIyE1M_T#Pz_hQV$|cm)sXV@;;hI=o?$}IrpM;tmrA3R6$0FesE~Nqi52|RvHeMzN-@<mr#jvD7iOBUXnoTrR7$JJ-K2cl&v0LW^1`|3Rr$S9o&9*7@2Y+o2yqlN%1JVX_ffXxOX*AHf@hc|miS|oaPHfI2HL}w{Bl>0Om`;O#DM?vJMVE=1b;<P8&m)aBI$+;v#v=d^&^(U$<}ZC<iNH^bRe2LZoxSWWazbDNUHtIvw$%%_d)R+*`v!lrFzj>1`Si=9=dK0Sl^7gZDO*_<se!~}#LlBM3MKBSn`78<whR?agQg=T<18%oB*5tZ06%o4<1OFB$kPiYGa0q<-l|j!$Bn>CxV!4vOv~x~%8+`!Ydcw%oA(04WXkQC{>o*ZaA(m+73I!#VK#`nfSp+?Ufv{pe5UcMQ?0>CE@H(Xh_VMk2(8|wAp?P=TA$|WG^tf^LN6&wP^7w_dlC_DQ?}{E@VErG0>VR1N_al?FKg=HFdTxlbDUt#xHV8-hD2y&+hi=3Xj1b*BN>;;qkhz3f0&r-y0t|Ee%Lr^c|*XVKiHHOSE>z>=WYfAjy6iQ3zv`p(G#arA&Bt+fjz@x8YW?9Y?+0Roh|}@f>|6J%Uk}>+E-3sGK7LYHR4+Qeo_o5an%^%oQVrRAT0<^gDq&5utsR=h%F#6jh_Ni##~_?XYq;!?whLdePMLeI8F>L6qrlmPlkst4FVrIdmSr5=55VQ_4$H0M(|VND|Ou{gujw%@FF#em`1r6;M=<8G-9e6@q5B`YOJHF3V!#pWV)6QOZ!kmY5DCf)WB49=gp#%q1E}o(tZIm<FXsRW<L|$-Xw=8FiK#3`|ISa)PBDsw4CN3Rv)H)3i-)?EU_X?+>aaH1wy;VFt7OF2z6*=jq;7>DkaP0AQl%RZI1uc3A(Fc>BbB^pfl*T4Jf3yYVKLT#iBtr1u-$?Z3VLl<ht5|=;_o%wFyp8mt!6UA-O?W4}N`+89G9>BTH^)mS50U5fM)uHIMVi?3h==4xC>C6h^p%LJ+e=tJS7)W`tr)ueqtEk%mZ#lXQwo7z4`F-cqMWd+By{?Lr&mz^#$*^hbg+&U6Y<o>aj3tQ8elITw6V#sAsptS#!Cdn*{+a_L^Rbc3X7=i;GPb+!`^4At(Hakk+9j~Zh3(kMmz^elC*Ipf;vnh+5Gv%r?jG#dZ*OHL5I7SaKozz)fHsNf0&c_sb3j|p#qs0PUkN;~siJ59vt#Zz4&4`aZhK7LIPhh0v4T3OeE2TQ%^e`i{%3vK9<(-)HRn~%?_rWl=e$Oh;3GWT*#$9>#V9z2W<dk9A>0yg@=I!K?n$QGsX=szg}O=$o~se*)wdaVqVwr@0r38Wv5yZTB;0rev&sia>y30e=IGdlt`^oj<5(I!At2IO<Z$rv9)@R_a}VL`?ZdDTFy4=!ms8Jr)~8|4HAn!rZC_keqqT>sz%tDP**ONx!$LT!O%S!p23M*@bn@W!TIxFw|X{~uv}e3-IUeuAXeO_d8L4U4~ug{xyk^0tdok~2!Dv!H6rCL52KfJ@~#bGtAq@TGb-1P-c_(Tcv2f&i4D>bt3i{U*kE)-=L*IGy5}A=8N`WCczr$O}1Jrk<7avIQbOwCl+QKNbNYL9wM40)JH>c&umvI@kwx_;CHBR~Ci&MEJ~T8RkfgsQRUyTc=_qS-J})LRPAH9@Kg&!VU!-8P+`J9UZrHVM9=yS{v|8%seLuR@GRcyUh^!TLO2aPcCx|{c9uJ{cLPHq0cUYqK70d*f{qK4*<b-M13iSja4prrZ0&i^+u5zL`h5RpvZw)ha0b5eV;f!Rh?}%Ik?=;LBM)5+bxd|p_F&7Xjf3qBpRXAP;~`F0>Z3HCdtUz1uE0v|6vZMSw=)FMg;vo(Ny*7G+R|z4$B)5w(}TW<Uy^VZ-;lx1Lp>gmi3H0sQ?bEp?@ZN8gN?{K^2*q_qd!W9#AbSqRFkp0ukHnGhsC@t>+J{)e)tGQFm+f2i0S|OD7yxX$zdA{MyJsNwM_-wvaMvOxPLUsmgn?Qi1F22KJ5J>f0>NN~V%~0o1*8942P*vK4Uc+Z2hP2fh|<=Zy#ofecVZ>;*v|Lp<ev1atk>vUQNRWEbIVABYbddq%AgGFH{hJ%Q(d_$@xNTslKbk<cIJO=^dVr&?eIB8e~*y~3TwY~bw_d?~?JJyXS}P1)WJL80l^3%^0=8P21K+U#TDQVqrn4Rq3{S~M8epPdeFg!khV*ddz0c#^d7gR#(935+8!&3d7sQ=JM&?X4Z60Wg6{2oZqCXNE2q6!8f3jIM&{%Xa$*%^<9yGs^DcL@B_bUlR3)ANKHp^|_XYEIO=A@j@{LJ^*098D8GPp2H<p@OC>95{CsCvZDW7|FZLlmaYR+7GU_;qoFH@DY->n(nj_oB7L<lA}p^PoI*g>wql^t`kJjm&%OY+??J_~1v_OfpHUVc<y}Rp4n0n&dxR~*S<8_bo~>?pyi~s<tq#;)9Wvf}G*~^~FRE&Ic!puLRIuGc?Xyj~GVtmRxY`~he7^9<xW&jppY~aD<T-3$WBd~dB)bRjl-kG}Fo0n8q_qdaUqc{~tV=)y!=EI;u4#IH+=!_)6e7*Pj&2vBBmXs?L}ueiTD6bM>^rT`&M91Km*Kb?>xLFtrb5me5J2e#a70*?X<uw?a2;|5wtHLDsM>zbqq&<@5->i%ioHRb?2Sb8RRegSwS@+6T%3oF5zOMO-tuexwHhhru@&f|RsqR}m7J&liz=q8L36kOZcKObi|m+C;Ahuxr+ZzYi~QlzeY-cJte=JZHUXlIp3h|wI%JyR=SRTaj>!g=W%Pf9ER9UtrRP9CVChjLzo<-OSz&)^T$y8T<RoIcvfJ-MN+;SO0f<qWtFOJ2#-cm4H--0Kr3vzt48Y%n2Pdd4;|-^pc(ngmR>X;u7?i;%T+!Zpvxs`MH*K<}>k{Q^rT8j<^Wge4!IDXo4v7}DS&JBKiLh1hzfPoV$M9}8V5LCqM4#uRwm56a61`)AmcUq@<G+LIIP=1zT3Z%kx8p5#G%&K%Z6WNDdy6&mB6khZP@(^SsnDB>nH1vZ?!`a0!;1zOKM-6;HZ>I1O^?`QH;IcR4HU;;74NLyytK)UK<<FzyT^bV+F<marn;`Y+X>wm=C2A04f+^oDBPs?0tL;s_hO_RM6P%q5ZU$fiZH!leyqKYlWXbF(i<{$Lz!<b`prL{6tp;-Qw8>z<<RHT=b4UIT8-!@X|gCIO_kYa0qc#pl1ZGvg^_?GP<dK4_2kA*e&txZ2AZxS!T#aEEkaobEug78eYOPzW`|^ugT#5>l&bH#&hqWH6n8iB=Jrc*hE&JJ){^&V>)?h0X4ggZ3=HGz-2}NLz*9n^VK*aP2lME&_0C62E06`+J^%m>?Nzmy=OFV5@W1T`w|jWLM}ph33@x%PgqU+0>2HN^)-@(LHw||p+AaT34S+YMv;_$o^gL6vo8m$O9%=UNd&~gylSy|oDXw*FW&t<Ghz|H;=>g#Wx6rUA>#m`E$N;>7LqV?8^Ln*ExroL>!&-0My0qL<t(nGwGIChbC*<lpQfT3)->lqpQ;3fUd1JtY$ei*E5^Cs726sO>Q(^4hs>lE*8)99YqLrl6e}r~WAb#Cwv<EgUcVIJn`&G$vNM+nKx}V-K^#Sc6l-hnM)6m(!cGZZ1HR<X|hhu_)Qi$$zGEkO5oR=$(5P%%2&0UEFR&eBDqlQxRlOcY@=`}^m)*nh{EK{;IVDaor7FUp82isYQT76D*bF%Z*xxx|TnrU%NYEj4W;ZHOP&4;K{>qyo7Cnk>pQz2jrltqk|-Vb@6^ZForq@$O*YtRixZ?XFJJ~n&GWY>zQ`X7m%LV7(nclz=gzD%xC>Cdq(T%jC8r3~!?s2kFzSf_!+D?>@aEr=CXl9oFH@UpFeGCIBOH!#Q)J@3GzkULi!zq-!vjfxq>k7>_n#-4ORnzYud($JF%aIqyhFnEOuz>dRn+c3<8G!-Nx!2@v2Pw1d>G8nA9SX9wFLUv@wUr<81Q69$e5jeshT5?@sw2!#%v`jU8%mS|^(1uYl65!jiXmVe6!_lLkmUV?8Iu=+wL)6)dD6Li7Al%CpyEK=BeT$ag4ufNG<CsaFSYtObq_3l7UrHNf1CGaTJC|ZJfV@o_<~{=Y-K++<O?p!2Ky#)E`nPpx)oIUj-1Q<WH?LZF5+B41Mohp2kyTDn+LQqpc^;4+QV<)dGa@poycY%*;Z7BE>mHUiXC6u`(w*Q~w*4u!*_Pzz3K+aNR44-@cM$SN2}^e_yMsT7uepMWo@DqQe8#M>wJpC6NDOCA|7AWnBc%*AKN!Q0u>(s54k9@TOTCKVL>80mDsm3g(4QkLWsvNGo{k|3)7P&2=E?H)u_3m`AOc2;u3{4(TXoWzT;%fUW!$lYy+W)>^mO)llQ$clFhLFxsN&9qFb&}epy2@?#6xZltWa!M?rEG3UwE=ba~}Xwq+803V00KwsHo4w5d>HSERt_E@r(nwj!5XQc~2JU3PfNWtSD^13qUJMFS)rh+`R{duS|ItH@Hj-0nq->79bhkf(Rh|hWRB*QVMo%cI#Lv1Cycr0}kVk!$t;SEmxIrQm@r^+Q6T%sNdU4OZ$4JF!iw_Hr{2753h3&%uYP7QFm8i0>QcLg1o5)%pmG$uI>Q_ZYI()4qeJ9|Glfy-PGwATM!epkD-|dyNNfiQuT9Vb8aQUgW8D$=M6kT5Gy8rLe0`a3>K5ru$xJYzaDJF%4u(I0!ZhSniN@-f=%sI(}`fG<PbgKQ{hj4UM!?oSA0&7qO+tM@JjX03@|}jL6B(XZ7`W8ys+#G_A0cP4^iqG3vm?;rp>UCs7XD;ma#TS^t}JOeA4vQVGxA}i9nTC07`xG)1D|#>vS|Vz)5T}0>~M()$-~VBQv$=EmK-$w(D#DRZCkf;lfQN4GGMqz>miW9t&*2$_{f8E)ID{tNYU}B1y%Z!NeI$<0ABK$3zy57@=et4#4N8@vytZYvmz&@s6iciKz|w;0?eqixcW^P~`*W_~SeQI;?M+>E1fu1t2DJfIbfW&@8obRCD6aQ~v}%02L73qDIbcu&1of7bL_J6NH$nOV#hX7cEW?cgswCi?6ikwlt<14r4a2Ps=eDa)^`BqbYk7g1`+RAO)ttdB`X^Pf+(m+fvY<io!=@ZTTT^^+|mDloIR1gD1#x0dQ`xZ6S25qtPUPa9)wETxTREEP{N*oCkAOOiR#l^{!FPJ^KATNT-U3aGuoW_`trlGBblNc2v}5g0*QT!Sx!$gB~h?#>BAgls76;Mn9B4(s2Z>zsZik7EI~8ML?@kx`<LiniA^eZuJXSE)sL3s$$m@brbhrMw7yhQtZ)7LlCn^@EJl$6`5Sbr|3YKP=(VUkmQf5PYPldT*CLlNGU5(p*93;z?n!V+puE|Mg6jQ=#c_Kmkngt*}{%-C?dMjcCv1?CVCV7iL~<WVroFIEr>NfD<-#Q!<@qX)($g#$NX&^0$~VcJdRtCSoXUawv~vIuvgcB;0Q8w-oVRlisiLOOi*C3V^hWdJQ}|G9{<x2HmUT|M3EhMGJkEtRL4!mC^uP+EzY2}yU)~nle3gTA+xGV*s6LIf6c=7XA3%4ANkSgJg0ZtwdKGWJ9Rzs4;%PLrEUB<kgBq`FttQ=R1Nd~mB;&o#3Rn~Tn?lK_OR6S%Qq2SsoMNiQ|nLFumnFih(~aXI<aj+dULT)2L0QQl(hT=*2&^-0NH>GYImA-o#G+Dy2f(qQdP~V4K;@+2%tT=@0na@-&a_RVGo<l>B%xPgO<*n-Ti!{XXfqJz~E4ptcdjPA#Ji**1-m>=_Nk&E(cb)8|y#aEnfG>grz`e32@gxjq)-urCFqyd5=~9Xs`}-uOT0bb;E!~u87^lr8WQCXAUAo9r(}!P7ZcClU^kK)GCu?ZLy_Drgwn^FjzQ;u_X)UWqVep5+IuE@SixMEtT?@-dU?qlQOBzjN#$9j{66asXh!|193dbon?@>E#&?mMV-DGB|+tK9f9o>RmCI#K~;4jOeb6{$y7*<?E&<waDCdoo~{N0yCN;28+dwR;~hxh_H$8`TJ-gKq2(zH&{T{kd&=3e9=sz&ocb-BJ3-<2Q9-a8JEHs>5fwHPDP9KkJP3T3_o-4fDE)ldG;7qT<dT}6Hfv5ljseB!IrQ92=FS@?%Oq|@v(y8mSC*F}b6mD6(bYgtE9%pG1yYNtXq819v$sK|BfVc>v}>jw392vEK>l!)YwW~QD`lr{p28fIgt#DO;o1ax3L}sNKI?B)b(Awb)MiRjddDUbUD<cEAfCIYxbVTmM>=A=*d7apwgVhqV1--ez&ykNcU|awGdrNFX(Vjj;&?CXs1Bhfn0V?Hi6AObSnq8}qCy8KgrO8(*y)i|b8y+MCJV1=jHZ_cI&PawzzfX)7W3FL7>q4C`o2e!2znrgY;Y%xn1<o8kt+K0RR=m;ZBtGBkJRZ-qdmmY$Yo2l(8tsx;qc#FDY1bf<US(vi~@A$ATSax9qLNb;WZC^xl~!&HE~zXB$*ig%H7+zfS4}3W`YW+b#N5OwTbc;^jDULWEY@|)j6h=g}fW%iETK*J>a7^OMe80;nXU<d?_t%^8)GX*YFTFfC9*|!$y4s&s-kvgeWQ&HnAqO=>@~MywoLCJIreX!4hw26Yu@r`IO<YA5%pk)WMcOt7zZd&vbz=e$PSEI1uHbkCCDA_j2#By@w2d0YNZ}Q^Cmu;Nx5mLibw4W5h#24dW=13UE&#d>`$mlo2cD0IU8phzKOs#oEWAMDWjNuu(!wD!iBu(FlyW`zGg1KaH<I6ZkFeXwvakPfzxu3q49h_a_IJRNTFZ1$=OtLUkX%1vpeN*qS}Y%wknBtexj^Y_VE`sYMcgqJ|WB0@_Jfk7o9T=u1O9(0?C?%(h4p#2=8T#`gdM31UTJ3)_I+x7rwNl}ME8M<>IiO(Miz7J9AV;3&eaTf=|_V4>mrm8RSu&{?%uftLpUa^qfjIUV9|-n4Y_2Bty=&acr$y<^^zM7r~>BM3e+O>&V;&%}<sTb5kJ!^M;EyhFCv=E`hyN-`bOU#`9kMyYP3d6v%$GW=U5P0k}<{1R@7D<7iku9bP2MdiFYe167kfx<+jO+<iSh#_Tias2J}hlFJy3zYN5ZcKmyEMQ`}Ln8Zm35+bPnm%LI$y!SQ#>`8!7@Jok=I%S;Yn~J~1LBKUM@h>WDMItBHbZ-FCMYXl{URU3VOFObyzi+d*<xc3H+U#Y4gQOyxXF>6mYTgy%WgU9ClymJQY^XXa63iQDz*aRjR~4H;_&*3xpa_1JSUW6AD#sS1Q#qP`Tf%O8LNHspnhLaRlNO<L?tncy5Uu|8_K@bA0Y2fvx`=&_*Sa;(%kgHNk-(Sj3M}3Z)`C$L)+obV@q&3<IQvkhbm?q$Ei0H;~TD9r2*a{r_ZE*gtNCB5;Jrz;Q>HemD&XREikM1;G3rhDVaTs^m|Ot$HO{kixuz8B@$fm>=+Q2W&WUgi1-_JpvZif3eX>Ggw2Tm=(M`xUhc8;|Ee@$UT{e2>cm2(B<?6Nt`dVRh^xqmS~JH&l>k2&uPiss0MyUct$A9|SWV$n6|SWZ!m?uMk#2oAtn=XLT!O}^bJ%(o0|3O?cW2t`$x<v|^q{~fuRmG>R^>eLZL?4Ql>^ts7w*^<CxCf2h@&dD{?6?wKaf2$?v6uu*r6Foo5~NqjJV1^gOY$5gi6;TK`+T!(A9p03_R+Cc<0I%um)5HXSpUtA5DGaE`M~j!|%`mJg}DFp#yx;zYDGTDsqCf)OjZOUoSryeVIleM`maQeEv7nU5tJ2X^ck~6p3Dw9stz`WMglnUl3XJlP>sF_1hH)a_r^E-vh3!ug87EXo8%W<@L#c)zB1I(kWbzPM#95uDq_T`#Kfxfm2aOt=zxDN$}pSzH7EkBoxu`BVCgA-_RPBlB(J1Zy9K}<AK(M7w+vBy~m53WRh?w4N8_%uBhOcaUPjhJ9*2f4o*(7^gvZBU}dT%#ft~(u@-ga&e?y4F68H2)?m#4cs(r4R5vYN;Tv#~<U#nu#?Ful$yW4D0ky2FzsX_(0<H|Or)h8)RQ)CWa3rpHwP1h4?I&!#PV$~$5|De~S}kvt;RV1JS*x@IxPf!SgP_ufE0igdv1?-$%ZQj%%_8i{>w-B$Pv*#n0t<D?{LC-UU~@AX#slT_cp@-<p^M^pydcry-poTdeh6@%EMt+n{eVcVubfrPMyb3`4-zdADPMdl-3&MULn?}FA2x|*<Sio(qA1mMgg!ei^U`&Qfh>`fpeu2PoBu{#4N4=}8z@Dii@t_3n!kOP?%{^_jY;$%SbX1a;sy4++-VcGp9lhsihei&+O_+3$2p3Qn;E1sSGp|xKzV8x^)-1|0?Hr{yaka9xsMNBg~7dWpm2O$nw#GW0n3D1gfgLd#NIwmr)>rw`7rRUC_-&OD!<#wV<V0g9>;-%oZyFyMONH@yOeRg>cSM1&hcU}`|V1_|M(j-=*=<z0@MNmijNE$Js@kgZ2$}aEI@2Dg@p+~0Nx-dEdGDL+fb(w2hr#?90g;}ws*khPCh4xvW|#EcK7DX%}w<!?1BIUEFPi(f&qpBuF>9o5*)oHZo8}_C>)-mn`>_Q+M(HDF*Q;BNGD^KWpU!%0x1jSz&wVr<FXuL_SwH%`ZFLf1S&!3X7@-4?{S}d7(@eZ?`0I__#042kPsolgNUgHIx*~`DU?p8K?6hs3*<<lL3iaI7$Cs{B7%26Xag>N$&hjKGRWjvAPvL(@qS!u(!CkQ)^$;pzQs&s(<Ch~qbyYOvVN8sUq`fs7`e#=1j8DFT^B=5R20E~Dd_=$WRUlyl<z{gAxJf;+A{^9{lz0)<0=Xyf<kEuN<`_V8WWuOe;`itiP006=1IhqN9pS?icj2U8Dmepck*t8LWTS79v+?~dT7Y#=vI1oc(5ARZ&UqKcXTpF(3)T!aW~8QUYNrs%~*szX>vu^t7x}>vA);U4yLr_dJX^4O%>GDQ^Z$tTLN*3u0dxcxp?=*Gu)*i5X`0OZ-8ir^c_I&z`)_D2|%|c_s3F6l|_Vwg-!M>Rz?ypn@}V4w*c#ecEaa%fM)<{oq-cTU0Q5Chf9^kbxeaHG9iJI764cOW?;AlG^+DaC^n9(Y!P4DKEK9(X5`VuS3TA~$t8{NKCJTzQOZzs8#xr+M`<J7p*MN9XK=r+E`Kz38C_!Tqj0@@MYy(&{bI)_x~3o7Z(e@7D+wQy4vSRnjNKpWnz>}{?lcq}?t&tlr`(pBYae}g-D^YUozBs>{-sd9vaGjIQQ;FZ)!<~c%i%dVutmrIe=)ZAbkT2182U0NMpnu!i$;m0z0N9+=ab^}8DlQ)?nv)Y{C1o1mC6I7MM!0JqI9?Q@)ibqH$uU{PLw|w9<*w|^7!Z1(^7HdP~^yhG?|$6gxOtomc5Bf=TWw#r-_&Kb(YVpwn*9*N*YN8ss6!@1ZkzWpineZ_&Wr>!~qiv2&9o&mv45*<%^v995d5R=%jE))FGjLTtz<Llp^d+V8l6E1x8+^f<if8<e1KfH4X}gIS3N3DMor@Z0`sLq$|e%f??QKRfVz3+GwijUA&N)sO+}*%jJHw?-BcykDGlzd6TM5z{o^TO!}P*?a&$Pg#44K9%E&#Hjxd|#_#SZA;RU%w|2|o#@--m<0li_hXp2n{VD-~4~y0SosYV-S7)-IiVDZUadLi{sCMra&Uo>fQj0l+K@w&mX01Cu+at-UHp{ZGpY%x@O#vZ!#0ul15T}U36x*kpub)SaPONc;!8AotRKE1s-TBIOp{#Dtw3$ox7>)6db(Ad2nkE{rMXu&aTsdB5F%}g%F(Fy1(-NQaB`t%I#=OX~%6om^Qo+5HkyW9|Dm0dNq=iPeKT@(1XD_l?JU7!w+8&c|ng@Dj!USf*^W$LZ;K+kB3UYT!HGUWsD=CVp{|Jha)*?7nygs;_-FZA4a-}n(ki_l9*MMr|cs9CxY2Tw!>IZfsZ=;w@xO+kkMQ3Tn>*r*vUA2Zg)a+AI6Bzyq!bs$;#8tJ?UFk;mDI#4tv6}d)@HGWLFUn?aIyEC%LQXWLwUX1<8pqIxDQ(basl^I;rLVePjrcwAscmI6n|>smm#43&x*AbZ2)z_saG_xVLqn1wN(&klw9_<3@YD;j@hY8ro#@N*BGpTmC5rJ`w5B@FYxMdNAdCZcsC(*2Q~1rjs6ecNVYlkb?PwFj5jImsPmB(BpE5=w&ttL^8x8~?Qu7Yh2iEs+6u!rEaO>(s92ZU;;iJ8tTEcf7^u3kBr_K&KFbyXW%nj{eMq-`tQ3ytOnSmk0K?euF5r~%zRNR}6bu3gbQ29hjrEEJNxJWR;1qdX7%wH&qg4FGbgk^O%#zpoI*lApI)26FSWwp1^`nuj?Cg#N{LJ3&9Ep~w6q32|9DbWg0TcIkw(#Z7V-QTte=m*9^9ZIcJ8L4E1&-widR+lmp!$LL~_DhC!=rnDo{FVTHqy-{WpwS!87AYj38d=H;K!YYi!eam-zySgvAV7ngfuYS=sZcoM`@f{6(j&9eSv`LFi@B&|plGqy*_O)bE~~3(gx;742ueQd@SzRJT&R2?1VQUWNuAP3>ti%+GD;Pa%@M}-c!&;NjZ`{*B6TWASsGa`|Bc5Pc5NG$w5UY5*|`!y5dgC=03;+5i6i28I2w&Y6pr(L1fs`N4b6qi1EqLa1yd9Y83mj%0|Wpd5C8}OiozTNDpc2YhS+mQy>bc>rRfK_8IF%dwOI95_$AF{tWqB$qkPB67eh?$rkxXRdO|+Zt$@-5G(uvKXx7D8SD?HwQ%E7H4Z<xJaMJ*oaBZgnfWjSU`_+z%lB6g*!NC-=ik_2gZ-N%7kw!Hbt1Bhg9Z7=vdmsdw-FQ?7HOo0}t4yo`zMY@ry%Pu&t-Lh!d66|?1$AK!A#t!zh@B;a7AyX<(7hL@E7OQIb@<oXuxV<sX7Hrv%rx4nFPv4OXq+vO@_^4%SSinDO#gI^P`ugmU~yWT@|oW;Gy;qu4l~GN3#AGvH78wIT0t(7e{8N|(^4>)dowTU7Y5JZ@aVv)Oi;S7AwwCwL$bRDmxFf?k`ULEd<nBePWSYEyB7igsiKrlRuzlr=rM85c~l#?Nlaied4)@d>3$U?D58+ie`mmqdOBFUp9t8*JP}WPovAiYKY&>NqW>9_*ZQiP;$P=m0AgrnF}`tq+HpBm=6qE(&wH%_?QXS>*{*XM^mO#>u}rGu4gkOun~R-G(nY`IKM1z^J_f-vrUbqApati{C{BP$Ro9;-!(B+lyrw7-RFtIvnxI0Rky=eGBDqXJiwniGsv6ic5-+C(Xlnz%0AgXn)vgfdhZS`cPTjQF$<wSp4UgV+tuGQV0$`FO3gm2935hydEO`0x*)paR*AYfxO5}75|D*3vT1iz_0UT`RrI;YYAC-h#<y#DEnk|8sKl?A=vxX+`QC$F5Nj1WApB%5PtBzbjpsX@%I;v)eHp0`2r`4xD;s(}#H|$aF^<i7zmP*%i)hFjW)&l?)HkggGTS&sNgoHuQxWdnPfFN~!wAPQ(+#ODc(}Eou3?Xm^vr<TBce(5<$uSG1l@o?<fK*O&F3P%S5IE19e~Vf3SKMPXd`LJXyQh^r)XkRdEw!fQI<Zp)FV+h*ld-E$XwI78V?yGwq1-?+TY}Y|{=)uxceFMvL?R&bP~VL&_$@+UueAwm{hs%qMf51?vvpCnRsd~wN*anHjZrIY*1_Q&8AZ^<Dd#%Lj`U~an3Auhv;J&q<2>$uD`D8=$W5+KhI>nc<jE}vso*#MIRM1ndyxX4-Y|6IcNm6p=vUxp>A5Kf=o)&&@j}9&9=s}?qG+ptGQ4s*BZi3?ny6ckG8|yL?h+f7`|$@3sSz6qdJ(k9Zuw|&oVSrf_YLBT>mj>EAQ!H@BGyHtJSf6$>~wAyMxg1Q$x)#@Q>n>s4O4E4#gmGNa5n-R?9b}E1$-(F8{54LdOONKywT-&5L8~lutIGOTe<KIkfWe9jeVY(-7!FGP-6{;&^ZUP>f)cPkpjYvw1iH%L@#-5JR3=)wq=Hy$h~>95Qw8Szt2N{_CJ**n06>An>0Yj=aQ`Ek>b9G$TZ{<67Vhg0Y+SM(jBa2>ih80w@f^+dBXOT4xLli{DC!Q<d72gE9Ui2Q^QHNe++<3n|k((Skq%ROcGubO#BMl>j-YD@}ia2tEI4bse&Jvl7}x?BmH(R{;<|sozjeH!8G?{8m^?<-H)4d&f+e5N1V^sh@&0}#c7mYOBie)!6?%7Y6C0KgkAHtmlDd=-#ykhx>SZTl6Lc~ZZxColz3Gtz+LC|l5|eSD9tcPuk(vwQ1|basz<LUJ=MDO5NR>=4}Bno%-+i{);c-HUK<fwh9QFxJJ7rX#ARJC5}>T-V}jiw@K&=+Ym@1jad4iZbWW#uPK+OA08ToiBT_NFe>+J;_?U_<^94}6azDCs&&B_zy$UC7OJi5#p+_-gRx;>3>}3DPvQXw;|M}ZO8;%2tkH{e|J{67;>QhSvNx2d~Z=5SHbY6^0qn2bVue;?t-_}A@*1^+~Jxp=t6?Eu_SL{xA4L;G`3YGRl86`RB?+X{5Q)Bb+2~*+<fwOsf-+q_zM)|U%cX<IKNxJ8d3=g|VA8}?Ko$iRNFX-0yMwx~z8SFsCGLcsKG|pZ)WxIVtp96O}e+2G*Vm-QT@MH|BlDn6At>c(@@3_>a-cCa!HE()w)1?~aFWL?}S~0lONT54_GSZh>cGchwJ1jFlf(Ut?BV1#2s+0b%!>2c-0eu7@y$<iFsb1DY4H_2|$dBcYJMoTKzE@cQuboFOHkra1E8HF-!nA{L_OMC)^Hd=^fj#mXaElRjn*VqJZaku%xEOm4JMWbOLmW(u*>#RTM4IY>;=BUfy6)i+HNC#hV7wpMdQ+Dh%gwn0nu;P_bI;U|a55kO#iGF$JrK|QegnT7#lNW-TblS+?s4)Zi|x-J+(-Rj0^Ty@5RVCffuA;=@GFp8G@gfTl-67pl9o)^BKq8yOtR!>TCB1~hlAUmc#~M~44=@0;wPS@A&iRPOn#nZ7+N)J0)jV6%0%sX2u@;_DA@L_jbu=WFha<IZeL9k=wO0GWv=Z(Yz;ftrvF)+4X<w8HEEy1R&rC%81&0wK}6Jgs&<Bqy2-LyU^R30(Cu{Dhc~p|IUg`loU(A`x!*y2EIrF(IfM<ORWXpnh>s(;V3nXvKxbw!Z2?Zda%4E?9|-p0J*;srwBBiAbcgN#^1BWIYT0l*oF#`H%eK8#qNmYGK5V9SZR0OWv>G3YAed3x24#K5TzSR1UYJYrQj|v*7dh(<(Hs4x5Zp%3qm<guEe}ZNg3QY3k)Sf1$%cJ-D?~UT8j54hZ9&i&k+S^YK${XfcDDZ2h>hfMIN^ccbIxIw79V7K?uTP{g6J6#@(WRP4^m(qrkqNlvl?PNJxy!(kquoy7;&{iRk2nzW9P{TcYvL~DiJ3hjIt!V%Xa<e6B+w3mGl@A7Fb+-z~j~6h5P)9Eq(_LX9c3@mL(4QDFD5>qDhcw8JH1ADJ2o)Q~laas)@^nCKI;mIOM1-d4@33HWee-o@6x$cnRN^8aR3V4vc!0>SWHGonD3>gt1a02K6XiL^b$tqJ8n9LKSlO!*QELKJ_JZT7-pbYnT@sCga)4|C9xew*U}gCZ%yU;D;8K&V2N7@X1l&YvMe+`RfMnovlKeb#?tNs%fi=3RyZd<sf(um};=68)YdI(wX~<+l{mxPzGBkn9p_ZV8{Qo>936Ab?|PE%Un0c#&OFXl86f_|AW%E{(IT}sU=s-bEKQm*HpXHD4&m}+v4f1ZLjQNmbB~aA~DPuLHat@$Xv!@=4>C_$wUi%7UZ<{@nKp`Y2yn1XTy<TLJt$mtD!LFIPLdN_S^hC_@m~5#>UXu&yITG?$2(n6`^9paJhJ8n6V6bV(@oF=I^K_JzxR0)`KQTnV%tn#(5P#-OD*X*@?>;R!^U<S7Q2jCt1&aC)YELBgjsz%o4Mw-NH946>7h;$FjVkoS|CM+V+q0&6bvXHB+K3LlTMz6hhrI@TA6|pi~TZAKilfhTX1k_L(qsrHwe!jFO@oqH{MB-~N!n3|A>?4vjE*5z<(XVEg8T!CHkiKVue;rI!5bt2>fTlWxJCZ>l&8I_>okCcO<iu5$kX0J9&a3j`lS^*aH00~YZ&W<`}i=B5mcVyfCD*C??SiMJ6)N+NAgn}zn6+m2Dn8o`Wf<8>(he`tIMt>I`^fIbG_|H#;QwG$=7^X7L;5U+J)9i!!hcQe@HtEnwYscz%nPPq+ZXS#g8hyk2hh$wU0cEn_9wk%2-Dm{GQ*>Wl<E4tf-{;X3FFKfr$kh}x8j2b^aNR_<pWYt-<F=pz>uz^blzjnF&Nut0fF>}|;ia|Xye!n)car0rr{V9m!osxlTw@-{`Qq264BkJIgrWTma$p!<RsRYEnyLu!7JNn!jO0SGjTSy|V7k5@;g6P$~1**@Al8$%eZKbauPFe&qDTEwe6>U)(Ido?1yILMaVS9~2<!4ujYO^UGC>u$Rq>F*>-vA?e6tBltDSBFS-DQZ{$_|*SM=Jty4$S!6B6E1r_8cZ*+h`@j4Il&)7DwEL!Tsq)Aa-&pqzCI97{z0yBfP;k(3b4k8N2yd9J_hEFRz-@=+{PqI<>9!=OdqbXOr{z*@Jm^8g`enuqz=zu_O;|tU9}h{hz*NauAZ`hE={*=#tz*;hs(1@yw3uQ-|uhel_UngqY#bzx0HN5^?Fx1oHUWlQ5M5_d}K35np2(w^>AoG%sWl2p-Yf&s-+QN-i30U3B-`aBo^W<%==|M8>c!N<Y{kM_OP+o!GeO-4_G>iD`V~s+yXwGh1@~sgepPBH#ec;C+n64wr9fmW;w!32p7Q@KfeNM*d;(i^(lU^U7@pP8g8g++cQgJHkPUsFbk&E1XKY8$eqzC3Q6_cIP`9HYT49Cv(7#%;rQt(FIpdH=cKd&_lY=MCQ$rE7>MoF>&Hx$K@karEnbB{i=}b@VF#U-&uCeN@e9b8V^MT1VzLJSx)xI<);)s$!jwoWub+U(EO3d{5cZAc}!<JvN@;pU1OFu6i*Tm<3Xy~xzpADf%4Xs1}?BBLnw}CGg!J;i3Gzm7q>00$*W9IBs|lHcT>mUsA>tKZF&{_!1S^rK+`s^s)^J#liN{GL{P=3yN51XXj>;c1lTJD0gl_`dFrLSCkIrAK*Q<{|81Dnc()KEVZWswk%fYBBwMdORnmDqT`_}k?>bNI2EE~0Z=D2L<JOzzIAXs|fOadW1-g`l=Kc@QI(kUpX)S28*<9V$uExY-^KjA7{ghk2T%+Ce!K9i2W!Qmg`?PGse>r%dC*0!y4);Uh0QhJ}5PYsVGcik@L1B9u0tS-8o=|n5mC8*sVtjhPqVwOS-q13MfTAFpL6)(k>j`bGN=opNd50xERI7_>6qMq6%Zp=9a7v$MoE6Y9ZVh;;p{!acny+7HJ8d%tSIe(a$rj%Q$%p@TYHcL3y^D^HVS~<ZPlg*-=nE-OI*$ZOhF#cLg5}}s=!YMt14`DF!cP$=KT;<x1C%h`?`70mknjomOI@R=KD}N~{<BOKJB-}zJFP=b(@ePQ1v-kcEocQx;0Xm>UbEcHxQM__Soy8+OE0EzI3+eqj!N<BqX6Ot&i86blR77G1tV<G9GPBVdHY@ry+TBw{P8(OzkU$r3Y({gLO;=g#zYT=nkh-o9v1tkmOnT$;@d1kS^|RckX3rJT*4xFmn*>k_kUn>iJT>py|w?KQgme!BBDv~wf{7;vZqrG3KAjH=N|}g6r>_o_8_z4OLP7@9SqGUgNW4HY$jT=OBP@5Mjup?D5!n6ddFXYf?BpX{l>Db>CtXBdS5X{%{#vAEXcNMWxFyI<@&Uo^zCKcr2<mqhDbyUBjsMKyBaU9x>J%f0DFu}A9)sG7VVS5H)#)*{cjmGjqMN0IFLb{$4p6JpGSURh?JNu*C0XDGOCHrVZP9qO~~f(bDjc<+3_Of32FIu&m!WIrTAUkL08^-xaJAe?-;ib6!PZS1*9l_uwwQ*=rXLosYv>53V*fvWnZGFI>NPej&G?TlcmE_9RNEC!~*OfLL6*M!ohqUth(6vukuCC+}slbK$qggF6FrSdIF4^_S!w9u#@LdMLz|{DI&2&=&L*~dHTKyc9iE(vvt4{CQsU!WxN(>XN_<wnYSK8L9$@dlEZ3qRXje!D5QRLrAJ4HTYmx~abr%Jb7NimkPq!+P*#HMpOz$0=W_%cUa(11_Ru1^u{JO6QHP-Mq)3_Dad^Y7JklyVLTL&oNM&l>zJpxFW@|*W;^HvcRq6rdVqGL>R}xvkk$R=8u)1Ub<y$+C@Sjvq*r_eTK?w-&D}P}GyZ;a8&~GkS5j6YOi>-YeQqUV}1kpZF24guxg1*wp^%5+KIB&TVJ9vI32o|kAoqcg-yS)Vs{2<F9qGj5@K!9EOY*Ptd(7p|~{fcavh22*3NQ!1t@MTnY2bvK<weVD{ij`%J7C9y_I>#N;<DFk36fb?f%sH1FN^AjpJSYAGgr+xolEd)iih^Ux9S9}1+XYs6NVEgW!fPC{Qb>x`wdrV+?zq%1RI0{>RVO43+YN0nz-?U}Zo?TGdHz|)N!ik4KGiMp8f*Mu_<fWa)*lt<nq7@-_oPCf<Dl__YYeQC>dt*;LuAWtxX$hhi@*smgdLZr<U$@^N|+2u9|Vz(c^~L&2vcC-noGw)wD#F-udpb3$E*1WKjVf34Hx3^0=4e^U+*BUl~S)OrdPQPMpWXjD|v(@N)W$6@I+=0$yfb{fg>%97{_y*MOv8tETbn1ke^~T6l4xGG7Vbh?K=Qj9e}p3I93u+jX}v+cxXtUV(J9pJcp63jw^NXn<Y4iZNP#t9I%P=;w8}X8#)2CWAm%l)&6izD*;u?y{HifEs;Zf2B*4J=nNtol&Vv(pj>@lIX>`~PZ^=eNEHM!-wLgxIZszlJ8_7<NAXje7wDd!(S>xY^9F}oKKjG@Z6`i{6QWgRq-g}~m>a6}i5@MkrRbu&jq)p0{%&xswF8!A)@@)MHVqKWA&3(3T!uxT-s!Y%GU^$=wIh!94Hay*V{zf)Sj*em;g8ew{KRZ6QR=0EBq7h+0-uG!0PFc1M1PcIToI#i9wTHfB(y60dI7pO9}&6XGm-FhHqS83k@yXE{$y9*U2F7Bz|e;+_;NIFWRta*BRftuGygrk9Pux*r1RGt>H5aJ=BPAzExv6}qr+&bJ?JpMdyzfk=U5#^K-K1`iKMA{06in2W`_8V0yuPxkxSd{GpSqiZ>#$DwBE=}a^@Dq1-}WHX~;~`d$EfoptGAK6oJYAon&KWPUctr#;FiMtLJzUdP3EJ^^rAnsB9oI$Z=T7iy3KO@6)V-p)?~2YBO1pl}!ngU}z@lX!Gn5RU9S+LkHpU(vhj^jCfK&8O5ejuy5HK>z4tiNLoql$yqdNjPF#Rz3)a1z;RMXNz)_eUts;pS4GrinGE^f)LW(H)=busNw`-8=(aFw_kTN6v7JhOPM8_TIQfg?rm&3XQN&HOcJM6Um*qC1eXY}5mDEw2DJ=fhzXz&}ZXBPF#z%qHR0o&HG;zP#gSQ+0nkzW}EEmv<`C_CytT@ezLCDaCH!vf@R5D<y(ESV(S9haV#cP9Epn8e)4Pv_(+78y7&GkM~Ih%dGnk%H$m2GE(b!8Mav{9h!?+3kJb%?HoX{ZJanMOQZx~}84uKY>&Bq1}Eq_pC*{HFr%Q+a&;piI?YTs9)A5$m_AX}XqZwjLC%%)+>=<Y#0KplJz<0={Ul?g^&w=0r-`rVrU?KoWec=ttmIEq}=0HdN3XRX5`r{nkWsvMA6##c)%B!(ZxAVaUxjow5HgQ}!Q(sEm1N3y1#H5URY<!yE|JUW%I%+JMAHLL6M)vl6CFSus0N##r(4LtjtS2r{de6mT33lf6w4Sq83&q{1^A8g_K~G0ay-i32(Pw5a3Q6!w*(LMDNd7yyL6z(rYXI8VoKW=TUf<~K88yusF#WUICSKM6uFMAg<K;=}L#^G0YZ(U0YC4%-kr8r_hxauW40OKN%CLGX;cCRq#DL^3c7ca5_s6no4ojU(LD)2NZX5(G*AAcn^i7yq_|6eOcDAPT}jIXfij?3@HMLqWNs%70c)u8Lj-OrW!iZ_p7JrHS?n^HI@mVwWh|QSWQ2?t}~efn0EV1`mM3rEw(61*5Sn(`^JOvya!z>VI`(Z{?5f5U&l#hE>sWf;#BpH@h;C5f7yQf#?kyI238SS&t93hOI9ZfKjVtlm9Q0i>IyTB`iF`o*N6;ES?Xj3FXwZX_I-#M`4v)mjZ#E80e&O=0fGV_D?@Jk|CS8zKG55lIL;eUf+#lGDI{2t)_#(BIW63k-PfR)VBCKZkfZv%v}KxmC(L13D9~<c2dC1S3PM%#ymRqiZ*l$SdC1n57<6)(&mABY}(zyJOql$X`pB<2O;icW-f?vj@Gt^g8pHiT`^$xWd?<Z(3sa-G2n}2M&aTvGNTH6XOJ1?l_MaPmo^#;Hsg`$351cR)B%`Lqf*Gs=q=ip83ijo$<|v&ZGh@cbFi&sM$a!ZYEcN&_}53Mz2)9mdo%IhBs8kJ#M6VdUg4inMdizA*pM@t7C)oulQbud3huBg8mguLn0N=ZHLl*bS3IT8i~&;Lff=5%>xg2_jxiGrKj06UU7<`YWIQ3v2{bX06tax!84?UKQ3+5QcEugC(`wRoF?tKN7fM7)BvZK&zRRkJ)*gOTq@S`!1Ei>`p(P^aOwHbEr;_j#SDD3?-8hZF0hyWXn}jF-=UcRndk6qMK#xeO3*s6FA*(fFq#a3s@@uE0U-uX;RVcR9TZviGFes9)vcp7M%O{5r%}5%k4Y)>R5#v7RLaS1$zGBh?woEqs^q9}Cphkd}1$hCm5H<xtPEns1HGsuV?C7E|-kD5ido2y+a5+dNeOtBi2@rxEoB#^MZ%+c@o#r<HKv`4)B*SnJuIv;y@@$fX>~OsNWm;j%NUsF;Gy{cfKkDxjvNgzAg81zhteuq4&!-g*NVU7`cYKOa?~htrjW4Cp1@1Ia=mK*F{`1e8;$U{CE6I^_i>`#$l52gR9#&ptv8qX{+`-O6-p3OYB4M$hX`%Xz=toS13ZX$-QLGnfB7F0zx<bmWpN?wDI=VOaL_cZh^|44+g`B^V{|ox`9bA2<zkx?{{{-vAEDm)<<`*u4FpRh@oT+UIO5Aq(WA#E#;LG;*&`Fm=A;DLY{Am#EU||wNtQ6>OyzDOn0FcvZXBlBn%~bOM5ZWI2yaOecKV;3lr;#QqIIY@(Q9Ve$1mVkAl11hrSI4iX5nbd)lK%P&TuU~K1-A>}eJm82yZ4??leYe#K7BFO2!5~yPkcn8b1#4ppv?_Q0|408#lE*+B2)q8SxS(^m;4u{_8`whe%ogog0T>!2nM)lF;FyL3ooKuS9$kHd*aj;;7lT0Kmuo8H37uK_=K6(Tg~B11zi4jRC65uzepns3&&s^hS*}sRBq<bFcj|dYW6|}B)xAq1b%YbrGox~0+h2(e1yN?&o`;F-y-qqL2Am~WUg9z5I?-K{?sdNpdOMlLg~k$HlLU6(oL;SGEVV@aIO$u>1ja<KvYpUEg_O3Wwnzk?H8T-M99d3C&64&3{*URd^v*v8*=OjsAY!miF1y$VMp|QEU!#?S;oW6QZ?CT`y}y6C!t<$AVZU$*b(ZFAslF(rt^}mIw=Xn@w-fFy83?@&ffWpbbP{CJ`=e&@+g6pUGY}JDLl(%=iUG^4t!zqTcpLdl$uiGfNPln&x+v5wAeIx!#PKm^?+Ic>HMDII3P<nBRa(gK9IYvvJ=gD(TmXr`#IQokKU)<#<@HPzEveeTZ_gvO?on7FebjFV30tO-S)h-`ETSa*GY!-E7Nhc^#lE|5o@x|52`pV`8lItQv*<6hW)kiH(J$%?)5mKfHH{<!3Eb0Wz<iK?6wb1gpS5i>x`LBYpt3)&Ka7d4;h`Rq^~Sd0!9lWV;e(vK~Lz$4-@cWKnvFg3;_`J1Uk9zv~u~0Xlx5vulyz5^Puw}@vO!$+(bL2M+dv>&<6q3z$~Tvi%P-!$p3CEZtoIqP37~nnt^D_^d;B_JGik^2Lw6HTe!C{u3}IDiCfT|YYk7krWhvdq+JIVMerIg^oZcewhaa2L78dDgy=5G<w@s*_!HflYHQT8k@%=I^m(!Fyu-;%Ad=Nhk8c|e`^x~nDsJjhl^&tAG{1`<x(BZ1n*1Q(s4Kwxk+<+HUXwT|&gGlCj_WSbb+5Aj-EUl~oAg00R?4tMLsLjMh`YvDaJNGa7^PVo!%*!xfAxV3pTgNYYGAn^@8I*F1r+azgP$rnib$S2)pPmr7SK+-fYkdw^r1MXBofjd++P7R)zg1N@>!PLk{v<h3Su$weJVJjP$@Ho2}2B{3a4N+CMxwQFlgMNp3w_S!AB5@)N*<T`+)8rZ1TVKbg!-Rkzm1zDR0jd!LnW-t7bVmy5ROR2LABacx^#%_(G57-uZdn{laO_A%TzFRoW!%+1D!t2n8WQVpIV+EUQO!d!8NB6N+qlH0Nsmf^!M)IlY(4I{)VsUFXz_@pl(wYW>>YYd<zWsNCS(c`A*g;veGPS0Ik4UH5kB5j1hh3wQ9c$cQz)adzi`5NJ0CF*6<zH(DgXZePHdc%yqDuBXRul-kpPS_wV`gq7@4JqHrRt1~%-nd^PIBS*IuZ-M)VBB+KPm{1b(JXx^aH+^x7YtsK)(<Rr6yA-ne&w6+&WN2E4DrT{DgRc2do0$X{gLtEzqLC%iiGD+EXSh#TVsvB1)gV3S6-aK4pTPTFUZ_jataCi3Y^s`8xR&_WGC(@ZV@7E3_u|&Az?0&M?wBkNRwCZ;;l#$2Dg6lZuGiK%4;6iUc!GoF=GbJm+?k9qM?f5W^Qn#O(x4VZlgrl~EFr1lIjh{GE^3=6wc8zi^NgcfY2=5A`^T&@V+zi^NCW6-;so8xavus1YMG*%+o_J_H(-ThtD3hSkRS;Roj$+FK$$GqCGU7A#|5-S&yqF0B{(c)Q-=rYFCFx=I?{(u0=2;}7ykq;$9n>=tl8p1BeyZkmh-D>$QdHWo`rM>B<iErLwsB1B3mYetRf#tVpr_s7A5yXEU~kem+tdMwqnbOz3-3`gdx#K%W|y8_DO#9P)B}>w?PPBD~(U_cNZmgvfUh;XvaX+e!lnZY2{RBvkiKsc!q!O(78W{xA<q}z8(d8Z@WBQ9fcK3B+#~yW7{56zy}}Wele)Q`Jlre-(IKAf7Bbcg{Qx(gSyB|nyAm2KVr1JITejW*W?3mUI7c7$ah_#3=E-$NPPzub<u#SiTfK|QaPH`XFw>eCn3$xm&NRPayZTtdngK=i838by~v39v`+N}r2b~Cfpuz#>aP2k-r~7PJzG+o=mOd#<Tof=kPK%JAN8o{5GiutZ<Lp}Y85;s(e8kOKGtIBPpYfs6%w^SA@bq-J2W3z-V@i4Hy#gU+0cSVTw}l$2@?#O^*52eG?O{9(LtqI*&qH<#2@Q$Sn857&QWOt(M8|nb(Fc)bu8Yz5?OVTR^|Vp<rf@1qE94{R`_rb!mJEhm*D8_i>OODSLsWtLoWT6R0Nb*7UuF&s(GAOJ4ViEmgR~uG$B-CH%ZS4TGntnKA;B9L)A9L)_7D-uTln#>*WBqG1hw`8tV$Ljm1}wa@KqrnK=As`o@?;4O4<X9E@7B#x>OKn$_}<I<XY#jEw0MxGoYz>?1%!U=dq1+#x-atCBQqYx#1NFI-e9@Mr9*g*QZo#V(0yK1H<Xi<he0_g)#vk#heGx6TEQzE6L&H6ct4@DR2`NG!{j%i0VV%E*MZM=j(HQg{MxlLA8lA0zD12M}ip9pw&~Wa!X$$#6;TkF;aRLQk-uX;;C6=f63QrI=^_$Xiw^hw9b1F)Z0PmWBD3js8|l%}<fNo9>?bPAQxfpL&YCOm4&!ExkdZOK7;mAkp5N{bwa^AY#2^DVBY3U}g4ykugSs#OC}Y#?YwQN>IG#e>aAEHEtEM*QH5NQDdEHv^B5`)mGpK=oeJV+!rlaAnTqmfR=q2ho=#&bpFA6E8&$G9vhvjFd;f*LIQZ`bRL-h9NRgnc;{QpQ+3`ze36#3iH+UOVdTdI@1aQDBX7Q4qDV#H!T+@hXvCeBYkLe%zh4O|u%{VoT#^7PI?KfPj1b6WyhtIgelEVVw3Bj)r0COZp`PHW)uRTZJh>&(aWza)y6}mAJiHs2_!Q53h&6TsMpX@Prd38uf=Ody&p4i8C;#>gQ-N7>7G4Wpmza<^KpF}z5r9$mz#+M{NzT%f$l+|1@AnSf@ar$D_8rs<9e~NKuePD67C{TGSy(prteErR5#4yW^1M3T{I@VRsn5GzwCI*8*~?Br>KL~*X7qN~uVMiY#V29YQfg}2Ujb7zxXFXGy^{F0X@OfTJErE~cXy4VP>D|Ihn;2*M8{B$cp9-PfQ`tars1%gK*lb-D%3(yg?zECkBSbP02U*v<G@03_`DAAEyXqVC>!1aW6v=y5_Yj6%7dg`DQM9Y3On21LscSVTrEexO{t7E-Gv7eB<qG;i;DC1l{Xssv@^mC_R|-1L_Oe0L#3OTd?o?o^%wv1QET3uuAOrh|GNj`U!mDpo<eEhNN;>YbUi!rwEbuIxXd=Qhd+QtK*MeD=HH%4Lz4V@mhyBOPow0a`SH&0@!0TwQYvA5bku>QibK2r*KUJ3$-$Igv+Jq^r9cS#5_Z?RYGgth+uOt-MMZ?+A$%I_;Q1@jo)fJBV!|jo{~1-5XyP8M4orjxeU%$?V?NH%Uxap?bhmp%h=myN;qZNX;}CWd;!b9M#MF2v#yOr>nBB9vAqLK<WxVkq!R10VWKPUIR^wDbswoYBqfx;f9Bi#sl1Y&Osf9Qq1Ho|m8#VZL^zJ`jM2<Xw0>WEHhGh;w#-T$%5*Wk99xHNkgt72-fV$W`Nj{Q&DJljhYjNXQ?w;7IkJqPAyN=FVl&&QrJ`D(hmTCkIaq8F;zwzmP%|kkYF^c3o_B(^@gByo6XFF2QCJbW+NQTTKc8F;ycFt;fj8>#in&%Ni6@%ic8PPNrh7NyS4w=oo{}v5)4WrF~6|r<hnmONZ%lL7Hk<WS9tzTHE?&Yt}ZoIp^eR}>l1O8ae40CQPQ&BRn<^}P*RsY6?U`w1RY!5+YaNEyF`{&o*`^0;I>wJyqmf<cU219025VBp^$?P)?bfInj<ekF?J)qLe&|2Rw*giKNWI!>)8ADpd4H<%xDm@bPCRT_`WEMlJvZNil!J%_K8BDNoeS7q<W8T3;CGV9vzU*+o>d!paogPM;K5Ih1OJUyik1XCqCb>$lzWO1}7HHM9F&opS8I#ZZKw{;LKby0v{Sw;}Sko(KF+%sm8roMG{s@|vaa@ww!p<>*BM7-RO++og6W(yXzV*H<$}MESWdF`+(<^4`V<StWhsC8{gmwdDq}pgM2Urz?0av#nmY)jEl{7C&*)_jfEgYRB;d>Ds*go)sS81524TL@t%2<OfJ0ZLRUs*+aLYg+Qd2}n$I&Vj;2!CtBmZlUw(=s@RMTHd{(x|-J06gRoipqMw;Tt0mMjy+VuZ#z}K7^F{L;CfT<S~O!`P%a3a2G-<aLEi~ARWQj%(4JUSOl0-+~>|}12J{q4vr5<#-^i|@G4I{(-gXyr$1C->qaf_RZ$$(U^2c9_QxjMy-b}ZjE>b)2D~^NuR@A`{SnAWBr<`;?iXpr;)2=7tiiJnNF8~OjVt7>3GKnCz49Ef)kDdY%kJROgDd4q#+nYh{530#+V7->r|wPE3$R+kI|i?8UGdN`X`$L`SaP*SN$9yjdcytW9Kg^l$`fo!TMzX~($V|VdDraWkynIZ2<YdA7!DCT!tDi^A#e?;7E<VOC#vLOp8Ldot^zS5=+)T5o5vc7DtW3@%-I(L3i3}*Pgj?YtogkHI@lb;st})P>x@v>h??tsf7QR>tEq|8#mza7FB;RrxV<LGK4b6}ob_A3K-fc^RdgsVpcoE)-MS~Wi&$>nuLjEZDD*6%tM_ytuW++^<vu`)OIRr`8cJ!Z2olXveXWjaVm?fIe%1u6s+>~R#JH~xYPW)sX(@4wynpIJj*m8CArzOC9iGj>Q6Uf`hqAgd<D~1j!QkkxUY+k8he|gJ?iN;Jf{OPpFg-y{vNXn_U?h|`5Z;M;2GIpuG(QO(G4M(tF!`5%p8D`G28>o`TX7+Q%=#&K*SW}4?L%BwJE4(4rOl!wvv;3pVy}lf8Zre`VN}g)$`)5_?3pVc;NJqEL~f@ZY0#DtBN^sbkBCnud>O^EPh&J`*7RYrWyh#xI^={yVG9Zq&eX(rz(c0L6r&m<S)A0P-d)Hdsnp~B3)vwwE_zXxr-J9X5>j00WQ=)2I-J(c2E*7VF+3Jp#q^1q$3=PfQ$~9)wV3iG4$pz*B$1;YQ#Cgv4uFSG7aC5niEriVUoqDf#U`?6MpfWVe+`I`xx{;*#~9s<>!B+^;3F9Q?AsvxML^#gW=B%i@6HPzkM;N36blPqLu$D$7)#sqzN~I9jTu7xm+;$o)<IW{%;J~wlp*$s-i+mZHMMnTKInI^;#@<?w$U{sy`A1z8w3vIXIaPcCe55M#t%R_9C=iC%}@>Wl>aM94{@EQ2!yk&RfW<H-j+?1yGx1SRK7?Mg(<3De=(!tNlJiJ@6C=xyq68@FyrcYl32*}P{)cLj?2|cSwDG@`=>A={N*f|*!r8owaes8_?hK?g;w_vV!zyz%j~~{O-g8pkrhoD<P_$X4VI8f(GfpGWho10Z`fw-Ic!#5>NNmppDg<o`LWdHLl_)OAQ{h?o3L90)fhoM#rvYHF7pTVbrrFbyA8qN;4V-NctY!J=}%9-O)Q=S^ia+#{46Ky8=3`hcIPYcE^CPC+==fo-oBo-dH!B<&|UaAu+T*9gNPtM{@@<h8#CwaPQOXFfw>U<n9?+8mO2L24p;n!NV1U7$y$u3Rwg?W;FhlAWqzrov%WE((nZFg@vMC}1hb{?DDk3KCnF^JyN%di<unnZo+8p*)n<6Y;MG~Bb-w%*PqL{nnJVn{iCs(`pdK0GWcTZLYIlmCa72vmD_>I`Z}348`;S1?kuV3r2}^vQeia&V>YR?27pah=dvU;6D~5W&4@Q^pZM`_lZJ>$?&};af2E3}A{#^`R#QJGDxFkt0p_7CeKh#DhC9Vz*ZYt_ldVD~{tN1i*Va_-^hg$0r^9Tc9dZrID!)s*h?!o8&h}8@+td)r1IEhw<_dRkYQ1XcpmDlg^X&il7uJIT3^=8qsp+n`~8NiHuzy=4Q_r_2NBRd$vYj-brC4)lGxGj)tg=j>L`J0~1yIX8df6Bz!<2rk%xyNTcBa1>55!j8Xwazqkq`<3pDW(U%y86s8h1NV!hR_m;QiETU65m&c_{LYF08UMz!@CL$i({=NRAQD2{A4il=OaS&4GDe|G{Up7pbK84pp+bMAt-;K_ahkpg0^R|=79OJ-@spCQ1biL_Xq+BxGrVRF|W*+>iHNe2Z=A>hKi&KH)s~G^@@O{Q`vX^$`PFlOy@00@Wf$_JN>sWoTtZkY}X4X8K`1@U;k?>M}@>LX$U+QB(|e3)K5|1!-F>P>*P>ZvEk`B;sF2nnyuY$WzPF@2cPU@Nnw*y|2#XqQ~&32#7>zbc9=&qESwTsTxeQn8*z`S>#aT=0)uHCQEclv3d9Imy^x3}n)I^hV5`yVZL8p;-gqvj!w_l95lb~Y>2_IP@7iF|Zzka$ndnLo26jLPHwcqLIJRzL!z4YcgFpvkoUb^+EBhRo%Wkc)qB_;s!x2AEqW`lGpp*=dklP5u=uDkst&`|nuRT?o`2hE}D}Z=98`eN<=nfV2;K?-W7-qoPTShaYq`>3!p|>afqYV!`9S0E-g-QEBbOjSZwf*)gpX6|*eWd(hJ5pQ4WiaK&WgP}W$enlcMD;1!(PQ4115d5%4~X+<*{;I;MPCjx{E6kTOCKUpfY4~~>;*k=eQ?0bzh`xZKj&K{--{d_b##ol;h}Z$vXJg*ucI^?zsBQC^qx%6Sr>?@Dfo7ZU{#MZ=SO~EKV8SZw0;YRvpYX-wXOPms!{K$${-Jzg2*a*b=e3D?_)Vpy|$ZE;m+TH0zG2Q>$uQTJlHczxh=vF)~a1ZNvq`)dQrlI0u~LT54r0;02?>IvZN<oLMbCyX!%IvknRW8ftweCm#V_WW=7-yF};O}T$U-j3I0nGTR7A&L8`?*vPoo&*fzd&^{t88E!%}qNZu6&ktvEYn*hWmx2UEeM>WkCv%0oT_R4Y5ML(Y=wmSZxr_o<{kz{Sag&8pi!V}eO$i$sSsE}_%$#iBrlJN27{^0h$mW7G(pr|^qkfx;9*^+4kxYF$gJX~?uf1i%yd9`<mA7eMlq#2{OU-}qOENsSxSis>yDW=K+tYs#}R?y(E$H8{pSMYYW?AS-8V)!aw?F|jQ&rbhJN6i_!b4bwDykS#tOjWd^0)aY+D=l{^G_I66jFFk$Fi2(l$H#FYYcLO_xCJ{}$t+9}#Sg}$+zdh$x;`Q9g}7{IGD$MbZcnwh)fqa@C~R!|hYTA%UL0mkp4<^^qEVB_mS)IEiRC3u5b<Mt_CNQSC9UzdRe`OLm?}s^bf49GV6_A?yi9--wF!}Fo!dZAEEJT~0tiNm@iNuUvCX!=ZM~d&>oy;gtlQze#l!MW>S~U{*86o)=N3VHJy9m-%DMuNoKy+{_OMgO25Y9WT65b?mut7Dg?S3UC24*FvLO+w?gKv!XHx>SpTmro$&xLlJU`7a7=(<1_}2M%NK%ZNhv^vuzD~2ws%*~xR|vg-U~B(lJLF3_P0F8O@>@zIbtI$`{usoi`^p752qaF-nNVSreYKXSR3^?q9E`6~^qF=1BOd~cgjgpXpl-0STOcw+6uDA``hl9K`mk7)3an;vVKQ!&N)jar*ep~bq1wg))S!cjth74Y%Y9zRyuu-ubW<c4cjDQ)Q8gkC7A~xQ1rCNVvhv{;Vk+XCxj;=@C<GOi>CnNSDGtyc?B3Zl1+0U{Pl@C?<}$2<CjFYo){OL>l;b~)&$wWRNyO<au$<4xQ;wnjg5zMr0@%cpoY1Y$%oUMCx9ZS<ZuG*(fA2i_#)8??l?wv)1c}JeuunY!WZ;O+zOw#IREwZ<-k^C^jhuWMbTqMtu4Cn-dA+V3ksdMdG7TW4*8_SLh`8cl?G=C-DPb~&yh1*l8T1L&o`^vVX(Y8T3gIyL>jD5KUc5s{c?E|yzJ=OZtr*w=;;DYBB@vFLvW)P^;MfY=1*hdCyF!wrj)H1)72OTiV-b6A`I(DQFXn<GgJXrI)zL$*YR@o$FXen!yxVl3mL*oJNJissBvvD(j!<&S*9tIE)(3zX9Q+hA<?du^Jx$j)P4xIx@)mk1vZhr<SC?5`H&9K3^%LGxB=q<&coabsyVi=4-0M6$NNTj(wQ5uXRx#=>!?PcNeDSFF*c<LY!u{z~%i?{d^u`!wDEEe-5mJ_(Yi(>}SRxqOmhpPun0=ly;Eoeg4V5NG0BkeSH3&6#1A{P9sO+OkGJ#eJbS<h(jZX87P?a9LL}{2`iOL5o%YZ(h|Hw8Z19Av4RvT>^_>C4BRmE~^`9r4KiPq+b-6-6b%Bcc=vjH+rRZb@R=3PHrtDMY78VeDMwE%g$PZOB}+zSHW`*$IbZTC_^lYhlGC_`I_pFdg~W3dUTs27#Ze{IlIs*|EoEqoMBd8(ARM*W}N6w(fHw$2(8LEQE!v50jLp)i{lU4c1!B8M5MP6wdW*WW7fmo;(5be`|B(A5!_<0j7%J>!R<kr?PIa3QZYqJSE0-smPTq*ov=)!H12KAE_*;Kw3oyuGc<XJ(bG)-aVPn%oSxoDdVsp**v9C@aX%^SPCE9&0>}jhAebSTh#x#a0vBtDsMwu1>z|>eN8(Ft0|06^eaC4?~o#i%kLrH>SA>Nw>FpENEi-h5da?=E14CxrAX-)`C%R+~kfC6ISMNBCAawXzC>&B;j-vXTAl0NXz$y$8lSNDm0{3`sjPonQ%=^{t^%?pM_K9%aDVAK4e5n?<FRj{e1nc{l}j$Qc16=3h(nnnGEq;ZVB<z0Yk7<zZTV}jUJf}yUkQ857PqKyCPTz8ELi8U~Pug0V_U}r!$-gWo7RSK_)8f9tBoBWHl+*=Kxd)m|Q6Miv(Nb(N7-mtt1x}SnFlk@hQrMuoqCLl9rkqn_nk6$L83rV(>x5;Gz_z^n|(YK*-JB7^W_va4nD~1$rETn6Zw+m<vVz2@I8vt$7}ln~d9~Y}MKwup@r!3sP8k=oY5@a;IaEO;n?)!Z{Sy&{&c}a+L5DY;ff??6r7f2%VJFa|WsEQHlRK0fmULYMWepU~?ukWz{Tfy|~qm(5Dd?+e>VKE?_9eOcEl7xjacZJ9yg@T;tk%2)VhroM10<M$sIk_LN0>7Q+}l*^kL4D-~Rj#qPNiS$5S8lvg>%$)x^!sGE$?&cOYlrcmaqVk4S^kIl8CIQ5Rf0y(=-J1J>77~U&OoAE&2MO|L6{{gS0kCa;Q!F!l#wTGzFnZd$X>ZjmAw@?QZbH12)!OLM4C_dPI^@j`4<VgA#p<tA_J}6_XeE4A1!3-LCgKwm|e<&HK6=2c}m!DTyS6-)Ck9@c%U}-sFzj@`>2ws>N-%l~j18y>ag2DAMcSoi%`eaG}6Xw$E)cSuiR5(vLg<O;%Yzk~c;Peb9UyIiAwlDNeS<%vGHc^;H<igb5c&;}>nJz##Eyt+D-SzZi#(Ru{X5FB#To}V3I9>Y!N*x53jvVBAE5LVY3t%eg7C+XqjG6`MIj^_EMre#Tr2@-U9$tTwvsO3{kR;2`)k+^k3T&)(Yn{NRq-OU2$>7SV#-MD&7oYq{gWYl4JA-g1!s`E$N>cH;DYEn^rTFjur@*NTi5Eoz9`Oz$qEW>+g^fZGcx88H>;$N_ndfqhSh|GEzyf(pH_JNFC+i)8xUv#R9v#T4YIx-$^T<W98tV#h0fBs?5FUL~(ZS@J-&>-Q78Rs#y{a<;Y70sE{K!MYu3x68o+H740x_68c+fRY#q#tV$G^=Bf=sTf(sTzg@87-K5Bv<@gm?7f!zPB^z`P8Lnr_+`s}wZg$>8(p#}adqXWCZ^M!n}L0#KsTW7?l6Fn<|=DNNhpnH3;tc$UAXNsih16C|)@FTq8gyvk#VQU`ZzA)BKWd3!HVvgu23yA7`}rhnpad;zG?MMGPbs39dNCNl#cr458-&GuAf0wu?5XydR<5D1YA$XG06s}A?Ul#zimvrdideRU-<9sbTpX}Gb?hvUo=D9AFH!^v{&YgPMr;*N3D7{(aVriiVh`^<3kkF8neOOdBY*s4FUO8UPYkLJe<qHLtvP;E6pcvRrp2gL7@CyLQ&>L7mgy3nA?p9b+_(S|X!Sb=v|CC%F(e(7=8dRLOYkmb?1UJ*k*qC;0ECYYF`aK8;}=mJsAFj<-%gy2m7$txPrtckk3lUIgi7iSUnV=a$`=c7{js02l<ia~$#8S61zRGoq1-a4duL|HqW=sl4JmxJ4iK^M`G^9~@kchwiMTsrsr$Q=WJa?54TdE<i$l+w8QhK0`pE-ieol{ut;D=>^Y0ai1qH4v9N06+x$Hj73y@eLnA(Gx5}#LNG|-M`2Pjy*bnAgCK^;O;G@lu{;Xw)(lGRaFh50s)->odBHx7S}69wp=HhCf&a5pp!=F@n=;{#sSz|Rn}wWRuykD0Pfqrs_d-_8Wb{}sRGrd^;flJRd{D(!9m8rdR(o_TeskE%A37nEK2dcnU$g*A;g`T^?!jRE*4mIuD(S*TyXQsYkkd4Stxj(x5`*$CjclcEKD(jpC?aIXI-x<rykzQpMB--a&yXZgtiA5EJJ97HZdBN9F(?a4Y|MWvO~$W6p?gigEHy*c5wK7&=@c!f+t4oPrMmja<B9A+2njYWwssj^L?j}(_w!&8FwnLtuvsTo|o(XvliKRlii_$TLH1(ZDceGCF;tt#TZd`AzP(i9I|4=)D4<IT**;rXNPoT@8_v)UD%1tJ|du2`T1R%t$;QSBQ>onk|!?RMK?2$BXH!)J{`C0TD%s^TqmqUst0c~>k0E}Yv-JKdbK}ikdkO|y(W{bwl!k1rQ_@U<k}vU*<^KZw)Ofu1_%%mG6Gxz9Mbg&FPCiL<@yEJ=_~b&jYQSJ&Zo<LxvqN9pCjRIrB{eX8S=7M%`MG-i_cE9q?y`n?CHK+lZY}$I(3&MM}M}~)IguMk*F4B1#@bZT53_T)7?lkLEZh6^RG7yYp@3q8)`%$p=ckoGyZXW^Jg)wq0^YKPVmk=e`0%0^}o(Homl!IzP#RFMS6WsDvo_=-F2=`RdPDEdKVbth`SiKPg-$-o0oq1?+7Hvim&ORVq(MViwv<iZehv!?4|gBP)yZi#<SLQoiT@-ydw)ge+x{G-h2CM&%puMF_V^$tN6{l{@0${)(U1!7(HgV)SDB=mhpQ5j?buM+tzA80fQg_3=9W_r1HsNG8O^^k>Cf^;L6mC(<Fzu5eYTY07zhf00000Bme;;A5KTTNQ?>cP)K@ibcclk8_+%?LB4A)U8zNO6;GMBj|;rhBT3PUG2O-hfGmNj?aUd_Wh2+jNJ08iF#gj+b-?$T{xvaL)jyR!yda)#^w$2f5ymA1?v}$N(r}ioQ!rYlqmm4~p9Ff~PM}H~<aXHJ*wAN%QcCp71u>uG&Rcw%5o1b+P3vlQ(^YOwIwlHD*^L#YV=k=ewa#Ve$UI^cHqU&G2`^s=wfG4pk|qdO9vC)lMP#vhxA8}>+tg7?oW2ZKqi5Jyf7TM65<@n^oJl!PjYa0rYX6qQ!&pe;m3?gVm+Awpc{b<OLJJcVbOGU_pAb>{Ia}?PYY*)Qn@G5X%r{W~c%EMIqTY6*awYE8&;_vy{-9r)^YmW>7#OH4d0+<ZgaB*Wo|PEB$9M_@NA}Cv)zjSxvA!ISB0CE86$konWzQkYskyA;r^?>ul#Fv_rbOFVrXro?zoj07gWjb)aP`6e$SSx6w52LUOPzi}as3>%NN?3Cl3a)6xw#<;_5Z3U))!X}h1hSib;X+fbT#}VNK^AF@YL9zdkP~fJ^^Pkqq(sbAIw-X2A91YHk|-ewsu26Xu@K`SIeRH(Wt|T1pR{H&5gsA@x}K_0gw{zl6~D%OYu07BExm_8Lw8DYmw#%PlRW&-&Y@|drFuN)~RKS-|r%S-e`h^dnkFc`5(s>pIFEQsfUQ6wFZ-7CYcs4D|$l-yYz>mz!x<)cNt7XIb?l&OlJBE+B6L%x#C>&fn)w!tuGNsF{!i72hGM)2v;#1_+j>53n!#S;REY#;~T|w2O0d65KHcgoj1lQ?=mV`Ow*0QjV!|Tg6y7g5OsCtt|;i3kNztqShB?Szf0tzs(bPqrFv>Bsh$*B9o}Qj0|}7J0lA^OVQE&{+;i!_wLx5!7%4qRXJpx+grqstr*;1;g9;NO8C7E-vW^45G{MfiecBF)+N(i_VN25@`s~Oo?95LFlfTRdR@&dtJ~J%(yr%+NsK)@UgM^<hJz0q!mI-q1wK<d2J%xzipE))lS#e>Obe#m(VmC@20&3@7X5-8sLJZ4ZI2!#6Kq0eTO}j3{>e(07hNEut7(OOEURQPm=>L0+dtG2Id`l~bELMj->kj}O&6Y~aMpXBX#Y=Rb3?Oi8oJ=V;hSRU#2$OIf5{O9@d9^q4oXLS4Bj;6Yr^=btae_=6yg6S4vL)WDoke=H2&0T#kpT!uA5_f|yqJ#ANCRZ93=Y#q{Oj?R)*foKn5ubU2CgtzBz(V>W^(C+9#WvN-6-D1;OO1q!P+u{oM&x0N2d6^h3RjxQXOm)P&#y4DDGnFGDHga8ji5ggmHsqaAT&td{68=--I*lAhJ^mB6#}uYOBKhnHey@*5w^Udj`4R=B9#}$MS%9hyZPsWrCTu-F&K(vVG2n34$h!(%ifNXExx&)G8hhJH=|ncr0M-zq7D*`qJI@p?#7xar=Bts=<<!zUo<wt6i<JI^Ji2z%jUYgLG))SXg1=PHjE9?dJyvExbFnZCmfY9|l0lCgM@y4*CPj;_e7EXIXUe<%FA8d}X%&(m8vSMrvY&f*L4T&5VcfJy|Em#%suWw-IGwRriW~V_50L{;XY7iMllO<lE*hvf2n@twu6=mtb#wr_;p12?J1Y@zf#KeVYJg&<CLf!HJ!aBVpylM@P=0cCH)>5dE@|F+Q^H65#M!8_9(q(9M{cr%7XUM0nW)yyY=WDsgm(-9|1=_u%`f_gD%s?}Qq;JPKykq@O1N$d>qao-3b1g5Qfh&J_u=nFT<gwAs8aLbRgz{Y(<`g(WQ*!48<4wR<pi9HfS+z!8+yBz594dGmOyC?~l9<3>&9mxiW<(FI$qxOACe_c_?a8+}?}^@C}fkIN+|*Di4NrmZb*s$l}xXtOdQ4BV?#6&ARGVZ~HGedXYej-rZ0ynaymD7zYdTL7g=`-ec6%rdo}zCsXK{Zy9V?RtU??|04^A41&Ez;`2>=5=X+C2fl^O(fx<NNP`ru?#n06;M65tSCjb6VE@*+MZF=g)MA?lE17Xw%l8i#w--&nKnt^Zwbd_(tT5(-U^B8B%QpQYc|c`)W0PILG#mX0NlWL_^--%4H3gm+V<jeaE}5w6S#a<)9ogJ&dLOP!vc%!%ocP9oN&f-a~9-5H5DUnp_GqRXTMo4`stQa7gx(LyLA<g{|RvYOX5eJoXt{71n(2ZV8sEOzn}gdKJUh5fT;q%4%$5y!>)P$hKNsq;zoY21)5VAh_O-0;`kK;*gR3c5A^v=w`+hp&(^f^RI6!nQk`DvFpQAZ8sA~IRXp<B1UX7KA8lS>MjC0$`TSyMu#p%bzn#avu3D8EPP3^({vy(b?Ch2YD-j&Y2{j??x@^U3h#o&%h4$bqS?6;04!QM0P)hWCBs5nZL+qDGM}i6JFMr=eMk~kbA&neHWY_`~*9SW4kuub`qix_qE<J>vo1c6fyquw?pI9<%WkP|A0jJL9<pL#<WLGBu8$3>nGX4R=bY<KkD-V2)F1hnILcoBwzeVc~W%XK4@?%>me8)8z1FRAOh&^XZ^6Lp)`Dq6q1A;*V@MEpTCfMVB{C?Z4R6rm$#$Ncvn6|0bH!u60U|4DIa`uT$_7d1(m?UzTapIs-upFqsG8ej|qWdq&umG277LZ;H-mTLUM+;~Mrf|g`v$rSiiB_Am#QlM3p&oL4Z*#uTD~QVxjalUaTzwxB0+l&-4KX#>Al{O(WE~-t+|74C9Ddch*}kRlWzj@;E)Xcy%BNT?gj&?EmJ;oGWjuc|JvTP?2TA!wPmaZH;$mhZ6jVNdCF`mqMluup2pQlYNq+5r<p=edZtmd($)^1#iyS!=rD@@mR<Rv3+i=2J`Xn2iA9d77{&7{k2w`BComl;Dw+~e7nxs`TIK1%p-<)4OoCC+TQsX<0&*;M94y`MuQ2SA_YXz;)eF_>bM26<Q&S<oohijYkV=gXU107o+29?l+WnkGOvZVY^w0<F)15rrbJWYi&$=yVXaW<-iI+*#D2F4iGl&P>1@?E%qhBdU-$CaX=20S;y5a4jFJ*PV0%6dw_-<Y|(cV2VTuC`4N=bS=ZiOV;pM|StU{E$*m(`~W$djV}#!8FL1{5@ZmmBwrh>X+5g{7V_vk5cL)>kZSkMM*Pn2x|9O5A<4_p`7OdX+9}7Uw2;@Igob6=n4bLNv?SdbKwjrN+4IIS9VZK8pdZ5F#7*sAy^BV+c`nEY4-6{tGvC{5Q8?N0@>z-By`Ncj>m+Y%LaqmaC2jyXw_o~gY%@Ks-+2qS$z962|vcn5!vDjYx+<YUYPsD@npZ59)>xLqQW|B7yIg^1mj@yuSS>pCg7E6;T>e(MqaCwd(Uc1PWQ}4{0x{z-*!13Ji%lSj{K>6c0`u;D=+Ibtk~{W33DaiDnLNa7n{NuUy5l;eXH)S!-;JFESds-Cc*nw(aja4lZ$UP;}Q-#UCgef>I$Tb$bF}8I^nn&2{eZ!yn>QY;EYtKZXVDYTV}LouO`5tLU=KDOXVHywmdbvu~a;+u-FRFdL9ZnWi<$_)3cH5O7+BW(CdO|s4-HiQzLpFZNQEQR2**zU3X_55O&S?BappuE~{^Ry4}<eVI?5VuA58Z<cHjfb<-G9SYu5Xe{KW?vcTri`i1lC_1gQFVb?C^0yE8y^53N&=*ZG-V_N2au+@QOr^atBf~`=uaaIIvwq{PR!2f1bX+8VT$7U#|bK}~sQ!^5XC@2871K)`l*O{}PGh!nX!#YO^o8C+sASi<PWO#8Qzh%kOn;`ZgR6Gw0)Qa8Psc7Zbm0*pyxd&)ZRRxi+e|S%Tzj;r7)1P<vh9x<%d>LyXe|jl42{G$`Pdsl*4+?Pq`9-HHq~#&}ruP)AZ6ME{j=rZLm-*noZdU?L4u8VMcf1=9&^PJJ{rdb!Z7K@`unlB8NUBq8aAPV!Io-=}4DQzZ!lb)(vKF(etoR9M2U7$7@$ipH%Z<EiL!%|NJN(^B8vJ=9j=CYnn=Pv@-j{ezlP4O%1-3VQ;=;>_u^)Omk0W^HVViQrTsOblf}rA<e}X)d$rOl8B4njmzz%tV;+a7>f7)>wOI*|~Cc;WBp<NQgJRBkEEbxd?8ZVr=P$=J$=<OF@1B6H;eQ-2<6f1#Svdq#k94OKC6?O9MrvG<dJ4ZfliJ}%%LfqwT7nD)8=guv|I;yO^wm#f|i;-C^L~O8~`_mgeLn~LPPe;MEa`T!10M<x@G_0J+(lyAGyx*8!k{%9GZ%;?&ecyn3KkV({KM~IF<RMs}<A1maAf+67&+~X4O^l}DW-k#=7Wx|syCw}INigENxh?e$FLNvJ)^hG@i9MXF7FRwj#8mxNV^~zzYAPb@weYLkN~BR)JkdFjePB-e?-NYN_jn14LB}M`YtShN-@zYw9+OiF4|cgs0N}28nVV*d0VP+okiL#G#gF!uu!u)Z5ZUE)-jDQd-LX0UP|!9x6N-YloA~447Q0MDDNB$}OJiwwh#uPg=#&8~9$%^MDK}<phZ$ecVp|2uFsIHsgxb+<sf(<h6900G+Cxkbl<%F>CNj}&=5Eumq~eEXP7qaDMv*n->)bn@)yk^QW6cocCU&uj;3fgIZ!ffpj0s6j&XTezblOWy6j0>yz<_)a)a=#Et{JSiC|qnpriX|N?`+H7qUxl~D4ta3OGlOk@j_DFAys%WpVuu7lt^NNYc!(oY@MGapgc$n8rl%@X19vh_h3yxKPQojpiaGo<om#;3HF%-QbalW2*+E)H}}JKx!g3?3TOw)3Rw{aNh0hNU>m3DLQzJ)Pjnbe{m@3*{@L-evgi)b01G?U-A$Yp)TWv=sXc6TGCgwhf{6z<bV{nQwMH^d119&s6IddUe`H?AJJ94*HBZ*OxA5MtY%`J>BWAOxq^>9vtCl-$4fauiU`++PGtKmCR0lUDDCiILt)`~1m21<lSJRbxvIwzIAlO9~31ulzK$f&=?|-EWAD&MH%f+gKf2g2PB9vkZmNUH!$@nXVnmMVtnS@V^*TUlN%@~uTXYxDGO)p7nanOYo(9FER2|RqApwN~9pe~Yn#fhRJ)<u3_ytv=t>|!@}j{Exh0CQS=(w_<+Dj&dz_~1=?PVlM^U$tdc;Q;T-9L;SLlV8_vfEtyW)1N_wUHR?oUKeGQ!oLQ_2!}Kiyoh~1isA5@RLwlvPC7|<T7SZ@C^WOEsqP%+V2L5R0+g#NZ8J`Kr=&Od!rC~kEn<A>5m|olc;n(k3@IZ3f@N5sAkt**oOUN1u=pluXu<HY6wdm8oyc0~GZs`p)m9!?e{o$3L`qqf+i`n{zcsMXDeRVGg0Kjk=`HoK-^IoYS)o^kd64}|bc$&>Iw`y5POX_MVV1g%2_6SDb$$5_3?McyM;sldA!%^EAw4Xx05J}X-i-;v5XWQaM36fE36Ug*e7)`ecSm1m!HARrM;B+JYG*?|uEA*MJe~3f^Wa{@-F+BAyxZ>7!eLYy_eZ`&6wqf6Lb8}CMUXX4onWiv=*o658Ud-SL1};oBt#!4KrK!l!0`fR=#4Kw#EwxkoO6~MZK5--834RsixM7cv&J<}{r)7?4kdz38AUGDu$g<#e5+CeL@B#LFZjg&*{K-O`U$SVyEG2+ZFXjGu~Z)mll-761duJFBP+?eyeEewExWu9j+fPS-GILc>~rCfJYB8rqhJ_viT3kif>bB^6?FVqPQcC=q(GUh0r^8awWmmg(|Czr?_)A&wb;9dD+f7KCKId<cN<=DKF%Ka&XdT<gDY*eqZ*phkf&Z$#8wYkT7j0uBsLQ49n=XtB8T&s%r0KwQr7}A%~P@U5EOz~q239O>G`(BQ@(;K)&0CXo3SzJKk<nnRgPyPl;sB?$+=5gEIc2ss230jT2B6+b`b_|)vXI3n0lV}{07u8%*#{pm`mPM>=y8%2KN{$%D^%L`H^H#ZlH$JVJXQ&p~bj3aGKR9k@9g&rXHGZR&gO<1YPq{m{#-EL?gWaLPJ6>BGqAASZFg`yd&XZvvKtwGIN`yCGVJ8jMD_N(5gw^^lN|hM*>aa9jQ95JcoDTxj`+5%IqW&K?xXl-Qf;~uqbaepMq#^JsMYY^Ed=)o{HGly{{)(y17fF38J)wInicF=2KJoLFosBmp|y|)w5dihH2P|L-*e!mF9Gcu1C3V`asLo|FIcgL#LC4nyD{AQt!qtUc||ZNQD*C)<B?hW96k7txrCu7=ZHZ`2nPKy3t@sXIaz1V`y)iOS(bWt_`e+gbN}ED0ds$<;H(CHHyx-I>SXGS~P)FDl>kp6JOFMrM4q)Y^xGCE``Xv60f}5)86}0dA2L~u5C<!0bq^B2sl^FlpK%Rb$)0m6a+}(Ydv@Vat*9m4f{Ixn7YXdvd3)JmT165MlO_~YCL<KjKP43!%)47)0Zm$OYlH!PaS>H%|%V}YEwQ3o8hwr^cC%133zut;sR2yrPM5$r(>mJwzcLw`z@xx?PH@9H-r5WZeZR#9fJQ)sZ9s?$h?)m)gWS!D?Y%;#n$<8YK!mBm$WsI@RqVnToI@7#&csSF0Z7xp^M(>kp?heuES2!2(-x90Qbl(p$&LV&Q=M&bJ+kDD7k=qq&Mz&x1Aa{cOp|6WQBJWW|;SUFDiju0^KFd&ri5y#aQvgb_o>knogQFiBMr39X&LM;*RamXJL3eqgmC^qylaXQ@8%#?xzqG^%PwlrDCi^uQ|x<uTB-4^xlX?+$z(n{vNFHA(%VuFjfm1Gz56^A+=qYUX8Z&lq<ePVOd-T<_b>nqqu+5?>Uo%?fxSV*4YuhT4Or#qan3u`phdUx!-GN3v0CVmqH*UAY>*0ctR1X(ni|_iCe|nb=JUK^~S#W|1{0Po<xubtVR$uKxUt<_*a!n9Mr8}(R*Pvfy^p1BzG#bw5#F7Y)UFi8i;R0aM%gjBsDMlWbu(dIUd7i-Ke)mK5usoAxz+><6t+Wr(#3nY1|mK>{Ml2H!0ioM^8h-1g$(+Cn%OI@WU%}sR0enRwh-|IM_(kWm7E#LE$**9%mEfBpC68<C~NCcIbHGj9R3#ZBA3B>Mhz)!8XU|y2G#Uq449wMz5KY>4tM&!ESMpou7tErG%ewSnkUg>E;3n;YZ@g5fmCo(^ts=gV!1nw>eQ^cvFP0VD}xTKGBF<#X?)F21a1(sA~x~93mmg*}pbmAM)AK0L#ZR)h?elyKToIEj{JE3GSlZzTwK)%-gb>xA5}<a$2>2C+7amr{mHpYFBGi%F7UN`+d+GG8|@)bnj$^KFH@+Ps^<c*C#Ekvx@<Ep?KR`*pxOW(KZ~1rBbQf-_HW*YXF|@)12fgJc1ABh*}+GJ+gEdt-IV-EB{R?@3M80CTtDL$fij4^E(lOR<t}#3Z_1%n||@e=ypUX-|JglNBxlYn+=Yu{r7|%{u;nCDIf#m+1+y0cTm$y`k~~4Eak#x9o3b*aw7Lfr4Z*rO8?_6AHYr2wbZ3rqZn){qTFBbqIZAn)|C_0!{FFyW<<CJ^1Ih_bE*>^z#E2N_2T3$%;0PyvYSt#(pfDsFHWhQFs>k|K_)Y!6GLdz=cXWu4a$Ki%gHo#cwS~GJk=n2F|f%rb2lNLl%69Q6P{qYJ%dIVM-?>stDws8XeqIr4Y8><PzfoTLl1bo^{h#}=a>f#91X77ZUfg{NzP+qMlMoM5Oz%ap0Krqj{On~iPmCPAxv}=bn-J~{VeQBVp~U-?@pSrS4>>T@vFd?^i}1F_c6wb<{ZG%)UuF8`W&krx{Xap>5kAJyVEMGHtm99e<Vd5b|a<g)Q5yFbbDYcMWA9nhG_LlSjbMoxrF3Y3+KkPZ&UJ!{)x4Ui*=oz?Iqh7doGyAcNj8}2~Xg(q7`!T7%_#>S%a(jf&tV-V?q^lmc}GJ44xZQ=ITmTDMgrqhBf>-HMtIh=|#*Mpjo&1kcDE5rasA)p1aMjj=_vi4MqqUtq!oQo?+e!y$n$6xfNDrUH>8ai3AdgS%Tq&T0C2Hjx7U>n^@`SwxBpX0o#D?lsV`L74WzC8UcHMQ=5Q}gIHsihtpDj(rRETqtS5Cu9pHAgiaxR8EVyg4pwhhAIzG>ufP!WyUW$r%Y^|Ks)h>%*YhSV>dOV6d$_3P*@*`mqnj#lputG}rPPV^_xO@9TKe-<t6<3UD3&O1`*91RHdd7<yvuIm?tlu%7&ZsK+OuqqE_;8Tl-sP=FOB8QWR=`)kWQgC*pJYbJ(TOw-4f01+lDR^DAa?DP850}lUj&o#|DrN?{HBTza?xD<9`XZ&aqF%da2OHv@<qZ>;v;SzANQ0-eMcQHjIY@j9F3@4d+Z}I}_agfY7BRAYN0<0eS@Q8H+gLuqD-6A>N<(b(Ge(?h@>lH34e>9#&i~3A@+YtW05GkV1<xoCMwJ6lsuWCk;UB@I=HAa@KoYwt8C(O1X54aSPS8l)?DEPxit?uQG2SM9$t4R&4xXB%vi9uR_B0<C}-2@1f=J9?H}_+temz5#=<P*1Fd4=m`a^ta^{UUI;<lq0_IJ7miEAQ=B9^!X+$1d328mO@~<{xBoud{n0d;L2Vyh30$~V00(f~#aiw;c9n_2hEuy9uCi;csVxwW9T>;k)0WUa*W)pT99UcKex=IiWG$5uw0kG*o5CW15V#bjo(q$dK1lmxfUvjpY|7ru9teJHdI||Lkt!^~O`@a&Z(IOm!A;G$!&^le2Zm89As`OpYj#re_XrL2=kk9&I9O5*<UW@{#Bw*PpCN>_RBhx}D)J8C;)?9zeJmn^qjQ&Krx6rhhkehDpDza`a(j}96>=zW@xyJtLR!vsX-p}XpSeHs6KHGWuCELY6`!5WcV@e4r+8q8tXNld8LXw`TxcNopV#%OT<Bcbfl=U+xwRW(L`yJNbr;+G3~`Sdi%6Ww*3!+Wf++ma4oOcIg+6$kSZv0Qg-gGq5K!}Su#l2_5j1!YOBai1j>V@afKm|_XC$G8m(Q-=iR3n||BT?YT<^|cE$%leiy6pdc92_76HJognRy4WW2{{3j++rTBCz07C>U2Lw?=hITwXUXMP2))U|M0@NkIs#FZX&c%YS4lak!hI7KLVJi$M|BiVfz3>xG^r74Y>wxW2Jx_68W?7ru$0G&Ek|4$P4EI#X=gG}tKGbmkNY4a?-my-1|fl<bdiv!s9OjatBM&jN;)9uFOJlN+kX^q8I$3=g~eM5{Lv$x3ygDE?QrmE5`O3!~0RM55oo3VpkYAFB3`g-KDU;{`5g*T@OcOr+uHrH+B7i3$O*#0glt&B&JZ>4~qf@e~OS{U`zmdc$6Kx5ZqFn_q;SC>U2FYN0z}B=fh_7Avd+pBN&R)mdjNJdkf4=`JzwmnjmFT!O$=@T^syk>bR~d{M&=Bz=&nC~p$7tfm*l=<Lqb8=~<HIeKD38%&<w4~qbv1vg^xiV(IZ*P`)W7|eE$o!<{PV{C;x2sUC1NtUD6x$cdlgp#ZL%jDxOQW#&;>)sxk^1rsw-xkh<E7bH3Pbec_R6G3Hv;4^HRQA3sXwl7;0rH=@oSljw9tTSt$>6@h{j4W~qqicAJRH4#YI6Vx%HC@OiqStWU0ENsk;9%lFV9MAOPo<NV<Z%^Mfvl3oP15ALX*X~VL-cG(0@cgI?L@PtJCmik#CIb4NfV}n6~op&oY91s2)JWN#|0n&<i{j^ljbeEGZBC4|IZ>n&!YPm+<ASnA|=QwIG|$uKU6je{jx!(?vp3ir^@Msbd}a6Q2iJ&`F5@CZwmd;v0>V4$K)RM_A<yyYM!5Otg66yN9l-v{S?c*u{JEWxs2)F4uCzrL)Znwp9(`<=J{m@mbv`uTJxK**V$tmG|J6`epeSJjL~yt&@E#fNm@6YcXXMnyOCv2S0+9WkL@eO}B7GJl+g%#xtBaqu*C(yWm*twy_Am?&tYlD|ZmhSdb=ZE$1`0q|}+8{fnF`;h_puVY9Kjpjq%qjknpc?=pJ?5UD&?-7+6jKMYiw;1<C3>*H^#pOH5$hSm)kbq4n8**nZ*3b_ct7QaBqhOk;Ny5Z}ExUFcZT-bQkMf4a#v8>;@eZ&5hAm1hWuNEBXqtA(!ZzpeU)T0J*FG_P_6&QKzaoe~56~$C8+fwj(tU3{~(%O``^A-wWk(9LZ{iT>>ubQpRngKVa0pMbEh-fyTpA;h4HucOlaY=b(p=Ns$Y9nk$Ycqm}VT2bCXAEyL-|aB*W}!Y!0?E3NFl$4ULlDE$P7;=_lrEP^6wqQu+DrkA(<T|qBI-m{6K~AZidxyQv}rt8lAe8=WHYPJ7|xSI)ZcoyVZo3(Y}{E@*iTs|@fyQdQ@S$#uZxCVGD)i+cqC_I@mJU8Euv2mn{m7Sea&l1O6sn#fbGf_4nP753pau55TgFfoA2_5L<Xarj!x6}^RzV*veyo?&1+{nq$nLmEtRAB$d!1)R}rBL_(v3=>e_F5$OtY81M4%>7Gjo<zA2y2ad+wUFjzS1Rb@H(%n;odj}avIFKevo#;mT_${D^gVj&<j^1ft)gd+~SHex!CiZw57Aka@VofVf*&LU|V);y1%Hkl=D3S8UhwTgdz<pKcdUT5MnoX@c=2^`&-h{za;)48MuT7sw)BU(Umj$TGEnfJ(SYNuv!#4EeE3*(k)lP%dav*ROIUYy_MEwh-fu_!P0CD(^35o)bg2de3g0a-h(tw+fEf4_hndC7X#PX;bCJj<@9B_)nmI1XW}<)QG72arVO<42DNB+!4HL@=Uc<>Mu{3?;kVU_4;Megjx|STHBme@MXkhX|4kpVbYO8j<4af>ty<ka7ziM={7oK&{OM*4Yh|f^XMUm~oNJQt^BBM}cW6P~9g}aa0X0!fi6AMWp}er5lNT^7qeF9;s|CB_1**T}PW5qS&U&Ul+yg7&|Qe?0@D>TC@c@aYvN6jKAe-Rg{v8fEBM>Yh>gW<Ln@s!i#!+x)W}kkC~vQsT-Jh3t}W=Fd$=)0vh?HMf0r~quje#bD9D5pE;&G#2b#Gqc}ArBE=UoZ&I}dFaS^3oe^_K^*|{57wgU2#F$=?pCEU~!({WbE9GA6#!Y$zxaLb^SB)xlC}f}<Cx4qtg_5OwE#&xeiW<6hK8@k1Q+_S;vs6eOdO*ag!fR9YP$RkQkLJZ8T?RpBcS!sFyoTRQT06OaHRW<lp>Qc#gc<35^P40^jrZ>_pv<!lIjY#KtfH53Lz_bjST3%cLKYPFJ+f5RNSM51n5*nuX~4F6m;9?WtIXKwq&L{(1sN0wzWSppR#qAb9ow=M9`g7tYifdN+D{}C6zs(G=5Gb*t@P~bN6_13GBt6AiaF{}hqU_q)%kNw&UErI9An37Af|1`irEb<`;@f`T(bC{7(EDQB`^IYX6-Pa2oi=dzQH8lxz6+lo`}LTdXHfBZlmaL;MZPCeibqzx0LC9=6=-j;@*yz{&*LLozg<?3oQX*MYshKY&p;7C4&7mkM6>V^<0m13^yeQeu{cZHevRr*%c0N^OX7f-Zn&)JJSw7&E9P7xa1K3Q*R+&2?)}6k7Jua<#y4+Tde=`nuzMVgeep}>kkV9hUie-hZENHb=&!W5x9A_ZFx)%A9Lu{ESEL$qak>+;eRIeTHD0GyxMHyb&T=I<hKGuiRZ#{o|#+gx<H#E+$H)!%Np2dK%gu9UJ}-sDI}{~HIP#FoQ7~9@3+!AkDI<unW-}9D5L0yD_5+4vYA(1lKfQI4!cSMu&`7Jp9b6#4Zt`0M`gW-PLhQseReTH>i8<#a~%{1f~ATp%su{yW^LV;!(@x)9F>%`1gh-GZe<E+D{rh)g6$;U-{?qMt6`r1Z<Xd8iy#YLrw*Tq@6mYPi>wWK?6K>0k<6t)u^C3S0-X>;nZq7*O{A4E)rnKzjjk7@SK9rTl|~k7NUj&X5(_tB8Q%~xkz_>eQAuSM1^A-N!0N59A_DZMq9_2n&fS$&R+wJOaWq!f6UktY5zxt1Y#R(%r(ix2+>YU^$){Kh3)=gbAEm$pxe?FhkU35&CJsa*q`MWkGCXud;R8%b0Tw#5HXu)|0{~#u!5>+es2Lc;KmLmp1NL~!YNI6sCt>t3r0EbfoTb`?5RoKBo*?b0c0xgbRW~NC0H6S(0F>|knKAG20snJB+ZF>qfXDznM9_ZRp(c}zC%g{|gy|y~IV%a0=?4XBINk-+{Aa6~0tgz00EGe0fO_Ey8NJ9?mGu-!X-GsKKmbXkb|Rbsu_t?=cZW%-1q`!8RM!Q)D{%0(a2Bo^mb**JX)`>{v~n3a6RDLw%rZGwJ7Bb=ZAc6a+U7*$uU0@X&T3Lopo&!$5#wdi%H;>jd&5QJj6PygZvDp->!JY*iIB|m6q|i$jcxEB%$EQDN29q*5=s<dn8|#*-)DQ`o<EMGpXyT7#$}%43gPoVBz3b4gY0Z@KNrh5<Hmg1gke6+w*oX#zZXTQ78r5YbsoimddO`Tzx}QxU6}tbG_!gtXRD*ZL<zSk-VCGEzUtQ+sW9_&Uae5XPx~+w8DsnN^aT!{PU_B4cC@BD=x0EQf-!~S0}4);yoZhu2FHF(sVR6(QvRQbWI_dgDAu;`Ja#oiO)cuT-yT}jM7=yN8)HM-hJdr|rGJPa@4s&|e4sKQ$}=-pV4jFgaP-}1&I`vmrV4UNT)yma0J<*XO@w(lHY3I;y@mU!)4EDNWBVaeCR$KKdnyw%-MC27AKF;z<_P;=X-eiyVzbCwIKiJuJgEf^qU#|H=_ILqlC-xQM-lf!Cdh*mD9x1$gHA4C+W5pbx-`*hQj^8YuG;5ME+>g&byKV1n9s40h_g#jabyPU*R&`%2Ev?-_Q`EwO)052o$Ma8EEgFCj4w|*jhl>aIi>5(vF4)EXD4N5&rVm>+!?Fh$ZfwQ37ZPW8;7G(k=^iWYHu3R;RdRjg3Pk4B1x7jUM}11cHHS2JhW^<oU4j50)=cxt5&uw^wRd)_K=t_j?bu++IMXLb1(oH93&Bm1k!Lg9Huak3H~I32U5vTgiNA#cx;HsC>lb{Kw}sv00IL5gHZxuacOaUgoGsrQuH%yG5P>ilZ20OG=U>Nt$h=6I-aes+lj;QQ;j!6kDchlP}1K(wj}1jXQ)f)2dGx2B|o1I!54EoCqOqUn~Y&!fMi#Cc1kNEW!XkkQ~Kl8YcH>a!hnfJ`(l+yn{{ys%rsZZ)3(7y`WI4ciw$iiEgVQ_T3HDJHfrvG({tbKXrn|Ino$EgNz0GOisx(nU87z=&~%SPn<_Pd)KM_vFm+pkXL}OO8X=cui&nk93aElzPmC~yIrc5HbqWBL68Z{+xe~&i4wf4+sLmw=&*DcmZU;Jqo_T6Xw~olO7rMovks*XgPLR~F8DZ4#=#Za*3--iv*QY|buS$$&2(S>|hVfz>xjm(~z~%e?wpE0YY<Y>l2bjIE(|{FyKE*L(8!o!<6RTFZ5%Sc|1i$=hUF4w-ajJ5MIbg2cSBG!9Q_4tm5u(D-)}dZ@rCoEFAc9GAQp~mv5x-pTKe$xWZj~b`!D5q`CU=~fnK7~9@mxE}wGltx{tD+B!cNPXIMQf|5vU9%gzV~Q!d7XlYmG5Q8Juf?>=swJ<hKe@ODKhsS@t4f7_`i=H~{>7uxvPrwdfpSt3f@~%FG?Mm`UD<eWjEp$A-!+o%G?B9sZFn?kcVDg#1;lCC5KVkW6lQ#~&~Rl90E}staP`y@Ye@5nM6wMTllkgGy7j$9423C(6nch%(~dwGbZxE`RlYSzu+C5gJ;AzsyZmmrX`!s%v`K9yoQ}m}Zsk-hXnKDndgXYN;|i=?eMWC&PBi0*!Gz8#usKJs&v$`ll0q_ZL(-NSIwGz)CZp5!8H~EM~E#yIWG{2gn7+i2EBLf>oA3KgYM^*Cnf1twj|c{%PGeLm%*#YoQ``ALrp0;={)Gujo8}bsO<oEOs;=0E3>7IDj*vs9lyjev-DzM9@WQOo#62{IB5bniwvdp(T1!1aF&}F`hkBP#&{<Y&^J;YcbSFHwD=<u4VjiapH4_IOcy2jVO=*HD;=49KQ+jhe7hfZli29weU&dsM@t$+=$=rfif&VD9-)@RYb;P`dqGCzt^xPZCJ_bHGpQWu?VQL^+c_Hfh|nx{^KX2fmOL_!QOC97;ymd|B`nlH+U?1=o@<h5YfgS2my4L212422P*Gs?`R{S*2UQMj(}6l%!{YM1V&=)z#+s#jIq7=Zh8Wt3BdSf!A3#IdSU4?d$+cr^uV7X^i|<mV0+L!I-=ByBN!$w+&B)1le7u1{18ruOb&dOn*<4`wY1RNV0@G2tlK_25mVcBtbGcow&P+FfgHgTnm8EPl6t9CSPZ{qBolsoYJ>BjAr+rAX2e_f1@&EHXV`Xs_tv59-iVx{;ET8Tea9Bdc9Xr;dK*bl&@x_gG7U%`8*?61>!(XHQSEYcv&|NpCW|6I#PtCpbxT1T?dbpMKyD>X&mjq<HG~<IvKV5R=FOF9;dG)|$MQTEN>xP7%HSKF(`I-+dvbopi!ZnXW++qDD#`G@%t)S2EqA+shYbeBUv9sO@zGwo7!Wrg6f)GsVS<a;RMgE=$l81}B9<^gzG643ilUje`-NW*VD}WPg#z>!cO&z}sl;<`P5=|}gnNz5V5NA`!BB1r68l*PL-cCLZ~E_67o^7?2+(I@ahTT6K>hNPcNZJTb`DPr`t?ftcK$MpLH0Y0LEe!uXjTRm47l2%x(KmAA01<XzM=WWAnWs<U~DnXw=!q2ifII)q_wz@PA2bR@HzLYd99VAwHP_84|F3mar-c=v&4C`7G)y4W61Xst3k^DNCH#e<eaz|3-g!8Ig0~`-@XF=C!PG?+OBk3E2!BlEuu|EDM**4#qymLOTKb@0o>ins=RPQc8b9S-iF2O>`{*A`owEyj6zy5NOi=5CU-bJI6dcZ(+etO&XqWrIF??mKxl6&3+#_|w3wCu<VF;5O^72C+hdScGej7CUI{_y;9>;mU+{9|0)Lul{C(G?v9BwE?nXRKXw@#1r(>RP_XAj|ibEUMhB^*3<TMKz6)(CJpyp^pH+K@khf>iH^1XVyyC_smqXYCtb|vPAIFK9D{Rf+SS(s_l$Y&B3wPKN6zV+5q@p|S+@N+ttfi3WN+Wu|TBLHnu`BD!GkI~lnZC_D1Ngm(yiF1V2=RWa+$nFJyG`MfN)9-kC`@{&bNXY{6&mMJM9s4C&aDY1~0M!2V5$vC=iTOXhF29+<ET_R_%a14b3Ut<_3yTAiP=2)x4xqHryf}zT*-e?JWksE|4B*sf5y6^MWRU-!*7W<jMsehUTR<-^y1#4TOZjdHG)o;|peK7{_5A3fxFOKyW`pU5z#?#gmqJSSJo+cOxY!DEZvti<1j$CPbWXZO^Lbb^@|bgI%YzZxX;R~zay<Cdh{&~pDvGEvC|+iGC~pNZ9fM@elti6d{BZ~^fjBHz);W=$HVa<IUtqB~+X-|edCinoY3T|i64;dql`eRK2?i^?!sKE!g5MWYxqrfkaHQ}JT`fp8QaV{Im(p?G1Y?8~-i=NrAv4N=!h!&rKSd~7E5QA^e)bgNkK;BAOog6uQDHKid|C$yRhp{xroO+tKy3qD%#jyIeu^Wt=!&G!q_826m=&UP!OA5_ldJ1QguyfR`t>iTrN&k=)+hmA>+%aa3}KH#CoR0oE&m2ra~h8zR++Dl0+#g3`r61z-}RZILG**Krqql;QDTgM3r9SjcFoE$fh=7C8rj$d16(y8ZtgwmA?qW#oMu6C2{Xn<@053byd7wy3IgL14s`w2E9f3cY4KI|E@E@15I7(x65ZSXrD`q-2{HPm6Uw;?egVw3;8d&=e*%<#P&6$lPQfp4AOVSpxr@Psuu3`L3wD+BHo{dug&*_>Li*7AA#qJaQRe$#Fja$3=!VHCYC}UyzF{ZLGAEO@X6-Ho8bx!`5TV<DVIA*?YCy=NkV3wz1i8y2d)u{K78gfwGd4r~9Tko`VAod~3N0#YKqxKVll+jZIHK58Iq7PFzc_VLMBML9*B~e-Q5q?X!h9Aw?e=8|!9-?1Y(}{$R$U=m6)f@r;H*x!fdOmq{ICavxB~`}GV9OzrQ1;bZu_qx6g3q25f--b1Yo7a0<A#d04_OQZ#axDOIdVI6qAm!w(jFKKCSfD>vByc2ft?xp2)8MUx6OsO8><ut))dpZqiewoy!-yS;sUhr%W?Al@a>*?sOoRBa)>k+Z;5OpZHR(nxwny#4jzqO?4^|K745qV6Y5}{^~ymZuv1o0nWD!EK`CK{CCSqtABe@#RqoUQk=pW1@HNFPDR1&0vj+$P>9n7Vhp>X+Y{Rt`=I(WCrpEu9t8ySYv?dvb`Jg1t`+m1an4ON+UD7|AwgWCk^`!Aty?$|)izSkmYRNsL6-Xe7qq1%h1<llfPf_UNsbV=Z>4{id?vzP-#W^=EgODeW$CKHcQp)4pT~uH3m@FQlpU__H`@&`xZt<x=;fvQ%0*cD&>3*RzAp|)r^mrDO(lx568b-2?p(hH6S~6sPNgf>z28DK-_9Kk$8hclwF~O*S=MYF14*3#EIwz!U}L<r&cK|UqBxne(UQ2*0Pw{d4`k<{9A$Dx?DqAY5XY_tjyMrk!mtN?kiO<MFJD7o*lMhvB%EA6-nh{G&a*x6(yCp2Rl5=Mv6_GrIr(68x8K<2=QD22yNJ_*hV}+&K~#a5`U9GCjBt|7SAA5!{rWx-clj~@VGWD@M7N+~If0G2i9CCaJe1_VJD`BDGxL$+7&%+l+>)OAaRQrS2`B=HXHNw3d?F3g2S{UXqQ4xz#DwCVQ+aj17o<BHrnH)~0Qhq~W_n)~>(pzm6kF6)IaQuhR#^FZ@?L}3Bwf(kSC=xKut=z4f-S4u!2l(;0GmiUhxTD3WmpJzl9qG)?Aw%Gmaq`gg=un%q5<Jx15Hu~wf~uNiA&XTfWIY-8ctNXj!p@3Yt|Ni$(_1=Z9~N0T$6kx?q0;2JBLDCQDWh3D-K^7+*Or#M7t9|!y(nXX($@VTSN{hy%Tl`HA=E*VkQ33V3Nfs{*RdA_t;#8!!diX#Ls`nCd!~lm<Ovl2B!&EnvVq^e;G69{?lx;W-I<Up;Vpk0x~r|@v{Py?`t{*;RA)yEX&awbb$z@mg6D@M3Rci=63-tQ+1JrDJ<wOv8T<;D%D@qPYpKZ9TPa?S^a6t2OZ4Po^?>b{31CqB|mWosFsiTAe8XN($Vo76t|ize($1{g=YgSKuNkC1#87ZigBY<^5(vYhSR$VI)4skj@%Y({?5pL{L?pY)fmv#&4{_DW$K)uNB7@ca+-Pk*r~-LW8RQ7f9B+JShL{OlrmYX9F!>&;<&0+u8gGvs5F-~J+aSx`oiE_PGvJ%lKIRCT)%oK$X7i6S_G6fBP45D1ok5IdaD+SxY!^2ZJy=jjs%a<>}7>w-E&ltncM321Ro(l7u{ase?X|Lnc451>#>&eyp-|EsZ8VlN&yA4k8WKVbe(D0%$;el0z|~hJj$q8)WahKZf6M}um{i~be(Brhw!f;y59MGk%PMI5W2P~mGG0|_t+94mvgpstLaQ|()`|RX-D3<lO;0*f#U9VJgH6Q&VguQJ{Zqct|H3Nrcs#y;38*D<!liQIC-Vc%Tybj-4Ibz$3NxCSjl7wQxs$Go<P{jO0Q}|X=erDPidJ}C*HNzW#He|vI1y?D&|5I?8P`P8fjXqxww+G?GBRvEfO-PZ3>7PghqkTCzTvJAyYH0AB|1BW&*kLuE(5<mzpv1;S35_@+QG%0O4*l0-3Xd2Oz%yD))AX8;cI#Z5v4#`r6#mg=gTg2I<Bufq(1RDJmg<3SZ)3v|b-kl<oCH7VT@NU^8Vq7ID|5r^M#cm-0{$#od%{xObH#d5ld)KrCqbLO%2odu&Bq(2mkoMq`8QY4aL_a?5pUh!QrP1yQJKi&oVx8^U*~Vw$y}HQTub;MTh#0Qe0Oot--TKL8Ro?98)CJ_u}njg*af(7`a2`O)L#!cY6zVgqtz%A5#@m%gSG{~<rNdo1mULbq5D8YHK`rIgZgy0ph5_HM$6pYX*51qg)2Q_rDBt)ce18u`l|>%1s1_&#OKZ>nKZl47Qiz+_X$l7I!__^=2dat~*NiJ?RFXyjf8-gcS&k`V2$k*Ikc0zMLSXs>C`z#2|mY&^v)rolMOQ^6fst7o2gToImiI}CK|+3$USioab)Er$5K-c4&)x3YI6#+%vF=fa!Bon@rB3gObD8WBS*YF1+w&n=E5T%@d&N`NESrkie&8`<~!5RdfUOPkUV+wqaAX-wR&IB`-3d=$UmEX6M@O*g03V`2<F*enL?*=K`hKyN@Gf~UNc;Iaz}-^5yfz3ugE5s9$*NjoO2CI0Kp#2}gP(#mw1woO1~+!?xw=rdxC#qOAneW@QeH*`bd+4fU^w5yVHP>^aQ3H@|tfK*#@t7Y%u%It71J2}qg(ikdN`Yw*yE-?qNd8zu+qJ9rfG7SDtjOrnGMPed94)ox*fn0zZ_v>mQ^-4pDH`4%5*g6_;h0iUpkSo~Kp*t?M+9thB>*bD6^oXGYtJxXU*5)FI<{`qqfv`V*dY@YU&!Z519#hGIe@BHq(*GcFZiA_Z#z$i3gz`@wZypPki$=j!`)!U3qeh7a8p5J&ygd8d+U&TWTt<`EoS|)2BwqcE1*~fq`pc^&)av}BXD6+fnhPpt40*bEIH|PhG)w%Ww~bBcPr;u6ls5AFdVeUH)ah}S05uAB!W{t4LWn*2Ea_D;a4jUJvH*V~<_F6U$`y4v#87w7I!5W}%)4i6&K4;**}Os3h;ehCN4@Lq#Ou6G@Qu21-UnzfQxP^^_QH@Vd6lWKmh;MTDp!?=a<k8WC7P9qB1EV00-;cH%H-iYA?#IbH&&n+eN?4K;=Os}a?O~VK&QdLddAIlmg?{xQx)MZFvv=d{dyj`v*YwF$L#`M>6hGd*-~^b*9L<Ho(C1E-`rNZM?dl7jF)L1)Q8-NLRa_*vAM1wmYvJt+}_11ne;BB{pH7ht$K1B?U<2)#t6?5(a1O@3-0l#dkR>87U(c<1`q^cW@6ctHfj}6%H*t{ZSe@$s{xx*-HU;azh4kQ-X&+J@U1#9FvwA=Y?g*Ie87qroQRDzsNR*@&4$Dn;7U+~2E&4uMtCXjN?8r-kKn1fs$P=r61WA_W_&Qyc`>0{b-DStX=DQbSW%sO-YkWMmS#SsH_0#)xgm~6Aour{nj>%(O2;PzJPw<a=I^Sd`fst-%>C*h-#deW<1@5+ls&rD25ZGdw)&NGT+#oqx$ywzPA+1w_W^%bxB&JB4Y(6sz2FS<t5l8MjMEj#=d$Qm=PHxZ6)U_7B040cIhImb_29O-$=;G_yHI`5#R^QJUaSF_b9Xp-cy!m7PAz$`a}Hw6#IYtyTm-|#PEo)R>sCAg2RQJL9YnxJyidg*AR$}%$loylRd*_^2Jt28670r8m*?^bmLrh|SpwA!+s7qPFg!AH8Bo-(66k=CpwCjs56N8Am>p?RnJruBEuiUrmMN`eK1~9xm49t(+|@sl{{r@^#zXF373bBlI4#t00FQdj`^I!|{ZP7<PDQ;B`6Db|M={%7JqclE5bf|+(f-~k|8gQk-+cy#3lbN!)_`g)p<L)@ae|fG@AfON{S^b$U+m5j+YxH?Xy^3}1W*dXIbfJy`TwD|QbN<TYR%jY#mG*k7eaZb8!^*2pOhJ53wNvNU->wi(S#E_P?TvJ$E|5oBaqeQZ6CG>2hPbmLaaI;M17$QHHJ;`Uhtfg+#N&YGs(!_y@WV%uwkDt#>o{3z9tAu8K<!(<(Mf8WKyMZ@{Wn6_UAGV;SOnrFdM$GB;9(Ewx}``NP8z7$-eFf%fuR_D<7Nd4ymEO+3?s9!QUqMEFf)`Pe^x+O}@w<HWGm3zlQInUxc1yVVA3);O0sI1Gqi|{MaOtS>(|K$y0^fP7o%ZTC}BAILMfj#Rt6CojT1CvU{Qg_Ve+=NsjGG6Oy9oG-x^EP9gxpqm&MTn%YXlI-Dl*2FWC6zCyEGFFArH-b43S5yWHen2?lh2t{q^l`K6O^r#iwkmurbBNTNFf~$C(J$sM<^NL8AMn;;2E#=cx==*fUO;_A2gK?4im!BWbGmnp7ViF=N-v@>xhsnJyHrtz!Hno(I#rj#bWE$e=`hRYBH9EiGpE~`4)xkZQ|A1(y3ia*;@$gmq>swdlqpmT5DK8c$X(kE@hWod$!@cp-Y<YH<QG~UcB;Z|!!@Iz_!;!!y8a){6crA_4Bf=T^g{^7@gI08p09)tmjZPU(sy42>*8V^;?FJePuK+5G83pd;43hgj!TgX9?zfc+ss_z^3kLPhcC~o=B4G3CSL>Y-Zqjo;u8LcE;I)kNzE^hd5csKB1Le8>VknX{*7?d{gJdHB=sGKWLmB&91{qIp(6AhK?hL?*p0m?LGrFpm{DW2JoaLu7<iZPJY5lsB9OuqjzZ%~l>J<s?>V2C<z)a0u1sOv172KI?(QYJ?oy76oglWREc{w|c(qu#Z_yKiu=13IHe+|#95J|kEbZzOcSFOpgQ=dg{GWc;zJ`@eU@b;pn<WtH7chX>CoijKv5`mzxPNNR2+FaTEY7?!^>U^=N+LEz7%2Z+4in;%y3G{xPwy0{HFj+p7J{5t2`khAf>a}SHUW{8=dXY#kmr*bNIDO~oxEzMHeZlJ-)X-+^XIr+^#ko2M0LKyHsaCj?*odzN_1vl0lR(BeIgo?IRp0;<Nq4Z1M6eqca&{b86+!v={LL=g!>7x_o;l?dX+C3~jOc@mFy)hxpSZs;S+mmbE4pK`#lMvQ$LssC*CQMwji^TC_>)uKdYit>5d)7u`Dz^PuyKH!`~1F##MI1Zjin<%*G}Q^sfO&JF#}IBYDU^6mgP8O0S+HPb7zIkgHQn*;m$|#kR9EotD%h3dBRI-^jFzrE||%IaSi|#;ZTntMMd(1NuIUJ9*1wqDhQNVu`x3<&{5-dQ(%{0P%j^!f^=<inh<-b$}eiCh*?LDF<%o=wdcYS1s~BF&iCYVG7ly)MB(uBdSai#7SJ=vV|Ftc($ySTPJjl|MtlANmdIwsm#9XtuJn@vFei!ZkQENb6>A%s3k9S#hWErQ=u^z2*@Vpe^``%EF0pJC{q%K;W7fI2oH!1s*^<qmVM8DY0O+j8ZIoN&Lp~z6mXQxZzc3PytcUUFsF<5f<DsL|fC8Rb0yi#cU>Od#ZAR^ENw@?29rpGjYYQtv>WNlBsf1njX};xd=AzU%{`!>^A9;D2ZePnVSF&`q?=OcH3zuNZpLP7S2`7I<M%&*ii4i<$DIEAP>(Zbp0@LoNv#*tf0F#}Rv0S$?C>2$OgjeC0<BJi$1_PEN1LPG^?bz#G0w*-zZ**@r!|0AvjsPB!6nfR-9)qIf6%Dju&TdgeAb&AqV09=*vG)h`fvuP<zlb)L|5lUH(}M?&*4MSW%>0F9i6dQG#{GJ9N_G=AGIfGWi;$VzMU%6Vmsz<<tpw7aKtambT~3R_k4@$`8Bf4{x>K-=^HCjmYo&|8o3rW6QWujY0)W*9l6U>g0-KdeGS84PZvMAR2I3Inn_MjndklwM$R3f(h4fXZWpF>1L`?X@ZlweNg{wr4oqU}RN!kWA$jQ)MjPfFcbt0g|*i`PU71B&RJO`Am2BeA%Meu{z3PCi-52Y~&?$+zVS;wh(sz|#bYwgX#2H1C1ES=J=e)(bitV1z!y#rd|gfbNyb5`L5vJ@j7&*~efo8oDG;&9UT)*{0%hZDZ(g+=PiGDfohyvu~8={2;q00D!>m57tzuxK_f!ww&T2USovsON$DuUCUw@eo<e`%w#BHUJA@Mi(fUa*{HR@)@l3h=?)>HHoJJoKm~Q)PI1fRY-TaRhsB`+*+U@y&-$9ydM1kOS?Ob7Ih}DI1os~sw*x~_m`re3(xy>XY)FBD!Y8^Hs+;n7SA?UQTDv*CW`7bdY7{szTwHf$^o{;3^xA`?d$}L*}i0as)-;jgJmNH2JcRva6-u-8nGCV>+7&K*n^jK`NAn%0VA%ALhw0<AZkW6so}k_oWUffajzigrp=IlnLj4gf%VT2K~HXoEWJa|?j|lZ>&DgBk31>CoE)t6kLU4zp_8`xjwKLOyF^XdKJ%WBAI_MSbVb8@Z-`tu<?Xb)Vu3tG1u6l}ciedoeN*Iy*&aC=lX4$J5HE>-u3eM?cG$Ro_d5=Kmep>0JSw0)z2su=LQ1-RG!lx9ErxxjHj3)76>u!c*bLGPqWawwh#3E!dj_NHSUPu@+fA<tb_M9)Glo#7nt>z=fu`kaB&*o?mjT;|(~hLHtJS1xOIg%h5KRbp@2!Bd1@l;D;`u#*(HG?cO|3FeWr`f<o^4!nFIP=VPvwit{TL&p`?QTEVQYYZ2JV0&VZQ_I^6)!0Qw16ifM6F;;0``;3uPIj@Jy50DX@RS*>`lYj%7FxK`7*e0=E~`Mk)t_lY??D+4L-;vKCmwDK*K7++wv#$Z|f{s4sE+K|~O$xhIlNdY66yT~+f8&mXT>iwQgJSmomg?m{ijy7j0&G$67Lg7vLhjkP>k1ePA0?{xIFX!ED20u6ZXV7~jcD(8~$Kx6OP)NfCzg?h_6;V+7))<e3ETcs=V=mT_^XCF(l1o#@r;#B@jn!_WEf{DKu%B*@3riH)uTKQ|^*DEc~^dmIUT#SOmtBtDwkv_=)$|In>k%xJu(~IIVe^U+fxzCCD{#AlAo@9&+p7n3;O}X0GW&*wbc=7-sQ-dN_1gLu^wFrxJUyc#)D~6rbfJ6$3nP5qIde5v*R4K18R7;uoXakI;JSoOz?_#B2y~^^n2Mzz6(A3_9fNvk)dxU&ksb-wTY;P8Al7WDYSz#R&rW8`(5X1icYThHtjm~qCC}xs8(W%fH`Upxw_H)B02qW8p#D++*{D`{SC#_?tsVjK);AD{KSB5a4C`qd_R&}0uUoRQ6P|nD}wxIdo))8hAtkMy~4W>~OH3;|3eNVI4ml(BAiBr`u+yJW3k12cV#?N`s<|_-fjL2L;RMxnP^oOO20j3CnKBP|((>454CsFdz@IlA~)AUwkMAACRw@n{w2ib>c-oOc>wGVd+%ekAyiY`Fl@8<UBXpea;_Y*UG3i`iM`2|NKkkFUIg;~6l20%ZDqH^6Zi+D_2g=?jeii|K=s7MUH^Y(bqb#aBekVgLK+lZ};^TUip8V|0b*reNB!P@>eU_v8qeDl71qhBEZkZR>B<zYLregbXqJ0#I(aS(M}Fj64Ao*G@uVL$v)hhc5qb_z1}sp082VN!SZ)-f@9X}B>`ZIF7+^vaLSJQ>11w^HCmz2xY1!iuGb6l94ebKt#E%9!chFfhx~zK9B<#If95VdR61eMiNhX&8CCxZ7v<)cH_qq$3%^o%8Cj9e(5|U#3(7<;N-{`T}aH)d_j2-A)Mf-n;jMwQ|f4ZU(~!jZXgJ6d3t^!Zgh=@ryv`m4&BVwArSDv`0h1MKeYn;M_~RriL7uzGPBqNB920tn6c_A_c)a;>_g{hg*^pj+S2GKCGH?g`d(M`x2qh2-}<Zt15-VoeASesbxumE+#{n{6`4dM`8UJpaf)lt>W<${&vrMz%R0~pr+3G<Z=wbrhGRE!DWoVj@>ZXq+Q7O6WPPVD)uPGJ@MVa)5qB8z#Aj=let6B9*j_?<38SwAa((na3k$gl!e&u^NGenZC}ELh%#)iWE0MG$BAGEF#|$HN~96rX;<q3>p<aHJU66DES|2&_9oDpVqcNt<Ve7<7^i$beFGNmPF3mKfhd^k2958bX~1gMsLiKM^Nf+qDm$<hu$lB;!u7MQwTW5-$$AQ8&tp`pj&mGqrMk>|+ox;wW*PHa><n|{g)aCF>GwQR_-78|j?n(H^&-F$1eZ|_Y9b0LK6BlGK7W>YuEw^5hqjB{<+Q5E8$X(;6qM?#a)wdW0VcQ${nAH(7laaReQQDMS(eQ${=d`C9I%3DGo?8Smmuo4VZ+49^A8~Spp(IfbcfwG+eq1B@r8&gk!cD2=R*+mQr(7COgQxe90HeO+b{zHKroOP<v)7?E~KP`{ExwSH%b&~Im^D$vexLg{5+frTa&nA?_Ub0tn@r<PWJkC_T>EFB?pu;FJX`Yz7qdTftbGKDNR)RgAk2`oEmtkWdLZ!UXuFdw!6PSdgy9i4?YB!02Ae%6!WA1pSV64ZsnSXn_J`*TXA56AKr9x9}l5m6XZx|s-E#<FSrAJQpj*bEX$wN{BvpI(bOQhx<j~zF*4g7)K5jB9bXzNR+fv7y~cUX8SXB<=RSIfIKK!IuZqXO2Vrf(D)?qNmR-SR3FZoZh0UL_#hl4{bVnAYR5NAM{0^|y&KNT#BR?bTaNdh3{rQoCQPR1aq~~@*#v-HA`fAxUo7n!fnwGIP9;PLRkl+_+hNq%P$Q2dd6Y>_DZ73d0)GAU?slT4=@CYeV11?xGasf&v;9$cws%broWrN9L)ABJM)}uD-LXAJvIHFS`2dj5w^2DvVvS1(;(^TPBc>%>7Vk&egYlA>xnlUTwJd{{87YaJV%dV)5ALhTNm+V0+P^H4;w&1Yrg$`xiDWjtz6A1}gGMZtUoxDY1s;glJLU9Q~p4A{Ty#n5L=i&Pf$L19l7d0lj51Ie{=-+{siyDkK@E8kF&rIc%z`c69)kl6nI?)~Q_|OBUUiW}-`YF@t*`2R2jWz1;FT87qlbN+6v3(gIUr8w8#Z;&4GY=_(X}u`=Yo#{7O{mFVK27Vm%YeP*t*AD<i~90&vR8VrFG|87XB)AiF3_4Yxl+mQN9XH{Eis4K5M}`l4q2&Pfi~y-N7<W7mQTw^e?p1z&T5~8F@-M9FXDkIr`uz?ilNPUn-H2(moN%hJp;xE$qw~@$#=WRJxgWN(0KleKS1~y_xr?CN?l(vc-b&0!!fB)K9)L!Sj(@IJ5HibCLK?cscXAGfT0EmHW3{wh~yCX{zjZqx1gk_daUs10epJdgBzEI{|Z~A;bZC9bjG%bVk2Uu8PP@L#b$KuJn8^!U@S}jf~CDQ0qNMhtq3I7tXy`9;E{KonhCTDibUPb(b%|sa>#f;i;@)N{o`kGH6hvVumle?ypzdMM3I1%gQ$blS?#ul!+b^3F>BlkIRDTwyI8+viN!o>2A}AX*sf)zyI$6Ouoh~Zc7&+tU^CV$K#0vBPV<`A-q_&nVuZ1oXt37jEZe&Zag-shGB@y)<4FO#OnCGEG;ue9o(?|B%Tl%Okz@xaosYn-(CBXOA~CO9$8G<tTI*yA{c#rC#o(7+mhwPANSBod<Iw2n%<0^bEZK~|wh@I|*1T!xsNsE^a}t|_P%%3hLDyMhH(b6BzLdnX%X0l}`Lm4_mtC!*a<FD*H4RgfY+Rep$63I5x?E`X$(U&H_!ht;Fk`gJsokVvSqtsYN*i<N;hiXc>&ZE#IcxHQWigDx|H+*%NOSIPT@0cxK;8I@y*C`T&He;3)qC#}L;Jje96-9>BvixSt>x`r+@skQfg)!X!i-^s1ky}<6-ZcYaMY;oN00DHd^1iVuqnmLdY$p;E-fo4cho;|E#SY&O?T0n*qAUrZ{EO|SO@g)1M0h!B1hnIxH&M)FvA=z8&yI33?d@i_W%EJ0T9^@5POEG^s|7|*oWyBJgGzm9oYR-HGv<k7g#HIk}0K>-jt*j&Qih{V|Zq82nGTS0wV(P^3Xp@*i1pjqVfas(p?q0IVFQDIWO;ObaPHs4b6%qe%HOjxGvkhlk)yNSykkCOC3P41NUoZh{FURA4xb7^5b`hlB2olwUHTi+^q9q<>YLSN#1+7y&MZef@DQm$xE`wIZc<ht<24NuOyrpeO<dwn{=ZoKeMJu?YU|+>5Gm{V1r-m7f(W2RJuFI-p{<9Daq6ZntxT%<oG>k3nmCXO72AlKq#S08JU3Td%0p_dXwex^Jdq=@}Xbv9z2+wSEFAXpWJ6HD(l7$ebW>5e$#x<Qdt|%sTJTG^Q10CfMi*eE7;#GKsBjdWsF9-9PCvI8D!zs#aW%tYmD_P6_tI?(Nq5EBja6Nu`gerh~!C?5*-bCkwJyYy1-yU3{nKD;-AdQhdbv2C;6Iww<oxMy?2!*CNL8UiV>6Fgygp{Vx+!oX>#6*oihxJ8I?y$WdgN92OX>%2$<Va69&Xg@r6>+hk?A57wgzBxx&;jJ~E`^QnEnH9Z0Y@P)30=59Y}#WOH`-LO_<z#-w4=*>GmI`Ix5JA+eoEmTl@Z&5&j&R5d)}cWm6|ZIDoDBU$EqB^FhQ<2a7vIPIEK=5)E4BKNzUxmn?{i0pywuMaL?P)Y|L)7Ncrcr`obsfvk>)mU_{81?ED|0J;rq`>8`XD)@4cze83VXD$LH)hD&m=PmIGm6}~P}*Fj<YsW0^<|sN5>-%ILZwjMz$>XN7PBORk44YYsR*&zJo%cEQC?f2yvHg}f#Ob=Bov5rWlj{+3meNu;vj0G4albBWSi+h^Pp-+FOw`NDIO0RkF;VHAi<RgB+Ifck|HUSEaf(I;(B$OB58uxeuwn9&RV|u1XrsL54bL*ON`}=4{tK*FoS4bE40A9C{yv`(Kq46GvYY>x31>s1b}ItoSb}2qJ#8NB4)LWC@2<4t9INb6tXbY{<NroZi&AT`b8&8j4DjglsFQoe!7^8^gMVLBOMPUl*SOBA0k4!ozm+tpnMPXqz#A$GK^1R`Y;82+x;V4jkOp5-TG^4+T+O2TQYRn>&lT8?qg}GShLS2Qz1G?bZ}!KEYP8MD2a|K1p9Y+;qS|=7u%}@zQ1?otfHG1&dpMGr&Gul3Yp%0cHQIZ1EoIattQwJa)j9Ha0%HMQ=dQMVP^O*84tTpvLIvr{k>{hIA<cI$(R^nad=Wp>eDWM*ed)=)3i!WJ;D$D#rsW@PMO7`W114=Cs#82$Koq`K>`Y3U}v~O4IlNDS5^y1{@s#X_>yaqnK{Y`U&f2%c1dOxlBQ|ee?5RfBm#(^7-K19kclL@A-jeEx7jyh`2Uk~e3k!~XI*CgJm{3W4XjePjQ7|n4<kxEZgLxoB_i?>(lf>o#|VuJhwI7^i|}ITuN~#$s()x85c&IEs;kVfzsl?P+J_Ra23<gx3&M-7c+G8k{9PDY-xj7qv0zXxo%hS)G+G|r^mtrySqwB;(S+s{5~2}(cw{(2bSMzQ0LH~;+2(>SH@@+O8*WYsPKIT$OYp|!yHsD_hLIz4IP=S+9BIyTd^wxA$*|}AB#D@0I-$@^0D~hUdX}nM8%I4dM5xC{2S<O59Xr%@F=WI79`4$+nVEHWN1#=~dmG(~2C56mj@z7z=Vy|l;WQl!VnWlQT~e$o^J>YZ<DG0=mSRFzQ*?GjhszQw7V?YNuV&rQ?C4rU#E`>>@HKdl0SOYm1Sv%44z36~fkH<Ob_NjmicnA3uoB`&dBMjlPzgpTVgD`O2PD1VTX?DMAjm4lxB{yNA~;{xs(=AIl>N*Q%9Y%zSeX1V`SP)gzuRSODB(*I9~11wGBiMp;5eXDi^$Z7#Y8dyWS^h`v;nvc#Ro1ERUixWI1iN0uH*M|bHmVLP1D#lP17)3%H_y#Lo5`J$77LoPRx(W#?K7L=)T|E(5+sJ#1FCsV>0=0={S2No6TrZ)xWis1+#6;P1Zy~k?CY4sYJA3X2V7Amhlx{)(p`Z{k5yVb+uhslCM3dRJ65A(=OW7FeQ&kTAje=eQ&#XQ|#4K*jAz=QdiB8W;4>`jBuIAwlO!=o)aGh(e(CK?9kdNH<&s{a=t{@uwn12yx#v`_Ifzx(-p0o7An1GiC!m*G%>{RCX0g<kqo8{ETsE(Z0S($`gb$0vRo)*j96b1^L{Sl<5n1PcSXzCk{P}L9?v_G`3SL10Z1Hpz&SOIH%U)Eh5IX^Xk0)IOnzgiUQ@oti<YGXOsXcF&Nt~(PCcAzbh1n|r8(aRC`~998dlusSsG8|LYmYCX-+!ngn~5954Nb1rUyla=bRzYjNZm3g-#q1Cr-4Ao{Da8py(#27}6wSQR2i01!Q{6LfVRn)0vcYQB9pID@tve>a=ApmP$#H0+K?LB4dOjLxgql;f&ZstP25NRbgH5^zaB#IWrQ__*md#gaR2I7Z@=^L};4uo<&;G%QhUHk#<xX>1@#(8F@Op6RP4i+ol!{<xXUIlVw%>^3${ik$CTO;>1TKsf1_ASlz6^mdWyz<7O1ijtgV&K1UM!y^39-Yqz7e)Nbt{`+9dE(Hn%j<?g(lqq_gqp|0~-<utEHmY0IA-Dj5yb>nSj&ah>8$*tk)_Vh-DuRmq{BCC@#k-Z6n&ptQN^wvo|_|9>ZB+^8WHTILXn(!p*9tuw-C6XpZo@pgI0ZElU>0^C97K_MS=`ciiaA169q_5j-k<K~i6k)x9;EN+<$M|4zmewW3MM)mUf8EZ#@$nvx(5!Hg2?84$KQOG54<A5)xCE@StW;WOZy*RLlP~}j77~c$;dnS0jizZ3r~Po_0-`va52yuYTpl!ovTr>(NZ{cgcYxHRmC_{7bKqCkIw^^Ocn)F1=x37j2^K(LJ9$AL#c-}HLvqnsc$$G*LUTD-P*Y>3vb8c4EiZYtRuc^W2bGSJY%~*$aMD(#Oox>FOK%tCG_NpAAKpV@40|I0(rOYdxpohU)`p3*1|>&$1c{a~TU(Z-?i8LL<P8uV1}jN6^26pE`oF7Z=<YbM&w+>lcQsQiojwKD-K=mx9qp#nNn|0lElC&N|NG@qLRk(#H(>VMq3`5D=?Z&&@9g5OjoL-oEM%uMbDg41jR8YnZi+yw(R&Jg)vq4S1KEUMEj8*#IG&LxAeMG2C0?Z-nN^0z8EoKzC}x=}#PUZ5#jU_5FwYm1Er#C~1^vRRL1|%V@LPUk{Sz-K(x%k8VXo$Xuxb(-8t91=M6tj!f9QtD$BZuwPyj0o08An;ejuS#_0~lyHDu6L?#C2!XX!VQ#5PqcZXQVsM6p<mP2^SNs1+y%mzB1Jr_dIh4SSmk%}EG!3jJL4b%H-wJbus=xOlTyMu>$*)2=r!u$-0M13OXZ$sgX?vf1X{HCl}Zph}_}qP$z)c*Li4s8WM^ZUo*!704?YpfCWs17LC?k<+0|Awxy7Q6)e{iMq*<0ugj=4!rw_Dp}#x(|Ly%TFjCTh)|^uC*EW3qJ{2D3J$TamjrJ>mT7~ih*!VB8XIjN0!T=eHzxhlWo%bnmKeclg-n@TT47iIOK?D;Ao7Xlg_aZUtX$Gc!QYm8P#RLF8K}>OJkekyW1NDzKMT?tWw8pry8RP+_ts9Mf_>8AtnVhMF^#xz2!v#e29(}+v;p=+cS>G?&Xb&uzeR9(E;Vs?_+y-VCmAcWEc?=CAjDJat46y@=S{R40MQPZN3?`jAIq2A9dDOUL!S&k1W<U)9r|0bW+DN~%gkZ{EIQ+!S?P4jNGfr$<5T3Kg^7TI5HOJXnBZW~ezeCkdT1HA<NUC@Ft<8f>Cu^YVWhrhgJJuv5|?U=f&rJU)Ja!r>?O+*=RFK6lJhL!Rm&Gz50|%fiYX3y51M?YAaX7-P1+4`^vBqI4OlzRJk^I-w;uHak@*b85P}Md7bl{pSFJ35^@q1MdF{F?V|%OAS-xRUv!sxzE@#VcDONsAETci27}76Ss*Dvb0<qaoqEmh@t{i7$D43x`=IZ<HbXghKEY%3}7M{H-v?G5IpRHohz9((mEyAC(fh(_wdn>T*z@x&}q~dGC{BS<xalcW+7>9-#SesfR5n{$z<`!B}^A^=_Kgdz9*IODE=wKukO-0-Ipih`MkIR;5+F9j8YvT+icpDBi_uiz-$ePVLv?rCL2n8TIZG&gXHe!iczTB~-Pef{`A{-f80jDg>AGS%Vz(tpaqsEIpHjOK*y;4PEK{vn_+$V^J&0lIVlE1<e5i^mcn#s_2S@3tcV!!VIx?Vi7?%k;&9|u6}Sl%?S!njHdDsI86DZQx*W24FQ9%vAQ34D4IEuGqWmpFBhvTa)I3GN;T?t5B@(ZMT(Yrl9`sgM@v-3U{ItpxJteDbeL?Pb3YmH^nV2$78;ar81;6$`_J_S6G8B@~5OjLIzyO9W}JuIq3qaX9y92(@@(-#UilNf2Ni$3i|Z!ZBjzF%WjC*K3Xb!leWPjIROnHI_6_&})#ZSS6c(J`x2+SHm@OTDz3)9K^QP|A4aO%eSzJJkNCQYy;{iAu2z2$}q>nl?X%fi(A^yDHwne<{u;zJLmvYP^S@exyVhZvPHLGh=VG1A=^dov;$3_Vm897{y}gp@Z|b!EOG-@_?+9Nn{3IElEX_gp(E{n?WoaU4D%|?bV)o7ommW9y}gu2xlljKP^2#+*dpV&98$$G1Hi+F@9=f2V%#8OX<vx$RqS?Wn2^DuH#og9@XHwv*|n+>4hpiV?+f+ylBca>q_n_iS$VbCehZQA9H%fmb{gL&=8h$FVp@R}6t8jsAC-jlTg_>+0NWXE!jDYVqHYvQ*%zKs7o8-7^=Ge$eg>WI6YIz2R&Vm}I8OLcGnh|vXM})-8d_Zs^sb&$g5bCN2rm7obgD)%93w+T@y53%c2L>#LJa@iQZp)|6GNt`+O+kliB-4ne>tbEVe@HX*~koV!z<Gfv&p${gEGvy;sMDK#3eh2kVdEex>wBrL&pw9K{<S?XB_qbcln+%cI|}_Zs83euc+eQMF=<7%_^qoB?;*1;Ia@SC}Es6h{58K!dX!*GSJ>6<dK`zk*!#(Hnq*^(@?av_tOL;G+NsZ2?#tq0tAJ*2?ad%N`jDzR>Ajs8?^PE*OQNzcEphnNIC-eXU=nJ9%~(-d93w3%re*tS_Ya$<Jqb&^6jzrv@g3hzCVzPNWF<YV+LM>Zj@W{i|Ug9eyF!2z16S67lB{~tIvSP#;}_pmapV4l{T#E565*+5jUS}n&;g#BlsC`#-D*yFx05&m3g-oyb4q{9HO8>jbU%^F}(Izs&W0SU!{6a>C@XD<*eS(Mw!w+sZ8v64y-L#?ZjS=p37aB$4~(Oqy<u#Wp+S$pcclv4$DZH6a@6XL|ymLYNUlm*C+4&!DY=!A7~^#sz#Wcdi&=x<nDV2!0gwCI&I=<TErd+#doG2L-){DZP_FrSFNCQ_xJKlo!8|Z+G;Huu?o?4Zeu0H7?|P9YNohrvVMVJ8aS@ie(cF$E;MaRA1!L%#!2jo;e|CAovF0|0rt4TY!l=WT{314wm&SF%%I=DfNq7`qg*<0uWDm9r*MnU|68Wh#mU{HA$m(ru1LB%9c>e%;IiCNO;f|NOH9)Dnz5{gK0>E;jl^EokuO=3DQd1=ocYN|>K8AEi3`c<S6WSRIJCfJU&|zfA2TOA+Zd_G(H>w(ZB82fs^u_OTZbUOd<_{CGS?!XZJ}QwN0nb&mA6marJ@Oplah~o-5i+$47>wS@NA(B{tVl^Ye)HgNYYfR9V25ZF&3;F9@?zvwUtZA@}Tli|54=yE<`Ai6*ldGFZAQ>`{Q{E?(pQe6k8Lz9bmBz^f2KmD2!+d<DO52aV0nzgzbu@ZtC{jl4-KYSjDCkJ)@5Pm9YZot}ahBBXEU%^;;B4wDt6)dX^?ft)7T+^~9s8-Pc=DEvnBZ_;Lo!HOlMu4#edz2CUqXZ5vqdofPIdT6l^GwE+OgmI^1ZZiRT<tdg{lLofgW7gnA9y-Wh-!Z||=oDc?H%bUW)3uUp^;06q(E9`vCvvK9Yh2}{f?dGJ(B0J#&g)<I~hp{;z`!M<6S62>S1<EN7rMqD!G5PAF8D78vA@Ed9q(}|Dw`|Sk7k%=1+xL?!CeyZ|D-<7~^!*QoPK9+_g9Js_Rhf6J-(HC$C;o~14-r<(S-rzs$&Gr<j3K8c5=K!BW?n}!pudqh>r7kJHp54RAWq0boe?Rriuuk8E5!ZFPhe<lNO7{wp+uD%->CGv;Rh>&=8zJ7(X}3P#;S@-YbGqJEnBZS@f6g;->b<g<qQ?cWt;`?o5a`951k77Xf$~Ei<#>lk@?y8wRekg7T-vyhvEro`bf#zO>8@GBEx!0J<ZG7s~}#|-;o%#daa^~7C%>OQVc+mi1!&M+%w{I=Zs7T4K1K9OrQpg^+HzS(gKC_>i#v8n_9QO^@8xjX(Y77;y(Fmmn@<bn4#9C10`DUNFyphLo@VEO@}7;F0ryIUc9AALK>U!hj$H&r+Vd<OX5pg7igMhu88p{7B<+OrgmYwG9hH;zx_&ed;sV#tY6sc^TGz}BsZISJ|3Tg(B|ENJ(YkttcOAsyN&0dmMY+s2jg$BCr8Vj{EBq6<63`j#sMNtH|73V_z*nSZB?<omegoZr#?}&KcY^{#J`>s1YYrqq=~NeALQrIVt#I2JbZkw#H77fm*a-B;ihcNC&tY{bYO|iJ&8xSs~hQQq2ro<Gs_vU+uZNcdN~k=S-A-}mvZ3u-~G>pD?2y^#!%xt!f`%2%Om<}?A@)1+2hz+ZIyR1H$t~-zivl!m5=iNwF{n7wECV-;lw&?OJfrYoiYhyCIHN3@!pR`yv|O8cJy$j_Q0{i%lpS2>!;y*G~2m6zx16_RC&N(*Jkdh!HM$J@ktQ;3P&=dD&Il1!b{!A^&z3<jb9obKwHc4ON&e<3Zf8FP1RL4S*%5<?hLn*tsh3Rn=qGk7aTlPCRF+$Z}Aq?eMMAuGfoFqYWPR>q79fTgtm`R6B?eca`9GLd}D6?n;KDqo;43}ikhO^9a_PfV{O4Aew~MbQV@?{_WewQ0dWn9_3ANg`Q!L|eSZ{v$>V;r^B1g*ll$*n?S9-)s&;YHY|0Q^xrw!ft(lb@VY%`CvU>Ffg!OGNf%=+Z@}-J#2yaz*7AY+)D~mf!{W)g+Rhb9!lq&NqHOcI;7NIPsAw_HmqK(uEfNE1#K!5T()eZhC3NMr~1Q8!mN6UdJ4hcu|Y5(JItV4uRlOdWC3+RyyIE4nSua(w5X{N7mXnBcNvL8@ldZVWrei)RGBKYu!ifEEUEYYj1zNMc!QTYRy;r1HYpkKOHAmRiV9wMPqv7Qj$mNz&!p;lHFYck<=*no0br=0Qd=De~pWf4TCXJ3ZkH{J#~4Z7R&Jo^dO;I4C%K3Z(a70{|^WlI0vm(D%S94gr|2)-KE$b8TC!ze`YLPVY6lOZiwnM#QMW(p>ij4xkTF#TxntF$TYnCxdJK1Etn;C|?*(vP#HBl26itJ4h{DamN0pBJgVGxI!xQEJ$d<J4gd{I*cA$yb}6;^5A}pHz~zjj70+M5NmB?0-grz}zr$pn=w#FG!Css6(uVrKm%bl!9>M`|dQA*Jw9%-nSZtT4>cMzReopMDq*>-a~5jITr6XU;+or*qBC?KMXIx56Z;J$>LukHf|)Zb}q-jtCn@2FN7}dn+=nUk^fmT*lHWX=cmGMK88UJba)kFO^H>~V>pskziN<0{jHY7l)Z!h{gDfA6{xI+#l9_++kjZ)0$o@W!HPgYtG#|^z!LMe5sMJ<1zN3&k%414_5vW+3x^F@O5H__k%P;(xrY@IF^EaOFOuQG#kdE8$kv_jCt$>k@&EG(yU-M(f7FLy_L^5EX0<{yMAz2ybBWY|0=iLT2fdJn&6!3jFKWe{urgq}h-@l**YataXZX^b%nmfO)3D!2M-Zp>a}VKvtG$L^=}E!AqpD4!H9P;6fyrkd7j(P4VS!n{#2A=}7!mWFt&PZxmtfa<nwkUR2FG3BPKw{^En~$&S4|DO9=*-;p5cwWH_u-6eNkxc7{qi>9)&@hn-UQ^uzIF*i`<BmABq(j3iVjXlI4axhPIG;@&e$slIxYe`;T9g8l>)a)Bd*z9}wp1l734A>8z2hFh~4_0>s>IHRR6@7%C$=q-1%B>I*w=7IyTcrviGWhiImGzrMa>XI^09yfe*mO6}YzSKkOo-Ki4N<v|I4$&Au5U26~bl)1qUBx5~WDud%dSTw?U#;S#E1V7yV_P0{V#5k&Y9EYI(wPj{AU(3=lwLe%=vQHVe9odJ=zGWSOWZn%O-?Fq7VyK3F4t{1tLpgf$tu#}U+8y+vfGbk(4o;TexH;sX_!Qh5ClKn+wveIknY)9RlDM&lmo6kRRp2AS2TrJwxE5+n2GLU+nVzPRDnZ?&6UzUnExFX+)h2pk$Urf34Apbo-2YrjSqyvt6EWC$xTi73p-6i4H#f$FX~qDcaLU)2H#7r)elTW9>3qDQEX-tt2JKL<g3lY4h@`596Mrw~T0m?-C_yoqh^cQxhG@6p-aPdAA;2L&Q*5-D|KWH~mvovG16m=+dxVn5mldF5sesl;x?P!E4GzZ;DI@Wfq>}u2w<nf&*2cI08<~5sSgwj46P&7_cy~gkNXZ(yl1PFYO=G#xx8)MLb;6j<Pt(6RdUHYT`Ip9v8MR88M9sa<Q@cK6Vj6jE!loWb4dTxjpPoZ>OX6$VmF}m0o35l_edgI`N8`>yW)5YcSM75bLMZ@;nP7gsS+Ip9$WS?-dMLrP3;{&k1@G%&I1@-(lN-EPaHFX@d$7jJ#=<KkWCGt&M?>&g?lvo^TuMp>)y)e52CWvGUe17e2Y$bS?VSPR{$jtrFnTQr)_s%%6pc(ruKw9m=6}T0e@3)EbRc?ksx&VQi}3!8CzJuceLHJ~d27eDY5+!74scH&9f*MTB_VdE|E$L<u|Zz7)Q|BOJuX@3iPg+iEPnpWC<=Q=3>F~;=2U7_`P3H+>%cZOCD`&FgEiWdE8u-tl9p|PqEDJMwfCa);xuAbCp;ffR$=PZ`=tC(uQBf~@e@Lgs`<Mux1}i#+WZOBcy7?c3l*r!jjxqGpTc%wbSBNOM>mYS!17Df3h%&k&`fjkbq%42C@1S^7SN$xqu<M7BAE554B=E_D=18u{O1OJl1`7rQDrCY(Za>yjj;L8{P8TErNJK4(j~ax*;u1@GO}$T<{c@;U;ki=*K^Jqy5WhQ<HU&x?%`nQX!_anF13~n;-uF50<03UVAfErWQgS@7hqieDy!w!&5$dWW)ar{&}4_C^)`OAiZLTKNl~3nB4pk6fIBdL@w6hB6h8ui?6k86Zs(;A+1j3W`kY-l_fMmpTp=NQSd2XKDB{pAX@&S&<U2)!=$})&=l>3@bf>f&MGz`_`oGrWR2_5R{1?{EbO-bV>x?}rujO9NCflb=QOs#RQ7^+7$7Tb??gV<YYvri;3^$mjX3ZuJG6;gg8QR3ytR)n{$!0E)sS<InNXd@~-sH2fkfR4Y5nZl#IYg4{uCjQvwlRg3AWv<S-G@NEgSM<>V~E+p7Pw$jAb%xa=HQ~BCx@QfplNtD3$^Gcql0;wYIC*4?1=ChXWg^ePzAM=S7rh?#?fmvok~-&tQLO`c8I${xTddA)L+L_0N49}la<nf$b^#11(RkUdr1+J3qUN&Y6(*Ta!V=^9=QV+hm+guuY^x{M}boDg7^&^#Xrsm_k`78Q-A!D(v+qgehU1XgUtyA==+d#W8ga<HjaM2kPiNuB!dB?dQA+zRCFE0)HW&be*D^%3G;RQ9z+65?snbz3M-I4`<7r+UP&A30gPNRgoUqaNS|~32a#fCeu52SeMpeu0i4H5;865T7ktRcdv*aM$m^Jg=qS4vZjUtDUESA;Gm=5@^Bj5;i-gJ(em}ykA+H%MUOFlTg)akNXl>?u#P5KkKv~c<$<n0$Y?K11;lry_1Zg!Tn3Ea5`4#P%UQ;Fmpol6sO|VJVL)90{Z)S36?~D%7TcL-k^A$ZO?eA${ah+0R#M9z!rRgwU-ZFtyV<Jp}i2;1CKi~2kM{W!duDfLMSjNnN-Mp1k(F<$bEk*)FZ!WBsdU=pjESa&xo)=x~J(wA{6WmOk3ZF6w3&;|fSw2vB4Y<@wHE&r02R{EfN2(v&rRxx2h8x4JUpZMWw5-{g@T@PVV<6Wxs#6(Iv~X|{a%TU|lLrJVxZfM+w0hcsEQ!}`eBE6kk<HCHKctkwc5H_7+d|bd1OVkV<PSc1Fos=qIz78SC|BdTtaO-T_>bo696H6!{W#tny)COmg!=tONX>fNU_%+0rt)Q0c4|mF*C22^PgQA`L?#4AMiT>zYfql!2~{|Af<4PwqC~}$C~_9-+*<2G4_j_?IROdu;ZNmA-UpT)#~VjV3fDHB4!bu18=!$2bpZ!m{@v^;{DAyxa18i>91E3{U)0|rihTf7DdmmUmtTm#qP{|FLL{TJl;NP-B7RQ`?(NaZQJn}~*~FM=z~6dvR!%Nobp%zoB9Urek>=RdZ$k}R2(N>ru8b|T5Gde9-z$Jj;?d$zda9s+8}DcW%?awoNb72UUCJ2)K}I5j;;4)-ISQp+2&Kcy5SFh0K{=ECpF~&m%__i0<>NMpL)Gk#hhO6NtO0Q3j7P3ImWi6MqoWde%tY_^;vvC67X^P(yC*uGe3jjsptzltQ9%fJ>bVkV_xsd8%hh0QRW!a2ZL#XNu4N0SMe;^UWQ7%ZDNDXLCjDq38el-#-;mm5-CGp@ag#M5>x4$xpfk%G03(6+1qsaGOWtUJ)iB_3;7nnudH9D?1cjP2YNW9ec1b+|hnCdN)+_n-B0-}+TleFgiRkITs`sT6Mzil{&ryR)D(8lUGMP>vxOT}p%P-q$*)fFkrT2M`yD6q!5aJr>3bl+Xd8oSlEr;^<V0Ro<Z@T%hbtGEsOa@M7anWiN4hxt%Co5pU%sWGNM)gzu|Flz+%{CgO@PQy`Iuz}Q3h&MCh%lp}Z<L>XeI;WfRb}{XlTC7j>Sb(<THO-d5gFW2-@V|3RppgE%ydG1lsRmqmwVp5vU`=BtoWLFrIgCLeeO?PvO>WifmcYg-sI*y2lDqId;IJdmj|M6x7;)TK6nmJuNuc#$=NBlua#^8rdX1&<zFz)qGE_i2|UJI<+{D_G$ISZN^-giaDYUpM=D$YDb*!Bfa=TH7RdFfY6J}`gn!!0nZO-w{d8Nux~H$vMc%?t6uk<7&~9DU&WZmWFB<l$PLYX76Z$ZWllIRCJ`oCAEZO-hVkCmq6M6jsAhB$c77WV*fRajyx6^@u;y+49AYLG0v!N;!lJ=*1SfGW~H|gpTeQ?5FH5|ZOzMnGP$n0!FsT@n{PQqr%5+s^f*F5h8>@PV9UUBQStK+@4PjF*^Ub-on66ZI=ww(LxP~|0Cl_<2O#SMfTA|Pv#!!c<`V8BUKcvF@7iqYJ4uSX4dEO$h;Z8FCtH1AZW+)YSwY3ZUq(7Q>xfBcwgjQ8i2P}t&Lr-htpQjw-!>lwnNOLr|pO(hn<37IlYk^b59%`E0fyL>+3cn(P$=C}Xd|D;qWhzb-8*xFKKgy+I=kpJR+?>N!tH-nsuhZJ%7aUZ!<vO(u3x{X6-urj+|=i>GToDpKayN$oR33F-t=4rfGLk(SDw>0bGKOxdDYsZ08g)n(?YpEF(n}TTuwA+$(tuqi`6VE&k?Ib_GZJ@6}u(a{WEeNKEL-+u#O?}5h!OmTKoH!%Ly&$U<ZrR0_dOc?EwMg|0s<lH7%=Z@Z$IXAzb$u|HSP;S6gEqZQ1nmdpS3~^5US??RB@JVT%JIXl^lJ$|B~4W&{@O>Eth}S225q4pBVycShN)=meu7K7Zz}*Moj5dlOG5@iHkgrNx6j6`<NlxVkz3A(29shkh<|MAj)?v`8z+qs4GOP%-_&IZQtEQZ>`glj9=!k+-zzgheXfh`ZmA&h$N|k-e)8XC+t*>5-0HvoX#`G#UjFxRE)v0c5xa8*wGPz^QZwITO#<~U+mP6Qmqaofgs$eNx<whtPMJCf_5lMX;shqY>ojzZvQxW%m#%iUXnehVOw>WV+wA5diUj)=rbBq14oW+`Eu&x6dMzb;7l-=L<jR2IX$Aj#)+K%i``<)jy(xy*8GXkk1D*_x&9#QDnng4y9Y-S`SjZHxkx$QazLcKgcu+dR3KFP(yN-vrC6Gn1bpZ_9*~1!C23~Rg7v!|cWymJ3kC>4FE>|e@h$h&n5y@rknAp<r!{2Tm4tlAkg9ShQMv(QLGQ7ayQVziu+7Sr?)$Z1GFm_t=NCS|)IDX<S(+rZ)f%{FM>j}n0)_8T8qj6s*&Gcw(W*@S*J<?p}38NX5bd`uo%L|LmfM;;?(rS`NEt>R`X^^UVDgAtloz_P|CW-qa(Ss3fha)I(rS6~gLn`Fn3=9AXwr-QiSnIRlH@=-x30|J38o>eH>DGOh=Oc`x+x<}$r=4N?uWH2ubP0|7{v(%6ji@j|=ZNB_Qgs~7gC8+LU|w4+IvJ!-(iaKYS~t9P<XT5jRE^iVJQ=vQVeHT|bXSZ|s|rjmG4QPrQ89oLY@4e%<vpQuR&IgR^a$XVcymQABs<Qdj-1;GBYRh|ywVdvaUcA3N-M%cir8>hSy3AqMg8vqIWr|Puc`{jX*d!^c=<kc2PKQsUDmur*0s7*ux@-W$m3yY6fNNoPe+OTZ7ebPjB~XJ<(Y7nxg6IvT*dkq%fFl7mkE|2WL?6miAvR6K$WRgS)jU`BM63$K@zBsoxblEtHxBdEvwV7K0MveRPGI(o%uNfb*ODE&6A?b<gq&1R;XLcN;7vrHI4%Khy)4rc$M_hAW7h^lFb!OrO8a;Bun<UB2#BVe2UO7De>K{+Dw&P6={e&d4c;c`_-{(9x<7gLv>p!x2y%b^Z$}bM>a6}!Az%vUM25YmOK{2le{6e(>@Oj<O*<c08PSudz!f<GpvgFLlP1Lt4C<UMjhmGzrK+IV_8W<y~<$hzHy}ys6`rh$}jNGGD4=uw00Nvwe`%}t2EqPPp}ahdh!X%&`BAgF|KsKz1a)vl+d~I3X%;*?N*+Sz8aq)Q_{orM)4@kaz5j+E5S>DSs5oFMAVoY8zCx@9*vra+`o(7T2mT!Y06wuo7$bY2o9>n81vC6G-EikuP0mUXFgS)wGLHGSK~$hPmBCXDOm;r?s%T0VIm6}O2qO?Xf(JU;vFfV5@m2Tu0>ukJ=334S5v2fdJF;Rbo*)Aw9AY0g3oKG4%KOxHg!PN69K&@X>c^hrO$llLZm66X9A&)mzcURUwW=rWk<sGed7=z$5a$LpW;w%T`j#D)Tz=cNdOV^IzOC8D`a2$W;BdLzh-P+-cWK$L~0ZZ2VsIa551&fRbEXp6HTmeZ8@)U%t|;tPQyxPoM!XKJD)9HkpPa5o8aY0N@1_SHl}m|&N6GMU`w{KY$FnyJ0LUTcI&{&^K_9-CHEc{4>3yM4VOTI^}ckvxmtuWFK7|5u#Xdw=TbxxiywG1ggm@1&AQrr^cXAAmOaRVFdf;+axx1Ke!}F&PL*z`sut=0u<K4pA&bGQ;O@6tP=~IY?(I2(s^C#Ezyi2~PE*K_*Adk>1GVl|F{^cydKeTOH3l;tm>dv<LZeZClwoXxALgYjN=#!Y#&Jk;_yQL(XACe}uPa^%+ZqsP-yS^ObDlD!p-1;O{2tR<R(yGSm;it0z6-T*Czm$H!lY%C{B^HW@X`sAE2~;%^idkFDM$y@ivl!)HA1Vz1p^`UIRhwt`M0^pz_pgGYcIQ|<gCk(V6e&C{AmB-Nz6dy6T7(eUxbi<g~7qNI;0*&Vb3t&oM*Qr|IIUqxXSqocX`IT1#}0DsgsY{FHLSR9}-eSSvmR>HGmE84J{EAL;8czLn$P^kU=@Hj9!~%fmwJsPC!!yUFm!G`Ac9K0Ay0XXXBX95c-ct;5nw-O$`H<sC8IoKjQ&~DfGY?2y8ZayV+qM6v7xIlGo3Q1b#$)JTgoIhwlFnN(Y-J5O5XeNV%3=KnzwF$yL@Z=lE87U@#0Jwl43rIVa|M;Uu1$9Db^d64UO6S?1q41yOcP!f83Hb1bLKjA1>M7{hI?;$t)~Mwy|~B=*=YE#Q?@C-GGo;EAEHeqZaGA~Qx7s|)flT2IAqdL;f%LDo0P#7q=|B*+NauP<F`nWM4!<hz4aWa1Rm6M+`FXb-5F0r;XtlEV^R>^~TR$Am%0dYQCDxwQoF(qbu5&_SpQuI&?rfgn?`p7z2@D`EkEq5A6c9!Ij?Bm==q@J1SwGz#b$T-I)4xHWO`5-7!A?k%^p2DeEA8cTUDIML#$1kK2qrQ}1mWcg!K=uMnKU`Eu@>%uQvP78^lcN8egrL^hiI>KCmj*x#Iz#%d^mM{gZyAebOP%sr}Zb|e<3#OQ?jQxlfXoXoh1Rf3!{8RuX&K*wFmc=NEMyIWdsS+EKm7ub;U{l>_mK~AMEOvqGCo?}2{7XBwaI`73lkcqkrkvIVV}>bdXhpkwV-l8n=WrYuF;AgDk@64LeNb*xmfus4GMe{l!Jb;#l_~BbqD`r%tBMqyw3^&>P7*4p^V)-|<ZxO6*bLeZVa28#x3P48vRIusvZ!9*IR;>?w!)gK1tsd8@j5-^Sg;)a!_({5r*-z!W`wcnljoh|&1+-B9JD|1oHyw*^;Dls8gb&}Q$8`<bfHcHRFS6gV}8h%Y=yvtTus_7a_BW@cF;XfH%15MCqQD6(#U2T$e063y<HDOM*9K^uBMtVK6~&s-<8PP{_g8_Mw_s&?~J(}Td$}Pb6PcrlEPq+Pkqax%|G?B%ev&om$6>H<$2TuGI$FDpeTEwIK3!GqCCysX|cPuU5o7^cRAJXMKR;Rtcm(PIc`npFf*Dlqip{;qVDj|i!h6MC?f<pdr}q@0qCD%ExIqI0%+sKGd1oamp{*bobYY4&~q|>=_Yu#YkF<XhpWgFFEowM<G<L#n9D4dbl~oz9j$d601`q&C=kqmYJ?YYMtrn!LhKnZV<}u}S6D~hVYeBMx;1RwIkrLT0Ld0mUFov{l2CW<N3g@$8-KXHJVunC#^6@MhvfL833odfRu%)SVZHDHj38%1;RJPWJa?3xif>il6^8!w(@v(2sv(`y_|y7<%vhn%CgrbAhbTfnIw3^=FPNm3i}!LlY!(tvI!vf|0Q8}`-RCrmpu}hqPrff`GiymPWL4%y%em{~(H*K@+~H&<Y6QPf{Ohy~1H34?spM^z-*7W8517_<mE*?+Yp0u<biV-Y{L2yePy=O;n&h%_P6Iw_S{^rm*?W?jJcADT0lHz1Yf$qNl(8qzqSjuMbB93^1ZeQSh6IjV0Pb`>5)(s*L4TK>MiJ?BGXT>PjmNHE25X~o5t82-Gb-byMXiqErXyTNX+R%xLg)Q_I{~t)IfS63dhjFUT@1_gy26zD_+HUM?QGO(3z!qLvrhG4u;h<uJrvPlkoS06f<_U5c0I=?h<s6>3m|X;NJHX!Tft`q8Mj`{h?o=~|2{c&LGWNmo~PEfakblv6rj7$+}L~(aPT+ri6<c0c3i*sT0|avM;Re4*%BS$u%MgP^qo$?GJjci&{QO^;<fx9NCLVF1XR4SXd$#2o;x?uubpzv<ky#UIAd4UH3YqwvTJI3j%YufV-6$L%$l;Z$^=s+hd}R&>7wS4X8?HaM1VpAA7Vx&=>XC=c{pVc*kxqLZE&D!X1d_mi;2^soAC93hIkG+z#H(>Ruv)??AR^nR~Bi88k^rx6}c9)J7fUI+|x|q{DG0HE6Hu1-?X6qolAI;p9PBMGVlP%ECQrF+XImi(y;JP7!2ND`ONLN7z`dCPR>VwnkvnRArnildJYv#zl6KL*g;wLRv5(T{4_!#8W>H3>bGtTA~1-knZboZ58;+Htl#tilNch2hPmq=#ioNB3DLZvrl}*c2hPgCZBuG7Cf?SBa~?qiDdj!5h^(5e8i=#t#VZWrEJ62jKrE8dK@WKFUtuBFetujnS*f~U)WmPQ4IuP-oWn5W;2UM-ABqZuTnY9WI{I^Wyx&mmd3=RDg7)hmoW5YSvnGtv%#H%4_!)1BnFAMl5%XbPj+0RXT7V|pI~g#@Y1%3+%~HjN6D3(AwWw`*mb6zcJ{b|l-gM$hEdzrS*i+rAZwHIX!7BVf=d^LyC=BJ`KV?aZT2q7WI3do6GB}W^YlW;JenBvw=Ig_luPF9DBdo&BWa?-yYj}wBY^QOT76WoVC<ye?n&=fur&$^3-cg&Eb<olN(1t6^?G*{1vQ~N%g*Lzx=JHsAGiSwn+KdmFzNQ?U&$lMUZR=gR-RG>h)~Z8bk;1sBvoeR<7uq`J6A2T_<F=;BE?!UCf?(2%B&^?|YPiGHR?fgWx1!U18LI-;=gfL3#|9JAyfZ;4J##@wz*Lf6*cF2jJ9Tkjh^F&e%&%n^!&}UA>84V=gmz#>CYbI(7$=?F6>Hprl<30pth(ARX4|O46al&dwVq<zJSy;nU05W*#g@@Lf}v7F0*F4NYg#gC?x+q4Cfo5I!^FUciKS<P7jdlu%%JSkmbOSKrH6Qo)ibLxtgdS6)9FmrP1QYHhDZ4o&Whduf}>IHw@}eqqaM+Al(WJNzd(yUHLXcjNKg<#d=%3zf~tn;Ty_4!YiYXmHr=6YVkV4(ec*#oU{ZK^g=q8=_X1DD`Km&k9E1Q$VsrLg>aLjiQVoGaq4&l;C|%1%nU5483B)!h=*gutju$3p>O;OW9q8j~tN;nql9Nh9NA_7!Mp|cfbyNV`b*N2IZ$#p**8(~DyaBRGNZr4^c(O75)q8(`{;&1;@EyAX-U7@(K2@!cCeY5f1L8QJ=eoeWS+0W;vC`<-=?>RTsnNnQ(h>Jd9zE9!INIf;Bl}Fx&Bcs1<a${&;1AB*Hdxyz*(m*LJ;)CBoM^tezeoawT#)H5!iX+WUsW?1b_9G~JM)PVHq7fi0-YY?!hqX&CX#8J3B|PTt&s%~i?eG0axVP*wEZ4xL?&;cW(2*&p(9s7i1vdAp{>is)bI#6Xru>IJZ?~1DA-5sS2v|AZXPd7w_q4PQ&+GGNL&QGcT}38BL)e>+wD9Ap=)0t7mlacqoz+nwJAR0A=-b=R7ra12@~!-uA*^RDmy+N)jF&s&Zt|d198S5xbN~7Q{2n&SSl!FcLptZ7+K6I;8Vq&S;cUy>_7yRg|a)WTjK<~8j|lyi)!NG!-jU=C=Y65VSAR+`ue$~N_)Vc*UCm_v;4%j^<H$DQ8jE&NBKh<AM|Xft7mN=E~M%Cj_doZnGo?`iVj!|XCR!w=1V5;o@ErDmsfR{sX%CH<{)jDEInw#;w{bx$%*J8X@NYJf<4v=EOA!0>_a^Zv+d5HhppNCpuns}Bm^T5+7JcNObU^s5gaBpP_WVQ3>q5aQ1ayo3Q1^*ok0RLN|x6vTYMU6`={DZJriYuy_-=_1Bm?LORKq;Wgio=Y%9;C=%113;DCQt+h`ZTt(O0+Gc!wbP4U1;Q9e7r+U0MCd{zKL(z$h3%))Kivo4A^#?xrin(4+||F)L_ekvk+g7uC1E`fz__D*<EfneNyj;q3RLZEJd`Pvt6`D)sGT12prvQ~oyu-=J7t4f~FobS#|xX4U#QcksdBk%eK8cvETd^boJLNz{3X*a=R{Eeyu<Z)01@aLu8vxjGgF|b!LH!R<e$WIuEMNq_EuhG)#N>53tUmU(Bi*Vt^JHeKfDr&fQuacYwe}Y#-vL~eJX;d%P`IlHlzu$(t=a}nTm<1x3DxoTI7oX`{6ubslOY|)RC()X(=1Fq<`0MAL`)?E)UGSGKJQK{<Hk+^fKZ8QSiDijpe7pdOFhclWNhl~}@B<Y<b6l;ya&!zDV4Q-y7h|`aCvlZHisFdiXp4y$Z&m@YI53~3JwdmhS`CyHEslK%tGGqXURCL+K*r~R4OHYnOWB~iiH=bo;X1p)uo<}k87hCKLL+qGY1uA2(N0P?^Td;EMo<Z}{6-$oAj!B(=7$dbeTHv+4e^G87`s5LaaHT0f-rYpg7A`pVC!s^O(3Euy;T^RXO%M9zomZjXDDMeMI|2-*~u2l|23fjXbx2eybtXA8%lZ3I{0p>$@;E|fje41#UCSnJ^neWE`UL$hqIuohV0bVjL?-@6uOe{8yga3u~0hh!YO-6%apzn(h7RBT?PgTjwbCr7t%yJEDN4EC(zb7!r`yTckyQ&K!zMc=k1yK>h=Xz*JH@j7I&4wBVZ%I;>($vi&g;D#Tt2#p2$>`EU3=}AEndAW!woKJKL<vJ!gj`e7GvQuwB;C;s=+mR2e5enhbR$S23)WkH=VmX&hM<xu}oA#n{m|fJcRe3lvr{*l?DsNT|}Nl$FV|k-6Do3Uj2Yjn0#g1IQcxyFcNjl?iUlm71R2)9@Nf62BRm>WMSek!cCr$i&D2C`tfWYgCm*sh#@r5_GX7s@MJH0I>ODRQW)6NgF1+9n{+T+2?!gDHs9tR`c=Sb2B@Az@_!|Y@1X$VfI@)dH_E>CnF`#T*u1<%14fPUtU-@FM@uD{TPJRrW6OxsQk9#P1<)P5)v4wg_0D6bt<6pup?|s*rzYVsEgv$Lt9cZU|#P5`D<H-kuqDx4sTYk>!YA-V{f>XsP#p!7s>6I)Ql`+f`6K{Kagncw$niH6p0rCObt{M5Lh>&!qUB5Mm+hb!BvP)lmA$A_eq{^;Rq_Ame{=N#Js8`i9s}K%}02&J+`{|7J31ht87HQQL@hh1nq86hQEI^V1xdEN<F98@+=1-SA7TWJD!7E9%yPa!FKW<Z6;kQ?~Q~*U&+%l^cp6{*KS3;&QRuD{9|^aZ!H0%tbJNY(t%Q0XQn@LDaf$!IF0v?V~9BMA*PUAV`9-)&yKBZa?ql1UIQ9A87!v`{Os?)yeJz@s(5IVLl>E^BE_lw4!o_3`b?;wW6<rzsxKbKPti><&cov_h|V)?SSH~$$mcqk)^7o>=nB8r8yeX?AXoxkTF?+o_9FQUnX*l@2o#>zn!c(VZo85MMrnB>W1fGgRR60l+USHYv4{6Hvner+kc-a57R!W3;g(+haMMAWOR!&*eYJ*;;r|^LCY|;RcK;0>qRSN#mLBVvgl4FO+OQu@Ofd=)%${?m5W0C`<+~`SW*+FX<6_QREZEb>hWUA_QNwO<Bjn9z4so!lOKz`Xz1^NSfVa0q@{2drCy9y~568(9v$6>$>~bC|hEJLjxu@V&>)ZtK1fh%E6VYd9_!N_-*-A2wZxBdzmv2iIt*W^(uO1rNX9;_jSIf+if*-!kYvO<wtaP&`5kWmG7FoP)n20oV$lzD(S3M}g0)dx_p@DkuhY-Ce53#{K+NsXk@@-oyE6Q2rGeYUZ#S<leCl2JLlMt%+E%mp|d~U+X>ifXv%>f=G0XzP|oOo=)Kg*T^4veS3W)!hN1T+>Zpn1Exl2XWhhddkCDgPeRww74TohGhciy=SND1eJbBkO<ZlhanbbXisvp)kpAwT(AfV(2=^Dl#v59Nvrcc%wdPEajDUADHz5a~xAJ+ktxqG{{*WotJD)nm32^;(BB@9;`$M33|R@YS-!#WSJ9AFdj-mP+d$*j5wlI0#yB1t^Nm3(9r8Qziy(=2HB1P71ao&=zvGfbDJubRM+TYC#sUh6k3oa@Z?ls7`A#3Fz{fy$^l66_NYj2OniJ|q3`c`Y_xIXDK&EQuOez)7Za^7_hzNw7^45keD2`sNgjT0;cQQZr)MqlC+j<6Z#rMADIgj%+KedZ-^p2x3=fD2Xq+7WyqcTkdTr_#?V#x2;IgP+Iy7k|n~Ku#jWe`iP7Sg6o`67!zH*uLx1o(<pCR<Z=YVo(>(EE>$RTT5f+*3_$7o^3Y{Zmd&wd=eMgF;aLpt{W(l8<xy`HIJlHsLzdLrgwii2yvJv&Re5zwaRngR>u9BH&~C{*6QB!E$Mx!Zd|6hXL`J!FiEY-kS#1#f`v$%c(&6v=)FSGeS=`w+=hH1_E`t8w_MWQqPwP})6STf=aVf9ng5Y|-&i)D^s?j^7QbxY@97Z=bpJA0Q70Mg<_>83j+=xw@gq*oFcK#+i${8w%{LEW%Y1BUfX>m^jj!)E0YI)>n$dGt%L0HihMdhtJs-jev`A7k3-cv2?C#poLjr;md)*Zd59EE0FQmSh#)_`V}0^okmk#tC5`eU7v2KmCAy!x6#MNDfZ~w!yST@<={%l;t-^9d03FR=WuZkf;dWwU*8+0bN1eUy@1pTsY|=5O6sS$2;pHkeq~mkPksJ!zzn|#?cuNl=ki|ApmN(n+;w~c-j?{9iHVHmN~M#x1s3Z@vgKEAq1^`RwnRwJ%N#)sFgb65e3ZEzgCQ`!g|uYb%d-$QBQE*4zC}AC5Hor;cSl#^kyA({r|*~ZFl#3KK0@&0643W3Ou~}yjBC2emAqk>SrSePK>oIp(w%J(lIRzyAca#E4P+I-bv8!eYCM2OB=Z76Znj}C>zuvykzd~0=I+`3K*8cg$QrhYx6`cRSYWtRFi{m+kDJP3$_{4nLu7uo)fRTBOW)VdVbWYtFF&#=DXIZPI7}2c{E>sIrIh(7>LA`<mv#D0sehY$_|XpJu^kI@o=hlGrRUSMO|nJn8H4}N5VWUF<)4^H5^dJ>jOh(M@S_Rsp1lwV>G+<vkE>^BM#5)P=KDQLrU`S~&_R-q$i5r+YZ;u4Lb04ai8!*nfYT}cLp?=CSFR*zy@lJSdyI+c5D>9nbPk;{Y$)@S8qBKlQbPs0=!&5!n3RQ}vXFkoe3HF)qTUFHps^^v4;up;KF1+6H9;(jbv5*ryQ`+9acZDrrImAgW6V%6{kb~A_oRCi>ot{S^cMT!7{8aki3?q$he7RvZH9v+%PHP%5_kOGKrn7&5H4zhgz%(fkzO9+cJjc0NC#jfm52b6r{QQiPqw;6jH_gD;1q>251m?}LyXcB&J%_&85?e@1k~QE91O4cswPfAfX~4{hY;0T$u4J?Q^UY^@tG3K{oZrwyc5yFqSz?X5^}dm+<v-PnkRy(?G>GH^M~2!(`{berk7gyCMez)|244paKOl@p3AFaiACAa%|9V76Ft)(WUCVyuF3eyK5R(pWMaf|9;8(Il;xcR|LKGFyQ2#**u1UhcJ^4cyTL$`2LNhHR|)9*@A+j32OAQ8h6HA?JmO-2Q^!8pdQ=2#ktv&miIy}wa&l#<DoqEVu>tFC6uUSAS6myK9G>Lqu)27nBJx+?;SyhUAHq)`dAdz?g}_KXot-J8AD+6ISPpuV!gy<-dE%S24|Cup8Y(=L3SC-(p_94*(@V_(JDI35c3hL0L%N`O*EC?mzF`ZHag*Xw5c1-4G}LfqYXg9Rlaea$<;tx4L~^@=!PHS|v<xV3r|`^p2*!sNMIlr^e=8iBo68X`cZ~S`oQJ-t-F&}4S7AFEv;zDo`F)f9%#LWpoo~<jPe9X&<=ZS^&nY2hex{V~g`-Nt29$Y}ZBNRdOe-Sb)9oQ0aK%I!z&seN>G3xWyXt6YWp-_L)l?rvz3hHfY8Pm{J`CRF(BJ^rb2gr8n+p-Gr$r<u?o&A5JnX;KOjT&P73hEC9>E(*q49dAgD-1JED2ISkv;N1?iXS>7u>rB9u9slIiU)BKkvu`6sn))o|?1Uz38>NxqWz452;_7=Uz#Y!}(!6)Jf>0a;<NBuqHt7=TEtDbro%>TvHmrOBzs%3iTKSd<8;)w31$`^9j~9cW@EnS6Bm7k-iDMIXK9M4$XvYo#P9an&Ct!F`RVdW*r@2;jfGGq|-EIhIrmo#CmbQ?!JKo1Q?JYqnUkRKMF+F6L+=`Jxg`c&%K}gbfOHcBcX-rB(b9r!Nyc<!YY!VF~}n9gIm%X;g?9~dXgW1d;CPQ*B@686$xoNU?D_2gBkI+el>-!1Qk>efjpv^k|8!quaJ*UVudETPCZ#4e&~i_tH&4Oka{*)E&@8rkT?+zinnJKq)_mPK+NxkY+dOArTG`0G6IcSR5LuLr;3mO`LsbNvsc<TY!G-wVP(`7v{~D?TI0@H>s*52iX^t%+fPG0TfIN@9r(<UEkzNW)m4U$YN-rxkQmfZvZjne5InMtTJQFWQ#^J*?FE$e?CPDTOCf1n(vJ?E=KL0v@pRDZ1$|cH(rKD-70fCJul`!GC@8As;NmSHq>a%f&;S~Cq5E0{%#9R*8}&U1V<b^;!WeF^{RST#?$Yo<mct0(CD}_Qd{6@=D<9Mw=gbG&{=q-!HGWaVx_Q^$`buDn``-9{a2Kl0L*%gH(byk^+4ddHXW{EYCI=2NZ2y1LA%+$P*z5EU!`7+x=KL`1(hFi}<q&n}iPbDX2uw;wEkk|?>e3x^BZjOuR$cINS>;9W<CQHf?~brMGSu1d$WXBx1%3G(tQMWu9n<j05Lz2*z~?zKd?!bS2lseknEh!n3{{CALkk~m8u;i8uUhKc_^ruFDYlb!9ESFkiIT#+#{}?HLa(Uxuw0@PaeDvm3+aW?17cvrQ1SD_u(y#sX^G9#S!*ra48~BYR;I8tlPY2+pu2^4BVe{-c-FWgMz0vow>@Uq=ikkMhAmuwE`5SIWsdk8%9)btuI6wY9e`CX&}6TCmI9=LV{uiLS*@X90U@z{ze)adh+w17pvr)X=S*ZEhj&V~Z*(Q1q4Us#0W_LovEN?MkT_JG5w@owiZ3?TYPYt})<$=rc=}e>hxAOBJ!Mn5G!ylss!l~quz4<c0gDDJOf5ebBgQJFs6c5miW)Pq9TL%BefN;~iggYqa&^E=&rMHU8%2g&$d(LJYi`<$1c>;k_XGm~M4tRHWH5FpL@8j)FH$S`>|G5L47B){rq)~hLb1}h4n&ytc?f~d)^P;saQ9G6@WfV&CwY+BSyYuNMxK{2P_NCk>OVdx_G`^pc2BSkDIrG-cx@8)BkjeFjK>f__Y;_vh^AE8wgx}q<joK*N-2n9Zd-AR@x>Wq5*6Y2$rE77pRPj4n%+$0h9c+f`WAX5i_C#?<!^AKM-aD)SoXmIHtB)Zga}G~Nwd>Fry%XSz&n0U*SfsXm^Aem<DQ2Sz<a2J%>>>yZ2c99+tBs$$QjP~3Raph_)JO*Ns_1@->`~U8kdx(gl2DpaoIKN&2Bk$zP&~JWg~Q0q7V^9W7ChEX^D^(1|*Nj;MSbtGZpC4O8l(DftZ~pl9g#CImnPCTux2K!50b?k%)mlZs0$_xD=hhS<!ECp#97UO|yoEyKI+9TuXuJAOD89HRSu)vCNG^kyQp))n_Ffcci8k-DB*gpi+DO4Qzcd15$$eY&s$>MeVi;r6!6_$kAoyn`re{aTzXuxQ#y7wp|_QFYT1`{Lc1{`H0So1H!w&2DB?_seF`+TUcrqq27zs=jozXn-!unVEsqRr_rA+l!KK?a)X8Xsd0M&7RCd<*K3L@O_X28Rf&uG5H%lrY6?p#!n2N_+j=W$@oI{ywQDC<Xh^iE40!cIMNVHg3C@u+2gAj6rAtNBM5^v0M4~ad2tdf}eDWfBBx=uPuxEB+baVBB_u@5r0C|!IM?U@bRwQ!YXOd|y`kTC8m*qkwq^jafiTGhOx91=^U}Ik?F7Q04{KK<f5UC(m2Jl1b6PBLo#NqR5aaC@m)!05jy!j$ImIv(0sG&pO3e)^b+By>jcM3W&=Y4L@3L+2HGWzXIlE4{YC5aE8IwUya3=$O=oOsDF2|D-tNVnN@)tQqF%H{E$#L4swb!`s8JYGNEJG@jx#@)|5(aU=q)`fviCcrAEL1b|8S1*leBtW;U?f3<l`1fb=K-B{Lh3kb)lpwdH!vQ`8pwqCGXE_ZL#9Ca=-T;;>v?tfPRSDu$dDniA^xj0(YVqXjmjvb1<NILcx>U|zq^GF~uU$N4YgUY|kl07uv8!TNcnPS_Ebl-m+R{cu7hy)}^3e$sWTvdAlf0YveBwmw?+@<{;@*&p=Bcb5fWN?uQP;NGAjA+d>R!FRfajwXR1OKfo@Wo~T4DDh+{t?$t9)3-?gz>M6F7-00OdClloH&`9w>T^zhbhapt%J{3#T0bCMjtck7F)n@q2f3sH7S4Hk0cYx<U}ll-_qWXJ{KvlM(|E{Q~g*16tj&7N5&nu&M#QVKT=Zirh`fz>V-Q^k*OXn|!^%6aCGx+R`i&>h@`vRM{?3HKYu1y`IWc6-Xc~5q2{I2}~x6PE!V~Ndl9)HbIp-@jw&g)CcYVoHVy3#^a$CpGm1w*~VkFK}s`NG58?vlf`a)77Ow^S%@C`Ej?F2NHIfmetQ!8D6)uXq^FBj7?sLk^kO?N8@?y7a<Vey%M{<+aJ9!q)$vsup_2rR6urc;AsD$5F5YD{zJwRkZ%Bi{!=jz6-GtS8ckqRT)A6}X@x<>)@hhCV|D1bRV>P-$Qv{b1aFGu4^d$O_I@Sp|sO6fT!%eM<*s|Hf{vC+^<Ur>eCrw^JWMoI8h~2L8n=`D|1a9h~;*cj5DNoA&>$6CKZ)a-RHXDneA6Z-`$`TfrJ)et^-*r~pAW(LGMl<D$EF(j9JVb|9OaOB}0HRV1+<D*$VuAuChbNJxOvA@Z6VLrp<A7z22@VtCYuA+><sFg^x_781pe*;~$DA<el8jnaW0$*-5m52eX!Z#0CD{Uz2Kkn#w~kpT*HkQp%GwkQ->OQMVbOLTW){)26$xegGmzURUU+GFjGFC@V4Wnv{xRB!iHJTt4;lNkyOT9}%V4w0(D=DrU*#e{WldekgW>!S#%Q$Ve9YMr);Z>WM0)b`J$PLJ)%FN6^xmQdw-o8X$Q<ScExFUDR+SekHOI)$+I$rdqiUp%i)d&{+*x2gtw<@C$G@Q%2jQi~*f94VW|z-jCi`G@%7fi@w55ECTMoG(go*h0>VE9QL-eB48v-jz*=G~c4!!(=rsF>vGgXn+fWQE@CtoPY%u8U9dEvF6R!xk2F2&)wtW5iiWUPaZ!nl2R9&qC3xO<OAh@(@_8kT&>ly+fKGg>C#eT5re!z{Z>jV*qNxso@OlF61Exo&;Wp-$@^>>6S_T7G+ZNDr67@oj%J*40}<MKBChJ<u)I!}>?|g!Peqz5%sp2T-2S%XN4(7)66moI;$7GO|<9$A%l0J6gXP$h3ponCR+~ye1;cLs{$!rkTaR0eFaV5QV}3p!0)}5Y`r`KC_xfqNF;ksKYCa|M;?E9GMLK4a^Q`Q1DUwFU3aSu$&J*HU+3$;N_#QL#s(|fc~*o&w_yP;m-*QMA4BievAR4O)Ku9V!~e))IW%6u8lH;j@wI{#&VSb>}5?x0pwy$lQpU~lJ>NH-dk_7H04=@74jRS5q)}QFZ(*D4efen<!7^zQhE!Fh+_<Pj_yJf+abST*MmFNfvdgX|LlUYJ<q2$V%1rIn}2-E^Wx|)my0x%1H6%`9BCmOf>k8yG2nGbAB(<pk!BV!BijoED+@LJstj8OHoHIlY|!Bb`e~x8nD009e=M;7=d3q_s_s$cla$h43G~jO)jlE+B_h6JceS$pX-{$tXNHP%?Pc54p}O|H@;|jPuCa6G((N!WUJ9MDY;Q&`{EW@_s6}NYV&1@$H<_@BaCVR=mr?+cyhgkdxiD)<h^<HP1zH^)gf<&Rv*w&5cz$4Y442l5KcU+M!~{}<hArMlZ8T!)M&_I^0uI|=AX8$S!XR3wqiUr-<S9DEhb*|GvXMusBcAZ%V<+{x7UQX=8jHi**txK8HyLpRMfkYrX@UVcX>4*+afX(NDyN5*t2_e85^@lmAemQi7K$a(vsP4mvgimdcA1^;juF*itphg{jl-|O>wK{o5hq>wzt$dI%A8eC4)GY~eZ9!~dF=tda29R(#cryb?L;oE$CEo)+S)a@Q_&b<?lpQGmU2B2{RKo73BAwM%6?&+wA;0sl3D?T!cLBBIJR0&AS!xf%&>|V_MIi%pF#Ie6W)xKLb)1XJXdZ(?2O$^f_mnlDcA?ll}DlR+3-&mgQAg{jT)8<1EfphFNJP%V98_{i<(H__rm`@{VQi<jSE%ZmX^(pH<;&-nwGpEMlnl!rwq{yGlpg~x`J)os7@nrlZxoUfp$seoH{&3h;yIBGFOzLGxk1<)VBC$HHCiwiU)s%Sn%~1-7&kMn9NoP!{N)_=(6SE;_NQ;_?}7hl>F23lbwh=0Q9s6S~f`F#*(8*m6VMGag<x&Mc*;#0>jiztiH*gMC@nik8uQzj#~IoQ_iTL68<FU$ZR<9#th5N06@PS2xnznO6ThyuRS*TPFfbT+~LD0?lLc_!GXQ@3x-o#4j;XYjE|kVE10h8#=fttY4J4a_NNPr_};5F5ysVV=p?)FFobWf=Ew6+zQ(VJ&7#qx@!}wl{td|S@^0(|6||F7hkceNfxCQs&N4_sTsAou6M;(30#iq?OY(MsIuWZ<$|+R>++R}yl@c(l^+AlVF!WzT1^5J1Z02#SDM|7iI_xI`h4+9X$J#F5--cI~{{_PWA;!gw^bow{NUVm4|A_LmKas3#^km%Lr4|Or0sjuzA-TPSPj{VA)%zn0Ufg%B63vpL^!y5SiUxfi{Ud^p-Hmu^^kF2D2tp|GuB`C?M2YuJ3z;Su#JqfyfoHqFpaF5BguPGGm>Py*JberilZI(Q>5Ge&Xo`*Xq7ikNZ3zOnT`2ee1k|n<B)+RYehCQ`PDl-xXmFV9ds!SA3SA_1L$kKh<K<L>&(hd^Rjz3jN!iHluLbyisLRTGM4FLvEE@EFj3&k{Y91<-T`%N$GD3-kkFD)KI`34Vg&K@qI(ldAZja_Qu(GUgQ*PnYqA=``TPQL0Wp<K4W-v(-tq3Ors=wxcgFctlyhWu~V-wPSXj|>p9kg}Pii?vx9dmIYj;+hwB|M68A_(3e=_K5V_~J5)v3povB?j(|X6c~)!rc}b7l)-;V~`<SmhlY|qbLjzs;|0}>y_Hq4(kmB7tax$0$n`X`9;`@GOw6GEwZ|Tx--!LnSb3R_G0=et;MDz;~Yz$G`YHW^+zp5fsGlRSu&d8m6OnAK_9!!L?4?!RbC)f3w9_|As{*0-9{$v_;{`F8;xH$5&EaEt`MM0caPPXxAGKy-R?X9Oqpu6u&seKDZm;46hUJ&Ks}Ys!em{qg+U2{TtK$-*H~P+hPwhtthsn_8ZX-FWpx@CQgaSQLw`KQ@Rw*XjtaU_p^J3=aOG6-9)Fq9RiF8iPa%tfZpBAWTu?F07Gc8Yad?0#48cwF^VkLn=7oI|5Q3~)Mi?HLX`-StF@Syy8|a_!1&T@CWVGaNG>%5N-;Gl6N~KyH1Wg@wqY_iX(Zq>!{TVHt#ZhcZp_|IHoJB-cB_E<4`-kJNWt$EkdN@>gxpKL=-(S4znj>%lCF=krI6}WDjVL#_&pWX3ljzrf4wFnJ)x*e^!oGaAh4dXwFP$WO#-ygKS1n5F&;-d|>8OnKDd-?<qNSz5NpU|eS^~)cC%D7j&OL|<G_j7vt4GPPP2{uvjH6|~kTNIvwGSdmZAycAY+H=`^?E=e?ku0o+C`ot2ojYd0=HwovA5`K9|!I8<L!DZKHpGt<g*!_BuQezeKf~(!F9YdLHW;11)TkGOx0rnGCdiDr~gMNrB#AJ)XpzPRo%bGfr2&2BC)VK5z1J<7j@E6Pvl{E6A~H2IDv(HK-czMTFx|D67Ia5*tfCQo%G{Xp=w8AT>{G&)4VN81E9H+cJU!vzwxM7qo^pn+nm)fm5N7B)Fpdx(DPGD86y?2qkg5dZF2zKq+;@xTg`3dxCs(D&FqQ<cYG~snX%6f`t(!zgCnbUDCNG%wyMC1R*_M}5Eny!2aE#J<26e(`H(W}H58yQO0&rKGlAZjnw+v^OG7`Pfa$F>4Ird6^5~T;{O^E6q9Xuo7D7)lLLxU!R2otKgzqlc1cl-=I318!5pDCEu`L3iD`TGeZMHVj)J<+g)}*FbgIlb@jV)9hjcQ3;obM!z-oAYDHz|!Gp)EM+##v-aH-E@}&YF6qs6Pd&V0HHrTt}VJqxKm=hn^s|-L2LPSfi-AOk2_{-XX;A?bye}h_mN(>=e8JwuS%9Aj_G6XyNR|Ix}^{0~|XS)=bY;dS=$@&#8k<7@q~eIEWY${Q*$wex0~e|7VXHjphyfc|pyZL1{m@ZeDql`xH=S`twyt;(lD4p${G8++V?XL=iGIC_~!jgverRn3qT<>9B5w)F$+;iVK%hfVs5V8QHOD@sK#VnE}E>UhqUt>e9F6*D+JQ@v6c%b8ttD_=_hfJlgj`$@hK|9WLM{bQp<v+*lU=XNnYOSgjjPr>*V2=xpEgkC`gvHs$@Is2sf1JpdDFuKa45QN0FWT<RM*!@A%CZPRbOteYgwX&FPI-@B5fa=BvX#RW%~S#m5ZkUPS7K`tdOrMZFJG8rqC64Xs6Jm*YQ_Gz7qn`ftuA$meDhDgIO6;!QYK2;ZpiU3IZ3TCFMA?j#*a@!+L4%x~Z_1iwIr>BGq6-!DHOhz=38b;kv(&mUK{6AB$SW3AeNNvpb*jV}o@1Fva9eJu#!>CtRUda>DkaO@%$BkgFjLEfgq|(Bn!~>lKK8Hdoj)W5ommo0sSV-uUpOxwIlIMqeMLf`ARST$qvVu<gs;N%7sf{uH%Ko>96lkr(Z&#jBLJNHbKK|IOng97TXv!PC<x~2y(EExqRYwxQLHjW#H(=3cvhhMhN)8<PoTY75D$T5LU#T;B<sD<h_KlMdM4S<iVM>%jY^Hq`Yl%=XI4V=E$R_9n>)^o-L}g?7kwoZh)%M)vIB8^FzHpX;0+wJF$J9g5bX;C{3QLb)+;AvnE+92dC4UaZvG*5T>P<P`^ylT3^tI`cPq@Gb-2`|QntbKPEsCW`pdMUiF};D0Tc#=nLH=pahQWyD7ubs3ETF3WWQR{1u?)j|x265%yqGnT`Fbb0a|G4h&ZCf7AONEcfj$Qi^n?5WhB}N1pR=W&+F@*=07w>g3_v3udDjNMOxF?(`L&<ubdU-bA@rbA?fv1v#T}RfMC-5?(X0kRmvjb7pxDJWAMV4VNpTHdTrle6AMziJ%iU&;1W924)an_g6lXvxdx)MF-jGIkl!ZG^&_a@g%WGuB<C^m15@zOlU?VrQ542L1iFwe_F||Exyf~XyhUED(9z#EQhxW@!KE1!{>e-#E?Z;Sn;{bRPcN-+}u<yB_d|n{L9+kiFEy6~hkU30<sQ1PX^$GGBJHfsP!l)P#@G6<C^}eG!w?6v7#KI%DK&%sthm)<snsZbbr%r9T1-kbzXhWB8GLZa(a5F5Gcqd25YasM;;zHB}_D_BRvNt!(QK;`YXy13wkNAER*{Xp<b!!Su_Ih|Wd)XYN6)ub{bbw3uEXJc&*c_tQS0r>JKM>wZfU*CE(aN!$gMx~eFd76rNDf@Dt|BI3-`4W)lJ6`J{^~HzjP1^u4Lx9><RnW~$jOucxv9CC@x8b&Yv(1eA{9xuJ-b`qnE{lp&y1d#faxuc5onXJ&~>=eubTIJ2+!se`6+nxQrb}P<?mJKW=-SF1e%}&ItSOE6E;g=lh5>1RocqMA4W9Kp73DaZpzC8^5{csyQ|Rvc(0<CaqVOv-&vg*T(yQfO5W+lPl%V3Lq<>~WMYIfEHe^D`XDP)h5HPC{II-o{v(bWaFH)*h$8iE`d}M(S1Q*fE@oR<u8L9g-YS^;Q&n)|7Q;y@A;l<s(%dsMkJtzA#_Isk6Il<E4`TQuU_!hJ*V0K2#rB+RTDvb8Ooy`G7UfmwEBKl>TDw_n{owl6U709%9<oE0{hZlS5wD9f@63*;p&aK5e&cF9H;OLG^S7}cUKD|?M4of!OID||R+>a?{%bkIAsPp2l6WQ3C!@$WH=A1G*H(7J#IHns@QUGD(AN-&Lx!!pr>hPvTuBgKvV0;T_yees^&-J87+XSFIx!BvFGVJ-f9zl<BPUynL*zV}A;BdRfOK7v(`K;oLzxXDK5)U|f7tX)HFg0B1s-cvnO+*uC#nMi{zSom=b{8RoilDDPhRl<EA#*+9+IX`G8VMip*u;Kg&awn46;Tpa*wu;NFhQP5SQk%!l=nj8GA=%he5GuBmIo~J1+|O59cpXcWw+f6piOl#%tX@o_Ag(`?(v!@Ca4=;p#{GaKaB6IH`IpbXPmpZjsfX2aJCx#(KXqm5js9tb%zn(=~#qHnnasn;Z-N-)Lx1Xe|4~1XV!~R8*26->MJZFNI%IHnCIjf`7(ZtP5hUg1h0J`^`6&uUfdgM%x_|4r*u5k|K*Y#i-I!2xs8IkrW<zn7x4X->;6HZG*~V3Rv#6xRN*5^Mba@8tYv7dgITcS#H-3R3t0)IT#gSbsHk>nMl&%<XXl&>5(`rSeZ=IpqXDS?E#_#@#}alb_$?0WtyaA9l!?fp0)!A5O{+tSl3;H{B<GByLxLKKHfWdf#>iSF_Lg==Jn+LX>AZ?2TvNPfh79^sct-MjQWrx7lf_12*V$KaL-U9KlqEp4!z8{pCxq9@vR;NNv+BWCfqd%XH>(Je(Ghw)Jc`=jQR2kaCC=87)XMKk-aWTYo_6ksGMF-6JdDM06WyKGH)3G)9oqG9i8*xw-}?{H-2yy<|pQrmEigH#j7o6hE>^IcijX@bcUy@g)u{zFZ8^2=gHQD>DJxClo~8^$oplue-}58A$I$X53J&WlEt5O{vCMUN2@HHE>`oqcmxl^>LaRek>h*iH2LY7?-t-=t)g&$Nk{pacgC^cA1&@FIAFwP=WBb!q~KvIP=>Hp{l~&#aO`$cJvlIA4*sNrw4mpl2)0tE=i|)Y;c0EWa}zGZrM<>oFj!7VD(ATZT|=V5)@s|)?mf?fb0eVthkNaF(UM8=D56eCt;c}kq8Aqz)uHs%sc>nS&+-F@)C}sM$Cf+}L}S(uIb*-3-94}gb5?6tA$H|8p=h#h(*OiTRZ1HUN*D1xNDTl>frP%dr~q+SR?Xjoxy+MD0YN7>pQ9PwpF2IO*`Y?Oc|<LApw$WN(kWJR7fzSP!O()X%s(&9S+7kT4k!PeoWKNhR!nNB=yD;^5ilVWB2ms85;!;}p4`)gR`(1*vVBc^CmwMfpj6$yy$Tp8@kS<~aPtik%?U0i!)aYWH5)M9#|#<N<c>e43D8pi>(WNudQg(TPml>SEnCWU1PT@U)@0m$rP)NX#o@rS0hN-|F1o7(=NYv%W&7Xc>Dn4527*l)QBKqsyZQ`ialba%x(=_~Y;`uT9<5xi#q4k>{#_4D=7WSeYWo+40#Q$O!Y|W#X>WQGgo;Qy_SopTPv(HSfk*bRd&g7Lx0A~7g(6Y1`4|tcapUV$vI!baVILAH%Ry{u=r>uZl}6D(1&RLZnQnTif$UI9sd{IJ&VuzEE&*`WRmIBnMT^P$CMboP<~D)WbyXgf0w1#3+$;-YxTkbYK+$s+D~3RqZXbTUa1w9eXn+ftff#byUimBd5u5lnB9z8t2y7B?!z0x|RDiqH^FC<#_?g=Nh;3yc<UMS))b}BwbR&0WIRMNo_#X?w_7{Z__6;hGgcMJ#c*%`Kx1ab;Hn+3E-Dd2EZHjVl4V;`BE)8JY49m8EW@<8+Plpxq0bO^~L!J7?F7{T1vyRVj0>hS1_{%&(?lcP_S37bVYOTZ~E-QRlyGbcQ*k7fMQl=?Wb&E~|3f+CRlC)~4#L8a&6Vp6*b6HH-DuW^Do0lU`SVYwU)-0y1vo?%4ubXDIleB}?QF~R)=5-v;s7Da~#yR3?(L61Tx86OOTsZ4+&#xcyb_EszsNu)XC|5a6cN1G8T22mF`&|plQW=-IeZ$U51(x2AffJi}S<N4aAcdv2{>MVNe$S1SmBvY1qS<%$hVJ(^XaP-lXAb&ja<9IO98BE&Pu6uktQa%_lWdH&5Jn?H9kFd#zdV1MNuh&tC3tFAgmI@^G$Cs3IA5?)CPwRT)QQpb<URdr(oi}eI6cBWEc0pb-jeoou2Om&<J=EbDSzBtBNX#hBjciUJ#VgSy`Ai6Kqpf=n!S~L>eY_d#zR^6j2zEGKU}^-!Xm0e-;Lw{l3teKCxq_~3_Ip;-Q&JLP5Y7Dd_ED5ALit{4mj_7#n>k)^@qj4SkBDy;&#9Ri0a*<zb%hqW~BJ{V-{e-5?RvQVKwR%B(g<AH5+57Wd-o-JPA69ymKMktCF8Yca4%s1+XQSgnH}&5v$-sXUemfyVz4>zIwU9nkfw15|g2{tC)@B$&z3st`^D!_mj*dl|45N3^95dQF)4sbqQfyXFd?-A&Dj0xS7Jj7;*#W3T`EDz;tT_RN|U+ZmrxH8)>Q?FZC+BLfq)TiKjNQ)C(+UNPc0qw35y<)so>2e`4kx$xO2e#4PYKu)m<jM;r*5WoeI`wWJwo#3jJ}^uU@u;1X;MMfFR~rW9n{L>km*aXE7RaGpsQ6D<>}qi++&HeC05mQ>42j~BJtGob3Tko<VVvv}u5M+@qq6dNc=MI~F1hgPW;L0Jm8h;t3M`)zXXj1iIOXsG*V`V@;y6Ir$fDRb87Z>A7RI$*a%U4Z_`lbGBvjV`X1O{*DRf*yMvBA#{jhxzcYW+SAW4==OWx+S(Wh<XPH)4YjhYQ_nJ%%sR=MrjUYv{Cau6y;}RRo)<AsWX^Lm`IR}V9?ncGfn|I`byY4%I~~3h|@b+^<DRj`KU8}`m@Z_+!oK!#mvj|`{JVP6Lp^+y)MV`5-mALw=BGd>@><A+A_vg<+-=R%xerMQzSwZ%lF^(kUJV=>LZAc=I?jVS$C<GvsE<E$5~|-Ftk3<*$f@%S-KyacN1D_@_E_!6Hwx*Hg2#YdDn#gicO7Mq4kXMJ;p>y0IvAjZz_hwc2Q|GiPS}UDtz2Ou_)Yq8~2XJhaM`VGDU$BWlSg5na@aPr4a@^8iY)LrAt7dAfoyql-k_RVjPYGU=c<TnUs^9$c|+TO=O9kgoK5WM@y{Nr`BC<{6~%^2~I6x65KCo^JAF~n;U*B6f)h!t(uE-)y-AJO(`dxC{@N<Q;R2%nb&MgQz&>h8c%h{=>Mvc&Q5ngj8NgD2smL9AJ|Q^Q@M&J@cIyE{s5Y?5o;Y@YKhqQsOzc5S7xAhD-6=3*6o50qgY+T^sZ-k=E%l9Gg#*d(VEfD$#Nw1Bc_#U9XxfqJ&Wm@?kyQY_CZdLv$+rHXZZa4bHK2WstuUK)foz13l|y0vG^3hnOwKklLR=CfoJhit9?&WHiuy<^QCD>Ls>&(Jh(Vg&th<qn2zVJ%Ttk>LYcuUlrLRElI28PJVBocRig3zcpw$KHQrWvRu*tN_a=Tq<ci|jS-hR>&@l9m#4I7l#vRU@Lij^RXfmwIkg_f2>Kq)*H#MWKRB9r^(|fkrDA=_CkY%X<_AM}D0~bONk3Bl(%m|WC%HDzP7}i7v<p78e8UfGbl<BSNE5Gs3TD6#4ro3M<t%v1v%ji>U%Iad=KoiW9+y8<pt_QuhjLI#Hez?QxfN@0W0}(Du)GeaWADsWy4hLJNXJq9sZ&p<u+Bnez)iQ_XEBc*mmpRHb8iQm|1wbW8ss@-4qLp)_<J1#NxBW6qW4(<7F~rEZwmOg!jz^J^=p|@_e|}_u%qpif;Jt&ETK9LSF$uDo{3$wrock|ATawsKX27rx=p@UdhvDB%u0RB`HzfB@MaUgF)u9;h55N|%)&@i2&d*g!f(|sAm8b{v7nYH?)>^o-792c0>rhMUkH4EDFO6jw5R(UVol66|t9aO<DdTRU3Y3k1f{dBaQc=V6!-vDHVb$4Aw;_sVDfYtAWCDoO&Ty`c3-Ie`DgJbY`JsCdrD#Y+)P8}*Wf>zka75Z-EPsiRJHXHtShT$xgo({sgO;}HDW{eLreoZ<v)w>SZRtpisl!@Zc9it#LSbAN5QGNoV);TAY+PdcjJgaOwoIGq$GWV*P(88dWdw(0<KNx)@^$TqLz{nM18UWWZvhvY0y{k0<o0MQI#<B(+T-jq6AcT?0;`iRx<MbkBv_TB)#E?CYa{?nvaDObzBT4k)AcLs;uc)4wJ5$&J4amTxVHV(v6twX{@h+f@;c}(kd%IsJx8@K#UMpSrGq#o|8L!OiIYV70s7`ZLFyV;FH!v=mTjUILar-xB;pH23H09Cdd(pb5*6Pvf2dsdh)Ss7*G}Po!%Fv^EGS%F_rVv@jlFuymd(ro;4?nt#Ly0`EdyH2c@om<Ifg0bls`k*fbUHWHlUPM3jFH1XJF4m*MpoTQgBF<Y$YO2@-UPSFL^Cp@h6e2Qp&1EB+lJ~`{#9bA?CW1gs_}teoa8qqQVqTlz899NT-1OxZOE@_L^;?2v-!7fc-WmrHPTakLvP7QCj6I7LCMgl=5Qjs#aw5iAIc(GzP`1Lh9ek(ti&;<fa}j5Wlj5F#@~if@`-jzxbWFX)VuG0NW9lVlRiy1*?G*%yTG1*-hH<K{|4vZQ?0g@XQsiK{I!f=&^)H${0!cv5AiXShG2oc27Ij7$)eP1`;5c@IcuEj0G8`ICY5SN1`DpVmxi*kIGnhS(G~<;+Q^fCkD)AZ|FE;dTwgJWKk6YKho<9sR|5C8KS&<QK8mCks4jfKf@Q_c9zWWRRp-8Oyq8v@2;mcerX&C-_Dn-LS^Q^OTqmZ`Es@RB*=^rIx#dHh7qM2;n_w8^9A^X@r`@(-xYh*^1?n`rpnV1ReR*2fP0|HG0H%Fr(c?RCwVUyI=*%FE<A*o2E|^7jHxn2=qC%4wFr2~p}oo&>7G5Ni7?hU&V7m#?9A{TA$7a#WKUEOisLDzmM6hT0VnuI9vIeGkA-;%@53IKddPNnRU!<H^-<Cm8d&D76&)H+tx6-&b6~O=ktA-8j20p=#xId)=}KZaV5g!D%!JAY0>VhR(F3UDxWzg_y+lhOH1(%v3b)3e=$k+i>7+Oohku?ToFhbk+cr%EaU}@7D31Zh3^9z*e-XKMIFIr=!W!K<$b?cB%cAeSdc|96{`S>@37bFFH;`zZ|E&QbF0#w;l!E&9B*Z2$)2FcKD;C)hh4jmP7ii>eK-RQntf{-vE@A3Y`wF?$J9qWlsFfnUee0%6vpt^9`DL!WeGHv$Vvcd$*0CO_^&s^>h4flr&3p0&5imo^oN@R4_5g#=x2>NI5)b`~c@|OL*~$ka-vH;)J*3CRD7QI?13={1`}LCJliLQbnyNgDbauZbhvdJQzK3i9RAa-UjUPa$lOaFj-AVI^Dq-U`i2G3a_F*Ke`HH8Ea5G*$)xcsf-g$C-!4gtlX=RnCD7RU6I>s5!d0r=b{8sygGh1%7)aweyN1fXn`0ePj*#%cO^B~a)FYKR!OmW`EoK(|o0OSD?7cZdL;E<h7eE4Nqg@^-L>IH|r#G@WIlj68@7zT+#ix5!A+54urv#JXUh$_v;x+Ni(81NVF$fp;#5ebcSF*y@GV*;hMmc@}*Zk90@<2NWJW>Np(ke5^VfI`NkSWUA+bt7~DDi`lcL-=*a3F&dCVyNuu<pl&kc^9icR1UHFQQ45rA^-6a;aX@Z^jmL@sb<leKTC9Lf0C<O?_oiMs>|6^)xA=g89^97;O#_>mMVFhC&F@5-r$eu#pX_(<|5G~HoZcZads!J*1N7i$EK;A<s?m8)M=qxLu~ln5fkBX*W+^E|6K^^wp$os@o$Lz0lJBXNP*(hn7l(f*9=d@=nPJ`eAsM35h!4L(LkV6=!4Q4eP{Yfq8My33Im=>uo^+xp@uTTsf!>~jMcM%vnD?@YNz^}n-7t6WipL;!!(SsNdC&8#sWvJ!)H*gokUlVrPq{C<R3Ff22NqAXT^%Fd%QbADQOvN<WXF(mWR6mO<jm7)+I!7h%$o(y&6^!A9?(EPjv}(%}o72c_Ui?=pkZ0mM9ID-$6%L4WTrp0dZjZVkW9gm^DV}yv@neXVJ*$M1)=odQu6C3#i2tFm)*`Ur{DSX@&2-D3|)ob-9d2Jok}3{4I$>fmAf)!@?1FIX8CXc)4YJpkgKMKzl%}#}8AuFRsiJH%1q+z9J9HzK<)AWFePkQ__QgXp~nT<a&BW?z^69y*>)u4Y42pir9H=wlm>30}TIFfRqO2-*wMMd7EX<e86xKF-gO_dB%Pm&73Cghn-rvy#V)yH{HeT??}P2Hp(N_;n^;d(7?_K5o&aCWY8=$*Nqm(E{I}g7)%m27%ohISDVaL0~kPgN_`|`AOo;Dyl>f)%Vnd%8oSY|%*~^jDaSaT<FX-v1Z_h!^1Gpi9}N4=D<dWfLgGTq@mMEC^eLu6ocw%PqY7IN;tJ5w-fTQouU?KjD~8ROBc{3~jnmy@>N+@-C2k+ndSg8#QF9n%>-|JREJ-PT%umw>{E%32oe{hes|N)D-xc{o7)(!+yoU^0NW7Vw&ZGVtcKkIk`ut}Y=S)(Vyxvrr;la&;+`^tcug%0mdB?sfPnBAc-aa8&srsRET=fsS&I1xj>V-$_4j%rsT_(q0P@7O8-2mr7n5Xf~8sqjRJ#s~&y8wxJW@#YdTkC195@p#VRpyy?+RGTWzm?-Z?BLxYI?+WVA*|Z$vNZ&7fbtcVl4Ub7F6fv2J-;fxyMW<mORmkS<r-k6P;iqPhDcdXV7L)p%|ugxz{uFwQ(|z09~mFQX#YFoouE&N1E(!Uq+3H(J~caQ2caQkH3qzmutv5U1On@T({z01iI_s^v!h4D+~zxHoc97RL+D5w=2uG90sHnp2~wUz6}6pOd}P?n(dE~GYt`V@%s^K_0!CmcpXy7;$Ps&-l%SiN9XD3|c2jL?&m`JM{q97TU7nUS@HV_-Yo2Vu)Z;gI9AhcRtI)H{sCKDkYoHFgVtfLEuDy}VJ-15y=Y?hK8?Dq#Rr2!oc84nLn$zgJM=<4a>nkz^_`HX!xq7S##sv+mcz{pP;FD(uU(>J(?u_;Bq);Ng8h1&<ft=D2U60lcz<`=Ex_jP%tQ{gHc0vI@t#xJ0`7Az3k5|c2pG+#;B`iGK49P3ny}fshDv5F!>$2N{&*SnK1{x0ya*uHE5#C}N#w=mgdMr*|mZ*lZ00EliJRZ<zV77?z{L9j7d1sLNWX5p$K48>{cs*c;Eh6fVsO}|C0l8XfRVoce?Y8VOpjJ34dB8tvM`(z-CS{;kAHq3u*~kL!Fg;_14Z&mNBLq!iKk5O$$A<(_jAkvmG(iWpa4^9jL(F@0-Wh`p632eKdDO};g_*>hDX<%M&#u5w$gXw_=QtMD+McDXV#@KO0Z%^FA-$DSLi7c(02K7DCSV@|F#OJ63-Ix*@#E27DIcs9|1dzpZy>!zCoD%i0`+Gh{?2@F44wf2iTshX91@-;iOLLdDKs#1IJN#~LHDV0%QE3_Nk@;>?F~YODfQ0=;n*b<E`|vyTQI_dW=yujVk+~Vvn{iXHu9Q{hdF#$;XQ*5U|`O}0J##+jG91bL>Mc+G8@STFLwDOQ>k)Ugyt$$PE{5uM?KF*d{C|8M`h1><n=Wcll&09hFbvntHD4+hHT8@5Q~zYP@~umP+=(>>|lT3LSXFC`(lrAGk%q$6K8H=W6ssWA4lJ*a?EEcLQ`AM0Da<0HHl2~dp8^fU-f34Q_je@0rAY_;t9w9a2wH@?2dpDxI8hult*P&v6A2=b70+SD+33(dCApzmsmWl{zk^>(Y>%%3u?p8q0A2+-w^7ja_M@=i<j>g$*sQ{o35Lk$3hPT`ZbQ=&84m%UVLMJT^)EGhBY=;J*D}Onh-{Q{LDPq?u_A916)H3p$?j$V}5bFk-p&!b#dBrYvw*JXendC`&1sv3>gJs+++gP1L7)~oHPzN%=dUukFS^ZTz+utI8!vbCDX4|fICk~zg8_{1kkJo=>L5zO}I0a!6xCb1X!T)auA9E7q8cS=9oH<y)#lfeU+rNV^rKU3sJ?yFXc>@7-xf}6Hng61c<dff=!Vpk}`bA&k&bRU^gV=OCwHLL``&&T#hY4@B5e#Eb{aQbHN*oY^n;89wN^de2nb{Uu}hrjy%G^idD=)8P^^EeTu!1?ZByKDjalOG^y_h`DPBw72&})#rl+STZY<C0*RuOcarO9#$<$vP-H@suD(ID`PI4^sj@s1f(LB!XF5@Ub=vZ#XiKSCCrwjvo!U43%Ni`$LXDo}6C-{dBa@z`QI`BcWrNyKk6ksgoUxHMH)BY<z>m(~;MhP5P7?oh5Su9w;(PA!gR9H&S}<-d#1#^Dk~0?P?!ae-FeV8kVA$p`E!IjNyN|tJ20}vtkiyw2wy#nCXrOg*1j$wGkY%J0^_h6x{0_KMn`SLxAe_>%6fw-^74po?JYe#V;@;?>n1(QBWx>Bucpx_f;C_*R(wT@Cl<AK#cI!F8q!y#X1NeO)JrVp*B$B-VCHoZVdcsqPC{&_-u^M5#AI!98>4p+0UdO#w;@o4?I=>t|?-E*v^08mMZ@aqH1tm_rNF~xBV=}lihfGn=<Zfh*drNl^4PZq$=g{bV<!F$&{oqN1x6$}&T8GYYM>+}pD3`Mwlm3rt<#Be=bISx%BWX&MV-#x13qllt<D>)?dRc3DgRC>x<GAXRh&tOBJn7@YgjD<_Z>5X_^`FEsPY}3;aKzF(sQ?wCCQ|TBIlfemOB`b*N_;ef1TZ5N?VADTYPGO|dl$Xpmiu^-@lQ50hVzv#<!sa@pXD{y5Tk&+9Bp#m_86AqUyNK=sj%>xHP<l_!-D<~-T0qRlb}8C<Pz>9-y<u{FAAlmFOvtK?xY113xKoV8A*CRHH1cV3k~F55)?5;&@N1zb}MKqEA+D~V`KAh(**aO>zDo9a26!q)%0#3{6IqvGkH40Oa${WZ_S>+=bnW7#O>W>fad35xzW~g&~DS3g}%lU^5WmSK_w1OwkFI8CZCRd0A%Darx^(R@upMhp`wM#oGYQXy^#w&xO}QZ{-Q%0o~kgMSR(&*DIy-&QC`Xk1cw>6J%T1(b|l$rE7BJG7_Fu8$>Z<uY+q~m6!T~l`k4fu_sz4$v6(u;Dly*(Fy;{ei)ja3U!xUqqv4k1?AVeVuHbhYf|^m<F=))`{FDF;wezB{5QMYLDmP5ZXx06iU`(VS?M9sb<lZX5kY@~h)79Hc*Eb@I`(%iTh32O^+y?8IHR9gyFw+80pqF46wulnc2N0u(08%^9bH|=)kk3kxE9R-hq}E$i{?E+&!h<2(Itnl)UpKbVy4PJ40zKcBo9ySyE1ifn)}itzHf>}VQoQNMUh-lJQNvHkFeZz=?NkMve4DqznTXLV`1dhrNr=VZU(lbY%L)edzsr7L?ls2~9_4{SDQ_S+4dNvY>lqvvBtqmdeq_-z{@-2D2T2HyPRVO$+}P^FONB|y__xP`U=}IElC8|-{&hOqrDUOxkZ+s<D-Fch@Kr;u8K5w0)O$kx(86Y{o3BeG(?0+<K*y5rJG|&K{+gN4%7H>8_Ii0MiO21NAfNcmQ9q-Uj}35Zo=GYF7U8%DDjE^&TFxO_iGI<@r`iP~qDv8c<Iz@=b&sGNsK?$hnvC?4kk6l79Zr{`m@p|jJ__<0HL%*2RHf`V`2l)HyU?E8dVhPZ_&mHhHmxOGkW$qAUtB6I0-p+%k>(o)$TQ9XIwF!e(woKPg4#Ho`-NfT#LyxGnFg{JXV+u{p?OaP$06jJyYBs3kR4GC&~1%gK-bHqH!dBL!9iA~fos0&DXRoO7Z5>~uN%zvmvRk~-s0-`;mU2AvZ9D()aW~}ksu#i&N-2TV4GSgE=JPj$$Yl`I%~nv!@{D9A@l>IDRe?Yfb1!kL~im50c231>2W9Jsah6M;vHNwi?OASXmEJ)Sm@s8PYD*L<LR>5%zfh`D)qB(O=xd0i3uIFyxL7jqU4ajZ(@fgjagbgzCZ?(SDbK@G^hEM0@Nw|6>3PqiE0ftf<v*(@A@K~@_c-8a0RytG`Qc`aR6<(CEfO6=OW(|>3O){6GDQ%u_se@j27bLAJ@`3O1aPx#Kx4Jl7hk%x_NB(*x2Ei;>b?#n1ZV<)W+DQsRpJDV~Wr*$G}pgyf{{J&Tj==$0d?6#9S_e8%PWB0;qC_fh)1F-Nc2EWpiP3F&$kidbhWsi8ZZ!8p`Gw$-j^4@&yR?GrqKhYnwZXUDG_1Z^xckQETbrPYZ2CZD01VdlX2G)sl`dl%nG(xOg3gWe+NMu$9-2`f@sGV>!4J;81yms8<O$xiNLe9UwPFX|2#m7*&*?MViuKCfFC7*RzZbP<gkv`u|Q8fT$|ZFbn4#u5t$v<*$m%woQe2Cxw`a*D@3#!krl0DGot!LFlh})!#XuXM%>qW^CCjxT3ns9$t<o<6eMrQX6n>SXx-K(G<Oaf(@4#iz1fNo1ScD&mrd<+WYZPj;@uKFS!Mc1!{hE<$;)F60O9d^MQA!`?HB3<l!b8yf3>NcO^kH3(k<*CHRR@0+250y9>uyruU^?F{n-EoAj6kT~L)We@cO&8wFypGAii!ZM4C)S}-)Zh~7ZXU76iLqb{)#Ib#`cV&(wxiF-Zu^3-*UHa8W;5G3%O_SLB!e6nPt<5nVAa5(;pH3g3cDj7mFqhdamFXs$tpqzZ6aWq@Pp2{v?1f^i}l`u9G^csZ}O11TNbEcwgw_oMAdU8QVk_rJ?o=pa9cSTZtE08N&=jCYnVoS0T3x6zhfec|$|JIkjVf~Wg$nhZ-@<yYYE6Scyv-^vZ!W{cK_=7J~TX45ZJ_uX|JZGz5Bd<ePMiOeq8BOo;^~w%bDlXVk0}i~n5DF}vo}QzK21SC`s7^kcgnWWODN_d*2TN=27z^Wec0m~uk=$2!wtX+-=hv(Ft2UrUq%9w`%~oREp)R<GCfghrzCxXATnAH(tCOk4b(7BQze-&D5LYDzK?ts0WZ<e30<PYV2yT&OeYe@#gR#VP^6=RP0i|rqL*`zcSsvUjNjH1Q?k8QQ1?v7XQ<rHV-(we4tEE!G$qCvK)@$3ogA+g@MIrUvzY0Rb?OWg=N!RQ*8b-~2e!97Z6TS*rmAF}`jCgTWvULwZ!QOj_^6@Oo!Kk<Q>|PZ}FQL)!^`<k;5d`l8NFj8fN?H`@n7la7^A1$EoLXOaI^u$&-!N8U0&IuJcl5|$dt0((*ZQ3Qf{4ZZ0XX9LZej}MY_Nd(4KXET*s&I3mkj6<vQeEO76NbO0NVV#CJ;>dzjqZVG2-RzfwxNe1(04Vc22#49&o<;SJlv<0g?iYO#gE}j=8Ti{j?MRD(2w_s2($H(6N->dL?Df5As?!ZRrV$wH(^&)v!VTofyHc__dVt%#bYR>+(N9V<(k7WN_A8|B2fRSU;CJ4`SW>yMFWYr9`*)*Dk)QiCZH}m1=`ShXY1d)6VV;S(T<`nuatOznAIG`TDj95nu=;g9oM(_E5}luc{P}M;E(r(%LfB!*Dj%d7?z@?r8~d=;)s+I`PuN8DV;$S-A>8U;0fU9^95a`smr<1lNw*l+h1Qr{L0rR>qjl*P&OQ*3?A0GO-ck_2x3-vcF3DNwELW0bT8!47mwSO8|BoMH^5rNFI=nKzwTt2TfI7-9i}IjD73Y8&_4;5IO)j05<@hm%2?|s?q7{9vzNf@7~oo%oE<`)!OMk95-4TX&9cJp8c{k9dvg*vHp?=#7I$n6?!f2E8Swa2spRjhR|u%dfseH7v1$jiU=G_e&hp<MO3vO$RUSAd5W#2pWxknqhyOt#Z5KZZL_kfO4e_ND!*r?(pjzlsf;!2haAvKc7>{T)cRj)%l4F~u|#I%kyq*NS9L^nW@l{{vezN>kf^pxM>ahS1OpWk#loWDFaiV=2<VCpWCB3|s8E!IiG|fXUP%&y1Oi~81Qd`00|bKugUp6aYi4F<%>G5Kq(oD_`ez%GOdhuE$WGB}XoFm=a_w%C(lQ1TIRXU2Q4phXk`ZDMIz4at(!P=;fatdWzmx(XA(zY2-k%bDd4bffT+SidaVWvCH|=FMRBLd1&bxPdtA(2;Q)*f(O=+w(dU8v?s=<Vx6Vr={%y_60^fb^VH^9xdqLW_q-K^OJQB$MB9fINs3rxpi0Y?{lvjm;Mr@L=)6}RqrSJe5Gop;Ex%}4aElo|>?_YB@*n{dx3o`}J3C+H_<p^seebvsO~%pGc4t6hfIf45=;{``P7>)iN3G2v+{_)&vBorsyb(h^I&QV{PRCN6h+xXYz-vf#EP#Cl)U-9dp}_$ibHlQxj=P^C5^lO%zVadW0cKmu??rS_pZNKeJRg<Sa@cUSpw%<W*gdIU3x;3iW#I1a6F^o)eo_dkUGbL521p@)(X;Vk^F&k;f@44!xDH5^2**iGNW!rSC)Q`vn7A@Se4z-Nu!=uBudj%B}YHG6k=xd^?L1%vPN8_J?O7wyZ;=fE>JRJIDVW51@}@4(N&lddZOv>}fn*p8lk*W%lsT&r5qieprTj_XUUx{HxW4>O~*-WYbmPXlvdR+(TCB8w{Lx;!_ww6--CX1j7v1z9h;YF%d=Wpqy!x>vJqCE|;L!B-dxFM_I70Lsd_ys^=zp|rO^9(sPG8vw_gpFu(+0|OSMLYP;C;1D^udK8MaJKF`rl|*LqQn-IPof%*&4(IixIu8(@l`3(0X2p+0h?z&1p6=KY9oI<}p8-<2fwD$}YhQBTU*eZpw%amGc5Q1){X{AiA^WFx)%F1@58EZDlIcqh10=cggeUbyl96c%y7dB6IND0(qLenR)%7zsg5|HnR6np$eavoyhWyyfwksZF#x^ESch)w!t7xLVjqp>k37YtO7Ybp5!VO;k-Zt)u*&Y!IH~|rXesz@t6%cl+8*~uQNqku_I5<flS3=63d(*o}^<xI&!hzIBUJLm%E2gj_nV^z>qgN-aMSKu$v;I-)aS4F{Y3RrNs8yf>p&SiM51^#E(o6851lox=_ktz%y6T&~C~7<x5&Xwmj?-|$9FN221004PG@2DwUvoC!mP2V$w@mt&C8o;bi~y1xbiMDqHPD&IGFms$uqkUIl2b4id~UaJWxqc683TyE{NzbBeq-3%3{|QZ&)O&0x33dAZ_w0h6t-<AmVLK51g5uMECs%8fLuhDt=Lr+$|$@h0xr;oO$rp#1kZV~jm2lWSO!@r6Mtx)=dO@80}B^OQ$GEeor&L!STM;#lcm8w9;}|15GQOQ3)T!umz%ADyft?Is~xrcCWwQ|jPy+|uZE)+%+IAX;R(=k-J0TO$N8Q%WI!JvuvFnrhA86HH8yTnnSre)44^Wyeqe^BBrNe>34<7f^QjumXffX3qq9i0^f^f=TQD27uG#WJgLn~Wk0~psekXncAdLxrl0ZLjGsAZlv4WSuWubTjG7R(T$oHowObp1fz{4H+CbTf1*T|P;jznH_cy0yRSIC}qYi*KYgXu<aOzGUGlx$+Ea}#z?@3L@v@~V3r8t%i1>Tf*BrUBuRX?q<dXg{qGH*VSJ(@t!{?hU+6k6fXJvSyf$_cr+nkkkdQPseF0V!A$;`6NmrGY1GNBf<`hCKF7J45GTCtwx-rPzvWXp^`E+Mn`hAKED9^s@yblmpVs{U&QQ6Rwm4>cwjb54-R=lu6^^$&e}!x#6b?W19w3sk)58yznX6aw3kZt?#8x9l#=A1D(-#m)dg0fIJSBYe-!zo_AA9U6B5AT7+`r}BO)F&4{50T6GY}<q6(kJ9Qf!=58o=KYi+rd9HZD-OWIXlomYQ<@Zk%1o?WXJp}~hSUb8E}zf!sG`a^mZvZ!`MpP-P9YWg>zR|!!YNx>KCFQy`)rI2X@JtFl4(rY|Lmc0Uo_EqM`0D`eeMJj&7>N{ym#bXV4Epb0(nM&onGe>@8s)Pzk*bCg5nILsxHzBcqOI@dH;!vUVNQ*?CEGx7#?J&1r(;I=ig)8Hkf7531|4*@Vw-PuI&KUw=D&Q2m&IigjYipvFZuJ7omPp=lvr7c+{o9V^A?W!ZQE{|&UbR2?LvkFJo4lu@(IFs_CxmMcn@t=VQw*F2LtIW{8GzB5{7#rJ0D>oLrA10;7I%XA!BQfv0Zm>VG%2B}B3psla;`u>yWgHc{)`o)?&O-qOxE0Wg0$)Kz5h$TM_0#%!)%B>KG?MbB;<c@pi9fNt>2SrN<3MmV3=v9LNGKIBdeY>f172^YSo02D2RCynfAZWBZn{WOU-9ZI=-_(5px(aEGY~~y##MOCAtcWV)^#nYA6lhp9HQt&|#B@`X|HGU4I&=Q<~Ler->M*3CsAP-`x+uTQ88;qJN)mf}{KAQ)$K3T)(WVv`Ml5g4YZE>Gl8qNU9)OQ#u7{BfjGejO}$u6RnGL%`5H)(2dU1p<|iVNNneh-{z8o*fM2yW!vAXB=vOf5leTg$1<%+?fGPIhIy+%4Az__i{jT$Ft1cuP)cSI{Mwo;W2X~2_H7K#RxV<=TgFPNY@iP!FbalE`d(t;b2Zn<+Ph8LTdW&xIT(}GcL%tRMYpkmZ7WPg@ado6ONXQ>K+@3YGE-m_TwKB{)TPifkR6@LxPzyCVVT7H;}Lh4N(Nwj5d3A&&Tx3`NHqxV;=E)tt}M-Sm~1IC6TPIRlvxB-;Wz>YZhwZ5LNt3fj$rHJ<tOJu%t&h@(G1oC@VGO{&&Aki&IDKa4o$w8bcnMZ(w{}n$H8pjuP_+^",542211),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",36951},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29322},{"Force",30319},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109718},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91947},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67087},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick})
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
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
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
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,cash=module("Estate").money,chime=function()mix:chime()end,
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
guard("gang90",function() 
local Gn=module("Gang")local V=Vector3.new local pr=H.profile[me]
local t_=1000 local profile,sent={},{}local all_={}local place_={}
local function person(id)local at={Level=5,OnFoot=true}local p={UserId=id,Name="P"..id,DisplayName="Игрок"..id,Parent=true}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end profile[p]={cash=0,life={}}all_[#all_+1]=p sent[p]={}return p end
local guards={group=function(o)o.n=#o.posts o.men=table.create(#o.posts,1)return o end,alive=function(g)return g.n end,remove=function(g)g.gone=true end,alarm=function(g,p)g.angry=p end}
local hurt_={}local stars_=0
local S=Gn.server({R=R,players=function()return all_ end,profile=profile,touch=function()end,Economy={add=function(p,n)assert(n==n and n>0)profile[p].cash+=n return profile[p].cash end},Guards=guards,place=function(p)return place_[p]end,wanted=function()stars_+=1 end,hurt=function(p,h,d)hurt_[p]=(hurt_[p]or 0)+d h.Health-=d end,now=function()return t_ end,rnd=Random.new(5)})
local function go(n,dt)for _=1,n do t_+=dt or 1 S.tick(dt or 1)end end
local a,b,c_,d=person(1),person(2),person(3),person(4)go(1)
assert(not S.call(a,"make",99,1).ok and not S.call(a,"make","1",1).ok and not S.call(a,"make",0/0,1).ok and S.call(a,"nonsense")==nil and S.call(a,5)==nil)t_+=1
assert(S.call(a,"make",1,2).ok)t_+=1 assert(not S.call(a,"make",2,2).ok,"two gangs")assert(not S.call(b,"make",1,3).ok,"same name twice")t_+=1 local id=S.of[a].id
assert(S.call(b,"join",id).ok and S.of[b]==S.of[a])t_+=1 assert(not S.call(b,"kick",1).ok and not S.call(b,"close",true).ok,"not the boss")t_+=1 assert(S.call(a,"close",true).ok)assert(not S.call(c_,"join",id).ok,"closed")t_+=1
assert(S.call(a,"ask",3).ok)t_+=1 assert(not S.call(a,"ask",3).ok,"asked twice")assert(S.call(c_,"join",id).ok)t_+=1 assert(S.call(a,"kick",3).ok and not S.of[c_])t_+=1 assert(not S.call(c_,"join",id).ok)t_+=1
assert(#S.call(a,"view").members==2 and profile[b].life.gang.id==id)assert(S.call(c_,"make",3,4).ok)t_+=1
all_[1]=table.remove(all_)all_[#all_+1]=nil a.Parent=nil S.gone(a)assert(S.of[b].boss==2,"nobody leads")a.Parent=true S.known[a]=nil all_={a,b,c_,d}go(1)assert(S.of[a]==S.of[b]and#S.here(S.of[a])==2,"did not come back")
local z=S.zones[1]local mid=z.at.Position place_[a]=mid+V(3,3,0)go(60)assert(z.owner==nil and z.p==0 and z.guard.angry==a,"taken over the heads of the locals")z.guard.n=0
local n=0 while z.owner==nil and n<100 do go(1)n+=1 end report("GANG90 one takes it in",n,"s")assert(z.owner==S.of[a]and n>=36 and n<=41 and profile[a].cash==600)
place_[c_]=mid go(120)assert(z.owner==S.of[a],"taken from under the owner")place_[a]=nil z.next=1e9 n=0 while z.owner==S.of[a]and n<100 do go(1)n+=1 end assert(z.owner==S.of[c_]and n<=41,"the stranger cannot take it")
place_[c_]=nil place_[a]=mid place_[b]=mid go(80)n=0 z.next=1e9 while z.owner~=S.of[a]and n<100 do go(1)n+=1 end report("GANG90 two take it back in",n,"s")assert(n<34)
z.next=1e9 z.cash=0 profile[a].cash=0 profile[b].cash=0 go(60)assert(math.abs(z.cash-Gn.RATE)<3)go(40*60)assert(z.cash==Gn.TILL)place_[c_]=mid S.fetch(c_,z)assert(profile[c_].cash<=600 and z.cash==Gn.TILL,"a stranger took the till")place_[c_]=nil assert(S.fetch(a,z)==1200 and profile[b].cash==1200 and z.cash==0)assert(S.fetch(a,z)==nil)
z.next=t_ go(1)assert(z.raid and z.raid.g.n==4)S.fetch(a,z)go(3)z.raid.g.n=0 go(1)assert(z.raid==nil and z.owner and profile[a].cash==1700)z.next=t_ go(2)go(Gn.RAID[3]+2)assert(z.owner==nil and z.guard,"the raid lost")z.guard.n=0 z.next=1e9 go(60)assert(z.owner==S.of[a])z.next=1e9 a.Parent=nil b.Parent=nil S.gone(a)S.gone(b)all_={c_,d}go(200)assert(z.owner==nil,"dead souls hold a district")
a.Parent=true b.Parent=true S.known[a]=nil S.known[b]=nil all_={a,b,c_,d}go(400)
local function body()return{Health=100}end place_={}assert(not S.strike(a,b,body(),30),"his own")assert(S.strike(a,c_,body(),30)and math.abs(hurt_[c_]-30*Gn.HURT)<.01)c_:SetAttribute("InApartment",true)assert(not S.strike(a,c_,body(),30))c_:SetAttribute("InApartment",nil)
assert(not S.call(c_,"peace",true).ok,"peace in the middle of a fight")t_+=40 assert(S.call(c_,"peace",true).ok and not S.strike(a,c_,body(),30)and not S.strike(c_,a,body(),30))t_+=1 S.call(c_,"peace",false)d:SetAttribute("Level",1)S.since[d]=t_ assert(not S.strike(a,d,body(),30),"a newcomer")assert(S.strike(d,a,body(),30)and S.strike(a,d,body(),30),"who began")
profile[a].cash=0 S.strike(a,c_,body(),30)S.fell(c_)assert(profile[a].cash==200 and a:GetAttribute("Bounty")==300)S.strike(a,c_,body(),30)S.fell(c_)assert(profile[a].cash==200,"paid twice for one man")S.strike(d,a,body(),30)profile[d].cash=0 S.fell(a)assert(profile[d].cash==500 and a:GetAttribute("Bounty")==nil)S.fell(a)assert(profile[d].cash==500)report("GANG90 rules PASS")
local S_=H.atelier.gang assert(S_,"no gangs on the server")local t0=os.clock()while not(workspace:FindFirstChild("NYDTurf")and G.gangs)and os.clock()-t0<40 do wait_(.5)end local folder=workspace:WaitForChild("NYDTurf",5)assert(folder and#folder:GetChildren()==#Gn.ZONES)
for _,z in ipairs(S_.zones)do
local at=z.at.Position onFoot((z.at*CFrame.new(0,3.4,-16)).Position)live_(2.2)local rp=OverlapParams.new()rp.FilterDescendantsInstances={folder,player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude
for _,p in ipairs(workspace:GetPartBoundsInBox(z.at*CFrame.new(0,6,0),V(31,10,31),rp))do assert(not(p.CanCollide and p.Transparency<.9 and p.Size.Y>.8 and p.Position.Y>1.2)or p:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid"),z.def.id.." camp stands in "..p:GetFullName().." "..tostring(z.at:PointToObjectSpace(p.Position)).." "..tostring(p.Size))end
local ray=RaycastParams.new()ray.FilterDescendantsInstances={player.Character}ray.FilterType=Enum.RaycastFilterType.Exclude local floor_=workspace:Raycast(at+V(0,12,0),V(0,-20,0),ray)assert(floor_ and math.abs(floor_.Position.Y-.5)<.6,z.def.id.." hangs at "..tostring(floor_ and floor_.Position.Y))
local g=R.greens[z.def.lot]local mid=CFrame.new(R.origin+(g[1]+g[3])/2,0,(g[2]+g[4])/2)*CFrame.Angles(0,z.def.way,0)local shut for x=20,150,6 do for _,p in ipairs(workspace:GetPartBoundsInBox(mid*CFrame.new(0,4,-x),V(7,4,6),rp))do if p.CanCollide and p.Transparency<.9 and p.Size.Y>1.4 and not p:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid")then shut=(shut or "")..p.Name.."@"..x.." "end end end
report("GANG90 camp",z.def.name,"way",shut or "open","locals",H.atelier.guards.alive(z.guard),"of",#z.guard.posts)assert(H.atelier.guards.alive(z.guard)==3,"no locals")
end
local z=S_.zones[1]local cash0,life0=pr.cash,pr.life.gang pr.life.gang=nil me:SetAttribute("Level",9)player:SetAttribute("Level",9)
local shot,pics=shooter()VIEW=Vector2.new(844,390)local K=G.gangs onFoot((z.at*CFrame.new(0,3.4,-14)).Position)hold_("pistol")live_(1)local a1,a2=K.goal(player.Character.HumanoidRootPart.Position)report("GANG90 line",a1,a2)assert(a1:find(z.def.name)and a2:find("БАНДУ"))shot("phone_turf_line")
G.career.open("people")G.career.test.page("people","gang")live_(1)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.4)if G.career.isOpen()then G.career.close()end G.career.open("people")G.career.test.page("people","gang")live_(.8)shot(q[1].."_gang_none")end
K.ask("make",3,5)live_(1.2)assert(S_.of[me]and player:GetAttribute("Gang"),"not made: "..tostring(K.notice))
local bag2=Instance.new("Folder")bag2.Name="GangMate"bag2.Parent=workspace local Players=REAL:GetService("Players")local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="GangMateR15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Соперник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Level",9)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.4)G.career.close()G.career.open("people")G.career.test.page("people","gang")K.stale()live_(1)shot(q[1].."_gang_mine")local view_=G.career.test.view().root
for _,o in ipairs(view_:GetDescendants())do if o:IsA("TextButton")and o.Visible and(o.Name:find("^Gang")or o.Name:find("^Turf")or o.Name=="PeaceToggle")and not o:FindFirstAncestor("GangList")then local p0,s0=o.AbsolutePosition,o.AbsoluteSize for _,u in ipairs(view_:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("GangList")then local p1,s1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+s0.X<=p1.X+1 or p1.X+s1.X<=p0.X+1 or p0.Y+s0.Y<=p1.Y+1 or p1.Y+s1.Y<=p0.Y+1,q[1]..": "..o.Name.." over "..u.Name)end end end end end
G.career.close()VIEW=Vector2.new(844,390)
onFoot((z.at*CFrame.new(0,3.4,-30)).Position)local from=player.Character.HumanoidRootPart.Position gch:PivotTo(CFrame.new(from+V(0,0,-16)))for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end live_(.6)local h=gch:FindFirstChildOfClass("Humanoid")h.Health=100
local function fire()hold_("pistol")local r=pr.ammo and pr.ammo.pistol if r then r.clip=17 AR.held():SetAttribute("Rounds",17)end AR.held():SetAttribute("LoadingUntil",nil)look(gch.UpperTorso.Position)for _=1,4 do AR.fire()live_(.35)end end
S_.known[mate]=true S_.since[mate]=-1e6 S_.since[me]=-1e6 fire()local left=h.Health report("GANG90 rival after four shots",left)assert(left<100 and left>0,"the bullets do nothing "..left)
assert(S_.call(mate,"join",S_.of[me].id).ok)h.Health=100 fire()report("GANG90 one of us after four shots",h.Health)assert(h.Health==100,"friendly fire")
live_(.6)local pl=0 for _ in pairs(K.plates)do pl+=1 end report("GANG90 plates",pl)assert(pl==1,"no name over the head")local pins={}K.pins(pins)assert(#pins==5)
for _,m in ipairs(z.guard.men)do local hh=m.m and m.m:FindFirstChildOfClass("Humanoid")or m:IsA("Model")and m:FindFirstChildOfClass("Humanoid")if hh then hh.Health=0 end end me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)onFoot((z.at*CFrame.new(0,3.4,-8)).Position)live_(1.5)a1,a2=K.goal(player.Character.HumanoidRootPart.Position)report("GANG90 line",a1,a2)for _=1,45 do if z.owner then break end S_.tick(1)end live_(.6)report("GANG90 taken",z.owner==S_.of[me],z.text.Text,z.paint[1].Color)assert(z.owner==S_.of[me]and z.text.Text=="БЕТОННЫЕ ТИГРЫ")shot("phone_turf_taken")
z.cash=1000 local c0=pr.cash S_.fetch(me,z)report("GANG90 till",pr.cash-c0)assert(pr.cash-c0==500)live_(.3)
K.asked={id="x",n=2,c=1,who="Соперник",till=os.clock()+9}for _,q in ipairs({{"phone",844,390},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])K.card()live_(.2)shot(q[1].."_gang_ask")end K.asked=nil K.card()VIEW=Vector2.new(844,390)
S_.call(me,"leave")S_.free(z,"test")S_.gone(mate)table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash=cash0 pr.life.gang=life0 player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("GANG90 PASS")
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
