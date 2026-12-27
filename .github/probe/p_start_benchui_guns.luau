local PART={start=true,benchui=true,guns=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpvxj00JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s#I^xSpd=ql(2!``0AGAcJqqYQXwK{))O{fRbwt)T%RP|Y8PBZGX)^ml_2>D4Z-)koNG_xRMGS~iKz$_yD6Q=7&6VGqP2v-c0be{6FP<Rd0pJ1c0oeS`o=U!bT71<C(-~h|KLiShlLHJG@lb$B2LeJifP8p#aD<GYh-|<l5*&L2&dLRAj+z0PM4c_`u(Wcj1TjpofCCqvOJFT0(-&Nb;L`XxVjn+0MpueE@qgDuKI%BBBZ3$MwRNM$Bhq#Ke(8`V3|}@D%|;>u32@^)Q?hZ}>)@@O00s>CP*}Ivhs#hbU`VsVpHdoqZW5_d@HcG|QDN()OK=sV1b^W#<2{)I-{{)XNQ&ABk263yMNytJx?)VT>Dbcm(3z0esz09OlU5$p0teo__Fu--6w`NoqkrD_;p6#PQ`!jk*KC%?TeT4wiw=VGUm#`gi(8CV>J$qxNEazYh=J<*EQZr^9ZDuH*4A#&ti19N*G5xjPET$L+Mo^671oKuEp(+g6%?2$3DzHvD!19T0D-^Y6Qf=M4E%0&9DUZ+b%j>{dlGQr0I82AYe(D0&O3}<i?KtECWDtgt{ku5AG5AAlVa@iFKFX&*+fnyu)?yza3kKKgM&zib&g_~i8?Eq=PTaPcxLYo*AfbaLZQ&h=d(YUi7n>CX-xh!qRpeip|9)!rIaC{t_y&av6<^$KnJVzkf?K)%sJU6(z$3OLE)U|l`S3@7LKO{LijWW_x?MEJ$O11IWwdrQib9;9ErdOgyFgmPnP%k3m95>@JcI0Hf)iOhYG<dZEN^~6%MZeB4muPadhfwFap-#h<1k(heOI<M!mN}qe4r^8O$n($!USCwC&IKHay{#LcKzcSJ_$G>Zs1Q-FZ+<RKZH)s>VT$`@L;1V{bfJMnWVMdMw*EqHQV?NJOIJkyWWgf(j6p_JtS|wm4#uYI$jC>-BJ6`EO!hsVM;dW{vSzuTJm$3yYY1FQs5nOVC~)y~g`eS}PUa3fvujtiLyA>L2TJ&wwDm=ks3wZ0+@&VR#7+$Z*1o$NJi@j-~ZdiG>tUv>+RZLBW+KOjL)DqhoIEru-#-kg_<0@Z*|iamrFj5e^_5Uyq9K&Dfm5P;9(-870__=PRf^QH|*pUWdA)<5%FnLz*Fu)xM^GnUZevWa_rJ%Z49Qt*vXaQ)vse;#d5snKxZ=IyL@(Q74hy#d8#3NP$vub7|t+0nYmpf?SaN!GZ0%cM7*R$%u=_9XED2buvof4wRh;H=w>gzqb}Zexm$TRA+;EK{xNtvq6t_rzPXdPaaW?Hu^dZd1$AM5D^*yGY1bD+eEG$7UVBG>FZh~k&g4l#Tsq)gm}~0Crpb8+}>QRCdVoiIjt0U;!X%a5%T4GXmg-gaX6PUZ|sjIq*W>!)ZT<Fn9AB0^{v6enHw55r-C{(s-njbR|I*sYve45%?_4CC(ycfa>?8r|4x@y53p7%uRO9^yv3>_4VQVWx=2%HRR+3<H0~|_QIl0yv0&Uf)qdebNbYT}(%>@Ja%hj*@gB58g~QrQ_(KeGr*w_U>+>-vkBKD>BH+_H6OaL$w^`V|6_?y3LmW;vvhph{mac%18;Y&P)@S|>=bS&#G^zH02?zv|F3Pq~sd@I+N)$<^Vl&I9qnFjvr}E}or=-!}nwTCXD&ah+X(+64LI+Z#K7c763ANN#2bgX$40NS17AJsgsaiOdmi(SA?Ah|OvE3d{^FDFNaT3YVu0e8~lbh;8l5pVX$dv;CMhgwR*v{gq@MMY@BoRoyDTa#-D3Boq42tu}0E-k9pm-T3KrjvPT96F5pyUI<g^5k_;Y2fOG$=Cj1FqblnoMK#Vu&hs*_>A8pNMzKM*$x~uKfMsAtUlKmYD7klaUV(ANepTktO>CXo5RrWtV|U9_5l9(9+`XLzJj0botmPLc7|iczF0wLO{meCq|k7%XfL)W0@sK-N(014EuR?t+Z<GGh3gO;{TU6s)#^1E*sBFeP90LkNV-^6~pu=7cp`85^7yWk|rh>#+K*8Z{K}P=~X9+t>>y8<EOS#JL|PFL;5)CP6ylj!nvxyIF&_BWv>^H2b+{ue_UCd)|1*>alBW(u8Kx4Av=C+e9TC8;*0EDKk=+MQ|VZ?u4|PPTF1JMP_x!awg0uQt-LR7#-v0~eCe$>`m`5gJ-w{N^@UTdluFdfsjv1DjaXt7JLTf}@PVWBc8`2w^>+!M^Y5EJv$Y~q$LmT#MBXFB35c054fH^G<I%W1-?&p$B{!&$$PZTAWTa3d5#4(lqK$Ly59Cy^dJt;+M5ohn5+%+*`}4M@`G;OI^s<J0dfVnUZqqvNu52(F5<OFCT^5{J(%q?aMA=_??*$>2Z=pD}EX>2QULY>3vi@NRX1+rVJh3Jw{iNc!wL9|!P*Ao?MWjKm@R=H+(Y{kEC@{lye6J5WbLHB$h#)911B;RR6p}Qdy)o%a!sAlYdwZ_zIyrI;^EK))R*qCkMhg%$n+jIHnRfq{Qi?;^Y6|~Xt+CA%CFQ28+)V0!v1mbgQ{fmg-~O#Gi&gD?t{=I*lf5AT=X_t%QP*J#o>HI|lUJzZb~?Hvf}kJ(gFpZn94HZq<N<j^Ch+11q{9o6hmQob2q_6fFbN^$kTJ+0Fdza100IyI0O&_<Ft)Og2ltSyrb;)RY{<k`KdXZ!%Owyo**u5EhE4=V0w|dx&9PMVfM7Z+5X2RfnmUf|9g5h%0z6Mx&GajVz^YeWeExwgr<ksWZ-H0o;6C~BYK9Z*Ph&l=NbQVt_h>j-gz#s1du()=y7_69({wn{jM3d97R$OWcux4!)D_~8DBwr>lk!2dt`sLgqSY}~60NIPv}k;gfbmblS|nYnqx)jnOwb;Zba>^X^-Sy@^;&sau<xvjyVOz+p?9{bSRy~#qZ5dlK~{eJc1f`tkp`aTq~Vv3&N*VMKh-e8yqh4u9Zcz3T~LUaltz`wEK>-O=X=yBYQmSRr7J<ogbjk=XIIz>V3QXZm3(seI#!lvqb<~s=^PTHlD%AQtf8DZP}yM0pXudI@H?4DH3y}VuH|Ap&6@!aRh(yjm8<|dd6$=DIW$GvGZMxM9|-&+2-_EkjLxbD5Yz0s`r#>LE>9b5a&c)eBNhRtfEf4>r{7&c=@7wI<Y$IJd6`JJo<60KVZFDd6VA#IT}58)w0b`IC%k`M9cYb0v8$@!8F{Jakza5<CIKE&O`P@!JvM-bD?dH%n$P|}LcoIJr)i1IYG)Q{6{$iPH`sw>u=~F|a`pp&bh1!MT5=<*mkwOgj<71JqP_hUG~JUDrfq46*Hg**rJ|n)p+IPf)`D<2Q`i&^bg}(ZArziRv2k<plPF7Oua(#7=r&(1=WZZJ$geac#UfVcLu;k8P+;iIm|a12zeEJCV|BYDL{sbXH3EZb>G&V(!ott@AC8xYopq6oKB!-4F_&vu>(lyObn_icDp>ePioto661W0htnqJTBq0)6bp>a_7kSfA((zDe9Av8R!<yk6Wib3g3OsoTkv=y+UDf|H2W5{3ZsUg9P{%ZAKJ}%vJ4Vr8t8@r0TO+N%==NeEi$$JDOY~%x!=$@{T&fQ_(3=}Mz$G#G$SIquGw=snjsn4t(A%q@$Xf}{1-6_$kVm0g6UmQ=sIDQBox9qmN;oYCyN#Il{Db^aOt68-A?EGj7F`!gf4(93_&4v`oBiV?Q+7VJAGyV7G#@_-d^`|~JE9RuU0Gx1h9uY9w#xF5oupGP%REi3+s9A8Q5oENnR=BZW=-YB5J;Nn)r}H)y+Xpc*g4QgkP)#}G6Gx##=1wZlO0O2GooDC#jW@rT{!Mf4j$+8uBl7H$~DznH?I_=IOa~Kwx5oAtF~#6X?p?mm5LZskA3l5kHhYt><d~WPx&?QK{QhcNE}mY0NCBi@$ch@8jp*<7ltKb6R*!(|8vP@jk91~a?HmonSR?fSGNa%ELOH0gM8;WISK!|_d^+J6Q(R$4S8?Au9ZvuzRqzRd^y@_tAI@ixviasFil53Wgi99=Ek@!cFKPjkV{rMn?Cv8N>C4#e=?~((3lp^5*Xm4H45IQxBn(E!<B?DtNO~v+b;9rfLroEs@@l83+<D~t~aYNh8d3qy(Nekpg?9t*wP&{$Mq^$-=Imsp<U4{ZOmjz#b{a4Ch-!)Q|Wpevf^|WVjhA$-rU1Z{B;zudPn|vz^9IpH>=o193HGwd8<X7G)JdRNZtVmGXGAHV)!h&4~6U*tJt>4p+5|3%dER7sOany;ihQ$<Aq18tS9q8wu-K)hqLMg!q(h0g`yEcbO=%~s(oAZ>U$2rbLc{eWMXt2U7q^4tZ2o09JSY#@1~*`roz4OPrBh6AbX-EeS^Uq=eT0>N^s-AfgI>ee~7_XOBW{i>o|2sMxvliK`rg}E>4X@{Cmv|KJFymDx;#(7-?mIe(MaS*Eg>{Hu5A!KZq8EYn|MTr{QLi6oV8VC~|}}gN!?1)c02_#mGPRl<?^64f&&@L_`~qo}H-kaJ2K9PZZt`3J+~9s&x-4{J!-hq=YsPit$jN56P3jCF%70hrnjFu85bJ8o`o5BVyK%_``Y<-T|#Fb@`$|ya%+sgQ1294wALObsE7=v7l$H?I>bHj>7FYiL*$}7O|msm@c<YmYyu~OhSs=lCLuhxqduuqx`oI!_t40ga7fk;ikrSJ_|J{D5+%7fL_-j324JSlPi1IqW$3xOanRS@hJb7Vxsh-MvSe=^I&FppFLl+r$%h_du?fqC<6dYhyYR_dnwcLk~GI|6%y^%ky!NB39i#NO*OE<iW9Ih88t%y-_3rth^eDZCUz4HHHHQ*q^R`{`ac%UW?fFD;mup6*xUj00Auf-pi}5io1~obKSN)7_{TlvIxh@?42K53+ptiQ=7#a#IGg0C2#6?Fa+OV{nPRuEduO#C)sgGrtuN`HTTqTcYCK1Nu|bkvG3%lVr^<R7-gEJ0iUM3YHsxeoxf%-}I#1ar#k8ucU*RTLx7XLlBH*H~TE`iUUUU@Ydd^ht;>t*L7p9+b7|dCJgw(;TY-@YF{!jw7F%GguTQxBMyj9Utj6zSjmmiNRa1?_yMhcJH?Eh<%mgXVaB7a!7KOV?Bz*4~c>}m1c9BL+w63%=3g4kBArR|s6W3g>^5-Cz8KE(C98!6wKBb3M&^&ecgXJ@NT2oQydeN+|L2%6`jR0ojxQ$zM0L1(G=8XL96)E~8O*jL)FKzv7~x)<C7fjU)XpzCLI{e}W}FK~=u389)OXoI94Zfq97E~$~>Js`Zk&NRw+eRJ_gp7=rHeHKs_iE>(FS(74f)0uW0{HeS>iH^^r(=G|#Cws^tI@}%y=?WA5=YpD$0*N?S5CwOv+n6JU&QQG&Kli$?G~ydoCBw+_vme?u<oCj0o-#RU_9V1)RTt-Do+M~&P49idk%Xf!(pg{1PMnv+rez&ee8acMXyq=l)AZ^_m&~=<+2r;rVGRBlR0<`^wIE+DCT#uqAm(ppl!o<(%r4Z$9E=Cs%vlAy2$_$1OXL`99$C5Ob1b2Mf=Gj4phDARg9#wNE8`4IBJKoQ0O7#0jM=;XJWUx(kp|&whqJrex(BOLIqphGm}F=yJNiQmLI`G{&Cv0&arpvae2?;~Aw!(__Kna_sB-$DVf2~yk#}KaY@@VG?sdX(uf{Vszu34*yOBnJ;$CThV~|H_%qFNM4Fiq#27;z4GCVvVpNjlL5F|`N*JgHBMw!{sG1e{|KncP3OdJP9unLI-no*`6+z_AN@5iVVw;YtL;tQc{MI^-rRlvcnKv<)KG~ubNh+>{LP!MZ?B4q7V0Spo=DJU@ozPTn9vXo@#c@g0pU?naC_>v?T+5vK%AV3X04Or>uTh<^m;bkHU`YL>OTVc=R5KWL8p`CGuNMR0OjgoH`Fl9m}Rc?&_92eBUiGQE6V!=xT)twIWwWVV=Ds8b`l*8=Ta?JKhj;zN`<tXbhT*u_aGy&dgy$Q~L$UpJ%pE>LX4@Sk6CyV&gHt)F2u*jW4y1qZ(7XK+mJQ))O6gHSv$XfNA)r(WJHFTR1WlV{$s#i*wPVqi*aM})qi1Xd4bKVvOh#gheWh8Zz=QM4)Ap6RCj?X}OFUi_otZwQelD_|pi}SW@<%Gb?OUINVh0(GBIU<D&{a`Bz{)tl_dtR&|f~`-2q8<=nX_>@fZK+Kh5I_gmI_rvVm~X%L5H>e0P9oa>qa(*=Yb|zkdIe<W#B00HffoyG?(%pi^vrwbfuhh=2$ZS9krr~DGa<^!69Z(Y5ErLgaDeWea1W!CC?k#asOH2n8Og!I({vqr%P|b&c5d0cGUSp6t=EaIo6>pSEF=P7LjgR;pc+~tS`p%_KMtZd5WicEV!4L*@YT^n@>}o#(jn+;tK(8YR#8vOf%Y3Sp?Fepf36&*=6y&6-&4-h45t2LC@;y!T-LO7xr&$*#(>rrI_jy~mC%HynTu<s2lcp`6~&|6LWIH71_OmV35ApfU)Bk_1Q56+oy&6&0%3!t)mg!a%gclgUPnwP0e1V$T?<MGFA5wOG^XGaya&W#`@!Q~=uynnlTf8r(~S!GRl{H#R7K^Zfo2h<_oR}QX6z@&pQ{Dvd7FcQNmVfjZ1`yLvt%fbvz|4#7Bh3d7zU!@1~5`Ga!$RdAeh5nwjU1NqRFJw#1kQ|fpD7=@OgZ^vH9*ryFClXE@0W5%t8cS-QdhMxa<0Jf1mcVj|--zG$Rq88FntmNA)C{a@5$9g5g!&B1;uTQ3APhI>#8zT(lLPgUwZvaqwFkvCsgZkO5+cI6{+1y@^QP{XlEN=5a=r+8@nIsd6N#JEzw6G%anzebQ6;D)ng!3-8#^Gje1c+WV~~(kL2R+1e@5_@a2htR2}yuCA*@JQK<A1KD&dz3yyU>s1GLtgPEHG3kOs%`PFPuQ~vGs3gA~V|`1TPeG1r)RnDZVnyodD(0#hazP61Q+7p;{{&V!t(dQRXVQ?J33PX!)Sa1OrWS#yu;fqyhmOBfEV&)GV0H6+UBgjae<P>C&*Vw45t6~qvYJggzN<vS*S52ul`i`($VYwLETZib>A+AVdfX)}5}O4T3nniFP|RH~u)r(Sy$o2@>5ftw<_cOuvS$|3J>ri5am3QRmS|bwxb=jEJ+o)NLduC~15Ob|g-?4$y)^Xm?i<*6)Z8Ju6ayf9%LRj6X(_Qj8u?;bra)$j(SHTPSyAPI(yK(wWpw4o<R%eL?ke4eB<<Kkt+0TGZh7k1-jXAFm72dT!RAA*hZ0KP@J)8s#PQ5RgB}2FyybeMnvbN@qL*z{=cO}(Ic23z#yS^_Pm@nurf;9xcV2RDplS6;XASwo*`Yi$bA_(Xg>?YNX$Qej3dSTP>f+egV4xQ}R#)6_qAe5uddBd__&J=c7SYie!VD)Qw4@8a18{ovAhg)whimVjG>!)Zr#sTF+dh0Yl3lN>M>sEUoc(3N0hyuVR~{y-18XsVdO;~L|H|%(PQ^27pVv6GtzfuwYHe?*inFb4^7vGbD>GgO@ahEbICK&5dR)s1!3n^{aBT;b^i!OR5DNb7*+#&~0`g-Vd*X$x4+}8UwQ~&PG}as>KF7N=vXtQl;8<P;Y{A3!t=-*~_#x>TMT;`Bp`Z=2<9is1QnU#~Hgp!zHa>wb??%5!)Ry1WDQY8c^c(%@Mg?Y_MW{dS`7~iSvjdi@p<OhjTanX&ef33y#)>*3k7<f4POM~iqr$4a24#h)rwQIK_4M#a{3UVX-V4U8QEGq&EQ%kNg$h+farB_U-CgjiaHfW|7R+GY<F^mQvR;t;Ut($vb_EB~%@B)jvLRaqwOUrbw>t;4*dDmcsD(UFz74>^(lPw;9M_JzOwx7Pj20&Y5ybyUwEO%3I~lJWgUw3efTD!RSnJaFnb8@)suCnQ5ZF#sMX;x`5fa3x#{CLa^9pW098p%?rW#^{$bjm1MK#4_24;l@3blvjbFYo;mD<5BBqbyYRnqqZW_KY$(gxi_way^NgF93o`$bjB6*K5L99EcSW68Wg0Z_plMQ1nkWzOr}o(Rq*1Zxv|Mg|Un*G!^5s1WQz9rls;*^Ud_?VkyY|2mO$vHF~}7q?VLXW#b1g(*YeoO)$28<VY29*78?Rfth|y=M(*w)b7bcD-V=#FNhvfE+iDtdZQ;GM`Lx*|C>Q^YYLu%v|ak2hr>(U@I{bd+!XQn6ok?4?qx{ojye`2!6rG+&iR0DN9viv-^(o`j#O44lfOuXYY2MaN?Q)oaEoZ@Laptg6s+nesE1)uyuU6v6*|S90w;WMO-S8IHeWIcTpb{beB2fuAd7tSnf^r<8+GLFAPb=h~N-$_1_|Y4@ab8`@94>+k8=^oTM;`*;@2(F~=0DfSEO*XU?OIQHf8GsMBPm)Px3V*3hKk-k0Eb$(>0uLo@ZBOK=lujUJm}ePTa20tq4CG@lg{DQDY*FvZFw63z<~FEPRs>$pdr0{!wGnC$?INSRo1Sd(l7cl-(rR!6~Lz(He~rZ9|VEZE9#7%JFHpH0sNVvx*+nEN{HN5Prv$M^f$Ey9QgG3OFxPW6c=So5X&T(8+nBvcFfnhR#Ud8%UfCu$9Q9+fvQzMS)~VT85|`mgaRkS@p<IeZAgpbwUVkl9epnauww94ZQ73&89#I4f);j&biN35vu=iJF~&jFx(PLC7Q#V(f-$OZd<bT2Tr6B%nsOC9${14I!J<sZZjbhg`O%Z8e(1f(qMvJHAHEL*#SYWV+qsr$-6d5H}+(UBad}x70^u(E^MF$n$m!_*76ip9yu#p>8{fs<%F9BHnJIx)6h@eYfSJaw$}*Qm|uZc?NT4J`>N4(!nvx&A(v_JWof%0blg7u%rS2+P^YCjEQy9Q-f($ta-=T<STO1sTgn8@w?fdN1v!y>8J%lp?Vo~(_=Nnx%Pe^j$iPXRPEJjLK%DBZ1y!OT`dFvvTaG%g5eEa+W=CEP;GxL<r^cAHemZHoWxQ)#OpF*esvQWs)3|;P7D5lQ)3}m(h}YDO&lmVR?v6DQkbdzE`AuWHd&<~-$T!SLwl2W>&6NcxKGrAM(z_&@E-Hlm;O@u2Cg*2e|?iFJWeSaq(V3>_rEAX{7MA9QTxq)l8v-9ajY$ahb&p6vNSPMOc8Ku#K`mff!YUPlD$AEq9oenUTDn{Rck7#N^?GtTlY*ZrI>Y$?+mH72P2nBS=^kZ%yVAP42f{Yk8-SFuA9OP=18F_wS*E($6qJn6|#fQK}K}tY&^)|B#PM3VWJU37{=<Hl^Xktp%!70n=r(Y1v=q*l?tpEQ&vQ+Y1Oh*7e?=(P+{KDp{f?eM^eRLX#dfQ*f*#(>sSSu1*lPnES?e%`UhKidwi(<oUn=@I(B$=gsNDzbQ-SL;+LauZ0XGlv8OVa%Zm^K(&jwq(3hqzlL8kAC&cC$bJ{dmE<WAUUAl?n(-%J}5<dQrxjZ?UjTp+2rC9buLnk)j<mpqpv1UGD%NFFvDU;4WBryQ-q(z=_4aiY9<b!<`$1pYPB@Nu=zu)f3jp-=p8}9-0Dl;8i=&aK^3|yf#)Op~TZ5g-+^tQ#%Xd*L~w;L=%U^)9_R_L4&yz~-k`7{U7YVL@PA@^l4+DytkFLG2ez&Qiw!sH(s;rZ=BufUqs4zyR2Yfi|@`rquoE?igImP?JF4_)=1*{#Vom@+aQOXf~oL?4}&YZk*<ApRbpA>LZT<lDKs5c&;M4>XH#WiwW!jVk2rU{5=ofLf#`iqLdQ#ZDQF(?Drf!~Jup8Zv_=asn~LoMJ@O6D|5A&?3#gVa!Mp<G{Xbg4ee&BUUmG9}<Xo^MK@9)u&6@GCms|zXRdUaz#_#LHUN%rEv?{Q7)>_m`Un_CGlccTK}JGHnP`dTcg`T{NAtSs?UL4D3Y|E<~_=&2xfm}XrS!UZXU7H9n6%bu{R@)W;UbUITcLFuG`z+jTJLZw#i9bs6Qfk)viuR4=SRqz+3R)3-JS6UzVO<`;YU*_^gui4O1j3RPRdT=UnQEWUekRreEY$>`mji>4L)G%<`>CI$f5f<^&~z0u@|Tbl&L*WeovLZn}PX;dcZ!>g3S82#^$X`pv10@y?Ngv%W=23u1xbu%8*ysxYiV#q+hXFEIo<A~LA?OnlfuRnc-_uk;b7DK7Cmh)x)J`v$;C+Fq%hwbpsP>5Hu1!tQylv4UC6x|lUGL-d9!6s_P3RT~rlbQC&$y9v^J0fg{CfOsCD<yU%f>g(nJhXSGVjw-e>coYLSqcrvy_y`p<+~Il?U8NDXv>0OFdn-F*Cc5f%GP?!^s14?0Lipw`LkO-~fphYb9}Q*JUK%7vdmZ5JJKAqahbRVUCi9l8l7ooeG%dOUTp#im=NAJj>?JWi$@APCXYg3K^f8Wn7I&Z~MGG`woHkSi-8a1KyhuJvizg6XSDdEUf)zEkge8cb1!zYY?NpL7-&_cG;bUx;5L`mhL7zALG|4GJK1cLK0T2lvw)+^Fjrd2WEEuUF*Z~;Pa}Rc7ym??ZASxyYqpDN<YRWQ*_XHN03tvw_rqcC1RKTL}5TRlo-l=I09y>Eq{4OL|a-zC9dTYo}^XQcVGMC9L@q8~^J;DtK5_A#~+6n}IrVWpp-~{s>(Q17RnI#?me@m+%w8cA#XI<#T`3tN44nTrGX)ENrP}%AyeV3qY{PJDgkFHsFmc?Gfu^wNrBMR1}XcB4O!#S>YCWp+_<sLsf_YplXTreJ!g?yf9tjP1Aab*$(Yia5N5=Q7+7;~G2to{HU?*<Yu5g*Cv&0;&Vu;PEfk3P|=n$%X7FEOC&xm`;9thw$}&ETva9Hu*E1=bO*MZ&li6~kQheR+R;v0wk4*(6F+2nw`V6srSlIQ3%do=hCf;%mdqO!j8t#(IzDZrrOf5CQ}KPZ@WB+?227GhzjAAUJ;N9$4K0H1lm8Qqwr3C6+)EGrZRcgg3w!0&EEyud_KDZnbCwhwgl96je$joi@ra;Jhrj5<WvCpl`2A<!3`!ZSOF})-U9es|TwygQj2>d!TUXf%CA!um6kV(Egw1%iHl%C1J8f;=s4Nc#wg65kh|)Iv4`<bw6BCeN(lf!knLl>0Pp9w^gR`d0y|)!zq5p6vfWs$uhYQ?LY?D=#q$l-X$+2@^~yTT2lG)2x~Uy{ie%)_nNK?uwgMm>vc=0VxouC2-5`$v0!`!g0MF#p<=U9Qb1k0B%-cWbrV{>?&Irl_Lq-gOHG0RH(Q~#;nntB6RhuSz?BQO&~d>eHP0ZHyff_ziINgnZJgP_WViqa{ND@#oFVD9h}XMp(Z?x@479RJ3iiX`^lD!;)yUq!=peeZMO027QV5y1o$0PLv%>VlR=J4nR#4YQ&5RQXALeZ23x<zgh(e2CT9x_C|8c5|pSM-pr>gS?4yG}JfqJSar;`xsfW$9R8NF|_Z)_XmCRxTTB7x@pmmIkY9lQC!JGWX+gW8C8-IZ;DwGNT1H+VG8)Z4v<JK(Mj_Jp884r=zdiaj>>+ikcWF@*b|xh#%xXuA`U`TT$e2_U3h_UR1NMHDjXL-5}u31}qRCdME2&XW3%kw`w;v-0~flq=p-*G1Y*g#ngR;Y!_;c?d!xk09#PF|=0Oi`$QSaXfuCqMmcuA`QG0M+baRC?>g&VhkxTngk~pFX$UihFGNHl(2&KWq-U=qQxr6h|l%Pa7(F|#<Rs48Y%!{(tr{_@LDWvHh&PCsyq;IR5SU!Wr+uLkRpFrg^iq_zc8Fk#kLjTFJ0(N0XTJ6zVN`DFyzkDEVGwTvx%AVH`f#@@fkc_Z>UPI*Om^Pph4zt*Z#~<mNVPQtZCA-HrU2L66Ra%FP!3WLPoUp8RMF1syOrzdsUr~%_6gfcml{&m65K<CAg6Slq3O(kp--o@0U5M6104OvVzQ?_->!Xn-?2LB?Lt)bNpxg6BovaXG2vPMAaBYRi9%VNxD|F$fz5s;IAP4m{AMvQJQowrD5HYs?VMM36v6ROW`AIf&-6#s>lx(q5e$DPF+ag(vuT4ony_f4Ta5^Y8*1Co*Lz|+-f!NUE(sn>So6=Ra5&^BOKezS3A<5t+o&Dh6rUszlH?XEAm!p#c|P``i`+l*glizkg?@H5sQ;-T&^fqFGzuRjp|Yf2*wclL0$9wdoKFs`g9u|vhF(*6hM#Xj2L<u(dy-5dX}bbIjDqV$z`hcA&5a;G*TZyxQ3%Ot$q$!@FEp^OWb|gKlU`Wn<K$x+F%qtSJ*5Qu6=uaPM`{II|t&~NDoDSQ~H}nPW9N78q}gD5aC}TVDJVK_>~+4G8Z;rONTkvk1=<w!s|>=an)cgzn|r}&S4F;&lz#iVK$6F$3H+q^h7D*NWgI3j8I@HzLNA@gyrJr9D|7iWRBs$)JV}X&wwi!DpCy5(Y5U2*77tHtm|LJnTNtlV9~s0xF2I|pSZb-8L3H<8Hyujd9Owf-!#e=Hm&)4Avg=PAmr@GG-oNe;XQ>54>O}&Lr-^+ePZFf-QIAXq6nUrf+%~LCYrxS?ld%jSnzb2am6WO1-4~5yN8{=w;Bf76N@9((M1P)KkaYiT6dx7Yuu=ifFo{hY7rj~^ifF+py1_j>t$Uh8V^+-)q`CPzwpCX0bBgQN7B!v`&WL@F|UWW%Hik9;av_J<xKrqvHDn(;NcjmJS)$nDqn123;FTcQB}eBs~z8wI}_+{zLG>Su_b!-kt_9Z@J{t>%l@~yl^`EDH!f8BH~9QKcf^1<;gnzE<YC~E+c80)sboeCB47ssjG2vI{B=n~-x{hDpatz59*NY~g-c^It0|Lz+BsZkXam4~dEtq~L^brq-&UktTEVhjh<KYPl+@Z-QO44N5F<JV7V}J&7p$tw3?^Cm=O~godP3fwbRC93))4`f%Yzk*n0z7<mVQlJ^Sx?3P!5O0tym@pwut&)Bs9^E5nW`E<c---rOv#b_d9LZh0zuO>o70I1$kg5aQIreoHe`JMC}UO6>o5IJ1inqHXxw80uh_%OUJv5i4hqd8J_+n@(*@{FO2Fb00>=hV4{o+=Tk%xEVG6%iO4N3S75ZTKokIsZoV7hh0v~FB}XJEw&9AjCPbwK90LoZaY(G9jB}UA=odP{jN|cA+R;v&X}iffT39*cMT8bRaE<^|rc{&UI#HIwl<F<M2`0M&WAu9UPo16Vscu*Jb09UV(8WWswV-ou&48Qrps(HO;ttpZHfE$O2EL=W^&sg@v~?Ux?>3*AQ;uMl-2*?wS%)Qc;+Hxw0%of?0Vr-&cOk!27$uRw|CyhVFzzK$*YYAcQt)XD`hDE6D3V}U9p@9E<3<@Qw0FX1D2jk4Cg+O!Qj7#!L{bb$$t14w&IV@!Xl?$5+(<Us&s!O+%XQOH{Vx<cRG#kiNZCP&B#GOd%qIpC*EG9ry8|B*6WD_#`XkzbC-m?sMYQyxa=^;N2Md1`YI3A(<H?y@I1S(gwQkv}A?Hcb;FN#umT{xC1-%sL@Q5XQa%5Dba|H_)Ztkj`rKubQu*+EIRte7K|IaJWkP)w+oqwJ)@^2@bBq5yT_anxeamGkObyr3y%Jx(atd6r!OnHR~nJSt7v-<Nd+aVV+-{Ia${Apc>)e^RgBEYBN9T}9PesgVhvV%98T@+VM>;<l{eXlI>V;-+&<H8Zgk{Idt2t5+i!lGSrutBpR{EA%DB1|pPt4o|GMb~Y2qu$R$<QESJTqIht`JpFBL(fQu(4(iF5t88HRdq**NYh}I98))}de=8I^(V58Ig$8SfsRE}v~C8AE@6UI8Ybj8EP{H4KwabByz8FJzpa>?c>@8PH82lPB!N5=;*_HrbQ;>3tR~6CCH4%Iq37<I#noU!qB8bYF_bZCx6@59icLKCO$n7+ek&QfCnY$L51B0NV)==o5UU#^@-^hBR-;$hBE%9pSKV3?6kcvq#lKrc8s%vQmfuiz$__ot%Y(U3ccID?UEzL(8DWP9oYGW|zb(v?ySz@wqOH8M^>`)mk!CYABfnd)P?(fE1RSekddP19hJ1YwF^V7dY^D^+3@J{9UW;-U4dqjPtlAk0mY-8b@}P0jnq1;L4=)Td8T@T<tQShY{7BZN{HDxdQ~jnJ^Dz{Vj>+9ad#hx!T<=!*jgfIIs|c=#gFlh=!>w3rIpCF<rgIL2KO<9F5y0Fn4ZI)uB+q=P$w?-w<2X=%%!AxyV0}IyY&=DBpH1m!xR1Tj_Vb?Id>MR3F-z_<%{6)s@TxOY0E>_a4CsU2Z+xDE&6#&Chw76Ycs>`Ry*o~&=*{|^JC=b{0-hQ{iTRWIscp9n9J$q-xZw`Ex7k#mb~>icGfph0%>Xn=@;}m{0lg5n#I)CtB~_C+W*;e7&T=p^+dEezA|D)P`S^MqjVT6J0M$Vxl`syfdm7<0+6z2WY8+LtKp}c3W%L|utgvr=#EIxKN5wB{M3PvDKYIGy4@U`q_aB<5DDS)cqp>(Rbvvdd7-o`t+96HFj{M-7m8ICqU)Q^`l=^m*G<$lmuxVN@Bh<nHKoIF>`xVueVm{iC0OSqASI-zD)D`8N`Jg%hA>yPslzcjwY(YCeDs^i+J)4pm9o~WLVRa#KX^Ac)B|btyT(%M*N21jn|Mup!ik*d?P==MQNIP=RzaLf2!~gwW*(s}L96!@yuXA{zt~cXcnoF7wL5#T15W5WJA1RrIy&h?%Kq_vOKM<h!0S{KCmoXPnAd+q7G_$xDWe5QkRR3X+!HJxr&Af$uJUrWD0+!;b5;@Ys-r{_p0e_G~s-QoKnKDuWNPmq+pYp2NLEb)%Md=-1_Tvn(VHc&^D4NEJmwo_awQUn%ghV@@ZWI52yb?GLf{tSeyx}M*wR;=>%t||Mis)9m3O%RFV3@spr0}2X`m$&+BU61-p;nd3)Zh)CBOk>(3t2}&<|F_Gu!BaekNw5N-_w{PjtGKs_7ojfHeg{rQI0$}$sACZY4c7n+gIyYK*Vu=)DF8cfjD%<&ySpoMe~D-WjZd<DTu&0q`TmMVZ9U`HCj15Q+&EbZJeQuvb(G!^l|+guk{(EqftEOdtgjXBC)WRz(KPATIs}s=KwXqmPcYwy&#t`*ak1tGdnbl)`8<uU@82PMijJe%3YU!=u9;hq>GNh(Vc}ARBL$?D(s#5wICe6=aDXKs@s3l9RBlhHV1%J?B23w+|9Q=xbEuVO)De(>L^&^#=?s^rJRw4s^+ywt|qIz^cIQ*a-K452~1S*B}*#Oqd)tOMS$V~VXN~AbtQy$pne_zQ(48#-{vv_i9Kk0zgvMh<{y$V0QZTsBrV2iB%(Pi0&5rYMt5(~U9C+LeB9c=23o!4DM4_QFcNnP;&JJD5>g0I4<;Cnz6cAtc+6WY+|H=oBdG#K^QMj!QXO&nCA|*|Y2!+meC?Ty6EG{uSV>TjTqi^EP>Df`ayF|=Tw|%RtN~R+8!;nJa!bp7*9p{)6PjuMt|R7e!t2)g;&h>uPJgg+#~G6A_jf{2T?`^Z20SYvhGLBWMP9@+rcrj1&l(&dClp4F?vA_?j)oe~%94Smuu-lz!)qwG(jf+k4P_)a&x3Dsa8!uGmiCu&w;gM*V*F$21(}RJz)WsIt%7p;u*Y&a>4@9^^ZY(YLxZWV;mD>vSTikdXPzN?pjVQaKlaEGk&1(hh~K<{IIx9Q$wp_pyj%zEogx0)5E=w2xM?>eH-3P8G-cU*lxD_hO<te_8!+jD&e2*zB<rq}AP=)p7=aNwPQu6OVq~KVza|;Mv}YKiv1}AG>veYeft7L>vYZuXLdr2=MUBI`t08%&s1IY-DTLR~H~vri<FlfA^E%u5LJ!DqLgUdz<cPPz5?7Uy@*?9V5H4}10!-E1^ncBhz0@j+Ply5+qM0S#sn6>*8#oj$Q&N}kf%rzMS(nRaqD5*fKRk)m;M#@Wb<$h56|6Jm`g|PmHD%xN*MX8s_B@|8Q>^`6X=Wcz-nuGygXl;EfAWf#3$r&rq!@fdD^?WF^Ta-LZ{>REb-^V2D}er+*WQs$wEIEO6&J(GkcVoGG-^Mr#b+x~7!>|E36Oy>{*5RFZYxyHyh~;`zo9T9w>-BaG%C0~pjYser;gj>Q;Dpa3iiNhK|L66)OEyu_q>SZflaY;>yAXUzhoc;IcH!uGjIT0S4Y#-k$2>aT+n*sYp;@Pw3fJI0I?qXPc)Q40HdRXVaBZ~9DW743ZeZHIQ%8Ny=ua;rLLlg2uban;7`QJ2M2|!+efrv7G}<O!f0@h<>H?P#rhxhW}~+2n&=I~LjHJi2JF?SLp&jktmEjz-kcCXhAQM_DQ}029BsL6i}G>Z5RFRPh{LfwjO%ZwL}nmd18RTr(nbP8%Ed|&rSP%BY#NA9`&mZaTy;zWwr`i3+3Im0+&WQJ$LmEC=5bq(%#7S(2xmE#hi<K5e2fP7yl|mqr6myn?NF@eqO|;cs3Okoas<ZekD@;1i=>ZR&r~P94*D@fpy5Ji7(7URVbBfzz~f3Wo}??G%&gsQzg$>-w=>J87D+!xUxf>WF-nEu05jN4u|BftfEtIu<-djW?l6h0*5QthBSk;E_G3~dy=ITJF<97&PvwQU8o%J~45Q5xPfB+z_rX@x!Sr0w?3XvG_ym!?qA(mJr+_0wkfzgLDjb%aLaL$za(3>{9g^GnjZQXVk`7>EYa8%;jo?Hm6@QlPI_b3F#YPTTIF##&1br~gua?>quUaj1W|xf)53Ov6;fXUpO>yF4t@kDQC19dCUHA}0_0~Tu_2FmZ=YT%No-edTu@xa`CxYRm><V}D@8^+43C6|q-T$Kzo#URiHHOUp3hdc;{-Z5)FHQ$mUu1gs3LE^&VI+Pt8Blo5+CgXO&}aeg_I?PX_zj7#)uD|m9GIBE+rrMQYjI%s+ekX1c!b=+Qp$Q&{F(hS38B8|fBrCN&-Q4V?Jbe2lr}<#bP^c|+!6J=k~X?tG|9aT`eZ*vHX^$?oP^O$`S0^heG^E{V5dS-q7p<N<mmg**wwA^Nk`w7mX>Cpkrdt;Zxv7j6jIS;dgadRCBsAX6B#sxfZT6`^l80k@i-jIqING7`Qq(m3+@_EZ^Q{`h3tLw7%!I|iFYmv_x7j5H#ofV#WAPh8`T%RA&@KMWNzi0(*R2$EEVaT706*|2eejSxMBtp62rZ9xI}Xu<Zqo5ZZbVM+;h{pBHG2nQeYI986RrHz~nMKjFWD%cWI^n!=3rTKMWB<<tevNErAUAu8rX;7`LCpI82(`W&WSaBjBa<`AfX4)*M0O3_7O6$TLC6$BU-k=lrrr+H?o7_pi@CentUr<}Uk^4zyy7@m)r(nWj6x-F8leA@!!&x?EhT<0DE-D!~ZjK5_*qOCy8Gp7*jTS;{Sa(Lcqvq-^QXD-rwRUfSI2c`Nk^Z*5|AwrK_@QD-M5p63jxeQFN}6#+i&pD-PoI+5G1Y}*7!Qs#7?65#AnUUmi9I@^am)}bVIJ)4xBo~Zg}nJOR%#~RL{y73@IhaC?DLJ#)Tet37sZBJw8l>Fp@8uYOK{M?{TVT6D=K*~6d;;*DKD&P#GOWv}7kBvUdTvlafo?!y#5RD6cthFm&H;MpY!Hd@{tU_I2fQxLzeYe)HDYe3emKr2Rcia0KduYIN(zH04vA*!xb9RPd2OswfvJoXhhL&d8TzWA~IMHPS#x~g*lidNjgc|r)n8@=a32n+2bT;hrFNL!_uv==-Ck@ZoP;nqLcs5k&>^Y#4F*MZFhJXrJU__W?W~pF*maV}v3@jBjlmmetxB%JJ6bwI9nE^q=FM7Pyz5p|=&6j=XnA7>JhHuZ`XI+I}l?EvfO*D;{&dS7F7&M^Pln^D~bmyYE=fa^t?3Glc**tiX@XeEO_5+4@uXzw95ThsQ=A-C|iQmA1=qXkM1=SUCohD)Mj`nop`Tf)$cEiudKX~-6dyjj+6UN^n>~(k&YNN=;dDF(b<UZ;HX)$In*$#VIXIDN1d(VuwCH=)X;(A@#G>>sTd-MZ>@UP7an*|o^A)^l*8E(jn-CRoo@!0K41!(tkG-LokT0AuaOL-XRhOJbVw(<0^kTFqfI!b`y?GkI%n<fO&)o*D~>xX1r(vTzBrXxb?sH4NoPqPe6j{#b#6dpqGkVYNMz!Qf0C#yLzdFf=EI;UE|=<j2e6l9oo3?I{Qo;Zd7^U}S@2{nT<Ebvmwlu}A5QQ8n|v~JHCc%FFb1-1dl0qX(YDz(?x{jY7OoHxFX|BGYFn#Fiy8s<@2Rg7%}rOQ(p;msS@?!DMc+qDZjUhB}RWAT3GA{*B)TOZRRLE%s~)(IpL;+DU8=60)!^=1fZ&+pXv?!^TvuWs93tf_3dw@#6IeCyUdPt!Ea3xs2@^3|~9OJ68&@9Td44P8Z-+GW#$s5D#8uv5h|F|bBhlUe4+_%6mZDW<B|b^lvj$G)mC6TE0s*KFDT$$Z&OYp&a0wiw3Etj_T5Dnd{^A*d#~iwoEIn$=*M3W2yd4%c(MuOVsI)|EBo3XZ5ao!BN*x0~(y-Yc~lE>+EDn>FLLuJh@!6&{skiDH%&;+x%MG>!6_UvTFC;_m4Q<g7%J^w0gObGN}{;#OzV^onYTdm)cWD(6*wb*uT;(#P)_8`oT>ajuu)bl2GxoeH$pD@ULA)5Onh*p~TblX>c#sGRwJ4mBy8VU4JCrp?J;CT7U*5!8r_j3(nY-P_of%k6tPU9vwB9)5PlldYq2Glf&xbjrrtZ0X*%&pb>^*7||wQfnen(g>1<01r}zgn^m-W9my@68wzQu)6As2pH0A;c4-FNG)sH(5)tHxuYzeMG`WiBoeD-O%xCi4y0slQOY7RTKt|YAw))0$Y@O#lu;#8LK<O6#{_F?A;R9IeTZNc29pUTE*CarY@I%<5muayQ8iNUiiYZgBP~vekf_7iPNh(s1cBC46i;$EAt{s^LY$OS+8RNjmtMyZVigE>babS^ph03mA%RUvNFNo>rQ@Zm;&WSqFa)VUQmjd6Elf^wI1>p*(Ec*f1_&gvUqujn3j~DZU9n|7im_UBJn-pM9cyIbnN$uqFqQCig6gHvD{cR+NIEKi)A#1?+?O3&N8hH8edBwbt~sui^fGIu`a8)45?CS?5iM`Zj#+vA;wo#UGjuMP-7(EFyiw%VErUt#yC*ASUB&iz`aQMmsm{W@Nxiu9rY4&DYpEUV>LTTsi_fgTO>=Cn&#1m>sePfzIPU$WI*prJC|J8zCyl^n=Ev7;Fq>zW`Nh?K`BmBL%|6fOT*EY9EoVUS7*U|Ku0rvUIotg0*3!X!Qv1Gs+r=)sCFj`ybL%!-kdX;f$8R(2kMW6KCiveeR$W`=&1i~TuyJescW1^9-)U~HjrOy4zK~xAl1&XQHc1<7p-fmTIv|MW$*=rGA&E&u<XN<|qyTS$IN^~4lg#{xd~A3U#HKr)J`gaRDv1VZg(S(bu(Li>^Z1x}sEXv(dn;L09Fv57I`GrM0g`+=IQr>;fa3!>@H25BM}9CrQi(-x9cxt|6Cxxd(5M=9H2O0nZ(p6EPI}UI*}r`}7TBF+e)XeMf?Xo=Kq2CRC?qMDzQ<+0BhGO%)XXgZX;UwCxl{R7taWL#**%?Sf9KP7T|tQ^cDc{3<9d}(g$UPkZRzh``SfS?S4>@DJHk12?A!H!FGdHN5Er{6qr6f?6{m=(ZO#}IXjKq}1*1qvgfdhisyrDLlm*eslTjf8@q9!W7$hKJ0u?CmfS>!_n@T}S3563p-TF7m_tOFiCum$|+7xT|_Pf6XJb{Yfg%zY0M*Q2q6`ifC3%P(23IK%gCO#%ibV{_o_n5MOxX)QBmrYq?*4#ci7g!(#z(NHm=p$3?DaYs9$CI~Rn*|dzm_Wi{)8ChM!Ww{QZ*xajiZ^NBw%RsxDd2#wFck2NC`<9=nL3~X82jLXvOts*AC`wzd8mLeTxtYTomc=wwbZd&!{?k^?r}+>Sj9pjHE;P6*CZk$GO9k5s60!^F3S=Db<nIFKoL;QId7}%cUwP1aBw^zqWVIg(MXL0215bqFC@ki#%2SD12(+hcH9^{=Gs4V%wKb?zyG|Cx%YmTxpS{Co7Z^rP2Ydq%=@h6GrKeHi{vs1Z2rCi7a9(l4jVia@NfB_|L(hXx7PYzyM2C6-8uiOI;D7*c{kU~&)2yfV>a5{wT8~y+Hrh5J|5U;5sSbk0qHTEhQzWlG6XPy1I9(;g2^BNgTbK!g(`p5^k!b)=j)awx4M1anrq71zjmwaJ?~U*&e^@@_Sx?4xAULrYb_fqr(+EBtT>Vm*}(o>WU3>px(}U;*bmlDf{vwzuyKV>x9Z>oJ;MOWH49v1XlO`Hfb^-8SLu>LKxR^X*uY_c3r5C9!+=TzLaPeP4+*Agk)PE7Ru&xzC9EcE5|WHmCLWL~iNvJONTr{Z6G+;SOe7tws-|{IXXQU}sR9@hhYb<{8ZbC`kQUf%kW4_pz(55-V?Yrikt_~Lhhz@~t7lSw#*XFdM1w~gE&cSD%@|{xzw6R1u5XHYAmjDk)UtvjkCBJ7F!gkcN{LUlAP6K9VTcL{K`4=2*{=_i#@cl4?Bao<%e(W{69BqWEVkJCp#!$WGa<)XB5Dee(yVk<?2KrHpaJtx03aNZ$wOj^NFb-_;sceq1ZQZ1Z5Ce(;M_6!ssk~6%H0XCb|l%Z_s+d*%T=BF2WUbB9|qICttcR$JoMz9DlzT>RH&cwBO_kYnO(+LITwV&ap7Nv@S@06znmprL%(q){P0ATyxy3%x6zR4Cl6Y>hn6%KSg|)6)@c}!?7RH;@EqEwyPs-_6X#M&0oC#&^L!)Lz3pLhpKoM2IQQlAcakWsx9rLrBwTcPwZla1gULSSxfdG63JwIl`*|y8gF&@mroAor&Y4tQRZ|jAF`EiN4I@<O5m}!*{=+aw$1c967Dkm4BPuI`IUK$D&vGHwW-k3X7d<L&PA+s<0aPV#p|o3&=|Hf~q&)m>dsD~d>y5y%+5=&UaA?aP^!QE8S<(T@1}@4l--1XK8KtB6Y%le9_&lCA;7Z=W?b(*_Rjy!CBKZaeZCGv{vCqhmuoo0gx>m`4K2qFyt3*y|4lsZhzGJ-Nf&kgthPm!jy?lU1ikmG-Ai1#jDmHU-w)}06dqbC6qJpmk3Zbj*V2wdH?mwg0;Ga;tlazcN+JKVF18?tRq3B=WaT5%a+izU;eKzZUBsz+-JIM~Xx?OF+GKVCin<(;wZZw6ru>RG|jSupNiIz+ndrB0J$@v<$*3K`?rmwb|kW~OHH#7ZK+o09hXK#X09jJ&QU493+lpPv(7mvp@pvr>-<sII-O<80g3}4DI-EU-PXMs1#>?>1Ki<F8sZ5!!Vynu8gX|@UO;z+|?C#b$E5D0wQO9t(qRN)1G*DN^aJG6<>=Miv~q2A#1DD)wvlQ+p7Nb(tqND>Yq?6~&SdF8zmG9Ut4If=fKr`bt>qCVD(6QrWFv|*+J&36|9qJueNs(phqb99ATVg0qx7nq=30X&~lR=9F1T_K16o<l4$d6mPup2KVSy7nj1oXPd;gsWOy2k9~loHfmrwB-JHXoJMxg8jIj5vhJvhzxH<nWX`dZVB_`?8*HH{>e%1XVM^ji{}x%sE@!*0_ph51A-pQqJY;iz@E$cu3k9UBEebwlhbRbnGg%F%h_Tv73QUrVJJr?U(Yp(NUxS(mz^6WQ+eu7*U#+a=*BB|6!!gV2If~vw+U$ZKKD4arjdt<jU3oWLB}pdk5Q7KxL7-khgW6QI8n98oW*`d&^xz|Xwa}@p=fvME^wyEYO9AD((19P#!M#3gvyWwBPoHB3^ef8bSq?99btvdRu_=_g)boPR2sb`+6y=w*=)7L(?}25Y-Yakvmg}M!8btE(-You3~LLT6!C}uFzy(z`_Z;X1sZ5jqvT6bS%Umtv^{F<63wuQ!mn;Xjic(a<3p;Qn<9|;=W*NjvP`1ry1D-J5W<S2hdDcy1O+b!ScXO`T((M@Z0#h3>Zk;~LOvj5)WyP`Aj8BJEX%bt!JKmQi$s`gF6`MYc18A0!4;V%pe+sg06n4&4)JhfMgDLB>Loj$z<r==Az^yB%agpS3nR)r@AY1jmxJ6kWA#KyB)V!#{tKPCyfcxLPo>Mc=|6-qfI#-%cG!oIJBZWh%a{gWV1Xq77=%3W$6|bBIv6<ufDSF-(acJ5EGuNZReI)8Pxuj!Qv;ITWBIVOyrN2Br4-~yOUghyaWmJj0ZgQ*qCEmICMP<qA^zSA_U9ZJBI8Da{g4%w?2UY>U`W;>2(-tO0yb=O^mH+r1g3V9?Wr=aLB3lCxsg`Cm?~|*t#7Zuh1G~6`&-7M(b*dfCG-?BjXzgeD$_W6i*oos6*vS=>~He^Brk^%U`#r(PtejOoOd&%U?}u3!IFC!#EPbDP03R%OjfpMqewlK0I8e4fc4pab;R5MY6t;W5c#wq;gDSx;J*%4^K7QEa_>}{%94GC?`D@(rs^7zVLs>TsHX_~lAuOyr00pn@SFXH)%MpfBpm+LxR<8FaF!kfCRU)^MSy=5Vq4?^<{eoydoDZO?OO8si^@CgX{||3=7i}apB?YvCs}(6#ld?j6j$O*vqZtNRzuiD;AFOP2kUtZJLGl}?-D*dMKFe(7>LUG)B)AS$@KD%93@tX0w$!FsVqm_)YBi#tv)Ycl^|Svo2qi0KUxa!$LR_ip!1@?48M;F+=FVn<N7CqoXwsNh5ksK@22&r5-4Bp^F4GzI56k|MgMFjxY3R-Mo(1RVA`Jwqsbs+y;W81241<qMI~7_K!2Q>L-`O&w@3H?VEd7{ZS_DZM~;(M?vm*#@8e#tl$vQa+LGpKR)b0iG_-~X9Z4+1O;0Xfh$73dt7t&%vO}<byfNu94Jsh+-<E`KKx@c@G)Z0hJk)Kl3ju5}TBQQ*HUIRBB0y{}{;Bw=cT8Q6KHYOYkKhKGlTX`bjXHs{!;~j%*sCq8Z(vI>`Oix^%2oUW!lSO^HQ7W7^%?`v$R6L#X9I5A@3LZ;fY%}D@`dDS=aR49->`t*oXXkh1d-!9^sI=AJ}-(z2I9D|D%2DM9xcl1MqH!LO}`T&vyzee_EPHy!QEP5(Egb%Q3f4E$ZdRL<R<TY5q`8!xgJeRfxqk);`<|>F&<h?w1gkx@8(-J^T<872VK_>_tEl+-B=Ztzw}zM2+vZX(}!Rh2$eF=ZYanGMCf%!^lr!?S%ZO$Tf}%=Uy(J_mUyj0Ts@-1D-8_unbBnXQX078+Awo|Z%EHU+3g+XC5dz>0%nex6!=bdLvHg?CTyGGMID>zdzajnSmplrDh1Y!5<v;FWj!Nu-y?eqM%RuCfgL@>L|*0M;jH8J{o@&xV%V0HRt5em+6OC9uUH(ExcHC4W6yXBzd(b|MlWB2C}eKZ@yG(PB#{McPlZ_}E%bY`$x+hDe`(Pa?_Xg4sM+8Gpu@7JZ>ANyXnIEu6?F}0VAXT*$nBYw5-n$WgD=rfU$am?L=z1)r{1^KxWIf{jcx$WPRaxx5{(8jbeh#>q5IF{94|N<nSLHuqH<PG99Bim{=j27>BtkvWM`IpqaKKN(2i-ZcHz^G_uGBHFYlxQDzXouS1#}-Wg?umP+nD@J@`)?OpSE2adow%{DJEjndT0R=3lnh2KkCmFAW3Vy-78D@Zi1=r-^ELp~RMGzb9E$wR7HMhG3Q@cId?!EJ%4DZJWlyHP1Rc<qAd2lB)_(U7R<1$uO3n>9I?p(QKoj2G-W)|GtP(E^O3N3FF4;O%~%>J*B@n%fCi~8f<r&*f05-IzUVSy`G(Y;_=~QD<;fj0y<;o*~=1OH|auSUA&5|WQK_`neSFKnvj`Xoqn5!p&b@-h)XaEGw5OLIjb(Lpy0KJ#xNmsFf>4-zmc#2*dYJ4_))~FKea^%XSL-99N-3;fXptB+T!t3_dam>4Z+Z1Ln3=!;g;`Nwcz<@SwRn#1oB`Io9ODL3!ZI{oQYJ<edl@?o9$S&G6B(9gyWf0RXC+MAx~y^cPu(`1P}wG;zs3z!)G?t#6SYWwOZ~8Vkm$(MV5uU6#Isw6y?}`!67Hi&+k#OMMM883>N~ph#$PEI_hbOOP?LmBea$6O9?_(JyXr*3a3>t9b+daHhv9CQ~~slqe6+%tk3tGR^3i;dt{x4y>5ilaY<Ih{mr$3R|M7eu91yD#|Z`-;_}fCrrE`~>w-9%KIa!)F+JcU7gh4%e#Ak}%#*kz3=Lk;kiE1l0?3JF_~YiJfvu_teEpVprKBce)?rdp9N;FEZfakHrVr^^ANQln_s-%}h)b&YHlY6mhraLB)?&mZ5Xg`<nxNUYwqA;}5z<zaVu!@}&4XhiMl4KVSt#W-GZy!1><(GBruQR2*8$oX`l+9U(mBZuQK}@+-3360WH||`LhB)ng$~oYz;>w<HAa;fAX`P@6kSBF`LTVvW;r4(xX5G^R*31pR+xK4mOc{n+=CXL;F`4?I;vTn?p=qZ1$dJybyc%C^@M_sAY$)Hh%D$GNIbKEMfKSG6D^>u+|qaSV{F#vw_NFL-q50)Ia`UL{t?OIEjUA;@OHJ}ACeu;akK!M2=Ij+Z#%y`i(~7>!Nf82P&OR9o+6Imm;ss`;8>5@F<Isw6S2p9Ma6j@d-QsYH0FyM<0q?SGTmflvJzD%XOtbh4CdlEOIRd%)|hSVEwT=Q6Lt1<3>3LfWN5eRIWGS8QaA_N@2N-ck5Mk6PnY}BzYIJji}aL~W;eVfZIB|ANiOITMCDiEbBx`vlRI`aS%ezHPCNY2$+~?~rhQu7W`-7xyhu04f+V@*xY*1^uVXP+1-he}Rmx&S1Tzf!s?m<+c-8-e1iR|O&I~RbPU;P#V@pT~I!Yd;tMfEwX$q+tV;3H#Etxx;Kl<yD4_v5HF4K^pA^?f&<*7Azug@|5tc|mbBYRUG^i>VeQ?4kX<bLKGJIqcmY;UBz?c!Ddj5x*IBF#Sc07>&Rg$-N}tx50MBm&rJmNJfg+?zGcP09Vdbws8L{jeLnB6~R0VpKfWI=xk-$EedVF6zh-8=1Ph%4>vX+<*6D0tG(}U^w9edcXUX6!x$BU=BiPCr%nDeh^u|YA+78HPnb0Gj(B3=3#C!Lxx~s)mS)Q;EgVPmal4Ectn9$_83!TP|!I<Q3?Ytt3-bfl+^@7QE6seM-<L8G!o@RC!pKXj5r$p3PWf+ZO-6Ck&rp^rTjWR0+d4<bK@6DFs}xKFt3jPrAVS~jRODT-NhEe>I%-cE?6S0fO;XX=(7&)3&>}K*?Yj<K$-abRyZc8@qBHAHMv)ch-u##p0wOSOVbMWU0o4QEEsw2k@o{}5drB%&Noe9=&VAnP0MIHlmXjaO4$&r^lR>h{flv_@p%X4Zk}H8E!PobTNF*CN*OOVR`pvXEjJP>&O8`&B>Nny%=@Uc#Rat^90>-lxm=5A<4=VG=fhFq9rLQT9gdlnB8^gFSNtd+1giuIF=bpJffpab`ShtB25zv`h7V+EZjDEYI?MYWEOS4Mve<)e1?v#V-7r}dE!;}sBAQ+Q^z8Z(=eajwNgsb4fN<1qtwdLULy?Fj(eItLwVMILms`5EE4%OPid<S*=dJ*^;Ci*^Il`TsYd`4V1w$=%$+ElTT5%tX%pJJUp18`84rCfQWs^8vY1q;+4-SB7T+d?xJiUSJ?}M+!38@mT(J;;+vB(Nx%s&WmvO$%xx4`e@829fiT3i;q&WaR#_i>2NL|PB0ac$1xCjn&iz%)Yt_zMWa0+6Bh8z^q_&UDBE&N=iBRqo%x13#Rot<7lf?~)lF2Ip#zjfg*P%DTxO>B2#gk-<!QLA?7Mp(T-98bJPawLSC#Xr8xY0i;VH?ho*#%_e<Dz#*v`WwuX;D2`qJ%_zT7&)*(Iho9i`UdA`3O+{cYneeULZ9gi4cghvgEVDsxn0Mp9?|@hDlh=mbemC)t=)EmBj;u?}Xu`gYuhWhMXUFQU%i>R9n0<(5Jwse6&fvG2U|_8xUZ!%u2S@eDww<NUR0i%|ib&+tT!_AS5kQDDCi~aM_^3ig83F6`47<WKY`eh1o?iP0pKi4b(coa5+=ijrt7RWU8F)o*#AO~b>2tQ%?9M*WzsJvWd_=x#%Jl=5j)Ko{KM-~Xg9UYtNp#?IbV?)V)cEM+Y{>&y4Zv1tH4pm8DN8`Z`~wb;jRyeKjSl4~4fC-;az(ZrLN>c%43{Bzpbsvg)HZRghox(l?HsgpjP&3VJLgYQrXOkzMiQ~|oEI)`uUq=+MmM+&cVi;i<MP$3^5ZO^-aynAplPzy8(u+M5j3mpoyAzaH&xG3A3x{IL<7`wZO41c%-T(TtfOo@46q(2oH_lQTbr&|ci}PiIuX(m;*7`L;N_MBz3`0G8F83st^$M^itHt&al4iz+GybkMfA3#GF=ht1DkK6Sry`>&MR>ueVZY!K7cD5RC~2+4BGZwLJzOAuM38CLF61(lq{_>CWe01s%6P$5TNg9Vvt8Z*j@zv;SLP#uCbtkqoGh|pz9qXKgX$;1tfm1GHs$FnBij-fVm>|*e>1uuIwB0oK%{<j+Mjzg-&MCSsd20@~N`H&lvuiW{PUDR_^%^^cQNUB)1=}pc3b-<Dk<YZ(eVXKKh@8Ey^Apmc)6G@PJ`hzi@yaL1PH!f_M$CWi*=+04T<*IcW%ztpqFY#_|mP8aBr)lZ$}I3;@ky6pi9F3`y;lecAoEc16)Z<6nv3(f<=Y1l^2WrOf*N@rY2n6v3CgeHe{korK4#5_-}HN%ixLNUYPkR=$ZoWkc)8220jr4oLV5JG~mUMAbyCcd09=HgBu-y6syu$$Hkn7iUUi841Sn&RX8&Wy?}M5mX@D#|8i`$g{BTiM$gY-E#yA8#(P8i^h5dKA;OhktAb_70<ONr{J`T6~tLgoF|!qd}^SY1h(p@LxijaEK6xwQ0EGBai<0v0mQ1ZNl@#$fD(UF67`B~)LN$FNtlS2<{|W23x%a1$5oprIqXyvYx>JiS#yIWy~m~FN{A^}%;S{icq>`sMU#l;KQQXLnhu%=6YVsiHiP(J1nMno{kNS4od6mm!5gY%wye~DUsg`O`#YXfZ7HlfE-sYpER6Mrv@engJ&Vaj(tyCz*<mHS7Imr?B^h4O0+b_Lw7E2htYRC@-=)k$=KVGAb;*rQ2Iv4+{WQIYVbp2MDLRok2|gX|!o#cCn4B`Y04YLWx<Wps6d9FIR5?bgG=i(rOnJ)B`Rw$s_>4}dSe>rKPN_zz6XjQF1GD1gQFUWdsq6*yd^W50ngl(Ctx!uXc_J88|2P}MS4cCv0x)>`T2#LE{K{sISCZ^rWW^qkh0pg$G_ULYWMO$GQX#I{#PsF`*j^5xX@?D`{*tRE<dFVD^wb59M{CXadc;@#8Vs|N^x$d>((Du)znifm*T{Gu5qWK9&)rjJx**VMnKA@^1^B_>xtY%oqmAYpnR03!^Z5?PUTW>1M9W%-Y!UiU-~EdT1D%jZE5m0JvuDy%=AXAxUZ1cRKQBaBHY%Gmk9(qrd=~Y8CBuT)oaW%DidNT|Dr|Nz_E)(6jh$=)83lG(hGPC*;QH*_IxBdgo0@eI*3!sIsZ{tYOz09p*wrAw%K`udCT_rB#T&rItLbqsmBEFxj`fUKQ|o{pWE#sM{3_Fan>mB+>vkJPrjyFULeCpxs;ZAj>PP}G=s%&7CLm4eurcooRHhM=7$PH*y9Ke{5-Pmb(Tw3+J)Bjbuv=K`nD{!R*yTc`kjzZbrc{U97R-Iv%wM^&I`*SgQNu!eQ{O57;u?=S8F|4P*cImgNni+28XzVN!hIL(4@N!)$UTto$6L{KQV!>4!KA(xeC-#MB0SfHLb%Qm?@HNO5)NfEt!RlOS}BhJL#D^^s+&c8>8FD)9DbzZyp!5hh!NRo&TkBU{_w&`*-*)~LJ&K+-M(5;_&T6zFETL#p%$`EaW2oHcADMD1voh#Gp~D(bYwtSvJteUI|7e`Ly0l7Oom0E(t&+*KZFSDu=y<!wI^rlCTKxyPCqb1O4WF1>Y-dG>kb0lc}s_rA`jjY7P}=!LwuUxqOIzcT9BJWYnWJ>JEu(WWc+%ESdd@~PILBLE9Jk(*}3B|V8I|N^Lzu?LkPgK4J<qsdDRcqnOmHjnMQs}ADD-x@9oh`8ws8mwZ~1?XAZ~!1n4-}UMf7K85@dkXGO}%4Udm-^>vL&vYg@%itwKdFcz6kfN;$=eds`uYGWsY=iKn+gu$G#eMj5FEx{~9b5ig>{JVAEnz6t(P?%(#8}ZX7`SHm5h)Zqd%pSdbY=Mx_riHHr<yR;kdOq=I08FG8?QqE68CY5KUWs?t(bAQLwD4zS!>vYv{#xK!0s{CR^A8}HL*Zsj##jacam$C>b(If3u{C#H^qU}zT=P%jDI5tl0zh9zd_}uLwtZ{$WxC@51TZ1@qdcm{htp_*Fx+dujBib%9YcWV#5{NVm|qDTK9I%7ZUJMp!Vh7mX$otGeHLnOKJ@;t6@=FXif?P!XCt2-p@E~50Zi!%%Ot9c*a^;xFCRLN^}7Nuxl9UWi#^yFTk$oS=u4#RJTpCN5hNTiK@!Eq?LzF$2dSpw9Fl!HHEl!Bge{9WP2*}N9hhLwcTgy|#7kROp!4972xNaL9gymO%`o7Am+LdGj)t-{5=IZzy2GsGd7VN1T)p-%Mz3t9Gk~F|PJU#y=j9ddZEdf0ZF;nPo4TzJ6{nc8jkun6nxsWDvzLes@OLILeY@HG60%hpz@BFX4vTb;<#94rfaZlzP}2HmqHu)e2zF8Kurpa-hp?$h&)xc|14gJch=0<TLEV1V@&YSjYg^yh?r~tM_X;`(zFTi~@;ow7Q?txD$(ZU6ZFSNpSA(d$C<Z`Z24{sx74G7s;>r6cEnI8-p<By*8}~FyErpO`n_D)|gW7(?-FLd+o>zcDN`U0DStY`b(S~8btWvv1p<NZkd8pv1mO-Fw`%FZIhOyFoaU#RgsRaWS-pzx@WEdEcF%mFy3m{+0YUE{3Yw7sh)xM9xw5_9=x~l)8-ZjzN-iOQCG057%R!_TIN4mjVk+ae-Dd7b0NTJ12GrqTy>=$UMHlpXc=~e9MMehA(Zgf*;I8kvbr0>|caW(moS3;??Z5~kFXN*B;Qlhi1Oh2N*OV*kiGIu&T#`kXJDsUB|ji18}5TZi-0VFtQvX4nsF{%GuN9yb%U0BjWHhIr|k^g7!X|kFy4SX{(^SfIjyth{E<M!xqJcnSAip;X<3Qpvv^3N(CGJiN4DIL^+Lr|7&`V)$W7KEwSp=uFvpQeOd=){$qVNb_%opG_}6a4S9?GiU?d3q5#DLA&=0*!<PN9r*2!ys_`Xoe*0%AUkbK9`W$@D@m}ks*!Z=Tt5QP^m@P8V!UW^zp!MqpCel;c%)!{`rG`I3X0!7hr?U-_6rgS{a3RNl(jgB<uv-EwL&iEsKY2N6}^ikXPwFnm5qCwqbK79w6g<#$xkU#`E^3vOc8GZuI4^imw-$C}S+Qd3uKrOz-;k>hr-4vFy+f9omqd0xeN8hb9}?>@|IWL+2&6yi93pW)p8jt_z>qObHYgNWwWAG|x0N@OPKC(r^x$27waJkk}lvNfdE!Q^5YN7QVp19lahK+KXK~rcP}8*U;TSrO=c5IJwA3xe7PAMrjjYIjpz`HVd7jy%HwfrE%6h+*NJ)(8%hV)B&`SHf++Aq^X^Pa?f(?0Sd3@H*KI?aaYU?q~YD#tolX=2k1PUyIg%&Pe|@4$tdYB>!30}5UTI2t@><-ByA>4fEp$_Le9w-*eUTiC%T_rka&K224i)=`(3q4t*d%IU~9<zQju{%HP$Bv<PCHZV7GV({J7yO_hWy8l#P2TH$_H2E8&Jyzec@%b7vB_zKz3Z8M1TgMpl;63O6p`p_w}bVGsB+9?B{{LNRazS-?mA9LEU4SZ#w|Hq;U9G9vIzKR_}JmCkXcvTK{%yR2O~?c9ncsTT+g)5h7WzO2%lpZr5Lc<?TEJxUs=IrR7yZxt{Q+<pGO+W}qRH27G?hu#YIP(qR!OPyzYtiqDSIn*u2+sEL(YN)&@=m*z|gH@mMVzITlKYFu6mlvMdFje>bgws{U$cO5d6jYaui#Jx}EWig~oCfcAYPjM6Hq~W}CAf99_Tiw%>6bipU3G&I0+$$DiZTr#TQ|PCEw;M_WxB#mTE2vn1m>jgn}%U%!?%(EbUFxgvk>Nt$~fs34uQ7eTHfwOdmQ-0LhpTS3eAjp!jE+A7up0eOAMd9+CFuNnk19K$wh%H8P<OH5mxpG7e*_dmB<Qup>WVeg~$i+i`7q$NwJ>X%(QU#N);99q_{*CyXfc%Z0MiJl*@PUIc`Jy<Q)5F7mdGx&}II0Si6~R%&i-VMDN{u7|YC_YcezRats~9av%w>1*Dv&yV5o%`Y;FxF6=O(>(8-476Xu{HYW42K0skYe=#8#7lo6Yt18B+$s58fIeg6nF%Qalmsr(o$Q5QDh;VbXz=17~^a#~coQipBXkUWUB5@HTMJnKnLbDr*@5$VnVpXOT8?qHMIerqW#u6yU@?9{L^AaDq(Ap3}zbz1l+0Epr+rNNIy7hPI)`}QYd`2<n6&p^te%9<zud!pWfs~LJOviE?#ayTs>WZr-uCl}iUXl&F(GvfDb<U?kF8L~=gG&ED<ed51bf)D`49df@-Oz(=UadN<Y5he6N)BHK5{Mr?4B1tbi2eiW*W1}G@J<SAhM>Gnp8$6PQfER=h`%e{jZ;=ZJ79)YFP{TbQh<QDWDwSvOkm=JEcNQ>#f2?i{!=+xQVr(4gvNC~hV98J85wqX8?4<06Qvx&(mO)~=*5skQcgFEtpesgI3L0R0m2Gd!uTp1IOz*@+BK);S?>5afn<V_^MMP^0HS^MsosuB`}6{xQ@8&?OZd|&oN+G%1}0X8hU=KN*3v&en)2anZ}hamMTDQQLI`_-*Ld^abe4(JwOkRkJm~G!WuGf^l^tRU&xe`I8tF%}9#_Jc{S1~_zR*|VKVwkWJ{6-i^L&B&cI^WXls+!=fzRh|YXyWTu8)uS0h04!z869hfRizt`l-7sJ|ZwI#9=?K2(_sDq3qIdxC12j`m5^O-wvGE+qySDI^nK1eZpf>M-9>f+5E&N>^nj!2lo}#*Du%>`2b363}j7e3yo@F=F1++Vb>)cWDpyzMk$7KlbnP$9m-A2uZboSkj0GuK~z*lP*+m`pebA4Yja{s?iSQWT_1yJDo7*P>HWo(EG1t|0W5{i?v@-wE|NWlY6)x%W*tGg@Qvk8n7(xod3szyTst{^N4g1Ar+88m(kroBizt+@Sw6~@qZfRlVJ3<m%xJ~<#m+L{^}!80o{mJK*%}DjkjT?c*zdqlm>7wA<V${Y;fo9-*1_dlfA-XvHu8;tgcG=X&Udnt$~3K1Q4m9DhP=YGYR|A;7aX6n1JAS#%jKD#D{D7`v%UD41RA8KJ0qGU4Yk-wp;r=QDg)7O)R~DR#yc;PMN^Qxb&p^S{=9biTj<+Yn%U_;u6mhyg-Ln5Pc?G9`ZWy8PMa=6^_lnUb!2ZiGQO!t?CZb~j-z0^WHXM+I9{B(+(yN!Z6ei|3u+|`gl`70B*1dSL|I*KNCnT}ghMEkHsWS+*wSfzS{gbZ1KRxxKDstqJ?JYYo<q(xWZ;-r-q7ZeyV|H7f4wAPIeG!NWsJy*CA~TdF?e@YRcDiaA{9f2Re{NKrK<!itX3OQAV*q(MyF!IlB8o;kB47TRDAGQdaRdx)wygtBChvU{JRuoMjp1_pICb@lO4NmAA3LkCzBSM@?WUqj_wk8mAQ%+Fl6(+ofgeonJ%<rk#}sjH%;L!bG~ts1U()l@>v)u-5eDGIn|{Z>&6!8G$0=?1{WRO1Gy12R+QR(;r=afOID&RRmu;h0IH3zpJ3VFi`tQ+9q|<O+U96%BoL4Z8SB^`MYaV?65zHi7VRSCW?@zJ959fDFv-l&Dl8xpgiv(Fk`se9N21t<saU&IlV)hi)5Vn?{fGgF9T|Djq$o7k<4QoNm#pZannAlM$G=0$wGQH#hg@V}>+}yGLcB;FKm|zLPUpzbsK~TPfUEW1+&`bVU>JYd$SlP%S9_=MAPu8arn$-+sy0Bl+9NA5cV*7wB--;agV=`#N}HmY0BFq;Ve8h)N86qARENLGq8G2JwBqId-=3*Tmp}FB$eE^3s(>k0uO3t@^_TNL$v5DH1sSow7v1jPb0H?}V}Wv!2a3wqE3>z^>q@*!sU8&=?Ms2_b7=~6tF8nO)&1QU5(!7QrBJ*9?4YV#$oI;UR6!e-zA-D3PQuZUQok^7u(efr*;EH34nj4|;8Q8ENc7f}b;}V;>9ippbkyYp1NeA(I6AA#-I3GInD}?YEVv@Gn&-+R8X=vV`Kj=HsuW?678QTW#(6%dpcEFUr;hF!i!1D`zoK+eh8-X)gsN8aD73E^?u|JN9u>!R1q&=Uamrcw66#**7|?$58|$A<tiFc}%2Ku-EE#T@%;K+=3Twe9U>`Yaz1r9>L)0yf)^+eJD${4O3b&97=Sl(x?VY?rH49$c!y}@`m{=g>dIgH>ZG-k9n$kf)g)Qd}u-`is%P%YLhoa@$1OfeYg5P0H^&0JmUNpL-<GZ?gQ^ETTVro9*W~p~uluK8l^fKbQL<4y%6bD{;U1y@2u>HAH8L-f?73SMR+dGDPF#r@O-tTKG|9Ns?s;84MzrdZHmGB+~ezLSoi+oa};Yv2BMQ_eZ*Qge2f`KWBGQp4Lv<hZ-b*Visw6MAJiXa&{4%J(~j~$fhL_X)`M2E&Mi$O1w%(~0rR&@69C5<F+3zGEudF;06e;^&uDTL_H5gA6c?0?!ujjRbZS>MHb2o3xDf+h?IGbr{osK!LQCAr3JBoR@f;eS&^Tpko`^P*({`&>v)a0^S1b&6%f_`^6ufytksDBz!1KjcmdxU0OqN<%nA$MG#m)oyBxxn6_Q0Y2A3=605&2(AnswNbYb1?&v&)W~*8$di+VAY)y12N=0tu0T;I+YnM2Q2#U!$LzB>l`E_*FSrW@gb#)~lP^fQQyNP^SYA~&;NISgZ!OdyK`lK@1eCi4RTO{D>xSWAgGV2>wURvm*|UhCM-Wy*e^;5emg3Im92MxBq2u%*kVl7*H(n#h1y9S8(K{kZUJxX+cZ>T^mYy>}fF^hg^eEc7{+hTGH(BwnT-jKC*RyV6*Qek7Yt^GdhhLO}Z;R9)K@xG^{>Y9raK&lj4Y!1vraOT-gD(RW1<?tpEB3w;1We%SV*kszM#i;8*{J8|qT*}SSIXr`*cpY26Py5MoChpCe4$HWKkZM69w|8AmP4fuN|mprUUI1ucp{6`wpULfk-X305|&8b&xTFG<@(>fi1Dp?wz&EdQuU>7J{ip*iNrE~3xD=!RKFgk)^#|t(pxOdKhhkmQ36C-S_hS-Z?aTK+_QX_B<k8{dE4hXGOJs%5G$wD=r7EZE-`7but09jjd{<`GqQ5Ni?1)n<NO}IZ0wv4_$SwOMgLGsmDX{aR3e`E`BpC9Yec3+3$TT^<)bigtn3l&R)$%w(ENxddsJ@ADSj4DlIUNu+(Qg{c?Cd1Ond|2KYR%Ae&y}t0Ma|QHbBY)Y#wV=1<2yL0Kb8!7AJcG#~UuBl_+!nvu!b_ai*DQe;<8$I8FyduS-`A_}OAkZfsyW``J6^sw7z-WyPVQl-hP(e&$Wvd(*z^VxK?MR2-+j!R4Jp(f~OM45SiEH<=t8tD;5RLMa_sN*TyNt9hUBeu8^8spmyp4Anevh6*J;uAhO<v57(S)O}z*0l8KVSzrJ%+|KY=lY}$p@nLCj8VY80#Y?z#>A9uTntF&X<+aK`gh)+Ybd+%;qva@&sK4yRpp~8v2)_Sr3!1HdrBj)h_pfC(ccIJ--Ra|~D7=OjUhBvoh<!nZmu_r#XcDZ`M)2+S=)+CRHeQU>W1*ngyTy4J-<w2X9Y+*@<I-2i<^jDE{-Fzt?0Hm(xX{68PXT#0_TY&iKeX_Q!EGaMa_7QM;D24ZuXvKW*x<t^1I4V4F_|%FE<{cdWV576Wx_;qxh7<rPM!nD-vTaRlsVx7aj6o5Qa_^*%swz(S_Wec5QJa-Y<y=+d0zoz1|zUr)TC4*RI)+Q{gK1@rMJ(hf_+x^-O!gK0g%N{r8nu1xB#Ao;7(s(4AuxF_@?<}#a2%0OaQ^i;|>M-Mj7eIb02b!j`12-6^^c<J_20-ARGda+&pjCY@zNr$#a9?ZsJH_c)>1xR_}a`<8va>&cZ8|%O03;HiZ)n`^Yk7ERyz@BH%^g6iyu!!ll(C4t-~goRWu$F#}VmHFcflc&XD+>ADsXLRfmIwC>VP*Fy&T*N~iQptXYMlQN=wK@{b5jRM;oTtuuqUjRnsRN02?G$xsA<@WZ(I*xcwD5a8;=@<mbMv54!E(H)6WIQlbKr<0QyRT8&z#bq?03(N&@ACyK!KiVMB6|5@WZ7IA$o;+aYw7ZdD_dY<R};&gyNTN4v)ZAn;j@z@e3uj1h&Iv*cN?b6#(xuLc}<<K?CW11qp{Qnygfr4(g1pg&=^1vYp6N^KoJ1I-8l4=zj_9R6Q)HFvCV+05>VD2_hv0l$Ed~a{4si=ySv-O<|>m+DW#Nho6B=pWB~vm0!{^B0bv1l0oA^9_b=x|2*Uj+2n{Dff+7<!%?Mpu?C*6SvNJnZ{`Y<uA<;gomy)2_82euJ|6Z8cubz)pK_ZaGMJ*bLZNort7R{jh<K6Cl$6q=3s{5?Wq0=cua)(sRI9k*cP=JQx7_@xDcjp|sf6rH)rI!cF5`p1FMCD7e#r^3^t@dS=n-%;@`+c*z>T6TC=7H*FOeWJjY+`Cf+ij&!-BaBreEm+>&P8X$9$iBSVkPp%=l!qW^L&2(l-Kh81uZ}5Ff%PqV9Nbjv$FH|e6ZWy!u|>Be<_Y;B5s(Cga*?rgU_XF2;pz#?%u8y>SlmGq0!Tvhz}8zhKax^G!{w(X4^6jm~6`?G!YU>h*~VzV_reH`r5g2tKU^WJ8sbL^T~KHu2TzOkjV<jESW>K6~twcJ~S#mAV?J`q(O*F-^_hy?bO^&ulD(;zt?>)^Hmx8_j~L8YhS3U0gr%>V^Gj4q8|0IheA5-Qi%}RG(U!LTmM}*CaSW>GorBWvePLIhNWUI+1GpX-IM#-zoX==r6NUy$hM7yE@r8~O2X&b^*O75=4*5YLdMS3AHrl9^6S)nw>7t80TUnoeS{XaD9%rvV}H)IhDK3>2b|ink86QhTa?F;pC7wc$8R6I?tdVijS48ufwE{(0!4&?6jp`l>D-;&X@^S(Fk8g3P3#CSsp_k`%L`xg{Xz~<g%0K!%q4EwKi_?Ie(#Kr2s$T|Ib@Zr<W^Fb)$>==mHS1D^Y~90zFudC{{CQU1Qj8%X&|Cj{c=Lbur=4g=ehbWNf$aA0cA~)f#not)N{0KV#^|9YH5GS3fJA)d6(5gq)bl4MCPz*IGH%{mdan)wOv2=cJ1DB@B8(c0Su^2+%Pe!?pK~$_<Z$w1y_~VT?WX)={;@00rOBmvgPtG)3y0I_XX+{7NN3hr|U+?qcVt1eBiC#J1La$;fS53wnZX_qjAVG?fRORNgxbXvbc^i!NFwSK?p6U3c}QFSKhUVX@%MD`_h->e(dil1hLQ|Ds4on%+psP^|09_AatF=?GY#h`uH-RpkXu`=CynM`DNomisO7!pF<sGb^4FeG_j$34*F{kt}wNc*hC~EWHj(2VDGs~q4!^4>sI?Ip1>3qO@-56fzWlbKjtjuup-dRPh~U?QGx`2cIlpUAyTQv%-TH_vxf~6FB~o1+ho|5X_}1_H{b9%^}SSmgd>4v6EX}$bkJ1K87>ToN*|B#RoGIB!osm=nuiIRit=l#tMtxDTMiTd>+79L<gKJK8H9uuvAlGqu*!yYv0gB*%0bO5FOA40x%LW)man`(C<`KFuWGLm79V5ngv%~_g5@DyGyjue?~6L!m`wy#QCDfpQJlMUuKEym_d@qN<ibMeLn4hXl&X*l5Z+I0?mJHdl><3}t_7(idSa+>nIsg3$zn`+(v*pIC=3(Qq^*VrPW2K1#PC3(dO=~hG#f6A%0sP|J}5dVQ2+q#b!m(+Bo%4n6q=ku4W`h<^ih#0CCTT*`b<g`)2H*3CyvU*QB?<=8cdx^@{b}hF?;~1ur`eg0SO4m={jLl4@{Q{<1;xmm?oyv$-1DJGENN>iSvA53cv!Tx)6m%7cm?BlMW&mlBnbcs4P?%8-qpkxzOQIpknBd*hZsFm>rGLMO|<K1rSUSv4E1mwMni4v~AO<?PB@J^bv7f9UZab>NMDFEH<q|Q;Hx8HDEX>If$sBP;wx#(6$PT?NY%Y!GOzy$*ZA3h0Iu2Wl^!Qu@SPdi8w0B<pGH#EDr-nH0pFZIvySy9v+s5<?*XsVG5AZB|n3=_uFCRz3tTBSNj3dFe;ch5!!@LsgrRy)`tRnK0G8+T09H4_;wbqvS<r-$=vI9eSfn-!mQkLUU^lYS6<asCBR^@9#4fy2fzCP7O=wOX;?M4=j($QO|$8IB+p|IFbPUqxKPzCrXROV`+rca$c56yhI`N?DiE6MnK6jzs6^3j$1#Kh00aQzq5voui^t+JsZdo~D<5<u%g_f=M<u~5#WIpK3Mm3JBR~Mq5D0=G01gs@xAT?koIrt^uNeJu{11Rai*ZL6$T_rC{`{O8?9gj+$u5gAqxh`>9>oJw6l$u-i`TpjCn5TnS<<;}PdC^MBYsrWYypW9Cv^(rA6FQP4kZ)y3nhwP0F^Yy;J_>A6q*7;cTgnft+nj0r?$vX04`UC{Nz%-NN1h3Cdr!j|KAcTCxfkCf^3vRwk0d%L@)*vv<(f+{{|usz<wFSM$*zn$$>CA7Dj~nC<e=N;MsAQ21AgX4Q9bRA(q_L3mg7f7?gSvDWSI$ACwPJU|a@Mj0<yC5fWMFX@)To4re{4m^6ZQ0Ge8tsa#Mn%TRo62l2Jik^s{dkCSZC=>hvAk^n)ilX-)Nos3s7;J9FGB}KBzG(9`>7aR}H-5>_DjgO^UMN<&clcVd*U5ZP#7WnD8oO%J$5T-{C;JkB)6%_#O2#N!Y33E#k%Rs0c+<M7IEYaZ5MUNqzF2OA|WF-P$ranJgAUt1Jo&&d2XC1BVM@v|ob;D)c%X;?xtJaPR2*z1^7h&um5>rLk-Q%wo(~U`-*?ELv)J2|qYvvNGWKSKWgKRYO->5#rqo=z<#Ye*s9uc9dnN`dQLjH_WGlfB=t>ML{Se)KTYNG;lbuK5iHqh8L8e{^Th3;YPBkV?rmi6y6q5Bqjc2q|Nw=iB&qRCmL*c239S6g;<VNv@7-04>S`l*dGlQZZ^DO;#BO*eXJ#}3rD_Qu2^j+U*+&owP2wH0WqBxJodust(rA<2_0xztbcxcgaKqrp~0@g4S(qEAa&{HSHC2;D>^_ramo(zSS5N-HI0YZ_SAXcbsGW=z^WXKrDG-~~h0gf6hc`-@pp#P@jCq4!P|wTDhRG_-Au?v%KobmfdewtXqKo*xlU+}qMfBr=L1iHj)pDMtsB456;Eo~a0E_nYhrQX5Edcd_Qomjic6ctFS^x}jGB>9V@QTrY7!=@o0&n;wAo(1*%Ey~(Am3pug|!&TnBUzs@J<ctqPr2U!RIORx{I5h5XH7fo}$JlW)>#<5hQo<xPH{qfqj%PNwZ+a9Zch{Xbd5r}qv)0h`NRDk>h`p6i{u|Xbdq0hPLD4dg3x>XZZHk_)X4uG&tA$;u`ia+NxKMQ{6ThPK!MT*0=fo_wQMjti9n0vJ@Vb*?7j-3IEOTjKW_p?$`sa6)t;}Qbzb!&}L+2sklx6_=23yEanHRZi+tc8%sxc*<r(a<d*(N*1tp7~@OqX3w#2GjrGO?^2TkNpk^2UlLQBFu$_;VqwXYW~KUoUTX8DtOHu`yS;G7l7WGgS~!Yk6~DXt}q@`X}iKrb2M8N4Gw#e;28}#0Jts#sHY}+5FtK;)P?Tdp$5}YeOMCsPNS{vu1s3g|v)ChPTg7{90}F<)f~=zsmiP7m(1eEXsxVWB4WK1cTTR&@y7vfxA0L$W_lh)6K>}E-f=M6?yie{~;Pf!(K;*J#cSjHn0QNggPYiW?RTmCfQnFFh{G?sF7L!%r)^{C>u<0@w*j=m^Il7C%>SxZ7mb~S+d?y*>bW-^FmmCTEKgi*r9Q{=X(?feCDfM@WEuB-`Du;j_i8-1&?5$BPJlTkj~~1wU1X_jjhBd#>#WZFf0js!Ir?px2mO2grz&ij_IfV_yDBgl2-lTAlB^~Wde>KipE2b_yRm`SRicXc$S%9q1j{(Z-jYXdDIU;_OR7^Xqm_aIIOz&tO;>0%vVzBW`iVIxl;L*f8eW+<2Rzf%MmOIF4yp8)Q^LBLhmvsjE)QMX@$co5LzslE}#5G5Nlr_@;*2=mvB^KmDrX{*eKT8Ga^iA(C!1o{|4t)aAOb5w6_{Fgp2*kWJxot8goPPQE=Heo`nXIt8w>4c`QrfT<<g;l)wl+<Vy}hhLPK)=L40SE$WKM$`Hv$Y0|0UApj|Vl1z8}ta>!;=BtC;_|l*7y+Uh?YO(e9r;Ji$ujCLquJfn<?~e}At{OrRg?UgdV$op3kWL9Xkiij)lQ|Y<CKf&{8WtJJD?hM^<%p%^C#q5+dVJff`^7I`rk*T3R~4acGSz+X0b!&MgT()HG<eF{bcF++JF`_tjKKdK3B4yqmMttv8Z<?KOTn`B5wsg^bF$PKiA40-U+z~MGV1W*7ZhL@u7~e1DTrAN7ik8s5M%u2HO=42xps8l>)g4P1n4fB*NXPM`R)nt7&hh!-5M?gZIzP4YK5W+AmA!bmqxdxK_(e2P-8q9db4)<^JC6jJOSk;nPW;Li7;6L7hOlM;MYfR(VgJjo-K0e9qwD$Bs4D+N-#^qjbo=8F#x4zsZjPaQ~7yQQ=#G_a6i5{^o<8Ni<#fOUOTw8GGRW&471CW9a$K+P9m0D+$c?8jagi)7mK)p5hZcQxVFDND}JYT$<{z8aLTm~0edLJ@tPUd-i>OzmZi$~rbxW(N4*9w!)ZZ3$oWWU5Bp6o@s4&tdla=1TX<fi;H$SdzQt!=2T~32fdOKDKy0!(>P}^;X2H$zYKcg~b2yj-kHT?{aQ&ZnLM#GDTIl477YHhmBmfWT^bgmQ_z7Twqg9zL05^QtRlukC#|+aCyQev&^x1<oS}|j$nsW-{z*i9g?d3-4>W0eAQ|woLu>)mp(tNcBM=ArJqU1@PE7Y`=<9H`I*{q#@Zr|I6WCm5!vO!f#H@Rs^i|2pbY#w41knMqo@|tQmlk!VUE`EgksEvj!tgH@$56L$!$}MW2Vy>x2fG@)C#5MA;5YpLFK~EbTGK^;A?ESE@_*4D9J%34Xm6@SHFDR{es_cd3crUdFTDaZNytXR96_SxUmaW;#MzM31DOOB`)ZSsu&pZKC%t@z530S|ZPZTK^;OLm2<-fe?zX@3Yr2tifK1jOj$bE3tEH|3yn7_8QMt&_GmiGjA@tE?_P1#1~8fff4*hN`n6wY<rZ_+_2a@0uWQ&{qV(j4YMDex6S_5a4-qH<qQKLJX9WH0i%m!J|4JSEzZ6gPCtk&lSHJh{;LK<CY|MdJZL&>|>gVtNios8`&336V0iA71@}68lTofJ3YmPS=<|Nl-1J=^Q1iIi!BE^*aUnH^!T~vXnCE**&K4A`><sVabbS263)4?aK}+B_DGv<G8i2C@lqB&N~h*DW9m^H7#KS-VavJFg{7>PL`U|l0wtk6cg{(Sm`f(50k}4>W#K9&`AFN)ufohb*8W_9H*WOm_c(p@V!X|Te-Ze0glNYi?_6%%MAO(HC^~y(SI1(0oRqmmPIW1-_Kg{3Eg4}cY}N@jA}{^{HG(z$Q_1p9sHXOx?tjrQjTZM(U&#Ygm_Lohc6-J*j0p<fzCGN%oi&DG<JWv$5Q<TT}_;dNs+vV6CfAGMD4^;4VdNE1NXqh+Q?b#j>FKnFpJBN6KAMFWsgRKQO>_eq>9Zhh-eu>oYGWg=#GbVusy)_buBMQuGZ<B_ZEmyyTeSRhpLIGVkC)Ukl*ToCTsxT8vE5KF>+8dqA)T*Zdi~B&40jyw3UOdr+*~#Vs#-%ZI41lYXvGPkdo1suOr44pI8wzi7E3l83@4E(@KP3K>}VgW0vg4mKC?2#oiB%{17m011dbLV$1kW0u5wqH7W%Y<z46?JgXpd)j+j^iAEYaslgqGvQ__{N5Yr4(><k}n%L+8@nqjmo5+gYCOxLW=ABvgf;4@WnO%|m09fxh@?$(2lfc0Qq|THVF*U^ZK(a-Q+-hf))&nz}noI7vCHtZ7xNRnds+G|#^D)jU*M>;-mqG&(C|%68Y^KZ!N+9MIXEAtSwDymaP`JinbqZXh`vQES%8hkT(BNvFHWiJ5W5Zqymr09naq$`5aK@cUg9x6Qbm_@F@j=WT*+Q>tFeV9ILdfF_NuaqXPjIVj2*EP>YelNuxz39fxGI$NhEyAoUz`^;afl+aB(6M5_p~DYt@@JY+N^f6k<I;9iPN}rA4A^k3~V9%{art{ELWaF#a55}v*cR2jCUB9$QdUwJ%Y{s3`~oI@P+RK;G{W<L%{$=ZDd<mVf%P;_<tx>sWJs%CQP(?G^q+Q`WlYN`=|2&#KBU^VT>QszMelENndBD^}R8_uZ7MnNp*DG3RTKyx&?i~JOzyo%_NjeMcV?x5Z;!0ALn)j%9QVPWh$#gnpHT9)E;3Wp=5{Fa)K9>T?S&n4$^$@rGaomu#e0!lQo)Txu|crIH=ZKpeyaw{I`m&Zi{Pv0>jO4JEl90Fy(@YwtLlWvPd%<nMi;(<0snwwCDWu@J-qyMqFq)*P7<3A>OfIx5M(@b;L@-k(&)=1Q7eCJsntIAiJBEac4^PvnhuC>Sd&I79$R)B15OQJ<)F`v)y_E{lY^TG?&Mc(g8h2MZ{4jyfZ0Cl;!1R>c~S%Q(9O$1vEjMrTe@v_%&xOHTfN4IYdZ98ZG=WR5(Srw@nPgEr+F5@+#5oE-RxJ79@ZUlnQqUd~G{(J3>SOZ{OV#L$jE1l&JqtWvVB_fzi=m1SrZES3^+wH}Ox?Mo~}0ZL8dYd0daDMH+Cnz_^{6zoAcYN#x3~BQYRoWwLNgme#hZPo1IzOIo=2!fwMjhwY?Gf^J85(D*tIvhboWUP2xMz|e#iu*)iDRc(@@#CV}B7P1#l8(uJQ4BXjQQRz=mc6l|;L-VCxYl3*3t);<Gj3J2a)w*F=?o4axm~2*(h7CMmu^W>Q6Mz;FY2zdQflUmB;ob4NN8$C}(6qe`ol?glyt2@wH}E3XgG@!(b0blv+mLRT8%t8dwg%u)F`Qx^mN`%MJrjvu+DNq_!_u8h`mZ6e$#=f&0w{)kvK_#oXJG8|3KxBl33Oi#i?dW{T<D7`5!aH-wnRxE+JVgWWB{06%P>nKE2a)M%{c;i8wayoJ9tNOsrfR;q9(N>bvC}5`-Aj?hlKceItfUoeAhG<G`g%5XP0nnfux2mrwY|EKl>w<7V4l*iB9egP`dH?CX#JU^mWCgKWYs)ZKhkN+Xh)YuyuIpPNiyqGz>}%7vi4i5b68$4Y!;)Oa{vVeuKxppUbFzSZ<gsQ`mY~hUB#^Fg&x3$^;#;v$2@_s41cydr;Kk9gpHC(x_WJ8Zj?oOB7%VUfj(k3y?Bm>(Z+(vrdO|LwRIed)jUWTy|9eByou=x`vF$$a?&uUk(36CV*YCYp>v3-dE;U699+CI(-kizGl%gwY;3sBU@!y!663^F%$b0QqE@+uJQy}NZ$mn_Zrx|PZps@y-Tk{z)KE<-BqxWTV&}=b85$x9>|uZEhyFTi94hZ3OLnYI|<P90mKC$)5v+4-W3>L>k*mN3a>KUx}wrT&<qU0r>{QRvemqlgH3MEhs34UOSP8!?@cQQYZs-jiX_-$4JuYxtq9F<M@8nlEL?Z>VEr>PkYg7jUDEKq9}>8tXP>cg{0Rm$?Zc~3Ybtdej6ln8OywQ3n`6^gz0i6wAI`}aG%8foiB&85(p%`rO;Hpnzz_bRb16LIV1u_{7fxR*3$~^?m9Q!gTe5m1lA^#7>zxm7BDO(tOK>?I5y6&yj!QpDK&)uh&<ab;8s^1Uh-UR*5)dYUD+>{<)M{@A5<1<xBDWNK2zY(qaKci`LGbsVR=Bx|x@mCM!f;Z=g8D_v7}LlJt8awPi$7pNR~bD(+v8{T3NZZOY`>B=mDrKm>dMI$;Fwl#3u1FsKCg0v%)5FgauvtO+0)p<+ls<XRTEp_$V$l1F6l)VwUIkqc6tc%$_r%;FflHLTZ}34S7I~w$RcXz0__^2gy-^A068!6-hf%Mmx^D)K!w(ev!c^404>uKXffK8v=9!2;<2Fv%a=-NFzz7D!eH_6w(Clh^D*X~V#-cDJ@-mGKmw<=ExWzbc@Eik#ER#<8q<_cLnd{NcBoOty%L6f%RH}7A?Zn!wZ9aM$lnhYY6^%fI8ygv{uHKPrh1@CzK{qNER@|GP9cS>0@p4*jVR197$7ipV2(b^_0Y)qGjpEXpxUabJmwX5VzF@$z91M&jZ=8gxcnv1m*aKd_|oa^Dgd6Xe)2;~Gy7gK{M342!J#px#o{rMr3<?3)XXyR(g2g~rXU3|hu?`@8Xf_(%lGOYoA#Q$%99JD5Sk}ZQlfcz0wrev`Jde$5gJ?Ta9;;DLT_Ir&GJXgjeJ^yM(yibCe5l|_a)f4kajDZ+(kS2>?Y=@VDZF0w5j<P9!_CdyQa1CfEa1MaSawc--;_iof%k(57@u=Lcl+obfh^onVpRs)Bdi`EsQ1Dq(qBtUi+b!rc{;pWAXnZRUO79MYADwPb6Q<C(6oUSs1oqOS+#`7~enV3I_d@enZ6xk5zmluww!aD+Yv(krmMwW_VhJOhbI^(nA6TH}UaFIwSdYA_`9TF@leJ1Kw*vnwsM>ApU!EvR1w#gEgxlMlRXzTo)wTJ--J0{3*=(z~txBdgnFtu8>if=Oh_b6%-S|Ij)t4NiPafkjO=!g5B~oM3Dr+@Ej6B-v@?WcdrmL_GR}FG}WgPsevv53V<(Rr8L+(it~lfErI<5x%zk(HLycKo+$kIf^RO|r+{}?aLI0{pF(+CcDHszy<tD~S5NXU+|j$1zDqoK<8bzlTX+!W1*8`MV@x9&3>N|)&(-Xz*PR{5K!Lzk7JGqkEbqV8Y<`)L-8I8?PhmR8ocR!L!`$}QKr<iax~@`sH&^xj!`=q|p3Cl3RZs6`5a$?Du8^yeG@MS83WG9fIGsor64C<+g#uld03!=zp#fw;01MT1jWDhTPzRJyGAX_c*LA8)6&NU2Rpm9ZKu*_XvIe*UfgSv^6xjqL1B7ZJ?2C!JB(gusd_dM{;%8YIZ;N(rd2^~fp94mss!AC3xU8*g)6-xkgAa;Ws)-Kl|MIL4e*<nDTA{75MIYrmLJ$I)WFS#{`q{7|#x~=fl|wMk63cja;FeBe37ljHx=tBs1I#DeaUg8CX)}}sD)IFBDYEreKiE0g9%2`2p$2J(*eO9q!vvrLd?`F`ZMFnXlt*<Ep7yZSj<ooYx;c;ZmEtC_-Nd*RXbHr8E4xg=%^I{vR*=T1ONOhEJDzyVuz^mh><BBC4%-$!g@b_KCrJ}<61}Jgc4Smo@HO(2_b%&byfp?pw{yTMK&>l$*mTw@M|=ua-i#rC()ve7@=1+>nzJ=f$<VN1`aSv#UB8@DIYSs|bJ$+w7LP}0c2tW;fh<wg{UHPqo*w+#_7skwDEozJfc+R$qEner)c1g1vag!4t#u|iU7KV=MfK`f3$pT!k=LFJ%Qo>q#Eyd~q5W@BDqER^2=P#72;hYst@wsvrdwp9^Mx6$rmo*a3J0S8+on<b8GQB9Z#3SpuxzNewyoBipOdxz0RaD43Mwu{o%k*wGx5mYS}|*)tYq83wKqMjGu`_26pP0&XRuus$DttC6nIj7S*Og@Nt;x=;@4uVgBQ6Dy|k;VC~g;ZU(?%+QOLd-H5rn^N-v_zDK{4{xo)329dBt|62qI=s2m`BD&ua25+DEXl^aHFyC`}IdR?FcS35u2##L19Rp*Jb*A<~@wP>w!3z8j6R;pt)B8<v9WJHHaYGM>~n?XWUFg0<k6+SWr)ENLGjxQT<eSG!y|Cj3&vubCip3XRwgitCKT9yDh!VtT2Me&K}pW(>D{qi@H_$AqisfXnFNOxA}VSB?0d-)A26v;PO{tcE$b}!fgH42n1Hh&9*kl{J*e)xPqdJ&M2I6<2isb{+IWh;&YLR?1q9(YjLQQ4J1Wkq4q<{fA9E(=_OYl5<644lus+YWBg4todU@1eH9>e~I&oF^>-DOy^KodW^*Y3{-4%9KfaQ-vV<gS0K;U3dOF(g(f<fgSwu2<%TD74wG)yVfWIa0?a;N-Tb=fViQx&e@c`z#9eCXD0f6@WmVtbL}cp_P^5;q9*XszDrl?)OYz(I#N+OPT|<ZPRJ#tYspHxkn-j`yoU6q82$-AQ|iSe;Y^j<=v%9Y2&C5Tv&MEB>-RcVKI6LNn#UtWeia_`I+U=_zNggXs#J!6bL8Uk-aT36Md|MGlpr!Z^Q;<DEgDD+ZPAQHOlMSE)~ISiT5!{8mENgUj<DI)e-b_4vOlx9WQgeEb1bZ8?ZOlSfFky``@jA9O6U!}pDABONB#<Eg6245dmc!Xuk&=HtZG=<cOV!R8pZje*+&}N9~Q%w2#L^WOepYuPHb0KRgr~X35&8PJ`D(_I{vAn>|SIE6w9RecH1@EA49yl)4HJ)00zX;bfr1yo*`2WOhBSYtV!7UiUq1U#LZ;6jrLe^tK=7l(4OR7|J<pWh<&$(LxKX?(6LluWct1${DMk3B<VtOhY$>ktp*v(u}eDcy`rr^9K(%E4Gjr5$lj{G`w@I|93HR^HiHw?!Sc1`18W6&5x?^78L0c)Yr_ceUp_1QSA;UO7NZQAnps!UiWqow#MBX@+o=5Jm%DOj$CQ5Bg#y1E?@2zv_i}p|dm^H$sJ^PbefBpkUNMnVgg#}+YZC^$u`kUM#$7>DgG_Nz@ouN2!TPU&tX29e)~ryG5xe_U1M}ny-npGeHDLhbi_+Wd79$P^Wp@LBVZq-X=~4&(1p31T8|cB)6ojgN$X_YuO8@g>=^=I0=brj&G*VXdNGzA8U=6LbC0Wh4{wjN!doUZTvg^9Er~(WkdL$$O#u6k8uoZTpWn`PpN!$q_03ZM#01{k_5q4RKoAJA~Mx5^RQp9xXWC?be1Go583-P!k>T=hzux_Nh?j<jWHo~*_g$kwul?Kz(I0YTT|BYnR2K*TqX400tEp6kRJ|^bm!g6~^D@EHb-`su1sm2p`7aNPt=&LS=JgJH<1bK1It$kK{3~8EY$yh7Os6w!UI;fJZj&ss50tOGVv6Qm3>4M-uMO7%1YYgG&&3!<G2byu?-wPK}9)n7$YO1!9=qw1U1(Sf~oTLEF8k)r;zsI$vD&A_sl|nG7kiQOlFH`|qy%z@v_G>kHIyx1c<~(SCvs(>9dm_`I0$aR4sRshTc|y2#Lt(;=K6|3uK+XTk<XmV3v(~0a4p}<caz7X6qu8f05MVoALSD+})35mhgr;M>vWxNh+^SYqixv_h8z>w&+%|(np;n(0=(;h@b4fTnb8x5Y9_ab6h9Povwzv~9a6sRHE6}u`nu<!3l<mm$(9NI8?QY3`*@`6Xp*PDTsxB5zJK`3XsKU7Hg17F&a0F+?m*qy;pC1e5cP$rtk`j=XhrSZ(!rtVM@2SWA@*phQ*sN=lKh$80cK}Z<77_-h1NJr(n}Dn<U21W!M+5P?TdWV3#y6H~w%kAm0){Wo-<KrUkSor!^!7fK`D}d}FA$?Ql^xlkIa+|d0_Sf9)r`!(V6!X=F}-rr19eAsAmuP75TQG7jk*Eq`xcG@bKrHo=Z9h*@0wbMMvMZ{EARtqe_zKK6<?w?4~4v~Ww_uQWCA6t1Ts)OP*V+C?_u1n1yTGHAaEN2-bG|{XXex2RF^}xyg#f$l-Hfb+GtSBe#dFm4SRbv;HByypfAi=oT8G;8parwzN%L@qt01USV=lea8zc&yIyT$0&8m)61{<EiFb?c&D`=TwL!yNN)MaQVbSn5X<32fMeg6ML1e|(zN!ExW#RYO>=r%r#i5S|AuyOx+u1m<F9dzp3!L#|_yZ@qH^;GVZg;;5v5b$E6-9uR%<XKeaW}XZq*H-2<zjSY+N=ox^D3ZWLtDnchI;cii>ss{L@i4^pi93$BYf#m1=e|dYIbl(d|*^ToPo~u32dMpD^rb$rJ9UqwHu4uIa8-j8f`fesGbt6#>^O|&mqtj+I%1o@MAj{V?#<JASO^j5f_XP?T{RHV7nC5tbK?sTn$-pK(Q#U+@HWl0^{wQKmuV*3RCI6j4ig++o@WcsjB%&iU*q}(+An|D6O~XJ1`S!-Vn!8w7!u9+R6+QX7AH{0JfI7)*@h~F}}x(Gft~oe;ZMJvd9p_MjQSQ4=_-=@bZ#-L~ce>b_JxDdBFzXL`b;&S1IGXLm#7U%l7%_`)v-uR;Z6O@FT3zd2w3H@*h{G!8a5@E9CzHcayP8JJKrma_MS>gPh>ORjWrjBjmns$`9K{4EFBh-8lZbI$d*}eIvo&OuIhgqSt!Kw2>h#qJDU*|G7RM&v5TDzS%e1T?TYFr0rSztZA_WTtxsDWIzhAwFBWwdYMjgTs#0i06G8{!y+CfO_}`$4o`7@g_E7*kQXAvo78rTXnTlyX=7GazJX?4ljJqxk$A!!3=`j!M|~_zG(}!ddBWeC8B?IxYRF{n<=)P4+MJl_E0DbG`zhfzVMvtF=O5z-g8?m2A$`K*LDbGLoL?wkV^$dX5K^!<!_RtC0dnu0Wjkh<NQ*x@%&leNg;&(1k@>l1E7Z+*)ANjNt=zIJOR=1=v$U()Tt%CxrwUI>X<s&)w#P!>qvq?GB4}Qc2rg(ApJ{d?G<S_`K?=U)3?U(wO`yyz$Jy{K3Koa(zpeY|V|x5|+;X?6ZY~;;a&HTSb*N)Y+CG!Q2w=DgZK8&ORGxH`KyzXUnUBa35|KzWNg4w%EN0i~*bf0^9(&iWVgZRy3%>+M{(U(YQT=H}3?58GY2gsj%`N#u4D^lG|MyP`&wp`i|M|bw|5Crn|A|5B1Y+mL+G<m4BLzaiR5rnQcJO{~xMJOdSN&dLw+Y3waVo^C{do>B13hP1=xH%TF9^fRT*fsQwCK@)1CilwwG{6+%uD#~gO=_a>MHb&>wWo_Q6W`aor(O(Wa40%N4`Ppj|>}h`8Ad%Yh_Kp??A9#Y;8UNH(W1plXyM5bE`_ZZ{N3l5!}?i)G3Y0-Yt5#{UU6rihyk*wD_f&R42Uazi;C${?I*B-9X=3M_n(iQz^Z(CgjG-I$Lk8M6Nsr`gVRMOKlm-VAHH<D^Uj-X3IHq{`Y0tE@$JVBbN@QwS?jTD5@NsjYcSAS5|Zn;hjg%G-p?01)aCgNF@E4xd>SvqXwCjxk!*0`e#H=O#YU5rj%oyjUq)sSvC&6&Mh6!db{P~l9;~vZP4QAiC?w+fBT+pl`uDu05@&7G?!Q#9ljE&Vsg<IrBRoDQ&1Fzi4UK}y)c^^`Au=o{$l7|*Uu|tejf*?HF=ts@P}l7p@$x+6RJg$VgsG!KJej)rqAe9PZ5m$gL&Xl<k$Y`Q>65AoLSb~QY>z&*vuFxD4w1W)+NC!%G>tMFnp)PoYc#B;6%g8rKFrCnXu0TQY%tff<U%&S_2thT~@~dVzw^mI$L=m)jdmcgu{p=KLo4#Lzo&#uq~Wq-Dy0>(=1WZZA3IL@C{n_)_qNqF_N65biEUzg^rQx<l}D6IGd7LdIx7VVGFjAlVg-1y!cmCGcG8;m4x5S;UIM(kMo%VohcWNB+`C+V2|`AWQFNLgcWTAn&9Y?NXBosKFO@DK1Lfr5)*YO5pPqzH>Ph*4y@!&57fUG>QVEvm@%><$2E!K-bZ|~#8S%k&EgB5nZ~zFOVO>+l4)9UJ@>&awa`swNQ%fo{PgqDNEP$bbLOyz1L}T=Sfjx`2)DZ@3Awh!M1<ZqcsMIO`}|_oX8us&65OBWf_o**_y)rBvg}K*DTR5hnld8-WGZc>?#iPLkw#JTN`)0R;@sZxiDVM%aONlCNEKfNe0@4|JnF&brBuxg3~ArSSBExGx6diYAd;NUEmRZ(OM7?ypLOaWR))q^TW1@V0M`uhSDD;~9OPbE!uE(F@mE8w&%vPbb8W;dJMS3KpPELKX5x9w@Ip8B(bt`ir2heyCa*SBMPQq2z2A!1CmwSiXn48%S}E@T$}6)jI|h_lEum<lIEM?`#ac4}#5e*<O5kVpINBeaSWc&QyrI_8ptEBCX}pREh;F5V#w-a6(d1*bOTJJF9tGd(=ON4vG$R8lJ$B0%L6ouKnqui2H@A5OV{docTgEwtt^n_>WecdhP43FLJeua1S%DcgA6<*J`cQ*)r+$ojj7=;;`QtDujMWdXIsFy1TZ<nq)3}f~)wb2{)4z9`fC%R{!j?3cWoTo$(ei+98zXqbp1ek38rnL_&C=g-#h&he*E!83+iXSIE|05)<jkmm6TMZrT7V~dz_eNT&5L~ugaKm*6z^#qo7x`cQBy{tg;c6CmaeD?GXb|mT;Id0Uq-+B<&b?lzkG+JXIdwx5pTr6RjYBUhL>s2DBIoc^h6FU<NW6BQBeji2F4s%W!DbEme3Pr#_}*4QCz5zc(q$Cy2`5WQCb{}c&j=WD+tql?MI5Wr#9pv@f8?r(stH|cJ3`ako*T!dr3bS(au~)=mXwwaBeH3BHXxug?C&j7Qm>{SZ}=js^apoR_xsShI}G)(SM2hQ{;jUI0F-tCTK#!1V9Ool%-T2m3MW7_&;A-Q>JOr%$0X8E!(m_E;N0nIqnZY2h8|p7n~SglD0bCoq`EHA0SW12HddBxGJ{gS|>mk9D;x7mIgx#?9!_@pfmPW>#HTKYD)^k`_%YP707+#U##!y7?Ne4-3lY+9ajlD3=F-`#t7n7Tqh@#NguUBRcrEZ?BsApKTtEt_J=6Wwg2e>ax6xsJvF(iHK4KJ>f6?onk(S{ghN#p(hD8Q)Bn;ocqm<X67TN*9H|=Hn@(Qwq4BI>Jmpog9z-awrJvPD$2m5Amn$zO=uogBdMgK03g^;6_z#6N5k(zxwMxtfeNg$SftJi%7j;A#UUvTF%B)@4hl0%Ehy;3BE1yb|W|cV_shsVrCp0(4Wjs>1L0$UfkIO06iRD|>sBt2ch=ReVicm)z+jA^fmtOlqx1=GYv8+ipIqczn^W#1HL9U|MY)FM9XOPhzwX&;=iQM92k%QB{UJc*t!z?D?2T|^6p27fhuxoWz_wZr>SXN6i6}&hsyQTvUmtLx{z4a5ZHPZr#Z`uXN!pYaE%8?q_rFMzl8$);4&d1%J%5hma35Z`e-|TgfkYSo@k`?(uysK)EtRJI*+A^JADM>zwPgk>0>sB=-HZmhcf;Le~3QBxA1qux(t*~f{olCv~_MY91@~hE0LbN^x3m&LaNdeT309s^N3k;y89VB678?^%f=LEC>umG?Cr{QH@psELwMkt~TvM*C1y|fv+fQh)*NFdr|WF%o|#7vWTs+6P+AB*SrXR_27JA_7|OsYKnAd!e><QHKZK?ea63?=Ch6I6bKyowa0MzWbDt%WDVp0$tDSZ`z@$4LBH-WWI@>F?MCe%CiTMiJFm6wA#~(Ge8-R3+U01Eo<@nAAk3q|yW-1prM5n)$&E#adNYD~g4VI{vDmZJ6rD2_z5u!(Zf)6zbEn14?xXAwd%*WmG+5&V#%i#`ekPE;)4arFxl8<d1C*!mz|p3AxA1k*%U(H9m}RVtzK&s+CtKBnOpgHe12JevVd2Ob#5g$s;DWF*Cp;h=v=w$F(s!MKm(Da1GO5<H!myPl^%=lM9}jDh^2+`=7mz3NS_Hwf^xupH0Pnnare}^Q;Mlo6-4B^MsCq&6+_R&9GFnoQD70PRZEAbkru_MK-D4B%zgxAblB0J#xn$jA2OKUU`ToV7F}lSI-x8P;#oGakF#S7iXe;at+l`b_Z!hXntu)J+ff6UQ{&7{!hb*zD-F{a%Y50az<B>8JAuH1v?juIIG5lrW_%SMKZ<QqdQKQO~Yf6l%6z14RhS6b`yu;c4$*jVX~L%M_z}~PD-0q5IG&uha64isF<<jH!;NIHYv)6n^2hvouoV-mY<rf6M1dIs$NlqRVvRSFJa9I@^Lq=kC~DI0CCP&(dDuGjBhe1;jub&=@7^FhE@PAK)k|eTw(;2y7i<>sbMn3dLijO%N|;Ri+J&xMX;>tX*0@nyq4b&XC_6)fcGHqED5vDUXM`_BE7h7DyvJFnJuZ<^94ALlV@?I`Ojs9<{Bx{BlCyf2>~mhm2YMtEKN%Y)r(Ftld1D?sSz>CJa0%DEq4hKs*on9NoY=WNgjSBp^l2E^q6u!EOA9#P*{6w#2X)nS*U}kBd_Umf)Efe3rU3&;;NX{0pkGkg1nB1cuYwHof$Dnl3@)X2rzEh)d9yvt8+2!XM8Q{*=q4nZo)cE*)PGbN}GbQ0(Uow%ui}0tvK83mz{ea4WcWyC6d@XWGI@WfzJFFdX7F5E*VR1YKXbBgomKfPwk+m*qQNbt^4tFvp3U5MF{R1MZ~lm#5ZKjQCVwipH@z$mj5L#r|QS@qb?sFcfT13$vA1hP%yFGo1{UHTTFV%BNCJ0lcOD@yVL;;U;)r&)pc6;qg;lCMNBPHIt|A`dH0m1bls>}K?kw_m;Y*{Qp%`U#Tsb0%^uMg^mJ~Zy9Vggp=sfIh=V>Z?vzfc;04D{(XwDGCjrf2AuPSVTba#(?d@vrndd3c5a@B>9Gq^;<4P_ND4-oM(*G}XQ(9pj_3nN1C+4jw?ENnB#I(Q0<BaN>a3Q}rF#C8H5H+0NSKkko5Muir$_I@N851zx?w-LA;*w0FkgW&XIn^_;ZpxmR7izFPS`kmLQ{`ukbVBOAO^~QP;P(|N^}JCL*DuNiE>!a_t@mpgksIu>uo=I%mmh~f*k%+C?TZ=eqYHwY9Ejl68-Avp5kvy@a(XcT4)Xy{*R`bB!iA?Eg?Fz@!^N(t^tyV(VK!&KxPJ=ffg|OEuLp|EISLjx&n6kx3J`u%yTxV?0rk&IL5E_gWk!Qkn2HjD3x}ISu8i{(f&Jr04TA$#&20v{%##e_y`;LEN`teUNXT}OD+Y9p!5kWc(EA7YwzWUnLvS5Dmgk?pIZk^Fihv8F$$ZdHA*MZU<F83igTV8E%kp{LOe=yBU-FX6nI0Dl>)gCRgOOGf{}SAm;yU3WFOtH~sOfJjb|*q0DVR$QbEZQ)$1Xkpw7sRyXk)^~@9NS$S(%`ON-|i<yBRA$k~O}?@c9wSR~^O)v9P^vs*o>pZ}*q+3zE+Kr2eNhT-^Gtj-q9~z<v}Jw&-wMRFPb(g@FyN@9=cct~J|wB(Nwr@-jCxK8hv0<k(d#lemLm$GM202G|LC?9v1`W!PWQsWiT|MCR2)0d%1MX>QjakLMO-asnwZu#N!3W44x71R%A+nF?p9+Q<ck>E*8sJb0dKej!x>`xdM}aZt6d#qwNs5nABX?Ai|8W;nIp19IsbCu~Q=Qg|LKU-qd%!x^5J`u+r)jTN;F#?zpinc|otGA>yAc`w1V8cU4PT>+GH&!$ERT~_g4Zsx-LfKwWpyU>5~s7S8Qf+StT5!!41hSyZGT}d?Z_Wegi+w+D~d*aODd?hLMZk^3HW?Hhs$ySN&`$lgO)<6aQoZLzQY*^R2o#(~xQ<%&mBzV@!npt#u6#lv*6eBG<C$>f1s&svgeJpfvQK=4aor)XdLpDI8v(&^)0y3p}fZ>0oDnES-SLp6_*tma0I@JdHfrfEPwKu>>AkzDD@F>TU$2WlK5YudDWq*DEZ9}HskHkmm`V6iqR+qUUd6_{B?cB8GAtxiam^@!i-=R}d+78|uGAV{K`!{!@1uzR{O<6<UHw(#X110=ieN-qS&Q3sM6e_bpUZcz2+ZK7n-Cb3UYvnv&Rz%MK^uh#T>`9of;k<!vFY=%l$AO>H^H~B#CK?_bQ+ZQ*4m(C(d^l83iR3%L&7$cCO&KjuAUzongWsBFpHC?&El@YRE-52%1DYGSnYwrfmTh&yp_7R96@gL!Zer_l7s52@{_@SmNJU7rIDp`5*F=Oca3FBi`(V}h<W>g@4^5jK+5#3(Ps%JgzKumVWrD8oyuk{R9-KvcVHNH@&OfoJ1|%0!`}_xx1VZ4I8ECl=V_R^k{3W)`tjAMUViBEa;8<cvWm^ZbF4reSP&kvNnONe^7~0ot4`_{$#VVbT*O|SO1?4eVETg%8A=&t5r>2h%J{*nzZ-V)_7>pWXzyYQOFB>M<<LIT|Ub8+ZQv-RCat_Uazg(c>Cx-vcppb*7qOaqt=s0zLALTHj_lErwFQRh^e^6|uQ;fE}$7T$5-l?Z)g9=|gj-ECzG>i^o+bsdBh0b5^aH=OTY<q#N$2si@(khFnyk{t}G?>G**3DoOX!ja^zEOGch5qq6U{V|#fqSc=BIVxw_=0W~50#W!EgzPo)7ESnQZ?}cw?kL+uFYVVk)b@-THVAI6X&`s7lp{nXdr~i#RGj!v%Y|z74E#vNaEr!n8Q3SaHpNPuoG5xX~5olG!d!2Ok`iJhWK&zT!#e~o;9uswnfYv+ZgAVdlc2T8}p7%p|T8MH2SNn(*+*8?JSt!C9{^Dy9fa05TJrj_Z(+Ufvu26I}*I)J{(k4xnU}^ERfo@W%X$#IOn=y39Cj*MH918)iU`{dGOzoC7!)YQj4GuCmXedzF0+Tc!k}ugg2OhEmBq#)})U{o-}3fuhOg!z&<4*yt8&@oMDOyq)M^zP69JH*%}6FQ@=$gf2yH-W2(8bh-@2yZ&~}WgsRvR|1k~;n=L|V7%@-(Z(!4M4<33?Evz|<_kb^DRx_&B?bJRKKl7N8IWSoxs30UUvVK>JcRBLs@2L;`?n<s9)Xg__3_2oQpeL}GAv?5l0o8pwZzT~{1#kBfmn6FMgJk-_AqG$+f)CS;BqZt!rkx+0(9eB@LNPUH`lY?8kCbZrh6Hp3itd-{g1!mB7YB~tDGlp$7bq|tV1b0Seu?2kTRINTy?y{VFw)!7gL=cdD8|8YlyJi`oT9{LKAAP?%K`(9{?;y&j;9ncUMI#lJSFUuXTPbX2ZmWRX`UtZ8UzbY^%%f-PFQ<+nAnIS5aR16j~!S5l%C0;U8p!*oKVLVfn}fmG>p6j4nXMpzURYfoDdedVb4<Cf(Wplw*x<FkN^;4Z3_!`3TfjE;Og=9^}vLaov<*+ophD+Wes;cGLh8k2YxM7F(XMRp9!<SzC*LR;J&boLp;%k6utoH`z1JU*<b$YQ*qYI^#`lsVYR1%Tb`pBZ6u!fl6KK+9&XOl04D2q?q)t#n-+V&V2ifv9l+E9VNoQyss&E~_hEy2$*T)Xm?gj^C>S>$WR8=?!KSTiB6%%7&5DtenLYU-9HGmQ+`bl_?Ar6!D6{%=k8tdB9s%?ql~Hu%TGFC-hPd$1x~o+!-T@&ukIUL-^edD4*K*Z3LzlV4H3KZx!H^@xZ&yKh({>VFyPvRHRzgg1=OTq6V<Jir_cgPLRPMzRycjQy0J>Gg^ZsAylxt;>_MN)axFQDjZ1mLafdTI)D4O;l2;0laTcP@*=7{wv8Y6=n)Zk8Ot2HhkwH|&CWzM)(XP;-kb9g)eF852wo4gcLs&Rj>1LYH^in^Y0P3Y^ZCZ5IS$5r3-e7Qiaz7ChIwRg_0Sh04Aj0=f_E-Pb6-UwiwchjT%+WM|lh4DCJ_#%p}kluAyCcJ9m;91Eu>Wz&9Evb6l_XVUlOj6KnF=?nosCCQn4*+LBg-goW3;f4vK=n;E!k|TWA0%k@N4a6MI4_bie>6i-VY$HYK{hS1j&`ghNW5Mi_m+OOO4@$JEZqH|8w6#NDu$Ru%nGrXZHMr>%5nqR&&MmH{hhFZh}8+?3S6Bs%PvS#a7G{>T-Ak!HI@$)v|Ptu`Ys!54J<coGCpLy%Sahkk!_iIhc@<G9tT1<$EEuSddRoj<3ky8V*@;l<J3V<)A9?um55;bdi=}`+2qm`r!z}6ErkeVzVzW-`JUoHWYG>cd>(Se*JZJ<Fkan4K#lKh_?ZswOi!yyl5D<u6OiDo^p>TZyG=}_H2w32KA?<H$r+p_3T1GJ{q_EnGD_x7O_uBmT>A$t9doW$3t$*oAL;Om1%4krN737Y-Ei<^PhYBw5$aZSIfc9U%nA36BK$)-b?S$0sG-Eb@eF+!k`#$<la0iBJmHR{tCfN!9<l;fra<Y&c2=+_o}Rm8*oyt-dXNOcMdg(X_`{1EroI9ai$j||;G-hyf75?jw7W6QtuJroTjoQ9YJLmUWlUkTWol>k7bPQf_(QB(XN7@qt2w~b%$5Mxrs1gXDhK~RePQFk@Ud1zpCXNKX2a`wu0A23>W~K$EXdXLht@tDC@T!9yGT%GkP$<_;6FgVv*^FPt5lJnA<116B=-a_X<N0(9=PBR55dGYB;E}Mf%5<*V{CWDGpYVTfw5<Nf`70z6a|Z3&7}`B9lco2q$>YmWX98;HNc-=%h?Ph0E4$3d;!WQ1UMGJABB$d&}cYYJB()!L{w565ul7%bTV65#M>M_p~Fo%ewnuADQyadNv0k8DY=AJ+X}k3O21tlBGBNpaKtYoQxi%k@f{C?wF7M_zH}dGL`)!|VfV=5UTo><laY3lKo@RS1MObRUnb+EKcBOZq4C2dd=U6a68b}OaK@RH%h00aC@F+3(`D)>+I7!>HE;&NfZu<j^IM9ysAf<xL{ABo;fQ!Y08^EM`IM9ggqNh0fHKYQ9ZGAcmD)Qc90s{ec>a4SforS-pDkk~^ZgmhFybt`qTc~#vFbtspsSUls|8hV34c3-KOg;ES0c&lY~6AN<l1eq>n!%24)>u!(D61Rp4k4#XZvA@4JnaL4gOK)_b%-HXdwq1So>G@6JL#+^*KV$p0t+W?C~b3Vj@fMra8m4h$NrMv02}ZUrJPxg$z|GgD<cx9ml)$)U}5F!{5nt9KgalECfoN5I>e`K#WgEEipNhXo#TL6x1l_LPewkbOxmbfFc+b4D={hLpU{Xsu84tr@2PL{eR|*-shU<<Y86^FLKy*6IjCPdGXVDgcK%ZBvi_GKWtOp3;Lk<Zf9~J0jx0Dc>kRNnq_+8D1k2~f;1zbj~wZ2^6co(Rvw}y{AY7vf-DXK7PKiW8QT2#F=_t^bS9<g<llLyDU}61=>34_h@2<%iLl`bkV!G4rd*>uP!o_`%avz{g})6)DudIav$WsT1G~E2ilLJgDF2$>E>ggSSSt=c%qG@BhY{oU4Le|soyC(~2wUTxIR|iPVeS!R8v<(fJS{`uPH5ByG|~^g%+1D%*y4s602%_2XYDsZeHS0`ok#lsL=05D;?YVQPGbhD^SDE#(8}H!`MtUFwbtt}#uyMrcmdS{!vd%R7czK=IC#qsGy)R9fd@#?`4|uJLmk=qsykQ^d1&64k<6N|Xg-=3pViWei2hBU_4ho_l1$(SdY~og$v-?)#1$zNf3?1@4(Xj8-OIO2iRq2FHm=e>Kuok5xwQCe6#pp%go6b(x>Gr)Oq&(|l#*K6fN+?=L1i-k=fA8jL1eM~2@E1Upb`g0^er6`2H?<eN28IEpK?%le{#+_XKC$p&nMHL_E60}4G~%KZ4)AmhY16Kuy6rF1c`(Cji`*=Uq)^UhXTvS@wd@|DB<1<zF|h{gb3FMx}Yxj2?KC=fLQPlbtH<=hy)4|h)4rWYrPU42v7h?@B5v%-U|^4+E&>N9#aPbEQn0F)4dxkjv{A(g@^>d)8fYOK<9&p2^cgkwEx9z?WI0705L%Xe$Oc@#u2WK<ekxjzT-iK2oT!7B}>$Q9dKZ1<eam=2;7D>9(-Jz)<Q~CjEtkr=b}OW1|a+c4-E&`Iuy`}P%I4W(+e~nBK*(+7Y+UwFd?Ba!6^tR5bbDeU;+{v7tH~q3L)ZP%E&ombfhSD0fKuOX7uOqE)Q%-YTwqEpbdiIc;a7=wPT8(YUy-;3bZM{5P`VT=huFR5MjauOW`&0E0s~jc;0h>A~G3r=uWHm<=n_hqtkJ<U*-I2Z-0}sC$2e5tN0(%a%?WFr8!%TjIz{T;%SCFX-ked!<-=afCnP*fCx}P0}m1!6Cgw=zytaJA+P`jA{3xu;X#7P`^M3TQUahM00?A&0uGoU(zu*S-uI8H&-oS0r*hg$|F5K$Qat6Y)@>Bgzc+e2BbPS1^<tm?F1`Mo*6GDh>9keKd!0U>f93y;sAK#0C7#!#e~Te?>s~L$(N}*f>vc>k{fJJlSpNL^?|-qSHk$v~fBMU7-|PHKaTGnS)>e9_*K6@pOlMT<*XbU~d8tSEKBm&;^!I6L4Nbi{JF%4Uc@(FN`FVcr(p3DJ(deDl15iyCs%1w@mgMO0`8<SLmZXqpZ~W9~v5R>`l&Fuo3TcUhizd`6kEUS{cTa*1H(`&<gE@}F%WKZui<HzJ7nV5<HF467ihCM=%;~;GGiUa=a2KA5(pBP*tX)TO7OoU|{o&9Ar7cNrM2dNQcoZFGPvhDjmN{pELWV4)HA*kobn%aejaEQRV<`N!Dp^`i8QJ)=+HM*Q$X^5*WACKh9DjV~szl+p<-OWMZKNx;5tZ+s$+WqmFS#icWD*n|B@}JBR4t*9U8OaL14M;Pr?;PuGKUgWVoJI`?1z<3*BE<^Hk*x1HvK5l8zF^MT>iYf>wGBa5yC7z==1PX0aQVnb0t3&2HWNA+QUY_B$PA6aGImLIXdIBHo9|n%J`@R5-Jlr^dqYnN672eup#wahw~6>%Cla}11}Gz%9rOk%kwhS9xZxY-u|$xhx=_?SUy&Gy-MP)#Y5KW`O}%&<?&or#dED;Fm1cNOtHQuGQ^sI*F;-2(-gS_V>MxeV6eeJ3T9!MNSEH}#Mr4SJ<+*jE=#&P?&`Sqp+3~3r3<W4x=bjFqPk&EkHg@ml3*(4-lcvhj_*TVp0+&Qs!GMtNT|>>69zKbnI(uokPs_S)K%kqcSe{m<cRjO@fr)%6{%udg=-L^C<bHZF<tCg85*M~NQ-sCp#?eJxgIB8F$1m6unQI>BpySRVHs+oWipM?5*Z9omT)L6@0z^Mh`2Jeh6A&e0qWeH%;^Zqwa%Md%Mljhw2`BkpdmO8AyTrg474&4jS5<`?+|Iy{QMYUt{x?pc*4eoW#SStG-ni*94@twS<2ay;e{8`RfTNbTLA-2Ot1*93m7=yh=T(LK%BJ2mNI`5%|_Ir0T2%iqKI8k0c&e>Ft8Qhl0Pev0Yg<q0LhRc1X1fWv%QUsy^7;>jsB%YQF?3G)&%q_11Xe>d+goU@4DhzG3Vrj>Yf|*C^mCfdUQ~0>(9A#9E;qh?fG6~FXqmjF<9o%|4Z4pdcD75k7{I2)9ydm!>-Y|gW8l4;;u=C?Okgdxk{BAt*Kvac4M4}cEJSD<N;)kqF0X+ZH))@Mu^8VqqLdX-Y97}QOnj>jcvII80n0Xb;!CpGBg#~Dr}It^d4+Y!69cj+Kdxg9_vyjicvFZAI|b7;v;nJ!T})ou3UlDTEztlwsu{wHL5!m4K>S_OXJ4RK;5dl;im7gt*hj36<BpJmJCcq1eL9PSq)`LwG7n_b~+c7>3mPTkH6_FTOAArC5S_Ytm+%11dV0WE(lTbtdho$5aP+N;%>wlwu+6kV#*Unu8=$w3(n?omEP%0E*Xl*ClU-5Sa}sjY3NU<?NYZULnESDf(DJUUkRH-!s!p`jhbnV_es~p6y^vAnOPt~a|RRjvll~mCS*{b*c;$z_s6m6bx5Gm8SkjG<^Nx<_E)<5{AJeUQCDMw*?RZ6-1P<-Zn(zxH|9@s&VGFJzUnrY`=<I>Zr;CWYJ~P)%t_44#Nt?8m5|FrtqT<$B9HF&{d*K2x(K?Fy7#Wp$*6q#>bp<;S*o~3IZIk1(N=AAmUFxRo~7qAzDt1=>~W&PC4Y@sf;|iqhnAPF8ZsKxl&0jItAE7RU#!(*y$we*Vj3lkiKUA^KDaN6j?R{_70xDsAy?2<8ePkdI~*;Nuv#cl;G_NI$5*X<e<z&t(%2Ul_fd9{dzOpO7hNfp^pjzNVW>{>)gNuTM1d%I#tfugSfdPiv3TUB%D}*ECM|PcbS6Az3k{WlTDB!aLCvQNl15>&Bx5+8+>s<ylQe3gBrTzO(~|ZYj^_zdmA2484%w|eT4YVOXp90ut;rE!$T_p%K}DnF&ttBj3N#ba5aei(GbSUs=zbN9h|uIqmdF$&K}CRp$_<KVv82wD8}EVwjHyE)7a~Z+iw!IgL_x`!X+H?dQoEFz^eEwnu*u_*yV6+5q`|73E0~i;Qy{?r6;oAdW&^0gE*QCiL%Y0M#+5N`K5dBp8jWo=mnL%bAI-gM&2MBHiG;yOVD)H~q?0MCvByMiz{nAZb(St$+7l_$G)=A28Ql|rISUImS(<8i4Gj%YvnZa60xb&6-52Fiw5D*CqpAvWI2=yZ6DL!g3u@!2&9h7!H*Fdo{w!kT;moz?EK^WZrv4uvpUn`=voO%I-gQlpM>$U?Hsq@T#t3Za2%~xv(VO;o;NXFINU76-{?fdEkO#TA_zPaN710!Eo`p;Srn@0!h(jkQl5{?Sa`I?$0v+=S^huVP?43@h)0rB#XQc@g0WH9{uE|xCq+`)>)nENq_cV1n-BWiuOOr{vF3-9^jiM+@0;|jPS~a<g^CXkAoM-CEgQC=wOt7o3rp#%JGhx>RCumXBM0G{AWa?^yq9&#{F|{W{)Wk%wiwwm{-qn-_Gey!><NeVdICxjV0b}_IK*9PbtfM%YCOu7HzUZ#(^%TYEfrGB#V8%K#1qkGEu8ZSw6>OG9dR!XF<8sX*rS07~nVTv*!N~(T&B=JCu2P#e{qD_KdDF{~KfRFUDY|<cU9*-wrth(jQsNo?P4}0P^?T1j8@bjOM;G|HgZH`y8?Dx|95w9C1=)n8*|bJV`lzT>JldnB70<Ql?jng<A00K+4mQVJB}1Oe`gHoFFPhQ08S#t!H9MP(-XCj@nTr^uS;C(s8+@T>=TmZ6!YX3as~I_jc$g)q^c0L$vj%_y(?9?yA`(w!BB?x0ld#zb1cVD!3K9jhY?g!}sEjfU3;+NKfB+yM005IfbPu##MViNZga{a_kL`ShMp)n0ei}Ju5WmF2fz5<PO%crK-|%mp@UwPeRWZhn9J=>ft6Uy;(Wgy(e6#c49pr;5XZ$YhAz8pW_3&EZpCOpV2)J;bzQ~JjRkVf9w~|I6W^`}@irVJZGZ`&Yf#FG=!cnL~QdY8`#JIUNL`bO1>T*7_!Tk^!vN-wZy7)x%;x8+6UW`~d=_#nOZDCD^Mf0zP&<bxZTc%rHGlVUd8=p-D$-IIevv1{-N&b4_Bx`|Xy^~z+0?{ca#NDuZ7j<a1Xr&gBWC(WQ#x^u{(8}=$p>~;Vu??&(4nR=(PC%L|%vcU4v+y>h7ftieR<h{9Azf-s?EXHevYiO`a2AQ3q@s-|>NzcRF~dUeYM_|NY>OO<itUI3G|p~E<gr>Or9Rs1N$=4UGzug)xbdO#qD7{UI~8laTG_*NrS}s`JW{I7@qs{PvUupQeRV2mDpYPKhJll}$80S6!$ZtYzScguDn4Z!$=EXr&amm29_5%uY4EuADC993v_zDee-_F}#%&yi`BPf77ErbG^t;`KMyYQnQ-D!h>4CrMeJfo|A0Z+ur8a^jz(iI60X{_6;D`&vk$vN+i9vjD98^X|=03!0jkhyfWNX~a>;N%AWBQi(`^j*10Eu_QYGg5;Gu(;_v>>P(O>w$RL<erlEl#{z$>g`TEaFrdmqtoVcvr*+NL)<klAW#7JAIXOV-2a}1g{!rGC9(dn0->#<%wV04d#=bWU_vpZM#a&jrJF`eCb~d1P_(WMn+7!%!bk~@T9F$_2nsgmKdSrpf0LghE%s@Hq~`q0v{ALqb2=p2gz?)%tnGovT)Eu1l)Vh76^JOj5bJf58|^nQm!jEJvVvG1QF@FZhznkNhL<nRCM(C0g)_N8%_G1Am>PUF+?h%<LOS_BcOt|B$HPv@l%yaZ%+atS?Eq<9P}_+2rAB1eDJGH@V0;?Z!vLY6q!B=J-CQ_z}<De*V9_?z$s*qv?{+SNDSnG9!-)KtsV7&mF9Z=ymL8iHH5S4D=Tagu_bf~b9U7XhSgWXA3R@e#kjlyz`(Z0k-v%<quIq#s<|v(99E=}+=gO0teor`6f6rwoS&_iZVvFT^B;I1#Sf%pWMZMcC%LU2W#_EKT*n16;1CY*H+ffzMzk|b-q}ET+JpnT$jaSei(Dvf#a>`A{MCxRgf9Rv50r_!&bkEwQ1zP>tp_Siuq?E{EbesWN6)E`4PUM&BMo>NUJ>V?<O*<eqW5MKpDd^RbGxFm+>bMhCU#B6T_>Y*T_C+>mGelMQC{@oNape(6L8J3QD(aMOk-pU(@%KC^7j;trqfpkX4nJ>Yt?d4aR^*jn78?%V&0dwsK8n&Dj%pTx%VB`#4s-z_tZI8V1`Y#=(}ctHM=yC5z~W)NlA&|<J_iBStRkvisPLjM6xA>j_^L63y$s^9({BBSv6fKsQr}i;Nes>tw2=Bj-oIGJ+>EdcbsweR%+WYS2#!w)7>(KWm4Yd;t^W{A&XiLhAw_Xiw+5p3<{}(o_8Xrfrj2-XJW^?4{sm@ldU~qQiP%|(e%qJlfRa`_<z5#d=ow~iqf9MTzdR;V+uz{>Fzb29VM3GW1jkN5b~l$2+`EgB5U@48N{YUino!DWVB7HG@tU#<5Zc$cuwN6TM?L%k+#}}$Q`Tv2UrksGTas}kR2kexH>^^j61%no5!s~N!Js&Rm<rbkUIkx4N1le+ulj22ss>pka2rL#$XxTxZAzoI@;gj8VP2pZWcn5W;QBrJkK##0xMd*lQ&XQ;&>OF)V^`qM@;@Kb1+<og>PXFjk1GyWw&v-mfZ#<@8Bg~PT%QBEqRzE7dpHKK)AX<S%yAg|J1Ka!DPswmIMzK#hP>}*w$8Fa|&;}OejaP0!w#lZn_zx*M})eEqud_8hMg+-8hADoAmjE{x$H8Nns2^K7Vo%Xa=OxW@MsAtqs~UzAbXhiYa=(+qFV`_2m;ESd`M`beQx0&_om+jB2#W8$wEb3#2CJ$hLctdPF;cL}-MQ<Z2DZ$UGwy47`r;XZ-*WTfY9`d2tY%$>Iw$xa6S`{RL6aeaL5VXf^#MI`(Ts#74tUm@*Y8kp~4Cx~P)Z@kMe?7ti!?6O1Wz!x~QYP>5jX$nnfQdqU7NORi_!tD5MiSK#}TR*nk3Cc1w%jyK8sH#9&<VMhE$J|*y)3hv*(iyL2zX3YztF1XNHuajX6v?2gk=rP^SnC<sFXq8x`6OU`4M%?~L1u6#UoDMnsEI!?n8e0Mi1I62m3FFM(6?L>g8FZKb4|?q6v(dy;#$oLH7=AonG`@E@y7l!52s=d6GJV_wYr#ir*Q`6&<Kbx%e=Y<VLnQqB^7NI0SDIi+NJ9~BJU{sqvEz}%#B@6_6qAMlXpCP$8X8IuBM=9+06-b;$)@vX82*A^6CD#VHiuZuNUajK;a*-w=(661hR0FQxRt75G9vKj&0;2kdQrB{Es3Nk`((`<Xy~wE30i)FKk>9FT<LGfCgmAz^2OR%B&?rOaWmAh?Sgh$U4&Jn$uF`}cR9t>9z^Q2AsuYHmF|GiDc~01CLb<OLk%-!Wz8igK6?AV>S}0iJfQ!b)Z^xgUOX%@H?xTc@ExNy21H)@maIxpCqq{%gC|8rn~k7~n7rcCXUO1z^9HxY!k{A71s$CqVsgLH>$ZD?rQ8(>6snT$j@IC+rmJlkB@Cw*CD!O7kmT;}@PvJ)=Ip`{1QPx0EQJ_3;M#XHj-Imzy!K`6n`mFzCXykFehTpQU3r=0f&{ED9&=Ool6i%(P8q=Sg7_!-JwjXvA*fi@7AV|xq{qo>Lq?I~n*$=^%nPNui-5hJjqX*A)Dftf6)YZ-&~|J9XS`}<OdK}{Gd9)22D3kv1KU5`zv4vGVK9{J6o;=fR<A@WDNW&qFS`gT!cLz=qV_Afu#%2SksXQN;r#vJ5x9^1(@6@cbP4FSU6wSWdZrhubia5xPK*Y+A{ty7d-Mkj>-tgkoOQ>T=g}Sh$?-bz6>+g!#P-)Oe^-CK1C!F#y4#y2ib|3sv(j}fK$~=Eez-WnG4_kcvyW2$S*>)-?<KJNZPrEgjT{C(ou|z)hd>ll<&;yoAmXiEY|uY}D|xJdXwtyG%<Ks(&KMPI(57nhHn<`NM*IVc#^Yfy(3D>N-eA+ni#=3FiKmkumr`Tek;c5=D2^lNNkPhq&ydK@tu9B9avfUBo%7yq5lCdNL8XU?*jvo$MPw{2zg8NiES1+6F7nidfyr9*SH#Ui&%EL=`KWW2m{T%;5uzI{bL2YY&yZxF5VE;VUQP8UaHvSIsp_GSxr_N8ZR`9KR)Y8ADaebTA>)QJ{?VM+IHGj$Hz-QtApCRFmUf&F^Z`@0j3B<OD$$j(BxKe}$e^|uOQ@TErFm<ldtM}qM^Ak*IH@W++$-}y6R9V-w?ru43gggi)NqBQQDns@HfZ#ey^zop$JRs|NomA}gbQ_DnqoyH_&v5RE<A$FB%O1NjrrrQx!!l0YJi@`sFUo+iuj!QTZqY-V5y$N`b%?}OrD__)@%M-k@G?Hdo`Q6_`vb>|8##Y7NGh=j_hAv#>ZKN(R+5|G|vG=N4it2pd0eA3k=8?8<tjl0W!w6kE9hsU*FkYuxmf@Dfr@Pb+&|JiWNLF-AS=cTv@MdHZSyqc`pl9A6)}3l7{!BVGmV?R(Sr2!}h2IC%?|*&E#N(W&YPz&h=#tp(!>DXO*T8x-N>J_52p<oX){`E&HIw#;D5h>JeSYm$k;`jR(9tDOinT$$L1T2Lmw=hjVsIG@^ScLtvd=eJy0Y8R&IZbos<&Q#N+8?T4D9?mCHcV-G2fNkoi@K$(G%#}~~?mp~4_8>`j=7$$q^`f6F|zCw`9war|oEiK9?g^2Eq8h*FImECRM#?K0#3ZDt+DM;_{r0=Y%;+oXJrQZ~T?q<%i<P_!nLs(gDsv<RDkAh4{kzOe`avy;sW}G<07EA<RO#;92pq#)gMXle0jDl|;leY*a>41(_{LM~p@;yI;OR%F(+n4I?i`YLHFfMk9AJaC<=_M79j-g9Rwvh8$uY)n>=W@WQ3hadTc5A>E?(j~UE)I1xm4oIi%|OJ_j|AS$K2N0^JsBKcBy$7mU_<klezHzSkm-xfm%{4Z&oGi1xn!qGaX0g<V_(_}ivC&f1C9$o5F!CR4j4R!^oRi>I}W+(!S_erLU+7a5rS4aB%4@$pZb$T+)a90>3f=b{q+ZJk^UQ5mn|85g9$mUAh~E%C&h+vO#1#Nk)#lH1YaG<RXPbBR;MrkSb0%SaZ<Ia-$+#zp;%c!g+2vqLeUiCJIw06Q!}inKanYRoN84;7)i~D`G{KTx|d8&7Ct9ruYwdw9o*ioqHURF1B&e+g<;X}7{ozuS1;!xl^monl1%rHwhCwLIa`Bb$2Pn5{$fyIP|A+6>gGSN9A%;BZi&pzW76rW@WJ`Y>$60DU!mK!7PBPH%d;%Wvz1lWca$_;4qy;z0(ZBvV8O@9-=qit6_Yo)G|vqW3Yh@QEjUH!4=PM{sk9`XH86-qzuQ86U0v=`U@1nTr2<OLl28682vsu)OMNzHcXf7N$tpS%<01a2!q{u^?mHTK30|wX&NzWhYI{o+w+ZF~5rZ}-F~)Foh{pf{|2_C`qohz1+*Dbh5(|5s^->t{Sdn=yF)NwWKvK|4=c1^V(tgB}l%fE}9W%JE60rVa<ae|S$ex{^!Uw~k`6pPOa*w!5Uto)TFqYG<#nev#?p{tgX;h)ZRNou8$r^oK7ia)s9wm}(dNycJ;dSP6PH7U;%mHIM$%1nGJ`wn7T4}T)X}>NGA3a-Sgr}pUUc$a*$^~a7HJw2|bGR49SC!*Km>Cj}_8F_{uu;dcWr<$1ev@-x8yB~;3K@Xp!N?p-o5mZ)c-7{a_!GRfs^SfX$ALw%;ILRCfa~yOPU5x%N+rG^aYSWFT8+=9o5Pdb#t1b({Zb773=dEvt2nqeywTH2YfKOjg%DEB4&$NSlhW}=c1p~(O@P2wGb@JM$jXsmX^1AXmHp83!asS!c^5B8o2<R-+=hM#v9_CGA4ju9Clog>MzByza$=+?7x*K71Y^OsHFOjNb49)iKy??!Nt`rRR?)gUl#1$I(Sf)%;1i?Chv2-ZYlGO@_gdwCI21Zs5YBc3t_$ygg1QN$k#v#cFDE-Crl2%56%B-64%oNBW<&Yc(+*CFY%%~(*)hwa6G01LgX)8-`o|_T{7(hplYTJ9nS<)b4h$NQ0=P#&wEP6{&rsU;37EW}mf$Dj-sd7l!1)~=`CFq71~!6-tDIk3<@}9C8_Ur^%DqszLA7Du4&PmTL`2SV4E{C4zo)?wQn{&LS?}G#bo?#cOuaG6!vSsM7T849v6-Pl=1JyElvDG*ZnQrh;ekc2;F(fgYf>Ii)0?p<{OMG5+&4XfP@lIrxC2iRj)?Nd_!kx?g8Wmnh9sMX5xxRJWk`?3d-L#CD}iXBx(+X1<5jf)Y=~k5CET5}wDQPY;^SyOD4;&DX^#z!u&QMc^P{ZE=?>K=aoT9o%_3w5hG1#Jd$bO}f?v^b&w%hU(p--VcoMJywc6U@rSlcb(da+j8!xQhE0nTmJ-VA>f_!!pQbHUlqv#-8ut{>jz!#{$-FVfY1QzhX@=S7bIuqEetKqryG;KlD&Qrq7!>I7;?MxZvQ<>s0jU52Q2$yfxJm!jjzh$>N20MTeF8Ye<d9Uz)tb>100tg-urA}n{wBxy_RZXgw5U_`jx9am!U;XMus1+>qH|`u%$5onV5q?a=i6Q<vGYtU7lBgF7G#1svA_uhFaU3?xO-ru9zV*J&Q$Zl$n9wP!B!}Wi%CO_vRUZpkBpneUk+oU#G1g2q2tZ<2Vw_GR>^b^soUsr-S-*67zjGo(SU_??W+G~jrZL!7B$cX5cVuqBH&KujQPEoudPG96_Ons~Rc5XBEAmeQa!apz+!m9!Rp(1S*Kq?}1C_j$Zsmo&98Y)COKF0j{Og|Kwv=#VyM9Q*C9$1}^vVoG)2(D|p)fBcQ|Ow+;z=um5kNM1@svS@W)8|8GG}L7;!AJYe+}B;mNH`P{?UHo>8*8hZ;oi|<Ern|x!;XRyg;=~2di#DiwWdYiCX}R%?bAt)H<d2u0qfp4YP1GbMSyKx(P#xP@S4UR7}#t0%pM3qt(0DG8mfM-xs@4D=^;R9_$I)A1Yo;w6`VU$9W>*w6f}3Z^5`wmCoa9h`_G;rIhyqSVP?T3{=<#1~f*~beFB30U8=ShJ^WFgJOV-#@JV6WLmbd3*y)zK2VX#y%8CM=~V-IlE8dY!}5{KPXP&2g4)w+k))55gxjPsbc_eVelXY^E=6pxUv?oXwkBhMS^C_1YUxg?yv}8t7YkN<AV-k_fyMIFtV^UMdWvT}Tv>{&{gh0~HJ5$@z^d02jX{I$&lj}_*FugXS2chN)&V;Pei1vb66GM_nBm@0CbAbw?G41Jn2%<#YV{SST6?fy0m@TJ(4^tO{OZ5k69Mr<CsYq?PEOOY#?|iZv-1asudmx3!$Jr=hFT`u!9#QeGBl9}cB1*@FnBZ|Mn;2L4+qSFt+IT$SRP+VYb#A}V9N=HwRBOypGSjWXc6Li>8_5BH-J25UiS?1)~J78lLd28DIC-Fh^r0i7Ip8LRYXf9j{}(ZPzO+x(U<p{Ho`I9C|Y}YE-*yeavK7J3O-d@?}q~IR>U$US4eH)i&A15N^8t<I_&a~y{qo^fY%m~T`@;kTB&D9S{HCj@a};`)m$cQb#%SbnG8`cVXemzgrRd5AC&xfjwq3ZSUx*}qXMdbshM6-N>&!KnoyL`MPI1l^-jetq&+)s`}C-ue@M6GgwWQr^`+&n51Zt5-RfGwfhud<jj+<+nF5_g%rL5r@oP2u_5V_(Xn-2$V5NKTIBpPBBS2kQV-~7(1hwspR<0;5z((*Hvx1U$@z3F<u8cG;nr37m_lr*DgD=Dcb&EaL$aA<l_mip0Kxi&>0}Jewk*Ai*%@`UlW+gwA<<P!o-}SDvhkj3wsVN;tM1%M}puf={90*Ts>U8)@|NnoEgcgm<xY!>x);1jz?q1_SO+)S@czFK%4oV66<x@jP7B&Tix!`TCNog=t)(YiUj?5WP<aI93-r%sY-}AnB@f0Z_2t?V6tgU7E8v8&|T1i8;@KtavN{?KP;T_EEC+kDRVf6K68CNv?ibrq8cOv%|(E+^M@xA~WV*wiGwXSOt4%G)cvjge~mMHgY+yR$a3y_kB(-E{TR`6bZ2YVv25$Y=8A%uWG+#|d8hNIj^Gl(LzTxS)>S~0Hy2@of7iJSwVE>Cn%38T3llk~z=u2+VIie3XK`||me>K`+`!NzroaVV(NLHk6ta&%~A5tKl_aucRZ7szD+yN@rVZ=uM;oc8B>SR#~+UW1|(Pvn)&88;Y)OTO$R>|d+HTDjt`Uv8u>Oa(f`dLgT&Bq?_zjjm-SixF$^W+>WF&V(FnCXVqO&+L-gTDCignXzGn@%+a2F5r?L=KEQ{Z+kZZZb<U6eiIzh7`w3%T~FzzCm4g_Kh=3<5^@ikD^_4S)u$&N|C~~8-PZ+0EPZ$1{r+Ix!We<EzvR+f2zXU<($wJv7w&Olc^J50Du*HL&EbDD7u3;O+^@i;|H2IQsfduP%u**1bt>hSa&<^W43(=$kX3)Sy{VTY5!a}Sx9{>C8d{tarN%s;euZhEShvKD7TPgNY=4sw;;8F|9>_s3#o`-<sWk2g>!9Z$ny2*^iDeXym*3p%7n+@-zis2W+xKSc)TNRSZc^y9W3WKaRi@RzjcA;Ubv!gjNcL{Cku6EO1Fj^$2u+f*c(r#K1cBb%y%Tu%BAv-=Is2gf#${khp+)~EBlK_}txQ8JAOj&m<m-U%I)+E(N92&VTWiWyjs8b&UfB(n=D&~yGT&h{qzvNuCQt2EtyJ~g(%Oqej&^=fQfw*HGx^G3-h*H5Z~6}i#U0QqQUqjhSHQFWiVZ){^K*GgYVzauWbUW{MCDF5%6cvztaEJ1xb@VadwH8%t#gF!QCACdO;%Y}i53Xzu(rpcrPQhDDwy&SO><}aQ%bQ!M2P3)<OIj+68u?{_WG*`(1`fCLr5@Ys%PD${C46~B4(dw-^&!06e1_HT^r0%4-45e_m@StbPIsczCJb#I9l!5Byp7h5X9rf%cP7@6MF_kHMeCBg4rtQKUWTFMwM7D!3FQ`pyM&T6WIqI_8!3dhZ&^)6@Ogx8~?^V%LGX;JfOw)Zp7q+OS)XU$vQ7EH5LmMW-Kers}>84FrRadvHu0&b=3~EcCumGF#sJ1_h&8Y-(6d>cX0Z_U`v+vOfsRT%n(!u8L&M3Pvl;(H863pJR^{-rWGPcN=JbTM@%-|N`klVLys0}-(CTFGqjQemlDyVn(5%4q~5`4#tP^^JgoIq<A&c|JfWz1?oNG)C=>Y{om1F(u<x|yhZ<qqiVaFwobZ0MmO2=ocY-!w?%i94(eIE9@A}mzi2ApAcPrDrNMr@)JxN5o)eWlQAY^lOomOKAqT)zxqjd<<r__u(rgxQH*#p9Ru~LRoi5Msjr#+*hZ+XB?NrhpFx=YktU?dU^<Cc1z7L{!u{LzV4r5QiiR*Y4bY!)4@I3m;_^ZSRn0|I}s>qCWfLHyC8c<}b1BmC7=#8HzWTpVba{)tTDSoo*I6KC`qvVr9s;bo}6RaFGMtMqkIz-oI*er5FzD&v)!i_Hy3Y8^MeRYeP3neVMX_!@4%AlJM$yGTbRfemQ)I|3&{QAE>~>SdwZA9YVZ_9OL8fcfdA5d2vjMq&(h^YjF8hlC{urs~VhJMGD6`-M7n2urmno~IurftAA{fWkT-kq7_21mjH9svZ{JMW(*fa<P$}eX}xfz~j8>){bwP@Wr%_{H13668SF%L6_A)E@6y<MbsEDn#<VJjN*z3orcqO)FqW)Q*(UMq5}J1I6~(b)WbiNkh>A<9St0whbuJc1p5g)mAA4i6`PEBjr7`%#a-U$NtzMTxf0A`s~vk`ZhC9vmfH?!xY(cPx9t|2VcP~H8<-TH()m=+E88pJ<E){U@(Ov5sv>qmk&IfZaOzbki&K#ONU~c)eTCAavlKKfq^pUZ7|*B?%1e(>!X*mg0e!Pr;_tOLt47Wi-DI3a{`rdGwMX>UiY%X)8!sBMgpIp+A;g8*=jkr{-EXeLEo?B3Lb<KK!q=ZQa|iEs&6@1W*07)Z&u(;pT=3W}JbfQxp@aF#d1!b>gy1K;I=;SQ2P!k3*hq0Yq6%;Lz0x~N2HK1Bvtl3V2SnFt7A~kWPnNGE_q<T)DXL~X{+6<xHR(7QFYh74AcBKgCT(SMRJub@p$2HF)W`=e>d~m(F0#!$R#m;Po-fW0)&P1Ki?N1P4EZGDm?+*MFC7ReXJkH07R*S5at73^XZz9pPi!W#0e24^q2F+s$KS+1qA%sS^Nmx8_{U-9=iG*P7+L%v_eTjH!OGR^$JN54OD-NhDrLl?|5XwXX3=A#yvehf&!5EKQcBgPLKaY$8TH^7U7gS^x6>|PP8nF?`I^@6qqVk+z>&<a#wCVk6)X{oaU&7xLyw%U%ytL*OQ&kD+I;!s@$6dkV>F}-)BAyohBOnDAszwt{*R0qTk<4o9-_6cN!Rfox6Qo3dhy!$=k~VonKIy`uOZmT9i>k0jzzVn{JC*SN7Tn;^Vz5-Ds7moyrNeWB55f-D>f_ab6MeJNN|Y9trDL_|1g@$_D5rd;+t4lb?D8bfU@7>kHo&Gr%T0;x<my<=VKA&UA?a19(pt10Xe8NbO$<MWV8bGJ6=f2@TU-2@+Qu)s1>43=K6uu?U*+wNP~XYj7;ISQQpA5GzCFM36Abpt$hAgdqDEO)o?EPxVdw9oaZs~&;!^6t<Z?1jBRd(hKv;Phx7*-MX$=x>c)ce$orkU(yiR9x8{sRydT-XY!X!js<n!SMg(UHfptOH8yte4MMmj?UPG3$HCGLcCnTE%u{3F(9r5^+ND=;tky>(b*Ql(J=*;i&;k?jCp>r}RwMJ@*3_oZucuD$-b06;#jp*vs4TYnvhMWa$gAtnXV}6m$3$53&74gSS44UvjW#frd|7I{U*aIalL4O<}0)(NYYkr=uhlbf%vF0PTof&Kc6LNetuE_RE1+tqUG5Am7LBBq&XjEI9?h9J#@jhB}T@GDt`>7VGZC|MW745fu!+sUw1A3to!5C)aFm9*@9!pmAFTLSyJHs3%APMAD{wkZC$dJ`YAyXj`<CVzm0N^0y#OCMMAo9}{rmD+kff#{{Bhhs6n)6hGASYJ3{UQfGz?lW<aG>CyP0thxKrzH9vMbd)zr!J2?|{+8|3w+2?kMkOXK0GyY=SB;%nC%XOEQ&}bZ8Cr?DGQ&Oz@Kr9w|qk81LIOH{1oZJN)Bl&O*6dOvG>qH7qhO6u5|GHaN*VKqD-S@ROh*SFSE4dB1MbqC5Pf@a)j5`!fWyz;%kcJ3A@SJn0GvfBOu^YR;gL+#xgs<H3~DceuUduIZ;tEKtG8NM1@?rs|N*AVq-7w@GSD*wZLB700!*YjNZ(-4oPM+hL?_s6_4$KdD0@x{DhbWeismn^8Q{a~zb+?iZX~8j!ajx<_Bbzw0C<oCaIQaeO)W^K#p?G8ox}oDb=p9XUGdR-Kr0Tgi($v)~A?)+gr@Ypxxx=C4e5<aU@su3)+h@$DLMIC)V@=ePfHa>>mcqehOtkRkESsS+udPN5On&Xe4|l^aNnJU5`{^=AS1X~%JXi0VdiI@DYz^oD4I?b<l$*G4#udem{T>Vzb0w{oAf{C`XdcT@I52BQ>swP`Vs0I80Mn<1Lh_z>o$ErJ1>p(<_*GG>MrJ)Fu}SuX@&K#ZgU^f7pcJ}qGayT;`H@hMfPb8Bf?YBcvJKOd9K?9^J#nXTg~7>v_8i1_pHDnI{DLv-Yjw@F7WFj^bHAEuW!XqT4U((=L=a0QCBffPqj4)eO3(BFSn%+xF~`_VjW5m{zyH`e>6bKj`t!xJR4FVFtM|FMLG!>mx%Hz}@-qoJBh8+h_m!nvj&q>uj*RjefSJ&??dX&gJK-@yYa&kY#(FzL-|{lEZ7lG~7~u%<~Hvor1FBUz}_`?BIM9jJa-P2d3J3Cd`0Z2)+kJa19x-+TCE=+EW>Y_3v(HeV|-%Nv+ois+!fv{o#v41V|gE_DXl+9`nKlH-oBEj5ZigulxJkX*aDtg-RS^Tn_t?sC+?=yvF67Mf9jW))WE2Fz`oaeNKRe938Ac4-2%#?*_uAj9ZWLJWo{j0X2w@q@(+P=W0GBF3nMQ1=$-HhY0Fh40P=c`qqR=<-70f#G!K$aQ;JPH~#|PjnQREpB(ZFuW|T4`~8i93D=bBgz%9Qox-zxO?#vc?NC?+R@~=-5WNaC(E8Sb;|bQJa5My-#0m^mzcO*N8J|^OtZp&r3)ESDp>(iYabdnJjeuXFi+S&VdGb7dbp#;-XrB<`v}Rgarh$N^y$9zu6EoedoS42bUO=7fAX{jz#5@s6v%@>9)6|fxQ*kd>l^gVVw=4UywlULM2t1F7+x2tcSS?ptenuPjN={{vFVO!^&!M^QXz(|8Y^TNoa7ppjSb{tyU~v#0;YSx!p)iOXfC~|vTsCNI5%}W<;1j8OJQ!!(qI^1=32d=eb^XR%<NG++SrSk?F##GA?8NtbKLA;<Mp4OG$Hirr`78Os7bOD4ZqKN>Ea6GNcqU`OIp%>v`R@KXt!9NH{iM*Twr5KdvWa{(V+Ng=gD>*&4gY?B}5oIl3Gff%xDprJrykpKOz5N<2nyXoTdOT#2LcIZ_>=xMnd-UI~QIUh=XYUngdOP<*=DY6lhdnOa^9~+dKOS0;+5R$A#$;Y(Ez(Kgp&ClyN+AnAEei(L-ha89XLdxSD+eqJr<psmH>gOX+=*k}ff@Of6TiDx?oq{6eiD&LqwCV3+U@Wq3vZ7~dD)*cSkJmytw5^4yr=%@X*ZqCX+&D1Y(#I#6FORGZbf-OCmc<Xx(XHnFV~(r&qoyQALT%?CD&9YzGPOX<R>EU&#`j#;OG=xv$7MIR}qz`Pc?NxptsX4G5SW>+Gy0#CTRo*Q#u0;|mLHY_xdKMf!dQLEss?CIcUyWgPlZS6Lk5s-5)7JWO$wG>wEo%hMuhTy-A3j=(rcPg?|M$zeWJiLKf5D%1r;^O$UuRJa^ssQOz>CuDyEYSF!=$d4UV64^37Gk`k-lGJ(S&KP{Z=dSFT>K)iL&{KXI(ZQa%9c+E2%yCsa7hX4<`ZlDG~XBHIc0e}#4K5$X`u|d$TPK74^SLn?!M~UfzpspqImtA$zVp617h#vt7F1%QZW;aKrm}g?h%z|OcH8L53UA!$0Pgt3xSCBSOIk9Y@`U12~H(|B)_zknl<ZMLqRvt7{1HT<`~hmYK3U&BndH{YE9ERqBu?DSYV-8nD~1$2@<Amm~eVi>Bl!CG|l?26*92%zBr0LoQDf&b%P-SwC*#2tz0o;o7?d16Q}=hI7dM?$p9J>C{i&93GA@NjJ^0s<z=_RH|w9ieso{zOPn>if|mA3)I&g+bdm#H&Uu6QQg<sH==Sw$9Ojak1?C#Rr)-^RFi^YEY?QHs;pIK<1tUl}?z;InfGB8>5QO+^m>>m<18=}b`j0>pQ*4hAQVM|rb)1+3sQ{Kr=`!X0=c@0Kln=Gh_dIfz(34X)b1%xsmqBP|EMx#}K`jozE8L{!ZP<0bOrP&Ky)m-p+a#k0nkY`5TmDqNapMe9YO$^A$s%L(&5E0b#=_vqrj~19yh7o7PL<E761Zme`Q-VgD`>@U!Z|CN17Ugh>9k#T=Au2m2{F6w!`rAkJC1~J(@X8_P$EK3kNUZwxm^zMgL@oJHl$@21|X3c1M2;L`FK)MtR%9CpklCR$_)WvBQ4p!$TwcTx^<YVu$Md#JjttC)N#w!^XU@^r`H0GrX`E-g|}UTN!*s)rISAOP!;XI{$+$WGita)EoykWxYHB=ssh(LOS7)NZ1Kf*%B$ilK7Gl%tek0hYTVTN0clfsHaz{LpV{(rae$>Ys-9Q*&Z*%mMre1+O|^LA%s+q3CYJ0Fcopq2`dthe6eSe84H9;{ZWI=C8zN&ffLD*WfM!$=up5)V?DOn~fSW{GDjbEBHiOik7!K-RfiL(|3vVfGApimDhRx$*`cLY#;rdM!!l@7V1ec23<8n&EX@-s1yb=>wW+`2TBk+o9zv?#5T{Ywt_ZRgTBY@x=7#~%QR}4BSuW9plvp@v_h8s&u1*<SzGT!(}s5B=&<U|B}Hh`KyQ^NyZC`uWe;MQo!YG6==sv7`Yts<vQqUy&`yd)8Y|Gv{1M4it&fNDVpHLy0Ub6=CYk4=~u4w*KTW$0<lMKbZ=v2&Z)PpN8{oY0*iTQoT|wwS;WqOV^Vk=Q&Ou&K={6i{gcQ|BbBblMU9bccq*Vy=erqy)_+Iq0b88BmGXB2;XfE0GEz$1j9C1cdZ%2YG^yn0xxc5vK$$L664Nm?c&Pe_*QIwFGbyr~F+j&HG-Wvg0z53xJiFA{mrVSav2n5-`gE7Um4O5zz}_M64PO21ONU$wHga^Y6pOVTmh8kk=0>JJMH^SU!V=S}Uu*u}N;}Xbv&Iw7p{H@If1)rEWc(0^!NRbZPe5g9B^Om7!#T-Hj6ss%`O8%7?=@i6;$_XX{-HUHdvcfF4D54%MlntR!<vvV#zxyr-BuXf(1f5MpcS(A~cE1MBtfCL%Kbi>8@gXhTEzHyiEV5n*h{8?sPixAB3MyA~3athaG5jzl5lTvO@ryE0((^sN+tTkJBT86e@j%op@ged;Z9*<~e|tIQoU1=61mF6_R^qnh1|OoSJ@qp9FLh-|=LUxBAsZLIj~>%NNo#lI6fVyuV1JR>eQMBE!#PY}Tif)>n%vp9h&Nu~IuuEHg>F%XG(BK2sPfi<*t>w_a{RgLirom<z1Ja5p1fH(f-m(F!rnaZic<%TIUG-mWah9(yr-DjVIB^lgpU9B$E7Lsj*(UN+e8>OR?+r=<0yrDm%Mzd8IF|&xxy%D9o4`}UwH(H?#>`?(Xf7O~D-SECo9><3)h>W-^;wM#RQQ2b`iS-2IH<=(_i*Z+v2spA4frR=6YGC!@13`=HGW==+x#4IKAQ@oGpK_(Uue0O#oe3HKaFg_Mzm`ut9{Q*d9qj$ArPmY7eNSA>Oxd+pj?WwD$*-SAR%wID+r%K<S;RpnZ+5f~N8O%|EFc{aVY^NXLt>~b0tEi51e^LAQ8pCaNn6!3Tbx6@qfj5`Yx$l_AIY5l<;Yf^kaVGtUInXB5|Z>{HqMPfIqs<J3yonZN!h^*CH+1sv*1Z(Qia0-g_D}rP`Ov{F54Z>`ahZ?WYZM#W`PM@htAZ8C$t*IAax|s%Bc2Nq6PM5LVi2Y<7xr@k-%$(H8PcRruTWBhS2-{iw*{?S(dX+OxfG)COcW#e%f3cb<<sx4z%G`LfAN)$d0vVqL}iavY(g&TCs6KhwLh(AUVK&X4Q|7$N+9LJu@M(yA1p|xs&w=A@PWN%0JQI4)vbp*z`^T>FgGTe1gawydZ*A3Ilta6U#N|9Y@y*p=vg4R6*O80vsPP^O5F;nX?c1Ps{#~XY!qkMn>HzOHc|_8^NMHOAUR{Su!h&KvJZIe%5#tfhdv`cRgZk)5P%(PT0iFVdKlAFbNBB^X$vMw2WbzhfbU3i(RJ}08kTpyPrskM(nekE*nm+Ll3^qPqWd^g<y4SWM3B#L2<Xw`Wp%A{9m<fDIN8Cd}2Dw;O%)+UG1`cG4pS*@HuE`8_ZQIiFSqG8YrR@G|1O|DSu-v+VB-d$xM9QkTkd+{c_8p1#fd839<mTrfm}1rA=p|0I5$I7njYi^A!Nekp^USp?s?#(USbwak#8N8~j`l9N;ws@E^wx#Uov4az(O&(E9aXe$u{RD(oUj6yl^lEtn{64qv|^e+U6ru23McxF0lQh@d5nFba3zB}lJrh*!<55GPCDil6uhDOjZ<>Y1v$y)*V+69Y^_d$UM4c&6;G$7Nm$rFt!K{N*{UWY>DDLTVU!XxM%p0S4o?vAeMwXht-3vBmy=0x`qeD+*|vX?a&ihtXU@qL3{oL@IaZ4yF+{fV1C2SEtPFh%xq=yXb`rC-bK*qx=jL){k6>RtuZ~a(G-q^zM{9n<`ilkb?AkYeNWv9ruXg&RG4E*Zs-k00(2{wsT8x%r*r2B#Caq5*QDtCSgZj*kgaWt_-bHeXFW|>rys=SVonZCNy@QdJ&YVj@cvQ#5PPUQa2l`yt@^g9J#3R>Bt35I$}Y%PWfw;wr865fd1#VT<DFjou2q(&->W;kWpYr7fUu3@PKv`rql8a&d$MA48*Faq;i#?NM_KiE-owf8u%3~ga0sL;tBl@enw*#u_9z;A}o;`Yh_-z&r>6KHG(FMOO+H%Y%N^YXc1OLb5KP{#HCM0(5V{oHXt;8Ge92&ji-kVYuyjWMKMYgGYwWzmEMT;_qHZ}rwHw`;@cIOFsv;w6&_VX;>#Siy6xb)7$*fuD;NLJwXY}C#*ujhN}_UQBO0&aR<PxyzWL<1v{&AZ7Gom^+MT#fe7C7V+kw`2niUgwBR6(2jP5`ms8f*!ISTuB<cdD_R@)ky1f0~=89w7fwB4(i$CD0GIh_r-7*zB8sI5>N{ckdG0!6M!TtO?tK3$oa#%?7=cr?j`C1v(OP2oBWdRN60LRIUBS)u4WsaCr|Mg}bsiW8B6>I$Fm8uZSyN>cE!!{%Ba13UAii6|T4Dghy>FquZ`!x6$tde2t(Wa`ZLN9|%^Sjk{E($OpLuAv1=J|fZ?V3|gEU`-H6gA>Y2#9$z;JR+MT%+>2@n_C3Z#(x<0_Cy6kXSt<{D_;mPPmNve7!>TQyi$cqmJ<HVLf{~shSFMFQK>3<qMJ99&JmI0e#k+DZ|@{`@;DU4HQ3*1nbOiqJf5{dW1j-CWkktf#WADH)zG7&i1XAQ;~jF>LG4b9tSgIH;4t$*)(B*8jkHR0Q3ep2EMDC42z0qJS|s=sP{Evc$-6)GKC7euA8+EF2Zc;d6YwM<J;a|REb|2PHbW2sV|}KRFJT=K0cqjVyS6(sJq|Dsblyyak3(AXm~#whpoTMHW8I0@V2x!3%=xtYTuYFe(m?1-LUaX6-*W(uB<N}UbBgee9{?i_H1-Nq7#jA8dDSdJY^I08IVS@2R?Sc*B}P~4kQ_4X1Pi6Y0>Vh6z0&ys?<73xJpGc#9C($}5H=&++SLl?m(#uuaoh@p+dED#g=_#2?b#YJ^%j?}p==ow2$q?4+OTp*2IGtXq>@y_l&y5r&Fba`)htZb4f~qn2R~R63DUs3#&UKddnNBr=sJT4B)f}^$|Qsqb;6DUaIoxqR%iwursi-YzcxgelV(l97<`rph#LLi!0bjj&fdlvKsuT*q`v^eO=g^%QNlOQ2ea$*CGpPYnOu-%EG{1P{ims7D^V)^H8r*SAA{-yGj`S%g37{oM1Qoo$>W7w*iA`go_UCZz}Tfj_!@6chUD`*HH~$*Ld@V9QOT8Rpm;OvXE5a?glkF0rxX<`^5=21)6&mH-h)EtH)PHQqlh@Hniev~Y_jhzGa3l?E4Tda&FvFZ0-nXWKr{!A&}4E{|MNA?PB$TS<qT!LFN{w)IYopI4ANH2g>h0EKCxSRd5M4TlHkw*I{)0{ZC<Ut?=8%nv}eU}(wLT)qk=C8EZG<(oj@ht9Fu$b#+i{QtFxf=F-l_xd&@tOjK?dzXc{BIAey_3EOL|KgtGUDe%)QhGJ~nc-m)&3sabn|R+T<<u#ij6@(2>iOke_!0o%T@!Azt@^XR=mp*6Cin3YMl&gV-K0mZ`UnWE=$fQdKoC(b>h5_|CAL8Ke064QgHkCwz*ujY`K2yPk<tZ;>jua^wt4-kcObYN9BUPzs3Ek{ad$bjFpV8aIOiwrylf=oBCB&l3r@MA*?zE}CMC2)e)2c#_S7j-2bn3xSCJN@{x4_M-s;fgK7tV9ig9-|NRTDH&u(~*v8Uo^CuhwZtKoOyI^64U0kkWa8p;q(&wuXgN>dVKX=XAjnOup>W9Wkye?_8~AcUG-(*_Vo_n3++_0efWOz4?6T6SQB1E0<ykH;cv81+@}Da4{ecEC#<?)xc2MfJ2Bii;VVN1N2xH~`-EQl*2%%fgpULe+ugoh%Mz>KUJis+X)w7)z5j9X#P3w;7M39YG|9F+70+MMP&W-5Js0zT2CQDUgz(5o2~|}-<IQI3<Ak1egAT$?C}UDy(t6AD<S@J1D@fN9TF7<^r#o;<4wB|a5CoD+3SK0%odMXX(^Upx-7C&GIns<q?p?XF07PSBhDQprJbfvilxt;EKd%IRK5;uJAUy4ksf822feZA2k6cnLW7TVV(3ZhB$d)keZTd1Vvv3lC?)A~Frz=5Oq=Uoo>BR2<gvBQutQ&ShKA5Ofcd|;MFZNZwob0X#(G^X7Q!=OkG&{PpREL$x4((1ppT{552Y&R@!(tx~cMHj<t*^A44D|MIY=P!dgQ!I@vrg^-nx63zMnIrN2Lw|#tH2-N#8K{1f!B}s6K0<li0ODLc^5M&k;zv5rBlU&*DT_>qB3YV=UQT+lJD~2sNt-i9^alY)fIbueE1&{608NmKYsJ##YB?8Pokb07oU6*xM%srtXDZ@kLhcrLVQW5x%;-YWnaG))=n0px6;XCAeI$-PML);pl?fNg_oI!bIdvCLdo)#Hu4ghwNKmxpfMQOV`f!J4P&9ozoQKTnBMBBBdSkX5hB@}P^>l=s{LxN-P?BDCK}y^;?ybJA?P-zY|S34JD(W^y=n;^;y|DByb|Jpa{$$k(~FQz^*3JGV|t2mwJLH#fpO2X4)i^(ni4&%{ab3?=Heu>k6&0^pXi$xA?2Fb+&^qFjj%|EUjPgbezb4ul6j8<iSuoUBh%GbZk^-65cEY%L=c0=IWs@Py1UfJGmfCg{3HAR*#*g=wQ<9NNWzv9<H{O$l5n7nZ9l^l1~D}m77pz1QLZ!mCNPYVXr>mZJyj-@byO`RL&eOuY1idM>>ajwb9`9L5`3;c&G?p}Sd1K>{AV=S^CHSLaf})fzSAZ9uBZ=T2ZrCSC5|{{x~#|={6$`+W~qNmf_JmrP4kl%t<5%#hZ#?EebPj@eG>z273U|C9uV-SpOsqJOsgRxf?PWF1Mz9nxDU*{4D9_N_1Sh!<1@3aP^h2Yj1@^go|S8ojX8r)%o@N`1To<HzXnlG)Qr^xnk#h8bgu7!AwUw_YeSy+Cy%42+U_(Q`7jy41)Ud`U;O`7WKC~$h(~vFHF6ZrUCaDH|1gyGLFC+xa)zlQF@g-k$m1>>1AHwn=EWG>p6x|R75&;ayJ<a6-JD|e`2bxry&>d*A%#?TK<XR%&Q;tT0-EapDJ!5%OB-ly)J)gjk&L^WQ&a3AOtT2w7@m@nGP4{Zk)5j$UXGXJ!G`gm0(Ang0=fba2BzNz<%o+0#1BTyTL6H;5J5}@W)UboP$vO0*rG~U@-!_T4+Vq=;$ehj@>8%wr3A=45E03ww7BQC%{<*Ud*&KLBOw0Xn!2_+`?i1g%`wZ?X4bZw^G>Ji+IP29f2ZA?Gjn9#X4rTaQ+2JY+}_Xa>Y5`Elz*`{H~VaFb#|xfn!c`#?Hf1dnm4!JmAcJXTklrenbY>o*Yj%3*f-_hUdhejw(Q;fWX{xobq;ym)ll=bB`Whu4!YL87zcNKd0X*bPep&FvXX=+LSiC9H<|^143FV+$=pqb;qe=Lw`CrQ($`!?g}Efu4QhCpcuYhn3mUgJo$KwkYF?w!kAdYc?1JKp2?EH1VoO6eA_1nyo8gp1Ml#>Z6B3D(i9oQ+F1ObkYiEAd0~QYuBzQm&@nHSG)%m@-*R@^e=8)Ifr`vAG-q$g8|Mm<rbOM6Hfh-!<7Dm`CN0e~|)dDD{agLWGvK!?kn5jY^8(!L$Le;BExFs1-FNm<qK%ykd%NU0#2Dygwi9BmMUSl^1`#Utc5K*DKQi!T$lTO}-Mu!GMhi0QUcvnN>9j{f3WA4qkvA2JCXq;wBnzjKTK*(dG8V?&tFvOWV_Ymt?x?cFqeQRh4_MHT{+q!$EOw*fl-S5i!ovrKk@4)MwZOk=q?ZDVGYv-6B80)s0Kzn!0%<;3<Vdw1&<fL?YARGGB2ngb&GWrn7WI&k<-r#en7No2+P)XTX-MkcBj_80#=s~e;tcAJ2XoR%Hmk|h~Y2y4}BzzD|Sgs6R9)f^?Fv3qL1mbW&s}w3s@hDM+lje<(?LuY(oK@f~W~&T0T{M~Dcw|;VO0i~R5tU+^(I{XqOa%zU8~jSy!ZN9aLX5&(oOE<l2`A{Z3h(l!4P0eXB68A#tI%M=RgFTF&6B{A&uI_{G{PXuG?5+&HR|Id@#EvE4CQd%La9{RJP95lmL{QxxDwHTvp#UTtP(2HiG|8wE7Jg?vp&{GOJ~PB1%Z}{3jzgL9)v?fjv#hTNH9@cL`FIx(+SDP!eipHDWMc%GN)#@6vD}8HLMbo^&C-hF>#S09-ae?OFB9rwG12^2phH_90&m=CNS0m=|yEo3BDDuZqSOyXemm@RGWf%D3mT@BF5~z{lA)A;dYgEw$`f?-K>4Jt#(>-<_LY9G8H{b{$>VpAZN|n_@TqAs?C;lFfhC+azgW$Swlkz1actlk%E-NS@tt!ovPm9O%u>oys~Wt?$m{z^SND9w050_ZrVo9oz8Z1wyOTX!Hl)7GDZW&b2M7VHd(Vyux?O0Q`T{;oetYHd9W{X`q?(>=4GzC<1J$Ax-~^xe`xsZbUKI$F%Ylnb3S8WU_4+vWbQJB#f35VfAS-8p1xV}+_s@%@_0NGo{NuWd+0}v+bdJorm7*%P0a@fCMX~nT%0j1F3Jj+XDigDr-a3&*+X_LCMGTj6!273P)u|xCL}r@1r-w=iUgOGxL9Byf~BH@CnP+V<D{eM3Q3L=&qeb_F+_Z@1Y$bS$zVvBM?iv<yWT}4(s&|DlurTnlfZlz7&w7_;B{CYf`^9!78nl~Dna0Zg+&8JL}-CO1#b$GLM0DGQi295E1$=Z(g5GeX9T*?*Kh0H%`q;}xv)t0)W*`&{WgqlvfOsYTI+9k;OSu0Z94YMv2#v`1QZSoL*n&-CO4$Mg9ieFO%us1ucQ6&3#JR(h+yObQ9?)@4as|>DP&YSskmH3A*fUYj}lS{`6D{emToduh6Mw)E;I{tfrzwKG>ZdK76*ny0noUFP(XMfJcyz2Kp@6L0l|`47aj}=$<ojac;H~<(y}f>@P%BI9z#jSW4UK1!*{EHeLAo9%7#HHv9)jYTR~s!sj$5EOBY$wrHakF7+2kLEDtf>kPYkq4-S)S>ce;E!NED?y2wccQ`U8dkQ0X%)yP2%QBVqzlhGjKJq(0`d>)dlj;VuWk!U=U((5QGmAO$si;0AUM58zv&9p)ym66e)0b;BVT!lA@2=M4o2LzBP1bK*FNwf>$afm>Oh=@Fr$j3rKX<@;Vg1dq^BPMEMyx8L82!Ac^Vohf-bmWB~&_-=e4PRAG4EaDdG=3=v1OoZO2C<f5*wEkwWtf2jS|1<%$)!RZnq4KF6o5cNQI%GnqgqOco+Z+VDm*$$I7shP!W8f@DV;D&SS1gI0XeypT0%rDAtD72f_3S;D4bf5<FRlk<*cZrgf;^hSXsdp6%|xTSt%AKAFNX`E%Dg&dY8=3wNah@VVIH3KIS7+4KbZ7Nk+q2UJN6Zk$?&=&1-7m;LU`2m>kptWxhm2ks?_*ghot4FsQiLCO(ph0Qt9o07)&E=dA0DE?{t%hNC?5NFC3Ft%l<6FJvAAbL%l=rng?{*DiIU2i#PfFg%4Ig%bKu8g?yy+CpCav|Dy{O?SB+ztb;KB_|FVj_#&}RpxC-B}hW08QGEPSRd~#lnsrD5*3qQ<e2;wCa29}3n~kOM&8KC<#m+$YEleJ9w`kf$Q!L#GM^A$e2CH?+b!Ltti4b%Ssa<sCpNKP%$z37WWtV0y(*{aW~0z|?ewdP;cDvgc#1a+oCXV-k46~~Sw^$zj7p{yQmjEBPzGzUwL90^eY3LO{A7%iIWp>Yf3Ms2%FUWHw^Uz$w*1<xlf5_A{+%|L`^uP0ZqA;`-qu^Wwe7F_{co(z%F=foHg1hQ>t${oXIsYdne$V7d2&0(?)>laS#COZ-TJ@j&iI$vEo0_>cjiskw|Uw59b@))PW5f+o{k&GIb&^}xtyx&mwR8eTYD~VthqnuGGm|b$z0QA+44D49czug>Y2b!&CZmx=!ml0`f`6`m+ain(z!WZYi@PzoxbXp`(NETH)iUtF=zgbnOi-*xyxqnj9F{!J+*y1R$Wc!oO9~$TuW`o?)fcUw$|HJwJm+!{MTHk>2Bepr+Zu1%>Vhg&uGL(J8J)MxX)(MR(Hf9auMr{u*h!K-u#U5CS&h@wH=*v_g~h$+`f!;Z?m>4x7N;=8SgvqGAl3JZf4&8$y)j^uiMv8-qziky`8n^=Bc`!oo@8e)aUSkw2D&n53~dsTZOi3!VMQc9VsH#(y6CNwq%wEVqwj{xie|Z{&&~?yL0Po_a3+SsS2v<uY9S3oB4DF-MX%zwno9y($cP1LuH)HalJKlx{_a8Q)hR%nEP*Q?A>oKWlbeK-~}Z-put#V*20wVDa>%Z_Ngt`<`yf=5;lk=Kor&Bp-_myU}zL+YGxrB5fPPnAWow=nYWn~P&6eC)>{+>l;unp6p>6RJ@Q>LZ$o4P0r`-+Wt!dw0Fcs1dEk2>pI1Wqpjapf8JH%hbXDuD4iNwZ00IC5au^^SkcUJvi8v0kJncSIqe~IUkAtHKEfkXRD1<?pK?Z>V1T#P)m>>ZG1_K36@v9I12fr6)O?rfP{8M0vy-%C4afCqix0cfB0Z?M_*i<KHW^wWYdU8@+?Zxp(D-Nz`GO?28jMa-#0yzR@wx>;kVMB1pqZGCR6sBFW%ID%OBbhr*0ko1Efe6?LWb3#W&FyT$EHeV=b#Gv}09a1^$BiIBd1Q;#oOKd#MDZV=8aXv7<otP3{9h|$glhTBzZhrK<#qty{j=9Xc`X6y(9;6kn*piixzYNFAX}+O_X9&Ldxnw}x$;!J{&PikA##*&YlcwMAJD}AUi(XDF_9*qg2V!{X;+xn0i<g?*!S;p_{#OjRHIf)v?9OiivRVY-Gu3@8)=3I-}p}||4{XBVyck8zZ*|E)8-Ybl{q8<r4|pdkva=;x+9js0AV+lL@<oupQFQ5{(Gba);*=W2&co-Ur(Wwc!}`;(Kdl;>7wN<<wo=0nybyjlLvgDb~fRft<u<BCMrkG#w=mbrVX>4*AzNSJS`{ZD(ahvK71osa!tF355LxfnkRg{myXK?;nIuIR%AsgxtH{endPixqfMQ!zl7)<@#NT-Xhu3>+z#8Cbds=6zQSzZk|kT8Z$|^M?yz^M)(_gI<>jDhs}iCzRO6E`L-h`3Ny!IT?d(b7Y<6~{V^YAnR2XI+8>}ro(1gFTqXC8tglH~HW=J*^??gr-jU_l*lxM{c^F%>v{|3U+otkt-P5|W{6Y@s-=P24%0Ac^kfVoFH&<N-u5~7`&oLc{a2BnD<3kWqceP-7ng^*V)0kqsnEuWQL*YgiWA}8V_FyZ;iAdX`nC~MXd=<DOYU`eN7hl)^fpAL3<IN0kA_TFk(NXS6JM1O%Y6j{`V!=-mkchi;%i{~{+g)Xt9#YYg&9=*pwm}(mO>Z(%^2sBcCQ0CUyS@egD(-I9szTye-yyAUID3=*eEt9v1r`TQm$?&%o%rDG-b+#h|Ob?RXJXQrt6X=W*ee7EtQyQK^fTE|Cu092BYeyWW_A*NXdCT{gvF{uFJaokgO{bDnNe<{A%@q78X;?%4$*_4#@#<Ctb|HMW&wc1n!I9y$xz4T~bShC<94~R<({gMtK#LR`2iP-{MQ9#G<?lIuN*$+(;su>F1en6zg*Lg@Su&x#y<!CB9s>^r!|qWmm2Y>lsv<G{EB3!{i6BTsB~OCR_@?6C`YeBD56|BT=oi~K#)Cj4()x(DLTW3wn#8e`_EXGFygnthJg=AcKfW(LTtA!u1dLy0o&qy2$GQ5V%vMB{tEtPEE|$bT-YfXhM)>QE4{cXVFTs7^kz^eZKof6pQ#V=yHQnBxYMWSCu8etkKCyAgVsY5Y4(?rxM(Ljy5tUMp=P<b8mD~z4W%QQgrABQe%GbaLBf{#kE0@xL%vfWWm8Nzr8(PX(S(Wa*8?3%vCG9~7OC}}ehXSw0byBQJ3hOt9);sw$o6pgQ>>;97#6?;tXd^X?aH(q$gN4$RGCeGa#zmuoTtjd#CCDQ70kFWp<W&-ctsV9eZ~yMTwB1x!AZ;VXla1o!rwCFZiE~j!wte7A8Y@D{ruj}e2rQ$7(FPXhP)5D9i#d?HNaRj4^b==wG5_PR{-exUG$b~T3!Mx`djHpr51O+X8;NR^J~fE@EV6jUiu&FP-?SVSeq`aIrc$nJt&$!Lbd$hjRKw$!e{>IgtI(pt6$v&oS3+y(jz~vnsXaB6rUA8X)RWoKNFwYho;|wu&1W)NK8W!v-A;Bub`KwolAd(slX9$nq5(c$yB3}3+nqBCU!ZsGx@0qN*g~IY@%Q0(XvkdW`*M@GFk6O=HBQ?8mky~UKwH=sA4YoNXfd&Y(Fh>ntKJJi6?Ta}7qdqE*%1s`hUpSW)O<ZWuyt%AYgk+{b#g^%5>JEpVqh|O*F?(lygZxv)5arULAKB2RijTH-KM3zW;>!MVVu8%oB%Me-zU8RY0^PfA-5tOLr#PVYDMxQko=rGI<OD!_+vv(bLG^Ge7_BpGd&tE`<g?b4PkXbGs|kjQFGN0Zw8qALRugaC3<Oqqcx-l;9R7`8oOA_;tLZRof7xM+sRm`AkfKzwI*Namf;1v5Uj&lTvmC&sf$fsR!CGwerMjmk038Do|nd6Y|qcY6dU9P)Zp780>tnBAx$bVsPjBHV7=UplkmdPCCc0jw&z&|vtq<GivI+(o}govZ2pp}mAhd9!&pKC{a3O5D4pU0k>|ppDKNE<5R}F6pE@4?f_`+cxs7e&6Rg|(n+CLw_ybf|8@Zbt8_?OgQKT8DKgPwvQ%W7h&DIDXqt2UB8@RR!BBC)03x3<hH?w=WBjuhzF)lN@yWBRZ<xBoiB7mCIf)D&T`mcxxvH><R;RYDLxx@&+&GmR>q9Iv!ri_P93f8R2H^ORZrZblgA@%0*3sD8GRV$5iN&1pE&@Xc1N>Vx)=3qC1v2#3796{rPwaqRmnV+$!tN|&JCY;Mrd6sUQaMC_{G%VN(?EirqK-ag=%_HBm@ijju70zU|Ky7LzQt-ij(^e0&RY|l>Bt#lJ+mw!^g#SgNh91&T8!RXiWf9{~M*1FYI-t#A3}1edU+bU_Q$j75oWH9f>a;2yADqx*+{>LJMUI#--XTFDVic5eBGPTRF^{54T&Oint1%JfCn|HNCLj{52lGQ{IXo{0;*x?Z9G?N*MKI@wv2r>l%{y6p(=W;L?{7fdLA$P^yer5D5I4AMFRY`;;A)nW8lJ0&LL*hhi6}A}?;=bQwOsF1`b5-$+Z3M>!&peOU3OfI?Rw9k!jiNfucr6qmdCeMTIQJJDX)@}gY_o=FT*b<cw3p<bF7$6^9U9<7jLB6x8~4uD$nAhT5IzJbf&1wG>PB@5(vjlav<Gu<!n+X>$tgM^``G6G(-3F|7Yi;RihYoRf}HA6lCXnz$2!#3?43owG2SkfUc;k9xZrSBBB6A@_$MjW8%g?eb7c}|LVCZewRc-SP~W9y-vNfvj1dpe<S0viiA^-zWjdp{~0C7I${9`&^XeM0Pa=mnHS(Wn=*ld%sLR7c@B5(+@Io*?<RzST2iQdg%Melwo@}TAIYqMXsBMb=B-C=Bbs`hgh(0_EpvxSI^Ty!#a8z^=%TJ8qIAtC>?-P0<MW{wA`)$&I8;cg@_3;L%IB94=s`5|(l7JR?}3kW5`4DZM(s7k8-vV>e~kcFYB-vMXQ7gH7*@<JX`0AV+0-G6N2dp8>>}RCq^-!gtcR|~iFxt3C>&#kZ|_O8Ueo-du;r6i<dAuWf+q-`vRI7MhJ)wK^ogZENP#@8CqC@+BfzU)SvP*8D;Qtrl4xqN!Q6?>`5M(`O@(7r+hPCOnW<VRn*x+?`%|PbY*Bh4_(yb#oU4(@QpjLkF5k_adv8mzrqGoPa*Hf+>a3CiJ@9`cNOvV`zf@KGCR&FN%89Ou7w@yFAb@^{g)=h>wJI-19dw?d5d8q!kXEIE+gEL+c)n57Ggmigt_p*UtSmvTb-TZJ`d^sJFZzlOc3LPe&&htWvOqjZY;^aue5BT~Dx{14hVLqm7CKVQLuhhXaiP|;7Z{5iy*^wdv*l}qs*Jtpo)?2znu!W3el*ve%s@nLOFIS*<%+7C5>J`5qmld$v18Y?C0@M(%rM)JENNE+%lT@fE`*h_Z=)Cnd2l^Zp+!=7XR=E>9HSDDj7n%G+&4MdcbTk`V8KTLQAq98)WusG7_mH%*s8XXQPbewG(3EQq=$_=57Gr|L49Q9Y)b3hI7?>?cQg{6kWFbQ)sK4`%n-X^<Q7)SbYal`V|g?P^?Syw<rPPyBv|YmccEf`d!Hvz)g~q$5kw&iUv==wc>uByp$;kokbuHGu5B^qp&Fe$2t=nFs!-1nA1g)7TzCyOB>(PtmP;y)#$AT8Fyh#!8|r4-)Lld9R6%F{T^dgmoV=R!00*?<CazeS{zDxTY|YoVF#;jc00Kgzy4shCNfX=UzQTzxgC-wU$qa>OsQ^Q3hKf7oHi$SOzPrL0E^8uA#^giQDg&*8TEg};k6B*Zfd#VE{-VF^LAhu)Y5>x-qe=4vP9Fgkcu*U==80NLr8@)eXp``P7604dY^d&JbS{-DlmvhL3@=Niu>bZuQ9)V7#6*0f`pSY(WS>%?+Gfm{afNahJuXUwYdzzfDu}Y}1>BjEx%*V+)Ub5<|8a=Ew-E6^x{-}ljbD?5(uyokJZCc`T6M1cmD=|&dwMbN1oby~3)Hq#(#8yC4wKg*(s?f)k}!nEZJ_ziy2!W-bckr^f?{ASM9eza;CaV167UPuHAI$yp)oUGP5toql)Y%P{W)WyaUJ|=%?Lz3F(3cWgNll`VS|3Q{A>M(1dRWz0-#z(805IH+WJ%UWnx_>>i5&#j_1==BO444%oOnHIxv+^(H3Ozgz&`3|3lGM1+lKxVz|OB69KP1uU}g<Y=VG9eF}i;cTr`WEY+OuZ&MF1_pL)uhh=Hih}4i5{~SZ`!8)1mA(H%R;@*`kU6N}c%s(Jy1+^asQ0?i@J)~v`b<^ZVWXEyt#C;I5=1{-|fqPHV+TgT%|I<o^`uOVN3|??!Yfb{|)|^%h$itF1F~stGPymuCo1;Z_r6@Jbt%&@8Pq*LjO|Txt8^+g$FperF8Q%XAet_CNDfQQ<jPC;&Qsqva0*im$Kgeo|!|tNNvlN2I!<fJ+30_w(3j#L_-3WQ!3N2;T`tBZIapJ0HOsziCX<dQQhT=X-8S2(AV(dfZ`X2OE4#~0~=je^^`Jw}Taq*1o-=C}Pl&0g<0-|<Kp}y-vxU0++3^$M>91G~Mmq0=Q2YbPhaTlm?G^1#&!RMt&>vid+AWl>qOOa@>!3QOpd<i`$VngSNN1GGzcf^!sGDL%YZycqgY4u2&GI|zTakuHaWiV7x)Gy4SzRwVcfk4YQJ6X1!bj@II6@htow!Z&=B&;^qcER-=xPfjfm|Mf9v?I=(4mFYk;)PI_ExS<d*+E=;pT&(do2It3N{$it-By6{`ur3Q19JmrL0$xru7yl1rJXsE(}HSh`folI(XVJ`vWgi2JeG50C6=!XTM5yOA{emYOc$-YBFG7T|H`PC;f#-Im1?#drff$XGKX{|MA_S1)Vjx^2?sl}p9xEX4mYp*?M}LY8RpBZKEd)7vt{$O{kKKS3k$G!#kaSh6(tN6ty|HiIJ^a9kgCCbp)pyQ&FDF6V~&3%$e_(+C=->=aXtMA#FULVRe_AkcBv}16Q30rW)%Y|4-CY7FcNtdRt|3=atR?ZI-U#3+~kB{2ygT2Qaz;7-3uw<?TwF4JmVwEryTP+8L6XdD&|QizJGTpq<T++Vg;bSun4WA_IOR{2VBe+Z&BNk9_1F$-zj){ojOGL>B8d@Fv*vdEJVV%zLx&Y_((@vn`Q>OAU9yaa)zcZ^T0w6cC-{?o!REN1c+)IuQILfB#?s96%@U~WBA~b|I9pthlM+x5wyV$vJ8V<90}uSTiIN}J&yr$lF1>(pXbR>ioAL0TJ+VF8+u}9peKeuI>mm>^hv{4D9xSlqJE}P$d%RUx3Ra0_Jd;YQVA~TC{DLAUW1B@-m)7BQtRm+a)ftQu?EYnE*W$Ln67VyTwcasMM=X&-4?^v)4_z>%tpO%Z<6&@e6Toyz#R!P4mO8qz;qSVV0b>1sAgMv9Ms*HTuAshiwayAs%K#onX4L|nMTxc=`-iDla|nL^@8&V<t7Lu66&`jAY^3TrepE}gDOeCM9>U`*sIXRZ1v@L;Ly=eqGb50s%*~(=V(++KMRPnD_42_M2k-ntXdW2Rk>ynrKxP3!7y@?m6$tAre5h4bw75TJMi9Vf%%{E+HM5?N9ZLzUh#}vQ3hpLo587w8Fs4G($V(OrC_9n=H$!>qdD@Ut?Ftxw8Orj$eW3FiBx3ytuT!_21zccvM)T{r4}rvozkFl`6>A2D=M?u%0o4LD}|~n1Q~@6(-DC5$O7z<#L~LGgVGE5$XHJC3a5fzg7iEq09sLn+SON{_{T#es^Ks3*4DNN+Cw>R3wak$E`Ab70p?4b9bpiRCA^{8h0+Lnkv9NjHA;rPIGh6e2f6P<EJ~&}zDci7o=ymz&lrRGv5A%uw&zlscZYuep(P05RQd)o7FASYKmW$exwd)F7Z%J3&>e(Ki6*4Iiju<`BV9tk23ZLK3{E$@CyLtWHxCwWo;n)ZD4KGp`zkk37G?4HW)%UO8;VIXKph?B)zhg%(gjFv#U5!0b$sMSF^jF6odpFU0IuXhX*@!d73>PQ#z<Hr`W)zg7&mYkX7=@(U%0Av3qJa@L0B}%u81gMW}_*kj2K%M7S^7bEkW6%6_k8(4*2Of0G;UAEKoNIji{YlZjg!vS`S>}mN)`$oW(-^*COeM8lwzmLJ$9M>soVRNOeqsl~Ip$LSP;n9yNNut$0E(=BY!;WyPi7?D0P(RjMqy?pZa0DKWOx2b;dQ%n>^!1|Uqn{nBZDStGm}hTFL0EgHxIS8&QMLD0SRyX6F>258PUeqigGp6{4tZ^+%C!~&@K{M_&{ODxC#;*8r51wS--)LVZB6kz-}XVwGhLYm063jj#hKb;7ZaOHq56d&rz#Ncg*rOHIv90lks#-4SDPe9oM1o&*WsUW<Y)=Ptc9KJFTUt1xS?{b9D9$ko-7a*&GWmj(jO#5WOl(-cL_ve8H7=}L)S5lwf6@Z>-uq9xOWY3dOkCX=vfOrniwz?MkU3UfB^J)3n6c7&HU<TzASl4QSbXeru$zTa14|kDv!6u4wu3ZB!3cCR|A7z0ku_CRg5XE1fBhue$?R4mWv<+MBm1igSn&w=Y%ydr!*=#C8#bLl%paayFpJ5t~p?D^=bIzkI6yiq2f^7=oC*K=`Bmv!lLy-QU(1kW^R+r*4@2U^rZ0P8<zG|fFfcccweRh<gI7OeYcTx731Ss-$Oi~ooHAzP;80xyG(H`vaG{}&C1;C8Xpd8hpvlY1bVVOxb=IEiRbU}`W!+;&L(R7D8-w&fhgPLN+YYr%M#l%w9e|s&}IX5&x^<x3h9Hu{ZCKaX$G!&fN$!w{asAJxg=$Kepdw?7X`(9;@&UaB4B2>>j=n8ucOxa*zF^!9EFKmOYbp3*^2!z^h4#@5uvaxoGn-!I)g32Sh_*qixlD4q#nYmcF8`?<-m|a*s2};*%e<miL#u1wszG=enN>#~deiI*IVdCFLipEySpxaVa&uB2eEvN$Am+dqHQap1=c?&0qC0U=#^45cyIOsBPM7iT+3S!Ym%>Wbm1x18kiBt+mYZ01l_N15nu<9qG0P7n$BsB0!=Nv%5fXnl{Rc!Xw16tLOo*2?K)|(BQwcYHpFS;7ktI7J@g@*>cr-w(7)u88P>m;Vt^C*Ltia-?;p3f7m&cVW+)dKGZ65_{Ng^#Io&8BOAX^j}<dcdTjpoA~F<<#he)*%h5@}S2&N!=?NMOkr!k7vpi#Y?oE4uY$(SrffAg`>`7FMFz9Z|CwwJl>eHGobupOn1ie<D0IW7HomO8>B|&uEBt^F~wWJPVH!K%Hk3MnU0P3szwon5_Zb&UhH~OQ958!TEh<y+<p7P!A>ZaX!6t$xC1WJiwMgwdN|Z^eb*w+<?NRP5}U;@Fl<6|etsw|D6mi(mZn)#B+liysfjPJ^IP0%M(2B}uX>iid%uLgvpKoq=cziIIaX8~G_dla!u}$rslHD5wewHVPOac(r042pk!6#?PS?egMc~~xbh#uo?|i6632rsj$ny{^{>4q(e#`U|ZdYy;+&q9!H`oD^^-{zmN=zu39&6y0gYi#&m>lu}I7}R0=Y?0YxR#)VCm3jnQ@-Tc;oMfU<q$wYED*ZAFdj;PrQqcb)I=KfK@2<&7ZrBrY4j2G0fmV*2TR+I%JATUp2c5+EghLYwC!S*J6w;j*{HzD+6g^=puySmaezyI$F4;+CcNV^WkEgm>W)p@Dx3gvnJzvOOB1<ya19h<NL>ipauJbxf9jf!FQNKTq1!hFst_dwFu$R@h>3{-`!NHu!o#89C037$Ov-_t#N%6-A02P4TbJbLq?%EzQ|rBf*G7s7o0jPk5DvLQ%T^(I>CrJmH&L5t<wEiEIltJrh`d$)Y@U}=qy&DTsvcHZDqIv<IFAiSQ$w|RTn4$j^&UmRE5le4M7dlNFISFVX+DvmpQZ0Qi7e@G1axc#-$D-KIGqh{eAAg48B=N0*1ZJLvjM;b{f()gMKVSqUNk6ZUx0q*tP};7Dapti1(AgYux$yYPT0UEoM0RGEY2=-G`VYM>?*>EwmJi3D9_oidNU1aQ8)t$>+9%*Z5kL_t3tQOBgQJ!e)YA$fF=WqaB%5+lP{q*dF8PdWhtk*8!{a<;4dgUqHeK_MycK-(1B%q5f^9|mN|!5g1Ed<YR)d6!u?+j0q<3t9dVnIwSJz|iUMGg9MOBrwyjaW+_V<LB**{^2M%qcWDeq8`~1iEB;s$$N2V+^o|b&LoA;IHK_w}Z0N*PWLv$2>53>Cb2O1k6UpkINxNF3PnglG5tcgrvYZf<}7$g&-fG^0=-V6NRgYc#)P46d38c1Y4QNB(xYXV78YoD>+pYD_i5EJj#mLQ>#wJCKdC_sL`gp{bL2U4UlK$6L09x@VBpn5M$zM9Q%*wa7m?QFDI#vFQ(Pif*_nIn)_K3V_4<xM~>PCz2eC3nN-;c>elQ{Q52Au%MjS1qS)nd_cZQgwx}oUMAMqa_N`qsxQFCPAx}64&>%x-tHtBVS{r+4QPn>@M~C<Iocv<=5v1(G-q;4vSbE5X@Sl=q(Wnno*5yw354Na_H`i_*?+u-~kJ8z2cb9VH@z~!b3oqETR1D-m-8(pGoE?+&DTNcl62=qVn{6G@^cWH77Lx(e}W%tFeYH)!OY4Y?=3%ZWD0_rL4xb{Zeo&2je5x1e<1GcjW`5CO-aeV9_y%EbB2h6(_vrmkgoEDXQUFI`z@pDw0Y#_S1j|3Rv+P0MbHgXG8S<Rs!Ww0Q~%fBe5U#fS5)ez7RXeS<z%$P~W2!<+Qr6VK?y|R_7o=)5~q5M<|yAu8{*~)ybqc^PIrqiDM?lwH&Bk2Y!-(SpL;yepeywUob|OxOmeNs}kYeCD9=&p+Ol#d|cnVIyfn?S&9QSGk$|I22aED^E;3XAs{2f$b5FK<7D>&68BdStbTQg82#Sf`i~412_fjS6$!`$!R07jtA<dA+tOuSC$^k-R0vJKJwVsTw(&(bhb(OPK6NPIjNm#fOp~E039lp(2mhEPtu#bIQ7zja?m@g{F^rY-(&T2$>RC^;Zt?-u+^k|D#1^{k9UFF)-A8nh((A+(-kPnp`>-**abbXvN%*N!U!%J+n)g#$Kc_T)R-?Rq1<zhkO7P4VMdL}+FRrAW^j$$d^}n=}WMqKYizSff&)|9eF!+z?zmk2Zn{2;ISA}+@3+u*Ny#=1r)x<T9%mD$FW=!RKHA%7hgP+`~R&B?^k0eBKIi__5q%cXC@Niv}ax!<vC`sKN<%@TRCo)#<-5oELDykil`BghayS;oP^_3Spky<#m{@*XQV`INzJF5O84<us%!<ZA-Yd%!rryURptZ;Kh4#&aFq?z<JG4hqddI-&QR%?v~<j`^30&O703M14xYb6W&)~)+^o<ndGvdYiVzDv(QqCP<0|9{c@B2>J;-(in=IB0=+Krc7OsjW5;jfd6Sn4vjtxXEEqetv#z+^tT}&L3_W=}#s5R*_#L(dnF_qpkKT5hZS$b8Qt8o6#2`BpX@VO$SH~R7|aA1%>VFOiSd14|?y)z?_cJ7%LC}^h=%+7K`SSHY@U24<xW+Mq(A+(#C4-GhI=0^1M3HkUVVECKh{8Pe%7BdM3&85RyufOLQRr<TnPak@b-3+JRjv&3|gP8fo>UMvtIzK=AT1GWf-cF1BmjXq%-<B`xx$AKwJFpeSAeVyQC*iLM!6OgxJXLB4C0Ge)*s^r<~qo*u*m8^@&%hs8?(m45_bdQi_F8d_B|dU0+9V!%TW#X29z2w5Y4hpdO9mN!)KS<BN1$u9Cd@<rJ^Ne8zr%ZzmS@!#pZjlr+f7L>}B^-~iGZiTGX?hYopziC%?flkM7hleRc@~O!MCZ3Jt9f%2HM)tTa4+s*K8y&>phm=K$xPWn6z|Nk`^zbL^iSQQacAV|?`e~Q#geY&<e0P|2>_$19ucP)OLgsn^O1(mtwXIZ|Ql|kFL6Ku3E|>cTM>yXaI)q^#or=zNOYoJZLoDOc@DaE%Qjh%7W88ZBz2mCityxc>_z$3ft3~0$gt`wnB>RTOK-ZXzTJ@1_#rqHK`E6Q=YWK=>b^`N?mEn-~OPulx896W{#n=K1yH^0vCdAyx_EBsH51dt(*~Oh2{l+M<jM*3}e0jUFy9!hHhDW`FxZk-&Wtdzh<w4?c&C<&-)bvi0XGr;mfZex(ooCiXrcnPBUTBt5G+Bm;V_xqqHXgH#G6L7*=*}F;x(BvzXl9Y-{Y_ixJd}@AQlOI=@W3Y(OPfqkp;}1!njukL78rVYRsj6^%3#+G`p4V)p$*PYH$)>xuIo*ZTqjm-u%74PDKw8(%o(21c~>tvP;jWx<Z|BniaWy0ql11<@VoRd^=?<=XWw#D1l-EjoGW{~t_kXM`4Lo701F=~?NSly(CDS;h9fjhKQ5*PUK;-6J4>T#gLwrqDvoXfo}n71wlEHrr>6$bgBJGGFwnyBLc7Dvk_Q>tfUmOPBAa@>o1|Y}3_-DaC0800`#vz2?JGE?%xGZle=Pnds2G{)82iW$(n+Bhsy2cvpU093{MPjWTSijrAe^T!fY;Da$fdm!HX6-O)-lKSP)ef96W90>PkExNjVF2&R4E^yi~QOw;tl0%2TNO6LNmtg>g!klioN^+YO2gy+2u3Dn~0V72&>Xvr<$0BDgAINKPQ=F3PN!uHmgAs=~!;>AsYmlA{eUw@BLwRJGY#J0FH`UU$~J3eSj+b;E>~=y-+0enYK8=F2#A2qrP2v{BpF_Zdw)Fva^><_rk?#P=-@x{^DSW425CZh*~k#nQqpoTz1wW*;!0~Rr;+3w)baAXsK8Od=1o8z??S^Fft@5^HYMwKn{kCq`+JdK?Pg)v8oczV2N4kglA<L9E)`n*nhoJP?7~<Q#U?15i?~VuABG3Yv`6JTlNq$M)czZax2p#;cWBrBZCQ4fbn80SIlcoH~^#6?HJ=qW%zXCnkx{#%n2eqbAI-V#V`dim27IGUtw*Dc{FB-##Y5v!Qd*_6L5CNv_ak)fA6+!18r+&<l`v&L?S6$kixS6e#rpjzp1~(EMv`R;;V;J*yE^=qK%_Y>cE>A@-B;56&y86dgOv623y|(HqzLlS6%bH;qyj3AJ#d?KUn+UzhtD7{GiAvp%`6>Lbuc$c(Rlst4KO-!O5m!3mzqglHuKyNk55;kpUe+U7PMdf!8<Hi<6+zpiG}vK}VYVOd*acobLGQcHlopbU<?@Oc-xSf-9lPiIby19UiDI?}T44OvmUkQxFmvsEM(l&_#V~)WK(n&44eMIjE30R!4TL;3svY9hQJVKj1<qIJR#LmdlGNw7@uiM;x7O1kvy@BGFLMqYN5hR+86MEk|QoeNe%|NTWtahW%to#umq$X5Vq7CA5yDjUVPa^W_piYW^DOVkttO9g4o=sB5{miKNr&W@AB*UJq|avRww_%i~>u08ba}>^5p{0ZgPyZ!=9!bkn_N_Aw}ZKRM3L9g=IXAvG+~Wj)JOI4U}Hp@!n=f@D!dIy<Zt+hv+GjD%^Pl{Gv8jd^Oogb9-zv#>zB-07O}thQGJ?hMAvC_uM4J8B<dbir9SS1@2&H2p+Rl?0`qg|Hz~Ro_Zs^I~RI`kC+dbM`->Lx5`VVYH4g5+2jJWY`o~@O^hk*#XXB$ZRK26AOMZMn|+}Lk385#K>MYR|sZ~6Hm+BEqLa@6I-e<RXvs`62*QO^7shP*1hrw*F6%&iR^4`O{Kc!>{eyRtRw>Q;qHb?@o>-_7Y-2Dh9dvH?zsQ09|e)0XQ<eDz>}9iH=V{u6v^f{oTwfaU6y2b$Xp<p8xirkdDzJFfn^yZI7y(IO7qL8?Si)p&Cjn01QicHk}Lsv2|DK80cj#5EY?qUqEZom`Wzf3_>bD8+Pc7-CnI)Auk+uLbh52HT`FZ3og31Y1L%_uhfpqNn);V;W5b~-pxPN^>mC)Z#x|`eMe)^L)_VSo%f8lAxdhkxs*)z!SPe|xHG_UG>p2=IWkI$pfS!JdXG3~+h1sini2(e2+87JUk;#qqaW52X?&p1AYA~u4H<>F@<=<{bb%Vp;eKRO&MM&vPyn23)yA2Zsp#UY)avB65ngpiv5My|?8tv7#j&Haxq9Ct32;FRNPkN+s8t(^heJ`F)r;~j(E_x->6bWUv*m-A=pI(~)RqE~g0HU?!i3sWlkUSmb=myJ~v%!gm?jqVD>_=AGU7q9GU_u;d*8+pR(hn08S0gd0=1%Qdh@aE(N&2KQM&;RIxVNHs7Qx~eJRBd5!>6eA?ZpiOHvv1C@=#7PGz?HldUzpscN8gNNq=S;Vrn$dxYE^0P;7OvW|}yqgaUk<QHNRx%&D@{TgVRSkzHbh5p;!@d)_AgFi>hwgX?+&g{Tdk4Jcbs2Rx+BzDa{6B}>^V-W6h4mA;S{nE%T)3*z{+Pbw1Ng-EYRkc%ZKd-z;$35jSXfRrNvW537bTjn>#K0k)}!U0TJP-#i7MO<=OhXFNefEuuv3wbzZgJnUlyXI)O_Dm}wP6F@D7vRkwtn||U5CauTz%8`B1^6^8gyl*cwg_u7yMfI2M>2hywEUJ*oe%|^HG1Y7X#`Jf$=_*=kJFW}y_LBaGdrhWDvj*0QGciy3c1%!>`CvHeky~1tq5U!^~4k)4&vb~8wAFgY?1`gaWIvfh-oqvdr7x}T-Qs4l_?YaofJFo`~*ys*+_l!S0bAdf}Dv<)kFqAt^nB_Y06obo(tD_$*IIu3JZP%42l+Us!|1vlN*c3TrbM*@+~-X27P1Uz_8SpY!ilxUDozH5N((%+w(Yw_`(edW~}37UA1H~2c|uhe<>h1sKIKxE%y=`R6&}CAEtAM9b0<byMM;uRGf-CT+kfz*(c;Kh|=2eiSkwZS&#i@?`gVyrr|fey4&|+Im5Z(W8ajS2#_4P$JLEHhq;x#dB|5eE)SIt>2rm5<}LU}o{mX0vpA%G5}XJ$1TZmNQd5Kv0Dh#BEr+}42PG`2Ad)r)7sb*UG|7ggX?oRr=yx*5u@8k0)hZE>oHUY%IQ4UavKp_}DlCgDnXNDSew3rMg!qJ_d;8_%NkT!|UVMovRdPiodz#R{e#-5?<>O=<S9}SsZloGLLc}JAuV;dB(;nMJKm6Q6#D$bh*#NE@!rb*AW}?zPzhAWq!ZUJUl4M}m3#*2^=`EL`v06|#Y=THAHEsZFYB(U_<hAhc-R)<f+J)v3l-`y^{fNp>`hBA|-2FlZIphm2L@}8%L=d$u)3||PJH;>pW3te~gr=b1L+7D`fXDm6F17<t<%bdxDJ-+EWga3%g(3Z-Lr*FaZtRJ@84k6dkr0032fEm!!Z)g4DOL}mT3RCsI*@{)UC&|m`3VF(SfWgy0ko?^7Zq3~m?kKoA{fHL#VrPVZrLUcCj()welH)I;h=7xsZ{g(5}6C5`=~3-bQ^NUJOgdH5a|D!+KOlYag!&7Nqu^yzlA~#1bulVN4-Pq2<KZ9HLzxuXVjSy#74KAXsRlH?|uxL$|8hSVJ(fb^QJF3sc29VvJ8>-mo@|#&*$I3TAayiNr{6s_8{w;0YHSs@cPbvYadJ+Ck92}IVa#uX8>_F1o*ceNnpe^fU*aaMxd90d}AL+{1JstSRNBv0_JC<m6CyDK*py`S0?+YxwOY4>FPV@QnHJK{rpN~US-`&yi9%l!^>&}gh`X^sjz&Xpa@8eq<>Ux;$lW1A(rDPlMT(J!7;2pN|>kQJWxFzA-oBX#6u+OmaN)VvXDd<2K|!+V>{hGI(*CTW;>i-+nxsIsuyMs&*ifWj#44VS{}>r7(R*L?Aec4FqS2gAR31OP3CeOV;9i#dZAk&z3=-EqCJ6#S6-kwX<ZQU!0_{8%1;_z^=oF@;z77yzFX1Io~9}?zAT@#8kL?K(#;K)RbAtgAG^EFooE5q-13SAjC_bZbJlp&q*=j9BQT&{J(*XN4&#nnl*UY{dgQ8+W<up6b%Aj4L-)wuh2N1L4xP?hcA_ZR`N;}9EN5ew>Ol$bhun;Cf&CRGr4xDSBQ56gAZ*fk=n*POAZ^Vr-kBB4RA1?<2bTH1BdA2cM6|~TWS(n?xnkJ?9yA@~k+jr6B36>$xd+mmcErL|S;C3%S|^G`_)ZWQeFW$3T*3#5ezwKvjm21L`u3J%4k%*B_t=KYUV_xt0Rh;Z+Do_>rpcunLJNT`=S=j_!f|AZ`hOUXa!WKhYo`wRPleTSdb|~YrI>n-r=qjIVVd1q*?4Bs3-;|CGa}JDfn9j^fY&+?<5f@VO_sUB0(Pii@W=pv3uK)*ihvmDmewO=W#fn=>@IPNrTQ4VmGR$pVu$1T3Gc-yw_gSh8;)8%IG4fC?h<@9vm(8X@uoh-Pw+&xsBLf%3^t4`1OvP?_U1DbS>w#}idUo@*Oq};L@BOXjW=S%6w1KzjL8i81y-7QL3Yq%TDSI{jV&i!tDPwbt>8CLg0@al8Zo>u-aRMFXF5UJ5QaYV3S0p&^<?y#j+!H;zU`nLuLB8<ttTp$+_u<YXt<mmkbI|Qnn-7IBP;C7H^>QY8A8-h`k?e>nr4tzN*qo5!04~YU2#O0u2%Q*9mJsmuuYTx{_>k@36*?+ucDDBJ4`~0lPOWF!H`IX(KxR4mBk5yf)-;3ES>Rak8$7^>VBjZf&LBzkA0T5Nb5v4<1vJW&q?cvXxXI7sw0qeKNL$zVw~0UyhS!PZrI1(y4*h;eodPA*FuB8Pxl;!rj1Mik5jgA_Xd!7EdUc~06Wy0EFt3-pQuF5!vqPw#7<Ex1(ykL&M9rVqBNnB>3>X(DYsLibDdfCD@Ma|l09|6C5D)hyhyU`69iq95}Oib&hsYz=+`9k*@Vq}l#156#FtAQL3}am7>XE>H}klDvqWJ}tirx)bzZ6Y?xxA2$L8E)C)U6Ox*+%~$7Ik>+yfoJJi0V?^kj5s=*UXbayUiTu?pJ=o}Vw4Q;4hB@O-UVt=mj}dm&~9jDR3i&<C8Z`P56o!enjYgV^s~UMzF{!A_86PO9P$7;@ruu@GoJ5!P)6)jMvD4~Lh;tH=4fX&Mw5jG>T1UEd#v;xI=J5<a1M4zl`E1JAB(7G7C%S#2L5UNOhh5Y7I{Z)H;4ZOKpZb589n<}nxjcBidV-i6`S@8rId(Y<J5ay8DcoA|ZXgSw28BBb?-jS>_$V3_WB2enAEG0aiCGzTBW#`!5f#qDXKIn@|%jPu)g2bXJ+39N2B4G*|Aj`i-C`4{+4;`CzywuPoFY12oeT?G_6vdvrY*AVD4rcOlP<X7}v9<6U}l!^F8bLlGinj5Tr((!$Rr0~|5eiDhSKl`Q+eO}r`UVkzxJX=Kn6@O4XUdhY_t={I1a${66r&m=YsaxkkVn}aEmN4GLt&$|pca{1@dmu2Jo%7t1z|A*v)Z%^UfyIRB!$uaw>}VayOT!92@K~5K=PjCpFyopU+2c%gi3uc3tD|yTqBBz|28hYS{xT|IN6I7IJY;i(7arq*qxEK@-$Ejbqd6#a`3WwEz^p&vsTs4wWz)D(mjY_6YAgVOY27Sh0bA#WQ`pJT$1Q^6p-DF{inlI3<|6szw{O=k4JW+ODMzAX1nguRH>P7pj?v7CaE(CoJ67n#_;pn-(1xZ?{iM~(FCf71XM3E8y5aq<;4u#hiYKdwR^F|PhvZsOHk6*~CaT$Aa%21y-J3Q8!{vnU`(<Z?;G{|&q);T>{9`%rT8RPx(nPMUer<J*Zb%~v<Ynlb9Eq)3Dkqrmd&Vl#$>Z@unDOcy$vc4O2vX?K7KndI*f*My{20fY=xa&aF$dQLK^lh2^0tG--L_Nl0lqEOr{WnO-z)1g>cb`&OwV+|N_eqdnM@J7JbbrJrb0pzS|wgQM~WnEuM`sq-H;UIcFqfo3&u0R4It6CvQK+*L7P-{Q+|*y4orbxAoEaC<r!e&<-OD9T;s$<f?qJJd+%*20IYSW2f>oW5FP6~1>EEsu#>3<eoPPlZkOWN(TYX$Kat-|sFmZZRDqBUASKd2k*ps43H!jJl!+f!?zAD5jG;k%!_r?qs}QnZ^JmNd$>b?#Zi`iVW<hx~JwQbJ77_7@WG{wM%s8o3zC-?aOg9gO)pb_MoJrWHcb!6Jz}&PoNse+FL!1REXSg!TnC6?@C4o_D%zh$<Hi>au)&A8L#)VhWHeWsKx}I)cFoX^1S2!@!(rp}-3_kf=XChK8@$u@QSP^ZcfX5pU@d{wnoA&Hi7a#cGl;+ylnCZ)V)|Qf5^KSuP(5iC%M_uI~JqdPf+8+Tp(dN!F)9yFQLz)I}R<)FB#Z3t(yhDAv%NY2o2FPmde(8<pxJUXa*|5@9oD!@ou5z*NfypH1wYa^3WI)!SqkrZpISCSGAXqTT322r|<W<y6Fb>?_Nc;Tg4zp!ObSJgn2szut<KU);sK$BA(X@j6=1Eeqkro8**q21+m6ePHGD>r2prZLt9_SOOrD8aE4{CGN&Cwymhhu#~am<HJ$)F|>Z&In~GvVURU$&waHt2|!hkHKQlC-~S_G=K|!qkf8W@y)2;9Agg5O?Zm43w1li_FNq&8{ne08TzHivlB}t1FCM`f;g{gu%84wx3eb{2)yaJ4Do-b|N54;-H|A6gpt@A&vh73=$MR`@G}?>`?zq$FZS{vkb)V_`7avqoj;*HN<nq3HZoRE<ES*CQFz|yz15iyXTssS;}McN0+3h;F{5q70YI!Y3Oa1K&Qi^uOKNJ7I!N3M!-(F1=ZaqCzAP6|F*SW=+iRw&x~jo@MzRQze`%ByN?Fkbah_EbKjUOhx?|>T*yLFr&}p8=GTm<`64|bm$k<8TnA^J8-I6Ks^d=>vt%`-9TGr+lohzBBIqJO<}-cZDv}_I@D42f8gh6v9Eh8jGMvLVjGP8TaPF}PZu7VI8}EjEUmF^yyT;@A@U0Gk|4=aKTbK>qJo9tj+X9}M8JSWJsQRC%^=)J`TmiS@mbk76<m?hr8S5gJR6R7U5&c6xHmy7#UD|m5V%2Wk9D?`_l1yB6a18jl^vb$gL76fJ0k_22uUEW{wy`bl_prJ^)m7Or3%C1ozfWt{_>$SB3J}ssjXDt(gs*^5z?yuR#TJCi%Wp4EW|d(MyU`i^HV9EJ<PUNYbcezD(YISVQHc2sGAVvR6>8zK%5S8#ySB)&0&H+GPxkVa$-PdL+BFJ_mLXJ`cRX#~+ucWL8uxpV%%>y^ViT)JQ}7a@As@lxol;xBjpse#Xa=r7>1hoq-f;@10V~atnct_gUS_L;s)P(>!l5YdfBW8n!*%Sz>P~b=R{jqSd<i4nkNQ1qx}{mpTo41%&iOc;Q~xl|YejAS;!WWJCFzn9H?c*WO<iOO>gfq+$py#f$<3xDOJ}^wEqZ)J9#J$3kKVIH?EohC%&hUS1HN>_;TS=nPKX>;=^j-s?@2zY$G#j6Faa5A96!~n!G(7d7&tOR=R0F#^y22Oy?+z98l;%20LpE8+X)x~36mg`KJm9)tr$W;!|n;eznLbw08nu81bj)_P86+S3rbDGgsdcJnAHfX{3zrG^*-A=8~4>0>6y6ZGKo8lT688_%_jz>J+u~))qen?*c(c0QTu7#gpsKN`H;$GHra_x?%6Lq=I<kw8L=gbLL(zF=KTW1cG@^k;-HlQ;Ee))hbuEZjIpfUjVp=INLaw1=r@AX+gwx#%%)Z@k$tSaC$7rT{iE|ZGS!aB9eM}~Y+-OeT+kpXB0kXM=X|%~9~p21xlA)w>I{=*2-5uY>U$%fxnbwOvgLV<kwc)44rI}9lWfI939xn80Oc@^s_h4wzPi{JQi^b<Dq0OVV-*Csja0JP$Vtr&)L7dP*PlY)O)CT2xQhtnv;f}+tskB&)kO<IbBA5!70!|5JDIM>gKV8LzT(kO60k3Ao~s;S|5}dCU9E{H{uvj<@<!)Y_{HV!x9Lhtshs6@;c>cZn%;#rgj}y3N#m{zg41&W>)xb=GPBb>q1LPtE()b&v4ier!AgS%eDli<8+Fqww5bJmBZ_U_MhWD7IHy?2F6ua)5mriubVylcw?thzcWdR4*c&b3iyy@<_^COeP1NbA0+J3xZK!)3?nIY$P!kLX9Gfu20rM{<aY}N$R5s)%&C2jfrrT*yehX~^LP*;pEAxf%05IY3Bi=bP>xz>)ePk_C4~c=7Sunhw#q4#9U2LRPTfzn#>h%--%&SzcAkaCDnAkE2=%y}Hn<JGG=?E%2TmKF-+ELzQU`hRG*yC&29=poW)=L!Dl{5N0brHc~J9Fl}TSb8N@<P?S40w~?Aw2H`Toq^Z#95rt(>t(a2qzK#z<BKEt4lW%sfnV8P(ar1FP({2aA%$>+i~8!WFs$u$#RqSMK%M%TfHG$3FH8cn`v2XP>3NzFBj4x^+rxr)9T(0VQ<>3BlH&1OUk!{@?1dCuu~3LaGWxawW)48Hou!_0Z$dZ3df%|&JFJ$U!{%h8P@CTxrHl@aWR?fW=1eIcN;^r(+~gzcsEhpR{XjYizG&v7F;uQupz7t%!3^jElyetCqo1<RMhvkLWKQbO=9F=j6~7Q9;0BqSyyLq=TwfU1@O!xI3V1K)49k_!hsEZ+t}Tk%7z-6q-1`bNrw3kxe8&T{TovFtKwQeL}-BrOtAo3vIG<ua4Sl3kPHK%z~_gQ^n|@DA|erc|NqYyKmj%ZH31Ad-L8F2<cdG|<wFmlSINq{ahGtlM;OW|P6=x<{X>YfQgbu&DYt^ns@ueav#}rMS)zd9s6xVMZBU?9nDW&<ep~2bAs0&WFq)t%;Np{QU1FY*Mc5rGrh%*kzyg2(1Gq*72nC=C=mDrn7%WSu@OtQc(5KL*ug7-uVKPA6{t0&Mouc8*<rZ(1Ja{rP+N05s_!RoN$cRGUiVHKo<6?(?h64kC5CusPA&h9r7kkXc6}tB{_orgJxps;j#21m?JQ@O{1QiNFJ$!1x4(sYiSY)w??=#-y5=grUZ9~B`oD~-Q7lRBRVTwt6nMRl)MxBGwnJy&+w|R_bmm|mn4Z#h$<8ZwS=%_LGN0n{hLLpRnAcjSlBUocYD**?J&K8D`^_tLgdQxV%1ks8h@@3Ib-J^?j90F3dGIU62J`Wa1F4{wbNf0U-VWdrX_nDS(^eCm%C_mZ3R;W<K?udkNuaUnIIO&9t#SW)k^qKR`9CvV-ZNX_G525jngt4KiN7~$9n3(uRROXCauZB0AZg!jX!)zO@F0(=%9fE{qmE~+zkjCh-FlVSolr<7j4$;{7BFLH%nsy37aTpfHiCw?=YabiUHIh)ABm^xXlwLtl5-5iG9~2hOTqJgo1h;+MK_F-9Bx+!kwnf(a4OoEZ9ihyDSE$T}GjLh^+tP4@GWFqv<}zYfu#2)G5~eR8w8+-$pXR76X7aMaQ3zvkcNcFsFoZ*aeQ*(WC>3F@>?;?O7B5}s{PM7Io&n@spj_;$v%<C>iljjeXAr-MPzfU+Rc@|_vS2O75=ymQgoN`NO1MT;qpZ*5aM-v~2!Royg|j33A0iC55FAQ91g#G}PH<pN3}L5oh)cdBD6{)q>5L-rA4tXA$3%jqQqF`B71|&X#{`*?m^7&zn<&Qi7%?HjXz`jCX_63PVNJ-$31Q{sl!ZD+&+szb3cg4BxCrr=pxT<of}e&C>Sk!Up$u{gzX@^kX%=$~6J9)24<a-fl3t+*F6&T4G~DaMQC62wS`(%mg=Ddy3?JfDn8J1p1~pjzB3`;8jhpst8k7f({x)G|;Rd-86lo%mxo~`!qX^2J7yrh>Y~>Q>qT}Mqi?~QcPl_2LqG6gxy|g!#r=VavxW!1m1pVehgHww7*$?k-HdT&k!~|Q<6qV`PqBT6zc}5-!GlysmK{2aDD?#B@7Ya^4p<GDkmQc@r%^D&>2@EtS#?!hnS!)f(P?^196ODlUaLE~>q%9Lc#KnZru2~H+p4li&!<u(k3WkZ$0!K%LMc_RNck$*19)t<~2C1BgjmKA9Ao*Nqo+1gq<r@J}xk7oKgI+G?0C{*fVSY}d6Ps;9Gijq3x!$aso-phJzl%g;K4SP1QK;d84=Nf+&OW>~S8j-k*^!xshJ;|y<eRx;tR_OVLC!wkf4&`wL<lo+HxDB)L|6;5&p-7i?4(1%l%P0el-lxk+iZu0pzHu&!skqfScrP&xQl4&KYlC-ZH<KW4pLz!IDGgh#DfjJZ^|a@WkjDdQwdir&7H*TZy#}RE)239xorPOb0Flgu*VO-g?Pj`WJqf(MEoGqk8N?{G;orr43&R0edv*4Eap%dj>iMXuY_k$9)x-Xi7cozY)<ZeBtw=7Fi0SX!f_&tYGgWe1C3J2OGVR=5Dtz4ix7n%0st5S5P-oDfq{S^0OmoJPhYIz0(d#rk`<S8=eqT=*rH4HtSLMe`^$ti5sIpj-fr#lm>p6`AWEr4R_D%{g7i)oRE4edeX$$Boyk7VDh?EfXZTcN$EJ%e>nOa{045kD)}=W<C%>EruCBbSdD2u^Utd{D4v=QAPytPmY9RxX8sFanTr~q%a&8>g0v*m?Gm67n#>M~Pd@+`Qzst7&!V?*Y9i8NPzVh=e*e6Jg;$&HD!n!I?RX7><?+r39%`zcXWH<tH*G`U{IrIBT6*NqcldDEr9tH@zSx9^H7)(RVXPSeTXiA+Oedp%ci8A{Dn-2Q0*R?j)1||l!LR?)FFiW11c4upP{Y&ALm3nFruD%PDK8Ba_z#4)o%b+8=Gi-G3nO4^_Oz7OY1nl(-t`_ymQ%>l&PORY6lP3UQTE24qy>}H_RN|#?Ow8*+rnD%D+y#T3$RD4_U8gqGBbQfu2;~a$U^N`G#L3&yCWK@jB@+=;lUEHCBfR`pt|&=m$I^853xH%5vqZmXcyP{4d}Am%HY_(wQrt8dE`4R__#;u9s2)(6=|q#ZM)FZNjkaeytGCK+vLTWY1K3d+_quJ*K=W;xi12Y;4JUKX=V?vN2<)}Qlt36<hBeC`M4ExAS%W0i`|2xHX8(1W*Hi{`(fW+F^1*7)i<)jnUQ}J<L9Jx&(k5Zf+8rGsxa_nb^F}9|k!0j8yahS$P>(cG>64IJy$Lc^7O!NwyRRE-LC=wG6VTf6DAYDBTuz6+2yu~R>$K3Q1UE=Qhn+@|qV5Sx)#jQyKsn25W;qdf`R@+eTsk>x7)x_G3kQ-|Vocaq*YRO)@5Y`il|B>^#!~Q|LXbe=>vPM@!s5VV9EKMc-Q(BFFH@MEr78wk^GQ!KX&uSSGSOK1&dB0f4R8F=ty4~X>hRJpBd!JIzqD|qz#di2PNojl_AbDao7kv~gO?d&GV{@G>CFsgX(go6Mx~_BvLF<hbz6noz>Omlo-LOo>&(1ZiPql>;Ib|;PFnXGvIePfUBPALr8USj=B~T^bIik_bBTJ%G72jIo(^tewGQ2b0i?PK<x0o$Bb=RcFJyl=TuHV~OwCLIXs>fOPPehnG`UOK?*TMVwWXi(mZ}7QM`?agr0w2qWWJsEiuit-M^sBNxOJU6t_nG+kd*k4fGN<YJfa2`V4-;DMmYvR>H&HR6;Rblm}jp-K<+%K=Z3sPD5aSxM-{n2HOOU#c^aU)$bAkHHwXRb@UGo|x<|LCLlAQJ5AX&U%+^-5HkGKbeaq4P*-zp+hAS7t128o^=oUQus>gT8es~?_;JrDiJE;%iu~AYBk-R`4vuGa}Gbcg+tMvf+-cg)56YArSI<Z)R#hCHmE|;V?o*%AlW)T!NA)#fq@IFI1fVh1G26VZySRm8w(%M*PK7y?G4|mpvS=>)iIVLP;zkZ)rzY2>&+q9_}cs(E|=rweGF$sk-)Pyu6X=UU&{8y%o`uNpA{6FH&2=$%K<cQmz5*;6M8f!|w`7anyLf|SxGUsi^;bh0XxW}&K*$v3DCgrg-=O`(VsyugY%hY&B1DSXYM!R#$lzLWRNXN$>HWO@PNVqi1NT@;>fXF<qcbqKs`x9Nzt*G{xtzp(FT#Y_di(Ecx_;P^-4hU}Saz6g;Zoj=%oAiC*cGGhpm_W|cM~yyeZ%8XS!BUp?MrBHr9a3|LpHudthd&)k?_U(wg{-HN{d$7su7V%RbjMYI{t*6~;Sz{|mnox}gkRwP%UVD>^Yv6(O1&P1`eX9n%9kzvj`Ak9yT1GJJJ3<3qf<h9vMgNzKBa-lzVv8*{NXRg5>eAFB8*L0)x91|xWbO66Vv9{i=SOm#dJaMk0~4_?dYTQw?EU6pqnT?J1mT%eM<xK93lB#jTm9Pzkn+=yA!om4X>Wh|1pL~_8wSd`T9JbX{M`+2a2NWj}rVVi$S?__V|Hc({FVrvjdEMb@lTR6XCZ1kzj>*T6g%2@0cqTqaTta9g=YHWl2T|PLI2$gb3{UAJTmi_#8i89A)MFUw^~jWg|29%ZqI*r>M`KB5O~RKm_m%3|`yFeHV)+{?|5BIYuvf)%2XFQ|9P6+;qQLPrQ>N<|i#pe|dx|#2n!Os!oR%P1(%A2m8Skph`J-wq5LkcQ<Q{%Ai2nlu`=xNXg*FP<ZPn{QpUZD`j-1z_Py;q|X=v20>3hZZ@o!K+bpbR^g^==9ry97VBUPo5;NrBkLzr6i6cz;W3MkY4b9`s~*b@;LmCWz`rBIR~FMx@XW6){wS@*b^{l0hCy&JfOJ(MWN1D2Q;XJMp$t~^%J7BjT5-ert3letvXGo37MrT_Iu|U_sfDiV<#9L%m<G&6KMoM0`cu@m^q;!*Hk5dz%7nn6)uc-MA<R(b5~J_D7|sKLr$)IAJgvY0tRbBg1B5djzzQpS6}|&}1GjWF25B@pi%V~vAoZsURaF1kS9l^aPZO%&7>gLUYX7@<MmslrM5EG;U_e^4nofQ*%SGr9A0LrF>`FkGI+-OtPvQESl$4Tg`kk<r8o{kpO*U%~Y}jq0sDoq;n3Y-uRRT(pAe=j+BRQY95~AIjLqHuXYz$5tNE5~JV!Q~gdT`YWW=|+o`t+ERD%eV=0y%Wy&O8N6bb@UNU(Ok9zzz+XFUWgY(p8O)*QB|>Mw`Rbs;6>Qaw_VKPARg9)AZ$Iej1?wt1M|7vuJ^RyhIgzG5@pbA(SWR(^eM+uyE}{fHi$`w#iT+VLY$YNs4MKPwL2x3V2wDT3dBe@`>KV!l(|o`?>_pD~L_s#<<>FYvLA{A?yGJsZgA>0{^|a!=^k?s(&yB*+MsZoY$1$JCQK-fO9{}@sR$T{%DTiFoe=ew@@cD(*nCi*zcNduccMRmFySkle*eUrq<RLs$hUQDHWhSdM9>SPs~f1G3pxHR_Q-GGX7dDry}pE3-XqJumVh}4{GJim&q7R*PZfzx9VZK8#|So11LTL)TTr^9IZ1P8ueVo+Upgu_gwPOm1Pkon_ZPS0~B^H%5o#cI2iXV30<)GSqe{2`PoBm9>cnm*YRB=IyflY^9X3~42niX#1q)l(V^*~8l7CN7^|<6)q+nT7*actvEcLv72u3mSsOF-Rd8EbuN^W~MRR6$;NfHuVOXClyvYYf@QhKuH92K*{VsGagc}<PK|Yf91~N}VYfc%&G}6xI63nDH1LSUQkYWviut3NU!u|@mxCQ<}iM2m1%{t}z1k=&z_m)R-r6}>>j6p}#W;>NI2kDi(c|S#H=2KD3qUk|)=EqK#>(8K}IGkiZs+mZP_qg2rm}Lcf)op}$_{_eW-8MXMQBy3y|7UMbTO7iROb(cr8xDv7`uBH@d?YkZWZ?*kaS#iPS3kSCjkx4oXXW{!anJdf_OR*~wkff0qmEE{&mBlJ95V;k>w$M3SXl*T`@){?f|>H`XK;sSWX>oEVEPfE5qt^#+{p<e8YKGPqp@jxyHBUpyUyaD(;eAho}lL_ZP*6O+;OvqEo<p9$B31h47(1qltCu$RWZ%&VA}+E@!Dx2Gws@(m<c81yE_O>+@1ajHFr5%hVAj-458LiGkX){GVOXYEU%18nGJ0yGkT}Qei?N`_2lYd7Z6Ew*iP_Jm#S}sqHQUSClU7BPv&9F9TBfw1>O}PBD|M+SRelu%o+D&i)M#x8LMX$NuUPZJe7~rcPh;6OLUe%OW20=k;SKzW#WUytdo^*8x||dHIvZ)c4;RIuT2vTsLPed?MWG&b0V&-%zK<a5=Anr<tj=u$Cax#Q&PQFW?#@6fHg_Dvv{UQ(f8>!xF$0Bj<AYR?kzv(SBE0OT_iFz(!Z0O7w5=WkZ?hf{rhz_*jyEf_*H%k5CSo262e95Sglh+-;izIW^BX6p#P&DPny#iJ`O!~r|k#0<lHSzD*T{tXtCGFFlbvN;#M2Ou3{F=Y3^0T3=UcatKqPD(KzVlkd2?@-&4XjPe6)+a_@Fw>+qfQWr`+?!9N%;<G-R0cbG#fw(_K5<b!_=zX>eElw|rPN3F~AZN^-r)6(GROnA{^17U@Ca2zyALKclowYh5cRp;i?v6LA~^}n-iXozefCM~Zqg<{c?@W>mq<qKFpk%dGScb%g%w*+hgPG1%l5^&QEs<g@|Iu)_&p*ateLEdh@s1&-%xQ0y^ZTSQ|u{o3eu1SZ{^_#nhSf+3jHg2AYj&eEuoamglKb@@nF4(CiBY&Bcx9qmk5IBhWXL5OghSbGyiX(ftsPb#)IhWx@@?e3gp0Uk0^ky(#IrwVH;n1dz$Ekfw2;>5V%rzNzMt8Yav^OOf(x#w0%xHoHVz|r;#(Y<rE4H+g={`9zmHjAZ1F!u_obIBKP$Zj`KRDyi-|=+pQ-Wklh?ja}6dPL9L$8;^;ZB<y3ilE(iL%G&gHj<RWq{=<O^ncVGj>F-Y+@%;jPuabbglP(crWHwEkjxY_8$KApVW%a+Gao$q=bA*=BRwC=s6N)L0)1*ztv`!zgw}+J2nCD?CdXJsL!l)BfTYXYw+SvXCBUptjO3F_tQvOFmr$wsLTWJ$x4gqZ1RO{9k!Kb?7@cyqH?p_01{oz``N(u@2hfvRc2}EqKGYV-RV`AJ_imelhTzHsQF${?UK}M9p7p}$Y^wqbt?1}d-eDC#cYTA&Mrj|3<QYj$wrXX43I%;=gA>LANB^An!+}V-zz`!Gmt=kvN7;@<L`8F-|keUq(v+qW~%{Gm(~NY4e|w37-mVYU<q7dJfbSkmU;zMXt+VJ22dix<rh0-jzM&`WWp>rv0ax=X=8ZIr;@QRH?$GL_uGpOb#t$G(NgelrS_9ShDu7UWE8m$826)pYoFImXM}CK2%uU*>#<G|*ws~=S4@HC-z#urUhoM~oe*JGYgO}bNk1Ui)6uc~|NDJp{)*w0lFs3tWY^;1tLaq%o|9;!?Yy1|S8gV(7tAbbK+1>}(`%NOZxp3+7yXFq5B7Tk><Bv+&#$iU|1Wb+Cr?0>_0PsQ2trhUhiI4{IA=U>9X0n?o>>JKyYP!yv)?+AI^O-i<p5Aq(aZRcAF1BWQUalYpPnM2+}y@=9`oNf{;1W!1AP9fY@#*$wOrnDfh+&kwQ+qNGpoF7*bUT{eM~7)7pW8sCl@{N!_9Br(tiuEN{9hFXiaBw)a<N-8T#;}G&kMbYCZgxt}zkT3L(xTOjL=$Hxn=AtfeS{9&U*EISEBbZ9nSLmFq5&C@ZnZ)LXo#1u|lYzkNk&66&M43RZA$RcZ45pn<wTg0h!p_33lAehFy2{VkJDabl1^hD6q#Kk60DycG>GQGY?f6cPt;XoZ&D17R0o<3caQcC(s=81e8H{?sP!R@{b)laN2BJeo&CSI2s~Y=6>T5zw~mh|FC%s}Ret<wkbyq?{bTHar}!qzxeX8vvQ8ixBEAU7b_9Bbzv~LA7zYI`sq$vy6T}FOZCv++fU+pF##40S-W*(nI|g@Q%eNxD$ncX#by0?)^wKffuTVXkkXP(3z-;fkY5?-mr`U)<>TPLNJ6Jm-hEKq?$by$(MtCLn-R-4OH>86O=&9{B$&3)3jy+DKDWJt~0(zR1+vn05J*}M6fLw4aryn{CEQ@KCw48;AoE9@HE2=Ga^`l4t?_HzWRj~r@oQt>RwAQ<h1+kPi7AhxoM}AiSAA!+Q<lCj4^uT!vUBBN&`Ft2&OiuP$-K>l)%AV_q0SH`f(1TNYDwChzhN^*o1=uDjZWQLf|8!mLLWFjZqbM45PC%)K5cpsVpg(*JQvL1#c)O7*I@TMvINPQ5?eBYgK7(6Vr!U&}5^NEMqtCM$y&49zm0d%mjjN$|$b9*jPK+>oo2!RM6&ynR1(|c3cq}2jqJJ0zrBOexZg%;E?LFCu&!JswOZVZ6HtrC7Mz;%%tq2T0n19dwY?&2Os<JcalM3xF!WMFUoD?Gs1I7NXT>RUVB|v<d{e0zM$*kYQg||4TgLqW=p2kelo<j5J5+}nSC(}prxJ<=w^O=TvyBRM3KDcx*=>Fhpt)jyL8yQlih#)GQxc;4M@<S6cfz(HaupI>)tkC`r=9wg@4Cx?2#ikS>564>*FZ$2AzN10Fk#nc&=l)_%OD5M~s<uCCC8*14RodAY@J^s+tQ80v5_bE-WeuqcPP&*@XoZEqgCmAkB-5YFf;T*1Tq2$^q2@2S}9WfCUGvGLOcBN}`;n!wU(W^-wf25|eWo8L^0nSduhdt#Y9_C>0B}L8(|0le(ab#qw~J!=f{y8&jmxtvnVoJEBnuoehCT9wID(iE||&CBWfuI5UB%3Y>{~g;|NyIG#?kP$VQ6Fo_R%GMx-b#==;|lc9JzO7VC)9g<8mHy0Nk3yY4<jYl^f-H>DwC~V|XNhB^qVtqUw3&pIAUe_fJaB*Q_F&8cs2-8PR)aAM$rW~prwX6iD*8zp=0ES}HTU{2kKrtcBiU$ugBSS{`(}J0lhYIN-<DOGw6f8wWm8jxi0m=e%MjVQAASQ)~Ob7sq2{vgkfE1}T)q;}2X!CNq(H?2tpxs+3VLOIfdG>wzB7DhSp-AWU$#wr?eE0s}xhG@4hm=Z;4m#%|yKZ(%sk~n2jmr?S^HLfX7@!@{M?EMYO`you3{<pWpuX+G1*M5BCL{tOQsAOmDq%+0NhxTUj>(QVcpg%OR(vuT5&i@5-mqmODilO7BYcqKO6MSi01gl+h;T4b5ufABl}rZ_6BVCJv?6TFHoHYFkvB6zK>=gyHah{HH)byf51I^vh6xD=5f7@7Kto+yGN6?YV4YAN9#UgA7M~~G<G$SO-~IS9`p0(t|Gckb{Kp())ChUygU-+EklDRK$<lWp{yQmS?8wZpe;vYw?j662+z-mwEH!eBk-gbHk-7Oc?nc3hrU8T-!-W)Vc^^XA?aw#<rEm8xOSk@BpD$;iI{44Zk6U{4Tj#j_SwCAT;gkC>HuQavo8R?w-wj{2@}sjPc`w4>VcaO8Y~EhD|EsJE;nF#7yG>iQF;O3>rZ3yNGuYL7yC@yRkV*3bnkrdD7+|>l-!}VHTGC))P8r0O+K@EPpKMYQ;lAhJ?q@IC0ivO`Ni+L?M|S`G8cJ_|>}@w0pZB*rdfblE-Tk{|5w?8ZQvoKQ><IF|u$z9|$giV9*m==)qQJR{I&Xiy^I_Y_tmBI@>XXi?Q`xXV7qj#H6H9K4pX2!doU=20ufgRhWIA5`UavzKn@;6WNz=@d!*^QL!NwHhH%dkj40DHQc#_v$x_)OHU$4u_m34Tuqksh;?H!SOc6^k*jN6^Qwy<&}>`%j^>zt?SXn4HmI;-9zC9!_5>Z0fCQR$vSW@7R+-CbrMn@z0EEWTDr(C1_7M>$3)A8x^;A37(Su#k<^k|ebR$_&xXOkf)6E^QO~%*jF;`}Bl5ES)4Cod;^UwBpz8gYyX8Mz@<bSUb*R&PWZBGmHNsLkYR9%U|Ay1_!px(xZdzy&WZED3cJz*FGkUr~#rO8XnrgIXW~*JQrWSeGl-#Jz&^V*qC^GwoP1#Rp!ji;Iq42=rT5h`1l@QC5Loh*sy<_`+;SQkVBszKS(w3Gc!pqhULNMw&N}{>9|$u*u+Y5nHZ7Xx6Sm1D-i(!vA?|%%IFW>{T#8<7s5%4KImLJ8ZkBju@Fpmjs3QzxGe|g|JNWO6GTHpA1DGzA?8$?kj0>G`!^-QF!T;=>#CI~k0&n41y!Psj!(kWje0d(drJD?aq_kyCCV-<0s@AI04h~5m?0bn6$~PV%r#FMpi6bZ9@Rx550;)b(IkB=@zBkGfikhlE!7Za!UhrBGAl#SYUI|@8)WZS<%2EdE>(4#3=;}yN*EG}ZVUPeMkMCkP6iQ?DIzk7%n$_zA%nA-?y8oNHddt&n2j{2g+mi^QPXk+FlZT)t0XA$Zwi|+GgL!eSXg{igSu!`m#G@Mz?DqM5?wT|C|EVoG#V6rOg<7Qs?(xCfEMnfB@ALJIV2DOYx`sNa9xU7nweasD8hkA8suWVLMAgi`lORACDO*)sI(Fld9`|5!4Q7i@ME+GD0g0-sOO1-yDg^<>|N*w`~V3bU>%A%XM_4|iM9;qIi-gSLm^Elq`A=w6y@<!l$Mc@F`>_9QXrskNMJ$7f(WT--b-tg)>PVD;?s83bWPlPK~=@54KsMIYonb>u3y*V#&-3;WX7J<cbgO^QV!&B82i6aryQtajl+SKV(}SdV_?`QeONAqFU32a6Y7|!dUJw*(?YdAU^WmUoYP}Yk8NivH4a{GZ}M#qe6nB<<7*SerYK1hreb0`QQjDXRi4YmWnh*>RTi@bLz+x8q8d#onj8?LqB4+5Bf{Qxr2sWCcOCO`2qh}=iJ2@HD^M&0Y8g^Srh&$S$zuUyJylbrl7%7Nn>VssiYdEFD{t7ul{CHAk~deD(f~9}v(v+XoeLfiCajLyePDS|)e>#Zx{@%M2M!GRnVr8?9u$V6E+5m<P!A7{NXLUqrqXZJf<-i$Mp?wP+hQ|9)3CEk?^iAFGp}R4@;N?7xswh5HOB7P+`S!i%^ZCrgi(4_7-4H)hRu-i^HV8XuExI&(NHG8U2IH4SK4tu$PUZ95&u%YxZmC4w@SDB<;M8lLuZ!1?;Xqj$o(9C<mdPI5<b~>IUWUx%HH<_bn4C?U%z{VF+%=c`CvPa+_5+QW6yD98-4s3`bQ8-cTicwZCh<rEB?ju{Kb9f67qM{XN10;jg?V;NBJH)xP#IiufKQ9-o>}>5{gl_=xy1vknUwDTQ0TTCJQCMO$(PFvq;pV9&Cz6Q&~z~Ss5~vkbw9H-M!@g?dR?KpMzdA$W0OnqjM6jYt(hISd8Q2mmT5%x9pA5S-ST#gb;53zGT_k?_<lBP;xWNjj7*m+~=6Tbm%KRK4xxyX7vvWLpo0&ApQOk{zJ#k>yMu+WF)HHP2Y}peHC6`T^a6+yv=6<FPkm)wM~G5P&G4Sk?-C*Zf_a(YgIot$rlirc%8@u6*5p^+=zr+|F*en$KD&;k$E@9tCE|6e%;Nh*VngK*+WFLRtW8a0hyM0f^niMx2hE7bgHJvB{NYxRg`X}6*G_~&t=jiRkSi`jj}O0+BPCKNz83@4Az8Tv8HA!ZgSA%u!_^Pjk!@_%XYWT&8#+<&*}t<ppR-G=OWIGDyxjcS%wg6!@;4sbU3#QmWx``S-KVr)Iq>T0LxmOHP@m}=UVEl=(Bsd=&nYmqd3ak$SL?lZboPt(#GU2Z3EhnKF~xzI{7?cEC?iPihNZ1OpRHY8;mIhU_lWkd;H$Yjc*yd)KKZ^tl1=yjjJJm#}%6qnl)#I(jaIwkDtR<Iri1Ga}4pb?_*{Qwrzy1b^E9<gdQRw+752ycaP_Dgpi}(ZN!QKV3a14plM_v%?ydqfFKt+h{=EO6JI}c?yJ19`=gBgIQDE8W1n@u&itxc(qd%KN#7F8-LKts!U2d)CYwkTX*8Puh$^k_oRi-_QHhSPA)>p19hhaCxMYVOeWDCM;`JdqDDmMjVQ(oWF~;vn0__@euc03}12fS9;_(~ggSCN)^ujC(2IiUxZ2{AOj6AR^NSel_Vpedj>VSvjvB`{VG&&6$n2hC0u-Sa#JIIgl;q7~Hcn|IC4(`PV+aVs@$Di)!FMc;PG(2cT`;##~M1+XaAp_cA7W7gO!)zeU(1fKRYg+7LX@Ee)K9&-dHW!OltV|};0D%#a5vkH#C{xEK(L^;vF&r?<LTAAOt%D8_2pKkEAYx0YLJcE<L7Ew^DF}+#0ftZ^6Gbu1OiQz=>|<c={2t2fZWNR67?IloYlh(Vh8Sgp^w16Iq6hVy#F|#Y<JCJUReCHn8A}Y61|kSUDw%tgFo~C{Ole|No`zxRg*6d1StUtwT2;m3d7g+X&!o&<1693XVKElLYUs<6s;$7tco4uOH;Uvj6gHmRpI4lVdje5lio>AvfKzd%NG8~7RWeL<D(!uYT|KN}`zG0{mt<=1spBr2HTh501IpzS>{gK|Cb6wp<Y3Ok`L>euPf~$AkT8_%aV}n*98HE|FlFi#s1y*<5s{H;xuiLARToNASt`x%7v)^D%Z+Vvi>=o4pbpAVJXO>3P!#1z)^p*3wqwzOENVOIDlLS9fq@~h!`R+7?)D#9-;>WFjQ)WkvSE<H_FU_C^~T+pdE@O4NZF)AQcXh#5(pjwyoB_C;DJ#<KOzI64eR<V-M2Q!-6e6AYXSwQtEjYgD#n@t0002<KmZ&b6A45Dc|abAaXR^Qf(nvJPDIo=H5ybQCB%$1$QUp(AOi$}AVC14tPnuO&y$G8ay;PUap4%Gvb*}a{6%UJyOr4H(g(Xq;``KJiNZUl$GVMpE(lms6K?%#2ESr)z>Jr62lWZA(h!qA)^ztcsL+7JrKKemikv%yHArae#1Sngw*w@Rx;p}llOsajbbQ94#I6LiM#8&fNmNN-V+j>3|0bFCDO(Iydmn)#nQOmbuw^;^zyq=j5q?5`gvH@pecWOI1>|0x2fj-ZODM+F!`oOJ_s8OUjYg8CS0LPr<^P|{2`aj-yq1ebi_9X4hTpoQhF%H8ko^KKFH+~KKWh6w9BA5-VX`O5fmD;evdEG1fVCmnempA(`MpEg!-g|)NY)cqRVkCh<HMD9Kz@?(YY*K`@!FYB?k6AGWIz0MJ?cW4uGReGxNd2d3GU$=hYS<00l8}krM_UWafKEgUaY&)pP(_$qqXFCi)D4`>n;O<0FFYXu$*xay-i=5s7Ap276a~#(m&1}EqsoZE{?B5C_K=~FjGQExshtT1@864t%9aNNa3;;XMC(ii_=UphBREbqAz=ED0EE~CwFRkP)H?r@qvN=oE>1u1DxdSaf>8Ox~H%$Y9lqh>nP}LRsYG794Na_T_x)>eq9@lJIf9rM`h<j@+uwmLo419xFB&;E!D9gL8cCAN&Zc900Z9yA7|Zsd}3KDkioC2_%Mt&4J|=vJq|st6O~=|m|=M4J%^2Fstvv)643M0H3nMOEH&;d&(VuQVtJ1sE{ZFd6l)GPAhSpGwq-1ek<Gw2Ad)avI{{v80H`c1FDAMQrV>4mNwp9(la2#Xow`>PSVQWn*K{y3bzauVjyl^b01pFJ9FT94!O4>3!Gg{9<q}T{Vl@XNS`^zmml2V8x}BNicXCXVhMdz{3c55u^ep#6OXRtL{eejPye)IgUcM=)(Vb-LPAvpXaR|yELFc?jQ~=W9{fdSjajCS>v6d(z9+`HEdy9D0@B_GY$K2lVFW|Lp0!k`YiFq-S#bx<=<qzTzl3`EA3hg{UrNKK$S8DC@{4sBs6n)o#LM4x+{{4#&21Pu;`rb-M?V4irpVREnQsLj{n?`Mc_+7H4reYMEf9$u}s4H}VDzq|3>|cgVMQ|hLZYu`ZV>Q;-rrolAU+wKme0vaM*-ayRDH1Db^TLsMTE_J$Eda!D8y#9!6-34>J}ESc2u-1U1M0oaX%7?~g%kdqlLK~R_zl4gk^|l$rh9j?bx*x$4*Sup_Y}u@4<L)+NcTaKzuyHc>~qMLT_wmNFS5nFz%R?vvQ09HiEN`@C#?2&ytvM=$YA`&iWt`R0>kVxWhbZx7Eb}3Tp<VSFb@rW66k)rycVt>xNdH&379fmg*#Sv;i#hZ$cR_WdY<mK0mjVf-mq#*v6tt$chzzQDA3MF2XW2#TraL^E9}($2nhg0T25bZfpQ445xfoJZllmBOIfqoV&_^;DaX`lse=xp?-U@_)o{iFWF_tQ7KgJeMTj&Sx^d<%C~x|MNGcn_G1*$bdd%TW(p!VD`{3iT9$?Z$P--#OHW>%ycio^;>+BoFFKSs%Y-*fLb~-jY@Q$O-noJfK$^-IJ4W1V>#fSW6w>0UM1J6*`U4qtNV_IP^Q4+C1LS0de<YO%d@-&^L3^T*2yGO|pC5!+?n^D3VzA;`hlJhHN6$QCz&sVxE8z|z!j=AKM_j5j0j}`hfcPK<MTu_YLW-aM7=cRo1O>>u8n(HXw>kt;Qu`yfldJ?xu3Lg=Ij##Y{lIfJrJ{;VD=qtZZ=ROP$ykEp~1bgNxr9x>haJqpnA&&#($q|`2YEYJe1lQj%ioNn!1qHJeyU{USAv1egl;38MfXhAaOC5ENiA6lw7j^Yn1Ojs<o+9#l^^R2--k0mT*0J`5@yUT1I7545C@hLbEwiA@wIE<n3C=3cTeM+&Bt9h@gn$NwdjiC5eit@sYIuJ>DN$|Rb-DKtnz2dFC<lfMgEw<i)98ZEo;^@!qjQAp5Ofu<3{TuAw81O-=|Fa8Tbe(fZQo35;8veeYk8VJ=`V4XJ$H>cSi`q4o4uP#(Oe}8BzJq|I#nV~!1aXpI9B~mNwG7KR+|{tw|SF0Z&vb7>dVUtNP?jn*Ts-sVduRjwu%8seazA!)jsb%M30Gp^GRR?2X$*>dZTXTq<uwVzLr|}WFS^e;f<QX!p5D>nf%)O5OS$}%C09c2mA1Ct8GiCL^dd*D4z9Uw+$birXs?y*~$cNi~D*N*;>ZaRkf0-#MQLHmVp%`9KtJJo*29KJ*pM4Z1h0OI~?j-BQdIp4vG~4c7Q-pID6szK*8C|qMJFZSX||2lddy9{*Bx@?$+UU?5>u#JwaS<nM9b9z{j3Wv}!H&6+%s3DZsOvTpl8okKBw%{3lBhhm}<oV)|Igsq7csCl8Qgf}+|DnXq)2UK84t!8Kh?BIf*ZtCHlTn)w6m`9|7L$zpePcfd}UYv{6xNYB^Lk~?$SOOK7MTx>GBmFD7;0R*A9Z=j2J)Vf)roiyih(q;ePmHw02pFX&LPYBdSwIw`SCd2~rHd^LxIA(YYhM|<_<gEq%2oM$LvV;e=i^99sYwHhMSzYlh1BIphLvwgvchLXzrrj5UqSfKYNfPDJiUDm03l-zD^K37*cFioGtZBvnShMt_7@H!lyX{*#fbJxj&;x&K)*77zIoB`Y<9tW~7T-#dJ?U#Mpq2H<u+*NY&ACzzYTB+bQdF?0!l5-8bdeo`F2bzQ3K>qYz_`|}j$a}j(JCZWsT*b;Q78t~=^`?a?;|y$AJL(+vBY_HV~vVC7Y?K3h*PxUSCW<09MIP@=RcbHWF#}Dot0}_&D%yKJ-V@3x*qhvMX5Mymq;YMjoRr&(!z&2&r7YdugD?<HbmHTS)l>LlaZ@x+1F4@iMSv?!0!a}&@GVnpPx<}Ulx?0h~NOjFT_*mb~;Kdp-4wRV}K-ji_>_VcQU6bJ?xQ|=lr-RW6ZyQWe71Ohatd<#%iIM3|Zq=c2BOIW-eed+8K6XX&yO?-u{UspELA~!LrYC2d_W17^&?k^Mja#cbV8UMSYKQXS6w=@3>1DCJ>-{2db?XX7KvlSk}2CgHt{1SMt$&CLrjUEZ%3EJ~&F$p?4*-)Qvh>)!p33Ss$ZG<{PXpgB!lE4GkYAmO^O0Z*^IYR~8BsPFPQo1n`Yy^8&as!-AGugv4j>`NvBYiM6<v+;aafm0n&pvSQrI98U~|gV*cYnT@WxMLh`y+0UH-OmE_~8t#81YdL%Fo#wBZS7SYQd9a;Fg%1e9deslc0j-ezDgFCE<`kQ_P%QZqPFQjANAAm6YQ;!VIhS3eE-%I71aA4Y*AZE9){AvqO!r)DGVpP-TAFkW?7=OBWZMZ3kOe%>rygm9t?mKz8B&tEoU~P38FZofJ$b)j98?V8iGCu$RUe{y-h?w!31cI*u)I7HRtrq2trOC>3+&8jWUNG4P_VQD<N5~G>^F#vb&$^c3j)2#D_v<zTxZ*lelF6w=pJn&o|du{VlJCuMGH{7lcN1+P-1oJ-2mCKqH=&aQFL_~*n-p=32H_c>!GWAyltos+|2n&BI+?6t*aZVu8tq_Jv4UKDPps5Y%NqTQrP!ZqFr6>SCvmGMedoRlWozWW9Cs%kf&1vU_I3QqxE_~wF`o*FHoxc=f9A+P**iboxdpjK=#SSkVQ0on{Fs!^XbjTm1oR#G{b;`|8)<84Iy8o;IYYxy;aP-7Fxj#UeH?pV)0-$3kjF}gkCz(4bk?3)8#wrHy~CW-|=k(o$`53;MPzSffY9|uk&;ha!FBI9o!7soMDjS@FgDZR|ys70E~jtG!O0lA^J(qoRL$vp6$6^)blsrB4K{;(v~f6j?V({oC05*q&ZUU6;w@dF8$fkmnGc9g|s&qs3mjK9bl{<pyU;iP|HpL`B)pB|BT8h4hYo`1^&Fp%8=EaiY+lR;8DK@Aosf*_s&s0Ao(a$LJ7%nT+qwpdolT5))lD^c&tV8X8n(81PQ$|_$CZk0?KL0>3fM@%axp$B%i<5;^JpCX%Z_!i4HDZ30j5RrRd8(B<1^T=^i1MhnQUgf`8XufyhukHTEL1#XLKkCBqpu>oUzJRFG;9x&oTBw~hy2?V)A5{K8A40cvCkUxL(9{;>RNsMv`~KK*P;inUU+?PNoL#Z-t%EtEJdrHdJ>J{wBm<O=}yZ2pK_=b&k<;xz?yi$B$bOP~Ws8y@mFtQl{L8w7a|f!<QwFQlr~lh92{GdZzIa(&RJiE0|xw?x`v+<uyLx>gv(6N{HkL~_kME^fJIv7lT92d$E-0yHn_4%(e@k)ArsDelW8;`=&Ei@NW^T<vZtAtj$EktJ<7FUoH0t0&FI8euP-MRBR2D@lC`QVBbv$$?W4d6rTcP0X$AM5c@@CD*lNA~i-n1d02g<gqKWpn|7<=Gijc^K|clr8nb&HJ0X3q1j^B3AHw}2}GSFo2QrUz(XwcS}>A3&d3Ia!P;O$PQM;-wrEiS1GgRKs`Y$guBQTz5ytb93{**RqU_D077C(os<U)8YX~k03HC9Ln&zNl5}Q6x%hc2FQLrN1S2qY(a;y;-_+}adHjET8khJq=+Uj!i75iev2w5^}1l)<wz+~b8)Xb#`sXqPwh!90ClB#f)X=G}x7+=8JZQ$AeBD@K$2Y^2i)3W;~Z17XGLy^dlNZ?@?ih`sW|CfZa0<xfV;FthZ<!bdh*T9}cj6n!uqV*|_8sn7Ec3fEGhFlv#*fO~gtQ;WQFwD@d-5NWyt#jAY4=A`&`>w&Ty5LRii7_j;1#9_Vull{(q+m09?iMJp7X3$3vlDG4C{cITM5q+Fq>(?fz3jHKL+Jw|&@8Yxxb2w~nF1pUYa*LmzMkqpG$&Po-6ZhR%!v+^EM{Q&2)-xg+&m{4z?-H=tf2_VF75$TzAa!Mz=SieSmJ?2N3W7JC%F11t}7?g3$|ybk!efex&Vk{b8m>(#+Pw$IgjLo+g5nvJsu&$6vHj{M^s)+Q@q($QyIKUNmixw%o{&CL<_P^zjDSuf7)r6*9w8QCXes8L@M&awA8#twV9tp)MCJ+HfG(>v3hGGd-^M6WdnL?FUl6d9x<zgYNEuz6AkpktsrB~GJEuYL>Dcy19fD~<k2iF8#=a?Qk6H-6EOVxb=^rYE`=*9l^$T>u0r{3TX#-<eIdYVv<w!aAWkIvLhaW^U6Y6gCcN+RAGOycu$><t_42+(jJ1pq142i~SpC;h?UlZi+8B@v<<z4^?urhS2sjp2r%C}XNp8zY>eyE=#S)YirZ*E}eD$Ij2V|wBLd+=YA6*6*=1b4t$&Ibfuw^jArV^pyA;&%_Ok>wff;Q%~nUvuv6fEl}X6=eyG>xN28Dhj>x@i1LU@wKdr@dIhwDj7X-sEB#Am(5oC0LXYiS}6lF;ht4e)ZVGmLS;2{WzT02Ef{%vUFB)sPFyFq%V&bGg4T8WDu)vOC-QP?0JCV@76)-6hine;|WEbg+HWm*M`Hv&ZUsDC=10}YtPq;C&^dZ?BWDmFc5gXHKeFxS97)}HO%>2l*<gWn>v~!-&&+H_E|2DwKEOKOW~QRxQ`iyWNf4i9^}K=OF@xJC#w<{2D|Mb8P=B_o5Ha{l8SSbfyCYic!~L6!B&NrmW+|;5RRbPnqYt?0vz?fa{I>IO$ym+hRw*kE@>${ai6)Z0qH0a8f|Z=3OE9_Z4CEb2v|&nrywx4(+B?2Qqe`HY^GJw)-f!3CWzvqCG+I+2mmqADekbwc?>&<Y4Ik4n0x-^x1y=^Wt5^yK|O{@RIqHH=Rh`&X5<-^R%1(q$z%A=3qn*o71jN7{3T%-P28$nZz#l$B^fL=@L>Tyaamgt+=!vy6sLGJ<lPs<*O-wD7emaV&ye`8+C0%eH`Q{gh2r0;a;kPvoI1y(UrtG5=A_B+7=E65xo?WQF{D}yp{fRFOt}U_BOX?{x&wyvDI@+;P+E>yM?Y^+HM87qDFs5j08TM|^-Qj~W`Tuq3l>vA?Vypn=e&_lzF`Q-p1Q{c`(N85r1UnJj;x`oAd$p~wm#-Fk}Mv?#99I|6mo;veVG}~XlRG{b8jii30^&sA;aCX8-Yj!Y*>U>DKU5CQvX)KE+hOB7YdIiWYNK(EsCL}p+UbQKNkLLF@g-T2hgkP#xQQ42&m1FpA#E2GzE-|$4V(>_Ee?0knJbUmcK}DPV>ywUAX6r6DZ56sKDl|_Z0Ij(VUT>XAvMyU!y!RydTsXtHXEC2fw}bd6e+as}$cP>iNyqZG<Z($Tbm=(pv8|!K;1ZS*cd$SNFUj{mzNtOA58bCiMYXcdJzsF3F?U!7)pt%K&T*t=&r{*_9MkWkDpv8hFM7Bzy+kv3_o0@lyljo=>e!VBc1TFb9qQ-6pivn7Jk@{vz9EB%MJ3MMWR64V~c5sC|I)2K8zLX!-5e=RM=MwL$Ci2I?;a7(=%3aE-Hb7Z-Owx7tpeM?xpP`elOU_&cC4i~puHZJ2!X<6$mk&{gKRLN`WMGmcp0no^fBAu4vX!@^yUgdSYE3>o`si~P4*yr?Xod_*d^!<#alhZY04?PENfDyn=K*Wj!Qss6jH+5G4&#T8}gjGV)K{g)H^Rfe|o%ksRt(Q%Kg6n1*cn{q^$us=E1%$hgxGqkQt!|X0po5~i#Z<4EXDx+KBl}`6I;D|Hv*zFuLVF&FQc~5XL7YYr2>mF=GH5`R(c^UGB1FVk3pnyj4zrqSoIXxW1o5XT2ByNN8YMqMU$LDxj_qJb6?4#X)nKrrDmwg-s%f%g&usdDJ`gKyj&^El#Z45PRN8C(V)WYlt4m&2N7F%(FU{w-ztp=0x@jd5NYU8+8;=jhL*}#^(^1jfYx<wDjEiq5D<GX%p9&f3+`6n1&@qQ$A&C|x$ye<|2HC7(((gxBZw)Bxus1)(7f9zrmSOmgI=L(oA4ca9Ys>Z;Gu~_eX(Q|#V>}O+wyM=c*&3yTcALL+?oYMw<)(zjax+iPs$HIi1^yLo)I@MHHYd(@s9ToiJCDX$vt5tRHptTlJ;kTzCGL4LS^kC}Dd{7ufB4NqD@L>Rx%5ISoCMpJ827;WNCd;WZy;L}3yLgq<6GPYBS}VVP-8%y2)p&KRb%b6jnaE-Q-_@(&08QruP<T^Pgbyp*2(i`QgIR%OhGCd{-?PP3Qr;r%Qky;wi;^_A!AHR$k)%^t66DYw1$l1As3O&uOR15i(vtkc;b@DBwJLYo;`KQU%7X5UTtBlM<~^jWUq~P_tDE72#yb#!xNOvt->4F@kwH7j%ruXTGB_en5BRFa8cB5J1JK_h-$L^>Y0k{jn7#@s!GB~ugS8@%CG<%LK<|W`_Iof1r!A5g7h>2L6ZRvZ=ja`ljo|@D)(Ct%K<><LiATAYCamh+-rzH7P?#xgmi?u+frZ+S9alZ^<{nT}{e^9|2w*gttNhZIMFD||WnqlEi-brpxk0BAe8?y&LLoo=o<O?Avff(aqx$*!8{s@uuURZCfkzqerWpl>YkUuO-N9<f0#-y}pepcq&5pV0(mr{r7Z6?2jkww@_e|5Fp9{^T2}VQab8$ot@v^Z+fF2ulm}@+Lr)jGH)Ts4RsTyWgn-iHd=cukUE{>(yC|9%J>!fTZ;iP|HfEa{Yk%;`!T5E%_MY9<NbOlAM+$kl(9{J36d!>{!;-om_tU(JJ^r@sKNL@geqh_u8B4VY&vJNwI7@}uZibtSxaw)P5dETX%+TEGL?X%wN&EsThJ^o+ZEdg{g>=}~I!;UVZKfo9Ta!r%N3w?DKfSeN;cwY9l;mUYEhYdBbl$YZ0s5TSAJtQ=Qws~9}lBfw%g`kY-e_&YO1A&%$;S&oASR5|DkB&#^0L0vk<RBx4+`ofj0}l!amwd`KjfWyK`<Q=6(lz`NZCD;xi$gN`Fos|^d}IXjR>cXFE|Kt%avmlSbaTEtXMzuJ4-b^$3r9|+*`Fr+4lyM%ejoFBZuUeYSI}{f<4v8A%3M6;_~<`0r5MVbA4N@Cmf`!|RL)XsU~$ZS;j5EnM&cr7%Mb}SOYvasM0*RZ$v-zuL)h~K+bix&GOtNua3+RJ0|Vxg6o|AD-fX=g<KQw$5mntpaqZKN)0X$m>H#_q>jQG#EY$;+7N?3xIvskJbReK%hj1u8mC#HHZ9c8WC)ss&SY){S5{=whmS{!hfIVt{agTxk7%sm?+cYQa6ESl|5P%myGnUeuigIt(r`^b6iBD=kAy?jhi3L#Y9ZQa~r4ItGw8Q#8XTQEhZ&wBJ1V?u=K{cNO3WXn*b%qe8xB%QEYroY?NLA9%+&09YOs#rtr>lssP%lEuN=n1?lw0LWd|0>I$b*x^*Fu9^_^BjdF6}*z!2uVYK7Z8!y|7upss*IDG!&UCS6K*m>rz1Sj!1LQP6mIa+N^3|QYJYC4GhbTs36+=`~_)3?t8a@A^S>eI(^L1b=}Fzp%KI|^9+eBLX{K`RW#Nqp>H0v5#R7fycPv!?iE=U0qL~*Z5=2`NwRVskB#|QaX4D*gosP=WcMsTUd@#?BoK7ouw9REUrId{MML@@+>ZU>-=e6|Hg<-IUkOC<d2hh774vfAt$>4P_ViY~g5hw(%7#`Eyk&Pg5vmtZp~d0}X?<XKdgv%21DfS5j!Ro-`?;B}6Q`Z5c8%4cThiUWMe(2k9{7-W3+{8Jh>OrotpM^0j&^{IDJbWw7VFWzsFiNuoyJy?g3(qRJCJs5*UFM5mE=1r2s4&!LD7;SQ4wYa>%cWe!48%r{QnMIn*$7w$h;ppZqZK_y!^smO+rl>tdh&$o>@vagNsm<!U)X8)J9AuRnGOqH#(Nj<?y1@b<|EeOCCTPoEk(kv|LlbW)`v`dQ3c5ZQy-ek2WKtq-n{I>DeawUHMQX_cCAo$@Q%DHM(A)+i!~)9-;m<%lK}54#u8>1d`y<tKvHF`<}^ns$=kX7{fsQ5)+qVvzb>(7=vqBD79}`!!^r!^5_Q4h)j^Spj(X>p&34>-jMqUPwsYAq*n>moSlwzRnVqdFqop165jo4A!23IFmN3ItIRr=Lk#t3)AS28P^??}f^MSEhC`*iokixxhX_<*)v8Xa@UHf&hq2CEV9BAGx~Hb^5h<?K41o~L+A6K<$nc?$Pq1{FnXs=Q-&;zQ4nQSp%w_?1(Kx!VME-B0*6$3MCE*e;vLU?xm0GM2^o%HH`@H}Eg^GhJ12HL)Tui)Cu(bf}n{zS+t#e0Q?*65DB=14gHtG5JA2*8gkNflW6MldS_VVYmph4Vz{_x;V`uRWj5KN&%J&gly_E6vMVM3*FX`JqAbdQK-)f}QhHcbgT%q0_AR#~W%9@JoDfm7zteVJipos9)u)+~~RZfMnc97=EMmG^~0dzgEBt`wjG9norsA)aoj5603o(?(0UdyttbfUJ-si2(@MoCtHnZZ6c}<3az#gR+o`l9YOP4@D3mX~DA&KlcncN)^rN5*$3=R$C1eO<ZUqF3u{avWwaSfj4FFT~(%3`N8$1mCb;HVC3G2MK(tZzjcE^!&;~Zne{2q20Bo~+q`<wZg*J16!IEr3U-G{vL&&0?<WHoh;5@?AR{AfD{C)}87eq1WP79n6w$yL(8f7N+0iS#h(Mp!=0-}XUazaPeOpOCioQ_K(UbAyd#yGxfnQg(8cuN(O18zP<m~h#)9aOsrFqORRdYs2J-0N%5zKMI?w!BC6?XTPz${|E)I>nLxo)hBmCP&?(h>_@l#kP5XbvnEf6E))`Q$#nr_C3U*G3WbF7FEiK&yQVrUoDO;<e|S9w4F5+J`DCL6fATc1jtZoen_-bd6%8PtN6JLpk3+jRB!Rp^f#x_$E8<Q1-bOYJQNocuu>wU!N#Jjyjd!h$JkjbS(q8N$&|Rh)WBzL_3rUJH~7szsV0zP+rc68sV&<<?zN`=JkGw3)izt>pRy_32v+?vy-gENpfWF&eb}6Qmsdzg&p#jzWmb6m}aY`A=&0xkOB8rZB|*^H`=i+TGk5(g@(I)l7Vrb!UUBMVVa&4W!PrHASW)M^L*Qk6|0S4#Xj!WpXx@ub8>||%xNbj)^lJ#MUwux=e1^XY?iD*jSIS%p~63iJB0?^d7IJFe2dP?vgZzesxERlw*FKq^UrmW8J9l5b<oSC#mbJP>@ke_nG{gdiypt{##PfuY@tXtldkI8p-Q3FNV7guJ~^Rg7*4_6O6C!8?Swp{SS%Jmq$DzK*KN&ZIEO@xHXhg~oG(#q1E>(qjzgCJ)&2Uu>Y5I%H7x|a9$3m%I6x)qb8L2!;ci13ruP~bz!6bUNA3WkN)i>U??cyQAPW?N-L<EL$&t@e|9$7ot|r-7vN|K-v`-)Q*Q%MaNA!SwN;bDSgn^bU$__@|fsCQolDetq@iOzAXwEx8x5#C8CWRTgKof|S;K3+&aMT<yQhJWB4(AjLi@K{xTd+8SpjxI1o3=Iso3K1NLg+hx+2ymhOMi6;oZUi}as4T8o@l29h(U0+<i>EX73R%1EqkP_qt{uw2A~W7(*pQgZ_qMUqz5#qCYH$cqC*@)J3cFKwR`!7Ouc1jucLg7iyL$c=tx(koNBdoiH2H=nHgTQa-cX0Gk<LlV=i6P$K~Okz6cSM_@$N(f9-3A2m`F^nCn>3jgQ6690(y|3=W_1DygX}l_|US>j>#s<NG54s%dV`iCH%?%I~iGGWbCyuTT6NbOB`|Lu)1>2=AsK!oq_fmEIPlGK=^0?>6zk$b1<uub{KQ=XN4id%%bRMt&!afGfI1mQP2hmB)_Ib|?|1PKhW$PiRFUFWCAX_ji6?2Usno659Cs7Rj1I7VJyi=F5YLQJL*@F487~=en*eaa6e+i1pM+1`0212=yxw7#gYm&3LI#m;P1Nr4;TSkT=6B9g-EV@`=*>C=Evt=pFZu-Pu>6H|Rbd!NaT|$REdP;cY)lS22t6tSng3So?t8rkueY+6%phiicp^Nji{lCDho@LZTO;iojtjLLB6<yG}=HdquqM>w}xvGagV{{EuxRsR%32dktA!(_zg(QCF9t1g1B#Z#H#K)E==mV5%aj(SwW!fDP8TKU%X<e*rq-4tVg&P7hJcY0oMW!_9?M(*Ks;;6K+*(BvYu!Qu4ZDPQdfpgpD`=D&`vw7-o-I~$UEr4`9)x^X@=s?Yd0-aSetOlA~2xgQty>G;bc3!@`ugX7c%-MCR<$E$lYqsPcEh1!SC<GcnkEPc=f+Ej2Z?G@DN9oHBG?1a(FW8&vH=;#)!u|#7anno$+djOh~vpc@{J2y#ebw%g|$c8EE2qPU*us}o=X1$ZaP+^2^L6zfh#jCr*rLRP|?!cp2I#=Y$gJ6$;9L^Lpo+W}reTicft?2{2JHKhBwynu9NWA66GN8nQekRi=I3BF-WsKu*4yX62Tb53(S;-PDcYEWws@Q-QLirYryf+ON3&HMq0tEh2T{)>yc+h1}BE~Yq>z%?e9~s33AQYHduS^`N>Px+%FIJLrPNfvKJ}C!jSt00wG+Ge?_ihVZYOi%25AdC|chbX&NLit)q7v+6;Wl{~e;p&w%FnT0er=;LAgB|c$=Ic~C0Ckp4k`$;zz-T=<&h$7^HAuy0m(9RULKtbQ<&UX=D9_J>+^C1$`5q26|%5B)60*+>QvrR!^3N_A%XEZ&Ikz)V$fWG-S0rJ5wL!$0#vA8#B_WRr!?pXC5bDTQ2p4#lHSSYWXO<yH4PP^sY|n{_kf03A(RIkp9SkM5Z8Au|G`Bn^Bwy-P01C0g>%mnPrnEzqUL(+Efgk{`^GWtzQw_>A}?!%EHSNNdY@%;hpb|^+qpwKXGf;*Ah>xF905$!YGMcQu@PRtX>syQ0&oC7cF5Q-GTHcnPC-`?v{^o4$QfytNK)7hVX0{hcHRQM;@sw$n+`H38jJRbj&Cpq-i`Z26mMt1ZXbMAOQ+iFh#SL;3JLff38WZmiFtqR7UeQ0RFOw~w;}A$^)%F7H9D%Uq)pkYlN1a|jon7(0y5;p&8XtEmMBv6ZQ!F*&+EvE^thqHzUcn+)_JXwnUmLac;R>dXdlQ!DVDH9j1PC7>L%W0@EG~Nn1EO^H__FiWMQp)6<HJVO9~l61hSuYj_a7{;ITTLOFq<0TTSct&-L7F&O)EiS}oh;)m;>Zpq)q7(`5vm#UL3lmufOUttmq>c$CosWl8pAMtAxlEz#8tfN(83Nqw(lhuDh(me4$Yl4um&02MzbGNqycI`g(Pn+wJFhrah3EqjM4S!Sm_U~-#8FkgAuHinnh<VO$$2nhEaUr<#;eRPhTPhx|C@KYC0f^tUE3&)iTJN1Yh%z^dQSW~GGSk|=#z%D4f2(aB82v$Y&k%P~OjRZVV!D!(t77Q?<RIYYE3g$)vH-;>B^YOkzR`O!mEmUN^5_z2DOsBz881T~Jco{pf?FeV44{Ix{fQipz-YerhSD^k4%%^=In1#x2ZgFqz3?3!xh@#?M{qp;*%w%mbz6N40J7^tvUq?;F4)B6Dkq5Q5#TX`D<f8{a!mA&LQ2GI5v7aqDI3E|^g=JgzVs)<unt+*T#?yHnjYgY>$jq|#TQ#r#T$!NwTJrt*b~xS`HBVaj6o3c2waeZU?4+3u081R)S8H%rZ;i*aND>(jS@JrK0AbQn-rAhatF`GuF0i{C8pZgVJ>I5=^)s@+YMM%%<!cNIKgRp-;pp4A3{0%|4bpu9)uhYSEO&qnX#gkp-HNJ!W0TJPS#RDTOE9qh!kaiM5Gvq#U0OHc5L$t1D~K<n&+WKsRol#*Ay{<1i?zfh#~yUic933%>k5m#@{>=$;K4F!<FEx&u*&W+oos;!{7!kiy+i^ZC_kT;<`2eToe!W7ki3P5s()|CrMHY;C-sRMLS?si%%R<&KW>ZiB!6WS_*-6fOgCP%BaIQR0~5j00kN#(X!A0m9s{EQQFOzjz0w2$DN6j(qf>{0R!exqY!t!Bj4(KCXa1dk`BK@joaDk$6`qvR_;~F)WDWt5BM~y1$^F}#lURRFb8<3}x2GTz;RxZu%7F1^T9vPwfmN*$BT+V<+G!h3gT_tQxvqGsZV|Vgx>hNkvPLR)QBCYBaQ(U*;oW+yHB?1_t!GD~{zb7IYQ>l|>z5Re`daon*1MMkzqkW6Ea$5jDM~q<SWf8XXtLRo`P%8Q!*q;=S~_8eTtBOiVZ4L{&a2X(diKm<WF5T9n#q0`-SkRruqtXYS~z{58r}=OwW43a%DM9-IdmQPK2>2DPL^&#@8br_P76v)B5#8%#eur=#<D9;&AU#BXEf_v8!}@6tl0ScnaB%X&RElaK>Mb3ja(od+pLQG3V0vxsu+e*9<6}`wPuIu>!a|^jpK-Z1*|<R5U5<kv%qLCZ?VK_Iy@|)@zqdQvP6}jQ~)0RhWe%!fZ*l@U|r$JZB?A3wt{Uw{^zidyWY2mxE@}|{L6G^-w`T$>4?3$t<+58J9a{ti3hn7sL<lxbg)<Yt*mi#&qK^AF7{`v7C)MjVzX3c+J1UnX+5#pG76xa4FE3__^0Q?>6ku{-oG80C0cDW=<4m+h9~k-c&hC;P<Qe-J9H#S*Ue^1ioOTMmI(cPM2U-x2AK*Rg}5(73{DbP<f*y^`+OYFZz<Tm6wy*LRglwj;89k9kG(I92eYR$O<FD78NTxbbsms)mnx~A{i5iIA;(jBag<up;Gd`lq5tt;F~I>$liyU-$~`N)TaHrkQuq%L1XG7b<OlAwK5?A!p{^ywO@9XS@aT)6QX6&FvU@Hk{KT6Ugj3aVKO#y?2s#m?=gBhSts&|%m{rc(Od$$#R>lqSpPbl(th-n$!4(Sb`Uaw_F$040a|$T&U<OyOl+b23QH2d8nOasAqKK^?SdS41W0vP=oJ_)ca3#yt2fI2XpkFSSU7s+_GBFwgBLw1RRZ}zbt!=P9tgtKHd01-z7#(Aq48Viir*#HFi<qg81r;H|h7r(jsIui9p*2=^H-zax^I5>w9FnpwY!)a@zvZPpOkYL7S%o-gI#w|`M)*jB@l}3&aZu@AnW!o2u<&jyy+H9;D(T1}gODt9pwt&?mKCVhx@?O|ehyzKUgFF=DcxSC13+8LJ1ofK-l{g>|Al=mX0wwvtcecGAq0SO>SD2?P<FyB3mEVSlz~%biZ05f!ybJ_*{N!?h0za!7%ls5?|M|$vIvLq3fYfE47lrM1u`|FKYww?^%8re8W~X{D$xJa-hw~^K+_<xMu|XQvo*?i%>ak!hHg)>^cc|Ra;t)?$m6Q*!zDKuw|7Ra+)UuSjTJV;emKx$T>Bfj+m5WDO+4P*f5%M^RZvO~0S4cE1`sK=b=X@Td%tb@59s2mz_rXwIz%qu|6psI`kuV^_Vj}0|BOUtil%*M3u@p$S~J~{ZRJGTrxt+w9Wx)*EGy{RPZGpDTxs7{t8ouLIyk8u?E@VxpNzdxyndjwJqb2h!LH<{7|ue4`{7uqkU{yG6fFO?9u%rE?ui$*8M%WY;bieb0dp9UTfG&OvS^gHe??QGMM7iEZWH2z9k^|6bTX)p)*Bl?q|d)8X_RwY9^@=Oz?asWZ9FOSKyFFYtDF{)Ly(BM*s1FnC+tMioO(y8gcQ+fY{|BW<^Ln#eIXM3vd;X7MdXSHCZH^XTxQIRrx8QCfFREt-Yo)`iU(rK2dg0{BR67aQ9_Xmz>m7W9qDWL+CGs$gIhuD1{C))dc0)3*lKJrd-mzOw=;&(y8z9W%OL4Wud1HlL|5={e?{IP7t**uSWDj5`BcuejPxQ(S|p1R_@Vshpy_^O+pdZ&bY9@FISdP%T9;1$uF2yN#C?>Rkwz{>IUjRfVEeziDW5xufYH9yRK2;&8mbba9^iwA?d`z@UMT2UCP{Bai4D`(5f>hgOB9?2qX3C^FruBlechH^C|v^acLJZwneB6?)B`H-Qdv0Cq|mwO%9d$QVG?C83SV>9>V#g#COI_5%Sg0usTk$zDA^4D-?XzJdn-9EYEf!_P6q_9nkK@qXcsOLl8plR2X#Awbml#Hq=1soGtH5Ki!Xz$qE(_K0tG}_E5dJ%?Jg5P*!}7Psj%7=bXT2s9%p8Ji<A>0(^EW^OMAP)kcFUf?FV=n(tIcP8%gaf&xh4w-=e0GJ>^(iJ;j)O^?Ge36T4vk0<Pm*vaj4fd~ClQOSZ8B=>nj#q=>DBl~YM))m(EaaUBVJl_z)9Ph8xqZDd;AM4+`QW(aku;xY<+j%_>jhCv858+tEZvRD14p~?b<w_>^_2H)54MBu(QcXuPpo7D)m&TTTq>rXdx7Si~tYN0nrv`ZbyxE%2<88DjBQuNK+;hawRQ$HZK$%Ws5wq56sNSB-_ZKS!waZ-Rm9^lcwbVBjh5Zvc<=Udh-#op9H%R1NCd!b?DK>aLF`$s5aj4l=ye+vkJWQT7BohN~dG8D8_q(P(|z8E^rGQXYx<uEm{hdivP>|20kGD|=`)*Q<HNrcrf1WpdVW6X0c>iyjf%7#tghDAT*v!8!vZJf6$Kk*Kz0^n7EYh*steVwN4b-^qAU<x~F8%Z5^Ym3pnpoi9+RaF~=YMcKgj3b*K$v6m~(QO&_ya>V2JX`YMrXtEMV^u(uQ^h9Inh4Sl3P4NFAI`L?F;+pb!&$<w(OKY?dIFAma3xu?`^FGa(L2l}Tro9IK7N}?r!J~tORlU*XridqgF*jFU->!`jU~KblqwL6Hr=A6_#;KkG+?FzmQiLsA@M^$J63l!cmKBzH<crD1X^0@<gAad&f`GogFEZB=I<I1h}T^+w&*@F<y8TbA44ZWNQMNOi`-IR<DKf?OX%|Ks*ER$7-?Wdi2xylNEp5n1a|pv@=WnFma&35a;PsLq@@76uq=kp_t`IsXb^Z`9Rf6^Q>cy`mgeg`=OQn-G9Y-?(}Nx^1p-D4JEj=-LkoKm+$8$W4qcQH=K6VyaA!k>D}|*@p-;S2t|T`H*t^iqi(@=aNoh#<FO#CpGZNDwxblhps#=8x)!HlpII8t+Of|aCpu33rsiU4c@~8eY-^8E>FFbjLYBA|ztqck1^$bS;686Q3Eht3*PYr=5F|}^6x!Z-x=HS!63q;=O4>Px<x^%}yHL=2}gtJW^ySQQGg)}DS-GNatQD|V}*iBh@R&7uRey;1NMS|BG3LJ!QK)~9O8!IZ8!&u9$;*cG@Z;Q)tXDPAH=?XWn)JlO18vhkI%}zjF9;}dQiwQMSmr_F72`0MIlDA_P6Dc8`K2jA$sVl^4Ts!Tc6GMWWsM_JtdZ0jfdX7@Bu9@C^0GnXaOfPadf`#`j-LlA=?~KtSeZzkG&}9vc4D?(MQ7;5)sl%w<)0rB1F4H6P1}8NMTHYA*5VahKnOg?pu!E$4dxBDZy`XmM!fV8)#*?qiVoGw#*=)6{sS$87qmU6r=49{7tEe0W5Hz!Jtu`TYm&0^oo^}9nV?4sC;q*q=DQTL;>9>wFA))B#;$+%g9V-CU4d3z3cJABfcHM#cRq2lO763uWCw8MPD#@$!VMvgT@Z+fAA|1Mq#jr7~Y2_Rhivsm{EXO|>*avfm=JJtCtTsgPg$t94^hgt<+W{IklzRrZYfpg!=VAjv*|CH^q=Z~?{-Da05EbBZGg|rG2YllIa^mRX$+WLokw`*IQ{;2d8Zqk?6{{8X_Efk-Y28nfDFh6<pO0VVbX`JBaN@h|SGl$Leks$_Jj_45{nd|2*O%kj-Xwl@P2FsIA&s*5y|Yz<C;5}A?X3f;4Od8T`2Uu9PMYST#)rwDp(<I{{w_(R_E5c+JCOOl1SXDxVq{2SW1_Figg;5UIkHWjU(p<FHD$3l6ETpQy0-M0U=Z1e<izYI=r(?GorRIUZcxA6gBK!$T7dcJ{qlJ)xRs0&d?R;lWD{hsf!4*^ghbSc3z%*gebM`Z0ykm?)3Rc=S!-wGj5Up>lH|G+3&SkS5a_XnT5q+Hc8C`EOJhePwO9gjLG*@46J5~k7S?`++tz2V<smopcLk>qTlyJ`6!~TK<>lq&WmLZj?~q1bo@nu|T<oF?NDF~%MLZHPHl)`qUh5+6_aZ(5`LKHA;FV5E=vIP5i28VCmhZ7RxE5+fgXlvg17Rx{{M4vtcySgfC}<+8eJ2xbH<$grwDVXh1casGYSRq?!^p@Tln6hbiH{Mo?fX1rqaH7(HVlG6cas(41+kO^Oz>;zdkWMG@QCzl;8$<Zn(dfKn7PYsxT!`jLqvyqF+Zcg2-5(^g%z`!y$B+*?dOuz&v?HRXfG)E5G3ix-Q2L)P+%2=ED1>Qt8CHU2ug$++oD3>sNU-~DldvzNNM4U>}V#UgAQ_9g%jDBAzuwB|EhG)#=XqB&yVdw9`5Hx@^;^Ou`*_lB=&kzImhgk+|dM|@aE*?1JxcmJ62IVLavsa>HSr*ivyJZf2$3;R)}!w5J3AXWR(&Jp{cIhWmeLH7*pRsNJWHXtgTtBw|oo69@n!$#u#d0*;o}pmBZQHv{J`q1E+D-Si`Y{9zh<X_%X_<2u>RgF?WNHRN0m`2+4nKdO)zzp`hjCKiR-c{p@v+1$fUutKDJLeQWl}qi`ldRRne;0SnMh^7!vQtV>(f7Dq}no9dRLVt|m2<w+cknsrKP*}|&nRQ0ZQXi6W$HW+sC)0BvI@rEl<ELusYgOv)xl*GY+0=E@E-ZAK;*r9YqM#F1jpHCHs6jlR~jVh#8QrE~CRuQ&~*%CUSM2mp3fgtjZyFcs~%)S3nX!8DlJ&9|K@G|(L4`3Fs(VWvIGX)Io5N6r?(3pqk+3ZZ@mlwn}lwLI0bCI13Z?Xmx#CHgU%7jmN8v-s&+)u9;6<-Yig#b+Z6fL0oR?2XMf^Lh2OW@~jf)yX>F_~lNExy0IQzbhd2szwYw>}(>toc+LFV5p~?q3ccfQ>1!*UT;Me}ZYJzCKNxB_nV=;d<Ye006ZMtCyo-%7bH>04^*}g1uH3#f))&pHp{92KBBodO!cn=?gzX2FIjg07SwR+g+})0h~cqH`<fu%)bFt&AQ;<M_ff!;D(zrf0g-Oz^n}~zTKmyWIRJR@t#UgnFjP;;)F#MH}j~Di2?;})^Dzg^J&;w%?Rbm`YpDNGGMZZ{TPT&)L?q{<v|n`#Se!kxWH({nri+CdElH{K>yz?)fR*4LHO_Q+ErOVxPJ<&x}5RlnZ;4wg}{vCJ{*(cD}P{!bxzk2GR+98FRH@y(G=#izvM@HlBOFKVGJzTPMRU?8^wso=6|@`*N~I6d|gMP#a4xISgAvy^-_>zOQUiAA(e|~nm`p;?YWbcX)B3RJvoqBahl>%^b_xKm}U)S3kXOKKgkYBLNxBAFtA>TLt^6kJCLf~ME?F5#DP_7ml8{+a<|>Yy0t7{KSrRmXA}V>;6?g8R&BUKBDS2j2+Qc!<wSy7EuG>%h}xf^de_jQx{TZ?-l&#PQY+r-q||px(ND<5Sl9J4pX3PL4&tdzdrE7&2UxzuH$@AQ<fopnk?Ryo9F<v*d-<9Ms|M7k`Vb#AkDQ{2qa7vMiFa~0#`g;kP9kT`ufQNZ__Mq{liaPYj(J)Y$J<EiY()o;_y|Z4{!cwimQQ{D1D(8Fr#hymojEbaYD?OQ409bO6F;MUk^lNWW<kJ{O4&1>9K`#9f#{QSxAi~@rv{?>pC+CRB~yBh*~83(JeOm8vN>6!IK=?6Ix2k1e58MLd-p1)YF<^N#vjOBTK$|BTDGW4iM9*kC&;S8hdo!N=P#~uP&Saqr75iar8gXeJG0Y@*G6A2Em9I<IJ0Jx#FC58%`?;}gC9i;GVAZSH=uNOrpWOvtuAAjUPUN&0h^Y#dQz5ya^Bz={g1FCVA#YkedwhImq}8vr=SsNY%J8#t9@dM67r-6h&as=T*NRsMKx9^@-~&$8^X6>+Z2|GJTNySM#K(B%!dfg))FF43^8GagxcDb>m^z$!b%>zxbZpkJ;_aXCV*MrKW+h((ApvBBS@qQ6B67F8I^*Gk_#)hR<c!N3^!4TCQ8zt=rq+-IUzgtwv&8T#=saSxNJk5M=TUHk;-JQEDH>Zgxmm4grm4w4s@e7SD8!W>vW|k%jo+1aMYM@!Z}4{afTOMPC_v?uc^uaq8(UoL{56OR&0g*QZ5mYch?C%o0|ZVv}yoQRQ`M_;?~e^nE62g>#0oQgJU`5RuqAesj&s!KR!S~4X!Lib5g#S+})wA^xAHY0Fl@-OoSuIZ3?PSa)Jn@pT}2x#$lzvxGA1~FbVWQJf*uolh>so77M@g*Wbi6^Ks4`17v7y7jEYkksAxi$9Ph|$IVnghsG1GHy^>&ZWO-st`w4X+jt@q=!Zoz36@!tY6bgJg=vhU5l4T^tjHcSG=OUu{>Imc#Upsj@*%i3fU4iOpcp4R{aN8=U|M-CMb4I7@cWWVYdX@6{>37Kk5pXJ>@SG+EBZ+!QpPu%UW(&9Dn209>Amgit~}ky#QV@PNLg~QHoOFTk3={oDuWp|N^Vlt%)t%E1sSRS60*}xH)n+a2PKy^b%I^}z7EQA;%<vgUHNx*awND1ig_Jbm=e#mN3g<{*XOz3c4Ft$$Ef5rY09ax>|=+^(eTw5I$zH_RaLBDWkNf0xdZk2vxk}&GH!wPbv@7o60%!J(zq){m3#^vZ1*ta=W2`fqD%b0m#dmTjNRgn1DHg;UC_WP5x(DTeZYXM&H*9mr<y20I;@?I9}cNJX-dobL?$XH7G}VwN#^?pL00MD)0eP_{iD<=@f2k))rN(U8r(4!i}Jm^B1BYIv)K7J(mx};IuUZER08WGx|YZ{5i|E4$vEx(ZvM^71pz-8s&n|4!wSW7Vn<8AELj3T<oFGT7RwZ(!H{icY!zEiE^4&F6)!Aj^QY$=4Mc%VTHTMFEeJCi#UmJ>iZFq;0>)>xI0JV~<B(oYK`uo`B+)NeD)aSscd~=H`R6hn0cn_DM|)qz67FR}j8iKKR3T&T&RI*-T|J>Qeu2`f3`Wo$sfpge{oT_LnTTp>I-nq-%jklnd4mM|E5_*%Bvik}bZ0R8khwEYfv6mW%^D<G5)ZLOGfkv^^TQEMT2I62$=-NOUdFyTQGmbowC%xO(<u@oQ1|9-ph9fAbv)pXCU()^9sN_1!)sN2R0bpJ{udDuDC;`y*Pn>M5*b-w0S1H42zN_?GlGJ1ZySN9rC(ml819en@nvFdrIDb+-C$e#)ob3k9a2cV0xT{6AUZFK&|r9~g9oGbm^4>VnKmh}1T<_v3s7m`v?0{NB$(kzJ-h-1ico^4O;g}HGne9@PYwcn#ouflqZF~RXm5l%Lk!N;Vk}|KZ<hkk?zWvDBhZ|;K{VyT2xgNH+vEkRT!W{LWS$w|mPk4+B#Ah&R0SiDfdq#_R=?Lj^PMFpprDBwZ^FzF5;Z*$)0%QFQuuwvBqSXCzq9B<`b__w8Gd~c0^aYewBIMQbE7cdceW34-l=iDC4fB-e|wHd=|*ARNfl;xYLbn8$ecuWozm@DbDvHbsWBzV=RU6nK9sa~;W}RJQM&>kpv?u19J#;{CHLygK1Rw;FhEP9*2oiYc>`YrJ(Ni!K)6)mWM9#PK+_^8<$R?@PG8VqZ$kA)1u5)d9YFxS2=2sYGFYX@p@5glE_k3rXgw~#U?#J8(zfV1bJ@h2Je?#MSD3K3Cp1WXwO@l(Ll(h|jW=1<nJCoC*@103Tv&0)GBZnySqE~Dq%Pc4Cm?P+V!|P8G|}ieztG!JKN`2vXL^l3Jdwr;Vps2)3===N0RTwxI~T~f&}e)7#Ww)x=)qoVmo_O&2`o(OWK?|wsN(;RuOxrDi3j*8fgp5Nm=M5~<);opXYs}VPfRnTh2cVbzO=&Z{<1CAEqR0)#0V)X2_s9*I+V~BxpXHsU@pe802Lkl{~(`|X%ZH4tuOqrAhJ0x!SX9Q!?<0WQgG4LoEOG0MaAV|009ORW-P9g&Gu1E?zBq7Kz&p51J~H)Yc$EYN{S(%7|j@7VTfbF8?@yggP7ecbuKOm3B+(I0WmTe;7>(G{3x@7w0-jnrkNk4?B51c6AwRyhQ$B3Xnn_Cy*dlcgoeo{n=N?OK=K2JM$v;6$^<#u1X1h&VZ^$X5AJtNn-Of%x7Nj8e5Q3C#hr`C$O;NBx1&<)uFPf^B8UP-$_fa!A$~j8>v;*e(MI!T0YN>bb+hPdvr2A?Lpdab1V7*WE4KqPp9HNtY1{CCZ399HW9NtxTPSSXC6o||CINq-wPF^VTra1jG^c}BZ)+-aS(sqj1*B1rk+i1rGo`yT-N;mznl9uvKm5cU0#@xO>{3O-6@?`SKhKu&j(m#U|Da;-V(fq>jA4R{YDmVQUVO5|ef3e^vIpWStBkcc5lA7mjdN58_bTBcl)6^&UQ6)@OQoQ)$#gJk>6T?c<=rU;PgIzmZ6=jxPGGsljrZ3^Ay@W)_COnJmV1;y>3Tn0UNlRaW>%^G4V<y)G2&)j(lRl|M}ngdr6HO}dB~d-MkT#;m=V@}7^c!;$0Z(8^hK=mMck2Uy0rXsK!p<@NF%3K_)tYn;q$4+L>LxK1Rs<ZcBN#?Jz&OT#&I*v%o?zaUV0UIMpk5u`vy(EACe_xsaW%Q=+I$68qOY4NS2BjDiujk8|Y^2B#g{6P>0Tmx(}S>_Ag-1nr~^Vn~+AEPI-u}W5dpD%gVtK+t&--hEU5t$1MTi8`z_>ryx~U^kA7dk@rf)U4KOS50a9d*r{#M{rN*ku}>sgoj%3OU5qadLnfqZlH3vpFd>>B7nw+;uB1XT^J#6R!??jOi>#+Z&IL~#yQNEhZ^l*2{0=2j?d3N!Q$AEFai5F9zdfNwRX_bK#WT)NcAy8Mu6xjMy8$sxQ<;~D#JFbW1CQ@}qk$1HRvo1CT`fLRFZ<@D%D(Btu4=8>i^83zzacQG%eHL7P^)N;zzO!49{HD^f*@}75w5Odi-|MzPChD6Sir%0Ig$XRJBlJ`Qum3JmeW)RK0Aa3J$0Gb#}yxcJ6WFllqOtJh?|v05VZ*1*}j6#)FonD;4L&miJT$<a{_nkD2!g4Ro5FXc5gccM-AF+kwsEjd5?fxI|3AJOg|L@VtEI@H6BDIML6*g9#}jQM0owt@hBwTC4cN?dG31I>5+!a|9t}vcG_=muJRmDE;VIr+43I@Ib3+}#9CnxLVZ%p&V63^ubh(dIc16tO%HuXnE2g^N~U=R!xlHKCq(~FS?s0Dr5Q&y4Pv8(&EQIU_^7lEFVrDqzDpYBVws*?KYBcTMWN@osDY8KfcP5k&$`Avg%%kg0#&qd4@A7HTssZ>R>;d96tpMFWGbt;ZJc0LN#2_fnV7sKb?~o85wY!B*`#htUf9+bfOQ!`{o>)8;z=v1!1i6q$%?L18;XdDOj;b2kt<R}p~je2TUp}=d4g>~C7j_X2}pd-2mSQxHKWu%!gje9CHBa*o|M?FS@@6xe1t&PO-5?#+(Tgl=yx_4k?Hr;`L1~k7e9aCLN(g`qRq0<SUk6e^uibYN1-aRca|p7(x6d+%6W&$PSCgU0yhzbNd7pBu$J?D$cA~kU^$0Me_r%Vo_#VM);5T@S0Lc4VsgxMJer0<(v1Rrf(q$9H`oi<1~1V9?52eYtx$S-(^6P5{cQil@o2e?;6tW{S6>cBQ#GpeP8NS6yQ7xn3o3mHpzS5ngqg<@mvMzRmRAR(I2B)&SE7nXd<=I^7%W4eBGQ%TorvV5DNdvLF(%VWI+vF&!p{8b!$SFrl|Zm{<Z$z#0{|I%L1t^O&jFX99fh6vRKVbGvPRnZkC+IsIj3NO`etDjBIpHLPQb)CfT$BEfPZEy1NP!NF!@Az5N~nb@53&xX;ugO{lFLOglffo;d>#iQz&Gt(nGYXY|H{yW3{8);tfQU^G7IfF^PK#9#_pf@rmq5%Z$@Z6IS1@*6|zQ;5Y(xUG9+VUjhS-R|25YNBtFiNQN4~r_Z1eMV2_onpv?7-H4c}nNL1%K(&iXoh0vu6N`$;GvMFBy~M#30CrEX$mEc0PoIq~1U_&}=F@xMz$i!tD~a$o14ZaN-_$^w#7NTpM~K<%#qsA*OnA~90Y?(~=dan>N;}pP+c^7<e}$dTS97t327{)t7tOc>@3N=mFrl*)Q;KR7vEAlbL>LKzHS*&382q<c8SiemLp-+T!Gtv`-9=>|xZy;#2G0a^(Y!UZ1wZt+0Lp}00b$pUbe_kf&PB<o=+D-d`quOS_@rq^-ary)E|Siy(0AC4W3GAC)Ip2r6<M19j)N4`fiX|4PK!Bs{eWw_*Wf<ApaU1Zom@qF(mQZ9XwCw5atmzfA|Lm`Xt7BaVc6qoek+f_>h`y7=<r~Eyl^*Avt>}g0`NKd!<eq``-QVzo1%<KA@B8)nzF&usb$Q78f&ae`Ne|%sJd=JT4jw5B`Ff1464_o+zE5q_RqQz8=QXOc~Y@Y5`JpJ6fl`AtgOlio=hq*R4L7GAKMcl!3#T<G%w2aHA4I#_MSMy#EO_07vdIXOH{D}S1Joqxfgd`SW%p+h$YkdE5Ea)xS*RviM+~-AJhoqE9Thu)y=Qv_DeTy$#=FvFVTEyysBY^-7_0|x8hfK0uh;wxk?=}$<=&Q4lY17)C1?3&a9&Qqs)7>+h8i_7|UM#NKWMpd;F?)<kbUhZBrBxf5hLuL=@1+NjiPB(Dqdi2_a`htwM(py7@mZEL_pz>n|%_53WJKvrAH_RUWayNz7XANH9&-kId|E;{KVcz*s03VS}LRv5!dYnuT?^E>=jXnSdsALh&jWiGg@Jk1u5%D4=mmMa>Id1Md*mFbXgfJDsw0EhVf-0_ghr72%+@3t;cG-hMKY5Pt&eT$yKhgr(9MfD1?TSV>W|=G=XP!kPCh=#zF&vq2bnvX}HU4TU3umv>@3F6|E-_W->h<o;g1&DC%5Fh^^Bm8t;7-OeOW(BD0Blfsz{RiIdJ1&RXliDc&%Z7IjPMw0PDd*0nTZPN|l_`rGv*zRMFCRTER%rim9R?a0onzfnmo|0B51|pHd#H6_dCKr=7R1|R*DS--`o`I7kqFES6OL8~@gw+Z!RM3YJ=wwj2J5)n$v)-^0@+^DK*|X<*law5IN>tOdm@_9mRL*nd7(^p_E6kD`K^9C9!NdW6kJ+X2!_m7a&D^}Q_n;UFeU0t)A!g#9F?+#fL;fRjfJ^QJW`82@z;5ypQx+8>xQ~3Ya9tU7$s=IV{Ix9?(A5mQi|^cuVGBqtwL*<k!m4I(0|1oGxOp>#;tS!3J>m#=ms#ATIKTM9tm}~M+sKgoalngkr2E6@%u(xbZ5+}iwb~%sOSbMH;?M=axWFG=6RHooT)E|J;$%EZ{*xz-yOltJT_hzT%7R>?7!4+5;q(ML%ZMZ^0p0pjFrA4&01TwJ;=A^!1}=>3fo$P1+osE`Wxp(C6QFVp>39uzos@5bw?jnVJLHschDAbb{-2)C>)L8u{(T3CCq`dD`tZ@c+4`GWjjiQsyr-i-#1CDtfTWR7#IB7kKw&GXZfb<h*yQk9L6WEw<bh?LhDoLY+7;#S=EuU^g4QPfuh_DzwOc#=!B{A_iG8c_t)|o0G+B1A_hUA6>(Km=fuOviSy4Yv8~ybZM0v1Vu?=XfIQ*QOOAtSqnQkt;@jG~c7CX10&aX@ucsV_@I`k@9I`oU<jrK8z)ns}t7&x(W5DG$<k$@VTfGEx=Xi=Xv?psBZq91nr1-vEX{Sr}!1D<R+gR$Y%ge`-F4Yv>$t;(L8vd(c^^~bpPqOVzJfX|m6MZ};G`NY1sGicQMU^QL?+<C{jjv031(=MFJ1YiNdkQ@AWG;^{aMvxh*-gOvs-TBb7R8t@~+q&m>z_2XK?uS`F#D`48dIph<D>*d(#BN_ozd*%TN-j0cY#{zwH(|&hgq`&jZHlfVztPFIPyUKXf*%l7!t{aC%mQ#Qnq2e$2By(bQ=%~AwsfHlSj=F3lmt6=Zel!rOel5>zQW2^I9cqG6*XkF3|LtrJCXTMvJeKn6S=0-e@JxEh^-Eqk$!kdmG^z;jKT_ug>rFz$ztDa)Fy?x#Ht4z6wHvDVm-VgM@h}k>hZS1LjL=FpPy&k0Q4dWZ;}dCC_o|2D8*&OsABgDPjVpkxpgkpCwrkr(8Kdt->Pv}zv5KQpRhtWlZ3#k&7Z7KELNfT)txXQmP|4wL{@E}GMK6$7P+GrbJ|kwTuS8r;a62;CgzH5JR#d^j-A3&WIJegMVYOejwO6pnX&n&iMS{l%4wip*C%k$+og7;b3rpm{N>IIOOy#N<>NsaXxf+wn$E5@2`$;cL!0mAU(LtTMh0$rx$0r__kn1^k?`L`MH0JA1j{FxUSux2td^y7>&Ogqw08}DAQ|6)sy_IqbdH~aylyYWUu4#g4AR+xI=!>36}VV(Vn8DAl~d>~c5gcKvR;u2Cc8x*K??<DjDZ$U=0|yx)c$4!3sM?Q?*M=cY7-#vNAwSn6iz{5;SUBE{rm;!V2GrlX$=Hz!a^TRRTLwLO(0|W7H3I9*)&?**$J$!9$baOfsNa>fR(_~0!08!kqL}M6acyeyrJK)+T%cDM89~uk5$bJ0t@|qI#CEIKxWkH=Mg@~{^Y-CM|G((>46|%+jJ$9z@deqAP^95#fFOgxuwwW7oHR^<)~^J-MOEQ1Y#c;IJ%S^=z_vQ6}=W2AP9j;Dh%1^4>O8$5pZK8sp%k1=CTi%83cCqK$l3{oxz)BKwS4jWa47aRjwkyl`Nfr{t7@Z_E=^v9T-XHeU<T!kCDwGwTlP1FZpobq$Nxh{ma%K=!jaS!501pFIZ?LvewTKC({K{WL~9pqsB|?=|EC^^<Dx4<TncAXxms0?iv~b7YY4s8C(>rGGq!=x-I2?eS`10Zn{LmK3X5`4&B;vu90NOQKu4-Nr72$T?QLMqT)DUJY{W?%?F*KXh{i5dEIRJHZp#Z=KHL9e9S2g`abgY*s*ll{5!T@Lo714mDO#JbZbWbjZyp#pW6Z}wAyI_d(5$*HAwO9)+qr#n+s4v3G$`vu!fl7#M7fH6-qI$9xQZDT=&NQ%}y~(9jfZ0H_H>{niygkP(DS%`kL|pxOs7e`NV}w0WPZD7uU58|NW#d@V6g?raeeDV=4D<*g!Q9en+;!URI5;)v%y<9em4N?vCiFdn0`ojSmrkW*`e8a>A8!C|l(phGT|M!O(s&+qY6kP;kd!P?#Vx9ay^IE*QtC7<!no=~Hb!tVNJ$S4=w{h%9BiXVn6oy1RcZm#msFa6L8!3ZNK{EF5-c_51+72aCCOW=dl648|psR4S7wMbFoxL9Xlnz*J$k@&QQMxDZk%WvrG<GGl3qfRR7>8}~>)_u;G%Z$S*QXlNYT^5CL(5=fpQ)NvZKzM&+eL%C!^CE+ANUx0Q`#5tW{VSI!lStSxR|BFCaQ3J>c>=0dAa-v@v<;3=3PK<Dt>jd6+R3hOdZ(`=K?<Nq@u&tXK>XzBglMH1Mn_;e^m|<9*D+>4)T_@!hG6H*7m-P6hNC*4x0z4}f486y?<(e*q{G4xX=|iF+IUh1OODpA@Q*m8SWX8Bkt$7Ao2206HyBSaM2#1HnAGG3%D6ZuZv=q6M>;g-FLds>>=ny7A0Ez`EmOf(C4qfrslo2QZ9l>%dYVeIm2kfRz%t>eVLVEn!d#jcafbI<nYJ}+gJktjUn?!P4a7OL`T*Z8UmIb4=wlp<N?B>S9*Ah?~4ffP~$=({O2XzOvGX%>(w4enqL5nRfs3R`K=US*d6-wkEbdl5i&GrXG^}}1ri<22CwUff%bv?8rdz@HFintepMQO{jnPibi5n-hgg!{ACiTqh6fNDL6yG9%^Y9|Te$48}Ap+;>Uj&StZ_(cfn)z^Xq!E{J#To9<{yfjbc5W&rvM3iAB&E`PZ%~MHqA>|a$=Be+_i{wqbycX<nP0a|#I|Shh5^s{fgN9Q%g)1em2kCbl>YYgO-50x-aOkzJ#WyRMIJj4LVkWE(<_kpz)gv8LfM2|1mLRK1^VA>#dTP-mB_0))I#PN4SSremYQsXK!KZ==eVS$El)%wY=CZsq9wtcwm}O&ZL(NhL;*Duvh0=odA5UyChu$MrA?mVD8LP1V(ateAKQ_rc_d2-nMzd!J+FGm+bL$8#w~?80Q%%IkE{CB)WoZ0BQkRV0l0=}6sCYX?#S0}nQICQT)H+DiT8<kA+l@>_aw9k&LjllO??n_3m8+jkNBa0<6pwaO3O7@BF51u<VAErDXyBF-@=EivdqG($Db^Cr8&y*=@lTn(FIgNBx1GaGH2PGIwCakh{`ybaJ{^A_JIkMx=H2RS*k40Hy5{Bv-ROgAgsCwU5)gr2LZH2jTrX+{h1qadSN}6IA8QZWi-pc^Cuq?5Cse1ydxO`8n=f$B<c4XnO-0CDtSSL0cbz>MXshl&^g~G8(7R3OAUZlRI8f(Je7v9!CoG|sY$)HixKnV>B;S+M_Ax`$yQ=kE*X&u?#bq75xnHIpA~V-BDXmGF`{AtGOuJy?G~N*S+F={MuVlWe86!)hOT=x2I3+2(YQI9uy<U|%J_puf%730i8GcPbXa{#r92SLQCkaYhC;uF?#mAoEn608Lz<&ergmKj$ywiB-4vXDsvhu+=<}6Ncd6fMm(m<Q!WE{1H78jky+?i7A_q_0zPu{(5p55Ii<;Bo8JKV^EK2ANozbEOLN&`C2L#8;u!oZsW0Nb?#KnoMFXfPQdVAqNiN*iTw$zb{Op(=6|Fm!z_<B_9|0{$AtddXEqu`TRRW?RW_ik**<^t9kMH~|X69nZ+q^5DkEPU*j)1}-}k$J6wjU(Q7o2ZTI2Eu1UzK<IcDc%~}4xVErAUgUQsF+9-Pt$qfsM>Duan(R;0ruaKF5?w{g3`}KaBrtvggECx{>8smGh{No1#N-lR20nN2G))M>+A>GXqz0?>-;ep5L5JggPH+!L0%UzU>3rAC?=wCqD6x56rV9xOl%(F456ZOg>n;KpBDVfkn;o{r7i_s8p(VdZWRecanMl}5Q$H7vHkz>_*IXMJvxFRs_A93y6d-Ma1f~MJ&OEq21QWqL^>0E%?wv3wk50{W2!K{tOwme7UO{!<6oFdi1@q=X*s~}OzOhpD+&d(8z`xNA+K|C%m8&IUH!T)aP&Z+qW;m0+azJGP5>O(OF(~hm2Ot!iyL%L=6)XAp8Yd-pvBn89Szu$%w_nq19jk8LYZezaLa}#K3GuXDdpIt~CgG7)Af%(&<&&Q&&@Zm!`R_|skVr8)qr{URz-LY99sq6UDT0ht<s~NagUt;rxUn%H=|B$nv-~OuZ~10t*j~cLpgmk{Hg9dhBIRleKv#Xp&db1&N19YaS`DT%RIPFdS$xrcH&h)0++cV4e)%LJvtO{LeCVytmtcc8yf+mNkD-)FaO$)TW&Pk<vSiZukN}E?NgZOck<bXwymQ&%yq56Knc37_@T6n!S(BgJDfSwLb@2f4z$H1S+CU)Xo}PsXGcmbiTEg8cQ9l4xa#FPFc8O~yf9?eCn6UkOg`6X;U6Y8VYAFy;sZ`rd*vc``ImABa%E9J`OL8-xAAISF*hHJXimJiUGFhn11dG9}dWFA(aBj=|!TycBX|#Wf)pd`7J}>USFU{{(e@yp%)@XJY4M@+U@d;?>tmc@&7CRXuZ+_0wF@Rvc?72nt19>$}tn9dShiymvAv{2_yOk-m743R3i9Q?Lc_^o-vGI5Zi{I4Ik*9N^O=@{XY^3Gfr_ee<2lU%~nCPgfFEM6cd`FyFRoGJ-h)LztX?uhC*|!uHpK<o*Q|s9+h8>#d)B*zETn6fgkV7%aLTcvDMlwvfr>S7JmrzHQ#y7sF#TgE1*`^5Q7G{SyR=EefA;!3HEc1>uCo<eXg(JU=GhE-p@s!F}SB5MweL({|Tykr6*5ajyDz=5<&bLzy3=&%VBH&XYapdRy3IH-@HuLWz%*@Clq$>yJ3cuVk`?hX=s0ipIibZ}L<S>H(2SZ7++UDG~LN&o_fIoLdFrdzPT&EWDU#`*Y+nS8<C}AESi%14Gb`Cf;GxDd+UG*L{1$1Tcr|)%$mMF)#tVIm~3AXlwY;=i6i0H7uE=>C|=OXxor%^Z@KJ}6hEMEc}xzOy+or|Oh@n8#mm#GHnR1JqMA~4!9h9zj0)Z()FpTN(V-d0|7KEn*p3=Je2y5PDwg)2MPX<8WtT*?hBnG>Z|9JiW?GXM}`7Wd<D>qroCcdK%oa%V|ba>aTYdOR%Pf!1T(3*WE@7!cJbKO#GEqDGPM516~lFcd)4!aI#nuR90O36A=UH;mktz`K#Dx%UOv`U_`qPu97W`#vSh2SLjXia`EN_TOq5ys)(h))b-gZkHMl)eW$9x1#56eNag=h85SgM^A3(_sn(3y0=ckRA)d+DpR#>+SpP*HE;!e6~7*2t>L(h*UxL4!akL~2h^nG8Q^XUT|Ks7Zhv&aULD(S_HzfU_L02}Hc<<i#gk|OgMj`P|8i1Esog~E{(kip%U*-@r@^iUoNQ0`ng(;*<8lFMq?vb1mmM{xfd^06f~rw$ms}mznWKBt6>{~Ff4~*Sz#|9t%yG3FTw4g0qqw|X;gMvlu^SG9!pX}tMS`#=F8I8GLC4aeuB{GNKzS%#Qrdpo3H3N6uK3>4hGG3Qfb+GdOlJQB$TvfL6~t}HqAqIFfMq`d@e&|BD1#=(#VaYO9M%pFl5ShC=onz;V$EGPM8JN~bW&M1_`BumX%ckZeWpj(RkB4{Oec)G7BT-Y3179JTOC10<qC<Sn*nv75h+bbL~dkg(Q4dLS^H?Ny!`ER;ru+yIdfK5o-Fd>s%UWYJ)tCXv}IYkls~dPyMC$|cAeYI3f^3L%Lm5x;{E@yaWEJQ2BdM-&affvt^{gVmLJ+w#+7!Vd`ztr&$<K3DCrv`J%Hu6W=QdCnjAOMB8L^HWjPCPfh8n~)WQ!#rm2==L=@0@Jl?AtW$XG7?R|JEF~^otu&|AIB`KM1QtsAk2*5K0p+m#TZY9U;8dWaXH6XjqQFcW9jud%Bf~EpVVvrP0PcP$%#B8I%Sv*i1How)14Wg7f(AjBBhL7|>R$f*br4`d&K!AM<on!tbRwf6a44LKs^XL&CtHfBVgy+k<B;M68M7ryhKp#-zLIz|NEUr@fhP=Ra{fGB=tYj$mCXUD&Fu2_{U9if{u2f!9cO1dpiE!+p!u(T?y^zKf!U1I5mhYycJYykI1LY%%L@2NiXzK}~zt1R=OR*{)r6z$DSO)U#Fb!|h9|@`3JgIX#XrRow<W;vupn&1*ntp_hI`Uhqb^di2fFAqd!)7OEubZVG<#xa|A80R$$@269KaS-fT=w7)fuJFt`gI__)(Lhboeo{3l%ntk!I@oD=)dlF>VEK4?vlKWZ*ggGvh`qrJ*|H|ZD8!_*a*>GApie3guS4NX7Kq9WS)rV5Gosc+Q*^T<mJ7|p(YTq_$uU=n0{0h6YL)#iR#x6n(=)}$UsiuseXHB%gJD>>Z4M#)ft84GGQ9xo34Sp##hhlA`p2pPS;dyJ{)=(l-dLQz17cXbraTA(@m4`%yUUDB3Z-S+a_`ayPLGGH_9nR$(|X|yaO;XeaWCUk#ZfEj0>QoVgb?1NgQhHmQ8gAaGVj$F>X1)1_4KZU)mF2Y+Le^rmcAsndBkFQ|x*(B6{eCkm718S@wXN7X393%Q9*C_ZRoG#MOQlM99*oS8M#ur<k?d39EtUGO}LEod*?-lqXA&qeCP{V*n=K3Tj3`ip3AYcz*ciPcc5r12;YDZ~pxnWSi(FWNbnIJ4UkxO|jonpPoDQbv+(+yHRv825RcY)L6%V1WZGKxD!}5%@7)qSVn~~xjAj=V7%@Kq#+64j=tQEcoQn&JEB>(%#bIzi#WOMJN`Y8pBq*|>eX92F^W2c@81cFQH<{wKZmcH0RM-nqlrxf$!MfYMSZ*OsSG{NEAPMUg^zbSfFo7R!-fl>DY!nT(Ha^O*>arOuzfFLWL&@+)uN11@XPA{G3t>#s`}Gyg?H$vXy@vYdZCmLV=6F=eAr3`r-cGpZIDbcP1goa6ulY5DQ1oX#(G;-RLRBvM=s!B2D(6Cet0;N`pa;9S&Iui=P0dwYPzeJF|5&uf*2jb9gcoP!ZB0?`<t{u&!90NW-kJHyZJB+=xk=P^*X1h8$izt_Sxx(ZgThH)256ZOvpJ%<;X6L{97GAORT6Cwc^WbpuosxWs`N?$omG={fmNNSW0e3wolM5Pm{Y;bVkBtk3t6=5D9P-QyQ@b;IBwu)AEJ5<>xk54A0)$D2=cvoVawNRBTmU)2)^B=MXzm)Xd`>=;WO?!SYDZ6Oh@+FWJOUdzg|h)#1o8UZCMXeQV%1kRf$zeRNaXkIbIi6cLjH1Y&JN0r4!VUbpG6*vRpkdP6<zAhunJh<t~j=@;m4rY-*;tOx@wL?paMy!2?%(9gk*dn*vR?^=hD9qrQ^&>*|%`ig1IElld9wTSyh&R7E$WU>nC<-1-^4swZHPhroPqU$>)7$>CGkQb>o=f`jwMC%A>86Y)MS#@{Dv&epTzyt8L6kLgufO<EbT3l8BudJ;1!1?E)(EoqbRNW9*2CD)o$)e=8$a0mqShta7qH$1x?07n84ArstIqjnJL@keaymR6(7-tG+bFabsQ~bY1(xY-10*G~5ru#GNy%*(z=;%|w*43^KI#gD4LR1uJIVSLMF`AV{LMN_1yb^}WWt%uOmX*ZG-fl7F=AjS|c!z+EASquYA(=!$bj9F_8U}iv31}IJmbHCO#UMFPNYRrIfErM3L#71uUoglVdYcJVgKVPwMxklg+p^9Bg=$e&EUS>!W1iN~%sEv|H~y`f=p%08gwTut{mJ`Ov7;D%&>`A}FH=X2rU+WI?n34cC7T@J+&7;a1utdK8O*UtjjrP)1VslQ%dZ&Vke&LjMhKr3G%jGCvWgUc5skic(+O+xL6*0XJkmc^P~`r1@o2~()G=Di0Il$Z1KkIYTj9YMY9ef~c7w>ILIQlY0lJBx7&|a;(+0r6z`*Ppr3F=uut+N&uYb1T{XhPjD{ida-w!tM*-3GrwcdN<ySq2-Olg~vq$C!NMMTL!6^sFf0cipIUa742^lriEB@|UQEg`nw3#HKHo;fVI%jVJBMcSrK!r-ti5}aD%kD*uD$vt+@Vqc;d^-;0Mwj|aOw7^gSq+x?8TNTzCe_C+tA}MK6=%b?o6~Rwy@X&xjy7Z|5{mMXx+EHl2=?<Z&JA6VD{(L?k*C;%5$^g%Wh}KKh5!%?rp>~^Ogd_w*LJJ9rJnBfaRAiyTI^N!@@`g@bz<m0bO^V=KY+@^&t00c$xi^HZI@%>~VS8y>ETXnvmcw=3*}81Va1bZ@RJYz7e&bjU-lg8d=n&#nNw9hIm(4@<(2O|=8@y3nwzh<7R82_W&*lwz@*J;s>$)v3Tt_&oA|t9Cvo}+Y{PO?;5(g!<q=c)qi$ZZs@f7IFx=vg1OiC<vy=>j)tciw?I^Y53qoSO}39ubYMMjMpd~iiZ1|}I{2jhf62Z64f3LQ0C<_MZvO%t22hU_Z!=y-Q|iY`i@6Pr_m!xRP#8A2JT3$=qM2#Z~`&sGvwl2aI~1g4Aeu`SqKxgw)pb}`&ERd!lj;Tp0`3vxlQp#jR^PDKXve=y1>`Gk+<4lhcrsq?j|E6E=>9C6;=Q}wPaw#tf#OtwRvzNQ6Gh)s=*%26q^+v=bkDDR{BxC7%PKSfd&XM+U90s$vRkO05{qR4~^0URn&I&HKv>`siaUC-XIQahZg*|=XY3YaI+;$EZ0JS&3H+=T=qWJFUZn2x4$9jO(H*GJM$AdssIJX9@Fkl{aZ1Pu=pcYr6$9T5J6I5pJy)cT=nrC5ka$lPe~>F|fco=HVU{bW>%saBCucb%;jJu2JNa+Qkj)x&rz>)tJ}T|nz`D1xTh{G<N2W|oamr;uf-s`q!+=}aL0jV%qI{+_pgdvx#XYprgGxG$ELaV$+_yIyt4Da$hF=tZOv*hn>+$>%@kbLtGz_f@2)H|nP;;kMV1?phK8-9PA@{*3ay-+McMf3=FNS|UQbEh162^y!}DdvG>4<63J)0!<+c6N3#@5fM>9e`m)^buq%WT>UJTTI(h3_L_}%W0%v#cD>9h=A74CPk$dI4-@BvQG;puGV>1yxOXwqjK+V?3Cs+joxx<@93i2bsG)O{8L4*ToX*hQOVo-@zVzVlHYo-}GaEYNCO-KdM(U|DY-FgInwq8^MUYbXAIsRzvCa8RKg7%w`s!5J;`@KH-6hq~*Al{p4Zdt{LdY+^*Wal88QtM~^G%=NZ0PPx{W&OI!uXh<Gi=gQ5L_roP>CMXf6UzUH~K7DdcS_r**)BdarrPl`}FqM9Gx@MT+ikcNPlJLGms8^6MU>waomieOQ=Zx9Wk5MxC<QBgUgo0X;t>cm~P`l=|p!e=KG%A2<$6@ZSHi*^evPR>SS71FRn4xgXwzuaD7>p|LMQc$+P@<L%v<{z}Pe*uFLB|U1%W}gRt8|FK)HP!d23!+taFCOWXy+&e;T`va4>e8sgYI)Vz4zWx}otH;ic#RqZ$g>IiPSZcsu5d<u%6Q*?3Fg5i*PvS48=eh#`Qn3k)H!(?5pAkVwT!EI-<3##J_8ynb@H|uuxFTN9XXZt;mE>@GJLR@Dz-+hTWXR+CqZQ!CsfO?_&7I8J#GtJ)UZSlySK+B-YStML}rMarB3NXmyW`vN0D`>+8cR~qQBOm7CdDHgsnTrkN_19i}Dwi8_zYD1y0%3cun{@I;m+kI-)(EgC<zODqpL^^@kAAYb#~f0e(xEp>-5oyK+dki)VSLR-qwyH`m%TDQ%}h8q^5MidCWDzUQrV#UdS*@-`~7Azn2T@S?>8R3o8lhgLyG7yn*;_h1tN++>G7MIQtp2<wvR+veBYq#l@g<onQjq(r1{_9>`{5|^H~f+ntAQgJ#F+kJ5MOv>+Wt)c9hM#wSRMp!8g6zle1?AgnF*5ihBilweslgy-}x`jb=JShZm7s?rXo#8T1J;R8lL0BZi(RDU*??1bBHqn*eh#02mx7lSxDpfjCUVFpv+_;RzK=j|9|6H6T?HA>)Vz#uzCO5C9ng01yB`T2L!U_^{FZQZ-2fCz>GDysms0V41*B3jrdfaU^T1Em-#oW-7?QIk0OEiQ968Xq7fQoH<7;rtdk6gpl+^zE3FS4oJl`A_#5j9hwqnw9&#Grm-1+6&3sx1i>yyr7QuR4=s%At^@s6wTl`=rym`w=;wo%^8Ce&083>=904*5fR!|f{TV&a!*_Ioc?LjMo&is!6xuPF!qOF4P&E7=3=}jc_e%d?^;TySQOwMrYh?)Sz%Wz$PWT3I$7E+I8w_QGhyFCLQ8mqvU0E$_;8l|SjbK0!RCMTY<i?zEMDT7<)os9R2%w%-R!pfcV_xQ2Nui)X*Ad|y+IoS0N&8<Aty=QO`XJE2{&9+Fv=Xmp*du(c>-D-Dd_S(blmb;-k*{?z=k1sx;Hini@2s7ZSZ04!tbc|CZ`=oqz~q^wgWOI26tguI@o|$_u3{za@$Mq~deDhDJP{J<2N2l3emd>;#z8OT?b3lHrym^T)q8U~>kt>G%1OpD+K8I|6DC(>2}Io|(JeyG>uR|kEFK<4)BKd}Rv_=KF2a}%0E6L>wY^O%KHkD8PQ?SP4V794Cy!OIW}F$S&PrD(QxJ>L{H9F}$fw1R5Ol(Eul8|n7P#2<=CVc8xZ5;7$iJ+0O>^Y*X1e{UJ|8vY2a29yY^Wvi<#m{p;PXR4zknmxmtu>PL71XJ3X(p-AhI)P!hO2yNL+~&*Y!z$*BBg;z~mERyONuxeis6hIqvrEL<ed=+C?ly&0CYJS1mJtcC;cx@K~xt!PF6&`XBfF0)$B^tCPehhrw6tO9?w^L8$53&|vj!S4fK<l*CQQVV8+7F#88i8oA5MgVw5dCBWdPs76mc^q8If^vwjM`5*&6I~rpYby?#jQ2X|=wVrz`v>Isz8GJhVz!hy!NraB<X#hr#+-Bx>av=Kqc4jQ8=$v;oy`tT{5kYY77kn2?CzrknlA8qv>bk1(^=rCQyNA_eSDry6)f6SyKgwo#LT#kShlu~a*UP!hl($Zku1JjFF6y=Ai!aGCM!sb&8vV3Oi}`Q7DMW4nj##RH&uvI1J^KxynqbP3{e2kr@IXN)URXJPVoEa@{<JDuE(b~#9plZwUwbLWO0Nq3iV^^&1C}<rKT--|97qYu77q=me4q*bkL`olHIPx<G|@}r4gW|UUZGMY(W#dp@WWa5#O9p@it$Ld>kX*4CWPUCV%67HjkNjqL~GMl8M7T<YbS*EFtuURG723AtqT-iL)eZ-D3+GM(7%%!Bfz~%+gH#`MqOKv8hZ?gsWSVV4>mP^A>ZOlj%^T6@b8_gF?$<uKScXBcv)TdS4N37O5j-FBvg|G1j&NCHMSo%GzPxR9hL|T!Kt9OdYU658eL8GRsl|bb2;61sAkvX$UR$u!(Q@4VKlJ@PhZUA>Mf5VSqnVx9<~p>O%$xCYE4B6As&22C!b`sED6w64sY1}V}Y=4@8l)Sak|1D*>cP@^$Y%YsQE-+wb?}%%xC)nU8fDS7`(cGY`1RT3w#1t$~irgbG@JcZmw|dwT4VJlPcKb2ssTi=ckjexk`PWdR#?y&25o27HWhQ9z0w5uus(AS=<u!oo%n~w@E*tOYf}+A|~{WA9h|0fH8B#iMF*(fR0KrVbb2+<60_6z`!Jd-l0dEU0wH+bF+RN{8j4OD#{w#34yc%2>8cAy*XZRyppF4?hZ=Y81G+m*pcGqRJiUv#}^{hi{~ncO0Kul6ILcB4JVq!b?=8dfPjn;ucyWLW+^HzRUZttDf~`1ynZt5Cdu3c&PZxeOqm|IGz)!Vrk!&4qx56-d5h-71DaN*E?bP}#>cNT)(-Yt))^5EF^&aUcES#%<*9fD*xg*hX#f+=h9j61xMGH5x*JaHk~Vi<zL;sc;rRY_GsHDGxvuHqy2UY%G%apTaK#kb6H`jEfs*-UeisRWgpBk`1U3dLa|*~RQyn?#c?O9Fa%^$*+~uhdMe&skTjbt!+V)X}K?Oqe`HxfH!6C;e(jtnKh$+G^Pk&Zn#~{bJOQ5za3{&=VliJ25<Dx!*q{fb2d4tQRj>53?4E1ra-N&B#K;W(dai7?l<6LDIG8@#0kAbcrd$JLNfID_>nGFnFcY?2YzOA%DrH5<^M&}j?FK8)_)8Je-045YcsK?L>mAnB32~{a7Chq&QA<4yNIyFmp+!yPc63Iz_7Zc6|*!@nOz)ERzXEq(x=D9?)YJ25L2h}3fkE8MLF!%jBK9jLG$6taOkUq>6eT;K;^!fKT@x~3h58LJ-q?G5HB_lOgI4B_jZnCf_{Tw_Amk>R6&#;5KVC#H*C(19i!D*52_BVmS^7ox<Uva7}ry{XoUnW{z=v$)@pwY3Mq>i8jLgh@fJ&}QBn=}T4Rvfx2cS?@0p&uA;8$*P~54?mR{9Q~d$LP3}Y`LB<c{`<pu+@cZ=?bAtdh~`oV(^1$7A|PF&l1dpkna-=gdwPeX3WHMFbMgp?wr;>M8H_uHid5{-2MpiLwTbWa1Sc(>3MHBK(tcZ;!AVc!;2Yc;}E4lW(n*-xhXJOiAv1NEr6|&hAfyC47^%&ThpTY;RY|qgL!Z5;;75U{hrweQ5fMww~puwe57|}={CafVDtAAz1TjAT{wWX8{je?7yEf~MNc;Ftk2BulZ<B&JD7sgM6@v%YMf3tBpwrJKT^?RD;U$5w7&PZoe;j70YXr(*Zk924R}gSV+W&{Y3P9O&H(`sP-4?7!EN2sOTHWE_fYH#*+okW8eAdJ-FT6K*@Kg?O?a?{kc-C(*`6W^ZEd~p&(H~~OW5@oBDoNZ#N_TU-Ax2PvRhVWkTl8p#*Ecx;nxA19E}oB;MrDsEbcYg8cJs}HshA9D42w-nDg717ZoXD_}hW?2I7f3ZmIays&l0ZB2HytZxFhwKEf5T6)=&3-?mRCIh*W^>%9C3ySs(2iRhE2ExDaSV6?LotE6grB{y*PXrV7;Ye>$u{9G4gZ8;!;ooD4Ybggk(6)34hBOy#?tL6sJMqn3-{Ia>trg1tiygvxWGjeVRJz~7NQ5P#8iN|4?CJ7x~M`xR&S`_f_Ot`bem7S@q?+*h-ugps}ARjQYoVe^NqME{a&-{v>;({utWpv8!&M2BoV`8O*Bi$7>RnwBXoxxo2L|Uh@LSa#Rt-8nluq1y3{ej>+1B7Jh-QG=3Av`R$e0HS~it;6}gJ_j^hIDNR)G~x$mh01Y^z+gE*Y;~2sZ7)ct)8{%YvV9I>GM}DxWRKs`AoK!33dci6P|Z#We-S~1FT_<pI!mA3(kKWGaK3t{-xP?$t(vl4X7bDO0P8-2Q_NZ;7H*|jG^dobrDnyqk^zpFvp-5iIEeAT2NJI;czA>0LWr?`FjI~qQXPxq#L3Iobn?tP6_?u=9lGl;6^kvUX%@qhx)_WB?aa%c_Naf<RmE5h~j^k72(~Ko*Gjb321-G4>4=oblsTOATq`^h>hB28A@NL-ocw%ZHFX96e*CF)Y5hbfnp=eiuDkzG1{aSn+O58`^2i3RIG-9t+6RS>&z+b6{6*<SVcuNH@ui10s}>E!#{-F6uSwZTZv+WFmMkgg9dX>+q(N<Y@tf!Y#Hqe4zs9Si4sFYQLk2Xr=u=7s8@Uw(>mD)TzK;~dDz5`1DAeV)}K*~^fztAp!LBAi5et_7?dL*%GniQ19dfa?XJSU_V5%dDCgQ>0+^wg05gwZN5lSSuN4`6$hvR<^{Lj~Fxz=#q%ubZrA&IAX=jA~{;;YQ!RNlLyU~9B1Fxl63Z&Ju$lznR>!Gv+`nH0oIIT|CKstHA`#RyJ(thIv5SCDaHFSQ}z~oPkk#5i$5S_I42scI#PE?5);ATh;ob5?K+%oJ)l9Es$=2I(t5%7>%cx&TwHWnM`GsN-rp~R{U-Oy|Gr_HGmUsL<7-yPPD5Rs?d@|A2)Hbq-<KwZWYT7PhcT9H7s83SK_-<AdO(`8HR|K`bpvCL&-1Jruxnc5T{p0Qlh;SnKiJ||GK(Ty?x6t1bZwu~0P_4WecU#iNn9yPrUh-xWZD0|o-L5RJV-T2qF@dorsC5u+~oT*?fMSHB=uIhByr>)s^++1JXV6{imgj8v%c~28%^ByCbatvx{{VIB|q5uLADzMNMPL;3$7jNKbJ`DqC3kQA)aMg>K)+3TB`sTew;<l;(oqo@&KrpMA6k>0IZJA{i+@Sa4CjcccpwzG3_3vv*ALQJQ(+c}K2mss=`vL1E5^#Z!qF94>FNd+K2JNsO7!%K@S)VQ}t~s)cg*F9+?7puyA;_2a8bEZML$bRX&e~J#92Br~7P@+B!{Ik)PHs9E1r9=}^+lNTp+GnG%o)ZD)cfl{4UnPKe2OoP1%eQNiJ#^%NVWGq&2L(cAdPYQndbLpG-P_+ff$$o2dT$(pGOd85l_m*uv(7_hmwc&gz26l_<Gh9XH>Br;#7mNs)QT{kxB&?@A#AI%7+GMLbz+DXD#ojN)%MFoZfB707{HJ>sa<Pg9|wX)rus^tQoZK=O@DytTm1%9_d@`(nxK1zPG$@#&#O<vJ0zQAa9(y0EAE5_Rh@8ONzXv=|*YNe0+2!>6}eUvHA>%hKkFMkRU$O@u>L{kJ<#tA)-OFp#hrQfX+ZI8D~jb7yMz@l6tw~zw=zCD^)t)+w7?TR)(7%4Zlq|NQBX-aA{V@iS0&#2I?3yVw`j-m5>WlJ}CzbZ|s;-Da>*cM5hB=W_daV-S7{vfVNcjFeyUOB?JP;@L*}w04KxdeP;wz$@K+__PVAgx3O)mPlm9MRv>5Nv~OlWA){Hi5JWdmCWn!}BdI5qs@+Pq08+eWo;7Ye$1r5g=zWKSPGGXG?hwi2xQM4*V5>a8<@KQx=~`?@)?68}g=DDjc>+uMoI$!O`St9AU?)>5%%rg5F%_s~=bpn95jZ8tT1+OsbQOH$TJ!P*{dYEuiEiBYhgZyc@kxeK#$+gt$<wby$skY7p~QE{KJ2&B$28<kCt3}w4K}TUtiH?An0(<Cm>JL&biljBbcP!rR?{A^46|{~*@3#X#aE-fjd15NOFrbJZG85PzDzs+m7coy)k2sSU-dYX4WQ<gF>rvxMGKUK7+~q=!)0bc!f`RF$|y8bwJn##X^aZr0q(+9*gU;I_n(>ov*=|2R^I*thGpev(76YECW@7QI!70)XTUpDzf7yyx{^&faFvl+6>u=Q<)Kg8!%e9e(!Y0`)rjNo&NWI)seDVG2}VexD5C#(*~%E1gsf-m!OB#?j@leynj(e|l-*PJOFh!C_67wHrrZQChB#}=Rj&NIA|<jl8%ENb9|T5m2Fn%!CA{=EEl0^B1~A(7!5dI)lqPqQ{bw94B;+~^a-Sd`$|`PQY@+4AX@I_KLt<3z%gsDk(K@G+s(#;vRK-_(6#$Gk(~!(Mg?S^1QGjC|Q<+?S3OQnLs4glo<_l@SgZZ+w2pVZ8rH0|>9%il8zGe0bn9CerWPG_WFb+y}ADl!a4qPdU&0+r~_Z@vQIFiw6`jO$nT@4h`yM&$QY8=c39v<-sZr98`p8A&H{$vSRF3IO2-XWT1>i4(!=W>||GLNgM4^@D9DY_l?Q?*9Gsb6e*K-7{Wo6^CONpY@7)Lvz$FEZSgH1%~_Y+vgSjM{d(Tj<|C28STcXOL7ssZF#bT(p(5?R|@$ru8XbciC*@%j84N5T|}@IE9Y=kvQmi$Y%WTRq4aZ>a3wu-+I;fl36zIpW^VE7t7iA1SRPO+Jp==WP)z=4Y|bo3LOTBHy+$xYTjd5C11x@Ym?+*R>ye+jAPnUo`%n2rCIe`+cf<g$q9Lf`(G9ii6J?~+#@JKb!oaG!?<LxF88H}-ogu7DO*q{ehg};=#XNysNlFE;-X~%Px&u}g%Y$mwil2i;ZMjt8sBPyDOx5YfI^D?0L$5Y9#>(Tz>g^a**fo&T_Y%2G(_gA6BQQ8AW()?IvvD-Cg3IAZ_|s}7sEIXDQQf_7m0ymB<jL7l~77`-HGKFIi+}1g{q6G2<nguBnzUvqYSd+!IDVJvjq6GyxHzCbI}chIh4`PFHu`S3UNjI=-RRpFBS=0%Ka5kFSGQw0=JH!N{djcSf-7VH9l<!md57LB1Klg%I~Rm79Je}*+b8|JE|<@4ckw!=BIi(fNKv{el=s(JI0Cm_@fZeD&rC9A}Acz7f%OgoR9L@rjD&=rbQ_hBkV_E9DsIIp479~C&GUNLy*s0jaOydkZ`w^=tHi+4k*fAJVI3b*j7>r5E;S&(7_l>@zM^b^lgIX?h$t{eBDk`k{^zepa!+WNOEwgVN(9&5e-aLSjdodN{C_Z-h*Jy+pY57=dc6q9H9N3YuXD)Dq!(7<_;miV9R)?$)P2HZ4u6xb){&Z0Q-Yu`k?+$ra0<y+wqlq5Vl7Mjp}c!Lx_C!FKFjkYox$14C6ejH&~49J>HJUNl#R^U}{V6lRKqeR5-wqaO<yg#SvP+37!4E#w;$b-;V${;X(V#?D64HaJ>tRUjwI?<F-(|D+9rp+b#|2b$zZ--4h=%E=ILZJ_w)t9)J4{g1X|hTd<_)Hhy*^ejZ{Eb#(LVbMWEfm^4Od+ju7V?hL-}z0eze`Ozs9^h2qhT6EP;!qI#!_VmuW?QJgI+cPf{4IspZbVOgsTr3g#o(iSQsjp(<`4?(&-3koq<9pK*wG~;oZ0s=VM;rl4W-}j79A4$I1mUT~9^hpKZ>^bgb&_fGc$T1g6<~E2e5Qs5eji|PCqJJ<Q=t~Tp|@8={Bj>_TJ+X5^w#cjyW0&H%Sd<R*mNQ2j{+U{jyxJIRtZzCX@J|nhaiCx2j`FNMzsv5pyU<MF;#6`O=+E)a@*#-Ee}u4Id0&+YXY{1RF4}l5+{JqL?Y~Y7y7MyI2SAkaF@0(-&DiSThjR<9E*pQShpT%$wrnwcmZnx)Zz5c=+EG&YdrF?`n<3V@9UZyBVYtqVMn?{1WL*7>g&bdr+2?c!x9|&O*@Ak%CZN9O-gA}myVnFowJTup36am(eSlBMlIj*+ziW&TRsF-apx*luH!VZ0HZ|QAp?P#zC%Mf0~f{1D4{E%S)j5XCnbgZu1BSoGCv5JbcbMa+~-znjwAYjbL(|rM+JNdehj39(klfqvs}ourPEG;YE**mHJ$N4Ff7g(>av0Y#TP%I8Nzm1h-SyBwH~snOzz9>xT&*N&Xg_nge@xrEDLt89B=B{s}?oE?rZGP8!pb1suZtGm1n{sGc?DQexZ*BxsxQgob9?VpgP%~2{ZZ>BYaXkw*e9wIbb_rG}`pdjHnmzy+GZLTV>qqm*|5vzvY>tBAdL@mtwWF1}l~+wIyOJt7>bLBQH^6mGa>e$D|FGpGIbr&auAghZ~%&1+{oV;Q@k$;k6}yiqBIslo|5kK#o&U9!EzqepMyi?F<~vOX{4_2MpKZ_F$c9YgijB!N=#%cEn8yKHVW=%?`aPsOw=bmjS+M)`S+#v*&N8>brW8X$P59-)KTf&0^5>%!%iRr`=I%024do;uOSgz^9&Jy|yQ+0QY_$e$Iw>=qnF5ya;rnPe4U1oz=2(!e6FJB0=*}4BtbowBy-4FSVxr<rQvQv9caqw+k6k)|s@3S3YEE)lYLFSIb-{)}A-)SWo~`s}L~$zcQ75b^ngL)%ery(9&z&Om2`RO3Ipd*Me=U@wWBZA~6=E&INA^;7iB_a*&`{PHuOoPXfZRimUZR^=qoDs>9Z5;nOx00)W%zN|Vv?iAjICUeOyKew!MYJ47u9f>L41)Xi01lm;|U+q!w4;`YlxAx8)WkMBLzchQ75rcw6{HA8%$aG^4L&IC%inv&FiZfG=ux;@(^fB3jW@8(aV$dj4LC0c6{>#BY=t(Rij(g3CrHoD;>T%?R_IJ04-ERPK~3@L7Yf$)_64^PX?Mbl&q`lOI?SzmR9m_c5C=ABCK80jc;X{Gzq9{OQVnpMVxR<1;vPSNEJU!W^SnppPFp}_k^X&rQVG~@sDtll%z3BshbR|QY;0Rz*x)^celWfVA|>GTkqU_GQ+<!hLFr`S+st6XqC$!TR!vrsoKW84yBNO7bQ@X8Ln1yN62O99WOYOO!|k=Wnv5v&k1igAttoCRz+WBrAHYIFz%lHxthrxj)UAwBH4{6pfSk#<3?4l0jp>rduzCo!hK?FfhieQPA@KTi}>9KN{vFhV~>z+M#!{J>F3eL&+ZeRYT2)7SY7Racr4F;7f3YpPFanQ8i9eGA0@NPB$kPyeuwKm}@a!iqKP4a}X0ny-`Lhw_H%X`_()VCrgNtP!dM;xF0ZLIXYs3!Z2)CN+MmNB5m><5W974CI5XbRGk?Mqn6#3t$0f4xjsQ$Olk{Ip)^_DOY@Z;05epfoz)`{>Babr1Rz0E8pITzKQHBax`Ovr+H5_G7R2xEjMx~MQa%xeNeo~dq--^3jSBBE)}XqN7()$&F7$}hZ3wBD)rnn@2)dFNsoMUrB((*jbF|_Z8YyFTT%}_-eWt735uv5n@cf=aN(QA@n%_|qCuZ&6PU?X4gt1J?#aTASyFnBgd+k8sUDd!tk7m=CW4?;vHSXsCZ7s`t=i!>%=)wbkI4hUr%vcR)j<WIG)FpYftAX}_2GPc7r*shO=W;59}nsNGT=wtBN#g_qk%GFKm};u8AFuI!Lqq1K0P%9bw0Q(<DpESA)a8PokaKyxJO|Y0q|AgV!rr&JG|21g>0m{iF6!7C1_oWy!HgpE=WA`{Lbc=cXMJUYX<%irs~bNS$8q>FS7ct#qkJ&d7>&JmwTd?0c|uPf?9mk5JEDFSIv^Bi&DMBXi;te`BVU1)W$M;5?qEV#HL#HZ4)`(S*+M+8B$_rhktc15NqLL%y;M+DqvNytaLRIL25GxHAkomn<>dmgwX6+!ffO8uBqTAN>uulPco=ji%g(^sgU@Mzcrf-o)k0NcZw)T^!5Qv>D2eEWp~4cYR>cpr_DGERVw3HVtMPgH{~+N|0aSy@CmEoMjZ|=VVn$?r#MC}f89>T+%_+)LwYh|kA|$?BvzYno3Mf{J^RJC3Pwsb$ONc}ezoRp)Cr=<8kR}fkfte|ST+%Xgvm~Ehcm-LO#NsA(!7e3eB~nOCruG(g(0>B0Ux%C+l1P<AhHzrxt?#@3s6C45ZCmT-j8}-MlSS%@svH;w+PH9MsUgQkV%sJRyw%E*ss1b{9N@CXs`4<!@@w$+l+YIp9aByXYCXN^RPMRz}{?dq8B5-r>717P!d06lyb2&2%xMbF&?VPMpg#j(#NTc*idXdBksRJ7v{`FEk+DKOh3*BdZ!vhSS&gDhM%k!nQ;*lFCce{|5AHgVMpZyxGH7c2#4Qpg*Qkxv00r;Dr_U2Ox|^IqnIzok+~uVPM<(}7iZ+ha@ch#T*<)qW2mj%VaJpYjjG@_IMC;3EPxxlQ(RjMwcHiVC&nF%W&IUEx+y|nN#_=93YCJcP)SJ934FrV%P9-yz70u^engn~PNzf`9C|+J84L7jFVSO)cO$Z)(*&zOq(yKAjelfOk$x)t#?Uh4j~TtXs}z0%=DfG#>5w+$i_Xv`txlXW6VmDusW5BcmtTn&kG`NOlkUfd!`Q}s#nM_FFi%~3cTzre3o%IJuDz3e1KrN6?a4}ibTo#j9ZqQnicA^XfcJ~=ui~VqL)WH9tk?c>ymnVVMcGu^)siMmI&4-}<v4Ggz~LZb$eJQO=Rt$|7p)#yiqH$exnYS^x*;H1IPfE2>LG!*Kr9f|V45#l^x)Q%-?W_NK43(H*Z@|sD%@rF;*dcvLLqM=uugi6zyg=t_}M2!X`Z}OF;K+`YzP$~<KAQAs5cguJLOWqgxGd7ygl!u&dnW`3@|MeDLo&mWQBJta1O{Gy>ZJ6kcI?;^WWb9ZimcEgX$y*N=*!0shA4*cw9F-Qasjy#>v$;jvQqIp_^(htDBnAY~ysZ=ydMpfyo!`#}nyvAmvGjH(AHkQx15H5tQp-ik~122BOX&bDv@#1Hq6LL<O0uyJnIB%6K+}nA+V|OY<*zm`xW`<NC)c-x7TzkCFM%BGkIS>}pa8Pj{L~HF-;<7J?dwO!tAZX`)%>OxXFj$#P5!FXV~lA#hOJH+H(pItRtzhr+g37Z^pQRgs^n)q=f~sKY=ed33g=y6XDSaX9p75x6~~6s$54Ki=Xst*wRkX+*eKW`toMkH}g@s^~wstT0Rpf#j@RpY8c}5Dh~H)AT>w@9jP!HK#rAmZY4bda)hE;Q|!Q%`b(0$)94~PhvMVbR*wAX1DLRv|>Wt#9uxFo<uC*#S{J*7qGL;)hC$R;}#994aN)?PVnE{f&KsD)Iwky2MM^B<|M2KAE;54_Tu3a+!$UR){e7@atGA2vuY+RbHx&LM%%DcBVATuIYZv>BctKp#zn*s)9DU_-NsX84bEaLSp0V(70SBsDDHmp*cpQit-0f9gfrSO?=Kn=y-1Hp51)}ix3=YYsOTQ!>;Rri>(;tKbeJ3qsWuyf^G@^>tJsG|w(Y_0p3Iy8+hHOhX$EFQ1gmVN{S;}YjV6guv9L6QjuQMN_5_~5+YU>!ij<(YJ&tqrf0!9a*J?is*He+)^Kp;q#|m8Df?$W$gaW(3=Wp4%ck=^IfAp)+6#^#Oin#y!mWoQzxNNp}FRrVEslcIeuy!SV>j|Y8EC;p=s$Vx<Jx&z~?%|tX9I)9EQ$t}!r`4CEW&uuTFdUu%e(BY<x3z7kHzz_2wCs!u;~`t#lj%mYQotJh#|!|%Jd*UZ6)b=}p}Ud;(K9zVjH5uH!cM^p;#?y%2(r))c%Y&X=iv&XxQ1>dM&@SU4mT4lh2oAn^3V01{pA>}so?kq{X~cuL(7}~%~AF2ke(T>KZNI;Q#CuMosQA(gK0R3AIHWELgtj@fnQw%^x5X_Fx<W5VK3y^_P^%@gpP4PiOud@tDF{C)}AzDlTTW|zkwyg?j3{hI-e}Rx<GnugxIBE0hbUyYUn6f_*)L^l2}bHeYBnUP)x~rMn)Pfs66K00dmPEL{5%V7U?t9`-dBXYR2PIztvJki7)SPDjmA(K8s?)l$60+a|VQi+z=4?&<^11gY+fcJO})?I9`z^QdQ-gGh2J8S#NeT5-@cxdtPA3VZb&EK!IXqTO_dRp|XD}RA-%3`{v2)AVuYure7t8tT&w9{u!Qce&CZt$frz$2<ay;_nAZ(vi#sC;Lua2B0vIKfs1i#+PdW1>!NaCnj<7p)x+hRASDBi^w9XE+H^rI#GVCZ>B&Q85Z(fOeuM0ndeB`v@IB2ONID3R0sy6P?c~Qyj=iKl@15%!x0UI*EQ+-oc;yZapPz>{-_Xg*a{2PXpXinmA1xFR9;}d%R~0Jq^-pTaLD<(grh9VGka(1YN5G|>L>Ve8s>j^%n}8PYius1Z4@*5TGQ#Zy-hgXV67E2;)%u~GTF3%hyj}u|5e9Q|-~0ucy@U33axyENk63Fi!4T+`Fq}N|)HeQM`gV=n8E8}s>&OiOD6jR0RU3HVIc|4V^;&Ooh*GyKc?t~yAsLVOtYPT2;CN#G28%Ys*Mr`{jRSBF;SAHOWa#uQECQV4y5^%3I^7HiJu3=(apR06f-Z!eJ8Ue)V>S8?Hb{kl^dBbH=dm{TAG8bwtvZ<GMQTydsyTXYvhk=(Nvoa>YAr{djZO2~&=jl(Fj!SZOVasdWF}!V_5k5zvGR{$$`A8C>4EZOwKg(*{kN&$AHAZt(}RW1m8%Mh*7l*A5ahCVQKEzg1siXD;$rV-fj+`rV`EqboB;n`gcF8dXx~@hlu9Uhy+`xIWyXDhJVf9Q)1DnL!VqcY*iNWsq9@jZg`Z-JRa$=Dpofxv*o|X|uFGcxHTeOMZ#PR~W@PhSv{|wY*cvOz)K!fM9N-yO-JgNlZ{qH1{?}4RqMY?gcQHD@tXVC(Y2XE$(xXPrWik!(G_SPcmB|RxoR?46?wvfa4M%5``tQy>?)>z^_0=G}B20z7Q6^oFu&ifFTl4XHJnUD&%#u#v6!!ARv`%aRFn`=T<skFbpO5IS5(S;0<n`8l$SQWufM&UKWN}YM%o_<Np0&cpMA~#po-6RDZrI16D!iHsB=L<j5O>Wq{~i-=_3>Iq*q%zSPKEiy(I)m;Eo(%kbvRiF=R1w(?^216YryT~k;7CExQpd?$sNOrf4CP;^0mgK7m=b`I362k+^vn?<IC&;d3?YyNhBJ}AsH~TU-MerqkVte(V8<*22mt+Cx}z1ls=U@mgEt9r-Rb=&iFS~#OGN)LrAZ-1%TN{A1e@M5P-Hc5D`!_Lbh6p^y$GMD*84&MKQ1T3C3308r{vSI`gnJ<`VH1O!c=?z{W1^4QAZ!cbG7nj9EHp9Jh7wLd}w&_`p~7OoK<Jvz{}1j>PsM+z+aEir^6LF<V>vsX6WFHA={=_ZYF{0!|s1m}Mip0?h-;jE%0%-WW6>K!ugqK3XAN0VWQJvfS)QQ!y;AVQ@7;%1-OB5Y2>@EC+sX(LX!BZ8+t$=FmK^Y;_*H;X7?Bx7DTD1lDR!z~k2RsN{-C`#msUI71(D;f>1&91*({;J*_4@&i-YVBK;6e>;C+OwhRKoO;Fh5Ne|c>WM&al}~ANrez2()dO$J8jgTcU;dOXZSc)|PF2uAz`wDrRbuRB1b_4)Y)_1`X!7L?*L%4RIwKsiz-0jt?dzuC;K2|$;8hLC*9RO>1?B#0C12|OOL<5)Jveg>j1f3eulcT-!rhc=FusiIVePikyhc{(OZlBRoc7klzG!TR_6RuulRi`ADxR)-Br%*PH$-7IyWh#G+#wjgKOZfzhObb6h-Q*agEHm9lA~KGZCo=Cy38+=Sl)P-dOe_eRt>Bq8J+~Uypz83npzl#0}l|tk~r*VxQGolkZz-!B5h{<fHw7BOg?U8>EhQNHj`yEw_xTkb&&4`uZ)<0hHR!p;k`mDX$dwJp9Af+crVjLFE7Z#+?B<s{^VrfsTniJzGz<aV1m)+KXtH4a`p5F7D)O@!4>?H@sM}Q{R0@X(uR%-%iAf0!0&q+am!m3IxR5svPKu>6=8Y^-FkweiX~wKkP${9-^`DeAUO3{g{PRDNHX1)f4ArRK0;<l*r$cH-LBn6=TjRnGqq@~<Ak*Ti{+)6rR0A}Q@Q<w+dXbBIZ&gaN|w-Lm2YiWe2Jk$c!#iL3%B(;{33|O%6V8~bq4w3@Y@juU!$oIw|Ao@D;Dd`(wE3*bUf2R$_1Wx7Yq6q^*VZ-jF`bZCqqC+jwQj=lzJ%ySAQYJf^C}erEC7nR}e>w@mGEVP{1v)e_@3o{Da{i-01~Y7Xtx|%iFr(i`KZzSJBChKdUhr0EAp8uxaDxVD`e5X{-RULeq)f`+b>rWS^W0HNG^!DryxT^fT!HAp7888r#X&l4UhLB5rpj*|i+$3in&of4T;@fh>@GLBuuBRC`wOK9~u^luXn-dK4-=@ds>lSQN~NqtguLnet)YhNo$YXEU9C^(V)<YU~>uk@DuLx`qTEJ|JW`)Y&E!l54xAZU;WaXh259rU=xwWK!Vl{WJ8Tj8KO6dco9~_pz0xsxu!_r7w&wtXoE=M1lfa+GJ<RCOjKEY`oJp(Tf~51g%FeRYkCZdxuYs{=UO*MutTg%%@NSl}c+&6ulB+zo@VkW^nkkzWe|{_8_+O#{idXT_;Semk4z{Mnt$Xawvili#DCYU_Rv_rt)Jd@s*5>F2%qTe;cw4JmioK;y91HSH;`jRq#;x+!iKXbBg7OQOX4a#v5YJs0bWK0lJ0-qGy7yzB(5Ut1oT7b4jG9<pJqEyHAN~cy`Evs7L}1OvoaMs2d*i4g)N;=)j12!%I%4R||4z)u6(0G<K;cP)$OP&Hz=NdXtdY?^(dSU8Eb3z`U<Xk}>VrvjC@VcPx}{2wNfifTR60ACQ`?_6HdP+US5VW@f#r$qX2U?QzB8As?2zHQ|{?nFOzaDMZq<xCruM-*A?_n&~#;0dM<N@zrv(N5YIPaO&yj85=3VN$f8*YBhtxp2EIg{^%HzN^UBSlK?L85bPU!ceN=BfT=tklGq471+CVf&)?8vQ-b<8NP<vZXc9QL`>yNKh8WsFiEq3xDYTostt--<+db2OYuDRSn>!~)W8`{I!aF(mDJg@S1<Y!exddLkNOuixA1q~W7vbhIaNvTM@{zLIYdvfQCY6TD657=^AY~c5-ope_=LIv@C|0p9{=wXiFAPH!VP(9M<htIqyo12Rof|+xWU^;+(g#sEc!0b&7Own6dBI2~Y5AE9qS;%p=A9Mb-aT&;;n}2G<$d5*rjr{4gsRG#WrWygP7P{qR80Y}r!}D+Fg8W@7idn(Cxp!x(xUe>{Dp?b-9)?8Z1?vD{(3hUUHHFHYq=u<nK?b}78yi~gjH(o@hrXp`6+%^qxMMo#=B$gsEVN0TrU5TsaO%ZD?B4v3C4`_fq^zoYq>=+E}=HH#7rxnyJ`WW7s5#vEBs)I;cizyR-cc0wCy6gkJ5`$emhT-Bcd3r9(su@0xS&x&lP%A8Me;Pm@=AtsLon_n9d9^e2Q{NPp85-Xz`?m*kMd3M2`ywJ|K-!lve$;In>Kp1s^qD@3?XNz0Q~^IFELSZ=&T*Al>#ATM0TpSN;0c{*Ox0R)?{cH{Wbu-5#4-A;I_4kR?NuqQYMe6%WdC!85;wwMGh03jSnX75bS?5ep0bPrXV=8kiSwV!Owkjo%^Ym=F8P9!|f-!DY%fi6!KF49b+cmP57@2!1eW3ss;<Dt-?U`s7&T7~f?;%Bu8(NU?_UWkeluR<gi6<GJwAHjWE2l*M^p+VdAspRc4h-)O#OkhtLVNZQh@c6v0eE*G$I*l30sF@K+mCWLlcv3;VtLz@lZUeU{IYCe>@mmYSwjdlj8$2(g+d3F{@=he*Uh)oGZCNtvWP+)?JCvldEZMCn_Kv==hS=RmcQrh;E)F3Yg5hUy5%=q0wLEoo|znpSw-`Cx=$E;WG7a;<en1tf`Iao;sX1D^O4jo6X)!mOG9HvEnI~(vg9d&xuu0~6FO~nNAo$cLfQH%hu%H!W#0`t+yg6UlSb!=mu@-{B|$_J#fxCw%e7Hr`FgErF=K><>e_`GjB{4zPmHR)&zUOS^o7JgZPJ+~-Q2~tO;N}Gm0v_}+~661n`UpGnG;VP~fpbe^5z4w(Ip%bOnNi{n&7|WCs<NHCmfQRpOq!I{ch?w5ygCFB?yV)ODV@H?{{u_dPT`&N+g=Do|w%-&u7XN6MeQvXPN~qiLT+D0H0uWSpqUdv6V@iS40P;_B7Dd4u6>(KP*g##(D){b8rFm{MXEqAVhKbs8;_y{Gw0B>fm@uhqcICj3ga06!Et+L1wct>n!<?lbwFlk1nAXT6;VG9HvrU}EssImay&%t{+$>y{1Lt-rBIb;+U^afI1_k!Xho+`t!Etq6*6`3QoU$GIOzyyp64N=KtX1&=B=Q1k|90V53LX3^z^^s8CtRP7`<Eur+K|}vpQ@Q4c1H2=^mGi=B!?<CYjthgTFy0@k{IOisObr~HywJmjgxkN`PCeldx%T;`sMADFrHcDWBOFD1+>?rLcliFK8*w;AU|vU{3BIl+S-P+Jd~A{+|h5OMTbnkAZ&6=XD1Ot$7Uz(u#B0VMq$HEz~COwK%_Gi_O2`i#m_7r{9WX%8OHKTbPlZ;1}oh4x+R`Sifbf^826@V+pog0|55JGt2IibET5fj3fv$eR+rWcHPUnLa-&7hZONmt9=Acc!;t$Hj1K_l`%hmQ)_^vvZOSo0VY4hYQl_X_bZ0TT#P-9)jTpY(Y}HBCmO|WVG-$5*4<ze}49m@W3*Ub7S+ORHFb<x4$DVCK^fd*_R+5fSONbi@YC&tj^eC-_01Rfxr0|TYEf-N9AaNLfQuZ$~zW<O}Z-Sxz9>SM-3|HcX8&<lo50o3=um9z1&GhCeWK9mH@3{2-TN}RqN-DjM?eQBftinR7IeqBf-|nCh^)AejdBHF#v>yYyj7>l~0IN7TsjsT4s`{#m0QPx_q5vQPNJf9FOe8}C(NIK{WDSkCwaw)z&CJZql>L`TLaTXT`Tzg-hY%P94g|#m)*!7GAg&nOWqt)=U;Of9(~)sHRY$r;eYusyQ?2FQ@4HIAJ?{N$%R~<&W3nhr!Ho@6OSiG1Z+VP9mej=7Z){sDiLmtU<A?gR(^;Rqane_QR;-n0q0!(%XR$sW?|E<QW2#>9%f#r|ywP|d4jZkyo5oOwitqcc^^U&Lz9}o4Bqm=T_VScKBVuNKZ1G>CA+ZW^Q60Afg|K~CJ|Na1k}wQ|Pz5wX1n=@X*NF<x#OhG0!$SlT(8YyCvJCWCV7MofaiB~^1-rt47$ED&fEq?b6cLvzjCAUtrK>t7M3zKC<vbSdZeqh)k*!#~yvQ({_&(jm?AwMQ6c9Bq3YV1Y@-WS2SbE$woOclWB0)$ZT#A|#s#FXn0tiMJw1L3|)Uo?`eL6{8pO<#oE&v$`+T4=<;}*ATiCNu3iNw5Jk?=5S8XJ=b4=e%!0;-TAXcRgC1PG`?B!Y?S<=TncuC62!gAPUq0b-lW*F*=gl#?ORL`XlFbu{qG3-6VMxL})BBdt}OZFtTb-Yu%aq-#qR^H|$QCRC~<>dA&|zG%s{l|psv^3<t%R3ObFDx+{bomIT>LW8k7=R<CjsE#hSHHIwO-kbjBK3vET_(7ssVc`O%{9yRO?t@`qU|=MDiBpazS6BIVYLot2bv7GLCMxeH#PPoi77T)OfP(`BU0@)=U;@VjA|xqgP<%9NGs0w49w9tNO!T^O^e8$;oPz;HU@T=v<H5{%76|Ht`A{4l$$>m6!#NPi0>LL^;geyZP6Y_m0g^Z%=);EykOXEJMr0%d7+gq<5RpJ+Ag^A92@RkOjtH3Va)AJWhC-l0q@yEYFO(XPaAA&^4HX&~&<N<`!_rc2#B>(kt^6m1#6m(eFd;IUH==q4fJmT`u^0-WlBA=65uDe1=!<^Z?&_zPzlgU`-IqPzN?gAFdG3g79rj-@F8$-v^xO4ct!vJk{_MU|F%vJ<o0m4@-{E(<FU-ef&s)3v7eAjn<JvXM#ZJ}bcXjOirTwcDHL=&B^7CrUbjRyY_g}|sZoc-^#Y-LY5FI%WSO4N&MtomP#J{}DOV{SqmFnq-jCknYugJKzIgfYkN`B9k?P$2r6MgqmzyDbsvy(BoPcK>jl|8YMJ@M`i{nQZ|lhN05Z|dTZphE<h2P7g1Mc3rjcM_H+a<x@&bt4}nA>y8g0R%C?PzeGI>o9DxV%dEyy6!FQj){&47mtmO2Q)Z*pjb2}14#VjDOx%GbO@5L^l{;V2$K#8MVD$El|V=`a6oksbioxLWPwA&fCdvBJaBMfz*31Q(M4H!AQAPQ<zm@gzZef_u<#&dB&Dy#78Vr5KqL(S3D7YifKiYpaGfvC&9AFKinQ#`*+bi7=Y_fBObiTP*Udc3q<)#4#bG&y<m&6#Fu0g_5J4aUAwt0bOQb?!!Z0*1ghBN#L`agFD!vhpil}%w%_uE+!DQ^i+;qkWRXtez;%Z4wYjhk>Z(>78lx}y=@-a^n<?)>Pgq`GZG9(Z#j4cQkvJ8p4i^FgMKm>>Z1X-B!6leC0RQ<xsyBGW9LZN81CLVoT9HaZ2EY3?>IO=^~l$>bf7Pag?gNxN!u@)f<D<Tr@-~J3GNk@8|RHF3zvqVm@U1)0lPOiSE)7GKqO~->7tgu|Qhbj{hZPj-5T4Z=8j4UwmNs;i6B0-cbCpLEc$6wv3ly1JI8cB3+OGiwly1G6s%QTv-^8O|(J(I7($p`^|Zez&Q$u6qmBv&IvElSZyj^~AC(`ZT(ZL&cpC6a{77*3(4C~AOm`YKtW22!I4Eg9{rT17pF0Z6$EDJmQd<vVqhZN9K-I4o@|RvAea60J5ztP_9AR@}1DW`#$Li2S3SP@;)tG5h0RzA3$;pJYT~OT-*~>ZR9Z-*xiu9YvFkbd^t@rjy}F>{l*3rt3MpX`iSW-`~1wuBp*?(aB&vfASgs9>;W7M(*_t!`RZ>d;SlRU7aJsJpPoW_sVyEn1qDDXrx5jNAJmi4(h1DSbR6hd09qMYDBtzMfY`;zrA}A)f-SAIJj6QP#hHCU_xZENSGi&f@K250R;&TA`%)zXh50Zf&n6t$Wp;U1B!%*00<B!4=e*j5~2Yn95k3fzyk*oB9Vg%5epR@P>>K=phOKKNI<|saS&A^10og*R)GZ%96XQ!0m8%pN~8dbf<TD`FcC!@Oo&7g3xx*_^jB%O@^5!!R>P>N_G*(^oNv2);nwHeZ#2&BvR%)dZ(X-pDbiw2y^r2G_(Zmmp%4n8KdbNdEb+SA8*}rcuORYsn5-o4I>+<07c-Sx!bK1uAX`rPJp*BV5Okm?SLNLk$JO7<SmU|F<|#BJk0J!3bhTM6nK0N5-(xG1l6Fx1XpNlM-C>f>&i|a#D$>P>6!k^E)nuUMb*FdB8&Pld8VA%1yJ^%D%jESYe6H!=@f&hN8c#wZJ(f&+L!jeQ8Jfk&tnjc9@X(wSG2_R0F)D?Z9Shm^PPHwiT-8KmPk-h-_Q}cm>&?cdgbzX-E+9zDrE-_F!ea-nO-`k3`>k4Ks>W2yz8&|H`G}ktSth90sW5D)Vd%IR!TpgyfT-Q&iLhT9Ff!<f-R5VnTq;Oe*Gg&>5P84>Olj$LJWrVOn*B604)WO@02$}d5?(*|nWV3#8_ydKc&u~oNnDG@UwP^gWug>xZY>k7Xyw-8<-=r4jU{~)9|7kgL`Xa<XU+GHlTA(4F+XI6-<@3Ufk^U;<f?l{mr1nzXl7_IBF_4n-Y{d%U!t=`=RQLQ^Jo+uk0vq2pL$%<sB<1nvB6zIS6}ySIqUWy#rzd{TY1OHmnbPtVg2RE4e!#J{kRh;p01`7#!lN^(XzBY{>(kccJD|}d9#t$KSd`;IYtSQ10t3vV!(vG-E%*SpW8%@=ac#_jpo+X-*C}CI;HE~9)cMa)7x0}cvr2`#0frYgzL=FEnJzgm>EgNVWnJfCFa`1&Bt&=V2)wrP0rpD9}*4-1mcsc@M`=e!dR2Bbn!BxR4R;0kD`%MlJhw~dOLPr06-iGcD^pi>$z7bZOCi!eAo{sOu=-ONb!VN<=n%O+S!PB>Wde)x{fLnCsmW~LvTD956*@uMJxGe`E)yJ@jMxs(t411@L-wr8{J=0msC(Ez1xrV8uN2u;*;&sUNk@4^C81Xp-ea*o%4<GHye+8#21y%((&N+;AuWiN;HzQ>l~y=w$#Es9*+!*3W<kqMxt=u_{eySFqu7|FF#LnrQ2k7k0;O4)JI{y@^Eo#h{Hhx_AxSN|E`9xjmL%Q_t}FZan4G`rO2O`ng0LWv#KdIKOuWp5h8ET`<|Ej!h0}pA$l@9nYU-VI&-b@D@>(4M#-9Kk9NrS8;OpS_U^DfZN*utebz0^`;|%N8U%oJskyulqUU66IUZW39s5h(MSU{tBu>&ZZQ41<Q5z4o{^ofbt0T8I=5=)Cqq^;3T12Is1U*UeY`}`gA_QX~6dw*nKq2X>+|7y$y>RuT>$>t=+;%of#zcRtm0PK^>!UBG<WA-v&0aDtCQkIA5E#DX39nXLOq+b)-js9(0`lyh10v~1)nayh)$0}W^)~FD@l^JP#Lk?x&;FYrCSJ&#wlevOT9jWR)WCAIt9$yr@`Bl@9#y?=V``>uI+dE}4JNadOkK=~r)HjCr<xptF%9*g-RErzUowVnz3W`*U9Wvors?C$M<;S`Au=JhnVVHB_t%u#>Kn~%pE`Hy+7)S~x6^eWPYYRhmABm|T46tpwAcEJ`+b?wpJ$oI#$Nnxt}WTPMn%M=5)Inw5H<LjrrSqIg3svv6z1JgyrCbe$4rCiwdS&(_Tuhpr#i^75*YJ$2@;=QZ$E2l$eg-#QQhYTreX}*;FH*;ZTFL^gLA0-Q5{qVY#2BPJ&ywpFt~p8b*Yy-O4nOk(KB9NgIZ7ZDj<wO9uP(of+1NwOZ8wRLM{ZUp>0Xv6_NZDxuHcCu1}gWp(sbED-}{mB$<O8r~=wxZ4?<zCgr7QT`gMQs>QBWckS*vs`IRT<!K?Ys9fF3cs?oC?Lym_Hb5H~P-L3a%bZ{*A6_;t9^PY={oPGn>W`5sj=cV*qm$I6;Lv0^2ee4Icrv+5s(KRR`nr2CA?V}rQU-<LoWf?8V*+SV;e2>JAwrrEAsLh+l(!Nn10#c^3E_l*I3NlF<7hz4kzlM3TV55XbaLmDZdo~P=Z9+1L&rzf(@Hw8Mp(RbO}#U`g`1Uq05T3nmS`sykA6iP)~>JjU?|ABTwS44uJO|{gAb#|-JPI7IKc3Db#EX2&|Z}yuCvWcVzXk`M%xwXV$Aa=bwUz2A8Yr+GUlNgB^(^-Bn_V9`F*L1`yR?ho9p+vuZxbcqlrU8(Qp{Y18q<lS+`+kkxaT!UK@@7)l4G4=!T_JiRV0~M|U6Tu}+BeMi7|T42g=ym<|_P(EXAslVm|57ZQpLlDGF8rkgLLciOImL1K!^05K#*9lGPBw$NQ2`C4zSSGOV+7I({?ezHDs&Gq30U4{KEnX%HAe|}bYlE+71f9`YFInPvens;Wnw^I5i)Mia)R98%yW~FEEw~Xf3xD-B^oY^_S#o?Fzn6*8JW}gS9t3Eq4w3Iv;2ZT@pz+sk=UOAS3<2fOYhB7~q@5A2pOM30=pC1d4Twcoi;AEdB0J(OY5~D<Ny|Z^UZ%*#~Je0uB&sWZ*`;<$)5Q!o*h)}q;^cqqA*I1u+oOeESF*r~ninsRi(ttiDtPO>1@L2oAi06r|eR#Mw@zi?FuS4VNtX_ww!(@_`%AMtRUn}dYbLV54V?InS>SnhF277y`w_$hm6Qp2rf{J{++PVRZWgSa6hXNEh6tHk8P=P}M2OJ7)KpkqyKFvivV|KN~dsJ!?a9iG_%Vs6`7+hr1Mgtg6^J!Kv&u~@vC~T?tKTm!ws>^xV+PX_C$lO4tNpzsc6+h{5`pLT$O`=xjnu^&S@%;EMl69)xA{(}*1hH{?Y}sbLPhCv&he>>nC0%4ymX3#uX~@^m1B<-T<T<DK+$_zIgv#p*l7K0aN|XkJj^xA)E_ji`@YcbEJJF2a*yzc-*5lFd5{iY30T3WWA`c)ykYJ%f1j~g28c>)VPyi(oAz;D*6$%p~36V%dxuwAx6Jmu+rP0_=EBe5J0g*~0<t@L@p~JmWQBfjq%S2<=$5$`gZZ{el?--#sq9bchR^wE$@15;-bbp@orc<kW9!YW0NnW)qBv|26?Vdb-tdZ9lV+NsSsHAj?r8O)72naxs0MkGK7#5RB!~uCUAW|ebtq<hEiPlRG<fA|#9uzSl#0(_{8JQUX00aO40-vS0R!BhIh5}cFkChH$V`o^ZorE{D2gkceg7{FjKH3pGqSB+vOf$iP>tPoa0VW1WN`zv)NFl)}^??5H=~HpS4bmy0I#uKG0AQxz6mq5Epy!#`G=T5-E(w3PU8U@}1wQaR%AlL@;L8c3j=({;Wff!aBA5ZF594LZ#Q|_S>Fd&d^ST}9`vNYdj6+H0s(QjJ>XaQ|Qv~PyKPCp={xX{>Jw9f6ZMjYa5CZw}H=?cEJxr+a!*(v>=hj0Z`vrlck-h{%cBrevLZ^W^&6JX$hbQ(Y0~U+uhS$a!;MTBVm(c_7*T6{}5LZDx&5v#L-)Mx}wIu-WlKRYWVJK~nWtIThh+?D!g-Xs(j?lTwMI^W_4=IS7!*K%=4UJBKF)G=M(nZO!zMfUV0R<A-aqmlzm3&j^F9;&{?Ue{NS(S|?x_F``?Secf0eAhZS{cgcbTKu#<WA_hZ^hmGa1b++)(s{*#r~Bn11k-Nl)hv>%tjwl?ikz3xgZB0$3<YI<*38=qLeSr*p!uv`Ir)9WK#da7Fsx>WFZyq7*1ChFZ4z+;ETu9!vx<0oU*o=6S@g0NX93e(iZzVPRpdoFRh9Se5T{h!l+KFt2E1hB$auw@}hv_i#i+W>eZpgu6%1Hcu0z;Z6&l!ae^QR{0Bn6@YQ&|aGE)DN~xgHH<elHo!3@U*vQsvXvbeDQmf5xpC5zn(nX{t+?-1oZ{(;o40V?!Ke2TZv7(e#YiI-R%_?t=vF)dQIx&|)jP7jsx!rZF)=8~=^<Ij~ns)SBQMWw0{6aYxVLrctPPG=))jj;;We)aIizxuCb42ii#oF9cCb9HuJ*tSE##q(vV47RXXx53YV$nnHg$-UYCx6X>i+jIx3J?K;ba$y|w;G00cj!HSiuud@rU8>{Y82_w$WKCp$7_Q2#2r!$ZIcl$jP}tS-Mx6^B=mfySFy4KTKseZy|{}7wP1i$yzMqYjhOR6-A#xQU~3iW*AEtndX*Xb#L{_Sw2tb8;-MtdEkuV>T?3qOXi2sGm3w+WlK0I<N>rjyqKrN#Wg|br@dbz(C3OvL?t^O|kC%;hfvZlr$@PtufJ?A4j|kHwWkLbhMucJF*6uK`#dIM;#4r$H2JRmt+$Q8GD_DT+t2PL<So{EiWc_37;-~0dT2uhB5O<_;Ov$X3IbB@826z*#93NN8L%sMr8z5iGCfwwp9W5ZdGs43*?>GbDprv11@-1(`8<c^k4_BjgsQ`!sRG~fTJ0{5u&$tb%585eMvTgN*iSZr)zzv9PZMC*LYQtCnp7Akl9}h@tHc+mIsQa+$G)@|G?;l}sFmO0BXI#rFsVrvuMz<M+C(f>5)_*4|Fr9T}?kUGCLd31Cy(XtS62FP;6H`hf_|+=u5~A!4DT1sR{a82h@MB|oe8hBvsskw!J16}aJqE3eY@U#6G>Ji141`C-OMIA~Mz<+o0oezQ@YVM?XI?o)Mpj<x#^!l$;J&TfEq_nk=3Xh=E{U<ojQToSZ?IX3RBu9%yHsE{xzz0sG9Ii?*>h{HxZ^x^Lz=8#tQzbVxO;0lIB`Q`CDi&l*v_Et2H@l_OmuF(p^z9}=lb6z#x6nAVhMtk_re}%-ag40`@2l51Gc*fZ>49?>J8K}=}Nq(;Qr!<m-xGi)O(u*^Kmgmz_-$-s9SrUd(9QQ^#8|iC0r1=!dn-wg@%mD%Ae1RS#J8$f))Y#EZfuPp@m{_U~_jlRiKU^g4d$`5bq>Yx01|+OD>g`Vv-FCtP*H3eaf>#wE<jS2M}ZBONTaA1dBoWypWC=fPAwGf2CFA>an>*$@azUjS+qn&7Pw$O~kvW5U%M<`Y}Jrc6GdC>g#)<<MhN738X@Ph7n%)VyFr*yy6K9C3_;={9>|6K!9`*N^kRyK~bC$S{0h~=v`&D8Sx<31MOS^i?dU9l-t28==>LM%i2VG6DRwae>mL;8jWh}NC~5<(gr9S0!eP6l6nwYRyGB#g2;&*L~iWf%4`?AYx115FX5oJ*^WB0_60bz7R$d+36?u2&_m8tZn@=+LeGw-w}RYe$Nin|x1kF0rCflYA&qpCu(qMzLrlDb9b%M7C=gHLPrWPcZa5A|qh+|wTtJxCDu0QZ{45Y$p-o5f*gu}?BOt&Ru*x*{8iw$BIPo6eY#%i1$WN=MMGw;{o@#vOrAl`_jzhsUP=ym>rj0e*Bg7@^(pYx)PT%cUM`<(E7f!FiRCj-KD(CiwFu1A2URTSFM1Cv;kTC_b#+1bME68+})Fy~T5?=B8&Cw7%D<A%tAh+6rw8Zl$Q@sw<lVqlQsUf5XPp=(OwGJhBzHac$Kx@po;jId1ASWo`9^?B7r~AWx0!xgCdSR_}fGL?NegXJt!{oq|;4UPI>qrRQATBn|7B2=QUReNx*a+{>ivE{w&+a`@Z6U9>MQt#TiUH&S9Qd;WCz|}aokA9DICRO{iTKS(IJIhi+$)ZdUuP3r$gE8Y`?$4=A%D};dMn#<gz>1@tL6}8p!m)jwp0BCQB*NtTL5xF^21Gep!3U!>w)w0TKXmBeg2jmRr&d4<00KD{0bK!6j`Q`PGLXoBa_*>PRLTk`+!dwN0Y@1(?^Mbanj)*a&gvkJZ;I~*v7kA6VLQtJ(Y?2k9hk3eCs!uP7E@~yDJ-S_k1HnOm9^%NQ_48ox7@P>-`geaEO(4I-PV6Mi>|-vuoAB3EA6*r(oS*Wc=#g<P(?>%$)N``spSBb9kF?aa@T_EHjMz4C@i9b>u{nAjU9<6yVRv3<KsgrIqt@gsL86gY7Cz&rzKyH^pOtz6#k4dv60#4^nWLEi6+-({<Gbb<ii+Q9J`0c_8qO(<%}uc>Z#ho+~n<5y~az)M&j&v44rJ;akOC=<PPF0#2M-+Ex*XqX!%59j8;o1VJvQo@ja1bbxhNW8-hl{^}xOR?gY<MDm|gR!uFX)Z26oHQA)^NGtlJK~F%KcwVvr`6RjtsvC(F+~&I_^;4{H!AV~#Y#W3GMV}qr0(3kPdZ4Wz%;0suM)skj4CI3s$15UH8%1jDoD4YDf&$v#V)K<|Uz*3X9UiMoR<W14n7c5E2F};z+Rvk89KKVpS&%)Yk*oS=#ALc(iTmV<=I<P;QyQOqDfev_b4)OrtEZ2qrs|{x=G<Zn6^YL*T4X2)J8^f$j0R$0&E@pkeoM&qa{0W7>Y4B_q?17wF6uT>%9_;k<YpCFknh>7*ErM;p5hCG4MJZ?Jqp(KJ5fAvOTecLoS~vuvs+db2c}h-w=P}6A!r{)&C!$;*HWbzp+i93vK1VJz!tTnHso%ms%R;ka~!1Km_HhhMqFfrRIISU#!tr&&6~?#kfA;JMK_ai7~l(e#r<NHXI83vIhwbM7go(4_6(yPq}vdug1;&+oKntumNba@CtGfS?LI4R?C{PdWSeX+rSoFW1<tXjN^EME&CpPxsAKd-U(OTzu_HZl`s}&5kPiLVsJ?+e&pIMX{-hoOD1!jv`Ak<x2Z&J?IBU7fECg6}9QC(7mqtm0%B0D~l?<&1cX6o$j#-04?v0(m05{LT*%WuxS4SG(1<viha3s}bceaeh5_%uH=s6Mr6nGU8;-%b5>USn6*elSuUyMv;yMX_FrW5~1!4+4E1t6H?Riuud!*z~hQ%odFV3K7m^E9~3ji13W`}-uHf+miL%joj8B!NihrJ<}DS*UEi+$B_68-L3Y&yT*O@@;3H4BVib#w;Ru3P8~2MVdBsc&lEo*r?8sF`nkTH~Wk!^|~)y9Ny9pO&KS=I?oX=_N6SsTRf+<v_*BkGXf5C$`Q&s?}I?;L|T!H629^3g+`MZ^@iMO)hBQFYcTH*f7o{=t0oo-OlXzl4uAzE?(03Z16{f1%vf`iZEH`d5g?Gn1r@-o>V(}U@k8p;e4seew6i)@?5^NYIp-0M;<hEuMaT|rI<&55exrK_@%mg>E!eaJr_!+YD_cXr7<a}G$p+W1jiU4;;J1P(SA;6MoJWO4AI~qW6lf<TbIO_Un(=#goT^ZGoi`mMNr1SV1m5b8aLlVDS+te@sYNP0rv6zAn$Rw=P{g<fuigBg_6YZBzAu*`JM_0htdyqtjppbzT#eXt$bxgyVz2KsQ|euH`HB%K*~h}w&(uA`B1I}Di^Yd{UfmJu8}h*i456xF(D2ho3t180%_r2+RCb${np~ooi{~32g{<S{LB5E2hem_J6!=gU+fgld{Ew6{mN>5ny>S-5W-G`*1ncq~zGh2|X9q<W#QhTOBk}e1wcizb`D^BL+<|*=Q#j~HaKc}+Bd#T6BoWkiO|zJ=Rnfh(q!2tH2&GFeT3XmEGE|Y7rw0aHvsDkv=xc;$F&C&7h?Ew5N|iJh!*}QXB2aE-JR$_@K}shF80-u*jXa^hGr>iepIv-13>B#H(GI5^?2-|A?<3oIPT;>l_=R1a6O)iFhIxAa278RNVXwX)qvFeon=bxdIa78JllKx$$`DPWQKjn|lETn~U_Ep-hL9wTNfH3Am_!_06UeFz;?y`*S7XzHg*0OxNP1QSf(wx-^INr%w5wJgI+i(%L?muNNEJ$&F@_H1^yBD)fw#K57Mi&+ZpU%8U4{@Dr6Y^iL^r<;Jj2-1aE+z^qKon0lBsxql^<K1ETlP^8NSD~xV7GZRrU2>H{t;=oQvS~$|bO|Eo6im112LArIGQAl&nx4fOK-4h&HnWO7)Pz?d}>x_XLWHUx5c%TiP^E3?Tt&sV^1<+G~`@?UDgO<PHOrizz!&|EIdTfFubH3QfDuzSFn2W14t@s`7i-{MZnL-n}vn?9gS=#tjSK+e*e*%U12emU{;u39cmQMP`(6JS)zK27|$ULL2cjp(?06zBY*fvNI?(X{j4N>CbeFL6(t*+D0z+K(7%2@Wb9toxx2Jxsh=y1JpK`rn`(8ZHeNwdf_HsUyLrWI@|=nLml1`U|myS<c|RJ^|u2cQXw0xIhyE^&2*3^3Kx(J=`pPl?YKga>8yOLv|pZ+Agcvs7)h!lsG-kmlqdh4q$Q$1%*9JQvHV~kl^cx#s7Ncig1^{pE)XkrwhZWKb-n%&!8xpi%B5bA+WfwKvsQV4yAIy*J14Qr_jF~N?~XU)H+*@Z&*{xE4!-5|1OY&;#QNKoZ?~m|o_;vHdDhSkRh(GQ^k=oQu+&mURz;DdX{L%13}w=zCN<*Sc)dE3vxAts>Me3;d3reP7$iYQ!4Gf^qz%O(-^-$tDWk1vEC-3zn!E;Usp@_n_Vg~)%V4?vChnJ1O`Wz3=Yf}5NOa_JO4PXibG2Q|{4Fwt<>UkX@xYTVCY360;4$Oqp(~~CgPZ<k9Y@B4rh);}`^p@n_sbHA&@iRqcsK+HDOA|-B=E;QR?R&-Z#VZ_A&{`4gLmFy>uOTH-2hc8O-kky{@klE?}lx;KXa+fT??|6cxO$awt;<`&$24CMAyDS292Zn^P&C(scXR6AVLU}EU`U)0X<qG-xR4D>=v%SPJa4E0~MPL@t<IJ#?tg_6sE2w^3ztsnBPQmU<;y}`Hf8o;95(Cq2b<+{)u+=E>F{Co9wcfYJgMI7qmZf8_^5l3T()^1pq>mAq8ymLXMr<GepLo68NmiA9ms^724WKTII3iLdx@gcmOekPv_jD>_{q}j+A|ql%-SIv%#C+4WzKa8+6%%<bpo&MYwFK;0~x&eBT5nbx!oyM4C;hhqDA(p}`6)`TIDjS7E~FpWCu^r<If{iViCrU#QmE)y@J|=pu}wqw!5-8foT_HkBK69f(RT1HyJMW1veM5sR^lR?t?#hA0I#kq4v|6uXm(XJ};sA8`oLJ*{ju@lqNPE&n?`9tp1=E3r`fr^%A8Trcu=JSRcXYESNHt8}OWJ{P*5WR!8>*|%P6U)Jd=5TlBlGQPd99H4pEHlHDJLH=9go6oxI(LzBR=xP+)nRt`cM2jTvQKDGi^JVR1X~Z?IH0InkWkI6+>3-T7!8ACV%!prnpv?gGskx}l8pDFed$lz0g4P7|={d1wbpx>@51C^royVBg1~s+IP2YFk+~q_y$Z;4!1=_!k>GY6jX@G(qjT1;sYBb1^AOfR>?nC5cUjDr(H_Z!3Z$f|n<wEQif_Y&M;+j<Fbh{I}0%c$MfTetR<=X8Xh?-``u;pvK%12#?08K002OXpmgo~t2&1f}%P$|Q#%Ld}034J&lm*gD$kRoH7oWKo`Bz$c>r2<HHTXi+imQo7!D$8a!m1^Pew4B0XNHmX%#_2mn0qPTDR^SWvUt`!M0a2?yC*B`$K!Rtfo0pg-i5hOHK-cah%CL_b#{L-pOW9vq_#oPH7qK?=u@glry8+_3Y`SE@Li2!W@U@)fTvhc}P9;qCiDeAGrN-|Y58I$dEr5U7@79Q}5E}WH>o8|*$b-&5>WYa~%7Ce}AZfsT%1q9;y&MlhSk~Cw@*7DjgY%nfqhcd?HOliGP4@<4TC>@Cv>gH8HXwW<&|g~2+B}cr1OBAP=uBpMVf*^+dMO`gU8pHl{WFyZ67KwCgVlHa1Zv5;!Xs`h*J{fCA4v?=#;}lWhq@zBV-E5>R#;sCEjBF~_3>m>8zU@cI8Y^A+!?4O7Jw9*m9rhMXpQDNl!71GHBnyt{(<oTH54<ci9vJ&Q(B?kU^0w7Khz7f`N#+H07%#cIP*Rma%t8#MIiuWTG>0+KeB-AVU@~;QUQ?jOv3hsn9e~1RGu0DM>iL<dD;W?q((j>;W~4>V%csvEEWz`Otq*H-PQKdKfdG@p9}yht1mh>qf}NHRkvGP59|ne*6$4(5K5IrLhx10W#z9;cw@@>@(s)KiNZ0>hC)=Iq8rU-1WxyHkM0MW*wjUXIxSG{6q6Wdtrsgv9+f}L;Xdv(xC208h^yAyh;vuQOATVo(Ti)6cfAafn_#1ITxTo?Ee2Gn<3Iyrm+Me{gr#n0_Xm*evUzs!9ajQbh%oQyZsY(}jlu&A6(80*gtrnzrqAyu?bCbF48DOZs69f;0@A>XEGXD|x@8QU)oJ0AiiJk<2{v+ImoWm=(5V`hKnta~D1{U>;Y(oQzvJLfcnfB<w~&r`z;r{vi0o?M+01v6o#2fIc;9p+aUO>YabD08r$-{jO~A#cQ}}c}_>m_}?*sNCN+);`f1du-lm!r{((Hv9ag#fQ5F^P_YB^%#rKFd=%I9Bdhr#OOkKWpz-jaAyA$)YsO$5@>-Ln=z9w!jQ6>N@1C`Nc(c9Z@5_y=e>Th4gVU|6UTQD2^CDFmJJ8C^|w3j$(w?TD)WHRGC5Ri>E<9|VPOKIf?8j?o$JXz=&%rg@#=Y$3K;YOwWj%sn3Jp0D}M-D&$k$TgxKcTo)via!l1I{QK^QbE)7V7F^`4anOT?(%^Wjavh&?FOxF>$4%-%e5!%suE7XWE=w<*k*?jNqj61D-T@w^(wdyE7Fhyypzdn&;a%KBw(Qd0!%snqjb)73X~WN4KG+ibVj)S{ycLe3T`B6v%@L+^@Zy)rD>vDGmKDBPT_u^y=YHR^_wh7N)_!iA>lI2I}^0HqVxWwic$xH$$rt92nz+7&Yk%4KUjEA<s!#9@FKPEs4@nI9T=}1^OvPng<Ps5A{fU;g!)p;fc-nVXXR+J-^$7++A(ZDAqtw$$&50Jjql1V)Z{M12*H85M|mot&0C44a$zNekbTJbiVS9`6*HmRngZPpk#@#-WZUJg;1maGU2MDT0vbbWV3rr23(Y8i(FapST3~t6+8|59r7dP3Bm2thE?{1d>YQQ|<#ygZ0K<c6t(Lmtu?TrIss*2X7sTvz#{tWpy!LdgXm$Yw@Wk51>nq;J@z55t2BhC5!9LUI0E)5OIxz=~%DPQdW1*#3)>yho8M<R^fK%mE#Qn7C(B!Qb6#!tCo-qQ*PMQ+G$J6(EX}QrL3UKIPA+&)eFPY3rxLewoR`UKefZl3I#{tNop^B$@vx!+sHp}nLK*f1gr9MQkK>wiJ0%DVLSYQ{D+$Fl5;wkdQF&7(?g{=hGy)Wr*u2WJ``dJf>WrFG;Xp<ic>u92e1mOH{x7l=42<N8AB!PnhtpJQTbac+GF1a)6g|&XDfzNbd+ZT*I$ykvl9-DTZ{j_C#9zxF^6%-)#AZjWA89~B*RZDtU*vNsd-7#e_fDf*IHbF&^U|x@1Rb!-w0r+BImWq<Sm-(qem%$}w@We<`t_}8UH9-HVRTPBOQsq1|&S%oaT+flMJC$GjZBc4fJ#&obZi(Pj$|dC|Zs3d*ykzZ;+tA`zFrS<-iXGP|oI*;FI3bm~%53HkrskkxrVA@HgoQ1OP^K~ePilDRHO?sPPh4X|`H1iDOuVUx#z>-)LA}S`z`lz(cw|mDAVy;Wb6P@JK%N%P7ZZwSJgS}lem}|-+H|#=Ve2`CQyO4SFPCdpd003vDzxKD863yD%4VRdP}mlDmBJ>24!x|L?6E)MY7Y;#y0n&3O)jt`V_MPEG0Rj-1)H^~=?YV1+J5NkJo)^u{u(kKW5E{%6|(xt0ZMp;k`D1&P0N$_fcI5yUMaTecro}yN|G*XD6?=99RRF98d~QCdzE~0-~FWA3~RIjOeH^+A67~LGsCA(#c3$j+feSWMs{<g4|EaqbTWS*l=MdWYOzwA=Kn_f^wx}KRSeC!7@*UhjtTu@0{5q1^2rjZru*5mw2RBo3Z$br>D?RE>HP})+@PHOK9=%{$2{13=he6FC~9bobg*bj+3&apbl{P_y1-C7bQl41A%huNZ};8VJ$w>$34m$EFWaR&=8me8p7}ES;u0`mdawd-{swNq9zJi>gIQszerf*xy%32F$kX`=O~7WPSIH#>dUQo!0Xq>;@McJ8-ZCT?7+gN?iYLL%Mk7{Lm|I&R0h@rNcySw$7bv6;%DU=1G%`l92ZhBsj~K<t$(m>damXzeuPMzSZgXwWiWH(hJgNj`9}q9eQaJa*@)$Ai8#v2@=Z{e%0kaR1R*l81KYRCfC;5`kg-Js~F4DUd0G0C$tAWFLmwYn4Z?|IZh*$AkI;4x9Mm=kPiqlULx?_on|1zxr6H(gRJ;*>!_+cFyk4<q84M|sCi17HZ!YstKdd5WaakcMaMPFhcOn8d<HGS%l_4pyp!a*V#OrL2R_>VHeh`5?)I|+lkzRiuplBsE~`mH81_5rK%gh1(4eM!0p1xR|`Rz_2nEe+apyLNRyYt&rl_d>HsQH>R(OC|H6TMKm;?G8#q9&)L+qE)Eh@aoXT2$<rq^X%i%sMc@*2?A4uqBgO<ujnC=m(3JrH5QSvj9055{*@GdfeL{!YENwYUUXA^v8IUe$c*my>24#MmF!(gvN5B6n91tkzqN9?Ye{CuiFLG=8y6lXJoCdP?2;$;S4ye5gyFN=lK-rGf!p@3kpG)VVi+c75k=JT_$q7Hk%H*uiJFkY%YGrF$FtlSUOgTc<6uEayr?O79fB6)v_Vif@jy`d4N9koB(=)UQt)3#w^HAWubjID<x-X1*Dn|~hmd6rz5oS~0L&LPJe6&(KTKmGA@-L$^k;YdpMtD)MXd-;+CnjZ_+)&jgmf10oaB-pEYyJG)G7Z(lp<DL3V?IuvkGW3M$LLSPX_lzF7p8g0E%D%B4^}mAx<$36svGI4;oaHDA$+ZvSerL&ld4MYJ}#VC?5isXM{bAoOn^az{E)*?+JrSaLqI<4CAA6m%<nz$KpFyJe`iHWg?2bl%7EHp1Wb5yh9gshsyW~4TJCBlG{zbfhAXYtLP`y#=_OsRj{)?MQ*+pGf<=)1xrwLKHn5l&o@r!3T=_jX)v^fwUP@n+pdaeUh_95%?~s_v}50G?qpyoups^$i4{FY9AZgB)#D^Zw2Fp?ZuH#qA{rLRa~?wsf<@mn^IJ0Jd7J+XCy&lcBAn#7nuKb?Up0KW^<iGifv<REZ_*S?onAfYXyr{B3aA`vm#DuNUXBpkRSPU^)INKKgvB#0PtB^MD@XiDeSNm^Btpy2;~U^NGSD`VJ4+}M|EGtw^ruV(1Mg%NPZqC~3>&E8*j;Il*6=rPl#YmM)_bN>0tsSYi4>}uLCui$yPj?6@ynA5K$IP$0Tc+3WQ8p%O63S7erLnr3i1z!oePOuwxMU&Cwc>tHDdc2azVJq2hJp#Lr!hb%w^6DB5nF4$~9E>n;c&>V~i21$}$_nwbzS=*koMiv~BzN24Oh!+W*_o?|yn^HwpV8{XTrsPm@}*M~$NQ%xrRa&ISVzy{f61ad^4oNW?$t<Ce#0=*0|Mu6WM)xFB=Vuo&qx(~AyGVnn#}g);(;*+Q#iZ+&U~0&rZ_CZzkGU~*Cz+iHOPc<G%afn0%%3R-|E+R)h)OY0DZo$cc-Z?`Ek3yd15S(TUf6DQXEK>PL;=6+}}Jw=Raxga<)M|3mPbZe=b2;L8pGKRW|JQMdEU}lGQ_kxKq_|deFcnTQ!V%;m6RD0i`1SLyf0(V!el58rLqw`S5b~&v62WPt^+g#JX^Y4m~OQ5lks(5^>y9V{TgDZco4=kLsv|+Xk`$g%L)Dw{U0YHT&CSfDEadw(8=Yp%?Yhf(6oDc%UkmRn*qpq=`-?gJHYi2IUD$fa-7gzp%5&m6dMXx;&EmaoD%*mp-aNFG`tDBLhw<o3qEC-8}?q;(ltHHbaudapUr=;?Mot2mQuGOLqt*&xSuvgQjVKvG?pWv$vbZug`6bW!Yk&!i=X*$HiNmAODCidiwm88MflVX>ibI=X^qzkSz2oiNk_?jRzAP^uU7$LrrGWmyBiG~6`?w(AxgH7b+I>u&&>p5<7CGfa}BZSRorl{`5M83|qmZxc(@Yud-kdy^c5tIUUD|n?q4Xf$9e%+AD=hGkye@bg(1geE0FS+riebsI&SJn%paqm*nN_3c;N=1V-ZvKQNfB&**1FzB!H}p_*S=a`~u%6n5C5(X&Rk+Q3gl#8lAb!qpW7O?4s!*g!a8)B^6cB}$;#|qfIf4{186F6d-J&f(LbY+Q;eX_#$f|KXW8?4;$^W2F1b((~g@v+rW+;UuJ9-7C!{Uv2RLS^i+LkVhnp^6JMHBzRrqSYA<)rv;bYYIODX`4wfF~BgGhf+~;1)fR^=u48pvAgT?3*_N9b*>LQ~6(^iANp)W!Io#E)a#FWiM{s$0KOWAs8?CrVYcss7fQa>iGA$pfACN_rB*tvMhC+mPfU`9#@ZGBHd-zRH&1<xI(iUN**rBU_=Eh{&rs=wgNT|bSt~G1jh-pL*3?o>l;<;y9_I!HVLP~s=L?*2>HdfkHm3R$O{tgRp1zS0a4(>(OK=R_!xt4e~}|}(;p4&ITbM+x^E9O)Ij7yd9q*;K?NIoN^FAnBdkXk2cgI&evAp_PW)qnfMdx!M_QvNE%O#h;*5U<1lGOfduz7><NJxL#weHV4VO8k_#F*S2WP)85bg28nT9}MU2O-)hF!X!^`4M%C#|t0dE3RM8!20AfLkjwI5!f}FtM}0Vp{cWYhyVSSk#i;Qa|lU&ezpFwwS5LDC`2$qhqc^hvu*#OL<rIykH?^)oHa?NVc9ch`?t(bqar+<lLW;?p$!q;Y^w;s*^yiQY_LmGGKD@i26FO4hpM&3{C;<f{t_z1TzHKM*2|4-&TQcKMM$S>`liis4^rJGlm=7?vz*oR|?JH!F2S0><|K_i3%MBN(qFZrA9@05tCtC8%Kh&`H|-_`J9}3A=LXJSgDbqu==oBxEFPr7gT+Cki*gWGevn+F+;SwZgGdo!TV&=b~c%G=K6an_Q3N@O2+In8K`KWhY_UZe(2kwktRvI+#okbp)(kK5vg;JKt(>Nr$eJx!~lM=WP?M)uZoUm$#?k&ZEtjVG2pNYTc9cIO0MQ0JX0;l{7j7^yUs?52TSpu?<KC&U;=}Ti!<hQfj)*F$1&CvhrP2<fL}<@ybp%)qIi(sR;y%1%(9Ek@4Ja%#b*=+m$`cdCm!*htUysU-(G6M_9y@f4_%E3av2qxI=ZjQ(yMzZ+r1c$Z_=eV5j`f7hyuHPZl3{`F)PSpu69J&juFS`4$n19V+;X*OPmKtT8{2h03E};PkcR3u?vWzD}~%xlawAVNg4hjDTwZ}I%)zi;>@(H;X8TdGvm~EY;U;Qb}62*jbTIu;AIqx(4MnkLTQ@o*wK^~zaT_*@L-w9?H(4>Pv+k6n^bg9ULa3T4=StgY)odw4vdNa86YO$ADz-5u&BTYu?^+wY4c}Y%Wb1NDia>=P$aoRWB{Z=we`ZFJML4DBzg-(<4JBAP#!$-?<-XpGl4ZMLxgJKMo{*D=m+U5MaD#{524D7w;*e6TFBW-!CkSOkfTa(qUo_^FDCsdv>KD6z<$2HtPG_iF+s1#&lYHdF{|BD;43T}X&t14nRUC_!zNU><XA@RT`U{We@8JPe6s07|Nr%Bd`Q^KS+W$mw0Q;MS85Nlty!C;mzpJ<K$IwWloL}v*)Rvf_Wsmup5}|UVw@5jOIVW&_%Ud7^7_ATZM0XXUs`TInoVE%@PzxpJen&00$*0x#nISDSz!Qv2?}ZH<EQ{*V_yp}+*N|5qx^=*f8*ZyU_cHptM6NVH0PaWk)Xh1hVv&?rvq#mNd4>j4Y)l!$|>FidYd<t7tj47uRJ7>s|zt^3JP=Gis<BgBEF=O*UN+09XQ1|Q(7Rn<mdfLOC#q=66&oIZMdsB+?Y@>c6;o55EX;9x5>6`W_aXUFg{A+u*mWoLO}4#@vhv81MLD2;&x#}q%=iCv-(;WqTD&|eG#0oINTm730C1`7UsXx#caQB=<IuTuhwujD>?-y)f_)nS`2aM3(;!tq;K9tr@e@z9yOVB=HmLbJH?KL@fMJx1ocsJR%uRG%|e#0=ps;(5rj=s;Uc;`=4zsUV_}I^PR#%a7DV~zsC1_otbk@hvo^l0=!#P(HODNi*2Pd{AYGDJB~Q74dRY9kBEb-@@<5d{X0_Au`AAeb0Ls8EX-ARf@7y)y@~3#Hw6>$eWnzahHPY`PS%O@LGWZ$$|M4&XNX;F-)O~wq4N$2xt_>dPrMW*^WxMGg&~`D5OBVRkO2Qo>r$Mq@K^zofV&8-?C|1&V9!NRYV@E`AsVb;92~!L+DLam=yYH2DG$)w|)Q}{{CJzUpj--qF<#zC(P6*o_Sn8*5+JwCGZ&R9N2_=R(&OK}*2MHtD0-ms#KxK7Vqr)n3sKKMN2N;br>9|zz8Xf|^3YfZr|ByA+bWzGpnXeWQ4sBc`hRG15^amb78$ywLy(qGSuF@SFwbC7lTqnQ7Bh!U_?zzYl2=F3{O6$>vF+@(JA?CJ*e+R>fZzCDh&nBC^G3y`^gYeKB4q4BsiJ7zh{@5laW7IA5BD{JmJy&v8cewW#Yf-Wf<a5pxXg?!Rnzq#Px3#ka$oK3;u8TcOl=BkdbNod~`!1@B$8*%~yXZ|3+TvEG?E?6(P}9W?c~0@N^j92i?x8Nxmv<3&gA)q8c&pc##!Gb4u{(T;^Sl3<%DQO97x-STYcCp(uBPlUh^|x2JZ@0@V?`F1Kh^b02`I2-kSFcZR%`R8VYZE9Gx*UG+bXz7b_Dz^3NaSa0xk5|(9gNv4+;s1k)U_IjqN_cHY2tSgM$JPyuN`ng#~YhxH@n?W2V}~HfKY@Wei)7PY{6U{^^{FQ2trA8D_N`q8NjfEWa?pNr^@Qj)VyGHl~ODK74lNv59SZ3BSw6cTBR@aH)E8eZL0kf3icnejdDtQt>d*+d-u6dE5t8y>MVS0G28B-^M>x{<;A{sfQ-=C&+*|Si$4s?Hqq^b71=&r{PvI{MR>uM<+Q#%xjLpI(b5d8ZDP_*0p`R*i1I9+WIaiLp)L1n*Et6&3Kk(dl1H^i6s#HKkkkzsGx!0MSL_NB>XS{!ExGnYX2DHkc+GKX(Nczr_*^p@cXvK2dq3Z{|sn6!fX+Mnhl|u+CZi;_31{*?oBuE`wpp@0Icm`4Sfw2IGP2smY=CfFP}j`Fma^t=sGAD(yMpdU|;AOddJTFNVg||<L4~Ts;NMnfLo=vaH0ide?A*!u;n#1xFXll@9WbkV3-0Sli0xjF+7%g3acNw@zLi(S!Q2h!~$GCZwdSi?;>#tSFo>J6hq8_U2+do*a%{8$2D^Tg@NEv4Ro+_x!t`<)``b9%Lrj+KTxHj2&c$GJgFzauGiX(>^E*tktkvasY3L?K7}*KNV;IMfDxoh?-LpHPNzMYzc0c{^5v!dgz899b$d$=cV}sdc?=8@FEnKOq<a*^xPkPU)54WX@0v0W?e-nzySYY3;ic5o;tT5uG|^Ae-6R|{6>v-!sVHer|A4dE^~M5j@*%Ve)$xW4NfIt&i>Ou{BCaQRb}*hvP^D$L)r`+lE|nf#uprVi&d?*5dm2};6rmL1xCiaE8U{E#ytNv5ek6l#l~k;4pfJMtV@$_Ni<?F!7BMldoBCKpN{FygnhdD^uJhq)j?~H^BNCQis{RlV(uSl|>05JJZcd~77uU`moDsKL(NKu}F#e0!=|bWYe#6ofvIjA8#{e^cVdLj?KdO>waYA%9P@C|tTt|ofXRsk{#e@SORW%eQ)FWB1@@7aKcn~#YXsZbSV3!2GOSt&^sA@{FIsHqa7})aH!XUA}HVzbGc0BbVq<^TPY%sej=_v^-sUy>2AtU7=XcqMKvLL~Vg`G=M?SNg~eYmNz!h?<FTlq+wFx48N&&k!-DU>6d#$rU|k#Ye)gbqeyjg+-OSp2cjDj`RamPBt((8;D<okrBt`Ede`ru6{HiyKJ}K*I%U?Uq`<n(3ja>D$kQ#)~*RxYg5uIGA=VNRdO+Y>s{J1Hq)Bc5F1B#LcB%fIF~U5W>lfjqpT_SCU26<k$5m^VQv{Z7*{>-w#vTUNU~rA;~15mdY+6s1mG0{n(9D5|vJJwG8Q((};h?J1}XjISPy7@UrEQL7RB|SjRFtF{MF+9EOWX!Rd}}U?D#o&N^FbAtMsCP}*a_qz+;XY0^%Jk<P-2q^JqI1UZ9t)lTN81!AP94L@BR$6NUFgFu-qi=wr%F~F<Qg_;kA2V?Cey(W9DUW`oxl0}pVgZOxs2q#%p5x>{xzGx`%YyXGz6Oi8Y!8^wZvrAIihehA$(x{31;|RZDyXzVTy+(*Y^+3{dMqW*)YI0;_(IJi(<<_JWk)x?2WpTKTg(Czn%RA0HGH|%zJEeGlyzj)ksj}fd&e@e^3E>(|wj476!Az`DMu1N`(&~@L8<ov!?;?qUm$>9#N&hC2={?qsk&xEehCU#O*zvYPrSu@pG^k0^Y1JAt7ovA%U^$@Sj~{#IpF%mw?QpAH7QWDWC<q<F6|L(+-UleB$mnwgc!;#!Lt!Pag_?u}iOKKo^X!pY6x{Q59ZaUJhSw9qJu7$<TcZ=yfj}m&KFu9%ONvCc;Oy$cCh_>{KNW(Zh;QWl05NCpfg8f%1d#%w_{a7~i*S)2w1b&Wcj2C|=0)@-t8%<CsVt{Md9C0lOoRDKCH%gg3UCnSIQ2~_<f|n+S=dyts;@{k0~Rwb_wFnpHmh8vUX8;|@9(@vuU#O`xoJvL>*)%LMj8Is+kXwkUyypS$nsek0eGKWIQC@|G{riyb_*4JJcm@to_Os$i%$D&;_@y=6VvMJHeH0q`coVRl@@VjF#a?^TjDlyo15ujtK{5wYnHJ3P4pZ?NbG8x|I%Mq%{F7|a93-xY<U0lxYVMPt!Z!L4_BQgn=0Mus;KL;rFszL*=@hO=kA%P)ZHlee{F2cd~6o0>ZvAuY91-!N<uFhDK@RxqmN)o2i1a{B=q1PF_5S8)|Bgj?6-1QxeU}NLX`HQY8ee71MD`@-2jn<k2q#_tN>kd?)34&1%__4w{@o=PPGHK%Rs~r@Vccp1+{*UDo8fgh`)OJSSN!qsE`JlH(2qBEvR|$K&X4rHqY{?Q08OvKcEUNVt?f8qn#VX0c&U^2Nxz&ls+nrjTn`^oa3))J|Z`IvLzhDi=?8I^U#T1At~o>x2cOh`%kp53Zj78c?>eo_h!(}g&-ojI=Zf!F)SIn!^@FY>@&eWo%?)y)7A#Pkg!0+G&(kEywPEPvvVI^Lb{ZS#Lgp3QkyZP;HQ#oZirK-cBq;*3@k$ZC7yuI90VwA?(hhT7)i8DG++Yt4du5Uh7Oskh}c78-8D_O)NPzS<{u?la>RjyUpSj>WdO_z{En@)?K*N(oH=ZBObEwV3Nhn;NkSQ}K&mu&;bziYppNxfwviTo`#KKA81*+z+9OOx0xDGU#vgdjNkGH>M}^~<xhi0=ey7=RcD#i?a&W4~C=VDFJk6S(=vLhOyJyl9<-2|&9Hg7r0y2{n=7@M0Hmrn$1g_i0p<qZXE}%JLWkbjdF??E3QaGF8Do&L7kQMR5a+sv2BV^Yb4`S9qgvU4QDYMn+SN>Z$1o8Z5HD6cnt5}cyd0pGtdu^fg@e?DL&T~LFxwm5Mt2ml39=A_tW>)%pHJ1qZ*LXFw0X7iEq+ep9FM>XSBce*I3vmGHCz`Gn;sHkrJ+P*<S|_7vaw^;LNUKrXPt&&2o)HA?5=`>LYTC-QIg;aBR7)o}d@p8OtsM+Z=y>;uegV<uRjifRBE5fcAd{zSCbxd~PmD36&XFKk=+j#abnV1|bM=Gn5^m`v<pD-h*8x6HH_8N5yeEpAo3|Ay*A8rb4k;V@1+$6*m*k}pz1bb=hB4253J@HbQfaAR#%6(MM!flHNQR6dYQmm&kDKK(C~=J^T@HDOe=W`cH;`3*rG%a-gM*|H`ziGJFs(a7_%c|}?$~_Sn7N?IZHWcmM3s^^+y~_7GvU%QPNF}r8R*Q55vM7TC6+_U(Y0`qKx@j29|;~9z}@KOS;kG``DIA9W&Skk{w;v`iasEq09o)!tb`}tFUwB6a^+Up09?r5l{d6ACr%{V0Wl!@K#Rt@tm65SupNDBvHm}z5c<@crSM&r<F{@IbFWT;kq(cp_&cd7`G%AXB5R0X&-Rya%%`1=YO3At$<q*bR187oaU`*OjjfTGJ(F2|$rsVV-fY|~BDgYU)e%+PA{OJqwZPQ@o3^|Hv|tW^23cvs&9li?9heryzqiY^rf3tIYX*QH;sC_1ik46e59d+<;sg^9k%)4d_HBk%uyTZVWmI~R@eE<?|B1W*@VNhRgdl=!&a?fmv;rYq=0ROvxB&{H0MmV(;HrAIO*|8w0ibWEVL;Vltv@lNdtlw0KWM%eR{d3h!mZEID|)4{5|A@D209n8C5&Y#o3rj9;xoOvmE*vNq$J%U|0`tomxuhygZR;DxF%u{$j>|lnr&_NhTMJ#q(1BDF<~WFEj_7w%dBZhDr~^(9$5?6(7iU9q{tbAn5*YUA?)zp(59~L^Rhd@yFt}?$%#*knjkrsS|8L4VM(~5t}v_B4RUdMGIak)%AnEaq}(!;Efw-V18nKLVZOLMb5Or(5pC~FENBzQ7$x65O-IePRalmtRnw`aW82stm#MXZGac6uJahu88Jr##c!()jEG8q#t+kM|LR{-}u>LA;Zc3Py+*7}*lHnRugo2Q-6I;*%mO!4r(cERJKiibE5XiPU7<g%6N!4*XqMPNTUn<z9?_PKV!UvDQfH|o`d!?`ogYBo@g#UTj4X;%QEG|LV@z*RXr-3ps^BnVsOxrw5v`c<dSc-7-qh=JKbD$Np)AS%YRe5#S(&nVj8qfk|oq=E$t4(qb;n=!wR_uv}B^hm@beqx6sMgy0XEQh@<=_mHqtbRz#Gxr!5*X}PMmVQ#Up`0%wTz8&T!JxGXw@pRKb@qY@2HW-N3IA-a`a=9gD_fz5=5W_A5WolD~j9yG67V0q9DRq^s+PX)0xq^GDEvk4>YU}EJ4VKB(RT(^h^P<ke?FMz;%3Co4;NDAW{ny)0`l`e`rIhaxWGK=mDx>0TMKAvkJPDRY;61hUhtb9_T&{(+d=#W+qYiw`5vkLZh_mQPEin?lC&mkyDNg7G$UYUZkW!fqWbteS()!Ot9LOI^OMWo-wF4b}MoJW1}OvYfV$HtyUFk@A1GppmJs};1=hOaban&VI|PLvY<{vH5{D+-2Y7b6$VM=(zr?b6>}Oblg6e?rZ&+$TOh9g=r_1+Bg!r2vy8ZaTOpjG`pKY@P#|pf(KZi25eQx_Oy>dSFptJd0Put4@kd-^)+e$jbcORI3q*xS*~5Gt;K`$%J4joI*tj^$wj#?9%_W*>E`bby^ks`$KO_^Q4IJvS=)a6g86ScDEWN#2&nE%Us+JvD7dI>R;9rYG+28xX;Qe#FcCgC^N~IT@Q!TP+5y`Us1svy0kX4!`8y*Ps2yGrF6<l<?xwmrYfiKR{-{W)h;uy*jgfG9skWwGK)TQTj0_@2FSBqKs_gZX^w(0XiG}U#$1iX$BoH6R&2YZbPr7R$d1FQ*94n>qtnDU*JQ*B@@I?VdGQ78xmcBmUukw4X6tP&1p3SblV@XXY6U1-DD4q+d-(gQP&T%`@?VEA6m5G4oVi1)hnB=u2~pM=<dRh^orSz>nyKxGxyGu&)40=X$)5Awswm%ztNyA*%OGa8Yg=i}Q$fMg_C!sG631HZ5<me^q$!`61_l&@oh-j#rB8*Dy1FGHomH#Q5Dt5O*fN6Dy=DY>R~F`4$5IuSk!=T%0l0=$*LnxH|lRJewUvKbYy$dqh2yy;0=q|Nq?tz5>YV1XHdQi8l2eT=3$iwu%tYOJ+xj3foArfxd=U}a>7(3k*Z&?@P2@t+2&6-Zt}J-(}l*f<8X_h6#&Kp{pva(Rb~gVPVok5jDzJoKK_fY$c7AaH9z@mK8_PM49;>o_<`#5#fp=_$Ko!Wl3!CB4frw-!P5v~I?2TERuXt7>npQ=+7n?8;!}i*(f2$FLUG(y>g}z12UhRo{R5-+}Hm=gQ^(rBeJ`NiVH9Hg(s9)ngv`xun2#XvR+6Do906ytaRCCR>8F^Ai_9ua4?Lq?*%<27I$&*ox|<P?)@P|CHTwMT)W>cZg39kog4kj+0iNQYYMS@m6Dm<3t>tl8{$#ISW{<UldqIbn$Gqf=>SsE~BPaAxX0n$xA4h-GQNqEJ5>cL7NW}dd&Si)Azn#8X7z}uJ-TpO}IkG&%*GQWjY3+@gewQ<Kl|_Py<mS>#o)lx@Udi!s6Z2nbaL2E+n?^vcLS6QsNwuuzi&?S+SCHyu~mNGWKDeHJjMK*~F-tSu+_!5t}fYvZ75(q&#Pv4UtlGqan3z0mzLBCR3bwIu?51@TtUMR(GFII8-2nbM;dAS3W>;6apm)pS43#hnksw6xME%8V+(N;j$ZP|HlDs=Y100(MXL?pkQ~=O6~aOzh3>~9JYjrEyxb}GNb}`POZRt0vT%dy{Xl~uWHF|yhS#laM3r#r0s>z2!y1|v>$BK{3;ftDcOK|6kQJ<zMcob+xm)d`^22g`B9}3psw#_Y2rOcNYV_U<q9Z<Za<_yj%NWNg(;t$%8y5ls!lIP$4ZMEa4+LS!Wc>B8+*q!<s^yQox0ZGi`6f<uvtT&xpk;_<rxM1N1#Aa!2-W{Mi9m9Bb6Scae17g6_)y3?77C)1s$7#AZ=j%SGlZ-W`=%>mJ#+vJ=}j&E|H9ZC_nZlj(8|c4_d@x*G#5Fi4q!l^BGUh1_*Mqnx*QKiRNs!8Yh?#|5jMYdIG6iCYQK7{#gXwE}ELd57gq>1tcHTL2Y3m?lY5gbg2%`<Mkzp`P8NlglMn^&x>)R$o)ZZ`BsRQwU@#&Qu1`CugdsDn4XG*7G}_~N=27&%yRe)2f@Y_s){JD+yZF`f|fdf5%m+AnL)XK3884Xh!iE|^VXrhp9&iC3PwLuDv@@lc>#;-bcvH6Wd@Ysc`<l!1XkEA*9=u_g=L%y5w>C5*p4#5vZ!z;0~RGPo-5rXPhR<YtchVz0#zP;o{O0^qbwNDH{0f&O5tA6wh+7nZICRa2J^0nWaEj4pB5hSskp#IN9Y$(P=pgrN>-2v-~5pSzMsgYlO?(Y&kw;N+?fwBPq1SLJ2lj)^5!hFIY{1C(cJCQByFc~+wM2}wlM;aXgJqvfu`4&)nywt8MGvJ&_O3DTr&syE(S_G!_n}G?SDZ*3ef%Z5Kv+Sl9nQ=5zY{}@p(ORr%D@i5Ig{bpx;1y!Uo`uT7e1W;B5POz<wp<0L2Cs^k3c?rx0#vrUyJl@$ZN{2zT^oCXpi#RPS+rkf`nGc+HcGGm9k1TNgDWdl0bnT#Ul`#j|AjY@Y#e>?6mfVfdd7Vq*Ts1M2#T8z8XpBKRF~IgSbOMFRnJFribuXu#PoC3ATL?(4NF3e0*z1^|Tco_8SfU8V1Sdzkk=%()w>JTc<%nwz5gF;t+TIV33fJbl5tA?z8GcKOzu(r}QlbI(g<NtU_|7=w63170b2*rN;QbQHoe^<uN(<=+>W4S!b-s2BelZv;1?@X+-g1@Z*d=uNF+qXyD7W+rGfjG%3gesMj=lNl)bpyiqgR;6Q)(j)Ujr>>@LLCmb4&BZbC*BLfp`o1Xa(H%pz<y)Da)-aC{(N1fgCkIEjpoEAHRApS5H)Nvt?z><kbbZR-S;^Zy07-=)a@U;Cr9{gDC>R@(bhuK?2m@_9^Fq^1YiDi5u-hlJ9Ec6iLthTCHEgrXL^*OnT&;bLK8+_@aRpAz`0#3sklbykjn8FvtCOqemcHP|if){cr$JvZMku$^hKBIck)D`d4can4Ro^n3rQF--W1tqGKp)+7Sv}~m`M&aVwff0AVskzHIK!rcyoY}U0MAn=EN1LTp<<+qf-Ixf#U}hD-EB5-`se@=G#fq^n@-L8_Iyw$OZ{*$0Z{mX-y*tJs?2y29qK{`qLiQwxUXi=c>1~Bv#-mY&!4GaO?e-)#fv{oH1j5jmcLf@=NoIWmx*nPArjh4P>DE;<C=?m#dvXa^9GnJNpAk}j-i<(W@+WFc5AKHL35#qPHcyYGaCBHYT`-?WWLrTy`7V7&O}3bwOjZ^hr-!doYgS~0kT7R5Qf@`tGI}JYuDaRM%tA(&3gQSopEF-gvB!vDUXb*Hj(F8J!;4*qzQf!+n<azY~y_BRMyzP1+iqZ1JXlCv4vlQj+G|bZPX4?PHu<BCbvK4x)oL2s{Etb>HHdnXxS*adOa^$v9hrqY*M-nskr(a^a9>P6G-Ve<=$!NSXsFY%nlBp>$wgCxoFg;_4#1>1V6Z_PunW;GbAE~R+1!JdXwa9lKtea9N<x_J1ZdbZATDr56ubzKwmqc7B&R8n0>Xqrp@X;p)|V|Dn1hu+)MCKw1sJy8ezbc(&2JTBz@EGZNqfon{El1D1P`fE)f~Uo<s#lRMl`FFkzRVo}T>6vP+1x2s82&RrQFffZUS1pPFB~{P#&KH(q5EMucbRM<w6V3zi6yp^p3UG)I98^seVLtfgT|N8nL<iog|1!f1kZ69u=ILYR=+DS*N^dI=<le$xR)4@+9xD^t{wf9xTRJ_U5FCC372Y1Hp}rM(~=MbRGfcrDOBtkno<h|#W}&T6E57IfIX`AVHMn@tVc4_)98;>F*H(w~kLCESxQ838mco8!0mBi5?e8)InQYZa1V65=twG+bk6B>lXS#9tPmrLUZ}nXy(J2(Hg6H3gVoEn0Ed<*zL^076uH*cCTj53evUvn9P(jq_4bPW73iCWA9VfBl!;^4yF{OQEpIPp;+~equju_h?=g*p2FoCD&n@d<;CPLkA=CHQHAaA$P6&h2@o3I&<Nsmkq7nv%mI{>`Ls90TrfSyzXWxLYhDA4PnE7mL&YHRT;UA>cUj$UE!{$<2#o>Ik;;t&0Rc*(;b1Q{Y9W~B+f0R!+GMlz^NAB4r0Gtg*23Z&jyMil7SH^ZJM2cuklFdfizC~o0yxY{HgC&9wJOB`3?D@`_Ad6aV3^1thveWaKb10Qg16B@baapUo!z--NQ~IkoJB7a|Mn|>lpMsJmlJk(J3OF)G+@^so|)?CY~aIDePPN=oYuxHv^e+e2*pcQRI+Q?TF^VaB!B#5L~Q4;N^uzVbZX#TfrrOcmswJFSr3nB~vu868o7|WcI>_`$olGk#68BvW@>xlwn_oz}c5^nw^#{x>V30N4M$j*?RGDW{E#S+1bDDGG>Q(Ij^64L#Q0L!+9HO)28}N1+UqQK`=*h2P{p)D>`FDmlycwkz6k<k1!KvofZ4!0*859h<$rlL8?4j_q*r9L(~jD%ZufE`B=MM>Q_(#IHw5u&Eym`Qh85@_NY`9^2o-s8rKrANE;VAZ>hB9dl~=+f%$K*p;cmQd?xDGbmWbLwK#IL*)=brQh%w?WbDPjru=PZP_XG=NirU>=a4`m+Qc)n-|ITlB-dETD|MOi{2qV2SptR7F{|OB2OyU}pqHa5kp(;w9N{Q)YxcHx3py~L0DDH}x?sML-U0c4WqElm`k%|LdvCXa;qSqBg2@C~-Q*S4Owdq0z({3LF|1D2iqIgw&q<kqQH2Vm6Dj?e>ifOgJS*b>lo+B>bD;c=YVOwK-r>GNmv95{CN=MY^TS!&pwfn)T*~gP(v+**6GM@|)+(hPm4BC)$_ksV%BOQNYBsaf74c71WZ9<z2kMs6oW&$U$Wp2yCmYVs09A<C*+)Z3{Lm12=W=`~k#|!gQ2%Hl5%6yy0|8_|2pO68C^=v6s&U=4f|HD&vK59b_R4gK@0#;%9OR%E4u-$Nc|LB4Ru5W_*SLpgd%Zd2IQBm@V7pA2*)E=2%Dx#!7=a|pS-CXEu)A#lOSQrnU8QX{zAPHU^;Uli%g?vefb|3w@?T%p;zirtH-xvWGcT*;ozAyWBTGkvIXGmoNxkfFx-G7R@tu5CFz^%Dqcp^(C{Oaa!MXI@0d<%6I#q(qsZHn<uUGL@Ch@XNkX#SLm_R&RBuB(hkRfPpq;M&_3Ff_Ru#oGLl%u-ak7#`n+_^6VZ<70&c3V%8L_wFfkm;D>EJBW;q<z4~y`;9c8voPT(#uhiU0v}3*9YN4{W-lckb9;at~A#0n8YNj-?t5^zrf>c{hmkuQD7*Ih@d9O-n&!iC)9~M+N2oF>!FWprPOz}kWms^#mWP~6p>mGUi6jFZ1GJB%A!0gpLkAFsW`R6r!&oevr`_(&?%J9^q#g4T*b4oMx%OhUwX-;9c?eRs@gM1=N_M|R>_OoVxZ>;vAIDAq7O_y5*@R}ue-fb>&oz!t)m({r&i+@CTwVk6bl_#SDZr4p|)BuJSIcxc(<gGIyvj<(0w`^115V#aayod@`1=^DihE0<vBY<1ors6b#^f``Fai1`fRMIxqu(|(^fdT5@{P-TuJ23ekvHsCv>sNvH989M*jpy=h${zEM_sXxEpxA-37?aKwJsZ!TDT|)f`#7{(Qr<Itol}uLX7%SH<L~9K8)F@wCaN+5?#z8c0i)A(S6vx0z1uT`@&pP5`ZUcZi8L|9itTNFY6@+x&XdyP@!2%y1Tug*EO)bp;W>@a6b**BGzBb9y&A8Q16gOT6hDSNDCjzZZSIvzAC+7_gKL1CTuopx=oMh)HIQ_-(%5st1fD?_G+TjSzg7Hzs!A#nAEIip!pDng$E{VRr&mygw$hGYlQ<43;er(euiM7~oG<?X@U@yHeL<S$D&mw4GE3Mv^bQkrNTsWs4aKiEfQ(o==065y;kTMt#?l%jyw{v~-UVlo=gK_o?j^@vNP(USp3L2DWEHFObi}o0p!*Yu+vh8mBPJSDj|;2ORZQWE`z|(^JPU23XoEQ!3y6^Sln7hU&oPRV0HT5xQo5<`aBNNsCzN8>!nsQj>YfywHtoS;NCslXb%Gldblq#^pg%n#1AsbMyp<KV%$i`<P|fwSCltS{z7>CxUT2;?yn*4Lvy)&Z9E{IWm)n*~59Uj2^G1R2YP8?^ywp4BEP%HCm=k$7#x4?~0X*7{LmoUUxpS^c_A*PoKARQj=`7f}Y9q%O;$*S8sV#*}~g(s#;nrFw=-!IG8!yX2@+b0!OAUE(h|MnI%Wk<|u~Y)_)GP-Z;ZpQ}|mo42pfeS*bjdh-U(?r(?p!T`Z~A9-S_vwb8os@BJY<ol;bxpg}@Ic!gcZpU)=FGnd^Wsk~i4k=JtI<`5gk;Q<&^_0PMZg_%>H1^VLh))}B7l058$DKPe;+`);W?iXEz<6Q-t8(Bv7K@opn8ddCems&9aO-qaT?^Jz8fr~HtbN3cayRc7EkeB?V!@Dl$r4&g4FwV6u5X=Dk-cqSmYeKw!^F@-K-qMwyKI!M^;zzTgrFuZeQqO{J&TgSQ0{j{$H@_`>sCO3GA|-$-<Q}_(m4=ujPA%ww8O)PpXU!}Kz+bf`u^o4m5cydU$SrN$zv9a=eyiW60dtW?gNmN;LV7z!qjGHg!0dnlIIfnx+D-DKY9AnHzSEVH95s_L19uXv%|*DKpLyU-8uHmud^Rb+qB%lyaiwGSa0ubMwJzL$k*tI0(ASJPm3sp*#lu+(sp0KGDi*x|e}6-;Il5MyRe0o7r`cZP7nr3XBSmj-c`qehFFHe7731fHR0gv4DEKLrX;6T+BkY$p8c^pj=(~tAN^c-xvChvv-Wa*G4$^JvdBBCWwJTb#Yme*F_4kqvl3zh3!H+3($bU8+4Y+JD7B+qz#aN3eZtp6mY9_*|KT%}|r<{(IU!=<mg)mpJ)LlqOZ$vMG8B-}c*2YmWh@m{~GbRSO`8OG5LIQf{g9TWBw8h__fskxMhvzn^N*9%u3?3iW18fU`1P3^Mn+sa1rl-p-18$OCh6Z}XgdI3J5;W1rYu7Q^(Rk)5czN%{`f>EP7=MKn$X|*d`sBjZ_yW`x%`d%EQus@EqSFo)Gc{Mk>V*zvVIB(92ja7{!1#0dg^P0cfR*SaS>4)ZQsk5YB>==W4K*?-%j&AZ*gQRIXZ>Wp%*^2^Hkj4*W*Aj>N1(wQcyV;F>yXiDiepwrtEkn`ZGt2^!i!9D6naC<>MB44X$_~Q96o)U;=j@ryxBv#tV5Al$4yX4y6!-N%_HAEteP2;1DEDQI&f$KeQZWe<FQk^CHbW)7lE*nVHM@SmFC0rtBc*DsHsY}BU!`q>JR#ZTbE>92`FE^nAsrR(jrfvqg!;+!Y%I6Ue+g9o7i6B+LXjpBBzo=5!;o-H1ftJV_WGOAC`=Z54N&68-RTbpYKK}OI?RJSj<kK<nf7|H!Sga(Wl6G4kiEA{GuuNN2WBJ1o4X!Ts~?sknsin+T7kk2Mx7aH1#Skvc(BT!CoR>Fv<1DTF44Fjvvw}tm0eL)E#65T^c_)Rf51pP+|W9fe9<^DTNX<nhd@;pr;DPdSEXz+H(cqLfQG`OEzK3w*}L0aR8B@2n(U<EDs?{QecC&=I?PV8jPQVVy?WKT+-y)fl;xS@mW8|R*nOLSgUK2Lc!f4kM~$a+xc42U|3COsb+wG*5g+9K2i?EMxJ(I4bS#|4!bq_AAGL}{Z<n}V488jVf9mCo>3%%3^CGj{S@!Zlb<9q9H8#i35n|%fG<U0!Yag;&pGWG3l?3SW|ogW$qWUuP`#r!GelmR09ZJ1D#4lgj4=ESGUfwP!H5Xqoj|e{VA|;@0^4l_m!&d+A!Mr|zYn1kYM~1_pcG26aU#wh{^oPiP&wS_r&FnUBglDr-N_B3QgN6hEV$izk1)NYdMuq`(F>xhUX056F~|cEyQPriB7^ru`Kl~$g|G=u+64!r+L6jKf90>oaMEc5ujWZ~*Ijr!2p81L(0f9bRktxo>fRz_<M0?RAlXq04^O4}Q2?PU+KHZPAW%b=88<IPFFAUK{&>Wjn5lZ^0qxvpo9uOc7>PTp+lau*5O9HW3$g~?<UIoYTJ*rngq=me*t#jsn5_5*-FXT{qTuHVh86(!AUV}n{OXn@#0uQP`E!I?6KDC8LDp;wlDEDf24dWWAYcReBI7P~x)3>91cp0tCw7`kqEWpKMI3_j-y_aKGdGQ^vy%Q}aesz2KLe`{6e$vNj3zGPab(stvI9ULWod;2qy(KD?vK|+IQ^P|I_o^&*_j8|E6*vZ_^}?(ak_-`$2FO_&BpsGQh~T5xLGwZ8y&8aqp*qBZSjo`3V?boq}b9D91jte3kmEuK92El-7k=~U9-y~z;|A7u!DzE1}nE%e)5pUec8WG9y=z5@B~{#L^^X*qCuVDHlr|zC^9COZUImjU%=C#%t0AeHH*N|;_gop%UKGO8>AS*?f?rqUfrZ=;AwQt3BY&P+bt+&BjnQBQADCGp@j;>uSPn+&GfA5*HXMih0xy1o18BWx1@*V)I$?o5g4eEbW|@BAgCq2d3((}G*0KxojZX(4rLOgJhLpTxqOHbaUFd7Rp+poY=g8JW->vWS_6FTd(|!2jZT(N7>7+{d?X;j6XUITN2bA(pk*GHo#C0gxl^i61`%m}qDs*b&}L8|D57<ceAgiqu-M^}<7_G{>iJ9uISHZ1vq(Ub2~O96Fvg!^VOYh1fqEZ$Fa8N(-+4YS3`jyGqk;O$y^N`TQAprf2CQ1kS*4%uCo_051S1NFxQ0djojSJZ9xB?PYkRgb6bs8*QdcXTp{zIend#h+m>CX;&dsKRk>3wiE)n0=msO2gygX_a8|H)aWRgfW>I|Q6i~xuc7tu2|k>uZQ#;ZZm$5|Z(wyQreQlj)H+Gz+$EciuGX6_LArZ?i~!9|nNxT2z^c<NVotrZvm(+6|oJMld%jtUn2<U4EIPlQc-DULuW9jdStyQ0Z-LxIPEnmnuughM>!_K*ra6nHUnN<iSL$d=TRw29zokILxft*VIyf}%=4hAS|eQy$Uv{U%$9sP0GImWCk8G=rc8yk*L;b1F;E$G~Hjb6)endk8%7;flhCop$~~V$=<(s5PZwtv6VaEj$`%lKkx^aAW!-S633SEXrY)@RCUVkRCxn!H?31;yP$i*1PRr!I)H}+y>(Ia59+RAfP=y;5cW;&d1UD)YXZ-=Jy)NxJ4YDWDJ3m_@Oz0Ykg`&Sh2>U_<&)w<XfR7F;r+nGjA*nsD))vi8rH`pbyHT@u#lhSx8_HBV8t3XbiFy&gDCM2dlQnIv+&*DD_?-?n{Vj<HYN!A%ITUAu{(PYIY0POKKeJJYTVgON>>sUq}Q7@;ud8s^lRUUq=$@a)g&@>hA~<U9Cj{816Kew5V`5@D3Twh`3?$G;PrG>n`l>^qDrDK)AyP9jx2#i846miWSC?#A?0hxauY#6+=2?5MakNE;bx6Tf_E+yg+D;6n@Cb7F6zXkC<-=S3XDXCXjD>c>fPO{}*s$7G!HkT|9XfgFa3*lILKkPmg`+q6B`c{<z<V_t#M0+L`B?ul60)fa&-j=!4PgO~K2X-@B1OG7<KUpxsxdGoI^-Z2|j?mIdL|<#&wY=+@UR@pwqgNw8XT-<5#tn)v{No^EVf6klFAD=@+P=?l7<Vo@D>gO%||)H~1p=<yL-bs}Sk*0bC$P0(`Qa)nu_0WyQkBxg1%!|Q_#i@cN2V~IyksH8Y(+Eq5k+GSQx*K(|!*-?{&7#FQ4Fw^8eLh(W?Zh!8;><-WMd3xr+3|($@F^>ek(P)?3V{eqHuYChO2WrXjOiWO|k9^Dxx5v^^ydaM42_r9JALV=-!?id>hq1n9B0NE9q*O1X4zlqMnfnXcWpA?a1pK6&DAe3lc<fvR>Rs(TKQKw+v;n}th+9&{!H9;6O@Y4nH$#ZD_>K01{tdybd(C-0Ut@Kgev3fMJi#s5-Q7D=dP~}rm^utIQXsel!2_KG-UG`;kF=Y={TV{x;W!stM<2h^X;?A(VHO?77Hkf!jF=C55sPAB&hRe6c*K^6GPoXhcXEYp85kH4Fpr^_**_!fi0SGWi~+>sTMMC|;Pipr$k%`Q^zqOu!x@P@LY2;&oCsXqH#Y(O=tu(!Y_V8Y^zGrHaxo_N-CMfzl;3mmrgldnG4U$zYl$TS_P0x-yc-Ea>KR|Yf0N6DyJR*a2w7C0F26MoyzZqj2knqnfEDmppfziV^C)l=&%<TmxRL@5xzcs%ZhG$#(g%H#By(XsDCvTy#jLh2X5rP}yADJ|*0wo*F@K?oy6spilXhB3od_TQN$YY<x57V|4~R{u5r+<eFY)e&?_<OOBEg{I(2nEqnkM+pq+vs0;7tQY--f>RIbSZ#@<c2~MI7;HkQ>nsggtIU`oYlFI#fjf+{<MeenldIpK%<C`<_H|s!24(2rV^6TOQbzOeRa4pp}5@I0p*az|jzIB>)a@?oD7tDB&0vqzA%*F=sNFX=0jK9TCwE(bk2SmV>M1@ROt+&rc5pMZ;wo(U5XuiH1a5{|MzupO6$VZjwkYzu1yxfq4_6G`~mj#aLg*iJS<6e=ihCD$sO>Hp!n-(x=YBg46B-3Lbvdp?jkXNxT{-0<63h5kdaNw8hpYe2hTg%liQF4mq~$v-3T=(ScJ*_kQy<H8;5VI_q8rRgaj0Vh7A10DZX^w9`Co`e5O5PdCEp#*kGi5R)n?gRyEc^NL(d(?a85;fatUsPYJE_*3v2Xia<7u36L7RLzd6ol3;SK$-Gy#?5dTh-o2!Vj#f*FdVJ?_wwPtH<-G*eH8-v`Ti5(CzLS)YoyK(pY40~F%JZ<a=Q6kzO@e}q)w&f@i0C*pE`W9LK@%23Uq%cKsaUpe38;1v4;p7MWA2bK4(i6YHh3lfmE*+()kqDSvf*SG3se_)|u=CkLG{c>0axXGrFVx9vwqVe+0e>A+0@y%*j{+p0YXGu8q4kd~Y?x2vop&<V^4h`Z6e>Z)7p+qeg0+kB599yvO)>$QmVtr<<|1w<ar$7FH23WN^qRoN&%Zgia-8flB9Nn2(28j!pqSdZ+)iAAe41U006P{i}P2Kxo9Rgl>7|`A3yjIvYcCfE<U&p+?u73cFYr5?LSAC$vr@6jmsGR{6ft`tfUZ>GY%fM=GECbpPj{fFh_!IVYVR>vZ@rMwd`Zm$P=|%6l?K?65(~Z$$EAe8?q>lqs0hBVc%#X2J;%>rN$gg@0(@+m8R#*T*tO2Q76+;(_iOTeEA6tzSAhC!DsrcWdLL+$VHz4GDb7W3WTlB#U*&W{lI#_we6s>xRM6A^a$7j8Q)DmAe8?D5aBAI!d3bnTg3zx$iy11<-&21CIpg_HN*s@kT6LZ^pd|tQid=1$Zb-_i;K;pa2G_7+2Ex{Sh{`bpez5Z!4WvB7MP$vQF?VFzyQm23PVH5)vZB6`;b~2z|gADU30KAQ2KC?<KUcI)yLF`sQ=T8J1j=6v0%ccOPT*X`h1@KKZpepOQZ3P^mEiH$X7>>252XZ{e)Z4Xy$ZZgOdnJ^wxIS-(aIy+1aD)Aqa+oKH$`5a2bRQT|In00{_<1O|vSz&fPUo!X~WHejvrtIsB*v{Xiykp#$-@SRWBk-l7yf31@`cIj%Y9$U*O<%DiAD=lSa`_R0h6V7QRe8h)@k;>Zq@Da)fy_;W^GQOO&hOM!QiDzxk34SoT19LAkAfasgldWvqvGzl$5FeFw&VTqaKI<x@lheusH)ueh(XnewEXLA47tI$*wEam}M53*9P?{!epC&pXfhnw5&wLIT9new*pYJU~ghrtJ`!J`=2c&kKjQ!*Xq2J|HdulxvtiHR?Pcf$^=|0s?J@<!VY%ulH)U?j|Hp1wQ%E~%AqgtbduvuEA^=9eM8$+hnzUfk$woNG^@qA=8ex=^hJtinv3!{Aa32;6s!4lej9v)bP6=D?>yzN`rw!#*z!}?ejbl5M`Bt7*xv(N2=k#YQQIN7@wr#vTH385B32Opw8>eDLJ`ZO;-dw4ZIm4EKet#@>Hc<A7GfY67->Mxx)kGD2LArRsZe)X}3HHSzmtuRXYF+Q!ZA$<=$I%*x85xPV~;0*qzLMD|lCfI0W-5?;if`qd|9xve$NvKrXDLwwQ6FwsCSRbVugLeiD3;>a@;j+GIqeIzmCGBdddxY<i_D={aY!%8{r-UpkZAqcz7d=?X&)<~K17zSOmPVj(N~beUE2lH+lX|o{RC<``e@*4W?;T-#==iNG&x8;N2n*ju%92_M<^1M{=CC^d|L^%oH2c0S^u|068`BkWKHNq(SzKt0+NLkVZG^uVjFefB7GfNS%9k%<6`q29JFAV5a&hl<Q}B@&uoA#5r)zIEmdV7)lUh)PikPEr)Rdophihe8U#--+A5{1WS$vCJGdjDI+|VlPnGOyP?=p(jOws&06h%>vMfW=-NpKTPH{B$o2IXdagfh`1FoMJ&Ih%SJhB0I^(6x+gU1L~I3NbW}&M}?U=;#W$-8W<-a?-@BZs3?}d>&-IC>bH1Zbdi4_0(Vy&I!F$7d6x?O%)-;ARlf|o#y*Z-g{48SD}i6A_F~_I9+!uHqBz}J#CK#MN42ap4w%irdFqkLOG3hJDpvZx`>&(?<iC~L=3LskkMG^7hi;0!tNN`=S=#q>$GGL0B<Zl-OzFzC%Q<TUCgJW^4;txS#TC`u5%Y;&~_kK0whA_!`cK_@JgYAwGF?`*;UXDKt!nb0~swpT2z_}=QoPaEGP>BY~VC96^WflS0gl8Uvotj6x;gI_bl`hK3KT1C4zT%xtaU9W#|?!g9C;`UEt2@)8t2XH1G_FFKH60^9RG>RGSM`N7ZhFqtRe=M8jh9>990gx&j?lzxSu2nuxFTii&<R)&_&Z2A2V+Go5M8o>wD_ye=+MKKK)}Gq=iITD8VLa3}N_Yow8AiGEe}Xcp77gBuhO#!U_yPC?O=%Do6EG7<vG!9s;u*b??Ab!h!QmlAq-HYg7a%C<f)E*F=_?^GZtGONMt&#m?%*Cw~INmC{*b0Z2~7q>ui0IRC18fqRmvDZ95G1ojkJ#TWpYF}0Sj9t_I8EgkK4{QoJ^-s;KJ1p0M>hFR<=%A?@e3}N~x(+at$-s+-Rm00(dl%4R+}th>%hS+zI#@G_#Vt74+{RR_p^{<A^Rpg?&$LiJ5z6II3SWofQm)@7p`b)WypCurXb2bvvn1b_1sSO&iKcn@YAiMu-4W6{cSsiAxw{OVe``>6QG+#XwTrnK5$)au6$vCqWm;pYLV)Q8GktRt|0x*jT_=tOt!WFM$%013@Np5WO&foGuyC(Lp<LX%_r7)emu~p9y)ha#oN=^`F}U|&p~40f434NmHPw-JDy^BNi6?2XcP5G78jT}qWpHldw`Qhb2=ao?DQDr}W>8Iab<kRoL)_kFjVCMM;wZWW*~YttR8{r4i_4Q=7C|{r!_ImiS!F_^R%L;n)@8voP3}m82SmUD>{K*P_x(!2ziaNjRaLb+Uem6r@bl<FH>0W)k1ER*e0u}$RtTWLn;z)}AQJ_+yysBdwf->kaBGr`x|eR%^Ij>bgWADDM*sjyDl!WW81%Xe5fPXKZiJyD9vDhDMNn&$kf11uqUd*SJL`)Pe#1DabK2i+-8r%bd<2iNy1#!QM1S~K?VLS~@*fHCC6tjqx5D(}{R5GP?shCJE-tEyanm56*tMW8m~<zVH9lXf_WXW*Z^o~CaUd^d2}O|OJd6}@)_X;<s;Vf)>#P0f>ozL9k2i1KEm3DzQ{5w-KhZt^*MFKnk2Yp`AN1JP+|;L&>+wWSv~Dzf?_ZanpS8}}n(^}-zC5$hzn7>*RYcR&XYEtgdU1M0H8rWpb>6Ms0+NN>4k1ap<xFmz95}b}5L$X*<NTD6kdP|)W51`)2IES!bS2)i55jiashAFW&jCq#v@0eP=?*D6RN=5YXBzQz(Q=%pvSBe^w;9IUoy6{1k}8yX`Wl^2(Kl7c##8sBS#M}?<nw-3>x1ry@gK3Zey_YY*~EV$?xVV_h^lg6ns#_DM;M>?Y&k?xm<d1Zi8R%*vw+r4Q_$LBgWf1`v_Hw2@X@!VbbT3sf~(+O+Wi4(y?3j3H7qgX%P!i*oD&lh^_iG>Mm_D(r>)Bxp`kCgW$MXtr`NAHmX;dNwU=q=-koP|<O>!=6bCP;I7AB|Aj<n)&-BYU))pAOfv{*8)3lki1xQlWTGQs5)_qr}`4P7nBL$i@VJM~;VljS*FD@V~7#7RTuxu<1i^bynf-W1XyP_!O_P}6&-dJ)&Z~APwQU@g(OgU_p11wq7*7Hporcspho}eo3dQNLF-r-nJq>ULniWRg4OLwl}R@brUYtar@Rl~ZPi{wJ#yz_i*YP`1{mpG>Fb9S(?Se$2I(Cb;(A?TcGETL=732^#Nzm$W+-wkHy(WxGvLmxS>I+WjY2-&$HcjurhMeFsW|L9uev<jUV9fkPkgWg;Be|68CrHtlv6sVF$w(%e<(71N!-=Kzb`O$|Te9*&fJ=E*;`JjwmPIu8ydQxF&`fWYau~{MMv@x^n=Z@KGu{xgC6~jbW8IHqt^%JW<bO*D{PA57UV`Sf1w|hL*CptK5?1vO$Ss`u|w#A?arpDDtf4&;SeH@tlyctr)d?u6YOy}<r!*%Og?oPHvXOlwESA-0@Fi*)Yx1r%f+^8BBhnIubM58#9UlB@o()AlXYET*!SGc(JTldOXAxZ2#lGeMhM@1QwMg@$h+M$RQftY?eWE=_d!1LTzMa6T!YsAr$&YUsJN8-Ke5Qd|RxMvjI<anCcdTxeQQ*GU*YBFIaX13Ub4AakK(i(GRPolS}a1%=Erl>n{D2k$5R}314=^oxpnu@`~9@w>PiVog`h3H;Nen-(>^)!4}<BPkunqUnU4mSs}p{V3{`90f!9-}Y-ARdy5<l%TU9L*Cw5<iq-$dgJC#mDhVKq$p@49r+#kO4yj0zd))f&k9r*92cVs*p_G%bHk%M5Qy_7&E84Ezd?OVR7_4H>wSK9dMMT)YZxJ7<Aqt&08~(dc2W-&%u%Y>@??PLcFcZyn%9K95=QK8zHYO(yN^0*GqJa_pzzF@tgI-b!au3gUS$K1*8KWr{3;}&gd9oZK0{EBcl2R*S|~_x+r$ln!`B^&5EFz2K)S;0>$6>S3x+_+upCkF?2e?L}B-oD@t&Yda<A85w>F^C&^Tno8Gd|%c^~EC7F<NLf$y3v;M%=#Vn6%*@L}mzI-yy^7mHbPsv_!Sd#qeHSYsGa{iblY1OXmm6>U3aWX6rJ)J@`cPt_0<#P&bl)*<qt4!$C;yV-~ESdt0f6*=(QoFIMz-=8u-@b7;*iIpO=m9pgMJnLFUbscK+4474#Bq6c^NpH=%;!;Su~hI#MdSt=>mKKW<mHt4k^u0a_I4n5_iH;%Y^D0!CWOq;`6uAZ*Th7;$$%_65Io+80@odoT0qaT!3}&2fIyRU9`|2piXwY$3+-4FyGImAFq6U=;6^ndz#*aJ_k24heFDYKJfs~XIh9VDh4j5$L}q_NTUv`@f`u1q@+;~wT#xa(m*rPNpbe@=3Nt!=MoiA0m^~IyoxHStC0ao<!J3{vzwJo|+AOy6^msNJUDxY=+C~|$)!9zy7hXIQSV~@SWAHL#eptu^Z6w``ubX@d^E&B;3Ez3sq;J3AT_p_g6zJA1jDiRGE2s>Mv~z`XUXIlf6Y%5hqF}&Zpk6~;fGz=<$;oN208wg|%EdU8L99yy`tnt%d4etGNSR2x!~~2B$b!L;r=z0Hxi&HPbTtYS_CCrw)Lw$ynh4ZAerqqtU}BS}UxJQ0Nf@Q+N4@jjF>a(md!^9=Kn6^f{RtA{$$nrk2+a?mP=$IMvHXop^N{t6&KhK<Walv|e(t*c$68lB4P^>vrEYHrk2NNH;`#$z8R(8m=!=T@IXe?)Xx|$FaB?A(nur2$!4+|@DAfDkNOA6&y209&96w>AAD#U1iy0LlE1&6BOD!t*P0fS!y`&xozZM|BtXwN^+yoIeC8Bgg)QG~*oeBRJtd~NtjfI2Mk}$ZU40Gt$paU%_nE_YI%|%mz4xxBAZ=4T{a4KC*Y)K;Rjx`GcD&Lxgz8-J&*q4>iHrW{c7R)_<<FjdXjU)O-xhW9eU<2V_Tqr{e|1I*@tydXf@;$((l6e^(!|ekHm>Tzh5FSk$ysj*8@>opXHXgusj{>BDyNnt@4RkuIvt=lTb>!-Z5`8IKE&3v#4k|ca(QE!&0Tf+jdLeMVew2}I*-c-X>m|-Z9zfBWGF)%8B1Bd~*vmh2K|y2}WIm=;zA%K7zpj@4Kn1J{+}-zT?a3_^c;Q~!yND_i3-Se2sn;<I8E>FUx1P-<bOeG`0b9dUJF5ZkJ!k!gIu3)Al}EX?qRf!Rq$mgM4(J;`fn-zsRqW9L>zE7+_NA8JPDem!2S;M&EpvnUOR+qg@X&R5EBBq_9Li$Gdt@v#O<e`z%%|+&<%(A^{#L;j{k$v;{=NI(JURW~1nrZwdm%OMj%q@#A<OR&$cqxR)RoA6G!ePWdy*eIWaX^rDuLcoaBhSL2<XE8&zn-!jLs#+`ju9$`^H(oPRB-heR9eVm$qW*9_?<V5fLt5Fz4EJIN1}>TXV*LzrL>#^j)DWDLxU6pum*odkb%xq#AG!Qkz6fTIm8S?e+eTkvJL@j4~<3W3zv8y!;@l0H;gVOMU=m3lOjgVTUTzi7cM$it{FkX}iRe2E6;{SGY|6r!C|}q_G`C+>_MUXHvQ8mRH9X?(oVKueJfS7{bFvu5DZ6;?m<~;ga&@adzNCkfK_^ol}HPv%Gn1tuM`OBz5uTg3jYS12~9Dl4+T^{UCs?XQty)KoWpZ+XjAzk|CYO+(&3yLA08E*5*V0GpqVaLl6qjOGiHV+s_*(_%ligH*pp9Wmei*=IbSxZTB!wEF(k3C%k<E^V8R;oVSLhwDk^#m(;s)YvZYlX+HriBr6%Icc@P3qMvnaM^6T!+dlz8?ee2SQE@(%9yKIx2*0SCEJ;x7f7Fz~3}}Q^alEJ!u{v;oI%O;tRPRF%0TaQK<|SK>NkNN-0sFj(IQ;>ll!E_;fZS$p&`GPq%>g=LR`vH3H}-7>)OHXpEE9wL`~cH;jVtdicYqAwraqN_7lf)tSRD(s1Cy~>Kz*Bhy%T;<+zXRqlS!lpXS_&K$E*}GfW2zD*x{adPila~Tp4JG+-XnQO!bT?pd!*PY?LBWBjoFcc0keGCOatIi$vNwGN}Z{KrPCq>{9Uy57Mw4s(md(R+En5NO%yI<6X2{qEUENhGkdLD9$2nZgksQ%u{v8?0FA*hV9@50G#4ut!pZUyAq<1+=^}}K^N9^l$_92Ehg#i=Qw)@hLX#5LV{j)>5Op7f<f9OdqT>930=KW{??3ioKfCyN_$cu%M<JTQnccQ=X0&1dc}k@Dl%*nf?g?tHiVhjOV=I>M3qT?Yz%$}+Rz7<K^Eu&G&*XRqzd%Y04GI;FM??bVV`5?`#m3U7~PAVnL`|&9~340c;OzG>hlhRt@*0H0DWHa1RNGyWTM<@1$M}zx-T=73Oclt>KwWUreAzpPTRkSR%F3YIAur%@THNUo*gu)inco$WGLFq`Mq`A`VC0WRtJt|{6sikU>9S_-sTBD=bhFh7_!fJs|n0EkU4*oFx>Wa_g%52u9%{MC;d8XXm1f}4^>)n5jjyjs2k2KIVy7tK}EsbwKli1aBHabd#JOfuxsLzxusme)6C>xeC9&XC|Ef;%G_bGeALM*pH%A7qeJupb%Ax*&?#%CS%P1cEA3K-;nb%tl;HxU4@ac!Ld_dJi?nwPLj*FYrRIZ@OYS~-gbDNgLRLC@U&BYYPXw@|-Pp4dWx^7b1NXQbgo2=nlZPQ}zIDJBo!|jK$iMnKm17MU$c1RyICD(Av)$L8xO2A|q=7L7+jJK=e|H~>j@{G5J&3S~Sq4a6U?L=@iw{@|yT-Z;K&Zp?00Kg(Q>LJ>uR=Z1C#ZJsz%M4x#U-%B+$jsE1w|25(hoTgO=1K>N{xy@7)Qb{S-FV&khZq5kpzJBE>ESmcSCVn6Dtt>#{%aB3|P3jQLHi6Ny7za<2`v%DN=!4s?F|&Ub2^c%t{jGOU83fbO2&`UWwwmqQ>--??<N&h7{UEp={IHty<oz+i2LQ+5GE?R`h~pz(F{o&1k~St1Zn@eEM}?)W##>xcgeWob=VPrb!levBbvhdS$bt9rNmE3qvt0=xy;6Oa3P{zoX<cg4Bw-WB~B;e=-BS#xov%g305x?2r+50cw18yk1GFIdMumB=Uy^%55Kr{CTE7(khQ7m`QwB5xY=co(PZ5AqX3)GD>yO3wFf*vWbECRH6Xn04iS+%0ZETG+xg{OKUf8;^NaRb`w*)AeW@lpwTlBOaGpY%iW*3FpVau7FnSH<J7eYBN6H~UKK^dt$Qfe^hW;qY(+BUT*m=Z1yU!0!%zhZ0??kI+cskek}xBRFj%YnKPHC;O!(GBfwAsxPoxP9x7vph>q>L^QElEOOH+5h&PEZZAY@5w%6hybSA@l08-Idc5&!u__UQ1I5e+X28+aB?uizPMMW<NivHt}?Y8p!iR%G$HK~=s+*$Qf+xZM&qjLoK*bhi^7Xmhu+)T!cTK!=CQZCfjR`HxlknIklwT>Bq225@ciX-~G{BXA83{6iVGdDN|%1wr!?i|elmm#XWMnc7d)a8ehi1zpdN*h<OyY1slkBU|ZodwSB6DI`x|tS;@$Sr~}Su*!7zwzo}gzSroGn+kD9D@fbs84T1yZ2b{15coDCB@k|0pegy0--lwfsx41)VT*7dc?(@VIJV0$&^PSog5MxG8xDB79fe9MuNV;$CZ&VkTV`?k7C!E^J7(-Ct0?AtTOPXY1rKqkZ=nUWh3}UDzC(kAiw!S{ueoy}OdXPm%b2na-w){1fM&%sj(?SC+L(GxVY~?*Mid9TB1Sv_ac+=vl-V|$9Whr-(c!c@!hx_9J$`{V3O-UkxuN7JcIn4|_J%pDw_*2}n&6Hg0Lq*L+JD0|w1s}DbX}@Wtrz7<7&rNRrr_-+id~bRL*-(VPFvm}0&nO=u@;jL=#Tlr->M=Pb}gh}*w94h(Du!m9k%WXBe&<~o=iD#r^`opHh(2J5HQE-Ft^R^&{udHMuQ_0OS8_AsGh+RBX(ynZy-u%@XV2kvBI=Y<eT-GLEj99t2wETNV(?T?ywEF?qS(1m&7NA?$WZC8FsIk%&rTWgX_^MLVj=F<t3)<C;~p!DzT{D{dqijTj}|(qk*cll1K|h;;iiTkj(@^R)b(<&8Dwqq)%Xpj}a~Bjy+sfLJ%)s@St*}1UR6()w(E5_eG|&U`MpTc){~12J249v&Iw8NZRULEMBEnUYKnQ;twQWa6Nd*u~hfqr;Iim@La&4%x^rBX^<Z5gWfADoR6$M-7cX<x`V~Wu9%xCdL+%G9$+1e=>7Fo$L<=0x4^a^WPL$+q?owk-ZY7VGSn4|$gX-{F5cEByj2h9$tS$n1Iudb7-5b;roBA65yj)D|3Y8e!2R<SLarDcA5pdcM`=AF9N}A>I$t(9i*+ViG>!}Y?<Gl<$?E{2K;h+ab&6>sJtM%6Gzbf^S)zn!i3o>E5SiMx^uPxVQWqgTPwO&_mgoRdeUDlM!~oNO<EpD^8I#Sb75c9h)d%^tDM`klk*J*>##b&7{v{!mtAXZphV}n3aNTevPL6_vqu0bVk5fg7r&AIs%1~_L87M7x;c<{Hw!l;|;j?3ii%5Y?SOoi0Cgu=gZv>zYAbEtFYHj`cZX^pcPn8Ap+&!Z;1&>^J=>F5Xn`-%(ip(`6f^PVT8&@V(Y?&+02U8Md>VPVU{!BFQ<;0~ePd>I93<N!~xEopWE?0DH@fmov{b}%eJEWM|8VyG2EMR0^+P^oMHk+W4S94q;wgNk7YG@Vueo=iAw|7e(zz=Ds9mCQr1pha`?8IvQB+3@ehrAL*hO3OqB+Yk5*Ugx=$(VqA$U`c7ZiS12D(x8T0ghgW<^WdRUR#lxb)fSJB}!!y#|cwfaM<FZR~6fSzs{HI$V@MGHZJDuW%<^XWD=NfM{<PSJay=Z&?l-UIBV*#eQ3?Y6+7LrX9SokAxOdJRX4k3&|;AeaMLmc3dOz=Gj{YPz+asazOu|M3N5xg)C^SZk-L1`9z&3%3nFCDV&)`%O?sRBg9Gv3VjWsGTVF1J9txdcfwuhJT{PJummQu$AQBTayD&}l<s71&gw+rML*A{cRwSB@oHLQeCN9bB;|PqMesXCcG#9cOw2ckznr2HYoq4RyO=cqEO$1q0+qW<HbVZtPYJ&bb4HAcRgdtr>=r-nhC_uCLRt(VbiDIYHn<}v`QH)GWJdZ(+DusMD=ZR%Wzq>hv00WM))4R{BL87U3i!di3Zt;U0JW@=#sua#G_OOjJQIdT0XprSTC~9IwgGhQ)o_mKv+NZbO5RzDEyyj;k<A7p-rHxavXgZ3)T7_7ZIylH9`6JsHaH^yy$OJaw05vKF^i82>sASUv8@Pai3BLAa`8IC^pBbfgCaOM$OtKHlLpFBm5}+?b8Yy>lGW2Mc3|IFtW!))H@`bE)$l54FB+6EKiPeQ{B`rYa1*%HrDT;KMi4;$(0Dj<UD|F}92!M=m*J8xjd5yR8hS;H;hlXgNDQKhMuzrFv>2Tt_<g7IBRMVUmVY|~Ql1k1b?E!=sEu9SMDuyxta;v7edfKOOr(~MsiU6hw68uPT1pshHg9m@DoVejXq#udr=AWF5hZem15(7U*iVIjfVHk)QuG7NU>SIg7!73A&Qi=&IQ2VM89XDJ7{XC7+_UK$`#orGpt;IFomaN6v+$QNO=6l%KQjRaVQ+`O1N6AH7JAHyCKH{Lmq20@2Xc{}71s0mQm1!sJ&!R^_rlMB036(LyXD8%v*cj8nIlhEEJC+57F`lfR0Af5}?@ugpM*#_MQANvEu+~o4lk99TSI>A+Fcvk)g%`^*kbC`<Xf5FA<7hD~8a#ncBB4NWr6DAxrw?V7|A1(U#f<Pi6D<x6%Vc;qBC;kv3`;<4)tQAQ_b0ZJAG?^!xYr9^6$0zkkyg^43a|MT@Wa%0!bxV40`*9)WIh*y#qVjLzS4Q3VDZ`aL-TjH3Q`f*3TNIZ>qPy{NO|5ga0>-=0}9w-c5oa32F*Pi`M9?OUHP;3iQ_8DjdA&R)GjVlsgYv61A`*W`YaIMb}u?4sa5^8&4}o^bnGBIA2XhpOY*EJ1^0LISO}Kd!PQF|(T7FB8Gfj7W-bP9;_QBm#MX2j2JxQ90BaARxl@f6I)N<;C%#{~^d}Hi3WP25NIr5%n)k91+E(5>H``-v`IHOR@80E@e!#|u+%r7KR@++F$Xd;n%Soe>v7&T`s(b*g*qaxzlV{1SQ7n{Mu6SgV@_N)Ce0^nP<kZAPCO9%ws0om$b8;6o=@$T*M9=8%Mx(N3G?^8){&In{w!s!fe{dQQ*_Ok}**c2NpxV?2b=190o7_o1D%w7-a^LirX<&u!-}O*`EQ|Zlj&DjSQB2}I>C6X`8x8XbcD1{Hd*AIH80x;eOF(I9+ivVi@=^SH|5Ae(pKuHuOuf*BmkU_ooZ-Ot6a$=EHVUaa@+h{WQxM<V2l{dS)?D6(Xig?go(7krY;vwB8|k}KU`6vBxw?hIe)-(e$p+oaub%SlYU!h~cs#Ns6nvB*aBoH{GQ3XAz(r{(PaM~j9<pG!SB+>EgVMM&D=A?X)@%hc?ju;<e=+Nl8-1`2b-TfMOhJ(?S`PEQ%D3es-$mEUd>}_YaY~SXc~9}w2aEgNUO7i}VvU@vP%4tX>IEv;*Vs;u^d>>+t(ors9C#frVMXJh{$eZ~XX)>+4nE?r@xcxH0rcam>cmZ3ka8vk`H4dxd56z1H|^a(Mrp(XgoFOrV`T^okx0GZ&jFYO2-NF_23THAv#c8qmawhyGq42yc`_cKxGa|_w0t*Qd%cryaM4qoSFyy%;brw{d;!5BO;bX)l5kaI+2(NGyt)96hVr?{U*x?Le8X}gW$V4g8ueKNaK5(>BrqJ0$U(b>+<2piI^c%GHq=i>82F)TTaeU0<m=#);!{!0+@EbUB28uVWOM`7KIQ5PuoNX4V0)Ko%w8UiE<6zp?xITh5^Wp_q~6nZl1c@WTW@?oDKU|G5BvB|%wYXPT@VQuC03YtJZeH|qDI-4$oJ^{n6fY`4r_i1NCz#>Fh#(?Zi<I=qUf>dmr_^*ZBj=C)~2q9-|#j+7c`gAO!-WFMa|<7*#mt=QAf#vA|R*n5I7{-Oy}qAw9Dq_c|4+|xZuwis7TXfM;{!yF9p%^;JjTI;0-z{U~sTHVjhe~2U<=7>VbQFA*tIB#EX#<pZvqC=xuc_A#{U=){CcSv`26zJWecw3TI(jG&Yi2@nDnXc-bXb&?2^ASqdD@-Q95?Qay+H=lb-9e$XCp@GB>Yn9F3kq!e0vZZ0Jy^dkLBBZ;Y6%QwREeHGR`=ZRTqNv&kYv0Z*HQYVb_o=0`+rDKA(_Bhr4YPjzgu&(ZA!nF7^oc^Mck1LiJbJn+0P2WPlR5y*J+=Y;MD}8m-k}3pi-Oi+`aKpbSFJj3|2MW#9v0H!79f#_v0i4c+p^t&f1dsLaCz4oH`3zy5@t;t=>(2nHG8KKU6&L6OoTSSl?dYFt4Rl{1cH<8%l(i|wC-O`GGNy7_cv!%E)QZBZOQi?SA=~GFDwpBpKBOGp|FZfe3-rd(3;Dh)r^aY|=Y*u|1iB%oYt1&kpHDB|;KC?W&>QL`OSB0$<$KSs5U#;;_i}OdvFj>^7qFK0Wix8wVdpn9y2L<+-*n~f9kkr7W6bkI(u;1wYGd9D%yZEZAMY&$|9MB18DJ!1pWR493#U7_#!(#!6W+8l!SXGvGe*PQQa92#=|j?{>DUQ(iO9<^DvOk#^k5jd0lagQ9FYrw>l~U34*qd`9(d$qH@FQ~p7--vZSH0w<L(p^f*4vM-7N3eG;2%qQk<EF&0**yyY|&`MjPTbWc&0)o^Ho-Wr9Z@3&9MCNOBteSSOg85%ZI&#;PMdnt~DXA*npCebL5Wd#EnSLP}9g)2Gs2YZF3IPoNN4oa9|j4Nhc+o%mqb<fEI?k=0=n5fF?49p<QQr!cBK`cwGUf~s2>>e63Q3|cQ6iAN2FN;qrIZAb_gY)2~QpVJuUFT^dt8;H6N3xc0=RGDW#+sir?>E`6sU8I1@nb3wCf5u7b&0v$s!nPiu5&{7P&RvHSj*gfdC?Iwh1~&UIIj^wbqsED9cD!X&UnGAc40|i#d6UNs=0zvr<OqqAlK(D%SUS#5U+M6jb|&YRc6*U+hyan2DJft;3;7U&k#iimA!&&T8)P%X77knNrK#9ZzVh7XO!x+pzhM?z$>2P{o`4ruNH<8=up!fp@W5&>ERS-KZhc?l)}J)F)@@P?c)ak-<@vUPbKdUwpZtbw?)6K}<$j5_ogR^z?@cEswuMlaMuD|GmlKo5CbQO(PNgY_OM>PL8#mvwt7kjhTw6Mpj?us@zuEvFjcdIWu63JJf>T);r|6Iy2@3Bx*{dOOUsJ^#+E1ZgXGXSc!~((oR|ocQ2+jvdlc@n=#Uhjr_wDUiU#y*?Bl4^4cQBbca9}BifrFfMPPklLsOxv%x=+;qfISf^9&C--4HZgmIs&~nk*FD#=g4U*pUPlGX^Khp6Gvbx+Dq{u1mYhd>CudN|L8=#XP?R=fGGxBd<oQaPskVX2v{Y+Z^n$J!y!lkIo`D+&Q_#D3Yh_LZwHSV((r8=Idga^8*bdhYy?3op?bR#`n7u1V)HYq?^<*!dmP3d4YKDx9``~9XgQK)%MLDx`<WZBM->=b-UJGhZB&D#>i0xB0`BvUl&$ErzuNZT!3vl>!2-aB4$w@0SDARmPift;oSSrZPuKCna(k415}eG^O&N9HM+7yx_uwzX!?~JIxa5^xHMhx|ID36xF6{xLgO^K1=#m6$jBg;vkm|6rwA3W$BxWMQdCMIZm~Zb&J{NumYWZVmf5ux@PRI4JAZ4to`+TKk8Q?tOm9jR#y9DW6;@h{z&F}L<#uY&Qi*_%SSPr>(M3mMXyjb)&w=HY_)2K&abmOK;aDa9^vI5;{0tJUlx`$FgMI&aMP;$3+O3CrC;VShod0dk{s7g*QbP}*I3k_%{_QOj)iCb+gB_~E&3HUpc+lij46dsiDnsCu|-7p3fy(o4}Qq<{m<>rPUS=Lzcr>bTVVFM@C(ppOlYoVG~nu!!`YG%XuW|{#1*T2<|^WN|aG$_#Ld)6Vv;LMz|FeIz7yMQnLgU9Ef;K?av<a8)L1;OOi9Nw_Ml}y6GyG`d)0k0HJQ!nmAgHh_2$_iQxRm*@{qa^!DG5i-Rf9S$(Xp|oBeu0zRR(KbA5P1w~&I<G?mXuGRyjK<Z6}2^6A3m)3LavO70(=|5oy&Q#F(gco1;@k62&8#E_#&1^v6{%uix(mmVr<%ZF_W$04YanDdoO8s6tPkObCH8tO%;P(M6Uh^n_1QWA1;}2HM0K6wveH#beTa}_K;(tBseP+(Pl+dCXVtbm2XmMFq;jzda}k9Gh^$dT{Ycgousy78nl`wO6LGl9mC|ZIPdXUVtbO_#GT3ag2xT~_b+9AjfM0RrL3l#q>{s=emSt_%84Rwx#3#Os`zbo?(LFocP6h<<9TZKU~8Q~%E${k9G;I@1DU0-2osCn9k4Df`ZD8dC({jN^r%@V9tc$4A&~M|mAVIb$(E%0*668!YEAimKBv#b2^9oALl9-$4LNDsd@#qU8)k=LH%X?{5fP+m%C0g6bV6^N>!l;(Ri<$v!S*fx_K_>KM?<5QYrp89v;w8t?<cCa8<dL43oH#j1QxQ@>|cv{VoKMx7K9v=9>c^A<@3ijr@vlKcbvRzz-7l9DTiAO$`hUUYsi;i@H9)Kv}1q%w&jg>$3G5(@<nt`3XD?NGva*#*S!+j{Pp`>35-=VFQsb`W5Z(&xUBrSKmSxCLATMgWjCm!)CJsbL<ny(j^-_$(FhW~qrW9&xh)MA2*fsNl$~&^M;#1TLbrmlf{o6ov&EACoec`L61UXu>#99(hNj~RlbAXQ`O+QKE)mWH{iARxj<p-r3s>Uyg^qT5#iRXq;`>L_+U;`>wBu!XK(Hol__)BvNutsi-j!TFQWF4o;TwfDK1bLH+eouNt<@0=60zQsFzf`e=F;=S0T1Ns^-lJ*_t8bnI`1Y29Vz06sQ!N4%EF7~8=0s(naN2@=F51q-VIy`)b3;;n;TO<J5+dt;2YfUJQ5kQRRyw>UVbK}He7CKnSrqhGre)_$s9@n3d9~d^NIL}%WEIa3voshqpd3(75avhjLPQ~7v}ctxO1#%<WST?_IE+UNV~Oy@I2gl(6d7OSa=K_g;$QoNvXFz6x<dhieLijZ*+WgXou)wJN#G`p0=7_kBc)VV{umnAQ7gaGh;eUcjp)=HKVcXk*J%vkTC{5q9KvtaZ3qar3^)K(TQ#Y(lmAa_|M5@|BN`9k})EnGp4saK+FKTp|H2!O22$d#~Iq;+7byA1Ef(j*X1qIcmLe9+<?afkBI;?k^;6be-~;23yJB864PL{d^i*<D0pvU=g6E;h+#FWfQDjE!;ojd&9u7a79)Z~p@zYjd!F9%MzZzG6J&CMSnq<Bqug7obaC}tW(Xikp&wJb)r<1w(iF7-xbX|sH;1pvDMPsk<gy+r11^+ef;OrBwhdVY3FbhVizg~SO=c_z;zy|B1yr?iZ^?#?>qq!!o&-hJE&m6LWexeEmdCo*+yCCkS*fHIy#_)YuNQv78i3)!C%OBg^b1Z1@Vl1>V2!^^eZ``oc1z|GUAI3vMkFmbsB5NRhB9TsdNvH^I|RO_jI6(iUeINDs?_?tGw0TLE^>_k1YJG}tOEr6Cz1SF`^xPPs&X|Rf#)f>yZh1ObMHM2)%uoR6tk>pK|L=AX`;O$rf*L%F2ww>CJ{L&*7IEO@||{fi(Fc80_CTI4%bix7mj~o2>yAs_%BFm^g4D1TiAkyXdJ60#46(rQ$<SMzZs;@9dMM6?baM2`~;~FCr6J3DM^sIa7JYvibuwifyT+`a~UDEmpSI2G`5Z!oq$*$9ZG;CcMC41)A>VMOFs2VJtOJ#lq>Q5$k{{m$v<Sv*zImXdRZxBgd>o?{zgSb?YB1Zr9FKzJASY=%YB1(ms}L(q}(WK-meYdu0gQLaazgWe{+4i)oedl`+s6roN3=|q%km7{_m=e#8QT{69oYNh2uj!hJ>oBm7cjjH!Ww8c_cKi0!76-1%SHvm^rAIwFs@5v(g8m6xgnM({}KTKCnRyS+#$`KEAhR`RM$atCBXzxDbZ|$gX?U(Is_><%_bdlBUt*FN1*Wlryo!#sjSrSMMXRC0Og+I$A!JbRAqW4omWZvq<7UiUF&kAcDIlLtgA%@7ZCN2EZ&N(f+`7tv%r=5Pw*(RE?HY-dnm}R(^r=+>I^#!E5x$i6*hzEQX2h4#l$eyqd5;Vjp~3AYqplr@ya;lm?rk!`ope!!VNiViSmMyOBl^nlR~m^<reGHo`bz%=jF&P(P$UQzeH|_Fcr?%l@3e{7w-!Z*IvR=Y@Wicu&~wUn$UAochp%4hr0>hbUmxz13Q6Il2h>(uJ6pu6(eqZWo>eqU;oA*rdj;@{Bm8b24#X)AX*5v`B4Sw4y<<a<)T-W|Pbp=fhW&7dGhs3T9X{hLJBO7XgsRF;<Uw!<_Zc5W{taOkR5JFOl)ISnmdTwiVeiSZl%218OQV1~x0HMfib_t9k{FfP!MySN$_>xFNO8@LbX0LkNf#{%1mE*f@yy*dmSDU3DP+KMMX=U3mhk%J_KS{+PBEzMO0gCb-wnq_`=e5qC{-cld%pRo09DBc_?3I7Zlu^8sms#GM@Eq#X$j+({4G%;8aBJ?G1QW;TRd(stQhoRSb;ijud|=+Y&V0g8PLaULYPa}L$rxC7PI7P?SAllT-ncd5mL*tt7tm>{9*bMreMKa6flge)pog}C-ZjMmz!_?jsaJ1x=kxG@MG41trUiqE2Dduk?GuAJ5dm6lsn$g2iV>G$<nsUrZY0pMop00a*p4x=}l@#(8)Hn$ahVw&d^ir!(<ymQ87QHV_M%TcQ;t$XXR*t6tbCqi;qeXw6M%#=R=F^wlU8samQICaBM;oEcjOmN<L2~M;}UsAae95Jd>U5>aoBBz4$UIOK)OziBT_n~oQ6fIYnk?}k4X((j2zAH;R$}c&q28)%5N+Spk`40DXB=xnAm*ns6l0go_i*V5#bHB*uk*(ysT=a7Y-nP$v2!&$$cvDd_T=Vq`Xeb#M>?gvMr_heTC(7jxkq-$Jkw{RKrB(AE0Rq(a{Vv^G%On+b9Xn#iNc86f^~w_Ev#bL7&EU7Qr9YR~#JhZNfeHyF=(1~*2u92iu@lJ)2r`jW3v$7xh84H7J@pJ){Pldxo_#@v5%hoy`a9&{)#Dxkl?1%E&|dRXnAAXl?}Sy@Xo%}G>Z#aXHWUNvLEd{q0F_ti(SB*vey@1}#`2BCPPEW)LF7I|J6zmku`UHp_Fa=cDF_u;b@aFSgF-qYks(RFA<&oXcO?c@r0F1_Feq80d5ojiKTTxd^p2o&{ra;Ax-%E`-&3wCB#aFF2W8&P#zmpLinGCKRq4jcY#%w6peVFwrw5G>kq@^X)|Mk16x;CG{3Blp=DL*~=1)o~1N(DIF!E;VMngsVYR_lWoUSw?W@2{4ejShxhz}ye!^MM-|M6a)@pbY;&^Lf|%?jC_JYex>Ncvr_Z?s(E4hNlo4cXnsKp7-mtR1PL!c+yu#G1ubM(CtLh>xb+3&ioS*yAK7OguouksQxdPFfR0@r@HfG>J($fOjB$HC*V3UV-bjVP5t6X33uoV+Zmg^K;}>&+~Ag;;I{V&8ieq#3(mn57SOTYUH8N35G>TLJRPWgI4)+g1og3;E5;X&R-q@Qe<}Dodm!~fqq@bzf!u|Dwsz4Z+y2^WU$S*F~j;XJd1xR8=Mh=uNhC2XS>%58{AfPL7OGWUi2X=NL|o(ONrP?6P5YVKPp^k;Ud=ZB`1}RG8mH3L~q#n%!U_-A*u^gz#fZAcrWEEpcR?t<hrTYdCOGd>Y?nJccYw;r52cfzgpP(Qr}@TL-@+ns)6TA57Z2}^Uu0+a7*&jB_NpWb`GW5P{oB>+Dj`>vuP?n6%mbL+>2WPl@tKY&w^K(^B#`KQ>@vUC!TPPye~{`fIHH;6IP!4FNcTAkhAfNb|ukyK=n($ypp&_Z1>TkJz%cGJLh+VO`znCcAA~>j3SyzADZcn!GI8urEq)`lUq-C|B8RDs7aAuh6946yC-+$zRCYnxUrD%o|53HoPT4pE`&+z;fFOAx&TwFkR@UWiTnT~(`G(BGB<xHkl=^rv;h$8Lc;dYWO$?bVjZGr&`3#l-1B+h_kxER3h53!f?yXNL<0T23hzYsgjP{{0068RAkUyw-cBX&DBtFrld7t}IQl$0Nl)o16=3GwWe@q+%g@0uF{fmrru$*z(<iPbi>r78JP#}mS;_8U(cgP`^qjFtzEsqnK-26?l)8I+NlxZ#9ClFmN!QS;Rt0uy$DGJnCY|uars4Mg2?C8F0!lM_6%sf|%0QHCR-n+FrL3>wL}UCUT0&?QY@t+QbAwQlfOZY%Y3v&);N3twZ}!&iME(C<%JJ(r$8+4)PXj!BE<iuPQ29J4{wf5OCEEYZeo<JnO?&$KHRttY^0@##ec!)P13FmCUU1Ovj=%oIt;OAkJ85wt!qn0XZ9O<nA793j5+EOM)F%Y*)*Y<JwW?6K9cl2^8N?x9BikO_M;fH&7wPWU059<GTiX8;MS4ivn5DfYg2H?);7J{Tml?n&Hr}ptPHgG0WIis#6>|fsS?u#jv!^VeQHQD}E|J@-X83r)VH(`6;wKE9<!AxYy>QmdU0Wd+;Eg86^}3I$lA8k`)c~?o-60Zg{Xh|Frhoqh?7J@*gK@vMq;hGyb%c=(*Gaj;uzpHI1cS3kT`8Cp6AbaPMhGuwP%)+(y(kT)sh2WC`he>cG8+Sn?2TggV6W1?&cBa(FJWE`hG@}YM`?j%4j${Yg90m!ZhH*N6~hE%e*CKYR48+W6s|k{B6*OO>Dk+1<gCia_=5an^GA9BjACGHE{2Gz_%sPl69`h%ar~M1loSmh1)c8?&{e(|&P?mcz@);fu=wkzyJclCmGp{47Se!c#ce=c<F5{*hUr`a@_uV;Z|#)K3!kBnIwZ$L^7kMwOvq^*Fct)J?W%_7?aJ@u<O%*?I4<e3EGAhZOKqjo2C*`%W#d#WYBK`<Qm))d)cGWET^CaXNm|*&Ir@ytEyruGl6YVhv}TTAN$u!FT4{nRkAFex`Mcgxi}DXUN+VWOUIBnc)X#JH!|IQp@FO4q`^p@M*fl_)u=AaJX^Q>N>54{A7Q<iNN#;vsh0$1aky}&lhWSz^Fo`wNnb+dgd`hZfP{v@>*PxVi3F<=d)~F=SeNr?;3sQ5|#iE42JP%q`{YAzYOs|;IwbREd@*zk11EsaSMJ=QR)MIlw#;q>vB6KO_E4Bgsc~M_jQhyb?`xMK3>vA-&1c@`<j)z)+ufa-}lijVO(@ZVn58~Um=njtK&bBM49w_JWTRCf8&-XK=^PbMh@`S^Yj}i?C=bFJC-I9MQ%y@LWMXI{<(6vL>*;Zt)g>~flQ|Jb9=O-6*Z_#u#NY#k6+&~4Ou*MAYEd%IZlpbAl1n>k$9pF5Lkc2~E03i#Z8OhisjA@<VK+f0tP*MpNP}_09O%*~FooIiCs~ynu!=sX?W>?7Y#OrmrhGAC0n_wI<pE)r>ity@{&@(26F<40Z7ED5%fmSB*L2@P-EDqEHQR@K}rFdz4KuPioCMiNHji+Qr8I-<h$e^*$v<x~-NI7p7@SZnN-1(}Ekp{Om(ls2q7Qo;g_f7OzG&6hNN>U8;f1M4wu{|vnnr?e6L!>~o#Tr{FgdX&4(Je)NvjpkyhZK-g*jn0y(*QvY%dcPrD4m<6cF>PBdqfhwFI(%`C1gzBIWbi=4hB;+;l^Tyzdvn#fJd&Zk7r^PgVKs#g`u*(?@<zj7n0-0xSd{-D+mtRNt#joLc`4vn>4u6t0PxV2O=WB?Zd&}Mg6lNByR41=omOm6_M66h#aYb)Jgf^;v4x`TBn8lrmPIaVC*;ykVdpY-9>|*KpN*hTxiNVh(k$6(r8#GG_lkd!sLXqYFV(MU4+BX1Gm)Kv%vU{Fz~SJ4<VROa;<hKM>s3bXw$6?q_eJFG$zn14m}tz6|&Qw^(Xt(Pru)2{(Z4mtI>USgI*T&7YTpJ-KA#=+F9R6?+Nbkg3g~?T0(2WE(@9~2QW?K)JanAyoPi4hq(o@j>zH$&X(JloQm2~<v#(*rx>979r=qF9i<922Fb;V1=N7sn5IAf1O+4@O7z-~r<WI(+@qAfrY5iNrho6Z{*6M6WRmCHzhYdi<>RYcv?RzNr6xWJV3<uATSLgp3J<8UNi{9&=1Iy*-1K?0Q+AcHhFNQC)MX9AdVXkiP5eY<ui)gObJed15mqOFN_)`{Q-mM$dtMT>KrL!`96;*mq^e>Do0~z+y97hNqrx5%tn_B->Pj~`z0_t0dR#BJ_Ey?j*!~z?EhaPIz4``&aL4!8<t(V@!&Z7NJQl;kLj8^Ya?ryLhiTA+)l0u*SQ)QNCK^o_s1y=RV5GEU3>})(@~`Rn>>Y^28e@lql%?4~0!1yld<6*{J;WU%zZ4VTR*d!w06Czu(9U_%1lM9jJcgmT98#P`{<k~_nr(`bpzKFT0$5KN$EClh^daDex<p(XVBcIlmmK(VAUt%M&RH=zal$TAyn_Yt%V+F019)a8?Baa_@OR>fnQ1dmpN1#BxNjM?$S>*SAn9KUsQlH5-L?Gs9_ja_f3zBHXX#7u!>4|K;*z=VU&hd=0aPljy_5B$tteKwQ=1NPG{jZ*#Py1F4hDvd%1oeY#4jpG_SZ?Y_3`i2Qt6^XIzLc72MZw?=)n3vNlS$&r4L;XHg(wib|LMKFeFbcAvUgM)`W&~EQ$Lu=l+}v^aFuzJ=vocIHt`xG)2Bg4x&Ljx;h$@`+_aM4PF39Ox!V`)2HunmzrDcAhrv^%o@tXR&eic{fARA21x;oYH3Ncx$IMfK(Yvy6_axLrEA31?EFK*42@Wmwjo`bifdCiv|RoU1NAgRk2KxEVqDPGb}jv0a4c(D%WWLwDy~BUft-|GPjts>FV{r3KT==&t;L=4U1v1G?$5h~(zx5?XRVzYl$rxNm*w&wk|pm6#lib&D<;!`I_K?&He)O(1^))>TAC?#sM~{{7nRP5HIyxoBSG2u8V^m=m+AaG1TB8+pE5|C4H%MOe$}NPxZSC1H0yYy>=!t7zS(MsM5hia=s$L*>U{Jy;CBy@=hxBbj9$w^R~0&J!g}lR`rS8$2oZOzt%|IMUIn+@o|+oZp4~im$zbDXK_hLxVZ>py7&t32$XG(a-f<K`#35}Wj4X)gR9u^D6ytJ0q%;-yHgKd)m;JJS6fO(wcb9yepVxO9BmJHPlPSjvG<H+<^+@AI_VVK6L#Zok3kk2V_tnH-m-4r{5EPz^+!t?A4q6&}KBksNl3c*1GP-H{d{kGiM!s+a<7c+ajol%1Mdw*sL(l3a2>c|leM{z9`G0&t4|I#$hrqZC-BOQp0<D2({e&(x#|bn}q`ki6=r7LCqFX6ODK0F@s3MX+!>qp02y?*R=GH(gW<GGy4ZH`d>MJ>+YUXDVn#^An8&chrO{6FRR426LSTRiZl@y%t!vrBV9XB%&Av14MP+G^tU<4c3)HkfMf?|YZz&yd&37t^E$QI!f^|`vn3?@dex?Zmwbs(rd7^RE~G_FlBTvm#5tc#G)hDW>g9`2u)$P|a6VPi^wmVg6Kk<NT^_z<%Z;`XJ3*rIgJDy<Ozh9g_7TUng-0H7b1xZFZBbA>+OUr{5TYPGIg#>`RiXH{+~LON)~KlO9HVA&9j5!_JHzs~Guyw=fMp}oTu__o{Abi{4R)?D)?NGh_`=WT&+>2+FECKj}M5{yGi`q0yCg)4V4Ta+AJoLpfxB!|eJa9jTK^#XrI<CB9CV8STybzcI<tj7Q-8L}$871`F{HC2*ZjoSxm_rec-osj2W5mmfM{MgHz`G>h#2PNhaS<$ZC68j184AYx<*$|9p4VbtZ+5+TljUiV;IG!wYLoY5xq+st<^-2xMPXg6KMzzUqh!ygbveZy@=UM;A`)HJ~MOQ}<$T&;9^#(?tWgGOk9D#r_IkI2vQsd0n6YJ8>d-c*9o*{6MX<>uDHd&a!Fs2aPA!j-pM(I|@(|bI?K}G)gMw(W3F%&5VOgBdcol}>jEvhC{v2IuY3Py=?Q7+rO9h1UnFC=Eok$;0kF3#Eba)4;4((%q}9CRvjicVt2a@UT0k`8_hEpdyWpc7B=*uQp=lU1KE!Mbq#&Od{6v++be!CI*DC&R#>(LchGa*iU2BFj>p1hDqw@-KZ4DbJN`qPixSN}G{eAH2}D6v6DSGLq+mk!zM=WH5T8`DT@5nMk%khtg*>3h~m4N;I25A4aQ93-S{}Gb=~J+iVF^^sIlAQxCg{;Fm*G4x|4YuAvA1(ZY6B&sq~eLmw_+t7~ux>Y?)F(p~BFB-o{)Q>gRFVviUCY^7g-I!~(PtWNP&Sr;#Ym?|q?aTd#l-l0$#tjfg_qhN=(BQa}Yi5lW%(ts7#c5>hBSshcipi{DIfY@CaSpTCui6(y+t0W0MJc1a&{1s4)gJ3rl<6B{fU@^5{`c<*|;sI(ylKGYUKx2p1YbC9maomTu5eXY{7z!&dF<3gk`DURP`T!1-jxNbYnh?N0;tQ&>dz>te#AzeJP^-6|H0g^t|1Bf9v4pE*jziG=_Cib0#%=E8gDL(>o?-PZ9dSFYSaD+wIRy(lCC6Mn6E`OX>4^l8!|katg;C$bN*JXY49~_R!454TY}brrxwA&L@ODWh#PW0aG?=2%izsrR<h0t=r`4EwJu&V%QE7>6Fh1y}G~&<db7BT~KbTll+ByZTIiWvqjwuBy(MCR@37`w7_di1ZLGV6eJVP6^if=ulPU1?}4I=u#D6EQszTHW2fyM4a6Pfd-?`9b~+VnhF!yKJ;hfb*4TSU^NWSbT;>1h$4NZr5L*idbzFr;S*F5Be3lRr-G>_SROFh}FqGgx!CE|l5mbJ)79j06Xbw*>O*Rbx}S2;6Vr;uE|B++)Cz|Lv}Znb)k5#Z^0P4IxY{Ql$?h0v-n8AY7Cf^;%u>c^)E!^FAO=sUl3@ItRpENsr1+Xk*z0V-Hj1vCfE*`p=~>ebeYG1U50KHNiAypZIBnT=bkg3`*|9;}o0rlj@Kor{r*s)pPndq01lCfiw|7TnY+06$62uJ>CH_)u$)!c#^cJG6SP*_jjTlDngK833k2SeF4mze*cf9!s!N?AmdHP5cMXs)5|jGoNBX@01mJ~S38l~N^hN&5qW=Eb=AUxf~P(4jUYfS%(8(wW~Guka4F9#wAaFZ6vDcZKz&nMXH{;^)z5BLQxKPZL*SJ*$H*ZKL<dC&2yy3=yYvG1Ihx>+7ajD&7m-si?Exr}Z=h)2zFZ9;*K_i(9YgZ2z+f?j-@JG6Ozr7T0DYRb<3FBaJvG_m?wdj$t?TgPhOW^ZMF17rTV`8HHQ2J?-Ej{G0@5kv2av0eJz3RY63o&HvB`O}!+=h`8$qbrfuJo7jv&1CE-OODzIJ!{O;Vl&?V`(=RN|m$0ac297uei_x!kh6rSkYwLJQs1sk;ukVLWi|r(8er2Q{hAp0imkm}=~0AsNf=QP*FGw*f85Rt#7IE*{{i(J-z8IVQ5s0;7;Uea5Vl*UEbWPCVI{F~Ge^^&vUAvw;!j17nK}1Lk#o?VtJDiS*c~UuPI44GC5&!TXb7yf{4XXq^=U5!1%=BMM!WMMMIVFVvA)S#*1SHK>&8Bhxwn<O3BrMHrzDSG_+4r1m%G=8Td_s}P!T8z!olYYK$XuSz)kP+JLW;U0&-n>s0s((zmBuO-$<`JKi_Bcl-zUhVSXd%+4qgbQ8$1E2?EGF~Ll>s!r#U|#@?3Te9(zpG+HrilWhNEMFRwZOGxH7O_MUoXlxZO$-(*^OUHa!@w}pi_TxcB>(ek7^tFc<Quc%Xq3XPtQ0!%(V`0?P7L<xX?y|LT#yeJMa4No8sYZ-r`n2PJI|8p!ycskYHWo{`cT@VFswx5?N~WM0G!NUn^(Be|tid6auDSD+42II7{0j7!!|W%75<ouPA%%klR_&K6s7oYfQXJR(QVEaO-!1KvW?Gf5$ie8?wRQCmiD_#<KU9O%pF4%B(ENOThmQQlqkAXeekXO4KbQfO*CRMBn|H^sV2wa{MrHV$-GVCQVqp41nk~H@#zwmEdX)80@~OU_EzREI@tGx-AeS?XxHH+PXAgUPt(RvzuXNK}T~;rrrhA%Dy0|>2>MKm{pGYkTi2MIUL<gBt3NC=wzO8iiD^Yh-MBM#z(Wi6)~%peKNI?IKHaERAl%Wc|WXAA%Ux!TY8T7K4#%vV(t{6=Gx9Zqc6jk1OH7`b!p&p(s5*dP?=#T-G_>I$w<=|1H@R!G_3s1bC#VNew^0;bQJ)41(U0-)|fn2WSDhOHSIgi!+rJp4&_iQ94-ylk*;+pw&zL^AR3aun1Jm`Kuk4uuSt^3FfEOYwbOpL@M#C=!Kej?$zP&{uk4rJqh{!gecFtu*mU+b;K~$W97s{Ue$28eof-P<$f=T`DQ2{`RY!>Rw(jrqHswLe9VBftzWxJDV(|(08kGbTe2O5qBE-05@IrAA6Z_#^MpvVm4Cy=rhUl5iC6WP6!|EK257s+@6RbT(B{;<A#di3b;|!aV9G{MP#AaQN%Vc60>8UiMW7}LCH0l+HiCk&AHPBo+CINPMtCRXzk4G3HyPD=TR3JqQc|h9z9K1rxjr3!+#!CiYk3^R%wGX9Dn4h;6Hlmit51!(RW&Hl!)X?&objV~u43)ZZh%Ua-(+gjWW`2+35Qb~LHC!YzdP4r4Kz0=z*^p4S7#w&aduf_u>oR)`Ynf<(vPXllE*l+CAcW`h#wmCawLc<G8POPdk1*+9a2Zx`9tmALuEM`@n8HL8m)3>GJ`PKVOL-c&@MVsS0os0D3<IPfN+R4vkyb|%J&mp`*MaRKUCs^!Bso^MqkNwF!<*a%Cc1CV3I#B26Rb9?l#*q%{S|*~jmIEXF8vUGW88_C0qIMJB+p{0ZbbFDk66rpnPQ|46ACJZpCh+}mV;7?%i=c@AK;xQ?Sp_qT4%g<$JyFl@KaRp$7kn20~<6}_t`9E>k5-B&N;2YU@jlbTH=_<vvt}n0IWrmEM~`l)V09|eDXvypr*`TRIDQzt*KwXKq{sqh=NdCKY{sObA<cTK-V(usKPi$OolR3_~HT%Sqb<$y^+31j#*=Uf<1(L0>(Ivm8zyaH652sj|Qr?xcCB-KQEJNgzwXiqB81Lg>TN8B5U>t5z<I=WZOnh{PNm3pp+W>uPMl<s+H(lFbnuK5{SnA>(X~W0|nIF#(&p1@~N4xi{F${WGFcR=zBu-hUaWd_Bp2~I${CYm%w%;>y#-~-|$M&9=yJchbI-6jjoNqyK??f-(JKTl*zq5xAdVl(Z=KdqB;jd-AeGhx&_5*+>1hv4O+F<YBHsCU`f#;6&O*UV&d)4?xX^J-sMwIB-_Ov@8O-!-%S8T2V(vMi~$PzW7l=E<5Lt=b5m_xE+gfAWe1dt;n9~wwkwEf=|f@If~z_b@En_pj3USJ?1HCRuq>jjU`GxdleKel){?$vsT~b=&C4{eC?Z4>D$~&0_GoR<o=q;0+AWoM?e>bXl|5oGH?b9WKA;}0wGio4?z!zOkR^6f{vq@q)(2<ZKiRlOzS0UB9s~(o9M#5D_D*_v=#-v0hs-mh)t~OugPg^5af59}kC-IoQ!8C#LgF>ixWDI5$GB(D!#CRmzQbdxwy1x%NtT=LKQl1Rm4+UjI~=(=TB|A@^Mli8L1`+5pooqVMqtWINcyE0tABHXW((<oc_ud`c2OiCj5KuGd^>F~CD90B>U}4>lH|5E3NV=3Sx2>Op{qU!P8i5(6}<a5z|0V;-!odkpK*gM-IO?DMNS5v7!MpIJdn&k!Nj~-1er_FNSOR*=&$BUt1g64#NT(jMCXtmi4lRVv6iUhKbvy-_3QG<mT{SDEz!alX3PnNhzY}2+kcBqvc1;O(PHAuoB0)5H$!p_q?oo_sWW3q9$q6HEW=QPvdhhqM8o4O;IPhK4VXeDrh6A_N{l08FvN#wwvv;&cS&`VEYA;f256bqk;)l=^ON^cg=+>4km#Qyn7mHs$9#z?CN%sBSW8j+;e3LuLt7^K3D4ZUUAH8TU;b1fm?0Ht;-%t+-Vqpm$$Cbs;dG9LT2w#i6Dww71CFh^j5Hg;C3Bf*;U8XL_h*ZVhP*2LwJn~)_JtRO!HWfaN_U_3A8kR8wB3~8Ez{@&Be1!zUAZI4u|62^k6Y$3Pq~E*vAB#Na?K-`fCdcmU0MaZ6R!#q<HXZF*}tHWx<_8hpNw}!x!QnyFWi+1S3{`-^%Iccg(OI5ZPoBr97wKYdN8CV2EDm>n8zF00y7fj2V~8-O(U|olAjeQSb&rET9@cRK7Aj<MDZTnkpUE{0d0I)!<IetY6n!fhNV=po=^3kJ7*YxCpWVrn7ByM9=fp4g|CIYkx$B~#cvC|{Q@T$#y$Y;4HJ?1-3}oyr^g4DqHe~)bN1RLDLR|VjWA$op%W<S0;;Z75;5<f4LBD)O>Xd1N1fumS`8VrXHx0#C(IwYK#aP-yG2eG6SA*SX<qA7CqB#8zuZuoTxt1TLgn5r8~#~oaQNs19L&akR*qQG2?rg*i|yG5T-sU@P!5ecV%iK*25}L%*Y4e>ag=L|rQk%><!bBbXTn>XioGz*xLCb$s*Xg<RfjDBLRCOY;C4m1))LQ=!>QfA7iXm>zkEm@&+YcLb5!>CpTE%7@5ud_RO9W@i1L7T?)X2<VrZYoLCKlsde>~o>~|$tI-N3ej9BPhJRXXttz~kGR*-c}Ow@RC47rzA)s?w%B_%I(s<jpO1b3;U>F(osaEAUO{h1OW4psPkN^yo>^z0xw3&$DW(d}nd%x=p#gJwvRVu5KaxFY)q;larwp{l;C{xWE(sypi`EL+hbeoIBP$AW5TVDw2ZqYq>NlIHs%zuB5*qF_P_%Gn74dl$xW5{h43$z)>GAou9Mf!t*m7CAvT{{VKSSP_7|XcaOP$0F-Klvwq!i18`?JF0jVVuL|Ox%58;tWsuU16aq1$f?64W8EUC7<L{;6F<^NIjN~R8KaL@Tcdwhm~#1^?f1hPMKr#rf-Kng+h=YOnouqpz#tskKdGX?KhXqu^?McvpH>3>s_#~D04T&)>YdSKyXQlCUT};AC`%LMFwwjrihL~BT+APA<+pE`7-P~BXMvBT^dQ8uW0q}{>&+;J@m+DJY&hMQv4rKl<~W@PNZi2^<qFvVGDsNFIIBkwV%cD{%$o~y?&(vi)~{@HFw&Ux1?q!mkZResF&Z0=P^LPT2b~?0btt=eLa$2*1b1Wz{@giQ?<y7V7j)7=_(*?NsQdz*Ps){n%C%arM1@cY3n~ZEI441SODg-O%~KBm*mYz6Vd0p8y5DzKYoBBDI{94fr<x;QOl$1Sbm&iM0HVO1oiR<Y_=&ni=lS8+jxKM2ALtv;+?`ZKj=MF$d1BRA?s~=N(NKtWUxt6#QMk`pW`{_klrX^mK<a{C=<jVL<W6Wy4YE}-*X5%CL}{gCr%ft&baiu3g8kCXFatM3{$1e;-3$49J+>wh_J!m=o;MrdLJ5b6x*7KXy{*y;FXi3)+cL8GA9T424%Bx$hqDP-q`Ndt(0ImYbYGf0+*-0Diu1<Qh#N)sJjj}M+`&WETr@ukYG}hXj5Jtb0oBT}Fw(PMbEf2U2)z(pN#hmG-LwMGJ8fc`MG^;w8y@Q_$#J3Dierek0wLA>;TobiJM)yoG@xYHIE?IA-h8BT%Za4nfqQ?$<f3ITom`7xHA;QwIc?-g!`70#$7B5_iyhOz^?=N1Xmy@CTAsTM&sf}-gxWYGnU}zB2hMsuwm$-MLgw_RFO(3uPO$WF;`evk<)DKdDTJ6L5lN$X%ds8x57Q3{Cgw_eX>X;-(l07XmcCNG<OKL|)ibcrZ&TE2U|1f-d#I%Lnmp>eSydD^^G5+pkD;=scqLz=IXAGyZdcU=@$-BCd=c7_2w4D<#!FX(sExQ4TVzelL0O)Ke&i1XhN{!Sx6p^!i<qzu5(froux3Ed9(@Dl!$uAZQsE0qCxxDh$+-JfI!)QB0+v@ym7fU*m~(ORtManP>cb!=C5v58D%bbPR#v;6f#QFMNVUEH(rHgsQdTki=j+O*XB3Ew{2Nv{LurFWmwD=W>5$il<XOM|7#;fpn6~=jg?T~GdIM0b&)iI=Om@B^PAa<oVye_ao?sH$j+$}eWmO$c&)DMhvA>$_QOblRUerLzPv~5qojtF!vCHtnDB<#tX;1Ekb6tCsn&!~&V(o(V<?b@ioJ3Vi0X$)Y;jo?Il4vzyMj#ua3=K-zP=<iDRMw>C{WOVgtc=oMd>yhREt$lF9e80I%MD2I73d+zhTl}o+{jb4ELAImX96&)Qh{W-En_KIrvQ6gcucLfzF%vbuoA~R;Wk5GgP*#;pPx}Y%jX+X1C?i+t7fb-3j20Hb%{7sCN!^fKnV~G*?t{JoWBiO6Sr^mIYRHAu?TWh8;qAfv7U5|Mpp}ocgu6k4>4dEY}MsWwcDI1B21A!>vT_{HPtaAk<(TG<v3!NC9IZJg^1?+7_*h@o0jSFtkg|wR^`1iOzB<USmwhGpbNHAH9EVTOhBOA;1~=VPZlmn_b;gIT0UgzKM_`_1}A@M$EHDPh^NT(Lg3oD_l!3CG|=cGLK+_?LLnKggh>y_DZmt&lkQ!a2aJ7Z-i!Y{Mt2jvV0uvL`FMg(wP@KF9!p48^Fo<!ZxV$r4*RB2#{Q-576E(t0B1TL2LvaT3bUdVGW2wtWFUNh#RX)5)BZbt01umJB&9A1ce;u;>;&aA&M@H(PM4IZrE!64=uKj)_*GWqFsBK%P=X5ZuT#;=qu*hK(mn{ESfBkW8@kg0S>oBFmtD<6)ff(EOcxQuUV0J)&U6Kn=1qQvTM=$wrC8AFh3tK!nhj~`K@rd<$U(}{(gW3cMxl;mXZ#l_ImMq_`wv6yw>0ZPX-h$1&CohBXV;J9UCIVP*5}7!o|mx>K5E+UEA2#40tKyJ_gytG;dN)CCDqUzH*`GV|5N14<_pS_FULt*6;0Q68->Tm0H&OQ>8u{N??XN?RmFg0n?Tl4AVH~4-dN3#c+^Ofek|s%H+$q#7=odZ+nq%Cvy7j^s}n=JX4yoPy}-+HO&OOPMRTGIC7UZqlVU;rqMeAF(33sq_M<-5D)*m!B5R9-*;z`!M|+26n5&d>eqFSZkX4)zC1-+RW(P?9s6sl*a0z27!(cF@RryFh7kO|b4kMkDKDFsLvI09SX9w(w7ztmB0zhsYk!4>oVt0em&466e%xKpoQ>)$3iERr-Klr(am!1L*XUrE(ZsQ4Cri62yWu}Om^gF87RU4av^|O?1KC4qrXC8w2oZMRomh_AzCmRY5ut586z$CK0D6_dngdQ}dyzpmB5Qao-9<(@MzeWuIL=RlteS4jsMod?QH%1|Lb3%zY%(t;7j|14(u#}?|+ImgburSb@%g3_M4O2o;sXC);Z$^FLxdOj(e*=@pp7sVrLAxO?OpB_pcZ1@W0h>Ad#dt~r-2t6adQKGLV4P;AH#~L**5)$``OtrDMSK%$z?I+-)yms5OMggewDLeCJkF;Iv9@5oJyI7Y?^_gkiQrgtj*dJz&GWD<=`QZvuE4-^zVw;ZCSajh#`G7e39hZZnR_@?tz-NZ&pXUB9ht}EW(+)cRp4mz4N#?Z;6DXoVpUhVSA((?0o<<u#l(Z6P}#<k=CC=ne%OFkS5v}_yjt8v3Q&!AOG_xnYh0THw%>BsdR&<Awi!%6-cXY1vE+dpX_|7O)v@aRj3Kd(9eL=HV<X4Q3!wGo&Hgcg`qVJk%CiCua@VU-kp+m7rZA0ycSRHRInNxHBVdo1y!cNj!qsA{oFc8`V(HZakATC$v@lE68)JTDo?lHFG1aJA*v+V+Zb+Y^u?-%1xYWqUluyJ9HW&kHO6fMXAeure5*MljD~e+)05v$|=p2k6OEPxomO}KK1&}4}1Qv3}5;ogRYHyD@No}T_2+&l7g>K(?s8j1jcnUFc{QPe!J^6AK^89mG$0l?j#s<it)mhyG{FVW^hemXc1wP17C=>m``?xb?TXyq-Mtmg6Q7_*8CngSR+xyT^n*c?3WVpI6SPE`Ml+=Xw?y5P9(?|tI4+vC!`L$k@m{*Faiy1vI1EK(Vz-qW1@B*qgQtZ=637?%Pjg}&*Pd=1wobFs}P*gy`SfFwy0n3mI3;FaAj7Tvh)jRCJB$<q#8k{9WY)ej!N1Ny?cCqZ?Zn&Pr$$kN%gG)MIDDdbO-vMqwfvn<~`#Nmal%FZo$g&vyC>7suuNt`Dfi>v2yrdJ5isFYYuXY0kRRf{qWg*kqnKrWh;%Fcq00@TzM5KgZ!p!d<jro|d;e)_r<Opli6X$+%-l6x-z_kqe9TQ3M<5qNC!=mji^5wJ~y1>qh!-oyRAI&&XE_kI<K8=SCRGbM3izeNKq)ljD7+MZ;_dQ5XY@S|tt}Fxq&oXJ;5TI5;xN?F`<#kn@iUt7CKwetLr7*B%(=x{lyan89h~ZDg-^u<nk*=Rcmq5eMwG23D?HAATGX<#05ZY+=y<8Ynf}&<9W197I)}ri7`*<FCoAB@hI}w8FExwX_BWFpOtybKUI(p!4CVk(?2WlIcS@7Fghh-G8(p#n0zZ|K{W~s@9?jGBG(1Yvto}u9D@vfJO4RY$G3E;YbG4^mRp8sSzB~&aRZTu(*+~u^+3dyX?J}!iV#KWC33gcfG)UMtzlPL(ea@1x_%G&LN6r$=#EGq1WAkJ+at#?+tCtN&%qJ}purkvOM+sM@V9A7pu9V^%k*JK=mr9BBM_-3~-M_JEnuqOi>Afkuojm}e=%J5{0J05RPK{G;l7eH@(!5oP~D)hz7W=JOJIzn@Re!AbWU=A*ctUH4>BE;^(eefyEJf~;VPa176Q$`E&1_t4~CxXO#dIX#=4+@7{POj+mP4(nDaC}uV1LNUAAd#(ZeG5M!+D8PcvU}L~!)Dv2?tT*YG)1^U92Ha2U900|?GIZ*!X=N*y1<xbJm~UNMrXhY)!1n(Uki=mZK*mI0&*-sSR0Zk7FwjJKH)wJO`raFgH`f|QSUQ@XdI9=8(qn^g#Jr_6vNX@Yo1L-zw!3Rm<n7@HDv-bCSz#t<>W+@KzBl}Tpr{HQdQWAiG6&}ko`eGcO`0evY)UF6qStyIu18u3}E@_Ou>gJjy9lqW>!hiEYb310xS#_bWU9^YXa`57!oFtnf3IS)>Y2<!;ya=5gFO&YeqcIiy@O5O3$8oMM%SP$LS{s!sd4WRqNJyX^A)2^5+Jd1uTXD43<f1X(QXCKg4&MT6J2H;aj6wa<NvStd{W-aIme~8Uuhchd@(f>&;WZd(dJG(G$Q`CaThV#G<h4!rZtbA30`<Zj|UyWn&8CR!nbvFle8u>DCmFs9r3#e0<mbUpKGD6~5y238~N4r6^}AV0ilGMh3fg|1ysNl9BXNG#zi6+QtpfKu58BcPvZPpKa-0)YI}akm5tRr<V*NYC;Pd(hnmVTva2FK4Mv8Sty4fjclUP|JVmBk<xiuL1Om@ja)9od=UQ!6DoarA*kO~kr~=3dAi+IM$pAI?6soMrNbT>SwawPOZR<E);TMM(dBL76PR2>>jten3b7jXg)5rh0<`{Mm7yZ?kI@Iol%TxFZ@vFuinJ+|%?e$kA$bMNAufG%QDrDCfH#?W&u#EV<bBNzbXg4eNg_!Tvk}da;q>2)Rom(J_x_dONQSb$b<+1REaw9j;h_uDI_a`rgrw7uF^q1>XAs#|7svFAu#oR&7RwH23_MHh3mm&T2Ae3CFqZ5N?HQdJ&>QalDI)>nkak0;oD+0JeuCq(wlZuCWV%p&S(%kDP0^{7+u-m<=an?mKH@`T4yVG9Q|$O7EJ`-o+p*Ns-r@Sh3<DR#`>9|>Usi!otteIy1qI`rw5TZdHiJteK3*XVu8Nm6HocTBO`j+&L5CLCXIIT5zkC*Vx09+%a5ij&Gpfl0ZccwT2x^oHOmfg(KM@@AcA#8lz}FE-#8KUBuDH&a*^mk%`BLESV4o1<(IC61h97_^NZru1zh)E)x`H02zCr0C$<|k5V|IEsu5E)%98Rg<JPC{PSdNq{D!_3wZ(D|@(AXV$g5vN(M8@g%l*fv@Y>Qnk4qOkH^5)Q>5i~99s{@=FJyjAO&{Gf{G@JE<?TJvh654Tt=C)VdVl01no}5=W!=&^X8aUi_djjX}J1Ej`l9#J)*p?$Jz)OeG@ayr|NF4OT08SIU{24_cUUNrE#>rEirVOXg!ynFPV2-nKk$iX`A%;&)D;W3naLbn`+Y*U_4B&$}ou5z_FJ{&pYtr8PBaR8rG4)VbEo~yhc5UzGe@}Ng1g|E-7`GfwNtRa-6bK0oeK#k{Re&or?Lum#JQ9LP>Hip2df}|(;7E6btA`{pz<3AUfq%2O^s+CyY`82z0eZ+bLpJg6xl*AhJkJR2i#SL*&S4c%Dm0TZ1^aEQGm7|)qcH|C!m-6pEA4$!Dbe$tRa6mNe1QH6_|dP=%GHBuc@@b2V;E@nYa6T>#-blk?-g%fwF^4%hL3TBuJ5b57QR-*$Jsm=OV?t9mklv$ibkc*%eQ@oJ}Y`k__R@yG?Q*`wps4hx#TDqk-NJm0&0`tj_giyM1^6N_Zjrj31JLIBV-%hwg|LaWZ4TFOs0Kf<0QV(prfrFTzEDtLIC8)En(V#K~U#*kj^F4f*_9&!Bo>{E@~5BV7Vuwb?`BGJQ>#f#VXp=7R=t$E_Yv*s%tJ)Qg?mf-H`HqSW4|Kf6h#u)|m_OO77ipjkT3nHw$fY5002yr=G`}!xa~WC0%r)T<Ro)&32zE^*iD-hOq#+RhJ}Ym1hhuC=hs-60IBNf9Rt@4!n4I&0k}1@-7w!gd_CNhQeO~Va_gJax7BkO70T@KVt-%ILnpiS&~o&AsBU+Njl5wriHfh(&^FsuxTJLiB-Ecd5qJY$;}!+mmu)I^XswVWMKqbm48S9#pjJS3rB-5W3}}>em6I*)$-%cu1kpLpb;)1KgKLtRF^r%vjRiCbK-}n7+*CW^qj+LYZVMDt(7tpq$`tA0Tx<Z>|(Z#c^k$qVkJP@(36@gzFtK?Q(>Rp*V?%UJPQoRo)?rN$q&f3Uy@5WP#uW0NjVs|eqRvasdcQ(%e1i@7oqRzsLPeIUjdXn{Vw>lSW~O%?o!y_R%cE}_Rgw-v>6@nLaqC2uxMF#r3b@O;9%#9P_GEatM?fR!-SaQA|<78EEK&i!^bf=wCJhD|M?;U+!eFl3y~;dMr!LKHw5(+Ffa&xnHjnSOB$dCC!KS@Tpkn#UYnGbv<Q%?-fZc|d{RD+#vAM09w4h*@3+z`hYnC}kuGv#)GR@GX8^zZr`_ril2b1>eb^xj_<e0t+<;Zo5?G)cqZ8|WM2AF=@U;DYs3GC`Baad7A0?2N%eShf122zpjzSx;QNq9++K=3MvX69&4IVMzRcZ<w%$2p(^3af1%r|}9=34u2>=`Spg`~ShZ!4chBR6bA@F{Z=vy<;ir}cMr3-U$1@|eydy+ya30-(1I<7mh~<#KlHLVd;R{S|X}d+_Lx%Wq`OC(EX0<QnF0m|#Fa&MEc5=m}+0q@*}`o5sD2)NkeO>%jNm4+4D_K4u6XDPXxkqt^=scHS9WuAXupdjJAh=#q7wd=C|4Rsx#Q0+;BOGYRvSh08ka))w8ZPaBXSmtf_wv%+qEvWN+8nJX~B0>}wi_|crF!0|XX2*!eWl)0`WI^i()-JVSguk6sKQ*iEBY|AZ+B4ORuD_Y(JPz+E`<ywqb2OK<0+jg09YXIv0g7NEi4TJd6PzRheNNN3vSqnQf-oVv(mg8r|PLDk}gYm%Ma1Nme8_{wG<~Op=<w&<%eHGT=fRQ3zeyf5Z$~DaB>gGpvT0gmjD^#-lU4IrV!PCk>kr@rLz<y_yWuGA29QvjPP9ym^j+FnhkC%*B-bU|p0kGM6`n$^q3<!asR0mz#7jr3etm~ciSMM03EFgo|!AXy@uZi#vW)@%6bJ!S60d3vVWv4ArWQaHZs$F=-R`_e0nH6CYu;|ELW<x$V=RVj9A`BvO6Ul*KOP3H3`TT)-*df=D^vJ74n^=pbP7@f8yrUkAtIbzn1J<Q)q=B0L{pE-A{+@n9p6h=;*?zjQT{p?v-@4Y#PMP!qIOHLmhqDxopE)R(SL|G|5d8knNu2SK5yrRIJzFEeM3F)d(}yV3Y-n(5LH?To1|NhuC-BV*&LBrEgW!DgNKogi%Peq$AS7W#t^#ETxv?`@YywRy@=Vv#n8MF7nv<^rz!Ghln*R)AhHfDlq5=RTkcPzD8<jaIS6>7Q$&z?XOpRq!OVu-J>2gYUJ!B&`!M1VmI)~!a0X{rL=-Wd99}0oL3HtLCX?f9)joI-ImANfqt>3f(z?=>*nFAAL9lidO?IA%S&%nA1ABC(8_qEY5>TiflK*gAp*wddTjC$uK5@`SEh4@DqjS=)H$Mm=NfeAmqa_Im#A?&v>JO0gf82-}0$G5Z41T?X6;6{b>xj-?>pKs43dg^<&M+1rF055Vz+9(l-egUM4FipGGJoe2^;j4o%iz?-(6k{tO{BBRDfv}Jh>Vlv>ilL2ug1`F@n^SPwVFzibwLxiGl@nfwbq_MbG_^N7?e7OlTs2|w{T&}yk|p*Q$DWu6aTtT9x`|i5_ZJn;(^i^Q#dywf9!=b<Imj5RFOhqEpcjR>GdDF7jg2AtEor_4|9#oEz<L<Ku#EI9u^Fg^4d#!6+#3|5aC;n84*N2!_p;AHVZoz&Z`eu^0hFH%mmAQHI8-TBASGs;**Du_mM*@W8m;%)j%L~&DzdD5Vr%A>d|E|utj98IRE}Xq2SVTh6lS-->fvlEQ?Ub0j8^;}PbgO8<OGB*QfLD2uRX13{B92rTubA-ITYYH9DQ|nH(wf$1JQCQ<3dn)Mo-7#*vu8~lt&d{K4l$5Hz01B<Yw+faW(v4_X>fzf4UpYX{316XyWK9m>7a{g~WZuR%33xzqE)uUZZNDnLLz7a+PQ19m%bf<Ujma1=l+^O#iAZmljRCJRn@^g2M)WdIl$d3eNtJ#{x1CAhfa7M}|kg(jrrUsEYB>r~N<b#OJ)TZ9jf;r>M2reCENMGUzwMvCP$0?tL~Zdv|dHmlus9Gn%S3iQ{)0n>E0yk>di<ni`763Ym|;wW~{_!wF&o*l_;{<EEC6F+yf-Wt5j;-G%R-A!t=|@rW!ENCE@Lq|C0l8Ar%fqp@TiTx*TM8*V6`+}36W*Ys}#o{*;~vD`2~6#&olZ?jQzjT~`5!avhK12X3ff!v1##EXA|i|t_<p1YX)JNo#?L+qbtYM7Xv%2b`yO_%ymk2m6VVPWXHL#}lIAW%gX@=E_?SupOK%2aORx!Imkph~+_>(;Yf_Ppw1<AC%PGw%pqfm6}Fu%J&bC5lu{L^-NpY%m;RX^)}bXMbBx#e6@<w7lNKP@Iq%CA~L0CbeOtFMOdaX0R<U9KyVm>ySY2y<6(7STjVQN++oSc@K!~LuQg%b{e}3VxBg%rdr(fxr1?ecC1Xr^a^pA=)Q34rP$Gv%D1w=V%V*ee{tS2S|&%Bv(qk(>_mVdPU$y7@}uO4z_?OwirY<Omu55ChXRR2;U4bL*9D)YIi}d5=Fn^q%%9BahHSIKc=nDQ=^cH=WgweJJ`DUjp#ZmF?;XFmRv0)matijF1<P0+;=!^$T#J1JsDlby9?v}fplL+P_25H`K^WEbX4&g7Ayokk6`AM>8jAM^h?Y7CD_fvZkm+06DrW<fCr_YwMgj+qdI(~6gCW*c_+kr<42JNHr?r9pCk+3j?fqIAQBK|#tx;CLaFuDllr`A3vywTS4`4oJv_Qx%^waHFF_IJINIYzCd&OgI?o_Z)0J&LQq>P6Gx;~LcZtx~88)Zrs0Xn0xpsdxe*vsOHm1b9eTgtsC9`o*nHN*%ljKFg>VlC?Xda9@U{0l$ds~uCQHZNMi$tM&KHs#*BiYo_%ckI|aJpq?ufa*c`&i3;9!^8Gf#l>;>Y@<Yeq7L7$ww=Sku{U`N9`1m_%5pLs{fs=};msJ(rsH3rJ^%e5Wyt(bU#SkOZriU=wBL&x4-&Z^Pu@i+>PBsF9IOp?&qV5h1OXjFX#!RS?h9s+BO>Cc@VpZM#)2{0TH4X3#mZqTc*v#;0se?!<HAHFh!U(|p$2-d>QN>HSAHxahcQRz!i(I#iG({xMLA>c6Qs5r*K!_=JLbltq9Px(jfgD}R!n4|SOlu)*Smu30@MDJgaqxR1Y8v+>>#%NF!rdx*&iZIibWi>uq^JTT-)CHLjKTjF21f>JcxE>LH0sOQH!Lt%ZtL~2&FKx#vPg+RuiH_R`!e={$gRF!qb=+YB-0+s~5hl(q60=+Dbua!T!0{-UL?&wg`>Wi4utsdgE(|#^6AURf&MxB;8b2y`xO?TiKH5LcXh}DLAWv^uDX65Bt9zY5?a+CGodc9s-EL$<ZBaNVv^j(P3*8JY01)J0+YxeD7n@i1YyYq?n*Hz9m)3Ck*sTeqA8D^2Z)}66FvN{3s^8$|Vmb`#?kmJnk;uhz=jBrwz3SJ5w2PjJxB2hr`}hoNW<kOyRg#1WtM{wBJI*?<OA|a4`vBX%p%DYSdC6!%vw3Co8SJSlGLcN1EukITo}juP~;)7{+8K{KIf^Gn#<hZn`eT*m3kz`{EH}t?_BX?Bw&;+>!Z<i8hv5M$BydFEIvEF?_r0`_^9*dDWO<B0ieQZ$Y+o1rERAAz06=iYo+k(0$9u3{K1yrnsG%|3D}l!pwW%6>sk>skVSSw7AuUb5^xAeZzdUP|?L!h}WRv{9(G62U$im=5FQHN-n@0qW(%3k(>bePA)r3m}*xQ2xAzn=sLkS3wxOKw)rkrIs%MeV<qC}jJNc8dv1sYBrs#SY7F&FdI4$<g{QT?Z5I$fJ0%JFsc71tg{@6r*K$)Fu~Gg73)y2rgc>E%0(Oxi3>;k>q=HX7#u!L}PeG$|bxW_ccfPj;doBVWj8a7^>JIEHlABrFU!>R63L_(^=vomp{%if(I)+$2MmbacZ_LnGNAneu3c;fZe?OwJA`Uf(!RZNLbg{KRKjG!cV>s^Y&s8e}aVgi)Wz!EfpHO;a{Fi?R|Bpo|mR-r7G~_|^uzwgIxJ%vf7G#-tg7{BX(eNcaSI9%_x<eySwiTB9)GeYGm4S)9MK_d1C4FS4<2LfQa8vG&tGuEzgJ3Iqkcu~dr_UG%y&H9Hx?i2=ai-O55&H>0co~(H+dg$PDXWj~%|QV?nkny8w7hQTfg*JP3&(xAcEz+OQ7NgrN@3{;?*_1R8bYF%_c|AXT0a?b`#zAHG@qYnz<xz_3tDSW_1jiTdpLZ8^V`J)U3j9gV~DAokfuGcLgz<9oftv>F4pzjrmSYYhjq}M;B@l>oU0&*ss*H_usU6kKZIuT`1v=kDePXgBAN9#E}zy&-J&R^q*B@s$#A5!N(<U|mP`Z>RMxWCwLu1V0AwblYCs<=7&41*r>TB2I>q^0=E&vw0t80YZf;OHT>-)69unK@W3XwiY?b<I9ySFY@hzV86rBkt+>-JnrqGn*a8Nz=Mf8BC7*7dH83D#t(esP-=lTtRC_gtEuO^I{Y-2?PoW)LUgZ%TEFf6jM-{xd?Oqzi0RM49DWE8>BiLq@eNvn(z^SbnL5meJ^V)&F~%$`uvezC#pPa|1)9RE{`l$4m6)2$0bg}c-7(037P&DD4%u+xk9Hk?ILpwlF+@#LNQ?^ocg7xTI<>WG4^dqEcn)ccTT(_#_E16cAG+nnAC6DFq7Do&k4iYPp0u85NR<d}{C4JiWYb+5j5lO#eml&ubJmfwYLp>dqrEmuUM;mtpbU>8sbeh{P@;>P&-vrDum`*(CA$t!au&b80XJ$H*f?nF|f4HFZwpTHV~adVKfyZS)aO1aT=<G<@DEux+S0(GgOa!urUD}|=eb%1e>W=+8M)B(JKj1dKUSj+strXacSoyVi$S34^1^6kKNMl*5hyC|n{fD;oVK*9$kvXX2v2Bo1Tnd!s!Ga4s6v5=5SnT7Q7ETq_eS(-1Mq$-_68FFv46a9w?W@s^{K;2A(_$6#Om&Fq8whmP&ssC`3HN`kFFzU%u6j)6W(Xy@04hu?U^XGnrStLxwhKU$kEsKK&6zE78WuqPoB6CWhpmv1ci2%J@&$k>07m})#Pz05F;au*4U5B(3BZ)o~CcSs}QYLCqmHeffk7}g%zF<$tV~#Q3AwJvJSiG5`rTkJ@Xjk!Nc*(662n>PykUopXvZxs{hLXG~*6|%p;7KYjawvsDv%zeGwW*^woBvz20%fJAe!!_KbI{j9i=M{3@urEDrW>n7!gV?}cXpY5E0&-Jw=#O;Eub5MH8muU>#(aQh2oY{w)IobvOV-f#iaov2P7hzCSAJF=H?mk-kl<{YJPVSd1vD{Wp@tNix{ZWgW^b(QdHJvEm6@4R!KeyDE^=>6bG}ey9bL}4nPd)IS}={*NR#T00D$b7G*%J1;IH>CA=ddc1Hz6aH8UlvQ#?Ii%dx{epkqKc`dwJoXwpX*-;;1>MdHlwt<rtx}{m{cy6o3M^0Z{Qac8V!PA#P4CS1LnGB1@AO{BLv3cr*9h^o9n7^KLSjEm2^pL%`AIu~oQe;k7f8B)6v|<ji>dI`zuycfXQZOwCP;(Y?MKSDvQSmHQp7t!sef|qat*Y8|A8bSbv5k>hPuoM!RFvftx~7-uBVJ)&DAueN>W87K%^0d#WGGw9P+uu>{?Ks8GpJ_Z7}tL`BH08;*4Jb$Qr;OW+Jj2dv(v5=3afmVsXzE1Nl7)I>D6X(qiTD^T&9-WXLIi4_uU``DX#kRJhajbU=N+jOK}-*lk*h|qc`{3%*=@$zOEM41Zscw$5ft%8O|;UN=-=f5`s->k_U#1>S|G=R?dc@E<t2o4C{u{9Efop1;qt@bVID8GuficiCU>KhKJQ!hD7H|iT%7HA-8FqQaqK2?ywyD-Mpx1b<UWR`uWU<-_haNh%YIL?hYSOqgkVcD~z3mMx4?97P}><i*6*e>=I(^nYY@JszjWmNVT0`QUb%AjM(N$Y0i{yNe`h>IY)*CM>3W<q>k@%#)^#03n^T^mLxVqezHbxdj%Ben94Gg;W5>fGLvZJIhtO_zw$bdsEa8m0W1<kX8Ph%!oQ^nsD6zMelgDW`bq)7di>YuEQt3tL`TlQ=7>lb+Y$6DX&LVO*LDgHwpjj>uf&rebs`^}Fspg_DA<iRz(rG0)-f(=+QQv2QWD4a#@jA+)3seDI0@w8UN{E&0^y`>CwrHP0khSU0(K|lN}!F^pfPg=O-nbIQ4Hpp@GQ7YaYd-;Q&Q=;#<yrzysB}ji<j9b>60`}PdBj#@UDFAOQV(a9##ZX9bm^^ScTa&!$f@)ReiLQuYeJPK0(#iQ?sjyehuVvGzPV=A*6wc;d5HmgC)+kjE{DDOoaTxim%eb8`#KAS15vS{)k3ySVOrB{o4XJ$tNBjH4zSIf_fCfr@-}-r-AF`GWuH?NmqA1t)OG2R=5SLCqZ*&>8}EDU#@Tz3}JWonTKB>DDuRP*;bWI{PxEu%Br>nQn7>u_y06r>&n~z7mH@x>~E%YD5p<nm36Lm&XM<9aYQ>e9)A-PY^=(N^Y2b?7{0SpDSNf^BVhz@G!a2|#LX<q94Pg~o0Lm>0vp+sLyC8tqBHCZpV9@Npxl=cQ-!?Rq(tn|wcB{YVLQdmmo)!J(JTob({y(_r4|vR9vSBgtndvDw`-Q4Se*->%zJ-7M4%p>zPx4+wj5t^!Ix{cCh1Ru(9CXIW-JVff!-%hwiJW2WuRHBfG)cN!~nU;I6(l}I(4pQ%A;;YC*w4k9p>NGOA270q%n`c7l_ODs@_c8j3JOBOsX{uszbwWYp=Ie*oNksu`FN$n!<dry|0suZS<}pu53-nVvsa67WLFP19NQ$zE*bF=>LH=T^w92<ae0hjS=1{|D>apfwVqGU?kM~9)B6BOM<3J!yM*K^gfPczQT4NzkZ>ZjW>|f3xwe&z)$25YhRp@5EVfVtMVAjWGoRIe#3H&uY`z{Pc~UrIQawH#Kh?<XT|1K=Pdl$tn#Ul*PftGSohZEKhv$61W3+{hgTGlOC+c`IuT8@4-r;k_A0B;0rGJf3d>E4MU<uULMbg~=Xst=W>*fz%wy&vRZq0!s7f?k7oC$*Y$)=P-PT!fnH|JR%r7jwX3`I28Hji5f7#bupKk{X8$eJGX$T$$q{nCA08u$a>{(Z-TeHw<IytS8?muFd1L+bGI_=o_Ia+hfXjXM!4xj<Rnf@?RERlpAZ+7FEUj4!57);0>Pkd!J&}s3zh?>X*G%Dno{gOBlu5LAM<Mt(&_0x1Jtc82MSp92d4aP6ewFy`<-_o_o!A6fK3?p1{m5v}I92zDq=`AofCUJnN0=Wind5Z31ZM^-rBpaObhrGr$4-oZpVY?fiN<8z`s_I%<o{8tRhI|ZN9H&PXQq>9&G5;vl^!qrrp@F%T2#ObB3BK+5a9#CG*Fwuo{-T>j<t14-?JEr20f=2PY&O1Q>u}tYq$Y-R87$OP!2eWfqrO=Q2u}*s>)SDtRr3?kYg6P{qBht$oTWyGJqk85kFdZP&=mG~@aT)S1_wH0a6qADa8QDUw-@|q0lfhlRPptby(8vAFOgvSl?|-e*M1T2)wJ>fh0s=al+JEq9Rz+CC_>99S%&adaeb4hC~UN(Xy3~*4~x{PESJucr1>Xpv^IAp!=cBsoI{X7h=!qy2}07%oAkL}=%9J!Dnw@3&;dhdgoOjnEjSm%VNbW&?DXY&4JI1H4ir0B5%w#)R?u(uh2=V<w8o*ry#3SfH(0CoEKL>PU@;>=0Uc43kweca7S+2JPALhfW-ig_q#Ft@<%30_$>ak}aQLCWtOI*`4<PmvRx3#I;B+eZN9eCvK2^&~<PF&ZiS#SL?hp7QJ>eJlu=X5UtT5dGE@_9($eSASLx`@TX)$|UB(~>NI3(J^6+{1xp8WR^Z2wosZ|U_7R4oeDFuQlEjHqE=V>V?pfGcmNgZ8HstEtZS6(o*=kUv_yoVBN`?lK1r{}Curq&oAhz_<TQ(k&ZR1zG-p=vTi*kf0D;x|w8rp*0@4f9r=r^-=+BbrjUv7Xyw(hUA5ovEl?|I7M$0lZCo1=3)H9P5A^p>~l05q}sedmrG%H8OR`J9FPO$`7Hg=X&lAcyay8mh9;KLwLQtW4P98Q?~DFAh@ePmZ7c{yrMi`-4u!i&1*PgZUJRuaG~W2*X$598U|E7aGmvYy)L@v>_B3CLO0d-E0Qq6EaqWaKFN)6>Zhi<#smG@AU{`2*`hrpSLD`K9^}RQwQ?yAc`}{vV+5_sQv;?;;6fWvlwsG@kOsqa+DKD-VdZgCP8fs4|UJ#;Ws$MC;qCGh+aX65#z<G`=!w7w(opqxdhzdPsHIg2y+y&=|IHiI%mpP^i5lCPh4*BKm$-ve|jgyh`rG3if&N6L!SpdN%Jcd-;jF&JxY9dXunqzsd_-O`-ut|JYaJ!Fk3a=Qt4V51>$Lk6rDP#M;E8fUZ2S%B@Cy<$d*=2djJ(lt|N<hKu#ubm>I1OCnwiQP1EfjRi-0KV`@&TwTgd?U_W9VBI!lAByNZIwA$6QEIwh#@OUV*`^YYr)Fg+2iFo`W||Elhe7lEjNCr+1jXiVEaIaTVnZgqt;`Qo1K><W}V2vFuJmkTL=aIRyjiYby(*OI7b!8L^_v-l?90EPn9pkF9y_9eT2lR6<GUj|grQ1IRR3;SER!D(mf8Gj}35#on!mtbx7c6a<#Hf*~NngHFYq>%uu%pB;0`)x++yI5sW^t8pJbG?E<QHj->0aAeK)O|c`vUDC-sPN4fTz}Dh0wkg8CRV6n_OGk0rHf?@kZfwSP4hPdPADDDTV9DX(b6@{vAAH|&(*+ssUw!7~M44i<8`WmG7G9}o_);w{N_xg_t{;qV!M6$^HJ3w$B#~xDt@O3<YVZM+ZJrX{lVv*%AY>;|Ol@g0oNMfaK~50=meQ(4K}>)naXN&Xin9e@IZe0gHdAz>@Z$0aG|4<WbfH)y)h?*t;?ChO`>Z^i*>`=_@5s*TZok?@#SP3XeN#)m4K+a`_;O1+u`WWTfo)4fpb4W#G7$UmOm7*QmPu-}D=e@&p<380MI2aoNFGX8oRJN*8=+ZL<P78aax_nL$uc(OL)(l&-~oXGDwt<wUvxnr5@GS6MNX_3!AqJTy^Uba9J}of_~a&)>mZ<f1ACWo0ftY1;LPj(gO@VQO;P`6g<a59)r&*wPk&sPtgv8QkUtM2_aJEpD^jJ;+{2@M;0P1pQc--}_Ut!1&vi#-ZvR$P_UaZP!lDYnD-6;#wjZgTP-a)T>UwDr#3}MpQe4w%9jh{w$<Hf?M(UMwGajM%_WslUyTBt5{}B>Zrbxg=#}Hl?W)h5kNKJq8jWy-Gw11Q}!-1qNAj2&o0#r32!^6Vf1$Ci8L5}Tw+}&QQj#}*wm0=v+<Nz1Y><B>Af}snTJwWA1ENw70%Au+VGn=GMF|3wvGcvdc*;Q;?Vr+(2-c#~>RMb83nH1S|?AB!KezCaKbXHkWN4#=0opMglvxN3!GIuoJ>hx|n;*<9<QrRv)OpDyTiTRQyvczV1Sqzc|UGs$pS^bpyaA-yn7{XEk6u4k09-QOQoaOd{QLzAsB#ea0Y{7vC-nI6Se}eB8CF;C4P>zM#qM@8spRsl(az3~fWA9`N88aGMTpiNCm9T~jMWe!;o9mP&yI_Sf`BfVeUk}KU$pkEUF9pd+o2LA9?BfYr$2Q}sjq{52R0j$sNhgyS-RV-7$3G-0VVrcuu-_m~sk_4uO9=Hk#CcE9e9w*fYdVrj6HgF4jPmtr1QQtYXj?Qk8DcdSpxhbtPAki>(7_{ye%`$!Xa<StC8#4!L&M+8iNN#=L!3$tNXIUG`57p}1tGQrtG&xLA=>*(qQHO5m`Y>Qi<F-Wa2yZ>^_IEmY0=o=n(m^BT|O!KYX#YP4Q0{#*ndV*pYYJN-)4pac<9}~e&Rh_Pq@Ap0eHxAF$2l6ONn@D34k3rDyIZ2X#khAN=3G9$bI5|d(Q6h;KjonS_coz(CggHq3JG_ZQ4VW$de<#0F-z`MfTGYAais(EZK#ep!L-uUkD>X7W<5p_xUsA+jHnl5P_6}V>$EOiCh;i)>+lCoO=VYO<jG5<{_vn)8VL1PNcVVaSMi6UX!jhSnKt=a+FdBION}G84#8M;=sO64fDAsC_cA_ID=NN5xm;}>s@ijnv~mX-0RP0amFxO!o;QMlV2>>C~;dDhr;UX5rp#V_0CVjY>=G_@UUMt+j?;%EntS<w($IsQZ_n3gNHSdns#L7UJ=V4B6q9F(KDy$P=KY;;S}ZWRL;b0Nx_ew6ufRP*i=4q&rxnEWs&}+2}@avT|^nco2s-VU#$SOchXxOJ}0ylM9Xf!*52iE=^SWBAKKYN6yh!29!9>WHmzvXdj${ZY&!~2atq?{i(xod>*ajAgyBw^&wVZqf=M(z0V`SA6=+DAOki)qWADl=>jPb~;!c*wKIt-uyJKoHl%m11TwR|JTG?;M(5_<+MYKl+ZH8iGAS$B~0&@#|Nn}AdJf&!?TM6sqsYD(1*()h$2tE=@&r_^^AI?>zGLnunMQb}I04{cx(n88yOTgYLM6Tn`3G5PoQ7+9bv#t)Z$H%?%Unc8`ETO*1*#4Z+1%xgtu_A+%n74LsqUs|P@TD@@Io^AJ3!f0hk2+K~SKLTe5RrI0_(i?7L>E8|&j!poi004&4B;XZKqM5F`k{m$78#h^1~v}w{rOb2@>@US)qw#%+_nVfXcPDt&}z=XfuPSUclguD@mW??F|l;Dh01868DjLmoOf^7%5o=^pT%o|p08boF&tV+AzjyeIS4WUDte$2w32&P&cSjDkvH4OT?|?`HF8x4jUCCSbrB-O{o112S?|`T$_SxUZh)76hL#%_)83ME!yxM;-aYG<4hba+MF8mxJhVPvK8D?zue&`w``hWv=EB6Kb|GTM3+QO4XOMY6YHcv^nDK6x6reU5NkV`%d7)J%JCVKQkd9ap1WB3(d)32$p2=&fv*yF%BanygflWLOf;0&}MOf6M3B=Vb@KbkJu0mE0{10L=V<=dV9yY@H6@96KRKZ#J2rQ0jHroivZ0267WV_8||Jv&)$RaC$8*T*VqyD^*t2>zH7#|_Dai<x1Ivl$O*DmBpM#N1W<v4-v@nbg#esD=^2DB^Z%D6`55IR=d%D#i8&?!bJ;N-9PD?pEmug@(-qovd{Z=o;h|0@P$S>maY=FMLV3T$EH1Mg5G&Mg-q7-7O#_;QBZTORpV{*4Mx*W}_U9kv;#*ekX{)HD<cKR~u__oZ#XrEu$5$d1mCJwr`r*&Lg`TX-qfra`{t6TZC6p_nSkXU7Oq<X8F(K&cDr)zbmJ#^sXeMJ3Cix(ZSbVkE;JyLjTBAdDl0SJ1-IjCWz%Bi?bziQNAQ5%7t&*vW?u#|{<x5Y?VI2;o(@|98pdDWiT}z5w9Piid>V)4mG79dd&MasZ)Le6m3-(pBM|&%~JM`eg814|+@-+ddM{Z(tOOSH8VKyO0540&<ie1s$BQDEl6B-5-i?#p020HnAY0yglr;dTmj3?3G`&^W(cd!SW0sBFl;9^``fPWi_LdXtXDMHeciui8V!i^@zlqu)fIgggMAm(P7q3%!|6R_jrC4?s(%e1md!Lt03k79{C@^<8_acQ3m9r#A+q?&B!A^%$;fJLc@J?mOHEFIX`a{OIHiy*ledX>Kcvb3Zx$Cjxlw^snAJe0wMO;`nHSUEqEGCv|B7{Ss~pmgF+qh*u!4xv)jQ;ec$&-)<Pkj7m$3MJ}wo{)<`Klx}`pYf&C#M-juRXbp)zn>v^T+vdz6^n3B=Hb^lwiQ#Kn$%UdwJ0N-0rZYdDm8?Q>)+>KN?d`R8ftm2nGFJup0-CLh*EwlHpDWpuF)0qqXJGNDpvh{{?&M?*s)O`wQo!JIUIC{Jz3p>zTU-mNemEDeWeQ&r9JxS=Tnhny~?JxXmoVQqJu)B4gELTXRV>1h72T#1vz(%S1Dr8qTwQktSGrrYDE2ix>9tVsz<?PeT0L$G1YD?TFs?eT#5XJHK2CMWVrV9Nn(xZv6Q?rkrFOQibLUNw@a#%JPNe=RR5VL^6R*V~g`g=|=kU-m?9m!llZk)-BPbk}Hc{<0Hb8=f)8i!?QSQI?wX~BQy70L+PmEk{`DV$3}%7H~y7Y-wRb2j4NrL42EzI%Ch{SQKAD@4OBysVL{H!3=!Yjm%EZ~$#LV5E6Ep2BHT%0N<K2KvA?vm}S3GR56;it3qpqQaVb*B)iijK9kw9~Sb?{8}TEPZdq{)a+eVD4^TuiG}t`q%Hf`tUS+@ts&P3VA)1&pG}t<1OM3D;h<`!Sf60T6#Q)jT2m!FN8nDVrUNjrU=Pzpxj5sEMO0Q$V{oKZqz>yQF$u(IEqlKb{zofLd2Gt{s@6ute5(*cN-0xHDKg5P_I9_$?ips7IWsr}h6CIKwFB0SB!gacqZY<CLre;htEfcSX;CAc8Nx!shz87<Q{TDjQgNdqs<K?w!^qdedSR1=PMWuiMMOhV#kOzT1+S&9uP967?WOUID{EG4!!ZrWj0~*~hb>l(OpJOsIC$m;h5hIZjZ^WiHI8QEa^ZN>LTAilY&uf4H_I|b9<&Y8<cPE>!vY4@y0NhlWvZ3FZDigQ!jFIBK5xurYi#Nu-0yMq^-GSPG0#;u%Rj(Kda<2*Fb!dxpD$b0Et}*IJ9SJ6&$OJPv=)&8Vq{{DOb;4T4W?LB$Il|VmRdrg#|<O5I)qJjgwGAGd`@<A$-MpcWsC4%d);{3y>BwQ_T~4`IpkTkb}}<eCozo(U687Voa8zZH#=S@qxXZ(MR)(s@<E5X?l8)@8(HN`=$t)P;C<<!yVM9@!}oS&MFkBZ`0VnZH|mpc-*f-&L3VBU&$;u4m5U0@#zwR7z-?T}C*(w<-CqyeltArb%CshFWO(-a@Im9j<25z!X(hk7%ns#q5`$mbEP%iPWzf*c<zh~ZDC6K<z+^@uGC(Xi*w|3LxHNcT!i0_l3q{-bM4>q+2#z^1843|dKs?}Zm^>hv5=?><X=YlPiJcJ{Q#llS$5wR8Ip{uaINE{0+!Ek{Y}8s24I(sHgsqd|aj*E1C6xT6**vy??cNw$FJ6g@Rp;(UIHc<cNA{h&=b3%)tfB5m^81i~UmpLzTQ+XnQ*#OJi%q9#@=PSbLjQ~Jxnt-0xs}@L#t`g$gf5$Z?tg2KyzGrPwEx;L#s~MMzlF=qAE9ouT=!k_0f`dovyA%v+*|g?kDaBzkMGIte(PR@ydx{Qoq9(Xb=$dX_Z)l=zKrbt-g$jrhWVYLzpiBd=aD_SdmEjD4B0_hlIcLmyzjrg_jB^$zkSZZXLpzJ`O_$){O-5VU3+V<KL^<zD~u1F+2e!D&gDWU*<I}Aknwfp%5AY_$KUpt+pVud2%|29?M~DmM%cam9&+q_P9{h1_qcb%9y$>SYv_5n5aQ++*L%D5OO9<d6n%C~5vf8Uo1bMz=awxc_~1Y9X4i4yEXi2r)Omp@m6#+ZA4(^t6Vs`YFcJ#W0piTfr`O^V7^x*5H4!<=hk2CJ$e2AtRIRZo(jt(In1C|egOu17lliDq6AVy?%FSP89L|PWKpmDy7+7F}I;s>Tw!yO*J4rIOj*4Bh6Rjg+7#K&0s$^jp3C_a8gbRubA_eF)80k2_U=0?Upn-x03K9}JVYmQc?phN=m1rs*Wl33}%>)Q!m265jlTy+FL|Gjk9TFg=DwIF7|Lt~Au49ia?YFaY%$T-pg-ijm#H3{Xy3ZG-K{}UBfm~+Co=f={gK^*Gj;c5~$dF%@>*VDad`JPijx=H#y@qesBR&a|iK!EFdXUUXlCeZB+ILZly0o&zDw4=pM24#N#$_I?L&E*RDXj)%nZPJ0<bx>z3TObEL<%rzC;=i+{g9z>00|@kFc%@CmJpK)oIr%bL4gNOutD;Ar^5-rp^-8Ihyw)`K==p=`FNCQES3&NM3VuO0Rab)7~qx<j^@(AR8+utU>f8Tp^d}{!tr?z5T*mK-Ab1k(QI5mARiOU#|0lCBp%KM#KQUDs9@QAHWm!$WQgX2(}DSbN-Q3k2^^lx1rKsE9q!-562kGJ5&2|17$6oVnvD?61%ipEEyGKGEFPb^;L_ck;UHmW!SUglBAprrQj?Sf>R<$}qC#RFD5Q!CN^;FZBojy?NI-Pb;iY(aXmoz+9oX%4EIB~(R&|u~>pcvxgErLxiHoZ4#Fshh_EV?%z@kW_Bj>D>`_tD8H}=#3g<1l*%l=hL&KI`UMWM^d26Wko9ut?t!L9uoVT8@RzOWa*^2)cZ&zHHMjF)t8Tiu`cM8=Z(tk+p)H^s*~vBH>v^@-nm8aZN>-sl`GN@S!mWH~RO68S$V8C_|0W>(SJnjbhY>_u?jcE8vf2KJI{R=Kfw+ztn%4LqQmp>tf`{{HB#4?lYJ?>(q$v2Z;dmdp-vfuAHe7bV!-98X8`!uE=B#rnZP(s0*znm|Xn()oUTwj>Dx%^R`l?LO>F195i&ZkJWxyTm{PkQe$se|^pEA|48r)B%!4=NPanl%R<M7qN}0)m!JfN(tv)N$rGm1M|2I;dSG7_p0+=py(qD!Drp?b!VtjLgh=}xz)Y7!9p5<bRk)gI!KblVbX2&$NCJ?(PvrDV(`66jSju7i+W+iGzyokGwFzU*hU(Usz$RxX*8RNMJ|de=!HgT5;Qb$uK{bI64js?Dp-I(;Sc>ESX5Y0P(Y~Yhl+-=M=TOFl>A?eik#%$3Fjg&rPKO1Zlk#AW2{mQxYesDYXDKZy}LQ_6HHkY{XuRonb}{ftlppASOT`T!5Y6;KgyEm;AXuSpCq9o3QB@q9h78cCOWpGX+&g9O2<>PgK6-LCN@Ka2r(}zO0|%W4DQQPzoNL*Z^SB!vCn+0)x5L=HKWgU@x|Kb@ta^5C?ey+Fac>vb8+(-Q47_I={9x_*Evex_+t<@XZ>axU9@?R+rQ>8I^DJ{GG*6&jqXn_d#@e!!6{@r8k!&5HH2}Udk8i9*WNx6Q?~g?AKmF=jw18Ny};<5<Jbv_bUKI+)LRabw9{ey`q*XmMcEW(NF#G4HllDxM%eR6q*HZHszO^Tg!*s8nErRTA&1Kc&ZO*us)(c+UCgO^p&1?K`LK_EW=NxHekM<5nbFi|#wdzsI>mS_T;WcrRU>6u`W2&`F^XLn5qoLH4VI;nIe+PPO1iAWzs0CryVn(?JSrn6Q<)d#q2Dc{TuF4Id?uyyny9R4fpnCA(1YPr>YV4aP@L*bFdEBcV-fk?YhJTtQcBdpr~jHgg<+Jq)_kbx9#SYA6I6+EHj1&PM#iM*N9V+YRApI|S+4f^d`wESKA%rxn?_aCMe#X7Iqk13tP@9fEo;SVVk}hWajeKB;pmA@E-5RjHb_hieQE=x!wFTXIO^e{*XBewBMfwzELTV)>Gs-09#NW`otB22W6>u?d8SI8*_oJ%IH>5Q`=CM^gMm{~Ry0FU7H7g{QQWMkmH2&&sh%^c5u-4wlVu|IX&)Lf)o?VNi@q}ULU%6zxfmrc^e5%NbdDZZs)zXC<6ZuKF-rN?@!M^tc<#M>g&lmb6`g@Y_{wirygl|lg*&hK_pc#%#U*HZ<xu#5;rBL<UKoyAR7PW-**wabAr7<5kBrttI2n{k<nTQR8Lo`HCo@t22pnMWlcl$Ok8NR$87dqwNUkq-gfIF(2m)=Fk0Ez-@HK|Jtu6UIj@-Uw_^-L<+0hwkjO{9^gPj^rk%mqp7V32jmtC?qH;_nQS9arfQC&OeC!uw`Q!m)&ZNA$I^zqDm)T#c&2nH2M5jIGY1%?U-3dsT~L**hC*|`pGECZP5K>`$K#!O5+Qsl|#NWYf9Il-K)*vE<to(TiRx~%|(T_`HtLdJ^4Itum*w*^OsjZ)%XqM~piVik7cLpu=dJccri%|^zEN##iL%w|#u2eoM}LJP_KuCny0H<MjV5!HA^WPk{rTv(Fb>+7+_I;eYhmzaxCqFkJs28%$4iu6F@00trhNPGmT0a6CM8P)|nFfBj=Ad3b!aBe>~@W-#Qj3%l!?#M{2CjFPt4`eU}pglrj%*Bdb>|K<^rBiFrz`4a(Q4cQEIiKMDz#&9T$y8Kj%@C9o_kU(KFPezV8M_UgsKTi+WIAS!B_|~|IjL$nksM#q%xqkQ&0&oF<@4vf9nL#UI8x}HXaL}Mo3F*!54O(y_k(INVV}D#|38H7@)4@@rvI90lq(;@-XibBu;=TqdAB{b(W!DFMppRh?$ZFI3Q|Qo{;K2(gm59ez+&BXPy4ez98(#eiN4Bzl_xFwX@eep8Ol|;kGCV(k4Z{C>Cv%^tj?=<mMS;8+g1L{q#WGm-k>_#;$=m?tXQ-Zv4A!<GL;UcC#oKH?z24Z+d(+{jTC4WT`AD;m<+O&`C$7ZmfKr~-qo$z&_HNRhhh8|JL|KI$cRlg$fEDQRsPloJt7wxh7XfQY*N0lgp`d<aEu5rPm7r2YRW*0fCgfu*TiILa;p~IsInQNB1yU^3j=dSe&)JtGxgHZGBkvPk{Euw7-Wy!=7<8q$<)@S4AzMxPo?8wPhixCe-d3k%H|X2`lRCkGbs`;VYyIDk??phl+`gQcIXQET_>}$A+#FzlCLnr7k9VwfvZyA?sJ|SPYfC=SfG%Qp>m-DLW^96%|s_cqZ1LK9{o$-X@{+L_$k+fF-0N?QZ6P<CL!?<M8rVM$*K!pOG9j~ZO@f$n3m)A+cr@oNsc`#m+Yus9#!3F*td08va<H7SZrSJ7>UFW7^%Galn4Lcd4d~1jgb;D?YNlSX2ow*6{+aIW06ateDljObF<9v5&h>Zp^Ww=aol~lU?+Vk6iLCDky_C4P?M^dt`l<8vJ)O_x%xLUb;KIMU>J_7N;)Pbod`8L+}4|oH&)5P)nIieS*}Kg6au9H2@U{&6N?K4(I7xjmjz<t#l{zj#F(c=X&8pPFfbLfAo8kJ7PTx<ozTX$6TN>9zHHYnLU-Ho`#Ux>l<s%q_O7n}vTLW6F+UjE=Pewxg38I1B*sikCPlv8_L?#Zqs$DGUF=;Q^?W)Uio@whQl}aMvT1$o*6?~2bLwpY2GotGBBGm+MK+2uWt2{AVs0skzi3P`nUjr72jp?VLFB5E;9#;01<o(g<+95gz3k?%zt>qq$?Qxuayvbw5ZT@vHTq<lXqw!z<Idbn3dMGYm?2c7u=2)K$=lWw6XfmjQqv@&a79@b3S&K%%F=$%)muxs+k^>QE51envAs-6sCM~lZySK<Ff*g{+YE`AX)N@JqhVCWoFVM#YO*M(G`Q%s8UX+R0Fyuf7#=1R3B>VeIGQC{oazVkfk@QL&m`1PDI!qu7zH!X7-o#n004{tf&c&+NvpGUwrTDHSm8-}zkV}JiTSW@hR7CwecGP(YDOSrBch7RvP`=QM1qQ=B)#|Ku27`wQzJ8|Ml%OVAruodMonTpm~O&^l8npBD;76jRU{YMIRR}l$yP6Ytk26}E7?-_$CfF1PV_tJ&;gi1lajSO(JOZapz7y>s$z2)t|1=mLO5nE_VEaWLKt7&VddZuwV<Gb`CGF7KM><reMik{98bAfig-)Z#k+jD+QUO0Mr)%0=?Z3KA%QE$uKTf$6GlSs`jQvaLa$Q=Uv!$Ni|_Qwqeg-~k#BgBoO)smm};Gk9s1``7cvzc-GvHCJ04MK4JU{fTZwXjg2o91L+{Dsj8<)DRM#^siYm78pp+aiiv*kBy@eco*a^HO6SgZ5E-N#Xmh>;eLc(4p1%4Rd>dmFEQW>GXMU~XX2mIAC>L1#=zb!8Env`iCNk1r!9BMBhdF^<`kT2xvg+&}e#KE;IkVg<YH8+<6^nokJYVI3O9@V0RYwx{sB47?C==?A;xa)&2E7C+U&6T<m59b6oqUgdGTpdC#2}3Q2d4gIa1yKd#NzVmucz>?TapM~^L~mo`2EJS!(HpnoZ(`gD;qW0=9IK}S8S>h*<$PY&Ev|G%S}&gY%6_dVl>LhU{T{!b*i~rW1iJY4-0&<(k*p{GaNs*-Db+qY1(9YEG$dUcYm4(zZwMU?pxMx_eF-R3i-AwW(CLAyH+lp+@qOSE@WuUwY?JtaIzdfuV`H_|qWi%UB*6-y%qzS-A-Tn{p@Wel<zjr2t|B7092cGnsme0RKRWnKj@#L_HIF>2INo2BR|FwgL(Qg>kv`=|i`N4UY(tJbAQ>0KkU>JE2OoY)m<yLmNeQ<Y{<V}VtfR}<G>c*%>7eHg7RuO(^EkImNG0roC8d8$s&M5IXK3|0bm-fQ1er|;q9=wz$3hjgPc2N^c{06WJ1`IU^~oRSufuf$q#|T9|FOkGB{g1}E+1k5y=<!d@e;_JTC&iVxI3XqY3$Q2n=Y$;+8+DI9t^uBb0XlN0=hwk+Z|<)@#0-3^-QQvopYA!+4So3@N+5Qr)|G}Y2{X|go!n_Te$u)j=}Z*TzUXD4~W@mq(=P0tDoQXFNAOrb(J~qld9}tiUIV1MD00W+B*XpBn_-(seUn_z8_^r1j7C4k<g*D8=tIGuf|foS(bV2lg?R0p13}wK}wUqU9cjDZ;~qtiLuk7#I7igp+#x`-2qfU=$58SF&FskFO|(Epf9yqGSsarTW1KZs|t#d4;GyX(BYbEtp%H?u>Klq^a>YEmd}Z$19~Ymrv=0WWB4ml)CkHjmmyRbxP^SkgHRH)b3*%PZ(3|2#by0k(%i1iNfT8FT#yus1dpTP7!vu28mr7nF~GiHM^uuU>_}C_H#5b&3_ak+aX{|It@ON`kR9sJ@PCXUL~%=l>(G_3VluxkG0k*oxL_Mm*{d-AC}Qx=T_XlLAonyfxfb>-nRb(cw+29EH`sKJf3=Is=6IA)RnZ}@1#W2cssLH)zod&=OUjizs9r4KG-A$bfqbeAoFH((!_v0r9W_o9-XGI?H<bj|L7Ct?gQA2*;peeJs;AIPboIna{X^`s-Ma}ZWEU+;>5Vy-L_?DIg{hA*Bk#CM?q>zr?5otq{YHUyH027N<Q;$#VD=<B$Q&=QhEPsfbvyVe?7gaEjL(HYaRhylLkZ6@%_?h8hFaQ6s9+dVFyyEXrw<$nN^tH^92SCuL)6HeQ8hBsd;l0V^&$m?0OOm;h772KNvH<|1v)x}%^C_%J#0IioK9J1u^<`0YlW}BRyZ_MChK+@-{^)(7u;mpKP3<mMQYLRnvXuXB7%7M%8)W_O0^Q9MBeFRkmeuz*~dEsxy(wb{HkUk)(KzNu>n#*5o;kp6p>>Caf#X-H_AUQv@v+{@t6MI`HSc34C(FIB51nM>TMQU4LE@xGfK@c47BK&EBjerMF3#)Pt4PcI-@$1PR<UJ3RXp=G~Bj|5GdRQt9fcG%qy1vz5~o+LEr<WTgvb~$8Mn>*{HCzw*Pwsgz|Z_K?SvT)b5M1AXlw~b)nnWNZ}!b$i6Ym8^u*c`6)c0WKwi#{>7LG?=;12y=2~*ug|pSXa;)dK-U{>dO1^n)u=#k5}l#<5}iOSHLl^JtzEtsH+c{fykv=TDXARdih2iI3Q|H`i5U{B#h~R<4uuJJuIfdCJi;TvbfCiX;lF6eSAyRI<w_D;fhR%4Hci<D^EZ92OqyspFsh^~ojy+w9A8HP_HeeZAbhGLl(_t6{|V#=?}Or8P%dx|48q!@i<do|@#*g7d%|oLXB%|W@;%k=aA}S5y&l~>^hqg4Oe}-!cL8aWK29e4z3JJTibAM`_fr!iJqWSj6vwbzF3D8cdR>Q#f_Vefqae}UWzd0yZO%ZCW|T60wnS2gt&qpg`o@!?kUxuySw(0F|73MA&@&w{*Ib_Zt$x90(ry8n5hS9YE?CnmqSU%56vyZE+9(X*)+MEIMWiv3`~nS)caIX_f-{BnRb4I1ZeDKYS<K3;T2^=FMiP@kiC?%vQ|&FDMH;J%CBxl5hJkV;8MfIKOjw9SP1TE*efC?M%)LU*y#z{pGl$=2p;N%sHtk&a_h4O+&rmBCzet`}<bu|WniAr~HmBsZiH(ztohG(MUMvOoHRsq@sC}J-&Z5}j#+{K`yM3-d!)?d)8oqHnLRsw-#WaFQT&xhF%5K^RaeheC^n=!h#Fuf6SCiw)jqXRwy(TY_F~;Tvj^^qg53c_Go0O6QE)gh<Ch?T7LMYu3-X0Ucp+$VY)nHxB8wE9aN+OMYBh4uB*20ls)_kGf>a0BcLaal6qE`S4q8a(BOniwbW4~RTrt@g5+eY>#O~FPgQ|e>d)|<$N=d|nXx*F|Y#Osyyp~>>dx>}|noZ|dgpO~=8Is}!Tz!Xh4g3E!54!Ja4b<~GcTlpkF^lDm*jUC&mi>gCaIv<51b>GkLS1%^%J7^NW%XHR(7|n(^Q_m@!A3~76vej=E@~D6ULG7hT18!3~$nC2)zm0U@u#-c4C*ao_PJu%#pwaPYw6#2?<6iUkZx8;K(AO~14rmA8%uC*R{np^XU~<a012w2Qnd$DdKf~BjgX)dAHs+7zJ>8v?{!Rw}Tw>S_G?<Q-=1_on62waY8;o{x@hNAb-hy266GCP~<vWr=hlH#olq~F&5j`8jAn7s?0pnviSrV|to`~hN<)km8=W4WBb>9@Yb+|7-<&8*7_~(~p3DwIKXWZlynib%AbPOs88MOz+KVt_$jHJ~D02EqK!sr(Zf%n5XDQV6n5tkaZ<n?i8Mv|utKLKe794qb9baR#1;OuoGsP2qY`V?MTmMbG8t-rzsDL-pX368*srLk;%1Nle&(iO5vd#zyN^Ou5JA^l{`{&3dzlk%<@j51ZZOeB)~u;QNpWF-c@<&dc`6EC$=6HjyJ#Hd{{jS%1NKkRJKMJdkI;en!9KzBWFQJt2%hOYw$5S1oqq5bpE@x#c#(}(_>ZG@7+^5VYw<6Z^{UDDl-rs`%ND<+i<-NzXqi$oUSfvAhty8)&q8pL^X)|7#NK?Q<<Pa?WW4bWqG0KbYLX*FgqzLQ548Ae+Boce8wYvekF;#p@B3_+}<6L**Bk`DUVz~ljWf{6H3jF2jiZQfC`V&|UV?q)lf78ak!3?uZ|<*Jex*Do+<zAqOaI^Ei&Mo~<-`0VrmuEIU|^0%V3U4EeAu5EL*d<=PNE?Ru{Duy!)uKEFs`3Yh|#r6J}wY2{HZFs6Q^3Qd*fL4}Rgk<x30m$<fHHAP@<+UNrKW_4wqNN*eZh(s*g!XNWFFT<eedl_0_8%<pKbcFqlp}tU6ohmdm`?quf{Bh(AVl1~8LC)HK+2lG1QYSn6&R;5y5bYMx%)|9s>&6hTY;B=-Y$QJz>b^n8qN=a_OrPV)(Mxs#$^q$OgM01cds03w&{<y^z{{-I+Ix#<@@U4a3Jy#-L(0o6;fxGeEHj^_;p2YtThf1`^Bz~lNG;^ky%}OqK(O(=*ZYdSo=OTc+KR`M_DLD;01_cZ#vtK<dq@QW$AQG^W$sI%Rio6JLPUZK3G#h8y5FEhw#UU0hXJeF~Q7tQP$E&re@jIdRSU^O>yhgQ3yy699eS^fKyw)qLRM<<=GNCMMOeyVUN{Z*Bja3k1JqU)VuZA-ZY*1C++iNT&W^-Ekg?fusgqImU|(?jWh{MSW8jKAvbePkwb5$X%q(gP!ox;_n<<=FwSZakfyOeWMe|1qzvX%eBg>o2(~BNc=ExTYqr;b2VMGw-k0Gi651Cm%wP;%#HhB=H+|<c@Quqr7>oI4k02!lpM~dy_mP5)RNHH2kOQqH-#JCzmT)pDb5!MlMpUIEX4vm$n6D8my`Ul8{yGkC=}Kg}@U1JKhO64=+wvU81X)m#;4t4Dc)(48PV9Xz*$+63V_TQVl!;&y(p!2Ua-EA?H^)RqwjO?yIF32g&gg>msHlE2!|%z!OCK>}0sg_zNs%lk&Uo7y5^W5;flzblAfJfh3rX9FK+7tYI6~5jJjk3rYi7$7A*=*Q>7@h(7yvCB$e%kYJ>=|*gEjL#!aN-e$NH%#E}s${ZEzGP2txIup&t4hfzEBGH1x@qy}2&4HI#aFx+)i|Hh@vwZ;wp+A}9bJ^oZ8tt@UTuR&u2~abjB?x=>;?Ch%A-NrjBmbB=Y|9Awa?Q}LLfw^p|Z03@x@2_nxV4eF>nuKnU#qmd$tfNaZbQ<$d+NgOvuMt}(r5691q%aPI^G{8leK~6z9w$rKV>|MTnI}}68p1nz(b$fg2l%10l5e}u2`L)D659GYFOVB2iSq);S1l@(`?O3a=XY&Eq*BZgmo9F}>L2nmyF*Nc7E5og6j=gOFD&S-0Gh(DFx@kaY-kr<`G9mg~c&__7SBaKQ2Juy#f(ee`W<KR+qaabmm7$9qP~3s485kti$Tt>$X%c;bL0BsS53XT>c}1_qa<GNsb989Q5Z{{v%<=Aw>eiW3i<YMS>hJ{E`U8TRGj!oetsR<V`38|}Gh$(o`X_L+oiRv2CU)w=CPn7kPPz#2a3tytBna(09BG#p;Bs}n8*j*bYbcXf>R0$7k?oG?@3daSx5GRmM1ldwvJd+JBERr8o;hgVU$?uQ2saN!id0d@9C<7gq)lj?WheWTR9MUtqryrp0XLo|r~^TDW*)mA^Q8ajWf>V)<-ECZ(JFesgm{a}^^Dxu2Y-;{&K7PHh~Zn3*~QRI^jSj18I$L2LdD2<hd>z`Ntg7IfI05Zl7ygPkimnBnHg<3Fn3T98)HA8a9p1j$=*LnDbU|E9I2vTdi;sZBFpx`ZiwfA!5Njh6Y&v{m4T%ok1~bU6g4Yrhgo7rI(smZ<I9e4d>}1VBd>pS`~cQyzvIWD`L07(muAIbfyJ=J9u$-!s49cI#q`bKA@5&|og*kT{$`H^yc>PjKpiXa%4)QJ@Wy|o+Fd}qRB;&$U+h7=GBkku-UCM8nu3Sb<SH^rHpB;n-8v{4F#twDLw<imZ2WAKUK})wfS5`p6ut?^V={F{$!(T(LVkL3EV&7Fb1EZoUO3{hW|=yFIQ5m}x_*P$@-hnfM#u3hQH$w42y&3z8S61gfS>NOy=xkK)`F9{8Z0?8QU`U^AZAEweUJ}Q@M!qXWDwTYN$s3%m8t;#xsm*|Tzxf!wbYE}3+59e_eA!P4n<cVyIRmI&Ofxy4>O=MO9Q?yKe6zP9s-_<Ei`~}wEc|eq3t+8(0Bo-Rr!*R<@-Q5wEFvbpt4W7Gx|7G2QeRV8)1$-G+i>T!N)vXRW>y7aaXJcJX|V|tt52~HV6;68gZ;($w>7H)eV|Iu?jlr%A&lxA|;c+8<Td|KhX>IE~<jhKn%8xDLHOUdugcNJV-Qr<nz(6l2_?vvN?WV=Ps8=y^}_8YNdDjmyNNF9&s5}rq@AEw6w<)5sO^8*SxY*4l&7wHcP_Z8<ARd$dC10N!fcKn^~nIhZf(3^L$3SE&ai$U5yuT|11nA%Ag2dq(g0PtVEDUIgaJQ?kF<Yy{M>~8kNCS%}RXJN<I9&h%YJCoV$dxYE|;(DCq!S<L%RkeemTpB)EUeeGgQ=B*{n)y`k1p2m8%yf5e~-oExC7s}Lxbz-JejrQsc%`5_DEi;%y<IWvJ)<B8`F3F?L#!7F4uPxA%I@buSJ^RuP%2@mq)nCO4!reJc)KDJn`Koda~L(Kx|{8B<cRFj{QbS3^*3)e8NYe$(_;tp_mtq-qsTn(OLC9^L=XT0tydV$LFMJSJXplWY$UVh1nM)&PF`+DW69~+SnOBy-=kHgBkAK!ChPo)^?H<TCi83JV~vJhxJ++j<WH0LtoCc#S(*kb$sMQI5`84$hawICjr86&#nW6hXMxl^Utb6-yy(XQWws^g(!k+$ij$;)3H<{-L3skHpeFE5cWz$#CVO@-vraRX7uD<<aQ@g=iz$;Vhe*bi~?Dn@3FSHMdFGAIsLfu2os3kacs*(DRAy_yo`Ww|z2tnr(P;LCAXHo!Nl!mO9$7+Xq67l}#LipcZ^jj>k~R^uQ)4}>t9XcBNTq%H%|trN^a8WUTRSTu$!wtGV!0)?wdVu>1t1y_q4pfNing+sh`8HeOO6tKcVZb(*=dlamKM007YWt#Bv`0NrxX|$7SgD*X+BIQLQSvP0rc|@32tu#}Ytl3@Lls|bJK!q)Is)}a#^PKm@rl9w*V^#G!j!nnH{8l+sghl9yg(lHOk<$52np5%dwS2%0LZuE_$X{ej>9syle;ao>`jMOHT^c_!7Po@l5hUXYN<{<FOe%9_5t@QCN=*-+UPkIK*Oof3hv2n~8UT|JP8e(0g>_CHuf#<OSOaBKS*~G(cA3a{BX#KTm*<HuKV^FWZGnjj3Gl}~69eK))-zTx%w|a$HUV4_7;cKtw|em0H&nh)l5B+?cri=E5aI{^+vwW$GA$*pi_S!$2A79ODDXY7hhIdGefQD6Hv^Dmoi{aeTO@9f!}~>-fiX0g+9#I=ku^f(qS@TD`;E5<gN@;V7Q;NH?apqKJBXHFCe?8Z@D2XSl}Rot_GVM7Qn$?uCb`~&NhSxPuxMy2GI$tz0>Z-~)Y47tZO9=P_g6#^lR}H#>rU$bcCGC645GU5Prf@jvw#sY-pM%=sqjtUJ|NAUK4g?=t#jqN5V}RHLmP}5NriI#@HG9t#sbA+ngcH7A9c9M6FB8ylf_&|0x38kJP=v}zkyiflDzk-bLTL<NwX{l1r$ZXRf+8P`fS@_-1QlmtDVHuR9r)9(Quyl=ewOsC-hjCzUqunC|Pbk{HT9!ZnVg;6T4&O1nN6{{L{S_!X!0CC|OHK<*Np^j!q5z=QdxnPV5L4>LxBF>;yho@d^eyua*7fku>;!2z0}=J__ENVHDPbP~ec4s^z@r`xA<+w+)7asP=EtfB5(9G<t??N84T>iVp6<Cn^#%2&>w=WaMY+V_SoC!)_vM18|zCqXwtLnF}S^y!~tOv(uNeLO?22uMEozNA`ZbV}<X08MX3BtP#f(dZr?(9|A{<;6joiFik_OMgThWjFz5$u%jaT=3FDUGH;5Du`0!#xEi`a0Y~19$}e)kd}*XNf3Gii*->gFc}qA@S%Dhiw1jmMKwv_$su{mGuMVvYXa^yl@C>eqFeGymLQ)p7G=s0G)wk?R;F2XhJ$pmT2Rtc{>5|n=C8tRYsbJcR)+U{8ed2Y_fGfaJXJ{)hD5seRlLrmXWrV5}@*XmjxVrZoUeAKd&sJ_oc)q1}lt`TMTkAA<eK9&4>h`y_H{|UgItmr$bhN613E)wRzfVxDuXl0W^n{6A*MM`|zSAi}0FSXz#gh#-tdKm5-NL{jXL|iY+VCzf!qi6D_t(e6LgNf@VTF#rJ6X|}*RLT6mZy#A?Ir+a5@5n1`T~0l*C*txJ$BacRWpmWR$sCHw!N3h!6v)}lfYKUnnym$p4t}>;M)5Mx${!$E|BJK@EaDx5?%mzw@6togB`!dd+L+6wE-#s9&S=YJr=OD{%jM7LV42ICM2q)No4Vhf{2_svt614A}6|40OtKB^grY|itU@p=vK&Y`$1Fm8X}@T<mzauTyXfJAbO2NI8E43ToELFW2eEdu65+SPw@7|mp({|7w3mwcfzHK<%1S}J#=mQpf;oq4mprM$QCTh<pWSJaWb{j-7S?}g|kC2rP=*`JT-Y(?bt><d9aypECtY>5W5rG^O~{r9K}UQ;w1@+9=B5vO_Z)f`?~JPHhG9LhUa7w`v5{?QXAj2<9uU|XEnc|sEvt_43j^gtCY0B?N0umPkYJGksMkcz#Ybs(kyryrjRbZ*SZs4d%<HBh$CZmY#Fh%>?@_!Ht>AwW3>jWFejz9u$ZVo(iMUw2~vW4-Ry3jrzS7#Rr~8p8&#$JASx}?vnRj9+{MMotj+kgf&@i)7O@?WPNbBv5?C)pSqlM0OF+R@2ya_(D%vsG;>8`f`ql6O#JtAqp9(mGn-@b>id`6c`0WVD7HGJ4BMb;5#*XkhK<?*hfl-kmnw75SFs18IxU%$%l^k6UtbD*OtC9y0rEVk}xiczy5U*hjI9WuGDoDUrj|e`DgzU`3dAt5#P}@4VKeRfhEWy~U<C(-b49H`HL|2jHAr9lP{0AHh+^diYkafwRR+7_@{(dbaE2_McC$9m6Sj%Duajig{p-A8?^0kBa9V+=wXl`H|h@Bd_Lr4eW?-|!iLov+Ua5yzGtOcU@lydsLv#Mw!7%lRU9FYJosctukNi(fG%guj|NtE`s9@JtYP4Xd&0F*a@AqoH>IxoMCCR#DGu|ukrS7$Mg6`9Cp$4F|ek88?QGnu8SO=vEYd4i{{GTe)8Hc;14)C?m{-pmRwH6bWjB%>$p<eHHtq@B3F!I1W^-`?9q(n?tURN-3+OLZXTAgNu0Yh7y*!V0r7V^_tLWSX3r$&K`^O`ZB^4$Gr$gHuj2-$_9xkKh-bCrY=SGTvAHJgCCpC86ju!XX_V<|WIIPqDE+hdmCGw4)xmCOfbOpdE@hdiaN+ylXk?r+hcRyOr0|bwmD6ytI2%2U5~CQ4=>-NVr?ZSh9oDRiU~0)8Rsodn1(^6#RiO?u8x)fVXKCEpfxi*BJFf;|x<PKxJ42S64cn>J=VDM;qCFG18@7TMXnGQ6PByo566-?H5m^PyOyT5EWDBO%#$*Na#onHnDQ8q<-%pz&_2*v6TIvA<G4UKsdBezule0tKk41G%{eejvh=>W}G2TFBpg!h>xPism%=}6``^e1kXwjOs7bZ`0+LmJ}}TwJLq8xrHZ}HsK=oHAA^x8dSNH)I0lOi(t46TXvB_SkWEXONu2}vU57X;<%Xw1eR0IUvprUiHO`d9kxIiW(Pai>GI<8D6@zMaxI9RfxA}ZVJpZ2MGd@0}CkF1G_QIE|{IC0>{zLp|J<RrzDSkw%1S}VT$fEK(FEk@qbocjro{cXa2X?xvwZ@+)X;OF{+o^A(oLm^t2{s6eftW0=#Jxu5r4hEymzy$8_x7Lyfu5M;S5y121}1!u8-W85<YA!&tqU}{d_lstTPCdOv7rS}fB_9)xS@lxzAY&~8*j$s>(>+b5!5Q+747qHfM;f}Z*Tx3$TZ->x&?jAxqC^5rjo{?Um%&VY$K3l8hZM|+QRu(Dk;^>G7<DH;nkVa1rN~YAEr_d<;r%E0V*4+J30Xb$EjMx>Pe*_0gfgh7o;5(U|97(pH`s2FM&WG9jK0r+>BR=D55?hrJq(QL_5b{#fMH_n%ma`UY$T^!lMxjwSn7I&OZ*aZ6f_m7t4Veh=kGAPAw+rWFa|?#H48rPfX|@%^$Gb2e;u#>n`-1aq^pdvP3a}5)-2Ot>BchWJ8gOd_))ZHiqRF>2LHq;AZ9oog2Uz_r==#t5-7KC}B*KLeEi?OuzZrPPhcOYPf9ey5zO=-<0RD`aRERDt6e7$g`!cF=nii_ao^udO=Lg>mq%dfX^y-?o_}Cd$EY>ceu?y^Ye!i&W9>ibgi_eV0d$z*KqB1Y*B=^XVDAff92nBS=h%T&~_MP3XY6=V8T%J#Blri_CDB$w^1O;{Itclt=W`h+84;G0f7~20E+J1$5=)A=UxkM4?4-!;+Opn=F*N-CbdS>8;*RCgm)`Ml9S^I>6bhn;SL~FVvy{UXPbsGgb4!-{tsrBkfKIHh0)SOD7PDbCW-X2+XZ84g0Em{Xc68Xt&FO^E5BXQ1_8;vzGNI$qN|vl@){$mxSh3-r05s7ch+6g|Gz=3)vE9I2_9JKmPJfCj&ZO<k7=`}6Nsk7L2Z;9^{J*O0uICmrIZ^^pbSSRPPt>_gF_}Sw}n}T)c6ZRW{|dV8k)^+o`2Zk#4rWGU`$V`y6obs@f9+~@k<VM>)_jLUA2umyeog^@fQqkIVw7S2B{J?P*2igk0bI$Q+y>Sm)5U-5JdcgsuH=Y8P$n{sl{@HD0CG)c|&fB1MY1s_&;MVr9`!?iCJN2kf$p|0=zGRntz4}5}x0f|ErNciI^IFPlX4BG<v67(=*y|tbQs&ss^&#sDTNpI3b+r$ms-%R5)2%wDPpjrz-mDUMKtpZ&l91++VhFbv@r2RTU2CCkNwS{}l+8u+6t*J2Qfz&yp2{XMG~_%j<#?Fr!AfI5tiXc@>k&r`IBkDiW|j8DNUxps71w6)L{vA{2!|Pno=bFjjU28a;AZ4TQ=1V#p5lQquk|q8G+fgko+%1;ND{H38ve6cBKFD!79MK%T7l%`tmJ1$%}7wIif`p0Cjt>#C!b`nmepvgI5#1hv5mcZlaDe{&Ax&^C&E-{@o*@OPL6gjkxf2eop#QTP2!8)FYoHzKys=|-dzzycyW8PsgKY`-zpPyyqzP?fBk?8fbz-6#ewMePnD+Tj})I}02KyN_mJE3}CU)nr|IWz%n1zwwXXA(z!>4DynYw}rU_BLYmnm;3FlAO_r!IQ3Xr=^P{~Y`EmPNNRA{kcq}^@CToPjcDqs>r{1hPS*N&idrdO<|$YyCd5lIUAI}?&TR(lOtcD#1(in4gVI?g6CG6=aHV07qr+G&+>iPzUS!@M*x3gW22K{5EE$w%^^t2rh|w?`$rxOR^+bE?v~`6dvD8VudyKE=V0JsqZzEYb;|UTp(ZRNy*VZXSIV#N)rZj%c1;7DQPq;UK+yL!EQaBW>l@gC^K;Yq^3A)s7$`v?3iU8F-VX+LEZJ&o_4p0K~u>4F=2gexSNO=EXdL<YnM6(ojdzdqakYCBo3qptd3L3@@(AU9?6EGN;+@<WIkV*ym3B}MRP8kqmdL^*%fZ1JRW0kM<%;%Xa8B>kD)N-L3d_~E4z?wzvLy|CS*nixZ<+ODTcMwa<#cA^QzdY^b7jH`I*tX@T<|zKq^KQRW`}l21TAn*7rjI=@j_kCgC(T2!`3@|)H$_XkHyJvJ1$eI?wjIL>_k3avd&8aLx{0;KC7-eys;0#myHqd)=~84c{Ld>V6-@k4c~!k@n#n$PO?#juSOj-AHDfQPn27Y>EEHzqj`0icGNjKFR&7nVwDXn9^~eK;)648Cr|Q&>hzuc9U)=yxq*p^#$jkSAI9E2kZJ3!u?i!HyXOaFh&g)%k7n520P}{FOFh)~B2k9Z}b#!Q>BQ`WMFYq})qxOWc*0j%>yiOfZ#50z3Y^!4xWgIaUH7f%8=2}CTFs26gp0d-U6Z9ajwo5ItD<?R+qB9Z=Mss@!xwCi3(eDcKG4LQ38%8Mg5WA5`Qo^h53uh~caX7~!^;I--K^2<-n_Tz{G2ylvV&#mRwlHMPjSAVP|3=Rgw-7C&)aJiNVX-0j%``~d=7&`TdfFv3>Ikl)5<k&EQIAM1iRCP0P-dDmRjg$~xi%DA;aD^2qvW^pVQXVTbMC`_)--Jwmo<e@TBzEHYZ3}u#&ObgJ-ywxT=VWD@767XM6`Z;buSY#g|G%9f$8rjlhn4gpiG;K5;Zk4VI?JnqD(7(PtmKzrwH#-Dbrd$_N+G?$R&abjniTxd2DksVTKMBLTf75bylXl-O9v;(!glf62rQ`H)#3999wky(L)6G7jWnbdy8rglccno2_6Z*CTwh-Fpr<tSE<4ekaI@#0^(~d5hTtOHV<PFrNk+zzwr(YZdX=VdaHzd4u&)a^Qp4JfUOLdrqzdrt{L6!fAl$aF=%uhUW2BfdJycTboZlK+c`F}(bIMW?HX$vyv8y*>{LGMPHZsS_#6g=BO?uJfG`=kP9^q9gY*XeHiDV^dWP8QtsQL|x-00?vt^+Bq0nucQ7)bW^kVud_%k1~76ZJCwLEs5Z&luP8+yZ?6Ld<)Ky7reJKRF1`~x^Gelba8VFhn-?i<Z52u5Ubt?yofX6lVZMqX^lA{S%DvVmcI_PgXOC&!GnJSFCZ?f4RNOhI$4e08>LB481~Oc&cW`cbDoSKDmY>Yirgj7eX_vDQVd5kX+OAa^}H7bgBB9-oGIi2guWLH<~M3G?$0m@(nUb)$sid8C#b?z&cLY(;`YL0tnE_6kAtYDE3HaB2W_kZMBMZdKFK5bKT#cE%5*jcOJO${IH;U-{ms=;N7#I3{iZ&Vvxfh8?!K9!)SWa7`tKMubYX4(T^ZY?eiokt=GltkDoCy}gc;ws4jWNw;D@aXqld!43W9mjs;iQ$<}Q!?(hPfVUw@c7E53r{s=99JZIN1%wj1G(}>O<S_5uYu+~%x%#qIlAG`wRLSb{)(w)h*)hyWPE%m5tx<u0fp8ePDgg|PanBtqvSKN)5~3>%02)%zS0Z&EW~v6dLa4eDyoH^ypf$vvinBKx**$CvHqsHyj+zx2mJL<_uMwB33+c9<V-Y7`(`<Fy;DNcR<_(PDYC%S@4-4Q!&e~3#gAu-V4F9LWuo`a0elyJ%ub#Fx?UdsXAysKq8Cy$b{tpAc{$OhKsYp%+pGos@(^h}`8imjo-<&0t^Kd^M%^Gv_B?{Ssx+Igd2R+&<o;8$30@0eVr=VGEt38t-){GUty8rmQHwnI`g|+~)@7gXVWWO$iX3te2TM{6LaOs8UhKdGXw8VG^fkFv9D4g4w%Z{O(Q%6HAgLtXO*kMuiek9H*yz(pUXt{{h7t{;FPD2v6(*KMv7NJG4{_hF?F|`U@83Rve4=|jC<SfwAijzu6BslcXG*5wiM+WkOBkCg1xDeC@YJU@O=+i}d^-g5-y!BCs1w<B+@6%J^1M<Nq2D&Z{06Dp$A}yV7^J%0<f=mW0hWxEsuX+`Ikc=O^-oFi?M4xg<1E`ixB{!X{RR$gcDV(}Ef9Le=c|l@Dbj;(UXzKm&JR5k!o)&!~d&lH5e$tqY44Jwnx=AV7m`FGCn)UFeTac}3=^*+FY-~fJJ7CMi*7g|BVr1r-i3C7Dc;w(U;>Lmw0T%`p3;s#^Y)Ot%2nnX1##0?kG`hrzAb97aGRZ7QHTLBO@R#R+kw>ty?o4qXh+7n%2F3YGB%|l>J=;Cc5ML#r@-<6<id>H6KxM$udU#DjIO34N*u?Q$_?K&}`9NI}6>48BIax`P1Gzqe=Lva*Q#@FU<8QoYLsO_1N%(j>22sGmkl?R|u66?a-}(M895%lr7&aVlP*txu$d*a>*J1hq&5hi7CyMuum;FLLYSdMHLAiYMlkgUU*o;VVkn|@23M$B-ivs~Xd{7$^_C1XbAfSl8kS{K6^iwWuf|FdIt|%$Yf!jxDjMfSEV5Ejq51?j+g@W@_cIJy#VLQd6HO{W-(r@S9ODMhk)$pI5=urHI30+|DD>+q|=pZ7z_`aT;=ZXFqJq8klmTj+Ns97Wk4Xg<5G#^skLbSW<s3688kS50Qm8j%-jbWEVYQ&knm+p%}#kY{-8_1ap6XB9&xC@=>v*DD{p+Rb2T&3^U(GcBFHtuhqM7z}`lA&R<Y<;iUqL)aqh`I5^VmhSs7{G@IK517Yn1kUYl3H}`U@1jH9{s2Ho!pvjvc)vqIJYpQipDw=m&(=@Q}n<7f{~>Z=EPX8EG!2Xs4crP14cOvIgTs&=WI2viW@hDAHLVADCwAXuhfNlD<@9R%{KxRWOX70Q?M0$7ZSfn$;VZVkt=J?ek|H)nn+44vjo8El2%nQISyt~TZyza`?b>32%iI3N*pPOrZ}>p=-o=+@`)YjUqp$g{*35hL<-`tGT}a(ku+`Sopmlu6nts2;xnnKVI7Re(hIt=V804UsxME+)c_lvdA7T)^8oB#m1^o{JGChPh>q(yci8VhZju!c21-${I^6gjGQ^B-BC;XwFm^q6KU9(Z6V3Jj$UBB-T@I_q`AhQvB42pl#NMxTx$HmC_j%Y0D4DU6H@yw4%q^^?(d5ncEyi}~c-e6yqC_b<<7Z$I`qp6kaxEc6H>6}BkWo)vky)jb!z`v1wN>MweIq2h32FlcFVhB*PAnX+XJ3Ko0Ig%ZY~DfI(AU0jVf*s`X>?UK>nD>_9Ofh5!>H2_gl4E?VMGA=qr^o1qD4Fd1hA<Q8DP$Ux(f+MifGDn5*>df!%xstw$li^dHt;|b5bC6+{yDDg{wX_yrb;kc#TCRh8+>~OzQQKkYm>=gcKGRN_|LUf%N1CR>&^cc&lfL4hP)7)W66X5qzsWcu^B?B3lx`F)0B>8WP`LL^ko?`$W(*TaDC>-r!_TRv2PbjIuRm#u=4qECvwmwbkUvkpn=Q!D_@o)Z2PW;BqP4WuaZBSQQzAr;d_Hgab~~w&~x%ec*CH(C6fXw@M**)yS*)`^7<jKD(n1Hb>azXV4?}!A?SUdRLSOka#$LQ%6#ct{QvJI>_Sk@eu~XhIB`%EvM89Vs}UWY+4C4Vr5*`xhRk~P@Z^8y@Uc?3|2<Im=;s-F>6NR>~4EL1@W=+E1hfSb3TGW;F1!!n1SEp`%|Jseb7(j2mdBQaOS`m9v++dVF>F{0$+u1W%y1+!v%EWT(62ksPhc;J64^LWfNMqn17SUkj%*{MeKZlS(AJ;Qz8yX3vK4s8|FK6c7cq1%DcZ>qMaB%Eo8%T<}FS2_lyv*pvv0Bf%1Dn^sOMR<y0%h+83PqA`H{?+HlB28U07UQn?)>p_TBfZ1HHHd@4sxn&#l?9IkHxnSa>6j=!+(jz%|25$IGfk7Y<B)$6VXqu>BU9E6EV#GC`O=K3qF)k9@ww`{FyD&~g@6ZQDYrpesIhP}Nv1M&@`yN+EcjhD?eKefo&<r_kasN!Skl@t=El%~k!C?zc)RmUF4&3EZBXPgN!s!bAcZw+5s)-iS2M&1m(zyZr+N-y-J3DJ*L>zQM9%}u#yU#<}?3ky_0&Uf`c1%PY4&TG8h?wDCGHL~*Q*E4|$i3l9qA}diq>G9le=Pd+nFAZ5q>y4~TD!7vz@%nr<a0P+4-1X`0LGP%XdJfP<tr6uXN&G8iEKH*MHloO3+Vt>63(^gfn!f)mSo^FQluXzs#=3tEy+~<Vab?1D7JQ~**96Hv#~uXsRK@MyIQJ=c;HTMCgT5BT8)oD1+5p<HNVH@^@viFmpeMuh1op3brY@@|fQcw=M5#(N8h#M;C^L>d-}L8`pIPapT5u}p-;t^jzQsRgizKe7*Fk9+TMcg)b_-k?zIaj=|HY+4c&7@dh37}(g|p&v>*hYprUTjZXU%Ahru8fl?3f13X!B^XY*(3Fy`<%*@sRBIQH;CguOfz^AAD0~G3(v2Yb!0Pt0PD6q1ATv(eje|@8r8W%EE=&m{6_5xJ)rg<lE@yo~jW_?2QB(*KT@0DMNqnr`SD~Yx)47U7<3Kd|6Y<zp@+f8wny#T!Ck(beKfZ>Ss0Y`Z@Z*Z04tM@jfR=qrH7Np~qFKNRF!?&3(fHI1EHT6`?n7|5<(#*MUBkt0A;>d5NFpH2@A|K~pWz*2(tZibB)2at^}LpFND$4pTa|NcAAHp;jI%Mi{Y!<wn8}DL$aHZ31O`Gt=0-yp<%?e`3ji8yESVVhMTIrPdQML@vj8kyfX?Pt$|Fjs#;$y<VB3>sq-?nOx*6-%BW7?v;vnw;&SoIw(|rzlYKB(P(u*5;PAM(bXV|P%6BISfqR1Msf1<iXwnj1u59_AGPdKWz&G8l$Quc)MQ*R(`TN`m2-epc)j%#O&{B*urdqEt(<V7Z!gGrxbPyGYK&$aAYwroDzQp^+wVq|PbX#DJ}o&ygl3|T`l1n*k;+#Nr@()IIUA~eJ>&|V&maxfy-$4BT48eO@d599^LCYV1R*NcQ$=i?QOo4pGa#pK+pWp#1{PcHHuQ=)QLqN&0&ZRIE!8wM-pLBO-cex#RHjxtnZ1RPq|B|+#y{110j-V<Dj<qO3wN?A7^;+RcwIozHDalO-A&zES#9#@{5ep=z+V0y1Se|iG)<R~uUkmDQxEoG70ymu`*Ira6)r(g#&LP78dWZMW@M~F{BaxndJFR0O%%>EFzQOx{m@SjqVr)~O#%-Nm$30};a{9djM<rd4qd0x2?~Bir3*Z*{4wObEKdUWd5*)=D$ubzEw>0Je4?`>>WNHERRrS$u#uBt2+XSs6L<lR_}fg<JS<n?XXEE^eRvkcd6>C`-lPa{88JNbPv03)tr<QEKR~q(ar}h|bkJ_ejcZMR3}TUlA|A-Kkt>L}QYC^YkIJC!K9{WHs!zQwvu~5eT>#2J7J7IMMqax24EZ6UjEyyD4;&9eu;7WxCD)7G5T9s>**DaC*n7X_LgIeu<toTduaFBYBs2Y=WuW5<_yrHf(OvYwmoM40xLGiMe>6y9Qcdvfq~oZBBXkh+_ojv``;X=HtP~FCnf8edM2O08guBJ7Fg{zvc=8+u8S8TO-6Zwq;hlQ{5TYQxH&F6lt?z;8mP(L8#iK=xwupl)vo2uC*E^&6PyKqlrPQ4nnn=wq3K^|s77`c(GXW;+u3mvZ!GK)=T-az?xL(!pt-m9=bULclNB2A(5nwwrRpHhe`hnJjjbADdO?-Y6O>%%B;E6WS05fMMiOGLY8%|5U>Q~^VqXlw?G$^nvdLY28YHZ&yWD-mY>nL@DMg_{(lH*R0a!y=>7oCD%DfB*qT}S;!H_3A#AmZ;f3eC-+jetJtj409f2x6A9n$|%j$|V{gQ@ILW`iM$2WhQbB8+-ZNCaZsQ5*ULjXa%Gv0I*MJ7YA|Q&?^bJ?k_^{bRr6#$0lgdYo}>Fu!(ad%5R?POBw6$<g49nB-?-6S4jIbK(oYMVH9eGd+xmnf!&P&uVfmPXJdv}wHjeI*ydy8dIXLUrPw&{U@|=#+8=;E8%z2-t7W(L79AN%KPXY#yC0wEVB?1(P2+`Lq?{>YZaz-6kKp$}A99kFI0$|!#MBP?SjWgfpCp(x14s$z#!4;8BWu%m96^%vwFVFJZol`+Mv`54NhA)WkZ>8wR}?rYtg0tT_<?sb<psJ8{55|ANS&-f;DddPU}9HbXy86!mRs<|QW%n&(l7kcP|UvV+sl}ojT#^R4duF@I%(vcLwQv;qr=Y;+(zX;>C&4IvQoI!kKF-o&;<cspsUf8$BSMqTJheAcc}!W`<IU=tDLWLdy2}9ib=|a^(1}hTrChws%Lq<(iz@>=N)#Wfdho+tJZK-n_IX$n5;9vr>g{0@P@S;)?UK2TYdBNuvW$Xg$ez4B`9veHYNJ>y%0mlgK!YZY&GfM@8}6*`W1F0wd4V(s`rJM^-Xk)<Ya&<c;0IodN-d=U@~aa%X{UYU%?@&;mId4yEKLynkY8`4FbL96z`Nh7)5-s(e)*F>3(z~efF(%BtGCqlJ~4B-Ngpf9$e#!gVSRsVw31%fHq^X7@&K>Hg>U@{fBP-3l4Aubgu566&ZZ3x0<-AQMG+)Kvx8TX*sb-SQw4{>I=8y@tXXeRt9Nd-)jh%Jj@1*fmJ0!O9Amij*6MVeSZm%SRCT`L6Cq5<W46J662iYfi0iMoXHM3nNsKFQ({{u@A?wdX=eR>hXjl7GCuz|#1OWO#S?S4)K(4Z;G0JY(1GTsC}|Ai9rhLQaRa(mIL+<_T5F=e&Ovyy*Rz&%RoJ%rikmSqMurrs@~xWcHqn<FQan7JVEi^64}|t-;VrajboE%mzud`OVl*Y4>GTS&IWHvC3`(R{To{O6p>cl1{4_GsLYFX5*#V-xNd`|8)51z4NKJyO1|V?NKg1fJhG?>}NqQ;F%XB-%g3|PA=i|~mtsMf6Z*2QUgyK<)!=t+<aamu0Azx8o<-gssi#B|yQx=qj9|k@2-noprW(gHRDKZPkQJ|&K8XHd5MKwl`&x91Z)spLZ7ZQ`WfFEUsV)kDZdSkL(-X{`hI;@Ux4ywDN@W@9KP>k5~mpjHmRG*mX9$`!f2%^Ag-Kfd#MT1F4fkG9%qyLxW^M-;@Tb+fX=xz}$*|&P?Op}D{s>ZCN>cokI2heO_Ly9ldlmT#pgi_=aTJM_M+3h;^*y!gGe&eDXrny(WQ4|Z(tYjZ!83kd1dj1wuwb)FRJ5@p>elCl0UvYOEDT`Q(EZy=T1kWUkaUuz&j-RnNd@*9Mf&^fYQ&yc+8!@Z2<Swv!W%FUoq=tM&;C724qS5~xfh`=`+v0U2@xF7fzCm2x8p)uV*{uh<V9)@$quE42q>^}x_+n69@s%=j$ni<XQHG7E4Z=2m)B<*ViAdXN8mSpCOD1v@23^tG#3mfVuqtGVgZ?LM!^0SgA{mSnRAWly5CIpJR63PSObDi-!>oz|zs2Ks2P{Trk_Opj7pLSVqb?segqAF4N4{e<LyDyTO}p>P+t$nv!XwpW5qr~B{IZ)k%>z&*i3iU{A_ym2C-Cm>r~lj&(upYT={1k}^~X_8cwc!otbFJv!}J&kF2sA<NVhnQ`F4lmfz^9aa^4_If{QW<2mW>tq_i3cz0TRAmxg)5u83$&4K2=~HUxIH|D9a!6gGdzAz{fIg=k4+i<!%8v#G?Z)Hq{v`U_uH=L!nfzQ7dbAyd%bdh<=?J2)l!HZlyuLbif@1W2xe8os!z0JmypV4t~$M*wX7$#VJ+=lFuWwu;jSXWD_;Kr6R+ocLYrIY!cIrx_r%6G*(d^~7Ya?2c`-uBUnzI$P)JCqAl`T^1cVMP6ZQ$_FTN%rzdy3`UZlo4h!@@WD89C#E?z3d<R~g5P7nwLoP%YT9}r!j2#LfhSmoSn($U@maW=1A6m{+&Ep=n{G5iQFu&ZfpxL<U{A4*FSox0N!ke!ED*JTG4`v|#OT|;ZX5#qph%QG8ut0jZj=d97!IQRER|qh`sKMEU#yPO4C?NuM1D7?eE3DizEXupwE82+0#ly1p&A)ni!Y<yy7Cit<sf$21?x3$ajTb{BjMQyN-o4gL_wF(x+fK|-40NN`$|Iy>NrIg$Klju-PAeapp<A;Mslo~Y?vA#gkYn%dt;s5{+rd&UTwEBS5~_u#ROUO#yw#`$fR2@@~E%6hToNsk0IrkHK|TOBM#YM?&N@+vpL^-W~#Q62kJcfbLURMM{<lOIuo302(z4r?8(ASv34q0<@Nx@j*5+5Ob%U&B<p_il!U}cnG>s+8A*1|yPhixF)un#9IZxAEMq8AJeWw^<KduG4hbI6kPdEu`6FEe0N-m6y6k@|Y(StEeewZRU9x*xaCic_T?*|%Y7E<xMZ(!qcAKAtuA}!A)v}Q?ZJ^Ub5^IIyc`N#h)7-uz%jY<MLP_kx;>2ZObxw!)YR0*<pK@Cv$nxlyci_MN<WNi_h+S%&20)_R&PQA|L4b~<^p-%f*tiW&e_l`iX?bq-?09qW(39c7jU@>-W-~Fo>*HS`sidqAQqxylUMNU<s2cTHC}7sBm=P`-ADRqxr2(``7efKr3dQyGb3Vm>fyn?<y;})U<T(R?dNUNBih0GKmCnQ!<b6Vh9bQS<LSA8ww6LB6kJtv|#dKo);Agr6ur@w~Q-5r?0lxSpPD*+?)tcBY_53(YdB<ZL=-7?N5K(0?e%7ZhIY(f!CyDzC5DslYajcn;6K#RUmEQ4s`zTzLCGagXT3a3pv9<=f6^}7qD$ICIdd*XHqDGOa05}JBUrOyF=;=_;P`>a7E6vyhb%;bCkNe{3(yAy#&D<e!8M8`0iMLl~WlgXg%I}8CK!2n$n<r;FjO37%V#s5uBaRG0E+U>=T!Kikz_kWvbtcUNyn2roPYY@yMoV(}qu6!)htCANjRG?Xrh5Jogh4Dk+tb64tNW;P4~Iyn4<!neQUG@huwuJlzs!nzIt>6#D&-mxZ?N1(MF`Vfc75inrH)n`9!XtrNKr*gS<sZyZ_R^PM1?NR@=hZ9@7ZSm5!m5_)yO*&rjQ)&v*9yQ$oSxc3HHIGmD|#}-ldE=pc0=tL@gRb07T$#e_x6-NwW&<vTOj@W8d9=uZNNmZ!J86sBMvb+;KClz7~T95W})U$t`z(ef|@`#?W7uKIpM%wBc`;^7nKM#sZK&#B^p7<n4cz#9Y7*vl+PIFiqDG;m@NlQkMM*e~Z&PJW3AmA$5Jgzv)3R3f5O~5ezf;+&aSpKTmOVbMc{}02>+zTwk6=QGh!FrC+&XGfsmTBp4AUa_tx>nsN~Ij1f{(70eE&SeK?@(QXKqB6KsSS%#>bIO!}Mh@eOw<4)DRXFBE{%aI&uQ-bZiUJ)Z3OJ%WkGP3(j5iva<6P+{i_Z|c)(p&lg&&&9caTx!HuVUkMdrwpAf1qb5drt%8Y;q{$KkNJ8Iw#tWW0j8p<(RATwd$kOajyO$H;x^=$DChrstB7&zk2f!JYk-@bj<S9e1qGCeeg(D$2~I4-#B8?nPcu{${<S*y}gXxpyWG?qqvIWR9^c@1~ZVfCclA3aG*y8c|pS@O0<mZ{Cw+IQo^+H9gc@sUYs9RGO!HA&6!Im{K{g_Y|2=KS(G)%>E7X?MisxVE(gllrKX^GqoKZEP=X{`z-Q0wlE7SFYbqcGPQM{||3w6rbQvbI09lr&{=evT3M7+yBf7s&(<GVop=MbrdD$233HVvxC&cm$-4JI2I%zuj2dD=vgn>f;OWU}0{IB^Sd8KbKKUt*LQU8P;W`@M_i*IlUxhtFr02ocdiQ}GVzH4xWD*X-)Vs+xRGB)a0%7NZq9fVw_r=w5!9<2Re?NURQZUxX(G_xyv3XSajeR3-$K|AuaK7`&N#^@=Tb_t1*lGLA*U{>VK7iwr|%mOmL;Kvi<ei0cax%QjVTZVRmNpvT%j9VyqB?&!GV%vmRM=30Buwa+iy^V);is*uFDaGFdZUEL+4_#rkjT{mhqy@(r*pLcYm^#m)bVZwtJ#`@{!4FgU&&EEnq7Lwo;fls?i?{Ol?@ox+5<s+qmZ=e5I91<uOv>?fnnmJ5)I%BgOI{Rt5CqyoM36Lp7d9Eeychc4M_q30b}uuc?`XAejBqi79oaJB!+0Z_xQbI_SlmVxU|_m`WV0mGQvu{x&>ymJE$Td)9Cs;#KB_Vm8PNxWj!<>wD#01Z{xJ1zuGb?@UH9KdEQ#Bjhy}^)KwciFZE{_hg&+I)DH$XkGlP(P`S|0Vm9YRbBflc*kwGPc8c;0(b1E9eSD-bH`$89sN6YnJ%}g>ChnB=?+`x&}^w)V3?#FuH*Xy}nuX{b~O;o2baI~Ag0*ZewDGYFXyc&~q2#(l!*@=zz!odO0xbh*U6>A?;ii~)YBH~KVa1u#_oR7m{CH@oM8?)Y{Sdb@Gz@yy-Z=vOM#emCVDwIy6a#9!l$Y^U&Dd()3cO1-K7+kGQVGx2-$tS`mdV;n^ckivAr3I9T>9gStchN0-ZO8WI^@`@nWuHoev|n4RdIhj_h&h$$+#VMfGzZHW{u(>9GaHRdO{J9iu*NP_0=3+mVEBtoI%!Qq&upPPl<ZQ7158syP)$IV`LCA)LqvwEyzFz=gi>BVf1^EhV+MQnVJpX{gTJB)CZ9Dp(vyXL85KZsTk}CDZ?Sk9;#>ce<z9EkZtVtW?4%cfZTRMf#5HSbLL$!+3`_?+e_We0T^?&?f9AV#oHc|*EBN!)Bq%Vi={&P3XB|^mTalu_@K7vx)<q3;Un)*-%uc;vb>zyN=?8?L^2ILV!Rrqp(_;~)HFv;cuxufXMY)Ll+>@ra(eFrv`XMzx4olz=huw);3CQEYFU|<JiXRbs98DGbgNzRw(157*hkUY@=f2LO^s<Iq_y*7#%eBA4;^^8E9Gg<ISQHUE!$}z>2~?E2%qh-vu}!*K(?(a&LUBEu%9g{#m@{zA+^iZo8wVe&NDV=?RbllCS&drI5-8JH;&t6>>1k9Q0v5QN;v}|IR(PPoRPPSU`kbh}qlw73M^7L|3VJii8<FU9X#~pE#v><Kt9rLkmOe%jrE?V13rER_ygA`BEIFtTM{0sow}eo9U@A-|ZEz4(yy>t1w}>1lE)vO|kl<zsyQi0WfbtyXhp-$h3x()H>l_GmnbL-{Qps+WC(#LCE~l5q-^NshWBHHM;MRh(X@tR%(t&)vMJaOq!}^WkNi&8kK2G4{;;Fdqtp}o0WQR2`Z@%S2qK(iC)KmI=3gFWnLwN~-mZV(O-bBd&ow&hP?_Y{^0||JRtz&ih36JPA!l;K@SVi&#Z$!FAuO8ojzEAd{&>Ki$3V!`Ufc#LmwH~!Lk7~jipbd4RgGOu8R7Ktt3%(hAVDJWOhRBBBE1HSD3@#RcUw`E&h~(r;1w8o_xi4OH+{VhRpZN$(WKRE?A0xtfY_wtHlnPFKlFcz+URpx5zfZusC2%Mr$S={n$aeB@G|{o?*%g}fyd$1>=yv?fS>d)w@u&@DsRGWCK?(Z*aQ1uBD*Pcr@K9oj2!oPZyHJp7Jb2q7r^A+cSgWr{NLFF*P5|j<4bT9vXmUum*Z4i}C^u;;P>-v?rMBEza1@Xkscn;60JjIt(kO%4W4=LZA)tIlGx}dKCspi3uGzGX7Z~9F@E+d)GaZGKuOv}+<6ZIrPAv*`iuKc&<dj+=V?#vp__PFwM`dtj4~o65Z<j!7G-+NCz+A=?_mbFw(+PGDHz9nLkczC|@|*C2-*3QT<K4g~$<#zuFc(y_Mloc^o4jCPML}Or7I^W`lg5MymrHJ^kVT-HZ8>PSP=6ZkCav4j9(e{$*Mb_&^~n+1!&=Ckf}TEOdjFEv$gH7AF7K~h){v5+*9@RlH5d%baTuM-pF`uXl<8XPk+2Zy5vt_xIZ)d<?wkK6l%CXyNDa^r@@Ucz0M6@X2cisVB%m%^?t-SP00_wUF*(h-aE|aGjjm65!u=r9f?s1Hz<M6;f<pp`L0WKLCSMrR9yGY4eo)uppO(aKob%+!0IG^tBe!<N_RFxr$ZUi#yIXeZ2bMOPh|zQ3V$PH;cEe`Zy#<^T_?7=gJ^t%#6KX!&|3O1vi4>35=|n1w(nIpXAvS?5MA__TP+`z0jMR>~FWOF`6_~q&XjJ<>u*s7BNWLHTJ#okKWV@*ed#%10h4_;VxUi&%5A}~f9Qx?MjN1kd4QM|*gn-@7T(uUnL#c4&T#cNhESRHuT3<#$coGBgijK#P9Uip4YJ^cp*oEN&j04gILn|eRcEs}IqlhTn-pyVp&!Y(O8H5N`>wU+2HD%ym1U}RafGAJN5?s2mqlYLZ;+4(kTFBys5(H=)yEHAELe^>D>6)20(7xvA-P$lw|J40=97_8fvGchb9B7IO<=&T(XVr1i8qW$T4jSjpbBkX#QPbLA;t0F+kpX#wK8tumr1?1@3nihCKinKi*klDfGGs@<H_-%MZU5no4Fk5s`Cp_E<>FEf20EtNhLPWY5AnglUm1KP?=qXS8$i%E47DogE%kcTeMlIdpmk8vKuJSev>-?&ZzpDAD;P?#^RQ|C^!c2c*zUOAD%&I(<g$GGqY%rL-uoInnb(?O77h<yu1z@h_Fyx)iF#xlNxh9;7voTjom#^R$uljNUksthhfOymc4z@9pC!C;$^trDt_3pc(t&%M#a>sL)V?m=v(cz7&Z-H;9Pus2K~V8+tx`-qvTa2z7x)4-%-2oMWz|;EAfMyJGeFasc_a;UIliRh2mS3PD$};#e7K0TAiR$sZMV*vvN+7XHnxi8QgyO;{LZ+T`+BT%EgCd@6TGLRHkX+HIg3k5YC3Vk@F~)C2vm^@2E)p5DL8U-QxK^*mxSpaD!@(_OUr?K=h6(zOIOSapAC8#fVy|Q)0&l9SsiERl-9@rHGR3LVLt=e!P`9f!@=pHz&N&TS#c?LwsVwahWatC&}JbGDI-O&wdIE$BMkRH7N4XV29_~0lOpzDqK3-S@mKF4auk^=*d#ZMOfPQC2L6jUI|ea#gA)J282SXFjl!^khAh%9vguTUDVtkg<neq+C!x53^@a%VtdczVFakInNF;<f+Nc=v<gWrr!aE=hl>boaj<dr0s@M{nc_6BNF80(D%8nZoBJQ~s3tvJ&Q+j+}K{qb0k6%DS$f+uV9%hWJ&SD3dPaB~q(XM(5+>z=fAJXEY1{aOK_`p6?uoo57vIHZppULpnZ?$8HyVzux76B2w`VXPnh=Gk4Z&O$0u^u|5HZ%y>hK@_zzdLqMlAv^Z&a*Nccz;d-fxtzCN-}IH6!*A>B8PLW;#gaf4sEAM@5X%%ub7qZ;(+C)u2qx+YU*@+31hG>v|P=GGwbOHCcRf3H^e{@_q2U-sryAo2ysH?d|ZH4pgT}dJ?Ou`ADVs8MWoFh$~P55j);Lw`268?p9QX5M5@FSpvtSRnSUiP|H#d7{GlrZPI?dxXV|BE%-0}+<Ff>fNc@E2wZhW?La6!hDMa${A7sn>S*$=w?Dv6|Vy4MX6V~I34$F-N^;yg6TLhDFfR94KC2f<u-th(q=b9pugbL1i-nUU}A_59Z!QeUw_+Bu>Kz^bL^a0TtC5d$h$1D_caD&VwO|eoi*Roh7v2b~dY)L?q2`R64sX+u*P|!SJSR}78v1|Jhh!N=+>pE?a-#lF|-t1pnq=*YZ2BkHCfA!j<z8~|(rz<J+DT-8=NjM!ubnQ5?79i|?*R&dpsWU>hR!D}T$PRx1yzWe?GUS@Ib5vkp<>3agU^b=>WtuN5CMHd%!*I^*3TXyT9I)B?8Y|KR30sR=6jh`qxQCAaW^#=Aay@CR&?-?K0wI=w8*2_k53Qwdinj`mTx;;>C70I$dJD@%W#iQ`SfP;p7rOSj?Qs)d`~{tYO+&lJO=B3NN+)QpSsVZk%VjKrqh2jePEEl3EYF94cq0D>k;a=j$5e2<&m})OK^5HiQnn>*Fg>>Y0sAVG)lI?a7wnI3n{aOvmPDtL<Qb$Bj55W|P!rVCrQa9t4|10d7K(kHbuJBAGxvhtpY5g{%%squ_%o;iMT7^cid;1b%{ag3x|c@EfZ3v`)wPrjUI0}>2;ffyCR4jKnnQW@U+m3NH+(=yArXS{QL8UrS;1=c#qNP~8lY_b=b*v1%p%{4fO<VcI*p`ZxPD!Z!ry<6Hwk<Lc>W-PMojXc1U!)!*5o}KsYt7Mgk&B$-+~S{$^3zq1!m~o`OOgM|3E?Xtb>9k#M&aJlpX~mO9`YWHU{|+V-f)I0&jrHHeJjVZrF0o$1SDel^aw}G4`{0s_|vgZ7hu5aa8>|3H?HIC+Qg(*N9)rrZISA5e}5|_R{{B=3KG%X9%zR4x)LXvUeO1=k{OA_LIP$fn??T@xijS9Qk=`=At@M@{Ya5&Rbod!Fr&;u1Ye}6&Zu;5u|E->aDEP;_*`q`EOLSuI4vV?sw)k=*8~3_SnN;ojH95v91%Xi=2@`6FG+oZiqH_LA5Bth#AMeuT^gzU3P<RrX2s%SNBN75RO89oX^<%=Vy(x*(q?06QXhto~~0`=!iKCI^~4#z>zvfk6~(w75bOVi1mf_`HE#1NLjZ(f^)(@cUhIkKCfor1wD$IgSh4l-M7l-SGQ9cO#58DSl4@!^L#d`7Ahb4>@TGS?oo<Mcxx~Nr3<D#^6{zKoOlm1XFLR4pGD(K00<HMbV@-i(Q;&4h?AsE_`z?B5m-P*PfA5+V9_Up0tluH1<7oz0|H>*VGhryx`L5T5k_&L{8QjGIvOc?h77F|I|<KTT<uXNe#8cD<mrr9j^gL%7jGK8%qLV0hr1sT8vVtFqGzoa-@G_^yI+C^*vTzKWeW`6uw>8m5sI|xGi3BUR>y;9s-SSa`R|q>o$CVv20t)rF5x&BSl0Di);rd~0iC*^(!YmitP!s8LS<FwA8IBi1Dg*$4nnWSgQS$mGqR+2F%-<5h+>J82|~-l+FXOBWiz2mXp)v6?2Mr;8oev_#NJ8D{x+#Ev=sDO`7U>n$WGIJ1RbFxKFCM&z|I_Jz+r_*50Vf%khxOa*AUg5YONx|w2}kH#lVA$88T%oJ9dLZDdYAv6Todg@1UE}Qt#`}!g1}1qzVrtSl}juxw|$B%Xb1orvcS8mU-l80>F%Bvun(787{P&nk|;ZO>cfNTUOL|vDX5|YAg8P^bC5i+|(TjRV6_&;=cz!pjB+OaE*gNgN?wO1fGUOBCTdTTU0Q%9_uLvJ`Y~(mJ3_st?mL2j?)hMw7J&^*0A6&<nzDm5)`E-GpZsnaCr4Si`P~;eq#H1IVfZ0F4?Mp(KQz>LrIEfYcbHAe7;^Y$Pv)t2pcK}7~UH@Rma1s`7<P_^do?J#TC-NEk??l(7aD<vwe|IQ(TAlUEca*2#sk<FI!oo#Dh#hxe%_^!7dP2@ZYi%6hj=^v^$Q7E5US<i#$=cUCCAiqt6P%zzoO?`6cxfMuQ_kIy56L)yj;LjsuPth|ye}A%!vpLXJjNl}cC#hn-EYJN17CnsjCN6g3#GOE{@U!n{ju|5z@FJt%&xQZEcEOjdXMK@Zknohpl+%?{18bSUP<Vu|MKmD(gp{iipORc!<_rJp!YlpiWTAhJ6_I`By_GYB%bNA*dwbt0U*_tXERnc=`OqOr`LMUYg0>CXaL#@<J2c_^cM?++-iwxMl%Rm-~7hMbfkKW>MrFM1D{a`sAo6A@MkfccFD`n2;XPekciHo){GG{dImI!;`XX|tlZeaYyUPelrsWJ%kFi14lsvKpl5=x9nSK8@degiIXQ2c(4a5;A(T*rs}$yN~g<C{cFqOg}2O!nkw#fBXZ`>gzxm!IKh($EaV{pdp#u;ACDaYg1V%gaAKgqjs$bot<X7fGW@x>0SM9U@(*Q3-sVjw*iGN1k%1<z^NvSq{-2JO?bR-cCaCig4u0CS3*ax+A_T%iQ#8q(f?o|N1~e+S$-PA%Ovsx<$)iKRMT|N8kWA9GMeE|dDsS(B%==@;XM3H{u{Y$nFT+=DD%KA0TC4!hca4SCpmPB8UV0twte#n0ePr)4SUF$CxEuzSo91wQaagBMEbW^lgLhXE{c#`a5Y9R!?L9aq&lxfhF^5}K}NXBw56Hn<m9|Cy!{fVO*0Ldz-Yc~Js>hv_gUEy82D!E*yQDqnPkZI(0f2bOO7IOAyp6(;t99<SXFs$eSR}Zx*Jk~A~0m3OtD756v^h>Z)z5$9WxOsb5*4Tn4dx^ENHL>R&~^~Yp8uRZ%6GaYy|!;SPME<<tc>sa^OZ^^8?0*kjn=;6y`veyIRW&Qu3#bA5h-kiM4zHhsH^Q{2XWiA%Xr96hV>@WDG=4z*G<7M+Mfpm7oxBtKbVV6mlvX<k^xHuo#n<eJrBAMs_6#TD*|_qo2%0)$_E=rm_&iObS2%`#)c0Pea5Fso3IAuRjzc^XzhUO?n6-F}>dgc5^X(z*z<Zf*S;sF$F6`44fXckE))Nm;FL6gnT3SJ2{|=A=+$v3nMSa%OTKX=3p4B+nbay`y5nH#N6QGn3@BdJTW+lzL9@GND5NEVuv!o)i-<K*L->VCrj(MdS=ig_5Ym(&|kevY7?`A+p4$sp5%vX5Zd+`Z?!rK%vx-$yrkR1^5eQL8R4d$N>4qXV`}i;>iFT+Ei>W?ILNtM;{DwZ787YPYpw0C*ee>+X(U|D!`^U`Q)v4GX~H;;5CM$R;R&8NA#r1;Ti=7B;s+b+oR`u|bZ>|P^{oj5)=*pxNgfs8*0WmsAw)(@0!tlmQqYnUmFP`gES-a*>j;v$@ET~Sw==3nL(ZY9&dhdMN_vTg9B85v_8lPx3j&gM7up-zJIdP`a49K)x0BZw1DqaH3dH;_P>zlxsmsZ8hg?i?6}p76-Ey3ic6PZ3zH8WD<YQG3OPMCyJvzP}?%a!J$**VsP=Pc7YM#w;AuJ$}t3sJ)-7p{8lVU~`4PLts_f5kW$1_NgJ%{kZe-KLcd{bqMz9~4AgHO+5ofI|1BoUTyGnihu%7G}t2ojuD8J_{q?hT81$@v1YM|6;fZqvEW?MfMNuBbu05&&#*8?UA)kiRR!g{JP5iLwbKZ`*pl#gT%&J>s>d9`6UJ_Fi&w*#5)vzbfwk1vLmQ6({e5v)RB|q+tnGiQN-BfmX5Cg@-5cZHzb@RsmesmtBQ>=9r<Mxok+v7U9Peof#Kp<IErQP&inAy?kZ(S=U9Ow01Z8y34_Ew^{Xqn6M=K?5~6=jm4**l;CU}^eRW+q2x~k`4ULow&tnD5g(1*xOc4_+~?M}gej>t^hW$QLO~RwEJ0^8^CSQ=T}Z^QGCvh^+V*^I&mk@G2!9l#I`>@)$8{T^oZ*O!ScYdX{Ud$xn6;?L+9od8N!g`7jv593Ag0y`2fl24?f42p84zk<;zP(=6pGzYIDSNHrNmB~-V#+E*=|d1s*xI{S;L|B$aAk;Uy)ns$&K_5aC;nZ9SW0R2RkTY7x@U|jD4}Y2oEJI@P3>dCU;aJsvLp#L6CuLTifkHEaw(2yt92_NF-qYkOMkdClI|HG=eB;PK}t#oBAZ@&~cXSIL6dz5C}o=CWkd#ULerE7HaZO6pqsX*7RbNv*y=*IvmLo8z*zf2L}}(EQfY)3a0(E<i!Yf+_lNN#(&Z;W;=Ot#6CO-nM|BypaI6k6d;vU{Z^(St9?@y3^|#B-AEtIl{50))5F95{XnR-P%D$P9;IY`T>L6T*nl28F&JB3X<*U9)8T8ejrEMv4Ny?HLk1|c91{y}4&}KYD)J{1{Xu}7M@<S_eRmLlhx^=}P|K7poIoa%OV|n{BKM_Zw(IF3hqt-VvUcbHNZ9vNftkk~TgO|lRR>Pn_{KV8BJhaw<FFxcK+RVgr^*&I<4LjX)F5SmrfE9N7c#m6@Ej~vU}v_8%(Mg!D~q#U?QHBD<?e&NnM@H-o-%#^mJ}P^?aA<I3^BppBz*RZ!9l7kvn8>u<*>9$<pINg9Ayi%B7kNs1oc+KfzJs|q>3du8I<0&n(TEey;X)$Qt_Kz9?Y{6LMn-Bm$AC80;8P~s+ih>6D+g+Be30eh9|fM&Luo%>qq|+|2k&zjz3UnsHJGYAJWi!RN~^fs@np7wf668_NfT&GW&L5v$^cyOq6xHD6U<+1dYRHhlb1x$*`+cIzKNbNvUcLRqLTfdN^vW*2Gawx>Z)d;<w^%i>E|b>-L9%dtyPTi4sjd9cFc4$$!;yWY!@=3(lull?NK2{40Dx{$)du%JTSRXhYd#0hb;qEUSic&UBU7NtzIOf0zY60tvUWijf5gL0le5_rFLNB2{=FAD}{cC+aUd&gd^6E^_&=_zv%b1-2avyd!_+d!^A%-r!NO5Xq%PbkN{R+;e%&48oQAE4KZRT<g0FDyEZsfKr4T44@&!V;=ft=%;_?c*DTM<-tC!HmZ<gGW_|5>Ao*-(jA&*g=TzR<5Fua7FKBcc6!htM{-K;b5~mo*yU%C58)cl_J4}D9gVcfMTDcNc8B#Jm?blK5T)QEP>&jDY^@>}WCwC5aRWM|@QG96kfG<jv;yx#=<5A=L*<<Zux-4PpS(4T=nT!`j(_*Y2u@I->epFso0--kov`6K#d^OxX4nms=90)%_IsKDgd=er3%gHcgz+Ow2g9|4VEE$`^m#ugZ@lI#AO?q@$@-E4%8!<8!IV+&y!A<E7%(IjV_ahRd;N3u;-V`Md>FNGUS;cG3!sy=aM76nx|$gDYG8S-Nw<9Mzc2v_I#g3VnBAGn8w~V##Ht{H^NAUK&~dye7ox7C8tfEGhs{_V=XWF#PxIW;Trx{nQPgavy0s!bI$pdVEVz_Kl!_<fpW4h4>56-~5@)b?_MKHJppemkDlxGX%LSo%yk3bX-b!=K)etI?up@)M?HQrzHUx{;mlekUc?X^%2AsFgnBfqe*d(#Tv(pjgI>=OxR_kqo#_BU!YoG}Z);<x<X?65o_bmkLSf?*}Y4W%yj^p0uOcKef?|w`J`#UJeY)QjR=b($ZKA|dV`!cH5^Xa}+sI#oHPNlo4vsHat;S>Y{89o%yNeCd9W%-4SOkV2fn2ZEFHCr8lWnLFLI_VK2Mdh5jR3(@OU6EYgRdLhUX>P1qQnl$x48PAkVrw{qGsr$zTRMf8M_}`OC=Q2FG^NFcy+5RSF?m4!N7^c%Ka<Odm}~>m?|%<LnGii<r{zUVWPBSRs@Eh&>c{Siu_6I;m(UBva+J7J@t`F36asjlNiu%EQd}HH<Zc{}+^8qEax!}aN2GD6z;|x_*#j!5;0w$NF`Y0Wbz9M-aJX)0(%D!cP<bAxBoAI!feApiFM<Ri`!O%jB9=cxp%A;6TXCusQla)uj0{&G-d}Pavtu*JHy?}%qEsUrNcTabzBx1ruN$X_&&DMM$aPi+GYK4FJ+29P5F|gSQh5&N8`UbS;Ur(OY9Cu`-Ug9D#~gNZjX?Fg@lvqbdr$!r%|^NFzuMK2OD~R`c-)RB66tt)iNA1^udOvl+f|owkk}hgv}lF<6dyAe99XSPdpM`eGrWKu<)rvgJ*T7CPr>d~ASeiIn0=D!hq>;d($^w5tU_v?;CeC;VUG7r=~Ggjp~mhW6g!noDUY+iN_A=d?&CX7EtAL^s<UmFu%qZ809Im;gf67IL;WDlyV6GD$ZCZf4+|?YEM*~X?oggB@zt9e?c9I^%$$XMfU=~Rbe>bFt1x}>Dx}F78n1)=4p}ky#J*f-1Jwip+FW}4H;19`YQZOhMb;UaP7-7?@4mJ%y@Ji91t@yHj3~lNTF}w-EMj-`DcCcHxh!T8SgDcYLkzSnYs(Tuj77q8`O=ZOaGF(0^0J=mD754l`{&%kGU4{*`@@GtjT1&P`RW&>i@Vm7KWf3N@w;~UC!)`%c4^hP6U0%7P9oq_P*%t&eyVG1L6nRr!t|Tdy5~wKg)?k&du4?5iG(Rh47j?M0%~0>^JJV3s>Et0<KQEm&_upJ;Q+Dc^g|g%(Ej>H8L;K+pI^9ab~<rdicxF{5Qah`xnC8mN{4$a81(`a&ST?7**O~0v?ymUD*aAbtm+0Vm;nLpxJq_1Jjhnj2Dvz@rw`FLOk(M5u;vjCvP8*XEwGC!*An+pem6)4`Z?aC&K_={;hqa|APhNWNNR|Nel%o!x3nSpi?NChK|smKN2<<_dHMoNScY@@9us)eWR-x>nPpCSCGQS4ZjQ`1bA&q=u-%aq(MEw8Yz$8hMtVJ&JhG^1MAs9IMY(3lWFDl7pldkqt7s$wy_!u?SvtF?YhnmnwmN?=d>;9w57*$Iiu?XRTrL>=p~>UoHCW)w-mN*@;Kz&|SJ^}KS{CFi9L$G{N_*D|mqpfNDW_OB!y=`oBk)H88vi7+0Z`ELgvHZv3yr~_+Ts{jcX|_28htVbJ3}yNe`i@gq`{Q%(ZEfoxX#gt0Mbs2Sh!-@wSajGQ3$Oa3OM40;(Z+kBd|W!1nngSdpwZ_$Vvo2GaslknCoYg!PKoz>f-8v%)a9R6rzNoJJ+T#?Sc4#*4aEV#dlQ|fOj+|CKg>t@*gHH{M*oqe~=`Q^kJ4Fuq0UCf!ZcU&K%8+QaJLxbXXO#rq7PP9jR|M8ykrAoKBO*tH5`G=gStikSVQW=E@U(-8yK9$D2jX1ATV!9QaQxQhv_7UkW79V1ZCBv_KEkK;psZ-&Z&!Ruf<?%op4$R!L$sAI^S}&;EG5+)XB<&e~GixMXeO-AGNa2u3<)Vh>3)%I_Jxo{KdE#&S}lM(kLRJTt_U2v+|3FRR#S0X0dUOxg-zx@_r)^H;N7;n*;1rHn3axl!gEw~jlJ-tYLpqy5VsxoBZYvt)%FSGH=bm2Xa0XU+;Aa)_2zQO2wH&#bIYf8N2}6)kzTW@|`Y*os)5^3>|$8_>*dsg%@5Z=Hx869gexc=!U@Z>QGS8DT}V-KIB-7WYIVPv{1Uf5FV~yET&y6BT2I>eb>fR@C-Oll=P7I$67$_9wiH-~1aXM};BpHL}3$3;uU@E27T%l2(QFxr-946~{FPVImAH!2R<Z0nBQ{K%s*KHw^X-NecGMtYeI|0cc(WwyE>r#JQHG$DJrgw2ZSUEQipc?ZbRfm9TD&@6HZK?j-u<&g1ZJ7t3$ukc+rqWqbP!mMd2<!3kK|$#R_O#U75Rjxb|j?_k5Z6LI3n;y`<zwo_gNICoSO<G;D{*v@-rpxilV@1lNB>GF+z?r2T;Uv7!C%(@|$utVYPd>VX`p#h;w0_%WEH_vDw4kN)g?hCL-k$pu=bnV`f5$jPH++P*4Oa&r~;NH+%-8I8tTsgSKB)Um=<3gCvf;!Z>*;|uL+v2kb>F!fwpOxsctP{6d)~{e$S5A<Z#NzX@K*6<NN@QC9Q#z}i#W|~_FaLN56IY`}+~2Dz*R97qYs?O-BbEfG9kE-M{rhv;oLu*7oE!Yss2P26#MBHi!|Bz;dz-E)Pl|n|Wk$FzpfetKYlFsc(yi^3r)!OU2^_(WuB8-S-4bXr%narZ_+a@%v=zMGj9Cz7$J_pI7{`{(W~5d~%$6MCf8w9=`H>VYzE7sqS3G3AR}g>OkaUD82HFm}7RRAv-REFE85G{p9zHZyCRenuvJJ!$ubl8_J2Cmh7za7!k5!Ef=Ygui^Lo3Dwp6zk$x6OQ@3wfQxk}R_U+7}Ib~;67#C(8`eB!|VM=&Z&w$x3fb@)2fh^)ie9<N!)_uo{^PTEI;sMM2<L*32$ppvwqR!D?A9Z|$!gbp{&AGX7v`-V;^O0Q`@YBCB7NQ+7Ek&#Q8Sg16767U#Bs`9yPrnJ&Su!rB(jw1#P<`@)zf+vNz(ST;tz?4(i;)NShG~m|HQK^N|30d4!7I{f>v^31ts)#y}wvjJ6R4*g*VJ8jlAM9*LH&gw2?luf(u+zEXg;t)qAYLK{Vn{xi75R~F#D2qSQ6MM@h~+V1?C;${Wg-mI3O$&cf}2g)YMM{g%P!XSFcRl$k@?jqrel(L?}iwH2*RzX&4M@NYt9SJ00|Y&gU!x}bpoStxfO}R&NHFQbp}{z4#Kg}u!IB44}g3~g)D4`SVG8QE0fguh(32|T>x?OB~$++Bec@uno={*Q4XRFh;Y#BJ8-@Guwl`ISa4-D*ZWnA_{u289e{emCGBN`k4T6|$!>Pt4>rWr4=+a3_HNXBawrf)k&Y-7AU_DjaIuA*ve+o|cpzl%yo7HaZMulMMac^xrT|ra2Z8HnH-Pgf{1!RoYT^y-4D4Wb!5j+hqHm$&ALbrrt0cg9=1?OW4KRfv;E}9bAlL%yStSYzK=ekx6jZg4T{{R=k1@|4t|PfY@erZ`-4Dj)q_2t|AiV6no=UqJ{+vLE+JHAYt`|u3{jRY6GmE^HvKDh7Nku+1mSS}|@2$9sXaj8_s6}IE_up*Ij2{0Ozs9d`()EiqhcliOw!aY3$Q!36ESUAtGhOu5))`PCs8}u#L|q98yBp6!kJh>@Q}zjC60l1Z@#<2s-XNH>zF(=}U>g;mN#mUFLJT)~P5EFR-#&(kZxtcP?=9+9{fz8AEP*Y#g{?psol+(lm-cRaJZUl;r#pP%7hB};pjhRgG!ek4+Ek#Ch#OB<S|oBV$4MUoEtG17P<ywpwSbsjE)wMWRe?PNS^P&!YUsUdMV=nPHm(yz?We?<c2kLQARlJ1;O{HSkw@*kZJ#?GzQ!AaFx@r`qVyP{jf>YlTFJ^m<CKs2Xh5XQdGOLRqA54$1*$ExTLJdMHK7yiWFPd->pgddrC}G>ym=oT6B^GBg}lGf<F{+BhwrfyX8ZUFB!{A2LIvOoZ%6-)R!F=bNtY3eBc}2fuNI?fQTZzq>~AN-m*XF`LuC)<ziV^zeomYMO!%1!93=Hh-?_?SZqDawB)DTmW&kxusV0GaH-&a`IVTh9FQ7bcw(4l|WzX_H9x;#DxTqt5u8K$4=z$;%-9-1@oKwRFaw5*iK(rQr3Ms<CCJK|+pP7q`Z>5aE5n?&b;{O!A5_cq*%oaaeo=Zw(URAOVWM;_9<!ETns(Jqi)XR$WgZvI+uf?CR)Hquw>z<dV0>+a3`kD0A?DjfIBK+151H6C#E}BfjVS?*EK}R*Z?zCG4VdJ4)6M^t@4qkxdrk}^>9xl{&TBc43CtN=ddI9shg2+@?FSzfalLX`};8;r~I?oOfH!XWW?vd8K9>a8#XK1EoPXqN+iajnmUWdrxa#3hkNhoB<QQSnJGn)&$`;L_|o4~Cc$MhQFQf3QZbE`Iyngu>@!LW*e?m=}ep*f~#Pqw!cCOtV&VNcGG*U+h@^>2yfA5oj#SVv>&a2cY>$lQ8(d_*JLWEcc3X!}iq80Yu^!2?MGOA61P{m(hAyXFwgA;%&@p2tg6V@OtNs7@lzs+e%L_Ku&$vn~hZS_*B9pdjYiD7?JAd(iqo7Jxm6*)D_ImXguNhXxVIGt)@j7ILK|2W4<iY1`;+&i)o{Y|55u&0h9yNFzklYz;)c@VoJIg|BNkUD+nqXbHiq8x{};PuyTWD$gl#jpg60bp<);83?O2tahnXW0+B*lbLqTSV%ZeLmFUgtd@g-U?3-Q>q47q*X0h-#J#|ote$U44V}1jd;#Z7{#<n31GZsQ+fb``oaxW6x=d&CK?*bxBOyVAc!=FXWPIkB)ROl=9KjP&Eh>*;61TPUdwzbcQ*r-<kwVn+e_LwAI-hfQOLF~_u%%anRU4lSHI=kUGU%_rzvxjAw2sqU2^^ky8ss!mMk_OgLj>B*KsmS(j0Hq-gLrhc4cD6`cYrj>*2OFkSbm1rFyaq{K5X5>h-(htR^pa@MK;$hk5fX%T@C}{OvF}0-rD#Hax?GVub`wB_^wmdat99uRSER|CGn52&~}mJfNM8YTJtC1^#qZdY#*-ev0nq%5@pYNAAqsis^TKOQ{Nm(vm)c<doSTShnfT514U(z09MSfCSE~`o-WRa6DbP<Xv2>%;>WJYz&&j-eBfg<k#5lTK9I}(aPm$I){ySm_NL71*}BnkSaspvTSBuGeq@sLDf4Tue)%5Q&U2z|9xN;U9fQE48;!B;#F>${cnJ~%@CKAGN_?ds?l><0=Y3U#Yzs%e#$8};Pg~YvFlvG_Zdcj(d+rp~lK<RttE((voAFWfHFf<6jc1zrT+rk)-}EWZ?NK25mNj-7Bf68tO-`t2SQnD58I860_G)&^{IJA69W9-{=<+XJX(c5o3P8ZtP3-sYy|G=&(qF<X3Tp2V8adppatxrBEFx4;J*gJmiqrTic^&nDoei>eIgudmoHV*`WMfVFn6BoQF@?7BgsVoAHIwvy>lmnb(N2X?#Y@OESg=UI#a)a%qC^7^b}B1~6APJ|IEZDfDC{UaR2&6y<s}z<DMOm3EsyP9QH?zB;Omt-fXE&%X%rj~F2O8s`DH&?(RB#ij|gncCQZ3Xca2(buCR85tdh`Xo?*g#{&r5Mrs!Egyo|LA+IXkg%!=r<5F8ZPrx?mrD|O0lnos~7r=khwXH|4;ky3sq&fU4(<?V~4%BgepFRcb}xb=hxsy3fp)sTTZBV;H(ER^cOQ80`Y2J|WiQN4F*HcHxc@)x)ogn+~U(e!Fge6TR_L>G{MMvl5qdI;h%%?uY)rh^q`9)jm4x6b6g)eC_<C&t|FtK(pb+`nsJ1!fZ6<cJ0roCoj&!d5f7un+CekvRnkZxSpvLY5Jt-Nm$6pVj&V|Ar{U6BHmB9D+oP87!%n5>TcszdmNXfCybBfcnB@;?_X`>lM1lt@zq*^2G^VjBt;cVC#qr)E$Xq2g~PNSb~*EdYFu!kxhIOOm=ODzT2wp`~`NRizFO(8Kn2%5`q#o(-zf%j9}pqE--=O<Uz?2Nr&>Ni*AReyx&2nl<@Ap8$f$Q>cD41)MB-J$IpNG(<wX8$$Tv&QI(`l6tv0s)Qe!!t)K!t3=&Ct5j$d#@)7v)XAoF;AHjcd?k5zeXaebpqe!T9SI>fX!dzoeF`;YisMH264U@e>9GuiDZkj3F+0B-da%eA|!{XTCu37l06?nxLjhCY>DT<<o=Y5OvZcQpQbaQbjBVTJeDZKa=dRpGW=9r47!)Wb2!`nK6k8ibv={!g#9B6`x6d3iGqihVP8cHxYs1giQJdc!I`4!&%tAMCS9L++U`ggIa_sYFGMbDFGolsNMKt?x2Z2Nm~CbS$6-@TYlb3D^K*-`4AT_zaXq?DN~2;dae8`Y(P#uN$3svO5}b+#BDunj0^i%X*}T<TV^fTRw_L4C8EfZUMY%cQ(+O|6;k>afyz={UK}SL|)}YGrW>T5z~SaX$&W<+=YiGlk=WX`5WaCY`&#1A+W#<+Jx^?_RELf~Z&6Yo@rr&NPaNy9zASi)^jHK73RcBCtR(CEJQ;53jGrX>zc7BAYhjY8u$K-z3Um(4<@0l`&S}0aWWwM64HejR#=l-#W)(kqP`N13s5oZath~wlA77rJ+!07Ph}{*_V-e0?rmgtE}BgqP<vS_0XyNy8?5<OT*i%vmDN)h3RRsO*SvjWqw^GF{M$rdF7Bg$JkCKqV&oz7m;w$3M0&5Xf|wj2e#W$ZjUj>n})a)Iy(F$dc0d&m9m&&-U`1uHmpI!yff}hy(q>~B56Y~*$bV+i2h&>i)8lX@B%B{ahL=bOdPH_zi`?d<J@4O@w6B&uE0)ib$a+IaDlTCnxxt+B>EO&pu=-t#O4k5UXSeuRv;(}`s>&~mh<rJd+Uh4IycoTsi`L8Z#?$@bLUD!Ihdp7#|%JL)rF&?AHr_m0m@FbgrJazq&Dy`@P@ZzP~vQ_@)S#_jzf|n=dFK7w;|^W+dYMB75RA{F5n0;r*QH{J4gV2Y_UWm%0|&p?SX)D-JL>)6q@k_W^u`C59+)j03I=$`l@w4nd|`Ms$(cEd$XR23pSr<F>Z(}a3CWP%S?N4p7mG(6a?RHG2P!C3c2mYFT-3m&uB=e;L`JXj$j6322_=dU1hkJF&&DDbT0&`p)n#g*{ygYIHch`V7e(>9vIK3WQ=*hl@=*t@DEaMLuAGYTTT##8aZJMW#E#f#Pl{nxFYn9?rXS^2oN+Ve=J=zEl?3TKTIPuWn#@K+4R-;tLb(GSa-wt9cI`=hvC!`I$iwWho^XWgFps;p(9$FXGT)<yNQ>p0Vv8B=-h8iN}fat{*4xrwakMkZ^5MZb0G7LH_aFdI=l4`rQa6VFI=hm;v_$$?l{xP%)vU)S|0s|KRd(BKHgP-qZAn)S%Y=bY%-e^_=5>|%(SBP2_T!wYOB$Qus`g$kAR4h%p>u*R^JSs{HXQ}O@JN;GI^z9GL^FrCWJjZtEKe`oCVGphR_k#iy5Cr&zJ%<@>bw<TPPnTO|}>hyUBAoav>emp=A=GRfi&Sg;M`EWBnii#ehCL!7|bTIW=opR6<;?&Sv+^&Ohk|X_P3LD`Lyv16LapN-v4(Eb8Q~S?l;t&+n_XKUqCY{%fH`d(FXke(3EQdYKR`e{ViQYI!YY#B3;j=K5je+2GU1YsR(@PuYwH690USSSX)^BZ6luf;aP)ZdXE@R9Lxu%K^6pN%p*>6Q6p*2nC^j#Ix(2?MTbQ!zP$?{Y~K_7!?rn9u1OY9pVNU%JOHFCrtj2p_dB`_H>t?+0p*I<q~nv=7ZnyJo5mIVsgPt*%C<(QdS8I>eO@YU&73$L2e%NQ2M!Bin%pFb-hduQ=P)8Q@?XhZ@#hVJ2rJHA*c=Jy9FBIWkp(yRe478`3$kMHDpveg*W-LAwuWxEUCX_aUQ!`Caxz=8@}zbOehx<QiB!?RP%&oV57bY|G>^p7or&{p;u6`W?jFal6gF@MsCOZz0+!kKPtgv+&~Cxg*|^&lbxQ67wfm4%VvB#ejFHC5ueq4u_5k7bs(Bsr3k){Wq^vDKwY9t`-cx|n~Ww`UCV*A8vHRNhjh`nsfqC}N*c1yF#4-#?$rVk-+p)ke9Tuo+-;&x0Ao@G3zl5ii~JD~G-Kgs_T~78#=Lk^R6!3|JNU{}-tCWGD*fPvhJD!OAr?S7B@uLDjp;W1{i!c!WU@@avkqzp+$>=<EpCca8PQoJZ_k&_uZqE?p?T<F(Ny)s`ZC!<WybGUs#5!?CLrx*5#9b#6>K<I-AFNK?>J%#H95bfTX$7N7hy67TE$)87okeUw4Wgx2uTr~6gG2vImBKc+bjLEP}yQt?3yXHqT&ypp-GlA;J&-VaZYW*!ZPi`DqkwVnG&qEG#cbbz<?2f)YBg7rNtWJULX2^KroLf#hp_?@Z8A086A+Bm2y=K2?ie1%$&?{=G}>aqofTX>{(Edpf4Fe^c}17z7<_}S8NZlE;V}+`oS>ea6uy>qE6d6^{a&{i*c8pDX-Q6VejR-m`)K@2+?i~s?a<NMON0(XIPe(`Ei(e<$FQkU~3vz+lY<UjBY`9eV)}X?U%0$8mL1%J~3<(h#^}ZIQ}h_KUfwrZXMEUsrejlg$mL9`dxEbM5vUKwW)bpK|iyd0$CR^0=M>qsRq1~HA05s)4%AMP@r5Nx~}-lZ8mOcHsZu)jT<cbn@f_!-W1oYx2P;~GwW|aSNVu3y+-WsD%3r0;9d_Jmjc#dA14juo12CKa*bt*kiB8+bZzWdnJ0mw<j$wcnoJYF?NTICC5i^ch>GU10*uh>amLB!Mkiq1o%0Md(ZWRcHQ8{zJK+=k3XnrQC%>VG`IBEv^jb#wh92n@pCvVr>s%=wI^3DDiGK3e1I*P2ZjFkX{dwmS@u9mp%8iQWXB^>OW>jfq$Z(^Nvo5dt4tTH81&9rgD`)bcb&ccnTbFYBB<=rjWH17{0xU&6)aV;|`h3e(h48H_%R^KL;Ek`J&^k42ZBArt$$Mz!gpM)Chz2m^j#Kds9|4zo49JSKAq-&)+-6lQfA0u4(g*F}z^0r2G}Zpw!FnBQ2hmmM(1SrjNfkjDdL=Bye@Ms&G_v)x0<j}wCjr#7&#%`GmbxJ|d9W@4)PM|WHwjs?fuGiOWd2KXw2SHi^1XX54q52NSxHCMlsIYyzwSq2vg~OZjE&{5Ru`V1^xV?GjQSn&>SnBmqLX#rLnl>x{cfHRS7o4Xw=j!Xk^3kis-+3NyC^$4m{3#jd_&Rt9&TC8xo$4{>Zx2Jm1shSFBrI7s6>NB`)g=T{(aDaZ>4u_tqlEbV_8~z)2X9Z646_xF2s+wel)hsnycNU02}WFq$62dd0GE65ZnT&7#k6lrju3Pv&jSRby;tPXH3QO%20cS%x;(ZIP#u@`OZjeTO2{##AgqzCaaPj{SQSF`WYTfdz8lE_2GJTg?iX~8qyK9*2xYQVhWs&qz7^QPHgRXHLM1!SyD3k-w+845+a0wg+T-bc<~=Nl_SqU2*K)plf{hsRG@;aVzX&&k*h6Jh$NCnIsA=#I<&EkrAv-Y@kuMPl_#s(&65CjxS#?Y2cgL5Lmeckx6vWCvZd5E1^7AzM}y$uX;&BsDVo+u&gm<IuncFg+WfAU9o?VMZ0MJj508{lJfG9M+naQRmu32i5h93TDFeeqmXG+%c|+D&lob*HJ!S{_BNyW-Mb#B*Ey~6gko`<7KL#!AyO8+|5df4bi-Y?1wyhiij>>@+oxGQw0sse|Dx45TwSPQ83Kl?NYMxu)i5s+OsA_f+=QB9o(O{Dvo+BThSb$9(bSjs8bN~U@X~<JkefBR(SUevdghu^W_H*k)GG#Hw5l6@)?9Zy~8^x0Tq*j{J0>t@uS0muVdivdo`U4N|r~8FuLp@O-e7-J^CFn^37;^nmP?`aI6?Et1!~=}&#C;qKt0R~!n>PXQ@KaZ*;@}GvQ=b}L3co=NwY(p7Bd^Oa^sdoHrv%}so*`H;w25)M+m-#L7obj3Xx;|4klPpoIz1su!uWXTn?70j0{A9Q9nZO%%1{Ab&(lV_97idICV#mn#tQ&L;gTPwK@X?mk~l?L0)u>|g$Q5n>}FU&<fSFZJ#7BPOnP4U!$TWPSMuuF1wH8hS`k5xb-lNbg8qc5s|;+3-aN3wqhIfPQ#}9;SQ))x`Z9UgX^vkE@fx>{=2e!K_cEq8wdYQ)Sdc7m)Q(Si?OQi5BFQ6lNy@l<F1FQ)Dmj+!&|Pk#;9)ZIiLSlg+jOHcemm=}N-lQ2ZXWf?x6Y^aS<f=VH`;#Py|3Gy7rwfZPE$S@o7o_P6_6aaq?M^58$y9f^5BG?mI<-4H_Cp40U+QL6u4ntJOjC&P!l5dmXSOGNsy6t)xf6Us~)QXtF=FVX`lf4&}z2_@Q{aVyu#Du=0@BWPdcYb>EP6=3h~+OlF<er{9#2zx9(UGb+#u{inMZS$qJTps7l}l9&8kNskoxKtquM_S+Q9QS(=0;p}C^i|2*bHHC|wSOH&&M$OveDkGS|6B0DRscPL}VqGfAp#?kmrP}0aTBEadl%9(5%kQ7f-x=u<Li^A-Vph%fHmGxA!6hWlfmfi=))yZNr%3is;Ah1QLaD=J0Msh2Y5i??xm=@q7{8i-MczSjsF|C#bpc}{%9*jJf1mR#`RP4F&WsHXHCZh1ErHWOVkN^PN2Wk&trjef58mw~zuF2ok^n2!6(qug<Bdm3tD2~1C(q<_%L7EzcmOumSTog$(XZ5q>D^7f}SX;pr*WU+dwy1M=KOZCL_%1MsYZz1&GP6kEX0c+{#7E)&4_*@GlZgZM)Kl8#4S{VIBJZ+E?v0swM=8q2a>kKHkeDmjZpIoA*hO#k(kzXj={Xp=&Roy3#&F*YC5BG;0i7iANy(B=w~lRBySvDcU7CzRsMKqhx3$%LUnv%Gv|(E2974^minB6KiRKcle6V%jg(9bvTAsYv8UZVVO!910`RiQSY1zU!-3BBwh&H1pS;Y)4NEScTH1i?EO8!t4PI*HGZMwL&<)<d|&I@vLy#>eok7fk}X6!Q5{Gkr>Ahto@n*FY?3*RMexDhy-MU8ezD?b+padlR4{EER+AnoC~|HIf}4K%lK<uQXS#s5@&LcUmm(!&ByCZWa4XsgRqC=y|Fca&MLK$1+r!B><r5Ou`*6tdzls5ryw7?g@rnQ$_RZ4PRTVWNBuOC;J73HNL{EaF-LYnVLmsr)!*)dONL`bDJ`H44n7uQg=2_hq-db&&|jg8<ff9h_NxgyMT5(Rn5FT|bwKJLeup!~6+$jN#;o>eXB7xAN7jZ5#kN-nbaw)S#)E?OL&3!g~y!^I|;nV3@xfa1^~en6&$yi{i9|Nr;Ae-M2(t%$j!aAW-b9Vqj=$Vcfh4pnHc`6v-jYN-z`xYA>qC&~3Fd^+?DD1js=^P(gR4ST^W=;L!hz6L#=JT3I6}$%K-P$qHCfBbh7paYCLggPKT*G9?I1VJCP5W5FZ%HOE{iO+a_mA@atQt%dXRQ8NnEIF}~Qa6VA^jc{4|n7iAXB+<!j?2c=|h371tWtjAD1431}^X3^kZ<~&OwDQuwJ@g)FisRi~0$Nx-w*S#4P&(|KX^B&S5hBSVe1U225*d3G3MNRI(j7Y9AE4$(^PNHr9byhn;g$p3x&rE~R3T2#kcip<Uzy+vFSr7$Rgnyi{sUv{&xu6B-S-IOpW=81=&u=Jzf!e*ZQxt9Q-IR37!-2iYG{v`%|(`0_U1}&nTSX}NXmdO9ttm>AQ}Sj0saB*zTLOw?i*W#JICGytSo3zc=9<17(+%J?(L0YN!mFhU_rx$q4uTnfW#2F=a*y(3iW*|7qPA=ezsU+3(|e7$BZ+rC>{@8x%`uZfcLL&-Icmsr`1;a(VxqlEAx+^yDrWDmHpq|>+}Qf$Ff496Dzdoy)r;JV)Z!%xCC&~%2%E@N^KMagkVb1LgWIPhjJG!^{?x#q0tS|nzpf=GNw`<pkV)>yOra<zT5!Y4OKF#54d=Ng_~lN8Xk45$vclnkW^fI0^iD2?XlO5y0#aj_hHW3v5x<kBjJxx>tDzsdJLH@w%9(`;))}WUnc<2UDppo;jQjWoU<shg??4MQM-cH7={_VgkBK9@CybEof|t=^>KVipd(|`_2Pi&;J^Uzf8}Iwf(8%}Abwi?#c((y3=cA3*vi64Q363TZPN^`+ylmd;VoPt%j?(&ZPWI=3xVMbjSQ+W&@L#j4wPVh;Bdx?3GN043s8K>8Jh(f&<u_IVr7Hvihw~16E0ZsK?NHP4uu9D)Q~rIqmh6E8ZwL2B#B27ONZ#W^{w{j>`xtwu9e!%665LA;Y*1mk|l;Z&Eqgifg;|QVnT~?gjP$535)8aDoI&RQZbb(F`Y<Mn!iQ!uY|*hxcY129^!BISXPpn)?qY)I)|IJt@v;Ks&&=1`uA;>=J((D_lL%6XKXee9K1n5G9f%T0bb*_NspPvX|7M^r#?yR)t0c1cgAj-JoBGC)vk{?tZAlvU28sE{kg7=v!(L6k(Su4t=2ajvwn@&=!)yT7eD@J>7zW=(kee?)J2VH@W$E<w`n%b{iuQWGyfmz$1AON(PHIl`$=*5gZ^#XBlh0B$!KI?ZJ*PXv)Uu3vu13y`g@J8xwm#0mtk(k(%bipe|vN*+cR5lUm}F1UBA+det!2tEYB&4t`kqKjy_qQ8kWCuaoXP4qPx;f>nGcLug&0$uJohEOsA_W5yHDlMDC1Rh0~*q$`sLglKs_aEisa9DKnRA7OnJ5ED$0?FcYy;P0=<%0>==&U1-J_^A}@D=lsK^3K0Lq|3v&w?Z>K^PRUuXCOE!HZ(bvBp1VYD0*Wgyt`%lg$5-why?HU&8O$@^DJL5CuT8LP1J+x`P80Vy-Nf&DM%$-P)XL;@H?g9Ftgn*NEJkeKLao;EM!*+s;)Xdz5XMkp(S5;nkuZ7A@*5ZtAkXC3s=hxfet(RihYq$5G{cCk$ddyM9nKba#kz39gLi=f2xq<QTMvaoSzC`7!Wgg5OQRT9JFc?h1Z`^rrz7AIuaAr5Bo23Mf22oR%R_B+NTiWN3|>Sm!)+P)X0G;GfCp8)SQ>R5O7X)utet#vaw07&JK3OOLuktx3T^9q8@l9Mda<&zyshHSm%DU0B$G(rt^O7Rx61b`-zvn{VmcX18&let=-Fs-{!+?)kvo=V$V(f;$a@(PJN2?vwn+#zX?D2539(*8v3_()^LDW!1;z9)s1&?jyy%fe_YRD1irU6pYSk!KR<KQSx_zto@mutrSw}H`i|vzslU$hqFL;4nNZ?SnhT1PLq+Ms;7iz0zYkLJ=%qEerV#PzH5v0rTwf?_dJ0-t%F?;OBU{2LG-z1To!_fc%u}Ugbi4AY$Q(lpC>W(vZsps2$k5&|8OU4+;vY0LLcIdDS>Nt!TIhKLY`%n~mTr8+{M{zxG`c}7&b^c(x{+BxkHRx~Ha{95;8`3}t%1d#$bL{T&U=|*{d7?-MgXfyF6M_fix$x)Dlm}&@Jg8|up8xm|x<gpnB@R5WNP$HMA}k{8xV#IF5U-ER#r?-le%d6D8Yt6N(ZYmF1&tHA*swtb%i0&**1waGST3XV7(D0#a=Tuj2r2qSty}z(K;yVej8n5%495|_Vi*b}0V8&;Siz{kc3wv82>1A2y8YXy8Cy!TN1}W@`0;a=6Ma64GR1P^-h1hNQMNaGj#<A%iML`cDfU(Kdq3OP_jAbNzV}wy-8Pxna1lC_wFc{X>o##1KgW6gHtso1YsPoOxZ3>N7p=r<hwI!nTlM8)=igR+qaqN$ywN%1_~DgnK6BRd>eEarOq%|)v37C?-4hm1rxNX?nJy+tQBJfE+|pxtJi*XR&NXvywm&Z&IgP|?8PRSWDe-X0qLNd~b8j=Vu~L-cDwRqUKM@5{k*pxm1}z|RDss$G9x;c}BsVU?J2=kCP$VZi5zYBAKYSjLng?WxH5>j)KU_`5=0iYq9FXbo4Bvq0*nAkUaXp)JI`>ghQc~`Gl<hHAUPR8>BG;Qo0(tHb9UUARoXwdQyqojk;5EKxGIi?KwuwYWf&__<>-w?+tBE~^+RN_``I`E<&8@O&C7IcA#w?U>+16P~pqvEO8hzt-1o;Q_8G$~3f<9%YS(arTtm!PXBQPb>-fF?NciUx@UFQ)?73S;yIzO%MMMUfAB+A%kAk)*OO!RZbxL4t4CYEOBjFH30>1AIjV?8I?>gh!5K7C@A7rmC0uQ8Su+t*Gv-(=30^U>kKxj36^=I*7B@oyRbC;-b2PS1)aFq=}><<YdmZZjvXZ1Z2V`w%Dco{hV&?SDd{_mj<TpZq^VAuAHvuB)rLzOA)h7j!=%&fb~v&(HsZ>NRzDvh0i}X#GjV^7!1b5~dPgF;lfwkX8%MSOZL+x2)vYnk5Ic0HZ(v92}5H<l%TQ6pV&}9_R-TaX+e8prE$jLaMD}S3ZAJE<Chr4F@@8*R2GR4kgzgmF>>lxJ8B2NoWwGm^WVjPQW_T1WPvp0$Q5047j`Eh75~1<l5KL+}4PPV@UtK`Rl7tIGL*SoEol=(l+VIssQ0Us5cO_+YxvOlGYH)(JtaD0u&s_12d5c;|)Np(tg4kkKH%zQZ87&s`cb>jvC`aOrC&|9`mH#2q(&AR1a-*@w0jCqm|u!?BdStYbqNkY9IPA<-#>FgW^a8>J~HGKn?Vi(Wrdt+XlcBQd$HiAj>`;AFT0K;+TSTAM$3&KJMnrTFPb6+wN4iK%7o%-!Er2{w{{D<za6U651uiF^14fDt`pgVsNz0coFo=uDkl`1LUz2X_9<k(ffvQwk7cfn!e=cnaCtd`7?9uk_frDNV+T}IRs&^+FYjPiIiP1dk1yOr^vv01L9}oX!a^xMGm>N0D&yQ4j@|ChA+VfTqHivYE(H8J#Ycfd~!jRj_))|k|T4NJc}iqtiU0f056I#42Ce)O_m-&$`2PTThVbt5?vDiz$s%?=#ld<rO6vJo1vtvbhJF%B=s-7ug>Z&K$SIQEGPX`y$+!3kUv<Gc})ldg8&uWo=y}xo0v0)#N=?_zUFEC`>%*x9i~QOx$gd4v8C}@g`K9SVk}_g(dU9+DEa%Ba@!?j&n&k|dw?L=<(XD?Dd`ChC8+T-wbTuVt2-OVlet>-(S`->_y(r>G)<WPNUBzv#RSvrR<?B~;>1(T528`CMN$h9-T~T0K=@Z}y}>qP<#y@!a%^f`gqdFa%F<PMdy=tbf(toulCPQ}q<I$d%<t!^<JHbNXTrDa28ALZPXhN<epqEzHxOM04IPxS@&2hF*k6wgf|nnORFp5U?=hw~c0lhrh&(|WlUpJohAvHaF#FGBhs_;|=`6BXaV!@Qx9;5-;nSQjC2lgXcn`AY=JT~g#`dHRD7-blMWF*J%NSb0Z_(hRMTrke_`A|AO7Xnj{*<}q%%?Cicse_BwPaD?0gd<)YJl>=7xNu-f1d@3@BeM0D}1aBn<6YVth(7leqvzX5w{y*AcD*jr3`6j7be%}`C?P|>8AXsCG&F>B$CC#aJU^th%!I?FQpGb@Lq1tB70yONK)*J9T_%@#Sn*X{_PRy46P@>@(b*0IKmr8XE?y;^cHTGPWG><yO-tNCc&w?=(+tb<f%}opFGE?t$tCE2Yd>;p3fK|X(#`ebtm4(j7#>rSzbO+kZe9;Bqet!CDf_oQHklo=eq-y4flYFrYZHt{_vS8<vs0w<L_z>!MA!%LDvpz`*TJcTf^E%5mH64ko5Y<UyguztW`YK_@`Hj=12>3L|A{&48<=#YzZ3plSq^cgc!lg`kruIM0H?A_o;`2<z9uun}^jG=tu~)h~4-Y4Q9}eMEOv;Wa^+$k&4^9!kiPt8swKih%nRLnf<UzX^NXBR@I2(MY4d00?8KfqZ1=6+nedKA4H-~$Mm~U#)Eb-%AD_(EzJBh_E1ch`Qkp6!xpu(EnaGJn|q*7fw0)q@r9WB506@rUE1&xGf@`YtbaG$qODdy)K~UFDb1Acf1ayY*+w5(AIbBKG6#-i&A1J_<i!R%7+gl)&4-HH_NlHBX*f^E6(gCD{Zk54L6fQto(u2dV9R~3r9Bq?)#Aj7!c|><>chM(8`XbMgywd%lNYgn@g#BRDIL7hcp4UrZO~XB@wNYk@U7|qx&p^AHtQu+-0n~k2mJ-ypuA&(5<PFS%op3+(>L74YEUeSC0?J-k9Bp}E%ieD*<kR%@4gja!0r&TI`CDM*C`l%6;*^k+J;ULRe-{zSMgt@;Xy@UWQz*E>q_8#L9~Bc7?HSqzk|<NgVJR0Ejd^W?7xak={mf$=$otv8jx&u?&Nj)fA>-lq;zHd!^p1_FrG|QDb^DlqT?uwep0~NQijbo{tY3Jj8>lJsE`=L5}zY*Rq+NR9}>EH{>a~P=iL+A<_ITHb)IY`OcNdOz&7X8Y(nvmq&TrA4E&TPxcwSC*w8K{ASp#5yg!)0dR7=!+(i&_UBV*4sxoc&rxZWT#7kED?D${6uvkuP;8O7RT^VRoh;>*jt3^6ZjG$E>(3mh$z(AwSUi79TW))}BBDWxV;jiv1&=>9ITf$B(`qV{lpnnEKa_RCAaJ%VeG2IBD&41dwRM<D7=)0U~r$zG=@*H7Ej#!z86?g-3@tY4&#Y)YFX&OTeMm6?ziIFwl6f{nXoAcMjd4#x~bfc_Goe6)8dddL8x~V1;ZW#367PP;yP`Wa?lcnJG(U9AE(ijf;H)<ZkWw;tqbN&bD8mFqRO#Z35&A*@?W&)QbAaEC?T7h05ZEe_5?g@nKfi<#BBt$*O=sC6f&Qa=gYxC}9tOi{<bDsbLB<Vil-P-w=4C%ZOGycwCKG(lacps=wZ*0y(?B`QqycJ6i^IM7_X0Az@XegJ&`7(Fa8dX!1M0Pw#NNQrj#7A+Ykv2}Lr6{|#U{{ld+r#bO7B3s4575;Y9l}VwXf&%FIQ8!;#RAE!okvR<$TW=0$S@pnjr6__%@ch)(QKfIZpOvY$VX5S13QT*DQt{*@J%)3IYne+c!E(cSUs61#YU9^fTHfMDt0>gB`8Er9mTmK_-`i2H}(*R9J7qbj4|D0^F-$wpW}2HKU4{Q5?i#jJqn(Oc32b24Be2eYJ$lIRH5^P>}Cp!*@NUXrsEgeJr{&%Hlu*B(o~s8+Ff(=cBanYtLHqMygY5KaBYW|H9WyK8h)x_rQgJAU_<{={IwBXUFM}xK}L0iLmj^;0AM!&YyR)>b`{sO!A_u!e#I924GSPfW=TEF=IL{WwS}g-6?{QANt7iy0@I^wy{$5=f}m|3BQ<XLLY(ZWN&Gf#eMrO&`|3BT)KTIAc_}e3db6CMif0X3@MuV2--g1X`>&#g!hhI31UWAA84;M!Ha?aF!zu)82)O+k)Ii&<B_g1GxWd0E=}?1#4hSC*t-?r3#gSi}0{i&dW5FlQ6iysIBK`Qny;a#rlpnRsnspJ>Y%f|>taIIJ1#OyH_Tk7j{N3bwg_{#a4JYE$N)}Bn=NIqE2_J)8Ze6evsV4I!>aS#JAK~B%x%nGkZiXjn&7F2i@5ZS$eJ@ylDgqwO<Tb3x->S@f77guTDjzW|nFFWd>rXa!v{i^s(ukHH%^<d;&|jY7P0lHLJraV2X){4S&x%rHveGqx3Fh9O00SERG1PG!HJ~PdH~)TSIMYQf!3(S(xF-q5NC`m8NOl~L$83PNr7cr2d3NJoY5Gk&GES|coSe=n<WQKg_AM{MYi_df?n{w1FAJrkr7M<f`Wj3Y$oiS2Vg;6+*k7X{Gz&f2?aX~D!MKKg1W0PuG9j&~4<gtyCTH?JC`Zd<3_5K>puG!bGw`&18>VLdQEqB07&+MrJVa2F6ifR8!-jE0Xf>itpn-n}Egn>f1<!G1#;}O^kP3?yb$|{(LwMouSC>{umW16RXKjRaF-t#InW=162nHHUZlkCUbQ8B72<5OP6?)sSL^aY3Qt}B=woH;Q`IK}_GKHa&-YOBhM7n+Qg-`oDl)GFV#p<1@uJ6%;_(S|IjOc$EAeIYy=~2?!f%QEjH|^-5a&%X&9c2Iuz;Ug%`Dmr>8pTBB_5}cC5M7sqU7vf(iYVnp2)6g4|6&fzAH|+PNwNeYBv7E<*xtA`sS=rBa4@24%A^g!8=?Q8LGc9%`X{swXLd!%@ctMATG6ILNzT7VJOs2A`ybw3HGL5hRMykQBi~A(1^9WDe(+NhVc}<!0+Lyj2}-a5ip@{iK_zGYeY)!RTOI5(II$ZteBr}?(%zi3rzBBqmiP~q503=m@1Jzl7tH(zJ<!XAw#!_g?+?^O(Cujx3a%ChLVqGsH-R|7dSGDie2Bd}(9$&`nI9EBBs)odWzWO;Tk2UKl-YxP@TXN4{!SCzHaf_1r%6d>wGjM+dSe%HtB$(oL2#Wu=%4HFb1Do~b0vfQef$>83x@3H!mx>B#W(iD%}>zhbOzJvS1#bo7(Q#3WQC6u0<Xl&e5$`&f;<+XlSuRSDP?Hedkzl?5tAKJAbIan#b-BlsbWD;J~Et9aA;C?I|D#oD<i52?6Zu=Wt&T(y&D;!)s1J3wGe01yMre!$C;)yz3^h*iOob*Zv5I*5%@;aW{nw(nWQ4#A_e-a1@opRJU+diY+!uniYHfe{M6}2Hq{M%4eEM%Vv*yUYxEvr!h~Z&jAM?OEZ3`0uJ(4N6eJ4$AEnBI<6s9gW#%dBN<BAmcE^c{`cBltb$#QnWG70vO03_Z8_3XDP$Ye^`BeR$V+R~V@~hLa>q8iR7^N<gp)uMcVILvVJm(=7k`uBHg7lCr?-LQCR&V&Ad5_@6M)C-ygzQA2PMI~J+o%uhO$b~z4P>%FOp^Lg5_(FisgMRXi;6u?z2i~0Vin!t7+mW6)(8D>G#_^xZ;>>G^}2Q1J-(sXvQKkSap$Duo$cV&7?qGdDcKUA=E(I1<FEz?;O8KA(W!?GPy)qWfNiDtj(Z4@9SjpA(75>2>AEjc1N1B_w_(Ent?W~Ey_tb`8aGRtiT|S(vXLqNE=tYPY){y>Z{+9%GzUG$(hGhhXT~_BAid8LQSS@>k<c3<QSrr*R(70HtMNjJ!M{$)#{j#)`7UrnyM5vX$)Eg!_YPnP%Bvi+q`v%bwO|C-L>lxggP~BrNQ+wtaKHTq-rgczB`%VqQykK;|3JDO+ff963<O4|q_FqwS|-T7ZfGIP@@kOotWN_kK;N;D=#Nb=fI%~7^oL1mJ=q_MMNhYWu#s+YY)gK}A;V|YX%Jlr%tv9<GiQ~tsOc%^bnXe|bcI=}bjKmHR&QSI7)i4%?^L;INmWqB<mi5?RM+hsq|-5MZ0HE(-bMUvqtgcBg^lXco<64&dL)%<4#g`<zA<vNC~1{MpCIIH**wgR!-ENp0F^bF)cQOe_{PwVi@dkPH#ONgOXHIKp9{yW#Fz6%0AA$jNn!YBhOh6J%T{8fGUegACa`=bIk>w{fdDEa#Sw+5F!Pcz$cMjN|4}@&*gUH)hatoS*g?XY2StmR%$=P$;3`cXXTL=vanhD{lqPxLCVsS{NEL4>@Ht5hBXrE4FTblBsBsH71UEp^Sd$k;v@%MlJ;!yZP?A!iktzx+vj%%X*MZ3>eAmI%3y1>s>84I~Q*d04-1X`H;qF0{4V08XXD$?)`M!-A&nN7(Jm_C>;(Q%crN8)}LE;Zbbk7XWfyl$d6z$$7baL<RUH}|i`cqLySYdNa6XkWd(uZma>bN}o;|;Ox9|70}<juOiIs#1Ujbi)f?qN!n`5OW(;&Pc5d0@Dzn!jq8){xW&MxPQ6Uy8lOiB;lPOQjJP0<0=GSaA2fy+qA_OIFX8KEeZrmx)BGgFP|vk&&XH26ZEl3-jKT5QHm&YH-7PDoY%GSx6NcKdNA7w7a+evYS8O4h>MszT$pi4}4%s^FV2nx277ZIN`7j#&tmoXljJrK<*8@=T-a;Woy>x9b{4q1{zFa^h)U<*Kg6)IM#L&AAoepns%1pS?B2T2YwAEZcg;2?oAu{eMp%kT<#nn&!cv&9L?qAn;%9v;UBEiJZEiMY2xz`Ib*(%qV&~3(z}ka@Wn)ne0S7dgV>T(K4Bmn$17!Ngh`b8c^?}SDW_S;mP^$%ASkhi;C-6zB0IyFdWOtcaEvkrl(W15gAKoH*#@USGq*z8=bcs@%P$VPzcx3^>GW2@b>;U;7cDGbAk3<NVz`{)(Y>2g@^;Qi;Ynr!9-s>_1YSeE*447SLrs(cZ&2-&L_>{wcA1FN?cEPPPFFOc{ueKEw>jAky@Km3wu+<YBGYH9#rf%zY#ABF))ONZ=tRiH=#ckC3C7d1;}c`tKgD9D>QWVGE}LJ6NUpk+cJ~iM`Y9)eiem-a>~ehBn^`Oo^Nd4HscDTITXasJBQ2q$kQ1#nL@wZgUNuHi<<`n3!#I-OqPm9f)0o`x60^3?akHTLEdL4<BPXKdCfJan_zPFZy?ulXxzpJ_zVcxLHPkobFX8o%1lG(XIzHl+Tu*OAuJL|>V2=9il^)Hol*Kd`Y|2?V$!#<UdlfaEQziWe+8iLb>a6bi5h3z2pFjtmh!VRjH6{B{k@i)^V<*7k9d63;U;5;O*z6x<S0_K%2;3bxAUk{O<Q+7chuOG2AA9J#kHXZeoYa3Gh|&i403xWUFd>jGY;EM}i2IKKt2^cDo$K~6(UXkgStO`<u%;Z;B_p^Yh!4c^j{nIW7C>tqNvi<`Od+*{m}9BG<X7rna{Vi%zg?fo`ulO_VEXL2t)Di7M7c@yCvs8GR22^J2&J_Jn?hx;UBBrEbeP>QE?y8q!2^QK-Xz#81K82KAc+F)x1ln^^79iln8Wuyx^zq&$MYqW157D!>qe|vvs$b^LQ@m>W&$V*%lDTKB|4gjA8Q7^SVa-EUyHX_TW2pr?Z}%*Ngd_KcEJ1k!5b>wbH%*sSRgY}+XtguXG$*J98;s_5C^H{4^vp+FBSeRh5yd@2s36`^Z{D3a_~cHDq3>{y(CFPk2RedL%ifbYhcJuPCcaXW?S=)=UznIaz!i;a%#xKVbu=fQi`Tg(&*93#LUs0(!>L>DLK$W!oYSDMSl}KFdb;FpLH_xV|enLA&yYm4yf4LCO4NGflqJ$nUb`s?62s>-@+4WJXRY+Yu-!}@L@T!5yf#kH-6M@mwYRZOe_GuA?5Dh>VB8)-Efv{`$(fqn2&fG4Zf)W4}~zl?kGYabi5ppZ6lUO9_P)y9`^t>kp+Q%J_m1rP32dFEDZ@dQBrsaY5jJdLYPyYMPnCsb~n+Kk6zPYpK{nsz*2&3vRaE(&u4>o0l-8fEb0rmgMoJ7t^{=9EbCk~IRPslV_R+`-!akagX~k<cvT=yQM8)SbBg2Oea|Bxi3-vnp#cydkKk4!>dC%%{t$P<E|s@E&S2w=v7d_=CRK5EcKp%`5Jj0nj~$<!cf+4rYggYI8ZbGiit5&rRAsp@M5IXk<-UPwUuwHVKJ5lNCftRLUARP>3#>N9vt`T(Hmxs!9Dr<VgWy8}f_&GFs6d*QiC72Ejl4ld3^0{b&Fn9NW=6`#(W%vJet?fv0fK6Jd~Dc$MLqzRZAkFlgZu<63^DeE!F@Z5?R*ck0?pS#QSqeNFlA9#+8ad=6;<1|JfHR=cO|P&9L>Z1+6J-_q72+gU4-)!HIE9On-B!m1*pMsjib<RV9@)+2K@7JGPo$2T_i`G5-YEsUt*T}Xv3(Rjw9=%1ZA#%Y^#(Q9ANYcy@#||^+1~`PJ?z~WQGfp`pP@)3P*?~4G1PM?#7JfZ?Mc^xYy>p;|CB2X8fW0q70RDZX;F#bc<7Imk+lnam6}h3!_`WL1D!bEy_@<Q-L83lpQc0(d63z?m}v({K$VNX>TqX@>AH66btf3AQhkBWt$&a4oaFLCH6CT2p0Bej8ouV(h4#|#TWK%9dn(?YDx&4@sFxTk`V0R<PV}IJXmSCxVgr;04bS>LGue&!%=~e9P=s`2Px~OZ7vZwFkzWz0!>HGZqt)O2v-@L9UhnjTuSbajRtq0gVLImp9{&OK>caiq{DerLL1R+gU<N-8d@}w=oU_n1PuxXb+x=aya#zXQ3D{rwiTHiTE>9nS(p&8!`)YTuLie<LvU)x-Tcz~t+N(};R9ZNSmAtnN3;eU>~K%I=>He~Gg`iI#JGDmbHhf8F(pB6-}QqS2JS5NGtn|RiKp%f#O(hb2I`y#H#t0pLmG5Z6Ek+7L}Pf`Kut;r0Qm1`2O|^i$M*ic)?Kzh(_`NL6o8-}5oJs3^koGh9I4}v2Z|oJ^<hQ{*NiAz#wjNHgEhT<8`VNC1(*A|+vxE+nbOng25I$*q(|8D2(#o|xpA6TkeBR$g;vk&=vi4qZC?$Ch%a=&DD>3xUs9320+~vBE2V5N)hC><(D_8#fZ0}eMf|$ksvF{TW7_J@#I=&Ja}J%O@Gzl;uqDGg7&J^O1OS7yjqq!@i6g?hIjLerBCSt6Lp!$?Xcv-qo+%Ip8sHl=2mw_=2YAb<4y6(Q*+mXkn+;os85iqvZTt2wgv0fGoR)8NI96~bQ#ZiV-_z_xd(+Jc>(>k(0~a`>15Zlq#TQUJiJ4|8ksM{~Poa|vWq=eif=cFLOC1wjb%voW&Kn+TVTqGO$7u^s6I#EM+flO{<3gHpY(ar&`8=#H;_+pa`HTV7*UK9dZsYFbqgrO8rd+>+?rH0%*Y3awJP;LyKgKtrYB5{c%EtTf<iMF>*PvJnlb<>41seRE_X3LVGH^QBf&iAs(jeFq_D>eQyXGmLJPK8ETH6GImN`CcdfMl^5DExKbC_=L(FtZ-?`TW+qjmqcmTSTCa*AWUY`U}b-fJ=k7HGIV1Ox<9<0WDta{ZF4jua|VbNbQ%6}?>?8IiJrH^2VgB8E7R(PB-)>}ZTyf?BBk$Ma&uVg#B!U#4?ca-X&PfN&~76=>jmUeK&fLRRQ(d<Z#~dw{+VV-h);9Hn+_3TlZ8aOl^dHGd<~($`?sWdosh<SvsCmZEA_(VWqy5yszEi4e3#k`FcL&8-1gmDrn;GjSW3|9)sG+}xe<SAiMUP;Zn6>2TU)3c;tg!x7;rccM}&2ol9lg=<Oc&@p<D$Y*#~T@QT6|2ht-<_!@CFMr^9Js<Pn8NFNyP#H#&z4}p30ueXcDowx>@yG<+IH^FCs%tQ47mTUe$uN=3GLuaQm^L1N+Zj%rd2m4vYb?#VLbZ^r<VL>~Y7uOKNM1OYjotEP{r5nh9@zy0ie3YJ=6-PMaWY&m$Su~m*jxw6?ek$6<`@r*m$LH7oYUxvWHt$THwGDw*&a8m9h<9DfaT<6OEM;19-VlC--g*S9G#2VMUd%CE#|EW&B+?dKYKWuO_cVGR1m!FbuEBE3>oQ#6ivaC;swDJe_A!pI_s9Mw)?(i1u7B{jI3jtixb#lrWimq5}??5V8Ar*u&VCNvw3aHT~&83z2wiN&ogo?WmCgm&<)&x`!ok6tl>f(HgK>7Htu%~wS>s!NRiBetk+|33j0K{7Z~06&}yRDZ^&-(ec?ChROrd5VucC$aI9kg+2MyKL*0k}%+8Ii8{4_t$-iw{1{w?%pmdEouA{@kA1lsw1}Ku`(uyjaLlD$3u<>wqdDmrSn+V6Nf`5;#2~*LAJUgvkOUSwM%1$OXOROdbGJfrKz|>|bEH_#2`OhnuflZ@f@X*FJm{^dnLOLvQjkxZuFlGEz7X&y65Z0HPLt(_K<@)*|C=iEO`v2c+!!Fw-@tGH26^prXV$5kEfohbxkzZQzvH0*y4%zvd`Gu7P&jAvoEzLt4iP<}-E&Cv!;orw0PX<{frp^{P+~@cj%=Z`fI#$n?mqB2c>`-v$&P)UvLNVTlDPk@SSL01%wANhwc&*t=%l8JW)`EESb=>eZexAI%70YP$nTmR%4Ld^XjNoxIGyJ~q(@+`CxSe%FthTe$dZWHE4piz1tWdf#zgUyYF$#v*`Q=jc!Y_>G(xaZppLqYL-uT4i(3~5cJ?(P2&B?HnZ6q6UlcY!a-IB>;!T}~iPa}A_1qryO>|Cv)wbU3VdxENfPieC{@QuFPwpHA0PpCun!!A@&pEx)D#>y6>0B*GK47eQGlZ8&076uKw81x<yAo4hfq?y+wLP^qmdZCYIKjiP&y^ZqmKJI*eSYHE5FN$FkHV%{-0dBlR)J@v?s%MHrp#IFaW8ncManQHY&=?v}Vm<Z?OBZPBL`%#V*Jr^AcQehL#yC!>%3j!dc-(WWJF}_5KqywbK3uGuFVAV1CQmyt0D<75I<e@KtQB?xwP2N-r-UX@-+NeF$KW)yD@6k=hWKP@k#y8&@-Ui83}K3kSBGu9KPbzme{Udj_%oQ-<C57XpY%)41HPDuh7(B2G#$Pc9$;^}+*3{B<bry35(=_$swi<V(ewA(0Hqg9uJ8p10t#$iul@97nCe%xnnPU3JqMAgE#zf)zcQN$GVBcq1py`7O-2I7+N2x=bZ8I4_sM})KC8O7<jZh*S-#bM@1RMY2FTv3Yu51(MaY_JE$fn6gG*^G$aK78RqR0Ln#9siIz)}NQ}!wI>O<q1uq+)F2c>6g_*QXu5dqzvRAO;Q7dc?gR<Uh7ig5<K<PRjwplW=(u08ikfeu99mWMWUxN~)!{6%L|-aeeM_#<YN>0jC28$&My1u=eRwOPg54}tr$_c2t|IYwMrq))e_6ZE8NvZ{=|I8iC&v%c(3#DYeNfc}yTvVM))XzJ$6aKJ9T9o9txTE$?lbQHx6_h>$87}g~T0%Hp?*Z2uu2#&sQDsYKRV>_2qF)RanS?J{E#nH^R#aU5rLKD^)UH{-W^;Ew$m=%<kc?QItSvZZRLR6nhmaL}9{G@Ujs`DF2H{bW}daYvf&HAvR_ec2s7bDP-i<tD`PnoMqnX|oC@<?*F;iLI>6M8=agmQ0J|5FR^>x<jmIN(X0>{*pD^*g25pCq-P_OJ_68dbH=-t-;{M|h#pW$ZM4!@wFp>@0|Rk|?=Bx(ls9(L3fcD36n!R=d@J;hm$`mu$E!JgAR$htne#Ha*7<zu9SaY{O);PKz{_WU=8uw&iVhS|Yw>S}-a&4r#Pn*NYkp#Sqgnf6Z)H6*Dd_6^=EzfZ;33nC_pM0pM)xS_AH75wjSr<y-g1C@aahh7i>`nu~j8T6K;o*6HqnP6uIUN9&HtL>_KJrp*B~>&%R0Zf_++a$j%|KV~p>qu8V{gZq&XCfN*8n7Sch2Ze~OZfS-zNi*BFx`sLt%{y$~>`#`iIDEP;*6RyQ8Yef?Ob&dkuuA&*Ehc5D7a>AaE}~X3gVSEaI7H2mf47ine!Q3<j0yrNd|vrvS5X6r0bxTPq{ngTR?FaP!^mg?rgIYKHlPTa0{@^9S2VQ*n>)pD2}L`_(5+CI2W^ym1eFsY)rdW{B~opc1^b<NPSZc;I-LZt(1zNUL?AQFT@_HCgtFrDQ+xi%pYT57>u3E9nuh7m?^YYAZDr{;!cYil?OW0}F9yl>KYWXktLp|zQ0wC`D-CXNMJ6l=vS%2jvt2cj!mbELYt7CiYw3mH_sqt^gX{_&Q%GHJd0AkX`|hOh=ZQlhe58!v49d*EpfOntwZ_)l&7;uq!HkVV)WSC_^>*nj+0bQyBvPny$XJ`~cZI!x^k#@5TWvOH2$@(OicFRrq_}t$SH6#(Fx6Eg1H8d2i}VF@uTh<0tj7vy#y4MS;)>AKFka@SOcV%*1ap5gcdv*js=1H6Th@7Cwucu@YU<#!@U8J+#16JCmr%riL=id|BI*k^z4Cksx2?!4zF0JehF^YbnnXU{<;JTlTIEP|s9j)pr0{k()XJiVrfrhFGK_k5GtbF7ozZjcs^-A^MJB*u0cO_5dMo_;zdcK&xs7FPm?Yu(=1AIP%9Jd9a%&l~-MwYa1<13ecAxEH1M~z6uzaYE=$sWTc$NT*G!`9`Wl$dWn4a?;sRhuyF)%eLQeO?ki_w;O9UFRXw?^Fd_8R8`A)Pg;)o5dDaI(Vjwh;74;?d~P<7#DOS4@Ul;oCVjxHN6<-ISZ-(wOJ0trodYycjJxVvW%~!NbT`I1dC6U-Wk;!$v?t5N-#WDQ!2XtJ{?%xj}31aYa9$;3TRRlHNW&`fy4q>h?aV59yG&L<@M$okk#ZHwRNBV_*ubOJP*Xl9_Dgh(n8;1|J22L5Jip0ZHBV>F0<8TEx<$&SpHA{8EDw5<{a$Iq{CXf7s9|c;ch_rN7QDi%Jpb3o?GQ#;UEdya|#O4z+C$S``iIFIWf?LW=QSZ9vOkNFdLP)J4PvWQ`)ge9#T>apQ1#NPhQqt9LX2pe9k|L@I@H@0j*7PP|XI;w;p@pdr_ZqUeV8_nxw2RG=uM&J4-xGHY_P_PkAof-rpl)4QEPjZU}ppV#S^UklzwiMYl2cJTwi_5du;pX?dJ%>od1TidPMm-PoUu`+>vCyP-Gqi1(gB!nd*C5og<+MzTak5f$!aJLibi>qz6gLX}50mBq>sumyvK<b@njcq%{Xa>q*U25ylIvfFB$V;S!6zNZVW=^j=J=R)!U&I5QxegysC{92aEJ)?1PNc#f@q5YM<-!D=6ARRmDX8#_dyQSEhB@_&m)Y+8&?|XW_g_BD_HYV8D84gnlQO}al`8Fz15S&dg7Xk$p&Nx_pA0wSTRIxo4O#`MXW^V-Z-vqO*fWmii_vxQvM_MDKskla7K~G@P#mqtONsmssjpiPXj6KyI&l(|++KO(-Y{kfLFI;in|3}@Iih|$w#SlgXo1jzIORtc$h8ls0M0+17qaxn54lBHdy+ePb}vTJXP8@LJ=Dnfi#tst*~wM%btPzKWZ>JmDVbq8XcZHL(U)COx99G%9+&R3@;3>Om7k<PCGq2gsFMUd3%jp;KMWnG|J))IjZ+fdyk$4Jr>In6f{H(TK>b=BU-sng7;sm!LqDdBQNl3@aVdLyNXBuw=xRl(Zr6mjc1br7(y*!#lCB{g&>~jin-y1Fq=OQIua4;Is<P=!XcD;FC2b>eohWRYi8ZngsvCia-^^B9Yh{Irs?>mz?S1T9o|7tbV0DxJWk-H(!jA7$@+zPXmOa@4pqhmU*+R0UM59C+ew@=!nm2}QG16&8ls?W9ot2%@ltoJtJDcN6n1>h_d50-Tk)CE@f9k9;(PEawRZn?#zCX|T2&8AU;{pOASe?_29}j4gqp-_yKCSNDw+--|SQkC$ZaW`1<ksL~51h+B7y(Ef<=p03Q0+^^rRuY5%<Z*KSr;91i(*ej>Bg%<-9U%oFx6j<2V3k5Zh4qe720C_BW9TnJ<pg5YdEdN=0PcJO4@*?S$xuOF`8bl01df#HI#jdELI{X7HoxWs+u-F*GE4qMV3YxAd|)2&A^+{LJUKAaYpqoW*Oqw@s@TLZ1Xv!qW|uj4`|@N_-+}PH!7O6T$*(73+s<ob?fv&2b*jvnuKLzR+WlCVX`HRX-vr$!S^J8&*hzl-E7LJI@m>O8|xqdwn9Cr{~kMqjDNb=wUPYH!S&@YAi=OV5CZSv?AG@(Nt|nbZbDn8S7;ZK>+jw6wWwfPL>XNxc27IluWn&I{U0^=zL_YE`^7K;P!G+0d&(>OACg9h{w+zrjMBWQf+qh4TAj;%6#Py|<v0s`NV!DP_5n&gNO$r8c8vcq*zOU!&Mr<<4J~@nTqF(uvHPVz^++wzz{~&YA+#l0_*9BuEL#qOU|LG(J7)XeaayMO@6VB8`VgA`ef3PHvWUppI&f5P1z|A0T-;`jVGg9#=7R>}Q);)@U7!vwa4DlGdC#jel2kjgC`wYsC2I0QkM12(2G-3>v?k7;=a;MI@blMren-LdD>hwT&oqSqOd9VVT$-0~4K3IYrvNv|P#@_R&{1so<g0k21vxBZi6V*P88<~WLYcW>R)td*fN$?cq{Cv|N-*5M^S7A+((Up_#V#_FpDKhb&n_VGg8CgEap}^10aFH4pwt?dKyA%U8(-i<fNsFIzA?rMC;~GKl~b8XOZ1UiV7wjrfLKHy=$=NxTcF5ezCt*(4NzLO;46<;EYDG^i<9D$DW&3*##}-$AYjoBnqxcOyR3vH`CY*6DHer*UQH2GDxok8boQg_oDQ>lMf5xi7GO;t4Y_e{(hjZms%VJr)qN*ec|y&pYuyjdxlLri5JHNgWj?Ye1uA8q!929!J!*=1(srpHOGLU0Y!u`|D0o@mQ&`T}M_|Y@YL<^#c63g><QzvwsGQ<W_{Ql{3>UMk_RG^Kq*-wkT~>WL4!XEkFx^&52#ylK*EuSc1;uZ*iek&;WTJmhCQOrsA|?k0NSQvH5Qq=UnuRU;A{1`=GbU{i2viCo>4Ehq8N*ZDt7&=d5*u@k7xi`B75q1I@<!+vb-netR~=o_ljUcM&|X8g*m2%9(aLYd%IyF9G=|s83?y@KIsWEHkkYj>Ra^8+pE%kl%^t^}PK}bX(|4&vM^((-cMcH;NYC{RwF-Vrw;MGrZRj`=lq5R6&Ond)IL9@M*YmYREtBe9CxNqelK$;U?SlCwfKFXxapmOxV*mkY<shEK5BlR04h0ZHl5%l=9+L3h#yiMpHn3Xbtx{xWGI6x$ADdR1vs6Dm=J3^)OPT*YODONh;}&;t<RO_D@w~s~b96Vj$BGB2C0bl+^z?fOzAN((sX%3{*xkdM3jeu{xbpl?$QMlA_C)9j%I9CB^enzz>=IHTmIwtdx{P2A2C3iDmO9_WTb<CPwE<|Cdh9<+?SG<M2qzx9qXv&yc6j1+^8}%w@~v>{)efmhXyOg@At<5+ANucz1-kVHBwWX4o|0HDdofj-$mr27rHMNl57)k~kuftPm*9=T?bw#~_@hB?cd0aQ5@n};^n>|e<BXz$b)ewkUw_c^`(Y92)#mR0@|d_s+fK1=8H)0EF-L0`DDj24n$ph8ccs*NK0SGChqK<z&A`}F3X<O27Erul_KPj324Z1?abWaT-8%=P_~X_Bk$M+_-lio?Z=Rhg@3)A~Ko(Ba_Z)~u7st+pp|<va2+q3W*%Fn3ft!+UH#+B0&do1sdH8R`lV%d<OW{#pMB@2J1gtciMqiKHICUq9=<AW^fyIQmbUJIboHQY#G(>Lh2xB-qxfmjel@i>JHB=bgAhOSKV{cW$h2e^Pf_(W_k_Gy-_QeH0Ae5zus5}u|p40Rkcw}YwYd5Xs++pX|K{xd0axP{EFm*vmKF25UH7<I8O4kTOrvfOuk)i+FYCwUJ`qBKRxu`B$V|7qdI@oPll^&N6!)%FTGrM;U!+o^+W~r@3<r^xe0ms76UqV3l)J^>nX|-zL)&gf5x1pbVO%o!}ISnQ!fUcpt(VRC+P3B5>g_E5KldkOh)W{BWloMmTgGzB?IE#(yiq)BMP{BsUrqGPvKXTw-1sAD$QR7z^lxgfQrY59#D5J-U<DI=4twPClr}M<IIJnGRnD3Cdzu;jA2~NiCMQ<WT8usLs1(_Qk$q}As*UG43pf7b5O@m}CBuVV(SRfpR07bxL`<j>Xm)2CO{b*2S$9gh{J}=jl)<-$0mttWrK}Rd`ZyGdMB$AQi0AOHtwyyN#dygF5KVg2G9MW&p5w+fcE@sE!uNUcxXuDRxUyjuBNz!juN7`X4P!282*KqlI`_6zXzyfrJc@?dIqXtAKV=peXHGogwCQzf++Yhy)sku#hOpljo2`07OWYAW|m$w|?iKbx=HZc|f5{gmWa_|6l-YGzJx1RsDI&P?X;V(!s69~a<f=bTZ7>XjeW7JILslXxCxD)_oIu;OMja(E8V>l95w%&=o3ZXd5<9s?+*?FxQA&|)fuS<qfRw3%R>M9CDp46fY&hKboIqV5-=1WuZDu2KMeLgsu0HA!Lsnmg8jepZE%eQ(KeRLfZos}Ofu^pDROo($1UC_0SjgZzE^i%*}^yG$Z7R!v-|6W>|{N6@ImRjk2Wz({8rN1NZze4#xaFuwNi=@t8Vb+J|9SbvbSTG-0+aciA%6fZD0L)!%F{b)|`Ek9BHD&ryN@A3#&a}FRcMP@=M5T$81|WZsaB$KOq|m;KfR5`J`MEo`Z#`cHPHpAUKJiJTE9pU7GVfe2-PMhnUR!cv!0cq5xESf2HW)o+)+{-!%|pt2c4t;SPmGG~(3DA7N1XnhK`SBXO&FBkDoV-Wf*zrhHz=5wqi=L!P1U4KWIN-!tSFJ5I$U+x@|U@53~dytfL}-qvXbd5a)rnD?f(M;fSFxW3wf7BIA@ud-*qCxEU5HA8<tkGXQ;GMAIL+lXB>2pIix_X6HC|v<ccZ}&MeSX4uP5uU^{}wKOy?kdxPxI4EZSkyWsl0PoKiH%q>&q_uIf&Y|0S~NyIuQ!0ii)9Yj!^63e8l9WvKGNUESB%%QGfcZPj%&;|~Is*4P60}DefVCi6bZN&+$#U}`NJPYpnIWs`q3Gi{#o^go!J*etMJ)8(ynGkGQ6;hQ&#M3GgEx1<nT(1}=_xHbOa9jjE^ls~>$W3VHZ7+<#5)pe%u_S07p;Uk$#`V|%ePf6^f%0PyoGs>_^tM{S=as$MU#z9<gyubE8ouPjb5D^|KG5)x&npzCcp6I#$&7m#p>Bp#i=my}40hYA_Q%ih+#Jj^Yer$qqjN|V)qnMY<xT-vF(eaxsW9P_H&HnyjXbg|_iWn%Fc9?0`(D|Pbu%j2k)9W*`ET_4{NITOsb;hZe^1|CLyLW0!xBcc7g?GAf$ZLYB~&i23w-aikBp2h+tf0L&T7u55`b%CuBrr<Z_!~rq-7g*24>7<z4i^!qh*~la)r+noXcPjmYI@;0b;RvbwhjNksZisE+(1P%n<wRlM3i$FFRX0`l{DWF<B=PNRTx0yJ%}F-s-9-c{~z$q><5f)>;Qca4L`Eo68OT*Oa*Zi5m;MQ?l`=-Z!MZT{+{Kw8<o>wI<qxS!8~Fs27I3C5j7XqsVY=S^Nm_+{+FOoghVf53-Q{lQnH~I}dTiujqD}X13QN>{hdmO}UKWLkAiPJ|+n)%kEN#9?oMl=Jr434^)fyB_Cj=eXW>#*p;hd<0g~+z_hYgL33}73o6lgHgGtW?w7aE=)lD`13+%qlnj)nQ?w{&y$n?O_rB6c>rphj1+$;2sh|>jTc%$$jV&#&Mu#~rL}SJpVTWv`6eC!=YNQxu-XSTLBRdP`6Vwa#{5VrrC>((9lb@$lXR_x8WcGn}`BC|HX?IKo&V0`VRGG;b{Wv`zOkV(y^9Db`-ya9Yz_m)k)(+A2!jInfhOSMq96^W1sb0GuGH2rbUPO19Lo84Wm@i+cDn=EpI9-jt4j`H>rFq9}I}Ch%^@4l6W@V^L7jc$tMU`Gxm41X&kG@#li-KeXpwgRX=>f|E3S!ZTDN0kT8eW@DA-;;qtP@wMPltIyM>P$)prv4tk(re|<GA01<Sh0ZUo+JM-HpBxYtb|JH^4yar+Vv3Zk=60{`CyskFIVG9rT1$@xA2<Fp#^7|FzSqchm-)19CPVo?MdyYr%UB>Hp|_H&#ma?mJjgPW=@G;#n)dc+mt9-*00$Ak>6a3{;g1P<f^W75#^^B{L=llfgs026W7C&QHM9#$h-am{Z_-o?!@1H6}*?t13h5h3fDAVa6A45n&^ID+pve_;(}PB8xd$-Mie(MPrsv8I_-=@ouPLPuwaqYJD!lI+Qc`Uy-(<cHoUuJ^`M$`2iQ_3mbJLu}o<RzbIqm{8Qs7_H`#!#~(UDb-`dXJsw}_)zFBiqeSQO;F%?h^Oxm;?#3v+2_o%;6&B3)4b-+^RJZUKlV~gJEsrn|>=jk<>4Pc^B#G^u6pq99=^&Fzdl>mbFmC&H;|mQOqih1SRg(2QqczXN=3QhG0_y=rOhL7Byo*9j$9ZGN7$*mXHNeAAsNn{a!h7~m@Tl@2zK}mQ**jz#fSbgE5Dr#4T#HeUpO;Tx5-4_91f=Zp4r_5aS~)0!D1@TN4kAdE58!>dm^GaRQn4?#Sdyb~4wI!n8QPXwNkvC)ch0BrS-d5m<2Idg#xIthbYvR{Kbf_7im8_9z!9ZHkTr`+%0Vo%P4BAOm41^cfKZQda;9KOLG<d!<9Spw{xLBoAoKb_3KpsI<31H8->QHcaKaRBqS6@|oyA^Z<`j`4<`259q`Q1b`{Sb-=OEnpiupi!LIQ)EHc1cHBJw1evBu(#AB4b%RAU`S{Z?8}#prdIvt-&f4(G}e5H6YQjhVW6Cq)33QCF*hIa2zr>jZWs1^RP~6%xI<cEQF$92Oh^Q8B(2VTVCM)uH7bmY)3lL8Fa$(>Gv`W`bDrLY=`i?iY{ZNfsC|#oe*$BXc``>;jTDfjo|;LsshqC;hdqEMRZF|8=ESwaNzEz-t$N%-^p5HLetS&i9SSe3xdo72{V~Q=vT@j;(<wJaW}<)mydim?;Z?HYi2HccvFs28aT%zA+Xt1By^5&~I_wIFc%^;6_Sd!P%QFQv(xkqU6<`BhVyr2H#<!#qM6|YOivP%(&`!l_t+(Txw>^GM7j!Pr1t5pM&QemKep(kH)kexohwWXQExLGz9&{qF=CGa*4dA0BE#-cuS*&!uRq{`FOz><XrZ_zDWR@SBO{)`ZJm+Wz;@FXqNK<*CZhzh&MU8^npyEaYCJwVg<^?`Kv-_IDdWh?K2%gldKeiX``<)8S&rD-WZB-5-IRcwZ@V9sQ&<@)}-{t@ot6|SskCD!bh9d=>roVybqn^7hef$TuL?w{KIH9CKHyl_E4Jk)l?`o7Cyj_VD@svqdS6DZj3U;0javioGDtdsx>W@zS#@JfZm1vz(%#p4oMU^E#u<}nl-UrZQ7Cw*j;p0GKlA9a!kt7tcYNF$@*Y}zRs^}Cf_-OZoUb9JAGoK@e9cn1ZNRYUQYSMihnl12Z&K}w`QDxauj^2j=6x|hye9|Z{3T*CxZa!%DD7EMK++4?!bQ!m5oS=oeF8AA{65S*@o=8&+Vh++G7Fa^@J1?TFJ>CV!+zvjaglc_<DyMBT&Gn38xo&A}At8-}6kS@X`?RV}Y9g_aE2Cd<B6LOq-%J_s%x9su*{D@-RPnXL|Cdj#m4+Cg23$XvlvtMA~5&c;TroT5~RZW<ykD^fB+lJJocB<|4L_Jt4KA)vk%l(*9vuFA@9IFL}=iU#Hnmp4_?*kDKT9kQH4bah76+12cCbED>;^%kIxIYue-8#pdlgUpVaD`l1%v-}sc4t#%upo_mO$F>NMBBD3Nf`#3Hgbb9Yuwl`!r*yl<z&-+Z)LBDn;5zsz`Dqh%ir`y%&r;u-a9{AOr0cm3$`+2{%gT1HPQTRIC2xn{1(T1d;Ru*XQFe}*jFdY;1?|bs|wyRis%Dj7G;uCck&o!%d`MI$S@Z>}2>)BjzYPt@l5H>$gp^&*2#kbWYbAvLjob;(B9|%#m(PU)2o(dVf*y`My3Cz&iQ*AT&{<`06w+pDO=Z<@|uXMZjy|Dz3h0c1o=to#DiF^k;uw9$O+DV>$kbCtJz*=?8)e^8CPNipMYE7nEbDWif`g|8C$K7yK<(-CV!SxAC(Pt&DGCjMKN>=(vSS1SQE3RtC?YJS0M`LXSTI%aU{l~q8BPWxf`psyr@2ZC&Tj!x~?lsU#2Z8J~x-^$vUO3@6eMf?%mZ$o`uJ?Ea>C&Y}Ire`+oxwj%lR1q3iNZY@7QYDU{#bNRg!K!A+D@8&O2Y<(a7K?QgDtZRHCN$l3M%-%t-eLT`>>X%Y8W}dzf}ry8LK9&k&(X!jL)<B%Ku;W2rE1C7n3JP5Lma^{?*i_l0M6RB!3C(X$<37t?Z2|*0k!H5O%yh8i#SMYZ{#J_aVf@!@N{N+2ol==r88jVf248NbyD=?Q_CmCUEM8jem!N^bA|`pjDl1E~57)=Fo6Hx_vm*=W{K6Y3@BU-b%_76JxjJGfIGMyKzoKfz;nTLrGCY8dwgCuiV4t(>~D(Xmp=Wm~k{>N>9qXPD)NJ_dzkK(LxM`)G+Ar1IIi=hK=;JAU&J{VYK7;G_&WZuoV5HbT(_O!?M-9eeitn#J<ircyT?L*xzsYl33kSfbBtuam81rP64t?@M#TVLqbn^uz!mojLC{F)$S1yCv5c;DqZpN#^a-q1m#eX#Z+{C?Kn4s7K*xI%)uYZ<8r*A-n=nz^t{VNfET@^n^t*arDip|lcU@Jdd<;X&ZgE)O%dN#kh-BAd{^N?FZM)lh<<MOufpfD`EWt7l|L>A&GL|g4(tA8!w#=Uc;xHY=GfD1JNU0fz@Z`!c(KH}d#RUqn$9kPhW<eMwNv3{tNJ{Sn*-k`D-UTXKr;cas8$`yRdfTJRGMDp^z*-E6d2C-1<r%UJzY)KScV1Fg_^TU?Ohp?m_9=zbM-<Q8`%yD*azu1>IeEDMQ81M)d+w9yDA3YqWEkm1ts-`-3IdO5H^&wM`0EefZ()l^=yy<EnX{-5*5yF%;E8c8Ur4aBO+UXkQ`pEMb+};V!)O=ZhVp|I;1#NDNS9RG>x-4jJ=X{KOh@R;`WqVfS1e{7k`{?FY^#_uY&`~%QE+$b!r<V`!100HpuwVNiJxwkT%6#o&Z8`m-kWMF5wQauMqP{x=9+G00-!}-7CNJMl(|aGUT&=80tW;wR)DV)%1`IupG6H<__@^BBLG(C5rG4;YP<jOaa)BJ9*9wJ_&tI-~X|Qrp8gSv6N)|G(EOU2%Xs8hD7Y5h2H#@=}@osR%oyKM5SC-MLA+?81EE@ouH*l_YB-DY<4@tgg9v}$a9TVFdhu4p&)<!W9>>;dLHJNMrC?h?}CuzG$Cq>1>WmoJM`*Qs9P9n%4*HViF-sgfIVx_U!f*XKRS0W)GQflIB&PGz-$X)(jH$k$Tr9LZ2Dco$K#pZ?89d`3wXXmd;lYJ#s$l_M|Yso<deuRV~ZejmB@OQ3%p&ka3499F_2Y5Gt|*Bm&=gpYUvfr<RIXm9@D2+t)K^yF`9L-VPIC<=TYIF(&|h%6%>tER1l17Lc#3+z-K#7O37MosB;lF_CA8;CiBoqYfZCe*=BnDxc)b}zcU$Kq_{~Ttwr3VPuJcE9#zr7;0y0@>TkYT$NP(hxTDr}$%((uJl*>Mfdot_fsGTzH=myypMLSzgXK=eQnd&jHH~I84kfyakYPj7wSV7?SUG`}QYkU@p&lI%gPIpFT)X6DKwfP}=zqDFFhH>)ayU~`s^`#J)-xvgxrZL=G;T0U{<IqqK2XBo5l2*2DaIA1fw3j$NuoUUR+5MS^<jV(@o3%S4akc2<P_IN4wZbQx`r%2Nw57V6@m$ZFU*&(%xtcwQJ2GvO!N?ud!{<0bVrYDVX#t)hr~`Eu>Hm{n?XsS#8;AIGe&GT2FwRMjg`PXPlV(|f)iifM|x2x+xa|yjyZ}T)~r$G=^rP6Mg}^ZGjYZ+n!uEfZ%$#N>)f{pk22rWxTJiEU<ygfeYRM`D<CC#p(D>`00T6gG`R;`Bv<H~J??M2Y&3(n2LD1Z7=ap;$Nni!E)$sv{SWTHN8WBqhCj=J!14^~oJmk5o{|!ZF#cfJ_oS41hSp3dvN5?{63d5an8(X^0_vkF9X#J_41?}Q-b==rL_3w7NVo%!0AL$PKjCSTS4s)lJJjQj(LM^nQM@jA*uZd}iFZQU<xFGFXtYJJ{qIbAjSGQrM(CszZ1Q-~BVpQTPg|91{?WQtR(W$l0D106<~ij5^g~TB!}FXw|5l$%+#)(1=QV=oh@4kK2HJGKHo-W#KLy<7SIl#Pm$R(oW{-PPs0><7>tkRw0hg7D69~dED8I-Gks0Fa+<D&jSf%L2g0&L?qadjm#!hkEQ-aNz;9SXbSOX>+4LNb<2jS98moFEARQbZ4m*&(=<;g5i4KWL`9fERU<;r*e!3au{;APxn$lVDgTx^|T%qaxglNmy{B1C*t<M2SO1r9n)sYV=qh(t9H7~e2R>tEWJ(OPg%oKz^(X%gy)i@KxPXd9LN9$^JiHTB<@=bGL$nZg}$Jm2QpiX<3#T^TRU+K-ka9f+{f9I-JTj@wE#nVSvSW)r;jTMMsK7ffxIYU;>=a~}^eu9a$O2V1<r3WsVLOEp74X19uGfM^f(I6Z?5N_Ye8!fm%S{*6=fzTc(}sfb;m;GWGe+VEi0qqE#pBw>jEZLvq^k`YwyffG4&B{^%MQqY$~R>*&DbGBgFx(E@yb*vc(D04M)+02??Hp1)*EgG)(pX+dzyP{XvgsdEVq0JTME>A<W#1dXFE!QsgT~G;CFSgLWqyVeaCS<P}$CA95{56ok!pG*|(-dyJwmIGZ1ZIy<h0SPlsjp~r$_q0b$)C;TMns8n<gnFjZX<A>v)wT^!j<L78p{>^%jPr`2y5)F`$ukJ029Pom7RMZ{{LZfxG!o7mmfEU;}@!FyrvJEd%lHJu->cKUh7L!u*ahTLKWFd3vICUD!27g!fadNX!QI81L#axpf#o2La{yGi-J`Tq2hJ6F7#via-gza;NjhrH#s-FTO-E1<5T1e$Y;FccGg3aIdQ6;+5mKZ)}fKy^qK@s##RoAZl{De#vssJ<uhwIq57j6UhL;l@hXt+Vq=@yV$O&LANial0M2t@rhIkfz#xw6I!kX62c{`8*JHMwd-*G;!*&PN8(2zfo(8hGLr`;1jp6SD2{m;<w0u<j76zK%nvA^X{E3LcJ#2e(=0T9x;Bkm%!zL=p6xkK3%ab0Hc}q9KsA?_F7B{SZJbpk!7U&vmMlkIOJqQO#tQ-hX%6|%P<iUbaq9tX*CFZS<==yukZv_^oJ1M{G)79D%D?cc3@zM#k$~8s_e=e>W7)3R+38!HoiSp~V)xsdB!6tG@dzU8iR(OM95KWwJZcgaja;XG2FD*-_=OmsRh8NlBf`}-}s;*S_rW6fv+|UCF-HjB*+arwyhuy|rrPB!tq-+T!#yrHBI1mm08lfs#zx+0g0@cikN#FAigFWC^hXqeLKs$;~{kn%vMI=L63%(~d#bpeb=rb!sR<^Hi@Dzg!e=9>Cg-4p@65meYKu8LO0rMk>k=1{FJC}$jEJF(eh0R?@MHE<i6o4oJxi~}M6#LikcZE2uxA;nep}Q2J3OAZ9fS4Nw4VJOOPH79FCcozDAd)_V=lb;+Jz5pefqDq-B`b|p!?y%DOc94-M>s_L3v}l!S&NuMvOrka8c5%ePDCt8!))i+&iVL<_ez2~o9&FqGU1SsqicP`AvW?Ll0IZd?yP%OkP!SEzZHcB7ovkp|IDc&lXbh2F7b-jcZ=1G%2Yd;ggPk-p_bMBFNNI+*bjd@yh|<?jLHAXkrA!Mc%d-GKv~S9?(`Mr6iOH{JByn9BPpa6wrYZ$(4pfBr0+-(c(Cl`iRutV-7sj$Zvd7_4B|_khR?VV0HyI(Tfhl`D#IgvjDX?err`oHdJnM{@1D5Lyp{0|x4$y*A4~1AtA^xIjD>e5+O^10et~_t7@@vcQjow~sM0;??AbL_6{8b@V-$EF#*9@8TiDDPLlfYnh)DTiDW)0Y6x{cd0aC#)n8zB?NuD?@`d*i$YFm#vkYg;jRmSC>5))j8wHl^V6E|f*R0mPl{(tK6n>9*TL)c;Gm(V(PLr613?qxO7R&pH;Y4{OH=)O===o0|kuol5fH!>=75f21btj6#<03@4g*jYRxfMeoW%;u0#rr7F`WV%ExFfUWxq6ijE%Tr{>jOomtSv=Am9u066ydqU!*}=>sH?fdsu`J||KuKMFz`?P?{~{(LFdkWUumN_UG1pb2bkF;v?1%+l^XfG3$=Uhxyx>9op@ef~*k}st-iOxNM|%{K?6lK_**7wC2d=(~RZ^y9A`D<smlKv0Y9Jq#v}w+wihJ(9Xj#7m$fSDBu4&H*)~H*hs{*AhLoKRCF4naFF=?;}s8<tfmRQ}%ikt?PA$A?B`tMlclN7nLQjGhw3!iKaj_>@PI<=hDj;W!LxcGs-uJR`{qMcwIgCK$xfY#Gfom$+3H|_o!U<uO~B(w$9+qu}TJF_NlgRjFb7;vW{Q>Wt<YJA-Scbq%zQey072krz_0!n7vNCd|iJD=pS;fTtnTp&fzTW^BpE)ZSevL1gcJu~Npz~I!11ryl+)3mBT&r3B9r8e{De14dkkh0;UxshiR&`Q5<WlGzNZwFYEibeNYm%07jFcvM~9U?yM3oiTr!q9+dSjizATr5;R!I02*+F21cNVbN-QxIQoOciiYPLF{)n+yn@R~e=mI!gmAE|HqEQ~^uPT)DXZ8BVigf}mm!S^~}t84m}r4WDXtsy$%5BLkQ0>K68f`^7_xM$tbT|M#sbWGnwBiv_epGsTQmXmoYBclgc#sS(dvj1W91(gFZGZ@P&~B~`aZi-u*tEdkv%a<CdxNsoVJNHwQAIZ<^GlFDYboM-Tl{J`00(;`h`X+sn5zb>GTz%4g;w~H)Jlr4K|{&yXMy_U}Wzr*s*B>j6|X&4A`4EWws{N3Q#lg6U$Dh)v&%_fh)GKDZohMJb>`>PsL<H5!5H5wb}Xow`o5gfCe>|^260<HL`{Zs4<|KV}d$1^ZygL?x6*p@JK<6MRp06@Nr4vSUd2Z=$`qO^wF5HMQSNMtk_#4{&G!K5NXVZz4r^m!GGw;Et@UE%c`v-1sn$l$0cTuon$S8~b6tOa&(0}__0fX6Gs6Kx0f!q%8wq!=zdKDLHr^YUh5E4PsRM7s%{ND18p#kT4!^8EH%BS3(olS8*KPtbK}mOnYnfwB}jS$^X)=5rQZBb;BB9RISEFf%<@tb8IAW=p|}F%_gVR}%&9U6I`|K;`^#*S%&2mN?Ht{Gsviw_k4kIc7t6lnd6d7s*q_xFSocl3O>HMBDSBqsEeMI!SCUKd+{{A(a_b<YuDWpwEMdDV=J~iA8c~Zo=3$W-`cf6;CTi1htPP>8AO`win%OnC4)o`&V=Yk|#`4(OTQycr&dj0RbNvtSv*PCAr(nLw+G1UuNPo)eD`+aL6rwhwwvFROY?$)fzuL3N&o<T}m&PSv}}nyBn@~L*ykw@#WE_HWiaa!tJk+V&!!#4P+vQMXPE^0zIujB!9hQ5qu@v;i{(jOZpHOAqV<=`rU|?He+3093gl(0x_YwPn++B`=+6SOVP0kf&qWN5|@+^_`LS3W)8s|X1P(4xGP>h>6FAawFGk_sgY(!)Pf3fj<}LeKm$7sV=&s>v3oYdhTG3$I55VcVOB;S5VhU#3EJ~s6mShh{7kA0iAt75AC@?qred9I6WT|%X;>f>j-5hEW%;Da(6`VkxyGkuKvn}q7->iKKT3T5mx2u1M&%sQSsrVwY?^y%>}Zd!HPw7DIz|3gr2Kf=G=9+VL<S&?zndm@81*VlkAQ7yF!%L7GIP0=>H4bbV@%=4Y9gp<Wo4F~MOyH?DqhyOJeaj|N(^tp%79f3SJ~@`dhJ=pf^Z)^xbIm-<I=SXEIPTjCoN&UA*#4KbBvgN#l9XjW*|nIA`Z!<G;wwr=$C-wyk?zBR+ykQ+e{zx<`fSBnkB3ZRoC`jM}Q2r$m~lRi<g`?jC<v@UL!wBjUuv5B5Mo&sx=JNq5Ih%-nY+I$Ir4By;{-$m!2^<?uO{cz@A*iZ@b$9ek}>06m}eF!c~SsKztgnMty|1T!6@adZ%U4IJK&J7<T;QlNp!(t0Pz<svR|mF%e))i@3ixdDH@{0NHit>PbWNQb?=>XC6lS{xFuo30W-#1;H(GV{3Aa?9O9<Krzcn?PR$T;3U3gDfN~gl)`H&!eBI=&e05-IH`1be=zCAG4@fGUyMq&N@x&Q3MQYBf5{vcKf`A5#q*$tq<*O>@TC+<1%Xpr(`ByN3+6^N)KVZ0TzZa<xn4>GBJmW^DcQ1?bN{@v2vhJ-GNMt9(R@2J@-ZW~;o~{SbJ#Qke)`q1d4`jHR)+XBkoz*oMX7cmS-$YyYP{CS1nYQ8c%-|LEmVAk?aQ`6!>dSwIg!i5JJ?9J-S28a11;?XGmAKlWVcdTM}q7HGdS!9m|!xZw#PG}gK>8c26{n)fYmD#{u7dwitNZ_EWBz1ea4R?o(E@<A>@L5g*O(C$ajhn{4dZh*E;Z(#mfI~%aW6N6&67{^>%OkO#Wv+Oy~R|uGez0ZdE7g>!|cx6E+uXiDGikWhhefpKT^*@wZR`MFE9rpvURIBz7hF<sU!t6m(b>7Ha#&lDDA9k{O~A4gXWFSt;p!m$*!=KMlQDpOYleJMjUzfu3lwTr8B{Fq`>OR)q1>Ia3k0pxbc}3Z|veLvB;P0&%l-1dDl#vB`f`^kiWsvxh;s0Dlpb+GwUm$tWbG1>ig&W({gi<R=PDCTgTglotb{O8zdYf%W)FRRZ{jl~TR*9?@KMWMpJ(9))9AF1A<@g{2R*OlZraY<Q~pMrKeZ2@JzVuDmQfNBKd`i8XW!ctbOby643#Gdu*~<<+^g)f>31gu7I{R*dCl<QD=|{Vdc?FE^}4!K1lJ43S&!qN7u;kBAZ=S=F}xW&no$vHaeh8UYjXF>>#F1<bJlil~GfG%%0T0f3=_M7o6m(Ao%VgMC=gA3>`R2OKBJ*lSJqviWq=$RtxrDMfxMbCY{JVW6%G4#5Gu0j~kkhxDX=*6JR4_)aT5g?+-IMg(wl<y|(&gk#beKn1*Dp@R+cPjXuBB-L9I0UXyAflZQ^&&&{DjIk(#_G2CKK0V!&K#>l0fJ8#*>sdLgOQoQVhF;X8E}IQrG*pI0hgWA4T{fr_8;#Y`zzmIC9+;430#zq0yPMZku8rnqd6_?(3mGfgNSbtM6o-`Bz|7nL;b13<I-5-^UW>lpxOfurTQV0R!1hn#OF#3_dJ?*Cp|v2_NBKYI9f_B`Fh`fk{a0F_D@kIuP<1p=<6$7l?rbcZK?>13_>u9vd*?M#D#e-*7B$I)M6~H3rnCB>K$LON9AIN0VeKNih}wn1^zXL5lE+-4JjGp>f#EQKfm0p8W!A1NE8HuvW3Mvic=<*YRax#%D(QPSjgf~D7{M--hYlC0erl72J@QJcxPH`x`#AUHPIa!>=33EU7mrG$Sza(xU-fU<Dh>%;*?1R+K?)|iCLB-Z#Og#do!C^*{%k$W${$<$@1Y7P<U^8M)iO&@*Pg$Z?A~@;tIPLvlW7R&LYxdGbI1B6W$kw9oF{iwZs}|(1PeHOy(HU92)x~!ud`_en2u7+GgaLl&BQ$0Jf$uo8Ju-doD2~NLpacd6LHAkL>Cdfa4^HO)pJJL#FccmOR+9<siS*KEuNchqispyG1Q@ei-KMnw~n-f-<)PXr%*h}vX9%?@`v2+qM>PE{z`#TH}|}FmnWO)D*-_5HwQpL|1_aq4v8*IC+a{GrIu2djxJvl4k`8M@fZD<QJIWuCd037Def-nJGw{|q=B^Z?=n_ib`}b{HH11@P2YLV?P{UGy;QlJkaDDWHp)&-;Ur7zk|3eM!KxD<Ys1lIS;hzUqwMZ2TWod{H^u@+G)_bmWt1E6LW6M(@j_p>M2XFTBwK__1Xc+RZ3itJd60$un*ug8VK|UKQy*)qtEAc}l=Tg@dP`H(P45mP0kzIVf`F)lw|P5?!Hgh*)q(|;>fuFYGx$C8NnULQ)%bOK&TPYfH?*z9Pth1txv_6Zlq)Ni%k4z+{x5N3rnXFW-57I<oXYriHRVw>g|oOey33#@2@LF-zWunFUSK9vEEJ1tZna9K!l_<I20~t%_MM#!CP#x0z)mV?pr%mM*X**fW8ZJ8{rwC%D@&^VlH?y9YH>6)lv0TV63@$NCBoPs@u-3lj1lL}$g8;_V$(=xlMstscpr=qqfKJ(I<>v4&8L^z%-kB~+50zDI%h7oJ7rwf)ql1Q4=~OLUHYs1LyO-cK)P!T$dxhcr&%WY^b9-sK)379ps^5wNo>w>JPzkORtZsds5RWlS2=r_QTyTF#`00F|0yc`D3;J;{wV6pn;#e^An?}IJPXX8l8*URC)XOq(#{MW>SpCAuV?3z+{zwiqZ(f~_RJvKAiEd=!FxF?tZEkur}qrxThnxV3C^CXOv#6bhw6`vI+h=qOiP>EV`{diHK{ULi?F8VE3lo83ZrSr@FZ8ZlRamu1^DJ3d;5=Tddt_C!oal*K!3Ee9UXgq(>1p2U9UuayoO=^`0&gQ_3n%e8@SD^DYJ<UPPcIiB0wT*i9k_uECc>oD8CqtK<^gOP*2=roy&A}!`N$4eQ&Jn(w-9jvBq^`D4dHvO|R+E1!b%Z(oL()hRzI(&=5_A37U@#Xd`-?+Xyvgoy?(U&_A=6?#zoN9BQ-F$ClsOGGy$q%ZE4&MG+b}Kwd4#YQ&#wJ4qF%L`^j%&NOpsYCH;%gB-m(dntbDW6aWeGbMSMV@sjFO_!CuW@#np+{@bBt4hj~>RR80B2Yf&ElsZY(z|zT{;$2}Z{>xN+;Uw?((_mq5|m7*SXW5{Z1Yv%!9dDh@iA@N#N(40w|=h8wd$CCG(kle!}DHmH?K5o+HG<CT4~C<*-jnXhN%$|22WI8Otv<Ga@T>Dh#YAd0t9w=<ITuId6ezu_J}06Zt|7dbD^_xEY+eUI{*1;sp;wz-I!hFThr}sR+6z_77$P=kXWIRLQsVofv^x%0b=L`#=5A2DS+@mLB_HNq={nTB#SmxOS*nec}mOsMB$Ufo}1jJbcr$*@XG!)C2MAC;gQtUt>{-Mx{}kKl%l-O(rYrt5pL5fQzln&6gTqTV{g78ic-qOVVav{b!O?9Qj{skBqi9b%FiS;<dWnVE;3u|ntga+nD}hAlI6!^u1^$I3RpZAZgF9u9J<yH&Eu$14OQ#NL_}ypCK(JJ*r8#X=py=X3DBYlgd$O&&(k!jKz+(tkrOC+Js%m^(Xb=x5P(?@Ak2Dj0%=wU3X>76G_@^#wm|{&PyiSZ5sxGSkxZtjNyxkpSRKZpv>V1?jyrp4VE5XOwoPi);*#~qS;TsZt#g>mhDN<1`<dE$Gl;?d`xnKEt7H{%j3W+?&xZfallPxu$Y9)ATAAORnnuTBSZGXX|Ar1v4uth2>(TDXvS^WfFTfpVJQ%q%rX|3q2InCY$+fUC;9E0#IL<lYGAO3+?bFA$41E^`Th8dM*}P0`;6h7!4_!RojZ7ymyIlAQj0P`ZcWOXLg^T)5j^ENB9~o9L#%_(5!&<jBj*U7+F?ncGHTztaFg)8IZ*Ob9c*mLUSn#EoDMSVDN1ilF6_u8nK_?ES;b()QDv*HrI8eyn5zp4r1p+cJ?R_Luhb#0K(&-9X*Sn+pMs*}fR>HU&-y>Jj$dr+%yZQ&{UzlQ($#Oyms1v7X0DodMJ3H%mg?EGP{CNOb1}#Ad%;%`$K8y&p20?jdmJxh^S>s(VdbwAVt}<zwD*PxmcDx>n#*0TwnsX?O_9E%HomaV-=wEP9Wf;4fIp8AI_(1uVxpC`E5Yne?0L@r+{RO#^g>D)&pqHOjGZ}Lf7PPasUch^T&ktbUp*~^DKyLJ0K|p!m7yxXLaUYJ!El6+#`-|~*Eq4+1w>~BVYkhkx1ikMjtS<|V$oBhuhh9v?dB8?8fqJObDo{X_EYg32lgptLh<(3*9D=goA#wRgW5xq+M@RmS@q+}oftJ)RDdnl$c1}xa4xzMV^mGM<zBGQivoGg9duLPGru{`&`~e+>UPtmr@xp-LRpdHI$Y}q%ppBN2NueAB&Rai~a|#ZItcO|q2?n6OiG}?k3n1VV3yX6ckG7Yek8j+qWCn%orRIwd<Cf>^!Amv^XFynTeM&Wr_67mC-2jsY`p&~0B*kAbon(aiL6NKs3BdAzV%-)5en=yN9|2QmXfk+W661%szkffqt_`syI7Rc3wog*@iu)2%Kc5!5kc>_5DFmafCq2wq8t7$MvVKd-;jIWTG6t%8h$*Iry!A=|Q~$6A#80+H)dcj!^XS4G?Qqy(@BtIRl(;NH8tA(!>2V6%nJxv1eZFLkdIMIKsggs3hIqsq`}+G82Cv*WVI=upzn3s$7wA++f%j;Ic_V)l9krg+)`s2^0mdH$TOc0~=oadWkpC-C_79XmNQfl%G9{biHmOU%t6)f$yBG^&67|Ky&h)6`jn4~kW=aa5ZdHNk-O#aC#rLkP`4BPuj(HRvfNO?6_K;{d1Z<NUh=D8w!pRG;tzjRUR3qR?K!GptHjq^bQBDH2upTGVNJ=gDmf13>A!&>S;6cOL<e~IjbV)7IZ^mIisjLyt<|pFe&qF}&$bUA_2W&Vs0c7vk{JaEUM8nPkOZD0yrdF1cW>DQ`NcNk5$XB+SFx{KefffYQk(Yue-`l_wR{K?w)X2~?0jC?UxkZVw3gdrjZp2xsIW1u+JTW2({`9zxa^Nwhjbgv70atUAGaQDvo*{lj3YKkOOkU}XV`ek_qx`9>?eSX6ep!LSfK@FCN%5xs073U%tM2uv^nh}UJ4UE$5NMDzL177K-=Zl6yMKAO-Nxo$pPkK`@;l!OEKYG&z+My@B;FfrvAThi?R0{@6D2t_64j?0o+%DweCf~bK0H#!D7a73+ALu>j{pEbJ8a6uE8nhYBYnk5;EkI~|Glvlw7BCtIm~r(Pe29|1eISJyeeK}2s34Xb|XBiE*Yg1;B=Dc5|se7V9{pD3AnR2BgTUNkU7XXx?DE;2!0qYchAx`gZbOyi{rh1Gbt38tNs6AeuemWakY5>5yc1_Pio{{g<hJ7Dhnw6!f68Ke9HE)7Q5YPi}m3cve2Go&56Yd6aRcML!T{FFSkK5BK3c#b|X~|jG%FLw(q45#99gqyRt;C?X|HQq;~#H%5ar8c@h~d!`ltYf#65^5F!u_t>7c5#@V#=TT|AH{PAk;Gm5-A^0qG%<c5*+H1A}G&@K(?E+C=Qd=i190SVh5Y~SNLXMucU8cB;`f*zmmE(HkY4q%J~E6Em{G=TE(c(*=Su}QV4oCWH$GyiX@qYm9H&8coea046ndhcYQDqD8y^oyQie>pm?S8cZfW%B&6sxd`zh9V$Yv22hgUnmR72O6YsI)@^U_ZKO*Cg5Tiu|b0zPAcsh{JEJ(G`s8^l5bK=j%{J=muWiS(z-x{hGh-+07Ub^V|j5dXDgiNan8RCCi}@?SlLEjx>G{oIiHgIZ?i1{f;#OP)yufP3rUQ1aJe^@<!J&0zsn-(K_8^)%Tj@|KIV^gW4hUe_B{BJ1R<LcP1dBaVyZ1eQ%W(@)@U<mdDQKQ;xb12Kug>XzOe|X$z-hzEnu(R*tl6*9Ngu*%3}<2<C%zzCBN>jDA$<k0DNZ5u~EnYsB>%$GQwxP89N9+JSMjIt8|UA<COoF4s|M{gp{`2z1tt{_>c@vt%+igKiCHI8JSz{QH^xw(A&@<Ham)gX;t7u*_dvWa(@@~bLD4ABu}5_g-r%Z1d%k7`x{OvKA!p&H6WSZhWV9qMt4q-#4CBkkA=m=C}aZMP&|4_0c~i93uOytCMBDu7>x26Q973tNpjO;CoHk?%;O+&f=~mYeTgqdaGJecQluQyojDtHcRkHV0ZE(ZRHw;g^o)78HbVFC<$=3O7jNq)#m$G64_Gh>?;QwOAU7?JhZGP!A$ulj)G$_eg@kz=0IedzeX<eynYBt6A!6DTE6JZl+F14)woe;`g+%w)mB5J7othh8@l?DROV?A5ZUD@?b6*or_CN^fa9&Fgu0AJE7$tc1!O`Z(U#ZZn7i|(CC({c08!N5s-&Ar*Lcde=+7BF_<4kSJw%1l=$k8}GPMFCa@iBoFsPr5xV%fAW$!sM^6^VtQi#wvNHQa@Ht^0Vf)NXIgaJmueHhGA(wT}82kYh(6bPViS34-FD6p}~+CNzrdH}~oGh7i#&tgnkhh!c>LZCT;J^oU0@4$2S1QiRcq3VICHgf+nX?6T##9?K43l}sW6!RU7aqd-7nnWwPN%znhij_=v@)~eM`qY%tQaI?Bx_RjSL2F8;9Rmx9{Av+%OT>aq{3R7gn_eV@v&US#}NqUDTksm?YWQpF7NJzoJ+IU`}<)zRJY5g9Csk$mM!JjOoL(dx|V+MM`&o-9FCi}+8IesW~(gr^Pfw!ja=V)~25r8sA63VYAEeg;?nwsC9CP|b-bf(t1tgra7PZ*wlW`H1Dt%bBW|5H^MWpqVFmN8Tk@fPf9Q$RSh<5Wa}wJX5g+YVq@n$JVYr<2D8M$%p@C29AtT5aJOQp?P_V#~zgMbv{lxN$j0Z-9R>GLa@d3F4m<_`CamoTAK@52Xpd5YgiKbZ(LzYa{D#ZQ{2(b41OBHgg1<ru}#5QuD-B3TZs;K&Gs1li6K)z?0)fEmRa+jKOmzox(uOD=c2N<wbufsUml}S_m(<_~BkJvdQ?Y)2!%TC{xE$Z@uyAxM>xpa`=FdFYT;4HZa$1vKyi*Bq)ifh$c0vN1FW66x@@?v?mXa3Gkde&k^Lj19<Y(8Bd;?i%RVDbr+ZK6K@gnwZFV$cH-akXBj%Ek?5b=r{zc{{cdNUmR>49As)r}+`Kt4ZH_=%Xn}vGp1G<wfBcHr-B6FhC{a}``Yz8opZ=EulY-*E=&sX$FgY~L!?zBI3opP3BgR2RI2T9Wy!Fgrzk)%K&}K9)2z0F3UiDX2+*4fjW&q7)lJ)DnT8>>^s^<&I4;f3HP<fkQ`gb#YpZ$aS4MCu0jJ|z@_d3{A%oQMTN@R$6F;fepC{mZfdFo1*;E_V~fz<jNY6Azko0xzPowmf@Moz-X3MOHhQ5;nns-zJ$L+IDX+n${`yIorSuuUzxnC~P}^7*#R3r569uIhAE<&{^}j><~Yj>O-rfqhmp(XECtPJD_4T}2<$=}jH)lXV(Q#bMmj?OA=+d>w<ft`g29HyN~-^+_@E%%hj5Z=9&Hk^;Ht&q-F(;Mta_ruXH@b(o{VojE?8p>5u8%AYx-?&D#mOuMY3w#Ah0@DxA3PFcRYsr%GGA6oi6U4<WjSL+znYOiXcwI(8Haz>mD&TvgZVq<+ctES17{=WX9z&2qI+fz134EAbf2%X>OC8tM+qpRBfsc0`3d}&PHw?6GIR>iV*Ftxqh;1$)F3LgW`ps@(=?9yA8NG}+-d>n2AJ}akGAv2w=z<5=)Gf$TNAvqt1AI{VB@jG~jQo{vmK*zq5+b1iXMk$lEfkg<6@OCC6`n>2aQ&^q20u`lyjt`_;b~&mn8@&Sz4Jrerlh*1mITX0_{K_;0F$C6L1GZq<a(fjB_7iE-4h%_H{Kwjw=92f`4Bihy*V54vu2!Os1D)i$V;sV5V+nDE5(wNCtpYdk%H6g>C{%FAlxDd{ud6E@SWlsKe{+>&eT7K&^9i|yktPSSA7hHw8mk4=yZsix;;I6^dqe>AfuGQjo;QC*rC#XT8TuTYua{@`G`4$7Vr=~I0QP()^*V}PxMG5{X#y-kvQ0Wg?0~~EgB&dkD9xYxH%-hln{T3x=*uBzOO^>`3`E5NEY_~LKSjY|vz>@|ws%dHhqebsm$oO)sO<~!)%FqW+TO>p?L|XlNX>Z0t+LMfO=qt>R`CQs8kx0untTZKWLga)%;IM^r8~Jh^K>QOTA7IFcp%H|0|&;G39)k%Zq;dNaw?OG?i-EFm6WNN_}1dZn<<luBJ&q74@qmo!P2A1+xIBzrJrXw?Hz{kxRSapWM<bhmj~|f{+{FJ`UhPr93f*gY|!_AEqcC~aWNS$BY+3n(e_C+(p)B9@Q&=l@aHL5vI#P16^0OH@r+YPE%;>5S!KA1i`R?{tHO*Bg>6}f00I#Vh57<*9<t3n)(kKyl`%YF3NX>{L$F}XvhS$YVKCXO)`STsIAPkI`dBApIO#Wc8-k47%P^4O3h~QR=jhF^gFg7(pkt-m>p;w%%1LG5rXp=+f1G1g^4T0o%U`@m2GID=6_uLp^*;6yIvRpiES-3w08<8-zTyavbk15(P5B5UW*h1dv}qn))Sg&ZbZ#@t=!xGyT#O<(xw3ovHi{R9UK>5J0^IBhbmtV7Wjlo49Evh`t|?C-k#11Zhc!tdlscg-RS@bi=auDTQw7Q_TcN^IlQYvL3OFox4?`N6qc%%RVz_jcf^f97i(zA-ObatJ9Il)e@fHx#Hq1$jwAJ+qx@JVPRUW>jnY7a2<^{E?=a6;|A=I|#0K%2OBm%VB$Vo{QT{o=QWZGh-W8bI>Gl|Z;N4!1$R2X=y=YDAbkmv1y9XzORYLkr7T!T7<%<+~Q;)Sr9kOpQ|gPG0UbvWgzyB2fN5YC1sQZWY^w%$#iNeC_)BoJB#vz<GkXH44L1W?A>?w5zZijuD3{M!6K8}xyTMz(zR7|GL>k;LoyBLes^5qaYq0PyB6#AS6k2;R|$cgI1d^WVsYUE+vjCE)VM;+5zc47i?kC9#u&quOES0mT0(-=C5c<tJ`_@{zvK*5_Z-=@GFP&eMroH1V42jAW8z#_M=b9G)}SL_D$Cx4#4GrZfZl8lU#RWntUcXN)@nLvkUi2@p7)Bp94Hpyk;0tKDK?9Ps+yg`CS|H5=j*d63&;%&%A8FhwEg<F~ROMwJk!+DubyrP$=8SUkixjH^VjH#CSypo^GdjP;>fUQtXn1vpgX0_%f^x>2H3*E_V5Jc!7XbYqv8BJ1iggD5B5gTe=8ICS&}QXm)@h;5)!H$HCifo-B3L9o05>gnO#>tNu+s*EJW%e+T(st_57D{C6;x=krzZYh1*K%Uvcucapr-$ICtr~={9UJjWN&|<NriT<2=Z%=cx271_=XIo%pXb%mn*hyZ0n)Nq#gASmw#gS#sy1m@;Vmvj~bCFCws;x+Te?Kl9bMc$EgIHIV0<<wb3fpr{Fl8Mh(6hKs^+y!KxyJ7OtaWkPGLW*dh!NMovi~OPsOJ~;Sz6<3pN(})n+0<o^Q%0FCJ;yO^G))@Q|o{qC75S|Jf*GsaGXWK(K<^xX$v~yjY^1h7?vz^D$$N*I|(c~1gb$#XKo<c;Q892TZZN<;vV7b>>({bI2Tga=y-{S#_M73OAY+ix^8cS>L3{PDsjNNxq%s*T;^^`XMp;y8cB)Aci_CTTCvSC?^Q=w6Vu_iLXQ`~E+nytm$cG_Twh;VkR)yMnb7}}0B0vH6Yin%5aE@ufriL1BGQMRke4gIMCi1i@2PGuqb6(^;CHWU%|h>j#{09IOZhGuh?d<klVKha5l|pVnb9@!>W=@d?@lT0Dhc^jnu#)W5zs(2danAp)W33@VAmek>xJhv23>$w{jS|%RJ@<)Dm^-HW5xqoBin(9T;M=jIgjh1C!!>PF;oyMJ>e@TD-l<mAdKTYKnK9#IGSEgm6QCM|MN582Ou(lOGoOOWQ*&qm2FAZvRPwWTuIcF$iW4pn(WhsgfcL|2aF(5Y}bjTrdGs+h{7-nfr<{!Z%JD%$*1OHiY8ay$yx6}10Z2~b8)^*UfR=n5^*`|gQR6eh~>?f6^;0{H<{AL=q05!DM2U}c}ip;<dJzA5y91SH>+a`Vqi0%eSVzcKjJqFF$J((9M-XF%RZ><9CmndP=+B9aw0tC+(ln!xKZx5O^H4>tCsyLh*}I%-4`3v7Jd<+Tvt<mq{+!V&d3|-P_+nj{8f}Niu(zyK+T4hf-{S6v)(bB8kl?`<j~;2A;8~_c=<dnuBcsvBvJ@h%h-j~L<rN8$qtPvO2#~gz-$Gd=X^abMK1vxae&7TAY{&kq;xdIV)p5m1X2l=xw$K))Xy<6VbSI`-wrJ7TmtK7;WA@ne7J=2kVZ&Tu}GZ}p7P*P@UX3tz7X+Kk<4!8fbJUmjx8Z91Cf5Qr%T1ClR0@ou$t?H9?Zq4Y0s@n5Jm9^_E%d4C{YYo)j1uW3{s9u?N3FxA8aO}6U(yD%*;hK(2`vppAF&X*=!jGFlAla%ONXpLMG%Ote{w|X7cf|i;xqZVM|nPqrmbH{~=ubFd-cYj8P=5%!QO<H$=muKD}>Df0zOKgS*zh451dO<~gwRbj}FzgC|7#`Ib`HFiYe>FTI`_Rz>x3G<>I{2xcv=Wx0J2xrD2u%IrY*qRJT$9H&^1Ypg0q4^;FpO3!UEdZ7CLK8=x4MU~aESb_6V4QvrZHa;%n+l+JK{AGEw7#?0&2WFaN7DhoNp%zNed6FO=eS*!kS<(l>>!M(qx)9t<>WKq<+qfWit{sX2SB)l?%pXI}LIMzJy<I&Y<!;zLnjoVU3kHK;%pC80Ej-EnD~!(kl{J?=xSiOzCP@Ry0v2E2Y*%u+eGemxCivqQYxibLih*jJ1irKHW_1>2yOh?qI)J{Cjr&Nxt2~@Uc8lu%R|7w8z`;)b<c@rv&FQDW{VpDbU~V5tD>CLrWnMVb0^o$~D`X_iGWHimasWscv_U3=d$^cx{xRhZ3n;y9*7_p0n#0n61ss}c;0fs(H%c)<3Pv25yEobhhX;+K;jcOiMX0yIFes|zfce4SCz>cadt`_QEJ-2{;<I5X<N;dg$th}%u0qImP<EL6L&6SV8deHSqTx`bH{A#eifPM$Sc6w-<}D2R{61RrZwN#e#C?AA0OiNIlNy*z5&qtHYSJl&mz)Y+_Q{fdzJC<67P8SgaOfD(wQ{W40Z3^Y9R_$x?qQa<jbwJE!A}V=MLL|%mzgfZH7^{H-I67h?X}9;NIXhpQyksD^lK?bCO=3N@dJfS0c-`Q0GfFZn@J>P)}>W8RA{J;IT(Hi_O57vM>L&sEV3_l_o*3labYo9$yFIu79_x%b;SqTXpr56^pDfQm%Vk+<3c0`X~hvq6uy{HgFm8Lz3|Qg+}x_NOLV{^dGLM#0Rh-~@Sz>l*dKPenL`$jh1*P8KubVh-Q&%jBB25ya}PTybyeSrSs>t-BvJDMXzJOxdQOb#FIp0EHXg+Bm`0G<N$W}(hEQ%Xlog@RpPNyrH0DA5CLV-H@8-(WHrAogvQg4-2}uCGtfOBuO&;ghVG&Bl1YkrVQi9IR(iUiVaQA31%Af@zz_+Wr;5Gp$lb|$W_q`;2g!lp-LhUF+O?ql+X4KN2^*RSaRr(HDvEHUGr#0rlKGIA;RHyabd`2B{EE0K*_ZcR!3dUH%U=yRH5NqsA`TWsNmInBYp3<-eNOnn#Wx(Uh8_Qrj7O5GW`N3VHRBG<#ybWnP{@<$W3JmV%p`$X2;;U=obIt1Dfp9x?o=hPzQyhaX{YY)bk@Q&|>9+Pot0ey+p1xZ0RQ4aG)$?ur5lI5`@6+gm5xuxZW>3UJq$^f|8eRujjiIC+XZF;_O74_mFgl7+eeZa|We{_Sbbl%>-D^zx=VmKKS|@rjSN9zxAdRb4or-1J%UBFTC8%@*AIXSaRny3nE_67wFYkByNR3S8D?fq<XtHQu<};j2?*+sy{4-#q+{)o9dbUVPNb$&o-MK4QJJsfZLU>>6)e{22{__h>fbup~q)o(<#FS!2-Mum1VDc&Q%dQV13%J{?qAdopAtv(*s+MnW6&Gm^AJ94XV0rC!>p*5G5t?h^9{&y2;X5V$7bI^>%>56pxu_DRgs@}D8P%$wE_O<)Zd(SPE5awd2l|iPDx|G_!E9@i7yLE`t{@pPA{{rQf3n1H3FU}wTby?E^@*8NOjR80Cvz1cDf;hcsi<+J1`Iul(8~GR3`dhAE>h4r8E;tt&i1LOOvQ4zpJ6K$BA+nE1yIw16>928+Jz|iJj@U#Qr@1=0Q?IIu@7u-Ws?9K%zr7VGl>6_J=`g_f<3nne&>(Y82*uKC*>YJdP(!a{%B?e?-@X&!=vCgG2`b(2xBPZSf5@Ch3Fa{2e_G$eg*b9Z~<E1j~U`G6@;v5d|@dJzV#7+MH=+!KIV@VWtYzc<MWxJQvG|mDbFpf%x(RWYpS3yg1HR_jD<+NB_{ubFdCq7GMn+T2B7i_@j>%-i$uc2b8XF=L_6D5KDEtI!5NF)Mapgyx^m1nyIDc#>s&7mXwq~S4GDMufA}|bt$L8L&@l%h2MpGM<Rc@5E$dGhZ-%F6e&U+s2VMl9^4Zn30y&H|&3Pc3vRkTxmn1;aoYe`2%e0gnH~x0CjwuY4+>z?NPtj5J=Xgzs`*g0$=1vdD+K?b&HeL=Dmu;z;H22H(Pq$-r(T1@=z@itc*g0SA1MaLqhwaZ%(3VF#2r-Zjt)J1x@N%=Bkt#JFmHl|<|AmkI7$*CVEVdiY0eo$68)bd?c1MWOX4m;Tg6TGUHGef2<AU9r@M==Fwynex6)nA0IF1^R-3zy5yp@b*F`&h|>rQ{V(q}y$;avRmi3dR#_|6^V1Cn1k)UH3LM}Ob`I(CjyQwt5xYXl_UB#K?W%oodts`Ft6TVtj6n0zn<m<7FGX)Tk=Nrw?}hNdLw(?@p8sgU6_?R(d&rUt?S#ZmZ8<Odn8-o{ET*lp_Sli_SpJwp!E`2X!Jb3-Qzt7t@X$)5{EN~H@O2CQdkJ`=8e;n9M2JKDvV3)JDZ&Y;O9oP-gjA3s2p-{+3vM<CTX!c4aQs_TwH-Ea5z!x9NUR`jG4he-G6$FX3$?^cVg!)>?n9&HYymr;397B_T`I1@gMV>+$?g>Cu2$BTtnSi~K1VVP^F4uOEcS$+q5dOE16&G~ly@w-VALPA_G&Ur=v5?_psgd`LD<i+)KW|6<RAxo+VyYo&?*+TtS;BXG(ta~&xh;3K;5R_CN7W}&55zInwev8pd#f)<6`UzdD6QZ*oxuS$E|GGz|Inq2Ybw5DdU&I*khUR7KS%qf3Oyf%v`<u3+{PP}Oc{9XoUa1C)&~0`my&Zs0PALf`Ia0au%O~dWr%d8L342Pv@4ymYu`L)QTQK+O5S$v4nheS67!L+WsVkjgluKnxGGe`hgM6+u<Hicdv`{ToQXM7mn5=Obw4xF}$-fwqm<1XrBbEMe9%HPWfo#ub@5`mYVV<y#nL<*z=bTFdJCE~{-ePtgXz<n6+v*`D%&O6JdOsA`aE^es15i9_CD{!}5jX&Ovv|$UNtnd947+r6UFTNKY-pI}x~iEyQSOk5C&h$YcU<RfnxHpph#_Wk#j-6(kG7X;TgA|+BDMt+EOh^)LxQXegu7b4uXzgQjI=<O9d24ch&mJin~}(8nGt_O{^XOtzqOzDF@V>*_O|hsd0crccq3BJ#io<o0FTq~ND;VUA>QpIv=&1G`@@JsT9=4%2|*6`Kq`<Pjz%DW2`jxqAEpj|-BLFQS1>%;8NO!JJNE{dg68B4i+5<{nOvL(HH}00<Oq0yYMXOlqaw>4P7{A5X+uX$BX1#^gyaxfIT8uBCM{|uxfKc!UYN}WVb^MX0)<IxHU8_I7odg$%m6-egAe*+ow*8lr%&6)_*)8+n+$hB9RShNn(R_%tH<ltQTy}F887xHjM&y%N#n84G<k`CG>^46_!lXbH#R+i4Wte<nUqI}ri}8&D0U=xJZWtOtFD*qz`+-C#5o^$QmOKqWlRsjsHNbA657=WNElMOmWog&C=7L#Xq5<&zKah;U#j>5FftOGPNyuc$S(qitKTcHh@~BLb&yBf;(KHS&vYPrYyaw)L%6i{a$qM<?)t^UmGde+IFXZ_#yfPg!8B-#z9+<qtptNnHOcYZ9@(Y)2r6yvrH|NhpPzL%L9jSI6k@SZcF)WRz!I#h)2i+56^*EJ*&2|Fi7wdaTYNaW59Xjy`P>R(a#=<cZ(n3`eT{gqo;Hmo=EALohUwmv*!cc%$_#525y4}<!SD^H*d$^R6j;YGQsR5bo%}^so9QP<L8-do=5#$|+ce^p42g0Fl0eNDko{Ep9G@GCqA_8OC;}_ZMKfhaLZofTu5>kshlsAkzsTP%uL*@qk<VAp(Xu_^gwr)>1Y<j_@1t<uMXvwlIKoMCaR<#%qggve()<O>h&dG4-5seOZ~%BHh=)#;e+9<YXeq`*<=xo*U|m)Zh@O@0;^$*$Mr9w3CoShEiiCx2*0bn)_DoP@H(&yR#+==u-h6535%6$@IWkNcMhZF8CMep`^zqB(mo3ZDaGgcAJ=VFXCm2&Xr8Yv)v#EF&KYc&czQdW|hBJi>CZ|s2oYQsqNgd%AqA9d(n(4O!-_g=CIsLg7x1hZTgf3x{F`%s~tek;_37pZh#Ge`gL|<$J#5L$X>-m3lH|kYnr(AJQ%n%_4&9$5je#|bSf!Jos+{uhpQ_YT4pr)Emw^ywZr1F7m#zS)fwz^2CIOctxm^-h6Jl%4ad88C#=!Rr~MHLjQK*gyZPyK^f)B`-&U_GAeZ+8gMJ8*_M>vt{e`hAY4bjRoCaF%0OBiKB#55El8$Q*T&7BWB+syRXJVoL>%53rTWRfPozvPW0=Dz&En>mm&LYj3Bn6JVBKxFBMLWRFr(xhRTQS|zhi06Wj`HWGs;tYqv#CB8nW4M)+?&U?lTT(7`rY_oiU%utt8P4y0@m8{{@UuYJnXDXP|(HTLsSk-%hX|djJUIwbMT6y9D2gqV8R@xyRbMe@^Z#=a@dDU`#`h`+l+W-?)s}4R75un-rtKbL@&`zYUByo-%+|1;LmDTtYP{@H0%kwPwO>$3co>45tASJm!hlEk2$KT4pGlNLx_<Hhf_>rshv3xRve!RVnUrL$|@Fh-TA)IlBDyEF5?Qh~$$!Tr#f(V1euo~7(Cyr(?rcTp@N=osBIU*vqZ=}+N!U~mrFz;<1puH%4*$FWVJDYBJWhiJMDOLmHT?(zS&TH5E%l#Ki=+FRDW}oFW07l<Ko_cI7tOlNEbxt*fZo49Kh)CQ2tz^*;-f46zzh<4RK{Zr(=S<3Mz)wAULi7rB*DB>MF0j$u<4bP>BKXotDa5oyL@}QCiE+MJ!9KCdY?d0m-Ms^;Z+Gcjg#mm(yX&nmhv(R-IxxS22*d@XSr6N|=R>aWA*X?2`hNpPJJfg<xa(R9*7hNqhz)I$7=TLKN~)09U%|oP@Jff)609BiNZYc;mEhlv6y26!>jlx1Opf6sn!O@@?Z<iY{b<{arw?UQ*Ljg{7J^csQkDs(g$Y)DSEBJ<rV}1YwC3-;(XbhUe{fof0o*z`Q^EC;vJlfKmdt4S9<h`ore~?CPe<Xu{GAM)pkDXVmb@C2ABRZO9fnFV;N1iKszi+bGEW;eBe1Kpp*Lw4iUA{aeYb5^aeKQ2fFtoLr7wVrHuk2GwcktBUAvCPX9B*F6H2}O)kq+*unt8!HRKbtX00L~{U91b;mq~hYNR`NNYbN(7L|$CiHLrWRU0f+lHK}D=0h*zCE>XS1^TYXO7>HEkod8vTjkRwe*Z+pm%fYexuQf7%paSP0;ZQ|>Z#+6>V;~pU@n=|{AnY<UfH|Tx7N=%kZfIWe;R7B6Y9%?B`Ftu{xr^aM^H(xdbZr$sLxL+dlmH4d<_p44DlCj_Z2mp*hMJ|nzAkadNO0HR0~3HJB+q5o((M_fq}fi0PgvDQGqTr-a@A5^D>Jj1$r&v7Yt{C3|E~7B%tW8^Dy76WQ?es=f2mjH(<mzzuc;fIkU-1FH!_h9U(4z@3RzgXpbBk0h#4V7<El|{DvmDC-7~H<<$P~Q1Dfrky++q?Ujo``_OpzKbtJ>jAvb*wC>;(kqv+2o2nn7Xoo-~%b(2m32fS6@ai@NvB&cF0@1R;JB<9|S3~&yXiF$@K>~~4*yA!BEk2WAFM~Y1LJA-Kfh`}LG@*nb=W6Hp<PbIdobie#!*nF8rSZ_YTLd~N2`A~zgd<Z^Q8bqjT}YehY2lhZ#X5Vt2B}9>8Jk`+3_dfSY3=+u7e@RCUiG^lm)5X8f#2gUj#nroM!6_YXZp`tQucHp<Cl!P=;EgQsnu%dO^n{^3mseNO5Aq2Q=Ey7GPLHUi$i^GC8{c_{7Xu@nnXocdP0$?r37M3t(BL^0FN~)W{>;w*T~NH98Hw+x>8H=6v@M2-2!H9c}*HNm%V8Nf^z1WO86!icy67F`LQ%Rc#os82KaGoTF{0<2qlC%%EzSXX&d8p)+J(JFjVcKy0EMVFsDpUN#p<zHEnE^VSiF2Ko0D!-M=2<Q6_kz*97xAWjXZ&Cd%aM&z8Bz=&!39$F8sf$<5-^aJ;^Mel<im=eBC$Rnfd%+KV>_G)2T$vmjUjQDhOx#*lVunJI7>S^t2SViw(LY@JlF($nhDaUnH1M5Y!MY(CAvIpBr$69HPvH)3%cLX1tU-Ic0%C3LQyWgN06`g@AVZAn)qkVG7|PZMI1)b)4cG!;|YsWrT6_X#$-H9?-FTtdgU4F&dX7Wr!17xxQff}Ak$ht5V;`omd~Ml{X4%AKtyR9F%nl!E!SZ@2Ac3yii6IH80V)?3+ly<Ob1fbeH`zddD-Do<lF2Dy^+o#-dbWUCc?iB<DiDTe^`BAyfL>p~63>=b-j8&|QHpIyRE!RyKp9ZKnqhf?GSRDLmlN>z&Trr5uSaLsLCIIm3cX5ydtDI;H-+J=5-uw{o5%c7V*4lg`)VXt=iZBg+Sk4*%6qm`B{*HD=u2c-wvD{RU;c4C8W8cJ_dC2_p{r4b~e?<JQm06x!~*5r*gff~FJj&{F;%p-1iQ{Jg{c>f4C$6%i=F0EpJwGzZbrbe|K*nD(q?07o5+D{(~5`|P}h%7iFO%YT-+OINZL^%=|g#nMP&`NeLz{+*Ormdt{u9ZS!+ECSS(fJwE|8|2y9)={OMV%5oM$-An<sJaw&5i;CpRBB%(Ur$cV)utLAglxOIG2}1=5lFwiFR_6w}a(=;hiK1+ikN7wchS518J^026O+nC`tEkr0om=gS~zw&?UaVcNlOYi1J8}Nq{m17F@y=VVu!nALW;+Sp|AYHP1JYyg<APQNz+~y!GSM0jTL#c3@SG#5mW!d9fFiN)G?s232^Y7t07cX(*PF4l;F07j(mm*tx;OM6~J|HSoLVURVBIT!Wi(nNeCK3{=bP+F*mO7moojkkGF5A{4qVxQ=F6?Mi5eyHFQt+J6AHPX@{Cc+3BizBcyYt{xH?o<+Xi;o;$Yf+)kFfWEZZMxcmANmP<NtcQYP!l7l~{?ppu23n(#N4%5H#)B^;ZsTg#z*?65nwd>lq^Nti$D0J9+5LwJq5$f9vLGz3idbyd>bw03(!M8_Cdhj^%>=k4`h<V&!4q}4-4o>qekrv5R6*D(i1PtCt=~$;XycWl4>#cUoVwZRgtF)hkFq6|EQ7$5qi90>>IQC#jO|3Xie%i5O?J6GM;BBuW84Wir0MhxdnFam=@Z*uE;(uV=xxYp>bH%JJ3Q?Dai(R8(0&51YfhCm#sJg~oNMRu^q*~@(9GIxl?YG)6;~dcJG4#(<xzfYg~cr(?Otee#=FF!?kwffyF>&k!orrF6wCwaWRWmuxB+{sqO*q`%BBa+0Du8dCGmZL<CWppI!S?k6qutOSUIB1yLBRtF16tpFQWx<*v;Xw1=tu5UaBI%z-oZPK0e3v_KN&+n%aR#za-{3k4W(sB&i=>Ez3_s<~gZ}Mni5~yIpC{K%E;)pmg%(eY(KNtk9;8&QT@`WZ1kFNe%;wf~~4sZ9vW<5avZ_C=O@`(Ek67bG(K`Yg4CjzswCxERj4cMLmt{5Kq)DkoWkhwB<wq=VEJ=-<9qsF_BTC3K71Y<u)dWuARYqXc`s`X2d~=AYb%90-J@_;Q~8&r8$ws;`5jSOc6$f7~UX?mAFTXH^h>}8`{5*FNORlvzjXQ@uwaJw!W|a=?OEXRfEGD)rO4<Wc?Jvp^Z?b@-P}mJK}350jO9e^{)Z$m@xpJ*>zm0uG>3o`M!Zj6*DwSm@|viqh3M=YP;af)lNKkMp>9Ak{<}dhnTS7SDyPGXv3Tt3D!w`tU)hZ1N2Alz935sHl8P<HFYxnwyA6iD2ig+E=-dwF66`N+Nq;sCv+As*bvS2IZcUOFm4zNzsxHd)h~}o{7hHi4XAkX0F)*+yl5E{Xx~_lXn!FXv-)>VR(nA`9F02MSpZXlP3vks!cNs#A!R8XSI)1!0ZWfiuFS~<jPsBxU~jf$0O2cC_1AGsTdyT(-k4lmCl4W#wRnndEKcD6n25Y3q{_<{5aUjpOy{w!`lNp9J5V@d0TS64PQttcT8C=~3>KNtZu`NfgTQY@B6kZIlp`9B^vX$L<*c#Xx$SM@{HDZSMWmqH)Lni8DF%<~3m7o){ry}?KPp-~QioC;(%VaLMJz~{qDkm>PzBJLp??q>>|=@70z%f|+H;S1nv?%@*)CxMQ}%I@9yEH<(KceN`eYL7^}hK|Jr@C(=(!-#sB!Z6ABq315hC+rRJkNpY!lSw(`IY=Z0<*`?kf8e#A)T1=6_aMIFKx-Sv=#@GcachSKi*~OVLu_g(AIV1;4<csy*YcoudGn!G`GhaD(Pn<0tJ&PtlE)1R{Y%b%ogjzzeDnULcB~GkCLPFy+(2-W?&7(Cnb3-)OrNjWEBH^=Pw1Ox!->tQ~qpFeEJ1VjQQC#o39_=dkInUad`TreD^8?w)>JSVo|9&Gl%`Z2y)~GN^?LxYhh=BS2X<Ew*-W2GmXgx_iVFFaVR91N?tIfC2y%RiVJWs){>Yl5rjYVJc!Mw3~=(i)~6uN^(o~M2quN`v3VZ@HGKS0WksDjx4ton+-`r!}(yIH%%s!29JvquhZDAF>jsL#wG&>X0!GYVq2|y(ZJv`fCS@<hK9uCBARq?HVKs(NhYV}!#w9?eC-Y4dfSA^JXKuB^VP`+RcfdD^<HUmyM;m~XWjzx2Lkek+DdVaY%ht`lw`@((r02$6vTVI4?lg4Q=^Y5q~Ctf5CWp&8zC}@DSAo}W=q?Rzn!hlu4n0Kr=iZ&=_9Bo2zvh9+;><Vh)wCrt0FmD`Q`9P0%xtotaK@(TVVD$t`7`~nN-hYVCc#W(0nkQrhk+JY(r;#W`3Z&<3#AEmKdHY&CLYKNfIG(oJkZpS>(@?h*H#`hR?fJy+!&4mZ8Wc8#TXWsBGKPeUT7{os6RWL*-RmAqzSzWy?-RyoK0eRaGm?*N6NA{THdHUc0uZ&)C)#mrfcF5H^sZj4;K%r%{qiKbg&?IC>zfK`JHMB*b&0e0D>De0MvvGw*NjpVCDyg9O9BMXb*20_s=Zq6-NNRK2KXz9Z?$0?I6f)J8p(P=2<jYiDxbmONknYD;l~e(ex%vDf8~&S<g+#g_w?3{}CU3z8&~FfO)hyUAD~qQwpa(*`qj`}f+jV?$x*iuZjua2kR-a`w~27`?HoPMVm!yvz<lyNmmp={yevHT3#SjMbl<pok?$YM-Vy>FX-wPG>jMN2O&>b-qEYq5tQh*KSXCxhQciZQqoD9*3HUE?tzx1qTisIH(aIAPUIi(b3`2!5{(V$zvOc)v+;ImPG^O;nC4yu{=6LaIC(77bp-zp)`sjfP|u!kpLJU6Xm0_K>%AyLs1u$4U|TSTyWq4x`+ThvU3yDsHn|#0y~>7G9vFfQ(yM-8S4DW*)FN8cqykf^Vm-@8P5(;VxeI&+5k~{i{V48SxI8Kk#6><BQ*(%H0mi*i^dWWW|#+)4C7!HUYN&{$uP{4h#U*!z?eAV!nHK$v6#m~j-{kz8&ql;$w=g0f!2vO7?3_primQ3HrIc9yRW$|E;c%@>F>Yo%$OHnWKeBj7(-em%hF0qtZBC*i*IvjJ`hV55(^)!q=SSLL6L4VXULG!=D9b^##ov7@9v!F*xl@T$(Cu}*Qq+Pm_A=G!)$IfVa$+t-+g?o9V&qgBK*=~!DI{>5)1iHKhrz1T-;?kmnPG@nC$JR6N%w+SIPXL&+N-=_pKOHy=pe!H>4l|nS9tT)k*I?Dm!F8_38B%MD(RNUsrk|AQT3H047FEQmjA$(ijj40g*vf8VOFwhY*zk(ljar0|5h7X)-J-G#3(5VSQL|p$<f((jglTM*%hqA~0Y8F{aH%0|*Nad~9e)4-Dk#%5|oPo>99+lJrFDv|lG#>a)q<%ItL{|CSi8H^OU#?fqhVnwi<S-nv>h)>1nTrRO@xlD+d&S-THUon2jteam1!+^ia<lfH<2jJUa(jp4=dHk1E$ccq9mW)WN%6V-MiZgOHy5n~f&?qv)ajCg5>{$`4Gz!Ga++(g9(W<Bj@Jgf@_K!RfCTQJ+uG!U|8X6Y?6WBvYN!oFTiF4k(#w${!ioLaTih3Qhzcjw|QH-f>W`L_F3`{U<a{+SKG(nfvEZiE52<mzRag?#HMBqKUxL@UB!v@n8N%RvU~ekREyW=WbHO@^7bFtn#nEhU308;)$OR90)cD-v`h6LA0#4vtF1(P%sx6wg|SJvJ3Zi>qb>mfEeV0QpS*cUqk_&9n%cwj=5$%Kp!vf-g&+wO0n{xUh;}qFz=zCO0$&&irQai;nacQK7AnR?q1%cF$trd9Fo0>F41~Y!S0^@dd1)<Tme1?St6CcZCu`U%|C#VXd(E@zD$`OoH+5iX9Rs8mlwl+?mrkUgUM%E21h7IMW$WDlk{itK(LWnTcz8-pWc=eMaxbPM<lPg8i&?RUc^y_{Hc~wnmdI26bSuGibUM#QtrL1E{7<w<jV|q8G-3q6x{Euh31bKxS3o&5NsY!XjPZ-021X5U$uYa9rYKSWbcC1U>Hlid)LDy*0`}3wDKQ81ZGDcVTof%N#B-Kty6w@xms<@bIUQG}*Z6xOBotwO7Y_xxpzm-NiQYYmR{6x_`Y<^>e<e*U#l$+9y|-23}!N#(e8U>+OFt8U9DOsc+F|MN4(Au4`;53?r5l(eKRco4Ij-Dg(<bOt3-(4=7h1`}j8#xN>Zf1~~e^0|*Fb1Wf=rBFXELh(XJ9<bKBKrWOXbtmU^HWf9g-`xpbXi#RE_VD8G;v{QEZt38P>{tN7Y90lAUy3?MhrXAyL@u4Zv0*^Ef5)-GJILf@5pRfCYPfT~ya_SW;E(bN8tve;YZBG4s*pleNyN=v6=}Y+))~lLD20Z944Rt8D$Ot&U;=B76+c{Bvvt4psiPQMEWh)C5I%T)@QRmZO_o8HGrZT|G{OQRiE)|#{f`ZafE6nqTn8=E0yAy`RW7x2s!4x#23Xttz8m>E$VHQYs>{_H{CKR!<dNESsvES_~F1*4E9w9k3Q(#iim48>IDD={?z$}2vH`NYAS|p;{J!lY^cK>2`wSf)cfUXZ0QYfFMmad7=qn^|{aq~p~%Z<ocn=(jeds=rTBo=H9fDgN;jswhsrQzA~GKuh@gAnVrkOwa&2$%u$Bb_TI1~XTlFNmhPvOsd4@S(TtE^cPOk9V6l#ZW5n`UWV$L;_(FxFq<$I;Z#H?~(?+&H`d$k>@PgQmJ6D1}<Ge!%pjwv}~JE**3x%9dscQxh*oDmK-=DNMDngcSrQXdq*$=5}R9V1_K9;P3h(ksas97;=td*@s4+;P;1yZ+^<iS55Z!vC`WyQn;)SyVL=bso~f^oSHB*pK&pLfk{F&Mwul#OXG)=?!(wapd5JkDLlU9XnDgPUQkxv+7<%2d0g3IKZFG8Q-XC!W{y_W?j3sZiUDy@CjQ$W7Z$(00xtrn@X^~>v-pEz%nP<`cMgY%}{r`<fmw}k;T%uTkZ}6+jJ#6<qqfqjWs<<2O;xSeyO5@6XTCUcxCC13yX<gG~4Y)sV+ogj6ZrlQUOp$qD>7DUAx=H&sOEy^psy$<`pos;emCo~-*nYmLjN@B~KIJA1n2ZT4zqp2-y%kT&FdNfO+OpO@3q)C9o?|y>hG|dz&vg8Os}-6YU#^-d@6~+E`1LAv-$GndvRPVCvxEp@2JQO@Ue@(AqRKNOXRX=Ym%HRry`?4nICrW1IHCXgykmTf=&r5&q;pi>;|;ucPq6=caW+H97srXJw_z)CY0;F%q2-3}Ay&r7+!{(Qz~QXCUqw;F(Atm6SV^m(p~07C39(KKE6>Z2*PWkl3k2Rtif6+H!(7=)h1>4<{3eltQ0%<;;@0SQ#_9T%n=O7Bi)stIFp3F>9>Dr#8q^R-yJb=!#;4%M=@mx97YrUWpyC5hcxXmQcWz=1cl=U{_F#YJ@M3PP@n8XgSgDb(9!Q4C^~)GobFCF<WFci$vjeiO>idd5m3Xi}<@9uEj@myT6f$kKqX0`|_{}69p=&6(F>SE8X~}H9KH(R2n|7t-MP$^BL%9Pr0|l%J#4B!CIL7(Es82>OE~$M%tS6dStQn4!fH_N>Wip@^vg*E*L5SXr&&z{m*-&}MJ+vDeJFnlIGV-6v3eB$!9;d#BKSX?}?6ZFk7v_E!IlcX@lsXB>d647gBx~P#hXLR#B_ndHFxX)b6gy3C)|;`8w>8SOKi3Sa<GSQ-VZ5L`ifR&Zka0{5rowb38tQxe&KJ81*Ep*RJJvs)oD4IegqY2G{c(hY^=Tu30<E~_SvIo&Fi!mB@<r<8Dz*4h^^5R^4aqMtFHcf2>UhcnhM44(hLhPMXqh<{`2ajqj^?aW*NiAPJvL4yz}AvwZH6u{Q!IZyv?;-^zk)@YpO1)O>5^^}1DZ!*T|Ozk27IhR<}~``e<<!%h>eF%R)3_dnH3?=9TgRp5J94_5;NV(i;y&<>aqNRggDfpS;NLC%NC+uPEYdmcsN5r2JFqv)-Btgi%0By#6x-g`nCSXO?&MDr`U_FCz)^)Hyxo+CVY`-xH$4kQ*1_l5M{9Xfr2u16|oG(O&fn0oL$^!(si;0t<vD*<`^2(OZzbdrZ%5j4}xZZII#l(W>&BJ%nTqJ>0ny9)ci~7d2x#7Wgb1yu=q%~hAP9ow|O(nxZlF`7M0r`+-CP!1%UlR|L!zPgT$S^<+Gv+A+{lZ5kS8lr~oYaRTeOgqN^ziA6)ID<lH4Am8%Rv?E#x>7k{l#ZvmCLtGI{fJodNY0A$(;bta-G4JUMOK#KdT>khDnR3_lQ#+>vBSlD5#^f8V*2ZTnqpvthu^R&}TtOXGTyxIHI&#DR|Qsp}Z1SueJ8(#QaVnI@rmmNYhe3l*8=`++DoJ5r^1R{G{fMx2tbix;6%oIAU5C>`=dZ2j;Ax#+SNJRVb%94RRa3KR}Eu{j~)KuaB2qR)JplCY)9kj6DU>qfyDVX~|)s)IZ!hl?te9Z%@8o2{~f02OT8^zidz~f?Ia;UXRErox2TMkk|N~vC}PHn1aJRhqF&~Jj7+A3r#Vw-J9N2o^;UN)Nek)TCH52Tm-9#IXv8uWCF?9<x!>+9MN>S$Yg1_;=1f=%uV_$o8q67EJDZW<=CyL)A_f7yj#&Ir8j9L82)B-<GjXHb}?E*DGRIAZ3k+Xn*IutWak^aCvIIWFRL66{_$j-3b>t~u!sSTDeBST)OAG%I;PU}+othi$vrq4C$vv48qP4vKgF$6EhPiWvL15C=UPDPDW<LX0l`><`(>qx(w*&{X~{%2l`35UfV$kBnDj<DILR@-oab|3wCvHT<Yx;b?V`{9j)<)X$4|-QO5OU~e9a3Thc^i&4eOx98HB;bmh8+xpECZyA<w1LrYJG%J^HImFq%@Gcc(vXij5rajzvr@3rMX#`SI5Un2MPC#Je`A&gtfQ^ySbYzGVDf5>63pLkr!!j#?7p8fFeT&4phhSfn%A&i{xJp<uGtnv6Q1YJ-=gcOyKN3@Lsv;cd0B60HS`kwcp)?0HP^Q4Jj?^V0Hr4n&SI%;@4DF#B94>SEnfp#bW6VmXtXKso`EV$5L2(i@IlNu83ed8#a~GoiTE;Bsw=BrQ3}wAcD&VSLwhPcge#{@rlR`Z)u8CFwXt&em%B!<|4qw|fW`V<`3`TW8m6L={gr$ce6FKksS?SCm<H$tAZ{F?0GI7hC6Xc|~6OPo+1d`xG?jZS2xmYm*5LCV<_Y51)R8C^YOMg5b6=mhcl<!<XlX7tk^4>ALa6G?PRJx^Yzy8dq_ZUm!rit@K?TpTOH;Z6jXHMovF-bzbtjNxRuC8%L1^=dLT_}4%57i^Q{B;W%KhkZ^Ys!XDV$=xbC)(N{*oeznh9QQE$i>_&V%D;JI(+IzS<@p}Cg||(T>vgz{twloo&7yoe&JsArJO^f&@@zJOEh!qzka^d%>NzvSvlkX`7b^|Nm7{G$hJ&K3MDM`bhIslq<D%qYJi2eS2=x+<Q<%XD~gMa-x8CLIu!lm9hvIMpR$b0dF;0ON?Ai9LD;!-4sQHUCI-^etz?AMgpj!)?Og#eGjznSH|njJ{OKcBd-bYFpnIwn{5NcXN%eCBBmtt(aRUggDH&7%a9Aa(tM!r((vFcL#+?HqGoPG0dGB=39sAM<vKsCabv<l-9;IF<Ht^CBED*R?hnx;-8{#J2FS3Rgy4C-QxGv*C64@14!@p8F8p-3~MP>{g?I4?A6sy|>M(^ByeFls%AVMDWCDs}cbqZ;`aGY;>RMMtr?@^roa(!HCou8!xzwSmD9~m+Qjs~h^ji1?(kXLa_|3t$K$uotZ0OZryJDw&R!j2iJiZJGf<C3JF^DPVT_s!k&;up(N!6qhD#X{B`)H{3vO$I;gWb}Rovpk?Az@(Ri8^6WBEH21)H*zy-^-4v6@!Z+Z@REW|K#P4bpvXA(keaN>W^Q>+<uWmL(DoXCnCj0cGrBn``U#=A&|EJ4#p(6CMYqIYgKUSrBTW#)2*N?yV5Th`hA%g@^p%f`Hy@qVB5zrJRmfFYA~MJc41{S{DO=O$)$D_u|Cp!5dwOa^yF#HYH)6uh6?C9_YBc8;&v%nKg5#Ze#<XoD%C~smO`-cVTRb9oNlD>cQ-sNIX`1R86up)&{Pwcn`=6szWOXuNKPb&-`_90SYjcGg^YGpfFuo2svMd@9PsXLu`XN=D!%78CrO+E&29>n<y5pWXJ-R2#AbrQwCd(*)X{O2N6%YOFZ@_GjQ^ZWkPV`$Vwy|KH)sK`|Ya%~sw3k3LW951`W$gb5NKx93KKZb7TmZ8Ochx2Ct0j~(Ti3jUG$TTzg!ZxBC~iYBR}tsgC<r2bRS+N*@X_E-aj@&2?{T3hmvA97vwZ4m%=N~F_e}9M9Sj$X87#{67<Du`)Hd<IeS1a_J@|nd!P#L$Z%+e^0Err~nM+j3lf?)d=}c08FjTYRE7x17eo}1dS75m0!NUO*-jTS`HM4(ghS@uf&ep*rW5Df6F-b!5{ZeP6Xu%(4%q!arx(WfWYe`J|ub;}(fEv>{5ilU|bR)4eii9t`IRsb3|A`fUuSB^g7`5USDw)ki6s>SL(zSBgg+OMmlm>h9N%L(`R5lGMVrsZ({MLg1Y1k_6*kPahU?IT^MEa$K2bktu+mA(pm%VGyhFYFj-RufXR&HI}@bwm@%D3K7M*uqfVV1$kKjfFM!Y<Df-{)LxUMn6Kq-!c$Hn*~-Dz=N(!H3(oL}u^NURM3rdt!2E-p=oBo9Drjm9p?E<ZX#FoHn#bkqS}}6nn0E&UY6c`KqeXqc=f%9Vvj>)U?Z1B~h{u+N#vdFR*gJ8MWU*_EG;Y8c6@Ry>}A1KMNW&`-Ivc%=2n@7It*G>+Fb;n1Mjo&GB|;a-u#7&ca5r%rU^?5l;^0T<|!D@1QmI51)LT@KN>?&8gv<4*$>`)t7Qyx`erELtwMSK&WL?4VZ3LTw;dOqrE)*b9t%hWOatxURGf7jPU`a%ya{^V$@AFpSOqyJ;zIyq>MnXBIX4j{DJNK1i}hx^;`v9)F5wPV7q*QkXFER7%EQDbxj_R>YM^m$K21XTbR)WSBAa;BxC-#k$5;+1z-{7OUpe3pTcX5?_mIs-1w@Ku!q^z_9|KjQ;1HjP9=z<tOi$Jm+BaoU_d@hCUE*iERzhBR}F23w3AuSIPe=)W{h@^h8xxdB|mct$<N&6(uQDX{HWW*(=u|LYb>_!2M`5281eztZ|iXabvJDmD6&@1{>f+A!E)@z(h8DmgmP})P8vnTf6txESdE))1_JX)e8ZE%gZ3yN<yB+8XEn8j%ZLezGKG$_3ZYrJByc5JT#|!|F4%a~0wSs3+S_T0re#ucFXy;7;!up-u7fn+CNG@&h`~a<QlK~e&nw@bl}{~HPNTSLhXp~JDJ<f>#5XzjtmT%6i&sN{_t2|X57f>SK66k!(?twviA6C$nM&*R%Q0U*@VT7kdhN@4n$at<ZpOlAR?WST03G0pJxi|<{Takq*&N&*8-Meqg-8($NN(;M-tl38R9N{R;TIqYIAkzD3O9muGo;JC(w)wugDVCSglLBB(*P~p(Gefnt2d$xRuoUwj!Rb>omRu88SGKx?KJXLrU=>FvI5+_Y)2V^Dh~}+c2oqx9=Fl3r3K!-p64+dyO0T5N|&EdBrFSRm(?Ck)cWpqr7?-3_#`$Wi|}5_I7H1P)cBP1)T2e5&}@Z!C)27JMyiYsNzJjza8yir4Uv*@1W-oI3>L%d{Po3aImUD^S|ls$@U{s4T*SDfG(_ohwNVF`KQEbATn!H3dRVBjK}u*b`-rVyL1lvSg4#`xdLdj_8SxJA4FAGrdpG%ER2TM-PgE%xgwH7^ri1r!T4ch|**Q=tmIn}%eNaq{LTG70S3=OBc=O?9cs9^Zs;^otG>A3+c`mnE-@I6gBfhXeC259JZ*G>|vLCZYq{1_5V93Ot5wRRLr7(|@=9>mEz}a?$#jwBY9(xB7f6A_t`gSU5vo(tW0h3IP)23f?I|sO=3Zgt8*p46%pUT*z8oHZqJ;P7TV9<P=DV&Q13tcS0KgI8P))?;z&cb!BNi#tJ1zSGh4BA&g2~EvZ<3Ph;pyUF9zHjj&d(?l~iK{TzfG@x7ps<*B76@9L<Fh($(a>E%rfYM<ow(DV4Fw2U`RGm_hjkrJSm2KW06+%7w71W9ov&oh0wB{>Mfp<>r$ryHth(>$NV+_f`o)vvgWThcsg^hwOI;E_BI}wr6#1lD*VtD6pOZQote1mRS}?qBt|rN7c;SCs@giMTUhwb5PPe?13y6uHWP_p-Rz#BFv?{^+;-}F7jpiczsEvB~?~UpOXjScwX0?x&2dqUI61oGm`Jf^^VWh#r=$sOa9jRPo?uie}zTOX10yRU@941u?H4uj(18@Zk>z)T=0<3hU$1rkEDUL(80cE6#n+UZ8<vhE+*fl`jY4$F0O)}?3=WzmtoVKk1ow<`1gXa(*dLIow&$$80WDjK)obb8SB1V*AL0_cN5nXHPPs3sZQEfwD%)jqB@12z5W9F&@nyBO<U)GV~E+WOx4_jMm+G@1qKsP8(TGi1YP7ey_Evv>o_LvWWmc-zsKplM~Z77cjW(tCy<f;$HPBz29S@l3SZ*gCE{0DZQ(@BV^6pAi2CD>HI!(;Hs&dieD&Av}HF6LZ+B&<|YA-YuH$RTCFBmtrJ{Y&IU+!;JRwYa1l^%QlDEo(`FN3PVFON?GH4rw-enbkFvg|#>>9gTvXvg#-6Vx&X|u-hL}+yp?>&w-2QW188#32{3Mst24gJS><Z-hRu`gssI{_Pk&T={<-nYVR+LL~|nRK(G{^+-%xVYms;)<5f?D18<W*=&UMlqF<qc=KKE)FFcQDLfSX5<V8|Pb}d8xg;UQh0FAwG3q_Qo_2dzf+hsFap^bYn$LKGyvpc~U&8f={RMk(&1?Swfb!lLP76oea`5VY-CxeEmBCKB%FSbyvS$CBLQvwO<pbQq87u%wtwv0B!*g?LbYxMvf<<OggYK8F<W=_o8=uv8_#9wy`7TH@xItA_=BmEpZgR{VOnU7NN(oACIU^K(L)8MwM7lwsub>`Rl2e2O*ZPU*PgpwR?cS_z?01VnmV(3CX0dzTi-S;b6T0_Jk_rYZsN|Gu+P!uHcR9V05jv`cS7&Eqb71V}&^&7@j@`nIvEyo!30)!}JkNj8sfTxuS8{mK{QZ>!C14d2*1hwrFSt%As_Eq6D3WMom=Dk!Y6o6zMPo0ACK90a@&>Q}pIjCe>icf-<xrVPdLmrbHfdK*W+3rKUnb*$?b%+o+kP<i)fGz$g^SeinjaE9QQB~Yog@qw|!nyobA3IWT5(N^Vt_d|kqV=QoIwy1pNfYf1){VwsH&<Vvu|Ys&+(mOP(}}FfGL|=ZN6fZZjJ||I^u27n-S*fGP$%wWDaYiJunVl0y96K9h2&I=3V&L-R~OpMw^_7osH%?WJar=4tIBX`?B9<OcJ#_oup%uIj#yXu{!+EjxJnk8t-n<UHE%kc0HtqlqNX}Q<o~04aBmp2BFV|0%Hy4(Ky49BMeIM{K=9r_a?VU;uZxdWRjMJu!Lb;j^LQJC6@b`R%Nt)5#2_*iF6~HRR_|UQaUoHvCA*7(fd<LipkkJS<)TF9v*RZ{USeo4#vS)MgR&ShOmS;?$CEq~A1w(L%O_k$lUgVs9-KoJ66G!8TFf|{s}Z?6=REG^LVzj>!1S|V$GTg_p?3PRf5?jiIf((bF(%)o;dK$stEh*-UMLgVjtN!u;+^|E^=3Upgdjl}2!c;N1T%Xq;&UA7t9NkfFlu;Gqej=zjL%J4tG}r51P)@l#siVL*;$TVfL4%P9Sd?W)buW;!^qiM_p30MZ18{JMKIgO%K31Yo$-*;`43woR#Prdq_0%vFWh6{2WA-ook@kwqJm=_BM)tNZ=AKSGo%dg$XoJ+!r*tvPoq*08Ln9iK0#2TUz2kA^e$97a~%qd4sj+a#HJNX7FpCt3I+>qHTiN8c{np?ER<z%4nYU(N4#;EYo}{*J%Hcfk%w62aUy8YKN&L+=(3H@TX0((wdtNBt;m)V8PMsW)B$M~G3LruD`9gqWBy+!xiqP;I0TAvP^u_%BJqFt0C*9AwUyAzcCYimZHSTnlhN8|G;gPe!!<Vbe;OIR;=36MQ%LMeMYqZUe0dpL^>Qf9?Kn4u9^Ah8HA2*X2hP`rgA3$D8D_p!M^Y{jdT75ul>rqp>Cg*8wfu#Ng($lzNTp?uy=DGT#*D;Lz+foC$$a!^@f{Hy;AMngqZ-;ovKm;eyy&5@DL@LX9i8hdl*sTP$y{`n<#0G!c7YRvIM(t!Xr!@(gku|4<Z`nTinU-O$yBy*yP*sFjXV;u#B2s^rVqmYqV=|N9D@N=g^t`1^`BBg8UaA3O{xY#xbJT{OjD44Q4*hl4BKf>>Iz{}g#DV&{d+oMLrNiY?p)btDk_=vI^W46vTN8uaanP;==;R`BeKww#V}4}h}Y|8ZS9Xp-S&9zx(bPesvy_Wk$H%6w|#?$%v|26rUbdu0nm^`NELg$B6!K5$O^E_Hxg?vsENkcb3*SkWM8uQ4iaW|D4J!g0<q9WM_xld=hQTzIL(jf9gd@b=N%lVYgzLSX|lWnstTPsO~0sEj){7Le}X>*5DTRS|Byx~>>eVd(R)NWP|bctFkmetw^sxRLK1$Cgg5ul3R0YQdc1?7x432qfKo2z&y^y}Kd_`uVmA+9N`RZN;%xSuOL-ndny8;ezcXWsyrOj%$9#cc7ve(%YjYl|6~3M&-nr888NNnDG6tYXhQ35x!i-^!H3g~&Ep3Xoe%F5^F&AG=HUJI8ro870>J{m@0sT{A7@|h7cbe>uWl(uB<`Fa00k0&g+7b5P(fCgHEJ8PeWeHRq^%f<OyklW^LqYJ$fGR8BsB(Kjc}8Av@xrc@-&!-Rj@$oNOJqapIrNAuOk^K1Q}Lne)7@2KX=A$f{<+1htHK>xjA?78+K`btNzO@k@tuHQ+&1GNre9to4DW<M%O0%Vs*{G=PNJa%Z{h#KoYRE0WO1R@tZV<HJ9jWAh6J9kZX!#Yn>IMh(0_#u7C)-RfY#7$yPqvBW?b*95NvyOv=2P}EK|KObU>gg)T(Ns6(Z{(4OOdBQ@bqW99OHyPOo`LtyLaYHBDq-3Gjvoz_ErhwprQ1a91+kK1rBL`5)s2A2T_7hkFRW>>7dVkM|$%+6){Hwt%J3A^vFUtY)y2;g%W}^~P4=l%axP6n~dNcZqY@%Ynrt)}wDJ*hxC^;Hj1-aY!d^)~W+*3L6E#a!2d}Jz-R4V|lTB(ylA7^8{uKZ-zmU-{A$RvS%N|L-3>^41Z3KIe+YJ5JUTsR+ws8ykHnt0<7m>^_h-aNza(A!5u8X6}PTGZX@ao@KV;w;cf;5l|%jRV>h1LeMS+m?iDWWj&9Us`*4g}Mu->{wRt1#61Cu1Wt98zQhX3K0Ovw_UOG^VDz}RZK+VLSO3|#B94TL<>^D2q5;3{GwYHiX`l){rv5y}Gu_BOq_vfNyoG)&Ii(F;ZhPtX6%&xi(v=OjBrv(d4QVY_`YQ%`cs1DL9PN|XDT(Kmu=;G3h39AD-i`G=#-T?SvGY6^be18eCTC|Gf-VCA4U>k9kW0s|cX}}E!DKRZ`&9=W85eC|u!?IG)waza?T<CV`qHQ+!L?GXH4CuFxlVEWcC)Lb<M@k-|k*4z!6lI8P-qBdBEA-DP(f?!J_Pv#7G>n9+!g^9g+=`4Kgt6!WB2ryrHXtNK8~C=9xy$;N`Mda2kN7A-&Jd0-m02=p`5i3lt_F2$toF5x%xtPck#P;=tXH2!)Kg2+AL8S_3K&WM<4}M{kAswOmT@8wNhO*(4@!%N^Uy4N$go59%ziH02ZEkKT0H-}yWVz?<1tb@YN<A(aC_>7ICKjMefgSezs@m4c~bnPV7t1g1Xdu5l2Y>*9a&<B)dy@g<G@L&_mMQ8_6*ih>jI_4+D4{J_Llmja5$<DilqAieOfdMw7+sP+ldl2+sf-U<1b+8eUwvCMJ}Y4r<l`9>oIXgkgLBWe4>_r<W?9nqSg;95B1L@lWB}c(Gi}*!okr#Zb+E<d@A&(J7{^MLMY1Dqe-DHAUaDb`7-lj=Y?Zd*sK;y+z$k`#Dl($lbFK2*?{@P`-8R58e@3sAtB`s$ob8k&gYfLC!*^EVs+7&C|20efXhX;weOKS=mAxBF%)t2y^L96mX&zz>y5Qq*<*f;J&8A{wxIXYVvVUTQ$F7V;fJ8j!z*?N%icxh3>K|uQTp*`)ui$rk&@IJx{<NC`ZpA5gR%-H%buxTHjn7UpH_v{V2zI(B`RVfcaH2@LAf=L|LmL4tr>nr!W<cNqwZ1_6|l${>dvXI61){l6OoCaGm{rc$U}CI_zkJXt>#Acs8^;m`P!53<XH*7@8b20`g-1%f>-L)5o+I!yRkmM>z?LZFAX#=2bf66<vC=Ym+a*^fT(fq4|sZi@68fA*bntjYbfH33Cn6I43)$DLKvAMZ;|3X$6n25bxmS8$e}Kr41$L>k}%-WonPSrUNdS=@*ne6hY%c)bK6T^N)kk0*fS2Vn<Ob>lAa^daABmp8!OA$KsRb!oeVjc8O;3`#Lb4oq&a|34x0qp)mqDC<C`M5Zi+IR9T%{$Cbe1rUU8Qx5Ll$P*)*@#HM|&Xg2INmPhvvV+#n*+*BMP$iTy;!b5_E#zF*25i+LU<g}xDM)K@@aQ9>ihh||b5It`|8HJntDOU1o|>)(>JZ{5xSFLASt@?SGxXYx-R8f@zyg&OkJWUAmr@scB&(w|04HM_87`Z3N_CJi1z<4lo1z*uK$%`xwW9qzB2`6(xDa~1ny0e$^VB-F+!I+|G)jrzbq1Lq$V1{h*{e6R6);O;8z1XJ2lWjGnmGB2knZK439vk9v-z+vhuT;tS}SpZJ!9LWKuCi*hMPW*lQ?ii&v`%9(4y(Yzz{y9%^5r1IH2QTXZm3iot4_j|9&D6J|1}bSc?(}!7<PLk&W&0o!!dfWG$1&>djOc-Z*L$7{jodHW!esEEmQ?79TOX1Z48FGqN8ZlBgF#3fzSN4q-icOS)dDcd`AkvZ!>2|<uK+%a{6YNEiU6hdkrc0oQn8*vUAk=Uo72F*I)qT5$~?L2M+S{eBmFr=X{0RtV6J7bJh`u9HW!jB5$}blD#c+(9~3>ZJLj8}QrL73Ag3GsLG-b{LLWaT1C9WIHx004g1iOsB3cGOfaIbt+!+&Tf_5+{wQY{r8uF8W1Q;{gC|JeaK<qryn_QMi<F6ZiL9q~!V&oejMcH%QLpMq8n6QVZ&n6Y#t8b$qw0U=PpLB{<MV<Lw=Q9A*6mR7<)))Pu{1v^FP9)^jLbyN>ECET>0usa<sxk%b!ID(_`xfFL(l-N?P>F&(QFJTTFjk6$rd*gKR%mUy0JmxUAHZikJ=8*CNab!s&gokaZtD;eBQJ_kKIINPh#La*LOjV{`YTu9XIPy;m9`;*s7m`{rO8)4dUT74wsIiOs*Q9l%!VxtTNz<6hqHPn21VQCA+(%=>`oPQPYW3yR#|{XVOKGs=++E~|Gas7=@gQ4exm9`3h)pZv=yM)n_MSATZPQJ{8ol^UMz-XHLIRHzg%nwh3~p-MfE}?5nBPlul@M;zrevMA3weY<J0MM+&A(7zwa?)F|RoO$L^VM{sc_LrXxj#@@makvR65WWP$Cmz7phH0Ty?yG$50608D`!a6iB|(E$^oA=4~d+51(w9clmG0YDPMMls8^mG*6AZ*hlgA9bswAi$wyK%4-g0G|MJqra-URXr9Rudo+;z*qUdvXow_Yl-fnaJO7be}8}J1_}}g2=4mK>dHFFdGU*WyZ@bK7xY=?dC$coKWqEP-;{&x+7s)K<eK$;Cueq}A~^m1-QU$sWm9zhD1GoiRq6!UT!R0c)g(Fx@!$xa=><@F77Q!qMB)T=x|Dh7P!AUU(Z9OAX56AT;lFn^`Aka7{886AK?ws_^&X=uf#Xi5n-OA?x|*K!BJt}7EFx8g{%N*J_V?$byMFZVK^(##d{N5ozVy5fU<GCMVf(9JIe}}U#o-y;$)KYz+8%~m9(_zFXK6fm>gZDKBr|gC4Bt_MuKW!U{9wS3(u_?e$FS=)^>amrlAa^^WB9s6IkVw+zL&)T)=<VBT~UVU+sPC4`^x^wN8j*|ved4!6fc%o91A2%5!E2H52O3n3Ifs~l>r5Qp9%CjReu1K#JVCqh#Z*ZY-v)L5tYS8O`MVqRl7NDH(5Tg@b!O^S{k=ex%pW`yB~F2=5}=VhIZQOZc4k_{9O+|A1!Agd^4r~(*tQ*);^&S&qIY|F8h{wa|NM|PGuVzrfCH?-%Z09-#PzZE+IP0wQ7h2*i-75dxLXO`dY>q!!mco2Ns%^1MrJITPJG*xwC!RM886G7-t-?c{(%_|9Tf7NRRAo^e@M-WBI$<_8+VB)*-)QTgR&}?ooL2E7qxT!dix_6>Ud@ymn|AjW_Ibks7tlRuGWU+7ATv2!;ccWP746$k~oYZ#htlu{)~>3;7&f|B*YJq8w%8(8JVA5A(9-ACsJyZcw&Tr94ZCFtk@&HCr{M>fIm=M|bIMOE1yGFptfs6kGRf0CO+^96UT64~hf=X+TTTbgmCXVMdRLk%S0?<{)_(FvI}~P*EJ?03-&1kzk;NO#w^t5GFR;;AN6NC6&SfN~)U($VZJuSUJSZ?_h}<MycAY3k3#QjM=fnje}WDf9L*+LRF!7#3J@}vkW%HaZIQO2DwgVZdH@)L)%ay!7P@^_Bjor1mbXgsm|>%?wYNZV7&ye9wO8)p$C|Fw6|)@a-xcGmh6wfsr3h9Ba{6i8;LVHZ6rY{a3G;wn(R2mMUtpc1_<^u*+!d;L-gk-1RC734yOQx1yeF?$Ixz|<l+e0b^L5e-bR`lF7*+Lj~Q##gTj?Xc1)U&Lo3Ys5tB2g2MvKloX57@vD^}Uv*@g!`&J)L?yuRD<-R=l=8<Dz=ap;F%^Pgc*U?_JX`L4-<=$cimI%J!z=X5DW^3M=3#t$^{1J4mMG?Ad(H*b7DrlENl;{{Eqr42RQWoUbS%cEdL6?me@i)!Wu-aW|`+F4&(1sDkWYbH)k8*6~mwUGKp?ilU1hSX7mn!0iOp5(Qt!lygeM>X>qH!9ZgBP4QSt1Epe3Qg50^Hy0`;pb)0X&wT2ZZWyhoD;`j(}IyT&KGHf;W!}P#-Fg8^={C^hC>B8*)s_fUcMn8X4ZvO5J|3s`doeeQ1!ySL;Ak#f(L1ghYd(R9H{jYAm=K_Fg#Kh*}KN)lSx_>|12eCTI94rqcYCxxRx5OJP>n3PyK)oZE(B)o6-Tb`VN%C=!{fQAQ8op7fA6(p5Ckq14Q%vc&+dp~Q(`$wpq4iNnzAYxiG9d?VZpim!bb%%IrE$U8$tVGw#iDJxIvi;xj_Ub&!c2pczB-p=d$nm7@`k=1*#tXzTQ%k?z`*iBX~)0aR2EVCWaL@F;S{rO%$WJu(N!HSM3+^`)nz$~0EdzB(dss?`(HHuWG4WlyCm<^jY$A$_Ad~ezIF#%N)*C!1&RNry2|IOITdgu4}%pGdZMuVtOV|+Q?c1!rM`uX$qIapMA!lEINwjeqkX`rSO39E%vtI!Bg-*@0VOPL4sX<jWK!cEM<e+OfAY1B@#{?C;rxg2Sfb{2t8bd)w|`?B4dcYx?1o+BcK19%U)buJ4PfWR}~3+}f(MG}kd10BP#R0hVk!4ssfzLe8!7FPwtU+=#)DL4#?3Dg{x9Nxvc>(L><B)mJXs>(m6_&Q-%7JftJ=y+goR7iAHTiixW0aj5a%;yY_f}GSB9@eKmZuL@asQoavHt^4@<8d?q6Egl2gPlfEJow`5p=XVILMo^-n=U1GCOpZUn7T(NQ)V1@i&A@)A)Pw3__jf|i`{o02dc?kU0p_A9VBa-z&372Yr|Yj%nQgzh=D{%4*%eR&sq`p#(XR3C!_)J|A)BT@4=}+i$n&dLp&^q=<E{`>oJwy>c%m#?nVY>(n)c^I>@MEOZ#%L6;=a|!>UM~yxX_l!RXX9epLre8wkCX1?D6HP;46VLBKuol(|m~)cWUiD9DG6B^P}mn~<ZX@S#|xCR6m`1xO15$;v=;UVw6s#Ai{A`7hlvK(GX?k<)qq0e}SAqHc3yF-HXxKUO0>{?vTbXM1w68AIo62#wG(Vk9M<@a>$2R#kRP2jueWKgG9(v$TKuL=!>I#}L+ipCp%L)Z@C-UY`j4p+E`sb4&If*II}FIWqDA3NbF#IvXKM7Y0aID{1W|CJeSMO~bMXcKxBQ-m(FRNr?}m9L$pkISxF5lw=-W{yt#MMYUKj3}PUj*@u5%hC5MX2EBBfOZeYDR?oeM`_%5&n~+<AGsq$nW!<I;W%?dQ2?<D>dlU!KrQ$Npq&~Qf2_k@O-;gU7AJa2UgifF70RS&h5efSz+$Df1M?dzv4@{d!!v;E4<-_U#?-kJt0h-<v5u+EQj_*T31R@<KV<{r4Fo;Cz1aXGUsv1IHG=AY|OQUT^Gu4mU7Uv&<(%|QcTz>$vlZJIrsv=e888Hvn&<tfTFS*b9X#HF;dymF&Mlum7Q(o%dV=NBgGNwNpV#Kqbu$1&x{>&$X;!C4-&03x}qls72P*aI{@vOwpg5kjBi3>Y4|B$sjfyhH4@>Zo=XWqF|h#jr-tHFwMO+lHO!E;}VI9oS!e!T9A*a5wpo{i(WMu>0~FwDcsey*4*uu%z-_ggGJRvI8Lszef$=yw5ohq_qMwmS@M0K>4sZmLEwWY`maNyNyPFA|*dtWfJ@ccrdjyB_Y8og&bY!D<r;$#L>ooN}d06{c76echhg_I%|~C7+W?k!SWnLsD?|>fCg+9$q*SS%we2W?COaG<8b|6&`7Arg_`3H0s@q*kMfyyRd)Y_k)K}yyVqX@!njSJPP3e!KM9K+Pu%P=i$ceEs@<!JyijTE1}(?LHF`flMI*yyfMyO*sC+Epg2qK6WGB-g!wc`efaZ`VK&3ViLeVZ61P8+;@OVQj0(~gsoDtZB!;jZ0VHew90w0WMC*0)MpmLn7t-Hlbiqt^`qx~&H|4t+)yH8bfu`O9f%EAuZ}49s<J*!qr3OgjS3ri4DSWa_WYPWAq;}CGsBkXzRx`KircGe&6DS4mtJttaXeLxOc7xW?gxD#7nU>GA!l(cTsB>nE><I#6$C7r0D9gQri+cjuhBT$weHrU>H|sIR+CzlWs1C3{g=YSnX;<|o7==iB1|<eq<F)<csiK~;oCF(5rG$u5^*a9<F;RV>Q6u@(c0w%S#9KCDN?T?+ViOM>=7hzB3C+Hg2TbC~DZB9rfyaUwfBbVYgvDg+%U7+a`O267!}{Kr_ALjkuY@iXZ>y8i!Cw&RjBNvR#X!NK0)MZMWU!ryHqsn%QLF7hQJfpPWuu=4Fjm}Q(k*htyki2eHG(on$*2~8Q!=n?n*&{xMvK_aPyZ}wgdzmDFWsh4@-Gd=|3;?jFy7JD5E+nAz)vlhT)w;Ypx`|;6%CMg_?yq<REv}**L)?kbZ8-fF60EZ>I6D!NQv@0Zin>&bf1m}V)h6Dbk$r8N?D_`TxkU<Rg3r>2+*p;gv<9ah9;guUO&MRERCDPqk)^jUD9efSGHt<%BNNjKt|gM=5QxeLTGdYy2_#B`ctSX#2cWIi~!qcP0nW6TTTu+@K)}>atO~HTQj-bHr9kYEESX%nT>s?VUY>ybQ*JhwJbRv!pECZh8i_~)7b?(G8y?FmpG(<frK0XyVWAb{}@W<mHL}8YI!2MZ3471il1?03N&OXiPb2hXJzwE5p34!Sf@?`PZLlkhfTD8z(iK~d}U8Vq-hIwuIBidWPXm;Xpac2^+SPa6R21bUaBQ=O&<ZMD2xXPpe>!>00`81TDVRLBi>GV_><~wmd`=murgIZ{POhG(V9&Qw1R21hmbg$$@`8x5r7Q(nbC0Gngg;0jcx5T^D-l3@x}DeT$Z<Jl0QBsM|a|8#CysV4KR<;Pt|tY_Qq<{5OkR3fQ71H(Mz1uBxsg8<T4yS1%DIvITk)H>|a#s<p@_1lm$SzlyIKQsAD{x<n}t`e+cj$K-;ylVw0aDq0{bE<O@nz>_8#`1=1k|b$Y#LP*7J%lBpQik3GU!Q(sE#@m<*fYI3QKp_Al(U3-?G9@D~trfTk-t`ygB&Y>_G@<PQL4W}R>4C{z$-p5(kQ*RCEhWm+4<oxC{@yGZr_e7w4aQT3UF&Sbo94(!_-Eh`yV?RgP`EsO&d0=I)_`r}BFB>0D{BbT2!vgmyI8ZTKKh8~L77`H+H8_&|XFf6ho--UHg2mXNWoJG?B)6lS5DsxTkST?nxBo>pgbOe=YX`GCz>dX6Ad_vt-L#lz9#B0JGMMBz^E(!WPET(F(;cUfz)fs+a6h>2E2D+l;Gm}-E9Y1x+VSht(US43SXg%2&V`J(ok$3*RKv4p^Ol$lWn`oy94#T}LJ13%|K?m_nS*0c`!@OT@WU^kJMUbYEXJ8?UTK`kY%1S2zt>wy(-;j}Q})o>+|gk{e4V2SH;#qGR9DNcVNfZZe$9WO8jBFwQuQADbnbfe$haUF+@+X}jB$q%ezcrnvPfaFYrzZ;pm>rXy(dJ(<-)ghab_CtP++C?i@_wV=`!_M=Ig}6Ft!k`ZW7gV@Ux_c5NNiF--i_Rhep8qJY1!s=~f6XhJ<?(MWp|1MC-+e8=npv3`R0B*|>`%vooWL7JomVN!^L1K084)$wWI<&>i!uh-U%yI{~?(aagR<ACu3Zzlv<N`yeDR!qWzbnEiM|U*DC5O=0F64`S$Qd`2PU->SiQBnG3ZRa*mj1I!_ot&KB!qC8~s%dP<dQpRFDk4;<YNL;dw4)TTA$B?gbWLAlSb>S=*Pch>y<6vQ(v<^%%YQ-25V+NSYWICWs3L80S9`{n0^&27PbhW!daL4k$tO9ePVj#Bj#@H~CO*wjYr;6;yO(wFsGCN^JBc$-Q^Ljs6lbN<&GPq~X0#Z5aphtbB%(4J827j{uchJ$WMz0H^78_DKsjg{S*d7Z>9^QF2KTQt!&5y(-j-Y@{@(2N-s;~$j%;yYSj&t^P8M{MLrK=ZLLcvqhmW7p@_Yg15?Sa($gkp~2=rv#+LED2R8o}ID^rnZzQSvkfwH*g!`j(ulpz*X-`h%x3A`pI!BB#ED_T){ja!>0dl~8h#I5Sb$EJYs*cqe8x?buZ+L#a$nD=B|2sbv$8TrdhQ2VVnvaiHDQP1>R;YUm(87N{PG0b9s>SEurfgV~3;B>;#7bXPM%Kjd)iwDsPR<3v`m21~%}?04e!ZBxp<Lkv)4#{^`*vLQ{pE9?r?cPE0}><=;lbv|Xe;L6NgeOj@&JyW~cD9S!fcwL>-C(`b|Hi}AQh~X4Dv>13{c9P~kR5RKWiF)V5{&?;DQrCDlc!Hc1&J2nSCOc-98POQp+XZNsL^MuyT|lXF0AIo4iFz}5HKhN~+AxxMkuVsosbfO@5IZjtS%6Iz`?}X+S20-3U5yNSVyK}mo=jx#b^%kx;5KeJYCl44ga_p`i)IB40~H7Z`dga)3>&btoqy2(GT<!F?4c8sX~H9~o&rcs_YRNqVzQ^{z;3&a#@2f#MABkf*im+LPCII~0V2GU8P{<xwPEo?aJ2N36Qw^}<Wum0)anny!2#kJe&+CRg<%rj4OnS?bss*mGj|7@TZj9Sh0|zq<CO2}S%zo=>mGF>8_@S-s$N(>r!0zWaFR#|O--<J0fnpHvr>3CoLzq%%M^lTVzJeOHcPQ}A>3L~w*!r)McXP>G4_IH?$eG*^En5wCG6x5p!$^{SO@YIRSuQlYd1>$p>wmEL1PGq-g}AIb0|(bJH9<&GRbu-koU(w&!UTrWlLE=U#pL`0K(dfyo<22CO%B?#|oRaD`b=F0Xe&E#=T<66dR3G?Eh23Fpt*F&>B+Cw73L5hEH~RQVmecOcgT<s?bhIw<XwKuWF1=Cy=9qWJ7rHbPW0B!Ig`9<LvtrpffpiqRK>0VJ`S{^Q|Cd2|81rfRnqjMFVYF1T}1KlxrAtehj5$@P{5D5AF1GnwkqR@1b~(%{PO7Mlw)N5`_6;ysT-qeb18by&i+N@x7vBDuEWzP0cnn0ss<k=60<$wYLZ*RL(h4vp&Ow>nd0$+MUS=j*#~)C>5BrN5PjT?MTYuac&&6RO8%}7)#sP(F3Vzk+aVQ`o(VP=K{T{>bbx|#jx=gQOHNN%;U@;x{LzkXC~B0JSBvm1UkKfUyVp(`7og6qSWEsesKF)4Pybf5E}A1wkI&MAH)%Mg>gh84e)3J@B9N|405|WbCivWBMd~yW?~szPU46(<TKr0kS{TCu+ZqbEbVJZ@890+6ywQn?C6b^n=_af1hRP!yf|xvfxQ0pbZO`LYLJT1x?Z(maJ6MOQ$F2eA=t9Cz;VqFw1~sAM!DD?lf!}m)bkc4SLoC|Padp85H`W#4su^eb^&Q$6-;K7Aj)7aroSX(#YY_tLyHAY6L$|jiQ{Lqz^DbK4^uLao!m^TFu{+|M`0oQtg1$9cN#3AC31Gg6%*yXai4g22dh1G4qpM3Nz8Pn0O0^w4O@<VhN-&WFmDc<rc-S;1#z4BvH)kGS$rBg>g<Y2^PbB992wDejs{*~hmZEpCW7j4!6<Ut&n@-~{skr!BD4?0a3p<169WG>q1VYS&G`))g*sa_A;hqWKKrSe%g|2owhjhj*y7rT?-XQumpLI#Rled5B}^&({!0Y^&;e1FAntP>XdQo*R$jNMdDC@Q42x8JTy<&7(G5j|qCMr#4C26qH<;uPg7EhE%H0HFAskcW!`V<>T`beahL-LM*yq-F;3A`gesGC5=g4!qQ;9JeNUewNjT==f0GBs_Qu5jx&t(W_xPN$$h@P;Y=`g$R(NRfsGMKSgkZ+l%v8V9XUYPSZWQ9ZQ5yK(d3BsWAc^lj7D=X$3u7096MBlV4nfn47W(m&QNqgd;U6ByI<|E-042Qzq&wCv%tckrV2tddM$;MU?pFn5HQU%A$i$oUs1Q9~YZeZ{mTJY2r_%$WfHkwjavdh!8zSe$f)wPT{RSNBTUq*x_OoSdN7iXV==w?G$uA@pMiy3WSHO1F&^7E8R4G<CDt+@9V<@Czn_7`0wAo{-mBrZ61D=#>8WyS@G`>e5I@nsiKL2$pz^XIP;1nKCgf+IBUNp>eyYbCiLSzfgHRHQdyFgaTPCFj)x&=BG;p3;rGKOyd?gjyOXAVg%%&fjNDQU7I00!MJfw+}Z!Zw!#00I*z`^}}y^l(u6i3>=GX)KX)&tW;^c%zXB9b|`#d``ZR16DCYmTUi<38lfLr^sj{Y1A_+K1$_cE91#5r6+oV~mdtq<Ab|=>+PNjc=evNkSh489D(37z)>>&*Z}0%pK^9Nt04hoJl*92ORA4k3hJkZ@PVau~{fQIwLBNnLVdkHfh5s@o2-6{;x<U~?RMThtbHM`6eraX`Y^Pe9u84xA<a<>l=dek)J8MU~FLW5lD{Q`RsY_m+$Dw+9**FD1C5%g$TDJ6opGx7qpH!X;6ueyeqJVJoS9PIKSaQXA5+eKV`^lQc!}zF<d_zj(Z-2X-Vr@GAdb<+-55hqi7o&u=X6dbtfoqmj%u|?&IBI$TRL}?&phZ@He<O_c&{dFQpqa-dI64d*7WK_nNJG$pe{#iPmDPXuTu=dJYC!>2t{LHO!{ZgN0}ni&@+~`oM^Bh%QQ$A14j2RP|9KH5+)-87)8S|8?J+y=Wt{BsMjCCibzFrgR4-0;YeH*f)%68qQyBHL95)F8Apeq{S`DjhUy$mF;KQHmBuz~~EY-dU5ur90$A0aAmr2MM$oE(8MD-C_XHu_cJ8>_6tvJ!7@1yT_Xt@9_Ya#P)a=8+j37UU#TX!o_?b4YS5kQoS;FQ9OXZNN|egMXbDW}x14$9Z$oDQ-BT&ApsXHDsKxx{9D1K^Nld;t^Uw(ar>lJ3xuEK43VMKAeIvIqGi(<XijT%)CXNhRg8N_cuCb#XshHupj)@-?@?C?QAy8{8Oe(s++C)QU3BFs5*OLIVlhn4{SDn?5)qx8AVz?IG9{r+co2ht*t=AozyOl&&Uq%~1pl8P_kk_7DHpQfr}u<5Qg+z-{C~38w{v(GO?EwvIY3iWT%LL!D7_{(0$1JdYH@H*`@dHlI|LJgq69EKY0o=ap8vNT^0bBbGBE8RkA22~YE#)-FAh6A%-5%$2qN8U|dj95{{n{_&zEKGBu}<nWY@yP-`Wh7&I>1WV0ikvw8}d-57JOYWIE0w7G_(hq0Wegdb<JmGp1aFs2WN3WGRN;aMxh@8{I`Qh=tL`KauI=KAnrXt++s|)koqk_>jWIe8=(HlT2GUzOztB;qD2GT_Z70#JU-L_QP8?ch^J5t5v0Q%9{br?NN*?$Sm;$+>NS67sC@WyU0Z_NualXgXp8DP_;ndS%zrdSig4M+Y>0B1c1IELiFE*trYZp<>@<JM~9e09NUEyM*ph3&<&>g93h52RK6feWWVsvIRGbOBqX=YpvW1Hhrxmx4&afsO<MnTIaCOVDpA{*2T~OjiS&_E}X*=vjnomltYw_gTU{P@N4qY*IGQDn#S@aNwN5g!N$QY(A$QZWpewxzfH>y2;l>S?~Df_ut)yA<-?aeyB6r`|y^pp>V1qYT7HeZ|211ck1<Tcb^DG?ox*WN#7O}E;AV}?_uhW2l;FcAj^0tfKJBf7#2f|5wk*Z9;%eUjMqBTQor$w2)tIDY*gItg2I^6t{7GZo>rZaoSFp>-}>rp9AJ|Me}FYkjMQgfTH}VjglULC0JKQ=k(7%jpH2-!ZJ4m((sc1ySdCI%g7G4_sqkMkU_r~NO1FCY|IS`yma{ERT3sn%BfA)U3=#kzrX1NbL8ayjp8Adpa5!PUtZ4r7ihW~F&Lo)>8BvK4MFr%g9IhUyXL#wHj;18x_5D_1y9Yer&6s(`JZWg}%Jte5n9WjOqc>DIm$Ds(QI_nPfe0)oKptVX(PW5l#$o*4YJ(b?jB8oTG+HppZxilVK0Jo|!C^CH?>3v7p_4?CJrd)+3HS9Tc!NwM?_=E4{D}ScvFR#wx2ZA^EIF0~K-*7}i<0`X(SlqeMk6KH*j1i%x{=lTR;oEzzLFTI_Ga>ot;ajk0s}xqaBqnDBQw#&Cz3YwnVHKtBl5NHQri9{lmcyof5b9{5I`g?jJ3*YRz7@X8ImoX40<ro0F;fHoO3T++-V?<4LS1@>L2}Ox3cUFX{^E)@s5n=!5;;#czzJbDH2kybgn@9M6S|3He8=ogKvzoWb$!R9bi35jHI!%`vlqASxl<x<%J{}P^CTr4&@nYi6Y$y9k=L0Trk!=hXU;Godh?lSNbb!8}ua|3u5IELja_uVkt!8MWB*SxdvXbrQ~mAlG+%He6ZjYBY)ZNt8UG0q)J#QE15Ev#My!W4o!Cnx1a<tP_<!R9B@61P|+AWa1%e+fDi<>*k02()?t~jE5Wv})C0NLgB499xU-gIqOEtylx~5X88)m`K>I`Wf-c*jI{wc~r6Op)x@vu91T(rRZ3BjOg$*YhUv6^@0NuxwmZyjZQ)P0hWF!#di=l9pHR7!@C+E|a5twvB`{0NPA1h1&*a2hf8nAHoioOtRq@iF(<rQxG5<Cw$nc$V>K{(Tvz3$AvYWzHCOebhDt04}$XBqq63LW~|!d?;R3BXkMb*wD_%!={_eT?&Cr<Ts<dzR)(+>5+Hkp{2XJnZ^13+5I-(WkKAr~iV`$8Q3AIU00p>xH1qLXKhc&&uF<;Z8duH&?VbjFqADj>=0KF~IoQNpE_)@ilT*9z}jTo`H6Fj}v?ehjVfk?R%Y6BArVXuqM!FaoWFW>;~kh#ea3sPZ9<HOLsH~D(KL}Z<0e%D7hmP$evgePiW1OQn1INaabk%TWJvU(kB>|&AA>EyXDU?xPm`aGo|T0EO^kFpqT83(-(Bfn#KVvDNtpcVtIHPB7Q?{L*Mj=7rKV@8ebcI${oi4_p^^OhXE?v+8G_Q0N$OjQaseN9bhB;yUK^r*H)i1Dvy*>o<7@;;W6Fk`&!U@C-^HuuxFDA?O`BhoFaV8Mbe6q4CFV14u-jKH#^`CaiIo1PH&mMx6W64V!kP$fF7Z6L#XlEFF-OKf9%<KkV$ie&V!TwY!oD6X_v$Vbgij!he`fBPeI}T`W)K^)#^Oss^EFKBPm5rxkVX<-S*S58X<0Uug{$VNg3N+?4=HYLN8WhxPDf>b1K<GY90c4@T}{_Ty%*cvPqCL>ZRRe2at<N9zjNyRR~~#2bGj*?%EFjq~R%O(2a<7uyb@fDKKicZ_Ab>1=>5yQ1Yc*guH+3%$%4~9HEAXV?yu3DKqC{C`vLd@N-Iq-aMC3jxC!mb*-&d5JO!Q4RpN2$YjlqNsJ1|L;)z+G$qj2f^wR^9_A7oKU<KWm`ohZf+B~o4|s!!hcN=Wm+E`(#=FX(nuGO4EfT44M4V>`$)@MD5RDN~;M8gei!u3`Wox~5C!_79-ivqR1mxy@FwUR27LyOLTmtAOg4y*RXBHH+2vIGFF7ZO$Y@v93<Yp6Ok@<=+;j6FG#<EX9fiddk?0>7a>ZZkshwy^OvU|nFH=`y{u>k^8&yt$h**`;nlJUVf$iaGnfI?1DYQzhU6tPkr*jF07o}`o^30uBD<qflKJg|c$SaQbNg#rXWMW}WBaZ+VPnXDFKQ?iI0XO;wY+__p?oNK;B4l$;%pixM~Rh2@F(j@ai62sQpYc6dAKdJiY#N^50yY?u<{<XDs+pKLm$vl`3TP7yb*`NBoht*%aE~y>rg)CYch~*ss4`_h=@q<hWks{=VN1OO3VSN0ERe6249@3in*J<qRLVBDYMJNPt$X-#NvMHRt8SExsjW4OcTtASOj<hgnurhO?i`9m~W0{8sEnrUBPp69X%2Xj~vxn8}CgOM7`^+n4XF7?qO~izgcf6%3G|V2;GZMYo4?8nx^TA#(6Rhj$=QwsCW;5StJ~id>1Te2{!*r;1x@6HlLy2?cbrnc8r|I2U*+oh@n(BR6j0V$#k)B?bZYu^taT{8nG*YV9g()`RARnwFWdMg6S@P!wlLjW=9o67<HM=A2IaiUc8d6KKd7+p}2BQ|%^@-FIQwM}Z3#AaCIE%q$;N|Tml*R=ur!+{P@*dirX?v6c9tn5E)Y%hrVgnJ=NxQiJXrCYv7+j&3u9_+#%~u_QR-^n4V!Lwm0U1?6GYAOo;cJG{h;PcjSTWX4t4*j&cL=b%0p?g>!dkEkwX|My!Fqrz<gFt%Q#SURGl+wLQF6i43NhT4DsH(b<oq95W6g_Zio%-HMDVB|hM#D2#})Qs^F5ajovx$IgrkPQRZ&7w3dnNQ*xjsiz`hMftseJb5~SaykC_AEW`3Gg&MPI99N6X2z>uX&^o`DZX2`kK5z*Y%Wr)XIGsnFr)IjqGFM+p}g_ioc+3#?Dg<_E8Sv2VF56F}&&O?&gkcN7YP2E$Cak$vJsse?v1LunlncQ<OjE3TL_XjWo<{gc^X@GDOB%ff`599%-|Hc_O^0EP+mN*Fg42-AUo#8P`W-0+c+L>(<zFjd?h)5y5i(xE3tV^%Ntg-TU?Wc2rp?D@&vQ3GAxF)hh^`3ZbFFgXuO=O&6<%f)Kogmb+J=oRbCGA-P2bw|N4+;{Q6n&I0K|yU!2-hO`^AHniDD^g2`0q6x$q3Jd6aM+AJ)9<jzQKkJ{vGcve_0T^k_)VWeQ+QlZCvdd4J-CfmhLj%`vi*d0K;<PLH#FIP=p28a}{8dazzgV#Aqf_hO~g(?hi%aDuR-j&_(hBf1Jz05K#r|Pa&*p>M~=wf<_E!pzcEj!gGrhVPLNw=W<JvNn@R1kDB?=@Hw1;i)u`;0Y{))MdM`l$rm&U)qJ2F1W>l;IqK`q7@rblG2&)s;tWqGnvp7BOyBVNsCH&VqXZ^DLK5vw*-^Nvrb{y&`(MFnULkWqYv(7NpEZ{z!+)!NAuK&V%~AwFs2_sutjl~ieB^TeSeMK(pwmRF1kH#~#Usk-YKj1^c@l{&5)Uo8FjqZz)^>ADlqf8;1XD!6xJYJqw;0EIc|b{;WzU|1mXo%W5C(Ch&O)uke+4uZJgJ5KBCvfIu|B}NVOqBWR+zNc+u}05Fy?#(n$12uI$HUet=sZX(8ivd1|HvH-6C~CndR`gvDc>%VB0^iF4HSc@8(k?RjS9wd(z_oS2>$k^vh9Q{g={!ksRDT$t$a5EMxUhmp!0CbPYPM4iP;0PRXXB7bO)5<<(FAWL|N7*s3Cz%AsG4OFaQNWJ(DPzeRxRBZh(exsGDC#hLqa*Wkmky!vd;GBL5k=s#tm<GaLqTk|~5NM9Q_ZNAnOGo90mhGs|a>h4WVgmQ~El>ha;4&>i4?g-RY3j_aRHgR*`q?+0R6SAmFg*?tztS@X_qPPb^5G%rp#L`X@(})~|R`@*d=l$vVlk%eK!MwN+9wm~<_EsvL*0!#6%z=f|rM8yempaao&l-HAaf1FUwQ<rQc2Ii@8v>4BDJ=0`z23$IUU*VEe@}A&iaJ3~fZrZWUPDCtXL8g+>)>L|6r(Gvu{esoI9NhtNzQt}99lYEfdzdA!CESI^5$m3b&VSk7|lrteu*x@5pv)-5~!0PYx7`ko$n`ZEi=S{-ysw&aah?l#jip~l(9lYsEqrR=D$1`XAf}())*pLSsF=ATWFS0$)$ce5ueYUl8J4fKPftx;a#`1bIsW9h}R1ix0U3R|Gk3C<AkE!z2vg6+pAT$KMO*)*)-a+qQex^(Cf$V6||trmZFSyKgEM*NYDW-T)lIGzKA%%<TP%@a^MAIfl`r(nit9*Lj|Q^M&?z)H*|1pn0pPyVDi~|=pBOjY=HWlK$1{i6HXPQJmDROXG;2ba&^l%stCku5u-M>x$zh^w>01Jo*ObiA-ERgz?)Ai=g;pqdmnW+S?-lKN8dVnVh-thc@q0+mjjjHZi+hG-22`!zmPkgFGX_HzfUsHSU2*09=?<piK)%*9TDX86`M?+*q%V3uIy`a`n{fR9H;9CNvii{wB`Y-(IsWQV$|2*s9%V6#XBlKZB8lb4Ct@B7_bM-HBcY#OLC00z6Q8;rKjWPd8Y?if62FL24)8?evGj1nWWxJP{a~~K+wiLMQHH$OI{7EUBws4OD~*=SUq`RTJ^w#k$P>)^5Gk7Kzvdg_4UBXBbA4NCO27FQ7v+-3>GfD_0K0@Kqct)b`2f0VT*`-!{Ftelcy6mB=h4fI?!kBfMk1qKHVy*ENZG9{a4s7NW-bloZYrtAShXyC%PuwL|j!=-Ox3HeDYq!AHo@vS;eovEYQOTCL|vgEjW*nt#lJ4eL8a4Z|WT747v}u*^!XbiI?7HKK%CBVpMK?SrMnK?3bK8x;NkIZr~X!uEcALd06kVrwj6Cvs>*M{z1f_ws(#MUhHaZY74}`O8V}+krlzj<g7j_`$(VyP3}dsilpBI3j!7|<jfoyqKNB?zB$k|ZORzAUXuYl3Z<XxPqs~(CSn(y8!Ns^&cERCk*F|JMBe4io#`m^-PaRV|I!X4k2C4N*5G!(Zzn&7-TnhHcsD>ErY69Gfj9(lRD-+A7s)Og>q1>n=M}A#3iXlB$$3F-LsF$IDA+JEBItx{FSFs6lS*XLHg*=7KztyzC#_(g1Q?GY5^RIZHjBnz^CnSXm!bAuBCP|Ha$?<&i9B0~FUc;|N}OlIx>T@};j+Ucz2l!Ef)<tWGwb<z>}S1vGhBX-z=~A7gNtXHN|W!}VXL;S#1CqU&3c#yv|Lww5xAW%h4RzC?`jQZcSZ`9vTNb~m?zK)J?zlOKDi_$;Buo#**uyO@a|`zIPBw0qA3>0#Beh~Oir<iKReTz4<mPmCpxF`YN;01#5697q~d^>ssDm}1LW}>9l$T5Ek!;hU@)5}DT5ZD!b9!oo2ITug}NM<%&z^b;Omt#|EM=a=vRsfQ;>Lzvr|2Cg{zLD17vRjs)&>rKcEy9<x=w&e-Xa|z&!UVz&}IgS7_9sE$|QjsTt@91D9*Kc{zHRhgJm*oN`lAQWD9hg~$a7;B|N%te2x^P63YrV*whM%YhFgs-jAa1R#<Ux<Zzx<3rL50ZhkxD{}U)?jNr5@gHlCi;fI1fGL25rSrgJI(uJJe{R{Ejmn$t_0IcSxo>|Hd&4yyqT{j=fdY|T?^?EQ@B0jKb05!h9XWDfJXG&w-`3Bzoo;ge_Bx+_YuC*iH}x7XrgwvN#0X4g5@7lu!Qt?TNK`lXx?yYG{%y}6TmRkpTlMi7e>>)VZD&qp-~3F+WD<rJ&Gi0On^{|L&QoWec#TgRuPQc{Nz7k30NHq4Ktgz+fJ}1t7r%Amyu-!ZzGl_d?)H)S8gpHDJU>s&%>8#>zV^Mv(`0rxDwsio049MACq%>X<;_IIy;ooVZ$$rdS4`a1T}9TM_}BW?vm4WW)&AG+d_|Vr>C4*KF?)I%CW8i4%Y_BfTo~2~>($6+E%U^?spx~1YvT%YRjSDYp54j$*dD*}H$}dNocpQBt>gHc$eEAZ+U9cO(?#ju?`6)zOyu3{lF(*D<o(QZZ~uw-h`Z@~X^f>!#{nU%kIMp4sgyb}c3r5zMnq=AnOICKRMkFS2H495GciHIRw}hJDvwJhkeM1)WwL+;g0=kUx?X5#>{kB41j*V$pY}3ecyXbFQ<j*S8rA((b?hznWyOWJWnRBVm^@7EqFTO7kCGD=3x^xnSr&Zo2-$2xG$cf1L=A`<uqJlQ_N|fUNVK`AiX#NZG+G>u*ijIq=s2EcUREmQ>JsC+cJh!W6RrbQT^DJ@NY+P%tkeQP#%OerOw+|g+kWlA!zyc-i7Zv4%l30(Bfc3O*j?^P)(1sH2rNwKbaW&~$9g)I0wgeOqV$Hzf+aC*%&KCZ$y|1MCenyAd*M<mQ)*R#CcKGNpe&JqQYws#%8QQ+6%4B7y2DGRP)r4gPpKmDbOs24SfdFXpwm&&`E&r#NC}{GbuO+FA{DBTFl;;UepsFq7b8ry1T-rx5pD2j_J)5AEFuyw2REN+uWx)G3J)_cqb}IEwgJeZq`;Jfk?#izNKQ~dp1T}MDEWN5V=7=+&gOP{5K2M%MFDqX0KrF6p5f&r#Zu%%0Scu~-Iv+hVg(Q-C!K-Gh>4Jm<^q#rp@r`%+i*UZggVX#XCj42?42)6EI>G+LelN{CuZ_-SJr~Xh<44mVgsVO>lmyDDISz=`FKJG8NcOjT?@u23ShvXD9J!kHc%lTu$V?TDP5+vw>E6AoqUVw+q(Yee21vt->973ZSfjE9a}T*WAbWda;jhB+-~kY(P^K_i2we(P4k=fo!)ig<7T$(J5EiipWFKu6<fp0##PV9-0X(VsBg}FXI}o^J#^r?WNNuYXgD?>7h|chSB3MwHI|cH+)F;h-#-vbioEaSY|EO??VHbw`_6b%y?JB(kBi#*JNM3pudS+>m?a?g*NoX(w)b|P=&%>8!iWH4Dq$w3=`*!eVQ{X=0zrmpxzUza&9l1xWD|<2@^%+SHLY)!LC#ENii-^wH<I;_%7j80pKdHBD%gq&rh-Xf%$V+In7xh5Tvu|i%$2cFRyrvn4^%oHilS(ss0&CaR6=B87|bHE5mJiK$Oub^V?iLo!-L|a7(iVo<x0mUzB(l?7#j($Dg%O5pA1fhhBxcOG9s1;JJw;q!nj;)I@UE|WsRtdl|&t8;;LBV*~-umVK|%X#mVa<WFzCcP*6Gyugem#>B7*kyu0PnET9p&<n>zD2oSe2&0=c#be&Y33%st52#B#L%Zgk90(nZWjj^p>iJdLY0o;eyMKA9xw9?|kWJFi!I&rOA9x|?s73xHV(rm3v*2)E2xkS{5lh5Y*REUv*0&=Zdh!!F;Y?fP^1V*6|%1YdqKWnL2iILz?%_s`PMkXIjrbJN`MNuIkIw-2;BEexKkcmVRDQ#@(=H-OU%?(G{;K;BCBP5W=5tEvhAzL#p!gyy~G2ECPBsMLEQ4vzDRKZz<4lSnX+>g$vMA!MTA{qby0s%n+(@+2y8V(7l@^~!Gq98~G`2nOt%GQdHB-AJ!kU}(L9Fd49gTMd)zz8q^5&#C~CMds>BnMzomN>JHc{V9n_D^X4?9CO98l$Y8FYRkpsUsba?tr+Dqt@<C|HSgUN;Dc6t)-@R04pf;rt7DTA}NU)#h6y*jP*-Uckdy;EcY%L1oP>txhhM*1j%3EDJPP9cY*e+($P{qBB9oW_68?-X+i58iHn&iX<wd$Gvd6s3qm(?+S>$ywTFdnrgjyqM&RIVd&XUeoRzdw4I_{ZteEWDLRDr6b?NpDJ7AS<*cM6Bc2Ro!>7z13hZw#WYuveTJRzr+JB3N^H^SA1^s_7Zze9~Rg&M+n-cgm*5PBwzxa?X*p}?(iF{3{*Jtxy+S2?2udqBbl)|ox_n8V3O2Mu*;ncYG#X0ulZj!QDh-Byk#ECx$U%}7;#b-%8?7G*j1kPriT7K+5VE*u*ipt+_+_M{Wqs(+L5U|UXxUo~YxJc^1fp;QnBO+jQOTv2Y(nOq{O+){ep;MEP%=OriOFKo|=K}lNaU-%?@FO$b0Z!8pGYmvkRR-jNQ4u_nnS25h@zdXG`I|2pYc%Ip9s*7}MR_lq!JAFewETuRL&V1>H*eIa*KqID(H?Hyv75%+2RL7)6T!qo<j)}I<5(dGARi!NPab(1(D*F)R40AU%xM3}3Vf(Hym3*_67`cX{;AyKYY5-XJ{JQTF29Y<xp-U!EwFs5CZU-===)$7hgZq$cH=mIk05QJU+u6dZe55IJlRAfCiwle@ID#7gTeoKVZmd6(TT~^c3OF^v31+X!^_mOrTSW@7A3mFfkTCcd&;H#VJ`$rRBdTzy<x>E1X%WZqzc?F|V)oPazi}y7<`G$>K>W}kYx$dIZ#1(J4<drNq4rl3J?es#(}9KhP7DKw!9dD_=QH-Ykm-ZqR)F5K!8KvJOBv!S&}S5|7;|ev@d@_fd<mz&aUxS%TljNHP}O|f1;_6UDKWfpoKnr8A-UIwZO6F5Jz9kDA?|Dwd`Mv-xtr4}5zquh{8O2iyfSRVgBI(yHZ4GZ$^P)nL0^^0D20Z<)AE*gYK3*Pa)mQ1T&6)8t21qLFdjMX`WWmQxye#fP?3^Eo_R&CQVaz-mR&M~Y<ki!V%)%iJHiekfU;ZRic&_9X^n`xXj&lZ7pNuwiSotd+X~0=$Q44PM0Q8c!wcslXErA32b=#_Pl-r>aJv3c-K$-?OupZN(w;jUrxQ5(UIQ0!$KTRd7PJD|GuMLZY^C_m1o?~kx!L}Ny(%~QUny*g<*B)Kr_6*|yU96!8BLf~N!>q5sOk)EBWB~-{vGhx+~Lr@Jn+*&gi-`0?IE(ll^X`t-18gQ<<Pd67?s_XhfIwov82FJF{9~a^3YFM!nar|Y;sC@vn%MP+DZt6Px^q9MyRtHHoDu^v!T8}BgfnSbKb!ylv5ZE2Miuj^eSPN!iM%I^{oXy2>S52x_)OtbPDD=3qH9!Db6Uu+h}<+Rb-0L_mGDVzeMFPUyKCthPF3`xV-|lD#<B??>6NhKsL>&X@$f0Bg+rl3B}e8kNL{{gdi3piSoamgm_FriP{0~Bgrh-GELz@BfRd!01PQcP+@{@${P8(X+s_d3|{k7T*FCojF-#YOvW+UhGpJ0&i1sz7l6{h9DV+vvD1N`&q}5#K~V%46eQ2lMK2;`vt<j?;y|414NL>XfyO7|{^PiT*Sz*yO?co|k-6yE6psqx=c}M0;CPq90K&i*EQK)vC;?R6plU_3SxN9Jkm?GtwuVZ@0PRVUqZ@{CMKwr6t4KpEha$(`pDBW^q2<Dipl9u3{s@164kzg?TCG+EcKL%A(A{T}Y{Udt#%AM!G;-G2tfoVjac2U*mIu8}P`#SQ$`|tYBO+E5L74W!$O5f0?)Cuj_PL+c@YQOsQMPHIxaN4c+fy1x_hydO=dL=M=Q+=XX5=i*{5<}m%3#^Qfn6*rN2%Kes!^ISelI{uijLH0pkc~&9&l|R#1y>q?b0kH-|0Jj+CZJ9_GT;Su#^L_kl9V-3jz$JP!OZ9L~8mu+VR;KZ43=VFQDAEOpN6PU2gM}wn#pi<0lrsE2z5|^TM~v72@0~8uh>a7%==`p~_amOD0~zEGeOLN}^h#W~dQwq~6pKgr{?Vezdl)IGUsUQhqfDiD!Ou1Dn6`{M}|d<Wgci!p@|Q?)CL>o!dd>F()$b^15RY1K<Z<V0QR+Y+u+_ITqUazsDK^4;bjEw6Qa8>NP70Zhzh8dfHGZV+}5}|8YOSUDt{A;l|8461iZx9Xy96d=Y=W^S*E9dm{(APq6lsY^C!{8eQnMm))w8-yXBsK+LU1pJyZetAIUcpz{VjJ)UdW8d-xn0DJ7Ow6fsj`xQ}2e)q>&-#@H07FWS70DP$Dn(Mz@<A;t0KmqUMh@=mD-kPM|!{ixYPHr)7Gx7qPnHBLGXCuT5I3R*ih?~vlHRO~%WGJMzrQ1KYravKp+RUAtG4ACU=M+_T6zj_i#3VfW;M?FJE7Orp{*kI%W1UMWIGU|hrMfk+oy}|XBY_4>T#$IvJWm&OEqSdGu8r^9OuP@DtBw#r7Y1oLW&Dk5<<(Q3mG632Bb}`kQh~ZUm(eyMhz*#Mc%6_WG_kpqN9~CFovv{|V%0wEyi6w2(#N<|@xUB~uGWV{L^z$70+U+iWLt42Sl5IiEN*}U09oW{-Rj+_T}y5a?_|rLA<d0DNCEs?kh_yvp%!xa`kqOvK$`m;$%||F%PWEbaLR*XTiVMT!MNSjWw}r6*0BxOX57o9jyKV`OVMo;v>*9pZCk?_3UT{Gkm+T3O6*lTFcPZog``8`ZM-uTJ*A{T_OE6g<$uj7n({nuR0pO7)M#iuER8=`9~|+*X=hr5hS&8#&9#|Na@PWgv{GvS4y;eBNo5);6vf@FBwbIYlY6qLYci)fg+14*;8yGc-Q3SnvO7I>5e~Lnzd#QX>|XlwuC#=tb>&gOy@fD~yvQs8|J>6sy%Q8N;=JI7nP~)wkawzP{=yj^D0dW3^4me?=mObG)xkMHf1(}X%se=QodM6+9`BqLh<q-#K3p>wa&?5oTS!Z0x-2{3E%YPrScFrI(*Qe@r>Sa=09r~g$B+vbDg+5ncm^3(-+}_jF*Gxvb+wG01<hq#N^(dB%Nlkv+L-UnGKC+{sTa~^n2O7Rv~)+B$kQc4F-zG(C_+pN9`~Lx_{@iZIQ*w*5Q49uSXrgilapZ?2N-FE3Ley$>9BNn4VJs={S8wH=@^sdVDZt}^f8TQog;0FWLuP26<ed%i?JPyo63>o8+3tC0Rxw0F{BwhfrKxTl-+C?u@Wr2f3t9n_FNd*#eUB`KOv-?MgIk1+|e#!H;an!$mbJr0i3rSL3&NB?@DbSK6OS3667#!lBAIu2(oA<6HwR5^TVSdRk~j-`f$bOv7==J%1`{kNZd)HKrIpjRhDY?EhqBdJ)5)l4H5yCOJ(b~$1H7;s3}=9e4kM_o-`}2JyurRRZ2g7cyik0cjBeFsLOw;$0HE!i81}`sn@SzDE~OmefzjszBEy>G|M044TBPW$W*>14AO6GDou(YV$@Yofa@J)pzkjGJ<(W-t^42-&)~*H0STEYVg*29A!5QTrt|e?DDGO9v1tn2ieCWqZ<$772nRAgzaSIHzt}(6oZ@%k8E$UaJfXa8x=Iji^n@XXs5sI512})wY?fRW;+Yc2cYvt+?39rkKL`<m_DK^U2(3VzcsQ#Nn=ITt%(RM;En9o}hB1@eNvnAL#`EQIMBX~J7%-A@A+0NIBgL~+yt7YTo%U)MR1?hx_A&Q#sS;Ae=ES;B^=Nw=ksTomox;~dge}m7iAMe8;4EfV6}eIHbA>@wT0|NH)PEI)w2&F9imb)`O+&u?cJn>)ejr7lS6Vo!MO;|eEHy=g%+N$tt3#Owe4oJrJytW0W#}q1+|0p6Q!kvZS92T;Jd3ltxMa{t7C^71GRiq2_r@neh9|14{G9q~aB_Y!pk9FWv)C|Jra{*jD2S#uL|-AHuu>%mjz1iv6D>%ZsXPhb<v&1)i{#DW@r)Z&BdaUPjkN&%C{k>29;1_hfrW$U4=oP#6Ic&!U*<p+3<>hSz48(NNF(xqSzcXJ_D$;`&n`cAW8klH;5GdqsHv_f-`1BBoLOBb0^BtG06S6u!L=TcY29H1623YZZB)z~#^0YdUH1t9R*KbtUhSy{uZf;R9~N0W(1MD}sGmdrNyw_Xl29Abp?qX41_p(~WWG|h%Y&xR#Yp?n4%<e<<50q)La_VxP`_UT5%sr%=uVZnGhmKl;RdNa3oy`On8Iq<z&wx4>}}($X*rb{h%my>-27`@L>#HeO2QCQ@LO&~f0$JJoZZX=&xPY)Y!oc;+HHI|h!3X(Zp9<g3j;{JM@O2fZoRGS^?E_bPyhkwwPmR+Kuf|^XDj6#B^^GKEjk6_<#ZY7>EdaE?UBQdT=Tbz_b*#dU>}z*9gSaUfU{dV>fc_tE*!cHPvM~9Ky*!$=CHJBjhbU;V1s80GdmIoe&QX?hv*&MM~tERw4;8Fo58&hX7aA;X@|8X3;=>48&i)u@Jmww_SpN_VH?!I1+`Z&-645hgGt3WH7(6Sw~f?H(%w^<+ykLtK41$tPl_+nf1)_evzSdSQw)Q-45b;&b{Aw{8Hb}fg55qQJe{aRDj5U!`QyX{RsX01Bu7qn<K+~#s|hrUP+#A3fq?Fz$<gj=SvrUcYnGDPBr;f>X5FS3R(-vqPfdXiE1+1^BnNwR!Ttif`VKkcfIH$lj2X)*(p2R^1qU=B5Os;GsYs=c(_LOUFS+ROp`OvMmX4(VxDe=b9?q;&(yY&*sh4>;2pM*xt0d8pJseN1OU8$P`?Vf$&%kiHGqtOt>;*l#V!7!z1`7kVi)(e65(SYSG>u^;_iFl8`^vLtg;%r9EMFt+97VEd33_RdG#_hSISCrcBNQc791KF`vURgCg}}<-Axm|hUJUUeZ+fWu%?Y}~fP@S-7H@3jx>7E8-`x}jbLN6WgzVv_CXkWQUP3jWSTfbh(g`r+u)AfX;&$53RBgSyzAGW`-obJOFqOnqvn#Cq#I+`QM@37aZfJ&JeU)|ZcAMYm!6-fNR#t)_IzZ*(>2~X+Ge5nRa1R&|2AcHpN~ah--u{>uDbuM(cLVHmOn@w5Zq8P_<349nN2KYCf!Y15>&LHa-#746SINFW-Iy#j1SJHN4|dY>C3ry3lEqMzqIBWIMX7dv<6We6ekz<dr#3eD8&zE@$vHX)@D4*SRoa>uXzQRLWxcjHDTd#g^s)bYAo%+Pbe|LTAKPR3$PynAT%Ptn+FS!a(!^AiB|HrNbio375dj2?=Cr}bgiB8<**`}SiDnRR^JK>2_=q(jxQX&KBH8qehW}M$2B562^c0n2iXq5$E2hLy`7KVSQb@chh-XX-W>%9RZM2776a5Y>&@|D|H5x?I+HeM|n1!MHt?!@amTOZQK`RefiDZ}J>F0}iCi5JirENz6IicVC*u=G*{>^Dn>|RCs3YnL+VT{%Y8YAuUjxfdAU~JJ3enAceoi6OjglyV`Nx)P0G*Ze*o5$}b2k?RKI+`&H3y92AC@Pl5e3g1}pI0rYd289b`%_l*Oi2rlSVy&+ANJXdo*HJnB@CS}4mrm#MB-Gwh<PKxKvjJq;hk-g|Eqi=#*(t+KVbhQudu!F9`}K1ByF@B#063i-maXJK^*F<m*pH#JdY>>kA&$5Xz5ZJMD}|pCx6-67Y+n;{`V$cY@$Zg3=>I!OKGDO;ssec2*ys1=51r1P1gYeLin^j6!?Wfm13$Jx5lvrs|vvNlB0dQm#MBMK`6g_4n|Qpv`sh4rGXSo>~+N*h56_WWcY5xPA13)K=L2()k$lK&0JE{rb9j(soAzj#J+q0{kwrM;QBW}0!m-o@zoJS;BR&ka^64C;*E|^2wDz64h8d-K1Iod+_?Z$I}pDOmA_U&h$m%lhy{qaaF8MVDQ&XbZx~4;+LebU$IPhI**NKutzxE6@yAh56e%h`8YrU9ztUr(!KJH^`H&#A=#ejXH_EOTHi^2i`_VX#hEjB3Qq?wVlHLA<J#oU$3<v-;z^GHw1Q&i3^K3sb7O#V<dm9z{g|h!LI@L||j{q+cp0K;GSiqQ^v?<)3Y75ZqJ|?3s2=sw62$voUWkzn7IOU$Zv!k+cz^pdst#{g!^JEOCf~A)dv8=BLwgX148nuvf6D#8j0?Zt6{Q0VF_P<Bf+n&uCTtN_oSKrJQp7EmpIB2dFr;V_&(4Wa{{odf<F`9WOfU~Fx5v|XJEt*in`W;yCfl>vCft^Wmb8^8lLt6kPbEa*eAqs$x?qH3oVPc_f*~Cb)E>L$gF^v(ukd^@vp_pg1xHiJKyzy@(DLQ48S!Oy75bsD#8lcUDCs<RN_C@pM3{XVSlMIW_&$#X-3pm?0pk!N7!N?wuo~7UDxMGU}v1uN0zAC|~pk+(J6><R6*S!qoZ6_p#X1xEIz5FT~{^Wv8PluOJ(}S9G9Hu6YaBxnlm_{~(oUv{cbv%4F-OEQDM56)Z<2vObeWLjsnc9Z^$G>E^`#TZ@2bFO?xzdSv<}h-jd9h!ud`<;wywWifdyF+}@v-9#dSq3#1TK{XjHh3ulM6?~a>y#^@iW8V2ZigwRe3xOBU0=wyW8W`rYaO<EKNqJk!ovGX$@Mg=5jngenhluM+jbG@@IvyLb>_FiBBP9=6XE4HomtYR*Jk;B&*%TX`zh?G7%kex5;si%UBM|HVPQyJ(ebXtf_S1$Z%f`jnvv10ZTLx2awPRc$5FfUGZ@I-^TeYjkW<iuGL$K2@W6#0XWSM(=A2LeTu>g1RPQy&AXkGY8W}SDcWCc^-azfx*JlUgZRaa3H;T2N>4F(cg>;n28nP`1C`qQpg|yr`#G*@7U{idHYNf>w_AyilIZ{j#F<BczsA)y+vPIUCUh#?yN7Z<(5L1v{g)fSvNzwm+KItpRe~UwBYf<6KR`SI$Dt5h&I?=j3bl*(HU3X4kiI6wp?i!pDIUTt2m^$wGCk_R_&B>-w>9{)-^kg+@WhBQ55MxKKcq>%L?uj&4Edz%bZ;D~m8ymmH_sIW^z3TY7`%v|7uybWA|P+W)yGwa<}>LQ;eGKkG(TAomM9x=maD(6M)|d84ZF`pm&16h61pEW)rHd;#QQ}!e<A*|`l1*kF8gnXLt&PAK9x-~ML489grkAEC-=NU@pE4(y(`N4IMQs>D!cqTk%4w8PiE=Gy*PLmN(8jSo4eK?FmW)H^f|N81(1fbQgW@g^Q_>5?JoxX0u3>0=ymK{Fchc`<|M5yW!XYI639D|=8iBUZk#5l6;!1iMm>-?to}3)&{vdm7A$=q9)fig>F20?${;W~a*%(=W#8d*?|=@82+%}vLyOsF=+x&~0VO4M-HQ30fLX8#Ek6jVbrg-Z)Ht;Y<<Kl+4w$fxRVc~ARedQ)NOZKhy{(DG4V2t!F`XgHrLIM1mC6Cpr3?=iSQn^iZ1zRtMi}ORAiMbFJ8%X{Cdn@nfYTo~*jivg8L{E0E?pQJF>{XX1lfON7Xrl;u^l%rcENM&beFof8B5CyXoE@cXI2^NllpSR4J<s#W0O=>8_9-XT3{DHA9HDHyWXWlg8+-92kDx&<&IsU%T>mQTHePpj6vU)lIyAj*M1Gc+PAsDo*kD<m~!zn^v30aA^_55tM%WWeInEIVYCIDTrjbMlW7`hWp7zu5fd=`d<z41i91BszHwq?DM1U^EIchxTPxCVCTcM7KBF$E?@Dj<G=Vjs40uD_OrD!KZW80B^$5zR6e_pKmT9P=rx4`voVDWSjRqOtivEIoNn!Y2V{9=6M;>D9`lTmjqpqu$m<usw5s}2pzfWI8v~IcvHr|LdD~BJEi>Jv883}g%J)_#2u*<{k7fcD7@}Ot@5&6$f;xo#)!_no1vzATU>RW^etoAfariZ$``f<eA&TutN-Pm_?IE$Qi=pv*lHfw7%64iYJ2#9S3G9~p&cuF+2GOYqY=}-^l+d(>Bc`_A9LR{4O=)-yfA%}G0mJSguf}lY1I2_2el}@6#+{0wfPY;D}dda>0?zzQnQ^em;ht0Ks$%#ysDB38@c%Tr4n>m6Rh_*dI-_cOP9&V{5{c}$mkomD2d*~;f*ivnB!rHVK*`aB1WD(c;tfxUp8U&+P%H>W)Ft@gmbmjZisd%^!<CqPps$Fg5U>(eucXinI^K;40DaLP17tgZ5J|s&!cqe^3wnsV8_t8Ve(WJFHs|t}nj@6d_aK>!RZ8$vwZZ06LRGfj1Uew{;y3~po0DtUAG1361LQH>0J@{sS!Cr(dX|LHjs$AycC_$@~E5t0>{^dR{H%(H?j}HKU5ro(qL@Jx9RIzWaPjO{GV=jQl*taQE0Gf#O6x@k2NY8=<8f-0Bfax1>F+0NstaU$tX!tZX3Sd(4L5+azz|QZO&s)L_dN(ES=;Rj;0&w|ujUVO&n2BC{7XPL=&e%C$c#BbGg_83;_jqvj)q2tAaE(u`v;yq{>67<ZPGsAEC$v#ostlq?SJ3EHtQrsiJs)C{=yR|oT9OKh%=)KiT-V4zpw|_YO3O)pM2D5oAZ7kC-eo|3pfJL2KU61izPDZ1Bh7RSq;~;7X&Cyh)7cikD`Z4~W_}p)ghbvb%+NQ+QY1}JshG6;bX7{Z@QPt0Un-FuB&c!CLyHf4?(?cs$4)Yqt3YA1F=U;90-37se*->4vdG=cBeL9eSJWwRzgNRWP<)r#1ewzXcpb3b0AS2UU88%X#j51XTDwUXh;Pb&3+kHQtZlI|wvxn|y<pFp=+NSeMf4cb?uwMD{UAt*Iep=q|MdME)LP-(1av$1#@_0ay|C#Q)fUR$l(O8|WkVAHoGxv_7!U7SktWa=MmBdfzl8g_ff727MxN~VInWZ%Gb*lo?@0lFgu;rrnai<ZcHrs-4E47@6A9eS>9J+p-(e8oTQxIu(~`Sgp|2q4&5HLxMho;G&>S5Kk;DnE#Abq6yCV4N7dU9C9vf4Gt~pMa>}F~J*eGK(ja)S<FRahS1!y0B7$BmaBN-LIsW$!8;Y=eh$(Ji77NH?1ycI`Hs$JaH91)w&)uW&3@g5(Wpz?bCw;1+Mw32&(Vi@l-XA0(=W~_%!rk~5uJr8t;2_{q}iRUvEE^7rUPyDlWdXxOVPxA_~e`Cx2@RF1i@#;#}#e$5+-A2rCWOZz~5^iD!@&H~xRH3(*>xI{b(Z|f7jMN(elDnmFFu76GVRG36<b`m;#TP*pJRybuF$u~)Gzm6#nf>Q;&lrO(3&lNhr|$a%C5way{}b}SJ$hfxVkq~yu}gWkr%3!?qH?>2nEi7uoj!}saoOs6ltdaK4(kXQ&qe5TkLJAYmyuKb*RTw>y4ufzQORc>q2<#YrXC2?m%AN0nxZ2#3M{hv^TZLXu=EU)caYDBLgX&5*3s}}m~r%6+o!iqqKMy0Wz?(nwN>%H*@{o79=seUTKPbiWpN^YRJ)P^(8HZv0fLj5lTlh7;(iLNu0lFNmW3YohBGgt0cke&*EhO=AIT^^{HprS)O1dQXZsT!pAC|Y^3O6y1p<dVfH&#OaD~qaA8!;a+pv}Ne%u@l$qJ|O2!Jv#9x_W@Unif->yze<0FcuLQ(t_TJ3;3Hie>Nr1X8ru_L&>GAPg51`Y4^<Yl=ylp$-xXBkXORRGGzfyd_}SrhkkLN#>HgKz|&h%Q#F^oA^I2&b+0aC|j(^VFY&GzKXnr8p&<tAM4&J#?{EJQA?iVCsU2*OlkbHSOqkrmBLFpdtareLA&Dt!oVDfa#UNKud{Ug*yMEzA5l^P_)8S|0V$dx1)1U<OlO~m>hYW^h)J6}B|d4r96O|eqY#%I^$=Ih3k>X4W)#17uV-OPndII<EZAdyd9h8V#-AM^LoxzRqJU9MAsB^64JT~cIH$;)Bcda{RCUDhO`LL5n|ABw>Yu0D+3@nc%d@<p+<7KxTj?aPiCX6AOOdRPB_31IR4t6R@oqOw$z7|?7y@8X6bE^zN;ZDXwlI+V!_JChrLi!-z|H()_>=X)N&Ce1Sab`C6-Tvuz;XLLCoI?ytCF(uwIS+h2EK3A4`jsyO8pEmgxzP`kAypKhjYrKzZJRX0gh60j7H;6)J&{@CTM$B=d3vsIW-mAE4S0Y5A|!lxmH8LU~H#-{}{q6Iw>(^oV0)~XJy=Zs8avowBydu8PEjI+1MlaA-bllVdf^k_Vnvoq44#xcrNgedmeg0^f4YaL~D7I)Ay#LsT%A*_Y_>TB~-uLTPxF);CFu~jagm4BFSiXHG;hbXgCFP3T#N0j>m+klQ39EnX@(Y%?!?uWLV-Zqfo}19>nXCc;Y|WMKS`(8|t!l(^pB_+qbB&U9?Jqa=I$TV;H%fd1X{4p`}hAvMMNR>`#p6o;m@3anOg5mOa%{%eq^YB-BZ>E3q!U;t=f*Znc)U$7ELJ#?;%v{kqr}rLHt=8ht(JS5z$cE8N&%(DKa-V%Dis^L3juMHXX4-*j!H9bQQHYsy7*<UTh}#B6Z@{1BOiVq+rs1YcETo)U*PXSZ7VgDn1jGp*R%3wj=_)ni3LQGl&^*0!rpS!X0ds%?R-knfAKr5vbk%%quUjvBoERz<Be#Gz63Y3LFBDEL&ofx6{5JNP`Wj{8fx#`r_I@;{n3%09RA1~?a6p@e$ftuE39H#OU_tv!gF+LZ-7%-$XNPk<bSlgS+S#*}%t^)vIjyqmsUZG$(oCw#OaeU=$<+xY1++^yvi2!l_RS!666KNVJ5LcV$C?hbnVPE9w6r_Oumu*~FTN74dZL!yD3Z}1xzcPbJqp%3uX)a&Z0yU(6#{_j2Yy?_G01i~Si(0dx_P>kIaFUa4-m)>z}s3QD{p>Cd#92ju2r#8JZ#2s6{5uLc^?NT0xel6j+V{bev87+ts4eVge1j_U4wb%fD_PIrdD1E1kobQs8rYe9&<8j{UQGKLppUih^PrH1H<imjcg?<95YP!#qNVv9bC5w5*2q+k~BU8o2(DIxHxScLDIw9hZwX^OV39kuyG427)gm4|ZQ5DErAY=u&I)wgwZaGWZ1k8>Vdc^}ceN9;vg$73uVqSu6Ltn0jaWLF{Z<O*4Z;~pOcVNQyPQoTRKvpOTlnuBS9po6tRj~2C{sC!e*SPCaU32bG0id_!tH7pm>W!A-l?_WMr_x45ET7D-VVis$-1@g#ybt!i!C1pchpm26P?TC(`%+(;50hS2qTVhWDb~3{Zn{6S2u-jQJ-~?oE8o04Z4LW_!1os)MD*#2VkOst7b4b}RBld6mhuI3$XJ_$#WFWnJPjP>1JPLHP)6BiF5I|ASP>)|=%HC$JD-xn0G_L&TOy<hGxDxHUqPHy8XIrOs+5|QU?~9yFA1fQ;A42jeVgy>U@0bE14i$`Eo)+qGP_CQytXH(+S)1)emW^LDN>*|%CQ*j-Jxa}$uQ4lgGhbi`$yfk2QO%p94Z*xoO$K8AAZA0BNAWo11j&2?&1i9N}zqF_)?LW^GU{aLz)_f1%_#L9ZkBwqA7L+0~zE8?l-zE$o986QCpQ3?i_*Pa@qYvjhL9pOGNc|Wui^=A-K~2-fohJ{DoW*k@`I0f)-;nA5zx?0~+rs@RKk#>}npgJnc^oel=6~+~7x44PTCY6DJf!Xlgz5Y)BF<Mg$nVx2z028SPwB>Bz+eiTBz4ghPzSX7BEES{I)t2M}ERA_6+|<uh|^;|Nq}tl$#OSo@ExDZ$HJ6krg;oX8diey(ARa9)JviG}N`%ridw`d0ve#w`C;-12biW^E@)K>Db)$5&xqFxV_y+H{eYe1*9o9>@5MwN@pjRv`0*Un}J4G&sf88;109tME&TkaNkJ?($ir{rMDu_8GcT1BToet5Z}Ct=LQ?mr`A%gC}7YZH6&Poebo)NEU6Jyc$8MlyqkX<B#vO6iE673utN~lyQSacA#5M{+dHURBL>;SG1`QbHnVf+;5@{yP%Sp2r`_`EI7^d4tb=vRfs}4e-VNgC*W&F$Q!Y3E}@IS_YLZ<g}Ne_ezCALx2~nglzi}U<%TO=?3gy^4Ilx6)R08P?rhhQxu+U<o-bPRTmPYUmk5AP>#|#iBV!7M0Ijo{vTK`YCs2yeRPm9sO508lml%1}?Nw6=i#IZU)a?5~37pbF=+T_7cS6=Tsx7Va39)V7;GXS*REb@^><Qh3vf??Ov%qW*3s1@ww6IUKoq85=fs@3ZU&l!+lcmt;$vUC}jkPmVmFkzYQB<B9uSu0q%#!6#cG;uoca~2*E^b8To4YGB4Fxn}vf=IUGCg~8k|=!Y9mD=yo<e-nk|<pL9bo3FnR%AxB0*`0$S5!nnImWZ?_LK1>pQyi+wX06#PS(U0#Y<dlGghu5%PRM3Ut)>9>(^hly-;sC+#la=bGY6H70gt7-BLmdzEP<P%uNYuhwaSPqm7rHgq)RmfpI2WA*SR2QkX)Wm7AlV>{|5^EJnZ@r!+c@y}Zs_XPQ&YtRU7oS4K4-@!)ru871%NeSTAZP9e6odbkjJ^20aPtR&4rvGcU#hic(H?e1~Btj9zj!j#^r9*{Cjo%~sSrQJ`hn>ue)BU~r@ja0dZsl%MEqstVOV|EiOdWdNGH5g#IAG(gcq|nFuNr~IBUPn5kqJIsu*9a>MWjv|I`PshTRs4>iq;uB2w>GRv9);`vw>ebx!W(W@h2^92lbPi+tOhAt4S#d+n^SOL<02DbaL4T)3WF4{2#07y!(#*vBrepzDBT0>T*tu21Wb%32SBG84zD)pkx+WSXFt&w)|pZNbU=|OhSc5CSeM+4Qt)%O+p*+?Ep|_)t1pl#5(sm0sL~T*?2x!KF-*?dJUUYR&aBl^l(X^>7I@={J9>R1YWkHrWl4U*G!RF$)jnzw13MnRhXz5Q~qrPUQms`xzXueY_7l97TjNy_Q%zTL|G(r7)dRxXU0OPqrrlkNG1MU9k|;5_Q_MiuN<z)FZGz;ne#o{75YkS=JnTJ7N-i^hb5Q2qMILN{-Vgkqce@q(u=_4Z)d#U0fmdE-U;ggELH^iAQ3f1;7o|94S<7Z9<B!g*r6bS4*+$7SV!B}AtT^hp}N`wuk%uELm%LqsE<(_bVYw18zE9?W$%pq-ieULKszyvF($&y3n>Fm149EYzrOj9Hn8u}=^O=LUSECsO0Iw>UvA<Vd0z5J7^R)Ee@^DZgcj|8(Sy<X{q8Z@Hvg?@l-(;*BBfeA-I?MQXR9M$csyL8%o@gb3WmV)*cry?ka~R8{YCmDj8%QBWwaB{j~2#<O)K%g_m^4A4nIy5g@xhc4)rWT`lhOH`;H3Z)YRLI)MXVVmK+^uMaJG4n~V1@qszqtUjfCbIGjc?nD#WD#>mnCIJCT+PX<qZhYF?kh2aThGA$Y(zQz(pP%?Fg2_62SM*6kCKF&D$q&+D|%d+fGc*1<%R+}7Q^IL8R1f)k6nL9T_36dBNo|>Ff_LR=Tt85iiF`Em-o3aiCj|YU884k>~W5}_5P8gY8fky`=SYgNw#`Kefim&0_xdMy&kBgt`BN&BYl>7Xr@=xTGaUaU#Eg$ut8~t;?Wg;F9>aSb+n8{kp>C@@eg49at)ROMCCv_-ig*Dn}*?+edegA6B`Blz3sTHAxG0qx&1c^RreEZcat)Npz>M+`u7KJ`%g;*)QR*#kiX)@tvtLAYSDQ3JG-Fx|CnoM4zk#HXPzL7w>m<e`!H_W8H3-?1J(au#9rRS8@bt$A*!oo|inJJ8uoM6nFhbO0TRW(JP?@|*wn|I-JjW{^k<&a(jYSeFNCrCh<AOON?UFEFPTNTPkV|QE!x){z1(hG75K%!Tbg6V!d0D=n>Y?^OFdq|vYZrPQ$tgQ5kWmP8^;fG#LO)qV^>d90}x{ga$X`mI*CZDl8Jbfdb4&>>mIx;HI1%W_Kf<Ut=h%37PYtw$4P4XSc&GzzwF!}xstGjr4*pLq+&q}i~(dlTFR9?;9u)u`5*RzTDV!Cia!Bd261E0}k^H;Z|V&l3S*JaUw1#adcariHQ0rUH5OQ&yZ*9iXVs-(3&5(KhkBSULxIx<K!86+fndT!?7%Q1l`69zQo0g!e(Zvv^vWcN)l7b3JYijf3N34el2Yl;B;i1P@fR`f{38A^u_^4<gtEssE4(lO2Fw?pIg)lA-`(u5?OL`I04TcinfMhG(bXbia!l0;5Ov!g%F_hKUtq#=^3;cj$>gax)}Z1g&q1?zZ_00IM#JF2MQ4>_orV@Ncj8j%RY2!${Yh7MtPkE6gakEL=!oUUM0q7bJ+m@5KRLhgn{6}M?buEg1*_y0r9j~{l*g&0C=;e>Ls3w2PjqA(Z??MZu6nC_w|K8B{@7@o>p5j?5vRv?U&sj#U+1T<0VR-p_<RUr+Pp)M!FND<RNkGL0(Vke5Y;P<LIQk)wx^kZnpKyRqyq5P109N&Tv^=}DfZYYESB;T`@QzSDr5ryW<<pRo3APNm3!jr2InJDNH4hNb<l@3)JRJoEUlz{+(NkfQ2eMOjy#C|&Qee<Uy=%b+n0^O+-FX*qj7oF_QwjIS)JF~l_PmP}#>7@F4pEi;Y(vTj-o4E>9Cb}Sz)ZB;$qQdM?ZZ0ku1OhP#T9R}b!{VKr+<lc-x8u6+8LK*3C(D}Wo2QP1(Re#9?8pEvg=f^4+qu{$$+B#c7rZcva(PM&YutH%PV?n14vRt)R$=ogY^oe@STyLm8E(KCUlyToU4w>!f&ii7fB>NqH77Aya1h>Qq|g5~%&2jf(>4MC01XwHW`^6`t($QcvEC((Rej%O$@I}gq6*g)q6$vKP#0f)xxP3Ybu;D$4Q`bI)1Wzur;4NExKy;FC8UarIf4WlRD~Q89aRPwa+#Ku=V2_Gn2?Z|C=2)V`7m`|$K^Oui9+uZ@ri3eLv__W92M_Ur4{XzZrM3u-GJ;ictU9@3|<h6y27<6)ETHwMa9#lIwSZxGfp_TA_)hS1qbl)g=1NDCdbx#6f^lZ{5#>GB^<N`2kmW#x-?HzLwR!s&aYZ?yP<{Q{LT6%=wvb-f#q_qfAjVHT3ga4Ejr&n*TwyiOkFM@F214{&U_rn%Xlwqi4*E?&V1|`h~dCsnnMi5bW=W!mlJZ00Y?}fv8Q`u7-PPHou;{rW{$XaFWzg2=ERY=N1~{fMY@E!u+P&8<y-3BQ^xzgBjjDaw4|JNLijMbQQ{coS1v8-l~byc5q5uWs|*VZiu>Y%LS5qIiEazhtsI2!(ySNxxRLcz_GficeNy>dR9MKLB$u}5drMnV90C+g!JWa;B+rH>G+h<#njZA%TGOrdUBdm~%Ct3_CFNIeF*!*Ucyu;yhdZ4S%l^0-=K9=^NZiJ~mj~~nG*1l=q|@oNk@aXAtZ`q*!WuQY)`38zhEUNk47-ila5fR~3d5$V8I#_lhH*V4N#n}^;b^Kb57LXC;5Y6_;!t8Vx*u#fAC>?@x5O7Vu<oc;a$!g@?QKjJn9H1hHBV#L1U!vl78oTT7?{O#r70Ung1L(^M`L0_LZaQ9VX6QT%CHH0R)1V@a+x`s#w2XP<YVu_?Wn*o48yR|gsMe&D@p5I*Ks^y+BY<wD*j+1_rviEhvJ=%E`{lGDuf6OA|xn8c<>;hLQ|MnkriR7Sw72Vw&p)`V^L@}!^jt!O_5|!Xu?WZJ*jV6My%hf?zGEopG8(^GJ`fczV(k$(u;QLB8pQ<U2%9=z`!*I1{G;k#ENs$OPxVemjG51dh>s?X0f&Qso-d>&3d8IqP6w_fj*4!E}%#_L_Adb{Z1@+71Ny>B>Bzn-Ej3ZG-$!8iq*gB;Cu_;r4DHfkY3v(n!OzW>5sQupNkW`--?^tRdA{tCMm<y$AJJQ5AA+Pc;GC<7tA4dL)6p|qCyf9{GzPtcYsQBcpdnF1U_H^3s_T980)*mKcC8}V(IZ6WBiORr$j45Y3Y0!%Omj7Kk~lJYZ#6gt7-JNu~bx2(|eTPc^SI#uP2ZKf5W9yr%1N{(IHw|S=wsZcldvb+X`XFQ?DNK<XT-yi@t-bOv_IC>BQC=+j1BmBBU+j(+XjQJg2pj`cR=~KwxPa50$T26zMo_G8vTBvx@Q(Vn)kqS*i7P_Im|7K&xk@JT#RVS9A&UI-SnTyv)t?gm>8tpnY0!Ef9$y(WCKN;wWVqzBFH0!`L^z!9kn$X9Gj}4&pL+CH6`jPuWnlL~$j7HsWCscI+5Nz({Ac+`Ss?=nPU=Bmg7)r*S^|+;1l31dpq^8ye01w2aTq=v<G~m^mC3Q&=WC<4<4`BwR=nz105llu(GAN75r+$%p|&^JUNweKVw|ZNYQ|7f5BUGk2N2Vy;9obT!-_OauGeQHQ0=1@+Ms9iIy$QCgqIC?k~(0u^`&WzLuV*6Oz!0^!VH9eO+-2liB~gXO6`SEfS&(oBUU8uW>@<UAL|AK{78vGBorCs7C_x_4ra`yc=mC<K7Q;&Dfv$yhS?gEOBsOYM$6nms-jS7b6%1XqI8_<cwo7|u8|ErSVz2@D4CCd{D*HRN^Z`b>SXi4T7KW{9*IeLf`jYJf23@5e{!Mhm1}>XJ>5Ji0T1BZG*yVd67P-JbR^=rid9Kr}iQnFeWond~~lOqP8x_W2baF@F8$u{_4-k<vFQq*(g)Nn4|3{j8JL7%vNmSY`io`2I<km;8>7Cj@F<)(*@jqLP+B$hVUrU%l1b>$H}IxP_8O9>K&z*_8zeAClpaP%XFUP@vQLe=~Y6iUnKqdF!u<MTUssJV*yC_0To>a8wEZqm}-!CB-^xO07kKvHz)@?haOm)sh|)WW(UJ9tlS4v%UrYqiygq_CKhx_aYeNA@}z~{g&1zKU6|&OrEvX#(Pad%iC*5VAq25_MY~km2tg{v_8vGVSQ_II1Fg@=h;Nauk&SmN3Xba%j=6ZayAwjn+cP?_z_-w4g%}Xry<kDa<h(<$$YRZ3sxK||1kL&UCL<5N#omxcuFVMK1?WeG9kpIL^<QENQ#73C1O5Aj9TjFG2IKND@<76`{5rLHeCu!<z9|}-E{ALjhP>mG><!ZOcB|&pu+NDxt?pfuIsvP#iFAD=3$9{vIvC9?&x}0o~JpAC!QcKc-%_?v1~RhE+21mZ$rCifDL`K3ViEXZru>bqarChh@i=D)eF!L+XLIlY|MB81!!z29>74$pfm>b0u2aBXbu<vLW@8kkT#M(t))~>Y3X#UQVS)Oc1j4{!uj@D(q4}UpD3&Ke+y~+>hfuvPAzLyIlul#$LL5ajMQ2hJ=S*&7c4THN`wdw7b>^~-_BX%tX59zFYB~+!iTe3Nh@?~8*(91r<GduV&c$zc@QxSApl<*z!<K$=nVXnBE+Goh3_V+M%w`C>onM%xfMsplHJ6k{`dFeVWh?!FE;cq&#JWtolb|R={87Da!}G5tQvF-u2X9`uGAf{qNs%Usi_eF2mn9>vp@hC91)4+@o+d8N}?>!gg-Q*$WsasCB#r6AWRVz#4?mI%pl_k3;=;(Bme*j<zVQd8I-fa(#$OgT&~*H*+@t9(S~7m_oHm!jdw^XqFoR#b1ZMn=H*9l_wa$<?1aX&WN3o=W0ClXrgc-~$R5mu`qjt&>@G}q4-!Qp2DD`{hB#vlNo@6JAx00c?}z)v&q#5JaS?CE@gFW}L%{9FSBZY)?)e-8t|60Z8$T=Om+IzM`9`ToyW6{rjR-IW5c3iM=m$FliW9xaSW7t!CVvLjYYq&XiwFJXX5HJaAdL4jqOFu)C@5eADBPYtCZJZHqlX)nfPv?vXDxI3l+L0CK5$w&khW}+%XkXa{}GHHecgj*=RkTMU$j&l^g}0WneQv=ZsFb{Q_S@-Oi@+?FVay%AD+7^tR}RvOvRUS2Z#n&-m~X!q7Edg50_@&?vN}RHVZk%6Ahb&iL?|A8!&eOKV03CQ-1iT1}=szn$JKYVd1dtT!AKL&+kDCfBe>-SuSLs<K7BcQnL?SU36Be&*Tr4&Sx&C1ZBGUb-!&{<!kx*p-97V{{MBw94mcVEatz$cE@52f9{7qddzS<#XB(BLe-0O=a@Hl@Yml#&KR_m%x#f~_SbKm?d=Ck$6{Is{gKzX69*h9Q2>r#)&00zxNU)ovpj#~iO3NTN@-RhYRrVqzE<wN#gIs@=%6xO>NGIj_dk@93-w<=545X^fz4ZxH<_>nn+u9CZx)EA4+o_<h_2(YY19HM`NIZ_$D(>TGVH(okG>J}o;2O{oC0Z8EP0n%P5Z%-+G9MZ!&=J3#X1e6;H>yNZH=LZIe-~UCGKg981noyC=JpgAnFJ|jWT4uDjcm8AMpYJA44-rN&!!-OjoclTTWUujunE-0We^1TP8fIfyTe$G9Mm}kRilRIgje{yI7qJ4AU(eS;eRlcNeVq|BC+JIG{HEhN(<G*oFpMhbokCwzKXSw&(Fdcki0}(}3S^^^y5vIX#P<bP8CtNp7k(O`R|4lnG5@%a=8ImY(bU_A10?Q7KB<LcfJay@8gl?sS)vYGGxYz{l|U$>Y$E-*JFIuoBhhGxiS6T-6GmUqhPSS5bdEnyBBsH0SZk#&2%mX1ASivpS1&f;aui{<Fj-u3ee7|J{EeP$vQM_YWOvuTCf^>XCa|`$Q@HvTN26nj+6UKC=O8_Q6v!5Gcn^*izE0@-%W9IU*Dni?hx_*&TNn)e8*P@3xv{n~tV*1D<zDWI5?WH!%0biw4Ig?rPaU9eL&`gnN%-4iU@ZZ=Iv?I#Sk1$Abg&V6xA-4RYP(Ky5MDIWXT5fC2VfjCo22hOZ?q0&A9MC#>Lp_{1Og&4|p&6br!&hdr6qH0%~6sLOvp{sFv&lf-*x{{e_=2IS%oG3sc7YqZllTzFzrO6XeW!c^3gIKIQn^O>6rha}BpUI$@<()^HZb<OBG{yzMt{`(8;UP*qZ(Vib8{8DgY%XTHk_Z@Tgq?QK@(l%Ne-kCf`iy3Yf*BEpfc$EB!&q=%JKj%_=*nF1>fr#w^EKV-PwQMy83ta(2)7(A(`Q)l0^&O4MYzM|*>i;q-0eX-K&GF&R*kNK63OZey&~h77Zj~QOwlk@{D%qdG`F%d+V(d-*Y9+(Ga0yecuU}K%8m<oza#_4loo@}RXnHj~=zm+3MXf(oVuhtfo@sinQOq;Di8$?#*Bj2PO5Z(?9v1{)6fV58E!FE9Gg_Xs62ws$23)powh}f+9?2;#l>t|0jLl3;aLs-U*7rs6IqXcx1qytULfE~WYeWGC^7JePM@g?76VjRWcZ|IM*Y#K^mlhYOpLLDd>(;q_#|s>-b3=+J=_lv32L+@`(j#K0u#1fUo`d5JdboYqy%C>*Cl=ayFX<=|msy=9k)Kdq)?*1!@>DOv9V-mFJUH%4UiXYum+KO|p`+8r=ZRJtX4g4IK@DF~0O%Qn?1vu*93&v1zpz>#ia3y1c@NV>N@nTfEQ#Jc67jtAy$d}!5UjKlWfTI_kDBgS!9EA_3(?o2_NNTn^GzUI^W@ftn~fvFvk<k$p=pW|dz2d9`6d_iNUI0XZm>S(AtEhg^km@VqdRRTyEjkWVw(^>+6;>51TJxa`5oo`QBD^s#Vu_9)AitL0Xb|BJb5?Og%4Cs*+(fQb|!YqS?v6PHUb|Rb%Siy-^H}7Ou}738+8iur0o-V4z*JKD&uA|gQ8Kk*CfV)n)5RWD{>aeiq$M%TDE7^)EG0hxO`65P|@b2tbG^G$#-*#&gp`rOV58hrPwbeOkaLdJW+#BZ$z^Y!ZOmIa966>$<VDMo6y_Q@@!oRpkB2~6vPG{cg_~=sWN%p+6p$M)mYFb+;@5qzAwo>g~j24%*CSinHI~|l7(ZCXvh15;Z^}TIQJ>Dpti$MYCQ!aRgk0nk7G2T^sg`DkPYvU9+kFdI~SfB1P`4}Z3+3Sjh;3xLYmDuoj4`@E-4fMz<&#?3Ba3_(tel#g7PMgMHW;cC%J~uM-S4}fGvUw2NND=6T0s}#RQR?4HG*ewOtZH2fiOCoNDnSY6Q+VSxeay+0@W@2$RQNGX@~GI`eufv}B21JISF*6mM~-7>LQl$}9sSWTS_MbtHgAXE=9qh|Vr9{qZP1=<Ddb3p&dHem%<G1#azu9}K!4g7T_3)9;#XXvx+p;Ay4<MtokubOm$E34KUNlX8$c*#)k~Zujp8`ucIKg>?nm&&F2TWAbJneAfRUK%-^YA)Xr`|FJIs&O>YY-mO44i8Fg+tB`JqJVuL<S9jJ_k993)7-#K)N5>2C#UU0Oa9^LxAfCJHz$02TZvMp{exTAxzPIYyfvk$b-)kw19E6K00-S;-l~41t(ujco8<s!=^a|`k@YAR?aagLY7i#%w8*LXb>P|7cQd2e|6Ct?9_%1!%GG5R-p`L&z+W{c(;rgNBUX(`3ei4YRvFa#F2bF_K9>2-bEQ@+i3u1&Vp%(D|EHS4}>~q6SU|&UvkyT-n#9>`L9NjOz77#cSBF$W(Xy4$EC=Un)H+k`dVqXbSZQm@*oBpb$BDg*zY#-cuLeK1>Uv&nY&?Tx0d`XJSRY$~gZg{aJ18=c;56V^ZMlg;9Xll~o-d*vy{7*D8tmmB^=J{`Qac;?Tik&lSq|6>;?6x`U=31E>M<u#@0lAJPi}?J|v;o;VpP4M)1j7foZ}A*eSH@oH*$=obwEUP@7ZS;0M-@Fh)&l50IbTibJ427;G0=c3*k4fLiHn^TBAqyshpo6ZxB&w={HEPL{~8mg-B~8pVN(gn93c)~Z;UoEzUy2r(sl<*GMpvXsDLn)B|cvNGv3<CKp%S*x4y#A;SKMcv>9G}J2rlWml3f!pM_3}2f|b7ENBnXS@azVv6TW&>-96r)0y=o(mImpL-u2QKTgu4WzzKpvt(b)GFZjxS1^zs2U?aU>)6z0JI~EAkva)ZcZ{YGH0e8b6s~>88ulRB-!2oZunk%!gPOH1*&ky=4Ug0oVxF`KrUjH-8Jo~w7&UcHpk~YNLsvlo<0plefpGV)85__bU`}0!juBE3@}T9881rG^OO?*IhextTdURcWZn5Cb=}S_@Yv*1$gesIb-^xR*OrDSoaBM5L%7m^n=H5i)6P}IHvjGH(PWphadYb%Bud#1r<^Ex-NVtfAn`=C_|0(QN#(En70z4kl@s${fi!Q?eV$_QWm;b5T@WU3fq}mWh*g~bk8h&Abj(K7^#%PkcsAX1?2O|NtuU0b!W4Y4H>s+1hG1UlT-A*0Km_qnO@?w(h)j*Y)OCwi~OCpmdl$w03aO>mDr`%%&Rq%8QdLh5dOZLf11z*Nz?nT<lBRj{uXf742BZlt-0fZ!UJen(LKPy4|`dcSY@LG`zT<vxF07c{l#Ot@pv<K83)lW6}@oja><WF1$yU<nBQzQ~<MRwicJmgwV+k1gIUsZ|IgdW#T@H!M=a(YgeyEEyK)OGVPe5Nq7xQ4$4+tp&7pu^S_H#dd#{a?vjkSr^{Bk7z72`cA<P420dec|$VCX}OpFD!lsg;+=BGpD0QPRkQ7H^<Tn4-~{|J^Tm$7Q!j>7mZ-4JV0DeeCL{Olxp1<V6)s*yCe^IPC^Cu==qry!B=mYY97@-GF!a~Mia$d78OoVSl<f?LF=i3Ms%IH!jiU{rB!C#AGWE-TYqYry?R({cD5f1VcS=f_2mSDZc*764Efrj9en*?njMSvJG_g}TQwZ((g>MjlNIqr5WcT(mA7@5fB7Bok%7dNxKcRDm$XOCj^S9wk&V6I`#n;H+6=}<O{tB_TfP&#qmBmKd*gLS3(w9FDvin%*RX=dSAJ3J)AF)gQ*3g}iJ3a*_7XhoLd9+f+fBvm8+?j(bEUOW1zo}N6l;CVXDlD3@>A}}t~C4%73ja{zJ{81wzELDC2`XMr|TSC^VmgP20SU5{XSqwtJ?>Fl>XlVOsK1=^pX}(H98l;)_?HW(#bRt0SylU7sDq`mXJe;M_IE2vS(yCf|*N<QOqO7T1~|*Iv5VVLf8d)ZF^7VJi5@z7tovraPCydaF`>GJr=ZQFAYN(>~mRetva^QVPJ0r{Z;v_&JCO$+I|^DQ)#;2yoojsiIh<@MQ%#^7QkpVS*tu<KT#lAPglC!A1P_Mz>&#;0*8aSk};nJ$|UuwIx2;%JnoZo*hI{NGQ7nR#j*E;!<1Ue%%%Lh0QG=W=ZrFcY2^|C4X1!eMoPBUUTB@3XC3p<O`pGyu_omFu|fslCj7;(CTy^?6|XpK{k+8C9bM4HP}-q>uU@iN!|aea{KE*RlLSU@$-_Bt0Few~5cH-erUS}B<LTAF!}d+-;!bU@I9)Vvw&#9Vy@%;qnuYmbQq7d<v$AH+Y+*Llh)637O%g^~Y(unv-pC{uAw$AK1dS#b=ANIyZ}c}M<(bRHdK&|wi(6(trtQrVV6;^L<I9zz8I@1>MyVE&jPqV8X3Xic#fLfUo6Xu`=XGMlM)$X)%IS@c%3&X6&vk5t+XEMNm@KO%S12K-HhfxA&<y`vl%9&#o8~l-?k;nq2<eEOXfG1m@l-^r#Sj4ba3>PfeECR~A1%Mw;0cT<`2mAO76!|7aI&sEVruBRrogcq>m!sk`^oV(;$D3S8eB^Z6lyc930(O1;h6}I9Z1%m`D;7lzEAv@p7j0!XkUlkzet6C=ahNW04nM0XVY?{3Yh2t0lE7C9xYtON}+X^N8OpTRuDJ>3<TF)fGelc^scEcl=c5X=GKK2gKSEXmVimYo`$q**ogfcZM?KzrOKQUg<>XS{w~6)Xr;mfv)MiA9YjUugd&rTu3&;vr}bzLg8G&{$#mk@+X4Iu9W=iCZbXNH7<EFq6(NzYtZ*S-+p;>KvV5c;iobk9xAkTs1a^)eBdglXuxl^2@XzR({E<3UV~1}pBh`a!-@D?c{yq5u(N6KN2x*u~NCxG!T{UdS=hY+$N78U-V)4WK^||}82BaXDsoEt+q&$;`I!VtB`vKTHkI>Gb$%^os;UEwF%IbKIlLi|;RrXK}IfkVw^k&*l(-14Cvw|fJ3di3Qve_H$LY5h~RV~A^ARrSwor)Vh@G;3iBKdtd?-{h15nRAY9ZtP?pn_w%LP$zbqsalzgRJ;#9Zu3I<-;bV3Y}2$RO6prw+sCarUD{`RxZ>p^*u^eAo8z~Pw%=+VYwE-RukkEs=~TpMtb)SW)KX><B-3qn3}3tReVA`RXeGAf#IR02%EFz3EID|9EwJFVWP_RKy5iTX}bO1UHX2)Ysnn#>xcx1ZCKNJ_))J0EFM*+diw`@0;Qt_N?{%0Y569~fYO^Bbm<tRY(pq0Vf;G!`7_rGDFc&S+|5dd7<?g?Ip_csq1jvvs|2O*6ShZjY6&r!Hxt4{o$4#*zA$l4tPu+y>Qu*qT4IU?DUX(;^S_XWaG+PVSZxW(+W?jm47H5q(=*;4IhEQC-v_*)o3MESeGgf?QeJ}G$esV~3=N&gHO*9Eizh#?Ty&fap{sFjT(4N#J?9H6H$iw;Bkn*l<eTB_GOefmS7tqQs^q5`!BMue#}>rxcw?^Iv89f48gexf&AW<Jk~NUpX>FlVd%P+3J~<XqCCAh0+0qXc9ET<AEereyK!GNOF_vGILbVw_d$~*)Nn=J>jFD0~5uvUdNi|~G$ACSm4m0u)Du@1JR5l6jA%&)<=oA!NWt%|N(^M2CwNv=HEJochyhNy0*N`|ljbGW|RAl^d4iQ<8e=UWC4}R##g+*8%{4lV%P~&XZ*Of)%dzT>ucQ*+5W4{$UW@M>x?@tN7DN9hzV>WbTuxX5eS|hJ3QRayO#0%b=v~nz|@fQ&SvdvX5937;&lM~RG(FA};#v`FfoR~Hv+jkopGuJT;mSGhg4ezs-WFBOU6GWT;W>@EJGhGpL$<Pzvx`6KvWyze_+37O=iAi&j&jZnl!4n%oX4xTmTX~0e?<R%}1G&xh#VM*c98V&-*IEY7a>L%EC(a_BEq)QhQXKJlTjpM;kB4>Ya(6GY@;>kyC`PVKHPmbm&6<Ruog6H_tBo^F0|Hx_+&&pvD(OITUwJ83p8^-{RB?ZR$<E187V$NNTIp9EFibNRhAYc-rK^G$V77k9{~;~9n;yBMv`It7wc162iu)R`S&5>R#oH+_w@*MNkG9R9WSL`#|BJ2JP}cIR5<wdPfHA`%dT`(|q(iAmJvbL2p<)f97Eu@Rsy$zYT_I8Kn7*JvZVkmrwc3WVzKG5yP(00hc6>-#iI`40?$A5to+kjGCvw}4XMgcp@5aq)c{+Z2dpY&x8b%?{xEUmcZ)N5)^FQ?eLH--^A82!4Xr3HnZS0z)_<~2>00yRDz{`_dv$aK8yK6KC*2PFmKo8?EZzr=)%+&`7kdF;daR_tV(U|A0cY?I2g6`T2R{41nXgC#4<>9-9lXi!oKD|l-@Y*8NcT1=Ukfq)pN6wyALLVfTeS#IU?Gf&|<`uW^cd8)jmM;Mic775tcNiI;dG%s4`;{(^L6qX#^#*hGnv$~uJ*$ZgSo(ywAR7dOypJl4ZH^ahhq&2$p5plO*kXGibYB1mo3hc{QHz!fXjbI5ZM^(nwDBALn(G(NY7$ht*$e@FvxDyP?U(rcHj8*y9kp*2ql4J|(+L8{hn9E<#FHmC!FUO0iO|w^=>{x%?Zpkdpu>@c@Gsie9eG0l2wXz*Fw7DzxAGMixvv{>V<cW$APa95%uIlWGpV=BgGNM>KxD$rHq>AI+-aSY_ej7A@lm3dI3iLKhs@RP&y9jH=J%HU#vOyxtL;|~!iESTjsnv^Bet%Bs9Om@48-5khe)i6zXn!A71U%C(b#BU|8Hlw3oH%sm7evG8F8aNNw0}w)a5~3xC<DhYo`vU(N<ga$lIt;*^-OWvb$w%(ZIkL`>~?L=|qqpXY)1@3$)t-id;+W&kFpQZYmiw1@ZA5H?2NXZZHTb*h)G6Sob&9A3HPY;$<<|_bnI6W;S%urepJ^7<3{gE`ZA7m3@R|+;j+72^iX_J&TZJxk9tisUT5|DOY^<5r+)xn7?h2-ySl1$>~6k;v!ZJ=rqeo!@Cx7&rn%(q{`CC=XF|Io>4&*vg69dPL9sigar^6U8N*&2^&JQc_xE)Ny#^zv>ULooWKZVzk*{1-3~Qqps?J*5NQJ+z3Hka>XGD|hXk7LYEU2b(+UoGWw@4RAc0^_Q1A4H5CMlhV*3X(@WF9R?TUu&A%gko^3iObX)$#u9$Ns8H0N<SMT#QJQR)Z1Q8&MM)pXR!LdusJ-z@1>NQzl(^gOcuQH+tH?U92aLw=)D%|5YfQPb<d(!c>|vbJRm))Un~Dm*tF0qb54ZM>WS`AB^z>^oU}I{tEd&fn=zq~UlU&UJ+>#<=74ZL39CaGSE>#*Lb%Gc5PSQ!+QE)m2n{hK0mZ2;sDsRb`;3>mX1%z}n8Kn+Pg?=?V3t=UYv`<^V)!P(gq=9=e{RN`9_3^~ONvX;v}!IunYC&<x08aXeSsbxu(O;7@o8HPyhNOR|sH2L?^~^w&kuXwn>gAH>+$lNVpZBWenkYnZogVTavH1q&RkycDINXze|3{peMQNY87Cd;hLtII>2nii$p1TmXL3x7TFyzpyNrk{9LjDbm<d-2@L(wTyBO6!Jvh6haN{63rmu@JLhKkw!Ccy|wxJCBCy2*={_aGhvNwU_t9aKN)*L(Nf>nQv~thpeKw64bl8*i3!nLX>kYGQtw~+*{G)B%RnxmqsIbzkbwxhkGs5x@{o(yD&As~BeTzgL4ac$86mfUlKqnw1vpgt!nMggjw`z2*(8Q)Nu9A4r!r&wF*=;AYuVMbe``iX%;;5R4Dw1#DuW-u7$(~w(|YjG<De_e#gLAndb+a|DoAT8TLbmT$TS);9Wzh^dbc1uC~;NFiQ#1sZ72uN4hGj742upKry@Jl>@mk>Pn1r-WOOH$dJbZGs#Pm(;@DA9C0SxCW=-*SO39SxZusmzm~YqaW3pGFTX4a$OSp!?=}Ew+Qau=e1eHuORBpLb{6GhocZh+dC9B#YJ_h5j-u?i9d}%IHXdOq7ox<<jXjeSErLUlk0iUfRHbP0ln(c^gsZz{e+av!6t~jt{-ePBcorT9Od`&91Lkp*+5$L$P@8e01{s9t!p#t2|?C$Udm(E)7HBGpSpJTtoWe4>KM$L?>mBVn_AmY=3HCTdH-3igY*R@i32&9z9=m>a9E52f}`*S=_6-PTeBZrE04*LDQC(ify6dGE32o@Xy?{FA|nSPWW8IFn9Zp?`)yk9vFQ<>K`hJC)0m=vxdnagtx2mRLWV&qX{xLj>vVc^X_ENo^wJ6l5=)*qV*X3P@MNd*3od<oJ74vE3Q=qiJv$<YVPkzk-4;|DGBl@fpuWnY#X9GM!mzJ^EjADW8UzUD25hm93BmJ^~)vHxL(#{rq~!!Et@DYmE}IBV=$F30g5LC#_vyw|c;BV+FhjLq=gO-~3PV&LZM#Z%o~Dr<YPT(r{`EpWxgN;7c$vV0m`_;s}ZJT@4MVF@uEtd&wjT6i!oNoFLqk>-4@jB_)N8V1%QWzw_o))XH%oD2RLi=njZ+k|FYuBv4=gE)VDdz@Ug2UYNOIaWEG8hh#U_MddyXAWzX3O!bx>N~r`tQABo`VJd-KI^dGAxzTCB)KjKcSA++dg<l74U<(^C-$ZLY`y61-WKUaTEWT>i)iJygZ0jrl{=0j#?t<)2zDs1KpppwG3plvkeQy^p2EkO>z5eAuTPRyltV?^J_mrpSw)UvT0kEgreqPvzO-$;4vb_v{xh@NjiGf3c0;%IU+}&D1mLXouJefvFe*u$C%6P&H2ix9T<$s)dH{KwF|?Bj$lEiwG>4cnR}6q=_@MbcoxlVP6T~>`Ww%{Aw7dyphbb|;tlL|b6(Fy(opIwhQe;XJ|BM?WdpD4c+UW{Xi+dNUYk{#W#`htDd<MkH`gb^07~yX8eHGi9v(p4b(9lbv2cG@pTd?LERqsfdFc*{T%Q4L-^u;0vymR*IowatET;Nsqkz_L^n@1~Ud=IF2_u<_f&vx;}3i(((F|CPCTndNR!5INAU;5mg#w3IICx=n=q0CM_QAp=enrSud3f7@@JNE-!Y*aPddjp&+BbREc5QNR~d1miDIOvb|bu~6RIrUUU{?A_;1J%$EuXWs2^F>&v-gx&YDKm?u#$}~eUjaq5D-Em-F!?ba|F6%VYGSr^jj_r%-E9)ME@SL`Blj1nPmpz@bMNP#=SsNv@Lsp3U@zx6REJ8<cfZX;RcE1kmlYM}?JKa96kavFOb;ol&zm`+`Mw&GjHe+hA_Qb^ojq9;2L906&cvrkk&LiQ$N6YyWUw}>u_7T0r6&in2+9%ym^Uh<>^lUp%@g1}#Ru9OF@%t8>qA&&(#^DaN@9W&^DCHr$_PMf`6G6xat`|vs2}Uu9`70C<`yw_UaY}LK62am_KUjhr$wYxS(h~qkr#t5#Bl<A!#)%HJB&ZIL$T>=i(GsHAcppyEr)?g;A>buSyxE})k0sV8^!cX8rq5Catv~zFE;{b-LE{LsI!+aVA1gx8xe-$kQH0~AOQta@Rk6PtOrwHr!c~45GM7Wmn+7!@JOk<=~$^`xZN^KrNdWqdBwNoiPBuV%J6GyJ$73A5RJ`w4_E0IbS=l1K){QQb7If5e!biO0)UY)Au3VavPDhoZ^OC6r-uM^|05wVdEz(78_-ozkK~t}WVqkca#Y53uHw#VgP_Dp{|2x_hMq69FIYK{hH4sy{OOpz+{;^-+uaih==YBX^hR^*<NSi1rsqxc_OW`FU0$=QdlEE<G}34v<l@l0vNM#Ti^v;z`u4~r_Ga6Ti5<7pBa;EVS*_@*3DQ&?i3Tx$ChEy?9ZB^Nivdox1Lud?o+4m&lS@$GzrW}tTBOjML<WkZ!C6_O|BozGdxuV9HHYYtd|b58oJ1ds%%Bx3a78(T`?52x)sd7iVx+e1#O4>JX~UP$sMCB>%NX1NVZ^b_@+ST4#*iVK;T$a^uYES}<KoB3iIzinSW|?Xl;8G1$krz(b$H~cB}4m#WvH02wB}(exYrA*sO$WYDdFTue4|yZJ)i@i$*V*T{Rse^6PlaD(+VJ%6-?se+hr>}BK2N=qxXW5*xVw>B;bZ1upK2JDDgC}N=$OLUxV~S%2c}D><crg2QHXtMZAOx`$Y@%6-nyY-DG_Hdmo~MfvH@Kk+tK96H_^ynua~#2dAM7xCWDn@X297&vth7jDLrqmzHHR63iyH2&}e6s4s7G^(R7omz%b0;F@lf(1kATR{T(OS#uN_67SG&4_68clxPUyPASY>H!)N9E8abXh||pWwOOKylAE-gcHBU;pjB9~(P{3<wm_2D65y}R)=|(|m(vfO$P!9nflhfr>UDSL09Y^4*~aDfGHxZWzY((Yt<uF5H3N1FUcb{J3n=+ulgh1g6m<-Z={`RhZmyn0p*Ttp!jB^$zrc3~M8ux1mo{XKk^?YB(NL(9LTH@Te6sB+1o&oYfjPCo54sGRxKQ*TbtdGn9Uer}`9RX8u;2Tyy(WciA)SspYYCQoHNSjF_8E-;P))PWmdhhD*D5Wz;lW=O!v+ow<UEY#E}GbQSP;d3b@jUJuvVU+&)@xBR?>g}*}(8NH>jQd2f|QL!_khY%%v_;gips%`Glah;tImORP)`n$hZ%d11pNE-A;TXF6RKGngqCS^kau(0Jd!?0bE6#z}ctt8&xti4Y3+h#jA6odoT8lU<_%Lr2o;hjRamYm|${vX5Sr2K|wtI%@8~WLeLs2ydj{_{o~Lc|8qE|v`Gp|KHeJM(I3Jh{j`&LS8m$-u%p0-BkfK+HCONZ$`ENrwPVR7ZkJfhuEI%HbehjyyldomaCp%b^X&sJH%=jvZ!TKApE`#5H_P8n#8S88uW8~3iA<+~UwQ~)4apM6CNhcPBvdK-7LlN#zJ)n?TB7wEe6QIVav3WVu1LSkT@BkxfPxC?n!E3j3a-!)++Sw3Lgkv&jq+Pn<L`F7k#KV`6LfejU6IZfi;j*d^*b?rMegiQa{<${#}yel&}b%aC{Efm3UWbdxwG&4Ip-H(^DK|@o%U|Wktz?6g6`<Lh`$bghM@~Dp)M?=g4zNb3F%UGbyl(hk}I{vnbmvSli=%T2`o-Juw&Rjn(QK03zYTK#G)np!;-<5su~g3c>4Rv2QvE+F`}pZ@8AHBA}d`xLizPj{~y*FXZdT9CYfXGoZ^iyHjqx8NXE{+_0_T6gus6qm!e9T7m(8a>RPoxKakD_mmRUL10MQoJ~ysjT`XgO!^1+hzD-zADLX486rAIk;S!&r0;2$(Z)7n_8Q%4<6zcT>R7WFH6-rkhhF?|K{XT4yCDuf?5K2L=>qB!r-AF9DU176!=)Y-2DdeA}T-HP?f*zd2@JFKz^ZBOSE@`+}XTfpMD^-9y3dRLqiV`0z<vL?hdw#qnc7}?{L}X4*=sg80>5`eCt_{oalT+_>PjrLVw>NFFw4O~adfI@020ncF_IQ8so_5kdB5J8syIE1lD3VascmhWk*Z+`#3ve~ZPpc-Pkc%Q!AebeUbKI~6^QRF~R8H_zvu2uVM~S8^BLTl|jkSluPgRHv=WejoR3(mmX_7BM9<@g$fkY1>=yuq(Rr$3>;m6H>G_ss@qnO1r;q36N{ne5U$$)s`FK8Mp2QCRgz}bW+4_8U`4umfZ<gD$BNf^F6#q`!Z<!|%Abdw50%@HDTNW;e|l_sJ*%zqqx^Uu^5VkSjUSO2Y`VAS~?JIKLGr>9TMH<Nc0C&zvM2#{4fsx+#33NeQOUBy`>Z^u7XJsz|=#oUDA34?+0MKG2C%oAhxB}c8?kGWkt4$#=Uca+IF+n;Z#p7fVF(nStCN8kPwthmyodst3_PYla1Qub1SUU8jVg!&Xp-!H-lHVcT&H``<Lpfe|?7#<r~$x0iwo+gWxGNLx_5{li&`Vzyurwl$;+YuLxc&DoM5leG?qG<xQu}4Js1;`*5b)#sK%ZVq#|3SC>D;TW1*Hg;#GpW$)1PL?U`<nmZmj-AOW<DiX!ou3^>(!<4E}fld?mmkzcjpLKEqN2*|DUh$7r4a9<_`J-8=<1E6t06t_8PA!eOU?aA|9jt(J(+HbD)7{t`CIFgH}@<JI^(ZjT{Is)tJO;=&WOIp@B`2r|q^w3eftv#G`VD8$hL>W*TJ)ClioHS$Q``(L+v81usNC2=Y$y2uY-dK0z%67@b7)`@P*sQl2Q|7TH5)Y=eBTpADcP<U(qT<RL$xR{H0+73Nyi5&ixz)kS=p0hDF(f%wsirY}CxEUvNEJPi8HN7e_kK#R+vH4hyeofH4<<+l;t^o=NwqD9-2Yy^9dkF1G89*(G1x&NE7xUs^h%^wPEhO}`QwI#roH>vB^@hLNTkQQ-*j8~7XUE*_wxYFOX`Q8-%?PiKsMi&a@VI_)$)x)O~xMr9>3st0t?TK|j4d@07c^00tOR$J=m2>lq*;I#8fO`I`AUz{#=1VxIT8>is;8lq(2#lZ3G={Fm6b4<N(zit2^-Cc@wWn5#F7^@o5Q`+wVuJe1t7W@_CPx)o*-Kap`vBYmIiM@Nn{?p<uz+^q{X5I)<>~fYHdE-$|5^YNGo2A7El-Rb#Ox*OFP1+w4Y*A0mpnK%kPf^ee#0<<*5SY;FT1jjb7g->+jpPZcs#kmyMIpI8BMHwDc*va+X{EjS9WSOOZzWUs)fqI1ml91J1^<fy-OOBU|h3)KRG9jd|w9~l-Q#`jcUoWL1J6WWHE@XK)3tw75T$8ArK40R9W%7bi`Uft@k<CV}QEN5!GE6;1B~{Zb28(`oR$Wk{(z+3)7#aH6tJL2{a(S&%G9W45C=29f(%8FljTLw{_kv3w~wj-J0}@6x_!7;En#%?0cA_2-|2$EspP|mwL|@rJx(SW{%Kz#>B219ftsEqirX=DtWF0uuy~PT?~mERV&IW94@Tj6yzt0P;pPocT_X}YPXVu-fX$u*Z}+n(UTw>|D_J107;tv95?6|f)Y2V7`HvuZkvWgzv*}o3-yLWkLOqgcn~PJJyC7dwD`(_*@>#ctV@o!&vRA<+Esba$h%tp&uX^#fS$h-3Q+<KIgys&&{Z_#J;OQiga&k2f`s{1%<57>mu;Oaf&H;nqi*6mjndC)R4K;{(IoE>g^4-OAG(8jh=XsFSW7M$_q!6Uo|uP=?e&SS(hxj6K&uhccMu%wlN5l07zoRq-OZ1*=IdPii%gFlmb%-zlwcv%mz8>Md?F)5>iz(#DcGY|1mvKxE<47~-p)tld&hXnXz_`_;+@a(<NJBW4n7Pj7xiUa?cfXbqKP=d9I)2`Eo5&MYTp47t%m$XP8%rcf3F($ESP2tMCd(~G56Z;VL}+hynv~f5<!~u(X<40#V~`BzP{B%)4$R?(f;s+OHGH1BEvnTN+j{@tJu;e2#@beQ(b1HRGE@N7@D5i8D${AZOhcT_7lU@#Upm!6DWp|n*Zm8g7Hv!)|gis5f>2AtCy-LaYCYRw)z>M#CUs0f7osF4}2-({d{yKE5O|i?M<}%dG{3$!WJG=$Isun;dXz)D^S42P~~}2$4K~<c#`mCM?}OZ)8&5#CLkZ$B*QzzJo(GZ##U~nLiG$Okx>$cE&ez92SSO|40}}?Pr#Kl_FMsxxjlanH}&tPsWHt=@APo38bH`#CD-0WLofQwp`f6~QF-(K>)kR>A05oeo6z6@Br7kcFSLQz+Y!>jKXoHT*n2o78k`dM>PlPrfeYw3SEEgIAWyALIOM@9b;ihu%y0WV?N)47s3St3>hUG+GZ#*y8eO}L0z(|b_-dcFbJLM*u{Y=2$z*)PL3oKedkix?Q3BPwp4yul`5oO5c2T&{5A<zOO;v$X<=cpHXj~T491>kI_CQ$}WofTVkoAa}b{n|3KSrCngfMawdYPMQ`eNLB-m|A&u~mI>smKkN0)MZ7+vPnW!_B9bWBfNQ(I3`zsQvokfKot(cpwN68ihvczj)YtpH|8}lqMT>Mmm$BF{DXhMIJz{FLgCaAcEupv6&2L@Rj<TJ{jpBiNRU^`D#B^B3B7f%@@?ZpMjM$yJ<-?denh?P-!6)(eK+Cm%voS_E2Ey-yC4Ag~3N7h3EBM!X6eVK$w=c_P~C*6bAR3#vkn62*gRiV7u}m{^HY)_~TgM9|fpkmf$EI#B}Yv+j0z5r};jT;+R*WUnxiWtC9aKo}+?Hr4s5gnX4-8B0OF@tS(%CDEy{kFj@P9kCKUrRo)>mh`EVMflJ%#EGDlkK<jAQo3aNw<Gt6o9X?azAav#>@qRuI-M7X-RMDg_jEuW4e7#jtXV;JQn9uyC{E-BPM`0a07^=Z_lZ(0)6GbhAYBGIGJNbzQD>dZr&pDftg&=|4jSGxTu=^AsPR;(~CbGUVbbO>r$_IL8xuiXo#)3I{%shA`c!v8i6+?0(a`})-KK_za0t6zDV$C5@Qk-Afs{Af45F!{ndgVdQHO&Qab~8CaiAjQTF4Jh-DWaP3;P;}CXK>K+nlPRT=n2Hku<CYbF>Fs@%b+$L`|uKL<*kr+-GkQi9o^7C3U^bZ6kXP|ws$BrabUQTAaH;b>&R82ad&wK&S{~taX;|8vP|+hS6>xW(6i4uA)Fn;M2o<_u3&>aw`Mgm9)bDRHPtd-&<1R>sT9UK%b5J!zzguTbVz;&S#XXRk|iGk8_bO2VgV^wi4i|}91B%2w#rk8Wy9=Svu6%0!-o4u607K)r{+kz!pij2hPRfCo>_>EP)8T9UINzfX^+=(s1=$3`31D9%z@w7BI_M?p+R1+(GgtQfy!!fU%eL5)`|bQSC=k#!|{B&!KmQD0Wo|CAnplYJ1+%X(%XGZq&c%UBg2cpE=TJugqj8?#Ir}5$YjgA4@GjY+?dcLxc~u#Jk3H=gVV(TGimjq7&$ebpJzsa1fh3U$o4lc`~k<-D_8anz$V|7Tp@x*+07M>yf~ECWBR2flVJpqHawu-u8M*<E{rFnjNYI|kEFr~2#(9!fcBwrpR{Cj*4>S%F&6G+06Q>vrS4>5BvD;g(M6_TXmcJ4XBsD{G%VC+KM{M7pKo@iK=k;UhzlTyQWc@UvjU>E9yfAe<LBDb5^?#zC}FC{qLU?XXq@uCKJ|P6n^8wh^nDzdQ|pM2L=3~cQ4CZLxdB5=I)$)y0|Y%9@t8K`@{lRSz7jTD+(Asa^P{N$bsUX*T&Yg)O+xR>8$leE8lxv033!BIQ1-OLGqPe%V)^b3me^?EG@Cf)y#e*;0{3Yih#+CsvCHBk<34M!?F=PFH*neB8glI7^N41*S8Einq8=)f+p%b>cCXDZ6s+*a%tZ&%FHq2u8l;CjT)T^}!U3=i9nqv?o)v9uY|dfdpo7KSZGzDnubd-AILi|!ppC|i>UidUxtz(7l^r!a3R=`c`x$N#!5Sy}CiG%sBDjT{2)F1)9!vTQAq1nAg;G4GmH0i}%(5{MxDjUnLNns`ng$Q=@DP}x0d>-Mx2~(rl{XJYf)&(t$ys8|qtj)^A4`#vl7Hb&bungIA3W$3NU#9>7{d%718^KN*Wf^4V7NPZywgG8mC%Up=Y0R+HxrKM5IHKv{73>pj`BCxH}0#;2`e952xc(2Be7@RGCe{-yJnXb`qik&);x}Km%|Msd-h^VW2v=#V%x1yU+U0ZB?SrYo#}H0r!?QxX?X!ETNp7%&v{q@D*+X6@n6MYCIu7$gt0(*`VwBR-hNQJ&(2cHhqi~!+boSpbyIixwQxwXM`6P)*inV#JkPB=5U&|PM6IDyO4p+`APA(2K7YP<{fsf`@%`Lb#HokBv8IzaR!IuJF)U@z%%0=S^Zt3fq>zlE{%zsDgk%+Txz;N(v%qJd2zPXX&*s?Vhaa7qW0LKwRd%M(*=RZf8hd;|T*9+tPkdC{YpA-UWRyQcXtD7hlm5vhfDC%r&zaD(5(_cG_5}%qTTX+Ry7903`-X$&$sC1`n;=&J;Q?@jGVCcK55!d+;E5~AszMsZr8jao82yVBJE6&S{L8O-tPHkWlG=({NUA%*m2RaiqkTf+20+pnICb{9?97Jx0mS-?eA=XZTDTxLqemcNbPl}5K&i8R>l99Cx)13c;cVJ_kP9G$)uZDnQdH#UHa}rERcj}NtwKIPls7y{F%^O$2FV`<&l9MvGAd<}S?4M8m2oxdr*wqnC~ikb%EHTG1J6TI8}aoD=&|-tRGc*)0@6D&RmBjDZ#v2+lMdX_RDPv_F$Q>=D_Gs3S+$a5p?V!AONEH?q=WCJ1T@Be0PB63<X-$w(7JzX%0Wm+=26D>4@tg|aC#96)W$<(=Kb~}Za<u#U|F#g8i(xdusmSHj76gE)AJPp!L<cGn$q#~N0V;Y8O@Pad#)Cl;9hYMXI$ysV$ooryDaj0CypKfHrn6rsGDmDu*8f`ZXtwafZHk{W23G`V^cb4ToJFaGs6PnU>FFD--=3QEZ2-$C5YXvIVLi<l`tf9_X-KuC1RVz>Pa6{DBK1&65JeA^`8b|is_CAw97&~<F&j23a<1-Fe>v-tYi>gUo3nbzb{qEB8qieHO3k^LqWJnlpA^~HmUsPVfT4Ha^qh~BST_MT{wcD3x5gc-OXxvU{l@vk;@D3R?qIBdg>#BnjuAAULavqCC6uB49{k4_{uqrYvwb#LcemUa#{q-q#>?kEcMX9HCiiXB3s*Ki0bXPWLY&RdV8=0w6;I9zaN{5aRJ^_Zo$^L9d!r(H~w*n$46%1Vf^ZYVda+~GlR90nrfAD;&PG2iZtPwi_V5XsgU9&NQ2worEV2P&KyU3^X4(K28x~EScwa|=E?uk_8y1r1is4Uz@M<$(m8xY$#@k+hVfHmkT8HDGIk6DS@RfH8$aU5gQ_MmSkTPTrejv_P;7s0Li_m@Q}3h=tJ^fLtM&|9f;rxM@t_<?r~`ubFhvhEGwl0>%@iJKylRSA?{E$_7^vF`ur$Fo&}%phf`a6LV;h`ud{{*($GMlA<~JeQjnZqSe1nAY+E5ehFY2YrU^)T<rV}{}%wF`;cF^!_fz{>l0-@ajnh=izfLd@m)Lwh(dqhVXxf6>Mur)x-z_{#<_@VrRTkSt|{xoG1B^&HS&$kIZh)9cPA_3j8iqimXJpbfu0o21D(NBIY*fEuH;e&x_i}f8j=4&<xlFs7zo7|4CU7ZaqYRa*d{oz9JS|XM6N<{L8IO;PdDe4Ad?(7fst>GgYo=ELap62AC3$Se?!(87G><&dCg)2dNzKZ=SGO<>zJ~4{aKBSs){scI2*?;tPhGNQCi!Sjz4OMt+1~in|IHp!AZ?1w<@uE@);cL}}CFcep4Y)2nMa3*$QxTlm`IO{%WaI!_s{r-n-<AyA=>$!<jOfVdxtS+Q*%ESu0DkL<Et9o&tX3Fbxw*1V5asa1KEs)c{V2MutKCX9e{xYV@k@1^TwH@abxPIT;S2qcK%WbS`>8SZ9HhwYgxQ?9fGw^<A*{w;8OvT_TaikUQv9bO#Or;(&N~T}_5#GE$Wa~+@l8$O-!t#c2_XUgV5O~6d(az|4#Or^w5`V`yr;1RcY#;Oe)Qucb2x63qGKTMq8QwWWWNcVfsm;ui>fF@YEhR=0aaYg5LKc@<&X;uIpZk_bqA~|)gj)h6P1mI!>oRw8B1iL%0gO2fE#Z!@L(n@7_C<*#e`E$Q^Ch@5}A5%iV%%Kk3a`c8+u}PoEL}Z4OVAbM1#EB@qWVD0lc@OWfIB^-=ah`nZyPDYh)5C!dCdOm9x`Oe-E~qf?80vQUoZBCL5eGo}h*f2-<m@VSqu*=%-*aQ&GHgv|#xxE4B|D<uhU>PA<Nl(ommRg7zGPE>{&CXjK-&{anhs@gGq%-e|6h2GIfGCY&2gieXV6$7;)b_ctk-Lcn8u?*z(#I_tkc=Tbm!(owfjJ&hGm`Nmq{Mw+c8U34?)D(a9{l3qDd>(urdATU?G!W1r)lV^Jil6hD|F##fhlDpUF25bPLbMeG9lmIacJ1d}j7;4ExO6NjuDJ@y_fR#XC4J-D{t3l@tlq8ygO+)gZVGoCe@crzn7&@9JvpGiwxT&4W?dc!cw3ts3L*cG1m7h}c#}ZLTH9_H)9pAKtazPnSvWCbbpweUw*W?T<)1PhAfT@4V@aGpN7eWxyv*vJh8ZwBK<_|1OS))#f6?$nvbKr+kLzkIAT*)!g=*zQ8<8)F!x_nafBe-(qQ5HWhs>6LuS>X;<7EWvm6C{|0r?^E<;#ueRn%w9(LJ8JFvF)sHm2GbbLE#>QKXn`K0DgRi>!D&l4^inLF<Iwp0E&*6b6yOGIQb}f5ey)utojT+GVb2F^5sW}N2u_bU!iDM9P!okwL2O5!m<-wEcf=YpX!rhXRHo%e{gM@CsElrqy906TtQt(hlLqc18u^da7Zy2y8OX}LD!U@LYNnfkybPD`0o^iP%f9b=3!>Pi@zvx*i-msn1?w^%JL6G6V0AF<>P`zUjo^>suA>pg;TB#Da=yZ3zElxB~T4WMJEwv=H$r+FZ>+1az6w(nf@HOKJhu|H$DfHtVkd>2!)sJeGV=rF@kjBJu3$3AR7WI=Xegb>k~~lB{X2J;R}iVY?fMcOBka$M);DeSgfD}5UkYqm4VFmJ|!a3!QVfASO;!GgF0jW(JB3#n~IfY8elzBNFK(ch<;|l$+Q2dFuH!8`y@n<fyk@f7i3iNS>?C6yk07{Ofpcx$k1?#(59xHW6w_x)&a99xXxM|Qo=n_V~W%MiIsigwwnj|gGGXL4d@r6;bHl<kH&x+X*1Hozk?MUb_dG5s})=2?1;20Y;5q%$4TZ1pl3ybU<KMQ;mky}uz4W)MC8PXoDO4y%nH>_uoaL5@BeUdat@buK+_)BxjG)zX-iiNXzY}q_VJqYHR{<c5BaF>3ufSTQ*<$&mg`G}gkoQ2vPVFk43-yve4dn5%6qw6&GZz}R~(2VROz(`Crp36+cjK~Ey;H_!)<UH-Flk<uSgOdD2pE{0G=G8BKI4GkO7H0*f0nZx_?a1_#iQA{irJ!vUa-VN|Jqkr;BI^fn9g*GQ$XP_l>kAaHkrH)p%d4%6x$mm0uw;uY32ijm~zM4kOU;Bapgvr72XvB<R-AR}m6QB!>8Y=RNH6Zy~@%SBM>@9doG8BuZA?*#|HMUO=o{<nlnzyW<i$%SV?xmL+*~H-~Fk1nGfe#?onW!Vr!)n>~oK)2GIeSvYgLQ_D3F@pCC0{_RvE<+=;Ndk)tQJL?iFodlDL0-m8IH|uK;0IFM1i*EmD#@*QYJqdX!!$dA)CeP|7+P)COPl5Eiq=geG*@(Y<HiM`ueI&-m#&(ZGB<j{PSv`ZcnQW!i?DmYv?JV#7R~eYjL*dpe`P#O>#75p6RbC*@M+=s&%F}^R=VRSzY#+Fc)ZKKkU1w^~&QJj<cgw8;YB1LvC??vdk0#niaa7Xk$441)SJVsjDCQx>rOeOZ?s}$}DWCC>4u9a}=OiSkN@)+WlAWRTdm%gPUsC;Fej8-*|EedRT_FfrHBiQ&vAmIK%T_DMJ}F6@8VsIXUBKWZ^=(|_YzT=<_-(H%en?kS18Na*9Lcf6piu*8dOnKRccQ<O#A)GR<)KuL3a|ZC0Z(BZoRj@d0J+mK!4vQj>frGjN0t;vYXHVkn7$hrt1P5S%U47m2>Mt<xvk%uG}+aBZjUu%=~_QXpRfny*GSSgsGz(D158=$)b;okU^^qwWgg@lnTZ5ImOqV0@}5g(QD~Z>JHTHAW?^uH(RtVWzxtcQ)eM+WJX7;2TbkMjQs_k2mdNFh4JUy;rR!0Kc_s<FkO9FQIAT4YLr;9Yt_<-_Q0W%Mu0pmP=;(hfA32u<0*W5g{|d!x;kyriY2fHQ+IzF}UZ9hM?k!)qGfu{!1!&=X<BEhA^;jMj`G-8eSu4SaA(7D^bn>VK8_(<*zE(EFNygw(N!-lQyw^!Zt9e<14GkEhgelzVO;prQrMH4ZDGe0Y2Q*N)$0jQa01i(u3GJWM7i)?W(DAQfX~3sDb6jOSB%xv{w>|VT6-1r6?YAR%|BC%a{BX`L?L@OR$B&v0vwg$Esr~FHq*0c1)KdJE|GRu<J>9UT;m%JjOL24{hBRotBX*+${oT0HVfMe&{7?OnbXd+`UU~c~VX&Hy$HN`%XUqlwFpRIIdcu1>D)G-ue2CXI0j!>xwnF%TK1J|kZ0UbpDZqy&>xvnMtMVZsK!s6<Be~jvfbh3(i|ed6`X2>{BB-b>A$kMFt?1s++eYdOBD~w}$Q95<usFIbcZKo=oqm<I1J&o&4vXkIah9Ee(C-hi%b-0_9@$Pxee%eypVQR0t;hd3^bYk$J%sug#{>>1{LuY&v(fK{7<@Vml0elH_1mCsE4Mo3gAz~#PDeG29+H1oD0V(LEkY)39AhxFOnMEnh`kjS*$U*vg2az`>=g`i(UV7iBh9}})}w@fGcGO1b5#w=9CYmGs2b-afq@VSGYWjB#U8NI0DjFG=d-hwZd0lY1pOqc>0sIVLP3!+IEP>Z)yyg&&Okmi-rxuC^!$>l2YfJ-%#xE`y{%dQKuSks-H9HGDCL`g%N{K-frgf2$Q&_|lq9)pywO``bxwwLg#1%G@9yEk8x-bkn4vwfRq#o2+N<~0ozKWMTrb=vPHaO<wrDA2MZ3*@p&SL39~b+(sco{(%>;{K6NkCXp01p62wQ?T_|C&0yR7z+LBxFIaOoa#3A`9PBVe@3RG}<8J`e217F%BYC9+NjS~w}ofM1BEjvjXbKL8D^ywOS@?A`lQ?1Host=Il%bukiK@t|V7{<s8hWz>gfLO|q+<qASz9cj>X(j%M$E!T9+g0rGlrK^rwksZq_{MwR6im69KeeX1hfg*l11+daT{NP@&4Pa%gKtD>Zm{jyc(1y;g^@i<&hbTT@RY{xM9tsRpHj*dNKjvwm-;@)>a>*si1!HBk3l*ysYo3;-7n2s$=gcWphYsFHY&118lJTVw9QqGQ8{YdU>mXbt=LWz12nK<v^wjg#iAvh=BzF%9<R?l00wJEM4xZ5Ydjt=gNC%L}0s0X??|Xf^Jip&b37JGxqY&p*88%3ny6Y5ypTCnE0mSgCjOJ~q6rg`3AL9R}cK{gq4F_4H4B`|1Qh5r_ACx~`jWtB1djgfX5!lTSIl{imX`-H-ElJi$<)uKgjAY}PlT|#db0cMcKbX&Nxq4t0DmGO}MyuB_VRuIug{N!tilIXnT|3LYtVCMXQhX|CGUe`@iGVB#MuOXMtVeu4U=$dn6d<FR&a{!<My-xF>az%NZ1VIrP<;5<#k8xyt6`ocVC_Y)B2TGN;`B2i3XYdFxvxh>9?1}9%?{hUZi~9=p@mH1yt8;I)!IND0?0jiE0+I+X)FGppS&X5;?Wy3Fl&`g+LZlv4ea@_lv0@kg`p)ZRJU7j=c_Q7)YON5_Y|e@Jr+;@vU^P6G^B{Oe5_%S1z<6s|N9Sv>E1&MAB=`Ie<1Z$A$Z9xs_58ftMtMF)d5C*pc~!c8r(rS@1k--XtT55D#2dqpf(Qv!k9UrI{`Bpwl<Wr_@0Ba;8s9;T07>K4*okVgA=_<uux+g^tTs+4Zd%%C6#Q^%TAS`wKmz{HQ?p$(a{lP61SgPFLt~m$f)S&!nOP>Mhqz0$|dUu5!Q)U$26W#hC^Vur1hb>r1l#bY$d&Dty`mh)JvBXE9EXJV)K$_jd_1gFDYxKc^mgWl(qWJ=@&IoY68M!l4SuoCzc>62qUIUL<V0Hs+$)yx>KqAML?>&_yg^O=*t-Vqy#Hf!1+Un?m}QI%Q@}xptghJsNBKYcz{}A6L(NF3Z5)Tw5!5slRU#zrNKjHYJ=plmWABdiOgTZKMyP@pLo&;9~X&qHDaM}`49R04Ka`5sa!lmovVlPcABLZ?v`H%ByFlH+)>DtscD`|<%L|8uuh*kDB;>M)LWJPs^tyl{QzP*p}@AT6AC(m{VOLu;7S=WC$(LxWpmZ4%vxbewx6jt4%H!|EaO1vvB^@ch-{k=w+Uq-vbAWPI2&xa5?n!T*bg|xQtS_VPrrbyLt?ZYxyLw9#Dc5vPRa>0q<(Rz3<cnco5h0@SfLj|W@*^|bJkiYaRMtO)q0GZaGiB~!Th~vo6;Q{fp0pd)}7u-Ngy350j*S`KLRPK*TZaXgHD?<5aCj{e~WAwGOpr#cyt#Z!^eSf*=iHdL%mRzNyX@@!q<pj_yxw%?=hI{=WmM(i<#p(1D<R?Q=G2oJ`J=Tqr^|AC{e+2p$b!%1oJCeTWPK}WAwqFy7$gJBogY<p7vnJ4+-DqV3%`l`fF5LCOSd_K=quR6MLZSLNnjItpF(0z$Gy0LZw%JSD6ENcx?>5FgrMwLt$iv2dWNBiYiusWy0YAYFBqiI@DSLYEx-DshD=(+<98%L%mR5p+&U^7`)-A)H;P_gV71M^uN@0_|`cP4=abkWkc`<Y?Mpv;SOxnwQt4vl&yb4uPgEHeaPAZ)VPOo&b&|2>>9L(CdKvv%q(pcB;Y{tLR_;7`al@P&0+nlDPJD*07~I$Fd=9FJ|+~8XPZ6i&`sz?Fj^QE07XFj5JM>RPN-<~Wu-OF@_UkVKRN+$J1XpwGB!r-fhpZ=Uwz#8107+x6Fx=EKz*tke8R&W@Y=n^*f{!lWrmFX@WEmB+qK>2dh2u(zF>Z2zI}k7ao*3IWZlAR!g+p&3`0=Z;iNQ(t<$9itPeUA%-F=)9HY}`8Bd?W{V$$s?w~R5iH5=Bteqqo5r!?c#AK|Kb~1u)ZWn<M-L#I1D}x0qle_e%tiTgVC>gWb*c9_1P{<xi@l~E4STzwmy|-8{$%jgdD=5S^#{^T}lropVQVPK48<>4zznjxWJQ-C7j>lu+;zAH4T)Xa1An1&oLc3?XY)PoI*$s+Odv5AowK1Lj(F$-WXUTxb3ih{&nh_L^U07Id5u@B)fw6{Y3~Q4D<^%hILp`%^+9q3f2PDQrXISh?+;(bo6Zf-CnFvsSaX>G<D}@^}!sqpMd$4hAjGf(w_{eJi3@Jbg)g`wJjn}eCMul!`|7&xL#JS~`)q!i&wi2@Gj?7^kjRs5Q0qVT-7V_RrI8OK)_A2M-F!s0HYj}U4&@=O7?d<7GczdS3eq_Zxkz8d_5%*d2_84;q7U=D~*JwUeouv>Hp-1Ved4tW^82WCB<Sw`wD2dzYtePx{<(Gj3a^xPha;4JRkX4YFK)erGW$Q4(YAgWS#+WY8XWZztJ%9d3y0GHpFItg>ay5BY)k^Wb>V+@jcQ20_Zqgw`!UxT?lWEYBE?G7alKN9kFs`cCT6!W1K+p8N<3$76teh}26fxQvLPb)KG;-GVyqW(LHv)^a77a-XT?>Cy1Od|9`M{W5h^>kzdHCyx17-xlqAtDyROhuL1ON*ae#D0vhG^vxn-c&(dvDu%Mxp6#I4m)diahwyq+{9o=ZQIY0{T#J)EF?}^va>EQ5q&YQ7NYdGWC2qKX%XgFctVbOAT{UuzyI*cwCa1m8U0GeaN@L&grqHbujV6P}$5_Ip2n1OnqXwT!D;6Ara^4DYk^hR%xw8V0}Xq0VJ+)utN6dArt;dq|5jFsP<IJP5+O_2cEL@B%ws+enkow#!dZ7;e8CqV(3*+6i%X#cFf=e5#<K~nNMUNVp`lS$c+W3>Wd(7Au%2sAy`)MOALjK%vC3@sl&F2Y#bOQdo`rm2}S_n<9{iMB-0#WraXmv8UpS2;BtaoJE{_F=+ejRn~G$;B0raroxOOcj+#qn$Qq!te)faq2sba?L(?{0Ukve+-85&`0Q_ax1A4Cqu(-E<4~REO_gxec@o-9qYg2guYM5VULVw{f0r7Pc^;1|SfG_D#a`=Pl-w7XOGc*`Z5V&-hIjHAAS_)MvnNSA${&n_2^L;T(77#-9>ELP*yi<20-e<*xR|S;1RHna&o(+bK?FQo<R(b7h7Z{N^)?g+R(BM*?fiCYD3bev@W#Mq9#Yl7xln1rZ__}jMc|+Q=Y4c6rjwBLog)-<=ZuW;qrwqYay`H5vGiUZxh+~KHIFm<#1WxNh^2fvu$7KaaBYJWfJjqjZ*{97&k*x8o!Q->K9^l9^*V}m7dUq~1kOT#k@X8PD5x-Q3hO1W5y}|B@2JIzPa0<{rO1jB1O1mxw^sA?YM<8UF*3bDXvdfkW$yspZ%+W^~<3dZh-{dRoIkx4&{I<869W_)UNock|_*D;FvJZ>vT~n1{trSg1nK~88{Yb>ev0YIF<=ZK3^^=j6d_&rHAkr0O_(%=Kv81jV`9n)3>&1aQNpNn@b96a7Fv{mO4V~E(Id~+KC0%(o`_f<JR`}F$P!Xs%PLhh&k&+S0_37tmo3^i6ox2U>RWG}dH9&O?4rb#{uSTQ3UoS$(lL?JDByRW{NrshW2;h$|^@IA5L^#8eNoGX{IF}hb-aLbv%ok}I2TEIyHM_pD0_3$&yB-8z-CVGXES|-*GX$U+1#mZ%jZ`DoeZJ9ALy=rC_8S1OJGLUr&!*i8Q({&a>AJQHZx4K!%rwa4?T<uofSeW%-(Xzl%I}I}7is`XP+a~&2&#0Dc8SdbwQV~qM(Av(0q+Qf3Fq-t!shi5PQ7u$EWjK;L2g2&20}onzdQKfm9c+pyX#Y(^42X!hQI7N13<iI1wE3Xe(H}=%JaNJ?}jk#H`kPz*~NciPd%w%#Zw6~p&W4!;sh4APiX;XmuqI(5f5N2*3R-59Eu9p@R06wmvI71u`*&1+mSr|Jo~Bz56|Z`N$%XS?5uyDerFyvyk-NvShxmC|Aqgo8AdbS5S_n&!kCL9%A;MqpHDI-voX3S1Y+P`P?9pqn1dQF?%ePn4TSmveS+T!W*+O0fm9hF>9j$4p~m+h$L9a76RuzU>9v???~n?Uk^&aW%HuE`2$5xc{b)4kr(&p7@WNqy8K+m(lMK|sdVlHSj3|%FtG{Fzk8Y5s)&}k{DCxno<$)q4hH0@r$S#PGU$!AbxLzSzIrwWWp(p(x@4_um@UR`y2OII|uwWIb;c`yZNl0YXp&4w#V>v#rFc+N#kE9uBV3tANU&BG2VCBqPWd()hk5F-A#|^hx|BZXilnwYT5~X?FU)@N!3J6e_?2-+W+xxHT3P9>*_vaux>3iChzsT^|@Tk4?{ISW{yy|Ec{kA3-BCV3t6j%}!_5qe7am~vHF#T985?m-JI&D`V!aaD_rY2s0<iYE>B`lQ0mdz#8cI%S%eZUA_50*SUalYnbYxa|LJ!~?UMn0(52pu<^*K&pQRBdBYHj&1=isau`xVkr3nWq6tAI!S9_0okC?uN1QdpE2d3x`f=*7zCJnh1TNZ$`-nnMsr^Aq#=1mdo-xz8{=66=WI|j}sP_K5Vx_t?rFIu?}roAX3(*{84Bc{XFY)g8`&!g&H83EMdmn4^fV4g?N6+!U%SFn8IlAUwy;oX3)o09PCLI+IYPXRe%42OE0w5fqF8xC|_(L)rrKVb~*fSFPmHe5h;HmEVipl))zglD$LK?DuSE864@0B_=2e&ckI9pZdYrY@FH5v1ai=^EJAA_%!K_gC{lyMz;pWy@`T;e1&Li-GZr6hWEs4>K*xFg2;G|wN{;q7@Z2G`AB%y03?<0+6Aq!5m9aIesU@c?N@{~n61_sJ@xb!`T7O;$z}dL|iH)I-m|c>&idh8(HhT(y0FbKR;5e*NIq`Q9N5=VnK$PfvEs;w3V)F`~$-o5eA5>aOQ!M2gm=1&r|0+S>$~QQ956NKp1~eb=<h|;=J4D;YBsbkvh6^kOEBVH7Jld)W)-y^S(QbWk333a3y#uSrX4~W>LsF5x?fKU(K}>>kRW^LBA8j1=zB6I2H-1u0Kp=p;XV8Pg^L|H4smQ>vK}4ID_iU<k2%!X1%mAYp@a@TPO6P(1c+zU15l?bhFsq*=QT1Y!O)6)jP$b5jsZXkA|K}zy9n8=kZCg^d_9hozXgOYc&4kZMh;c6`<i@qFmMjBSK&WYvp_-?Rw9pM^`<k@NJLANZn#HxTwM(8%ypVL+*PKy=qPYI71q}e^f2=!)pzx<q6Ty4NeiSIdEvKp&3!|kc<@cLcfo<&6Z|ulp3bj9p-zkvpA(x&pR3UEG&@Y3`z~o$m^(&aVIDCGO)lZxtHlZn)8WvSpb-Ub)><hfALcdKJ+t}~M`=oB;g0WDI59ezE=Np?y(CzDYIv*X#f20d)uG|HQz<EK)jc9MvI!Hlg*3#g$djb<Ksfph(OYBr|(K-!cY&HcjK};fFTVD(WU}&a#@9>O7+rQv6w~MWxloW_j$C7O)Mq6qVM}QcH!LkK3OqxjVeaytE1~l?lNECpn0C#68{v$D#svmf*G3y(@O{Jwlr=hoKhbrQ;40J;vB|!NAiB3FGX|RCT)6L5|scSezfFd~77-wKy6N90UU$ek}e}6AaXu1qOjx|FQL*Ussnxm0=O)=;+F|5RhwB{c;()W6NGHWp}m!u#(yEi-P6O853zXacrj``mg11J3D)}!Se5z=xqJ(yi-tI|^{z%xD^|1H<C7kxGM0JiN4Yx%77NXu9cxpqMB8H2J=MT^WFp(jdOKJ4k$@KIv`f6Aez^d1fQXBt{wSdIukB(@HRRlWrk)A4%ws@))G;%D8f7|T=r$=|}>mI^%NQ&}AR89)UL*9-#-?GI$JSvkyR>Lm0=UYz&OVsV>)KAP}YMGaSJ!24iGd%|wq8@(|Yer1#<C)s%453zy@$vKEk^)!^C0m`Oz6%6aYRENt0hUay#-lCI|&LzETUmFfBhVL}Sl))|lh!Z3awKA%Tcu95ROttZ5V!ajE1(N1=eSEdAjjg2Q2&`F$EV3Ma;dxdE_uBdhMf5D_n5Mms&N}=s*f52+i69SpP+Kq)k#9YSMH_R=?rvM<=1wnf?l;2B5H9f7WDUjLjk$O4ZLI*+0Up7iWWv<OS_yQ-<(6-&SYVg3ykym&TCpX;_M6cS<KZw>ligg0ugKMbwpRD)3;_5*&xvBpqFuK37Qrtr)Y=rJ#>QDoi<J&@(5Fm~Hg8kEd^GYV5y{|U3swn0=l}VwwaoNyt-fL2y|!s}agmoa?It8?{%R3Ssx&4Lt<tA5gN_F(s{e5Rch6>Bu+#)P%-ZKuHpT)i)v{rO+GG!j1Qq__JB>av;H*mtVr`sRnBUEGjm^33Z9Gs|a90a{{@m}*yHIox0|mm4<-Pc*t50Q{oi4?CaH+t7HjmOas2$<mZh9erUy*L^DSIuyP%IoJ*I9L273hXV&?tQ%GMQnTJ#`>6AZXvs^0Zx^<%`dG8>MQt0ufCA>S+b~22$;(cF`#&U4UWyn~V1>r(Z%8CWyrASjYVi&4DJ&&lC=Ps3sJ}6iHO{oH495hjep+W+K6sD`PAu<GO&%cO}fQMbi>wFfI~YM*+B*uox>ku$-&m>~QY~gMX(tWt)=+_}YA)cs*VWLiDBcw7)f`?iS3MT9KgX5X1b=#2E4C8pA-#0|mB|+z3n3r+-Ah7hn)XPba^?@`S4#w_7qI`2c|gB0)6(*G-G&^$@-7M(``P@urVSQ6|mg*I5?frbr_p&^VO=V00aqPg77#J3-_TsTx)py6y($b%0)vD*mug{1M@w3~yGuJ`En%ugweJYYQ5=umVPXuLPiyyH>efCkLbuEYAK)EHOQppn3B7?;z0Y1dzaCbIASCp#h}7Z&RzMs4gj$NTL?H2c9N~bAjlMq`+HTJZ%cVr2_0@LDh@J8_Z)oT2Lrrju@I>6W<M6D%WPt^Nmnmis1sOkpvjLFF7>^4l&^0SMBD#8|+8;P0LZ8^Q5AOar`O50^daUh@z^todr#9ih@qY8Mmqfgwizg=`HOaWZ15l@zTns-TSFcJhl`X!euV>TDD00n4d14-1W7vcYCJzYLc~#EOEPr1twf;fVq1kfNOcf=Rz3e7;<l6-H;qC1Li=ty?BFut2!yIjnf2V_#(l}<vh~Qy(UE}K~UKRKzU!Qs0y+Z?WG!{{+n}U=2Cw+*A=~>4B%ivIJ2}ynRIB_ZD1q)zjSZdkS|rzVM5fv_Jxf$_^O3Xlq3U9yMR%l@=j4ynCSfBD$$#@P5lQ2Fm$buWkAg$huDh&>-Nz%m$_cQ;3MbYubUwQ{d?`eBOdPy%Hxa!aQE|+@AWboN6Ok1<`5X3ky_cnaN~@l?JkHMlT1bp%$^XSrMdv^B&cbU5oT$d?Zt9uSY7V2{_{5=xpg?~{?u#LzBM-8TbPKrHo0)6yX2q;z0tc;{6!GUShl65=XJ#nQaE3X&-d>ENJAgtm5Ek^hkFme!m46L_;!MCL!mj&ul1yme8IW`<n8(*0ZJ(nA$x_eT(H5Gv0eZ*9L^dAWe=MauoEqSO%BvEeMV|jjWHI2t+ui}4@fNgZmh+{j;9yFuaG5;b%mtMyJ@=w9l_aC+#ogA{x`%-ax7r+5GV89bI6VmtV>@TEtO^fV>FWV<lCZxbB*@v-JlAJZSRPHA!$O0B!Zd!J*v5D)Y2D~&8fPt{~L0?54Af-76(}Lp1PHjzNJf~!6MqEoJbGC>wyh#*(t=-mDm_KxGD{=F?8k(gq6~chalA!D*tDRtc|*DOfXHG$6>8o)VZuwJTS5(>NUnTF2k-3NC1a@8^#ep-Of)@Ya)qDHCxK>xFroT1NZ3H?9^>)l!WMwRx9uy0+OqSi@6B!S-UhfHd_Kfgpcwb)pjvOds4Mg6rsqJIklxfcZkpk#dmFt*nYEXH{h)(rQBQ`HwbvOjg^)GAFI9k)i4$$_5Cal&c^fkAHl%hem3AuJ@t-2Zs@}#V5*3{9;hu&A33as93lMAS*zu?1~2`GR!nF<9^>k)-($s1o38H*SQpWS0{i8)febu)GA%Kl+mAw)7iIwR7*B5jX>ie9o*cy$E`_QlFU{`3`VDv+h9YZ&Sc1=YWP<*G)D;ZflIY|RB!Z6rV3p5`xnhdyT7VA)#HO=epf^h_#jrTO?!E!yFR)|zwxN-4@zb(3GiQ&or4u+AcWj4$&!*<4+<|aL=UYyVL2mM@D{WB|Y)kF{qfE*6>YccCB_aqaaatTfCli1lE?`3IG$69r2ro_4xjfZn8ga)QV~$|KI!1Mo1N1iD7%yf$_g3~){sbG9@faUEmIu0yUHt)*4j0tbj7XN@je=0F#81T`PaPS?q4ewNh#W-Fz#Knyj@n*3jXKX$=WoO+(F@DlP-x<p4Qe6uwQ8xJ0SC3E_NtcF&>1z5q}B_>1iuCJR8#eEcY|9yg2P`FS#12#hiRtXAX^mJvxEX7DNnr8Gxs+WQa)l{M52HJ{PJPSzQ=4)1#oD#uTEHVymE?Qgt?C!HTCaMw3qsXP}~?65<R@qq^QxK$i+;-5Oxc<Jrn(qix0`##4oqnDle5O#o{n$E%x<`<_TgEREtrs9J(IsMg;<{##-4j1<59FC4e_VC72mmG4&<<)^J#_7;EXFSRVyCwB#43jaqC>LKN$b-IqqdgbnwL7dlMjAgM8kD8v*=P0=nuz+IjUK=UBBf*>|gDX(Jc#SW5&Dt!y5YK9#(S98k}6`V1s<&wX77n^H1vEW|`l{r#QO82G1?e+b2&D6R9-eFSvrrkZ){3vc`<lcJ9i9$nTL%BSeM<=-j&dSyHg)I$OozZG1C-p!;RSNeU1yWyzLd@?+Cl(&$6ozVnbh1<3lL6ZfuIEGP7pi<~9hlm|aGhotLbuG<@K}g^6THy%S3-)Y;V$r4?XS~9+2G91&n)G!KIoy^s5EaXR3sJk2fc;l4i0U|xSJ;W@~#CYfurW3Yn7&cXkBJ6bbWedPoL<$6e>25D4HNo6zxHqeDV`B@iMG8xjn-NW@mOpY+v~n?AP663{j|t({)<DlMNjrN$^%`W5@Wh;~<hEl*QRl;($Qt1CHy+Cw>sem{NDcM$D~Kr;ElYLV+S~28@)GLonCK%9zCPFFp<Qr_BM0>pa>Sq?Zy26s<G8KN}&Hc@$Ny*k%k|WkSGF6|_&n)Evh@pk7Wv$1<3ppsAyARy;u}{zLBNsJoJ1#fXw<-0{~6)o04KYi1c=<CDBbKgvuxz;U2f4O$_898G+y=7V1s3@?}=6yV-}uzSgTUC^*J3Xdtv*BRq|g?0!MUFXbsn{wPk%z)(LfEW&~LF+AYmCp&8#fxtjWe2VS^XFfIF^;Mz?8c=3St_vKgNo9<S385_KOoyw6*)<#N>Ss~n3XQW=$jn0I?)MWo!WlU0jo8CZ}eWelCW2M@f_WHNyxhm{-ls-NNsVJ1vb)m*lb;Am%|UFqYRE?$nfb5c>}%pf`7Ll1{<EUpzf@Nywtr)qdLp9LN&mXZ>j?|KA=A?)de!4&AJ5G?89dyM}v&`mLM_M#9|Hc4>fu6BZVR_j4>)|xCUuqt)E345O}n8bq4(GXk#xVfkiDSR>=E+!yd|}X;Q&vWaOsvD7n5+^PbR6!610AQyy9hf5lD$vBDkE;`aPo0%Vo>TJ~0QY}P1j7!(?|hULi&a9<(Z9^yc+`FD(Ma8U%a@0qHLFIup&B3n}yxuGh1Tb61$%A&^%Dtow~mju(?DLaVVPh*<bUQ^0?DHE0LY#=MDj3W^SZDnD+HX_}st7bC<VfB+kXshv^C8P*uf9cl^3bUZOZih1@Ra|XTQI)jAKrVnEOqzUz={%n>LWY9x8tAC6s2Ifn4*5BvNJPjj3t^90vYyZUl@O;wpG;ees>@TQOgkB6PHrmkOqQ5S`O2yAIci#k+a$Q2v(vOD<DwO4hoF$y@SiAev+H81NNuya01?J%l*dQT_RQAZe1jIYg3=F$|IAYX3Ja;rX?D5{UgEClkV8=5)lx5F53o?q+w28m2d-KwO%vYY5(cWPZ}>BU2Um$gqtO|uoV8QO>b%Lwsa@%E>1sq&1$r|QO*$1|A*0B;mN#&v?nBl<^LB2%oV=j!=*jx<pF8DCavB%{s|%bOz4zP5nAp%mFNco9UJIJ8asISRu@h>ic;bP#J2&z=kC^{oa6-qxyD_84i?9{(4<|^~u!=AcN=6d(GN&5+`Hj=oeaAYBEjisXM~C3szt)_jeeW6x_AZ0S+*Z7h2_T56eXK`9f<RfzMUN1mov^da;!D@b0IaEqkWj!J;j+q0l>u7-A=<Ef19cNR9KAj$7!3Rq?EUBwVYoGoOe@E$$!!;IaoRXuGUZ5C3%7u(=6Q9I0~YAl6~qo<95vwLSVFNs%Zwe_jzuIj)?=@;?*G%iG_YSU`UU_S{u;fMT%W?8-4x;@$TVk+hF{My$9z)4s}d}Ht37p>;_^J-_8taF-{C;b6UbSVOJ0Cl1uHp8>7HevcN}AqbqP_8T<k@)n9~IjKq-%7H|rCCyuUk<8!q-^%pgGue%fy#kd;UYRoW~;$IHM!_Jve$-8_ZOWX8$t^{9!QvXz>5pW2el0uN<Nu;yH;0aN8L7M@ZDvD@D6(84fsmg3!yOP2x>C@UHPkhgAi1j6ASg|*o_mLnJo&zG5Weac2NYdAz4)xT-#3Sjv1i#jtHLjcP(7rI2k3`Qv6hnBh?9T-x!gHiU+6_wVExDwrJod^mo^Dks+u>!8q3FB9-#Tnd(ABc;wmUSvT2pBHp!&)-dx@@$-`cGN2pdBys-Mw}UBoEZDqEHfRB-yFXl^;l!z@7^^_M1*Wc{%=<igG3S==5Nk>5Y_1uDva7Bl86k9QuGeJ;-t;sRm4|JWer;kq>7V=o^|&PJSAdCsi#Rc5c&PTA}iR05w3+`C}acODr*~H^&}0QjI|%I56>GLgNfhS0rTh^_U<7<Ym>}64*XjTFF|L^fT-Tzk93r0CjQLd7MaBT)E%USI;o(q($)trfEzJ;hQe!T4{BQU}^B27eU0@=n*%Nm>liq*)l@by)ucG<l>i?!`{5f9tS}k58hnh`7>Us-(`5vY5L+nEc*W|Sm5lw;6ZOAhPmB3G7`OBBno^c;BoB=&ob=c(DcN{x~w@jWEAUyb=#h~cQ^3AR#I|MaWk<yLc*EiIVd_xlDd{D=Dry}?>~x4M|P?ncr#mCXeX>D(^@Y7$J{nkZT8I`>AR#v$<sngNia=>peCv8X$QVDl4%YQ+{VUAzT`wWfIx!)*&}#N+);bUqbf~Ekr&E|RU~$NghDq49}1)&mruCBv<(0bNK2&-_p&sULMTs?Yp&5RKpZDquf$wDnG-FtE?^P#%h!hQ5*IT_^O?N(gj92-R0{y7^?2-vSHj{y>W|GV-zVm+jfo)&H&gr0NexkSta(EeG#k=(W{4;}k2@(Pn7NVV<HGEooALqAxYhi8a~6g%ogMF&=JGS`cy!dcfm;at9_SU9uRD2FPBM^9I?zeEYGPpm%`e3h0MTkxviWQU612W(q<H8_=rOF2$gG2_`Q!f^)Juk+^V?Fn++y*IZ!cz8V_AUux6vz3OirpD45BA#UD#-dkJYPDSQkr8`S5I$>>HvV8_2X232<!^_-#(OC2ddL+yZPREe<}IK<pXtQuryTYBR7R8@W9EPAT#NLpFV1><m*+4hAVLO!=d@H*HE0eY9y1Ho}T1iCCEF9!LP&+>QhdSzMqQvP$4X!q`;0X|rra$2q!DDR!&rSP)ZBh3Dy|Zz1XI0T*;GI}MV0%XZxarjtf;_WVTo$^UQ-pr3%YxxONZ4XQklllPmPeAl7$vM%*~j=`(t{OL{@+uz!X4fSIzr%JQXTvF!OOx}4W<4(|8MxhKdYy1bDA3jQgdCC}Qv?(B7@<22smw42=KT^RuXZVhJU3c%!VOj^8<aH*-2A0aQ0hlH_Wx7IV_DBqJf97(Gbq=LX++c|&R11uN;n;=y^-N*J4F!>Ml0sFXb)8HQ{axsH%JSt|VMF00L9kbtG5y<)t)VKCL1CdVilR-4)qiu`hc3vfYScMtg9dqEY5>;JI}{1)5jV$KgsmR9f_0|)Yiawfni(c6Gdo#kNLxVnoK*Lt9ei=5kg@GAKEj<ezV_|`HD;0}@4Un5`}3GNrC|HE)eimrhb=c}DRT$~WpaTEHlH2xa}cf=uiKv*BY53LWJ+>mM)8es9&%W<!!-4OR$waWcN#DP__N;V02s4h#DZ8TT>6q+0)v9EPi_4Awtf>p9}u-<QL*rRzxJZsKB2#tCnLChx8JZ%K4V0Nd}eq*d?NhgrLH?Q-JLG!K-KBWyCcZG%tu6BEkai;7z)j%lOTAalpdL%L&97T)MOPa<7mr&O$C>%J|;*Emv(=H49@Ozy$`Qsgc^>Ry+Y1B{7=WnUB#7nCC_FmFwjXv_QD(IB?hKAMWQ0s0*vf&a%|6{COYQ@VR;A{SUWo<J4?e_-!CK@$`S2Css69Z7!J`GmtKEpDw7Uk&=R2IS5JT>SsKLWIHXlTYu<~BI6Onb(|v$Xh$o=3gm~;zjS5AGhmW&;Ei&!wAJbMP<ccp7sF<kG7yPf<ZWMBt@`uK<nghh#51rEp=lTM9c_;ft^2(}vIs9tJQ9|8747N`O<xs~y+Mth2?e@z^i1Qh2avI)CU0k1(`$HcYsr)PcV|qq7uSj;N?`WLR*blB$JPMBK=EIhiKJE7nbhW;gASXg0P6p=vuKhF=M{%~j3U~mN^^EHXK&8XRw}})*uUjZMNy5S6N^(~Ya#&Nu2nh7-Bjms|6Ib@a|1Mr)Gt0w3`-60S&{UX6?B<5L!_>o`0PG5BOoat&u$DOGrLJ=Zo>#aUb96lNshtanLtoHV=m%5w_+9@ji60k69YX1k!2k(9-EaFoQo5$RumKcZWj=lW>9T2p4B4bV@)n~-O~*`au3*@f`4o{$(Hdz03Z)bu|FZ1YB*VKWPn~|ms#q!cXUi{zJCo)_;25X_MciDOS(HsCG%7?QyOY*L5?#6nfgn(IaIBogY`glU@YFD~O@fKSAc94)l`tOYB$wdxrB%E_rL$Y(+C{g>iRvDI$?jW89!APZ<?Jh!v14?AX<ub_qmw=TN;bghyylW_!3>2{m3(8gS@heaDo6P#Al~DpgKhrCVmI*5_tM<|n@1_+6NVw`cYZF}9r%Q|$Z!gHRJiTQ{7bWG@o<}8ISeQzL59+@ADsXIktSq!wBv7bs||sUYWqvx<EY|r)Y5k)U{zKv4OGlqo-hRlfDjXTFIye7c7|W#tJE`|_&;C>>~i8U61wCKGP&Yu{*&Y!7`0)1Ugl^%Fax=kXQmzymlI*ZCBH1j?@rA&*rhb*%GGTnN-q{;hrOU=(S^UBucQrg8MK9A#6ULuF2nBUil_^NZoS62C1tNAnU#}S!UKt~U}ZW*7Sl9eLg{T0IhhbWgWU-Tkz^8-tdhk}C~D?ub@@sps=nSDx1y(C1UjHY6lOWx6+#*P#l>Q5#0NkjgV;DN<cHWAjD_yiTh;MI2zn=nZAsJf@&OoWRxd3Idwga~!E8M<y|J$a5135*-1Fk<2Nn!U<s%|O3tbIRlRQP<KN7Jv56U&Gm-^%xO2gXp@a|Cn0!=61&iB9HY|$x&)G0SZ=4KQLMY-Z)y!Wm;XWSZ~%YkR`WXXZC$Xx4VhIvSMs)F9Aj;GSe1@3cRV+p}WGdg03lxPJ<e(yBlcg*Io(8!6T7lKd}Xh;(Hi{tIt6rx>p1kfDGq<b~6G1mn~#`=M=tx;<iZsI*_Yr?s^nEQDo^uj^50lEOw`SmZj=Q0b&GB}H=1?=;wjXvTiZn7`F``gHmm!^QV0Rxl~PhgCk@JikTDiL3~)l7XN%d()<_b?OGBt91Zu0IG1VNN?%!G@Mf{i9unvpuYtP`OQQcs>dAcFotT${!xP&L>P?f@J`0?YkyJQ4=}h?cvRN0zF8YaYenqNrgt^H|YN@>JJP%6<M<-@km~)uZjm!pWWmZ9fQ9L0-5unalleH#VWQ16L}zfZdV7bq^Vksu9cC{y%baK%LuC{D;IP%YvdlaVEDdc#$&OV{h57z9I0#sR%-QW#3cBbh|(dgqJCbU|8>f6#sTR%3qQSq7kDV7eEmUtM2>Q$-f-;Ebd#w_X9E9(lWRS|=(<aE&RD{l*EfhAufx9KjI|_MR`8a>p;)Ij%#mBaGz(Jsn4fsT3&5j+A+YEXUwPMQk28hY-{JrMcImN;`g#4ou|F>~V{!S5wNY>pJbM<-k7pfuGeQ))QpwqEA5@Z$Ooly=av3h<^gv#9<R0?ra4daDc^@I4H46>{CGfn|?eD5seBF6ppEUM0XaT%d`N$j=fG$Uw+t(l=QhKo4M{k-_?Y#u~I6mkS5@H%s<j6$8w2ij1X40oA-Wb}X^lmp3_xvI&vD3DCaZ{vL0zfW)#M>9WuZ8`;l=#3>tAdV(@DBr;Du52Ly066UFre=BdNQ@7jNROQ(9K12jhH&$*qgroM!0?EDqfSkHa52XD$?7~fj&hgv{-iE<nsi|lx;{Xw*^va;Gb-ig-&PxiWzTeYO_y2%0SZKz*+-h9EbLbzbvM<3IM#z%!ZLc6Qe8<Fs&}-9`&YB&ATvfZi&{q>_8)&mMf|V8`{45CsPp2<c9Qx#a&J{u=im|WuC7FZ2~|qk#W&xMzbUFLMLCo#>*#Nf=#?|i`A?y!8%1zvv@E^`oTMbv({WKI-QWy#L$#%r3wt@?FdW%TVTs-&jN{zh=nqM7)514TO%lb73IyUJ837&#;%p`z)<`op(fHFEf$fDBnuMP=E(`Ao*<O}G#QJxT7Q^nBswvLJKL-d+P#H}wfa<SVBCa<K${>-v1U5)D(%oI=O-R4#fjN>%NN&Urs4K@>AG&Opd-jf*(K_|PZS&AQYTBoSpXr#C6lf0+E}f#*J=TDAcWuZJf3W=nQ407U#5omibL|9+qXayqbF$qtOlcoeoN)l(d^@3+&p#v9(g2`zk$i^Ew$C<?dS@jX|weoFFa&<ZYp@IMH(p6mF$oO!EI|oM<w;d7YSaIm_mXl5cKy%=E-1(0^de)Jpy<-2C=#XBqCKwwJYGgHY;c7@nJB~48vn=ag^rN_87;*fdkb<0_mhC95g`c)(hn~8|uroDe$aN-4Cs1#HKojTgU?RaqMc(t->z|6Hb(s;<e_QR)M1Yf~o&9g^h*0ZDzMNzQ0Q$XjX7=ErTZ8Mi#xaDJ5Jl-Y6AqjB6M?f}^)B>u)?@3@9qH>@~-JEg1hWE5W8Ye(Su+WwpDyasHe)+ClRRa671d5GBL+aSjU`ObnS3)6-!#+4FMZT?xuB07?@mtxv2)u*5x3@JYI>PQRGrxh|oCwyOtCg)Rp|KcmoD{DJ-guh@HbGwY=Azi<y3#1sqdf(dY=pUj-xHWet65<9p@Q(|X)jzewfbR8(ioq2+2xA8)TFh<G!+jxz>jTae1a{S)<vCQWRw9!s4@rXHZyh^I+`WJ{BA1N50NlAoOIj0<6#Yf|uQ0>N7^ci@^&46%{SxjE0ILXjL&~|~#&RXuny=6xm@`$qcgguQo%ZV{VSDqvvZp-2x=gxsRUT#9>=O=M0W1=IUjL%UO;#oD)52HNTS^y6~p;f_ZN*wNO7+-9w*;)6%Y$Qe1&~2euDo1-IowAcwIc2IwDC=N|SxAGE6W+KH+{z}#W7~1V<i3@p5Be8}dqvx2GjB3G<8eXgRYg=p;js7$84=Z%6Y&a8Zwn#8X#2Xd1<F1p2B8j)K2r)E_9R{6;c_+wITgD2aLw6r$_5pOh@7YiYLiu+BpRaSmCbpWy&Z@vb+hxE)6aveHR9K!XQ(~a^Z_G?C0K=aCJ^90i!dH0p8F|-YZ*=e(Ii5qba3>Of%Sk=I!B=pJ>1_)COZ{_4br|%^K@94wG<EWA*9mL6;_EVWIa3@jL+{~OTRa}XG%r`PU9=rIGbKwQ)2$Za|5=n_$rsugBym*qu~H=+bv&k+q8wP#_$JiP@VDsF|%M2Jcmb2cY<{MDdtA`=}j?!YAJ_JcF_jw0QD?>8nwi2YTJM`YAb8%T*g;x-1}eo;C#hNHtDOKKt<yEkCvp!AYmMZKY0y|D|11`UmPKyIdzu;{p@3^={SD?Y96`<6t@|g@CIZH^Q57-w<6xdp76;!@T}H@jep-x$dS<o-Qr$ylany8m_Q;kRp;}Z98PiQ5o=XyQ1GP=SaZVip6rfu4*-fJ0FDe4IyUi=arDfix?^toQ00xHbM2paC>mxS_5=dnKd1&`=Xl&`Blt@`Q$dD9_7SKacl1x2H(KzK3WL<`_0k^j)5QMMu?I)!Lv_yqqLB`H@hj|$s*#ff<SgHS%#%IYj%&dDb_WnyP9X=lSaHFg=FMjAwzt+ch#p&bH~93Ykd|6h35eIHSs`9!E9H=8WELSXV*Qm}N?J>%Bb_^Q(cOw0DlaT`I-r?~cS;6wr`dnzmFH+i3)7<rWsjj2(?zQ`16b?iEo>a><UdHl`=8-GAIdq*RGU+aPB<aciSRFYK79ZF|GT+sE$c+d!fuDPTaIVgf>4Acv)2^Lv{UPM*k89j?C2O7S<FNGk@yUOY2-tsMn;Yxhu-uko#u_6`DWH_^eML69m~oJLTwSuMbpLLc$0Y4oS&Cs9ZH_+SBVL#6VV4NQ82~^a}ZUMN>-Ui^uRqOuT1eS^hG0-lq_b-y0nWc>8;<M*p~R3mC=HLttC4t2*|TjUC>Klg(h{)Mt!~S5~Mg@ad$pY-z&t0I+hCSzAyp#z=_rr*w|6AzyWC7l7BVvW6qL{yg5z4u!5xB1|zx*{TZC;FA^*@So^2jhw_<U`<tAR*qnK&A)!EMoWWR}r|FCU<fWu8(<IeBO<0cHI?Ud#-DC)J1prD(C{kK@DUfH|8LpT3K^}recFl9jJu47jw`EtDGC%?B@x5_M1t`-zt1@o+r?URAD(B^|6F5l&DLIW1@|--RovRPqc^;!Z-Kb!?HXA2?`lp#mJ2$FSTYUFyX0emq5-vBktXC$%U^IXrLI))v&im~&sQ}1s3=3*Ncvn38$%Ha}8$vt8kI0CajkK#Y^09(yS$!Evt0rFp9SP2*y~qhKOd>{EA#Ox;tA`}aqHYPnt&!o%+8g`|U0DrA=GI;sCqc9I8B~;e5uy}s(ctRmDf2?9=$sm(JGzaABZcn?1wi(px32A*J`0%J2$FfXbJ$sxHjQnme>b=0?<x*=6b3#^gS`g!!J{%?KgxH~lC;IJrfoy<UJ!x;qgXhu`a@h~n_R;d<c<9DLT?kPKN50wb}jv{g@j-B1O+*Amt(%+m>FFL8BX7o_h`f=!zls}zt)byBs{%oFb=`-WUl<6-YUt87reb)P5Ff&3v;a!wUT9d6)n&(j^krk8)0rBNEcp=#ud&UdWBoCC9%3204S3cTdCksCpEx7T&Gn<f8qrba5!5N^%4&ULwS$LYEE4AAL?(>VHe0&v2WK9ZV|1gz9Gb+9=8C8)Z>33fSM5R$U@$w1fvipXJfsdGjZ2RX+D6h8?<uS|B;lsg}u5aM_l|@8fa~KAQdky1}>S5|JMVkFCm)0CfnG)*?QNJA_LxOkZNiGo!2)Y#GLCIpz1&yic{2zx7VsB);<MO0!8rx4Q&ZQuYRfGJ{%SI9Udptrc}h2PbpIC0gWbyAEzP#)A$`$mH?l$(m^dE_eI8~_vX{OCcD+Sgqe<raG_-BRe{Vm01(GK))7S7D5*nc{Qkln!&2d*qvDYabcM-_7Fbu&;AAo74A^N_Kt*#_3n+4lz4%Yb_Jp3wVi-Z$Et$yRtIP#SWIJI1Mk30TGh&JDZQjttN31_XpJD=RL~n(n!OfGjnQcIJ8?-yaU2ttu3$$QwV}z8(r)225@X9edr-fIFCd>!V8PSYnYrUhd|AStzFECDUxl`=~!O8#lCgjInP!Arb^a?nIb4t)6Oi?*NtG%%OKuHh3KlRPi3yn-C`!^$)!ddorZR^&hr8TU`{<^|zJ)SHcMT+=&S6QtLF1%aN!J*v&R#DAR32SgJAcZ7cpg5i|Mt}9ii>;&4gUy74uaJsG>K`T{QI7sNTIunw+J)cX^$A;AqT8wrf4D>=;FwH$;=)5+a)x;kFQLK6yoe*90OQ{5yx(xTH|5i{d^MqEzZEH}1fXL+CIUYk90y$NWX1r^gCgXyi7X}7gIcqI@VPE1|3(<h`D*AcjhpksPRJDsH^6Cm1OulB1l|~A?bK8acR&}XpZETf|4Jh0J@=x6rsf1+#3G>SLwao!LnsB`I13ggxQ2I#!Fv(884N4JQT8Y2)^Mlw#^7E+a}iw7a1R85>b2;G{K`p&dYc5+;YN<Rq7G)O4;aGngS9MIv5EPuZE*Y<^SMYdil6jl%=u6K-^@K_Q%K%)JOwi;CyZ;LX(IKqml3{Zs&oM;Py-fxiSVl2>ET*c#@{skJ}`918?#DNCZCF(CEOJyJ$vx%nD(*dYB7oC#7y!yHB_myXM>Z%Y5UsiblFJ5w!pJBAFLgwPW+@PAewy@i(-$pnnd?8?{35053U!ZMPwBY;9aD7770~iL{b1Y16c)x&A}27S`SEdvRZOog;~mV%VI{y<dRBp%V~UpK;aa+XzWW-kGWt#_6=`%Uw@}WRfhAF_&aBz65&Op_`Sk|EwV%(=ofymWQ-hh7$z*5vmq7QoOYNhCewb!*ystCc#g4I)`}~cT7d9|{25H#S%--w7EwE?C%ke}R|QbkH;x;|QvvGk;>|t0Kz<jYVe3vo<*#{#9)Opz;C6SE;|~p*!|l#ecc<$Kjl<9IYd1xx`H9`t6fe2UR0TcmooaQ$mYml=nXi(MgQst-Yp0M1HCU8<lxZw*mPsY}y%c|%&^5jQhysBZ0E=Y$=~}%X7{v5YjsbB(I1>j%^QhLv`oS)(iGrQ>9P_XHdxkD$3Wb1JgQ7&1lee1UpmM3ShSFb+wdXO;JW_o>g?$Gqm)+Pz&6AS`Eb+K<-=I0Z1<!TpL%_}n*Rao}p8mT$1gTL5>64=x#Fwz{54THFymx}aLKCGf3C+aj{?swT`qc0FLh!)E106uZDVVwsod#Z(F1PG5u(wN4(YCfzcD{8unsnl|qZT5FZEcTl0AY3JfU<N0k!<oKDWm5J{e(3T62Y(Kd8!@LLP|^p>`ay7q|u7C&aF|^*2X6o2=i+0xvlUN0>}^Fi96<24TktwcO~EXC)Y7gpDeIN>uJhQpu=-c9ZBVoWE33%6Jn&ml>9l}Pvc{4OSa?EP<czTaTuW}`Sc}QKBzD^#;@=-EYbb;h88W}p>Wldf{`XV1DNpq32%aFSpJzknaNkn=M^_27cDq_jWVU7T*ZA{q%T1fxAB^i#UjjrFjNTPzxA@pnE4t+)i<>8xB}$q(X6d@L@7Y}Ps&m=`-1$e2X%A;l1|_g)&mZos?L;?VA>hEWNnAY-qo*3+#8T_^2iCj>@&G+{)JntKN579>sbnxqE(*DYj0E!t`?{-JZ%SKNC{-yXXNT;OBDF#qraiW%S~G2Dc<D|TVScp-9fhwp+UmCy|8_s*dO0N-i|eUTg$yQp8WB=CM`neaY;n95*jQGexQjqeM_=z`wkHZk$Qs=Q5*U;00CG4aRIX5SP=3S@KHd?_fOnPpyCK~ai<djm@rmG?(i4{40#Tx$?X%ThNi?}g9s$MRlA4*eu@U6bVBe+zl|>#6BRXzxaiE^6fH$JXYa2T1~2zbMs!ylw!x>ks2d&u(i}lJLx2pwHE>{t2wT{QBZ`8I+*{;p;1h^8f^!ay)|)fKOprQ5=1HFp|A?Q+0Wfa)JZ`xW{AFKXrfpe|?uv5XC`Pl*pTCSeG>Wr{dm(Pp)^)Ni;W;X5(*8+6(VVc~Lr-02|Nl7i@UvcyECkF&`T`nTnuA9C;9Mb!`9-Om;``MY;mf;AKjyEphr2ldd%1b$j&}y@!lWEGZsLO?7)xIU?>2-Vn9BI-o$h8zkuvB1*l>Dv<2QC7sx0Z1as2Q!q3kk?gw(>3-I^la_rR$T^Hk=bk7pvx;j4sdR5AqW53w*p;7W+N4VY^Krh-xt7@+|njLqd|Wt&x@3j7ax8$#(f#iV@xOTvrHhdS+tv4c8ycX#iUeA!8;>9Z-s7-RIvhXeHj{Q~v^o|kUM__*+9Oqhh#X`P~0Oy;XB7BU5el(Pb}03t#=1Z)u^2oc|I@bN*1jc|T@?_V38RZZ&s)v&G1Rij~1O9<;6h4C*a66nz%>*r8NJhr4U`Ohs`KIjYIjNo$*-PM)$_|eDVR4TCjUHXKvTJS}sA3*k_gOG1HYpuM5#LG9`LHdp-T&FyL!bhd|tLzs$FzdgKS<1c?I+Sd&P`5mexIWWg^8G}fZcm28`D!7gKxZv<)%iZ9n94psh4YBF{3x4Ge-jjYxm+$1MmhIPevW!Pp6<%34|fiP49l`-VYN`GrI@N()Lc0dQhbK8QHZ9c_JSi_E>Xfc6bUGGM4`;i&R0JSd5yipdqt=_FcKpTi_L};AsQVZ<=)p$B*~DxZ|!Kp=QU76pAUz=W~jk1()#eA0Kx==FocH&4a`6R1PB@=z!t>lTEa(TbP{&xxt7m0eD7y;D%~X{BX#IvoKHGBp@i;qO8!VczCWN~K?4ZqQyHghpHCge8K3@iZc-ON!hRR0gVeq32mQgH^#4r>X~*|HseF>kcQ3xC{$iB=&Y_(2xr`!FxT0<>h0MZIoBX%QX4D0%Qnp!VIaNbpLhDpa>$IpVX2a~DU;#srL>{6@Miz=v`l%a}2e1ZBHXkD{^5By^YuAp&Gc1}6bHK<Lv}qNp&1BeAXwIt7r&3mPQ!au_0=oMcmwJnv@NThiNIHMnaKh+MAMDxQvGnMgM#KS=P!^=5wUVM1RtL3IRWq6jGf&6@1sDVd%m9K1{J;YyfEXdan&D^Y{uMaTc;EnpP)5m6rfHgZnlx&Q9>Ni@YoI#Jb?awB+Nkc*MOy0p(X{hDIspn3HdFxv)Qu=axkj~8pz_2%Iiq{nD2*AE9cNZq07z5=GAwq3QcCok6K`DWp5%V>0#VAx?A?$FHv#7AmV#V3^b6wQR*v`Z#&sw5%K@&0^wbnS_|CyknRfw<1t!eS*YJ`$_!{F?0gw0=3$fBs&BtIZoXvt$IaK3VNL7cj2`v>-YeZ!-)1@+iATBZx5S8PZ03FX663feAW$JY?NUGZ)IKpNPgV3<nC=^bGo4R3eNw-vJy~3|nHXb6PT1iyJk_Xe|pn#(Y=<EK$_n`G#9Eyu_z97nd=(zgD_!!m7w~mmt7L{KQ4n!LlK8hR4id}-%Q)oe1SU?Id-*z*$+~^Zfg(X9CeA>c-U++)Judg7SuB%;26eXlENb_aw#h><e!C0YdPMs^1>Ol;uGK;Ditl9Wv^SR@zNkrGr1^ZX1il(Bep9=5A637Rx13W3r)5CP`hrO2cZNe9Qqs>u>`2)E|Nc^)GSc7JEpg=Qi$6pF=DLj8@v}DJi?7Ca@&pze538Czj>cvL*XR<ZLZgC*}%4-+%X8T@ZaUWl}z`%qHAr0maH+4YRky;FE#q2-nqGJ8fto3%|Q`B2stHg6o4#9Vep?eJ9uUXTp1!2>Wm>y{(qkRi*$^Q}->{x1>r>i8mW|t0YLZFR=<y={6I~iUqf;lV!UCpTKStl)g7CYH23)Hb-@jB<7-W?0SlgAYHscohYR%BpjCI>rpEO5lDS-+SclZd_WGXH~(%67`6bs0pncsgpKRV6sW+0$v`Xv2BJ*;tsTw#m1N`J%SyBF)6+A|mn-Sy0)MIG|0Hpg=Mrn6+0{A5Y>nh71FNASy%4Lc0-S45c5==~@}(kGt|>fBgJrv#?RlI5)}NPqtVlDD`tc=E_m8Y_=*o!{d@YbnNo;V!)Ov0~4a!CecS~t1Ik9SqrCwe$@^E(G{#n0t8FA00Dxy^vbu9*i4g!WRdZ*oA6IIecb$fCS(*SLgQTTxH1|6E{mm7YsCVmS)zSq_BqINT`r7^#PYkOXGK;=H!snH6+=Fx3*vphsK0i_cR#In>K%Q0^;GbLo<zF^oqKYrb_jK>p!YJKf83|IL$GHdIFs4%)Oz7Ure3T>>nzCfRMd50Pjz8PTmn%7C*(<*#*gp8*)+bN{S-pzoR}mM8#V@+EhE^AJlLFUvH{}0seBKcvmceXJNT3hnN2bIB#bYAw%8E|-$5$DAW_PHI%9k62B8G<T!eIfbo%i{W^8wohDR|68auXpj}Ojw@7urOu}LG4*AlGZdn$iEl|Tm=p{~v7qI<jUZVzFb7$jm7(h^8x1iozP9*xK;G58QdkKbYhoBiGTeM?7Ugun&}rI@>H___g`k=ak*g#RM0n?DEVd+l)utDpJYwfl-O<{G4dA<$v7)rVa#8W{|OT)q;h2jGxYr`@0Wa_Jk`FmISS+BmTA<dIsExJny4VN0oZm#Uk(&&`f{a?^{l_L3A8y{n~~qXma3-QwjG@4|oC-1VBIn4;{k7XGDjwM;q^q?ZrUIB0XnUYhpMRLOy__!$(~By2DXYMX#Em2Rb~<rj5T%;j22r+Q6-swR{qNSvtGq8yihsEAK(3=~A%@8Y7e_Ptinq_SW6<DIu(1jSW(HG*QJHR0Daqp6rR1AF>3P1r&)SMXL?D$}&o)DZC4-AwFpBdWzh;k%J*7k?ffhR=t0xw#V|VFAKUXWjQz8>=0AZ626+jX|~s>N=331USR`Re;B<(n{c^rUmrYr?6A@MTr*>o14ad)uLML#MAt202JT=$<Zobfq=Wj!Gr7b%cA0tx5CpDs??4HxMQKRR@ShNoJ}zBNN8L;Cq;3*Orcz#h@+MqQ=W28%8(*b)Y_!gXqczJOdSgoPjG&0UsVzTq<U2fR{~gQaB7G(6ahj%n<rR08>G=bmQ+OAB1l#7ZicEFQukz3F)~#DX8c0cjVrkBuAS4Om||fH-j5jeS`EhWJfft^yqp9bIfzt9n=+Vqxd?78>zcvD&bn$*F6n~mNriGymscPPZQhZsgHb(HG1lUeSdHjFkZI1a)usJ-6hQ<hH9)QhZ;&E9cz6gT8rlO(eJD=g2lFaN;vNIS0~4&39HRRV4mvY@)A{yKHTt~Xb$N5&Wx|?`fpUCn$`O<U%CoPVg9q%!!r^c-8Hx&r^WJ3Y6x~nZ?;Sb=+{D1w{AG*Z(nI?$Y9xR|3+UKyz9qx*oO=_8`C%PZ(Z;|8H{mdvCeueQ%W0|Ltv0K^_g|&Q@MDY>v5Ja{>T(TM)q>e&fc;{q563WN;$8R)7Q;hoz@`LSN?psc7P6=o3{3Eu?PA~F4ZQ!(Wm%SGJ4qFYMYXQVw#wjY_rJSY?p;Y4U$j+mRkXE=P7A^2VRot_a;{cvxSCKl>WbeUQeZmNUQHUCqxn^VH?6{(en$D8+I|cdi>XuhRJ-lgLcb=eNL9NOq?ot5u%hb1S_<Q;_Od_`<MC8=d6n_)S(~w}ZSV56r6_4t7f-ZR^;dLCziCt%YXB8xMewp5jPGd4)u(Eiy|!AHPt8SfjT`rp7%B_B_GM*#G8$(w2yPXlyQ}@WENeclS9jgjvC>G7Yu~j|qj~IJuy&h<x-x1e<3RXq#LN4k;8Cr%Jth@IaR&E>w7+3l6o|uV3mi}&Fcusz791vwL3@9P@ih|4<{q2-gnw`KArb*+(y{Ue))RpS>t*x4lE7VIr~B9b;(>9e^eVd4CB^v;&UdF%Kd34}jb1lCw&-ptNTD}LT6Sq8DUzfti!N2F4GCBxkxcl}XIp*6+ZwKG@3eyQ`n~4-L=r~Ovfx@cyRKG`1W}!|3A0ZmReIk*rK$%*eS4{$T$sQCsoN);=q#LxPjBF+Y*{nTghXXBRE;`DsZB%?P*d8ZIkKB;tr4G1Btdf=&Vr3Y2ZHv%@{nneNU9_g70A~U3?%qIle8$ZG<dMFFlmTDcsZJSK_RWRUo|{**{TGM%CLniizRB6Ww$Pm%R_yjGD_qP`r|@T*s4_gs<T;+TJB%ASJy9@Dq}M$Sg63%kfRTF?2ql_b8gO#1^#wTsf#W`=<bsDv42WtJB0oq#7)<4Haz4Th0sSkGGD(>_w)m=#;j!csi^?~0005AKmZ&b8%YG>XfzguX&wpU2g8`~Ue%q4ve>D8d)YaxI^WLcCsmL27e3PDHl^9;Dj^Wv{@usKWksdjAEC~)2Q7n5&<D?_A`-id3Tj4ls%kKE@bkp@ne>#jcyC|KxDWqUX?L{fLslg8E^mjM)DYqatvgUHnCB|Tv?Ga%mPQPN)QI6YDI;ofwUnJw%Igd1=V877Vx^1rzR*CgP6JZ5Bnm$_Ljer=L5g?Y895CICW1W$3$Kt^D+bFvX{E%xk++0DBB(pZ0Z4M|D)=`8q?;bRzrJKSd)k?f_-o$(FZvNFs)Q)t(0Qo4rr=)Dv75jE0=wBZZ#IBbZ4kBuVLD%)Gy{8Z&e>DRKjMe-r@ZKoK|nG!5lCyamQp<47<VxmivC7gpB*6QVBvQZ{3Vr$i4c(Dy;)?}R9!u!!|wn*a2RL&o5G7$VlB?H1xlhSc%n$R9c#Te>KU_Vox`uR2qC1ZD&FrDDRqzTi31kG8lijUGiW#+%qutmqz=%}{>g7AQw~actaFbA;fbd6|ExqFp@G~S9kto^7g5|?^`As=G3sS{&5w)~af)p@!$g0aSBh;?$!kHOZ=X#}FD#4~Ki|DJP%7#yVlts+n1XqyMVpDbR-!SghLP+GJY0#kAECq4S=1MjERbm*rSLFq^1$|+lz4grI;pGLQ#m#CCb1|SC|3`~tjm82l}QAT0YLL@$ajTlq7X{e4oQ57rH>&&O!W|}F|}pe9jtk2-qWw+;$-?3B72h|UIZ!>KC7_)wT85X4g&qC5xS#r!DH-8{B3+<S@KYbE<0$<;9j&D&eAb}y~;A6;G2D2eZ}G!@x}5)EF<TxLOy11gJ0)V?BUJaNVlm68>$#fKUG@>JE`B0Sy8hIols$L#CM(xy5%IF^(j?pdI=B13pOf`aOC##2lvOS)al0N>OYzBb0Xw5PR_D~u)#2#SW-3qvP(4|3r~7)FLZYH6K}vi{nEe(h7XLb1hX$ev)>mo{W66#*r~%q@j<UJi3L88{zfS+0t1Zl>OFv9h^|kZBH4jplnk1{b+GK5E*)$ZoeIjJ2PTw^a7`q!{)Q={HkoyuDCg=Gk!X8X6X5Kz!vd=mg1Zkw{xd(Ee{Z*gqB|@|q4HPMs%gcrcB|M{?Rmk9vkEY74so`%8zWzZuZj3wF)KSu2HhL@T9nPrp~_Yb3VwzMy)c+xwbfwwM!sr8#L!pG_kl5KI%#H5khIYUQU(Uk+=pl=^o0@&Y~}s3W?W|$4}Q~J@hyTTB8>CN!hA{>7;Kpd_RqJeVi#FNw|?&xSt~v$)h!(Pfy(^504MD3$tcI)kp3`+Q_AO-1N~%=X%A05GzERX#;!oLgYeIX^bdJWSr+Xi7e>{0r;MSoXAsUtB8JAgdZnxMlhWy81QVtx@5H4smb&nsBpve&k=<WVMF|ss!R|Ba{K(MOwvhAbIV726M*@uMRPkR*9c!E5{g~N7Tbb2s*^gxe0F|rJl#8_+XF+LSF`%o~<$Z?_G(i-TE!CU;cp3^q;3SSK>{h0@@JsE^7cUneD)x`K$gx$%Jg4!czB8b}g=ML6WE{k^A&2EUV5p*?sgy(v9}a{4NR7#(!RycKpIF@R&kbr8<%sDrU=hIkaZ$yeGYRDZ4qoQ*kw&@A-nJ1Q?iSxr@2>)EJd~l^ERnqS8RT{X;wo8P=(#^fh}a{I=%(!mopLl0;76KvD0Q`L?58%rndt&Mpl1*u>!dRNQK;i$0<~5^#l2KEynq*nf||aM<WAPC5>zS2TsMh5RM{&oKr@WEiTG(T*SWJJHp4l}3uvB{lF&JD;*g`TDIACg0fwGIHkBUn;n@vt9RLTs)vu^4>DgX)p635teOvx_TDSP;WUIi?%?+0?>soB7?yuj)p|7Bq8u&n;ufS8*rhNf=Xgggc+hoyZ*UuvCy(AA(>u4NCiHx4Fv5f<(JM5p|9PHXl9ylcul)5DhMuf73f-2qs)2NY|APmbSQKDtWbt?$ONAJAFeL#94k{4>Nahp>TgKCzX#>45>G4yK+u7!FbvDTvEr6cBM(lc?Q!^3TxM|s0nB{TA)HLkY+klepM*c2A1>dKCX*1<#y@V4X(CeS$<{TWg_DS<i^mejs7-mZAdY+?Q2RGm5T4)NHiMTyiu6|*8g@CX>VJ4jq7{2(IFl&9>gp;xTm4f278kX+Ma4M8X)66$VCAi$!~&2bALdej6us~434=yYD!=JxNHL1#sTL#FoiS(i1;mySf24`l`HHycbr@k}8SR!M&nM2G~ler>HOFDOkGgmN};0&4`Nlk#b`ydpB&{Kw*_Lb`pMEXSa9E1|a0{V&%{RP|6-%I}rPuYKFf%BrrItqL1x5)3$I>Q%m%QJv7b0wuLx3{^{Cq4UX=dK3L$OpvQ`^om(Wg~M3dPoYu;aNQy_3K1C)B4;O81C3*gC4FTr;#I45dPxIV&wdW2>(nL@D<!v5g)CM~a)Fi$0hnKiaU}YMJ_0n9{736oQi%(ajF8qB=1n1*YNnjK7V4e*YKS5<q}5eB39;e8@r=A&$)a2=*}*hd2x@(H)$sQ0KNs9`FD9*qmf)>5WAN5BErvpwG#?UqJmbNbP&Yg?CxY(?!G|m7#Z5F039a9JzZ4IaT>5tdWrmGWAiwdPK{yD5q+qV)CaRUoruqKjqN*1XZ|!g)jeHW8^f9<BWE234L53ttB&M8Tu)d#z6L%!6pvk_X+(a<U*n}CdsF%FWU6;^hGrT+GMm+>f9}3sYCoe7<!4DH2!Ya~$0k93USWjaFMR3E4<_3}-`Z2VxNq9aq=G(s-yeLAKhcf3c&Lw{^8NWTq9ag!5^vBLw0U0jWV~OWQOv=C&m0cWfCiJqQ3o@tRZKf7Yk&K*uuP4}#nK=-)7<|+zqEf9;z92EF1dg(6hTC?zsl;h!1y>lBipsG<3^eD#M!Mu)%ux-l^VHT`DjFn_!E3cNWRHNvhT4yo8u&1T8OPeqNz=6Q!ti2C<TPMS6*!JcPl^iQ4ctlx`(?mr*I{oXn;E`Z%Rguq*yQ5Iq_oRi2xB~>Hm&1}0BsW;TZU`st%A%aoSiDVZk8UJc0V&sS=l5DcH96h#np|2#K4;HTJG_Vl~Bk2z1H8ju~n0$0J+l1vu7&q*T~9roQd{!f~zlnyB=7b)~1jEeRzguK-~X|h2k`6=d_6jq`aKsze0efnpSGT#5WO|!8)ZH*Iq4UF?e2=&m$IEUs-bHB+C>2V12njmxAcx#fl)ZD^Ib{MW|WIn!$io%-_a0bF#6dCQ&6oSjQbUa8}|K#rOqleLl+>r$K|b3I^EUTy+MZe4EJ94pbL65S=KgHTR4UOT6;GYhpx-0DoUS=pD|3B-1vo{L?<92zihfoJ8Mnt<MRCv!OaXOn*2v@mxGcS-{CNf=UIkZGBFrGN}1VAn30gVTo2B=s4>JRa9QY!F<?#b&p{YueS0RQa+HxP*Xg12ukh)$RYBEDCBu5%NSO0#a_QRiUGzX6K2FPDDq9g)5#kw?(nJfq|wDCD4=F^iK5H80~+h}-gdAfvCFo&!mT;lm>>9YPv!{4&Y<9~h8oQj8T+G_>Cx)`AbYy!5nzGIV9)T1Yd~YtJxBA#yfxv^GHNCMBjqC=*HA{4(z71XO$<*mZ1=<q%F0fK1_Qbd1pr@3+ZceiE6=gPyH6<|7$-2eNycNuNk8>Q-MkV>0l;D$11J~=sAIf`JZhK`eLRL@(b6I@d@Iz3Tiu2^aeEC0Ylpd^K%TM7L!J86x|L^hNyI9tM+L<Bu7lPX(^$}8!iQa{N(TQNB3<u<u8npE$VbS%$w5$W(D5JdrwEP&nnrPN+DR_9GGFU4NqEKq3uihOz=WDY<65_c`nrHF)B?Yh9;O|Vwlo^?iSg0CF*Ca?8D>E36620=zD;?Bur+Iap_wKxjf#Dh(6i=u;$Px5E)iIU36D@V--jbesU|L-LP2#au~06W10jGsT${)RT<&d4BUR$7W7;4lL{P4WJTHH$fh3%F2}F1!IcCh<g$_s(N#4gRG*5$p>U9bpDAvbTtqgQVANZ&pyI(iVUf(W`c{V%6VE)|RYi$zu_2=0g7V;o-jtxLX^lPN0I@-$gqBmTcp|ZvD7E#9;puIu|(f_d?3XYBD$4)lJQkJFd<Lyr3vzz<v+%|QvMUqpRRQEGY$t$YSD5A5{;y8{6UB*&k0f+Oi4$~ba(j-Fgdy>PDqS5d3V2vSWn;{A1vT#t4@d{VFEXEmj-(96_9{HIo0FZ1F#2A^^PWbPHw2FX(-5Alp*2%}nQKK$wKZr<Qn%D_KVU?mH18o$4aWtBEL^_0-tDYAzFvy&Tb#5<Tb4<UUbYaA2&=V15o>g9!KS>&!nW;Q$a0U^MbbAo!`yHm*{<fhcer5LxmcpmJ$y&Etj16vEain3W-Y11!&)wp7Sb61&r~Ur1=H0<??Gv>{=wa4DJSL;hu!Z=_PB1l>&*CD)?j?STv&TTk1xz4C^}Vm~ApiwKAeR0qs+>?YKmXY}RQHJp34pMjoy?A0u8SqH2O(#9r~JJbMKJQz-U+o@VdJ$CQzR4?M>AkNlia&p%3`~)mW?c)o2gbP!>%}?rz-QAvD9)lc)J0=K+lRDYigttPqzlk7zSxa31wS{R&8K-II++*G%Y>5pEK>1))9*!Qu&NoE;1kU&zWgZ3pe<*RI&v^+90Ba-#kW(p3<BY^~2A&tGj8byU5isSC>aF4kcHA3tYg^9%#0a$qFpqVI>g;UJH47Qb`m}hXm*E2MJ7i*Tn%OJjCd&HFPhik*`V#J7zG2UFDSnUidX=zpYr&vDiu*K?fVy{CFmRAi>jj0Zjg<5X>oReIxsP3z&s)r-E0BG30L!p<&(5vB?7{@DQe9sr4$rq^n}5`!)w|PZV7k%sEXk*TbtPD+?*Kqd>Mk`+Y6XW^A*N&esJANQ=xjlec9)LS9!JK=qX2=i`!<{}eHV&yf^9b{Edc03Q*atUwMBjDIta<0HJp19j`H)xx4N5;BA=X3e7Bat=~yG~)ZoOqK%`Z^eRN@19z&yzR9@soN?g3EF{@Yz7opQweA00GKCW<)CUaDO(Wx!Q|Jh=ATL5DHbSCtsjKG)7<!}hu&Rj!?gi=l|_~ov>iO^FdC)iE!Ez=c;2c8_w1Sqy<t40s;V8a>v-K@)imMd_EtDvN$2}sN@Ke#Sx}IR%q}DtUIoo*fkMQFdg)Z@LmHzA;nP6AF2U|VPMxOe-#^=XFw`Lcl`=S|+dme_Gro<rO?gMsuZ_aV6>}~_Kou%=j$Reim7;jA`BbxOAIb>rk{7Xrm?$mH5n1f#R$@)%<?X7?wX5meMobU&rem_q!VPTYQvk~Fhgqlvwnip^^5G9~<8L8O=oGlIPN^2M)tYvqED3OV2a|H)aGK|mcua-qc&U0@M*Xt<@jg?ku(AnWOVS7p1=yFUugRfp22thoZiuwBS)zjo@mkfD<gy8|-Ai(n{yzR#r7t4WI)4(^7)v}J_?Ifo#UJE~sCnC{=($#17Dz5UW1sUp+0|hgI~7_5KY~$B&p>+wjBPP2Ocl*hnU#wJF9W1%`!Yk&dU0l^ktJL|%nBF(Pq!<d7F|JfJtd_8SLCSL6|1sEUVDbqN?OG{EzZy!$iD+Rj@&j+()7H=qqS7AUfk9{2*r}Yb+u|mfc#9{p$5($G`LqCq!id_w1SQG64|I3+gB*%K~(Lxf35SO`glHKL->4Pw`ezZ)ZDe0>0zT{nah(J7-k(v!O*j4#C(jtFfyYAZG`u$WFic2QW;_>>8DRq@H4zZtxbXnqVA4B^HQs7@*uxFB*<ExvE4*f@#(htODM?XojG23G}C5?dkNG1&wM%xZj~!b;v6kPtg;%|21)5eG31~D9cY57G<Wu0La9-u{wH{eBLnihlTXm@%%>@4hN}g9)R}_cKfEW~aXhh=bv?CHl9UkHDb`;u?y;UEthZIYm@thh;`uo_`#YI1oCh2m=;XW^SUzGpmO>WT2&Zx%8iA|zG`-V<V2+>V29+0>fx@?_;GDdhL?99eb#PXI?61-Cfp{3h=7hF$pgpr}!jKaMXOK2(<~Z8k)%CD!FCD65Y)-jw;-dR6GIk8OOU|8TM({!EyM2&jO%JlCX-0=}xF~-rH9Nu>V#Ux=sDk_&_+~HL2YfdAzmpSdr4zMeVoM*sohhEmF;TOYGnfim20JyqsJkjP531?@{f}v4(u=9Gy<5)Seo)T=Nyer>=5DVZ`wp%a$AExZ%h6@Knvx%eYarWQQhw{R7JK@j6pL4Gy*<_IqB4NsFm}uQ^L&%Lb3mZ4=>C`%bQfJ2bck|8-th?y{xu*gbAdFJV=>o*@hB2JSlL@4Y?((TUnCZ{;gIGoY#?ZPxxoJ54g}-}o)TbfGT)QpxpeA+?3Ql@J4Mz?njS)YQo~jTGck%v->Y%OBA;oB7_L<E_%aZ*=_pdX0P=$9($k_3$X+(g1Zl$2L{{J~;pQq~(hV_Q3u+F2OS}QGnMs%@(mqAuK%YiQq_#H^+2(1MibF&v_s7Y^9W*ixWZ;q@Se%~Z{~B$^^e^Q9Pe@Eh(KnF4LU=9neJlyM6|gj#6y!Yn3{GRKp&}8PshC2WoH(JZJPPZ%iWKBFj!Ii9X!_kpWCTMo5@x6gUhc&giAE|IEUR|65fKxN!i2KtVC3X7#hc1H%e<mag!WRZvWRm^39VfPQH6PDLj3I5sI)>X7&o0Jmss|oRB-LHyRjlvrM<4D<K%_Z^b2P$57EmQT4eGPAii(_D~i!X_gCJh$&Kp7;!CjMX?;<jh*9#fDUTHEk>4e#M6<JphPH-)SN-X<;h*zcXcRgb2C(rD-a9F6^$D)sFV-vtcam@q`oyaxC*yL5PWF55h8nBs2dnJ~v1=O*EH3r_3g9fE;zv`hT!95DoP=4Tn(6K$NyB7dMi)HBN?#!e*AzoyIt??{ID6hasjGb{VaG~oeWE%R&?SyMQ8zdL7vp^^=C#!ki;nl?@oXoi;2!ZChc`#GA({|YkL}e*ZAk*M<oUF1+n%LY%kKKNi|&ulBoZ$wj|w4G3z{&tJDVU@^0bllvohZ$LuIF#bi5pao23(p@MfOV1%q%N_oJqw9y<mDH<ST|7L%ih5=tp2249)IUeo8T2Z>e8b2McQ4BJo*ilTws<<37@B2y>1%%{W=5%{SX%Z?qOf-($g536^qx9fV8RB;eSw551A56da5s6qmJYfb$IzJNQ7db=_F8YH(0|LOgf@|$@Jw`RSsB<W0r?6TgZw{ame2DKTd+suoA&GrQy`hmuF>D0I&e>zj{aADFkCa{_DOy5vGu@l%0deLr!Jp%YUs(Z{5xwR0FN#^hfdydiCZ|3dyoy;+=H&9}(5Xe|w!{I0YXK=IZB$V`rAXc<)+&xvlyf%C6IVl0Lq3^GGNaCz)=G0?h@CH)n##qrDBU?mpMSp^_fk~4IqOx&tiWm%_AW=r5(s8ueeym9R9Zh~aLEOc!jrc>h7j#+jR5iyq^v{EA<cW)#wt<?|F8dK+9!sO1?A=Jk2F`M_ii0)Lg-Tux0HW)WYCJ=Q_2*7)wB@I-G&P>@;-}NnqL1L`lGo6DPdI?-s-IvI$U4b`;eitm2c6+v2E1Q#3Har4#wCuXaY~|RO-h)AnleHeAwVEQd{Qd<%FM#Cz=`EX&No4n8~mu9f5HCcD?Y;>2`cPLe6|stELKs2QCz`riVTQ(nF|5#d9e_ZKnhw{7kFi`XgXqFpCZQmZ0I_Fn@F1E=H;)S8qlCIs$jJb&$Dr^@2+mIF=zM8)KsJv!j$j>KuR#CZ6I{UaZd^r%uFMF%oXg?avNS)=l<AM6o$8FHk2eL78&i(h7HtO$lH1&szGbb{sA>zaUtl$@>~f%lDD6$PWoGPMz~}6bqGdk3AI}UoqJHlA{D^tgYPeOB_L18IdPO(wgZ!A6i+V^Nz{6tg7On{qDA^EMQ43Z#)9}KExZL5A48mXrZ1<jro01H=v>04YY9g(oQ_l5@}n-{Vk$&s3bn2IINelQ@8N#ATy$34dP;d6iS=}HC|TnMY!lcgg9(Zv;vusAcyVlAchdn8HHH;VL;k5l&HR$RXSlWjcBjyDRUHbdM$p-~BxWfV!v#Y4s+;}SIIk+whVI~rDvrb4PUQrM;D`XpEseX}rMa5=mhQ~(XPDIO$<CEj;u|1A(wuxPJ2`DE^5{sIe8x%3s7kd!#owkT8pVIt2^E|SWP|ixsx1)NWHE3W(^L9!RcWBOjlcjI(u`FjWBco^e;Y*s<!Go0YZ&&HF2~6xMjUb>iySOuDNK{MU@hV|H1t|4AZm=Ry(iQx0W95foBOEGf0*4E@jT+uLt)Lyu=m&xbZWiAmqURe7=W9+L7kO9zyby4utcGDwZt;JVSfHkhJnS&6UGE;f-gU<N$?%5xNMlZv_J(oL-bJzi3Zo=&R7IpFsp!AG5b{fKZ9L<C6qD(=QJ$V(<4xV+<`hQn)pC-I~Wr)qBf0rX_Ej_#drn=$AX$Oi%EE26=(<xEY{VgRnqHjF*73m(Dg7%q(u}fVI_N3z?`W)GQfI;&N&RHmL+82c#OEi4Z%s~)e~i^wT4k`)swH4J1w7*C?(+Qp~ulb$q5Nj377$qjno$gJoz-39i{K(N|$rQCv*b9vIr1~!c!D9)Z~<MlztY&W(i(b)0)fAP1C>uO>B2O)OzMoOFsb(DLXdnQt?KdMzLI>d$A$qfbY%3*EPyf<-lw(O-UPhVr>(ZcdXI0n?EV*V;Jw>gtA-2;8l3s0MPI1;qQZwvh^S#+QfttCnrC>O;E5Og_#$SwaG8?uB-aszt-s(=94Oh4obF9n1NNcK{;@#a@h*=rLf37Q!-X47xxbJfe+Xy6r~N3Rj}6yYgJ%GVz|%n?4D5DhD+I`P7Af>e0`W}L-k1u^3Qa`ul$XeCm3v>76-i}uce-O8t9A=J%^m?sY<TugRWW-wdbXskhqs*l_KO|F82V_cgQ^Ohc_1W_c?AA@Upmw4^D3eDr6+`#0)$nrMs~74U9@prq*@zmD_8AEPo8B?lk$<*xS4Gu>bzb%&nJwiPl(%G}NJwqJmb>j6^a7C#tpx%F~j`4=`|BP4$vPlmG1k$ZHSLZt}$ez$o^Pj8P%OOy}+RUiuV>z{vce4GXKyCm;+<Pq5Sg@;N}>9P-{6Y@y$k6O}IN8*dy}kn$C7KR_F8xo|0+2u!e~WmJphFSXyg_aN*%nEmYd+v4ZMIsi-WAsY(eqhSbPI({a^@L>8DGqOlTo*@84pGI%DAptXw>W7M%I7&mw-`{@)Jpov6EDrpG@23@6;A=n_6kwb?DbNpMrJ(J=i!fe5<3{lURp$B0v{b<nvy+!pFt|1%r_=QNhQ3$lt5tJ4^Ds}%c&Mxu9dG+C@&TX8;+9u_VFbGmB13>NDOVhO#?RmTUs7uPY?MyD4TAe0W%tovw0t=PvVh|-WC9>LJNiqHzY&7P5Xz)w!2gea!-g6E@8w)DsU4ntAIdv^VuW7{c9g#%jQ3uREd`sQn*CDJZyE!6X~?5l5XD!mEu!ZvT<*PTJm2@Vy*|`c#c+V!eY7MIyUrY8IVrT(x+Tbe)?C*9WZ(_G=)r)-<;@dacyOJ~<XP60<pLIAtNY*)ercq&J1hm7S>AQ0BPRJ!Zp_kA*^i7-+nN}vt_3gz^r)3*isHM@^Hll}u0nsxCs!VUZv@JMxuvJi-l@I4D=r-chjp<4y9+A#grO@V625zjJFLiyJ1Tf!k`W5JZ!&3J$2qEoRgL$Qdzu(=Yz9bz@V<$?c_g}~=MbPTvziE#Q(qL`UB>^K=XjFkB5d7p=nyF-&^M*OLE@IF*C|Y7c*fL&uWrFtW@w)8rl$QkYBZpLS+E?^r4LVlpIYn9F)#tvo1K$Me1|>-RB1Rt%AnwdoFD`rPpY}~S8TD_<$dLIjIs){V^H*lvCzB~FGy?F()U=5*oOhT0c8<+x?sdVL(2t1LOJ`}Y31w%A>XPm$zW=s_&o);)@NHLIb$OiBL_N3vnkI7i(~cYH`qW8*>P*Q73VP@-i($)Eo3m+d!(C34$oN#Fiw;3`mP3NDsS$C9X>j0J?2i4l43|x0ZenJK5Jn(hYf~!XZPH0!#i^Z$a&nq3%y1!9-@X2<S<@bYt_c@WY2_e5@%XXd0yS*=5g?K!Ijn_xd27p`#c9DK#@3z<ZJa5@Jl`Rc1R-@kEUrmiLGZo`!Pv66`<t1JhM&C_?29Okr?2;+OdAK^i!=T96^0Hs30i6hg6EMv;eI+M<ce9$K8d!VNh`kc~JsErZ-^_4bYHS5x;BaCZ&@c1U7WKQ;9+7p?&_1hg#ZNAy@->5Uz9w#p5vRo(N13dKCQ?FOXyIGw`zsCxpsZSX|+hmUp10Sc`{x46sLFrKqc->rzI=tz76Zz2v5^vg>Z7h9NRhR$Ki5v4sP%3_Sj}mPe5LYZ;emxqSpyml|m+d+$Agn<bEID=HV#uey_=uk#}fQlcA7!jj_K)=K}@4qklwa7Qf+wCuj8c^*MJ_WOo0OiGU(sv3p&Nlr%s9JT!zd&3h4?9W{yiJ-$@Iag?ayuf7?-M-TY(MvFoU3caTAC1rm*?6Z!@EbWgzeX5`$D#hmd3t)QQ$V{K6M==fH>{*Hzs~~pX@Pf6qk%_Mw|ZPS0xpn&9FFgtMzt{X{y%zZlSmQWg-n^J(4aB+eC8T`Ri9TC>XgYvVmu?ja$uJ5c8xY+BChOPJ12#u1h6NYw3RsXi9;D#@~impvy7)ceR|j=Jr=WzsXALkg0Ph=3+AKBF2+GBY4F|uPN(7dKB6N+Np460Hln=*m15KRB9$~UR`sZABNYp96j|k4qiq-|B2O8MAU0K(S8C;e;Xpw6dSYDxGXEtk9~_>SDP26riKU&=Mvi)#PalJa*)5<WG6=|u>{Uq%{ibb7p1F|)%~Kf<1si1$>lVcv7Q#=7fk<9EY7~cOQ9Zk<a;Tnv^gqfAf9<4O3+h}FajEI{ijKPye}jiLniChO<4F*efOGu`Msf~NB|xg*oW;y%ROBP3{}vLzjpS;OP=HCeVKU)Rv+K!cCGafVP+uwi0HX6zD1L@>EGj>+JY?V#=@Ffcl7+L^EbX%)L;U+>Hr5ES(p}|nl7p?qP8zz`IL<vv5MLIQ*0ErZ<VBF#dlDwtB^~~oaYTikVNwm)VTn;tB;@*LvCV%80I63jL?MY_3>|-gIKwmxdhpx{bOx4x30TN*#q5{*Ijff3BUl59MVwuh+iX56#+;~wB2N!AntaA@2I%~xDMdT&%TJG9)`Ubbfq!E;s4HKB2w>Vi-p!#<yJ5NGba-XsKlsWU!F(299Q%!FCz-tV`rZhU6y5_@#j=%`+?p7JfI8ylw6^zi^zr_VRci{tzzNit^ey}%Xh|;=ipC1R<oKD5i-D~zSr(UWxB(U}qNX>9Slh7T<)<JF1fitoaqX^8L)6u9v#M~jJa$tJ^x<jqOY3@uZ%i>w@(+F(pIYTd308!`=ZxiT>cLGsqvY0_E@}W$z#uUcs~}ck^<9B%oBjkAE?7b3u&bSx*R`7{zUlN|dE}vqkH8P?2RwYHCQ3qMxJR>K3GtK?QC#|Yap2`YAyfC6hn?dp(fE(*g(8Yz>9KnKTY_)lZ0L-Z)T`Se-esiCl(O>(kMa7l0i&V5292b12#H<{O|F!Z!}*kI{Rx*tbypv2!PoIy%zFilh=j<xZ<;g7{Bm>oVORMi)#rJraD1;~hKsVw6P=lmsCR~n=B~KN?NFj79?~&MDcxU7fjR#IBsR5Ma+FAS!TS7<?h1_#vR!4H1ei*!X8Fh0-y9zJ7(mDHNbPn>D5et8Ea340bWqz^luwJdCXOgo+7<EFVu2L}MgLRuM&A9e^JTR91d}3oF&&3gPvmA!U^cvWs|Rj%(`|V@&bCFK-;S@9%ftoL`PKi(ZTTF8H3XOq5<tx4CZx})Xasbi1xra;4mX{agPhzH?xseeE3ey}e2V9-iV`v2@+scGXmlXKm`XBh`z}=YcuEN`$*mFx3W~hEPB?hEPqXuEr8F3RLrj4<wxqslKnHO<wZkDb8ht6D0G_5*#J95ieg&A-n%7pLirK^Msdz*DNR~XBcQPt6<WK&KT9CUUCdp_W4qoD^5~eyup@;tF^C!TG?<y_&CN%iZ=SaH9dF>HM52+nr4O5oe0^HH7y$;huMrtF_9VVy4u0{U)`Hrki`FlqhMkwCTikLI_AMJ>M8_lTiH*Fp(-B%eNs0}il#eKq^m2rns{{^*H%+;Ad>Z3w3tfv&FQmv@os1&(h+oGyA{=ra;FEomc$0Rp6V^=ULl21(H*{`vgd4u-r56Xi&RkWffGvd0qO1d&0rJY^!kZIhO9P%o>mx!O3Lx#<X*CMxfZrpZCg{dTpoI}7gj)1;uennJFgp$W1jhb)4z_=Ao#WR18aD934I>uSzbVF%4Aq+ZpO=Q$r2`0szn2B-x`iE9p0%zs=dyv)%4G}cpHbmYQl9WtbaLq+k(B+Z%u_fPyyN<|xPQ9ch|374C{UE4@x?^_lo~2@(#Syc;dbTzi14RckT!&u?DaYd)i7&-_E4z@3r)B9<AcxoJtR3U6J9G|Mo>^9?ABbE=3k6ABqIj;Nr*bwU;xo)0UsfgoP*eXQc42d2Vgr6u$1)v3nmrNnEQ|%g`V)zFs364?lT=H1*X*rxaK_Gof!xH;%|YPS<K=QoS)pgl*PW*}=NIm3pc)2r!81uH<U$Oqj^-^sz0&uLJ7*~s!1aL=nhZ1bhXpQX8wwwt^wyAe>Ax766^j}P`UZD^UF%@%M}uD#Ag}{9_NXR=KH%sQM+Sact7V`tt@MuC)_a6#z=E(~tXDmBYG)WB#vZyyfPrTTVnvq|{#3LLSazC@1Qyz+5Yal!{l5nSJzxnfcQ|bL70`|(y?Ye#X*r8I9K2Ut$O|wu-sA>!?yWKPwS}&bbP$n0x4_w}&BiWPRepi(M#aLsR2)y<abnRE(`=1KI|N%f_XMk}t*-dSTAk3M9V-_Xv3y#pUl~T`d_@Z@gg^l{8Tyu(-XmaMQ?sm()|+~@OAh-q)G1)(4FfD#U?yw=D_jB69s~{5n1Z6MNR<h?r?{mn*$esS62YJ)-jxJ)%Nwv+7KsLR{`4|wmni%s(pY+e{bJdCYzEH^FaY^ZpP~!P<QIU6h%fRr*20C~!&$Nm&H|u3zO<PtakVahDg5~jJXTSD6(qvX-th-;BytBU$i+POR2x0Yuo?B8HM(Vo2^%%B_*9*$n3Uev&)(*w+5T68^gt{gv#pQwv*$~SqKDY;Ss#s&#E%tmhhRfG77WZ-vlBt5_|ekceZ}tQXE4nV1kFFYuD#sz%Gbn~>fkr>`z5+(5uhWWPgJ<C8X847ut8zpp}vgaX@qV`8%R>t7lQFZ8lOx21*DB{AlW`}37IxdUl6Jli(%+=_~XN0DX9AwL*QYQNWP!YTAw=M12Yj=GfX_4XW3c;L!A$pO4J?rDuYfFC(eY5l|5Ag_N}Gwol_LdX=1vIS@k_zjrLVR$=w<VFa_woy|^EG{$=v*|IbLpcqBap<7~!ek@*H6UVHX69332fVRw+Uw$T^bbO4rTA)Y}_7!HpMB}(B8Z-TL+IES?_vcf~XAUHy$iPKd!P>Ikq9T&z`718d*&-PhPQ+;M+fDV|Y6Chsq(zfZjDK`~KV1pRg_;lfLJ<+dg-8T9vCTrIcKrHl4Ms&@R)bILByvD3Yuzt64CQ@22p_Rb(5^FtlZj~-(Qr!c5tQCDoLa1gYIfqap;e3xEX<*9mQjzO&1{h*W(o7a*d(%7Dc-p}#jsq_$LD#8FjMm4osW7Mv?-obQb7wM0Y_f#sUbVPst~IvevOsMcIOjLshw2jfo_)j?_Z!4Q0QWfxJhG?BdP`(MlS_+^S9aYNK&N6bSGn1_a$!fz>t7<`Z^5zc$+=hD0!$wLbEo%ub;sJMQxtZ7lT)bw6z`{pxHb9Ul7)Vn`p%|*L9<|24x=mSqlVU_LQllL4ILG2Q<yL;gST8<%rD%|h!Nb5-Tb@?Fd+B)!8d^U8}$Lq3sE5Coer%1-_)LA)$1s#Y^)@pttW~}D|By!cLp+8rA-Q_C;h|>atYNmZ%n+J=C%zsO|C9K;j`ds)y8=1a4HJ`J~+LG+~5Z{s?P%BVYK5I*L1dg!A&kJYZmRNxFU7W7ibn;Q5ieuzTg~v19_G#g<H={m~&aSH%XHB8H_C3zeR;&&``iFQXJ03$q}1Bt#b@AT)6|OH=}f~z{pJi6GI=WaRNo?1g+__W?biFnr1V5;G9$?V0i%ZOLzy<EhNpbIX~j!{C_z0i-Mb<K(`Ng-+KbQl-uY3XL%Zb|6AOiLVT}7FRRblGIRf?t(2BFC)U7$KMzGqzS^c0aBWMTbB=eFX?4IRyu$jDMU5{9oO8TJctKSMy6Qnh8DoR5Vnl#+V}oL)r$6CMP~mzXUIKtM?waz*&+brOgr%DntSkl86V~XbK|f<+WhZ?Dp7K!uZ1Nx4CI_RsoSq~0)^q9kYB>2tBhTfJj%k;fpX2uk!lcV~QCk(WfsF+!5?#yU0!$?))SN8|-iN21gI*(JReA4Dao_+A!SVG7wnU8-C8$<g0)u~NkrAwk#A)7FW-?Oa!BlZ>S|0&ammwW#O^R+|kl>#<H=eu<Pa6xK@oM`(Rdm-+yMlCSW-3B<QFAc?qOCM7n|9H#G<CRt98v_~iNU&58m*eZjO7AsU+_3HD+3ITEXy4s!Olh6iO{hZ<PCVue_;RiOyG%oZXZwAKH6kIM>eY3*JvIXxMhbSKDSchNF+7o6oFO-zP>5nDoC?tnw@VLGjYEGYjTPYhY<WwE7mPkqrFo5rn|rN{6*yB3tYe9sB8GSuA!=I_;D#eqlUu<3pA!|jc~L}ldNr!(n*X#oC@SG{9Er0p-A<NHFIquk-bGxma1hp5Cr>E`W$g+$r{y)2)t-b6@iqlfa@Kj+jDl)8X?bcnaby;;2>C`+r?&=<yUsmVp(k(L=${UL3<XBGId39z11f8p&>oN?hOjj+axenkaRs9g-?Y}a~2G@_q0Yjcs~UwnroXBDsx!i{_)23BjS+=N+1&xPL%Qp8mcCXQh>yoBRE_hEH!DkCD6W%FF0}hdSTRF5{^~0cuuj`uDEoJd@Nn^J728ujPC@f!hb=r7LyN9Vw4T~V_@V(2x2`lqi4KdAq9%AXgSnD6u$h7I=B%M6>$@<Iz@K#-a^U+Y_d)wQ13<MB7W6JNx=qc9&M_2C;ob;3i*dOUu_Wd-WI`HIokFP55e_KoG6Qpb*(WSp~dyM`5G5%Qu9$kLRg%rYz<_H+@eFWuFR{Mn_L~&z+AD{jcxp8lVt4eCGN6WkNI4bXW7D<#_q~wNSI=K>kO>;@WUnpfvpSG68F%HfpWMG)d+Q2(&EGoa~km%aATga6-4&h3?SV0OP#mDzq0!1*R;^P@4@IT`be?>(ZI3l+{lvnV)}^w%^h6b1Pn2pQ)fq<F{5v&6>+C@S%xrxVV6-CkSfo?(L0w6o>6BFv4e+Oe8@A!-#Ysoi#f`rRqwp|(4mViRMM%^e{Ew&g({1*C9-|eAfQFjRRv@)J;z&*zhv|zJLpIQ8;CFU4mqw0Wut@(@QxW46iN#i?A`V+QC_3to%)719r-q_XKg5Ov6IR%mYCk1V+?#deGr_!u0!_duUT|<iDaOM#9&b59Se*%{pH6fA`@5X5uyMgu5OH@WY8iP955qfzlurtM{I^^PKQKp(I0e1_d{Sf)4N|a)0?=#4canm$8pX6$mq-11L@k-fzkauf2@dT?i(W+?LiDMbYms*0Ov`l>;Hq1x?@YXg?>217`&-6HpK(>jG{EIe_y(OwA`zo+*P*X@#MvgCKmA#reWHj_k=&S$)nxxlFqj_Sis3;9V@h1Vg!?yPnET(h<umfPi}E=%l}-Xafcy3hHlvUf^3_mYRn>$s?8e9P6X?Kg?~LS{<`3@=bg7!F1W<J_<B~$vDrwFV`JXdxSR%HXY`I4;?H=}PZE?eM!_tgvEa8s2JpoZ<U0m{bI+&5o)D~m2WG;&`)32KE#S?=4#-+dWI69g)`4h@xNLNBFA40Y(~a=?nBn?yIfgNDJx2peaPH}%9BZh+2IP=W8z7?|@$zgN^^{Rno1cAeKeZCx7GZ?-3vH5vuCXCAi4wIRVKU;wU32TdiL@HTkK8;aDKk+h(}kXbVMdh#EyEJfQXuyM-w=_Q1(EJkUbZf&9x{HwJ34he9+VIbSLs?QXm#HLa0+LH`(aK8-5UTRs<cv>$_TOJ`|`!+vXNQ}Bmqy5er`5lR>)|B2~HG8u^<5nMoTP=9}HAXL@r({K84UXPp2RbbkdsN5jJj^-7F@$eZMc@NqhumTMP#85+95W>2`EtA)o8F%Rz_&Q3^pJPWK1Pn(YZTYgobuANG+%n=`32fnb$%hI=0$n`k)an1rdaXnoxgYxN%r&6FVU!${SED@}`eGOF|smJrA};SRs7<N`dzg2Pnkq?~;9nvZZ(R?6pyyO<^P7uv<eCT^4M1fr5PQ4eg|vQHq!65(<r#r?bp&DJNL$oVE`#It;`tS9uQn_B4TI-vCwtdpSa(zqJV_cI(K99(z4WOHTselJ^VSebb*3^?p%+rdIEom0vnS5Pw5j(HH@A?uGk+2`?P7BR5Z;wHTGZggd((F%!pTq<hIm9;UykssWY70qwxgy<<9nfQ}Rwz>c^9h&WE;au)S;Po$u@eEr#PtgH}Lf5TIG?mMy+h%6!kq2n)+nY&qAZ~@3gbuLAa+hKaq$VpMP}?yWih6=;YGFsJ)YD1%GUGx!6*i4%eEy~z6;1^VRapl9L13{~Xsw_awtTCs?j~+07$<;-(*Q;QU~wI=!L?RA6UHDM-MlznK!`ff_Krj+ur{G|qWKReN*pTR;;BnN&OE`pw@eM5g24s%A=`^%IFn2%ZP|&SVc^Zn+<RG@$yn-A`a|xc#a$%TBO1DyTL6Cv*a-$r&%V6~;J8j86k<ruKVN4L(O6)rIReB%DGzueVb?0)FN2M5;~d^-oETOE9G*f}=P8J$W!Va?%NZkZalJ(WVwN-6`(&idB>u3_k*O-Wbq>;%^3As;KH#TR$PS?@urO{G^d~yk*A4wv@D5~S5~f|OxTqI18DyA|@4zLDZ@FT}<ze-3Q~)YVvg9FtT*k)@re+{yy-FRjb-onZX;CmJdGjYs(!6)>q|Bhu<OhQnIXBCWr7lSQd3^t>wC}vVY*XX+m&~X1d>1J;G+td4yA4$`1+FF+BH_W%B4ElQNz$_9Vn>FR8-l6@DmNa52%qBt=OqRk0@Dd$G{g?g%&Z6A{@woeFNK{zG*LwzB!ah`chn%D<d+^J9#ljpQiW82*X=J?IJDe@GMKpcR*sUUx3bobyHbdUF&@hTAXe`8?L_jM1O`EU>&Qb(tjw}b&I?YKwQkClSAg6Yr1pw(3-^Vr?2a{+^);7kv?=W57`?}pG`RKDf^wpgPW!+3CD;K3$*Uy1D9@}IeP#JkJV1f)Z6alhn2{Siw|YLxVFs&t;h$O(QNnF?`*hyyNk7yQLI=t4O8%|X{zX*G>pBTqf5S9K%vaJM)+~L})sUg3c=Nk7%{~JRMDcuKWDOA2MuBdQtaj;7<|p*u1*_^l>>91c+9h&lg6-J41-Aaw&Mh0ONB|e{hd7QZo$9v2$nI^(we5;O)VL~z-k`1I_rBmW&aDBt1-%&z>n<9i>6x^X0C6;sg@RqDm~MfG(3tj|StDMWbaPP|DujL`@^1ZHziTx|ccK5I0@LoDjwhv&h!<+ij=*Oe%`zssFMoCroq^5?z!|&+uW_S>eaEcNu(Hs*1mG;JV5Rn=3dzXJlg|*o%yq`}$b;N&PY}x2b*Hj1cP$Ql^J`CNIA6~0Id(vpu_k%H%>>X@#hUR8X_ZQsWjBKukcZ(Z{a6?`-OD$jEAJKP(6G)yx5#ihWUPWJpHs<E)?F&vmpRWN+p#RWRxDd0H-T=uTZQzMyD)Q;Q98F-Neh0476RHajbvxmT!L1UKKpAx`R@!q+XNzz?Ao{oT?}b1-)1)7O52XkeoTPFk-ijTF~3sH^fv&LOm8A=-nDD!`_vU9lPvRzSaF+snvc@kQ~t!44LW=f`#Af7D`24_GY`S+?%N5J-wu_I|3Dp5BCSI5udYFxQ3x848bmq1V;Fj^bP8(-B+^@vyTGr*b-jaTUAk6e1ib9t!w_(c{FuY=6?92M-OMujw>ZUXp^<h05%mmQ>Ouhz)PPpMPsb}ByK#T{?jBtVz!-%Wd?w!&EHp0Id1hrMr&<Apz|WG*#P1T~O86he!6S<vLqR8BjHs8=x*P=7f!I;@A?_$<g#v5YdB<i!2nZmi%TZ={W@^4E*fDljul)fFJyR@HHaNsr8f>KI6TDM>H+kBdOY4OoV~M5L_yN!nNL*%+r<0u4mKS!5X;Cu7)PLW4?P1~Pz`A8UP17M-tHS_4l01B52odJ{IQx+4r>Y2Q0{f)=+xp`4y2i)LhA$!F7B-~*Z{#^|h&;~H<2GMil;uC~ej84~Fnr{}>%69;bW;eiX5ReO9uEo>G8JISmpx}NE6dn5CxPJk0X_U87D^sh2Qt0l3a}@WC6rgh{&D&zx4I{?#*tE50&WnXBxCHchO-5ia1tALibUA!oSs0>Xr>mz2t1oi<VPU_Ppmm=ZLD}2z&T9C@o+yw3PoNR=5{ImMo^jYqM{SqiSJkO$IL_%Cl9Yo9Cui03t_s4&cZ#x3bgw5zq6HSlo*pgOO{32V&=*lmR<4gjx)f~{a5#!5S{ne3yP7ytu8Y}Sif0$D(W5%>1Q);wgYs*YU27&Pz2RDMRm|bGh(}mZZl%=uUZ2PWT`{TFKECX%|v8ZP4N`7V^#yD%q$D$=Zfz3TvU~Mm4-!h<jsI*J2PKq<k+;%#qXwK3UAnOEOyuXF{747&ARG(!$XelPOAeNUHYE&6yD7C)-F#+SEa%&Q+TZEI$6Jq!RFQh8?QoF&FON_6q{5weZ}L>&|$;|KFGiz!}Mj5nu6jip>u`<w$ggMWEw$145exZ;0`)sE;kDyluwo!EsW~yc)C@hEHwA(-PLjqNFFHU{90l+@xfcPeeS%9iT)=d9;9{z)qu=Fk~bm465saoGn!0=@7VO<G|O7RRV?=C51p;?K_m`{sEd{vivPta?#aerK;u{QFateCzR@Ix@^1n)+Huc;*S}=d7(B<}Gt~G0SIymATNd6huxF5mqbgZjJAS9h?=#Mck`JV6IESQ$Zrc&HPF9-(rj=nCRund_QHAAP>uE1|S>J1OT>~qIf=WRNSq>fYPkCGXLUe8I20ojhkeLK|>7Z%%gZNpd^9rH&SG1R<L-l|iD71QjUld7-Ua2^33P&>V)B7sqZ)V<#5I<cC|BH%kr@-8KuR=vJY<Zn4g#OM>4#r)5cK|%JP&Wbit75Sg1ut!_tmn88mjw6u+Qia*Zu%;ifM8N2w);y_(Gc{Djl}ozAVaVWK+WXB^qGGF$_n4p-k^*S1SQL@JYd(K(4L_7gt0`_gI$Gq4&d|$kJ}%JwiRa8k&ST|exyLCnk`3kwCG^t!G>WG^n{=^yVr_i_AEX+5~%1#D=hn*F8L9jwO<V>=3ezl^gvsGs-cnlFHH7omUK9442;>YGsUZM)#ECaU<fZw;$7r~h!72W`EujF1Ku=CnWHscH28d9Ex2T02IwJvDodTsCTQ0;hgTN#W?9g<xJH=5>?Qq&cGg8#NrqCrw^*gDPfp4*e96Hn;nmmnG{$ugH5BGsb0v1k!WiIuFu0^5&6zCY$`1m{qvIA<jVeI;11oSXoO>+|sEkTH*YByvD<?^ad>j~lZp13JQ2&7&#oq(S5<=8x2UY-rVqm`f*e*OxS8g%dW1UFLz<*sT)dN9`(Q#6h$9afP5#FDd%#45yZ5}~(ry6WaO(FSKp*xlG@$Fi#ENG~#PJh5xH{Kye;ArOc1aEcuH^MDgw`#Q%I-Xz8O$&R!6!0dEXI%`ql&3k~j(0rqV%r{*8pY;KD>0%G@%`4?hG4&6zHKQ_Z(>1H<fMK0tPHRU6_r_1+civgv3>e@Z=`Ke{RWWl2U6%KI`4UNwloaN`bg-Cz)+f^t9T$@Yj0GKcipprgr^ebJADw@RUso)K4>v&(|@C-e+yHdoZRr^PLtX+IeINa^K-<&vs5$RmVt88T>3Z#7Bq_wMJxjY-6JZCDI^JE2QKs`FKX9`eH0r|g&!iuwoqA7SVby#^3QoeoCakuTq!OzCOJK8JpOMdrsRxfOv~`)v|bUrWC)Jc4RJorIFnr&cxq$=da1bv=rJnGNm?;~-?uhcR9;JL7*y4Sh7V0~NnN}Tk3~6=NYY6#W*ZfWdM&JOdAXb(ghhE++J4i;jm@tvDyj>56+pk=6{Z)O20<qs&qK2lD6s^@IE<ASU#@<q5f00jXGurBmx~h_(^_y@_PsQK4aQ|WJi|96@}$pz(c{0dU%Wy7vT(o!%aEqf4IsX)X?vrgl_^`jD}K(XBMSE-D!~v=V`l^s5(&GnKN|L@9D`|d23MZf)S|c1{VOk^8lbu#Yv7t&O!<)(eBP=lY+8mFhtlkA!qPNt#r$fV3#P$tPQFDnQh;V{<8jil@6P)OVKMpctd$zNk1~K`w@Ze~%L8617~Lf2uI46*N?Y9MNm9AF7$i``Ca?L+zA>1MdNH4TIP2Z%XTzVCL(nOe!f}2Tw}V&s9UDcD5s{jK)IK1`c5gh_szl}>5(%9uV^u#1M44~nYkRn8OMR&L?{u5mr-gEJcPGPR!PttG6BlS26xfS69;w8iSDs(2#uXn4u&Ofz*xG5Yk6st0ph!qCgM0nK<A*vBsE1LHi)*k?oal(G9>h!B!@sviA0IgKKIFpc>q;4dV4Xzu=w%>~?Pzm&2aLx%3Eqvc#w$zJs(u1;*)CbNH;4rMY=(C%>A`D%)n@#z{^L>3gA`Boj(^LulwHl$GHR4RJW{C{^8>_|Q%F9lx^#44MXn`$xql1~v_e2gG>R7q9@?!o8DqaJ#Z4e0%4{Vp)JzV<78I0vW6-*2^9i+vp3s848$TM86({V@|JF*gE2G3wlqQD5pY!j%YgC@2^tx!g;e+W=;@j}0z>~Aiu|VB_2mj8#*`%0fa;kkg!nykL8vY%7D*b!w@A&ZsH!gOS+Oramxq6Rc-w>b}T`c~Z%;F)Z<@d+~kI_y2s&#LfZ`cJOo79Z%)hV*YCy(p@koUhC5e*8{)HS?VU*efC<}dDT*>ZFXht;Hk4Yy+TW}owG=Lbi`kVWXsA0uTN>$wegzER3{M^9>krO-#c>@AIh&Q~30G|QtyA+LZ3SEKJ-JL&2Bl?0gX5(iktB=4E83*-Q9@a&eOLV}TcE4*jnYRPqKuy`O28lNc?L^P*?sR6G%ybLx*)4Awy`}c!`p19@C%QNUBk1G+IGpL~-_eKCbnZf&_N;Oh%&BC7zIm|t5UG*ZNE?P(T_eCEF2{xTFm_4SjVA1EEg-#`PIj_I~=k*5pX8ll*2A`Ft)Q?4D&T+*OV{$V&?m`!VkoeKKTdNzyz>h%Bk|GKyQ|WD#R<CaKxC=g%{UuC`bABH#W^mYM1iw$Bh5!Xkx=QL9b1?9GV3;ArDPj)k=?v%|An<~7sTZ>_gL3pf>g^>u-12_84zzP>(abQ;80+f;$<~a@B3i`Nn>cQT2M-)(SMSy?KXU0#NQr0v&k>+3Nt`yH))HqW>J(ojp=9`^WEqJ&{s1-cWsjJR0`xyt2OT6KYh05O)_cO?mOOyV-#w|;+!73^{MUTxA&-jW8U&0E$wZ6osOVC;F#p{%oXsY?RPe;)nf?~gMMh4hK{&H75^$4Pdh3RmV1_(Bb=Jio9lTd1eXz>#0Xiuw-4ae$%%>SYg?Kp!QLMAZX?B@N@fn<cLf`9k5&kRN01JbLhh+m;NQTus*;&O->s0l8;cg?4Cyyl#jMMKRG3Z%53v{i@R#3=9GNh2<rteI$+1}VXZmw4A6<kYSeAYQ8I`5)TqDi5Nj-Ix2#u;yua{N$BP%QZqMnVeNwz=0m+DuTV<%GlCR(Y6spN0v>^$BRKX)45D-$8JEW*>_2g?cxF&k4C8a@rRm9K>BiWG1*+a56K4U^^%vK&O;Wami~ykR0b!MbDxHXmuJIW7-wU63DwICFH=Xz`qo5O}`S%^0_4hD~I8LsC-<S3&w)osMMRU&rB|z5=Uy#PEG<pwhNq_r>V8rsl06eGXiaU#+%0Xrm9!CJMm$_c+q{eBH=?WoaCH6E)7Uq;r97M44|U_uqn|>d{)U#k+kMqVAw(X$=+!<+A|FcYuhGb(K>DkSLqMNBovbe`<=(AsN8tnwTC(mUxMgA7UmGN_lfZAG^|Fj5@(vgS_DqXt=6F;*Nen_1h}uo4K^?(-s=5PA{ewTb?R%Ew4k@!m8<NZk{~_<l0^2BTr25uoJ7u_G@iBA;51lFpqmVrtO@OjMU{G42f~^Z-}p?-u>qKnz1MDw_x8Kl1syHuO;Fx|`{W$~7e<l9#sOE|Glorkp>ky+)n8G=J+{7*X^vuDoCGohleiAZ+rD*@_^qUlzCuHw*xcCw)cb%{&>*QIpUEh;76~-5R>MRGy+K79JU<im+06$W99SddJfl&8dvvVAQu_=%HZ4Fk4Fo<@b6^Y%?)Jp+0@G#2Qr$=_Zj3Tp?)s|E8F3G%a~r<-rvv^AERB>hb;~Lsv^4x@`DImsj(K)zBoBTsK1_$>f{nOD1r&(RBgi{du3Ag_!Hi(<k>M8U!Yz{S?S9)5G?;6VH$e%vVpnSULw-oQ77*Qi)$N+8<Wo(zQ}twDK5q=YVSw2XO(Ka0%C(%{kIZUMZw_+By(c!Q3$kxYo==^P#B{mcrcBixxZ7?I15hv2PfMl24e3~~m9ggb-4-j)TJ=LPTh=>$!Q{0p`&dDh5*z$db90{!1`ANMz`&FVtP{x5UfZ!xuOeRvz~7q;fOrwC5syPcTt4pqg26g0or`(Oe^+*gWV**O*_*4X7f~T-HH855$Dp;V#T{2Si>*p%Hkiz!hRS}1Ld-~iUTLS_83nFmzgH=#a3x@*X56XP+7(wPL$atW3JU)L<(zvW;gG$hMj6d@1@=q4L8HRg>j51bs5Fz$B1{bssTsmO)0u{fme4t~DcaXkF|q-A@!M-iBaQ=~egM^@cAIy++cdK=;UZv{3Bf0G*7Zvt)Eh0_VQ8?{Ov8j9S@`_(`*Fr4<iaKu%a{OMc-}e!ek``Q;aIM)fBnSm^x#xg#V+{@DsBOF$87jip>XyGjdEM4eSJrr3DALC$y0e~bUWZ^hh%v2hyxq5G1I=JgDYgZYJsACq<Qji+JF&5pGtua<ZE-tudT)IE9D)!qvn)!LiLU8(>yI8QkJYUmZ7{uRAg>T5=Uud8zQijGV5k260-7pAghk!{j__{E{<5??&*!Q3T$yaG|6&yGr-ounVSc3m8=`>J5%-H-e%HFj=t&)^hP+Ej|VulW8ZS{^_VZAOpXb!nXz-V@SN>+&D|B3=uOaF(;4bepD~Vcl1=DZ*hy$cSRGX^x3O8IBd8a_erUpi7%>IvTAl|R-obj>Xc2fhGqm6lr^9O%gtLeO;AZ2AmM_L+HXz0{==X)Ql>n`CS)x{=)Z>F14@U4UQ4Z&$ND*U8th<H^6|Mz&>S6T!c_z5px^U_J`XS$m<`G3Gz}ytDo(-X5EF&!(x0k)1JJn!-BJ~tIE|$1#nDT5nqjUy!xS%v~zch+UN#3R}<6_9RtH&A?{g!~nLHy31?U!>2rf#(~sTs&di;J@R$-LhcB!<Wybu8BVzVO2EAQRS8$!j3l{OqC7HT)VvuhLqO|J?my=9P0V1-&dXzsYthE-}*x`>V2`*$u5iQ%DL;T2^q$5FJWZ!=u~+-)>nD8J7X7%Z4DsC<*kuC%l+<rNDQRM&UfSkmpRO-dUlI+1v^&Eogv_(Qxrn|BzO>o$lWtGrKUpl}S!=$pnnd7%47K3#o%j<dtmo-b3}JFklH%BmwQ@7RmYn%2>xlkKpMdh{CnZKUtpv(nJ(0yj_IbS)-3r3}^n`_(DelRlZl9eP?ZgW){-=($+VMo>A61zK$|P0$Hr=NTkHuApg)JFrBgk|K)NB?ovuR2`3$qc=5BVoKy7dgebdeWMo>-)!+@f$xy(gF^&o%rc?@x>;r&}k6M|mi*HT*c0cl<%)x#+<($A{laxlYs^hqaF%5xR7sb!z;KJ+#EuU(nF~kitp@9~L!TG|D2q*5wQ(He#Gt=1WYE7jM4&aA^ra!363jcDp=KzfVKS!%m!!b*w@(ni^5_h={3ZI@v(W9I4?8Np`1c**0m)PNIiZ9&Y?zo}sLcdhhJ2Gtc0!oPs;rWVOe1-+i%Z7-00>p;bz=)idXx4}X9y8vEkQ2d*ilk2NjD)Gbshg3c2{S>I!GJHo+EoRaq8|N5g6A26@T?LR$!`7BrS@lON@C>CE`s{yxuBoitFepM&-<#_)<HIO36}OAzFex_Y~Ym}4%o{KHFw<^t~3)rpY7m0F7;nleIvP>t4!z-4*_uPa035tmYW=qme{kvcWnjf>Syr|M&XO~Tj-7sGTS^f^2k%qk^xicBWC=>VUP}EwS_>DOhHub*#1Ojzc}@jh+f~~n#8|kwfkxg*}~v}QvqjpT7RWyQ3YtU$T;NVhBtbsPi|7E=RyImIU`Y-168xl%#VXjC9-^fvQwfKkPkvXMy1l1gK}S@wJaCF{4C{um*^#I2zW*ID4*L5g+iUs{HysP4TSgs+UcoF9vsAE7yVShY<RzkUL6_zFhe~X+-=cEP#79ya{T}Er|gw}n-;0yNsXUi`E>RqN_!VH7qZk*i1^jo9C}Z9z?p%c>v?@@6#dII)_(<K1eaQulat&AS97NoM>~Cvc!2QNNdT@YPu|Dh4EU5b#Q$KG!5C3LTjrP&m~#SGOUlXG;AS-DjJ@Euk>)dE^7=1|WAL;gH1GQHIC`y5P=tfc=Wg01(3c%)55YOAh1OVpKPuU4Ok#b`>6$$CQCv&Vv&JdDDyoe7AK+>-Z)Dc8U_qX@EnFW>xP;%SyD&67GH#j#9U1)EH~BY<^xx@$u^<2XGP9h7Xey;ADVo`v6d513Oe5D24gL>`D(dzII}Ed3NnWvUwbd}3JGfgECk2X`gi&uBIrtVzQJ-RnG$~SvO&nCN731GB%Hj_^R`d0e+5VrfbM5y>K)irmoch4{c-x7B)tB@2T4M;sh>O3GIK)=)k?E#TZI(B3JI0~HDxpcmQ%2!8s!xfIs)^kSk%NB$k=X5-*Mh#Bg4BV74cT$N$|JI1Lu}YsZT!CRn}pHi>t!i8N7$GiviOh0{hn0bVy;QdAj4QC?4Mn6b}8-T)qY>9ju<ZOX^<GvK?gKat5`u>M7pF-(_~-E?FM+f#86x~xdfirOF9>o*AYeb{D7o3RE4111(LW{m_S!4VRWU9w_#}x8cd9pV=aIsdP@5t`Y>~bJ{(m`WJH-3;Xb4b*>z;VMyz3?Ykfd&H<0unoZy~ILNjOpLr|LDLS?P0yRncH&31}F*&!AiH7kO0(*YvZB6s1qI#`fFXgQr33KDl?LVK~#O()}E0si1UcDgP48IHm7u>s#EK*dXlQK1bih>$pYlP;--aLF^d{yonLQC-?_HHsj%h+InU=6}166&bz7>s#yDB<+_t^Zv!?Tud5_YNlGSH4sRpab4ISr7ep%LU$CDY;Wr*#V)|B0>D|R;w0(8ErkN&9d=xWhjx4@X^r{wGZ(C=g^>A^mT05#_)JIGyg*K)i<@o*ybIs2vR$txMKi?tV%W}^wjC#|=x3(`RF8`_GIUQ66?rV=atZHxl`RB^+QX*&`3<ru!eX30Yc^%W1g;Kl%iwzj*gQki=CLT0dGBfRa!#UbLSTY5Bj;~{E)oT^*?{d#zm!T*%eR9iQNVt&D-s*3lMzdF<ON`hQIG0sEDt@<m|6_5TSIabTMk830%Qut;M|t6>iv5UEr%N*SGqM7*G!yx8<s??1~N0T5~(_zx@b*?4bQ=|tzIHDHP(S@tXDY15?pOWB5;G?5yvIrXl$*}l_985{TMgFXZE0|UD4K@3j`*O_ceNT+g6_oz9}!uw!brho{VIWz>m*)xm3wP>`QXCY&~GA*tX2wM9V>JkL856<n!TLQj?TU5ePXsMUBe`9xg`!+P=G<;;z@>t?AO>#|a)O(=5$6h7+6<%X30<GpMl#EtHx1l(6N?c^is=RAoOx<=uVSQ3q$oWhClo`hAhBZ?~~TZAFWW&nBClqGfZ9k7Sd4fA|9VnfRWPIAy5i4QUz`+mV>c8jI6cqg%0X7CU`|oV86Yzu`dn$xkn6X7J@T0=cz!4cm2e)h5EjxsqD31fzM%il8}q%s|LQH&VOf=?;P56NSGi(ILoyj$&loXsESp)mw20W#QTqo`JnYH$N)D(z7YId?TR|4<+ENCeTD*@4HLhh~>&&Ub-&<by{b;g8^i^A|?7qSDbbQ6j;()FP4U>?*FTb(@_pb^+4abQ`3rYA9aTY{trGtQZv}QH`?nh!WyR^`|k~B?b(!fC$Q2M-xcl*OCIDpALc)X9J7S_sYekU<8vEHOFbG##r|i;yb$E3rwWtAR3rg(fSVV(j$c1dy)-4V&Pf5$L&33!Dulvn5LWGLPVxOhMu|1$It`7C+<&PHM@*D}wxDj}84%4`{|`|W5QKTh-Rl2OQW{ePXjIBu`LWi<Jc>z!d^Zdr+!1BN?MJhp(a|0+%~)!q!&7OLaj+;QptOVY__Fbnv3U$koiUpenCN+RKE788X694P)dwy?>aYQoRVY5I<lxpLL7~9g(=t3h?E<@*_K4&%WcSR-)s@(d#_fJ73914em!{83j)V06SK8WQT~+0DI}xUSBB;V@|0k|;`10X@0MBP={9cFCgW=rFg;6>NF3{E^uoPeX;S_2uh%|ptn%T3<0~Y`^0u=iPxxaXdKbt9+W)QxRGo<FF`M5;9Kz~0QESFrXxQ+(BZ8wF$n=oL>moV)pMPE3U!hq;;!N5hm!;R7P2}bosdQ{bpv1N7J=6|U~-`-ap+AH51&vsGH(oIle1fHyj3(Oh>&_+!}<DC4FMGZCa6zM@pCwbCWe31vTrh#v|XbA=q5(@cihQ~C*y72mOfj4u7B2G(Bm2vj&y~s+}@S~<6dh`H)xtX>w>Ye=Tjy?q=J<jaWfh73Jj+$)wIECW{HCC8Xsim~BS}Q?Fitq1>*tz<0Rmew`&GC67N(zoeV$39EMlYk08jCmDiv*1bl?iK9Pl>6`kyy0CQ=9YaDT0-$c56gpcSdq9gCh|4CCfZmD4b|m9K}X*d`cfD)1IrdyF0VeOrEHGJiNGr<pyl3!=Km4bAgAJPynnep<83fLL;jvntrWPHAkwX19>@HiL_f08$(U?SL9(@6+E=(YnW3Hi1LatVFiB$e%aY3mcKuMcAYpfThxH5*&5w8sN2hgFoo(<_nsZ<@r;JT=)--Hx~?C?`DW5{s9~<1*8&dW*zb`$>0jMN&Wdmn>==<Xh_wPkx9C#@I{L4HWp7LPTt7T<bs<%NYvj~F4BG8eceiz#8aOA%JQw-^0uIdpGg2%2u&8_%&j3qzcfa-0eM%mfY|kEe=W$40GEoj@8H^@iqvwMOO)JbY`r=*+yBt<bg>Ls_!QR(-d8^J2S7<`D^vD;Peq?F|Isw)#w0If26SjISZvpZ;S}K~vwHIa$t$P@x?m$r_0jP&aZBm(#5e{pf49Y8{1^WNX)O7&>=cv4_?~`EU`%+SiAjqTg)V@Bm>8mfWRosg7i{@t9;=~!Ut8C|CuWAp3yyxM2->d??wis2GghPD>6iL~!#=#`CX%L@X+GXTq<kZM>z+JGv9881{fngjqkBPjo;?(&&y<{4zOyR7c3OjgastX?MC>gisu;&H8yg`?xfu;F^x$Z6pw>^%#78J_2A2}Pa8(E~TF%|~z4(jv_maDj*a*N;ggW7V~1J0U4BiW~yDj(WaT5>unW~OI@C<eaQ-|Axoo5N8XEGKVCIBZfIti0p)6JP(g9bH8CrNMW$MI790>5XPzR_Oh!bcPRjuq73+2W_m!5=MemZ<m(i9ebp~pxuhd8*xC(RhwCd=4_+GVX;gS1oI^5_YIA7I%#Zj2#B$(rYGKih$SAqY>*CS2OBD?&ajvEc*m_w{pcIX{wU<lpbM@JG9c*D^f7?|f+CTP3byqT^piBxRg;j6*E!jK682Sr`(!-TLaSd|{y*;SNexL89a0`ZyOK*sy)EI*^{GqUF`pE8(tNS6oi#nWayz2~g7GE%>%14><zA;$x&|;Zu9S4pKy2{SH$!>pJ4)Hbx{LGbIvf&eHXPIM4LSpu&`ENUinlK&`zb}z32*;6HvmQ4DPRVa?qkgWrA7Wy4LNxXOGZ0_qZ|c#=%pR6cJOZJz{rqIomo%|aMg8;LQzjkV}tS5FmjLrUp^~mFuKuv)af3hFyyWn92bUkB??Rf@`^%inMdGaq#nsja@aNZDc1koFh#20rMIXxsswroZB@*-307wC&L8tFnhpMrgHQmnW}n*v_w3?Vc-<lP1~7V|1j7ewHo62FlASczd>b$a0QLBWm5BgBfbC49$lTxIc=%Rrb&GwK{_jetq6~%&GNA%6Ew|Mo;L=Tlp?CQE?gGlg{r5{4fb-a7Pqpp~e=Z^RkzKy@N(+-b@0=~Ltdnw%(QXW1(oz`><XF%DMrrXQ?N7JAIt-n(MnzC$j1XuR9FHvP`ADHQB}eyn=FpH!fnlL6SZ2|};l_D!6Ekp=blS!@d11mTRW!rlTF8U`UTxcY$fvplIP=6XTFi8IZ+}beBytBujC5xxM~`-zOdM3L!e44R4tyXmV*!A>7Ka00^EMZe-H`|;e3Y3LQD5!mRQ0cj27$EuJv?E*L^+k>kv?Ps-3v~*>c$>R!vJ4>{5)M%{*eefu17!YpvvSRP*i!Gjc8=^_tJcYH07EKKEDC7)gX79H$L^%4hPPgI3;6pK4t|-x=a|F0IFYJ@9}~H*r^z>fmcmqWU1BBP1dA{WG(42n3`_XBpdsgRusLm?-3ApkIqXk4SclM*w+&Xx%beqF{GO6{7?ytH??-xS-e0buVGM#w`O`_ejGGq5ke3sj-6c${vZOn=qmTO*Q5?h78No7ne?r**C65^d{_(-+SI=s%z@MphC(-cRs-AUm}fER;14i_)2ad5E{R(<8>OE%wMZ?x4i;k+ykM(Ki0uDq9XDsV^^Q{BmoIK}K+Ft+B@n?Ba-C8^CmG5e<I+`Uofa##7z6jUlCMms(kMbqeP>G~NWpa~Ox}g!2ds2rCIK~LU1NgKCH`)bL1jB;dVtdLB^8hhqzLO(qbC59f?oO9PXHB$1T~<B{{E-;u2p-tXM$Ez`D;zC?v{8hvLIT3C~hic)p(dbfMUZ{v{LP${lW<fxS=}TgNJuZuluet7Rqf=*CwhS0lwdYILMI$bUPH*iJ92fpBT?d4irhAESM(LNk$R#=l_^@#RJ4zuj^Bojj^oIZD<x7%tntBkb&j{9cc(R04r9neJURyB?3-pAA`v~c4p}cGL{_mNZG?6Z`7U62mP47ff9MAS=DD)<xJU0VFDf$0a_mj*hZ;I41#fqs7>D$8YXvv0y0}cKVhnO#blRmfCSd0>PFZCxfJRt!}7g-F|Ut_FmjIEO95uIN}8lEibD8T{+BBiG3#K;0FLs@i|k_ph^%9m_`iC6Xe*y}&WDs-C-XqkkByYWDS4=V&EGaq5!>JnISkiXtqmMx(lOrgH*~Xt4U#QLZyl^SFF7s)<CJiadlWc>zE#ff8{4q*@wWL2+POBs@hpcQN4<y$iK{()2L0?~)Wt+ogY@e00Z3@{S;A62(b3hsH0BCaz>uBUHyHYBoc$l|hIal$58^~+s|P;h?Usk*bRQ<1;vC)UzW)85`ness`Imze;3b3awj8ZuD6RbzVq}<~lpF+&yX3&Je&-Wz6O&kUO!=Hao}x?;d)|E(&<wkahM559sAyGl>N3gPcg)(wsNyV}NAP3wGXD{iUFTNPL1Je3CVVenH1)&ax}r=@$&or68K-Fm#B<_n(&N9m6}W`afZ`2=lHey255-TaO(9ArRGhdjfLSdGu)Eyg@d&TF<8dRm3};Yn25>-^GFU4B;Uu)B>z`D*Oqou0LL6xlFgD7@%I$+kBda*{@{v;vKmnqAALwe`QxgMmY#@AN%Cw`V>L<w8^LFkie!MK5&no|qe$<5~u*}54+a1--TN|fa^%AM;jm}C`66Z5V`sq<&{){`xb-M?nJl<y?Yg^kPr7CIa#v~v3vt6(~Oaoj$L$(F(wl<0CZ<xrqPj$mp#?lBcRUBj`6Jr{#*L!N8_7VuU<jf}oaSX`~;j}PD5;Ip;dC~9KRa@S;hLS<Z0BFn>DvRs^{OP>FGGbZq^g#z`9K!~<Y<4o_!cB1G1Z4v0y=AAKxy}Xyj>0}Ng%;2J{j0bXusWjG?jnD!dLQ)H|CU>5#ym*S+k6*WsKugLMId**Fb5+S?}^3)z*J&d{5M0b2ZjmX7@r%?jTwLl?%=h-JsTow3;t}PY{+Rqax}uMSS?Eu;OFFw)-q9NQZ*wGzkqx3PrY|8E(aO78_MGj+pvtOb9OVDX<XtY)+mr(kA4LBlQN2@E_~@qMZf%*P?zH%11n^+@FMmNR%IqGb1rc1!nzNM-gL)F#8fq9&HguOC*F*c^+?eHb1m;(nLka|h+9h0HbiPL2XtfkJ~;^8`NFdGAgE?K>6)1pl<c_m%r5BW@)0qRgdQL+KE1!C+UNC!+-<3wBQJw2upS2wv@1VYkE+23-QsSj`AMO%yfDv=T&9Q$uR6HOHjm8HT*7I}87Pp+nl(cXr<VX^1|_@u506$3(FKdb7SopP6DbkZ2VU*(l0j^M&COsZwjaZKn5{E{iQ-KLLMIQB006>^7vVf7-{9SIF!xDweqR+#!ld(2`)B4Ut*jk-5+b&28iu!U=R^$R#x#7Be}+qeuf|8dW7(_W39m0aLMSnAw4O+Lyv4^lAWzVPU0fSu!y`p$9dY%K<?uZ`fQ9}D34@kwW}6QR3))BlKYG%64w9PXeZ}-y(J;cWp?vmxGmRQNi{IZFy(uedXgQG@BKO&dr+`OVzmhO}<%eR<K?tX1=`F-%`?0DMHEp~?yn-H+a`myQJ#rfSPF_}Ik7)!AEC|*~$8{Rf;7GnAq&iM`=?X+aNLS$^Jc`>a=RjmTI~{~qcg6+u4?%)hnsuUbFbg>ivL!00N`=rc^<C+67+bqqXS^KLwu|BH=&`QFgx)m1*H9xyYKtHd#sX{I=xUFn_QE~oPK_sErN!msolDs`JfMR(pk*N1Ixwru_F~+8bZ_vhL>Uz6n}or9ye#RX0N%a{-4mEzHa20Q{|g%KPZ9^3;wpwMDC&_$73d<uv5_`xdIkLKo6l?&$WaVfZx~1R<7sdpkrfKAPTz#Ib{XW`FxAJ|->8H@68}*l=<#PAehie11q=B(AN|0sd6Xd}m5RdRHLz39)R;-=HshW$+jbkip)3GrWbXF$5V-**zWdIYjIx^KM_CPhho`F!#x+*vLN;R`H49ylh{SJ!)Y)tn5iAa)l_DM2rEOFm{t<!UlsHU+Cc>XrSR>2z?i@!Vh6A)e&IqT8MM;d~u8bd}C$&W|`Xfv6mFO|hYUm~ul@A(G?-d*(LQNgZwjPcVFt>u)@CWgZcPK<K_!@0wf<iL4{F9an<Tr1Go{cCa{)BEx+boG;qETYtiG9F3l0(Oae8?Y`;FNB;t4`symp7_1GT%uDq{RfQQ-tz|ny!8H@4exK<)Wgk>R@AM>A2JwMi0F%dqL7Jj<#KRO!eSMzE{%Xcdqr`=~vxiu3clL&;KCTf}+?#jCi*UhOhtx6#L)<?HGdiq-Ue4;qXUj&qIkp4@!MzBlRf|`04q3<=V;+89VoZQeRgr@Vn{@d6u!rUxAX$M=%#9I4^lH<8<6W4L-)|Osu&=sHM1Qv>dfi8Z8VM1y1T~x@4Qo5gN2HK82VGS7kIzxJ|N|wAWe5%h6X9MnBl~H>(ggJZ~1nH*30GR5bTq%-LhG1J|#dT|&k<mS2$Sea#ij!F=+r7vN;O<O__R@0+^oWaU|g?zI3!!9e}Ny6Um&i`(o^x^+^2O%?ey3+v4)y?750+NaVc<n{;FOuFMvz{JOg62#HABl?)ee#nuFE;=<j1f@b#B90^n|1{`oGg02$ost4h*EFmImx4ntoC*;1589kxS74xk*Wp(udQG-}#{hlz*SWd_A)zarc)9r_^0Hl~uHAntHXRhqj;8}eW7qf!po<;mq+@#({pi$WYDF>co(qF}YNSJ!FBqMoww#;<4d8o2v4bQF56;eIe8HvOdOU<B@jl+TXYGdo=`9O#)>f!^oOptvibktZ#aSXH6Ow107Sbw7UxTry!g|BO$Pg5o0i7k5^jI}|St<bhPjNE(l&uw*UCwn>Z$QGWNovG{PL&(<TMzbSDKOp-E2H{vFpPUT^6ap;UqlXPSU5?2=MgD${1<RF!dnmh_nkm#3uNk&_M88Ln%6ly%`OrVC#ppwwGK-19{j#e5yiEOmqh;z?QUvsqk74o6(uN?f-A|*A0-LaKJkp!=F!kcM5}8jDH7j>fGA_{L0>YZ>QL@(q@>Jgc8kX^^R(0?lTh|t!``@~dCTL#6{sBOZt+}%ul07b+gLiG$m?Z03Zy4waMGy#hP!g|ifH7;NMd*TWa=Eskh05_R1`0B;?8Z)au4>5kV=!)X7n?_-pxoJD~L6xP99edK+8Rv_F~bgg<wc?SG%S9RHX8yyaDjA4W@M^HLCn)7)K=`)rClpJ9m!L7ob;fp98-Lt1aMPjicCwpMUKm3ltw;(94|;?p0=Fzsa{fsL?DI5Na|>@oQ;<bbsyDA_hZ`G0v+KqO49NudvZ-?qrKb_hTc!tFZdu2WmT>tm}qz#!yj=K*Zu1M#Q88QQB+}M44|X(owzp931Ix^fR$lPMa32B}nu3n-7PaIpRjS$T^Ii4@7x@@;97nx-PZDu_Wq>v8MD>=h}jNgHHJxy?_3aN#n}!>_N9<UIN3aT{f5D>ZL-Npk;0H_J@|WY9xPtJ?OY41a8r<xEV&k>0E?mrmrTv9+tWX_1)`k?fkdk8ivDRapp!+{^tfPXCTyjvY{u?D1`rgj(#QP>1>LdX$K#^83))BN?Rp|I|^|9AG9`+U(jwr)eeWZ#exzzVF(sQiV9K9{d)+2q6~~M*cX00LY!6rKoK;p0I`{Lv{t6S-30nyt6WN$D7g9N-sHNJkNzOqR8YJ5gN=fa>3`ES^MB6fZ~m;CU9`0I$vk!1U?S{CTaUUTLORy^K`G^?Pr3blem>wXNq2g+{22&m-Vjq#O^$q-y*;Q$f%luEOb|5JX~5P{2Ez&IHz)?L+q{trrJg!=Ky^kPwKeZ&{5^jy;AgaIu1<pg9}|MPnolB=tZV%BcrSa*yOnHF=}lB2_0I#29&8l@52ScW3yN^N@Kry<X-R7o%N!L942_@4FbJ)1gnoA<L7(KO;lXECAh#AdalIR6O9`?Z9P<oVk|K0PJi8AmWpc0yMRv7iW<pz+>z8@mTH12rn`87A3qT=8?8$wT899NUC^-X&y4qIdXK|4H6R`JmRG=%-u%qQc*_{_SO0PO-!hOw~Ks%JxwmB%szy#XX(Tpp)YJ4PLLG(M9tzkj2Ds3bOSt^iA_2Cu#a5BZF9oHgeV7O{s(OW24)NgVhWuIz=Hs1HNhv@4wb1rNEI^GY7MkVswuJH<SsE%u66=M6>BAXp+ppM&#?*oA*_A&1wWmb${KJv%VW>wbh$y@>w)gyk`6|GY&xTC?zI=k~MYPRK9`YQqAQ=UiXo+ekZY=K8iushG*%%y{;m~*Qro;xDMJl?<7XE3qQI|3E$z;@1S50wU_U1H$@2Jj2>ZM<rso7|sP>TN@}c+`yN&B*tST346=@3e53z~470;XMFPSkNdEVd<~Z`LHjubQfsr|HL@}s*09!`~eC0g3#ZSV}l&Zu!bS5j9J-fP!GeW3SQI|g*~EycuXW@g=8*PQkTJK8DbI-0Rd~NIen-|zoM-O2QLlL#WC?7R>(qc-AnY4WLOGl-8x|qw#NQ-%8lEl5Z(E{{Sl;@;rq)KsPD5;xjr5R!`i-&yWZo-6?jRt)6x<1304B?Oc|)I9z#VFw(g-gTt*W&voY0T0ChYu5&?-Ola_(`(h?#Haxp_IRYrrGcRz9d1Gtv@<du<%h9#CP6IQpY1DVSh&@BumP|J@A@C&iJV)r9o$M4cMAhPil?LC7%Auu{Ry`h|o?mttBb4BTEXGv1%vvhpU-Up(siXX>gn&r8(rQhv1QbY8bY?bKA7RimTu~*#-tHsH<B#AorpKKt!g)voPL7#rA_!kbyrjAZ2Q=f$vDA0;jhklxxu)O=T`1=n!B;_s--#D%ebEFPps?=CDw`Il&T8;8fu{2qzUL{d2YK`i?X>VSo5YKN}qe7`;(suMHL!NVU6(aOi^TN^58W25pzT{r@cJNKNR;Pb7k&_^3gZ1g8wT_+niW8!nq3LvQZ#e=0Q79cGwwCLiHvMF9(!7PInakB`Gy*NSzJGhFhMeLk8hME!W(%~(aUryT+I;GLMdKQs(>uMd-BqlG_ARB8g<-%3u$oR{&;Gq!%Tn#vOWz22VkqD>4wz;NwpO!iJ-n@)oFE;V_MWnl{>Gck1DDpA@aNo!9B_D4D-~zEY*#&{=t5&$K-i_l09vNdCXpv~v6nsXUX>2gw?9I8FU*+ZOu#m*!qx(zMF#8<KeYN{gX2`RxXXqsy8t!Xa|{i{qW?$!dFEXo+v?H1{$Gc<KH;YF=i3*+BM04K-s@E4Lyis>+?JH}G=821wINZ#m(EF~g}}8-UQFYbunAO<s~%!Af5=O`Fg8LzsWV3<=U%iG<A}Fn-MpUyybG{SJ4>JXE7M_LZ)8hecqdhBa~O^vGoM^j7OiuWe3v$oepc^gpaRsjO#Xfmrc#U`J^V~dAk~HV2Ib!c;!X72YM^n*i1>fb;JT8cY;fQo?4_q|Wbbc6Q(PDKzox_6|I+{Nf1um$S<L9jJJf^Ff8z&cxtnreDbe}`16@ruuOWkreoz=DazyL@u%{bH(`NWuro-2g>Hk8{lO+c-GMpa(btt%JqPWhY|4M~#NNiiGSMWN<I^TGa6JWUDEqxs$5Fn+(^bdSv0&6O1e+jKU@<5~yZBNi+#u)SAF)JVec$c^xz^BCin)U8m1i}x8-)#2@ZxK@vL914s8wv+#ZE&+bn$Mf{Nk#?k^a+^=x5q3%`3+8ir&0?!6|@SLB@H|e&M-je%e3|pT^arfPU7>+gheC@WAvL!p_pC^ZZLt{q6%9B6_dvu=l9y5Ow&o!8>Z!|A0kDacmNgl!>BY|NG;HlG8891fODSR0&-=7QktDYbuBaqj;N0Wn0g~=^=z`?6R+4Q6RngAotoy!6@Fp4bUS{oZAaVc{tPc}s-WsxEx8%=SV~NAgOr>$)SNgAeTsi2J_$Kt8dsF-Z+Ee!ls9VD7_?-r1WCnP-FFqpCU$sfgyxsWp30~vMm4H8L_tW~$AsYf*_BVP(yLp?Yicr64HE^mC2yj4v_YgQIq@AjT&2WbrP{CduyS#PBL7LWpMY4RMum6YVU4~8RqDprQC;{2@rL{NWHugZDYVN}$C%e51@353!Zr7yjDk@Bgh0JP4F$OMoagk;C?2Y0uioL@qy84Ia{EHoKX_Dt);hG+YzuDrVc;>`t3C2w5yC*pi?IQe+W{}CWndaon*VClJH)a`u%KVHSh_MtJPnp~)<Q%WpPa>zGQY$dEZ81D38_=kZGZf9|C}2CL{JxTcz-Jx_BjTSrV2WgF2S#?=n&H_m{a4P{6g;{n-0;fMxdhgpAE_O^N7ycpFZ=ZI^*V`02Wn^xqbQe_y?2bY5DDxAcd71m4V4r#*wc#R2wWR#6E#DE_flN(-=#9TiB;fiLc_rWbH4=m854T8gT8;`(m<`>H-gdo!*2EYg9jpJx*V8Re2_zLdLOvnb1P(_RVoQPx?DZ8!v*}mD=0Vubef=E%i%Ft%>W!s9*qVC6DP20!Cz4bCs3B1$GQZUo+U+3k7I@-A*MO93zV7K3M${jy>j=Gb9QP+NiN(=e~*|3R;Xb2#YPAasZDx5`UPT^tM$~-lQ5Oixj8iI!05kYisyZ&r-0uJp?%T((B3d#UaBeM_c(b6x-`9lE@*?aR^jCNx|g6`pd^6gBd-S91VZGdAYPJX8j7^HqM^6jbo-JZy%bsuGxWxtTY;s^52mka5Gwd-VRptZ1CnA8IWq&Fy=3wVQoo7h@+!V)9g5T{xNtAld3-(WuIK#AEgNdNorN+q%pAF@aE5iw_wxFb_q^&Tjf`*FK|2iciC#8JQ%57{Tirx(7&`Q2dAd#8OSOiM<RL2QuhLJ!G>}9oG7YG+~-H<Kd3bE!#L?5up}zf+Zl;O`Y1~-7%G)N1kzIP$=Hjsw;TvV8`(lVk0DVW$!*936YsF9v>ANz@5|shD|x6_gJ<>z&vQcM`rVrP44%!IilnON3A@xvw!-_MLO=hu#|4<8E}qFoz3jG@jg9_T?umG0ZB9^~pve36ix^BFaurE;$q9(Sj<z^(T}@sHVf)d23kY7`y{6>99Lwle=adpx@85t^@+nkF46(!Plo=nDe!&gA?hy(CO>C19ygrI+Z5tB~#1U&;ZMjjSaMHx<JBUcvdm<9?3feXlssCB6Jypol(bvhw*9<EvVbF}JN2cL!U50X&emjm_Dkq{?CBCyf9Ey`*{T9{Y;q{!N^%NwtffIogR8|KfH1!L*aCM?7@Vj^F224LP!1vtLM+{!Tkl)Sh$*FcCq6fqbW<?HmEgvydY-KZgN9^rU=Go1B+&lEg-$z^FxU80ZcJ~uLo*U5c(Y|6Fy$r60DgfEPg4=Gl-XNdnUtr+kND@PK84m!2-MSOjC1w!p#7g!<v+ab$WQMj`fdE#<I&3ypQNtsp(ndm~lH2p!lJiIb0XsB|=~Z!hqIhYe{ZE)AczX=X01#I9_&10#+#MgaB1stWVa1p5qz)0mZ-q!_k=ER2sTDrSCwd+;N5dHsi;kiIw;G6=X>idgS1Di#E~^;9`-u~;t(`WtH=k_B(H;W-%dEnv?fjyoSQ@4Q<M3dDi(ZP!Hxuz21p#qBSNLy&3)VO<3;qaG)9T`Tarti<z$jgainzZ;U?7arBS>>L>65l#X1OSbg@EEgAA^fCw8$2SGE?DREa^zja7#V9EqPy9QMVh*EVtXLaun!TnUS2>mn*TG<f99+kf#L#qc~2Bl1`h;?Q(UT(`(Z)3sBL{$?$2XPuU@=6Gm-Q#brwpDy!SkPzO?2$@TSheLa{5$V^Ui<W+DfD7if?_YtS1ZTz8On&46_KM{Bj;ZG=#w`3R`n7r~>u0%_GpCyLg#LBez+U9qQo_HQ;DHaKh%gBP0C5WH5!<^sJ^VJ};5R^Mkjfn8Dm@Gzbnk=oL-3U%Pmc&J%>BaN-QTCNR6<xu4d%d#vp=ZcqK106Dil{Ry^2Dt)Q;S{pB^uZ%@En3V3)&Z**qF}<jq#e5JaAdXHA{@OfVg<AiB2)MMX(mH&n6n@UUOcs`KcxXlt<KmYbQ8IJ|W7~T{a+0xVfbYcWBby#I*#{jNp3tYP)~6P@4r<r;&sES1NB^_2gvOXsDorRF082p^wm|f@w_A8)s-OXPDp6TN5xxsl^;c*f^@zHXAD^-YUmH&AC(AoE!0l6t;#@-FXUimpmp$+G$o-H0gOtZg-1z!bRIelc@cI0ucN;v5wDu<wh$yj+$(#6WHzTWtn)>NJG9d*hlwA!v=gXyDNyLgGMg#vhmJ2nGF#uQ4aSsBg$XHfS(XE8epmPfVxgE|I8G`^j?d$^~G$eX6cw>9(hcf!GNq@o1yU+yV#g|b4;liPAzILuA~5#eUWZMfBoqRQs2gHZN>kVenNh%QXb_eq>;{sY|c)<rpHO#u-Emh?4>Wg;tTdOs6G=PIjJcJ1WO)2$lB`lbmUPk!Nnyzhi7M`s(iK%oAR~)D*vQekHE_cX-CP)gH}IGb}>y*ay6fN7R9s3Ner1HwulK3te>!>pK^_@D21s<%G}al=%-08VW2=%TamO}v6#)%2qTj=n~VUX9qVi(X0kG|Q_1hvV@^l}lN%BNs0{DqMz8-Bng3L(FDv2-H1>=%HX&aiDR^z&j^=W271;4W?w8}Bqhi4{Ol0){R}NRv&8rwh(75Stg1aX?VZ9dZC>M)Z-eiox)c66Fpe7^IE`93^t1wN%eQLrKtjRw`G&#}8_4C2yVuM~$zbGvt>o}>v|Ll<7J7`g|bDl{HB<@J=%fIbI&Nn)Mp_Mc#X4+;Tm_c1Z#}3${a4?FQPM2U-m(d>bPZ}V)a3d`$zp+f^-68GJ@zX8pLy2e`VBkF&u?K)D9qd(&50D`w^vrg!DY&!-Wbn<i^;n^-aNh;RfrrHnxc!A#o?RJe3(%S6f-CK?Hf6jtS(po<6px34LyFJYq}!f-hJ1aG3Ic1jS^(eO!*hoKjppl243P(vwW4z;uhX7!)^&gqH%F{NU3Y6=n*B$6MyC{z7-A4)(Zzt;V-j&~LwrvZL)^=qspnR$W;>NzQVeT<V&|NCdN);5<)l;+)$7$lIJQ1u{vv<4Y1uA#AfXd9TJPYIu~hgH>5PM4`?7pGG=iX^>6?fZG?B$ilCCwH5k^nW&3uqR?u<$7>uM3|R>8Jn-H&)5a{)E#j_srPlEo5*OT5&gO}g%LYgWh*5eTf!5|sqZg@hjrlCY5ZtODIi51A=Lg0a6y?(GZ7V06aFXLV)d9hsqr>Y$mrc0}x~rQ6SB!M6^Y2A^=o7Ab!g3_d>wD#Wn8+*Yv;3E&hMNfH3~o;Kk`OFrzKivGN-)Ddrl=XvI9b<5CFG|G&LsA8XXxVIHA1~KIs9VSPTkaS0xZgO({Wu^nVkkbhOtBO;swV5(neg=g^H%x}1e^7m$=ZI$W3|oP{eLHf!RhgwchcU1X_zXhC$i71h(?Fjf@9+{bMSqWo64?l-BS%1WASuxV{lT{a&_B2WN)Kvo*A2$IMVsxpWs;z9n(OM3NTT{hqMD8*mM#tJK~`G9!XmeM2E}a<6dfv4Noj9iP5qfrkhok7!c@oAIGe_HNWgbP_bX+o{e+YU{b_ChsuMi3NlZBs-Njkal>a$SA|c+MS5w+&Y!Tw($T100?gMuO81X6`GZ<N`+uqN!jK2T!3V7m#MPOyp0NcwagLQoJF+%jfqtPeW&8k_OrLT2Z_7>F)6!|+M6UKtR!XA_p+}tBN>GQK*&HS(h&?D_*${<eDeo!n-L>&9!Qsq_;7yvZTO(j4)*Qp1^rl&Ev<@rj^ji@j{%zR*)py4#pA&aP0W1FpO3s!MB`CkPDaVfr?+FwsM1g>xylh8q*Z~N_^C{MFQVh}cvRMoqHv_m`jN4l}=Ro$&pJY&er-s+`|4b^d+s@M<>D``7{P|1d_+}HZIQB*<+C7;<ahDrW#B842z#MX$W!`MUst<A`^6;;QyW4Z^_BBYjCH4%8yL7Rdm-_M``qhQ4RWDGiLWDPpw9_^p87;T2~fvj|>J;JynBKzd(y(Y0FL+bU{=8-*-arz;)y+jHYA4%C=Y1Eg`rksc%E>lJ}O?T4(Vp1DIN<BJS44Rm>`3~LA6R(BT_lti!mXCNo=a>4t{5|{kOGmpiM#a(q`USlC?*KkVHz!N-i>fhb_+~%NE(FQjGuijUN-3RelHUa>4p$wPQ+~7|!UFeHE|3h8Ta!8r=>@SmvXaRmXIJf&6sHV<U4n35eB>!30iK!KkXth}-*6He83WdcO1ppvu=txfnkRuJ;+PLRu*BK70bZT!;*|9ja=8j253Cd<SfFg~HrE(d;OG*i2fg;Q;x-`uGq+zz1j?5tR7}gP)?CpaMOg0tSokQQ?m56UrMBcoGx>-{X!PWfK)@f;oaq>gXUpuRW|nD}$j=JPET}HU(LDsunN&%o2Vv++*7vpM&<&BX6m!(P1!`z}HU~g)_Umxdy+>^0>wA}d=yf50(ktiC4IPjT<GJdtuY`SC^5`<O*;L>9b+eM+ja*Do855j5(g6+nwMcc6Pc&W!gO$)1-KzsgH*b4_9zTF?T8a59xgvRjYn<4gfW|98)=^u$8uL6ZfH9X{y*aZ+-t5UGTUFYLb{y0J%7;K0J^*cq+T7{iNt0fSOBMw4gk<&%_T^F5wD=<#f1)dVc!*Gd>gNxE+2ZjM)$UC@rHuUEi3kh@;s5`w^a=rk0e}I00SaL<z?_f@)WcfL#Q?f6=!!3bT54!$bS&r6vtHdo$PC>%K7PB-o3D@Lf4ee1*smXa@9q~NuUv6W8!2*;6vJ@Wl^d18WUDO1i8HCrVs(A2vpSu)qOxzxt*GeB<+2!$&st9R-9Gg9j=C#y8$cX%5W#W`43J5K^rFy$tjt6OQP(9w6a`?RVj+s8i3hSG3l=3UkWrZ*l|Gly#Fc4L9~A_qiJ8-4RHV`BPlcKf9TgO<v4{ClSyBY_6hNB61*#NEb&-H1N(5c^7SqZAAKRwIA_USZQb&f<k(rPRS1PQs)Z3$u*?Sy188utA8U<1p7t>;aKBT?CQR%24XveyM@!2qEW}{J921l5)W++c=Da4Lq8EZLZ-3k;a_bjP{aVbv4?4$R7!}pT^n<+EMJFkPjcwruV>n>(E+0MZ{aAroMD5RpL=>X_hfQht&PSiAt0|g6PosQJ0Xmqh<`FgVB;<dEPk|aQt$$`SXww!Ob^_JJ--|i;?^J6vT!Sb0?^Gu>_lw)#yA`BqVNP`A6a^L|8g<vYgB$|_oXjUj?qnVR>2tX6DnVQe;^MjUGEvYfakCqiJ%ir%i-3d4+1l{`ws&GD#m_(@Wh6<K*XS`2h5iO9|O!C>Ftjr=G5MhbZ#WE~I)(Y+xcGwFp=O>+c#0!dIg6iyp(f!1V?h_qatw`x#E}sEH7e-H+nUV0Cl+4Y4eLBVo1GLtIu|l4p5CQ}RHi9!UI^4Axtx6*Z2Ga~06jPoua5xRp#HLYdtJQ2rsf*{rFfQs**R?2WnR-i^0xllv(*^Y`Bk_1#E-oGlOI=(p${tzHs!BS=D345^7W0S(H(<i**WkK@Tq2h>U&+lbk#iSW$UGa!Jq;TTn`e<7M-WrW?Yj8Q8JNKRzHICPHuzPmR@@A6y|rv>!g^|PiIV)%Zz)acRC1FkW=QVCOF9lZ&(MwKQS~@@TgYUA#P*HO&&Q`F>Q`0uttHj-&*dDB)E<P%zl`7k7-@n7#ub==;Xd)TL9N*k2FB{BF}{zIi!`kco0QB3q&y<eZR=PIG9j$9ENr@9i@64Y9<w!B%25twkt_^jX*5dFEGQ<ZH@{ul3?p8&3i}uGdioxrzK#DJf7;vg4G;_SZT-^$ajXy&12yl2&<Wj0#HcN2MTAmBM13%Eaw1UzES{AB6R&>n&(FO#!n+DjsXt35rYVgCET)IL1SpG0M}qcke2;Y!H#*oc{`&*j9s${71aAvd6vyiS$%|;$-yaaP`cc$k2y690b4PbbwAOi8u(e=IA$?r<ad9@AyZH?SOTY1yrwa_LE~gmAmbYanc705JQ<o{j{H<SAv}W^=jjGULRVTt&M?-no^eo6j2~eiQsr{dsVay6fmZT5jAdpN(E168jSztcGE_g#1R%{XsDJxp#K!Ng&Z3kP)24q7c1Lb+!=Njcf2iwG0=AuCy8XAs))Gfw&#avaJX|sVet1XShk?kpms}33zAkmyt3j58K+4X+&%J?F?*Ss!w-*r3O_I|f-o7pY=?f0UC(LMgwut2r`x}QIO&-uH4xNrG)|H<!t?2=#0-~WC2(LMHq{@%OimoC@sQ;r;RvjzlSY#8Im$J@*A{!;fv{s<kv{B_*#`|gpSOP20qbdC+-KltSGTh}X@TS|X+Z(T<b^lu%>j@$j1o!_%$e&6s(2)`Xl=zd+~2cvWjUzGcL<8Jpd+_vy}%YF?XJ165i_oQR#3^z&{*VQ8nEE_)j)d<5sN`EgSH?KY(`=dhGa^3q!DIGqEhVtJfbnjk1xXh({uqC*D8yk9zx{!BwRkD2Fb?2I!8Jzf@j{NV(E=u%1X<5LXo10W)dMiOdNGc-O#Kgl!Vk04mEQ$ywLDIQ4<_AY>8Mu-}`aXD|q=NzC9FA%}9-9XaK7gVA2ULp=2MVntlpL%SIQdZnKmfx~02~|=3Z(I1C=iKdVWR4LW0Q~44&4(I2jRO`;90*ZyZLWVEz@ozuzs$bnQWRUyX?ctvPrUn`;^%>F7;Peh@|&tqmWvWs%epBHH*y$r;kRqhJ~%DB+H&X9zzUK%cc-04NcgruPR-dX?Id!c{uXwH6RHocAw^>xV2*8hIlEzHgHO&n(p;cev}sva4;2UUwLn5JvzU#GfYxeFBs4}CGr};(m%Z}rAV8r`q%C-biZC_TwgK3e$>1zwI(H4x~mEDFt~wm(<*i74jh`c_X~~*RP-8xcIt4nxR4Z*UP<r7b)>ceF7KqF`O&Fu2Q$bMQ)>FKhqgcYTmfaRn)6(t9k-oGpDykNwFOWGENG#XsjC#in%gy@-L6_xm4V+B{*eIQ!K#*oWX1qj(wz<VyH3yhF<7@EwpYqAJOMDj9w?^aZD&}w#<bs$XZM(l?7D?dRRMi96~5bFN(R0Z7EowQ`8ueNW2qgn?O!%xE~#Du-kiTZZ-bd)>D<oge5`2dY)ITkAj@Z9J12ajyso^0FN$=)OqiW96qc+kxsJq<ODIi<cYa0{2K2YV8Q77m-#g&Z^=(5bAUjv*=wEbyTMq<t8xW!y3z?cibYQb;W99p=;+AW#qb^zO^oyG<F5zj=*jV%2jr2<+a`)y7qs8YtRWzT*$zT^ncaT&oiJM3DoN+)vjN?YC?;g6H$T4b0e~<lG!)7I%KwnotLuxpFs#==2hBlS9NAafr6q;AyB8Y-J@Fm1P@(D{tjq>UzfAT4%(MD|YYbsd$rqK1CuFpr<4^(L0q&<|M#2k|}6UZxP*~l0i@$x@bo`o#TCB`aO)%%UV)eNzH;>BXup|p9Dx9&ssiw|1XCm)EbDeFVcEyqvLP}`|knEK@rp6k}vywin_g+$m>TRA$<m)>SOXX=WgrP7xX@>3lQ5>oZQnIhRwljKeQ`vw@eD!T78pG@i)lOo_<PL7g6eOo`*j=guCo;8YuEMagfi-9h0L*umTJaPw3V8aqA0W;8=#lL|{R6_7V%dB5bt@QdW8-VG1b-Y2sAX7<Kd=tQRU-rq`n}FPx4J0*04pe1zP(p;4jgTO0X74atsGV+!v?_1WzXyUCU5W)UC6Sa&o$Ag$V~ege1qA8~WUDW-&kNeW6jDxt7D<M0KoW~WfRgUw9Qcn(3^Np1!vw4&?Ms?PF{pYHY44m*r0C#!#T^2E?x$oOrF<BNWF-eYd3K!e>rdb{{@q#F%723ZECZPjeRf#NYBekC68xZS0af=@k{rz7SSn(?<B|k3BOpl%OKcNNv%GO7_(B9Iooc!E+%i6wnZ3~4(3Wgc0oWQ7#EM7Jj;zosgTNZCZd;IBuzN&Xzw}ZFU&lYZ3tfkx2(esYg6yHF00NnF08NL~GK$;c6-QsKI$fcES&K-T#28siC8%yFyI=k*KcZ<8(zxgqsq=`N0h>B%5w#?XNGuv<JW!RujN9Cl5Wu;NMtF5ZZhA7_s~&l^WIYn2O1|oT_^j2B%O{zteM4#)98}Q)i}nN-gU;GyT`au4XFJVMHUQhnRH=US(dcL1*gb6s{uLeU8=;)4E%KQV38MZYCiQ-|)n<4S<JZ!#Wd(k88Wa4}(IU8#LXT~`6UykTgAi%AJ0LD?_E6=Pr82VsR-TDtqbFJZGH~`?Yv-&|RIDaQf%~jikm3$&E}e*g3bqGQzgQ^`H;&hHaq!DNxQ@kwY4*5<;=inI7KQ~QZj{JJJ%VP}H^<%Zqdn_8C+<KS(mE4w7hrMDWrk54ljluLKTd@Z5T`{kN&Eg;Tx{WaQ$H0FUI3R^VCD8Fxioy&xnXVHLzU9nJ|x-u16Z_0pb2V{(dESe_!SWg1%O{Geat!xq32@&zB}ge=PRc&1o(2Q7BoT@2WIdo@-D5T_g+wyXF|bz?Q>peeWcbZhpgoohl=+*YjZe)t8oJ+o~}<tr9$_E7J5(f6Q4%SK<)zgQc&|Rv0aufh>QR#`49nj5CCX@SeQO^1XtK*mS2d#=WI{%4V0O1;91P9#&v$~>%jmQu|mcx;mzcG-O1duL#)YmxSC>%DK(eJEE3FVMOeVgUZSmcXmw&psIN8<JC_}6zmqYN=_m!zDufMBN-e%8N`ope)L%f|2TM}I$V|2Rh$_2Ur$E^=%_h?U!8n&Ki(TK2J7d+kScf^6EdtrW(A@|0=N}rfib`W2vfOQ`g@cff`IdT)7*QUGX!dTt8B45%a$==jfnhx`I;`}iY#h%F5TY|R`Eij?gJ2!IxeR#gDPo>xs$~B(CC5ukBD~%|4N5@Rty|zzFx#+BFV;f>(;nR<wOSl$lt2+j3Nn)tQ>>y)KhAFAa}5IQ@XG*|N&5(eS)qe<*R0S+sX6E}iGAhkQa-eeSY>j9xP7x6oS&2>;P?4ibbJL7{`jJ3NXl0U>L6w0mSt$6MY3XMIm^u(ouFh!-z=G@^c{UXms&<=cSSnti<U}MZhO$6g7Hd7Tj@T=7=!wL(j$j0$6Tz#Q<@LB!kCvDHTV=SWzL2_i^p6;B7zsZ>clhgDOMZKbne>_UbC4oy}$ssrXR}}fLu#A&NRT*dFEtZ3|zA|db*8hLY6hT7;cO~8-}xsd>-4RYg0I-Ez|;I-lO#a4ZvY+Pq;0=^2|g>g4F;iFS!R&$y6Ifzk*9Kg%sB8Pc2#xV&dXf;<&MTk(Wf`utE}wnmf5bcZ)y4IHH{9A*kek5*@FLQv6szgywaDS*}6^(h~&SQ=-N8I+uo_NHegZL*3%tR)JU;T9V(R_keQ+Dpb6w`Wug77F0+nt6L;}X{U0_fG|O<ge^t|JlJ9=%g)4e3_>Xw6#|fj$nh9pOeL!j;DyJ7Bd2C<$Q%L<3gwXmFf@~(^hI?3#pvGESMSAZuxa4mlW0n`sere3dY+2$Qkm;5%OIRT2u$_qChx)*$!!Q0r9y5}Jc&!rS@JfdCN}XSN>1+*X!v0r2ziRyPpKy0IHpD;{(Mxz$}I_t+KV!kv(Ll0le*}!UZp9Ikndzs0gxuJ41`sb{y2P)I@L$H!BAU_mKrDFRW9QnfUr<uNzV3vC=UP@E8M04i4O9ZNP%>*7|nw5dnwe#3Zq;!6I;ju;0{$*IJU~v>t6zdb8<7Hu1tH5X_mye!9^#rx|yBW?}^>1A!X)G{*5#oK1Vg{M~@4HopHIVQX3s$*mp8kOoayuf3VIq1zl`W*0Lceuc6={RYCF3-&QAi2sM3u7#NC{HyBb3v0ga+JbT|yumH8S3$<D(gzJi(|C3il@zYqlxj1mmYI+?GG_iM+7)a0gq(JBMhA_z~HS3n)(*f?AdN7Uud9}~^xXRC&gyh|_!ZhtjdVp)gb3fp4g&X*ZC1`O{#k-VWi87~R8{mm)CdHY>1wT#a02>fS3N3ZDKs#NaUJhy<UpdZlAX(?&**y}c?$6F6r_tdu*?65`&3{KR1CwR|sUP$yd|npx*`7QM%0fU5TAbnI{S_Cig@vlJg%aTXUcv0qX~aMOa4nDl?8KoyT6w^K-8f8S=P9}z?Z^6Q+)NGQKU>L%QEMTiiPXlTE_WUgAQzoTLXaMzWj7-<LO}9p3vZN-?Z}*59|lsDKzNLGHOT`;{Q7O_@~uy9bY5wIhi7_(u_5Mm@ndB`1v5&Uuy2&C{}De6jy2@)32cl<{CuD5^Gt+SF=OLO`q8u(xoa?gg{rTc^XYg6)nOz!-ik#e8Y(pkI#q->C=d#N`Ho<fjs?OHR}DX+V;sV;0ZV@RozZRY-B9&U@y63ie|Kua^XVCoX@W+Ag}{`9EF7*1r|DKBfZ+A1)rTq@a70!+1&Ih;0N(v9({ONUN>zr(>kiiH7256hMj0?@r%9Be1b-i(x_N(YOrP6cq3@{<-_cgC8-S<0-1pRmH}9?A0dC+^sFdJST-pB{dQKJ&GTN<4QhTEjCq4S5`qX(vC8Ga+%3-^yM0iu)fI@w{9L)#ZvDJ8SYjaS31}}yXy3#{;5Gkas%w<<_--)2&J``52NWDYBm3f2-$^1&d1C^?iWMZV~d4{0MR}mKjDy{Vzu@688X?Ui$y{27!-R6RI@mj-6S-&t~XSzO`B6X6#SNl{$KyS2Ie^TLf49;D~eR_GrWSX0%MU`xr3f?ky=U%NBI2}TJM)H?{)O<D8Axm;nWGXl6u*GzS1VJ>yuCbfu5-NeYwWCZsnR#_*8}QzPzf)jeBe+~W7f7Qog3YCFJ+9msGIz1N7>cEqw8WT_O0~{~udT^rHQA~(&@2j?nsz~8_~$-KIX=3Tk;Z%-aAg=hhD!%J6U?N&j-#pMB%7%J(ZzhM`|N$?O#qu(pB_RD?hg0QXq!gPTi>~2ev}JVoD0~VR>0ay`o13O@y24Voj_+0^Xp0+!TBQ~v)_|c=p-V7&=$_gqgF?1kjv{?IZpS@%hPlvSl~cr4H=w%^QT?Zqz^d+W-VLs<N`CKg==A`*ZL2m9(kBk##~1D6Bo5bfM*~|lbBzg;sayk6}26%PeOK9uO@N4A<PTLjga&E-2r-!yGznq$97qOhg2QlssqHQ*b3WHr4d2pg9Gae>4_R>l!rGr;t;0`YTt;sEUmSm66{HFN4Y|=xau6N5hTuJsqzITAUTFAY_}|c^LHvc4f;B!P=^PgjyG3%%HV=d56DhwVOUMV&)w_;M5qr+l}11OJ>hKq4q*MW2v6NWAjZYuJ%@gPwuM0EC{8qylhwQ1jN@JD_5P8}i2Hj301e_lLy>_`tO0<a=BtKMjEz}w{{1p)YUb!=K}>&l+bn)*nri@_Hj)@|)nV`;Pa!O46$%>QLu;846fi-gNiM?4hVU`T!enb51_5IJC%hccDAU|$p{yIkOvo5e3<1-lXTRa%OY2k8Xkst!oQRD(kb*$4UW|Z!LGoBF)=p0BexQhfrvAI7fw6~C|4N<+BTh2rCPZ}CUI0`qctkHUN}G%zMU32+k(+16Gc6}md9(+&7`l*L$Fl)&EW3Kb?NW?{9^JWLd^O_NdcBwjEkr;~ySW<j<ehK<JF!{92RDQ6nPL-#ZzB{5M_6VDfo!cFCl~~0NgVR*Sa@bm(C{@6x+q-wKQ}9s%yeGexI0$<7B^!*B?ckXHx#1%cs4IuS-uME5B`7HG|#SA35F@IzK|g`8Tbb>y&K1stZh*qvMpOnZhlb83-rJ)O9ReByCKdRiX5rNK9EPMJ(c(C*}c<sJHl+r|GD;~+A2TQn%4$0$P+HPjT7J?xbWCSX0Iv@2d||$WG>ZB!FAmQi~Gz-Eekk>4ZLNA^QK~rrHB^N;z4Qut~mjJh{7WkwR|t*hTNI2$hnd$9e)tiCGF5;P8qsa=Xn$-jgQD~odnNsE!n6T;%Ct}RfpvSc(_}cWHQEUC?)%d*|CF2{XWEFRUx9Di%t?}vrbw>?DfhDSGYlF(2AjN2@uFQL9|&#HKGYcF;(ofvi)Jdu?k4(HxI_ZQS~8rb<wTz2HEM1<6JvBZKL+ZM}%`fEk}4#2*GRqHUZVDRtN-3!b=(3`KqueXJZqmS8mlIp%W{OEgK>HpK6T->*fupjdee#QKi*HT?q-G$J^LGC6Rp7EUaM{wEOJ_Hi+pG9_G>)Mg{as`1ym4oT83F+=a7&Eyo%+3tZ{xc!&uhG^3s!f5b20=RmK$EHGO*<;3L41MFe9p?Ui2Ldatx>aW{>9Un}HR3wfhAR2!BZpCQdqA?>SZZ59Nn<3SZh`|gEiSK4DIh<r1(%cYGA?-ZeP=>Kk*J+XIv!$-z_U8|-jTf{q%;^8ig`^{pKLLS6a(xAYxJRj*`Ln=H2vNshPEv~SH*Qf17{88?=1hH{4jNu5gdgn>=2)P_vY+9_e+V}$T7m8yA_b-TjvzcndUIxm*y(kIVA<)iWn~1|JpR_T&?SWFjUytaeKNC{amT5qPE+Z;)!%7}k}o79{k)|Wm(PTXvYkOTZ;&KRn|e=kVrh6chmGH^Miw|sfP$7c$p6uL+`Y4Hul>q~vWpnUc{8Wg7u=#kN!pj>cm#5>R1{tw!6=?#^X_#ZSq)Exu~=9K2b3PXZ?!VniB+3_{wW#q(UZ9-eH1_4M2;soLs7R#));6g*p<b9xO7Qf?d@gPpg)N#Vlfu(kC4B93y}BhtP}0TAp(@cr5_?9@Y+;SWDLhi<7BUZnA^X{T5}7iC*-tED)%@DEa_q%s0tt;1Hk>OD%DQIVI-|;(Gq=gSU)r^8|p6nf~F1IS#sDoR3wyMET9c-b0t0}&<(S87YTq<?=!IuQ8zpQWAW_dqkFYxg^XYZ&Dv_xS)@64di2kB+x(-om9d;Hc$c4-jxt0SkGfkL`W}%CWg9=z%qz#_lCN`5za(*(y$}qL<q=neXTtDo3t#`{(wWb)yJq-s3)=>&Hxe_DTS~=lDtq`Z67tP`wbsiWI%B+>3v`;w(?A5DsoST;WKctPbeRMIEy;jaz|VF&RVk$}uTJX#{$m#7ijSmr7Q}wKwvUl1uI5o~@Yb%4BE8BPu;q*DHM)DNg_i8#Nph3ogPDREx)~m$|Cd!41z0z-!O6e%M{W>$C}^V;Po5r|?a|84I{_LB3CvD$8q$*0|G`|E%ylP*2_D3OW4KqW%D%hPvi6p;Gg^8>CDR{Q%<xfesa8=C=GFgu(JQGGl(T);l6nwH;+E==?%MW0XX_47GgbT9m;CT5x7ywdWUtbn0~+6F=GVFgYQ3pvYS3hRjb#nZ^s1x)$vLG$Ucn=HJW%ovO;O_$Ws(0KKToHW$Bb+QjY5DL$A;044e*4@Y$7v88nFNlp@fD71)T8uF%36TscF-)LE@Suhxd0jneFy%`VQwP3}h%zUK%~#ods|PWlyx0I{S4vKAih;AVt;H3P0dBkD!s~Xg7*a0Zpwd9wE{uY3$QMTl&Jmp0J2Pp|U0am&n3`;|diMnUzKayQl(<o3H?LbM#SQ$~yxZJVnANeL)K958+L1>m$5MF1igaJO&-%;aAN!1S4BKdDvTo>!f3Ks6``xo9{5B6z8_3jn!0NdH!s7h;U)WTzf&u=CyKF20HVhziJMNGhT)maJN=eJ`9GF%-c+`bN#K^^;Xtp2V0z75H>WI(zG!IvO|g`pzhzQzy_o~hN^QlFjGZ7%mn6ibORPf8r-Aa8<e?Q$$qJV;T=K=ytDunEeeBU>e4E0!Z#^BTPJV?ivZSYH9;mBGp0YcCIWCf4jVHdK|rodm=Qlx|8A7(;!_8~3V%6kF1B_@1C#;7beg5azP<CQ6QIM+zd0BjvdBS*dpD1b#n%(>C{seGFl(QlUr6{HzBt89TtLE0b|6gW!}|fMYi0t(6jh{DAhvd4;E=6-M-W$cM|Em@R3}0nj0`XcJ#Q;gmE@&O71R|&SJ>7V81`-`g6e>6<;orO4JMG=$5!3tYoRre1~HjEUYM~O<z?#wMzsqA#O>j62s3RgK{Cj-krWd*@z5u2kX?uphYyzm{{I>F+c*lzLhTZqKAKLzy>nvW5Ry|AT~5nTB>G|0x(Kj4T`r#;2x4~b#d$o@Qm50+m!Zy5*BNP+f}*R4=H+3Y%8TW{-ti&u0Q$8SE}7>#q(?r;hi`fxj3<I=nR-26^VC)q`(wicE)K4ljK<<Cjuy1y{+33>FsiVo4?%3KK4>~D&8_|AJaQ=J>iIlZw_=UE#+&K6_Mlxa)zq}cwAi~N3kf3ZTPgW3DShc%K7J32PTOl+ad<Gc!sV`kbXo|J*kjsZq^E%i6}$4^!e~u}*2%sqg>5ipEhRCukX0P?)FLWOo{H^pK&M9wPJuZ+X(VYRpc}Hl!y}mCAV^=A|G0+mo?#uj<5$4cVCA=ju*ifVbP0a|$=+~n@`F-Fg^<4~PyiNr=@RkXKdWkD)sBHE-TJ>zd0M}iw(O5_opP8ko72(Tgq1`=l|g5!KMVjb2l=Ei^eU@;v;oiVic!l8FD0$kR7D~cX`E=1RR>(vYn#@(u|2=FJ@6z$l1KNz@J%IrA`-QjHB!J4Rmv0AozchI7Y<jo8oj*|Y8W%AePCc?hY|x9jlSsMBFwQ+ZE>TM&c}XIX^R*k3MNHlq_`o<wp~w(KI}n*RFDkO_ZtctWQzoDymijdN20>u5PdNxE(k}8RXAp?k(H(jSyc%}OSWRe!71XnuQ^7dZ!5CPxoGi};Hkp1NZa_UDNtU-N#6H4?;`CBFN#-@U8aS%6DaeRjgP=vP@Ifki{z=hVJ4hcOpV##S}UvHel@b1UV3LYim%q!BkZ4tx5==NJ2Z4e@Z}o$f8S+VG8?OO<H6xH>&y8B95I0-AC<*AL<A$8kM)--9ZxkKxTjs>gCu4}oN`yhBkkG1l{dI8e1ls*==Fw0>FGE|l_lG&l3G|}Ut=QOgwMl_`(ph!#tgj=O-{~ap8B$_gLvWY+f&ytd-5@}cwr#Xy@#T=-SK;JAW5K8=3NT6J@AisM5<^H`(yFro#WfoEFuBlixDXhe*~!#k9W66Df!i}fqZ~|OG`i~L%xrs*5~#<{-CKX1mEENcA_Qt(-y*G3y(B?6Yy_WP1z98g6Wz;uI_U4%-!~m@X2(S+RLy2iG~LlKf&FG^Y1+6J`-m4S2+c~8E6dmlG2*SOnF#BZ?I(}61C87MvPJDN!j=nfwwRbI-1{P2@;OOV&ACG#44foq4r>pZbH(k=v*bio+HXTMF~n;#1HqSWY(7F`S#~Df{>i01JA!ccIx|0<#H3{0HuJm9Dk|8y2p@dDX6&LL#SqVF4U<4bXG!m!4|1i-eZY~b;FgME-0gK15$k6cubf|>XfJh%?yXEjVEC;4LYeZi&|W;rb1swe!TI6#6M+?n<{oTC6Ju%PEo7lq@cXpq$yRP25JqMAADvE;Zy_B>!8eIL(O<7)G4AD#w&;fs^SVfBD)k!1-G*y{0ovE7bio9yIemM8PM?DFC0)7R71Bdle@Hdsgx5N7~1*Woh;SfVJs^YVSMw(8a%s3fHeH=TLIO;+m#FmY7rdAVMinoV;s6IVZb4xN}oRUCFTVr*5zcgV+s{HcFq9B-n*w?q2#*3<VeVmbJS^r)&{F>zxZ+djlO2VNPicd{mz-WuR?I#-R7XE8(;&@4G!ZFtHX<F;4QGUiaf-M=1kIJWcwG;>=PMoM>G^E>xuepew~#C#G;$pRPFZt>3$NjUdl@w2RP|I;wJ2rW@1tSR#NR!FZk!FB4|(B14rsF(29ezIeJLms<$Xm#aGVM1&}kP{GRx&0Kg0lJTR}#$As=K{l@dd8vW!%$XJRsq2cjp$o3c0gob&OZ8Sq)Q&7bdnQ>{M078_&O30teRdoTRX=Cpa>pzbk-8k5KR1J!mm(ZXWl&Fdl?&eC>m?t0N;)2i@^VJPDhjDfPZN^Q@x1GD3ohrPOCH19RhBQBO|FfGVmf*wz4|8lP(-+nsr4O23L@WuUwEig=-I35Q&<Ih(lz^3;Q$t9NG82%LP>nrYjFV&COFDNjl|hAbYtWQ_$<KHb_zcQ!v7OvlWl0%;;hrrPRFxYbrk-AAZ6xql__INpawH6qq=8ayk>o!^sV1Lo`F-Rq`o|7F?#q+zp*vbU=&^ud!-7{&5uZv$F&TXJOWi?`1WEkj_EL#Sbe<6|cb}&0&=Da!xaP8FwGcXB<=gP|;Ulo25bR9&V2yAp;5z^uODzZ#0)#Sp=u_->&;&A+fOSdWM#SUqH+%>8!r1G}F$m9;NzMn1y9>1sB1eY<1?}C#MHo>?x{(#*KY;4KXU|1I@FaK_=Vm{}2*Yt;8x<jpkOguq?n6F1=vj>@J8U)DUV$#98F%Ly!2rVqIzkBuDS#qXAhe$EU^MhW-saQ{a6yNj^yV-@SO<Ae<GahA-rJ<G6>>-^$M*i75b}}pSBn=a+CJigPG8mIB4`piQ`<Hhffke}s0FnX7eW`bKAjK~SX$pEtTa?F5g>Au^R9}&J4^DJ*tWl?|5!Bg3agM@bctm-OsrbM>r6AJgren%wRra3etni3Im*}yS36)N;YGnLL8;dyRLsN)`G2HH58gei+~eA50Fw{TU4*JiE46;0sn?tsL&%((0ww>2mcxc@_D^c(&pLfLk1gcNYP0T<LwPQERl#<0LNFux@sH`R(Mt>mf=~FTnnJYfTiI1ugUur_tAn&;Qg3DnuY4R_xzq=PsmI8u-3b=1ny|1m`LU*Qh|k7WKs<g+2D<RynCjmLw8|MbDlIdw3c}S$0p^eQYYOhUcD}|_YdMt{b}05)YHG&cZHvd5aq^@>%MYMi$|sW|J*81zbxcUP^E{r)JKwtjd5&BS)ChVEcVGLf?sn%CTdA|Vx5PUj5K%bZZ(%`jZu@U?m4&D|Wjn{T??A^UQ-c(#XbozWynVEU!$LcwJY2&i{>mqtUKK=Y@$(U>VAIIw2I83IrP|w{t$S3B$4WQT!U9hGK@E}a&|{_cm$IHH7lV=VQ$K?#N=gkX$8TA1-W6lymnntwp)DVY*=*9{(obh)E2yMR@qO#}-}}-<5FBC@x-}&h#r)mmof;;q#1fSO3J@x(l-^Dpf58L&PO@`zyx3jc1oGk+lRH@s7Qpj!0Mx%hR0~Gvthvy6Ky24gnMs;F5!PTd=_G*peC`0t(DXE}m(IE4ON-d`njgeeV9Trb#E9N$k7u37)x`b^tpg*|)7u}qdo^Z6>jz-N>^@HJdcgPv3jT5&7htRy2m?D7fBC_<ZBm8=RN{*P!5w3?6)mZFiAgQE<;*~`@^aYA8A1KVb`(-324(q-!hOHX?AmBOFO90nVyStb*CW;>F&O+)42DMctB0mDaykll;b>H=<s#qoNPxkT*JV;#mTi;)xU5Yn1XrqYR*p}b*yZBV=^W&=*l-d1-64+jQlG@T0Y^PYctUKSRXKO&BdOJV%HRXYuHS1HwV>t`x=vK%{b0ijnaxX9%(!PH&8%h#_jWd^uJZRoG-c(1K&%XZG}`hsugOS%X>rF$K!NMIE$Wy|ZqXM!2*fE<5E2YKDQ;ad_eqai_TB}XL}6zzu)k%*BZ#@=k4%(@r<9?16^#j9G++s%nRrYjkAN_F!}MC{jY0ML@8q91XVf;>WA3wl9O1xUb49iN@R^1y*7At`jQ`HUQaan2YfMdc{~WmF80O8NY1OXL>wdJbJUxAa77VBR8-9x=npd%czljEc3s$-mq&mt0A)4%VPnRI{O22F>4R#4;jZ1T-A_w+#XDjf$C@m<VnKbX9psk3VA&AT;zcOt(Th6DFxte5r=^UTPkX{lBpb_FoTT{3h^R00vLZrB*(Ojl7oaOh5Sa5s{kDVl%0u6HCwf;~@%Csc{>eI#^xk@Gqr7MLdhqn6U%-4`a@<kGVi9f{RK`6s-U6F&m2a1WqIX?<nL9Fn-NlE|>HPQC*fR2X)jOOLfyAe)jXEc%w0*~&o!W~KGDv;3>j9+*w)%|mwHhL&$IK;RTUDZ=P!#rD=sthQCxFm!25|uf&SU+2qNipp=51J4Ppn>D1Nxa}LtE9oGhxR{Vi-R!gr>%Ncd>%5$t73|MR&@XioF|dtU5F-H3UD2YVF;szq%@v#Sz0=1Y>L^od&80rd9BG#k;_8>1dttA<v8OI=`6#>8G$L<FkBoARDuoaUec|ULmRNUqbfD2G4Ns9Rdo2N9fIbQ!^l4)iA`#Cg0wrAs5Az(jpQlPqpp?WS_KUEl>xFJ*WjU_449~jDtj)VVZHC}LPX?idHi%dHn7Q7m>S9!!I^^-SeQqXd(TUFVq9VAcmXaPBclKUqqXDQpOemxHh{afE(JBc07Zg!))>i&M~&8Q>4*Kb5GH;S{Ea0ah|;V3cC5)$dZpuFBcuJ#e1k>PmzV~zwayy2f#SKll;*A-ECwm5r5Oclf)SUc9iB=Ned1!(dqah;Ah<X@{h;RaNH!FCJlascu^G|en1h<vjNi06fLmi8yO!l03k6T_SF{462LPAWdt7id2Alaqdek|Zd#5gH5>V*aGl<IOPcw7R|5tG#i2nLBq`R3=k@YLgd?8kFPn^hJaT)(Ww$oz4DDRHZ5j13Zh9iTUj1x{yJbm4e73kWk3VK*Fq6KEQ2I*@Rm<L|7w^d}b68I9|LDu+noM{+BNjP)FjZ5XbU=l;WK21Uwq}oX`C59+7bR(Tez>=?S^#r9t7X~x?<iuE!esEq-cxnin5;LA!$<8>)3SVN-2eWBly$(?frz97wrs~>EfqNPNH=RRP8?~?SuFE<bropH?xwHUMyCUjd`0Kh_64va4VGS=VAGGSVpThdAO{YE{z}L#;HX{CgAof|P#?zHix_mJOvP4NR2T1=jkLjNJ&O+hcR|L=CBx%?Xvgwpnaaf4?dn)_z{--V96@Wv<5je{J4vLA8rD0nrqvuJaK@QKD;`R9%C<hy@0kz-~by$ROlo#|ZM)BR&(oH*jgbDmsehJJ88R3J;j;#W6QAwX5iTp$C)$}M`c3F30VZEyo(|4;xmXyo!Mafcd{xqBwmWxW@x4FB?y&pVicX&#|YFj>esD&3z4^@5>g(l%j#<S3vrJv^%MU%Wz0ovdrI<&qlSIWddUg72*O+Dv0Sc-RgqPuP6zAygnl>;W=qFD3fmJ*Yzg~<;Am2?VjKs8S~j6Ra7{N9R##;gH_FwR$(035Elvm-97#`rKreZv*(_=b}{6!?sj5d7M&r{c#7nb8|W_(T(9_2IUH^$6$BgPhWZ=5|%=K@U%^WH0<I`lro<TJZ!9JF8|8GNN6Ye^PH9Qeg8SxM3p1p^3P4FDYW8IN!vTogPy(KvQ#HPD2DV1S?o+VCVF<VXWDywZNIIf-3w2)-YHi75b?}ZezLNAP`I-II;s_p5`l2k+~rIt66Ckdlo?Pf$^nh1)W?*5lJckkhn_!&3`heiumV(8f1kR@e7yfY>=|tl|^v)JiAFLC-aCX&Kd|Hn>K2VFE*E?QHPUlqW*Tq#O^aL!3MAKHxrrjyZtz$9O2qmma8rweHY;4j&F)exUURF?$|)P^FBi}iN<l|ix65NWXHwx5$=M}Zp8yA3VL=<$2ZS%vfC_wYe99}AKJsHnir}~S1HH~Zn3~jN#nbMy^0Pw^rf8#Y7^B{D5RDILZF#&XiB@kNUF@Rt-$m)H1VR3BgC-;gpge8ZcKp|*GoNj;4Lk%&iP4<k5*B>69{`p+miGn1b1wVD5O=wGdeEH0|)kb>T{VW7Y72uz`0)q(BM_gXjFrjzoUU0%8E-&r2k{HALx@WYFmc3c1LQNzMN8sOuOjF=-+V9GL9jo?)aGZ4qJ*|qCo0k9*K^b=JpMa_(ud;0h^X$?B+|(I5<4>LtS;=1gFV>-T$cSnYzWri68<s++n_lY?UAjfe5h#$kA2}0HJUhnN%e1aRRo6?fwhwg^^8F41Y}cfQ4s=Q2h1V;4H#$UAz9W1h4ee24}yx&egAL?puAJh3@vAb!peeJgrT2k-?6(XNdEZhO_K>JD@Y+xx2xM+=8Nq?0^<(!{iqD99Y<B{)Y^5DUnb>$fHKSnjHZRy^tq?mW_}Wfv#W3Cqc_FB!Fi2^P!jEeE@6M%3kf{mJm3H9ASjyP7dSW$K##eP@+Ou4RqgUZm$s!*O<qpscoa?COX}Zb^RIw(B?N|Th6z*4gx^867H=qf&jO-zd7wkTI7TqD$sXZ{xBHT5EB<_uRQ}!1bmih1(G#Hngym+ejCqg*U8~_xGMfhf*qOPIr}LKPxX79`bu(F8%v7P){`;ux}2FsFD<E7Zy6iX0(uR5r2-BtfqCMcig>(n3rcj%M3%B8@DHV7UFqB6X4)G5!jn1OX3Zc)dK7`IgREE^5*#8H5z{<4O>4i`HZbb?h%A(BesLq!KCUb%1G6hN0fX9^=n1!BO0R$M|C0yB#l?9o)*rK>&Z`p<C}RIKC7m%K<(HLTC*YC(Io$`li}*CwTn(w+K<_u*EPz03(^Za=3e!}J-Hk+#D9mOIY{c5S{Q2NybwW5irac5-!zHJ`?+jP0E4Z>9+o9I4mPW^D2k&<U+5u^=Xc2p&mW*!_z2G|RZ--uMriDaqUDYZXEkt^_8%NRDuX)tcU=iNlpMc0E>>3ZSUSLJ1&^0m|Ij+JWU?W+F$WXXD7?)_QkA7vhsXK8s`R7SHFnDvn>posFYrYV!Hn#etbBYQ^fUlFFz+2Yo2z^^+Zs8BKgUC(BwXx12;I4{2H~_N2)>pR&QMy=G^~||c>bQIkb+ma!LiQJ2=vFm2`*Bgh42mJWu)hJfu--q1^{|uJ<{doa&R4{d@e@N2l=Gt-#gX^9K2#B%gG5aii&0MXq>gTQ5rWjV=k7cz^y5mRb$pR!hYI^EcL>sfAz(7u*u-42fU+V5kVO~5#S6Wr8k>`eG27Z(ANhc=v7fpSrK!=)JaldWsXLi`An_~$34ko_AY!V!InH%f#+V@!e_q5%YFHI@vs<)`g*Z|o4^>QbkC!b6dAQYA3B=?Oy;;sIj?8GeeJtEP{be>U{jo1IRKSL8EKZiDFeg|nJKJ*f94OYO;qura%{OyZ7}}@rcj|zkq63y(9><Ie;7q}{WQ>)st9nHm6|&Tspvcr?{{HE#_|e<URajK9JN$@Y%FZ6OQm^+=elFdlZ(I2)*Sha1oPWD{|3#TG7HsMCsw4bTa$oQvh+0~7RwLcT7H}aSlCBypYt5fC?v~VTu3Ug+PnEq!c^tVur?;>`Lfu;Y)}h)+nVc^*|Ei6w?$8x2x(wmJ;tQ?pToAvR1X7c91Al88U2N{PZqub^oc2n{;DD%{Y&G+!^qf62>6n&BO$8E2!n8(m>$^bjf-fc&!y<7$Z5C<BdA`ueqTZy~<+K7k)>tCnB@7VX%}pjB1a#^!ls^fV1`;kbnPEw1SDoh-j!gjgV$$7j>+Rz((#Pa>eAPeJK3W@$PA8+0gD2{q)b1I!3L9Pkn}N)pc<CF`4$u>7Up?~v=j!$!gW^7{VX&rQa$H~&KnBRS*w}e}5XNK2LUg=5+YfWjX=nOZwOt*~^Asfti69>eODPeQ+F_SFB1T0t_&+tbe<v_6euyjv@NJuUwz;ommke_13zUK0kpN6uDaBtVIEq9<eu$_snz-02@*dZcNn<ae-=eDdkiJ1mMG0$)UmBkh2Dw>}`$wRK<QRNzEK#du;kEYt0|cAzsZAa{bPU~|IQ7NubWcXNj=fX9jcJ~F1|uiyYQ^Sm4x5_noYin2`o8g)nZMETqbuN#36^<IbT&GwhLNtWykqza&+b(hZ0Wraq5`Qj@%KwEy6cpCvuvl;KYUel-5f~worDO(&p+vzt6@<mGesF>AbyswnTu~ckxm3g&{Nltrd{Ocn4@_>MG*eagAsfxEx0W6ow6gTQ*li;ze*^`BwatEx*eGbvupR1*I{f5oaJ?e4ryBzMMjrt$c;WA)qiz{G!b@_9LDBeStpJI;OW4uV6>gk#EJnk#LM1Lt(jX^9$DOlY2^*@A#m62DoY_yd#&6K;)6%%Hx0p{9M+Pw1-ipm=(P(Dg^fLXt@wQn>}W$SEH+5PSQoa#>V`D9-HkP?ias4Zz8vn($CX4D;P=$5T&jf-O8}U`rqc6PQBK$nwaY^+_K`Eu@dgWE2KrbdTS@Qo_aD&Z0O~dVg56RT;}3c#Nm;^S;_MVOB>`-uZ-(CiMo6=v9M~t!kx2JN^qCFsla^@AVz2Z_4Mrp};8-(uM`R5A4p!HVxPQrgVdrf9_RJsm>0g5xsOu}q76mij%OUqf?+&2D|8wb}2-k<P(A5(kmcU4dThX;8MZ}I6Ug&gOELog#rGSY;2gF^LqOcC9WAiD)?-pwgad{C^^M$h^zWOp|$dme$BXyO;IEI%Ow~9Oy84#&%#}{F@!uA`Ce{qLdq>9$(0|8hhs6ia6*A)aEX?eEq<NV{%DXg6@BAuuV<<{gjNm5ZWUBw9Pi*@ZYx+Hs$RfDYI+07SK5wbSG8|IzOHwAnF+>*859!$?>$C>#3TQ%3YDZG$+n9Db|O^#?rTiyI5Y!2ZBinE9uxEYJraS{%=UQYpm0JmE+C^Z9y1H(TzR@AAmR7`03(5Er~fbf_6i*ps9r@~};LO_PQK)xI*fcHiTVz}0yZ&&8+M5MVsP^3sW9TdFgN<XayjwnRsU!?{FLPY^EO9j^$JO>Y@cTW)QTam7P47CM0P>a+aRFyr5`vS@fpS0uEVPRQgV&@{hAnPzzk`IqCWFrK|Ac{auzs-T87W&63yc+IDHaKz`roUz;#wVE6n30MOMOU{_PPi>M#*h+x7-@5&M&La<YR#9W!UI@H(=|3i$?<$FNsPsiH5r?c;u&@$QyN|qfwnk*NJ2nMZ<gTg;{irJNUhUKMGqr&*c`B8FsmPqg6m@Y=PJ4CTs9TI+umHMXf)}jnb!b)tYGithTLSNK4meTEu+nT=)_EjF%GxnJ(9O{375q6e+)xR0-fuI^2xU7Q~tNOgV`}{o*RO|_R~;QH$(guVlDi=2>_BNt5;qxmF;L%?=J(s=^I1b;;MD?zu`K>4eh#JPQ$uVFF73>s*!e}wM&<STtjX!e#b>wU`I35Hf~ZV1gXji+L9o$@o^DvVD<8SsP*7&$TofyCw8+tiApn;J4cLEaK$BS%%HZ3`EedFI{=euUuYCjo-YTSNBigF|A;Q>v!J{t%89PSXKeYQ1YTVvoBZG1v^WQ%qsp!8@oDxUoQKluA+sS5Q(k@z;&^7d-D4~yl8AP#^h8q<&Zkijv*M0PPNkvw%T_09Dy-l^)x|a9$MBp(vi5@&X-`-&WL`&dVEVrR%2V(&%@`}qerYA()!(jERXFfnl|6^gp6YFA;2@8JQ%#c59eC{>%=#qZEPjs}c4}>K3JB&1Ti2x_WWZo#cEZ9M7~ZGyq|)|i0ygAxnic~(8R?<?GyKD%Nh}AF+4Ps#UcVWPCcs=aMCdI_IwCJ<z)g!Qzc86Ng>OxKm>n;6x;9vz)7urFj%Cx>A{>L`zGKWUK1%y?bYpGeEFOF^I5i<b-Bd2W!4P9$k<_KbpVeV=E4+Zf?elXLu@k|?RSNyFH&}jQ3f*$RGGTS0a3EoY!!WesP=x7;oj&2yKU~q#t%RIfaVM*3$tq_X8qC9hcjBT*gE??|5Pl_tZ-BQ}C3Sw@^b!Ap3qZEpQot}U7c~Q{Jm9q)Y2&dBq*IKzIXjl+`?AW)IdCfQ1X9p4UyE~GSTDFX5YQVqc=^{{W3+Dpd$l5(X`@rKCbjFl>I;UVb=CUW!FcA=eVc5tvlGuv6X=~8%mV|hD+l_qqUKWr(uO%mTqKxaI$hEjj`ww+VEOmC2SV;(bKOkDg<?aa-cxzy$SN*J196uj#>)6yl*~aRdT^2g5n!~gwxgrhB>ze^$_0Ppd%+i^@Bo_Qm>C;zNkIxZ5GVsCh{}LMmg@Y@O_`gJVeQ-he?yxAjscDVJr}2lla&Dm2#>nY6hEOtE+c)FA;jP4Ov;JckMRXXwlir3t3h%Z$@UUp4_BoRy@9JmRz!$qkRcfv%Pox_IZZpGv?d&bOKd?5^FnYSuv8Kikx^rb8ClfZB*?ieM{HM~(Hkc3ogfhup%NAtU^W*H6>0ZTy-z<(2q)AC6{*&H!+D4^bnN28&B)RoqIFV*HJt$k&Mrb2t4pMFaRcqaFq&$H3lTC7hu9#Y?#syl4xmwO9j3h3dQ-U}CQzng7bK*^!sz<w6wMO|{tccvXB^r#s3L48c+dz03_v6z5~M;0B6IksQ(u)(l7T3PP;@+DCe+gMynI52k325iG%SKBXb{v`ai%MxHFE!<Jd-H6Fbx`!8l%yvaQHxQKmard&$CeO!-j<A3GIpR>@RV%hu{%AhDsqq>5d6sW_Tn_2LM1I@dXXA1UCg}1gDGF4boBPS7{BA7pzzWOI!Ksock5TAx1z6Sqqe)>v?>n5+-a{nn(R^Cio3{CJDkQ-HFi1uM_4E*~h;0v5u!YLizz-W0TFARK^L`pgedzM0xT-5*K^kJ9u}0s5syICC*V9DunNnAZB`Gie<_!c6rR~LwJl7c`~6z)Yy*jxIGP>H$)U1m(7rBpp4)_D-cu0mYlL(M9TJS7vi%BsYE>NPmx11lyhQaS!O&XL=GQFXCOxKpMf#u-k6{~lXgE(E}QR$;;TJ3=JXnlncgU|AfX6B*$@#n#M}%vD`Jfn<%pUDxe)cYy)m6<YQ6J^LM;oS<@h~9AQiKjdZ9&vJ}GBVk9Zomh)LK$V8~90X&Njr#U_a31l}W?1TSGBUJzNu{h^whP1FrN_w^dG#2t3q-#iEn74wmZ{^CC~#46&2IUy>S0tM@Yg{GGlCWOODSR_uz4s*JbuS6TYv@wmzVHBB&3B-_9$XFH5Oq5n53L?2drpyGqL%6I2Iv5QHCw8K<B8%z&m`54*y)t+x&=X?Z55yEy``yDewCujt8RKxS)GlJVW1*3g*_723dqjuy`c`CEP6Pu*cn?KDjK^kQ7V*@h3F8QC*|9o_&Wwikf2gQP%(Obykq5~v0&1Ly!ybPw^R^N*ZG-7DleCQ3MCgsAc9cDMvWDVSPr^6|8axRSvEO4##<~x~hFEAuR2ar8n4t*g)P0xxYPbDB6i#R=1F?4qhH03H$_tG(!7L0#b>`3E9IZ1twulJNRfa_|iu9maFd132Q$t296k1qPxoqUqP_5Efry@Z@U(mcmrNIvIk_jS&2%O~49CS2dmxW>8A&JfwF|!a8Y827*8&h|tm-^L1$%GZ+%!i)ktqJHFJ{Cm(VbU;$-<^yoJ}t7Ixfb7AG8LzK$R}7Lh;R`irAbUdm&0QqSP7cf5j{aMAq;U)lfMd1C5i1u%nq4^nMRT|qp5}v5;&QKf%XFEBFwmsLqY0sL)^N%Xy=5P>(Bows5xWid&HcYPG|#_00l@)ggX|Qk45@RukCzvO<-I^G1KCnX$yF{%d{#YRyqIHslv|bmn1Ty+MuuprNtveHz6|>H-ZJ(<j~w7V^$=c%A%Fo6sa+S3C8XqlUkd~LhoxBv(TY2!BUzMR(l}Nh)M`8sswy09@atsT(YM#JR=(ZyC7F#ZGqB9r=W?rz)f&OB2d$fMDVQfI%2cJXkdh;k82q(p`<8wjfo;E1(ZBYb}SPSv^9R%F~jh~njjNH#9W+)(WH|R32(*-o*4*%;*F6bo&O0XnSyo3uTNG+L26#|5R>t19$})$GyYTzlvqYA6YOj%5oD%?R%l~km&&^!V}Hm8@vQ%2j+7$(D|=iEoB?VCGP7-Ch|1vfs&AFy(Btsfk6|_8{fA9ozqGxm3Vehs>=&ph2>f8S*E$g&=oKFIa_N4lV}dBC<(P8yp1DX!9~hyKX=sNZbABaE7Qv%B<k%SSz(Eo8ud0EPQ3&r!IU*rm$Gj4PBtf$jawy(rcseY8et!GjP*v|1oR(VnOcmlPB-W5^BosTvaxThG2#2IBkA@zEA(Rz?$T*h?`J>E%5{4Hq5-AfV(F(&O4hPL5m9aq_u1jVM*FhAardYgPSb5J1i&dz!jLi((0n@|@08kJn1w+F~R9pjS4-}z?6rq?0jfbTmaTF|tkr>c0K!yMXfB--M0D!Tf9^=d#HCd*ucTIC4g9g&Rhao)n&@6Bcwah8q2fTcu0ZY2mdtAcy05oXy(+W48Y&5fFNGY-K1ZLjBJgs=RqYUzfS2`b~0lcd=4#cV`J@f(DIuy%9RuoQXR53vVmVDQVv8}PT!UeTeNM+7W<)aa46|SFH>xc7Rfmp@abg6*X?`fgLR!~saa8$fzH)g?20d<gtLR`U}-ajc!Zg!F|mm|TZ8>}i6d=14Rs!lndbER0-Hutem<Wo4siXVrFc0m1scu-r-BcubID|13hv4~Mhc)5A0H7E|4Rx|<GI~0XE2vjEjNIkS%KeRJ3zZaptB?|6=_CI#;1}p*R@z;};k^9**khKx3*OL*R<eP8^s^}l0Ig$tQm{5jkUpMQZ6;4M9P;zDH++aL$g2Z-tTFF#guY=j9jBet}14K<gNkVlvaW`faC+JTTG#zxp2w6~a*#o(&V<Bh8gzhm1biY<*z+1F{!B4%0pmEN)Y&e_XQq135we_#iXGI+FVoN#rvf!b1tt?(rNCZV=7-vs==rS9b{-%B21C|5kBg*{WnBoKad~(LB%nN!6@j|zY=}GZQ#<p7<u2lga$a8F)P*9Jj1ql8OW9V=Ky9~B=>GR_A7}*W1FY{|^N;h0zC(dzCVAm+5)2<h8COgF6dVcgq2C8mG;Hxc^SInJKUbHPa*~l#UPaZde3ow9MVjR6;gH4;bxTH6XKPih(Zbc}sR=%rhE2>MYjMVu7xfR4EsLbzI)8fmrLgtw|_@oaZoMC|E;j@Uu3RxIj%ct4HCKRgS<F-B+YQ*vm;5eYV51}C<3hl!8A)KVEit|sIxE}%mpYxWU{IpYOm<;C+Q&PN2CRFXm4Hb`-Y2vY;LW2XU1~InAS{p=Ot4;n?X7!$FXwelHKj6pzrqNM?U#Qc!>oz8l@P2=YKypvSZfEA;0g=)NLwgQN0$K_Crx<3GU6WGEHOj{aA~xr0z{BStg2?Ksc2yu&is7FuwIT!==MR!h9fIC=aAwfCZZ05w507qR_MO9!Vjo!*^x|h&0QG~$ro@WUs-zNjFRsz&3=!DJ8bfbE!A~Q<#WrjhfZeZpTakQ=SF2VbxF-M;AGHk%eddC2wp3a=xuJP82jRe}0Hp)H071N;z!&kPsI6qfWbm2u8u4_XFQHFeGztu03FvnV(4S9n`257&Xta+!7{<d!CV>Pnz~OCbfem7W;n*N6Wh%rD8)Rn-uAUZ%3fmq7;Bbl{)W!PcWUjD!lC{Z%3*vsUMCJysyGK$|cF6L-E4Drs$n^Zw`?KFfxhIj7Ct4Ez-zO6Va!CdSx6Z?#b7c1|E9*Z)9iz%@i%I(J6UekCP`)H>|4ZB=upgT|NikW`I7<2kl7{K#k9@daZ@P9l@fsnSLFC3Lw?Du`#<~UhPhd+@+(%8Yrpc)Y9j<spbWsTOT2eBwY{Bc5ox}$o7#qkZQdmY+RB)cf1M-UKu<)WE77dV{Hh2UhmN}j(j$0LL`YMwH^4&0K-i%#fwfSEv9#+{G$I};JGPENd6*w|bLtr5oNY7z1F8^7bvXc|(hY|#hG;&Kn8b(aQ$AUqGK*h-G`@+9}JRpV?6{FJyBx>mef6bV+%o2?w?Mx&P_H!5g^B2+ETJ}~6fLIm4bg(Npr>eu)SzY8dCk?zQ$>LZ}Y&zuKSA?J;@f@Ctfk1yoNU|E*>65<qSecphz1uEEmHFi)Xw3_22wAM85&U6Ce($eD5TYnFL2LN|i3k*WI?%4p%%PspvI=g;1}&sWZ5XmPLnKh|iarh;2(3U5Nl265@nI0VGHkd<*f>fwai!$<M$S=qfxCdfStL}@gi3k~#0#z9;U*f&^G|x`yoisFV{EfdKGCR7bbw|?rF%;Y&qn8w|MD?6q*c|m#7wQG7fx+L`%`6l$ONhnXpn>n+2r>Z{*em&OBDy9V|a&{oAxvLF9J3QXEbN#*Cf_+vq&T)Le#dX9=B?LduRvV_EGez8$(7L5&aL00Qz0H>YHDiPpR7p2z4|crt&3}0o0W0G$@(cp@l#V7O%R%bo#`P?~wPH)<xZ{nHPk}=mp`s2XsVYdp{g8bfK&x7`1X4^<jZwGAyFRzCKOWL%EJtIws;h^w4%N1z)ffVwH$&hy2E7jgYy`_L3jeWYwmFf>d2w@$!dWo(h9=(7q-&??Te}AF4=&z2Nk7xkH7fznY$3bpd!CaC$V$%QeDsGnG!@-NPdjZx+3B@?>)xeq^SQJmKCNijo=cf%Ev)(<lXR*zva!kn?$+YUyfJUK8dFkV|<~)qm<qx>I8F!`cB<Eb>xhRVhRM5Ry?tdaA>a?=yo^0y$jI%rAII;-e4LT4XxP-pLu>s`;-@^VtRCY&)#5TEA5NAl)AUMMM3q$1PVgcY9sMRX|*0QApyQ?_qB|Ty6a&@|?=n_M>{EEw5*7_i7)YkO-u2XjPFgKSZ2rDpywD>@{su=Wccy@@>O*S`(KbZT`uyUKrPjsH&Os)0Ls}l#~vW@+LMq^#_Wj%fr17se4vi-LuQR=ptD4tIqd1PDwnO%R(^Tv9@we4_!GQf}C#v>tS`-hjOQq`f<&-*?RRL%6a5bV4`a~7cl?k-<vbbE$xCW3ocB&k%-Xe?;_yWy$xFib;`|AP1moh&hgER3cbEWDikN00<J$kBD7=QU1Q)!=H^nWJH`!_lv?ClJni5E0+4y<diTdBgi8VgHNzbpQ&_?%g-d0YIYO?2O5aQ=44BRN?rK3@yVqj+V2>J9omT;(9yPOcn(pXv<?AS;d@(<$Hu*pSB5b&jjv4`ruZ$@S0Eq~rd8igLVeF3r^@bQ`fi1x@w|(2_1teFPPoJG5QNHLP*qJ=5gCs-6r2|k+i-X>31lYy{KcDAU0qOG{m4cr>vzpw?n!ry4ChuH&E7>3#r%vpTwW3t?d$;#)nP5qDGS@rLQT-B&DhZ*R(MOO_sXU=|kiim$$3C2^(a6RgO7KtZpPwnGUOz{G+c;*!2xN$wTIIy;JinY$cCo~zF8_mxV6g>Hot-068hHm8kLf&N@%(Cwk4128v>pvnN1f~EO69e<7xsMlT@K!1NyX`oa9<FFv?R7xV@sAOA;4;T47p|-^ZVCGeo$5H|0kInISx#fR$KyK>_th`Eq@XK8iSpZwYJqVux_y8X<$Sk$c{b-sZZ87f~smU9GNiKAV}!u5IC^EQhY>x($5mqZn~JbLDqrfTIf=pV5SFu>$oD<>gKDYrKAK=<x>AutX|u_Xk6UKWTl@<wzrEbyZ4V=V&bYJd!=M+(d_R$f(BI}!{mALJ90U&=Jgjx=d_6Vhlp6K7KhtG(bSNvf&ZCmK~%def@D5f&?9Iz{!WDhTD)(v?Lc_q{eD*^324>fidYit%0;TS8k1yuQOHPV67?yY^-uQeWMs07{aa#naHHX5D@6@J0y5q;0yzAGF*cr+g5N26`x`%bYU@csK|P4OVQ^QX@T!!EjPz}+A4-un&uM~)DD|mE5H8*{$N)A?t301phR(qaQtTytRxFnF>}vJ#{QaNT7Uz|m+%69g^yVKCO=!M_4n6>QNJQ*9jJ9urOM-OudpK7{cOT)SHICJQN$o2`(0-?w2pr-M84fY<c!wSO%e{Y4Mu-DqMpy`Ku=Xtv{#5VLSFT5AAo|aA{TKbQ;s;p`c)<%>h8@5Q7XlUPAVMODHN*$dM-aT5EfmE2UvPDvd=Zo%PIbX+48aUSyS2f=1|CF&R+fb|5(lT)3(m0a^<qR7rl|mMYHZarLlFp7(Hi<hwT+so8xy`4v(;5PuHgXRbi2yHo8QN>GNCB@A6_rSyFiZ_XugwJh37FJGC=L!8U)mBAIQFkDVZtI#&4$wk`26<P)CA31|U8!M0A)`HmbPf*%B?0hzCAZVhj-|m0hG#b`>%nDnvLIv+q!n^`eRDCP%O_g|y%I=CW!sShU0JS|j7b06?9lO}Yr8YKW)#&VN`4^mI|zkl1eOb*4TAn0O_ct-+c6hpFvYs^6Y<fxo;eRs$pliks-4tUJm2LvackYsjF7a9rvZlITjMSo>~;2<)!1a6uq>VD<mwfjMUC0~;1B?S@bLS9&Y1Cd6y5x~qf@R6tfiynUAzjM55P{tvkj))G4Nupx7uKyYageyPyt<|Y991Y`>z8m+pZFW_q0t@L~lxp4D)mIeS~T^)m%nWY)D5AM#|^un;PmwIgo1jQ}Ubw8o&ZkuqAz>SB%wo2As(^=>q0~|B2K2E_Ps>NDfl0k@032AftzdpU#3>R1jDCzD@<@{#xz`Zeyfo~|<Epd}Pg(_lh|LGyMM2e`gIbSKJhuybx+Q71|Ecr#~g$<#bbA;a0Zu+whKp0}3Ui`Q+ewxFKj13Vv*+#nT;v)}$UdG)Z{q12ORU~XV3?g0{(DTK>TxcJz;x!bZ(zxjLj2rQPe&#U`BjchViCvB^J!4Pf2Q=e|6mrT8r_a*k_Q}VncndZh?aEKmg$_bFpALmpTSCHGI9^cj+8@vhF)u_o-y1;e{JmYQI~ilqcUZ?F1^;0GJ3W?#y90}|L<`@4VB^A+U;{QgVZk8JG?f${6t>4b0iGdW9*LDtl&atF5B@m$7Fcaa$1I3LtiJ&vEGO*(B`BGKGXUHK3r9g<3EIH}8hyRVa__s`(WC=le*VllzPm0L?_f%I30YPu$regCBDA2v&$Ad>Nke?rIb{nl$gBaIGQd;PwZe^+)Qa!-18ewRh0-kIO7lPYW$sZ|jv@tFfOP%3_?tf*Kc$JZFJQ*KcScxt(~AvAE?48<o3&%;k+4)Y2j@FBdw$pQ$9STgbhI71a|LwsF~q0>6ZX(b)@H?lKRVMI?ys({WS3w8S)Y?J&2b(dC@mnav?+(ECI5aYA$?l;!60B1x#f{^6!<fiOa<1pNhYh_LEgCo6|y@1px?l2RRm%;bO!iniKQ{~?3IuCdr_!03AW?r9wgFS{81SZf{85DY`(NZ89P-~e%50lNF4Bd3K!CxIj6xbF;$lv;p+ZZ`>|j{ybGaPnFPpkQRdr@C?z24f}tor%#Kj^)!{>DWeCT@>6QtOtg=ozrO3s-1Kzr=b?!6x5|yQAS0F##5Cc98b5BGD7xoP1Woy`RV_V<GL^z<XG2abtHoth@AD-B#D}j;GIVR+TX1|I3Ed_m7&_vl-yzBA>4gl1h*W_LmN(K~V9-><b0KX3{43uNO+}oydi4De1P9RhFhQfb$0{J%^&mZwdjwfdhE{Bd%yqUeG$mHvOqYPm(8h1T-O0SDr`uH?sXD&$q746Btc@4oDHzFeN@YC&_gdPQGuH8py>$Dq_$Mlq~<v1tZGnncu0^lG`S-0-;#_x$>%^c`ds8bU~guWg(i3df49P!`WSIVJLm&&Z*`I3Zqk?@9Ld;hu=1d};xRx<xpi^9>sjHcABe>VK~Jye5Xsn|PWx8u-d@lH}?>p3&P-G3(zk7M6TV0Z;mYCM`{t<+yY377z6@c^EBetpS2T+8bl>lE;0GV5fV9=S!x&wn!8{e^Nr9?AeXJ0vDo;d|>S6CzBzGM!jn6CFEsF8C5C&F)O=@d7-PU#G%R5#!+H88zI?qyemtqCI8n_L3H5&t~w$r0JK`i8VBZPj)HIdpM=gevWUGP}0l*z3%`$M(uegi9;rdmnTq+Ne_%q0Vc1?cT13B)kF=Q&XR;UnolWq<FIjR?3`$A0kxxJ%k&`w>lOxDph#7^RT7XxYur5c<}iQ55^TYjTd&03lZ6?os7<YZ%@9v(GQMVT%Q;5-Z#)z_6`Nrx=#mPa)&3}QguHr|0nvnwW^DTS<3KFyZ7?#FIt?rM8Qt%IS!pI{yA?=xnX~zgoX}i<{z$Y3&q##q-Gg%0I=hR?7k8^s6^+V{;=GDHLJH-VQ9G^QfLC4c@(Fx|%zmqq7GXGb(vk;=fP4lO$@6=+$oZnJDo((Yr6A{<!3=Ws$ATHSHTMe@I!pw4<dXI_&ngm;a@yE^{UPS;jJf?pqF~vgx#W-47;|mdIRPexB@b}Y_@Fy3mS_U!{~GjsdqqKsmc)3b14FLYa%_Jbt5{Ty8<q9+n&1s}YpL*bA~w*!h@nDc*;l6Fhgf`O#M=0o`z!tYk5###|LaqszlZy4pcDxsW|PO|s-~*xUvhlc?qq30tCd;E{&+&5-0Y@FHrHs71|vsM1oq*aYGNX8UT!!TJjkx0;U593NHy3i!lzu^jH96@J}zLWW!leP`kf3`wX0c-|3fl8-)Iv#e6cP_Q@8<rAr-p22h_g5gUWG?{7#(F9<(TLpJ2eXEhJfC1+jikmcAgGbHN#7K`-s?hmls-S;Z6s#+^?rO8G6$4U2h<35+x7$QKW+wXFj`|1x6zE1ELowquV@*noF<#VNbw%(oeRqRDWrAHy~BK#Z>@MXbX@PI%-sgH0a{F^QxtR@=bPF=%-5maH>Xi%-R&wM$ko*pNO7i5%MS-!YEh^D-4}B3FzKn8Qlw{l-ff(>r0I8fV$?^99X4toBc<5Wy)2+>Gu)=?a;nOX8j@Dp7~LF)unDrKy;Sz#=RA#7Mg16NoYen_8ZJg`6Vmlezky2ghogncYe=pBbF+#d#6%lM(72=*UIC$kNqm`pzTaHwRM6jhSL*2gA#%5$ioK!DOjV6tyUrYab)S%-m&`k-W`aRUWlL)il_6=BFl~J5?p=x+0Y5cb!65>_j-oeJ;Yc3#hix)X{((g%TG+B-nuF^u4UumPFIGn@Pq&S$}k3u#BR<BE@mFD@d2S1o-}u`n^Cm^=*e7XB#{eQrdLmmN3XqLeKAO^`9_M!7u%H>4BrHzn_OMS-+pMfEN-LRq}v=Nv={B2l+AEb_8dZ{X!#=(z{)CuZsceYD-?fw=3rbgNbR~7F9;*)!n4j!M4{>o>jf*4a*R0pW%R#F8lA<pTiE1D!s}l$%Ewb!ZLcT4#HVL%VqaD{U$%*S<nTN{d%1sG)QZy6gPAiZ|TVm-|kxnfJ`A$9FO}g$#mQw^((|+FW<E`LW|4Y$In|;M{3ICcX&@4T|!*lhQ7IgZhr1V@yuVjkSfdosaA}l0E8EYgX537!jT};^Um&JX5eEbFf)w7?oDyq$&Ew>t8h$A&4rnkjJf7$sU$c4UR_P8wHZcP(Z82jDE%WrPkj4B`x%iG;<jxfKi$SMrFy6$j2)wpF@Ud_@wt!3?S9pU#w=L_b_uJJ@kz){+uj+SAqg!}Q`HSF5ew-6QX-^wW-4fiNlj`B3LvRDD*u5(X=F15gHmyby>wyWY5cd`V~Oj5Wd2=1EzP1}=W0L?i)mBq;iosN_*j~tyEnRD&Y?Z{wE<t^XPyawWzZ(E>ww4KD01C)Ydg&*0<7Y&<NJ0;oZJu;?@~gKGNK-5NC~<K;QYdakVxYXx5t85t9u=R`l;X{pKU;E_3*)pXIbdf&y>F+XeVn-XnXa0i}>uyb|{5RIa(N0{ozXDG-xePPFXI%Q%nn`)zs3OxMfJ14rdKro?KM;Rjc^2ZJ>*_5cP`UN4P<Vyah3<tE`qsPJ6`n5;v5;)%6brtER8SGT4Y8N3*ay;#O84#^LH{sMct^6!M1NJ1#Ufn(#=w-N@Uisht`e4wqJ8xRWTpVEgPgh*03UZzkfxF({JQs1-qEDN9z7gcV+=nu_c~0M~SYe_BJMK!EVlS8MR3Q`mAlD!}<dN&5@NWA$seKFei0vm3*QpbIZ;@Tpg}!DAaz+^SP5eEM4^5U5dEr~R1$mmJ&OC0S^?N?`3+2=WIPdkj<u0a|qI5-QNpC>`_Vm=F9gB*B+0@WOux9g};dozBmdWH;HPNmP&NO7Q?+HNf%$9RVi+E&&)M7;us<P{OdEBpR*~RXF9Tl&e=kyO@-zIxew>tjasI&Xtf;sltiIG#F7Kv?3ET<+Df<>)9qqL*Zy16h;G~1cQQy(JP_BT#!Jw_!Z`Y#)+XYACmvmTx`v@osDY-%qA!rcz9HJczAehprL6JbP^ncxZY^O!|MI#`{@9}gnAg+(5P6*Xi#9+hQG$DxP{JO42xzd!;sWGrW=uczWvl@v++=<FkfD}+WVFsXKuUaF3;Xvi@1BQocQ;gd#?D4do4_4M&w=Wy>4^)9ao)u@!3Y)U)$}>--&DUdhNpOh0MJAkr(%~SF$@h?sqeC^85CGD<-~Xs$b`NW<Jfo6jkwBxA(r+eV6b3_95Em;kx7QQ@9qB_kPuZ6~(#tZ}YSBGHrLe(zfs=XdfwwcIn$izgy4zT>bNN9C>v1^g~?O*lc~xc6(`;S~JtCjo4axWI-U4$=JsBd37u<yGpr>#=0$U!5k=%kS0C&RIspKaPopfnZN*wGzOt66~o|Kt^WAmC+FOFeg7L`7fB>r_&AFJl?3{KTqu2P9vXEQ_Il?&9vUB;-}Cm(JVlDNR#Xl(4=dKao2jB5)m|GlQWhOaSp>MScu0GRm=x}7XZ-Eka8{oM&j=;N_$Hc>Py2ARi=wC(KMW#SLN--|xEW@c4nzclq)nz0b%-))MJkhtG7}MIHi_6vwVKHv86VHlSy6Y_=^?IWwpKg<o>tDMtUFDaO7fV?8{;s9ut*%X;jmcPCIzX}Nt?}vqJ&6vppLq95-O~yO9U&2F44t8Z!W%Wa_hatu!;Ea5u69kLr8fTQ9VwxcI#!A+1{I)62%s=Q|W+E5TXO3(zz;-&J2nOlnHQ=(q^<HH?z_b>7b+z$!4Z!m|z%sW^1Y_Lk8>UFb?EFNyxEN$l{oiD}*G8H>CuHAZA`BV<&%dY&CNx*P&c=9~~#C6M3(b1^VOU=yp?^@hJC`?8w(`&DN}#pm>UpO{OT)@TIPG#9a>=ZHsL;`R-gj;>h@QE@IxP3YWw2=C`iza=R)^yVaRytijf^qI$LljDo|pDL`?c07U}|8P7%%i73)ZuM%)8;$21QmV4r1z|m!sGCe67WEo2{SzSs+UTj1L>x=!4S9j<4@=rYPYH)yPq;v}fQHO+TPcj3s8`+5LBKp9zR8+j`A&?}^tbVvOQ34t>`lh0UL$Yzfk$&lrqyzDxn}^EAMFFz2L8KFHNRgyA&M;L_Rf!@4QG`G#h^kyTNYSz{{-=ejo-mxm#NXX!w)OVQ>x?t)`&?VK!2k*axXSIFx{vtJxsumouG8h%`MKDYTl@TSpTB$ikP;onV$QT)&C8U&>HB-B+?+*Z#dRP;K>|d(&gM*gU5WdoBA;T-M1D`ck)+Fm3w!Q$s>}03<3(MV=bnoVCM?d+Jk-Bjj@%1Rb=|#tBloXfyuXVME^#CgQ@LHOZdcCV)iwfx>#DjmA4GT_=Jdb2KVJP44lv9jW0~A{R3jP6LaNPm$Hct}i&m&)bSyVlKma3h02mgJ3M5jAJj+rP3}f{H^ub4$8k`7cB0@x-q9KZePy*x>0uYD*kO&aA0lM#xV1KJWolh9pbxA;XUm1H|tk)%VOEp?`rxC77EBzpwqY{B=@(wPH)hQMd#4yxdhR%6z0k9clNL##>h$qeOxkXv=v8dpdXB3=Y0j)qG3Gk+4TBMu>UK&jkq<LKoyS5qEq0H*<!1&)v8njQ1wbJR;u5^La*(qnC*x87l<cDY^@WdSj1+Aur_Iv@`neFf@M&~^pC+SFSUhEhYm}Fkrvcwzo&%tuNB_KZ93=J{M5;hv<ZD)R-)Uhb_*mB(zDKcWRkpV2aW}icqnkN>x6<FVZ(d1Nr*;5-!gPM*>-Uq>5DxJ!UeEY+O#7MEQMy52Ed}fyX#s+dh=KK1STR*9I5s0NW=N0B@v(DhT?EZ=jm_t^b04Hm7*qk;UGUXC1@pR)0XdaVRk$7}n=Jw;dv3g$H>0Zx2>EM>}rxb3D!iQ@EpJCxVOJ5X`Lp+1b!bC(;m0wtdGzwEbLZC|~H5)_*3%C0dwUJmH%ptps%^TX0^70`>z;2vftOz$d7Av;9feKz4y}7S?`YR7<8>gJqfHm(e6~Bwpun~|H{r)@w^E`?OX!oZm6kzd#hrT9M64?6Cl{MZ0XRHZnzNVOld_;LUYZIwNbhj*%CrF~e9ym|1;t;SQ{Bwux<HV|g93TQUj6n9`oyX`fAG6@Lz!=~PPKn&9zC}w<wFf}YUv(whRj>+>2ro0ZQl9r(icseDt9Md65IW@0Hd^$~vvn(O(j5`BUz4r+c1eT_U;w|HWKgXaAdS_2LVT*;d-~NV!B6zdWjU>9&*NF5P@oE7wART9UjO?sXVFS9La!nLW0lQ#<ihJh%mxaw^B;;31;aBCV%*fKPb~f~PVQ^_c&$klu>(JoyV2bujN3=8mD*z8dUP*x)&spc9#lj8(=#5d;-MXtFEfg{&*UM`(ForSKH>A1E)VAPoW4RQ;hG3}8Ma=SQ2W0gE62xJNUb4lgzLA<V#Mhky3km~2Tf*fl3ejXrVFlu3mPiZAx-@1K<Q4UeLIkQ5Nuu87<$2Jl_a9xQE0x`8{BDTnmDlptSDGNqo5X!NHJl(JRxCVgI4rTqY)<1RN^Xa_=KQ2v)pz0B9BDTq-67B?#QH8AGV;m=Och0z$K11;4fxmRk(g?y{fgSv$HGMI_wZQD#Z_gvu#tkc!vG)wOyznZ$BZp(p{DD=zO*Mb45B<FU?kxPhF7VBVy+-jV=>+sMQ$O909{n)AQ3oNJg<JCM&>5bO5ZvR$f)+gHJ|e?zuK5>=v8lI6UzF$z270*fOiXa$ZS2t$UWe@ZLQTnewaa(55m^RK94tU8-kvAs%9Cz}A3bBW)TU*U?nJ9&2iXi=rRYFB`8?B_y<gRJV>x($z$@;?$IqW)4-_{c@A5uGO+l@2vz4)E*3eoN4y_>R;CD;2fL;3pj>ufKlbFAVX3<jjWEvv9iS&Pdqqe@)$g-ls_Kvx_)mNzF7J6EpPK2I#r~Xy($<)rQ8hWm@}6?x1S<GmJ%n?LK{5P{vKpu%4YKz3CzMVUnqgMVQh?z;iuMS-O>r27_^|8iO|+AIi`dX>j_3!$l^k`NekW6;7gljwh`KN!4}{qC}%t=BfqkvD#pdaS&}Q2ufm9*$d2O8P+*D0SH37K9khPrbL%)3B<5gqyF1^?#0btWtP*wIJA_g~!Q^P}gzBg7faHdj?vAkq#Lsr<$RbmdGWe~KG0?U0l+j1ol@_+=dfMWi>u#@{jH#?TOBZm-td}i(75p5Ry{Q0o#3++S@^zwI3hVDvSWc)SRuJZ8n(@h=g|T@|e9Ir+MTmA0qF(XO5eD198p`iFSN$xrvY3F3H1TEAN9#Ti7y8LT^uGCP`!0Qrrn&c<(SfsU-iirYHVNQL;0G*rO!=u<s1-Ir;fs;xT9M!$!86eSS<DfFHXd-hU-JtBsM|oFa1D(?4SjNCcYI>L1Xf8Qbd^-tw6!Q31q@6VC-l<HB^LjVz=SzVx!1NvFfnDFO~Nh|LCz6vJ-9uh$xi4rMmZT9KTV5SKy|LrNt<O^C5v05MY?ym!L8KpRY?S*ww-%LMwP!fVQ5k%fU>hO|37Lr?WIu~du2aIIXCGD(CK`yYl7wYpT)mq{>s2c`IdkhzmSHu1pcZD1{K!_?^Q9sP%#h-b2VsR+4C&hnsTXMrcZScJmhPkdC@hvzKe3U-(GDibC-If`JH9RCBz@EN_R-JH=ju--eS}uDcg?|$WwZRyZZ6w^7uf7zcV^oxd19c$WNm1gNgKVO*UOamee48kj|lA7ejsS8~Is9qUiodDY;{)w?r?M`|kD--eCsfjm}Br;(w8NI2C~`pZ7Z%kHU<)t<nfD@IG$Vv}$F53-~65qB~obOTZ;vy3o*j46IVCrum_mbr3V}u8WlmdQu?yX>kMfM(=mk3y=akl1Ogc9e6+a56KfX75fveN5b&YOJnfCMUHk+TFR-Oy|&J5vPy^qp$C;r)1s&pN&#6_9nF$TC_E!&EGmI}FLMz)62=5;N5b!L`k!kR1Z*W_1(#6}y_wBpJpe%;qRwXuKXd}B@0OW@z!$4^jkh_U4i;c0t++PXD~py&@URP+`}H9$fcZtP?XZJ1p)rEm2I;NF4WF1&knEwSxvKszV7E^?SQ9jqBrvmBK%lwIY@zRlY@AD4noc?_EP$vpN<{L>y&K_M$|~*_O=7O+ad;3AY)R(2U`ZO7DC$xE%2D`kZbu}2-G7Y?%qmQ|b`kSE<+Fp)K#~LAjWIxuH&tZ@|Dfi6hx+Xb2tpc%0tKo-0wVulCY1~<(u|MjF%)BBU=?<-WUU7yj&?zl3+@~%slxvEw~B&quYj?5khRKfUxTZju3<?YSOf(s;I<&C+Hr{cN^e5`a?-j+q_GH&w+{<Y6<NU~3vsp1@dO@?j=n#CHLKPdooN592>86R1MH}z=4YeoP8sU7?l{a;<y>MVqU!`47mdy;;|0v!sfeurS}q+46XI})3aDNC)ME63xE1Xs8UaW%16vV0m^h}>83bTGP5+f%Q?>P{e4HKF^if@2;-Eb=7^gP#T;MsN`307j+tc7J(vZX4>2-?U)bg={OD;Vp`)sEM4ZL=Ne{A*<^_p$93Hx`Wmo-KALI@B#$HK1w&9JxIWV7+ITPMq&H%1TPyk~?BgjPMap1eohL?0t9Gj>%t>LyXwEFJn4Z>hi4LZ8WUr$xFDYBz4i!$aeuwy;XFm|ea;XhP^Sy(@SBRFJ(A$koTAA2#L#PqB6hohwmgZk<0&rOo=p6B2p*a)y?eHSJdTkX=N$Kwb1{^sjQBn9}8Rh7mAf>`Um%Yf9!UFP0ApeIm8h7cu1ZYn(!FYi%)@v<50$TWY7`lX+$i|0Z`=Zr-b(JQQU@4{X#ej~4c-ZN>Cw-?;hKfxP4M=7KGaf_OT8%V$;9VSk2UXf@cbhZ54YA{zC;OUg1HOmj|xzq%F|4VozQK?ToH1H<b`q|xq9r1jIXt^k9prX*z_5M3G)EoEIt5)8*9y>`*vgX30F(0@s3?kWJ?oE?*Q{8)HL&eHxLX@>6>Ib&1O$F3UO@^s^UY~xL?g($ID0{JE^If)S{7&$uq@g$fm<~b<-qOI&2F>j-Tup%17&C1bJsoqFm<~%UaI}}0a%FZ9-_`MW4zbqLk6=^H!PUQ<dTnk8k3!;(Da+>0T0vcu?ON<zzz>?eW8NC+L1@b|0pSt#R%GcMrjS>)%=&@1;r-uw4{7i{b+Pz~S$O`R0hfLGxq_c0JHixx)H5P8gbBESnlSYmM=o^XHv$E#9UE7IB)utNt<~q`68V0Bc7D8cK8g=YEr!@d~*Y*<YdUIJI+`TITi<2dad{VgD-im7hbo9F@ZuPC3kkQ$__P&xYoC-Ix2M7d-q<i9qWTGWq_uAi{K;@3nTeHPNKy8)e&k=3`WSu20#{w<^WOZ8lUe&?*a%bZbbBgH5xAy3#$wJ&>-t}%qM{xmn)uN%q{86RS1<SA15QpQSE(dE;<iH?!TXnGMd!@c<Eo14%r_Onn;&eiFOApVBeYtk*G9aJtX%P)=jbNrJhM9NiwZ@R{D_q=2o`5sln-ttYDY`knnC2MZ6-RikbEI!5%v8K^&!%!3EXJ%~9Rb@A)tjRO=ts?ib`6`WLg-q4F&T1~_#(4Yl@fIVQ-$<dl}Vy@@+6XH{ikvdk8pc1de?;F;{Mz2*uv_Ej5<1yw%~ct^kTBg)~^WE4B;4?qLx@GTiAimPB2rE+=MHo{axe20_o-ACb*uM`MW`p<R9#Mj(~aYZeHN9w1wv&QSv7WzKe0bhy*6)-|yE!JG~e&)bD~!)>(Q!<vI7s*4^+xtsX@A;79PHZ3|U!_Pf84vsTxxI2Rahjp{7+rA>Vlm6wyEB=v*nMdXoJxz3=0<Pk(Kzsb<Nh=M6(xa&VmefI(&0)VFLBi4N`Ty`G9_({$#5we-6c!Tv6E7OyDo8R4rDF&lnUU%IhMIFSsEK|PKq}CpeYHtMR45dD-XpnT9xH)2sA0{!g$-h7dp!2HQU3{jBw!T%Ly5yCQ)hP4e^_z4EEk%*@>*F>6U}EY27vc?-Cx3%<rgkaQ3!$nX+<2k%$S3TAjwP`01}ToVVRbf{rWm;9tZvh8UO^I<d^!-l|Iu1!5IKTH&I)C-)i5+KRv!lR#?!U+C(Cgj;dKPq^Qm}w3bM(`=@BANAEkD#-W2Pcn+W`Z3h%hI?JV`slL0FWkpB0$Yq%bU*)f0;>}<i(5n}=GPXy;-Sx&Zj&>Q_V2pdNShJ6tqr#Yswdq?Oh?4Kw?cy3LrDzCQNx!Oo4E!#QyUIJzrMFAjbcut{r!_)~t#P}SVEbs&hHVUKhC9@I7#7qhw%n<1d@1Qn?G|c@b%yp$NBh0u(MNneKuk=NJ`dT~tncEzrqj=?juveHCb|akmAk_$&7Nn4~>B>g0p`)M1;ec&r@S^IhV@-oPzQPD?hjK4<UN~Z1ErE6zPE6NrsLh18O5lBgev2wC!30+tKI}G{e)jgXi7AR)+!)R?!md_yv{khY5^h{E;uTRAc+rDJxH|@pBCt67SPMOtN6!%z0MZ8Zwoqc&&hc&rf7ZXz9F4SeH-`ciPP$pou>hha{3=hw4s3rvX6QwK%wZs?iTC4CQ%s0_M5&zmV;r-i1gS{RdAA`&ui7pKKVcLItEd8xk&9QNGegpsbe$T6C_n9BMbXB&5|I~Y5sGc({D=GrsC4Ov-GL0^=d^<mWEdXkg2|r8rN-;r7sEgOm)U<PCw8bQNh)0%r8#Nf{0Fbte$;NHreV8>qyyFCpHn*+{CKFyVo3PY*Pi0el<&ue_9TVb8i{lbO({f8i^!xJm$H{h7&}@uop_9=^Q@Zhfn~xO%OQP^J0yhrkUPP456@RTIC<EI=&d}I!Ax9+-j?+NgHNSqDWCgXl4#l}n)6Pdum~5Dy)w1EU~JW*MY33%7PYE~U@6bG4LgQWpiI5s2+lAZdLn#<#HV2(GQ|Zv_qSO9n}42xh{AW<Wg-%#(6h*`196#~4D)XV3~n4OnF{2_QvpdOw%X-@&&i^{heFHOdalaUyry4{EZv@c^*b6H!g>ASfOD^(uLT)ZJ3Xg&kk8S!P0c+J+&&SWk#UMCJo)X0Y7<+~c6$CqY2Za|@+)=q4P&$3iUbcSi7N#0--e*AnCJ&JN!54oK~nTP0r|_!Mp_x|$cch<;J!7|glkWNou21Jh>)8I{jgR%69PU9`?!LYU9&a45v-%gEoQI_63Ypa$b5g38K4(zeW6@KYxsbIs$7VxykiPsd%YsqTWurR36BW=|Km?8{5quEv+#&I4a)b~H`|8?eY4W>(QS+?WGuDiW5Vj}u?uOpuUqE2%FwZ-eJcyFTJQ|qsEys8(EE@`;;bN`Sm<-Yg~~I0yWifTM0$HhIj6{v3&rk^Ar(m*one`R#s3nyruLW@_CwwA>0URa=!S~lcdl8SM8B_2Cy=8*D`(Tne$g$Oa|8gh$e}uL38E&{%G{pQEU)OttZ&M}(|H>agRh>Y`Y?zoUTsd4yGyC<it$AQb(x1}alID#<;E0%jhoG?NyBu4+?OXKgQ;!`0C2-MZv<<sh4Ye8A)Da;2e?vJ{0#-7p!1RHIcGi};>iD=b~{hy<wBEGsz}QtPLoD`KTKmJ#$m~kxXN;Gu-Pv%&*rmzf>ytZYD7ejlZP@(5p`d2W{w_6=Z-L!YhVXL=ryjH_MT~a74cBM3XnW8%9ip8Mc8qNwqa7kramP5>OnAzJ{<!%b<)Fduku{#bz}8JudkES|K}tmS+82!`UpD}-b#6iE_@JkI&{&i*JQfG6ps~}2x#|GmE%4^32rvewWwCsOnGe@Za|RW;B9JSWfdy%EVZRDn`P5DY^)T(6h*{Q+GeItWGB-;k8eFT)ntDEYwH;VZ#w=~0?cXrZ=~}UE5#A7Lm><q5RZe_f0lk|s)iQz9S2D<S~#v}Ye;iRF=Zd^<EN6{iW3vWCPowuVQk%Qis%wwk^MfoyY_q4-9~JbSKl5FwrJW7EA8x1LzfSbgPK)vVb12g=D;@NmIzs(w$}BLH7b;?C2%@=$IX7g2DCAVhD8ZPBO`NTj3rlHjQUY65@sXbdzNZB`px4*aqk!EPqeOjXBT#?F!_fgMgw=&d3}=-$wlEa46@6LWH}D3m5aLv`UDsJ$1UOaC0h8rGN9N{llGb?6GY!G?3-1-ZxDwQdr7sIRh30Mi9LoTi*Fu^BFQQ9=4)OpbCpCmKd70kiFK@;Qz#aw!9XTK#TXZYYL%!wP3J=(fCQ|I-@JD+w9{CmguF)^mm}*B%r5L7?ZNOsAnqo+QB3q=R8KOZqZZqF0rY$Tho!vIn0T6>N|q#4m;SD3IoB}eZ2=F&=c*F|BX|xxCbqt18~>pjZ4Na(=3UGzIvnXKBmfrc4HFu)Qm1nNOYbU4T#!)o3C)9SGq&<&vt%0!E|maDXFi^jKZ`kA8pE?`gf*qVnC#QvXwz=2i?5q1n`q7)Bv>NniY!B*DL0<pz%clNFXLf_^A3Wr_1igjaYDUJh2RK0K!UHai%TUP7kBJ9i2my$6p;nFgz3d;3ZkhZsxeClzkq&MMLwhQ5Ki|G$4$N1vP+*QQg{1w*jEnD=XBn*VCFG1y59M5?D1fpR&G?1yWUlIN4Nsd2r%h&4fgmG2d-;4iOmSH{D<6_E8Wsb2ok1TQj3X~1&DKCw7*DIl*N!R8N0#lm7k>3rP=WeMS7@kp~5gRaQfb94_TA;-}#NZMwije_d7I=2Ra956@<Y>kPWuFZ;Fn<C1ryBN0UhI{F?f`zq?ZfwSm*~K*^5qk$47EF#sqtWYMMeyw=!4XT3{Qm`DM?i48KS8ZV%q{fZC<MLDR;(*bG~2EE~39H}&3H~hnFs1J_=R84gOO?f2B!mUv0E7Wt~KNM1eFhu}(1bDin&^<J;c(~TpwWQ|^!ulL<956cLn9d|ot4kKX0jt4@Ozt`o)B~HG&lo(>1Sz;_l2pRE$Re^%f>IA!V2n}>W#D~yJ-xMd1sJeW3zHiih2>I`EatgJZ6fq&ajv6BspovagD-*_C+49D_O_;9ZyaLos@pn~wlZCz&yt^Lbx-qw;N-5sy)?hGE9|G`MfoWh(<8w%S2f;T1cS4A#V^2yV?wZsJN7lb%c<C%g8-Vogg+YV9}jc;t&@fz0D&zz@~huSGK|G=aO>xXTqhA+tV|5u;Qow;2QED}Q4?ubL;#bQVyyI(mVgR+eG9IU<z4T30w(&d;!)WD^mqjlx372s0i0{IieOiOaS3j(H;30OqAJC>JaDl~iUcS-=z&VqA%Tjcl@EDjmL0L{cExl0S7*4kS~3BDYPd+&3lKyQX>VKm12u(MTh_bieDG_M>?t&GD0f9AlWo#t#fW@>brULcrL8KZd;d9bw1cwEb%xQ)y>N|PvTBxNXCji$3K0%?lxo3ZGR&m>>8jcQ67yWFLp;9h?@_e(V;;{}U)!@UKy^Cv6_P_Dh>7vGLNO|(y%G6@fe^54!Wpq}r+7OqxF5;iozrc^O3J0JWFCET{n&yf#S9b#rTErPP%gAk#u%If8RHy&Y|&2oO8|9S#1q+KRew}sb^H2O*O}uTMTz8Sqn|}So2a3Zs`cBJ2Tp=Ans(*ir|5#ed9+-kvYPL=9ORdPHLp?gnThNWHf{Ro+0Y(Ufv;i-(_bQ0!S@yW(V)Wp*cOQzu|%16vVojJjd*;bWEVkj@lCdQ1JwSc%(TRJ^Ze`DWK%B#@)(3J55xB(J-M-82Mxt+7^r8I%K!O^0P&O_0;4Ce)34&UKnZWU`bQx<vX=VwiC!%Uc*3=lLyrBcEiyhCAF$q95b(Huxq?6b)S*ddLj+0{OXU|}$wSRn0zefSeY0$Ez_Xkrxr70krG0agjmR($8tlUXKfGv)2Fb1dI^}ol<CndLaG9k(Xl~)!tdDS<q*r6Zgbjq{n3optAmIOf@}bS(XdJ8g1L8?wHr#?=haJ)DWbl^elCR;PWWFU1=vlF7nic~z=7jHC30C6C8hvE2)$xi0XgiqB(M^IDcsYoYJrj7@U@{7adx(@{3&b9efE<v3ZE}PI+PB$uys)$+ZNZzv6B(W{BAp6Hf46Wa7_Ol5^xXmU&XvkZW22vGRi^??w5)Z?Nfn(x>*$;b_@5n^W^B4X!t7U?<(C;?@c1u;^?57`PW8G);|;<6MDt~i%?#iun4~CE)*LV{k13BL<tNi}MArL!(RQpva9(+E%kF9A=JnH-o97F)jRpdq7%z>#JFa0&qT_zhySbh=;rF>JEI0@`<@$V#H5>sUbFmIj5tOUszmmBBonrGjgOebU`d9gB(|J6SUQD63_&IcuY+CS@4?~WZ*u?+!8Klep@EF2+(5rA&bKUNfYPX}I)<84&Ru2vyF9c-6Fh{gBfaZ!0hM5f@vp*(1v+5W~y;}^Pq81E$U)7{~sRSged6IeQ_<lkPS#T~h7CR@cL0z-oz){3VgS`=9htY?`T-}Rgf5fmXP}an__|_+nj5n;EJv|l{pY$>PABl5-r9&~p%`%r^BJTm=-GOB|yVUhGDM7+QlJ%?8q+_$UPScA#ywaxi8}=kMucr{pepSz$Mfi&U9q~lWnxonaoUDrXcX>|;=0*bONnzY~BA!0DMOk{7Skyw_%p#oIfl!{70jH)DgBBxIP9w6BotRS?z=_aexC*7h&JC3jR@va_5_8;}$(n<(q#BTrw(U+Sf<uHV6Sj36dM6f!-xg^gvBZ9CHUiq3SR6heOSEkO3;=8Z02ta`0C2_*t%h&kPc=o58eYF&!z%vRe$LqbKkKrrh7wO%M`W_QdlRMPw#zXQfdqhLV95ct0ipp;MO9J+zZPjpHAN(nO#<PZ&$XUVlW<28>tea*>cBk)G@s*H7)b;M(-e$^=}A`)6(|3Y<l&q?_en-iHq94_F%Z+(V;H}@-?q&?&LF925%L1HN`-~?{p5pyut*RMG+O$dARr*FM{}*KeyUr(DW!Pz)t9U*Pjgt?w$`xhWtZkm%HVXtBn(ot-`BF%FsvCE(;5sm_?M5G9*T;RShHwtagdFCl}5|PyEm@!HZ6fT8>_zoq&?OrAo_=f2gv>a2sA*5w4U4{jTI%6brErKqho`bJ0%IInXoeYZ$wMur4hOn01{wcZ}11z=fxMSVDQPh(B1_ZJPVbHr84<waR4wo>)#6tS^-?~%t*eQE|%=tY#kBOhn<e+{#xj;*7=>WX4-P_I}RMP|BP3}h@SN={TU0Mk-`Hp#%mDGLXf2ZGqB(q7@&Xzw1!?l<0&+du(TO!e*wCIqPPNusBw+v(P%Ub2+y~rHF>t81#!;gnV4v1W-FmlFr4)juShjhlE$z;V)FoFJ;7K%u+cd@fIv8a00)V-x`4k}$B-~ULv<h^vfQ70oui6Hxwr_=ZDvdjL(=mw96aCvao^Yzk-8lA03ROsqGkU>DchSq=~`Qy3b%)p?zCN3l@^PGkYc<(XU@hceN69>{PwHynM~v}8Lm$IkaxPzyLpWhL9Ie*xK!nl2=>O$P$K^fn`$hUJd!MJOqa=}FMMHkpS^AH;`6zjZE0!(x7MEKx2rX?_Kg;Yg)NrEdUjNpclrwqrI`Y8*x#e*B^0<^NF>j8`R1Gb;S)*^3m-f5T`H}SN|j;83)zyKLOMwqyu`|5aG6+v6^a@sh0^0nVdh|<yzE61iBVG4)?|AnL(-Pxzsa)fEz8Q-r+pk2^-pTiq3Z1a%|?59-z9cBA-fCz0xy<}l}S(jX`c5U2Q?_c(py67=eCZZJUpe{Ywih|n;9;ysH&ky(H7I<FXXmu^7330D^2y_e8vpe^&q$3{$10rA%P`G=;jAa2{59;7m1KCgE&AUu!9h`rh5DilnNClOo$+H)u7TW!)Q#c)NyD4anMAT6%O5Qy$A+WxPVOX?g(wbrZ*Z>Uf?FVK#jy@S>}*8^qiYCZL9dgu*%lIn5&JVrUq`6rgFfop@vq#j_3_3y~{+BWt~Yf3=0{}TgLUDwVbZ&q9zY?5Dqx8#lUX6oQnuDbuyVW_R$uJQ~DOS#mYl5wk-oIu(f|S3ysD5Ii<_Ou~|4YU+2ct?a-X=#2b_}7tf7pPxg*uR`;32!vRGyI^LO>a3)^kCm3Sj%D|NfZ&l>(wQ>wIGIv%LSN~EZE6z!g%D9biH?un~7G&B{{$pFI<lI!Fi5-;iiLAr`uk`uzLRjV0P;3WJ%~38F?xs;k^4&@S8@}mmTkdg>nw?Gy%0zqfgcW0@@^@m(Uiq|1leDK)+ImQfV#r3=6o#Oj&D@o0XY!2LpNB-}y^~ky9M7o|*ZS1w$;rrVg%$>_#1M**jZ)gaQ=*QBW~9G?8j~#Sk+a4KQdnUm9gppF5^L@Bt!#)&E}w)JbT6EIRtdGpeNLlVIg)-Qk0cG&>X?pu1S!*Y4Q|*L<`Ks}rB99qD=?^G6&2f8Hk2(P`5X=1hE!vy+nVvS`7&AA-q;<wubs`-?hi)=!^6N#$78gf95lk$F0AmM=5AX;HTv2aTC=ZVFmGMgZ%|M;{m7LISknk=6lK(SVL{`?hX>axke?7_9^}V;+{jW;CnRT`voD>1f(k5%&Tp!!ij~$GiR<d_42<m~@Wb)gc6GG1u`YJM;TpsKawvzA5d;m^eX#@!5KZYq1~uD(dTnH<+bW%gy!-q10|*d~rar27ofS()_*{GTwxXp~hh|*N$6>Dze(xYWSojJ}6f7oKROybXlQo)<m6PYR4jdd26<`A-00jbIAb`g`(%y}Rb$-lw>ud~qbEAaV5Fdz=W->KW2`j9BY~DI62Qho47UY}99IVa-ijxsm25V{GI;s1#&zkYMb0Q#BbT)NHk(||QrPVIDDJL7vW*Mc6KwQ$}v$D>|kgSi%iq)->X2buFb98@5SKGerDwUQ-e(D_SQd;+Nm)T%m`Q0rmOu*dPc-MYi?ART|K7XP3Mm8Mz_U&{KBNr}$N@2BWw-4%yC@3BbEUD*I)$iR#DluTQ(^_xlQ5H?vjoIZZVfe$TgQjU&cU@QZv_i|%lnqJ*#1fG<N?0K&se+R2^ik;0C0D8AEyL-ms_Og+viqa@%tgUAe6@S7?QFIWnBu5ZxY@Z9&;YYA03;+3i39R@I3A5c98UB-v_Z!c4bH`i<dmp9g+vqxQ9_tOzyJuqKoB4RF9v&vI{Wqpls-MDKpNmGH2Mo#;+cw?kdU~npd;ocqME#VP@ZiY;llLo#}X6{O!yw{4>LY`{PzlQJ|bP6YJwL(0-AM-+?dDO))h&3z7rX<`+-!}LBPC?1hz@$sc3y+n37Vgp;dG^zIne=UH9~RCPS#~Co5U1hV5JB4Z{O4LG99+x~yHc)p?&v7)8uxU}WN3SM;gBiB2?z{`t?!?|*h2t7hmzZPr2Ay|#&wm<u7Tl12DWs!eZ)(rP(#deaHd{!05Wc4EcU0d5AESbhfvbqxj?NdxUff^c|xj5zoTEF#rOO&)i+&SDfAfkpT@lSgqy-z@7ja-qZ#6Nf!pBWw64387`CIbku)hG=?|*NW}ysGB4G8fX%mCPzM+Zka(}+PZB~R$~vwa99hehhg0~Wr%&LjA+$!Id>l6U|TiwdW2WjP6a|cBbC_K5GP|ncVfAz!n|nHg9b}mKY$R}u^YTGyr;Am_Pl+MZUHeBNdqTXtT8CIvyP5rJhdcuAf2xxosskn>ifZ~lIeHnr5n__r|+&8vX;A>mOtKk-)uuY*Kfw)J}!1RcbpKC4|vi5f#PJ>W+<?HuwXlUj%w&H+Q^fNNX!!kB}&LFQM-?>kM2zLuh00T+$IvKL#&n@GqeM!^bGc-f8q78#=(q_ar-rbBgUsE_KjqQWp~%u8w#DYMgl=x=i`8)^;gVC-Mk}4*3Dks(62<3d+5puQFg6o#{%BUU27YU@YaegYWvj8;S+?@2F3r7=ax)m17D$4r@7Vu1;*kdC>@%-E^M13n8rN=<~GF&A7AqiOcd$$;^;M`zH<#}FkwhEI$nRwNC^p{*r|JIS!nTTnkmj&!WZ2o%psK3yn9zyw7H-$@&J2L|8A?M9v{^f+<oDkS!CWb3%=Q{)IcTWrUPKuQ~wk4P*;sHhR^B)L<-tM9Okd9g~nBT1AhjB$?G6zO`)`k%%|o`5Bm#1qE;b3I7$e4)r*85=2I`fE|)B=xY1I})$GU6#>|q$U<(TSxH?}$4wj%XBfM6PI&wnr%?37cMrXaxNAGkF<MnBm@zQVAxL+X+%|Kd^PgCw8E_)JK%m=`oMOh|56ZmDEc`UsZO?`U6U8-8|o_j>qeVS(}6M`_M7%f}uKojOS9`xPL;$FsG*(`3;5KQb!6(iSm*(F_<WO2}L%n)O68~7hG;^L~NV&;#OEo;drvwORW%JY(8lHGh$ifl=b_QJ$8ZXuI_x{nqIpn2Kas17yi|H+XW+F1b#_3T9>3SMl1$9rc3Jve7c`0~U!5|F{;^v6@Z=%9y;bKs}uv8juKkKn1mtSu1c>{HG1*;F}Tz6%3_?ptj`0hnE}{81@3Uju=XCz5zPQHs|9RJHhjK+;x)=LP{HC@gv?)r~ok5x;0V!vG~>%`Kzs;Sm#P_={VDq0B@>FN|3Lvz%dZFUs6VYCWt(@?Lnh5iL=pT$$4mS_n*Iey!{03bE_d%3+VLRy~-sizgO@8nPAr$;Aa$CfH6j1AM_%?XvQ@WBo5b-c|=XPrFUl_`T^US}0b9$~@k9u%LsKQ$;BjHw6mA{(Ux&TJ0k^!W23mFA$DM6`k@kV@!x9iT!L4s*ro2mT5He6W9oPXYiOW4AC(I?#wbOo*J|MAagtE7UK~W34)N|gQ&8^wu9bnhpKu*fO8~(ZNgtgrcR?E*RLNiaR4isPUe@t9E7*LVz;BL3Vy-S&7Qbv*AAzOgMAk*z{5An^yHhg;wT0`r50qqlJ7d<rw>JMBmj=aEU>l|s&lXb@S%v~WHerccay}8mm{d~uS!|9*R->K(@$6{CC0Fegbfo6M}689A57$Vxlyh$CKwEt-+>mG;7%m-GF(flmna)u@IwWw=h{Hm^jco=<s1W#>U0An!FUEr3C=m@SrljeGwKXtGyC<HslH5WTp)U@=bXB?%2dDiE#x73hA=fa<{1e<+rX-as3OjtW%8wa@7Vwl<>>0z%~H-klIhFf7UFZ5M{KTinvU0<Gp2LgX~zI1V#qk5es0C3RUqC@FG`~9j+wp&`Ag(BJyPu;tBPej#*r{XSre>R0%-F{EBOx8T71GF;q%S?!jZIO5v!NIAn~7e-Wpvs>m_rpk75mf1U7y6saog{_{T=K++(c#=U4aWTAB-f7+8I`YYY{F_T&Zu+)ZznZq{Pf4RXh2vzvepd}VcGpXh!eyPvT^ykE{dsB2v{vELqah?N_Hxgt&pB+5}C???7hY~TR=M(!JRJ|ay3D!8Usqp9Z(>}59BsmsMjhG$SB=pa$rkNYpCe74OD|H;xy{u@!rX^(Tp7eq@9wqq^pc6d7-n|Tz|7V??hvLN6$@!FyM+#P3aT$EF4GzA5v<mEX1!vl(@$<f{29S$|5*yPOj@T$@oY{($?9eEG}@&qk9uD7zX$@4beG#6;t?hx`oFSFAjs;`4J>4;&VIBFXZjuTE(Z_wrN*)!E2k%-{=*t2WY<|481{ir*!QY|1IjCHG9$3=?s&?oB0-cmTfn4)=^7V_;#6-h^kn5+jFVB>P1weWs3{022K1(OWbDK0eo!*DECDFxu=$F2p5lvvnr-(j#krqoc$<VVHw^n#*95w6zXb&VSF_J!=_5OjIG7<nN<Nshv&-F5+4YEDjxtSUi*yIVetdf;js%<eKbiW>;UfSKm}g5*1az!P=audDIW@S*R@CQle(V%IPna}E?Bx{j4-H?;!+VRQPGOGFXWLL?On#-T&fNqEe*Kw_|h%B7b5nZYFxN)Q2pOE|OL9!TUz##ohr4V|?R;W;G2F2hSDTzH8d7(s(vM{jlNyg9A&5uOy3Va$|v4GKT>SLtgJCBgEgC(9aL-P}Un5RpxX6Ul%e_C90B@dj4m%t8yV#9Gsffx#;vN0>v?Lh2+kCMVi$0K;)4K1WW3$Rou*=YP!#rlz;6T^fwVkJ+Xw>Hwd#nOC^X-|BUH7;*?WjP2g1<OB?hF)*lWQYXTTfkliZN@M`;c~v(&3Ylb!iGY#2P)y|5Jn6BljtMRoU=zoL!YZOSx>?#(qWFw;?dHa6)+N=94LZYSn6V!umy-Cr0fRT`E+eu%Oujfw>sx!+2IaFzaB`-yI>?jjm6x4n1AYw9fcOHqB<&spe#u<o9e|a&c70_8n%h6xUo2=b;jc`%{mcQ%CR;gx<5zR}I7*cSQ&1D($@&0#5bfZ`jww!UpJQ@0R5z_VGKy<-zaY4{x`B1KZ;vfPlTC?@9A!7%6+4h7m4lC{A!Xq}`b!(R;D$wkYUi>GRYkGMYi<=0A!tn(!iwx^Fh6-Y$!pEDmNklm1opRR^P@U~Q__;*SYS^5yT+C_F5WgE!$I|Cr@L?dLmV?C5*O^BOt#R9%GYfkQH6$SBHNbV<i&sge!~oJg^%H>q7f8YA0X-hLs=n!BW>iVncOy@+e1(OO9)W4hhkU~wl=Q_z<LT6-8%T?m3!V(42VdeO?t!k?%LVm_n_?9|4}?<aqOCo2Caj3Ft#kXVwZOvrgn1FaLut!3R0)aPfeZV-6oUW#;pZuM990r3CtZ=vIrE^w1VkeU6)e6#Nx$pSqnpy+X7iGt#4X~IfXK8RE?FEZTZ(bPJc42NaM~#E_~yIG=kT1&G}PBbQBHS*o6%+fA*vq?Ub$#zY(L-`+*}G=ld*|Nt2G0*|Ny`qvTQBy-FJUC`q@P!m9O(`3z!bzE#9Ab}*$c=vEwXA+-k9QwA0mqi8R$v%a=523F<QosunqB$<vvAcm@_d$-@xJ>L+-`KKq|q=$7v`z4%9M0BrHV|lN*`8ulM$M1mDm3-mH*U42`6Z=SkBoe!V1ojLN86_yYLvmG(AB^I(+gbabN9a|WNe+4evt>2$MTgb+sREWfS<Ys>K;UJtIvVuLooirD3Y(WQORB(89N-4Kz50xi`VyGHh)ie>&kNr-x?VYek`gGr#S1LD&a|!|Y<#C!8Ri&QC_O}K<_SH|CB1K&u1*Sb3<Ly#fy#Jjy61RKV-c@%wGz7R%h=LHuD0Wtv<3hw=Wje1^lZDvIeF|FOwsoX376^EGl>G=<BCDLjoJAcn+LcVl;o3vlMiQsMEeW3ira>`8|?P?TwB~ITPjNVy=CeY7q@ff^0k|7-&c$g^Wt4a<9EQn7^>1{s}ommTe_<x+B8XcG7_>$a_6bke1&eC)sW$AQHnl=LJmE0n{w9Y+vsEe{=WxZbo)m%4oHXxn5jLma1eOxJW83%HD1uPjeerVh%NNxT(CL*Xg-R>u|smlgEV}*d^e<{@y;uL&@FE*9JgO=_na~W4Ru6kLo0d{?Jd_1@f+lCLYBU4;xF>-+?PmKOoBHU@={*H2w_<M4y2QFESau`1RBF5%@LZMiMGx`Dn8HYkZXy{=pWAlRle(|x8PXJD|m(!$$Adt^eOOL5djpTT_s|Xx9^)MwWsW%xV~y0<+B)-8HfDuST`h#%mW9Y1gl9}zPd1{r;pV!p51{C-{^>x^)sLVpUKIrIlHx7`S9!LX$8;z^ey$YKj-M|r)@IL6D<N|F!Rbf8j2jx$W=_nAXv+sez2bo1~wf`Kn`uu{H?h@!PWq>Vw<6z%Lf6<jSe9>rzdi~BTaTekjQ2LbGMchVjr!RwbM#?0428F*XbTN>%2LiDc?-9A{C~uEeH<*Inryc0_k)tP*~Kz13C)nk94*v?I4?ZIZ9tkA=Rvc3Zc+r`?3$3axil-aY`1VAY+GrwvD*VH_dRE<$!vN96?$Id2s4v4;in~z*|^>!#BOrxQ}x$1AyDXHyeXy<$Uoej!^@Il)4N;Tk{@m!~dkBDKdJ{!d}W1<p<6?{3x~w7pV3S@+K_=PcuR>|0T4WpM7<@BV9kvMlEVNENPk84s2*3f9vvbyEteRBh6mB;&se}M#;}otTZWs_K`P?^w2>EduM$8lEQVGC1Z$yMq!llcWwodVY%$=boL-2>PeA81zb9<6WU6=cq{Z@0)-vpmBG6ZK`=&cipFfMhK*4pamtKw<*y^ZSY)WB3L!OdhP896ddGs0_gpcAPF`a~B`jS@J)EH!B`N2|HDe^*N4GJOu@VZz5j8TA&MZ93;1W@ZubLVPj0fSv%3QpC(msD!pl#D7EeRC#iVrSkuWRTsknakELmn<;@q<lpE$xje#Qa7@<ogqW7C3kW6pxqREO%<``78*ihCP>}uCv&*w6La^P`zobi%qHUU_{vYHsrXsw;afDMd{oS$dovjy5YRmdcxq)uKsx^vn!x9zaihzN1QhT`K>C}A1|>qHU(D}LYKzejsc)bFC>oMi&Ygj`MSsR4A*)*z?^0`Y2USM019O!(P1mJPL9(%ab1$oUe~dqCb+R7;mUTr2CiH_-s7&>V4u+>#;{_d*KC$&p8EiN*2s)W36j>Ni)3H@8f0J*b{n{+30QI$`FTFeiE;Lk5N0-O>?BB!#&*0QJ72Nk`R3N-!&zby<iD(Oz$6F-Mxn!Xke38aF0%VnvIO1rx5yHN$oZE5_l6D+a|Y%gki|0S(+F?8LFv_&nbu?#<-jb}AawUA8iE}vT>WjgN!2u;RTVX*O3mqWmNbD-{;OmuhOj((tt^>p^AYzlFs1U4Pthk1aRrwe8ZrQ+Z(a8Y7NILI1DtWDN$f}IJ>n1F@bV(D*B&F{$BJY`1lbK(*)MA)w7t+KYA2)R$ndU()_4KYhPe@_>c9ifIUtOVn)Mx6n7aGN_q_DGde)1l+v1%t0Q&3b5*%shC@?(=h~g;6<ZFg{m`US%O16%)!UE2E@$L2z0k<6_?*1ZYnsi_fkTbKP9OShQrt*N|hWz)P9ys<Xaco~1*2;I*`gJrOO-CveTGv%Zf)k$1T4c;wvf@POjGuiGyS=YD3WsL>0euGg`Y>VzE8Ni0QuW-SXVBe%sb=7((v3Y#zUbZ1`@ihbAw(Lq^8b-+tA})7f2ZN-z7DUh71_I4jF%_8S-=`SC;<CDwR4dmplj3`EPHvf5YO?}b?2=cz3Cp)tjr#^RTwsVrl`wK7DK$m-Mh^0z&)UmrXzIy)B82-y#LkVG9f<)8w*Gz3P|3LY8jX*+!48pQ5;0U>_UhiU-aX+8(1IQ^;f>PQS)7L=>bh7k;QqvUNo8pQ^HNT3QML=)2Z)zJ!LL+o60Z@?N%b27dJ9soRC{vd&=9kiSc;8A>)Bt<K&qWNN#pQZdGN^zji$%6WSyrVu0f!PS&>lNJl-NRz3KnN(j=8Nb$)y9wD|J@LI2;Dlu<042j>m^@V`8)qvnA8xH(*Ct!*49u^Tfz#>2$iR5p=@lV2`MWX8eh?>Xn9-0xNmT2*Uqs2DqH(p}vh&mF}?mD%#>hKVZ-<I#3|H>k&S~xGx+G{#7KRQNAm|lxm)mzTgd?;Za2w_%%otp0nlm{BD?@SwiXW#>U%VeBUHMn9152Yl1YyHlU8&nTaTAJ#C7*yR2JY{~)eZ{I1mewKW-u8{K(Y<lW91Ep+o!aznO$fr?$FXDLhs{`M#I;>VkjWgt3bLqG-Vyi}7L=J0&PW~J87Oinkm+V+zOPz?EVaLENB0v}`L%$&gfazmg9qfv&WFI51c;iHh!zhvn@5GD&x@^1GHEyN!v(PoFN_yOGGvGAR<S2?P#i$nBYJLg^caGmeDcm*T3lXTbar3KnqXLmC*whwAQix-0`nUpKS!rJr(T<R8UZ9A0*j7Q#c;!}QzL`vb3o1pSo5%kO;sI;v!czLFxsTafrDV9!o(TxD1U2cXQmH`N>G^*kUK#Ziu4v<sFSPxCP5%Bg5n-M&3-d2NAy&_jWfdCOqjG2$i^~KfzfY<B|q;sF@d4`&1~^|=_J2tIG{*UIu@_}W^CPWq7`X?Ye5Ld*LC9Gr~#)(NK}XGdTJryWYOn03A6sq9UI`p*Q))csz7dkn^o)io0)oNUE{j_bd{$RbqwVCri+Z^UDW*cs=7tb9oz-RuGA#9VQ)P9iJ}3K5()Xw^ehfitOQz}B1x}3C)*HG&BG~70EQx<zaWslyP|+SKOLlcWzJoTAMu9n6`ABR8&MSx;z%c@Wfz2gKD~sJJFV*{kYhSX!t61K{nhESbb+8KK-kn8%e2dQni872^6P6cnJ}jd6IO_5>D$TmR7f#V=P<-G1RIhTHLHmE6m!()To|bo(n;^j-h0(SIE;uxwKEx}KM4T<7$8JDk)&LI1q@ir6PLTAOEq)9;%@T_o9im~&WNpYJb^%PzD}T%@r?mJAodz;R8{=B014d6zm=T=AwGKy?2JwY*oCNMO;DDwqQT?o_n{^ok8p#uCP=bkLDfkuKd;)t>8iB|zZ@wzy|Pt=VrHqEYQyFoMFC)LLLWD*P8<O4Qg!%${<$j|EbZufbFU@vEkN?Ln!O%wKVcmB1TL5sXtgbu;r{TsmppU*`Vk#4vQHYo(JqiuDmG5(hvUS}9p#_o=lZNItNH6i()b1aY5T3;*}H+qNdHW9;xP`_Lf$MA9u6a{3z?#_mDz4_cj!h+mDH-ecY0KCAJ4WV**Oe?CM@7&X1dxW6TLh$z=duucHua$DUo9~Uz2UihaG+g_@0d2Zw2|_$J0olya~PJ=OA3FCDAh6Lvl=`d`$?#tUyj{su<-+Y(-}y)9Z@x$>G@Ozzcey2Z`#28Q9stMdUsAi4d4>Zc`dSu<d+7ZNU;NAj;i;+o+XH2}>=Fj1w<9C`?(#IB0-PjWO1}D^xVxy`{VrDLL8fLKay;Kw5dP;w68IajVJOq4o<n{3TRl58QZ3xA5&8R2qzn7Ewc2kUf>K(JvR;c^qiG-)H6h&$mN`_6rUqXEpiA{equs0?hsbq8EdYDJCeV7&=tXKv}JP)eN+J$(bsBaX{wtWP|ix`;|OUyk;3JPm|!#EdylyBcPTjASN%r!HDRH&$uGE%i;}T1S!@~Jk&FK>60~!)?|z$(D(kcOj>d-Yxt~<Y0>k+VTV1Md>|GFZ<4mq><$+_zGj#fJc}O9SS$_ZC1D~=69~_{48fptDB*+lfG<)>_r*88Lg~Sq0g}3+;VRs1%$B%%yG<<Og(+<IRtkW;L>vQqAwBUFp#seyw5nw9$hAB`3LqVS#c%|$6VA<}_>>RUt4n-D?|JiEgGp87wY*32L3h&~!hz{maWSo1WAmoe0rum)2`!)lXm*$LlU@HZ8>d<y?^i15>X5x)AU+nyjR?vPTDEe;+HIj<paIEie>Zw-!pC|flB_U~4Nb&YdMFg^h<3}Ej6g?(|7bpGOIcBis2EI-A(E3(4KIB|i4qWs53t*q(Fj;GmKRI_Z~!7OpA=Jn`U#}0+ySWCho0>RrCu_Yx_4(TPC_nrFq}x=<c0-TWudjJI|7^1$6)Wmx1IgHvG~0bmo%;~6*Uoq#Pr`DDAhv<o9@`-s5fzsz_?-%pwcNN^ZnyI<qO3ZF_6v;pcIJ`&HqXSrq_Z}TH>E3lDyWG{_MCDMe`w5V1u?-9KB|Xv{7`woJLHTB}$@h;gN3bEUDcDs5l~*@>7<SeCXAz1WS^K{P<G4DttdOE<@K&Mop&;Q>v%Gx>W*R*;-9}(eo#<>}5VCD;g`J0R)s7I(IczXzbi9D(KWkL@zdz^Z2~((^2n68Q3YBXtjE;{h(62a8o2Jv8R+}=H>%F&?R>NnQAED#;GC=I-;|x%#vlj3GP~?b*%3AQ0&wcBzoeVIN$~bx@)l#L7_MK(Y???Y0T3^(EK3;qeshv4?3rh=^9P@P2M+azWNfCz*odB0evN=_JvVA7Fzv~s;E(Uf?H=Xh$;#LC`)(|*Z$}Q!^pGq{RVyd66fUR(gp#~cFV8vhX@Bk00OFVF`NjZ6$n8mJ3@2vnr|V`!o#2!zM|m&PDPfSYG?eLdyra>Bh$4j$b^Z1Q?8Y&f4uH=eD5d#N0epba2W_HvZN)qyew3Owcpsf>w*Zhm52O{BL;0+X~5J{!9L~?Jtq$6Sq`QbAYe)HO&ElXUFsLG8}f?5=fC0LyyVKYuH{zXJm&}_f)1@pian1kXhzerC@z|MO0Mw<T%*SY9qI+F?U_1P6C3IW#6k?(i06NpDY0dUH7uZwkrHa^peFSu$b|ze@C``3t{bkHHr7Z53TAYDo0Z8^&4j5p1y6}MkpXNNSZ34)ji-5Lh3@qCP}6vKlz~v23kbG^!u}}?4#^%+lq;FyNjmTIxLK)KZlimm;0S=D=71J$`pI=V)Fqu4ESavNa$EP{$u?z_dUt_i<QWyTQo>MO<}$8HroicW20&DmPN*nFc3^-z%gn{W*E;sG@hGykFY&KY5z<JA=-aB?j|J>57Q{Q=TtE--ELl@4VaC>}v4^7duNz9S`n<nKg59upf_$1;^a$&2uNlZ{!?ZQeXaSFAkpe_0Fy^r*!rI4GS2Aq5dVJI$vX0y(X+FQ<2;Ve(s8okOg2>OCNGoKnrhCzY#tSNv^wkbM{+`C8hfV2M7?>UV!aoso^4_9=GZr(TqF4-M9FpzVSBx-)*4xl488#nYdBgt2`0_tX5$h2LyRV)x-uRYc(f<9U;O#)#E9!w~-W1%4+|CngkNMl%4Lz#u+w!J=)#2LU1u-L1*AO~HJj%|w@8b_0`9Dzo3T5pw@l%4vBJtfNxFrx)@a`Yt%yNSI#wvu>9M{0gEC$#PCbQBt@ruGqmiW*S_F_&<sTD@Lf98*)0^Fza&h178!w(aPRPrIWsSxxA0MS6N;mv#+{^-4;by$(B8>1X`ywWMk(5g-f+ySL|*i#E59?zEg|C2v(@!qet{4?r$I>E`3fm<H9hWl0|aTuP(#(@9Q6mzYOUQ0!0zw$?dKT%v#NOfYSLp2Iqw`6>qDu}f5Gj@;7h0wW=`oN#i@~@*8iR<|V4u-lrC9|>8TcG1rv*ax>j7!LVCq86g4$A9SaC4cPmu=io^9LseVp$&|i8U)2;+U@FLRRQ>bbto#tm&*kC^36L4+rXt_|{I^8ea5`GS<#sJB6?LWCk$=R3I##smqvf7*lr78=F|N1vMbFTCeiZgehEI7MnZk_4Z~2RalhPw<21!eg(bowOT*j@9v^3SXirYlx85xV&9wUV0#49M6Y&a<m#Mi_FfuEm$LAg)8{aK-?l$VV-UhtxiG>LJVQeFva@4UyCWCx8BJX8G!raq#w#dd2dy9lfs0;VM!WClJ46v)>{?<wA?@xuFS=R7;DYy{X$WzCDQ2lS@~bz@!nqD+<{{bHS61>b!(>K#L26euG?kz2vC<{D26_v5^Er<x^YpTXPI$P0wtokVb*f5;;Y@f_Q$iF$-<1>e#eEEXo6UD`xu8(JKfqeg*A=xLf!9-EpN0DRl}1x${?GU=OsZJ@?p;CwvRxT)O=`{Ko+lgm_?t$NrNfN-IzrVjeC2Q|F=;qeLgt$;oQ!zj_=8R_uv2&55=}@L@2!8`{b5k%u<(2pgQwl_t0Yor)Sz>r3#)`bE#?jjhrG>Y&<tslf?d)Rhd!9ekmes9H|sdf)A?%|#?-A6zKS$ZP*^+DMIpmjZa6{Ws;0q^_Osx+i#vt3&ckd5@lFY^0i_!9#tfj6uoG=Mz9nYqnU^+yxUY7cp}YkTG?I^7(7q#(=urT?Di%LRi}$jiA%tdlzI@OCv9^tP$U&V80hsrET|-e*2vTWG!eBT{!<~x?@!#uy2iDH>FE6Z(est?*3tYNoi!9|<E=GSC|J|<t%c3EQJwmKl5$}S1K+vMqg!hMRdD69L7Nf7=e`*=OaV;Y$q)rAo&zR}oaI`wQ(y&!@Y#17vOR-fYizqIiYB8kEEz;JXW~Gw=f>F=-Yiu<*g${r%<+WMv-f?hNuaz>cR%jrF!TZir5ZtC{+$VjsN{(<lc7P#5w60{p;fUH}10t)ABJB~+J5K6YyqhN~|1G>{*R5}Xg_4v|A`_d9hL?QC<Rz{H>LaHSa=QZ5xA8)k2mO|CH#Z1U=u3{yUf&l@GLdJDU!XpPKZQw+Yi(JhW?G!6Fo-`bEf>hqfbr7b!`(?YGp1pDzEDdOOMy7+2DOc4682J~%0f93cQMauQ3(HOBy92Q3qTp86PgjrbMa~RQghLwM@0&GGs564zZX?&#&89tPA4LjeAUNtWOgyyVR!tP4E^nnNfOEel;>-|c3w0`s*h|pDwVf{bpAhe?MKZThD5w944VEB99+UbO3DA}XPt$h8qx46s-)XUlr>e>E@bv9RavaC)_{b4G0km9?_T51qn5`h5<J@gfb5#>H$4V=p+xdWw_Mg7X`H@_xLe9XZ4)~V(k-Yi!5;?!ed)kvr}u-T)2u^arwQN^^(Fa%eqPWInamMiwqd}S;KrcyHUp^z+lx9(!#`VeF$P+6X7`{SV=$u<k}OqLXgs&l@s(Y@ir)zolMu?4q5|#7*r##3CA+9rhdX?@3wMp`S;rXW?Yc<45At8`(tv7?tQ7>=(dbM?5#N@RGP{a1aMw;>BM!ha9OApXTpIc@6F5mwE|1c2SD~AEV-}(pO~*ZF_Yb=srqss~kZ7zYPXUO<1`AC~{P)Vx(&hnea5C3IbQ$|4eE9s33|bbO;6yB#zS60%7Xnjg{fGM;-(_JuC@N7D2vgr}SpHpZ%`GGKddRV{(M;D3O>;Ah|1`_pVtL=;+U||`9>%a8w7WYMW6OBgf}J+I_iY>63!AVx7_>aoAD@*wNXGSkcD<_Z<+;O;rn<f!JY5SUbe;F<k7@kcN~c%~hWhjU(a;AFmc6eUS^oQRqX|Ne-F62z_%0ax5<VLlYE5pKJ=G^dGA0ukmMDY}s8BfTS$SYwkb(ls$2+jl=i^EP{3kjB$B(WMm<>~nf$HOFc)Co<;!rW*tB*8Ki__*ck98gR(%|A30?$iW!1sn(EThV$NQ+Qui`3c%Si=QRB={Ntz5p{rw6?5$WdzXm5^7Wj&@ZOM?EB`v-|A~qcL}*4my!u~P`KquJ_0m-bhDV?emU!b%THDF4<C3bzWg(Zqzd1ck#vck$b2=`4P#14lNWgbviKQXkA-$rXY{x=diqYeAtDF8TuC?e$23NVt^Q>6iJW3_XF6B{@GK=#u^@G#3gqg1dwCQamFM3mxtH600X@VJjmdbZ*Tp@}c8lGCjS<)l5{!VpmUz&qROr{x8`hfOD$`3Id@o@AUBdUdpQr;cy2(2M{iiL?>tri>S3mFBjY#rdA-4hhxhL1%l@6bJGDu<+b!a;&G2GdeESpQGg+~C%U(Bj9om6v7)==i3lFI#qS|PT4R+&rtrQ?@Il>r@}n=P@541GRM&C0mWNvHM&%{|1XL%To3FrLMAnC8VN9jJVy=rpgX^<AXp5bGB;+AF)mhJ~Ppw};&0d3|h{kleEsTORTumH8<x@anPmhJK=0^poGE)Lk7dg<(Qf%ivTGll*4%!FnnZn3WR|XNx>-0Ll7GEJT=|`2i7ur>PK1|EVUuIbdQ45aG1SRW^RPt{GY!Z>gX8JLLAS(i!QP#!7g%i6}^Ve8@wQ;?WlJO>_}RnU)=1@8IXx)JfourAr_Ry2jL49>!av|LZEgwQXB<*7}^GmGtVZ%E<e$_K>kTDrw~12TjBwb9!lS87z!8gm|TJMdZP=D(wW54=cjw)Yk?Lc|;E(di6vYNERfi<smOwzEa{hT&e$@)faXEBGj{jmiyK?VMj?-MHMM#JVcZ!dz{7`RRuSDTot6MuF4>2g0eO(o&-v$y4pRMD||Y}nv#u`v46qvB(yKvQ`8#QM@LpO{q}l`0Ve}^epoxe;#`_G$fn}-UpI=R>a-~Nu80>k&jI4Dl&pO7{=F{*pouRJdy$U0o`1aKLK3hwVJ~NBFMX?;I)K5yh+LQYZ_oT_v<YRth&6@F7;0Fw?IT*VX=p*EhxEsjL9i8Ps??b^eX?67z1O~(jAN*Is8lkn-W@ShiZZtiAy2yDcmrL~k~MOwDR%xNSfm?+f^rufQ{BafYOkhjx&7LY3v7y7OLncwmA0wq>I`l_i`cjDQzAD^QK=dhwDcQt8r&S)Z}D$ZPLeSfnpXt_V=E}Ms9<<)RI2n6ZVSLMh5!aR*9}T}>fc??;&J#Bl&ggju=ipw+LIHAZ-d#KVGVKH$j;0Yr=qruQ$q5ej@T)c>#<NUVB3CA5wmr<Qv-(hK(aq0-%u?&+(Xv{O5-`>gjefe4OheyeqRjgk>sF0U$HoE-f$BfqKK~n<7??J{-?7(AD1Kn)zq9;ul$-HrNH`2yVrwwS2JWd_y4D`Z#R8p^U>}yBe^(GF3*(Ot*}7{{;5pTlV_~ieQX`Hd2>G6U<%BjdHVQx9oG3;`Dc~T37E0BR1OlRm6w!mCHW(gR?%BHRa3<PIUa#1VpX#jaXPl)zD%TT&9`a0TeKMgr2IY`IFd+fNMAWts@8e<R6$LWHZiMA8;tD^`&&IC#HpWQF2dade{Mw2yf6Evs{ZIfRr`;HDq;FZ3>RB`9ew;JabQkI#iToUHuq{trXbyi1qQC>;I@@wZGx)tLz-TVai;OAw!A2UnVntE>EeHFA?d~4DbxDY>?6aHTGz#&=xXOTV;?$dxgm03uo-I0OU7eItILo*kQ^`~Z@3pbhkLB9i4vrowNU84a)tZIql3yOj=H><g#9M`CB}?jtaMpoOG$?Tdw15Ed_@N%LGN@fERz80`4o?tPhW;&S+);@y@UC1@;7-d<t|v0UOX%1jnyMLy*fTI!9b*tu)8UhDBbDT<rl*4?WpN-zR}EuNxa!4AZU|_-|+CcS<5%vj5=I{Xgp3Pblw}KD#3{(5$Z9ELeRfigL-HUEs((G+NI^oMxYC|>nCYAsv}GFfS%`q6#X|(Ihy3+6AL`NQb<YWSH~j=7SL#;`dVT#i`%m>@7X1A04Npm38x`e)T0;SES*x%`-@0)PEed<kL~!)kI1rchCaS(yBCu0j2ZXR{jXh@6%g5^@e)*U*&=--evkrVp4mVc*JPU9Kt9aBwCQRrtx&#SRQNbjZEzUT^|i^3JLv1D@zk;7smOWK!eQZ4L&Zx=QwGdP0jqyWn;XWd{BNW}iJ~RKD42oLqUnl?6>N#mJ--#)#DNDlQW+M}8y0b19W6BP4Z-t|@o%++Lo*?rnjzQ&`n=&r3PIy4x$F}!-@H>EICQ=c)v^=?*v)2Zi_8Wnim>PORtZSB?w6+=K)UUWl+|IzpS(_3rl0nx7{md%@<)>w)RCtsr=IVi<?WM&X@~M*YbU!i2I5evv)~uRBT1aJb7S}8pkwixHCI@r5Q9LE4=?ZEv}^w@D8N64KoD`_R05qRi7`;`z;?$@-t;!7TnVq*QqpS`yPx@)*XHAiIr1Y;LnPWn>?5;(<2Eu1;02Vdq{BDv`gCum%aCkWo}%4A{lDu1bw{NRsk%jX5*imtx`xu*KiWR;+DQbdYB-p0+%{lR>-J3mvY&qAd?WcNpY~VHbxJZi2>esHSo>IAs$B+ekRz(Wa`SSS{EJ&aV-;Rhlw>I*vmHgSB{t+4oAm}g{GE~?CF&^L(E#1co$Uj{;_WL7&uGPSRFn^GNV+KLgfZ(CdHE(JRa<OUMAlgkKjGe}l~OeEZYi{#!*sf45u}4mzWdJf3|<yh%g3@BgMJ{XD?CF66h&;3U^^(jeO~zO)76yOFq5PsVWi7Fuy$7{7QjvHUpW3UnTwl3g$x@{<TWII8B$Q;d@~#f2{{X4=}q~8^BKmtwKhTVxxn2lEIns1(-#m;XBT+2V%GnNBUoZ|ti>FNk14EWP1=SCedUcn*qat?2R(U5IY<V~gyRYt9rn2RF7GP{PKzG<Bq`FG`B&2+UH4h1KIyLJEO(w0bl%Ujn!8f1Hby}762vIzt}3+v%8+Ax;BH86vV8E-YWQjId0%lU>}a5~rz1jkj7iWo2nip-<TblHz<I|JiD1m#Wm77R&|yJgs_aiPEWYk)1#8kPJV~x`MgN&~lwFCXa%=$c+cfd1p;$#RQL?HrSDpfPOLpr^4vub5IfZ~E2}y>9q{YCL{tl5S&DP|POnnL@xjx5{=QWhxARxv}8&Haw#@;Ir#@W36Y~q|1qM2}YK1f<l;bi%N;Q6Xj(D|NlW!V71^iT;j!s>Er%a*{V^tdD>B%kAQX;n?yuDqd*B-<~X;oKw>OCLFiU<vap_Yr|KbB73Z{yZ+iSdcb0!ja}2{feSL3)bWx1B4hh5?y|YLw=k@+ed;Z#ovLHxUav!mh!@Za3)zkZlS^Pv%sVj48rp@JYK_&L-28fc@ENq><H~ntIDBWIZ~t@iqojStSLxXFpGaS-Y>|t@=3WZnp@HoZH+mNAjKUfQ@_uDXkzD~T;Yn^xv4l9oxs{USH&VKN$jnVVhscRBc<jh&khn~teP6;LgA_SgNK3(%ncf$REiU=Yoc~z7ouC{$gSb)z!Fv<8`>-MK>qzOJQ_(=bM{9RfVF(?)=JItOBqMVF{94as@!FLY~PODENVz&>+TD_@Z0jhE*Ac~KA~7pBuG?DhQ$VC${<YQ1k8SQN41nrSq^~(n@C*5pgD;lR2{E<1QuYK5%Uro{mQ>YpRfUr0OF7aVrOBtw!@U+<I-^9HR$lF0I@(ZZY3cNJA-}jpETg3_+TP=3={}%K*tsONK0r^R`mz<tqdgyTLdFXiY1vYU=(%sV@Y~JmLkXxU}vVYU8uM<>gGwRb5W+VP)Ar=Ts`!N!|$r-!5b^SxEgLf%S0Ydh2%LJMkfH+2DjMAWXL{%Te{M#$b^2U>UvV}u8x_~t=k**TnsX83%0Jz7QcZy8LUYOE$O7k=fSRI3q7W{mRsZhc23kByT=qL%8XH8zDj}pLg`_XzK3^y{0OcD-kR3I`qA}tIApo&+5Aq?(p)5?I)(|sVsveb&W*WXND`8UxRB$)_o^6|Q#3(=A@)HtJmLc5h==R;c6W18Jf7vp$e>HaK`H1jPe_>bS^lp%bq1IrSXJB4H5ka)S1PN_@7eV+wV1x-IA_Oy9R*1XJezwxz@;GhutqDmTb+VLjbAM4cQ2uGa?g$O0ze|Tf={4}yg7R!6%`p=*iU8HGojVIREEBe#sKv$Gx`59p9&uUG$O)pcRx~2@V)f<lx;y;K$M`*3vuvzZz%y`?Li2b#|vz$)3^*y)8qlxy@SKGmr9e)*gBT=$q^mw^lCCBp_zLKREhW3bpW7$s)zxqXY=;q4{f``*i~y=W0&Nv4}!yunx{$Xx$fe^Qy_$p5TW_o*)O;l{IjsPoM_>q{0QXsh1W4p8kL2HM?Sf{*gt*k08_Xx&Vop*To5TwO(u_Tz!ik<!3r9^HG$a@bc1DbTQt053FF*|g%|d9-=sq_n0%?>kK7>PCLcy#+9(LfI@zS4otI16qt6s{cx_&SUYHdh+Q9=-`niAIla@*MF|sO!u+FM}G`?WSc}#k|maB&Jm9rGBKVMn(scT9Zn_Yg%{Mf9oWk^m%V(3hu$>l5y^vMo5MvxI2b((U|ir6b4@QDobPW>_8OdMxYw#11HO{79g5;5y6mx#cVr?U4Ec><tXNw`)83Z!)q>CFSiVyh|a{@fk6>|g}9_*Y-Pnt`zr7v6Uf6hq^#HOZ>v-fGe3-p*$Zl+zZg;>RXa99m$9mt1Cnv<=pMVsm)R#V6b(w$12*gOURQYG-bYBmkJH4-|a0)X(2TPI(>y+*L#+P6B9u84-YUT)bh_4z$u6T!Dy!N|hM0wpf51NP2onA|cwhI}s{mCJ!C_oS~(x0EA!A(K+32bPdStGy@|`G<1Jv35kXpc^WVyVhGHx{k2D292H`agf>vV&op#<P$r}R^}RXgi4oE01)>oSL}kSwc{=Fsr{JZ?=q`Mk=>KeH@!yVtEG%deI33ghKWUFTR*$KI?djm3&|*4_>YG{n={nM3_39wrqO7u09Rf5TK^qw<t(w5z@;bC2TSb(gkc%0}AEoo9{4ni4p9vjjaztF84HLz?KQtGVetfXHVQxma_#1Wi51|382!MRy+vjE5&C@A=ARp}oEGdT$^NQQ5mlsyl(6OLAI5b69Foy2X?JZ<RKiDgRKv{ZTTCW}NwoetQD|9A<BqyYCm!2{6^=L=$dnCu)5iN0d5`JHbTyO5C&ge#XY8L3kIDSl#a|~WH22>n^*UjCnu>cI-E>YKF>Y&M`BR{Ni&;C467VG3Na>$HgSm{yIZ-wg6m=pN{YE{kv>NR`TbZ~>f#Ltmh2gHBr5@+9dnoV<^+CRZtcpV5s*%oM35CR#sW;V96q?KQ?cw}2_F-9W6EARA=EuKw4yDlfb(e+~}o~vd+VT>LsJ{-jF90@zcs9h#wc~zEH+L&Y>kNCK(mDpq*MW`vOf`l_cR#+2=DwZEEirvUQfHk275uOTsrdSsI>vgzIqLu?2Hy=dE2vijk>GKO`s!UwtVx98)I|Y(lg3Bx)r&fM?#DhY>2y{)jtIu@(WHBDPYtQ=`szhmmQ)!pO@lwePEMhmUDb3vTH&Rm=ZgMfqoh{xQ_0SG{pd*0ER<g%FfqvHz9tU>gUd5~p4&Cd~J{KS#xziNM56rJD8j5W~UV;WXDX6aINCrZwUZ9@-CFr<3uW;2r$t1OogX!W3E$gUR;#`Zx4hoR1ab`XM0tCC`4`|~$$hgkRW$;)@CN$dn;gHdRJF#AvMf8h8Haq^z2*_}&o~wsH4XlC;o}u44Z>yT*$d%w4&qJNfDX){Js2p#xAA~M<>itQ6*Ws}@DWW|mq5RdvqtWqFD(6#e#9*O-YYd2$=T=-G_Mw>(y$N7Z)3ZH+4I%$}^|@9nSE_ve;1f$#>QH4YvhDY^z=RZ<hXe{66Zy@N-|r)#ZIY<I5+7!eknY=f{2BzVrh`y+lEkn8VOPZUSgZ2QP*fT`)Q*no*(BZ<Vm&5}BpcAhmY!4_l(qhe_94<k@a9Zq(B&HAz5}Fqm#`<6%WFu|`8B3=dNE@^sF!gH72*pNuHWUHwYwca=PH==_|P7;i5$o+tf&oZDo*2DKM9*<?1H9KvdA8F*R!%Vl59^yK)DN8i{#N!MssWI_0ePIA1f5)0DbUPpoeR|3p^dYo=Uky6F-l``$2!~agk)V_?6eZtngd`tFBaWmlJcmNTXE$EXvY~fcyi_A3;9*9*$iDzv?%})qK`De#ryTJ?NwnbOY6=&}6t-E4uh=qwr8!3dV_pT-s~03d=+UD!4G94%~9a+vvsC!;e7IQ-WJJSnng(NCaq+{VuV(W@kG~1k0jO(%8zH!EcScjdp|0n86uaIaAHI54C-}>l;jKe)wp(MaMo;Fd8=)>~@7hg=^=jHBTQJgJiPa8GHxNF=L!4*j!Hj)fT5|OS!h8$J&xpl*Bq17-hqrb0SzFE{j`-{&g}FI0tFbzixKr6>7HwQ;NuCS3o)LVFa0b0gkjkdwT)OC>Fd7j^d_iO;f0@G#1wQ+iub%Yr0uW39gwS^n@AEsOzPW?*$!z%1WQug{xm6&4RQGM2s3v6xs!(wKQqZE^ru1KthVY`?kiD+m<V_M&ilV(iMnQ{2*kik?8HBh!F!AEO$$#F4SI$pey2o3*y<H@Zk`H?{M;5|KEZn(R@jis~!iTGGM6<<n~*6Tx%o0BwN`gv=q&uZ>j|w+Nt;Bs*Y2F#41+{#zfEpSS*$8py%zE_oQ%;Ap`pk$}oek^(L@pl|l3kgR(^~`j?(jBM8klqM-d0d!Et!Z{tKyKoFpUEfjZ|9;n7&t6RdV%8DcGp;-UtBrrV!piz>D1DA+|k{f^JgDbrs2}qmBhygRkyL13K)Cw%%?@~WF@l0?9!3LZ1b9j_V6p+80X^VjNZm1F_LSgK!8xbgG4Ru2b@cC$JpYT1CP&LKSh~R(gw1+$(1vFv431dyAz(zzNp^imeboB6FrwpFkqy0SfP?2}t+z6~NqB$Ah+bzoc^HHybU^a0B6zlPnvRux6UDNeh9_@Szy3|34*#bqaEGp{U#M~7<A&@-|;}ec$5);-+2{9C>?X1nh(s$}j7Zw%M=AvEu$pYba?U+)QdO@>*yjeDa&g(n9l}TF>K<3arI)pg1hy}q6^(USZu1gws$nWo7+t0JX#UpC_dg?+fy4I#VLVcV!n`yalh)Otpu}jUy1R@NbBJVVN6sQwKWp~rs8xp+&twct|p7t2PHfQfT@CiSo?kE<#jD#)XK5QgM6*}hLK*RUku^pJmm3>kVI`Y}=%peZIgq0a2P*?r{1%PaH-e3JgPF!%BOk9wwW|;`{1D%P#A3V*g9qcYOSnYvIVNhWYB`6LuMj1;EnV|9{JUs+3m7hufKOy`yLTrKP5FO%0r@S4E0q6N=Hd<GOnDphEr+IS%Hm12Uv>U`B3^ge}Tzs;0iH;}mlY;@z)IP23%W0c^ex{oMI~X~C$Vf?sMSgx`JcPuCCIlU@&<d;*;$pM<$cPdc!YW`=h;WA5;;o=9eM%OhIcS>lnMpe?@vPDbKM~?#qiDH2j(H;W2}(c~vkF!z%N-l3E0yNW-KvRg6Iu+KERiz4{e{Jd8HT!rH#CzXyUQS<B<yR&IO2=u`TF@9Bf$FXj&2^k&G^&R_?KT5lL=|HWHkDScR7G<Mhf^!-2&FR=POb8tH(a&+Q*2S=*B2v@qgb;LHE5FIY?eNWnG227n7f_qz*d{&uHo-QBSLEp7V>wdIxD`fZk_`5!{aCyAh*LVQKqgg}%93nfcz(D8XNr$&)1r{F6LFCyl3#iKwN9g#+DkY=IE4NcWP{$bR+H4<<^L7~49a!Fleoudh5782{TqhEhOOSJ-g&CvTK=WkzTYOeFAQoCqb$CL413uf6So1;ijF5#Qxf_dOE@E}F{-0Wr`o)CUT;wIvw&Qkmsu4XPv<(Q%4%ZC>0;YUMyL#p?z95$bJGegKZ#QQr5VP3H-g0nYP(^|lqujFdN3=fyWn8?HGMP88`;(%?2`0U89M<v37$5Mj6KxVyT)TioMQGC0a$7<&yG;{}CV!P&HUahVDZdyzE>wU2k9j%tGO2Fk>42tx>W$1#nx?{<S#jYNE7h2d37q<U`)bZ01Hh1+121cueXVhMqArxsI#_)xck?iLLSLPH@}J#xj0;2_oYBdRbDuNcTr%EE*bJV?r-3*Q})6hcxB6k$7uVoYCB#B~FFAE`v}2t}zk7XkCbv>*Kf+mH0RV2kH8{85NGe;_V8i5Bz$>WZ*MAwxmq2s~Yll=z-GT>&$TLN;&BxFDE8HgK6)Fz`yH=srZ^Kw;?q-PA{9=SfFF^ADYM+r@Ka;3L~t6N2PqGHTURN%AH_cliIG1r9*Msp*(aA=cA!kcu5ZV4xuGi->yC&l`(vij6(^i@+liptXbfdoCQC<X~^s8nb{~NURn;2qn{Xt@W#;WV35U@kp1kktU6V=TWFKl7cm*-{BPBs4hvTtG_2E+O!Jq9a`}LV7k9NNANgEONNb4QtvHViV+aIYSy?DKLR&+-E5&~J6j-;mSS^P?ku^zW>D6%oPkPy$5~;(QdwKC#9Z*Rqm-?Xfy1D~ClN7O5F@Z9gm0|ud=XuaG=^m+Hi9|lC3$HQ0V?|fjdf$xD1F<UP7-R^__Z=Nfo?t`4{=VyEtX<|&DHeKod`GtFZpgk_6Wo~H3Z9`^1o+{i9s$0TM(sZ$aCv}fBlL8%``c~mB*=F)V`TRhH${LN<QKtO2D5lIoOZRAtpK&31Xdy;U(HSt|UAaVIi&WhfAX%h;x(^?3M6BQ}QPRH#Ba`e+$^|1v_a|!qU9)V@DJbWv1MPu~GHU9i?rT2Scw4d1rYmt+7}l44z!?d|!LY%hBhZDsA2j+|j0m8_Il`aUxyQMi4&@mnyqoAAd53Y_D!^_JY$76YRy9@Np0BHl4mEfAMIyb}?RqMhHLJb@vbsiXlrp!0NEK5@hNfG4^6V?4a(>tI`<|MXTDVYd}s6`6G#--~=KfO7v+c(JdM03~f!sz(6B;QbG2wF<Tq~IIk_4OokWbeHNN{eij3JDS8n0+LC2{WDBaf^4<NB;X~hWG5DU%20@+liq@50QQ*{q3Vo@?koliqjM(ry>uYiV_&?BFq6Z`)_yXa;(wMAez3RZppgkO{SOOYwm=;06lu;WfijvM__XutUsz~%U{uz6ch`{kZ-eu@nJ1J!Zk#B#@XF2}N7hi&A!;__zy*Xi<u`w4+sG=x}wjekaRsm=MQUN+1NcfHxH9ca{MVeOHMfW&8<1Xr3Roud**vDPOj-J_!PVx6dx3OQ^cdtoUXdhfsqDyXxz9iT?(WTqs1Ov*CKa*&$#H7JV+d5)GlI{JH7T9u2n52^tgK`kAoP2jN2`y!l&m$hqr#i8=%UPd{SQ&&|^~rzcX?a1N+*<M_>vbksmw2UTVe^RV<au6+?npoo%jM!!1-@=NV(CeymxS60w4`6t5=u#AJ%VLs^sH1=U@+(ae|Ts#7O~eWqq8|VntQL+&xtT-bQh<d(2i|1uOJkEh*I3ZU0xjcZIa8VR<30O!Ci>rszNcSB&p|qa?tPGAR$bI$%-si_<1NjWIKUmognr{y4Da$sr?FqI<=*&>}u@1nIeJg(8PLTE)}|yOK~A`bKHR;;XKJYQyb?e|H*~3<l!uZ_|AQ4bs3rkKt5e4QUdUjHGvfeGn?}b(bZY7Am*x%gU9c#i5xgYG&H;~a;hEQ8-oFPe7BOVcT?+%9^Jk7I5b{Oe2#IgRafu&Yh9z|z}?LphcEV*Dte?{_IC7j&xR-BrCxRH`NL!gB?TscX_JYjNBK-4>N7pcv_+buz=<L`u~}ozL~}N8v|nW+I=BcOKheU+!Y>B}#VYXI&^qx4ikurdJ0cM`dOQP9oPBI}Ey}nEUluvB8je%b6Gc4U*o&NNv30d%%#RfAzB2=1L;q%(EJtN^LFDJdhlq-wef~@<_d&-7R7Kd~8GPc1aG0K9GBqgJn;3|g){L79Ib77@hs5k-?1<`jHEIm2uk%y;(S^%g<g=m22}*5;j4usO3!M^~(x<TrMK^llj_I%vJ~dc`;fIGTiloRp@yBD$&5S2}sfixKCwwxo#kt40n2&}YGF;sPOnYCq_soxZK|~|c!Q&ymzH1_4IIi;HD&~$D^|#|cuz=F5vHqtNJH3@={0r*l;+8tO22lnx;@@05dK=u^-DT5J+%q6{lq%wj91;;n1Id@mux3gM%2Qm9QYxWs0?CW5?luyuj#9A|<9dm$J);Uy22?(m6O#ckB%vd?)MeV%=AF8!5D?P_5CFyWZJ~@QhJ;ppZRoK0Rfe_3V1uiU?YgLamB8XF%c{W1i2wyGp6CC+^EIrxwtrcsFm%_61;=#Nqj{5*-mF75?gOdt2=!Np02FDY*rp&TS!%->rCrt<?B5qV^Xu2yO{XcQkLTx4$(^pQyB*qPEyA6>GHP#Rx5mDH?QrHQ-2Ypj^MEad3m-G}zd3BCwb~p%o>lmCeW?vGi-E8A65+=ucb(H}TQ5E}Tao^};fE*w+%9vg78pbCU%)Yfb~Ynkh;X*u?|jg%<$%J&nCe?q4q9j#q3reBm<TW7WJOv>_<jcVcjxb!6qE-mE7L#KmKjN@Rh{QnZPku>j)X0v7D;IZeX0VELhWsDkh2oF_Uk2CPC)Zi$bnMZ-5tRRMo%M7UrG(*metA&SyBhmecjSsD*zy<IgH6&I;|X~blWVe9Rfel-p$FnNgIo1P{_9@i?V7+%La0PgH*olmRkL^_m&&J?kEt6(p+-HH)`9VOKBa?0}HfnlRSn{?1xaQOR8Mcylzqm<ccXENungw3}M?uj=p+Q#XTZ9@cdiunbx<VOf99EJhE6XDQ8|YvW8aMUn|$Z9SY@~Di+pWc^KpNJwgd33Uwk$9J1PuPbf!ub$OveCzqGYtEJWL(i(&;QPUg*!IjB!O%~IoWyh83WvjN7TZ{YNFD)Fx?5k86SIdQ7rygaUE>WjcSi5k`Fbqv$gn77PLSL`%<#H(vo1mzadKYg10&^e$6ciW^$;3jTP$Y#Y49R=+;0P9%B#BEQD=Mal2r&Q&ATmGz03ZMW004O!o^J7tY_OH9{PkdO#bDFuLmTm5gea{4-umQ_%=HXU)!9Oj2U?g$>hw@J6htA}*MOKT>x$^yP^3NM?pvLWF*)gtIYs52gnoHmkCEN~TiLV$xM4qw1gv;VXj8#?(Z%wO-7Mw6B5^se@H*f;cpsxs6%q*-Wt9N5<G|u@S`F#7;}y3k4WK%iJWpIB2v8VE3)Sj`1IN${hFA`829%U)6}%=)jJ<f-;?0LqXG<c2^D++M*Y+xkNC<%e1LhqtFf+z587Q0Ld$A~7u1((45Y!6<k@|;cn4F#ZnFrT1%|OPviKdu&#&z`wN-)xdRXUZo@Qm1o+kX~^rC?P`dlK(o^;P{4)us;xfRmV$w6N&ge!W`qrGy~s&keQi#4Wf8y1dumq#By5m8;4;Zy)+vdJEUR54IayaPe=W>Q&As-r^E@XUYgOCLB<pK98%!G#uklE8+hGp8NF+FyYQw-}w}SbuYYts&CIka~jSqhv*E{{a)4pjzM-R0O7k`e%mCYmlGDiKhMnhFE=X|GCzB~7dL3YTdlJ9S~y`aK(HV)FeZ~o_=WW{?hHSQe78Aoydgq&c2HNsNV1Qs5s^S)9<-Jg0)RGJc0eA>GZZ8#bMUZAZ>-?oXS=4Jh<Ax?b_<n{sDWZ+A7ajNIc;8<Fx+_T>uX3H@Q<Y=k=*_ZZWU%*1Dih7adeHKoVGUfzDdRU@<DLCtwp*s-O;<4!KPUQ;s7w+6M|UTF2<?`(Er?Yxp>RPbm#0NF>t<sNq2-1^CwD_++g?oXSqc&)yOs1j4$fqk}6beX-W)x_D9u?O1j`}pjTNb6@+Z{4mEl59tbFrqu2MeVN_qzNKwRk&(Q1Q!s$_zU8cbrq>I(a%TY86*EG<yaj5B^!Atcivk&^OggtMGs)A3aV7MV|A^w4@39fBBeX$0eha=I81dvNYaSJ6b)fVCKr@_7IDUNqX|BRE5V3=@4L-Q(>Ba}W0yB$UeX*3C<Di0<NqtJ__kO;wMGY*G$f(3g1(+g1eM7A8PZ5S>mas{}{8d!hTICMW^qlUx6&IwjEWv6G#@GTB2_<TRfDUcr!60wji*q|~*h_*aRJqLnfODkJhipwN0vUfbYuoisE99zESASM9{x+Kf4=N5g+aN161(7#$_;$|6awM^Z{(>(+(U^+gcMi}fHr%%TOC?;jBINrs1N#_O(OfVL5FDwT_a)yr5^hqAg4W|tz7WAc%bL76j7q<ai;{OATPRf8bHKSk({3=W;x7>fI1JX>)_Y)Z&nS6jKaaz9M6pZFo&7CZ12X)Wew~Ty~2>GoqBjL(qk7N8Y!Z2r!XR~3h*p|}kSE3XgE8b@<daBcq&gyI7`4}V-$1_EINAUR|kNLAWfg7oxL*B7BVTC;$g&Ahse|*@N{$#=W`#<i|&P=0s78HxmGgT%{w%gdpe<fkE?|<mZBDfoiRqbxf$$|B(OkQ~Nm{Ymo=yEpE+@=$=5RT7uuS1qDNZsx3nJx}S>u7j9;or26tlt9==OT;w$E~y@!JY1VGt`bo=MEezQ$v>fFr8hV%-yEaviNX{t4vSS_f5k{0O0q8jlK&JBpZ2^&C4d&G!J)w%-4S)1DE(@!ypu6L(vrcb(cEo7HQ5hM--ryuFllfa>~XVTd4xkh$?g;+Ha0?T#u-|udKMP+QxQr|M|L*^UYt7M##)ipUY4J?j#_!(R+{qm20%;n!1jGP+vl2Gzl8&rR0_1sgVH>^$q0gfu6hk@YPt{jxLedtr!XG`aEu5$N$E_=9E;H$hvj9092y#Z*B>RIJ;_sDKx$QyQ$d)1)ZmcV$q{)J|%w!P|9yXRFI~m%Dyeh9*nJ}S*RcK->;!c%wzlFT<j>Jk~H>v8{51~w6GGSh7Dm;S;Ps;^L14X*>JMLm6O~5p$FFgpIUD_b6z$`@#NHbTRShj!TBPYelWDoZAfx9cM2HnGQToTZvKF)6plh>pzuUfy!bQ^`j^((-nL{UjL|BIHrOEhmQ<yE>yn4#Zm&sDBm+Up0%t&@rwl{e=48?9YW0^ZtaGQp+CGVxyHUfuD8-vF@!@SMOM0)WaWxTb7ZXr3GfDfKVEMgH_@Vz*>x$gGk*Mh;y8AS!WB=fsaODFpS7kIvHdf}Ir<zh(>+g(DT)~_<>BJ|j(m@E#?6CGtBnEcwBCcm!^GJgdLx_H3ZsX@3m@HeDw44S01S7(0D8^J{`K}5yIkTwpQOPK=XcrS>7V%z^`5hSvZ(mZiafU}q!8amu#pHCo_ik`StT(vYjf8*M(M%Eg^DGSO%gzeSU~4mSDT;0^fq55LlDH6$VRfy?IpD%313B05lz7&v>a0=k-753p#zYCo!Cl^MfS!yMY$>~<?Td$9yMu<9W;?aQQC^9ivml?T>467`b8J;K@E*U+#kl~<*_kDcsrMduaXJ>^9Ek5yr=(>eP>WI<w9j^(VP*+OB5V#@aKm9PhE0#^YN$j>i>HQZz-mB#G+>pS=ox@M6>9{6?1s2FK#C@<$=#)hI7N+LQUxbkyM?)?iOU(jt=PAI`j`W$Al-=0BZgs;{zMf%llVbOi34Rly3@G=giokCL)B8?9yA;_+;2nT3v(r8Xi%EA-uC^u(`9>pUalsGM{~1c0S$@MPAx2hn4<raseiiH=vhNcMi4>S8QpuRWO33gTF1!b&fW&YVKvD%;ZWL~?^la^UNi&bSOaQY(3A7vP!@74N5g^@dPS#2Z;;jzPXtG>{H?GZB4dI|+71zn=m9u9WuAb*-X(uXgWiG5kMk-k*z?e^uQq}4U-d_NfH)cc;CjgyMv<zwOsTY7p_h|YYaZp)&#w)D@H$6^XUogULdOl774PJO?_p3~VYS1zpd2$&X^Sh@?k0cOsTf!*6Iq?5Q16d$M-&k`h?m!Mbi-|Ah&TL7pLWkXuCL|Z#tWRR-i<*0kFgR~64^FR6E}A6W73R3(uJ>NvqJK%C(Eks^j$zD6W_IFBar&nW{=Wdc3xxwBgiL26dYS+sL^<+o&wvy0v$?e`cTm9%kvTFG}>Fx5}cEq0OS!EuLdQhdSc|V-!Bt@m_=j|xJQj%Y{XFkWY$K6;DfSabTj>3r+Ncw3&SW9I6;`}28*KQ1!8w%%2XZD7a-GIR}Y4+<M<Hs&1@C3aYR2nZ{4TjCLh=IeMYtSq*?R?Tdus+)p_CN`9&6wj@%Ovu#qr3IDSt^6S~!uX8tFo`fS~5$UoF!?z{ykjc;%DfTlE&3t6kVu@#_{xMH&UY6SqywE+f*;r{RH0roHrfD_$BFdXVYuZ@i+^5xIx#^^V7mDzp8zgNkf4jIoJPY<ieXq*_%_Ujk3{~({Fi*uNYo@aB3;Z_4$LZQ3<F^|~~mOqGR5C;uWncgQEEZ+}_&q4bo+(5pN<4qC#k;#Kkk8cRDa^c4?K%_fUR}=Xly%+49kkYe`pv6d@IC;TnuLKHELzyQj$O}#oeqqluDA}V$Y5<kA%;AYFehb!weRPnNg%2)q_r=|8J8?IE3DB?PkQ(W^-=bi(Z$J1@!?Ru<t3=fl{kItvw}J`6d_+ICMI!XM)m4|FF#{5>;lj2r6LSA0f)uZ47k9xrHp*y}nk5vRZgbK|$S%AQ|I4aA5I@wAu}d$mB0pw;rxH#E0)Jfu-T^Iyp>M0B{j|!e&i7EzakXAhGoE;p^z62jnc0W|e|`9RBw;|Kyrt|DCs1NzyhKj@xS}}kW!UOloP*$k-UR0%P8emd7<wK43e!2s>lk9)l9A!g4uTbHqN#3FBt#lLT7UqPSP-%cT_KUM$~gr<I~q|=UCbMFh>xi>!aBa5N#1&av}mdZxM=r0e!k#?Rz%ypwj)2?eUIrR?bC(`%lQJvRquUl38@3E3D+|Or3@rN7K$7C#r13LWWDH1ZW#q^1sB5tR%;T47nw3U^0c|F3c-OTE2Xr25Ayz``+4eHr*b(0-&m;HKjjPRZ1$Zt7DaJ0rDcO1Jz&Yxm(EGeztVf1MN`HgsnKf}R(?|l$EGQ9=rUk}<(R7~VJ9Q?05Wz_vXw<!G=e+WIWsZQqq+u)XP-K%&wc^!*G-Tj<GqF6<F}rW_M~^GNJvSlRq6O==TGpd@j=WxI<RsP!SKDIeQzB&e00R7($1#{lIRyb;!Gjpo*l{=McX-{01m{2N5cpdc*OBjg-$iOp7gU=CtOc+fC=dG$YzrCQQse~T_XuJ(a8fVncFWRULuLtd;6utyZ8?7EMP((Do7pQnl|^6AWVLHx21xgD7p-At}|n!qlD8DtYz2QZy<`{DI@So*|vcj<6fX)mgIk6C1fln(uxk%i!{9jQa#WvAkVod?Yy>0>uHf2D9_h-xoQ!3F@S=H$$lQ-aKhT~3Zkz%D-esdsN!v~Zv>IHg{C*fV5g?HV1#RocCP}WqXnq-?@oVa)T0iKt%b=MwC9PD@NQ9UnB`|vjyxP@ol8ihD<ZVo`nLCgcc6@CWQ0{HxNqBw4?YDTN#ws~izQ<V*&o-Sebbl1BMd0D^F8_h%voVsDitX8EJkDctK}d7Q;fewm%e&exD*UY!5398%1S;8Oc*EGg>}lnc63b+mo?3H;MBV)hg|Kag=JN_cCAKr5Etr7(sD{mBmwm6jf*zaqeZz(M5t69w2P$pp+e0f=;$@)XRs%nr3*SC4YV8wYA?lcs9WDo1Q!#l7dWZs_p13L*Wd);*h{m&G#;dS%hjr$dn(p@l$6vc+c0(&cQpo%9>@{u8nKyPY^`a8joZZC7lYC#+a$Bol}Q%@8f43j#!%`ZWJNy)Z$wz34_6x9xiyL>O&|I7RP3v?ilGq$xE;TLuYlx?szU(dI0j^~238q2fXKZXlP759p6`&&1)i>rr>zMrAwhW{781U*{w-i72qw1Va45QdYo~sV3Ba?d^6tIO6wYci47#Ed?yE-2m6aG3K5jAp543OzRUBwDwh2lM;T4v=da0QTJx}~>xXDc3h^SpZP#FFZ{Xaa^oZ8Vu?B2Zme{9wmGlr4b&Dw{;+VkTGQ5d-#IQzVC@(3orilSnic@kEY0;)z}r@{$CkHGku$N>DYv28tGNxU@0j>5HI-QW`x5MdE7R+PxLNvvP!5pkV{8U73P;8XoS%_f=&AiM@=uA{jWy8AluF+nc&)k)3=`LH9J5y%ukQ8Wm)4XBHODn+oe7XzKYS_DQ8d2T%5R4^_aI#8%u4hfuO$@ri@$hZC4X}RhH<mm}sG*N5_A*60F9GFTbvhVg*5EgIA7KdlA@G3#?P-j%&GVGP`p4#`yoy|f^Fw<FwnZ9tr6WU?_J7eMuL0Y*rWU#uZ))NY)sv*$#VIihnPRM(wIuBg!C?Qs>f~oT51b~16b1UQ5BSCWP<<C9qCB&Cvx62s%k%C)|YMBU;YjC#}m4pTcoBI{KS47YcpC$iQA`wXqN5l+#_ADFie9-n%)yA|JhnAMbcW#)>iyVn#hQ40E@1D4HFB|YW5uHT<VUdyEvtj0fp5_CN!a#9}5n`P33gmP6f>C+`?%@%^4^@6TLgNHiVmOS0mI|}hIli3W!qw)MFXc@I;Zl8+C-)26@L@OMA|`mjByaNR`J}jqT;NJ!LQnFmkj^E_8H6|Wi`}|b7T8Iw)&(Y6+Xnb5a9}%WBCKq6E)?sy&NhBi;a<KhS#-F@k4uSyUVkS7n4Sx9P;q;>{=wbW2AOsK;pulogctjhVqI27-P{8R_q+Wn9~h3i2!YjKB()AwxB^Ux?xU5Z(p2ub(1<`|%r~^SbqBeR#;ahvgNQy&qtQY$X0jVzrO_I;v6%%1{)Ray4U?b<=J7%RIUgYmd`~!7oB$*LtRh_`SA-nTdna6#Eq`XMZWU!2LORM~U)RVR*$~qba1uf)!wQ@FKnHBLp`TCRD+eu5Z(VY_I1%=GE78RHQHuh@bHzYQztrVEZku&9?ONpBwKFD8uAu4d=;*<M5o$m?7)6v{1s87$m-J!}WV?XtK3E7ccMK-@4kkPOgWVmEKNYQpl^0MP9u6=`)o@}2h(Hxjj!XUFZt(#_b^F3!TaoIPF4R4KE}W>D*vzMl6`)w_qUXgTrkl^XH>(?qdEoamD4?e~wA-lRF7GA~qDOyeYG@w#D$Dz)gNzxcele*IJJb?*x0#?)+0Fdm!{Qmx0=Bs3;2WZ_Pkl`2c^xD;d4bnr4@<-v9c0A^=7w|+nZ-m947)BR`5Ta99-uFs>*@GT@3XXxEFJGQP7Nlzt6c;Pzpw<gEn6-O61pldw8L1Hv_pBJVaE*U_kRJ6|92G=LFucOjU%Z|uq7%MpmAqNK&3TP68?wA^fi!GpLm*?Y^-XBLi)T-8`b@D>^qGn?7SQ+^51YC?^6PsKj4Ck;z9kK47?fy#8+nv+1%(=^R>rzu^;{Gh^VA8b59Ts$n@|afhGaJgLWbK4wv9Nb=#nElz{v^`-mQli7{Qz7Mr_>{iD{tgNtFy@D+l{a$;r;6twn2J`F^35KF}WB%vw2l2%Qlu%JO$$?#!C=yWxnf)*w27!onMW|UqcHQGNERI8c-z76+kGvk}Lt0PjH3KWau*!I<d8hUW*()w8C1*=n8xGo$x5$N2dXyZ=D1de2?x_QS5jd=k8<BWnLIV9&yxuNcn``PXvul7co#vSKMW#9u*nB!17L<x|pu)r+eNm|2)@zEX&2ayRM;{$Sg{Z+fy8ACe|@ZE<KwQlZqV#(G1R4}aV@oi{cYmPfuxa?xFj4>gDYJQBF`2HtVnaUY82Gk-qkW+3;F4$UFe0%KI>7I$gYLb#HceL@PIAuLPQdwSty%cL@pd*8#520F_u^4s46-2$LL=ioJIcKT1<J&W(3phk2d=Uj3u|0_BbUeo!w*eVX%oT<sgvj@f<UnZigUq^*{#n|Pj*E!yw!6)FOEpnEBah;<T*y8JKcGNhBt&5_!V#k0Od!0`;z*~~&PMmOU<|7O>5*h>qBeBJ@UjagGup-@vi=rUpv%rFBdHmH0e$4eUa|^==rs5qB5cjq*U}r2U0*(_i58b?hZT>l@hFG%?ZFxd<H647u-ICo1A-|=4~5bfq%}*+if;XZIA(9-80BlJs)Ip5Xc0#0Ylua1t|z;l@qV7}#<IU;ZA)DSDupi7nPSD{fN08H_hz>-eCnTE4-n(?m3BhR!=^!LT)_%I#0Kx4H?t#C>L{(4VV!9E8s6vvi;P5C_>?#%o_k2j>LEYtBU{u=c$A1;Bt6f4!_aWstCgwYYI^_AI?vEP=I*<j>8=H4g$OGWimR-EodWDI4stYQ%hC`P9MCRY9`kAt4MtSv5lFSy*D7t!>3<=76G-$}feluFVnhs{F<Qr_=yIzDo}(GZuuFy!NjuRAADL)!q%<?Z2GLInNcx&`FkL}A62nlI3B!B%(Y|NZe8{&k0CLCK1D;+CKN&ZInjyPkCv9nfbdZ1)nZXX`FL}>9GXx-;OFlYy5^an=t7t>s**2GlHD%F^WkSJBCT=t<L@ZmzCD$aM$$5m9*$ODRFhn@3v8XIDjmP-gfUmlWJ7+hFnCdht{hHOOSLiJx?gSKNdZ+vL0}6;FrmkTwhhO^YOANG?j_+56LI~T0S3fPUt0u8#p(9xvO1WsEitL|)QpfFX|9VL<>kmZ$-yIpQW)BuAY+yVT;3hdMnrsE^xjeWGgX7pv44&T=>ecGjZd2KNY;u=>lkqg0YWfLsb^*?!fdH)~3z!%WpmiluguokrI8H3<9y5+p+VxU#hYLphV0(>CW7FL%9S<;ju1H6uU4yj3LdpbIr~zK+6sv$h(1NHT2I%aleyR)=(5-c1h{1BSc<uJHOT*P}fa-ySSJvVw)~M$kHAiZ8Ez-=az%M5cYzsC!MF?%~S+jO$G;sBFa@)C<EP11hv#(SsS}%QC)f=QVqJhqlBfsl>M`XWtN&nBpLRrESpMPTr9Z+6G*IknqN&ywnRMwEs+VefOop1`k)@Gtr5VI{<E+`1J+02kfFAT)QB6QNuK(N3Fg}ieXu#?5nJYeCtcGwsqh*pWXjF8JD-8RgyQ<_l}Q!JXI(iZF<>Z{W2`4@8(ixx`(G<LwkLe*hbai!i+>P(WwOtKl60Kxx6p8sS7fJ#XNrE_lZ4lhwibJo;oN8P=8I32cj>@n|;1k+M_6119Lmz_OxKRE37rDP=x67U5%#T3x`7Wp|*ClA6X5}GIQPTQn^kG*R2U7>L2e=?yfq#jTUE+ou|J1L__FP=O-$Dh@XV}H~p*jo{+4N!QKhI@!WDENY$dZq?hNo@K%cP9lPj<7{uQZtxKZws567S@i3Yd9chrj&GnD0J{8nPLS{bYyBQH)j&X=dkUthZ*>wDLKSA954r~VLZVP=Th1XE=zC@bIFM&E-mvJ@;v5JML;FTh62Cyvf9O%-Hk^%LO=gq#lVYkdeN7gLzHN4cgk4gO3SX6b+SnTb@dTOukpaQFLJL<5yDf1bZ|x5dyWR;K^vNZX^C(Ml=@3?KzKey%7+VKtWSXME#S2Kg8J5p#nMb-CW|?15aTCwFyqZ7X2=q5w)*9>{L<=zR5)#NZk5^A1$iv%uLnJ~A()1Z#n5*<oc=z8Zg#&Ul-EaPo~EqqYb(%?fMXnF&h|=yvTP{rR4gN*eyv6TPNm|9V1)`3!9mNpz#-4s*f!Atu3g|N|B|pf5>5B^u1@7eq1YWd)vmB0YM733$QybZQ(TV&gzLLoZTYMBZ^r6@Ft>WllCGX0)bepXa7i!{8%Odc8e8>YFq!Et8H8|wlkxq7f9Y>jy#oSR@Z-{;z{-?iwrSNAluz@?ozAAjJ)M1yuu;NF*7p3p4|TG#xm5o0#EAOgaal?#Qxs=l<78RUtQ%g6n(TzqKFaAp|I_+lkv=3Q-pr65gc6g(se{G2PIk23{b!;TU71TE(j@zAcv<pF$5?ZM?AMQbnRHP90=^q>8o=wXIcg~SP%!-adMSr7-ywNdW2lJdp|c7Sh}`B7SEDZ06P`=1o?_VE3-ZH%G9V21UKh?H$C&r`2V&?U<n#MB`BO$pk|#2_h4Ui*wpD}_o=L}g#b$(J4`fh8iMVhWMkg-c4}x<8B^VG=L5xll=D2Li4@<e``pZOtgw0z3F9A2-Qfv{YC@aKl0L4tEtp|goDKKA?gh0B(9zE12l9WXeFaZk(5$5U5X4*tFv_qt0R^5njbkO1Hx1H<hw`g=~qCrj?q0sV6clNc1q<T}$Z-n>hVDh1-Hi*}c#Ca8KPnw}-@CP>27gYC|y?sz2sDr`>bM-crm$=R|cm88i-UMYjG`(!f)!oBUAQ^)X+r}t@PPB_fUQHb*@@L7`Nf8RzEM^}A$G+H<X9=6)P7Co<q;o1vlawBn{D`<No!>O)n0tTnI^97K&dy;_Y}T+HQeOurNo<Tw`TuOw;-cfTiw-KX@BX-_Ew!B)7iwo>7O+n}7xLbniG;`Z7`gr}R;FreyU^3rxc%|8am9oCg0eV@%70R!UU+ymi_z*fx<Z!#y=mGzi_!80r^au}i|4PI;nfqBeD5qV^yfLv0l1geG|m3bREGEB`es)R6z5q8C=7cMNK9+_ZYJ%)T^GC`GlZA;aGavJDUpm>H*{2&mUbxX-!7a%A^WM-C#avs<Hl$A%?pQKrrgbJOd^MpgXbpcupZc?#qSU#do(AgYD9KzP1#`|KwMk$AW({pI3Jq;MovPr>ofE&qg*rJLEQtwC`1p@xW~u6HxW2h7ajWWg^0M(SnWZ2T8jgm%8@nFFv}vRY+AlKh3t4w3mgbeoho0*t-{vChER);Qrau=+hX1m*tL%(5MY6=)^pm;Pq{R7j8<rhi~V-Fe7~m8J6Bjo^CM)!zM1zB@Nx_xN&{*!fGNc1_TjGW8>Z-e4*XFqZHi+OhfIcRsK-|xPi?)Owm=qOq02CxsyQ;n{oYmP1}jxh>PuFmPpNL8FwaI-Ei}ZalG4{-3P$5epP$u!a*c)dbrbTrgaI4C{6`4Aod}R$`!o4pcxVl$pv|FL%DM%g9ySC~pN16t4A746tS{+VJHuC#4<0zIU(j8*`gyFVjQauEF{Ivi%=A^+J_v1UzN+}IvSo92re9f%#O)ZTBK68YOg+d4K|BXvW$^z|CPcO1Maf4?Q*MFs{SMTkX4NSqxnxO-x|3`&QUl?O%eB-R(PnwYx_95C?<2tP0V=T3*uE+ILuzS2@yt+ex5dBATp0u4UjCmt0nu8!jerMX$--CbrQZ=zT@wQOW5YWV4J$z}zMh=QE!gFA5}xvAu|!c<*BxcNf`Y#yO)fm)&&>Y4nwRcA!*sV!61RZt<nh&@35>d1)D~ve<2%JC1)0q1;ZA6!gb8>ifoJUz#i7(|>0_BskN%o_=@3y2S>K<@-1uT2@=r<Xa}L0P+;6HbH{*wUsdG5qFL#RKs`du*Sk!B;2_aCZfpvf51&Ip`8Pg}>9^L<~+a*`tl~_tJeQ692XS<0(mN^67dF#*JToBcK5MM!%U{>!gRrfBcr;~3a6+yLBEo`s?LwvG_yUMu$LJi#nOOvMUE0@l$GA~s^Lis^!ksX3Qk}RU17V*EQYEvO9IQeRRDRTfrO$d#7uCAj__0=UsKT4nvQ}mOOVX-ql*;D>XABd!VqW76r(XYe`z=d<?tRGD1ybP0d?J*`nGG3dQNuH-XL~zKY8jxafWtLEuLTzI=Y#w6L&OZ39kzE-NA$u*zNMC?98{*cWv-bVgk0RS}v~8ZZ$3(|#NJoI+?_(hA0^Pz7xAM%n`nE^)LtIB!rBdTYlD%i*C0QDqBCtQ8rxbjK_tymwX6-stP?2cx3V-BjGDvJpPO8{Pl_OQhAuy@&hUO8#EwRn-Jk6UeFk0mbVgW(e<CHdn2c|h_<Of+YzrvIz!t2pUYl-e#%&NHobdzIXCVX`-%}i-6KALazT_oNfgYv%mTWpzvth1gaN8-@nLI6oB<rr)UQ5gVSC{8L022=$c<oGDulCR(f_`@W-UA}=B^ZXEwrX$Har6Gdq-#=_sFkkKT=J#%1$Iza%-1l>{cFg6(C{zTduqrrVO-VQR)k(Xbl3_NW32OieE6>cLGnkIV_QNJ_F~V)IjNHH8Lfd_pF2}z8Nzxj3#78AnQBtX|t1L!T3syi(FEQ#*4u0I=!{6GSekR9Ms}Q37|Ge0%t=u7-;TBcwhZ`s%i+C7ucYeXL+;ar<SwcJc{KTGDyOJVFiSan*kxROr-j3)-&$aw+kMJ0y#@$0QA`MpMUd7*-T!jXY){do9C`yt*Y`Kd-ZDhq(!`9!0ZBOKxn`pvmy@uNTKPQEtP0*G9cEe5JVkc|1v~uNxz_k`zu1pwU{L(996p@*xqz<)KNG{<6H69ZonpB3Lh#oXPzc(_5IV8?LM7)t2&2#hnvG+KQTXD}uqBn#|JUjkuJ9oWK{E5=9kQwhG<LE_#d}bL!pt;#_quC^sj9rr?j0)RTu%8`g&8ntQfe0t0#*Dx&bYXGn?=KSJGL&!|U{5KdzxiE5IS4ZpoU%gbB8C0tVDEJFp#UohO#1T)xdi3fqg~l)tAd-jVFGP*_nRm#Y19hWhQIOJaZP7xB&rI}0Y^G00(de>KIUv;&QdTVhkl4<$q+t;?d_QWt1T53yoH`%%v(O^iVvsm#PO>Ud5Ky^V0j3>mRM9OH=#?d`3<&$)ybDt&ZrLM`B$@(Jv-^b=OCJGU&cplsbge97TD~W3Q1SrQl9rv%1L1w8};pXs4_E3++4B=4V<dmZ(wA8U^1s+|AznUdrm{lo(EfK?W6WUo17t*H)}fICa3}te*x=nY&#nlgbBC{j0fkkkw@87qr5;V^;SXp;pU>~TYh!>T7tH7RVj20`gbyHZE_uES@V$7KGBXyG?ub`=3DqF8gBq5CH&GugJMtEi_c#sA`Kv3Bagu|->VB!R8_J!e%%0YKasN!kn$O3*GuZWHn$?Jwx?N_>RQo4_z`kN<M=Q{&O10{Pa?;qJEMJ1V4gHumb3gl&)|f_Wb*60+jW%{Y9=L^Y{+CpR**?`OE@sJ`H@>UakML+ijR<tOd3j%2S%=)<7A(a0t<Ijg0+v>mh~83f9cWjVuJ10<r_@UY2)2HqPo>P{vQIjdq){aEA_2v8@NE$=$kV8rE}!m%QVzPAeKB;CQu;40Hm`x1?|z1q}fM(1do<%80~<6dLRx)R>Jn0lru<6G{j#=);J2CgnNW5=%o~1f$PSA8zq7f>&_P5*B5Y0&<<n_jDq=q-|8$je~+@u*b~jl2E>0O_X}$oi#DDsu}`Kyt+60uf1>shvy=xiOjtSG%uIc>$dF-tSM+j7r1?l&+%2mXkliCjt*jBUvOW(6227X`lg3Su5$Zn8?nV$vZ=udOe#hpJ1GETAIi)cp5?G2El4{XSlCnXi3Thk8G<(trapG>*{hsry<Zbg6g|!#Wc834~L-ASBD1cFBR3bJb>yK8t|BK(b-GV<5EAQ(u5ZtD-m^+9w`v&lIEj%!EeQ_p72ixjC^ldKs=LdMl91zHYWYgA@=^`8#r4fghP%RvNn`eS3f+U;!FLqSj|43QA6u4y9HF0>~ZaCDWYbL7}%;BfMk#m;8gJa-SLuz=(qui=3Z`UY_RY?D6w`-1{=zR*;ODDhWJ>(qX;VqDy!@w0h53uzQ7BiFiCo}fw^2hzoN~_!KvEvO*6{&w*?(Wk(S*O%<fw@+xF?R2tWQ0MGPsRlnu?E*VvYtS0OL9x}34}pyI@SGGO8e-C);zn7d6a~9^T1lv&Rbfmhoy<jVn0igkCkgRu@^gTFW{{^7!LAnCfn&XIqXSB?aR0sT1ZLAj}m$l>JDj}1SL^#L_sVm9Vn)4qO{E8Yd!`xXk9*6@vPSR=o$<$=S=2}Bo|I1g$tOf^!yN%k85Ev2^L*$u!ytff@vp*ZvX6iquM3Mp|ml$yb@q43F#q{K}qIbWiA|usmrE;?L?s-D{P(jDXJ#Np#WmVm|)Oj)SO>iWCkle%c4HG06O9<tInaG!=h1Plg$u&4pM$-2z$WeAwClpl=u=24xe~wv>@w_Rlj}1+)xoOEIn!t#5H(gj*nXNPqpmmy|ldYs<C1P?7s?*E5BPs7RU`^KbdolV8on5<u&4dxWk@mQdlyxh7J|8nFeW<Du>c{2|GIpm|aKp6lR5(TUp;|a3f@-Y9^5L6?BHe#PM{Z<{`ZfBs>@QBbHaFFkWVR8NHlnk2RQRx5QZ*e_J6h+@L~cw>mibXQ2;wNR4X5aL22;Xh_@$;0{9ljD8HTgm{(7H<VF#1s;0*K3A2(>Qn2R<fowtNaVG4_*ovG1I9@Vxzwzi5mNrfTK*(7cM630b{zH>f@g2KJxFGD?Uf7AYlfD8B>k8ZSsZQ0wDUw`?=!>vbE`>gyAqi`ROJ_CJ-u@M8&qk<u=dwrDHQ(%(_66X=Zxftm{%~`4d1btoHNI=7-AsP80%G6^=UIbKtLwolZ8mGo|_fsFd0uI1c}YbWtTh;Qc;Dw9^r96BOIVdRiUSUeD6I$UBM+IR>WHq*$lQMbe4CyPIve8GPH?fM)sF8(;}xoQ6TxBUusezj<GNOI&u#g1@bu4nf276GWIT;Krb26jUYIE&shNnv6*XHIHWNHOYaEJW^4^$gC1s!F<FT+slnia$43~K_4v)L%TKPpKR80-14RyeCigPIA}O5Z0L9|L03H^2=ZcynPB+_G!4@<OBjX>aEQm=0(<8h{$4dN09!xRC7udhLrtW7j*ec%(OfY2BYlHMKJa3Iem(C|xJVQ8vO%vGTe2t6J3=~7{cJYE{z5nXe_VNzP5If2F1kIa+$Lwc7(8U^F8HNt-F@s!>R3;DQwvV9`Vy`sqes8q3B%s|Dwd@JjU3R;u8&!69!nx9t^6uOC!#6HAaIzD&!6pru{`zhvxxzI%in)T_{5?5<^<wT4dYlL<6d+2dzkw`CB4k8`_jocJ?`Ki3#ky^L0E82t92P9$*0(Pq5!5bvewSDrFGguh*_Vj4^9+STyLlR(lCZ>+=T=Z$`RCqoQOikgOl-I0$71Cp88Pr*(^xB-wMvQje=VWTx+j{c&^<-xQ1p?lv5gQkV)UX!ycKbs)=<Dg4oE(O&4bO+Sk7Yu$|VOtxMFa+0k#Y%e#OJ|auhax4sS_H7^$5<vA^E?2m8GdiZg^_N9W^%Q-Sw0JT<so3LjPr7-%imc(ywtge{<b5g6bRDAh9MmXCj!+5}CyEl=5<Q>xBjwH9rui(I~vm?aCfQ%sN;<0RiUfJvI!72mUuDl{7SFsFX2)K)k)WZIr5308|=B_BUS{5{nQO@w5UKs$1wvInu7;iMs?B!sNF(jJb=@gKM#<q@=f^|fmz>BF~+)<#AST>t1LFt1OvEtO_Glcw@TM3!Za&BeKcL?Nj8yl%~*AgzSTeM<xUqOH?el*=pBpb;DTZ$_xH^&R5`s=2GE2rc06hh!fpG=b#I#}us`$->XE$|L)Qp19LA9zWDsCq5g3gog7e_$<+=P(AMZIET@LkQt-xzqAt6Hr;3puw>`lUGQny+EkP#ou1t)2!sf-kvX1_p*+%-BH(H`EtnQ2yKV_I^772fcn3x~<;hc?w@Y~FOZE~kh>;I{sHLu?Ofvpv+uGBk1$mXI-(77MMWf&n%&h{gfv%{jK5Uh}yO-5AB_6X#M;3ftbWRuFmOc?S+M6kPL3)QKBF{xo0lA@zDSwoXp0yqzunfa<qQ-8hhTbHEwInn1ur~e(IV)Tuw>C|ZoEIxVuN;~$7c3K){fAU#vjLzYR<9({LLy(<ofyXDZ|~ck8*(M^sQM%a+L)Pb#yi{xK14n)km?COy7;OtGXk8#`@@$#_=*9qGn3AkK+TFjwF<f;ZrR&)VQPu?HHZyy4h^8WedjYeR$gnWxlZi`kr+<@Pt1y<ud*?h1!p-Z2Zdn+pXqe7nE=uGNvL^q+Mwlc<Eu*Dh+ICn;MJNBrUU^bvV2+K8fndTPMZe~-1+9ls=%lV?f2%dk=YA<kYKxz+RO8PkAX|cAl0CxM7yy)sf-DV2z%X_B(MmWsVmJ`tV@R%IHd&%i|RT<qU)F<Xsfa%Zn`yS$zAHpcoC~42O$d!kOnpoN4#V>-ZWG+xIXxP-3;1Fa-e*!k<d`zUosqaxdg&JmpOmlU3=j8Fv0#+eFPI-jHfhYHZ$UyLi=zTXTAdK;N0yH0_1jWoH`!XR>u61Q6f@xwgUiJ!;~(_Ax>{$i@*_-y~F4YN?8|_9uHZ~;%099wwl@$ZUi$-jUOJ49`j6U`$=<bg4?(%fd9f|7Uh`D%xn1dGm;$DY05SY6**qbldaPjuBU#0R%Q3~P(KNOnw_DWeyqoNd*hJMHggjdrq^YK(HPQ{p%vU%ORBqWD{|&&8Tr@YyMbKS7jPM7rCfMG9#m_=qYxSH60GMj1ZkYe2k1a!+Dmq>5N@wGqur+M+?hbapk?NE=Is@D@;S+P7;>`AOinOExC`-m&X*0!o}Oe7c|=lbR;eK>&t|%?#5HWeXeF4QZi{B)i9LCpz(dIZ#0a9=YYKl_AXeD4Y^e%`n^Gj<goU2ZwoECXPL)7E|L)6_xcwifNpmW9U?a5Kb^VZE#g>C5j!U_V5C|`)$UX5Q{JjyocxFTfWUT6UzJ_03YOsr><o(Pp2wrVEuQa0Uej!yo67rKrI)s^seqw#lpNnckP(Om-h#{Cd<{&{qp~)`9%jR)V;dRMFsQ()Vl3XH8WBF6jHhYVt!*n*rt?EPCu}`te9E)lF#h6)sRT6LR)>_m*0Gg%m5~e}rjd`a&H@)TD!JLpdtOrcG4tGC6piL^7p&<C1g~mB}^JD}~j1xOqmsm3_J$sk_@R!iufk7%m5}!I%NXUP1^<p&r<k2K+&~PAY?GXFlBAXqOnD_X<smHEJ{g0OMHFug=ure8czh}_kWr)G)i}qrN^sNanW*a4rD}+ye#Nk6ZKlXH=GVV5mMZPCHONjTqI7`}tFsW9)IaFJa*-(ych+po_kSYHVk2)PtYss9+hRSP}yM_ds*svAxOpQ&2YH*A~L^7>Bb-RuB-m9b3<wA}EF&2VI7}bveu8O(SNkNx~3Zg>M03>X!C!H6GGg-*62yMFp_=FD+<%7ZU<NRE-;c600C}i0m0r-Ph&ehv3aXk5cYrt@OBt|U5xdiDY%jN^NQGBg{p=*p4haE*EslFaasmvFWhDrxYC0o9)zQlBw^-`1?nIX1>zlfJzE<rC_JZk_>8auhahFTfND{x?xh;{M{vFyl-povw2gtU}<$C7c{g7HYN!9kS@kpD8%^b`Qs%(`IO+H|!!-lT5{N?-t<)G41*BY7#K5kS2F`iMPfUEa2&v2#K6DErJfPQ?uV9$<<(u#3Kh6#G$0kkrrCCT!vWzjyzWCK24JaEuaMq*TR~9oGFRg8LI(wWDb9*;gK{kJLjsfk)ylsv$@fB%&dlf=Q}7_9cB{G)Amd7FYe!V8tFHe7~`*G->D{K!x-uox<3kh%uWX#kMHy77OfYK~~%^E=SYp(syeB3d&-~9MM8FU7V&7<FvSUuUA5HBf$Dk9mK2*ljBM}XiYN#criq$>Y3Cy*UYC|*r}`md#AVi2L01~PBk8Wd1Pt?_y0xq73ioVb5mpAQm#n<K>3_mGoz4u7FxHf%k1e@Qnm-Af?+D04WFQ;q*$~bDgO7*Jdb*_3b|XaNK1D&jeNxid4l`zDLTb<ENhH6oEo$xNXm<M*3)$0Me7lmx+z{+u;NAPQZcj))l0E8+UQ?}fiQMz2{Pf5I&LJN#K7(YaD17g-}>B`eI*5ex2?}A5r9NH1}|+zuEEs@JbeEcvC%J##j_@JXb>2)A$&0nK&4(fAy3o0*CjtbNs!JWher@&<kq*&XHDm6kDDq<le(g<)O@zz5xEVaknx2&0r;N~fv=;s5=y}t3E?@rWV00mC@UJ^_UKre=j)6duq32(n^x~M1Rxpdvnke8Rr6L>B~$VIR5>~Jt;Cjb*$pgBDc6X#L9dq(9mS2M*Xe3BdxgDgQ>a|FzjUI(GPzz|<M&1kzc1X6ckNDHjTddT;($a-YVc%aA^0t?2jHP*T;T~!PsSWVHUvr!)uUo#n|`f+0;PyHJ0-Z<8q3IQ{~9l)6SWx@ljCN)Agpj(_BlTo6Iz<Ny`*HiQ6Hv$E5Yol`}-#cZ}Lkc$+V-|ioN72%Af|4bn%GwwJ8}IF()aMpe;b)*m6;W*@@6wTmbKGQ}naSNzsfGJ+MX&yJq<jm{5#ag2s{U0hvAYk(>gC2QZMeq581AAane6<l7($b(+;0<fR_9X^P(g1;_tP(8Lhh;&X#TxK^@#%0jwJ37!OIu*yUb$#38#^Ud9l`15))$$&5%`>}pR>^(B7sL?A1b%n>VaQSTbu8{2j1qZJ~-|*h+X^|+lLsR|qE;y40Pz^(p$Z5v{zTy+HbO38dY0aK7*#ZfrH4s)kE;=bb+A>scOT`f`rX$gJl4(3jE(ncun;kAQPsqqYXG}%;0q?!t{b5<+M0Tco0lTa9&T$-v^m^jBW1#rq52{OzKn0#|eHicwTG->+S9|H~8|L1$u<Qh*LlLW1zHN;1Z3}$fKY7nwa)nS16#d>*d3lnAiDYD6NxkH3(Prk<8OinYntXD4JEbH}W0^W+g#(Q}B*D37P@#P{^oIh%MC0v_zo-V>jfc`t;0xT>WB)iB!ke9#)=AI(t*(x&er{?Tp}eS6)P&=my=8YL$d=GZVU2UHa>I9b1WLuI(qDmEbvWHM3aM@=vG%!Y_eyxWZkkCYxrxGwJ5`*n&@bLmm=WCyQ7LvyfySBQ8|&I0!^4GTm8w954oF#Mbtcp@dk9wWF2nS78jhvVQ%)}E-Kmon19+&W%QM#efV8M3HQhiP$qBb~Atc9VNGry`lEr39_=uz_lNNJIDYUV$3S2s?L}3pn$RNtt>32faTf=DwJNN>{(z`fq4vSnxpEyZi8&n5pBAa`|b0bLH8mr&|hN&E-#p}AoH}~0hZYh8rBf=-cI7BlpG&pt~KnmjyAY~s1(o(^EO*=QS&|p9%HHJ06Gsd*W1AB4Yn|!;iu*tke7|%0COY)g5)-!g?PO_BItCx}i!Fz7VBM$V&b|UBs7-p<3#cpeeNZ19te>SJ`SJ&Qq%B4Y!rl7_Fssr&W!T(S(+KT)w=C}s21k^iR6Tw5K=zV8Ytt|;kwmvUdLD&rD0;3qV%WjxM1-;=Q67@Q<V#pr|1t?m)y$sNdyLcnSK3UV7T$y-gHL>v?kughS&$tT_B2o0JCHm>@<mYlnI}&xg5NxV)kdhb?@P=8Cu3KHiXh<d2^k4M4*q;$4DtyG1NQ4^zPzJ?jXKL}jiGjFb%Fhtg=#rXfNv8i&(gMgBB^1$dUPN^LbE0g9K?qSdato*S`LD@@v4I(_8R~mOI~Q6~p4I7Z!7o)&uLsy*ieNci)KIUwXxV(EL%iK6`qwGyBHnaD5F%wG71nNB5&*<9f6pNG<PoUCPunx)Q0-zuM{X8ghGkw~bp;gUqjJ%aM<yGDVyA*`*a=_z70z;_b4wyDLw`Fxt#FEozQ&2pYh)qcfRI5=NeRa50r830C<m}Tkc0)Ar10y2ddWzm=I7+og-1uQ9bgQwbXKXMm;j&h1t&M!DYj1bG2%`{COG9@!V=YKutsy+M_8#d8cyseYEIR`tul<Y77IG*PP0%@msE%bVJu9*ROCxTW3ZeBlk6;&|KlrBVnI9L;6C|3RGqZeP$5MS#_&=NLooEq|4M8Af0}QuJbw5UPbEz(-MO>*Eix3<!eD#`z|P~u@{Vond|$fVe^<~2YxJtGdd&<i&U~<t553L`W{10>bpwNs`!!y)Y$CZ+=W{$jv@Z27V$r@TUM_e+a}qv|dl8rdMM6%9V4scxEx0J1N8u${pED(>XA&cfOyMUqHF3Q`t6MWF<lGd^aS*99nVp2YX~?HYSjpxwbFMawLPSDw%!Vp3&87O8HI@=){MlLpwjNE)MU_}$z|uxMUX!Syl&ZY4VPLKI2gmaUr+rGqKUdHSm`3K?1-R34tj)X5oV1<_Ch2tw?30Qxx#d$#HJUpz6fqrI(6Ze5owQWXrQu)19zP&uAHYe<1`F7(2iB`g4SxrmedAMvx8jBIN<7*&5$V{t494K2sU&Asv2_@RY!&8wy={&@%Qh?dz6LuMIAb3zQkSsmSdqFWTqAhL#4i~19Xm91cK5k+_*z_rt9{Ov86~l=u@bF`B=1>_lOknod+-&2yhXne>3dnPBuy?rh5Di)ZZaW0&v6e&0i;wj4%5bhf3YG@9)X^>)Eoj2<<jeGEGBXuO=W#(`wvlH0|t_utb_3|!N@H#ul$C3oOaEQ%Fc3h)8S5B#eZ->J1e3}W*{(N_BX2RxoR#hCvD~7B$griwU|G~xN0-G+lS&Q)mN{sHlg^hkXP2BrZvC6oPp1qovTLfJ91taZ)l<s{DGWvUY7xb#lNGFsq-B2GCn-WQzsAnlIT32n2I5SwEfqy+cng{@(W$=UPx>=8SKZ^pii~7Bs*|>WRchcY?x~TL6QtGscoI5h5WkS5cqszW-F&jS!PlD&H$E*{n7v8B(4r9HH5DTaC1OeCPPL9*EQIgAVLsRCXItT1?8sEm>96f8HBbJnC8CzunTHYds`Vp-g$tT*Ulsu*uw6t@hvWAXkR6aHMh{QD=~{o<O9IG?qp^`Oe&manc*9=$pTS`2cTB@0r3Og1PllTe!sGek3m*GYorvKME`C{0POa&-LP8~4xCTP`bAtfxmAbholjYy*~yvTFB<_}ng@PjUnq*UgV|qB@&^)k)pbUB{Bz=lw}WhX)axc0i)e*dSxP6!?f1QNCF->xmr5DEw*HAOvMh;Z(#mF?;}`KkRS@R;4;?p~=CA<!1>A5)?hGHYRs;tQBD!>H#Wj%8D!Q-S1^;T+okQ_<1(*l`XX7=9nj@r{g73*N=55)9WWji&&B-j8Fak;L>WFiFT~^{QmkxBN2I87>;*+fh*=;O}>V9v_Q#G|GDC5yU?490&K?JaIpEo6+r9nMUdC2$Qt8v(D72AFgG+DwJUN}m3q(R!fA~pMTouH3;+(YO%VI!8iB?=Ic74ETrv1UUlGc{YN&+YLpTt&gc1ak#KEi?Tsp8xs=@p9Lk!D4E`-agVz$p*!)dPSvnP!=ge0K<fGf?N{V3^>?9YC-eP_K7a&%?%mnOJHevzvv3*-+bTblvD_A8UGBTDq=kp%&w2^?FpgZ-@mA_^#N?ALXYC?dXrE<)%e-Gpj1v~@@+6(3u3GxG(Q2;M3u9a8Xv4d3G;~XB!>xD8)kJlwp|tmJ=sc$0K}pr50hw<Q^CZSzW8h?Me33nQ7CIuX^Z9nZLM2@M|K0&nAiXTV_owvPQ<FB5cf^S%eZ9g1gT&C$p=evvKYspSWQbDtWpBSsZKy7RV|>>^M^)<Bilgueq(TlMu?Xtw)eEP`9&)`^_--P*smUm8&pfYVQ=B0LDg#L-on^)6FY|kqM(&vfomEhKUdWifvYZTg0@gFk;XITD^#_qF~fx7$#UUeDU1-EE|QJff;~qy%h`N<LKWu^(S0(`<ot3H7w+vc1Y4f+TNfB}3V?0pW6juv48oJlX%erY^kOj3Tci7j*kPo;{(dcH%Kdf7FCz;z6@6{9ach@pWC8!vC24J_W;+}~LQdWM5Yo&DAwp1H($?GdaO<)IP_J&T5C5HIEF5F4E?3qi7-1|)11=>M-U7wUV{-mcq=IG7UGv9*$CB&f=J(YOqo=qqB=T>#^y(UuiMP*yz0PxFlR)_Q`_-GL$yoZie=Or#({}W6fM3#YziR9Vy$Y_W(dpVUwai&X-<14m$`B=%#r)3VQ}v3#=5zhoE?Mv(nL+a?hIMC{Rc(@xQ0pk@#v#<Jx#;o?vQ8P?pN7d=H<a(#J+?vOrvjBr6+{T;q<slJ%DVn~-w7@_WiT#@jI_P_-57xNU2#KTf?}ZUuk}U%@J?|4p)*lAwiZ1(`*W<+JAb$UoA1gM6k|aLFHsCwVGdo;!LPPpq4sSefQgx&emqq2&-VT~!um#i5~*kerdh83ClBPIi^L9}AKxL1akH6mo^JK2ScGxTh;F7Lw8GhIPd;hAi*2fZ^uMhud<Dh5c36f4Y25;&H?f_SEv5TZp%}=GUvQvRmo|4PYcD;o*KdJZq7$6I89b~;raK<TbF>dfF$?N|N7;RZcE?%hg5WTcgP-O1$EWG()PylL?1ZAUAdM?u85Ymthd*Spem}BTRG}H&Ww`J>Y&d?5F`~<-+$-@*9i4KY6DhqOXdPU$D<#LDv(5oLw(D><Aa{fa9Vf4#cfK+!w+?g(pe=l|^)VMuqLy>n8|~wr)%{0EYk5z!(E>la!!GgBqu<(uyEO@xdCG+5y6QK@-cg`$-wVzt5TlykY!im9v%$5{i-^*FZV5PWJ~%LekAWqBlFLl}XjAk9mv#m}K7}?4DX$b#XzGXqRhD^~<7~I=15mE;AWDpudJ?<)z?CsERZzGbx3?bXStq)VF|hxa<K}E^%`L*MpTm(tjX1~GFb@NZJWSajgD^{K079pmId*0oppS#KoZh8e;yYOA7|U*yD|Ce&vC)cN35zr#l(Yv%-3QepZsgn&>ux?@F81qgsMsxFIq%wC(3`-4aT4`E*MD=GW;dBmApBdNj<BSQa-aXMY;`|Knnu~@1oS#u5&^iilBT64VYHO_P#aN_5{yqpz-mQEBxoJyfLLD?ScqV+x;?RC8g19)3W&JpM50IiLJs&_n|Mx&EYYf{>PsZaT1p7^2@pYX08-V<DK(VWtYp+e5^GlIXdJ~?l?}Sq5{H+{f}vg8NdGAj_-0e_kwn_*LxQsZ3(5lYedpo|lr7AFaZN|6%#x7}63?~ugAXVHVn7L-Fs?eZ3mq-;^ylJKWDkF^kz!#`YqZfpB(z@X;LgvHK*tK2D8(OXvEZBLCQsr3O%5izk^zc~7W8l`M)ZVbTXS`jKuFMTcsXkgVol+l27P{Li(ikrhG>vzH>c3-zjJ+BFT=DnS*y3&4vMycVD)7v92PkO-+(h56{P8x?#KJ)eE}^H<&mFxzoAiJ^sW<e6c#>}i8ZkMY4PA7I9zPdH$|1W>e@P76d36Jz#?3Zsd6w;XAO9MW0=HcaoiPrHSiN>IV3NZC3dQ#XYED^L{b4$daTw(&dAWPa~`)HH>rwArl~}9xWu-ops<N>s#vJIq5W+{D~TZOR#_nV%BQCB|9_hS0eJqEn99^mdn&iJ`T^y9;+w5a#`IR59K>O_1e(VZLKg|50W)hI9<$@oZHnd3oyr~LjYst{7B4}%;at!If?efy6z4Lq67?L&J()MdkO2zRC>ceN=<#JiF94MzptgFTVpvd1bhcni^e7R4PV{@1M}WYLHc<P54&mnZE3)KgzH2yQ{g+kg_%Yh~)S#zjO^sPri-Zd?4)vmdkXD)Sj(!7UVTLS?usgNl+R|S(y^SIEFesGDm%~Wl3N{)MGuM#(<oqZSD$W7epyJV-`f}*<hGw>m?h0w;(g?6eA02G7;))_tH(OzpbEfIi##)NO{u#Z<htb}rKSRSpD*0DaJ%hLdn%sG(?M{HPGWu4MXXyJ~7^Zh-ca7{y@fOuVT0MM;$V|oHPKVwge+~likW~X?n|12+g1V~n4V8X_+pxSKg@IAFaxeiNAO3~};&D+2(Ea1(r3K}%iOlg_CXj_!+Ns!&WyIyGZ^Ryib}Fb!Y}dq0q>ZyD7dZ0Ctxw#CK&p_v$xg=88u$kknmcrM5{YT~d9Oe|*#|>ZAbe6yL1|Kg2@NAXim4W1L%chdlLy<U(76X=MTl-EZJn29>ik{mhi8kslrmp-$7R?8|1JGc)wCP!gbOs)%ME;U;4ad>acKf{6Ej}<GO`T}f&xl~SQtbQanl?C0Ez$#)c3BJ1tU5KvLmQo9<05sPK`@XA9b_V#;3K`{yVXdU#0Im#UM|&^sd}VCYe$;p+q|3l}G>pfWSd>0cHVh0Y3tE^1cbwht7LnWvgf%CV!G91BGFR8K@Xy#u7Byx}}y#8kG`O+HAS!9`<CZa|nSU92bY*8#f5gx-6q@m$Y4(Nj@Bz_j_|}(d7d2K;lxd#H*4aBEvk<CW{I|5sD*vnNaoMfr0l?rd3j*3laKM9tvoPV&+Gxs)+WerfHh9(T&rzHDxV|Kz`@EwP=x{yw0ri*Ie#uA(Y@PP3NLavXyI}q-sW7um)x0YDupy^+V8_wh)r9zBLi;=`5RJN5=%E_K<RGj?V2!g6>gLi0JINUzFOVC?m}?!=Fg<q4lCBgk)cd1l+GOpk2L(${-QEH*r7Z5dYlOr)KxGwdXM=E)o^3G;g>U-~NUV)A>U~D(Kz$N<`S>H^R=neCv4g<YsECB9E=3qMK!9ltylvAsKIz+<rF4afO6ml<QGeqX?swZYGl@GE3yhhY}g-%h5@F%~lO5$@^KRm~>){F41zacpL%|p-hSi?DYOWr2YP1!rdK`E4jna3N`D{F8P!E`aig?rETkJ$4~+EN|{qQ2ers`J>J~R9{$D2<NZDl-uJOX=YA1!fB%N4=~>)8AXrdCyL8?wg9{mK{PVE9?d%T!?hD(A+3Q~S7`iSS8b(W&?O~BN^Oqf4s0j%V_22|6*#05}L6T&r-Od0@zIs^Rb9UWqFi0y{e>a9fEL|1Sr-XcNWdMU$?FGDt6e)D~evbcg=PkjOvMqi!IZ^9JQRxQIu0N>d2?BQEI)qLMmgd6~BcOz$?C%P5)bKaftM>{NBO~g~`n+QAehIl1d)k`yldNZo*(fKpF*BN|i*$*962QAjLS^ZBs7QNS_pSq&qSO<8khM+63b!|kQ<X-Aq_bLo(r7rH)NS4RA1I?kYNm~qo7zJh4Fnq(RMJ8Uh?0cB!Ud{%7=m#k!(B_EE9jXWwEU6psnE3uA38#J0)d!#Vh1EH-5VO|bR%u)Niv#otBx!z(fOw;*A4~%C}J=e42kEPKFG5u2j4@1fKVF_qZ_S4O(y<Gu~?7Z^R7!2ir(g>fSmY{AVrtT6Umb(C>@sy4@n<~#|#8GHjH`F$qk2vnVaTQabQDZ-!rr{tq{)cVebEyvBvWKJN4Ca#IWqw=??Zfbi7XcwJvAFX!>ovp8hMg^Z|qj5bdlF(fT?F6#)X;P(a4IXYLKR|L}5barLq9`QGg=i%q0hE|#}z2;D{@4ou+4MmRFiyT{E2MfMc3P}7?yC|dWn-&%QT2%zH-_46`eR78w^2}T8TKGgQ)-!rF3@y4ilk_N_z1t^PF4Sgq8by}?Z6Q<!5V(M>y<R$JBf)u(U5Kw%!6Ef^}sw)Qr4OVFHJ%ROwfBO1ZIe@yg8BPs6{?0v+_aAo{?ACtpxqbK~u$@2fvUo5IQ}>mF!2u{d)Dud#HxhAcx9uvzvTF|$(D3+#)(%GSt|(5yLA(3zUC5796AF;O1s}du^*iVAxrO^sL<Y2utqvXzSU>>-HcELdbx<G=0k%DE0$>7YnTZYB28J_{P)SUwEwu_s<K|WFeWb-oFVz@^wPP5Dac~H^UoUe|mqjL%p<Eg-F+_9mal`2M-1!~5b;@z{^uDBlNNkX7`brPJ;-jSLKbmA&YZ1f*#s%YfAb8YbRJ7;L!S@O)DspIazGD8&O_`)0`00{H9VW?2sxVA~MQrl%)}s?<U2|q8aVND;FIib;>3B9%9MND)hjw*DkX^(~RrSf@MdZkf_$D4bPIO*hBoY=`IZ`CZ*K)V!Rhc5kLedXOL~;-0#}rZGhqG@v8C@(sR4Ut3!gLaRu;K|Mvo$Ymj~$8#;pmANO+YGCB1kLG2T#MPY*aRus}d_Ta#fv^*Asz=WGXZ=&xrw^J+X0J*T#9A=XxmBE);UC5ac{i+=?H>liG&ju3U+pSbg7sssQ*P2ks6VJUj*ko7t$u*|*_D5F~>z01y<B2ZZrxKpGH;(;$-k6k$hDiIIeg0_Tuf6c@u_28RqIh(G`%FfbTsAOP08N}Sut)PuXC%kS!<L834RCI8@j`B*%Tf06=#<n+Z>@w1dHvNxhiaF52VLEbM_^5P;2bZQ3Z0?<;vek*vt+mdCeOMt>$?!?1Y4Z(F*B%%8|zBPm<y{|q(Nn4xf-vVpTMsQ4mixU=M?wfv|`T#W-Ymnk0U)b-NwZw&fzpsYJg`FO(@7%UKEO|!_gxJi9-3w2^lv0{;%hS&5`4?YNy)!q=Izy+f+Z>PxP@FqxQGpv+j%jU;|0d>tYt_I4)t#$HF_ziWb;exFWXxVq4Llc;O7<fdr_)}DUAv_fQjB{JREuVk5F4mhQoTZFd?ZSH{OW&G1avDDf{rhq<71rrm@SBy0G=|4jzuCFX;GI$)1s@2;m7)wT|Rfsp#AtAl`9IIa52$x@=M#-79b92+U{bfcNo?V?$azww)YSpC?MEir_F$Kf;?eCA{*WDsM*&iO#wm;#|O}MB0y%NZR}|3mmqs1AZ*sYt`F~|O3Zz17f6N2p#pbqwHfHDnitXNwIuZ(jc6zWbi2vIfUNs|w|UwV+2-Nd96*6|MGnVXWZCqe;!75476j{w)@O&4)P%R#4G+;GZF#hg0)sxxK72H5bjoi?O1G}Jv5sOC!^p*rt5<>OfI1}(U+e1hN2zFS*AGDZ3@~r#&5;3PEJpHAE3m$HV_*ys-|RsH+@$=8qebdS+R>b!gq6N-Rik9pfL6u(;G1xaxGWOGn-YBIM-xVvI{q9|_#yd-T5a#h7Ea*ZtrE>&RT!nWoTl@;YDcX`3rFd)@$`5-6vXpGH+)oBv>qT3eN~xBoddLiD>o@5ycEAzzV(Q7D~WdKp523BQxy7AEdd!&+z^iT4l%&~ExLn|Yp11&)Y!bzXu_WQS@u8Pj)pqTjdU7uk>WgbcW8)xJ0H6mWzGdWR<BFdU?5z?UE!8d@!DgwX$S&p%{~lqPFAtE!P@T!xe3w&RA=rH?B+C&nlKzm6~t0HGLmCTn8^msQnw-CfP@Rs!YCN$m@W${tQ5jAs~ChP7$R&xiOYrqiZ?CwwE@W>S_)2T*dEFW-II5@5^qiE`-#PXo8RhcIaVf(CY)5I6*BP=WZi|r!3F@Qt$tf~098rr_Xh8}qdpM+3|&u4lc;YQ{#B_+tBmGAUsVd>J<dAR0YrMVciS2Ngp_W|PfKn5gWDu;b*%>A#!C$ya+I8ZMD!04=snu)2_bi%DV|k3)5EU-fSzJFI0g3a9D%Z3RHg!dGP;Zc31W7hhGgJf$qv>Y9o{j~3CG}ytf9#Vw|Wvux3ef8x@xj9ydS(JAVHte6s5w4_?er$4h(?~*SgtR*56FpvjI)B1go+SoRFt9@jf__h?XMgF)olsF$dR})y8V8mXwr}w%nN}bOq@-axr#xgBQq?NlR%FJulgSb*ZyDWN0&a8oeh^FPk0&3cVG$`*cQnAs~x7Rf@%%i~6jmmC%Y3t&di28j{(F3gC+>j}J!OrTTcCqR@e{)n180a<|3Ej3^^-275Dqa$CC0XPm`=vvJ5Q$sfG;3?8H2ii*OeO%5`a0}+5**wd0bGG`2^@Q(~|$n8?D8nSoERoWF9x${CS4qPQC1t{WR;=Uk@i+4FX`56<R;P~QGI9w+{5jT`yt)1~%^IIQ;<bJdd-Hn#N=zQb2cqY|?aYaCg5g`!&nJ`e6;*}I?Tp*|6%x^9EMJ~AgGE)E89w#vIoaoHWMwz;xW9wf!^ek<}kFEtyFhVwoNS^7FHll;13bMt}M#8j#?5{3z`FSywL-En8g?3md=YQEXlN(V@<(;~J7nFwPO2e`mY6vg|Bs0FS1Rgb#HIBwRZ(FeIHU3}e?3_7$`U0a_1VK^!w_}*XV1rF7qlt?S>>5Lafw=R{5cyDIKKJirBnnNeE*6?4CWaQ99+`%)gcmeL7@#Pv4|&PA%saX{5jgs2(yQc}y?$I$EVR$HQ?<n-8b-tq{b?5d1yqp33&$g-P_oK#2kltRctHpRM9kK4ARW<c8J0>dst|0CetcFqziI0*Dw}+kc8P+L@$d*<iaC+3R^RY47EYs1j>UU&;hVj&2Sha>-`>JL*h0N**bSke9Q|b>(}whFS)+=x7F~h?Jj<M9U3pC*2j3I4`uR)@<Oc7Y)jWpHY^GZ#NF2eKu?EO5MmDnDtas<cS3Z_T;T1;0Oz)jlrI1wi<Ti(td475_9`EM4d2cmTdYvXn2P0O#wqMH&g|gVn=PXNyPKRPe8f?!lu-J+^Z^Y4;VC?x?pYWtuA*gG+-+R8!G{onV*q8sLB&#go^Pvff`1xG#seZn`|Ci_!e^>}(q*BaRsnrjV={#8X5z>3!5u#B_mc5oB%<v)06DGWc5E4<GKYH9qi}Pnmz_yQV{^+XOiO=S*^yJOo#<b!yP(Hm%ga9B$)xMAjRFk_HrSqpW{C4@gEO8OIr5p3qtIomm`pcHg>(7#E0el%LP%L8Cn5&uBpT0Kq-Jiqj?{M(?W9ggApWv4A<<Btj!(F(9S(1;wF|y?Ju{3Opl5+-Z&HQOQL>z?q-ZRT;LivTbOtnPdkGOe5UDqV%@DI&j2R@w5ADWHC))MQdbK9Cf($U|#wvxiqP|kK^ZCnXMhqdC>A3ouU0W0(uOWWsTns`Kd`B(7br&s;2#Z1m-FCv&J_1(1^ymE)R>PcvwD@Q;AGB>esRg0PY{~$d`TpUsnNc28XP3Y64lC&CEga~wU$A{)WOXW9l4Ey(n_UKux<<9)8gd%5L<~(VQUz6o-YcJDKG;Et9`fnBjE}F5RtB8Q8Dq8N2idqW#fLGl6)ySKrj8`<oQnR($+E7I(0g2jIH$NmkWBn+Tpu=0YV-CpI%w=jy#K!}5l?8DY#D3tI_cU*R28?Fx@5XmCM5*A4d_ho!{2))K{@wn!pcAXm*C@?a7coBxIA_vNz8v^0xL`yymcz=fGKO9*iMBlH&&YM4UJvP^8bJsb2i2r_PYDev(i>fbCnZrYbR!Z?Jc>qW>RRa;j7}!W5YzyYIN3KXI&~ogQN|suo)1pv4>qT&Wjbxhvzjy=LeeO}L+#L=)*)xF$3TG!Y7|VX^xRSU$;W(LOdCJ$l%RMX(qA^anJ=hRyDaeH=M=ijiBm%%j}c+EH2~OSj+?|({;yXu%KV?e&j(%5w*a_{Kfr=rN%0?xHEySJpb(d63<T8q#Rnt0>0Oa!%U-a33LSR_8B|mJh`bT!p_7$<i8C>vdTa*w;ggsXN9k7b!a7jM>~vc}EG%ij3lWf;6ogrvP)<=ck?K@~&I9I3#he@vc*D@u6GqsZHI#zK-<b?GjZB}`H?)Z%LDG(1Hx?i(U{`f&G&}ALnvQah)wjX|NlrA6_rb16iQ*>M;##_0%2#un{7Y1YV3LfU-~YM(D@x+N{(RUz(t%joOc(f_Y&+CxRSmZ!#s$7;hZbf`6Mr%huQ_V0`&$-aB~AXZ1#~>OVo39B(Hg7@bfb*vEB8mO0`YP=%u6;(ZJhQP*EkO32Y=qyT^uWJkncLSZaY}5z^}zlwbagMmLVZRWi+e%rS-f;lk%I%@nEO8xVn8%r9suRLUbBJMO5u<Lx0OdjT8-bVYRXoJ@9&AbUuHDmRBS8?&%o2&kx0Y6GWyL_jeZHrpS=D4m)m5(q@=~|IcaIKLw0{Lg4bC=o86?^4_bl@m*J>LssD=Q@`xswjQ;AP^-(rAnYr44~MnYtf5&EBS5lR(rP8@>2MT#&XVq_ssRp_8U58bk~ptFB`t>!3CW3P&Q!;MqIJR5osj6?e610k6B!BD*C%;ns;=}dNBW9kf7Poj5f1=%{j&pgFX(VBTFVch3`|eENwG^?fR;R{%7T`?=F<H&P$X<4M&HH-;FpQP@ZVUppipT_mF7TLfq_IVWuIsO`U>?IYHQ>E9hCRU0WOc+3>A6PE{$c8Ff6<tR<24x{J@S&st?1;npfi_>k4nHV$*<CY!F@!)N90)BB5?koCx6X7IyZsvnME{uXy0lQO@EdiB?D-4l~h)AXoWQjnn;jtjt{3ChB0e$g0{<4ZB?D;VyPekh7BSKos<YDNt?ylVS4#&zMLx+>yW;L%soMtURTW&Hi{2Z`!RzHLXVf^_G?FvQF~5Iiw3eFlv`Az@hdCsMK51BM55SNJ=o?<V<EZCyR*zBzOTtJI=K6x`WT`4i;*Fo^escrO4DCS~&vr$9NMSLdmfOzHWZZZd;f$q4GYxl`1EQsv$bSp;gKPRUq|_uJC5AHap^$PSeVrappAa@S_A78LX^}nxg&OrMWa&j%YO_+w2H^#$#0&2$qv-eX&EsfS{363VAygqL4*%CTXsv*v6wG*ElX(?tzVX^sx$KaaEggOy#*(ywW&r(B&6#Hff~T*t#_`5t4F+uAa7It8w;KoQ}82M;0q`KMLJCZ=7A4_Ws%w{{F+!XS%gP!`q7@$6pvw6SLOhJsUd|LQ5+>0F?${1f4`@Q$KTjKenxV^KP^6|E6mMyTCt&2DRgiR%X#Ce$J!EFGSTydx*Bi;1<oPSEEm`M$5lG${Vk36Y*PQlN)57kG6t9=+Tl9D|87wvZJK|%Dy|9Y=h#;WH6{7*-(*9!=me){*;bb3qm|VYN2#iW4V;+p2WixalcCt`k&@Stj2tbrEfcBhKI|_F|J`tB@WCoZ3dYoNsHCra`za4nK7=|IZ(YZcpMBTn}xp#aRTMh-$s#_G*!aem@5o_=McUMNb|Mr8d^ok1gm(_BXd`8Mjiya!p`=1(E=t?m7X~Tu<;#w)}$?io7JjZ<<0~U=OKhubs_)%@aXBJ(U#tQyu_RoBs`IC3J=ZTtpZWl5QN{{6nt-?o#p-J*aVFYAD^hs?@s_kMVwWLkRCua)+P&iX^Y}bY)Y2olg06=t5{BWJK`J}dJa&BJ<`0K1844x*^i?sCN(DKK-l28R7ev09Z=J<2v&zKi*o#-Q9VDMpKRLo(K*w-xF%c}SoGu#3JKuiZ;4;{`Kj|~A+)5>NjoM|17UOP=TL+@{)~1`Y#$u&kuJR*r}@Eh3(@K=SSzQL8iiABcVmEOR7|7Zi568;gGw?<G8AYkxn;wFNEB5$SzwjD7ryjxHynzohhldc%B2DgL95pyLFK-GMDeHL)h9WihV7u&b8$KiU=65f&}eEyp+%o~4DL>}$eWZqKpHuaen(R=k*iDWvJM_XSx5<{Nv3`I64H#VYAis}S&Og`W<bXGt)@20EW%2Acs2TelGW;H4okb3?O+F`nY;w%0>i`TMvKp4U(jmk*;&_l)O47?9bGq8Ic^c-Qm}yO(@_quhhZ>4xOBOv2rm2$qWeX8hfHE++i}-v-B=2<z9@M~5@;?xz`h|3;AlX%&!g_Xx>w;cfkKut?liKKm9y13VX?I%Dw!LADH`_F*9}-3?5G1BEC2$-)(&__hECrF^4p{noAkW;$H_w;1(x}vOZg6*-gi=TW3zverwCRSnzK|Pir#svLQ3uH3q;c2fO%vuuT~Z!@_QyW=#cq4^s_V9sQPI>S8<h|qx)F@-^!6SgI4ELWn)TrZ)R=Iay5?#AQABxmbsE_fN__8%(QE??F`ZIcGaDkFTy#Zug*3@w=7G{i;eBhSRCKqR)Rs3k*MX{h>J(cgPrJbHZTDsO0AUk$+KNq9~jK2@bTqIebG@*H8H!|$Of9dh1&+CJQ;*llne-Cu$Ph?W~j;aBP@-WxXDfDi+fOM1+*7Kr7%R+>4>^W7;tU7;fLVdpKn6t)seXF+5MDy3X30>>NOTm#%<Q5MshM;QD}hbw73G5>opAJFyc)1&`|^r?p)OoKxoKCZ+$5M#dsMk@l*Ao>`P@XV9Z3!ad%9Y4$}oU0?VS~fMQl-jz}CtKXHxsQdnEE&H?DbdDyg4+^-G8mko}FP!ml&xCQbeS<LKUp^{VI^>4)0V1Gel8wKWF?ptO`5_-qfT2G<&wc7*jaKg2kO!`=7vxgw@5M?>mSQikVd!6IiC|VDfR+8hxt|q#Ed~(Y+DQMWeUZ<R5OmSj<zJH*G@dkZ>%=yM0RJC}zC=$9Nh#cfa!vm4y19}1!*YPK>d#~&)WVcY2@D>&|C~%iAeae+@T(c=IjH>-ZG`%cdn7JLJ*`m?m=%EcMP0HSY1{}39ht#1bg6@3?FcT)jr1}h9r=3}y=it{4k&^Fs*YAlBtIsao7;*+-EPPF5JNCaInzBI*&Y4gg?i9*T^kCc}T(pP3Bn@y<_#q`#SoZ5BlwQGTtSDe$BR)nLePadIn4HB1`A`5IMSUoM&*<5U-3D|l84hMK!?GC=%gaG>h73QY^OK+pp8&GO_^h*>agwE3KVM=j<&LOeMx@n$G!N&*)8L*$t>HHYJqI<lKvl*v<#u*+0Rs1U1GI5#^QB)d#M}j4zyTlTyA(s2xgn$?K+<mchkiW-b0h+wE@>`5>pp!=$>JF#$mPAeU|md8{5J^YDHU^Fw9b_!sH2bTSq9iPLwRG3Y)f6i3W(JCPavlBEGIS>E(UZ8o&2QUa~hQ@&XLyI*}wLGPA9=7vC4qRDt`nwPUiyCiuXIL0+8ph?GeEW`yCyjPi%~Tj5DG69WhDjC~=`&<oH5ZP%fTE^u|tTO7D+#M7Mfl<p>XUDJGT>y|Ju(f%L&KZ={;LFSnTm$8x<C<Tgb(f56Bakt?HFpk82ju=&Dy@|~K`6OqEPP3?)SU=&pZ?FVkmPPjA7B;+#iu>+pHG=zl4${IR0xmdg%JZkJ^fFdr#vwF0jAJQodA0I@@rwAJd9z+ZCsRi))(8iK?dTD3Q&1lq&DMBTF{u9>{Uj%%<7jVVJn#%2tv_7KlJfOu1EV*>zj-!j7{xzal;wMeMn_q=%>@Zo-h~ZkKHir%iNBmbrhk=;Z)z@sS3S)|yh;MvJ{V!NcbemtlI(g)!5tRx<0R>M$TDS-Pbzbtr=xaa6cH(exq-EA!P@XaeX8kux7T7|};%3XyWBDA$CAr7nO4@@?WItu&z{iKwexJevmpBo0%nCfc`NiJyvu%l_lwsxT1eZj!pmU1}^s)4_q>4a?t2fsCAwo7Fp^kbLiJSr&yfcD?D`!+3B=1Q|+t01iIw&c;6JTbO@qN8UrCGp6Ag~r)&q<LYG+2$AcvJ=q>OG5YtKZGth~vLb#(B_1nZvfg&_E6jxGUVO2{wKW@=`gz09wa{PJ;#@BPZps=HC;Piz;G_)Gc>`dfZa5?1vn&im?bSCoac`ROo%o$Nz=Q4D*V^6>NkS!?mKTKKbqzqM-Uc{{Ta`E{czqhFr0=@IM>)2cSha^Vpt*Pr-Hncc!cX$EzOjlaGQrUT?k*Ti|D*aBe_0GK!WK)j=bTrbXSK(5{4@Uvz(H6%aLbO$k&JSA~YN`)}r^{~J+7IV(hEw&oxgv58!@{9Sl9E2G250OEmwOXNQ!?b&hB`Fry$Wt|~L?^CP{2E7qya}KOF!^*Dwr!Q%%fvLw3k8?K9_s~XSwefPB$3R&twxEtde3HFIa4u5nvBHV6#J><|vX6jdpj_iwd(!`~8W4g8bVR_qp<Qo0g4++X=~A%e@}CnxAT{gZC2)qf3%guB1qVYH<%r=7WginJ3cTqW(@+dg+t{KbdQDKc9?UH-Ms+WyCY?G9me>~a@UhV;0Dt10Q01PQddOg)l%hSMv1Bq>OaDhyY*x+!QJsG@q%8jK2&w>(GsKeU#P;HEFKP&%(~3|BK0M6eTmbGdn?dP#nQ5YsBzL;+&=IhrlzS3yV$e4G^dWXvOa;$`u&SAs_I@DIL>BQOim0N1Y;6@o8=`^;17w`+K>zc;{X!t%jG`>Ls#@@*Qjduy*S+L|BW+tnYCNyVLyLPQ&R);Q%<A&)S*W^D+GYQW`QTQqB5yh}JdQjE<>-aUTbAgcgGx54X8_rlm&HDxJnAh4a(0vN4Iu+7L~ysvCrW@;HJ72PzB4;TP~_Q}f`=|d803^)I)Rm2q;1>Uy!z%DN1D)5q*15M9)JMzMSFYwuCRZ-In;;*G3__eU(*#Mlu;w_SaYo>Gk62vw0-86X(PQ!yn*-)e_AG~!otd#)5mjOlRF-e!s-@skqcx&pPHXykea_!aq{q1(eQ#1g}SO(1{cp))_I$Z=aFKTGjtc{(*Wg#gJ+O-E%&6~%dZ5Jg*4wh+i4+;aTlpt@+?AEV7?3(F9v*KgACru(F7`fHE|)<C#4#RVCv!X76FTl*eVHX`R`NigEd&r=aC>w3vlfYYzm6Rew@T;Ad0uIA^bN#LJnJFsCpxk;;qh@oji)RRds{jR%4xGDVN(rMNOt@Xd5c}n3GoFQo!U>Io!DO*9481##bqf!4LN^XH2}0pl8(|ywIU#&mgl7*=O1gu`vGbn2xN?5m_{}WJgQ65g*c2Xv*xX$aeIp(pvUcX`%cEV4Uq3J3tO_0kh!n`hc67%^k3)8lQv-Qgf+6N5aJ<i-mZe6A3yTUO=lCEz#V<fr3REEr`oaSbEMVAK$CM&7$T_ex(|`st#co^;W48+<j!ZL?HTvHXF&T3fLu|o%BMhvPV4}@=;zGMn*U{I35>9m6TdA#czUX;N4J{OJ>yVd0t|O8)RBcv<AN~&4gdJtg1&P<S9+$jau#A<0b?VoO6KM9g!B$Y?rk!)vS0`i9>|v`wfOFt_mlLw=-Y)3(+>EX<rR+X0ygp8b-F*r+xs&#xRexXYlLNvjj}-=aVm?%~{w)WkKS5OaAcdhzW$~|IsPs-G$4hgP3d#&?FI=foH4ZG7m<8GydQu3>IONO+A!Rau8&B)fe6;hc5Adt9TZ{{7`GUApv628xecr0Z!rML@n>3Se1s*;J~pp!n|M*Ko6ef5Gb3jM-f7PtM>4sNiLyB`4{@hZnAXXB#tq?T;nPgGp{%%<W$E6ByI1Kw~62Mw|-F~?aW&n_peG%ZGH9woPF;_!y~2%Bsa3CK8j@EsUFvf{%W`GRXSh&6#FRd4!iV^EZZi+kS>9?54pGib(VXAW^#U|6uHtn7V#ql0Nt1ZmoD+y%?QrJm&ts2a`))fH>kp@fCO`tCpw8jzW1I&_G)0Lke9B&mwrRhV1epU7y||&^|ehAP=HCiCv=Al0cQcwVrHxm^d&UVJPAZl<lsw^rJuL_0)tU!7=$N1tJ_H_$L?82LFdSOB;OJ{x+J;^FN8+uXI_C4!7_0zF$^%!xYKiT_p;E<*Npp+yCFNZBw5K^n3{26zu1)mz;<}N$K0QMAstq9#)Nq&pzaj5yJ6v-#t?G&Zjgqc!E(>0yckG_WP6ag{SPM>0n8EqBfdsW{2Y1e%!veqm^`iUZ6_gTHC&xr!1du1yA>~xa0E+i4lucu^q*b|gb3+BH%4m@9vQlq$r;Fpsk)L23XP0JSPBs<NTnI+fKoi-XK>W;1!rB{x3@u&UYnG$##EgNRX|g68nblEtj71UCZLffOW?zA*d9bCX7gmPkBex_3wdT(28<fGiZxxz9Td7=5^shJn&iZ_bd_j{c0;<qj`^DXU`xlE-wOl_*Mwm7&oa})^f&FoJDOV{@q($X6EEe34oO#YZ&GdFY2~7iS#H`bFrBy~T~h=oQ~_?`fq&=@v~1vgb<=^KO&gHbAu1|**;4>%f1q_>;owRbVX-p;>Q~=UWtp_>M@I0EL5Ke*#+|&2BRgcW-+*Sp4HTdmca-$|4({i1F}P(Nwr`uqUqrgM+90XoCHr>*MG`Hn5w8xmrJvaDhi$}^e{@>Qi>&t^g-;sn0azm3H7q)zONz3lD_9ZQYB%?Hb0W4|Lm@VJT2a!ZubHVl);`E^ReAt5<X9bWFb&>l%ZAy_-RpLt<Idn!b^Zd<ehC$0ut(GA8{ypjg`|kZwa06((&$czwIF!Leg@-(#$88cd7>Rfela5?W=mnxsI5^9(#3ITPz0v;b{JFq2OsyUu6(G#53uiwc%b<Cp+jAmR9t}ePTNs6&JG+qchauVvPvWt?v^F%ki2zQhP_)uw9#QhxPe@R7XnqWo2W~}a3h)$UY4zE!l>A8Pm2_lhzIYs)mc7P&k$K6gzRL!+!(($M#8-LuA4;d4ltB0Ehg&pXKI5UYnjbMnpBsh2|uPo4Z}s_#>kT);I$UVE!axbWhe_+Gs@`^W&#N3ltPxz(|^$X2>v461?1#JiZgOzn_1T5g#heyPhSDkc~>u)!V4wCy_^iZ#85aO7%zWnm!~&7e<XD;ia|l!&#KnhR}cOTWIU9$P=5<3TU$QgGY9{s5+&|fm2m_2a3(ur9z{=JvrU!OsPSI6&l8PVi_5Tmln)a=q_jnn`CFR?0!{N(vwNq`8$W@yt&a9MNy)+6=dW-nnp#@@<<5^#GS#QPv{w;{Z%<iw5O@Z5j?7qPgX0B^ER*cu>|;n|TfpI&M3ubPdTuf)ulhEh0rV-+tTefCkz{TB?2Q6(A`l5<6hoqK_GCp*iD>MCr)0VjjxfcxbSeczw99>Sh^oQVY?9yXuxIe$2@f3SLe5u-vo$IE#|wc8>$Mh%h5F<TU$Cq(B+;nR2-Jqf>R#Cdb6)Wz%lK^AWYy$Ulfzt-q}B*y4_{!lD_$G(J2mNCxhVT2k<E3kn+>KmKEW-0XwngZA%*$@Ip+cU%~iO2RQHFa?c30d1mX%Eol9%TG%7Qb)=CrE&@(~p#;xZt42OK~fEv$@dl(>wZTGN69x&WEmj|L2PfEP3ZRJ`6=(orw5UO=8)iRtEL>duT4n9YQ=AT!7YlL*bvb=zgvG(0IY>NXfw>+@312q;8ul~3W{caSpCs&;HxX4kw0{4s&+fiO8Fin;)lW~DVre+OvSZ5QsdA(dJb>_Z51*b`ACmn5xgnPEK<0TOm-E*#7RmX54o=w*^=y)ClbWz>rTbSED`XB6Kn$udz5Q@$O?ph6U4>4Q6$~L`1l^u@@{#9ZB3f#)OjtT(Ztl54<_7{b)jL%FEss|RapG+?H1EYnhQ%xQeoNbU=hk6*cR$o>|h8O_MfeCriy-4JOGlMxyORHqMxg69-tQB?dPE;o|Kj(cKs)O`F4r`HYdanSec4tdw(!)1ZX`+G8CO0>?1i-)enEh|7tI2Cqh<S!}Z#00*<OU(BJJ2vlVs5E+eTjdKS#)eB*g~`6dYWQlNkus2l&y_S1_g(+BmNz;j09<lZ1Jd3gbt3ciSH&spzP&sw{?;SiQPesn4qUa{<8H)5T;Y!jYx|JHCj&+9bQRJR{(ltAJ7S9`m`#!x?87{oWSlC_**uqTv#FT&<{!}`jsqh9$WOxN^~Siq+YqdL}imCd|6)q^1mv4(TU1nx?@QveUs>InfNeC){^Pw`m@ywbb`@B%?i#7g(Zya&orRXm_uUV)&-=S>&dQ+>7tTsv7ZXYX6Z6nb_bLYS?Y0QOb_O%d4ERxd;y5!nP2fh{<sUL3Qrkqh7UxFYfVwItixss%2NVV0?bG_SfJMr0Cy_`JP*ZS$8!ssa}Wf$*w5yb|E#$bc9Zl%g$^b`3sse{IRQM>we>9Ps6R*F(?;{U`q(<gR3j##1#$+^p4PwkrftD~NjLveW?K$&n6QDZ9&X)43`NCtw{Hg=<RO<S-=D$PM5`Vn`Vw=Q+e8=U-5)3UmVH1N{RQ!2`@OJZRVn>2M6yd>oM?;hox0}EHL2TXeYVY@+!wP5so_N#Y#X#}&`hK*;tq2W23=U)-5u)6FWx4l7yC|)nvjPrs^+h5`?np#eY=6c$41#Ji?{&s)w0|D#eq{bYE*$_u3)#;Y(nJ1J@+Wm!Vr(N0SKf#mvmX2-z4#-dLxk;PgrTh0n`lfio;2CV0o8LfON@eanw4Bne_TkNJwo7UypW*8+*POy|!|goWu`xMcWE0RCLh;P#k{v43IU0>|JpyrscQ+#(7r^vNVd@&R6i;xWkWq>`3xcX4wyF_!K`q{~5Jnc{7JY`^1p~60NPXCq<vspn<K;`>Eo>$c!0ts1H1pink?9Mluuru}7Y;LOb#kyfOFS<)iGUO-mn^1;T|!2T*l&(EzmsC*hKHvi+)5gWQZ3Fy_N)l4kwkMbHD#qy@d-dqnN=McBjRm~-#$lI%yFFHxJXrkC>&!Ms)E#mf}k5Q2(^v&|$Bh%dvnej?-aENpyDezWm}bBUcET5KEv1u9PszogVn)sg9n7&h#FGRfw2^sw(IVMmxR-W4OaarD8=Pbq&H2u4b*%Zs}KH$dCS77J~hured*_9HhiRu)s%?ZzePcA}>r_>_%vT|WhRR4{o%4J&y%0DASZ62dk0ws*-xih}WI&|~GSS#A=7qJ3f?j5hLfs23?RNm_4RNuxSkcmxf>zPS1zQ|#lc8J;@P|CR5DUB)vUEx(H2|1(dl1LH|T6{T>jzQa(nI5AGh5vCW1Pqti#P1bKtz5If_e^h#}T-q{*VY|w50T*mEmHRX08Oh|B<?@1q_&8F(MHx&7cU71R4jkNd0W17jr{_=LhI8piQ>eIH5SseW^!cW{;2PYcD2`=RBx_SLGg&UPGONpB7_;%5;y0(+&s4QFjMyao_pFAn$weuO+E(gDk|utHg(QpId_DR3y-^db4)H##v5vJUl?@4pi{RHVE2AGL+zG1a12M7VUwlj4p-CRC5u0@g?dox-Ub=hCD9OjPHF3jZ*?@}^-7o1<k=TjYoWXYfy21EP%o6aC`CwaZo6xY-E18*d<`%k`9PdzzqGgP1kTY6}#84`|gOXd+?^B0xOIJShk;iM{-)m_6v+W0azY*y%9EGnGzhif|ytSbPCso{8TdKorVZ(32PO?+kQj{|f3OL0RCGwE%dTd-y`Ahr_=c<*Hhh9?X_AnOrwy7-p9o{ZD#b%cXF<@;38?zd@#8DRU^+fkr!IhE|brDnIQhp{OoAlPSifvkipm*+zYu-wR(>+fo%ZI;Hi7mBB7TdY?#oJe?li-97&ulr2nn>Et31;!z^{t3SR=h}bOSjqZVf{%#=w*TEods(f$RIt^bbRgr3U8q`qvDJwI{at}GO(8$w!lH&v;*qY^gBB|7G8OZnm!l7Jcf!G^^>hD#tf~5?S-`wM+Bjx9(gkOArwKSr<4>C?jD&?P!cVlz*C%n+c!pW!cSZ_7wOT%?>~8m`C|}04m%3*mcHWNpmjE?=GoBe0*pARpZ0Y{7p6l@fW20z3I20e8{tjhoz;yahlmi3WInt==IZRkX5J`r%usOpTG*~IIrrn7pG0!usb3(k8Gg|)o*UBYEelPZ4W2VHGWmi85)!j&PAH%^Ha}k@(~yy5@c)ZOakfg)9owxB7Rz%+q;4>OSYb*tR!IUD)Z#A4MC7ZkX9Vwd?2Eb=mDZ}qK&eIm1ZNwtS+BvfokG9I;r86DAWPhHrn)XO@-6`JLaHJ^ZN$SjDpVoAwdCjwnf+Br#nujnJC>E@oZ7vKNftcWUE7O0lC2-_Kd9UKeJngPS{|Ztch~|7%M-4l-im8aaEIwxHH4VNEuz?Y`!MS;8tZJ>gecAtzS*%cFZ`)t-Ob$yK|<#f>P9OLND4t_z-Rq)2MT2D$NPH;;NVM_;9_OT`o;05Aq%at2X%&6ly*+*Hp#kRs7o2ft~K^unL_2?L(c}k-f<f8N(F*g;3Ki&`mcpOWtoizj;d;wKbRjhVOx+GbxD62ty|NLOWRBr?>fb$ff%PWFMzLDK4xxP?lif?zvOr+StGE|kcopJ`W8k*yE6@$AVdl3vO2FhK!&B~2BJkX$g)ZEsbL+2k~gH|K2C)Ks5nVHXSy@$uH>GxVnMF4JRa8>yDaM!BRD&cs22d}aW@3n%ED78xD|l8(=KpWhUs79Ky#*lBnfQdC|+|;ij?}emErtU>qcXUI>kRL(S<!lWa_vCQKv5FA9DOya0!sn0?^RkQosu}wC)LdMCiUZ@;~4MF8}~G`@iAMn7}+R>5;?tx(}bhRes(TWUml57G;0E6FmE)NB=fixR1y;buKh45#%nB`2IiZHDb2BTNGL+STE)>hYc#j<~(HAG%Nm5QH#*+xO@hye=iA7I~=AI&g-8)kPLK^E4=$xL2d-O5L1!=e(Jgj8%iI5e{(89(&E($;(blzjH!h%B}x++1~-yT-d^dfUx-20MqBEy18h%<ObM`7FU3++VD2}wpthS1>c2-P$g7KbseT6Z$r!ja!vin`XizvPC1lq*MndKfb2QqrFN2O<EL^oImYjJ_!k${Y2S>7oBvLG<L?v4C5Od7E#Kl*_l?0_q4l9dD=DX+r&lC87DA<ngVr)K%GvV#msDLLt>__Sd6#kF9R$F9~yF7|)sn|g#Y7!`o650Dv(NC24>Qlw;o)}vwui)HZMevzE#28&0qegsCgfyW?4Lws&9-zF8>R3u(E+*J}r3=I7Podt&wH}*YS?UF_IS@7M0>T^!D6;*Ze8`a;AloZl7`#H|9B5viBmpcTqm4SmQIXhRc40SbclVH3Lp4EP8iYS8qmMhCVm#02>j6WN=SUwv65*>2Ir_YXFiHUiTyYOr@GExDtujh=l<)}o`CgK(!hsLz)e9*?gJ$I$?+aSPy}+iPUh(np`K?=ffTI-)7o_Uk)r~vo2#zk6ArNi>@f%n5d`$`>8WUh8^CLlx7$L$8pXPMzYJ>`?)Wa5FJ;r(T-oJAv7yX1U_$;@7O{$;BlL8t5ZE{Az?nVAGxTjCOJk{G@duu!vkPOO6cqS0hS-4<Yz;`BCI43;h9FH%nzavL+&*4N0VBjv1%2rloYE-_I7^15ANzecQ`fx`!G7%nkgSj=x0}QV1EOzz<IfBMYW02O5L`u{OML!qJ{30Od04b&&`@@!O5OD+#Od@?bc#N{P_|b-bI%GD4X=|-00|@JJ|NBc7j<yq;geOuKZoqx%qxAI+({|%5)pLs2qb7HITY=#*k|6XV90ocvO#XuZ(gN#N8|KCoMyBU*{w@@;Xd1%27@qd=T-7rVKi;G6{IZ_^i3Uj)|Ca$a)qQ&`=ru7*0bxH&)VCq&^xGTyf(P9IBAmPstnQ^X<Iiv57jZ)uht=~({S!HnuJBfr?FraTp1CE(m__)t@vtDv)Iie=m)0#kkYddwdHETLzeA3@`;0+)lcd7d^+tGtd8LVmG#KrwbNHhS=Ym_G7RS>!IEYg~jM)G58W+X$0~B4s#KU2BuO&ee&YU2IYy~Z&ShO<N9+t~6sj{QcyrFXQ#!Xl*7}|JvAycX1{YE;*m!~J-5t!`MIa<(!n^wnyic`0Y(E(V&{Bw@N$tvE8Jh@3oJ&<p~fE~zj`VKtLBqgKZ4qiG8==6){=a~s#YUv<obq5H*k>J5mz*lhIQ)heC@~MIew;&>`&iWFIdVpwbmi<N!^rp5EG$G$gUIWT1|0z&m;R7a()Sp-&TDbblF6IV=Ot}S-Gw7KJDE4YSkGy!ZGVl4#<cjn~{g(k=Ch?(6i`oD~J2%EdCO{`i@Jny3*y(f7BTwfd+tt3mA>BtVmex=%VlShbM7m~1<sW_yEu{-h)>_kIaPig8tlzp1(^cVm?5f~Q(^+=3-ThH9Az^bfv}^+h{gJ$A6q{0Nkl>4m@z~sm?FKqCAxe2FhEf_v>yBb`4j?s+Lfb<Nt8Gj89qgIE4p$Brdj8*nHvj0Gh^N{&a?a**8m^Rw`Z36yRn7!Y#opVv>2fJ%doiB#5M!xfvd}(=^y5pBHj0Yjssk8};-{8at0QzTBN%m=M-Hqj3kn3bBy{Mpd*bmS5DhbV0B@X5D7tL^BEiT4gV$kio?+^-kLUh1aS(YDhT~Nhs9}D{Bg+%7j8IDDoO8}q-!o#f6v~_$M273_q86YG1_F(XEOzHDrx!}yT@S;F{iFg2&cSKQ>Fz7iMT75lkkG{p;W=nnbtJM#MhpuW8*{SM{j}61n$)J^*la;+Dp_9IROSyR-x~c@q{UJx;nTusWgSRKEBDAgZpvl+jR2b=GCBq>%&r&DcZV`T;)$Tbg-?J3>GC+b>fe|8^JEw+s8h1Ymu0kh6(GqR_e<91{lw9ODtYExClGZ8c!PQ!aX3qC^#2ejo+|4Upd!BDocH*SzkjDe8*enrn|_c**>5jqyp4~&l#`T|5C%IQruh)ZB|T}!?0%Dy1xES;@>GXNDe$+>Hsl+xl&m7}%_DK@1JN}|nXNcAfXpmmVwJ+cuqyxA$$WK3uTMt+Z$WLVC&SeN6iLWIKzy3y{twVV<9H;Wk@@+IaES1jMVR%$%}w{HT|6n2k55~MaB4=MqQ=&irx-+J<!1mKCUTH3Vz+&`)CX70ov|vGlZ71H`({8#kS8O6i7oP`st{3jNiAxML=L<WXaATvs1L>=fz`TUyrpk<UKhUO{Npf!odl?ddJr+-&rQy6=VRvhtzZQ9?|H<TT5Dxx-K{cCO6M~*@mRh#a1X0t35}6i$Y|b%gC3=-j@w*WuYy(ZF(;|8N0b1j>hP}|?s8AP0^ue<;lk9N2_+sQz;vYL3NV6yU7g{bsMpQpvYH0m^^ubpiL|RxW%0e3!4tF|5~(S?AjGKFEVf28{OEjTo2b+zMgxnjQ{eRReF4JL6fHETIA{JUq0mpl5u&$rzzm$5$)?DXbgsNoqUdnv5MT50`)6@X^B$qk3{OWCQh-Xfsq}#a5(ptEr}=*-^xDH`OIg?;@fw(KFiy+y4(6SGALfo)W&G>3B_Ka{5Zz$f<_-?kMEwJW@=8@KNduxC=Ng69Vht-;4RbX~w$D?K5dffSdhVE5>+wf-e@w$<%j@v%H(i0vga&d^_HX-&kI^j7TYDFp!EvK6e3>;_%2_pjHr;4@*uSzZSn9lYcLVuH?EkpplBQ(|1FD&ip$Vhhsx5qbE<aS(EoTq4ia+kR-e`Zw13CJMt35T&N+mwRAyP*rEZ}+1Yd~6xEAq%mMYhJ5#%(@Auruf?T|}?j&{;+rJqomF@d<4zHgeuRo%1NSf>!`+#yrVAFAC)`>>(3Pwqc-J*y{F9Yt-n8&F@L{X<Mo#H{t8MAuo5cj|)MpWIB4nHmMc0&}=nr;}c-Hp#B;aoeW28@lJnfdS&ViSILfXX(jS0i$6T*l^yQ~(MQl*5)WIGA>AiP;m8fk_ZS6=NR>Ryr=w-$0^!UxCKX=A8|My(fRt;$^Lg&scs!(hT+oE~AU%mY8;FO*Xx^e1lDR;G^PX<!!B-D>1ETL)zjv4j7ZT+-9ZR2(0piC0GkC2bvIy*H8Dqv8>sbmE5siBaC*r%VPjl%`Q>n0ieBKey`Q;Hf3GRp%Ac%*xjkP>zt3AmZqCb^>6kT--v9M-doFZbvdl%uCKFAu_+^)e3X-GW@@Kyjpsg-eQFpfYqi$G+MWJQX5SuotAS#LvxQe3@P<<JMJg=t8tXz&BdGq-hK`@Jj9$Sw$FEIv=@LC7tYjL<<|V04}A<GHbl;U#5%)Yw>6!O=|tyXerf6kV2_1XvY6m81kn&&a9@Il;}4&e>!Ri3{HM?ElRmutt*r9o2}1#<M+WO2~xK#c2dg2Cp4y9T7grha7aZ;5>%h<}uV}=)1%iPPy|N!<qsgF?v@;o!cT3gaPk@+MPAfq&I)>u2W9{hwqWwB}0{sV;~|j%ZG)FOha2i`S5&!7(|7KR1C7)Vx$t49>JJvv#1r)&2{yR2=k7Ycm9qvO;q@<Y!DHA8YA^!B<a#plC&2(wp>nk_F70k?bDwxe}fp&(vB_U#A$YB1|Eqejuztx3$V<h%9*--*dul!5sbGrZ4!n1WiUULzl<>%0_Dy~-C91k+*LN~S{-8g3ObURl$)h)RsaWJ7m`Ypks)I8dp#H^wO3UhJ$~tW%v319w@tgaaenF}4UR!V_-1_z`-3u!qkq4XB&PDKO&zw0!WW=QZ}=HZ?kpv)j!L71j4n}hR>Gp4aBTHpKM1?|GmEd=WN9=}WPnscWp21yCI=Lh=w!$*$DJpL36kMPs}_gi9HOeqhF~`<bxRh=sE?*y{coGGv}U=BeI7=n=8-C*B@jiNAw?VnnsWi7YR<Wys6*iQyco3#A)H)56~Q>Yn;Mp%Yz6r#a^j<U^Tg_6<|!j#l8M7bm}5j9Jc6Kc5ri%B<DSV<FG1zC;F%5_5zD^baHeuQ9o_K)Z3<fI0zRju-9e|V(P&~*2OBx6GL9dbPU`S7fW>e;IhgFMFtob2Pty_A=s~C43P@GVV>TtCOrhKz!(M(~MjMxw1tYIIA@4`Q>V^P7@Se&rApu`?I-$Q6vpJk+U8D>AvXG_hKD5Yh-5!{>Zh=Pu(SqKR&Qm0Ve|d--Vr8+)tZBq7&~tcL%5uI|yzRHBg0P^5;dt-?;Su_lksJsf(;;hH>N+WY;_;TewP83a?t_`{qAK`>2M@b=-a~TG-vBnPw0Ab*Q~g-<zh1NY;HYDK`l-A!l<!WQDZ<fl2v~rL`0rF954GS&^Tn`!J4Sl?1GJ|8NxYNtco!7fj06)|nvyjeUy)}25V;$GkftF)1zC<6G)B#t`;04yNu(;AJL_(ESPQ9`N!~&_#-KYSj@BRmOE{&rd8|M(Q9-4^bC~Q#8t})l<HMj{3|4#$gUAw#x~oT}0g~pIkO*{KE(ekI>|63im;vL)<_dW=1+&ihJ_OZ*f);nX6iWKbBU3QE2A)e@Xy60Uh=Tji^H0zw>Ev4b$gyG-bjJHp(if48PxGV&5DQEZ3P>hBg9I3qOKXd5e-PE+wE+w_J8CW<i14t4d7Vu|WrMLPZ^~O6*K=bDHlKZn-kR-=*B@Y$gI=DNGs9cb<_2LTs>Krk&%KrEazgi9>^Gq@+S+z`v(eXFAp88iZb(gyjf)nO)8@?|9)}rc1A!mjlq#hN(c7>w2v~1$WD!$vd7eW)B{yu4RRJzBcVnvN^ga+~PAPab?DoxoC%crBWUMV#O0Q4b(93lmf85!I<l6JtPxDB(fXjw$)^Qr9j(8bbq(;~t@{ei)kbc?%_iH3CCQlZ9&t3({Ne<Gsv7`ah5`*S}4rY-b=~^%PazdD#A=@{sx0dp&!<hcpnt;|5?2ems2YHNgvDH|a&SFHX4BTM9hL5MbNDaPfHgwi+<4no27eouC$e*5aKf))9V1(!avV+Ldv_~1VFk)vZHQL%iTKO!^`61*!R4G@Wek7ImZWnXL!CQ{*eyYX=5J{vLtlUWElU+zDKP)7K1{`_O-?AqY83rWl$4FHmz_)1$0z=f7zpmip%%F8(55pAz3SwQ-YxO^W(X4mT90nc_s6oYTmEdVb1j*ys7#Jj!<gq&P?HMU}7xeW;0>AR^5@w{;GQ*~PG?M=PRZx-Fl7X#&70l;*7aYZ`fHo#|HjwD0J$x<5Rp)rXIq3bbzogJ~*3I+eSo{-#RV#nweP~bmNL_OwRF9x0T2<fPO33U2Q7g_3Gyv7RaO&}$`3j>w4hW17iI)aXBZJlC!fqu*(&(TS2tdT!5qzl*8V&hGJJ<*}4bu?D_ESCJ2zd0}09Yzx!sONQjhLxe{7Shj*p2N@;RRE?>35^<50ATn`Lf$l-@#&`5PeZgytuYtkxANZg<#%bqt<W<q<ueI$5V=_LF%}Ds{hK!g5Zjb6Ahpj_v~54U;|IY%NBCEdus@oNF3RS1Qsylg1&@HIbLEY4tra#29}eU9$Y2(=>U<}%3Jn8DWZuPs9yX9Km5CWS62L4${ID{VPwkSQj=T69azr#Bre1yT9f+@{W@;m6A=_fFTWrdSl9>xT%k<<`@`^t(uSeL{vphKsgQ;{x66l!i)V$=`b-UBHsf<}q!^1*ap(qQt%IDcY&3KKRz#P7_6-{CDJ?OHKtC;g@f|slRcA|_SpK+V1QQUbV?~+MD3SuSZL)(LQgDOld-)3vrMWMHcHVES0Nt0kpg={d50_f)PfGb?&t+In)bnUY0e*FTv8E%9Ml~rg$8vA8O{by*<v>UBBj7Jbde1sLNi%rR5h?z2=*UO~7T3kblsFg#K1aMAm&@2a&gG?ql_E<hm^T?E%f-b|1gaYq4@<NdT;bt8CN7Ii%w>j)iFEN_Y<rtM=X70LU?Mkz^PhoqF=2wU=^#fxbsA3Ou{QEVK8hvUrt4ndauhacy6X5v<1vG_)Wj|KUvemqc+5ioqxe&t54EB|bt@+EalG4C>SB>uh^m}mB885QKYEQHHw%l#^Owx}ad)DPtmz6%)KuG7O>b|U|1BvXXEhr53uoePYkDKfYsGcIrq=7#F!-c62=ST?hK#Pd0kE+Z=$Cne^>9t@1zEy6*JTR{n2L5xe5xl~p)rUm)LFG*Qghd#AQS?lin$n9c;V8Qr$5e~Km6UeOwrG|J58TFT7>59vU*YzolMJ8h$=%sq7Iw**5xYV!M?<<kS<O%le0}reIocugop;F#$6GNN9(%uDzfkMzsc=pob*(3Y#1d|V8RZ5doe=jQfWK`ODP(foJ9K|-3t+hNS13-vE-lb2wIN-eTi#5b(*ek^X(<C$Q;DUr!mGR=Ljq`lR7~|4SUUw4z)g6uJj9jT%lr4$(JRCSW{0g$7!}pshkyEBT__-q!Sym-@0rPO_;AIDx{(W;+D#6e$Ge~vQm>N-j@MG-sFjITX1E=&FHz71SNvNvMUfo-~!;F)juxPH!SW_yyDvdW#STPD&gQMO@h)QYvy>hxd@JqMOS!|i_JXA`(-D&w4?<7XE3N4#Aw>mis~5Pp6G&EzU?SH)j%069ipDIH=0J2S0yK>OhRhI{{E;qVV(SMU_SULY(W|BQPyLyY5ZO~&+nXy$JAtIOt*ZvvtbtFh)Z#m05TI4M}LnYJZUk+^zERui|Y)|OoPN#s11l~eg=05t_(789U#DUGel6DWxao-L7FCYFKl2C>27`bgY0TWdBAuKl(dI*U&LixK%HI&U{i|ZOEyZYmB$mDwgdcN)6U#AI7QGX0yndSv8pw!lJ>kvJI;QY;id2Y0i#*WHRi^6>Fi9&h<yze*EXRE?CpR8A7@+E3@eRY4k<x;QJpHUhIGI{2qcCc4Z?v+Ptp62rQ*-Lzc11%{mSEMrwD2;61Wlw&^%wa3hmkCZA*WPpw9a*BTArabK%ylET(FRjntvy5Ueq0K5!w<@VU0R-)v)IdGeSCkk!vCjDeJ_xaS||UM9B#4t7#X`jXh3VFn-!`AWvNZ4MfsHZUs7KS|8@UbA)Y*b`#K+s=Z?zr%(odziUC3MWL64*}W+hnVfK(pE1G`}5y<MGzmqn&`;@j@o>?1Ay~?!gxbw8wT`<xYlj4pV<ZQ?LOrTF#PhAV|$_;bqk2-G(y%@ZN`v?{xfY_@Mj?b(DbKinI`>X1j@E$??+7`Fc{0=z;vI*S2XO^Fopf7kPA1BVUt1@XXVZlY?`$b3ui}6-&N6|gHbq-rt%<EG+Atg1>QzlwI9+(4X(AfX+r1Om_ogsG@e5=59eZelD8(-ks*R8mfr9Zm%QqFPlAoNIEZj^VZaUNr8|C`#5o7!>`*K^fkB4D!X@F%EOG+@srnflk9rciDTaZ>2;Q1b!O@c;qg-VenHT~ePNSwbABidDi8usD%59hcW$Okx=>2LW>wE`AZAC+iezcmTEUK6^5*rlgj5s<%+d`FBw>n^^-|r|^a~ypA2qR_iUycZp0|iZgssvga@HmUy@o(1M%yq2|Ie@{We<S1!+@Jo#wW@z#w6}njswIK8qk1Yd!tebT;aPw+(k%=TI_ZuINagz1OSSvH)tgjWUbRr8U8J`F>}j=(d#2>MXs@A+ejFd89*0=5B#Gu5-ICu_060=t#$}s^frsNX)-QluJiZ`q_{dQ+;PH#j9}03P0CcsH`%w4!<KH*i!xo^-mch{oAXcVtc(7^<q8cmq&n@vKVSu>8R{AgsEI1o#oyKDwfi>)gk2@(h$PSMJAw=fr!m!Dctvx+>FkOS5pr#X-NvLgoi*)h^zrsY#xIu7;k_i6g_3H*l7-SQBOb=KmqZZ)8+Xvw(gTQIui9<iFRRjZK4&lB!I=dwqn)6!Zq7dr?cxa1BY{|3|w(?_zl9Ki-!f+TZtut`5Y~OH*$+etGX2uygX&YHhNZgj6?;88aSQo2FSMenFVLTY7-j`W1hezdSYYngCJ~cjULkD{(i6(xd*{vWZdO^KtWk;H-jq#N_wG@krW|0uxbns7TE7u|lm%G=(m2_Ih>wV<p*X@MSllay0B5dwLX2f#U(X#7LYmiOX`8gvE%w~q9C|slV21Z%}<v{9ku*IYi1(qZLR{L7mN20plw0^mla#oH{v2P5Ay0N|xYIX$ZP7q+M`mG#|OL-*Lsv;6rT;BOHtuV7HB;tcrEYcVWs@)d*6!V4;vSkO=Kg2?OY_$6WtH<eWPF(wo9~wBYhU!&vsEsHxFR`6Jqyc13L11!F65*mTWJqvpBDhD-pTMWE`OK8;zs4{i<;mg4)4_vCi=kD+l6EiYDiYVQ6BoPG)A4VEuO(ClF4v>60GDpsQdBRa;|iQwpinqkc0Cst#_uRO4R5L9<S&>dGLk33M|JtVMh0}ZU_GVz_I!qkj`?s$vbv;KNcm>YmqA-kCezX_CX`_A01x|@NGFeZdXWbs+X8nYw!JJ4bdE?O$wy<y%mdXdAjYO6m+sS=y=D!<CWWl~*sQI<s}lY(32X0`IE!zgv#Uw?<>8jySma4dT<8am{VUutppt+Wo}iTwx-FmtMbyqp7fzS%JOm;Z+Kwl|n^-AB!Ekg%pukbz3ik$$&vk*l{SR%(@w-F+8G#-jsG8n2#=*nj&i<q1#5WGI^qLpr#Uxi{i6H6q5Kz(Z67bp;cIIpMUhxs|-<$l?bZiDnJ=Jl>B|BNKp0hLq20lyxB`}kd#bb^{YsH1_wG2P&hSecLg5<cCh%`Mw^ovTj5n9&&skQK4o?*!2M?`GR#=Dv(?#n<N?boPJ7nFq1Ug?=Q6|IFHLPv4B6W&VpD@22P3%GqZWAUr4B%6F0pFA1bUjC4MTb;-))ktew;1ORMw=4=v6RTAgzA-*4+9lig<atMA1Qx!2kvxhwNpY5E;l&4`Wnc2*39R`Q<<XzafL!x;1K?>6j!qanLu5~aJUt&9>OBe4e+oRV+%F?2kM&x>I+MB0WPe9w@*fbwCpr@S>&;ibt^2(Gpm09$tH$}Df1D2v5^WOD>5}K_`gs3s@8jWy#^QXkPeqf^VkTagG0(pA^VDz!u)*Pk=xk7_4MV<;Ep_b#OEzrbg_hxHYiYsb6iI;Jk2c3w%syPK#e@{YDhZS{I>)P^Ekn=h-}hR9kiOqvdhwcdp(Gou3dc*c=PrY_ejki?hlNtn3^QCQ1dHFuSG<6B43A#eKJ%JFSwm^PdplSgTvf^_Egx9@2MFW<PcojsdMlZ0f&)q!uOS)5A~+xH5ql?h7<_G17`so~5z;dqu-*SkBytlXdf<;|`bOFN<R&*MB!Z>RK?wE?%dH+XRs-RAot4enVgQ+Z2||?l_#JydWkE`R-(8i}S;Tl}3}Qjz)lE6`26sPC1h^9Om|abIwlw#UgGB+TxDz&iCs!T1VUo};w3<UG_x%(uDKs#R5ZKEu%)P;I0J|~bd2Wvv_DsW4J8A3JeHY1^Tf9AiQBNGnKBu1_P6dVzfi*y9K0v#dFG-`Y1=^F}b~c3%O75HD39gyU90T(Jk=l)?P_Rb?XMWRZ<`l4#ddY&>&*tj-u71KSxWL)0juY2f5p1cf1C95voBM5t5*Xe=_$67n-~lL-3Z3c5oAxFSPaNa~hU=!Jq!%YQ6gaA%<4XbQIk|&;MDyWxFrhdMA3`+W6v^X<TljE(h=(u=$9Wos5BlT}kv&&PrBJMG4i(a{735uHT+hapWkYH=IZE|GwHu%nvp0TLS}%nJdK(YsM{J8`{QEPfh8NXWIx{3dMwJMnqwP>^SY2!2&R9YWidvPRh;TzpsexEBWlVq2{<sQ>K-?Wy?vFTug~6-C!%-x`-YP7?EL;~$u%uOtUQr@}zB2KWWlyLh!AjF7xxjJoo2{!{Ho<W?O82|o9so3Abuzj7An14#(uI@tjmedctWE=H1i}Ab&`M7?_<F7?J*83hsb*2D5=pt(hz$Sf3dZAfx|k-l?@Lr5h5=M_M2a0zI#S_8Udiq2oa0Vd8Dwq;IYUyo8cAHns2MDOJprc_W0NqwD9Nrh+?Se)Y(7ADt;yt;B7&P#fJP0g0I~}Lhr2{@)$2)e>s8QT)4^AvlqWo$7&7405zo!8+2ojD_9+*P8g`)uF4d1Pza8~kuTIn;3%DiR&q&`X_xp#s538yY#zO_}`jD?cY0JpuE9tvXTy{c%W2i{<+#c8zMJdOAPN0)N->w*g8fw%yuugOmEB%0OI?0iT9C-uH$TMs%1`UMW%K_^Yrv6$(c+pRd2k}#Q7&<=$xrqTZ&P!#W8uFqWM2rn@$U$U(93j#DpA7%q-38@pE*T=>`!Dr)Tc#d_;0!6|Qzyu%M^<VFVOjJXVVW^?goLNva1gq_B?<++iUA`chE)@PE1ro>u}Qq@9q&|=;&s)1U_ViUTxn)AXyw7W#!X>eh!+|1foIBX6zfb^5uqqNcmaw)$P6<8)8_OpZ9)IPdfT;76a~gEYR5!-K`NMbBL^`eGIA&?ro>I8lrkyZ4Fb3j|NpQ4LkYkDy8yQUw_1uFd&^lDy!aKqY%8~J#kD13k@d-!wz7j>S3!b_Hrp?RS_s_yy1UgV5kjL<rjpGVTWoFRsYEJ;N^Dmr2h_c7-@3bZtuOj{OtEJ=rA?FwEpCCb&k79{sWMdv36%+hL#wxaa!j$2WNAoreNzlyT0Nxwv0c#X1+90ry{SBisey?((~O{mG>3Gw;7h6f0CDYt#bS^u;~=KJGJaBUhQT37^9SQLIZ3HGe_lDd{>UyFBy4+2LJ!6PJ<CxXx&Hrump8}2FX)*14HayzhaZR5Gwg}n6z6H}ogsCbkeZpERO5~0DxOqmoC<xhf&v2r&gqMo<dfp&bGcG0`xx6wrxEDVdfVv-Q_$(n4O5XMu6<J@1?<`88}{vx<TrN+<_gv+!=SBkY8;SK&_4|R_!f6^oPODU0Up^VAYbq!8-KM?<)fxQ1*Znk3wx`$sci49R-+V(R5~y*tR6z3@>VLkZAG+L9~QL{F5WQTux}0C_YG8^7#OzJFz4*zV%A;C+=yz6Exz$Kvq|zf?k%nq+gh{Znr-b5Xaj4txNX=a^;^qpQ=t+9Ukl-7wUyUi$9-=Gt*tCk)q1_yy9U;p{f13@^lIIm^{Gz5u+o6mTG)!4=FTk7uG&vZu%`E+*>A#&+|O(KJCo*1wt9k7ann0&yV+IG(->DynR^rz9Y*&>Sa>A)v0AP3%vg7GcC&9b+iY&MFGC2ZQfPL2{YxC5s|c`K_kwj-kp0tZZZw;03$jNr7K!`re-<?DJQ>00lX3GKO&6&1`lWl3_S$3VWZriO$;sH9r+bSGlK-zbfrOGsYp;cH5o-@OyNymLWt2~L$a4``Xr$)PWDs8d5Oj6GYr($rfjr-TyLD&8==MfZ?P$<6AZRL@=p{n<K;MjZ8eJa<V0s2VkUt8w>hMJiqm%>a#2})yz6lh<A_UvFip!jv@Z%;+Ec>~Jb@zge+<d)$_Ls4ahZM)LH>LL4fpMD|kw~oMI#){q3X?z(6d03<h0=gHmIO(dW`RE?BgX0BX*D6tHK)74ehmcagFek<<_qFJ@pl(haN{_=T6EP$MQ1WC_QBpZkTC&0q77pvV3Wf#_%_(10$LzI`Mn+E@VRZ;*n)RN`Rk|3kY3|tLkzw2nw)C4HRz?(;JFT>J*I}+E-|gY!Hh*IeH5BPNyV?0$(Qm(MUB*j9)8k5{q}a4+^M~x_R=)GkOVLNT3`eeF=N^p>;YS0SquiO!(sueDp<PuIRprNy^|C$!Qzd!?xGL}Lay>DZ#H(B+l0>Izq@AL8=L|??hbVD%wid=A66qw!`*nuZZ)V$h@7^}_9d7`cdFNlBapwR0>kzr)<F}PAR#%N@{kq!QGH*q<WadJT5+(}1RxEta|eMi0VpV4w9D19|K(~Zc;1jZ+eTDkd2Yd1A;$wXdg5Faj$>(@NPgF>1~v^tQCvMfWYg9-3Dwsv!(&t;M(`6$&1_#G#%+9st>h~O$TrHq>qYzWB?e3^s&)XDrJRWI6c<J!QabRLm8q~UV<9l~l`a~=so)=v3uU$LksvqZ!}*ve@U3oM?QS#;?grZY?U^g|EB$UrOo6BqZWbqauiH63p4h1e3Y2j$G^A*?EZJm#Uw=6slMOs3;09GS3CimN&Gv#ElGUsu0F##CM_(+g@zK%R1Uqn&>oCnWbcx~(O258?fUG2Ki;+Ozx}Q0Vgzt^S|HL~mH4ssX?5h_;Mj0%Re0ggzMZzOVU^;YUraeu@Sy$Ww*$m~PxcM4pYAU3F`Iu<zMsX)x+_y_(lEg`C7ZIy0d*k_!1`ZdWhEr}JAYDC1A1f6%;>_2X3Zq`Lz|&8QcCYPMsdtzpZE;SO{wx#yvu%-I7?wN?KF!?8$gIULn?Dxg$`^9?&?g1+UWBg=^f^NmWSE(g$26_|j+TR7MdzsXYZX~+dvJA!;s8R8&ySbk9x3a06q#^*?x3(?0^@+O7FOg_rQDNVmSZDvXg%X8TM$}1DWRQQ94Wq9y&@_hm0CKw&P2%ripW7aO44tFJ3zzU@#d}C*O?Z{mtxabh;0P*v)anqWH45~AiLlAP@tr2%Y66zn134RS9>~mW=~vb!g_V-z_s;^xv)Lev#o5cN7VLz=I2G!R8?rC0)={Z8~T!(K%h=X<u_V<hVpmm6H3e&Wk_QaNA>z=<$o<SlP{RsooBbI$B;jr>R8B7hk}iK{n393Mg?K>9<I2;$LrM8skUM9v-ql|$2+o}Po(XTnz9<7Xhz=A5r-12dM|JYw@RPo$y3ss^UXXqoVUu}jsBczwac4*S+`E^+-J`g9lQ^tEjbPWB_DF;kw6;BUH8l!iAbw`dq;5*mR)7FotrBZMfx!dmsA^8dW8^*2rzy91HY<oRN7-040EgJrYA6UB-R=|xZWOoWvXTyLzg1Ad(UMX;*s7O^l=qO>bidOpPDZ!*U2B9{mi4NK(uCo=82MZ#BDc{D+x=9^Sk+4PLo=-aC$<q*V)&C$`Rx*HL5!ijB!7_j$?YuLf(bg&0cJ_b<Ax(qH#7fllBQ1hm=nKIE>IfRP_=4f2WL&>s6StBnQ*W%xGz9zSuepuMXDdcw!RC*I?zS@V>r}ftHBpUVR-mey$agL+_Ls4|=8&zF*yqa^C$W4;EP)-&IGP{QcN|i@GKVY*Qh~aTBvsJpJWks{!9{Aq+$EkY|Q8umr*^!znC%2PeFq@GeqRT2XC!oc+gHy?>K{l$~ng46*Z*;@(i+X;4m#KZ26<2q-A!5opW~>tuun7v%`U7{VAv0I&QsI4Xf@OS@<Oa-$AVHeF~Hi(|qDFkYmru-LCAl19AB-tvMs`F<dXAqRQ2Q(>@*knrtKG?7@xE~To2zK=iiDAA$O+-8y!luyTE49*h6I~Aw_|7W4_)_8?QYEgY`3_X$OMWJ}>+!=sx%&Q~gCV(($V)V1tXaax_?%W}nMFR_jT^KDyU5aV1+?qx#Am%H5McX6Kp^%Lucx&*HH9g-FhCBxoNZ0Wr1E|QJI-uKc959ImpD=DkKUC&EZksIrTC@c7InrW)yuu}rPCv>T#FObxr?1K~58;tOzd#{p{Gkh8DczFNtAB$1*9yT34>vt;C-i$qWS4S-=I5W8YUke)wB55P^}NZR8vc{#Ga4U^jr9SBWw8Q{u~;8FVoaXVI>CoED{0(y_0r}V%IAg3NVHh3sDNWo%A21Y>K-8Fd_H|C2;heU-!V0|f<GvqxQ};wJCl`9rDcj^yE3w{15Ya#6pssVariFI@=Bgj;lENC3fiB#s5xC2bfH6{Ff^G~R>#a`xo>4>5tmL+VxsGyIke-P?B%9LSm;}5j?)1yLIH5qg<!3X2e`an2v|FKQHI)ZXAf`-MP$J2k*yf%S^?UP{hlqJ9Vq}-nu}a{k3oxn?{r@d8lblYAii_(2w6cO8lQ(p5Cl!19<%<0@tYqM%yLFvg|M71iYkgKx+Na+gCgG!?&){aa3@ZbfqBl#*lH2VDRBGcgHumX-RxzSHtPUvJRzvasneWO4u*UMsk5OrQU8S*0=*whGxh%_)aH|iS(Vjv8~tmDaapMkv!2A7jCE_Wc@gW|s*QKHo6A6g0RJNn8_Uk*>!ahx>QUDs2rFjNS!U1F#>iY>*l@duG(nDl<i(>jZ9WqaivteN1hpWG{P^;*RC=AqLd9~5kq_6#)^m`*O=L0+`P-KxT#y-cFScR-AVC1ZWc7`2hCs75;4$X7zJNf)<BfLz4n{whxB!uo=S@9{wt=yU<@6~MP30uOR&5g6JpMD7wBxhTAZ6*pHg(ZPnbcyH5Fkkv>eXKY+@uNjZs}$K&hLNHl9q}QybqH{FwZ5+<K1w|n}sTDf!H;tisC?odUJjMiusc-UCFPO-fx{#@Gk0C%^qRRfM?ALvu)F~MuKUB&H%$^U_vn1LMyq|igX94$XbC-*#S<NV!AmVKLJhz8wp5Y`c!!&)h!@0%0^?j&r2WDwmRV9?gtWHj5-Mjle_+E_D&D7!9#+wqLbjS<{s&(8&#1Pw!=lV?<UnN;mkv>LrDyP$3*v3NA_j@GXhP~LjT=DJ0^g)DFcN&zJ7SSGC=6VH!DI{rwx?dAZQ@o4gk3MH^UMXz)iiyw~n(GP;ekngTc>f$#g`tgkh=OYA9-ZszT_d;HiDT!2Nkp=m_o8W(ETtBh<q%<0lh~RcK$2={7QnQV<+<q=ECVzDqj!@+Z0ytFSHCyJr5#TDdr8LVv2hfOjEZuzK7B@DP@jX9^hh(?YM-$}t}E)16O#(DLeDiHFRn+mgdI^@o=yl8CsFL^B2cGHj)((rni}*WhTtgwooT%C{Xaj`L(yi8V}D2F}c1Knq5_+GZvdF*zP)&>z`-i|tjBh@|JWMM{Gf0f0xm+z6heJ``cVg!?7SZCQ;*>!2|VT+suM*BLn8fzn;5=ZsoTi|hJOHw?DB<UAzf#*?MI<iMH*2|b~MPzqZ{(xv{1=?iu;It%Rj6ew5LLW(d_--c_k+IP~eh50BIO&Vkz$2%i)o(0Rbqw+4W(WL_16-PwC<}{jSxH;=cPjnq2Drp7(-I#14lUNP%k0r~0*NSj&>0nh`)ZC4aswi$*Eb~ya>hzel`AtdexlAn1oK%<*C>jA=WBxCd;E#aKjNn<e{ZbpW#i9D+(pb2s`8A*tXuP#0x)f<O8G0gs|Hnu@qba3e<KJYYjs>QQFCfj+5N*i|?!zm|c^75CIte|2OS|jjxl1Oe^<HR_;H9g$l3T1zwgY*Id8paZH0Ws1BrI1I$HAWGqXoy|{L-e6m`i)52_MtolA-U=x+!up`!=8{x>Mzkd@uwtHcmU;ilyJQ;ACrgWNvi6&bgioMhnbpq`}nolOSYPZG-L`VgpSsgZMhMLY7-eO|DwzHLfL$$#O``h9Bh{V<a`ZxXN}Ga=z_B8<@IibWw7OMaw|e$?5`DS}YpKYjJN5I*aN^J`LXn1E^{h5{l+<3ii7aEV`W4+({vbax4}1e7y+qG{yo>%|gY}aiW2wXlpLG-c81_LKhJZn?CfcP0(8-{XZ}kLB|p`KRh%x9q4o?BG*6DsI8N40G!fiXyc%|;UV+gI=KkFgb1ANl>Mqo+;T-U`BCOEmSZegaEcSL=g8#{JztBJMS%T`y|1)RQIR}%0B{}ZY(;~iP=)J2bOhYL%0D_gDQ0X?W1A@)Q2<bjdfIYY(~4=Ax9yJ@Uc<pXQYKNq>U&;+XLcpguri(fB804P3|49`UUr|nQmFISu^<3(@PD_7($e~gQi=smw(A1u2m$$}EsAOhp(M8zCM~~{1^Dx+p*c_gZSaS}c95{-H=Nb+xCimXQZWU8oQ={DrkoxM#G0O{`W$?p8;S~R=R@G2NsGcknn}_HGu0JX@VlZbXy39pops!=T{pyhKU)pZ)ya**i(RgkHDfdlNCGN}E3IF$E9zR<Oby97C;4D3=KJ_WS8TG@(lr2Cl{i(~_&9j~#6V9hO68CPLxdZ<&-UZiGYGV@c!(=%L|~TC6}XJP;35op^4X74YtAc%)JxZ;sM5?R-`8H=Ci#amYDWdFNhVJ-qF)KYDIGjBQzTuMVZ%!|G?NtXe1iB07ANZl@U#kI37fa(DBn{7EP9#lo$(UwWN9P8{feyQfd0gwMV;z1+^2=7T;hs6;Rk*+iDrSf1Z)f>qyDV6^nIL>fj~wR#9aG(NFe@uvOlZ^VKl_Z)uP8K%sRDNJy810Na=DFwXmmD#_=?tiMXJes)GY$3088O40bJ(R8lRWT5vo*-^yXtkI4tHpvVjd`_Nq&$+6I4=#p?&g^Lvczx4J-1EM6HU4)vMz4KI1XjT(?;x19A+p?_WUU7$n%1g7g?(?5Y65HXkq+g(<V$1-<F+dEV@Sx$}Xu5;vT$^gl*=1G6OjwW~Xu!BuCHIv{aWv8@FM`=$p9jkBUGsX5u*I2>k#kE}U4n*^<MULe-3n9`ftY#;z;5{ji}?s|=8g#-|B1>do=z502=h*I0uv3e37@kGl=4;HS{|Er8lf7eIStDzj)4_2;KFc#yoUgUWVS)(;ujNy02i_h)2CxpbU6MiQ6CiSwHc_q%rjsw_0B;ebBE5TBgOMHL&Ud&zSnNoX@-38%%V4B-!1JC5N*Ishcm=A7S4>FavPLavEW+F_81bys0;BtIHJ+Gq978Ax4AF8GQm5_XX36xxZDWc&G(7meXsH(5UypNFD8H@NUDLl`Jx@@xd@>Q{zVRU%~>P*8Gw<X(KT)oUOtRXDGUmbHa-4GeDG|R<2E~T({>b`c?U-)PDK%Oug0H#magn7oybpSC-1nb0hKt76{?tdw3O<VU0C+ROTABE#I?kosEt+ebSV2}Yt>~RrnpXOf|nAckC@|b7N$7@#Cr_kcy+r)4aeYB=sUT-HmGIZ_EHiEK|z9WYfTjfXcIL36r9m6bq9PxfuPWA<_>ATgr#FnTEt@pW<6@)(?q{7%(o`Qr#UK^@#3OBxm{E0C;OvjCiCV70A+F=wN(QHYWe&+uE65$e4n;*j#CwLLNj2JO%kH3ZlWr=Tq@M@MMSDo&3x3Ng7Ueo(+L{}8v!RbmaU2y{-UKi|0<xz%&|=j7Wv13#bXR56f@#op+D`=49UNd!a-WUf83EFebm`k0_9#wl<7oiVmhd~)jEw)9ckJvxyL~OMja>MCtE7mDZ><!x$c)EA>HH2%_{q>)XIs~)F$vlcv_;)z$|v&Q{+!Lv%GEy=4S2&Z(xq`iq>5k9{3I4YDM#N?WYgzRpT0IpEbU{p#%k3WW|6j+J<o!3f|#~)nho-NyU~zi#9T*FQ+dW;4s7aE_iu4b&sEPU-4jDwQ8J$iW@-=<mNOSZ5m<WjnGq9J)02~hN7m$hW0gAiV$1vZ;ltOPRl8R<fV!Cy6}sg=EqN@3yTkS2HrCg1+@)8KRO^$nRNz1M}u&jA;I6Y)}lUto<txTL!X=hMcG%MKQ+P2?iw_<-tmzRgx#&2WmxXL1)S8`c?~}wOBhc610zd@wt#*j6LGV@?nwaqkEbuTwrUN;Pi(o>Lv>^!GqvbM-RJ%?88$J4vmI?};s!I!2+CSuQIRY;7-Wes!bwa0do-JX<f#UKA#YW|A}>#+8WDuzLExsqVFg4NQ%7$%4|Cv`*fAYCUWsbxrKK^;wE3B^MDk7oj{N9Odc@MvLfl)04NJI^;-FKKHLB%1Q$1;$(oX#YFUY)fy#sN)2VS*e3;JM45t$tXb=Ijy0QF{a=X^-RE-&F*@XRUF0wz9S_sZG?(rxh3%;)=z4p_c3^*q!`7i|TmTF3gBh}^%g$04la@g~;QA>HM<P^vdukX_s81slk=2};Uy(ph7m<8=$I)~{H>9Z<fxf+^%SY|feYE_ed(cFca%oyj#Vq!ZKh@ao#z%3=$(S~(tzeU0cRBEhYo?v0-<x4P~4{YH^LQB*yImb8CzI+IlUW+0W>rO6d9&U<HE&x&%qo3h+5l3gUdETyB@y-h|=+aC(dg&G5<P%JZCMfJyoUGpkQ4iYM)LrlG-JAgt4`DnM5sy=IV>JQX%$(f=VCISnhETG#y;>6GUqg8tg7;u6=*){+11>Ie<!?|7K1tM2lyk=L(Hn_Y?qLCvUAWc4p_h4nNejLm&(N|^&lmor!_oyz!(%6LEe~q-ZqtrAo(MOK#B;I+U6#iY1u3ca#lkwLrcR*e|S1o3L1EuVd^Q(S@m10XGwTcaKGL3`rrnmYd`fZYdt&4aPU?(O+@;u!$cX-Q1W2rq@O6FZ0BBLZX#C>~=!H2UhqhFg3BoacsDLk%GcL6e3kLZeTFUy7AqnOfAv>j6F387$5#oREZE}<CEj@X7StZ&jAA>8V^P`6%2LnASW600;25r5lq8hn{Wsx(iH;Q7uK9j{Q6nQCH1Rx@)}k{90_ef52z5}pYQURNN|H_Gr@g{vH$QwZx+1l)F`>Fn8QNW&n2IN~|%o00O7gv-yDN>^CE#!IDYP(;3YFe&cQqIsG~zG#BU#uJ{_rSRm8;Ib9s8;+-PlbY4SSy)Oc$fl%XUVs47KCO)?$a=z`*Vkk?R{42wva<zJ*Ygbdorxx(_{*}j%+9-Hp&Hn2Ac`vuoHe`F!W=(%cW03*4HcTCje>bDi*&r8-Wm_<$a^^#8&Q#iG=Q>EBcLX#@muE}#4Dpk3xkx71;XidYYW=6duzK@sR6h)t@LH7Fm~WlU@0D8PAZsGX~=a7QxiwVYTr94P~Pq>d2C#4MNSu&Hu0U{%g$pTQjXGH!9uL&QPGWLK=SY8@eD~%i~)RZX0+1LV)c%|J-yhOS>>6eX*fzGdofzBlSvj{q>(8@j>|Y*VDq?#(F0BN8ST_pQfG-QY_fl0&Ssya+DwOqG8Zc~(08<yRK}Yf9Gc5zRNMYC35UAAa%WyCen9VTiXj;~nH!hqo~lkhd26cbieAgpj=MHjycg4$P%sAkn^;TFf<3wRR~#PhVC810PSC0YSc+@&J|;0j%RZu}naJ_WN3^>>Zv$S<onU<R!glAuU?ay~5*T<kpw(KrsTGJ=_8ZlLY%ya%naLEfqoi#~Ve4hsA-!(r7GDCR3N!aPa+TkML8WV)r?_A0rt0&;1*?=rPs)!w{i*vTR%p{{LaA~I@E`F38<&#HfcQ<%7^5j|YIDKN=2xW&B#p%J4bS}=>c*+qU9%ywyt)U5#ZYclm)M9*S_@31sx|%+BbaWtw{054FZ;Y2gjD-bZ??Fx{4N$I&KYMGshXORJjhu&GvOi3;+<z1h;s!*^jr8ZJk?B-i2`Z{&yHwR7a^{$G^qTY$8}N$CWgVyy5j<VSVzMwI<<l`MumO`tYlH)U%OWJ82OKj`c)|*|I8ZPf}Z2%#9<GV2)p8cNULIa=R1f<9@E37UsRG_tc9IAn*L;gbA;zSZO$iGVf$C|c`!7)o)UC)Vpbjy#G?WhoCdJ^t42QKdI|(36rLw+cmY;JE>e?TXC6I@;2DRYI--+w=Fz|5O4<0RpFSmy#Sr$ZA2JvLKC-+gMllQ?)F=v&o0n)rz?Am!JGRTZn1J-}`-&4Y`J%SU^w=rTAih?h^-I?K8UJB98*Oi9h-?9eNqIgZHta?9GpAA)pW7wY!(H1L^=e#(!((%+gMWglrAgW=)Pi9JAigCOv-UWcV@ju&8=Eb&x26<E*vA9py%Z@W@w>j6Rvw<qVVRnh9@9PnXTRl{3%PMhNS?ORDMe%RAm;<D-SawD>QYXB`2AI|{Z#{%XiKK7J<YU#A9ZTl@AP!~SiZgPW^Y-zXVhi#NJ_N~j|1IoxcgHV!XY9u^^Y@tFyU~%ETtq`utuW+Bn3Xeh4YEQ)J$;YDzjh&gxFga%T|@cUBb@t{9BlZ2&r6Bi~tRI=<2R#vT$d`Y`8~HC5!yAtZDL|2~sHCN3r(Z8aygMF{&8hh!{jzeRMY@tdYOI78_TfA?TX#ZW3~hn=`Duscf^s|Nlt(unl1gcACMhQzHZdgnviT<9|zr0IfR>9y8huBy*w7xy+jy(SEqvwJ9jnM*JEF7&&R%nDap)HLNICF;VQ;V2OLG!ER_h13mSF1M3OOf@^_gWU!EarWyi@hM;)tvdfyq^8)-KjXYOIz7HgHM1iMWcbytEEU~LWEqLVs#ik&&C-8W&qY2q)A8aA6w-R!co`vsFpAESqF@mmf2o#4(6A18~J1v)I7oaYr)KxN;vwzmSk)cHzwj}Re4(|w0*_*7siAD(sactquaGXL1=kVT=mVD)PIVb$`%25U0Bx+WYqM};UWMSM5kw9d?)v(9QL~D%hbbL}3Y+#EdRu=^@9;GtDAL-pw=yEqHpNTslX~>ZprMGp`;tEAm#&<obNW&?vPh42iqKQ&}<D^AXB8MHiT0b#D-{jV@i<*`&Wi94jK(Q1sGCovfVsfHrBMKj^V0)p&DwCSOz`pV!REHBDSkB=|+(@%sDWE^EWSyAdtm5=fXz#CsmZMpdXl4;dH=fJSAngd-oq>`@u_Qr{NsTuRhS(j^^0$rO+??JBhF$<E8&#52-;QviKoEQu2C#4$JxiDqt6l|>PZdlCEfS)CStw$Xm@xm9s7cHf0+K3>dm2E$a!0T_mx?Wkc(dR8K@-!-I*4O-*c3FFrK)t!9}nb}uBKmth%kJH2R??_PD!SpDOc%29z$hm$SejW(n-F#VK@|wqm!IKI`Ns+hw9u{yEuT8#k>>cZfViHp{^n)vF!FVr<lKBHgeO+NQ9s?5kiUyIPhWBpzL2*06W%SELJ|b(YehQB^5jw0cj4h^{VYjo{Y{+>Qi~zLjfXoRn_rz_TYt@n4zNO$yv_XBqZ;IVonDS@(}l+PXZEy;^cqd#x{|ubA_q|sVpQ@GIcg9z)Y@)=mro<KW0-vXabqZii*MajRaWsnn%W&CYht_C1$p-v}=13=Ea-`i^Z<m#M+e~j0gtTnq|J@vi~H8WyCrNJ(W<rVHypNe*Y<Tk?ePy8N==ZEf<+;yJNGcz@#5(AX>rC651&#Hb6eruPhKQzfH19{AwMcVmp^wjt0VR1XJh@?=eHv=8Z!j#^Md-GeO)w>3k^aUK!W*?k6(HVMU^atowcV&&j`sb(DvYN*2UFE4vX)uXmZ-rpoPzSn0uqtmTC>y^UBH$DQ=f!Lp4vnNSWgcq+s+3X7;%ZDdM1?-{TjRyg<mTgUGlZT4#4ZH}HZu@S&>B~d`{z)mCpn8k<Z5V;`|pBv5K=u?Hw3Tg<jqm*!CFpO{yuu&azFKEPx33vDeSyI83p1U!7Q?&mQq3(HFsRpK$W(&q51ZPD%8(?0wz{u0%I3c2c&v+nn2fyUzKiLpZ+U7M>3b4>--{1U;*GgN5{x{6O1b@OYnCz->cg)$UpV4tBY1^saua9Y23ubR=Ne=i_(x+rG+utyccLj!YyY$nOf(q$KbNIL%mVEI~^0A%_kj+#fNvp^KGFMO)C3ue7PaeMC1OIk-#bv{`;>;My6VQ)b1kXVd(&RAGuW^h>6#$%8N0u-R7=-U~(>S#u_6PMTwefiNi;!&SEmz1-6ntl@1vq=-1Z52$+7?`gl!AI+6|b+aDueKqoqsZtz-m?1K`W@8e<G#X(KUCY!lL}~u`GsIKBSA41zbd&!PoJEA2fn_Dx2pq;&~Qj4y#hlYu&cwd?wId{7Wui^h|~M-(C*AKR7?h^NHGLUCsO=#k<|+a(jp3f`1O5^}$Ko%YOx_zC3gm1&v>_SuoOJ$&pwsy!J24=(5NzVuo_@DxKUf27q$A?Rx%GyQf9r2ymLq{1Af%Ul#~9nCYwrM~H>#*7%omt@rad^Vd=Va8Hv}on;COzgXOrPU7?sLJn@0h`)M#1M=X*bpA?8L8a_)$qRwdO$_MB*pdHQFb>%uX1$ezhU#uD?lXJGvLjl;7jH0Fe_B!u)6%lBRrF4QJ1c-74`}>MPjt_|8nYXkp)@2!_vOcu0l`L_9e8hdl-n<#&23x|l1TV6CI+WrvE}>Ca7W=32Y)R1r$(Rlayw;Sshw)SXirC2{GUDh9Ghv4MGAExVkx1rjUAesrNMfj{U3S&cf&~Gb%XQRxK4ha-FFveq1{N1?FP3t8sdm?#w~b7)fNEJz>39RA{>}<)c8b{Hk7I}(F9&VM!>LTSmal{Ca*zCV8r!PJ!(Mk5c`u7ohgajI4`vqR?^wq8tAbr_%?Y5yG*jO>H4pq9B#wEAMDbph7S6xg_|gm(giYNIS9kG>&uFwN(dpI{W@Y8dxiQg4^H;_B&{TmVaqm_-L$cKUV}m=c%a8Am=GmM-3>#!(Ji1<)H*3c71Fg;H}^OFD25xYJZ$<iy)rx)!@ZE13nBc39!wL5SF?kEpTQ591@v+b?w_>27Sazw<z*PnLo(c3mYU-Qib3X*2&FKZ9EPtnA7UbUSE(Rt(eAbxkxE=LR3X%Q%4@a!@K9!<$5AE*sL=eiA>-92`GV%-aBt_OKLFoShq#C99ixZpW9>!D4Zn|1Y%G)5eG)X~jA$OXeqKrRT4QDptAyoHdw~6p;s_a{VN6Z*;bX(orYYeIi5Gu?k?%Yrvjh1Ns3H3KXpl831Q87WcY}+>MRC=RMNDSuQ?Y1Os`Jym3^DrDx0DC{KmrAjp}$bB=MS|hl$c8v<?Z$^FhLT+CxMAh%qAK&?<T8aM2ep3LIVp~z$+G$=qPKT8#*$bOtjXs0h33rE#|c|5h;v*GdnGowUo_r37VabQ*BK9n;iB44DhE(yIGJ>Arvz!TzvvyHLri0Xd7bhqr0_0f?hKUQ#+F=JyxdF%cjfkRYikFZlXy9UXd7fapuZ<%EQ{ioq5%pU@;x>Pu)La!G7gxED~4)O)q-$k=Pm32DD~l!bdGFMX-OE|D;U!lpcxJh~wL50<eGp=RLowzvB_hMJo)jCF%Ao+)6nQ?6r2&Ea>3@lxA9L_cn@hqXJLIgE$Q<ZdR@&Yo7<LD1|@etlcz_dyL$HPKd%;Exro+f(k-$oVNows(oXJ32!)I!Ix|0PF%2}<*YD)^T5S%7@xlSENQKkhF%J+)mtiN-o(e;0#;9t6#MztmENtAzh*zAEHFg}$po082?6Kil6+ldw>v%B6W#dZDo<;hOJ0wS6B9Xj{i>KeH^p&qEXHI7G&N)|hzjCd(&uP!OrAJ=XrnJTo%-`MQEeqzY9hTU(yB_O>nPmh>>c|vNh7F-CREGL5St{({^VgxJVj*-9_*R*9Cxq)<29sPVXVDq8xr^?s<4Wn-Xvh0--3Dy+lg%1>vRo(P1zm=lVbDionLp=MK2F{380p`@xY{oun6fM%zQSoP!CGxWq?r?>}0G~{)s<k@Zjrt7=KRU8+{FJ(n7EX2x|y3Vi%7D3nS<Cg8h^_SfTS>gn;49uvgI<UlqJI>LJ#M9J?XAY=|k##kMZOAkkl91ZXMU@B@jqt&x!74Q}34Vci~fm3*x%0re6+7h#*^cNvI`<~79M+LFi?_7a*J4TuyMLV};-WrpHmy^OpQs(3I;%O#gT42wg0rQ{?hu@ZWyxEawc1mMH0PJs$`*j29u>#)D(a{;T063r>FhtwjHHGE_(be!7t%`_|&{A906{2Pn6A;Y3MrhzGw9IJ>U7D8IPWt@Os00LELq>XRco-v8vjIrMr;?A5Anll?{G{bmygG8$X4VU3c(D~s#S}N14!~fxn^~cl*I5A6&@Eh~z1cl91p|Ko#f|T{q-c!eL6x7gb82Yv{^mNwxWW#%s2pD+5L;#;K2puFt-e^+xnuO7Y-^%Gk7!<vs7cU`246lnrVN8!J-U9igmQxo5fJ1s-f=XntNM3C)9CG&W{vnIx8$MLGqER#Y%U=Y1y(gd4Fx~6vbObpO)My2QDcW0yipo)U?uA1v1J92NU2P+%h0+m3*_w<~=INzki)=>aokQMRg|RIv<RPZ=F{kBBz((#pX?D6E`Dudu!Gsd_7GvirO663BoTTrVGo?U^*{EyChILCw5*9zh_h%{E+W|t$E88hJ*quC2DXR(U$TG;s12Wl-OEBMI1omlqYpNg{b7J^`meiAt#ez5!a>4JlHwj`U#4>?L1N2asmLHrFvW}He0o)%yHTp^<6ZtFsu?d+xbJl3`-8bx&=<GUmYM5`;;k@wFLY6rCSSdNim3kBkcQ<BYlUa>}sGAaGckn^f$w7#Edle53SX^Ix{IYNo$1{sZDxR}|nCTh7C14$=7d9k3bo3VNG&i8F31RcA<Qww;Ilx@l!r<-6{;Fyepe|h<r|O|kiARJ+^dWD?s5?zB1owOakpxyt1e)m!FAt8qE>fBKYb50Z@Xx9tV)`oDLxPQgt<b2H>2axo>Q^%7$57PqNoS3yJSHs9U?VCEhHY=NFh+J%vl~qlj~<~iMd8Tw;j)F`TFq07CEv1r<k$0KHB3W})37$^eK+MxYiM<NGqsqFg^8Z)R+>LG-sM+iEUiyHTSkJq7aKAZSkvr{X~@t;Zvk>ii+yQvnO7W^Fq&bIv}Dp*(e6u5HPvJA<3ZY88ngI1!iBZ-tUsa^nai`VdTsVRpym5LXHB;h@WWH<lHo_%z_Fxs-$yNeP1-XMhbsy1#x%Ml<~7PZvqMhfz+@_k0`+xC={yfP2M_r9H^Q72Pfnd5mW3FKTCnfoWa}E}2QC3H9$dX<0CNgP=9w!;m5i2>*sZ<^CbqcQgW-07&QkrQQJO3S3Ot>{X!@(O^aM|kRJ*v8#u)v^%WZ8)8Sux!!Z8u+7S@n6G(#zlAAVz5A~wVkY<7Y{n_?_vT;;a7?)`<@%Olz7JETEh^G93!LuT}O%ZwWYkvtVRJiNYRI=1qBERTe~K*BIvuC+H~Xff9&5)Sl|e^b|eiw9r(6EX1q*mL8Ps6_9i0}-Zi>PUQ4seBry6Jr<{urPPxI>s%haB2vHw+;(_&&~cxn_H1b!etFm<X|i(@SlB!8a+{5y&d8)kwHgSUWF^Bh6lj=;^XTh{EQN-hsJeXal-g0ie$#y@xTD;yt@rMjNA~VTxVgidl^nu*VVNfMuupy<m|IbA+Uf)nV*N9!qYeE5?Pagm?1f>#KXuUPh&czcZtQH^d*q)E<1XCUyV&o)18tM){fXnSh2y$2A^h??=MBu^$KGvhFUu`O&U)dte4WwAqgqKl=S+7Ak0JAyGBDxqG`k?Z?l+D5cA2xc<<(+^-6b7C&`>s@QhD4U5EcFZ`+)@kQm#ZHZjNOkQcA`y|b+u#vebatd6(UCqhk3arnqpvO-H6qe*h8RC_21;_ec!+Ku~@&qMc|60xio@t7$zgD;lp9t1>f#<@~P`)eMA)?t_-i_Sw(o!5S@meat{4NVj9&n5!87{^z)_Grv|n<L^4J?`^i`W+6MPe8gdO>JOJO$<Sb5Fs*{FgSHw+f~4r%FJ0;E_EG!(0Kp(8#^$)PP&MmO6lSuazqP^T=vnrHx#_8QZ(p;;r=#3yk#BY>+39E4OPTQ1UDdnIhm-6C#BHKp?U)p!#{vHkZF-tmsoV#V*@DAf0oRp40!2<!bX;M@$vNaNaA(%keDW&=n9=byv}fOjM7L|_F?tqSDL>K6cX%L`;cxsKD%89D?SPhCtW(?=8^#vv~hQXM<c=M8(@XzSpra5lF`aaNCUN&;pLE+2Oa~^YZUmG#`%TdWlGZPIG8S#00UI3ZQeMLZtR!}3{3Cnt+Jhxk13c?bntXns9#$~X`gJ+bTI(9I@BIZ&nB1~WMP@j_kc#>?o<9;-idE)JLaQ6?99tN`C14_#jEWgTZ;O*xWyT-(*=$#N{DP1#XiPbZRtO-&RD~&`(>-a7zsRJCQx<KJj3^yA?8=Nal3Yr+sE9p?C2Ymh;#fI-{cI@>S2HgrUYdN@E?Yt7Y$k@)E8nJ^cN_2uK68kgoHQ=%N^>LzY(J^<}o+&2!F)UfVw{+wQlaz`x(9;%^5N4ie#2F2j^a6r(`YZ#HXi}?*fhepeF!MU+dG_4S(&OT?Fh`Rod{Dr$>$U7QCu*6#YE_(g`6Qkk0}0o#2{4%>cUcD~#DfEL49>nJiN1MC6|>99oo{QW|n#W@s>W6F>*q1uULb_AEx?!$xw7%-?G`_P_NF;~wtT+BfQBj1xybx!!*tw{=<p>%LUgAA8rg7Sns{F=$$EkW-H|g<za&&YaUT_@>p!ozqk&d52OY|KT()3aZS4(7e)aoDRs->*^{<eVjs<pezVoDTy)#;>LiKuN{sM)RxzNaiyu(c_4u<opKrT7DgB90??K)m7A~9V@eCZN`q`*Ky=jRG?Ee{>vc68rt|j;*~P$AqZ$1S)S#6Mn$(uKSoh-d#d3-%H^hnR?}A%=h-~qRRYbAunty>+ODAVv8214l^x^kKD1Q*7l7y@rqctSuRj#oSxU={nwGhX~RFgcCAfjAYjPTH_=)vm{wnbJF7PhJlK9AhnnA4nYA@)K?U-bMni^rCx{fn`CWr4WxjXv(CfQXcK%k0Fr&Hby-ekMAHtg#%ifm(uYZ!Bo7;z733F-i#UaVGE<&;UirNPz*x9nDHEI3FF_K$6d$AzXp6=sj<;IxqeupTTKHHDwMjP^YPRq2XD~0YR+v5t=s(p=n|Awz)&FqXQqmN#UDyr2gvt^7efG#6KRSUN&ZUvoExveK|<NWJH?iELBP6vlYi_IZ}Oinq&|mKP%^vRF@!&$8kw_;K2NB1WzpBUd$9!xw9ZPt}JeY2j?HH++$uXI`-+qh3H1Bk&MdYKnkki)LBGtfJD&U?yKH;c7%>g5Qo{aB<{k0R8`zjZRVB%m)7vVsh35jk*RX>YG_SMv@`21OJRll*^iJzN<LZn-}uqOvgelLt!PgqPUb}}ez9EN*6MWUGQv%<tn=$akcod@`$v&dFo7qXJ+#*uMYJYQ$$tIrODa*zdgwb=ic?<;wNL4w4v?M^Zqh&tQPzVMQR;d=4qOQo)>#I`!(&V%Zfwpht{<XfebD<%O~|>6X>M(>qCccpWPICM;i(L<VbVG@nq?@6%w`Hk84j1|VJM596Ex6Guc&Uz*j6ZYXWs~eI;c6l=E@Q&RaMakhG-NgCjCo#Rc^`U*q&a<Db=5{#uH{nAp~tRS46jI%jj{9Y>mva@T*t(_tRHA`&V05C##RYg5)`CLODh5P6B&#o_c9bBwD+3clp3^zoUjUVni=ce6j8#7g1aRP;3g%nH$C3_x4Pvvx}t2Qd5?^3r97{0x)LHHpG;PeeQK>qMbmF=jt;*l4prhzW0#bkXG=no=jDtMQHa|T~c_iQ&~mk^)*>a6^V!tOeq|hm4LflmM_^?skqA{CBne0Ubc+w1h=Y+lprC&mdM9Z!=~5Hj<~N%L_HHgst?zC0zP<o{_mm=pw}XWCFxEs`ZO-GTQQDiwc?HBuYJ-Zb9j>&#wJtV=C(ZqX7TAu4zbPXj=G?l@?BWd!y{qDToqb~2e#OQvXZZO3Ka?lDw}fxYQ<;&l}-k8@wAjb7%L+0cZ*2D5Td<rRmH;akG&)iFG3ZR#K>+h<QSY`{M^nV#{mOAUW0M#KY0uU#8DXlC^Hu1^9g1Uv+!^m%ds4y$Q4`y5MX@&u+u@g|3S4KUIj2gCXkLCJ50sI=EjvvK}y+$m`gnq82n2e*=W>aw9NAY`U?_`ze5?8=uHYKar~a8A5XpBv9^}EJ7rn?JrO#8D<$rR3F@2m$%bK}$W;g|TR6OIEMeVrDB1GlDmQ&F4jTtH!O~z@RQ##Az7+hV-B6p8G-JF83zIWRr+s8$ydi&2-4JT2AICM}3J)7PU@fewh<kvZ@B!d2s+H`<`;JPG1YI0&mxnQbRC$8avl4!F95#7=`C^b*Hnog}-<*Ws{$%Vf1!gB4zG}4u1>R4y7#`ILod?}Qx=t9Wu8{Y$4e;4XfWN~IzM^Vp=3*3QdPZTM92OT15W^_N5TvtL3_gR}LvW2Ma0OuUIaEwI;)@w8;jkcVA&yp8Mf*g>DKcZ!Ig|h%oum~A*Cu9!z_f$y82~u$>tqL@^?@6jcwmaG?Wz7XacjHPzZwo@*y<*h8JUrKNW#J?7n!s)IP}*(%^(>j71pcAG<4_>(!T&@wW34R1!1%A8P3BnILBGJ4oVHoSt>oV39Ks1OgdJG9y1!#drHnB^F57U7MuiOH_pr)3lf_w8*T3*K7W@F7LUu5ZI@dwXP}>U5vJJ?P3R%D?CFe?=wvQGP|z3%`F2l}gleVszW7^g4|IyBI>e+mnx;=_O9+OMV!*nnG$K1i`Cq$`ruca2!@s{dqwUc8!|vAgq0L`x+d*)l@FZ5<bfZrJc!6$dT<+$2xo2YsjSGD=R(Ma_HR3gnHEcKRwq~CSkl3z(55aMg=4=JvxDb~+Z`DZYRm1-|Pv6G>7;T+f5)Hf?=UQ&ZbuBF3PBSxTJal7j?R@$D5kAv9##*%VA*rmqbO9Rf)3&phV<$BiCOZUib6TDhCWlHThta~^uO)`hUqP=p<3o==l;dQf@$<<`U(scIX#rIjA5W2$sjokegQMS*0GSnup%z9IY*{^RQSR{!Lq3SI0?U^D<M>;U4#HmM{2#q39Bx@EU+LZ96AA(V",509099),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44295},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49468},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",42831},{"Arms",91789},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
part(doorCF*CFrame.new(0,5.2,0),Vector3.new(7.6,10.4,.6),rgb(28,28,30),M.Metal)
local door=part(doorCF*CFrame.new(0,5,-.35),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
local neon=part(doorCF*CFrame.new(0,12.3,-.7),Vector3.new(14,2,.3),rgb(20,10,10),M.Metal,{ghost=true})
sign(neon,Enum.NormalId.Front,"LIBERTY ARMS",rgb(255,70,60))
local glow=Instance.new("PointLight")glow.Color=rgb(255,150,110)glow.Range=12 glow.Brightness=.8 glow.Enabled=false glow.Parent=neon game:GetService("CollectionService"):AddTag(glow,"NYDNight") 
for _,x in ipairs({-8,8})do
part(doorCF*CFrame.new(x,5,-.4),Vector3.new(5,6,.2),rgb(150,180,200),M.Glass,{alpha=.5,ghost=true})
for k=-2,2 do part(doorCF*CFrame.new(x+k,5,-.6),Vector3.new(.15,6.2,.15),rgb(30,30,32),M.Metal,{ghost=true})end
end
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
local W,D,H=40,26,13
part(at(0,-.5,0),Vector3.new(W,1,D),rgb(120,118,112),M.Concrete)
part(at(0,H+.5,0),Vector3.new(W,1,D),rgb(60,60,62),M.Metal)
part(at(0,H/2,D/2+.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
part(at(0,H/2,-D/2-.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
part(at(-W/2-.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
part(at(W/2+.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
part(at(0,7,-D/2+.2),Vector3.new(W-6,9,.3),rgb(214,196,160),M.Wood) 
for _,x in ipairs({-12,0,12})do
local strip=part(at(x,H-.15,0),Vector3.new(1,.25,D-4),rgb(235,245,255),M.Neon,{ghost=true})
local l=Instance.new("SurfaceLight")l.Face=Enum.NormalId.Bottom l.Range=18 l.Brightness=1.6 l.Color=rgb(235,245,255)l.Parent=strip
end
part(at(0,1.8,-5),Vector3.new(W-8,3.6,3),rgb(36,36,40),M.Metal)
part(at(0,3.75,-5),Vector3.new(W-7.6,.3,3.4),rgb(170,200,220),M.Glass,{alpha=.4})
part(at(14,2.2,4),Vector3.new(6,.3,6),rgb(40,40,44),M.Metal)
task.spawn(function()
local ok,clerk=pcall(function()
local d=Instance.new("HumanoidDescription")
d.HeadColor=rgb(214,170,130)d.TorsoColor=rgb(60,70,50)d.LeftArmColor=rgb(60,70,50)d.RightArmColor=rgb(60,70,50)
d.LeftLegColor=rgb(40,40,44)d.RightLegColor=rgb(40,40,44)
return Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
end)
if ok and clerk then
clerk.Name="Продавец"
clerk:PivotTo(at(0,3.1,-9)*CFrame.Angles(0,math.pi,0))
local h=clerk:FindFirstChildOfClass("Humanoid")
h.DisplayName="Продавец"h.MaxHealth=math.huge h.Health=math.huge
clerk.HumanoidRootPart.Anchored=true
clerk.Parent=model
end
end)
local rows={{"pistol","m1911","makarov","snub","taser","grenade","baton","chainsaw"},{"smg","thompson","shotgun","saiga","rifle","ak","tigr"},{"polar","belt","rocket","six"}}
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
for r,list in ipairs(rows)do
for i,kind in ipairs(list)do
local show=gun(kind)
local m=Instance.new("Model")m.Name="Rack_"..kind
for _,p in ipairs(show:GetChildren())do
if p:IsA("BasePart")then p.Anchored=true p.CanCollide=false p.Parent=m end
end
m.PrimaryPart=m:FindFirstChild("Handle")
m.Parent=model
local x=(i-(#list+1)/2)*(r==1 and 3.65 or r==3 and 6.3 or 4.7)
if m.PrimaryPart then m:PivotTo(at(x,r==1 and 10.85 or r==3 and 5.26 or 8.25,-D/2+.9)*CFrame.Angles(0,math.pi/2,0))end
show:Destroy()
end
end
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
local terminal=part(at(0,4.6,-4.2),Vector3.new(2.4,1.4,.25),rgb(20,22,26),M.Metal)
local screen=Instance.new("SurfaceGui")screen.Face=Enum.NormalId.Front screen.LightInfluence=0 screen.Brightness=1.6
local st=Instance.new("TextLabel")st.Size=UDim2.fromScale(1,1)st.BackgroundColor3=rgb(30,60,40)st.TextScaled=true st.Font=Enum.Font.GothamBold
st.TextColor3=rgb(160,255,180)st.Text="КАТАЛОГ\nОРУЖИЯ"st.Parent=screen screen.Parent=terminal
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=part(at(0,5,D/2-.15),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("InStore",true)
move(p,at(0,3.5,D/2-4)*CFrame.Angles(0,0,0))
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
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,44,1159.8)).Magnitude<=13 then return "arms",h end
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
versionTag.Text="NYD R84"versionTag.Parent=hud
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
guard("guns",function()
local GN=module("Guns")local S=AR.state local shelf=REAL:GetService("ReplicatedStorage").NYDAssets local pr=H.profile[me]
local base=Vector3.new(R.origin-640+22,3.2,1460)local ch=onFoot(base)local hrp=ch.HumanoidRootPart
local bad={}for kind,f in pairs(GN.FIT)do local l=GN.pieces(shelf,kind,{})if not l then bad[#bad+1]=kind.." NO MESHES"else
local lo,hi=1e9,-1e9 for _,q in ipairs(l)do lo=math.min(lo,q.cf.Z-q.size.Z/2)hi=math.max(hi,q.cf.Z+q.size.Z/2)end
if math.abs(lo-(GN.INFO[kind].muz[3]))>.25 and kind~="grenade"and kind~="rocket"and kind~="taser"then bad[#bad+1]=string.format("%s front %.2f muzzle %.2f",kind,lo,GN.INFO[kind].muz[3])end
for slot,ids in pairs(f)do for _,id in ipairs(ids)do local n=0 for _,q in ipairs(GN.pieces(shelf,kind,{[slot]=id}))do if q.id==id then n+=1 end end if n==0 and slot~="met"and slot~="fur"and id~="ext"then bad[#bad+1]=kind.." "..id.." EMPTY"end end end end end
local a=GN.pieces(shelf,"ak",{muz="pbs",opt="pso",mag="drum",und="vgrip",side="light",met="gold",fur="waln"})local h=GN.hand(shelf,"handR",CFrame.new())local h2=GN.hand(shelf,"handL",CFrame.new())
report("weapons with a problem",#bad,table.concat(bad,", "),"| dressed AK pieces",#a,"hands",#h,#h2)
for _,q in ipairs({a[1],h[1]})do report("piece",q.src.Name,q.cf.Position,q.size,q.mat.Name,q.src.TextureID)end
AR.setMode("mouse")if AR.set.fp==0 then AR.view_()end
for _,k in ipairs(module("Arms").ORDER)do
local t=hold_(k)if not t then report("no tool",k)continue end
look(base+Vector3.new(0,2,200))live_(.4)local V0=AR.vmMuzzle and camera.CFrame:PointToObjectSpace(AR.vmMuzzle)local hipz=V0 street.aiming=true live_(.5)V0=AR.vmMuzzle and camera.CFrame:PointToObjectSpace(AR.vmMuzzle)
local fov=camera.FieldOfView local mk,gl=t:GetAttribute("Mark"),S.scoped street.shotAt=0 street.fire()frames(2)t:SetAttribute("LoadingUntil",nil)street.reloadAt=0 street.aiming=false AR.reload()live_(.5)t:SetAttribute("LoadingUntil",nil)
report(string.format("%-9s %-16s fit [%s] parts %d hip %s ads %s fov %.0f scope %s hidden %s",k,t:GetAttribute("Title"),t:GetAttribute("Fit")or "",AR.vm and#AR.vm.r.parts or 0,hipz and string.format("%.2f %.2f %.2f",hipz.X,hipz.Y,hipz.Z)or "-",V0 and string.format("%.2f %.2f %.2f",V0.X,V0.Y,V0.Z)or "-",fov,tostring(gl),tostring(S.hid)))
end
AR.view_()frames(2)report("back to third person: hands",AR.vmMuzzle,"hidden",ch.Head.LocalTransparencyModifier)
player:SetAttribute("Wanted",0)
for _,q in ipairs({{"pistol",20},{"pistol",90},{"pistol",180},{"pistol",260},{"pistol",400},{"rifle",100},{"rifle",600},{"rifle",1300},{"tigr",1500},{"polar",2500},{"shotgun",20},{"shotgun",120}})do
local t=hold_(q[1])local w=H.WEAPONS[q[1]]local got,shots=0,0
local at=base+Vector3.new(0,500,q[2])ch:PivotTo(CFrame.new(base+Vector3.new(0,500,0)))hrp.Anchored=true local d=dummy(at,true)d.HumanoidRootPart.Anchored=true d.Humanoid.MaxHealth=1e6 d.Humanoid.Health=1e6
for n=1,6 do pr.ammo[q[1]].clip=w.mag t:SetAttribute("LoadingUntil",nil)t:SetAttribute("Temp",0)t:SetAttribute("LockUntil",nil)task.wait(w.rate+.05)local o=hrp.Position+Vector3.new(0,1.45,0)local h0=d.Humanoid.Health armsRemote:FireServer("fire",o,(d.HumanoidRootPart.Position-o).Unit,true,t,nil,nil,true)task.wait(.03)got+=h0-d.Humanoid.Health if h0>d.Humanoid.Health then shots+=1 end end
report(string.format("%-8s at %4d studs (%3d m): hits %d of 6, damage per hit %.1f of %d",q[1],q[2],q[2]*.28,shots,shots>0 and got/shots or 0,w.damage))d:Destroy()end
ch:PivotTo(CFrame.new(base))hrp.Anchored=false player:SetAttribute("Wanted",0)live_(.3)
local function kinds()local n=0 for _,a in ipairs(flow.cars)do if a.guns and a.guns.burnt then n+=1 end end return n end
local target for _=1,200 do frames(2,1/30)for _,a in ipairs(flow.cars)do if a.obj and not a.wreck then local d=(a.obj:GetPivot().Position-hrp.Position)if d.Magnitude>30 and d.Magnitude<130 then local r=RaycastParams.new()r.FilterDescendantsInstances={ch,ny,a.obj}if not workspace:Raycast(hrp.Position+Vector3.new(0,1.5,0),d-Vector3.new(0,0,0),r)then target=a break end end end end if target then break end end
if target then
local t=hold_("rocket")pr.ammo.rocket.clip=1 t:SetAttribute("Rounds",1)t:SetAttribute("LoadingUntil",nil)target.velocity=0 target.cruise=0 target.goal=0 target.desired=target.lane
live_(1.4)local n0=kinds()look(target.obj:GetPivot().Position+Vector3.new(0,2,0))street.shotAt=0 report("rocket fired",street.fire(),"distance",math.floor((target.obj:GetPivot().Position-hrp.Position).Magnitude))
local t0=os.clock()local first repeat live_(.05)if kinds()>n0 and not first then first=os.clock()-t0 end until os.clock()-t0>2.5
local tilt=target.obj:GetPivot().UpVector.Y report("street cars blown up",kinds()-n0,first and string.format("after %.2f s",first)or "NEVER","target burnt",target.guns and target.guns.burnt,"rockets left in the air",next(AR.air)~=nil,"stars",player:GetAttribute("Wanted"),"lies with tilt",string.format("%.2f",tilt))
else report("NO TARGET CAR")end
player:SetAttribute("Wanted",0)ch.Humanoid.Health=100
local P_=module("Peds")local ped for q=0,40 do frames(2,1/30)for _,m in ipairs(P_.near(hrp.Position,150))do ped=m break end if ped then break end end
if ped then local at=ped.PrimaryPart.Position local n=#P_.near(at,16)AR.landed(me.UserId,at-Vector3.new(0,2,0),20,9001,"rocket")frames(3)report("people near the blast",n,"still standing",#P_.near(at,16))else report("no pedestrian near")end
local t=hold_("rocket")pr.ammo.rocket.clip=1 t:SetAttribute("LoadingUntil",nil)player:SetAttribute("CarHealth",100)local hits={}local con=armsRemote.OnClientEvent:Connect(function(op,u,at)if op=="blast"then hits[#hits+1]=at end end)
armsRemote:FireServer("fire",hrp.Position+Vector3.new(0,1.4,0),Vector3.new(0,1,.2).Unit,true,t)task.wait(.1)local id=0 for q in pairs(AR.air)do id=math.max(id,q)end armsRemote:FireServer("boom",id,hrp.Position+Vector3.new(80,0,0))task.wait(.1)report("report away from the flight accepted",#hits>0)
live_(1.5)player:SetAttribute("Wanted",0)ch.Humanoid.Health=100 ch:PivotTo(CFrame.new(v.x+45,4,v.z))live_(.3)t=hold_("rocket")pr.ammo.rocket.clip=1 t:SetAttribute("Rounds",1)t:SetAttribute("LoadingUntil",nil)look(Vector3.new(v.x,v.y+2,v.z))street.shotAt=0 report("at the own parked car",street.fire())live_(1.2)report("car health",player:GetAttribute("CarHealth"),"boom thrown",G.boom.tossed[1])live_(2)report("afterwards: NoCar",player:GetAttribute("NoCar"),"health",player:GetAttribute("CarHealth"),"own health",math.floor(ch.Humanoid.Health))
player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)index=1 spawn()place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi})frames(10)task.wait(.2)report("driving again",street.on==false)
do local AS=REAL:GetService("AssetService")for n,id in pairs(module("Boom").TEX)do local ok,e=pcall(function()local im=AS:CreateEditableImageAsync(Content.fromUri(id))local z=im.Size im:Destroy()return z end)report("picture",n,ok,tostring(e):sub(1,90))end end
local B=G.boom player:SetAttribute("OnFoot",false)local t1=os.clock()for q=1,20 do B.fire(Vector3.new(v.x+20,1,v.z),14,{car=true})end local c1=(os.clock()-t1)/20 t1=os.clock()for q=1,200 do B.tick(1/60)end report(string.format("one explosion %.2f ms, a frame with 20 of them %.3f ms",c1*1000,(os.clock()-t1)/200*1000))
local g1=workspace:Raycast(Vector3.new(v.x,6,v.z),Vector3.new(0,-20,0))report("ground under the scorch",g1 and g1.Instance:GetFullName(),g1 and g1.Position.Y)
end)
guard("benchui",function()
local shot,pics=shooter()local pr=H.profile[me]pr.cash=48200 player:SetAttribute("Cash",48200)
for _,k in ipairs({"ar15","tigr","shotgun"})do pr.owned[k]=true end
local ch=onFoot(Vector3.new(R.origin-640+22,3.2,1460))player:SetAttribute("InStore",true)ch:PivotTo(CFrame.new(-10287,44,1159.8))ch.HumanoidRootPart.Anchored=true frames(3)
G.openCatalog()frames(2)local B=G.bench report("bench open",B.on,"items",B.on and#B.state().data.items,"menu",street.menu)
if not B.on then return end
local idx={}for i,a in ipairs(B.state().data.items)do if a.kind then idx[a.kind]=i end end
for k,i in pairs(idx)do B.pick(i)B.frame(1/30)end
local n=0 local t0=os.clock()for _,k in ipairs({"pistol","ar15","tigr","shotgun"})do B.go(1)B.pick(idx[k])for s,l in pairs(module("Guns").FIT[k])do for _,id in ipairs(l)do B.choose(s,id)B.frame(1/60)n+=1 end end end report("options looked at",n,string.format("%.1f ms each",(os.clock()-t0)/n*1000))
B.go(1)B.pick(idx.ar15)local c0=pr.cash B.ask("fit_ar15_muz_silA")report("bought: paid",c0-pr.cash,"fit",B.state().item.fit)task.wait(.2)B.ask("fit_ar15_opt_holo")task.wait(.2)B.ask("fit_ar15_mag_drum")task.wait(.2)local r=pr.ammo.ar15 report("three parts",B.state().item.fit,"paid",c0-pr.cash,"magazine",B.state().item.mag)
task.wait(.2)c0=pr.cash B.ask("fit_ar15_muz_none")task.wait(.2)B.ask("fit_ar15_muz_silA")report("off and on again: paid",c0-pr.cash,B.state().item.fit)task.wait(.2)B.ask("fit_tigr_muz_silP")report("a part that does not fit",B.state().item.fit)task.wait(.2)B.ask("fit_polar_muz_dtk")report("weapon not owned: paid",c0-pr.cash)
local function where(name)for q=1,90 do B.frame(1/30)end local cam=camera.CFrame local h=math.tan(math.rad(camera.FieldOfView/2))local x0,x1,y0,y1=9,-9,9,-9
for i,p in ipairs(B.state().rig.parts)do for sx=-1,1,2 do for sy=-1,1,2 do for sz=-1,1,2 do local q=cam:PointToObjectSpace(p.CFrame*(p.Size/2*Vector3.new(sx,sy,sz)))local x,y=q.X/-q.Z/h/(VIEW.X/VIEW.Y),q.Y/-q.Z/h x0=math.min(x0,x)x1=math.max(x1,x)y0=math.min(y0,y)y1=math.max(y1,y)end end end end
report(string.format("%s on the screen: x %.0f..%.0f of %d, y %.0f..%.0f of %d",name,(x0+1)/2*VIEW.X,(x1+1)/2*VIEW.X,VIEW.X,(1-y1)/2*VIEW.Y,(1-y0)/2*VIEW.Y,VIEW.Y))end
for _,vw in ipairs({{"phone",Vector2.new(844,390)},{"land",Vector2.new(1180,820)},{"port",Vector2.new(390,844)}})do VIEW=vw[2]frames(2)
for _,k in ipairs({"pistol","ar15","polar","saiga","snub"})do B.go(1)B.pick(idx[k])where(vw[1].." "..k)end B.pick(idx.ar15)B.go(2)B.choose("muz","dtk")where(vw[1].." rifle muzzle")B.choose("mag","drum")where(vw[1].." rifle magazine")
B.go(1)B.pick(idx.ar15)shot(vw[1].."_1list")B.go(2)shot(vw[1].."_2sections")B.choose("muz","pbs")B.choose("muz","dtk")shot(vw[1].."_3muzzle")B.choose("met","gold")shot(vw[1].."_4metal")B.go(1)B.pick(idx.polar)shot(vw[1].."_5buy")end
B.close()report("closed: menu",street.menu,"camera",camera.CameraType.Name)VIEW=Vector2.new(844,390)player:SetAttribute("InStore",false)ch.HumanoidRootPart.Anchored=false player:SetAttribute("OnFoot",false)frames(3)
_G.DUMP=table.concat(pics,"\n")report("pictures",#pics,#_G.DUMP)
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
